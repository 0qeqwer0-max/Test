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

- **(Superseded by round 8c for the scene kinds listed below.) ER-only templates in 8b.** The T-SQL review video's scenes (code tour, flow diagram, code diff, terminal, summary table) use `MKCodeTour`, `MKDiagrams` and the other builders directly; they have no `MKSceneTemplate` subclasses, so `examples/tsql_review.st` still needs its own 149 lines. The mechanism is general (one subclass per kind), the templates are not written.
- **(Superseded by round 8c.) A spec needs a model.** `MKVideoSpec` carries an `MKErdModel`, so it describes ER-diagram videos. Videos that are not about a model (a code tour of a SQL file, a chart) need a scene kind that reads its own parameters, not a model.
- **The spec round trip keeps the data, not the key order** inside scene dictionaries (JSON objects come back unordered). `describe` and the render do not depend on that order.
- **`MKSqlSchemaImporter` is a small scanner, not a SQL parser.** It understands `CREATE TABLE` with columns, inline or table-level primary keys, inline / table-level / `CONSTRAINT` foreign keys, and computed columns; it skips `ALTER`, `INSERT`, `CHECK`, `UNIQUE`, indexes, `GO` and `USE`, and lists references to tables it never saw in `warnings`. Nested types, schemas beyond a `dbo.` prefix and quoted identifiers beyond `[ ]` / `"` / backtick are not handled.
- **Timing is a rule, not a judgement.** `MKAutoTiming` gives 14 characters per second plus 1.2 s for a caption (at least 2.5 s) and 6 s spread over the shapes (clamped 0.08..0.3 s). A scene can always override it with a `seconds` key.
- **Positions still come from the layout layer** (`MKGraphvizLayout` / `MKNativeLayout`), and a positions file wins over the auto layout. The Roassal editor window is still untested (no display on this machine).

## Round 8c: the T-SQL review as a spec

`examples/tsql_review.st` (Smalltalk, 148 lines, 13,838 characters, 13 scenes) and `examples/tsql/tsql_review_spec.json` (51 lines, 8,306 characters, the same 13 scenes) produce the same kind of video. The spec is rendered by the shared `scripts/spec_video.st` (14 lines, written once for every spec).

| in the script | Smalltalk | spec |
| --- | --- | --- |
| lines | 148 | 51 (-66%) |
| characters | 13,838 | 8,306 (-40%) |
| `MKTimeline new` | 11 | 0 |
| `sceneSeconds:` typed | 6 | 0 for scenes that follow their content; 6 typed `seconds` where the user wants a fixed length |
| local helper blocks (`ar`, `lt`, `titleOn`, `diffScene`, `ln`, `rng`, `readLines`) | 7 | 0 |
| class look-ups, repo preamble, error wrapper, render call | 4 + 1 + 1 + 1 | 0 |
| line-number arithmetic (`ln value:`, `rng value:`) | 27 | 0 (lines are chosen by text or `{block}`) |

What is left in the spec is content: the Arabic sentences, the code, the error messages, the table cells, the positions of the few free texts and the hold times. That is why the characters fall less than the lines.

Rendered once: 213.1 s, 13 scenes, 1920x1080, 20 fps (`out/tsql_review_spec.mp4`, not in the zip). Checked by eye on 9 frames. It is NOT pixel-identical to the Smalltalk version: the heading, the captions and a few text positions use template defaults (heading size 52 at y 90, caption size 40 at y 920 unless `captionY` is given, centred title), and values panels show fixed text. I did not render the Smalltalk version again to compare frame by frame.

### Limits of 8c
- codeTour `values` take fixed text; the Smalltalk version computed `LEN = 11` with a block.
- Scene length of a codeTour is the built length plus 1 s, as in the script; describe builds the tour to know it.
- Scenes not covered by a kind (any builder other than codeTour, diff, flow, table, terminal, title, outro, ER kinds) still need Smalltalk. There are about 50 other builders; each needs a small template class.
- No transitions between scenes and no audio kind in the spec.
- **(Superseded by round 8d validator.)** Spec errors (a missing text, a wrong key) are reported by the first scene that hits them, with the text or key in the message; there is no schema check of the whole file up front.

## Round 8d: preflight validator and a C++ review spec

The student's source is kept byte-for-byte (after separating it from the surrounding message) in `examples/cpp/student.cpp`: 1,606 UTF-8 bytes. `wrap.cpp` separates the three exercises into functions and uses `#line` to preserve student-source diagnostics. g++ 11.4.0 ran on the original and on separately saved syntax/scope probes. All raw output is included. Logical findings and assumptions are labelled as my review, not compiler output. There is no interactive execution coverage claim.

The video uses only `cpp_review_spec.json` and text evidence/source files, through the existing shared `scripts/spec_video.st`. No example-specific Smalltalk video script was added. It uses 12 scenes: title, two terminal scenes, four codeTours, three diffs, table, outro. The spec was written from 18:12:19 to 18:13:39 EET on November 30, 2026: 80 seconds for initial content authoring, excluding compiler evidence collection, validator development, later review and documentation. Round 8d as a whole started about 18:05, which is not the spec-writing time.

Initial validator measurement on this spec: 205 ms, 0 errors and 0 warnings, estimated render 144 s for 138.5 s of video (2,771 nominal rounded frames at 20 fps). Final post-hardening measurements and actual render time are recorded below. The estimate is calibrated on the previous T-SQL video, not measured on the C++ render in advance.

A single command now checks the full file, reports scene-indexed issues and returns a failing shell status for invalid input. It reports pure validation separately from fresh-image startup/loading wall time. Deliberate failures cover a missing source, a selector with no match, a null diff input, an invalid colour and a table highlight outside the rows.

Scope: changes are confined to MK-Pipeline/MK-Tests plus scripts, examples and documentation. No shared drawing/render engine change in 8d. The last full engine gallery regression is still round 8b: 55/55 sections DONE and pixel-identical to round 7. That historical result is not a claim that 8d re-rendered the gallery. Final tests and the new video's sampled pixels are checked separately.

Visual review of the first C++ render caught template headings moving with the codeTour camera. Fixed in MK-Pipeline: generic labels now use the fixed overlay layer; title/outro also apply their common decorations. No camera or renderer implementation changed. The first render took 182 s wall time, slower than the 144 s estimate by 38 s (26%). A corrected render is recorded below; the estimate is intentionally not tuned after observing this result.

### Speed measurements, round 8d addendum

Same C++ content, 1920x1080/20fps, 138.55 s, 2,771 frames:

| operation | measured wall time | notes |
| --- | ---: | --- |
| Previous corrected full render | 187 s | single fresh image, original shared renderer path |
| Cold per-scene cached path | 152.825 s | 12 misses, sequential isolated images, veryfast encoder, exact static-frame reuse |
| One caption changed in scene 5 | 8.319 s | 11 hits, 1 miss, only 140 frames re-rendered |
| Same edited spec again | 0.106 s | 12 hits, concat 0.065 s |
| Direct 12-scene preview sheet | 5.258 s | 640x360, one frame at 75% per scene, includes startup |
| Single diff preview, before reuse | 4.766 s | 640x360/6fps, draw 1,410 ms |
| Single diff preview, after reuse | 4.079 s | draw 792 ms, 19/42 buffers reused, exact decoded pixels (PSNR infinity) |

Cold cache profile sums: scene construction 359 ms, drawing 79,915 ms, pixel copying 1,365 ms, pipe writes/backpressure 24,924 ms, encoder tail 3,132 ms. Approximately 43 s remains in fresh-image startup/loading and coordinator overhead across 12 scenes. Encoder work overlaps drawing; pipe time includes backpressure, so this is not an exclusive CPU breakdown. There are 1,560 reused static frames out of 2,771; active animation frames are not skipped. Cold improvement is 18%, not an order-of-magnitude win; the big benefit is iteration after edits. Cache and encoder settings changed together, so this is not a controlled claim that memoization alone saved all 34 s.

The host exposes one CPU. Parallel workers are optional and measured separately below; there is no promise of a speedup here. Each scene has its own FIFO/log/done files in an isolated temporary folder, avoiding the old renderer's global marker files. Cache clips are verified before an atomic rename. Concurrent coordinators sharing a cache are not supported. System font/codec/library upgrades need a manual cache clear.

Python priority example: real before/after execution, six-scene spec, initial contact sheet 3.924 s. Full cold-path render 39.611 s, 31.0 s of 1080p/20fps video (620 frames). From the relay timestamp 18:26:38 to finished mp4 timestamp 18:28:19.849: 101.85 s. Delivered after final visual inspection around 18:28:50. This wall time includes receiving the task, authoring/running Python, spec writing/validation, preview and rendering.

Parallel feasibility probe, two independent short scenes at 640x360/6fps: sequential 7.666 s, two workers 8.706 s, decoded PSNR infinity. Two fresh images can run concurrently, but on the exposed single CPU this was 14% slower, so default jobs stays 1. This tiny probe does not establish scaling on a multi-core machine.

Final correctness checks: 113 SUnit tests, 0 failures, 0 errors; 4 Python cache-key tests pass. Every C++ preview frame was compared with memoization disabled/enabled: 831 frames, 437 reused, exact BGRA bytes. This is a direct pixel regression of the new memo path, separate from the historical 55-section gallery run. The single diff encoded before/after comparison and parallel probe also have PSNR infinity.

Final validator checks: C++ valid spec 219 ms (3,463 ms whole command), zero errors/warnings; broken copy 230 ms (3,512 ms command), five errors, exit 1. Python final spec 52 ms (3,711 ms command), zero errors/warnings. Final video frame counts are taken from ffprobe, not just duration arithmetic. The initial C++ content spec was 365 pretty-printed lines / 8,405 characters after the readability edits, with 12 scenes. Final authoring-system source changes add MKSpecValidator, MKSpecRenderJob and MKSpecFrameMemo, taking MK-Pipeline to 21 classes. No dependency installation or push.

## Round 10: keeping work warm instead of redoing it

Measured on the same one-CPU host, ffmpeg 8.1.3, Pharo 12. Two videos: the Python closure lesson (`examples/python/closure_spec.json`, 620 frames, 1920x1080 at 20 fps) and the C++ review (`examples/cpp/cpp_review_spec.json`, 2691 frames, 12 scenes).

| Step | Round 9 | Round 10 | Note |
| --- | ---: | ---: | --- |
| Pharo startup per fresh image | 3.30 s | 0.25 s | preloaded image, no package load |
| Spec validation, whole command | 4.5 s | 0.35 s | same preloaded image |
| SUnit suite, whole command | 4.2 s | 1.7 s | 115 tests, 0 failures, 0 errors |
| Python contact sheet | 5.10 s | 0.87 s | warm worker |
| Python cold full render, warm worker | 25.02 s | 16.00 s | 620 frames |
| Python cold full render, fresh worker | not measured | 18.71 s | class caches cold |
| Python cold full render, from nothing | not measured | 21.62 s | includes the 3.78 s snapshot build |
| Python one-caption re-render | 7.26 s | 1.99 s | 5 hits, 1 miss, 1.87 s of work |
| Python rerun, all scenes cached | 0.11 s | 0.11 s | unchanged, floor of the cache path |
| C++ cold full render | 123.88 s | 104.65 s | 2691 frames, 12 scenes |

Both videos are byte-identical to their round 9 renders (md5 66b3c3c7... for the Python one, 7a6e3719... for the C++ one).

Where the C++ 19 s comes from: the render itself still costs 70.0 s of drawing and 22.7 s of pipe/encode; the difference is one image startup plus text caches that are already warm from earlier commands. A fresh worker would pay those again, roughly 3 s.

Measured limits on one CPU: a warm full-frame draw standalone is 20-28 ms, but inside the render loop it measures 54 ms per drawn frame because x264 runs on the same core; 188 of the 620 Python frames are drawn and 432 are reused by the frame memo. Encoding is 10.7 ms/frame at veryfast. Re-encoding the finished video single-threaded took 7.19 s at veryfast (252 KB), 6.87 s at superfast (398 KB) and 3.86 s at ultrafast (982 KB), so the encoder preset is the one remaining lever that trades size for time.

Scale separation: the contact sheet draws at 640x360 and fills class-level text caches that a later 1080p render reuses; in one worker that shifted glyph antialiasing by up to 30/255 on a few thousand pixels per frame (mean 0.008, invisible, but not identical). Sheet and full renders now use separate workers, which restores byte identity. This is a property of the shared text caches, not of the preloaded image or the queue.
