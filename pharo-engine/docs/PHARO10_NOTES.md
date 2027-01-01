# Pharo 10 on round-23: what was actually run

Status: **Pharo 10 passes the engine suite in full, 255 of 255, with the native rasteriser library
built, and renders 3D video with it.** That was not true when this file was first written: the
shim `scripts/compat10.st` defined `Float64Array` as an `Array` of boxed `Float`s, and the native
mixed route wrote doubles through that pointer and aborted the VM. The shim now defines a real
8-byte bits array, and the abort is gone. The history is kept below because the reason matters if
anyone edits the shim again.

Every number comes from a run on this branch on one Linux machine, not from reading the code. Where
something failed, the error text and the file and line are given.

Machine and tools:

- Linux x86_64, one vCPU, 1 GB RAM.
- Pharo 10.0.0 image and VM 9.0.22 (2023-03-30), from `https://get.pharo.org/100+vm`.
- Pharo 12.0.0SNAPSHOT image and its stable VM, from `https://get.pharo.org/120+vm`.
- `g++` 11.4.0 for `native/libmkraster.so` (`scripts/build_native.sh`).
- Cairo, Pango, FreeType, HarfBuzz, Fontconfig and `ffmpeg` present on the machine.

Each run copies the image to a temp folder first, the way `scripts/fresh.sh` does, so the
downloaded image is never modified.

## How it was run

```
PHARO=/path/to/pharo10          # the folder holding pharo, Pharo.image, Pharo.changes, *.sources
REPO=/path/to/pharo-engine

# engine: shim, load, run MK-Tests  (the repo's own Pharo 10 runner)
PHARO_DIR=$PHARO MK_REPO=$REPO scripts/fresh.sh scripts/run_tests10.st

# extras: load engine + extras, run MK-Extras-Tests
PHARO_DIR=$PHARO MK_REPO=$REPO scripts/fresh.sh extras/run_extras_tests10.st

# a 3D video from a spec, with the VM run directly: the scripts/fresh.sh LD_PRELOAD hangs a render
# on Pharo 10 (gallery section 9 did not finish in 115 s with it, 8.4 s without it)
MK_REPO=$REPO MK_SPEC=examples/look/shadow_spec.json MK_OUT=out/shadow.mp4 \
  $PHARO/pharo --headless COPY-OF/Pharo.image st $REPO/scripts/spec_video10.st

# a 2D gallery section, no shim needed
MK_REPO=$REPO MK_SECTION=9 $PHARO/pharo --headless COPY-OF/Pharo.image st $REPO/extras/gallery/mk_gallery.st
```

`extras/run_extras_tests10.st` and `scripts/spec_video10.st` are on this branch;
`docs/USAGE_PHARO10.md` has the same commands with the setup around them.

## Results

| measurement | Pharo 10 | Pharo 12 |
| --- | --- | --- |
| shim + Metacello load of the engine (13 packages, 177 classes) | 2.82 s | 3.09 s |
| MK-Tests test methods in 23 classes | 255 | 255 |
| MK-Tests run / passed / failed / errors / skipped, library built | 255 / 255 / 0 / 0 / 0 | 255 / 255 / 0 / 0 / 0 |
| MK-Tests wall time for the run, library built | 29.2 s | 22.0 s |
| `MK3DMixedTest` alone, library built | 8 / 8 pass, 5.3 s | 8 / 8 pass |
| MK-Tests run without the library | 209 run, 209 pass, 46 skipped | 209 run, 209 pass, 46 skipped |
| extras load on top of the engine | 1.46 s | 1.14 s |
| MK-Extras-Tests run / passed / failed / errors | 43 / 42 / 0 / 1 | 43 / 43 / 0 / 0 |
| 3D video, 1920x1080, 50 frames, reference path forced | 105.7 s with the earlier shim; with the current shim it did not finish inside 118 s, so no number is claimed | not completed inside a 115 s window |
| 2D gallery section 9, 100 frames 1920x1080 | 8.4 s, valid H.264 | not measured |
| 3D still scene at 640x360, native path available | 6.3 s | 21.0 s |
| the same 640x360 scene forced onto the reference path (`"renderer": "depth"`) | 69.7 s | not measured |

The 46 skips in the no-library configuration are all native-rasteriser parity tests
(`MK3DNativeTest`, `MK3DPathTest`, `MK3DDirectTest`, `MK3DMixedTest`, `MK3DBandTest`, `MK3DAbiTest`,
and two in `MKManifestTest`); they skip themselves when `native/libmkraster.so` is not built. Build
it and all 255 run.

The render wall times include VM start and the Metacello load, and were not isolated from them. The
Pharo 12 native-path figure is slower than the Pharo 10 one on the same scene and the same library;
that is what the clock said, and I did not investigate it.

## The shim had to change, and why

### What it was, and what it did

The shim on the branch (identical on round-23 and both Pharo branches, md5
`1af4f4e48775ad729a84662f9a07b9cb`) defined:

```smalltalk
Array subclass: #Float64Array instanceVariableNames: '' classVariableNames: '' package: 'MK-Compat10'.
Float64Array class compile: 'new: n
	^ (super new: n) atAllPut: 0.0; yourself' classified: 'instance creation'
```

That is an array of object pointers, each holding a boxed `Float`. On Pharo 12 `Float64Array` is a
bits class: eight raw bytes per element, `isBits = true`.

### What that broke

With `native/libmkraster.so` built, the engine suite on Pharo 10 did not fail a test, it killed the
VM:

```
[ERROR] 2027-01-01 13:24:32.000 error (src/debug.c:45):Recursive not understood error encountered
VM Error ...
stack page bytes 8192 available headroom 5576 minimum unused headroom 5960
	(Aborted)
```

exit status 255, no `TESTS ...` line, because the image never got there. `MK3DMixedTest` aborted in
5 of its 8 tests; every other class passed (247 run, 247 passed, 15.5 s). Pharo 12, same checkout,
same library: 8/8 and 255/255.

The chain, in the sources:

1. `MK3DRasterizer>>beginFrame` allocates the depth buffer as `Float64Array new: w * h`
   (`src/MK-Pipeline/MK3DRasterizer.class.st:66`). Under the old shim that is an `Array`.
2. `MK3DMixedRasterizer>>render:explode:on:` hands that array to the native path as the frame's
   depth buffer (`src/MK-Pipeline/MK3DMixedRasterizer.class.st:78`).
3. `MK3DNativeRasterizer>>addrOfDoubles:` turns it into a raw address with `pinInMemory` and
   `PointerUtils oopForObject:` (`src/MK-Pipeline/MK3DNativeRasterizer.class.st:449`). For a bits
   class that address is the first double; for an `Array` it is the first pointer slot.
4. The library writes through it as `double*`: `depth[at] = zinv` (`native/mkrnative.cpp:377`),
   through `mkr2_frame_into`, which casts the caller's pointer with `(double*)depth`
   (`native/mkrnative.cpp:733`).

So C wrote eight-byte doubles over the image's object pointers. The heap was corrupt from that frame
on and the VM died at the next allocation or send, which is why the failure looked unrelated to 3D
and why no Smalltalk handler could catch it. The pure native path was never affected because the
library owns its own `calloc`'d depth buffer (`native/mkrnative.cpp:684-694`); only the mixed route
(round 35) crosses the boundary.

### What it is now

`scripts/compat10.st` defines the class the way Pharo 12 does, as a variable double word subclass,
and gives it the float accessors the engine uses:

```smalltalk
ArrayedCollection
	variableDoubleWordSubclass: #Float64Array
	instanceVariableNames: '' classVariableNames: '' package: 'MK-Compat10'.
```

- `Float64Array class>>new:` — `(self basicNew: n) atAllPut: 0.0`, zero-filled like Pharo 12.
- `Float64Array class>>bitsOf:` — the binary64 pattern of a `Float`, as an unsigned 64-bit integer.
  A Pharo 10 `Float` is two 32-bit words, so the pattern is `((f basicAt: 1) bitShift: 32) + (f basicAt: 2)`.
- `at:` — `Float fromIEEE64Bit: (self basicAt: index)`.
- `at: index put:` and `atAllPut:` — store `self class bitsOf: aNumber asFloat` with `basicAt:put:`.

`Float fromIEEE64Bit:` exists on Pharo 10 and answers correctly; `basicAt:put:` accepts the unsigned
pattern, including values with the sign bit set, so negative doubles round-trip. Checked directly:
`0.0`, `1.5`, `-2.5`, `0.1`, `1.0e-300`, `1.0e300` and `-1.0e-8` all come back `= ` to what went in,
and `do:`, `copy`, `asArray`, `inject:into:` and `pinInMemory` + `PointerUtils oopForObject:` all
work on the new class.
The class is now a bits class, so `addrOfDoubles:` answers the first double and the native path gets
what it expects.

Two things were tried and one was kept:

- The image's own 64-bit float primitives, `float64AtOffset:` and `float64AtOffset:put:` (primitives
  614 and 629), copied from `ByteArray`, which is where Pharo 10 keeps them. They **refuse** a
  `DoubleWordLayout` receiver: the primitive fails and the fallback lands in `TFFIBackend`, which
  raises `primitiveFailed`. So the accessors use `basicAt:` with `Float fromIEEE64Bit:` and
  `bitsOf:` instead.
- That codec costs speed on the reference path, which touches the depth buffer per pixel. The
  1920x1080 reference render above took 105.7 s with the old `Array` shim and did not finish inside
  118 s with this one. The native path, which the old shim could not run at all, draws the same
  640x360 frame in 6.3 s against 69.7 s for the reference path, so on Pharo 10 the trade is worth
  making. If someone wants the reference path fast again, a `ByteArray`-backed array with byte
  offsets is the obvious next attempt; it was not tried here.

### The new shim gives the same geometry as Pharo 12

A two-part scene (sphere and box) through `MK3DRasterizer` at 320x180, plus a torus's baked normals:

| check | Pharo 10, new shim | Pharo 12 |
| --- | --- | --- |
| `Float64Array` superclass / `isBits` | `ArrayedCollection` / `true` | `ArrayedCollection` / `true` |
| normals sum, `MK3DMesh torusR:46 r:24 sides:64 rings:32` | `-0.06820132547472829` | `-0.06820132547472829` |
| frame words, 57600 pixels: hash | `240553373685713` | `240553373685713` |
| depth buffer, 57600 doubles: hash | `130472799147734` | `130472799147734` |

The same three numbers were produced by the old shim as well: the old one was numerically right and
only wrong as memory. Nothing about the engine's output changed, on either image.

### The render that used to abort

`examples/look/shadow_spec.json` at 1920x1080, 50 frames, with the `"renderer"` key removed so the
engine picks the path: 7.7 s on Pharo 10 with the library built, valid H.264. Before the fix that
run aborted the VM in the mixed route.

The decoded frame at 1.0 s is byte-identical between Pharo 10 and Pharo 12 with the library built on
both (md5 `0c055efd74dcc645909d0feebcfbc35e`). That is the standard the shim has to meet: the same
image Pharo 12 draws, not a near miss.

Two honest qualifications:

- The same scene forced onto the reference path (`"renderer": "depth"`) draws a **different** frame,
  and the difference is visible: the native-path frame has white triangular spikes across the camera
  body and a black wedge in the lens that the reference-path frame does not have. It is the same on
  Pharo 12, so it is the engine's native path on this scene, not the shim. I did not investigate it;
  `MK3DNativeTest`'s own parity scenes pass 15/15 on both images, so whatever this is, those tests do
  not cover it.
- An earlier attempt compared the same scene at 640x360 and got three identical frames; that scene
  renders almost nothing at 640x360, so the match proved little. The 1080p comparison above replaced
  it.

## What still fails on Pharo 10

### 1. One extras test needs a Pharo 12 Roassal

`MK-Extras-Tests` on Pharo 10: 43 run, 42 passed, 1 error.

```
MKLayoutEngineTest>>testEditorDragSaveResetHeadless
MessageNotUnderstood: 'Message not understood: RSComposite >> #when:do:for:'
  RSComposite(Object)>>doesNotUnderstand: #when:do:for:
  MKLayoutEditor>>buttonLabeled:at:action:
  MKLayoutEditor>>addControls
  MKLayoutEditor>>buildCanvas
```

The sends are `extras/src/MK-Layout-Gallery/MKLayoutEditor.class.st:102-104`. Pharo 10's Roassal does
not answer `when:do:for:`; Pharo 12's does. Nothing else in extras depends on it.

### 2. The runner scripts assume `PackageOrganizer`, which Pharo 10 does not have

`PackageOrganizer` is not a class on Pharo 10 (the global is nil), so `extras/run_extras_tests.st`
fails at once with `receiver of "default" is nil`. `scripts/run_tests10.st` had been ported for this;
`extras/run_extras_tests10.st` is the ported extras runner and uses `RPackageOrganizer`.

### 3. The shim is not loaded by the render entry points

`scripts/compat10.st` is evaluated by `scripts/run_tests10.st` and
`extras/run_extras_tests10.st`, not by `scripts/spec_video.st`, `extras/gallery/mk_gallery.st` or the
`scripts/spec_render.py` worker. A 3D spec through `spec_video.st` on Pharo 10 stops at the first
frame:

```
ERR receiver of "new:" is nil
UndefinedObject>>doesNotUnderstand: #new:  MK3DRasterizer>>beginFrame  MK3DRasterizer>>render:explode:on:
MK3DSceneTemplate>>render3D:explode:on: ...
```

That is `Float64Array new: w * h` at `src/MK-Pipeline/MK3DRasterizer.class.st:66` with `Float64Array`
still undeclared. 2D scenes and the 2D gallery are unaffected. `scripts/spec_video10.st` evaluates
the shim and the baseline first and then runs the same renderer.

### 4. `scripts/fresh.sh` and renders on Pharo 10

`scripts/fresh.sh` preloads `libfreetype`, `libharfbuzz`, `libfontconfig` and `libcairo` with
`LD_PRELOAD`. The tests are fine with it; a render is not. Gallery section 9 did not finish in 115 s
through `scripts/fresh.sh` and takes 8.4 s with the VM run directly. Not investigated, so no cause is
claimed here.

## Numbers that replace older claims

- `CHANGELOG.md:414` says "138 tests, 1 pre-existing error on Pharo 10
  (MKLayoutEngineTest testEditorDragSaveResetHeadless)". On round-23 the engine suite has 255 test
  methods and the extras suite has 43; the one error is still that test, but it lives in extras now
  and the reason is the missing `RSComposite>>when:do:for:` above.
- `docs/PHARO10_NOTES.md` on `pharo10-round21` says no engine code changed for Pharo 10 apart from
  the mesh editor. On round-23 that holds for `src/` as well: the Pharo 10 artefacts are
  `scripts/compat10.st`, `scripts/run_tests10.st`, `extras/run_extras_tests10.st` and
  `scripts/spec_video10.st`.
- The README's "115 SUnit tests pass" is stale on this branch: 255 engine test methods, all of them
  runnable on both images with the native library built.

## What to do on Pharo 10

1. Build the native library as usual: `bash scripts/build_native.sh`. Pharo 10 runs all 255 engine
   tests with it, including the mixed route that used to abort.
2. Run the engine tests with `scripts/run_tests10.st`; run the extras tests with
   `extras/run_extras_tests10.st` and expect `MKLayoutEngineTest>>testEditorDragSaveResetHeadless`
   to error until Roassal is the Pharo 12 one.
3. Evaluate `scripts/compat10.st` before rendering any 3D scene, or use `scripts/spec_video10.st`,
   which does it for you.
4. Run renders with the VM directly, not through `scripts/fresh.sh` (see above).

## What was not tested

- The gallery as a whole on Pharo 10: one 2D section (9) and two 3D specs were rendered, not all 55
  sections.
- `examples/hello.st` on Pharo 10 given as two files in one `st` invocation
  (`scripts/fresh.sh scripts/load_repo.st examples/hello.st`, the Pharo 12 form): it did not finish
  in 115 s here. The same example was not re-run in the single-file form.
- `scripts/spec_render.py`, `scripts/frame_gate.sh`, `scripts/run_gallery.sh` and the rest of the
  maintainer shell/Python tooling.
- The script/director path, audio, and TTS: not exercised on Pharo 10 or Pharo 12 here.
- The Pharo 12 render time for the 1920x1080 3D spec; the run was stopped at 115 s without finishing.
- Whether the mixed route, as opposed to the whole-native route, is what the 640x360 render used.
  The tests cover the mixed route directly (`MK3DMixedTest`, 8/8); the render proves the native
  family produces the reference frame.
