"""The three tools, held by the player's own hands: egrek (sickle on a long pole), tojok (loading spike)
and ketapel (slingshot).

The hands are modelled in the space of the camera, using the resting transforms from PlayerController.gd,
so the arms always come out of the bottom of the picture.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403


def godot_basis(e):
    x, y, z = (math.radians(a) for a in e)
    return Matrix.Rotation(y, 4, 'Y') @ Matrix.Rotation(x, 4, 'X') @ Matrix.Rotation(z, 4, 'Z')


def in_view(pos, rot):
    """tool space -> camera space"""
    return Matrix.Translation(V(pos)) @ godot_basis(rot)


def hand(b, view, grip, axis, elbow, side=1, r=0.02, scale=1.0, sleeve=0.55, tilt=0.0):
    """A fist closed round a pole. grip: where, axis: pole direction (thumb side), both in tool space.
    elbow: where the arm leaves the picture, in camera space. side: 1 right hand, -1 left hand."""
    inv = view.inverted()
    e = inv @ V(elbow)
    y = V(axis).normalized()
    g = V(grip)
    z = (e - g)
    z = (z - y * z.dot(y)).normalized()            # towards the arm
    x = y.cross(z).normalized()
    m = Matrix((x, y, z)).transposed().to_4x4()
    m.translation = g
    b.push_m(m @ Matrix.Rotation(math.radians(tilt), 4, 'Y') @ Matrix.Diagonal((side * scale, scale, scale, 1)))
    s = 'skin'
    dk = 'skin_dark'
    flip = side < 0
    n0 = len(b.faces)
    px = r + 0.017
    b.box((0.034, 0.088, 0.082), (px, 0.0, 0.012), (0, 8, 0), s, (0, 0, 1), 0.92, 0.007)
    b.box((0.03, 0.06, 0.05), (px + 0.004, -0.006, 0.066), (0, 6, 0), s, (0, 0, 1), 0.9, 0.006)
    for k in range(4):                              # fingers
        yy = 0.034 - 0.0225 * k
        q = (1.0, 1.06, 1.0, 0.86)[k]
        path = [(px + 0.006, yy, -0.026), (px * 0.62, yy, -r - 0.018 * q), (-r * 0.75, yy - 0.001, -r - 0.012 * q), (-r - 0.012, yy - 0.002, 0.004), (-r * 0.6, yy - 0.003, r * 0.9 + 0.006)]
        b.tube(path, [0.0125, 0.0128, 0.0118, 0.0108, 0.0085], 5, lambda i, j: mix(s, dk, 0.0 if j % 2 else 0.35 + 0.1 * i), (True, True), up=(0, 1, 0))
        b.box((0.012, 0.012, 0.003), (-r - 0.013, yy - 0.002, 0.012), (0, -60, 0), mix(s, 'bone', 0.45), (0, 1, 0))
    b.tube([(px - 0.002, 0.03, 0.05), (px * 0.45, 0.047, r + 0.02), (-r * 0.6, 0.046, r + 0.012), (-r - 0.012, 0.04, 0.008)], [0.015, 0.0145, 0.0125, 0.009], 5,
           lambda i, j: mix(s, dk, 0.4 * (j % 2)), (True, True), up=(0, 1, 0))
    b.pop()
    if flip:                                        # mirrored: turn the faces back round
        for i in range(n0, len(b.faces)):
            b.faces[i] = tuple(reversed(b.faces[i]))
    # forearm, in tool space, from the wrist to the edge of the picture
    w = m @ Matrix.Rotation(math.radians(tilt), 4, 'Y') @ V(side * scale * (px + 0.004), -0.008 * scale, 0.075 * scale)
    a = w.lerp(e, sleeve)
    b.tube([w, w.lerp(a, 0.35), a], [0.025 * scale, 0.033 * scale, 0.041 * scale], 7, lambda i, j: mix(s, dk, (0.1, 0.5, 0.25)[j % 3]), (True, False), jit=0.03)
    b.tube([a.lerp(w, 0.1), a, a.lerp(e, 0.2), e], [0.047 * scale, 0.054 * scale, 0.05 * scale, 0.064 * scale], 7,
           lambda i, j: mix('cloth', 'cloth_dark', (0.0, 0.7, 0.35)[(i + j) % 3]), (True, True), jit=0.05)


# ---------------------------------------------------------------- egrek
def egrek(out):
    reset()
    b = Block('Fiber', 2)
    y0, y1, n = -1.5, 1.5, 9
    path, rad = [], []
    for i in range(n + 1):                           # bamboo: a swelling at every joint
        y = lerp(y0, y1, i / n)
        for dy, k in ((-0.012, 1.0), (0.0, 1.22), (0.014, 0.98)):
            path.append((0.004 * math.sin(i * 1.7), y + dy, 0.004 * math.cos(i * 2.3)))
            rad.append(lerp(0.0205, 0.0155, i / n) * k)
    b.tube(path, rad, 6, lambda i, k: 'trunk_cut' if i % 3 == 1 else mix('stalk', 'husk', 0.35 + 0.4 * (k % 2)), cap_col='trunk_cut')
    # binding: rope and a strip of inner tube
    for k in range(5):
        y = 1.27 + k * 0.034
        b.tube([(0, y, 0), (0, y + 0.024, 0)], [0.025, 0.026], 7, 'rope' if k % 2 else 'rubber', (True, True), 'ring', jit=0.06)
    # the sickle: tang, neck, then a hook that closes towards the pole
    tang = [(-0.004, 1.24), (-0.012, 1.5), (-0.022, 1.62), (-0.045, 1.72), (-0.095, 1.805), (-0.175, 1.865), (-0.27, 1.885), (-0.36, 1.855), (-0.43, 1.79), (-0.468, 1.71)]
    width = [0.018, 0.022, 0.034, 0.048, 0.06, 0.066, 0.064, 0.054, 0.034, 0.002]
    outer, inner = [], []
    for i, (x, y) in enumerate(tang):
        p = V(x, y, 0)
        q0, q1 = V(*tang[max(i - 1, 0)], 0), V(*tang[min(i + 1, len(tang) - 1)], 0)
        t = (q1 - q0).normalized()
        nn = V(t.y, -t.x, 0)                          # points out of the hook
        outer.append(p + nn * width[i] * 0.42)
        inner.append(p - nn * width[i] * 0.58)
    th = 0.0065
    for i in range(len(tang) - 1):
        t = outer[i + 1] - outer[i]
        o0, o1, i0, i1 = outer[i], outer[i + 1], inner[i], inner[i + 1]
        m0, m1 = o0.lerp(i0, 0.55), o1.lerp(i1, 0.55)
        z = V(0, 0, th)
        edge = 'bone' if i > 1 else 'steel'
        for s in (1, -1):
            f = lambda pts: pts if s > 0 else list(reversed(pts))
            b.poly(f([o0 + z * s, m0 + z * s, m1 + z * s, o1 + z * s]), mix('steel_dark', 'steel', 0.25), t)
            b.poly(f([m0 + z * s, i0, i1, m1 + z * s]), edge, t)          # the ground bevel catches the light
        b.poly([o0 - z, o0 + z, o1 + z, o1 - z], 'steel', t)
    fiber = b.to_object(('Cukil',))
    report('Egrek', b)
    up = in_view((0.45, -0.25, -1.4), (-45.5, -70, 80))
    h = Block('Tangan', 5)
    hand(h, up, (0, -1.02, 0), (0, 1, 0), (0.62, -0.86, 0.02), 1, 0.0205, 1.12)
    hand(h, up, (0, -0.52, 0), (0, 1, 0), (0.05, -1.02, -0.2), -1, 0.0195, 1.12, 0.6)
    report('Egrek hands', h)
    export(os.path.join(out, 'Egrek.glb'), [fiber, h.to_object(('CukilTangan',))], blend=blend_path('Egrek'))


# ---------------------------------------------------------------- tojok
def tojok(out):
    reset()
    b = Block('Tojok', 3)
    b.tube([(0, 0.44, 0), (0, 0.2, 0), (0, -0.12, 0), (0, -0.16, 0)], [0.0145, 0.0135, 0.0125, 0.016], 7, lambda i, k: mix('wood', 'wood_dark', 0.5 * (k % 2)))
    b.tube([(-0.066, 0.452, 0), (0.0, 0.46, 0), (0.066, 0.452, 0)], [0.014, 0.0175, 0.014], 6, lambda i, k: mix('wood', 'trunk_cut', 0.4 * (k % 2)), up=(0, 0, 1))
    for k in range(4):
        y = 0.07 + 0.02 * k
        b.tube([(0, y, 0), (0, y + 0.015, 0)], [0.017, 0.0175], 7, 'cloth_dark' if k % 2 else 'cloth', (True, True), 'ring')
    b.tube([(0, -0.14, 0), (0, -0.3, 0), (0.006, -0.44, 0), (0.012, -0.515, 0)], [0.0095, 0.0085, 0.0065, 0.0008], 5, lambda i, k: 'bone' if (k + i) % 3 == 0 else 'steel')
    for k in range(2):                              # a barb so the bunch does not slip off
        b.poly([(0.004, -0.36, 0.004 - 0.008 * k), (0.004, -0.4, 0.004 - 0.008 * k), (0.03, -0.35, 0)], 'steel', (0, 1, 0), both=True)
    report('Tojok', b)
    v = in_view((0.215, -0.15, -0.735), (51.5, 90, 82))
    h = Block('Tangan', 6)
    hand(h, v, (0, 0.385, 0), (0, 1, 0), (0.5, -0.62, 0.12), 1, 0.0145, 1.02)
    export(os.path.join(out, 'Tojok.gltf'), [b.to_object(('Cukil',)), h.to_object(('CukilTangan',))], blend=blend_path('Tojok'))


# ---------------------------------------------------------------- ketapel
def ketapel(out):
    reset()
    b = Block('Ketapel', 8)
    c = lambda i, k: mix('wood', 'wood_dark', (0.1, 0.6, 0.3)[(i + k) % 3])
    b.tube([(0, -0.03, 0), (0.003, 0.08, 0.004), (0, 0.17, 0)], [0.021, 0.0185, 0.022], 7, c, cap_col='trunk_cut', jit=0.05)
    for s in (-1, 1):
        b.tube([(0, 0.155, 0), (s * 0.05, 0.21, 0), (s * 0.092, 0.29, 0.002), (s * 0.108, 0.4, 0)], [0.0205, 0.019, 0.0165, 0.0155], 7, c, cap_col='trunk_cut', jit=0.05)
        for k in range(3):
            y = 0.352 + 0.013 * k
            b.tube([(s * 0.1, y, 0), (s * 0.102, y + 0.01, 0)], [0.019, 0.0195], 7, 'rubber' if k != 1 else 'paint_red', (True, True), 'ring')
    for k in range(4):
        y = 0.0 + 0.017 * k
        b.tube([(0, y, 0), (0, y + 0.013, 0)], [0.0235, 0.024], 7, 'rope' if k % 2 else 'husk', (True, True), 'ring')
    report('Ketapel', b)
    view = in_view((0.35, -0.4, -0.65), (0, 180, 0))
    grip = Block('Tangan', 9)
    hand(grip, view, (0, 0.085, 0), (0, 1, 0), (0.62, -0.98, 0.0), 1, 0.021, 1.05)
    # the band, drawn along -Z from the forks to the pouch; the animation stretches it
    k = Block('Karet', 10)
    for s in (-1, 1):
        k.tube([(s * 0.1, 0, 0), (s * 0.055, -0.006, -0.17), (s * 0.018, -0.01, -0.33)], [0.0055, 0.0048, 0.0055], 4, lambda i, j: mix('rubber', 'paint_red', 0.35 * (j % 2)), up=(0, 1, 0))
    k.box((0.05, 0.034, 0.012), (0, -0.01, -0.338), (0, 0, 0), 'skin_dark', (1, 0, 0))
    k.blob(0.016, (0, -0.01, -0.325), 1, 'stone', jit=0.1)
    kob = k.to_object(('Cukil',))
    kob.location = g2b((0, 0.367, 0))
    kob.rotation_mode = 'QUATERNION'
    act = bpy.data.actions.new('Shoot')
    kob.animation_data_create()
    kob.animation_data.action = act
    # rest: hanging; draw: raised and pulled; release: snaps through; settle
    for f, pitch, stretch in ((0, -66, 0.62), (4, -20, 1.0), (9, -4, 1.5), (13, -2, 1.62), (14, 4, 0.28), (16, 30, 0.6), (18, -40, 0.5), (21, -74, 0.66), (24, -62, 0.6), (26, -66, 0.62)):
        # pitch swings the pouch end down
        kob.rotation_quaternion = Matrix.Rotation(math.radians(pitch), 3, Vector((1, 0, 0))).to_quaternion()
        kob.scale = (1, stretch, 1)
        kob.keyframe_insert('rotation_quaternion', frame=f)
        kob.keyframe_insert('scale', frame=f)
    kob.rotation_quaternion = Matrix.Rotation(math.radians(-66), 3, Vector((1, 0, 0))).to_quaternion()
    kob.scale = (1, 0.62, 1)
    export(os.path.join(out, 'Ketapel.gltf'), [b.to_object(('Cukil',)), grip.to_object(('CukilTangan',)), kob], anim=True, blend=blend_path('Ketapel'))


if __name__ == '__main__':
    o = out_dir()
    egrek(o)
    tojok(o)
    ketapel(o)
