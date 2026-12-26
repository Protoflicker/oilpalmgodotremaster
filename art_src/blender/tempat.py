"""The estate outside the buildings: the arch gate, the bus and its stop, the banyan, what is left on the football
field of the party of 17 August 1998, the workers' old houses, the contractor's machine, and the trees.

    blender -b --factory-startup --python art_src/blender/tempat.py -- --only=Gapura,Beringin
Same rules as perabot.py: y is up, the front faces +z, the origin is the middle of the ground it stands on."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kamar import *  # noqa: E402,F403
from halaman import boards, lashing, sheet, stud  # noqa: E402
import truk as T  # noqa: E402

ORANYE, ORANYE_TUA = '#d98a2b', '#a8601f'


def ekstrusi(b, garis, x0, x1, col, atas=None, mat=None, tutup='-+'):
    """A side view (z, y) pulled out along x. atas: colour of the faces that look up."""
    s = 1 if sum(garis[i][0] * garis[(i + 1) % len(garis)][1] - garis[(i + 1) % len(garis)][0] * garis[i][1] for i in range(len(garis))) > 0 else -1
    if '-' in tutup:
        facing(b, [(x0, y, z) for z, y in garis], (-1, 0, 0), shade(col, 0.92), (0, 0, 1), mat=mat)
    if '+' in tutup:
        facing(b, [(x1, y, z) for z, y in garis], (1, 0, 0), col, (0, 0, 1), mat=mat)
    for i, (z0, y0) in enumerate(garis):
        z1, y1 = garis[(i + 1) % len(garis)]
        n = V(0, (z0 - z1) * s, (y1 - y0) * s)
        c = (atas or shade(col, 1.08)) if n.y > 0.4 * n.length else shade(col, 0.6 if n.y < -0.4 * n.length else 0.85)
        facing(b, [(x0, y0, z0), (x1, y0, z0), (x1, y1, z1), (x0, y1, z1)], n, c, (1, 0, 0), mat=mat)


def tajuk(b, pos, r, n, tua, muda, gepeng=0.75, daun=0.6, goyang=0.05):
    """A mass of leaves: a dark lump inside, big ragged flakes over it, lighter towards the sky."""
    q = b.rng
    pos = V(pos)
    simpan, b.mat = b.mat, DAUN
    b.blob(r * 0.82, pos, 1, lambda: shade(tua, q.uniform(0.6, 0.8)), (1, gepeng, 1), 0.14, (1, 0, 0), goyang * 0.5)
    f0 = q.uniform(0, TAU)
    for i in range(n):
        y = 1 - 1.72 * (i + 0.5) / n                         # none on the underside, where the dark lump shows
        a = f0 + i * 2.39996
        s = math.sqrt(max(0.0, 1 - y * y))
        d = V(math.cos(a) * s, y, math.sin(a) * s)
        p = pos + V(d.x, d.y * gepeng, d.z) * r * q.uniform(0.8, 1.0)
        t = V(d.x * 0.5, -0.75, d.z * 0.5) + V(q.uniform(-0.6, 0.6), q.uniform(-0.2, 0.2), q.uniform(-0.6, 0.6))
        t = (t - d * t.dot(d) * 0.7).normalized()
        u = t.cross(d).normalized()
        l, w = daun * q.uniform(0.8, 1.35), daun * q.uniform(0.32, 0.5)
        c = mix(tua, muda, smooth(0.5 + 0.55 * y + q.uniform(-0.22, 0.22)))
        k = [p - t * l * 0.5, p + u * w + d * 0.05, p + t * l * 0.62 + d * l * 0.16, p - u * w + d * 0.05]
        b.poly(k, c, t, [0.0, goyang, goyang * 1.6, goyang], q.random(), DAUN, True)
    b.mat = simpan


def dahan(b, titik, jari, sisi=7, ujung=False):
    b.tube(titik, jari, sisi, lambda i, k: mix('trunk_dark', 'trunk', 0.15 + 0.6 * ((i + k) % 2)), (False, ujung), 'axis', jit=0.07)


# ================================================================ trees
def beringin():
    """The banyan where the children used to play. The swing hangs from its lowest branch."""
    m = M('Beringin', 26)
    b, r = m.b, m.b.rng
    b.tube([(0, -0.3, 0), (0.05, 0.6, 0), (-0.05, 1.8, 0.05), (0.08, 3.1, 0), (0.1, 4.6, 0.05)], [1.45, 1.05, 0.86, 0.8, 0.55], 12, lambda i, k: mix('trunk_dark', 'trunk', 0.15 + 0.7 * (k % 2)), (False, False), 'axis', jit=0.13)
    for i in range(9):
        a = TAU * i / 9 + r.uniform(-0.15, 0.15)
        c, s, j = math.cos(a), math.sin(a), r.uniform(2.0, 2.9)
        dahan(b, [(c * 0.7, 1.7 + r.uniform(-0.3, 0.5), s * 0.7), (c * 1.15, 0.55, s * 1.15), (c * j, -0.12, s * j)], [0.24, 0.26, 0.09], 6)
    ujung = []
    for i in range(8):
        a = TAU * i / 8 + r.uniform(-0.2, 0.2)
        c, s, j, y = math.cos(a), math.sin(a), r.uniform(3.4, 4.9), r.uniform(5.2, 7.0)
        dahan(b, [(c * 0.4, 2.9 + 0.12 * i, s * 0.4), (c * j * 0.5, y * 0.8, s * j * 0.5), (c * j, y, s * j)], [0.42, 0.26, 0.1])
        ujung.append((c * j, y + 0.55, s * j))
        for k in range(2):                                   # roots let down from the branches
            t = r.uniform(0.45, 0.95)
            x, z = c * j * t + r.uniform(-0.2, 0.2), s * j * t + r.uniform(-0.2, 0.2)
            bawah = -0.1 if k == 0 else r.uniform(1.6, 3.4)
            b.tube([(x, y * lerp(0.62, 1.0, t), z), (x + r.uniform(-0.12, 0.12), (y + bawah) / 2, z + r.uniform(-0.12, 0.12)), (x, bawah, z)], [0.04, 0.035, 0.06 if k == 0 else 0.012], 4, 'trunk' if k else 'trunk_dark', (False, False))
    dahan(b, [(0.5, 2.9, 0.05), (2.2, 3.75, 0.25), (3.7, 4.05, 0.4), (5.0, 4.5, 0.55)], [0.4, 0.27, 0.2, 0.1], ujung=True)
    ujung.append((5.0, 4.95, 0.6))
    for p in ujung:
        tajuk(b, p, r.uniform(1.75, 2.25), 30, 'frond_dark', 'frond', 0.62, 0.72)
    for p, q in (((0.3, 8.0, 0.2), 2.9), ((-1.9, 7.6, 1.2), 2.3), ((1.8, 7.3, -1.6), 2.3)):
        tajuk(b, p, q, 40, 'frond_dark', 'frond', 0.6, 0.78)
    a = m.part('Ayunan', (3.4, 3.98, 0.36))
    for s in (-1, 1):
        a.tube([(0, 0.1, s * 0.24), (0, -1.6, s * 0.23), (0, -3.36, s * 0.22)], 0.014, 4, 'rope')
    a.box((0.22, 0.035, 0.6), (0, -3.38, 0), (0, 0, 3), 'wood_grey', (0, 0, 1))
    return m


def pohon_hutan(name, seed, tinggi, tajuknya, tua, muda):
    def f():
        m = M(name, seed)
        b, r = m.b, m.b.rng
        c = V(r.uniform(-0.3, 0.3), 0, r.uniform(-0.3, 0.3))
        b.tube([(0, -0.4, 0), (0, 0.5, 0), (c.x * 0.5, tinggi * 0.5, c.z * 0.5), (c.x, tinggi, c.z)], [0.55, 0.34, 0.26, 0.12], 7, lambda i, k: mix('trunk_dark', 'trunk', 0.2 + 0.6 * (k % 2)), (False, False), 'axis', jit=0.06)
        for x, y, z, q in tajuknya:
            dahan(b, [(c.x * 0.6, tinggi * 0.62, c.z * 0.6), (x * 0.8, y - q * 0.3, z * 0.8)], [0.15, 0.06], 5)
            tajuk(b, (x, y, z), q, 17, tua, muda, 0.66, 0.95, 0.07)
        return m
    f.__name__ = name
    return f


def bambu():
    m = M('Bambu', 33)
    b, r = m.b, m.b.rng
    for i in range(10):
        a = TAU * i / 10 + r.uniform(-0.3, 0.3)
        c, s, d, h, j = math.cos(a), math.sin(a), r.uniform(0.15, 0.75), r.uniform(6.2, 9.4), r.uniform(1.0, 3.0)
        p = [V(c * (d + j * t ** 2.4), h * (t - 0.12 * t ** 4), s * (d + j * t ** 2.4)) for t in (0, 0.14, 0.3, 0.46, 0.62, 0.78, 0.9, 1.0)]
        w = mix('frond_new', 'bamboo', r.uniform(0.1, 0.7))
        b.tube(p, [0.055, 0.056, 0.053, 0.048, 0.04, 0.028, 0.016, 0.005], 5, lambda q, k: shade(w, 0.72 if (q + k) % 2 else 1.0), (False, False), sway=[0, 0, 0.01, 0.03, 0.07, 0.13, 0.2, 0.26], phase=r.random(), mat=DAUN)
        for k in range(13):                                  # sprays of leaves, thicker towards the bent tip
            t = 0.36 + 0.64 * ((k + r.random()) / 13) ** 0.8
            u = min(int(t * 7), 6)
            o = p[u].lerp(p[u + 1], t * 7 - u)
            e = r.uniform(0, TAU)
            for j in range(3):
                v = V(math.cos(e + 0.55 * (j - 1)), r.uniform(-0.75, 0.05), math.sin(e + 0.55 * (j - 1))).normalized()
                l, n = r.uniform(0.75, 1.3), V(-v.z, 0, v.x).normalized()
                b.poly([o, o + v * l * 0.4 + n * 0.085, o + v * l, o + v * l * 0.4 - n * 0.085], mix('frond', 'frond_new', r.random()), v, [0.05, 0.1, 0.2, 0.1], r.random(), DAUN, True)
    return m


def pisang():
    """Three banana plants of one root, the wind has torn their leaves."""
    m = M('Pisang', 35)
    b, r = m.b, m.b.rng
    for n, (x, z, h) in enumerate(((0.0, 0.0, 2.7), (0.75, 0.3, 1.9), (-0.45, 0.65, 2.2))):
        b.tube([(x, -0.05, z), (x + 0.03, h * 0.5, z), (x, h, z)], [0.17, 0.13, 0.08], 7, lambda i, k: mix('frond_new', 'husk', 0.25 + 0.5 * (k % 2)), (False, True), jit=0.05)
        for i in range(8):
            a = i * 2.39996 + n
            c, s = math.cos(a), math.sin(a)
            l, w, naik = r.uniform(1.3, 1.9), r.uniform(0.2, 0.28), lerp(1.25, 0.25, i / 7)
            layu = i == 7 or (i == 6 and n == 0)
            col = 'frond_dead' if layu else mix('frond', 'frond_new', r.random() * 0.8)
            tt, p = (0, 0.25, 0.5, 0.75, 1.0), []
            for t in tt:
                e = naik - (2.2 if layu else 1.45) * t
                p.append((p[-1] if p else V(x + c * 0.06, h - 0.05, z + s * 0.06)) + (V(c * math.cos(e), math.sin(e), s * math.cos(e)) * l * 0.25 if t else V(0, 0, 0)))
            lebar = [0.02, w * 0.9, w, w * 0.8, 0.0]
            u = V(-s, 0, c)
            for k in range(4):
                for g in (-1, 1):
                    j0, j1 = lebar[k] * r.uniform(0.85, 1.05), lebar[k + 1] * r.uniform(0.8, 1.05)
                    turun = V(0, -0.35, 0)
                    q = [p[k], p[k] + (u * g + turun) * j0, p[k + 1] + (u * g + turun) * j1 - (p[k + 1] - p[k]) * 0.1, p[k + 1]]
                    b.poly(q if g > 0 else q[::-1], col if g > 0 else shade(col, 0.78), u, [0.03 * k, 0.03 * k + 0.02, 0.03 * k + 0.06, 0.03 * k + 0.03], a % 1.0, DAUN, True)
        if n == 0:                                           # the bunch, and its red heart
            b.tube([(x + 0.05, h - 0.05, z), (x + 0.32, h - 0.1, z + 0.1), (x + 0.42, h - 0.55, z + 0.14), (x + 0.42, h - 1.05, z + 0.14)], [0.03, 0.028, 0.024, 0.018], 5, 'frond')
            for k in range(3):
                b.tube([(x + 0.42, h - 0.42 - 0.15 * k, z + 0.14), (x + 0.42, h - 0.5 - 0.15 * k, z + 0.14)], [0.14, 0.1], 7, 'frond_new', along='axis')
            b.blob(0.075, (x + 0.42, h - 1.13, z + 0.14), 1, UNGU, (1, 1.6, 1), 0.05)
    return m


def eceng():
    """Water hyacinth, floating where the creek stands still."""
    m = M('Eceng', 12)
    b, r = m.b, m.b.rng
    for i in range(22):
        a, d = i * 2.39996, 0.17 * math.sqrt(i)
        x, z, q = math.cos(a) * d, math.sin(a) * d, r.uniform(0.09, 0.15)
        y, e = r.uniform(0.02, 0.1), r.uniform(0, TAU)
        b.poly([(x + math.cos(-TAU * k / 6 + e) * q, y + 0.035 * math.cos(TAU * k / 6), z + math.sin(-TAU * k / 6 + e) * q) for k in range(6)], mix('frond', 'frond_new', r.random()), (1, 0, 0), 0.01, r.random(), DAUN, True)
    for x, z in ((0.2, 0.1), (-0.3, -0.25), (0.05, -0.5)):
        b.tube([(x, 0.02, z), (x, 0.2, z)], [0.012, 0.008], 4, 'frond', mat=DAUN)
        b.blob(0.05, (x, 0.22, z), 1, '#8a6c9a', (1, 1.3, 1), 0.2)
    return m


def tunggul():
    m = M('Tunggul', 7)
    b, r = m.b, m.b.rng
    b.putar([(0.62, -0.05), (0.46, 0.12), (0.4, 0.42), (0.0, 0.44)], 10, lambda i, k: ('trunk_dark' if k % 2 else 'trunk') if i < 2 else 'trunk_cut', 'axis', 0.07)
    for q in (0.27, 0.15):
        b.poly([(math.cos(-TAU * k / 10) * q, 0.452 + 0.01 * (0.3 - q), math.sin(-TAU * k / 10) * q) for k in range(10)], mix('trunk_cut', 'trunk', 0.35 if q > 0.2 else 0.0), (1, 0, 0))
    for i in range(6):
        a = TAU * i / 6 + r.uniform(-0.3, 0.3)
        dahan(b, [(math.cos(a) * 0.4, 0.16, math.sin(a) * 0.4), (math.cos(a) * r.uniform(0.7, 1.0), -0.08, math.sin(a) * r.uniform(0.7, 1.0))], [0.1, 0.03], 5)
    return m


# ================================================================ the road
def gapura():
    """The arch over the estate road. Somebody hung the bamboo and the painted board on it for the last party."""
    m = M('Gapura', 22)
    b, r = m.b, m.b.rng
    for s in (-1, 1):
        x = s * 3.75
        kot(b, 1.05, 0.5, 1.05, x, -0.1, 0, 'stone_dark', jit=0.02)
        kot(b, 0.78, 3.7, 0.78, x, 0.35, 0, mix('paint_white', 'stone', 0.25), jit=0.015)
        for y in (1.0, 1.9, 2.8):
            kot(b, 0.8, 0.22, 0.8, x, y, 0, HIJAU, jit=0.012)
        kot(b, 0.96, 0.2, 0.96, x, 3.95, 0, HIJAU, jit=0.015)
        for k in range(3):                                   # plaster gone, brick showing
            kot(b, r.uniform(0.2, 0.36), r.uniform(0.18, 0.4), 0.02, x + r.uniform(-0.18, 0.18), 0.5 + 0.9 * k + r.uniform(0, 0.25), 0.392, '#9c543c', jit=0.03)
        bamboo(b, (x * 0.885, 0, 0.5), (x * 0.9, 5.3, 0.45), 0.055, 5)
    for z in (-0.12, 0.12):
        beam(b, (-3.75, 4.32, z), (3.75, 4.32, z), 0.12, 0.16, 'steel_dark')
    b.box((7.3, 0.82, 0.05), (0, 4.62, 0.24), (0, 0, 0.6), 'paint_white', (1, 0, 0))
    b.box((7.3, 0.82, 0.03), (0, 4.62, 0.2), (0, 0, 0.6), 'rust', (1, 0, 0))
    b.push((0, 4.72, 0.267), (0, 0, 0.6))
    b.text('KEBUN SEI RANGGAS', 0.4, HIJAU, mat=CAT)
    b.pop()
    b.push((0, 4.34, 0.267), (0, 0, 0.6))
    b.text('PT MITRA RANGGAS SAWIT', 0.14, 'cloth_dark', mat=CAT)
    b.pop()
    lengkung = [(x, 5.3 + 0.62 * math.cos(x / 3.4 * math.pi / 2), 0.45) for x in (-3.38, -2.5, -1.3, 0, 1.3, 2.5, 3.38)]
    b.tube(lengkung, 0.045, 5, lambda i, k: mix('bamboo', 'husk', 0.6 * (k % 2)), (True, True))
    for i in range(13):                                      # paper fringe, red and white once
        t = (i + 0.5) / 13 * 6
        k = min(int(t), 5)
        p = V(lengkung[k]).lerp(V(lengkung[k + 1]), t - k)
        if r.random() < 0.78:
            c = mix('paint_red', 'sack', 0.35) if i % 2 else 'paint_white'
            b.poly([p + V(-0.13, -0.02, 0), p + V(0.13, -0.02, 0), p + V(r.uniform(-0.05, 0.05), -r.uniform(0.3, 0.52), 0.02)][::-1], c, UP, [0.05, 0, 0][::-1], r.random(), DAUN, True)
    b.box((3.0, 0.42, 0.03), (0.25, 5.66, 0.52), (0, 0, -5), 'paint_red', (1, 0, 0), mat=CAT)
    b.push((0.25, 5.66, 0.54), (0, 0, -5))
    b.text('DIRGAHAYU RI KE 53', 0.2, 'paint_white', mat=CAT)
    b.pop()
    kot(b, 0.72, 0.44, 0.03, -3.75, 1.35, 0.4, 'paint_white', mat=CAT)
    for i, s in enumerate(('TAMU', 'WAJIB', 'LAPOR')):
        b.push((-3.75, 1.7 - 0.13 * i, 0.4155))
        b.text(s, 0.09, 'paint_red', mat=CAT)
        b.pop()
    return m


def halte():
    m = M('Halte', 23)
    b, r = m.b, m.b.rng
    kot(b, 3.6, 0.12, 1.9, 0, -0.02, 0, 'stone', jit=0.012)
    for x in (-1.55, 1.55):
        kot(b, 0.11, 2.35, 0.11, x, 0.1, -0.7, 'wood_dark', jit=0.006)
        kot(b, 0.11, 2.6, 0.11, x, 0.1, 0.65, 'wood_dark', jit=0.006)
        beam(b, (x, 2.36, -0.95), (x, 2.7, 1.05), 0.08, 0.09, 'wood_dark')
    for z, y in ((-0.7, 2.44), (0.65, 2.68)):
        beam(b, (-1.8, y, z), (1.8, y, z), 0.07, 0.07, 'wood')
    sheet(b, (-1.9, 2.86, 1.12), (1.9, 2.86, 1.12), (-1.9, 2.44, -1.02), (1.9, 2.44, -1.02), 18, (0, 1, -0.2), 2, 0.026, 0.5, {3: 0.12})
    b.push((0, 0, -0.68))
    boards(b, -1.5, 1.5, 0.12, 1.5, 0.0, broken=(4,))
    b.pop()
    for y in (0.5, 1.2):
        beam(b, (-1.5, y, -0.72), (1.5, y, -0.72), 0.05, 0.07, 'wood_dark')
    papan(b, 2.7, 0.42, 0.47, 0.04, 2, 'wood', 0, -0.4)
    for x in (-1.15, 0, 1.15):
        kot(b, 0.07, 0.36, 0.36, x, 0.11, -0.4, 'wood_dark')
    for x, y, w, h, c, a in ((-0.85, 1.08, 0.34, 0.46, KREM, 2), (-0.4, 1.05, 0.3, 0.42, 'paint_yellow', -4), (0.72, 1.1, 0.42, 0.3, BIRU_MUDA, 3)):       # old bills
        b.push((x, y, -0.655), (0, 0, a))
        segi(b, -w / 2, w / 2, -h / 2, h / 2, 0, c)
        segi(b, -w * 0.36, w * 0.36, h * 0.08, h * 0.34, 0.001, shade(c, 0.55))
        for k in range(3):
            segi(b, -w * 0.36, w * (0.36 - 0.1 * k), -h * (0.1 + 0.12 * k), -h * (0.04 + 0.12 * k), 0.001, shade(c, 0.7))
        b.pop()
    kot(b, 0.07, 2.9, 0.07, 2.15, 0, 0.7, 'steel_dark', (0, 0, 2))
    kot(b, 0.86, 0.5, 0.03, 2.1, 2.3, 0.75, 'paint_blue', mat=CAT)
    b.push((2.1, 2.63, 0.767))
    b.text('BUS', 0.2, 'paint_white', mat=CAT)
    b.pop()
    b.push((2.1, 2.44, 0.767))
    b.text('KE KOTA', 0.075, 'paint_white', mat=CAT)
    b.pop()
    b.push((2.1, 2.345, 0.767))
    b.text('06.00  18.00', 0.07, 'paint_white', mat=CAT)
    b.pop()
    return m


def warung():
    """The coffee stall by the gate, boarded up. The bench still has room for four."""
    m = M('Warung', 24)
    b, r = m.b, m.b.rng
    for x in (-1.5, 1.5):
        for z in (-1.0, 1.0):
            kot(b, 0.1, 2.4 + 0.25 * (z > 0), 0.1, x, 0, z, 'wood_dark', jit=0.006)
    for yaw, w, z in ((180, 1.5, 1.02), (90, 1.0, 1.52), (-90, 1.0, 1.52)):
        b.push((0, 0, 0), (0, yaw, 0))
        boards(b, -w, w, 0.06, 2.3, z, broken=(3,) if yaw == 180 else ())
        b.pop()
    boards(b, -1.5, 1.5, 0.06, 1.0, 1.02)
    kot(b, 3.2, 0.05, 0.42, 0, 1.0, 1.12, 'wood')
    for i, (x, w) in enumerate(((-0.76, 1.42), (0.74, 1.44))):       # two shutters, planks nailed across
        b.box((w, 1.06, 0.03), (x, 1.62, 1.03), (0, 0, 0.5 * (i * 2 - 1)), mix(HIJAU, 'wood_grey', 0.35), UP, jit=0.006)
        for y in (1.3, 1.95):
            kot(b, w - 0.1, 0.07, 0.03, x, y, 1.05, 'wood_dark')
    b.box((3.0, 0.15, 0.03), (0, 1.66, 1.09), (0, 0, 13), 'wood_grey', (1, 0, 0), jit=0.008)
    for x in (-1.3, 1.3):
        stud(b, (x, 1.66 + math.tan(math.radians(13)) * x, 1.108), (0, 0, 1), 0.014, 'rust')
    sheet(b, (-1.95, 2.78, 1.75), (1.95, 2.78, 1.75), (-1.95, 2.28, -1.3), (1.95, 2.28, -1.3), 18, (0, 1, -0.16), 2, 0.026, 0.6, {1: 0.16})
    for x in (-1.5, 1.5):
        beam(b, (x, 2.25, -1.25), (x, 2.72, 1.7), 0.07, 0.08, 'wood_dark')
        beam(b, (x, 1.75, 1.04), (x, 2.62, 1.6), 0.05, 0.05, 'wood_dark')
    b.box((1.9, 0.4, 0.03), (-0.35, 2.42, 1.62), (4, 0, -2), 'paint_yellow', (1, 0, 0), mat=CAT)
    b.push((-0.35, 2.42, 1.638), (4, 0, -2))
    b.text('WARUNG KOPI', 0.2, 'paint_red', mat=CAT)
    b.pop()
    papan(b, 2.4, 0.28, 0.43, 0.04, 1, 'wood', -0.1, 1.75)
    for x in (-1.1, 0.9):
        kot(b, 0.06, 0.43, 0.24, x, 0, 1.75, 'wood_dark')
    return m


def bangku():
    m = M('Bangku', 6)
    b = m.b
    papan(b, 1.5, 0.34, 0.42, 0.045, 2, 'wood_grey')
    for x in (-0.55, 0.55):
        b.tube([(x, -0.06, 0), (x, 0.42, 0)], [0.15, 0.14], 8, 'trunk', along='axis')
    return m


def tiang_listrik():
    m = M('Tiang_Listrik', 25)
    b = m.b
    b.tube([(0, -0.3, 0), (0.04, 4.0, 0), (0.0, 7.6, 0)], [0.13, 0.11, 0.085], 7, lambda i, k: mix('wood_grey', 'wood_dark', 0.7 * (k % 2)), cap_col='trunk_cut')
    beam(b, (-0.75, 7.1, 0), (0.75, 7.1, 0), 0.1, 0.09, 'wood_dark')
    for s in (-1, 1):
        beam(b, (s * 0.55, 7.05, 0), (0, 6.55, 0), 0.04, 0.03, 'steel_dark', (0, 0, 1))
        b.push((s * 0.66, 0, 0))
        b.lathe([(0.03, 7.14), (0.05, 7.18), (0.03, 7.22), (0.045, 7.26), (0.018, 7.31)], 7, 'paint_white')
        b.pop()
    for y in (1.3, 1.5):
        b.tube([(0.02, y, 0), (0.02, y + 0.06, 0)], 0.135, 7, 'steel_dark', (False, False), up=(1, 0, 0))
    kot(b, 0.2, 0.26, 0.004, 0.02, 1.7, 0.122, 'paint_yellow', mat=CAT)
    return m


# ================================================================ the football field, as it was left after the party
def panggung():
    """The stage. One end has gone down on its knees; the cloth behind it still says which year it was."""
    m = M('Panggung', 27)
    b, r = m.b, m.b.rng
    b.push((0, 0, 0), (0, 0, -2.2))
    for x in (-2.5, -0.85, 0.85, 2.4):
        for z in (-1.4, 0.0, 1.4):
            bamboo(b, (x, -0.25, z), (x, 0.72, z), 0.05, 1)
    for z in (-1.4, 0.0, 1.4):
        beam(b, (-2.7, 0.72, z), (2.7, 0.72, z), 0.08, 0.1, 'wood_dark')
    n = 21
    for i in range(n):
        if i in (15, 16):
            continue
        x = -2.62 + 5.24 * (i + 0.5) / n
        kot(b, 5.24 / n - 0.012, 0.03, 3.05 + r.uniform(-0.12, 0.05), x, 0.775, r.uniform(-0.04, 0.04), mix('wood', 'wood_grey', r.random()), (0, r.uniform(-0.5, 0.5), 0), along=(0, 0, 1), jit=0.004)
    b.box((0.25, 0.03, 2.4), (1.45, 0.42, 0.5), (24, 0, 6), 'wood_grey', (0, 0, 1))
    for x in (-2.55, 0.0, 2.55):
        bamboo(b, (x, 0.6, -1.5), (x + (0.35 if x > 2 else 0.02), 3.5 - (0.5 if x > 2 else 0), -1.5), 0.05, 3)
    bamboo(b, (-2.75, 3.38, -1.5), (3.0, 2.95, -1.5), 0.045, 4)
    # the cloth, torn at the lower right corner
    y = lambda x, t: lerp(3.32 - 0.078 * (x + 2.6), 1.05, t)
    for i in range(6):
        x0, x1 = -2.5 + 0.83 * i, -2.5 + 0.83 * (i + 1)
        b0, b1 = (1.0 if i < 4 else 0.62), (1.0 if i < 3 else 0.62 if i > 3 else 0.8)
        b.poly([(x0, y(x0, b0), -1.42), (x1, y(x1, b1), -1.44), (x1, y(x1, 0), -1.44), (x0, y(x0, 0), -1.44)], shade(mix('paint_red', 'sack', 0.2), 1.0 - 0.06 * (i % 2)), UP, [0.03, 0.03, 0, 0], 0.2 * i, DAUN, True)
    b.push((-0.15, 2.62, -1.405), (0, 0, -4.4))
    b.text('DIRGAHAYU', 0.42, 'paint_white', mat=CAT)
    b.pop()
    b.push((-0.6, 2.02, -1.395), (0, 0, -4.4))
    b.text('17 AGUSTUS 1998', 0.25, KREM, mat=CAT)
    b.pop()
    for x, a in ((-2.0, 0), (-1.5, 6)):                      # two loudspeakers nobody came back for
        kot(b, 0.45, 0.72 if a == 0 else 0.5, 0.36, x, 0.8, -1.0, 'cloth_dark', (0, a, 0))
        lingkar_z(b, 0.15, -0.812 if a == 0 else -0.8, 9, 'black', x, 1.05, CAT)
    b.pop()
    for i in range(3):
        kot(b, 0.9, 0.05, 0.28, -1.8, 0.2 + 0.2 * i, 2.15 - 0.27 * i, 'wood_grey')
    for x in (-2.2, -1.4):
        beam(b, (x, 0.0, 2.3), (x, 0.72, 1.45), 0.05, 0.12, 'wood_dark')
    return m


def umbul():
    """A tall party banner on bent bamboo."""
    m = M('Umbul', 28)
    b = m.b
    p = [(0, -0.3, 0), (0.02, 2.4, 0), (0.12, 4.0, 0), (0.42, 4.9, 0), (0.85, 5.2, 0)]
    b.tube(p, [0.045, 0.04, 0.03, 0.02, 0.01], 5, lambda i, k: mix('bamboo', 'husk', 0.6 * (k % 2)))
    for i in range(6):
        y0, y1 = 4.55 - 0.52 * i, 4.55 - 0.52 * (i + 1)
        w = 0.55 - 0.035 * i
        c = mix(('paint_red', KREM, 'paint_yellow')[i % 3], 'sack_dark', 0.25)
        if i == 5:
            q = [(0.08, y0, 0), (0.1, y1 - 0.1, 0.02), (0.1 + w * 0.5, y0 - 0.25, 0.0), (0.12 + w * 0.8, y1 - 0.2, 0.03), (0.1 + w, y0, 0)]
        else:
            q = [(0.08, y0, 0), (0.07, y1, 0.01), (0.09 + w - 0.03, y1, 0.02), (0.1 + w, y0, 0)]
        b.poly(q, c, UP, [0.02 * i, 0.02 * i + 0.02, 0.05 * i + 0.05, 0.05 * i][:len(q)] + [0.05] * max(0, len(q) - 4), 0.1 * i, DAUN, True)
    return m


def rumbai(name, lampu):
    """Four metres of line between two poles: little plastic flags, or party bulbs."""
    def f():
        m = M(name, 29)
        b, r = m.b, m.b.rng
        y = lambda x: -0.32 * (1 - (x / 2) ** 2)
        b.tube([(x, y(x), 0) for x in (-2, -1, 0, 1, 2)], 0.008, 3, 'rope' if not lampu else 'black', (False, False))
        n = m.part('Nyala') if lampu else b
        for i in range(8 if lampu else 13):
            x = -2 + 4 * (i + 0.5) / (8 if lampu else 13)
            if lampu:
                b.tube([(x, y(x), 0), (x, y(x) - 0.06, 0)], 0.018, 5, 'black')
                n.blob(0.045, (x, y(x) - 0.1, 0), 1, ('lamp', '#ff9a5a', '#ffd35a', '#9adfc0')[i % 4], jit=0.0)
                n.fmat = [NYALA] * len(n.fmat)
            elif r.random() < 0.82:
                c = mix(('paint_red', 'paint_white', 'paint_yellow', 'paint_blue', 'paint_white')[i % 5], 'sack_dark', 0.2)
                b.poly([(x - 0.1, y(x - 0.1), 0), (x + r.uniform(-0.03, 0.03), y(x) - 0.27, 0.01), (x + 0.1, y(x + 0.1), 0)], c, UP, [0, 0.06, 0], r.random(), DAUN, True)
        return m
    f.__name__ = name
    return f


def panjat_pinang():
    """The climbing pole. The prizes nobody won that afternoon still hang from its wheel."""
    m = M('Panjat_Pinang', 30)
    b, r = m.b, m.b.rng
    b.tube([(0, -0.4, 0), (0.03, 3.5, 0), (0.0, 7.4, 0)], [0.17, 0.13, 0.1], 8, lambda i, k: mix('wood_grey', 'husk', 0.5 * (k % 2)))
    b.tube([(math.cos(TAU * k / 14) * 0.95, 7.2, math.sin(TAU * k / 14) * 0.95) for k in range(15)], 0.03, 5, 'bamboo', (False, False), up=UP)
    for k in range(3):
        a = math.pi * k / 3
        b.tube([(math.cos(a) * 0.95, 7.2, math.sin(a) * 0.95), (-math.cos(a) * 0.95, 7.2, -math.sin(a) * 0.95)], 0.02, 4, 'bamboo')
    def gantung(a, l):
        p = V(math.cos(a) * 0.95, 7.2, math.sin(a) * 0.95)
        b.tube([p, p - V(0, l, 0)], 0.006, 3, 'rope')
        return p - V(0, l, 0)
    p = gantung(0.5, 0.5)
    b.tube([p, p - V(0, 0.24, 0)], [0.13, 0.1], 8, 'paint_blue', along='ring')
    p = gantung(1.9, 0.62)
    b.tube([p, p - V(0, 0.1, 0)], [0.16, 0.14], 9, 'zinc', along='ring')
    p = gantung(3.1, 0.45)
    b.poly([p + V(-0.16, 0, 0), p + V(-0.18, -0.42, 0.02), p + V(0.18, -0.42, 0.0), p + V(0.16, 0, 0)], mix('paint_red', 'sack', 0.3), UP, [0, 0.07, 0.07, 0], 0.4, DAUN, True)
    p = gantung(4.2, 0.4)
    b.box((0.26, 0.18, 0.14), p - V(0, 0.09, 0), col='husk')
    for a in (5.2, 5.9, 2.5):
        gantung(a, r.uniform(0.3, 0.6))
    b.tube([(0, 7.35, 0), (0, 8.5, 0)], 0.02, 5, 'bamboo')
    b.poly([(0, 8.45, 0), (0, 8.22, 0), (0.62, 8.19, 0.02), (0.62, 8.42, 0.02)], mix('paint_red', 'sack', 0.15), (1, 0, 0), [0, 0, 0.12, 0.12], 0.1, DAUN, True)
    b.poly([(0, 8.22, 0), (0, 7.99, 0), (0.62, 7.96, 0.02), (0.62, 8.19, 0.02)], 'paint_white', (1, 0, 0), [0, 0, 0.12, 0.12], 0.1, DAUN, True)
    return m


def gawang():
    m = M('Gawang', 31)
    b, r = m.b, m.b.rng
    for x in (-2.2, 2.2):
        bamboo(b, (x, -0.2, 0), (x, 2.1, 0), 0.055, 2)
        bamboo(b, (x, 2.05, 0), (x * 1.02, 0.0, -1.1), 0.03, 1)
    bamboo(b, (-2.35, 2.12, 0), (2.35, 2.05, 0), 0.055, 4)
    for i in range(9):                                       # what is left of the net
        x = -2.1 + 0.52 * i
        if i in (4, 5):
            continue
        b.tube([(x, 2.06, -0.02), (x + r.uniform(-0.1, 0.1), 1.0, -0.62), (x, 0.02, -1.05)], 0.006, 3, 'sack', (False, False))
    for t in (0.25, 0.5, 0.75):
        b.tube([(-2.2, 2.06 * (1 - t), -1.06 * t), (-0.35 - t, 2.0 * (1 - t) - 0.05, -1.06 * t)], 0.006, 3, 'sack', (False, False))
        b.tube([(0.75, 2.0 * (1 - t) - 0.08, -1.06 * t), (2.2, 2.06 * (1 - t), -1.06 * t)], 0.006, 3, 'sack', (False, False))
    return m


def kerupuk():
    """The line for the cracker-eating race: six strings, no crackers left."""
    m = M('Kerupuk', 32)
    b, r = m.b, m.b.rng
    for x in (-1.7, 1.7):
        bamboo(b, (x, -0.2, 0), (x * 1.03, 1.95, 0), 0.04, 2)
    b.tube([(-1.72, 1.85, 0), (0, 1.72, 0), (1.72, 1.85, 0)], 0.01, 4, 'rope')
    for i in range(6):
        x = -1.3 + 0.52 * i
        l = r.uniform(0.3, 0.5)
        b.tube([(x, 1.76, 0), (x + 0.02, 1.76 - l, 0)], 0.004, 3, KREM)
        if i == 4:
            b.poly([(x + 0.02 + math.cos(TAU * k / 7) * 0.075, 1.72 - l - 0.06 + math.sin(TAU * k / 7) * 0.07, 0) for k in range(7)], 'sack', (1, 0, 0), both=True)
    return m


def tiang_bendera():
    m = M('Tiang_Bendera', 34)
    b = m.b
    kot(b, 0.7, 0.25, 0.7, 0, -0.05, 0, 'stone', jit=0.012)
    b.tube([(0, 0.15, 0), (0, 6.2, 0)], [0.05, 0.035], 7, 'paint_white')
    b.blob(0.06, (0, 6.24, 0), 1, '#c79a45', jit=0.0)
    b.tube([(0.05, 0.9, 0), (0.06, 3.2, 0.01), (0.045, 6.1, 0)], 0.006, 3, 'rope')
    for i, c in enumerate(('paint_red', 'paint_white')):
        y = 5.95 - 0.3 * i
        b.poly([(0.05, y, 0), (0.05, y - 0.3, 0), (0.55, y - 0.36, 0.03), (0.55, y - 0.05, 0.03)], mix(c, 'sack', 0.12), (1, 0, 0), [0, 0, 0.08, 0.08], 0.3, DAUN, True)
        b.poly([(0.55, y - 0.05, 0.03), (0.55, y - 0.36, 0.03), (0.95, y - 0.44 + 0.07 * i, 0.0), (0.98, y - 0.14, 0.0)], mix(c, 'sack', 0.2), (1, 0, 0), [0.08, 0.08, 0.18, 0.18], 0.3, DAUN, True)
    return m


# ================================================================ the old houses, and the machine that is coming for them
def rumah_lama_a():
    """A worker's house on stilts that has begun to lean. Nobody has lived in it since 1998."""
    m = M('Rumah_Lama_A', 41)
    b, r = m.b, m.b.rng
    b.push((0, 0, 0), (2.5, 0, -6))
    w, d, f = 2.2, 1.9, 1.05
    for x in (-w + 0.1, 0, w - 0.1):
        for z in (-d + 0.1, d - 0.1):
            kot(b, 0.15, f + 0.35, 0.15, x, -0.35, z, 'wood_dark', jit=0.012)
            kot(b, 0.1, 2.25, 0.1, x, f, z, 'wood_dark', jit=0.008)
    for z in (-d + 0.1, d - 0.1):
        beam(b, (-w, f, z), (w, f, z), 0.1, 0.13, 'wood_dark')
        beam(b, (-w - 0.1, f + 2.25, z), (w + 0.1, f + 2.25, z), 0.09, 0.1, 'wood_dark')
    papan(b, w * 2, d * 2, f + 0.05, 0.035, 13, 'wood_grey', jit=0.006)
    boards(b, -w, -0.75, f + 0.08, f + 2.2, d - 0.03, cols=('wood_grey', 'wood', 'wood_dark'), broken=(2,))
    boards(b, 0.2, w, f + 0.08, f + 2.2, d - 0.03, cols=('wood_grey', 'wood', 'wood_dark'))
    kot(b, 0.95, 0.35, 0.03, -0.27, f + 1.85, d - 0.03, 'wood_grey')
    for yaw, u, z, rusak in ((180, w, d - 0.03, (3, 4, 9)), (90, d, w - 0.03, (1,)), (-90, d, w - 0.03, (5, 6))):
        b.push((0, 0, 0), (0, yaw, 0))
        boards(b, -u, u, f + 0.08, f + 2.2, z, cols=('wood_grey', 'wood', 'wood_dark'), broken=rusak)
        b.pop()
    puncak = f + 3.45
    for s in (-1, 1):
        for x in (-w - 0.2, 0, w + 0.2):
            beam(b, (x, puncak, 0), (x, f + 2.1, s * (d + 0.45)), 0.07, 0.08, 'wood_dark')
        for t in (0.3, 0.7):
            beam(b, (-w - 0.3, lerp(puncak, f + 2.1, t) + 0.05, s * (d + 0.45) * t), (w + 0.3, lerp(puncak, f + 2.1, t) + 0.05, s * (d + 0.45) * t), 0.05, 0.05, 'wood')
        x0, x1 = (-w - 0.35, w + 0.35) if s < 0 else (-w - 0.35, 0.95)
        sheet(b, (x0, puncak + 0.08, 0), (x1, puncak + 0.08, 0), (x0, f + 2.12, s * (d + 0.55)), (x1, f + 2.12, s * (d + 0.55)), 20 if s < 0 else 14, (0, 1, 0.6 * s), 2, 0.026, 0.85, {1: 0.3, 3: 0.12} if s > 0 else {2: 0.25})
    for x in (-w, w):                                        # gables
        for i in range(5):
            z = -1.3 + 0.65 * i
            h = (1 - abs(z) / (d + 0.45)) * 1.2
            kot(b, 0.03, h, 0.6, x * 0.99, f + 2.25, z, mix('wood_grey', 'wood_dark', r.random()), jit=0.006, along=UP)
    b.pop()
    beam(b, (-0.75, 0.0, d + 1.0), (-0.72, 1.0, d - 0.05), 0.05, 0.12, 'wood_dark')
    beam(b, (0.15, 0.0, d + 1.0), (0.18, 0.95, d - 0.05), 0.05, 0.12, 'wood_dark')
    for i in (0, 2):
        kot(b, 0.85, 0.04, 0.2, -0.28, 0.24 + 0.24 * i, d + 0.72 - 0.24 * i, 'wood_grey', (0, 0, 3 - 2 * i))
    return m


def rumah_lama_b():
    """The one next to it has already come down. The door frame is still standing."""
    m = M('Rumah_Lama_B', 42)
    b, r = m.b, m.b.rng
    for x, z, h, a in ((-1.9, -1.5, 0.9, 6), (1.9, -1.5, 1.5, -14), (-1.9, 1.5, 0.5, 0), (1.8, 1.4, 0.7, 20), (0.0, -1.6, 1.9, 9)):
        kot(b, 0.15, h + 0.3, 0.15, x, -0.3, z, 'wood_dark', (0, 0, a), jit=0.012)
    for i in range(16):
        b.box((r.uniform(1.0, 2.2), 0.035, r.uniform(0.16, 0.26)), (r.uniform(-1.5, 1.5), 0.08 + 0.028 * i, r.uniform(-1.2, 1.2)), (r.uniform(-9, 9), r.uniform(0, 180), r.uniform(-8, 8)), mix('wood_grey', 'wood_dark', r.random()), (1, 0, 0), jit=0.008)
    sheet(b, (-2.4, 1.75, -0.2), (1.9, 1.35, -0.5), (-2.6, 0.12, 1.9), (1.8, 0.25, 1.9), 18, (0, 1, 0.6), 2, 0.03, 0.9, {2: 0.3})
    sheet(b, (-2.1, 1.7, -0.3), (2.2, 1.1, -0.6), (-2.3, 0.45, -2.2), (2.3, 0.05, -2.3), 18, (0, 1, -0.5), 2, 0.03, 0.9, {0: 0.2, 3: 0.4})
    beam(b, (-2.3, 1.75, -0.25), (2.1, 1.22, -0.55), 0.08, 0.1, 'wood_dark')
    for x in (2.75, 3.65):
        kot(b, 0.09, 2.15, 0.09, x, -0.1, 1.6, 'wood_dark')
    kot(b, 1.12, 0.1, 0.1, 3.2, 2.02, 1.6, 'wood_dark')
    b.push((3.6, 0.0, 1.62), (0, 62, 0))
    boards(b, -0.8, 0.0, 0.08, 1.95, 0.0, cols=(HIJAU, 'wood_grey', 'wood_dark'))
    b.pop()
    return m


def ekskavator():
    """Parked with its bucket on the ground, waiting for the first of July."""
    m = M('Ekskavator', 43)
    b, r = m.b, m.b.rng
    for s in (-1, 1):
        g = [(-1.55, 0.12), (-1.25, -0.02), (1.25, -0.02), (1.55, 0.12), (1.7, 0.4), (1.5, 0.68), (1.2, 0.76), (-1.2, 0.76), (-1.5, 0.68), (-1.7, 0.4)]
        ekstrusi(b, g, s * 1.0 - 0.27, s * 1.0 + 0.27, 'rubber', mix('rubber', 'soil', 0.3))
        for z in (-1.2, -0.4, 0.4, 1.2):
            b.tube([(s * 1.0 - 0.29, 0.38, z), (s * 1.0 + 0.29, 0.38, z)], 0.22, 9, 'steel_dark', along='ring', cap_col=ORANYE_TUA)
        for i in range(11):
            kot(b, 0.56, 0.035, 0.09, s * 1.0, 0.76, -1.25 + 0.25 * i, 'steel_dark')
    kot(b, 1.5, 0.3, 1.9, 0, 0.36, 0, 'steel_dark')
    b.tube([(0, 0.66, 0), (0, 0.92, 0)], 0.62, 12, 'steel_dark', along='ring')
    b.push((0, 0.92, 0), (0, 16, 0))
    ekstrusi(b, [(-1.75, 0.1), (1.0, 0.0), (1.0, 0.85), (0.2, 0.95), (-1.6, 1.1), (-1.85, 0.8)], -1.1, 1.1, ORANYE, shade(ORANYE, 1.12))
    ekstrusi(b, [(-1.9, 0.12), (-1.25, 0.05), (-1.25, 0.98), (-1.85, 1.0), (-2.05, 0.6)], -1.12, 1.12, 'cloth_dark')
    ekstrusi(b, [(-0.4, 0.85), (1.05, 0.8), (1.1, 1.35), (0.75, 2.15), (-0.35, 2.15)], 0.18, 1.08, ORANYE, 'paint_white')        # cab
    kaca = mix('glass', 'black', 0.35)
    for x in (0.172, 1.088):
        n = (1 if x > 1 else -1, 0, 0)
        facing(b, [(x, 0.98, -0.25), (x, 0.98, 0.9), (x, 1.36, 0.95), (x, 2.02, 0.66), (x, 2.02, -0.25)], n, kaca, (0, 1, 0), mat=CAT)
        facing(b, [(x + 0.004 * n[0], 1.1, 0.0), (x + 0.004 * n[0], 1.1, 0.2), (x + 0.004 * n[0], 1.9, 0.45), (x + 0.004 * n[0], 1.9, 0.25)], n, mix(kaca, 'paint_white', 0.3), UP, mat=CAT)
    facing(b, [(0.26, 1.4, 1.1), (1.0, 1.4, 1.1), (1.0, 2.05, 0.81), (0.26, 2.05, 0.81)], (0, 0.4, 1), kaca, UP, mat=CAT)
    kot(b, 0.6, 0.18, 0.005, -0.55, 0.42, -2.06, 'paint_yellow', mat=CAT)
    b.push((-1.106, 0.5, -0.55), (0, -90, 0))
    b.text('07', 0.36, 'cloth_dark', mat=CAT)
    b.pop()
    # boom, stick and bucket
    bx = -0.12
    p = [V(bx, 0.75, 0.75), V(bx, 2.3, 1.75), V(bx, 2.75, 2.85), V(bx, 0.3, 4.3)]
    for i, w in ((0, 0.36), (1, 0.32)):
        beam(b, p[i], p[i + 1] + (p[i + 1] - p[i]).normalized() * 0.1, 0.3, w, ORANYE, (0, 1, -0.6))
    beam(b, p[2] + V(0, 0.4, -0.24), p[3], 0.24, 0.28, shade(ORANYE, 0.92), (0, 1, 1))
    for a, c in ((V(bx - 0.24, 0.8, 1.0), V(bx - 0.2, 1.95, 1.8)), (V(bx + 0.24, 0.8, 1.0), V(bx + 0.2, 1.95, 1.8)), (V(bx, 2.62, 1.85), V(bx, 3.1, 2.6)), (V(bx, 2.35, 3.35), V(bx, 0.75, 4.35))):
        b.tube([a, a.lerp(c, 0.6)], 0.065, 7, 'cloth_dark')
        b.tube([a.lerp(c, 0.55), c], 0.035, 6, 'steel')
    g = [(4.1, 0.42), (4.5, 0.4), (4.85, -0.05), (4.78, -0.6), (4.35, -0.9), (3.72, -0.88), (4.05, -0.55), (4.2, -0.1)]
    ekstrusi(b, g, bx - 0.42, bx + 0.42, mix('steel_dark', ORANYE_TUA, 0.4))
    for i in range(4):
        b.box((0.09, 0.07, 0.3), (bx - 0.33 + 0.22 * i, -0.87, 3.62), (0, 0, 0), 'steel')
    b.pop()
    return m


def patok():
    """The surveyor's stake. There is one every ten metres, and they go straight through the graves."""
    m = M('Patok', 3)
    b = m.b
    kot(b, 0.05, 1.15, 0.05, 0, -0.2, 0, 'trunk_cut', jit=0.002)
    kot(b, 0.055, 0.16, 0.055, 0, 0.78, 0, 'paint_red')
    for i, (l, y) in enumerate(((0.55, 0.9), (0.4, 0.88))):
        b.poly([(0.02, y, 0.03), (0.02, y - 0.05, 0.03), (l * 0.5, y - 0.12, 0.05 + 0.05 * i), (l, y - 0.1 - 0.08 * i, 0.0), (l, y - 0.03 - 0.08 * i, 0.0), (l * 0.5, y - 0.05, 0.05 + 0.05 * i)], '#ff7a1c', (1, 0, 0), [0, 0, 0.06, 0.16, 0.16, 0.06], 0.4 * i, DAUN, True)
    return m


def papan_proyek():
    m = M('Papan_Proyek', 5)
    b = m.b
    for x in (-0.95, 0.95):
        kot(b, 0.1, 2.35, 0.07, x, -0.2, -0.05, 'trunk_cut', jit=0.005)
    kot(b, 2.4, 1.35, 0.04, 0, 0.85, 0.0, 'paint_white', mat=CAT)
    kot(b, 2.4, 0.26, 0.004, 0, 1.94, 0.021, 'paint_red', mat=CAT)
    for y, s, h, c in ((2.07, 'PROYEK PEREMAJAAN', 0.13, 'paint_white'), (1.74, 'KEBUN SEI RANGGAS', 0.13, 'cloth_dark'), (1.44, 'MULAI 1 JULI 2009', 0.17, 'paint_red'), (1.18, 'AREAL INI DIKOSONGKAN', 0.1, 'cloth_dark'), (0.98, 'PT MITRA RANGGAS SAWIT', 0.075, 'cloth')):
        b.push((0, y, 0.0265))
        b.text(s, h, c, mat=CAT)
        b.pop()
    return m


def truk_karat():
    """The estate's old lorry, where it stopped. Ferns have taken the bed."""
    m = M('Truk_Karat', 44)
    b, r = m.b, m.b.rng
    T.BLUE, T.DARK = mix('rust', 'paint_blue', 0.22), mix('rust', 'black', 0.45)
    simpan = dict(INK)
    INK.update({'paint_yellow': '#a5853f', 'wood': '#7d6a55', 'paint_white': '#c9bfa8', 'steel': '#7d6a60', 'lamp': '#6d7a78'})
    b.push((0.1, 0.92, 0), (0, 0, 2.5))
    T.cab(b)
    T.bed(b)
    for x, s in ((1.04, 1), (-1.72, -1)):
        T.wheel(b, x, 0.78 * s, s)
    b.pop()
    INK.clear()
    INK.update(simpan)
    b.fmat = [0 if k == 1 else k for k in b.fmat]             # its lamps are dead
    for i in range(9):
        x, z = r.uniform(-2.5, 0.0), r.uniform(-0.7, 0.7)
        for k in range(7):
            a = TAU * k / 7 + r.uniform(-0.2, 0.2)
            l = r.uniform(0.45, 0.85)
            c, s = math.cos(a), math.sin(a)
            o, u = V(x, 0.5, z), V(-s, 0, c)
            b.poly([o, o + V(c * l * 0.5, 0.42, s * l * 0.5) + u * 0.08, o + V(c * l, 0.28, s * l), o + V(c * l * 0.5, 0.42, s * l * 0.5) - u * 0.08], mix('fern', 'fern_light', r.random()), (c, 0, s), [0, 0.03, 0.07, 0.03], r.random(), DAUN, True)
    for i in range(14):                                      # a creeper over the cab
        t = i / 13
        o = V(0.5 + 1.2 * t, 1.93 + 0.05 * math.sin(9 * t), -0.8 + 1.5 * t * r.uniform(0.7, 1.0))
        a = r.uniform(0, TAU)
        c, s = math.cos(a), math.sin(a)
        b.poly([o, o + V(c * 0.12 - s * 0.09, 0.05, s * 0.12 + c * 0.09), o + V(c * 0.26, 0.02, s * 0.26), o + V(c * 0.12 + s * 0.09, 0.05, s * 0.12 - c * 0.09)], mix('frond', 'frond_new', r.random()), (c, 0, s), 0.01, r.random(), DAUN, True)
    return m


# ================================================================ over the creek and down to the mill
def titian():
    """Three logs and what planks are left, from x = 0 to x = 8.6."""
    m = M('Titian', 45)
    b, r = m.b, m.b.rng
    for z in (-0.45, 0.02, 0.47):
        b.tube([(-0.35, -0.16, z), (2.6, -0.17 + r.uniform(-0.02, 0.02), z + r.uniform(-0.04, 0.04)), (5.9, -0.17, z + r.uniform(-0.04, 0.04)), (8.95, -0.16, z)], [0.15, 0.14, 0.13, 0.12], 8, lambda i, k: mix('trunk_dark', 'trunk', 0.2 + 0.6 * (k % 2)), cap_col='trunk_cut')
    n = 30
    for i in range(n):
        if i in (11, 19, 20):
            continue
        x = 8.6 * (i + 0.5) / n
        kot(b, 8.6 / n - 0.03, 0.04, 1.35 + r.uniform(-0.1, 0.12), x, -0.04, r.uniform(-0.03, 0.03), mix('wood_grey', 'wood', r.random()), (0, r.uniform(-2, 2), r.uniform(-1.5, 1.5)), along=(0, 0, 1), jit=0.006)
    tiang = [(0.1, 0.0), (2.9, 0.03), (5.7, -0.04), (8.5, 0.0)]
    for s in (-1, 1):
        for x, j in tiang:
            if s < 0 and x == 5.7:
                continue
            bamboo(b, (x, -0.45, s * 0.62), (x + j, 0.95, s * 0.68), 0.032, 1)
        q = [(x + j, 0.88, s * 0.68) for x, j in tiang if not (s < 0 and x == 5.7)]
        t = []
        for i in range(len(q) - 1):
            a, c = V(q[i]), V(q[i + 1])
            t += [a, a.lerp(c, 0.5) - V(0, 0.09 * (c - a).length / 2.8, 0)]
        rope(b, t + [V(q[-1])], 0.012)
    return m


def kuda_rel():
    """A trestle under the rails. The origin is its top; the legs go down as far as they need to."""
    m = M('Kuda_Rel', 46)
    b = m.b
    beam(b, (-0.8, -0.1, 0), (0.8, -0.1, 0), 0.2, 0.2, 'wood_dark', jit=0.008)
    for s in (-1, 1):
        beam(b, (s * 0.5, -0.18, 0), (s * 1.15, -4.6, 0), 0.17, 0.17, 'wood_dark', (0, 0, 1), 0.01)
        beam(b, (s * 0.66, -1.2, 0.1), (-s * 0.9, -2.9, 0.1), 0.05, 0.13, 'wood', (0, 0, 1))
        stud(b, (s * 0.62, -0.95, 0.09), (0, 0, 1), 0.02, 'rust')
    beam(b, (-0.72, -1.05, -0.1), (0.72, -1.05, -0.1), 0.05, 0.15, 'wood', (0, 0, 1))
    return m


def balok_rel():
    """Two metres of beams that carry the rails between the trestles."""
    m = M('Balok_Rel', 47)
    b = m.b
    for s in (-1, 1):
        beam(b, (s * 0.36, -0.1, -1.0), (s * 0.36, -0.1, 1.0), 0.14, 0.2, 'wood_dark', jit=0.004)
    return m


def penahan_rel():
    """The buffer at the top of the line."""
    m = M('Penahan_Rel', 48)
    b = m.b
    for s in (-1, 1):
        beam(b, (s * 0.42, -0.2, 0), (s * 0.42, 0.85, 0), 0.16, 0.16, 'wood_dark', (0, 0, 1))
        beam(b, (s * 0.42, 0.7, -0.05), (s * 0.42, -0.1, -0.85), 0.12, 0.12, 'wood_dark')
    for i in range(7):
        kot(b, 1.4 / 7, 0.26, 0.09, -0.6 + 1.4 / 7 * i - 0.0, 0.5, 0.1, 'paint_red' if i % 2 else 'paint_white')
    return m


# ================================================================ what drives in and out
def bus():
    """The evening bus. The front is +z, the door is on the left (+x), the driver sits on the right."""
    m = M('Bus', 51)
    b, r = m.b, m.b.rng
    W, y0, y1, y2, y3 = 1.06, 0.42, 1.32, 2.12, 2.42
    BODI, ATAS = '#4a7a5a', '#dccfa6'
    d0, d1 = 1.5, 2.3                                        # the doorway
    def sisi(s, z0, z1, a, c, col, dalam='cloth_dark', mat=None):
        facing(b, [(s * W, a, z0), (s * W, a, z1), (s * W, c, z1), (s * W, c, z0)], (s, 0, 0), col, (0, 0, 1), mat=mat)
        facing(b, [(s * (W - 0.04), a, z0), (s * (W - 0.04), a, z1), (s * (W - 0.04), c, z1), (s * (W - 0.04), c, z0)], (-s, 0, 0), dalam, (0, 0, 1))
    for s in (-1, 1):
        ruas = [(-3.2, d0), (d1, 3.05)] if s > 0 else [(-3.2, 3.05)]
        for z0, z1 in ruas:
            sisi(s, z0, z1, y0, 0.8, shade(BODI, 0.85))
            sisi(s, z0, z1, 0.8, y1, BODI)
            sisi(s, z0, z1, y2, y3, ATAS)
            facing(b, [(s * (W + 0.004), 1.12, z0), (s * (W + 0.004), 1.12, z1), (s * (W + 0.004), 1.22, z1), (s * (W + 0.004), 1.22, z0)], (s, 0, 0), 'paint_yellow', (0, 0, 1), mat=CAT)
            facing(b, [(s * W, y1, z0), (s * W, y1, z1), (s * (W - 0.05), y1, z1), (s * (W - 0.05), y1, z0)], (0, 1, 0), shade(BODI, 1.1), (0, 0, 1))
        tiang = [-3.2, -2.35, -1.5, -0.65, 0.2, 0.95, 1.5, 2.3, 2.98]
        for z in tiang:
            kot(b, 0.05, y2 - y1, 0.09, s * (W - 0.025), y1, z + 0.04 * (z < 0) - 0.02 * (z > 2.5), ATAS)
        for i in range(5):                                   # sliding panes, some of them open
            z0, z1 = tiang[i] + 0.09, tiang[i + 1] - 0.02
            atas = y2 if (i + (s > 0)) % 3 else y1 + 0.42
            b.poly([(s * (W - 0.02), y1, z0), (s * (W - 0.02), y1, z1), (s * (W - 0.02), atas, z1), (s * (W - 0.02), atas, z0)], mix('glass', 'lamp', 0.35), UP, mat=CAT, both=True)
        for z in (2.02 if s < 0 else 2.62, -2.0):            # wheel arches and wheels
            if s > 0 and z > 0:
                z = 2.72
            facing(b, [(s * (W + 0.006), 0.42 + 0.5 * math.sin(a), z + 0.52 * math.cos(a)) for a in [math.pi * k / 7 for k in range(8)]], (s, 0, 0), 'black', UP)
    for s in (-1, 1):
        for z in (2.72 if s > 0 else 2.72, -2.0):
            b.push((s * 0.86, 0, z), (0, 90 * s, 0))
            b.push((0, 1.25, 0))
            T.wheel(b, 0, 0.06, 1)
            b.pop()
            b.pop()
    # floor, ceiling, roof with a rack
    plate_y = 0.72
    facing(b, [(-W, plate_y, -3.2), (W, plate_y, -3.2), (W, plate_y, 3.05), (-W, plate_y, 3.05)], (0, 1, 0), 'steel_dark', (0, 0, 1))
    facing(b, [(-W, y0, -3.2), (W, y0, -3.2), (W, y0, 3.05), (-W, y0, 3.05)], (0, -1, 0), 'black', (0, 0, 1))
    for s in (-1, 1):
        facing(b, [(s * W, y3, -3.25), (s * W, y3, 3.1), (s * 0.72, 2.6, 3.0), (s * 0.72, 2.6, -3.15)], (s, 1, 0), ATAS, (0, 0, 1))
    facing(b, [(-0.72, 2.6, -3.15), (0.72, 2.6, -3.15), (0.72, 2.6, 3.0), (-0.72, 2.6, 3.0)], (0, 1, 0), shade(ATAS, 1.05), (0, 0, 1))
    facing(b, [(-W, y3 - 0.02, -3.2), (W, y3 - 0.02, -3.2), (W, y3 - 0.02, 3.05), (-W, y3 - 0.02, 3.05)], (0, -1, 0), 'sack_dark', (0, 0, 1))
    for z, n in ((3.05, 1), (-3.2, -1)):
        facing(b, [(-W, y3, z), (W, y3, z), (0.72, 2.6, z - 0.05 * n), (-0.72, 2.6, z - 0.05 * n)], (0, 0, n), ATAS, (1, 0, 0))
    for s in (-1, 1):
        b.tube([(s * 0.8, 2.78, -2.6), (s * 0.8, 2.78, 1.2)], 0.018, 5, 'steel')
        for z in (-2.6, -1.3, 0.0, 1.2):
            b.tube([(s * 0.8, 2.56, z), (s * 0.8, 2.78, z)], 0.015, 4, 'steel')
    for z in (-2.6, 1.2):
        b.tube([(-0.8, 2.78, z), (0.8, 2.78, z)], 0.018, 5, 'steel')
    for x, z, w, h, d, c in ((-0.35, -2.1, 0.7, 0.42, 0.8, 'sack'), (0.4, -1.9, 0.6, 0.3, 0.6, 'husk'), (-0.3, -1.1, 0.8, 0.34, 0.6, 'paint_blue'), (0.35, -0.8, 0.5, 0.45, 0.7, 'sack_dark'), (-0.1, 0.1, 1.0, 0.25, 0.6, 'husk')):
        kot(b, w, h, d, x, 2.62, z, c, jit=0.03)
    b.tube([(0.1, 2.68, 0.85), (0.1, 2.84, 0.85)], 0.4, 11, 'rubber', along='ring')
    tali(b, [(-0.8, 2.75, -2.4), (-0.2, 3.1, -1.9), (0.8, 2.75, -1.2), (0.2, 3.02, -0.7), (-0.8, 2.75, 0.0)], 0.012)
    # the front
    fz = 3.05
    facing(b, [(-W, y0, fz), (W, y0, fz), (W, y1 - 0.1, fz), (-W, y1 - 0.1, fz)], (0, 0, 1), BODI, (1, 0, 0), 'cloth_dark')
    facing(b, [(-W, y2, fz), (W, y2, fz), (W, y3, fz), (-W, y3, fz)], (0, 0, 1), ATAS, (1, 0, 0), 'sack_dark')
    for x in (-W + 0.04, 0, W - 0.04):
        kot(b, 0.07, y2 - y1 + 0.12, 0.06, x, y1 - 0.11, fz - 0.03, ATAS)
    for s in (-1, 1):                                        # windscreen: only its shine, so the driver can be seen
        b.poly([(s * 0.1 + 0.05, 1.35, fz), (s * 0.1 + 0.2, 1.35, fz), (s * 0.55 + 0.25, 2.0, fz - 0.01), (s * 0.55 + 0.12, 2.0, fz - 0.01)], mix('glass', 'paint_white', 0.5), UP, both=True, mat=CAT)
    kot(b, 1.2, 0.3, 0.03, 0, 0.62, fz, 'steel_dark')
    for k in range(5):
        kot(b, 1.14, 0.02, 0.02, 0, 0.66 + 0.055 * k, fz + 0.015, 'steel')
    for s in (-1, 1):
        b.tube([(s * 0.8, 0.78, fz - 0.02), (s * 0.8, 0.78, fz + 0.04)], [0.13, 0.14], 10, 'steel', (False, False), up=(0, 1, 0))
        lingkar_z(b, 0.12, fz + 0.035, 10, 'lamp', s * 0.8, 0.78, NYALA)
        kot(b, 0.16, 0.06, 0.02, s * 0.8, 0.56, fz, 'paint_yellow')
        b.tube([(s * W, 1.5, fz - 0.05), (s * (W + 0.22), 1.62, fz + 0.12), (s * (W + 0.22), 1.9, fz + 0.12)], 0.012, 4, 'steel_dark')
        kot(b, 0.17, 0.32, 0.03, s * (W + 0.22), 1.6, fz + 0.12, 'steel_dark')
    kot(b, 2.14, 0.17, 0.12, 0, 0.36, fz + 0.05, 'paint_white')
    kot(b, 0.5, 0.13, 0.01, 0, 0.375, fz + 0.115, 'black', mat=CAT)
    b.push((0, 0.44, fz + 0.1215))
    b.text('BM 1717 RS', 0.07, 'paint_white', mat=CAT)
    b.pop()
    kot(b, 1.5, 0.22, 0.02, 0, y2 + 0.04, fz + 0.01, 'black', mat=CAT)
    b.push((0, y2 + 0.15, fz + 0.0325))
    b.text('SEI RANGGAS - KOTA', 0.105, 'lamp', mat=NYALA)
    b.pop()
    # the back
    bz = -3.2
    facing(b, [(-W, y0, bz), (W, y0, bz), (W, y1, bz), (-W, y1, bz)], (0, 0, -1), BODI, (1, 0, 0), 'cloth_dark')
    facing(b, [(-W, y2, bz), (W, y2, bz), (W, y3, bz), (-W, y3, bz)], (0, 0, -1), ATAS, (1, 0, 0), 'sack_dark')
    b.poly([(-W + 0.08, y1, bz + 0.01), (W - 0.08, y1, bz + 0.01), (W - 0.08, y2, bz + 0.01), (-W + 0.08, y2, bz + 0.01)], mix('glass', 'lamp', 0.3), UP, mat=CAT, both=True)
    kot(b, 2.14, 0.16, 0.1, 0, 0.38, bz - 0.04, 'steel_dark')
    for s in (-1, 1):
        facing(b, [(s * 0.86 - 0.09, 0.66, bz - 0.012), (s * 0.86 + 0.09, 0.66, bz - 0.012), (s * 0.86 + 0.09, 0.92, bz - 0.012), (s * 0.86 - 0.09, 0.92, bz - 0.012)], (0, 0, -1), '#d8402a', (1, 0, 0), mat=NYALA)
    b.push((0, 1.0, bz - 0.006), (0, 180, 0))
    b.text('PELAN ASAL SAMPAI', 0.15, 'paint_yellow', mat=CAT)
    b.pop()
    for s in (-1, 1):
        b.push((s * (W + 0.006), 0.97, -0.75), (0, 90 * s, 0))
        b.text('SINAR RANGGAS', 0.24, 'paint_white', mat=CAT)
        b.pop()
    # inside: seats, the driver's place, a string of beads on the mirror
    for z in (-2.75, -1.95, -1.15, -0.35, 0.45):
        for s in (-1, 1):
            kot(b, 0.78, 0.36, 0.42, s * 0.6, plate_y, z, 'paint_red')
            kot(b, 0.78, 0.55, 0.09, s * 0.6, plate_y + 0.36, z - 0.2, 'paint_red', (-7, 0, 0))
    kot(b, 0.52, 0.4, 0.46, -0.58, plate_y, 1.75, 'cloth_dark')
    kot(b, 0.52, 0.6, 0.1, -0.58, plate_y + 0.4, 1.5, 'cloth_dark', (-6, 0, 0))
    kot(b, 2.0, 0.32, 0.3, 0, 0.98, 2.85, 'black')
    c, ax = V(-0.58, 1.42, 2.42), V(0, 0.75, -0.66).normalized()
    u, v = V(1, 0, 0), ax.cross(V(1, 0, 0))
    b.tube([c + (u * math.cos(TAU * k / 12) + v * math.sin(TAU * k / 12)) * 0.21 for k in range(13)], 0.015, 4, 'black', (False, False))
    b.tube([c, c - ax * 0.35], 0.02, 5, 'black')
    b.tube([(0.02, 2.05, 2.95), (0.03, 1.9, 2.96), (0.0, 1.78, 2.95)], 0.01, 4, 'paint_yellow')
    # the step and the door that folds back
    kot(b, 0.3, 0.05, 0.76, W - 0.15, 0.45, (d0 + d1) / 2, 'steel_dark')
    p = m.part('Pintu', (W, 0.45, d1))
    facing(p, [(0, 0, 0), (0, 0, -0.78), (0, 0.9, -0.78), (0, 0.9, 0)], (1, 0, 0), BODI, UP, 'cloth_dark')
    facing(p, [(0, 1.62, 0), (0, 1.62, -0.78), (0, 1.7, -0.78), (0, 1.7, 0)], (1, 0, 0), BODI, UP, 'cloth_dark')
    for z in (-0.03, -0.75):
        kot(p, 0.03, 0.74, 0.06, 0, 0.89, z, BODI)
    p.poly([(0.0, 0.92, -0.08), (0.0, 0.92, -0.72), (0.0, 1.6, -0.72), (0.0, 1.6, -0.08)], mix('glass', 'lamp', 0.3), UP, mat=CAT, both=True)
    return m


def mobil_dinas():
    """The company car, too clean for this road. Front +z."""
    m = M('Mobil_Dinas', 52)
    b, r = m.b, m.b.rng
    C = '#31404a'
    W = 0.86
    ekstrusi(b, [(-2.15, 0.36), (2.1, 0.36), (2.2, 0.62), (2.12, 0.95), (1.15, 1.06), (-2.12, 1.06), (-2.2, 0.7)], -W, W, C)
    ekstrusi(b, [(-2.08, 1.06), (1.12, 1.06), (0.5, 1.78), (-1.98, 1.8)], -W + 0.05, W - 0.05, C)
    kaca = '#20262e'
    for s in (-1, 1):
        x = s * (W - 0.045)
        for z0, z1, t0, t1 in ((-1.95, -1.15, -1.9, -1.15), (-1.07, -0.25, -1.07, -0.25), (-0.17, 0.95, -0.17, 0.5)):
            facing(b, [(x, 1.12, z0), (x, 1.12, z1), (x, 1.7, t1), (x, 1.7, t0)], (s, 0, 0), kaca, UP, mat=CAT)
            facing(b, [(x + s * 0.002, 1.2, z0 + 0.12), (x + s * 0.002, 1.2, z0 + 0.26), (x + s * 0.002, 1.64, z0 + 0.44), (x + s * 0.002, 1.64, z0 + 0.3)], (s, 0, 0), mix(kaca, 'paint_white', 0.35), UP, mat=CAT)
        facing(b, [(s * (W + 0.004), 0.64, -2.1), (s * (W + 0.004), 0.64, 2.1), (s * (W + 0.004), 0.72, 2.1), (s * (W + 0.004), 0.72, -2.1)], (s, 0, 0), 'paint_white', (0, 0, 1), mat=CAT)
        for z in (-1.11, -0.21, 0.98):
            facing(b, [(s * (W + 0.005), 0.42, z), (s * (W + 0.005), 0.42, z + 0.014), (s * (W + 0.005), 1.05, z + 0.014), (s * (W + 0.005), 1.05, z)], (s, 0, 0), 'black', UP, mat=CAT)
        for z in (1.4, -1.35):
            facing(b, [(s * (W + 0.006), 0.36 + 0.46 * math.sin(a), z + 0.46 * math.cos(a)) for a in [math.pi * k / 7 for k in range(8)]], (s, 0, 0), 'black', UP)
            b.push((s * 0.74, 0, z), (0, 90 * s, 0), 0.86)
            b.push((0, 1.25, 0))
            T.wheel(b, 0, 0.0, 1)
            b.pop()
            b.pop()
        # the company's mark on the door: a palm in a ring
        x = s * (W + 0.007)
        facing(b, [(x, 0.88 + 0.13 * math.sin(TAU * k / 12), 0.38 + 0.13 * math.cos(TAU * k / 12)) for k in range(12)], (s, 0, 0), 'paint_white', UP, mat=CAT)
        facing(b, [(x + s * 0.002, 0.78, 0.37), (x + s * 0.002, 0.78, 0.39), (x + s * 0.002, 0.9, 0.39), (x + s * 0.002, 0.9, 0.37)], (s, 0, 0), HIJAU, UP, mat=CAT)
        for a in (0.3, 1.0, 1.57, 2.14, 2.84):
            c, q = math.cos(a) * 0.09, math.sin(a) * 0.075
            facing(b, [(x + s * 0.002, 0.9, 0.38), (x + s * 0.002, 0.9 + q * 0.6 + 0.018, 0.38 + c * 0.5), (x + s * 0.002, 0.9 + q, 0.38 + c), (x + s * 0.002, 0.9 + q * 0.5 - 0.006, 0.38 + c * 0.55)], (s, 0, 0), HIJAU, UP, mat=CAT)
    facing(b, [(-0.72, 1.12, 1.07), (0.72, 1.12, 1.07), (0.68, 1.72, 0.555), (-0.68, 1.72, 0.555)], (0, 0.6, 1), kaca, UP, mat=CAT)
    facing(b, [(-0.7, 1.14, -2.075), (0.7, 1.14, -2.075), (0.68, 1.7, -2.0), (-0.68, 1.7, -2.0)], (0, 0, -1), kaca, UP, mat=CAT)
    kot(b, 1.0, 0.18, 0.03, 0, 0.72, 2.18, 'steel_dark')
    for k in range(3):
        kot(b, 0.96, 0.018, 0.02, 0, 0.75 + 0.05 * k, 2.2, 'steel')
    for s in (-1, 1):
        facing(b, [(s * 0.68 - 0.13, 0.7, 2.21), (s * 0.68 + 0.13, 0.7, 2.21), (s * 0.68 + 0.13, 0.9, 2.165), (s * 0.68 - 0.13, 0.9, 2.165)], (0, 0, 1), 'lamp', (1, 0, 0), mat=NYALA)
        facing(b, [(s * 0.72 - 0.09, 0.74, -2.21), (s * 0.72 + 0.09, 0.74, -2.21), (s * 0.72 + 0.09, 0.98, -2.17), (s * 0.72 - 0.09, 0.98, -2.17)], (0, 0, -1), '#d8402a', (1, 0, 0), mat=NYALA)
        kot(b, 0.2, 0.13, 0.08, s * (W + 0.1), 1.1, 0.95, C)
    kot(b, 1.78, 0.16, 0.14, 0, 0.38, 2.2, 'steel_dark')
    kot(b, 1.78, 0.16, 0.12, 0, 0.38, -2.2, 'steel_dark')
    for z, a in ((2.278, 0), (-2.268, 180)):
        b.push((0, 0.46, z), (0, a, 0))
        segi(b, -0.24, 0.24, -0.055, 0.055, 0, 'black')
        b.push((0, 0, 0.0015))
        b.text('BM 98 MR', 0.065, 'paint_white', mat=CAT)
        b.pop()
        b.pop()
    return m


SEMUA = [
    beringin,
    pohon_hutan('Pohon_Hutan_A', 61, 8.0, [(0.2, 9.4, 0.0, 2.3), (1.9, 8.0, 0.6, 1.8), (-1.7, 7.7, 0.9, 1.9), (0.1, 7.2, -1.9, 1.7)], '#3f5a38', '#6f8a46'),
    pohon_hutan('Pohon_Hutan_B', 62, 11.5, [(0.0, 12.6, 0.2, 2.5), (1.6, 10.9, -0.9, 1.7), (-1.5, 11.2, -0.4, 1.8)], '#36563f', '#5f8050'),
    pohon_hutan('Pohon_Hutan_C', 63, 5.2, [(0.1, 6.0, 0.1, 1.9), (1.3, 4.9, 0.5, 1.4), (-1.2, 5.1, -0.5, 1.5)], '#4a6230', '#8a9a48'),
    bambu, pisang, eceng, tunggul, gapura, halte, warung, bangku, tiang_listrik, panggung, umbul, rumbai('Rumbai', False), rumbai('Lampu_Pesta', True), panjat_pinang, gawang, kerupuk, tiang_bendera,
    rumah_lama_a, rumah_lama_b, ekskavator, patok, papan_proyek, truk_karat, titian, kuda_rel, balok_rel, penahan_rel, bus, mobil_dinas,
]

if __name__ == '__main__':
    jalan(SEMUA)
