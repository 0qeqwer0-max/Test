# MK-Render

Render pipeline: canvas, scene, render tool, encoder, mux and QA probes.

| Class | Superclass | Purpose |
|---|---|---|
| `MKEdge` | `Object` | Counts bright edge pixels in a frame buffer (margin and step settings) to detect content touching the frame edge. |
| `MKEncoder` | `Object` | H.264 encoder through libmkav. |
| `MKMux` | `Object` | Muxes video and audio through libmkav. |
| `MKNCanvas` | `Object` | Native canvas wrapper over Athens/Cairo: surface, shapes, text, rounded rectangles, Arabic glyph forms, progress bars. |
| `MKNRenderTool` | `Object` | Renders scenes (or a toolkit timeline) to H.264 through an ffmpeg pipe, applying MKPostFx when installed. |
| `MKNScene` | `Object` | A scene = seconds plus a paint block, used by the native renderer. |
| `MKProbe` | `Object` | Reads container metadata with libavformat. |
| `MKQA` | `Object` | Checks a rendered video against its build specs (parseSpecs, parseScenes, sceneCount, specColorCount, nearPx:, between:). |
| `MKRender` | `Object` | Render driver for a scenes file plus audio to an output file (instance variables scenesFile, audio, out, video, log). |
| `MKSilence` | `Object` | Reads the RMS of an audio file in 10 ms hops through libmkav so silences can be found. |
