# Running MK on Pharo 10

This is the practical companion to `docs/PHARO10_NOTES.md`, which has the measured numbers and the
two failures. Read the notes before deciding that Pharo 10 covers what you need.

Pharo 10 works for the engine and for 2D and 3D rendering on the pure Smalltalk path. It does not
work with the native rasteriser library built, and one extras test needs a Pharo 12 Roassal.

Every command below was run on this branch, on Linux x86_64. Where a command was not run, it says
so.

## 1. Get Pharo 10

```
mkdir -p ~/pharo10 && cd ~/pharo10
curl -sSL https://get.pharo.org/100+vm | bash
./pharo Pharo.image eval "Smalltalk version"      # 'Pharo10.0.0'
```

That folder is `PHARO_DIR` below. It holds `pharo`, `Pharo.image`, `Pharo.changes`, `*.sources` and
`pharo-vm/`.

The renderer needs the same system libraries as on Pharo 12: Cairo, Pango, FreeType, HarfBuzz,
Fontconfig, and `ffmpeg` on the PATH. On Pharo 10 no preload of those libraries is needed; see the
note in section 5.

## 2. Do not build the native rasteriser library

`scripts/build_native.sh` builds `native/libmkraster.so`. On Pharo 10 a scene that mixes parts the
native path accepts with parts it refuses then corrupts the image's heap and aborts the VM
(`docs/PHARO10_NOTES.md`, "What broke"). If the file is already there, remove it:

```
rm -f native/libmkraster.so
```

Without it `MK3DNativeRasterizer` reports unavailable and every scene stays on the reference path.
That is the configuration below, and the one the tests pass in.

## 3. Run the engine tests

```
PHARO_DIR=~/pharo10 MK_REPO=$PWD scripts/fresh.sh scripts/run_tests10.st
```

Prints `TESTS 209 failures 0 errors 0` after about 28 s (2.8 s of it the load). The other 46 test
methods in `MK-Tests` are native rasteriser parity tests and skip themselves when
`native/libmkraster.so` is absent. `run_tests10.st` evaluates `scripts/compat10.st` first, which is
what makes `Float64Array` exist.

## 4. Run the extras tests

`extras/run_extras_tests.st` uses `PackageOrganizer`, which does not exist on Pharo 10 (the global
is nil, so it fails with `receiver of "default" is nil`). Use the ported runner:

```
PHARO_DIR=~/pharo10 MK_REPO=$PWD scripts/fresh.sh extras/run_extras_tests10.st
```

Prints `TESTS 43 failures 0 errors 1` with
`FAIL MKLayoutEngineTest>>#testEditorDragSaveResetHeadless`. That test builds a Roassal editor
canvas and calls `when:do:for:`, which Pharo 10's Roassal does not answer
(`extras/src/MK-Layout-Gallery/MKLayoutEditor.class.st:102`). Everything else in extras passes.

## 5. Render on Pharo 10: run the VM directly, not through `scripts/fresh.sh`

`scripts/fresh.sh` preloads `libfreetype`, `libharfbuzz`, `libfontconfig` and `libcairo` with
`LD_PRELOAD`. With that preload, a render on Pharo 10 did not finish in 115 s here (gallery
section 9, which takes 8.4 s without it); it was not investigated further. The tests are fine with
the preload, the renders are not, so run the renders directly:

```
PHARO=~/pharo10
T=$(mktemp -d) && cp $PHARO/Pharo.image $PHARO/Pharo.changes $PHARO/*.sources $T/
cd /path/to/pharo-engine
MK_REPO=$PWD MK_SECTION=9 $PHARO/pharo --headless $T/Pharo.image st extras/gallery/mk_gallery.st
```

Gallery section 9 (1920x1080, 100 frames) took 8.4 s and produced a valid H.264 file. 2D scenes
need no shim.

## 6. Render a 3D scene

`scripts/spec_video.st` does not load the shim, so a 3D spec stops at the first frame with
`receiver of "new:" is nil` inside `MK3DRasterizer>>beginFrame`. `scripts/spec_video10.st` evaluates
`scripts/compat10.st` and `scripts/load_repo.st` first, then runs the same renderer:

```
PHARO=~/pharo10
T=$(mktemp -d) && cp $PHARO/Pharo.image $PHARO/Pharo.changes $PHARO/*.sources $T/
cd /path/to/pharo-engine
MK_REPO=$PWD MK_SPEC=examples/look/shadow_spec.json MK_OUT=out/shadow.mp4 \
  $PHARO/pharo --headless $T/Pharo.image st scripts/spec_video10.st
```

`examples/look/shadow_spec.json` (1920x1080, 20 fps, 2.5 s, 50 frames) took 105.7 s, about 2.1 s
per frame, and produced a valid H.264 file with the expected image. The shim's `Float64Array` holds
boxed `Float`s, so the depth path is slower than on Pharo 12; the pixels are the same, bit for bit
(`docs/PHARO10_NOTES.md`).

`MK_SPEC_ONLY=1` builds the scenes without rendering, which is a fast way to check that a spec
loads (verified on `examples/look/shadow_spec.json`).

## 7. What to expect

| | Pharo 10 | Pharo 12 |
| --- | --- | --- |
| engine tests | 209 run, 209 pass, 46 skipped | 255 run, 255 pass (with the library) |
| extras tests | 43 run, 42 pass, 1 error | 43 run, 43 pass |
| 3D rendering | works, reference path only | works, native path available |
| native rasteriser library | must not be built | supported |

If you need the native path, or the extras editor test, use Pharo 12.
