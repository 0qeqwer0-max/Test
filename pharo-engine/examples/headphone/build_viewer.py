#!/usr/bin/env python3
"""Builds examples/headphone/viewer.html from viewer_template.html and mesh.json.

The template is a complete WebGL2 page with one placeholder, __MESH__; this script puts the exported
mesh into it. No network access, no libraries, nothing fetched at run time: the page is one file that
opens from disk.

    python3 examples/headphone/build_viewer.py            # -> examples/headphone/viewer.html
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TEMPLATE = os.path.join(HERE, 'viewer_template.html')
MESH = os.path.join(HERE, 'mesh.json')
OUT = os.path.join(HERE, 'viewer.html')


def main():
    template = open(TEMPLATE, encoding='utf-8').read()
    mesh_text = open(MESH, encoding='utf-8').read().strip()
    mesh = json.loads(mesh_text)          # fail loudly here rather than in the browser
    if template.count('__MESH__') != 1:
        sys.exit('viewer_template.html must contain exactly one __MESH__ placeholder')
    parts = mesh['parts']
    tris = sum(p['in'] for p in parts) // 3
    verts = len(mesh['pos']) // 3
    html = template.replace('__MESH__', mesh_text)
    with open(OUT, 'w', encoding='utf-8') as f:
        f.write(html)
    print('%s: %d bytes, %d parts, %d vertices, %d triangles'
          % (os.path.relpath(OUT), len(html.encode('utf-8')), len(parts), verts, tris))


if __name__ == '__main__':
    main()
