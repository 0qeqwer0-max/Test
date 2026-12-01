#!/usr/bin/env python3
"""Scene assembly: several textured meshes (GLB, each with its own texture) merged into one OBJ with one
group per part, ready for the engine's scene3D (obj + per-part texture + explode vectors).

    assemble.py recipe.json OUT_PREFIX      writes OUT_PREFIX.obj, OUT_PREFIX_<part>_{bc,mr}_L.png,
                                            OUT_PREFIX_scene.json (a scene3D dictionary to paste in a spec)

Recipe:
{ "host": {"glb": "body.glb", "steps": [mesh_edit steps], "rotate": [{"axis":"y","degrees":90}], "decimate": 60000},
  "parts": [ {"name": "sensor", "glb": "sensor.glb", "steps": [...], "rotate": [...], "decimate": 8000,
              "place": PLACE, "explode": [0, 0, 1]} ... ],
  "cutaway": [ {"axis": "z", "frac": 0.55, "keep": "neg"} ],
  "scale": 260, "explode_amount": 0.8 }

Every part is normalised first: welded, floating fragments dropped (components under 1% of its faces),
rotated, moved so the centre of its bounding box is the origin. Then PLACE (host bounding box lo..hi, fractions
0..1 along x, y, z):
  {"fit": [fx0,fy0,fz0, fx1,fy1,fz1], "margin": 0.9, "stretch": false}   uniformly scaled to fit the region and
        centred in it (a region inside the body puts the part inside)
  {"anchor": [fx,fy,fz], "size": 0.3}    centre at that point, longest side = size * host's longest side
  {"beside": "+x", "gap": 0.1, "size": 0.4, "align": [fy,fz]}   next to the host on that side
"explode" is a direction (any length); the scene gets it times explode_amount * the model size.
"cutaway": removes host faces beyond a plane (centroid beyond frac of the host box along axis; keep neg/pos
side) so the parts inside show. The shell is only cut open if it really has an inside: a fused solid cannot.
"""
import sys, json, os
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mesh_edit import Mesh, run_steps, write_mips

def load(spec, base):
    m = Mesh.from_glb(os.path.join(base, spec['glb']))
    m.weld()
    m.components()
    n = len(m.F)
    m.drop_small(max(int(0.01 * n), 8))
    for st in spec.get('steps', []): run_steps(m, [st])
    for r in spec.get('rotate', []):
        m.rotate(np.ones(len(m.F), bool), r['axis'], r['degrees'], about=[0, 0, 0])
    if 'decimate' in spec:
        m.decimate(np.ones(len(m.F), bool), spec['decimate'])
    if m.UV is None: m.bake_palette()   # untextured part: tinted vertex colours become a palette texture
    return m

def proc_tex(kind, rgb, n=512, seed=1):
    """tileable procedural base colour (and metal/rough) image: 'leather' pebble grain, 'steel' brushed streaks,
    'flat'. Returns (base PIL image, mr PIL image). Pure numpy/scipy."""
    from scipy.ndimage import gaussian_filter
    from PIL import Image
    rng = np.random.default_rng(seed); rgb = np.array(rgb, float)
    def norm(a): return (a - a.min()) / max(a.max() - a.min(), 1e-9)
    if kind == 'leather':
        g = norm(gaussian_filter(rng.random((n, n)), 2.2, mode='wrap')); f = norm(gaussian_filter(rng.random((n, n)), 0.8, mode='wrap'))
        k = 0.45 + 0.9 * g ** 1.5 + 0.25 * f; met, rough = 0.0, 0.75
    elif kind == 'steel':
        g = norm(gaussian_filter(rng.random((n, n)), (0.7, 14), mode='wrap')); f = norm(gaussian_filter(rng.random((n, n)), 0.7, mode='wrap'))
        k = 0.88 + 0.22 * g + 0.08 * f; met, rough = 0.85, 0.42
    elif kind == 'brass':
        g = norm(gaussian_filter(rng.random((n, n)), (10, 0.6), mode='wrap')); k = 0.85 + 0.3 * g; met, rough = 0.8, 0.45
    elif kind == 'glass':
        k = np.ones((n, n)); met, rough = 0.9, 0.08
    elif kind == 'matte':
        k = np.ones((n, n)); met, rough = 0.0, 1.0
    else:
        k = np.ones((n, n)); met, rough = 0.0, 0.3
    img = np.clip(k[:, :, None] * rgb[None, None, :], 0, 1)
    mr = np.zeros((n, n, 3)); mr[:, :, 1] = rough; mr[:, :, 2] = met
    return Image.fromarray((img * 255).astype(np.uint8)), Image.fromarray((mr * 255).astype(np.uint8))

def planar_uv(m, k):
    """unshare vertices and give every face a planar UV along the dominant axis of its normal, k tiles per model unit"""
    Pf = m.P[m.F]; n = np.cross(Pf[:, 1] - Pf[:, 0], Pf[:, 2] - Pf[:, 0]); ax = np.abs(n).argmax(1)
    pairs = np.array([[1, 2], [0, 2], [0, 1]])[ax]
    uv = np.take_along_axis(Pf, pairs[:, None, :].repeat(3, 1), 2) * k
    m.P = Pf.reshape(-1, 3); m.C = np.repeat(m.C[m.F].mean(1), 3, 0); m.UV = uv.reshape(-1, 2)
    m.lab = np.asarray(m.lab); m.F = np.arange(len(m.P)).reshape(-1, 3); m.comp = None

def add_liner(m, spec):
    """an inner copy of the shell, pushed inward along the vertex normals and turned inside out, labelled
    spec['label']: where outer faces are removed later (steps_after) the opening shows a cavity wall, not the background"""
    inset = spec.get('inset', 0.02)
    Pf = m.P[m.F]; fn = np.cross(Pf[:, 1] - Pf[:, 0], Pf[:, 2] - Pf[:, 0])
    vn = np.zeros_like(m.P)
    for k in range(3): np.add.at(vn, m.F[:, k], fn)
    vn /= np.linalg.norm(vn, axis=1)[:, None] + 1e-12
    n0 = len(m.P)
    m.P = np.vstack([m.P, m.P - inset * vn]); m.C = np.vstack([m.C, m.C])
    m.F = np.vstack([m.F, (m.F if spec.get('noflip') else m.F[:, ::-1]) + n0])
    if m.UV is not None: m.UV = np.vstack([m.UV, m.UV])
    m.lab = np.concatenate([np.asarray(m.lab, dtype=object), np.array([spec.get('label', 'interior')] * (len(m.F) - len(m.lab)), dtype=object)])
    m.comp = None

def add_cyl(m, pn):
    """an inward-facing cylinder wall along axis (panel key 'axis'), centre c=[a,b] on the other axes, radius r, from lo to hi"""
    ax = 'xyz'.index(pn['axis']); u, v = [i for i in range(3) if i != ax]; n = pn.get('n', 64); k = pn.get('rings', 24)
    P = []
    for j in range(k + 1):
        z = pn['lo'] + (pn['hi'] - pn['lo']) * j / k
        for i in range(n):
            a = 2 * np.pi * i / n; q = np.zeros(3); q[ax] = z; q[u] = pn['c'][0] + pn['r'] * np.cos(a); q[v] = pn['c'][1] + pn['r'] * np.sin(a); P.append(q)
    F = []
    for j in range(k):
        for i in range(n):
            i2 = (i + 1) % n; a, b, c, d = j * n + i, j * n + i2, (j + 1) * n + i2, (j + 1) * n + i
            F += [(a, c, b), (a, d, c)]
    F = np.array(F); P = np.array(P)
    nrm = np.cross(P[F[0, 1]] - P[F[0, 0]], P[F[0, 2]] - P[F[0, 0]]); mid = P[F[0]].mean(0).copy(); mid[ax] = 0; cen = np.zeros(3); cen[u] = pn['c'][0]; cen[v] = pn['c'][1]
    if np.dot(nrm, mid - cen) > 0: F = F[:, ::-1]
    n0 = len(m.P); m.P = np.vstack([m.P, P]); m.C = np.vstack([m.C, np.tile(m.C.mean(0), (len(P), 1))]); m.F = np.vstack([m.F, F + n0])
    if m.UV is not None: m.UV = np.vstack([m.UV, np.zeros((len(P), 2))])
    m.lab = np.concatenate([np.asarray(m.lab, dtype=object), np.array([pn.get('label', 'interior')] * len(F), dtype=object)])
    m.comp = None

def add_panels(m, panels):
    """flat inward-facing quads (host option 'panels'): {axis:'x|y|z', at: v, lo:[a,b], hi:[a,b], facing:+1|-1, label}.
    lo/hi are the ranges along the other two axes in order. A real flat wall has no grazing-angle cracks like a shell copy."""
    for pn in panels:
        if pn.get('shape') == 'cyl': add_cyl(m, pn); continue
        ax = 'xyz'.index(pn['axis']); u, v = [i for i in range(3) if i != ax]; sg = pn.get('facing', 1)
        P = []
        for a, b in ((pn['lo'][0], pn['lo'][1]), (pn['hi'][0], pn['lo'][1]), (pn['hi'][0], pn['hi'][1]), (pn['lo'][0], pn['hi'][1])):
            q = np.zeros(3); q[ax] = pn['at']; q[u] = a; q[v] = b; P.append(q)
        F = np.array([(0, 1, 2), (0, 2, 3)])
        nrm = np.cross(P[1] - P[0], P[2] - P[0])[ax]
        if nrm * sg < 0: F = F[:, ::-1]
        n0 = len(m.P); m.P = np.vstack([m.P, np.array(P)]); m.C = np.vstack([m.C, np.tile(m.C.mean(0), (4, 1))])
        m.F = np.vstack([m.F, F + n0])
        if m.UV is not None: m.UV = np.vstack([m.UV, np.zeros((4, 2))])
        m.lab = np.concatenate([np.asarray(m.lab, dtype=object), np.array([pn.get('label', 'interior')] * 2, dtype=object)])
    m.comp = None

def box_mesh(a, b, w, colour):
    """a thin square bar from point a to point b (width w) as a Mesh, outward CCW faces"""
    a = np.array(a, float); b = np.array(b, float); d = b - a; L = np.linalg.norm(d); d /= max(L, 1e-9)
    t = np.array([0, 1.0, 0]) if abs(d[1]) < 0.9 else np.array([1.0, 0, 0])
    u = np.cross(d, t); u /= np.linalg.norm(u); v = np.cross(d, u)
    P = []
    for e in (a, b):
        for su, sv in ((-1, -1), (1, -1), (1, 1), (-1, 1)): P.append(e + w * (su * u + sv * v))
    F = [(0, 2, 1), (0, 3, 2), (4, 5, 6), (4, 6, 7)]
    for i in range(4):
        j = (i + 1) % 4; F += [(i, j, 4 + j), (i, 4 + j, 4 + i)]
    m = Mesh(np.array(P), np.tile(np.array(colour, float), (8, 1)), np.array(F), np.array(['guides'] * len(F), dtype=object), None)
    return m

def centre(m):
    lo, hi = m.bounds(); m.P -= (lo + hi) / 2
    return m

def screw_mesh(at, axis, r, h, n=14):
    """a screw head: short cylinder with a domed-flat cap along `axis` (0,1,2, outward +), base at `at`; slot is a darker label"""
    ax = axis; u, v = [i for i in range(3) if i != ax]
    P = []; F = []
    for z in (0.0, h * 0.8, h):
        rr = r if z < h else r * 0.85
        for i in range(n):
            a = 2 * np.pi * i / n; q = np.array(at, float); q[u] += rr * np.cos(a); q[v] += rr * np.sin(a); q[ax] += z; P.append(q)
    c = np.array(at, float); c[ax] += h * 1.05; P.append(c); top = len(P) - 1
    for l in range(2):
        for i in range(n):
            j = (i + 1) % n; a, b, c2, d = l * n + i, l * n + j, (l + 1) * n + j, (l + 1) * n + i
            F += [(a, b, c2), (a, c2, d)]
    for i in range(n): F.append((2 * n + i, 2 * n + (i + 1) % n, top))
    F = np.array(F)
    # orient outward for axis: check first side face normal
    Pn = np.array(P); nrm = np.cross(Pn[F[:, 1]] - Pn[F[:, 0]], Pn[F[:, 2]] - Pn[F[:, 0]])
    cen = Pn[F].mean(1) - np.array(at, float) - np.eye(3)[ax] * h / 2
    flip = (nrm * cen).sum(1) < 0
    F[flip] = F[flip][:, ::-1]
    return Pn, F

def add_screws(host, screws):
    for sc in screws:
        P, F = screw_mesh(sc['at'], 'xyz'.index(sc.get('axis', 'z')), sc.get('r', 0.025), sc.get('h', 0.04))
        n0 = len(host.P)
        host.P = np.vstack([host.P, P]); host.C = np.vstack([host.C, np.tile([0.7, 0.7, 0.72], (len(P), 1))])
        host.F = np.vstack([host.F, F + n0])
        host.UV = np.vstack([host.UV, np.tile([0.5, 0.5], (len(P), 1))])
        host.lab = np.concatenate([np.asarray(host.lab, dtype=object), np.array(['steel'] * len(F), dtype=object)])

def scale_to(m, k): m.P *= k

def place(m, pl, hlo, hhi):
    ext = hhi - hlo
    lo, hi = m.bounds(); size = hi - lo
    at = lambda f: hlo + np.array(f) * ext
    if 'fit' in pl:
        r = pl['fit']; a, b = at(r[:3]), at(r[3:]); room = b - a
        k = (room / np.maximum(size, 1e-9)) if pl.get('stretch') else np.min(room / np.maximum(size, 1e-9))
        m.P *= k * pl.get('margin', 0.9)
        m.P += (a + b) / 2
    elif 'anchor' in pl:
        k = pl.get('size', 0.3) * ext.max() / size.max()
        m.P *= k; m.P += at(pl['anchor'])
    elif 'beside' in pl:
        ax = 'xyz'.index(pl['beside'][1]); sg = 1 if pl['beside'][0] == '+' else -1
        k = pl.get('size', 0.4) * ext.max() / size.max()
        m.P *= k
        hsize = m.bounds()[1] - m.bounds()[0]
        c = (hlo + hhi) / 2
        al = pl.get('align', [0.5, 0.5]); others = [i for i in range(3) if i != ax]
        for i, f in zip(others, al): c[i] = hlo[i] + f * ext[i]
        c[ax] = (hhi[ax] + pl.get('gap', 0.1) * ext[ax] + hsize[ax] / 2) if sg > 0 else (hlo[ax] - pl.get('gap', 0.1) * ext[ax] - hsize[ax] / 2)
        m.P += c
    else: raise ValueError('no placement rule in %r' % (pl,))

def assemble(recipe, out, base='.'):
    host = load(recipe['host'], base)
    hlo, hhi = host.bounds()
    if 'liner' in recipe['host']: add_liner(host, recipe['host']['liner'])
    for st in recipe['host'].get('steps_after', []): run_steps(host, [st])
    if 'panels' in recipe['host']: add_panels(host, recipe['host']['panels'])
    parts = []
    for ps in recipe.get('parts', []):
        m = centre(load(ps, base)); place(m, ps['place'], hlo, hhi)
        if ps.get('grow', 1) != 1: c = m.P.mean(0); m.P = c + (m.P - c) * ps['grow']   # exploded-view parts drawn larger than life
        parts.append((ps, m))
    materials = recipe['host'].get('materials')
    if materials:   # host faces carry labels (label op); each label becomes a part with its own tiled procedural texture
        planar_uv(host, recipe['host'].get('uv_scale', 4.0))
        if 'screws' in recipe['host']: add_screws(host, recipe['host']['screws'])
    # cutaway on the host only
    for c in recipe.get('cutaway', []):
        ax = 'xyz'.index(c['axis']); cut = hlo[ax] + c['frac'] * (hhi[ax] - hlo[ax])
        cen = host.centroids()[:, ax]
        host.remove(cen > cut if c.get('keep', 'neg') == 'neg' else cen < cut)
    meshes = [('host', recipe['host'].get('name', 'body'), host)] + [('part', ps['name'], m) for ps, m in parts]
    if recipe.get('guides'):
        allP = np.vstack([mm.P for _, _, mm in meshes]); amount = recipe.get('explode_amount', 0.8) * recipe.get('scale', 260)
        lo = allP.min(0); hi = allP.max(0); k = recipe.get('scale', 260) / (hi - lo).max(); bars = []
        for ps, mm in parts:
            if 'explode' not in ps: continue
            v = np.array(ps['explode'], float); v /= max(np.abs(v).max(), 1e-9)
            c = mm.P.mean(0); bars.append(box_mesh(c, c + v * amount / k, recipe.get('guide_width', 0.004), recipe.get('guide_rgb', [0.9, 0.35, 0.1])))
        off = np.cumsum([0] + [len(b.P) for b in bars[:-1]])
        g = Mesh(np.vstack([b.P for b in bars]), np.vstack([b.C for b in bars]), np.vstack([b.F + o for b, o in zip(bars, off)]), np.array(['guides'] * sum(len(b.F) for b in bars), dtype=object), None)
        g.bake_palette(); g.mr_image = None
        meshes.append(('part', 'guides', g))
    # merge into one mesh with groups
    P, UV, C, F, L = [], [], [], [], []; off = 0
    for kind, name, m in meshes:
        P.append(m.P); UV.append(m.UV); C.append(m.C); F.append(m.F + off)
        L += (list(m.lab) if (kind == 'host' and materials) else [name] * len(m.F)); off += len(m.P)
    merged = Mesh(np.vstack(P), np.vstack(C), np.vstack(F), np.array(L, dtype=object), np.vstack(UV))
    scale = recipe.get('scale', 260); amount0 = recipe.get('explode_amount', 0.8) * scale
    lo, hi = merged.P.min(0), merged.P.max(0)
    if recipe.get('guides'): scale = scale * (hi - lo).max() / (allP.max(0) - allP.min(0)).max()   # keep the engine's scale as without guides
    k = scale / (hi - lo).max()   # what the engine's fromObj will apply
    merged.write_obj(out + '.obj', 1.0)
    scene_parts = []
    if materials:
        present = set(host.lab.tolist())
        for lab, md in materials.items():
            if lab not in present: continue   # every face of it was removed
            b, mr = proc_tex(md.get('kind', 'flat'), md['rgb'], seed=md.get('seed', 1))
            prefix = '%s_%s' % (out, lab); write_mips(b, prefix + '_bc'); write_mips(mr, prefix + '_mr')
            scene_parts.append({'name': lab, 'color': [1, 1, 1], 'texture': os.path.basename(prefix)})
    for kind, name, m in meshes:
        if kind == 'host' and materials: continue
        prefix = '%s_%s' % (out, name)
        write_mips(m.base_image, prefix + '_bc')
        if m.mr_image is not None: write_mips(m.mr_image, prefix + '_mr')
        d = {'name': name, 'color': [1, 1, 1], 'texture': os.path.basename(prefix)}
        spec = next((ps for ps, mm in parts if ps['name'] == name), None)
        if spec and 'explode' in spec:
            v = np.array(spec['explode'], float); v = v / max(np.abs(v).max(), 1e-9)
            d['explode'] = [round(float(x), 4) for x in v]
        scene_parts.append(d)
    amount = amount0
    scene = {'kind': 'scene3D', 'renderer': 'depth', 'aa': 1, 'obj': os.path.basename(out) + '.obj', 'scale': scale,
             'parts': scene_parts, 'explode': [[0, 0], [1.5, 0], [3.5, round(amount, 2)], [5, round(amount, 2)]],
             'shell': [[0, 1]], 'seconds': 5}
    json.dump(scene, open(out + '_scene.json', 'w'), indent=1)
    print('assembled', {n: len(m.F) for _, n, m in meshes}, 'total faces', len(merged.F), 'model scale k=%.3f' % k)
    return scene

if __name__ == '__main__':
    r = json.load(open(sys.argv[1]))
    assemble(r, sys.argv[2], os.path.dirname(os.path.abspath(sys.argv[1])))
