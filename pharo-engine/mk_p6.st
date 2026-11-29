Object subclass: #MKMontage
    instanceVariableNames: 'tl'
    classVariableNames: ''
    package: 'MontageKit'.

(Smalltalk globals at: #MKMontage) compile: 'initialize tl := MKTimeline new' classified: 'initialization'.
(Smalltalk globals at: #MKMontage) compile: 'from: path take: s to: e tl addClip: ((MKVideoSource path: path) clipFrom: s to: e)' classified: 'building'.
(Smalltalk globals at: #MKMontage) compile: 'from: path take: s to: e fading: d tl addClip: ((MKVideoSource path: path) clipFrom: s to: e) withTransition: (MKFade duration: d)' classified: 'building'.
(Smalltalk globals at: #MKMontage) compile: 'from: path take: s to: e speed: sp volume: v tl addClip: ((((MKVideoSource path: path) clipFrom: s to: e) withSpeed: sp) withVolume: v)' classified: 'building'.
(Smalltalk globals at: #MKMontage) compile: 'caption: text from: s to: e tl addOverlay: (MKTextOverlay new text: text; start: s; end: e)' classified: 'building'.
(Smalltalk globals at: #MKMontage) compile: 'subtitles: path tl srtPath: path' classified: 'building'.
(Smalltalk globals at: #MKMontage) compile: 'renderTo: path ^ tl renderTo: path' classified: 'rendering'.
(Smalltalk globals at: #MKMontage) compile: 'duration ^ tl duration' classified: 'accessing'.
