# Character engine (Pharo 12 / Athens-Cairo)

Goal: pivot-at-joint vector characters driven procedurally, not by baked keyframes. No face or mouth animation, no image layers.

## Classes
- `MKLottie` (mk_lottie.cls): Lottie reader and geometry kernel (matrix multiply, rounded-rect and ellipse paths). Unchanged. `MKChar` subclasses it to reuse the kernel.
- `MKChar` (mk_char.cls): skeleton. A character is an ordered list of bones, drawn back to front. Each bone has a name, a parent name, a pivot offset in its parent, a rest rotation and a list of shapes (rounded rect or ellipse, fill, optional stroke). Shapes are offset along the limb so the pivot sits on the joint.
  - `MKChar fromLottie: path` builds a skeleton from a Lottie file (rest data only, no keyframes).
  - `MKChar robo` builds an original character by hand with the same bone names, so every clip works on both.
  - `rim: color width:` draws a light silhouette behind the whole character so dark characters read on the dark backdrop. The mascot asset is not touched.
  - `drawOn:base:pose:` takes a pose (Dictionary): `boneName` = rotation in degrees, `x:bone`/`y:bone` = pivot override, `sx:bone`/`sy:bone` = scale.
- `MKCharData` (mk_char_data.st): numbers taken from the mascot analysis: walk table (mean plus 3 harmonics per bone, phase in cycles) and the stand pose.
- `MKCharPlayer` (mk_charplayer.cls): one character on screen (screen x, ground y, scale, flip) plus a cue track. `poseAt: t` evaluates all cues and returns a pose. `drawOn:t:` draws, with an optional soft glow.

## Procedural clips
- walk: `walkFrom:to:at:speed:`. Speed ramps up 0.25s and down 0.63s (ease out). Leg phase is driven by distance walked divided by `stride`, so feet stay planted at any speed or scale. Walk weight blends stand pose to walk pose from speed. Hip bob, torso lean, head sway, arm counter-swing and shadow pulse come from the table.
- point: `pointAt:target:hold:`. Anticipation 0.2s, strike 0.3s with 7% overshoot, settle 0.3s, optional release. Forearm straightens, head and torso follow the arm amount.
- nod: `nodAt:amp:` damped sine on head, a little on torso.
- hop: `hopAt:height:` crouch, parabola with leg tuck and stretch, landing squash with a decaying spring.
- idle: breathing (torso scale, 1.2s) and blink (every 4.67s), always on.
- secondary motion: the robot antenna follows head and hip motion with a 0.08s lag.

## Cue API
- `cue:at:params:` generic. Helpers above add cues by time.
- `nodOnWords: path from: t0 to: t1 every: n amp: a` and `timeOfWord:in:after:` read "start end word" files (narration timings) so the character reacts to speech.
- Adding a clip: write `applyX:at:to:` on MKCharPlayer that edits the pose; cues are plain Dictionaries with `kind` and `t0`.

## Run the trial
`cd /downloads/pharo && ./run.sh mk_chartrial.st` (needs mascot/mascot.json, narr_words.txt and v5 data; writes out/char_trial.mp4, 14s).
