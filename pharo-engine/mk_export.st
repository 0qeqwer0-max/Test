[ | out classes |
out := 'montagekit_source.txt' asFileReference.
out deleteIfAbsent: [].
classes := (Smalltalk globals allClasses select: [ :c | c name beginsWith: 'MK' ]) sorted: [ :a :b | a name < b name ].
out writeStreamDo: [ :ws |
  ws nextPutAll: 'MontageKit v1 - full source (', classes size printString, ' classes)'; cr; nextPutAll: 'exported from Pharo 12 image'; cr; cr.
  classes do: [ :c |
    ws nextPutAll: '================================================================'; cr.
    ws nextPutAll: c definitionString; cr; cr.
    (c methodDict sorted: [ :a :b | a selector < b selector ]) do: [ :m |
      ws nextPutAll: c name, ' >> ', m selector; cr; nextPutAll: m sourceCode; cr; cr ].
    (c class methodDict sorted: [ :a :b | a selector < b selector ]) do: [ :m |
      ws nextPutAll: c name, ' class >> ', m selector; cr; nextPutAll: m sourceCode; cr; cr ] ] ].
Transcript show: 'exported: ', classes size printString, ' classes'; cr.
Smalltalk snapshot: false andQuit: true ] value.
