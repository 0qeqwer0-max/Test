#!/usr/bin/env python3
"""Load a single-primitive GLB (numpy, Pillow): positions, uvs, indices, base colour texture.
Used by mesh_edit.py. No network, no third-party code beyond numpy/scipy/Pillow."""
import json, struct, io
import numpy as np
from PIL import Image

def load_glb(path):
    b = open(path, 'rb').read()
    jl, = struct.unpack('<I', b[12:16])
    j = json.loads(b[20:20 + jl])
    off = 20 + jl + 8
    bin_ = b[off:]
    def acc(i):
        a = j['accessors'][i]; bv = j['bufferViews'][a['bufferView']]
        dt = {5125: '<u4', 5126: '<f4', 5123: '<u2'}[a['componentType']]
        n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3}[a['type']]
        o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        return np.frombuffer(bin_, dtype=dt, count=a['count'] * n, offset=o).reshape(-1, n)
    p = j['meshes'][0]['primitives'][0]
    pos = acc(p['attributes']['POSITION']).astype(np.float64)
    uv = acc(p['attributes']['TEXCOORD_0']).astype(np.float64)
    idx = acc(p['indices']).reshape(-1, 3).astype(np.int64)
    m = j['materials'][p['material']]['pbrMetallicRoughness']
    ti = m['baseColorTexture']['index']
    t = j['textures'][ti]
    src = t.get('source', t.get('extensions', {}).get('EXT_texture_webp', {}).get('source'))
    bv = j['bufferViews'][j['images'][src]['bufferView']]
    img = Image.open(io.BytesIO(bin_[bv.get('byteOffset', 0):bv.get('byteOffset', 0) + bv['byteLength']])).convert('RGB')
    return pos, uv, idx, img
