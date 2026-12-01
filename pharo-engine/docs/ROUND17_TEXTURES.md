# Round 17: textures as a mesh feature

## What was added
- `MK3DTexture` (prefix, levels): PNG mip chain `prefix_bc_L.png` (base colour) and `prefix_mr_L.png` (glTF
  metallic/roughness: green = roughness, blue = metal). Level 0 is full size (2048 here).
- `MK3DMesh>>uvs` / `texture`, copied by `translatedBy:` / `scaledBy:`. `MKObjLoader` reads `vt` and `f v/vt`.
- Scene key `texture` (prefix, relative to the spec), `textureLevels` (default 6).
- `MK3DRasterizer>>fillRowsTex:`: perspective-correct u,v (u/z and v/z interpolate linearly on screen), bilinear lookup
  in one mip level per triangle (level from texel area / screen area, nearest level, no trilinear blend), colour =
  texture * diffuse + specular. Metal lowers the diffuse part, tints and brightens the highlight and gets a soft
  studio term that follows the diffuse light (there is no environment map); roughness dims the highlight.
  Lighting stays per vertex (Gouraud), the texture is per pixel.
- `scripts/mesh_edit.py`: UVs survive weld / components / remove / move / decimate; the clustering key includes a UV
  cell so seams stay split; the mip PNGs are written next to the OBJ.

## Limits
- Gouraud light: a sharp specular highlight is smeared across big triangles; metal looks plastic-silver, not chrome.
- Metal "environment" is a constant plus diffuse, not a reflection. Not physically based.
- UV-seam artefacts remain where decimation averages UVs near island borders (white speckle on edges).
- Edge-collapse decimation preserving UV seams is NOT implemented (vertex clustering only).
- Nearest mip level per triangle: possible level pops in motion (not measured).
- Untested: tiling UVs outside [0,1) other than by wrap, non-square textures, alpha textures.
