# MK-Native

FFI bindings to Cairo, Pango and the Av native library. Needs system libraries.

| Class | Superclass | Purpose |
|---|---|---|
| `MKAvFormatLib` | `FFILibrary` | FFI binding to libavformat. |
| `MKAvLib` | `FFILibrary` | FFI binding to libmkav (project C library for encode, mux, decode, rms). |
| `MKAvUtilLib` | `FFILibrary` | FFI binding to libavutil. |
| `MKCairoLib` | `FFILibrary` | FFI binding to libcairo. |
| `MKPango` | `Object` | Pango text rendering to a Form (used for Arabic and monospace text). |
| `MKPangoCairoLib` | `FFILibrary` | FFI binding to libpangocairo. |
| `MKPangoLib` | `FFILibrary` | FFI binding to libpango. |
