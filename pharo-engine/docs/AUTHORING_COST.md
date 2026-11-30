# What authoring costs today, and what round 8b removes

Measured with `scripts/measure_repetition.py` (run it from the repo root). It counts plain regex matches over every `.st` file outside `src/` that writes video content: the nine `examples/*.st` scripts, the two `examples/erd/*.st` data models and `gallery/mk_gallery.st`. Engine code in `src/` and the ported `contrib/MKCharC.st` are not counted, because they are not authoring. The counts are matches, not a parse, so read them as "how often this shape is typed", not as an exact syntax tree.

Scope: 10 authoring scripts, 1039 lines (716 of them the gallery).

## The numbers

| pattern | count |
| --- | --- |
| `MKTimeline new` (a scene created) | 20 |
| `sceneSeconds:` literal (a length typed by hand) | 15 |
| `scenes add:` | 17 |
| `tl add:` (a shape placed on a timeline) | 134 |
| `fade: .. tl: .. from:` (the same fade boilerplate) | 6 |
| title / caption helper calls (`titleBlock value:`, `lab value:`, `titleOn value:`, `label: size:`) | 66 |
| shape calls (`MKMob` / `arText:` / `text:` / `mono:` / `codeBlock:` / `circle:`) | 42 |
| code tour calls (`tour step:` / `panel:` / `squiggle:` / `typeAt:` / `MKCodeTour`) | 63 |
| diagram builder calls (`MKDiagrams` / `flow:`) | 8 |
| class look-ups (`Smalltalk at: #MK..`) | 72 |
| literal coordinates (`960 @ 430`) | 198 |
| typed `start:` / `gap:` / `from:` / `at:` numbers | 482 |
| repo preamble (`OSEnvironment`) | 13 |
| `on: Error do:` wrapper | 10 |
| `MKNRenderTool` render call | 9 |
| gallery sections / `titleBlock value:` calls | 55 / 47 |

Per script, the three that carry the most:

- `examples/tsql_review.st`: 149 lines for one video, 11 timelines, 11 `scenes add:`, 10 `tl add:`, 41 code-tour calls, 20 literal coordinates, 24 typed timing numbers, 4 run-time class look-ups. It already fights the repetition with four local helper blocks (`ar`, `lt`, `titleOn`, `diffScene`) defined at the top: that is the same idea as a template, written by hand inside the script, and it is invisible to every other script.
- `gallery/mk_gallery.st`: 716 lines, 118 `tl add:`, 171 literal coordinates, 430 typed timing numbers, 47 `titleBlock value:` calls for 55 sections.
- `examples/erd_layout_demo.st`: 56 lines for a 23.5 s video with 4 scenes.

## What round 8b adds (package MK-Pipeline)

The repetition above is not the drawing; it is the bookkeeping around it: build the model, make a timeline, type a length, type a position, type the caption text, place the shapes, repeat. Round 8b moves that bookkeeping into objects and into a data file.

- **`MKErdModel`**: an ER model as an object (entities, attribute kinds, relationships with cardinalities and attributes). It answers the arrays `MKErdVisual` wants, counts its own shapes (`nodeCount`), and writes its own one-line captions (`captionForEntity:`, `captionForRelationship:`, `summary`), so no caption text is typed in a script.
- **`MKSqlSchemaImporter`**: `MKErdModel fromSql: aString` reads DDL (T-SQL as in `examples/tsql/corrected.sql`): tables become entities, `primary key` columns become id attributes, `AS (...)` columns become derived attributes, foreign keys become relationships, and a link table whose key is made of foreign keys becomes one relationship with M / N cardinalities. Nothing is drawn by hand.
- **`MKAutoTiming`**: scene lengths from content (`readSeconds:` for a caption, `gapForNodes:` and `buildSecondsNodes:gap:` for a diagram), so `sceneSeconds:` literals are not typed.
- **`MKSceneTemplate`** and its kinds (`title`, `erdBuildUp`, `erdHighlight`, `erdMove`, `erdPinned`, `outro`): one class per scene kind, looked up by name from the spec, filling every missing parameter from the model. Adding a kind means subclassing and answering `kind`.
- **`MKVideoSpec`**: a whole video as data: title, model, layout, positions file paths, output path, frame size, fps and a list of scenes with their parameters. `writeTo:` / `readFrom:` write the JSON (format `mk-video-spec`, version 1), `describe` prints the scene list with durations, `timelines` builds every scene without rendering (so it is testable), `render` renders.
- **`MKJsonSafe`**: makes a dictionary tree safe to write as JSON (STON refuses shared references, and the empty `Array` literal `#()` is one shared instance).

## Before and after, on the ERD video

Before: `examples/erd_layout_demo.st`, 56 lines of hand-written scene code for 23.5 s and 4 scenes, reusable only by copying.

After: `scripts/erd_video.st`, 33 lines written once for every model, plus a generated spec file. The whole run is one call:

```
scripts/fresh.sh scripts/load_repo.st scripts/erd_video.st
```

It reads `examples/tsql/corrected.sql`, builds the model, writes `out/erd_video_spec.json`, prints the scene list, and renders `out/erd_video.mp4`. Measured on this machine: 32.1 s, 1920x1080 at 20 fps, 6 scenes (title, build-up, highlight of a relationship, numeric move, pinned positions, outro), with no scene code typed for it.

The scene list it prints:

```
mk-video-spec 1: 6 scenes, 30.4 s, 1920x1080 at 20 fps
  1. title        4.6 s  (starts 0.0 s)
  2. erdBuildUp   8.3 s  (starts 4.6 s)
  3. erdHighlight 4.0 s  (starts 12.9 s)  nodes #('dep')
  4. erdMove      5.0 s  (starts 16.9 s)  moves students by 140 @ -30
  5. erdPinned    5.0 s  (starts 21.9 s)
  6. outro        3.5 s  (starts 26.9 s)
```

To change the video, edit the JSON and run the same call again (when the spec file exists, the SQL is not read). A scene is a few keys:

```json
{ "kind": "erdHighlight", "nodes": ["enrollment"], "caption": "the link table carries the marks" }
```

Everything not given is filled from the model: caption, heading, durations, node ids, positions.

## What this does not automate yet (limits)

- **Only ER scenes have templates.** The T-SQL review video's scenes (code tour, flow diagram, code diff, terminal, summary table) use `MKCodeTour`, `MKDiagrams` and the other builders directly; they have no `MKSceneTemplate` subclasses, so `examples/tsql_review.st` still needs its own 149 lines. The mechanism is general (one subclass per kind), the templates are not written.
- **A spec needs a model.** `MKVideoSpec` carries an `MKErdModel`, so it describes ER-diagram videos. Videos that are not about a model (a code tour of a SQL file, a chart) need a scene kind that reads its own parameters, not a model.
- **The spec round trip keeps the data, not the key order** inside scene dictionaries (JSON objects come back unordered). `describe` and the render do not depend on that order.
- **`MKSqlSchemaImporter` is a small scanner, not a SQL parser.** It understands `CREATE TABLE` with columns, inline or table-level primary keys, inline / table-level / `CONSTRAINT` foreign keys, and computed columns; it skips `ALTER`, `INSERT`, `CHECK`, `UNIQUE`, indexes, `GO` and `USE`, and lists references to tables it never saw in `warnings`. Nested types, schemas beyond a `dbo.` prefix and quoted identifiers beyond `[ ]` / `"` / backtick are not handled.
- **Timing is a rule, not a judgement.** `MKAutoTiming` gives 14 characters per second plus 1.2 s for a caption (at least 2.5 s) and 6 s spread over the shapes (clamped 0.08..0.3 s). A scene can always override it with a `seconds` key.
- **Positions still come from the layout layer** (`MKGraphvizLayout` / `MKNativeLayout`), and a positions file wins over the auto layout. The Roassal editor window is still untested (no display on this machine).
