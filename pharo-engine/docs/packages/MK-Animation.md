# MK-Animation

Animation classes (MKAnim and subclasses), keyframes, timeline and show composition.

| Class | Superclass | Purpose |
|---|---|---|
| `MKAnim` | `Object` | Abstract animation. Subclasses override apply:at: (or overlayOn:at:) to write the mobject state for alpha in 0..1; start, dur, rate, lag and intro/remove flags are common. Built with MKAnim class>>on: and played by MKTimeline. |
| `MKApplyWave` | `MKAnim` | Travelling wave displacement (Manim ApplyWave). |
| `MKBounceIn` | `MKAnim` | Letters bounce in. |
| `MKCircumscribe` | `MKAnim` | Draws a passing outline around a mobject (Manim Circumscribe). |
| `MKCreate` | `MKAnim` | Draws a mobject outline progressively (Manim Create). |
| `MKDrawBorderThenFill` | `MKAnim` | Draws the border, then fills (Manim DrawBorderThenFill). |
| `MKFadeIn` | `MKAnim` | Fades in, optionally with shift and scale (Manim FadeIn). |
| `MKFadeOut` | `MKFadeIn` | Fades out (reverse of MKFadeIn). |
| `MKFlash` | `MKAnim` | Radial flash lines (Manim Flash). |
| `MKFocusOn` | `MKAnim` | Dims the frame and shrinks a spotlight onto a point (Manim FocusOn). |
| `MKFollowPath` | `MKAnim` | Moves a mobject along a polyline or Catmull-Rom path by arc length, optionally orienting it (Manim MoveAlongPath idea). |
| `MKGrow` | `MKAnim` | Grows a mobject from a point or its centre (Manim GrowFromCenter). |
| `MKIndicate` | `MKAnim` | Pulses scale and colour to draw attention (Manim Indicate: scale 1.2, yellow). |
| `MKKeys` | `MKAnim` | Keyframe animation on one property (opacity, position, scale, camera). Keys are {time. {values}} lists; one MKKeys per mobject and property. |
| `MKPhaseFlow` | `MKAnim` | Moves points through a vector field over time (Manim PhaseFlow idea). |
| `MKRecolor` | `MKAnim` | Changes stroke or fill colour to a target. |
| `MKRotate` | `MKAnim` | Rotates a mobject by an angle. |
| `MKScaleTo` | `MKAnim` | Scales a mobject by a factor. |
| `MKShift` | `MKAnim` | Moves a mobject by or to a point. |
| `MKShow` | `Object` | Scene sequencer with built-in transitions (slide, fade, zoom, wipe, iris). |
| `MKShowPassingFlash` | `MKAnim` | A bright segment travels along the outline (Manim ShowPassingFlash). |
| `MKSpiralIn` | `MKAnim` | Pieces spiral in to place (Manim SpiralIn). |
| `MKTextLerp` | `MKAnim` | Interpolates between two strings (Motion Canvas textLerp). |
| `MKTimeline` | `Object` | Container and scheduler: add mobjects, play animations at times (play:at:, chain:at:, all:at:, sequence:gap:at:, laggedStart:lag:at:, delay:anim:at:, loop:of:at:), camera, fixed overlay layer and painting of one frame at time t. |
| `MKTrackTo` | `MKAnim` | Animates an MKTracker value between two numbers. |
| `MKTransform` | `MKAnim` | Morphs one mobject outline into another by resampling both to equal point counts (Manim Transform). |
| `MKTypewriter` | `MKAnim` | Types text with a caret. |
| `MKUncreate` | `MKCreate` | Reverse of MKCreate. |
| `MKWaveText` | `MKAnim` | Text letters ride a wave. |
| `MKWiggle` | `MKAnim` | Rotation wiggle (Manim Wiggle). |
| `MKWrite` | `MKAnim` | Writes text glyph by glyph (Manim Write). |
