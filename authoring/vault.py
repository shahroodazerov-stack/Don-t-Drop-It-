"""Vault and music room cargo, with separate lids, instruments and jewels."""

from forms import *
from joinery import rosewood, chestnut, walnut, beech, cloth
from volatile import midnight
from fieldwork import skid
from wildlife import taper_curve

baize = "F0c5b51"
bordeaux = "8b3442"
burnished = "Me6ac3f"
bright = "Hffcb56"
tourmaline = "J178c8d"


def bullion():
    # Broad double rows at the wide base, alternating down to two loose bars.
    skid(1.375, 1.172, n=7, c="8c5a3d")
    box((0, 0, 0.187), (1.26, 1.085, 0.094), chestnut, 0.022)
    box((0, 0, 0.242), (1.191, 1.019, 0.03), baize, 0.011)
    for s in sides:
        box((s * 0.616, 0, 0.246), (0.046, 1.093, 0.107), iron, 0.009)
        box((0, s * 0.534, 0.242), (1.261, 0.041, 0.099), gun, 0.009)
        for x in [-0.548, 0.548]:
            bolt((x, s * 0.561, 0.241), 0.021, Y, brass)
        for y in [-0.411, 0, 0.411]:
            bolt((s * 0.641, y, 0.243), 0.016, X, copper)
    for layer, (n, rot) in enumerate([(5, 0), (4, P / 2), (3, 0), (2, P / 2)]):
        for i, y in enumerate(row(n, 0.198)):
            for j, x in enumerate([-0.224, 0.224]):
                with at(rot=(0, 0, rot)), at(
                    (x, y, 0.256 + 0.112 * layer),
                    rot=(0, 0, 0.04 * sin(3 * i + 5 * j) if layer >= 2 else 0),
                ):
                    c = tone("Hffd35a", 0.94 + 0.07 * cos(j + 3 * i + layer))
                    press(
                        O,
                        [
                            (0, 0.428, 0.181, 0.014),
                            (0.011, 0.439, 0.191, 0.016),
                            (0.095, 0.392, 0.155, 0.021),
                            (0.109, 0.373, 0.146, 0.028),
                            (0.112, 0.345, 0.128, 0.028),
                        ],
                        c,
                        n=3,
                    )
                    if layer == 3:
                        # Sunburst mint mark and assay stamp on each exposed crown.
                        ring((-0.092, 0, 0.112), 0.046, 0.004, brass, n=14, k=5)
                        star((-0.092, 0, 0.114), 0.033, brass, 0.005, points=6, axis=Z)
                        digits((0.054, 0, 0.113), "999", 0.073, copper, Z)
    note(load="precious")
    edit(
        "Cast twenty-eight bevelled ingots with a real draft angle, layered crosswise on a baize-lined skid with a low bolted steel lip. Stamped a six-pointed mint seal and assay figures into the four top bars"
    )


def royal_harp():
    # Low travelling shoes cantilever beneath the overhanging soundbox.
    with part("Shoes"):
        for s in sides:
            box((0.099, 0.144 * s, -0.022), (1.271, 0.129, 0.046), walnut, 0.009)
            for x in [-0.493, 0.671]:
                box((x, 0.144 * s, -0.017), (0.063, 0.14, 0.056), brass, 0.006)
            box((0.409, 0.198 * s, 0.033), (0.604, 0.024, 0.103), rosewood, 0.009)
        for x in [-0.368, 0.362]:
            box((x, 0, -0.021), (0.103, 0.413, 0.04), chestnut, 0.007)
        beam((-0.463, 0, -0.015), (0.016, 0, 0.521), 0.042, gun, 0.009)
    focus("Shoes", "Remove the rail shoes and prop before seating the harpist.")
    # Grand concert, bass on the right. Keep the widest pedal accessible.
    for s in sides:
        for q in sides:
            box(
                (0.387 + s * 0.256, q * 0.137, 0.03),
                (0.093, 0.108, 0.06),
                walnut,
                0.017,
            )
    press(
        (0.383, 0, 0),
        [
            (0.046, 0.616, 0.367, 0.048),
            (0.064, 0.681, 0.424, 0.071),
            (0.106, 0.681, 0.424, 0.071),
            (0.136, 0.649, 0.391, 0.07),
            (0.214, 0.565, 0.364, 0.068),
            (0.25, 0.552, 0.321, 0.06),
        ],
        rosewood,
    )
    gasket((0.383, 0, 0.083), 0.675, 0.417, 0.068, 0.012, bright, Z)
    for i, y in enumerate(row(7, 0.048)):
        beam(
            (0.119, y, 0.144),
            (0.014, y, 0.062 + 0.017 * (i % 3)),
            (0.024, 0.023),
            brass,
        )
        box(
            (-0.006, y, 0.064 + 0.017 * (i % 3)),
            (0.086, 0.038, 0.024),
            burnished,
            0.006,
        )
        box((-0.028, y, 0.075 + 0.017 * (i % 3)), (0.036, 0.032, 0.009), walnut, 0.003)

    def post(p):
        turned(
            p,
            [
                (0.124, 0.209),
                (0.124, 0.287),
                (0.09, 0.319),
                (0.095, 0.355),
                (0.078, 0.426),
                (0.062, 0.507),
                (0.059, 1.407),
                (0.083, 1.521),
                (0.087, 1.574),
                (0.102, 1.607),
                (0.102, 1.732),
                (0.126, 1.768),
                (0.123, 1.807),
                (0.087, 1.843),
                (0.032, 1.855),
            ],
            burnished,
            28,
            warp=lambda a, r, z, i: (
                (r + 0.004 * cos(a * 12)) * cos(a),
                (r + 0.004 * cos(a * 12)) * sin(a),
                z,
            ),
        )
        for h, r in [
            (0.284, 0.124),
            (0.35, 0.094),
            (0.462, 0.072),
            (1.438, 0.07),
            (1.552, 0.09),
            (1.77, 0.12),
        ]:
            ring((0, 0, h), r, 0.012, bright, n=24, k=6)
        for j in range(10):
            with at(rot=(0, 0, j * T / 10)):
                lobe(
                    (0, -0.082, 1.577),
                    (0.048, 0.127, 0.057),
                    bright,
                    rot=(-1.462, 0, 0),
                )
        ell((0, 0, 1.865), (0.039, 0.039, 0.052), tourmaline)

    with at((0.569, 0, 0)):
        post(O)
    root = V((0.373, 0, 0.201))
    angle = 0.705
    # D-section sound chamber, spruce face and pierced rear keyholes.
    with at(root, (0, -angle, 0)):
        press(
            O,
            [
                (-0.04, 0.217, 0.306, 0.095, 0.0, 0.0),
                (0.021, 0.244, 0.318, 0.109),
                (0.43, 0.207, 0.251, 0.079),
                (1.363, 0.118, 0.168, 0.052),
                (1.726, 0.097, 0.113, 0.036),
            ],
            rosewood,
        )
        beam((0.121, 0, 0.009), (0.05, 0, 1.691), (0.029, 0.111), beech, 0.007)
        for side in sides:
            stick(
                (0.126, side * 0.052, 0.019),
                (0.053, side * 0.048, 1.68),
                0.005,
                gilt,
                n=6,
            )
        for j in range(5):
            h = 0.247 + 0.27 * j
            ell(
                (-0.123 + h * 0.044, 0, h),
                (0.018, 0.042 - 0.004 * j, 0.092 - 0.006 * j),
                choc,
                n=14,
            )
    # The cheek must close the triangle above the shortest string.
    poly(
        [
            (-0.767, 1.467),
            (-0.723, 1.436),
            (-0.625, 1.488),
            (-0.639, 1.596),
            (-0.608, 1.679),
            (-0.571, 1.731),
            (-0.681, 1.781),
            (-0.754, 1.729),
            (-0.782, 1.652),
        ],
        0,
        0.122,
        rosewood,
        F,
    )
    for s in sides:
        curl(
            [
                (-0.746, s * 0.062, 1.468),
                (-0.838, s * 0.066, 1.756),
                (-0.68, s * 0.074, 1.731),
                (-0.622, s * 0.072, 1.763),
            ],
            0.012,
            bright,
            n=6,
        )
        ell((-0.702, s * 0.063, 1.614), (0.032, 0.016, 0.055), brass, n=10)

    def neck(t):
        return (0.457 - 1.037 * t, 0, 1.562 + 0.157 * cos(5.81 * t) + 0.032 * t)

    pts = [neck(i / 36) for i in range(-4, 40)]
    strip(pts, 0.138, 0.159, walnut, Y)
    strip(pts, 0.151, 0.093, burnished, Y)
    for s in sides:
        tube([(x, s * 0.068, z + 0.058) for x, _, z in pts], 0.009, bright, n=6)
        disk((-0.597, s * 0.074, 1.723), 0.071, 0.031, brass)
        disk((-0.597, s * 0.091, 1.723), 0.044, 0.022, tourmaline)
        ring((-0.597, s * 0.1, 1.723), 0.041, 0.006, gilt, F, n=16, k=5)
    for i in range(47):
        t = i / 46
        x, _, z = neck(t)
        u = (root.x + 0.136 * cos(angle) - x) / (sin(angle) + 0.043 * cos(angle))
        base = (x, -0.028, root.z + (0.137 - u * 0.043) * sin(angle) + u * cos(angle))
        # Red Cs and dark blue Fs are landmarks for the musician.
        c = {0: cherry, 3: midnight}.get(i % 7, "eed9aa")
        disk((x, -0.073, z), 0.0096, 0.042, iron, b=0.001, n=8)
        cyl((x, 0.076, z), 0.0087, 0.027, chrome, Y, n=6)
        stick(base, (x, -0.093, z), 0.0034 - 0.0015 * t, c, n=5)
    note(load="precious")
    edit(
        "Rebuilt the concert harp with a fluted column, a curved brass action and a tapered sound chamber. Ran 47 individually pinned strings with red C and blue F markers and set seven brass pedals into the foot. Extended removable shoes under the overhanging soundbox"
    )


def valley_view(p, scale=1):
    # Small hard-edged gouache landscape in shallow raised layers.
    with at(p, scale=scale):
        w = 0.949
        z0 = -0.637
        box(O, (1.928, 0.041, 1.327), "85c9ce", 0.007)
        disk((-0.505, -0.02, 0.303), 0.205, 0.012, "ffdd8d", b=0.003, n=36)
        for x, y in [(0.249, 0.37), (-0.782, 0.177), (0.596, 0.262)]:
            flat_panel((x, -0.027, y), 0.336, 0.031, 0.007, 0.015, "fff2cf")
            flat_panel(
                (x + 0.024, -0.027, y + 0.022), 0.18, 0.041, 0.007, 0.021, "fff2cf"
            )

        def field(top, d, c):
            poly([(-w, z0), (w, z0)] + top[::-1], d, d * 2 - 0.034, c, F)

        field(
            [
                (-w, 0.157),
                (-0.827, 0.239),
                (-0.452, -0.012),
                (-0.167, 0.068),
                (0.18, 0.418),
                (0.324, 0.247),
                (0.437, 0.288),
                (0.803, 0.053),
                (w, 0.08),
            ],
            0.025,
            "5889a2",
        )
        poly(
            [
                (-0.037, 0.193),
                (0.18, 0.413),
                (0.317, 0.249),
                (0.269, 0.27),
                (0.22, 0.241),
                (0.137, 0.306),
                (0.089, 0.23),
                (0.054, 0.253),
            ],
            0.034,
            0.005,
            "fffae8",
            F,
        )
        field(
            [
                (-w, 0.104),
                (-0.649, 0.009),
                (-0.355, -0.084),
                (-0.183, -0.046),
                (0.106, 0.052),
                (0.472, 0.094),
                (0.744, 0.06),
                (w, -0.037),
            ],
            0.028,
            "82a373",
        )
        field(
            [
                (-w, -0.112),
                (-0.572, -0.212),
                (-0.232, -0.193),
                (0.125, -0.119),
                (0.491, -0.065),
                (w, -0.1),
            ],
            0.032,
            "dbb14c",
        )
        # A little church and its spire perched on the far hill.
        box((0.477, -0.049, 0.004), (0.251, 0.024, 0.126), "fff2cf", 0.001)
        box((0.452, -0.055, 0.082), (0.223, 0.018, 0.049), "bd5139", 0.002)
        box((0.578, -0.055, 0.055), (0.084, 0.023, 0.194), ivory, 0.002)
        poly(
            [(0.519, 0.149), (0.641, 0.149), (0.578, 0.304)], 0.066, 0.008, midnight, F
        )
        for x in (0.381, 0.432, 0.483, 0.577):
            box((x, -0.063, 0.014), (0.021, 0.018, 0.061), midnight, 0.002)
        for x, z, r in [
            (-0.265, -0.147, 0.144),
            (0.217, -0.092, 0.136),
            (0.294, -0.079, 0.18),
            (0.717, -0.096, 0.241),
            (0.825, -0.104, 0.146),
            (-0.805, -0.28, 0.484),
            (-0.684, -0.249, 0.354),
        ]:
            with at((x, -0.039, z), scale=r):
                poly(
                    [
                        (-0.25, 0),
                        (-0.15, 0.41),
                        (-0.207, 0.397),
                        (-0.071, 0.722),
                        (-0.15, 0.712),
                        (0.019, 1),
                        (0.204, 0.636),
                        (0.126, 0.669),
                        (0.241, 0.338),
                        (0.166, 0.361),
                        (0.29, 0),
                    ],
                    0,
                    0.064,
                    pine,
                    F,
                )
        field(
            [
                (-w, -0.198),
                (-0.724, -0.223),
                (-0.368, -0.331),
                (0.023, -0.357),
                (0.445, -0.254),
                (w, -0.187),
            ],
            0.041,
            "477157",
        )
        poly(
            [
                (-0.746, -0.631),
                (0.164, -0.631),
                (0.416, -0.464),
                (0.47, -0.39),
                (0.423, -0.336),
                (0.199, -0.277),
                (0.078, -0.21),
                (0.209, -0.147),
                (0.526, -0.089),
                (0.515, -0.078),
                (0.119, -0.148),
                (-0.005, -0.213),
                (0.057, -0.298),
                (0.237, -0.377),
                (0.135, -0.432),
                (-0.216, -0.529),
            ],
            0.067,
            0.013,
            "f8d88f",
            F,
        )
        # Distinct blue cab with a tiny cream shipment behind it.
        with at((-0.123, -0.074, -0.468)):
            for x in [-0.123, 0.115]:
                disk((x, 0, -0.014), 0.044, 0.019, ink, n=14)
                disk((x, -0.008, -0.014), 0.022, 0.016, white, n=12)
            flat_panel((0, 0, 0.029), 0.362, 0.066, 0.018, 0.022, "0b6388")
            flat_panel((0.047, 0, 0.088), 0.141, 0.103, 0.021, 0.024, "258ab1")
            box((0.057, -0.011, 0.099), (0.081, 0.01, 0.053), ice, 0.005)
            box((-0.089, 0, 0.105), (0.119, 0.018, 0.099), ivory, 0.012)
            box((-0.089, 0, 0.168), (0.073, 0.012, 0.04), white, 0.005)
            ell((-0.089, -0.008, 0.193), 0.019, cherry, n=8)
        for j in range(26):
            x = rng().uniform(0.52, 0.896)
            z = rng().uniform(-0.608, -0.306)
            disk(
                (x, -0.067, z),
                rng().uniform(0.006, 0.016),
                0.009,
                rng().choice([gold, white, orange]),
                n=7,
                b=0,
            )


def gallery():
    valley_view((0, 0, 0.817))
    box((0, 0.04, 0.817), (2.056, 0.069, 1.475), walnut, 0.016)
    for s in sides:
        with at((0, 0, 0.817), rot=(0, 0 if s > 0 else P, 0)):
            for flip in (False, True):
                w, d = (0.934, 0.643) if not flip else (0.643, 0.934)
                with at(rot=(0, P / 2 if flip else 0, 0)):
                    for l, h, y, col in [
                        (0, 0.034, 0.07, brass),
                        (0.032, 0.039, 0.042, "652e32"),
                        (0.07, 0.096, 0.072, burnished),
                        (0.164, 0.01, 0.075, brass),
                    ]:
                        a, b = w + l, d + l
                        poly(
                            [(-a, b), (a, b), (a + h, b + h), (-a - h, b + h)],
                            0,
                            2 * y,
                            col,
                            F,
                        )
                    for z in (d + 0.012, d + 0.093, d + 0.137):
                        stick(
                            (-w + d - z, -0.073, z),
                            (w + z - d, -0.073, z),
                            0.013,
                            bright,
                            n=8,
                        )
        ellipse = (s * 0.985, 0.088, 0.817)
        for q in sides:
            box(
                (s * 1.011, 0.069, 0.817 + q * 0.723),
                (0.142, 0.048, 0.089),
                walnut,
                0.009,
            )
            with at((s * 1.033, -0.082, 0.817 + q * 0.742), rot=(0, P / 4, 0)):
                box(O, (0.106, 0.046, 0.106), brass, 0.021)
                ell((0, -0.022, 0), (0.039, 0.027, 0.039), bright, n=12)
        disk(ellipse, 0.032, 0.045, brass, Y)
        stick((s * 0.985, 0.105, 0.817), (0, 0.102, 1.389), 0.006, copper, n=6)
        box((s * 0.836, 0, 0.037), (0.321, 0.303, 0.074), chestnut, 0.014)
    socket("Hanger", (0, 0.102, 1.389))
    edit(
        "Composed a relief landscape of Bluebell carrying a wedding cake up the valley to a hill chapel. Mitred the gilded frame and added its backboard, hanging wire and transport shoes"
    )


def jewel(p, r, c, rot=None, scale=(1, 1, 1)):
    # Brilliant cut. Star facets wind half a step between the table and girdle.
    with at(p, rot, scale), at(scale=r):
        v = [(0, 0, -0.82)]
        for n, w, z, a in [
            (16, 1, -0.032, 0),
            (16, 1, 0.042, 0),
            (8, 0.814, 0.229, 0.5),
            (8, 0.593, 0.324, 0),
        ]:
            v.extend(
                [
                    (w * cos((i + a) * T / n), w * sin((i + a) * T / n), z)
                    for i in range(n)
                ]
            )
        for j in range(16):
            a, b = j + 1, (j + 1) % 16 + 1
            facet(
                v, [(0, b, a), (a, b, b + 16, a + 16)], tone(c, 0.52 + 0.24 * (j % 3))
            )
        for j in range(8):
            a, b, d = 17 + 2 * j, 33 + j, 41 + j
            e = 17 + (2 * j + 2) % 16
            f, h = 33 + (j + 1) % 8, 41 + (j + 1) % 8
            facet(v, [(a, a + 1, b), (a + 1, e, b)], tone(c, 1.1 if j % 2 else 0.84))
            facet(
                v,
                [(b, e, h), (b, h, d), (e, f, h)],
                mix(c, ice, 0.04 + 0.069 * (j % 4)),
            )
        facet(v, [tuple(range(41, 49))], mix(c, ice, 0.319))


def pirate():
    oak0 = board("79402e")
    for x in sides:
        for y in sides:
            box((x * 0.475, y * 0.297, 0.054), (0.142, 0.137, 0.108), walnut, 0.016)
    box((0, 0, 0.094), (1.115, 0.742, 0.087), oak0, 0.016)
    for s in sides:
        for i in range(4):
            box(
                (0, s * 0.364, 0.161 + 0.107 * i),
                (1.087, 0.048, 0.105),
                tone(chestnut, 1.021 - 0.043 * i),
                0.007,
            )
            box(
                (s * 0.548, 0, 0.161 + 0.107 * i),
                (0.054, 0.768, 0.105),
                tone(oak0, 0.964 + 0.059 * i),
                0.008,
            )
        for x in sides:
            box((x * 0.414, s * 0.391, 0.295), (0.085, 0.031, 0.46), iron, 0.007)
            studs(
                (x * 0.414, s * 0.414, 0.159),
                (x * 0.414, s * 0.414, 0.469),
                4,
                0.017,
                Y,
                brass,
            )
            box((s * 0.575, x * 0.359, 0.296), (0.035, 0.061, 0.456), iron, 0.006)
            for z in (0.149, 0.481):
                bolt((s * 0.598, x * 0.353, z), 0.017, X, burnished)
        disk((s * 0.583, 0, 0.361), 0.084, 0.037, iron, X)
        disk((s * 0.622, 0, 0.361), 0.034, 0.069, burnished, X)
        ring((s * 0.635, 0, 0.246), 0.114, 0.022, burnished, X, n=18, k=7)
    # Lift the lid and see the misaligned stacks, loose gems and scattered doubloons.
    box((0, 0, 0.243), (1.051, 0.701, 0.274), baize, 0.011)
    for i, x in enumerate(row(9, 0.11)):
        for j, y in enumerate(row(6, 0.11)):
            with at((x, y, 0.381), rot=(0, 0, rng().uniform(0, 3))):
                count = 1 + (i * 13 + j * 7 + i * j) % 6
                dz = 0.016
                for k in range(count):
                    cyl(
                        (rng().uniform(-0.004, 0.004), 0, 0.007 + k * dz),
                        0.052,
                        0.016,
                        rng().choice([gilt, burnished, bright, chrome]),
                        n=10,
                        b=0.0015,
                    )
                if (i * 3 + j) % 7 == 3:
                    jewel(
                        (0.006, 0, dz * count + 0.037),
                        0.066,
                        ["J0d98a3", "Jd11b4a", "J328657"][i % 3],
                        (0.21, 0.23, 0),
                    )
                elif (i + j) % 3 == 1:
                    star((0, 0, dz * count + 0.001), 0.031, brass, 0.005, axis=Z)
    for x in sides:
        for d in sides:
            xx = x * 0.413 + 0.078 * d
            box((xx, 0.404, 0.498), (0.04, 0.058, 0.085), iron, 0.006)
            box((xx, 0.435, 0.532), (0.039, 0.034, 0.071), iron, 0.005)
            cyl((xx, 0.439, 0.569), 0.023, 0.041, brass, X)
    flat_panel((0, -0.395, 0.387), 0.205, 0.159, 0.021, 0.026, iron)
    # Oaken staves form a curved shell. Its inner surface remains visible.
    with part("Lid", (0, 0.439, 0.569)):
        for i in range(11):
            theta = (i + 0.5) * P / 11
            with at(
                (0, -0.367 * cos(theta), 0.542 + 0.367 * sin(theta)), rot=(-theta, 0, 0)
            ):
                box(
                    O,
                    (1.124, 0.052, 0.105),
                    tone(chestnut, 1.02 + 0.086 * sin(i * 2)),
                    0.006,
                )
        for s in sides:
            with at((s * 0.55, 0, 0.541), SIDE):
                poly(
                    [
                        (0.378 * cos(a * P / 20), 0.378 * sin(a * P / 20))
                        for a in range(21)
                    ],
                    0,
                    0.043,
                    oak0,
                )
            for x, w in [(s * 0.414, 0.086), (s * 0.551, 0.046)]:
                strip(
                    [
                        (x, -0.395 * cos(a * P / 24), 0.542 + 0.395 * sin(a * P / 24))
                        for a in range(25)
                    ],
                    w,
                    0.028,
                    iron,
                )
                for k in range(1, 8):
                    with at((x, 0, 0.542), rot=(-k * P / 8, 0, 0)):
                        bolt((0, -0.413, 0), 0.015, F, burnished)
            box((s * 0.413, 0.408, 0.596), (0.083, 0.069, 0.097), gun, 0.006)
            cyl((s * 0.413, 0.439, 0.569), 0.026, 0.112, burnished, X)
        box((0, -0.401, 0.573), (0.117, 0.039, 0.058), burnished, 0.009)
        flat_panel((0, -0.43, 0.487), 0.181, 0.235, 0.038, 0.042, burnished)
        disk((0, -0.451, 0.478), 0.032, 0.008, ink, n=16)
        poly(
            [(-0.016, 0.474), (0.017, 0.474), (0.031, 0.412), (-0.031, 0.412)],
            0.453,
            0.005,
            ink,
            F,
        )
        bolt((0, -0.454, 0.561), 0.017, F, bright)
    motion("Lid", "x", [-107, 0])
    note(clearance=["Lid"])
    edit(
        "Constructed the coffer around actual gold, silver and loose faceted stones. Hung an eleven-stave oak shell and key plate from a brass pin and set cast ring handles on the ends"
    )


def pearls():
    silk = "F21335a"
    press(
        O,
        [
            (0, 0.853, 0.615, 0.116),
            (0.052, 0.879, 0.632, 0.131),
            (0.116, 0.83, 0.592, 0.112),
            (0.126, 0.809, 0.569, 0.107),
        ],
        walnut,
    )
    gasket((0, 0, 0.059), 0.863, 0.616, 0.119, 0.008, bright, Z)
    # The strand and mannequin share the same section table.
    rows = [
        (0.123, 0.33, 0.232, 0.0),
        (0.154, 0.339, 0.233, 0),
        (0.405, 0.419, 0.253, 0.0),
        (0.722, 0.458, 0.224, 0.035),
        (0.891, 0.5, 0.185, 0.058),
        (1.028, 0.441, 0.169, 0.074),
        (1.148, 0.257, 0.166, 0.097),
        (1.223, 0.197, 0.154, 0.108),
        (1.401, 0.191, 0.147, 0.116),
        (1.432, 0.181, 0.138, 0.114),
    ]

    def rc(z):
        for a, b in zip(rows, rows[1:]):
            if a[0] <= z <= b[0]:
                return tuple(
                    u + (v - u) * (z - a[0]) / (b[0] - a[0]) for u, v in zip(a, b)
                )[1:]
        raise ValueError(z)

    skin([[(x * w, t + y * d, z) for x, y in circle(36)] for z, w, d, t in rows], silk)

    def pearl_path(t):
        z = 1.146 - 0.491 * max(0, cos(t)) ** 3.18 + 0.13 * (-min(0, cos(t)))
        w, d, y = rc(z)
        return V(((w + 0.04) * sin(t), y - (d + 0.037) * cos(t), z))

    # Sample by arc length, distributing larger pearls down towards the clasp.
    pts = [pearl_path(i * T / 512) for i in range(513)]
    acc = [0]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        acc.append(
            acc[-1]
            + (a - b).length / (0.029 + 0.019 * (0.5 + 0.5 * cos(T * i / 512)) ** 6)
        )
    count = 2 * round(acc[-1] / 4.28)
    centers = []
    for i in range(count):
        d = i * acc[-1] / count
        j = next(j for j in range(512) if acc[j + 1] >= d)
        t = (j + (d - acc[j]) / (acc[j + 1] - acc[j])) * T / 512
        p = pearl_path(t)
        centers.append(p)
        if i == 0 or i == count // 2:
            ell(p, (0.055, 0.046, 0.05), burnished, n=16)
        else:
            r = 0.03 + 0.018 * (0.5 + 0.5 * cos(t)) ** 6
            ell(p, r, mix("Jffefce", "Je9e0ec", 0.5 + 0.5 * sin(i * 9)), n=12, m=8)
    tube(centers, 0.012, bright, loop=True, n=6)
    for s in sides:
        # Studs pin the silk cord at the shoulders.
        stick((s * 0.273, 0.098, 1.148), (s * 0.228, 0.098, 1.148), 0.017, brass, n=8)
    ring((0, -0.225, 0.584), 0.043, 0.012, bright, F, n=16, k=5)
    outline = [
        (0.103 * sin(t) * (1 - 0.39 * cos(t)), 0.444 + 0.139 * cos(t))
        for t in [k * T / 24 for k in range(24)]
    ]
    poly(outline, 0.241, 0.057, burnished, F)
    tube([(x, -0.276, z) for x, z in outline], 0.011, bright, loop=True)
    jewel(
        (0, -0.29, 0.43), 0.095, tourmaline, (P / 2, 0, P / 8), scale=(1, 1.38, 0.739)
    )
    for x, z in outline[::2]:
        ell((x, -0.283, z), 0.015, "Jf6e8cc", n=8)
    edit(
        "Cut a midnight velvet bust and draped the graduated pearl strand over its changing shoulder section. Drew a pear-shaped pendant with inset pearls, a loop and a cut tourmaline drop"
    )


def sapphire():
    bluevelvet = "F174072"
    gemstone = "J103fb8"
    press(
        O,
        [
            (0, 1.01, 0.887, 0.194),
            (0.031, 1.069, 0.935, 0.219),
            (0.217, 1.053, 0.923, 0.213),
            (0.263, 1.003, 0.877, 0.202),
        ],
        bluevelvet,
        n=6,
    )
    gasket((0, 0, 0.063), 1.061, 0.93, 0.218, 0.009, burnished, Z, n=6)
    box((0, 0, 0.262), (0.941, 0.172, 0.032), midnight, 0.016)
    for s in sides:
        press(
            (0, 0.199 * s, 0.258),
            [
                (-0.037, 0.967, 0.369, 0.106),
                (-0.001, 0.999, 0.395, 0.142),
                (0.037, 0.946, 0.374, 0.134),
                (0.067, 0.851, 0.293, 0.104),
            ],
            cloth("315988"),
            n=6,
        )
    # The broad crown narrows into the shank, with open space below the stone.
    arcpts = []
    radii = []
    for j in range(41):
        t = 0.588 + (T - 1.176) * j / 40
        arcpts.append((0.323 * sin(t), 0, 0.542 + 0.328 * cos(t)))
        radii.append(0.043 + 0.037 * (0.5 + 0.5 * cos(t)) ** 4)
    tube(arcpts, radii, bright, n=12)
    for side in sides:
        taper_curve(
            [
                (0.184 * side, 0, 0.814),
                (0.187 * side, 0, 0.88),
                (0.219 * side, 0, 0.937),
            ],
            [0.07, 0.042, 0.021],
            bright,
        )
        for j in range(4):
            a = 0.63 + 0.159 * j
            with at((0, 0, 0.542), rot=(0, side * a, 0)):
                cyl((0, 0, 0.377), 0.049 - 0.005 * j, 0.039, brass, n=12)
                jewel((0, 0, 0.407), 0.041 - 0.005 * j, "Jb3dcf1")
    ring((0, 0, 0.892), 0.191, 0.019, bright, n=24)
    for i in range(6):
        with at(rot=(0, 0, i * T / 6 + P / 6)):
            taper_curve(
                [
                    (0.162, 0, 0.839),
                    (0.183, 0, 0.89),
                    (0.249, 0, 0.973),
                    (0.233, 0, 1.033),
                ],
                [0.022, 0.027, 0.014, 0.021],
                bright,
                n=8,
                steps=3,
            )
    jewel((0, 0, 0.987), 0.245, gemstone, (0, 0, P / 8))
    flat_panel((0, -0.467, 0.156), 0.213, 0.091, 0.017, 0.023, burnished)
    star((0, -0.481, 0.156), 0.04, midnight, 0.008, points=4)
    edit(
        "Opened out a split shoulder ring on a slotted double bolster. Built a tapered gold shank, six hooked claws, a brilliant-cut sapphire and two descending rows of white accent stones"
    )


def cello():
    # Both bouts are Bezier curves with sharp mitres at the four tips.
    resin = board("b75224")
    amber = board("d87735")
    ebony = board("291e25")
    pts = [(0, 0.292)]
    for a, b, c in [
        ((0.132, 0.292), (0.252, 0.328), (0.267, 0.476)),
        ((0.277, 0.552), (0.207, 0.593), (0.223, 0.636)),
        ((0.136, 0.592), (0.111, 0.786), (0.207, 0.758)),
        ((0.157, 0.782), (0.254, 0.881), (0.188, 1.013)),
        ((0.159, 1.078), (0.081, 1.102), (0, 1.102)),
    ]:
        pts.extend([tuple(x) for x in bez([pts[-1], a, b, c], 8)[1:]])
    pts = pts + [(-x, z) for x, z in pts[-2:0:-1]]

    def rim0(t):
        return [(x * t, 0.69 + (z - 0.69) * t) for x, z in pts]

    def slot(s):
        # The eyelets and the curved shaft form a single enclosed opening.
        path = [
            (0.068, 0.739),
            (0.057, 0.747),
            (0.057, 0.761),
            (0.066, 0.769),
            (0.079, 0.768),
            (0.089, 0.756),
            (0.09, 0.732),
            (0.086, 0.706),
            (0.096, 0.706),
            (0.085, 0.7),
            (0.091, 0.659),
            (0.102, 0.623),
            (0.117, 0.615),
            (0.129, 0.621),
            (0.126, 0.634),
            (0.115, 0.642),
            (0.128, 0.65),
            (0.142, 0.646),
            (0.149, 0.629),
            (0.145, 0.614),
            (0.131, 0.601),
            (0.106, 0.6),
            (0.094, 0.605),
            (0.079, 0.631),
            (0.071, 0.667),
            (0.072, 0.685),
            (0.059, 0.684),
            (0.073, 0.693),
            (0.081, 0.735),
            (0.079, 0.753),
            (0.073, 0.756),
        ]
        return [(s * x, z) for x, z in (path[::-1] if s > 0 else path)]

    with at(rot=(P / 2, 0, 0)):
        skin(
            [[(x, z, y) for x, z in rim0(0.968)] for y in [-0.091, 0.091]],
            rosewood,
            cap=False,
        )
        poly(pts, -0.091, 0.018, resin)
        with at((0, 0, 0.089)):
            cutout(pts, [slot(1), slot(-1)], 0.017, amber)
        for s in sides:
            tube([(x, z, 0.092 * s) for x, z in pts], 0.009, resin, n=7, loop=True)
            tube(
                [(x, z, 0.1 * s) for x, z in rim0(0.949)],
                0.0029,
                walnut,
                n=5,
                loop=True,
            )
    press(
        (0, 0.004, 0),
        [
            (1.031, 0.116, 0.149, 0.047),
            (1.097, 0.102, 0.155, 0.049),
            (1.152, 0.086, 0.091, 0.031, -0.059),
            (1.471, 0.069, 0.078, 0.025, -0.088),
            (1.51, 0.071, 0.081, 0.028, -0.088),
        ],
        resin,
    )
    # Crown string clearance above the tapered ebony fingerboard.
    press(
        O,
        [
            (0.842, 0.123, 0.028, 0.011, -0.129),
            (1.081, 0.096, 0.031, 0.012, -0.131),
            (1.481, 0.076, 0.029, 0.012, -0.137),
        ],
        ebony,
    )
    press(
        O,
        [
            (0.313, 0.028, 0.021, 0.008, -0.118),
            (0.396, 0.046, 0.022, 0.008, -0.135),
            (0.508, 0.128, 0.024, 0.011, -0.16),
            (0.524, 0.129, 0.014, 0.003, -0.164),
        ],
        ebony,
    )
    disk((0, -0.106, 0.321), 0.028, 0.025, walnut)
    with at((0, 0, 0.684)):
        cutout(
            [
                (-0.084, -0.193),
                (0, -0.204),
                (0.084, -0.193),
                (0.071, -0.163),
                (0.041, -0.14),
                (0.08, -0.111),
                (0.082, -0.094),
                (0.042, -0.094),
                (0.018, -0.131),
                (-0.018, -0.131),
                (-0.042, -0.094),
                (-0.082, -0.094),
                (-0.08, -0.111),
                (-0.041, -0.14),
                (-0.071, -0.163),
            ],
            [oval(0, -0.162, 0.016, 0.017, n=12)],
            0.022,
            beech,
        )
    box((0, -0.146, 1.484), (0.081, 0.023, 0.024), ebony, 0.005)
    press(
        O,
        [
            (1.47, 0.072, 0.095, 0.032, -0.085),
            (1.53, 0.086, 0.099, 0.026, -0.065),
            (1.69, 0.067, 0.098, 0.027, -0.021),
        ],
        resin,
    )
    for i, x in enumerate(row(4, 0.026)):
        s = 1 if i % 2 else -1
        z = 1.523 + i * 0.045
        cy = -0.077 + 0.013 * i
        cyl((s * 0.046, cy, z), 0.01, 0.155, ebony, X, n=10)
        ell((s * 0.121, cy, z), (0.028, 0.016, 0.033), ebony, rot=(0.6 * i, 0, 0))
        tube(
            [
                (x, -0.172, 0.502),
                (x, -0.177, 0.518),
                (x, -0.204 + 0.005 * abs(x / 0.039), 0.684),
                (x * 0.712, -0.158, 1.48),
                (x * 0.712, cy, z),
            ],
            0.0034 - 0.00039 * i,
            chrome,
            n=6,
        )
        ell((x, -0.181, 0.512), 0.0087, steel, n=8)
    cyl((0, -0.019, 1.73), 0.067, 0.095, resin, X, n=24)
    for s in sides:
        tube(
            [
                (
                    s * (0.045 + 0.019 * u),
                    -0.019 - (0.066 - 0.059 * u) * cos(10 * u),
                    1.73 + (0.066 - 0.059 * u) * sin(10 * u),
                )
                for u in [j / 36 for j in range(37)]
            ],
            0.011,
            amber,
            n=6,
        )
        ell((s * 0.066, -0.019, 1.73), 0.017, rosewood)
    cyl((0, 0, 0.179), 0.009, 0.274, steel, n=10)
    cyl((0, 0, 0.276), 0.023, 0.053, ebony)
    # A-frame with two padded hooks and a recessed stop for the endpin.
    for s in sides:
        box((s * 0.196, 0.066, 0.026), (0.063, 0.493, 0.052), ebony, 0.018)
        beam((s * 0.205, 0.194, 0.038), (s * 0.074, 0.164, 1.161), 0.044, walnut, 0.009)
        for y in (-0.125, 0.111):
            stick((s * 0.189, y, 0.047), (s * 0.189, y, 0.374), 0.017, iron, n=9)
        tube(
            [
                (s * 0.189, -0.125, 0.392),
                (s * 0.189, -0.123, 0.353),
                (s * 0.189, 0, 0.337),
                (s * 0.189, 0.111, 0.347),
                (s * 0.189, 0.111, 0.395),
            ],
            0.024,
            rubber,
        )
    box((0, 0.154, 1.14), (0.196, 0.053, 0.065), walnut)
    for s in sides:
        tube(
            [
                (s * 0.067, 0.14, 1.166),
                (s * 0.067, -0.107, 1.166),
                (s * 0.052, -0.144, 1.173),
            ],
            0.018,
            rubber,
        )
    box((0, 0, 0.033), (0.389, 0.081, 0.053), walnut)
    cyl((0, 0, 0.055), 0.035, 0.026, rubber)
    edit(
        "Shaped both bouts to a shared outline. Cut open f-holes through the spruce top and strung four wires from the tailpiece over a pierced maple bridge to separate pegs below the scroll. Gave the endpin a support and added a padded A-frame"
    )


def ceremonial():
    vermilion = board("a42d21")
    blackwood = board("43242e")
    for s in sides:
        x = s * 0.9
        for t in sides:
            box((x, t * 0.219, 0.036), (0.184, 0.119, 0.072), blackwood)
        box((x, 0, 0.107), (0.168, 0.628, 0.139), vermilion, 0.029)
        box((x, 0, 0.976), (0.104, 0.112, 1.785), blackwood, 0.016)
        for h in (0.201, 1.603, 1.69, 1.853):
            box((x, 0, h), (0.123, 0.13, 0.049), brass, 0.008)
        for t in sides:
            beam((x, 0.236 * t, 0.154), (x, 0.033 * t, 0.443), 0.062, vermilion, 0.009)
        beam(
            (s * 0.878, 0, 1.513),
            (s * 0.625, 0, 1.776),
            (0.061, 0.079),
            vermilion,
            0.008,
        )
        box((x, 0, 1.921), (0.127, 0.124, 0.101), blackwood, 0.023)
        ell((x, 0, 1.988), (0.045, 0.045, 0.066), burnished)
    poly(
        [
            (-1.181, 1.777),
            (-0.788, 1.702),
            (0.788, 1.702),
            (1.181, 1.777),
            (1.209, 1.887),
            (0.84, 1.833),
            (-0.842, 1.833),
            (-1.209, 1.887),
        ],
        0,
        0.166,
        vermilion,
        F,
    )
    tube(
        [
            (-1.192, -0.084, 1.823),
            (-0.81, -0.085, 1.766),
            (0.81, -0.085, 1.766),
            (1.192, -0.084, 1.823),
        ],
        0.009,
        gilt,
        n=6,
    )
    for s in sides:
        for t in sides:
            box((s * 0.328 + t * 0.043, 0, 1.666), (0.019, 0.026, 0.092), iron, 0.006)
        cyl((s * 0.328, 0, 1.632), 0.01, 0.097, brass, X)
    with part("Gong", (0, 0, 1.632)):
        for s in sides:
            for k in sides:
                tube(
                    [
                        (s * 0.33, k * 0.026, 1.633),
                        (s * 0.339, k * 0.057, 1.498),
                        (s * 0.302, k * 0.074, 1.393),
                        (s * 0.291, k * 0.054, 1.371),
                    ],
                    0.011,
                    "F872826",
                    n=8,
                )
            ring((s * 0.329, 0, 1.631), 0.025, 0.009, brass, X, n=12, k=6)
        # Hammered tam-tam lip, bright lathed belly, dark boss. Hollow rear.
        at0 = (0, 0, 0.879)
        turned(
            at0,
            [
                (0.062, 0.057),
                (0.142, 0.042),
                (0.172, 0.013),
                (0.366, 0.004),
                (0.585, -0.003),
                (0.609, -0.032),
                (0.61, -0.098),
                (0.636, -0.089),
                (0.644, -0.061),
                (0.642, 0.002),
                (0.622, 0.042),
                (0.553, 0.066),
                (0.424, 0.077),
                (0.297, 0.073),
                (0.184, 0.071),
                (0.127, 0.111),
                (0.058, 0.132),
            ],
            burnished,
            n=48,
            rot=(P / 2, 0, 0),
            warp=lambda a, r, z, i: (
                r * cos(a),
                r * sin(a),
                z + 0.002 * cos(13 * a + i),
            ),
            shade=lambda a, r, z, i: (
                mix("M855135", gilt, 0.72 + 0.094 * sin(4 * a + i))
                if 10 <= i < 15
                else mix("M33283a", "M9f6940", 0.61 + 0.17 * sin(5 * a + i))
            ),
        )
        for i, r in enumerate([0.209, 0.469, 0.521, 0.597]):
            ring(
                (0, [-0.072, -0.074, -0.072, -0.053][i], 0.879),
                r,
                [0.008, 0.006, 0.009, 0.016][i],
                brass if i < 2 else bright,
                F,
                n=48,
                k=5,
            )
        for s in sides:
            disk((s * 0.297, -0.027, 1.362), 0.033, 0.08, iron)
    # Felt striker rests in a clip, clear of the swinging brass.
    for z in (0.581, 0.846):
        box((0.943, -0.08, z), (0.21, 0.077, 0.033), brass, 0.009)
    with part("Striker", (0.986, -0.14, 0.5)):
        cyl((0.986, -0.141, 0.755), 0.021, 0.818, beech)
        cyl((0.986, -0.141, 0.475), 0.029, 0.254, blackwood)
        ell((0.986, -0.141, 1.163), (0.084, 0.084, 0.117), "Ff2e2ba", n=16, q=0.81)
        ring((0.986, -0.141, 1.116), 0.078, 0.01, bordeaux, n=16, k=6)
    motion("Gong", "x", [-12, 12])
    focus("Striker", "Remove the striker from the clips before posing it in a hand.")
    note(clearance=["Gong"])
    edit(
        "Formed a hollow hammered gong with an unpolished boss and lathe marks. Suspended it from twin scarlet cords below an upswept hardwood lintel and stowed the padded striker on the right"
    )


def slipper():
    from joinery import cushion

    # Profile station, half width, sole height, collar height, toe cover.
    profile = [
        (-0.621, 0.028, 0.236, 0.251, 1),
        (-0.581, 0.114, 0.196, 0.308, 1),
        (-0.495, 0.192, 0.174, 0.369, 1),
        (-0.342, 0.233, 0.171, 0.398, 1),
        (-0.197, 0.241, 0.176, 0.39, 0.91),
        (-0.143, 0.227, 0.187, 0.359, 0.54),
        (-0.086, 0.211, 0.218, 0.346, 0.24),
        (-0.016, 0.18, 0.274, 0.39, 0.12),
        (0.107, 0.153, 0.388, 0.471, 0.051),
        (0.247, 0.142, 0.506, 0.626, 0.068),
        (0.349, 0.166, 0.565, 0.731, 0.12),
        (0.449, 0.159, 0.586, 0.786, 0.158),
        (0.541, 0.132, 0.589, 0.807, 0.39),
        (0.59, 0.073, 0.596, 0.82, 0.75),
        (0.612, 0.008, 0.614, 0.811, 1),
    ]
    magic = "T96def7"
    shine = "Je4f9ff"
    iceblue = "Jaadcec"
    cushion(
        (0, 0, 0.092),
        0.713,
        1.447,
        0.177,
        "9e2854",
        piping="f1c25d",
        thick=0.013,
        grid=(16, 22),
    )
    # A flat hidden board under the cushion gives the heel a solid rest.
    box((0, 0, 0.036), (0.622, 1.23, 0.072), cloth("732345"), 0.031, k=2)
    for s in sides:
        for t in sides:
            with at((s * 0.314, t * 0.667, 0.092)):
                ring(O, 0.027, 0.009, burnished, n=12)
                for k in (-1, 0, 1):
                    stick(
                        O,
                        (
                            s * 0.052 + 0.024 * k,
                            t * 0.065 - k * 0.017,
                            0.02 * abs(k) - 0.079,
                        ),
                        0.012,
                        "Fdb9f4d",
                        0.019,
                        n=6,
                    )
    strip0 = []
    for y, w, z, h, k in profile[::-1]:
        strip0.append(
            [
                (u * w, y, z + d)
                for u, d in [
                    (-0.914, 0),
                    (0.919, 0),
                    (1, 0.019),
                    (0.944, 0.041),
                    (0.836, 0.049),
                    (-0.807, 0.049),
                    (-0.951, 0.041),
                    (-1, 0.017),
                ]
            ]
        )
    skin(strip0, iceblue)
    for s in sides:
        # Rolled translucent upper. Close the toe and open the instep.
        rows = []
        for y, w, z, h, k in profile:
            row0 = []
            for j in range(7):
                t = j / 6
                f = (1 - k * (1 - cos(t * P * 0.5)) + 0.04 * sin(t * P)) * w
                row0.append((s * f, y, z + 0.032 + (h - z - 0.032) * sin(t * P * 0.5)))
            rows.append(row0)
        surface(rows, magic, reverse=(s < 0), back=magic, thickness=0.015)
        tube([a[-1] for a in rows[3:]], 0.012, shine, n=6)
        tube([a[0] for a in rows], 0.006, gilt, n=6)
    for k, v in [(0, -1), (0.1, 1)]:
        pts = []
        for j in range(32):
            t = j / 31
            r = 0.029 + 0.079 * t**3
            a = v * (k + T * 1.37 * t)
            pts.append(
                (r * cos(a), 0.456 - 0.035 * t + 1.09 * r * sin(a), 0.17 + 0.393 * t)
            )
        tube(pts, 0.0057, bright, n=6)
    turned(
        (0, 0.43, 0),
        [
            (0.032, 0.142),
            (0.039, 0.151),
            (0.027, 0.192),
            (0.033, 0.351),
            (0.043, 0.453),
            (0.066, 0.512),
            (0.109, 0.564),
            (0.131, 0.582),
            (0.126, 0.593),
        ],
        magic,
        16,
        warp=lambda a, r, z, i: (r * cos(a), 1.09 * r * sin(a) + 0.037 - 0.074 * z, z),
    )
    cyl((0, 0.456, 0.157), 0.046, 0.031, bright)
    for j, z in enumerate([0.205, 0.527, 0.561]):
        ring(
            (0, 0.467 - 0.076 * z, z),
            [0.03, 0.081, 0.112][j],
            0.006,
            iceblue,
            n=16,
            k=6,
        )
    # Twin pleated satin loops gather under a glass butterfly clasp.
    for s in sides:
        with at((0, -0.215, 0.404), rot=(0, -0.126 * s, 0), scale=(s, 1, 1)):
            strip(
                [
                    (0.007, 0, 0),
                    (0.12, 0.014, 0.063),
                    (0.187, 0.024, 0.056),
                    (0.213, 0.018, 0.022),
                    (0.187, 0.011, -0.018),
                    (0.076, 0, -0.023),
                    (0.018, 0, -0.006),
                ],
                0.086,
                0.015,
                "F4f89bf",
                Y,
            )
            lobe(
                (0, 0.016, 0),
                (0.103, 0.212, 0.162),
                "F538ac2",
                rot=(0, 0, -1.17),
                curve=-0.198,
            )
    jewel((0, -0.219, 0.47), 0.079, "J5fbae8", (0.274, 0, 0.31))
    ring((0, -0.219, 0.449), 0.067, 0.009, bright, n=16)
    edit(
        "Lofted an open glass upper over a curved sole and shaped a separate flared heel. Closed the toe beneath a looped satin bow with an inset glass clasp. Stitched a piped cushion beneath both contact points"
    )


def silks():
    # The rack keeps the ends visible. The top roll can turn around its hollow core.
    skid(1.672, 1.196, n=8, c="855237")
    colors = ["db7855", "d5a233", "2a776c", "b03d5a", "e7ae7a", "395579"]
    entries = (
        [(y, 0.324) for y in row(3, 0.368)]
        + [(y, 0.644) for y in row(2, 0.368)]
        + [(0, 0.974)]
    )
    for s in sides:
        with at((s * 0.693, 0, 0.14), SIDE):
            poly(
                [(-0.591, 0), (-0.41, 0), (-0.574, 0.241), (-0.591, 0.241)],
                0,
                0.121,
                walnut,
            )
            poly(
                [(0.591, 0), (0.41, 0), (0.574, 0.241), (0.591, 0.241)],
                0,
                0.121,
                walnut,
            )
        x = 0.794 * s
        for t in sides:
            stick((x, t * 0.495, 0.131), (x, 0, 0.974), 0.027, brass, n=8)
        disk((x, 0, 0.974), 0.071, 0.092, walnut, X)
        disk((0.842 * s, 0, 0.974), 0.031, 0.043, burnished, X)
        disk((0.748 * s, 0, 0.974), 0.048, 0.052, burnished, X)

    def roll(j, c):
        turned(
            O,
            [(0.049, -0.738), (0.066, -0.738), (0.066, 0.738), (0.049, 0.738)],
            beech,
            n=16,
            closed=True,
        )
        turned(
            O,
            [
                (0.065, -0.704),
                (0.158, -0.704),
                (0.173, -0.698),
                (0.176, -0.668),
                (0.175, 0.667),
                (0.173, 0.696),
                (0.15, 0.704),
                (0.065, 0.704),
            ],
            cloth(c),
            n=28,
            closed=True,
            shade=lambda a, r, z, i: mix(
                cloth(c), "fff1e2", 0.035 + 0.102 * max(0, cos(a * 3 - 0.811))
            ),
        )
        for s in sides:
            with at(scale=(1, 1, s)):
                path = []
                for k in range(68):
                    a = k * 0.473
                    r = 0.062 + 0.00162 * k
                    path.append((r * cos(a), r * sin(a), 0.705))
                tube(path, 0.0057, cloth(tone(c, 0.758)), n=4)
                for v, d in [(0.544, 0.015), (0.583, 0.029), (0.619, 0.011)]:
                    cyl((0, 0, v), 0.177, d, cloth("ecd295"), n=24, b=0.002)
                cyl((0, 0, 0.642), 0.185, 0.039, cloth("57372e"), n=26, b=0.004)
        if j < 3:
            return
        # Woven diamond-and-sprig repeat following the actual curvature.
        for i in range(8):
            with at(rot=(0, 0, T * i / 8)):
                for k, z in enumerate(row(5, 0.205)):
                    with at((0, 0, z), rot=(0, 0, 0.177 * (k % 2))):
                        path = []
                        for t, u in [(0, -0.087), (0.322, 0), (0, 0.087), (-0.322, 0)]:
                            path.append((0.181 * cos(t), 0.181 * sin(t), u))
                        tube(path, 0.005, "Ff4c477", n=4, loop=True)
                        if j == 5:
                            with at((0.177, 0, 0), SIDE):
                                star(O, 0.041, "Fffdf9b", 0.007, points=6, axis=Z)
                        else:
                            ell((0.176, 0, 0), (0.008, 0.013, 0.026), "F863e38", n=7)

    for j, (y, z) in enumerate(entries):
        if j == 5:
            with part("IndigoRoll", (0, y, z)), at((0, y, z), SIDE):
                roll(j, colors[j])
        else:
            with at((0, y, z), SIDE):
                roll(j, colors[j])
    motion("IndigoRoll", "x")
    note(clearance=["IndigoRoll"])
    edit(
        "Wound six lengths of silk on open cores in a brass rack, with spiral roll ends and distinct bound selvedges. Draped the top three in a woven diamond repeat and supported the indigo roll on a free spindle"
    )
