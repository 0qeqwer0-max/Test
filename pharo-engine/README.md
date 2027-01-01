# MK / pharo-engine — project map

What this is: a full reading of `pharo-engine` on branch **round-23** of `github.com/0qeqwer0-max/Test`, with every file indexed by what it does, an ERD for every package, and a check of the claim that the repo carries a Pharo 12 version and a Pharo 10 version.

Everything below was counted or read in the tree on 1 January 2027. Where I am repeating the repo's own claim instead of something I checked myself, it says so. Section 9 separates the two.

## ملخص بالعربية

- المشروع اسمه MK (Montage Kit): محرك فيديو لبايثارو يبني مشاهد من أشكال ونصوص وأكواد ومخططات، ويصدّرها mp4 عبر Cairo وPango ومكتبة أصلية على جانب ffmpeg.
- عدد الملفات 538، موزعة على 25 مكتبة (package) و269 كلاس.
- الريبو مقسوم إلى قسمين: `src/` وهو المحرك (12 مكتبة، 177 كلاس)، و`extras/src/` وهو طبقة الرسوميات والمعرض (11 مكتبة، 92 كلاس). الرَند 39 نقل الطبقة الثانية خارج بناء المحرك، لكنها ما زالت في نفس الريبو وتُحمَّل فوقه.
- **بخصوص نسختي فاريو 10 و12:** الكود المصدري نسخة واحدة فقط. لا يوجد مجلد `pharo10/` ولا `pharo12/` ولا شجرة مصادر ثانية. الفرق كله ثلاثة أشياء: (1) طبقة توافق صغيرة لفاريو 10 هي `scripts/compat10.st` و`scripts/run_tests10.st` و`extras/run_extras_tests10.st` و`scripts/spec_video10.st`، و(2) فرعان اسمهما `pharo10-round21` و`pharo12-round21` يفترقان من نفس الكوميت ويملكان نفس ملفات `.st` بالضبط، و(3) مستندات وسكربتات مختلفة في كل فرع.
- جُرِّبت النسختان فعلياً على نفس الجهاز: 255 اختباراً من 255 تنجح على فاريو 10 وعلى فاريو 12 مع بناء المكتبة الأصلية `libmkraster.so`، والرندرة ثلاثية الأبعاد تعمل على النسختين. كان `compat10.st` معطوباً في الأصل (يعرّف `Float64Array` كـ`Array` من كائنات `Float`، فتكتب المكتبة الأصلية أرقاماً فوق مؤشرات الكائنات ويسقط الـVM)؛ أُصلح في هذا الفرع. التفصيل والأرقام في القسم 5.
- لذلك عبارة "الريبو به إصداران" صحيحة على مستوى الفروع، وغير صحيحة على مستوى الملفات: لا يوجد ملف مصدري واحد يخص فاريو 10 دون فاريو 12. التفصيل الكامل والدليل في القسم 5.
- الملفات المرفقة: `ERD.svg` (مخطط المكتبات كصورة تُفتح بأي متصفح)، `ERD.md` (نفس المخطط بـMermaid مع جرد كل كلاس في كل مكتبة)، `INDEX.md` (فهرس كل الـ538 ملفاً).

## 1. Files delivered

| File | What it is |
|---|---|
| `README.md` | this file: the map, the package summary, the Pharo 10/12 finding, and what was verified |
| `ERD.svg` | the package diagram as a self-contained SVG image. Opens in any browser or image viewer, no plugins, no network |
| `ERD.md` | the same graph as Mermaid (renders on GitHub), then a class-by-class roster for every one of the 25 packages |
| `INDEX.md` | all 538 files, grouped by folder, each with what it is for |

`ERD.md` and `INDEX.md` describe the tree; `ERD.svg` is the picture. Read `README.md` first.

## 2. What the project is

MK (Montage Kit) is a video engine written in Pharo. A scene is built from *mobjects* (shapes, text, code, diagrams), animated along a timeline with Manim-style rate functions, and rendered to mp4 through Cairo and Pango for the 2D drawing and a C++ native library for the 3D depth rasteriser. Scenes can be written in Smalltalk or described as JSON specs (`mk-video-spec`) that a validator checks and a render job executes.

The repo is a working prototype, not a library release. It carries its own harness (frame gates, digest comparisons, test runners) and a long record of numbered rounds in `docs/`, each round a note saying what shipped, what was measured and what was refused.

Size, counted from the tree:

| | Packages | Classes | Nonblank lines |
|---|---:|---:|---:|
| Engine (`src/`) | 12 | 177 | 18,798 |
| Extras (`extras/src/`) | 11 | 92 | 6,174 |
| **Total** | **25** (plus 2 baselines) | **269** | **24,972** |

The engine nonblank count (18,798) matches `docs/INVENTORY.md`'s own post-round-39 figure exactly, which is a useful independent check that the tree is the one that document describes.

## 3. Layout of the repo

| Path | Files | What lives there |
|---|---:|---|
| `src/` | 191 | the engine: 12 Tonel packages plus `BaselineOfMK` |
| `extras/` | 110 | the 2D and gallery layer moved out of the engine in round 39: 11 Tonel packages plus `BaselineOfMKExtras`, its loaders and the gallery script |
| `examples/` | 121 | JSON scene specs, OBJ/GLB meshes, and the source files (`python/`, `cpp/`, `tsql/`) that the code-review scenes display |
| `docs/` | 67 | round notes from 8d to 39, the gate records, the inventory, the authoring and layout guides, one reference page per package |
| `scripts/` | 37 | the harness: image loaders, snapshot builders, frame gates, the Python renderers and the code generators |
| `native/` | 5 | `libmkraster` C++ (two files, round 24 and round 25) and the mkr2 record definition |
| `contrib/` | 1 | the uFFI binding to `libmkchar` |
| root | 6 | `README.md`, `ARCHITECTURE.md`, `CHANGELOG.md`, `NOTICE`, `LICENSE.md`, `.gitignore` |

Two files are **generated and must not be edited by hand**: `native/mkr2_layout.h` and `src/MK-Native/MKRasterLayout.class.st`. Both come from `native/mkr2_layout.json` via `scripts/gen_abi.py`, and `scripts/build_native.sh` runs the generator with `--check` before compiling so drift fails the build.

## 4. The two baselines

The build is split in two, and this is the single most important structural fact about the repo. Round 39 moved the 2D and gallery layer out of the engine baseline. It relocated, it did not delete: every class is the same Tonel file in a directory of its own.

**`src/BaselineOfMK`** declares 12 packages and is self-contained. Its `requires:` graph:

```
MK-Core
MK-Layout
MK-Mobjects        requires MK-Core
MK-Native          requires MK-Core
MK-Animation       requires MK-Mobjects
MK-Render          requires MK-Native
MK-Toolkit-Base    requires MK-Animation
MK-Visuals         requires MK-Toolkit-Base, MK-Layout
MK-Toolkit-Code    requires MK-Toolkit-Base
MK-Tech            requires MK-Toolkit-Base, MK-Layout
MK-Pipeline        requires MK-Visuals, MK-Layout, MK-Render, MK-Toolkit-Base
MK-Tests           requires MK-Tech, MK-Core, MK-Animation, MK-Pipeline
```

Groups: `Core` (the eleven non-test packages), `Tests` (`MK-Tests`), `default` (both).

**`extras/src/BaselineOfMKExtras`** declares 11 packages: `MK-Charts`, `MK-Toolkit-Widgets`, `MK-Layout-Gallery`, `MK-Visuals-Gallery`, `MK-Characters`, `MK-Props`, `MK-Filters`, `MK-Director`, `MK-Audio`, `MK-Script`, `MK-Extras-Tests`.

It uses load **order**, not `requires:`, and its own class comment explains why: Metacello's `requires:` can only name a package the same baseline declares, and everything the extras depend on belongs to `BaselineOfMK`. So the extras are always loaded *on top of* the engine, never instead of it. `extras/load_extras.st` does that with `onConflictUseLoaded`.

`BaselineOfMK` contains no reference to extras. The engine builds and its gates pass with `extras/` absent; `extras/README.md` records that as 26/26 3D frames, 5/5 job stills, 37/37 spec stills and 255 tests.

## 5. The Pharo 10 / Pharo 12 finding

The claim was that the repo carries two versions, one that works on Pharo 12 and one on Pharo 10, and that the files of each can be listed. I checked it against the repo, and then I ran both.

### The short answer

**The source code is one tree. There is no Pharo 10 version of the engine and no Pharo 12 version of the engine — there is one set of Tonel sources, and Pharo 10 additionally needs a compatibility layer.**

I downloaded Pharo 10.0.0 (VM 9.0.22) and Pharo 12.0.0SNAPSHOT, built `native/libmkraster.so`, and ran the engine suite, the extras suite and 3D renders on both. With the compatibility layer as it now stands on this branch, **both images run 255 of 255 engine tests and render 3D video**. That was not true of the layer as it was committed: it aborted the VM on Pharo 10 whenever the native rasteriser library was built. The defect and the fix are in the next two parts, and in full in `docs/PHARO10_NOTES.md`.

### What Pharo 10 actually needs

| File | Why |
|---|---|
| `scripts/compat10.st` | Defines `Float64Array`, which Pharo 10 does not have, as a **variable double word subclass** of `ArrayedCollection` with `at:`, `at:put:`, `atAllPut:` and `new:` over the binary64 bits. Only runs when the class is absent, so it does nothing on Pharo 12. |
| `scripts/run_tests10.st` | The engine test runner. `PackageOrganizer default` is `nil` on Pharo 10, so it walks `RPackageOrganizer default packageNamed: 'MK-Tests'` instead. |
| `extras/run_extras_tests10.st` | The same port for `MK-Extras-Tests`, which `extras/run_extras_tests.st` cannot find on Pharo 10. |
| `scripts/spec_video10.st` | `spec_video.st` does not load the shim, so a 3D spec on Pharo 10 stops at the first frame with `receiver of "new:" is nil` inside `MK3DRasterizer>>beginFrame`. This evaluates the shim and the baseline first, then runs the same renderer. |

`compat10.st` creates its `MK-Compat10` package at runtime; it is not declared in any baseline.

### The shim was wrong, and it cost the VM

The shim on the branch defined `Float64Array` as an `Array` subclass, so the "doubles" were object
pointers to boxed `Float`s. On Pharo 12 `Float64Array` is a bits class: eight raw bytes per element,
`isBits = true`. That difference is invisible until something outside the image reads the array.

`MK3DNativeRasterizer>>addrOfDoubles:` does exactly that: it pins the depth buffer and hands its
address to C, and `native/mkraster.cpp` writes `depth[at] = zinv` through a `double*`
(`native/mkrnative.cpp:377`, reached from `mkr2_frame_into` at line 733). With an `Array` under it,
C wrote eight-byte doubles over the image's object pointers. The heap was corrupt from that frame
on, and the VM died at the next allocation:

```
[ERROR] error (src/debug.c:45):Recursive not understood error encountered
	(Aborted)
```

exit 255, no test results printed. `MK3DMixedTest` — the round 35 route that mixes native parts and
reference parts in one frame — aborted in 5 of its 8 tests. Every other class passed, and Pharo 12
was green on the same checkout, which is why the shim looked harmless: the pure native path lets the
library own its depth buffer (`native/mkrnative.cpp:684-694`), and only the mixed route passes the
image's array across.

The fix is in `scripts/compat10.st` on this branch: `ArrayedCollection variableDoubleWordSubclass:`
gives a real 8-byte bits array, and `at:`/`at:put:` convert through
`Float fromIEEE64Bit:` and `((f basicAt: 1) bitShift: 32) + (f basicAt: 2)`. Measured after the
change: `MK3DMixedTest` 8/8, the whole engine suite 255/255 on Pharo 10 with the library built, and
a 3D render whose decoded frame is byte-identical to the same spec on Pharo 12.

### Measured on one machine

Linux x86_64, one vCPU, 1 GB RAM; `g++` 11.4.0; `native/libmkraster.so` built; every run on a copy
of the image.

| | Pharo 10.0.0 | Pharo 12.0.0 |
|---|---|---|
| load the engine (13 packages, 177 classes, Metacello) | 2.82 s | 3.09 s |
| engine tests, library built | 255 run, 255 passed, 0 failures, 0 errors | 255 run, 255 passed, 0 failures, 0 errors |
| engine test wall time | 29.2 s | 22.0 s |
| engine tests, no library | 209 run, 209 passed, 46 skipped | 209 run, 209 passed, 46 skipped |
| extras tests | 43 run, 42 passed, 1 error | 43 run, 43 passed |
| 3D still, 640x360, native path | 6.3 s | 21.0 s |
| 3D video, 1920x1080, 50 frames, native path | 7.7 s | 8 s |
| 3D still, 640x360, reference path forced | 69.7 s | not measured |
| 3D video, 1920x1080, 50 frames, reference path forced | 105.7 s with the earlier shim, not finished inside 118 s with this one | not completed in a 115 s window |
| 2D gallery section 9, 1920x1080, 100 frames | 8.4 s | not measured |

The 46 skips are the native parity tests skipping themselves when the library is not built. The one
extras error on Pharo 10 is `MKLayoutEngineTest>>testEditorDragSaveResetHeadless`: it builds a
Roassal canvas and calls `RSComposite>>when:do:for:`, which Pharo 10's Roassal does not answer
(`extras/src/MK-Layout-Gallery/MKLayoutEditor.class.st:102`). Nothing else in extras depends on it.

The new shim is not free: its `at:` and `at:put:` convert through the binary64 bits, so the
reference path, which touches the depth buffer per pixel, is slower than it was with the `Array`
shim. The native path — the one the old shim could not run at all — is more than ten times faster
than the reference path on the same scene, which is the reason to build the library on Pharo 10.

### What is genuinely per-version, and where it lives

The "two versions" exist at the level of **branches and documentation**, not source files:

- There is no `pharo10/` or `pharo12/` directory anywhere in the repo, on any branch.
- Branches `origin/pharo10-round21` and `origin/pharo12-round21` both fork from the same commit (`6268ddc`, round-21).
- `git diff origin/pharo10-round21 origin/pharo12-round21` shows **zero differences in any `.st` file**, in `src/`, in `extras/`, or in the baselines. The entire diff is docs, scripts and binary artifacts.

Only on branch `pharo10-round21`:

| File | What it is |
|---|---|
| `docs/PHARO10_NOTES.md` | what differs on Pharo 10, the measured timings, the reference-video reproductions |
| `docs/USAGE_PHARO10.md` | the usage manual for Pharo 10 |
| `docs/pharo10/cmp_v1.png`, `video1_toolkit.mp4`, `video2_diagrams.mp4`, `python_identity.mp4` | the reproduced reference videos and the comparison still |
| `scripts/pharo10_snapshot.sh`, `scripts/pharo10_gallery_timed.sh` | the preloaded image builder and the timed gallery run |

Only on branch `pharo12-round21`:

| File | What it is |
|---|---|
| `docs/PHARO12_VS_PHARO10.md` | the side-by-side benchmark table |
| `docs/USAGE_PHARO12.md` | the usage manual for Pharo 12 |
| `scripts/pharo12_snapshot.sh`, `scripts/bench_versions.sh` | the snapshot builder without the shim, and the benchmark harness |

On **round-23** the Pharo 10 support is now both present and documented: the four scripts above plus
`docs/PHARO10_NOTES.md` and `docs/USAGE_PHARO10.md`, which carry the measured numbers for this
branch. The older branch's notes describe round-21 and its own shim, so they are not a substitute.

### How to state it to someone asking "which files are the Pharo 10 version?"

> There is no Pharo 10 version of the source. The same Tonel sources run on both. Pharo 10 needs `scripts/compat10.st` (a real bits `Float64Array`), `scripts/run_tests10.st` and `extras/run_extras_tests10.st` (runners that use `RPackageOrganizer`), and `scripts/spec_video10.st` to render a 3D spec. The two "versions" are two sibling branches that differ only in docs, scripts and sample videos.

### What I did not verify here

- The gallery as a whole on Pharo 10: one 2D section and two 3D specs were rendered, not all 55 sections.
- `scripts/spec_render.py`, `scripts/frame_gate.sh` and the rest of the maintainer tooling on Pharo 10.
- The script/director path, audio and TTS on either image.
- The Pharo 12 time for the 1920x1080 3D spec; that run was stopped at 115 s without finishing.
- Why the same 640x360 native-path still takes 6.3 s on Pharo 10 and 21.0 s on Pharo 12 here. The clock says so; I did not chase it.

Section 9 separates everything above that I measured myself from what is still the repo's word.

## 6. The packages

Full detail, with a class-by-class roster and the dependency edges, is in `ERD.md`. Summary:

**Engine** — what `BaselineOfMK` loads, and therefore what a built image contains:

| Package | Classes | Role |
|---|---:|---|
| MK-Core | 10 | rate curves and timing primitives; no drawing |
| MK-Layout | 9 | layout strategies, the layout engine, positions files |
| MK-Visuals | 25 | the fluent builder layer, `MKVisual` plus 24 builders, and the ERD visual |
| MK-Mobjects | 8 | the mobject tree, state, drawing helpers, effect mobjects |
| MK-Animation | 32 | `MKAnim` and its 28 subclasses, the timeline, audio pulse |
| MK-Native | 11 | FFI bindings: Cairo, Pango, Av, libcrypto, libmkraster |
| MK-Render | 10 | canvas, scene, render tool, encoder, mux, QA probes |
| MK-Toolkit-Base | 1 | `MKToolkit`, the abstract shared base |
| MK-Toolkit-Code | 3 | code tour, array track, ref track |
| MK-Tech | 2 | dev visuals and diagrams toolkits |
| MK-Pipeline | 41 | the 3D path, the JSON spec system, the scene templates, the ERD model |
| MK-Tests | 24 | the SUnit suite |

**Extras** — what `BaselineOfMKExtras` loads on top:

| Package | Classes | Role |
|---|---:|---|
| MK-Visuals-Gallery | 36 | the gallery-only builders (cards, badges, charts, matrices, transitions) |
| MK-Props | 19 | `MKProp` and 18 scene props |
| MK-Script | 13 | the scene DSL: script, builder, text, narrated video, scene classes |
| MK-Extras-Tests | 5 | the SUnit suite for the extras |
| MK-Characters | 4 | Lottie player and character engine |
| MK-Toolkit-Widgets | 4 | widgets, transitions, math visuals, sheets |
| MK-Audio | 3 | audio envelope, silence trimmer, Edge TTS wrapper |
| MK-Layout-Gallery | 3 | flex and grid layouts, the layout editor |
| MK-Filters | 2 | post filters and frame effects |
| MK-Charts | 1 | the chart toolkit |
| MK-Director | 1 | shot-level scene direction |

`MK-Pipeline` is the centre of gravity: 41 classes and 5,984 nonblank lines, about a third of the engine. It holds both the 3D renderer family and the spec system that turns JSON into frames, which is the product's actual entry point (`MKSpecRenderJob`).

## 7. How it runs

Repeating the repo's own instructions. The test and render commands below were executed on both
images (see section 5); the snapshot, gate and Python tooling was not.

- **Requirements:** Pharo 12, 64-bit, on Linux x86_64. Cairo, Pango, FreeType, HarfBuzz, Fontconfig. `ffmpeg` on PATH. `PHARO_DIR` points at the folder holding the VM and image (default `/downloads/pharo`).
- **Load:** `PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st` prints `MK-LOADED`.
- **Snapshot (faster runs):** `scripts/build_snapshot.sh` once per source change, then `scripts/fresh_snap.sh SCRIPT.st` runs against a throw-away copy. Both copy the image to a temp folder first, so the real image is never touched.
- **Tests:** `scripts/fresh.sh scripts/run_tests.st` on Pharo 12. On Pharo 10, `scripts/run_tests10.st` instead, and `extras/run_extras_tests10.st` for the extras suite.
- **Render a spec:** `scripts/spec_render.py SPEC.json --mode full --jobs 1 --out out.mp4`.
- **Gates:** `scripts/frame_gate.sh 3d|job|spec` compares frame digests against references. `scripts/cut_package.sh` removes a package and runs the gate, which is how the round 39 keep-set was decided.

## 8. Where the repo's own docs are out of date

I found these while counting. They are worth knowing before trusting `ARCHITECTURE.md` or `README.md` as-is.

| Document | Says | Tree has |
|---|---|---|
| `ARCHITECTURE.md` | MK-Animation 31 classes | 32 |
| `ARCHITECTURE.md` | MK-Layout 6 classes | 9 |
| `ARCHITECTURE.md` | MK-Pipeline 40 classes | 41 |
| `ARCHITECTURE.md` | MK-Tech 3 classes | 2 |
| `ARCHITECTURE.md` | MK-Toolkit-Code 1 class | 3 (`MKArrayTrack`, `MKCodeTour`, `MKRefTrack`) |
| `ARCHITECTURE.md` | MK-Audio 2 classes | 3 |
| `ARCHITECTURE.md` | MK-Script 12 classes | 13 |
| `ARCHITECTURE.md` | "57 subclasses" of `MKVisual` | 24 in MK-Visuals, 36 in MK-Visuals-Gallery |
| `ARCHITECTURE.md` | no line for MK-Visuals, MK-Tests, MK-Toolkit-Base, or any extras package | all exist |
| `README.md` | "115 SUnit tests pass" | `docs/INVENTORY.md` reports 255 engine + 43 extras after round 39 |
| `README.md` | `gallery/mk_gallery.st` | `extras/gallery/mk_gallery.st`; there is no `gallery/` at the repo root |
| `docs/INVENTORY.md` | describes the pre-refactor tree in most sections | section 0b is the current one; the rest is kept as the record on purpose |

Only 18 of the 25 packages have a page in `docs/packages/`. Missing: `MK-Pipeline`, `MK-Charts`, `MK-Visuals-Gallery`, `MK-Layout-Gallery`, `MK-Extras-Tests`, and the two baselines. `ERD.md` covers all 25.

## 9. What I verified, and what I am repeating

**Verified by inspecting the tree and git** (all counts and structures in this README):
- 538 files, 25 packages, 269 classes, 149 in-repo inheritance edges — counted by walking the tree and parsing every Tonel class header.
- The 12 + 11 package declarations and the `requires:` graph — read from both baselines.
- Engine 177 classes / 18,798 nonblank lines, extras 92 / 6,174 — counted, and the engine figure matches `docs/INVENTORY.md`.
- The 83 package-to-package code reference pairs — found by scanning the Tonel bodies with comments and string literals stripped, so a mention in prose does not count as a dependency.
- Branch topology: `pharo10-round21` and `pharo12-round21` both descend from `6268ddc`; their diff contains no `.st` file.
- `scripts/compat10.st` and `scripts/run_tests10.st` are byte-identical on both Pharo branches, and `compat10.st` was byte-identical on round-23 too until this branch rewrote it (the `Array` subclass that aborted the VM, see section 5). `run_tests10.st` is still identical on all three.
- The four `MK-Pipeline` files that use `Float64Array` — found by grep over the sources.
- The stale counts in `ARCHITECTURE.md` and `README.md` — found by comparing their numbers to the tree.

**Measured by running both images on this machine** (Pharo 10.0.0, VM 9.0.22, and Pharo 12.0.0SNAPSHOT,
with `native/libmkraster.so` built; all numbers in section 5 and in `docs/PHARO10_NOTES.md`):

- Engine suite: 255 run, 255 passed, 0 failures, 0 errors on both images (29.2 s on Pharo 10, 20.4 s
  on Pharo 12), and 209 run with 46 skips on both when the library is not built.
- `MK3DMixedTest` 8/8 on both images, which is the class that aborted the Pharo 10 VM before the
  shim was rewritten.
- Extras suite: 43 run with 1 error on Pharo 10 (`MKLayoutEngineTest>>testEditorDragSaveResetHeadless`,
  `RSComposite>>when:do:for:` missing from Pharo 10's Roassal) and 43/43 on Pharo 12.
- The shim's numerics: identical normals sum, frame-word hash and depth-buffer hash on both images.
- 3D rendering on both images, and a decoded 1080p frame that is byte-identical between the native
  path on Pharo 10 and the native path on Pharo 12.
- The 2D gallery section 9 and the 1920x1080 3D spec render on Pharo 10, with their wall times.

**Repeated from the repo's own documents, not run by me:**

- All gate results (26/26 frames, 37/37 stills, and so on).
- All timing figures in `PHARO12_VS_PHARO10.md` and in the `pharo10-round21` notes, which describe a
  different branch, a different shim and a different machine.
- The claim that Pharo 14 does not work.
- The per-round history in `docs/` and `CHANGELOG.md`.
- The number of gallery sections that render on Pharo 12 (55); I rendered one section and two 3D
  specs on Pharo 10 and did not run the gallery on Pharo 12 at all.

**Inferred, and marked as such:**

- The role descriptions for each package in section 6 and in `ERD.md`. These are my summaries, written from the class lists, the class comments, `ARCHITECTURE.md` and the round notes — not text lifted from a single source. Where a class comment was absent or thin, the description is general.
- The grouping of the extras packages into two rows in `ERD.svg`. The extras baseline declares order, not dependencies, so that grouping is mine and is a layout choice, not a claim about the code.

## 10. Open questions

- Pharo 10 support is now real on round-23 and measured, but the surface it leaves is four scripts
  plus two documents that nothing else loads automatically: a 3D render still needs
  `scripts/spec_video10.st` rather than `scripts/spec_video.st`, and `scripts/fresh.sh` still hangs a
  render on Pharo 10 with its `LD_PRELOAD` line. Both are small enough to fold in properly if Pharo 10
  is meant to stay first-class.
- `MK-Extras-Tests` references 14 classes in `MK-Visuals-Gallery` while `MK-Toolkit-Widgets` references 27 — the extras are far more entangled with each other than the engine is. The declared order in `BaselineOfMKExtras` does not express that. If the extras are ever split further, those two edges are the ones to look at first.
- `MK-Animation` references three `MK-Core` classes (`MKRate`, `MKRateFunction`, `MKPathUtil`) but its baseline line declares only `requires MK-Mobjects`. It loads correctly because `MK-Mobjects` itself requires `MK-Core`, so the dependency is satisfied transitively. It is implicit rather than wrong, but a future reordering of `MK-Mobjects` would break `MK-Animation` without warning.
