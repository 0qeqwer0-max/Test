# Generates scripts/metadata.st (class -> package, comment) used by export_tonel.st.
P='MK-'
pk={}
def put(pkg,names):
    for n in names.split(): pk[n]=pkg
put('MK-Core','MKRate MKEasing MKEase MKPathUtil MKStagger MKPace MKTracker')
put('MK-Mobjects','MKMob MKState MKGfx MKLight MKLightning MKRipples MKWaves MKParticles')
put('MK-Animation','MKAnim MKCreate MKUncreate MKDrawBorderThenFill MKWrite MKFadeIn MKFadeOut MKGrow MKSpiralIn MKShift MKRotate MKScaleTo MKRecolor MKTransform MKIndicate MKWiggle MKApplyWave MKShowPassingFlash MKCircumscribe MKFlash MKFocusOn MKKeys MKTrackTo MKCameraMove MKFollowPath MKPhaseFlow MKTypewriter MKBounceIn MKWaveText MKTextLerp MKTimeline MKShow')
put('MK-Filters','MKPostFx MKFx')
put('MK-Toolkit-Base','MKToolkit')
put('MK-Toolkit-Code','MKCodeTour')
put('MK-Tech','MKDevVisuals MKDiagrams MKCharts')
put('MK-Toolkit-Widgets','MKWidgets MKTransitions MKMathVisuals MKSheets')
put('MK-Characters','MKChar MKCharPlayer MKCharData MKLottie')
put('MK-Props','MKProp MKFireProp MKParadiseProp MKScaleProp MKQuestProp MKBeamProp MKGlowProp MKBookProp MKWallProp MKCheckProp MKQRiseProp MKSmokeProp MKRippleProp MKBoltProp MKFire2Prop MKSmoke2Prop MKRaysProp MKBurstProp MKBolt2Prop')
put('MK-Director','MKDirector')
put('MK-Script','MKScript MKBuilder MKText MKWords MKAlign MKBackdrop MKScene MKTitleScene MKQuoteScene MKClaimScene MKListScene MKAM')
put('MK-Render','MKNCanvas MKNScene MKNRenderTool MKRender MKEncoder MKMux MKQA MKEdge MKSilence MKProbe')
put('MK-Native','MKCairoLib MKPangoLib MKPangoCairoLib MKPango MKAvLib MKAvFormatLib MKAvUtilLib')
put('MK-Audio','MKSilenceTrimmer MKEdgeTTS')
cm={
'MKRate':'Rate functions (Manim set, CSS, spring and ease families). Class side only: each selector maps progress 0..1 to eased progress. Use MKRate named: #smooth: value: 0.3 to look one up by name.',
'MKEasing':'Easing functions ported from Motion Canvas timing functions (easings.net). Used by props. Overlaps MKRate; see ARCHITECTURE.md known duplication.',
'MKEase':'Small easing helper set used by the native canvas layer (clamp01:, inOut:, spring:, bounce:). Overlaps MKRate; see ARCHITECTURE.md known duplication.',
'MKPathUtil':'Polyline sampling and arc-length helpers used by MKFollowPath and text-along-path.',
'MKStagger':'Computes per-item start delays (1D and grid) in the style of GSAP stagger from/amount/ease. No GSAP code was used.',
'MKPace':'Narration and typing pace helpers: seconds needed for N words at a given wpm, or N characters at a given cps.',
'MKTracker':'A mutable number that animations (MKTrackTo) drive and updaters read; the Manim ValueTracker idea.',
'MKMob':'Mobject: a drawable node holding polylines or text, with stroke, fill, width, position, scale, rotation, opacity and children. Constructors are class-side (circle:, rect:h:, text:size:, arText:size:, group: ...). Animations never change a mobject directly; they write its MKState per frame.',
'MKState':'Per-frame animation state of a mobject (offsets, scale, rotation, opacity, draw fraction, colour mix). Reset every frame by the timeline and written by MKAnim subclasses.',
'MKGfx':'Low-level drawing helpers on the Athens/Cairo canvas: polygons, segments, discs, glows, linear gradients, colour mixing.',
'MKLight':'Light source mobject: a radial glow with optional rays.',
'MKLightning':'Lightning mobject: recursive branching bolts with flicker and flash.',
'MKRipples':'Expanding ring ripples mobject.',
'MKWaves':'Animated water-wave band mobject.',
'MKParticles':'Particle system mobject with presets: sparks, smoke, confetti, snow, rain, burst. Deterministic from a seed.',
'MKAnim':'Abstract animation. Subclasses override apply:at: (or overlayOn:at:) to write the mobject state for alpha in 0..1; start, dur, rate, lag and intro/remove flags are common. Built with MKAnim class>>on: and played by MKTimeline.',
'MKCreate':'Draws a mobject outline progressively (Manim Create).','MKUncreate':'Reverse of MKCreate.',
'MKDrawBorderThenFill':'Draws the border, then fills (Manim DrawBorderThenFill).','MKWrite':'Writes text glyph by glyph (Manim Write).',
'MKFadeIn':'Fades in, optionally with shift and scale (Manim FadeIn).','MKFadeOut':'Fades out (reverse of MKFadeIn).',
'MKGrow':'Grows a mobject from a point or its centre (Manim GrowFromCenter).','MKSpiralIn':'Pieces spiral in to place (Manim SpiralIn).',
'MKShift':'Moves a mobject by or to a point.','MKRotate':'Rotates a mobject by an angle.','MKScaleTo':'Scales a mobject by a factor.','MKRecolor':'Changes stroke or fill colour to a target.',
'MKTransform':'Morphs one mobject outline into another by resampling both to equal point counts (Manim Transform).',
'MKIndicate':'Pulses scale and colour to draw attention (Manim Indicate: scale 1.2, yellow).','MKWiggle':'Rotation wiggle (Manim Wiggle).','MKApplyWave':'Travelling wave displacement (Manim ApplyWave).',
'MKShowPassingFlash':'A bright segment travels along the outline (Manim ShowPassingFlash).','MKCircumscribe':'Draws a passing outline around a mobject (Manim Circumscribe).','MKFlash':'Radial flash lines (Manim Flash).','MKFocusOn':'Dims the frame and shrinks a spotlight onto a point (Manim FocusOn).',
'MKKeys':'Keyframe animation on one property (opacity, x, y, scale ...). Keys are {time. {values}} lists; one MKKeys per mobject and property.',
'MKTrackTo':'Animates an MKTracker value between two numbers.','MKCameraMove':'Placeholder MKAnim subclass with no behaviour (camera moves go through MKTimeline>>camera). Candidate for removal.',
'MKFollowPath':'Moves a mobject along a polyline or Catmull-Rom path by arc length, optionally orienting it (Manim MoveAlongPath idea).','MKPhaseFlow':'Moves points through a vector field over time (Manim PhaseFlow idea).',
'MKTypewriter':'Types text with a caret.','MKBounceIn':'Letters bounce in.','MKWaveText':'Text letters ride a wave.','MKTextLerp':'Interpolates between two strings (Motion Canvas textLerp).',
'MKTimeline':'Container and scheduler: add mobjects, play animations at times (play:at:, chain:at:, all:at:, sequence:gap:at:, laggedStart:lag:at:, delay:anim:at:, loop:of:at:), camera, fixed overlay layer and painting of one frame at time t.',
'MKShow':'Scene sequencer with built-in transitions (slide, fade, zoom, wipe, iris).',
'MKPostFx':'Whole-frame filters applied by the renderer: blur, bloom, colour grade and vignette, each optionally masked to a rectangle.',
'MKFx':'Per-scene fade in/out and Ken Burns drift for the narrated-video pipeline.',
'MKToolkit':'Abstract base for the class-side technical-visual toolkits. Holds the shared helpers: fade:tl:from:to: (opacity ramps), show:tl:from:to: (hard-cut visibility), label:size:color:at: (centred by real glyph ink, Arabic detected), mono:size:color:at:, box:h:at:stroke:fill:. Subclasses group tools by theme.',
'MKCodeTour':'Code explanation builder: types code at a pace, dims other lines, adds selections, token marks, callouts, value badges, squiggles, output panels, tabs and scrolling views on a timeline.',
'MKDevVisuals':'Developer visuals: terminal, file tree, call stack, array cells, pointers, linked lists, sequence diagram v1, git graph, diff view, sorting bars, tidy tree layout. Layout of the tree follows Manim graph.py.',
'MKDiagrams':'Diagrams: dagre-style flowchart, state-machine walk, table viewer, layers, timeline, sequence diagram v2 and auto git graph, rounded shapes, paths, chips.',
'MKCharts':'Charts and graphs: nice ticks (d3 style), axes, function plot, brace, number badge, underline, bar chart, bullets, force layout and network.',
'MKWidgets':'UI-style widgets: grid and flex positions, cards, counters, progress bars, donut charts and line trackers.',
'MKTransitions':'Scene transitions and title elements: wipe, iris, push slide (moves both scenes), cross fade, scene stitcher with Remotion-style overlap timing, title card, lower third, token fly.',
'MKMathVisuals':'Maths visuals: equations with fractions and superscripts, matrices, matrix times vector, probability tree, algebra solving chain, number line, intervals, Venn diagrams.',
'MKSheets':'Spreadsheet visual: grid with headers, cell values, formula bar and range boxes.',
'MKChar':'Character skeleton: bones with parents, shapes (rounded rects, ellipses), rim outline and glow. Built from Lottie data or procedurally (robo, narrator, skeptic, narratorF, doubterF, stubborn). Faceless by design: no mouth or face animation.',
'MKCharPlayer':'Procedural motion player for an MKChar: walk, point, nod, hop, cover, flinch and a gesture table (2-link IK). Driven by cues, usually emitted by MKDirector.',
'MKCharData':'Constant tables for the mascot: walkTable and standPose.',
'MKLottie':'Mini Lottie player: linear keyframes, parent chains, rounded rects, ellipses, fill and emulated stroke, opacity. No expressions, masks, images or bezier easing.',
'MKProp':'Abstract staged prop: a procedural drawing with an envelope in time (fade and pop-in). Subclasses override paint:a:pop: or drawOn:. Created with MKProp class>>kind:at:scale:from:to:.',
'MKDirector':'Scene abstraction layer: reads narration word timings and a brief, applies keyword and phrase rules and emits intents (point, nod, hop, props, gestures) to characters. Does not compute motion.',
'MKScript':'Parses the script text into scenes.','MKBuilder':'Builds MKScene objects from script text and word timings.',
'MKText':'Text clean-up and normalisation helpers for narration alignment.','MKWords':'Narration word list with start times (from whisper output).','MKAlign':'Aligns script words to recognised words and spreads times over scenes.',
'MKBackdrop':'Paints the background and the caption pill for narrated scenes.','MKScene':'Abstract narrated scene. Subclasses paint their body in paintBody:nc:t:.',
'MKTitleScene':'Narrated title scene.','MKQuoteScene':'Narrated quote scene.','MKClaimScene':'Narrated claim scene.','MKListScene':'Narrated list scene.',
'MKAM':'Scene collection for an Arabic video: registers text specs, addScene:draw:, title:sub:secs:, theme colours.',
'MKNCanvas':'Native canvas wrapper over Athens/Cairo: surface, shapes, text, rounded rectangles, Arabic glyph forms, progress bars.','MKNScene':'A scene = seconds plus a paint block, used by the native renderer.',
'MKNRenderTool':'Renders scenes (or a toolkit timeline) to H.264 through an ffmpeg pipe, applying MKPostFx when installed.',
'MKRender':'Render driver for a scenes file plus audio to an output file (instance variables scenesFile, audio, out, video, log).','MKEncoder':'H.264 encoder through libmkav.','MKMux':'Muxes video and audio through libmkav.',
'MKQA':'Checks a rendered video against its build specs (parseSpecs, parseScenes, sceneCount, specColorCount, nearPx:, between:).','MKEdge':'Counts bright edge pixels in a frame buffer (margin and step settings) to detect content touching the frame edge.','MKSilence':'Reads the RMS of an audio file in 10 ms hops through libmkav so silences can be found.','MKProbe':'Reads container metadata with libavformat.',
'MKCairoLib':'FFI binding to libcairo.','MKPangoLib':'FFI binding to libpango.','MKPangoCairoLib':'FFI binding to libpangocairo.','MKPango':'Pango text rendering to a Form (used for Arabic and monospace text).',
'MKAvLib':'FFI binding to libmkav (project C library for encode, mux, decode, rms).','MKAvFormatLib':'FFI binding to libavformat.','MKAvUtilLib':'FFI binding to libavutil.',
'MKSilenceTrimmer':'Trims silence from a WAV file. Not re-verified in the refactor.','MKEdgeTTS':'Wrapper around the edge-tts command-line voice. Not re-verified in the refactor.',
}
fire={'MKFireProp':'Fire prop with flame tongues, flicker and embers.','MKParadiseProp':'Paradise prop: rays, swaying trees, river, sparkles.','MKScaleProp':'Scales (balance) prop with a damped beam swing.','MKQuestProp':'Question marks popping up in a staggered chain.','MKBeamProp':'Light beam from above.','MKGlowProp':'Heart glow prop.','MKBookProp':'Book descending with a bounce (revelation).','MKWallProp':'Brick wall prop (stubbornness), bricks bounce in.','MKCheckProp':'Bubble with a false check mark.','MKQRiseProp':'Question marks rising from a head.','MKSmokeProp':'Smoke puffs prop (v3).','MKRippleProp':'Phase-shifted ring ripples.','MKBoltProp':'Lightning bolt flash prop (v3).','MKFire2Prop':'Fire v2 with heat ramp and embers.','MKSmoke2Prop':'Smoke v2.','MKRaysProp':'God rays with flash ring.','MKBurstProp':'Burst of particles.','MKBolt2Prop':'Branching bolt v2 with screen flash.'}
cm.update(fire)
import sys
missing=[n for n in pk if n not in cm]
print('missing comments',missing,file=sys.stderr)
def q(s): return "'"+s.replace("'","''")+"'"
out=['"Generated by scripts/gen_metadata.py. Class -> package and comment."','Smalltalk globals at: #MKMeta put: (Dictionary new).']
for n,p in pk.items():
    out.append('(Smalltalk globals at: #MKMeta) at: #%s put: { %s. %s }.'%(n,q(p),q(cm.get(n,''))))
open('scripts/metadata.st','w').write('\n'.join(out)+'\n')
print(len(pk),'classes mapped')
