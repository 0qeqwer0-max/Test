"Explain the real errors in a T-SQL script (checked on SQL Server 2019, see examples/tsql/verification_log.txt) with the general MK toolkit only: title, code tour (MKCodeTour) with squiggles, value badge and error-message panel, relation diagrams (flow), before/after code diffs, a terminal with excerpts of the real SQL Server log, a summary table, a tour of the corrected code. No narration audio. Arabic on-screen text and captions.
Input: examples/tsql/original.sql (the pasted script) and examples/tsql/corrected.sql. Output: out/tsql_review.mp4 (1920x1080, 20 fps).
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/tsql_review.st"
[ | repo M col tl scenes ar lt lines S ln rng tour end CT D secs titleOn diffScene readLines |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
M := Smalltalk globals at: #MKMob. CT := Smalltalk globals at: #MKCodeTour. D := Smalltalk globals at: #MKDiagrams.
col := Dictionary new.
col at: #gold put: (Color r: 0.95 g: 0.78 b: 0.3); at: #green put: (Color r: 0.3 g: 0.8 b: 0.5); at: #red put: (Color r: 1.0 g: 0.38 b: 0.35); at: #grey put: (Color r: 0.6 g: 0.65 b: 0.75).
scenes := OrderedCollection new.
ar := [:s :sz :p :c | | m | m := M arText: s size: sz. m at: p. m stroke: c. m ].
lt := [:s :sz :p :c | | m | m := M text: s size: sz. m at: p x @ (p y + (sz * 1.15)). m stroke: c. m ].
readLines := [:name | ((repo, '/examples/tsql/', name) asFileReference contents lines) asArray ].
lines := readLines value: 'original.sql'.
ln := [:coll :s | coll findFirst: [:l | l includesSubstring: s ] ].
rng := [:coll :name | | a b | a := ln value: coll value: 'create table ', name. b := (a to: coll size) detect: [:i | (coll at: i) beginsWith: ');' ]. (a to: b) asArray ].
titleOn := [:head :c | tl add: (ar value: head value: 60 value: 960@90 value: c) ].
diffScene := [:head :note :old :new | | blk |
	tl := MKTimeline new. titleOn value: head value: (col at: #gold).
	blk := M codeBlock: old size: 36. blk at: 260@330. tl add: blk.
	tl codeDiffTokens: blk to: new size: 36 at: 2.0 dur: 2.0.
	tl add: (ar value: note value: 40 value: 960@900 value: (col at: #grey)).
	scenes add: (tl sceneSeconds: 9) ].

"Scene 1: title"
tl := MKTimeline new.
tl add: (ar value: 'أخطاء كود T-SQL' value: 110 value: 960@430 value: (col at: #gold)).
tl add: (ar value: 'أخطاء حقيقية في قاعدة بيانات tatabase، جُرّبت على SQL Server 2019' value: 52 value: 960@600 value: Color white).
scenes add: (tl sceneSeconds: 4).

"Scene 1b: batching, CREATE DATABASE and USE in one batch"
S := (lines copyFrom: 1 to: (ln value: lines value: 'create table students') - 2) asArray.
tl := MKTimeline new.
tour := CT on: tl lines: S size: 36 at: 300@330.
end := tour typeAt: 0.5 cps: 60.
tour cursorTo: end + 0.4.
tour step: { #lines -> #(1 3). #say -> 'create database و use في دفعة واحدة: الخادم لا يجد القاعدة بعد'. #hold -> 5 } asDictionary.
tour panel: { 'FAIL ERROR 911: Database ''tatabase'' does not exist'. 'nothing in the file runs, the database is not created'. 'run on SQL Server 2019 (15.0.4385.2)' } from: tour cursorValue - 3 gap: 0.8.
tour step: { #say -> 'الحل: كلمة GO بعد create database لتفصل الدفعتين'. #hold -> 5 } asDictionary.
secs := tour finish.
scenes add: (tl sceneSeconds: secs + 1).

"Scene 2: error 1, the relation between instructors and department is reversed"
S := (lines copyFrom: (ln value: lines value: 'create table instructors') to: (ln value: lines value: 'create table course') - 2) asArray.
tl := MKTimeline new.
tour := CT on: tl lines: S size: 30 at: 160@200.
tour yOffset: 6.
end := tour typeAt: 0.5 cps: 80.
tour cursorTo: end + 0.4.
tour step: { #lines -> (rng value: S value: 'instructors'). #say -> 'جدول المدرسين لا يحتوي على أي إشارة إلى القسم'. #hold -> 4 } asDictionary.
tour squiggle: (ln value: S value: 'instructor_id int foreign') token: 'references instructors' from: tour cursorValue + 0.3 to: tour cursorValue + 6 message: 'الاتجاه معكوس'.
tour step: { #lines -> (rng value: S value: 'department'). #say -> 'بل القسم هو الذي يشير إلى المدرس، فكل قسم له مدرس واحد فقط'. #marks -> { { (ln value: S value: 'instructor_id int foreign'). 'references instructors' } }. #note -> 'department يشير إلى instructors'. #hold -> 5.5 } asDictionary.
tour step: { #say -> 'لا يظهر خطأ عند الإنشاء، لكن النتائج على SQL Server حقيقية'. #hold -> 4 } asDictionary.
tour panel: { 'FAIL ERROR 2627: duplicate key (10), second instructor in dept 10'. 'FAIL ERROR 547: department inserted before its instructor'. 'both seen on SQL Server 2019' } from: tour cursorValue - 3 gap: 0.8.
tour step: { #say -> 'الصحيح: المدرس ينتمي إلى قسم، فيحمل instructors عمود dep_id'. #hold -> 5 } asDictionary.
secs := tour finish.
scenes add: (tl sceneSeconds: secs + 1).

"Scene 3: the same relation as diagrams"
tl := MKTimeline new.
titleOn value: 'اتجاه المفتاح الأجنبي' value: (col at: #gold).
tl add: (ar value: 'قبل (خطأ)' value: 48 value: 520@220 value: (col at: #red)).
tl add: (ar value: 'بعد (صحيح)' value: 48 value: 1400@220 value: (col at: #green)).
D flow: tl nodes: { {'d'. 'department'. #box}. {'i'. 'instructors'. #box} } edges: { {'d'. 'i'. 'instructor_id'} } at: 520@330 size: 36 start: 0.6 gap: 0.8.
D flow: tl nodes: { {'d'. 'department'. #box}. {'i'. 'instructors'. #box} } edges: { {'i'. 'd'. 'dep_id'} } at: 1400@330 size: 36 start: 2.4 gap: 0.8.
tl add: (ar value: 'السهم يخرج من الجدول الذي يحمل المفتاح الأجنبي' value: 40 value: 960@900 value: (col at: #grey)).
scenes add: (tl sceneSeconds: 7).

"Scene 4: error 2, spelling of instructors in the insert (as in the notes; the pasted script is spelled correctly)"
diffScene value: 'الخطأ الإملائي في INSERT' value: 'كما في ملاحظاتك: الكتابة instractors. النص الذي أرسلته مكتوب صحيحا ولا يحتوي هذا الخطأ' value: { 'INSERT INTO instractors'. '(instructor_id, first_name, last_name)'. 'VALUES (101, ''Alan'', ''Turing'')' } value: { 'INSERT INTO instructors'. '(instructor_id, first_name, last_name)'. 'VALUES (101, ''Alan'', ''Turing'')' }.

"Scene 5: error 3, result_id must be a column with a reference to result"
diffScene value: 'عمود result_id في enrollment' value: 'يجب أن يكون عمودا له مفتاح أجنبي (reference) إلى جدول result' value: { 'create table enrollment('. 'c_id int foreign key references course(c_id),'. 'student_id int foreign key references students(student_id),'. 'primary key (c_id, student_id)'. ');' } value: { 'create table enrollment('. 'c_id int foreign key references course(c_id),'. 'student_id int foreign key references students(student_id),'. 'result_id int foreign key references result(result_id),'. 'primary key (c_id, student_id)'. ');' }.

"Scene 5b: what SQL Server reports for result_id (real)"
S := (lines copyFrom: (ln value: lines value: '-- 6. Insert Enrollments') to: lines size) asArray.
tl := MKTimeline new.
tour := CT on: tl lines: S size: 28 at: 160@170.
tour yOffset: 6. tour view: 9.
end := tour typeAt: 0.5 cps: 120.
tour cursorTo: end + 0.4.
tour squiggle: 2 token: 'result_id' from: tour cursorValue + 0.3 to: tour cursorValue + 6 message: 'Invalid column name'.
tour step: { #lines -> #(1 2). #say -> 'الإدخال يذكر result_id وهو غير موجود في الجدول'. #hold -> 5.5 } asDictionary.
tour squiggle: (ln value: S value: 'JOIN result') token: 'e.result_id' from: tour cursorValue + 0.3 to: tour cursorValue + 6 message: 'نفس الخطأ'.
tour step: { #lines -> ((ln value: S value: 'SELECT') to: S size). #say -> 'والاستعلام الأخير يفشل بنفس الرسالة'. #hold -> 5 } asDictionary.
tour panel: { 'FAIL ERROR 207: Invalid column name ''result_id'' (INSERT)'. 'FAIL ERROR 207: Invalid column name ''result_id'' (SELECT)'. 'run on SQL Server 2019' } from: tour cursorValue - 3 gap: 0.8.
tour step: { #say -> 'الرسالتان حقيقيتان من SQL Server 2019'. #hold -> 4 } asDictionary.
secs := tour finish.
scenes add: (tl sceneSeconds: secs + 1).

"Scene 6: error 4, the most important: In Progress has 11 characters, grad is nvarchar(10)"
S := (lines copyFrom: (ln value: lines value: 'create table result') to: (ln value: lines value: '-- 6. Insert Enrollments') - 2) asArray.
tl := MKTimeline new.
tour := CT on: tl lines: S size: 30 at: 160@200.
tour yOffset: 6. tour view: 11.
end := tour typeAt: 0.5 cps: 80.
tour cursorTo: end + 0.4.
tour step: { #lines -> (rng value: S value: 'result'). #say -> 'العمود grad من نوع nvarchar(10): الحد الأقصى 10 أحرف'. #marks -> { { (ln value: S value: 'grad nvarchar'). 'nvarchar(10)' } }. #note -> 'max 10'. #hold -> 4.5 } asDictionary.
tour squiggle: (ln value: S value: 'In Progress') token: 'In Progress' from: tour cursorValue + 0.3 to: tour cursorValue + 6.5 message: 'أكثر من 10 أحرف'.
tour step: { #lines -> { ln value: S value: 'In Progress' }. #say -> 'لكن القيمة In Progress طولها 11 حرفا، فيفشل الإدخال'. #values -> { { (ln value: S value: 'In Progress'). [ 'LEN = ', 'In Progress' size printString ] } }. #note -> '11 > 10'. #hold -> 6 } asDictionary.
tour panel: { 'FAIL ERROR 2628: String or binary data would be truncated'. 'table result, column grad. Truncated value: ''In Progres'''. 'statement fails as a whole, 0 rows stored. SQL Server 2019' } from: tour cursorValue - 3 gap: 0.8.
tour step: { #say -> 'الخطأ الحقيقي 2628 (ورقمه 8152 عند مستوى توافق 140)، والإدخال يفشل كاملا'. #hold -> 4.5 } asDictionary.
secs := tour finish.
scenes add: (tl sceneSeconds: secs + 1).

"Scene 7: the fix for grad"
diffScene value: 'إصلاح طول grad' value: 'نكبّر العمود إلى nvarchar(20). ومع ANSI_WARNINGS OFF يُخزَّن النص مقطوعا بصمت' value: { 'create table result('. 'result_id int primary key,'. 'grad nvarchar(10)'. ');' } value: { 'create table result('. 'result_id int primary key,'. 'grad nvarchar(20)'. ');' }.

"Scene 8: checks with the real output (length comparison and a SQLite run, not SQL Server)"
tl := MKTimeline new.
titleOn value: 'مقتطف من سجل التشغيل على SQL Server 2019' value: (col at: #gold).
(MKTerminalVisual on: tl)
	lines: (readLines value: 'check_output.txt');
	position: 100 @ 220; fontSize: 30; start: 0.6; typingSpeed: 40; lineGap: 0.4;
	build.
tl add: (ar value: 'المصدر: examples/tsql/verification_log.txt' value: 38 value: 960@900 value: (col at: #grey)).
scenes add: (tl sceneSeconds: 14).

"Scene 8b: what the original leaves behind (two batches, real counts)"
tl := MKTimeline new.
titleOn value: 'ما يتركه الكود الأصلي في القاعدة' value: (col at: #gold).
D table: tl rows: { #('table' 'rows'). #('students' 5). #('instructors' 4). #('department' 3). #('course' 4). #('result' 0). #('enrollment' 0) } at: 560@260 colW: 400 size: 36 start: 0.5 gap: 0.4 highlight: { {5. 2}. {6. 2} }.
tl add: (ar value: 'خطأ واحد لا يوقف الدفعة، فتبقى بقية الجمل تعمل بدون تراجع' value: 40 value: 960@940 value: (col at: #grey)).
scenes add: (tl sceneSeconds: 8).

"Scene 9: summary table"
tl := MKTimeline new.
titleOn value: 'ملخص الأخطاء' value: (col at: #gold).
D table: tl rows: { #('#' 'finding' 'SQL Server' 'fix'). #(1 'USE after CREATE' 'error 911' 'GO between'). #(2 'FK direction' 'no error' 'dep_id in table'). #(3 'instractors typo' 'notes only' 'spell it right'). #(4 'result_id column' 'error 207' 'add + reference'). #(5 'In Progress (11)' 'error 2628' 'nvarchar(20)'). #(6 'comma in CREATE' 'accepted' 'optional') } at: 100@270 colW: 440 size: 34 start: 0.5 gap: 0.5 highlight: { {5. 1}. {5. 3} }.
scenes add: (tl sceneSeconds: 9).

"Scene 10: the corrected code"
S := (readLines value: 'corrected.sql').
S := (S copyFrom: (ln value: S value: 'create table department') to: (ln value: S value: '-- 6. Insert Enrollments') - 2) asArray.
tl := MKTimeline new.
tour := CT on: tl lines: S size: 28 at: 160@170.
tour yOffset: 6. tour view: 12.
end := tour typeAt: 0.5 cps: 100.
tour cursorTo: end + 0.4.
tour step: { #lines -> (rng value: S value: 'department'). #say -> 'department يُنشأ أولا وليس فيه مفتاح أجنبي'. #hold -> 3.5 } asDictionary.
tour step: { #lines -> (rng value: S value: 'instructors'). #say -> 'instructors يحمل dep_id الذي يشير إلى department'. #marks -> { { (ln value: S value: 'dep_id int foreign'). 'references department' } }. #hold -> 4.5 } asDictionary.
tour step: { #lines -> (rng value: S value: 'result'). #say -> 'grad أصبح nvarchar(20)'. #marks -> { { (ln value: S value: 'grad nvarchar'). 'nvarchar(20)' } }. #hold -> 3.5 } asDictionary.
tour step: { #lines -> (rng value: S value: 'enrollment'). #say -> 'enrollment فيه result_id مع مفتاح أجنبي إلى result'. #marks -> { { (ln value: S value: 'result_id int foreign'). 'references result' } }. #hold -> 4.5 } asDictionary.
secs := tour finish.
scenes add: (tl sceneSeconds: secs + 1).

(Smalltalk globals at: #MKNRenderTool) new render: scenes asArray w: 1920 h: 1080 fps: 20 to: (repo, '/out/tsql_review.mp4').
Stdio stdout nextPutAll: 'DONE ', (repo, '/out/tsql_review.mp4'); lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString, ' ', e class name; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
