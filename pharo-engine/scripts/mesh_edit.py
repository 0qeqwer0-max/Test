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
SEL: {"fplane":["x",0.8,"pos"]} (fraction of the current bounding box) | {"component":k} | {"largest":k} | {"plane":[nx,ny,nz,d],"side":"pos|neg"} | {"box":[x0,y0,z0,x1,y1,z1]}
     | {"facing":["z",0.9]} (normal component; negative = beyond) | {"disc":["z",cx,cy,rmin,rmax]} | {"label":name} | {"not":SEL} | {"all":[SEL,...]} | {"any":[SEL,...]}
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
    def __init__(self, P, C, F, lab=None, UV=None):
        self.P, self.C, self.F, self.UV = P, C, F, UV
        self.lab = lab if lab is not None else np.array(['part'] * len(F), dtype=object)
        self.comp = None

    def bake_palette(self, cells=32, cell_px=16):
        """Untextured mesh with vertex colours -> textured: every face gets one flat colour (mean of its corners,
        quantised to at most `cells` colours by median cut-free rounding), vertices are split per face and point at the
        centre of that colour's cell in a small palette image. Lets coloured and textured parts share one OBJ."""
        from PIL import Image
        fc = self.C[self.F].mean(1)
        q = np.round(fc * 63).astype(int)   # 64 levels per channel
        keys, inv = np.unique(q, axis=0, return_inverse=True)
        inv = inv.ravel()
        if len(keys) > cells:   # keep the most used colours, map the rest to the nearest kept one
            cnt = np.bincount(inv); keep = np.argsort(-cnt)[:cells]
            d = ((keys[:, None, :] - keys[keep][None]) ** 2).sum(2)
            remap = keep[d.argmin(1)]; inv = remap[inv]; keep_sorted = np.unique(inv)
            idxmap = {k: i for i, k in enumerate(keep_sorted)}; inv = np.array([idxmap[k] for k in inv]); keys = keys[keep_sorted]
        img = np.zeros((16, cells * cell_px, 3), np.uint8)
        for i, k in enumerate(keys): img[:, i * cell_px:(i + 1) * cell_px] = np.clip(k / 63.0 * 255, 0, 255)
        self.P = self.P[self.F].reshape(-1, 3); self.C = np.repeat(fc, 3, 0)
        self.UV = np.repeat(np.stack([(inv + 0.5) / cells, np.full(len(inv), 0.5)], 1), 3, 0)
        self.F = np.arange(len(self.P)).reshape(-1, 3)
        self.lab = self.lab
        self.base_image = Image.fromarray(img); self.mr_image = None
        self.comp = None
        return self

    @staticmethod
    def from_glb(path):
        pos, uv, idx, img = load_glb(path)
        if img is None:   # untextured GLB: flat material colour, tint it with the colour tools
            m = Mesh(pos, np.tile(np.array(load_glb.factor, float), (len(pos), 1)), idx, None, None)
            m.base_image, m.mr_image = None, None
            return m
        tex = np.asarray(img, dtype=np.float64) / 255.0
        h, w, _ = tex.shape
        x = np.clip((uv[:, 0] * (w - 1)).round().astype(int), 0, w - 1)
        y = np.clip((uv[:, 1] * (h - 1)).round().astype(int), 0, h - 1)  # glTF v runs top down
        m = Mesh(pos, tex[y, x], idx, None, uv)
        m.base_image, m.mr_image = img, load_glb.mr
        return m

    def weld(self, digits=6):
        key = np.round(self.P, digits)
        if self.UV is not None: key = np.hstack([key, np.round(self.UV, 5)])   # seams stay split
        _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
        inv = inv.ravel()
        cnt = np.bincount(inv)
        C = group_median(inv, len(first), self.C)
        F = inv[self.F]
        keep = (F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])
        self.P, self.C, self.F, self.lab = self.P[first], C, F[keep], self.lab[keep]
        if self.UV is not None: self.UV = self.UV[first]
        self.comp = None
        return self

    def components(self):
        _, pid = np.unique(np.round(self.P, 6), axis=0, return_inverse=True)   # seams do not split components
        pid = pid.ravel(); n = pid.max() + 1; F = pid[self.F]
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
        if 'fplane' in s:   # [axis, fraction of the current bounding box, 'pos'|'neg']: faces beyond that fraction
            ax = 'xyz'.index(s['fplane'][0]); lo, hi = self.bounds()
            v = self.centroids()[:, ax] - (lo[ax] + s['fplane'][1] * (hi[ax] - lo[ax]))
            return v >= 0 if s['fplane'][2] == 'pos' else v < 0
        if 'box' in s:
            b = s['box']; c = self.centroids()
            return np.all((c >= b[:3]) & (c <= b[3:]), axis=1)
        if 'facing' in s:   # [axis, threshold]: face normal component along the axis > threshold (negative threshold: < it)
            ax = 'xyz'.index(s['facing'][0]); t = s['facing'][1]; P = self.P[self.F]
            n = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12
            return n[:, ax] > t if t >= 0 else n[:, ax] < t
        if 'disc' in s:   # [axis, c1, c2, rmin, rmax]: centroid distance from an axis-parallel line, in the two other axes
            ax = 'xyz'.index(s['disc'][0]); o = [i for i in range(3) if i != ax]; c = self.centroids()
            r = np.hypot(c[:, o[0]] - s['disc'][1], c[:, o[1]] - s['disc'][2])
            return (r >= s['disc'][3]) & (r <= s['disc'][4])
        if 'label' in s: return self.lab == s['label']
        if 'not' in s: return ~self.select(s['not'])
        if 'all' in s: return np.logical_and.reduce([self.select(x) for x in s['all']])
        if 'any' in s: return np.logical_or.reduce([self.select(x) for x in s['any']])
        raise ValueError('bad selector %r' % (s,))

    def subdivide(self, sel, times=1):
        """split every selected face into 4 by edge midpoints, `times` rounds (labels, colours and UVs carry over).
        Gives later box/facing cuts a finer boundary on large flat faces. Vertices are not shared between new faces."""
        for _ in range(times):
            sel = np.asarray(sel, bool) if len(sel) == len(self.F) else sel
            keep = ~sel; F = self.F[sel]; n = len(F)
            if n == 0: return self
            idx = lambda A: A[F]
            P3 = self.P[F]; C3 = self.C[F]
            U3 = self.UV[F] if self.UV is not None else None
            def mids(A3):
                m01 = (A3[:, 0] + A3[:, 1]) / 2; m12 = (A3[:, 1] + A3[:, 2]) / 2; m20 = (A3[:, 2] + A3[:, 0]) / 2
                a, b, c = A3[:, 0], A3[:, 1], A3[:, 2]
                tri = [(a, m01, m20), (m01, b, m12), (m20, m12, c), (m01, m12, m20)]
                return np.stack([np.stack(t, 1) for t in tri], 1).reshape(-1, 3, A3.shape[2])
            nP = mids(P3).reshape(-1, 3); nC = mids(C3).reshape(-1, 3)
            nUV = mids(U3).reshape(-1, U3.shape[2]) if U3 is not None else None
            base = len(self.P)
            nF = (np.arange(len(nP)).reshape(-1, 3) + base)
            lab = np.asarray(self.lab, dtype=object)
            nlab = np.repeat(lab[sel], 4)
            self.P = np.vstack([self.P, nP]); self.C = np.vstack([self.C, nC])
            if nUV is not None: self.UV = np.vstack([self.UV, nUV])
            self.F = np.vstack([self.F[keep], nF]); self.lab = np.concatenate([lab[keep], nlab]); self.comp = None
            sel = np.concatenate([np.zeros(keep.sum(), bool), np.ones(len(nF), bool)])
        return self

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

    def drop_small(self, min_tris):
        """removes connected components with fewer than min_tris faces (floating fragments)"""
        if self.comp is None: self.components()
        cnt = np.bincount(self.comp)
        return self.remove(cnt[self.comp] < min_tris)

    def bounds(self): return self.P.min(0), self.P.max(0)

    def compact(self):
        used = np.unique(self.F); remap = -np.ones(len(self.P), dtype=int); remap[used] = np.arange(len(used))
        self.P, self.C, self.F = self.P[used], self.C[used], remap[self.F]
        if self.UV is not None: self.UV = self.UV[used]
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
            if self.UV is not None: self.UV = np.vstack([self.UV, self.UV[shared]])
            self.F[sel] = mp[self.F[sel]]
        v = np.unique(self.F[sel]); self.P[v] += np.array(by)
        return self

    def decimate(self, sel, target, uvcells=96):
        """vertex clustering on the selected faces: pick the grid size by bisection so the face count
        lands near target. Positions and colours are averaged per cell. Thin features can collapse."""
        sub = self.F[sel]
        v = np.unique(sub); P = self.P[v]; lo, hi = P.min(0), P.max(0)
        remap_full = -np.ones(len(self.P), dtype=int); remap_full[v] = np.arange(len(v)); f = remap_full[sub]
        UVs = None if self.UV is None else self.UV[v]
        def run(cell):
            q = np.floor((P - lo) / cell).astype(np.int64)
            key = (q[:, 0] * 100003 + q[:, 1]) * 100003 + q[:, 2]
            if UVs is not None:   # UV seams survive: vertices in one cell merge only when their UVs are close too
                qu = np.floor(UVs * uvcells).astype(np.int64)
                key = (key * 1009 + qu[:, 0]) * 1009 + qu[:, 1]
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
        NUV = None if UVs is None else np.stack([np.bincount(inv, weights=UVs[:, k], minlength=nv) / cnt for k in range(2)], 1)
        lab = self.lab[sel][0]
        rest = ~sel
        off = len(self.P)
        self.P = np.vstack([self.P, NP]); self.C = np.vstack([self.C, NC])
        if NUV is not None: self.UV = np.vstack([self.UV, NUV])
        self.F = np.vstack([self.F[rest], g + off])
        self.lab = np.concatenate([self.lab[rest], np.array([lab] * len(g), dtype=object)])
        self.comp = None
        return self.compact()

    def write_obj(self, path, scale=1.0):
        with open(path, 'w') as o:
            o.write('# mesh_edit.py export, vertex colours as v x y z r g b\n')
            for p, c in zip(self.P * scale, self.C):
                o.write('v %.5f %.5f %.5f %.3f %.3f %.3f\n' % (p[0], p[1], p[2], c[0], c[1], c[2]))
            if self.UV is not None:
                for t in self.UV: o.write('vt %.5f %.5f\n' % (t[0], t[1]))
            for name in dict.fromkeys(self.lab.tolist()):
                o.write('g %s\n' % name)
                for f in self.F[self.lab == name] + 1:
                    if self.UV is not None: o.write('f %d/%d %d/%d %d/%d\n' % (f[0], f[0], f[1], f[1], f[2], f[2]))
                    else: o.write('f %d %d %d\n' % tuple(f))

def write_mips(img, prefix, levels=6):
    """box-filtered mip chain as PNGs prefix_0.png (full size) ... prefix_{levels-1}.png"""
    from PIL import Image
    for L in range(levels):
        img.save('%s_%d.png' % (prefix, L))
        img = img.resize((max(1, img.width // 2), max(1, img.height // 2)), Image.BOX)

def run_steps(m, recipe):
    for st in recipe:
        op = st['op']
        if op == 'weld': m.weld()
        elif op == 'components': m.components()
        elif op == 'label': m.label(m.select(st['select']), st['name'])
        elif op == 'subdivide': m.subdivide(m.select(st['select']), st.get('times', 1))
        elif op == 'remove': m.remove(m.select(st['select']))
        elif op == 'tint': m.tint(m.select(st['select']), st['rgb'], st.get('mix', 0.5))
        elif op == 'rotate': m.rotate(m.select(st['select']), st['axis'], st['degrees'], st.get('about'))
        elif op == 'drop_small': m.drop_small(st['min_tris'])
        elif op == 'move': m.move(m.select(st['select']), st['by'])
        elif op == 'decimate': m.decimate(m.select(st['select']), st['target'])
        print(op, 'verts', len(m.P), 'faces', len(m.F), {k: int((m.lab == k).sum()) for k in dict.fromkeys(m.lab.tolist())})

def run(inp, out, recipe, scale=1.0):
    m = Mesh.from_glb(inp)
    run_steps(m, recipe)
    m.write_obj(out, scale)
    if m.UV is not None:
        base = out[:-4]
        write_mips(m.base_image, base + '_bc')
        if m.mr_image is not None: write_mips(m.mr_image, base + '_mr')
    return m

if __name__ == '__main__':
    run(sys.argv[1], sys.argv[2], json.load(open(sys.argv[3])), float(sys.argv[4]) if len(sys.argv) > 4 else 1.0)
