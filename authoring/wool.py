"""Handmade trees, hedges and stones: pompoms, bobble hats, pinked felt, bottle brushes, beanbags.

Everything is a thing you could make at a kitchen table. Keep each plant to one or two
making techniques and a silhouette that still reads at 80 m.
"""

from growth import *
from orchard import fruit

MOSS, SAGE, BOTTLE, OLIVE = "7d9440", "93a672", "2f6250", "a9a63f"
MUSTARD, RUST, BRICK, BLUSH = "d9a531", "c65a2e", "a63c33", "e7a9a4"
OATMEAL, CORK, TWINE = "eadfc4", "a5714a", "c9a873"


def made(text):
    edit(text)


def dyed(c, amp=0.09):
    return vary(c, amp)


# ------------------------------------------------------------------ pieces
def pompom(p, shape, c, ends=190, shag=0.30, second=None, bald=0.0):
    """Cut wool ends round a dark core. Later ends lean, so the outline stays scruffy."""
    if isinstance(shape, (int, float)):
        shape = (shape,) * 3
    with at(p, scale=shape):
        ell(O, 0.80, "w" + tone(c, 0.60), n=12, m=8)
        verts, faces, norms, inks = [], [], [], []
        for i in range(ends):
            z = 1 - 2 * (i + 0.5) / ends
            if z < -1 + bald:
                continue
            a = i * 2.39996 + spread(-0.2, 0.2)
            d = V((sqrt(max(0, 1 - z * z)) * cos(a), sqrt(max(0, 1 - z * z)) * sin(a), z))
            side = d.orthogonal().normalized()
            up = d.cross(side)
            w = 1.55 / sqrt(ends) * spread(0.8, 1.25)
            tip = d * spread(1 - shag * 0.35, 1 + shag * 0.45) + (side * spread(-1, 1) + up * spread(-1, 1)) * shag * 0.34
            hue = second if second and rng().random() < 0.28 else c
            k, turn = len(verts), spread(0, T)
            for j in range(4):
                q = turn + j * T / 4
                verts.append(d * 0.66 + (side * cos(q) + up * sin(q)) * w)
                norms.append((d + (side * cos(q) + up * sin(q)) * 0.9).normalized())
                inks.append(tone(hue, 0.62))
            for j in range(4):  # a blunt cut end
                q = turn + j * T / 4 + 0.4
                verts.append(tip + (side * cos(q) + up * sin(q)) * w * 0.50)
                norms.append((d * 1.5 + side * cos(q) + up * sin(q)).normalized())
                inks.append(tone(vary(hue, 0.10), 1.10))
            faces += [(k + j, k + (j + 1) % 4, k + 4 + (j + 1) % 4, k + 4 + j) for j in range(4)]
            faces.append((k + 4, k + 5, k + 6, k + 7))
        first = len(source.model.active.v)
        mesh(verts, faces, "w" + c, norms)
        local_tint(inks, first)


def wound(path, radii, c=CORK, n=10, limbs=2):
    """A stick wound with wool. The turns are in the texture, the lumps are real."""
    pts, rs = [], []
    path = [V(p) for p in path]
    for a, b, r, s in zip(path, path[1:], radii, radii[1:]):
        for i in range(4):
            pts.append(a.lerp(b, i / 4))
            rs.append((r + (s - r) * i / 4) * (1 + 0.07 * (-1) ** i))
    tube(pts + [path[-1]], rs + [radii[-1]], "w" + c, n)
    if limbs:
        stem_collider(path[: limbs + 1], radii[: limbs + 1])


def foot(r, c=CORK, toes=0):
    """Where a tree is pushed into the cloth: a puckered collar of felt."""
    turned(
        O,
        [(r * 2.1, -0.09), (r * 1.95, 0.03), (r * 1.35, 0.15 * r + 0.05), (r * 1.02, 0.62 * r)],
        "f" + tone(c, 0.80),
        16,
        lambda a, q, z, i: (q * (1 + 0.10 * cos(5 * a)) * cos(a), q * (1 + 0.10 * cos(5 * a)) * sin(a), z),
    )


def knitted(p, rows, c, hem=None, bobble=None, n=20, tilt=None, gather=0.0):
    """A tube of knitting pulled over a former, with a fat ribbed hem and a bobble."""
    with at(p, tilt):
        turned(
            O,
            rows,
            "k" + c,
            n,
            lambda a, r, z, i: (r * (1 + gather * cos(7 * a + i)) * cos(a), r * (1 + gather * cos(7 * a + i)) * sin(a), z),
            lambda a, r, z, i: tone(c, 0.80 + 0.28 * i / len(rows)),
        )
        if hem:
            r, z = rows[0]
            ribs = max(20, int(r * 17))
            for j in range(ribs):
                d = rad(T * j / ribs, 1)
                tall = 0.16 + 0.05 * r
                tube(
                    [d * r * 0.96 + V((0, 0, z - tall)), d * (r * 1.03 + 0.04) + V((0, 0, z)), d * r * 0.97 + V((0, 0, z + tall))],
                    [r * 2.0 / ribs, r * 3.3 / ribs, r * 2.0 / ribs],
                    "w" + dyed(hem, 0.06),
                    6,
                )
        if bobble:
            pompom((0, 0, rows[-1][1] + 0.12), max(0.24, rows[0][0] * 0.24), bobble, 70, 0.4)


def pinked(p, r, h, top, c, teeth=15, tilt=None, thread=OATMEAL, sag=0.12, stitch=True):
    """One felt skirt, cut with pinking shears, folded round and whip-stitched up the front."""
    n = teeth * 2
    phase = spread(0, T)

    def ring_at(u, inner):
        q, out = top + (r - top) * u ** 0.86, []
        for j in range(n):
            a = T * j / n
            f = 1 + 0.045 * u * cos(4 * a + phase)
            zig = (0.10 * r if j % 2 else -0.03 * r) if u == 1 else 0
            w = q * f - inner * 0.055
            out.append((w * cos(a), w * sin(a), h * (1 - u) - sag * h * u * u + zig * 0.75 - inner * 0.02 - sag * 0.4 * u * cos(4 * a + phase)))
        return out

    with at(p, tilt):
        rows = [ring_at(u, 0) for u in (0, 0.35, 0.72, 1)] + [ring_at(u, 1) for u in (1, 0.5, 0)]
        first = len(source.model.active.v)
        skin(rows, "f" + c, cap=False)
        shades = [0.98, 0.99, 1.02, 1.10, 0.86, 0.6, 0.5]
        local_tint([tone(c, s * spread(0.98, 1.02)) for s in shades for _ in range(n)], first)
        if stitch:
            for k in range(5):
                u = 0.22 + 0.15 * k
                a = -P / 2 + 0.03 * (k % 2)
                q = (top + (r - top) * u ** 0.86) + 0.035
                z = h * (1 - u) - sag * h * u * u + 0.03
                stick(rad(a - 0.085 / max(q, 0.3) * r * 0.55, q, z + 0.05), rad(a + 0.085 / max(q, 0.3) * r * 0.55, q, z - 0.05), 0.030, "w" + thread, n=5)


def bristles(z0, z1, r0, r1, c, rows=15, per=18, curve=1.0, second=None):
    """A bottle brush: bristles held in a twist of wire."""
    verts, faces, norms, inks = [], [], [], []
    for i in range(rows):
        u = i / (rows - 1)
        r = (r0 + (r1 - r0) * u ** curve)
        z = z0 + (z1 - z0) * u
        for j in range(per):
            a = T * (j + (i % 2) * 0.5) / per + i * 0.21 + spread(-0.06, 0.06)
            lift = spread(-0.10, 0.22)
            d = V((cos(a), sin(a), lift)).normalized()
            q = r * spread(0.86, 1.08)
            side = V((-sin(a), cos(a), 0))
            w = max(0.055, r * 0.155)
            up = V((0, 0, (z1 - z0) / rows * 0.62))
            k = len(verts)
            base, tip = V((0, 0, z)), V((0, 0, z)) + d * q
            hue = second if second and rng().random() < 0.2 else c
            for off, s in ((side * w * 0.35, 0.55), (up * 0.6, 0.62), (-side * w * 0.35, 0.55), (-up * 0.6, 0.48)):
                verts.append(base + off + d * 0.03)
                norms.append((d * 0.4 + off.normalized()).normalized())
                inks.append(tone(hue, s))
            for off, s in ((side * w, 1.0), (up, 1.16), (-side * w, 1.0), (-up, 0.80)):
                verts.append(tip + off * 0.62)
                norms.append((d + off.normalized() * 0.9 + V((0, 0, 0.3))).normalized())
                inks.append(tone(vary(hue, 0.07), s))
            faces += [(k + m, k + (m + 1) % 4, k + 4 + (m + 1) % 4, k + 4 + m) for m in range(4)]
            faces.append((k + 4, k + 5, k + 6, k + 7))
    first = len(source.model.active.v)
    mesh(verts, faces, "w" + c, norms)
    local_tint(inks, first)
    for s in (0, P):
        tube([rad(t * 3.1 + s, 0.045, z0 - 0.3 + (z1 - z0 + 0.45) * t / 14) for t in range(15)], 0.045, "Mb9aa86", 5)


def button(p, axis, r, c, thread=OATMEAL):
    with at(p, axes(axis), r):
        turned(O, [(0.9, 0), (1, 0.12), (0.98, 0.26), (0.80, 0.30), (0.74, 0.20), (0.1, 0.18)], "J" + c, 16)
        for s in sides:
            stick((-0.22, 0.22 * s, 0.23), (0.22, -0.22 * s, 0.23), 0.07, "w" + thread, n=5)


def cotton(p, shape, seed_c="f4f1ea"):
    """Cotton wool, pulled apart a little."""
    pompom(p, shape, seed_c, 60, 0.20)


# ------------------------------------------------------------------ conifers
def felt_fir():
    made("Rebuilt the fir as five skirts of felt cut with pinking shears, folded round a wool-wound stick and whip-stitched up the front. No two skirts sit straight.")
    wound([(0, 0, -0.05), (0.03, 0.02, 1.5), (0, 0, 4.2)], [0.30, 0.25, 0.16])
    foot(0.30)
    lay = [(1.15, 2.45, 2.30, MOSS), (2.70, 2.05, 2.15, "6b8a45"), (4.15, 1.62, 1.95, MOSS), (5.45, 1.18, 1.75, "8a9f4c"), (6.60, 0.72, 1.75, OLIVE)]
    for i, (z, r, h, c) in enumerate(lay):
        pinked((0, 0, z), r, h, 0.10, dyed(c, 0.05), 15 - i * 2, (spread(-0.07, 0.07), spread(-0.07, 0.07), i * 0.9))
    flex(1.3, 8.65, 0.136)


def bobble_spruce():
    made("Pulled a very long knitted hat over the spruce: one tapering tube of moss-green knitting with a rolled cream hem, two rows of colour work and a bobble that flops to one side.")
    wound([(0, 0, -0.05), (0, 0, 1.0), (0, 0, 2.4)], [0.33, 0.30, 0.2])
    foot(0.33)
    prof = [(1.72, 1.35), (1.80, 1.9), (1.62, 3.3), (1.36, 5.0), (1.05, 6.8), (0.74, 8.5), (0.44, 10.0), (0.22, 11.2)]
    knitted(O, prof, BOTTLE, OATMEAL, None, 24, gather=0.012)
    for z, r, c in ((3.6, 1.585, OATMEAL), (4.25, 1.49, MUSTARD), (7.4, 0.945, OATMEAL)):
        for j in range(16):
            a = T * j / 16
            for s in sides:
                tube([rad(a - 0.13 * s, r * 1.012, z + 0.20), rad(a, r * 1.035, z - 0.04)], [0.045, 0.060], "w" + c, 5)
    tube([(0, 0, 11.1), (0.05, 0, 11.6), (0.34, 0, 11.75), (0.52, 0.02, 11.52)], [0.23, 0.17, 0.12, 0.08], "k" + BOTTLE, 10)
    pompom((0.66, 0.02, 11.22), 0.46, OATMEAL, 110, 0.4)
    flex(1.7, 12.3, 0.176)


def brush_pine():
    made("Made the young pine from a bottle brush. The bristles are clipped into a cone and held by a visible twist of wire in a cork.")
    cyl((0, 0, 0.17), 0.36, 0.44, "f" + CORK, r2=0.42, n=14)
    bristles(0.62, 3.72, 1.24, 0.10, "4f7a4a", 15, 18, 0.9, MOSS)
    stem_collider([(0, 0, 0), (0, 0, 0.7), (0, 0, 2.6)], [0.36, 0.2, 0.12])
    flex(0.4, 3.85, 0.09)


def leaning_felt():
    made("Cut the summit fir from three heavy felt cones pinned off-centre, as if the wind had pushed the pile over.")
    wound([(0, 0, -0.05), (0.1, 0, 1.6), (0.5, 0, 4.4)], [0.30, 0.24, 0.14])
    foot(0.30)
    for z, x, r, h, c, t in ((1.0, 0.02, 2.05, 3.0, "4c7358", 0.05), (3.1, 0.24, 1.60, 2.8, "5d8262", 0.12), (5.05, 0.55, 1.10, 2.7, SAGE, 0.20)):
        pinked((x, 0, z), r, h, 0.08, dyed(c, 0.05), 12, (0, t, z))
    flex(1.4, 7.9, 0.168)


def cotton_fir():
    made("Laid torn cotton wool on every skirt of the big felt fir, heavier on one side, with a whole ball stuck on the point.")
    wound([(0, 0, -0.05), (0, 0, 1.6), (0, 0, 5.0)], [0.36, 0.30, 0.18])
    foot(0.36, "8f6a55")
    for i, (z, r, h) in enumerate(((1.2, 2.95, 3.0), (3.3, 2.45, 2.8), (5.35, 1.88, 2.6), (7.35, 1.25, 2.6))):
        pinked((0, 0, z), r, h, 0.10, dyed(("35625a", "3f6e64", "4a7a6c", "5c8a7a")[i], 0.05), 17 - i * 2, (spread(-0.05, 0.05), spread(-0.05, 0.05), i))
        for j in range(6 - i):
            a = T * j / (6 - i) + i * 0.8
            q = r * 0.76
            cotton(rad(a, q, z + h * 0.24 - 0.12 * r * 0.4), (0.44 * r * 0.55 + 0.10, 0.44 * r * 0.5 + 0.10, 0.22))
    cotton((0, 0, 9.9), 0.42)
    flex(1.7, 10.4, 0.09)


def flag_felt():
    made("Trimmed the coast pine to half a tree: flat felt pennants sewn to the lee side of a bent, wool-wound stick.")
    path = [(0, 0, -0.05), (0.15, 0, 2.6), (0.7, 0, 5.6), (1.7, 0, 9.0)]
    wound(path, [0.34, 0.27, 0.19, 0.09])
    foot(0.34)
    for i in range(7):
        u = i / 6
        p = axis_at(path, 2.6 + 6.0 * u)
        l = 3.6 - 2.3 * u
        with at(p, (0, -0.10 + 0.05 * (i % 2), spread(-0.5, 0.5))):
            pts = [(0, 0.55 - 0.3 * u), (l * 0.5, 0.40 - 0.2 * u), (l, 0.0), (l * 0.72, -0.16), (l * 0.66, -0.42 + 0.2 * u), (l * 0.36, -0.26), (l * 0.3, -0.50 + 0.25 * u), (0, -0.30)]
            poly(pts, 0, 0.11, "f" + dyed(("4f7a5b", MOSS, "3d6a55")[i % 3], 0.07), F)
            for k in range(3):
                stick((0.05, -0.08, 0.30 - k * 0.22), (0.30, -0.09, 0.26 - k * 0.22), 0.035, "w" + OATMEAL, n=5)
    flex(2.4, 9.6, 0.19)


def brush_grove():
    made("Stood three bottle brushes of different ages in one strip of cork.")
    with at((0, 0, 0.12)):
        box(O, (5.0, 1.5, 0.36), "f" + CORK, 0.12)
    for x, y, h, r, c in ((-1.55, 0.1, 6.4, 1.35, "3f6f58"), (0.35, -0.15, 8.6, 1.70, "4f7a4a"), (1.85, 0.2, 4.6, 1.05, SAGE)):
        with at((x, y, 0)):
            bristles(0.75, h, r, 0.10, c, int(h * 2.0), 16, 0.95, MOSS)
            stem_collider([(0, 0, 0), (0, 0, h * 0.4), (0, 0, h * 0.8)], [0.25, 0.18, 0.1])
    flex(0.8, 8.8, 0.12)


# ------------------------------------------------------------------ broadleaves
def crown(balls, second=None, ends=190):
    for p, r, c in balls:
        pompom(p, r, dyed(c, 0.05), ends, second=second)


def fruit_tree(kind, trunk, balls, hang, c_second=None):
    wound(trunk, [0.34, 0.27, 0.22, 0.16][: len(trunk)], limbs=2)
    foot(0.34)
    crown(balls, c_second, 170)
    for i, (a, q, z) in enumerate(hang):
        fruit(kind, rad(a, q * 0.8, z + 0.55), rad(a, q, z), i == 0)


def apples():
    made("Replaced the leaf pads with three fat green pompoms on a short wound trunk. The apples are clay, hung on thread, and the lowest one still comes off in your hand.")
    fruit_tree("Apple", [(0, 0, -0.05), (0.08, 0, 0.9), (-0.05, 0.05, 1.9)],
               [((0.95, -0.15, 2.7), (1.55, 1.5, 1.35), MOSS), ((-0.95, 0.2, 2.85), (1.5, 1.55, 1.4), "6f8c3c"), ((0.05, 0.1, 3.75), (1.3, 1.3, 1.1), "8ea24a")],
               [(-1.2, 1.9, 1.75), (0.2, 2.35, 2.15), (1.5, 1.75, 1.95), (2.7, 2.4, 2.25), (3.9, 1.95, 1.9), (5.0, 1.65, 1.75), (-0.3, 2.1, 3.3), (3.2, 2.2, 3.4)])
    flex(1.5, 4.9, 0.075)


def pears():
    made("Stacked three pompoms like a pear on a straight wound stick, and hung clay pears round the lowest.")
    fruit_tree("Pear", [(0, 0, -0.05), (0, 0, 1.0), (0, 0, 2.2)],
               [((0, 0, 2.7), (1.75, 1.75, 1.45), OLIVE), ((0.08, 0, 4.2), (1.3, 1.3, 1.2), "9aa548"), ((0, 0, 5.45), (0.85, 0.85, 0.95), "b5b356")],
               [(-1.0, 1.85, 1.85), (0.4, 1.95, 1.75), (1.9, 1.85, 1.95), (3.2, 1.95, 1.75), (4.5, 1.85, 1.9), (2.5, 1.5, 3.5), (5.6, 1.5, 3.6)])
    flex(1.4, 6.3, 0.107)


def oranges():
    made("Set one round bottle-green pompom in a knitted pot cover. The oranges are glazed beads pushed into the wool.")
    knitted(O, [(1.15, 0.12), (1.28, 0.45), (1.30, 0.85), (1.22, 1.05)], RUST, OATMEAL, n=22)
    cyl((0, 0, 1.0), 1.14, 0.12, "f" + "5d4336", n=20)
    wound([(0, 0, 0.6), (0, 0, 1.6), (0, 0, 2.3)], [0.24, 0.2, 0.18])
    pompom((0, 0, 3.15), (1.9, 1.9, 1.65), "3b6d4f", 260)
    for i, (a, q, z) in enumerate(((-1.1, 1.62, 2.1), (0.1, 1.9, 2.75), (1.2, 1.8, 3.5), (2.3, 1.9, 2.6), (3.4, 1.8, 3.4), (4.4, 1.95, 2.8), (5.3, 1.6, 3.9), (2.9, 1.1, 4.5))):
        fruit("Orange", rad(a, q * 0.72, z + 0.35), rad(a, q, z), i == 0)
    flex(1.65, 4.8, 0.064)


def lemons():
    made("Trained small sage pompoms along three lengths of twine between two pegs. Glazed lemons hang between them.")
    for s in sides:
        box((2.55 * s, 0.1, 1.9), (0.20, 0.20, 3.95), board("c48c50"), 0.05)
        stem_collider([(2.55 * s, 0.1, 0), (2.55 * s, 0.1, 3.8)], [0.1, 0.1])
    wound([(0, 0, -0.05), (0.05, 0, 1.6), (0, 0, 3.7)], [0.22, 0.16, 0.08])
    foot(0.22)
    for j, h in enumerate((1.15, 2.25, 3.35)):
        tube([(-2.6, 0.02, h + 0.15), (0, -0.05, h - 0.02), (2.6, 0.02, h + 0.15)], 0.045, "w" + TWINE, 6)
        for k, x in enumerate((-2.0, -1.15, 1.1, 1.95)):
            pompom((x, 0, h + 0.12), (0.50, 0.46, 0.44), dyed((SAGE, "6f9160", "86a068")[(j + k) % 3]), 70, 0.35)
            if (j + k) % 2 == 0:
                fruit("Lemon", (x + 0.30, -0.25, h), (x + 0.42, -0.36, h - 0.42), j == 0 and k == 2)


def oak():
    made("Built the oak as a heap of seven big pompoms in three greens on a trunk as thick as an arm, forked twice. The swing still hangs from the long branch.")
    core = [(0, 0, -0.05), (0.05, 0, 1.6), (0.1, 0.1, 3.4)]
    wound(core, [0.85, 0.66, 0.52], "8d5f43", 14)
    foot(0.85, "8d5f43")
    for a, l, z in ((0.1, 3.5, 5.3), (1.9, 2.9, 5.8), (3.3, 3.2, 5.0), (4.9, 2.7, 5.6)):
        q = rad(a, l, z)
        wound([core[-1], rad(a, l * 0.55, 4.1), q], [0.46, 0.33, 0.22], "8d5f43", 10, 0)
        if l == 3.5:
            socket("Swing", rad(a, l * 0.62, 4.0))
    crown([(rad(0.1, 3.3, 6.0), (2.25, 2.1, 1.85), MOSS), (rad(1.9, 2.8, 6.5), (2.1, 2.2, 1.9), "6f8c3c"), (rad(3.3, 3.1, 5.8), (2.2, 2.1, 1.8), "5f7f3f"),
           (rad(4.9, 2.6, 6.3), (2.1, 2.1, 1.85), "8a9d45"), (rad(1.0, 1.2, 8.3), (2.0, 2.0, 1.7), "97a84c"), (rad(3.6, 1.3, 8.0), (2.0, 1.9, 1.75), MOSS), ((0, 0, 6.5), (2.4, 2.4, 2.2), "58763a")], None, 150)
    flex(3.7, 10.2, 0.151)


def maple():
    made("Reduced the maple to one enormous scruffy pompom in rust and brick, with a smaller mustard one tucked behind it, on a slim plum trunk.")
    wound([(0, 0, -0.05), (-0.08, 0.02, 1.9), (0.05, 0, 4.2)], [0.42, 0.32, 0.26], "6b4550", 12)
    foot(0.42, "6b4550")
    wound([(-0.05, 0, 2.6), (1.0, 0.3, 3.5), (1.9, 0.5, 4.5)], [0.2, 0.15, 0.12], "6b4550", 8, 0)
    pompom((-0.35, 0, 6.2), (3.1, 3.0, 2.75), RUST, 420, 0.26, BRICK)
    pompom((2.05, 0.5, 4.95), (1.35, 1.3, 1.2), MUSTARD, 150, 0.3, RUST)
    flex(1.8, 9.0, 0.166)


def beech():
    made("Wound the beech in pale grey wool and gave it a tall triple crown of plum and copper pompoms.")
    wound([(0, 0, -0.05), (0, 0, 2.4), (0.05, 0, 5.4)], [0.55, 0.40, 0.28], "b9ada2", 12)
    foot(0.55, "b9ada2")
    crown([((0, 0, 5.0), (3.1, 3.0, 2.4), "94453f"), ((-0.5, 0.2, 7.9), (2.5, 2.4, 2.1), "b05a3c"), ((0.35, -0.1, 10.2), (1.7, 1.7, 1.6), "c97b45")], "7a3b48", 260)
    flex(2.4, 11.8, 0.13)


def willow():
    made("Turned the willow into a mop: a flat pompom cap with long tassels of unspun yarn that nearly touch the ground.")
    wound([(0, 0, -0.05), (0.2, 0, 1.7), (0, 0, 4.2)], [0.62, 0.46, 0.34], "94765a", 12)
    foot(0.62, "94765a")
    pompom((0, 0, 5.3), (2.7, 2.5, 1.35), "a8b060", 260, 0.3, SAGE)
    for i in range(54):
        a, ring_ = i * 2.39996, 0.45 + 0.55 * ((i * 7) % 11) / 10
        q = 2.3 + 1.35 * ring_
        low = 0.55 + 1.5 * ((i * 5) % 9) / 8
        c = dyed(("a8b060", "98a558", "b9bd72")[i % 3], 0.06)
        tube([rad(a, q * 0.62, 5.6), rad(a, q * 0.93, 5.35), rad(a + 0.03, q, 4.0), rad(a + 0.06, q * 1.02, low + 0.5), rad(a + 0.05, q * 1.0, low)], [0.12, 0.13, 0.105, 0.095, 0.13], "w" + c, 5)
    flex(2.2, 6.9, 0.26)


def birches():
    made("Made the birches from three rolled paper straws with ink marks, leaning on each other, each with a stack of small sage and mustard pompoms.")
    for x, y, h, lean, c in ((-1.2, 0.15, 7.4, -0.10, SAGE), (0.2, -0.25, 8.8, 0.02, "a3b070"), (1.35, 0.2, 6.6, 0.13, MUSTARD)):
        with at((x, y, 0), (0, lean, 0)):
            tube([(0, 0, -0.1), (0.03, 0, h * 0.4), (0, 0, h * 0.86)], [0.17, 0.15, 0.10], "c" + "f1e8d6", 10)
            for k in range(7):
                a, z = k * 2.1, 0.5 + k * h * 0.075
                tube([rad(a - 0.55, 0.163, z), rad(a, 0.172, z + 0.02), rad(a + 0.5, 0.163, z)], [0.012, 0.035, 0.012], "c" + "3d3437", 4)
            stem_collider([(0, 0, 0), (0, 0, h * 0.4), (0, 0, h * 0.8)], [0.18, 0.15, 0.11])
            for k, (z, r) in enumerate(((0.50, 1.0), (0.66, 1.12), (0.82, 0.92), (0.95, 0.62))):
                pompom((0.28 * (-1) ** k, 0.1, h * z), (r, r, r * 0.85), dyed(c, 0.07), 95, 0.36)
    flex(2.4, 9.6, 0.24)


def poplar():
    made("Knitted the poplar as a single long sock in two greens, stuffed a little unevenly, with a darned patch.")
    wound([(0, 0, -0.05), (0, 0, 0.9), (0, 0, 2.2)], [0.30, 0.26, 0.2])
    foot(0.30)
    prof = [(0.80, 1.15), (1.22, 2.1), (1.42, 3.7), (1.38, 5.4), (1.30, 7.1), (1.06, 8.9), (0.72, 10.6), (0.36, 12.0), (0.10, 12.75)]
    first = len(source.model.active.v)
    knitted(O, prof, "78935a", "5f7f4c", None, 22, (0.012, -0.018, 0), 0.014)
    grade(first, lambda p: tone(mix("5f7f4c", "a3b264", max(0, min(1, (p.z - 1) / 11))), 0.92))
    with at((0, -1.36, 4.6), (0.03, 0.12, 0)):
        for k in range(6):
            for ax in range(2):
                o = -0.40 + k * 0.16
                a, b = ((o, 0, -0.46), (o, -0.02, 0.46)) if ax else ((-0.46, -0.03, o), (0.46, -0.01, o))
                stick(a, b, 0.040, "w" + (MUSTARD if ax else "e3b95a"), n=5)
    flex(1.4, 13.0, 0.258)


def cherry():
    made("Gave the cherry five loose blush pompoms and pinned felt blossoms on them, one petal always missing.")
    wound([(0, 0, -0.05), (0.15, 0, 1.4), (-0.1, 0, 3.0)], [0.44, 0.34, 0.26], "6b4550", 12)
    foot(0.44, "6b4550")
    balls = [((1.8, 0, 4.3), (1.75, 1.7, 1.4), BLUSH), ((-1.7, 0.4, 4.2), (1.8, 1.75, 1.45), "efc0b8"), ((0.2, -1.2, 4.7), (1.6, 1.6, 1.35), "f0cdc2"), ((0.1, 1.3, 4.9), (1.7, 1.6, 1.4), BLUSH), ((0, 0, 6.1), (1.7, 1.7, 1.4), "f4d6cb")]
    for p, *_ in balls[:2]:
        wound([(0, 0, 2.6), V(p) * 0.6 + V((0, 0, 1.2)), p], [0.2, 0.15, 0.1], "6b4550", 8, 0)
    crown(balls, "e08f93", 150)
    for k in range(12):
        p, r, _ = balls[k % 5]
        d = V((spread(-1, 1), spread(-1, 0.6), spread(-0.2, 1))).normalized()
        c = V(p) + V([a * b for a, b in zip(d, r)]) * 1.04
        with at(c, axes(d), 0.30):
            for j in range(5 - (k % 4 == 0)):
                ell(rad(j * T / 5, 0.62, 0), (0.42, 0.42, 0.09), "f" + "fbeee6", n=8, m=4)
            ell((0, 0, 0.10), 0.22, "J" + MUSTARD, n=8, m=4)
    flex(1.9, 7.6, 0.13)


def cypress():
    made("Rolled the cypress from one long bottle brush, clipped narrow.")
    cyl((0, 0, 0.15), 0.34, 0.42, "f" + CORK, r2=0.40, n=14)
    bristles(0.6, 9.2, 0.95, 0.12, "3a6650", 30, 15, 2.2, "4f7a4a")
    stem_collider([(0, 0, 0), (0, 0, 3), (0, 0, 7)], [0.34, 0.25, 0.15])
    flex(0.9, 9.4, 0.2)


def discs(trunk, radii, bark_c, pads, c, second, sway):
    wound(trunk, radii, bark_c, 12)
    foot(radii[0], bark_c)
    for a, q, z, r in pads:
        p = rad(a, q, z)
        wound([V(trunk[-1]) * 0.96, V(trunk[-1]).lerp(p, 0.5) + V((0, 0, 0.15)), p], [radii[-1] * 0.8, 0.13, 0.10], bark_c, 8, 0)
        pompom(p + V((0, 0, 0.15)), (r, r, r * 0.42), dyed(c, 0.07), int(70 + 45 * r), 0.32, second)
    flex(trunk[-1][2] * 0.6, max(p[2] + p[3] * 0.5 for p in pads), sway)


def stone_pine():
    made("Flattened the umbrella pine into four pompom plates on a leaning, rust-coloured stick.")
    discs([(0, 0, -0.05), (0.4, 0, 3.2), (0.2, 0, 6.2)], [0.46, 0.34, 0.24], "b0623f", [(0.2, 2.5, 7.3, 2.2), (2.2, 2.3, 7.7, 2.1), (4.3, 2.4, 7.4, 2.2), (0, 0.2, 8.5, 2.3)], "55794a", MOSS, 0.15)


def olive():
    made("Twisted the olive from two wound cords and set pale sage pompoms along the tops.")
    for s in sides:
        wound([(0.45 * s, 0, -0.05), (-0.25 * s, 0.1, 1.0), (0.7 * s, 0, 2.0), (1.9 * s, 0.1, 3.1)], [0.50, 0.40, 0.30, 0.16], "a08a72", 10, 2 if s > 0 else 0)
    foot(0.70, "a08a72")
    crown([((2.4, 0, 3.7), (1.75, 1.5, 1.1), SAGE), ((-2.4, 0.2, 3.6), (1.75, 1.5, 1.1), "a8b48b"), ((0.5, -0.3, 4.3), (1.6, 1.5, 1.0), "b5be98"), ((-0.7, 0.4, 4.4), (1.5, 1.4, 1.0), SAGE)], "cdd3b4", 140)
    flex(1.6, 5.3, 0.09)


def plane():
    made("Topped the street plane with one ball on each cut limb, like a hatstand.")
    trunk = [(0, 0, -0.05), (0, 0, 1.7), (0, 0, 3.0)]
    wound(trunk, [0.46, 0.38, 0.40], "b7a184", 12)
    foot(0.46, "b7a184")
    for i in range(5):
        a = i * T / 5 + 0.2
        p = rad(a, 1.75, 4.7 + 0.35 * (i % 2))
        wound([trunk[-1], rad(a, 1.1, 3.5), p], [0.26, 0.2, 0.16], "b7a184", 8, 0)
        pompom(p + V((0, 0, 0.5)), (1.12, 1.12, 1.0), dyed((MOSS, "8a9d45", "6f8c3c")[i % 3]), 110, 0.34)
    pompom((0, 0, 5.7), (1.2, 1.2, 1.05), OLIVE, 120, 0.34)
    flex(2.4, 6.7, 0.1)


def acacia():
    made("Set the desert acacia on two bent sticks under four wide, flat plates of olive wool.")
    discs([(0, 0, -0.05), (-0.3, 0, 1.8), (0.1, 0, 3.6)], [0.48, 0.36, 0.28], "8c5f48", [(0.1, 3.4, 5.4, 2.3), (1.7, 2.9, 5.9, 2.2), (3.2, 3.5, 5.5, 2.3), (4.8, 3.0, 5.8, 2.2), (0, 0.3, 6.6, 2.3)], "8f9a45", MUSTARD, 0.14)


def baobab():
    made("Stuffed the baobab like a cushion: a fat sacking trunk gathered at the neck with cord, a sewn-on door patch and tiny pompoms on stubby arms.")
    turned(O, [(2.5, -0.1), (2.75, 0.8), (2.6, 3.0), (2.35, 5.4), (1.75, 7.2), (1.25, 7.9), (1.45, 8.5)], "b" + "bd8a62", 26,
           lambda a, r, z, i: (r * (1 + 0.05 * cos(6 * a)) * cos(a), r * (1 + 0.05 * cos(6 * a)) * sin(a), z))
    for k in range(3):
        ring((0, 0, 7.75 + k * 0.14), 1.36, 0.10, "w" + TWINE, n=22, k=6)
    stem_collider([(0, 0, 0), (0, 0, 3), (0, 0, 7)], [2.6, 2.6, 1.8])
    foot(2.0, "bd8a62")
    for i in range(7):
        a = i * T / 7
        p = rad(a, 3.6 + 0.5 * (i % 2), 10.3 + 0.9 * (i % 3))
        wound([(0, 0, 8.1), rad(a, 1.9, 9.3), p], [0.62, 0.40, 0.2], "bd8a62", 9, 0)
        pompom(p + V((0, 0, 0.35)), (1.25, 1.25, 0.8), dyed((MOSS, OLIVE, SAGE)[i % 3]), 95, 0.35)
    with at((0, -2.62, 1.7), (0.06, 0, 0)):
        box(O, (1.3, 0.12, 1.7), "f" + RUST, 0.05)
        for k in range(8):
            for s in sides:
                stick((s * 0.55, -0.09, -0.75 + k * 0.21), (s * 0.80, -0.02, -0.72 + k * 0.21), 0.03, "w" + OATMEAL, n=5)
    flex(8.0, 13.5, 0.12)


# ------------------------------------------------------------------ hedges and shrubs
def interval(length):
    socket("RowStart", (-length * 0.5, 0, 0))
    socket("RowEnd", (length * 0.5, 0, 0))
    note(spacing=length)


def hedge():
    made("Knitted the box hedge as a long cushion with a cream blanket stitch round the top edge. Joins every four metres.")
    interval(4)
    rows = []
    for z, w, d, r in ((0.0, 3.86, 1.12, 0.3), (0.12, 4.0, 1.36, 0.34), (0.8, 4.0, 1.5, 0.4), (1.35, 4.0, 1.38, 0.4), (1.62, 3.88, 1.05, 0.36), (1.70, 3.6, 0.7, 0.3)):
        rows.append([(x, y, z + 0.03 * sin(x * 3.1)) for x, y in rim(w, d, r, 5)])
    skin(rows, "k" + "6b8749")
    for s in sides:
        for i in range(17):
            x = -1.84 + i * 0.23
            tube([(x, s * 0.70, 1.22), (x + 0.02, s * 0.665, 1.42), (x, s * 0.50, 1.66)], [0.03, 0.034, 0.03], "w" + OATMEAL, 5)
        tube([(-1.95 + i * 0.3, s * 0.71, 1.22) for i in range(14)], 0.032, "w" + OATMEAL, 5)
    flex(0.88, 1.79, 0.03)


def berry_bank():
    made("Heaped the hawthorn bank from a row of rough pompoms and pressed red clay beads into it.")
    interval(5)
    for i, x in enumerate(row(5, 1.0)):
        pompom((x, 0.15 * (-1) ** i, 0.75 + 0.2 * (i % 2)), (0.95, 1.0, 1.0 + 0.2 * (i % 2)), dyed(("5f7f3f", MOSS, "728c42")[i % 3]), 190, 0.36, OLIVE)
    for i in range(30):
        x, a = -2.3 + 4.6 * i / 29, spread(0.15, 2.9)
        ell((x, -0.98 * cos(a) * 0.98, 0.85 + 0.95 * sin(a)), spread(0.085, 0.12), "J" + BRICK, n=8, m=4)
    flex(0.71, 2.3, 0.08)


def shrub(c, second, bead=None, balls=((0, 0, 0.72, 0.85), (0.62, 0.35, 0.52, 0.62), (-0.55, -0.4, 0.5, 0.6)), count=16, sway=0.07):
    for x, y, z, r in balls:
        pompom((x, y, z), (r, r, r * 0.9), dyed(c), 170, 0.4, second, 0.12)
    if bead:
        for i in range(count):
            x, y, z, r = balls[i % len(balls)]
            d = V((cos(i * 2.4), sin(i * 2.4), 0.15 + 0.7 * ((i * 5) % 7) / 6)).normalized()
            ell(V((x, y, z)) + d * r * 0.97, 0.085, "J" + bead, n=8, m=4)
    flex(0.2, max(b[2] + b[3] for b in balls), sway)


def blueberry():
    made("Three small bottle-green pompoms with glazed blue beads.")
    shrub("4f7a5b", SAGE, "4a5c9a")


def raspberry():
    made("A knitted row cover with brush canes poking through and red beads along the top. Joins every three metres.")
    interval(3)
    for i, x in enumerate(row(4, 0.76)):
        pompom((x, 0.1 * (-1) ** i, 0.8 + 0.15 * (i % 2)), (0.68, 0.72, 0.85), dyed(MOSS), 150, 0.42, "9c6a55")
        for k in range(5):
            ell((x + 0.5 * cos(k * 2.2), -0.62 * abs(sin(k * 1.3)) - 0.12, 0.8 + 0.17 * k), 0.09, "J" + "c23a4b", n=8, m=4)
    flex(0.2, 1.9, 0.1)


def juniper():
    made("Four low dusty-blue pompoms, flattened as if someone had sat on them.")
    shrub("6d8f86", SAGE, None, ((0, 0, 0.55, 1.15), (1.05, 0.3, 0.45, 0.8), (-0.9, 0.5, 0.42, 0.85), (-0.1, -0.95, 0.4, 0.75)), sway=0.04)


def rhododendron():
    made("One bottle-green pompom with six blush ones pinned to it.")
    shrub("3f6b4e", MOSS, None, ((0, 0, 0.95, 1.12),))
    for i in range(7):
        d = V((cos(i * 2.4), sin(i * 2.4), 0.1 + 0.14 * i)).normalized()
        pompom(V((0, 0, 0.95)) + d * 1.02, 0.33, dyed(("d9828c", BLUSH)[i % 2]), 45, 0.5)
    flex(0.5, 2.1, 0.1)


def broom():
    made("A sheaf of mustard bottle brushes standing in a felt collar.")
    foot(0.28, MOSS)
    for i in range(9):
        a, l = i * 2.4, spread(1.15, 1.75)
        tip = rad(a, 0.30 + 0.055 * i, l)
        base = rad(a, 0.08, 0.05)
        with at(base, axes(tip - base), (0.20, 0.20, 1)):
            verts_scale = (tip - base).length
            bristles(verts_scale * 0.38, verts_scale, 1.0, 0.55, MUSTARD, 6, 8, 1, "e9c763")
        stick(base, tip, 0.035, "w" + MOSS, n=5)
    flex(0.06, 1.95, 0.128)


def topiary():
    made("Three knitted balls on a peg, each smaller than the last, tied with a mustard bow.")
    knitted(O, [(0.62, 0.05), (0.72, 0.3), (0.70, 0.55)], RUST, OATMEAL, n=16)
    cyl((0, 0, 0.52), 0.62, 0.1, "f" + "5d4336", n=16)
    stick((0, 0, 0.4), (0, 0, 3.9), 0.07, board("c48c50"), n=8)
    for z, r in ((1.35, 0.85), (2.55, 0.66), (3.5, 0.48)):
        ell((0, 0, z), (r, r, r * 0.93), "k" + dyed("5f7f4c", 0.05), n=20, m=12)
    for s in sides:
        ell((0.16 * s, -0.62, 2.0), (0.20, 0.08, 0.12), "f" + MUSTARD, (0, 0.3 * s, 0), n=10, m=6)
    ell((0, -0.60, 2.0), 0.08, "f" + MUSTARD, n=8, m=4)
    stem_collider([(0, 0, 0), (0, 0, 2), (0, 0, 3.9)], [0.6, 0.3, 0.2])
    flex(1.0, 4.1, 0.063)


def frosted():
    made("Two sage pompoms under a pulled-out sheet of cotton wool.")
    shrub("7d9c8c", "e9eee6", None, ((0.35, 0.1, 0.7, 0.95), (-0.65, 0, 0.6, 0.85)), sway=0.03)
    for x, z, r in ((0.35, 1.42, 0.75), (-0.62, 1.20, 0.68), (0.95, 0.95, 0.4)):
        cotton((x, 0, z), (r, r, 0.26))


def sage():
    made("Three dry sage pompoms with mustard tips.")
    shrub("a3a886", MUSTARD, None, ((0, 0, 0.6, 0.8), (0.65, 0.2, 0.5, 0.6), (-0.6, 0.25, 0.48, 0.62)))


# ------------------------------------------------------------------ stones
def beanbag(p, shape, c, seams=3, rot=None, thread=OATMEAL, dent=0.10):
    """A stone sewn from felt gores and filled with rice. It sags where it sits."""
    phase = spread(0, T)
    with at(p, rot):
        n, rows, first = seams * 8, [], len(source.model.active.v)
        inks = []
        for u in (-0.96, -0.80, -0.50, -0.12, 0.28, 0.62, 0.86, 0.97):
            line = []
            for j in range(n):
                a = T * j / n
                pinch = 0.075 * max(0, cos(seams * a)) ** 10
                lump_ = dent * (0.6 * sin(2 * a + phase) * (1 - u * u) + 0.4 * cos(3 * a - phase + u * 2))
                q = sqrt(1 - u * u) * (1 + lump_ - pinch) * (1.10 if u < -0.3 else 1)
                line.append((q * shape[0] * cos(a), q * shape[1] * sin(a), shape[2] * (u if u > -0.6 else -0.6 + (u + 0.6) * 0.25)))
                inks.append(tone(c, (0.80 + 0.13 * (u + 1)) * (0.80 if pinch > 0.03 else 1)))
            rows.append(line)
        skin(rows, "f" + c)
        local_tint(inks + inks[:n] + inks[-n:], first)
        for s in range(seams):
            a = T * s / seams
            for k in range(9):
                u = -0.45 + k * 0.155
                q = sqrt(1 - u * u) * (1.045 if u < -0.3 else 0.975) * (1 + dent * (0.6 * sin(2 * a + phase) * (1 - u * u) + 0.4 * cos(3 * a - phase + u * 2)))
                w = 0.085 / max(q, 0.3)
                stick((q * shape[0] * cos(a - w), q * shape[1] * sin(a - w), shape[2] * u), (q * shape[0] * cos(a + w), q * shape[1] * sin(a + w), shape[2] * (u + 0.03)), 0.030 * max(shape), "w" + thread, n=5)
        hull_ = [world_point((shape[0] * 0.9 * cos(a) * sqrt(1 - u * u), shape[1] * 0.9 * sin(a) * sqrt(1 - u * u), shape[2] * max(u, -0.6))) for u in (-0.9, -0.3, 0.4, 0.95) for a in [T * j / 8 for j in range(8)]]
        source.model.info.setdefault("solids", []).append(hull_)


def stones(text, *bags):
    made(text)
    for b in bags:
        beanbag(*b)


def erratic():
    stones("Sewed the boulder from three gores of grey felt and filled it with rice.", ((0, 0, 1.0), (2.15, 1.95, 1.9), "8f8b8a", 3))


def lichen():
    stones("Two felt beanbags, one leaning on the other, with moss pompoms in the join.", ((-0.3, 0, 0.9), (1.75, 1.6, 1.6), "9a958c", 3), ((1.25, 0.3, 0.45), (0.95, 0.9, 0.8), "7f7b7c", 3))
    for x, y, z, r in ((0.75, -0.55, 0.65, 0.28), (0.95, -0.35, 1.0, 0.22), (-0.6, 0.2, 2.42, 0.34)):
        pompom((x, y, z), (r, r, r * 0.7), dyed(MOSS), 40, 0.5)


def split():
    stones("Three sizes of felt pebble in stone, slate and oatmeal, set down like a family.", ((-0.75, 0, 0.95), (1.6, 1.5, 1.65), "a49a8c", 3), ((1.35, -0.2, 0.55), (1.15, 1.1, 1.0), "7c7f88", 3), ((0.55, -1.25, 0.25), (0.6, 0.55, 0.45), "d3c6ac", 3))


def mossy():
    stones("A long low cushion of grey felt with a knitted moss blanket thrown over one end.", ((0, 0, 0.45), (2.45, 1.55, 1.0), "8a8782", 4))
    source.model.info.setdefault("solids", [])
    first = len(source.model.active.v)
    ell((-0.95, 0, 0.72), (1.45, 1.40, 0.86), "k" + MOSS, n=20, m=10)
    socket("Step_01", (0.6, 0, 1.38))


TREES = {
    730: felt_fir, 731: bobble_spruce, 732: brush_pine, 733: leaning_felt, 734: cotton_fir, 735: flag_felt, 736: brush_grove,
    737: apples, 738: pears, 739: lemons, 740: oranges, 741: oak, 742: maple, 743: beech, 744: willow, 745: birches, 746: poplar, 747: cherry,
    750: cypress, 751: stone_pine, 752: olive, 753: plane, 756: acacia, 757: baobab,
    760: hedge, 761: berry_bank, 762: blueberry, 763: raspberry, 764: juniper, 766: rhododendron, 767: broom, 770: topiary, 773: frosted, 774: sage,
    802: erratic, 803: lichen, 804: split, 816: mossy,
}
