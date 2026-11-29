"
Constant tables for the mascot: walkTable and standPose.
"
Class {
	#name : 'MKCharData',
	#superclass : 'Object',
	#category : 'MK-Characters',
	#package : 'MK-Characters'
}

{ #category : 'building' }
MKCharData class >> standPose [ ^ Dictionary newFrom: {'torso' -> -2.98. 'head' -> -5.2. 'arm.near.upper' -> -117.02. 'arm.near.fore' -> 6.0. 'arm.far.upper' -> 6.98. 'arm.far.fore' -> -6.02. 'leg.near.thigh' -> -26.28. 'leg.near.shin' -> 36.38. 'leg.near.foot' -> -9.83. 'leg.far.thigh' -> -27.78. 'leg.far.shin' -> 23.11. 'leg.far.foot' -> 5.06. 'hip.y' -> 726.96}
]

{ #category : 'building' }
MKCharData class >> walkTable [ ^ Dictionary newFrom: {'torso' -> #(4.927 0.002 0.016 0.002 0.008 0.002 0.005). 'head' -> #(-0.168 -0.393 -0.068 -2.695 -0.873 0.371 0.166). 'arm.near.upper' -> #(-3.49 20.457 -9.153 3.437 3.85 -0.755 0.235). 'arm.near.fore' -> #(-13.912 -0.002 -0.019 -0.002 -0.009 -0.002 -0.006). 'leg.near.thigh' -> #(-24.902 -12.258 14.058 6.602 -0.088 -2.924 -1.804). 'leg.near.shin' -> #(48.105 -7.081 -11.975 -3.921 3.832 5.608 0.61). 'leg.near.foot' -> #(-23.224 19.336 -2.087 -2.658 -3.743 -2.66 1.217). 'hip.y' -> #(730.15 0.422 -0.42 1.986 -5.359 -0.101 0.975)}
]
