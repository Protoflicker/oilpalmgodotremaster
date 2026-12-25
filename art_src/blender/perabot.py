"""Everything that stands inside the foreman's house, the barracks, the mill and the sheds, and what lies around in them.

    blender -b --factory-startup --python art_src/blender/perabot.py -- --only=Kursi,Ketel
One function per model, y is up and the front faces +z. A model that has moving parts names them."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403
import rumah as R  # noqa: E402

CAT, NYALA, DAUN = R.T, R.N, R.D
MATS = R.BAHAN
JATI, JATI_TUA, KREM, HIJAU, KERTAS = '#8a5a3a', '#5a3826', '#d9cda6', '#3f6652', '#e6dcc0'


class M:
    """A model: `b` is what stays put, part() starts something that moves."""
    def __init__(self, name, seed=1):
        self.name, self.parts = name, []
        self.b = self.part('Badan', (0, 0, 0), seed)

    def part(self, name, at=(0, 0, 0), seed=1):
        b = R.Ukir(name, seed)
        b.at = at
        self.parts.append(b)
        return b


def kot(b, w, h, d, x=0.0, y=0.0, z=0.0, col='wood', rot=(0, 0, 0), jit=0.0, along=None, top=None, mat=None, taper=1.0):
    """A block standing on y."""
    b.box((w, h, d), (x, y + h / 2, z), rot, col, along, taper, 0, top, jit, mat=mat)


def kaki(b, w, h, d, t=0.05, col='wood', x=0.0, z=0.0, y=0.0):
    for sx in (-1, 1):
        for sz in (-1, 1):
            kot(b, t, h, t, x + sx * (w / 2 - t / 2), y, z + sz * (d / 2 - t / 2), shade(col, b.rng.uniform(0.85, 1.05)), jit=0.003)


def papan(b, w, d, y, t=0.03, n=3, col='wood', x=0.0, z=0.0, jit=0.002):
    """Boards side by side, lying flat, long side along x."""
    for i in range(n):
        kot(b, w, t, d / n - 0.006, x, y, z - d / 2 + d / n * (i + 0.5), shade(col, b.rng.uniform(0.84, 1.1)), jit=jit, along=(1, 0, 0))


def lingkar_z(b, r, z, n, col, x=0.0, y=0.0, mat=None, along=(1, 0, 0), a0=0.0):
    b.poly([(x + math.cos(a0 + TAU * i / n) * r, y + math.sin(a0 + TAU * i / n) * r, z) for i in range(n)], col, along, mat=mat)


def tali(b, pts, r=0.008, col='rope', n=4, mat=None):
    b.tube(pts, r, n, col, mat=mat)


# ================================================================ furniture
def kursi():
    m = M('Kursi', 3)
    b = m.b
    kaki(b, 0.4, 0.44, 0.4, 0.04, JATI)
    papan(b, 0.42, 0.42, 0.43, 0.025, 3, JATI)
    for x in (-0.18, 0.18):
        kot(b, 0.036, 0.5, 0.036, x, 0.42, -0.19, JATI, (-6, 0, 0))
    for y in (0.6, 0.72, 0.84):
        kot(b, 0.36, 0.05, 0.018, 0, y - 0.02, -0.205 - (y - 0.6) * 0.1, mix(JATI, 'wood_dark', b.rng.random() * 0.5))
    return m


def kursi_goyang():
    m = M('Kursi_Goyang', 4)
    g = m.part('Goyang')
    for x in (-0.27, 0.27):
        g.tube([(x, 0.12, -0.45), (x, 0.03, -0.2), (x, 0.0, 0.0), (x, 0.03, 0.22), (x, 0.09, 0.42)], 0.02, 5, JATI_TUA)
        kot(g, 0.035, 0.6, 0.035, x, 0.03, 0.2, JATI)
        kot(g, 0.035, 1.02, 0.035, x, 0.03, -0.2, JATI, (-10, 0, 0))
        kot(g, 0.06, 0.025, 0.52, x, 0.62, 0.0, JATI)
    papan(g, 0.5, 0.46, 0.4, 0.02, 5, 'sack_dark')
    for i in range(6):
        kot(g, 0.05, 0.56, 0.012, -0.2 + 0.08 * i, 0.46, -0.27, shade('sack_dark', g.rng.uniform(0.85, 1.1)), (-10, 0, 0))
    kot(g, 0.58, 0.07, 0.03, 0, 1.0, -0.345, JATI, (-10, 0, 0))
    return m


def kursi_rotan():
    m = M('Kursi_Rotan', 5)
    b = m.b
    for x in (-0.3, 0.3):
        for z in (-0.28, 0.28):
            b.tube([(x, 0, z), (x * 0.92, 0.4, z * 0.92)], 0.02, 5, 'sack_dark')
    kot(b, 0.62, 0.06, 0.6, 0, 0.36, 0, 'sack_dark')
    kot(b, 0.52, 0.08, 0.5, 0, 0.42, 0.02, 'paint_red', jit=0.008)
    q = [(-0.33, 0.62, 0.26), (-0.36, 0.7, 0.0), (-0.3, 0.8, -0.26), (0, 0.85, -0.33), (0.3, 0.8, -0.26), (0.36, 0.7, 0.0), (0.33, 0.62, 0.26)]
    b.tube(q, 0.026, 6, 'sack')
    for i in range(13):
        t = i / 12 * 6
        k = min(int(t), 5)
        p = V(q[k]).lerp(V(q[k + 1]), t - k)
        b.tube([(p.x * 0.86, 0.4, p.z * 0.86), p], 0.009, 4, 'sack_dark')
    return m


def meja(name, w, h, d, col, t=0.04, laci=0, n=4, kk=0.06):
    m = M(name, len(name))
    b = m.b
    kaki(b, w - 0.08, h - t, d - 0.08, kk, shade(col, 0.85))
    papan(b, w, d, h - t, t, n, col)
    for z in (-1, 1):
        kot(b, w - 0.14, 0.09, 0.02, 0, h - t - 0.09, z * (d / 2 - 0.06), shade(col, 0.75))
    for i in range(laci):
        x = -w / 2 + w / laci * (i + 0.5)
        kot(b, w / laci - 0.1, 0.12, 0.02, x, h - t - 0.13, d / 2 - 0.045, col)
        kot(b, 0.03, 0.02, 0.03, x, h - t - 0.08, d / 2 - 0.03, '#b98a3a')
    return m


def meja_tamu():
    m = meja('Meja_Tamu', 1.0, 0.42, 0.6, JATI_TUA)
    kot(m.b, 0.5, 0.004, 0.3, 0.05, 0.42, 0, 'paint_white', (0, 8, 0))
    m.b.lathe([(0.035, 0.424), (0.045, 0.5), (0.03, 0.56), (0.04, 0.58)], 7, 'glass')
    return m


def meja_makan():
    m = meja('Meja_Makan', 3.9, 0.76, 1.0, JATI, 0.05, 0, 5, 0.09)
    for x in (-0.4, 0.4):
        kot(m.b, 0.09, 0.7, 0.8, x * 2.4, 0, 0, JATI_TUA)
    return m


def piring_set():
    m = M('Piring_Set')
    b = m.b
    b.lathe([(0.06, 0.0), (0.13, 0.022), (0.125, 0.022), (0.05, 0.008)], 12, lambda i, k: 'paint_blue' if i == 0 else 'paint_white', caps=(True, True))
    b.push((0.0, 0.02, 0.0), (0, 0, 180)).pop()
    kot(b, 0.012, 0.006, 0.17, 0.16, 0.0, 0.0, 'steel')
    b.lathe([(0.028, 0.0), (0.032, 0.07)], 7, 'glass') if False else b.tube([(-0.15, 0, -0.1), (-0.15, 0.07, -0.1)], [0.026, 0.031], 7, 'glass')
    return m


def meja_kerja():
    m = meja('Meja_Kerja', 1.5, 0.76, 0.75, JATI_TUA, 0.04, 3, 4)
    b = m.b
    for x in (-0.55, 0.55):
        kot(b, 0.32, 0.6, 0.6, x, 0.08, 0, shade(JATI_TUA, 0.9))
        for i in range(3):
            kot(b, 0.27, 0.16, 0.02, x, 0.11 + 0.185 * i, 0.31, JATI)
            kot(b, 0.03, 0.02, 0.03, x, 0.18 + 0.185 * i, 0.325, '#b98a3a')
    return m


def mesin_tik():
    m = M('Mesin_Tik', 2)
    b = m.b
    kot(b, 0.36, 0.1, 0.32, 0, 0, 0, 'steel_dark', taper=(0.94, 0.85))
    kot(b, 0.3, 0.07, 0.13, 0, 0.09, -0.08, 'black')
    b.tube([(-0.21, 0.19, -0.1), (0.21, 0.19, -0.1)], 0.022, 8, 'rubber')
    for x in (-0.2, 0.2):
        b.tube([(x - 0.012, 0.19, -0.1), (x + 0.012, 0.19, -0.1)], 0.03, 7, 'steel')
    m.part('Kertas', (0, 0, 0)).poly([(-0.1, 0.2, -0.12), (0.1, 0.2, -0.12), (0.1, 0.38, -0.18), (-0.1, 0.38, -0.18)], KERTAS, (1, 0, 0), both=True)
    for r in range(4):
        for k in range(9):
            kot(b, 0.02, 0.014, 0.018, -0.13 + 0.032 * k + 0.008 * r, 0.075 - 0.01 * r, 0.01 + 0.035 * r, KREM if (r + k) % 5 else 'paint_red', mat=CAT)
    return m


def rak(name, w, h, d, ys, col, belakang=True, tebal=0.03):
    m = M(name, len(name) + 3)
    b = m.b
    for x in (-1, 1):
        kot(b, tebal, h, d, x * (w / 2 - tebal / 2), 0, 0, shade(col, 0.88))
    for y in ys:
        papan(b, w - 2 * tebal, d, y - tebal, tebal, 2, col)
    if belakang:
        n = max(int(w / 0.2), 2)
        for i in range(n):
            kot(b, w / n - 0.004, h - 0.03, 0.012, -w / 2 + w / n * (i + 0.5), 0.015, -d / 2 + 0.008, shade(col, b.rng.uniform(0.6, 0.75)))
    return m


def rak_buku():
    ys = [0.1, 0.52, 0.94, 1.36, 2.0]
    m = rak('Rak_Buku', 1.2, 2.0, 0.34, ys, JATI_TUA)
    b, r = m.b, m.b.rng
    for y in ys[:4]:
        x = -0.54
        while x < 0.42:
            w, h = r.uniform(0.025, 0.055), r.uniform(0.22, 0.33)
            if r.random() < 0.12:
                x += 0.09
                continue
            kot(b, w, h, r.uniform(0.18, 0.24), x + w / 2, y, 0.0, r.choice(['paint_red', 'paint_blue_dark', HIJAU, KREM, 'wood_dark', 'cloth_dark', 'sack_dark']), (0, 0, r.choice([0, 0, 0, -5])))
            x += w + 0.004
    return m


def lemari():
    m = M('Lemari', 9)
    b = m.b
    c = JATI
    for x in (-0.585, 0.585):
        kot(b, 0.03, 1.94, 0.58, x, 0.06, 0, c)
    for y in (0.06, 1.42, 1.97):
        kot(b, 1.2, 0.03, 0.6, 0, y, 0, c)
    kot(b, 1.18, 1.92, 0.02, 0, 0.06, -0.28, JATI_TUA)
    kot(b, 1.26, 0.07, 0.64, 0, 1.94, 0, JATI_TUA)
    for i, col in enumerate(('cloth', 'paint_blue_dark', 'sack', HIJAU, 'cloth_dark')):          # what hangs in it
        kot(b, 0.05, 0.75, 0.42, -0.45 + 0.09 * i, 0.62, 0, col, jit=0.012, along=UP)
    for s, nm in ((-1, 'DaunKi'), (1, 'DaunKa')):
        d = m.part(nm, (s * 0.6, 0.09, 0.29))
        kot(d, 0.592, 1.85, 0.025, -s * 0.298, 0, 0.0125, c)
        for y in (0.12, 1.0):
            kot(d, 0.42, 0.74, 0.012, -s * 0.3, y, 0.03, shade(c, 0.85), taper=0.94)
        kot(d, 0.02, 0.08, 0.03, -s * 0.55, 0.92, 0.035, '#b98a3a')
    return m


def ranjang():
    m = M('Ranjang', 6)
    b = m.b
    kaki(b, 1.08, 0.3, 1.96, 0.06, 'steel_dark')
    for z, h in ((-0.98, 1.0), (0.98, 0.75)):
        for x in (-0.52, 0.52):
            b.tube([(x, 0, z), (x, h, z)], 0.02, 6, 'steel_dark')
        b.tube([(-0.52, h, z), (0.52, h, z)], 0.02, 6, 'steel_dark')
        for i in range(6):
            b.tube([(-0.36 + 0.145 * i, 0.32, z), (-0.36 + 0.145 * i, h, z)], 0.009, 4, 'steel')
    kot(b, 1.04, 0.06, 1.92, 0, 0.28, 0, 'wood_dark')
    kot(b, 1.02, 0.17, 1.9, 0, 0.34, 0, 'sack', jit=0.008)
    kot(b, 1.05, 0.05, 1.15, 0, 0.495, 0.36, 'paint_blue', jit=0.012, along=(0, 0, 1))
    kot(b, 1.06, 0.052, 0.12, 0, 0.497, -0.16, 'paint_white', jit=0.01)
    kot(b, 0.62, 0.11, 0.34, 0, 0.5, -0.72, 'paint_white', (6, 0, 0), jit=0.015)
    return m


def kompor():
    m = M('Kompor', 7)
    b = m.b
    for i in range(5):                                       # a brick hearth with two fires
        for k in range(5):
            kot(b, 0.193, 0.13, 0.58, -0.4 + 0.2 * k, 0.136 * i, 0, shade('soil', b.rng.uniform(0.75, 1.1)), jit=0.004)
    kot(b, 1.04, 0.05, 0.62, 0, 0.68, 0, 'stone')
    for x in (-0.25, 0.25):
        b.lathe([(0.15, 0.73), (0.14, 0.78), (0.1, 0.78), (0.1, 0.735)], 9, 'steel_dark')
        for v in b.v[-36:]:
            v.x += x
        kot(b, 0.24, 0.2, 0.01, x, 0.32, 0.292, 'black')
        n = m.part('Api' + ('Ki' if x < 0 else 'Ka'), (x, 0.36, 0.27))
        for i in range(4):
            n.poly([(-0.08 + 0.045 * i, 0, 0.03), (-0.04 + 0.045 * i, 0, 0.03), (-0.06 + 0.045 * i, 0.1 + 0.03 * (i % 2), 0.028)], '#ff9a2e', UP, mat=NYALA)
    return m


def meja_dapur():
    m = meja('Meja_Dapur', 1.8, 0.86, 0.6, 'wood', 0.04, 0, 3)
    b = m.b
    papan(b, 1.6, 0.44, 0.22, 0.02, 3, 'wood_grey')
    kot(b, 0.36, 0.03, 0.24, -0.5, 0.86, 0, 'wood_grey', (0, 12, 0))
    kot(b, 0.2, 0.004, 0.035, -0.45, 0.892, 0.02, 'steel', (0, 30, 0))
    for i in range(3):
        b.blob(0.045, (0.3 + 0.09 * i, 0.9, 0.05 * (i % 2)), 1, 'paint_red' if i % 2 else 'husk')
    return m


def rak_dapur():
    m = rak('Rak_Dapur', 1.3, 1.9, 0.38, [0.12, 0.6, 1.05, 1.5, 1.9], 'wood')
    b, r = m.b, m.b.rng
    for y in (0.6, 1.05, 1.5):
        for i in range(5):
            x, c = -0.5 + 0.24 * i, r.choice(['paint_white', 'zinc', 'glass', 'paint_blue', 'soil'])
            h, w = r.uniform(0.1, 0.24), r.uniform(0.05, 0.08)
            b.tube([(x, y, 0), (x, y + h, 0), (x, y + h + 0.02, 0)], [w, w * 1.04, w * 0.6], 8, c, along='ring')
    b.blob(0.16, (-0.35, 0.25, 0.02), 1, 'sack', (1, 0.9, 0.8))
    b.blob(0.17, (0.1, 0.25, 0.02), 1, 'sack_dark', (1, 0.85, 0.8))
    return m


def bak_mandi():
    m = M('Bak_Mandi', 8)
    b = m.b
    for x, z, w, d in ((0, 0.45, 1.3, 0.1), (0, -0.45, 1.3, 0.1), (-0.6, 0, 0.1, 0.8), (0.6, 0, 0.1, 0.8)):
        n = 6 if w > 1 else 4
        for i in range(n):
            for j in range(4):
                if w > d:
                    kot(b, w / n - 0.006, 0.205, d, -w / 2 + w / n * (i + 0.5), 0.212 * j, z, shade('#b9c4bd', b.rng.uniform(0.85, 1.05)))
                else:
                    kot(b, w, 0.205, d / n - 0.006, x, 0.212 * j, -d / 2 + d / n * (i + 0.5), shade('#b9c4bd', b.rng.uniform(0.85, 1.05)))
    b.poly([(-0.56, 0.7, 0.41), (0.56, 0.7, 0.41), (0.56, 0.7, -0.41), (-0.56, 0.7, -0.41)], 'paint_blue_dark', (1, 0, 0))
    b.tube([(0.5, 0.86, 0.44), (0.5, 0.95, 0.44)], [0.06, 0.07], 8, 'paint_red', along='ring')
    b.tube([(0.5, 0.92, 0.5), (0.5, 0.95, 0.72)], 0.012, 5, 'paint_red')
    return m


def jam_berdiri():
    m = M('Jam_Berdiri', 9)
    b = m.b
    kot(b, 0.5, 0.35, 0.32, 0, 0, 0, JATI_TUA)
    for x in (-0.18, 0.18):
        kot(b, 0.05, 1.05, 0.26, x, 0.35, 0, JATI_TUA)
    kot(b, 0.4, 1.05, 0.02, 0, 0.35, -0.12, 'black')
    kot(b, 0.48, 0.5, 0.31, 0, 1.4, 0, JATI)
    kot(b, 0.54, 0.05, 0.36, 0, 1.9, 0, JATI_TUA)
    b.poly([(-0.25, 1.95, 0.15), (0.25, 1.95, 0.15), (0, 2.05, 0.15)], JATI, both=True)
    lingkar_z(b, 0.19, 0.158, 16, KREM, 0, 1.65, CAT)
    for i in range(12):
        a = TAU * i / 12
        kot(b, 0.012, 0.03, 0.002, math.sin(a) * 0.16, 1.635 + math.cos(a) * 0.16, 0.16, 'black', mat=CAT)
    for nm, l, w in (('Jarum_Jam', 0.095, 0.018), ('Jarum_Menit', 0.145, 0.011)):
        j = m.part(nm, (0, 1.65, 0.164 + (0.003 if 'Menit' in nm else 0)))
        j.poly([(-w, -0.02, 0), (w, -0.02, 0), (0, l, 0)], 'black', mat=CAT)
    a = m.part('Bandul', (0, 1.34, 0.02))
    kot(a, 0.012, 0.62, 0.008, 0, -0.62, 0, '#b98a3a')
    lingkar_z(a, 0.07, 0.01, 10, '#c79a48', 0, -0.66)
    lingkar_z(a, 0.06, 0.012, 10, '#b98a3a', 0, -0.66)
    return m


def karpet():
    m = M('Karpet', 4)
    b = m.b
    kot(b, 2.2, 0.008, 1.5, 0, 0, 0, 'paint_red', jit=0.006, along=(0, 0, 1))
    for k, c in ((0.9, KREM), (0.82, 'paint_blue_dark'), (0.45, KREM), (0.36, 'paint_red')):
        b.poly([(-1.1 * k, 0.0095 + 0.001 * (1 - k), 0.75 * k), (1.1 * k, 0.0095 + 0.001 * (1 - k), 0.75 * k), (1.1 * k, 0.0095 + 0.001 * (1 - k), -0.75 * k), (-1.1 * k, 0.0095 + 0.001 * (1 - k), -0.75 * k)], c, (0, 0, 1))
    return m


def guci():
    m = M('Guci', 4)
    m.b.lathe([(0.11, 0), (0.2, 0.16), (0.225, 0.32), (0.15, 0.48), (0.1, 0.53), (0.135, 0.6)], 11, lambda i, k: ('soil', 'paint_blue_dark', 'soil', 'soil', 'soil_dark')[min(i, 4)], jit=0.02)
    return m


def kayu_bakar():
    m = M('Kayu_Bakar', 5)
    b, r = m.b, m.b.rng
    for j in range(8):
        for i in range(14 - j % 2):
            x, y, q = -1.0 + 0.155 * i + 0.075 * (j % 2), 0.075 + 0.142 * j, r.uniform(0.06, 0.078)
            b.push((x, y, r.uniform(-0.03, 0.03)), (0, 0, r.uniform(0, 90)))
            b.tube([(0, 0, -0.24), (0, 0, 0.24)], q, 5, shade('wood_dark', r.uniform(0.8, 1.2)), cap_col='trunk_cut')
            b.pop()
    return m


def radio():
    m = M('Radio', 3)
    b = m.b
    kot(b, 0.4, 0.24, 0.16, 0, 0.01, 0, JATI, jit=0.002)
    kot(b, 0.2, 0.16, 0.006, -0.07, 0.05, 0.081, 'sack_dark', along=(1, 0, 0))
    for x in (0.09, 0.16):
        b.tube([(x, 0.07, 0.08), (x, 0.07, 0.1)], 0.02, 8, KREM)
    kot(b, 0.13, 0.05, 0.004, 0.125, 0.16, 0.081, 'lamp', mat=NYALA)
    b.tube([(0.18, 0.25, -0.05), (0.26, 0.62, -0.05)], 0.003, 4, 'steel')
    b.tube([(-0.17, 0.25, 0), (-0.1, 0.29, 0), (0.1, 0.29, 0), (0.17, 0.25, 0)], 0.007, 4, 'black')
    return m


def ember():
    m = M('Ember')
    m.b.lathe([(0.1, 0), (0.14, 0.26), (0.148, 0.27), (0.13, 0.255), (0.095, 0.02)], 10, lambda i, k: 'zinc' if i < 2 else 'steel_dark', caps=(True, True))
    m.b.tube([(-0.14, 0.25, 0), (-0.1, 0.36, 0.06), (0, 0.4, 0.08), (0.1, 0.36, 0.06), (0.14, 0.25, 0)], 0.005, 4, 'steel')
    return m


def botol():
    m = M('Botol')
    m.b.lathe([(0.036, 0), (0.038, 0.15), (0.015, 0.2), (0.014, 0.26), (0.018, 0.28)], 8, '#4f7a58')
    return m


def panci():
    m = M('Panci')
    m.b.lathe([(0.13, 0), (0.145, 0.03), (0.15, 0.13), (0.12, 0.15), (0.02, 0.165), (0.02, 0.19)], 11, lambda i, k: 'zinc' if i < 2 else 'steel_dark')
    for s in (-1, 1):
        m.b.tube([(s * 0.145, 0.11, -0.03), (s * 0.18, 0.11, 0), (s * 0.145, 0.11, 0.03)], 0.006, 4, 'steel_dark')
    return m


def kardus():
    m = M('Kardus', 6)
    b = m.b
    kot(b, 0.45, 0.33, 0.4, 0, 0, 0, 'husk', jit=0.006, along=(1, 0, 0))
    b.poly([(-0.22, 0.332, 0.2), (0.22, 0.332, 0.2), (0.21, 0.35, 0.0), (-0.22, 0.345, 0.01)], shade('husk', 1.15), (1, 0, 0))
    b.poly([(-0.22, 0.332, -0.2), (-0.22, 0.36, -0.01), (0.22, 0.34, -0.02), (0.22, 0.332, -0.2)], shade('husk', 1.05), (1, 0, 0))
    return m


def koper():
    m = M('Koper', 6)
    b = m.b
    kot(b, 0.6, 0.38, 0.2, 0, 0, 0, '#7a4a30', jit=0.004)
    for x in (-0.18, 0.18):
        kot(b, 0.035, 0.386, 0.208, x, -0.002, 0, 'wood_dark')
        kot(b, 0.05, 0.04, 0.012, x, 0.25, 0.105, '#b98a3a')
    b.tube([(-0.07, 0.38, 0), (-0.05, 0.42, 0), (0.05, 0.42, 0), (0.07, 0.38, 0)], 0.01, 4, 'wood_dark')
    return m


def pelita():
    m = M('Pelita')
    m.b.lathe([(0.042, 0), (0.044, 0.05), (0.012, 0.065), (0.012, 0.085)], 8, 'zinc')
    n = m.part('Nyala', (0, 0.085, 0))
    n.lathe([(0.002, 0), (0.013, 0.02), (0.002, 0.065)], 5, 'lamp', mat=NYALA)
    return m


# ================================================================ pictures, papers, keys
def orang(b, x, y, z, s, helm=True, baju='cloth'):
    """A man in a photograph: a helmet, a face, shoulders."""
    b.poly([(x - 0.05 * s, y, z), (x + 0.05 * s, y, z), (x + 0.036 * s, y + 0.07 * s, z), (x - 0.036 * s, y + 0.07 * s, z)], baju, mat=CAT)
    lingkar_z(b, 0.023 * s, z + 0.0006, 7, 'sack_dark', x, y + 0.092 * s, CAT)
    if helm:
        b.poly([(x - 0.029 * s, y + 0.098 * s, z + 0.001), (x + 0.029 * s, y + 0.098 * s, z + 0.001), (x + 0.018 * s, y + 0.122 * s, z + 0.001), (x - 0.018 * s, y + 0.122 * s, z + 0.001)], KREM, mat=CAT)


def bingkai(name, w, h, tepi=0.03, col=JATI_TUA, dasar='sack'):
    m = M(name, len(name))
    b = m.b
    y = -h / 2
    kot(b, w - tepi, h - tepi, 0.012, 0, y + tepi / 2, 0.008, dasar, mat=CAT)
    for x in (-1, 1):
        kot(b, tepi, h, 0.03, x * (w / 2 - tepi / 2), y, 0.015, col)
    for yy in (y, h / 2 - tepi):
        kot(b, w, tepi, 0.032, 0, yy, 0.016, col)
    return m


def foto_regu():
    m = bingkai('Foto_Regu', 1.3, 0.85, 0.05)
    b = m.b
    b.poly([(-0.58, 0.02, 0.0146), (0.58, 0.02, 0.0146), (0.58, 0.36, 0.0146), (-0.58, 0.36, 0.0146)], 'sack_dark', mat=CAT)
    b.poly([(-0.3, 0.05, 0.0148), (0.34, 0.05, 0.0148), (0.34, 0.24, 0.0148), (0.02, 0.33, 0.0148), (-0.3, 0.24, 0.0148)], 'wood_grey', mat=CAT)
    b.poly([(0.38, 0.05, 0.0148), (0.43, 0.05, 0.0148), (0.43, 0.35, 0.0148), (0.38, 0.35, 0.0148)], 'wood_grey', mat=CAT)
    for i in range(7):
        orang(b, -0.45 + 0.15 * i, -0.05, 0.0152, 1.35, baju='cloth')
    for i in range(7):
        orang(b, -0.45 + 0.15 * i, -0.28, 0.0162, 1.35, baju='cloth_dark')
    orang(b, 0.555, -0.2, 0.0162, 1.5, baju='paint_white')
    return m


def foto_anak():
    m = bingkai('Foto_Anak', 0.24, 0.3, 0.02)
    orang(m.b, -0.035, -0.09, 0.0152, 1.4, False, 'paint_white')
    orang(m.b, 0.04, -0.09, 0.0156, 1.05, False, 'paint_red')
    return m


def foto_kecil():
    m = bingkai('Foto_Kecil', 0.2, 0.26, 0.018, 'black')
    orang(m.b, 0, -0.08, 0.0152, 1.7, False, 'cloth')
    return m


def papan_nama():
    m = M('Papan_Nama')
    kot(m.b, 0.52, 0.2, 0.025, 0, -0.1, 0.0125, 'paint_white', mat=CAT)
    return m


def kunci_besar():
    m = M('Kunci_Besar')
    R.kunci_besar(m.b)
    return m


def kunci_kecil():
    m = M('Kunci_Kecil')
    b = m.b
    b.tube([(math.cos(a) * 0.014 - 0.03, 0.006, math.sin(a) * 0.014) for a in [TAU * i / 8 for i in range(9)]], 0.0035, 4, '#c79a48')
    kot(b, 0.055, 0.007, 0.007, 0.012, 0.002, 0, '#b98a3a')
    kot(b, 0.012, 0.005, 0.016, 0.034, 0.002, 0.01, '#b98a3a')
    kot(b, 0.03, 0.002, 0.022, -0.06, 0.002, 0.01, 'paint_red', (0, 20, 0))
    return m


def gunting_besi():
    m = M('Gunting_Besi')
    b = m.b
    for s in (-1, 1):
        b.tube([(-0.36, 0.025, s * 0.1), (-0.05, 0.025, s * 0.055), (0.12, 0.025, s * 0.02)], [0.017, 0.015, 0.014], 6, lambda i, k: 'paint_red' if i == 0 else 'steel_dark')
        b.poly([(0.1, 0.034, s * 0.005), (0.24, 0.034, s * 0.004), (0.2, 0.034, s * 0.05), (0.12, 0.034, s * 0.05)][::(1 if s < 0 else -1)], 'steel', (1, 0, 0), both=True)
        kot(b, 0.13, 0.02, 0.035, 0.16, 0.013, s * 0.022, 'steel')
    b.tube([(0.1, 0.01, 0), (0.1, 0.045, 0)], 0.018, 7, 'steel')
    return m


def engkol_lepas():
    m = M('Engkol_Lepas')
    b = m.b
    b.tube([(-0.19, 0.03, -0.07), (0.1, 0.03, -0.07)], 0.018, 7, 'steel_dark')
    b.tube([(0.1, 0.03, -0.07), (0.1, 0.03, 0.08)], 0.016, 6, 'steel_dark')
    b.tube([(0.1, 0.03, 0.08), (0.2, 0.03, 0.08)], 0.021, 7, 'paint_red')
    kot(b, 0.05, 0.05, 0.05, -0.19, 0.005, -0.07, 'steel')
    return m


def baris_tulisan(b, w, z0, z1, y, n, col='cloth_dark', x0=None):
    for i in range(n):
        z = lerp(z0, z1, i / max(n - 1, 1))
        l = w * (b.rng.uniform(0.75, 1.0) if i < n - 1 else 0.45)
        x = -w / 2 if x0 is None else x0
        b.poly([(x, y, z + 0.003), (x + l, y, z + 0.003), (x + l, y, z - 0.003), (x, y, z - 0.003)], col, (1, 0, 0), mat=CAT)


def kertas():
    m = M('Kertas', 5)
    b = m.b
    q = [(-0.105, 0.004, 0.15), (0.105, 0.002, 0.148), (0.105, 0.012, -0.12), (0.08, 0.02, -0.15), (-0.105, 0.003, -0.15)]
    b.poly(q, KERTAS, (0, 0, 1), both=True, mat=CAT)
    baris_tulisan(b, 0.16, -0.11, 0.11, 0.0135, 9)
    return m


def amplop():
    m = M('Amplop')
    b = m.b
    kot(b, 0.23, 0.006, 0.115, 0, 0, 0, KERTAS, mat=CAT)
    kot(b, 0.03, 0.001, 0.036, 0.09, 0.006, -0.03, 'paint_red', mat=CAT)
    baris_tulisan(b, 0.1, 0.0, 0.035, 0.0068, 3)
    for i in range(12):
        c = 'paint_red' if i % 2 else 'paint_blue'
        kot(b, 0.012, 0.001, 0.006, -0.105 + 0.019 * i, 0.006, 0.054, c, mat=CAT)
    return m


def buku():
    m = M('Buku')
    b = m.b
    kot(b, 0.24, 0.05, 0.33, 0, 0, 0, HIJAU)
    kot(b, 0.225, 0.036, 0.333, 0.006, 0.007, 0, KERTAS)
    kot(b, 0.13, 0.001, 0.07, 0, 0.05, -0.06, KERTAS, mat=CAT)
    return m


def buku_terbuka():
    m = M('Buku_Terbuka')
    b = m.b
    kot(b, 0.5, 0.008, 0.34, 0, 0, 0, HIJAU)
    for s in (-1, 1):
        q = [(0, 0.012, 0.16), (s * 0.12, 0.036, 0.16), (s * 0.24, 0.022, 0.16), (s * 0.24, 0.022, -0.16), (s * 0.12, 0.036, -0.16), (0, 0.012, -0.16)]
        for a in ((0, 1, 4, 5), (1, 2, 3, 4)):
            f = [q[i] for i in a]
            b.poly(f if s > 0 else f[::-1], KERTAS, (1, 0, 0), mat=CAT)
        baris_tulisan(b, 0.17, -0.12, 0.12, 0.0375, 10, x0=0.035 if s > 0 else -0.21)
    return m


def resi():
    m = M('Resi', 9)
    b, r = m.b, m.b.rng
    for i in range(16):
        b.box((0.17, 0.0035, 0.085), (r.uniform(-0.01, 0.01), 0.002 + 0.0045 * i, r.uniform(-0.01, 0.01)), (0, r.uniform(-7, 7), 0), r.choice([KERTAS, '#d8b8a8', '#b9c9b4']), mat=CAT)
    b.tube([(-0.02, 0.0, 0.05), (-0.02, 0.078, 0.046), (-0.02, 0.078, -0.046), (-0.02, 0.0, -0.05)], 0.003, 4, 'paint_red')
    return m


def foto_lepas():
    m = M('Foto_Lepas')
    b = m.b
    kot(b, 0.13, 0.003, 0.18, 0, 0, 0, KERTAS, mat=CAT)
    b.push((0, 0.0032, 0), (-90, 0, 0))
    b.poly([(-0.055, -0.06, 0), (0.055, -0.06, 0), (0.055, 0.08, 0), (-0.055, 0.08, 0)], 'sack_dark', mat=CAT)
    orang(b, -0.015, -0.055, 0.0006, 0.75, False, 'cloth')
    orang(b, 0.028, -0.055, 0.0009, 0.5, False, 'paint_white')
    b.pop()
    return m


def layangan():
    m = M('Layangan', 2)
    b = m.b
    q = [(0, -0.3, 0.004), (0.27, 0.06, 0.004), (0, 0.3, 0.004), (-0.27, 0.06, 0.004)]
    b.poly([q[0], q[1], q[2]], 'paint_red', (1, 1, 0), both=True)
    b.poly([q[0], q[2], q[3]], KREM, (1, 1, 0), both=True)
    b.tube([(0, -0.3, 0.012), (0, 0.3, 0.012)], 0.005, 4, 'sack')
    b.tube([(-0.27, 0.06, 0.012), (0, 0.13, 0.03), (0.27, 0.06, 0.012)], 0.005, 4, 'sack')
    tali(b, [(0, -0.3, 0.01), (0.06, -0.45, 0.02), (-0.03, -0.62, 0.01), (0.04, -0.8, 0.02)], 0.004)
    for i in range(3):
        kot(b, 0.09, 0.02, 0.004, 0.02 * (-1) ** i, -0.48 - 0.12 * i, 0.012, 'paint_blue', (0, 0, 25 * (-1) ** i))
    return m


def sandal_bentuk(b, x=0.0, y=0.0, z=0.0, kiri=1):
    b.push((x, y, z))
    q = [(-0.03, -0.13), (0.03, -0.13), (0.036, -0.04), (0.05, 0.06), (0.03, 0.13), (-0.02, 0.135), (-0.05, 0.08), (-0.036, -0.04)]
    b.poly([(px * kiri, 0.022, pz) for px, pz in q][::(-1 if kiri > 0 else 1)], 'paint_blue', (0, 0, 1), both=True)
    b.poly([(px * kiri, 0.0, pz) for px, pz in q][::(1 if kiri > 0 else -1)], 'rubber', (0, 0, 1), both=True)
    for i in range(8):
        a, c = q[i], q[(i + 1) % 8]
        b.poly([(a[0] * kiri, 0, a[1]), (c[0] * kiri, 0, c[1]), (c[0] * kiri, 0.022, c[1]), (a[0] * kiri, 0.022, a[1])], 'paint_white', (1, 0, 0), both=True)
    b.tube([(-0.042 * kiri, 0.02, 0.0), (-0.02 * kiri, 0.055, 0.05), (0, 0.025, 0.09), (0.025 * kiri, 0.055, 0.045), (0.042 * kiri, 0.02, 0.0)], 0.007, 4, 'paint_red')
    b.pop()


def sandal():
    m = M('Sandal')
    sandal_bentuk(m.b)
    return m


# ================================================================ ladders, the mill
def tangga_dari(name, h, w=0.5, col='wood', sela=0.29):
    m = M(name, 8)
    b = m.b
    for x in (-1, 1):
        kot(b, 0.05, h, 0.07, x * (w / 2 - 0.025), 0, 0, col, jit=0.003)
    y = 0.2
    while y < h - 0.02:
        b.tube([(-w / 2 + 0.02, y, 0.01), (w / 2 - 0.02, y, 0.01)], 0.02, 6, shade(col, b.rng.uniform(0.8, 1.1)))
        y += sela
    return m


def ketel():
    m = M('Ketel', 11)
    b, r = m.b, m.b.rng
    for x in (-1.7, 1.2):                                   # brick saddles
        for i in range(5):
            for k in range(6):
                if i > 2 and k in (2, 3):
                    continue
                kot(b, 0.6, 0.19, 0.42, x, 0.2 * i, -1.1 + 0.44 * k, shade('soil', r.uniform(0.6, 1.0)), jit=0.008)
    n = 16
    xs = [-2.75, -2.6, -1.3, -1.25, 0.0, 0.05, 1.2, 1.5]
    rs = [0.85, 1.3, 1.3, 1.34, 1.34, 1.3, 1.3, 1.33]
    b.tube([(x, 2.0, 0) for x in xs], rs, n, lambda i, k: shade(mix('steel_dark', 'rust', 0.25 + 0.6 * r.random() * (i / 7)), r.uniform(0.85, 1.1)), (True, False), along='ring', up=(0, 1, 0))
    b.tube([(1.5, 2.0, 0), (1.2, 2.0, 0), (-1.9, 2.0, 0)], [1.24, 1.24, 1.2], n, 'black', (False, True), along='ring', up=(0, 1, 0))
    for k in range(n):                                      # the plate, burst open and bent outwards
        a0, a1 = TAU * k / n, TAU * (k + 1) / n
        l, o = r.uniform(0.35, 1.25), r.uniform(0.15, 0.85)
        p = lambda a, x, rr: V(x, 2.0 + math.cos(a) * rr, math.sin(a) * rr)
        am = (a0 + a1) / 2 + r.uniform(-0.06, 0.06)
        q = [p(a0, 1.48, 1.33), p(a1, 1.48, 1.33), p(a1 - 0.05, 1.48 + l * 0.6, 1.33 + o * 0.45), p(am, 1.48 + l, 1.33 + o), p(a0 + 0.05, 1.48 + l * 0.55, 1.33 + o * 0.4)]
        b.poly(q, mix('rust', 'steel_dark', r.random() * 0.6), (1, 0, 0), both=True)
    for x in (-2.0, -0.6, 0.7):
        for k in range(n):
            a = TAU * k / n
            b.box((0.05, 0.05, 0.05), (x, 2.0 + math.cos(a) * 1.32, math.sin(a) * 1.32), (math.degrees(a), 0, 0), 'steel_dark')
    b.tube([(-1.9, 3.2, 0), (-1.9, 3.75, 0), (-1.9, 3.8, 0)], [0.32, 0.32, 0.38], 10, 'rust', along='ring')
    lingkar = [(-2.77, 2.0 + math.sin(TAU * i / 9) * 0.38, math.cos(TAU * i / 9) * 0.38) for i in range(9)]
    b.poly(lingkar, 'black', (0, 1, 0), both=True)
    return m


def ketel_utuh():
    """The same boiler on its last night, front end first: fire doors, pressure gauge and stop valve, all on +x."""
    m = M('Ketel_Utuh', 11)
    b, r = m.b, m.b.rng
    MUKA = '#35595a'
    for x in (-1.7, 1.2):
        for i in range(5):
            for k in range(6):
                if i > 2 and k in (2, 3):
                    continue
                kot(b, 0.6, 0.19, 0.42, x, 0.2 * i, -1.1 + 0.44 * k, shade('soil', r.uniform(0.7, 1.0)), jit=0.006)
    n = 18
    xs = [-2.75, -2.6, -1.3, -1.25, 0.0, 0.05, 1.2, 1.46]
    rs = [0.85, 1.3, 1.3, 1.34, 1.34, 1.3, 1.3, 1.3]
    b.tube([(x, 2.0, 0) for x in xs], rs, n, lambda i, k: shade(mix('steel_dark', 'rust', 0.1 + 0.25 * r.random()), r.uniform(0.95, 1.15)), (True, False), along='ring', up=(0, 1, 0))
    b.tube([(1.44, 2.0, 0), (1.52, 2.0, 0)], 1.38, 24, MUKA, along='ring', up=(0, 1, 0))
    for k in range(24):
        a = TAU * k / 24
        b.box((0.04, 0.055, 0.055), (1.53, 2.0 + math.cos(a) * 1.28, math.sin(a) * 1.28), (math.degrees(a), 0, 0), 'steel')
    for x in (-2.0, -0.6, 0.7):
        for k in range(n):
            a = TAU * k / n
            b.box((0.05, 0.05, 0.05), (x, 2.0 + math.cos(a) * 1.32, math.sin(a) * 1.32), (math.degrees(a), 0, 0), 'steel_dark')
    b.tube([(-1.9, 3.2, 0), (-1.9, 6.4, 0)], 0.32, 10, 'steel_dark', along='ring')
    # two fire doors with the fire showing through their slits, and the ash pit below
    b.box((0.10, 0.74, 1.16), (1.55, 1.42, 0.12), (0, 0, 0), 'steel_dark')
    for s in (-1, 1):
        z = 0.12 + s * 0.27
        b.box((0.07, 0.60, 0.50), (1.61, 1.42, z), (0, 0, 0), shade('steel_dark', 1.25))
        for y in (1.27, 1.42, 1.57):
            b.box((0.012, 0.055, 0.32), (1.648, y, z), (0, 0, 0), '#ff9a3c', mat=NYALA)
        b.box((0.05, 0.05, 0.10), (1.66, 1.44, z - s * 0.20), (0, 0, 0), 'steel')
        for y in (1.2, 1.64):
            b.box((0.05, 0.07, 0.09), (1.63, y, z + s * 0.26), (0, 0, 0), 'steel')
    b.box((0.012, 0.09, 0.86), (1.605, 1.0, 0.12), (0, 0, 0), '#ff9a3c', mat=NYALA)
    # the gauge: 0 to 5 bar over three quarters of a turn, red from 3.5
    gy = 2.62
    b.tube([(1.5, gy, 0), (1.62, gy, 0)], 0.30, 20, 'steel_dark', up=(0, 1, 0))
    muka = lambda rr, x: [(x, gy + math.cos(TAU * i / 20) * rr, math.sin(TAU * i / 20) * rr) for i in range(20)]
    b.poly(muka(0.265, 1.622), KREM, (0, 1, 0), mat=CAT)
    sudut = lambda bar: -math.radians(bar / 5 * 270 - 135)
    for i in range(6):
        a0, a1 = sudut(3.5 + 0.25 * i), sudut(3.75 + 0.25 * i)
        q = [(1.625, gy + math.cos(a) * rr, math.sin(a) * rr) for a, rr in ((a1, 0.20), (a1, 0.25), (a0, 0.25), (a0, 0.20))]
        b.poly(q, 'paint_red', (0, 1, 0), mat=CAT, both=True)
    for i in range(11):
        a = sudut(i * 0.5)
        l = 0.05 if i % 2 == 0 else 0.028
        c = 0.25 - l / 2
        b.box((0.002, l, 0.011), (1.626, gy + math.cos(a) * c, math.sin(a) * c), (math.degrees(a), 0, 0), 'black', mat=CAT)
    j = m.part('Jarum', (1.634, gy, 0))
    j.poly([(0, -0.06, -0.015), (0, -0.06, 0.015), (0, 0.215, 0)], 'black', (0, 1, 0), mat=CAT, both=True)
    j.tube([(-0.004, 0, 0), (0.008, 0, 0)], 0.022, 8, 'paint_red', up=(0, 1, 0))
    # sight glass on one side, stop valve with its big wheel on the other
    for y in (1.75, 2.35):
        b.tube([(1.5, y, 0.95), (1.62, y, 0.95)], 0.035, 6, 'steel')
    b.tube([(1.62, 1.72, 0.95), (1.62, 2.38, 0.95)], 0.022, 6, KREM, mat=CAT)
    b.tube([(1.62, 1.72, 0.95), (1.62, 1.94, 0.95)], 0.024, 6, '#4f7f95', mat=CAT)
    b.tube([(1.5, 1.12, -0.86), (1.72, 1.12, -0.86)], 0.10, 8, 'steel_dark', up=(0, 1, 0))
    b.tube([(1.62, 1.12, -0.86), (1.62, 0.4, -1.0), (1.62, 0.0, -1.0)], 0.07, 7, 'rust')
    w = m.part('Roda', (1.80, 1.12, -0.86))
    putar = [(0, math.cos(TAU * i / 14) * 0.34, math.sin(TAU * i / 14) * 0.34) for i in range(15)]
    w.tube(putar, 0.026, 6, 'paint_red')
    for i in range(5):
        a = TAU * i / 5
        w.tube([(0, 0, 0), (0, math.cos(a) * 0.33, math.sin(a) * 0.33)], 0.018, 5, shade('paint_red', 0.85))
    w.tube([(-0.09, 0, 0), (0.05, 0, 0)], 0.055, 8, 'steel_dark', up=(0, 1, 0))
    # the safety valve that ought to have opened, with its lever and weight
    b.tube([(0.5, 3.2, 0.3), (0.5, 3.62, 0.3)], 0.10, 8, 'steel_dark')
    b.tube([(0.5, 3.6, 0.3), (0.5, 3.72, 0.3)], 0.15, 8, 'steel')
    b.box((0.9, 0.05, 0.05), (0.86, 3.75, 0.3), (0, 0, -4), 'steel')
    b.blob(0.13, (1.22, 3.66, 0.3), 1, 'steel_dark', jit=0.05)
    # steam main up and along to the press
    b.tube([(-0.6, 3.25, -0.35), (-0.6, 4.3, -0.35), (-0.6, 4.5, -0.55), (-0.6, 4.5, -4.2)], 0.12, 8, 'zinc')
    return m


def tabung_rebus():
    m = M('Tabung_Rebus', 12)
    b = m.b
    for a in range(4):
        t = TAU * (a + 0.5) / 4
        kot(b, 0.14, 0.5, 0.14, math.cos(t) * 0.6, 0, math.sin(t) * 0.6, 'steel_dark')
    b.lathe([(0.3, 0.35), (0.76, 0.6), (0.8, 0.8), (0.8, 1.9), (0.83, 1.92), (0.83, 2.0), (0.8, 2.02), (0.8, 2.9), (0.72, 3.2), (0.3, 3.45), (0.3, 3.6)], 14,
            lambda i, k: shade(mix('zinc', 'rust', 0.2 + 0.5 * b.rng.random() ** 2), 0.9))
    b.tube([(0.6, 3.3, 0), (1.05, 3.35, 0), (1.1, 3.0, 0), (1.1, 0.1, 0)], 0.07, 7, 'rust')
    b.tube([(0, 1.5, 0.78), (0, 1.5, 0.95)], 0.03, 6, 'steel')
    b.tube([(0, 1.5, 0.93), (0, 1.5, 0.98)], 0.12, 10, 'steel_dark')
    lingkar_z(b, 0.1, 0.983, 10, KREM, 0, 1.5, CAT)
    b.poly([(-0.01, 1.5, 0.985), (0.01, 1.5, 0.985), (0.075, 1.55, 0.985)], 'paint_red', mat=CAT)
    return m


def lori():
    m = M('Lori', 13)
    b = m.b
    for z in (-0.65, 0.65):
        for x in (-0.38, 0.38):
            b.tube([(x - 0.04, 0.2, z), (x + 0.04, 0.2, z)], 0.18, 10, 'steel_dark', along='ring')
        b.tube([(-0.45, 0.2, z), (0.45, 0.2, z)], 0.03, 5, 'steel_dark')
    kot(b, 0.9, 0.1, 1.9, 0, 0.34, 0, 'rust')
    kot(b, 1.1, 0.03, 1.9, 0, 0.44, 0, 'steel_dark')
    for s in (-1, 1):
        for i in range(8):
            kot(b, 0.02, 0.85, 0.12, s * 0.58, 0.45, -0.86 + 0.246 * i, shade('rust', b.rng.uniform(0.7, 1.1)), (0, 0, -s * 4))
        for y in (0.5, 0.85, 1.27):
            kot(b, 0.05, 0.05, 1.95, s * 0.61, y - 0.02, 0, 'steel_dark')
        for i in range(5):
            kot(b, 0.14, 0.82, 0.02, -0.44 + 0.22 * i, 0.45, s * 0.95, shade('rust', b.rng.uniform(0.7, 1.1)))
    return m


def rel():
    m = M('Rel')
    for z in (-0.75, -0.25, 0.25, 0.75):
        kot(m.b, 1.1, 0.05, 0.16, 0, 0, z, 'wood_dark', jit=0.006)
    for x in (-0.35, 0.35):
        kot(m.b, 0.08, 0.02, 2.0, x, 0.05, 0, 'rust')
        kot(m.b, 0.045, 0.04, 2.0, x, 0.07, 0, 'steel')
    return m


def konveyor():
    m = M('Konveyor')
    b = m.b
    kot(b, 0.72, 0.05, 2.0, 0, 0.3, 0, 'rubber', along=(1, 0, 0))
    for i in range(5):
        kot(b, 0.7, 0.03, 0.03, 0, 0.35, -0.8 + 0.4 * i, 'steel_dark')
    for x in (-0.42, 0.42):
        kot(b, 0.05, 0.3, 2.0, x, 0.25, 0, 'zinc', along=(0, 0, 1))
        kot(b, 0.07, 0.25, 0.07, x, 0, 0, 'steel_dark')
    return m


def panel_kontrol():
    m = M('Panel_Kontrol', 5)
    b = m.b
    kot(b, 1.6, 0.8, 0.55, 0, 0, 0, HIJAU)
    kot(b, 1.6, 0.45, 0.3, 0, 0.8, -0.12, HIJAU)
    for i in range(6):
        x = -0.62 + 0.2 * i
        lingkar_z(b, 0.08, 0.0315, 12, 'steel_dark', x, 1.06)
        lingkar_z(b, 0.068, 0.033, 12, KREM, x, 1.06, CAT)
        b.poly([(x + 0.02, 1.0, 0.034), (x + 0.06, 1.03, 0.034), (x + 0.064, 1.075, 0.034), (x + 0.03, 1.06, 0.034)], 'paint_red', mat=CAT)
        b.poly([(x - 0.006, 1.062, 0.035), (x + 0.0, 1.05, 0.035), (x + 0.056, 1.04, 0.035)], 'black', mat=CAT)
        kot(b, 0.03, 0.09, 0.03, x, 0.8, 0.14, 'paint_red' if i % 2 else 'steel', (-20, 0, 0))
    b.tube([(0.62, 1.05, 0.03), (0.62, 1.05, 0.1), (0.62, 1.08, 0.12)], 0.01, 5, 'steel')
    b.poly([(0.54, 0.86, 0.0315), (0.7, 0.86, 0.0315), (0.7, 0.94, 0.0315), (0.54, 0.94, 0.0315)], KREM, mat=CAT)
    return m


def jam_dinding():
    m = M('Jam_Dinding')
    b = m.b
    b.tube([(0, 0, 0), (0, 0, 0.07)], 0.25, 16, 'steel_dark', up=(0, 1, 0))
    lingkar_z(b, 0.225, 0.0715, 16, KREM, mat=CAT)
    for i in range(12):
        a = TAU * i / 12
        b.box((0.014, 0.045, 0.001), (math.sin(a) * 0.19, math.cos(a) * 0.19, 0.0725), (0, 0, -math.degrees(a)), 'black', mat=CAT)
    for nm, l, w in (('Jarum_Jam', 0.12, 0.012), ('Jarum_Menit', 0.18, 0.008)):
        j = m.part(nm, (0, 0, 0.075 + (0.003 if 'Menit' in nm else 0)))
        j.poly([(-w, -0.03, 0), (w, -0.03, 0), (0, l, 0)], 'black', mat=CAT)
    for p in ([(-0.2, 0.08), (-0.02, 0.02), (0.07, -0.21)], [(-0.02, 0.02), (0.15, 0.14)], [(-0.02, 0.02), (-0.12, -0.17)]):
        for i in range(len(p) - 1):
            a, c = V(*p[i], 0.082), V(*p[i + 1], 0.082)
            o = (c - a).cross(V(0, 0, 1)).normalized() * 0.0025
            b.poly([a - o, a + o, c], 'steel', mat=CAT, both=True)
    return m


def cerobong():
    m = M('Cerobong', 5)
    b = m.b
    ys = [0, 1.6, 3.2, 4.8, 6.4, 8.0, 9.3, 9.5]
    b.tube([(0.02 * i, y, 0) for i, y in enumerate(ys)], [0.5, 0.48, 0.46, 0.45, 0.43, 0.42, 0.41, 0.48], 12, lambda i, k: shade(mix('steel_dark', 'rust', b.rng.random() * 0.8), b.rng.uniform(0.8, 1.1)), along='axis')
    for a in range(3):
        t = TAU * a / 3 + 0.4
        tali(b, [(math.cos(t) * 0.42, 7.6, math.sin(t) * 0.42), (math.cos(t) * 4.2, 0, math.sin(t) * 4.2)], 0.012, 'steel_dark', 3)
    return m


def helm_bentuk(b, col='paint_yellow'):
    n = 10
    rg = [(1.0, 0.03), (0.96, 0.08), (0.75, 0.14), (0.35, 0.168), (0.05, 0.172)]
    b.tube([(0, y, 0) for _, y in rg], [0.13 * k for k, _ in rg], n, col, (False, True), along='axis', up=(1, 0, 0))
    b.tube([(0, 0.022, 0), (0, 0.034, 0)], [0.158, 0.135], n, shade(col, 0.85), (True, False), up=(1, 0, 0))
    b.tube([(0, 0.1, 0.125), (0, 0.165, 0.055), (0, 0.18, -0.03), (0, 0.12, -0.12)], 0.013, 4, shade(col, 1.1))


def helm():
    m = M('Helm')
    m.b.push((0, -0.14, 0.13), (-78, 0, 0))
    helm_bentuk(m.b)
    m.b.pop()
    return m


def rak_helm():
    m = M('Rak_Helm')
    b = m.b
    kot(b, 3.6, 0.1, 0.025, 0, -0.05, 0.0125, 'wood')
    for i in range(14):
        x = -1.69 + 0.26 * i
        b.tube([(x, 0.01, 0.02), (x, 0.0, 0.08), (x, 0.03, 0.1)], 0.008, 4, 'steel_dark')
    return m


def pipa():
    m = M('Pipa')
    m.b.tube([(0, 0, -1), (0, 0, 0.0), (0, 0, 1)], 0.09, 9, lambda i, k: shade(mix('zinc', 'rust', m.b.rng.random() * 0.6), 0.95), up=(0, 1, 0))
    for z in (-0.97, 0.97):
        m.b.tube([(0, 0, z - 0.03), (0, 0, z + 0.03)], 0.13, 9, 'steel_dark', up=(0, 1, 0))
    return m


# ================================================================ yard and sheds
def menara_air():
    m = M('Menara_Air', 21)
    b, r = m.b, m.b.rng
    for x in (-1, 1):
        for z in (-1, 1):
            b.tube([(x * 1.75, 0, z * 1.75), (x * 1.45, 6.45, z * 1.45)], 0.11, 6, 'wood_dark')
            kot(b, 0.45, 0.25, 0.45, x * 1.75, 0, z * 1.75, 'stone')
    for y0, y1 in ((0.4, 3.2), (3.4, 6.2)):
        k0, k1 = 1.73 - y0 * 0.046, 1.75 - y1 * 0.046
        for s in (-1, 1):
            for q in (-1, 1):
                tali(b, [(-q * k0, y0, s * k0), (q * k1, y1, s * k1)], 0.045, 'wood', 4)
                tali(b, [(s * k0, y0, -q * k0), (s * k1, y1, q * k1)], 0.045, 'wood', 4)
    papan(b, 4.0, 4.0, 6.55, 0.05, 14, 'wood_grey')
    for z in (-1.7, 0, 1.7):
        kot(b, 3.9, 0.16, 0.14, 0, 6.39, z, 'wood_dark')
    for (x0, z0, x1, z1) in ((-1.95, 1.95, -0.45, 1.95), (0.45, 1.95, 1.95, 1.95), (-1.95, -1.95, 1.95, -1.95), (-1.95, -1.95, -1.95, 1.95), (1.95, -1.95, 1.95, 1.95)):
        for y in (0.5, 0.95):
            tali(b, [(x0, 6.6 + y, z0), (x1, 6.6 + y, z1)], 0.03, 'wood', 4)
        n = max(int(math.hypot(x1 - x0, z1 - z0) / 1.0), 1)
        for i in range(n + 1):
            kot(b, 0.07, 0.97, 0.07, lerp(x0, x1, i / n), 6.6, lerp(z0, z1, i / n), 'wood_dark')
    b.tube([(0, 6.65, 0), (0, 7.4, 0), (0, 8.2, 0), (0, 8.9, 0)], 1.1, 16, lambda i, k: shade(mix('zinc', 'rust', r.random() ** 2), r.uniform(0.9, 1.05)))
    b.tube([(0, 8.9, 0), (0, 9.55, 0)], [1.25, 0.06], 16, 'rust', (True, True))
    b.tube([(1.0, 6.9, 0.9), (1.5, 6.3, 1.6), (1.7, 1.1, 1.85), (1.7, 0.4, 1.85), (1.7, 0.35, 2.3)], 0.05, 7, 'steel_dark')
    v = m.part('Keran', (1.7, 1.1, 1.95))
    q = [(math.cos(TAU * i / 10) * 0.13, math.sin(TAU * i / 10) * 0.13, 0.08) for i in range(11)]
    v.tube(q, 0.014, 5, 'paint_red')
    for i in range(3):
        a = TAU * i / 3
        tali(v, [(0, 0, 0.06), (math.cos(a) * 0.13, math.sin(a) * 0.13, 0.08)], 0.011, 'paint_red')
    v.tube([(0, 0, -0.06), (0, 0, 0.08)], 0.022, 6, 'steel', up=(0, 1, 0))
    return m


def kandang_ayam():
    m = M('Kandang_Ayam', 5)
    b = m.b
    kaki(b, 1.5, 0.45, 0.9, 0.07, 'wood_dark')
    papan(b, 1.6, 1.0, 0.42, 0.03, 5, 'wood_grey')
    for i in range(12):
        for z in (-0.46, 0.46):
            if z > 0 and 4 < i < 8:
                continue
            kot(b, 0.03, 0.6, 0.02, -0.74 + 0.135 * i, 0.45, z, shade('sack_dark', b.rng.uniform(0.8, 1.1)))
    for x in (-0.76, 0.76):
        for i in range(6):
            kot(b, 0.02, 0.6, 0.12, x, 0.45, -0.4 + 0.16 * i, shade('wood', b.rng.uniform(0.75, 1.1)))
    for s in (-1, 1):
        b.poly([(-0.85, 1.02, s * 0.6), (0.85, 1.02, s * 0.6), (0.85, 1.32, 0), (-0.85, 1.32, 0)][::s], 'rust', (0, 1, 0), both=True)
    kot(b, 0.3, 0.02, 0.8, 0, 0.2, 0.8, 'wood', (28, 0, 0))
    return m


def jemuran():
    m = M('Jemuran', 5)
    b = m.b
    for x in (-2, 2):
        b.tube([(x, 0, 0), (x * 0.99, 1.95, 0)], 0.04, 6, 'sack_dark')
        kot(b, 0.06, 0.06, 0.5, x, 1.88, 0, 'wood')
    tali(b, [(-2, 1.9, 0), (-1, 1.83, 0), (0, 1.81, 0), (1, 1.83, 0), (2, 1.9, 0)], 0.006)
    for x, w, h, c, lengan in ((-1.35, 0.5, 0.65, 'paint_white', 1), (-0.55, 0.5, 0.65, 'cloth', 1), (0.35, 0.8, 1.05, 'paint_red', 0), (1.35, 0.55, 0.5, 'paint_blue', 0)):
        y = 1.83
        sw = [0.0, 0.0, 0.07, 0.07]
        b.poly([(x - w / 2, y, 0), (x + w / 2, y, 0), (x + w / 2 - 0.02, y - h, 0.03), (x - w / 2 + 0.03, y - h, -0.02)][::-1], c, UP, sw[::-1], b.rng.random(), DAUN, True)
        if lengan:
            for s in (-1, 1):
                b.poly([(x + s * w / 2, y, 0), (x + s * (w / 2 + 0.12), y - 0.4, 0.02), (x + s * (w / 2 - 0.02), y - 0.42, 0.02)], shade(c, 0.85), UP, [0, 0.05, 0.05], 0.3, DAUN, True)
        elif h > 1:
            for i in range(3):
                b.poly([(x - w / 2 + 0.02, y - 0.25 - 0.27 * i, 0.012), (x + w / 2 - 0.02, y - 0.25 - 0.27 * i, 0.012), (x + w / 2 - 0.02, y - 0.31 - 0.27 * i, 0.012), (x - w / 2 + 0.02, y - 0.31 - 0.27 * i, 0.012)][::-1], KREM, UP, 0.02, 0.2, DAUN, True)
    return m


def sumur():
    m = M('Sumur', 5)
    b, r = m.b, m.b.rng
    n = 14
    for j in range(4):
        for i in range(n):
            a = TAU * (i + 0.5 * (j % 2)) / n
            b.box((0.31, 0.19, 0.15), (math.cos(a) * 0.67, 0.1 + 0.2 * j, math.sin(a) * 0.67), (0, 90 - math.degrees(a), 0), shade('stone', r.uniform(0.7, 1.05)), jit=0.008)
    b.poly([(math.cos(TAU * i / n) * 0.62, 0.25, -math.sin(TAU * i / n) * 0.62) for i in range(n)], 'black', (1, 0, 0))
    for x in (-0.72, 0.72):
        kot(b, 0.09, 2.0, 0.09, x, 0.0, 0, 'wood_dark')
    b.tube([(-0.78, 1.75, 0), (0.78, 1.75, 0)], 0.05, 7, 'wood')
    for s in (-1, 1):
        b.poly([(-0.95, 1.95, s * 0.55), (0.95, 1.95, s * 0.55), (0.95, 2.3, 0), (-0.95, 2.3, 0)][::s], 'rust', (0, 1, 0), both=True)
    t = m.part('Timba', (0, 1.72, 0))
    tali(t, [(0, 0, 0.05), (0, -0.62, 0.05)], 0.008)
    t.tube([(0, -0.9, 0.05), (0, -0.64, 0.05)], [0.1, 0.13], 8, 'zinc', along='ring')
    return m


def sawit_muda():
    m = M('Sawit_Muda', 14)
    b, r = m.b, m.b.rng
    b.tube([(0, 0, 0), (0, 0.18, 0), (0, 0.34, 0)], [0.16, 0.15, 0.06], 8, 'trunk_dark')
    for i in range(11):
        yaw, a, ln = i * 137.5, math.radians(78 - 5 * i), 1.35 - 0.03 * i
        b.push((0, 0.28, 0), (0, yaw, 0))
        p, y, z = [], 0.0, 0.0
        for k in range(5):
            p.append(V(0, y, z))
            t = a - math.radians(70) * (k / 4) ** 1.3
            y += math.sin(t) * ln / 4
            z += math.cos(t) * ln / 4
        b.tube(p, [0.02, 0.016, 0.012, 0.008, 0.003], 3, 'rib', (False, False), up=(1, 0, 0), mat=DAUN)
        c = mix('frond_new', 'frond', i / 10)
        for k in range(1, 5):
            for s in (-1, 1):
                for h in (0, 0.5):
                    q = p[k].lerp(p[min(k + 1, 4)], h)
                    d = (p[min(k + 1, 4)] - p[k - 1]).normalized()
                    e = q + (V(s, 0, 0) + d + V(0, -0.2, 0)).normalized() * (0.42 - 0.06 * k)
                    b.poly([q, q.lerp(e, 0.45) + d * 0.03, e], c if s < 0 else shade(c, 0.7), e - q, [0.01, 0.03, 0.06], r.random(), DAUN, True)
        b.pop()
    kot(b, 0.03, 0.52, 0.03, 0.45, 0, 0.43, 'wood')
    kot(b, 0.18, 0.1, 0.006, 0.45, 0.45, 0.45, 'zinc', mat=CAT)
    return m


def karung_di(b, x, y, z, yaw=0.0, col='sack', w=0.85, h=0.24, d=0.5):
    b.push((x, y + h / 2, z), (0, yaw, 0))
    b.box((w * 0.82, h, d), (0, 0, 0), (0, 0, 0), col, (1, 0, 0), (0.86, 0.8), 0.09, None, 0.015)
    for s in (-1, 1):
        b.box((w * 0.11, h * 0.4, d * 0.75), (s * w * 0.45, -h * 0.05, 0), (0, 0, 0), shade(col, 0.85), jit=0.01)
    b.poly([(-0.18, h / 2 + 0.018, 0.08), (0.18, h / 2 + 0.018, 0.08), (0.18, h / 2 + 0.018, -0.02), (-0.18, h / 2 + 0.018, -0.02)], HIJAU, mat=CAT)
    b.pop()


def palet(name, lapis):
    def f():
        m = M(name, lapis)
        b = m.b
        for x in (-0.5, 0, 0.5):
            kot(b, 0.1, 0.08, 1.0, x, 0, 0, 'wood_dark')
        papan(b, 1.2, 1.0, 0.08, 0.03, 6, 'wood_grey')
        t = (0.9 if lapis > 2 else 0.45) - 0.11
        for j in range(lapis):
            for i in (-1, 1):
                if j % 2:
                    karung_di(b, i * 0.28, 0.11 + t / lapis * j, 0, 90, 'sack', 1.0, t / lapis, 0.56)
                else:
                    karung_di(b, 0, 0.11 + t / lapis * j, i * 0.24, 0, 'sack', 1.18, t / lapis, 0.47)
        return m
    return f


def rak_gudang():
    m = rak('Rak_Gudang', 2.4, 2.6, 0.8, [0.1, 0.95, 1.8, 2.6], 'wood_dark', False, 0.06)
    b = m.b
    for z in (-0.39,):
        tali(b, [(-1.15, 0.1, z), (1.15, 2.5, z)], 0.025, 'steel_dark')
    for x, y, c in ((-0.8, 0.95, 'paint_blue'), (-0.45, 0.95, 'rust'), (0.75, 1.8, 'zinc')):
        b.tube([(x, y, -0.1), (x, y + 0.3, -0.1)], 0.13, 9, c, along='ring')
    return m


def gerobak():
    m = M('Gerobak', 5)
    b = m.b
    b.tube([(-0.04, 0.2, 0.55), (0.04, 0.2, 0.55)], 0.2, 12, 'rubber', along='ring')
    for x in (-0.22, 0.22):
        b.tube([(x * 0.4, 0.2, 0.58), (x, 0.36, 0.2), (x * 1.25, 0.55, -0.75)], 0.02, 5, 'steel_dark')
        b.tube([(x, 0.38, -0.2), (x, 0, -0.3)], 0.018, 5, 'steel_dark')
    q0 = [(-0.2, 0.36, 0.35), (0.2, 0.36, 0.35), (0.2, 0.36, -0.25), (-0.2, 0.36, -0.25)]
    q1 = [(-0.33, 0.68, 0.62), (0.33, 0.68, 0.62), (0.33, 0.62, -0.42), (-0.33, 0.62, -0.42)]
    b.poly(q0, 'rust', (0, 0, 1), both=True)
    for i in range(4):
        k = (i + 1) % 4
        b.poly([q0[i], q0[k], q1[k], q1[i]], shade(mix('zinc', 'rust', 0.4), b.rng.uniform(0.85, 1.1)), (1, 0, 0), both=True)
    return m


def karung():
    m = M('Karung')
    karung_di(m.b, 0, 0, 0)
    return m


def timbangan():
    m = M('Timbangan')
    b = m.b
    kot(b, 0.6, 0.12, 0.7, 0, 0.03, 0.08, 'steel_dark')
    kot(b, 0.54, 0.02, 0.62, 0, 0.15, 0.08, 'steel')
    kot(b, 0.1, 0.95, 0.08, 0, 0.1, -0.35, HIJAU)
    kot(b, 0.56, 0.05, 0.03, 0.06, 1.05, -0.35, 'steel')
    kot(b, 0.05, 0.1, 0.05, 0.12, 1.02, -0.35, '#b98a3a')
    b.tube([(0.3, 1.05, -0.35), (0.3, 0.85, -0.35)], 0.05, 8, '#b98a3a', along='ring')
    return m


def meja_timbang():
    return meja('Meja_Timbang', 1.2, 0.76, 0.65, 'wood', 0.035, 1, 3)


def papan_kunci():
    m = M('Papan_Kunci')
    b = m.b
    kot(b, 0.6, 0.4, 0.025, 0, -0.2, 0.0125, JATI)
    for i in range(6):
        x = -0.25 + 0.1 * i
        b.tube([(x, 0.05, 0.02), (x, 0.045, 0.05), (x, 0.065, 0.055)], 0.004, 4, 'steel')
        kot(b, 0.07, 0.03, 0.002, x, 0.1, 0.0255, KREM, mat=CAT)
    return m


# ================================================================ what he sets against you
def jerat():
    m = M('Jerat', 5)
    t = m.part('Tali')
    tali(t, [(math.cos(TAU * i / 14) * 0.35, 0.02 + 0.015 * (i % 3), math.sin(TAU * i / 14) * 0.35) for i in range(15)], 0.012, 'rope', 5)
    tali(t, [(0.35, 0.02, 0), (0.5, 0.06, 0), (0.62, 0.1, 0)], 0.01)
    s = m.part('Tongkat', (0.75, 0, 0))
    s.tube([(0, 0, 0), (0.05, 0.45, 0), (-0.03, 0.78, 0), (-0.13, 0.9, 0)], [0.022, 0.018, 0.012, 0.007], 5, 'frond_dark')
    tali(s, [(-0.13, 0.9, 0), (-0.13, 0.1, 0)], 0.006)
    for x, z in ((0.33, 0.12), (-0.2, 0.3), (-0.28, -0.22), (0.1, -0.35)):
        kot(m.b, 0.025, 0.09, 0.025, x, 0, z, 'wood')
    return m


def kaleng():
    m = M('Kaleng', 5)
    b = m.b
    q = lambda x: -0.25 * (1 - (x / 0.7) ** 2)
    tali(b, [(x, q(x), 0) for x in (-0.7, -0.4, -0.1, 0.2, 0.5, 0.7)], 0.004)
    for i, c in enumerate(('zinc', 'paint_red', 'zinc', 'paint_blue', 'rust')):
        x = -0.45 + 0.225 * i
        b.tube([(x, q(x) - 0.13, 0), (x + 0.01, q(x) - 0.02, 0.01)], 0.036, 8, lambda i2, k, c=c: c if k % 4 else 'steel', along='ring')
    return m


def lonceng():
    m = M('Lonceng')
    b = m.b
    b.tube([(0, 0, 0), (0, 0.03, 0.04), (0, 0.02, 0.09), (0, -0.01, 0.1)], 0.005, 4, 'steel')
    b.tube([(0, -0.02, 0.1), (0, -0.05, 0.1), (0, -0.085, 0.1), (0, -0.1, 0.1)], [0.012, 0.03, 0.036, 0.047], 9, '#c79a48', along='ring')
    b.blob(0.011, (0, -0.105, 0.1), 1, 'steel_dark')
    return m


def gembok():
    m = M('Gembok')
    R.gembok(m.b)
    return m


def rantai_gerbang():
    m = M('Rantai_Gerbang', 5)
    b = m.b
    for i in range(17):
        x = -0.52 + 0.065 * i
        y = -0.12 * (1 - (x / 0.52) ** 2)
        b.push((x, y, 0.04), (90 * (i % 2), 0, 0))
        b.tube([(math.cos(TAU * k / 6) * 0.045, math.sin(TAU * k / 6) * 0.026, 0) for k in range(7)], 0.0095, 4, 'steel')
        b.pop()
    b.push((0, -0.24, 0.05))
    R.gembok(b)
    b.pop()
    return m


def papan_tulis_tangan():
    m = M('Papan_Tulis_Tangan', 5)
    b = m.b
    kot(b, 0.07, 1.3, 0.05, 0, 0, -0.03, 'wood_dark', jit=0.006)
    for i in range(3):
        kot(b, 0.9, 0.16, 0.022, 0, 0.75 + 0.17 * i, 0.01, shade('wood_grey', b.rng.uniform(0.85, 1.1)), jit=0.008)
    b.push((0, 1.0, 0.027), (0, 0, 2))
    b.text('PULANG', 0.17, 'paint_white', mat=CAT)
    b.pop()
    return m


def ayam():
    m = M('Ayam', 8)
    b = m.b
    for s in (-1, 1):
        b.tube([(s * 0.03, 0.12, 0), (s * 0.03, 0.01, 0.01)], 0.006, 4, 'paint_yellow')
        kot(b, 0.035, 0.008, 0.06, s * 0.03, 0, 0.02, 'paint_yellow')
    b.blob(0.095, (0, 0.18, 0), 1, 'rust', (0.85, 0.85, 1.25), 0.06, (0, 0, 1))
    for i in range(4):
        b.poly([(0.015 * (i - 1.5), 0.2, -0.09), (0.03 * (i - 1.5), 0.32 - 0.02 * abs(i - 1.5), -0.19), (0.02 * (i - 1.5), 0.2, -0.13)], 'black' if i % 2 else 'rust', (0, 1, 0), both=True)
    for s, nm in ((-1, 'SayapKi'), (1, 'SayapKa')):
        w = m.part(nm, (s * 0.07, 0.21, 0.02))
        w.poly([(0, 0, 0.05), (s * 0.02, -0.07, 0.0), (s * 0.015, -0.03, -0.11)], 'soil_dark', (0, 0, 1), both=True)
    k = m.part('Kepala', (0, 0.22, 0.08))
    k.tube([(0, 0, 0), (0, 0.07, 0.03), (0, 0.12, 0.035)], [0.045, 0.03, 0.025], 6, 'rust')
    k.poly([(-0.008, 0.11, 0.05), (0.008, 0.11, 0.05), (0, 0.105, 0.085)], 'paint_yellow', both=True)
    k.poly([(0, 0.13, 0.06), (0, 0.16, 0.05), (0, 0.15, 0.03), (0, 0.165, 0.02), (0, 0.13, 0.01)], 'paint_red', both=True)
    return m


SEMUA = [kursi, kursi_goyang, kursi_rotan, meja_tamu, meja_makan, piring_set, meja_kerja, mesin_tik, rak_buku, lemari, ranjang, kompor, meja_dapur,
         rak_dapur, bak_mandi, jam_berdiri, karpet, guci, kayu_bakar, radio, ember, botol, panci, kardus, koper, pelita, foto_regu, foto_anak, foto_kecil,
         papan_nama, kunci_besar, kunci_kecil, gunting_besi, engkol_lepas, kertas, amplop, buku, buku_terbuka, resi, foto_lepas, layangan, sandal,
         lambda: tangga_dari('Tangga_Loteng', 3.05, 0.6), lambda: tangga_dari('Tangga_Panjat', 1.0, 0.5, 'steel_dark', 0.333),
         ketel, ketel_utuh, tabung_rebus, lori, rel, konveyor, panel_kontrol, jam_dinding, cerobong, helm, rak_helm, pipa,
         menara_air, kandang_ayam, jemuran, sumur, sawit_muda, palet('Palet_Pupuk', 3), palet('Palet_Rendah', 1), rak_gudang, gerobak, karung, timbangan,
         meja_timbang, papan_kunci, jerat, kaleng, lonceng, gembok, rantai_gerbang, papan_tulis_tangan, ayam]

if __name__ == '__main__':
    pilih = [n for a in sys.argv if a.startswith('--only=') for n in a[7:].split(',')]
    for f in SEMUA:
        reset()
        m = f()
        if pilih and m.name not in pilih:
            continue
        isi = [p for p in m.parts if p.faces]
        report(m.name, *isi)
        obs = []
        for p in isi:
            used = sorted(set(p.fmat))
            p.fmat = [used.index(i) for i in p.fmat]
            ob = p.to_object([MATS[i] for i in used])
            ob.location = g2b(p.at)
            obs.append(ob)
        export(os.path.join(out_dir(), 'Rumah', m.name + '.gltf'), obs)
