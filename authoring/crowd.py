"""Give the fifty residents the cast's skeleton, so they can play every shared clip.

    blender -b --factory-startup -P authoring/crowd.py -- [id ...] [--size triangles]

The library keeps its articulated residents, about fifty meshes each. This folds one
into a single skinned mesh with one material: every part is turned about its own joint
until the limb lies along the matching bone of puppets.BONES, so the result stands in
the cast's rest pose with the cast's proportions. Held tools stay behind.
"""
import glob
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector as V
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import puppets

SKIP = {1065, 1075, 1076}  # the courier and the couple are already in the cast
DROP = ("Tool_", "Tray", "Cascade", "Ball", "Snare", "Post", "Veil", "Pennant", "Catch")
NEXT = {"Shoulder": "Elbow", "Elbow": "Hand", "Hand": "Fingers", "Thigh": "Shin", "Shin": "Foot"}


def fit(at):
    """{bone: matrix from the resident's modelled pose to the rig's rest pose}"""
    rig = {n: V(b[0]) for n, b in puppets.BONES.items()}
    out = {}
    h = at["Hips"]
    lower = rig["Hips"].z / h.z
    # Hems and coats hang from the hip and shorten with the legs. See warp().
    out["Hips"] = Matrix.Translation(rig["Hips"] - h)
    out["Chest"] = Matrix.Translation(rig["Chest"] - at["Chest"])
    out["Head"] = Matrix.Translation(rig["Head"] - at["Head"] + V((0, 0, .02)))
    for tag in ("_L", "_R"):
        turn = Matrix.Identity(3)
        for part in ("Shoulder", "Elbow", "Hand"):
            a, b = at[part + tag], at[NEXT[part] + tag]
            c, d = rig[part + tag], rig[NEXT[part] + tag]
            way = turn @ (b - a)
            turn = way.rotation_difference(d - c).to_matrix() @ turn
            # match the length along the bone, keep the thickness
            along = (d - c).normalized()
            k = (d - c).length / (b - a).length if part != "Hand" else 1.
            stretch = Matrix.Scale(k, 3, along)
            out[part + tag] = Matrix.Translation(c) @ (stretch @ turn).to_4x4() @ Matrix.Translation(-a)
        for part in ("Thigh", "Shin"):
            a, b = at[part + tag], at[NEXT[part] + tag]
            c, d = rig[part + tag], rig[NEXT[part] + tag]
            turn = (b - a).rotation_difference(d - c).to_matrix()
            stretch = Matrix.Scale((d - c).length / (b - a).length, 3, (d - c).normalized())
            out[part + tag] = Matrix.Translation(c) @ (stretch @ turn).to_4x4() @ Matrix.Translation(-a)
        a, c = at["Foot" + tag], rig["Foot" + tag]
        out["Foot" + tag] = Matrix.Translation(c) @ Matrix.Diagonal((1, 1, c.z / a.z, 1)) @ Matrix.Translation(-a)
    return out, lower


def srgb(c):
    return np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-6) ** (1 / 2.4) - .055)


def ink(me):
    """The paint before thinning: a tree to search and one colour per triangle."""
    me.calc_loop_triangles()
    paint = np.empty(len(me.loops) * 4)
    me.color_attributes["Paint"].data.foreach_get("color_srgb", paint)
    paint = paint.reshape(-1, 4)
    loops = np.empty(len(me.loop_triangles) * 3, int)
    me.loop_triangles.foreach_get("loops", loops)
    tree = BVHTree.FromPolygons([v.co for v in me.vertices], [t.vertices for t in me.loop_triangles])
    return tree, paint[loops].reshape(-1, 3, 4).mean(1)


def repaint(me, tree, colour):
    """Thinning smears paint across edges. Look every corner up again, a little inside
    its own face, and let the corners of one vertex share a colour when they nearly agree."""
    out = np.ones((len(me.loops), 4))
    seen = {}
    for face in me.polygons:
        for loop in face.loop_indices:
            v = me.loops[loop].vertex_index
            c = colour[tree.find_nearest(me.vertices[v].co.lerp(face.center, .2))[2]]
            for known in seen.setdefault(v, []):
                if abs(known - c).max() < .09:
                    c = known
                    break
            else:
                seen[v].append(c)
            out[loop] = c
    me.color_attributes["Paint"].data.foreach_set("color_srgb", out.ravel())


def fold(number, budget):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    source = glob.glob(os.path.join(ROOT, "game/art/10_people/*/%d_*.glb" % number))[0]
    bpy.ops.import_scene.gltf(filepath=source)
    parts = [o for o in bpy.data.objects if o.type == "MESH"]
    for ob in parts:  # visors and lenses would turn into solid paint
        glass = {i for i, slot in enumerate(ob.material_slots) if "Clear" in slot.material.name}
        if glass:
            bm = bmesh.new()
            bm.from_mesh(ob.data)
            bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index in glass], context="FACES")
            bm.to_mesh(ob.data)
    at = {o.name: o.matrix_world.translation.copy() for o in parts}
    moves, lower = fit(at)
    hips = at["Hips"].z
    rig = puppets.skeleton()
    keep = []
    hosts = {}
    for ob in parts:
        host = ob
        while host.name not in moves:
            host = host.parent
        hosts[ob] = host.name
    for ob, bone in hosts.items():
        if ob.name.startswith(DROP):
            continue
        m = np.array(moves[bone])
        if bone.startswith("Hand") and ob.name.startswith("Fingers"):
            bone = bone.replace("Hand", "Fingers")
        me = ob.data
        n = len(me.vertices)
        co = np.empty(n * 3)
        me.vertices.foreach_get("co", co)
        world = np.array(ob.matrix_world)
        co = co.reshape(-1, 3) @ world[:3, :3].T + world[:3, 3]
        if bone == "Hips":
            low = co[:, 2] < hips
            co[low, 2] = hips - (hips - co[low, 2]) * lower
        co = co @ m[:3, :3].T + m[:3, 3]
        me.vertices.foreach_set("co", co.ravel())
        per = np.empty(len(me.loops) * 4)
        me.color_attributes["Color"].data.foreach_get("color", per)
        per = per.reshape(-1, 4)
        paint = me.color_attributes.new("Paint", "BYTE_COLOR", "CORNER")
        per[:, :3] = srgb(np.clip(per[:, :3], 0, 1))  # the game multiplies these straight into sRGB
        per[:, 3] = 1
        paint.data.foreach_set("color", per.ravel())
        me.color_attributes.remove(me.color_attributes["Color"])
        me.color_attributes.active_color = me.color_attributes["Paint"]
        me.color_attributes.render_color_index = me.color_attributes.active_color_index
        while me.uv_layers:
            me.uv_layers.remove(me.uv_layers[0])
        ob.vertex_groups.clear()
        ob.vertex_groups.new(name=bone).add(range(n), 1, "REPLACE")
        ob.parent = None
        ob.matrix_world = Matrix.Identity(4)
        keep.append(ob)
    for ob in list(bpy.data.objects):
        if ob not in keep and ob != rig:
            bpy.data.objects.remove(ob)
    bpy.ops.object.select_all(action="DESELECT")
    for ob in keep:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = keep[0]
    bpy.ops.object.join()
    body = bpy.context.view_layer.objects.active
    body.name = body.data.name = "Body"
    paint = bpy.data.materials.new("DDI Resident")
    paint.use_nodes = True
    tree = paint.node_tree
    tint = tree.nodes.new("ShaderNodeVertexColor")
    tint.layer_name = "Paint"
    tree.links.new(tint.outputs[0], tree.nodes["Principled BSDF"].inputs["Base Color"])
    tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .85
    body.data.materials.clear()
    body.data.materials.append(paint)
    body.data.calc_loop_triangles()
    was = len(body.data.loop_triangles)
    model, colour = ink(body.data)
    thin = body.modifiers.new("Thin", "DECIMATE")
    thin.ratio = min(1, budget / was)
    bpy.ops.object.modifier_apply(modifier="Thin")
    repaint(body.data, model, colour)
    body.parent = rig
    body.modifiers.new("Skeleton", "ARMATURE").object = rig
    out = os.path.join(ROOT, "game/art/10_people/crowd/%d.glb" % number)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_animations=False,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_texcoords=False)
    top = max(v.co.z for v in body.data.vertices)
    low = min(v.co.z for v in body.data.vertices)
    print("CROWD", number, was, "to", budget, "triangles", os.path.getsize(out) // 1024, "KB height %.2f base %.3f" % (top, low))


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    budget = int(args[args.index("--size") + 1]) if "--size" in args else 6000
    wanted = [int(a) for a in args if a.isdigit() and int(a) >= 1000 and int(a) < 1200] or [n for n in range(1066, 1115) if n not in SKIP]
    for number in wanted:
        fold(number, budget)
