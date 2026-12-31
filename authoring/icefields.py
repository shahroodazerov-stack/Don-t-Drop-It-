"""Windblown snow, shore ice and the frozen falls."""

from sonora import field_surface
from outcrop import *


def drift():
    edit(
        "Rolled a shallow snowdrift up to a wind lip and trailed pairs of small tracks across the soft face. Pressed each print into the snow with a blue centre and pale rim. Matched the collision mesh to the depressions."
    )
    # Refine the bands around each print without covering the hillside in small faces.
    tracks = []
    for i in range(9):
        x = -2.842 + i * 0.703
        tracks.extend(
            [
                (x, -0.134, 0.172, 0.077),
                (x + 0.014, 0.132, 0.178, 0.083),
                (x - 0.234, -0.062, 0.087, 0.064),
                (x - 0.353, 0.055, 0.081, 0.064),
            ]
        )
    xs = [-4.329, -4.087, -3.861, -3.592, -3.388]
    xs += sorted(
        v
        for j in range(9)
        for v in [
            -2.842 + 0.703 * j + a
            for a in (
                -0.441,
                -0.36,
                -0.296,
                -0.226,
                -0.154,
                -0.081,
                0.007,
                0.093,
                0.183,
            )
        ]
    )
    xs += [3.117, 3.372, 3.678, 3.914, 4.102, 4.329]
    ys = [
        -1.938,
        -1.721,
        -1.446,
        -1.164,
        -0.886,
        -0.588,
        -0.365,
        -0.24,
        -0.186,
        -0.134,
        -0.089,
        -0.057,
        0,
        0.054,
        0.091,
        0.133,
        0.181,
        0.234,
        0.329,
        0.411,
        0.493,
        0.622,
        0.857,
        1.16,
        1.616,
        1.926,
    ]
    palette = []
    patch = []
    for v in ys:
        line = []
        for x in xs:
            t = x / 4.329
            r = 1 - t * t
            y = (0.253 * sin(1.519 * x) - 0.186 + 0.162 * cos(x * 0.891)) * 0.88
            y += v * (0.346 + 0.722 * sqrt(r))
            if v < 0.352:
                z = 0.5 + 0.5 * sin(P * ((v + 1.938) / 2.29 - 0.5))
            else:
                z = 1 - ((v - 0.352) / 1.598) ** 0.878
            z *= 1 + 0.059 * cos(5 * v - 0.394 * x)
            z = 1.497 * r**0.748 * z * (1 - 0.236 * sin(x + 0.521)) - 0.162
            dist = min(((x - a) / l) ** 2 + ((v - b) / w) ** 2 for a, b, l, w in tracks)
            shadow = max(0, 1 - dist)
            rim0 = max(0, 1 - 3 * abs(dist - 1.157))
            z += 0.025 * rim0 - 0.062 * shadow
            line.append((x, y, z))
            tint = mix(
                "5b9cc6",
                "f6fbff",
                min(1, max(0, 0.08 + z * 0.66 + 0.24 * cos(v * 1.213))),
            )
            palette.append(tone(mix(tint, "6798b7", shadow), 1 + 0.049 * rim0))
        patch.append(line)
    field_surface(patch, palette, "edf7fb")
    shot = probe()
    for i, x in enumerate([-0.614, -1.092, 2.553]):
        p, _ = shot((x, 0.992, 2.133), (0, 0, -1))
        if p is not None:
            for j in range(6):
                d = 2.399 * j
                end = p + rad(d, spread(0.043, 0.228), spread(0.137, 0.389))
                petal(p - V(Z) * 0.028, end, 0.022, vary("b88949"), rad(d), 0.241)


def plough_bank():
    edit(
        "Cut the ploughed side of a snowbank steeply. Left a pale crown, blue compressed bands and a scatter of frozen chunks at the blade line. Joined the cross sections at an eight metre interval for continuous road shoulders."
    )
    interval(8)
    rows = []
    inks = []
    # Rows run along X. The front break and back return follow exactly at the seam.
    profile = [
        (-1.156, -0.169, "7d919a"),
        (-1.104, 0.146, "7094a6"),
        (-1.097, 0.196, "a6c2d0"),
        (-1.038, 0.377, "b5d4e1"),
        (-1.062, 0.424, "8ebcca"),
        (-1.032, 0.592, "aed1dd"),
        (-0.973, 0.648, "c9dee8"),
        (-0.984, 0.892, "bcd6dc"),
        (-1.019, 0.968, "deedf5"),
        (-0.911, 1.195, "f2fcff"),
        (-0.647, 1.379, "f8fdfd"),
        (-0.216, 1.449, "fffefa"),
        (0.267, 1.329, "fffaf6"),
        (0.657, 1.038, "deeaf1"),
        (1.038, 0.601, "bbd5de"),
        (1.414, 0.204, "acc9d1"),
        (1.734, -0.173, "85a5b3"),
    ]
    for k, (y, z, col) in enumerate(profile):
        line = []
        for i in range(25):
            a = T * i / 24
            h = 0.942 + 0.138 * cos(a) + 0.211 * sin(2 * a) + 0.083 * sin(a * 5 + 0.483)
            wall = 0.046 * sin(4 * a + 0.459 * k) + 0.078 * sin(2 * a + 0.271 * k)
            line.append(
                (8 * i / 24 - 4, y + wall, z * h * (1 + 0.082 * cos(3 * a - 0.519 * k)))
            )
            inks.append(tone(col, 0.979 + 0.031 * cos(4 * a - 0.933 * k)))
        rows.append(line)
    field_surface(rows, inks, "d3eafa")
    # A slight inward bow keeps the ends of adjacent banks from sharing a face.
    for s in sides:
        boundary = [V(line[-1 if s > 0 else 0]) for line in rows]
        if s > 0:
            boundary.reverse()
        m = len(boundary)
        k = len(source.model.active.v)
        vs = boundary + [V((3.961 * s, 0.007, 0.383))]
        mesh(vs, [(i, (i + 1) % m, m) for i in range(m)], "c4d9e7")
        local_tint(
            [mix("79a3c1", "eff9ff", min(1, max(0, v.z * 0.689))) for v in vs], k
        )
    for j in range(19):
        x = spread(-3.667, 3.548)
        d = spread(0.072, 0.318)
        crag(
            (x, -1.132 - spread(0.041, 0.415), d * 0.418),
            (1.141 * d, d * 0.922, d * 0.837),
            vary("ccdde3"),
            (spread(-0.236, 0.328), 0.357, -0.229),
            6,
            False,
            0.529,
        )
    for j, s in enumerate([-1, 1]):
        p = V((s * 2.872, -0.787, 0.229))
        e = p + V((s * 0.106, 0.132, 1.791 + 0.142 * j))
        for k in range(7):
            stick(
                p.lerp(e, k / 7),
                p.lerp(e, (k + 1) / 7),
                0.042,
                "dc5232" if k % 2 == 0 else "fbefe0",
                n=8,
            )
        ell(e, 0.051, "9f311d", n=8, m=4)
        socket("Post_" + str(j + 1), e)


def ice_tone(v, n, c):
    if n.z > 0.975:
        return c if v.z < 0.98 else "f5fbff"
    return mix(c, "e4fffb", min(0.672, max(0.0, (v.z - 0.31) * 0.86)))


def floe():
    edit(
        "Broke a floating ice pan into an uneven bevel with a blue waterline and a snow-covered walking surface. Gave the central pan a level landing pad. Left smaller fragments below the rim on its sheltered side."
    )
    socket("Waterline", (0, 0, 0.583))
    top = 0.913
    veins = [
        ((0.031, -0.069, 1), 0.117, 0.213, "529cbb"),
        ((0.017, -0.02, 1), 0.614, 0.065, "c9f5f5"),
        ((-0.017, 0.024, 1), 0.896, 0.225, "ebfafd"),
    ]
    crag(
        (0, 0, 0.397),
        (3.136, 2.683, top - 0.397),
        "89cfde",
        n=12,
        rough=0.134,
        cap=0.197,
        heel=0.083,
        shift=0.048,
        veins=veins,
        shade=ice_tone,
        polish=0.143,
    )
    landing((0, 0, top), 1.356)
    for i in range(7):
        a = [-2.15, -1.816, -1.446, -0.956, 0.46, 0.893, 2.976][i]
        p = rad(a, spread(3.449, 3.783), 0.541)
        scale = spread(0.346, 0.666)
        crag(
            p,
            (scale * 1.317, scale, 0.214 * scale + 0.059),
            "8fd0dd",
            (0.118, 0.226, a + 1.142),
            n=6,
            solid=scale > 0.467,
            cap=0.197,
            heel=0.296,
            shade=ice_tone,
        )
    for j, (x, y, angle) in enumerate(
        [(-1.861, -0.494, 0.233), (-0.617, 1.808, 0.219), (1.778, -0.261, -0.272)]
    ):
        with at((x, y, 0.91), (0, 0, angle)):
            for i in range(3):
                s = spread(0.161, 0.426)
                chips(
                    (spread(-0.166, 0.144), 0.416 * (i - 1), 0.014),
                    (0.341 * s, s, 0.143 * s),
                    "f8faff",
                    (0.142, -0.413, 0.031),
                )


def icicle(p, r, length, drip=False):
    with at(p, None, (r, r, length)):
        curl = spread(-0.311, 0.291)
        tilt = spread(-0.288, 0.287)

        def warp(a, w, z, i):
            t = -z
            w *= 0.957 + 0.112 * cos(3 * a + 0.718) + 0.059 * sin(4 * a + 0.958)
            return (
                cos(a) * w + curl * t,
                sin(a) * w + tilt * t,
                z - 0.019 * cos(3 * a) * w,
            )

        def shade(a, r, z, i):
            c = [
                "eafffc",
                "7bcbdf",
                "64b2d4",
                "a0eafa",
                "5cb5d8",
                "8bd1ec",
                "abf1ff",
                "a2d8ed",
                "ecfdff",
            ][i]
            return tone(c, 0.942 + 0.142 * sin(a * 3 + 0.77) + 0.126 * cos(a * 2))

        turned(
            O,
            [
                (0.057, -1),
                (0.129, -0.959),
                (0.311, -0.579),
                (0.421, -0.531),
                (0.372, -0.463),
                (0.645, -0.261),
                (0.779, -0.165),
                (0.911, -0.074),
                (0.971, 0.048),
            ],
            "J88c3dc",
            7,
            warp,
            shade,
        )
        if drip:
            with at((curl, tilt, -1 - 0.127 * r / length), None, (1, 1, r / length)):
                ell(O, (0.213, 0.218, 0.283), "Ja6e6ff", n=7, m=4)


def icicle_row():
    edit(
        "Grew hanging ice around the underside of a snow lip. Long facets narrow in steps to small melt beads, with shorter secondary teeth behind them. Added an eave attachment mark and a repeat interval."
    )
    interval(3.573)
    socket("Eave", (0, 0.264, 2.413))
    lip = []
    colors = []
    for i, x in enumerate(row(25, 0.149)):
        edge = min(1, 0.254 + 0.398 * min(i, 24 - i))
        run = []
        for a, b in circle(10):
            z = (
                2.413
                + 0.054 * sin(2.617 * x)
                + 0.232 * b * edge
                + 0.038 * cos(6 * x - 0.31) * max(0.3, b)
            )
            run.append((x, 0.007 + a * 0.426 * edge + 0.039 * cos(x * 4.716), z))
            colors.append(mix("8ebad6", "f8fdff", min(1, 0.651 + 0.547 * b)))
        lip.append(run)
    k = len(source.model.active.v)
    skin(lip, "d6f0fa")
    local_tint(colors + colors[:10] + colors[-10:], k)
    for i, x in enumerate(row(11, 0.326)):
        z = 2.384 + 0.064 * sin(i * 0.641)
        w = spread(0.174, 0.236)
        if i % 3 == 1:
            ell(
                (x, 0.024, z + 0.138),
                (0.342, 0.369, w * 0.686),
                "f4f9ff",
                (0.0, 0.076, 0.419),
                9,
                5,
                0.814,
            )
        h = spread(0.567, 1.396) if i % 3 else spread(1.751, 2.263)
        icicle((x, -0.096, z), w, h, i == 3 or i == 7)
        for j in range(2):
            icicle(
                (x + 0.123, 0.104 - 0.269 * j, z - 0.033),
                spread(0.082, 0.123),
                spread(0.229, 0.831),
            )


def gap():
    edit(
        "Cut a traversable pair of shelf edges over a deep turquoise crevasse. Kept the two lips separate all the way down to the water, with pressure bands in the ice and hanging ice teeth below the undercut. Marked landing circles on both sides."
    )
    edge = [
        (-3.288, -0.21, 0.448),
        (-2.387, 0.267, 0.637),
        (-1.831, 0.138, 0.561),
        (-0.882, 0.512, 0.491),
        (-0.052, 0.231, 0.655),
        (0.463, -0.324, 0.777),
        (1.671, -0.117, 0.416),
        (2.324, 0.494, 0.317),
        (2.766, 0.368, 0.536),
        (3.241, 0.621, 0.426),
    ]
    for s in sides:
        z = 3.078 + s * 0.102
        loops = []
        tints = []
        for i, (y, x, r) in enumerate(edge):
            lip = s * x + r
            base = 4.224 + 0.231 * cos(i * 2.476 + s)
            loop = []
            for u, v, c in [
                (lip + 0.222, -0.081, "285979"),
                (base - 0.348, -0.081, "2a6985"),
                (base, 0.716, "438fb4"),
                (base - 0.071, 1.447, "6dbdd4"),
                (base, 2.527, "83c6d5"),
                (base - 0.132, z - 0.126, "baddf1"),
                (base - 0.384, z, "e7f8ff"),
                (lip + 0.512, z, "fffef6"),
                (lip + 0.054, z, "d9eff7"),
                (lip - 0.047, z - 0.067, "d5f4ff"),
                (lip - 0.033, z - 0.212, "9bdaea"),
                (lip + 0.143, z - 0.304, "81c6de"),
                (lip + 0.177, z - 0.481, "84bcd1"),
                (lip + 0.112, 2.196, "5eb5cf"),
                (lip + 0.179, 2.125, "7ed4df"),
                (lip + 0.213, 1.978, "3f92b9"),
                (lip + 0.319, 1.174, "4195c0"),
                (lip + 0.153, 0.818, "3179a6"),
                (lip + 0.316, 0.691, "53aecc"),
            ]:
                loop.append((s * u, y, v))
                tints.append(tone(c, 0.964 + 0.069 * sin(i * 1.772 + s)))
            loops.append(loop)
        if s > 0:
            loops.reverse()
            tints = sum(
                [
                    tints[j : j + len(loop)]
                    for j in reversed(range(0, len(tints), len(loop)))
                ],
                [],
            )
        k = len(source.model.active.v)
        skin(loops, "Jb1e9ef", cap=False)
        local_tint(tints, k)
        # Continue the horizontal colours of the pressure bands over the end cuts.
        for line in (loops[0], loops[-1]):
            norm = V((0, 1 if line[0][1] > 0 else -1, 0))
            points = [V(v) for v in line]
            for tri in tessellate_polygon([[V((p.x, p.z)) for p in points]]):
                region = [points[l] for l in tri]
                if mathutils.geometry.normal(region).dot(norm) < 0:
                    region.reverse()
                last = -0.12
                for hi, ink0 in [
                    (0.309, "357597"),
                    (1.687, "52a8c7"),
                    (1.759, "8fcbd9"),
                    (1.941, "74b7d5"),
                    (z - 0.311, "92d8e4"),
                    (z - 0.231, "afe3ee"),
                    (z + 0.041, "e3f8fe"),
                ]:
                    sliver = chop(chop(region, V(Z), hi), -V(Z), -last)
                    if len(sliver) > 2:
                        start = len(source.model.active.v)
                        mesh(sliver, [tuple(range(len(sliver)))], "J" + ink0)
                        local_tint(
                            [
                                tone(ink0, 0.923 + 0.084 * (v.z - last) / (hi - last))
                                for v in sliver
                            ],
                            start,
                        )
                    last = hi
        for a, b in zip(loops, loops[1:]):
            collision(a + b)
        landing((s * 2.496, 0, z), 0.789)
        for i, (y, x, r) in enumerate(edge[1:-1]):
            icicle(
                (x + s * (r + 0.093), y, z - 0.068),
                spread(0.103, 0.206),
                spread(0.39, 1.644),
                i == 2,
            )
        for j in range(9):
            p = V(
                (
                    s * spread(1.752, 3.017),
                    spread(1.538, 2.667) * (1 if j % 2 else -1),
                    z - 0.016,
                )
            )
            chips(p, (0.367, 0.267, 0.121), vary("ddf6ff"), (-0.143, -0.116, 0.804))
    box((0, 0, 0.141), (3.748, 6.477, 0.278), "J2facc4", 0.039)
    socket("Waterline", (0, 0, 0.28))


def snowball(center, r, col):
    with at(center, None, r):
        k = len(source.model.active.v)
        ell(O, 1, col, n=14, m=9)
        # Hand-packed snow catches cooler light at its foot and has a slightly uneven edge.
        vertices = source.model.active.v[k:]
        tint = []
        origin = source.model.world(O)
        for v in vertices:
            d = (v - origin) / r
            v += (
                d
                * r
                * (
                    0.016 * cos(6 * d.x + 3 * d.z)
                    + 0.011 * sin(8.3 * d.y)
                    - 0.008 * cos(6.7 * d.z)
                )
            )
            tint.append(mix("4f93c4", col, min(1, max(0, 0.6 + 0.62 * d.z))))
        local_tint(tint, k)


def snow_pile():
    edit(
        "Packed the snowballs in staggered courses so the weight of each rests on two or three below. Made the highest ball a separate liftable piece with a hand socket. Pressed the bottom course into a shallow blue hollow with a stray mitten."
    )
    cobble((0, 0, 0.008), (1.553, 1.359, 0.169), "aad3e2", n=13, solid=False)
    r = 0.268
    for layer in range(4):
        n = 4 - layer
        z = 0.339 + 0.417 * layer
        for i in range(n):
            for x in row(n - i, 0.514):
                p = V((x, 0.44 * (i - (n - 1) / 3), z))
                if layer == 3:
                    socket("Snowball", p)
                    with part("Snowball", p):
                        snowball(p, r, "f4faff")
                    note(snowball=dict(node="Snowball", radius=r))
                else:
                    snowball(p, r, vary("f4fdff", 0.031))
                    source.model.info.setdefault("spheres", []).append(
                        [world_point(p), r * 0.981]
                    )
    snowball((-1.048, -0.668, 0.363), r, "f6fbff")
    snowball((0.789, 0.672, 0.361), r, "e5f5ff")
    with at((0.539, -0.981, 0.165), (0.024, 0.171, 0.386)):
        ell(O, (0.127, 0.172, 0.071), "Fbd2f29", n=11, m=6, q=0.711)
        ell(
            (0.111, -0.068, 0.003),
            (0.069, 0.117, 0.051),
            "Fe15338",
            (0.0, 0.0, 0.483),
            n=8,
            m=5,
        )
        for j, c in enumerate(["F793532", "Ff6d699", "F9a3129"]):
            box((0, 0.157 + j * 0.027, -0.008), (0.231, 0.038, 0.109), c, 0.017)
    for i in range(29):
        a = T * i / 29
        p = rad(a, spread(0.933, 1.337), 0.086)
        chips(p, (0.079, 0.068, 0.061), vary("e3f5ff"))


def cascade():
    edit(
        "Built a frozen falls from a ribbed ice curtain below a snow shelf. Melt channels converge on a turquoise pool. Cut the rock into sloping ledges, added a second curtain of icicles under the cornice and kept a clear place to stand on the apron."
    )
    # The frozen curtain follows the rock steps.
    crag(
        (0, 0.935, 3.391),
        (3.844, 1.287, 3.671),
        "625d6d",
        n=9,
        rough=0.071,
        cap=0.071,
        shift=0.052,
    )
    for s in sides:
        z = -0.237
        for j, h in enumerate([1.986, 1.441, 2.219, 1.892]):
            p = (
                s * (3.112 + 0.184 * sin(s * 3.24 + j * 4.579)),
                0.014 + 0.131 * j,
                z + h * 0.5,
            )
            dim = (1.941 - 0.118 * j, 1.717 - 0.1 * j, h * 0.564)
            crag(
                p,
                dim,
                vary("685e63" if s < 0 else "756769"),
                n=8,
                rough=0.143,
                apex=(0.086 * s, -0.127 if j != 3 else 0.012),
                veins=[((0.144, -0.166, 1), -0.437, 0.144, "a78b75")],
            )
            if j != 1:
                cobble(
                    V(p) + V((s * 0.057, 0, 0.47 * h)),
                    (dim[0] * 1.077, dim[1] * 1.104, 0.284),
                    "dfedf4",
                    (0.086, -0.113 * s, 0.174),
                    False,
                    10,
                )
            z += h * 0.936
        for i in range(6):
            p = (s * spread(1.846, 4.27), -1.394, 0.194)
            crag(
                p,
                (0.764, 0.651, spread(0.544, 1.703)),
                "788091",
                n=7,
                rough=0.19,
                lean=(0.212, 0.016),
            )
        for i in range(5):
            x = s * (2.179 + 0.368 * i)
            icicle((x, -0.776, 6.449), 0.199, spread(0.593, 1.62))
    # Long frozen columns with overrun at the top and an undercut at the plunge.
    foot = [
        (0.372, -1.931, 1.461),
        (0.926, -1.236, 1.298),
        (1.732, -0.791, 1.232),
        (2.136, -0.771, 1.367),
        (2.664, -0.591, 0.891),
        (4.033, -0.684, 0.821),
        (5.732, -0.736, 0.78),
        (6.351, -0.876, 1.009),
        (6.921, -0.543, 1.31),
        (7.132, 0.049, 1.061),
        (7.173, 1.436, 0.929),
    ]
    for i, x in enumerate(row(14, 0.244)):
        stream = []
        tints = []
        w = spread(0.141, 0.278)
        bias = spread(-0.217, 0.136)
        col = vary(rng().choice(["79cce2", "bbe0ea", "4097c2", "59b9cf", "a7e4ee"]))
        for j, (z, y, k) in enumerate(foot):
            a = 0 if j <= 7 else [-0.471, -1.14, -1.57][j - 8]
            r = w * k * spread(0.837, 1.214)
            # The ends of a broad sheet of falling water flare away from the wall.
            fan = 1 + 0.216 * max(0, 1 - z / 3) + 0.097 * sin(z * 1.116 + 0.4 * i)
            mid = V(
                (
                    x * fan
                    + 0.129 * cos(0.74 * i + 0.261 * j)
                    + 0.311 * cos(0.769 * z),
                    y + bias + 0.107 * cos(i * 2.136),
                    z + 0.077 * cos(i * 2.23),
                )
            )
            pts = []
            for u, v in circle(7):
                pts.append(
                    mid + V((u * r, cos(a) * v * r * 1.78, sin(a) * v * r * 1.78))
                )
                tints.append(
                    tone(
                        mix(col, "dffbfb", 0.729 if j in (0, 1, 8, 9) else 0.10),
                        0.957 + 0.142 * sin(u * 4) + 0.116 * abs(v),
                    )
                )
            stream.append(pts)
        start = len(source.model.active.v)
        skin(stream, "J86ccdf")
        local_tint(tints + tints[:7] + tints[-7:], start)
        collision(sum(stream, []))
        if i % 3:
            icicle(
                (x, -1.043, 6.916), spread(0.197, 0.289), spread(0.861, 3.706), i == 7
            )
    crag(
        (0.036, -1.663, 0.074),
        (3.31, 2.657, 0.394),
        "84dbe1",
        n=12,
        shift=0.063,
        cap=0.161,
        heel=0.313,
        polish=0.178,
        veins=[(Z, 0.779, 0.273, "d9f6fc")],
    )
    landing((0, -3.202, 0.468), 0.411)
    socket("Waterline", (0, -3.202, 0.417))
    for i in range(14):
        p = V((spread(-2.421, 2.581), spread(-2.178, -1.57), 0.564))
        cobble(p, (0.789, 0.461, 0.347), vary("e3f5ff"), (0.078, 0.193, 0.397))
    # Anchor teeth in the actual surface so that even the thinnest ones have a heel.
    surface_at = probe()
    for i in range(39):
        x = spread(-1.896, 1.912)
        z = spread(6.39, 7.066) if i % 3 else spread(1.816, 2.32)
        p, n = surface_at((x, -4.516, z), Y)
        if p is None:
            continue
        icicle(
            p + V(Y) * 0.059,
            spread(0.083, 0.203),
            spread(0.57, min(2.629, z - 0.441)),
            i % 7 == 4,
        )
    for i in range(14):
        x = spread(-1.798, 1.849)
        p, n = surface_at((x, -4.661, spread(0.619, 1.562)), Y)
        if p and p.y > -2.287:
            icicle(p, 0.142, spread(0.267, 0.668))
    for j, x in enumerate(row(6, 1.324)):
        h = spread(3.248, 7.972)
        crag(
            (x, 1.641, h * 0.461),
            (1.453, 1.358, 0.569 * h),
            vary("726473"),
            n=7,
            rough=0.231,
            apex=(0.197, 0.066),
            veins=[
                ((-0.171, 0.16, 1), 0.191, 0.146, "928897"),
                ((0.071, 0.137, 1), -0.667, 0.177, "4f5259"),
            ],
        )
        cobble(
            (x, 1.641, h), (1.33, 1.274, 0.411), "e0eef4", (0.139, -0.067, x), False, 10
        )
    for x in [-2.651, -1.719, -0.218, 0.761, 1.634, 2.297]:
        cobble(
            (x, 0.661, 7.204),
            (1.163, 1.021, 0.318),
            "e6f7f6",
            (0.03, 0.056, x),
            False,
            11,
        )
    for j in range(16):
        x = spread(-2.619, 2.536)
        y = spread(-2.536, -1.976)
        if x * x + (y + 3.202) ** 2 < 1.187:
            continue
        crag(
            (x, y, 0.51),
            (0.393, 0.319, spread(0.252, 0.792)),
            "82c8e8",
            (0.136, spread(-0.613, 0.471), 1.562),
            n=5,
            solid=False,
            cap=0.579,
            polish=0.278,
        )
