"""Hollow headgear on a common oval block. The binding bears on the hairline.

Radii refer to the unscaled resident. The socket is 127 mm above face centre.
All hats here use the same frame, even for an asymmetric brim or a tilted crown.
"""

from pelt import *

MAIL_BLUE = "316fa0"
MAIL_RED = "c83132"
PARCHMENT = "fff1c8"
NIGHT = "263650"
PECAN = "773f26"
MAIZE = "f0a329"


def weave(c):
    if len(c) == 7 and c[0] in "kf":  # already knitted or felted
        return c[0] + tone(c, 1.083)[-6:]
    return "F" + tone(c, 1.083)[-6:]


def orbit(a, r, h, length=0.926):
    return V((r * cos(a), length * r * sin(a), h))


def binding(c, r=0.226, z=0, h=0.055, lean=0, top=0, n=40, length=0.926):
    """Separate rolled outer welt, normal to Z even at the tilted front."""
    turned(
        (0, 0, z),
        [
            (r - 0.014, 0.003),
            (r - 0.008, 0),
            (r - 0.002, 0.001),
            (r, 0.005),
            (r + lean, h - 0.004),
            (r + lean - 0.002, h),
            (r + lean - 0.013, h - 0.002),
        ],
        c,
        n=n,
        closed=True,
        warp=lambda a, b, z, i: orbit(a, b, z - top * sin(a), length),
    )


def cord(r, h, t, c, length=0.926, n=40, bias=0):
    tube(
        [orbit(a, r, h - bias * sin(a), length) for a in (j * T / n for j in range(n))],
        t,
        c,
        loop=True,
        n=6,
    )


def block(profile, c, warp=None, tone_at=None, n=40):
    seat = [
        (0.016, 0.144),
        (0.082, 0.131),
        (0.143, 0.094),
        (0.176, 0.054),
        (0.195, 0.016),
        (0.196, -0.002),
        (0.202, -0.007),
        (0.21, -0.008),
    ]
    start = len(seat)

    def point(a, r, z, j):
        p = orbit(a, r, z)
        return warp(p, a, j - start) if j >= start and warp else p

    def color(a, r, z, j):
        if j < start:
            return tone(c, 0.541 + 0.236 * j / start)
        return tone_at(a, r, z, j - start) if tone_at else c

    turned(O, seat + profile, c, n, warp=point, shade=color)


def flight_badge(p, scale=1, rot=None, accent="f6b12e", base=NIGHT):
    """An enamel parcel with two swept wings. Use from the front."""
    with at(p, rot, scale):
        for s in sides:
            with at(scale=(s, 1, 1)):
                poly(
                    [
                        (0.03, -0.014),
                        (0.052, -0.016),
                        (0.061, -0.009),
                        (0.052, -0.008),
                        (0.071, -0.003),
                        (0.078, 0.008),
                        (0.054, 0.004),
                        (0.084, 0.015),
                        (0.092, 0.031),
                        (0.031, 0.019),
                    ],
                    0,
                    0.0045,
                    accent,
                    F,
                )
        disk(O, 0.048, 0.01, base, b=0.002, n=20)
        ring((0, -0.005, 0), 0.043, 0.0028, accent, axis=Y, n=24, k=6)
        box((0, -0.006, 0), (0.057, 0.008, 0.038), PARCHMENT, 0.004)
        for s in sides:
            beam((s * 0.026, -0.011, 0.015), (0, -0.011, -0.003), 0.004, base, None)
            beam(
                (s * 0.027, -0.011, -0.016),
                (s * 0.009, -0.011, 0.003),
                0.0021,
                "c88432",
            )
        disk((0, -0.013, -0.004), 0.006, 0.004, MAIL_RED, n=10)


def peak(c, edge, depth=0.16, w=0.218, fall=0.048, lower=0.018, arch=0.043):
    """Lens-shaped visor made of five closed contours. Use actual curvature
    at both edges so the binding follows the camber all the way to the tips.
    """

    def xy(t, u, h):
        a = t * 1.193
        x = w * sin(a) * (1 + 0.071 * u)
        y = -0.187 * cos(a) - (0.023 + depth * max(0, 1 - abs(t) ** 2.494) ** 0.72) * u
        z = lower + arch * (1 - t * t) - fall * u * (1 - 0.57 * t * t) + 0.014 * t * t
        return V((x, y, z + h))

    knots = [-1 + j / 12 for j in range(25)]
    rails = []
    for t in knots:
        rail = [
            xy(t, u, h)
            for u, h in [
                (0.017, 0.004),
                (0.0, 0),
                (0.04, -0.005),
                (0.48, -0.006),
                (0.949, -0.006),
                (1, -0.003),
                (1, 0.003),
                (0.94, 0.006),
                (0.5, 0.006),
            ]
        ]
        rails.append(rail[::-1])
    skin(rails, weave(c))
    tube([xy(t, 0.984, 0) for t in knots], 0.0052, edge, n=7)
    tube([xy(t, 0.861, 0.0059) for t in knots], 0.0018, tint(c, "fff6dc", 0.451), n=5)


def mail_cap(c=MAIL_BLUE, edge="1c4169", accent="fcc146", mark=True):
    profile = [
        (0.217, -0.005),
        (0.221, 0.016),
        (0.226, 0.05),
        (0.229, 0.081),
        (0.217, 0.114),
        (0.184, 0.151),
        (0.137, 0.173),
        (0.076, 0.191),
        (0.016, 0.196),
    ]

    def point(p, a, j):
        deep = -0.026 * (sin(j * P / 8)) ** 1.772
        return p.x, p.y + deep, p.z + 0.009 * cos(6 * a) * sin(P * j / 8) ** 2

    block(
        profile,
        weave(c),
        point,
        lambda a, r, z, j: tint(c, edge, 0.15 * (cos(6 * a) + 1)),
        n=48,
    )
    binding(weave(edge), r=0.225, h=0.026, lean=0.002)
    cord(0.227, 0.025, 0.0033, accent)
    peak(c, edge, fall=0.044)
    for j in range(6):
        a = T * (j + 0.5) / 6
        path = [
            V(point(orbit(a, r + 0.001, z), a, k))
            for k, (r, z) in enumerate(profile)
            if k >= 1
        ]
        tube(path, 0.0033, weave(tint(c, edge, 0.569)), n=6)
    cyl((0, 0, 0.196), 0.026, 0.021, weave(edge), n=16, b=0.007)
    for j in (0, 1, 3, 4):
        a = T * (j + 0.122) / 6
        with at(point(orbit(a, 0.197, 0.136), a, 4.56), (-0.857, 0, a + P / 2)):
            disk(O, 0.01, 0.01, edge, b=0.001, n=12)
            ring((0, -0.005, 0), 0.008, 0.0025, accent, axis=Y, n=12, k=5)
    if mark:
        flight_badge((0, -0.229, 0.109), 1.131, (-0.39, 0, 0), accent)
    # Stitched leather tab and brass slider above the back seam.
    with at((0, 0.21, 0.032)):
        box(O, (0.133, 0.014, 0.035), PECAN, 0.005)
        gasket((-0.008, 0.009, 0), 0.041, 0.041, 0.005, 0.0042, brass, Y, n=2, k=6)
        for j in range(3):
            disk((0.021 + 0.016 * j, 0.007, 0), 0.0036, 0.004, "412825", n=8)


def courier_cap():
    mail_cap()
    edit(
        "Cut a curved visor with a stitched edge, join six cloth panels and fasten the back with a sliding leather strap. Pin the depot's winged envelope above the peak."
    )


def knit_cap(c=MAIL_RED, accent=PARCHMENT, low="782337", bobble=True):
    profile = [
        (0.219, 0.002),
        (0.233, 0.048),
        (0.234, 0.094),
        (0.221, 0.141),
        (0.189, 0.171),
        (0.147, 0.196),
        (0.083, 0.214),
        (0.036, 0.219),
    ]

    # Shift the pom over a softly leaning crown.
    def lean(p, a, j):
        f = (j / 7) ** 2
        return p.x - 0.061 * f, p.y + 0.027 * f, p.z + 0.0126 * cos(5 * a) * f

    block(
        profile,
        weave(c),
        lean,
        lambda a, r, z, j: tint(c, low, 0.171 + 0.096 * cos(10 * a)),
        n=60,
    )
    binding(weave(c), 0.247, -0.004, 0.077, n=48)
    for j in range(40):
        a = j * T / 40
        p = orbit(a, 0.244, 0.034)
        oval_form(
            p,
            (0.0135, 0.015, 0.036),
            weave(tint(c, low, 0.21)),
            (0.064, 0, a),
            q=0.837,
            n=8,
            m=6,
        )
    for z in [0.081, 0.144]:
        cord(0.236 if z < 0.12 else 0.221, z, 0.005, weave(accent))
    # A repeating two-colour stranded band, following the taper of the block.
    for i in range(22):
        a = T * i / 22

        def stitch(dx, t):
            p = orbit(a + dx, 0.236 - 0.007 * t - 0.004 * t * t, 0.092 + 0.049 * t)
            return p + V((-0.0055 - 0.005 * t, 0.004 + 0.002 * t, 0))

        shade = weave(accent if i % 2 == 0 else "f69d4d")
        tube(
            [stitch(0, 0), stitch(0.113, 0.5), stitch(0, 1), stitch(-0.113, 0.5)],
            0.0067,
            shade,
            n=5,
            loop=True,
        )
    if bobble:
        oval_form(
            (-0.061, 0.027, 0.251),
            (0.073, 0.07, 0.066),
            nap(accent),
            n=20,
            warp=lambda v: v * (1 + 0.047 * sin(15 * v.x) * cos(14 * v.z)),
        )
    with at((0.093, -0.218, 0.031), (0.0, 0, 0.407)):
        box(O, (0.056, 0.017, 0.053), weave(low), 0.005)
        poly(
            [
                (-0.02, -0.009),
                (-0.003, 0.015),
                (0.002, 0.009),
                (0.007, 0.013),
                (0.021, -0.009),
            ],
            0.009,
            0.005,
            accent,
            F,
        )
        disk((-0.011, -0.01, 0.014), 0.004, 0.005, "f3a539", n=8)


def beanie():
    knit_cap()
    edit(
        "Wrap a two-colour diamond pattern around the knitted crown, add a folded ribbed cuff, a mountain tag and an off-centre tuft."
    )


def safety_cap(c="f3a91b", stripe="ffeabc", rubber0="3b3335", lamp0=False):
    block(
        [
            (0.225, -0.006),
            (0.238, 0.023),
            (0.242, 0.064),
            (0.231, 0.11),
            (0.222, 0.133),
            (0.181, 0.176),
            (0.116, 0.192),
            (0.042, 0.198),
        ],
        c,
        n=44,
    )

    # Front overhang and narrow raised gutter around the sides.
    def gutter(a, r, h, j):
        return (
            r * cos(a),
            0.937 * r * sin(a) - max(0, -sin(a)) ** 3 * 0.079 * (r - 0.219) / 0.045,
            h - 0.035 * max(0, -sin(a)) ** 2 * (r - 0.219) / 0.045,
        )

    turned(
        O,
        [
            (0.221, 0.006),
            (0.254, 0.002),
            (0.265, 0.007),
            (0.269, 0.016),
            (0.263, 0.02),
            (0.256, 0.017),
            (0.225, 0.023),
        ],
        c,
        48,
        warp=gutter,
        closed=True,
    )
    binding(stripe, 0.244, 0.039, 0.026, n=44)
    shell = probe()
    for s in sides:
        path = [
            (0.094 * s, y, z)
            for y, z in [
                (-0.177, 0.097),
                (-0.155, 0.139),
                (-0.094, 0.186),
                (-0.018, 0.196),
                (0.099, 0.181),
                (0.166, 0.14),
                (0.19, 0.082),
            ]
        ]
        flute(
            path,
            [0.009, 0.019, 0.021, 0.023, 0.021, 0.018, 0.009],
            c,
            ry=0.018,
            right=X,
            n=9,
            q=0.659,
        )
        for j in range(3):
            p, normal = shell((s, 0.041 + 0.033 * j, 0.089 + 0.003 * j), (-s, 0, 0))
            with at(p, V(X).rotation_difference(normal).to_matrix()):
                oval_form(O, (0.006, 0.01, 0.014), rubber0, n=10, m=6, q=0.596)
                oval_form((0.005, 0, 0.006), (0.005, 0.011, 0.006), tone(c, 0.917), n=8)
    path = [
        (0, y, z)
        for y, z in [
            (-0.202, 0.082),
            (-0.182, 0.137),
            (-0.106, 0.19),
            (-0.013, 0.206),
            (0.11, 0.191),
            (0.188, 0.133),
            (0.219, 0.063),
        ]
    ]
    flute(
        path,
        [0.032, 0.038, 0.041, 0.04, 0.04, 0.039, 0.031],
        c,
        ry=0.021,
        right=X,
        n=10,
        q=0.535,
    )
    with at((0, -0.211, 0.094), (-0.23, 0, 0)):
        if lamp0:
            disk(O, 0.06, 0.069, rubber0, b=0.009, n=20)
            ring((0, -0.035, 0), 0.045, 0.009, brass, axis=Y, n=20, k=6)
            disk((0, -0.039, 0), 0.039, 0.01, "Lffe6a6", n=22)
        else:
            with at(rot=(0, P / 4, 0)):
                box(O, (0.089, 0.026, 0.089), rubber0, 0.008)
                box((0, -0.013, 0), (0.074, 0.008, 0.074), stripe, 0.005)
            for s in sides:
                beam(
                    (0, -0.02, 0.023), (0.027 * s, -0.02, -0.004), 0.01, rubber0, 0.002
                )
                beam(
                    (0, -0.02, 0.001), (0.022 * s, -0.02, -0.021), 0.009, rubber0, 0.002
                )
    box((0, 0.221, 0.021), (0.143, 0.029, 0.041), rubber0, 0.009)
    disk((0, 0.242, 0.021), 0.028, 0.022, "625866", n=14, b=0.004)
    disk((0, 0.256, 0.021), 0.014, 0.009, rubber0, n=12)


def hard_hat():
    safety_cap()
    edit(
        "Press three ribs into a vented hard shell. Give the brim a rain gutter, add a rear tension wheel and mark a chevron plate over the brow."
    )


def brim(
    c, edge, rise, r=0.395, inner=0.215, thick=0.012, width=1, depth=0.94, loops=0
):
    """Blocked felt or a swept braid. Draw a continuous lining and hem."""
    count = 48

    def at_brim(a, b, h):
        t = (b - inner) / (r - inner)
        return V((b * width * cos(a), b * depth * sin(a), h + rise(a, t)))

    top = [(r - 0.01, thick), ((inner + r) * 0.5, thick), (inner + 0.013, thick)]
    if loops:
        top = [
            (
                r - 0.008 - (r - inner - 0.016) * j / (loops * 2),
                thick + 0.0048 * (j % 2),
            )
            for j in range(loops * 2 + 1)
        ]
    profile = (
        [
            (inner, 0.003),
            (inner + 0.014, 0.0),
            ((inner + r) * 0.5, 0.0),
            (r - 0.009, 0.0),
            (r, 0.003),
            (r, thick - 0.003),
        ]
        + top
        + [(inner, thick - 0.003)]
    )
    turned(
        O,
        profile,
        c,
        count,
        warp=lambda a, b, h, j: at_brim(a, b, h),
        closed=True,
        shade=lambda a, b, h, j: tone(
            c, 0.866 if loops and j >= 6 and j % 2 == 0 else 1.019
        ),
    )
    pts = [j * T / count for j in range(count)]
    tube(
        [at_brim(a, r - 0.002, thick * 0.51) for a in pts],
        0.558 * thick,
        edge,
        n=7,
        loop=True,
    )


def blossom(p, r, c, heart="dc8526", rot=None, petals=8):
    with at(p, rot, r):
        for j in range(petals):
            a = T * j / petals
            with at(rot=(0, a, 0)):
                oval_form(
                    (0.541, -0.091, 0.0),
                    (0.476, 0.177, 0.242),
                    c,
                    (0, 0, -0.154 + 0.085 * (j % 2)),
                    n=8,
                    m=4,
                    shade=lambda v: tint(c, heart, -v.x * 0.414),
                )
        oval_form((0, -0.198, 0), (0.376, 0.278, 0.376), heart, n=12)


def leaf_pin(p, q, w, c="2a6942"):
    a, b = V(p), V(q)
    right = (b - a).cross(V(Y))
    lock(
        [a, a.lerp(b, 0.53) + V((0, -w * 0.562, 0)), b],
        w,
        c,
        0.306,
        right,
        steps=6,
        n=8,
    )
    brush(
        [a, a.lerp(b, 0.53) + V((0, -w * 1.098, 0)), b], w * 0.071, "b9ce72", n=5, k=4
    )


def garden_hat(c="e5ac5b", band="227166", garland=True):
    block(
        [
            (0.228, 0.001),
            (0.237, 0.081),
            (0.231, 0.114),
            (0.207, 0.146),
            (0.159, 0.166),
            (0.099, 0.174),
            (0.037, 0.177),
        ],
        weave(c),
        n=48,
    )
    brim(
        weave(c),
        weave("b8783d"),
        lambda a, t: 0.012
        - 0.037 * t
        + 0.024 * sin(2 * a + 0.461) * t * t
        + 0.011 * t * cos(3 * a),
        r=0.428,
        loops=8,
    )
    binding(weave(band), 0.238, 0.024, 0.071, 0.004)
    cord(0.242, 0.086, 0.004, weave("f7dd95"))
    for a, r in enumerate([0.235, 0.228, 0.213, 0.181, 0.119]):
        cord(
            r,
            [0.107, 0.122, 0.139, 0.158, 0.174][a],
            0.003,
            weave(tone(c, 0.862)),
            n=32,
        )
    if garland:
        with at((0.142, -0.186, 0.079), (-0.288, 0, 0.619)):
            for x, z in [
                (0.139, 0.027),
                (-0.108, 0.067),
                (-0.127, -0.036),
                (0.086, 0.119),
                (-0.03, 0.095),
            ]:
                leaf_pin((0, 0, 0.0), (x, -0.008, z), 0.031)
            blossom(
                (-0.056, -0.017, 0.023),
                0.046,
                "ffa831",
                heart="943a2a",
                rot=(0.131, -0.177, -0.216),
                petals=7,
            )
            blossom((0.016, -0.034, 0), 0.073, "ffefd4")
            blossom((0.079, -0.018, 0.042), 0.036, "e65c43", heart="ffb52b")
    from jubilee import ribbons

    ribbons((-0.076, 0.218, 0.061), (0.072, 0.161, 3.439), 0.294, weave(band), tail=0)


def sun_hat():
    garden_hat()
    edit(
        "Turn a dipping straw brim with a braided edge. Tie the sea-green ribbon behind the crown and assemble three offset wildflowers, including a cream daisy and five veined leaves."
    )


def toque(c="fffaea", band="bb302f"):
    profile = [
        (0.219, -0.004),
        (0.224, 0.023),
        (0.229, 0.098),
        (0.233, 0.144),
        (0.261, 0.156),
        (0.289, 0.188),
        (0.301, 0.239),
        (0.293, 0.289),
        (0.269, 0.33),
        (0.218, 0.362),
        (0.129, 0.378),
        (0.038, 0.38),
    ]

    def bulge(p, a, j):
        f = max(0, min(1, (j - 3) * 0.457, (11 - j) * 0.538))
        pinch = 0.5 + 0.5 * cos(11 * a + 0.197 * sin(4 * a) + 0.042 * j)
        q = 1 + (0.056 - 0.147 * pinch**2) * f
        return (
            p.x * q + 0.043 * f,
            p.y * q - 0.019 * f,
            p.z
            + f * (0.014 * sin(4 * a + 0.013 * j) - pinch**2 * 0.017 + 0.017 * cos(a)),
        )

    def val(a, r, z, j):
        t = 0.5 + 0.5 * cos(11 * a + 0.197 * sin(4 * a) + 0.042 * j)
        return tint(c, "b99672", 0.34 * t**4 if j > 3 else 0.057)

    block(profile, weave(c), bulge, val, n=88)
    binding(weave(c), 0.232, -0.005, 0.129, n=44)
    cord(0.233, 0.114, 0.006, weave(c))
    cord(0.232, 0.091, 0.0023, weave(band))
    binding(weave(band), 0.237, 0.012, 0.025, n=44)
    # Pinched pleats below the puff and two rows of pastry checks.
    for j in range(11):
        a = T * (j + 0.494) / 11
        p = orbit(a, 0.231, 0.113)
        q = V(bulge(orbit(a, 0.28, 0.187), a, 5))
        lock(
            [p, p.lerp(q, 0.5) + V((0.012 * cos(a), 0.012 * sin(a), 0.027)), q],
            0.018,
            c,
            0.449,
            right=(-sin(a), cos(a), 0),
            n=7,
            steps=4,
        )
    for j in range(24):
        a = T * j / 24
        with at(orbit(a, 0.237, 0.025), rot=(0, 0, a + P / 2)):
            box(O, (0.031, 0.006, 0.017), weave("fff7e9"), 0.002)
    with at((0, -0.222, 0.076)):
        oval_form((0, 0, 0), (0.066, 0.011, 0.04), weave(band), n=20)
        for s in sides:
            brush(
                [
                    (s * 0.004, -0.009, -0.025),
                    (s * 0.009, -0.011, 0.012),
                    (0.034 * s, -0.008, 0.025),
                ],
                0.0035,
                MAIZE,
            )
            for j in range(3):
                oval_form(
                    ((0.014 + j * 0.006) * s, -0.011, -0.012 + 0.012 * j),
                    (0.01, 0.0028, 0.005),
                    PARCHMENT,
                    (0, -0.643 * s, 0),
                    n=8,
                    m=4,
                )


def pastry_toque():
    toque()
    edit(
        "Pinch eleven unequal folds into one continuous pastry crown. Sew a checked red ribbon onto its tall band and embroider a pair of wheat ears on the front."
    )


def navy_badge(p, r, metal=brass, base=NIGHT, rot=None):
    with at(p, rot, r):
        disk(O, 1, 0.167, base, n=22, b=0.056)
        ring((0, -0.107, 0), 0.899, 0.052, metal, Y, n=22, k=6)
        cyl((0, -0.127, -0.104), 0.059, 1.079, metal, n=9)
        ring((0, -0.128, 0.502), 0.144, 0.047, metal, Y, n=11, k=5)
        stick((-0.324, -0.124, 0.189), (0.324, -0.124, 0.189), 0.052, metal, n=8)
        for s in sides:
            brush(
                [
                    (0, -0.123, -0.643),
                    (0.53 * s, -0.125, -0.453),
                    (0.51 * s, -0.119, -0.146),
                ],
                0.068,
                metal,
                k=6,
                tips=(0.986, 0.923),
            )
            with at((0.51 * s, -0.122, -0.184), scale=(s, 1, 1)):
                poly(
                    [(-0.202, -0.118), (0.061, 0.161), (0.143, -0.17)],
                    0,
                    0.11,
                    metal,
                    F,
                )


def yachtsman(c="fff9dc", base="162943", edge="e6a63c", plain=False):
    profile = [
        (0.22, -0.004),
        (0.226, 0.028),
        (0.22, 0.097),
        (0.251, 0.12),
        (0.299, 0.158),
        (0.313, 0.198),
        (0.299, 0.225),
        (0.252, 0.241),
        (0.165, 0.249),
        (0.05, 0.252),
    ]

    def point(p, a, j):
        f = max(0, min(1, (j - 1) / 3))
        return (
            p.x,
            p.y - 0.031 * f,
            p.z - f * (0.051 * sin(a) + 0.011 * cos(2 * a - 0.184)),
        )

    block(
        profile,
        weave(c),
        point,
        lambda a, r, z, j: tint(c, "a4805e", 0.359 * (j < 6)),
        n=48,
    )
    ring0 = [
        V(point(orbit(a, 0.311, 0.203), a, 5)) for a in [j * T / 48 for j in range(48)]
    ]
    tube(ring0, 0.0059, weave(c), n=6, loop=True)
    binding(weave(base), 0.237, 0.0, 0.124, lean=-0.005, top=0.006)
    peak("222034", "28223a", 0.152, 0.215, 0.056)
    # A pair of opposing braided cords gathered at the side studs.
    for s in sides:
        t = T * 0.036
        with at((s * 0.225, -0.059, 0.073), rot=(0, 0, s * (P / 2 - t))):
            disk(O, 0.028, 0.026, brass, b=0.005, n=15)
            disk((0, -0.013, 0), 0.019, 0.011, gilt, b=0.003, n=14)
            ring((0, -0.019, 0), 0.012, 0.0022, copper, Y, n=10, k=5)
    for j in sides:
        path = []
        for i in range(64):
            a = 1.317 * (i * 2 / 63 - 1)
            d = 0.237 + 0.0042 * j * sin(26 * a)
            path.append(
                (
                    d * sin(a),
                    -d * cos(a) * 0.951,
                    0.069 + 0.024 * sin(a) ** 2 + 0.0038 * j * cos(26 * a),
                )
            )
        tube(path, 0.0057, weave(edge), n=6)
    with at((0, -0.253, 0.134), (-0.568, 0, 0)):
        disk(O, 0.055, 0.092, weave(base), n=18, b=0.008)
        if plain:
            flight_badge((0, -0.047, 0), 1.24)
        else:
            navy_badge((0, -0.047, 0), 0.058, brass, base)


def captain_peak():
    yachtsman()
    edit(
        "Pull the top of the captain’s cap towards the visor, then trim it with two braided cords, brass side studs and a raised anchor insignia."
    )


def beret(c="972b41", leather="342332", sun="f6ba36", brush0=True):
    profile = [
        (0.224, -0.003),
        (0.244, 0.046),
        (0.284, 0.064),
        (0.298, 0.103),
        (0.27, 0.145),
        (0.218, 0.174),
        (0.148, 0.187),
        (0.071, 0.192),
        (0.017, 0.193),
    ]

    def lean(p, a, j):
        t = min(1, j * 0.399)
        return (
            p.x - 0.081 * t,
            p.y + 0.034 * t,
            p.z + t * (0.168 * p.x + 0.016 + 0.009 * sin(4 * a + 0.614)),
        )

    block(profile, weave(c), lean, n=48)
    binding(leather, 0.241, 0.012, 0.042, n=42)
    cord(0.242, 0.024, 0.0027, tone(leather, 1.571))
    flute(
        [
            (-0.081, 0.032, 0.179),
            (-0.087, 0.033, 0.204),
            (-0.078, 0.043, 0.218),
            (-0.069, 0.045, 0.224),
        ],
        [0.017, 0.013, 0.011, 0.008],
        weave(c),
        n=11,
    )
    with at((0.129, -0.181, 0.103), (-0.242, -0.102, 0.638)):
        if brush0:
            # A tiny kidney palette cast as an enamel pin.
            oval_form(
                O,
                (0.059, 0.012, 0.045),
                brass,
                n=16,
                warp=lambda v: (
                    v.x,
                    v.y,
                    v.z + 0.39 * max(-v.z, 0) * exp(-5 * (v.x - 0.351) ** 2),
                ),
            )
            disk((0.021, -0.011, -0.008), 0.009, 0.004, leather, n=10)
            for j, col in enumerate(["208d95", "e53f31", "ffdd52", "378c4f"]):
                a = 0.878 + 1.064 * j
                disk(
                    (0.039 * cos(a), -0.011, 0.027 * sin(a)),
                    0.009,
                    0.006,
                    "J" + col,
                    n=10,
                    b=0.002,
                )
            stick(
                (-0.036, -0.016, -0.045),
                (0.035, -0.019, 0.034),
                0.0042,
                leather,
                0.006,
                n=9,
            )
            stick((0.024, -0.019, 0.021), (0.04, -0.019, 0.039), 0.0064, brass, n=10)
            lock(
                [(0.04, -0.019, 0.039), (0.057, -0.017, 0.054), (0.054, -0.018, 0.066)],
                0.01,
                "ffcf67",
                right=Y,
                n=9,
                steps=4,
            )
        else:
            blossom(O, 0.063, sun)


def artists_beret():
    beret()
    edit(
        "Drape plum felt over a narrow leather binding with a raised stem and a miniature enamel palette pierced by an angled paintbrush."
    )


def flight_helmet(c="773923", edge="49252a", rim0=brass):
    profile = [
        (0.225, -0.004),
        (0.234, 0.034),
        (0.234, 0.071),
        (0.216, 0.125),
        (0.186, 0.165),
        (0.147, 0.19),
        (0.072, 0.214),
        (0.022, 0.219),
    ]
    block(profile, c, n=44)
    binding(edge, 0.235, -0.005, 0.035, n=44)
    for s in sides:
        # The side caps stand outside both the cheekbone and the ear.
        with at(scale=(s, 1, 1)):
            oval_form(
                (0.266, 0.024, -0.084),
                (0.041, 0.118, 0.153),
                c,
                (-0.091, 0, 0),
                n=18,
                q=0.813,
            )
            oval_form(
                (0.255, 0.028, -0.084),
                (0.031, 0.123, 0.164),
                nap("e9ba83"),
                (-0.091, 0, 0),
                n=18,
                q=0.814,
            )
            cyl((0.286, 0.014, -0.064), 0.09, 0.035, edge, X, b=0.009, n=20)
            ring((0.304, 0.014, -0.064), 0.074, 0.006, rim0, X, n=20, k=5)
            cyl((0.305, 0.014, -0.064), 0.063, 0.031, c, X, b=0.009, n=18)
            cyl((0.331, 0.014, -0.064), 0.011, 0.032, rim0, X, b=0.001, n=16)
            cyl((0.347, 0.014, -0.064), 0.024, 0.01, rim0, X, b=0.003, n=18)
            box((0.352, 0.014, -0.064), (0.002, 0.023, 0.003), edge, 0.0007)
            for j in range(3):
                box(
                    (0.322, 0.014, -0.109 + j * 0.045),
                    (0.009, 0.061 if j != 1 else 0.092, 0.0065),
                    edge,
                    0.003,
                )
            # Leather panel seams and a tuck behind the head.
            a0 = 1.121
            for a in [-a0, a0]:
                path = [orbit(a, r + 0.001, z + 0.001) for r, z in profile]
                tube(path, 0.0052, edge, n=6)
            for j in range(3):
                a = 1.292 - 0.174 * j
                p = orbit(a, 0.234, 0.052)
                with at(p, rot=(0, 0, a + P / 2)):
                    disk(O, 0.008, 0.009, rim0, n=9)
    box((0, 0.217, 0.034), (0.132, 0.017, 0.069), edge, 0.007)
    gasket((0, 0.23, 0.032), 0.078, 0.061, 0.009, 0.0058, rim0, Y, n=3, k=6)
    with part("Goggles", (0, 0.014, -0.064)):
        oblique("Goggles", X, [0, 24])
        for s in sides:
            with at(scale=(s, 1, 1)):
                # The band leaves the two hinge caps and slides over the brow.
                turned(
                    (0, 0.014, -0.064),
                    [
                        (0.013, 0.328),
                        (0.028, 0.328),
                        (0.03, 0.33),
                        (0.03, 0.338),
                        (0.028, 0.34),
                        (0.013, 0.34),
                    ],
                    edge,
                    18,
                    rot=axes(X),
                    closed=True,
                )
                strip(
                    [
                        (0.334, -0.006, -0.055),
                        (0.334, -0.063, -0.034),
                        (0.298, -0.146, 0.005),
                        (0.241, -0.21, 0.031),
                        (0.171, -0.248, 0.055),
                    ],
                    0.042,
                    0.009,
                    edge,
                    Z,
                )
                with at((0.101, -0.252, 0.064), (-0.59, 0, 0.264)):
                    disk(O, 0.09, 0.044, edge, n=24, b=0.008)
                    with at(rot=(P / 2, 0, 0)):
                        turned(
                            O,
                            [
                                (0.062, 0.012),
                                (0.089, 0.012),
                                (0.09, 0.028),
                                (0.079, 0.051),
                                (0.062, 0.052),
                                (0.059, 0.045),
                            ],
                            rim0,
                            n=24,
                            closed=True,
                        )
                    disk((0, -0.047, 0), 0.063, 0.014, "J175976", n=24, b=0.005)
                    oval_form(
                        (0, -0.048, 0),
                        (0.061, 0.019, 0.061),
                        "J2b85a0",
                        n=18,
                        m=10,
                        shade=lambda v: tint(
                            "13324e", "4ba8b7", 0.507 - 0.567 * v.z - 0.169 * v.x
                        ),
                    )
                    brush(
                        [
                            (-0.044, -0.06, 0.016),
                            (-0.034, -0.066, 0.048),
                            (0.016, -0.061, 0.044),
                        ],
                        0.0066,
                        "b9eef5",
                        k=6,
                    )
                    for j in [-1, 1]:
                        disk((0.065, -0.051, 0.028 * j), 0.0056, 0.008, gilt, n=8)
                box((0.016, -0.258, 0.071), (0.041, 0.021, 0.028), edge, 0.007)


def aviator():
    flight_helmet()
    note(clearance=["Goggles"])
    edit(
        "Wrap a stitched leather flying helmet in shearling. Hang two brass-rimmed goggles on a common 44-degree hinge with a shaped bridge and tinted lenses."
    )


def ranch_hat(c="b76c36", edge="70351e", star=True, slouch=False):
    def form(p, a, j):
        pinch = max(0, cos(a)) ** 2 if slouch else cos(a) ** 2
        lean = max(0, min(1, (j - 1) / 3))
        return (
            p.x * (1 - 0.191 * lean * max(0, -sin(a)) ** 2),
            p.y * (1 + 0.084 * lean) + 0.024 * lean,
            p.z - 0.038 * pinch * lean,
        )

    profile = [
        (0.221, -0.003),
        (0.226, 0.053),
        (0.218, 0.113),
        (0.207, 0.173),
        (0.19, 0.218),
        (0.158, 0.247),
        (0.118, 0.244),
        (0.084, 0.202),
        (0.037, 0.192),
    ]
    block(
        profile,
        weave(c),
        form,
        lambda a, r, z, j: tint(c, edge, 0.2 + 0.444 * (j >= 7)),
        n=42,
    )

    def shape(a, t):
        uplift = max(0, -cos(a)) ** 3 if slouch else cos(a) ** 6
        return (
            0.007
            + (0.12 * uplift + 0.016 * sin(a) - 0.008 * sin(3 * a)) * t * t
            - 0.016 * t
        )

    brim(
        weave(c),
        weave(edge),
        shape,
        0.427 if slouch else 0.452,
        0.21,
        0.017,
        depth=0.848,
    )
    binding(edge, 0.236, 0.021, 0.061, lean=-0.002)
    cord(0.235, 0.03, 0.0023, "d99249")
    cord(0.234, 0.074, 0.0023, "eec579")
    for j in range(12):
        a = T * j / 12
        if abs(a - 1.5 * P) < 0.21:
            continue
        with at(orbit(a, 0.236, 0.051), rot=(0, 0, a + P / 2)):
            disk(O, 0.012, 0.01, brass, n=10, b=0.002)
            disk((0, -0.0055, 0.0), 0.0055, 0.004, "168c88", n=8)
    if star:
        disk((0, -0.219, 0.068), 0.051, 0.018, "472d2a", n=19, b=0.004)
        star0 = [
            (
                (0.058 if j % 2 == 0 else 0.03) * sin(j * P / 5),
                0.068 + (0.058 if j % 2 == 0 else 0.03) * cos(j * P / 5),
            )
            for j in range(10)
        ]
        poly(star0, 0.23, 0.009, brass, F)
        disk((0, -0.236, 0.068), 0.016, 0.012, "J218789", b=0.004, n=14)
        ring((0, -0.238, 0.068), 0.017, 0.003, gilt, Y, n=16, k=5)
    if slouch:
        with at((0.192, -0.134, 0.065), (0.372, -0.421, 0.643)):
            # A barred feather tucks under the ribbon.
            path = bez(
                [
                    (0, 0.001, -0.021),
                    (0.034, -0.039, 0.037),
                    (0.053, 0.008, 0.154),
                    (0.033, 0.087, 0.251),
                ],
                11,
            )
            widths = [
                0.006,
                0.013,
                0.019,
                0.03,
                0.038,
                0.042,
                0.046,
                0.043,
                0.034,
                0.027,
                0.016,
                0.003,
            ]
            flute(
                path,
                widths,
                "90ad5e",
                ry=[0.32 * w for w in widths],
                right=X,
                n=10,
                colors=[
                    "345b4d",
                    "ebbc64",
                    "e29449",
                    "ce6e38",
                    "85a254",
                    "e6bf69",
                    "284537",
                    "81a858",
                    "447355",
                    "d39d48",
                    "e4b866",
                    "4a4732",
                ],
            )
            tube(
                [p - V((0, 0.296 * r, 0)) for p, r in zip(path, widths)],
                0.0027,
                ivory,
                n=6,
            )
            disk((0, -0.018, 0.006), 0.032, 0.023, brass, n=16, b=0.003)
            disk((0, -0.032, 0.006), 0.023, 0.014, "J265c58", b=0.004, n=14)


def stetson():
    ranch_hat()
    edit(
        "Block a pinched C-crown and curl the brim up at both sides. Fit a stitched leather band with brass rosettes and finish the front star with a cabochon."
    )


def silk_hat(c="232037", band="a62839", card=True):
    profile = [
        (0.227, -0.003),
        (0.239, 0.03),
        (0.236, 0.111),
        (0.24, 0.198),
        (0.257, 0.277),
        (0.27, 0.321),
        (0.27, 0.334),
        (0.259, 0.346),
        (0.231, 0.344),
        (0.133, 0.341),
        (0.037, 0.343),
    ]
    block(
        profile,
        c,
        n=44,
        tone_at=lambda a, r, z, j: tint(
            c, "83719a", 0.297 * max(0, cos(2 * a + 1.137)) ** 12 + 0.106 * (j > 4)
        ),
    )
    brim(
        c,
        "15162a",
        lambda a, t: 0.042 * (cos(2 * a) + 0.495) * t**1.892,
        0.349,
        0.221,
        0.016,
    )
    binding(weave(band), 0.249, 0.036, 0.082, lean=-0.004, n=44)
    for j in [0.051, 0.067, 0.086, 0.101]:
        cord(0.248, j, 0.00193, weave(tone(band, 0.826)), n=34)
    with at((0.174, -0.166, 0.086), (-0.011, -0.019, 0.813)):
        if card:
            # The tucked ace lets the resident work as the stage magician.
            with at((0.005, 0.002, 0.059), (-0.161, -0.31, 0)):
                box(O, (0.084, 0.007, 0.116), "fcf4d9", 0.003)
                gasket((0, -0.004, 0), 0.074, 0.106, 0.007, 0.0012, "b7674b", F, k=5)
                for s in sides:
                    oval_form(
                        (s * 0.011, -0.005, 0.009),
                        (0.014, 0.003, 0.014),
                        "bd2134",
                        n=10,
                        m=6,
                    )
                poly(
                    [(-0.024, 0.009), (0, -0.023), (0.024, 0.009)],
                    0.005,
                    0.003,
                    "bd2134",
                    F,
                )
                poly(
                    [(-0.006, -0.039), (0, -0.029), (0.006, -0.039), (0, -0.048)],
                    0.004,
                    0.003,
                    "bd2134",
                    F,
                )
        from jubilee import ribbons

        ribbons((0, -0.016, -0.007), (0.123, -0.095, 0), 0.214, weave(band), tail=0)
    cord(0.268, 0.332, 0.006, "151628", n=44)


def silk_top():
    silk_hat()
    edit(
        "Flare the silk crown over a rolled black brim and a pleated wine-red ribbon. Tuck a painted heart card behind the small bow at the side."
    )


def arcane(c="3d3c82", accent="e69f37"):
    # The curved crown points back down under its own weight.
    def shape(p, a, j):
        f = min(1, j / 4)
        return (
            p.x + 0.037 * f**4,
            p.y - 0.019 * f**4,
            p.z + 0.018 * cos(a * 3 + 0.07 * j) * f,
        )

    block(
        [
            (0.223, 0.003),
            (0.234, 0.058),
            (0.231, 0.109),
            (0.201, 0.175),
            (0.152, 0.213),
            (0.088, 0.24),
            (0.05, 0.243),
        ],
        weave(c),
        shape,
        n=45,
    )
    bend = bez(
        [
            (0.022, -0.013, 0.197),
            (0.032, -0.071, 0.416),
            (0.271, -0.017, 0.618),
            (0.316, 0.109, 0.491),
        ],
        13,
    )
    widths = [
        0.157,
        0.16,
        0.151,
        0.138,
        0.119,
        0.114,
        0.1,
        0.084,
        0.078,
        0.061,
        0.043,
        0.033,
        0.015,
        0.003,
    ]
    flute(
        bend,
        widths,
        weave(c),
        n=22,
        right=Y,
        colors=lambda j, a: tint(c, "7560a7", 0.212 + 0.233 * cos(5 * a - j * 0.101)),
    )
    brim(
        weave(c),
        weave("252447"),
        lambda a, t: (0.033 * sin(3 * a + 0.484) + 0.014 * sin(a) - 0.027) * t,
        0.416,
        0.214,
        0.018,
    )
    binding(weave("2c2046"), 0.244, 0.026, 0.084, lean=-0.006)
    for r, h in [(0.244, 0.041), (0.24, 0.097)]:
        cord(r, h, 0.003, accent)
    with at((-0.129, -0.189, 0.095), (-0.145, -0.11, -0.519)):
        disk(O, 0.071, 0.023, brass, n=18, b=0.005)
        disk((0, -0.014, 0), 0.057, 0.008, "282048", n=18, b=0.003)
        outer = [
            (0.047 * cos(a), 0.047 * sin(a))
            for a in [0.98 + (T - 1.96) * j / 17 for j in range(18)]
        ]
        inner = [
            (0.031 + 0.04 * cos(a), 0.04 * sin(a))
            for a in [4.621 - (4.621 - 1.662) * j / 15 for j in range(16)]
        ]
        poly(outer + inner, 0.023, 0.009, gilt, F)
        disk((0.017, -0.021, 0.013), 0.009, 0.007, "fff4bd", n=8)
    cover = probe()
    for i, (x, z, r) in enumerate(
        [
            (-0.114, 0.151, 0.021),
            (-0.052, 0.206, 0.016),
            (0.042, 0.172, 0.015),
            (0.114, 0.198, 0.024),
            (0.07, 0.25, 0.013),
            (0.084, 0.322, 0.018),
            (0.144, 0.364, 0.011),
            (0.172, 0.427, 0.02),
            (-0.017, 0.344, 0.007),
        ]
    ):
        p, n = cover((x, -0.69, z), Y)
        if not p:
            continue
        badge = [
            (
                sin(a) * r * (1 if j % 2 == 0 else 0.321),
                cos(a) * r * (1 if j % 2 == 0 else 0.321),
            )
            for j, a in enumerate([j * P / 4 for j in range(8)])
        ]
        with at(p, V(F).rotation_difference(n).to_matrix()):
            poly(badge, 0.001, 0.005, gilt, F)
    # Golden bell at the tip, attached through its crown.
    p = bend[-1] - V((0, 0, 0.0115))
    ring(p, 0.014, 0.0037, brass, Y, n=13, k=5)
    with at(p - V((0, 0, 0.017))):
        turned(
            O,
            [
                (0.027, -0.044),
                (0.034, -0.042),
                (0.032, -0.035),
                (0.027, -0.032),
                (0.019, -0.003),
                (0.009, 0.011),
            ],
            brass,
            n=14,
        )
        ell((0, 0, -0.045), 0.009, gilt, n=10)


def wizard_hat():
    arcane()
    edit(
        "Curl a soft indigo crown forward and back towards its bell. Set a crescent clasp on the double cord, with little gold stars embedded along the fold."
    )


def jewel(p, rot, col, w=0.025, h=0.034):
    with at(p, rot, (w, w, h)):
        with at(rot=(P / 2, 0, 0)):
            turned(
                O,
                [
                    (1.241, -0.139),
                    (1.306, 0.012),
                    (1.146, 0.246),
                    (0.924, 0.342),
                    (0.872, 0.105),
                ],
                brass,
                n=10,
            )
            turned(
                O,
                [(1.018, 0.128), (0.974, 0.322), (0.62, 0.789), (0.327, 0.847)],
                "J" + col,
                n=9,
                shade=lambda a, b, z, j: tint(
                    col, ivory, 0.295 * max(0, cos(4 * a + 0.246 * j))
                ),
            )


def festival_crown(c="9f2942", metal="Md99423", gem="138690"):
    profile = [
        (0.219, 0.004),
        (0.237, 0.042),
        (0.227, 0.117),
        (0.201, 0.175),
        (0.159, 0.207),
        (0.081, 0.229),
        (0.029, 0.238),
    ]
    block(
        profile,
        weave(c),
        lambda p, a, j: p
        * (1 - 0.073 * (0.5 + 0.5 * cos(10 * a)) ** 1.641 * sin(P * j / 6)),
        n=60,
    )
    binding(metal, 0.241, 0.011, 0.097, n=60)
    cord(0.244, 0.105, 0.009, gilt, n=52)
    cord(0.242, 0.026, 0.009, gilt, n=52)
    # Open ogives with a pearl at each tip. Alternate the heights.
    for j in range(10):
        a = -P * 0.5 + T * j / 10
        k = j % 2
        p = orbit(a, 0.245, 0.062)
        with at(p, rot=(0, 0, a + P / 2)):
            crest = 0.186 - 0.044 * k
            for s in sides:
                path = bez(
                    [
                        (0.076 * s, 0.012, 0.041),
                        (0.04 * s, -0.01, 0.062),
                        (0.016 * s, -0.003, crest * 0.83),
                        (0, -0.005, crest),
                    ],
                    6,
                )
                flute(
                    path,
                    [0.015, 0.017, 0.016, 0.011, 0.01, 0.008, 0.008],
                    metal,
                    0.008,
                    right=X,
                    n=7,
                )
            ell((0, -0.005, crest), 0.019, gloss("fff4ca"), n=10)
            cyl((0, -0.005, crest - 0.015), 0.019, 0.009, metal, n=12)
            jewel((0, -0.004, 0.012), None, gem if not k else "bd2941", 0.021, 0.029)
            if not k:
                poly(
                    [(-0.018, 0.06), (0.0, 0.126), (0.018, 0.06), (0, 0.033)],
                    0.006,
                    0.009,
                    metal,
                    F,
                )
                ell((0, -0.011, 0.071), 0.009, "fff5cb", n=9)
    # Rolled velvet with a narrow faux ermine trim.
    binding(nap("ffe8bc"), 0.25, -0.019, 0.045, n=48)
    for j in range(20):
        a = T * j / 20
        p = orbit(a, 0.251, 0.002)
        oval_form(
            p, (0.006, 0.006, 0.01), "5b3844", (0, 0.291 * sin(4 * a), a), n=8, m=4
        )


def carnival_crown():
    festival_crown()
    edit(
        "Pierce the crown with alternating pearl-tipped arches. Seat ruby and turquoise cabochons around the velvet liner and turn an ermine cuff beneath them."
    )


def scout_hat():
    ranch_hat("688357", "563525", False, True)
    edit(
        "Turn up the left brim of the olive scout hat. Fasten a barred trail feather behind a brass-and-green pin and run two stitches around the leather band."
    )


def earflaps(c="317491", accent="fff1c9", red0="c6352b"):
    profile = [
        (0.219, 0.003),
        (0.226, 0.029),
        (0.231, 0.083),
        (0.213, 0.129),
        (0.182, 0.163),
        (0.115, 0.196),
        (0.076, 0.211),
        (0.031, 0.218),
    ]
    block(
        profile,
        weave(c),
        lambda p, a, j: (p.x * (1 - 0.021 * cos(a * 10)), p.y, p.z),
        n=60,
    )
    binding(nap(accent), 0.241, -0.021, 0.066, n=50)
    for r, z, ink0 in [
        (0.232, 0.054, red0),
        (0.23, 0.085, accent),
        (0.222, 0.114, red0),
    ]:
        cord(r, z, 0.0053, weave(ink0))
    shell = probe()
    for j in range(22):
        a = T * j / 22
        for s in (-1, 1):
            pts = []
            for k in [-1, 0, 1]:
                u = a + k * 0.064 * s
                p, n = shell(orbit(u, 0.7, 0.143 + 0.019 * k), (-cos(u), -sin(u), 0))
                pts.append(p + n * 0.0016)
            tube(pts, 0.0043, weave(accent), n=6)
    oval_form(
        (0, 0, 0.251),
        (0.061, 0.061, 0.062),
        nap(red0),
        n=18,
        warp=lambda v: v
        * (1 + 0.075 * sin(17 * v.x) * sin(18 * v.y) + 0.042 * sin(21 * v.z)),
    )
    for s in sides:
        with at(scale=(s, 1, 1)):
            path = [
                (0.231, 0.018, 0.052),
                (0.251, 0.001, 0.009),
                (0.266, 0.001, -0.068),
                (0.268, 0.006, -0.135),
                (0.27, -0.001, -0.189),
                (0.267, -0.002, -0.212),
            ]
            widths = [0.072, 0.102, 0.109, 0.094, 0.068, 0.021]
            flute(
                path,
                widths,
                weave(c),
                [0.026, 0.028, 0.029, 0.026, 0.021, 0.013],
                right=Y,
                n=18,
            )
            flute(
                [V(p) - 0.012 * V(X) for p in path],
                [w + 0.008 for w in widths],
                nap(accent),
                0.021,
                right=Y,
                n=16,
            )
            with at((0.28, -0.001, -0.125), rot=SIDE):
                disk(O, 0.03, 0.016, PECAN, Z, n=14, b=0.003)
                ring((0, 0, 0.009), 0.024, 0.002, "d59859", Z, n=14, k=5)
                for j in sides:
                    cyl((j * 0.008, 0, 0.009), 0.004, 0.004, "39232b", n=8)
                box((0, 0, 0.012), (0.016, 0.004, 0.004), accent, 0.001)
            for i in range(3):
                q = []
                for j in range(18):
                    a = T * (i / 3 + j / 6)
                    q.append(
                        (
                            0.257 + 0.006 * cos(a) + 0.013 * (j / 17) ** 2,
                            -0.004 + 0.006 * sin(a) - 0.025 * j / 17,
                            -0.201 - 0.00593 * j,
                        )
                    )
                tube(q, 0.0062, weave([c, accent, red0][i]), n=6)
            oval_form((0.27, -0.029, -0.321), (0.036, 0.034, 0.034), nap(accent), n=12)


def wool_flaps():
    earflaps()
    edit(
        "Set a red wool pom above a cross-stitch band. Line the two buttoned flaps in fleece and braid the three colours together into tasseled ties."
    )


def souwester(c="f4ad22", base="c96a21", patch=True):
    profile = [
        (0.226, -0.004),
        (0.243, 0.022),
        (0.233, 0.084),
        (0.227, 0.121),
        (0.212, 0.148),
        (0.162, 0.179),
        (0.113, 0.191),
        (0.041, 0.196),
    ]

    def crown(p, a, j):
        return (
            p.x * (1 + 0.012 * cos(a * 6)),
            p.y + 0.016 * j / 7,
            p.z - 0.032 * sin(a) * j / 7,
        )

    block(profile, c, crown, n=48)
    binding(base, 0.248, 0.026, 0.04, n=44, lean=-0.006)
    cord(0.246, 0.045, 0.0045, weave("ffe39c"))

    # Cut a long back with a turned hem. The roll above the eyes sheds rain.
    def corner(a, r, z, i):
        t = (r - 0.222) / 0.115
        aft = max(0, sin(a))
        return (
            (r - 0.012 * t) * cos(a),
            0.972 * r * sin(a) + t * 0.037 * aft,
            aft * (-0.046 * t - 0.012 * t * t)
            - 0.029 * t
            + z
            + 0.07 * t * max(0, -sin(a)) ** 2,
        )

    turned(
        O,
        [
            (0.222, 0.004),
            (0.264, 0.003),
            (0.311, 0.001),
            (0.331, 0.001),
            (0.338, 0.006),
            (0.338, 0.016),
            (0.333, 0.019),
            (0.307, 0.016),
            (0.266, 0.018),
            (0.222, 0.02),
        ],
        c,
        n=52,
        warp=corner,
        closed=True,
        shade=lambda a, r, h, j: tint(c, "b66a24", 0.389 if j < 4 else 0),
    )
    for r, h, t in [(0.336, 0.016, 0.007), (0.314, 0.017, 0.0025)]:
        tube([corner(T * j / 52, r, h, 0) for j in range(52)], t, base, n=6, loop=True)
    for j in range(6):
        a = T * (j + 0.5) / 6
        path = [
            crown(orbit(a, r + 0.001, z + 0.002), a, k)
            for k, (r, z) in enumerate(profile)
            if k >= 2
        ]
        tube(path, 0.0035, base, n=6)
    for s in sides:
        with at((s * 0.217, -0.047, 0.08), (-0.324, 0, 1.351 * s)):
            for j in sides:
                disk((j * 0.021, 0, 0), 0.012, 0.015, PECAN, n=10)
                ring((j * 0.021, -0.008, 0), 0.01, 0.0029, brass, Y, n=12, k=5)
    if patch:
        with at((-0.124, -0.179, 0.102), (-0.381, 0.1, -0.59)):
            oval_form(O, (0.068, 0.012, 0.038), NIGHT, n=14)
            oval_form((0.009, -0.009, 0), (0.034, 0.007, 0.019), PARCHMENT, n=11)
            poly([(-0.02, 0), (-0.041, 0.018), (-0.041, -0.018)], 0.01, 0.005, MAIZE, F)
            disk((0.023, -0.017, 0.003), 0.004, 0.004, NIGHT, n=8)


def oilskin():
    souwester()
    edit(
        "Grade the oilskin bill from a raised front roll to a low streaming back. Fit six sealed seams, ventilation eyelets and a little sardine patch."
    )


def fire_helm(c="b2231e", edge="54272a"):
    # A crested ridge and flared rear cape keep water off the collar.
    block(
        [
            (0.226, -0.003),
            (0.242, 0.029),
            (0.239, 0.083),
            (0.216, 0.132),
            (0.198, 0.166),
            (0.153, 0.189),
            (0.083, 0.219),
            (0.032, 0.226),
        ],
        gloss(c),
        n=40,
    )

    def brimline(a, t):
        return (
            0.019 - t * (0.029 + 0.075 * max(0, sin(a)) ** 2) + t * 0.019 * cos(2 * a)
        )

    brim(gloss(c), edge, brimline, 0.337, 0.225, 0.024, 0.924, 1.093)
    binding(edge, 0.248, 0.023, 0.054, n=40)
    cord(0.247, 0.071, 0.009, brass, n=38)
    for i in range(3):
        x = (i - 1) * 0.102
        r = 0.034 if i == 1 else 0.017
        path = [
            (x, y, z - 0.026 * abs(i - 1))
            for y, z in [
                (-0.179, 0.11),
                (-0.131, 0.19),
                (-0.04, 0.238),
                (0.051, 0.234),
                (0.136, 0.194),
                (0.18, 0.151),
                (0.203, 0.069),
            ]
        ]
        flute(path, [r * 0.61, r, r, r, r, r * 0.95, r * 0.595], c, n=11, q=0.716)
    with at((0, -0.236, 0.111), (-0.202, 0.0, 0.0)):
        crest = [
            (-0.104, 0.049),
            (-0.068, 0.083),
            (0, 0.098),
            (0.068, 0.083),
            (0.104, 0.049),
            (0.089, -0.041),
            (0, -0.087),
            (-0.089, -0.041),
        ]
        poly(round_loop(crest, 0.018, 3), 0.0, 0.03, brass, F)
        from handprops import ticket

        with ticket("812326", 176, 160) as a:
            a.text("fff2d3", "FIRE", 50, 64, 72, 23, 1.341)
            a.text("f3ba4b", "04", 50, 32, 32, 25, 1.285)
        from screenprint import plate

        plate(
            (0, -0.017, 0),
            0.178,
            0.162,
            0.011,
            0.008,
            "edb354",
            loop=round_loop([(0.882 * x, 0.865 * z) for x, z in crest], 0.013, 3),
        )
        for s in sides:
            disk((s * 0.089, -0.019, 0.034), 0.008, 0.007, gilt, n=9)


def flying_lid(rally=False):
    import numpy as np

    c = "f9b72d" if rally else "f8f1d8"
    dark = "293044"
    accent = "c53025" if rally else "ec702b"
    profile = [
        (0.234, -0.005),
        (0.261, 0.004),
        (0.265, 0.044),
        (0.243, 0.101),
        (0.21, 0.146),
        (0.166, 0.167),
        (0.091, 0.18),
        (0.025, 0.183),
    ]
    if not rally:
        profile = [
            (r + (0.012 if i < 4 else 0), z * 1.12) for i, (r, z) in enumerate(profile)
        ]
    block(profile, c, n=40)
    binding(dark, 0.255, -0.01, 0.028, n=42)
    for s in sides:
        with at(scale=(s, 1, 1)):
            tube(
                (
                    [
                        (0.041, y, z)
                        for y, z in [
                            (-0.24, 0.013),
                            (-0.241, 0.052),
                            (-0.204, 0.117),
                            (-0.14, 0.167),
                            (-0.06, 0.199),
                            (0.04, 0.206),
                            (0.119, 0.177),
                            (0.203, 0.128),
                            (0.238, 0.071),
                            (0.243, 0.02),
                        ]
                    ]
                    if not rally
                    else [
                        (0.041, y, z)
                        for y, z in [
                            (-0.229, 0.013),
                            (-0.24, 0.046),
                            (-0.207, 0.1),
                            (-0.148, 0.161),
                            (-0.061, 0.176),
                            (0.041, 0.181),
                            (0.118, 0.167),
                            (0.201, 0.113),
                            (0.238, 0.051),
                            (0.234, 0.009),
                        ]
                    ]
                ),
                0.011,
                accent,
                n=6,
            )
            oval_form(
                (0.249, 0.006, -0.117),
                (0.039, 0.118, 0.178),
                dark,
                (0.118, 0, 0),
                n=18,
                m=10,
                q=0.765,
            )
            oval_form(
                (0.264, 0.006, -0.108),
                (0.037, 0.106, 0.181),
                c,
                (0.143, 0, 0),
                n=18,
                m=10,
                q=0.741,
            )
            cyl((0.276, 0, -0.118), 0.083, 0.054, accent, X, n=22, b=0.009)
            cyl((0.303, 0, -0.118), 0.068, 0.011, dark, X, n=21, b=0.003)
            cyl((0.324, 0, -0.118), 0.015, 0.043, steel, X, n=16, b=0.002)
            cyl(
                (0.345, 0, -0.118),
                0.042,
                0.014,
                brass if rally else c,
                X,
                n=20,
                b=0.005,
            )
            cyl((0.352, 0, -0.118), 0.024, 0.006, dark, X, n=15, b=0.001)
            for i in range(3):
                box(
                    (0.355, 0, -0.129 + i * 0.011), (0.006, 0.033, 0.004), steel, 0.0008
                )
            for j in range(2):
                cyl((0.292, 0.002, -0.238 - j * 0.025), 0.009, 0.013, accent, X, n=9)
    # An oblique continuation of the rear shell bridges the earpieces.
    rows = []
    for i in range(21):
        a = i * P / 20
        ca = cos(a)
        sa = sin(a)
        rows.append(
            [
                (ca * r, sa * (r - 0.026), z)
                for r, z in [
                    (0.223, 0.038),
                    (0.221, -0.154),
                    (0.241, -0.225),
                    (0.263, -0.211),
                    (0.264, -0.078),
                    (0.258, 0.043),
                ]
            ]
        )
    skin(rows, c)
    for z in [-0.193, -0.162]:
        tube(
            [
                (0.264 * cos(t), 0.238 * sin(t), z)
                for t in np.linspace(0.171, P - 0.171, 23)
            ],
            0.009,
            accent,
            n=6,
        )
    # A single pane, clear for the space suit and smoked for the rally.
    # Longitudes are concentric about the hinge axis throughout the travel.
    radius = 0.38

    def pane(a, u, r=radius):
        return r * sin(a), -r * cos(a) * cos(u), r * cos(a) * sin(u)

    with part("Visor", (0, 0, -0.118)), at((0, 0, -0.118)):
        oblique("Visor", X, [-55, 0])
        aa = np.linspace(-1.217, 1.217, 31)
        us = np.linspace(-0.466 if rally else -0.734, 0.511 if rally else 0.61, 15)
        glass0 = [[pane(a, u) for a in aa] for u in us]
        if not rally:
            mesh(
                sum(glass0, []),
                [(k, k + 1, k + 32, k + 31) for k in range(31 * 14) if k % 31 < 30],
                "Ga3dfed",
            )
        else:
            surface(glass0, "J165171", back="J27304d", thickness=0.0051)
        for row in [glass0[0], glass0[-1]]:
            tube(row, 0.012 if rally else 0.0085, dark if rally else accent, n=7)
        for s in sides:
            tube([pane(s * 1.217, u) for u in us], 0.013, dark, n=8)
            path = [
                (0.322 * s, -0.029, 0),
                (0.326 * s, -0.045, 0),
                (0.337 * s, -0.088, 0),
                (0.357 * s, -0.133, 0),
            ]
            strip(path, 0.039, 0.012, dark, Z)
            with at((0.318 * s, 0, 0), axes((s, 0, 0))):
                turned(
                    O,
                    [(0.018, -0.007), (0.049, -0.007), (0.049, 0.012), (0.018, 0.012)],
                    dark,
                    18,
                    closed=True,
                )
            for j in range(2):
                tube(
                    [
                        pane(
                            s * (0.754 + 0.144 * j + 0.751 * t),
                            0.339 - t,
                            radius + 0.003,
                        )
                        for t in np.linspace(0, 0.481 - j * 0.182, 7)
                    ],
                    0.0053 if j else 0.0075,
                    "d3f5fa",
                    n=7,
                )
    if rally:
        star((0, -0.23, 0.1), 0.061, "fff6e4", 0.021)
    else:
        for s in sides:
            with at((0.12 * s, 0.219, -0.059), rot=(0, 0, -0.438 * s)):
                box(O, (0.071, 0.027, 0.062), dark, 0.009)
                box((0, 0.015, 0), (0.048, 0.011, 0.027), "L92e8f8", 0.004)
