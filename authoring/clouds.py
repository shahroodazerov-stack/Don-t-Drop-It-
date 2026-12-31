"""Model the clouds that hang over every district.

    blender -b --factory-startup -P authoring/clouds.py

Each cloud is a heap of balls melted into one skin, combed into tufts and flattened
underneath. A cloud is one unit wide. The red vertex colour is how much open sky a
point sees, so folds stay dark. play/clouds.gdshader does the lighting.
"""
import math
import os
import random

import bmesh
import bpy
from mathutils import Vector as V, noise
from mathutils.bvhtree import BVHTree

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# name: seed, balls, depth, height, triangles
KINDS = {
    "Heap": (4, 15, .62, .50, 760),
    "Tower": (11, 19, .70, .95, 860),
    "Loaf": (23, 13, .46, .26, 560),
    "Bank": (31, 95, .30, .46, 2300),
    "Range": (57, 80, .30, .34, 2000),
}


def heap(name, seed, balls, deep, tall, budget):
    r = random.Random(seed)
    bm = bmesh.new()
    for n in range(balls):
        t = n / balls
        if balls > 40:
            # A skyline of towers: many small balls, heaped on three or four peaks.
            x = r.uniform(-.5, .5)
            y = r.uniform(-.5, .5) * deep
            peak = (.42 + .58 * abs(math.sin(x * 7.3 + seed))) * (1 - (2 * x) ** 4)
            z = tall * peak * r.random() ** .7 * (1 - .8 * abs(y) / deep)
            size = r.uniform(.045, .085) * (1.15 - .5 * z / tall)
        else:
            # A broad low course first, then balls piled toward the middle.
            x = r.uniform(-.5, .5) * (1 - .75 * t) if n > 5 else -.4 + n * .16
            y = r.uniform(-.5, .5) * deep * (1 - .6 * t)
            size = (.17 - .05 * t) * r.uniform(.75, 1.25) * (1 - .9 * abs(x) ** 1.4)
            z = t * tall * .74 * (1 - 1.5 * x * x) * r.uniform(.6, 1.05)
        at = bmesh.ops.create_icosphere(bm, subdivisions=3, radius=size)["verts"]
        bmesh.ops.translate(bm, verts=at, vec=(x, y, z))
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    ob = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)

    def apply(kind, **values):
        m = ob.modifiers.new(kind, kind)
        for key, value in values.items():
            setattr(m, key, value)
        bpy.ops.object.modifier_apply(modifier=m.name)

    apply("REMESH", mode="VOXEL", voxel_size=.013)
    apply("SMOOTH", factor=.5, iterations=5)
    for v in ob.data.vertices:
        p = v.co
        # Tufts: round lumps with sharp folds between them.
        d = noise.voronoi(p * 8.5 + V((seed, 0, 0)))[0][0]
        fine = noise.voronoi(p * 19 + V((0, seed, 0)))[0][0]
        v.co = p + v.normal * ((.018 if balls > 40 else .040) * (.45 - d) + .014 * (.45 - fine))
    floor = -.05
    for v in ob.data.vertices:
        if v.co.z < floor:
            v.co.z = floor + (v.co.z - floor) * .22
    apply("SMOOTH", factor=.4, iterations=2)
    apply("DECIMATE", ratio=budget / sum(len(p.vertices) - 2 for p in ob.data.polygons))
    apply("TRIANGULATE")
    mesh = ob.data
    for p in mesh.polygons:
        p.use_smooth = True
    # Open sky, counted with rays.
    tree = BVHTree.FromPolygons([v.co for v in mesh.vertices], [p.vertices for p in mesh.polygons])
    rays = []
    for n in range(72):
        z = 1 - (n + .5) / 36
        a = n * math.pi * (3 - math.sqrt(5))
        s = math.sqrt(1 - z * z)
        rays.append(V((s * math.cos(a), s * math.sin(a), z)))
    paint = mesh.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
    for v in mesh.vertices:
        seen = total = 0
        for ray in rays:
            facing = ray.dot(v.normal)
            if facing <= .05:
                continue
            total += facing
            if tree.ray_cast(v.co + v.normal * .006, ray, .4)[0] is None:
                seen += facing
        paint.data[v.index].color = (seen / total, 0, 0, 1)
    print(name, len(mesh.polygons), [round(x, 2) for x in ob.dimensions])
    ob.select_set(False)
    return ob


bpy.ops.wm.read_factory_settings(use_empty=True)
for name, spec in KINDS.items():
    heap(name, *spec)
out = os.path.join(ROOT, "game/scenery/clouds.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_animations=False,
                          export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_texcoords=False)
