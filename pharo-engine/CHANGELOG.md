# Changelog (since v14)

## Environment
- Runs on Pharo 12 (64-bit, build 1599). Pharo 14 ("stable" at get.pharo.org) fails: `subclass:instanceVariableNames:classVariableNames:package:` was removed. On Pharo 12 it only prints deprecation notices.
- Get it: `curl -sSL https://get.pharo.org/64/120+vm | bash` inside the project folder (the sources assume the folder is /downloads/pharo).
- `run.sh FILE.st` launches headless with `FONTCONFIG_FILE=/etc/fonts/fonts.conf` and `LD_PRELOAD` of libfreetype, libharfbuzz, libfontconfig, libcairo from /lib/x86_64-linux-gnu. Without the preload Pango finds no fonts and Arabic renders as boxes. Needs Noto Kufi Arabic and Source Sans Pro installed, plus ffmpeg.
- Scripts must end with `Smalltalk snapshot: false andQuit: true.` or the headless run does not exit.
- `PNGReadWriter putForm:` fails on Athens surface forms. Dump raw BGRA (`LibC memCopy: surface getDataPtr to: ba size:`) and let ffmpeg convert.

## Added
- `mk_fx.st` (MKFx): per-scene fade in/out (0.45s) and Ken Burns (zoom 1.0 to 1.06 with a small per-scene drift via pathTransform).
- `mk_job.st` + `render_all.sh`: chunked, resumable render. One scene per job (`job.txt`: `idx t0 t1 out [fx|nofx] [mascot]`), output out/sNN.mp4, then `ffmpeg -f concat -c copy`. Full v5 (324.5s, 20fps, 1080p) renders in about 6 minutes.
- `mk_lottie.cls` (MKLottie): mini Lottie player. Reads a Lottie JSON with STONJSON, linear keyframes, parent chains, split-dimension position, scale and rotation, rounded rects and ellipses with fill and emulated stroke, layer opacity. No expressions, masks, images or bezier easing (the mascot file has none). Loaded with the MKLoad format.
- `backups/`: earlier versions of mk_job and mk_lottie.

## Not recovered
- v15 to v22 features (MKBeats keyword poses, the original mote drift and wrapped-title fix) were lost with the old workspace. The v14 backdrop motes still exist. Wrapped titles already wrap by Pango width.

## Not included
- Videos, VM/image, audio, and mascot/mascot.json (third-party asset from the hyperframes repo: registry/blocks/lottie-character-walk/assets/mascot.json; fetch it yourself and check its license).

## Mascot trial (scene 1)
- `mk_job.st` option `mascot` draws the Lottie character on a light card (bottom left, clipped to the card, scale 0.5) because the character is a dark navy silhouette and vanishes on the dark backdrop. The character itself is unmodified.

## Character engine v1
- New: `MKChar`, `MKCharPlayer`, `MKCharData`, original `MKChar robo`, rim outline and glow for dark characters, procedural walk/point/nod/hop/idle/blink, cue API with word-timing cues. See DESIGN_CHARACTER_ENGINE.md.
- `mk_chartrial.st` renders a 14s trial (mascot plus robot). The trial reads narr_words.txt (narration word timings, not included in the repo).
