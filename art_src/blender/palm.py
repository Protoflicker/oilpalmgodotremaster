"""Oil palms: the harvest palm (pruned, paint ring), the row palm (unkempt) and their far versions.

Run: blender -b --python palm.py -- [--out=<folder>]
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403

GOLD = 137.508


def frond_path(length, lift, droop, n):
    """Side view of an arching midrib. Returns (outward, up) points and the tangent angles."""
    pts, a, x, y = [(0.0, 0.0)], math.radians(lift), 0.0, 0.0
    for i in range(n):
        t = (i + 0.5) / n
        ang = a - math.radians(droop) * smooth(t) * (0.55 + 0.45 * t)
        x += math.cos(ang) * length / n
        y += math.sin(ang) * length / n
        pts.append((x, y))
    return pts


def frond(b, yaw, base_r, base_y, length, lift, droop, col, dark, pairs=15, dead=False, phase=0.0, leaf_len=0.95, roll=0.0):
    r = b.rng
    n = 6
    side = frond_path(length, lift, droop, n)
    b.push((0, base_y, 0), (0, yaw, 0)).push((0, 0, base_r), (0, 0, roll))
    path = [V(0, y, x) for x, y in side]
    sw = [0.0, 0.01, 0.03, 0.07, 0.12, 0.18, 0.24]
    rad = [0.085, 0.052, 0.038, 0.029, 0.021, 0.013, 0.005]
    b.tube(path, rad, 3, mix(col, 'rib', 0.65) if not dead else 'frond_dead_dark', (False, False), sway=sw, phase=phase,
           up=(1, 0, 0), flat=0.8)

    def at(t):
        f = t * n
        i = min(int(f), n - 1)
        k = f - i
        return path[i].lerp(path[i + 1], k), (path[i + 1] - path[i]).normalized(), lerp(sw[i], sw[i + 1], k)

    for i in range(pairs):
        t = 0.17 + 0.83 * (i + 0.35) / pairs
        p, tan, w = at(min(t, 0.995))
        nrm = tan.cross(V(1, 0, 0)).normalized()
        if nrm.y < 0:
            nrm = -nrm
        ll = leaf_len * (0.5 + 0.62 * math.sin(math.pi * (0.13 + 0.8 * t)) ** 0.8) * r.uniform(0.85, 1.12)
        fwd = 0.35 + 0.85 * t
        for s in (-1, 1):
            # leaflets leave the midrib at uneven angles: the ruffled look that sets oil palm apart
            up = r.choice((0.42, 0.08, -0.28)) if not dead else r.uniform(-0.9, -0.5)
            d = (V(s, 0, 0) + tan * fwd + nrm * up).normalized()
            tip = p + d * ll + V(0, -1, 0) * ll * (0.24 if not dead else 0.42)
            wd = 0.062 + 0.02 * r.random()
            wv = d.cross(nrm).normalized() * wd * s
            mid = p.lerp(tip, 0.42)
            keel = nrm * 0.03
            c1 = mix(col, dark, r.uniform(0, 0.35))
            c2 = mix(col, dark, r.uniform(0.6, 1.0))
            sws = [w, w + 0.02, w + 0.07]
            b.poly([p + keel, mid - wv, tip] if s > 0 else [p + keel, tip, mid - wv], c1, d, [sws[0], sws[1], sws[2]] if s > 0 else [sws[0], sws[2], sws[1]], phase)
            b.poly([p + keel, tip, mid + wv] if s > 0 else [p + keel, mid + wv, tip], c2, d, [sws[0], sws[2], sws[1]] if s > 0 else [sws[0], sws[1], sws[2]], phase)
    b.pop().pop()


def frond_far(b, yaw, base_r, base_y, length, lift, droop, col, dark, phase=0.0, teeth=5):
    """Same arch, cut as one saw-toothed blade per side."""
    n = 3
    side = frond_path(length, lift, droop, n)
    b.push((0, base_y, 0), (0, yaw, 0)).push((0, 0, base_r))
    path = [V(0, y, x) for x, y in side]

    def at(t):
        f = min(t, 0.999) * n
        i = int(f)
        return path[i].lerp(path[i + 1], f - i), (path[i + 1] - path[i]).normalized()

    for s in (-1, 1):
        for i in range(teeth):
            t0, t1 = 0.12 + 0.88 * i / teeth, 0.12 + 0.88 * (i + 1) / teeth
            p0, _ = at(t0)
            p1, tan = at(t1)
            w = 0.85 * math.sin(math.pi * (0.16 + 0.78 * (t0 + t1) / 2)) ** 0.7
            tip = p1 + V(s * w, -0.2 * w, 0) + tan * 0.3
            c = mix(col, dark, 0.15 if (i + s) % 2 else 0.75)
            sw = [0.2 * t0, 0.2 * t1, 0.2 * t1 + 0.05]
            pts = [p0, p1, tip] if s > 0 else [p0, tip, p1]
            b.poly(pts, c, tip - p0, sw if s > 0 else [sw[0], sw[2], sw[1]], phase)
    b.pop().pop()


def trunk(b, top, stubs, ring=False, ferns=0, r0=0.43, r1=0.31, moss=0.25):
    r = b.rng
    prof = [(r0 * 1.22, -0.2), (r0 * 1.08, 0.12), (r0, 0.55), ((r0 + r1) / 2, top * 0.45), (r1 * 1.03, top * 0.8), (r1, top)]
    b.lathe(prof, 9, lambda i, k: mix('trunk_dark', 'trunk', 0.35 * ((i * 3 + k * 5) % 4) / 3), 'ring', jit=0.05)
    for i in range(stubs):
        t = (i + 0.5) / stubs
        y = 0.12 + (top - 0.25) * t
        rad = lerp(r0, r1, smooth(t)) * 0.93
        yaw = i * GOLD + r.uniform(-5, 5)
        w = r.uniform(0.105, 0.14)
        ln = r.uniform(0.13, 0.2) * (0.75 + 0.45 * t)
        b.push((0, y, 0), (0, yaw, 0)).push((0, 0, rad), (r.uniform(-52, -38), 0, r.uniform(-7, 7)))
        # the butt left behind when a frond is cut: broad at the trunk, sawn off square at the end
        c = mix('trunk', 'trunk_dark', r.random() * 0.7)
        if r.random() < moss:
            c = mix(c, 'moss', 0.6)
        cut = mix('trunk_cut', 'trunk', r.random() * 0.75)
        a = [b.vert(p) for p in ((-w, -0.05, 0), (w, -0.05, 0), (w * 0.72, 0.05, 0), (-w * 0.72, 0.05, 0))]
        e = [b.vert(p) for p in ((-w * 0.72, -0.045, ln), (w * 0.72, -0.045, ln), (w * 0.5, 0.035, ln), (-w * 0.5, 0.035, ln))]
        for k in range(4):
            k2 = (k + 1) % 4
            b.face((a[k], a[k2], e[k2], e[k]), c if k != 2 else shade(c, 1.18), (0, 0, 1))
        b.face(e, cut, (1, 0, 0))
        b.pop().pop()
    if ring:
        # the white paint band that marks a palm due for harvest
        y = 1.32
        rad = lerp(r0, r1, smooth(y / top)) + 0.135
        b.tube([(0, y - 0.13, 0), (0, y + 0.13, 0)], [rad * 1.02, rad], 11, lambda i, k: 'paint_white' if k % 5 else 'sack', (False, False),
               'ring', jit=0.02, up=(1, 0, 0))
    for i in range(ferns):
        y = lerp(0.9, top * 0.86, r.random())
        fern_tuft(b, (0, y, 0), i * 101 + r.uniform(0, 60), lerp(r0, r1, y / top) + 0.04, r.uniform(0.34, 0.62), 5)


def fern_tuft(b, pos, yaw, rad, size, n, col='fern', hi='fern_light', phase=0.3):
    r = b.rng
    b.push(pos, (0, yaw, 0)).push((0, 0, rad))
    for k in range(n):
        a = (k - (n - 1) / 2) * 34 + r.uniform(-8, 8)
        b.push((0, 0, 0), (r.uniform(-25, 5), a, 0))
        ln = size * r.uniform(0.75, 1.1)
        w = ln * 0.15
        p0, p1, p2 = V(0, 0, 0), V(0, 0.16 * ln, 0.5 * ln), V(0, -0.12 * ln, ln)
        c = mix(col, hi, r.random())
        b.poly([p0, p1 + V(w, 0, 0), p2], c, (0, 0, 1), [0, 0.02, 0.05], phase)
        b.poly([p0, p2, p1 - V(w, 0, 0)], shade(c, 0.75), (0, 0, 1), [0, 0.05, 0.02], phase)
        b.pop()
    b.pop().pop()


def crown(b, top, count, lmin, lmax, lift_hi, lift_lo, droop_hi, droop_lo, pairs, dead=0, far=False, r1=0.31, phase0=0.0):
    r = b.rng
    for i in range(count):
        t = i / (count - 1)                     # 0 = newest spear, 1 = oldest frond
        yaw = i * GOLD + r.uniform(-4, 4)
        lift = lerp(lift_hi, lift_lo, t ** 0.8) + r.uniform(-4, 4)
        droop = lerp(droop_hi, droop_lo, t) + r.uniform(-6, 6)
        length = lerp(lmin, lmax, smooth(t * 1.6)) * r.uniform(0.93, 1.05)
        y = top + 0.34 * (1 - t) - 0.02
        rad = lerp(0.05, r1 * 0.86, smooth(t * 1.4))
        col = mix('frond_new', 'frond', smooth(t * 2.2))
        dark = mix('frond', 'frond_dark', smooth(t * 2))
        ph = (i * 0.618 + phase0) % 1.0
        if far:
            frond_far(b, yaw, rad, y, length, lift, droop, col, dark, ph)
        else:
            frond(b, yaw, rad, y, length, lift, droop, col, dark, pairs, phase=ph, roll=r.uniform(-7, 7))
    for i in range(dead):
        yaw = i * 360 / max(dead, 1) + r.uniform(-25, 25)
        ln = r.uniform(3.0, 4.0)
        if far:
            frond_far(b, yaw, r1, top - 0.25, ln, -48, 40, 'frond_dead', 'frond_dead_dark', 0.5, 4)
        else:
            frond(b, yaw, r1, top - 0.25, ln, -42 + r.uniform(-10, 10), 46, 'frond_dead', 'frond_dead_dark', 10, True, 0.5, 0.62)


def spear(b, top):
    """The unopened leaf in the middle."""
    b.tube([(0, top, 0), (0.02, top + 1.1, 0.03), (0.09, top + 2.3, 0.08)], [0.05, 0.035, 0.004], 4, 'frond_new', (False, True),
           sway=[0, 0.05, 0.16], phase=0.1)


def build(name, **k):
    b = Block(name, k.get('seed', 4))
    top = k['top']
    far = k.get('far', False)
    if far:
        rr = k.get('r0', 0.43)
        b.lathe([(rr * 1.18, -0.2), (rr * 1.05, 1.0), (k.get('r1', 0.31) * 1.22, top * 0.85), (k.get('r1', 0.31) * 1.05, top + 0.1)], 6,
                lambda i, q: mix('trunk_dark', 'trunk', 0.5 if (i + q) % 2 else 0.05), 'ring', jit=0.06)
        if k.get('ring'):
            b.tube([(0, 1.19, 0), (0, 1.45, 0)], [0.56, 0.55], 7, 'paint_white', (False, False), 'ring', up=(1, 0, 0))
    else:
        trunk(b, top, k['stubs'], k.get('ring', False), k.get('ferns', 0), k.get('r0', 0.43), k.get('r1', 0.31), k.get('moss', 0.25))
        spear(b, top)
    crown(b, top, k['count'], k['lmin'], k['lmax'], k['lift'][0], k['lift'][1], k['droop'][0], k['droop'][1], k.get('pairs', 14),
          k.get('dead', 0), far, k.get('r1', 0.31))
    return b


MODELS = {
    # file name -> build settings. The first two keep the names the scenes already use.
    'Pohon_Sawit': dict(top=4.62, stubs=96, ring=True, ferns=5, count=34, lmin=2.6, lmax=5.6, lift=(82, 6), droop=(34, 84), pairs=15, seed=4),
    'Pohon_Sawit_LowMesh': dict(top=4.62, ring=True, count=24, lmin=2.6, lmax=5.6, lift=(82, 6), droop=(34, 84), far=True, seed=4),
    'Sawit_Baris': dict(top=5.7, stubs=84, ferns=11, moss=0.45, count=30, lmin=2.8, lmax=6.2, lift=(82, 2), droop=(36, 92), pairs=14, dead=4,
                        r0=0.47, r1=0.33, seed=11),
    'Sawit_Baris_Jauh': dict(top=5.7, count=22, lmin=2.8, lmax=6.2, lift=(82, 2), droop=(36, 92), dead=3, r0=0.47, r1=0.33, far=True, seed=11),
}

if __name__ == '__main__':
    out = out_dir()
    for nm, kw in MODELS.items():
        reset()
        blk = build(nm, **kw)
        ob = blk.to_object(('CukilDaun',))
        report(nm, blk)
        export(os.path.join(out, nm + '.gltf'), [ob], blend=blend_path(nm))
