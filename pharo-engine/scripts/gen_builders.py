#!/usr/bin/env python3
"""One-off generator (round 1 of the authoring redesign): turns each class-side toolkit builder whose first argument is `tl`
into a builder object in package MK-Visuals. The old method body is moved verbatim into an instance method of the builder; the old class-side
method now delegates through the fluent API. Run from the repo root on the pre-round-1 sources."""
import re,os,glob
SRC='src'
TOOLKITS=[('MK-Tech','MKDevVisuals','Dev'),('MK-Tech','MKDiagrams','Diagram'),('MK-Tech','MKCharts','Chart'),('MK-Toolkit-Widgets','MKWidgets','Widget'),('MK-Toolkit-Widgets','MKTransitions','Transition'),('MK-Toolkit-Widgets','MKMathVisuals','Math'),('MK-Toolkit-Widgets','MKSheets','Sheet')]
os.makedirs(f'{SRC}/MK-Visuals',exist_ok=True)
open(f'{SRC}/MK-Visuals/package.st','w').write("Package { #name : 'MK-Visuals' }\n")
open(f'{SRC}/MK-Visuals/MKVisual.class.st','w').write('''"
Abstract builder for one technical visual. Fluent authoring: MKTerminalVisual on: timeline, then one setter per parameter (lines:, at:, size:, start:, gap:...), then build. Parameters live in the args dictionary, so a builder can be configured step by step, kept, copied (copyWith:) and reused. Unknown messages are forwarded to the home toolkit class, so the original builder code (which calls shared helpers on self) runs unchanged. Subclass and override build or a helper to extend a visual.
"
Class {
	#name : 'MKVisual',
	#superclass : 'Object',
	#instVars : [
		'args'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKVisual class >> home [
	"the toolkit class that used to hold this builder as a class-side method"
	^ MKToolkit
]

{ #category : 'instance creation' }
MKVisual class >> on: aTimeline [
	^ self new setArgs: (Dictionary new at: #tl put: aTimeline; yourself)
]

{ #category : 'accessing' }
MKVisual >> args [
	^ args
]

{ #category : 'operations' }
MKVisual >> build [
	^ self subclassResponsibility
]

{ #category : 'operations' }
MKVisual >> copyWith: aDictionary [
	"a new builder of the same class with extra or replaced parameters"
	| c |
	c := self class new setArgs: args copy.
	aDictionary keysAndValuesDo: [:k :v | c args at: k put: v ].
	^ c
]

{ #category : 'private' }
MKVisual >> doesNotUnderstand: aMessage [
	(self class home respondsTo: aMessage selector) ifTrue: [ ^ aMessage sendTo: self class home ].
	^ super doesNotUnderstand: aMessage
]

{ #category : 'private' }
MKVisual >> param: aKey [
	^ args at: aKey ifAbsent: [ self error: 'missing parameter ', aKey printString, ' for ', self class name ]
]

{ #category : 'private' }
MKVisual >> param: aKey default: aValue [
	^ args at: aKey ifAbsent: [ aValue ]
]

{ #category : 'initialization' }
MKVisual >> setArgs: aDictionary [
	args := aDictionary
]
''')
used=set(); created=[]
def split_methods(txt):
    parts=re.split(r'\n(?=\{ #category)',txt); return parts[0],parts[1:]
for pkg,cls,short in TOOLKITS:
    path=f'{SRC}/{pkg}/{cls}.class.st'
    txt=open(path).read(); head,ms=split_methods(txt)
    newms=[]
    for m in ms:
        mm=re.search(r'\n'+cls+r' class >> ((?:\w+: \w+ ?)+)\[\n',m)
        if not mm: newms.append(m); continue
        sig=mm.group(1).strip(); pairs=re.findall(r'(\w+): (\w+)',sig)
        if pairs[0][1]!='tl': newms.append(m); continue
        k1=pairs[0][0]
        name='MK'+k1[0].upper()+k1[1:]+'Visual'
        if name in used:
            name='MK'+short+k1[0].upper()+k1[1:]+'Visual'
        key=(name)
        if key in used: newms.append(m); continue   # same first keyword and toolkit: keep old method
        used.add(name)
        body=m[mm.end():].rstrip('\n')   # includes trailing ]
        setters=''
        for kw,var in pairs[1:]:
            setters+=f"\n{{ #category : 'parameters' }}\n{name} >> {kw}: aValue [\n\targs at: #{kw} put: aValue\n]\n"
        callparts=[f"{pairs[0][0]}: (self param: #tl)"]
        for kw,var in pairs[1:]:
            callparts.append(f"{kw}: (" + (f"self param: #start default: 0" if kw=='start' else f"self param: #{kw}") + ")")
        run=f"{{ #category : 'private' }}\n{name} >> {sig} [\n"+body+"\n"
        cdesc=f"Builder for {cls} {k1.rstrip(':')}: , the former class-side method {cls} class>>{k1}... Parameters (setters): "+', '.join(kw for kw,_ in pairs[1:])+(". start: defaults to 0." if any(kw=='start' for kw,_ in pairs) else ".")
        # keep the old method comment as class comment if present
        cm=re.match(r'\s*"([^"]*)"',body)
        if cm: cdesc=cm.group(1).strip()+"\n"+cdesc
        out=f'''"\n{cdesc}\n"\nClass {{\n\t#name : '{name}',\n\t#superclass : 'MKVisual',\n\t#category : 'MK-Visuals',\n\t#package : 'MK-Visuals'\n}}\n\n{{ #category : 'accessing' }}\n{name} class >> home [\n\t^ {cls}\n]\n'''
        out+=setters
        out+=f"\n{{ #category : 'operations' }}\n{name} >> build [\n\t^ self {' '.join(callparts)}\n]\n\n"+run
        open(f'{SRC}/MK-Visuals/{name}.class.st','w').write(out)
        # old method delegates
        cascade='; '.join(f"{kw}: {var}" for kw,var in pairs[1:])
        newm=m[:mm.end()]+f"\t^ ({name} on: tl) {cascade}; build\n]\n" if len(pairs)>1 else m[:mm.end()]+f"\t^ ({name} on: tl) build\n]\n"
        newms.append(newm); created.append((cls,sig,name))
    open(path,'w').write(head+'\n'+'\n'.join(newms))
print(len(created)); 
for c in created: print(c[2],'<-',c[0],c[1][:60])
