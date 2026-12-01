"
An orbiting camera: a target point, a yaw and a pitch around it, a distance and a field of view.
prepareFor:height: turns the orbit into an eye point and an orthonormal basis once per frame;
project: then maps a world point to the 1920x1080 drawing space and remembers how deep it was
(lastDepth), which is what the renderer sorts faces by.
"
Class {
	#name : 'MK3DCamera',
	#superclass : 'Object',
	#instVars : [ 'target', 'yaw', 'pitch', 'distance', 'fov', 'eye', 'right', 'up', 'forward', 'focal', 'cx', 'cy', 'lastDepth', 'near' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DCamera class >> target: t yaw: y pitch: p distance: d fov: f [
	^ self new setTarget: t yaw: y pitch: p distance: d fov: f
]

{ #category : 'initialization' }
MK3DCamera >> setTarget: t yaw: y pitch: p distance: d fov: f [
	target := t. yaw := y. pitch := p. distance := d. fov := f. near := 2.0
]

{ #category : 'accessing' }
MK3DCamera >> target [ ^ target ]

{ #category : 'accessing' }
MK3DCamera >> yaw [ ^ yaw ]

{ #category : 'accessing' }
MK3DCamera >> yaw: y [ yaw := y ]

{ #category : 'accessing' }
MK3DCamera >> pitch [ ^ pitch ]

{ #category : 'accessing' }
MK3DCamera >> pitch: p [ pitch := p ]

{ #category : 'accessing' }
MK3DCamera >> distance [ ^ distance ]

{ #category : 'accessing' }
MK3DCamera >> distance: d [ distance := d ]

{ #category : 'accessing' }
MK3DCamera >> fov [ ^ fov ]

{ #category : 'accessing' }
MK3DCamera >> eye [ ^ eye ]

{ #category : 'accessing' }
MK3DCamera >> lastDepth [ ^ lastDepth ]

{ #category : 'preparing' }
MK3DCamera >> prepareFor: w height: h [
	| cp sp |
	cp := pitch cos. sp := pitch sin.
	eye := target + (MKVec3 x: distance * cp * yaw sin y: distance * sp z: distance * cp * yaw cos).
	forward := (target - eye) normalized.
	right := (forward cross: (MKVec3 x: 0 y: 1 z: 0)) normalized.
	up := right cross: forward.
	focal := (h / 2.0) / ((fov / 2.0) degreesToRadians tan).
	cx := w / 2.0. cy := h / 2.0.
	^ self
]

{ #category : 'projecting' }
MK3DCamera >> depthOf: v [
	^ ((v x - eye x) * forward x) + ((v y - eye y) * forward y) + ((v z - eye z) * forward z)
]

{ #category : 'projecting' }
MK3DCamera >> project: v [
	"answers the screen point, or nil when the point is behind the near plane"
	| rx ry rz zv |
	rx := ((v x - eye x) * right x) + ((v y - eye y) * right y) + ((v z - eye z) * right z).
	ry := ((v x - eye x) * up x) + ((v y - eye y) * up y) + ((v z - eye z) * up z).
	rz := ((v x - eye x) * forward x) + ((v y - eye y) * forward y) + ((v z - eye z) * forward z).
	lastDepth := rz.
	rz <= near ifTrue: [ ^ nil ].
	^ (cx + (rx * focal / rz)) @ (cy - (ry * focal / rz))
]

{ #category : 'testing' }
MK3DCamera >> seesNormal: n at: p [
	"true when a face with this outward normal, centred at p, turns toward the camera"
	^ (((p x - eye x) * n x) + ((p y - eye y) * n y) + ((p z - eye z) * n z)) < 0
]
