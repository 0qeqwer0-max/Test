"Writes examples/headphone/mesh.json - the exported mesh the viewer embeds - and renders the same
scene through the engine at two yaws into out/. Run it in the same image as headphone_model.st:
  PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st examples/headphone/headphone_model.st examples/headphone/headphone_export.st
Positions are written in thousandths of a millimetre, normals in ten-thousandths, AO in thousandths,
so the file is integers only and the browser divides once at load."
| m parts out verts normals aos idxs partsOut cam rend nc rast bits runStills form bm |
"---- export the mesh the viewer embeds ----"
m := (Smalltalk at: #MKHP) build.
parts := m parts.

verts := OrderedCollection new.
normals := OrderedCollection new.
aos := OrderedCollection new.
idxs := OrderedCollection new.
partsOut := OrderedCollection new.
parts do: [:p | | mesh vlist nlist alist vbase ibase |
	mesh := p mesh.
	vbase := verts size.
	ibase := idxs size.
	vlist := p worldVertices: 0.0.
	nlist := mesh normals.
	alist := p aoArray.
	1 to: vlist size do: [:i |
		verts add: (vlist at: i).
		normals add: ((nlist at: i) rotatedBy: p rotation).
		aos add: (alist ifNil: [ 1.0 ] ifNotNil: [ :a | a at: i ]) ].
	mesh faces do: [:f | 2 to: f size - 1 do: [:i |
		idxs add: (vbase + (f at: 1)); add: (vbase + (f at: i)); add: (vbase + (f at: i + 1)) ] ].
	partsOut add: { p name. p color. p roughness. vbase. vlist size. ibase. idxs size - ibase } ].

out := WriteStream on: String new.
out nextPutAll: '{"name":"headphone-rebuilt","bounds":['.
out nextPutAll: ((verts inject: 999999 into: [:a :v | a min: v x ]) * 1000) rounded printString; nextPut: $,.
out nextPutAll: ((verts inject: 999999 into: [:a :v | a min: v y ]) * 1000) rounded printString; nextPut: $,.
out nextPutAll: ((verts inject: 999999 into: [:a :v | a min: v z ]) * 1000) rounded printString; nextPut: $,.
out nextPutAll: ((verts inject: -999999 into: [:a :v | a max: v x ]) * 1000) rounded printString; nextPut: $,.
out nextPutAll: ((verts inject: -999999 into: [:a :v | a max: v y ]) * 1000) rounded printString; nextPut: $,.
out nextPutAll: ((verts inject: -999999 into: [:a :v | a max: v z ]) * 1000) rounded printString.
out nextPutAll: '],"parts":['.
partsOut do: [:q |
	out nextPutAll: '{"name":"'; nextPutAll: q first asString; nextPutAll: '","color":['.
	out nextPutAll: (q second red printShowingDecimalPlaces: 4); nextPut: $,; nextPutAll: (q second green printShowingDecimalPlaces: 4); nextPut: $,; nextPutAll: (q second blue printShowingDecimalPlaces: 4).
	out nextPutAll: '],"rough":'; nextPutAll: (q third printShowingDecimalPlaces: 3).
	out nextPutAll: ',"v":'; nextPutAll: q fourth printString.
	out nextPutAll: ',"vn":'; nextPutAll: q fifth printString.
	out nextPutAll: ',"i":'; nextPutAll: q sixth printString.
	out nextPutAll: ',"in":'; nextPutAll: q seventh printString; nextPut: $} ] separatedBy: [out nextPut: $,].
out nextPutAll: '],'.
out nextPutAll: '"pos":['.
verts do: [:v | out nextPutAll: ((v x * 1000) rounded) printString; nextPut: $,; nextPutAll: ((v y * 1000) rounded) printString; nextPut: $,; nextPutAll: ((v z * 1000) rounded) printString ] separatedBy: [out nextPut: $,].
out nextPutAll: '],'.
out nextPutAll: '"nrm":['.
normals do: [:v | out nextPutAll: ((v x * 10000) rounded) printString; nextPut: $,; nextPutAll: ((v y * 10000) rounded) printString; nextPut: $,; nextPutAll: ((v z * 10000) rounded) printString ] separatedBy: [out nextPut: $,].
out nextPutAll: '],'.
out nextPutAll: '"ao":['.
aos do: [:a | out nextPutAll: ((a * 1000) rounded) printString ] separatedBy: [out nextPut: $,].
out nextPutAll: '],'.
out nextPutAll: '"idx":['.
idxs do: [:i | out nextPutAll: i printString ] separatedBy: [out nextPut: $,].
out nextPutAll: ']}'.
'examples/headphone/mesh.json' asFileReference writeStreamDo: [:s | s nextPutAll: out contents ].
Stdio stdout nextPutAll: 'JSON ', (('examples/headphone/mesh.json' asFileReference size) // 1024) printString, ' KB'; lf; flush.

"---- the same scene through the engine, for comparison with the viewer ----"
(FileSystem workingDirectory / 'out') ensureCreateDirectory.
runStills := [:a | | yaw pitch dist fov path px py |
	yaw := a at: 1. pitch := a at: 2. dist := a at: 3. fov := a at: 4. path := a at: 5. px := a at: 6. py := a at: 7.
	cam := MK3DCamera target: (MKVec3 x: 0.0 y: -26.0 z: 0.0) yaw: yaw pitch: pitch distance: dist fov: fov.
	rend := MK3DRenderer camera: cam width: px height: py.
	rend shading: #studio. rend ao: true. rend band: #pixel.
	nc := MKNCanvas width: px height: py.
	rast := MK3DRasterizer renderer: rend width: px height: py samples: 2.
	nc draw: [ :c | rast render: parts explode: 0.0 on: c ].
	bits := (rast instVarNamed: 'bits') copy.
	form := Form extent: ((px * 2) @ (py * 2)) depth: 32.
	bm := Bitmap new: bits size.
	bm replaceFrom: 1 to: bits size with: bits.
	form bits: bm.
	PNGReadWriter putForm: form onFileNamed: path.
	Stdio stdout nextPutAll: 'STILL ', path, ' tris ', (rast triangles) printString; lf; flush ].

runStills value: { -0.75. 0.10. 876.0. 30.0. 'out/headphone_yaw-075.png'. 960. 540 }.
runStills value: { 0.0. 0.05. 876.0. 30.0. 'out/headphone_yaw000.png'. 960. 540 }.
Stdio stdout nextPutAll: 'DONE'; lf; flush.
Smalltalk exitSuccess.
