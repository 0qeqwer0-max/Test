| bg bgf cap |
bg := Color r: 0.04 g: 0.07 b: 0.14.
bgf := [:c :nc :ts :tg | nc bg: bg on: c.
  0 to: 1920 by: 96 do: [:x | nc rect: (x@0 corner: (x+1)@1080) color: (Color r: 0.1 g: 0.15 b: 0.27 alpha: 0.5) on: c].
  0 to: 1080 by: 96 do: [:y | nc rect: (0@y corner: 1920@(y+1)) color: (Color r: 0.1 g: 0.15 b: 0.27 alpha: 0.5) on: c].
  1 to: 36 do: [:k | | px py | px := ((k * 211) + (ts * (8 + (k \\ 5)))) \\ 1920. py := 1080 - (((k * 97) + (ts * (14 + (k \\ 7)))) \\ 1080).
    nc circle: px@py radius: 2 + (k \\ 3) color: (Color r: 0.9 g: 0.76 b: 0.4 alpha: 0.35) on: c].
  nc rect: (40@40 corner: 120@46) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c. nc rect: (40@40 corner: 46@120) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
  nc rect: (1800@1034 corner: 1880@1040) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c. nc rect: (1874@960 corner: 1880@1040) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
  nc progressBar: tg / (Smalltalk globals at: #MKAMTotal ifAbsent: [ 60 ]) color: (Color r: 0.9 g: 0.76 b: 0.4) height: 8 on: c ].
cap := [:c :nc :t :name | | wd | wd := nc arWidth: name. nc roundRect: (((1920 - wd) / 2 - 28)@880 corner: (((1920 + wd) / 2) + 28)@(880 + (nc arHeight: name) + 8)) radius: 22 color: (Color r: 0 g: 0 b: 0 alpha: 0.6) on: c. nc arCentered: name y: 886 on: c ].
Smalltalk globals at: #MKAMBg put: bgf. Smalltalk globals at: #MKAMCap put: cap.
