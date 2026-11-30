# Layout layer, MKErdVisual and MKLayoutEditor

Claim labels: [RUN] verified by running in this repo, [READ] read from code or docs, [INFER] not verified.

## Parts
| Class | Package | Job |
|---|---|---|
| MKLayoutResult | MK-Layout | positions (id -> centre), sizes, edge routes; `fittedTo:`, `spreadApartBy:` |
| MKGraphvizLayout | MK-Layout | writes a dot file, runs dot / neato / fdp / sfdp with `-Tplain`, parses it |
| MKNativeLayout | MK-Layout | fallback with no program: force layout + overlap push-apart |
| MKLayoutEngine | MK-Layout | `MKLayoutEngine sfdp layoutIds:edges:sizes:`; falls back to native and says so |
| MKPositionsFile | MK-Layout | the JSON positions file (read, write, validate, merge, numeric edit) |
| MKLayoutEditor | MK-Layout | Roassal window: drag nodes, Save positions, Reset to auto |
| MKErdNode, MKErdVisual | MK-Visuals | Chen-notation ER diagram builder that uses all of the above |

## Conventions (one place, [RUN])
- Everything inside MK is in frame pixels, **y down**, a node is placed by its **centre**, origin = top-left of the frame. This is also the Roassal space, so no flip is needed between the positions file, the video and the editor.
- Graphviz `-Tplain` is **inches, y up** (line `graph scale width height`). The only conversion is `MKGraphvizLayout class>>parsePlain:`: `x*72`, `(height - y)*72`. Tested with a fixed text in `MKLayoutEngineTest`.
- `neato -n2` wants `pos` in **points, y up**: `dotWithPositions:` writes `x,-y!` (one decimal). It needs a pos for every node (a partial set makes neato fail with "has no position", [RUN] earlier), so it raises when a node is missing.
- Node ids are letters, digits and underscore only (`E_Student`, `A_Student_sid`, `R_works_in`); the label is separate. This avoids the bug where a name with a space split into two nodes in the user's ERDGraph [RUN earlier].

## Positions file (format `mk-positions`, version 1)
```
{ "format": "mk-positions", "version": 1, "layout": "sfdp", "unit": "px", "yAxis": "down",
  "anchor": "centre", "origin": "frame top-left",
  "canvas": {"x":60,"y":90,"width":1800,"height":930},
  "nodes": { "E_Student": {"x":876.55,"y":734.14,"w":150,"h":62,"pinned":false}, ... } }
```
- Reading validates format, version (only 1), yAxis down, unit px, anchor centre, canvas, numeric x and y. Bad files raise an error that names the problem [RUN, tests].
- A file with every node is used as saved. A file that lacks some nodes is completed from the auto layout and `layoutResult warning` says how many came from auto, so a drawing is never half placed [RUN, tests].
- Values are rounded to 0.01 px. `pinned` marks nodes the user moved (the editor sets it, `move:to:` sets it).

## Use
```smalltalk
v := (MKErdVisual on: tl) entities: model first; relationships: model last;
    layout: #sfdp   "#fdp #dot #neato #native, or an MKLayoutEngine"
    savePositionsTo: 'positions.json'.
v build.                          "auto layout -> fitted to canvas: -> drawn -> file written"
file := MKPositionsFile readFrom: 'positions.json'.
file nudge: 'E_Department' by: 140 @ -30.       "numeric edit, pinned"
(MKErdVisual on: tl) entities: ...; relationships: ...; positions: file; build.   "drawn as saved"
MKLayoutEditor forErd: v path: 'positions.json'      "on a machine with a display:"
    open.
```
Model: `entities:` `{name. attributes. kind}` (kind `#weak` optional); an attribute is a string or `{name. #id|#single|#derived|#multi}` or `{name. #composite. {children}}`; `relationships:` `{name. {entity1. entity2 ...}. {card1. card2 ...}. identifying. attributes}` (last two optional; 3 or more entities are drawn as one diamond with a line to each). Example model: `examples/erd/school_model.st`; full example: `examples/erd_school.st`.

## Verified in this repo
- [RUN] Tests: `MKLayoutEngineTest` (plain parsing and conversion, quoted names, fit, overlap removal, native determinism, fallback when the program is missing, fdp when installed, dot source, `pos` negation, positions file round trip and bad files, merge, ERD ids and styles, positions file wins, partial file).
- [RUN] Graphviz 2.43.0 sfdp on the school schema: 22 nodes, no overlaps, 0 edge crossings. fdp with `len` gave 28 crossings and fdp without `len` gave 0 to 2 depending on K and seed, so the ERD default is sfdp and `len` is not written for fdp. neato ignored `len` (overlap removal dominates) and gave a square 26x24 in drawing that shrinks too much for a 16:9 frame.
- [RUN] Frames of `examples/erd_school.st` viewed (auto layout, and the numeric edit).
- [RUN] Editor headless: `buildCanvas` (22 node shapes, 20 edges, frame guide, 2 fixed buttons), drag by announcing `RSMouseDragging` on a shape, Save by announcing `RSMouseClick` on the button (file written, only the moved node pinned), the file read back and redrawn at the saved place, Reset puts the node back. Canvas rendered offscreen with `asForm` (960x540) and viewed.

## UNTESTED / limits (honest)
- **The real window** (`MKLayoutEditor>>open`: `canvas open`, RSCanvasController zoom and pan, real mouse drags, button clicks with a mouse) has never been run here: there is no display. Treat it as UNTESTED. `buildCanvas`, drag, Save and Reset are tested with announced events.
- Edge routes from Graphviz are parsed but MKErdVisual draws straight lines; routes are not used yet.
- Recursive relationships (one entity twice) are drawn as two overlapping lines. Not handled.
- Text widths for boxes are estimated (characters x font size x 0.58), not measured; very long labels can overflow their shape.
- `spreadApartBy:` can push a node slightly outside `canvas:`; `scale` below 1 shrinks distances but not boxes, so a big model on a small canvas can get crowded.
- Weak entity and identifying relationship are drawn as double outlines in the MK video; in the editor the weak entity has a thick border only and the identifying relationship is a single diamond.
- sfdp/fdp can be non-deterministic across Graphviz versions; the positions file is how a layout is frozen.
- Cardinality labels are placed by a simple rule (near the entity border, to one side of the line); they can touch other shapes.
- Layout of other builders (flow, tree, network) through MKLayoutEngine is NOT done yet; only MKErdVisual uses the layer.
