# MK-Tests

SUnit tests.

| Class | Superclass | Purpose |
|---|---|---|
| `MKDiffTest` | `TestCase` | SUnit tests for the token LCS used by the code diff animation (MKTimeline>>tokenLcs:with:). |
| `MKLayoutTest` | `TestCase` | SUnit tests for the pure layout and chart maths: tidy tree layout, dagre-style ranking, flex and grid placement, nice axis ticks, force layout. |
| `MKPaceTest` | `TestCase` | SUnit tests for MKPace (narration and typing durations) and MKStagger (delay distribution). |
| `MKRateFunctionTest` | `TestCase` | SUnit tests for the rate function objects: lookup, reversal, composition, block curves and the merged MKRate curve set. |
| `MKRateTest` | `TestCase` | SUnit tests for the pure rate functions in MKRate: endpoints, monotonicity and name lookup. |
| `MKSmokeTest` | `TestCase` | Smoke test without rendering: a timeline with one mobject and a fade animation reports a positive end time. Full renders are covered by the gallery regression (scripts/run_gallery.sh). |
