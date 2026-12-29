# Round 32: the filter question in motion, and a project-level default

Round 31 measured `nativeSupersample: 2` against the reference path's `aa: 2` on **stills**: 8-10x
faster, 4-6% of pixels differing, max channel step 65, mean absolute difference 0.05. A still cannot
say whether that difference is acceptable, because a filter that is slightly different and temporally
stable is a different proposition from one that shimmers. This round renders the same motion both ways
at 1920x1080 and measures every frame. It also closes the 1920x1080 half of round 30's 900-frame claim
at the current head, and adds the one thing the scene-level path keys were missing: a project-level
default that scenes inherit.

Nothing here changes a default. `nativeSupersample` is still absent from every shipped spec.

## 1. How the motion was measured

Three scenes, all `renderer: depth`, all `aa: 2`, at 1920x1080 and 20 fps:

| scene | why it is here | frames |
| --- | --- | --- |
| `camera/camera_param` scene 2 | one of the two scenes round 31 measured | 80 |
| `camera/camera_light` scene 2 | the other one | 80 |
| `camera/camera_real` scene 2 | a moving camera: yaw 0.9 to 2.05 rad over 3.5 s, a 66 degree orbit | 70 |

Each scene was rendered twice from the same spec file: once as shipped (reference path, `aa: 2`, the
native path refusing the sample count and falling back) and once with `nativeSupersample: 2` added to
that scene. The path each pass actually took was read from `MK3DSceneTemplate>>pathReport` after the
last frame: the reference pass reports *"native refused: samples 2 is not in the native path;
nativeSupersample is how a scene asks for it - drew with pure"*, the supersampled pass reports
*"native"*. `MK_NATIVE_DIR` was set for every run; without it the job silently draws the reference path
and the numbers would be a comparison of the reference path with itself.

Frames were drawn with the same draw call `MKSpecRenderJob` uses (canvas scaled to the job size, the
scene painted at `f / frames`) and the canvas bytes written out per frame, so the comparison is on the
engine's own output and not on an encoded video. 230 frame pairs in total.

Per frame: differing pixels (a pixel where any colour channel differs), mean absolute difference over
all three colour channels of every pixel, and the maximum channel step. Temporal behaviour is measured
three ways: the lag-1 autocorrelation of the differing-pixel count, the largest frame-to-frame jump in
that count relative to its mean, and the sign-flip rate - the fraction of pixel-channels whose
difference changes sign between consecutive frames, among those that differ in both.

## 2. Per-frame numbers

Sampled across the motion (every 10th frame of each scene), differing pixels out of 2,073,600:

| scene | frame | differing px | % | MAD | max step |
| --- | --- | --- | --- | --- | --- |
| `camera_param` s2 | 1 | 141,173 | 6.81 | 0.064 | 65 |
| | 12 | 141,645 | 6.83 | 0.065 | 65 |
| | 24 | 139,035 | 6.71 | 0.064 | 65 |
| | 35 | 133,832 | 6.45 | 0.062 | 65 |
| | 46 | 130,122 | 6.28 | 0.060 | 65 |
| | 57 | 124,237 | 5.99 | 0.057 | 65 |
| | 69 | 128,967 | 6.22 | 0.059 | 65 |
| | 80 | 126,135 | 6.08 | 0.058 | 65 |
| `camera_light` s2 | 1 | 141,173 | 6.81 | 0.064 | 65 |
| | 12 | 141,645 | 6.83 | 0.065 | 65 |
| | 24 | 139,035 | 6.71 | 0.064 | 65 |
| | 35 | 133,832 | 6.45 | 0.062 | 65 |
| | 46 | 130,122 | 6.28 | 0.060 | 65 |
| | 57 | 124,237 | 5.99 | 0.057 | 65 |
| | 69 | 128,967 | 6.22 | 0.059 | 65 |
| | 80 | 126,135 | 6.08 | 0.058 | 65 |
| `camera_real` s2 | 1 | 82,524 | 3.98 | 0.046 | 65 |
| | 11 | 83,017 | 4.00 | 0.047 | 65 |
| | 21 | 88,275 | 4.26 | 0.049 | 65 |
| | 31 | 87,546 | 4.22 | 0.049 | 65 |
| | 40 | 85,977 | 4.15 | 0.049 | 65 |
| | 50 | 88,217 | 4.26 | 0.049 | 65 |
| | 60 | 91,549 | 4.42 | 0.051 | 65 |
| | 70 | 93,512 | 4.51 | 0.051 | 65 |

`camera_param` and `camera_light` scene 2 are the same geometry (no `obj`, the same camera and the same
default kit), which is why their counts agree to the pixel; the light differs, so the MAD does not
agree quite as exactly.

The whole series, over every frame:

| scene | differing px mean (min-max) | % mean (min-max) | MAD mean (min-max) | max step | lag-1 autocorr | largest frame jump | sign flips |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `camera_param` s2 | 134,417 (115,333-147,958) | 6.48 (5.56-7.14) | 0.0621 (0.0540-0.0702) | 65 | 0.62 | 18,416 (13.7% of mean) | 0.000 |
| `camera_light` s2 | 134,417 (115,333-147,958) | 6.48 (5.56-7.14) | 0.0622 (0.0540-0.0703) | 65 | 0.62 | 18,416 (13.7% of mean) | 0.000 |
| `camera_real` s2 | 87,725 (82,524-94,185) | 4.23 (3.98-4.54) | 0.0486 (0.0464-0.0510) | 65 | 0.89 | 3,384 (3.9% of mean) | 0.000 |

Cost, in the frame-dump harness, which writes an 8 MB frame for every frame of both paths: the
reference pass ran about 1.4 s per frame and the native pass about 0.11 s per frame at 1920x1080. The
write is the same on both sides, so the ratio is mostly the draw. That is the same order as round 31's
`MKSpecRenderJob` numbers on stills (1064 ms against 109 ms).

## 3. Does it shimmer? No.

Three findings, in the order they matter:

- **The sign of the difference never flips.** Across all 230 frame pairs, at every pixel-channel that
  differs in two consecutive frames, the difference keeps its direction: sign-flip rate **0.000**. A
  shimmering filter alternates a pixel between too bright and too dark as the sample positions drift.
  This one does not alternate anywhere.
- **The differing-pixel count moves with the geometry, not against it.** Lag-1 autocorrelation 0.62 on
  the two camera scenes and 0.89 on the orbiting one, with no frame-to-frame spike: the largest jump
  over 80 frames is 13.7% of the mean on the camera scenes and 3.9% on `camera_real`. The count rises
  and falls over seconds as the silhouette grows and shrinks, which is what a stable filter difference
  does as it slides along an edge.
- **The difference sits on silhouette and shading steps, not as a field of noise.** Amplifying the
  difference by 4x on the peak frame of `camera_param` shows an edge outline over the body and the
  barrel, not a speckle across the background.

The difference is a stable bias of the same kind round 31 found on a still - up to one quantisation
step of 65 on the pixels where an edge falls between two sample positions, mean absolute difference
0.05 to 0.07 of a channel step. It moves with the picture; it does not flicker.

The clip that shows this is `round32_sidebyside.mp4`: 230 frames at 3840x1080, reference `aa: 2` on the
left and `nativeSupersample: 2` on the right of every frame, the three scenes in the order above. The
clip was delivered with the round and is not in this repository, which is why nothing here depends on
it: the numbers in section 2 are the record.

## 4. The 1920x1080 half of the 900-frame record

Round 30's pixel proof was 900 frames: its six scenes at both canvas sizes, before and after, 0
differing frame digests. Round 31 re-ran the 450 frames at 960x540 and, in a later commit on the same
branch, the 1920x1080 half. This round re-runs that 1920x1080 half independently, from a clean clone of
the pushed head, so the record does not depend on a single pass: `MKSpecRenderJob`, `memo 0`, fps 20,
`MK_NATIVE_DIR` set, frame sha256 from each job's manifest, base `7afebbb` against head:

| scene | frames | base `7afebbb` ms/frame | head ms/frame | differing digests |
| --- | --- | --- | --- | --- |
| `look/ao_pair` s1 | 50 | 19.3 | 44.5 | 0 |
| `look/ao_pair_noao` s1 | 50 | 20.5 | 18.7 | 0 |
| `camera/camera_param` s4 | 100 | 17.2 | 17.8 | 0 |
| `camera/camera_light` s4 | 100 | 12.6 | 12.8 | 0 |
| `camera/camera_trellis` s4 | 100 | 45.0 | 44.3 | 0 |
| `look/studio_still` s1 (reference, `aa: 2`) | 50 | 836.1 | 833.3 | 0 |
| **total, 450 frames** | | **52.6 s** | **51.9 s** | **0** |

**450 frames, 0 differing frame digests, all six manifest chains equal** - the same result round 31
reported for this half, reproduced from a clean clone. (The first row's
44.5 ms is the first scene in a cold image; the same scene re-measured warm in the 960x540 run of round
31 was 18.0 ms. It is noise on a 1 vCPU box, not a code change - the digests are identical.)

## 5. One project-level default for path and aa

Until now the path choice lived per scene: the `path` key (`native`, `pure`, `auto`), `strictPath`, and
`nativeSupersample`. A project that wants every scene on one path had to repeat it in every scene
dictionary. `MKVideoSpec` now takes the same two keys at the top of the spec file - `path` and `aa` -
and `MKVideoSpec>>templateFor:` merges them into the scene dictionary only where the scene does not
name its own:

```json
{ "format": "mk-video-spec", "version": 1, "path": "pure", "aa": 2,
  "scenes": [ { "kind": "scene3D", "renderer": "depth" },
              { "kind": "scene3D", "renderer": "depth", "path": "native" } ] }
```

The first scene draws pure at 2 samples; the second draws native because it says so. There is no
second mechanism: `templateFor:` was already the one funnel every scene goes through, and this adds a
merge in it, two accessors and the two keys in `readFrom:` and `asDictionary:`. No loader, no registry,
no new class, and no third path.

`MK3DPathTest>>testAProjectDefaultIsWhatASceneInherits` pins it: the inheriting scene takes the project
path and the project sample count, and the scene that names its own path wins.

Suite: **287 tests, 0 failures, 0 errors** (286 plus that one).

## 6. What this round does not claim

- It does not ship supersampling. No shipped spec carries `nativeSupersample`, no default changed, and
  the 450-frame digest proof above is with the option absent.
- It does not decide the look question. It answers the narrower one it was asked: the difference
  between the two paths in motion is stable, not flickering, and it is the owner's call whether a
  stable 4-7% edge difference at 8-10x the speed is worth shipping.
- It does not re-run round 30's 960x540 half; round 31 did that at the same head, and this round takes
  its result as given.
