# Regression result (after authoring round 3)

Repo loaded into a fresh Pharo 12 image copy, one section at a time, 1920x1080, 20 fps. Sections 1-54 and 99: 55 of 55 DONE.

Round 7: after the last change, full run 55/55 DONE (/tmp/regress9.log), and all 55 sections are pixel-identical (psnr inf) to the previous full run (the round 5 code, with the round 6 code only checked on section 40). 54 tests pass.

Round 6: the round 5 code was re-run in full: 55/55 DONE, 0 ERR (all 55 from one run after the regex fix), 20 sections pixel-identical (6, 9, 26, 34, 35, 36, 37, 38, 39, 40, 41, 43, 44, 45, 46, 47, 49, 51, 52, 99). After that, GitAuto and DiagramSequence were split and checked with 52 tests plus section 40 (uses both) pixel-identical; the full 55 run was not repeated after this last change.

Round 5: 55/55 DONE in fresh images, 50 tests pass, 0 Undeclared warnings at load. The first full run had 2 errors (sections 52 and 53: the Undeclared fix also rewrote three symbol literals such as #MKWidgets in MKFormulaBarVisual, MKMatVecVisual, MKRangeBoxVisual); fixed, and only 52 and 53 were re-rendered (DONE) after the fix, the other 53 sections come from the first run. Pixel-identical (psnr inf) to renders from before round 5 or earlier: sections 6, 9, 26, 34, 35, 36, 37, 38, 39, 40, 41, 43, 44, 45, 46, 47, 49, 51, 52, 99. Sections 29-32 differ on purpose (round 3 caption, 31-34 dB). git, diff, walk and venn are used in sections 37, 39 and 52 (identical).

Round 4: 55/55 DONE in a fresh image, 46 tests pass; sections 35 (stack), 36 and 40 (sequence), 41 (table), 43 and 47 (plot) pixel-identical (psnr inf) to renders made with the code from before the change. Sections not using these builders were not pixel-compared in round 4 (they only have to render: DONE).

Round 3: 55/55 DONE in a fresh image, 42 tests pass; sections 6, 9, 26, 34, 36, 38, 39, 41, 43, 44, 45, 46, 47, 49, 51, 52 pixel-identical to renders from before the change (psnr inf); section 29-32 (code tour) differ on purpose, the caption is bigger (psnr about 31-34 dB). Pixel comparison (ffmpeg psnr over the whole video = inf, identical frames) against renders made before the builder change (re-checked in round 2): sections 6, 9, 26, 34, 36, 38, 39, 41, 43, 44, 45, 46, 47, 52 (14 of 55). The others were not pixel-compared. Earlier rounds' contact sheet: docs/regression_sheet.png (from the previous round, not regenerated).

| section | bytes | seconds |
|---|---|---|
| 1 | 94004 | 10.0 |
| 2 | 158667 | 8.4 |
| 3 | 127486 | 9.0 |
| 4 | 149406 | 7.0 |
| 5 | 163743 | 8.0 |
| 6 | 129696 | 6.0 |
| 7 | 84553 | 7.0 |
| 8 | 102347 | 7.0 |
| 9 | 179322 | 5.0 |
| 10 | 126082 | 8.0 |
| 11 | 188597 | 6.0 |
| 12 | 362590 | 8.0 |
| 13 | 118634 | 8.0 |
| 14 | 114891 | 6.0 |
| 15 | 496252 | 16.0 |
| 16 | 2186717 | 8.0 |
| 17 | 129945 | 7.0 |
| 18 | 199352 | 7.0 |
| 19 | 827251 | 6.0 |
| 20 | 324042 | 7.0 |
| 21 | 101825 | 6.0 |
| 22 | 177327 | 6.0 |
| 23 | 276523 | 9.0 |
| 24 | 216369 | 9.5 |
| 25 | 378532 | 6.0 |
| 26 | 139673 | 6.0 |
| 27 | 167758 | 7.0 |
| 28 | 111631 | 7.0 |
| 29 | 850233 | 38.1 |
| 30 | 444226 | 22.8 |
| 31 | 140441 | 10.9 |
| 32 | 181455 | 15.2 |
| 33 | 257716 | 8.0 |
| 34 | 113540 | 10.0 |
| 35 | 102687 | 8.0 |
| 36 | 119834 | 9.0 |
| 37 | 88770 | 8.0 |
| 38 | 160250 | 7.4 |
| 39 | 231440 | 9.0 |
| 40 | 145877 | 8.0 |
| 41 | 162195 | 8.0 |
| 42 | 76855 | 6.0 |
| 43 | 106839 | 8.5 |
| 44 | 287844 | 9.0 |
| 45 | 126143 | 7.0 |
| 46 | 213485 | 8.0 |
| 47 | 163676 | 7.0 |
| 48 | 62195 | 8.5 |
| 49 | 96473 | 8.0 |
| 50 | 114849 | 8.0 |
| 51 | 146306 | 9.0 |
| 52 | 152651 | 10.0 |
| 53 | 142808 | 10.0 |
| 54 | 92927 | 6.0 |
| 99 | 10670 | 1.0 |

## Round 8a (layout layer)
Full 55-section regression after the last source change: 55/55 DONE (the run was resumed twice after sandbox restarts, each section runs in its own fresh image). All 55 outputs pixel-identical to the round 7 outputs (ffmpeg psnr inf). 73 SUnit tests, 0 failures, 0 errors. New: examples/erd_school.st (auto frame and numeric-edit frame viewed) and a features frame (weak, identifying, composite, multi, derived, relationship attribute) viewed. Editor window UNTESTED.

## Round 8d (pipeline only)
Compared every source class/package against the delivered 8c archive. Changes are confined to MK-Pipeline and MK-Tests (full inventory in ROUND8D_SOURCE_DIFF.txt). In particular, all renderer, camera, animation and codeTour builder source files are unchanged. No new full-gallery run is claimed for 8d. The preceding full engine regression remains the 8b result reported at delivery: 55/55 DONE, pixel-identical to round 7. New C++ video: sampled frames are inspected after template changes, including heading/caption visibility during codeTour camera moves. Tests and final timings are in AUTHORING_COST.md.

Speed addendum verification: 113 SUnit tests (0/0), 4 Python cache-key tests. `scripts/verify_frame_memo.st` compares all 831 C++ preview frames at 640x360/6fps, exact BGRA bytes, with 437 frames reused. No render/animation/camera class changed. Two-worker probe decoded pixel equality: PSNR infinity. C++ corrected original-path render and Python cached-path render contact sheets inspected; changed-caption frame inspected. Historical full gallery results are not substituted for these new-path checks.
