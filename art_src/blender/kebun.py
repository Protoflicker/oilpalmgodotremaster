"""The estate itself: hiding ferns, ground cover, frond stacks, signs, fence, bridge, the hut and what lies about.

Sizes and positions follow the collision shapes already in the game (see Pondok.gd, RiverBridge.gd, HidingBush.tscn).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403
from makhluk import mask  # noqa: E402
from palm import fern_tuft, frond_far  # noqa: E402


def fern_frond(b, pos, yaw, length, lift, droop, width, col, dark, phase=0.0, teeth=7, sway=0.12):
    """A big fern leaf: an arching rib with pinnae cut as one saw-toothed strip on each side."""
    r = b.rng
    b.push(pos, (0, yaw, 0))
    pts, a, z, y = [V(0, 0, 0)], math.radians(lift), 0.0, 0.0
    n = 5
    for i in range(n):
        t = (i + 0.5) / n
        g = a - math.radians(droop) * smooth(t)
        z += math.cos(g) * length / n
        y += math.sin(g) * length / n
        pts.append(V(0, y, z))

    def at(t):
        f = min(t, 0.9999) * n
        i = int(f)
        return pts[i].lerp(pts[i + 1], f - i), (pts[i + 1] - pts[i]).normalized()
    b.tube([pts[0], pts[2], pts[4]], [0.014, 0.01, 0.004], 3, mix(col, 'rib', 0.5), (False, False), sway=[0, sway * 0.4, sway * 0.8], phase=phase, up=(1, 0, 0))
    for s in (-1, 1):
        for i in range(teeth):
            t0, t1 = 0.14 + 0.86 * i / teeth, 0.14 + 0.86 * (i + 0.86) / teeth
            p0, tan = at(t0)
            p1, _ = at(t1)
            w = width * math.sin(math.pi * (0.2 + 0.76 * (i + 0.4) / teeth)) ** 0.8 * r.uniform(0.85, 1.12)
            tip = p0.lerp(p1, 0.7) + V(s * w, -0.16 * w, 0) + tan * 0.24 * w
            c = mix(col, dark, 0.1 + 0.7 * ((i + (s > 0)) % 2))
            sw = [sway * t0, sway * t1, sway * t1 + 0.02]
            b.poly([p0, p1, tip] if s > 0 else [p0, tip, p1], c, tip - p0, sw if s > 0 else [sw[0], sw[2], sw[1]], phase)
    b.pop()


def semak():
    """Pakis thick enough to crouch in. Hollow in the middle, so from inside the leaves frame the view."""
    b = Block('Semak', 61)
    r = b.rng
    for i in range(34):
        a = i * 137.5
        q = (i + 0.5) / 34
        rad = 0.55 + 0.75 * math.sqrt(q)
        x, z = math.sin(math.radians(a)) * rad, math.cos(math.radians(a)) * rad
        inward = i % 3 == 0
        c = mix('fern', 'fern_light', r.random() * 0.8)
        fern_frond(b, (x, 0, z), a + (180 if inward else 0) + r.uniform(-28, 28), r.uniform(1.5, 2.05) * (1.0 if not inward else 0.95), r.uniform(66, 84), r.uniform(82, 118), r.uniform(0.27, 0.36),
                   c, 'frond_dark', r.random())
    for i in range(16):                                      # low skirt hides the roots
        a = i * 22.5 + r.uniform(-8, 8)
        x, z = math.sin(math.radians(a)) * 1.25, math.cos(math.radians(a)) * 1.25
        fern_frond(b, (x, 0, z), a + r.uniform(-20, 20), r.uniform(0.75, 1.0), 48, 70, 0.22, mix('fern', 'frond', r.random()), 'frond_dark', r.random(), 5, 0.06)
    return b


def pakis():
    b = Block('Pakis', 62)
    for i in range(6):
        fern_frond(b, (0, -0.02, 0), i * 60 + b.rng.uniform(-14, 14), b.rng.uniform(0.42, 0.68), 62, 92, 0.13, mix('fern', 'fern_light', b.rng.random()), 'frond_dark', b.rng.random(), 3, 0.05)
    return b


def rumput():
    b = Block('Rumput', 63)
    r = b.rng
    for i in range(9):
        a = r.uniform(0, TAU)
        p = V(r.uniform(-0.2, 0.2), -0.02, r.uniform(-0.2, 0.2))
        h = r.uniform(0.22, 0.52)
        d = V(math.cos(a), 0, math.sin(a))
        s = V(-d.z, 0, d.x) * r.uniform(0.018, 0.03)
        m = p + V(0, h * 0.6, 0) + d * h * 0.14
        t = p + V(0, h, 0) + d * h * 0.5
        c = mix('frond', 'frond_new', r.random())
        b.poly([p - s, p + s, m], c, (0, 1, 0), [0, 0, 0.03], r.random())
        b.poly([m + s * 0.8, t, m - s * 0.8], mix(c, 'frond_dark', 0.3), (0, 1, 0), [0.03, 0.07, 0.03], r.random())
    return b


def ilalang():
    """Tall alang-alang grass for the ditch banks and the edge of the estate."""
    b = Block('Ilalang', 64)
    r = b.rng
    for i in range(13):
        a = r.uniform(0, TAU)
        p = V(r.uniform(-0.3, 0.3), -0.03, r.uniform(-0.3, 0.3))
        h = r.uniform(0.8, 1.45)
        d = V(math.cos(a), 0, math.sin(a))
        s = V(-d.z, 0, d.x) * 0.028
        m, t = p + V(0, h * 0.62, 0) + d * h * 0.08, p + V(0, h, 0) + d * h * 0.34
        c = mix('frond', 'frond_dead', r.random() * 0.8)
        ph = r.random()
        b.poly([p - s, p + s, m + s * 0.8, m - s * 0.8], c, (0, 1, 0), [0, 0, 0.07, 0.07], ph)
        b.poly([m - s * 0.8, m + s * 0.8, t], mix(c, 'frond_dark', 0.35), (0, 1, 0), [0.07, 0.07, 0.16], ph)
    for i in range(3):                                       # flower spikes, each on a stalk of its own
        a = r.uniform(0, TAU)
        p = V(r.uniform(-0.22, 0.22), 0, r.uniform(-0.22, 0.22))
        h = r.uniform(1.15, 1.55)
        lean = V(math.cos(a), 0, math.sin(a)) * h * 0.12
        s = V(-math.sin(a), 0, math.cos(a))
        top = p + V(0, h, 0) + lean
        ph = r.random()
        b.poly([p - s * 0.009, p + s * 0.009, top + s * 0.007, top - s * 0.007], mix('frond_dead', 'rib', r.random()), (0, 1, 0), [0, 0, 0.13, 0.13], ph)
        n = V(0, 0.27, 0) + lean * 0.35
        for q in (s, V(-s.z, 0, s.x)):                       # two crossed spindles, so it is a plume from every side
            b.poly([top - V(0, 0.02, 0), top + n * 0.3 + q * 0.021, top + n * 0.7 + q * 0.015, top + n, top + n * 0.7 - q * 0.015, top + n * 0.3 - q * 0.021],
                   mix('sack', 'sack_dark', r.random() * 0.6), (0, 1, 0), [0.13, 0.14, 0.16, 0.18, 0.16, 0.14], ph)
    return b


def shifted_stack():
    """Same stack, fronds spread along X (frond_far builds at the origin, so each is moved into place)."""
    b = Block('Tumpukan_Pelepah', 66)
    r = b.rng
    for i in range(16):
        x = lerp(-2.1, 2.1, (i + 0.5) / 16) + r.uniform(-0.2, 0.2)
        s = 1 if i % 2 else -1
        y = 0.05 + 0.42 * r.uniform(0.3, 1.0) * math.sin(math.pi * (i + 1) / 17)
        col = mix('frond_dead', 'frond_dead_dark', r.random() * 0.7) if i % 5 else mix('frond', 'frond_dead', 0.45)
        ln = r.uniform(2.6, 3.2)
        b.push((x, y, -ln * 0.5 * s), (0, 0 if s > 0 else 180, 0)).push((0, 0, 0), (0, r.uniform(-20, 20), r.uniform(-14, 14)))
        frond_far(b, 0, 0.0, 0.0, ln, r.uniform(4, 9), r.uniform(12, 22), col, shade(col, 0.55), 0.0, 6)
        b.tube([(0, 0, -0.3), (0, 0.06, ln * 0.45), (0, 0.0, ln * 0.92)], [0.07, 0.04, 0.012], 4, mix(col, 'trunk_cut', 0.35), cap_col='trunk_cut')
        b.pop().pop()
    return b


def tumbang():
    """A palm that fell and was left. Good cover."""
    b = Block('Sawit_Tumbang', 67)
    r = b.rng
    path = [(-3.1, 0.34, 0.1), (-1.4, 0.36, 0.0), (0.4, 0.33, -0.05), (2.2, 0.32, 0.12), (3.2, 0.3, 0.25)]
    b.tube(path, [0.46, 0.4, 0.38, 0.35, 0.3], 9, lambda i, k: mix('trunk_dark', 'trunk', 0.4 * ((i + k) % 3) / 2), 'axis', jit=0.05, cap_col='trunk_cut', along='ring')
    for i in range(60):
        t = r.random()
        x = lerp(-2.9, 3.0, t)
        a = r.uniform(-0.6, math.pi + 0.6)
        rr = lerp(0.42, 0.31, t)
        p = V(x, 0.34 + math.sin(a) * rr, math.cos(a) * rr + 0.05)
        n = V(0.75, math.sin(a), math.cos(a)).normalized()
        u = V(0, -math.cos(a), math.sin(a)) * 0.1
        c = mix('trunk', 'moss', 0.7 if r.random() < 0.5 else 0.1)
        e = p + n * 0.15
        b.poly([p - u, p + u, e + u * 0.6, e - u * 0.6], c, n, both=True)
    for i in range(9):
        x = r.uniform(-2.8, 2.9)
        fern_tuft(b, (x, 0.62, 0.05), r.uniform(0, 360), 0.05, r.uniform(0.4, 0.7), 5)
    for k in range(9):                                       # roots, torn out
        a = TAU * k / 9
        b.tube([(-3.05, 0.34, 0.1), (-3.35, 0.34 + 0.4 * math.sin(a), 0.1 + 0.4 * math.cos(a)), (-3.5 - 0.2 * r.random(), 0.34 + 0.7 * math.sin(a), 0.1 + 0.7 * math.cos(a))], [0.06, 0.035, 0.008], 4, 'trunk_dark')
    return b


def post(b, x, h, r=0.055, col='wood', z=0.0):
    b.tube([(x, -0.25, z), (x + 0.012, h * 0.5, z), (x, h, z)], [r * 1.05, r, r * 0.95], 6, lambda i, k: mix(col, 'wood_dark', 0.6 * (k % 2)), cap_col='trunk_cut', jit=0.05)


def papan_blok(code):
    b = Block('Papan_Blok', 70)
    post(b, 0, 1.75, 0.06, 'wood_grey')
    b.push((0, 1.42, 0.07), (0, 0, -1.5))
    b.box((0.86, 0.62, 0.035), col='paint_white', along=(1, 0, 0), jit=0.005, mat=1)
    for s in (1, -1):
        b.push((0, 0, 0), (0, 0 if s > 0 else 180, 0))
        b.push((0, 0.06, 0.027))
        b.text(code, 0.33, 'paint_blue_dark', mat=1)
        b.pop()
        b.push((0, -0.21, 0.027))
        b.text('TT 1998', 0.085, 'paint_red', track=40, mat=1)
        b.pop()
        b.pop()
    b.pop()
    return b


def papan_larangan():
    b = Block('Papan_Larangan', 71)
    for x in (-0.95, 0.95):
        post(b, x, 2.15, 0.07, 'wood')
    b.push((0, 1.62, 0.09), (0, 0, 1.2))
    for k in range(3):
        b.box((2.35, 0.315, 0.04), (0, 0.33 - 0.33 * k, 0), (0, 0, b.rng.uniform(-0.8, 0.8)), 'paint_red', (1, 0, 0), jit=0.01, mat=1)
    for s in (1, -1):
        b.push((0, 0, 0), (0, 0 if s > 0 else 180, 0))
        for y, txt, h, c in ((0.33, 'DILARANG', 0.25, 'paint_white'), (0.0, 'MASUK', 0.25, 'paint_white'), (-0.33, 'KEBUN INI DIJAGA', 0.13, 'paint_yellow')):
            b.push((0, y, 0.034))
            b.text(txt, h, c, mat=1)
            b.pop()
        b.pop()
    b.pop()
    b.push((0.7, 1.32, 0.17), (0, 0, 14), 0.62)              # and someone nailed one of his faces to it
    mask(b, eyes=False)
    b.pop()
    return b


def pagar():
    """Five metres of fence along X: two posts and slack barbed wire."""
    b = Block('Pagar', 72)
    r = b.rng
    for x in (-2.5, 0.0):
        b.box((0.11, 1.75, 0.11), (x, 0.72, 0), (r.uniform(-3, 3), r.uniform(-8, 8), r.uniform(-4, 4)), 'stone', (0, 1, 0), 0.85)
    for k in range(4):
        y = 0.35 + 0.34 * k
        for x0 in (-2.5, 0.0):
            p = [V(x0 + 2.5 * t, y - 0.07 * math.sin(math.pi * t) * (1 + 0.4 * k), 0.06) for t in (0, 0.33, 0.66, 1)]
            b.tube(p, 0.007, 3, 'steel_dark', (False, False))
            for t in (0.15, 0.4, 0.62, 0.86):
                q = V(x0 + 2.5 * t, y - 0.07 * math.sin(math.pi * t) * (1 + 0.4 * k), 0.06)
                b.poly([q + V(-0.012, 0.045, 0), q + V(0.012, -0.045, 0.01), q + V(0.02, -0.03, 0)], 'steel', (0, 1, 0), both=True)
                b.poly([q + V(0.0, 0.0, 0.045), q + V(0.01, 0.01, -0.045), q + V(0.02, 0.0, -0.03)], 'steel', (0, 0, 1), both=True)
    return b


def portal():
    """The estate's road barrier: a red and white pole, an oil drum of concrete to balance it, a padlock."""
    b = Block('Portal', 77)
    b.box((0.26, 1.45, 0.26), (-4.3, 0.6, 0), (0, 3, 1), 'stone', (0, 1, 0), 0.9, jit=0.01)
    b.box((0.22, 1.35, 0.22), (4.3, 0.56, 0), (0, -5, -2), 'stone_dark', (0, 1, 0), 0.9, jit=0.01)
    n = 9
    for i in range(n):
        x0, x1 = -4.75 + 9.3 * i / n, -4.75 + 9.3 * (i + 1) / n
        b.tube([(x0, 1.16 - 0.012 * i, 0.0), (x1, 1.16 - 0.012 * (i + 1), 0.0)], 0.062, 7, 'paint_red' if i % 2 else 'paint_white', mat=1)
    b.push((-4.95, 1.1, 0), (0, 0, 90))
    b.lathe([(0.27, -0.42), (0.29, -0.4), (0.27, -0.13), (0.29, -0.11), (0.27, 0.13), (0.29, 0.15), (0.27, 0.42)], 11, 'rust', 'ring', jit=0.01)
    b.pop()
    b.push((0.4, 0.86, 0.075), (0, 0, -1.6))
    b.box((1.25, 0.42, 0.03), col='paint_white', along=(1, 0, 0), jit=0.006, mat=1)
    for s in (1, -1):
        b.push((0, 0, 0), (0, 0 if s > 0 else 180, 0)).push((0, 0, 0.024))
        b.text('TUTUP', 0.24, 'paint_red', mat=1)
        b.pop().pop()
    b.pop()
    for x in (-0.1, 0.9):
        b.tube([(x, 1.1, 0.03), (x, 1.05, 0.06)], 0.012, 4, 'steel_dark')
    b.box((0.09, 0.11, 0.05), (4.3, 1.0, 0.14), col='steel', jit=0.004)
    return b


def rumah_burung():
    """Barn-owl box on a pole: estates put them up to keep the rats down."""
    b = Block('Rumah_Burung_Hantu', 73)
    b.tube([(0, -0.3, 0), (0, 4.4, 0)], [0.07, 0.06], 7, lambda i, k: mix('wood_grey', 'wood_dark', 0.6 * (k % 2)))
    b.push((0, 4.7, 0), (0, 0, 2))
    b.box((0.95, 0.55, 0.6), col='wood', along=(1, 0, 0), jit=0.01)
    b.poly([(-0.58, 0.26, -0.42), (-0.58, 0.26, 0.0), (-0.58, 0.55, 0.0)], 'wood_dark', both=True)
    for s in (-1, 1):
        q = [(-0.6, 0.55, 0), (0.6, 0.55, 0), (0.6, 0.24, 0.44 * s), (-0.6, 0.24, 0.44 * s)]
        b.poly(q, 'zinc', (0, 0.3, 1), both=True)
    for x in (-0.475, 0.475):
        b.poly([(x, 0.27, -0.3), (x, 0.27, 0.3), (x, 0.52, 0)], 'wood_dark', both=True)
    c = [(0.18 + 0.13 * math.cos(TAU * k / 9), -0.02 + 0.13 * math.sin(TAU * k / 9), 0.306) for k in range(9)]
    b.poly(c, 'black')
    for x in (0.145, 0.215):                                 # somebody is home
        b.poly([(x - 0.016, -0.0, 0.31), (x, -0.014, 0.31), (x + 0.016, 0.0, 0.31), (x, 0.014, 0.31)], '#ffe28a', mat=1)
    b.pop()
    return b


def batu():
    b = Block('Batu', 74)
    b.blob(0.13, (0, 0, 0), 2, lambda: mix('stone', 'stone_dark', b.rng.random() * 0.8), (1.1, 0.8, 1.0), 0.13)
    return b


def tebing():
    """Ten metres of river bank along X; the water is on the +Z side. The ends meet the next piece.
    It wears the ground's own material, so only the shape matters here."""
    b = Block('Tebing', 78)
    r = b.rng
    n = 13
    prof = [(-2.4, -0.05), (-1.5, 0.16), (-0.75, 0.3), (-0.2, 0.3), (0.12, 0.1), (0.42, -0.02), (0.8, -0.1)]
    rows = []
    for i in range(n + 1):
        x = -5 + 10.0 * i / n
        k = 0.0 if i in (0, n) else 1.0
        cut = k * r.uniform(-0.22, 0.2)
        rows.append([V(x + k * r.uniform(-0.16, 0.16), y * (1 + k * r.uniform(-0.4, 0.35)), z + cut * (1 if j > 2 else 0.4)) for j, (z, y) in enumerate(prof)])
    for i in range(n):
        for j in range(len(prof) - 1):
            b.poly([rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]], 'soil', (1, 0, 0.1))
    return b


def jembatan():
    """Palm trunks laid across the river and two worn plank tracks. 9 m wide, 20 m long (Z), top at 0.22."""
    b = Block('Jembatan', 75)
    r = b.rng
    for i in range(17):
        x = -4.25 + 8.5 * i / 16
        c = r.random()
        b.tube([(x + r.uniform(-0.05, 0.05), 0.0, -10.0 + r.uniform(-0.5, 0.3)), (x, 0.02, 0), (x + r.uniform(-0.05, 0.05), 0.0, 10.0 + r.uniform(-0.3, 0.5))], [0.255, 0.245, 0.235], 8,
               lambda i2, k: mix('trunk', 'trunk_dark', (0.2, 0.9)[k % 2] * 0.6 + 0.3 * c), cap_col='trunk_cut', along='ring', jit=0.05)
    for x in (-1.5, 1.5):
        for k in range(3):
            for j in range(5):
                b.box((0.3, 0.05, 4.0), (x + 0.33 * (k - 1), 0.255, -8.1 + 4.05 * j + r.uniform(-0.1, 0.1)), (0, r.uniform(-1, 1), 0), mix('wood', 'wood_grey', r.random()), (0, 0, 1), jit=0.006)
    for s in (-1, 1):
        for j in range(6):
            z = -9.0 + 3.6 * j
            post(b, 4.45 * s, 1.0 + r.uniform(-0.06, 0.06), 0.06, 'wood', z)
        b.tube([(4.45 * s, 0.86, -9.6), (4.47 * s, 0.8, -3), (4.43 * s, 0.84, 4), (4.45 * s, 0.85, 9.6)], 0.045, 6, lambda i, k: mix('wood', 'wood_dark', 0.7 * (k % 2)), cap_col='trunk_cut')
        for j in range(5):
            z = -7.2 + 3.6 * j
            b.tube([(4.45 * s, 0.82, z - 1.7), (4.45 * s, 0.6, z), (4.45 * s, 0.82, z + 1.7)], 0.012, 4, 'rope')
    return b


def pondok():
    """The hut. Same footprint and doorway as the collision boxes in Pondok.gd; the planks do not meet, so the lamp leaks out."""
    b = Block('Pondok', 76)
    r = b.rng
    W, H, T = 7.0, 3.2, 0.25

    def wall(length, yaw, z, skip=None, top=H):
        b.push((0, 0, 0), (0, yaw, 0)).push((0, 0, z))
        x = -length / 2
        while x < length / 2 - 0.02:
            w = min(r.uniform(0.2, 0.31), length / 2 - x)
            g = r.uniform(0.012, 0.04)
            y0, y1 = r.uniform(-0.02, 0.05), top - r.uniform(0.0, 0.06)
            if skip and x + w > skip[0] and x < skip[1]:
                y0 = 2.3
            if r.random() < 0.045 and not skip:
                y1 = 0.9 + r.random()                         # a board broken off half way
            c = mix(mix('wood', 'wood_grey', r.random()), 'wood_dark', r.random() * 0.5)
            b.box((w - g, y1 - y0, 0.045), (x + w / 2, (y0 + y1) / 2, r.uniform(-0.012, 0.012)), (0, 0, r.uniform(-0.6, 0.6)), c, (0, 1, 0), jit=0.004)
            x += w
        runs = [(-length / 2, skip[0]), (skip[1], length / 2)] if skip else [(-length / 2, length / 2)]
        for y in (0.55, 1.75):                                # rails the boards are nailed to
            for a, c in runs:
                b.box((c - a, 0.09, 0.05), ((a + c) / 2, y, -0.05), col='wood_dark', along=(1, 0, 0))
        b.pop().pop()
    wall(W, 0, W / 2, (-0.85, 0.85))
    wall(W, 180, W / 2)
    wall(W, 90, W / 2)
    wall(W, -90, W / 2)
    for x in (-3.5, 3.5):
        for z in (-3.5, 3.5):
            b.box((0.17, H + 0.1, 0.17), (x, H / 2, z), (0, r.uniform(-4, 4), 0), 'wood_dark', (0, 1, 0), jit=0.01)
    for x in (-0.92, 0.92):
        b.box((0.13, 2.4, 0.16), (x, 1.2, 3.5), col='wood_dark', along=(0, 1, 0), jit=0.008)
    b.box((2.1, 0.14, 0.18), (0, 2.36, 3.5), (0, 0, 1.2), 'wood_dark', (1, 0, 0), jit=0.008)
    # floor boards
    for k in range(18):
        b.box((0.36, 0.06, 7.0), (-3.3 + 0.388 * k, 0.22, 0), col=mix('wood_dark', 'wood', r.random() * 0.5), along=(0, 0, 1), faces='Y')
    b.box((1.9, 0.12, 0.6), (0, 0.1, 3.95), (0, 2, 0), 'wood_grey', (1, 0, 0), jit=0.01)
    # zinc roof: ridges in the sheet, one sheet slipped, rust along the laps
    ry, ey, ex, L = 4.75, 3.1, 4.25, 4.3
    for s in (-1, 1):
        n = 22
        for i in range(n):
            z0, z1 = lerp(-L, L, i / n), lerp(-L, L, (i + 1) / n)
            slip = 0.16 if (i // 4 == 2 and s > 0) else 0.0
            up = 0.035 if i % 2 else 0.0
            e0, e1 = V(ex * s + slip * s, ey - slip * 0.4 + up, z0), V(ex * s + slip * s, ey - slip * 0.4 + 0.035 - up, z1)
            t0, t1 = V(0.05 * s + slip * s, ry - slip * 0.4 + up, z0), V(0.05 * s + slip * s, ry - slip * 0.4 + 0.035 - up, z1)
            m0, m1 = t0.lerp(e0, 0.52), t1.lerp(e1, 0.52)
            c = mix('zinc', 'steel_dark', 0.55 * (i % 2))
            rust = mix(c, 'rust', 0.75 if r.random() < 0.4 else 0.12)
            for q, cc in (((t0, t1, m1, m0), c), ((m0, m1, e1, e0), rust)):
                q = list(q) if s > 0 else list(reversed(q))
                b.poly(q, cc, (s, -0.4, 0))
                b.poly([p - V(0, 0.02, 0) for p in reversed(q)], shade(cc, 0.5), (s, -0.4, 0))
    b.box((0.4, 0.05, 8.6), (0, ry + 0.03, 0), col='rust', along=(0, 0, 1))
    for z in (-3.5, 3.5):                                     # gables
        for k in range(12):
            x0 = -3.5 + 7.0 * k / 12
            x1 = x0 + 7.0 / 12 - 0.03
            h0, h1 = (ry - 0.12) - (ry - ey) * abs(x0) / ex, (ry - 0.12) - (ry - ey) * abs(x1) / ex
            q = [(x0, H - 0.02, z), (x1, H - 0.02, z), (x1, max(h1, H), z), (x0, max(h0, H), z)]
            b.poly(q, mix('wood', 'wood_dark', r.random()), (0, 1, 0), both=True)
    for z in (-3.5, 0, 3.5):
        b.box((7.3, 0.13, 0.13), (0, H, z), col='wood_dark', along=(1, 0, 0))
    # his faces, drying on the front wall
    for x, y, a, k in ((-2.9, 1.95, 6, 1.0), (-2.25, 1.6, -9, 0.85), (-1.55, 2.0, 4, 1.1), (1.5, 1.75, -5, 0.95), (2.15, 2.1, 11, 1.05), (2.85, 1.65, -4, 0.8)):
        b.push((x, y, 3.6), (0, 0, a), k)
        mask(b, eyes=False, seed_col='wood_grey' if k > 0.9 else 'wood')
        b.pop()
    # inside: bench with half-cut masks and chisels, a mat, a stool, sacks
    b.box((3.0, 0.09, 0.85), (-1.7, 1.02, -2.95), col='wood', along=(1, 0, 0), jit=0.01)
    for x in (-3.0, -0.4):
        for z in (-3.25, -2.65):
            b.box((0.1, 0.8, 0.1), (x, 0.62, z), col='wood_dark', along=(0, 1, 0))
    for x, a in ((-2.6, 20), (-1.9, -30), (-1.1, 75)):
        b.push((x, 1.13, -2.9), (-78, a, 0), 0.9)
        mask(b, eyes=False, seed_col='wood')
        b.pop()
    for k in range(5):
        x = -0.75 + 0.07 * k
        b.tube([(x, 1.08, -2.8), (x + 0.02, 1.08, -2.62)], [0.012, 0.014], 5, 'wood')
        b.box((0.016, 0.006, 0.12), (x - 0.005, 1.08, -2.87), col='steel', along=(0, 0, 1))
    b.box((1.0, 0.03, 2.1), (2.6, 0.27, -1.9), (0, 3, 0), 'sack_dark', (0, 0, 1))
    b.box((0.36, 0.07, 0.36), (-0.9, 0.72, -2.0), (0, 15, 0), 'wood', (1, 0, 0))
    for sx, sz in ((-0.13, -0.13), (0.13, -0.13), (-0.13, 0.13), (0.13, 0.13)):
        b.box((0.05, 0.46, 0.05), (-0.9 + sx, 0.47, -2.0 + sz), col='wood_dark', along=(0, 1, 0))
    for x, z, k in ((2.9, 2.6, 1.0), (2.35, 2.9, 0.9), (2.75, 2.75, 0.8)):
        b.blob(0.42 * k, (x, 0.5 + (0.5 if k < 0.85 else 0), z), 2, lambda: mix('sack', 'sack_dark', r.random()), (1, 0.75, 0.8), 0.06, (0, 1, 0))
    # lamp on its hook (the light itself is made in Pondok.gd)
    b.tube([(0, 3.2, 0), (0, 2.72, 0)], 0.008, 3, 'steel_dark')
    b.lathe([(0.0, 2.74), (0.17, 2.66), (0.18, 2.63)], 9, 'steel_dark', 'ring', caps=(False, False))
    b.lathe([(0.0, 2.73), (0.165, 2.655)], 9, 'steel', 'ring', caps=(False, True))
    lamp = Block('Bohlam', 2)
    lamp.blob(0.065, (0, 2.58, 0), 2, 'lamp', (1, 1.25, 1), 0.0)
    # a second bulb on a bent pipe over the door: the light people see from the road
    b.tube([(1.28, 2.62, 3.5), (1.28, 2.86, 3.72), (1.28, 2.84, 4.02), (1.28, 2.74, 4.06)], 0.017, 5, 'steel_dark')
    b.push((1.28, 0.0, 4.06))
    b.lathe([(0.02, 2.76), (0.15, 2.69), (0.17, 2.65)], 9, 'steel_dark', 'ring', caps=(False, False))
    b.lathe([(0.02, 2.75), (0.155, 2.67)], 9, 'steel', 'ring', caps=(False, True))
    b.pop()
    lamp.blob(0.07, (1.28, 2.6, 4.06), 2, 'lamp', (1, 1.25, 1), 0.0)
    return b, lamp


def save(out, name, block, mats=('Cukil',), extra=(), keep=True):
    report(name, block)
    obs = [block.to_object(mats)] + [e.to_object(m) for e, m in extra]
    export(os.path.join(out, name + '.gltf'), obs, blend=blend_path(name) if keep else None)


if __name__ == '__main__':
    o = out_dir()
    L = ('CukilDaun',)
    jobs = [('Semak', semak, L), ('Pakis', pakis, L), ('Rumput', rumput, L), ('Ilalang', ilalang, L), ('Tumpukan_Pelepah', shifted_stack, L), ('Sawit_Tumbang', tumbang, L),
            ('Papan_Larangan', papan_larangan, ('Cukil', 'CukilCat')), ('Portal', portal, ('Cukil', 'CukilCat')), ('Pagar', pagar, ('Cukil',)), ('Rumah_Burung_Hantu', rumah_burung, ('Cukil', 'CukilMata')), ('Batu', batu, ('Cukil',)),
            ('Jembatan', jembatan, ('Cukil',)), ('Tebing', tebing, ('Cukil',))]
    for code in ('A1', 'A2', 'B1', 'B2'):
        jobs.append(('Papan_Blok_' + code, lambda c=code: papan_blok(c), ('Cukil', 'CukilCat')))
    only = [a[7:].split(',') for a in sys.argv if a.startswith('--only=')]
    for nm, fn, m in jobs:
        if only and nm not in only[0]:
            continue
        reset()
        save(o, nm, fn(), m)
    if not only or 'Pondok' in only[0]:
        reset()
        hut, bulb = pondok()
        save(o, 'Pondok', hut, ('Cukil',), ((bulb, ('CukilNyala',)),))
