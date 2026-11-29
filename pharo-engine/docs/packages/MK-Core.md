# MK-Core

Pure maths and timing: one rate-function family (MKRate curves plus MKRateFunction objects), stagger, pace, path utilities, tracker. No drawing.

| Class | Superclass | Purpose |
|---|---|---|
| `MKBlockRate` | `MKRateFunction` | A rate function defined by a one-argument block, for custom curves. |
| `MKComposedRate` | `MKRateFunction` | Two rate functions in sequence: second value: (first value: t). |
| `MKPace` | `Object` | Narration and typing pace helpers: seconds needed for N words at a given wpm, or N characters at a given cps. |
| `MKPathUtil` | `Object` | Polyline sampling and arc-length helpers used by MKFollowPath and text-along-path. |
| `MKRate` | `Object` | Rate functions (Manim set, CSS, spring and ease families). Class side only: each selector maps progress 0..1 to eased progress. Use MKRate named: #smooth value: 0.3 to look one up by name. |
| `MKRateFunction` | `Object` | Abstract rate function object: maps progress 0..1 to eased progress through value:. Subclasses: MKSelectorRate (a named curve of MKRate), MKReversedRate, MKComposedRate, MKBlockRate. Get one with MKRateFunction named: #smooth: or from: (a symbol, a block or another rate function). Combine with reversed and then:. |
| `MKReversedRate` | `MKRateFunction` | Mirrors another rate function: 1 - f(1 - t). Turns an ease-in into the matching ease-out. |
| `MKSelectorRate` | `MKRateFunction` | A named curve: forwards value: to the class-side selector of MKRate (for example #smooth: or #outBounce:). Unknown selectors are rejected when the object is created. |
| `MKStagger` | `Object` | Computes per-item start delays (1D and grid) in the style of GSAP stagger from/amount/ease. No GSAP code was used. |
| `MKTracker` | `Object` | A mutable number that animations (MKTrackTo) drive and updaters read; the Manim ValueTracker idea. |
