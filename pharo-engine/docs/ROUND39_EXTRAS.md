# Round 39: the 2D and gallery layer moved to `extras/`, and the engine builds lean

The decision this round was the owner's, and it was not a cut: nothing is deleted. The ten packages the
round 38 reachability map named, and the gallery-only visuals, were moved out of the engine build into
`extras/` in the same repo, with a README and a way back. The engine's baseline declares what the
shipped paths actually need, and that keep-set was decided by the gate, not by reading code.

Base `b796fe1` (branch `round-23`). Every number below was measured on this box: Pharo 12
(`get.pharo.org/64/120+vm`), `native/libmkraster.so` built with
`g++ -std=c++17 -O2 -fPIC -shared -ffp-contract=off`, `MK_NATIVE_DIR` set on every run.

## The numbers

| | before | after |
|---|---|---|
| packages the baseline loads | 19 + `BaselineOfMK` | 12 + `BaselineOfMK` |
| `src/` class files | 267 | 177 |
| `src/` nonblank / code lines | 24,919 / 22,682 | 18,798 / 16,961 |
| moved out of `src/` | - | 6,121 / 5,721 (24.6% / 25.2%) |
| `extras/src/` | - | 12 packages, 92 class files, 6,174 / 5,756 |
| engine suite | 298 tests, 0 failures, 0 errors | 255 tests, 0 failures, 0 errors |
| extras suite | - | 43 tests, 0 failures, 0 errors |
| tests moved / stayed | - | 43 / 255 |

Code lines are counted with comments stripped: a line counts if anything is left after removing
Smalltalk `"..."` comments. That counter runs a few percent above round 37's and round 38's, which used
a stricter stripper; the before and after columns above come from the same counter, so the delta is
comparable across this note.

## The gate, before and after

| check | command | base | after the move |
|---|---|---|---|
| 26 reference frames | `frame_gate.sh 3d` | 26 frames | **26/26 identical** |
| shipped job | `frame_gate.sh job` | 5 stills | **5/5 identical** |
| 2D specs | `frame_gate.sh spec` | 37 stills (erd 4, tree 14, flow 6, tsql 13) | **37/37 identical** |
| engine suite | `run_tests.st` | 298 / 0 / 0 | 255 / 0 / 0 |
| gallery, extras loaded | `frame_gate.sh 2d` | 50 stills | **50/50 identical** |
| extras suite | `run_tests.st` in the extras image | - | 43 / 0 / 0 |

`frame_gate.sh` grew two modes for this round. `spec` draws the erd, tree, flow and tsql specs to raw
canvas bytes through `scripts/spec_gate.st` - every class reached by symbol, so the script compiles in
an image built without the packages it measures, which is the fifth costume of round 38 turned into a
rule for the gate. `job` runs the shipped `MKSpecRenderJob` in sheet mode and digests its stills. Both
write a manifest, so `compare` works on them like any other.

## The keep-set, and what the gate caught

Each package below was cut out of the baseline on the moved tree, an image built without it, and the
four checks run. The failure named is the one the check printed.

| cut out of the baseline | what failed | the message |
|---|---|---|
| `MK-Layout` | erd, flow, tsql specs; 13 suite errors | `UndeclaredVariableRead MKLayoutEngine` (erd), `MKRankLayout` (flow, tsql) |
| `MK-Tech` | flow, tsql specs; 23 suite errors | `KeyNotFound #MKDiagrams` |
| `MK-Toolkit-Code` | tsql spec; 1 failure, 19 errors | `KeyNotFound #MKCodeTour` |
| `MK-Visuals` | all four specs; 39 suite errors | `MKErdVisual`, `#MKTopicTreeVisual`, `MKFlowVisual` |

So `MK-Layout` keeps 9 of its 12 classes (`MKPositionsFile` is the one the map did not see: the erd
kinds read and write their positions through it, and it drags the layout engine with it), `MK-Tech`
keeps `MKDiagrams` and `MKDevVisuals` and loses only `MKCharts`, `MK-Visuals` keeps the 25 classes the
templates and the kept toolkit name and loses 36, and `MK-Toolkit-Code` does not move at all because
the tsql spec renders a code tour. Those are the move-backs: 3 classes in `MK-Layout`, 1 in `MK-Tech`,
nothing in `MK-Toolkit-Code`, and 25 classes in `MK-Visuals` that a static closure would have moved.

The seven packages that did move whole are `MK-Characters`, `MK-Props`, `MK-Filters`, `MK-Director`,
`MK-Audio`, `MK-Script` and `MK-Toolkit-Widgets`, with the gallery (`gallery/mk_gallery.st`, 732 lines)
and the tests that cover them. `extras/README.md` lists every package and every class, what it does,
what it was used for, and the exact `BaselineOfMK` line that brings it back.

## The gate's own defect, found while gating

The first run of the spec gate and the second run disagreed on one still: `erd_gate_spec` scene 1,
1,775 of 518,400 pixels, all of them on stroke edges and the heading. The cause was not the move.
`examples/erd/erd_gate_spec.json` writes its layout to `/tmp/mk-erd-gate-positions.json` and reads that
file back when it exists, so the second run drew the first run's positions and the first run's heading
("Auto layout (sfdp)") became the second's ("Layout from the positions file"). The gate now deletes the
spec's own `/tmp` scratch files before it draws, and prints `GATE-SPEC-SCRATCH` when it does. With that
in place the 37 stills are reproducible run to run, and identical between the base tree and the moved
tree.

This is the same lesson as the fifth costume, one level out: a gate that is not reproducible on
unchanged code cannot judge a change, and the thing that made it irreproducible was the code under
test writing state the gate then read.

## What the round does not claim

- The 2D gate no longer runs on the gallery in the lean build: the gallery moved with the tools it
  draws. The lean build's 2D coverage is the four specs, 37 stills, which is narrower than the 50
  gallery stills. The gallery gate still runs, and it runs against the extras image; that is how the
  50/50 above was measured.
- The moved layer is not exercised by the engine suite any more. Its 43 tests are in
  `MK-Extras-Tests` and run against an image with the extras loaded; nothing runs them in CI on its
  own.
- The keep-set is minimal for these four specs, not for the product. A spec that used a chart or a
  widget would move `MKCharts` or `MK-Toolkit-Widgets` back in, and the gate would say so in one run.
- One local commit, no push. The patches are generated against `b796fe1` and verified in a fresh clone.

## The judgement

The move is worth its cost: a quarter of the engine's source lines leave the build, the frames do not
move, the shipped job does not move, and the layer still renders identically when it is loaded back.
The part I would argue with is the shape the gate gave it. `MK-Layout` and `MK-Tech` are now split
packages, and `MK-Toolkit-Code` did not move at all, which is not what the reachability map predicted;
the map was right that nothing in the 3D path names them and wrong that nothing names them at all. If
the four 2D specs are not part of the shipped product, they should move to `extras/examples/` as well,
and then the whole 2D vocabulary - `MK-Layout`, `MK-Tech`, `MK-Toolkit-Code`, `MK-Visuals` - can
follow, which would take the engine to roughly 12,000 code lines. That is a decision for the owner, not
for this round: it is the difference between "the engine renders specs" and "the engine renders 3D".
