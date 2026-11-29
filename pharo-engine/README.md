# MK - Montage Kit

A Pharo 12 video engine and toolkit for technical and educational explainer videos. Scenes are built from mobjects (shapes, text, code, diagrams), animated on a timeline with Manim-style rate functions, and rendered to mp4 through Cairo, Pango and ffmpeg-side native bindings. No mouth or face animation, by design.

Status: working prototype. 54 gallery sections render from this repo (see docs/REGRESSION.md for the exact result of the last run).

## Requirements
- Pharo 12 (64-bit). Pharo 14 does not work.
- Linux with Cairo, Pango, freetype, harfbuzz, fontconfig and the Av native library the MK-Native package binds to (see docs/packages/MK-Native.md).
- ffmpeg-side tools used by the encoder/mux classes.

## Install
From a Pharo 12 image:

```smalltalk
Metacello new
	baseline: 'MK';
	repository: 'tonel:///ABSOLUTE/PATH/TO/mk-repo/src';
	load.
```

After pushing to GitHub the repository form is `github://USER/REPO:main/src` (not tested, the repo has not been pushed).

Or headless: `scripts/fresh.sh scripts/load_repo.st` (loads into a throw-away copy of the image, set `PHARO_DIR` to the folder holding `pharo`, `Pharo.image`, `Pharo.changes`, and the `.sources` file).

## Tests
`scripts/fresh.sh scripts/run_tests.st` runs the SUnit package MK-Tests (rate functions and rate objects, pace, stagger, layout objects, ticks, token diff, timeline smoke). Last run: 26 tests, 0 failures, 0 errors.

## Quick start
```smalltalk
| tl t |
tl := MKTimeline new.
t := MKToolkit label: 'Hello MK' size: 90 color: Color white at: 960 @ 540.
MKToolkit fade: t tl: tl from: 0 to: 4.
tl add: t.
MKNRenderTool new render: { tl sceneSeconds: 5 } w: 1920 h: 1080 fps: 20 to: '/tmp/hello.mp4'.
```
(The render call is the one used by gallery/mk_gallery.st. This exact snippet was not run on its own; the gallery was.)

## Gallery
`scripts/run_gallery.sh 9` renders section 9 to `out/gallery_s9.mp4`. With no argument it renders sections 1..54 and 99 one after another (they must not run in parallel). Env: `MK_SECTION`, `MKT_FPS` (default 20), `MKT_OUT`.

## Layout
- `src/` Tonel packages (16 MK packages + BaselineOfMK)
- `gallery/mk_gallery.st` the gallery script
- `scripts/` loader, test runner, fresh-image runner, export and metadata generators
- `docs/` ARCHITECTURE.md is at the root; per-package docs in docs/packages; inventory, regression result
- `contrib/` unverified extras (C character backend), not in the baseline

## Packages
- **MK-Animation** (32 classes): Animation classes (MKAnim and subclasses), keyframes, timeline and show composition.
- **MK-Audio** (2 classes): Silence trimming and Edge TTS wrapper (TTS wrapper not verified).
- **MK-Characters** (4 classes): Character engine and Lottie player. No mouth or face animation by design.
- **MK-Core** (7 classes): Pure maths and timing: rate functions, easing, stagger, pace, path utilities, tracker. No drawing.
- **MK-Director** (1 classes): MKDirector: shot-level scene direction.
- **MK-Filters** (2 classes): Post filters (blur, bloom, grading, vignette) and frame effects.
- **MK-Mobjects** (8 classes): Mobject tree (MKMob), state, graphics helpers and light/particle effect objects.
- **MK-Native** (7 classes): FFI bindings to Cairo, Pango and the Av (ffmpeg-side) library. Needs system libraries.
- **MK-Props** (19 classes): Prop classes for scenes (MKProp subclasses).
- **MK-Render** (10 classes): Render pipeline: canvas, scene, render tool, encoder, mux and QA probes.
- **MK-Script** (12 classes): Script, builder, text, scene classes and the Arabic video scene collection.
- **MK-Tech** (3 classes): Technical visuals: dev visuals (terminal, trees, stacks, git, diff), diagrams (flowchart, sequence), charts.
- **MK-Tests** (5 classes): SUnit tests for pure logic.
- **MK-Toolkit-Base** (1 classes): MKToolkit: abstract base with shared helpers for the class-side toolkits.
- **MK-Toolkit-Code** (1 classes): MKCodeTour: pace-tuned code explanation (selection, diff, magic move).
- **MK-Toolkit-Widgets** (4 classes): Widgets (flex, grid, number line), transitions, math visuals (equations, matrices, probability trees), sheets.

## Licence
See LICENSE.md and NOTICE. The licence of the project's own code has not been chosen yet.

## Maintainer scripts
`scripts/load_sources.st`, `scripts/export_tonel.st`, `scripts/gen_metadata.py` and `scripts/metadata.st` produced `src/` from the pre-refactor .cls/.st sources (not included in this repo; they are in the earlier zip mk_pharo_src_v14plus.zip). They are history, not needed to use the repo.
