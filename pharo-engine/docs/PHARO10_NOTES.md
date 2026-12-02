# Pharo 10 branch (pharo10-round21)

Pharo 10.0 (build 28169ae) with its own VM, not Pharo 12. This branch is round-21 plus Pharo 10 support and the reproductions of three reference videos. It is kept apart from the Pharo 12 branches (round-20, round-21).

## What differs from Pharo 12
- `Float64Array` does not exist: `scripts/compat10.st` defines a shim (Array subclass). Run it before loading the repo.
- `PackageOrganizer default` is nil: `scripts/run_tests10.st` uses `RPackageOrganizer`.
- No engine code was changed for Pharo 10 apart from the new MK3DMeshEditor work.
- Tests: 143 run, 0 failures, 1 error (MKLayoutEngineTest>>testEditorDragSaveResetHeadless, present before round 21, not investigated).

## Run
    scripts/pharo10_snapshot.sh        # builds the preloaded image (compat10 + engine) in $PHARO_DIR/mk-preloaded
    PHARO_DIR=/tmp/pharo scripts/fresh_snap.sh gallery/mk_gallery.st   (MK_SECTION=N)
    PHARO_DIR=/tmp/pharo python3 scripts/spec_render.py SPEC --mode full --jobs 1 --cold --out X.mp4
Without a snapshot: `scripts/fresh.sh scripts/compat10.st gallery/mk_gallery.st` (loads the repo, about 90 s cold).

## Measured timings (1 CPU, 2 GB box, Pharo 10, 1920x1080, 20 fps)
Fresh image per section (repo load included): sections 23, 24, 25, 27, 28, 29, 39, 40, 41, 42 plus the Arabic spec: 6 min 47 s total.
Preloaded snapshot, 11 gallery sections: 308 s total.
| section | s |
| 23 blur | 62 |
| 24 colour grading | 82 |
| 25 bloom | 38 |
| 26 springs | 6 |
| 27 path motion | 6 |
| 28 intra-line diff | 7 |
| 29 code toolkit | 77 |
| 39-42 diagrams | 9, 8, 7, 6 |
identity_spec.json via spec_render.py: 19.7 s wall for 31 s of video.
No Pharo 12 timing was measured on this box, so no Pharo 10 vs 12 comparison is claimed.

## Reference video reproductions (docs/pharo10/)
- video1_toolkit.mp4: gallery sections 23, 24, 25, 26, 27, 28, 29 (82.6 s).
- video2_diagrams.mp4: sections 39-42 (31 s).
- python_identity.mp4: examples/python/identity_spec.json (31 s).
Against the user's reference files (mean abs pixel diff, 0-255): video 2 0.0-0.3, video 3 0.05, video 1 0.07-0.2 for the first 54 s and 1.5-3.0 for the last 27 s (code toolkit layout differs by about 10-17 px; cmp_v1.png).
