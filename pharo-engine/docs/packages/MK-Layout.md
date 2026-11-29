# MK-Layout

Layout strategy objects (MKLayout subclasses): flex, grid, tree, rank, force. Pure maths, no drawing.

| Class | Superclass | Purpose |
|---|---|---|
| `MKFlexLayout` | `MKLayout` | CSS-flex style row layout (justify start, center, end, between, around). compute answers the x centre of every item. Built with MKFlexLayout widths:total:gap:justify:origin:. |
| `MKForceLayout` | `MKLayout` | d3-force style simulation layout (many-body repulsion, link springs, centring). compute answers an Array of snapshots, each an Array of n points centred on 0@0. Built with MKForceLayout nodes:edges:radius:every:. |
| `MKGridLayout` | `MKLayout` | Row-major grid (Manim arrange_in_grid logic). compute answers the centre point of every cell. Built with MKGridLayout count:cols:cell:gap:origin:. |
| `MKLayout` | `Object` | Abstract layout strategy. A layout object holds its inputs (set by a class-side constructor of the subclass) and answers compute, the positions or ranks it assigns. Subclasses: MKFlexLayout, MKGridLayout, MKTreeLayout, MKRankLayout, MKForceLayout. Inputs are plain collections so the layouts are testable without any drawing. |
| `MKRankLayout` | `MKLayout` | Dagre-style rank assignment by longest path; back edges found by DFS are ignored. compute answers { rank dictionary. back edges. forward edges }. Built with MKRankLayout ids:edges:. |
| `MKTreeLayout` | `MKLayout` | Tidy tree layout (Manim graph.py / SageMath): leaves take the next free x on their level, parents sit at the mean of their children. compute answers node -> (x @ depth). Built with MKTreeLayout children:root:. |
