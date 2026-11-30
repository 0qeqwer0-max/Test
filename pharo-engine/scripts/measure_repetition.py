#!/usr/bin/env python3
"""Counts the repetition in the repo's video authoring scripts.
Scope: every .st file outside src/ that writes video content: examples/*.st, examples/erd/*.st (data models),
gallery/mk_gallery.st. Engine code (src/) and the ported contrib/MKCharC.st are NOT counted: they are not authoring.
usage: python3 scripts/measure_repetition.py   (from the repo root). Plain regex counts, not a parse."""
import re, glob

PATTERNS = [
 ('lines', None),
 ('timeline created (MKTimeline new)', r'MKTimeline new'),
 ('scene length typed (sceneSeconds: N)', r'sceneSeconds:\s*[0-9.]+'),
 ('scene added (scenes add:)', r'scenes\s+add:'),
 ('timeline adds (tl add:)', r'\btl2?\s+add:'),
 ('fade-in calls (fade: .. tl: .. from:)', r'fade:\s*\S+\s+tl:'),
 ('title/caption helpers (titleBlock value:, lab value:, titleOn value:, ...)', r'(titleBlock value:|titleOn value:|lab value:|title value:|label:\s*[^\n]*size:)'),
 ('shape calls (MKMob / mob constructors, arText:, text:, mono:, codeBlock:)', r'\b(?:M|MKMob)\s+(?:arText:|text:|mono:|codeBlock:|circle:|arrow:|box:)'),
 ('code tour calls (MKCodeTour: tour step:/panel:/squiggle:/typeAt:)', r'\btour\s+(?:step:|panel:|squiggle:|typeAt:|cursorTo:|finish)|MKCodeTour'),
 ('diagram builder calls (MKDiagrams flow:/erd:)', r'MKDiagrams|\bD\s+(?:flow:|erd:)'),
 ('class look-ups (Smalltalk [globals] at: #MK..)', r'Smalltalk (?:globals )?at: #MK\w+'),
 ('literal coordinates (N @ N)', r'\b[0-9]{2,4}\s*@\s*[0-9]{2,4}\b'),
 ('typed start/gap/from/at numbers', r'(?:start|gap|from|at):\s*[0-9]+\.?[0-9]*'),
 ('repo/env preamble (OSEnvironment)', r'OSEnvironment'),
 ('error wrapper (on: Error do:)', r'on: Error do:'),
 ('render call (MKNRenderTool)', r'MKNRenderTool'),
 ('Arabic strings (arText: / Arabic literals)', r'arText:'),
]

files = sorted(glob.glob('examples/*.st')) + sorted(glob.glob('examples/erd/*.st')) + ['gallery/mk_gallery.st']
files = [f for f in files if 'diag_pipeline' not in f]
tot = {n: 0 for n, _ in PATTERNS}
rows = []
for f in files:
    s = open(f, encoding='utf-8').read()
    r = {}
    for n, p in PATTERNS:
        r[n] = s.count('\n') + 1 if p is None else len(re.findall(p, s))
        tot[n] += r[n]
    rows.append((f, r))
print('%-46s' % 'pattern' + ''.join('%9s' % f.split('/')[-1][:8] for f, _ in rows) + '     total')
for n, _ in PATTERNS:
    print('%-46s' % n[:46] + ''.join('%9d' % r[n] for _, r in rows) + '%10d' % tot[n])
g = open('gallery/mk_gallery.st', encoding='utf-8').read()
print('\ngallery sections:', len(re.findall(r'^sections at: ', g, re.M)), ' titleBlock calls:', len(re.findall(r'titleBlock value:', g)))
scripts = [f for f in files if 'erd/' not in f]
print('authoring scripts:', len(scripts), ' lines in them:', sum(open(f).read().count('\n') + 1 for f in scripts))
print('T-SQL review script: examples/tsql_review.st', open('examples/tsql_review.st').read().count('\n') + 1, 'lines')
