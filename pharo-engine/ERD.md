# ERD - MK / pharo-engine

Branch **round-23** of `github.com/0qeqwer0-max/Test`, folder `pharo-engine`.

Two things are in this file:

1. **`ERD.svg`** next to this file is the package diagram as an image. Open it in any browser or image viewer; it needs no plugins.

2. This document carries the same graph as Mermaid (renders on GitHub), then a roster of every class in every package, which is the entity detail an ERD is for.

The numbers here were counted by walking the tree on 1 Jan 2027, not copied from the repo's own docs. Where the repo's `ARCHITECTURE.md` disagrees with the tree, this file is right and the disagreement is listed at the end.

## Package graph

An arrow runs from a package to the package that needs it.

```mermaid
flowchart LR
  subgraph ENG["ENGINE - BaselineOfMK"]
    direction LR
    MK_Core["MK-Core<br/>10 classes"]
    MK_Layout["MK-Layout<br/>9 classes"]
    MK_Visuals["MK-Visuals<br/>25 classes"]
    MK_Mobjects["MK-Mobjects<br/>8 classes"]
    MK_Animation["MK-Animation<br/>32 classes"]
    MK_Native["MK-Native<br/>11 classes"]
    MK_Render["MK-Render<br/>10 classes"]
    MK_Toolkit_Base["MK-Toolkit-Base<br/>1 class"]
    MK_Toolkit_Code["MK-Toolkit-Code<br/>3 classes"]
    MK_Tech["MK-Tech<br/>2 classes"]
    MK_Pipeline["MK-Pipeline<br/>41 classes"]
    MK_Tests["MK-Tests<br/>24 classes"]
  end
  subgraph EXT["EXTRAS - BaselineOfMKExtras"]
    direction LR
    MK_Charts["MK-Charts<br/>1 class"]
    MK_Toolkit_Widgets["MK-Toolkit-Widgets<br/>4 classes"]
    MK_Layout_Gallery["MK-Layout-Gallery<br/>3 classes"]
    MK_Visuals_Gallery["MK-Visuals-Gallery<br/>36 classes"]
    MK_Characters["MK-Characters<br/>4 classes"]
    MK_Props["MK-Props<br/>19 classes"]
    MK_Filters["MK-Filters<br/>2 classes"]
    MK_Director["MK-Director<br/>1 class"]
    MK_Audio["MK-Audio<br/>3 classes"]
    MK_Script["MK-Script<br/>13 classes"]
    MK_Extras_Tests["MK-Extras-Tests<br/>5 classes"]
  end
  MK_Core --> MK_Native
  MK_Core --> MK_Mobjects
  MK_Mobjects --> MK_Animation
  MK_Native --> MK_Render
  MK_Animation --> MK_Toolkit_Base
  MK_Toolkit_Base --> MK_Visuals
  MK_Layout --> MK_Visuals
  MK_Toolkit_Base --> MK_Toolkit_Code
  MK_Toolkit_Base --> MK_Tech
  MK_Layout --> MK_Tech
  MK_Visuals --> MK_Pipeline
  MK_Layout --> MK_Pipeline
  MK_Render --> MK_Pipeline
  MK_Toolkit_Base --> MK_Pipeline
  MK_Tech --> MK_Tests
  MK_Core --> MK_Tests
  MK_Animation --> MK_Tests
  MK_Pipeline --> MK_Tests
  MK_Visuals_Gallery -.-> MK_Charts
  MK_Layout -.-> MK_Extras_Tests
  MK_Layout_Gallery -.-> MK_Extras_Tests
  MK_Script -.-> MK_Extras_Tests
  MK_Visuals_Gallery -.-> MK_Extras_Tests
  MK_Visuals_Gallery -.-> MK_Toolkit_Widgets
  MK_Animation -.-> MK_Visuals_Gallery
  MK_Toolkit_Widgets -.-> MK_Visuals_Gallery
  MK_Core -.-> MK_Animation
  MK_Native -.-> MK_Pipeline
  MK_Toolkit_Code -.-> MK_Pipeline
  MK_Visuals -.-> MK_Tech
  MK_Native -.-> MK_Tests
  MK_Toolkit_Code -.-> MK_Tests
  MK_Visuals -.-> MK_Tests
```

Solid arrows are declared in `BaselineOfMK` with `spec requires:`. Dotted arrows are a code reference found by scanning the Tonel bodies (3 or more distinct classes) that the baseline does not declare; they are real coupling, not load order.

## Every package

| Package | Band | Classes | Files | Depends on (classes referenced) | Used by |
|---|---|---:|---:|---|---|
| **MK-Core** | engine | 10 | 11 | - | MK-Tests (4), MK-Animation (3), MK-Characters, MK-Filters, MK-Props, MK-Mobjects, +2 more |
| **MK-Layout** | engine | 9 | 10 | - | MK-Extras-Tests (7), MK-Tech (2), MK-Visuals (2), MK-Charts, MK-Layout-Gallery, MK-Pipeline |
| **MK-Visuals** | engine | 25 | 26 | MK-Tech (2), MK-Layout (2), MK-Mobjects, MK-Toolkit-Base, MK-Animation | MK-Tech (21), MK-Tests (12), MK-Pipeline (3), MK-Extras-Tests (2) |
| **MK-Mobjects** | engine | 8 | 9 | MK-Core, MK-Native | MK-Animation (2), MK-Extras-Tests, MK-Visuals-Gallery, MK-Pipeline, MK-Tests, MK-Toolkit-Base, +2 more |
| **MK-Animation** | engine | 32 | 33 | MK-Core (3), MK-Mobjects (2), MK-Render | MK-Visuals-Gallery (7), MK-Extras-Tests (2), MK-Pipeline (2), MK-Tests (2), MK-Toolkit-Base, MK-Toolkit-Code, +1 more |
| **MK-Native** | engine | 11 | 12 | - | MK-Pipeline (5), MK-Render (4), MK-Tests (3), MK-Mobjects |
| **MK-Render** | engine | 10 | 11 | MK-Native (4), MK-Core | MK-Pipeline (3), MK-Script (2), MK-Animation, MK-Tests |
| **MK-Toolkit-Base** | engine | 1 | 2 | MK-Mobjects, MK-Animation | MK-Visuals-Gallery, MK-Pipeline, MK-Tests, MK-Visuals |
| **MK-Toolkit-Code** | engine | 3 | 4 | MK-Mobjects, MK-Animation, MK-Core | MK-Pipeline (3), MK-Tests (3) |
| **MK-Tech** | engine | 2 | 3 | MK-Visuals (21), MK-Layout (2) | MK-Extras-Tests (2), MK-Visuals-Gallery (2), MK-Tests (2), MK-Visuals (2), MK-Pipeline |
| **MK-Pipeline** | engine | 41 | 42 | MK-Native (5), MK-Render (3), MK-Toolkit-Code (3), MK-Visuals (3), MK-Animation (2), MK-Mobjects, +3 more | MK-Tests (23) |
| **MK-Tests** | engine | 24 | 25 | MK-Pipeline (23), MK-Visuals (12), MK-Core (4), MK-Native (3), MK-Toolkit-Code (3), MK-Animation (2), +4 more | - |
| **MK-Charts** | extras | 1 | 2 | MK-Visuals-Gallery (9), MK-Layout | MK-Extras-Tests, MK-Visuals-Gallery |
| **MK-Toolkit-Widgets** | extras | 4 | 5 | MK-Visuals-Gallery (27), MK-Layout-Gallery (2) | MK-Visuals-Gallery (4), MK-Extras-Tests (2) |
| **MK-Layout-Gallery** | extras | 3 | 4 | MK-Layout | MK-Extras-Tests (3), MK-Toolkit-Widgets (2) |
| **MK-Visuals-Gallery** | extras | 36 | 37 | MK-Animation (7), MK-Toolkit-Widgets (4), MK-Tech (2), MK-Charts, MK-Mobjects, MK-Toolkit-Base | MK-Toolkit-Widgets (27), MK-Extras-Tests (14), MK-Charts (9) |
| **MK-Characters** | extras | 4 | 5 | MK-Core | MK-Director |
| **MK-Props** | extras | 19 | 20 | MK-Core | MK-Director |
| **MK-Filters** | extras | 2 | 3 | MK-Core | - |
| **MK-Director** | extras | 1 | 2 | MK-Characters, MK-Props | - |
| **MK-Audio** | extras | 3 | 4 | - | MK-Extras-Tests |
| **MK-Script** | extras | 13 | 14 | MK-Render (2) | MK-Extras-Tests (3) |
| **MK-Extras-Tests** | extras | 5 | 6 | MK-Visuals-Gallery (14), MK-Layout (7), MK-Layout-Gallery (3), MK-Script (3), MK-Animation (2), MK-Visuals (2), +5 more | - |
| **BaselineOfMK** | engine | 1 | 2 | - | - |
| **BaselineOfMKExtras** | extras | 1 | 2 | BaselineOfMK | - |

## Package detail and class roster

### MK-Core  

`src/MK-Core` - 10 classes

Rate curves and timing primitives. `MKRate` holds the curves as class-side selectors (Manim, CSS, easings.net, spring); `MKRateFunction` is the polymorphic object (`MKSelectorRate`, `MKReversedRate`, `MKComposedRate`, `MKBlockRate`). Also stagger, pace, path maths and a tracker. No drawing.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKBlockRate` | `MKBlockRate.class.st` | MKRateFunction | A rate function defined by a one-argument block, for custom curves. |
| `MKComposedRate` | `MKComposedRate.class.st` | MKRateFunction | Two rate functions in sequence: second value: (first value: t). |
| `MKPace` | `MKPace.class.st` | Object | Narration and typing pace helpers: seconds needed for N words at a given wpm, or N characters at a given cps. |
| `MKPathUtil` | `MKPathUtil.class.st` | Object | Polyline sampling and arc-length helpers used by MKFollowPath and text-along-path. |
| `MKRate` | `MKRate.class.st` | Object | Rate functions (Manim set, CSS, spring and ease families) |
| `MKRateFunction` | `MKRateFunction.class.st` | Object | Abstract rate function object: maps progress 0..1 to eased progress through value: |
| `MKReversedRate` | `MKReversedRate.class.st` | MKRateFunction | Mirrors another rate function: 1 - f(1 - t) |
| `MKSelectorRate` | `MKSelectorRate.class.st` | MKRateFunction | A named curve: forwards value: to the class-side selector of MKRate (for example #smooth: or #outBounce:) |
| `MKStagger` | `MKStagger.class.st` | Object | Computes per-item start delays (1D and grid) in the style of GSAP stagger from/amount/ease |
| `MKTracker` | `MKTracker.class.st` | Object | A mutable number that animations (MKTrackTo) drive and updaters read; the Manim ValueTracker idea. |

### MK-Layout  

`src/MK-Layout` - 9 classes

Layout strategies and the layout engine. `MKLayout` is the abstract strategy with `compute`; `MKFlexLayout`/`MKGridLayout`/`MKTreeLayout`/`MKRankLayout`/`MKForceLayout` are in the extras package MK-Layout-Gallery. `MKGraphvizLayout` and `MKNativeLayout` are the two back ends; `MKPositionsFile` reads/writes pinned positions; `MKLayoutEngine` drives an interactive editor.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKForceLayout` | `MKForceLayout.class.st` | MKLayout | d3-force style simulation layout (many-body repulsion, link springs, centring) |
| `MKGraphvizLayout` | `MKGraphvizLayout.class.st` | Object | Layout strategy that asks Graphviz (dot, neato, fdp or sfdp) for node positions through -Tplain |
| `MKLayout` | `MKLayout.class.st` | Object | Abstract layout strategy |
| `MKLayoutEngine` | `MKLayoutEngine.class.st` | Object | Entry point of the layout layer: MKLayoutEngine fdp layoutIds: ids edges: pairs sizes: dictionary |
| `MKLayoutResult` | `MKLayoutResult.class.st` | Object | Answer of a layout strategy |
| `MKNativeLayout` | `MKNativeLayout.class.st` | Object | Fallback layout strategy that needs no external program: force layout plus an overlap push-apart pass |
| `MKPositionsFile` | `MKPositionsFile.class.st` | Object | The positions file: JSON that stores where every node of a drawing sits |
| `MKRankLayout` | `MKRankLayout.class.st` | MKLayout | Dagre-style rank assignment by longest path; back edges found by DFS are ignored |
| `MKTreeLayout` | `MKTreeLayout.class.st` | MKLayout | Tidy tree layout (Manim graph.py / SageMath): leaves take the next free x on their level, parents sit at the mean of their childr... |

### MK-Visuals  

`src/MK-Visuals` - 25 classes

The fluent builder layer: `MKVisual` plus 24 subclasses, one per builder (terminal, flow, tree, diff, git, table, stack, sequence, cells, bars...). `MKErdVisual` and `MKErdNode` draw the ERD scenes.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKBarsVisual` | `MKBarsVisual.class.st` | MKVisual | sorting bars standing on a baseline at pos; returns the Array of bar mobs
Fluent builder for the bars visual (the former class-si... |
| `MKCellsVisual` | `MKCellsVisual.class.st` | MKVisual | array / memory cells with indices; returns an Array of the cell boxes
Fluent builder for the cells visual (the former class-side... |
| `MKChipVisual` | `MKChipVisual.class.st` | MKVisual | box that fits its text: width = real text width + 1.2*px padding, height = 1.55*px; text centred with real metrics |
| `MKDiagramSequenceVisual` | `MKDiagramSequenceVisual.class.st` | MKVisual | sequence diagram v2 (mermaid svgDraw ideas: activation rectangles on the lifeline, offset 10px per nesting level; self calls draw... |
| `MKDiffVisual` | `MKDiffVisual.class.st` | MKVisual | unified line diff view (LCS): common lines grey, removed red with bar, added green with bar
Fluent builder for the diff visual (t... |
| `MKErdNode` | `MKErdNode.class.st` | Object | One node of an ER diagram, for MKErdVisual: a stable id (letters, digits, underscore only, so it is safe in dot and in JSON), the... |
| `MKErdVisual` | `MKErdVisual.class.st` | MKVisual | Entity-relationship diagram builder (Chen notation) with positions from the layout layer |
| `MKFileTreeVisual` | `MKFileTreeVisual.class.st` | MKVisual | file tree: entries {depth |
| `MKFlowVisual` | `MKFlowVisual.class.st` | MKVisual | mermaid/dagre-style flowchart, top to bottom |
| `MKGitAutoVisual` | `MKGitAutoVisual.class.st` | MKVisual | git graph with automatic layout (mermaid gitGraph idea): commits {id |
| `MKGitVisual` | `MKGitVisual.class.st` | MKVisual | git graph: commits {id |
| `MKLayersVisual` | `MKLayersVisual.class.st` | MKVisual | network layer stack (top layer first): each layer is a bar, a packet dot travels down through all of them (encapsulation) then ba... |
| `MKLinkedVisual` | `MKLinkedVisual.class.st` | MKVisual | linked list: value boxes joined by arrows, ends in null
Fluent builder for the linked visual (the former class-side method MKDevV... |
| `MKPathVisual` | `MKPathVisual.class.st` | MKVisual | draws a (rounded) path with optional arrowhead, revealed at t0
Fluent builder for the path visual (the former class-side method M... |
| `MKPointerVisual` | `MKPointerVisual.class.st` | MKVisual | pointer marker: arrow pointing up at the cell plus its name; a group, move it with MKShift
Fluent builder for the pointer visual... |
| `MKRowBarVisual` | `MKRowBarVisual.class.st` | MKVisual | Fluent builder for the rowBar visual (the former class-side method MKDevVisuals class>>rowBar:) |
| `MKSequenceVisual` | `MKSequenceVisual.class.st` | MKVisual | sequence / request-response diagram: actor boxes, lifelines, arrows with labels, a packet dot travels each arrow |
| `MKStackVisual` | `MKStackVisual.class.st` | MKVisual | call stack drawn bottom up; push/pop times per frame (pop nil = stays)
Fluent builder for the stack visual (the former class-side... |
| `MKTableVisual` | `MKTableVisual.class.st` | MKVisual | table / CSV viewer: first row is the header; hl = {row |
| `MKTerminalVisual` | `MKTerminalVisual.class.st` | MKVisual | Fluent builder for a terminal window |
| `MKTimelineVisual` | `MKTimelineVisual.class.st` | MKVisual | horizontal timeline; milestones {fraction 0..1 |
| `MKTopicTreeVisual` | `MKTopicTreeVisual.class.st` | MKVisual | A topic tree: boxed labels, a tidy layout (leaves take the horizontal slots in order, every parent sits centred over its children... |
| `MKTreeVisual` | `MKTreeVisual.class.st` | MKVisual | draw a tree with treeLayout:; answers node -> screen point.
Fluent builder for the tree visual (the former class-side method MKDe... |
| `MKVisual` | `MKVisual.class.st` | Object | Abstract builder for one technical visual |
| `MKWalkVisual` | `MKWalkVisual.class.st` | MKVisual | gold ring that hops along the node ids (state machine / flow execution), and with paths (a flow's edge points, keyed 'from>to') t... |

### MK-Mobjects  

`src/MK-Mobjects` - 8 classes

The mobject tree. `MKMob` is the base object; `MKState` holds state; `MKGfx` the drawing helpers; `MKLight`, `MKLightning`, `MKParticles`, `MKRipples`, `MKWaves` are effect mobjects.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKGfx` | `MKGfx.class.st` | Object | Low-level drawing helpers on the Athens/Cairo canvas: polygons, segments, discs, glows, linear gradients, colour mixing. |
| `MKLight` | `MKLight.class.st` | MKMob | Light source mobject: a radial glow with optional rays. |
| `MKLightning` | `MKLightning.class.st` | MKMob | Lightning mobject: recursive branching bolts with flicker and flash. |
| `MKMob` | `MKMob.class.st` | Object | Mobject: a drawable node holding polylines or text, with stroke, fill, width, position, scale, rotation, opacity and children |
| `MKParticles` | `MKParticles.class.st` | MKMob | Particle system mobject with presets: sparks, smoke, confetti, snow, rain, burst |
| `MKRipples` | `MKRipples.class.st` | MKMob | Expanding ring ripples mobject. |
| `MKState` | `MKState.class.st` | Object | Per-frame animation state of a mobject (offsets, scale, rotation, opacity, draw fraction, colour mix) |
| `MKWaves` | `MKWaves.class.st` | MKMob | Animated water-wave band mobject. |

### MK-Animation  

`src/MK-Animation` - 32 classes

Animation. `MKAnim` is a template method (`applyAt:` calls the `apply:at:` / `overlayOn:at:` hooks) with 28 subclasses (fade, grow, write, transform, keys, track, wiggle...), plus `MKTimeline` for composition and `MKAudioPulse` for audio-reactive cues.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKAnim` | `MKAnim.class.st` | Object | Abstract animation |
| `MKApplyWave` | `MKApplyWave.class.st` | MKAnim | Travelling wave displacement (Manim ApplyWave). |
| `MKAudioPulse` | `MKAudioPulse.class.st` | MKAnim | Drives a mobject from an MKAudioEnvelope: scale (and optionally opacity) follow the loudness, or, with spectrum: true, each leaf... |
| `MKBounceIn` | `MKBounceIn.class.st` | MKAnim | Letters bounce in. |
| `MKCircumscribe` | `MKCircumscribe.class.st` | MKAnim | Draws a passing outline around a mobject (Manim Circumscribe). |
| `MKCreate` | `MKCreate.class.st` | MKAnim | Draws a mobject outline progressively (Manim Create). |
| `MKDrawBorderThenFill` | `MKDrawBorderThenFill.class.st` | MKAnim | Draws the border, then fills (Manim DrawBorderThenFill). |
| `MKFadeIn` | `MKFadeIn.class.st` | MKAnim | Fades in, optionally with shift and scale (Manim FadeIn). |
| `MKFadeOut` | `MKFadeOut.class.st` | MKFadeIn | Fades out (reverse of MKFadeIn). |
| `MKFlash` | `MKFlash.class.st` | MKAnim | Radial flash lines (Manim Flash). |
| `MKFocusOn` | `MKFocusOn.class.st` | MKAnim | Dims the frame and shrinks a spotlight onto a point (Manim FocusOn). |
| `MKFollowPath` | `MKFollowPath.class.st` | MKAnim | Moves a mobject along a polyline or Catmull-Rom path by arc length, optionally orienting it (Manim MoveAlongPath idea). |
| `MKGrow` | `MKGrow.class.st` | MKAnim | Grows a mobject from a point or its centre (Manim GrowFromCenter). |
| `MKIndicate` | `MKIndicate.class.st` | MKAnim | Pulses scale and colour to draw attention (Manim Indicate: scale 1.2, yellow). |
| `MKKeys` | `MKKeys.class.st` | MKAnim | Keyframe animation on one property (opacity, position, scale, camera) |
| `MKPhaseFlow` | `MKPhaseFlow.class.st` | MKAnim | Moves points through a vector field over time (Manim PhaseFlow idea). |
| `MKRecolor` | `MKRecolor.class.st` | MKAnim | Changes stroke or fill colour to a target. |
| `MKRotate` | `MKRotate.class.st` | MKAnim | Rotates a mobject by an angle. |
| `MKScaleTo` | `MKScaleTo.class.st` | MKAnim | Scales a mobject by a factor. |
| `MKShift` | `MKShift.class.st` | MKAnim | Moves a mobject by or to a point. |
| `MKShow` | `MKShow.class.st` | Object | Scene sequencer with built-in transitions (slide, fade, zoom, wipe, iris). |
| `MKShowPassingFlash` | `MKShowPassingFlash.class.st` | MKAnim | A bright segment travels along the outline (Manim ShowPassingFlash). |
| `MKSpiralIn` | `MKSpiralIn.class.st` | MKAnim | Pieces spiral in to place (Manim SpiralIn). |
| `MKTextLerp` | `MKTextLerp.class.st` | MKAnim | Interpolates between two strings (Motion Canvas textLerp). |
| `MKTimeline` | `MKTimeline.class.st` | Object | Container and scheduler: add mobjects, play animations at times (play:at:, chain:at:, all:at:, sequence:gap:at:, laggedStart:lag:... |
| `MKTrackTo` | `MKTrackTo.class.st` | MKAnim | Animates an MKTracker value between two numbers. |
| `MKTransform` | `MKTransform.class.st` | MKAnim | Morphs one mobject outline into another by resampling both to equal point counts (Manim Transform). |
| `MKTypewriter` | `MKTypewriter.class.st` | MKAnim | Types text with a caret. |
| `MKUncreate` | `MKUncreate.class.st` | MKCreate | Reverse of MKCreate. |
| `MKWaveText` | `MKWaveText.class.st` | MKAnim | Text letters ride a wave. |
| `MKWiggle` | `MKWiggle.class.st` | MKAnim | Rotation wiggle (Manim Wiggle). |
| `MKWrite` | `MKWrite.class.st` | MKAnim | Writes text glyph by glyph (Manim Write). |

### MK-Native  

`src/MK-Native` - 11 classes

FFI bindings: Cairo, Pango, the ffmpeg-side Av library, libcrypto (SHA-256 for the render manifest) and libmkraster. `MKNativeLibrary` resolves a library over `MK_NATIVE_DIR`, the image dir and `native/`. `MKRasterLayout` is the generated Pharo half of the mkr2 record; `MKRasterLib` checks the ABI before the first call.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKAvFormatLib` | `MKAvFormatLib.class.st` | FFILibrary | FFI binding to libavformat. |
| `MKAvLib` | `MKAvLib.class.st` | FFILibrary | FFI binding to libmkav (project C library for encode, mux, decode, rms). |
| `MKAvUtilLib` | `MKAvUtilLib.class.st` | FFILibrary | FFI binding to libavutil. |
| `MKCairoLib` | `MKCairoLib.class.st` | FFILibrary | FFI binding to libcairo. |
| `MKCryptoLib` | `MKCryptoLib.class.st` | FFILibrary | FFI binding to the SHA-256 of libcrypto (OpenSSL) |
| `MKNativeLibrary` | `MKNativeLibrary.class.st` | Object | Finds a native shared library by file name, without a hardcoded path |
| `MKPango` | `MKPango.class.st` | Object | Pango text rendering to a Form (used for Arabic and monospace text). |
| `MKPangoCairoLib` | `MKPangoCairoLib.class.st` | FFILibrary | FFI binding to libpangocairo. |
| `MKPangoLib` | `MKPangoLib.class.st` | FFILibrary | FFI binding to libpango. |
| `MKRasterLayout` | `MKRasterLayout.class.st` | Object | Generated by scripts/gen_abi.py from native/mkr2_layout.json |
| `MKRasterLib` | `MKRasterLib.class.st` | FFILibrary | FFI binding to libmkraster (native/mkraster.cpp), the C++ rasteriser |

### MK-Render  

`src/MK-Render` - 10 classes

The render pipeline: `MKNCanvas` (Cairo + Pango per frame), `MKNScene`, `MKNRenderTool`, `MKEncoder`, `MKMux`, the `MKQA`/`MKProbe` checks, `MKEdge`, `MKRender`, `MKSilence`.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKEdge` | `MKEdge.class.st` | Object | Counts bright edge pixels in a frame buffer (margin and step settings) to detect content touching the frame edge. |
| `MKEncoder` | `MKEncoder.class.st` | Object | H.264 encoder through libmkav. |
| `MKMux` | `MKMux.class.st` | Object | Muxes video and audio through libmkav. |
| `MKNCanvas` | `MKNCanvas.class.st` | Object | Native canvas wrapper over Athens/Cairo: surface, shapes, text, rounded rectangles, Arabic glyph forms, progress bars. |
| `MKNRenderTool` | `MKNRenderTool.class.st` | Object | Renders scenes (or a toolkit timeline) to H.264 through an ffmpeg pipe, applying MKPostFx when installed. |
| `MKNScene` | `MKNScene.class.st` | Object | A scene = seconds plus a paint block, used by the native renderer. |
| `MKProbe` | `MKProbe.class.st` | Object | Reads container metadata with libavformat. |
| `MKQA` | `MKQA.class.st` | Object | Checks a rendered video against its build specs (parseSpecs, parseScenes, sceneCount, specColorCount, nearPx:, between:). |
| `MKRender` | `MKRender.class.st` | Object | Render driver for a scenes file plus audio to an output file (instance variables scenesFile, audio, out, video, log). |
| `MKSilence` | `MKSilence.class.st` | Object | Reads the RMS of an audio file in 10 ms hops through libmkav so silences can be found. |

### MK-Toolkit-Base  

`src/MK-Toolkit-Base` - 1 classes

`MKToolkit`, the abstract class-side toolkit holding the helpers the other toolkits share.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKToolkit` | `MKToolkit.class.st` | Object | Abstract base for the class-side technical-visual toolkits |

### MK-Toolkit-Code  

`src/MK-Toolkit-Code` - 3 classes

Code-explanation tooling: `MKCodeTour` (selection, diff, magic move), `MKArrayTrack` and `MKRefTrack` (per-token tracks).

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKArrayTrack` | `MKArrayTrack.class.st` | Object | Array state track for code lessons: one cell per value, a highlighted compared pair with a comparison chip, animated swaps, a shr... |
| `MKCodeTour` | `MKCodeTour.class.st` | Object | Code explanation builder: types code at a pace, dims other lines, adds selections, token marks, callouts, value badges, squiggles... |
| `MKRefTrack` | `MKRefTrack.class.st` | Object | Reference and copy memory track for code lessons: one box per memory location, each variable name a tag with an arrow into its box |

### MK-Tech  

`src/MK-Tech` - 2 classes

The two dev/technical toolkits that stayed in the engine: `MKDevVisuals` (terminal, trees, stacks, git, diff) and `MKDiagrams` (flowchart, sequence). `MKCharts` moved to extras in round 39.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKDevVisuals` | `MKDevVisuals.class.st` | MKToolkit | Developer visuals: terminal, file tree, call stack, array cells, pointers, linked lists, sequence diagram v1, git graph, diff vie... |
| `MKDiagrams` | `MKDiagrams.class.st` | MKToolkit | Diagrams: dagre-style flowchart, state-machine walk, table viewer, layers, timeline, sequence diagram v2 and auto git graph, roun... |

### MK-Pipeline  

`src/MK-Pipeline` - 41 classes

The largest package and the entry point of the product. The 3D path (`MKVec3`, `MK3DCamera`, `MK3DPart`, `MK3DMesh`, `MK3DMeshEditor`, `MK3DRenderer`, `MK3DRasterizer`, `MK3DNativeRasterizer`, `MK3DMixedRasterizer`, `MK3DRasterPath`, `MK3DPathSelection`, `MK3DSceneTemplate`), the JSON spec system (`MKVideoSpec`, `MKSpecValidator`, `MKSpecRenderJob`, `MKSpecFrameMemo`, `MKManifest`, `MKFrameHash`, `MKJsonSafe`), the scene templates (title, outro, terminal, table, tree, flow, code tour, code diff, ERD build-up/highlight/move/pinned), `MKErdModel`, `MKSqlSchemaImporter`, `MKObjLoader`, `MK3DTexture`, `MKAutoTiming`.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MK3DCamera` | `MK3DCamera.class.st` | Object |  |
| `MK3DFace` | `MK3DFace.class.st` | Object |  |
| `MK3DKit` | `MK3DKit.class.st` | Object | A part library and one product assembled from it: a 35 mm rangefinder camera built entirely from the
engine's own parametric prim... |
| `MK3DMesh` | `MK3DMesh.class.st` | Object | A polygon mesh in model space: vertices (MKVec3) and faces (arrays of three or more 1-based vertex
indices, counter-clockwise see... |
| `MK3DMeshEditor` | `MK3DMeshEditor.class.st` | Object | General triangle mesh editing inside the engine, the Smalltalk twin of scripts/mesh_edit.py and the panel
helpers of scripts/asse... |
| `MK3DMixedRasterizer` | `MK3DMixedRasterizer.class.st` | MK3DRasterPath |  |
| `MK3DModel` | `MK3DModel.class.st` | Object | A product as parts |
| `MK3DNativeRasterizer` | `MK3DNativeRasterizer.class.st` | MK3DRasterPath | The native half of the depth path: the same frame as MK3DRasterizer, filled in C++.

MK3DRasterizer is the reference |
| `MK3DPart` | `MK3DPart.class.st` | Object | One solid of a product: a mesh, where it sits, how it is turned, the direction it travels when the
product explodes, and how it i... |
| `MK3DPathSelection` | `MK3DPathSelection.class.st` | Object | Which rasteriser path a scene is drawn with, and why.

A selection holds the paths in the order they are tried, plus whether it i... |
| `MK3DRasterPath` | `MK3DRasterPath.class.st` | Object | Abstract depth rasteriser path: the protocol a scene asks for, so a scene never has to name one.
MK3DRasterizer (the reference, i... |
| `MK3DRasterizer` | `MK3DRasterizer.class.st` | MK3DRasterPath | A per-pixel rasteriser: the same parts, camera and shading as MK3DRenderer, but every triangle is
filled into a 32-bit ARGB buffe... |
| `MK3DRenderer` | `MK3DRenderer.class.st` | Object |  |
| `MK3DSceneTemplate` | `MK3DSceneTemplate.class.st` | MKSceneTemplate |  |
| `MK3DTexture` | `MK3DTexture.class.st` | Object | An image texture with a mip chain, for the depth rasteriser |
| `MKAutoTiming` | `MKAutoTiming.class.st` | Object | Timing rules in one place, so scene lengths follow the content (text length, number of shapes) and nobody types seconds by hand |
| `MKCodeDiffTemplate` | `MKCodeDiffTemplate.class.st` | MKSceneTemplate | Spec scene kind diff: old code morphs into new code (changed tokens animate) |
| `MKCodeTourTemplate` | `MKCodeTourTemplate.class.st` | MKSceneTemplate | Spec scene kind codeTour: code typed in, then steps that highlight line ranges, say a sentence, mark tokens or show values, plus... |
| `MKErdBuildUpTemplate` | `MKErdBuildUpTemplate.class.st` | MKErdSceneTemplate | Spec scene kind erdBuildUp: the diagram appears shape by shape |
| `MKErdHighlightTemplate` | `MKErdHighlightTemplate.class.st` | MKErdSceneTemplate | Spec scene kind erdHighlight: the diagram with white rings around the named entities or relationships and a caption written from... |
| `MKErdModel` | `MKErdModel.class.st` | Object | An ER model as an object: entities, attributes (id, single, derived, multi, composite), relationships (cardinalities, identifying... |
| `MKErdMoveTemplate` | `MKErdMoveTemplate.class.st` | MKErdSceneTemplate | Spec scene kind erdMove: nodes moved by numbers (nudge: by:) and pinned |
| `MKErdPinnedTemplate` | `MKErdPinnedTemplate.class.st` | MKErdSceneTemplate | Spec scene kind erdPinned: shows the pinned entries of the positions file as JSON lines, generated from the file |
| `MKErdSceneTemplate` | `MKErdSceneTemplate.class.st` | MKSceneTemplate | Base of the ER scene kinds: builds an MKErdVisual from the spec model with the base positions file, and draws highlight rings. |
| `MKFlowSceneTemplate` | `MKFlowSceneTemplate.class.st` | MKSceneTemplate | Spec scene kind flow: one or more flow diagrams, optionally walked through as the path of execution |
| `MKFrameHash` | `MKFrameHash.class.st` | Object | Hashes bytes for the render manifest |
| `MKJsonSafe` | `MKJsonSafe.class.st` | Object | Makes a dictionary tree safe to write as JSON: copies every array and string so no object is shared (STON's writer rejects shared... |
| `MKManifest` | `MKManifest.class.st` | Object | The provenance manifest of one rendered video: which spec file, which engine sources, which output file, and a digest of every fr... |
| `MKObjLoader` | `MKObjLoader.class.st` | Object | Reads a Wavefront OBJ file into an MK3DMesh: v lines become vertices, f lines become faces of any
vertex count (quads and n-gons... |
| `MKOutroTemplate` | `MKOutroTemplate.class.st` | MKSceneTemplate | Spec scene kind outro: one closing line. |
| `MKSceneTemplate` | `MKSceneTemplate.class.st` | Object | A scene made from the spec: one subclass per kind (title, erdBuildUp, erdHighlight, erdMove, erdPinned, outro), looked up by kind |
| `MKSpecFrameMemo` | `MKSpecFrameMemo.class.st` | Object | Conservative static-frame detector for spec scenes |
| `MKSpecRenderJob` | `MKSpecRenderJob.class.st` | Object | One spec-render worker |
| `MKSpecValidator` | `MKSpecValidator.class.st` | Object | Checks a video spec file before any render: file and JSON, format and version, frame size and fps, every scene (kind, required an... |
| `MKSqlSchemaImporter` | `MKSqlSchemaImporter.class.st` | Object | Reads SQL DDL (T-SQL as in examples/tsql/corrected.sql) and answers an MKErdModel: tables become entities, primary key columns id... |
| `MKTableSceneTemplate` | `MKTableSceneTemplate.class.st` | MKSceneTemplate | Spec scene kind table: a table of rows with optional highlighted cells |
| `MKTerminalSceneTemplate` | `MKTerminalSceneTemplate.class.st` | MKSceneTemplate | Spec scene kind terminal: lines typed in a terminal window |
| `MKTitleTemplate` | `MKTitleTemplate.class.st` | MKSceneTemplate | Spec scene kind title: big text (default: the spec title) and a subtitle (default: the model summary). |
| `MKTreeSceneTemplate` | `MKTreeSceneTemplate.class.st` | MKSceneTemplate | Spec scene kind tree: a topic tree with a tidy layout and a staged reveal |
| `MKVec3` | `MKVec3.class.st` | Object | A 3D vector: a position or a direction |
| `MKVideoSpec` | `MKVideoSpec.class.st` | Object | One video described by data: a title, an MKErdModel, layout and positions file paths, output path, frame size, fps and a list of... |

### MK-Tests  

`src/MK-Tests` - 24 classes

SUnit suite for the engine packages (24 test classes, 23 test cases plus one fixture `MKFakeErdEntity`).

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MK3DAbiTest` | `MK3DAbiTest.class.st` | TestCase | The mkr2 record has one definition since round 29: native/mkr2_layout.json, turned into the C header
native/mkr2_layout.h and the... |
| `MK3DBandTest` | `MK3DBandTest.class.st` | TestCase | The acceptance tests for the round 27 per-pixel band.

The band is a narrow window on the reflected view direction, so evaluating... |
| `MK3DDirectTest` | `MK3DDirectTest.class.st` | TestCase | The acceptance tests for the round 27 direct write.

Round 25's native path filled a ByteArray, that became a Bitmap, and Athens... |
| `MK3DLookTest` | `MK3DLookTest.class.st` | TestCase | The acceptance tests for the round 26 look terms: the baked ambient occlusion, the template contact
shadow and the background gri... |
| `MK3DMeshEditorTest` | `MK3DMeshEditorTest.class.st` | TestCase | Tests for MK3DMeshEditor: selectors, subdivide, exact plane clipping (the fix for ragged centroid cuts), panels,
cylinder walls,... |
| `MK3DMixedTest` | `MK3DMixedTest.class.st` | TestCase | The per part route: the parts the native path accepts drawn by it, the parts it refuses drawn by the
reference path, into one fra... |
| `MK3DNativeTest` | `MK3DNativeTest.class.st` | TestCase | The acceptance test for the native depth path: the same scene through MK3DRasterizer and through
MK3DNativeRasterizer, compared w... |
| `MK3DPathTest` | `MK3DPathTest.class.st` | TestCase | The acceptance tests for the rasteriser path protocol and the automatic choice.

The depth path has two implementations of the sa... |
| `MK3DRigTest` | `MK3DRigTest.class.st` | TestCase | The round 34 scene asset: the rig kit and the spec built on it.

These are guards on the asset, not on the engine |
| `MK3DRotatedTest` | `MK3DRotatedTest.class.st` | TestCase | The pure path's flat fill: a part whose rotation is not zero.

MK3DRasterizer>>raster:explode: has two shading routes |
| `MK3DTest` | `MK3DTest.class.st` | TestCase | Tests for the software 3D layer in MK-Pipeline: vector arithmetic and rotation, the procedural meshes,
the camera projection and... |
| `MKArrayTrackTest` | `MKArrayTrackTest.class.st` | TestCase | Tests for the array state track used by code lessons: cell geometry, the end marker of the active range, swaps, the bound badge,... |
| `MKDiffTest` | `MKDiffTest.class.st` | TestCase | SUnit tests for the token LCS used by the code diff animation (MKTimeline>>tokenLcs:with:). |
| `MKFakeErdEntity` | `MKFakeErdEntity.class.st` | Object | Stands in for the user's ERDEntity in tests: MKErdModel fromErdEntities: only needs name, isWeak, attributes and relationships (t... |
| `MKFlowWalkTest` | `MKFlowWalkTest.class.st` | TestCase | Tests for the execution-path walk over a flow diagram: the layout keeps the points of every edge, the walk lights each node and t... |
| `MKManifestTest` | `MKManifestTest.class.st` | TestCase | Tests for the round 24 provenance manifest and the library resolution: the search order of MKNativeLibrary, the SHA-256 frame dig... |
| `MKPaceTest` | `MKPaceTest.class.st` | TestCase | SUnit tests for MKPace (narration and typing durations) and MKStagger (delay distribution). |
| `MKPipelineTest` | `MKPipelineTest.class.st` | TestCase | Tests for MK-Pipeline: the SQL importer (entities, link tables, foreign keys, attribute kinds, warnings), the model JSON round tr... |
| `MKRateFunctionTest` | `MKRateFunctionTest.class.st` | TestCase | SUnit tests for the rate function objects: lookup, reversal, composition, block curves and the merged MKRate curve set. |
| `MKRateTest` | `MKRateTest.class.st` | TestCase | SUnit tests for the pure rate functions in MKRate: endpoints, monotonicity and name lookup. |
| `MKRefTrackTest` | `MKRefTrackTest.class.st` | TestCase | Tests for the reference / copy memory track used by code lessons: which names point at the same box, the box growing when a secon... |
| `MKSmokeTest` | `MKSmokeTest.class.st` | TestCase | Smoke test without rendering: a timeline with one mobject and a fade animation reports a positive end time |
| `MKTopicTreeTest` | `MKTopicTreeTest.class.st` | TestCase | Tests for the topic tree: the tidy layout (leaves in order, parents centred over their children, one depth per level, the whole t... |
| `MKVisualTest` | `MKVisualTest.class.st` | TestCase | SUnit tests for the builder objects (MKVisual subclasses): the fluent API and the old class-side call give the same timeline leng... |

### MK-Charts  

`extras/src/MK-Charts` - 1 classes

`MKCharts`, the chart toolkit (axes, bars, donut, plot, network, probability tree), sitting on the MK-Visuals-Gallery builders.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKCharts` | `MKCharts.class.st` | MKToolkit | Charts and graphs: nice ticks (d3 style), axes, function plot, brace, number badge, underline, bar chart, bullets, force layout a... |

### MK-Toolkit-Widgets  

`extras/src/MK-Toolkit-Widgets` - 4 classes

`MKWidgets` (flex, grid, number line), `MKTransitions`, `MKMathVisuals`, `MKSheets`.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKMathVisuals` | `MKMathVisuals.class.st` | MKToolkit | Maths visuals: equations with fractions and superscripts, matrices, matrix times vector, probability tree, algebra solving chain,... |
| `MKSheets` | `MKSheets.class.st` | MKToolkit | Spreadsheet visual: grid with headers, cell values, formula bar and range boxes. |
| `MKTransitions` | `MKTransitions.class.st` | MKToolkit | Scene transitions and title elements: wipe, iris, push slide (moves both scenes), cross fade, scene stitcher with Remotion-style... |
| `MKWidgets` | `MKWidgets.class.st` | MKToolkit | UI-style widgets: grid and flex positions, cards, counters, progress bars, donut charts and line trackers. |

### MK-Layout-Gallery  

`extras/src/MK-Layout-Gallery` - 3 classes

`MKFlexLayout`, `MKGridLayout` and `MKLayoutEditor`: the layout strategies and the editor UI that the engine no longer loads.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKFlexLayout` | `MKFlexLayout.class.st` | MKLayout | CSS-flex style row layout (justify start, center, end, between, around) |
| `MKGridLayout` | `MKGridLayout.class.st` | MKLayout | Row-major grid (Manim arrange_in_grid logic) |
| `MKLayoutEditor` | `MKLayoutEditor.class.st` | Object | Roassal editor for a layout: draggable nodes at the positions of an MKErdVisual build, edges that follow them, a dashed frame gui... |

### MK-Visuals-Gallery  

`extras/src/MK-Visuals-Gallery` - 36 classes

The 36 gallery-only builders (badges, cards, bullets, charts, matrices, sheets, transitions, underlines...). The biggest extras package.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKAxesVisual` | `MKAxesVisual.class.st` | MKVisual | Fluent builder for the axes visual (the former class-side method MKCharts class>>axes:) |
| `MKBadgeVisual` | `MKBadgeVisual.class.st` | MKVisual | numbered circle badge (1, 2, 3 ...) for step markers
Fluent builder for the badge visual (the former class-side method MKCharts c... |
| `MKBarChartVisual` | `MKBarChartVisual.class.st` | MKVisual | Fluent builder for a bar chart with d3-style nice y ticks; bars grow from the baseline one after another and value labels sit on... |
| `MKBraceVisual` | `MKBraceVisual.class.st` | MKVisual | curly brace between p and q (Manim Brace idea: hooked ends, a straight run, and a tip in the middle; sd = +1 draws it on the left... |
| `MKBracketsVisual` | `MKBracketsVisual.class.st` | MKVisual | square brackets around a w x h block centred at p
Fluent builder for the brackets visual (the former class-side method MKMathVisu... |
| `MKBulletsVisual` | `MKBulletsVisual.class.st` | MKVisual | Fluent builder for a bullet list reveal |
| `MKCardVisual` | `MKCardVisual.class.st` | MKVisual | card: rounded box, gold title, grey body line |
| `MKCellAtVisual` | `MKCellAtVisual.class.st` | MKVisual | Fluent builder for the cellAt visual (the former class-side method MKSheets class>>cellAt:) |
| `MKChartAxesVisual` | `MKChartAxesVisual.class.st` | MKVisual | axes with d3-style nice ticks and tick labels |
| `MKCounterVisual` | `MKCounterVisual.class.st` | MKVisual | number counting up with ease-out; every shown value is its own label with a hard cut window (about 20 steps per second)
Fluent bu... |
| `MKCrossFadeVisual` | `MKCrossFadeVisual.class.st` | MKVisual | Remotion fade presentation: outgoing scene opacity 1 to 0 while the incoming goes 0 to 1 over the same time |
| `MKDonutVisual` | `MKDonutVisual.class.st` | MKVisual | donut chart |
| `MKEquationVisual` | `MKEquationVisual.class.st` | MKVisual | Equation reveal |
| `MKFormulaBarVisual` | `MKFormulaBarVisual.class.st` | MKVisual | formula bar: fx badge and a monospace formula, shown in [t, t1)
Fluent builder for the formulaBar visual (the former class-side m... |
| `MKIntervalVisual` | `MKIntervalVisual.class.st` | MKVisual | interval on a number line: thick segment, hollow end = open, filled end = closed |
| `MKIrisVisual` | `MKIrisVisual.class.st` | MKVisual | circle that grows from the centre to cover the frame (scale 40), then the panel disappears; cut at t + du/2
Fluent builder for th... |
| `MKLineTrackerVisual` | `MKLineTrackerVisual.class.st` | MKVisual | line plot plus a tracker dot that rides the curve, with a vertical guide line that follows it (guide is drawn as segments, hard c... |
| `MKLowerThirdVisual` | `MKLowerThirdVisual.class.st` | MKVisual | lower third: accent bar slides in from the left, name and role fit their text, everything leaves after du seconds |
| `MKMatVecVisual` | `MKMatVecVisual.class.st` | MKVisual | matrix times vector, step by step: for each row the row is boxed, the sum of products is written under the equation, and the resu... |
| `MKMatrixBlockVisual` | `MKMatrixBlockVisual.class.st` | MKVisual | brackets and centred entries of a plain grid (no highlight)
Fluent builder for the matrixBlock visual (the former class-side meth... |
| `MKMatrixVisual` | `MKMatrixVisual.class.st` | MKVisual | matrix with square brackets (Manim Matrix: bracket + entries on a grid; Manim default h_buff 1.3, v_buff 0.8 in text heights) |
| `MKNetworkVisual` | `MKNetworkVisual.class.st` | MKVisual | network graph laid out by forceLayout: |
| `MKNumberLineVisual` | `MKNumberLineVisual.class.st` | MKVisual | number line (Manim NumberLine idea: ticks every st, longer ticks plus a label on multiples of mj, arrow tip at the right end) |
| `MKPlotVisual` | `MKPlotVisual.class.st` | MKVisual | function graph drawn on with MKCreate (Manim Create); 160 samples |
| `MKProbTreeVisual` | `MKProbTreeVisual.class.st` | MKVisual | probability tree, 2 levels |
| `MKProgressVisual` | `MKProgressVisual.class.st` | MKVisual | progress bar: track + fill that grows from the left, with a counting percentage on the right
Fluent builder for the progress visu... |
| `MKPushSlideVisual` | `MKPushSlideVisual.class.st` | MKVisual | Remotion slide presentation: the incoming scene starts one frame width away (v = unit direction of travel, e.g |
| `MKRangeBoxVisual` | `MKRangeBoxVisual.class.st` | MKVisual | coloured box around a range of cells (a, b = {row |
| `MKSheetVisual` | `MKSheetVisual.class.st` | MKVisual | spreadsheet grid (Manim Table idea: rows and columns of text with lines between, header row and row numbers) |
| `MKSolveChainVisual` | `MKSolveChainVisual.class.st` | MKVisual | algebra solving chain: each step = {equation text |
| `MKStitchVisual` | `MKStitchVisual.class.st` | MKVisual | scene stitcher with Remotion TransitionSeries timing: each next scene starts when the previous hold ends minus the transition tim... |
| `MKTitleCardVisual` | `MKTitleCardVisual.class.st` | MKVisual | big title with a growing gold underline and a smaller subtitle
Fluent builder for the titleCard visual (the former class-side met... |
| `MKTokenFlyVisual` | `MKTokenFlyVisual.class.st` | MKVisual | copy of a code token that flies from its place in the code to a diagram box (code to diagram morph feel): label appears at p0, gl... |
| `MKUnderlineVisual` | `MKUnderlineVisual.class.st` | MKVisual | hand-drawn style underline that draws on (wavy)
Fluent builder for the underline visual (the former class-side method MKCharts cl... |
| `MKVennVisual` | `MKVennVisual.class.st` | MKVisual | Venn diagram |
| `MKWipeVisual` | `MKWipeVisual.class.st` | MKVisual | Remotion wipe idea (clip polygon swept across the frame), done as a full-frame cover panel with a gold leading edge that crosses... |

### MK-Characters  

`extras/src/MK-Characters` - 4 classes

`MKLottie` (Lottie player), `MKChar` (its subclass), `MKCharData`, `MKCharPlayer`. No mouth or face animation, by design.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKChar` | `MKChar.class.st` | MKLottie | Character skeleton: bones with parents, shapes (rounded rects, ellipses), rim outline and glow |
| `MKCharData` | `MKCharData.class.st` | Object | Constant tables for the mascot: walkTable and standPose. |
| `MKCharPlayer` | `MKCharPlayer.class.st` | Object | Procedural motion player for an MKChar: walk, point, nod, hop, cover, flinch and a gesture table (2-link IK) |
| `MKLottie` | `MKLottie.class.st` | Object | Mini Lottie player: linear keyframes, parent chains, rounded rects, ellipses, fill and emulated stroke, opacity |

### MK-Props  

`extras/src/MK-Props` - 19 classes

`MKProp` and 18 subclasses: scene props (fire, smoke, bolts, glow, rays, ripples, book, check, wall...).

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKBeamProp` | `MKBeamProp.class.st` | MKProp | Light beam from above. |
| `MKBolt2Prop` | `MKBolt2Prop.class.st` | MKProp | Branching bolt v2 with screen flash. |
| `MKBoltProp` | `MKBoltProp.class.st` | MKProp | Lightning bolt flash prop (v3). |
| `MKBookProp` | `MKBookProp.class.st` | MKProp | Book descending with a bounce (revelation). |
| `MKBurstProp` | `MKBurstProp.class.st` | MKProp | Burst of particles. |
| `MKCheckProp` | `MKCheckProp.class.st` | MKProp | Bubble with a false check mark. |
| `MKFire2Prop` | `MKFire2Prop.class.st` | MKFireProp | Fire v2 with heat ramp and embers. |
| `MKFireProp` | `MKFireProp.class.st` | MKProp | Fire prop with flame tongues, flicker and embers. |
| `MKGlowProp` | `MKGlowProp.class.st` | MKProp | Heart glow prop. |
| `MKParadiseProp` | `MKParadiseProp.class.st` | MKProp | Paradise prop: rays, swaying trees, river, sparkles. |
| `MKProp` | `MKProp.class.st` | Object | Abstract staged prop: a procedural drawing with an envelope in time (fade and pop-in) |
| `MKQRiseProp` | `MKQRiseProp.class.st` | MKProp | Question marks rising from a head. |
| `MKQuestProp` | `MKQuestProp.class.st` | MKProp | Question marks popping up in a staggered chain. |
| `MKRaysProp` | `MKRaysProp.class.st` | MKProp | God rays with flash ring. |
| `MKRippleProp` | `MKRippleProp.class.st` | MKProp | Phase-shifted ring ripples. |
| `MKScaleProp` | `MKScaleProp.class.st` | MKProp | Scales (balance) prop with a damped beam swing. |
| `MKSmoke2Prop` | `MKSmoke2Prop.class.st` | MKProp | Smoke v2. |
| `MKSmokeProp` | `MKSmokeProp.class.st` | MKProp | Smoke puffs prop (v3). |
| `MKWallProp` | `MKWallProp.class.st` | MKProp | Brick wall prop (stubbornness), bricks bounce in. |

### MK-Filters  

`extras/src/MK-Filters` - 2 classes

`MKPostFx` (blur, bloom, grading, vignette) and `MKFx`, the frame effects.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKFx` | `MKFx.class.st` | Object | Per-scene fade in/out and Ken Burns drift for the narrated-video pipeline. |
| `MKPostFx` | `MKPostFx.class.st` | Object | Whole-frame filters applied by the renderer: blur, bloom, colour grade and vignette, each optionally masked to a rectangle. |

### MK-Director  

`extras/src/MK-Director` - 1 classes

`MKDirector`: shot-level scene direction over characters and props.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKDirector` | `MKDirector.class.st` | Object | Scene abstraction layer: reads narration word timings and a brief, applies keyword and phrase rules and emits intents (point, nod... |

### MK-Audio  

`extras/src/MK-Audio` - 3 classes

`MKAudioEnvelope` (WAV loudness and spectrum), `MKSilenceTrimmer`, `MKEdgeTTS` (the TTS wrapper is documented as unverified).

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKAudioEnvelope` | `MKAudioEnvelope.class.st` | Object | Loudness and spectrum of a PCM16 WAV file, read straight from the file, so visuals can follow a voice or music |
| `MKEdgeTTS` | `MKEdgeTTS.class.st` | Object | Wrapper around the edge-tts command-line voice |
| `MKSilenceTrimmer` | `MKSilenceTrimmer.class.st` | Object | Trims silence from a WAV file |

### MK-Script  

`extras/src/MK-Script` - 13 classes

The scene DSL: `MKScript`, `MKBuilder`, `MKText`, `MKWords`, `MKAlign`, `MKBackdrop`, `MKAM`, `MKNarratedVideo`, and the scene classes `MKScene`, `MKTitleScene`, `MKListScene`, `MKQuoteScene`, `MKClaimScene`.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKAM` | `MKAM.class.st` | Object | Scene collection for an Arabic video: registers text specs, addScene:draw:, title:sub:secs:, theme colours. |
| `MKAlign` | `MKAlign.class.st` | Object | Aligns script words to recognised words and spreads times over scenes. |
| `MKBackdrop` | `MKBackdrop.class.st` | Object | Paints the background and the caption pill for narrated scenes. |
| `MKBuilder` | `MKBuilder.class.st` | Object | Builds MKScene objects from script text and word timings. |
| `MKClaimScene` | `MKClaimScene.class.st` | MKScene | Narrated claim scene. |
| `MKListScene` | `MKListScene.class.st` | MKScene | Narrated list scene. |
| `MKNarratedVideo` | `MKNarratedVideo.class.st` | Object | Declarative scene script for narrated videos (tested with Arabic narration) on top of MKScript and MKBuilder |
| `MKQuoteScene` | `MKQuoteScene.class.st` | MKScene | Narrated quote scene. |
| `MKScene` | `MKScene.class.st` | Object | Abstract narrated scene |
| `MKScript` | `MKScript.class.st` | Object | Parses the script text into scenes. |
| `MKText` | `MKText.class.st` | Object | Text clean-up and normalisation helpers for narration alignment. |
| `MKTitleScene` | `MKTitleScene.class.st` | MKScene | Narrated title scene. |
| `MKWords` | `MKWords.class.st` | Object | Narration word list with start times (from whisper output). |

### MK-Extras-Tests  

`extras/src/MK-Extras-Tests` - 5 classes

SUnit suite for the extras packages (4 test classes plus a layout engine test).

| Class | File | Superclass | What it does |
|---|---|---|---|
| `MKAudioEnvelopeTest` | `MKAudioEnvelopeTest.class.st` | TestCase | SUnit tests for MKAudioEnvelope (synthetic samples: silence, a 440 Hz tone, a WAV round trip) and MKAudioPulse. |
| `MKLayoutEngineTest` | `MKLayoutEngineTest.class.st` | TestCase | SUnit tests for the layout layer (MKLayoutResult, MKGraphvizLayout plain parsing and conversion, MKLayoutEngine fallback, MKPosit... |
| `MKLayoutTest` | `MKLayoutTest.class.st` | TestCase | SUnit tests for the pure layout and chart maths: tidy tree layout, dagre-style ranking, flex and grid placement, nice axis ticks,... |
| `MKNarratedVideoTest` | `MKNarratedVideoTest.class.st` | TestCase | SUnit tests for the narrated scene DSL: script text, scene count and the build step with a small words fixture. |
| `MKVisualExtrasTest` | `MKVisualExtrasTest.class.st` | TestCase | The MKVisualTest methods whose subject moved to extras/: the chart, widget and gallery visuals
(MKCharts, MKMathVisuals, MKBullet... |

### BaselineOfMK  

`src/BaselineOfMK` - 1 classes

Metacello baseline for the engine: declares the 12 engine packages, their `requires:` and the groups Core / Tests / default.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `BaselineOfMK` | `BaselineOfMK.class.st` | BaselineOf | Metacello baseline for the Montage Kit (MK) |

### BaselineOfMKExtras  

`extras/src/BaselineOfMKExtras` - 1 classes

Metacello baseline for the extras: declares the 11 extras packages. It uses load ORDER, not `requires:`, because the packages it depends on belong to BaselineOfMK, which is loaded first.

| Class | File | Superclass | What it does |
|---|---|---|---|
| `BaselineOfMKExtras` | `BaselineOfMKExtras.class.st` | BaselineOf | Metacello baseline for the MK extras: the 2D and gallery layer that round 39 moved out of the engine's
baseline |

## Inheritance

149 of the 269 classes inherit from another class in this repo; the rest inherit from `Object`, `TestCase`, `FFILibrary` or `BaselineOf`. Below are the 11 base classes that have two or more subclasses in the tree, which is where the polymorphism actually is.

```mermaid
flowchart TD
  MK3DRasterPath["MK3DRasterPath"]
  MK3DRasterPath --> MK3DMixedRasterizer["MK3DMixedRasterizer"]
  MK3DRasterPath --> MK3DNativeRasterizer["MK3DNativeRasterizer"]
  MK3DRasterPath --> MK3DRasterizer["MK3DRasterizer"]
  MKAnim["MKAnim"]
  MKAnim --> MKApplyWave["MKApplyWave"]
  MKAnim --> MKAudioPulse["MKAudioPulse"]
  MKAnim --> MKBounceIn["MKBounceIn"]
  MKAnim --> MKCircumscribe["MKCircumscribe"]
  MKAnim --> MKCreate["MKCreate"]
  MKAnim --> MKDrawBorderThenFill["MKDrawBorderThenFill"]
  MKAnim --> MKFadeIn["MKFadeIn"]
  MKAnim --> MKFlash["MKFlash"]
  MKAnim --> MKFocusOn["MKFocusOn"]
  MKAnim --> MKFollowPath["MKFollowPath"]
  MKAnim --> MKGrow["MKGrow"]
  MKAnim --> MKIndicate["MKIndicate"]
  MKAnim --> MKKeys["MKKeys"]
  MKAnim --> MKPhaseFlow["MKPhaseFlow"]
  MKAnim --> MKRecolor["MKRecolor"]
  MKAnim --> MKRotate["MKRotate"]
  MKAnim --> MKScaleTo["MKScaleTo"]
  MKAnim --> MKShift["MKShift"]
  MKAnim --> MKShowPassingFlash["MKShowPassingFlash"]
  MKAnim --> MKSpiralIn["MKSpiralIn"]
  MKAnim --> MKTextLerp["MKTextLerp"]
  MKAnim --> MKTrackTo["MKTrackTo"]
  MKAnim --> MKTransform["MKTransform"]
  MKAnim --> MKTypewriter["MKTypewriter"]
  MKAnim --> MKWaveText["MKWaveText"]
  MKAnim --> MKWiggle["MKWiggle"]
  MKAnim --> MKWrite["MKWrite"]
  MKErdSceneTemplate["MKErdSceneTemplate"]
  MKErdSceneTemplate --> MKErdBuildUpTemplate["MKErdBuildUpTemplate"]
  MKErdSceneTemplate --> MKErdHighlightTemplate["MKErdHighlightTemplate"]
  MKErdSceneTemplate --> MKErdMoveTemplate["MKErdMoveTemplate"]
  MKErdSceneTemplate --> MKErdPinnedTemplate["MKErdPinnedTemplate"]
  MKLayout["MKLayout"]
  MKLayout --> MKFlexLayout["MKFlexLayout"]
  MKLayout --> MKForceLayout["MKForceLayout"]
  MKLayout --> MKGridLayout["MKGridLayout"]
  MKLayout --> MKRankLayout["MKRankLayout"]
  MKLayout --> MKTreeLayout["MKTreeLayout"]
  MKMob["MKMob"]
  MKMob --> MKLight["MKLight"]
  MKMob --> MKLightning["MKLightning"]
  MKMob --> MKParticles["MKParticles"]
  MKMob --> MKRipples["MKRipples"]
  MKMob --> MKWaves["MKWaves"]
  MKProp["MKProp"]
  MKProp --> MKBeamProp["MKBeamProp"]
  MKProp --> MKBolt2Prop["MKBolt2Prop"]
  MKProp --> MKBoltProp["MKBoltProp"]
  MKProp --> MKBookProp["MKBookProp"]
  MKProp --> MKBurstProp["MKBurstProp"]
  MKProp --> MKCheckProp["MKCheckProp"]
  MKProp --> MKFireProp["MKFireProp"]
  MKProp --> MKGlowProp["MKGlowProp"]
  MKProp --> MKParadiseProp["MKParadiseProp"]
  MKProp --> MKQRiseProp["MKQRiseProp"]
  MKProp --> MKQuestProp["MKQuestProp"]
  MKProp --> MKRaysProp["MKRaysProp"]
  MKProp --> MKRippleProp["MKRippleProp"]
  MKProp --> MKScaleProp["MKScaleProp"]
  MKProp --> MKSmoke2Prop["MKSmoke2Prop"]
  MKProp --> MKSmokeProp["MKSmokeProp"]
  MKProp --> MKWallProp["MKWallProp"]
  MKRateFunction["MKRateFunction"]
  MKRateFunction --> MKBlockRate["MKBlockRate"]
  MKRateFunction --> MKComposedRate["MKComposedRate"]
  MKRateFunction --> MKReversedRate["MKReversedRate"]
  MKRateFunction --> MKSelectorRate["MKSelectorRate"]
  MKScene["MKScene"]
  MKScene --> MKClaimScene["MKClaimScene"]
  MKScene --> MKListScene["MKListScene"]
  MKScene --> MKQuoteScene["MKQuoteScene"]
  MKScene --> MKTitleScene["MKTitleScene"]
  MKSceneTemplate["MKSceneTemplate"]
  MKSceneTemplate --> MK3DSceneTemplate["MK3DSceneTemplate"]
  MKSceneTemplate --> MKCodeDiffTemplate["MKCodeDiffTemplate"]
  MKSceneTemplate --> MKCodeTourTemplate["MKCodeTourTemplate"]
  MKSceneTemplate --> MKErdSceneTemplate["MKErdSceneTemplate"]
  MKSceneTemplate --> MKFlowSceneTemplate["MKFlowSceneTemplate"]
  MKSceneTemplate --> MKOutroTemplate["MKOutroTemplate"]
  MKSceneTemplate --> MKTableSceneTemplate["MKTableSceneTemplate"]
  MKSceneTemplate --> MKTerminalSceneTemplate["MKTerminalSceneTemplate"]
  MKSceneTemplate --> MKTitleTemplate["MKTitleTemplate"]
  MKSceneTemplate --> MKTreeSceneTemplate["MKTreeSceneTemplate"]
  MKToolkit["MKToolkit"]
  MKToolkit --> MKCharts["MKCharts"]
  MKToolkit --> MKDevVisuals["MKDevVisuals"]
  MKToolkit --> MKDiagrams["MKDiagrams"]
  MKToolkit --> MKMathVisuals["MKMathVisuals"]
  MKToolkit --> MKSheets["MKSheets"]
  MKToolkit --> MKTransitions["MKTransitions"]
  MKToolkit --> MKWidgets["MKWidgets"]
  MKVisual["MKVisual"]
  MKVisual --> MKAxesVisual["MKAxesVisual"]
  MKVisual --> MKBadgeVisual["MKBadgeVisual"]
  MKVisual --> MKBarChartVisual["MKBarChartVisual"]
  MKVisual --> MKBarsVisual["MKBarsVisual"]
  MKVisual --> MKBraceVisual["MKBraceVisual"]
  MKVisual --> MKBracketsVisual["MKBracketsVisual"]
  MKVisual --> MKBulletsVisual["MKBulletsVisual"]
  MKVisual --> MKCardVisual["MKCardVisual"]
  MKVisual --> MKCellAtVisual["MKCellAtVisual"]
  MKVisual --> MKCellsVisual["MKCellsVisual"]
  MKVisual --> MKChartAxesVisual["MKChartAxesVisual"]
  MKVisual --> MKChipVisual["MKChipVisual"]
  MKVisual --> MKCounterVisual["MKCounterVisual"]
  MKVisual --> MKCrossFadeVisual["MKCrossFadeVisual"]
  MKVisual --> MKDiagramSequenceVisual["MKDiagramSequenceVisual"]
  MKVisual --> MKDiffVisual["MKDiffVisual"]
  MKVisual --> MKDonutVisual["MKDonutVisual"]
  MKVisual --> MKEquationVisual["MKEquationVisual"]
  MKVisual --> MKErdVisual["MKErdVisual"]
  MKVisual --> MKFileTreeVisual["MKFileTreeVisual"]
  MKVisual --> MKFlowVisual["MKFlowVisual"]
  MKVisual --> MKFormulaBarVisual["MKFormulaBarVisual"]
  MKVisual --> MKGitAutoVisual["MKGitAutoVisual"]
  MKVisual --> MKGitVisual["MKGitVisual"]
  MKVisual --> MKIntervalVisual["MKIntervalVisual"]
  MKVisual --> MKIrisVisual["MKIrisVisual"]
  MKVisual --> MKLayersVisual["MKLayersVisual"]
  MKVisual --> MKLineTrackerVisual["MKLineTrackerVisual"]
  MKVisual --> MKLinkedVisual["MKLinkedVisual"]
  MKVisual --> MKLowerThirdVisual["MKLowerThirdVisual"]
  MKVisual --> MKMatVecVisual["MKMatVecVisual"]
  MKVisual --> MKMatrixBlockVisual["MKMatrixBlockVisual"]
  MKVisual --> MKMatrixVisual["MKMatrixVisual"]
  MKVisual --> MKNetworkVisual["MKNetworkVisual"]
  MKVisual --> MKNumberLineVisual["MKNumberLineVisual"]
  MKVisual --> MKPathVisual["MKPathVisual"]
  MKVisual --> MKPlotVisual["MKPlotVisual"]
  MKVisual --> MKPointerVisual["MKPointerVisual"]
  MKVisual --> MKProbTreeVisual["MKProbTreeVisual"]
  MKVisual --> MKProgressVisual["MKProgressVisual"]
  MKVisual --> MKPushSlideVisual["MKPushSlideVisual"]
  MKVisual --> MKRangeBoxVisual["MKRangeBoxVisual"]
  MKVisual --> MKRowBarVisual["MKRowBarVisual"]
  MKVisual --> MKSequenceVisual["MKSequenceVisual"]
  MKVisual --> MKSheetVisual["MKSheetVisual"]
  MKVisual --> MKSolveChainVisual["MKSolveChainVisual"]
  MKVisual --> MKStackVisual["MKStackVisual"]
  MKVisual --> MKStitchVisual["MKStitchVisual"]
  MKVisual --> MKTableVisual["MKTableVisual"]
  MKVisual --> MKTerminalVisual["MKTerminalVisual"]
  MKVisual --> MKTimelineVisual["MKTimelineVisual"]
  MKVisual --> MKTitleCardVisual["MKTitleCardVisual"]
  MKVisual --> MKTokenFlyVisual["MKTokenFlyVisual"]
  MKVisual --> MKTopicTreeVisual["MKTopicTreeVisual"]
  MKVisual --> MKTreeVisual["MKTreeVisual"]
  MKVisual --> MKUnderlineVisual["MKUnderlineVisual"]
  MKVisual --> MKVennVisual["MKVennVisual"]
  MKVisual --> MKWalkVisual["MKWalkVisual"]
  MKVisual --> MKWipeVisual["MKWipeVisual"]
```

| Base class | Package | Subclasses |
|---|---|---:|
| `MKVisual` | MK-Visuals | 59 |
| `MKAnim` | MK-Animation | 27 |
| `MKProp` | MK-Props | 17 |
| `MKSceneTemplate` | MK-Pipeline | 10 |
| `MKToolkit` | MK-Toolkit-Base | 7 |
| `MKLayout` | MK-Layout | 5 |
| `MKMob` | MK-Mobjects | 5 |
| `MKRateFunction` | MK-Core | 4 |
| `MKErdSceneTemplate` | MK-Pipeline | 4 |
| `MKScene` | MK-Script | 4 |
| `MK3DRasterPath` | MK-Pipeline | 3 |

## Where the repo's own docs disagree with the tree

`ARCHITECTURE.md` was not updated for every class that arrived after it was written. These are the differences I found by counting; the counts above follow the tree.

| Package | ARCHITECTURE.md says | Tree has |
|---|---:|---:|
| MK-Animation | 31 | 32 |
| MK-Layout | 6 | 9 |
| MK-Pipeline | 40 | 41 |
| MK-Tech | 3 | 2 |
| MK-Toolkit-Code | 1 | 3 |
| MK-Audio | 2 | 3 |
| MK-Script | 12 | 13 |

`ARCHITECTURE.md` also has no line for MK-Visuals, MK-Tests, MK-Toolkit-Base or any extras package, and it lists MK-Visuals as 57 subclasses of `MKVisual` where the tree has 24 in MK-Visuals plus 36 in MK-Visuals-Gallery.

