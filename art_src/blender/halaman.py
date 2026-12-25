"""The estate around the foreman's house: guard hut, generator, yard fence, barracks beds and what he leaves in the hut.

The game places these by file name, size, origin and node name, so those four stay as they are. Every function
returns its parts: 'Badan' is what stands still, any other part turns or swings and has its origin at the pivot.

Run: blender -b --factory-startup --python halaman.py -- [--only=Gardu,Loker] [--out=<folder>] [--blend]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403

INK.update({'green': '#3f6652', 'cream': '#d9cda6', 'brick': '#9c543c', 'brass': '#c79a45', 'bamboo': '#bfa562'})
CAT, GLOW = 1, 2                                             # material slots of every part made with part()


def part(name, seed, at=(0, 0, 0), mats=('Cukil', 'CukilCat', 'CukilNyala')):
    b = Block(name, seed)
    b.at, b.mats = at, mats
    return b


# ---------------------------------------------------------------- joinery
def newell(pts):
    n = V(0, 0, 0)
    for i, p in enumerate(pts):
        q = pts[(i + 1) % len(pts)]
        n += V((p.y - q.y) * (p.z + q.z), (p.z - q.z) * (p.x + q.x), (p.x - q.x) * (p.y + q.y))
    return n


def facing(b, pts, n, col, along=UP, back=None, mat=None):
    """One flat polygon turned towards n. back: colour of its other side, where that can be seen."""
    pts = [V(p) for p in pts]
    if newell(pts).dot(V(n)) < 0:
        pts.reverse()
    b.poly(pts, col, along, mat=mat)
    if back is not None:
        b.poly(list(reversed(pts)), back, along, mat=mat)


def frame(y, up):
    """Matrix whose Y axis runs along y and whose Z axis leans towards up."""
    y = V(y).normalized()
    z = V(up) - y * V(up).dot(y)
    z = z.normalized() if z.length > 1e-3 else y.orthogonal().normalized()
    return Matrix((y.cross(z), y, z)).transposed().to_4x4()


def beam(b, p0, p1, w, t, col='wood', up=UP, jit=0.0, taper=1.0, mat=None):
    """A sawn timber from p0 to p1: t thick towards up, w wide across it."""
    p0, p1 = V(p0), V(p1)
    m = frame(p1 - p0, up)
    m.translation = (p0 + p1) / 2
    b.push_m(m)
    b.box((w, (p1 - p0).length, t), col=col, along=(0, 1, 0), jit=jit, taper=taper, mat=mat)
    b.pop()


def plate(b, size, pos=(0, 0, 0), rot=(0, 0, 0), col='wood', along=(1, 0, 0), skip='', jit=0.0, top=None, mat=None):
    """A box that leaves out the sides nobody can see. skip: letters of x X y Y z Z, capitals for the positive side."""
    sx, sy, sz = (s / 2 for s in size)
    r = b.rng
    b.push(pos, rot)
    v = [b.vert((x * sx + r.uniform(-jit, jit), y * sy + r.uniform(-jit, jit), z * sz + r.uniform(-jit, jit)))
         for y in (-1, 1) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for k, f in (('z', (1, 0, 4, 5)), ('X', (2, 1, 5, 6)), ('Z', (3, 2, 6, 7)), ('x', (0, 3, 7, 4)), ('Y', (7, 6, 5, 4)), ('y', (0, 1, 2, 3))):
        if k not in skip:
            b.face([v[i] for i in f], (top or col) if k == 'Y' else col, along, mat)
    b.pop()


def turn(b, c, axis, prof, n, col, along='ring', closed=False, a0=0.0, sweep=TAU, jit=0.0, ref=None, mat=None):
    """Turned on a lathe round any axis. prof: (radius, distance along the axis), running up the outside.
    closed joins the last point to the first, for rims and shells."""
    c, a = V(c), V(axis).normalized()
    u = V(ref) if ref else (V(1, 0, 0) if abs(a.x) < 0.9 else V(0, 1, 0))
    u = (u - a * u.dot(a)).normalized()
    v = a.cross(u)
    m = n if sweep == TAU else n + 1
    rings = []
    for rad, h in prof:
        if rad < 1e-6:
            rings.append([b.vert(c + a * h)] * m)
            continue
        rings.append([b.vert(c + a * h + (u * math.cos(a0 + sweep * k / n) + v * math.sin(a0 + sweep * k / n)) * rad * (1 + b.rng.uniform(-jit, jit)))
                      for k in range(m)])
    for i in range(len(prof) - (0 if closed else 1)):
        j = (i + 1) % len(prof)
        for k in range(n):
            k2 = (k + 1) % m
            w = a0 + sweep * (k + 0.5) / n
            out = u * math.cos(w) + v * math.sin(w)
            al = v * math.cos(w) - u * math.sin(w) if along == 'ring' else a * (prof[j][1] - prof[i][1]) + out * (prof[j][0] - prof[i][0])
            ids = []
            for q in (rings[i][k], rings[i][k2], rings[j][k2], rings[j][k]):
                if q not in ids:
                    ids.append(q)
            if len(ids) > 2:
                b.face(ids, col(i, k) if callable(col) else col, al, mat)


def disc(b, c, axis, r, n, col, along=(1, 0, 0), a0=0.0, mat=None):
    """A flat round face looking along axis."""
    a = V(axis).normalized()
    u = (V(1, 0, 0) if abs(a.x) < 0.9 else V(0, 1, 0))
    u = (u - a * u.dot(a)).normalized()
    v = a.cross(u)
    b.poly([V(c) + (u * math.cos(a0 + TAU * k / n) + v * math.sin(a0 + TAU * k / n)) * r for k in range(n)], col, along, mat=mat)


def stud(b, p, n, r, col='steel', h=0.7):
    """A nail head or a bolt."""
    n = V(n).normalized()
    u = n.orthogonal().normalized()
    v = n.cross(u)
    q = [V(p) + u * r, V(p) + v * r, V(p) - u * r, V(p) - v * r]
    for k in range(4):
        b.poly([q[k], q[(k + 1) % 4], V(p) + n * r * h], col if k % 2 else shade(col, 0.7), q[(k + 1) % 4] - q[k])


def prism(b, outline, y0, y1, col, top=None, along=(1, 0, 0), bottom=False, mat=None):
    """A shape cut out in the XZ plane and given thickness in Y."""
    s = 1 if sum(outline[i][0] * outline[(i + 1) % len(outline)][1] - outline[(i + 1) % len(outline)][0] * outline[i][1] for i in range(len(outline))) > 0 else -1
    facing(b, [(x, y1, z) for x, z in outline], (0, 1, 0), top or col, along, mat=mat)
    if bottom:
        facing(b, [(x, y0, z) for x, z in outline], (0, -1, 0), shade(col, 0.6), along, mat=mat)
    for i, (x0, z0) in enumerate(outline):
        x1, z1 = outline[(i + 1) % len(outline)]
        facing(b, [(x0, y0, z0), (x1, y0, z1), (x1, y1, z1), (x0, y1, z0)], ((z1 - z0) * s, 0, (x0 - x1) * s), col, (x1 - x0, 0, z1 - z0), mat=mat)


def sheet(b, t0, t1, e0, e1, n, up, seg=2, amp=0.03, rust=0.35, slip=None, lap=4, under=0.45):
    """Corrugated zinc from the edge t0-t1 down to the edge e0-e1. up: the side the rain falls on.
    slip: {number of the sheet: metres it has slid down}."""
    t0, t1, e0, e1, up = V(t0), V(t1), V(e0), V(e1), V(up).normalized()
    fall = (e0 - t0).normalized()
    r = b.rng
    for i in range(n):
        s = fall * (slip or {}).get(i // lap, 0.0)
        old = r.random()
        for j in range(seg):
            q = []
            for ii, jj in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)):
                q.append(t0.lerp(t1, ii / n).lerp(e0.lerp(e1, ii / n), jj / seg) + up * (amp if ii % 2 else 0.0) + s)
            c = mix(mix('zinc', 'steel_dark', 0.5 * (i % 2)), 'rust', (0.75 if old < rust else 0.12) * (j + 1) / seg)
            facing(b, q, up, c, fall)
            facing(b, [p - up * 0.012 for p in q], -up, shade(c, under), fall)


def boards(b, x0, x1, y0, y1, z, t=0.028, width=(0.2, 0.3), cols=('wood', 'wood_grey', 'wood_dark'), broken=(), new=(), rag=0.03):
    """A run of upright boards of uneven width, facing +Z, that do not quite meet."""
    r = b.rng
    x, i = x0, 0
    while x < x1 - 0.03:
        w = min(r.uniform(*width), x1 - x)
        if x1 - x - w < 0.08:
            w = x1 - x
        top = y1 - r.uniform(0, rag)
        if i in broken:
            top = y0 + (y1 - y0) * r.uniform(0.35, 0.6)
        c = mix(mix(cols[0], cols[1], r.random()), cols[2], r.random() * 0.6)
        if i in new:
            c = mix('trunk_cut', 'wood', 0.3)
        b.box((w - r.uniform(0.012, 0.03), top - y0, t), (x + w / 2, (y0 + top) / 2, z + r.uniform(-0.008, 0.008)), (0, 0, r.uniform(-0.7, 0.7)), c, (0, 1, 0), jit=0.004)
        x += w
        i += 1


def bamboo(b, p0, p1, r, joints=2, sides=6, col='bamboo'):
    """A bamboo pole: a swelling and a dark line at every joint."""
    p0, p1 = V(p0), V(p1)
    ln = (p1 - p0).length
    path, rad, dark = [p0], [r], []
    for i in range(joints):
        t = (i + 0.5 + b.rng.uniform(-0.12, 0.12)) / joints
        dark.append(len(path))
        for d, k in ((-0.012, 1.0), (0.0, 1.2), (0.014, 0.97)):
            path.append(p0.lerp(p1, t + d / ln))
            rad.append(r * k)
    path.append(p1)
    rad.append(r * 0.96)
    b.tube(path, rad, sides, lambda i, k: mix(col, 'husk', 0.9) if i in dark else mix(col, 'husk', 0.15 + 0.45 * (k % 2)), cap_col='trunk_cut')


def rope(b, pts, r=0.01, sides=4, col='rope', caps=(True, True)):
    b.tube(pts, r, sides, lambda i, k: mix(col, 'husk', 0.6 * ((i + k) % 2)), caps, twist=0.5)


def lashing(b, c, axis, r, turns=4, pitch=0.022, col='rope', sides=7):
    """Rope wound round a pole."""
    a = V(axis).normalized()
    for k in range(turns):
        p = V(c) + a * pitch * (k - (turns - 1) / 2)
        b.tube([p - a * pitch * 0.42, p + a * pitch * 0.42], [r, r * 1.03], sides, col if k % 2 else mix(col, 'husk', 0.6), (True, True), 'ring', jit=0.05)


def links(b, pts, size=0.075, r=0.0085, col='steel'):
    """A chain along the line pts: flat hoops, every second one turned on its side."""
    pts = [V(p) for p in pts]
    run = [0.0]
    for i in range(1, len(pts)):
        run.append(run[-1] + (pts[i] - pts[i - 1]).length)
    n = max(1, round(run[-1] / (size * 0.72)))

    def at(d):
        for i in range(1, len(pts)):
            if d <= run[i] or i == len(pts) - 1:
                return pts[i - 1].lerp(pts[i], (d - run[i - 1]) / max(run[i] - run[i - 1], 1e-6))
    for k in range(n):
        a, c = at(run[-1] * k / n), at(run[-1] * (k + 1) / n)
        m = frame(c - a, (0, 0, 1) if k % 2 else (0, 1, 0.15))
        m.translation = (a + c) / 2
        b.push_m(m)
        h, w = size / 2, size * 0.3
        loop = [V(-w, -h * 0.45, 0), V(0, -h, 0), V(w, -h * 0.45, 0), V(w, h * 0.45, 0), V(0, h, 0), V(-w, h * 0.45, 0), V(-w, -h * 0.45, 0)]
        b.tube(loop, r, 3, lambda i, j: mix(col, 'steel_dark', 0.75 * (j % 2)), (False, False), up=(0, 0, 1))
        b.pop()


# ================================================================ group 1: the guard hut and what is in it
def gardu():
    """Guard hut, 3 x 3 m, open to the front. Every night begins here, so the roof is drawn from below as well."""
    b = part('Badan', 101)
    r = b.rng
    F = 0.45                                                 # floor

    def roof(z):
        return 3.33 - 0.78 / 1.85 * abs(z)
    # plinth: field stones, a cement slab on top with a broken corner
    plate(b, (2.8, 0.34, 2.8), (0, 0.17, 0), col='stone_dark', skip='yY')
    for side in range(4):
        b.push((0, 0, 0), (0, side * 90, 0))
        x = -1.46
        while x < 1.42:
            w = min(r.uniform(0.24, 0.42), 1.46 - x)
            h = r.uniform(0.17, 0.33)
            plate(b, (w - 0.025, h, 0.1), (x + w / 2, h / 2, 1.42), (r.uniform(-5, 2), 0, r.uniform(-3, 3)), mix('stone', 'stone_dark', r.random() * 0.9), (1, 0, 0), 'yz', 0.014)
            if h < 0.25:
                plate(b, (w * 0.8, 0.31 - h, 0.08), (x + w / 2, h + (0.31 - h) / 2, 1.41), (0, 0, r.uniform(-4, 4)), mix('stone', 'stone_dark', r.random()), (1, 0, 0), 'yz', 0.012)
            x += w
        b.pop()
    prism(b, [(-1.5, 1.3), (-1.4, 1.38), (-1.33, 1.5), (0.55, 1.5), (0.64, 1.45), (0.8, 1.5), (1.5, 1.5), (1.5, -1.5), (-1.5, -1.5)], 0.32, F, 'stone', mix('stone', 'sack_dark', 0.35))
    facing(b, [(-0.62, F + 0.003, 1.44), (0.5, F + 0.003, 1.43), (0.75, F + 0.003, 0.3), (0.55, F + 0.003, -0.35), (-0.5, F + 0.003, -0.35), (-0.85, F + 0.003, 0.35)], (0, 1, 0), mix('stone', 'sack', 0.5), (0, 0, 1))
    for q in ([(0.8, 1.5), (0.74, 1.05), (0.76, 1.04)], [(0.74, 1.06), (0.98, 0.52), (1.0, 0.54)], [(0.985, 0.55), (0.9, 0.05), (0.92, 0.05)], [(0.99, 0.54), (1.36, 0.3), (1.35, 0.33)]):
        facing(b, [(x, F + 0.006, z) for x, z in q], (0, 1, 0), 'black', (0, 0, 1))
    # posts and wall plates
    for x in (-1.42, 1.42):
        for z in (-1.42, 1.42):
            b.box((0.11, 2.12, 0.11), (x, F + 1.06, z), (0, r.uniform(-5, 5), 0), mix('wood_dark', 'wood', 0.35), (0, 1, 0), jit=0.008)
    for z in (-1.42, 1.42):
        beam(b, (-1.7, 2.57, z), (1.7, 2.57, z), 0.1, 0.1, 'wood_dark', jit=0.006)
    for x in (-1.42, 1.42):
        beam(b, (x, 2.52, -1.55), (x, 2.52, 1.55), 0.09, 0.1, 'wood_dark', jit=0.006)
        beam(b, (x, 2.57, 0), (x, 3.22, 0), 0.09, 0.09, 'wood', (0, 0, 1))
        for s in (-1, 1):                                    # struts of the open gable
            beam(b, (x, 2.62, 0.12 * s), (x, 2.93, 0.72 * s), 0.05, 0.06, 'wood_dark')
    # the front left post cracked once and was splinted with a stick and rope
    beam(b, (-1.35, 1.0, 1.5), (-1.36, 1.75, 1.5), 0.05, 0.05, 'trunk_cut', (0, 0, 1), 0.004)
    for y in (1.1, 1.62):
        lashing(b, (-1.4, y, 1.44), (0, 1, 0), 0.105, 4)
    # half walls
    for yaw, new, broken in ((180, (4,), ()), (90, (), (6,)), (-90, (2,), ())):
        b.push((0, 0, 0), (0, yaw, 0))
        boards(b, -1.36, 1.36, F + 0.02, 1.415, 1.462, broken=broken, new=new)
        for y in (0.68, 1.2):
            beam(b, (-1.37, y, 1.415), (1.37, y, 1.415), 0.07, 0.05, 'wood_dark', (0, 0, 1))
        beam(b, (-1.38, 1.43, 1.43), (1.38, 1.43, 1.43), 0.13, 0.04, mix('wood', 'wood_grey', 0.5), jit=0.004)
        b.pop()
    # roof timbers and zinc
    beam(b, (-1.74, 3.23, 0), (1.74, 3.23, 0), 0.07, 0.09, 'wood_dark')
    for s in (-1, 1):
        for x in (-1.42, -0.48, 0.48, 1.42):
            beam(b, (x, roof(0) - 0.09, 0.02 * s), (x, roof(1.76) - 0.09, 1.76 * s), 0.055, 0.075, mix('wood', 'wood_dark', r.random()))
        for z in (0.38, 1.05, 1.72):
            beam(b, (-1.76, roof(z) - 0.035, z * s), (1.76, roof(z) - 0.035, z * s), 0.05, 0.035, 'wood')
        sheet(b, (-1.8, roof(0), 0.02 * s), (1.8, roof(0), 0.02 * s), (-1.8, 2.55, 1.85 * s), (1.8, 2.55, 1.85 * s), 18, (0, 1, 0.42 * s), 3, 0.024, 0.4, {2: 0.09} if s > 0 else {1: 0.05})
        for x in (-1.79, 1.79):                              # barge boards
            beam(b, (x, roof(0) - 0.05, 0), (x, roof(1.85) - 0.05, 1.85 * s), 0.025, 0.11, mix('wood_grey', 'wood', 0.4), jit=0.004)
        facing(b, [(-1.84, 3.35, 0), (1.84, 3.35, 0), (1.84, 3.29, 0.17 * s), (-1.84, 3.29, 0.17 * s)], (0, 1, 0.4 * s), mix('rust', 'zinc', 0.25), (1, 0, 0), 'steel_dark')
    # bamboo platform along the back wall, one leg replaced
    for x in (-1.24, 0.0, 1.24):
        for z in (-1.3, -0.42):
            bamboo(b, (x, F, z), (x + 0.01, 0.84, z), 0.038, 1, col='wood' if (x, z) == (0.0, -0.42) else 'bamboo')
    for z in (-1.3, -0.42):
        bamboo(b, (-1.3, 0.835, z), (1.3, 0.83, z), 0.035, 3)
    for x in (-1.18, -0.6, 0.06, 0.62, 1.18):
        beam(b, (x, 0.875, -1.35), (x, 0.875, -0.37), 0.045, 0.02, 'husk')
    for k in range(14):
        z = -1.325 + 0.0715 * k
        x = r.uniform(-0.02, 0.02)
        plate(b, (2.6 + r.uniform(-0.05, 0.0), 0.014, 0.062), (x, 0.892, z), (0, r.uniform(-0.3, 0.3), 0), mix('bamboo', 'husk', r.random() * 0.75), (1, 0, 0), 'y', 0.002)
    for x in (-1.24, 1.24):
        lashing(b, (x, 0.82, -0.42), (0, 1, 0), 0.05, 3)
    # sign, wire for the slit drum, two nails for a hat and a coat
    b.push((-0.55, 2.42, 1.5), (0, 0, 1.4))
    b.box((1.02, 0.21, 0.025), col='paint_white', along=(1, 0, 0), jit=0.004, mat=CAT)
    # its back is bare wood on two battens: that is the side the player wakes up to
    facing(b, [(-0.505, -0.1, -0.019), (0.505, -0.1, -0.019), (0.505, 0.1, -0.019), (-0.505, 0.1, -0.019)], (0, 0, -1), mix('wood_dark', 'wood', 0.3), (1, 0, 0))
    for x in (-0.33, 0.33):
        beam(b, (x, -0.1, -0.03), (x, 0.13, -0.03), 0.05, 0.022, 'wood_dark', (0, 0, 1))
    b.push((0, 0, 0.0145))
    b.text('POS JAGA', 0.12, 'paint_blue_dark', mat=CAT)
    b.pop()
    for x in (-0.46, 0.46):
        stud(b, (x, 0.07, 0.013), (0, 0, 1), 0.012, 'rust')
    b.pop()
    b.tube([(1.15, 2.36, 1.35), (1.15, 2.5, 1.355), (1.15, 2.63, 1.4), (1.15, 2.635, 1.46), (1.15, 2.51, 1.48), (1.15, 2.42, 1.4), (1.15, 2.36, 1.35)], 0.006, 4, 'steel_dark', (False, False), up=(1, 0, 0))
    for z in (0.75, 0.95):
        b.tube([(1.37, 1.98, z), (1.3, 2.0, z)], [0.006, 0.009], 4, 'steel')

    k = part('Kentongan', 102, (1.15, 2.35, 1.35))
    k.tube([(-0.004, 0.012, 0), (0.012, 0.0, 0), (0.0, -0.014, 0)], 0.005, 4, 'steel', up=(0, 0, 1))
    for s in (-1, 1):
        rope(k, [(0, -0.01, 0), (0.035 * s, -0.1, 0), (0.05 * s, -0.17, 0)], 0.007)
    turn(k, (0, 0, 0), (0, 1, 0), [(0, -0.9), (0.075, -0.89), (0.103, -0.85), (0.113, -0.52), (0.1, -0.24), (0.072, -0.2), (0.06, -0.15), (0, -0.14)], 10,
         lambda i, j: mix('trunk', 'trunk_dark', 0.7 * ((i + j) % 2)) if 0 < i < 5 else 'trunk_cut', 'axis', jit=0.03)
    k.push((0, 0, 0), (0, -62, 0))                           # the slit looks across the doorway, seen from inside and outside
    for w, y0, y1, z, c in ((0.036, -0.835, -0.26, 0.112, 'trunk_cut'), (0.021, -0.81, -0.285, 0.1145, 'black')):
        ym = -0.52
        k.poly([(0, y0, z - 0.008), (w, y0 + 0.05, z - 0.009), (w, ym, z), (0, ym, z + 0.003)], c, (0, 1, 0))
        k.poly([(-w, y0 + 0.05, z - 0.009), (0, y0, z - 0.008), (0, ym, z + 0.003), (-w, ym, z)], c, (0, 1, 0))
        k.poly([(0, ym, z + 0.003), (w, ym, z), (w, y1 - 0.05, z - 0.01), (0, y1, z - 0.013)], c, (0, 1, 0))
        k.poly([(-w, ym, z), (0, ym, z + 0.003), (0, y1, z - 0.013), (-w, y1 - 0.05, z - 0.01)], c, (0, 1, 0))
    k.pop()
    rope(k, [(0.05, -0.17, 0.02), (0.1, -0.3, 0.06), (0.125, -0.42, 0.07)], 0.005)
    k.tube([(0.125, -0.4, 0.07), (0.128, -0.56, 0.07), (0.13, -0.68, 0.072)], [0.012, 0.014, 0.022], 6, lambda i, j: mix('wood', 'trunk_cut', j % 2), cap_col='trunk_cut')
    return [b, k]


def papan_gambar():
    """Pin board, 1.90 x 1.15. The boards lie at z 0.028 and are flat, so paper can hang at 0.032."""
    b = part('Badan', 103)
    r = b.rng
    for k in range(5):
        c = mix(mix('wood', 'wood_dark', 0.35 + 0.4 * r.random()), 'wood_grey', 0.35 * r.random())
        plate(b, (1.82, 0.204, 0.022), (0, -0.426 + 0.213 * k, 0.017), (0, 0, r.uniform(-0.25, 0.25)), c, (1, 0, 0))
        x = r.uniform(-0.75, 0.75)                           # knots
        facing(b, [(x - 0.03, -0.43 + 0.213 * k, 0.0285), (x, -0.44 + 0.213 * k, 0.0285), (x + 0.035, -0.425 + 0.213 * k, 0.0285), (x, -0.412 + 0.213 * k, 0.0285)], (0, 0, 1), 'wood_dark', (0, 1, 0))
    for s in (-1, 1):
        beam(b, (-0.95, 0.54 * s, 0.024), (0.95, 0.54 * s + 0.004, 0.024), 0.07, 0.048, mix('wood_dark', 'wood', 0.3), (0, 0, 1), 0.003)
        beam(b, (0.915 * s, -0.575, 0.027), (0.915 * s, 0.575, 0.027), 0.07, 0.054, 'wood_dark', (0, 0, 1), 0.003)
        for y in (-0.54, 0.54):
            stud(b, (0.915 * s, y, 0.0545), (0, 0, 1), 0.012, 'steel')
    for x, y, a in ((-0.71, 0.36, 12), (0.28, 0.43, -20), (0.79, -0.2, 35), (-0.2, -0.43, 5)):      # corners of notes torn off long ago
        b.push((x, y, 0.0295), (0, 0, a))
        b.poly([(-0.035, 0.02, 0), (-0.03, -0.022, 0), (0.0, -0.012, 0), (0.028, -0.026, 0), (0.036, 0.022, 0)], 'cream', (1, 0, 0), mat=CAT)
        stud(b, (0, 0.006, 0.001), (0, 0, 1), 0.007, 'paint_red')
        b.pop()
    for x, y in ((-0.35, 0.1), (0.5, 0.05), (0.02, -0.18), (-0.6, -0.3)):
        stud(b, (x, y, 0.028), (0, 0, 1), 0.007, 'rust')
    return [b]


def selimut():
    """The striped blanket somebody lays over you, thrown back at one corner."""
    b = part('Badan', 104)
    r = b.rng
    xs = [-0.85, -0.79, -0.735, -0.71, -0.655, -0.55, -0.42, -0.28, -0.13, 0.02, 0.17, 0.31, 0.45, 0.57, 0.655, 0.71, 0.735, 0.79, 0.85]
    tone = {1: 'paint_red', 2: 'cream', 3: 'paint_red', 14: 'paint_red', 15: 'cream', 16: 'paint_red', 7: 'paint_blue_dark', 9: 'paint_blue_dark'}
    nz = 7
    P = []
    for i, x in enumerate(xs):
        row = []
        for j in range(nz + 1):
            z = lerp(-0.4, 0.4, j / nz)
            edge = min(1.0, min(j, nz - j) * 0.55 + 0.12, min(i, len(xs) - 1 - i) * 0.42 + 0.12)
            y = 0.02 + 0.052 * max(0.0, math.sin(x * 6.3 + z * 4.2 + 0.7)) + 0.045 * max(0.0, math.sin(x * 3.1 - z * 9.5 + 2.0))
            row.append(V(x + r.uniform(-0.008, 0.008), max(0.012, y * edge + r.uniform(0, 0.008)), z + r.uniform(-0.012, 0.012) + 0.02 * math.sin(x * 5) * (1 - edge)))
        P.append(row)
    for i in range(len(xs) - 1):
        c = tone.get(i, 'cloth')
        for j in range(nz):
            cc = mix(c, 'cloth_dark', 0.45) if (i + j) % 2 else rgb(c)
            b.poly([P[i][j], P[i][j + 1], P[i + 1][j + 1]], cc, (0, 0, 1))
            b.poly([P[i][j], P[i + 1][j + 1], P[i + 1][j]], shade(cc, 0.88), (0, 0, 1))
        for j, n in ((0, (0, 0, -1)), (nz, (0, 0, 1))):
            p, q = P[i][j], P[i + 1][j]
            facing(b, [p, q, V(q.x, 0, q.z), V(p.x, 0, p.z)], n, shade(c, 0.7), (1, 0, 0))
    for i, n in ((0, (-1, 0, 0)), (len(xs) - 1, (1, 0, 0))):
        for j in range(nz):
            p, q = P[i][j], P[i][j + 1]
            facing(b, [p, q, V(q.x, 0, q.z), V(p.x, 0, p.z)], n, 'cloth_dark', (0, 0, 1))
    # the corner folded over, paler inside
    a, m, c = V(0.84, 0.03, -0.1), V(0.3, 0.105, 0.05), V(0.3, 0.05, 0.4)
    facing(b, [a, m, c, V(0.52, 0.12, 0.2)], (0, 1, 0), mix('cloth', 'cream', 0.5), (1, 0, -1), 'cloth_dark')
    return [b]


def termos():
    """Thermos flask with a painted flower, and a glass of tea under its tin lid."""
    b = part('Badan', 105)
    c = (-0.075, 0, 0)
    turn(b, c, (0, 1, 0), [(0, 0), (0.057, 0.0), (0.06, 0.012), (0.06, 0.045), (0.06, 0.2), (0.052, 0.226), (0.036, 0.244), (0.036, 0.25)], 12,
         lambda i, k: ('steel_dark', 'steel_dark', 'steel', 'paint_red', 'paint_red', 'steel', 'steel')[i] if k % 2 else shade(('steel_dark', 'steel_dark', 'steel', 'paint_red', 'paint_red', 'steel', 'steel')[i], 0.78), jit=0.004)
    turn(b, c, (0, 1, 0), [(0.036, 0.25), (0.045, 0.252), (0.041, 0.308), (0.034, 0.32), (0, 0.321)], 10, lambda i, k: 'cream' if k % 2 else shade('cream', 0.8))
    b.tube([(-0.135, 0.19, 0), (-0.152, 0.17, 0), (-0.152, 0.09, 0), (-0.135, 0.07, 0)], 0.007, 4, 'steel_dark', up=(0, 0, 1))
    b.push((-0.075, 0.12, 0.0605))
    for k in range(5):
        a = TAU * k / 5 + 0.3
        u, v = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0)
        p = [u * 0.006, u * 0.02 + v * 0.011, u * 0.034, u * 0.02 - v * 0.011]
        facing(b, [V(q.x, q.y, 0.0008 - 6.5 * q.x * q.x) for q in p], (0, 0, 1), 'cream', u, mat=CAT)
    disc(b, (0, 0, 0.0022), (0, 0, 1), 0.0085, 6, 'paint_yellow', mat=CAT)
    b.pop()
    g = (0.095, 0, 0.02)
    tea = mix('rust', 'soil_dark', 0.45)
    turn(b, g, (0, 1, 0), [(0, 0.002), (0.045, 0.0), (0.06, 0.012), (0.052, 0.013), (0.034, 0.008)], 10, lambda i, k: 'paint_blue' if i == 1 else 'paint_white')
    turn(b, g, (0, 1, 0), [(0.029, 0.008), (0.031, 0.022), (0.0345, 0.072), (0.036, 0.09)], 9, lambda i, k: (mix('glass', 'paint_white', 0.5), tea if k % 3 else mix(tea, 'lamp', 0.35), mix('glass', 'paint_white', 0.35 + 0.3 * (k % 2)))[i], 'axis')
    turn(b, g, (0, 1, 0), [(0.034, 0.089), (0.041, 0.091), (0.038, 0.098), (0.012, 0.103), (0.008, 0.106), (0.011, 0.114), (0, 0.117)], 9, lambda i, k: 'steel' if k % 2 else mix('steel', 'steel_dark', 0.5))
    return [b]


def rantang():
    """Enamel food carrier of four tiers, chipped where it is always put down."""
    b = part('Badan', 106)
    for t in range(4):
        y = 0.004 + 0.069 * t
        turn(b, (0, y, 0), (0, 1, 0), [(0.066, 0), (0.077, 0.008), (0.079, 0.056), (0.084, 0.06), (0.084, 0.069), (0.074, 0.07)], 11,
             lambda i, k: ('paint_white' if k % 2 else shade('paint_white', 0.84)) if i < 2 else 'paint_blue', jit=0.004)
    turn(b, (0, 0.28, 0), (0, 1, 0), [(0.074, -0.002), (0.08, 0.0), (0.05, 0.016), (0.012, 0.02), (0.012, 0.03), (0, 0.032)], 11, lambda i, k: ('paint_blue', 'paint_white', 'paint_white', 'steel_dark', 'steel_dark')[i])
    disc(b, (0, 0.003, 0), (0, -1, 0), 0.066, 9, 'steel_dark')
    for s in (-1, 1):
        beam(b, (0.09 * s, 0.012, 0), (0.09 * s, 0.31, 0), 0.02, 0.006, 'steel', (1, 0, 0))
        plate(b, (0.05, 0.006, 0.02), (0.068 * s, 0.006, 0), col='steel', skip='')
    b.tube([(-0.09, 0.3, 0), (-0.075, 0.335, 0), (-0.035, 0.352, 0), (0.035, 0.352, 0), (0.075, 0.335, 0), (0.09, 0.3, 0)], [0.005, 0.005, 0.01, 0.01, 0.005, 0.005], 5,
           lambda i, k: 'wood' if i == 2 else 'steel', up=(0, 0, 1))
    for a, y, w in ((70, 0.03, 0.016), (118, 0.1, 0.012), (40, 0.235, 0.014), (200, 0.03, 0.015)):       # chips show the iron underneath
        b.push((0, y, 0), (0, a - 90, 0)).push((0, 0, 0.0805), (0, 0, a))
        b.poly([(-w, 0, 0), (-w * 0.2, -w * 0.7, 0), (w, -w * 0.2, 0), (w * 0.3, w * 0.7, 0)], 'black', (1, 0, 0))
        b.pop().pop()
    return [b]


def tas():
    """Your own canvas bag: a patched flap, two straps, and the corner of a letter sticking out."""
    b = part('Badan', 107)
    r = b.rng
    rings = []
    for y, w, d, z in ((0, 0.40, 0.2, 0), (0.05, 0.45, 0.25, 0), (0.2, 0.44, 0.235, 0), (0.29, 0.4, 0.15, -0.012), (0.325, 0.36, 0.07, -0.02)):
        c = min(w, d) * 0.28
        x, zz = w / 2, d / 2
        rings.append([b.vert((px + r.uniform(-0.006, 0.006), y + (r.uniform(-0.005, 0.005) if y else 0), pz + z + r.uniform(-0.006, 0.006)))
                      for px, pz in ((-x + c, -zz), (x - c, -zz), (x, -zz + c), (x, zz - c), (x - c, zz), (-x + c, zz), (-x, zz - c), (-x, -zz + c))])
    for i in range(4):
        for k in range(8):
            k2 = (k + 1) % 8
            b.face((rings[i][k2], rings[i][k], rings[i + 1][k], rings[i + 1][k2]), mix('cloth', 'cloth_dark', (0.75, 0.25, 0.1, 0.35)[i] + 0.2 * (k % 2)), (0, 1, 0))
    b.face(list(reversed(rings[4])), 'cloth_dark', (1, 0, 0))
    facing(b, [(0.02, 0.31, 0.0), (0.135, 0.315, 0.0), (0.12, 0.372, 0.005), (0.03, 0.36, 0.005)], (0, 0, 1), 'paint_white', (1, 0, 0), 'cream', CAT)
    prof = [(0.33, -0.055), (0.347, -0.015), (0.325, 0.045), (0.265, 0.1), (0.19, 0.134), (0.12, 0.143)]
    F = [[V(lerp(-w, w, j / 3), y + 0.012 * math.sin(j * 2.1 + i), z + 0.006 * math.sin(j * 1.7 + i * 1.3)) for j in range(4)] for i, ((y, z), w) in enumerate(zip(prof, (0.18, 0.187, 0.195, 0.205, 0.208, 0.2)))]
    for i in range(5):
        for j in range(3):
            c = mix('cloth', 'sack_dark', 0.35 + 0.2 * ((i + j) % 2))
            facing(b, [F[i][j], F[i][j + 1], F[i + 1][j + 1], F[i + 1][j]], (0, 1, 1), c, (0, -1, 1), 'cloth_dark')
    b.push((-0.115, 0.185, 0.143), (-7, 0, 9))               # patch from another cloth, big stitches
    b.box((0.1, 0.085, 0.005), col='paint_blue', along=(1, 0, 0), jit=0.003)
    for x, y, a in ((-0.05, 0.02, 90), (-0.05, -0.02, 90), (0.05, 0.0, 90), (0, 0.043, 0), (-0.03, -0.043, 0), (0.03, -0.043, 0)):
        b.push((x, y, 0.004), (0, 0, a))
        b.poly([(-0.004, -0.008, 0), (0.004, -0.008, 0), (0.004, 0.008, 0), (-0.004, 0.008, 0)], 'cream', (0, 1, 0))
        b.pop()
    b.pop()
    for x in (-0.02, 0.13):
        for p, q in (((0.33, 0.052), (0.195, 0.146)), ((0.195, 0.146), (0.075, 0.138))):
            beam(b, (x, *p), (x, *q), 0.024, 0.006, 'trunk_dark', (0, 0.3, 1))
        plate(b, (0.036, 0.026, 0.008), (x, 0.125, 0.149), col='brass', along=(1, 0, 0), skip='z')
        plate(b, (0.02, 0.012, 0.004), (x, 0.125, 0.154), col='trunk_dark', skip='z')
    b.tube([(-0.2, 0.3, -0.02), (-0.25, 0.2, 0.03), (-0.245, 0.05, 0.1), (-0.2, 0.012, 0.17), (-0.05, 0.01, 0.2), (0.12, 0.01, 0.185), (0.235, 0.02, 0.12), (0.25, 0.16, 0.03), (0.2, 0.3, -0.02)], 0.016, 4,
           lambda i, k: mix('cloth_dark', 'cloth', 0.6 * (k % 2)), flat=0.35, up=(0, 0, 1))
    return [b]


def genset_tua():
    """The estate's old single-cylinder diesel on its skid, coupled to a dynamo. Somebody still oils it."""
    b = part('Badan', 108)
    r = b.rng
    for z in (-0.3, 0.3):                                    # skid: two sleepers and iron cross bars
        beam(b, (-0.95, 0.07, z), (0.95, 0.07, z), 0.13, 0.14, 'wood_dark', jit=0.008)
    for x in (-0.46, -0.05, 0.36, 0.78):
        beam(b, (x, 0.165, -0.4), (x, 0.165, 0.4), 0.07, 0.05, 'steel_dark')
        for z in (-0.3, 0.3):
            stud(b, (x, 0.19, z), (0, 1, 0), 0.02, 'steel')
    G, D = 'green', shade('green', 0.62)
    b.box((0.62, 0.42, 0.5), (-0.25, 0.4, 0), col=G, along=(1, 0, 0), chamfer=0.06, jit=0.004, top=D)               # crankcase
    b.box((0.7, 0.05, 0.58), (-0.25, 0.215, 0), col=D, along=(1, 0, 0))
    b.box((0.34, 0.26, 0.03), (-0.25, 0.41, 0.262), col=shade(G, 1.25), along=(1, 0, 0), jit=0.003)                  # inspection door
    for x in (-0.39, -0.11):
        for y in (0.31, 0.51):
            stud(b, (x, y, 0.277), (0, 0, 1), 0.017, 'brass')
    for q in ([(-0.52, 0.24), (-0.3, 0.24), (-0.36, 0.27), (-0.5, 0.31)], [(0.0, 0.24), (0.02, 0.4), (-0.02, 0.33), (-0.1, 0.24)]):
        facing(b, [(x, y, 0.2525) for x, y in q], (0, 0, 1), 'rust', (1, 0, 0))
    b.box((0.27, 0.36, 0.27), (-0.25, 0.79, 0), col='steel_dark', along=(0, 1, 0))                                   # cylinder with cooling fins
    for k in range(6):
        b.box((0.41 - 0.012 * k, 0.02, 0.4 - 0.012 * k), (-0.25, 0.645 + 0.052 * k, 0), col=mix('steel_dark', 'steel', 0.25 + 0.3 * (k % 2)), along=(1, 0, 0), jit=0.003)
    b.box((0.36, 0.1, 0.35), (-0.25, 0.995, 0), col=G, along=(1, 0, 0), chamfer=0.04)                                # head and rocker cover
    b.box((0.27, 0.075, 0.17), (-0.25, 1.08, 0), col=shade(G, 1.25), along=(1, 0, 0), taper=0.8, jit=0.003)
    for x in (-0.38, -0.12):
        for z in (-0.13, 0.13):
            stud(b, (x, 1.045, z), (0, 1, 0), 0.02, 'steel')
    b.tube([(-0.36, 0.98, -0.12), (-0.52, 0.99, -0.13), (-0.6, 1.03, -0.13), (-0.62, 1.09, -0.13)], [0.034, 0.034, 0.034, 0.034], 7, lambda i, k: mix('rust', 'steel_dark', 0.5 * (k % 2)))  # exhaust
    turn(b, (-0.62, 1.09, -0.13), (0, 1, 0), [(0.03, 0), (0.07, 0.012), (0.074, 0.125), (0.04, 0.14), (0.026, 0.142), (0.026, 0.16)], 8, lambda i, k: mix('rust', 'soil_dark', 0.6 * (k % 2)), jit=0.02)
    lashing(b, (-0.47, 0.988, -0.128), (1, 0.06, 0), 0.041, 3, 0.028, 'sack')
    turn(b, (-0.02, 0.99, 0.02), (1, 0.12, 0), [(0.04, 0.0), (0.04, 0.05), (0.085, 0.055), (0.088, 0.14), (0.0, 0.15)], 9, lambda i, k: ('steel', 'steel', 'steel_dark', 'steel')[i] if k % 2 else 'steel_dark')   # air filter
    b.tube([(-0.95 + 0.12, 0.5, 0), (-0.55, 0.5, 0)], 0.045, 8, lambda i, k: 'steel' if k % 2 else 'steel_dark')      # crankshaft
    turn(b, (-0.6, 0.5, 0), (1, 0, 0), [(0.1, 0.0), (0.12, 0.02), (0.12, 0.05)], 9, 'steel_dark')
    # dynamo
    turn(b, (0.06, 0.5, 0), (1, 0, 0), [(0.05, 0.0), (0.14, 0.01), (0.14, 0.05), (0.05, 0.06), (0.05, 0.12)], 10, lambda i, k: 'steel' if (i + k) % 2 else 'steel_dark')
    B = 'paint_blue_dark'
    turn(b, (0.2, 0.5, 0), (1, 0, 0), [(0.0, -0.02), (0.13, -0.02), (0.22, 0.03), (0.245, 0.06), (0.245, 0.14), (0.232, 0.15), (0.232, 0.46), (0.245, 0.47), (0.245, 0.55), (0.2, 0.61), (0.09, 0.64), (0, 0.64)], 14,
         lambda i, k: ('steel_dark', 'steel_dark', B, 'paint_blue', B, B, B, 'paint_blue', B, 'steel_dark', 'steel_dark')[i] if (k + i) % 2 else shade(('steel_dark', 'steel_dark', B, 'paint_blue', B, B, B, 'paint_blue', B, 'steel_dark', 'steel_dark')[i], 1.3), 'ring')
    for k in range(7):                                       # air slots
        a = math.radians(-150 + 50 * k)
        for x in (0.3, 0.7):
            c, s = math.cos(a), math.sin(a)
            p, t = V(x, 0.5 + s * 0.247, c * 0.247), V(0, c, -s) * 0.034
            facing(b, [p - t + V(-0.013, 0, 0), p + t + V(-0.013, 0, 0), p + t + V(0.013, 0, 0), p - t + V(0.013, 0, 0)], (0, s, c), 'black', t)
    for x in (0.32, 0.72):
        b.box((0.1, 0.12, 0.42), (x, 0.24, 0), col='steel_dark', along=(0, 0, 1), taper=(1, 0.8))
    # fuel tank on a strap frame, its cap a rag tied with string
    for x in (0.28, 0.72):
        beam(b, (x, 0.62, -0.24), (x, 1.04, -0.24), 0.04, 0.03, 'steel_dark', (0, 0, 1))
        beam(b, (x, 0.70, -0.13), (x, 0.99, -0.13), 0.04, 0.02, 'steel_dark', (0, 0, 1))
    turn(b, (0.2, 1.08, -0.18), (1, 0, 0), [(0, 0), (0.12, 0.0), (0.135, 0.015), (0.135, 0.585), (0.12, 0.6), (0, 0.6)], 10, lambda i, k: mix('paint_yellow', 'rust', 0.75 if k in (3, 4, 8) else 0.15 * (k % 2)), 'axis')
    b.blob(0.05, (0.33, 1.215, -0.18), 1, lambda: mix('paint_red', 'cloth_dark', r.random() * 0.5), (1, 0.6, 1), 0.15)
    b.tube([(0.2, 0.99, -0.2), (0.08, 0.93, -0.22), (0.0, 0.82, -0.2), (-0.12, 0.76, -0.17)], 0.011, 5, 'brass')
    # switch box
    beam(b, (0.42, 0.7, 0.3), (0.42, 0.86, 0.33), 0.05, 0.03, 'steel_dark', (0, 0, 1))
    beam(b, (0.68, 0.7, 0.3), (0.68, 0.86, 0.33), 0.05, 0.03, 'steel_dark', (0, 0, 1))
    b.box((0.44, 0.38, 0.12), (0.55, 1.0, 0.34), col='steel_dark', along=(0, 1, 0), chamfer=0.012)
    b.box((0.4, 0.34, 0.01), (0.55, 1.0, 0.402), col=mix('stone', 'paint_white', 0.35), along=(1, 0, 0))
    turn(b, (0.42, 1.09, 0.405), (0, 0, 1), [(0.056, 0), (0.056, 0.014), (0.048, 0.016), (0.0, 0.0165)], 10, lambda i, k: 'steel_dark' if i < 2 else 'cream')
    facing(b, [(0.385, 1.065, 0.4225), (0.425, 1.085, 0.4225), (0.42, 1.093, 0.4225)], (0, 0, 1), 'paint_red', (1, 0, 0))
    for x in (0.515, 0.585):                                 # hinge and jaws of the knife switch
        b.box((0.022, 0.04, 0.03), (x, 1.0, 0.415), col='brass')
        b.box((0.03, 0.05, 0.03), (x, 1.12, 0.415), col='brass')
        b.box((0.03, 0.04, 0.02), (x, 0.88, 0.41), col='brass')
    b.tube([(0.55, 0.82, 0.34), (0.56, 0.66, 0.4), (0.62, 0.35, 0.42), (0.75, 0.15, 0.41), (0.9, 0.03, 0.36)], 0.02, 5, 'rubber')
    b.tube([(0.68, 0.82, 0.32), (0.76, 0.72, 0.27), (0.74, 0.62, 0.2)], 0.015, 5, 'rubber')
    # a tin that catches the drip, a rag on the fins
    turn(b, (-0.1, 0.0, 0.33), (0, 1, 0), [(0.05, 0.0), (0.052, 0.11), (0.046, 0.11), (0.045, 0.03), (0, 0.03)], 8, lambda i, k: ('zinc', 'steel', 'steel_dark', 'black')[i])
    facing(b, [(-0.38, 0.915, 0.21), (-0.2, 0.92, 0.212), (-0.215, 0.76, 0.225), (-0.27, 0.68, 0.23), (-0.36, 0.72, 0.224)], (0, 0, 1), 'paint_red', (0, 1, 0), 'cloth_dark')
    facing(b, [(-0.38, 0.915, 0.21), (-0.2, 0.92, 0.212), (-0.21, 0.925, 0.1), (-0.37, 0.92, 0.1)], (0, 1, 0), 'paint_red', (0, 0, 1))

    w = part('Roda_Gila', 109, (-0.74, 0.5, 0))
    turn(w, (0, 0, 0), (1, 0, 0), [(0.31, -0.05), (0.39, -0.055), (0.39, 0.055), (0.31, 0.05)], 20, lambda i, k: ('steel_dark', 'steel', 'steel_dark', shade('steel_dark', 0.7))[i] if k % 2 else shade(('steel_dark', 'steel', 'steel_dark', 'steel_dark')[i], 0.8), closed=True)
    turn(w, (0, 0, 0), (1, 0, 0), [(0, -0.09), (0.05, -0.09), (0.085, -0.07), (0.085, 0.07), (0.05, 0.09)], 10, lambda i, k: 'steel' if (i + k) % 2 else 'steel_dark')
    for k in range(5):
        a = TAU * k / 5
        d = V(0, math.cos(a), math.sin(a))
        beam(w, d * 0.07, d * 0.32, 0.075, 0.045, 'paint_red' if k == 0 else 'green', (1, 0, 0), taper=0.75)
    for a in (0.05, 0.16):                                   # timing mark, so that you see it turn
        c, s = math.cos(a), math.sin(a)
        facing(w, [(-0.056, c * 0.32, s * 0.32), (-0.056, c * 0.385, s * 0.385), (-0.056, math.cos(a + 0.06) * 0.385, math.sin(a + 0.06) * 0.385), (-0.056, math.cos(a + 0.06) * 0.32, math.sin(a + 0.06) * 0.32)],
               (-1, 0, 0), 'paint_white', (0, c, s), mat=CAT)
    w.tube([(-0.055, 0.0, 0.345), (-0.13, 0.0, 0.345)], [0.014, 0.018], 6, 'wood')

    t = part('Tuas', 110, (0.55, 1.0, 0.42))
    for x in (-0.035, 0.035):
        beam(t, (x, -0.02, 0.004), (x, 0.2, 0.012), 0.012, 0.03, 'brass', (0, 0, 1))
    beam(t, (-0.055, 0.15, 0.012), (0.055, 0.15, 0.012), 0.03, 0.026, 'black', (0, 0, 1))
    t.tube([(-0.075, 0.218, 0.014), (-0.05, 0.222, 0.014), (0.05, 0.222, 0.014), (0.075, 0.218, 0.014)], [0.019, 0.027, 0.027, 0.019], 7, lambda i, k: 'paint_red' if k % 2 else shade('paint_red', 0.75), up=(0, 1, 0))
    t.tube([(-0.06, 0, 0), (0.06, 0, 0)], 0.011, 6, 'steel')
    return [b, w, t]


def tiang_lampu():
    """Lamp post of ironwood on a concrete stub, 3.2 m, one enamel shade on an arm."""
    b = part('Badan', 111)
    b.box((0.2, 0.42, 0.2), (0.03, 0.17, 0), (0, 12, 0), 'stone', (0, 1, 0), 0.85, jit=0.01)
    b.tube([(-0.07, -0.15, 0), (-0.06, 0.5, 0.01), (-0.035, 1.5, -0.01), (0.0, 2.5, 0.0), (0.0, 3.2, 0.0)], [0.078, 0.074, 0.068, 0.062, 0.055], 7, lambda i, k: mix('wood', 'wood_dark', (0.1, 0.75, 0.4)[k % 3]), cap_col='trunk_cut', jit=0.04)
    for y in (0.16, 0.31):
        lashing(b, (0.0, y, 0), (0, 1, 0), 0.135, 2, 0.018, 'steel_dark', 8)
    beam(b, (-0.12, 2.98, 0.0), (0.66, 3.05, 0.0), 0.05, 0.055, 'wood_dark', jit=0.004)
    beam(b, (0.03, 2.62, 0.0), (0.36, 3.0, 0.0), 0.035, 0.04, 'wood_dark')
    for x in (-0.09, 0.62):
        stud(b, (x, 3.01 + 0.055 * (x > 0) * 1.0, 0.026), (0, 0, 1), 0.012, 'steel')
    for z in (-0.13, 0.13):                                  # crosspiece with two insulators
        turn(b, (0.0, 3.145, z), (0, 1, 0), [(0.012, 0), (0.026, 0.012), (0.02, 0.03), (0.026, 0.045), (0.012, 0.062), (0, 0.064)], 7, 'paint_white')
    beam(b, (0, 3.12, -0.18), (0, 3.12, 0.18), 0.05, 0.05, 'wood')
    b.tube([(0.0, 3.17, 0.13), (0.1, 3.12, 0.07), (0.3, 3.055, 0.035), (0.53, 3.075, 0.01), (0.55, 3.0, 0.0)], 0.007, 4, 'rubber')
    b.tube([(0.0, 3.17, 0.13), (0.06, 2.95, 0.06), (0.03, 2.4, 0.066), (0.0, 1.55, 0.068)], 0.007, 4, 'rubber')
    b.box((0.1, 0.15, 0.05), (-0.02, 1.47, 0.085), (0, 0, 3), 'paint_white', (0, 1, 0), jit=0.003)
    b.box((0.03, 0.045, 0.02), (-0.02, 1.47, 0.115), (18, 0, 0), 'black')
    c = (0.55, 0, 0)
    turn(b, c, (0, 1, 0), [(0.03, 3.0), (0.03, 2.965), (0.05, 2.955), (0.185, 2.895), (0.19, 2.88)][::-1], 11, lambda i, k: 'paint_white' if i == 0 else mix('green', 'black', 0.25 * (k % 2)))
    turn(b, c, (0, 1, 0), [(0.03, 2.955), (0.178, 2.885)], 11, lambda i, k: 'paint_white' if k % 2 else 'cream')
    disc(b, (0.55, 3.0, 0), (0, 1, 0), 0.03, 7, 'steel_dark')
    g = part('Bohlam', 112, (0.55, 2.90, 0))
    g.blob(0.05, (0, -0.006, 0), 2, 'lamp', (1, 1.15, 1), 0.0)
    for f in range(len(g.fmat)):
        g.fmat[f] = GLOW
    g.tube([(0, 0.035, 0), (0, 0.07, 0)], [0.02, 0.024], 6, 'brass')
    return [b, g]


def pagar_halaman():
    """Two metres of picket fence, once white. One picket is gone and one has snapped."""
    b = part('Badan', 113)
    r = b.rng
    b.box((0.09, 1.2, 0.08), (0.0, 0.5, -0.075), (0, 4, 1.2), mix('wood_grey', 'wood_dark', 0.4), (0, 1, 0), 0.92, jit=0.006)
    for y in (0.33, 0.83):
        beam(b, (-1.0, y, -0.017), (1.0, y + 0.004, -0.017), 0.075, 0.034, mix('wood_grey', 'wood', 0.3), (0, 0, 1), 0.0)
    for i in range(10):
        x = -0.9 + 0.2 * i + r.uniform(-0.014, 0.014)
        if i == 7:
            stud(b, (x, 0.83, 0.001), (0, 0, 1), 0.009, 'rust')
            continue
        w, h, a = r.uniform(0.075, 0.1), r.uniform(1.02, 1.15), r.uniform(-1.6, 1.6)
        y0 = r.uniform(0.04, 0.09)
        c = mix('paint_white', 'wood_grey', r.random() ** 0.8 * 0.85)
        if i == 2:
            h, a = 0.62, 4.0
        b.push((x, 0, 0.0), (0, 0, a))
        s = w / 2
        out = [(-s, y0), (s, y0 + r.uniform(-0.02, 0.02)), (s, h - 0.08), (r.uniform(-0.01, 0.01), h), (-s, h - 0.08)]
        if i == 2:                                           # snapped: the edge is all splinters
            out = [(-s, y0), (s, y0), (s, h - 0.12), (s * 0.4, h - 0.02), (s * 0.1, h - 0.13), (-s * 0.5, h), (-s, h - 0.07)]
        facing(b, [(px, py, 0.022) for px, py in out], (0, 0, 1), c, (0, 1, 0))
        facing(b, [(px, py, 0.0) for px, py in out], (0, 0, -1), mix(c, 'wood_grey', 0.5), (0, 1, 0))
        for k in range(len(out)):
            (x0, y0_), (x1, y1_) = out[k], out[(k + 1) % len(out)]
            if k == 0:
                continue
            facing(b, [(x0, y0_, 0), (x1, y1_, 0), (x1, y1_, 0.022), (x0, y0_, 0.022)], (y1_ - y0_, x0 - x1, 0), 'trunk_cut' if i == 2 and k > 1 else shade(c, 0.75), (x1 - x0, y1_ - y0_, 0))
        b.pop()
        stud(b, (x, 0.83, 0.022), (0, 0, 1), 0.009, 'rust')
    return [b]


def ranjang_barak():
    """Plank bunk in the barracks: blanket folded square, pillow at -Z, everything as it was left."""
    b = part('Badan', 114)
    r = b.rng
    for x in (-0.35, 0.35):
        for z in (-0.88, 0.88):
            plate(b, (0.07, 0.42, 0.07), (x, 0.21, z), col='wood_dark', along=(0, 1, 0), skip='yY')
        plate(b, (0.035, 0.09, 1.9), (x * 1.09, 0.385, 0), col='wood_dark', along=(0, 0, 1), skip='Yy')
    for z in (-0.932, 0.932):
        plate(b, (0.76, 0.09, 0.035), (0, 0.385, z), col='wood_dark', skip='yY')
    for k in range(4):
        plate(b, (0.188, 0.03, 1.9), (-0.3 + 0.2 * k, 0.445, 0), (0, r.uniform(-0.4, 0.4), 0), mix('wood', 'wood_grey', 0.2 + 0.6 * r.random()), (0, 0, 1), '', 0.0015)
    facing(b, [(-0.3, 0.4605, -0.52), (0.3, 0.4605, -0.52), (0.31, 0.4605, 0.62), (-0.29, 0.4605, 0.6)], (0, 1, 0), mix('sack_dark', 'bamboo', 0.4), (1, 0, 0))    # mat worn into the boards
    rows = [[(-0.25, 0.46, -0.88), (0.25, 0.46, -0.88), (0.25, 0.46, -0.6), (-0.25, 0.46, -0.6)], [(-0.27, 0.5, -0.9), (0.27, 0.5, -0.9), (0.265, 0.5, -0.585), (-0.265, 0.5, -0.585)],
            [(-0.19, 0.555, -0.83), (0.19, 0.545, -0.83), (0.19, 0.55, -0.655), (-0.19, 0.555, -0.655)]]
    ids = [[b.vert(p) for p in q] for q in rows]
    for i in range(2):
        for k in range(4):
            k2 = (k + 1) % 4
            b.face((ids[i][k2], ids[i][k], ids[i + 1][k], ids[i + 1][k2]), 'cream' if i else shade('cream', 0.7), (1, 0, 0))
    b.face(list(reversed(ids[2])), 'paint_white', (1, 0, 0))
    for k in range(3):
        y = 0.46 + 0.04 * k
        plate(b, (0.42 - 0.012 * k, 0.037, 0.36 - 0.01 * k), (0.005 * k, y + 0.0185, 0.66), (0, r.uniform(-1.5, 1.5), 0), ('cloth_dark', 'cloth', mix('cloth', 'sack_dark', 0.3))[k], (1, 0, 0), 'y', 0.003)
    for x in (-0.12, 0.12):
        facing(b, [(x - 0.03, 0.5795, 0.485), (x + 0.03, 0.5795, 0.485), (x + 0.03, 0.5795, 0.835), (x - 0.03, 0.5795, 0.835)], (0, 1, 0), 'paint_red', (0, 0, 1))
    return [b]


def sepatu():
    """A pair of rubber boots, polished for a shift that never came."""
    b = part('Badan', 115)
    for s in (-1, 1):
        b.push((0.068 * s, 0, 0.0), (0, 4 * s, 0))
        rows = []
        # height, half width, back, front of the outline at that height
        for y, w, z0, z1 in ((0.0, 0.043, -0.128, 0.148), (0.028, 0.049, -0.133, 0.152), (0.07, 0.048, -0.13, 0.128), (0.115, 0.045, -0.124, 0.03), (0.2, 0.05, -0.126, -0.004), (0.33, 0.056, -0.132, 0.0), (0.34, 0.056, -0.132, 0.0)):
            m, h = (z0 + z1) / 2, (z1 - z0) / 2
            rows.append([V(math.cos(a) * w, y, m + math.sin(a) * h) for a in (TAU * k / 8 + TAU / 16 for k in range(8))])
        ids = [[b.vert(p) for p in q] for q in rows]
        for i in range(6):
            for k in range(8):
                k2 = (k + 1) % 8
                c = mix('rubber', 'steel_dark', 0.35) if i in (0, 5) else mix('rubber', 'black', 0.5 * (k % 2))
                b.face((ids[i][k2], ids[i][k], ids[i + 1][k], ids[i + 1][k2]), c, (0, 1, 0) if i > 2 else (0, 0, 1))
        b.poly([p + V(0, -0.004, 0) for p in reversed(rows[-1])], 'black', (1, 0, 0))
        # shine: two strokes down the shaft, one on the toe
        for p in ([(0.0, 0.31, 0.0025), (0.014, 0.3, 0.001), (0.012, 0.14, 0.016), (0.003, 0.13, 0.022)], [(-0.02, 0.285, -0.0005), (-0.013, 0.28, 0.001), (-0.014, 0.2, 0.001), (-0.018, 0.2, 0.0)],
                  [(-0.016, 0.0755, 0.112), (0.014, 0.076, 0.112), (0.018, 0.09, 0.075), (-0.012, 0.092, 0.07)]):
            facing(b, [(x, y, z) for x, y, z in p], (0, 0.5, 1), 'steel', (0, 1, 0), mat=CAT)
        b.pop()
    return [b]


def loker():
    """Steel locker, hollow, with a shelf and two hooks. The door hangs on its left edge; the name plate is empty."""
    b = part('Badan', 116)
    C, D, I = mix('green', 'steel', 0.45), mix('green', 'steel_dark', 0.55), mix('green', 'black', 0.55)
    w, h, z0, z1 = 0.21, 1.75, -0.23, 0.205
    for s in (-1, 1):
        facing(b, [(w * s, 0.06, z0), (w * s, 0.06, z1), (w * s, h, z1), (w * s, h, z0)], (s, 0, 0), C, (0, 1, 0))
        facing(b, [((w - 0.015) * s, 0.09, z0 + 0.01), ((w - 0.015) * s, 0.09, z1), ((w - 0.015) * s, h - 0.03, z1), ((w - 0.015) * s, h - 0.03, z0 + 0.01)], (-s, 0, 0), I, (0, 1, 0))
        facing(b, [(w * s, 0.06, z1), ((w - 0.015) * s, 0.06, z1), ((w - 0.015) * s, h, z1), (w * s, h, z1)], (0, 0, 1), D, (0, 1, 0))
        for z in (z0 + 0.02, z1 - 0.02):
            plate(b, (0.035, 0.06, 0.035), (0.19 * s, 0.03, z), col='steel_dark', along=(0, 1, 0), skip='yY')
    facing(b, [(-w, 0.06, z0), (w, 0.06, z0), (w, h, z0), (-w, h, z0)], (0, 0, -1), D, (0, 1, 0))
    facing(b, [(-w, 0.09, z0 + 0.01), (w, 0.09, z0 + 0.01), (w, h - 0.03, z0 + 0.01), (-w, h - 0.03, z0 + 0.01)], (0, 0, 1), I, (0, 1, 0))
    for y, n, c in ((h, 1, C), (h - 0.03, -1, I), (0.09, 1, I), (0.06, -1, D), (1.42, 1, D), (1.405, -1, I)):
        facing(b, [(-w, y, z0), (w, y, z0), (w, y, z1), (-w, y, z1)], (0, n, 0), c, (1, 0, 0))
    for y0, y1 in ((0.06, 0.09), (h - 0.03, h), (1.405, 1.42)):
        facing(b, [(-w, y0, z1), (w, y0, z1), (w, y1, z1), (-w, y1, z1)], (0, 0, 1), D, (1, 0, 0))
    facing(b, [(w + 0.001, 0.06, -0.2), (w + 0.001, 0.06, 0.2), (w + 0.001, 0.2, 0.2), (w + 0.001, 0.1, 0.05), (w + 0.001, 0.16, -0.1)], (1, 0, 0), 'rust', (0, 0, 1))
    b.tube([(-0.19, 1.33, -0.02), (0.19, 1.33, -0.02)], 0.009, 5, 'steel')
    for x in (-0.07, 0.08):
        b.tube([(x, 1.33, -0.02), (x, 1.29, -0.005), (x, 1.255, 0.01), (x, 1.265, 0.035)], 0.006, 4, 'steel', up=(1, 0, 0))

    d = part('Daun', 117, (-0.21, 0, 0.205))
    x0, x1, y0, y1, t = 0.004, 0.416, 0.068, 1.742, 0.022
    mid = (x0 + x1) / 2
    facing(d, [(x0, y0, t), (x1, y0, t), (x1, y1, t), (x0, y1, t)], (0, 0, 1), C, (0, 1, 0))
    facing(d, [(x0, y0, 0.002), (x1, y0, 0.002), (x1, y1, 0.002), (x0, y1, 0.002)], (0, 0, -1), I, (0, 1, 0))
    for q, n in (([(x0, y0), (x1, y0)], (0, -1, 0)), ([(x1, y0), (x1, y1)], (1, 0, 0)), ([(x1, y1), (x0, y1)], (0, 1, 0)), ([(x0, y1), (x0, y0)], (-1, 0, 0))):
        facing(d, [(*q[0], 0.002), (*q[1], 0.002), (*q[1], t), (*q[0], t)], n, D, (0, 1, 0))
    for y in (1.63, 1.595, 1.56, 0.3, 0.265, 0.23):          # air slots
        facing(d, [(mid - 0.09, y, t + 0.001), (mid + 0.09, y, t + 0.001), (mid + 0.09, y + 0.013, t + 0.001), (mid - 0.09, y + 0.013, t + 0.001)], (0, 0, 1), 'black', (1, 0, 0))
        facing(d, [(mid - 0.092, y + 0.013, t + 0.001), (mid + 0.092, y + 0.013, t + 0.001), (mid + 0.092, y + 0.017, t + 0.009), (mid - 0.092, y + 0.017, t + 0.009)], (0, 0.6, 1), shade(C, 1.25), (1, 0, 0), D)
    plate(d, (0.22, 0.08, 0.006), (mid, 1.5, t + 0.003), col='steel_dark', skip='z')
    facing(d, [(mid - 0.1, 1.47, t + 0.0068), (mid + 0.1, 1.47, t + 0.0068), (mid + 0.1, 1.53, t + 0.0068), (mid - 0.1, 1.53, t + 0.0068)], (0, 0, 1), 'cream', (1, 0, 0), mat=CAT)
    plate(d, (0.026, 0.11, 0.02), (0.372, 0.98, t + 0.01), col='steel', along=(0, 1, 0), skip='z')
    disc(d, (0.372, 0.9, t + 0.001), (0, 0, 1), 0.012, 7, 'brass')
    for q, c in (([(0.31, y0 + 0.002), (x1, y0 + 0.002), (x1, 0.24), (0.385, 0.17), (0.35, 0.1)], 'rust'), ([(0.05, 0.62), (0.13, 0.55), (0.2, 0.63), (0.12, 0.71)], D)):
        facing(d, [(x, y, t + 0.001) for x, y in q], (0, 0, 1), c, (0, 1, 0))
    return [b, d]


MODELS = [
    ('Gardu', gardu), ('Papan_Gambar', papan_gambar), ('Selimut', selimut), ('Termos', termos), ('Rantang', rantang), ('Tas', tas),
    ('Genset_Tua', genset_tua), ('Tiang_Lampu', tiang_lampu), ('Pagar_Halaman', pagar_halaman), ('Ranjang_Barak', ranjang_barak),
    ('Sepatu', sepatu), ('Loker', loker),
]


if __name__ == '__main__':
    o = os.path.join(out_dir(), 'Rumah')
    only = [a[7:].split(',') for a in sys.argv if a.startswith('--only=')]
    for nm, fn in MODELS:
        if only and nm not in only[0]:
            continue
        reset()
        parts = fn()
        report(nm, *parts)
        obs = []
        for p in parts:
            ob = p.to_object(p.mats)
            ob.location = g2b(p.at)
            obs.append(ob)
        export(os.path.join(o, nm + '.gltf'), obs, blend=blend_path(nm) if '--blend' in sys.argv else None)
