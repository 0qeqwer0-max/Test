| C |
C := Smalltalk globals at: #MKNCanvas.
C compile: 'arForm: name ^ (Smalltalk globals at: #MKArCache ifAbsentPut: [ Dictionary new ]) at: name ifAbsentPut: [ | sp | sp := (Smalltalk globals at: #MKArSpecs) at: name. (Smalltalk globals at: #MKPango) form: (sp at: 1) font: (sp at: 2) rgb: (sp at: 3) width: (sp at: 4) ]' classified: 'arabic'.
