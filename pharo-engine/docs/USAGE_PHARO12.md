# MK engine usage manual, Pharo 12

Verified on Pharo 12.0 (7d5f14c), 64-bit Linux, 1 CPU, 2 GB RAM. All commands below were run as shown. Run from `pharo-engine/` of this branch.

## 1. Install
```
mkdir -p /tmp/pharo12 && cd /tmp/pharo12 && curl -L https://get.pharo.org/64/120+vm | bash
```
Needs ffmpeg on PATH for mp4 output. Nothing else is installed.

## 2. Load or snapshot
Two ways to get the engine into an image.
- **Snapshot (recommended):** `PHARO_DIR=/tmp/pharo12 scripts/pharo12_snapshot.sh` builds `/tmp/pharo12/mk-preloaded`. No shim needed.
- **Cold load:** `PHARO_DIR=/tmp/pharo12 MK_REPO=$PWD scripts/fresh.sh scripts/load_repo.st scripts/spec_video.st`. Loading takes about 90 s each run.

## 3. Run commands
- Render a spec (2D or 3D) to mp4 from the snapshot:
  `PHARO_DIR=/tmp/pharo12 MK_SPEC=/abs/path/spec.json MK_OUT=/abs/path/out.mp4 scripts/fresh_snap.sh scripts/spec_video.st`
  `MK_SPEC` must be an absolute path (the script runs from the repo root).
- Gallery section N (writes `out/gallery_sN.mp4`):
  `MK_SECTION=N PHARO_DIR=/tmp/pharo12 scripts/fresh_snap.sh gallery/mk_gallery.st`
- Python wrapper that builds its own snapshot: `spec_render.py SPEC --mode full --jobs 1 --cold --out X.mp4` with `PHARO_DIR` set (31 s Arabic spec: 19.7 s on Pharo 10).
- Run one render at a time on a 1 CPU box. Run long jobs with `setsid nohup ... &`, since foreground calls may be killed at about 120 s.
- Canvas is fixed at 1920x1080. "4K" means `"aa": 2`.

## 4. 2D spec example
A spec is JSON with a list of scenes. Minimal (rendered in 2-3 s, byte-identical on Pharo 10 and 12):
```json
{"format":"mk-video-spec","version":1,"title":"Hello","width":1920,"height":1080,"fps":20,"output":"hello.mp4",
 "scenes":[{"kind":"title","text":"Hello engine","subtitle":"2D scene from a JSON spec","seconds":2}]}
```

## 5. 3D spec with the edit key
`examples/mesh_edit/strip_split_plane_spec.json` with `strip.obj` (same folder) is a verified example. Render with the command in section 3, e.g.
`PHARO_DIR=/tmp/pharo12 MK_SPEC=$PWD/examples/mesh_edit/strip_split_plane_spec.json MK_OUT=/tmp/strip.mp4 scripts/fresh_snap.sh scripts/spec_video.st`

Spec content:
```json
{
 "format": "mk-video-spec",
 "version": 1,
 "title": "after",
 "width": 1920,
 "height": 1080,
 "fps": 5,
 "output": "strip_split_plane.mp4",
 "scenes": [
  {
   "kind": "scene3D",
   "seconds": 1,
   "renderer": "depth",
   "aa": 1,
   "obj": "strip.obj",
   "scale": 260,
   "camera": [
    [
     0,
     0.0,
     0.0,
     500
    ]
   ],
   "explode": [
    [
     0,
     0
    ]
   ],
   "shell": [
    [
     0,
     1
    ]
   ],
   "parts": [
    {
     "name": "base",
     "color": [
      0.8,
      0.8,
      0.85
     ]
    },
    {
     "name": "leather",
     "color": [
      0.25,
      0.12,
      0.05
     ]
    }
   ],
   "edit": [
    {
     "op": "split_plane",
     "axis": "x",
     "at": 0.5
    },
    {
     "op": "label",
     "select": {
      "box": [
       -1,
       -1,
       -1,
       0.5,
       1,
       1
      ]
     },
     "name": "leather"
    }
   ]
  }
 ]
}
```
The `edit` key is a list of steps applied to the mesh before rendering (class `MK3DMeshEditor`). Full reference: `docs/ROUND21_MESH_EDITOR.md`.

## 6. Scene kinds
title, outro, codeTour, diff, flow, table, terminal, erdBuildUp, erdHighlight, erdMove, erdPinned, scene3D. Common keys: heading, texts, caption, captionY, seconds. Unknown keys are reported by `MKSpecValidator`.

## 7. Edit ops and selectors
Ops: subdivide, split_plane, label, remove, tint, move, rotate, weld, drop_small, panel (flat quad, `shape: "cyl"`, `shape: "disc"`), diagnose_labels.
Selectors: box, plane, fplane, facing, disc, label, not, all, any.
Parts colour is ignored for OBJs with baked vertex colours; use the `tint` step.

## 8. Tests
`MK_REPO=$PWD /tmp/pharo12/pharo /tmp/pharo12/Pharo.image st scripts/run_tests.st`
Result: 143 tests, 0 failures, 0 errors.
The 3D classes alone: 28 tests, all pass on both Pharo versions.

## 9. Troubleshooting
- Render fails to find the spec: use an absolute `MK_SPEC`.
- Killed after about 120 s: run detached with `setsid nohup`.
- Slow or odd timings: only one render at a time; noise between runs is 5-30%.
- Colours ignored on an OBJ: baked vertex colours, use `tint`.

## 10. Version notes and timings
- Loads with no changes. See `docs/PHARO12_VS_PHARO10.md` for the comparison.
- Gallery sections 23/24/29 on this version: 81.6 / 115.9 / 91.4 s mean; 370 s total gallery.
- 3D render: 69-74 s.
- Pharo 10 renders are about 10-13% faster on pure render; Pharo 12 total about 6% faster on the 2D gallery (includes load/startup). Differences are small; both produce the same output for the specs tested.
