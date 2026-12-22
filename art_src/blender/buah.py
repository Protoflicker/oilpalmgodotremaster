"""Fresh fruit bunches, ripe and unripe, and the five loads that fill the truck."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403

GOLD = math.radians(137.508)

RIPE = dict(core='ripe_tip', base='ripe_hi', body='ripe', tip='ripe_tip', spine='husk')
RAW = dict(core='black', base='unripe_hi', body='unripe', tip='black', spine='moss')


def fruitlet(b, p, d, ln, r, c, sides=5):
    """One fruit of the bunch: a pinched cone that leaves pale at the root and goes dark at the point."""
    rnd = b.rng
    side = d.orthogonal().normalized()
    other = d.cross(side)
    a0 = rnd.uniform(0, TAU)
    ring = lambda q, rr: [b.vert(p + d * q + (side * math.cos(a0 + TAU * k / sides) + other * math.sin(a0 + TAU * k / sides)) * rr) for k in range(sides)]
    r0, r1 = ring(0, r * 0.8), ring(ln * 0.46, r * rnd.uniform(0.94, 1.1))
    tip = b.vert(p + d * ln + V(rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1)) * r * 0.25)
    hot = mix(c['body'], c['base'], rnd.uniform(0, 0.75))
    for k in range(sides):
        k2 = (k + 1) % sides
        b.face((r0[k], r0[k2], r1[k2], r1[k]), mix(c['base'], c['body'], 0.35 + 0.3 * (k % 2)), d)
        b.face((r1[k], r1[k2], tip), hot if k % 2 else mix(c['body'], c['tip'], 0.62), d)


def shell(n, rx, ry, squash=1.0):
    for i in range(n):
        y = 1 - 2 * (i + 0.5) / n
        q = math.sqrt(1 - y * y)
        a = i * GOLD
        yield V(math.cos(a) * q * rx, y * ry, math.sin(a) * q * rx * squash), V(math.cos(a) * q / rx, y / ry, math.sin(a) * q / rx / squash).normalized()


def stalk(b, y0, y1, r):
    b.tube([(0, y0, 0), (0.012, (y0 + y1) / 2, 0.006), (0.03, y1, 0.0)], [r * 1.25, r, r * 1.1], 6, lambda i, k: mix('stalk', 'husk', 0.55 * (k % 2)), (False, True), cap_col='trunk_cut')


def bunch(name, c, seed):
    b = Block(name, seed)
    b.blob(0.2, (0, -0.02, 0), 1, c['core'], (0.98, 1.12, 0.92), 0.05)
    for i, (p, n) in enumerate(shell(74, 0.185, 0.225, 0.93)):
        if n.y > 0.93:
            continue
        up = V(0, 0.34, 0)                                  # fruit leans towards the stalk end
        d = (n + up + V(*[b.rng.uniform(-0.14, 0.14) for _ in range(3)])).normalized()
        fruitlet(b, p - V(0, 0.02, 0), d, b.rng.uniform(0.078, 0.108), b.rng.uniform(0.036, 0.044), c)
    for p, n in shell(34, 0.2, 0.24, 0.93):
        t = n.orthogonal().normalized() * 0.011
        b.poly([p - t, p + t, p + n * b.rng.uniform(0.085, 0.125) + V(0, 0.03, 0)], c['spine'], n, both=True)
    stalk(b, 0.17, 0.35, 0.036)
    return b


def bunch_low(name, c, seed):
    b = Block(name, seed)
    cols = [c['body'], mix(c['body'], c['tip'], 0.6), mix(c['body'], c['base'], 0.5), c['body']]
    b.blob(0.25, (0, -0.02, 0), 2, lambda: b.rng.choice(cols), (0.96, 1.1, 0.9), 0.14, (0, 1, 0))
    b.tube([(0, 0.18, 0), (0.03, 0.35, 0)], [0.042, 0.04], 4, 'stalk', (False, True), cap_col='trunk_cut')
    return b


def loaded(b, pos, rot, c, k, fine):
    """A bunch lying in the bed."""
    b.push(pos, rot, k)
    cols = [c['body'], mix(c['body'], c['tip'], 0.65), mix(c['body'], c['base'], 0.55)]
    b.blob(0.225, (0, 0, 0), 2 if fine else 1, lambda: b.rng.choice(cols), (1, 1.1, 0.92), 0.1, (0, 1, 0))
    if fine:
        for p, n in shell(24, 0.2, 0.225, 0.92):
            s = n.orthogonal().normalized()
            o = n.cross(s)
            r = 0.04
            ids = [b.vert(p + (s * math.cos(TAU * q / 4) + o * math.sin(TAU * q / 4)) * r) for q in range(4)]
            t = b.vert(p + (n + V(0, 0.3, 0)).normalized() * b.rng.uniform(0.07, 0.1))
            for q in range(4):
                b.face((ids[q], ids[(q + 1) % 4], t), mix(c['body'], c['base'], b.rng.random() * 0.8) if q % 2 else mix(c['body'], c['tip'], 0.6), n)
        b.tube([(0, 0.17, 0), (0.02, 0.33, 0)], [0.04, 0.038], 4, 'stalk', (False, True), cap_col='trunk_cut')
    b.pop()


# Loads, in truck space (see truk.py): bed floor at y -0.36, x -2.75 .. 0.28, z +-0.86
BED = dict(y=-0.36, x0=-2.72, x1=0.26, z=0.82)


def load(i, fine):
    """Load 1 lines the front of the bed, 2 and 3 fill it to the tailgate, 4 and 5 heap it up."""
    b = Block('Muat Sawit_%d' % i, 40 + i)
    r = b.rng
    if i <= 3:
        span = (BED['x1'] - BED['x0']) / 3
        x1 = BED['x1'] - span * (i - 1)
        spots = [(x1 - span * (0.25 + 0.5 * a), BED['y'] + 0.22, z) for a in (0, 1) for z in (-0.6, -0.2, 0.2, 0.6)]
    else:
        x1 = BED['x1'] - (0.18 if i == 4 else 1.52)
        spots = [(x1 - 0.28 - 0.5 * a, BED['y'] + 0.55, z) for a in (0, 1, 2) for z in (-0.4, 0.02, 0.42)][:8] + [(x1 - 0.55, BED['y'] + 0.88, -0.08)]
    for x, y, z in spots:
        loaded(b, (x + r.uniform(-0.06, 0.06), y + r.uniform(-0.03, 0.03), z + r.uniform(-0.04, 0.04)), (r.uniform(60, 120), r.uniform(0, 360), r.uniform(-20, 20)), RIPE, r.uniform(0.94, 1.12), fine)
    return b


if __name__ == '__main__':
    out = out_dir()
    jobs = [('Buah_Sawit_Masak', bunch('Buah', RIPE, 3), 'CukilBuah'), ('Buah_Sawit_Mentah', bunch('Buah', RAW, 3), 'CukilMentah'),
            ('Buah_Sawit_Masak_LowMesh', bunch_low('Buah', RIPE, 3), 'CukilBuah'), ('Buah_Sawit_Mentah_LowMesh', bunch_low('Buah', RAW, 3), 'CukilMentah')]
    for i in range(1, 6):
        jobs += [('Muatan/Muat Sawit_%d' % i, load(i, True), 'CukilBuah'), ('Muatan/Muat Sawit_%d_Low Mesh' % i, load(i, False), 'CukilBuah')]
    for nm, blk, mat in jobs:
        # geometry is made above, so the scene can be cleared for each file
        reset()
        report(nm, blk)
        export(os.path.join(out, nm + '.gltf'), [blk.to_object((mat,))], blend=blend_path(nm.split('/')[-1]) if '_Low' not in nm else None)
