"""Shared modelling kit for Plantation.

Every model in the game is built from this file, which is what keeps them looking like one set:
flat facets, a small amount of hand-cut wobble, colours from one palette, and a direction for
the gouge marks on every single face.

Coordinates are written the way Godot sees them (Y up, metres). The kit converts to Blender's
Z-up space when the mesh is made, and the glTF exporter converts back.

Per-corner data that the cukil shader reads:
  Color (COLOR_0)  the face colour, stored as plain sRGB numbers so dark tones keep their steps
  hatch (UV1)      metres across (u) and along (v) the gouge direction of that face
  sway  (UV2)      x: how far the wind may move this point (metres), y: phase 0..1
"""
import math
import os
import random

import bpy
from mathutils import Matrix, Vector

UP = Vector((0, 1, 0))
TAU = math.tau

# ---------------------------------------------------------------- palette
INK = {
    # living things on the estate
    'frond': '#6f8a3c', 'frond_dark': '#4a6230', 'frond_new': '#a5b04a', 'frond_dead': '#a9834a',
    'frond_dead_dark': '#7b5a35', 'rib': '#b3a04e', 'fern': '#5f8f4a', 'fern_light': '#8fb35a',
    'trunk': '#7a5a42', 'trunk_dark': '#533c30', 'trunk_cut': '#b98f5e', 'moss': '#6c7a3a',
    # the one hot colour in the game
    'ripe': '#e8501c', 'ripe_hi': '#ff9a2e', 'ripe_tip': '#7d1f14', 'unripe': '#3a2338', 'unripe_hi': '#5d3c55',
    'stalk': '#b59a5c', 'husk': '#8a6f45',
    # made things
    'wood': '#8f6a45', 'wood_dark': '#5e4532', 'wood_grey': '#8d8272', 'zinc': '#8f989a', 'rust': '#9c5230',
    'steel': '#9aa3a6', 'steel_dark': '#4b5357', 'rubber': '#2c2a2b', 'paint_white': '#e9e2cf',
    'paint_blue': '#3c6f86', 'paint_blue_dark': '#28495c', 'paint_yellow': '#e3b23c', 'paint_red': '#b03a24',
    'glass': '#5f7f86', 'lamp': '#ffe9a8', 'cloth': '#6d6a5b', 'cloth_dark': '#46453d', 'sack': '#d6c9a4',
    'sack_dark': '#a4946d', 'rope': '#b39a68', 'soil': '#a45a35', 'soil_dark': '#6f3d2a', 'stone': '#8c867b',
    'stone_dark': '#605b55', 'skin': '#a8704c', 'skin_dark': '#7c4e35', 'bone': '#e6dcc0', 'black': '#17131a',
    'boar': '#54433c', 'boar_dark': '#33292a', 'boar_bristle': '#7a6250', 'snout': '#8c6558',
    'tiger': '#d9822b', 'tiger_light': '#efe0bd', 'tiger_stripe': '#1d1619',
}


def rgb(c):
    """Palette name, '#rrggbb' or an (r, g, b) tuple -> tuple of 0..1 sRGB numbers."""
    if isinstance(c, (tuple, list)):
        return tuple(c[:3])
    c = INK.get(c, c).lstrip('#')
    return tuple(int(c[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def mix(a, b, t):
    a, b = rgb(a), rgb(b)
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def shade(c, k):
    return tuple(max(0.0, min(1.0, x * k)) for x in rgb(c))


def V(*a):
    return Vector(a[0]) if len(a) == 1 else Vector(a)


def g2b(p):
    """Godot (Y up) -> Blender (Z up)."""
    return Vector((p[0], -p[2], p[1]))


def lerp(a, b, t):
    return a + (b - a) * t


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


_LETTERS = {}


def letters():
    if not _LETTERS:
        import json
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'huruf', 'bentuk.json')) as f:
            _LETTERS.update(json.load(f))
    return _LETTERS


def _area(q):
    return sum(q[i][0] * q[(i + 1) % len(q)][1] - q[(i + 1) % len(q)][0] * q[i][1] for i in range(len(q))) / 2


def _inside(p, q):
    c = False
    for i in range(len(q)):
        a, b = q[i], q[i - 1]
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            c = not c
    return c


# ---------------------------------------------------------------- mesh builder
class Block:
    """A block of wood being cut: collects faces, then turns into one Blender mesh."""

    def __init__(self, name, seed=1):
        self.name = name
        self.rng = random.Random(seed)
        self.v, self.w, self.g = [], [], []
        self.faces, self.fcol, self.falong, self.fmat = [], [], [], []
        self.xf = [Matrix.Identity(4)]
        self.bone = None
        self.mat = 0
        self.wob = 0.0

    # -- transform stack -------------------------------------------------
    def push(self, pos=(0, 0, 0), rot=(0, 0, 0), scale=1.0):
        """rot is degrees about X, Y, Z (applied Y, then X, then Z like a camera rig)."""
        s = (scale,) * 3 if isinstance(scale, (int, float)) else scale
        m = Matrix.Translation(V(pos)) @ Matrix.Rotation(math.radians(rot[1]), 4, 'Y') \
            @ Matrix.Rotation(math.radians(rot[0]), 4, 'X') @ Matrix.Rotation(math.radians(rot[2]), 4, 'Z') \
            @ Matrix.Diagonal((s[0], s[1], s[2], 1))
        self.xf.append(self.xf[-1] @ m)
        return self

    def push_m(self, m):
        self.xf.append(self.xf[-1] @ m)
        return self

    def pop(self):
        self.xf.pop()
        return self

    # -- raw geometry ----------------------------------------------------
    def vert(self, p, sway=0.0, phase=0.0, bone=None):
        p = self.xf[-1] @ V(p)
        if self.wob:
            r = self.rng
            p = p + Vector((r.uniform(-1, 1), r.uniform(-1, 1), r.uniform(-1, 1))) * self.wob
        self.v.append(p)
        self.w.append((sway, phase))
        self.g.append(bone if bone is not None else self.bone)
        return len(self.v) - 1

    def face(self, idx, col, along=UP, mat=None):
        """along: direction (current local space) that gouge marks run on this face."""
        d = (self.xf[-1].to_3x3() @ V(along))
        self.faces.append(tuple(idx))
        self.fcol.append(rgb(col))
        self.falong.append(d.normalized() if d.length > 1e-6 else UP)
        self.fmat.append(self.mat if mat is None else mat)

    def poly(self, pts, col, along=UP, sway=0.0, phase=0.0, mat=None, both=False):
        """One flat polygon. both=True also adds the back side (for leaves)."""
        sw = sway if isinstance(sway, (list, tuple)) else [sway] * len(pts)
        ids = [self.vert(p, sw[i], phase) for i, p in enumerate(pts)]
        self.face(ids, col, along, mat)
        if both:
            ids2 = [self.vert(p, sw[i], phase) for i, p in enumerate(pts)]
            self.face(list(reversed(ids2)), col, along, mat)

    # -- solids ----------------------------------------------------------
    def box(self, size, pos=(0, 0, 0), rot=(0, 0, 0), col='wood', along=None, taper=1.0, chamfer=0.0,
            top=None, jit=0.0, faces='xXyYzZ', mat=None):
        """Box centred on pos. taper scales the top (Y+) face. chamfer cuts the four upright edges."""
        sx, sy, sz = size[0] / 2, size[1] / 2, size[2] / 2
        self.push(pos, rot)
        r = self.rng
        tx, tz = (taper, taper) if isinstance(taper, (int, float)) else taper

        def ring(y, kx, kz):
            if chamfer > 0:
                c = chamfer
                x, z = sx * kx, sz * kz
                pts = [(-x + c, y, -z), (x - c, y, -z), (x, y, -z + c), (x, y, z - c), (x - c, y, z), (-x + c, y, z),
                       (-x, y, z - c), (-x, y, -z + c)]
            else:
                x, z = sx * kx, sz * kz
                pts = [(-x, y, -z), (x, y, -z), (x, y, z), (-x, y, z)]
            return [(p[0] + r.uniform(-jit, jit), p[1] + r.uniform(-jit, jit), p[2] + r.uniform(-jit, jit)) for p in pts]

        a = [self.vert(p) for p in ring(-sy, 1, 1)]
        b = [self.vert(p) for p in ring(sy, tx, tz)]
        n = len(a)
        al = along if along is not None else (UP if sy >= max(sx, sz) else ((1, 0, 0) if sx >= sz else (0, 0, 1)))
        for i in range(n):
            j = (i + 1) % n
            self.face((a[j], a[i], b[i], b[j]), col if n == 4 or i % 2 == 0 else shade(col, 1.12), al, mat)
        cap = al if along is not None else ((1, 0, 0) if sx >= sz else (0, 0, 1))
        self.face(list(reversed(b)), top or col, cap, mat)
        self.face(a, col, cap, mat)
        self.pop()

    def tube(self, path, radii, sides=8, col='wood', caps=(True, True), along='axis', twist=0.0, sway=None,
             phase=0.0, jit=0.0, flat=1.0, up=None, bones=None, cap_col=None, mat=None):
        """Swept tube. path: points; radii: one per point. col may be a function (i, j) -> colour.
        along: 'axis' (marks run down the length) or 'ring' (marks run round it). flat squashes one axis."""
        path = [V(p) for p in path]
        n = len(path)
        if isinstance(radii, (int, float)):
            radii = [radii] * n
        t0 = (path[1] - path[0]).normalized()
        ref = V(up) if up is not None else (UP if abs(t0.dot(UP)) < 0.9 else V(1, 0, 0))
        side = t0.cross(ref).normalized()
        rings = []
        tang = []
        for i in range(n):
            t = (path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized()
            side = (side - t * side.dot(t)).normalized()
            other = t.cross(side).normalized()
            ids = []
            for k in range(sides):
                a = TAU * k / sides + twist * i
                rr = radii[i] * (1 + self.rng.uniform(-jit, jit))
                p = path[i] + side * math.cos(a) * rr + other * math.sin(a) * rr * flat
                ids.append(self.vert(p, sway[i] if sway else 0.0, phase, bones[i] if bones else None))
            rings.append(ids)
            tang.append(t)
        for i in range(n - 1):
            for k in range(sides):
                k2 = (k + 1) % sides
                c = col(i, k) if callable(col) else col
                if along == 'axis':
                    al = tang[i]
                else:
                    m = (self.v[rings[i][k2]] - self.v[rings[i][k]])
                    al = self.xf[-1].to_3x3().inverted() @ m
                self.face((rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]), c, al, mat)
        cc = cap_col or (col(0, 0) if callable(col) else col)
        if caps[0]:
            self.face(list(reversed(rings[0])), cc, side, mat)
        if caps[1]:
            self.face(rings[-1], cc, side, mat)
        return rings

    def lathe(self, profile, sides=10, col='wood', along='ring', jit=0.0, mat=None, caps=(True, True)):
        """profile: list of (radius, y). Spins round Y."""
        pts = [V(0, y, 0) for _, y in profile]
        self.tube(pts, [r for r, _ in profile], sides, col, caps, along, jit=jit, up=(1, 0, 0), mat=mat)

    def blob(self, r, pos=(0, 0, 0), sub=1, col='stone', scale=(1, 1, 1), jit=0.12, along=(1, 0, 0), sway=0.0):
        """Rough-cut lump (an icosphere with uneven facets)."""
        import bmesh
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
        ids = {}
        for bv in bm.verts:
            k = 1 + self.rng.uniform(-jit, jit)
            p = V(pos) + V(bv.co.x * scale[0], bv.co.z * scale[1], -bv.co.y * scale[2]) * r * k
            ids[bv.index] = self.vert(p, sway)
        for f in bm.faces:
            c = col() if callable(col) else col
            self.face([ids[v.index] for v in f.verts], c, along)
        bm.free()

    def leaf(self, base, tip, width, normal, col, sway=0.0, phase=0.0, fold=0.25, mid=0.4, back=None, both=True, tipw=0.0):
        """One folded leaflet: four triangles at most, darker on one side of the fold."""
        base, tip, nrm = V(base), V(tip), V(normal).normalized()
        d = tip - base
        s = d.cross(nrm).normalized() * width
        m = base + d * mid
        keel = m - nrm * width * fold
        sw = (sway * 0.25, sway * 0.6, sway)
        c2 = back if back is not None else shade(col, 0.72)
        for sgn, c in ((1, col), (-1, c2)):
            pts = [base, m + s * sgn, tip, keel]
            sws = [sw[0], sw[1], sw[2], sw[1]]
            if sgn < 0:
                pts.reverse()
                sws.reverse()
            self.poly(pts, c, d, sws, phase, both=both)

    def text(self, s, size, col, center=True, depth=0.0, along=(1, 0, 0), track=0.0, mat=None):
        """Painted lettering in the game's own display face, lying in the local XY plane and facing +Z.
        size is the capital height in metres. depth > 0 gives the letters thickness."""
        from mathutils.geometry import tessellate_polygon
        f = letters()
        k = size / 700.0
        total = sum(f.get(c, f[' '])[0] + track for c in s) * k
        x = -total / 2 if center else 0.0
        for c in s:
            adv, cs = f.get(c, f[' '])
            outer = [q for q in cs if _area(q) < 0]
            holes = [q for q in cs if _area(q) > 0]
            for o in outer:
                loops = [o] + [h for h in holes if _inside(h[0], o)]
                flat = [p for q in loops for p in q]
                ids = [self.vert((x + p[0] * k, (p[1] - 350) * k, depth)) for p in flat]
                for t in tessellate_polygon([[Vector((p[0], p[1], 0)) for p in q] for q in loops]):
                    a, b, d = (flat[i] for i in t)
                    if (b[0] - a[0]) * (d[1] - a[1]) - (b[1] - a[1]) * (d[0] - a[0]) < 0:
                        t = (t[0], t[2], t[1])
                    self.face([ids[i] for i in t], col, along, mat)
                if depth > 0:
                    for q in loops:
                        for i in range(len(q)):
                            p0, p1 = q[i], q[(i + 1) % len(q)]
                            self.poly([(x + p0[0] * k, (p0[1] - 350) * k, 0), (x + p0[0] * k, (p0[1] - 350) * k, depth),
                                       (x + p1[0] * k, (p1[1] - 350) * k, depth), (x + p1[0] * k, (p1[1] - 350) * k, 0)], shade(col, 0.6), (0, 0, 1), mat=mat)
            x += (adv + track) * k
        return total

    # -- output ----------------------------------------------------------
    def tris(self):
        return sum(len(f) - 2 for f in self.faces)

    def to_object(self, mats=('Cukil',)):
        me = bpy.data.meshes.new(self.name)
        me.from_pydata([g2b(p) for p in self.v], [], self.faces)
        me.polygons.foreach_set('use_smooth', [False] * len(me.polygons))
        for m in mats:
            me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
        me.polygons.foreach_set('material_index', self.fmat)
        col = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER')
        h = me.uv_layers.new(name='hatch')
        s = me.uv_layers.new(name='sway')
        me.color_attributes.active_color = col
        cd, hd, sd = [], [], []
        for fi, f in enumerate(self.faces):
            pts = [self.v[i] for i in f]
            n = Vector((0, 0, 0))
            for i in range(len(pts)):            # Newell normal, safe for any polygon
                p, q = pts[i], pts[(i + 1) % len(pts)]
                n += Vector(((p.y - q.y) * (p.z + q.z), (p.z - q.z) * (p.x + q.x), (p.x - q.x) * (p.y + q.y)))
            n = n.normalized() if n.length > 1e-12 else UP
            d = self.falong[fi]
            t = d - n * d.dot(n)
            if t.length < 1e-4:
                t = n.orthogonal()
            t.normalize()
            b = n.cross(t)
            for i in f:
                p = self.v[i]
                cd += [*self.fcol[fi], 1.0]
                hd += [p.dot(b), 1.0 - p.dot(t)]
                sd += [self.w[i][0], 1.0 - self.w[i][1]]
        col.data.foreach_set('color', cd)
        h.data.foreach_set('uv', hd)
        s.data.foreach_set('uv', sd)
        me.validate(clean_customdata=False)
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        groups = {}
        for i, b in enumerate(self.g):
            if b is None:
                continue
            for name, wt in (b.items() if isinstance(b, dict) else ((b, 1.0),)):
                groups.setdefault(name, []).append((i, wt))
        for name, lst in groups.items():
            vg = ob.vertex_groups.new(name=name)
            for i, wt in lst:
                vg.add([i], wt, 'REPLACE')
        return ob


# ---------------------------------------------------------------- rig + animation
class Rig:
    """Small armature helper. Bones and poses are given in Godot axes."""

    def __init__(self, name='Rangka'):
        self.arm = bpy.data.armatures.new(name)
        self.ob = bpy.data.objects.new(name, self.arm)
        bpy.context.scene.collection.objects.link(self.ob)
        self.defs = []

    def bone(self, name, head, tail, parent=None):
        self.defs.append((name, V(head), V(tail), parent))
        return self

    def build(self):
        bpy.context.view_layer.objects.active = self.ob
        bpy.ops.object.mode_set(mode='EDIT')
        for name, h, t, parent in self.defs:
            eb = self.arm.edit_bones.new(name)
            eb.head, eb.tail = g2b(h), g2b(t)
            if parent:
                eb.parent = self.arm.edit_bones[parent]
        bpy.ops.object.mode_set(mode='OBJECT')
        for pb in self.ob.pose.bones:
            pb.rotation_mode = 'QUATERNION'
        return self

    def bind(self, ob):
        ob.parent = self.ob
        m = ob.modifiers.new('Armature', 'ARMATURE')
        m.object = self.ob

    @staticmethod
    def _rot(e):
        ax, ay, az = (math.radians(a) for a in e)
        return Matrix.Rotation(ay, 3, Vector((0, 0, 1))) @ Matrix.Rotation(ax, 3, Vector((1, 0, 0))) \
            @ Matrix.Rotation(az, 3, Vector((0, -1, 0)))

    def action(self, name, frames, fps=30, loop=True):
        """frames: {frame: {bone: (rx, ry, rz) or ((rx, ry, rz), (dx, dy, dz))}} in degrees and metres."""
        self.ob.animation_data_create()
        act = bpy.data.actions.new(name)
        act.use_fake_user = True
        self.ob.animation_data.action = act
        used = sorted({b for fr in frames.values() for b in fr})
        for f in sorted(frames):
            for b in used:
                pb = self.ob.pose.bones[b]
                val = frames[f].get(b)
                if val is None:
                    continue
                e, d = val if isinstance(val[0], (tuple, list)) else (val, None)
                rest = pb.bone.matrix_local.to_3x3()
                pb.rotation_quaternion = (rest.inverted() @ self._rot(e) @ rest).to_quaternion()
                pb.keyframe_insert('rotation_quaternion', frame=f)
                if d is not None:
                    pb.location = rest.inverted() @ g2b(d)
                    pb.keyframe_insert('location', frame=f)
        for pb in self.ob.pose.bones:
            pb.rotation_quaternion = (1, 0, 0, 0)
            pb.location = (0, 0, 0)
        return act


# ---------------------------------------------------------------- file handling
def reset(fps=30):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = fps


def export(path, objects, anim=False, blend=None):
    """Write one glTF (.gltf + .bin) and, when blend is given, the editable .blend beside the scripts."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action='DESELECT')
    for o in objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    glb = path.lower().endswith('.glb')
    bpy.ops.export_scene.gltf(
        filepath=path, export_format='GLB' if glb else 'GLTF_SEPARATE', use_selection=True,
        export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_yup=True, export_normals=True,
        export_texcoords=True, export_materials='EXPORT', export_animations=anim, export_skins=anim,
        export_animation_mode='ACTIONS', export_force_sampling=True, export_optimize_animation_size=True,
        export_rest_position_armature=True, export_apply=False)
    if not glb:
        stamp(path)
    if blend:
        os.makedirs(os.path.dirname(blend), exist_ok=True)
        forget_folder()
        bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)


def forget_folder():
    """Blender stores the last folder of its file browser in every .blend, and with it the name of whoever
    made it. The slashes write over the old text; setting a short path alone leaves the rest behind."""
    for screen in bpy.data.screens:
        for area in screen.areas:
            for space in area.spaces:
                if space.type == 'FILE_BROWSER' and space.params:
                    space.params.directory = b'/' * 1000
                    space.params.directory = b'//'


def stamp(path):
    """Godot decides whether to re-import a model from the .gltf text alone. When only the .bin beside it
    changes (a moved vertex, a new pose) nothing would happen, so the .bin's checksum goes into the text."""
    import hashlib
    import json
    with open(path, encoding='utf-8') as f:
        d = json.load(f)
    h = hashlib.md5()
    for b in d.get('buffers', []):
        with open(os.path.join(os.path.dirname(path), b['uri'].replace('%20', ' ')), 'rb') as f:
            h.update(f.read())
    d['asset'].setdefault('extras', {})['bin_md5'] = h.hexdigest()
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(d, f, indent='\t')


def out_dir():
    """Where the glTF files go: --out=<dir> after '--', or the game's '3D Asset' folder."""
    import sys
    for a in sys.argv:
        if a.startswith('--out='):
            return a[6:]
    return os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '3D Asset'))


def blend_path(name):
    return os.path.join(os.path.dirname(os.path.abspath(__file__)), 'blend', name + '.blend')


def report(name, *blocks):
    print('MODEL %-26s %6d tris' % (name, sum(b.tris() for b in blocks)))
