#!/usr/bin/env python3
"""Minimal glTF 2.0 -> Wavefront OBJ converter (standard library only).

Reads POSITION and indices from a .gltf + external .bin, applies each node's
transform, writes one OBJ object per (mesh, material) with usemtl lines.
No textures, no normals (the renderer computes face normals), no morph targets.
"""
import json, struct, sys, math

CT = {5120:('b',1),5121:('B',1),5122:('h',2),5123:('H',2),5125:('I',4),5126:('f',4)}
NC = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}

def read_accessor(d, buf, idx):
    acc = d['accessors'][idx]
    bv = d['bufferViews'][acc['bufferView']]
    fmt, size = CT[acc['componentType']]
    n = NC[acc['type']]
    off = bv.get('byteOffset', 0) + acc.get('byteOffset', 0)
    stride = bv.get('byteStride') or size * n
    out = []
    for i in range(acc['count']):
        base = off + i * stride
        vals = struct.unpack_from('<' + fmt * n, buf, base)
        out.append(vals if n > 1 else vals[0])
    return out

def mat_from_node(node):
    if 'matrix' in node:
        m = node['matrix']  # column-major
        return [[m[0], m[4], m[8], m[12]],
                [m[1], m[5], m[9], m[13]],
                [m[2], m[6], m[10], m[14]],
                [0, 0, 0, 1]]
    t = node.get('translation', [0, 0, 0])
    q = node.get('rotation', [0, 0, 0, 1])
    s = node.get('scale', [1, 1, 1])
    x, y, z, w = q
    R = [[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)],
         [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)],
         [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]]
    return [[R[0][0]*s[0], R[0][1]*s[1], R[0][2]*s[2], t[0]],
            [R[1][0]*s[0], R[1][1]*s[1], R[1][2]*s[2], t[1]],
            [R[2][0]*s[0], R[2][1]*s[1], R[2][2]*s[2], t[2]],
            [0, 0, 0, 1]]

def mul(a, b):
    return [[sum(a[i][k]*b[k][j] for k in range(4)) for j in range(4)] for i in range(4)]

def apply(m, v):
    x = m[0][0]*v[0] + m[0][1]*v[1] + m[0][2]*v[2] + m[0][3]
    y = m[1][0]*v[0] + m[1][1]*v[1] + m[1][2]*v[2] + m[1][3]
    z = m[2][0]*v[0] + m[2][1]*v[1] + m[2][2]*v[2] + m[2][3]
    return (x, y, z)

def main(gltf_path, bin_path, obj_path):
    d = json.load(open(gltf_path))
    buf = open(bin_path, 'rb').read()
    mats = [m.get('name', 'mat%d' % i) for i, m in enumerate(d.get('materials', []))]
    verts, objs = [], []
    for node in d.get('nodes', []):
        if 'mesh' not in node:
            continue
        m = mat_from_node(node)
        mesh = d['meshes'][node['mesh']]
        for prim in mesh['primitives']:
            pos = read_accessor(d, buf, prim['attributes']['POSITION'])
            idx = read_accessor(d, buf, prim['indices']) if 'indices' in prim else list(range(len(pos)))
            base = len(verts)
            for p in pos:
                verts.append(apply(m, p))
            mat = mats[prim['material']] if 'material' in prim else 'default'
            objs.append((mesh.get('name', 'mesh'), mat, [i + base + 1 for i in idx]))
    with open(obj_path, 'w') as f:
        f.write('# converted from glTF by scripts/gltf2obj.py\n')
        for v in verts:
            f.write('v %.6f %.6f %.6f\n' % v)
        last = None
        for name, mat, idx in objs:
            if (name, mat) != last:
                f.write('o %s_%s\nusemtl %s\n' % (name, mat, mat))
                last = (name, mat)
            for i in range(0, len(idx) - 2, 3):
                f.write('f %d %d %d\n' % (idx[i], idx[i+1], idx[i+2]))
    tris = sum(len(o[2]) // 3 for o in objs)
    print('vertices', len(verts), 'triangles', tris, 'objects', len(objs))
    print('materials', sorted(set(o[1] for o in objs)))

if __name__ == '__main__':
    main(*sys.argv[1:4])
