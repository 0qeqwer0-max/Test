import re,json
TOTAL=324.487
G='#E8C36A';T='#4FD1C5';R='#FF6B6B';W='#F4F1EA';D='#9AA7BD'
segs=[
('أنا المسلم، أعتقد أن هناك جنة ونارًا، وأن هناك إلهًا عليمًا رحيمًا حكيمًا سبحانه وتعالى أنزل علينا وحيًا، وأن هناك حقًا وباطلًا، وأن الناس يدخلون النار باعتبار دينهم، وباعتبار عقائدهم، أن الله لا يغفر أن يُشرك به ويغفر ما دون ذلك لمن يشاء.',
 dict(t='title',a='أعتقد أن هناك جنة ونارًا',b='وإلهًا عليمًا رحيمًا حكيمًا أنزل وحيًا')),
('وأعتقد أن الضلال الذي يقع فيه الناس فيوجب عليهم الخلود في النار؛ إما ينشأ عن عناد، وإما ينشأ عن تفريط ويحسبون أنهم مهتدون.',
 dict(t='quote',a='الضلال ينشأ عن عناد أو عن تفريط',b='ويحسبون أنهم مهتدون')),
('الحالة التي يسميها بعض الناس اللااكتراثية هي في الواقع العناد بعينه؛ لأنه حين لا تريد أن تُجيب أن تنظر في أمر الدين،',
 dict(t='claim',c='اللااكتراثية',d='هي العناد بعينه، لأنك لا تريد أن تنظر في أمر الدين')),
('ولا تريد أن تُجيب عن الأسئلة الوجودية: من أين جئنا؟ وما الهدف من وجودنا في الحياة؟ وإلى أين سنذهب؟ لا تريد هذا.',
 dict(t='list',a='الأسئلة الوجودية',items=['من أين جئنا؟','وما الهدف من وجودنا في الحياة؟','وإلى أين سنذهب؟'],num=True)),
('فهذا ليس سببه تكافؤ الأدلة، أنت لست مكترثًا، أنت لم تنظر؛ سببه أنك تخاف من أجوبة معينة، فلهذا تتظاهر باللااكتراثية.',
 dict(t='claim',c='تكافؤ الأدلة',d='ليس هو السبب، بل الخوف من أجوبة معينة')),
('وهذا الأمر في المخالفين يزعمه أهل الأديان؛ أنه أنا معي الحق والطرف الثاني هو أحد اثنين: إما معاند، وإما مفرّط، وقد يضيف بعض الناس شيئًا ثالثًا: أنه إنسان معذور، ولكنه ليس كالإنسان المؤمن.',
 dict(t='list',a='الطرف الآخر عند أهل الأديان',items=['معاند','مفرّط','معذور، ولكنه ليس كالمؤمن'])),
('قال الله عز وجل: وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا. طيب إذًا من مقتضيات ديني أنه يوجد عناد، وفي الواقع ليس من مقتضيات ديني أنه يوجد عناد أو يوجد تفريط، هذا من مقتضيات ومبادئ الفكر البشري؛ ما دام هناك حقيقة فهناك مكابرة وهناك عناد، وهناك تقصير في طلب هذه الحقيقة، وهناك تقليد.',
 dict(t='quote',a='وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا',b='العنكبوت')),
('هذه هي نفس هذه المرأة؛ تزعم أن كلامها حقيقة، فلو جئت أنا وعاندت كلامها قلت: لا، بل هم معاندون، فتقول لي: أنت معاند، أنا قدمت لك أدلةً، أنا ذكرت لك أدلة، قلت: ها، أنتِ تؤمنين بوجود العناد، لكن تؤمنين به من جهتكِ فقط، لا تؤمنين به من جهة الطرف الآخر.',
 dict(t='claim',c='أنت معاند',d='تؤمنين بالعناد من جهتك فقط، لا من جهة الطرف الآخر')),
('وهذا تحكم ولعب. بطبيعة الحال هؤلاء اللاعبون الذين يلعبون هذه اللعبة ليس بابهم حقيقةً وهذه هي هذا جوهر العلمانية أو جوهر تجديد الخطاب الشرعي في الواقع ليس بابهم التحير أو الشفقة على الناس، بل بابهم الشهوات.',
 dict(t='quote',a='ليس بابهم التحير أو الشفقة على الناس، بل بابهم الشهوات',b='تحكّم ولعب')),
('هم يزعمون أن الله دائمًا العقيدة فاسدة أن الله لم يوضح الحق للبشر. هي نهاية عقيدة الملحد أن الله ليس موجودًا، ونهاية عقيدة العلماني أن الله لم يوضح الدين للبشر، أن الله لم يوضح الحق للبشر.',
 dict(t='list',a='نهاية عقيدة الفريقين',items=['الملحد: أن الله ليس موجودًا','العلماني: أن الله لم يوضح الحق للبشر'],num=True)),
('نهاية عقيدة الفريقين أن العقل لا يمكن أن يأخذنا إلى صواب مطلق في قضايا الأديان. مهما الإنسان أعمل عقله فسيبقى كلٌّ راضٍ بدينه.',
 dict(t='claim',c='كلٌّ راضٍ بدينه',d='العقل لا يأخذنا إلى صواب مطلق في قضايا الأديان')),
('لهذا ما يتفرع على هذا الاعتقاد بترك التبشير الديني مثلًا؛ هو أن خلاص يعني لا أدعو الناس.',
 dict(t='title',a='ترك التبشير الديني',b='خلاص، لا أدعو الناس')),
('يعني في شخص كاتب قائل يعني الفتوحات هذه اجتهادات صحابة. طيب نبي الله سليمان لما كاتب بلقيس كيف هذا كان؟ موسى لما أمر قومه أن يدخلوا على القوم ويجاهدوا في سبيل الله قالوا: فَاذْهَبْ أَنتَ وَرَبُّكَ فَقَاتِلَا على أي أساس؟',
 dict(t='list',a='أسئلة لمن يقول الفتوحات اجتهاد',items=['سليمان لما كاتب بلقيس','موسى لما أمر قومه بالجهاد'])),
('طيب باعتبار يلا فرضنا هم طبعًا موضوع التوحيد والعقيدة هذا لا يرونه هو أعلى شيء، يرون الشرائع. طيب يلا آمنا بالله، طيب الله أنزل شريعة من فوق سبع سماوات وضعها وأعطاها للبشر. تمام؟ وكل أنحاء الأرض الناس يحكمون بغير هذه الشريعة. طيب ألا يُفترض أن ننشر نحن هذه الشريعة؟',
 dict(t='claim',c='شريعة من فوق سبع سماوات',d='والناس يحكمون بغيرها، فألا يُفترض أن ننشرها؟')),
('طيب، يعني حتى تصور قديمًا، يعني قديمًا كان الإنسان إذا أراد أن يُسلم يخاف من الإسلام، ليش؟ لأن إسلامه سيجعله يترك الكثير من الأمور، وهذا إلى يومنا هذا تسمع قصة المسلمين الجدد يقول لك: أنا كنت أعرف أن الإسلام حق بس كنت خائف، كنت خائف.',
 dict(t='quote',a='كنت أعرف أن الإسلام حق، بس كنت خائفًا',b='قصة المسلمين الجدد')),
('طيب فإذا كان الإسلام يحكمك، هذا يجعل الأمر أهون عليك؛ لأنه في جهة ستعوضك عن كل شيء تفقده.',
 dict(t='title',a='جهة تعوضك عن كل شيء',b='إذا كان الإسلام يحكمك هان عليك الأمر')),
]
tot=sum(len(s[0]) for s in segs); t0=0; scenes=[]
for i,(n,spec) in enumerate(segs):
    d=TOTAL*len(n)/tot; spec['start']=t0; spec['dur']=d; spec['n']=n; spec['i']=i; scenes.append(spec); t0+=d
import json,os
cues=[l.rstrip('\n').split('|',2)[2] for l in open('cues.txt',encoding='utf8')]
B=json.load(open('bounds.json'))
norm=lambda t: len(re.sub(r'[^\u0621-\u06ff]','',t))
cl=[norm(c) for c in cues]; cum=[0]
for c in cl: cum.append(cum[-1]+c)
segcum=[0]
for sc in scenes: segcum.append(segcum[-1]+norm(sc['n']))
scale=cum[-1]/segcum[-1]
first=[0]
for k in range(1,len(scenes)):
    tgt=segcum[k]*scale; first.append(min(range(len(cues)+1),key=lambda q:abs(cum[q]-tgt)))
first.append(len(cues))
for k,sc in enumerate(scenes):
    sc['c0']=first[k]; sc['c1']=first[k+1]; sc['start']=B[first[k]]; sc['dur']=B[first[k+1]]-B[first[k]]
lines=[]; st=[]
def L(name,col,size,mw,wt,text): lines.append(f'{name}|{col}|{size}|{mw}|{wt}|'+__import__('re').sub(r'[﴿﴾"“”«»\-—.:]','',text))
for s in scenes:
    i=s['i']; t=s['t']; o=[]  # items: (kind,args)
    if t=='title':
        L(f's{i}a',G,110,1500,'Bold',s['a']); L(f's{i}b',W,50,1400,'Medium',s['b'])
        o.append(f"nc ar: 's{i}a' rightX: 1710 y: 360 alpha: 1 on: c")
        o.append(f"nc ar: 's{i}b' rightX: 1710 y: 640 alpha: 1 on: c")
    elif t=='quote':
        L(f's{i}a',W,64,1250,'Bold',s['a']); L(f's{i}b',G,40,800,'Medium',s['b'])
        o.append(f"nc roundRect: (200@220 corner: 1720@760) radius: 36 color: (Color r: 0.1 g: 0.16 b: 0.3) on: c")
        o.append(f"nc rect: (1690@250 corner: 1710@730) color: (Color fromHexString: '{G[1:]}') on: c")
        o.append(f"nc ar: 's{i}a' rightX: 1630 y: 300 alpha: 1 on: c")
        o.append(f"nc ar: 's{i}b' rightX: 1630 y: 660 alpha: 1 on: c")
    elif t=='claim':
        L(f's{i}p1',R,44,500,'Bold','الادعاء'); L(f's{i}p2',T,44,500,'Bold','الحقيقة')
        L(f's{i}c',W,58,620,'Bold',s['c']); L(f's{i}d',W,50,620,'Medium',s['d'])
        o.append(f"nc roundRect: (1000@230 corner: 1730@760) radius: 32 color: (Color r: 0.2 g: 0.1 b: 0.14) on: c")
        o.append(f"nc ar: 's{i}p1' rightX: 1690 y: 260 alpha: 1 on: c")
        o.append(f"nc ar: 's{i}c' rightX: 1690 y: 380 alpha: 1 on: c")
        o.append("@@GAP")
        o.append(f"nc roundRect: (190@230 corner: 920@760) radius: 32 color: (Color r: 0.06 g: 0.2 b: 0.24) on: c")
        o.append(f"nc ar: 's{i}p2' rightX: 880 y: 260 alpha: 1 on: c")
        o.append(f"nc ar: 's{i}d' rightX: 880 y: 380 alpha: 1 on: c")
    else:
        L(f's{i}a',G,84,1500,'Bold',s['a']); o.append(f"nc ar: 's{i}a' rightX: 1710 y: 150 alpha: 1 on: c")
        o.append("@@GAP")
        for k,it in enumerate(s['items']):
            L(f's{i}r{k}',W,54,1250,'Medium',it)
            y=360+k*140
            o.append(f"nc circle: 1760@{y+45} radius: 34 color: (Color fromHexString: '{G[1:]}') on: c")
            if s.get('num'):
                L(f's{i}n{k}','#0B1224',44,60,'Bold',str(k+1).translate(str.maketrans('0123456789','٠١٢٣٤٥٦٧٨٩')))
                
                import os
                from PIL import Image
                pw=Image.open(f'/tmp/ar/s{i}n{k}.png').width if os.path.exists(f'/tmp/ar/s{i}n{k}.png') else 60
                o.append(f"nc ar: 's{i}n{k}' rightX: {1760+(pw-20)//2} y: {y+6} alpha: 1 on: c")
            else:
                o.append(f"nc circle: 1760@{y+45} radius: 16 color: (Color r: 0.04 g: 0.07 b: 0.14) on: c")
            o.append(f"nc ar: 's{i}r{k}' rightX: 1690 y: {y} alpha: 1 on: c")
            o.append("@@GAP")
    # captions from the SRT phrases, times from the alignment
    caps=[]
    for q in range(s['c0'],s['c1']):
        w=cues[q].split(' '); parts=[]
        while len(w)>7: parts.append(' '.join(w[:6])); w=w[6:]
        if w: parts.append(' '.join(w))
        tw=sum(len(p) for p in parts); acc=0; t0_=B[q]; t1_=B[q+1]
        for p in parts:
            k=len(caps); L(f's{i}k{k}',W,42,1500,'Medium',p)
            fa=(t0_+(t1_-t0_)*acc/tw-s['start'])/s['dur']; acc+=len(p); fb=(t0_+(t1_-t0_)*acc/tw-s['start'])/s['dur']
            caps.append((max(0,fa),min(1,fb),f's{i}k{k}'))
    caps=[(caps[k][0] if k else 0.0,caps[k+1][0] if k+1<len(caps) else 1.0,caps[k][2]) for k in range(len(caps))]
    s['items']=o if t!='list' else o; s['caps']=caps; s['code']=o
open('lines.txt','w',encoding='utf8').write('\n'.join(lines)+'\n')
out=[]
out.append("| scenes bgf cap bg r a b |\nSmalltalk compiler evaluate: ('/downloads/pharo/mk_native_defs.st' asFileReference contents).\nSmalltalk compiler evaluate: ('/downloads/pharo/mk_native_plus.st' asFileReference contents).\nSmalltalk compiler evaluate: ('/downloads/pharo/mk_native_ar.st' asFileReference contents).")
out.append("""bg := Color r: 0.04 g: 0.07 b: 0.14.
bgf := [:c :nc :ts :tg | nc bg: bg on: c.
  0 to: 1920 by: 96 do: [:x | nc rect: (x@0 corner: (x+1)@1080) color: (Color r: 0.1 g: 0.15 b: 0.27 alpha: 0.5) on: c].
  0 to: 1080 by: 96 do: [:y | nc rect: (0@y corner: 1920@(y+1)) color: (Color r: 0.1 g: 0.15 b: 0.27 alpha: 0.5) on: c].
  1 to: 36 do: [:k | | px py | px := ((k * 211) + (ts * (8 + (k \\\\ 5)))) \\\\ 1920. py := 1080 - (((k * 97) + (ts * (14 + (k \\\\ 7)))) \\\\ 1080).
    nc circle: px@py radius: 2 + (k \\\\ 3) color: (Color r: 0.9 g: 0.76 b: 0.4 alpha: 0.35) on: c].
  nc rect: (40@40 corner: 120@46) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c. nc rect: (40@40 corner: 46@120) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
  nc rect: (1800@1034 corner: 1880@1040) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c. nc rect: (1874@960 corner: 1880@1040) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
  nc progressBar: tg / %f color: (Color r: 0.9 g: 0.76 b: 0.4) height: 8 on: c ].
cap := [:c :nc :t :name | | wd ht y0 | wd := nc arWidth: name. ht := nc arHeight: name. y0 := 880 min: (990 - ht - 8). nc roundRect: (((1920 - wd) / 2 - 28)@y0 corner: (((1920 + wd) / 2) + 28)@(y0 + ht + 8)) radius: 22 color: (Color r: 0 g: 0 b: 0 alpha: 0.6) on: c. nc arCentered: name y: y0 + 6 on: c ].
scenes := OrderedCollection new.
""" % TOTAL)
for s in scenes:
    body=[];k=0
    k=0
    for code in s['code']:
        if code=='@@GAP': k+=1; continue
        body.append(f"  tt >= {0.5+0.9*k:.2f} ifTrue: [ {code} ].")
    capcode=" ".join(f"(t >= {a:.4f} and: [ t < {b:.4f} ]) ifTrue: [ cap value: c value: nc value: t value: '{n}' ]." for a,b,n in s['caps'])
    out.append(f"scenes add: (({s['start']:.3f}) -> ((Smalltalk globals at: #MKNScene) seconds: {s['dur']:.3f} paint: [:c :nc :t | | tt | tt := t * {s['dur']:.3f}.\n  bgf value: c value: nc value: tt + {s['start']:.3f} value: tt + {s['start']:.3f}.\n"+"\n".join(body)+f"\n  {capcode} ])).")
out.append("""
r := ('/tmp/range.txt' asFileReference contents lines) collect: [:x | x asInteger].
a := r first. b := r last.
(Smalltalk globals at: #MKNRenderTool) new render: ((scenes copyFrom: a to: b) collect: [:x | x value]) asArray w: 1920 h: 1080 fps: 20 to: ('/tmp/chunk_', a printString, '.mp4').
Smalltalk snapshot: false andQuit: true.""")
open('mkv.st','w',encoding='utf8').write('\n'.join(out))
print([ (s['i'],round(s['dur'],1)) for s in scenes]); print(len(lines),'png lines')
