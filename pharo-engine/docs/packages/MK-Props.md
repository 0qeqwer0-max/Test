# MK-Props

Prop classes for scenes (MKProp subclasses).

| Class | Superclass | Purpose |
|---|---|---|
| `MKBeamProp` | `MKProp` | Light beam from above. |
| `MKBolt2Prop` | `MKProp` | Branching bolt v2 with screen flash. |
| `MKBoltProp` | `MKProp` | Lightning bolt flash prop (v3). |
| `MKBookProp` | `MKProp` | Book descending with a bounce (revelation). |
| `MKBurstProp` | `MKProp` | Burst of particles. |
| `MKCheckProp` | `MKProp` | Bubble with a false check mark. |
| `MKFire2Prop` | `MKFireProp` | Fire v2 with heat ramp and embers. |
| `MKFireProp` | `MKProp` | Fire prop with flame tongues, flicker and embers. |
| `MKGlowProp` | `MKProp` | Heart glow prop. |
| `MKParadiseProp` | `MKProp` | Paradise prop: rays, swaying trees, river, sparkles. |
| `MKProp` | `Object` | Abstract staged prop: a procedural drawing with an envelope in time (fade and pop-in). Subclasses override paint:a:pop: or drawOn:. Created with MKProp class>>kind:at:scale:from:to:. |
| `MKQRiseProp` | `MKProp` | Question marks rising from a head. |
| `MKQuestProp` | `MKProp` | Question marks popping up in a staggered chain. |
| `MKRaysProp` | `MKProp` | God rays with flash ring. |
| `MKRippleProp` | `MKProp` | Phase-shifted ring ripples. |
| `MKScaleProp` | `MKProp` | Scales (balance) prop with a damped beam swing. |
| `MKSmoke2Prop` | `MKProp` | Smoke v2. |
| `MKSmokeProp` | `MKProp` | Smoke puffs prop (v3). |
| `MKWallProp` | `MKProp` | Brick wall prop (stubbornness), bricks bounce in. |
