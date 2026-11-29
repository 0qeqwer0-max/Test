"Loads the pre-Tonel source files (.cls/.st chunks) into a Pharo 12 image. Used only to produce the Tonel export (scripts/export_tonel.st). Paths are relative to ROOT."
| root ev ld |
root := (OSEnvironment current at: 'MK_ROOT' ifAbsent: [ '/downloads/pharo' ]).
ev := [:n | [ Smalltalk compiler evaluate: (root, '/', n) asFileReference contents ] on: Error do: [:e | Stdio stdout nextPutAll: 'LOADERR ', n, ' ', e messageText printString; lf ] ].
ev value: 'mk_pango.st'. ev value: 'mk_native_defs.st'. ev value: 'mk_native_plus.st'. ev value: 'mk_native_ar.st'. ev value: 'mk_native_ar2.st'.
ev value: 'mk_load.st'. ev value: 'mk_fx.st'. ev value: 'mk_char_data.st'.
ld := Smalltalk globals at: #MKLoad.
#('mk_script' 'mk_lottie' 'mk_char' 'mk_charplayer' 'mk_charplayer_x' 'mk_gestures' 'mk_people' 'mk_people2' 'mk_props' 'mk_easing' 'mk_props2' 'mk_props3' 'mk_props4' 'mk_director') do: [:n | ld value: root, '/', n, '.cls' ].
#('mk_tk_rate' 'mk_tk_mob' 'mk_tk_lib' 'mk_tk_anim' 'mk_tk_timeline' 'mk_tk_ext' 'mk_tk_r3' 'mk_tk_r4' 'mk_tk_r5' 'mk_tk_r6' 'mk_tk_r7' 'mk_tk_r8' 'mk_tk_r9' 'mk_tk_r10' 'mk_tk_r11' 'mk_tk_r12' 'mk_tk_r14' 'mk_tk_r13' 'mk_tk_r15') do: [:n | ld value: root, '/mkt/', n, '.cls' ].
#('mk_av.st' 'mk_enc.st' 'mk_dec.st' 'mk_mux.st' 'mk_qa.st' 'mk_render.st' 'mk_silence_defs.st' 'mk_tts_defs.st' 'mk_am.st') do: [:n | ev value: n ].
