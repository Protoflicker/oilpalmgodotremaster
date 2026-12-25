"""The foreman's house, inside: doors, windows, lamps, furniture and the things that lie about.

A planter's house from about 1935. Dark hardwood, brass, rattan and enamel, all of it old and mended by one
tidy man. Every model goes to '3D Asset/Rumah'. Parts that move are objects of their own with the origin at
the pivot, and they all sit side by side in the file.

    blender -b --factory-startup --python art_src/blender/rumah.py -- --only=Pintu,Peti
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403

INK.update({
    'jati': '#84502f',          # old hardwood, oiled every year
    'jalusi': '#3f6652',        # shutter green
    'krem': '#d9cda6',          # paper, cream paint
    'kuningan': '#bd933c',      # brass
    'rotan': '#c99d5d',         # rattan
    'tinta': '#2b2b4c',         # writing ink
})

C, N, T, D = range(4)           # what a face is made of
BAHAN = ('Cukil', 'CukilNyala', 'CukilCat', 'CukilDaun')


def luas(q):
    return sum(q[i][0] * q[(i + 1) % len(q)][1] - q[(i + 1) % len(q)][0] * q[i][1] for i in range(len(q))) / 2


class Ukir(Block):
    """The kit's block with a few more knives."""

    def putar(self, prof, sides=10, col='wood', along='ring', jit=0.0, mat=None, fase=0.0, pipih=(1, 1)):
        """Turned round Y. prof: (radius, height) points, up the outside, over the rim, down the inside.
        A radius of 0 closes the end. col may be a function (i, k)."""
        rings = []
        for r, y in prof:
            if r < 1e-5:
                rings.append([self.vert((0, y, 0))])
                continue
            ids = []
            for k in range(sides):
                a = TAU * (k + fase) / sides
                q = r * (1 + self.rng.uniform(-jit, jit))
                ids.append(self.vert((math.sin(a) * q * pipih[0], y, math.cos(a) * q * pipih[1])))
            rings.append(ids)
        for i in range(len(prof) - 1):
            A, B = rings[i], rings[i + 1]
            if len(A) == 1 and len(B) == 1:
                continue
            dr, dy = prof[i + 1][0] - prof[i][0], prof[i + 1][1] - prof[i][1]
            for k in range(sides):
                k2 = (k + 1) % sides
                a = TAU * (k + 0.5 + fase) / sides
                al = (math.cos(a), 0, -math.sin(a)) if along == 'ring' else (math.sin(a) * dr, dy, math.cos(a) * dr)
                c = col(i, k) if callable(col) else col
                if len(A) == 1:
                    q = (A[0], B[k2], B[k])
                elif len(B) == 1:
                    q = (A[k], A[k2], B[0])
                else:
                    q = (A[k], A[k2], B[k2], B[k])
                self.face(q, c, al, mat)

    def tempel(self, p, n=(0, 0, 1), putar=0.0, skala=1.0):
        """Work on a surface: local XY lies on it, +Z is its normal n. On a floor the top of the page is -Z."""
        n = V(n).normalized()
        u = (UP if abs(n.y) < 0.9 else V(0, 0, -1)).cross(n).normalized()
        m = Matrix((u, n.cross(u), n)).transposed().to_4x4()
        m.translation = V(p)
        return self.push_m(m @ Matrix.Rotation(math.radians(putar), 4, 'Z') @ Matrix.Scale(skala, 4))

    def gores(self, p0, p1, w, col, z=0.0016, mat=None, both=False):
        """One gouge cut on the local XY plane: a lens from p0 to p1."""
        p0, p1 = V(p0[0], p0[1], z), V(p1[0], p1[1], z)
        d = p1 - p0
        s = V(-d.y, d.x, 0).normalized() * w / 2
        q = p0.lerp(p1, self.rng.uniform(0.35, 0.65))
        self.poly([p0, q - s, p1, q + s], col, d, mat=mat, both=both)

    def garis(self, p0, p1, w, col, z=0.0016, mat=None, both=False):
        """A straight strip on the local XY plane."""
        p0, p1 = V(p0[0], p0[1], z), V(p1[0], p1[1], z)
        d = p1 - p0
        s = V(-d.y, d.x, 0).normalized() * w / 2
        self.poly([p0 - s, p1 - s, p1 + s, p0 + s], col, d, mat=mat, both=both)

    def datar(self, pts, col, z=0.0, along=(1, 0, 0), mat=None, both=False):
        """A flat shape on the local XY plane, facing +Z whichever way it was drawn."""
        pts = list(pts)
        if luas(pts) < 0:
            pts.reverse()
        self.poly([(x, y, z) for x, y in pts], col, along, mat=mat, both=both)

    def persegi(self, x0, y0, x1, y1, col, z=0.0, along=(1, 0, 0), mat=None, both=False, jit=0.0):
        r = self.rng
        self.datar([(x + r.uniform(-jit, jit), y + r.uniform(-jit, jit)) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))], col, z, along, mat, both)

    def bundar(self, x, y, r, col, z=0.0, n=9, mat=None, along=(1, 0, 0), ry=None, fase=0.0, both=False):
        self.datar([(x + r * math.cos(TAU * (k + fase) / n), y + (ry or r) * math.sin(TAU * (k + fase) / n)) for k in range(n)], col, z, along, mat, both)

    def lempeng(self, pts, z0, z1, col, along=(1, 0, 0), tepi=None, mat=None, belakang=True, depan=True):
        """A board cut to an outline in XY, from z0 to z1."""
        pts = list(pts)
        if luas(pts) < 0:
            pts.reverse()
        if depan:
            self.poly([(x, y, z1) for x, y in pts], col, along, mat=mat)
        if belakang:
            self.poly([(x, y, z0) for x, y in reversed(pts)], col, along, mat=mat)
        for i in range(len(pts)):
            a, c = pts[i], pts[(i + 1) % len(pts)]
            self.poly([(*a, z0), (*c, z0), (*c, z1), (*a, z1)], tepi or shade(col, 0.8), (c[0] - a[0], c[1] - a[1], 0), mat=mat)

    def paku(self, p, n=(0, 0, 1), r=0.007, col='steel_dark', h=0.003, sisi=4):
        """A nail or rivet head."""
        self.tempel(p, n, self.rng.uniform(0, 90))
        ring = [self.vert((r * math.cos(TAU * k / sisi), r * math.sin(TAU * k / sisi), 0)) for k in range(sisi)]
        c = self.vert((0, 0, h))
        for k in range(sisi):
            self.face((ring[k], ring[(k + 1) % sisi], c), col if k % 2 else shade(col, 1.35), (1, 0, 0))
        self.pop()

    def gelang(self, pts, r, sisi=4, col='steel_dark', mat=None, pipih=1.0):
        """A closed ring through points in the local XY plane."""
        pts = [V(p[0], p[1], 0) for p in pts]
        if luas(pts) < 0:
            pts.reverse()
        n = len(pts)
        rings, tan = [], []
        for i in range(n):
            t = (pts[(i + 1) % n] - pts[i - 1]).normalized()
            o = V(t.y, -t.x, 0)
            rings.append([self.vert(pts[i] + o * math.cos(TAU * (k + 0.5) / sisi) * r + V(0, 0, math.sin(TAU * (k + 0.5) / sisi) * r * pipih)) for k in range(sisi)])
            tan.append(t)
        for i in range(n):
            j = (i + 1) % n
            for k in range(sisi):
                k2 = (k + 1) % sisi
                c = col(i, k) if callable(col) else col
                self.face((rings[i][k], rings[j][k], rings[j][k2], rings[i][k2]), c, pts[j] - pts[i], mat)

    def lingkar(self, R, r, n=10, sisi=4, col='steel_dark', ry=None, mat=None, pipih=1.0):
        self.gelang([(R * math.cos(TAU * k / n), (ry or R) * math.sin(TAU * k / n)) for k in range(n)], r, sisi, col, mat, pipih)

    def rantai(self, jalur, pj=0.082, lb=0.046, r=0.0075, col='steel_dark', sisi=3):
        """Chain links along a line of points. pj, lb: length and width of one link."""
        jalur = [V(p) for p in jalur]
        L = [0.0]
        for a, c in zip(jalur, jalur[1:]):
            L.append(L[-1] + (c - a).length)
        langkah = pj - 2.6 * r
        n = max(1, round(L[-1] / langkah))

        def at(s):
            for i in range(len(jalur) - 1):
                if s <= L[i + 1] or i == len(jalur) - 2:
                    return jalur[i].lerp(jalur[i + 1], (s - L[i]) / max(1e-6, L[i + 1] - L[i]))
        a, c, k = lb / 2 - r, pj / 2 - r, (pj - lb) / 2
        ring = [(-c, -a * 0.45), (-k * 0.8, -a), (k * 0.8, -a), (c, -a * 0.45), (c, a * 0.45), (k * 0.8, a), (-k * 0.8, a), (-c, a * 0.45)]
        for i in range(n):
            p, d = at(L[-1] * (i + 0.5) / n), (at(L[-1] * min(1, (i + 1) / n)) - at(L[-1] * i / n)).normalized()
            v = V(0, 0, 1).cross(d).normalized()
            m = Matrix((d, v, d.cross(v))).transposed().to_4x4()
            m.translation = p
            self.push_m(m @ Matrix.Rotation(math.radians(38 + 90 * (i % 2) + self.rng.uniform(-9, 9)), 4, 'X'))
            t = col(i) if callable(col) else mix(col, 'rust', 0.35 * self.rng.random())
            self.gelang(ring, r, sisi, t)
            self.pop()

    def tali(self, jalur, r=0.008, col='rope', sisi=5, ujung=(True, True)):
        """Rope: a tube with two twisted strands of colour."""
        self.tube(jalur, r, sisi, lambda i, k: col if (i + k) % 2 else shade(col, 0.68), ujung, twist=0.35)

    def papan(self, size, pos, rot=(0, 0, 0), a='wood', b='wood_dark', k=0.6, along=None, jit=0.003, paku=None, mat=None):
        """A plank in its own shade between two colours."""
        self.box(size, pos, rot, mix(a, b, self.rng.random() * k), along, jit=jit, mat=mat)

    def coret(self, w, h, baris, col='tinta', tebal=0.0045, z=0.0012, kata=5, rapi=True):
        """Handwriting seen from a little way off: rows of words with a ragged upper edge, centred on 0, 0."""
        r = self.rng
        for i in range(baris):
            y = h / 2 - h * (i + 0.7) / baris
            x = -w / 2 + (0.0 if i or not rapi else w * 0.08)
            akhir = w / 2 - (w * r.uniform(0.0, 0.12) if i < baris - 1 else w * 0.45)
            while x < akhir - w * 0.05:
                p = min(w / kata * r.uniform(0.45, 1.25), akhir - x)
                n = max(2, round(p / (tebal * 2.2)))
                atas = [(x + p * j / n, y + tebal * (r.uniform(0.45, 0.8) if j % 2 else r.uniform(0.9, 1.7))) for j in range(n + 1)]
                self.datar([(x, y - tebal * 0.25), (x + p, y - tebal * 0.15)] + atas[::-1], col, z, mat=T)
                x += p + tebal * r.uniform(1.0, 1.9)

    def pas(self, lo, hi):
        """Stretch everything cut so far to exactly this box. None leaves a direction alone."""
        for i in range(3):
            if lo[i] is None:
                continue
            a, c = min(p[i] for p in self.v), max(p[i] for p in self.v)
            for p in self.v:
                p[i] = lo[i] + (p[i] - a) * (hi[i] - lo[i]) / (c - a)


class Barang:
    """One model: its parts, each cut round its own pivot."""

    def __init__(self, seed=1):
        self.seed, self.isi = seed, []

    def bagian(self, name='Badan', pivot=(0, 0, 0), induk=None):
        b = Ukir(name, self.seed * 37 + len(self.isi))
        self.isi.append((b, V(pivot), induk))
        return b


def simpan(out, name, m):
    obs = {}
    for b, pivot, induk in m.isi:
        used = sorted(set(b.fmat))
        b.fmat = [used.index(k) for k in b.fmat]
        ob = b.to_object([BAHAN[k] for k in used])
        ob.location = g2b(pivot)
        if induk:
            ob.parent = obs[induk]
        obs[b.name] = ob
    lo = [min((p + q)[i] for b, q, _ in m.isi for p in b.v) for i in range(3)]
    hi = [max((p + q)[i] for b, q, _ in m.isi for p in b.v) for i in range(3)]
    export(os.path.join(out, 'Rumah', name + '.gltf'), list(obs.values()))
    print('MODEL %-18s %5d tris  x %.3f..%.3f  y %.3f..%.3f  z %.3f..%.3f  %s' % (
        name, sum(b.tris() for b, _, _ in m.isi), lo[0], hi[0], lo[1], hi[1], lo[2], hi[2], ' '.join(b.name for b, _, _ in m.isi)))


def dua_sisi(b, x=0.0):
    """Both faces of a leaf: yields +1 with +Z towards you, then -1 turned round. x is the middle of the leaf."""
    for s in (1, -1):
        b.push((x, 0, 0), (0, 0 if s > 0 else 180, 0))
        yield s
        b.pop()


# ================================================================ 1. doors, windows, lamps, crates
def kusen_pintu(m, a, c, lx=0.475, ly=2.10, w=0.435, h=2.06, lis=0.06, kasar=0.0015):
    """Two jambs and a lintel, 0.20 deep, with a narrow casing on both faces of the wall."""
    b = m.bagian('Kusen')
    t = lx - w
    for s in (-1, 1):
        b.papan((t, h, 0.2), (s * (w + t / 2), h / 2, 0), (0, 0, 0), a, c, 0.5, UP, 0.0)
        for f in (-1, 1):
            b.papan((lis + t * 0.6, h + 0.012, 0.03), (s * (w + t * 0.4 + (lis + t * 0.6) / 2), (h + 0.012) / 2, 0.089 * f), (0, 0, b.rng.uniform(-0.1, 0.1)), a, c, 0.7, UP, kasar)
    b.papan((lx * 2, ly - h, 0.2), (0, (ly + h) / 2, 0), (0, 0, 0), a, c, 0.5, (1, 0, 0), 0.0)
    for f in (-1, 1):
        b.papan(((lx + lis) * 2 + 0.03, 0.085, 0.036), (0, h + 0.054, 0.088 * f), (0, 0, b.rng.uniform(-0.15, 0.15)), a, c, 0.4, (1, 0, 0), kasar)
    return b


def panel_timbul(b, x0, y0, x1, y1, z0, z1, k, col):
    """A raised panel: a flat field with four sloping edges."""
    o = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0)]
    i = [(x0 + k, y0 + k, z1), (x1 - k, y0 + k, z1), (x1 - k, y1 - k, z1), (x0 + k, y1 - k, z1)]
    for j in range(4):
        q = (j + 1) % 4
        b.poly([o[j], o[q], i[q], i[j]], shade(col, 0.86 if j in (0, 1) else 1.1), V(o[q]) - V(o[j]))
    b.poly(i, col, UP)


def kenop(b, x, y, z, s=1.0, col='kuningan'):
    """A turned brass knob on a round plate, standing out to +Z."""
    b.push((x, y, z), (90, 0, 0), s)
    b.putar([(0.027, 0), (0.025, 0.006), (0.0095, 0.009), (0.0095, 0.03), (0.027, 0.041), (0.019, 0.058), (0, 0.062)], 7, lambda i, k: shade(col, (0.8, 1, 0.7, 0.9, 1.15, 1.25)[i]))
    b.pop()


def lubang_kunci(b, x, y, z, s=1.0, col='kuningan'):
    """A keyhole plate."""
    b.push((x, y, z), (0, 0, 0), s)
    b.lempeng([(-0.016, -0.034), (0.016, -0.034), (0.021, -0.02), (0.021, 0.022), (0.012, 0.038), (-0.012, 0.038), (-0.021, 0.022), (-0.021, -0.02)], 0, 0.003, col, UP, belakang=False)
    b.datar([(-0.004, -0.02), (0.004, -0.02), (0.0035, 0.004), (0.0075, 0.011), (0.004, 0.019), (-0.004, 0.019), (-0.0075, 0.011), (-0.0035, 0.004)], 'black', 0.0042)
    b.pop()


def pintu():
    """House door with two raised panels; the crack in the upper one is held together by three bow-tie keys."""
    m = Barang(1)
    kusen_pintu(m, 'jati', 'wood_dark')
    d = m.bagian('Daun', (-0.43, 0, 0))
    st, W = 0.118, 0.86
    d.push((W / 2, 0, 0))
    for s in (-1, 1):
        d.papan((st, 2.04, 0.045), (s * (W - st) / 2, 1.03, 0), (0, 0, 0), 'jati', 'wood_dark', 0.35, UP, 0.0012)
    for y0, y1 in ((0.012, 0.25), (0.92, 1.09), (1.915, 2.048)):
        d.papan((W - 2 * st, y1 - y0, 0.043), (0, (y0 + y1) / 2, 0), (0, 0, 0), 'jati', 'wood_dark', 0.35, (1, 0, 0), 0.001)
    d.pop()
    for s in dua_sisi(d, W / 2):
        x = W / 2 - st
        panel_timbul(d, -x, 0.25, x, 0.92, 0.006, 0.0185, 0.062, mix('jati', 'wood', 0.45))
        panel_timbul(d, -x, 1.09, x, 1.915, 0.006, 0.0185, 0.062, mix('jati', 'wood', 0.3))
        kenop(d, 0.37 * s, 1.0, 0.0225)
        lubang_kunci(d, 0.37 * s, 0.875, 0.0225)
        d.datar([(0.37 * s - 0.045, 0.955), (0.37 * s + 0.04, 0.945), (0.37 * s + 0.05, 1.05), (0.37 * s - 0.02, 1.075), (0.37 * s - 0.052, 1.02)], mix('jati', 'trunk_cut', 0.55), 0.0233, UP)     # worn by hands
        # the crack and its keys
        xs = [(0.05, 1.18), (0.075, 1.36), (0.045, 1.55), (0.07, 1.72), (0.055, 1.83)]
        for a, c in zip(xs, xs[1:]):
            d.gores((a[0] * s, a[1] - 0.012), (c[0] * s, c[1] + 0.012), 0.009, 'black', 0.0194)
        for y in (1.27, 1.47, 1.68):
            d.tempel((0.062 * s, y, 0.0205), (0, 0, 1), d.rng.uniform(-6, 6))
            d.datar([(-0.04, -0.017), (0, -0.007), (0.04, -0.017), (0.04, 0.017), (0, 0.007), (-0.04, 0.017)], 'trunk_cut')
            d.pop()
        # a new piece let into the foot of the door
        if s > 0:
            d.persegi(-0.43, 0.014, -0.29, 0.13, 'trunk_cut', 0.0236, jit=0.003)
            for x, y in ((-0.41, 0.035), (-0.31, 0.035), (-0.41, 0.11), (-0.31, 0.11)):
                d.paku((x, y, 0.0236), r=0.005)
    for y in (0.3, 1.02, 1.78):
        d.tube([(0.002, y - 0.05, 0.022), (0.002, y + 0.05, 0.022)], 0.009, 5, 'steel_dark')
    return m


def pintu_papan():
    """Shed door: five planks, a Z brace, one new plank, and a hole gnawed at the bottom."""
    m = Barang(2)
    kusen_pintu(m, 'wood_grey', 'wood_dark', kasar=0.005)
    d = m.bagian('Daun', (-0.43, 0, 0))
    w = 0.86 / 5
    for i in range(5):
        x0, x1 = w * i + 0.002, w * (i + 1) - d.rng.uniform(0.004, 0.011)
        y0, y1 = 0.012 + d.rng.uniform(0, 0.012), 2.05 - d.rng.uniform(0.0, 0.025)
        c = mix('trunk_cut', 'wood', 0.4) if i == 1 else mix('wood_grey', 'wood_dark', d.rng.uniform(0.1, 0.6))
        o = [(x0, y0), (x1, y0 + 0.006), (x1, y1), (x0, y1 - 0.008)]
        if i == 3:
            o = [(x0, y0), (x0 + 0.035, y0), (x0 + 0.045, 0.075), (x0 + 0.08, 0.1), (x0 + 0.118, 0.078), (x0 + 0.128, y0), (x1, y0), (x1, y1), (x0, y1)]
        d.lempeng(o, -0.021, 0.006, c, UP)
        if i != 1:
            for s in (1, -1):                                   # weather cracks
                x = lerp(x0, x1, d.rng.uniform(0.25, 0.75))
                y = d.rng.uniform(0.35, 1.5)
                q = [(x, y, 0.0072), (x + 0.004, y + 0.17, 0.0072), (x - 0.003, y + 0.36, 0.0072), (x - 0.004, y + 0.17, 0.0072)]
                d.poly(q if s > 0 else [(a, b, -0.0222) for a, b, _ in reversed(q)], 'black', UP)
    for y in (0.34, 1.72):
        d.papan((0.82, 0.135, 0.02), (0.43, y, 0.0165), (0, 0, d.rng.uniform(-0.5, 0.5)), 'wood_grey', 'wood', 0.8, (1, 0, 0), 0.003)
        for i in range(5):
            d.paku((w * (i + 0.5), y + 0.03 * (-1) ** i, 0.0268), r=0.008)
            d.paku((w * (i + 0.5), y + 0.03 * (-1) ** i, -0.0212), (0, 0, -1), r=0.006)
    p0, p1 = V(0.09, 0.405, 0), V(0.77, 1.655, 0)
    t = (p1 - p0).normalized()
    n = V(-t.y, t.x, 0) * 0.06
    d.lempeng([(p0 - n)[:2], (p0 + V(0.07, 0, 0) - n * 0.2)[:2], (p1 + n * 0.2)[:2], (p1 + n)[:2], (p1 - V(0.07, 0, 0) + n * 0.2)[:2], (p0 - n * 0.2)[:2]] if False else
              [(0.045, 0.408), (0.165, 0.408), (0.815, 1.652), (0.695, 1.652)], 0.0065, 0.026, mix('wood', 'wood_dark', 0.35), t)
    for z, f in ((0.006, 1), (-0.021, -1)):                      # a worn wooden grip on both sides
        d.box((0.035, 0.19, 0.022), (0.79, 1.03, z + 0.034 * f), col='wood', along=UP, chamfer=0.007)
        for y in (0.955, 1.105):
            d.box((0.03, 0.03, 0.03), (0.79, y, z + 0.013 * f), col='wood_dark', along=(0, 0, 1))
    for y in (0.34, 1.72):                                       # strap hinges
        d.lempeng([(-0.004, y - 0.02), (0.3, y - 0.011), (0.34, y), (0.3, y + 0.011), (-0.004, y + 0.02)], 0.0268, 0.031, 'steel_dark', belakang=False)
        d.tube([(0, y - 0.035, 0.024), (0, y + 0.035, 0.024)], 0.011, 5, 'steel_dark')
        for x in (0.06, 0.16, 0.26):
            d.paku((x, y, 0.031), r=0.006, col='steel')
    return m


def pintu_gudang():
    """Heavy double door of a store: planks, ledges and braces, long iron straps, half a word on each leaf."""
    m = Barang(3)
    b = m.bagian('Kusen')
    for s in (-1, 1):
        b.papan((0.028, 2.77, 0.2), (1.286 * s, 1.385, 0), (0, 0, 0), 'wood_grey', 'wood_dark', 0.6, UP, 0)
        for f in (-1, 1):
            b.papan((0.15, 2.8, 0.04), (1.36 * s, 1.4, 0.088 * f), (0, 0, b.rng.uniform(-0.15, 0.15)), 'wood_dark', 'wood', 0.5, UP, 0.004)
    b.papan((2.6, 0.03, 0.2), (0, 2.785, 0), (0, 0, 0), 'wood_grey', 'wood_dark', 0.6, (1, 0, 0), 0)
    for f in (-1, 1):
        b.papan((2.96, 0.17, 0.05), (0, 2.875, 0.09 * f), (0, 0, 0.2 * f), 'wood_dark', 'wood', 0.4, (1, 0, 0), 0.005)
    for nama, s in (('Daun_Kiri', 1), ('Daun_Kanan', -1)):
        d = m.bagian(nama, (-1.27 * s, 0, 0))
        # drawn as the left leaf, x running from the hinge to the middle; the right one is its mirror
        L, w = 1.262, 1.262 / 6
        for i in range(6):
            x0, x1 = w * i + 0.003, w * (i + 1) - d.rng.uniform(0.004, 0.012)
            y0, y1 = 0.02 + d.rng.uniform(0, 0.018), 2.755 - d.rng.uniform(0, 0.02)
            c = mix(mix('wood', 'wood_grey', d.rng.random()), 'wood_dark', d.rng.random() * 0.55)
            if s < 0 and i == 4:
                c = 'trunk_cut'
            d.lempeng([(x0 * s, y0), (x1 * s, y0), (x1 * s, y1), (x0 * s, y1)], -0.03, 0.012, c, UP)
        for y in (0.35, 1.4, 2.45):
            d.papan((L - 0.04, 0.17, 0.028), (L / 2 * s, y, 0.0255), (0, 0, d.rng.uniform(-0.3, 0.3)), 'wood_dark', 'wood', 0.5, (1, 0, 0), 0.003)
            d.papan((L - 0.04, 0.12, 0.022), (L / 2 * s, y, -0.0405), (0, 0, d.rng.uniform(-0.3, 0.3)), 'wood_dark', 'wood', 0.5, (1, 0, 0), 0.003)
        for y0, y1 in ((0.435, 1.315), (1.485, 2.365)):
            d.lempeng([(0.05 * s, y0), (0.21 * s, y0), ((L - 0.05) * s, y1), ((L - 0.21) * s, y1)], 0.0125, 0.036, mix('wood', 'wood_dark', 0.4), (s * 1.0, 0.85, 0))
        for y in (0.35, 2.45):                                   # straps
            d.lempeng([(-0.01 * s, y - 0.04), (0.8 * s, y - 0.024), (0.86 * s, y - 0.05), (0.93 * s, y), (0.86 * s, y + 0.05), (0.8 * s, y + 0.024), (-0.01 * s, y + 0.04)], 0.0395, 0.048, 'steel_dark', belakang=False)
            d.tube([(0, y - 0.07, 0.036), (0, y + 0.07, 0.036)], 0.02, 6, 'steel_dark')
            for x in (0.1, 0.32, 0.54, 0.76):
                d.paku((x * s, y, 0.048), r=0.013, h=0.007, col='steel')
        for z, f in ((0.04, 1), (-0.052, -1)):                   # iron pulls, one on each face
            d.tube([(1.15 * s, 1.0, z), (1.15 * s, 1.03, z + 0.055 * f), (1.15 * s, 1.27, z + 0.055 * f), (1.15 * s, 1.3, z)], 0.013, 5, 'steel', (False, False), up=(1, 0, 0))
            for y in (0.985, 1.315):
                d.box((0.06, 0.05, 0.008), (1.15 * s, y, z), col='steel_dark')
        d.push((L / 2 * s, 1.93, 0.0132))                        # stencil, worn, painted over the boards between the ledges
        d.pop()
        for k, h in enumerate('GUD' if s > 0 else 'ANG'):
            x = (0.31 + 0.32 * k) if s > 0 else -(0.95 - 0.32 * k)
            d.push((x, 1.9, 0.0385))
            d.text(h, 0.36, mix('paint_white', 'wood', 0.25), mat=T)
            d.pop()
    return m


def engkol(b):
    """The crank: hub at 0, arm along +X bending away from the door, wooden grip along +Z."""
    b.push((0, 0, 0.006), (90, 0, 0))
    b.putar([(0.022, 0), (0.037, 0), (0.037, 0.056), (0.03, 0.066), (0.019, 0.066)], 8, lambda i, k: mix('steel_dark', 'steel', 0.35 + 0.3 * (k % 2)), fase=0.5)
    b.pop()
    jalur = [(0.022, 0.036, 0.017), (0.1, 0.05, 0.0165), (0.19, 0.105, 0.0155), (0.27, 0.128, 0.015), (0.372, 0.13, 0.0165)]
    for i in range(len(jalur) - 1):
        (x0, z0, w0), (x1, z1, w1) = jalur[i], jalur[i + 1]
        h = 0.0085
        a = [(x0, -w0, z0 - h), (x0, w0, z0 - h), (x0, w0, z0 + h), (x0, -w0, z0 + h)]
        c = [(x1, -w1, z1 - h), (x1, w1, z1 - h), (x1, w1, z1 + h), (x1, -w1, z1 + h)]
        t = (x1 - x0, 0, z1 - z0)
        for j in range(4):
            q = (j + 1) % 4
            b.poly([a[q], a[j], c[j], c[q]], 'steel' if j == 2 else mix('steel_dark', 'steel', 0.4), t)
        if i == len(jalur) - 2:
            b.poly(list(reversed(c)), 'steel', UP)
    b.push((0.352, 0, 0.136), (90, 0, 0))
    b.putar([(0.012, 0), (0.012, 0.014), (0.017, 0.016), (0.0235, 0.06), (0.021, 0.11), (0.015, 0.13), (0, 0.133)], 8, lambda i, k: ('steel', 'wood_dark', 'wood', 'wood', 'trunk_cut', 'trunk_cut')[i] if (k + i) % 3 else 'wood_dark', 'axis')
    b.pop()


def kunci_besar(b, L=0.18):
    """An old iron key lying in the XY plane: bow at -X, bit at +X hanging to -Y. Centred on its length."""
    x0 = -L / 2
    b.push((x0 + 0.031, 0, 0))
    b.gelang([(-0.024, -0.008), (-0.014, -0.027), (0.008, -0.028), (0.024, -0.012), (0.024, 0.012), (0.008, 0.028), (-0.014, 0.027), (-0.024, 0.008)], 0.0068, 4, lambda i, k: 'steel' if k == 0 else mix('steel_dark', 'rust', 0.4), pipih=0.8)
    b.pop()
    b.push((x0 + 0.058, 0, 0), (0, 0, -90))
    s = L - 0.058
    b.putar([(0, 0), (0.0115, 0.002), (0.0115, 0.009), (0.0065, 0.012), (0.0065, 0.026), (0.0095, 0.028), (0.0095, 0.034), (0.0062, 0.036), (0.0062, s - 0.003), (0, s)], 6, lambda i, k: 'steel' if (k + i) % 3 == 0 else 'steel_dark', 'axis')
    b.pop()
    x1 = L / 2
    b.lempeng([(x1 - 0.036, -0.003), (x1 - 0.036, -0.033), (x1 - 0.027, -0.033), (x1 - 0.027, -0.022), (x1 - 0.02, -0.022), (x1 - 0.02, -0.036), (x1 - 0.007, -0.036), (x1 - 0.007, -0.003)], -0.0045, 0.0045, 'steel', UP)


def gembok(b, s=1.0, col='kuningan'):
    """A padlock hanging from the origin (the inside of its shackle)."""
    b.push((0, 0, 0), (0, 0, 0), s)
    b.tube([(-0.027, -0.05, 0), (-0.027, -0.012, 0), (-0.016, 0.006, 0), (0.016, 0.006, 0), (0.027, -0.012, 0), (0.027, -0.05, 0)], 0.0075, 5, 'steel', (False, False), up=(0, 0, 1))
    b.box((0.1, 0.095, 0.042), (0, -0.092, 0), col=col, along=(1, 0, 0), chamfer=0.012)
    b.box((0.104, 0.012, 0.046), (0, -0.05, 0), col=shade(col, 0.7), along=(1, 0, 0))
    for f in (1, -1):
        b.push((0, -0.095, 0), (0, 0 if f > 0 else 180, 0))
        b.bundar(0, 0, 0.02, shade(col, 1.2), 0.0218, 7)
        b.datar([(-0.003, -0.014), (0.003, -0.014), (0.0055, 0.006), (0, 0.012), (-0.0055, 0.006)], 'black', 0.023)
        b.pop()
    b.pop()


def pintu_besi():
    """The cellar door: boiler plate and rivets, scorched, with a brass letter slot. It wants a key, a crank and a bolt cutter."""
    m = Barang(4)
    besi, gelap = mix('steel_dark', 'steel', 0.38), 'steel_dark'
    b = m.bagian('Kusen')
    for s in (-1, 1):
        b.box((0.022, 1.85, 0.2), (0.4595 * s, 0.925, 0), col=gelap, along=UP)                       # lining
        b.box((0.044, 1.85, 0.045), (0.4265 * s, 0.925, -0.0545), col=mix(gelap, 'rust', 0.4), along=UP)     # stop
        b.box((0.085, 1.94, 0.055), (0.4945 * s, 0.97, 0.0745), col=mix(gelap, 'rust', 0.25), along=UP, jit=0.002)
        for i in range(8):
            b.paku((0.4945 * s, 0.1 + 0.246 * i, 0.102), r=0.014, h=0.01, col=gelap, sisi=5)
    b.box((0.9, 0.05, 0.045), (0, 1.826, -0.0545), col=mix(gelap, 'rust', 0.4), along=(1, 0, 0))
    b.box((1.1, 0.09, 0.06), (0, 1.895, 0.0745), col=mix(gelap, 'rust', 0.15), along=(1, 0, 0), jit=0.002)
    b.box((0.9, 0.009, 0.2), (0, 0.0045, 0), col=mix(gelap, 'steel', 0.3), along=(1, 0, 0))
    for i in range(5):
        b.paku((-0.36 + 0.18 * i, 1.895, 0.105), r=0.014, h=0.01, col=gelap, sisi=5)
    for x in (-0.4945, 0.4945):                                  # eyes for the chain
        for y in (0.73, 0.88):
            b.push((x, y, 0.118), (90, 0, 0))
            b.lingkar(0.017, 0.006, 6, 3, 'steel')
            b.pop()
    d = m.bagian('Daun', (-0.45, 0, 0))
    F = 0.03
    d.push((0.45, 0, 0))
    for y0, y1, c in ((0.012, 0.62, mix(besi, 'rust', 0.42)), (0.62, 1.26, besi), (1.26, 1.84, mix(besi, 'paint_blue_dark', 0.3))):
        d.box((0.886, y1 - y0, 0.055), (0, (y0 + y1) / 2, 0.0025), col=c, along=(1, 0, 0) if y0 < 0.1 else UP)
    # soot: the fire that licked this plate came from below and from the left
    r = d.rng
    lidah = [([(-0.4, 0.09), (-0.05, 0.09), (-0.1, 0.24), (-0.07, 0.36), (-0.15, 0.3), (-0.17, 0.47), (-0.14, 0.58), (-0.23, 0.49), (-0.27, 0.33), (-0.31, 0.57), (-0.36, 0.42)], 'black'),
             ([(0.03, 0.09), (0.33, 0.09), (0.27, 0.2), (0.29, 0.31), (0.21, 0.24), (0.17, 0.4), (0.12, 0.22), (0.08, 0.27)], 'black'),
             ([(-0.38, 0.68), (-0.27, 0.68), (-0.23, 0.82), (-0.26, 0.97), (-0.2, 1.12), (-0.29, 1.02), (-0.32, 1.18), (-0.38, 1.04)], mix('black', besi, 0.2)),
             ([(-0.38, 1.32), (-0.31, 1.32), (-0.27, 1.47), (-0.3, 1.63), (-0.33, 1.5), (-0.38, 1.6)], mix('black', besi, 0.25))]
    for o, c in lidah:
        d.datar(o, c, F + 0.0012, UP)
    for o in ([(0.2, 0.42), (0.38, 0.4), (0.38, 0.56), (0.31, 0.5), (0.26, 0.57)], [(0.12, 1.55), (0.38, 1.5), (0.38, 1.73), (0.3, 1.66), (0.22, 1.74), (0.17, 1.63)]):
        d.datar(o, mix('rust', 'soil', 0.3), F + 0.0012, UP)
    # straps and rivets
    for s in (-1, 1):
        d.box((0.066, 1.826, 0.011), (0.41 * s, 0.926, F + 0.0045), col=gelap, along=UP, jit=0.001)
        for i in range(11):
            d.paku((0.41 * s, 0.075 + 0.17 * i, F + 0.01), r=0.0135, h=0.01, col=mix(gelap, 'steel', 0.35), sisi=5)
    for y, hh in ((0.045, 0.066), (0.62, 0.075), (1.26, 0.075), (1.806, 0.066)):
        d.box((0.75, hh, 0.011), (0, y, F + 0.0045), col=mix(gelap, 'rust', 0.2), along=(1, 0, 0), jit=0.001)
        for i in range(5):
            d.paku((-0.3 + 0.15 * i, y, F + 0.01), r=0.0135, h=0.01, col=mix(gelap, 'steel', 0.35), sisi=5)
    for y in (0.33, 1.53):                                       # hinges
        d.lempeng([(-0.45, y - 0.045), (-0.16, y - 0.026), (-0.1, y), (-0.16, y + 0.026), (-0.45, y + 0.045)], F, F + 0.017, mix(gelap, 'steel', 0.15), belakang=False)
        d.tube([(-0.445, y - 0.075, 0.032), (-0.445, y + 0.075, 0.032)], 0.022, 6, gelap)
        for x in (-0.37, -0.22):
            d.paku((x, y, F + 0.017), r=0.015, h=0.01, col='steel', sisi=5)
    # rings scratched by the crank that used to be here
    for R, a0, a1 in ((0.335, 196, 262), (0.32, 205, 300), (0.338, 305, 344), (0.31, 20, 52)):
        n = max(3, int((a1 - a0) / 14))
        q = [(0.05 + R * math.cos(math.radians(a0 + (a1 - a0) * i / n)), 1.12 + R * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]
        for i in range(n):
            w = 0.006 * math.sin(math.pi * (i + 0.6) / (n + 0.4)) + 0.002
            d.garis(q[i], q[i + 1], w, mix('steel', 'paint_white', 0.3), F + 0.0021)
    # letter slot
    K = 'kuningan'
    d.lempeng([(-0.15, 1.366), (0.15, 1.366), (0.158, 1.374), (0.158, 1.474), (0.15, 1.482), (-0.15, 1.482), (-0.158, 1.474), (-0.158, 1.374)], F, F + 0.012, shade(K, 0.8), belakang=False)
    d.persegi(-0.128, 1.388, 0.128, 1.456, 'black', F + 0.0128)
    d.push((0, 1.458, F + 0.016), (-24, 0, 0))                   # flap, hanging a little open
    d.box((0.25, 0.066, 0.005), (0, -0.034, 0), col=K, along=(1, 0, 0))
    d.persegi(-0.125, -0.067, 0.125, -0.056, mix(K, 'lamp', 0.5), 0.0034)
    d.push((0, -0.029, 0.0036))
    d.text('SURAT', 0.03, 'black', track=60, mat=T)
    d.pop().pop()
    d.tube([(-0.132, 1.458, F + 0.016), (0.132, 1.458, F + 0.016)], 0.006, 5, shade(K, 1.1))
    for x in (-0.142, 0.142):
        d.paku((x, 1.425, F + 0.012), r=0.007, h=0.004, col=K)
    # keyhole
    d.lempeng([(0.262, 0.89), (0.338, 0.89), (0.345, 0.905), (0.345, 0.995), (0.325, 1.02), (0.275, 1.02), (0.255, 0.995), (0.255, 0.905)], F, F + 0.006, mix(K, 'steel_dark', 0.25), UP, belakang=False)
    d.datar([(0.294, 0.908), (0.306, 0.908), (0.3055, 0.94), (0.3125, 0.952), (0.307, 0.966), (0.293, 0.966), (0.2875, 0.952), (0.2945, 0.94)], 'black', F + 0.0072)
    for x, y in ((0.27, 0.905), (0.33, 0.905), (0.3, 1.006)):
        d.paku((x, y, F + 0.006), r=0.005, col='steel')
    # the side he never sees: flat straps, the back of the slot, a bolt that has been sawn through
    for y in (0.12, 0.9, 1.7):
        d.box((0.84, 0.08, 0.012), (0, y, -0.031), col=mix(gelap, 'rust', 0.45), along=(1, 0, 0), jit=0.002)
        for x in (-0.34, 0, 0.34):
            d.paku((x, y, -0.037), (0, 0, -1), r=0.015, h=0.01, col=gelap, sisi=5)
    d.box((0.3, 0.09, 0.012), (0, 1.42, -0.03), col=mix(gelap, 'rust', 0.2))
    d.box((0.24, 0.036, 0.014), (0, 1.42, -0.031), col='black')
    d.pop()
    p = m.bagian('Poros', (0.05, 1.12, 0.06))
    p.push((0, 0, -0.03), (90, 0, 0))
    p.putar([(0.07, 0), (0.068, 0.014), (0.036, 0.016), (0.034, 0.03), (0, 0.03)], 9, lambda i, k: (gelap, 'steel', gelap, 'steel')[i])
    p.pop()
    for k in range(4):
        a = math.radians(45 + 90 * k)
        p.paku((0.052 * math.cos(a), 0.052 * math.sin(a), -0.015), r=0.009, h=0.007, col=gelap, sisi=6)
    p.box((0.026, 0.026, 0.07), (0, 0, 0.034), (0, 0, 45), mix('steel', 'bone', 0.35), (0, 0, 1), chamfer=0.0)
    p.push((0, 0, 0.0695), (0, 0, 45))
    p.gores((-0.01, 0), (0.01, 0), 0.004, gelap)
    p.pop()
    e = m.bagian('Engkol', (0.05, 1.12, 0.06))
    e.push((0, 0, 0), (0, 0, -90))
    engkol(e)
    e.pop()
    c = m.bagian('Rantai', (0, 0.8, 0.1))
    c.rantai([(-0.49, 0.08, 0.018), (-0.25, 0.035, -0.02), (0.0, 0.0, -0.012), (0.25, -0.04, -0.02), (0.49, -0.07, 0.018)])
    c.rantai([(-0.49, -0.07, 0.018), (-0.25, -0.04, -0.012), (0.0, 0.0, 0.022), (0.25, 0.025, -0.012), (0.49, 0.08, 0.018)])
    c.push((0.0, 0.0, 0.034), (0, 8, 5))
    gembok(c, 1.12)
    c.pop()
    q = m.bagian('Kunci', (0.30, 0.95, F + 0.007))
    q.push((0, 0, 0.012), (0, 90, 0)).push((0, 0, 0), (62, 0, 0))
    kunci_besar(q)
    q.pop().pop()
    return m


def daun_jendela(d, s):
    """A sash of three panes. x runs from the hinge to the middle of the window."""
    W, y0, y1, st, z = 0.466, 0.036, 1.114, 0.05, 0.036
    cat = mix('krem', 'wood_grey', 0.15)
    for x in (st / 2, W - st / 2):
        d.papan((st, y1 - y0, z), (x * s, (y0 + y1) / 2, 0), (0, 0, 0), cat, 'wood_grey', 0.35, UP, 0.0012)
    for y, h in ((y0 + 0.03, 0.06), (y1 - 0.024, 0.048)):
        d.papan((W - 2 * st, h, z * 0.96), (W / 2 * s, y, 0), (0, 0, 0), cat, 'wood_grey', 0.35, (1, 0, 0), 0.001)
    for y in (0.434, 0.744):
        d.papan((W - 2 * st, 0.022, z * 0.7), (W / 2 * s, y, 0), (0, 0, 0), cat, 'wood_grey', 0.5, (1, 0, 0), 0.001)
    return [(0.096, 0.423), (0.445, 0.733), (0.755, 1.066)]      # clear height of the panes


def jendela():
    """Window: a frame with two sashes that swing out, glass drawn as light, and green louvred shutters."""
    m = Barang(5)
    b = m.bagian('Kusen')
    cat = mix('krem', 'wood_grey', 0.3)
    for s in (-1, 1):
        b.papan((0.03, 1.12, 0.22), (0.485 * s, 0.59, 0), (0, 0, 0), cat, 'wood_grey', 0.3, UP, 0)
        for f in (-1, 1):
            b.papan((0.072, 1.17, 0.022), (0.523 * s, 0.6, 0.091 * f), (0, 0, 0), cat, 'wood_grey', 0.5, UP, 0.001)
    b.papan((1.0, 0.03, 0.22), (0, 1.135, 0), (0, 0, 0), cat, 'wood_grey', 0.3, (1, 0, 0), 0)
    for f in (-1, 1):
        b.papan((1.16, 0.075, 0.022), (0, 1.187, 0.091 * f), (0, 0, 0), cat, 'wood_grey', 0.5, (1, 0, 0), 0.001)
    b.box((1.0, 0.03, 0.22), (0, 0.015, 0), col=mix(cat, 'wood', 0.3), along=(1, 0, 0))
    b.box((1.17, 0.042, 0.085), (0, 0.007, 0.137), (4, 0, 0), mix(cat, 'wood_grey', 0.5), (1, 0, 0), jit=0.002)
    b.box((1.15, 0.036, 0.06), (0, 0.01, -0.133), col=mix(cat, 'jati', 0.45), along=(1, 0, 0), jit=0.002)
    b.box((0.03, 0.02, 0.05), (0, 0.04, -0.01), (0, 14, 0), 'kuningan')                  # catch on the sill
    kaca = mix('glass', 'paint_white', 0.55)
    pecah = m.bagian('Pecahan')
    for nama, s in (('Kiri', 1), ('Kanan', -1)):
        d = m.bagian('Daun_' + nama, (-0.47 * s, 0, 0.04))
        ruas = daun_jendela(d, s)
        for y in (0.25, 0.9):
            d.tube([(0.003 * s, y - 0.03, 0.018), (0.003 * s, y + 0.03, 0.018)], 0.007, 5, 'kuningan')
        if s < 0:                                                # the bar that closes both sashes, on the inside
            d.box((0.014, 0.3, 0.012), (-0.446, 0.6, -0.024), col='kuningan', along=UP)
            d.box((0.05, 0.018, 0.014), (-0.436, 0.6, -0.033), (0, 0, 24), 'kuningan')
        k = m.bagian('Kaca_' + nama, (-0.47 * s, 0, 0.04))
        p = m.bagian('Pecahan_' + nama, (-0.47 * s, 0, 0.04), None)
        for i, (y0, y1) in enumerate(ruas):
            x0, x1, h = 0.05, 0.416, y1 - y0
            r = k.rng

            def sinar(t0, t1, w):
                """a slanting stroke across the pane; t runs along its top edge"""
                a = V(lerp(x0, x1, t0), y1 - 0.02)
                c = V(lerp(x0, x1, t0) - h * 0.62 * t1, y1 - 0.02 - (h - 0.04) * t1)
                if c.x < x0 + 0.012:
                    f = (a.x - x0 - 0.012) / (a.x - c.x)
                    c = a.lerp(c, f)
                k.gores((a.x * s, a.y), (c.x * s, c.y), w, kaca, 0, T, True)
            sinar(0.62 + r.uniform(-0.05, 0.05), 0.92, 0.021)
            sinar(0.75 + r.uniform(-0.03, 0.03), 0.78, 0.010)
            sinar(0.99, 0.42 + 0.2 * r.random(), 0.007)
            for cx, cy, dx, dy in ((x0, y0, 1, 1), (x1, y1, -1, -1)):      # glints in two corners
                q = [((cx + dx * 0.007) * s, cy + dy * 0.007), ((cx + dx * 0.075) * s, cy + dy * 0.007), ((cx + dx * 0.015) * s, cy + dy * 0.016), ((cx + dx * 0.007) * s, cy + dy * 0.06)]
                k.datar(q, kaca, 0, mat=T, both=True)
            # splinters left in the frame
            pr = p.rng
            for sisi in range(4):
                panjang = (x1 - x0) if sisi % 2 == 0 else h
                n = 4 if sisi % 2 == 0 else 3
                for j in range(n):
                    if pr.random() < 0.18:
                        continue
                    t0, t1 = (j + pr.uniform(0, 0.25)) / n, (j + pr.uniform(0.75, 1.0)) / n
                    tj, tt = pr.uniform(0.025, 0.13 if (i + sisi + j) % 3 == 0 else 0.07), lerp(t0, t1, pr.uniform(0.1, 0.9))
                    q = [(t0, 0), (t1, 0), (tt, tj)]
                    if pr.random() < 0.4:
                        q = [(t0, 0), (t1, 0), (lerp(tt, t1, 0.6), tj * 0.45), (tt, tj)]
                    P = []
                    for t, v in q:
                        u = t * panjang
                        x, y = ((x0 + u, y0 + v), (x1 - v, y0 + u), (x1 - u, y1 - v), (x0 + v, y1 - u))[sisi]
                        P.append((x * s, y))
                    p.datar(P, mix(kaca, 'glass', pr.random() * 0.7), 0, mat=T, both=True)
        j = m.bagian('Jalusi_' + nama, (-0.52 * s, 0, 0.12))
        W, y0, y1, st = 0.516, 0.036, 1.15, 0.056
        for x in (st / 2, W - st / 2):
            j.papan((st, y1 - y0, 0.03), (x * s, (y0 + y1) / 2, 0), (0, 0, 0), 'jalusi', 'wood_dark', 0.25, UP, 0.0012)
        for y, h in ((y0 + 0.035, 0.07), (0.6, 0.05), (y1 - 0.03, 0.06)):
            j.papan((W - 2 * st, h, 0.029), (W / 2 * s, y, 0), (0, 0, 0), 'jalusi', 'wood_dark', 0.25, (1, 0, 0), 0.001)
        for a, c, n in ((y0 + 0.07, 0.575, 8), (0.625, y1 - 0.06, 8)):
            for i in range(n):
                y = lerp(a, c, (i + 0.5) / n)
                if s > 0 and a < 0.3 and i == 5:                 # one slat replaced, never painted
                    col, ry = 'trunk_cut', 0.0
                elif s < 0 and a > 0.3 and i == 3:               # one slipped out at one end
                    col, ry = mix('jalusi', 'wood', 0.4), 7.0
                else:
                    col, ry = mix('jalusi', 'paint_white' if i % 3 == 0 else 'frond_dark', 0.22 * j.rng.random() + 0.04), j.rng.uniform(-0.5, 0.5)
                # a slat has two broad faces and a front edge, all that is ever seen
                j.push((W / 2 * s, y, 0), (0, 0, ry)).push((0, 0, 0), (42, 0, 0))
                X, Z, H = W / 2 - st + 0.004, 0.021, 0.0035
                j.poly([(-X, H, Z), (X, H, Z), (X, H, -Z), (-X, H, -Z)], col, (1, 0, 0))
                j.poly([(-X, -H, -Z), (X, -H, -Z), (X, -H, Z), (-X, -H, Z)], shade(col, 0.8), (1, 0, 0))
                j.poly([(-X, -H, Z), (X, -H, Z), (X, H, Z), (-X, H, Z)], shade(col, 1.15), (1, 0, 0))
                j.poly([(X, -H, -Z), (-X, -H, -Z), (-X, H, -Z), (X, H, -Z)], shade(col, 0.9), (1, 0, 0))
                j.pop().pop()
        j.box((0.012, 0.42, 0.012), (W / 2 * s, 0.86, 0.022), col=shade('jalusi', 1.2), along=UP)      # the rod that tilts the slats
        for y in (0.2, 0.95):
            j.lempeng([(-0.004 * s, y - 0.013), (0.13 * s, y - 0.009), (0.13 * s, y + 0.009), (-0.004 * s, y + 0.013)], 0.015, 0.019, 'steel_dark', belakang=False)
        if s > 0:
            j.box((0.05, 0.02, 0.016), ((W - 0.004) * s, 0.62, 0.022), (0, 0, -8), 'steel_dark')
    r = pecah.rng
    for i in range(9):                                           # what fell on the sill
        x, z = r.uniform(-0.42, 0.42), r.uniform(-0.09, 0.02)
        a, k = r.uniform(0, TAU), r.uniform(0.016, 0.042)
        pecah.tempel((x, 0.0315, z), (0, 1, 0), math.degrees(a))
        pecah.datar([(0, 0), (k, k * 0.2), (k * 0.5, k * r.uniform(0.5, 0.9))], kaca, 0, mat=T)
        pecah.pop()
    return m


def palang():
    """Three planks nailed over a window in a hurry."""
    m = Barang(6)
    for i, (x, y, w, h, a) in enumerate(((0.02, 0.18, 1.27, 0.235, -5.5), (-0.015, 0.58, 1.26, 0.215, 4.0), (0.01, 0.955, 1.28, 0.225, -2.5))):
        b = m.bagian('Papan%d' % (i + 1), (x, y, 0.045))
        r = b.rng
        b.push((0, 0, 0), (0, 0, a))
        h0 = h / 2
        o = [(-w / 2, -h0 + 0.012), (-w * 0.2, -h0), (w * 0.24, -h0 + 0.01), (w / 2 - 0.02, -h0 + 0.004), (w / 2 - 0.035, -h0 * 0.2), (w / 2, h0 * 0.35), (w / 2 - 0.008, h0), (-w * 0.1, h0 - 0.01), (-w / 2 + 0.03, h0), (-w / 2 + 0.012, h0 * 0.25)]
        c = (mix('wood', 'wood_grey', 0.6), mix('wood', 'trunk_cut', 0.5), mix('wood_grey', 'wood_dark', 0.35))[i]
        b.lempeng(o, -0.015, 0.015, c, tepi=mix(c, 'trunk_cut', 0.4))
        for s in (-1, 1):
            for k in (-1, 1):
                b.paku((s * (w / 2 - r.uniform(0.07, 0.11)), k * h * r.uniform(0.18, 0.3), 0.015), r=0.012, h=0.007, col='steel')
        for k in range(3):                                       # cracks and a knot
            x0, yy = r.uniform(-w * 0.42, w * 0.12), r.uniform(-h0 * 0.6, h0 * 0.6)
            b.gores((x0, yy), (x0 + r.uniform(0.14, 0.34), yy + r.uniform(-0.012, 0.012)), 0.008, 'black', 0.0162)
        b.bundar(r.uniform(-0.3, 0.3), r.uniform(-0.03, 0.05), 0.022, 'wood_dark', 0.0164, 6, ry=0.013)
        if i == 0:
            b.gores((w / 2 - 0.4, 0.03), (w / 2 - 0.03, 0.022), 0.016, 'black', 0.0165)
        b.pop()
    return m


def palka():
    """Hatch in the floor: five boards on two battens, an iron ring in a hollow."""
    m = Barang(7)
    b = m.bagian('Kusen')
    for s in (-1, 1):
        b.papan((0.056, 0.014, 1.012), (0.478 * s, 0.006, 0), (0, 0, 0), 'jati', 'wood_dark', 0.6, (0, 0, 1), 0.001)
        b.papan((0.9, 0.014, 0.056), (0, 0.006, 0.478 * s), (0, 0, 0), 'jati', 'wood_dark', 0.6, (1, 0, 0), 0.001)
        b.papan((0.02, 0.152, 0.9), (0.4585 * s, -0.076, 0), (0, 0, 0), 'wood_dark', 'black', 0.3, (0, 0, 1), 0)
        b.papan((0.9, 0.152, 0.02), (0, -0.076, 0.4585 * s), (0, 0, 0), 'wood_dark', 'black', 0.3, (1, 0, 0), 0)
        b.papan((0.03, 0.03, 0.9), (0.435 * s, -0.056, 0), (0, 0, 0), 'wood', 'wood_dark', 0.5, (0, 0, 1), 0)        # ledge it lies on
    d = m.bagian('Daun', (0, 0, -0.45))
    w = 0.888 / 5
    for i in range(5):
        x = -0.444 + w * (i + 0.5)
        d.papan((w - 0.006, 0.032, 0.884), (x, -0.0145, 0.45), (0, 0, 0), 'jati', 'wood_dark', 0.7, (0, 0, 1), 0.0012)
    for z in (0.17, 0.72):
        d.papan((0.8, 0.03, 0.09), (0, -0.045, z), (0, 0, 0), 'wood', 'wood_dark', 0.7, (1, 0, 0), 0.002)
        for i in range(5):
            d.paku((-0.444 + w * (i + 0.5), 0.0015, z), (0, 1, 0), r=0.006)
    for x in (-0.3, 0.3):
        d.tempel((x, 0.0018, 0.012), (0, 1, 0))
        d.lempeng([(-0.03, -0.17), (0.03, -0.17), (0.03, 0.0), (-0.03, 0.0)], 0, 0.004, 'steel_dark', UP, belakang=False)
        d.pop()
        for z in (0.05, 0.14):
            d.paku((x, 0.0055, z), (0, 1, 0), r=0.007, col='steel')
    d.tempel((0, 0.0022, 0.735), (0, 1, 0))                       # ring in its plate
    d.lempeng([(-0.06, -0.05), (0.06, -0.05), (0.07, -0.04), (0.07, 0.04), (0.06, 0.05), (-0.06, 0.05), (-0.07, 0.04), (-0.07, -0.04)], 0, 0.004, 'steel_dark', belakang=False)
    d.bundar(0, -0.006, 0.043, 'black', 0.0052, 9)
    d.push((0, -0.012, 0.011), (-9, 0, 0))
    d.lingkar(0.04, 0.007, 9, 5, 'steel')
    d.pop()
    d.box((0.03, 0.018, 0.018), (0, 0.03, 0.01), col='steel')
    d.pop()
    return m


def peti():
    """A crate, exactly 0.60 on every side: slats on corner posts, dark between them, a warning nobody heeds."""
    m = Barang(8)
    b = m.bagian()
    r = b.rng
    b.box((0.54, 0.54, 0.54), (0, 0.3, 0), col='black', along=UP)
    H = 0.3
    n = 4
    w = 0.6 / n
    for a in range(4):
        b.push((0, H, 0), (0, 90 * a, 0))
        for i in range(n):
            y = -H + w * (i + 0.5)
            c = mix(mix('wood', 'trunk_cut', r.random() * 0.7), 'wood_grey', r.random() * 0.6)
            g = r.uniform(0.007, 0.013)
            x = H if a % 2 == 0 else H - 0.017
            q = [(-x, y - w / 2 + (g if i else 0), H), (x, y - w / 2 + (g * r.uniform(0.6, 1.4) if i else 0), H), (x, y + w / 2, H), (-x, y + w / 2, H)]
            b.poly(q, c, (1, 0, 0))
            for e in ((0, 1), (2, 3)):                           # lower and upper edge of the slat
                p0, p1 = V(q[e[0]]), V(q[e[1]])
                b.poly([p0 - V(0, 0, 0.03), p1 - V(0, 0, 0.03), p1, p0], shade(c, 0.7), (1, 0, 0))
            if a % 2 == 0:                                       # end grain at the corners
                for s in (-1, 1):
                    e = [(s * H, y - w / 2 + (g if i else 0), H - 0.017), (s * H, y - w / 2 + (g if i else 0), H), (s * H, y + w / 2, H), (s * H, y + w / 2, H - 0.017)]
                    b.poly(e[::-1] if s > 0 else e, 'trunk_cut', UP)
            for s in (-1, 1):
                b.paku((s * (H - 0.045), y + 0.02 * (-1) ** i, H), r=0.006, h=0.0)
        b.pop()
    for a in (0, 90, 180, 270):                                  # battens on the corners, and one brace that was added
        b.push((0, H, 0), (0, a, 0))
        for s in ((-1, 1) if a % 180 == 0 else ()):
            b.box((0.062, 0.6, 0.006), (s * (H - 0.031), 0, H + 0.003), col=mix('wood', 'wood_dark', r.random() * 0.5), along=UP)
        if a == 180:
            b.lempeng([(-0.23, -0.27), (-0.15, -0.27), (0.23, 0.27), (0.15, 0.27)], H, H + 0.006, mix('wood', 'wood_grey', 0.4), (0.4, 0.55, 0), belakang=False)
        b.pop()
    for s in (1, -1):                                            # lid and bottom
        b.push((0, H, 0), (0 if s > 0 else 180, 0, 0))
        for i in range(n):
            z = -H + w * (i + 0.5)
            g = r.uniform(0.005, 0.01)
            c = mix(mix('wood', 'trunk_cut', r.random() * 0.7), 'wood_grey', r.random() * 0.6)
            b.poly([(-H, H, z + w / 2 - (g if i < n - 1 else 0)), (H, H, z + w / 2 - (g if i < n - 1 else 0)), (H, H, z - w / 2), (-H, H, z - w / 2)], c, (1, 0, 0))
            if s > 0:
                for x in (-0.25, 0.25):
                    b.paku((x, H, z), (0, 1, 0), r=0.006, h=0.0)
        b.pop()
    b.push((0, 0.38, H + 0.0015))
    b.text('JANGAN', 0.07, 'black', mat=T)
    b.pop()
    b.push((0, 0.225, H + 0.0015))
    b.text('DIBANTING', 0.062, 'black', mat=T)
    b.pop()
    b.pas((-0.3, 0, -0.3), (0.3, 0.6, 0.3))
    return m


def drum():
    """An oil drum that has been outside for thirty years."""
    m = Barang(9)
    b = m.bagian()
    r = b.rng
    cat = 'paint_blue'
    prof = [(0, 0.012), (0.262, 0.012), (0.27, 0), (0.285, 0.0), (0.285, 0.02), (0.275, 0.028), (0.274, 0.28), (0.289, 0.292), (0.289, 0.308), (0.274, 0.32), (0.274, 0.58), (0.289, 0.592), (0.289, 0.608), (0.274, 0.62), (0.275, 0.872), (0.285, 0.88), (0.285, 0.9), (0.268, 0.9), (0.264, 0.876), (0, 0.876)]
    karat = {(k, z): r.random() for k in range(14) for z in range(20)}

    def warna(i, k):
        if i in (2, 3, 6, 7, 8, 10 + 1, 12, 15, 16, 17):
            return mix(cat, 'rust', 0.35 + 0.5 * karat[(k, i)])
        if i in (0, 18):
            return mix('rust', cat, 0.35)
        if i == 5:
            return mix(cat, 'rust', 0.75 if karat[(k, i)] < 0.6 else 0.2)
        return mix(cat, 'paint_blue_dark' if k % 2 else 'steel', 0.25 * karat[(k, i)])
    b.putar(prof, 14, warna, 'ring')
    for p in b.v:                                                # a dent where something hit it
        d = (p - V(0.2, 0.45, 0.2)).length
        if d < 0.2:
            p.x -= 0.035 * (1 - d / 0.2)
            p.z -= 0.035 * (1 - d / 0.2)
    for x, z, q in ((0.15, 0.08, 0.032), (-0.16, -0.05, 0.02)):  # the two caps
        b.push((x, 0.876, z))
        b.putar([(q, 0), (q, 0.012), (0, 0.012)], 6, 'steel_dark')
        b.pop()
    for k in (2, 5, 9, 12):                                      # rust that ran down from the upper hoop
        a = TAU * (k + 0.5) / 14
        n = V(math.sin(a), 0, math.cos(a))
        b.tempel(n * 0.2685 + V(0, 0.58, 0), n)
        L = r.uniform(0.1, 0.22)
        b.datar([(-0.03, 0), (0.028, 0), (0.012, -L * 0.6), (0.004, -L), (-0.01, -L * 0.7), (-0.018, -L * 0.35)], 'rust', 0.0015, UP)
        b.pop()
    return m


def tudung(b, y, R, h, sisi=12, luar='paint_white', dalam='paint_white', tepi='paint_blue'):
    """An enamel shade: a flat cone with a blue rim, white inside, one chip."""
    p = [(R, y - h), (R * 0.985, y - h + 0.012), (R * 0.42, y - h * 0.36), (R * 0.24, y - h * 0.08), (R * 0.19, y)]
    b.putar(p, sisi, lambda i, k: tepi if i == 0 else ('black' if (i == 1 and k == 4) else mix(luar, 'zinc', 0.12 * (k % 2))), 'axis')
    q = [(R * 0.15, y - h * 0.1), (R * 0.4, y - h * 0.42), (R * 0.965, y - h + 0.004), (R, y - h)]
    b.putar(q, sisi, lambda i, k: mix(dalam, 'lamp', 0.35), 'axis')


def bohlam(b, r=0.034):
    """A clear bulb: glass, a neck of brass."""
    b.putar([(0, -r * 1.12), (r * 0.72, -r * 0.78), (r, -r * 0.05), (r * 0.78, r * 0.68), (r * 0.42, r * 1.3)], 8, 'lamp', mat=N)
    b.putar([(r * 0.42, r * 1.3), (r * 0.46, r * 1.35), (r * 0.46, r * 2.0)], 8, 'kuningan')


def lampu_gantung():
    """Hanging lamp: cloth cord with a knot in it, white enamel shade."""
    m = Barang(10)
    b = m.bagian()
    b.push((0, 0, 0), (180, 0, 0))
    b.putar([(0, 0), (0.05, 0), (0.05, 0.012), (0.028, 0.03), (0, 0.032)][::1], 8, lambda i, k: ('jati', 'jati', 'wood_dark', 'wood_dark')[i])
    b.pop()
    b.tube([(0, -0.02, 0), (0.002, -0.16, 0.001), (0, -0.4, 0)], 0.0045, 4, lambda i, k: 'cloth_dark' if k % 2 else 'black', (False, False), up=(1, 0, 0))
    b.blob(0.013, (0.001, -0.15, 0), 1, 'cloth_dark', jit=0.2)
    b.putar([(0.0, -0.392), (0.02, -0.392), (0.03, -0.402), (0.034, -0.43)][::-1], 8, lambda i, k: ('kuningan', shade('kuningan', 1.2), 'kuningan')[i])
    tudung(b, -0.424, 0.18, 0.082)
    b.tube([(0, -0.43, 0), (0, -0.466, 0)], 0.019, 7, 'black', (False, True), up=(1, 0, 0))
    l = m.bagian('Bohlam', (0, -0.52, 0))
    bohlam(l, 0.032)
    return m


def lampu_dinding():
    """Wall lamp on a bent pipe."""
    m = Barang(11)
    b = m.bagian()
    b.lempeng([(-0.045, -0.075), (0.045, -0.075), (0.055, -0.05), (0.055, 0.07), (0.03, 0.095), (-0.03, 0.095), (-0.055, 0.07), (-0.055, -0.05)], 0, 0.018, 'jati', UP, belakang=False)
    for y in (-0.055, 0.075):
        b.paku((0, y, 0.018), r=0.006, col='kuningan')
    b.push((0, 0, 0.018), (90, 0, 0))
    b.putar([(0.03, 0), (0.024, 0.014), (0, 0.016)], 8, 'kuningan')
    b.pop()
    b.tube([(0, 0, 0.03), (0, 0.02, 0.09), (0, 0.075, 0.13), (0, 0.105, 0.17), (0, 0.095, 0.198), (0, 0.07, 0.2)], 0.0075, 5, 'kuningan', (False, False), up=(1, 0, 0))
    b.tube([(0, 0.0, 0.026), (0, -0.05, 0.022), (0, -0.075, 0.02)], 0.004, 4, 'black', (False, False), up=(1, 0, 0))
    b.push((0, 0, 0.2))
    b.putar([(0.032, 0.05), (0.02, 0.072), (0, 0.076)], 8, shade('kuningan', 0.9))
    tudung(b, 0.056, 0.1, 0.062, 10)
    b.tube([(0, 0.05, 0), (0, 0.032, 0)], 0.017, 6, 'black', (False, True), up=(1, 0, 0))
    b.pop()
    l = m.bagian('Bohlam', (0, -0.012, 0.2))
    bohlam(l, 0.028)
    return m


def api(b, h=0.05, r=0.013):
    """A flame: a hot core inside a yellow leaf."""
    for k in range(3):
        a = 60 * k
        b.push((0, 0, 0), (0, a, 0))
        b.datar([(0, 0), (r * 0.8, h * 0.18), (r, h * 0.38), (r * 0.45, h * 0.7), (r * 0.12, h), (-r * 0.4, h * 0.66), (-r, h * 0.34), (-r * 0.75, h * 0.14)], 'ripe_hi', 0, UP, N, True)
        b.datar([(0, h * 0.06), (r * 0.5, h * 0.24), (r * 0.42, h * 0.42), (0.0, h * 0.66), (-r * 0.45, h * 0.38), (-r * 0.45, h * 0.2)], 'lamp', 0.0012, UP, N)
        b.datar([(0, h * 0.06), (r * 0.5, h * 0.24), (r * 0.42, h * 0.42), (0.0, h * 0.66), (-r * 0.45, h * 0.38), (-r * 0.45, h * 0.2)], 'lamp', -0.0012, UP, N, True)
        b.pop()


def lentera():
    """Hurricane lantern: tank, two side tubes, a globe drawn as a few glints, carrying wire."""
    m = Barang(12)
    b = m.bagian()
    logam = mix('steel', 'zinc', 0.4)
    b.putar([(0, 0), (0.062, 0), (0.072, 0.008), (0.074, 0.045), (0.06, 0.06), (0.034, 0.066), (0.034, 0.078), (0.02, 0.084), (0, 0.084)], 11, lambda i, k: mix(logam, 'steel_dark', 0.35 * (k % 2)) if i > 1 else 'rust', 'ring')
    b.push((0.05, 0.056, 0.018), (0, 0, -30))
    b.putar([(0.011, 0), (0.011, 0.014), (0, 0.014)], 6, 'kuningan')
    b.pop()
    for s in (-1, 1):                                            # tubes that carry the air down
        b.tube([(s * 0.058, 0.05, 0), (s * 0.088, 0.075, 0), (s * 0.092, 0.17, 0), (s * 0.082, 0.245, 0), (s * 0.044, 0.272, 0)], [0.0085, 0.0085, 0.008, 0.0085, 0.0085], 5, lambda i, k: mix(logam, 'steel_dark', 0.5 * (k % 2)), up=(0, 0, 1))
    b.putar([(0.044, 0.2), (0.05, 0.206), (0.036, 0.225), (0.036, 0.262), (0.05, 0.268), (0.044, 0.292), (0.022, 0.306), (0, 0.308)], 9, lambda i, k: ('steel_dark', logam, 'steel_dark', logam, logam, 'steel_dark', logam)[i] if k % 2 else mix(logam, 'steel_dark', 0.3))
    b.putar([(0, 0.2), (0.044, 0.2)][::-1], 9, 'black')
    K = mix('glass', 'paint_white', 0.6)
    for a in (28, 52, 150, 205, 232, 318):                       # the globe
        t = math.radians(a)
        q = []
        for y, rr in ((0.088, 0.036), (0.115, 0.05), (0.145, 0.055), (0.175, 0.05), (0.198, 0.04)):
            q.append(V(math.sin(t) * rr, y, math.cos(t) * rr))
        w = V(math.cos(t), 0, -math.sin(t)) * (0.0045 if a % 2 else 0.0022)
        b.poly([q[0], q[1] + w, q[2] + w, q[3] + w, q[4], q[3] - w, q[2] - w, q[1] - w], K, UP, mat=T, both=True)
    for y, rr in ((0.12, 0.056), (0.165, 0.056)):                # guard wires
        b.push((0, y, 0), (90, 0, 0))
        b.lingkar(rr, 0.0018, 10, 3, 'steel_dark')
        b.pop()
    b.tube([(-0.09, 0.2, 0), (-0.098, 0.25, 0.014), (-0.075, 0.325, 0.026), (0, 0.356, 0.03), (0.075, 0.325, 0.026), (0.098, 0.25, 0.014), (0.09, 0.2, 0)], 0.0032, 4, 'steel_dark', up=(0, 0, 1))
    b.tube([(-0.03, 0.352, 0.0295), (0.03, 0.352, 0.0295)], 0.0065, 5, 'wood', up=(0, 0, 1))
    n = m.bagian('Nyala', (0, 0.088, 0))
    api(n, 0.075, 0.017)
    return m


KELOMPOK = [
    ('1', [('Pintu', pintu), ('Pintu_Papan', pintu_papan), ('Pintu_Gudang', pintu_gudang), ('Pintu_Besi', pintu_besi), ('Jendela', jendela), ('Palang', palang), ('Palka', palka),
           ('Peti', peti), ('Drum', drum), ('Lampu_Gantung', lampu_gantung), ('Lampu_Dinding', lampu_dinding), ('Lentera', lentera)]),
]

if __name__ == '__main__':
    pilih = [n for a in sys.argv if a.startswith('--only=') for n in a[7:].split(',')]
    grup = [n for a in sys.argv if a.startswith('--grup=') for n in a[7:].split(',')]
    for nomor, daftar in KELOMPOK:
        for nama, buat in daftar:
            if (pilih and nama not in pilih) or (grup and nomor not in grup):
                continue
            reset()
            simpan(out_dir(), nama, buat())
