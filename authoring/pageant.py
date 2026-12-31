"""Painted rides, route souvenirs and carved statuary."""

from forms import *
from wildlife import taper_curve, limb, plush, coat_patch
from volatile import vermilion, midnight
from joinery import chestnut, beech, walnut

painted = "Jfff3cf"
storm = "254c73"
tack = "87362a"
bluebell = "258d95"
ribbon = "c54d4a"


def equine_head():
    # Muzzle and long dished face set against the cheek.
    outline = [
        (0.076, -0.525),
        (0.143, -0.491),
        (0.178, -0.391),
        (0.154, -0.291),
        (0.164, -0.169),
        (0.232, -0.02),
        (0.229, 0.13),
        (0.138, 0.273),
    ]
    turned(
        O,
        outline,
        painted,
        18,
        lambda a, w, z, k: (
            w * cos(a),
            z,
            w * sin(-a) - 0.971 * min(0, z + 0.068) + 0.052 * sin(a) * z,
        ),
        lambda a, w, z, k: mix("97766a", "fff2cd", min(1, k * 0.416)),
    )
    ell((0, 0.029, -0.073), (0.241, 0.223, 0.237), painted, n=21)
    # The nose descends with the cheek after the poll is pitched.
    ell(
        (0, -0.429, 0.343),
        (0.195, 0.188, 0.17),
        gloss("cab39c"),
        (-0.631, 0, 0),
        n=19,
        m=12,
        q=0.866,
    )
    ell((0, -0.531, 0.27), (0.147, 0.097, 0.133), "b7907f", (-0.51, 0, 0), n=15)
    for s in sides:
        with at(scale=(s, 1, 1)):
            ell(
                (0.153, -0.446, 0.453),
                (0.022, 0.046, 0.03),
                pitch_black,
                (0.414, -0.463, 0.128),
                n=10,
            )
            tube(
                [(0.1, -0.586, 0.411), (0.159, -0.542, 0.36), (0.171, -0.466, 0.287)],
                0.011,
                "72504a",
                n=6,
            )
            ell((0.216, -0.047, 0.048), (0.04, 0.058, 0.052), gloss("54251b"), n=12)
            ell((0.239, -0.067, 0.059), (0.024, 0.037, 0.039), gloss("201a27"), n=10)
            ell((0.258, -0.072, 0.073), 0.011, white, n=8)
            tube(
                [
                    (0.184, -0.115, 0.104),
                    (0.208, -0.057, 0.123),
                    (0.208, -0.009, 0.108),
                ],
                0.016,
                tack,
                7,
            )
            with at((0.113, 0.15, 0.092), rot=(-1.332, 0.289, 0.043)):
                turned(
                    O,
                    [(0.057, -0.034), (0.081, 0.032), (0.048, 0.184), (0.009, 0.271)],
                    painted,
                    11,
                    lambda a, r, z, k: (r * cos(a), r * 0.701 * sin(a), z),
                )
                ell(
                    (0, -0.039, 0.082),
                    (0.041, 0.02, 0.109),
                    "edac99",
                    (0.183, 0, 0),
                    n=9,
                )
            tube(
                [
                    (0.182, -0.335, 0.232),
                    (0.221, -0.277, 0.134),
                    (0.239, -0.121, -0.044),
                    (0.231, 0.031, -0.093),
                    (0.193, 0.172, -0.042),
                ],
                0.021,
                tack,
                n=8,
            )
            disk((0.226, -0.113, -0.052), 0.046, 0.043, gilt, X, n=10)
            ring((0.178, -0.285, 0.13), 0.045, 0.012, gilt, X, n=12, k=5)
    with at((0, -0.319, 0.262), rot=(0.801, 0, 0)):
        lathe(
            O,
            [(0.193, -0.021), (0.218, -0.021), (0.211, 0.029), (0.19, 0.029)],
            tack,
            16,
            Y,
            closed=True,
        )
    taper_curve(
        [
            (0, 0.141, 0.193),
            (0.018, -0.044, 0.214),
            (-0.073, -0.18, 0.164),
            (-0.079, -0.29, 0.127),
        ],
        [0.104, 0.099, 0.067, 0.016],
        storm,
        10,
    )


pitch_black = "24202b"


def charger():
    with at(rot=(-0.096, 0, 0)):
        # Barrel, muscular quarters and a crested arched neck.
        profile = [
            (-0.899, 0.084, 0.134, 0.074),
            (-0.766, 0.309, 0.341, 0.027),
            (-0.454, 0.39, 0.396, 0.017),
            (-0.137, 0.367, 0.352, -0.016),
            (0.187, 0.347, 0.313, -0.008),
            (0.549, 0.394, 0.369, 0.021),
            (0.758, 0.343, 0.34, 0.048),
            (0.899, 0.201, 0.27, 0.057),
            (0.936, 0.106, 0.162, 0.077),
        ]
        skin(
            [
                [(x * w, y, z + v * h) for x, v in circle(20)]
                for y, w, h, z in profile[::-1]
            ],
            painted,
        )
        taper_curve(
            [
                (0, -0.49, 0.008),
                (0, -0.671, 0.306),
                (0, -0.77, 0.547),
                (0, -0.943, 0.741),
                (0, -1.094, 0.803),
            ],
            [0.328, 0.305, 0.278, 0.222, 0.169],
            painted,
            20,
        )
        with at((0, -1.133, 0.768), rot=(1.253, 0, 0)):
            equine_head()
        for i in range(8):
            a = i / 7
            with at((0, -0.921 + 0.549 * a, 0.946 - 0.617 * a * a)):
                taper_curve(
                    [
                        (-0.063, -0.027, -0.085),
                        (0.011, 0.033, 0.046),
                        (0.144, 0.101, 0.031),
                        (0.196, 0.151, -0.071),
                        (0.199, 0.14, -0.113),
                    ],
                    [0.124, 0.109, 0.08, 0.049, 0.007],
                    "285979" if i % 2 else storm,
                    10,
                    4,
                )
        # Opposed front and rear limbs caught at different phases of a gallop.
        for s in sides:
            front = (
                [
                    (-0.534, 0.024),
                    (-0.813, -0.268),
                    (-1.238, -0.101),
                    (-1.368, -0.409),
                    (-1.338, -0.478),
                ]
                if s > 0
                else [
                    (-0.551, 0.006),
                    (-0.687, -0.298),
                    (-0.936, -0.588),
                    (-0.681, -0.716),
                    (-0.615, -0.743),
                ]
            )
            rear = (
                [
                    (0.547, 0.074),
                    (0.463, -0.291),
                    (0.881, -0.558),
                    (0.626, -0.88),
                    (0.566, -0.947),
                ]
                if s > 0
                else [
                    (0.504, 0.111),
                    (0.684, -0.21),
                    (1.066, -0.222),
                    (1.289, -0.456),
                    (1.383, -0.506),
                ]
            )
            for j, points in enumerate([front, rear]):
                x = s * 0.236
                a = [(x, y, z) for y, z in points]
                ell(a[0], (0.166, 0.324, 0.332), painted, (-0.104, 0, 0), n=13)
                taper_curve(a, [0.151, 0.136, 0.084, 0.066, 0.076], painted, 13, 4)
                ell(a[2], 0.096, painted, n=11)
                ell(a[3], 0.073, painted, n=10)
                with at(a[-1], aim(V(a[-1]) - V(a[-2]))):
                    cyl((0, 0, -0.017), 0.081, 0.077, ribbon, n=12)
                    cyl((0, 0, 0.024), 0.089, 0.033, gilt, n=12)
                    lathe(
                        O,
                        [(0.076, 0.02), (0.086, 0.059), (0.098, 0.126), (0.084, 0.139)],
                        storm,
                        12,
                    )
            with at(scale=(s, 1, 1)):
                tube(
                    [
                        (0.318, -0.626, 0.366),
                        (0.38, -0.732, 0.171),
                        (0.342, -0.867, -0.096),
                    ],
                    0.037,
                    bluebell,
                    10,
                )
                # Long loop of rein running back to the saddle.
                path = bez(
                    [
                        (0.178, -1.35, 0.537),
                        (0.469, -1.071, 0.01),
                        (0.536, -0.639, 0.13),
                        (0.265, -0.274, 0.356),
                    ],
                    22,
                )
                tube(path, 0.015, tack, 6)
                for j, p in enumerate(path[4:-3:4]):
                    ell(p, 0.027, gilt, n=8)
                ell(
                    (0.369, 0.024, 0.113),
                    (0.064, 0.365, 0.238),
                    gloss(bluebell),
                    n=16,
                    q=0.657,
                )
                ell(
                    (0.426, 0.064, 0.116),
                    (0.025, 0.284, 0.156),
                    gloss(ribbon),
                    n=15,
                    q=0.706,
                )
                strip(
                    [
                        (0.278, -0.093, 0.343),
                        (0.443, -0.074, 0.235),
                        (0.469, -0.091, 0.014),
                        (0.491, -0.083, -0.126),
                    ],
                    0.051,
                    0.022,
                    tack,
                    Y,
                )
                ring((0.494, -0.082, -0.211), 0.104, 0.019, gilt, X, n=16, k=6)
                star((0.456, 0.167, 0.117), 0.079, cream, 0.019, axis=X)
        ell((0, 0.028, 0.318), (0.366, 0.397, 0.136), gloss(tack), n=18, m=9, q=0.727)
        ell((0, 0.367, 0.378), (0.309, 0.112, 0.164), gloss(bluebell), n=16)
        for k in range(6):
            path = [
                (0, 0.807, 0.144),
                (0.051, 1.051, 0.192),
                (0.158, 1.244, 0.064),
                (0.234, 1.361, -0.134),
                (0.258, 1.54, -0.218),
                (0.263, 1.733, -0.157),
            ]
            taper_curve(
                [
                    (
                        x + 0.091 * cos(k * T / 6),
                        y,
                        z + 0.11 * sin(k * T / 6) + 0.107 * sin(y * 4.4 + k * 0.34),
                    )
                    for x, y, z in path
                ],
                [0.061, 0.099, 0.104, 0.087, 0.059, 0.017],
                [storm, "407599", "33648a"][k % 3],
                10,
                4,
            )


def carousel():
    # Telescoping pole retracts into a sleeve in the foot.
    lathe(
        O,
        [
            (0.481, 0),
            (0.523, 0.038),
            (0.512, 0.118),
            (0.464, 0.155),
            (0.316, 0.194),
            (0.172, 0.218),
            (0.116, 0.266),
            (0.114, 0.381),
            (0.084, 0.388),
            (0.083, 0.107),
        ],
        storm,
        24,
    )
    for r, z in [(0.497, 0.119), (0.192, 0.213), (0.116, 0.348)]:
        ring((0, 0, z), r, 0.015, gilt, n=24)
    with part("Horse", (0, 0, 1.487)):
        cyl((0, 0, 1.661), 0.062, 2.831, brass, n=16)
        for t in [0, P]:
            tube(
                [
                    (
                        0.061 * cos(t + j * 0.521),
                        0.061 * sin(t + j * 0.521),
                        0.351 + j * 0.026,
                    )
                    for j in range(104)
                ],
                0.012,
                cream,
                n=6,
            )
        with at((0, 0, 1.446)):
            charger()
        lathe(
            (0, 0, 2.933),
            [(0.074, 0), (0.133, 0.078), (0.13, 0.109), (0.072, 0.157), (0.049, 0.207)],
            gloss(vermilion),
            18,
        )
        ell((0, 0, 3.161), 0.091, gilt, n=15)
    motion("Horse", "y", [-0.107, 0.097], "slide")
    note(clearance=["Horse"])
    edit(
        "Carved a galloping carousel pony with an arched neck, swept locks, separate hocks and painted socks. Ran the reins past a scalloped saddle blanket and set the horse on a sliding barber pole"
    )


def tramcar():
    # Two running axles sit at rail level. The brackets are bored below the tram sill.
    box((0, 0, 0.788), (1.904, 4.967, 0.172), chestnut, 0.034)
    box((0, 0, 0.68), (1.062, 3.979, 0.177), iron, 0.018)
    for x in [-0.916, 0.916]:
        box((x, 0, 0.721), (0.082, 4.673, 0.184), storm, 0.021)
    for i, y in enumerate([-1.431, 1.431]):
        p = (0, y, 0.329)
        key = "Axle_" + str(i + 1)
        with part(key, p), at(p):
            cyl(O, 0.058, 1.999, iron, X, n=12)
            for s in sides:
                with at((s * 0.7235, 0, 0), rot=SIDE):
                    lathe(
                        O,
                        [
                            (0.237, -0.084),
                            (0.306, -0.084),
                            (0.329, -0.071),
                            (0.329, 0.071),
                            (0.306, 0.084),
                            (0.237, 0.084),
                        ],
                        gun,
                        32,
                        closed=True,
                    )
                    ring((0, 0, s * 0.081), 0.291, 0.016, steel, Z, n=26, k=6)
                    cyl(O, 0.11, 0.192, storm, Z, n=14)
                    for j in range(8):
                        with at(rot=(0, 0, j * P / 4)):
                            stick((0.08, 0, 0), (0.269, 0, 0), 0.037, storm, 0.028, n=7)
                    bolt((0, 0, s * 0.284), 0.076, Z, brass)
        motion(key, "x")
        for s in sides:
            with at((s * 0.912, y, 0.329), rot=SIDE):
                lathe(
                    O,
                    [
                        (0.065, -0.064),
                        (0.169, -0.053),
                        (0.172, 0.045),
                        (0.101, 0.05),
                        (0.065, 0.051),
                    ],
                    gun,
                    14,
                    closed=True,
                )
                box((0, 0.219, 0), (0.231, 0.199, 0.089), iron, 0.014)
                for j in range(4):
                    arc(
                        (0, 1.094, 0.06 * s),
                        0.793 - 0.023 * j,
                        0.016,
                        steel,
                        -1.958 + 0.049 * j,
                        -1.183 - 0.049 * j,
                        Z,
                        10,
                        5,
                    )
    # Short end platforms with low apron, buffers, steps and corner posts.
    for t in sides:
        with at((0, 2.349 * t, 0.812), rot=(0, 0, P if t > 0 else 0)):
            press(
                O,
                [
                    (-0.045, 1.933, 0.298, 0.144),
                    (0.086, 1.944, 0.337, 0.151),
                    (0.632, 1.887, 0.309, 0.15),
                    (0.704, 1.862, 0.282, 0.137),
                ],
                gloss(vermilion),
            )
            box((0, 0, 0.708), (1.945, 0.341, 0.064), board("7e422b"), 0.026)
            for s in sides:
                cyl((0.821 * s, 0, 1.274), 0.029, 1.212, brass, n=8)
                disk((0.549 * s, -0.224, -0.186), 0.081, 0.293, iron)
                disk((0.549 * s, -0.374, -0.186), 0.143, 0.056, rubber)
                disk((0.643 * s, -0.154, 0.447), 0.069, 0.079, brass, n=11)
                disk((0.643 * s, -0.191, 0.447), 0.047, 0.047, cherry, n=11)
                box((0.904 * s, 0.369, -0.174), (0.417, 0.529, 0.069), gun, 0.012)
                box((0.793 * s, 0.369, -0.076), (0.058, 0.526, 0.215), iron, 0.006)
                tube(
                    [
                        (0.926 * s, 0.061, 0.461),
                        (0.998 * s, 0.062, 0.609),
                        (0.998 * s, 0.062, 1.361),
                        (0.827 * s, 0.013, 1.416),
                    ],
                    0.019,
                    brass,
                    n=8,
                )
            disk((0, -0.16, 0.333), 0.181, 0.126, iron)
            disk((0, -0.244, 0.333), 0.139, 0.061, brass)
            ell((0, -0.283, 0.333), (0.119, 0.051, 0.119), lamp, n=14)
            for x in [-0.305, 0.305]:
                with at((x, -0.161, 0.36), scale=(copysign(1, x), 1, 1)):
                    tube(
                        [
                            (-0.084, 0, 0.026),
                            (0.023, 0, 0.053),
                            (0.159, 0, 0.052),
                            (0.214, 0, 0.103),
                        ],
                        0.012,
                        cream,
                        n=6,
                    )
                    box((0.061, 0, -0.017), (0.234, 0.021, 0.024), gold, 0.005)
            # Split serving door in the bulkhead.
            for x in [-0.642, 0.642]:
                box((x, 0.561, 0.935), (0.532, 0.061, 1.807), board("ce5e35"), 0.017)
                flat_panel((x, 0.522, 1.23), 0.441, 0.843, 0.032, 0.083, "J235065")
                gasket((x, 0.504, 1.23), 0.452, 0.852, 0.081, 0.022, ivory)
                box((x, 0.519, 0.403), (0.397, 0.033, 0.506), vermilion, 0.009)
            key = "End_" + str(1 if t < 0 else 2)
            with part(key, (0, 0.461, 0.039)):
                box((0, 0.437, 0.941), (0.744, 0.06, 1.722), board("b67941"), 0.011)
                flat_panel((0, 0.405, 1.231), 0.627, 0.839, 0.039, 0.071, "J31647a")
                gasket((0, 0.382, 1.231), 0.646, 0.857, 0.073, 0.018, ivory)
                for x in row(4, 0.163):
                    box((x, 0.401, 0.395), (0.148, 0.027, 0.486), gloss(red), 0.011)
                tube(
                    [
                        (0.311, 0.426, 0.653),
                        (0.314, 0.357, 0.654),
                        (0.314, 0.357, 0.829),
                        (0.311, 0.426, 0.83),
                    ],
                    0.016,
                    brass,
                    7,
                )
            motion(key, "x", [-0.669, 0] if t < 0 else [0, 0.669], "slide")
            box((0, 0.506, 1.904), (1.814, 0.198, 0.196), storm, 0.014)
            for k in [-0.723, 0.723]:
                disk((k, -0.253, 1.898), 0.056, 0.087, gun, Y, n=12)
                disk((k, -0.311, 1.898), 0.048, 0.045, lamp, Y, n=12)
            flat_panel((0, -0.244, 1.917), 0.601, 0.24, 0.069, 0.049, midnight)
            digits((0, -0.283, 1.909), "12", 0.171, cream)
            for s in sides:
                box((0.545 * s, 0.404, 1.921), (0.317, 0.054, 0.039), gold, 0.007)
    for s in sides:
        with at((s * 0.931, 0, 0), rot=SIDE):
            box((0, 1.237, 0), (3.579, 0.817, 0.081), gloss(vermilion), 0.018)
            for j, y in enumerate(row(6, 0.58)):
                flat_panel(
                    (y, 1.204, 0.047 * s), 0.499, 0.414, 0.044, 0.033, "b82e22", Z
                )
                gasket(
                    (y, 1.204, 0.071 * s), 0.467, 0.367, 0.028, 0.009, gold, Z, n=2, k=5
                )
                box((y, 2.093, 0), (0.593, 0.981, 0.036), "J2f6374", 0.009)
                box((y, 2.372, 0.02 * s), (0.574, 0.046, 0.041), ivory, 0.008)
            for x in row(7, 0.58):
                box((x, 2.1, 0), (0.063, 1.131, 0.099), board("d4995d"), 0.011)
            box((0, 1.584, 0.003), (3.689, 0.071, 0.154), board(ivory), 0.014)
            box((0, 2.54, 0), (3.599, 0.129, 0.14), board(ivory), 0.014)
            for j in [-1, 1]:
                box((j * 0.574, 1.566, 0.083 * s), (1.129, 0.058, 0.031), gold, 0.008)
        for seat in [-1.273, 0, 1.273]:
            box((s * 0.58, seat, 0.949), (0.442, 0.102, 0.287), chestnut, 0.017)
        box((s * 0.576, 0, 1.101), (0.525, 3.38, 0.131), walnut, 0.019)
        box((s * 0.822, 0, 1.289), (0.066, 3.311, 0.477), chestnut, 0.019)
    # Arched roof, vented clerestory, trolley pole folded flat for transport.
    profile = [
        (-1.07, 2.63),
        (-1.117, 2.714),
        (-1.028, 2.798),
        (-0.731, 2.88),
        (0, 2.919),
        (0.731, 2.88),
        (1.028, 2.798),
        (1.117, 2.714),
        (1.07, 2.63),
    ]
    poly(profile, 0, 5.182, board(ivory), F)
    press((0, 0, 2.869), [(0, 1.286, 3.182, 0.132), (0.177, 1.26, 3.17, 0.133)], storm)
    box((0, 0, 3.057), (1.402, 3.33, 0.093), ivory, 0.041, k=2)
    for s in sides:
        for y in row(9, 0.312):
            box((0.637 * s, y, 2.949), (0.026, 0.167, 0.059), pane, 0.009)
    cyl((0, 0.46, 3.14), 0.173, 0.107, iron, n=16)
    with part("Pole", (0, 0.46, 3.26)):
        cyl((0, 0.46, 3.26), 0.065, 0.194, brass, X, n=14)
        beam((0, 0.46, 3.26), (0, -1.826, 3.197), (0.047, 0.053), gun, 0.012)
        cyl((0, -1.826, 3.197), 0.068, 0.37, iron, X, n=12)
    motion("Pole", "x", [-52, 0])
    note(
        clearance=["Axle_1", "Axle_2", "Pole", "End_1", "End_2"],
        rail_spacing=1.447,
        wheel_radius=0.329,
    )
    edit(
        "Bodied the excursion car in vermilion raised panels around six bays and two end platforms. Modelled sprung bearings and spoked axles at valley track gauge, sliding end doors, clerestory vents and a folding trolley pole"
    )


def swan():
    # Ice should keep a readable silhouette in the compatibility renderer.
    # The coldest cuts are opaque. Only the outermost feathers and sheet ice are clear.
    snow = "Jdff6ff"
    frost = "J90daee"
    pale = "Jafecf0"
    aqua0 = "Je7fffe"
    with at(scale=(0.886, 1.065, 1)):
        lathe(
            O,
            [
                (0.886, 0),
                (0.966, 0.042),
                (0.989, 0.166),
                (0.933, 0.241),
                (0.802, 0.291),
            ],
            "J5fb9d6",
            32,
        )
        lathe(
            O,
            [
                (0.964, 0.023),
                (0.99, 0.081),
                (1.012, 0.216),
                (0.882, 0.292),
                (0.779, 0.296),
            ],
            "G8adffe",
            32,
        )
        for t in range(21):
            with at(rot=(0, 0, t * T / 21)):
                ell(
                    (0.82, 0, 0.253),
                    (0.113, 0.152, 0.077),
                    "e0fafe",
                    (0.19, 0.372, 0.048 * t),
                    n=7,
                    m=4,
                )
    contour = [
        (-0.666, 0.187, 0.08, 0.551),
        (-0.519, 0.403, 0.277, 0.567),
        (-0.262, 0.52, 0.393, 0.592),
        (0.014, 0.554, 0.423, 0.587),
        (0.426, 0.439, 0.32, 0.572),
        (0.777, 0.252, 0.18, 0.667),
        (1.039, 0.045, 0.036, 0.961),
    ]
    skin(
        [
            [(x * w, y, z + v * h) for x, v in circle(26)]
            for y, w, h, z in contour[::-1]
        ],
        pale,
    )
    # A rising S carved in ten-sided sections with a finer taper down from the crown.
    neck = [
        (0, -0.381, 0.536),
        (0, -0.613, 0.774),
        (0, -0.67, 1.039),
        (0, -0.489, 1.396),
        (0, -0.421, 1.703),
        (0, -0.546, 1.949),
        (0, -0.771, 2.021),
        (0, -0.893, 1.931),
    ]
    taper_curve(
        neck, [0.213, 0.221, 0.169, 0.137, 0.102, 0.107, 0.138, 0.109], snow, 18, 4
    )
    ell((0, -0.786, 1.979), (0.142, 0.209, 0.132), snow, (-0.271, 0, 0), n=20, m=12)
    with at((0, -0.928, 1.939), rot=(0.46, 0, 0)):
        lathe(
            O,
            [(0.094, -0.036), (0.088, 0.071), (0.038, 0.215), (0.011, 0.247)],
            "2f7fa3",
            14,
            F,
        )
    for s in sides:
        with at(scale=(s, 1, 1)):
            ell((0.121, -0.846, 2.014), (0.021, 0.032, 0.031), midnight, n=9)
            ell((0.141, -0.858, 2.023), 0.008, white, n=7)
            # Broad coverts support a cut fan of separate primaries.
            with at((0.384, 0.02, 0.779), rot=(0.691, 0.2, 0.031)):
                ell(O, (0.179, 0.612, 0.29), frost, n=20, m=10)
            for j in range(8):
                t = j / 7
                a = V((0.37 - 0.12 * t, 0.218 - 0.561 * t, 0.607 + 0.13 * t))
                b = V(
                    (
                        0.51 + 0.269 * t,
                        1.042 - 0.988 * t,
                        1.147 + 0.61 * sin(0.645 * P * t),
                    )
                )
                with at(a, aim(b - a)):
                    h = (b - a).length
                    profile = [
                        (0.142, 0),
                        (0.151, h * 0.354),
                        (0.124, h * 0.613),
                        (0.089, h * 0.823),
                        (0.017, h),
                    ]
                    pts = []
                    for r, z in profile:
                        pts.append(
                            [
                                (0.49 * r * x + 0.084 * (z / h) ** 2, r * y, z)
                                for x, y in circle(10)
                            ]
                        )
                    skin(pts, ["J6fc4df", snow, frost][j % 3])
                    tube(
                        [p[0] for p in pts],
                        [0.019, 0.016, 0.013, 0.011, 0.003],
                        aqua0,
                        n=5,
                    )
            for j in range(4):
                start = (0.54, 0.188 - 0.158 * j, 0.691)
                stick(
                    start,
                    (0.667 + 0.041 * j, 0.641 - 0.143 * j, 0.901 + 0.137 * j),
                    0.083,
                    "Gbcf3f8",
                    0.016,
                    n=7,
                )
    edit(
        "Cut a single arcing neck into a crowned swan with separate primary feathers, hollow gaps and a translucent edge on the floe. Polished the body smooth, dyed alternate feathers a deeper blue and kept the body opaque so the bird reads through the gondola glass"
    )


def deep_space():
    p = (0, 0, 1.673)
    cement = "b9b2a4"
    lathe(
        O,
        [(0.689, 0), (0.758, 0.056), (0.758, 0.131), (0.607, 0.21), (0.541, 0.289)],
        cement,
        18,
        flat=True,
    )
    lathe(O, [(0.465, 0.228), (0.498, 0.31), (0.491, 0.381), (0.411, 0.412)], iron, 20)
    for i in range(10):
        a = i * T / 10
        bolt((0.54 * cos(a), 0.54 * sin(a), 0.262), 0.036, Z, gun)
    with part("Traverse", p):
        cyl((0, 0, 0.473), 0.397, 0.119, gun, n=24)
        ring((0, 0, 0.445), 0.383, 0.022, "d18f3e", n=24)
        for s in sides:
            with at((s * 0.274, 0, 1.014), SIDE):
                cutout(
                    [(-0.27, -0.523), (0.27, -0.523), (0.171, 0.555), (-0.171, 0.555)],
                    [oval(0, -0.127, 0.103, 0.223)],
                    0.121,
                    "bc6838",
                )
                lathe(
                    (0, 0.659, 0),
                    [
                        (0.081, -0.081),
                        (0.158, -0.081),
                        (0.172, -0.04),
                        (0.171, 0.061),
                        (0.146, 0.086),
                        (0.081, 0.086),
                    ],
                    gun,
                    18,
                    closed=True,
                )
            # Clearance cut beneath the pin.
            for y in [-0.193, 0.193]:
                beam(
                    (s * 0.213, y, 0.544),
                    (s * 0.271, y * 0.849, 1.232),
                    0.066,
                    iron,
                    0.009,
                )
        with part("Elevation", p), at(p, rot=(P / 2 - 0.699, 0, 0)):
            cyl(O, 0.058, 0.862, chrome, X, n=16)
            for s in sides:
                disk((s * 0.398, 0, 0), 0.121, 0.049, brass, X, n=11)
                bolt((s * 0.43, 0, 0), 0.049, X, gun)
            lathe(
                O,
                [
                    (0.106, -0.154),
                    (0.168, -0.105),
                    (0.17, 0.109),
                    (0.151, 0.276),
                    (0.287, 0.386),
                    (0.279, 0.43),
                ],
                iron,
                20,
            )
            radii = [0.133, 0.311, 0.541, 0.803, 1.024, 1.261, 1.439]

            def sag(r):
                return 0.401 + 0.262 * r * r

            # Back sheet, then twelve sewn gores with a coloured rim band.
            lathe(
                O,
                [(r, sag(r) - 0.039) for r in radii]
                + [(r, sag(r) - 0.006) for r in radii[::-1]],
                "d9d3c4",
                48,
            )
            for i in range(12):
                rows = [
                    [
                        (r * cos(a), r * sin(a), sag(r))
                        for a in [(i + k / 4) * T / 12 for k in range(5)]
                    ]
                    for r in radii[:-1]
                ]
                surface(rows, "f1e8d2" if i % 2 else "a9c9c6", True)
                rim = [
                    [(r * cos(a), r * sin(a), sag(r)) for a in [(i + k / 4) * T / 12 for k in range(5)]]
                    for r in radii[-2:]
                ]
                surface(rim, "d2623e" if i % 2 else "f1e8d2", True)
                with at(rot=(0, 0, i * T / 12)):
                    tube([(r, 0, sag(r) + 0.003) for r in radii], 0.011, "5f7d86", n=5)
            ring((0, 0, sag(1.261) + 0.003), 1.261, 0.012, "5f7d86", n=48, k=5)
            ring((0, 0, sag(1.439) - 0.018), 1.439, 0.048, "4d727f", n=48, k=6)
            for i in range(12):
                with at(rot=(0, 0, i * T / 12)):
                    tube([(r, 0, sag(r) - 0.049) for r in radii], 0.027, "6592a4", n=6)
                    if i % 4 == 0:
                        stick((1.421, 0, sag(1.439)), (0.091, 0, 1.62), 0.026, gun, n=8)
                        disk((1.389, 0, sag(1.403)), 0.057, 0.053, steel, Z, n=9)
            lathe(
                O,
                [(0.117, 1.469), (0.154, 1.516), (0.146, 1.698), (0.118, 1.731)],
                gloss("c85439"),
                18,
            )
            ring((0, 0, 1.583), 0.152, 0.011, orange, n=18)
            cyl((0, 0, 1.779), 0.027, 0.129, gun, n=9)
        motion("Elevation", "x", [-32, 25])
    motion("Traverse", "y")
    note(clearance=["Elevation", "Traverse"])
    edit(
        "Drew a true parabolic dish with a thick return, twelve rear ribs and a tripod feed horn above a pierced yoke. Gave the horn and dish one elevation axle inside a second compass pivot"
    )


def temple_lion():
    chalk = "f1dfc2"
    lion = "dac5a3"
    lock = "b79571"
    sienna = "9d7855"
    press(
        O,
        [
            (0, 1.663, 2.316, 0.063),
            (0.074, 1.686, 2.347, 0.068),
            (0.118, 1.552, 2.217, 0.032),
            (0.269, 1.532, 2.203, 0.044),
            (0.336, 1.648, 2.292, 0.041),
            (0.4, 1.661, 2.298, 0.043),
        ],
        "ad9374",
    )
    for z in [0.067, 0.34]:
        gasket((0, 0, z), 1.669, 2.316, 0.072, 0.021, chalk, Z)
    # The pose is asymmetrical. One paw rests on a polished globe.
    ball = (0.37, -0.739, 0.728)
    ell(ball, 0.329, brass, n=24, m=15)
    for t in [0, 1.326]:
        with at(ball, rot=(0.226, t, 0)):
            ring(O, 0.326, 0.011, gilt, Z, n=23)
    plush(
        (0, 0.241, 1.242), (0.592, 0.775, 0.912), lion, rot=(0.32, 0, 0), q=0.849, n=22
    )
    for s in sides:
        with at(scale=(s, 1, 1)):
            ell(
                (0.467, 0.431, 0.823), (0.304, 0.594, 0.464), lion, (-0.117, 0, 0), n=15
            )
            ell((0.523, -0.045, 0.557), (0.237, 0.321, 0.156), lion, n=12, q=0.743)
            if s < 0:
                taper_curve(
                    [
                        (0.344, -0.292, 1.517),
                        (0.416, -0.471, 1.013),
                        (0.39, -0.623, 0.673),
                        (0.411, -0.768, 0.584),
                    ],
                    [0.239, 0.185, 0.158, 0.173],
                    lion,
                    13,
                    4,
                )
            else:
                taper_curve(
                    [
                        (0.354, -0.197, 1.481),
                        (0.462, -0.272, 1.199),
                        (0.391, -0.448, 1.074),
                        (0.387, -0.721, 1.132),
                    ],
                    [0.225, 0.187, 0.136, 0.155],
                    lion,
                    13,
                    4,
                )
            h = 0.561 if s < 0 else 1.142
            ell((0.387, -0.784, h), (0.22, 0.219, 0.139), lion, n=13, q=0.779)
            for j in range(3):
                x = 0.381 + (j - 1) * 0.129
                ell(
                    (x, -0.929, h - 0.038),
                    (0.083, 0.164, 0.108),
                    chalk,
                    (0.416, 0, 0),
                    n=10,
                    q=0.764,
                )
                ell(
                    (x, -1.057, h - 0.078),
                    (0.042, 0.063, 0.053),
                    lion,
                    (0.137, 0, 0),
                    n=7,
                )
    # Interlaced locks turn toward the face on the temples and back toward the shoulder.
    pivot = (0, -0.241, 2.061)
    with at(pivot, rot=(0.064, -0.071, 0.119)):
        ell((0, 0.149, -0.046), (0.678, 0.593, 0.798), sienna, n=20, m=12)
        for ring_id, ct in enumerate([13, 12]):
            for j in range(ct):
                a = T * (j + 0.41 * ring_id) / ct
                with at(rot=(0, a, 0)):
                    front = ring_id == 0
                    z = 0.628 + 0.052 * cos(a * 3)
                    y = -0.228 if front else 0.144
                    with at((0, y, z), rot=(0, 0.069 * sin(a), 0)):
                        sign = 1 if sin(a) > 0.08 else -1
                        trace = [
                            (-0.106, -0.083, 0.017),
                            (-0.023, -0.06, 0.085),
                            (0.069, 0.037, 0.082),
                            (0.112, 0.191, 0.031),
                            (0.069, 0.295, -0.114),
                        ]
                        taper_curve(
                            [(x * sign, y, z) for x, y, z in trace],
                            [0.142, 0.171, 0.158, 0.101, 0.019],
                            lock if j % 3 else "c3a27c",
                            11,
                            4,
                        )
                        curl(
                            [
                                (-0.119 * sign, -0.207, 0.012),
                                (-0.072 * sign, -0.273, 0.211),
                                (0.171 * sign, -0.123, 0.207),
                                (0.166 * sign, 0.104, 0.109),
                            ],
                            0.022,
                            sienna,
                            9,
                            6,
                        )
        for j in range(-4, 5):
            t = j * 0.216
            with at(rot=(0, t * 1.55, 0)):
                taper_curve(
                    [
                        (-0.041, 0.297, 0.612),
                        (0.062, 0.498, 0.562),
                        (0.086, 0.637, 0.424),
                        (0.097, 0.701, 0.198),
                        (0.069, 0.738, 0.088),
                    ],
                    [0.142, 0.146, 0.141, 0.081, 0.011],
                    lock if j % 3 else "c3a27c",
                    9,
                    3,
                )
        ell((0, -0.305, 0.044), (0.518, 0.401, 0.549), lion, n=20, m=13, q=0.891)
        for s in sides:
            with at(scale=(s, 1, 1)):
                ell(
                    (0.424, -0.288, 0.421),
                    (0.179, 0.101, 0.18),
                    lion,
                    (0.347, 0.253, 0.031),
                    n=12,
                )
                ell((0.421, -0.372, 0.427), (0.112, 0.056, 0.118), sienna, n=10)
                with at((0.209, -0.634, 0.092), rot=(0, -0.186, 0.274)):
                    ell(O, (0.127, 0.048, 0.077), sienna, n=12)
                    ell((0, -0.024, 0.006), (0.083, 0.041, 0.062), chalk, n=10)
                    ell((-0.021, -0.056, -0.003), (0.043, 0.024, 0.049), "675239", n=10)
                    taper_curve(
                        [
                            (-0.139, -0.013, 0.067),
                            (-0.043, -0.042, 0.084),
                            (0.097, -0.017, 0.109),
                            (0.206, 0.014, 0.047),
                        ],
                        [0.044, 0.066, 0.055, 0.024],
                        lion,
                        10,
                        3,
                    )
                ell((0.116, -0.68, -0.144), (0.169, 0.147, 0.134), chalk, n=14)
                for k in range(3):
                    ell(
                        (
                            0.126 + 0.049 * sin(k * 2),
                            -0.818,
                            -0.137 + 0.038 * cos(2 * k),
                        ),
                        0.014,
                        lock,
                        n=7,
                    )
        ell((0, -0.63, -0.257), (0.212, 0.153, 0.108), lion, n=14, q=0.668)
        ell((0, -0.707, -0.016), (0.124, 0.107, 0.214), lion, n=13)
        ell((0, -0.808, -0.071), (0.147, 0.087, 0.082), sienna, n=12, q=0.698)
        for s in sides:
            ell((0.068 * s, -0.878, -0.075), (0.031, 0.021, 0.019), "65503c", n=8)
        taper_curve(
            [(0, -0.581, -0.283), (0, -0.642, -0.431), (0.071, -0.577, -0.558)],
            [0.167, 0.125, 0.017],
            lock,
            12,
            4,
        )
        ring((0, -0.825, -0.419), 0.206, 0.043, brass, Y, n=24)
    taper_curve(
        [
            (0.14, 0.713, 0.674),
            (0.194, 0.946, 0.589),
            (-0.236, 1.071, 0.59),
            (-0.598, 0.918, 0.582),
            (-0.699, 0.556, 0.774),
            (-0.72, 0.442, 1.022),
        ],
        [0.139, 0.087, 0.075, 0.071, 0.077, 0.054],
        lion,
        11,
        4,
    )
    ell((-0.703, 0.371, 1.063), (0.109, 0.134, 0.187), lock, (0.551, 0, 0), n=12)
    edit(
        "Reposed a sandstone guardian with one forepaw raised over a brass globe and a curling tail at the heel. Wove two offset tiers of locks behind carved ears, cut heavy brows and seated a brass ring between the muzzle pads"
    )
