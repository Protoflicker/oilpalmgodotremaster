"""The getaway pickup: a cab-over flatbed with slatted wooden sides and a painted tailgate, no maker's badge.

Faces +X. The origin is the delivery zone; the ground is 1.25 m below it. The driver is a separate
object (Sopir) so the game can empty the cab when he loses his nerve.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403

GY = -1.25          # ground
BLUE, DARK = 'paint_blue', 'paint_blue_dark'
GLOW = 1            # material slot for lamps


def quad(b, p, col, along=(1, 0, 0), mat=None):
    b.poly(p, col, along, mat=mat)


def panel(b, outline, z, thick, col, side, along=(1, 0, 0)):
    """Flat body panel cut from an outline in the XY plane, standing at z with a small thickness."""
    pts = [V(x, y, z) for x, y in outline]
    ar = sum(outline[i][0] * outline[(i + 1) % len(outline)][1] - outline[(i + 1) % len(outline)][0] * outline[i][1] for i in range(len(outline)))
    if (ar < 0) == (side > 0):
        pts.reverse()
    b.poly(pts, col, along)
    q = [p - V(0, 0, thick * side) for p in pts]
    b.poly(list(reversed(q)), shade(col, 0.6), along)
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.poly([pts[i], q[i], q[j], pts[j]], shade(col, 0.8), pts[j] - pts[i])


def wheel(b, x, z, side):
    r, w = 0.42, 0.25
    b.push((x, GY + r - 0.02, z), (0, 0 if side > 0 else 180, 0))
    prof = [(r * 0.94, -w / 2), (r, -w * 0.32), (r, w * 0.32), (r * 0.93, w / 2), (r * 0.62, w / 2 + 0.005)]
    n = 14
    rings = []
    for rr, zz in prof:
        rings.append([b.vert((math.cos(TAU * k / n) * rr, math.sin(TAU * k / n) * rr, zz)) for k in range(n)])
    for i in range(len(prof) - 1):
        for k in range(n):
            k2 = (k + 1) % n
            a = V(-math.sin(TAU * k / n), math.cos(TAU * k / n), 0)
            c = 'rubber' if i < 3 else mix('rubber', 'soil', 0.25)
            if i == 1 and k % 2:
                c = mix('rubber', 'soil_dark', 0.55)          # mud packed in the tread
            b.face((rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]), c, V(0, 0, 1) if i == 1 else a)
    rim = [b.vert((math.cos(TAU * k / n) * r * 0.6, math.sin(TAU * k / n) * r * 0.6, w / 2 - 0.05)) for k in range(n)]
    for k in range(n):
        k2 = (k + 1) % n
        b.face((rings[-1][k], rings[-1][k2], rim[k2], rim[k]), 'steel_dark', (0, 0, 1))
    hub = [b.vert((math.cos(TAU * k / 7) * 0.1, math.sin(TAU * k / 7) * 0.1, w / 2 + 0.01)) for k in range(7)]
    b.face(hub, 'steel', (1, 0, 0))
    for k in range(7):
        a0, a1 = TAU * k / 7, TAU * (k + 1) / 7
        b.poly([(math.cos(a0) * r * 0.6, math.sin(a0) * r * 0.6, w / 2 - 0.05), (math.cos(a1) * r * 0.6, math.sin(a1) * r * 0.6, w / 2 - 0.05),
                (math.cos(a1) * 0.1, math.sin(a1) * 0.1, w / 2 + 0.01), (math.cos(a0) * 0.1, math.sin(a0) * 0.1, w / 2 + 0.01)],
               mix('sack', 'steel', 0.45) if k % 2 else mix('sack', 'steel_dark', 0.5), (math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2), 0))
    b.pop()


def cab(b):
    zw = 0.84
    # side outline of the body, front is +X
    low = [(0.5, -0.74), (0.62, -0.74), (0.68, -0.5), (0.86, -0.33), (1.22, -0.33), (1.42, -0.5), (1.48, -0.74), (2.02, -0.74), (2.06, -0.62), (2.05, 0.08), (0.46, 0.08), (0.46, -0.74)]
    for s in (-1, 1):
        panel(b, low, zw * s, 0.05, BLUE, s)
        # door: seams, handle, a dent of bare rust along the sill
        z = (zw + 0.006) * s
        def strip(p, c, al):
            pts = [V(x, y, z) for x, y in p]
            b.poly(pts if s > 0 else list(reversed(pts)), c, al)
        strip([(0.62, -0.42), (0.64, -0.42), (0.64, 0.08), (0.62, 0.08)], DARK, (0, 1, 0))
        strip([(1.62, -0.42), (1.64, -0.42), (1.64, 0.08), (1.62, 0.08)], DARK, (0, 1, 0))
        strip([(0.7, -0.05), (0.86, -0.05), (0.86, -0.015), (0.7, -0.015)], 'steel', (1, 0, 0))
        strip([(1.5, -0.74), (2.0, -0.74), (1.98, -0.64), (1.78, -0.67), (1.64, -0.6), (1.52, -0.66)], 'rust', (1, 0, 0))
        strip([(0.46, -0.18), (2.05, -0.18), (2.055, -0.12), (0.46, -0.12)], 'paint_white', (1, 0, 0))
        # pillars
        post = [((0.46, 0.08), (0.5, 0.98), 0.07), ((1.6, 0.08), (1.5, 0.98), 0.05), ((2.05, 0.08), (1.72, 0.98), 0.065)]
        for (x0, y0), (x1, y1), w in post:
            pts = [V(x0 - w, y0, zw * s), V(x0 + w * 0.2, y0, zw * s), V(x1 + w * 0.2, y1, (zw - 0.08) * s), V(x1 - w, y1, (zw - 0.08) * s)]
            b.poly(pts if s > 0 else list(reversed(pts)), BLUE, (0, 1, 0))
            ins = [p - V(0, 0, 0.05 * s) for p in pts]
            b.poly(list(reversed(ins)) if s > 0 else ins, DARK, (0, 1, 0))
            for i in range(4):
                j = (i + 1) % 4
                q = [pts[i], ins[i], ins[j], pts[j]]
                b.poly(q if s > 0 else list(reversed(q)), shade(BLUE, 0.75), (0, 1, 0))
        # a sliver of glass catching the sky
        g = [V(0.62, 0.62, (zw - 0.045) * s), V(1.38, 0.86, (zw - 0.065) * s), V(1.4, 0.95, (zw - 0.075) * s), V(0.56, 0.74, (zw - 0.055) * s)]
        b.poly(g if s > 0 else list(reversed(g)), mix('glass', 'paint_white', 0.35), (1, 0.3, 0), both=True)
        # mirror
        b.tube([(1.86, 0.12, zw * s), (1.96, 0.16, (zw + 0.17) * s), (1.95, 0.62, (zw + 0.19) * s)], 0.011, 4, 'steel_dark')
        b.box((0.035, 0.3, 0.15), (1.95, 0.44, (zw + 0.21) * s), (0, 12 * s, 0), 'steel_dark', (0, 1, 0))
    # roof, back wall, front
    b.poly([(0.42, 0.98, -0.77), (0.42, 0.98, 0.77), (1.74, 0.98, 0.77), (1.74, 0.98, -0.77)], BLUE, (1, 0, 0))
    b.poly([(0.42, 0.93, -0.75), (1.74, 0.93, -0.75), (1.74, 0.93, 0.75), (0.42, 0.93, 0.75)], DARK, (1, 0, 0))
    for p in ([(0.42, 0.93, 0.77), (1.74, 0.93, 0.77), (1.74, 0.98, 0.77), (0.42, 0.98, 0.77)], [(1.74, 0.93, -0.77), (0.42, 0.93, -0.77), (0.42, 0.98, -0.77), (1.74, 0.98, -0.77)],
              [(1.74, 0.93, 0.77), (1.74, 0.93, -0.77), (1.74, 0.98, -0.77), (1.74, 0.98, 0.77)], [(0.42, 0.93, -0.77), (0.42, 0.93, 0.77), (0.42, 0.98, 0.77), (0.42, 0.98, -0.77)]):
        b.poly(p, shade(BLUE, 0.8), (0, 1, 0))
    for x in (0.4, 0.46):
        w = [(x, -0.7, -zw), (x, -0.7, zw), (x, 0.4, zw), (x, 0.4, -zw)]
        b.poly(list(reversed(w)) if x > 0.42 else w, DARK if x < 0.42 else 'cloth_dark', (0, 0, 1))
    b.poly([(0.4, 0.4, -zw), (0.4, 0.4, zw), (0.46, 0.4, zw), (0.46, 0.4, -zw)], DARK, (0, 0, 1))
    f = 2.055
    quad(b, [(f, -0.62, zw), (f, -0.62, -zw), (f, 0.08, -zw), (f, 0.08, zw)], BLUE, (0, 0, 1))
    quad(b, [(2.02, -0.74, zw), (2.02, -0.74, -zw), (f, -0.62, -zw), (f, -0.62, zw)], DARK, (0, 0, 1))
    quad(b, [(f + .006, -0.18, zw), (f + .006, -0.18, -zw), (f + .006, -0.12, -zw), (f + .006, -0.12, zw)], 'paint_white', (0, 0, 1))
    quad(b, [(2.04, 0.075, zw), (2.04, 0.075, -zw), (1.98, 0.12, -zw), (1.98, 0.12, zw)], DARK, (0, 0, 1))      # cowl
    # grille, lamps, bumper
    b.box((0.03, 0.18, 0.92), (f + 0.012, -0.4, 0), col='steel_dark', along=(0, 0, 1))
    for k in range(4):
        b.box((0.02, 0.018, 0.88), (f + 0.034, -0.46 + 0.042 * k, 0), col='steel', along=(0, 0, 1))
    for s in (-1, 1):
        b.tube([(f - 0.02, -0.4, 0.63 * s), (f + 0.05, -0.4, 0.63 * s)], [0.125, 0.135], 9, 'steel', (False, False), up=(0, 1, 0))
        ids = [b.vert((f + 0.045, -0.4 + 0.115 * math.sin(TAU * k / 9), 0.63 * s - 0.115 * math.cos(TAU * k / 9))) for k in range(9)]
        b.face(ids, 'lamp', (0, 1, 0), GLOW)
        b.box((0.03, 0.06, 0.12), (f + 0.015, -0.6, 0.63 * s), col='paint_yellow', along=(0, 0, 1))
    b.box((0.13, 0.17, 1.78), (f + 0.05, -0.78, 0), col='paint_white', along=(0, 0, 1), chamfer=0.03)
    b.box((0.012, 0.125, 0.55), (f + 0.122, -0.78, 0), col='black', along=(0, 0, 1), mat=2)
    b.push((f + 0.131, -0.78, 0), (0, 90, 0))
    b.text('BM 47 PLN', 0.075, 'paint_white', mat=2)
    b.pop()
    # windscreen frame and wiper
    for z0 in (-0.77, 0.72):
        quad(b, [(2.03, 0.1, z0 + 0.05), (2.03, 0.1, z0), (1.75, 0.94, z0), (1.75, 0.94, z0 + 0.05)], BLUE, (0, 1, 0))
    b.poly([(1.985, 0.2, 0.5), (1.975, 0.2, 0.12), (1.88, 0.52, -0.12), (1.86, 0.56, 0.02)], mix('glass', 'paint_white', 0.35), (0, 1, 0), both=True)
    b.tube([(2.03, 0.12, 0.1), (1.96, 0.36, 0.42)], 0.008, 3, 'rubber')
    # visor board with a slogan, a habit of trucks here
    b.box((0.03, 0.18, 1.6), (1.76, 1.07, 0), (0, 0, -8), 'paint_red', (0, 0, 1), mat=2)
    b.push((1.79, 1.072, 0), (0, 0, -8)).push((0, 0, 0), (0, 90, 0))
    b.text('PULANG PAGI', 0.13, 'paint_yellow', mat=2)
    b.pop().pop()
    # inside: seat, dash, wheel
    b.box((0.5, 0.12, 1.5), (0.8, -0.12, 0), col='cloth_dark', along=(0, 0, 1))
    b.box((0.1, 0.55, 1.5), (0.54, 0.2, 0), (0, 0, 8), 'cloth_dark', (0, 0, 1))
    b.box((0.26, 0.2, 1.56), (1.86, 0.02, 0), col='black', along=(0, 0, 1))
    b.tube([(1.72, 0.08, 0.38), (1.5, 0.24, 0.38)], 0.017, 5, 'black')
    c, ax = V(1.49, 0.25, 0.38), V(-0.8, 0.6, 0).normalized()
    p1, p2 = V(0, 0, 1), ax.cross(V(0, 0, 1))
    ring = [c + (p1 * math.cos(TAU * k / 10) + p2 * math.sin(TAU * k / 10)) * 0.185 for k in range(11)]
    b.tube(ring, 0.013, 4, 'rubber', (False, False))
    # floor and arches
    quad(b, [(0.46, -0.7, zw), (0.46, -0.7, -zw), (2.02, -0.7, -zw), (2.02, -0.7, zw)], 'black', (0, 0, 1))


def bed(b):
    y, x0, x1, z = -0.42, -2.86, 0.34, 0.95
    b.box((x1 - x0, 0.07, z * 2), ((x0 + x1) / 2, y, 0), col='wood_dark', along=(1, 0, 0))
    for k in range(9):                                          # floor boards
        zz = -z + 0.105 + k * 0.211
        quad(b, [(x0, y + 0.037, zz + 0.098), (x1, y + 0.037, zz + 0.098), (x1, y + 0.037, zz - 0.098), (x0, y + 0.037, zz - 0.098)], mix('wood', 'wood_dark', b.rng.random() * 0.8))
    for zz in (-0.42, 0.42):                                    # chassis
        b.box((4.7, 0.15, 0.1), (-0.5, -0.6, zz), col='steel_dark', along=(1, 0, 0))
    for x in (-2.5, -1.7, -0.9, -0.1):
        b.box((0.08, 0.1, 1.86), (x, -0.5, 0), col='steel_dark', along=(0, 0, 1))
    b.box((0.5, 0.3, 0.3), (-0.55, -0.72, -0.62), col='steel', along=(1, 0, 0), chamfer=0.04)      # fuel tank
    # slatted sides on steel posts
    posts = [x0 + 0.05 + (x1 - x0 - 0.1) * i / 4 for i in range(5)]
    for s in (-1, 1):
        for x in posts:
            b.box((0.05, 0.82, 0.05), (x, y + 0.4, (z - 0.02) * s), col='paint_yellow', along=(0, 1, 0))
        for k in range(4):
            yy = y + 0.12 + k * 0.19
            b.box((x1 - x0, 0.145, 0.03), ((x0 + x1) / 2, yy, (z + 0.02) * s), (0, 0, b.rng.uniform(-0.5, 0.5)), mix('wood', 'wood_grey', b.rng.random() * 0.8), (1, 0, 0), jit=0.004)
    for x in (x1 - 0.02,):                                      # headboard with a rail
        for k in range(5):
            b.box((0.03, 0.145, 1.86), (x, y + 0.12 + k * 0.19, 0), col=mix('wood', 'wood_grey', b.rng.random() * 0.8), along=(0, 0, 1), jit=0.004)
        for zz in (-0.9, 0, 0.9):
            b.box((0.05, 1.05, 0.05), (x + 0.04, y + 0.5, zz), col='paint_yellow', along=(0, 1, 0))
    tailgate(b, x0 - 0.03, y)
    for s in (-1, 1):                                           # tail lamps, mudflaps
        b.box((0.05, 0.12, 0.2), (x0 - 0.03, -0.58, 0.74 * s), col='steel_dark', along=(0, 0, 1))
        quad(b, [(x0 - 0.058, -0.625, 0.74 * s - 0.08), (x0 - 0.058, -0.625, 0.74 * s + 0.08), (x0 - 0.058, -0.535, 0.74 * s + 0.08), (x0 - 0.058, -0.535, 0.74 * s - 0.08)], '#c2341d', (0, 0, 1), GLOW)
        b.box((0.02, 0.42, 0.3), (-2.32, -0.86, 0.79 * s), (0, 0, -5), 'rubber', (0, 1, 0))


def tailgate(b, x, y):
    """Hand-painted boards are the pride of any Indonesian truck: a sun going down behind the palms and a prayer."""
    h, z = 0.76, 0.93
    b.box((0.04, h, z * 2), (x, y + 0.42, 0), col='paint_blue_dark', along=(0, 0, 1))
    b.push((x - 0.021, y + 0.42, 0), (0, -90, 0))               # now +Z looks backwards out of the truck, X runs along the board
    F = 0.004

    def flat(p, c, al=(1, 0, 0), lift=0):
        b.poly([(q[0], q[1], F + lift) for q in p], c, al, mat=2)
    flat([(-0.88, -0.33), (0.88, -0.33), (0.88, 0.33), (-0.88, 0.33)], 'paint_red')
    flat([(-0.84, -0.3), (0.84, -0.3), (0.84, 0.3), (-0.84, 0.3)], '#d9772c', lift=0.002)
    flat([(-0.84, 0.02), (0.84, 0.02), (0.84, 0.14), (-0.84, 0.14)], 'paint_yellow', lift=0.003)
    sun = [(0.42 + 0.19 * math.cos(math.pi * k / 9), -0.02 + 0.19 * math.sin(math.pi * k / 9)) for k in range(10)]
    flat(sun, 'paint_white', lift=0.004)
    for k in range(1, 9):
        a = math.pi * k / 9
        c, s = math.cos(a), math.sin(a)
        flat([(0.42 + c * 0.215 + s * 0.012, -0.02 + s * 0.215 - c * 0.012), (0.42 + c * 0.3, -0.02 + s * 0.3), (0.42 + c * 0.215 - s * 0.012, -0.02 + s * 0.215 + c * 0.012)], 'paint_white', (c, s, 0), 0.004)
    flat([(-0.84, -0.06), (-0.5, 0.17), (-0.22, -0.02), (0.05, 0.1), (0.34, -0.06)][::-1], 'paint_blue', lift=0.005)
    flat([(-0.84, -0.3), (0.84, -0.3), (0.84, -0.04), (-0.84, -0.04)], 'frond_dark', lift=0.006)
    for px, py, q in ((-0.72, -0.05, 1.0), (-0.42, -0.05, 0.75), (0.7, -0.05, 0.95)):       # three palms
        flat([(px - 0.014 * q, py - 0.01), (px + 0.014 * q, py - 0.01), (px + 0.01 * q, py + 0.17 * q), (px - 0.01 * q, py + 0.17 * q)], 'black', (0, 1, 0), 0.007)
        for a in (-160, -125, -90, -55, -20, 10, 190):
            r = math.radians(a + 90)
            c, s = math.cos(r), math.sin(r)
            o = V(px, py + 0.17 * q, 0)
            tip = o + V(c, s * 0.8 - 0.25, 0) * 0.13 * q
            md = o + V(c, s, 0) * 0.075 * q
            n = V(-s, c, 0) * 0.016 * q
            p = [tuple(o)[:2], tuple(md - n)[:2], tuple(tip)[:2], tuple(md + n)[:2]]
            flat(p, 'black', (c, s, 0), 0.008)
    b.push((0, -0.175, F + 0.009))
    b.text('DOA IBU', 0.18, 'paint_yellow', track=60, mat=2)
    b.pop()
    b.pop()


def driver():
    b = Block('Sopir', 21)
    b.push((0.86, -0.06, 0.38))
    b.tube([(-0.02, 0, 0), (0.0, 0.2, 0), (-0.03, 0.42, 0), (-0.02, 0.5, 0)], [0.17, 0.165, 0.18, 0.07], 8, lambda i, k: mix('paint_red', 'cloth_dark', 0.2 + 0.5 * (k % 2)), flat=1.25, up=(1, 0, 0))
    b.tube([(-0.02, 0.48, 0), (0.0, 0.56, 0)], 0.05, 6, 'skin_dark')
    b.push((0.02, 0.66, 0), (0, 0, -6))
    b.lathe([(0.055, -0.115), (0.085, -0.06), (0.1, 0.02), (0.095, 0.08), (0.06, 0.12)], 8, lambda i, k: 'skin' if k % 2 else 'skin_dark', 'ring')
    b.box((0.035, 0.035, 0.03), (0.1, -0.005, 0), col='skin')
    b.lathe([(0.108, 0.045), (0.11, 0.1), (0.06, 0.15)], 8, lambda i, k: 'sack' if k % 2 else 'sack_dark', 'ring')      # cap
    b.poly([(0.09, 0.055, -0.07), (0.09, 0.055, 0.07), (0.2, 0.035, 0.045), (0.2, 0.035, -0.045)], 'sack_dark', both=True)
    b.pop()
    for s in (-1, 1):
        b.tube([(-0.02, 0.4, 0.2 * s), (0.2, 0.2, 0.26 * s), (0.52, 0.33, 0.13 * s)], [0.06, 0.048, 0.034], 6, lambda i, k: ('paint_red', 'skin')[i] if k % 2 else ('cloth_dark', 'skin_dark')[i])
        b.tube([(0.0, 0.0, 0.1 * s), (0.42, 0.04, 0.13 * s), (0.62, -0.4, 0.13 * s)], [0.09, 0.075, 0.055], 6, 'cloth_dark')
    b.pop()
    return b


if __name__ == '__main__':
    reset()
    b = Block('Truk', 17)
    cab(b)
    bed(b)
    for x in (1.04, -1.72):
        for s in (-1, 1):
            wheel(b, x, 0.78 * s, s)
    b.box((0.1, 0.1, 1.4), (1.04, GY + 0.4, 0), col='steel_dark')
    b.box((0.1, 0.1, 1.4), (-1.72, GY + 0.4, 0), col='steel_dark')
    b.blob(0.16, (-1.72, GY + 0.4, 0.05), 1, 'steel_dark', jit=0.05)
    d = driver()
    report('L300', b)
    report('Sopir', d)
    export(os.path.join(out_dir(), 'L300.gltf'), [b.to_object(('Cukil', 'CukilNyala', 'CukilCat')), d.to_object(('Cukil',))], blend=blend_path('L300'))
