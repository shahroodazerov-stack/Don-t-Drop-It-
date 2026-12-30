"""High desert motels, mining equipment and the narrow-gauge yard."""

from sights13 import *
from outcrop import cobble, local_tint, spread
from sonora import agave_leaf
from pinewood13 import bench13, foam

brickred = "a34732"
sienna = "bf6643"
adobe = "da8959"
burnt = "984334"
tobacco = board("744333")
fringe = "efbd72"
night = "244866"


def spur(p, r, key="Spur", col=brass):
    # Rotating star with a dimple in each lobe.
    with part(key, p), at(p, scale=r):
        star(O, 0.964, col, depth=0.144, points=8, ratio=0.613)
        ring(O, 0.526, 0.068, gilt, F, n=24, k=6)
        disk(O, 0.271, 0.246, iron, n=12)
        disk((0, -0.141, 0), 0.137, 0.097, col, n=10, b=0.026)
        for i in range(8):
            with at(rot=(0, i * P / 4, 0)):
                disk((0, -0.075, 0.69), 0.073, 0.054, "8c4527", n=9)
    oblique(key, Y)
    animate(key, 12.0)


def bootspur():
    edit(
        "Sculpted the inn as a weathered riding boot with a cut heel, toe welt, piped sides and two roof pulls. The spur wheel turns. The striped awning shades the entry to a front porch with a receiving table for the pizza order."
    )
    leather = "a74d2e"
    welt = "653731"
    with at(rot=(0, 0, -0.674)):
        # Body sections are lofted vertically to keep the upper leather taut.
        sections(
            [
                (0, 2.286, 2.893, -3.177),
                (0.196, 2.341, 2.934, -3.177),
                (0.471, 2.431, 3.351, -2.861),
                (0.664, 2.473, 3.558, -2.794),
            ],
            welt,
            n=24,
            q=0.712,
        )
        sections(
            [
                (0, 2.147, 2.023, 2.992),
                (0.154, 2.232, 2.114, 3.041),
                (1.043, 2.347, 2.246, 3.094),
                (1.083, 2.283, 2.218, 3.111),
            ],
            welt,
            n=24,
            q=0.527,
        )
        sections(
            [
                (0.363, 2.367, 3.576, -2.666),
                (0.442, 2.412, 4.029, -2.242),
                (0.879, 2.453, 5.689, -0.607),
                (1.087, 2.422, 5.842, -0.451),
            ],
            "7b4030",
            n=30,
            q=0.568,
        )
        sections(
            [
                (0.899, 2.404, 5.744, -0.488),
                (1.133, 2.475, 5.823, -0.466),
                (1.215, 2.446, 5.809, -0.462),
            ],
            "d28045",
            n=30,
            q=0.553,
        )
        profile = [
            (1.073, 2.314, 5.644, -0.477),
            (1.317, 2.362, 5.68, -0.454),
            (1.654, 2.388, 5.559, -0.411),
            (2.087, 2.343, 5.398, -0.358),
            (2.671, 2.229, 4.881, 0.013),
            (3.164, 2.158, 4.317, 0.367),
            (3.779, 2.219, 3.416, 1.179),
            (4.371, 2.25, 2.784, 1.677),
            (5.113, 2.301, 2.608, 1.854),
            (6.771, 2.476, 2.702, 1.887),
            (8.049, 2.584, 2.773, 1.939),
            (8.892, 2.716, 2.877, 1.911),
            (9.146, 2.831, 2.934, 1.902),
        ]
        sections(
            profile,
            leather,
            n=28,
            q=0.684,
            shade=lambda p, j, a: mix(
                "894332",
                "d07a43",
                0.269 + 0.422 * j / 12 + 0.114 * sin(a * 3) + 0.164 * cos(j * 0.787),
            ),
        )
        sections(
            [
                (8.684, 2.72, 2.948, 1.912),
                (8.79, 2.784, 3.009, 1.912),
                (8.918, 2.771, 3.026, 1.912),
            ],
            fringe,
            n=28,
            q=0.688,
        )
        sections(
            [
                (9.071, 2.815, 2.996, 1.901),
                (9.377, 2.918, 3.111, 1.914),
                (9.476, 2.849, 3.049, 1.922),
                (9.418, 2.491, 2.742, 1.903),
                (9.203, 2.411, 2.663, 1.906),
            ],
            welt,
            n=28,
            q=0.694,
        )
        sections(
            [
                (4.217, 2.327, 2.986, 1.691),
                (4.576, 2.391, 2.913, 1.704),
                (4.898, 2.417, 2.816, 1.762),
            ],
            welt,
            n=26,
            q=0.678,
        )
        for s in sides:
            # Loops at the ankle and hand-stitched side seams.
            x = s * 2.684
            tube(
                [
                    (x, 0.989, 8.866),
                    (x, 1.193, 9.966),
                    (x, 1.361, 10.142),
                    (x, 1.843, 10.187),
                    (x, 2.071, 10.043),
                    (x, 2.511, 9.077),
                ],
                0.157,
                fringe,
                n=9,
            )
            path = [(s * rx, dy + 0.118, z) for z, rx, ry, dy in profile[8:]]
            tube(path, 0.059, fringe, n=7)
            with at((s * 2.362, 1.868, 5.801), rot=(0, 0, s * P / 2)):
                for w in [-1.341, 1.342]:
                    with at((w, -0.237, 0)):
                        box((0, 0.31, 0), (1.256, 0.576, 1.502), welt, 0.041)
                        frame_lite(
                            1.136, 1.351, porcelain, 2, 2, 0.258, "335373", False, True
                        )
                disk((0, -0.048, 1.696), 0.402, 0.561, brass, n=16)
                star((0, -0.318, 1.681), 0.909, gilt, depth=0.123)
            # Contrasting wing tip and brass studded ankle strap.
            for j in range(7):
                ang = -1.187 + j * 0.387
                y = 1.704 + 2.913 * signedpow(sin(ang), 0.678)
                x0 = 2.398 * signedpow(cos(ang), 0.678)
                disk((s * x0, y, 4.526), 0.092, 0.228, gilt, X, n=9)
            beam(
                (s * 2.079, 3.064, 4.583),
                (s * 1.024, 5.283, 2.318),
                0.246,
                brass,
                0.041,
            )
        for j in range(26):
            a = T * j / 26
            p = (
                2.445 * signedpow(cos(a), 0.564),
                5.838 * signedpow(sin(a), 0.55) - 0.465,
                1.184,
            )
            ell(p, 0.067, sand, n=7, m=4)
        disk((0, 5.086, 2.412), 0.287, 0.947, gun, n=12)
        beam((-1.082, 5.241, 2.364), (1.082, 5.241, 2.364), 0.205, brass, 0.029)
        with at((0, 5.674, 2.413), rot=(0, 0, P)):
            spur(O, 0.866)
        with at((0, -6.144, 0)):
            box((0, 0.422, 1.499), (2.047, 1.512, 2.978), tobacco, 0.106)
            with at((0, -0.428, 1.484)):
                box(O, (1.653, 0.188, 2.806), patina, 0.058)
                with at((0, -0.134, 0.516)):
                    frame_lite(1.353, 1.199, fringe, 3, 2, 0.135, "294665")
                box((0, -0.101, -0.689), (1.271, 0.103, 0.871), juniper, 0.029)
                disk((0.572, -0.241, -0.241), 0.091, 0.214, brass, n=10)
            pullout((0, -0.231, 2.907), 3.271, 1.293, "b13233", porcelain, 11, 0.539)
            box((0, 0.086, 3.648), (3.185, 0.374, 0.767), patina, 0.089)
            enamel(
                (0, -0.113, 3.651), "INN", 0.447, porcelain, width=1.712, track=3.621
            )
            for s in sides:
                x = s * 1.458
                beam((x, -1.432, 2.879), (x, 1.739, 2.379), 0.084, brass)
                beam((x, 0.086, 3.598), (x, 1.711, 2.094), 0.146, tobacco)
                arc_post((x, -1.406, 0), 0.122, 2.942, pitchpine, cream)
                beam((x, -1.397, 2.888), (x, 0.596, 3.429), 0.112, fringe, 0.009)
            socket("Entry", (0, -2.131, 0))
            base_box(2.211, 1.052, 2.871, 0, 0, 0.124)
        base_box(4.303, 5.702, 2.264, 0, 0, -3.114)
        base_box(4.481, 4.821, 4.474, 0.633, 0, 2.362)
        post_box((0, 1.885, 4.741), 2.943, 4.712)
        with at((3.68, -3.191, 0)):
            turned(
                O,
                [
                    (0.669, 0),
                    (0.724, 0.117),
                    (0.446, 0.287),
                    (0.147, 0.373),
                    (0.124, 0.919),
                    (0.413, 1.029),
                ],
                gun,
                n=16,
            )
            cyl((0, 0, 1.056), 1.073, 0.167, biscuit, n=24)
            dropoff("Order", (0, 0, 1.1395), 226)
            base_box(1.697, 1.661, 1.131)
            bench13((0, 1.484, 0), 1.826, vermilion)


def red_rock():
    edit(
        "Braced the mine headframe with a pair of battered legs and two working landings. A suspended ore skip follows its twin hoist ropes. The pulley turn is driven by the measured payout at the rim."
    )
    h = 13.361
    for s in sides:
        for t in sides:
            x = s * 3.191
            y = t * 3.186
            box((x, y, 0.363), (1.146, 1.196, 0.726), "988477", 0.071)
            box((x, y, 0.783), (0.976, 1.164, 0.263), corbel, 0.046)
            beam(
                (x, y, 0.472),
                (s * 2.111, t * 1.982, 11.936),
                (0.476, 0.466),
                tobacco,
                0.033,
            )
            base_box(1.176, 1.189, 2.283, 0, x, y)
            for z in [1.114, 4.627, 6.663, 10.414]:
                box(
                    (x - s * 0.096 * (z - 0.491), y - t * 0.104 * (z - 0.489), z),
                    (0.546, 0.583, 0.211),
                    gun,
                    0.029,
                )
        # Front opening is kept clear of cross-braces for the load.
        for a, b in [(1.072, 5.861), (6.586, 11.579)]:
            x0 = 3.214 - 0.089 * a
            x1 = 3.214 - 0.089 * b
            for t in sides:
                beam(
                    (s * x0, t * (x0 - 0.149), a),
                    (s * x1, -t * (x1 - 0.107), b),
                    0.203,
                    pitchpine,
                    0.024,
                )
                if s == 1:
                    beam(
                        (t * x0, x0 - 0.084, a),
                        (-t * x1, x1 - 0.071, b),
                        0.203,
                        pitchpine,
                        0.024,
                    )
        for z, x, w in [(6.263, 2.979, 1.891), (11.818, 2.436, 1.372)]:
            with at((s * x, 0, z)):
                box(O, (w, x * 2.38, 0.329), biscuit, 0.031)
                with at((s * (w / 2 - 0.081), 0, 0.136), rot=(0, 0, P / 2)):
                    garden_rail(x * 2.29, 0.994, gun, "cross")
                for t in sides:
                    beam(
                        (-0.217 * s, t * 1.711, -1.456),
                        (0.631 * s, t * 1.711, -0.116),
                        0.179,
                        tobacco,
                    )
        for t in sides:
            beam(
                (s * 2.891, t * 2.827, 6.141),
                (s * 2.129, t * 1.926, 11.771),
                0.236,
                tobacco,
            )
            box((s * 1.139, t * 2.117, 11.883), (2.462, 0.318, 0.288), tobacco, 0.016)
        box((s * 2.351, 0, 13.79), (0.331, 0.291, 4.076), pitchpine, 0.031)
        beam((s * 2.321, -2.573, 15.736), (s * 2.321, 2.571, 15.736), 0.255, tobacco)
        for t in sides:
            beam(
                (s * 2.311, 0, 14.459), (s * 2.311, t * 1.531, 15.762), 0.198, pitchpine
            )
    for y in [-1.197, -0.491]:
        cyl((-4.076, y, 6.351), 0.051, 12.687, gun, n=10)
        for z in [6.164, 11.77]:
            beam((-4.089, y, z), (-2.493, y, z), 0.087, gun)
        box((-4.104, y, 0.115), (0.416, 0.389, 0.23), corbel, 0.043)
    for j in range(35):
        cyl((-4.103, -0.844, 0.296 + j * 0.337), 0.037, 0.787, steel, Y, n=9)
    for s in sides:
        x = s * 2.116
        box((x, 0, h), (0.881, 5.117, 0.329), tobacco, 0.031)
        box((0, s * 2.411, h), (4.893, 0.223, 0.281), pitchpine, 0.024)
        disk((0, s * 1.427, h), 0.183, 2.027, gun, n=13)
        beam((0, s * 2.378, h), (s * 1.624, s * 2.248, 11.873), 0.211, tobacco)
    gable(
        5.128,
        4.821,
        15.776,
        1.393,
        tobacco,
        brickred,
        rim=tobacco,
        over=0.424,
        profile="seam",
        ends="slats",
    )
    # Two drums pay out in opposite directions, keeping the skip level.
    line0 = 1.572
    top = 2.164
    lift = h - top
    ropes = []
    for s, key, name in [(-1, "Pulley", "WireW"), (1, "OtherPulley", "WireE")]:
        axis = s * 0.247
        pivot = (0, axis, h)
        with part(key, pivot), at(pivot):
            for r, x in [(1.414, 0.097), (1.236, 0.061)]:
                ring(O, r, x, iron, F, n=32, k=8)
            for j in range(10):
                with at(rot=(0, j * T / 10, 0)):
                    box((0, 0, 0.861), (0.094, 0.147, 1.202), "c24836", 0.012)
            disk(O, 0.394, 0.254, gun, n=16, b=0.031)
            disk((0, s * 0.126, 0), 0.229, 0.066, brass, n=11)
        motion(key, "z")
        with part(name, (s * line0, axis, h)):
            cyl((s * line0, axis, h - lift * 0.5), 0.052, lift - 0.017, gun, n=9, b=0)
        ropes.append(dict(driver="Skip", cable=name, length=lift))
    with part("Skip", (0, 0, top)):
        box((0, 0, 0.157), (3.687, 2.436, 0.244), iron, 0.047)
        box((0, 0, 0.304), (3.391, 2.189, 0.113), biscuit, 0.021)
        for s in sides:
            box((s * line0, 0, 1.143), (0.18, 2.217, 1.822), brickred, 0.029)
            box((s * line0, s * 0.247, 2.089), (0.261, 0.367, 0.138), brass, 0.031)
            for t in sides:
                beam(
                    (s * (line0 + 0.122), t * 0.992, 0.422),
                    (s * (line0 + 0.122), 0.138 * t, 1.943),
                    0.112,
                    gun,
                )
        dropoff("Ore", (0, 0, 0.3605), 340)
        base_box(3.627, 2.344, 0.313, 0.036, node="Skip")
    motion("Skip", "y", [0, 8.867], "slide")
    note(
        falls=ropes,
        drive_ratios={
            "Skip": {"Pulley": -180 / P / line0, "OtherPulley": 180 / P / line0}
        },
    )
    animate("Skip", 0.046, start=4.383, wave=4.383, phase=-0.25)
    socket("Entry", (0, -4.574, 0))


def crinkle(p, r, c0, fall=0.08):
    # Eroded caprock, fluted by the same runoff through differently hard strata.
    rows = [
        (0, 1, "a74e3b"),
        (0.067, 1.034, "cf6e4a"),
        (0.096, 1.062, "cf6e4a"),
        (0.107, 0.952, "c25c40"),
        (0.183, 0.877, "d48753"),
        (0.218, 0.833, "ecb073"),
        (0.224, 0.86, "da9358"),
        (0.287, 0.817, "d48451"),
        (0.319, 0.849, "d16741"),
        (0.339, 0.736, "ba5439"),
        (0.427, 0.626, "ca6643"),
        (0.537, 0.536, "d7754a"),
        (0.56, 0.554, "d97944"),
        (0.586, 0.643, "e58c4f"),
        (0.64, 0.588, "e89a58"),
        (0.677, 0.49, "cb6b44"),
        (0.727, 0.458, "b7613f"),
        (0.752, 0.515, "b45636"),
        (0.777, 0.42, "a84636"),
        (0.805, 0.463, "c26045"),
        (0.831, 0.548, "bd5538"),
        (0.835, 0.488, "b34f37"),
        (0.868, 0.431, "ab4634"),
        (0.89, 0.435, "b55036"),
        (0.899, 0.6, c0),
        (0.928, 0.672, c0),
        (0.97, 0.654, c0),
        (1, 0.538, c0),
    ]
    h = spread(0.59, 2.17)
    bands = []
    inks = []
    n = 14
    for j, (z, a, c) in enumerate(rows):
        ring0 = []
        for i in range(n):
            t = T * i / n
            k = (
                1
                + 0.082 * sin(3 * t + h - 0.64 * z)
                + 0.069 * cos(7 * t + 0.34 * h + 2 * z)
                + 0.026 * sin(4.33 * j + t * 5 + h)
            )
            x = a * k * signedpow(cos(t), 0.757) + 0.097 * sin(4 * z + h)
            y = a * k * signedpow(sin(t), 0.803) + 0.19 * z
            u = z + min(z * 3, 1) * fall * (
                x * 0.381 + 0.218 * y + 0.029 * sin(2 * t + h)
            )
            ring0.append((x, y, u))
            inks.append(
                tone("Q" + c, 0.971 + 0.083 * cos(2.11 * i + z) + 0.023 * sin(j + i))
            )
        bands.append(ring0)
    with at(p, scale=r):
        idx = len(source.model.active.v)
        skin(bands, "Q" + c0)
        local_tint(inks + inks[:n] + inks[-n:], idx)


def agave13(p, r):
    with at(p, scale=r):
        for j in range(11):
            t = j / 11
            agave_leaf(
                O,
                j * 2.399,
                0.232 + 1.464 * t,
                0.303 - 0.069 * t,
                0.888 * (1 - t) + 0.32,
                0.223 - 0.33 * t,
                mix("2c6354", "7fa689", t),
                False,
            )
        cobble((0.017, 0.088, 0.051), (0.631, 0.487, 0.18), "be7650", n=6)


def hoodoo():
    edit(
        "Cut deep flutes through two sandstone caps and the ribs of a third outcrop. A cantilevered lookout carries a survey telescope. Its deck has a ladder, timber knee braces and a brass-collared pennant."
    )
    for x, y, r, d, h, c in [
        (-2.104, 0.832, 3.768, 3.491, 15.404, "edb570"),
        (2.146, 2.243, 3.457, 2.916, 10.741, "c85e42"),
        (3.059, 0.669, 2.768, 3.193, 6.393, "f0b067"),
        (-0.921, 3.221, 2.821, 2.189, 8.182, "d3794d"),
    ]:
        crinkle((x, y, 0), (r, d, h), c, 0.034)
        post_box((x, y, 0), r * 0.953, h * 0.296)
        post_box((x, y + 0.234, h * 0.296), r * 0.482, h * 0.641)
    for x, y, r, c in [
        (-4.749, -1.803, 1.442, brickred),
        (5.199, -1.211, 1.116, adobe),
        (-0.479, -2.771, 1.461, burnt),
        (3.361, 4.363, 0.871, sienna),
    ]:
        cobble((x, y, 0.783 * r), (r, r * 0.894, r * 0.783), c, n=8, seam=True)
        agave13((x - 0.366 * r, y - 0.717 * r, r * 0.557), r * 0.644)
    z = 3.672
    with at((0, -4.204, 0)):
        depth = 0.36
        for i, y in enumerate(row(10, depth)):
            box(
                (0, y, z - 0.065),
                (7.922, depth - 0.006, 0.13),
                board(stain("c78852", 0.059)),
                0.012,
            )
        base_box(7.933, 3.599, 0.164, z - 0.164)
        with at((0.766, -1.722, z)):
            garden_rail(6.128, 1.031, tobacco, "cross")
        with at((-3.564, -1.722, z)):
            garden_rail(0.544, 1.031, tobacco, "cross")
        with at((0, 1.729, z)):
            garden_rail(7.701, 1.031, tobacco, "rungs")
        for s in sides:
            with at((s * 3.833, 0, z), rot=(0, 0, s * P / 2)):
                garden_rail(3.431, 1.031, tobacco, "cross")
            box((0, s * 1.426, z - 0.277), (7.817, 0.264, 0.333), tobacco, 0.024)
            for x in [-3.484, -1.158, 1.177, 3.497]:
                y = s * 1.428
                if s == 1:
                    box((x, 1.118, z - 0.337), (0.268, 6.017, 0.358), tobacco, 0.026)
                beam((x, y, 0), (x, y, z - 0.198), 0.242, pitchpine, 0.017)
                beam(
                    (x, y, 1.984),
                    (x - copysign(1.117, x), y, z - 0.372),
                    0.213,
                    tobacco,
                    0.023,
                )
                beam((x, y, 1.768), (x, -s * 0.027, z - 0.289), 0.156, tobacco, 0.024)
                base_box(0.253, 0.253, z - 0.163, 0, x, y)
        for s in sides:
            x = -2.804 + s * 0.382
            beam((x, -2.613, 0.015), (x, -1.832, z + 0.129), 0.092, biscuit, 0.009)
            beam((x, -1.991, z - 0.324), (x, -1.456, z - 0.324), 0.069, iron)
        for j in range(11):
            box(
                (-2.804, -2.602 + j * 0.066, 0.277 + j * 0.311),
                (0.856, 0.128, 0.096),
                biscuit,
                0.012,
            )
        pos = (3.834, -1.731, z + 0.951)
        cyl((3.834, -1.731, z + 0.596), 0.116, 1.181, brass, n=11)
        with part("Streamer", pos):
            mast((3.834, -1.731, z + 1.189), 2.819, "Fc63a32", 1.499, 0.117)
        motion("Streamer", "y", [-32, 21])
        animate("Streamer", 0.207, start=-5, wave=26)
        dropoff("Lookout", (0.778, 0, z), 350)
        socket("Entry", (-2.804, -3.061, 0))


def ram_spout():
    edit(
        "Glazed the spring ram in warm ochre. Its sculpted ridged horns curl past the cheeks. A brass spout feeds the tiled basin, where broken rings ripple around the jet. A raised flat stone on the right supports a water tote."
    )
    fur = gloss("d68d52")
    horn = gloss("9d5236")
    hoof = gloss("51414a")
    pale = gloss("fff0c9")
    oat = gloss("f5c47f")
    water0 = "61c5cd"
    turned(
        O,
        [
            (3.729, 0),
            (3.794, 0.174),
            (3.723, 0.321),
            (3.496, 0.587),
            (3.448, 0.687),
            (3.216, 0.71),
        ],
        "Nbe684b",
        n=15,
    )
    turned(
        O,
        [(3.317, 0.492), (3.396, 0.769), (3.275, 0.846), (3.116, 0.854)],
        "Nebac70",
        n=15,
    )
    post_box(O, 3.992, 1.094)
    for s in sides:
        for t in sides:
            with at((s * 1.021, 0.433 + t * 1.072, 0.849)):
                sections(
                    [
                        (0, 0.517, 0.613, -0.071),
                        (0.141, 0.551, 0.708, -0.087),
                        (0.427, 0.461, 0.569, 0.003),
                        (0.573, 0.385, 0.419, 0.077),
                    ],
                    hoof,
                    n=12,
                    q=0.833,
                )
                for u in sides:
                    ell(
                        (u * 0.217, -0.557, 0.176),
                        (0.251, 0.299, 0.191),
                        hoof,
                        n=10,
                        m=6,
                    )
                sections(
                    [
                        (0.388, 0.464, 0.434, 0.081),
                        (0.784, 0.447, 0.426, 0.094),
                        (1.484, 0.629, 0.653, 0.077),
                        (2.129, 0.527, 0.554, 0.003),
                    ],
                    fur,
                    n=14,
                )
    oval_form(
        (0, 0.606, 3.084),
        (1.735, 2.215, 1.921),
        fur,
        q=0.823,
        n=20,
        m=14,
        shade=lambda p: mix(fur, oat, 0.132 + 0.106 * p.z),
    )
    ell((0, 2.563, 3.569), (0.487, 0.627, 0.732), pale, n=13)
    for s in sides:
        for x, y, z in [
            (1.105, -0.896, 3.572),
            (0.566, -1.323, 3.37),
            (0.097, -1.419, 3.19),
        ]:
            ell((s * x, y, z), (0.557, 0.633, 0.645), oat, n=11)
    with at((0, -1.003, 5.064), rot=(0.074, -0.053, -0.043)):
        oval_form(O, (1.796, 1.663, 1.778), oat, q=0.879, n=22, m=14)
        for s in sides:
            path = []
            radii = []
            for j in range(45):
                t = j / 44
                a = -0.522 + t * 5.577
                r = 1.446 - 0.833 * t * t
                path.append(
                    (
                        s * (1.343 + 0.713 * sin(t * P * 0.757) + 0.178 * t),
                        0.154 + r * cos(a),
                        r * sin(a),
                    )
                )
                radii.append((0.588 - 0.476 * t**1.619) * (1 + 0.049 * cos(P * j)))
            flute(path, radii, horn, n=11, q=0.906)
            for j in range(6, 41, 4):
                ring(
                    path[j],
                    radii[j] * 0.967,
                    radii[j] * 0.059,
                    "ba7949",
                    axis=V(path[j + 1]) - V(path[j - 1]),
                    n=11,
                    k=6,
                )
            ell(path[-1], 0.115, horn, n=11)
            with at((s * 0.783, -1.492, 0.106), rot=(0, 0, s * 0.327)):
                oval_form(O, (0.35, 0.12, 0.36), "f8a4f32", n=16, m=9)
                ell((0, -0.06, 0), (0.25, 0.16, 0.26), "J15110f", n=16, m=10)
                tube(
                    [
                        (
                            s * (-0.249 + j * 0.084),
                            -0.014 + 0.048 * j,
                            0.498 + 0.077 * sin(j * 0.522),
                        )
                        for j in range(7)
                    ],
                    0.064,
                    horn,
                    n=7,
                )
            ell(
                (s * 1.233, -1.058, -0.342), (0.306, 0.21, 0.178), gloss("df7958"), n=11
            )
        for j in range(5):
            with at(
                (
                    0.49 * (j - 2),
                    -1.037 + 0.149 * abs(j - 2),
                    1.211 - 0.143 * (j - 2) ** 2,
                )
            ):
                ell(O, (0.544, 0.549, 0.489), pale, n=12, m=7)
                ring(
                    (0, -0.495, 0.058), 0.169, 0.05, gloss("e2a35d"), axis=F, n=11, k=6
                )
    ell((0, -2.722, 4.378), (1.242, 0.877, 0.882), pale, n=17, m=11)
    for s in sides:
        ell((s * 0.518, -3.466, 4.527), (0.174, 0.181, 0.126), horn, n=9)
    disk((0, -3.514, 4.164), 0.313, 0.243, brass, n=16)
    disk((0, -3.697, 4.164), 0.216, 0.331, gun, n=13)
    ring((0, -3.845, 4.164), 0.214, 0.052, gilt, F, n=14, k=6)
    # The water stream leaves the spout horizontally.
    tt = lambda t: (0.028 * sin(5 * t), -3.791 - 0.857 * t, 4.167 - 3.124 * t * t)
    flute(
        [tt(j / 14) for j in range(15)],
        [0.169 - 0.045 * j / 14 for j in range(15)],
        water0,
        n=12,
    )
    center = (0, -4.648, 0)
    with at(center):
        turned(
            O,
            [
                (1.803, 0),
                (1.858, 0.163),
                (1.711, 0.377),
                (1.727, 0.784),
                (1.831, 1.162),
                (1.843, 1.269),
                (1.738, 1.347),
                (1.576, 1.345),
                (1.498, 1.113),
                (1.477, 0.823),
            ],
            "Ndf8c5a",
            n=20,
        )
        post_box(O, 2.022, 1.281)
        cyl((0, 0, 0.961), 1.542, 0.302, water0, n=24, b=0.046)
        ring((0, 0, 1.251), 1.796, 0.076, pale, n=24, k=8)
        for j in range(20):
            with at(rot=(0, 0, j * T / 20)):
                box((0, -1.741, 0.766), (0.453, 0.107, 0.496), gloss("3e9593"), 0.041)
                box(
                    (0, -1.814, 0.765),
                    (0.183, 0.065, 0.183),
                    pale,
                    0.021,
                    rot=(0, 0.784, 0),
                )
        foam((0, 0, 1.115), 0.49, 0.47, 0.164)
        with part("Ripples", (0, 0, 1.112)):
            for r, u, n in [(0.793, 0.445, 3), (1.221, 1.012, 4)]:
                for j in range(n):
                    a = u + j * T / n
                    tube(
                        [
                            radial(
                                a + k / (n * 16) * T, r + 0.032 * sin(k * 0.713), 1.144
                            )
                            for k in range(12)
                        ],
                        0.024,
                        "b5f2e5",
                        n=6,
                    )
        motion("Ripples", "y")
        animate("Ripples", 25.1)
    with at((3.511, -3.054, 0)):
        cyl((0, 0, 0.216), 1.409, 0.432, "Nd5895a", b=0.085, n=9)
        cyl((0, 0, 0.442), 1.306, 0.137, corbel, n=9, b=0.032)
        base_box(2.16, 2.211, 0.511)
        dropoff("Tote", (0, 0, 0.5105), 306)
    socket("Entry", (0, -7.446, 0))


def dusk_poster():
    """One small embedded print. The white line and the moving road taper together."""
    p = Print("1b3052", 512, 256, aa=3)
    peach = "ffd17e"
    # Long bands of reflected light across the low haze.
    p.rect("ee645e", 50, 23, 102, 31)
    for j in range(16):
        p.rect(mix("ee645e", "1b3052", (j / 15) ** 1.61), 50, 38 + j * 3, 101, 3.3)
    p.disk(peach, 66, 57, 15.74, 31.48)
    for x, y, w in [(53, 51, 8), (47, 46, 5), (77, 38, 17), (76, 48, 14), (66, 39, 28)]:
        p.rect("ff965d", x, y, w, 1.7, 0.681)
    for x, y, w in [
        (8, 82, 0.72),
        (28, 91, 0.71),
        (37, 73, 1.81),
        (86, 76, 1.57),
        (52, 82, 0.69),
        (48, 93, 1.53),
        (93, 81, 0.911),
        (20, 74, 0.898),
        (77, 93, 0.809),
        (7, 63, 0.778),
    ]:
        p.fill(
            "fff3c3",
            [
                (x + w * dx, y + w * 2 * dy)
                for dx, dy in [
                    (-0.28, 0.26),
                    (0, 1.75),
                    (0.22, 0.26),
                    (1.312, 0),
                    (0.22, -0.21),
                    (0, -1.37),
                    (-0.28, -0.21),
                    (-1.27, 0),
                ]
            ],
        )
    p.fill(
        "db5d4e",
        [
            (-1, 52),
            (7, 52),
            (11, 56),
            (24, 49),
            (35, 52),
            (37, 44),
            (40, 42),
            (45, 31),
            (51, 35),
            (56, 35),
            (56.8, 41),
            (59, 40),
            (61, 33),
            (65, 36),
            (69, 31),
            (70, 35),
            (75, 41),
            (79, 43),
            (85, 47),
            (89, 65),
            (101, 65),
            (101, -1),
            (-1, -1),
        ],
    )
    p.fill(
        "a73b47",
        [
            (-1, 74),
            (8, 74),
            (9, 68),
            (18, 66),
            (19, 58),
            (23, 56),
            (24, 49),
            (29, 43),
            (32, 33),
            (39, 28),
            (52, 29),
            (65, 26),
            (70, 27),
            (83, 42),
            (84, 55),
            (93, 55),
            (94, 48),
            (101, 47),
            (101, -1),
            (-1, -1),
        ],
    )
    p.fill(
        "612e47",
        [
            (-1, 56),
            (4, 50),
            (11, 48),
            (12, 43),
            (23, 42),
            (24, 32),
            (33, 29),
            (39, 26),
            (52, 29),
            (59, 27),
            (72, 26),
            (81, 33),
            (84, 35),
            (92, 57),
            (101, 58),
            (101, -1),
            (-1, -1),
        ],
    )
    p.fill(
        "ed704a",
        [
            (-1, 7),
            (2, 19),
            (16, 24),
            (42, 24),
            (51, 28),
            (76, 24),
            (101, 25),
            (101, -1),
            (-1, -1),
        ],
    )
    p.fill("23263e", [(1, -1), (48, 28), (55, 28), (94, -1)])
    for pts in [
        [(3, 0), (12, 0), (49, 28), (48, 28)],
        [(85, 0), (88, 0), (54, 28), (53, 28)],
        [(41, 0), (45, 0), (49, 11), (46.6, 11)],
        [(48, 15), (49.7, 15), (50.8, 22), (49.6, 22)],
        [(50.25, 24), (51, 24), (51.36, 27), (50.94, 27)],
    ]:
        p.fill(peach, pts)
    for x, y, k in [
        (17, 17, 1.04),
        (9, 20, 0.68),
        (80, 15, 0.52),
        (88, 15, 1.317),
        (96, 12, 0.66),
        (31, 24, 0.292),
    ]:
        ink = "28213d"
        for pts, w in [
            ([(0, -5), (0, 23)], 2.02),
            ([(0, 8), (-4, 13), (-4, 18)], 1.55),
            ([(0, 10), (4, 15), (4, 20)], 1.483),
        ]:
            p.line(ink, k * w, *[(x + k * dx, y + k * dy) for dx, dy in pts])
    p.fill("162038", [(-1, 16), (7, 17), (23, 14), (34, -1), (-1, -1)])
    p.fill("162038", [(77, -1), (84, 11), (101, 21), (101, -1)])
    # The old truck crests the hill against the bright point of the road.
    p.fill(
        "172033",
        [
            (53, 14),
            (53, 19),
            (54.5, 20),
            (55, 24),
            (61, 24),
            (61.5, 19),
            (63, 18),
            (63, 14),
        ],
    )
    p.rect("7dd8d2", 58, 21.07, 4.43, 2.84, 0.354)
    for x in [54, 62]:
        p.rect("e44b3d", x, 16, 1.4, 2.365, 0.381)
        p.rect("182133", x, 13, 1.48, 3)


def sundown():
    edit(
        "Illustrated the movie screen by hand with a moonlit road climbing through the mesas. Behind it, four raking struts stiffen a steel gantry. The ticket office has a sliding shutter and a separate stop for the popcorn cart."
    )
    dusk_poster()
    w = 16.618
    z = 8.276
    red = gloss("c4333e")
    frame = gloss("376f72")
    box((0, 0, z), (w, 0.522, 8.627), red, 0.147, k=2)
    plate((0, -0.296, z), 15.898, 7.949, 0.122, 0.155, edge=midnight, bevel=0.021)
    for s in sides:
        x = 8.104 * s
        for j in range(14):
            v = z + 3.864 - j * 0.594
            disk((x, -0.277, v), 0.113, 0.096, brass, n=9)
            ell((x, -0.328, v), (0.082, 0.073, 0.088), "Effc868", n=9, m=5)
        for h in [4.146, 12.294]:
            box((s * 4.047, -0.226, h), (8.106, 0.211, 0.144), frame, 0.024)
        x = s * 5.256
        for t in sides:
            a = x + t * 1.727
            for b in [0, 4.183]:
                box((a, b, 0.197), (0.969, 1.077, 0.394), "Nae997e", 0.034)
                base_box(0.973, 1.093, 0.47, 0, a, b)
            base_box(0.443, 0.442, 5.398, 0.049, a, 0)
            beam((a, 0, 0.294), (a, 0.243, z + 4.246), 0.307, midnight, 0.031)
            beam((a, 4.124, 0.253), (a, 0.272, 8.113), 0.264, frame, 0.016)
            beam((a, 2.452, 3.566), (a, 0.037, 3.566), 0.174, frame, 0.017)
            for h in [4.241, 7.996, 12.221]:
                box((a, 0.493, h), (0.471, 0.214, 0.672), midnight, 0.041)
                for hh in [-0.211, 0.211]:
                    disk((a, 0.588, h + hh), 0.071, 0.067, brass, n=8)
        a = s * 1.615
        beam((a, 0.269, 4.173), (a, 0.374, 12.429), 0.234, frame, 0.024)
        for t in sides:
            beam(
                (s * 1.552, 0.364, 8.169),
                (s * 7.072, 0.362, 8.169 + t * 3.863),
                0.218,
                frame,
                0.016,
            )
    for h in [4.142, 8.225, 12.204]:
        box((0, 0.404, h), (16.462, 0.277, 0.211), midnight, 0.012)
    with at((0, -0.969, 0)):
        # Sliding ticket window, side cashier entrance, and a stepped marquee.
        w = 4.936
        d = 2.843
        plinth(w, d, 0.156, c="Naf8b64")

        def pay():
            w, h = 3.641, 1.341
            with at((0, 0, h * 0.5)):
                for s in sides:
                    box(
                        (s * (w - 0.103) * 0.5, 0.003, 0),
                        (0.123, 0.181, h),
                        gesso,
                        0.021,
                    )
                    box(
                        (s * (w - 0.206) * 0.5, 0.127, 0.421),
                        (0.087, 0.171, h + 0.757),
                        midnight,
                        0.009,
                    )
                box((0, 0, h / 2 - 0.036), (w + 0.132, 0.173, 0.128), gesso, 0.024)
                box((0, -0.235, -h * 0.5), (w + 0.363, 0.597, 0.137), frame, 0.014)
                with part("Screen", (0, 0.258, 0)):
                    for j in range(9):
                        box(
                            (0, 0.258, (j - 4) * 0.126),
                            (w - 0.161, 0.073, 0.121),
                            stain("55a09c", 0.057),
                            0.019,
                        )
                    box((0, 0.263, -0.551), (w - 0.113, 0.089, 0.064), brass, 0.007)

        front = [opening(0, 3.641, 1.057, 1.341, pay)]
        level(
            w,
            d,
            0.153,
            3.327,
            "eab364",
            [
                front,
                [entry(-0.637, 1.184, 0, 2.239, red, "8", "Door", "Cashier", False)],
                [],
                [hatch(0, 1.812, 1.114, 1.347, "plain", frame, porcelain)],
            ],
            beam_c=red,
            cornice=red,
        )
        motion("Screen", "y", [0, 0.914], "slide")
        animate("Screen", 0.037, start=0.457, wave=0.457)
        box((0, 0, 3.541), (w + 0.314, d + 0.141, 0.243), red, 0.081)
        box((0, -d / 2 - 0.231, 3.294), (5.816, 0.764, 0.846), frame, 0.131)
        enamel(
            (0, -d / 2 - 0.613, 3.291),
            "SUNDOWN",
            0.465,
            "Effde89",
            width=4.413,
            slant=0.137,
            track=2.294,
        )
        box((0, -d / 2 - 0.155, 2.831), (4.484, 0.531, 0.181), frame, 0.017)
        pullout((0, -d / 2 - 0.281, 2.461), 4.357, 0.856, red, porcelain, 13, 0.343)
        for s in sides:
            star((s * 2.551, -2.038, 3.282), 0.262, brass, depth=0.092)
        base_box(w, d, 3.641)
        socket("Entry", (0, -3.207, 0))
    with at((-4.263, -2.881, 0)):
        box((0, 0, 0.082), (2.72, 1.928, 0.164), "Ndfb485", 0.062)
        dropoff("Snacks", (0, 0, 0.164), 215)
        base_box(2.728, 1.936, 0.166)


def thunderbone():
    edit(
        "Bridged the road with seven ribs and a vertebral ridge. A horned fossil looks down from the first arch, its jaw hanging from a brass pin. The sandstone abutments carry a line of survey lanterns on each side."
    )
    bone = "f1d8aa"
    ivory0 = "fff4cb"
    coffee = "542e32"
    for s in sides:
        with at((s * 3.923, 0, 0)):
            for j, (x, w, d, h, z, c) in enumerate(
                [
                    (0.0, 1.388, 3.964, 0.599, 0.599, brickred),
                    (-0.12, 1.313, 3.572, 0.577, 1.203, sienna),
                    (0.046, 1.456, 3.627, 0.376, 1.784, adobe),
                    (-0.124, 1.107, 3.177, 0.313, 1.981, burnt),
                ]
            ):
                cobble((x * s, 0, z), (w, d, h), c, n=13, facet_cut=0.56, seam=j == 2)
            agave13((s * 0.728, -2.556, 1.312), 0.742)
            base_box(2.584, 7.462, 2.229)
            for y in [-3.184, -0.983, 1.162, 3.194]:
                cyl((s * 1.092, y, 1.141), 0.088, 2.282, tobacco, n=8)
                box((s * 1.092, y, 0.158), (0.336, 0.349, 0.316), adobe, 0.034)
                cyl((s * 1.092, y, 2.427), 0.168, 0.411, "Effbd55", n=9, b=0.026)
                cyl((s * 1.092, y, 2.671), 0.228, 0.124, gun, n=8, r2=0.076)
            for j, (u, v) in enumerate(
                zip([-3.184, -0.983, 1.162], [-0.983, 1.162, 3.194])
            ):
                tube(
                    [
                        (s * 1.092, u + (v - u) * k / 9, 2.237 - 0.317 * sin(k * P / 9))
                        for k in range(10)
                    ],
                    0.037,
                    iron,
                    n=7,
                )
    peak = []
    for j in range(7):
        y = -2.732 + 0.887 * j
        h = 4.516 + 0.611 * sin(j * 0.62 + 0.113)
        r = 3.614 + 0.152 * sin(j * 0.698)
        peak.append((0, y, h + 1.925))
        ridge = []
        width = []
        for i in range(25):
            a = P * i / 24
            v = sin(a)
            ridge.append(
                (r * cos(a), y - 0.281 * v + 0.116 * sin(2 * a), 1.664 + h * v)
            )
            w = (
                0.19
                + 0.061 * sin(2 * a) ** 2
                + 0.08 * cos(3 * a) ** 10
                + 0.066 * (1 - v) ** 2
            )
            width.append(w)
        flute(
            ridge, width, bone, ry=[x * 0.823 for x in width], right=Y, n=9, colors=None
        )
        for s in sides:
            with at((s * r, y, 2.132)):
                ell(O, (0.443, 0.41, 0.682), ivory0, n=10)
                ring((0, 0, 0.254), 0.363, 0.077, brass, n=13, k=6)
        ell((0, y - 0.169, h + 1.623), (0.591, 0.576, 0.398), ivory0, n=11, m=7)
        with at((0, y - 0.021, h + 1.738)):
            flute(
                [
                    (0, 0, 0),
                    (0, 0.041, 0.269),
                    (0.041, 0.169, 0.691),
                    (0.051, 0.321, 1.239),
                ],
                [0.326, 0.237, 0.158, 0.046],
                bone,
                ry=[0.402, 0.321, 0.172, 0.026],
                n=8,
            )
    flute(peak, 0.161, corbel, n=8)
    with at((0, -3.531, 6.188)):
        oval_form((0, 0.068, 0.613), (1.627, 1.326, 1.374), bone, n=21, m=12, q=0.836)
        sections(
            [
                (-0.254, 0.864, 0.796, -0.739),
                (0.041, 1.164, 0.931, -0.763),
                (0.343, 1.313, 1.141, -0.543),
                (0.726, 1.224, 0.926, -0.468),
            ],
            bone,
            n=16,
            q=0.61,
        )
        for s in sides:
            for j in range(4):
                x = s * (0.124 + j * 0.218)
                ell(
                    (x, -1.506 + 0.167 * j * 0.38, -0.226),
                    (0.116, 0.159, 0.164 + 0.114 * (j % 2)),
                    ivory0,
                    n=9,
                    m=5,
                )
            ell((s * 0.257, -1.579, 0.288), (0.173, 0.222, 0.196), coffee, n=10)
            with at((s * 0.921, -0.968, 0.922), rot=(0, -s * 0.151, s * 0.324)):
                oval_form(
                    (0, -0.08, -0.081),
                    (0.581, 0.319, 0.633),
                    coffee,
                    n=14,
                    m=9,
                    q=0.825,
                )
                oval_form(
                    (0, -0.241, -0.087),
                    (0.47, 0.199, 0.539),
                    midnight,
                    n=11,
                    m=7,
                    q=0.819,
                )
                tube(
                    [
                        (
                            -0.628 + j * 0.208,
                            -0.217 + 0.061 * abs(j - 3),
                            0.326 + 0.124 * sin(P * j / 6),
                        )
                        for j in range(7)
                    ],
                    0.163,
                    ivory0,
                    n=8,
                )
            horn = [
                (1.182 * s, 0.237, 1.039),
                (1.707 * s, 0.292, 1.187),
                (2.197 * s, 0.354, 1.493),
                (2.614 * s, 0.441, 1.872),
                (2.946 * s, 0.637, 2.467),
                (3.126 * s, 0.863, 3.214),
            ]
            flute(
                horn, [0.554, 0.447, 0.326, 0.277, 0.172, 0.031], ivory0, n=12, right=Y
            )
            for j in [1, 2]:
                ring(
                    horn[j],
                    0.428 if j == 1 else 0.314,
                    0.048,
                    "d2aa74",
                    axis=V(horn[j + 1]) - V(horn[j - 1]),
                    n=12,
                    k=6,
                )
            disk((s * 0.938, 0.226, -0.482), 0.238, 0.538, brass, X, b=0.023, n=11)
        pivot = (0, 0.226, -0.854)
        with part("Jaw", pivot), at((0, 0, -0.387)):
            flute(
                [
                    (-0.916, 0.226, -0.483),
                    (-0.847, -0.634, -0.821),
                    (-0.676, -1.218, -0.887),
                    (-0.326, -1.456, -0.977),
                    (0, -1.471, -0.968),
                    (0.327, -1.446, -0.979),
                    (0.682, -1.218, -0.887),
                    (0.84, -0.635, -0.821),
                    (0.921, 0.226, -0.483),
                ],
                0.168,
                bone,
                n=9,
                right=Z,
            )
            for j in range(7):
                ell(
                    (
                        (j - 3) * 0.183,
                        -1.432 + 0.021 * (j - 3) ** 2,
                        -0.733 + 0.02 * abs(j - 3),
                    ),
                    (0.098, 0.124, 0.181),
                    ivory0,
                    n=8,
                    m=5,
                )
        motion("Jaw", "x", [0, 18])
        animate("Jaw", 0.198, start=9, wave=8.9)
    base_box(4.699, 2.982, 2.739, 4.289, 0, -3.441)
    crossing(5.982, 4.424, 3.914)


def prospector():
    edit(
        "Matched the rails and sleepers to the Pinewood line. The pit has a brass index, signal beacons and an inset circular race. The whole bridge, signal cabin and rail markers turn with a stopped tram."
    )
    from ironroad import track

    z = 0.864
    turned(
        O,
        [
            (7.229, 0),
            (7.311, 0.083),
            (7.306, 0.174),
            (7.237, 0.389),
            (7.153, 0.542),
            (6.817, 0.556),
            (6.698, 0.387),
            (6.654, 0.152),
            (5.417, 0.149),
            (5.323, 0.129),
            (1.255, 0.111),
            (1.226, 0.181),
            (0.891, 0.192),
        ],
        "Nab7560",
        n=42,
    )
    cyl((0, 0, 0.186), 0.873, 0.052, gun, b=0.005, n=24)
    ring((0, 0, 0.158), 5.511, 0.046, iron, n=42, k=6)
    for j in range(36):
        with at(rot=(0, 0, j * T / 36)):
            box((0, 7.021, 0.554), (1.182, 0.449, 0.074), "Nc19371", 0.019)
            col = brass if j % 9 else gesso
            box(
                (0, 6.984, 0.591), (0.088 if j % 3 else 0.227, 0.413, 0.043), col, 0.004
            )
            if j % 9 == 4:
                box((0, 6.982, 0.763), (0.47, 0.334, 0.481), vermilion, 0.027)
                ell((0, 6.982, 1.051), (0.175, 0.173, 0.213), "Effaf47", n=10, m=6)
    for y in range(-6, 7):
        base_box(2 * sqrt(7.126**2 - abs(y) ** 2), 0.986, 0.158, 0, 0, y)
    with part("Table", (0, 0, z)):
        with at((0, 0, z)):
            track(length=12.399, start="TrackIn", end="TrackOut", deck="Table")
            dropoff("Stop", O, 1204)
        note(rail_stop="Stop")
        base_box(3.813, 12.399, 0.689, 0.213, node="Table")
        for s in sides:
            # The outboard rollers and steel walkways turn with the bed.
            for t in sides:
                disk((s * 2.229, t * 4.972, 0.38), 0.149, 0.291, gun, X, n=12)
            box((s * 1.977, 0, 0.361), (0.336, 11.683, 0.251), iron, 0.027)
            box((s * 2.157, 0, 0.516), (0.867, 11.799, 0.16), brickred, 0.029)
            for j, y in enumerate(row(18, 0.625)):
                box(
                    (s * 2.157, y, 0.613),
                    (0.811, 0.612, 0.114),
                    board(stain("b97d47", 0.047)),
                    0.007,
                )
            if s < 0:
                with at((-2.481, 0, 0.654), rot=(0, 0, -P / 2)):
                    garden_rail(11.434, 1.099, brickred, "rungs")
                base_box(0.094, 11.39, 1.136, 0.632, -2.473, 0, "Table")
            else:
                for t in sides:
                    with at((2.477, t * 3.526, 0.654), rot=(0, 0, P / 2)):
                        garden_rail(4.207, 1.099, brickred, "rungs")
                    base_box(0.094, 4.193, 1.136, 0.632, 2.481, t * 3.526, "Table")
        with at((2.955, 0, 0.632)):
            box((0, 0, -0.089), (2.415, 2.941, 0.227), iron, 0.017)
            box((0.086, 0, 0.042), (2.201, 2.826, 0.072), pitchpine, 0.019)
            w = 1.876
            d = 2.698
            frame = "e8bf76"
            body = board("287e72")
            front = [hatch(0, 1.494, 1.027, 1.061, "plain", body, frame, 2, 1)]
            side = [hatch(0, 2.117, 1.027, 1.061, "plain", body, frame, 3, 1)]
            level(
                w,
                d,
                0.057,
                2.348,
                body,
                [front, side, front, side],
                beam_c=tobacco,
                cornice=frame,
            )
            box((0, 0, 2.456), (2.256, 3.082, 0.213), vermilion, 0.062)
            for s in sides:
                box((s * 0.922, 0, 2.576), (0.082, 3.025, 0.107), iron, 0.017)
            box((0, -1.356, 0.571), (1.473, 0.099, 0.51), patina, 0.038)
            with at((0, -1.405, 0.571)):
                enamel(O, "PIT 9", 0.321, gesso, width=1.181)
            arc_post((0.562, 0.847, 2.558), 0.079, 0.619, gun)
            ell((0.562, 0.847, 3.215), (0.163, 0.163, 0.227), "Eff9239", n=12)
            base_box(w, d, 2.502, 0, node="Table")
    motion("Table", "y")
    animate("Table", 11.25)
    socket("Entry", (0, -7.874, 0))
