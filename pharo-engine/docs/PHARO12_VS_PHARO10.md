# Pharo 12 vs Pharo 10 (branch pharo12-round21)

Pharo 12.0 (build 7d5f14c, `curl https://get.pharo.org/64/120+vm`) and Pharo 10.0 (build 28169ae, `64/100+vm`), same box (1 CPU, 2 GB), same preloaded-snapshot path (`scripts/fresh_snap.sh`), same sections, one process at a time, 2 runs each, wall seconds (`scripts/bench_versions.sh`). Gallery sections 23 blur, 24 colour grading, 29 code toolkit, 39-42 diagrams; "spec" is examples/python/identity_spec.json via scripts/spec_video.st (31 s video).

| item | Pharo 10 run1 / run2 (s) | Pharo 12 run1 / run2 (s) | mean 10 | mean 12 | 12 vs 10 |
|---|---|---|---|---|---|
| 23 | 87.4 / 87.1 | 80.6 / 82.6 | 87.2 | 81.6 | -6% |
| 24 | 117.2 / 114.5 | 114.6 / 117.1 | 115.8 | 115.9 | +0% |
| 29 | 108.8 / 106.5 | 91.6 / 91.1 | 107.7 | 91.4 | -15% |
| 39 | 13.8 / 13.6 | 10.3 / 12.6 | 13.7 | 11.4 | -16% |
| 40 | 13.0 / 11.8 | 10.0 / 10.4 | 12.4 | 10.2 | -18% |
| 41 | 11.7 / 10.6 | 10.7 / 9.2 | 11.1 | 9.9 | -11% |
| 42 | 7.5 / 7.2 | 7.1 / 6.1 | 7.3 | 6.6 | -10% |
| spec | 39.8 / 38.0 | 42.5 / 42.4 | 38.9 | 42.5 | +9% |
| total | | | 394.2 | 369.5 | -6% |

## Compatibility
- Pharo 12: the repo loads from the same sources with no changes and no shim (`scripts/pharo12_snapshot.sh` builds the snapshot).
- Pharo 10 (not in this branch): needs `scripts/compat10.st` (Float64Array shim) and `RPackageOrganizer` in the test runner; see branch pharo10-round21.

## Reading the numbers
Run to run noise on this box is large on the heavy sections (an earlier one-off Pharo 10 run of section 23 took 62 s, the benchmark runs 87 s and 90 s). Differences smaller than that are not evidence of a version effect. No renders or videos are stored in this branch.
