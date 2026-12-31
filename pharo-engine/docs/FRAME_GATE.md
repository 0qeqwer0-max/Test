# The frame gate

A digest per frame, for the 3D path and for the 2D path. A change that moves a pixel fails here
instead of passing silently, and a cut can be judged by what it actually costs instead of by what a
call graph says it should cost.

## Why it exists

The 26 reference frames are 3D, title and outro. The 2D vocabulary - codeTour, terminal, table,
flow, diff, charts, widgets - has no frame gate at all, so a regression there shows up as a build
error or not at all. Round 38 found the gap the hard way: the ten-package block (MK-Characters,
MK-Props, MK-Filters, MK-Director, MK-Audio, MK-Script, MK-Tech, MK-Toolkit-Code,
MK-Toolkit-Widgets, MK-Layout) passes all 26 reference frames and still breaks
`examples/tsql/tsql_review_spec.json` with `key #MKCodeTour not found`.

## Run it

```
bash scripts/build_snapshot.sh                   # once per source change
bash scripts/frame_gate.sh 3d /tmp/gate/base3d      # 26 frames, sha256 each
bash scripts/frame_gate.sh spec /tmp/gate/base-spec # erd, tree, flow, tsql: 37 stills
bash scripts/frame_gate.sh job /tmp/gate/base-job   # the shipped MKSpecRenderJob, sheet mode
bash scripts/frame_gate.sh 2d /tmp/gate/base2d      # gallery sections, 2 stills each
bash scripts/frame_gate.sh 2d /tmp/gate/base2d 29 34 39 41 21   # only these sections
bash scripts/frame_gate.sh compare /tmp/gate/base3d.manifest /tmp/gate/after.manifest
```

`3d`, `spec`, `job` and `2d` each write raw canvas bytes plus a `.manifest` of sha256 digests.
`compare` prints the frames that differ and exits 1. All four modes run through
`scripts/fresh_snap.sh`, so `MK_SNAP` picks the image: the engine snapshot for the engine, and
`$PHARO_DIR/mk-extras` (see `extras/README.md`) for anything that needs the moved layer.

The default 2D section list is the set whose tools the ten-package block would remove: 6, 7, 21, 26,
28 (diff and table), 29-32 (codeTour), 34-38 (dev visuals, terminal), 39-42 (diagrams, flow, table),
43-49 (charts, widgets).

## Cut a package out of the build

```
bash scripts/frame_gate.sh 3d /tmp/gate/base3d
bash scripts/frame_gate.sh 2d /tmp/gate/base2d
MK_BASE3D=/tmp/gate/base3d.manifest MK_BASE2D=/tmp/gate/base2d.manifest \
  bash scripts/cut_package.sh /tmp/gate/cut MK-Characters MK-Props
```

`cut_package.sh` makes a detached worktree, drops the package from `BaselineOfMK` and from every
`requires:` that names it, builds an image from that baseline, and runs the 3D gate, the 2D gate and
the suite against it.

## The specs, not only the gallery

`examples/erd/erd_gate_spec.json` is the first spec that uses the four `erd` kinds (`erdBuildUp`,
`erdHighlight`, `erdMove`, `erdPinned`). No spec in the repo used them before, so the erd path had no
run at all. It renders at base and it is the one spec that tells the block cut apart from the 3D dump:
under the ten-package cut it fails with `MKPositionsFile` undeclared, because the erd kinds read and
write their positions through MK-Layout.

Measured with this gate, ten-package cut (MK-Characters, MK-Props, MK-Filters, MK-Director, MK-Audio,
MK-Script, MK-Tech, MK-Toolkit-Code, MK-Toolkit-Widgets, MK-Layout):

| gate | result |
|---|---|
| 3D, 26 frames | identical |
| 2D, sections 21 29 34 39 41 | 2 frames identical (section 21), 8 missing: 29 `MKCodeTour`, 34 `MKDevVisuals`, 39 and 41 `MKDiagrams` |
| erd spec | fails, `MKPositionsFile` undeclared |
| flow spec | fails, `MKDiagrams` undeclared |
| tree spec | renders |
| tsql spec | fails, `MKCodeTour` undeclared |
| suite | 298 tests, 1 failure, 82 errors |

## The spec gate: the 2D vocabulary, and the scratch file that made it lie

`frame_gate.sh spec` draws the four specs that use the 2D vocabulary - `examples/erd/erd_gate_spec.json`,
`examples/tree/chapter3_tree_spec.json`, `examples/flow/nested_loop_spec.json`,
`examples/tsql/tsql_review_spec.json` - to raw canvas bytes through `scripts/spec_gate.st`, one still per
scene at the fraction the shipped job draws (0.75 of 960x540), 37 stills in all. `frame_gate.sh job`
runs the shipped `MKSpecRenderJob` itself in sheet mode over one spec and digests what it writes. Both
write manifests, so a cut can be judged on them the same way it is judged on the 26 frames.

`spec_gate.st` reaches every MK class by symbol, like `frame_gate_3d.st` and for the same reason: it has
to compile in an image built without the packages it measures.

The gate has one trap of its own, found in round 39 when the same tree produced two different stills.
`examples/erd/erd_gate_spec.json` writes its layout to `/tmp/mk-erd-gate-positions.json` and reads that
file back when it exists, so a second run draws the first run's positions and the first run's heading
("Auto layout (sfdp)") becomes the second's ("Layout from the positions file"). Measured: one still,
1,775 of 518,400 pixels, every one of them on a stroke edge or the heading. The `spec` mode therefore
deletes the spec's own `/tmp` scratch files before it draws, and prints `GATE-SPEC-SCRATCH` when it does.
A gate that is not reproducible on unchanged code cannot judge a change.

## The trap this gate exists to avoid

Removing a package from a **loaded image** is not removing it from the build. Every compiled method
holds a literal reference to the class object, so the code keeps running and the removal looks free.
Measured in round 38: with MK-Core removed from a loaded image the suite reported 298 tests, 0
failures, 0 errors, while a build that never loaded MK-Core fails on the first frame with
`MKRateFunction undeclared`. This is the fourth costume of the same lesson as the other three in
`docs/ROUND37_GENERATED_KERNEL.md`: the sender, the reference and the removal are not what a text
search or an image edit says they are.

## The fifth costume: the gate fell into the trap

The first version of `frame_gate_3d.st` named its classes directly - `MKVideoSpec`, `MKNCanvas`,
`MKSpecRenderJob` - and it died with `Syntax Error on line 38: Undeclared variable` in the first cut
image it was run in. The harness built to prove that a package can be cut was itself uncompilable in
the cut, which would have silently invalidated every future cut: the gate would have reported
"nothing ran" and the cut would have looked free.

It now reaches every MK class by symbol (`Smalltalk at: #MKNCanvas ifAbsent: [ nil ]`) and sends by
`perform:`, never by name. Any tool that has to run inside a cut image has to do the same, and that is
the general form of the rule: code that must survive the removal cannot name what is removed.

## What it does not cover

- The 2D gate draws stills at two fractions of each section. It is a pixel gate, not a motion gate:
  an animation that runs at the wrong speed but lands on the same stills will pass.
- The 3D gate is 13 scenes. A scene kind that no spec in `examples/` uses has no frame at all; the four
  `erd` kinds had none until round 38 wrote `examples/erd/erd_gate_spec.json`, and they are covered by
  the `spec` gate now, not by the 3D one.
- The gallery moved to `extras/gallery/` in round 39, so `2d` measures the gallery only in an image
  with the extras loaded (`MK_SNAP=$PHARO_DIR/mk-extras`); in the lean build it is the `spec` gate that
  covers 2D.
- Both gates are single-machine and single-image: a different Cairo, Pango or font build will change
  the digests. Compare against a manifest taken on the same box.
