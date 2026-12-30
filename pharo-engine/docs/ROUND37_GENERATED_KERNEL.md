# Round 37: the fill kernel defined once and generated - measured, and dropped

The round's idea: define the per-pixel arithmetic of the scanline fill once, as a small
specification, and generate the implementations from it, so that a look term is an entry in a
definition instead of a second hand port into another language. It was built, gated and measured.
It works, and it costs 3.9x the lines it replaces, so it is not in the tree. This note is the
record: what was built, what passed, the numbers at each stage, the projection with its method, and
why the Pharo emitter was not built.

Base: `origin/round-23` at `de7042c`, tree `060a816`. Nothing below is in the history; the two
commits (`3f546f6`, `3cdba8f`) were dropped.

## What was built

- `native/fill.spec` - the definition: the kernel's arithmetic as one statement per line, in the
  order the image evaluates it, in four sections (setup per triangle, row per scanline, pixel per
  pixel inside the depth test, step per pixel after it), with look terms as named blocks and
  `raw:` lines for the part of a term not yet expressed.
- `scripts/gen_fill.py` - the C++ emitter, with `--check` so a stale generated header fails the
  build the way the ABI header already does.
- `native/mkr2_fill.h` - generated: the kernel, same signature as the hand-written one.
- `native/mkrnative.cpp` - the hand-written `fillTriangle` body deleted, replaced by the include.

Stage 1 expressed the flat fill (scanline fill, edge functions, depth test, the per-vertex word's
three channels) and passed the band and the grain through as raw lines. Stage 2 moved the band into
the definition as statements - interpolated normal, interpolated view direction, their
normalisation, the studio band term, the three channel adds - and regenerated. No line of the
emitter changed between the stages and no line of C++ was edited by hand.

## What passed

- `scripts/run_tests.st`: 297 tests, 0 failures, 0 errors with `libmkraster.so` rebuilt, at both
  stages. 252 would have meant the library was not found and the 45 native parity tests had skipped.
  That gate includes the native-vs-reference comparisons on 2,073,600 words per scene, the
  per-pixel band on the synthetic scene and on the 26,987-triangle shipping scene, the grain part,
  studio+AO, and the mixed and rotated routes.
- The reference frame dump: 26 frames, 8 `rig_gauntlet` scenes and 5 `camera_param` scenes, both
  canvas sizes, a SHA-256 and a drawn count per frame. Taken on the base tree before any change and
  again after stage 2: identical, line for line.
- The bundle cloned fresh: same tree, and both `--check` gates pass in the clone.

The Pharo reference was never touched. It stayed the oracle throughout, which is the only reason the
parity tests mean anything.

## The numbers

Code lines, blanks and comment-only lines excluded on both sides.

| what | lines |
|---|---|
| the hand-written C++ kernel it replaces | 128 (140 physical) |
| stage 1: spec 176 + generator 137 + generated 172 | 485 (+357, 3.8x) |
| stage 2: spec 184 + generator 137 + generated 180 | 501 (+373, 3.9x) |
| the Pharo side, untouched: `fillRows:` 77 + `bandTerm` 40 | 117 |

Two things that are easy to get wrong in the reading:

- The spec grew by 8 lines in stage 2. The raw block it replaced was written densely, with several
  statements per line; the definition is one statement per line. Expressing a term in the
  definition can cost more lines than passing the same term through.
- The generated file is not denser than the hand-written one: 180 against 128. Every statement gets
  its own line and its own declaration, and the generated winding swap, bounding box and clamps are
  one line each where the hand-written kernel packed them.

## The projection, and its method

The question for stage 3 was what the total would be with the texture, grain and rotated terms
expressed the same way, and both implementations generated.

Method: price the second emitter and the generated second implementation from the first one, then
add the terms. `calls()` and the section parser are about 90 of the generator's 137 lines and are
language-neutral; a Smalltalk emitter adds its own statement form (fully parenthesised binary
messages, keyword messages for `bitShift:` and `min:max:`) at about 60 lines, so the generator lands
near 200. A generated Pharo kernel is about the size of the generated C++ one, roughly 170: it drops
the declarations and gains message sends.

- flat + band + grain, both sides: 220 spec + 200 generator + 180 C++ + 170 Pharo = **770**,
  replacing 128 + 117 = **245**, so 3.1x.
- texture: `fillRowsTex:` is 47 lines and is Pharo only - the native path has no texture - so it is
  one implementation, not two: +25 spec and +45 generated, no saving at all. Full scope, 815 against
  292, so 2.8x.
- rotated is not a kernel term. It is a route decision in `MK3DMixedRasterizer` and the part loop, so
  a spec of per-pixel arithmetic cannot hold it, and it should not be counted as a term.
- Best case, if the generated files are treated as build artifacts and not counted (gitignored like
  the `.o`): 420 against 292, so 1.4x. Still a loss, and a reading of the metric, not a saving.

Crossover: the trade pays only if one spec drives three or more implementations. Per term it is near
break-even - the band is 35 spec lines for 40 Pharo and 27 C++ - but the fixed cost does not
amortise: about 320 lines of spec structure and generator are there before the first term is
expressed, and no number of terms gives them back at two implementations.

## Why the Pharo emitter was not built

Stage 2 asked for both sides updated with no hand port. Only the C++ was regenerated. Generating the
Pharo kernel from the same spec would leave both implementations derived from one source: the
parity tests would then compare a thing with itself, and the only real gate left would be the
recorded 26-frame dump. That is a decision about what the oracle is worth, not a line-count
decision, so the Pharo emitter stayed priced and unbuilt and the oracle stayed independent.

## The judgement

The mechanism does exactly what it was meant to: one entry in a definition, both sides updated, no
hand port, byte identity at every stage. It does not meet the criterion this round was measured
against. At this code base's scale - one kernel, two implementations - generation cannot pay,
because the generated code is counted and is no denser than the code it replaces; the definition
plus the emitter is a third copy in a third language before anything is saved.

If the reason to do this is drift between the two paths, the mechanism is sound and worth keeping.
If the reason is the line count, the answer is no, and the honest way to get lines out of this path
is still deleting code.

## The record's field counts, unambiguously

The per-frame record is 28 field entries and 40 scalars (six entries carry three each: eye, right,
up, forward, light, fill). The part record is 21 field entries and 31 scalars (five entries carry
three each: rotCos, rotSin, pos, explodeDir, color). `native/mkr2_layout.json` is the source; an
earlier summary's "34" matched neither reading and should not be used.

## The trap, in three costumes

Round 36 recorded that a method with no textual sender is not proof that nothing sends it, and that
`SystemNavigation allCallsOn:` is the check because it walks the image's literal symbols. Round 37 met
the same lesson twice more, and the three together are one rule: in this image the sender of a message
is not what a message scan says it is.

1. **A textual send.** `perform:` with a symbol literal is a send that a selector search does not see.
   `SystemNavigation allCallsOn:` walks the literals, so it does.

2. **A metaclass send.** A send map built from `Smalltalk allClassesAndTraits do: [ :cls | cls methods
   ... ]` never visits class-side methods: a class's `methods` are its instance-side methods and the
   metaclass is not in `allClassesAndTraits`. So every setter behind a class-side constructor -
   `MKVec3 class>>x:y:z:` calling `setX:y:z:`, and six more of that shape - looked dead, and deleting
   them took 88 tests down. A sweep must walk `cls` and `cls class` both.

3. **A symbol literal inside `Smalltalk at:`.** The visuals drew through the facade layer with
   `(Smalltalk at: #MKDevVisuals) box: ...` - a layer edge from MK-Visuals back to MK-Tech that runs
   every frame and that no call graph shows, because the class is not named, only a symbol. 130 of
   those calls were asking for MKToolkit methods all along and now say so; the 25 that remain are the
   `home` accessors, which `MKVisual>>doesNotUnderstand:` needs to run a builder's shared helpers.

The corrected sweep, with both sides of every class and literal symbols counted, leaves eleven dead
methods in the render path (fifteen code lines): MK3DSceneTemplate>>strictPath:,
MK3DMixedRasterizer>>nativePath and >>referencePath, MK3DRenderer>>ambient:diffuse:, >>aoOf:at:,
>>behind and >>light:, MK3DCamera>>pitch, >>yaw and >>yaw:, and MK3DFace>>partName. They are deleted in
the commit after this one. MK3DNativeRasterizer>>project:explode: has no sender outside the tests and
stays: it is the parity probe.

## The `home` accessors: a decision, with its evidence

Twenty-five one-line class-side `home` methods answer the theme facade (`^ Smalltalk at: #MKDevVisuals`
for 23, `#MKDiagrams` for MKErdVisual and MKFlowVisual, `#MKMathVisuals` for MKVennVisual). They are
load-bearing: `MKVisual>>doesNotUnderstand:` forwards an unknown message to `self class home`, which is
how a fluent builder runs the shared helpers it does not define. So they cannot be deleted as sugar.

The decision, stated so it can be answered: `home` could answer MKToolkit for the twenty visuals whose
helpers all live there - MKToolkit already carries box:, label:, fade:, show: and mono:, and MK-Visuals
already requires MK-Toolkit-Base - while MKVennVisual and any visual whose helpers live on a themed
toolkit keep a themed answer. The cost of that answer is two assertions in MKVisualTest (lines 32-33,
`MKTerminalVisual home equals: MKDevVisuals` and `MKVennVisual home equals: MKMathVisuals`) and a
change in what the fluent API answers. It is not done here: it is the owner's API to change.

## The census, and the gallery question

Measured on this tree, code lines with blanks and comments excluded:

| | code lines |
|---|---|
| MK-Pipeline | 5,729 (the render path is 3,334 of it) |
| MK-Visuals | 5,228 |
| MK-Tests | 4,188 |
| MK-Animation | 1,187 |
| MK-Mobjects | 1,081 |
| MK-Characters | 916 |
| MK-Layout | 902 |
| MK-Toolkit-Code | 761 |
| MK-Native | 641 |
| MK-Core | 606 |
| MK-Script | 524 |
| MK-Props | 523 |
| MK-Render | 514 |
| the rest (MK-Tech, MK-Audio, MK-Director, the toolkits, MK-Filters, Baseline) | 1,125 |
| **Smalltalk src/ total** | **23,720** |
| native/ | 1,236 |
| scripts/ | 1,809 |
| **repo total** | **26,765** |

The render path is 12.5% of the repo. Two scenarios were built and measured, not estimated:

**As it is.** 26,765 code lines, 298 tests, the 26-frame dump identical. The product renders the whole
3D pipeline and demonstrates the 2D vocabulary: 55 gallery sections, every chart, diagram, code and
layout visual.

**With the gallery-only block gone.** MK-Visuals cut to the six classes the engine names (MKVisual,
MKErdVisual, MKErdNode, MKTerminalVisual, MKTopicTreeVisual, MKFlowVisual - 1,200 lines) and the two
facade packages removed. Built on a branch, loaded, and run: the first 21 of 26 frames came back
byte-identical (the run hit a timeout at 21, not a difference), and the suite gave 298 tests, 0
failures, 54 errors - the tests of the removed layer. That is 4,028 lines of visuals plus 352 of
facades, about 4,380, against 54 tests.

The split is not yet clean, and that is the point of the `home` decision above: the six kept visuals
call the facades back through `Smalltalk at:`, so removing the facades breaks the erd, flow, terminal
and tree visuals at runtime. 130 of those calls are gone (they now name MKToolkit); the 25 `home`
accessors are what remains between the two layers.
