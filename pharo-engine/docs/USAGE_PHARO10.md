# MK engine usage manual, Pharo 10

Verified on Pharo 10.0 (28169ae), 64-bit Linux, 1 CPU, 2 GB RAM. All commands below were run as shown. Run from `pharo-engine/` of this branch.

## 1. Install
```
mkdir -p /tmp/pharo && cd /tmp/pharo && curl -L https://get.pharo.org/64/100+vm | bash
```
Needs ffmpeg on PATH for mp4 output. Nothing else is installed.

## 2. Load or snapshot
Two ways to get the engine into an image.
- **Snapshot (recommended, fast runs):** `PHARO_DIR=/tmp/pharo scripts/pharo10_snapshot.sh` builds `/tmp/pharo/mk-preloaded`. It runs `scripts/compat10.st` (Float64Array shim) first, then loads the repo. Pharo 10 needs the shim; without it you get "Float64Array is Undeclared / receiver of new: is nil".
- **Cold load (no snapshot):** `PHARO_DIR=/tmp/pharo MK_REPO=$PWD scripts/fresh.sh scripts/compat10.st scripts/load_repo.st scripts/spec_video.st`. Loading takes about 90 s each run.

## 3. Run commands
- Render a spec (2D or 3D) to mp4 from the snapshot:
  `PHARO_DIR=/tmp/pharo MK_SPEC=/abs/path/spec.json MK_OUT=/abs/path/out.mp4 scripts/fresh_snap.sh scripts/spec_video.st`
  `MK_SPEC` must be an absolute path (the script runs from the repo root).
- Gallery section N (writes `out/gallery_sN.mp4`):
  `MK_SECTION=N PHARO_DIR=/tmp/pharo scripts/fresh_snap.sh gallery/mk_gallery.st`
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
`PHARO_DIR=/tmp/pharo MK_SPEC=$PWD/examples/mesh_edit/strip_split_plane_spec.json MK_OUT=/tmp/strip.mp4 scripts/fresh_snap.sh scripts/spec_video.st`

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
`MK_REPO=$PWD /tmp/pharo/pharo /tmp/pharo/Pharo.image st scripts/run_tests10.st` (uses `RPackageOrganizer`; `PackageOrganizer default` is nil on Pharo 10).
Result: 143 tests, 0 failures, 1 error (`MKLayoutEngineTest>>testEditorDragSaveResetHeadless`, pre-existing, not investigated).
The 3D classes alone: 28 tests, all pass on both Pharo versions.

## 9. Troubleshooting
- "Float64Array is Undeclared / receiver of new: is nil": the snapshot was built without the shim. Rebuild it with `scripts/pharo10_snapshot.sh`.
- Render fails to find the spec: use an absolute `MK_SPEC`.
- Killed after about 120 s: run detached with `setsid nohup`.
- Slow or odd timings: only one render at a time; noise between runs is 5-30%.
- Colours ignored on an OBJ: baked vertex colours, use `tint`.

## 10. Version notes and timings
- Needs `scripts/compat10.st` and `RPackageOrganizer` in test runners.
- Gallery sections 23/24/29 on this version: 87.2 / 115.8 / 107.7 s mean; 394 s total gallery.
- 3D render: 62-65 s.
- Pharo 10 renders are about 10-13% faster on pure render; Pharo 12 total about 6% faster on the 2D gallery (includes load/startup). Differences are small; both produce the same output for the specs tested.
