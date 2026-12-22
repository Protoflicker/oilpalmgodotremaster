"""Everything that hunts: the penghuni kebun, the bearded pig, the Sumatran tiger and the snake in the ferns.

The penghuni kebun wears the estate. A cloak of dead fronds, a crown of live ones and a mask sawn from a
frond base: standing still between the rows he is one more stunted palm.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403

EYE = 1             # material slot for eyes
LEAF = 2            # material slot for cloth and fronds


def blade(b, pts, width, col, dark, bones, both=True, wmax=0.4):
    """A long dead leaflet through pts (3 or 4 points). bones: one weight dict per point."""
    n = len(pts)
    pts = [V(p) for p in pts]
    t = (pts[-1] - pts[0]).normalized()
    out = V(pts[0].x, 0, pts[0].z)
    if out.length < 1e-3:
        out = V(0, 0, 1)
    s = t.cross(out.normalized()).normalized()
    prof = [0.55, 1.0, 0.8, 0.0] if n == 4 else [0.6, 1.0, 0.0]
    L = [p + s * width * prof[i] for i, p in enumerate(pts)]
    R = [p - s * width * prof[i] for i, p in enumerate(pts)]
    keel = [p + out.normalized() * width * 0.5 * (0 if i in (0, n - 1) else 1) for i, p in enumerate(pts)]
    for i in range(n - 1):
        for A, B, c in ((L, keel, col), (keel, R, dark)):
            quad = [(A[i], i), (B[i], i), (B[i + 1], i + 1), (A[i + 1], i + 1)]
            quad = [q for k, q in enumerate(quad) if k == 0 or (q[0] - quad[k - 1][0]).length > 1e-5]
            if len(quad) > 2 and (quad[-1][0] - quad[0][0]).length < 1e-5:
                quad.pop()
            if len(quad) < 3:
                continue
            ids = [b.vert(p, 0.0, 0.0, bones[k]) for p, k in quad]
            b.face(ids, c, t, LEAF)


# ================================================================ penghuni kebun
def penghuni(out):
    reset()
    b = Block('Penghuni', 12)
    r = b.rng
    SK, SD = mix('skin_dark', 'cloth_dark', 0.35), mix('skin_dark', 'black', 0.5)
    limb = lambda i, k: SK if k % 2 else mix(SK, SD, 0.7)
    # legs: long, thin, caked with laterite
    for s, q in ((-1, 'R'), (1, 'L')):
        x = 0.13 * s
        b.bone = 'Paha' + q
        b.tube([(x, 1.06, 0.0), (x * 1.15, 0.8, 0.03), (x * 1.2, 0.56, 0.05)], [0.1, 0.085, 0.062], 7, lambda i, k: 'cloth_dark' if i == 0 else limb(i, k), jit=0.06)
        b.bone = 'Betis' + q
        b.tube([(x * 1.2, 0.58, 0.05), (x * 1.2, 0.36, 0.0), (x * 1.2, 0.07, -0.02)], [0.064, 0.058, 0.036], 7, lambda i, k: limb(i, k) if i == 0 else mix('soil', 'soil_dark', 0.6 * (k % 2)), jit=0.05)
        b.box((0.1, 0.055, 0.25), (x * 1.25, 0.035, 0.05), (0, 6 * s, 0), mix('soil', 'soil_dark', 0.4), (0, 0, 1), (0.7, 0.85))
        for k in range(4):
            b.box((0.02, 0.028, 0.045), (x * 1.25 - 0.034 + 0.023 * k + 0.012 * s, 0.018, 0.185 - 0.006 * abs(k - 1.5)), (0, 6 * s, 0), 'soil', (0, 0, 1))
    # trunk of the body, bent forward
    b.bone = None
    sp = [((0, 1.0, 0.0), 0.15, {'Pinggul': 1}), ((0, 1.18, 0.02), 0.155, {'Pinggul': 0.5, 'Punggung': 0.5}), ((0, 1.42, 0.07), 0.19, {'Punggung': 1}),
          ((0, 1.62, 0.15), 0.21, {'Dada': 1}), ((0, 1.76, 0.22), 0.13, {'Dada': 1})]
    b.tube([p for p, _, _ in sp], [w for _, w, _ in sp], 8, lambda i, k: 'cloth_dark' if (i + k) % 2 else 'black', bones=[w for _, _, w in sp], flat=0.8, up=(1, 0, 0), jit=0.05)
    # neck and head: only the mask is meant to be seen
    b.bone = 'Kepala'
    b.tube([(0, 1.72, 0.2), (0, 1.84, 0.3)], [0.06, 0.055], 6, SD)
    b.push((0, 1.93, 0.36), (14, 0, 0))
    b.blob(0.115, (0, 0.02, -0.03), 2, 'black', (0.92, 1.18, 1.0), 0.05, (0, 1, 0))
    mask(b, 0.0)
    b.pop()
    # crown: live fronds bound to the back of the neck, spreading like a young palm
    for i in range(15):
        yaw = i * 137.5 + r.uniform(-9, 9)
        lift = 66 - 5.0 * i + r.uniform(-6, 6)
        ln = 0.62 + 0.035 * i
        green = i < 8
        c = mix('frond_new', 'frond', i / 8) if green else mix('frond_dead', 'frond_dead_dark', r.random() * 0.6)
        d = shade(c, 0.62)
        b.push((0, 1.9, 0.16), (0, yaw, 0))
        pth = []
        a, y, z = math.radians(lift), 0.0, 0.05
        for k in range(5):
            pth.append(V(0, y, z))
            a2 = a - math.radians(82) * (k / 4) ** 1.2
            y += math.sin(a2) * ln / 4
            z += math.cos(a2) * ln / 4
        wts = [{'Mahkota': 1}] * 5
        b.tube(pth, [0.016, 0.013, 0.01, 0.007, 0.003], 3, 'rib' if green else 'frond_dead_dark', (False, False), bones=wts, up=(1, 0, 0))
        for k in range(1, 5):
            for s in (-1, 1):
                for h in (0.0, 0.5):
                    if k == 4 and h:
                        continue
                    p = pth[k].lerp(pth[min(k + 1, 4)], h)
                    tan = (pth[min(k + 1, 4)] - pth[k - 1]).normalized()
                    l2 = 0.24 * (1.05 - 0.16 * k)
                    tip = p + (V(s, 0, 0) + tan * 1.0 + V(0, r.uniform(-0.5, 0.1), 0)).normalized() * l2
                    q = p.lerp(tip, 0.4) + tan * 0.02
                    q2 = p.lerp(tip, 0.4) - tan * 0.022
                    b.poly([p, q, tip] if s < 0 else [p, tip, q], c, tip - p, mat=LEAF)
                    b.poly([p, tip, q2] if s < 0 else [p, q2, tip], d, tip - p, mat=LEAF)
        b.pop()
    b.bone = None
    # cloak: two layers of dead leaflets hanging off the shoulders
    def cloak(n, y0, r0, y1, r1, w, off):
        for i in range(n):
            a = TAU * (i + off) / n + r.uniform(-0.05, 0.05)
            sx, cz = math.sin(a), math.cos(a)
            if cz > 0.86 and y1 < 0.9:
                continue                                     # parts a little at the front
            c0 = V(0, y0, 0.12)
            top = c0 + V(sx * r0, r.uniform(-0.03, 0.03), cz * r0 * 0.8)
            hem = V(sx * r1, y1 + r.uniform(-0.12, 0.1), cz * r1 * 0.92 - 0.02)
            m1 = top.lerp(hem, 0.3) + V(sx, 0, cz) * 0.075
            m2 = top.lerp(hem, 0.68) + V(sx, 0, cz) * 0.035
            back = 0.5 - 0.5 * cz
            low = {'JubahB': back, 'JubahD': 1 - back}
            mid = {'Dada': 0.55, 'JubahB': 0.45 * back, 'JubahD': 0.45 * (1 - back)}
            c = mix('frond_dead', 'frond_dead_dark', r.random() * 0.75)
            blade(b, [top, m1, m2, hem], w * r.uniform(0.8, 1.15), c, shade(c, 0.55), [{'Dada': 1}, {'Dada': 1}, mid, low])
    cloak(26, 1.72, 0.2, 0.5, 0.42, 0.062, 0.0)
    cloak(22, 1.79, 0.17, 0.98, 0.45, 0.07, 0.5)
    # arms: too long
    for s, q in ((-1, 'R'), (1, 'L')):
        b.bone = 'Lengan' + q
        b.tube([(0.2 * s, 1.66, 0.15), (0.3 * s, 1.44, 0.16), (0.33 * s, 1.2, 0.17)], [0.066, 0.052, 0.042], 7, limb, jit=0.05)
        b.bone = 'Tangan' + q
        b.tube([(0.33 * s, 1.21, 0.17), (0.345 * s, 1.0, 0.2), (0.35 * s, 0.82, 0.24)], [0.044, 0.038, 0.025], 7, limb, jit=0.05)
        b.box((0.035, 0.1, 0.075), (0.352 * s, 0.765, 0.255), (-12, 0, 0), SK, (0, 1, 0), 1.1)
        for k in range(4):
            z = 0.225 + 0.024 * k
            b.tube([(0.352 * s, 0.725, z), (0.345 * s, 0.66, z + 0.012), (0.325 * s, 0.6, z + 0.016)], [0.0125, 0.011, 0.005], 4, limb, up=(0, 0, 1))
        b.tube([(0.345 * s, 0.775, 0.295), (0.325 * s, 0.735, 0.33)], [0.0135, 0.007], 4, limb)
    body = b.to_object(('Cukil', 'CukilMata', 'CukilDaun'))
    report('Penghuni', b)
    # left hand: a parang. right hand: a torch. Separate, so the game can take the torch away.
    p = Block('Parang', 3)
    p.bone = 'TanganL'
    p.push((0.338, 0.70, 0.27), (78, 0, 0))
    p.tube([(0, -0.07, 0), (0, 0.08, 0)], [0.017, 0.015], 6, 'wood_dark', up=(0, 0, 1))
    prof = [(-0.018, 0.08), (0.02, 0.08), (0.03, 0.3), (0.045, 0.5), (0.02, 0.6), (-0.03, 0.55), (-0.02, 0.3)]
    for s in (1, -1):
        q = [V(0.005 * s, y, z) for z, y in prof]
        p.poly(q if s > 0 else list(reversed(q)), 'steel', (0, 1, 0))
        e = [V(0.0062 * s, 0.1, -0.017), V(0.0062 * s, 0.3, -0.0195), V(0.0062 * s, 0.55, -0.03), V(0.0062 * s, 0.53, -0.012), V(0.0062 * s, 0.3, -0.006), V(0.0062 * s, 0.1, -0.006)]
        p.poly(e if s < 0 else list(reversed(e)), 'bone', (0, 1, 0))
    p.pop()
    t = Block('Senter', 4)
    t.bone = 'TanganR'
    t.push((-0.338, 0.695, 0.262), (82, 0, 0))
    t.tube([(0, -0.09, 0), (0, 0.07, 0), (0, 0.1, 0), (0, 0.15, 0)], [0.02, 0.02, 0.034, 0.036], 8, lambda i, k: ('steel_dark', 'paint_red', 'steel')[i], (True, False))
    ids = [t.vert((0.031 * math.sin(TAU * k / 8), 0.145, 0.031 * math.cos(TAU * k / 8))) for k in range(8)]
    t.face(ids, 'lamp', (1, 0, 0), 1)
    t.pop()
    rig = Rig('Rangka')
    B = rig.bone
    B('Pinggul', (0, 1.0, 0), (0, 1.2, 0.02))
    B('Punggung', (0, 1.2, 0.02), (0, 1.5, 0.1), 'Pinggul')
    B('Dada', (0, 1.5, 0.1), (0, 1.74, 0.2), 'Punggung')
    B('Kepala', (0, 1.74, 0.2), (0, 2.05, 0.4), 'Dada')
    B('Mahkota', (0, 1.88, 0.16), (0, 2.3, 0.1), 'Dada')
    B('JubahB', (0, 1.4, 0.0), (0, 0.5, -0.3), 'Dada')
    B('JubahD', (0, 1.4, 0.25), (0, 0.5, 0.35), 'Dada')
    for s, q in ((-1, 'R'), (1, 'L')):
        B('Paha' + q, (0.13 * s, 1.04, 0), (0.155 * s, 0.57, 0.05), 'Pinggul')
        B('Betis' + q, (0.155 * s, 0.57, 0.05), (0.155 * s, 0.06, -0.02), 'Paha' + q)
        B('Lengan' + q, (0.2 * s, 1.66, 0.15), (0.33 * s, 1.2, 0.17), 'Dada')
        B('Tangan' + q, (0.33 * s, 1.2, 0.17), (0.35 * s, 0.8, 0.25), 'Lengan' + q)
    rig.build()
    obs = [rig.ob, body, p.to_object(('Cukil',)), t.to_object(('Cukil', 'CukilNyala'))]
    for o in obs[1:]:
        rig.bind(o)
    walk, run = {}, {}
    # walk: a slow stalk; the torch arm stays level, the blade arm hangs and drags
    for f, ph in ((0, 0), (5, 0.125), (10, 0.25), (15, 0.375), (20, 0.5), (25, 0.625), (30, 0.75), (35, 0.875), (40, 1.0)):
        s, c = math.sin(TAU * ph), math.cos(TAU * ph)
        walk[f] = {
            'Pinggul': ((4, 7 * s, 4 * c), (0.035 * c, -0.03 + 0.03 * math.cos(2 * TAU * ph + 0.6), 0)),
            'Punggung': (6, -5 * s, -3 * c), 'Dada': (5, -8 * s, -3 * c), 'Kepala': (-9, 9 * s, 3 * c),
            'Mahkota': (3 + 4 * math.sin(2 * TAU * ph + 0.8), 0, 4 * s), 'JubahB': (6 + 5 * math.sin(2 * TAU * ph), 0, 5 * s), 'JubahD': (-3 - 4 * math.sin(2 * TAU * ph), 0, 5 * s),
            'PahaL': (-26 * s, 0, 0), 'PahaR': (26 * s, 0, 0), 'BetisL': (10 + 26 * max(0, c), 0, 0), 'BetisR': (10 + 26 * max(0, -c), 0, 0),
            'LenganL': (14 * s + 6, 0, 8), 'TanganL': (-14, 0, 0), 'LenganR': (-32 - 3 * s, 0, -9), 'TanganR': (-46 + 3 * s, 8, 0),
        }
    # run: folded forward, arms reaching, the crown laid back by the wind
    for f, ph in ((0, 0), (2, 0.125), (4, 0.25), (6, 0.375), (8, 0.5), (10, 0.625), (12, 0.75), (14, 0.875), (16, 1.0)):
        s, c = math.sin(TAU * ph), math.cos(TAU * ph)
        run[f] = {
            'Pinggul': ((16, 10 * s, 0), (0, -0.05 + 0.07 * math.cos(2 * TAU * ph), 0)), 'Punggung': (14, -8 * s, 0), 'Dada': (10, -10 * s, 4 * s), 'Kepala': (-34, 12 * s, 0),
            'Mahkota': (-34 + 7 * math.sin(2 * TAU * ph), 0, 5 * s), 'JubahB': (38 + 10 * math.sin(2 * TAU * ph + 1), 0, 6 * s), 'JubahD': (6, 0, 6 * s),
            'PahaL': (-22 - 48 * s, 0, 0), 'PahaR': (-22 + 48 * s, 0, 0), 'BetisL': (34 + 44 * max(0, c), 0, 0), 'BetisR': (34 + 44 * max(0, -c), 0, 0),
            'LenganL': (-62 + 30 * s, 0, 14), 'TanganL': (-38, 0, 0), 'LenganR': (-66 - 22 * s, 0, -14), 'TanganR': (-34, 6, 0),
        }
    base = {'Pinggul': ((3, 0, 0), (0, -0.02, 0)), 'Punggung': (5, 0, 0), 'Dada': (6, 0, 0), 'Kepala': (-6, 0, 0), 'Mahkota': (0, 0, 0), 'JubahB': (2, 0, 0), 'JubahD': (-1, 0, 0),
            'PahaL': (-5, 0, 0), 'PahaR': (4, 0, 0), 'BetisL': (8, 0, 0), 'BetisR': (5, 0, 0), 'LenganL': (4, 0, 7), 'TanganL': (-10, 0, 0), 'LenganR': (-14, 0, -7), 'TanganR': (-34, 6, 0)}
    idle = {0: dict(base), 40: dict(base), 72: dict(base), 77: dict(base), 100: dict(base), 104: dict(base), 120: dict(base)}
    idle[40].update({'Dada': (8, 0, 0), 'Mahkota': (3, 0, 2), 'JubahB': (5, 0, 1)})
    idle[77].update({'Kepala': (-2, 0, 27), 'Mahkota': (1, 0, 3)})          # the head drops to one shoulder in one jerk
    idle[72].update({'Dada': (5, 0, 0)})
    idle[100].update({'Kepala': (-2, 0, 25), 'Dada': (8, 0, 0)})
    grab = {0: {k: v for k, v in run[0].items()},
            4: {**base, 'Pinggul': ((-6, 0, 0), (0, 0.05, -0.05)), 'Dada': (-14, 0, 0), 'Kepala': (14, 0, 0), 'LenganL': (-150, 0, 26), 'LenganR': (-150, 0, -26), 'TanganL': (-20, 0, 0), 'TanganR': (-20, 0, 0),
                'Mahkota': (22, 0, 0), 'JubahB': (24, 0, 0)},
            9: {**base, 'Pinggul': ((20, 0, 0), (0, -0.1, 0.42)), 'Punggung': (16, 0, 0), 'Dada': (12, 0, 0), 'Kepala': (-44, 0, 10), 'LenganL': (-92, -10, 4), 'LenganR': (-96, 10, -4), 'TanganL': (-24, 0, 0),
                'TanganR': (-22, 0, 0), 'Mahkota': (-36, 0, 0), 'JubahB': (40, 0, 0), 'PahaL': (-58, 0, 0), 'BetisL': (42, 0, 0), 'PahaR': (24, 0, 0), 'BetisR': (18, 0, 0)},
            30: {**base, 'Pinggul': ((22, 0, 0), (0, -0.12, 0.5)), 'Punggung': (17, 0, 0), 'Dada': (13, 0, 0), 'Kepala': (-48, 0, 24), 'LenganL': (-90, -14, 2), 'LenganR': (-94, 14, -2), 'TanganL': (-30, 0, 0),
                 'TanganR': (-28, 0, 0), 'Mahkota': (-30, 0, 0), 'JubahB': (34, 0, 0), 'PahaL': (-60, 0, 0), 'BetisL': (44, 0, 0), 'PahaR': (26, 0, 0), 'BetisR': (18, 0, 0)}}
    for nm, fr in (('Jalan', walk), ('Lari', run), ('Diam', idle), ('Tangkap', grab)):
        rig.action(nm, fr)
    export(os.path.join(out, 'Maling.gltf'), obs, anim=True, blend=blend_path('Penghuni'))


def mask(b, glow=0.0, eyes=True, seed_col='wood_grey'):
    """A frond base sawn off and hollowed: broad at the brow, narrow at the chin, two burned holes."""
    W = [(-0.05, -0.2), (0.05, -0.2), (0.105, -0.06), (0.15, 0.1), (0.175, 0.2), (0.06, 0.235), (-0.05, 0.225), (-0.18, 0.21), (-0.15, 0.09), (-0.1, -0.07)]
    depth = lambda x, y: 0.115 - 1.9 * x * x - 0.35 * max(0, y - 0.05) ** 1.2 * 0.6
    F = [V(x, y, depth(x, y)) for x, y in W]
    brow, nose, chin = V(0.0, 0.09, 0.155), V(0.004, -0.05, 0.172), V(0, -0.16, 0.135)
    eyeL = [(-0.112, 0.06), (-0.03, 0.03), (-0.032, 0.062), (-0.098, 0.1)]
    eyeR = [(0.112, 0.05), (0.098, 0.092), (0.034, 0.066), (0.03, 0.034)]
    pale, mid, dk = mix('bone', seed_col, 0.35), seed_col, mix(seed_col, 'wood_dark', 0.6)
    # facets of the face
    def f(p, c, al=(0, 1, 0)):
        b.poly(p, c, al)
    f([F[0], F[1], chin], mid)
    f([F[1], F[2], nose, chin], pale)
    f([chin, nose, F[9], F[0]], mid)
    f([F[2], F[3], brow, nose], mid)
    f([nose, brow, F[8], F[9]], pale)
    f([F[3], F[4], F[5], brow], pale)
    f([brow, F[5], F[6]], mid)
    f([brow, F[6], F[7], F[8]], pale)
    # sides, so it stands off the head
    for i in range(len(F)):
        j = (i + 1) % len(F)
        a, c = F[i], F[j]
        b.poly([a, V(a.x * 0.96, a.y, a.z - 0.05), V(c.x * 0.96, c.y, c.z - 0.05), c], dk, (0, 0, 1))
    # burned holes with something behind them
    for e, s in ((eyeL, -1), (eyeR, 1)):
        q = [V(x, y, 0.152 - 1.15 * abs(x) * 0.55 + 0.012) for x, y in e]
        b.poly(q, 'black', (1, 0, 0))
        if eyes:
            c = sum(q, V(0, 0, 0)) / 4 + V(0, -0.002, 0.004)
            b.poly([c + V(-0.026, -0.003, 0), c + V(0, -0.0125, 0), c + V(0.026, 0.002, 0), c + V(0, 0.0125, 0)], '#ffb648', (1, 0, 0), mat=EYE)
    # mouth: a saw cut; scorched knife lines on the cheeks
    m = lambda x, y: V(x, y, 0.158 + 0.012 - 0.9 * abs(x) * 0.6 - max(0, -0.05 - y) * 0.28)
    b.poly([m(-0.052, -0.118), m(0.0, -0.13), m(0.05, -0.112), m(0.002, -0.106)], 'black', (1, 0, 0))
    for s in (-1, 1):
        for k in range(2):
            x, y = s * (0.062 + 0.02 * k), -0.005 - 0.032 * k
            p = [m(x - 0.018 * s, y - 0.006), m(x + 0.03 * s, y + 0.012), m(x + 0.006 * s, y + 0.007)]
            b.poly(p if s > 0 else list(reversed(p)), 'soil_dark', (1, 0, 0), both=True)


# ================================================================ four-legged bodies
class Body:
    def __init__(self, keys, bones):
        self.k, self.bones = keys, bones

    def at(self, x):
        k = self.k
        for i in range(len(k) - 1):
            if x <= k[i + 1][0] or i == len(k) - 2:
                t = max(0.0, min(1.0, (x - k[i][0]) / (k[i + 1][0] - k[i][0])))
                return [lerp(k[i][j], k[i + 1][j], t) for j in range(1, 4)]

    def point(self, x, ang, off=0.0):
        cy, ry, rz = self.at(x)
        return V(x, cy + math.sin(ang) * (ry + off), math.cos(ang) * (rz + off))

    def weight(self, x):
        w = {}
        bs = self.bones
        if x <= bs[0][1]:
            return {bs[0][0]: 1.0}
        for (n0, x0), (n1, x1) in zip(bs[:-1], bs[1:]):
            if x <= x1:
                t = smooth((x - x0) / (x1 - x0))
                return {n0: 1 - t, n1: t} if 0 < t < 1 else ({n0: 1.0} if t <= 0 else {n1: 1.0})
        return {bs[-1][0]: 1.0}

    def skin(self, b, n, sides, col, jit=0.0, caps=(True, True)):
        x0, x1 = self.k[0][0], self.k[-1][0]
        rings = []
        for i in range(n + 1):
            x = lerp(x0, x1, i / n)
            rings.append([b.vert(self.point(x + b.rng.uniform(-jit, jit), TAU * k / sides - math.pi / 2, b.rng.uniform(-jit, jit)), 0, 0, self.weight(x)) for k in range(sides)])
        for i in range(n):
            for k in range(sides):
                k2 = (k + 1) % sides
                a = TAU * (k + 0.5) / sides - math.pi / 2
                b.face((rings[i][k], rings[i + 1][k], rings[i + 1][k2], rings[i][k2]), col(lerp(x0, x1, (i + 0.5) / n), a), (1, 0.12, 0))
        if caps[0]:
            b.face(rings[0], col(x0, 0), (0, 1, 0))
        if caps[1]:
            b.face(list(reversed(rings[-1])), col(x1, 0), (0, 1, 0))

    def stripe(self, b, x, a0, a1, w, col, slant=0.0, off=0.006, n=5):
        """A gouge laid over the hide from angle a0 to a1, widest near the top, running out to nothing."""
        L, R = [], []
        for i in range(n + 1):
            t = i / n
            a = lerp(a0, a1, t)
            xx = x + slant * t + 0.012 * math.sin(t * 9 + x * 40)
            ww = w * (math.sin(math.pi * min(1, 0.18 + t * 0.82)) ** 0.8)
            L.append((self.point(xx - ww / 2, a, off), self.weight(xx)))
            R.append((self.point(xx + ww / 2, a, off), self.weight(xx)))
        for i in range(n):
            q = [L[i], R[i], R[i + 1], L[i + 1]]
            if (a1 > a0):
                q.reverse()
            ids = [b.vert(p, 0, 0, wt) for p, wt in q]
            b.face(ids, col, L[i + 1][0] - L[i][0])


def leg(b, top, knee, foot, radii, col, bones, hoof, hoof_col, sides=7):
    b.bone = bones[0]
    b.tube([top, V(top).lerp(V(knee), 0.5) + V(0, 0, 0), knee], radii[:3], sides, col, jit=0.04, up=(0, 0, 1))
    b.bone = bones[1]
    b.tube([knee, V(knee).lerp(V(foot), 0.55), foot], radii[3:6], sides, col, jit=0.04, up=(0, 0, 1))
    f = V(foot)
    b.box(hoof, (f.x + hoof[0] * 0.18, hoof[1] / 2, f.z), (0, 0, 0), hoof_col, (1, 0, 0), (0.75, 0.85))
    b.bone = None


def quadruped_anims(rig, names, amp, spd, extra):
    """Idle, Chase (a gallop), Attack, Hurt. Legs swing about Z, forward is +Z rotation."""
    FL, FR, BL, BR = names
    idle, chase = {}, {}
    for f in (0, 15, 30, 45, 60):
        s = math.sin(TAU * f / 60)
        idle[f] = {'Pinggul': ((0, 0, 0), (0, 0.006 * s, 0)), 'Badan': (0, 0, 0.8 * s), 'Dada': (0, 0, -1.2 * s), 'Kepala': (0, 5 * math.sin(TAU * f / 60 + 1), extra['head'] + 5 * s), 'Ekor': (12 * s, 0, extra['tail'])}
        for n in names:
            idle[f]['Paha' + n] = (0, 0, 0)
            idle[f]['Kaki' + n] = (0, 0, 0)
    n = 8
    for i in range(n + 1):
        f, ph = round(i * spd / n), i / n
        g = lambda o: math.sin(TAU * (ph + o))
        chase[f] = {'Pinggul': ((0, 0, 7 * g(0.1)), (0, 0.05 * g(0.3) + 0.02, 0)), 'Badan': (0, 0, -9 * g(0.1)), 'Dada': (0, 0, -8 * g(0.05)), 'Kepala': (0, 0, extra['head'] + 9 * g(0.6)), 'Ekor': (0, 0, extra['run_tail'] + 9 * g(0.4))}
        for nm, o, k in ((FL, 0.0, 1), (FR, 0.1, 1), (BL, 0.48, -1), (BR, 0.58, -1)):
            s, c = g(o), math.cos(TAU * (ph + o))
            chase[f]['Paha' + nm] = (0, 0, amp * s)
            chase[f]['Kaki' + nm] = (0, 0, (-1 if k > 0 else 1) * (12 + 44 * max(0.0, c)) if k > 0 else 10 + 40 * max(0.0, c) - 30)
    rig.action('Idle', idle)
    rig.action('Chase', chase)
    rig.action('Attack', extra['attack'])
    rig.action('Hurt', extra['hurt'])


def rig_quad(name, hip, mid, chest, neck, nose, tail0, tail1, legs):
    rig = Rig(name)
    rig.bone('Pinggul', hip, mid)
    rig.bone('Badan', mid, chest, 'Pinggul')
    rig.bone('Dada', chest, neck, 'Badan')
    rig.bone('Kepala', neck, nose, 'Dada')
    rig.bone('Ekor', tail0, tail1, 'Pinggul')
    for q, (t, k, f, par) in legs.items():
        rig.bone('Paha' + q, t, k, par)
        rig.bone('Kaki' + q, k, f, 'Paha' + q)
    return rig.build()


# ================================================================ bearded pig (babi berjanggut), the wild pig of Sumatran estates
def babi(out):
    reset()
    b = Block('Babi', 31)
    r = b.rng
    body = Body([(-0.74, 0.56, 0.07, 0.06), (-0.68, 0.57, 0.17, 0.13), (-0.5, 0.57, 0.225, 0.175), (-0.2, 0.55, 0.225, 0.185), (0.12, 0.58, 0.265, 0.19), (0.3, 0.62, 0.275, 0.18), (0.46, 0.63, 0.2, 0.14)],
                [('Pinggul', -0.45), ('Badan', -0.05), ('Dada', 0.3)])
    hide = lambda x, a: mix('boar_dark', 'boar', max(0, math.sin(a)) * 0.7 + r.random() * 0.3) if math.sin(a) > -0.5 else mix('boar_dark', 'black', 0.35)
    body.skin(b, 9, 10, hide, 0.012)
    # bristles down the spine, tallest over the shoulders
    for i in range(30):
        x = lerp(-0.62, 0.44, i / 29)
        h = 0.05 + 0.13 * math.exp(-((x - 0.24) / 0.24) ** 2)
        for s in (-1, 1):
            p = body.point(x, math.pi / 2 + 0.1 * s, -0.01)
            w = body.weight(x)
            tip = p + V(-0.09, h * r.uniform(0.8, 1.15), 0.02 * s)
            ids = [b.vert(p + V(-0.022, 0, 0), 0, 0, w), b.vert(p + V(0.026, 0, 0), 0, 0, w), b.vert(tip, 0, 0, w)]
            b.face(ids if s > 0 else list(reversed(ids)), mix('boar_bristle', 'boar_dark', r.random() * 0.6), tip - p)
    # head: very long, with the pale beard that names the species
    b.bone = 'Kepala'
    hd = [((0.4, 0.62, 0), 0.165), ((0.52, 0.58, 0), 0.15), ((0.66, 0.5, 0), 0.105), ((0.8, 0.42, 0), 0.075), ((0.92, 0.355, 0), 0.06), ((0.945, 0.34, 0), 0.066)]
    b.tube([p for p, _ in hd], [w for _, w in hd], 8, lambda i, k: ('boar', 'boar_dark', 'boar', 'snout', 'snout')[i] if k % 2 else ('boar_dark', 'boar', 'boar_dark', 'boar', 'snout')[i], cap_col='snout', flat=0.86, up=(0, 0, 1))
    for s in (-1, 1):
        b.poly([(0.957, 0.345, 0.028 * s - 0.011), (0.957, 0.345, 0.028 * s + 0.011), (0.953, 0.37, 0.028 * s + 0.009), (0.953, 0.37, 0.028 * s - 0.009)], 'black', (0, 1, 0), both=True)
        b.tube([(0.8, 0.385, 0.062 * s), (0.835, 0.4, 0.105 * s), (0.83, 0.47, 0.12 * s)], [0.017, 0.013, 0.002], 5, 'bone')
        # ear
        b.poly([(0.44, 0.74, 0.07 * s), (0.5, 0.73, 0.1 * s), (0.4, 0.9, 0.13 * s)], 'boar_dark', (0, 1, 0), both=True)
        # beard: long hair swept back along the cheek, in two layers
        for row in range(2):
            for k in range(8):
                t = (k + 0.5 * row) / 8
                p = V(lerp(0.5, 0.84, t), lerp(0.53, 0.385, t) - 0.03 * row, (lerp(0.132, 0.064, t) - 0.012 * row) * s)
                ln = 0.17 * math.sin(math.pi * (0.25 + 0.62 * t)) * r.uniform(0.85, 1.12)
                tip = p + V(-ln * 0.95, -ln * (0.38 + 0.3 * row), 0.035 * s)
                pts = [p + V(-0.012, 0.022, 0.004 * s), p + V(0.014, -0.02, 0.004 * s), tip]
                b.poly(pts, mix(mix('boar_bristle', 'sack_dark', 0.55), 'boar_dark', r.random() * 0.45), tip - p, both=True)
        # eye
        # bulging, so it catches the light from the front as well as from the side
        b.mat = EYE
        b.blob(0.023, (0.615, 0.575, 0.092 * s), 1, '#ffb648', (1.15, 0.8, 0.9), 0.0)
        b.mat = 0
    b.bone = 'Ekor'
    b.tube([(-0.72, 0.62, 0), (-0.8, 0.54, 0.01), (-0.83, 0.38, 0.0)], [0.02, 0.013, 0.01], 4, 'boar_dark')
    for k in range(4):
        b.poly([(-0.83, 0.4, 0), (-0.83, 0.37, 0.012 - 0.008 * k), (-0.85, 0.28, 0.03 - 0.02 * k)], 'boar_bristle', (0, 1, 0), both=True)
    c = lambda i, k: 'boar_dark' if (i + k) % 2 else mix('boar_dark', 'black', 0.4)
    L = {}
    for s, q in ((1, 'KaD'), (-1, 'KiD')):
        L[q] = ((0.28, 0.5, 0.12 * s), (0.27, 0.27, 0.125 * s), (0.27, 0.05, 0.12 * s), 'Dada')
        leg(b, *L[q][:3], [0.1, 0.07, 0.045, 0.045, 0.032, 0.03], c, ('Paha' + q, 'Kaki' + q), (0.085, 0.055, 0.06), 'black')
    for s, q in ((1, 'KaB'), (-1, 'KiB')):
        L[q] = ((-0.5, 0.52, 0.11 * s), (-0.56, 0.3, 0.12 * s), (-0.52, 0.05, 0.12 * s), 'Pinggul')
        leg(b, *L[q][:3], [0.125, 0.085, 0.048, 0.046, 0.032, 0.03], c, ('Paha' + q, 'Kaki' + q), (0.085, 0.055, 0.06), 'black')
    ob = b.to_object(('Cukil', 'CukilMata'))
    report('Babi Hutan', b)
    rig = rig_quad('Rangka', (-0.55, 0.58, 0), (-0.1, 0.58, 0), (0.2, 0.6, 0), (0.42, 0.62, 0), (0.9, 0.36, 0), (-0.72, 0.62, 0), (-0.83, 0.38, 0), L)
    rig.bind(ob)
    atk = {0: {'Kepala': (0, 0, -16), 'Dada': (0, 0, -6), 'Pinggul': ((0, 0, 0), (0, 0, 0))}, 5: {'Kepala': (0, 0, -34), 'Dada': (0, 0, -12), 'Pinggul': ((0, 0, -4), (-0.12, 0, 0))},
           9: {'Kepala': (0, 0, 10), 'Dada': (0, 0, 9), 'Pinggul': ((0, 0, 5), (0.32, 0.05, 0))}, 14: {'Kepala': (0, 6, 6), 'Dada': (0, 0, 8), 'Pinggul': ((0, 0, 4), (0.3, 0.03, 0))}, 22: {'Kepala': (0, 0, -6), 'Dada': (0, 0, 0), 'Pinggul': ((0, 0, 0), (0, 0, 0))}}
    hurt = {0: {'Kepala': (0, 0, 0), 'Pinggul': ((0, 0, 0), (0, 0, 0))}, 4: {'Kepala': (24, 18, 20), 'Pinggul': ((9, 0, -5), (-0.08, -0.05, 0))}, 20: {'Kepala': (-14, -14, 6), 'Pinggul': ((-5, 0, 0), (0, -0.04, 0))},
            36: {'Kepala': (0, 0, 0), 'Pinggul': ((0, 0, 0), (0, 0, 0))}}
    quadruped_anims(rig, ('KaD', 'KiD', 'KaB', 'KiB'), 44, 13, dict(head=-4, tail=0, run_tail=-70, attack=atk, hurt=hurt))
    export(os.path.join(out, 'Babi Hutan.gltf'), [rig.ob, ob], anim=True, blend=blend_path('Babi'))


# ================================================================ Sumatran tiger
def harimau(out):
    reset()
    b = Block('Harimau', 47)
    r = b.rng
    body = Body([(-1.12, 0.86, 0.1, 0.09), (-1.04, 0.86, 0.2, 0.15), (-0.8, 0.86, 0.27, 0.21), (-0.4, 0.82, 0.265, 0.205), (0.0, 0.83, 0.3, 0.215), (0.4, 0.88, 0.335, 0.225), (0.62, 0.92, 0.29, 0.19), (0.8, 0.95, 0.21, 0.16)],
                [('Pinggul', -0.7), ('Badan', -0.15), ('Dada', 0.4)])

    def hide(x, a):
        s = math.sin(a)
        if s < -0.55:
            return mix('tiger_light', 'tiger', 0.12)
        return mix('tiger', '#a8551c', 0.75 * max(0, s) * r.random()) if s > -0.15 else mix('tiger', 'tiger_light', 0.35)
    body.skin(b, 11, 11, hide, 0.012)
    for i in range(19):                                       # stripes, cut the way a gouge would cut them
        x = lerp(-1.0, 0.72, i / 18) + r.uniform(-0.02, 0.02)
        for s in (-1, 1):
            a0 = math.pi / 2 + 0.05 * s
            a1 = math.pi / 2 - s * r.uniform(1.5, 2.25)
            body.stripe(b, x, a0, a1, r.uniform(0.05, 0.075), 'tiger_stripe', -0.13 + r.uniform(-0.04, 0.04))
            if i % 2:
                body.stripe(b, x + 0.05, math.pi / 2 - s * 1.25, math.pi / 2 - s * 2.35, 0.038, 'tiger_stripe', -0.05)
    b.bone = 'Kepala'
    b.push((0.98, 1.02, 0))
    # Read from the front first: this is the face that fills the screen when the tiger wins.
    R = 0.21
    b.blob(R, (0, 0, 0), 2, lambda: mix('tiger', '#a8551c', r.random() * 0.4), (1.0, 0.97, 1.06), 0.03, (1, 0, 0))

    def decal(d, off, pts, col, along, mat=None, s=1):
        """Flat patch lying on the skull. d: direction from the middle of the head; pts: (outward, up)."""
        n = V(d[0], d[1], d[2] * s).normalized()
        up = (V(0, 1, 0) - n * n.y).normalized()
        out = up.cross(n) * -1
        if out.z * s < 0:
            out = -out
        c = V(n.x * R, n.y * R * 0.97, n.z * R * 1.06) + n * off
        b.poly([c + out * x + up * y for x, y in pts], col, out * along[0] + up * along[1], mat=mat, both=True)

    b.box((0.17, 0.105, 0.21), (0.2, -0.052, 0), (0, 0, -5), 'tiger_light', (1, 0, 0), (0.82, 0.7), 0.045)    # muzzle
    b.poly([(0.166, 0.085, -0.05), (0.166, 0.085, 0.05), (0.29, 0.012, 0.036), (0.29, 0.012, -0.036)], mix('tiger', '#a8551c', 0.5), (1, -0.5, 0), both=True)
    b.poly([(0.293, 0.012, -0.044), (0.293, 0.012, 0.044), (0.306, -0.02, 0.02), (0.31, -0.036, 0), (0.306, -0.02, -0.02)], '#8f3f38', (0, 0, 1), both=True)
    b.poly([(0.304, -0.036, -0.007), (0.304, -0.036, 0.007), (0.296, -0.1, 0.007), (0.296, -0.1, -0.007)], 'black', (0, 1, 0), both=True)
    b.box((0.14, 0.13, 0.15), (0.15, -0.14, 0), (0, 0, -8), '#4a100f', (0, 0, 1))                            # open mouth
    b.poly([(0.226, -0.12, -0.045), (0.226, -0.12, 0.045), (0.25, -0.2, 0.036), (0.25, -0.2, -0.036)], '#b8483c', (0, 1, 0), both=True)
    b.box((0.17, 0.045, 0.145), (0.165, -0.222, 0), (0, 0, -14), 'tiger_light', (1, 0, 0), (0.95, 0.9), 0.03)      # jaw
    for k in range(5):
        b.poly([(0.272, -0.103, -0.04 + 0.02 * k - 0.008), (0.272, -0.103, -0.04 + 0.02 * k + 0.008), (0.274, -0.122, -0.04 + 0.02 * k)], 'bone', (0, 1, 0), both=True)
    for s in (-1, 1):
        b.tube([(0.262, -0.095, 0.066 * s), (0.272, -0.14, 0.066 * s), (0.266, -0.196, 0.06 * s)], [0.018, 0.013, 0.002], 5, 'bone')
        b.tube([(0.236, -0.215, 0.05 * s), (0.25, -0.145, 0.05 * s)], [0.014, 0.002], 5, 'bone')
        for k in range(3):                                    # whisker marks
            b.poly([(0.26 - 0.045 * k, -0.045 - 0.014 * k, (0.092 + 0.009 * k) * s), (0.235 - 0.045 * k, -0.04 - 0.014 * k, (0.099 + 0.009 * k) * s), (0.232 - 0.045 * k, -0.055 - 0.014 * k, (0.101 + 0.009 * k) * s)], 'tiger_stripe', (1, 0, 0), both=True)
        # ears: dark rim, pale inside
        b.poly([(-0.02, 0.15, 0.075 * s), (-0.01, 0.12, 0.17 * s), (-0.03, 0.2, 0.215 * s), (-0.05, 0.255, 0.18 * s), (-0.04, 0.235, 0.11 * s)], 'tiger_stripe', (0, 1, 0), both=True)
        b.poly([(-0.005, 0.15, 0.1 * s), (0.0, 0.135, 0.158 * s), (-0.018, 0.195, 0.19 * s), (-0.034, 0.222, 0.165 * s), (-0.028, 0.21, 0.125 * s)], 'tiger_light', (0, 1, 0), both=True)
        # face paint: pale cheek and brow, black strokes between them, slanted yellow eye
        decal((0.72, -0.32, 0.62), 0.008, [(-0.07, -0.02), (0.02, -0.07), (0.085, -0.02), (0.06, 0.055), (-0.03, 0.05)], 'tiger_light', (1, 0.3), s=s)
        for k in range(3):
            decal((0.60, -0.12 - 0.2 * k, 0.78), 0.016, [(-0.05, 0.012), (0.02, -0.012), (0.08, 0.018), (0.02, 0.012)], 'tiger_stripe', (1, 0), s=s)
        decal((0.80, 0.52, 0.42), 0.010, [(-0.045, -0.03), (0.03, -0.022), (0.075, 0.015), (0.035, 0.045), (-0.04, 0.025)], 'tiger_light', (1, 0.4), s=s)
        decal((0.72, 0.68, 0.36), 0.015, [(-0.05, -0.002), (0.025, 0.004), (0.09, -0.012), (0.03, 0.034)], 'tiger_stripe', (1, 0), s=s)
        decal((0.50, 0.84, 0.30), 0.015, [(-0.05, -0.006), (0.02, 0.0), (0.075, -0.014), (0.02, 0.026)], 'tiger_stripe', (1, 0), s=s)
        decal((0.86, 0.24, 0.45), 0.014, [(-0.062, -0.02), (-0.01, -0.04), (0.05, -0.012), (0.07, 0.034), (0.008, 0.034)], 'black', (1, 0.4), s=s)
        decal((0.86, 0.24, 0.45), 0.021, [(-0.036, -0.009), (-0.004, -0.024), (0.036, 0.0), (0.042, 0.021), (0.004, 0.021)], '#f2e04e', (1, 0.4), mat=EYE, s=s)
        decal((0.86, 0.24, 0.45), 0.025, [(-0.006, -0.016), (0.007, -0.002), (0.004, 0.017), (-0.007, 0.004)], 'black', (0, 1), s=s)
        # ruff: the big pale side-whiskers of a Sumatran male, standing out all round the face
        for k in range(9):
            a = lerp(-1.95, 0.55, k / 8)
            d = V(0.0, math.sin(a), math.cos(a) * s)
            p = V(-0.03, 0, 0) + V(0, d.y * R * 0.8, d.z * R * 0.86)
            ln = 0.15 if k % 2 else 0.115
            tip = p + d * ln + V(-0.05, -0.02, 0)
            w = V(0, d.z, -d.y) * 0.036
            b.poly([p - w, p + w, tip], 'tiger_light' if k % 2 else 'tiger', tip - p, both=True)
            q = V(0.006, 0, 0)
            b.poly([p + d * 0.035 - w * 0.34 + q, p + d * 0.035 + w * 0.34 + q, p.lerp(tip, 0.86) + q], 'tiger_stripe', tip - p, both=True)
    b.poly([(0.176, 0.105, -0.012), (0.176, 0.105, 0.012), (0.1, 0.19, 0.016), (0.1, 0.19, -0.016)], 'tiger_stripe', (0, 1, 0), both=True)
    b.pop()
    b.bone = 'Ekor'
    tl = [(-1.08, 0.9, 0), (-1.28, 0.78, 0), (-1.46, 0.6, 0.01), (-1.66, 0.5, 0.02), (-1.86, 0.52, 0.02), (-2.0, 0.6, 0.0)]
    path = [V(*tl[i]).lerp(V(*tl[i + 1]), h) for i in range(5) for h in (0, 0.55)] + [V(*tl[-1])]
    b.tube(path, [0.05, 0.047, 0.044, 0.041, 0.04, 0.038, 0.037, 0.035, 0.034, 0.032, 0.012], 6, lambda i, k: 'tiger_stripe' if i % 2 or i > 8 else 'tiger')
    c = lambda i, k: ('tiger' if k % 3 else mix('tiger', 'tiger_light', 0.6))
    L = {}
    for s, q in ((1, 'KaD'), (-1, 'KiD')):
        L[q] = ((0.44, 0.82, 0.16 * s), (0.42, 0.44, 0.17 * s), (0.46, 0.07, 0.16 * s), 'Dada')
        leg(b, *L[q][:3], [0.15, 0.115, 0.085, 0.085, 0.066, 0.06], c, ('Paha' + q, 'Kaki' + q), (0.2, 0.085, 0.15), 'tiger_light')
    for s, q in ((1, 'KaB'), (-1, 'KiB')):
        L[q] = ((-0.78, 0.84, 0.14 * s), (-0.82, 0.46, 0.16 * s), (-0.78, 0.07, 0.15 * s), 'Pinggul')
        leg(b, *L[q][:3], [0.19, 0.145, 0.085, 0.082, 0.058, 0.055], c, ('Paha' + q, 'Kaki' + q), (0.2, 0.085, 0.14), 'tiger_light')
    for q, (t, k, f, _) in L.items():                          # bands on the legs
        s = 1 if t[2] > 0 else -1
        for j in range(4):
            u = 0.15 + 0.2 * j
            p = V(t).lerp(V(k), u)
            rr = lerp(0.17, 0.095, u) if 'B' in q[-1] else lerp(0.142, 0.092, u)
            b.bone = 'Paha' + q
            A = [p + V(math.cos(a) * rr, 0.015 * math.sin(a * 3), math.sin(a) * rr * s) for a in (0.25, 0.9, 1.57, 2.25, 2.9)]
            for i in range(4):
                h0, h1 = 0.026 * math.sin(math.pi * (i + 0.15) / 4.3), 0.026 * math.sin(math.pi * (i + 1.15) / 4.3)
                b.poly([A[i] + V(0, h0, 0), A[i] - V(0, h0, 0), A[i + 1] - V(0, h1, 0), A[i + 1] + V(0, h1, 0)], 'tiger_stripe', A[i + 1] - A[i], both=True)
    b.bone = None
    ob = b.to_object(('Cukil', 'CukilMata'))
    report('Harimau', b)
    rig = rig_quad('Rangka', (-0.85, 0.88, 0), (-0.25, 0.86, 0), (0.3, 0.9, 0), (0.78, 0.97, 0), (1.25, 0.98, 0), (-1.08, 0.9, 0), (-1.9, 0.52, 0), L)
    rig.bind(ob)
    atk = {0: {'Kepala': (0, 0, -8), 'Dada': (0, 0, -4), 'Pinggul': ((0, 0, 0), (0, 0, 0)), 'PahaKaD': (0, 0, 0), 'PahaKiD': (0, 0, 0), 'KakiKaD': (0, 0, 0)},
           5: {'Kepala': (0, 0, -12), 'Dada': (0, 0, 10), 'Pinggul': ((0, 0, 4), (-0.15, -0.06, 0)), 'PahaKaD': (-20, 0, 50), 'PahaKiD': (0, 0, 20), 'KakiKaD': (0, 0, 20)},
           9: {'Kepala': (0, 0, -9), 'Dada': (0, 0, 6), 'Pinggul': ((0, 0, 3), (0.3, 0.0, 0)), 'PahaKaD': (-46, 0, 92), 'PahaKiD': (0, 0, 24), 'KakiKaD': (0, 0, -30)},
           15: {'Kepala': (0, 5, -11), 'Dada': (0, 0, 6), 'Pinggul': ((0, 0, 3), (0.32, -0.02, 0)), 'PahaKaD': (-42, 0, 86), 'PahaKiD': (0, 0, 26), 'KakiKaD': (0, 0, -36)},
           26: {'Kepala': (0, 0, -4), 'Dada': (0, 0, 0), 'Pinggul': ((0, 0, 0), (0, 0, 0)), 'PahaKaD': (0, 0, 0), 'PahaKiD': (0, 0, 0), 'KakiKaD': (0, 0, 0)}}
    hurt = {0: {'Kepala': (0, 0, 0), 'Pinggul': ((0, 0, 0), (0, 0, 0))}, 4: {'Kepala': (20, 22, 16), 'Pinggul': ((6, 0, -4), (-0.1, -0.05, 0))}, 20: {'Kepala': (-10, -12, 4), 'Pinggul': ((-4, 0, 0), (0, -0.04, 0))},
            36: {'Kepala': (0, 0, 0), 'Pinggul': ((0, 0, 0), (0, 0, 0))}}
    quadruped_anims(rig, ('KaD', 'KiD', 'KaB', 'KiB'), 40, 17, dict(head=-6, tail=0, run_tail=-26, attack=atk, hurt=hurt))
    export(os.path.join(out, 'Harimau.gltf'), [rig.ob, ob], anim=True, blend=blend_path('Harimau'))


# ================================================================ the snake that waits in the ferns
def ular(out):
    """Sumatran spitting cobra (Naja sumatrana), the one estate workers really do meet. Faces +X.
    Its spread hood and pale throat are what you see through the fronds; the rest is nearly black."""
    reset()
    b = Block('Ular', 5)
    DARK, SHEEN, PALE, BAND = '#26221f', '#4a4038', '#e9d9a0', '#3a2a26'
    path, rad = [], []
    for i in range(30):                                       # two loose coils on the ground
        t = i / 29
        a = t * TAU * 1.75 + 0.6
        rr = 0.33 - 0.15 * t
        path.append((math.cos(a) * rr - 0.05, 0.045 + 0.06 * t, math.sin(a) * rr))
        rad.append(0.010 + 0.040 * min(1, t * 2.2) ** 0.7)
    b.tube(path, rad, 7, lambda i, k: SHEEN if (i + k) % 5 == 0 else (PALE if k == 5 else DARK), up=(0, 1, 0))
    # raised body: rings that widen into the hood; front half pale, two dark bands across the throat
    e = V(*path[-1])
    N, S = 13, 10
    rings = []
    for j in range(N):
        u = j / (N - 1)
        c = e.lerp(V(-0.02, 0.62, 0), smooth(u)) + V(-0.075 * math.sin(math.pi * u), 0, 0)
        hood = math.exp(-((u - 0.72) / 0.17) ** 2)
        wid, thick = 0.046 + 0.112 * hood, 0.044 - 0.016 * hood
        lean = V(0.10 * hood * 0.35, 0, 0)
        ring = []
        for k in range(S):
            q = TAU * k / S
            ring.append(b.vert(c + lean * abs(math.sin(q)) + V(math.cos(q) * thick, 0, math.sin(q) * wid)))
        rings.append(ring)
    for j in range(N - 1):
        for k in range(S):
            k2 = (k + 1) % S
            front = math.cos(TAU * (k + 0.5) / S) > 0.1
            col = (BAND if j in (6, 9) else mix(PALE, '#c9a85c', 0.15 * (j % 2))) if front else (SHEEN if (j + k) % 4 == 0 else DARK)
            b.face((rings[j][k], rings[j + 1][k], rings[j + 1][k2], rings[j][k2]), col, (0, 0, 1) if front else (0, 1, 0))
    # head: mouth wide open
    b.push((-0.01, 0.635, 0))
    HEAD = '#8a6a43'                                          # lighter than the body, or the head is lost at night
    b.box((0.10, 0.07, 0.112), (-0.005, 0.016, 0), (0, 0, 6), HEAD, (1, 0, 0), (0.8, 0.72), 0.02)
    b.box((0.13, 0.044, 0.104), (0.07, 0.044, 0), (0, 0, 13), HEAD, (1, 0, 0), (0.86, 0.7), 0.022)       # upper jaw
    b.box((0.12, 0.018, 0.076), (0.052, -0.052, 0), (0, 0, -36), PALE, (1, 0, 0), (0.92, 0.9), 0.02)       # lower jaw
    b.poly([(0.0, 0.0, -0.036), (0.0, 0.0, 0.036), (0.128, 0.034, 0.03), (0.128, 0.034, -0.03)], '#8e2a26', (1, 0, 0), both=True)
    b.poly([(0.0, 0.0, -0.034), (0.0, 0.0, 0.034), (0.092, -0.07, 0.028), (0.092, -0.07, -0.028)], '#c2524a', (1, 0, 0), both=True)
    b.poly([(0.004, 0.012, -0.034), (0.004, 0.012, 0.034), (0.004, -0.03, 0.03), (0.004, -0.03, -0.03)], '#3a0d0d', (0, 0, 1), both=True)
    for s in (-1, 1):
        b.tube([(0.118, 0.034, 0.024 * s), (0.124, 0.002, 0.024 * s), (0.114, -0.024, 0.022 * s)], [0.0075, 0.005, 0.0008], 5, 'bone')
        # eyes on the front corners of the jaw, under a heavy brow, so they show head-on
        b.poly([(0.122, 0.052, 0.049 * s), (0.139, 0.052, 0.030 * s), (0.137, 0.074, 0.030 * s), (0.118, 0.080, 0.050 * s)], '#ffb648', (1, 0, 0), mat=EYE, both=True)
        b.poly([(0.110, 0.076, 0.055 * s), (0.142, 0.068, 0.022 * s), (0.138, 0.084, 0.022 * s), (0.106, 0.096, 0.052 * s)], DARK, (1, 0, 0), both=True)
    b.poly([(0.05, -0.022, -0.005), (0.05, -0.022, 0.005), (0.16, -0.036, 0.006), (0.215, -0.02, 0.026), (0.168, -0.036, 0.0), (0.215, -0.02, -0.026), (0.16, -0.036, -0.006)], '#7d1f2a', (1, 0, 0), both=True)
    b.pop()
    report('Ular', b)
    export(os.path.join(out, 'Ular.gltf'), [b.to_object(('Cukil', 'CukilMata'))], blend=blend_path('Ular'))


if __name__ == '__main__':
    o = out_dir()
    which = [a[7:] for a in sys.argv if a.startswith('--only=')]
    for nm, fn in (('penghuni', penghuni), ('babi', babi), ('harimau', harimau), ('ular', ular)):
        if not which or nm in which:
            fn(o)
