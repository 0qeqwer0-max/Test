# MK-Characters

Character engine and Lottie player. No mouth or face animation by design.

| Class | Superclass | Purpose |
|---|---|---|
| `MKChar` | `MKLottie` | Character skeleton: bones with parents, shapes (rounded rects, ellipses), rim outline and glow. Built from Lottie data or procedurally (robo, narrator, skeptic, narratorF, doubterF, stubborn). Faceless by design: no mouth or face animation. |
| `MKCharData` | `Object` | Constant tables for the mascot: walkTable and standPose. |
| `MKCharPlayer` | `Object` | Procedural motion player for an MKChar: walk, point, nod, hop, cover, flinch and a gesture table (2-link IK). Driven by cues, usually emitted by MKDirector. |
| `MKLottie` | `Object` | Mini Lottie player: linear keyframes, parent chains, rounded rects, ellipses, fill and emulated stroke, opacity. No expressions, masks, images or bezier easing. |
