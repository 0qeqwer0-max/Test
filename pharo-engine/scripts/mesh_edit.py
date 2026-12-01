#!/usr/bin/env python3
"""General mesh editing for imported meshes (numpy + scipy + Pillow only, no network).

A Mesh holds positions P (n,3), per-vertex colour C (n,3 0..1), faces F (m,3) and a part label per face.
Tools: weld, connected components, select by plane / box / component, remove, split into named parts,
transform a part, recolour (flat or tint), vertex-cluster decimation, OBJ export with vertex colours
and one 'g' group per part (the engine's MKObjLoader reads 'v x y z r g b' and 'g').

Recipe (JSON list of steps) run by:  mesh_edit.py in.glb out.obj recipe.json
Steps: {"op":"weld"} {"op":"components"} {"op":"label","select":SEL,"name":N} {"op":"remove","select":SEL}
       {"op":"tint","select":SEL,"rgb":[r,g,b],"mix":0.5} {"op":"move","select":SEL,"by":[x,y,z]} {"op":"rotate","select":SEL,"axis":"y","degrees":90}
       {"op":"decimate","select":SEL,"target":N}
SEL: {"component":k} | {"largest":k} | {"plane":[nx,ny,nz,d],"side":"pos|neg"} | {"box":[x0,y0,z0,x1,y1,z1]}
     | {"label":name} | {"not":SEL} | {"all":[SEL,...]} | {"any":[SEL,...]}
Selections work on faces; plane/box use the face centroid.
"""
import sys, json
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from glb_load import load_glb

def group_median(inv, n, X):
    """per-group median of the rows of X (groups 0..n-1): picks the middle value per channel, so colours from
    different texture islands that meet at a seam are not blended into mud"""
    out = np.zeros((n, X.shape[1]))
    cnt = np.bincount(inv, minlength=n)
    start = np.concatenate([[0], np.cumsum(cnt)[:-1]])
    for k in range(X.shape[1]):
        o = np.lexsort((X[:, k], inv))
        out[:, k] = X[o, k][start + (cnt - 1) // 2]
    return out

class Mesh:
    def __init__(self, P, C, F, lab=None):
        self.P, self.C, self.F = P, C, F
        self.lab = lab if lab is not None else np.array(['part'] * len(F), dtype=object)
        self.comp = None

    @staticmethod
    def from_glb(path):
        pos, uv, idx, img = load_glb(path)
        tex = np.asarray(img, dtype=np.float64) / 255.0
        h, w, _ = tex.shape
        x = np.clip((uv[:, 0] * (w - 1)).round().astype(int), 0, w - 1)
        y = np.clip((uv[:, 1] * (h - 1)).round().astype(int), 0, h - 1)  # glTF v runs top down
        return Mesh(pos, tex[y, x], idx)

    def weld(self, digits=6):
        key = np.round(self.P, digits)
        _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
        inv = inv.ravel()
        cnt = np.bincount(inv)
        C = group_median(inv, len(first), self.C)
        F = inv[self.F]
        keep = (F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])
        self.P, self.C, self.F, self.lab = self.P[first], C, F[keep], self.lab[keep]
        self.comp = None
        return self

    def components(self):
        n = len(self.P); F = self.F
        r = np.concatenate([F[:, 0], F[:, 1]]); c = np.concatenate([F[:, 1], F[:, 2]])
        k, lab = connected_components(coo_matrix((np.ones(len(r)), (r, c)), shape=(n, n)), directed=False)
        fc = lab[F[:, 0]]
        order = np.argsort(-np.bincount(fc, minlength=k))   # component 0 = largest
        rank = np.empty(k, dtype=int); rank[order] = np.arange(k)
        self.comp = rank[fc]
        return self.comp

    def centroids(self): return self.P[self.F].mean(axis=1)

    def select(self, s):
        m = len(self.F)
        if 'component' in s:
            if self.comp is None: self.components()
            return self.comp == s['component']
        if 'largest' in s:
            if self.comp is None: self.components()
            return self.comp < s['largest']
        if 'plane' in s:
            nx, ny, nz, d = s['plane']
            v = self.centroids() @ np.array([nx, ny, nz]) - d
            return v >= 0 if s.get('side', 'pos') == 'pos' else v < 0
        if 'box' in s:
            b = s['box']; c = self.centroids()
            return np.all((c >= b[:3]) & (c <= b[3:]), axis=1)
        if 'label' in s: return self.lab == s['label']
        if 'not' in s: return ~self.select(s['not'])
        if 'all' in s: return np.logical_and.reduce([self.select(x) for x in s['all']])
        if 'any' in s: return np.logical_or.reduce([self.select(x) for x in s['any']])
        raise ValueError('bad selector %r' % (s,))

    def label(self, sel, name): self.lab[sel] = name; return self

    def remove(self, sel):
        keep = ~sel
        self.F, self.lab = self.F[keep], self.lab[keep]
        self.comp = None if self.comp is None else self.comp[keep]
        return self.compact()

    def rotate(self, sel, axis, degrees, about=None):
        """rotates the vertices of the selected faces about an axis through 'about' (default: their centre);
        selecting everything bakes a new orientation into the mesh"""
        v = np.unique(self.F[sel]); c = self.P[v].mean(0) if about is None else np.array(about)
        a = np.radians(degrees); i, j = {'x': (1, 2), 'y': (2, 0), 'z': (0, 1)}[axis]
        R = np.eye(3); R[i, i] = R[j, j] = np.cos(a); R[i, j] = -np.sin(a); R[j, i] = np.sin(a)
        self.P[v] = (self.P[v] - c) @ R.T + c
        return self

    def compact(self):
        used = np.unique(self.F); remap = -np.ones(len(self.P), dtype=int); remap[used] = np.arange(len(used))
        self.P, self.C, self.F = self.P[used], self.C[used], remap[self.F]
        return self

    def tint(self, sel, rgb, mix):
        v = np.unique(self.F[sel])
        self.C[v] = self.C[v] * (1 - mix) + np.array(rgb) * mix
        return self

    def move(self, sel, by):
        """moves the vertices of the selected faces; a vertex shared with an unselected face is split first"""
        shared = np.intersect1d(np.unique(self.F[sel]), np.unique(self.F[~sel]))
        if len(shared):
            new = len(self.P) + np.arange(len(shared)); mp = np.arange(len(self.P)); mp[shared] = new
            self.P = np.vstack([self.P, self.P[shared]]); self.C = np.vstack([self.C, self.C[shared]])
            self.F[sel] = mp[self.F[sel]]
        v = np.unique(self.F[sel]); self.P[v] += np.array(by)
        return self

    def decimate(self, sel, target):
        """vertex clustering on the selected faces: pick the grid size by bisection so the face count
        lands near target. Positions and colours are averaged per cell. Thin features can collapse."""
        sub = self.F[sel]
        v = np.unique(sub); P = self.P[v]; lo, hi = P.min(0), P.max(0)
        remap_full = -np.ones(len(self.P), dtype=int); remap_full[v] = np.arange(len(v)); f = remap_full[sub]
        def run(cell):
            q = np.floor((P - lo) / cell).astype(np.int64)
            key = (q[:, 0] * 100003 + q[:, 1]) * 100003 + q[:, 2]
            u, inv = np.unique(key, return_inverse=True); inv = inv.ravel()
            g = inv[f]; ok = (g[:, 0] != g[:, 1]) & (g[:, 1] != g[:, 2]) & (g[:, 0] != g[:, 2])
            g = g[ok]
            srt = np.sort(g, axis=1); _, ui = np.unique(srt, axis=0, return_index=True)
            return inv, len(u), g[np.sort(ui)]
        a, b = (hi - lo).max() / 4000, (hi - lo).max() / 4
        best = None
        for _ in range(22):
            mid = (a * b) ** 0.5; inv, nv, g = run(mid)
            best = (mid, inv, nv, g)
            if len(g) > target: a = mid
            else: b = mid
        cell, inv, nv, g = best
        cnt = np.bincount(inv, minlength=nv)
        NP = np.stack([np.bincount(inv, weights=P[:, k], minlength=nv) / cnt for k in range(3)], 1)
        NC = group_median(inv, nv, self.C[v])
        lab = self.lab[sel][0]
        rest = ~sel
        off = len(self.P)
        self.P = np.vstack([self.P, NP]); self.C = np.vstack([self.C, NC])
        self.F = np.vstack([self.F[rest], g + off])
        self.lab = np.concatenate([self.lab[rest], np.array([lab] * len(g), dtype=object)])
        self.comp = None
        return self.compact()

    def write_obj(self, path, scale=1.0):
        with open(path, 'w') as o:
            o.write('# mesh_edit.py export, vertex colours as v x y z r g b\n')
            for p, c in zip(self.P * scale, self.C):
                o.write('v %.5f %.5f %.5f %.3f %.3f %.3f\n' % (p[0], p[1], p[2], c[0], c[1], c[2]))
            for name in dict.fromkeys(self.lab.tolist()):
                o.write('g %s\n' % name)
                for f in self.F[self.lab == name] + 1:
                    o.write('f %d %d %d\n' % tuple(f))

def run(inp, out, recipe, scale=1.0):
    m = Mesh.from_glb(inp)
    for st in recipe:
        op = st['op']
        if op == 'weld': m.weld()
        elif op == 'components': m.components()
        elif op == 'label': m.label(m.select(st['select']), st['name'])
        elif op == 'remove': m.remove(m.select(st['select']))
        elif op == 'tint': m.tint(m.select(st['select']), st['rgb'], st.get('mix', 0.5))
        elif op == 'rotate': m.rotate(m.select(st['select']), st['axis'], st['degrees'], st.get('about'))
        elif op == 'move': m.move(m.select(st['select']), st['by'])
        elif op == 'decimate': m.decimate(m.select(st['select']), st['target'])
        print(op, 'verts', len(m.P), 'faces', len(m.F), {k: int((m.lab == k).sum()) for k in dict.fromkeys(m.lab.tolist())})
    m.write_obj(out, scale)
    return m

if __name__ == '__main__':
    run(sys.argv[1], sys.argv[2], json.load(open(sys.argv[3])), float(sys.argv[4]) if len(sys.argv) > 4 else 1.0)
