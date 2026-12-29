# Architecture

## Pipeline
Script/gallery -> MKTimeline (animations over MKMob trees) -> MKNScene/MKNCanvas (Cairo + Pango drawing per frame) -> MKNRenderTool -> encoder/mux (ffmpeg-side) -> mp4.

## Packages
- **MK-Animation** (31 classes): Animation classes (MKAnim and subclasses), keyframes, timeline and show composition.
- **MK-Audio** (2 classes): Silence trimming and Edge TTS wrapper (TTS wrapper not verified).
- **MK-Characters** (4 classes): Character engine and Lottie player. No mouth or face animation by design.
- **MK-Core** (10 classes): Pure maths and timing: one rate-function family (MKRate curves plus MKRateFunction objects), stagger, pace, path utilities, tracker. No drawing.
- **MK-Director** (1 classes): MKDirector: shot-level scene direction.
- **MK-Filters** (2 classes): Post filters (blur, bloom, grading, vignette) and frame effects.
- **MK-Layout** (6 classes): Layout strategy objects (MKLayout subclasses): flex, grid, tree, rank, force. Pure maths, no drawing.
- **MK-Mobjects** (8 classes): Mobject tree (MKMob), state, graphics helpers, light and particle effect objects.
- **MK-Native** (11 classes): FFI bindings to Cairo, Pango, the Av native library, libcrypto (SHA-256 for the render manifest) and libmkraster (the native rasteriser), plus `MKNativeLibrary`, which resolves a library name over MK_NATIVE_DIR, the image directory, `native/` and the legacy `/downloads/pharo`. `MKRasterLib` checks the library's ABI before the first call. `MKRasterLayout` is the generated Pharo half of the record: `native/mkr2_layout.json` is the one definition, `scripts/gen_abi.py` writes it and `native/mkr2_layout.h`, and the byte writers and the ABI check both read it. Since round 30 the json also carries the round 24 record (`legacy`: `MkrCamera`, `MkrMesh`, `MkrStats` and the eight numbers `mkr_abi` answers), so both records and both ABI lists come out of one definition and `MKRasterLib` holds no layout literals. Needs system libraries.
- **MK-Pipeline** (40 classes): The 3D path: `MKVec3`, camera, parts, meshes, the painter's `MK3DRenderer`, the depth-buffer `MK3DRasterizer` (the reference), `MK3DNativeRasterizer` (the same frame through libmkraster), their shared protocol `MK3DRasterPath`, `MK3DPathSelection` (which path draws, and why), scene templates and the spec render job. The scene template asks the paths in `pathClasses` order and falls back rather than naming one.
- **MK-Props** (19 classes): Prop classes for scenes (MKProp subclasses).
- **MK-Render** (10 classes): Render pipeline: canvas, scene, render tool, encoder, mux and QA probes.
- **MK-Script** (12 classes): Script, builder, text, scene classes and the Arabic video scene collection.
- **Builders**: terminal, bullets, barChart, flow, tree, equation, stack, table, sequence, plot, git, diff, walk, venn, gitAuto and diagram sequence are hand-written small objects (docs/AUTHORING.md); the other builders in MK-Visuals are mechanical bodies.
- **MK-Tech** (3 classes): Technical visuals: dev visuals (terminal, trees, stacks, git, diff), diagrams (flowchart, sequence), charts.
- **MK-Toolkit-Base** (1 classes): MKToolkit: abstract base with the shared helpers of the class-side toolkits.
- **MK-Toolkit-Code** (1 classes): MKCodeTour: pace-tuned code explanation (selection, diff, magic move).
- **MK-Toolkit-Widgets** (4 classes): Widgets (flex, grid, number line), transitions, math visuals, sheets.

Dependencies follow the order in `src/BaselineOfMK`.

## Class hierarchy (inheritance only)
```mermaid
classDiagram
  MKAnim <|-- MKApplyWave
  MKAnim <|-- MKBounceIn
  MKAnim <|-- MKCircumscribe
  MKAnim <|-- MKCreate
  MKAnim <|-- MKDrawBorderThenFill
  MKAnim <|-- MKFadeIn
  MKFadeIn <|-- MKFadeOut
  MKAnim <|-- MKFlash
  MKAnim <|-- MKFocusOn
  MKAnim <|-- MKFollowPath
  MKAnim <|-- MKGrow
  MKAnim <|-- MKIndicate
  MKAnim <|-- MKKeys
  MKAnim <|-- MKPhaseFlow
  MKAnim <|-- MKRecolor
  MKAnim <|-- MKRotate
  MKAnim <|-- MKScaleTo
  MKAnim <|-- MKShift
  MKAnim <|-- MKShowPassingFlash
  MKAnim <|-- MKSpiralIn
  MKAnim <|-- MKTextLerp
  MKAnim <|-- MKTrackTo
  MKAnim <|-- MKTransform
  MKAnim <|-- MKTypewriter
  MKCreate <|-- MKUncreate
  MKAnim <|-- MKWaveText
  MKAnim <|-- MKWiggle
  MKAnim <|-- MKWrite
  MKLottie <|-- MKChar
  MKRateFunction <|-- MKBlockRate
  MKRateFunction <|-- MKComposedRate
  MKRateFunction <|-- MKReversedRate
  MKRateFunction <|-- MKSelectorRate
  MKLayout <|-- MKFlexLayout
  MKLayout <|-- MKForceLayout
  MKLayout <|-- MKGridLayout
  MKLayout <|-- MKRankLayout
  MKLayout <|-- MKTreeLayout
  MKMob <|-- MKLight
  MKMob <|-- MKLightning
  MKMob <|-- MKParticles
  MKMob <|-- MKRipples
  MKMob <|-- MKWaves
  MKProp <|-- MKBeamProp
  MKProp <|-- MKBolt2Prop
  MKProp <|-- MKBoltProp
  MKProp <|-- MKBookProp
  MKProp <|-- MKBurstProp
  MKProp <|-- MKCheckProp
  MKFireProp <|-- MKFire2Prop
  MKProp <|-- MKFireProp
  MKProp <|-- MKGlowProp
  MKProp <|-- MKParadiseProp
  MKProp <|-- MKQRiseProp
  MKProp <|-- MKQuestProp
  MKProp <|-- MKRaysProp
  MKProp <|-- MKRippleProp
  MKProp <|-- MKScaleProp
  MKProp <|-- MKSmoke2Prop
  MKProp <|-- MKSmokeProp
  MKProp <|-- MKWallProp
  MKScene <|-- MKClaimScene
  MKScene <|-- MKListScene
  MKScene <|-- MKQuoteScene
  MKScene <|-- MKTitleScene
  MKToolkit <|-- MKCharts
  MKToolkit <|-- MKDevVisuals
  MKToolkit <|-- MKDiagrams
  MKToolkit <|-- MKMathVisuals
  MKToolkit <|-- MKSheets
  MKToolkit <|-- MKTransitions
  MKToolkit <|-- MKWidgets
```

Other classes inherit from Object (class-side tool sets such as MKStagger, MKPace) or from FFILibrary (MK-Native).

## Object design
- **Rate functions.** One family. `MKRate` holds the curves as class-side selectors (Manim set, CSS, easings.net set, spring); `MKEasing` and `MKEase` were merged into it and removed. `MKRateFunction` is the polymorphic object: `MKSelectorRate` (named curve), `MKReversedRate`, `MKComposedRate`, `MKBlockRate`. Get one with `MKRateFunction named: #smooth:`, `from:` (symbol, block or function), then `reversed` and `then:`. `MKAnim>>rate:` accepts a symbol or an MKRateFunction. Curves are not one class each: a class per curve (60+) was judged too heavy for the benefit.
- **Layouts.** `MKLayout` is an abstract strategy with `compute`. Subclasses: `MKFlexLayout`, `MKGridLayout`, `MKTreeLayout`, `MKRankLayout`, `MKForceLayout`, each built with a class-side constructor (for example `MKGridLayout count:cols:cell:gap:origin:`). The old class-side calls (`MKWidgets flexXs:...`, `MKCharts forceLayout:...`) delegate to them so the gallery is unchanged. Ivars of the layout classes reuse the old parameter names (`g`, `j`, `x0`, `cs`...), which are terse.
- **Animations.** `MKAnim` is a template method: `applyAt:` (final flow: skip before start, compute eased alpha with the rate function and lag) calls the hook `apply:at:` (write mobject state) and `overlayOn:at:` (draw overlay). Hooks are in protocols 'animation hooks' and 'drawing hooks'. Subclasses `MKKeys` and `MKTrackTo` override `applyAt:` itself. Hooks still default to no-ops rather than `subclassResponsibility`, because overlay-only animations do not implement `apply:at:`; splitting MKAnim into state and overlay subclasses would be the next step.
- **MKCameraMove** was an empty placeholder and was removed.
- **Builders (MK-Visuals).** `MKVisual` is the abstract fluent builder; 57 subclasses, one per former class-side builder method (`MKTerminalVisual`, `MKFlowVisual`, `MKBarChartVisual` ...). Old class-side calls on the toolkits delegate to them. MKTerminalVisual, MKBulletsVisual and MKBarChartVisual are hand-written objects with defaults and aliases. `MKNarratedVideo` (MK-Script) is a scene DSL over MKScript/MKBuilder for narrated decks. See docs/AUTHORING.md.
- **Toolkits.** `MKToolkit` (abstract, class side) holds the shared helpers; `MKDevVisuals`, `MKDiagrams`, `MKCharts`, `MKWidgets`, `MKTransitions`, `MKMathVisuals`, `MKSheets` extend it. They were named MKTech..MKTech7 (MKTech=MKDevVisuals, 2=MKDiagrams, 3=MKCharts, 4=MKWidgets, 5=MKTransitions, 6=MKMathVisuals, 7=MKSheets).
- **Props and scenes.** `MKProp` subclasses (19), `MKScene` and 4 subclasses.
- **Protocols.** Assigned by a rule set (scripts/export_tonel.st), then refined: hook protocols, printing, initialization. They are consistent, not reviewed method by method.
- **Rasteriser paths.** `MK3DRasterPath` is abstract: `MK3DRasterizer` (the reference, Pharo) and `MK3DNativeRasterizer` (libmkraster) answer the same protocol, and a path that cannot draw a scene says so through `refusalFor:` (`{part. reason}`) instead of approximating. `MK3DPathSelection` walks the list it is given, takes the first that accepts, and reports the path, the fallback, the part and the reason. A third path starts by subclassing `MK3DRasterPath` and being added to `MK3DSceneTemplate>>pathClasses`.
- **Round notes.** Every round from 25 on has a note under `docs/`, and `docs/INVENTORY.md` section 0a is the index that lists them; a note that is not listed there is not part of the record.
- **Tonel.** `src/` is now the source of truth. Two files are generated and must not be edited by hand: `native/mkr2_layout.h` and `src/MK-Native/MKRasterLayout.class.st`, both from `native/mkr2_layout.json` by `scripts/gen_abi.py` (`--check` fails on drift, and `scripts/build_native.sh` runs it before compiling).

## Known gaps
- Builder bodies were moved verbatim from the old class-side methods, so each builder's inner code is still one long method; splitting them into small collaborating objects is the next step.
- Layout objects hold the algorithms verbatim from the earlier class-side code; they are not split into smaller steps.
- Props and character code were only renamed and documented, not redesigned.
- MKAnim hooks default to no-ops (see above).
- Toolkit limits: docs/INVENTORY.md section 4.
