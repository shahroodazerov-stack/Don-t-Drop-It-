"""Build the handmade cast: clay heads and hands, wool, felt and corduroy clothes.

    blender -b -P authoring/puppets.py -- [courier|groom|bride|gran|guest] [--size 2048] [--blend out.blend] [--glb out.glb]
    blender -b -P authoring/puppets.py -- clips     (only the moves, takes seconds)

Blender axes: Z up, a puppet faces -Y. `_L` is negative X, the same naming the older
residents and the cab fitter use. Everyone shares the skeleton, clips, hands and face
shapes. Materials are procedural here and baked to one colour and one normal map, so
the game draws two meshes and two textures per person.
"""
import math
import os
import random
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector as V, noise
from mathutils.bvhtree import BVHTree

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAST = ("courier", "groom", "bride", "gran", "guest")
FACES = ("Blink", "Happy", "Wide", "Worry", "Cheer", "Gasp", "Grit", "Wink")
who = "courier"

BONES = {  # name: (head, tail, parent)
    "Root": ((0, 0, 0), (0, 0, .12), None),
    "Hips": ((0, 0, .58), (0, 0, .76), "Root"),
    "Chest": ((0, 0, .76), (0, 0, 1.12), "Hips"),
    "Head": ((0, 0, 1.20), (0, 0, 1.62), "Chest"),
    "Cap": ((0, .05, 1.68), (0, .08, 1.88), "Head"),
    "Scarf1": ((0, .17, 1.13), (0, .25, .99), "Chest"),
    "Scarf2": ((0, .25, .99), (0, .29, .83), "Scarf1"),
    "Satchel": ((.26, .0, .84), (.36, .0, .50), "Hips"),
}
for tag, s in (("_L", -1), ("_R", 1)):
    BONES |= {
        "Shoulder" + tag: ((s * .200, 0, 1.070), (s * .415, 0, .885), "Chest"),
        "Elbow" + tag: ((s * .415, 0, .885), (s * .595, -.015, .710), "Shoulder" + tag),
        "Hand" + tag: ((s * .595, -.015, .710), (s * .672, -.02, .632), "Elbow" + tag),
        "Fingers" + tag: ((s * .672, -.02, .632), (s * .75, -.025, .555), "Hand" + tag),
        "Thigh" + tag: ((s * .135, 0, .58), (s * .142, -.012, .35), "Hips"),
        "Shin" + tag: ((s * .142, -.012, .35), (s * .148, .01, .125), "Thigh" + tag),
        "Foot" + tag: ((s * .148, .01, .125), (s * .158, -.16, .05), "Shin" + tag),
    }

parts = []


# ---------------------------------------------------------------- materials
def linear(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [*(x / 12.92 if x < .04045 else ((x + .055) / 1.055) ** 2.4 for x in c), 1]


def weave_image(kind):
    """One seamless stitch. Red is height, so it drives both the bump and the shading."""
    if kind in bpy.data.images:
        return bpy.data.images[kind]
    n = 128
    v, u = np.mgrid[0:n, 0:n] / n
    h = np.zeros((n, n))
    if kind == "knit":  # two slanted loops make the V, and each tucks under the next row
        for s in (-1, 1):
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    x, y = u - (.5 + s * .235 + dx), v - (.5 + dy)
                    a = s * .40
                    p, q = x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)
                    d = (p / .235) ** 2 + (q / .74) ** 2
                    ply = .06 * np.sin((q * 5 + p * 9) * math.tau)
                    h = np.maximum(h, np.sqrt(np.clip(1 - d, 0, 1)) * (.86 + .14 * (.5 - y)) + ply * (d < .8))
    elif kind == "cord":
        h = np.abs(np.sin(u * math.pi)) ** .6
    else:  # lace: rings joined by bars
        for dx in (0, 1):
            for dy in (0, 1):
                r = np.hypot(u - dx, v - dy)
                h = np.maximum(h, np.clip(1 - np.abs(r - .36) / .13, 0, 1))
        h = np.maximum(h, np.clip(1 - np.hypot(u - .5, v - .5) / .17, 0, 1))
    img = bpy.data.images.new(kind, n, n)
    img.colorspace_settings.name = "Non-Color"
    px = np.ones((n, n, 4), dtype=np.float32)
    px[..., :3] = np.clip(h, 0, 1)[..., None]
    img.pixels.foreach_set(px.ravel())
    img.pack()
    return img


def stuff(colour, kind):
    """clay, felt, wool (yarn), knit, cord, lace, linen, bead or wire in one colour."""
    name = colour + "_" + kind
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, link = m.node_tree.nodes, m.node_tree.links.new
    b = n["Principled BSDF"]
    b.inputs["Roughness"].default_value = .85
    base = linear(colour)
    b.inputs["Base Color"].default_value = base
    if kind == "bead":
        b.inputs["Roughness"].default_value = .12
        return m
    space = n.new("ShaderNodeTexCoord")
    bump = n.new("ShaderNodeBump")
    link(bump.outputs[0], b.inputs["Normal"])
    tint = n.new("ShaderNodeMixRGB")
    tint.inputs[1].default_value = base
    link(tint.outputs[0], b.inputs["Base Color"])

    def grain(scale, detail=2., rough=.5):
        t = n.new("ShaderNodeTexNoise")
        link(space.outputs["Object"], t.inputs["Vector"])
        t.inputs["Scale"].default_value, t.inputs["Detail"].default_value, t.inputs["Roughness"].default_value = scale, detail, rough
        return t.outputs[0]

    def ramp(source, a, z, top):
        r = n.new("ShaderNodeValToRGB")
        link(source, r.inputs[0])
        r.color_ramp.elements[0].position, r.color_ramp.elements[1].position = a, z
        r.color_ramp.elements[1].color = (top, top, top, 1)
        return r.outputs[0]

    def plus(a, b_, k):
        x = n.new("ShaderNodeMath")
        x.operation = "MULTIPLY_ADD"
        link(b_, x.inputs[0])
        x.inputs[1].default_value = k
        link(a, x.inputs[2])
        return x.outputs[0]

    def shade(k):
        return [c * k for c in base[:3]] + [1]
    tint.inputs[2].default_value = shade(.60)
    if kind == "clay":
        # thumb presses, then the ridges of the thumb itself where the noise allows
        press = grain(8.5, 3)
        ridge = n.new("ShaderNodeTexWave")
        link(space.outputs["Object"], ridge.inputs["Vector"])
        ridge.inputs["Scale"].default_value, ridge.inputs["Distortion"].default_value, ridge.inputs["Detail"].default_value = 32, 15, 2
        link(plus(plus(press, ridge.outputs["Fac"], .045), grain(60, 3), .10), bump.inputs["Height"])
        bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = .75, .022
        link(ramp(press, .36, .78, .55), tint.inputs[0])
        tint.inputs[2].default_value = [base[0] * .82, base[1] * .56, base[2] * .52, 1]
    elif kind in ("felt", "linen"):
        fuzz = grain(105 if kind == "felt" else 210, 6, .8)
        link(plus(fuzz, grain(9, 2), .8), bump.inputs["Height"])
        bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = (.9, .011) if kind == "felt" else (.5, .006)
        link(ramp(fuzz, .34, .72, .8 if kind == "felt" else .3), tint.inputs[0])
    elif kind == "wool":
        fuzz = grain(130, 5, .75)
        link(fuzz, bump.inputs["Height"])
        bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = .7, .008
        link(ramp(fuzz, .35, .75, .8), tint.inputs[0])
    elif kind in ("knit", "cord", "lace"):
        tex = n.new("ShaderNodeTexImage")
        tex.image = weave_image(kind)
        where = n.new("ShaderNodeUVMap")
        where.uv_map = "Weave"
        link(where.outputs[0], tex.inputs[0])
        split = n.new("ShaderNodeSeparateColor")
        link(tex.outputs[0], split.inputs[0])
        height = split.outputs[0]
        link(plus(height, grain(120, 4, .7), .22), bump.inputs["Height"])
        bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = 1., {"knit": .022, "cord": .014, "lace": .012}[kind]
        flip = n.new("ShaderNodeInvert")
        link(height, flip.inputs[1])
        link(flip.outputs[0], tint.inputs[0])
        tint.inputs[2].default_value = shade(.30 if kind != "lace" else .70)
    return m


def blend(a, b, k):
    """A colour between two materials made by stuff()."""
    a, b = a.name.split("_")[0], b.name.split("_")[0]
    return "".join("%02X" % round(int(a[i:i + 2], 16) * (1 - k) + int(b[i:i + 2], 16) * k) for i in (0, 2, 4))


# ---------------------------------------------------------------- shapes
def finish(bm, name, mat, bone=None, weave=None, smooth=True, wob=0., keys=None):
    """Register a part. bone is a name, a fn(vertex)->{bone: weight} or None for the torso.
    weave(co) -> (turns around, stitches along); its third value is stitches per turn."""
    if wob:
        for v in bm.verts:
            v.co += noise.noise_vector(v.co * 7) * wob
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if all(e.is_manifold for e in bm.edges) and bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    if name in ("Veil", "Shawl") and sum(f.normal.dot(V((f.calc_center_median().x, f.calc_center_median().y, 0))) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)  # a single sheet has no inside to go by
    bm.loops.layers.uv.new("UVMap")
    layer = bm.loops.layers.uv.new("Weave")
    for f in bm.faces:
        f.smooth = smooth
        if weave:
            mid = weave(f.calc_center_median())[0]
            for l in f.loops:
                a, along, cols = weave(l.vert.co)
                a = mid + (a - mid + .5) % 1 - .5
                l[layer].uv = (a * cols, along)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    parts.append((ob, bone))
    return ob


def loft(bm, rings, n=20, power=2., cap=(True, True)):
    """rings: (centre, rx, ry, axis_x, axis_y). Closed tube through superellipses."""
    loops = []
    for c, rx, ry, ax, ay in rings:
        row = []
        for i in range(n):
            t = math.tau * i / n
            u, v = math.cos(t), math.sin(t)
            u = math.copysign(abs(u) ** (2 / power), u)
            v = math.copysign(abs(v) ** (2 / power), v)
            row.append(bm.verts.new(V(c) + V(ax) * rx * u + V(ay) * ry * v))
        loops.append(row)
    for a, b in zip(loops, loops[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    if cap[0]:
        bm.faces.new(loops[0])
    if cap[1]:
        bm.faces.new(loops[-1])
    return loops


def upright(rows, n=24, power=2., m=None):
    """rows: (z, rx, ry[, x, y]). m moves the finished shape."""
    bm = bmesh.new()
    loft(bm, [((r[3] if len(r) > 3 else 0, r[4] if len(r) > 4 else 0, r[0]), r[1], r[2], (1, 0, 0), (0, 1, 0)) for r in rows], n, power)
    if m:
        bm.transform(m)
    return bm


def spline(points, values, steps):
    """Catmull-Rom through points, with eased values between them."""
    p, out, val = [V(q) for q in points], [], []
    for i in range(len(p) - 1):
        a, b, c, d = p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)]
        for k in range(steps):
            t = k / steps
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
            val.append(values[i] + (values[i + 1] - values[i]) * t * t * (3 - 2 * t))
    return out + [p[-1]], val + [values[-1]]


def tube(bm, points, radii, n=14, flat=1., up=(0, 1, 0), steps=1, cap=(True, True)):
    if steps > 1:
        points, radii = spline(points, radii, steps)
    pts, rings = [V(p) for p in points], []
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        x = d.cross(V(up)).normalized()
        rings.append((p, radii[i], radii[i] * flat, x, x.cross(d).normalized()))
    return loft(bm, rings, n, 2., cap)


def rope(*a, **k):
    bm = bmesh.new()
    tube(bm, *a, **k)
    return bm


def ball(bm, c, r, rot=None, seg=20, rows=14):
    m = Matrix.Translation(c) @ (rot.to_4x4() if rot else Matrix()) @ Matrix.Diagonal((*r, 1))
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rows, radius=1, matrix=m)


def lump(c, r, rot=None, seg=20, rows=14):
    bm = bmesh.new()
    ball(bm, c, r, rot, seg, rows)
    return bm


def slab(c, size, rot=None, bevel=.02):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((*size, 1)))
    bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=2, profile=.6, affect="EDGES")
    bm.transform(Matrix.Translation(c) @ (rot.to_4x4() if rot else Matrix()))
    return bm


def turned(axis, degrees):
    return Matrix.Rotation(math.radians(degrees), 3, axis)


def fuse(bm, voxel, smooth, faces):
    """Weld overlapping volumes into one skin and thin it out."""
    me = bpy.data.meshes.new("f")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("f", me)
    bpy.context.collection.objects.link(ob)
    r = ob.modifiers.new("r", "REMESH")
    r.mode, r.voxel_size = "VOXEL", voxel
    s = ob.modifiers.new("s", "SMOOTH")
    s.factor, s.iterations = .5, smooth
    graph = bpy.context.evaluated_depsgraph_get
    count = len(ob.evaluated_get(graph()).data.polygons) * 2
    ob.modifiers.new("d", "DECIMATE").ratio = min(1, faces / max(1, count))
    out = bmesh.new()
    out.from_object(ob, graph())
    bpy.data.objects.remove(ob)
    return out


def tree(*obs):
    bm = bmesh.new()
    for ob in obs:
        bm.from_mesh(ob.data)
    t = BVHTree.FromBMesh(bm)
    bm.free()
    return t


def hit(t, x, z, back=False):
    p, *_ = t.ray_cast(V((x, 2 if back else -2, z)), V((0, -1 if back else 1, 0)))
    if p is None:
        raise ValueError("nothing to lie on at %.3f %.3f" % (x, z))
    return p


def round_z(cols, rows):
    """Weave coordinates for anything lofted up the body."""
    return lambda p: (math.atan2(p.x, -p.y) / math.tau, p.z * rows, cols)


def round_limb(a, b, cols, rows):
    a, d = V(a), (V(b) - V(a)).normalized()
    x = d.cross(V((0, 1, 0))).normalized()
    y = d.cross(x)
    return lambda p: (math.atan2((p - a).dot(x), (p - a).dot(y)) / math.tau, (p - a).dot(d) * rows, cols)


# ---------------------------------------------------------------- weights
def ease(u):
    u = max(0, min(1, u))
    return u * u * (3 - 2 * u)


def torso(p):
    up = ease((p.z - .68) / .24)
    hem = ease((.60 - p.z) / .30) * .60
    right = max(0, min(1, p.x / .24 + .5))
    return {"Chest": up, "Hips": (1 - up) * (1 - hem), "Thigh_L": (1 - up) * hem * (1 - right), "Thigh_R": (1 - up) * hem * right}


def arm(tag):
    a, b = V(BONES["Shoulder" + tag][0]), V(BONES["Elbow" + tag][0])
    d, l = (b - a).normalized(), (b - a).length

    def weight(p):
        u = (p - a).dot(d)
        root, fore = 1 - ease((u + .07) / .10), ease((u - l + .06) / .12)
        return {"Chest": root, "Shoulder" + tag: (1 - root) * (1 - fore), "Elbow" + tag: (1 - root) * fore}
    return weight


# ---------------------------------------------------------------- limbs
def hand(tag, skin, size=1.32):
    """A palm, three separate sausage fingers and a thumb, pressed from one lump of clay."""
    s = -1 if tag == "_L" else 1
    c, d = V(BONES["Hand" + tag][0]), V((s * .70, -.03, -.71)).normalized()
    c += d * .055
    palm = V((-s * .71, 0, -.70)).normalized()
    side = V((0, -1, 0))
    bm = bmesh.new()
    k = size
    ball(bm, c, (.060 * k, .066 * k, .040 * k), Matrix((side, d, palm)).transposed(), 16, 12)
    tube(bm, [c - d * .075, c - d * .01], [.040 * k, .046 * k], 12, up=palm)
    for i in range(3):
        o = (i - 1) * .043 * k
        a = c + side * o + d * .036 * k
        b = a + d * (.072 + .010 * (i == 1)) * k + side * o * .28
        e = b + (d * .88 + palm * .40).normalized() * .060 * k
        tube(bm, [a, a.lerp(b, .5), b, b.lerp(e, .6), e], [.0255 * k, .0265 * k, .0250 * k, .0245 * k, .0150 * k], 12, up=palm)
    a = c + side * .040 * k - d * .012 * k
    b = a + (side * .85 + d * .45 + palm * .30).normalized() * .058 * k
    e = b + (side * .25 + d * .9 + palm * .35).normalized() * .046 * k
    tube(bm, [a, b, e], [.029 * k, .0275 * k, .0160 * k], 12, up=palm)

    def weight(p):
        q = p - c
        f = ease((q.dot(d) - .035 * k) / (.045 * k)) * (1 - ease((q.dot(side) - .068 * k) / (.02 * k)))
        return {"Hand" + tag: 1 - f, "Fingers" + tag: f}
    finish(fuse(bm, .0075, 3, 1500), "Hand" + tag, skin, weight, wob=.004)


def sleeves(mat, radii, weave=0, cuff=None, flare=1.):
    for tag, s in (("_L", -1), ("_R", 1)):
        a, b, c = (V(BONES[n + tag][0]) for n in ("Shoulder", "Elbow", "Hand"))
        end = c + (c - b).normalized() * .012
        path = [a + V((-s * .115, 0, .004)), a + V((-s * .062, 0, .020)), a.lerp(b, .35) + V((s * .012, 0, .014)), b + V((s * .008, .006, .004)), b.lerp(c, .55), end]
        w = round_limb(a, c, weave, 15) if weave else None
        finish(rope(path, [radii[0] * .55] + list(radii), 18, steps=5), "Sleeve" + tag, mat, arm(tag), w, wob=.010)
        if cuff:
            d = (c - b).normalized()
            r = radii[-1] * flare
            finish(rope([end - d * .030, end - d * .022, end + d * .020, end + d * .028], [r * .92, r * 1.14, r * 1.18, r * .9], 18),
                   "Cuff" + tag, cuff, "Elbow" + tag, round_limb(b, c, 16, 22), wob=.003)


def legs(mat, shoe, radii=(.125, .118, .108, .118), weave=0, toe=1., lace=None):
    for tag, s in (("_L", -1), ("_R", 1)):
        def weight(p, tag=tag):
            k = ease((.41 - p.z) / .12)
            return {"Thigh" + tag: 1 - k, "Shin" + tag: k}
        path = [(s * .128, 0, .60), (s * .138, -.004, .44), (s * .144, -.008, .28), (s * .148, .004, .115)]
        finish(rope(path, radii, 20, steps=5), "Leg" + tag, mat, weight, round_limb(path[0], path[-1], weave, 20) if weave else None, wob=.010)
        out = Matrix.Translation((s * .150, 0, 0)) @ Matrix.Rotation(s * .28, 4, "Z")
        bm = bmesh.new()
        ball(bm, (0, -.085, .072), (.098 * toe, .150 * toe, .088))
        ball(bm, (0, .030, .075), (.088, .088, .080))
        for v in bm.verts:
            v.co = out @ v.co
            v.co.z = max(.004, v.co.z)
        finish(fuse(bm, .012, 3, 520), "Shoe" + tag, shoe, "Foot" + tag, wob=.006)
        if lace:
            for y, z in ((-.045, .152), (-.085, .160), (-.125, .157)):
                bm = rope([(-.045, y, z - .012), (0, y - .006, z + .004), (.045, y, z - .012)], [.0075] * 3, 6)
                bm.transform(out)
                finish(bm, "Lace", lace, "Foot" + tag)


def ribs(z, r, mat, n, tall=.040, fat=.017, deep=.90, bone=None, y=0.):
    """A thick ribbed band, one roll of wool per rib."""
    bm = bmesh.new()
    for i in range(n):
        t = math.tau * i / n
        p, out = V((math.sin(t) * r, y - math.cos(t) * r * deep, z)), V((math.sin(t), -math.cos(t), 0)) * .013
        tube(bm, [p - V((0, 0, tall)), p - V((0, 0, tall * .8)) + out * .7, p + out, p + V((0, 0, tall * .8)) + out * .7, p + V((0, 0, tall))],
             [fat * .5, fat * .95, fat * 1.12, fat * .95, fat * .5], 6, up=(0, .1, 0))
    finish(bm, "Ribs", mat, bone)


def stitches(points, mat, bone, size=.0050):
    """Whip stitches: (from, to, outward) triples."""
    bm = bmesh.new()
    for a, b, out in points:
        a, b, out = V(a), V(b), V(out).normalized()
        tube(bm, [a - out * .004, a.lerp(b, .5) + out * .009, b - out * .004], [size] * 3, 5, up=out.cross(b - a))
    finish(bm, "Stitches", mat, bone)


def yarn(c, r, mat, count, seed, thick=.0125, bone="Head", clear=None, long=.55):
    """Loops of wool wound round a ball. clear(p) drops the ones that would cross the face."""
    rnd, bm = random.Random(seed), bmesh.new()
    made = 0
    while made < count:
        q = V((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, .7))).normalized().to_track_quat("Z", "Y")
        start, pts = rnd.random() * math.tau, []
        for k in range(10):
            a = start + k / 9 * math.tau * long
            p = (q @ V((math.cos(a), math.sin(a), rnd.uniform(-.07, .07)))).normalized() * (1 + rnd.uniform(-.02, .055))
            pts.append(V((c[0] + p.x * r[0], c[1] + p.y * r[1], c[2] + p.z * r[2])))
        if clear:  # keep the longest stretch that stays off the face
            run, best = [], []
            for p in pts:
                run = [] if clear(p) else run + [p]
                best = max(best, run, key=len)
            pts = best
            if len(pts) < 4:
                rnd.random()
                count -= .25
                continue
        tube(bm, pts, [thick * .6] + [thick] * (len(pts) - 2) + [thick * .6], 5, up=(.3, .2, 1))
        made += 1
    finish(bm, "Yarn", mat, bone)


# ---------------------------------------------------------------- face
def moving(name, mat, shape, poses=FACES):
    """shape(pose) -> bmesh with the same topology every time. Each pose becomes a shape key."""
    ob = finish(shape("Basis"), name, mat, "Head")
    ob.shape_key_add(name="Basis")
    for pose in poses:
        key, bm = ob.shape_key_add(name=pose), shape(pose)
        for p, v in zip(key.data, bm.verts):
            p.co = v.co
        bm.free()
    return ob


def sheet(rows, cols, at):
    bm = bmesh.new()
    vs = [[bm.verts.new(at(j / cols, i / rows)) for j in range(cols + 1)] for i in range(rows + 1)]
    for a, b in zip(vs, vs[1:]):
        for j in range(cols):
            bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    return bm


def face(t, skin, rosy, hair, eye_x=.086, eye_z=1.560, lid=26, mouth_z=1.352, wide=1., brow=1., teeth="gap", moustache=None, lash=False):
    bag = stuff(blend(skin, rosy, .4), "clay")
    ink, dark = stuff("15110F", "bead"), stuff("43191C", "clay")
    bone, pink = stuff("F1E6CC", "clay"), stuff("C65E5C", "clay")
    # upper lid edge, lower lid edge (degrees from level), bead size
    eyes = {"Basis": (lid, -58, 1.), "Blink": (-34, -40, 1.), "Happy": (20, -4, 1.), "Wide": (58, -60, 1.12), "Worry": (40, -50, 1.05),
            "Cheer": (12, 0, 1.), "Gasp": (66, -64, 1.2), "Grit": (10, -16, 1.), "Wink": (lid, -58, 1.)}
    brows = {"Basis": (0, 0), "Blink": (-.006, 0), "Happy": (.016, .10), "Wide": (.030, .10), "Worry": (.014, .55), "Cheer": (.024, .15),
             "Gasp": (.040, .25), "Grit": (-.018, -.42), "Wink": (.008, -.1)}
    for s in (-1, 1):
        c = hit(t, s * eye_x, eye_z + .006 * s) + V((0, -.004, 0))
        r = .0345 if s < 0 else .0325

        def look(pose, s=s):
            up, low, size = eyes[pose]
            return (-34, -40, 1.) if pose == "Wink" and s < 0 else (up, low, size)

        def bead(pose, c=c, r=r):
            k = look(pose)[2]
            return lump(c, (r * k, r * k, r * k), None, 14, 10)

        def shell(pose, top, c=c, r=r, s=s):
            up, low, k = look(pose)
            edge = up if top else low
            far = 118 if top else -118

            def at(u, v):
                a = (u - .5) * math.radians(196)
                e = math.radians(far + (edge - far) * min(1, v / .8))
                big = r * k * (1.20 if v < .85 else 1.02) + .003 * (1 if top else 0) * math.sin(math.pi * min(1, v))
                # the lids hang lower at the outer corner
                e += math.radians(-9 * s * (u - .5) * 2)
                return c + V((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e))) * big
            return sheet(6, 12, at)
        moving("Bead", ink, bead)
        moving("Lid", skin, lambda p: shell(p, True))
        moving("Bag", bag, lambda p: shell(p, False))
        if lash:
            def lashes(pose, c=c, r=r, s=s):
                e, bm = math.radians(look(pose)[0]), bmesh.new()
                for a in (18, 40, 62):
                    a = math.radians(a) * s
                    d = V((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
                    tube(bm, [c + d * r * 1.12, c + d * r * 1.7 + V((s * .008, 0, .010))], [.0042, .0018], 5)
                return bm
            moving("Lash", ink, lashes)

        def tuft(pose, s=s):
            lift, tilt = brows[pose]
            if pose == "Wink" and s > 0:
                lift += .02
            rnd, bm = random.Random(5 + s), bmesh.new()
            n = 11
            for k in range(n):
                x = (k / (n - 1) - .5) * (.066 + .030 * brow)
                z = eye_z + .054 + lift - abs(x) * .10 - x * tilt + (.010 if s > 0 else 0)
                p = hit(t, s * (eye_x + .006 + x), min(z, eye_z + .13))
                p.z = z
                bend = rnd.uniform(-.010, .010) + x * .22
                tube(bm, [p + V((0, .008, -.014)), p + V((s * bend, -.016 * brow, .006)), p + V((s * (bend * 2 + .006), -.014 * brow, .020 * brow + rnd.uniform(0, .008)))],
                     [.0100 * brow, .0095 * brow, .0035], 5)
            return bm
        moving("Brow", hair, tuft)

    # half width, corner height, top of the gap, bottom of the gap
    lips = {"Basis": (.104, -.022, .006, -.001), "Happy": (.112, .024, -.006, .018), "Worry": (.078, -.026, .016, -.004), "Cheer": (.122, .034, -.004, .066),
            "Gasp": (.050, 0, .030, .044), "Wide": (.036, 0, .016, .020), "Grit": (.110, -.004, .014, .016)}
    if teeth != "gap":  # everyone but the courier is in a better mood
        lips["Basis"] = (.082, .014, .000, .005)

    def curve(pose, a):
        w, c, top, low = lips.get(pose, lips["Basis"])
        k = math.sqrt(max(0, 1 - a * a)) if pose in ("Gasp", "Wide", "Grit") else max(0, 1 - a * a) ** .75
        z = mouth_z + c * a * a
        up, down = z + top * k + .0035 * k, z - low * k - .0035 * k
        return a * w * wide, max(up, down), min(up, down)

    def on(x, z, lift):
        for k in range(12):  # a wide open mouth may reach past a small chin
            try:
                p = hit(t, x, z + k * .006)
                break
            except ValueError:
                continue
        return V((p.x, p.y - lift, p.z))

    def gap(pose):
        def at(u, v):
            x, hi, lo = curve(pose, u * 2 - 1)
            return on(x, lo + (hi - lo) * v, .003)
        return sheet(5, 16, at)

    def lip(pose, top):
        pts, rad = [], []
        for j in range(15):
            a = (j / 14 * 2 - 1) * 1.05
            x, hi, lo = curve(pose, max(-1, min(1, a)))
            x *= 1.05 if abs(a) > 1 else 1
            k = math.sqrt(max(0, 1 - (a / 1.06) ** 2))
            pts.append(on(x, (hi + .005) if top else (lo - .007), .001 + (.004 if not top else 0) * k))
            rad.append(.004 + (.009 if not top else .006) * k)
        return rope(pts, rad, 8, up=(0, 1, 0))

    def tooth(pose):
        bm = bmesh.new()
        open_ = curve(pose, 0)[1] - curve(pose, 0)[2]
        spots = {"gap": ((-.42, .030, .030), (.26, .032, .038)), "row": tuple((x, .023, .020) for x in (-.5, -.25, 0, .25, .5)), "buck": ((-.13, .028, .030), (.13, .028, .030))}[teeth]
        for a, w, h in spots:
            x, hi, lo = curve(pose, a)
            show = 1. if teeth == "gap" else ease((open_ - .012) / .02)
            h = max(.002, min(h, max(h * .8, open_ * .8)) * show)
            z = lo + h * .42 if teeth == "gap" else hi - h * .45
            p = on(x, z, .008 if show > .05 else -.010)
            b = slab(p, (w * wide, .014, h + .004), turned("Y", a * 14), min(.005, h * .3))
            me = bpy.data.meshes.new("t")
            b.to_mesh(me)
            b.free()
            bm.from_mesh(me)
            bpy.data.meshes.remove(me)
        return bm

    def tongue(pose):
        k = {"Cheer": 1., "Gasp": .7, "Happy": .35}.get(pose, .02)
        _, hi, lo = curve(pose, 0)
        p = on(.004, lo + .012 * k, .004 if k > .1 else -.02)
        return lump(p, (.050 * k * wide, .010 * k, .018 * k), None, 12, 8)
    mouths = tuple(p for p in FACES if p not in ("Blink", "Wink"))
    moving("Mouth", dark, gap, mouths)
    moving("UpperLip", skin, lambda p: lip(p, True), mouths)
    moving("LowerLip", rosy if teeth != "gap" else skin, lambda p: lip(p, False), mouths)
    moving("Teeth", bone, tooth, mouths)
    moving("Tongue", pink, tongue, mouths)
    if moustache:
        def tache(pose):
            up = {"Happy": .012, "Cheer": .018, "Gasp": .014, "Worry": -.004}.get(pose, 0)
            rnd, bm = random.Random(2), bmesh.new()
            for s in (-1, 1):
                for k in range(8):
                    a, z = s * (.008 + k * .0105), mouth_z + .040 + up - k * k * .0002
                    p = on(a, z, .010)
                    tube(bm, [p + V((0, .008, .010)), p + V((s * .010, -.008, 0)), p + V((s * (.020 + k * .002), -.004, -.020 + k * .003 + up * .5))],
                         [.0095, .0100, .0040], 5)
            return bm
        moving("Moustache", moustache, tache)


def head(skin, rosy, skull, nose, ears=1., nose_mat=None):
    """skull: balls (centre, radii[, degrees about Y]) welded into one lump of clay."""
    bm = bmesh.new()
    for c, r, *rot in skull:
        ball(bm, c, r, turned("Y", rot[0]) if rot else None, 24, 18)
    ob = finish(fuse(bm, .014, 5, 2600), "Skull", skin, "Head", wob=.010)
    t = tree(ob)
    for s in (-1, 1):
        z = 1.475 + .012 * s
        try:
            p = t.ray_cast(V((s * 2, .03, z)), V((-s, 0, 0)))[0]
        except TypeError:
            raise ValueError("no side to hang an ear on")
        c = V((p.x + s * .018 * ears, .03, z))
        finish(lump(c, (.034 * ears, .056 * ears, .076 * ears), turned("Z", s * 28), 16, 12), "Ear", skin, "Head", wob=.008)
        finish(lump(c + V((s * .016, -.020, -.002)) * ears, (.016 * ears, .032 * ears, .046 * ears), turned("Z", s * 28), 12, 8), "EarIn", rosy, "Head")
    (x, z), r = nose
    p = hit(t, x, z)
    finish(lump((x, p.y - r[1] * .55, z), r, turned("X", -8), 20, 14), "Nose", nose_mat or rosy, "Head", wob=.012)
    return t


def pillbox(at, mat, peak, thread, patch):
    """A small felt cap, whip-stitched round the crown and sat at an angle."""
    m = Matrix.Translation(at) @ turned("Y", -13).to_4x4() @ turned("X", 1).to_4x4()
    finish(upright([(-.052, .170, .166), (-.046, .180, .175), (.052, .194, .189), (.067, .182, .177), (.072, .12, .12), (.070, .02, .02)], 32, 2., m), "Cap", mat, "Cap", wob=.007)
    bm = sheet(5, 20, lambda u, v: (math.sin((u - .5) * 2.4) * (.172 + .110 * v), -math.cos((u - .5) * 2.4) * (.168 + .150 * v), -.040 - .034 * v * v - .06 * abs(u - .5) ** 2 * v))
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=.026)
    bm.transform(m)
    finish(bm, "Peak", peak, "Cap", wob=.004)
    r3, todo = m.to_3x3(), []
    for i in range(24):
        t = math.tau * i / 24
        d = V((math.sin(t), -math.cos(t), 0))
        todo.append((m @ (d * .190 + V((0, 0, .028))), m @ (d * .181 + V((0, 0, .072))), r3 @ (d + V((0, 0, .3)))))
    stitches(todo, thread, "Cap")
    finish(slab(m @ V((.028, -.188, .008)), (.088, .012, .058), r3 @ turned("Y", 6), .004), "Patch", patch, "Cap", wob=.003)
    edge = [(-.044, .029), (.044, .029), (.044, -.029), (-.044, -.029)]
    todo = []
    for (ax, az), (bx, bz) in zip(edge, edge[1:] + edge[:1]):
        for k in (.2, .5, .8):
            q = V((ax + (bx - ax) * k, 0, az + (bz - az) * k))
            todo.append((m @ (V((.028, -.194, .008)) + q * .84), m @ (V((.028, -.190, .008)) + q * 1.16), r3 @ V((0, -1, 0))))
    stitches(todo, peak, "Cap", .0038)


def not_face(p):
    return p.y < -.06 and p.z < 1.66


# ---------------------------------------------------------------- people
def courier():
    """Forty years of deliveries, two teeth, one good jumper."""
    skin, rosy = stuff("CB8C6C", "clay"), stuff("BE5D4E", "clay")
    jumper, plum = stuff("DBA437", "knit"), stuff("8F3F3C", "wool")
    felt, cord = stuff("70405A", "felt"), stuff("626849", "cord")
    grey, cream = stuff("BDB4A8", "wool"), stuff("EFE3C8", "wool")
    rows = [(.515, .262, .228), (.525, .292, .258), (.60, .325, .295, 0, -.012), (.74, .332, .312, 0, -.030), (.90, .295, .262, 0, -.018), (1.05, .245, .200),
            (1.14, .165, .148), (1.20, .115, .110), (1.24, .10, .10)]
    path, _ = spline([V((r[0], 0, 0)) for r in rows], [0] * len(rows), 3)
    radii = [spline([V((r[1], r[2], r[4] if len(r) > 4 else 0)) for r in rows], [0] * len(rows), 3)[0][i] for i in range(len(path))]
    finish(upright([(p.x, q.x, q.y, 0, q.z) for p, q in zip(path, radii)], 40), "Jumper", jumper, None, round_z(36, 15), wob=.008)
    ribs(.530, .300, plum, 32, .040, .0165, .89, y=-.004)
    ribs(1.205, .134, plum, 17, .046, .0165, .95, bone="Chest")
    sleeves(jumper, [.105, .098, .088, .080, .078], 11, plum)
    for tag in ("_L", "_R"):
        hand(tag, skin)
    legs(cord, stuff("43302A", "clay"), weave=15, lace=cream)
    finish(rope([(0, 0, 1.14), (0, -.01, 1.32)], [.095, .105], 14), "Neck", skin, "Head")
    # the bag rides on the left hip, strap across the belly
    t = tree(parts[0][0], *(o for o, _ in parts if o.name.startswith("Sleeve")))
    strap = []
    for x, z in ((-.145, 1.145), (-.09, 1.02), (.0, .90), (.12, .78), (.22, .69)):
        strap.append(hit(t, x, z) + V((0, -.012, 0)))
    rear = [hit(t, x, z, True) + V((0, .012, 0)) for x, z in ((.22, .72), (.05, .92), (-.05, 1.03), (-.11, 1.10), (-.145, 1.15))]
    loop = [V((-.150, .0, 1.222))] + strap + [V((.335, -.05, .625)), V((.345, .06, .635))] + rear + [V((-.150, .0, 1.222))]
    finish(rope(loop, [.021] * len(loop), 8, .45, steps=3), "Strap", stuff("626849", "felt"))
    lean = turned("Y", -7)
    c = V((.395, .0, .515))
    finish(slab(c, (.115, .270, .220), lean, .028), "Bag", felt, "Satchel", wob=.007)
    finish(slab(c + lean @ V((.060, 0, .040)), (.022, .280, .150), lean, .010), "Flap", stuff("8F3F3C", "felt"), "Satchel", wob=.005)
    stitches([(c + lean @ V((.074, y, -.028)), c + lean @ V((.066, y, -.048)), (1, 0, 0)) for y in [k * .032 - .112 for k in range(8)]], cream, "Satchel")
    finish(lump(c + lean @ V((.076, 0, -.010)), (.012, .024, .024), None, 12, 8), "Button", cream, "Satchel")

    t = head(skin, rosy, [((.012, .02, 1.560), (.205, .200, .205)), ((-.005, -.045, 1.400), (.262, .218, .148), 3), ((0, -.170, 1.345), (.150, .090, .085)),
                          ((-.155, -.170, 1.432), (.080, .062, .064)), ((.155, -.170, 1.432), (.080, .062, .064))], ((.010, 1.470), (.080, .086, .072)), 1.05)
    face(t, skin, rosy, grey, eye_z=1.566, lid=36, brow=1.25)
    finish(lump(hit(t, -.115, 1.318) + V((0, -.004, 0)), (.013, .012, .013), None, 8, 6), "Mole", rosy, "Head")
    finish(lump((.01, .055, 1.575), (.205, .188, .185), None, 20, 14), "Scalp", grey, "Head")
    yarn((.01, .050, 1.565), (.222, .205, .200), grey, 40, 3, .0135, clear=not_face)
    yarn((.09, .195, 1.660), (.100, .092, .088), grey, 20, 8, .0135, "Head")
    finish(lump((.09, .195, 1.660), (.085, .078, .074), None, 12, 8), "Bun", grey, "Head")
    finish(rope([(.13, .22, 1.73), (.20, .25, 1.78), (.24, .27, 1.74), (.29, .25, 1.70)], [.012, .012, .011, .006], 6, steps=3), "Stray", grey, "Head")
    pillbox((-.045, -.018, 1.782), felt, stuff("8F3F3C", "felt"), cream, stuff("EFE3C8", "linen"))


def suit(cloth, dark, thread, shirt, bow, shoe):
    """Felt jacket cut from flat pieces, with the tacking stitches left in."""
    rows = [(.505, .205, .175), (.515, .235, .202), (.62, .238, .204), (.78, .226, .192), (.92, .222, .186), (1.04, .215, .170), (1.12, .165, .138), (1.18, .10, .095), (1.20, .05, .05)]
    ob = finish(upright(rows, 32, 2.2), "Jacket", cloth, wob=.006)
    t = tree(ob)
    sleeves(cloth, [.088, .084, .076, .074, .080], cuff=shirt, flare=.92)
    legs(cloth, shoe, (.108, .104, .098, .104), toe=1.05)

    def patch(outline, mat, lift, name):
        def at(u, v):
            z, half, x = outline(v)
            return hit(t, x + half * (u * 2 - 1), z) - V((0, lift, 0))
        bm = sheet(12, 6, at)
        bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=.007)
        finish(bm, name, mat, "Chest")
    patch(lambda v: (.79 + v * .335, .008 + .082 * v, 0), shirt, .006, "Shirt")
    for s in (-1, 1):
        patch(lambda v, s=s: (.765 + v * .345, .012 + .030 * math.sin(math.pi * min(1, v * 1.02)), s * (.018 + .088 * v)), dark, .018, "Lapel")
        todo = []
        for k in range(8):
            v = .10 + k * .115
            x, z = s * (.018 + .088 * v + .012 + .030 * math.sin(math.pi * v)), .765 + v * .345
            p = hit(t, x, z) - V((0, .020, 0))
            todo.append((p + V((-s * .010, 0, .006)), p + V((s * .012, .006, -.004)), (0, -1, 0)))
        stitches(todo, thread, "Chest")
    stitches([(hit(t, 0, z) - V((0, .004, 0)), hit(t, .004, z - .024) - V((0, .004, 0)), (0, -1, 0)) for z in [.74 - k * .044 for k in range(5)]], thread, torso)
    for z in (.70, .60):
        p = hit(t, -.026, z)
        finish(lump(p - V((0, .006, 0)), (.022, .010, .022), None, 12, 8), "Button", bow, torso)
    c = V((0, hit(t, 0, 1.10).y - .032, 1.115))
    bm = bmesh.new()
    for s in (-1, 1):
        tube(bm, [c + V((s * .006, 0, 0)), c + V((s * .050, -.004, .004 * s)), c + V((s * .092, .012, 0))], [.014, .036, .048], 12, .55)
    finish(bm, "Bow", bow, "Chest", wob=.005)
    finish(lump(c - V((0, .010, 0)), (.020, .020, .024), None, 10, 8), "Knot", bow, "Chest")
    return t


def gown(cloth, sash, weave=None, trim=None, sleeve=(.085, .108, .098, .066, .060), cuff=None):
    """One big bell. It moves with both legs, so it swings when they do."""
    rows = [(.030, .36, .34), (.040, .405, .378), (.12, .400, .374), (.30, .345, .322), (.50, .272, .250), (.66, .212, .192), (.76, .186, .166),
            (.88, .202, .180), (1.0, .208, .172), (1.09, .165, .140), (1.15, .105, .098), (1.18, .05, .05)]

    def weight(p):
        w = torso(p)
        low = ease((.42 - p.z) / .36) * .45
        side = max(0, min(1, p.x / .4 + .5))
        return {k: x * (1 - low) for k, x in w.items()} | {"Shin_L": low * (1 - side), "Shin_R": low * side}
    ob = finish(upright(rows, 40), "Gown", cloth, weight, round_z(*weave) if weave else None, wob=.010)
    sleeves(cloth, list(sleeve), weave[0] // 4 if weave else 0, cuff)
    if trim:  # crocheted scallops
        bm = bmesh.new()
        for i in range(20):
            a = math.tau * i / 20
            d, c = V((math.cos(a), math.sin(a), 0)), V((math.sin(a) * .408, -math.cos(a) * .382, .070))
            tube(bm, [c + d * .058 * math.cos(q) + V((0, 0, .052 * math.sin(q) + .01)) for q in [math.pi * (k / 8 * 1.0 + 1) for k in range(9)]], [.0125] * 9, 6, up=(math.sin(a), -math.cos(a), 0))
            tube(bm, [c + d * .030 * math.cos(q) + V((0, 0, .026 * math.sin(q) + .01)) for q in [math.pi * (k / 6 + 1) for k in range(7)]], [.0095] * 7, 5, up=(math.sin(a), -math.cos(a), 0))
        finish(bm, "Scallops", trim, weight)
    band = [(.735, .180, .162), (.742, .200, .180), (.790, .202, .180), (.798, .182, .164)]
    finish(upright(band, 32), "Sash", sash, "Chest", wob=.004)
    c = V((0, .188, .765))
    bm = bmesh.new()
    for s in (-1, 1):
        tube(bm, [c, c + V((s * .060, .018, .024)), c + V((s * .115, .010, .010))], [.018, .040, .052], 10, .4)
        tube(bm, [c, c + V((s * .040, .030, -.080)), c + V((s * .062, .036, -.180))], [.016, .030, .034], 8, .3)
    finish(bm, "BackBow", sash, "Chest", wob=.004)
    return tree(ob)


def spectacles(t, mat, eye_x, eye_z, r=.058):
    bm = bmesh.new()
    for s in (-1, 1):
        c = hit(t, s * eye_x, eye_z) + V((0, -.050, -.004))
        ring = [c + V((math.cos(a) * r, abs(math.cos(a)) * .006, math.sin(a) * r)) for a in [math.tau * k / 20 for k in range(21)]]
        tube(bm, ring, [.0060] * 21, 6, up=(0, 1, 0))
        tube(bm, [c + V((s * r, 0, .008)), V((s * .235, -.02, eye_z - .020))], [.0055] * 2, 5)
    y = hit(t, 0, eye_z).y - .058
    tube(bm, [(-eye_x + r, y + .012, eye_z), (0, y - .010, eye_z + .010), (eye_x - r, y + .012, eye_z)], [.0060] * 3, 6)
    finish(bm, "Spectacles", mat, "Head")


def groom():
    """All ears and nerves. The jacket is borrowed."""
    skin, rosy = stuff("A3663F", "clay"), stuff("99483A", "clay")
    hair, cream = stuff("2E2430", "wool"), stuff("EFE3C8", "wool")
    suit(stuff("3F5470", "felt"), stuff("33425A", "felt"), cream, stuff("EFE3C8", "linen"), stuff("DBA437", "felt"), stuff("5A3428", "clay"))
    for tag in ("_L", "_R"):
        hand(tag, skin, 1.24)
    finish(rope([(0, 0, 1.12), (0, 0, 1.30)], [.070, .078], 14), "Neck", skin, "Head")
    # a long egg, narrow at the top
    t = head(skin, rosy, [((0, .025, 1.590), (.178, .185, .205)), ((.004, -.030, 1.420), (.200, .190, .185)), ((0, -.115, 1.320), (.120, .105, .080))],
             ((-.006, 1.478), (.046, .098, .070)), 1.45, stuff("8E5433", "clay"))
    face(t, skin, rosy, hair, eye_x=.078, eye_z=1.572, lid=46, mouth_z=1.345, wide=.86, brow=1.05, teeth="buck", moustache=hair)
    finish(lump((0, .068, 1.600), (.186, .168, .190), None, 18, 12), "Scalp", hair, "Head")
    rnd = random.Random(4)
    for k in range(46):  # curls: little snails of wool
        a, e = rnd.uniform(0, math.tau), rnd.uniform(-.25, 1.25)
        d = V((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e)))
        c = V((0, .055, 1.625)) + V((d.x * .182, d.y * .172, d.z * .195))
        if not_face(c):
            continue
        x = d.orthogonal().normalized()
        y = d.cross(x)
        finish(rope([c + (x * math.cos(q) + y * math.sin(q)) * (.036 - q * .0036) + d * q * .0035 for q in [i * .9 for i in range(10)]], [.0155] * 9 + [.007], 6, up=d), "Curl", hair, "Head")


def bride():
    """Freckles, a crown of paper flowers and an aunt's curtains."""
    skin, rosy = stuff("D49A72", "clay"), stuff("CB6650", "clay")
    hair, linen, coral = stuff("8A3B26", "wool"), stuff("F0E6D2", "linen"), stuff("DE6B4E", "felt")
    gown(linen, coral, trim=stuff("F6EEDC", "wool"), cuff=stuff("F6EEDC", "wool"))
    for tag in ("_L", "_R"):
        hand(tag, skin, 1.22)
    finish(rope([(0, 0, 1.12), (0, 0, 1.30)], [.066, .076], 14), "Neck", skin, "Head")
    ribs(1.150, .108, stuff("F6EEDC", "wool"), 14, .022, .0150, .95, bone="Chest")
    # wide and round, cheeks first
    t = head(skin, rosy, [((0, .020, 1.540), (.215, .200, .195)), ((0, -.035, 1.425), (.245, .205, .150)), ((-.150, -.150, 1.425), (.085, .070, .070)), ((.150, -.150, 1.425), (.085, .070, .070)),
                          ((0, -.120, 1.345), (.110, .090, .060))], ((.004, 1.462), (.044, .040, .040)), .85, stuff("C77C58", "clay"))
    face(t, skin, rosy, hair, eye_x=.096, eye_z=1.548, lid=44, mouth_z=1.362, wide=1.0, brow=.62, teeth="row", lash=True)
    for x, z in ((-.150, 1.462), (-.118, 1.448), (-.172, 1.436), (.146, 1.460), (.112, 1.446), (.170, 1.440), (-.138, 1.424), (.136, 1.422)):
        finish(lump(hit(t, x, z), (.0085, .005, .0080), None, 6, 5), "Freckle", rosy, "Head")
    finish(lump((0, .050, 1.590), (.215, .192, .180), None, 20, 14), "Scalp", hair, "Head")
    yarn((0, .045, 1.580), (.236, .212, .200), hair, 34, 12, .0160, clear=lambda p: p.y < -.05 and p.z < 1.665)
    for s in (-1, 1):  # one long coil each side
        finish(rope([(s * (.232 + .020 * math.cos(q)), -.030 + .020 * math.sin(q), 1.56 - q * .0135) for q in [k * .8 for k in range(24)]], [.0150] * 23 + [.006], 6, up=(0, 0, 1)), "Coil", hair, "Head")
    finish(lump((0, .100, 1.800), (.120, .115, .105), None, 14, 10), "BunCore", hair, "Cap")
    yarn((0, .100, 1.800), (.138, .132, .122), hair, 22, 5, .0160, "Cap")
    colours = (coral, stuff("F6EEDC", "felt"), stuff("DBA437", "felt"), stuff("E8A79A", "felt"))
    for i in range(7):  # paper flowers
        a = (i / 6 - .5) * 2.5
        d = V((math.sin(a), -math.cos(a), .35)).normalized()
        c = V((math.sin(a) * .222, .030 - math.cos(a) * .206, 1.722 + .012 * math.cos(a)))
        x = d.cross(V((0, 0, 1))).normalized()
        y = d.cross(x)
        big, bm = 1.15 if i % 2 else .92, bmesh.new()
        for k in range(5):
            q = math.tau * k / 5 + i
            p = c + (x * math.cos(q) + y * math.sin(q)) * .027 * big
            ball(bm, p, (.024 * big, .024 * big, .011), Matrix((x, y, d)).transposed(), 10, 6)
        finish(bm, "Flower", colours[i % 4], "Head")
        finish(lump(c + d * .010, (.013, .013, .013), None, 8, 6), "Middle", colours[2 if i % 4 != 2 else 0], "Head")

    def veil(u, v):
        a = (u - .5) * (2.6 - .5 * v)
        r = .200 + .200 * v + .020 * math.sin(a * 8) * v
        return math.sin(a) * r * 1.1, .10 + math.cos(a) * r * (.82 + .16 * v), 1.770 - .86 * v

    def weight(p):
        k, j = ease((1.45 - p.z) / .28), ease((1.17 - p.z) / .2)
        return {"Head": 1 - k, "Scarf1": k * (1 - j), "Scarf2": k * j}
    bm = sheet(12, 18, veil)
    finish(bm, "Veil", stuff("F6EEDC", "lace"), weight, lambda p: (math.atan2(p.x, p.y) / math.tau, p.z * 11, 20))


def gran():
    """She made the toppers. She will be checking them."""
    skin, rosy = stuff("8C5638", "clay"), stuff("8A4034", "clay")
    white, plum, gold = stuff("DAD3C8", "wool"), stuff("7E6394", "knit"), stuff("DBA437", "wool")
    gown(plum, stuff("5F4872", "felt"), (38, 14), cuff=stuff("5F4872", "wool"), sleeve=(.092, .096, .088, .076, .074))
    for tag in ("_L", "_R"):
        hand(tag, skin, 1.18)
    finish(rope([(0, .005, 1.10), (0, .005, 1.32)], [.072, .080], 14), "Neck", skin, "Head")
    ribs(1.180, .100, stuff("5F4872", "wool"), 15, .040, .0150, .95, bone="Chest")
    # crocheted shawl with a fringe

    def shawl(u, v):
        a = (u - .5) * math.tau * .955
        drop = v * (.20 + .16 * abs(math.cos(a)) ** 2)
        r = .112 + .208 * min(1, v * 1.25) ** .7 + .03 * v
        return math.sin(a + math.pi) * r * 1.04, -math.cos(a + math.pi) * r * .94, 1.185 - drop - .035 * v
    bm = sheet(10, 34, shawl)

    def weight(p):
        out = ease((abs(p.x) - .20) / .12) * .55
        return {"Chest": 1 - out, "Shoulder_L" if p.x < 0 else "Shoulder_R": out}
    finish(bm, "Shawl", stuff("DBA437", "lace"), weight, lambda p: (math.atan2(p.x, -p.y) / math.tau, p.z * 12, 18), wob=.006)
    bm = bmesh.new()
    for k in range(34):
        p = V(shawl((k + .5) / 34, 1))
        tube(bm, [p + V((0, 0, .008)), p * 1.0 + V((p.x * .03, p.y * .03, -.030)), p + V((p.x * .02, p.y * .02, -.066))], [.0085, .0095, .0045], 5)
    finish(bm, "Fringe", gold, weight)
    t = head(skin, rosy, [((0, .020, 1.500), (.188, .182, .175)), ((0, -.040, 1.395), (.205, .180, .118)), ((0, -.150, 1.330), (.085, .075, .055)),
                          ((-.120, -.140, 1.410), (.070, .060, .055)), ((.120, -.140, 1.410), (.070, .060, .055))], ((0, 1.440), (.050, .070, .046)), 1.1, stuff("9A5A40", "clay"))
    face(t, skin, rosy, white, eye_x=.078, eye_z=1.512, lid=28, mouth_z=1.362, wide=.78, brow=.70, teeth="row")
    finish(lump((0, -.186, 1.140), (.026, .014, .026), None, 12, 8), "Brooch", rosy, "Chest")
    spectacles(t, stuff("C9973A", "wool"), .080, 1.508)
    finish(lump((0, .045, 1.550), (.190, .175, .165), None, 20, 14), "Scalp", white, "Head")
    yarn((0, .040, 1.545), (.208, .192, .182), white, 36, 21, .0145, clear=lambda p: p.y < -.05 and p.z < 1.625)
    finish(lump((0, .060, 1.800), (.140, .135, .115), None, 14, 10), "BunCore", white, "Cap")
    yarn((0, .060, 1.800), (.158, .152, .132), white, 30, 6, .0145, "Cap")
    for s in (-1, 1):  # knitting needles through the bun
        finish(rope([(s * .22, .02, 1.90), (-s * .20, .09, 1.72)], [.0085, .0065], 7), "Needle", stuff("B4694A", "clay"), "Cap")
        finish(lump((s * .225, .018, 1.904), (.020, .020, .020), None, 10, 8), "Knob", stuff("5F4872", "felt"), "Cap")


def guest():
    """The uncle who cries at weddings."""
    skin, rosy = stuff("E0A07E", "clay"), stuff("CC6350", "clay")
    beard, moss, shirt = stuff("C2602E", "wool"), stuff("5E8064", "knit"), stuff("EFE3C8", "linen")
    rows = [(.505, .235, .205), (.515, .270, .236), (.62, .298, .266, 0, -.010), (.78, .300, .272, 0, -.016), (.94, .275, .232), (1.06, .240, .188), (1.14, .160, .140), (1.20, .10, .10)]
    finish(upright(rows, 40, 2.1), "Vest", moss, None, round_z(34, 15), wob=.007)
    ribs(.520, .278, stuff("41604E", "wool"), 28, .034, .0165, .88, y=-.003)
    sleeves(shirt, [.104, .098, .088, .078, .076], cuff=shirt)
    for tag in ("_L", "_R"):
        hand(tag, skin, 1.36)
    legs(stuff("7A4E3A", "cord"), stuff("3B2C2A", "clay"), weave=14)
    finish(rope([(0, 0, 1.12), (0, 0, 1.28)], [.100, .100], 14), "Neck", skin, "Head")
    t = head(skin, rosy, [((0, .015, 1.560), (.200, .198, .200)), ((0, -.030, 1.400), (.232, .205, .165)), ((0, -.120, 1.330), (.150, .100, .080))], ((0, 1.478), (.066, .072, .058)), 1.1)
    face(t, skin, rosy, beard, eye_x=.082, eye_z=1.562, lid=34, mouth_z=1.372, wide=.80, brow=1.35, teeth="row", moustache=beard)
    # beard: a bib of wool loops
    rnd, bm = random.Random(9), bmesh.new()
    for k in range(64):
        a = rnd.uniform(-1.35, 1.35)
        z = 1.345 - rnd.random() * .085 + .085 * (abs(a) / 1.35) ** 2
        c = V((math.sin(a) * .232, .0 - math.cos(a) * (.232 if abs(a) < .6 else .212), z))
        if abs(c.x) < .085 and c.z > 1.325:
            continue
        d = V((math.sin(a), -math.cos(a), -.2)).normalized()
        x = d.cross(V((0, 0, 1))).normalized()
        y = d.cross(x)
        tube(bm, [c + (x * math.cos(q) + y * math.sin(q)) * .026 + d * .010 * math.sin(q * 1.5) for q in [i * .8 for i in range(8)]], [.0150] * 7 + [.006], 5, up=d)
    finish(bm, "Beard", beard, "Head")
    finish(lump((0, -.030, 1.340), (.215, .190, .085), None, 20, 12), "BeardCore", beard, "Head")
    yarn((0, .070, 1.520), (.212, .165, .130), beard, 22, 31, .0145, clear=lambda p: p.y < .0 or p.z > 1.62)
    finish(lump((0, .058, 1.510), (.200, .150, .115), None, 16, 10), "Scalp", beard, "Head")
    finish(lump((-.13, -.268, .98), (.030, .016, .030), None, 10, 8), "Rosette", stuff("DE6B4E", "felt"), "Chest")
    c = V((0, -.165, 1.135))
    bm = bmesh.new()
    for s in (-1, 1):
        tube(bm, [c, c + V((s * .045, -.004, .003)), c + V((s * .082, .014, 0))], [.012, .032, .042], 12, .55)
    ball(bm, c - V((0, .012, 0)), (.018, .016, .021), None, 10, 8)
    finish(bm, "Bow", stuff("DE6B4E", "felt"), "Chest", wob=.004)


# ---------------------------------------------------------------- assembly
def skeleton():
    data = bpy.data.armatures.new("Skeleton")
    ob = bpy.data.objects.new("Courier", data)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (a, b, parent) in BONES.items():
        e = data.edit_bones.new(name)
        e.head, e.tail = a, b
        if parent:
            e.parent = data.edit_bones[parent]
        # roll: local X runs across the body for every limb, so +X rotation always pitches
        e.align_roll(V((0, -1, 0)))
        e.use_deform = name != "Root"
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob


def assemble(rig):
    for ob, bone in parts:
        rule = bone or torso
        for v in ob.data.vertices:
            for name, k in ({rule: 1} if isinstance(rule, str) else rule(v.co)).items():
                if k > .001:
                    (ob.vertex_groups.get(name) or ob.vertex_groups.new(name=name)).add([v.index], k, "REPLACE")

    def join(obs, name):
        # joining merges shape keys by name, and parts without a key keep their rest shape
        bpy.ops.object.select_all(action="DESELECT")
        for o in obs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]
        bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active
        ob.name = ob.data.name = name
        ob.parent = rig
        return ob
    keyed = [o for o, _ in parts if o.data.shape_keys]
    solid = [o for o, _ in parts if not o.data.shape_keys]
    return join(solid, "Body"), join(keyed, "Face")


def bake(body, face_, size):
    """Everything procedural becomes one colour map (with contact shadows) and one normal map."""
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.use_denoising = False
    if not scene.world:
        scene.world = bpy.data.worlds.new("Bake")
    scene.world.light_settings.distance = .11
    strip = .13
    for ob, low, high in ((body, strip, 1.), (face_, 0., strip)):
        bpy.ops.object.select_all(action="DESELECT")
        ob.select_set(True)
        bpy.context.view_layer.objects.active = ob
        ob.data.uv_layers["UVMap"].active = True
        ob.data.uv_layers["UVMap"].active_render = True
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=.0015, scale_to_bounds=True)
        bpy.ops.object.mode_set(mode="OBJECT")
        uv = np.empty(len(ob.data.loops) * 2, dtype=np.float32)
        ob.data.uv_layers["UVMap"].data.foreach_get("uv", uv)
        uv[1::2] = low + 8 / size + uv[1::2] * (high - low - 16 / size)
        ob.data.uv_layers["UVMap"].data.foreach_set("uv", uv)
    done = {}
    for kind, samples in (("DIFFUSE", 4), ("NORMAL", 8), ("AO", 20)):
        img = bpy.data.images.new(who + "_" + kind.lower(), size, size, float_buffer=False)
        if kind != "DIFFUSE":
            img.colorspace_settings.name = "Non-Color"
        scene.cycles.samples = samples
        for ob in (body, face_):
            for slot in ob.material_slots:
                nodes = slot.material.node_tree.nodes
                target = nodes.get("Target") or nodes.new("ShaderNodeTexImage")
                target.name, target.image = "Target", img
                nodes.active = target
        for ob, other in ((body, face_), (face_, body)):
            # lids and lips move, so they must not leave a shadow on the skull
            other.hide_render = True
            bpy.ops.object.select_all(action="DESELECT")
            ob.select_set(True)
            bpy.context.view_layer.objects.active = ob
            bpy.ops.object.bake(type=kind, pass_filter={"COLOR"} if kind == "DIFFUSE" else set(), margin=6, use_clear=False)
            other.hide_render = False
        px = np.empty(size * size * 4, dtype=np.float32)
        img.pixels.foreach_get(px)
        done[kind] = (img, px)
    img, px = done["DIFFUSE"]
    ao = done["AO"][1].reshape(-1, 4)[:, :1]
    grid = px.reshape(-1, 4)
    ao = .42 + .58 * np.clip(ao * 1.08, 0, 1)
    ao[:int(size * strip) * size] = 1  # the face moves, so its shadows would be wrong
    grid[:, :3] *= ao
    img.pixels.foreach_set(grid.ravel())
    for i in (img, done["NORMAL"][0]):
        i.pack()
    m = bpy.data.materials.new("Handmade")
    m.use_nodes = True
    n, link = m.node_tree.nodes, m.node_tree.links.new
    b = n["Principled BSDF"]
    b.inputs["Roughness"].default_value = .82
    b.inputs["Specular IOR Level"].default_value = .3
    a, c, d = n.new("ShaderNodeTexImage"), n.new("ShaderNodeTexImage"), n.new("ShaderNodeNormalMap")
    a.image, c.image = img, done["NORMAL"][0]
    link(a.outputs[0], b.inputs["Base Color"])
    link(c.outputs[0], d.inputs["Color"])
    link(d.outputs[0], b.inputs["Normal"])
    for ob in (body, face_):
        shiny = {i for i, slot in enumerate(ob.material_slots) if slot.material.name.endswith("_bead")}
        which = [p.material_index in shiny for p in ob.data.polygons]
        bead = next((ob.material_slots[i].material for i in shiny), None)
        ob.data.materials.clear()
        ob.data.materials.append(m)
        if bead:
            bead.node_tree.nodes.remove(bead.node_tree.nodes["Target"])
            ob.data.materials.append(bead)
        for p, k in zip(ob.data.polygons, which):
            p.material_index = int(k)
        ob.data.uv_layers.remove(ob.data.uv_layers["Weave"])


def option(flag, default):
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    return args[args.index(flag) + 1] if flag in args else default


def clips():
    """The shared moves on a bare skeleton. The speck keeps importers calling it one."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    rig = skeleton()
    bm = bmesh.new()
    for p in ((0, 0, .6), (.001, 0, .6), (0, 0, .601)):
        bm.verts.new(p)
    bm.faces.new(bm.verts)
    speck = bpy.data.objects.new("Speck", bpy.data.meshes.new("Speck"))
    bm.to_mesh(speck.data)
    bpy.context.collection.objects.link(speck)
    speck.parent = rig
    for name in BONES:
        speck.vertex_groups.new(name=name).add([0, 1, 2], 1, "REPLACE")
    speck.modifiers.new("Skeleton", "ARMATURE").object = rig
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import puppet_motion
    puppet_motion.animate(rig)
    bpy.ops.export_scene.gltf(filepath=option("--glb", os.path.join(ROOT, "game/art/10_people/cast/clips.glb")), export_format="GLB",
                              export_animation_mode="ACTIONS", export_yup=True, export_optimize_animation_size=True)


if __name__ == "__main__" and "clips" in sys.argv:
    clips()
elif __name__ == "__main__":
    who = next((a for a in sys.argv if a in CAST), "courier")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    globals()[who]()
    rig = skeleton()
    body, features = assemble(rig)
    for ob in (body, features):
        ob.data.calc_loop_triangles()
        print("PUPPET", who, ob.name, len(ob.data.loop_triangles), "triangles",
              [k.name for k in ob.data.shape_keys.key_blocks] if ob.data.shape_keys else "")
    bake(body, features, int(option("--size", 2048 if who == "courier" else 1024)))
    for ob in (body, features):
        ob.modifiers.new("Skeleton", "ARMATURE").object = rig
    glb = option("--glb", os.path.join(ROOT, "game/art/10_people/cast/%s.glb" % who))
    os.makedirs(os.path.dirname(glb), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_animation_mode="ACTIONS", export_morph_normal=False, export_yup=True, export_image_format="JPEG", export_jpeg_quality=92,
                              export_animations=False)  # everyone plays clips.glb
    bpy.ops.wm.save_as_mainfile(filepath=option("--blend", os.path.join(ROOT, "authoring/blends/10_people/cast_%s.blend" % who)), compress=True)
