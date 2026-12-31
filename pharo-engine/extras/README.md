# extras - the 2D and gallery layer, out of the engine build

This directory holds the part of Montage Kit that the engine does not load any more. Nothing here was
deleted and nothing here was rewritten: every class is the same Tonel file it was, in a directory of
its own, with the same class body. What changed is that `BaselineOfMK` no longer declares these
packages, so an image built from the engine baseline is smaller and loads faster, and this layer is
loaded only when someone asks for it.

Round 39 did the move. The owner's decision was explicit: do not cut, relocate. So the engine keeps
everything the shipped paths need, and the rest lives here with a way back.

If you have never seen this repo: the engine is the parent directory (`src/` holds the Tonel packages,
`scripts/` the harness, `gallery/` used to hold the gallery). This directory is a peer of `src/`, not a
second repo, and it is loaded *on top of* the engine baseline, never instead of it.

## What the engine still loads, and why

The keep-set was not chosen by reading code. It is what four checks need, and every line below was
measured by building an image without the thing and watching a check fail:

| check | what it is | what it proves |
|---|---|---|
| 3D gate | `scripts/frame_gate.sh 3d` - 26 reference frames, 13 scenes x 2 canvas sizes, sha256 per frame | the 3D render path is untouched |
| shipped job | `scripts/frame_gate.sh job` - `MKSpecRenderJob` in sheet mode over `examples/camera/camera_param_spec.json` | the product's own render entry works |
| 2D spec gate | `scripts/frame_gate.sh spec` - the erd, tree, flow and tsql specs, one still per scene, 37 stills | the 2D vocabulary the specs use still draws the same pixels |
| suite | `scripts/run_tests.st` | 255 tests, 0 failures, 0 errors |

With the layer moved out, all four pass: 26/26 frames identical, 5/5 job stills identical, 37/37 spec
stills identical, 255/0/0. Loading this directory back on top of the engine baseline and drawing the
gallery gives 50/50 stills identical to the engine before the move, and its 43 tests pass.

## Layout, and why it is this shape

```
extras/
  README.md                  this file
  src/                       Tonel packages, one directory per package, exactly as src/ has them
  gallery/mk_gallery.st      the gallery script that draws the moved tools
  load_extras.st             loads the extras baseline on top of the engine baseline
  save_extras.st             the same load, then saves the image
  build_extras_snapshot.sh   builds $PHARO_DIR/mk-extras, a preloaded image with both layers
  run_extras_tests.st        runs MK-Extras-Tests in the image it is given
```

`src/` mirrors the engine's `src/` because a Tonel package *is* a directory of `*.class.st` files with
a `package.st` naming it; keeping the same shape means a moved package is still readable by a person
and loadable by Metacello with no conversion, and it means `git mv` kept each file's history.

The baseline (`src/BaselineOfMKExtras`) and the two entry scripts sit at the root of `extras/` rather
than inside `src/`, because they are the things you run, not packages you read. They are also the
reason the loader can be one command: `MK_REPO=<engine root> pharo ... extras/load_extras.st`.

## The packages that moved whole

Every one of these is off the baseline. The line under each is the exact line to add back to
`BaselineOfMK` (inside the `spec for: #common do: [` block, in the `spec package: ...` cascade), and
the package also has to be added to the `group: 'Core' with: #(...)` list at the end of that method.

| package | classes | nonblank / code | what it does | what it was used for |
|---|---|---|---|---|
| `MK-Characters` | 4 | 934 / 913 | `MKChar` (skeleton and renderer), `MKCharData`, `MKCharPlayer` (walk, point, nod, hop, idle, blink, word-timed cues), `MKLottie` | staging people in gallery scenes and in the narrated clips |
| `MK-Props` | 19 | 569 / 505 | `MKProp` and the prop shapes: fire, smoke, beam, book, wall, check, question rise, rays, ripple, scale, bolts, glow, paradise | background props behind a speaking character |
| `MK-Filters` | 2 | 169 / 155 | `MKFx`, `MKPostFx` - bloom, blur, grade, vignette, grain, the post stack | a look pass over a rendered clip; `MK-Render` reads it through the `#MKPostActive` global and does nothing when nothing sets it |
| `MK-Director` | 1 | 180 / 169 | `MKDirector` - keyword rules from narration words to intents, props and gestures | turning a script into staged beats |
| `MK-Audio` | 3 | 195 / 180 | `MKAudioEnvelope`, `MKEdgeTTS`, `MKSilenceTrimmer` | voice-over timing and silence trimming |
| `MK-Script` | 13 | 553 / 512 | `MKScript`, `MKScene` and its four subclasses, `MKBuilder`, `MKNarratedVideo`, `MKWords`, `MKAlign`, `MKText`, `MKBackdrop`, `MKAM` | rendering a narrated video from a script; the shipped job takes a spec JSON instead |
| `MK-Toolkit-Widgets` | 4 | 171 / 157 | `MKWidgets`, `MKSheets`, `MKTransitions`, `MKMathVisuals` - the widget vocabulary behind the sheet, cross-fade, equation and formula visuals | gallery sections 43-54 |

Add-back lines:

```smalltalk
			package: 'MK-Characters' with: [ spec requires: #('MK-Animation') ];
			package: 'MK-Props' with: [ spec requires: #('MK-Mobjects') ];
			package: 'MK-Filters' with: [ spec requires: #('MK-Mobjects') ];
			package: 'MK-Director' with: [ spec requires: #('MK-Animation') ];
			package: 'MK-Script' with: [ spec requires: #('MK-Animation') ];
			package: 'MK-Audio' with: [ spec requires: #('MK-Native') ];
			package: 'MK-Toolkit-Widgets' with: [ spec requires: #('MK-Toolkit-Base' 'MK-Layout') ];
```

## The classes that moved out of packages that stayed

Three of the ten packages the reachability map named are not gallery-only: the four 2D specs reach into
them, so the package stays and only the part nothing reaches moved out.

**`MK-Tech` -> `MK-Charts`** (68 / 64 nonblank / code, 1 class). `MKCharts` draws axes, ticks and the
bar, donut and plot helpers the chart visuals call. `MK-Tech` keeps `MKDiagrams` (flow, table,
terminal, chips - the flow and tsql specs need it) and `MKDevVisuals` (the dev-visual vocabulary the
terminal, tree, git and diff visuals call).

```smalltalk
			package: 'MK-Charts' with: [ spec requires: #('MK-Toolkit-Base' 'MK-Tech') ];
```

**`MK-Layout` -> `MK-Layout-Gallery`** (236 / 214, 3 classes: `MKFlexLayout`, `MKGridLayout`,
`MKLayoutEditor`). `MK-Layout` stays with 9 of its 12 classes, and that is the surprise the gate
caught: the erd path reads and writes its positions through `MKPositionsFile` and drives
`MKLayoutEngine`, `MKNativeLayout`, `MKForceLayout`, `MKRankLayout` and `MKTreeLayout`. Cutting the
package fails the erd spec with `UndeclaredVariableRead MKLayoutEngine`, the flow and tsql specs with
`MKRankLayout`, and 13 suite tests. The three that moved are the ones no spec and no kept class names:
the flex and grid layouts and the interactive editor.

```smalltalk
			package: 'MK-Layout-Gallery' with: [ spec requires: #('MK-Layout') ];
```

**`MK-Visuals` -> `MK-Visuals-Gallery`** (2559 / 2379, 36 classes). The gallery vocabulary that the
scene templates do not name: `MKAxesVisual`, `MKBadgeVisual`, `MKBarChartVisual`, `MKBraceVisual`,
`MKBracketsVisual`, `MKBulletsVisual`, `MKCardVisual`, `MKCellAtVisual`, `MKChartAxesVisual`,
`MKCounterVisual`, `MKCrossFadeVisual`, `MKDonutVisual`, `MKEquationVisual`, `MKFormulaBarVisual`,
`MKIntervalVisual`, `MKIrisVisual`, `MKLineTrackerVisual`, `MKLowerThirdVisual`, `MKMatVecVisual`,
`MKMatrixBlockVisual`, `MKMatrixVisual`, `MKNetworkVisual`, `MKNumberLineVisual`, `MKPlotVisual`,
`MKProbTreeVisual`, `MKProgressVisual`, `MKPushSlideVisual`, `MKRangeBoxVisual`, `MKSheetVisual`,
`MKSolveChainVisual`, `MKStitchVisual`, `MKTitleCardVisual`, `MKTokenFlyVisual`, `MKUnderlineVisual`,
`MKVennVisual`, `MKWipeVisual`.

`MK-Visuals` keeps `MKVisual` and the 25 classes the kept templates and toolkit name: `MKErdVisual`,
`MKErdNode`, `MKFlowVisual`, `MKTopicTreeVisual`, `MKTreeVisual`, `MKTerminalVisual`, `MKTableVisual`,
`MKSequenceVisual`, `MKDiffVisual`, `MKGitVisual`, `MKGitAutoVisual`, `MKLayersVisual`,
`MKDiagramSequenceVisual`, `MKChipVisual`, `MKPathVisual`, `MKWalkVisual`, `MKBarsVisual`,
`MKCellsVisual`, `MKFileTreeVisual`, `MKLinkedVisual`, `MKPointerVisual`, `MKRowBarVisual`,
`MKStackVisual`, `MKTimelineVisual` and `MKVisual`. Cutting the whole package fails all four specs
(`MKErdVisual`, `MKTopicTreeVisual`, `MKFlowVisual`) and 39 suite tests.

```smalltalk
			package: 'MK-Visuals-Gallery' with: [ spec requires: #('MK-Visuals' 'MK-Charts' 'MK-Tech' 'MK-Toolkit-Widgets' 'MK-Layout') ];
```

`MK-Toolkit-Code` was on the map as gallery-only and did not move at all: the tsql spec renders a code
tour, which needs `MKCodeTour`, `MKRefTrack` and `MKArrayTrack`. Cutting it fails that spec with
`KeyNotFound #MKCodeTour`, one failure and 19 errors in the suite.

## The gallery, and the tests

`gallery/mk_gallery.st` (732 lines, sections 1-54 and 99) moved whole to `extras/gallery/`. It draws
every tool family in one script, so it cannot stay in a build that no longer has the tools. The gate
looks for it in both places: `scripts/frame_gate.sh 2d` uses `gallery/mk_gallery.st` when it exists and
`extras/gallery/mk_gallery.st` otherwise, and `MK_GALLERY=<path>` overrides both.

The tests that cover the moved layer moved with it, into `src/MK-Extras-Tests` (43 tests): four test
classes whole - `MKAudioEnvelopeTest`, `MKLayoutEngineTest`, `MKLayoutTest`, `MKNarratedVideoTest` -
and nine test methods split out of `MKVisualTest` into `MKVisualExtrasTest`, because the other 17
methods in that class test visuals that stayed. `MKVisualTest` keeps those 17 and its `mobCountOf:`
helper; `MKVisualExtrasTest` carries its own copy of the helper, since the two now live in different
packages. No test was deleted: 255 in the engine suite plus 43 here is the 298 the engine had.

Five example scripts and one script reference the moved layer and need extras loaded:
`examples/audio_reactive.st`, `examples/authoring.st`, `examples/narrated.st`,
`examples/narrated_dsl.st`, `examples/rates_layouts.st`, and `scripts/metadata.st` (a metadata
generator that walks the whole toolkit). Everything else in `examples/` and `scripts/` runs on the
engine baseline alone.

## How to load it

```
# once, on top of an engine snapshot built with scripts/build_snapshot.sh
bash extras/build_extras_snapshot.sh          # -> $PHARO_DIR/mk-extras
MK_SNAP=$PHARO_DIR/mk-extras bash scripts/fresh_snap.sh extras/run_extras_tests.st
MK_SNAP=$PHARO_DIR/mk-extras bash scripts/frame_gate.sh 2d /tmp/gate/extras2d   # the gallery
```

Into a bare image instead of a snapshot:

```
MK_REPO=<engine root> /downloads/pharo/pharo --headless image st extras/load_extras.st
```

`load_extras.st` loads `BaselineOfMKExtras` from `extras/src`. That baseline declares its packages in
dependency order and uses no `requires:`, because Metacello's `requires:` can only name a package the
same baseline declares and the engine's packages belong to `BaselineOfMK`. Load the engine baseline
first, always.

## How to bring one thing back

1. Add the package line above to `BaselineOfMK` (and to the `group: 'Core'` list).
2. If it is one of the classes that moved out of a package that stayed, copy the `*.class.st` file back
   into that package's directory in `src/` and change its `#category` and `#package` lines from the
   extras package name back to the original one.
3. Rebuild: `bash scripts/build_snapshot.sh`, then the four checks in the table at the top.
4. Delete the line from `BaselineOfMKExtras` so the two baselines do not both declare it.

Nothing else is required: the classes have no dependency on anything that lives only in `extras/`
except on each other.
