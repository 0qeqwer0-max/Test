"The same three narrated scenes as examples/narrated.st, written with the MKNarratedVideo DSL. Word timings come from examples/fixtures/words.txt (fixture, no audio).
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/narrated_dsl.st"
[ | repo video out |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
video := MKNarratedVideo new.
video
	title: 'العلم نور' sub: 'كل إنسان يبحث عن الحقيقة' says: 'العلم نور والجهل ظلام وكل إنسان يبحث عن الحقيقة';
	list: 'ثلاث خطوات' items: #('نقرأ' 'نفهم' 'نطبق') says: 'هناك ثلاث خطوات واضحة نقرأ ثم نفهم ثم نطبق';
	quote: 'من جد وجد' source: 'حكمة عربية' says: 'قال الحكيم من جد وجد ومن زرع حصد';
	wordTimings: repo, '/examples/fixtures/words.txt';
	total: 12.0.
out := repo, '/out/narrated_dsl.mp4'.
video renderTo: out fps: 10.
Stdio stdout nextPutAll: 'DONE ', out, ' scenes ', video sceneCount printString; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
