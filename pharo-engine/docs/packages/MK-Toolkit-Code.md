# MK-Toolkit-Code

MKCodeTour: pace-tuned code explanation (selection, diff, magic move).

| Class | Superclass | Purpose |
|---|---|---|
| `MKArrayTrack` | `Object` | Array state track under a code lesson: one cell per value, a compared pair with a comparison chip, animated swaps, a shrinking end marker for the active range with a bound badge, green overlays on the sorted tail. |
| `MKRefTrack` | `Object` | Reference / copy track under a code lesson: one memory box per location, a name tag with an arrow for every variable, a box that covers every name pointing at it (a reference) versus one box per name (a copy), in-place value changes with a flash, and a note line. |
| `MKCodeTour` | `Object` | Code explanation builder: types code at a pace, dims other lines, adds selections, token marks, callouts, value badges, squiggles, output panels, tabs, scrolling views and an array track on a timeline. |
