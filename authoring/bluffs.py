"""Terrain that connects to other cliff sections and the existing roads."""

from outcrop import *
from conifers import spray


def berm(curve):
    z = 4.596
    n = 12 if curve else 14

    def frame(t):
        if curve:
            a = t * P / 2 - P / 2
            return rad(a, 7.22), rad(a + P / 2), rad(a + P)
        return V((12 * t - 6, 0, 0)), V(X), V(Y)

    def point(t, y, h):
        center, right, back = frame(t)
        return center + back * y + V(Z) * h

    for t, port in [(0, "EdgeIn"), (1, "EdgeOut")]:
        p = point(t, 0, z)
        socket(port, p)
        socket(port + "Axis", p + frame(t)[1])
    note(edge_height=z, edge_width=3.61)
    wall = []
    green = []
    for i in range(n + 1):
        t = i / n
        f = sin(P * t)
        y = -1.738 + 0.076 * sin(t * 13.71) * f + 0.113 * f * sin(i * 2.498)
        h = 4.016 + 0.157 * f * cos(i * 2.481)
        # Looking along the tangent, the local rear direction and Z make a right hand frame.
        foot = [
            (-1.879, -0.253),
            (1.928, -0.253),
            (1.686, h + 0.083),
            (y + 0.121, h + 0.083),
            (y + 0.137, h - 0.323),
            (-1.569 + 0.191 * f * sin(i * 1.509), 1.143),
        ]
        turf = [
            (y, h - 0.218),
            (1.708, h - 0.218),
            (1.923, z - 0.133),
            (1.814, z),
            (y - 0.004, z),
            (y - 0.246, z - 0.197),
            (y - 0.237, h + 0.04),
        ]
        wall.append([point(t, u, v) for u, v in foot])
        green.append([point(t, u, v) for u, v in turf])
        if i:
            collision(
                [wall[j][k] for j in (i - 1, i) for k in (0, 1)]
                + [green[j][k] for j in (i - 1, i) for k in (3, 4)]
            )
    skin(wall, "Q827369", flat=True)
    first = len(source.model.active.v)
    skin(green, "U809733")
    local_tint(
        [
            vary(col, 0.081)
            for i in range(n + 3)
            for col in (
                "554624",
                "785735",
                "79a036",
                "9dbd48",
                "96b637",
                "789533",
                "65802c",
            )
        ],
        first,
    )
    for i in range(9):
        t = (i + 0.5) / 9
        loc, x, back = frame(t)
        a = atan2(x.y, x.x)
        high = spread(2.561, 3.827)
        if curve:
            high += 0.615 * sin(P * t)
        # Thin discontinuous joints continue underneath the sod.
        with at(loc, (0, 0, a)):
            crag(
                (0.037, -1.43, high * 0.422),
                (
                    0.681 if i in (0, 8) else spread(0.721, 1.299),
                    spread(0.814, 1.416),
                    high * 0.614,
                ),
                vary("958779"),
                (spread(-0.047, 0.063), spread(-0.267, 0.193), spread(-0.085, 0.192)),
                n=6,
                polish=0.21,
                veins=[((0.097, 0.039, 1), -0.016, 0.071, "9e9384")],
                apex=(0.119, 0.084),
            )
            angle = spread(-0.236, 0.215)
            crag(
                (-0.178, -1.682, 3.513),
                (0.691 if i in (0, 8) else 1.116, 0.914, 0.749),
                vary("c0a884"),
                (0, angle, 0.049),
                n=7,
                polish=0.162,
                veins=[((-0.127, 0.036, 1), 0.027, 0.093, "917665")],
                cap=0.286,
            )
            for j in range(3):
                p = V((spread(-0.493, 0.493), spread(-2.908, -2.226), 0.131))
                chips(
                    p,
                    (0.514, 0.373, 0.394),
                    vary("937759", 0.158),
                    (0.147, 0.061, 0.151 * i),
                )
            if i in (2, 5, 6):
                crag(
                    (0.043, -2.059, 0.271),
                    (1.222, 0.991, spread(0.613, 1.343)),
                    vary("9c8467"),
                    (0.141, -0.134, 0.243),
                    n=7,
                    solid=False,
                    cap=0.376,
                )
            if i in (1, 4, 7):
                bunch((0, -2.671, 0), 0.416, 0.812, "74943e", 12)
        for j in range(2):
            p = point(t + spread(-0.034, 0.036), spread(-1.381, -0.692), z)
            bunch(p, 0.293, 0.381, "91ab32", 9)
        if not curve or i in (0, 1, 7, 8):
            continue
        t0 = point(t, 1.131, z + 0.346)
        crag(
            t0,
            (0.917, 1.417, spread(1.12, 2.371)),
            vary("998979"),
            (0.106, -0.187, a),
            n=7,
            polish=0.083,
            apex=(-0.213, 0.189),
        )
    for i, t in enumerate(
        (0.128, 0.357, 0.405, 0.758, 0.821) if curve else (0.219, 0.418, 0.513, 0.811)
    ):
        p = point(t, -1.481, 4.313)
        _, across, into = frame(t)
        for k in range(4):
            knee = p + across * spread(-0.459, 0.487) - into * 1.017
            b = knee - into * 0.383 - V(Z) * 0.386
            end = (
                knee
                + across * spread(-0.314, 0.434)
                - into * 0.391
                - V(Z) * spread(0.671, 2.537)
            )
            tube([p, knee, b, end], [0.044, 0.041, 0.027, 0.016], "65712b", 5)
            cloud(knee, (0.337, 0.381, 0.216), vary("76982f"), order=7, facets=3)
            for j in range(7):
                u = b.lerp(end, j / 6)
                leaves(u, rad(j, 1, -0.31), 0.237, 0.091, "90af37", 4)


def green_edge():
    edit(
        "Cut a twelve-metre grassy brink with a level top and a stepped soil return over broken sandstone. Kept a walking line clear between the tufted verge and the rear. Matched the profile and tangent at both ends to the alpine corner."
    )
    berm(False)


def alpine_elbow():
    edit(
        "Turned the grass brink through ninety degrees around a continuous outer face. Raised a second line of rocky teeth along the inside of the turn. Short creepers fall over the lip. The level walking surface joins the straight section at either end."
    )
    berm(True)


def mountain_shelf():
    edit(
        "Widened the shelf to seat a full twelve-metre lane above the ravine. Stepped a cracked granite wall back from the wheels and set bank stones under the exposed lip. The Shelf marker gives the centre and elevation of the road surface."
    )
    # Deck datum and directions are the same as a sideways straight in the routes book.
    z = 3.627
    y = -1.719
    socket("Shelf", (0, y, z))
    socket("ShelfIn", (6, y, z))
    socket("ShelfOut", (-6, y, z))
    note(road_seat=[626, 90], seat_width=6.886)
    # A ledge at the lower surface of the road base, with no upward projections.
    top = z - 0.361
    edges = []
    for x in (-6, 6):
        edges.append(
            [
                (x, y - 3.341, -0.12),
                (x, y + 4.397, -0.12),
                (x, y + 4.229, top),
                (x, y - 3.517, top),
                (x, y - 3.637, top - 0.177),
            ]
        )
    skin(edges, "Q997d60", flat=True)
    collision(edges[0] + edges[1])
    for i, x in enumerate(row(6, 2.235)):
        h = spread(7.674, 10.741) + 1.17 * sin(i * 1.218)
        crag(
            (x, 4.747, h * 0.413),
            (spread(1.577, 2.264), 2.154, h * 0.575),
            vary("847974"),
            (-0.083, spread(-0.093, 0.104), 0.129),
            n=7,
            apex=(spread(-0.18, 0.196), 0.077),
            cap=0.211,
            veins=[
                (
                    (-0.098, 0.028, 1),
                    (0.179 * x + 6.94 - h * 0.413) / (h * 0.575),
                    0.046,
                    "c2ad95",
                )
            ],
        )
        crag(
            (x, 3.176, 4.214),
            (1.741, 1.013, spread(0.944, 2.752)),
            vary("9f907d"),
            (0.128, 0.12, 0.073),
            n=7,
            cap=0.361,
        )
        crag(
            (x, y - 3.289, 1.169),
            (1.644, 1.071, spread(1.417, 1.837)),
            vary("856b52"),
            (0.0, 0.046, 0.058),
            n=6,
            cap=0.369,
        )
        if i in (0, 2, 3, 4):
            crag(
                (x, 2.959, 3.15),
                (1.334, 0.916, 1.309),
                vary("997c61"),
                (0, 0.112, 0.154),
                n=7,
                cap=0.427,
            )
        for j in range(4):
            pos = (x + spread(-0.957, 0.864), y - spread(3.779, 4.682), 0.193)
            chips(pos, (0.551, 0.466, 0.592), vary("9f8969"), (0, 0.213, j))


def passage(id, width, height):
    socket("Passage")
    socket("PassageIn", (0, -6, 0))
    socket("PassageOut", (0, 6, 0))
    note(road_seat=[id, 0], opening=[width, height])


def arch_core(outline, depth, c):
    """Bridge a natural opening with an uneven vaulted roof. Each slice has
    its own convex hull so rays and vehicles can pass underneath the span."""
    skin0 = []
    for x, z, t in outline:
        w = depth * spread(0.851, 1.104)
        dx = spread(-0.162, 0.17)
        skin0.append(
            [
                (x, -w * 0.735, z),
                (x, w * 0.671, z + 0.083),
                (x, w, z + t * 0.239),
                (x + dx, w * 0.937, z + t * 0.796),
                (x + dx, w * 0.611, z + t),
                (x + dx, -w * 0.421, z + t),
                (x, -w, z + t * 0.672),
                (x, -w * 0.941, z + t * 0.266),
            ]
        )
        if len(skin0) > 1:
            collision(skin0[-2] + skin0[-1])
    k = len(source.model.active.v)
    skin(skin0, "Q" + c, flat=True)
    grade(
        k,
        lambda p: tone(
            c, 0.811 + 0.221 * min(1, max(0, (p.z - 4.216) / 4.873)) + 0.045 * sin(p.x)
        ),
    )


def rock_window():
    edit(
        "Chiselled a long granite window slightly off centre, with a shallow vaulted throat, one leaning pier and a higher wall on the west. Clumped alpine turf along the broken crest. Fitted a standard gravel road through the clear span."
    )
    passage(626, 7.173, 4.152)
    outline = [
        (-6.263, 3.394, 4.312),
        (-4.199, 4.655, 3.492),
        (-3.088, 5.806, 2.931),
        (-1.989, 6.041, 2.843),
        (0.461, 6.423, 2.402),
        (1.889, 6.318, 2.101),
        (3.383, 5.372, 2.631),
        (4.073, 4.769, 3.277),
        (6.227, 3.583, 4.371),
    ]
    arch_core(outline, 2.34, "a29482")
    for j, s in enumerate(sides):
        for k in (0, 1):
            p = (s * (6.28 + 0.161 * j), k * 2.079 - 1.139, 3.056 + 0.053 * k)
            crag(
                p,
                (2.126, 2.016, 4.02 - j * 0.567),
                vary("988979"),
                (0.063, -s * 0.074, 0.021),
                n=8,
                cap=0.191,
                heel=0.147,
                apex=(s * 0.166, -0.088),
                veins=[((0.169, -0.036, 1), 0.291, 0.063, "bdb2a1")] if j == 0 else [],
                rough=0.052,
            )
        crag(
            (s * 6.578, 0.059, 6.402),
            (2.546, 2.36, spread(2.077, 2.846)),
            vary("a89986"),
            (0, -s * 0.14, 0.17),
            apex=(-s * 0.331, 0.033),
        )
        for k in range(5):
            a = spread(1.376, 4.718)
            loc = (
                s * spread(5.391, 7.981),
                spread(-3.407, -1.834),
                spread(0.297, 0.941),
            )
            crag(
                loc,
                (1.091, 0.934, spread(1.021, 2.479)),
                vary("887669"),
                (0.077, s * 0.224, a),
                n=6,
                cap=0.163,
            )
        for k in range(8):
            t = V((s * spread(4.356, 8.41), spread(-3.983, 2.992), 0.146))
            chips(t, (0.621, 0.773, 0.518), vary("957b65"), (0.37, 0.167, k))
            if k in (1, 5):
                bunch((t.x, t.y, 0), 0.451, 0.681, "91a633", 11)
    # One side still bears the head of a fractured ridge. The warm right abutment
    # is lower and undercut where the river once ran through it.
    for k, (x, y, z, w, d, h, roll) in enumerate(
        [
            (-7.24, -1.25, 6.08, 2.268, 1.947, 4.268, -0.213),
            (-8.378, -0.72, 3.107, 2.246, 2.632, 3.817, -0.289),
            (-5.757, -2.096, 5.137, 1.263, 1.534, 2.771, 0.093),
            (-4.99, -2.157, 6.647, 1.29, 1.048, 1.716, 0.471),
            (5.16, -1.386, 5.077, 1.414, 1.632, 1.631, -0.349),
            (6.317, -2.153, 1.036, 1.979, 1.919, 1.831, -0.188),
            (4.486, -2.074, 6.647, 1.519, 1.061, 0.944, -0.314),
        ]
    ):
        crag(
            (x, y, z),
            (w, d, h),
            vary("a2907a"),
            (0.016, roll, 0.168),
            n=8,
            apex=(spread(-0.313, 0.233), 0.093),
            cap=0.281,
            veins=[((-0.116, 0.139, 1), -0.234, 0.055, "bcb09d")] if k < 2 else [],
        )
    crest = probe()
    for x, y, w, d in [
        (-7.19, -0.916, 1.487, 1.238),
        (-2.461, -0.221, 2.238, 1.418),
        (-0.419, -0.484, 1.814, 1.546),
        (1.422, 0.613, 1.817, 1.173),
        (4.72, -0.91, 1.297, 1.171),
        (5.946, -1.02, 1.457, 1.192),
    ]:
        knoll(crest, x, y, w, d, 0.231, vary("88ae38"))
    topsoil = probe()
    for x, y in [
        (-1.882, -0.881),
        (0.14, -0.347),
        (4.641, -0.947),
        (5.389, -1.434),
        (-2.351, -1.251),
        (-7.237, -0.861),
    ]:
        p, n = topsoil((x, y, 17), (0, 0, -1))
        if p is not None:
            bunch(p - V(Z) * 0.026, 0.404, 0.579, "adc443", 9, terrain=topsoil)
    for x, z in [
        (-7.213, 5.621),
        (-6.72, 5.832),
        (-6.22, 5.71),
        (4.79, 6.179),
        (-3.947, 7.63),
    ]:
        p, n = crest((x, -6, z), Y)
        if p is None:
            continue
        for k in range(3):
            b = p + V((spread(-0.414, 0.399), -0.177, -0.411))
            e = b + V((spread(-0.221, 0.417), -0.114, -spread(0.612, 1.514)))
            tube([p + V(Y) * 0.07, p, b, e], [0.041, 0.039, 0.028, 0.012], "776236", 5)
            for j in range(7):
                leaves(
                    b.lerp(e, j / 6),
                    rad(j, 0.751, -0.511),
                    0.242,
                    0.099,
                    vary("789837"),
                    4,
                )


def stairs():
    edit(
        "Chipped the lower shelf of a basalt flow into seventeen walkable terraces at even rise. Kept a clear landing on each tread. Longer broken columns rise along one flank, while loose blocks at the opposite toe are low enough to see over."
    )
    for j in range(17):
        x = 0.718 * (j - 8)
        h = 0.216 * (j + 1)
        for y in (-0.368, 0.368):
            # Broad top, precise pitch and flat cap along the travel line.
            z = h * 0.5 - 0.081
            crag(
                (x, y, z),
                (0.438, 0.53, h * 0.5 + 0.081),
                vary("676579"),
                n=7,
                rough=0.019,
                cap=0.052,
                heel=0.075,
                shift=0.011,
                phase=0,
            )
        # Continuous central tread over the inner joint.
        crag(
            (x, 0, h - 0.131),
            (0.398, 0.448, 0.131),
            "7c7c8c",
            n=8,
            rough=0.034,
            shift=0.02,
            cap=0.118,
        )
        landing((x, 0, h), 0.216)
        flute(
            (x, 1.249),
            0.723,
            h + spread(0.418, 1.761),
            vary("585765"),
            -0.171,
            (0.084, 0.133),
        )
        if j % 3:
            flute(
                (x, -1.01),
                0.597,
                h * spread(0.596, 0.966),
                vary("504859"),
                -0.081,
                (0.104, 0.017),
            )
    for j in range(16):
        p = V((spread(-6.091, 5.923), spread(-2.071, -1.119), 0.051))
        chips(p, (0.436, 0.321, 0.315), vary("5e5f64"), (0.174, 0.226, j))
    note(stair_rise=0.216, stair_run=0.718)


def canyon_window():
    edit(
        "Spanned the desert track with a narrow red sandstone bridge. Cut a tall flat-sided throat between flared abutments, stepped back the caprock and left a high balancing boulder on the larger shoulder."
    )
    passage(630, 7.496, 5.184)
    arch_core(
        [
            (-6.871, 4.716, 3.669),
            (-4.294, 5.987, 2.184),
            (-2.0, 6.931, 1.831),
            (1.048, 6.761, 1.837),
            (3.927, 6.091, 2.562),
            (6.357, 3.992, 4.472),
        ],
        2.149,
        "cc6236",
    )
    for side in sides:
        for j, (z, w, d, h, color) in enumerate(
            [
                (0.91, 3.221, 4.286, 1.414, "b65530"),
                (2.384, 2.764, 3.667, 1.286, "b94b26"),
                (3.979, 2.264, 3.11, 1.293, "cf663d"),
                (5.01, 2.179, 3.011, 0.523, "e2874e"),
                (5.716, 2.379, 3.148, 0.433, "b64d2c"),
                (6.75, 2.931, 3.262, 1.036, "cf6233"),
                (7.973, 3.017, 3.265, 0.712, "e78042"),
                (8.88, 2.876, 3.03, 0.584, "eda056"),
            ]
        ):
            x = side * (w + 4.641 - 0.076 * j)
            shelfstone(
                (x, 0.113 * side, z),
                (w, d, h),
                vary(color, 0.037),
                0.178 * side,
                0.112,
                0.031 * sin(j),
            )
        shelfstone(
            (8.641 * side, -2.419, 2.746),
            (1.772, 1.719, 3.216),
            "b94b26",
            0.281,
            0.07,
            0.131,
        )
        shelfstone(
            (8.641 * side, -2.319, 5.941),
            (2.046, 1.734, 0.767),
            "dd7542",
            0.218,
            0.163,
            0.138,
        )
        for i in range(17):
            w = spread(0.311, 0.816)
            t = V((side * spread(5.128, 9.537), spread(-4.742, 3.461), 0.121))
            chips(t, (w, w * 0.914, w * 0.736), vary("c16132"), (0.217, 0.381, i))
    shelfstone(
        (0.107, 0.341, 8.697), (6.397, 2.146, 0.828), "cd6435", 0.218, 0.037, -0.046
    )
    shelfstone(
        (0.471, 0.791, 9.626), (4.391, 1.866, 0.426), "ee9755", -0.057, 0.091, 0.062
    )
    crag(
        (-7.016, 0.942, 9.747),
        (1.601, 1.573, 1.073),
        "bc5936",
        (0.167, 0.182, 0.332),
        cap=0.371,
    )
    shelfstone(
        (-7.189, 0.941, 10.921), (2.19, 1.63, 0.51), "ed9c59", -0.033, 0.094, 0.142
    )


def mesa():
    edit(
        "Cut an asymmetric mesa with a narrow shoulder and exposed horizontal beds. Continued buff and red bands around the different faces, undercut the hanging cornice and reserved a flat landing on the crown."
    )
    strata = [
        (1.096, 1.481, 7.321, 5.461, "b96238"),
        (3.029, 0.991, 6.574, 5.012, "c84e29"),
        (4.584, 1.022, 6.41, 4.962, "d3743a"),
        (5.857, 0.496, 6.616, 5.177, "e78748"),
        (6.813, 0.827, 5.918, 4.914, "a63b21"),
        (8.047, 1.07, 5.274, 4.366, "c94723"),
        (9.591, 0.648, 5.899, 4.512, "e58546"),
    ]
    for x, y, f in (
        (-0.681, 0.317, 1.0),
        (4.912, -0.196, 0.648),
        (-3.473, -2.121, 0.526),
    ):
        h = 1 if f == 1 else f + 0.318
        for i, (z, t, w, d, c) in enumerate(strata):
            if i > 5 and h < 0.9:
                continue
            ux = x + 0.127 * i * f
            shelfstone(
                (ux, y, z * h),
                (w * f, d * f, t * h),
                vary(c, 0.067),
                -0.183,
                0.141,
                0.021 * i,
            )
    # Talus cones and harder vertical ribs remain on the exposed face.
    for i in range(9):
        x = spread(-5.442, 5.818)
        y = spread(-5.719, -4.311)
        h = spread(2.448, 5.716)
        w = spread(0.571, 1.227)
        crag(
            (x, y, h * 0.379),
            (w, 0.938, h * 0.607),
            vary("b5552c", 0.163),
            (0.091, 0.071, 0.079),
            7,
            apex=(0.27, 0.161),
            cap=0.281,
            veins=[((0.119, 0.244, 1), 0.37, 0.049, "d3915f")],
        )
        if i % 2:
            chips((x, y - 1.016, 0.196), (0.816, 0.691, 0.667), vary("bc5e35"))
    for i in range(12):
        a = i * 2.399
        dim = spread(0.7, 1.893)
        p = V((7.22 * cos(a), 4.56 * sin(a), 0.631))
        crag(
            p,
            (dim, dim * 0.881, dim * 1.046),
            vary("c35f37"),
            (0, 0.347, a),
            n=7,
            cap=0.357,
        )
    crag(
        (-0.212, 0.04, 10.386),
        (6.107, 4.387, 0.617),
        "e19252",
        n=11,
        rough=0.097,
        shift=0.031,
        cap=0.333,
        heel=0.287,
        veins=[((-0.046, 0.022, 1), -0.39, 0.143, "f7ab60")],
    )
    landing((0, 0, 11.003), 2.281)
    for i in range(11):
        p = V((spread(-6.42, 6.516), spread(-6.236, -4.206), 0.22))
        chips(p, (0.581, 0.632, 0.474), vary("ae4830"), (0.074, -0.164, i))


def hoodoos():
    edit(
        "Staggered four narrow hoodoos at different heights. Wind eats into the soft red beds, leaving ledges and tapering talus skirts under slanting beds of hard, pale sandstone."
    )
    for j, (x, y, h, r) in enumerate(
        [
            (-3.297, -0.264, 6.873, 1.381),
            (0.152, 1.068, 9.818, 1.427),
            (2.961, -0.219, 7.116, 1.164),
            (-0.353, -1.274, 3.843, 1.237),
        ]
    ):
        with at(
            (x, y, 0),
            (0.043 * cos(j * 2.051), 0.093 * sin(2.39 * j - 0.066), 0.43 * j),
            (r, r, h),
        ):
            crag(
                (0, 0, 0.144),
                (1.433, 1.262, 0.208),
                "b45631",
                n=7,
                cap=0.361,
                shift=0.161,
            )
            crag(
                (-0.016, 0.083, 0.476),
                (0.776, 0.81, 0.319),
                "b74527",
                n=8,
                apex=(-0.19, 0.063),
                cap=0.336,
                veins=[((-0.157, 0.02, 1), -0.319, 0.146, "d76b38")],
            )
            shelfstone(
                (0.049, 0.043, 0.611), (0.814, 0.769, 0.066), "dc723b", 0.287, 0.061
            )
            crag(
                (-0.06, 0.0, 0.776),
                (0.604, 0.691, 0.163),
                "b84c2d",
                n=9,
                rough=0.16,
                cap=0.371,
                veins=[(Z, 0.076, 0.217, "96331c")],
            )
            shelfstone(
                (-0.073, 0.03, 0.91), (0.799, 0.764, 0.064), "df7638", -0.314, -0.146
            )
            shelfstone(
                (-0.133, 0.011, 0.986),
                (1.09 + 0.128 * j, 1.056, 0.068 + 0.017 * j),
                "eda259",
                -0.241 + 0.158 * j,
                0.177,
                0.136,
            )
            for i in range(5):
                c = spread(0.211, 0.513)
                crag(
                    rad(i * 2.4, 1.027, 0.079),
                    (c, c * 0.831, 0.171),
                    vary("c76537"),
                    n=6,
                    solid=False,
                    cap=0.236,
                )


def stack_at_sea():
    edit(
        "Gouged a tide notch into a leaning slate sea stack, darkened the shoe below the high-water line and chalked the nesting ledges. Fitted a few small banks of mussels into the intertidal cracks."
    )
    socket("Waterline", (0, 0, 0.86))
    note(waterline=0.86)
    for j, (x, y, w, d, h) in enumerate(
        [
            (-2.476, 0.131, 1.216, 1.913, 4.812),
            (-0.181, 0.427, 2.132, 2.41, 9.62),
            (2.246, 0.0, 1.497, 1.714, 6.512),
            (3.689, 0.57, 0.821, 1.37, 2.263),
        ]
    ):
        crag(
            (x, y, 0.349),
            (w, d, 1.166),
            "425063",
            n=8,
            cap=0.361,
            veins=[(Z, 0.483, 0.116, "486856")],
        )
        crag(
            (x, y, 1.276),
            (w * 0.767, d * 0.731, 1.136),
            "394356",
            n=8,
            rough=0.067,
            cap=0.237,
        )
        veins = [
            ((-0.296, 0.072, 1), -0.269, 0.056, "7f8a94"),
            ((-0.296, 0.072, 1), -0.101, 0.027, "9e9b98"),
        ]
        crag(
            (x, y, 1.736 + (h - 1.736) * 0.456),
            (w, d, (h - 1.736) * 0.587),
            "616b7b",
            (0.042, -0.118, 0.226),
            7,
            True,
            0.084,
            veins,
            apex=(0.136, 0.073),
            rough=0.144,
            cap=0.203,
            heel=0.101,
        )
    pick = probe()
    for j in range(28):
        x = spread(-2.78, 3.842)
        hit, n = pick((x, -6, spread(0.479, 1.49)), Y)
        if hit is None:
            continue
        with at(hit, axes(n)):
            for i in range(5):
                p = rad(i * 2.399, 0.112, 0.013)
                ell(
                    p,
                    (0.076, 0.124, 0.081),
                    vary("1f303b"),
                    (0, 0.317, i * 0.64),
                    n=6,
                    m=4,
                )
    for j in range(14):
        x = spread(-2.793, 3.186)
        hit, n = pick((x, spread(-1.661, 1.726), 14), (0, 0, -1))
        if hit is None or hit.z < 3.166 or n.z < 0.761:
            continue
        with at(hit, axes(n)):
            crag(O, (0.624, 0.467, 0.108), "c4c1af", n=6, solid=False)
            leaves(O, rad(j, 0.571, 0.816), 0.312, 0.071, "aec563", 6)


def cavern():
    edit(
        "Opened a real cave in place of the solid black mouth. Set a parking marker inside the vaulted chamber with room for Bluebell and the tall cake. Drips and pale stalactites gather beyond the vehicle envelope."
    )
    socket("Mouth", (0, -4.758, 0.0))
    socket("Park", (0, -0.387, 0.0))
    note(cave_space=[3.34, 3.433, 6.412])
    arch_core(
        [
            (-4.452, 3.267, 3.74),
            (-2.718, 4.018, 3.617),
            (-1.583, 4.812, 3.411),
            (0.734, 5.337, 3.529),
            (2.586, 4.364, 3.443),
            (4.528, 3.516, 3.717),
        ],
        4.619,
        "796b62",
    )
    for side in sides:
        for j, y in enumerate((3.517, 0.731, -2.436)):
            crag(
                (side * 4.436, y, 2.861),
                (1.826, 2.138, 3.747),
                vary("73645c"),
                (0.014, 0.021, -0.18 * side),
                n=8,
                rough=0.067,
                cap=0.314,
                veins=[((0.176, -0.136, 1), 0.376, 0.034, "a48676")],
            )
        crag(
            (side * 4.208, -3.979, 1.921),
            (1.876, 1.423, 2.937),
            "887566",
            n=7,
            apex=(0.216, 0.131),
        )
        for i in range(9):
            h = spread(0.163, 0.473)
            chips(
                (side * spread(2.368, 5.535), spread(-5.492, -3.453), 0.097),
                (h, h * 0.86, h * 0.719),
                vary("7a614e"),
                (0.174, 0.312, i),
            )
    for j, x in enumerate(row(3, 3.54)):
        crag(
            (x, 4.949, 3.209),
            (2.749, 1.39, 4.126),
            vary("534641"),
            (0.04, 0.142, 0.0),
            n=7,
            rough=0.07,
        )
    roof = probe()
    for j in range(25):
        x = spread(-2.12, 2.012)
        y = spread(-3.413, 2.609)
        hit, n = roof((x, y, 0.411), Z)
        if hit is None:
            continue
        h = spread(0.221, 1.19)
        if hit.z - h < 3.642:
            continue
        crystal(
            hit + V(Z) * 0.197,
            (0.014, 0.0, -1),
            spread(0.107, 0.241),
            h,
            vary("635148"),
            "c4a288",
            n=7,
            tip=0.357,
            opaque=True,
        )
    for i in range(4):
        t = V((spread(-3.261, 3.694), spread(-3.45, 2.13), 13))
        q, n = roof(t, (0, 0, -1))
        if q is not None:
            crag(q, (1.924, 1.706, 1.163), vary("947f69"), n=7, cap=0.526)


def knoll(pick, x, y, w, d, h, col):
    n = 19
    heights = [
        (-0.42, 0.74),
        (-0.026, 1),
        (0.09, 0.987),
        (0.756, 0.626),
        (0.901, 0.327),
        (1, 0.12),
    ]
    rings = []
    inks = []
    shape = [spread(0.82, 1.123) for _ in range(n)]
    for z, ratio in heights:
        line = []
        for j in range(n):
            a = j * T / n
            u = ratio * shape[j]
            p, no = pick((x + w * cos(a) * u, y + d * sin(a) * u, 17), (0, 0, -1))
            if p is None:
                return
            line.append(p + V(Z) * h * z)
            inks.append(vary(mix("615028", col, min(1, 0.659 + 0.766 * z))))
        rings.append(line)
    start = len(source.model.active.v)
    skin(rings, "U" + col)
    local_tint(inks + inks[:n] + inks[-n:], start)


def serac_wall():
    edit(
        "Built a glacier front of overlapping, forward-leaning towers. Cut blue strata through the ice, undercut the fresh snow lip and broke off splinters at the foot. Thick solid ice blocks stop a vehicle at the toe."
    )
    for j, x in enumerate(row(8, 1.938)):
        h = 5.172 + 1.62 * sin(0.846 * j) + spread(0.374, 2.271)
        y = spread(-0.41, 0.41)
        planes = fracture(7, 0.151, 0.181, 0.087, 0.056, (0.127, -0.046))
        veins = [
            ((-0.13, 0.14, 1), -0.078, 0.043, "578dad"),
            ((-0.133, 0.145, 1), 0.036, 0.117, "a4e2e9"),
            ((0.233, -0.137, 1), -0.519, 0.023, "5e91b2"),
        ]

        def hue(p, n, c):
            return mix(c, "e3f9ff", max(0, p.z * 0.681))

        hew(
            (x, y, 0.421 * h),
            (1.409, 1.741, 0.577 * h),
            "6abbd6",
            planes,
            (0.074, spread(-0.083, 0.071), 0.097),
            veins,
            polish=0.079,
            shade=hue,
        )
        crag(
            (x + 0.081, y - 0.573, h - 0.011),
            (1.676, 2.233, 0.639),
            vary("e6f6fe", 0.031),
            (0.081, 0.126, 0.042),
            cap=0.526,
            rough=0.091,
            polish=0.77,
        )
        for k in range(4):
            p = V((x + spread(-0.693, 0.697), y - spread(1.416, 2.039), h + 0.053))
            crystal(
                p,
                (0.039, -0.069, -1),
                spread(0.09, 0.221),
                spread(0.941, 2.161),
                vary("79b3d5"),
                "c1ebf6",
                n=6,
                tip=0.271,
            )
    for i in range(14):
        p = V((spread(-7.331, 7.331), spread(-2.143, -1.418), 0.017))
        crag(
            p,
            (0.8, 0.913, spread(1.146, 3.871)),
            "82c0d9",
            (0.154, spread(-0.438, 0.276), 0.085),
            n=6,
            apex=(0.181, -0.116),
            cap=0.331,
        )
        p.y -= 0.951
        chips(p, (0.46, 0.374, 0.371), vary("9dd4e6"), (0.092, -0.231, i))


def drape(p, w, d, h, lean, c, snowline, folds):
    """A felt sheet dropped over a pole. The folds fall as ridges, the snow is a second sheet."""
    turn = spread(0, T)
    drop = [spread(0.80, 1.18) for _ in range(folds)]

    def fold(a):
        t = ((a + turn) / T * folds) % folds
        i = int(t)
        f = t - i
        crest = abs(2 * f - 1) ** 1.1  # sharp on the ridge, round in the gully
        long = drop[i] if f < 0.5 else drop[(i + 1) % folds]
        return crest, long

    def point(a, u, out=0.0):
        crest, long = fold(a)
        s = max(0, 1 - u)
        # Shoulders: the sheet hangs in steps, steep then slack.
        q = s ** 0.93 * (0.52 + 0.50 * crest * long) + 0.020 * s
        q *= 1 + 0.10 * sin(13 * u + 3 * long + 2 * cos(a)) * s ** 0.5
        q *= 1 + 0.16 * crest * cos(3 * folds * a + 5 * u) * s
        q += out
        return q * cos(a) + lean * u, q * sin(a) + 0.09 * sin(3.1 * u), u - 0.05 * (1 - u) * (1 - crest) + out * 0.6

    with at(p, scale=(w, d, h)):
        n = folds * 8
        angles = [T * (i / n) - turn for i in range(n)]
        levels = [-0.05, 0.08, 0.20, 0.33, 0.46, 0.59, 0.72, 0.84, 0.94, 1.0]
        first = len(source.model.active.v)
        rings = [[point(a, u) for a in angles] for u in levels]
        skin(rings, "f" + c, cap=False)
        low, mid, high = tone(c, 0.70), c, mix(c, "d8cfd2", 0.24)
        inks = []
        for u in levels:
            for a in angles:
                base = mix(low, mid, min(1, max(0, u / 0.33))) if u < 0.33 else mix(mid, high, (u - 0.33) / 0.67)
                inks.append(tone(base, 0.72 + 0.40 * fold(a)[0]))
        local_tint(inks, first)
        collision([q for j in (0, 3, 6, 9) for q in rings[j][::4]])
        if not snowline:
            return
        # Snow: cut with pinking shears, long in the gullies and short on the ridges.
        first = len(source.model.active.v)
        m = n * 2
        rows = []
        shades = []
        for k, v in enumerate((0.0, 0.03, 0.30, 0.62, 0.86, 1.0)):
            line = []
            for i in range(m):
                a = T * i / m - turn
                edge = snowline - 0.17 * (1 - fold(a)[0]) + (0.030 if i % 2 else -0.018)
                u = edge + (1.004 - edge) * v
                line.append(point(a, u, 0.004 if k == 0 else 0.030 * (1 - 0.55 * v)))
                shades.append(tone("e4ebef", (0.70, 1.0, 1.0, 1.0, 1.02, 1.03)[k] * (0.86 + 0.15 * fold(a)[0])))
            rows.append(line)
        skin(rows, "fe4ebef", cap=False)
        local_tint(shades, first)
        # Tacked down with one thread of fat cream yarn.
        tacks = folds * 4
        for i in range(tacks):
            a = T * (i + 0.5) / tacks - turn
            edge = snowline - 0.15 * (1 - fold(a)[0])
            stick(point(a, edge - 0.045, 0.012), point(a, edge + 0.050, 0.036), 0.0105, "w" + "d9b27c", n=4)


def high_peak():
    edit(
        "Made the mountains out of cloth. Each peak is a heavy felt sheet dropped over a pole, so its ridges are folds. The snow is a second sheet cut with pinking shears and tacked down with one fat thread. Four peaks lean on one another over a row of beanbag foothills."
    )
    drape((0, 2.421, 0), 13.6, 11.0, 28.6, -0.17, "746f86", 0.56, 7)
    drape((-11.4, 1.6, 0), 9.0, 8.4, 19.4, 0.15, "80748a", 0.60, 6)
    drape((10.8, 3.9, 0), 11.2, 8.6, 22.6, 0.20, "6a7189", 0.58, 7)
    drape((3.6, -4.2, 0), 8.2, 7.0, 13.6, -0.20, "8a7c86", 0.62, 6)
    # Foothills are the same cloth, thrown lower.
    drape((-14.0, -5.0, 0), 8.0, 6.2, 8.6, 0.1, "8d8590", None, 5)
    drape((-5.0, -6.6, 0), 6.8, 5.2, 6.8, -0.1, "978e97", None, 6)
    drape((13.0, -5.0, 0), 8.4, 6.4, 9.4, 0.1, "857f8c", None, 5)
