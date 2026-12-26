# The movement's outlines (needs shapely): writes shapes.json for movement.py.
# Units and axes are energy_circuit.dart's: dial centre at 0,0, y DOWN,
# angles clockwise from +x.
#
# The train is a real one, module 1.6 (pitch radius = teeth * 0.8):
#   centre 60T turns pinions B 10T, D 15T, E 12T; each carries a wheel below
#   (B 45T, D 40T, E 36T); B's wheel turns the steel wheel C 20T.
import json, math, sys
from shapely.geometry import Polygon, Point, LineString
from shapely.ops import unary_union
from shapely import affinity

M = 0.8  # pitch radius per tooth

def polar(r, deg):
    a = math.radians(deg)
    return (r * math.cos(a), r * math.sin(a))

def gear(teeth, add=1.35, ded=1.6, thick=0.46, res=7):
    rp = teeth * M
    pitch = 2 * math.pi * rp / teeth
    hw, gw = pitch * thick / 2, pitch * (1 - thick) / 2
    pts = []
    for j in range(teeth):
        c = j * 2 * math.pi / teeth
        # straight flanks, an ogive tip, a rounded root
        for i in range(res + 1):
            p = math.pi * i / res
            pts.append((rp + add * math.sin(p) ** 0.8 if 0 < i < res else rp, c - hw * math.cos(p) / rp))
        cg = c + math.pi / teeth
        flat = 0.72
        for i in range(0, 6):
            t = i / 5
            pts.append((rp - ded, cg + (2 * t - 1) * gw * flat / rp))
    return Polygon([(r * math.cos(a), r * math.sin(a)) for r, a in pts]).buffer(0)

def ring(ro, ri, n=96):
    return Point(0, 0).buffer(ro, n).difference(Point(0, 0).buffer(ri, n))

def fillet(shape, r):
    """Round the inside corners by r, the outside ones a little."""
    s = shape.buffer(r, 24).buffer(-r, 24)
    return s.buffer(-0.5, 16).buffer(0.5, 16)

def spokes(n, hub, rim_in, w_hub, w_rim):
    arms = [Point(0, 0).buffer(hub, 48)]
    for k in range(n):
        a = k * 360 / n
        p = Polygon([(0, -w_hub / 2), (rim_in + 1, -w_rim / 2), (rim_in + 1, w_rim / 2), (0, w_hub / 2)])
        arms.append(affinity.rotate(p, a, origin=(0, 0)))
    return unary_union(arms)

def wheel(teeth, n, rim, hub, w_hub, w_rim, hole):
    body = gear(teeth)
    ri = teeth * M - 1.6 - rim
    inner = Point(0, 0).buffer(ri, 96)
    crossing = fillet(unary_union([spokes(n, hub, ri, w_hub, w_rim), ring(ri + 1.2, ri)]), 1.3)
    windows = inner.difference(crossing)
    return body.difference(windows).difference(Point(0, 0).buffer(hole, 32))

def arm(points, widths, n=40):
    """A tapered limb along a quadratic/cubic bezier."""
    def bez(t):
        p = list(points)
        while len(p) > 1:
            p = [((1 - t) * a[0] + t * b[0], (1 - t) * a[1] + t * b[1]) for a, b in zip(p, p[1:])]
        return p[0]
    blobs = []
    for i in range(n + 1):
        t = i / n
        k = t * (len(widths) - 1)
        j = min(int(k), len(widths) - 2)
        w = widths[j] + (widths[j + 1] - widths[j]) * (k - j)
        blobs.append(Point(bez(t)).buffer(w / 2, 24))
    return unary_union([unary_union([a, b]).convex_hull for a, b in zip(blobs, blobs[1:])])

# ---- axes (measured off the user's picture; B and C moved a hair to mesh) --
AXES = dict(A2=(28.0, -3.0), A1=(-7.5, -5.0), B=(-46.0, 48.0), C=(3.0, 75.0))

def loops(shape):
    geoms = shape.geoms if hasattr(shape, 'geoms') else [shape]
    out = []
    for g in geoms:
        g = g.simplify(0.02)
        out.append([list(g.exterior.coords)[:-1]] + [list(i.coords)[:-1] for i in g.interiors])
    return out

parts = {}
parts['centre'] = gear(60, 2.3, 2.0, 0.50).difference(Point(0, 0).buffer(34.6, 128))
parts['A1'] = wheel(72, 6, 4.2, 8, 5.0, 3.0, 1.5)
parts['A2'] = wheel(60, 6, 5.0, 8, 4.6, 2.8, 1.5)
parts['B'] = wheel(42, 6, 5.4, 9.5, 4.4, 3.0, 1.5)
parts['C'] = gear(28, 1.5, 1.8, 0.46)

# The open frame: rim, limbs and lugs in one piece with swept corners.
def flare(d0, d1, tip, w):
    """A limb's root: wide on the rim, swept in to tip along hollow curves."""
    a, b = polar(98, d0), polar(98, d1)
    root = polar(97, (d0 + d1) / 2)
    ux, uy = tip[0] - root[0], tip[1] - root[1]
    q = math.hypot(ux, uy); nx, ny = -uy / q * w / 2, ux / q * w / 2
    t0, t1 = (tip[0] + nx, tip[1] + ny), (tip[0] - nx, tip[1] - ny)
    if math.dist(a, t0) > math.dist(a, t1): t0, t1 = t1, t0
    def sweep(p, t):
        # leaves the rim along it, arrives along the limb
        c = (t[0] - ux * 0.72, t[1] - uy * 0.72)
        return [((1 - k) ** 2 * p[0] + 2 * k * (1 - k) * c[0] + k * k * t[0],
                 (1 - k) ** 2 * p[1] + 2 * k * (1 - k) * c[1] + k * k * t[1]) for k in [i / 24 for i in range(25)]]
    return Polygon(sweep(a, t0) + sweep(b, t1)[::-1]).buffer(0.01)

J1, J2, J3 = (-80.6, -26.6), (85.5, 25.7), (44.0, 81.0)
studs = [(x, -106 * math.cos(math.radians(d)) + 19) for x, d in ((-35.9, 19.8), (0.0, 0), (35.9, 19.8))]
limbs = [ring(100, 94.4),
         flare(-146, -181, (-66, -22), 12), arm([J1, (-62, -20), (-52, -18), (-36, -14)], [16, 11, 10.5, 24]), Point(J1).buffer(9.4, 48),
         arm([(0, -92), (1, -76), (0, -62), (4, -36)], [8, 5.6, 8, 24]),
         flare(-75, -55, (24, -72), 8), arm([(27, -76), (19, -68), (11, -60), (6, -44)], [8, 7, 8, 18]),
         flare(2, 31, (72, 20.5), 10.5), Point(J2).buffer(9.0, 48), arm([J2, (68, 19), (55, 21), (34, 13)], [15, 9, 11, 22]),
         arm([(57, 21), (50, 42), (50, 60), J3], [11, 6, 5.6, 11]),
         arm([(13, 38), (22, 60), (38, 62), J3], [18, 8, 6.6, 11]),
         flare(49, 75, (41, 76), 9.5),
         flare(72, 104, (3, 76), 13), Point(3, 75).buffer(8.6, 48),
         ring(45.5, 36.5)] + [Point(p).buffer(6.4, 32) for p in studs]
parts['frame'] = fillet(unary_union(limbs), 4.6).intersection(Point(0, 0).buffer(100, 160))
extra = dict(J1=J1, J2=J2, J3=J3, studs=studs)

out = dict(parts={k: loops(v) for k, v in parts.items()}, axes=AXES, extra=extra)
json.dump(out, open(sys.argv[1], 'w'))
print({k: tuple(round(x, 2) for x in v) for k, v in AXES.items()})
for k, v in parts.items():
    print(k, v.geom_type, round(v.area))
