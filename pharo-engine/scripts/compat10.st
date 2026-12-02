"Pharo 10 shim: Float64Array does not exist before Pharo 11/12. Define a zero-filled Array subclass so MK3DMesh>>normals and the rasteriser load and run."
(Smalltalk globals includesKey: #Float64Array) ifFalse: [
	Array subclass: #Float64Array instanceVariableNames: '' classVariableNames: '' package: 'MK-Compat10'.
	Float64Array class compile: 'new: n
	^ (super new: n) atAllPut: 0.0; yourself' classified: 'instance creation' ].
