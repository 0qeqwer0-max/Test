"Rate function and layout objects, no rendering.
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/rates_layouts.st"
[ | f g |
f := MKRateFunction named: #outBounce:.
g := (MKRateFunction named: #inSine:) reversed.
Stdio stdout nextPutAll: 'outBounce(0.5)=', (f value: 0.5) printString; lf;
	nextPutAll: 'reversed inSine(0.3)=', (g value: 0.3) printString; lf;
	nextPutAll: 'compose=', (((MKRateFunction linear) then: f) value: 0.5) printString; lf;
	nextPutAll: 'flex=', (MKFlexLayout widths: #(100 100 100) total: 600 gap: 0 justify: #between origin: 0) compute printString; lf;
	nextPutAll: 'grid=', (MKGridLayout count: 4 cols: 2 cell: #(100 50) gap: #(10 10) origin: 0 @ 0) compute printString; lf;
	nextPutAll: 'ticks=', (MKCharts niceTicks: 0 to: 10 count: 5) printString; lf;
	nextPutAll: 'rank=', (MKRankLayout ids: #(1 2 3) edges: #(#(1 2) #(2 3))) compute first printString; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
