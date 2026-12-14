#!/usr/bin/env python3
"""Regenerates lib/core/geo/sri_lanka_outline.dart.

Decodes Sri Lanka (ISO numeric 144) from a world-atlas TopoJSON file,
keeps the main island's ring and simplifies it with Ramer–Douglas–Peucker.

Usage (from app/):
  npm pack world-atlas@2.0.2 && tar xzf world-atlas-2.0.2.tgz
  python3 tool/sri_lanka_outline.py package/countries-10m.json 0.006 \
      > lib/core/geo/sri_lanka_outline.dart
"""
import json, sys
topo = json.load(open(sys.argv[1]))
tol = float(sys.argv[2])
t = topo.get('transform')
arcs = []
for arc in topo['arcs']:
    x = y = 0; pts = []
    for p in arc:
        if t:
            x += p[0]; y += p[1]
            pts.append((x * t['scale'][0] + t['translate'][0], y * t['scale'][1] + t['translate'][1]))
        else:
            pts.append(tuple(p))
    arcs.append(pts)
geom = [g for g in topo['objects']['countries']['geometries'] if str(g.get('id')) == '144'][0]
def ring(idx):
    out = []
    for i in idx:
        a = arcs[i] if i >= 0 else list(reversed(arcs[~i]))
        out.extend(a if not out else a[1:])
    return out
polys = geom['arcs'] if geom['type'] == 'MultiPolygon' else [geom['arcs']]
rings = [ring(p[0]) for p in polys]
rings.sort(key=len, reverse=True)
r = rings[0]
def rdp(pts, eps):
    if len(pts) < 3: return pts
    (x1, y1), (x2, y2) = pts[0], pts[-1]
    dmax, idx = 0, 0
    for i in range(1, len(pts) - 1):
        x0, y0 = pts[i]
        num = abs((y2 - y1) * x0 - (x2 - x1) * y0 + x2 * y1 - y2 * x1)
        den = ((y2 - y1) ** 2 + (x2 - x1) ** 2) ** 0.5 or 1e-12
        d = num / den
        if d > dmax: dmax, idx = d, i
    if dmax > eps:
        return rdp(pts[:idx + 1], eps)[:-1] + rdp(pts[idx:], eps)
    return [pts[0], pts[-1]]
if r[0] == r[-1]: r = r[:-1]
far = max(range(len(r)), key=lambda i: (r[i][0]-r[0][0])**2 + (r[i][1]-r[0][1])**2)
s = rdp(r[:far + 1], tol)[:-1] + rdp(r[far:] + [r[0]], tol)[:-1]
print(len(r), len(s), len(rings), file=sys.stderr)
pairs = [f'({x:.3f}, {y:.3f})' for x, y in s]
print(f"""// Generated from Natural Earth 1:10m Admin 0 Countries (public domain),
// via the world-atlas 2.0.2 TopoJSON redistribution (ISC). Sri Lanka's main
// island only, simplified (Ramer–Douglas–Peucker, {tol}°) to {len(s)} points.
// Regenerate with tool/sri_lanka_outline.py (see its docstring).

/// Sri Lanka's coastline as (longitude, latitude) pairs, clockwise ring.
const sriLankaOutline = <(double, double)>[""")
for i in range(0, len(pairs), 4):
    print('  ' + ', '.join(pairs[i:i + 4]) + ',')
print('];')
