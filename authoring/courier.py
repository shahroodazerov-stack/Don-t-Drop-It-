"""Build job 1's cast: one skinned mesh each, a palette texture and face shapes.

    blender -b -P authoring/courier.py -- [courier|bride|groom|gran|guest] [--blend out.blend] [--glb out.glb]

Blender axes: Z up, the courier faces -Y. `_L` is negative X, the same naming the
older residents and the cab fitter use. Everyone shares the head, hands, face shapes,
skeleton and clips. A new resident is a palette, an outfit and hair in WHO.
"""
import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PALETTE = {
    "skin": "EFB088", "blush": "E98468", "nose": "E49A74", "ink": "2B2036",
    "mouth": "7A2536", "tongue": "EE7C74", "teeth": "FFF6E6", "hair": "7B3B2B",
    "coat": "4C5BB5", "coat_dark": "3A4594", "trim": "F8E8C9", "scarf": "F2694C",
    "scarf_dark": "D24C3B", "trousers": "3B3559", "boot": "8E4A34", "sole": "F3DDB8",
    "mitt": "F8E8C9", "cap": "4C5BB5", "cap_dark": "343E86", "brass": "F6BC46",
    "bag": "A65F3B", "bag_dark": "7F442D", "paper": "FFF6E6", "glint": "FFFFFF",
}
WHO = {
    "courier": {},
    "groom": {"skin": "A8683F", "blush": "B9543C", "nose": "985A35", "hair": "2C2029", "coat": "35406F",
              "coat_dark": "28305A", "trim": "FFF6E6", "scarf": "F2694C", "trousers": "35406F",
              "boot": "2C2029", "sole": "4A3440", "mitt": "A8683F", "brass": "F6BC46"},
    "bride": {"skin": "D08A5C", "blush": "D9694F", "nose": "C07A4F", "hair": "6B2E24", "coat": "FFF6E6",
              "coat_dark": "F4DCCB", "trim": "F9C9BD", "scarf": "F2694C", "mitt": "D08A5C", "brass": "F6BC46",
              "bag": "5D9A6B"},
    "gran": {"skin": "8E5636", "blush": "A84E3C", "nose": "7F4A2E", "hair": "D9D2D0", "coat": "7F6BB0",
             "coat_dark": "6A579A", "trim": "F8E8C9", "scarf": "F6BC46", "mitt": "8E5636"},
    "guest": {"hair": "C8602E", "coat": "4E8F7A", "coat_dark": "3C7463", "trim": "FFF6E6", "scarf": "F6BC46",
              "trousers": "4E8F7A", "boot": "5A3428", "sole": "4A3440", "mitt": "EFB088"},
}
who = "courier"
NAMES = list(PALETTE)
GRID = 8

BONES = {  # name: (head, tail, parent)
    "Root": ((0, 0, 0), (0, 0, .12), None),
    "Hips": ((0, 0, .60), (0, 0, .76), "Root"),
    "Chest": ((0, 0, .76), (0, 0, 1.12), "Hips"),
    "Head": ((0, 0, 1.17), (0, 0, 1.62), "Chest"),
    "Cap": ((0, .05, 1.60), (0, .10, 1.82), "Head"),
    "Scarf1": ((-.10, .17, 1.13), (-.13, .25, .99), "Chest"),
    "Scarf2": ((-.13, .25, .99), (-.14, .29, .83), "Scarf1"),
    "Satchel": ((.17, .0, .86), (.24, .0, .56), "Hips"),
}
for tag, s in (("_L", -1), ("_R", 1)):
    BONES |= {
        "Shoulder" + tag: ((s * .165, 0, 1.055), (s * .375, 0, .865), "Chest"),
        "Elbow" + tag: ((s * .375, 0, .865), (s * .548, -.015, .690), "Shoulder" + tag),
        "Hand" + tag: ((s * .548, -.015, .690), (s * .625, -.02, .612), "Elbow" + tag),
        "Fingers" + tag: ((s * .625, -.02, .612), (s * .70, -.025, .535), "Hand" + tag),
        "Thigh" + tag: ((s * .105, 0, .60), (s * .112, -.012, .36), "Hips"),
        "Shin" + tag: ((s * .112, -.012, .36), (s * .118, .01, .125), "Thigh" + tag),
        "Foot" + tag: ((s * .118, .01, .125), (s * .128, -.16, .05), "Shin" + tag),
    }

parts = []


def uv_for(name):
    i = NAMES.index(name)
    return ((i % GRID + .5) / GRID, 1 - (i // GRID + .5) / GRID)


def finish(bm, name, colour, bone=None, smooth=True):
    """Register a part. colour is a palette key or fn(face centre)->key.
    bone is a name, a fn(vertex)->{bone: weight}, or None for heat weights."""
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    layer = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        f.smooth = smooth
        uv = uv_for(colour if isinstance(colour, str) else colour(f.calc_center_median()))
        for l in f.loops:
            l[layer].uv = uv
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    if "--count" in sys.argv: print("PART", name, len(me.polygons))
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
            row.append(bm.verts.new(Vector(c) + Vector(ax) * rx * u + Vector(ay) * ry * v))
        loops.append(row)
    for a, b in zip(loops, loops[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    if cap[0]:
        bm.faces.new(loops[0])
    if cap[1]:
        bm.faces.new(loops[-1])
    return loops


def upright(rows, n=24, power=2.):
    """rows: (z, rx, ry[, x, y])"""
    bm = bmesh.new()
    loft(bm, [((r[3] if len(r) > 3 else 0, r[4] if len(r) > 4 else 0, r[0]), r[1], r[2],
               (1, 0, 0), (0, 1, 0)) for r in rows], n, power)
    return bm


def tube(bm, points, radii, n=14, flat=1., up=(0, 1, 0), power=2., cap=(True, True)):
    pts = [Vector(p) for p in points]
    rings = []
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        x = d.cross(Vector(up)).normalized()
        rings.append((p, radii[i], radii[i] * flat, x, x.cross(d).normalized()))
    return loft(bm, rings, n, power, cap)


def ellipsoid(bm, c, r, rot=None, seg=20, rows=14):
    m = Matrix.Translation(c) @ (rot.to_4x4() if rot else Matrix()) @ Matrix.Diagonal((*r, 1))
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rows, radius=1, matrix=m)


def subdivide(bm, levels=1):
    me = bpy.data.meshes.new("t")
    bm.to_mesh(me)
    ob = bpy.data.objects.new("t", me)
    bpy.context.collection.objects.link(ob)
    mod = ob.modifiers.new("s", "SUBSURF")
    mod.levels = levels
    out = bmesh.new()
    out.from_object(ob, bpy.context.evaluated_depsgraph_get())
    bpy.data.objects.remove(ob)
    bm.free()
    return out


def fuse(bm, voxel, smooth, faces):
    """Weld overlapping volumes into one skin and return even quads."""
    me = bpy.data.meshes.new("f")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("f", me)
    bpy.context.collection.objects.link(ob)
    r = ob.modifiers.new("r", "REMESH")
    r.mode = "VOXEL"
    r.voxel_size = voxel
    s = ob.modifiers.new("s", "SMOOTH")
    s.factor = .5
    s.iterations = smooth
    d = ob.modifiers.new("d", "DECIMATE")
    bpy.context.view_layer.update()
    count = len(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.polygons)
    d.ratio = min(1, faces / max(1, count * 2 if d.ratio == 1 and count else count))
    out = bmesh.new()
    out.from_object(ob, bpy.context.evaluated_depsgraph_get())
    bpy.data.objects.remove(ob)
    return out


# ---------------------------------------------------------------- body
def body():
    if who != "courier":
        formal()
        return
    coat = upright([(.47, .315, .275), (.475, .334, .292), (.52, .328, .286), (.62, .286, .250),
                    (.74, .240, .212), (.88, .206, .180), (1.0, .186, .158), (1.08, .155, .134),
                    (1.14, .105, .100), (1.17, .06, .06)], 28, 2.15)
    sleeves(coat, [.070, .080, .077, .082, .096, .110])
    coat = fuse(coat, .013, 7, 2600)
    finish(coat, "Coat", "coat", None)

    # Hem band, placket and buttons: large readable trims, no printed weave.
    band = upright([(.458, .326, .286), (.450, .345, .302), (.472, .356, .312), (.522, .350, .306),
                    (.540, .334, .291)], 18, 2.15)
    finish(subdivide(band), "Hem", "trim", None)
    body_tree = tree("Coat")
    for z in (.70, .84, .98):
        y = hit(body_tree, 0, z).y
        bm = bmesh.new()
        ellipsoid(bm, (0, y - .004, z), (.024, .013, .024), seg=14, rows=8)
        finish(bm, "Button", "brass", "Chest" if z > .75 else "Hips")
    for s, tag in ((-1, "_L"), (1, "_R")):
        a, b = Vector((s * .503, -.011, .735)), Vector((s * .556, -.015, .681))
        bm = bmesh.new()
        tube(bm, [a, a.lerp(b, .08), a.lerp(b, .5), a.lerp(b, .92), b],
             [.106, .121, .128, .126, .106], 20)
        finish(subdivide(bm), "Cuff" + tag, "trim", "Elbow" + tag)
        mitten(s, tag)
        leg(s, tag)
    scarf()
    satchel()


def sleeves(bm, radii):
    for s in (-1, 1):
        tube(bm, [(s * .06, 0, 1.03), (s * .165, 0, 1.040), (s * .27, 0, .960), (s * .375, 0, .865),
                  (s * .46, -.007, .778), (s * .528, -.013, .710)], radii, 16)


def formal():
    """Wedding clothes: a tailcoat with a bold shirt front, or one big bell of a dress."""
    bride = who in ("bride", "gran")
    if bride:
        rows = [(.035, .40, .37), (.045, .425, .395), (.10, .42, .39), (.28, .355, .325), (.48, .275, .245),
                (.66, .190, .165), (.78, .158, .138), (.90, .172, .148), (1.0, .172, .146), (1.08, .140, .120),
                (1.13, .085, .08), (1.15, .05, .05)]
    else:
        rows = [(.53, .215, .180), (.535, .232, .196), (.60, .235, .198), (.74, .218, .185), (.88, .208, .176),
                (1.0, .200, .162), (1.08, .160, .134), (1.13, .095, .09), (1.15, .05, .05)]
    coat = upright(rows, 28, 2.1)
    sleeves(coat, [.075, .108, .110, .070, .056, .058] if bride else [.070, .080, .074, .070, .070, .074])
    finish(fuse(coat, .013, 6, 2400), "Coat", "coat", None)
    t = tree("Coat")
    neck = upright([(1.08, .074, .070), (1.16, .070, .068), (1.25, .082, .08)], 16)
    finish(neck, "Neck", "skin", "Chest")
    for s, tag in ((-1, "_L"), (1, "_R")):
        a, b = Vector((s * .515, -.012, .723)), Vector((s * .552, -.015, .685))
        bm = bmesh.new()
        w = .070 if bride else .084
        tube(bm, [a, a.lerp(b, .1), a.lerp(b, .9), b], [w * .8, w, w, w * .8], 16)
        finish(bm, "Cuff" + tag, "trim", "Elbow" + tag)
        mitten(s, tag)
        if not bride:
            leg(s, tag)

    def patch(outline, key, lift, name, steps=12):
        """A flat shape laid on the chest: outline(v) -> half width at height v (0..1)."""
        bm = bmesh.new()
        grid = []
        for i in range(steps + 1):
            z, half, x0 = outline(i / steps)
            grid.append([bm.verts.new(hit(t, x0 + half * (j / 6 * 2 - 1), z) + Vector((0, -lift, 0))) for j in range(7)])
        for a, b in zip(grid, grid[1:]):
            for j in range(6):
                bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
        ob = finish(bm, name, key, None)
        if sum(p.normal.y for p in ob.data.polygons) > 0:
            ob.data.flip_normals()

    def bow(c, size, key, bone):
        bm = bmesh.new()
        for s in (-1, 1):
            tube(bm, [c + Vector((s * .008, 0, 0)), c + Vector((s * .040 * size, 0, 0)), c + Vector((s * .068 * size, .012, 0))],
                 [.012 * size, .026 * size, .036 * size], 12, .55, up=(0, 1, 0))
        ellipsoid(bm, c, (.016 * size, .016 * size, .018 * size), None, 10, 8)
        finish(bm, "Bow", key, bone)
    if bride:
        # sash with a bow at the back, scalloped neckline
        sash = upright([(.735, .165, .145), (.740, .178, .157), (.800, .172, .152), (.806, .160, .140)], 28, 2.1)
        finish(sash, "Sash", "scarf", "Chest")
        bow(Vector((0, .175, .775)), 1.7, "scarf", "Chest")
        ruff = bmesh.new()
        for i in range(14):
            a = math.tau * i / 14
            ellipsoid(ruff, (math.sin(a) * .108, -math.cos(a) * .102, 1.112), (.034, .034, .024), None, 10, 7)
        finish(ruff, "Ruff", "trim", "Chest")
        hem = bmesh.new()
        for i in range(22):
            a = math.tau * i / 22
            ellipsoid(hem, (math.sin(a) * .412, -math.cos(a) * .382, .075), (.062, .062, .048), None, 10, 7)
        finish(hem, "Hem", "coat_dark", None)
        if who == "gran":
            return
        # The bouquet belongs to the right hand.
        c = Vector((.668, -.135, .640))
        bm = bmesh.new()
        tube(bm, [c + Vector((-.035, .08, -.06)), c + Vector((-.012, .03, -.02)), c], [.020, .022, .055], 10)
        finish(bm, "Stems", "bag", "Hand_R")
        for k, (x, y, z) in enumerate(((0, -.045, .01), (.05, -.015, .02), (-.05, -.012, .015), (.02, .0, .06), (-.02, -.03, .052),
                                       (.03, -.045, -.035), (-.035, -.035, -.035))):
            bm = bmesh.new()
            ellipsoid(bm, c + Vector((x, y, z)), (.037, .037, .034), None, 10, 8)
            finish(bm, "Bloom", ("scarf", "trim", "teeth")[k % 3], "Hand_R")
    else:
        patch(lambda v: (.80 + v * .285, .010 + .066 * v, 0), "teeth", .006, "Shirt")
        for s in (-1, 1):
            patch(lambda v, s=s: (.775 + v * .30, .012 + .020 * math.sin(math.pi * min(1, v * 1.02)), s * (.022 + .070 * v)),
                  "coat_dark", .012, "Lapel")
        bow(Vector((0, hit(t, 0, 1.06).y - .030, 1.085)), 1.15, "scarf", "Chest")
        for z in (.66, .745):
            bm = bmesh.new()
            ellipsoid(bm, (0, hit(t, 0, z).y - .003, z), (.019, .010, .019), None, 12, 8)
            finish(bm, "Button", "brass", "Hips")
        bm = bmesh.new()
        ellipsoid(bm, (.118, hit(t, .118, .955).y - .014, .955), (.026, .018, .026), None, 10, 8)
        finish(bm, "Boutonniere", "scarf", "Chest")


def mitten(s, tag):
    """Palm, one broad finger block and a thumb, welded into a single skin."""
    bm = bmesh.new()
    d = Vector((s * .70, -.03, -.71)).normalized()
    p = Vector((s * .548, -.015, .690))
    side = Vector((0, -1, 0))
    tube(bm, [p - d * .03, p + d * .02, p + d * .07, p + d * .130, p + d * .188, p + d * .222],
         [.060, .074, .092, .096, .080, .042], 18, .80, up=(1, 0, 0))
    t = p + d * .045 + side * .045
    tube(bm, [t, t + side * .046 + d * .020, t + side * .072 + d * .058, t + side * .076 + d * .088],
         [.044, .045, .041, .024], 12)
    bm = fuse(bm, .0085, 5, 760)

    def weight(co):
        u = (co - p).dot(d)
        k = max(0, min(1, (u - .085) / .05))
        if (co - p).dot(side) > .078:
            k = 0
        return {"Hand" + tag: 1 - k, "Fingers" + tag: k}
    finish(bm, "Mitten" + tag, "mitt", weight)


def leg(s, tag):
    bm = bmesh.new()
    tube(bm, [(s * .09, 0, .64), (s * .105, 0, .56), (s * .112, -.010, .36), (s * .118, .006, .20),
              (s * .118, .01, .11)], [.095, .100, .083, .074, .070] if who == "courier" else [.095, .102, .092, .088, .092], 14)

    def weight(co):
        k = max(0, min(1, (.41 - co.z) / .10))
        return {"Thigh" + tag: 1 - k, "Shin" + tag: k}
    finish(subdivide(bm), "Trousers" + tag, "trousers", weight)
    # Chunky postal boot, toe turned out slightly.
    turn = Matrix.Rotation(s * .16, 3, "Z")
    o = Vector((s * .118, .01, 0))
    bm = bmesh.new()
    if who == "courier":
        tube(bm, [(0, .008, .11), (0, .008, .19), (0, .008, .262)], [.084, .088, .096], 18)
    ellipsoid(bm, (0, -.075, .078), (.092, .138, .083))
    ellipsoid(bm, (0, .028, .078), (.084, .086, .082))
    for v in bm.verts:
        v.co = turn @ v.co + o
        v.co.z = max(.018, v.co.z)
    bm = fuse(bm, .0105, 4, 640)
    finish(bm, "Boot" + tag, "boot", "Foot" + tag)
    bm = bmesh.new()
    rows = []
    for z, k in ((0, .93), (.006, 1.), (.036, 1.), (.046, .96)):
        rows.append(((0, -.045, z), .099 * k, .176 * k, (1, 0, 0), (0, 1, 0)))
    loft(bm, rows, 24, 2.5)
    for v in bm.verts:
        v.co = turn @ v.co + o
    finish(bm, "Sole" + tag, "sole", "Foot" + tag)
    if who != "courier":
        return
    bm = bmesh.new()
    tube(bm, [(0, .008, .232), (0, .008, .238), (0, .008, .262), (0, .008, .286), (0, .008, .292)],
         [.094, .106, .111, .107, .092], 20)
    for v in bm.verts:
        v.co = turn @ v.co + o
    finish(subdivide(bm), "BootTop" + tag, "trim", "Shin" + tag)


def scarf():
    """Two fat wraps and one tail thrown over the shoulder for follow-through."""
    for z, r, w, tilt, key in ((1.105, .158, .064, .10, "scarf_dark"), (1.172, .150, .066, -.09, "scarf")):
        bm = bmesh.new()
        ring = []
        n, m = 32, 12
        for i in range(n):
            a = math.tau * i / n
            fold = 1 + .045 * math.sin(5 * a + z * 40)
            c = Vector((math.sin(a) * r * 1.10, -math.cos(a) * r, z + tilt * r * math.sin(a) - .018 * math.cos(a)))
            out = Vector((math.sin(a), -math.cos(a), 0))
            ring.append([bm.verts.new(c + out * math.cos(b) * w * .92 * fold + Vector((0, 0, 1)) * math.sin(b) * w * fold)
                         for b in (math.tau * j / m for j in range(m))])
        for i in range(n):
            for j in range(m):
                bm.faces.new((ring[i][j], ring[(i + 1) % n][j], ring[(i + 1) % n][(j + 1) % m], ring[i][(j + 1) % m]))
        finish(bm, "Wrap", key, "Chest")
    path = [(-.07, .13, 1.17), (-.10, .185, 1.13), (-.125, .24, 1.03), (-.135, .272, .92), (-.14, .292, .82), (-.14, .30, .775)]
    bm = bmesh.new()
    tube(bm, path, [.05, .066, .078, .088, .098, .094], 14, .34, up=(0, 1, 0), power=2.6)

    def weight(co):
        k = max(0, min(1, (1.03 - co.z) / .10))
        j = max(0, min(1, (1.17 - co.z) / .07))
        return {"Chest": 1 - j, "Scarf1": j * (1 - k), "Scarf2": j * k}
    finish(subdivide(bm), "Tail", lambda c: "trim" if .80 < c.z < .85 else "scarf", weight)


def satchel():
    """Fat letter bag on the hip with a flap, one brass clasp and a letter."""
    turn = Matrix.Rotation(-.24, 3, "Y") @ Matrix.Rotation(math.pi / 2, 3, "Z")
    o = Vector((.385, .0, .585))

    def put(bm):
        for v in bm.verts:
            v.co = turn @ v.co + o
        return bm

    def slab(rows, n=24, power=4.):
        return put(upright(rows, n, power))
    finish(slab([(-.115, .11, .035), (-.112, .135, .055), (-.06, .148, .064), (.05, .142, .058), (.085, .12, .04)]),
           "Bag", "bag", "Satchel")
    finish(slab([(-.025, .150, .070), (-.030, .154, .075), (.055, .150, .071), (.098, .135, .055), (.108, .11, .032)]),
           "Flap", "bag_dark", "Satchel")
    bm = bmesh.new()
    ellipsoid(bm, (0, -.074, -.018), (.026, .012, .026), seg=14, rows=8)
    finish(put(bm), "Clasp", "brass", "Satchel")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1, matrix=Matrix.Translation((-.03, .008, .115)) @ Matrix.Rotation(.12, 4, "Y") @ Matrix.Diagonal((.15, .012, .11, 1)))
    finish(put(bm), "Letter", "paper", "Satchel", smooth=False)
    # Strap follows the coat from the hip to the opposite shoulder.
    t = tree("Coat")
    bm = bmesh.new()
    rows = []
    n = 44
    for i in range(n):
        a = math.tau * i / n
        plane = Vector((math.cos(a) * .80, math.sin(a), math.cos(a) * -.72)).normalized()
        c = Vector((.035, 0, .865))
        p, normal, _, _ = t.ray_cast(c + plane * 1.2, -plane)
        while p is not None and p.z < .60:
            p = None
        rows.append((p, normal))
    good = [r for r in rows if r[0] is not None]
    pts = []
    for p, normal in good:
        out = Vector((p.x - .02, p.y, 0)).normalized().lerp(normal, .6).normalized()
        pts.append((p + out * .012, out))
    for _ in range(3):
        pts = [((pts[i - 1][0] + pts[i][0] * 2 + pts[(i + 1) % len(pts)][0]) / 4, pts[i][1]) for i in range(len(pts))]
    loops = []
    for i, (p, out) in enumerate(pts):
        d = (pts[(i + 1) % len(pts)][0] - pts[i - 1][0]).normalized()
        w = d.cross(out).normalized()
        loops.append([bm.verts.new(p + w * x * .024 + out * y) for x, y in ((-1, -.012), (-1, .010), (1, .010), (1, -.012))])
    for i in range(len(loops)):
        for j in range(4):
            bm.faces.new((loops[i - 1][j], loops[i][j], loops[i][(j + 1) % 4], loops[i - 1][(j + 1) % 4]))

    def weight(co):
        k = max(0, min(1, (co.z - .70) / .12))
        return {"Hips": 1 - k, "Chest": k}
    finish(bm, "Strap", "bag_dark", weight)


# ---------------------------------------------------------------- head
def tree(name):
    ob = next(o for o, _ in parts if o.name.startswith(name))
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    t = BVHTree.FromBMesh(bm)
    bm.free()
    return t


def hit(t, x, z):
    p, *_ = t.ray_cast(Vector((x, -2, z)), Vector((0, 1, 0)))
    if p is None:
        raise ValueError("face shape leaves the head at %.3f %.3f" % (x, z))
    return p


HEAD_Z = 1.425


def head():
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=36, v_segments=24, radius=1)
    for v in bm.verts:
        x, y, z = v.co
        # A broad, low bean: full cheeks, a flatter face and a small chin.
        wide = .318 + .034 * math.exp(-((z + .32) / .42) ** 2)
        v.co = (x * wide, y * (.278 if y < 0 else .285), HEAD_Z + z * (.275 if z > 0 else .252))
    finish(bm, "Skull", "skin", "Head")
    for s in (-1, 1):
        bm = bmesh.new()
        ellipsoid(bm, (s * .340, .03, 1.390), (.036, .044, .056), Matrix.Rotation(s * -.12, 3, "Y"), 16, 10)
        finish(bm, "Ear", "skin", "Head")
    bm = bmesh.new()
    t = tree("Skull")
    p = hit(t, 0, 1.385)
    ellipsoid(bm, (0, p.y - .010, 1.385), (.034, .030, .026), None, 16, 10)
    finish(bm, "Nose", "nose", "Head")
    {"courier": hair, "bride": bun, "gran": bun}.get(who, curls)()
    if who == "courier":
        cap()
    face(t)


def lock(bm, path, radii, flat=.6, up=(0, 1, 0)):
    tube(bm, path, radii, 12, flat, up)


def hair():
    """One mop with a swept fringe and two flicks. Few, thick, deliberate shapes."""
    bm = bmesh.new()
    ellipsoid(bm, (0, .035, 1.475), (.346, .290, .240), None, 28, 18)
    # carve the face opening
    for v in list(bm.verts):
        if v.co.y < -.05 and v.co.z < 1.50:
            v.co.y = -.05
    ellipsoid(bm, (0, .10, 1.36), (.300, .215, .180), None, 24, 14)
    for x, z, k in ((-.235, 1.562, .95), (-.125, 1.618, 1.25), (.025, 1.632, 1.15), (.19, 1.614, 1.)):
        ellipsoid(bm, (x, -.236 + abs(x) * .42, z), (.088 * k, .046, .058 * k), Matrix.Rotation(.42, 3, "Y"), 14, 10)
    for s in (-1, 1):  # side flicks in front of the ears
        lock(bm, [(s * .312, -.045, 1.52), (s * .338, -.052, 1.44), (s * .344, -.058, 1.375), (s * .350, -.066, 1.325), (s * .366, -.076, 1.290), (s * .378, -.082, 1.276)],
             [.058, .064, .060, .048, .032, .018], .85)
    for x, z, dx in ((-.2, 1.25, -.05), (-.07, 1.20, -.02), (.07, 1.20, .03), (.2, 1.25, .06)):
        lock(bm, [(x, .20, 1.36), (x * 1.08, .265, z + .03), (x * 1.1 + dx, .315, z + .01)], [.085, .070, .034], .8)
    finish(fuse(bm, .010, 6, 2800), "Hair", "hair", "Head")


def curls():
    """Short springy curls: a cloud of a few big balls, cropped at the sides."""
    bm = bmesh.new()
    ellipsoid(bm, (0, .045, 1.500), (.340, .285, .220), None, 24, 14)
    for v in list(bm.verts):
        if v.co.y < -.03 and v.co.z < 1.56:
            v.co.y = -.03
    for i in range(9):
        a = math.tau * i / 9
        ellipsoid(bm, (math.sin(a) * .235, .02 - math.cos(a) * .200, 1.655 + .018 * math.cos(2 * a)), (.110, .105, .095), None, 14, 10)
    for x, y, z in ((0, -.04, 1.745), (.12, .08, 1.735), (-.12, .08, 1.735), (0, .17, 1.70)):
        ellipsoid(bm, (x, y, z), (.115, .11, .085), None, 14, 10)
    finish(fuse(bm, .011, 5, 2200), "Hair", "hair", "Head")


def bun():
    """A swept fringe, a high bun, a flower crown and one sheet of veil."""
    bm = bmesh.new()
    ellipsoid(bm, (0, .040, 1.490), (.346, .290, .232), None, 28, 18)
    for v in list(bm.verts):
        if v.co.y < -.05 and v.co.z < 1.52:
            v.co.y = -.05
    lock(bm, [(.10, -.225, 1.685), (-.04, -.255, 1.655), (-.19, -.212, 1.600), (-.300, -.110, 1.515)], [.060, .078, .072, .040], .75)
    lock(bm, [(.08, -.225, 1.690), (.19, -.205, 1.635), (.292, -.115, 1.550)], [.055, .066, .042], .75)
    for s in (-1, 1):
        lock(bm, [(s * .318, -.035, 1.50), (s * .338, -.050, 1.42), (s * .336, -.062, 1.35), (s * .322, -.075, 1.300)], [.050, .046, .036, .016], .85)
    ellipsoid(bm, (0, .115, 1.765), (.150, .145, .125), None, 18, 12)
    finish(fuse(bm, .011, 5, 2600), "Hair", "hair", "Head")
    if who == "gran":
        return
    for i in range(9):
        a = (i / 8 - .5) * 2.7
        bm = bmesh.new()
        ellipsoid(bm, (math.sin(a) * .285, .04 - math.cos(a) * .272, 1.728 - .012 * math.cos(a)), (.046, .046, .042), None, 10, 8)
        finish(bm, "Crown", ("scarf", "teeth", "trim")[i % 3], "Head")
    bm = bmesh.new()
    n, m = 16, 10
    rows = []
    for j in range(m + 1):
        k = j / m
        row = []
        for i in range(n + 1):
            a = (i / n - .5) * (2.5 - .5 * k)
            r_ = .235 + .165 * k + .018 * math.sin(a * 9) * k
            row.append((math.sin(a) * r_ * 1.1, .10 + math.cos(a) * r_ * (.80 + .15 * k), 1.735 - .80 * k))
        rows.append(row)
    front = [[bm.verts.new(p) for p in row] for row in rows]
    for a, b in zip(front, front[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    bmesh.ops.solidify(bm, geom=list(bm.faces), thickness=.010)

    def weight(co):
        k = max(0, min(1, (1.45 - co.z) / .28))
        j = max(0, min(1, (1.17 - co.z) / .2))
        return {"Head": 1 - k, "Scarf1": k * (1 - j), "Scarf2": k * j}
    finish(bm, "Veil", "teeth", weight)


def cap():
    """Oversized slouched postal cap. The crown leans back on its own bone."""
    lean = Matrix.Rotation(-.24, 3, "X") @ Matrix.Rotation(-.10, 3, "Y")
    o = Vector((0, .022, 1.640))

    def put(bm):
        for v in bm.verts:
            v.co = lean @ v.co + o
        return bm
    bm = upright([(-.030, .312, .272), (-.036, .334, .294), (.0, .342, .302), (.040, .338, .298), (.050, .31, .27)], 20)
    finish(put(subdivide(bm)), "Band", "cap_dark", "Head")
    # crown balloons over the band
    bm = upright([(.03, .315, .275), (.045, .345, .305, .005, .005), (.066, .378, .340, .012, .013), (.092, .405, .368, .022, .025),
                  (.122, .417, .382, .035, .039), (.152, .412, .380, .050, .055), (.180, .390, .362, .063, .070), (.206, .346, .324, .076, .083),
                  (.228, .284, .268, .085, .092), (.246, .205, .195, .093, .100), (.255, .125, .12, .097, .103), (.258, .06, .06, .098, .104)], 48)
    for v in bm.verts:  # eight soft panels
        c = Vector((.35, .38)) * max(0, v.co.z - .03)
        a = math.atan2(v.co.y - c.y, v.co.x - c.x)
        k = 1 - .034 * abs(math.cos(4 * a)) ** 6
        v.co.x = c.x + (v.co.x - c.x) * k
        v.co.y = c.y + (v.co.y - c.y) * k
    crown = put(bm)

    def weight(co):
        k = max(0, min(1, ((lean.transposed() @ (co - o)).z - .05) / .10))
        return {"Head": 1 - k * .8, "Cap": k * .8}
    finish(crown, "Crown", "cap", weight)
    bm = bmesh.new()
    ellipsoid(bm, (.098, .104, .262), (.040, .040, .026), None, 14, 8)
    finish(put(bm), "Pip", "brass", "Cap")
    # brim: a thick curved bill
    bm = bmesh.new()
    n, m = 22, 6
    top, low = [], []
    for i in range(n + 1):
        a = (i / n - .5) * 2.25
        rt, rl = [], []
        for j in range(m + 1):
            k = j / m
            reach = .30 + k * .165 * math.cos(a * .80) ** .8
            x, y = math.sin(a) * (.335 + .030 * k), -math.cos(a) * reach + .012
            z = -.012 - .018 * k * k - .055 * (x / .33) ** 2 * k
            th = .013 * math.sqrt(max(.02, 1 - k ** 6))
            rt.append(bm.verts.new((x, y, z + th)))
            rl.append(bm.verts.new((x, y, z - th)))
        top.append(rt)
        low.append(rl)
    for i in range(n):
        for j in range(m):
            bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
            bm.faces.new((low[i][j], low[i][j + 1], low[i + 1][j + 1], low[i + 1][j]))
        bm.faces.new((top[i][m], top[i + 1][m], low[i + 1][m], low[i][m]))
        bm.faces.new((top[i][0], low[i][0], low[i + 1][0], top[i + 1][0]))
    for i in (0, n):
        for j in range(m):
            bm.faces.new((top[i][j], top[i][j + 1], low[i][j + 1], low[i][j]))
    finish(put(bm), "Brim", "cap_dark", "Head")
    # Bluebell badge: one bold shape instead of a wing-and-envelope crest.
    bm = bmesh.new()
    prof = [(.052, .008), (.046, .020), (.030, .028), (.024, .046), (.012, .062), (.001, .068)]
    loft(bm, [((0, 0, h), r, r * .55, (1, 0, 0), (0, 1, 0)) for r, h in prof], 18)
    ellipsoid(bm, (0, -.004, -.002), (.015, .015, .015), None, 12, 8)
    for v in bm.verts:
        v.co = Vector((v.co.x * 1.35, v.co.y - .312, v.co.z * 1.35 + .018))
    finish(put(bm), "Badge", "brass", "Head")


# ---------------------------------------------------------------- face
# Every feature is a flat drawing in face space (x, z), projected on the skull.
# A pose is the same grid of points in a new place, so it becomes a shape key.
FACES = ("Blink", "Happy", "Wide", "Worry", "Cheer", "Gasp", "Grit", "Wink")
EYE_X, EYE_Z = .134, 1.440


def drawn(t, name, rows, columns, plot, colour, lift, poses):
    """plot(pose, u, v) -> (x, z), u and v in 0..1."""
    def at(pose):
        out = []
        for i in range(rows + 1):
            for j in range(columns + 1):
                u, v = j / columns, i / rows
                x, z = plot(pose, u, v)
                p = hit(t, x, z)
                edge = min(u, 1 - u, v, 1 - v)
                out.append(Vector((p.x, p.y - lift - .004 * min(1, edge * 5), p.z)))
        return out
    bm = bmesh.new()
    vs = [bm.verts.new(c) for c in at("Basis")]
    w = columns + 1
    for i in range(rows):
        for j in range(columns):
            bm.faces.new((vs[i * w + j], vs[i * w + j + 1], vs[(i + 1) * w + j + 1], vs[(i + 1) * w + j]))
    ob = finish(bm, name, colour, "Head")
    # recalc on an open patch can choose either side; it must face out (-Y)
    if sum(p.normal.y for p in ob.data.polygons) > 0:
        ob.data.flip_normals()
    ob.shape_key_add(name="Basis")
    for pose in poses:
        key = ob.shape_key_add(name=pose)
        for p, c in zip(key.data, at(pose)):
            p.co = c
    return ob


def disc(u, v):
    """Map the unit square to the unit disc with even cells."""
    a, b = u * 2 - 1, v * 2 - 1
    return a * math.sqrt(1 - b * b / 2), b * math.sqrt(1 - a * a / 2)


def face(t):
    for s in (-1, 1):
        def eye(pose, u, v, s=s):
            a, b = disc(u, v)
            w, h, arc, dz = .041, .062, 0, 0
            if pose == "Blink" or pose == "Wink" and s < 0:
                w, h, arc, dz = .047, .0065, -.016, -.012
            elif pose in ("Happy", "Cheer"):
                w, h, arc = .049, .0085, .030
            elif pose in ("Wide", "Gasp"):
                w, h = .046, .074
            elif pose == "Grit":
                w, h, arc, dz = .044, .015, -.006, -.004
            return s * EYE_X + a * w, EYE_Z + dz + b * h + arc * (1 - 1.6 * a * a)

        def glint(pose, u, v, s=s):
            a, b = disc(u, v)
            r = .0140
            x, z = s * EYE_X - .012, EYE_Z + .024
            if pose in ("Blink", "Happy", "Cheer", "Grit") or pose == "Wink" and s < 0:
                r = .0002
                z = EYE_Z + (.025 if pose in ("Happy", "Cheer") else -.013)
            elif pose in ("Wide", "Gasp"):
                r = .0115
                z += .010
            return x + a * r, z + b * r

        def brow(pose, u, v, s=s):
            a, b = u * 2 - 1, v * 2 - 1
            z, tilt, arc = 1.535, .05, .010
            if pose in ("Wide", "Gasp"):
                z, arc = 1.550, .016
            elif pose == "Worry":
                z, tilt = 1.534, .40
            elif pose == "Grit":
                z, tilt = 1.516, -.34
            elif pose in ("Happy", "Cheer"):
                z, arc = 1.545, .018
            elif pose == "Blink":
                z = 1.530
            thick = .0150 * math.sqrt(max(0, 1 - abs(a) ** 3.2))
            # inner end rises when worried and drops when gritting
            return s * (.140 + a * .050), z - a * .044 * tilt + arc * (1 - a * a) + b * thick - .004

        def blush(pose, u, v, s=s):
            a, b = disc(u, v)
            up = .012 if pose in ("Happy", "Cheer") else 0
            return s * .214 + a * .040, 1.350 + up + b * .023
        drawn(t, "Eye", 10, 10, eye, "ink", .003, ("Blink", "Happy", "Wide", "Cheer", "Gasp", "Grit", "Wink"))
        drawn(t, "Glint", 4, 4, glint, "glint", .0085, ("Blink", "Happy", "Wide", "Cheer", "Gasp", "Grit", "Wink"))
        drawn(t, "Brow", 3, 10, brow, "hair" if who in ("groom", "guest") else "ink", .005, FACES[:7])
        drawn(t, "Blush", 5, 5, blush, "blush", .0015, ("Happy", "Cheer"))

    # half width, corner height, top arc, bottom depth
    lips = {"Basis": (.060, .010, -.012, .020), "Blink": None, "Happy": (.075, .014, -.012, .032),
            "Worry": (.043, -.012, .012, -.004), "Cheer": (.088, .018, -.010, .072),
            "Gasp": (.033, 0, .026, .036), "Wide": (.027, 0, .015, .020), "Grit": (.066, .003, .012, .017)}

    def curve(pose, a):
        w, c, top, low = lips[pose]
        k = 1 - a * a
        round_ = math.sqrt(max(0, k)) if pose in ("Gasp", "Wide", "Grit") else k ** .8 if k > 0 else 0
        upper = 1.312 + c * a * a + top * round_
        lower = 1.312 + c * a * a - low * round_
        if upper - lower < .009:
            mid = (upper + lower) / 2
            upper, lower = mid + .0045 * math.sqrt(max(0, k)), mid - .0045 * math.sqrt(max(0, k))
        return a * w, upper, lower

    def mouth(pose, u, v):
        x, hi, lo = curve(pose, u * 2 - 1)
        return x, lo + (hi - lo) * v

    def teeth(pose, u, v):
        x, hi, lo = curve(pose, (u * 2 - 1) * .86)
        part = {"Cheer": .27, "Happy": .30, "Grit": .97, "Basis": .0}.get(pose, 0)
        return x, hi - (hi - lo) * (.02 + part * (1 - v))

    def tongue(pose, u, v):
        a, b = disc(u, v)
        w, c, top, low = lips[pose]
        r = {"Cheer": 1., "Gasp": .55, "Happy": .30}.get(pose, .01)
        return a * w * .46 * min(1, r + .2), 1.312 - low * .70 + b * .019 * r

    mouths = ("Happy", "Worry", "Cheer", "Gasp", "Wide", "Grit")
    drawn(t, "Mouth", 8, 18, mouth, "mouth", .002, mouths)
    drawn(t, "Teeth", 3, 14, teeth, "teeth", .0055, mouths)
    drawn(t, "Tongue", 5, 8, tongue, "tongue", .0045, mouths)


# ---------------------------------------------------------------- assembly
def skeleton():
    arm = bpy.data.armatures.new("Skeleton")
    ob = bpy.data.objects.new("Courier", arm)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (a, b, parent) in BONES.items():
        e = arm.edit_bones.new(name)
        e.head, e.tail = a, b
        if parent:
            e.parent = arm.edit_bones[parent]
        # roll: local X runs across the body for every limb, so +X rotation always pitches
        e.align_roll(Vector((0, -1, 0)))
        e.use_deform = name != "Root"
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob


def material():
    size = 4 * GRID
    img = bpy.data.images.new("courier_palette", size, size)
    px = [0.] * (size * size * 4)
    for y in range(size):
        for x in range(size):
            i = (GRID - 1 - y // 4) * GRID + x // 4
            h = (PALETTE | WHO[who])[NAMES[i]] if i < len(NAMES) else "FF00FF"
            px[(y * size + x) * 4:(y * size + x) * 4 + 4] = [int(h[k:k + 2], 16) / 255 for k in (0, 2, 4)] + [1]
    img.pixels = px
    img.pack()
    m = bpy.data.materials.new("Courier")
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    tex = m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Closest"
    m.node_tree.links.new(tex.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = .82
    return m


def segment(p, a, b):
    d = b - a
    k = max(0, min(1, (p - a).dot(d) / d.length_squared))
    return (p - a - d * k).length


def coat_weights(co):
    """Smooth, predictable weights for the coat: chest, sleeves and a hem that follows the legs."""
    w = {}
    tag = "_L" if co.x < 0 else "_R"
    ax = abs(co.x)
    # distance along the sleeve axis
    d = Vector((.74, 0, -.67))
    u = (Vector((ax, co.y, co.z)) - Vector((.165, 0, 1.055))).dot(d)
    trunk = .210 + max(0, .88 - co.z) * .28
    sleeve = max(0, min(1, (ax - .150) / .085)) if co.z > .98 else max(0, min(1, (ax - trunk - .004) / .035))
    sleeve = sleeve * sleeve * (3 - 2 * sleeve)
    if co.z < .60:
        sleeve = 0
    fore = max(0, min(1, (u - .225) / .115))
    fore = fore * fore * (3 - 2 * fore)
    w["Shoulder" + tag] = sleeve * (1 - fore)
    w["Elbow" + tag] = sleeve * fore
    rest = 1 - sleeve
    up = max(0, min(1, (co.z - .68) / .20))
    hem = max(0, min(1, (.66 - co.z) / .22)) * .55
    right = max(0, min(1, co.x / .22 + .5))
    w["Chest"] = rest * up
    w["Hips"] = rest * (1 - up) * (1 - hem)
    w["Thigh_L"] = rest * (1 - up) * hem * (1 - right)
    w["Thigh_R"] = rest * (1 - up) * hem * right
    return w


def assemble(rig, mat):
    for ob, bone in parts:
        rule = bone or coat_weights
        for v in ob.data.vertices:
            for name, k in ({rule: 1} if isinstance(rule, str) else rule(v.co)).items():
                if k > .001:
                    (ob.vertex_groups.get(name) or ob.vertex_groups.new(name=name)).add([v.index], k, "REPLACE")
        ob.data.materials.append(mat)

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
        ob.modifiers.new("Skeleton", "ARMATURE").object = rig
        return ob
    drawing = [o for o, _ in parts if o.data.shape_keys]
    solid = [o for o, _ in parts if not o.data.shape_keys]
    return join(solid, "Body"), join(drawing, "Face")


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    parts.clear()
    body()
    head()
    rig = skeleton()
    return (rig, *assemble(rig, material()))


def option(flag, default):
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    return args[args.index(flag) + 1] if flag in args else default


if __name__ == "__main__":
    who = next((a for a in sys.argv if a in WHO), "courier")
    rig, skin, features = build()
    for ob in (skin, features):
        ob.data.calc_loop_triangles()
        print("COURIER", ob.name, len(ob.data.loop_triangles), "triangles",
              [k.name for k in ob.data.shape_keys.key_blocks] if ob.data.shape_keys else "")
    glb = option("--glb", os.path.join(ROOT, "game/art/10_people/cast/%s.glb" % who))
    os.makedirs(os.path.dirname(glb), exist_ok=True)
    if who == "courier":  # the rest of the cast borrows these clips at run time
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        import courier_motion
        courier_motion.animate(rig)
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_animation_mode="ACTIONS",
                              export_morph_normal=False, export_yup=True,
                              export_animations=who == "courier", export_optimize_animation_size=True)
    blend = option("--blend", os.path.join(ROOT, "authoring/blends/10_people/cast_%s.blend" % who))
    bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
