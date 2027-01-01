# Running MK on Pharo 10

Pharo 10 runs the engine, the tests and the renders, with the native rasteriser library built.
`docs/PHARO10_NOTES.md` has the measured numbers, the one extras test that needs a Pharo 12 Roassal,
and the history of the shim.

Every command below was run on branch round-23, on Linux x86_64. Where a command was not run, it
says so.

## 1. Get Pharo 10

```
mkdir -p ~/pharo10 && cd ~/pharo10
curl -sSL https://get.pharo.org/100+vm | bash
./pharo Pharo.image eval "Smalltalk version"      # 'Pharo10.0.0'
```

That folder is `PHARO_DIR` below. It holds `pharo`, `Pharo.image`, `Pharo.changes`, `*.sources` and
`pharo-vm/`.

The renderer needs the same system libraries as on Pharo 12: Cairo, Pango, FreeType, HarfBuzz,
Fontconfig, and `ffmpeg` on the PATH.

## 2. Build the native rasteriser library

```
bash scripts/build_native.sh          # builds native/libmkraster.so, checks the ABI first
```

This is supported on Pharo 10 as of the shim in `scripts/compat10.st`, which defines `Float64Array`
as a real 8-byte bits array. Before that it was not: the native mixed route wrote doubles through a
pointer to boxed `Float` objects and aborted the VM. `docs/PHARO10_NOTES.md` has the whole story.

Without the library the engine still works; the 46 native parity tests skip themselves and every
scene stays on the reference path.

## 3. Run the engine tests

```
PHARO_DIR=~/pharo10 MK_REPO=$PWD scripts/fresh.sh scripts/run_tests10.st
```

Prints `TESTS 255 failures 0 errors 0` with the library built (29.2 s here, of which 2.8 s is the
load), and `TESTS 209 failures 0 errors 0` without it. `run_tests10.st` evaluates
`scripts/compat10.st` first, which is what makes `Float64Array` exist.

## 4. Run the extras tests

`extras/run_extras_tests.st` uses `PackageOrganizer`, which does not exist on Pharo 10 (the global is
nil, so it fails with `receiver of "default" is nil`). Use the ported runner:

```
PHARO_DIR=~/pharo10 MK_REPO=$PWD scripts/fresh.sh extras/run_extras_tests10.st
```

Prints `TESTS 43 failures 0 errors 1` with
`FAIL MKLayoutEngineTest>>#testEditorDragSaveResetHeadless`. That test builds a Roassal editor canvas
and calls `when:do:for:`, which Pharo 10's Roassal does not answer
(`extras/src/MK-Layout-Gallery/MKLayoutEditor.class.st:102`). Everything else in extras passes.

## 5. Render on Pharo 10: run the VM directly

`scripts/fresh.sh` preloads `libfreetype`, `libharfbuzz`, `libfontconfig` and `libcairo` with
`LD_PRELOAD`. The tests are fine with that; a render is not. Gallery section 9 did not finish in
115 s through `scripts/fresh.sh` and takes 8.4 s with the VM run directly, so run renders like this:

```
PHARO=~/pharo10
T=$(mktemp -d) && cp $PHARO/Pharo.image $PHARO/Pharo.changes $PHARO/*.sources $T/
cd /path/to/pharo-engine
MK_REPO=$PWD MK_SECTION=9 $PHARO/pharo --headless $T/Pharo.image st extras/gallery/mk_gallery.st
```

Gallery section 9 (1920x1080, 100 frames) took 8.4 s and produced a valid H.264 file. 2D scenes need
no shim.

## 6. Render a 3D scene

`scripts/spec_video.st` does not load the shim, so a 3D spec through it stops at the first frame with
`receiver of "new:" is nil` inside `MK3DRasterizer>>beginFrame`. `scripts/spec_video10.st` evaluates
`scripts/compat10.st` and `scripts/load_repo.st` first, then runs the same renderer:

```
PHARO=~/pharo10
T=$(mktemp -d) && cp $PHARO/Pharo.image $PHARO/Pharo.changes $PHARO/*.sources $T/
cd /path/to/pharo-engine
MK_REPO=$PWD MK_SPEC=examples/look/shadow_spec.json MK_OUT=out/shadow.mp4 \
  $PHARO/pharo --headless $T/Pharo.image st scripts/spec_video10.st
```

`examples/look/shadow_spec.json` (1920x1080, 20 fps, 2.5 s, 50 frames) took 105.7 s with the shim as
it was before this branch's rewrite and did not finish inside 118 s with the current one; the
reference path is slower now because `Float64Array` access goes through a bits codec instead of an
array store (`docs/PHARO10_NOTES.md`). It produces a valid H.264 file with the expected image. The
spec pins `"renderer": "depth"`, so it uses the reference path; drop that key and the engine picks
the native path when the library is built, which is much faster (7.7 s for the 1080p spec against
105.7 s for the reference path at the same size, on the older shim). Its frame is byte-identical to
Pharo 12's native frame; it is not identical to the reference path's frame on this scene, and
`docs/PHARO10_NOTES.md` says what that difference looks like.

`MK_SPEC_ONLY=1` builds the scenes without rendering, which is a fast way to check that a spec
loads.

## 7. What to expect

| | Pharo 10 | Pharo 12 |
| --- | --- | --- |
| engine tests, library built | 255 run, 255 pass | 255 run, 255 pass |
| engine tests, no library | 209 run, 209 pass, 46 skipped | 209 run, 209 pass, 46 skipped |
| extras tests | 43 run, 42 pass, 1 error | 43 run, 43 pass |
| 3D rendering | works, reference and native paths | works, reference and native paths |
| native rasteriser library | supported | supported |

The two remaining Pharo 10 gaps are the extras editor test, which needs a Pharo 12 Roassal, and the
`scripts/fresh.sh` preload for renders, which is why section 5 runs the VM directly.
