"""Mandor Kardi, the last man on the estate: white helmet, hurricane lantern, checked sarong, flip-flops.

    blender -b --factory-startup --python art_src/blender/mandor.py

He is posed by where his hands and feet are. Two-bone IK turns those points into joint angles, so a hand
lands on the typewriter and a foot stays on the floor whatever the back is doing."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403
import perabot as P  # noqa: E402
import rumah as R  # noqa: E402

KULIT, KULIT2 = '#a06a48', '#82523a'
BAJU, BAJU2 = '#8f8a70', '#6e6a58'
UBAN = '#ece6d6'
SARUNG = ('#5e3440', '#2f4452', '#b8a77c')

# joints at rest, metres, his left is +x
HIP, PGG, DADA, LEHER = V(0, 0.92, 0), V(0, 1.04, 0), V(0, 1.24, 0.015), V(0, 1.455, 0.035)
PAHA, LUTUT, TUMIT = V(0.09, 0.90, 0), V(0.10, 0.49, 0.02), V(0.10, 0.08, -0.02)
BAHU, SIKU, GELANG = V(0.18, 1.395, 0.02), V(0.225, 1.12, 0.005), V(0.235, 0.86, 0.045)


def sisi(p, s):
    return V(p.x * s, p.y, p.z)


# ================================================================ the body
def sarung(b):
    """Waist to shins, in checks. Each half follows its own leg."""
    rows = [(1.0, 0.125, 0.105), (0.93, 0.142, 0.118), (0.82, 0.158, 0.13), (0.7, 0.165, 0.135), (0.58, 0.168, 0.14), (0.47, 0.17, 0.142), (0.36, 0.176, 0.148), (0.26, 0.184, 0.155)]
    n = 16
    rings = []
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
            ids.append(b.vert((x * (1 + 0.04 * (k % 2)), y + (0.02 * math.sin(k * 2.1) if y < 0.3 else 0), z), bone={q: v for q, v in w.items() if v > 0.01}))
        rings.append(ids)
    for i in range(len(rows) - 1):
        for k in range(n):
            k2 = (k + 1) % n
            c = SARUNG[2] if (i + k) % 4 == 0 else SARUNG[(i + k) % 2]
            b.face((rings[i + 1][k], rings[i + 1][k2], rings[i][k2], rings[i][k]), shade(c, b.rng.uniform(0.9, 1.08)), UP)
    b.bone = 'Pinggul'
    b.tube([(0, 0.975, 0), (0, 1.02, 0)], [0.142, 0.138], 12, SARUNG[1], flat=0.84, up=(1, 0, 0))
    b.box((0.09, 0.05, 0.05), (0.03, 0.99, 0.115), (0, 0, 14), SARUNG[2])


def kepala(b):
    b.bone = 'Kepala'
    b.tube([(0, 1.42, 0.02), (0, 1.53, 0.045)], [0.055, 0.05], 8, KULIT2)
    b.push((0, 1.6, 0.06))
    # skull and jaw: one stack of rings, wide at the cheekbones, long chin
    prof = [(-0.115, 0.034, 0.035, 0.05), (-0.09, 0.056, 0.06, 0.03), (-0.045, 0.071, 0.08, 0.012), (0.0, 0.078, 0.092, 0.0), (0.045, 0.08, 0.097, -0.004), (0.095, 0.072, 0.088, -0.01)]
    n, rings = 10, []
    for y, rx, rz, dz in prof:
        rings.append([b.vert((math.sin(TAU * k / n) * rx, y, math.cos(TAU * k / n) * rz + dz)) for k in range(n)])
    for i in range(len(prof) - 1):
        for k in range(n):
            k2 = (k + 1) % n
            samping = abs(math.sin(TAU * (k + 0.5) / n))
            c = mix(KULIT, KULIT2, 0.25 + 0.55 * samping + (0.25 if i in (1, 2) and samping > 0.5 else 0))
            b.face((rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]), c, UP)
    b.face(list(reversed(rings[0])), KULIT2)
    # the eyes lie deep: a dark hollow, a pale glint, a heavy lid
    for s in (-1, 1):
        def m(q):
            return q if s > 0 else list(reversed(q))
        b.poly(m([(s * 0.012, 0.004, 0.0935), (s * 0.05, 0.002, 0.082), (s * 0.055, 0.03, 0.079), (s * 0.014, 0.036, 0.0945)]), 'black', (1, 0, 0))
        b.poly(m([(s * 0.023, 0.011, 0.0935), (s * 0.036, 0.011, 0.0900), (s * 0.036, 0.021, 0.0900), (s * 0.023, 0.021, 0.0935)]), 'lamp', (1, 0, 0), mat=1)
        b.box((0.052, 0.013, 0.02), (s * 0.033, 0.044, 0.088), (0, s * 14, s * -11), UBAN, (1, 0, 0))
        b.box((0.03, 0.006, 0.01), (s * 0.034, -0.006, 0.088), (0, s * 16, s * 10), shade(KULIT2, 0.7), (1, 0, 0))
        # cheek fold, moustache half, ear, white hair under the brim
        b.poly(m([(s * 0.024, -0.03, 0.0925), (s * 0.03, -0.032, 0.09), (s * 0.046, -0.075, 0.066), (s * 0.042, -0.077, 0.069)]), shade(KULIT2, 0.6), UP)
        b.tube([(s * 0.002, -0.041, 0.105), (s * 0.028, -0.048, 0.1), (s * 0.05, -0.068, 0.082)], [0.014, 0.0125, 0.003], 5, UBAN, up=(0, 1, 0))
        b.box((0.014, 0.05, 0.03), (s * 0.08, 0.0, -0.005), (0, s * 14, 0), KULIT, taper=1.2)
        b.box((0.012, 0.05, 0.075), (s * 0.077, 0.028, -0.045), (0, s * -8, 0), UBAN)
    b.box((0.12, 0.06, 0.02), (0, 0.02, -0.098), (0, 0, 0), UBAN)
    b.poly([(-0.011, 0.03, 0.095), (-0.018, -0.022, 0.098), (0, -0.02, 0.127), (0, 0.028, 0.104)], mix(KULIT, KULIT2, 0.3), UP)
    b.poly([(0.011, 0.03, 0.095), (0, 0.028, 0.104), (0, -0.02, 0.127), (0.018, -0.022, 0.098)], shade(KULIT, 1.12), UP)
    b.poly([(-0.018, -0.022, 0.098), (0.018, -0.022, 0.098), (0, -0.02, 0.127)], KULIT2)
    b.poly([(-0.024, -0.066, 0.094), (0.024, -0.066, 0.094), (0.02, -0.06, 0.097), (-0.02, -0.06, 0.097)], shade(KULIT2, 0.45), (1, 0, 0))
    b.box((0.035, 0.022, 0.012), (0, -0.098, 0.085), (12, 0, 0), UBAN)
    # the helmet: white, sooty on one side, with a crack from the brim
    b.push((0, 0.035, -0.012), (-3, 0, 0), 0.98)
    P.helm_bentuk(b, 'paint_white')
    r = lambda a, y, k: (math.sin(a) * k, y, math.cos(a) * k)
    b.poly([r(1.15, 0.05, 0.131), r(1.75, 0.045, 0.131), r(1.6, 0.115, 0.118), r(1.28, 0.12, 0.112)], mix('black', 'paint_white', 0.25), UP)
    for a0, y0, a1, y1 in ((0.3, 0.04, 0.42, 0.075), (0.42, 0.075, 0.33, 0.11), (0.42, 0.075, 0.56, 0.1)):
        k0, k1 = 0.133 - 0.02 * max(0, y0 - 0.07) / 0.05, 0.133 - 0.022 * max(0, y1 - 0.07) / 0.05
        p0, p1 = V(*r(a0, y0, k0 + 0.002)), V(*r(a1, y1, k1 + 0.003))
        s = V(0.0028, 0, 0)
        b.poly([p0 - s, p0 + s, p1 + s * 0.4, p1 - s * 0.4], 'black', UP, both=True)
    b.pop()
    b.pop()


def tubuh(b):
    # shirt: thin chest, shoulders pulled forward, loose hem over the sarong
    sp = [((0, 0.93, 0.0), 0.150, {'Pinggul': 1}), ((0, 1.03, 0.0), 0.140, {'Pinggul': 0.6, 'Punggung': 0.4}), ((0, 1.16, 0.0), 0.150, {'Punggung': 1}),
          ((0, 1.29, 0.01), 0.170, {'Dada': 1}), ((0, 1.395, 0.02), 0.160, {'Dada': 1}), ((0, 1.445, 0.025), 0.075, {'Dada': 1})]
    b.tube([p for p, _, _ in sp], [w for _, w, _ in sp], 12, lambda i, k: shade(mix(BAJU, BAJU2, 0.75 * (k % 2) + 0.1 * i), b.rng.uniform(0.94, 1.05)), bones=[w for _, _, w in sp], flat=0.66, up=(0, 0, 1), jit=0.025)
    b.bone = 'Dada'
    for s in (-1, 1):                                             # collar, pocket
        b.box((0.075, 0.014, 0.05), (s * 0.042, 1.447, 0.07), (38, s * 24, s * -14), BAJU, (1, 0, 0))
    b.box((0.075, 0.085, 0.008), (0.075, 1.27, 0.121), (-6, 10, 0), BAJU2)
    b.box((0.012, 0.09, 0.01), (0.088, 1.3, 0.129), (-6, 10, 0), 'paint_blue')
    b.box((0.012, 0.32, 0.006), (0, 1.25, 0.119), (-3, 0, 0), BAJU2)
    for s, q in ((-1, 'R'), (1, 'L')):
        a, e, g = sisi(BAHU, s), sisi(SIKU, s), sisi(GELANG, s)
        b.bone = None
        lengan = lambda i, k: shade(mix(BAJU, BAJU2, 0.8 * (k % 2)), b.rng.uniform(0.94, 1.06))
        b.tube([a + V(-0.03 * s, 0.02, 0), a.lerp(e, 0.3), e + V(0, 0.03, 0), e - V(0, 0.03, 0), e.lerp(g, 0.42)], [0.062, 0.058, 0.05, 0.05, 0.053], 8, lengan, jit=0.04,
               bones=[{'Dada': 0.5, 'Lengan' + q: 0.5}, {'Lengan' + q: 1}, {'Lengan' + q: 0.75, 'Tangan' + q: 0.25}, {'Lengan' + q: 0.25, 'Tangan' + q: 0.75}, {'Tangan' + q: 1}])
        b.bone = 'Tangan' + q
        b.tube([e.lerp(g, 0.36), e.lerp(g, 0.75), g], [0.034, 0.03, 0.025], 7, lambda i, k: KULIT if k % 2 else KULIT2, jit=0.04)
        # big working hands
        b.push(g, (0, 0, 0))
        b.box((0.034, 0.085, 0.078), (0, -0.045, 0.006), (0, 0, 0), KULIT, (0, 1, 0), 0.8)
        for k in range(4):
            z = -0.022 + 0.0195 * k
            l = (0.86, 1.0, 1.04, 0.92)[k]
            b.tube([(0, -0.08, z), (-0.004 * s, -0.115 * l, z + 0.004), (-0.022 * s, -0.152 * l, z + 0.006)], [0.0125, 0.0115, 0.007], 5, KULIT if k % 2 else mix(KULIT, KULIT2, 0.6), up=(0, 0, 1))
        b.tube([(-0.004 * s, -0.03, 0.04), (-0.016 * s, -0.07, 0.066), (-0.022 * s, -0.1, 0.068)], [0.015, 0.013, 0.008], 5, KULIT)
        b.pop()
        # shins and feet under the sarong
        p, l, t = sisi(PAHA, s), sisi(LUTUT, s), sisi(TUMIT, s)
        b.bone = None
        b.tube([p, l + V(0, 0.04, 0), l - V(0, 0.04, 0), l.lerp(t, 0.45), t], [0.075, 0.053, 0.05, 0.046, 0.03], 7, lambda i, k: KULIT if k % 2 else KULIT2, jit=0.03,
               bones=[{'Paha' + q: 1}, {'Paha' + q: 0.7, 'Betis' + q: 0.3}, {'Paha' + q: 0.3, 'Betis' + q: 0.7}, {'Betis' + q: 1}, {'Betis' + q: 1}])
        b.bone = 'Kaki' + q
        b.box((0.075, 0.05, 0.21), (t.x + 0.008 * s, 0.05, 0.045), (0, 5 * s, 0), KULIT2, (0, 0, 1), (0.72, 0.8))
        for k in range(5):
            b.box((0.0155, 0.02, 0.036), (t.x + s * (-0.026 + 0.0165 * k), 0.034, 0.158 - 0.008 * k), (0, 5 * s, 0), KULIT, (0, 0, 1))


def sandal(b):
    for s, q in ((-1, 'R'), (1, 'L')):
        b.bone = 'Kaki' + q
        x = TUMIT.x * s + 0.008 * s
        b.box((0.09, 0.02, 0.265), (x, 0.012, 0.045), (0, 5 * s, 0), 'paint_blue', (0, 0, 1), (0.98, 1.0), 0.02, 'paint_white')
        for k in (-1, 1):
            b.tube([(x + 0.004 * s, 0.03, 0.15), (x + k * 0.03, 0.078, 0.09), (x + k * 0.043, 0.022, 0.03)], 0.0065, 4, 'paint_blue_dark')


def bagian_lentera():
    """The parts of the hurricane lantern from rumah.py; it hangs in his left hand."""
    hasil = []
    for b, pivot, _ in R.lentera().isi:
        b.at = pivot
        hasil.append(b)
    return hasil


def kunci(b):
    b.bone = 'Kunci'
    c = V(-0.15, 0.93, 0.07)
    b.tube([c + V(0.03, 0.05, 0), c, ], 0.004, 4, 'rope')
    b.push(c + V(0, -0.028, 0), (0, 70, 0))
    b.lingkar(0.028, 0.003, 9, 4, 'kuningan')
    b.pop()
    for k, (w, l) in enumerate(((0.026, 0.14), (0.016, 0.085), (0.014, 0.075), (0.015, 0.08))):
        b.push(c + V(-0.004 * k, -0.055, 0.012 * (k - 1.5)), (8 * (k - 1.5), 60 + 24 * k, 0))
        warna = ('rust', 'kuningan', 'steel', 'kuningan')[k]
        b.box((w, w, 0.006), (0, 0, 0), (0, 0, 45), warna)
        b.box((w * 0.3, l, 0.006), (0, -l / 2, 0), (0, 0, 0), warna)
        b.box((w * 0.8, w * 0.7, 0.006), (w * 0.4, -l + w * 0.4, 0), (0, 0, 0), warna)
        b.pop()


# ================================================================ posing
def rx(a):
    return Matrix.Rotation(math.radians(a), 3, 'X')


def eul(e):
    if isinstance(e, Matrix):
        return e
    return Matrix.Rotation(math.radians(e[1]), 3, 'Y') @ rx(e[0]) @ Matrix.Rotation(math.radians(e[2]), 3, 'Z')


G2B = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))


def kerangka(x, y):
    """Orthonormal frame from a main direction and a rough second one."""
    x = x.normalized()
    z = x.cross(y).normalized()
    return Matrix((x, z.cross(x), z)).transposed()


def dua_tulang(p, target, r0, r1, r2, tekuk, tahan):
    """World rotations of the upper and lower bone so the end lands on target. tekuk: +1 knee, -1 elbow."""
    a, c = (r1 - r0).length, (r2 - r1).length
    d = target - p
    l = min(max(d.length, abs(a - c) + 0.01), a + c - 0.002)
    d.normalize()
    x = (a * a - c * c + l * l) / (2 * l)
    h = math.sqrt(max(a * a - x * x, 0))
    k = V(tahan)
    k = k - d * k.dot(d)
    k.normalize()
    e = p + d * x + k * h
    akhir = p + d * l
    n = (e - p).cross(akhir - e)
    n = (n.normalized() if n.length > 1e-6 else d.cross(k)) * tekuk
    sumbu = V(1, 0, 0)
    ru = kerangka(e - p, n) @ kerangka(r1 - r0, sumbu).transposed()
    rl = kerangka(akhir - e, n) @ kerangka(r2 - r1, sumbu).transposed()
    return ru, rl


def pose(hip=(0, 0, 0), pinggul=(0, 0, 0), punggung=(3, 0, 0), dada=(5, 0, 0), kep=(-6, 0, 0), tL=None, tR=None, aL=None, aR=None, kL=(0.1, 0.08, -0.02), kR=(-0.1, 0.08, -0.02),
         sL=(0.6, -0.1, -1), sR=(-0.6, -0.1, -1), lL=(0.15, 0.1, 1), lR=(-0.15, 0.1, 1), jL=(0, 0, 0), jR=(0, 0, 0), telapakL=None, telapakR=None, lentera=(0, 0, 0), kunci=(0, 0, 0)):
    """One pose. tL/tR: where the wrists are. kL/kR: ankles. s*, l*: which way elbows and knees point. j*: foot angle.
    aL/aR: plain joint angles for an arm instead (upper, lower)."""
    out = {}
    rp = eul(pinggul)
    pos_h = HIP + V(hip)
    out['Pinggul'] = (rp, V(hip))
    w1 = rp @ eul(punggung)
    p1 = pos_h + rp @ (PGG - HIP)
    w2 = w1 @ eul(dada)
    p2 = p1 + w1 @ (DADA - PGG)
    out['Punggung'], out['Dada'], out['Kepala'] = eul(punggung), eul(dada), eul(kep)
    for s, q, t, a, k, si, lu, j, tel in ((1, 'L', tL, aL, kL, sL, lL, jL, telapakL), (-1, 'R', tR, aR, kR, sR, lR, jR, telapakR)):
        if t is not None:
            pb = p2 + w2 @ (sisi(BAHU, s) - DADA)
            ru, rl = dua_tulang(pb, V(t), sisi(BAHU, s), sisi(SIKU, s), sisi(GELANG, s), -1, si)
        else:
            u, l = a or ((4, 0, 5 * s), (-10, 0, 0))
            ru = w2 @ eul(u)
            rl = ru @ eul(l)
        out['Lengan' + q], out['Tangan' + q] = w2.transposed() @ ru, ru.transposed() @ rl
        if q == 'L':
            out['Lentera'] = rl.transposed() @ eul(lentera)
        pp = pos_h + rp @ (sisi(PAHA, s) - HIP)
        ru, rl = dua_tulang(pp, V(k), sisi(PAHA, s), sisi(LUTUT, s), sisi(TUMIT, s), 1, lu)
        out['Paha' + q], out['Betis' + q], out['Kaki' + q] = rp.transposed() @ ru, ru.transposed() @ rl, rl.transposed() @ eul(j)
    out['Kunci'] = eul(kunci)
    return out


def gerak(rig, nama, frames):
    """frames: {frame: pose}. Quaternions keep their sign from key to key."""
    rig.ob.animation_data_create()
    act = bpy.data.actions.new(nama)
    act.use_fake_user = True
    rig.ob.animation_data.action = act
    lalu = {}
    for f in sorted(frames):
        for tulang, v in frames[f].items():
            r, d = v if isinstance(v, tuple) else (v, None)
            pb = rig.ob.pose.bones[tulang]
            rest = pb.bone.matrix_local.to_3x3()
            rb = G2B @ r @ G2B.transposed()
            q = (rest.inverted() @ rb @ rest).to_quaternion()
            if tulang in lalu and lalu[tulang].dot(q) < 0:
                q.negate()
            lalu[tulang] = q.copy()
            pb.rotation_quaternion = q
            pb.keyframe_insert('rotation_quaternion', frame=f)
            if d is not None:
                pb.location = rest.inverted() @ (G2B @ d)
                pb.keyframe_insert('location', frame=f)
    for pb in rig.ob.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)


def putaran(n, langkah, fn):
    """Sample fn(phase 0..1) every few frames, first and last the same."""
    return {f: fn(f / n) for f in range(0, n + 1, langkah)}


def sin(p, k=1, o=0.0):
    return math.sin(TAU * (p * k + o))


def cos(p, k=1, o=0.0):
    return math.cos(TAU * (p * k + o))


def ease(t):
    return smooth(t)


def campur(kunci_, t):
    """Numbers between hand-set keys: kunci_ = [(time, value or tuple), ...]"""
    for (a, x), (b, y) in zip(kunci_, kunci_[1:]):
        if t <= b:
            k = ease((t - a) / (b - a)) if b > a else 1
            if isinstance(x, (tuple, list)):
                return tuple(p + (q - p) * k for p, q in zip(x, y))
            return x + (y - x) * k
    return kunci_[-1][1]


DUDUK = dict(hip=(0, -0.42, -0.02), kL=(0.12, 0.08, 0.4), kR=(-0.12, 0.08, 0.4))


def semua_gerak():
    g = {}
    LAMPU = (0.27, 0.93, 0.16)                                   # left wrist while he carries the lantern

    def langkah(p, panjang, angkat, diam):
        """Ankle path: on the ground for `diam` of the cycle, then swung forward."""
        p = p % 1.0
        if p < diam:
            u = p / diam
            return (0.08 + 0.05 * max(0, u - 0.75) / 0.25, lerp(panjang / 2, -panjang / 2, u), 22 * max(0, u - 0.7) / 0.3 - 10 * max(0, 0.12 - u) / 0.12)
        u = (p - diam) / (1 - diam)
        return (0.13 * (1 - u) ** 2 + 0.08 * (1 - (1 - u) ** 2) + angkat * math.sin(math.pi * u), lerp(-panjang / 2, panjang / 2, smooth(u)), lerp(22, -10, u))

    def jalan(p):
        yl, zl, al = langkah(p, 0.62, 0.05, 0.6)
        yr, zr, ar = langkah(p + 0.5, 0.62, 0.05, 0.6)
        return pose((0.02 * sin(p, 1, 0.05), -0.035 + 0.014 * cos(p, 2, 0.1), 0), (2, -7 * cos(p), 2.5 * sin(p)), (6, 5 * cos(p), 0), (9, 5 * cos(p), -2 * sin(p)), (-9 + 1.5 * cos(p, 2), -5 * cos(p), 0),
                    tL=(LAMPU[0], LAMPU[1] + 0.008 * cos(p, 2), LAMPU[2] - 0.05 * cos(p)), aR=((8 - 20 * -cos(p), 0, -6), (-16 - 6 * cos(p), 0, 0)),
                    kL=(0.095, yl, zl - 0.03), kR=(-0.095, yr, zr - 0.03), jL=(al, 5, 0), jR=(ar, -5, 0), lentera=(9 * sin(p, 1, 0.1), 0, 6 * sin(p, 1, 0.3)), kunci=(10 * sin(p, 1, 0.2), 0, 0))
    g['Jalan'] = putaran(36, 3, jalan)

    def lari(p):
        yl, zl, al = langkah(p, 1.0, 0.2, 0.36)
        yr, zr, ar = langkah(p + 0.5, 1.0, 0.2, 0.36)
        return pose((0, -0.07 + 0.045 * cos(p, 2, 0.55), 0.02), (12, -9 * cos(p), 2 * sin(p)), (10, 6 * cos(p), 0), (10, 9 * cos(p), 0), (-26 + 3 * cos(p, 2), -7 * cos(p), 0),
                    tL=(0.3, 1.12 + 0.03 * cos(p, 2, 0.4), 0.42 - 0.05 * cos(p)), tR=(-0.2, 0.78 + 0.03 * cos(p, 2), 0.16),
                    kL=(0.09, yl, zl - 0.12), kR=(-0.09, yr, zr - 0.12), jL=(al * 1.5, 3, 0), jR=(ar * 1.5, -3, 0), lentera=(24 + 16 * sin(p, 2, 0.1), 0, 14 * sin(p)), kunci=(26 * sin(p, 2), 0, 0))
    g['Lari'] = putaran(18, 1, lari)

    def diam(p):
        return pose((0.02 * sin(p), -0.012 + 0.004 * sin(p, 2), 0), (0, 0, 1.6 * sin(p)), (6, 0, 0), (9 + 1.2 * sin(p, 2), 0, -1.6 * sin(p)), (-10, 4 * sin(p, 1, 0.2), 0),
                    tL=(LAMPU[0] + 0.02 * sin(p), LAMPU[1], LAMPU[2]), lentera=(1.5 * sin(p, 2), 0, 2 * sin(p)))
    g['Diam'] = putaran(120, 6, diam)

    def celingak(p):
        y = campur([(0, 0), (0.1, 0), (0.25, 48), (0.42, 42), (0.6, -46), (0.8, -50), (1, 0)], p)
        angkat = campur([(0, 0.75), (0.15, 1), (0.85, 1), (1, 0.75)], p)
        return pose((0, -0.03, 0), (0, y * 0.12, 0), (8, y * 0.2, 0), (6, y * 0.28, 0), (-14, y * 0.5, 0),
                    tL=V(0.27, 0.95, 0.2).lerp(eul((0, y * 0.6, 0)) @ V(0.18, 1.5, 0.42), angkat), kL=(0.13, 0.08, 0.1), kR=(-0.12, 0.08, -0.1), jL=(0, 12, 0), jR=(0, -14, 0), lentera=(3 * sin(p, 5), 0, 3 * sin(p, 4)))
    g['Celingak'] = putaran(120, 4, celingak)

    def duduk(p):
        return pose(**{**DUDUK, 'hip': (0, -0.42, -0.02)}, pinggul=(-8, 0, 0), punggung=(8 + 1 * sin(p, 2), 0, 0), dada=(9, 0, 0), kep=(-6 + 2 * sin(p), 5 * sin(p, 1, 0.3), 0), tL=(0.14, 0.60, 0.30), tR=(-0.14, 0.60, 0.30))
    g['Duduk'] = putaran(120, 6, duduk)

    def mengetik(p):
        ketuk = lambda o: max(0, sin(p, 12, o)) ** 3 * 0.035
        balik = max(0, 1 - abs(p - 0.93) / 0.05)
        return pose(**DUDUK, pinggul=(2, 0, 0), punggung=(8, 0, 0), dada=(12, 0, 0), kep=(14, 6 * sin(p), 0),
                    tL=(0.07 + 0.05 * sin(p, 5) + 0.16 * balik, 1.03 - ketuk(0) + 0.05 * balik, 0.37), tR=(-0.07 + 0.05 * sin(p, 7), 1.03 - ketuk(0.5), 0.37), sL=(1, -0.3, -0.4), sR=(-1, -0.3, -0.4))
    g['Mengetik'] = putaran(120, 2, mengetik)

    def makan(p):
        k = campur([(0, 0), (0.12, 0), (0.35, 1), (0.5, 1), (0.72, 0), (1, 0)], p)
        return pose(**DUDUK, pinggul=(2, 0, 0), punggung=(8, 0, 0), dada=(10 + 4 * k, 0, 0), kep=(10 - 6 * k + 1.5 * sin(p, 6) * (1 - k), 0, 0),
                    tR=V(-0.12, 0.93, 0.36).lerp(V(-0.09, 1.2, 0.27), k) + V(0.03 * sin(p, 4) * (1 - k), 0, 0), tL=(0.17, 0.88, 0.32), sR=(-1, -0.3, -0.3), sL=(1, -0.3, -0.3))
    g['Makan'] = putaran(120, 4, makan)

    def memasak(p):
        return pose((0.01 * sin(p), -0.02, 0), (3, 0, 0), (6, 0, 0), (9, 0, 0), (14, 4 * sin(p), 0), tR=(-0.06 + 0.07 * sin(p, 3), 1.08, 0.40 + 0.05 * cos(p, 3)), tL=(0.17, 0.98, 0.22), sR=(-1, -0.2, -0.4))
    g['Memasak'] = putaran(90, 3, memasak)

    def tidur(p):
        n = sin(p)
        return pose((0, -0.80, 0), (-90, 0, 0), (2 + 1.6 * n, 0, 0), (3 + 1.4 * n, 0, 0), (8, 16, 0), aL=((-10, 0, 14), (-6, 0, 0)), tR=(-0.02, 0.26 + 0.014 * n, -0.26), kL=(0.13, 0.13, 0.80), kR=(-0.12, 0.13, 0.80),
                    lL=(0.2, 1, 0), lR=(-0.2, 1, 0), jL=(-68, 14, 0), jR=(-68, -14, 0), sR=(-1, -0.2, 0))
    g['Tidur'] = putaran(120, 6, tidur)

    def mandi(p):
        k = campur([(0, 0), (0.15, 0), (0.42, 1), (0.6, 1), (0.85, 0), (1, 0)], p)
        return pose((0, -0.03 - 0.05 * (1 - k), 0), (4, 0, 0), (8 + 6 * (1 - k), 0, 0), (12 - 6 * k, 0, 0), (12 - 4 * k, 0, 0), tR=V(-0.24, 0.8, 0.4).lerp(V(-0.12, 1.72, 0.2), k), tL=(0.13, 1.3 + 0.03 * sin(p, 4), 0.22),
                    sR=(-1, 0.1, 0.1), sL=(1, -0.6, 0))
    g['Mandi'] = putaran(105, 3, mandi)

    def panen(p):
        s = sin(p, 3)
        return pose((0, -0.05, 0), (-4, 6, 0), (-4, 4, 0), (-6 + 2 * s, 4, 0), (-26, 0, 0), tR=(-0.12, 1.42 + 0.05 * s, 0.24), tL=(0.08, 1.78 + 0.05 * s, 0.24), kL=(0.14, 0.08, 0.18), kR=(-0.13, 0.08, -0.18), jL=(0, 8, 0), jR=(0, -20, 0),
                    sR=(-1, -0.6, 0), sL=(1, -0.5, 0.1))
    g['Panen'] = putaran(90, 3, panen)

    def paku(p):
        u = (p * 2) % 1.0
        k = campur([(0, 0), (0.45, 1), (0.6, 1), (0.72, 0), (1, 0)], u)
        return pose((0, -0.04, 0), (3, 4 * k, 0), (6 - 2 * k, 0, 0), (8, -8 * k, 0), (2, 6, 0), tR=V(-0.06, 1.28, 0.45).lerp(V(-0.25, 1.52, 0.12), k), tL=(0.1, 1.24, 0.46), kL=(0.13, 0.08, 0.12), kR=(-0.12, 0.08, -0.14), sR=(-1, -0.2, -0.3))
    g['Paku'] = putaran(40, 2, paku)

    def pintu_besi(p):
        return pose((0, -0.03, 0.03), (4, 0, 0), (9 + sin(p), 0, 0), (12, 0, 0), (30 + 2 * sin(p), 0, 0), tR=(-0.12, 1.36, 0.46), tL=(LAMPU[0], LAMPU[1], LAMPU[2]), sR=(-0.8, -0.8, 0), telapakR=1, lentera=(1.2 * sin(p), 0, 0))
    g['Pintu_Besi'] = putaran(120, 6, pintu_besi)

    def buka(p):
        k = campur([(0, 0), (0.4, 1), (0.75, 1), (1, 0)], p)
        return pose((0, -0.03, 0.04 * k), (4 * k, -8 * k, 0), (6, 0, 0), (9, -6 * k, 0), (-9, 6 * k, 0), tR=V(-0.24, 0.87, 0.06).lerp(V(-0.12, 1.12, 0.48), k), tL=LAMPU)
    g['Buka'] = putaran(15, 1, buka)

    def lempar(p):
        bungkuk = campur([(0, 0), (0.28, 1), (0.36, 1), (0.55, 0), (1, 0)], p)
        t = campur([(0, (-0.24, 0.9, 0.1)), (0.28, (-0.12, 0.42, 0.22)), (0.36, (-0.12, 0.42, 0.22)), (0.55, (-0.3, 1.62, -0.12)), (0.66, (-0.16, 1.56, 0.42)), (0.8, (-0.05, 1.1, 0.42)), (1, (-0.24, 0.9, 0.1))], p)
        putar = campur([(0, 0), (0.4, 0), (0.55, -26), (0.68, 24), (1, 0)], p)
        return pose((0, -0.03 - 0.12 * bungkuk, -0.05 * bungkuk), (6 + 30 * bungkuk, putar * 0.3, 0), (6 + 18 * bungkuk, putar * 0.3, 0), (8 + 14 * bungkuk, putar * 0.4, 0), (-10 - 30 * bungkuk, -putar * 0.5, 0), tR=t, tL=(0.3, 0.95, 0.2),
                    kL=(0.13, 0.08, 0.16), kR=(-0.1, 0.08 + 0.3 * campur([(0, 0), (0.25, 1), (0.36, 1), (0.5, 0), (1, 0)], p), -0.12), sR=(-1, -0.1, -0.5), lentera=(10 * sin(p, 2), 0, 0))
    g['Lempar'] = putaran(21, 1, lempar)

    def tangkap(p):
        k = campur([(0, 0), (0.45, 1), (1, 1)], p)
        n = campur([(0, 0), (0.5, 0), (0.95, 1), (1, 1)], p)
        return pose((0, -0.03, 0.05 * k), (4 * k, 0, 0), (6, 0, 0), (9, 0, 0), (-6 + 4 * n, 0, 11 * n), tL=V(0.25, 0.95, 0.2).lerp(V(0.17, 1.40, 0.50), k), tR=V(-0.24, 0.9, 0.1).lerp(V(-0.17, 1.40, 0.50), k), sL=(0.8, -1, 0), sR=(-0.8, -1, 0),
                    kL=(0.11, 0.08, 0.12 * k), kR=(-0.1, 0.08, -0.05))
    g['Tangkap'] = putaran(30, 2, tangkap)

    def duduk_tangga(p):
        return pose((0, -0.47, 0), (10, 0, 0), (18 + 0.8 * sin(p, 2), 0, 0), (16, 0, 0), (18, 3 * sin(p), 0), tL=(0.03, 0.62, 0.52), tR=(-0.03, 0.60, 0.50), kL=(0.13, 0.08, 0.36), kR=(-0.13, 0.08, 0.36), sL=(1, -0.2, 0), sR=(-1, -0.2, 0))
    g['Duduk_Tangga'] = putaran(120, 6, duduk_tangga)

    def sulut(p):
        # bent over a lamp on a low chest, a match in the right hand
        k = campur([(0, 0), (0.2, 1), (0.8, 1), (1, 0)], p)
        return pose((0, -0.03 - 0.07 * k, -0.03 * k), (6 + 16 * k, 0, 0), (8 + 14 * k, 0, 0), (10 + 8 * k, 0, 0), (6 * k, 0, 0), tR=V(-0.2, 0.9, 0.16).lerp(V(-0.02 + 0.006 * sin(p, 9), 0.84, 0.52), k),
                    tL=(LAMPU[0] + 0.03 * k, LAMPU[1] - 0.12 * k, LAMPU[2] + 0.06 * k), kL=(0.12, 0.08, 0.1), kR=(-0.11, 0.08, -0.08), sR=(-1, -0.2, -0.4), lentera=(2 * sin(p, 2), 0, 0))
    g['Sulut'] = putaran(84, 3, sulut)

    def batuk(p):
        # three coughs into the fist
        h = sum(max(0, 1 - abs(p - t) / 0.055) for t in (0.24, 0.4, 0.6))
        k = campur([(0, 0), (0.16, 1), (0.74, 1), (1, 0)], p)
        return pose((0, -0.02 - 0.03 * h, 0), (4 + 5 * h, 0, 0), (7 + 6 * k + 9 * h, 0, 0), (10 + 6 * k + 8 * h, 0, 0), (4 * k + 8 * h, -8 * k, 0), tR=V(-0.24, 0.88, 0.1).lerp(V(-0.03, 1.42 - 0.05 * h, 0.27 + 0.03 * h), k),
                    tL=(LAMPU[0], LAMPU[1] + 0.02 * h, LAMPU[2]), sR=(-1, -0.7, 0), lentera=(9 * h, 0, 4 * h), kunci=(8 * h, 0, 0))
    g['Batuk'] = putaran(75, 1, batuk)

    def bicara(p):
        a, n = 0.5 + 0.5 * sin(p, 2, 0.1), 0.5 + 0.5 * sin(p, 3)
        return pose((0.015 * sin(p), -0.014, 0), (1, 2 * sin(p), 1.2 * sin(p)), (6, 0, 0), (8, 0, -1.2 * sin(p)), (-7 + 5 * n, 5 * sin(p, 1, 0.2), 2 * sin(p, 2)), tR=V(-0.23, 0.98, 0.22).lerp(V(-0.16, 1.14, 0.36), a),
                    tL=(LAMPU[0] + 0.01 * sin(p), LAMPU[1], LAMPU[2]), sR=(-1, -0.6, -0.2), lentera=(1.5 * sin(p, 2), 0, 2 * sin(p)))
    g['Bicara'] = putaran(120, 4, bicara)

    def telepon(p):
        return pose((0.01 * sin(p), -0.016, 0), (2, 0, 1.4 * sin(p)), (7, 0, 0), (9, 0, 0), (2 + 2 * sin(p, 2), 8 + 3 * sin(p), -9), tR=(-0.135, 1.53, 0.09), tL=(LAMPU[0] - 0.05, LAMPU[1] + 0.02, LAMPU[2] + 0.05), sR=(-1, -0.8, 0.2), telapakR=0)
    g['Telepon'] = putaran(120, 6, telepon)

    def duduk_bicara(p):
        a = 0.5 + 0.5 * sin(p, 2)
        return pose(**{**DUDUK, 'hip': (0, -0.42, -0.02)}, pinggul=(-4, 0, 0), punggung=(12 + 1 * sin(p, 2), 0, 0), dada=(12, 3 * sin(p), 0), kep=(4 + 4 * sin(p, 3), 10 * sin(p, 1, 0.3), 0), tL=(0.15, 0.60, 0.30),
                    tR=V(-0.14, 0.62, 0.32).lerp(V(-0.15, 0.86, 0.38), a), sR=(-1, -0.4, -0.3))
    g['Duduk_Bicara'] = putaran(120, 4, duduk_bicara)
    return g


def mandor(out):
    isi_lentera = bagian_lentera()                                # resets nothing, but build it before the scene
    reset()
    b = R.Ukir('Badan', 62)
    sarung(b)
    tubuh(b)
    kepala(b)
    sd, kc, ln = R.Ukir('Sandal', 5), R.Ukir('Kunci', 6), R.Ukir('Lentera', 7)
    sandal(sd)
    kunci(kc)
    ln.bone = 'Lentera'
    pegang = GELANG + V(-0.012, -0.105, 0.0)
    for bag in isi_lentera:
        awal = len(ln.v)
        geser = V(bag.at) + pegang - V(0, 0.352, 0.0295)
        for p, w in zip(bag.v, bag.w):
            ln.v.append(p + geser)
            ln.w.append(w)
            ln.g.append('Lentera')
        for f, c, al, m in zip(bag.faces, bag.fcol, bag.falong, bag.fmat):
            ln.faces.append(tuple(i + awal for i in f))
            ln.fcol.append(c)
            ln.falong.append(al)
            ln.fmat.append(m)
    report('Mandor', b, sd, kc, ln)
    rig = Rig('Rangka')
    B = rig.bone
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
    for k in (b, sd, kc, ln):
        mats = ['Cukil', 'CukilNyala'] if k is b else R.BAHAN
        used = sorted(set(k.fmat))
        k.fmat = [used.index(i) for i in k.fmat]
        ob = k.to_object([mats[i] for i in used])
        rig.bind(ob)
        obs.append(ob)
    for nm, fr in semua_gerak().items():
        gerak(rig, nm, fr)
    export(os.path.join(out, 'Rumah', 'Mandor.gltf'), obs, anim=True, blend=blend_path('Mandor'))


if __name__ == '__main__':
    mandor(out_dir())
