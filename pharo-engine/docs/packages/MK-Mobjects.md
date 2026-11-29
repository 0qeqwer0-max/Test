# MK-Mobjects

Mobject tree (MKMob), state, graphics helpers, light and particle effect objects.

| Class | Superclass | Purpose |
|---|---|---|
| `MKGfx` | `Object` | Low-level drawing helpers on the Athens/Cairo canvas: polygons, segments, discs, glows, linear gradients, colour mixing. |
| `MKLight` | `MKMob` | Light source mobject: a radial glow with optional rays. |
| `MKLightning` | `MKMob` | Lightning mobject: recursive branching bolts with flicker and flash. |
| `MKMob` | `Object` | Mobject: a drawable node holding polylines or text, with stroke, fill, width, position, scale, rotation, opacity and children. Constructors are class-side (circle:, rect:h:, text:size:, arText:size:, group: ...). Animations never change a mobject directly; they write its MKState per frame. |
| `MKParticles` | `MKMob` | Particle system mobject with presets: sparks, smoke, confetti, snow, rain, burst. Deterministic from a seed. |
| `MKRipples` | `MKMob` | Expanding ring ripples mobject. |
| `MKState` | `Object` | Per-frame animation state of a mobject (offsets, scale, rotation, opacity, draw fraction, colour mix). Reset every frame by the timeline and written by MKAnim subclasses. |
| `MKWaves` | `MKMob` | Animated water-wave band mobject. |
