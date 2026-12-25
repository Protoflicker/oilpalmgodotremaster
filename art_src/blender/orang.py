"""Everybody who is not the foreman: the night shift of 1998, the bus driver, a mother, two men from the company.

    blender -b --factory-startup --python art_src/blender/orang.py

One skeleton (the foreman's), one file. Skin, shirts, trousers, shoes and heads are separate meshes that all hang
on it; Tokoh.gd keeps the ones a person wears and throws the others away."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403
import mandor as M  # noqa: E402
import perabot as P  # noqa: E402
import rumah as R  # noqa: E402
from mandor import BAHU, DADA, GELANG, HIP, LEHER, LUTUT, PAHA, PGG, SIKU, TUMIT, campur, cos, eul, gerak, pose, putaran, sin, sisi  # noqa: E402

KULIT = {1: ('#a06a48', '#82523a'), 2: ('#8a5a3e', '#6b432f'), 3: ('#b07c58', '#8f5f43')}
HITAM = '#221d26'


# ================================================================ skin
def kulit(b, no, kaki=True):
    a1, a2 = KULIT[no]
    for s, q in ((-1, 'R'), (1, 'L')):
        a, e, g = sisi(BAHU, s), sisi(SIKU, s), sisi(GELANG, s)
        b.bone = None
        b.tube([a.lerp(e, 0.35), e + V(0, 0.03, 0), e - V(0, 0.03, 0), e.lerp(g, 0.6), g], [0.042, 0.039, 0.037, 0.032, 0.025], 7, lambda i, k: a1 if k % 2 else a2, jit=0.03,
               bones=[{'Lengan' + q: 1}, {'Lengan' + q: 0.75, 'Tangan' + q: 0.25}, {'Lengan' + q: 0.25, 'Tangan' + q: 0.75}, {'Tangan' + q: 1}, {'Tangan' + q: 1}])
        b.bone = 'Tangan' + q
        b.push(g, (0, 0, 0))
        b.box((0.032, 0.08, 0.074), (0, -0.043, 0.006), (0, 0, 0), a1, (0, 1, 0), 0.8)
        for k in range(4):
            z = -0.02 + 0.0185 * k
            l = (0.86, 1.0, 1.04, 0.92)[k]
            b.tube([(0, -0.076, z), (-0.004 * s, -0.11 * l, z + 0.004), (-0.022 * s, -0.145 * l, z + 0.006)], [0.012, 0.011, 0.007], 5, a1 if k % 2 else mix(a1, a2, 0.6), up=(0, 0, 1))
        b.tube([(-0.004 * s, -0.03, 0.038), (-0.016 * s, -0.068, 0.062), (-0.022 * s, -0.096, 0.064)], [0.014, 0.012, 0.008], 5, a1)
        b.pop()
        if not kaki:
            continue
        p, l, t = sisi(PAHA, s), sisi(LUTUT, s), sisi(TUMIT, s)
        b.bone = None
        b.tube([l + V(0, 0.06, 0), l - V(0, 0.04, 0), l.lerp(t, 0.45), t], [0.05, 0.048, 0.045, 0.03], 7, lambda i, k: a1 if k % 2 else a2, jit=0.03,
               bones=[{'Paha' + q: 0.7, 'Betis' + q: 0.3}, {'Paha' + q: 0.3, 'Betis' + q: 0.7}, {'Betis' + q: 1}, {'Betis' + q: 1}])
        b.bone = 'Kaki' + q
        b.box((0.072, 0.05, 0.2), (t.x + 0.008 * s, 0.05, 0.045), (0, 5 * s, 0), a2, (0, 0, 1), (0.72, 0.8))
        for k in range(5):
            b.box((0.015, 0.02, 0.034), (t.x + s * (-0.026 + 0.0165 * k), 0.034, 0.153 - 0.008 * k), (0, 5 * s, 0), a1, (0, 0, 1))


# ================================================================ clothes
def atas(b, c1, c2, panjang=False, kerah=True, perut=0.0, garis=None, motif=None, saku=False, nama=False, kancing=True, ramping=0.0):
    sp = [((0, 0.93, 0.02 * perut), 0.152 + 0.03 * perut, {'Pinggul': 1}), ((0, 1.03, 0.035 * perut), 0.146 + 0.05 * perut, {'Pinggul': 0.6, 'Punggung': 0.4}), ((0, 1.16, 0.03 * perut), 0.155 + 0.035 * perut, {'Punggung': 1}),
          ((0, 1.29, 0.01), 0.174 + 0.01 * perut, {'Dada': 1}), ((0, 1.395, 0.02), 0.166, {'Dada': 1}), ((0, 1.448, 0.025), 0.078, {'Dada': 1})]
    # ramping: taken in at the waist and the shoulders, with thinner sleeves
    sp = [(p, w * (1 - ramping * r), t) for (p, w, t), r in zip(sp, (0.0, 0.17, 0.12, 0.09, 0.1, 0.0))]
    tipis = 1 - 0.16 * ramping
    n = 14

    def warna(i, k):
        if garis and i % 2 == 0:
            return garis
        if motif and (i * 3 + k * 5) % 7 in (0, 3):
            return motif
        return shade(mix(c1, c2, 0.7 * (k % 2) + 0.06 * i), b.rng.uniform(0.95, 1.05))
    b.tube([p for p, _, _ in sp], [w for _, w, _ in sp], n, warna, bones=[w for _, _, w in sp], flat=0.68, up=(0, 0, 1), jit=0.02)
    b.bone = 'Dada'
    if kerah:
        for s in (-1, 1):
            b.box((0.075, 0.014, 0.05), (s * 0.042, 1.449, 0.072), (38, s * 24, s * -14), c1, (1, 0, 0))
    else:
        b.tube([(0, 1.44, 0.03), (0, 1.462, 0.034)], [0.07, 0.064], 10, c2, flat=0.8, up=(0, 0, 1))
    if kancing:
        b.box((0.012, 0.32, 0.006), (0, 1.25, 0.121 + 0.02 * perut), (-3, 0, 0), c2)
    if saku:
        b.box((0.075, 0.085, 0.008), (0.075, 1.27, 0.123), (-6, 10, 0), c2)
    if nama:
        b.box((0.078, 0.022, 0.008), (-0.075, 1.325, 0.123), (-6, -10, 0), 'paint_white', (1, 0, 0))
    for s, q in ((-1, 'R'), (1, 'L')):
        a, e, g = sisi(BAHU, s), sisi(SIKU, s), sisi(GELANG, s)
        b.bone = None

        def lengan(i, k):
            if motif and (i + k * 3) % 5 == 0:
                return motif
            return shade(mix(c1, c2, 0.8 * (k % 2)), b.rng.uniform(0.94, 1.06))
        # the first ring sits inside the collar so the shoulder comes out round
        titik, jari = [a + V(-0.065 * s, 0.03, 0), a + V(-0.012 * s, 0.002, 0), a.lerp(e, 0.3), a.lerp(e, 0.72)], [0.026, 0.053 * tipis, 0.057 * tipis, 0.06 * tipis]
        tul = [{'Dada': 0.9, 'Lengan' + q: 0.1}, {'Dada': 0.4, 'Lengan' + q: 0.6}, {'Lengan' + q: 1}, {'Lengan' + q: 1}]
        if panjang:
            titik += [e + V(0, 0.03, 0), e - V(0, 0.03, 0), e.lerp(g, 0.5), e.lerp(g, 0.94)]
            jari += [0.053, 0.05, 0.043, 0.038]
            tul += [{'Lengan' + q: 0.75, 'Tangan' + q: 0.25}, {'Lengan' + q: 0.25, 'Tangan' + q: 0.75}, {'Tangan' + q: 1}, {'Tangan' + q: 1}]
        b.tube(titik, jari, 8, lengan, jit=0.03, bones=tul)


def celana(b, c, pendek=False):
    c2 = shade(c, 0.8)
    b.bone = 'Pinggul'
    b.tube([(0, 0.85, 0), (0, 0.95, 0), (0, 1.02, 0)], [0.13, 0.142, 0.134], 12, lambda i, k: c if k % 2 else c2, flat=0.8, up=(0, 0, 1))
    b.tube([(0, 0.985, 0), (0, 1.02, 0)], [0.144, 0.141], 12, '#3a2c2a', flat=0.8, up=(0, 0, 1))
    b.box((0.045, 0.035, 0.01), (0, 1.002, 0.117), (0, 0, 0), 'kuningan')
    for s, q in ((-1, 'R'), (1, 'L')):
        p, l, t = sisi(PAHA, s), sisi(LUTUT, s), sisi(TUMIT, s)
        b.bone = None
        titik = [p + V(-0.03 * s, 0.10, 0), p + V(-0.004 * s, 0.01, 0), p.lerp(l, 0.45), l + V(0, 0.06, 0)]
        jari = [0.045, 0.087, 0.083, 0.073]
        tul = [{'Pinggul': 1}, {'Pinggul': 0.5, 'Paha' + q: 0.5}, {'Paha' + q: 1}, {'Paha' + q: 0.8, 'Betis' + q: 0.2}]
        if not pendek:
            titik += [l - V(0, 0.05, 0), l.lerp(t, 0.55), t + V(0, -0.02, 0)]
            jari += [0.066, 0.062, 0.066]
            tul += [{'Paha' + q: 0.25, 'Betis' + q: 0.75}, {'Betis' + q: 1}, {'Betis' + q: 1}]
        b.tube(titik, jari, 8, lambda i, k: shade(c if k % 2 else c2, b.rng.uniform(0.95, 1.05)), bones=tul, jit=0.03)


def sepatu(b, c, bot=False, sol='#2a2530'):
    for s, q in ((-1, 'R'), (1, 'L')):
        t = sisi(TUMIT, s)
        x = t.x + 0.008 * s
        b.bone = 'Kaki' + q
        b.box((0.092, 0.024, 0.27), (x, 0.014, 0.045), (0, 5 * s, 0), sol, (0, 0, 1), (0.92, 0.96))
        b.box((0.088, 0.075, 0.24), (x, 0.062, 0.05), (0, 5 * s, 0), c, (0, 0, 1), (0.78, 0.72), 0.012)
        if bot:
            b.bone = 'Betis' + q
            b.tube([t + V(0, -0.02, 0), t + V(0, 0.1, 0), t.lerp(sisi(LUTUT, s), 0.62)], [0.052, 0.056, 0.07], 8, lambda i, k: c if k % 2 else shade(c, 0.82))


def rok(b, c, c2, motif, bawah=0.27, garis=False):
    """The skirt follows both legs like the sarong does. bawah: how far down it goes."""
    rows = [(1.02, 0.135, 0.11), (0.93, 0.155, 0.125), (0.8, 0.17, 0.142), (0.62, 0.18, 0.155), (0.44, 0.192, 0.166), (0.27, 0.206, 0.178), (0.13, 0.212, 0.184)]
    rows = [r for r in rows if r[0] >= bawah - 0.001]
    n, rings = 16, []
    for y, rx, rz in rows:
        ids = []
        for k in range(n):
            a = TAU * k / n
            x, z = math.sin(a) * rx, math.cos(a) * rz
            kiri = smooth(x / 0.13 * 0.5 + 0.5)
            pinggul = smooth((y - 0.68) / 0.24)
            betis = smooth((0.58 - y) / 0.2) * 0.85
            w = {'Pinggul': pinggul}
            for q, s in (('L', kiri), ('R', 1 - kiri)):
                w['Paha' + q] = (1 - pinggul) * s * (1 - betis)
                w['Betis' + q] = (1 - pinggul) * s * betis
            ids.append(b.vert((x * (1 + 0.05 * (k % 2)), y, z), bone={q: v for q, v in w.items() if v > 0.01}))
        rings.append(ids)
    for i in range(len(rows) - 1):
        for k in range(n):
            k2 = (k + 1) % n
            if garis:
                col = motif if i == len(rows) - 2 else (c if k % 2 else c2)
            else:
                col = motif if (i * 5 + k * 3) % 8 == 0 else (c if k % 2 else c2)
            b.face((rings[i + 1][k], rings[i + 1][k2], rings[i][k2], rings[i][k]), shade(col, b.rng.uniform(0.94, 1.06)), UP)


def selendang(b, c, c2, garis):
    """A woven shawl over the left shoulder: down the front, across the back, and hanging at the other hip."""
    b.bone = 'Dada'
    lebar = 0.085
    jalur = [((0.10, 0.98, 0.155), 'Pinggul'), ((0.105, 1.12, 0.158), 'Punggung'), ((0.11, 1.28, 0.148), 'Dada'), ((0.115, 1.405, 0.09), 'Dada'), ((0.115, 1.455, 0.01), 'Dada'),
             ((0.10, 1.40, -0.085), 'Dada'), ((0.05, 1.27, -0.142), 'Dada'), ((-0.02, 1.12, -0.146), 'Punggung'), ((-0.08, 0.97, -0.142), 'Pinggul')]
    rr = []
    for i, (p, t) in enumerate(jalur):
        rr.append([b.vert((p[0] + (u - 0.5) * 2 * lebar * (0.8 if i in (3, 4, 5) else 1.0), p[1] + (0.012 if i == 4 else 0) - 0.02 * abs(u - 0.5), p[2]), bone={t: 1}) for u in (0, 0.22, 0.5, 0.78, 1)])
    for i in range(len(rr) - 1):
        for k in range(4):
            col = garis if k in (0, 3) else (c if (i + k) % 2 else c2)
            q = (rr[i][k], rr[i][k + 1], rr[i + 1][k + 1], rr[i + 1][k])
            b.face(q, col, UP)
            b.face(tuple(reversed(q)), shade(INK.get(col, col), 0.7), UP)
    for k in range(6):                       # the fringe
        x = 0.10 - lebar + 2 * lebar * (k + 0.5) / 6
        b.bone = 'Pinggul'
        b.box((0.012, 0.06, 0.006), (x, 0.952, 0.156), (0, 0, 0), garis if k % 2 else c)


def daster(b, c, c2, motif, bawah=0.27, panjang=False, kain=None, polos=False, ulos=None):
    """A long house dress. kain: (light, dark, pattern) of another cloth below the waist."""
    rok(b, *(kain or (c, c2, c2 if polos else motif)), bawah=bawah)
    atas(b, c, c2, kerah=False, motif=None if polos else motif, kancing=False, panjang=panjang, ramping=0.8)
    if kain:                                 # the hem of the blouse falls over it
        b.bone = 'Pinggul'
        b.tube([(0, 0.9, 0), (0, 0.97, 0), (0, 1.05, 0.005)], [0.176, 0.162, 0.142], 14, lambda i, k: c if k % 2 else c2, flat=0.82, up=(0, 0, 1))
    if ulos:
        selendang(b, *ulos)


# ================================================================ heads
def kepala(b, no=1, lebar=1.0, panjang=1.0, hidung=1.0, rambut='pendek', warna=HITAM, kumis=0, jenggot=False, alis=1.0, topi=None, warna_topi='paint_red', kacamata=False, senyum=0.0, tua=False, handuk=None, bibir=None, kuping=1.0, anting=None, ikat='#a8483c', helai=True):
    k1, k2 = KULIT[no]
    b.bone = 'Kepala'
    b.tube([(0, 1.42, 0.02), (0, 1.53, 0.045)], [0.056, 0.05], 8, k2)
    b.push((0, 1.6, 0.06), (0, 0, 0), (lebar, panjang, 1.0))
    prof = [(-0.112, 0.036, 0.038, 0.046), (-0.088, 0.058, 0.063, 0.028), (-0.045, 0.074, 0.082, 0.012), (0.0, 0.08, 0.092, 0.0), (0.045, 0.081, 0.097, -0.004), (0.095, 0.073, 0.088, -0.01), (0.125, 0.04, 0.05, -0.012)]
    n, rings = 10, []
    for y, rx, rz, dz in prof:
        rings.append([b.vert((math.sin(TAU * k / n) * rx, y, math.cos(TAU * k / n) * rz + dz)) for k in range(n)])
    for i in range(len(prof) - 1):
        for k in range(n):
            q = (k + 1) % n
            samping = abs(math.sin(TAU * (k + 0.5) / n))
            b.face((rings[i][k], rings[i][q], rings[i + 1][q], rings[i + 1][k]), mix(k1, k2, 0.1 + 0.55 * samping), UP)
    b.face(list(reversed(rings[0])), k2)
    b.face(rings[-1], k1)
    for s in (-1, 1):
        def m(q):
            return q if s > 0 else list(reversed(q))
        b.poly(m([(s * 0.015, 0.006, 0.0945), (s * 0.05, 0.005, 0.083), (s * 0.052, 0.03, 0.081), (s * 0.016, 0.032, 0.0955)]), 'paint_white', (1, 0, 0))
        b.poly(m([(s * 0.023, 0.006, 0.0958), (s * 0.04, 0.006, 0.0905), (s * 0.04, 0.03, 0.0905), (s * 0.023, 0.031, 0.0958)]), '#17131c', (1, 0, 0))
        b.box((0.05, 0.007 + 0.007 * alis, 0.018), (s * 0.034, 0.05 if bibir else 0.046, 0.088), (0, s * 14, s * (-5 if bibir else -6 if not senyum else 5)), warna if not tua else mix(warna, 'paint_white', 0.5), (1, 0, 0))
        b.box((0.014 * (1 if kuping < 1.2 else 1.5), 0.048 * kuping, 0.03 * kuping), (s * (0.082 + 0.012 * (kuping - 1)), 0.004 * (kuping - 1), -0.005), (0, s * (14 + 30 * (kuping - 1)), 0), k1, taper=1.2)
        if bibir:                            # lashes
            b.box((0.044, 0.005, 0.008), (s * 0.035, 0.034, 0.0925), (0, s * 14, s * 4), '#17131c', (1, 0, 0))
        if anting:
            b.blob(0.0085, (s * 0.086, -0.034, 0.002), 0, anting, jit=0)
        if tua:
            b.poly(m([(s * 0.024, -0.03, 0.0935), (s * 0.03, -0.032, 0.091), (s * 0.047, -0.072, 0.068), (s * 0.043, -0.074, 0.071)]), shade(k2, 0.7), UP)
        if kumis:
            b.tube([(s * 0.002, -0.04, 0.105), (s * 0.026, -0.045, 0.1), (s * (0.036 + 0.012 * kumis), -0.056, 0.086)], [0.006 + 0.006 * kumis, 0.006 + 0.004 * kumis, 0.003], 5, warna if not tua else mix(warna, 'paint_white', 0.5), up=(0, 1, 0))
        if kacamata:
            b.tube([(s * 0.012, 0.04, 0.103), (s * 0.055, 0.038, 0.09)], 0.0035, 4, '#17131c')
            b.tube([(s * 0.014, -0.004, 0.103), (s * 0.052, -0.004, 0.09)], 0.0028, 4, '#17131c')
            b.tube([(s * 0.012, 0.04, 0.103), (s * 0.014, -0.004, 0.103)], 0.0028, 4, '#17131c')
            b.tube([(s * 0.055, 0.038, 0.09), (s * 0.052, -0.004, 0.09)], 0.0028, 4, '#17131c')
            b.tube([(s * 0.055, 0.036, 0.09), (s * 0.084, 0.03, 0.0)], 0.003, 4, '#17131c')
    h = hidung
    b.poly([(-0.011, 0.03, 0.095), (-0.018 * h, -0.022, 0.098), (0, -0.02, 0.098 + 0.024 * h), (0, 0.028, 0.104)], mix(k1, k2, 0.3), UP)
    b.poly([(0.011, 0.03, 0.095), (0, 0.028, 0.104), (0, -0.02, 0.098 + 0.024 * h), (0.018 * h, -0.022, 0.098)], shade(k1, 1.1), UP)
    b.poly([(-0.018 * h, -0.022, 0.098), (0.018 * h, -0.022, 0.098), (0, -0.02, 0.098 + 0.024 * h)], k2)
    lm = 0.024 + 0.008 * senyum
    if bibir:
        b.poly([(-lm, -0.063 + 0.006 * senyum, 0.0955 - 0.004 * senyum), (0, -0.073 - 0.004 * senyum, 0.1005), (lm, -0.063 + 0.006 * senyum, 0.0955 - 0.004 * senyum), (0, -0.0585, 0.1012)], bibir)
    else:
        b.poly([(-lm, -0.064 + 0.006 * senyum, 0.0945 - 0.004 * senyum), (0, -0.069 - 0.004 * senyum, 0.1), (lm, -0.064 + 0.006 * senyum, 0.0945 - 0.004 * senyum), (0, -0.06, 0.1005)], shade(k2, 0.5) if senyum < 0.8 else 'paint_white', (1, 0, 0))
    if jenggot:
        b.tube([(0, -0.092, 0.092), (0, -0.13, 0.08)], [0.026, 0.006], 6, warna if not tua else mix(warna, 'paint_white', 0.5))
    # hair
    gelap = shade(warna, 0.8)

    def tempurung(y0, tebal, belakang=0.0, sampai=0.135):
        """A shell over the skull from y0 up, lower at the back."""
        rr = []
        for i, u in enumerate((0.0, 0.35, 0.7, 1.0)):
            ids = []
            for k in range(12):
                a = TAU * k / 12
                blk = max(0.0, -math.cos(a))
                y = lerp(y0 - belakang * blk + 0.03 * max(0.0, math.cos(a)), sampai, u)
                r = (0.084 + tebal, 0.099 + tebal, 0.076 + tebal, 0.03)[i] if i else 0.083 + tebal
                rz = (0.098 + tebal, 0.104 + tebal, 0.088 + tebal, 0.04)[i]
                ids.append(b.vert((math.sin(a) * r, y, math.cos(a) * rz - 0.008)))
            rr.append(ids)
        for i in range(3):
            for k in range(12):
                q = (k + 1) % 12
                b.face((rr[i][k], rr[i][q], rr[i + 1][q], rr[i + 1][k]), warna if (k + i) % 2 else gelap, UP)
        b.face(rr[-1], warna)
    if rambut == 'pendek':
        tempurung(0.055, 0.003, 0.07)
    elif rambut == 'cepak':
        tempurung(0.068, -0.001, 0.06, 0.13)
    elif rambut == 'belah':
        tempurung(0.05, 0.006, 0.085, 0.142)
        for i in range(5):
            b.box((0.026, 0.02, 0.06), (-0.052 + 0.024 * i, 0.098 - 0.004 * i, 0.07 - 0.004 * i), (28, -34, 8 - 6 * i), warna if i % 2 else gelap, (0, 0, 1), (0.5, 0.6))
    elif rambut == 'ikal':
        for i in range(26):
            a, y = TAU * i * 0.382, 0.05 + 0.09 * (i / 26)
            r = 0.092 * math.cos((y - 0.05) * 9.5) + 0.008
            if math.cos(a) > 0.4 and y < 0.09:
                y += 0.045
            b.blob(0.026, (math.sin(a) * r * 0.9, y, math.cos(a) * r - 0.01), 0, warna if i % 2 else gelap, jit=0.2)
        b.blob(0.05, (0, 0.12, -0.01), 0, warna, (1.3, 0.6, 1.4), 0.1)
    elif rambut == 'botak':
        for s in (-1, 1):
            b.box((0.014, 0.05, 0.09), (s * 0.08, 0.035, -0.04), (0, s * -8, 0), warna if not tua else mix(warna, 'paint_white', 0.5))
        b.box((0.13, 0.06, 0.02), (0, 0.03, -0.098), (0, 0, 0), warna if not tua else mix(warna, 'paint_white', 0.5))
    elif rambut == 'gondrong':
        tempurung(0.045, 0.007, 0.16, 0.14)
        for s in (-1, 1):
            b.box((0.02, 0.14, 0.06), (s * 0.085, -0.02, -0.035), (0, s * -10, s * 4), gelap, (0, 1, 0), (1.0, 0.8))
    elif rambut == 'sanggul':
        # combed back from a parting over the ears, with the bun high enough to show from the front
        tempurung(0.066, 0.005, 0.085, 0.138)
        b.blob(0.052, (0, 0.088, -0.112), 1, gelap, (1.15, 1.0, 0.85), 0.05)
        for s in (-1, 1):
            b.tube([(s * 0.006, 0.128, 0.06), (s * 0.05, 0.097, 0.08), (s * 0.082, 0.05, 0.05), (s * 0.094, 0.018, 0.0), (s * 0.082, 0.02, -0.055)],
                   [0.012, 0.02, 0.02, 0.019, 0.012], 5, lambda i, k: warna if (i + k) % 2 else gelap)
    elif rambut in ('kuncir', 'kuncir2', 'panjang', 'bob'):
        # drawn back from a parting, with a strand on both sides of the face
        tempurung(0.066, 0.006, 0.12 if rambut in ('panjang', 'bob') else 0.075, 0.141)
        bawah = {'kuncir': -0.028, 'kuncir2': 0.0, 'panjang': -0.17, 'bob': -0.085}[rambut]
        if not helai:                        # a short fringe, the ears stay free
            for i in range(6):
                b.box((0.028, 0.034, 0.016), (-0.055 + 0.022 * i, 0.081 - 0.004 * (i % 2), 0.092 - 0.012 * abs(i - 2.5)), (-14, (i - 2.5) * 12, (i - 2.5) * 3), warna if i % 2 else gelap)
        for s in (-1, 1) if helai else ():
            b.tube([(s * 0.008, 0.128, 0.062), (s * 0.05, 0.094, 0.083), (s * 0.081, 0.04, 0.062), (s * 0.09, lerp(0.04, bawah, 0.55), 0.045), (s * 0.088, bawah, 0.044)],
                   [0.012, 0.021, 0.021, 0.018, 0.006], 5, lambda i, k: warna if (i + k) % 2 else gelap)
        if rambut in ('panjang', 'bob'):
            for i in range(7):
                a = math.radians(-105 + 35 * i)
                x, z = math.sin(a) * 0.09, -math.cos(a) * 0.1
                b.tube([(x, 0.05, z - 0.004), (x * 1.08, lerp(0.05, bawah, 0.5), z * 1.1 - 0.006), (x * (1.0 if rambut == 'panjang' else 0.92), bawah - 0.02 * (i % 2), z * (1.02 if rambut == 'panjang' else 0.94))],
                       [0.026, 0.03, 0.012], 5, lambda j, k: warna if (i + k) % 2 else gelap)
        elif rambut == 'kuncir':
            b.blob(0.02, (0, 0.062, -0.122), 0, ikat, (1.2, 1.0, 0.9), 0.05)
            b.tube([(0, 0.066, -0.115), (0, 0.075, -0.162), (0.004, 0.0, -0.198), (0.0, -0.1, -0.186), (0.006, -0.185, -0.158)], [0.02, 0.034, 0.036, 0.028, 0.008], 6, lambda i, k: warna if (i + k) % 2 else gelap)
        else:
            for s in (-1, 1):
                b.blob(0.015, (s * 0.094, 0.045, -0.034), 0, ikat, jit=0.05)
                b.tube([(s * 0.09, 0.046, -0.034), (s * 0.122, 0.04, -0.032), (s * 0.137, -0.03, -0.022), (s * 0.128, -0.11, -0.012)], [0.012, 0.024, 0.025, 0.007], 6, lambda i, k: warna if (i + k) % 2 else gelap)
    elif rambut == 'kepang':
        tempurung(0.05, 0.006, 0.12, 0.138)
        b.tube([(0, 0.02, -0.105), (0.01, -0.09, -0.12), (0.0, -0.2, -0.1), (0.012, -0.27, -0.09)], [0.03, 0.026, 0.02, 0.008], 6, lambda i, k: warna if (i + k) % 2 else gelap)
    b.pop()
    # head wear
    b.push((0, 1.6, 0.06))
    if topi == 'peci':
        b.tube([(0, 0.055, -0.012), (0, 0.158, -0.016)], [0.1 * lebar, 0.09 * lebar], 12, lambda i, k: '#1a1720' if k % 2 else '#262130', flat=1.0, up=(0, 0, 1))
    elif topi == 'topi':
        b.tube([(0, 0.052, -0.01), (0, 0.1, -0.012), (0, 0.142, -0.014)], [0.103 * lebar, 0.1 * lebar, 0.055], 10, lambda i, k: warna_topi if k % 2 else shade(INK.get(warna_topi, warna_topi), 0.82), up=(0, 0, 1))
        b.box((0.13, 0.012, 0.09), (0, 0.06, 0.13), (10, 0, 0), shade(INK.get(warna_topi, warna_topi), 0.7), (0, 0, 1), (0.8, 1.0))
    elif topi == 'helm':
        b.push((0, 0.035, -0.012), (-3, 0, 0), 0.98)
        P.helm_bentuk(b, warna_topi)
        b.pop()
    elif topi == 'jilbab':
        c = INK.get(warna_topi, warna_topi)
        rr = []
        for y, rx, rz, dz, buka in ((0.135, 0.05, 0.055, -0.012, 0.0), (0.1, 0.092, 0.104, -0.012, 0.0), (0.03, 0.103, 0.115, -0.02, 0.62), (-0.05, 0.1, 0.112, -0.02, 0.6), (-0.115, 0.105, 0.115, -0.012, 0.0), (-0.21, 0.17, 0.135, -0.03, 0.0), (-0.32, 0.2, 0.155, -0.035, 0.0)):
            ids = []
            for k in range(14):
                a = TAU * (k + 0.5) / 14
                z = math.cos(a) * rz + dz
                x = math.sin(a) * rx
                if buka and math.cos(a) > buka:
                    x = math.copysign(rx * 0.72, x)
                    z = 0.07
                ids.append(b.vert((x, y, z), bone={'Kepala': 1} if y > -0.1 else {'Dada': 1} if y < -0.2 else {'Kepala': 0.5, 'Dada': 0.5}))
            rr.append((ids, buka))
        for i in range(len(rr) - 1):
            for k in range(14):
                q = (k + 1) % 14
                if i == 2 and k in (13, 0, 12, 1):
                    continue
                b.face((rr[i + 1][0][k], rr[i + 1][0][q], rr[i][0][q], rr[i][0][k]), shade(c, 0.86 + 0.2 * (k % 2)), UP)
        b.face(list(rr[0][0]), c)
    if handuk:
        b.bone = 'Dada'
        for s in (-1, 1):
            b.tube([(0, -0.14, -0.075), (s * 0.075, -0.15, -0.02), (s * 0.075, -0.17, 0.07), (s * 0.06, -0.36, 0.085)], [0.024, 0.026, 0.026, 0.03], 5, lambda i, k: handuk if (i + k) % 2 else 'paint_white', flat=0.5, up=(0, 1, 0))
    b.pop()


# name -> what its head looks like
KEPALA = {
    'Sarman': dict(no=1, rambut='belah', kumis=1, senyum=1.0),
    'Dulah': dict(no=2, lebar=1.08, rambut='cepak', kumis=2, topi='topi', warna_topi='paint_blue'),
    'Ngatijo': dict(no=2, rambut='botak', tua=True, kumis=1, senyum=0.6, handuk='#c9a24a'),
    'Parlin': dict(no=1, lebar=1.05, rambut='ikal', alis=1.8),
    'Bakri': dict(no=1, panjang=1.05, rambut='cepak', jenggot=True, topi='peci'),
    'Tumino': dict(no=2, lebar=0.93, panjang=1.04, rambut='botak', tua=True, topi='peci', alis=1.4),
    'Usman': dict(no=2, lebar=1.04, rambut='cepak', kumis=1, hidung=1.2),
    'Marsan': dict(no=3, rambut='gondrong', senyum=0.7),
    'Giran': dict(no=1, lebar=0.96, rambut='gondrong', warna='#5a5258', tua=True, kacamata=True),
    'Rusli': dict(no=2, rambut='cepak', kumis=2, topi='topi', warna_topi='#2f4a3c'),
    'Paimin': dict(no=3, rambut='pendek', senyum=1.0),
    'Hotman': dict(no=1, lebar=1.1, rambut='ikal', kumis=1, alis=1.6, senyum=0.6),
    'Jumadi': dict(no=3, rambut='belah', alis=0.8, senyum=0.5),
    'Sahrul': dict(no=2, lebar=0.94, panjang=0.95, rambut='pendek', alis=0.7, hidung=0.8, topi='topi', warna_topi='paint_red'),
    'Yanto': dict(no=1, rambut='pendek', kumis=1),
    'Yanto_Tua': dict(no=1, lebar=1.05, rambut='cepak', warna='#4a4248', kumis=1, tua=True, topi='topi', warna_topi='#6a3a34'),
    'Gunadi': dict(no=3, lebar=1.1, rambut='belah', warna='#3a3438', tua=True, kacamata=True),
    'Rendi': dict(no=3, rambut='cepak', alis=1.2),
    'Ibu': dict(no=1, lebar=0.93, panjang=0.96, rambut='sanggul', alis=0.5, hidung=0.8, senyum=0.4),
    'Ibu_Tua': dict(no=1, lebar=0.95, panjang=0.96, rambut='tidak', alis=0.4, hidung=0.8, tua=True, topi='jilbab', warna_topi='#5f7d78'),
    'Ratna': dict(no=3, lebar=0.94, panjang=0.96, rambut='kuncir', alis=0.6, hidung=0.85, senyum=0.5, bibir='#a8574a', anting='kuningan', ikat='#c8a03c'),
    # 17 August 2009: the families
    'Sri': dict(no=2, lebar=1.04, panjang=0.96, rambut='sanggul', warna='#6a6068', alis=0.6, hidung=0.95, tua=True, senyum=0.3, bibir='#7c4238', anting='kuningan'),
    'Rohim': dict(no=2, lebar=1.05, rambut='cepak', kumis=1, alis=1.5),
    'Rahmat': dict(no=2, lebar=0.98, panjang=0.97, rambut='belah', alis=0.9, senyum=0.5),
    'Opung': dict(no=1, lebar=0.95, panjang=0.92, rambut='sanggul', warna='#cfc8c4', alis=0.8, tua=True, bibir='#7a3a34', anting='kuningan'),
    'Aisyah': dict(no=1, lebar=0.93, panjang=0.97, rambut='tidak', alis=0.6, hidung=0.85, senyum=0.4, topi='jilbab', warna_topi='#cf9c94', bibir='#a35a50'),
    'Agus': dict(no=2, lebar=0.92, panjang=1.04, rambut='pendek', alis=0.8, kacamata=True),
    'Halimah': dict(no=2, lebar=0.98, panjang=0.97, rambut='tidak', alis=0.5, tua=True, senyum=0.4, topi='jilbab', warna_topi='#d8cba8', bibir='#84483e'),
    'Giarto': dict(no=2, lebar=1.0, panjang=0.98, rambut='gondrong', alis=1.0, senyum=0.6),
    'Bapak_Marsan': dict(no=3, lebar=1.05, rambut='botak', warna='#8a8088', tua=True, kumis=2, senyum=1.0, topi='topi', warna_topi='#4d6a58'),
    'Lastri': dict(no=1, lebar=0.98, panjang=0.96, rambut='bob', warna='#6e6166', alis=0.5, hidung=0.9, tua=True, kacamata=True, bibir='#8a4a40'),
    'Nur': dict(no=2, lebar=0.95, panjang=0.96, rambut='tidak', alis=0.6, hidung=0.9, topi='jilbab', warna_topi='#44567a', bibir='#8f4c40'),
    'Kembar': dict(no=2, lebar=1.13, panjang=1.08, rambut='cepak', alis=0.6, hidung=0.75, senyum=0.8, kuping=1.15),
    'Sari': dict(no=3, lebar=1.06, panjang=1.04, rambut='kuncir2', alis=0.5, hidung=0.75, senyum=0.4, bibir='#a8604e', ikat='#c8a03c'),
    'Tio': dict(no=1, lebar=0.95, panjang=0.98, rambut='panjang', alis=0.9, hidung=0.9, senyum=0.7, bibir='#9a3f3a', anting='paint_red'),
    'Mak_Ijah': dict(no=3, lebar=0.94, panjang=0.93, rambut='tidak', alis=0.4, tua=True, senyum=0.7, topi='jilbab', warna_topi='#cfc4b4', bibir='#8a5048'),
    'Bagus': dict(no=1, lebar=1.14, panjang=1.08, rambut='pendek', alis=0.6, hidung=0.75, senyum=1.0),
    'Endang': dict(no=1, lebar=0.95, panjang=0.98, rambut='bob', alis=0.6, hidung=0.9, bibir='#93483e', anting='kuningan', kuping=1.35),
    'Dewi': dict(no=1, lebar=1.12, panjang=1.06, rambut='kuncir', alis=0.5, hidung=0.7, senyum=0.5, bibir='#a8604e', kuping=1.8, ikat='paint_red', helai=False),
}


# ================================================================ moving
def semua_gerak():
    g, asli = {}, M.semua_gerak()
    for nama in ('Duduk', 'Makan', 'Duduk_Tangga'):
        g[nama] = asli[nama]
    DUDUK = M.DUDUK

    def langkah(p, panjang, angkat, diam):
        p = p % 1.0
        if p < diam:
            u = p / diam
            return (0.08 + 0.05 * max(0, u - 0.75) / 0.25, lerp(panjang / 2, -panjang / 2, u), 22 * max(0, u - 0.7) / 0.3 - 10 * max(0, 0.12 - u) / 0.12)
        u = (p - diam) / (1 - diam)
        return (0.13 * (1 - u) ** 2 + 0.08 * (1 - (1 - u) ** 2) + angkat * math.sin(math.pi * u), lerp(-panjang / 2, panjang / 2, smooth(u)), lerp(22, -10, u))

    def jalan_dengan(tangan):
        def f(p):
            yl, zl, al = langkah(p, 0.66, 0.05, 0.6)
            yr, zr, ar = langkah(p + 0.5, 0.66, 0.05, 0.6)
            return pose((0.02 * sin(p, 1, 0.05), -0.03 + 0.014 * cos(p, 2, 0.1), 0), (1, -8 * cos(p), 2.5 * sin(p)), (3, 6 * cos(p), 0), (3, 6 * cos(p), -2 * sin(p)), (-4 + 1.5 * cos(p, 2), -5 * cos(p), 0),
                        kL=(0.09, yl, zl - 0.03), kR=(-0.09, yr, zr - 0.03), jL=(al, 5, 0), jR=(ar, -5, 0), **tangan(p))
        return f
    ayun = lambda p: dict(aL=((4 + 22 * cos(p), 0, 6), (-14 + 6 * cos(p), 0, 0)), aR=((4 - 22 * cos(p), 0, -6), (-14 - 6 * cos(p), 0, 0)))
    g['Jalan'] = putaran(36, 3, jalan_dengan(ayun))
    g['Jalan_Senter'] = putaran(36, 3, jalan_dengan(lambda p: dict(tL=(0.2 + 0.05 * sin(p), 1.08 + 0.01 * cos(p, 2), 0.36), aR=((4 - 22 * cos(p), 0, -6), (-14 - 6 * cos(p), 0, 0)), sL=(1, -0.6, -0.3), lentera=(-88, 0, 0))))
    g['Jalan_Angkut'] = putaran(36, 3, jalan_dengan(lambda p: dict(tL=(0.17, 1.0 + 0.012 * cos(p, 2), 0.36), tR=(-0.17, 1.0 + 0.012 * cos(p, 2), 0.36), sL=(1, -0.6, -0.4), sR=(-1, -0.6, -0.4))))

    def lari_dengan(tangan):
        def f(p):
            yl, zl, al = langkah(p, 1.0, 0.2, 0.36)
            yr, zr, ar = langkah(p + 0.5, 1.0, 0.2, 0.36)
            return pose((0, -0.07 + 0.045 * cos(p, 2, 0.55), 0.02), (11, -9 * cos(p), 2 * sin(p)), (7, 6 * cos(p), 0), (6, 9 * cos(p), 0), (-18 + 3 * cos(p, 2), -7 * cos(p), 0),
                        kL=(0.09, yl, zl - 0.12), kR=(-0.09, yr, zr - 0.12), jL=(al * 1.5, 3, 0), jR=(ar * 1.5, -3, 0), **tangan(p))
        return f
    g['Lari'] = putaran(18, 1, lari_dengan(lambda p: dict(aL=((6 + 44 * cos(p), 0, 9), (-78, 0, 0)), aR=((6 - 44 * cos(p), 0, -9), (-78, 0, 0)))))
    g['Lari_Senter'] = putaran(18, 1, lari_dengan(lambda p: dict(tL=(0.22 + 0.06 * sin(p), 1.12 + 0.05 * cos(p, 2), 0.4), aR=((6 - 44 * cos(p), 0, -9), (-78, 0, 0)), sL=(1, -0.6, -0.3), lentera=(-84, 0, 0))))

    def diam(p):
        return pose((0.018 * sin(p), -0.01 + 0.004 * sin(p, 2), 0), (0, 0, 1.6 * sin(p)), (3, 0, 0), (3 + 1.2 * sin(p, 2), 0, -1.6 * sin(p)), (-4 + 2 * sin(p, 1, 0.4), 7 * sin(p, 1, 0.2), 0), aL=((3, 0, 7), (-14, 0, 0)), aR=((2, 0, -7), (-12, 0, 0)))
    g['Diam'] = putaran(120, 6, diam)

    def pinggang(p):
        return pose((0.03, -0.015, 0), (0, 6, -3), (2, 0, 2), (2 + 1.2 * sin(p, 2), 0, 1), (-4, -10 + 6 * sin(p), 0), tL=(0.2, 1.02, 0.06), sL=(1, 0.05, -0.5), aR=((2, 0, -8), (-10, 0, 0)), kL=(0.13, 0.08, 0.08), kR=(-0.09, 0.08, -0.03), jL=(0, 14, 0))
    g['Berdiri'] = putaran(120, 6, pinggang)

    def bicara(p):
        k = 0.5 + 0.5 * sin(p, 3)
        return pose((0.012 * sin(p), -0.012, 0), (0, 4 * sin(p), 0), (3, 0, 0), (4, 3 * sin(p, 2), 0), (-3 + 4 * sin(p, 4), 6 * sin(p), 2 * sin(p, 3)), tR=V(-0.22, 1.05, 0.26).lerp(V(-0.12, 1.24, 0.34), k), aL=((3, 0, 7), (-16, 0, 0)), sR=(-1, -0.7, -0.2))
    g['Bicara'] = putaran(120, 4, bicara)

    def tepuk(p):
        k = max(0, sin(p, 4)) ** 0.6
        return pose((0.015 * sin(p, 2), -0.012, 0), (0, 0, 2 * sin(p, 2)), (3, 0, 0), (3, 0, 0), (-6, 5 * sin(p), 3 * sin(p, 2)), tL=(0.02 + 0.13 * k, 1.2, 0.32), tR=(-0.02 - 0.13 * k, 1.2, 0.32), sL=(1, -0.5, -0.2), sR=(-1, -0.5, -0.2))
    g['Tepuk'] = putaran(48, 2, tepuk)

    def joget(p):
        a, c = sin(p), cos(p, 2)
        return pose((0.07 * a, -0.06 + 0.02 * c, 0), (0, 12 * a, 6 * a), (4, -8 * a, -5 * a), (2, -6 * a, -4 * a), (-6, 8 * a, 5 * a), tL=(0.3, 1.18 + 0.12 * sin(p, 1, 0.25), 0.22), tR=(-0.3, 1.18 - 0.12 * sin(p, 1, 0.25), 0.22), sL=(1, -0.6, -0.1), sR=(-1, -0.6, -0.1),
                    kL=(0.13, 0.08 + 0.05 * max(0, -a), 0.06), kR=(-0.13, 0.08 + 0.05 * max(0, a), 0.02), jL=(0, 14, 0), jR=(0, -14, 0))
    g['Joget'] = putaran(48, 2, joget)

    def nyanyi(p):
        return pose((0.04 * sin(p), -0.02, 0), (0, 6 * sin(p), 3 * sin(p)), (0, 0, 0), (-3, 0, -2 * sin(p)), (-10 + 5 * sin(p, 2), 8 * sin(p), 3 * sin(p)), tL=(0.04, 1.43, 0.24), tR=(-0.32, 1.12 + 0.14 * sin(p, 1, 0.2), 0.24), sL=(1, -0.8, 0), sR=(-1, -0.6, 0), lentera=(-150, 0, 0))
    g['Nyanyi'] = putaran(96, 4, nyanyi)

    def gitar(p):
        return pose(**DUDUK, pinggul=(-2, 0, 0), punggung=(6, 0, 0), dada=(8, -6, 0), kep=(8 + 3 * sin(p, 2), 10, 4 * sin(p)), tL=(0.36, 1.12 + 0.03 * sin(p, 2), 0.24), tR=(-0.1, 0.9 + 0.05 * sin(p, 8), 0.24), sL=(1, -0.6, -0.2), sR=(-1, 0.1, -0.2))
    g['Gitar'] = putaran(96, 2, gitar)

    def sila(p):
        return pose((0, -0.80, 0), (-6, 0, 0), (8, 0, 0), (7 + sin(p, 2), 0, 0), (-6, 9 * sin(p), 0), tL=(0.24, 0.34, 0.26), tR=(-0.24, 0.34, 0.26), kL=(-0.16, 0.08, 0.26), kR=(0.16, 0.08, 0.36), lL=(1, 0.35, 0.3), lR=(-1, 0.35, 0.3), jL=(0, -50, -40), jR=(0, 50, 40))
    g['Sila'] = putaran(120, 6, sila)

    def dorong(p):
        yl, zl, al = langkah(p, 0.5, 0.05, 0.62)
        yr, zr, ar = langkah(p + 0.5, 0.5, 0.05, 0.62)
        return pose((0, -0.14 + 0.012 * cos(p, 2), -0.12), (26, -3 * cos(p), 0), (6, 3 * cos(p), 0), (4, 0, 0), (-22, 0, 0), tL=(0.2, 1.12, 0.52), tR=(-0.2, 1.12, 0.52), kL=(0.1, yl, zl - 0.36), kR=(-0.1, yr, zr - 0.36), jL=(al + 8, 4, 0), jR=(ar + 8, -4, 0), sL=(1, -0.3, 0), sR=(-1, -0.3, 0))
    g['Dorong'] = putaran(40, 2, dorong)

    def skop(p):
        k = campur([(0, 0), (0.3, 0), (0.55, 1), (0.7, 1), (1, 0)], p)
        t = campur([(0, 0), (0.2, 1), (0.45, 1), (0.6, 0), (1, 0)], p)
        return pose((0, -0.08 - 0.12 * t, 0), (6 + 24 * t, -14 + 40 * k, 0), (8 + 10 * t, 6 * k, 0), (8, 6 * k, 0), (-4, -10 * k, 0), tL=V(0.06, 0.62, 0.52).lerp(V(0.22, 1.12, 0.5), k), tR=V(-0.2, 0.86, 0.2).lerp(V(-0.12, 1.14, 0.14), k), kL=(0.14, 0.08, 0.2), kR=(-0.14, 0.08, -0.14), jL=(0, 12, 0), jR=(0, -20, 0))
    g['Skop'] = putaran(60, 2, skop)

    def jongkok(p):
        return pose((0, -0.42, -0.04), (4, 0, 0), (8, 0, 0), (6 + sin(p, 2), 0, 0), (-6, 4 * sin(p), 0), tL=(0.2, 0.86, 0.42), tR=(-0.2, 0.86 + 0.02 * sin(p), 0.42), kL=(0.13, 0.08, 0.24), kR=(-0.1, 0.13, -0.24), lL=(0.2, 0.2, 1), lR=(-0.1, 0.0, 1), jR=(46, 0, 0), sL=(1, -0.5, 0), sR=(-1, -0.5, 0))
    g['Jongkok'] = putaran(90, 6, jongkok)

    def lambai(p):
        return pose((0.01, -0.01, 0), (0, 0, -1), (2, 0, 0), (2, 0, 0), (-6, 4 * sin(p), 0), tR=(-0.38 + 0.1 * sin(p, 3), 1.78, 0.12), aL=((3, 0, 7), (-12, 0, 0)), sR=(-1, -0.2, -0.2))
    g['Lambai'] = putaran(60, 2, lambai)

    def kiper(p):
        a = sin(p)
        return pose((0.1 * a, -0.2 + 0.02 * cos(p, 2), 0), (14, 0, 0), (8, 0, 0), (4, 0, 0), (-22, 0, 0), tL=(0.42, 0.95, 0.36), tR=(-0.42, 0.95, 0.36), sL=(1, -0.4, -0.4), sR=(-1, -0.4, -0.4), kL=(0.24, 0.08 + 0.05 * max(0, a), 0.02), kR=(-0.24, 0.08 + 0.05 * max(0, -a), 0.02), jL=(0, 20, 0), jR=(0, -20, 0))
    g['Kiper'] = putaran(40, 2, kiper)

    def cari(p):
        y = campur([(0, 0), (0.1, 0), (0.25, 46), (0.42, 40), (0.6, -44), (0.8, -48), (1, 0)], p)
        return pose((0, -0.03, 0), (0, y * 0.12, 0), (5, y * 0.2, 0), (4, y * 0.28, 0), (-8, y * 0.5, 0), tL=eul((0, y * 0.7, 0)) @ V(0.16, 1.12, 0.38), aR=((3, 0, -7), (-14, 0, 0)), kL=(0.13, 0.08, 0.08), kR=(-0.12, 0.08, -0.08), jL=(0, 12, 0), jR=(0, -14, 0), sL=(1, -0.6, -0.3), lentera=(-88, 0, 0))
    g['Cari'] = putaran(120, 4, cari)

    def nyetir(p):
        return pose(**DUDUK, pinggul=(-8, 0, 0), punggung=(4, 0, 0), dada=(6, 0, 0), kep=(-2, 3 * sin(p), 0), tL=(0.16, 1.04, 0.44 + 0.012 * sin(p, 3)), tR=(-0.16, 1.04, 0.44 - 0.012 * sin(p, 3)), sL=(1, -0.8, 0), sR=(-1, -0.8, 0))
    g['Nyetir'] = putaran(90, 5, nyetir)

    def telepon(p):
        return pose((0.01 * sin(p), -0.012, 0), (0, 3 * sin(p), 0), (4, 0, 0), (6, 0, 0), (2 + 2 * sin(p, 3), -8, -8), tR=(-0.115, 1.6, 0.09), tL=(0.16, 1.12, 0.3), sR=(-1, -0.8, 0), sL=(1, -0.7, -0.2))
    g['Telepon'] = putaran(120, 6, telepon)
    return g


# ================================================================ export
def orang(out):
    reset()
    semua = []

    def baru(mesh, benih, fn, *a, **k):
        b = R.Ukir(mesh, benih)
        fn(b, *a, **k)
        semua.append(b)
    for no in KULIT:
        baru('Kulit_%d' % no, 10 + no, kulit, no)
    baru('Atas_Merah', 21, atas, '#a8483c', '#8d3a33', kerah=False, kancing=False)
    baru('Atas_Putih', 22, atas, '#d8d0bd', '#bdb4a2', kerah=False, kancing=False)
    baru('Atas_Biru', 23, atas, '#44627a', '#364f66', kerah=False, kancing=False, garis='#c8bfa8')
    baru('Atas_Hijau', 24, atas, '#54705a', '#435a49', kerah=False, kancing=False)
    baru('Atas_Kerja', 25, atas, '#a08a62', '#87744f', saku=True, nama=True)
    baru('Atas_Batik', 26, atas, '#6b3f34', '#583229', motif='#c89a4e')
    baru('Atas_Batik2', 27, atas, '#2f4a58', '#263d4a', motif='#c8b27c')
    baru('Atas_Kemeja', 28, atas, '#d9d3c4', '#c2bbab', saku=True)
    baru('Atas_Safari', 29, atas, '#6f7466', '#5b6054', perut=1.0, saku=True)
    baru('Atas_Jaket', 30, atas, '#3a3f4e', '#2e3240', panjang=True)
    baru('Atas_Supir', 31, atas, '#5f7486', '#4c5f70', perut=0.4, saku=True)
    baru('Atas_Blus', 34, atas, '#c26a4e', '#a95940', kerah=False, kancing=False, ramping=1.0)
    baru('Atas_Blus2', 35, atas, '#c09a48', '#a8853c', kerah=False, kancing=False, ramping=1.0)
    baru('Atas_Blus3', 36, atas, '#8fa3b0', '#7a8e9b', saku=False, ramping=0.9)
    baru('Atas_Blus4', 37, atas, '#a8483c', '#8d3a33', kerah=False, kancing=False, ramping=1.0, motif='#d8b06a')
    baru('Atas_Kotak', 38, atas, '#8c4438', '#5a3436', saku=True, motif='#2e2a3a', panjang=True)
    baru('Atas_Lurik', 39, atas, '#5b5148', '#4b423c', garis='#83745f')
    baru('Badan_Kebaya', 71, daster, '#5a6f4a', '#4b5e3e', '#5a6f4a', polos=True, panjang=True, bawah=0.13, kain=('#6e4a34', '#573a2a', '#c9a679'))
    baru('Badan_Kebaya2', 72, daster, '#7a6480', '#67546c', '#7a6480', polos=True, panjang=True, bawah=0.13, kain=('#4e4656', '#3f3947', '#b59a78'))
    baru('Badan_Kebaya3', 73, daster, '#3a3440', '#2e2934', '#3a3440', polos=True, panjang=True, bawah=0.13, kain=('#4a2f33', '#3b262a', '#a88a5e'), ulos=('#8c3434', '#742b2e', '#e2d8c4'))
    baru('Badan_Gamis', 74, daster, '#3f6a6d', '#35595c', '#3f6a6d', polos=True, panjang=True, bawah=0.13)
    baru('Badan_Gamis2', 75, daster, '#a86a72', '#935b63', '#a86a72', polos=True, panjang=True, bawah=0.13)
    baru('Badan_Daster3', 76, daster, '#a8603f', '#935336', '#e0c08a', panjang=True)
    baru('Bawah_Jin', 45, celana, '#4a5f80')
    baru('Bawah_Rok', 46, rok, '#4c3f4c', '#40353f', '#4c3f4c', bawah=0.44)
    baru('Bawah_Rok2', 47, rok, '#6d5a45', '#5d4c3a', '#c9a679', bawah=0.27, garis=True)
    baru('Badan_Daster', 32, daster, '#7d5a72', '#6b4c62', '#c9a679')
    baru('Badan_Daster2', 33, daster, '#54706c', '#465e5b', '#c8b487')
    baru('Bawah_Celana', 41, celana, '#3b3f4f')
    baru('Bawah_Coklat', 42, celana, '#6d5a45')
    baru('Bawah_Pendek', 43, celana, '#4d5a48', pendek=True)
    baru('Bawah_Sarung', 44, M.sarung)
    baru('Kaki_Sandal', 51, M.sandal)
    baru('Kaki_Sepatu', 52, sepatu, '#3a2f2e')
    baru('Kaki_Bot', 53, sepatu, '#38423c', bot=True)
    for i, (nama, o) in enumerate(KEPALA.items()):
        baru('Kepala_' + nama, 60 + i, kepala, **o)
    report('Orang', *semua)
    rig = Rig('Rangka')
    B = rig.bone
    pegang = GELANG + V(-0.012, -0.105, 0.0)
    B('Pinggul', HIP, PGG)
    B('Punggung', PGG, DADA, 'Pinggul')
    B('Dada', DADA, LEHER, 'Punggung')
    B('Kepala', LEHER, LEHER + V(0, 0.25, 0.03), 'Dada')
    B('Kunci', (-0.12, 0.98, 0.07), (-0.13, 0.84, 0.07), 'Pinggul')
    for s, q in ((-1, 'R'), (1, 'L')):
        B('Paha' + q, sisi(PAHA, s), sisi(LUTUT, s), 'Pinggul')
        B('Betis' + q, sisi(LUTUT, s), sisi(TUMIT, s), 'Paha' + q)
        B('Kaki' + q, sisi(TUMIT, s), sisi(TUMIT, s) + V(0, -0.03, 0.15), 'Betis' + q)
        B('Lengan' + q, sisi(BAHU, s), sisi(SIKU, s), 'Dada')
        B('Tangan' + q, sisi(SIKU, s), sisi(GELANG, s), 'Lengan' + q)
    B('Lentera', pegang, pegang - V(0, 0.2, 0), 'TanganL')
    rig.build()
    obs = [rig.ob]
    for k in semua:
        used = sorted(set(k.fmat))
        k.fmat = [used.index(i) for i in k.fmat]
        ob = k.to_object([R.BAHAN[i] for i in used])
        rig.bind(ob)
        obs.append(ob)
    for nm, fr in semua_gerak().items():
        gerak(rig, nm, fr)
    export(os.path.join(out, 'Rumah', 'Orang.gltf'), obs, anim=True, blend=blend_path('Orang'))


if __name__ == '__main__':
    orang(out_dir())
