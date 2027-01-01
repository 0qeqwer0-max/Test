# Pharo 10 on round-23: what was actually run

Every number below comes from a run on this branch (`round-23`, commit `7e5fb1e`) on one Linux
machine, not from reading the code. Where something failed, the error text and the file and line
are given. Nothing here was measured on any earlier branch.

Machine and tools used:

- Linux x86_64, one vCPU, 1 GB RAM.
- Pharo 10.0.0 image and VM 9.0.22 (2023-03-30), from `https://get.pharo.org/100+vm`.
- Pharo 12.0.0SNAPSHOT image and its stable VM, from `https://get.pharo.org/120+vm`, for the
  side-by-side numbers only.
- `g++` 11.4.0 for `native/libmkraster.so` (`scripts/build_native.sh`).
- Cairo, Pango, FreeType, HarfBuzz, Fontconfig and `ffmpeg` present on the machine.

Each run copies the image to a temp folder first, the way `scripts/fresh.sh` does, so the
downloaded image is never modified.

## How it was run

```
PHARO=/path/to/pharo10          # the folder holding pharo, Pharo.image, Pharo.changes, *.sources
REPO=/path/to/pharo-engine

# engine: shim, load, run MK-Tests  (the repo's own Pharo 10 runner; 27.9 s through scripts/fresh.sh)
PHARO_DIR=$PHARO MK_REPO=$REPO scripts/fresh.sh scripts/run_tests10.st

# extras: load engine + extras, run MK-Extras-Tests (43 run, 42 pass, 1 error)
PHARO_DIR=$PHARO MK_REPO=$REPO scripts/fresh.sh extras/run_extras_tests10.st

# a 3D video from a spec, with the VM run directly: the scripts/fresh.sh LD_PRELOAD hangs a render
# on Pharo 10 (gallery section 9 did not finish in 115 s with it, 8.4 s without it)
MK_REPO=$REPO MK_SPEC=examples/look/shadow_spec.json MK_OUT=out/shadow.mp4 \
  $PHARO/pharo --headless COPY-OF/Pharo.image st $REPO/scripts/spec_video10.st

# a 2D gallery section, no shim needed
MK_REPO=$REPO MK_SECTION=9 $PHARO/pharo --headless COPY-OF/Pharo.image st $REPO/extras/gallery/mk_gallery.st
```

`extras/run_extras_tests10.st` and `scripts/spec_video10.st` are new on this branch;
`docs/USAGE_PHARO10.md` has the same commands with the setup around them.

## What passed

| measurement | Pharo 10 | Pharo 12 |
| --- | --- | --- |
| shim + Metacello load of the engine (13 packages, 177 classes) | 2.82 s | 3.09 s |
| MK-Tests test methods in 23 classes | 255 | 255 |
| MK-Tests run / passed / failed / errors / skipped | 209 / 209 / 0 / 0 / 46 | 255 / 255 / 0 / 0 / 0 |
| MK-Tests wall time for the run | 9.25 s | 19.92 s |
| extras load on top of the engine | 1.46 s | 1.14 s |
| MK-Extras-Tests run / passed / failed / errors | 43 / 42 / 0 / 1 | 43 / 43 / 0 / 0 |
| MK-Extras-Tests wall time | 0.17 s | 0.25 s |
| 3D spec render, `examples/look/shadow_spec.json`, 50 frames 1920x1080 | 105.7 s, valid H.264 | not completed inside a 115 s window, so no number is claimed |
| 2D gallery section 9, 100 frames 1920x1080 | 8.4 s, valid H.264 | not measured |

The Pharo 12 engine row is with `native/libmkraster.so` built (255 tests, 19.9 s); the Pharo 10 row
is without it (209 tests, 9.25 s), so the two wall times are not a like-for-like speed comparison.
The same suite without the library on Pharo 12 runs 209 tests as well.

The 46 skips are all native-rasteriser parity tests (`MK3DNativeTest`, `MK3DPathTest`,
`MK3DDirectTest`, `MK3DMixedTest`, `MK3DBandTest`, `MK3DAbiTest`, and two in `MKManifestTest`).
They skip themselves when `native/libmkraster.so` is not built, which is the configuration
recommended below. With the library built they all run, and one class among them then aborts the
VM (next section).

### The shim gives the same geometry as Pharo 12, to the bit

`scripts/compat10.st` defines `Float64Array` as an `Array` subclass filled with `0.0`. A scene
(sphere and box) rendered through `MK3DRasterizer` at 320x180, and a torus's baked normals:

| check | Pharo 10 (shim) | Pharo 12 (native class) |
| --- | --- | --- |
| `Float64Array` superclass / `isBits` | `Array` / `false` | `ArrayedCollection` / `true` |
| normals sum, `MK3DMesh torusR:46 r:24 sides:64 rings:32` | `-0.06820132547472829` | `-0.06820132547472829` |
| frame words, 57600 pixels: hash | `240553373685713` | `240553373685713` |
| depth buffer, 57600 doubles: hash | `130472799147734` | `130472799147734` |

So on the pure Smalltalk path the shim is not an approximation: same numbers, same pixels. It is
also slower, because each element is a boxed `Float` instead of eight raw bytes.

## What broke

### 1. With `native/libmkraster.so` built, the mixed 3D route aborts the VM

Building the library (`scripts/build_native.sh`, 37 KB `.so`, ABI check passes) and running the
engine suite on Pharo 10 does not fail a test. It kills the VM:

```
[ERROR] 2027-01-01 13:24:32.000 error (src/debug.c:45):Recursive not understood error encountered
VM Error ...
stack page bytes 8192 available headroom 5576 minimum unused headroom 5960
	(Aborted)
```

exit status 255, and no `TESTS ...` line is printed because the image never gets there.

Isolated per class with the library built:

- `MK3DMixedTest`: the VM aborts. 5 of its 8 tests abort (`testTheMixedRouteIsChosenWhenTheNativePathRefusesOnePart`,
  `testAMixedFrameIsTheReferenceFrameWithARotatedPart`, `testAMixedFrameIsTheReferenceFrameWithATexturedPart`,
  `testTheRefusedPartGoesToTheReferencePathAndTheRestToTheNativePath`,
  `testTheMixedRouteKeepsTheDepthOrderOfTheScene`); the other three pass because they never draw a
  mixed frame.
- Every other class passes: 247 tests run, 247 passed, 0 failures, 0 errors, 15.5 s.
- The same classes on Pharo 12, same checkout, same library: `MK3DMixedTest` 8/8 pass, and the
  whole suite is 255 run / 255 passed / 0 failed / 0 errors in 19.9 s.

Root cause, followed through the sources:

1. `MK3DRasterizer>>beginFrame` allocates the depth buffer as `Float64Array new: w * h`
   (`src/MK-Pipeline/MK3DRasterizer.class.st:66`). On Pharo 10 with the shim this is an `Array` of
   boxed `Float`s, `isBits = false`: its slots hold object pointers, not doubles.
2. `MK3DMixedRasterizer>>render:explode:on:` hands that array to the native path as the frame's
   depth buffer: `native drawParts: parts explode: amount from: i - 1 count: j - i + 1 depth: reference depth pixels: reference bits`
   (`src/MK-Pipeline/MK3DMixedRasterizer.class.st:78`).
3. `MK3DNativeRasterizer>>addrOfDoubles:` turns the array into a raw address with
   `pinInMemory` and `PointerUtils oopForObject:` (`src/MK-Pipeline/MK3DNativeRasterizer.class.st:449`).
   For a bits class that address is the first double; for an `Array` it is the first pointer slot.
4. The library writes through that address as `double*`: `depth[at] = zinv`
   (`native/mkrnative.cpp:377`), reached through `mkr2_frame_into`, which casts the caller's
   pointer with `(double*)depth` (`native/mkrnative.cpp:733`).

The C code therefore writes eight-byte doubles over the image's object pointers, and the heap is
corrupt from that frame on. The VM dies at the next allocation or send, which is why the failure
looks unrelated to 3D and why no Smalltalk handler can catch it.

The pure native path is unaffected: `render:explode:on:` passes no depth buffer and the library
uses its own `calloc`'d `ctx->depth` (`native/mkrnative.cpp:684-694`), which is why
`MK3DNativeTest` is 15/15 green on Pharo 10 with the library built. Only the mixed route (round 35)
crosses the boundary.

### 2. One extras test fails on Roassal

`MK-Extras-Tests` on Pharo 10: 43 run, 42 passed, 1 error.

```
MKLayoutEngineTest>>testEditorDragSaveResetHeadless
MessageNotUnderstood: 'Message not understood: RSComposite >> #when:do:for:'
  RSComposite(Object)>>doesNotUnderstand: #when:do:for:
  MKLayoutEditor>>buttonLabeled:at:action:
  MKLayoutEditor>>addControls
  MKLayoutEditor>>buildCanvas
```

The three sends are `extras/src/MK-Layout-Gallery/MKLayoutEditor.class.st:102-104`
(`comp when: ... do: aBlock for: self`, and the same on `box` and `label`). Pharo 10's Roassal does
not answer `when:do:for:`; Pharo 12's does. The editor canvas cannot be built on Pharo 10, so the
drag/save/reset test cannot pass there. Nothing else in extras depends on it.

### 3. The runner scripts assume `PackageOrganizer`, which Pharo 10 does not have

`PackageOrganizer` is not a class on Pharo 10 (the global is nil), so
`extras/run_extras_tests.st` fails immediately with `receiver of "default" is nil`. The engine
already ships `scripts/run_tests10.st` for this reason; extras did not. `extras/run_extras_tests10.st`
is the ported runner and uses `RPackageOrganizer` like `run_tests10.st` does.

### 4. The shim is not loaded by the render entry points

`scripts/compat10.st` is only evaluated by `scripts/run_tests10.st`. `scripts/spec_video.st`,
`extras/gallery/mk_gallery.st` and the `scripts/spec_render.py` worker do not load it, so a 3D spec
on Pharo 10 stops at the first frame:

```
ERR receiver of "new:" is nil
UndefinedObject>>doesNotUnderstand: #new:  MK3DRasterizer>>beginFrame  MK3DRasterizer>>render:explode:on:
MK3DSceneTemplate>>render3D:explode:on: ...
```

That is `Float64Array new: w * h` at `src/MK-Pipeline/MK3DRasterizer.class.st:66` again, with
`Float64Array` still undeclared. 2D scenes and the 2D gallery are unaffected (section 9 rendered
in 8.4 s with no shim). `docs/USAGE_PHARO10.md` gives the wrapper that loads the shim first.

## Numbers that replace the old claims

- `CHANGELOG.md:414` says "138 tests, 1 pre-existing error on Pharo 10
  (MKLayoutEngineTest testEditorDragSaveResetHeadless)". On round-23 the engine suite has 255 test
  methods and the extras suite has 43; the one error is still that test, but it lives in extras now
  and the reason is the missing `RSComposite>>when:do:for:` above.
- `docs/PHARO10_NOTES.md` on `pharo10-round21` says no engine code changed for Pharo 10 apart from
  the mesh editor. On round-23 that is true of the source as well: the only Pharo 10 artefacts are
  `scripts/compat10.st` and `scripts/run_tests10.st`, plus `extras/run_extras_tests10.st` added
  here. The shim is still required, and the native mixed route is still not compatible with it.
- The README's "115 SUnit tests pass" is stale on this branch: the package holds 255 test methods,
  209 of which run on Pharo 10 without the native library.

## What to do on Pharo 10

1. Do not build `native/libmkraster.so`. Without it `MK3DNativeRasterizer` reports unavailable and
   every scene stays on the reference path, which is the path the parity tests treat as correct.
   This is the configuration with 209/209 green and a rendered 3D video.
2. If the library is built, avoid any scene that mixes an accepted and a refused part
   (`MK3DMixedRasterizer`). On Pharo 10 the VM aborts instead of raising.
3. Expect `MKLayoutEngineTest>>testEditorDragSaveResetHeadless` to error; it needs a Pharo 12
   Roassal.
4. Evaluate `scripts/compat10.st` before rendering any 3D scene.

## What was not tested

- The gallery as a whole on Pharo 10: one 2D section (9) and one 3D spec were rendered, not all 55
  sections.
- `scripts/fresh.sh` with its `LD_PRELOAD` line for a render on Pharo 10: gallery section 9 did not
  finish in 115 s that way and takes 8.4 s without the preload. The tests run fine with it. Not
  investigated further, so the cause is not claimed.
- `examples/hello.st` on Pharo 10 given as two files in one `st` invocation
  (`scripts/fresh.sh scripts/load_repo.st examples/hello.st`, the Pharo 12 form): it did not finish
  in 115 s here. The same example was not re-run in the single-file form.
- `scripts/spec_render.py`, `scripts/frame_gate.sh`, `scripts/run_gallery.sh` and the rest of the
  maintainer shell/Python tooling.
- The script/director path, audio, and TTS: not exercised on Pharo 10 or Pharo 12 here.
- The Pharo 12 render time for the same 3D spec; the run was stopped at 115 s without finishing.
