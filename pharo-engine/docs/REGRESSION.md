# Regression result (after deep OO redesign)

Repo loaded into a fresh Pharo 12 image copy, one section at a time, 1920x1080, 20 fps. Sections 1-54 and 99: 55 of 55 DONE. Thumbnail sheet of mid-frames: docs/regression_sheet.png (viewed as thumbnails only; mid-frames of 15 and 48 fall inside transitions).

Pixel comparison against the pre-redesign renders (same repo at the first refactor, rendered fresh): sections 6, 9, 26, 38, 39, 44, 46, 52, ffmpeg psnr over the whole video = inf (identical decoded frames) for all 8. These cover rate functions, springs, tree layout, flowchart rank, force layout, flex/grid. Comparison with the original pre-refactor renders (before the first refactor) was not done.

| section | bytes | seconds of video |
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
