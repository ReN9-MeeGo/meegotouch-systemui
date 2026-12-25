#!/usr/bin/env python3
"""Where the original keeps each of our units, from the names it exports.
Usage: unitorder.py ORIG build/<target>/*.o"""
import subprocess, sys

T = lambda a: subprocess.run(a, capture_output=True, text=True).stdout.splitlines()
dyn = {p[2]: int(p[0], 16) for p in (l.split() for l in T(['nm', '-D', '--defined-only', sys.argv[1]])) if p[1] in 'Tt'}
res = []
for o in sys.argv[2:]:
    ad = sorted(dyn[p[2]] for p in (l.split() for l in T(['nm', '--defined-only', o])) if p[1] == 'T' and p[2] in dyn)
    res.append((ad[0] if ad else 0, ad[-1] if ad else 0, len(ad), o.split('/')[-1][:-2]))
for a, b, n, u in sorted(res):
    print('%8x %8x %3d %s' % (a, b, n, u))
