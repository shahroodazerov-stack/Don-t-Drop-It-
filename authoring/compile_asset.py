"""Assemble Blender collections, then write a compact glTF 2.0 view of the evaluated mesh.
We keep material groups small by using vertex paint. A separate primitive is only
needed for a change of surface properties, not every paint swatch on a truck.
"""

import json, struct, math, hashlib
from collections import Counter
from pathlib import Path
import bpy
from mathutils import Vector as V
import numpy as np
from finish import paint
from economy import exterior
from layers import separate
import askew
import paintshop, clay as source

# Surface name, roughness, metallic, opacity.
SURFACES = {
    "I": ("Screen print", 0.52, 0.055, 1),
    "C": ("Gouache", 0.65, 0, 1),
    "R": ("Soft rubber", 0.88, 0, 1),
    "M": ("Satin metal", 0.34, 0.58, 1),
    "L": ("Warm lamp", 0.32, 0.05, 1),
    "a": ("Undercoat", 0.957, 0.0, 1),
    "O": ("Cut straw", 0.953, 0.0, 1),
    "K": ("Riven bark", 0.866, 0.0, 1),
    "U": ("Canopy", 0.935, 0.0, 1),
    "Q": ("Mineral", 0.876, 0.0, 1),
    "N": ("Rolled aggregate", 0.89, 0.0, 1),
    "S": ("Earth", 0.96, 0.0, 1),
    "G": ("Clear glazing", 0.1, 0.02, 0.20),
    "W": ("Water", 0.21, 0.02, 0.58),
    "T": ("Thin glass", 0.16, 0.01, 0.065),
    "P": ("Enamel", 0.455, 0.14, 1),
    "B": ("Floorboards", 0.77, 0.0, 1),
    "F": ("Duck canvas", 0.91, 0.0, 1),
    "J": ("Glaze", 0.23, 0.0, 1),
    "H": ("Polished silver", 0.103, 0.818, 1),
    "E": ("Hot clinker", 0.71, 0, 1),
    "A": ("Phosphor", 0.228, 0, 1),
    "D": ("Discharge", 0.204, 0, 1),
    "X": ("Signal red", 0.264, 0, 1),
    "Y": ("Signal amber", 0.267, 0, 1),
    "Z": ("Signal green", 0.278, 0, 1),
    "V": ("Violet", 0.243, 0, 1),
    # Handmade stuffs. The game lays the texture on by name, see inspection/handmade.gd.
    "w": ("Wool", 1.0, 0, 1),
    "f": ("Felt", 1.0, 0, 1),
    "k": ("Knit", 1.0, 0, 1),
    "c": ("Card", 0.9, 0, 1),
    "b": ("Sacking", 1.0, 0, 1),
}
# glTF adds linear light independent of the vertex paint.
RADIANCE = {
    "E": [0.79, 0.077, 0.006],
    "A": [0.108, 0.495, 0.009],
    "D": [0.01, 0.48, 0.892],
    "X": [0.949, 0.012, 0.011],
    "Y": [0.872, 0.357, 0.008],
    "Z": [0.006, 0.821, 0.287],
    "V": [0.425, 0.061, 0.751],
}


def material(key):
    name, rough, met, opacity = SURFACES[key]
    name = "DDI • " + name
    if key in "PI":
        name += " %04d" % source.model.seed
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m["surface"] = key
    m.use_nodes = True
    nt = m.node_tree
    bs = nt.nodes.get("Principled BSDF")
    col = nt.nodes.new("ShaderNodeVertexColor")
    col.layer_name = "Pigment"
    col.location = (-490, 180)
    nt.links.new(col.outputs[0], bs.inputs["Base Color"])
    if key in paintshop.TEXTURED:
        paintshop.install(nt, col, bs, key, source.model.seed)
    bs.inputs["Metallic"].default_value = met
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Alpha"].default_value = opacity
    m.use_backface_culling = True
    if key == "L":
        nt.links.new(col.outputs[0], bs.inputs["Emission Color"])
        bs.inputs["Emission Strength"].default_value = 0.65
    if key in RADIANCE:
        bs.inputs["Emission Color"].default_value = (*RADIANCE[key], 1.0)
        bs.inputs["Emission Strength"].default_value = 1
    if opacity < 1:
        m.surface_render_method = "BLENDED"
        m.show_transparent_back = False
    return m


def meshes(piece, prefix, stage):
    if not piece.v:
        return None
    v = np.asarray(piece.v, dtype=np.float32) - np.asarray(piece.pos, dtype=np.float32)
    if not np.isfinite(v).all():
        raise ValueError("Nonfinite " + prefix)
    m = bpy.data.meshes.new(prefix)
    m.from_pydata(v.tolist(), [], piece.f, shade_flat=False)
    m.update()
    if m.validate(verbose=True):
        raise ValueError("Invalid mesh in " + prefix)
    keys = sorted(set(piece.m))
    for key in keys:
        m.materials.append(material(key))
    material_indices = np.array([keys.index(key) for key in piece.m], np.int32)
    m.polygons.foreach_set("material_index", material_indices)
    tint = m.color_attributes.new("Pigment", "BYTE_COLOR", "POINT")
    # Slight contact tint on lower vertices, avoiding baked directional highlights.
    rgba = np.ones((len(v), 4), np.float32)
    rgba[:, :3] = np.asarray(piece.c, np.float32)

    coords = np.empty_like(v)
    m.vertex_normals.foreach_get("vector", coords.ravel())
    if any(n is not None for n in piece.n):
        for i, n in enumerate(piece.n):
            if n is not None:
                coords[i] = n
        m.normals_split_custom_set_from_vertices(coords.tolist())
    if stage >= 3:
        paint(m, v, coords, rgba, keys, material_indices, stage=stage)
    tint.data.foreach_set("color_srgb", rgba.ravel())
    if any(k in paintshop.TEXTURED for k in keys):
        uvs = paintshop.project(piece, source.model.seed)
        uv = m.uv_layers.new(name="Paint")
        refs = np.empty(len(m.loops), np.int32)
        m.loops.foreach_get("vertex_index", refs)
        uv.data.foreach_set("uv", uvs[refs].ravel())
    m.update()
    return m


def assemble(model, slug, family):
    data = [v.z for part in model.parts.values() for v in part.v]
    ground = model.info.pop("ground", min(data))
    collection = bpy.data.collections.new(slug)
    bpy.context.scene.collection.children.link(collection)
    root = bpy.data.objects.new(slug, None)
    collection.objects.link(root)
    root.empty_display_type = "PLAIN_AXES"
    root.empty_display_size = 0.12
    root["family"] = family
    root["asset_id"] = slug[:4]
    root["asset_key"] = slug[5:]
    out = [root]
    nodes = {None: root}
    for p in model.parts.values():
        if p.name == "Hull" and not p.v:
            continue
        name = slug[:4] + "_" + p.name
        data = meshes(p, name, model.stage)
        ob = bpy.data.objects.new(name, data)
        if not data:
            ob.empty_display_type = "ARROWS"
            ob.empty_display_size = 0.08
        collection.objects.link(ob)
        ob.parent = nodes[p.parent]
        ob.location = p.pos - (
            model.parts[p.parent].pos if p.parent else V((0, 0, ground))
        )
        nodes[p.name] = ob
        out.append(ob)
    bpy.context.view_layer.update()
    return out


def y_up(arr):
    ret = arr[:, [0, 2, 1]].copy(order="C")
    ret[:, 2] *= -1
    return ret


def xyz(a):
    return [round(float(x), 6) for x in (a.x, a.z, -a.y)]


def write_glb(out, model, path):
    data = bytearray()
    materials = []
    meshes = []
    nodes = []
    access = []
    views = []
    surfaces = []
    d = {
        "asset": {
            "version": "2.0",
            "generator": "Buttercup Valley • Blender " + bpy.app.version_string,
        },
        "scene": 0,
        "scenes": [{"name": out[0].name, "nodes": [0]}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials,
        "accessors": access,
        "bufferViews": views,
    }

    def attr(array, kind, typ=5126, bounds=False, norm=False):
        while len(data) % 4:
            data.append(0)
        views.append(
            {
                "buffer": 0,
                "byteOffset": len(data),
                "byteLength": array.nbytes,
                "target": 34963 if kind == "SCALAR" else 34962,
            }
        )
        data.extend(array.tobytes())
        item = {
            "bufferView": len(views) - 1,
            "componentType": typ,
            "count": len(array),
            "type": kind,
        }
        if bounds:
            item.update(min=array.min(axis=0).tolist(), max=array.max(axis=0).tolist())
        if norm:
            item["normalized"] = True
        access.append(item)
        return len(access) - 1

    def shader(key):
        if key not in surfaces:
            n, r, m, a = SURFACES[key]
            pbr = {
                "baseColorFactor": [1, 1, 1, a],
                "metallicFactor": m,
                "roughnessFactor": r,
            }
            mat = {"name": "DDI " + n, "pbrMetallicRoughness": pbr}
            if key in paintshop.TEXTURED:
                tile = paintshop.map_png(key, model.seed)
                while len(data) % 4:
                    data.append(0)
                idx = len(d.setdefault("images", []))
                uvname = paintshop.map_name(key, model.seed)
                d["images"].append(
                    {"name": uvname, "mimeType": "image/png", "bufferView": len(views)}
                )
                views.append(
                    {"buffer": 0, "byteOffset": len(data), "byteLength": len(tile)}
                )
                data.extend(tile)
                d.setdefault("textures", []).append({"name": uvname, "source": idx})
                pbr["baseColorTexture"] = {"index": idx}

            if a < 1:
                mat["alphaMode"] = "BLEND"
            if key == "L":
                mat["emissiveFactor"] = [0.38, 0.25, 0.08]
            if key in RADIANCE:
                mat["emissiveFactor"] = RADIANCE[key]
            materials.append(mat)
            surfaces.append(key)
        return surfaces.index(key)

    def arr(seq, prop, width, dtype=np.float32):
        f = np.empty((len(seq), width), dtype)
        seq.foreach_get(prop, f.ravel())
        return f

    points = []
    hashes = []
    count = 0
    draws = 0
    culled = 0
    surface_delta = 0
    anchors = {}
    pivots = {}
    warp = None
    if model.seed in askew.CROOKED and model.stage >= 4:
        corners = np.concatenate(
            [
                y_up(arr(ob.data.vertices, "co", 3)) + xyz(ob.matrix_world.translation)
                for ob in out
                if ob.type == "MESH"
            ]
        )
        warp = askew.Askew(
            model.seed,
            corners.min(axis=0),
            corners.max(axis=0),
            model.info.get("passages", {}),
        )

    nose = getattr(model, "face", None) if model.stage >= 4 else None
    if nose:
        warp = askew.Cab(**nose)

    def bends(name):
        # Wheels, doors and equipment keep their joints when a cab is reshaped.
        return warp and (not nose or name == "Hull" or name.startswith("Mount_"))

    def home(ob):
        at = xyz(ob.matrix_world.translation)
        if bends(ob.name[5:]):
            at = [round(float(x), 6) for x in warp(np.array([at]))[0]]
        return at

    for i, ob in enumerate(out):
        name = ob.name[5:] if i else ob.name
        node = {"name": name}
        nodes.append(node)
        if i:
            node["translation"] = xyz(ob.location)
            if warp and not nose or bends(name):
                node["translation"] = [
                    round(a - b, 6) for a, b in zip(home(ob), home(ob.parent))
                ]
            nodes[out.index(ob.parent)].setdefault("children", []).append(i)
            if name.startswith("Mount_"):
                anchors[name[6:]] = home(ob)
            elif name != "Hull":
                pivots[name] = home(ob)
        else:
            node["extras"] = {k: ob[k] for k in ob.keys()}
        if ob.type != "MESH":
            continue
        mesh = ob.data
        mesh.calc_loop_triangles()
        pos = y_up(arr(mesh.vertices, "co", 3))
        pt = pos + np.array(xyz(ob.matrix_world.translation), np.float32)
        uvs = None
        idx = arr(mesh.loops, "vertex_index", 1, np.int32).ravel()
        normals = np.zeros_like(pos)
        normals[idx] = y_up(arr(mesh.corner_normals, "vector", 3))
        lengths = np.linalg.norm(normals, axis=1)
        if np.min(lengths) < 0.90:
            raise ValueError("bad normal " + ob.name)
        normals /= lengths[:, None]
        colors = arr(mesh.color_attributes["Pigment"].data, "color", 4)
        # glTF vertex colors are linear. Preserve dark values with 16-bit channels.
        rgba = (np.clip(colors, 0, 1) * 65535 + 0.5).astype("<u2")

        tris = arr(mesh.loop_triangles, "vertices", 3, np.int32)
        which = arr(mesh.loop_triangles, "material_index", 1, np.int32).ravel()
        prim = []
        if model.stage >= 4:
            shown = exterior(model, model.parts[name], tris)
            if shown.any():
                culled += int((~shown).sum())
                tris = tris[shown]
                which = which[shown]
        if model.stage >= 4:
            if mesh.uv_layers.get("Paint"):
                uvs = np.zeros((len(pos), 2), np.float32)
                paint_layer = arr(mesh.uv_layers["Paint"].data, "uv", 2)
                uvs[idx] = paint_layer
                uvs[:, 1] = 1.0 - uvs[:, 1]
            opaque = np.array([mat["surface"] not in "GTW" for mat in mesh.materials])
            old_count = len(tris)
            tris, which, pos, normals, rgba, uvs = separate(
                tris, which, pos, normals, rgba, uvs, opaque
            )
            surface_delta += len(tris) - old_count
            # Full-turn parts, such as a weather vane, stay true to their axis.
            turn = model.info.get("motion", {}).get(name, {})
            low, high = turn.get("range") or (0, 0)
            if bends(name) and not (
                turn.get("action") == "rot"
                and (low is None or high is None or high - low > 180)
            ):
                tris, which, pos, normals, rgba, uvs = askew.bend(
                    warp,
                    tris,
                    which,
                    pos,
                    normals,
                    rgba,
                    uvs,
                    np.array(xyz(ob.matrix_world.translation)),
                )
            pt = pos + np.array(home(ob), np.float32)
        for j, mat in enumerate(mesh.materials):
            key = mat["surface"]
            ti = tris[which == j]
            count += len(ti)
            if not len(ti):
                continue
            used, ti = np.unique(ti.ravel(), return_inverse=True)
            attrs = {
                "POSITION": attr(pos[used], "VEC3", bounds=True),
                "NORMAL": attr(normals[used], "VEC3"),
                "COLOR_0": attr(rgba[used], "VEC4", 5123, norm=True),
            }
            points.append(pt[used])
            if key in paintshop.TEXTURED:
                if uvs is None:
                    uvs = np.zeros((len(pos), 2), np.float32)
                    uvs[idx] = arr(mesh.uv_layers["Paint"].data, "uv", 2)
                    uvs[:, 1] = 1.0 - uvs[:, 1]
                attrs["TEXCOORD_0"] = attr(uvs[used], "VEC2")
            typ = 5123 if len(used) < 65535 else 5125
            ix = attr(ti.ravel().astype("<u2" if typ == 5123 else "<u4"), "SCALAR", typ)
            prim.append({"attributes": attrs, "indices": ix, "material": shader(key)})
        draws += len(prim)
        node["mesh"] = len(meshes)
        meshes.append({"name": ob.name, "primitives": prim})
    while len(data) % 4:
        data.append(0)
    d["buffers"] = [{"byteLength": len(data)}]
    raw = json.dumps(d, ensure_ascii=False, separators=(",", ":")).encode()
    raw += b" " * ((-len(raw)) % 4)
    output = (
        struct.pack(
            "<4sIII4s", b"glTF", 2, 28 + len(data) + len(raw), len(raw), b"JSON"
        )
        + raw
        + struct.pack("<I4s", len(data), b"BIN\0")
        + data
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    # Keep existing proofs and Godot imports valid when a neighbour in the
    # same source pack changes. A reader should only see a complete GLB.
    if not path.is_file() or path.read_bytes() != output:
        from tempfile import NamedTemporaryFile

        with NamedTemporaryFile(dir=path.parent, delete=False) as f:
            f.write(output)
            staged = Path(f.name)
        staged.replace(path)
    cloud = np.concatenate(points, axis=0)
    lo = cloud.min(axis=0)
    hi = cloud.max(axis=0)

    def rounded(a):
        return [round(float(x), 5) for x in a]

    return dict(
        size=rounded(hi - lo),
        minimum=rounded(lo),
        maximum=rounded(hi),
        vertices=len(cloud),
        triangles=count,
        surfaces=draws,
        anchors=anchors,
        pivots=pivots,
        **({"culled": culled, "revision": 4} if model.stage >= 4 else {}),
        **({"surface_delta": surface_delta} if surface_delta else {}),
        **model.info
    )
