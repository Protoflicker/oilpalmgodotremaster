"""What the fourteen men left in their rooms on 17 August 1998, and the small things the story needs.

    blender -b --factory-startup --python art_src/blender/kamar.py -- --only=Kalender,Gitar
Same rules as perabot.py: y is up and the front faces +z. The origin is where the thing stands; for a thing on a
wall it is the middle of its back, and for a thing on a hook it is the hook."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from perabot import *  # noqa: E402,F403
from halaman import beam, bamboo, disc, facing, links, prism, rope, turn  # noqa: E402

MERAH_TUA, UNGU, BIRU_MUDA = '#7f2c22', '#6a4a63', '#8fb0b5'


def datar(b, pts, z, col, along=(1, 0, 0), mat=CAT):
    """A painted shape on something that faces +z."""
    facing(b, [(x, y, z) for x, y in pts], (0, 0, 1), col, along, mat=mat)


def alas(b, pts, y, col, along=(1, 0, 0), mat=CAT):
    """A painted shape lying on the floor."""
    facing(b, [(x, y, z) for x, z in pts], (0, 1, 0), col, along, mat=mat)


def segi(b, x0, x1, y0, y1, z, col, along=(1, 0, 0), mat=CAT):
    datar(b, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], z, col, along, mat)


# ================================================================ on the walls
def kalender():
    """August 1998, a gift from a shop. The sixteenth is the last day crossed off; the seventeenth has a ring round it."""
    m = M('Kalender', 17)
    b, r = m.b, m.b.rng
    kot(b, 0.34, 0.5, 0.006, 0, -0.25, 0.003, 'paint_white', mat=CAT)
    b.tube([(-0.05, 0.248, 0.004), (0, 0.285, 0.006), (0.05, 0.248, 0.004)], 0.002, 3, 'rope')
    stud_z(b, 0, 0.285, 0.0)
    z = 0.0066
    segi(b, -0.155, 0.155, 0.045, 0.235, z, BIRU_MUDA)
    segi(b, -0.155, 0.155, 0.045, 0.115, z + 0.0002, 'paint_blue')
    datar(b, [(-0.155, 0.115), (-0.08, 0.15), (-0.02, 0.122), (0.05, 0.165), (0.155, 0.115)], z + 0.0004, 'frond_dark')
    datar(b, [(-0.075, 0.082), (0.045, 0.082), (0.03, 0.062), (-0.06, 0.062)], z + 0.0006, 'paint_red')
    datar(b, [(-0.012, 0.088), (0.052, 0.09), (-0.008, 0.19)], z + 0.0006, 'paint_white')
    datar(b, [(-0.018, 0.088), (-0.055, 0.092), (-0.016, 0.165)], z + 0.0006, 'sack')
    segi(b, -0.155, 0.155, 0.004, 0.036, z, 'paint_red')
    b.push((0, 0.02, z + 0.0004))
    b.text('AGUSTUS 1998', 0.019, 'paint_white', mat=CAT)
    b.pop()
    cw, ch = 0.0435, 0.0355
    for hari in range(1, 32):
        k = hari + 5                                     # the first of August 1998 was a Saturday, the last column
        x, y = -0.1305 + cw * (k % 7), -0.026 - ch * (k // 7)
        b.push((x, y, z))
        b.text(str(hari), 0.0145, 'paint_red' if k % 7 == 0 or hari == 17 else 'cloth_dark', mat=CAT)
        b.pop()
        if hari <= 16:
            for s in (-1, 1):
                a, w = V(-0.014, -0.0125 * s), 0.0011
                q = [(-0.015, -0.012 * s - w), (0.015 + r.uniform(-0.002, 0.003), 0.012 * s - w), (0.015, 0.012 * s + w), (-0.015, -0.012 * s + w)]
                datar(b, [(x + px, y + py) for px, py in q], z + 0.0006, 'paint_blue_dark')
        elif hari == 17:
            n = 12
            for i in range(n):
                a0, a1 = TAU * i / n, TAU * (i + 0.8) / n
                rx, ry = 0.0205, 0.0165
                datar(b, [(x + math.cos(a0) * rx, y + math.sin(a0) * ry), (x + math.cos(a1) * rx, y + math.sin(a1) * ry),
                          (x + math.cos(a1) * rx * 0.88, y + math.sin(a1) * ry * 0.86), (x + math.cos(a0) * rx * 0.88, y + math.sin(a0) * ry * 0.86)], z + 0.0008, 'paint_red')
    return m


def stud_z(b, x, y, z, r=0.005, col='steel'):
    b.tube([(x, y, z - 0.004), (x, y, z + 0.016)], [r * 0.5, r], 5, col, up=(0, 1, 0))


def baju(name, col, motif='', saku=True, seed=3):
    """A shirt on a wire hanger on a nail."""
    def f():
        m = M(name, seed)
        b, r = m.b, m.b.rng
        stud_z(b, 0, 0.0, 0.0)
        b.tube([(0, 0.0, 0.016), (0.022, 0.012, 0.03), (0.026, -0.014, 0.04), (0, -0.05, 0.06)], 0.0028, 4, 'steel', up=(0, 0, 1))
        b.tube([(-0.2, -0.128, 0.06), (0, -0.05, 0.06), (0.2, -0.128, 0.06)], 0.0032, 4, 'steel', up=(0, 0, 1))
        dep = [(-0.215, -0.13), (-0.07, -0.078), (0.0, -0.13), (0.07, -0.078), (0.215, -0.13), (0.195, -0.4), (0.21, -0.74), (0.0, -0.755), (-0.205, -0.73), (-0.19, -0.42)]
        muka = [0.075, 0.09, 0.095, 0.09, 0.075, 0.105, 0.115, 0.125, 0.118, 0.102]
        n = len(dep)
        c = V(0, -0.45, 0.13)
        for i in range(n):
            j = (i + 1) % n
            p, q = V(dep[i][0], dep[i][1], muka[i]), V(dep[j][0], dep[j][1], muka[j])
            facing(b, [p, q, c], (0, 0, 1), shade(col, 1.0 + 0.07 * ((i % 3) - 1)), UP)
            bp, bq = V(p.x, p.y, 0.028), V(q.x, q.y, 0.028)
            facing(b, [p, q, bq, bp], ((p + q) / 2 - V(0, -0.42, (p.z + 0.028) / 2)), shade(col, 0.72), UP)
        for s in (-1, 1):                                # sleeves, collar
            b.tube([(s * 0.2, -0.15, 0.055), (s * 0.262, -0.27, 0.06), (s * 0.275, -0.38, 0.07)], [0.062, 0.066, 0.07], 6, lambda i, k: shade(col, 0.95 if k % 2 else 0.78), flat=0.6, up=(0, 0, 1), cap_col='cloth_dark')
            facing(b, [(0, -0.128, 0.1), (s * 0.072, -0.074, 0.094), (s * 0.095, -0.13, 0.108), (s * 0.03, -0.17, 0.118)], (0, 0, 1), shade(col, 1.14), (1, 0, 0), shade(col, 0.6))
        for i in range(6):
            kot(b, 0.011, 0.011, 0.004, 0.004, -0.2 - 0.088 * i, 0.127 + 0.002 * min(i, 3), KREM, mat=CAT)
        z = 0.1325
        if motif == 'kotak':
            for x in (-0.15, -0.09, 0.09, 0.15):
                b.poly([(x - 0.006, -0.72, 0.121), (x + 0.006, -0.72, 0.121), (x * 0.95 + 0.006, -0.2, 0.119), (x * 0.95 - 0.006, -0.2, 0.119)], shade(col, 0.6), UP, mat=CAT)
            for y in (-0.28, -0.4, -0.52, -0.64):
                for s in (-1, 1):
                    q = [(s * 0.012, y, z), (s * 0.185, y, 0.113), (s * 0.185, y - 0.011, 0.113), (s * 0.012, y - 0.011, z)]
                    b.poly(q if s < 0 else q[::-1], KREM, mat=CAT)
        elif motif == 'batik':
            for j in range(6):
                for i in range(6):
                    x, y = -0.165 + 0.066 * i + 0.033 * (j % 2), -0.24 - 0.088 * j
                    if abs(x) < 0.02 or abs(x) > 0.18:
                        continue
                    zz = 0.133 - abs(x) * 0.085
                    b.poly([(x, y - 0.03, zz), (x + 0.018, y, zz), (x, y + 0.03, zz), (x - 0.018, y, zz)], 'sack' if (i + j) % 2 else 'wood_dark', mat=CAT)
        if saku:
            b.poly([(0.05, -0.33, 0.129), (0.13, -0.33, 0.122), (0.13, -0.245, 0.12), (0.05, -0.245, 0.126)], shade(col, 0.82), mat=CAT)
        if motif == 'kerja':                             # the company's work shirt: name tape and a stripe that shines
            b.poly([(-0.135, -0.275, 0.122), (-0.045, -0.275, 0.13), (-0.045, -0.25, 0.128), (-0.135, -0.25, 0.12)], KREM, mat=CAT)
            for s in (-1, 1):
                q = [(s * 0.012, -0.47, 0.1345), (s * 0.19, -0.47, 0.114), (s * 0.19, -0.505, 0.114), (s * 0.012, -0.505, 0.1345)]
                b.poly(q if s < 0 else q[::-1], 'paint_yellow', mat=CAT)
        return m
    f.__name__ = name
    return f


def cermin():
    m = M('Cermin', 4)
    b = m.b
    kot(b, 0.27, 0.39, 0.008, 0, -0.195, 0.004, 'steel_dark')
    segi(b, -0.13, 0.13, -0.19, 0.19, 0.0085, mix('glass', 'paint_white', 0.42))
    datar(b, [(-0.1, -0.19), (-0.03, -0.19), (0.12, 0.12), (0.12, 0.19), (0.09, 0.19)], 0.0089, mix('glass', 'paint_white', 0.68))
    for x in (-1, 1):
        kot(b, 0.022, 0.42, 0.022, x * 0.139, -0.21, 0.011, '#a3476a')
    for y in (-0.21, 0.188):
        kot(b, 0.3, 0.022, 0.024, 0, y, 0.012, '#a3476a')
    kot(b, 0.075, 0.026, 0.006, 0.075, -0.165, 0.028, 'black', (0, 0, 14))      # his comb, pushed behind the rim
    for i in range(8):
        kot(b, 0.004, 0.022, 0.004, 0.044 + 0.009 * i, -0.187 + 0.0022 * i, 0.028, 'black', (0, 0, 14))
    stud_z(b, 0, 0.215, 0.0)
    return m


def sangkar():
    """An empty bird cage. The little door hangs open."""
    m = M('Sangkar', 9)
    b = m.b
    b.tube([(0, 0.0, 0), (0.014, -0.014, 0), (0, -0.03, 0), (0, -0.05, 0)], 0.003, 4, 'steel', up=(0, 0, 1))
    rr, y0, y1 = 0.15, -0.46, -0.17
    turn(b, (0, y0, 0), (0, 1, 0), [(0, 0.0), (rr + 0.012, 0.0), (rr + 0.012, 0.03), (rr - 0.006, 0.03), (rr - 0.006, 0.01), (0, 0.01)], 14, lambda i, k: 'husk' if k % 2 else 'sack_dark')
    for y in (y0 + 0.15, y1):
        b.tube([(math.cos(TAU * k / 14) * rr, y, math.sin(TAU * k / 14) * rr) for k in range(15)], 0.0042, 3, 'husk', (False, False), up=UP)
    for k in range(18):
        a = TAU * (k + 0.5) / 18
        if k in (4,):
            continue
        c, s = math.cos(a), math.sin(a)
        b.tube([(c * rr, y0 + 0.02, s * rr), (c * rr, y1, s * rr), (c * rr * 0.72, -0.085, s * rr * 0.72), (c * 0.012, -0.052, s * 0.012)], 0.0026, 3, 'sack' if k % 2 else 'rope', (False, False))
    b.blob(0.018, (0, -0.05, 0), 1, 'paint_red', jit=0.0)
    b.tube([(-rr * 0.9, y0 + 0.13, 0), (rr * 0.9, y0 + 0.13, 0)], 0.005, 4, 'wood_dark')
    b.lathe([(0.02, y0 + 0.03), (0.026, y0 + 0.055)], 7, 'paint_blue')
    p = m.part('Pintu', (rr * math.cos(TAU * 4 / 18), y0 + 0.03, rr * math.sin(TAU * 4 / 18)))
    p.push((0, 0, 0), (0, -150, 0))
    for y in (0.0, 0.11):
        p.tube([(0, y, 0), (0.058, y, 0)], 0.0032, 3, 'husk')
    for x in (0.0, 0.019, 0.038, 0.057):
        p.tube([(x, 0, 0), (x, 0.11, 0)], 0.0026, 3, 'sack')
    p.pop()
    return m


# ================================================================ on the floor and on the crates
def truk_mainan():
    """A lorry cut from a plank with a knife, wheels from an old sandal."""
    m = M('Truk_Mainan', 5)
    b = m.b
    kot(b, 0.1, 0.022, 0.27, 0, 0.032, -0.005, 'wood', jit=0.002)
    kot(b, 0.1, 0.075, 0.07, 0, 0.054, 0.09, 'paint_red', jit=0.002)
    kot(b, 0.084, 0.03, 0.052, 0, 0.129, 0.086, 'paint_red', jit=0.002)
    segi(b, -0.036, 0.036, 0.088, 0.12, 0.1262, KREM)
    for s in (-1, 1):
        kot(b, 0.008, 0.045, 0.15, s * 0.046, 0.054, -0.06, 'paint_yellow', jit=0.0015)
        kot(b, 0.014, 0.012, 0.004, s * 0.032, 0.064, 0.126, 'paint_yellow', mat=CAT)
    kot(b, 0.1, 0.04, 0.008, 0, 0.054, -0.136, 'paint_yellow', jit=0.0015)
    for z in (0.085, -0.085):
        b.tube([(-0.064, 0.03, z), (0.064, 0.03, z)], 0.005, 4, 'steel_dark')
        for s in (-1, 1):
            b.tube([(s * 0.052, 0.03, z), (s * 0.068, 0.03, z)], 0.03, 9, 'paint_blue' if s > 0 else 'rubber', along='ring', cap_col='paint_white', jit=0.04)
    tali(b, [(0, 0.04, 0.13), (0.03, 0.006, 0.18), (-0.01, 0.004, 0.24), (0.06, 0.004, 0.29)], 0.0025, 'rope', 3)
    return m


def bola():
    """The barracks football: the corners of the black patches fall on the twelve points of the solid."""
    import bmesh
    m = M('Bola', 6)
    b = m.b
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=0.108)
    lima = {v.index for v in bm.verts if len(v.link_edges) == 5}
    ids = {v.index: b.vert((v.co.x, v.co.z + 0.106, -v.co.y)) for v in bm.verts}
    for f in bm.faces:
        hitam = any(v.index in lima for v in f.verts)
        c = 'cloth_dark' if hitam else mix('sack', 'soil', 0.18 + 0.25 * (f.calc_center_median().z < -0.02))
        b.face([ids[v.index] for v in f.verts], c, (1, 0, 0))
    bm.free()
    return m


def sajadah():
    m = M('Sajadah', 8)
    b = m.b
    w, d = 0.31, 0.53
    kot(b, w * 2, 0.007, d * 2, 0, 0, 0, MERAH_TUA, along=(0, 0, 1))
    y = 0.0076
    alas(b, [(-w + 0.03, -d + 0.03), (w - 0.03, -d + 0.03), (w - 0.03, d - 0.03), (-w + 0.03, d - 0.03)], y, 'sack_dark', (0, 0, 1))
    alas(b, [(-w + 0.045, -d + 0.045), (w - 0.045, -d + 0.045), (w - 0.045, d - 0.045), (-w + 0.045, d - 0.045)], y + 0.0004, HIJAU, (0, 0, 1))
    alas(b, [(-0.19, d - 0.08), (-0.19, -0.2), (-0.13, -0.32), (0, -0.43), (0.13, -0.32), (0.19, -0.2), (0.19, d - 0.08)], y + 0.0008, 'sack_dark', (0, 0, 1))
    alas(b, [(-0.175, d - 0.095), (-0.175, -0.19), (-0.12, -0.3), (0, -0.4), (0.12, -0.3), (0.175, -0.19), (0.175, d - 0.095)], y + 0.0012, MERAH_TUA, (0, 0, 1))
    alas(b, [(-0.018, 0.12), (0.018, 0.12), (0.028, -0.1), (0, -0.2), (-0.028, -0.1)], y + 0.0016, 'paint_yellow', (0, 0, 1))
    for z in (-d, d):
        for i in range(21):
            x = -w + 0.03 * i + 0.005
            alas(b, [(x, z), (x + 0.012, z), (x + 0.01, z + math.copysign(0.035, z)), (x + 0.002, z + math.copysign(0.035, z))], 0.003, KREM, (0, 0, 1))
    return m


def gitar():
    """Leaning back against whatever stands behind it. Two strings are gone."""
    m = M('Gitar', 12)
    b = m.b
    b.push((0, 0, 0.05), (-9, 0, 0))
    kiri = [(0.0, 0.0), (0.1, 0.012), (0.165, 0.06), (0.188, 0.14), (0.17, 0.215), (0.125, 0.275), (0.118, 0.315), (0.138, 0.375), (0.13, 0.44), (0.085, 0.482), (0.03, 0.49)]
    luar = kiri + [(-x, y) for x, y in reversed(kiri[1:])]
    muka, belakang = 0.045, -0.045
    facing(b, [(x, y, muka) for x, y in luar], (0, 0, 1), '#b9793f', (0, 1, 0))
    facing(b, [(x, y, belakang) for x, y in luar], (0, 0, -1), JATI, (0, 1, 0))
    for i in range(len(luar)):
        (x0, y0), (x1, y1) = luar[i], luar[(i + 1) % len(luar)]
        facing(b, [(x0, y0, belakang), (x1, y1, belakang), (x1, y1, muka), (x0, y0, muka)], (y1 - y0, x0 - x1, 0), JATI_TUA, (x1 - x0, y1 - y0, 0))
    lingkar_z(b, 0.052, muka + 0.0008, 12, 'wood_dark', 0, 0.33, CAT)
    lingkar_z(b, 0.043, muka + 0.0014, 12, 'black', 0, 0.33, CAT)
    kot(b, 0.13, 0.022, 0.012, 0, 0.115, muka + 0.005, 'wood_dark')
    datar(b, [(0.06, 0.16), (0.13, 0.13), (0.15, 0.2), (0.08, 0.225)], muka + 0.0008, 'paint_red')      # a sticker
    kot(b, 0.046, 0.42, 0.028, 0, 0.45, muka - 0.004, 'wood_dark')
    for i in range(8):
        kot(b, 0.047, 0.003, 0.003, 0, 0.52 + 0.043 * i, muka + 0.011, 'steel')
    kot(b, 0.066, 0.115, 0.018, 0, 0.868, muka - 0.012, JATI, (-10, 0, 0))
    for i in range(3):
        for s in (-1, 1):
            b.tube([(s * 0.032, 0.89 + 0.032 * i, muka - 0.016), (s * 0.056, 0.89 + 0.032 * i, muka - 0.016)], [0.004, 0.008], 5, 'steel')
    for i in range(6):
        if i in (1, 4):
            continue
        x = -0.018 + 0.0072 * i
        b.tube([(x * 1.5, 0.125, muka + 0.013), (x, 0.87, muka + 0.014)], 0.0009, 3, 'steel')
    b.tube([(-0.012, 0.13, muka + 0.012), (0.03, 0.17, muka + 0.05), (0.07, 0.13, muka + 0.06), (0.05, 0.08, muka + 0.04)], 0.0009, 3, 'steel')
    b.pop()
    return m


def kompor_minyak():
    m = M('Kompor_Minyak', 5)
    b = m.b
    b.putar([(0, 0.05), (0.125, 0.05), (0.135, 0.075), (0.13, 0.13), (0.09, 0.15), (0.09, 0.225), (0.075, 0.225), (0.075, 0.16), (0, 0.16)], 12, lambda i, k: HIJAU if i < 4 else ('steel_dark' if k % 2 else 'steel'))
    for k in range(4):
        a = TAU * (k + 0.5) / 4
        c, s = math.cos(a), math.sin(a)
        b.tube([(c * 0.13, 0.0, s * 0.13), (c * 0.125, 0.19, s * 0.125), (c * 0.13, 0.27, s * 0.13), (c * 0.03, 0.276, s * 0.03)], 0.007, 4, 'steel_dark')
    b.tube([(math.cos(TAU * k / 12) * 0.13, 0.252, math.sin(TAU * k / 12) * 0.13) for k in range(13)], 0.005, 4, 'steel_dark', (False, False), up=UP)
    b.tube([(0.12, 0.12, 0.03), (0.17, 0.12, 0.045)], [0.006, 0.006], 4, 'steel')
    b.tube([(0.165, 0.12, 0.043), (0.18, 0.12, 0.048)], 0.018, 7, 'black', along='ring')
    b.tube([(-0.09, 0.135, 0.06), (-0.09, 0.155, 0.06)], 0.018, 7, 'paint_red', along='ring')
    return m


def raut_bambu():
    """A kite in the making: split bamboo, a knife, coloured paper and a tin wound with string."""
    m = M('Raut_Bambu', 15)
    b, r = m.b, m.b.rng
    alas(b, [(-0.38, -0.27), (0.33, -0.3), (0.38, 0.22), (-0.34, 0.28)], 0.002, 'sack', (0, 0, 1))
    for i in range(7):                                    # columns of print
        x = -0.3 + 0.095 * i
        alas(b, [(x, -0.22), (x + 0.07, -0.222), (x + 0.075, 0.16), (x + 0.004, 0.165)], 0.0026, mix('sack', 'cloth', 0.35), (1, 0, 0))
    b.push((-0.09, 0.012, 0.0), (0, 24, 0))
    b.tube([(0, 0, -0.27), (0, 0.002, 0.27)], 0.005, 4, 'husk')
    b.tube([(-0.22, 0.006, -0.05), (0, 0.012, -0.13), (0.22, 0.006, -0.05)], 0.0045, 4, 'husk')
    tali(b, [(0, 0.004, -0.27), (0.22, 0.004, -0.05), (0, 0.004, 0.27), (-0.22, 0.004, -0.05), (0, 0.004, -0.27)], 0.0018, 'rope', 3)
    tali(b, [(-0.008, 0.012, -0.14), (0.008, 0.016, -0.12), (-0.008, 0.012, -0.12), (0.008, 0.016, -0.14)], 0.003, 'rope', 3)
    b.pop()
    for i in range(6):
        b.push((0.24 + r.uniform(-0.03, 0.03), 0.008 + 0.006 * (i // 3), 0.0 + r.uniform(-0.04, 0.04)), (0, 80 + r.uniform(-14, 14), 0))
        kot(b, r.uniform(0.38, 0.5), 0.006, 0.013, 0, 0, 0, mix('husk', 'frond_new', r.random() * 0.3))
        b.pop()
    for i in range(16):                                   # shavings
        a, d = r.uniform(0, TAU), r.uniform(0.03, 0.15)
        x, z = 0.13 + math.cos(a) * d, 0.17 + math.sin(a) * d * 0.6
        t = r.uniform(0, TAU)
        b.poly([(x, 0.006, z), (x + math.cos(t) * 0.025, 0.018, z + math.sin(t) * 0.025), (x + math.cos(t + 0.5) * 0.045, 0.006, z + math.sin(t + 0.5) * 0.045)], 'sack', (1, 0, 0), both=True)
    b.push((0.1, 0.012, 0.1), (0, -35, 0))
    kot(b, 0.105, 0.018, 0.024, -0.09, 0, 0, 'wood_dark')
    b.poly([(-0.037, 0.01, 0.012), (0.09, 0.01, 0.014), (0.115, 0.01, -0.004), (0.09, 0.01, -0.012), (-0.037, 0.01, -0.012)], 'steel', (1, 0, 0), both=True)
    b.pop()
    for i, c in enumerate(('paint_red', KREM, 'paint_yellow')):
        b.tube([(-0.36, 0.02 + 0.03 * (i == 2), -0.2 + 0.045 * (i % 2) + 0.02 * (i == 2)), (-0.02, 0.02 + 0.03 * (i == 2), -0.245 + 0.045 * (i % 2) + 0.02 * (i == 2))], 0.018, 7, c, along='ring')
    b.tube([(-0.3, 0.0, 0.17), (-0.3, 0.1, 0.17)], 0.036, 9, lambda i, k: KREM if k % 2 else 'sack_dark', along='ring', cap_col='zinc')
    tali(b, [(-0.27, 0.05, 0.19), (-0.2, 0.006, 0.22), (-0.12, 0.004, 0.18), (-0.02, 0.004, 0.24)], 0.002, KREM, 3)
    return m


def sepatu_kecil(b, x, z, yaw, col):
    b.push((x, 0.012, z), (0, yaw, 0))
    b.box((0.052, 0.014, 0.17), (0, 0.007, 0), col='black', taper=1.0, chamfer=0.016)
    b.box((0.05, 0.034, 0.088), (0, 0.031, -0.036), col=col, taper=(0.86, 0.9), chamfer=0.014, top='black')
    b.box((0.05, 0.026, 0.09), (0, 0.027, 0.036), col=shade(col, 1.08), taper=(0.7, 0.8), chamfer=0.018)
    kot(b, 0.05, 0.006, 0.014, 0, 0.044, 0.008, shade(col, 0.7))
    kot(b, 0.012, 0.012, 0.004, 0.024, 0.03, 0.008, '#c79a45', (0, 90, 0), mat=CAT)
    b.pop()


def sepatu_merah():
    """A child's red shoes, size 29, still in the box, on the paper they came in."""
    m = M('Sepatu_Merah', 7)
    b, r = m.b, m.b.rng
    w, h, d = 0.29, 0.1, 0.2
    alas(b, [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)], 0.006, KREM)
    for s in (-1, 1):
        kot(b, w, h, 0.005, 0, 0, s * d / 2, BIRU_MUDA, along=(1, 0, 0))
        kot(b, 0.005, h, d, s * w / 2, 0, 0, shade(BIRU_MUDA, 0.85), along=(0, 0, 1))
    kot(b, w + 0.012, 0.03, d + 0.012, 0.05, 0.0, -d - 0.02, BIRU_MUDA, (0, 14, 0))
    for i in range(5):
        x = -0.12 + 0.06 * i
        b.poly([(x, 0.05, -0.095), (x + 0.05, 0.075 + r.uniform(0, 0.03), -0.09), (x + 0.07, 0.03, -0.03), (x + 0.02, 0.02, -0.02)], 'paint_white', (1, 0, 0), both=True)
    b.push((0, 0.018, 0))
    sepatu_kecil(b, -0.06, 0.0, 5, 'paint_red')
    sepatu_kecil(b, 0.05, 0.004, -8, 'paint_red')
    b.pop()
    segi(b, -0.05, 0.06, 0.03, 0.075, d / 2 + 0.0032, 'paint_white')
    b.push((0.005, 0.053, d / 2 + 0.0036))
    b.text('29', 0.026, 'cloth_dark', mat=CAT)
    b.pop()
    return m


def topi_jaga():
    m = M('Topi_Jaga', 4)
    b = m.b
    b.putar([(0.0, 0.012), (0.092, 0.0), (0.096, 0.035), (0.125, 0.075), (0.12, 0.09), (0.0, 0.108)], 12, lambda i, k: 'black' if i == 1 else 'paint_blue_dark', pipih=(1, 1.08))
    b.poly([(-0.085, 0.024, 0.055), (-0.06, 0.008, 0.145), (0.0, 0.0, 0.178), (0.06, 0.008, 0.145), (0.085, 0.024, 0.055)], 'black', (1, 0, 0), both=True)
    b.poly([(-0.016, 0.05, 0.123), (0.016, 0.05, 0.123), (0.02, 0.075, 0.132), (0.0, 0.092, 0.13), (-0.02, 0.075, 0.132)], '#c79a45', mat=CAT, both=True)
    return m


def kaset():
    """Tapes, and two batteries nobody will ever need again."""
    m = M('Kaset', 13)
    b, r = m.b, m.b.rng
    for i, c in enumerate(('paint_red', 'paint_yellow', 'paint_blue', KREM, HIJAU)):
        b.push((-0.05 + r.uniform(-0.006, 0.006), 0.017 * i, r.uniform(-0.006, 0.006)), (0, r.uniform(-9, 9), 0))
        kot(b, 0.11, 0.016, 0.07, 0, 0, 0, 'cloth_dark')
        segi(b, -0.05, 0.05, 0.002, 0.014, 0.0353, c)
        if i == 4:
            alas(b, [(-0.045, -0.026), (0.045, -0.026), (0.045, 0.018), (-0.045, 0.018)], 0.0163, c)
            for s in (-1, 1):
                b.poly([(s * 0.021 + math.cos(-TAU * k / 7) * 0.007, 0.0168, math.sin(-TAU * k / 7) * 0.007) for k in range(7)], KREM, mat=CAT)
        b.pop()
    b.push((0.08, 0, 0.04), (0, 30, 0))
    kot(b, 0.11, 0.016, 0.07, 0, 0, 0, 'cloth_dark')
    alas(b, [(-0.045, -0.026), (0.045, -0.026), (0.045, 0.018), (-0.045, 0.018)], 0.0163, KREM)
    b.pop()
    for z in (-0.05, -0.085):
        b.tube([(0.05, 0.016, z), (0.108, 0.016, z)], 0.016, 8, 'paint_blue_dark', along='ring', cap_col='#c79a45')
        b.tube([(0.108, 0.016, z), (0.114, 0.016, z)], 0.006, 5, 'steel')
    return m


def komik():
    m = M('Komik', 3)
    b = m.b
    kot(b, 0.15, 0.007, 0.21, 0, 0, 0, KERTAS)
    alas(b, [(-0.075, -0.105), (0.075, -0.105), (0.075, 0.105), (-0.075, 0.105)], 0.0074, 'paint_yellow')
    alas(b, [(-0.065, -0.095), (0.065, -0.095), (0.065, -0.065), (-0.065, -0.065)], 0.0078, 'paint_red')
    alas(b, [(-0.05, 0.095), (0.055, 0.095), (0.03, 0.02), (0.012, -0.012), (-0.02, 0.01)], 0.0078, 'paint_blue_dark')
    alas(b, [(-0.004, -0.018), (0.012, -0.045), (0.028, -0.018), (0.012, 0.0)], 0.0082, 'skin')
    alas(b, [(0.03, 0.03), (0.036, 0.034), (0.068, -0.045), (0.06, -0.048)], 0.0082, 'paint_white')
    return m


# ================================================================ parcels, letters, keys
def pita(b, w, h, d, col):
    """String round a parcel both ways, and a bow."""
    for ukuran in ((w + 0.004, h + 0.004, 0.008), (0.008, h + 0.004, d + 0.004)):
        kot(b, ukuran[0], ukuran[1], ukuran[2], 0, -0.001, 0, col, mat=CAT)
    for s in (-1, 1):
        b.poly([(0, h + 0.004, 0), (s * 0.045, h + 0.026, 0.018), (s * 0.05, h + 0.008, -0.012)][::s], col, (1, 0, 0), both=True, mat=CAT)


def bingkisan(name, w, h, d, col, motif, corak, tali_col, seed):
    """A present wrapped years ago. The paper has faded; the label hangs on the front."""
    def f():
        m = M(name, seed)
        b, r = m.b, m.b.rng
        b.box((w, h, d), (0, h / 2, 0), col=col, along=(1, 0, 0), jit=0.004)
        if motif == 'titik':
            for i in range(int(w * h * 420)):
                x, y = r.uniform(-w / 2 + 0.02, w / 2 - 0.02), r.uniform(0.02, h - 0.02)
                segi(b, x - 0.009, x + 0.009, y - 0.009, y + 0.009, d / 2 + 0.0048, corak)
            for i in range(int(w * d * 420)):
                x, z = r.uniform(-w / 2 + 0.02, w / 2 - 0.02), r.uniform(-d / 2 + 0.02, d / 2 - 0.02)
                alas(b, [(x - 0.009, z), (x, z - 0.009), (x + 0.009, z), (x, z + 0.009)], h + 0.0048, corak)
        elif motif == 'garis':
            n = max(3, int(w / 0.05))
            for i in range(n):
                x = -w / 2 + w * (i + 0.5) / n
                segi(b, x - 0.007, x + 0.007, 0.004, h - 0.003, d / 2 + 0.0048, corak, UP)
                alas(b, [(x - 0.007, -d / 2), (x + 0.007, -d / 2), (x + 0.007, d / 2), (x - 0.007, d / 2)], h + 0.0048, corak, (0, 0, 1))
        else:                                            # newspaper
            for i in range(int(d / 0.022)):
                z = -d / 2 + 0.016 + 0.022 * i
                alas(b, [(-w / 2 + 0.015, z), (w / 2 - r.uniform(0.015, 0.09), z), (w / 2 - 0.09, z + 0.009), (-w / 2 + 0.015, z + 0.009)], h + 0.0048, corak)
            for i in range(int(h / 0.024)):
                y = 0.014 + 0.024 * i
                segi(b, -w / 2 + 0.015, w / 2 - r.uniform(0.015, 0.09), y, y + 0.009, d / 2 + 0.0048, corak)
        pita(b, w + 0.008, h + 0.006, d + 0.008, tali_col)
        x = w * 0.24
        b.push((x, h * 0.52, d / 2 + 0.007), (0, 0, -7))
        kot(b, 0.105, 0.05, 0.0015, 0, -0.025, 0, 'paint_white', mat=CAT)
        b.pop()
        return m
    f.__name__ = name
    return f


def bingkisan_buka():
    """What is left of the paper once it has been opened."""
    m = M('Bingkisan_Buka', 21)
    b, r = m.b, m.b.rng
    for i in range(7):
        a = TAU * i / 7
        c, s = math.cos(a), math.sin(a)
        d = r.uniform(0.16, 0.24)
        q = [(0, 0.004, 0), (c * d - s * 0.09, r.uniform(0.01, 0.05), s * d + c * 0.09), (c * d * 1.15, r.uniform(0.0, 0.02), s * d * 1.15), (c * d + s * 0.09, r.uniform(0.01, 0.06), s * d - c * 0.09)]
        b.poly(q, 'paint_red' if i % 3 else KREM, (c, 0, s), both=True, mat=CAT)
    tali(b, [(-0.2, 0.01, 0.12), (-0.08, 0.05, 0.2), (0.07, 0.02, 0.17), (0.2, 0.01, 0.22)], 0.003, 'rope', 3)
    return m


def kotak_surat():
    """One family's letters, standing in a box he nailed together. The name goes on the front."""
    m = M('Kotak_Surat', 19)
    b, r = m.b, m.b.rng
    w, h, d = 0.36, 0.17, 0.25
    papan(b, w, d, 0.0, 0.012, 2, 'wood')
    for s in (-1, 1):
        kot(b, w, h, 0.013, 0, 0, s * (d / 2 - 0.0065), shade('wood', 1.0 if s > 0 else 0.8), along=(1, 0, 0), jit=0.0015)
        kot(b, 0.013, h + 0.03, d - 0.02, s * (w / 2 - 0.0065), 0, 0, JATI, along=(0, 0, 1), jit=0.0015)
        rope(b, [(s * (w / 2 + 0.002), h - 0.01, -0.045), (s * (w / 2 + 0.03), h - 0.045, 0.0), (s * (w / 2 + 0.002), h - 0.01, 0.045)], 0.005)
    z = -d / 2 + 0.03
    while z < d / 2 - 0.028:
        t = r.uniform(0.006, 0.013)
        b.push((r.uniform(-0.012, 0.012), 0.013, z), (r.uniform(-9, 4), 0, r.uniform(-2, 2)))
        kot(b, r.uniform(0.21, 0.29), r.uniform(0.13, 0.165), t, 0, 0, 0, r.choice([KERTAS, KREM, 'paint_white', '#c9b48a', BIRU_MUDA]), along=(1, 0, 0), mat=CAT)
        b.pop()
        z += t + 0.005
    segi(b, -0.13, 0.13, 0.05, 0.125, d / 2 + 0.0006, 'paint_white')
    return m


def gelang_kunci():
    """Fourteen room keys on one iron ring. It hangs from the ring."""
    m = M('Gelang_Kunci', 11)
    b, r = m.b, m.b.rng
    b.tube([(math.sin(TAU * k / 14) * 0.045, -0.045 + math.cos(TAU * k / 14) * 0.045, 0.012) for k in range(15)], 0.0035, 5, 'steel_dark', (False, False), up=(0, 0, 1))
    for i in range(14):
        a = -62 + 124 * i / 13
        b.push((0, -0.045, 0.012 + 0.0028 * ((i * 5) % 7)), (0, 0, a))
        c = ('steel', '#c79a45', 'steel_dark', 'steel')[i % 4]
        kot(b, 0.018, 0.02, 0.0022, 0, -0.065, 0, c)
        kot(b, 0.006, 0.05, 0.0022, 0, -0.112, 0, c)
        kot(b, 0.012, 0.01, 0.0022, 0.004, -0.112, 0, c)
        b.pop()
    return m


def jam_tangan():
    m = M('Jam_Tangan', 3)
    b = m.b
    b.tube([(0, 0.0, 0), (0, 0.012, 0)], 0.019, 10, 'steel', along='ring', cap_col=KREM)
    kot(b, 0.0022, 0.0012, 0.013, 0, 0.0122, -0.005, 'black', mat=CAT)
    kot(b, 0.009, 0.0012, 0.0022, 0.004, 0.0122, 0, 'black', mat=CAT)
    for s in (-1, 1):
        kot(b, 0.017, 0.003, 0.085, 0, 0.003, s * 0.06, 'wood_dark')
    return m


def hp():
    """A phone of 2009: twelve keys and a small green screen."""
    m = M('Hp', 2)
    b = m.b
    b.box((0.046, 0.107, 0.015), (0, 0.0535, 0), col='paint_blue_dark', chamfer=0.0)
    kot(b, 0.04, 0.1, 0.002, 0, 0.0035, 0.0082, 'steel_dark')
    n = m.part('Layar')
    segi(n, -0.0165, 0.0165, 0.058, 0.09, 0.0095, '#b9d38a', mat=NYALA)
    for j in range(4):
        for i in range(3):
            kot(b, 0.01, 0.006, 0.0018, -0.0125 + 0.0125 * i, 0.009 + 0.0088 * j, 0.0095, KREM, mat=CAT)
    kot(b, 0.012, 0.006, 0.0018, 0, 0.0465, 0.0095, 'steel', mat=CAT)
    return m


def telepon_engkol():
    """The field telephone: one line between the weigh office and the foreman's study. You crank it and the other one rings."""
    m = M('Telepon_Engkol', 14)
    b = m.b
    kot(b, 0.24, 0.13, 0.17, 0, 0, 0, HIJAU, jit=0.002)
    kot(b, 0.25, 0.014, 0.18, 0, 0.128, 0, shade(HIJAU, 0.75))
    for s in (-1, 1):
        kot(b, 0.02, 0.035, 0.05, s * 0.062, 0.14, 0, 'black')
    segi(b, -0.07, 0.07, 0.045, 0.1, 0.0868, KREM)
    for i in range(2):
        lingkar_z(b, 0.018, 0.0874, 9, '#c79a45', -0.095 + 0.19 * i, 0.03, CAT)
    g = m.part('Gagang', (0, 0.172, 0))
    g.tube([(-0.09, -0.012, 0), (-0.06, 0.014, 0), (0.06, 0.014, 0), (0.09, -0.012, 0)], [0.015, 0.013, 0.013, 0.015], 7, 'black')
    for s in (-1, 1):
        g.tube([(s * 0.092, -0.004, 0), (s * 0.1, -0.034, 0)], [0.02, 0.028], 8, 'black', along='ring')
    e = m.part('Engkol', (0.125, 0.07, 0))
    e.tube([(0, 0, 0), (0.022, 0, 0), (0.026, 0.045, 0)], 0.005, 5, 'steel')
    e.tube([(0.026, 0.045, 0), (0.06, 0.045, 0)], 0.009, 6, 'wood_dark')
    b.tube([(-0.12, 0.03, -0.05), (-0.16, 0.012, -0.08), (-0.15, 0.004, -0.13), (-0.22, 0.004, -0.16)], 0.004, 4, 'black')
    return m


def senter():
    m = M('Senter', 2)
    b = m.b
    b.tube([(0, 0, -0.1), (0, 0, 0.05), (0, 0, 0.075), (0, 0, 0.105)], [0.017, 0.017, 0.029, 0.031], 9, lambda i, k: 'steel' if i != 1 else 'steel_dark', up=(0, 1, 0), cap_col='steel_dark')
    n = m.part('Kaca')
    lingkar_z(n, 0.027, 0.1058, 9, 'lamp', mat=NYALA)
    kot(b, 0.01, 0.006, 0.026, 0, 0.0165, 0.0, 'paint_red')
    return m


def ganjal():
    """The wooden wedge that keeps the rail truck where it is."""
    m = M('Ganjal', 2)
    b = m.b
    prof = [(-0.16, 0.0), (0.16, 0.0), (0.16, 0.2), (0.12, 0.2)]
    for z, n in ((-0.11, -1), (0.11, 1)):
        facing(b, [(x, y, z) for x, y in prof], (0, 0, n), 'trunk_cut', (1, 0, 0))
    for i in range(4):
        (x0, y0), (x1, y1) = prof[i], prof[(i + 1) % 4]
        facing(b, [(x0, y0, -0.11), (x1, y1, -0.11), (x1, y1, 0.11), (x0, y0, 0.11)], (y1 - y0, x0 - x1, 0), shade('wood', 1.0 if i else 0.6), (1, 0, 0))
    rope(b, [(0.14, 0.17, 0.112), (0.2, 0.1, 0.16), (0.3, 0.02, 0.2), (0.46, 0.012, 0.16)], 0.01)
    return m


def tikar():
    """A woven pandan mat with one corner that never lies flat."""
    m = M('Tikar', 16)
    b = m.b
    w, d, nx, nz = 0.9, 0.62, 12, 8
    def y(i, j):
        return 0.008 + (0.05 if i == nx and j == nz else 0.018 if i >= nx - 1 and j >= nz - 1 else 0.0)
    for i in range(nx):
        for j in range(nz):
            q = [(-w + 2 * w * (i + a) / nx, y(i + a, j + c), -d + 2 * d * (j + c) / nz) for a, c in ((0, 0), (0, 1), (1, 1), (1, 0))]
            tepi = i in (0, nx - 1) or j in (0, nz - 1)
            c = UNGU if tepi else (HIJAU if j in (2, 5) else ('sack' if (i + j) % 2 else mix('sack', 'husk', 0.4)))
            b.poly(q, c, (1, 0, 0) if (i + j) % 2 else (0, 0, 1))
    return m


def bedug():
    """The prayer drum: a hollowed trunk with a cowhide at each end, struck with a short club."""
    m = M('Bedug', 18)
    b, r = m.b, m.b.rng
    y, rad, l = 0.92, 0.4, 0.58
    turn(b, (0, y, 0), (0, 0, 1), [(rad * 0.94, -l), (rad * 1.04, -l * 0.6), (rad * 1.08, 0), (rad * 1.04, l * 0.6), (rad * 0.94, l)], 14, lambda i, k: mix(HIJAU, 'wood_dark', 0.15 + 0.3 * ((i + k) % 2)), 'axis', jit=0.01)
    for s in (-1, 1):
        disc(b, (0, y, s * (l + 0.012)), (0, 0, s), rad * 0.95, 14, 'sack', (0, 1, 0))
        turn(b, (0, y, 0), (0, 0, 1), [(rad * 0.95, s * (l + 0.012)), (rad * 1.0, s * (l - 0.03)), (rad * 1.02, s * (l - 0.1))][::s], 14, 'sack_dark', 'axis')
        for k in range(18):
            a = TAU * k / 18
            c, q = math.cos(a), math.sin(a)
            b.tube([(c * rad * 1.0, y + q * rad * 1.0, s * (l - 0.06)), (c * rad * 1.13, y + q * rad * 1.13, s * (l - 0.075))], [0.012, 0.009], 4, 'wood')
        disc(b, (0.02, y - 0.03, s * (l + 0.0135)), (0, 0, s), rad * 0.36, 10, shade('sack_dark', 0.9), (0, 1, 0))
        for x in (-1, 1):
            beam(b, (x * 0.5, 0, s * 0.42), (x * 0.24, y - 0.24, s * 0.42), 0.08, 0.08, 'wood_dark', (0, 0, 1), 0.004)
        beam(b, (-0.46, 0.3, s * 0.42), (0.46, 0.3, s * 0.42), 0.06, 0.08, 'wood')
    for x in (-1, 1):
        beam(b, (x * 0.42, 0.22, -0.42), (x * 0.42, 0.22, 0.42), 0.06, 0.07, 'wood')
    p = m.part('Pemukul', (0.52, 0.66, 0.44))
    rope(p, [(0, 0, 0), (0, -0.05, 0)], 0.005)
    p.tube([(0, -0.05, 0), (0.01, -0.2, 0), (0.0, -0.36, 0), (0.0, -0.42, 0)], [0.02, 0.018, 0.034, 0.03], 7, 'wood')
    return m


SEMUA = [
    kalender, baju('Baju_Gantung', '#6f8794', 'kotak'), baju('Baju_Kerja', '#8a7a4a', 'kerja', seed=4), baju('Baju_Batik', '#7a4a30', 'batik', seed=5),
    baju('Baju_Putih', 'paint_white', seed=6), cermin, sangkar, truk_mainan, bola, sajadah, gitar, kompor_minyak, raut_bambu, sepatu_merah, topi_jaga, kaset, komik,
    bingkisan('Bingkisan_A', 0.34, 0.12, 0.26, '#a5473a', 'titik', 'paint_yellow', KREM, 31), bingkisan('Bingkisan_B', 0.25, 0.24, 0.25, 'paint_blue', 'garis', BIRU_MUDA, 'paint_yellow', 32),
    bingkisan('Bingkisan_C', 0.46, 0.09, 0.22, 'sack', 'koran', 'cloth', 'paint_red', 33), bingkisan_buka, kotak_surat, gelang_kunci, jam_tangan, hp, telepon_engkol, senter, ganjal, tikar, bedug,
]


def jalan(semua):
    """Build the models named after --only=, or all of them."""
    pilih = [n for a in sys.argv if a.startswith('--only=') for n in a[7:].split(',')]
    for f in semua:
        reset()
        m = f()
        if pilih and m.name not in pilih:
            continue
        isi = [p for p in m.parts if p.faces]
        report(m.name, *isi)
        lo = [min((p.v[i] + V(p.at))[k] for p in isi for i in range(len(p.v))) for k in range(3)]
        hi = [max((p.v[i] + V(p.at))[k] for p in isi for i in range(len(p.v))) for k in range(3)]
        print('      %.2f x %.2f x %.2f, from (%.2f, %.2f, %.2f)' % (*(hi[k] - lo[k] for k in range(3)), *lo))
        obs = []
        for p in isi:
            used = sorted(set(p.fmat))
            p.fmat = [used.index(i) for i in p.fmat]
            ob = p.to_object([MATS[i] for i in used])
            ob.location = g2b(p.at)
            obs.append(ob)
        export(os.path.join(out_dir(), 'Rumah', m.name + '.gltf'), obs)


if __name__ == '__main__':
    jalan(SEMUA)
