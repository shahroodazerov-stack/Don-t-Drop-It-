"""The cream line and the businesses on its route.

Passenger cars have a pressed footwell or a sealed cabin. These bodies
instead use an open cargo floor between the waist rails. Both rear leaves
can swing clear of a load and expose the fittings for the job at hand.
"""

from cars11 import *


@dataclass
class Coach:
    id: int
    width: float
    length: float
    r: float
    z: float
    color: str
    top: str
    front: float = 0.941
    back: float = 1.064
    tire: float = 0.251
    rim: str = BEAD
    rake: float = 0.139
    cab: float = 1.65
    waist: float = 1.297
    corner: float = 0.192
    kind: str = "work"

    def __post_init__(self):
        self.x = self.width * 0.5
        self.a = -self.length * 0.49
        self.b = self.length * 0.51
        self.deck = 2 * self.r + 0.137
        self.axles = [self.a + self.front, self.b - self.back]
        if self.id == 1167:
            self.axles = [self.axles[0], self.axles[1] - 0.71, self.axles[1] + 0.669]
        self.end = self.a + self.cab
        self.mid = (self.end + self.b) / 2
        self.span = self.b - self.end
        self.sill = self.r * 0.809
        self.q = self.x - 0.148
        self.open = self.z - self.deck - 0.196


def transit(ident):
    return Coach(
        ident,
        *[
            (
                2.167,
                5.622,
                0.392,
                2.727,
                "f8f3e6",
                "fff8ea",
                0.983,
                1.112,
                0.257,
                NICKEL,
                0.181,
                1.809,
                1.316,
            ),
            (
                1.957,
                4.952,
                0.376,
                2.422,
                "f8d79d",
                "c83e31",
                0.921,
                0.94,
                0.237,
                "ad3430",
                0.148,
                1.656,
                1.267,
                0.239,
                "white",
            ),
            (
                1.846,
                4.096,
                0.312,
                2.204,
                "84d2b1",
                WHEAT,
                0.809,
                0.914,
                0.183,
                "27957a",
                0.182,
                1.576,
                1.142,
                0.239,
                "cap",
            ),
            (
                2.163,
                5.603,
                0.381,
                2.619,
                "1c7882",
                WHEAT,
                0.939,
                1.095,
                0.244,
                "257180",
                0.158,
                1.748,
                1.248,
                0.263,
                "white",
            ),
            (
                2.117,
                5.113,
                0.374,
                2.619,
                "f5b0b8",
                WHEAT,
                0.943,
                1.097,
                0.252,
                "dd5a71",
                0.109,
                1.697,
                1.231,
                0.211,
                "white",
            ),
            (
                2.211,
                6.497,
                0.422,
                2.848,
                "3274a8",
                "fff0d0",
                1.234,
                1.446,
                0.268,
                CHROME,
                0.125,
                1.812,
                1.347,
            ),
            (
                2.344,
                7.971,
                0.464,
                3.011,
                "fac335",
                "ffcc38",
                1.219,
                1.711,
                0.294,
                BINNACLE,
                0.098,
                1.604,
                1.429,
                0.182,
                "heavy",
            ),
            (
                2.423,
                9.292,
                0.468,
                4.044,
                "c8303c",
                WHEAT,
                1.472,
                1.795,
                0.287,
                BEAD,
                0.09,
                1.898,
                1.34,
                0.206,
                "heavy",
            ),
            (
                2.413,
                8.835,
                0.453,
                3.179,
                "3b9d9a",
                WHEAT,
                1.514,
                1.662,
                0.284,
                NICKEL,
                0.091,
                1.942,
                1.369,
            ),
            (
                2.258,
                7.073,
                0.429,
                3.075,
                "724f90",
                "f8c76d",
                1.307,
                1.575,
                0.281,
                BEAD,
                0.109,
                1.788,
                1.369,
            ),
        ][ident - 1160]
    )


def skirt(v, c=None):
    """A continuous sill skirt bridges the broad wheel arches.
    No wheel crosses the floor when steered through the limit.
    """
    base = v.sill
    x = v.x
    a, b = v.a, v.b
    z = v.deck
    # Rounded front and rear corners pinch clear of the rails.
    slices = [
        (a, base + 0.109, 0.837),
        (a + 0.051, base + 0.049, 0.927),
        (a + 0.161, base + 0.024, 0.988),
    ]
    slices.extend((y, h, 1) for y, h in arch_cut(v.axles, v.r, base, 0.058))
    slices.extend(
        [
            (b - 0.167, base + 0.018, 0.988),
            (b - 0.061, base + 0.049, 0.947),
            (b, base + 0.127, 0.858),
        ]
    )
    assert all(l[0] < r[0] for l, r in zip(slices, slices[1:])), slices
    rings = []
    for y, low, k in slices:
        t = x * k
        shoulder = min(0.091, (z - low) * 0.331)
        ring0 = [
            (0.0, z),
            (0.91 * t, z),
            (0.988 * t, z - 0.008),
            (t, z - shoulder * 0.8),
            (t, low + shoulder),
            (0.988 * t, low + shoulder * 0.266),
            (0.95 * t, low),
            (0, low),
        ]
        rings.append(
            [(px, y, h) for px, h in ring0] + [(-px, y, h) for px, h in ring0[-2:0:-1]]
        )
    start = len(source.model.active.v)
    c = c or v.color
    skin(rings, c)
    grade(start, lambda p: tint(c, "151426", 0.278 * ((p.z - z) / 0.62) ** 2))
    wheels(v.width, a, b, v.axles, v.r, v.tire, v.rim, v.kind)
    for s in sides:
        with at(scale=(s, 1, 1)):
            for y in v.axles:
                arch_band(
                    v.x - 0.024,
                    y,
                    v.r,
                    v.r + 0.058,
                    CHROME if v.id < 1166 else iron,
                    0.026,
                    0.041,
                    SEAL,
                    0.076,
                )
            i, j = v.axles[0] + v.r + 0.137, v.axles[1] - v.r - 0.137
            box(
                (x - 0.02, (i + j) / 2, base + 0.099),
                (0.062, j - i, 0.069),
                NICKEL if v.id < 1166 else SEAL,
                0.017,
            )
            for y in (i + 0.092, j - 0.119):
                disk((x, y, base + 0.211), 0.052, 0.047, iron, X, 0.006, 12)
                disk((x + 0.028, y, base + 0.211), 0.036, 0.019, AMBER, X, 0.003, 12)
    bounds_body(
        (0, (a + b) / 2, (base + z) / 2),
        (v.width * 0.988, b - a + 0.139, z - base + 0.02),
    )


def bumper(v, ch=CHROME):
    for s in sides:
        front = s < 0
        t = v.a if front else v.b
        with at((0, t, v.sill + 0.169), rot=(0, 0, 0 if front else P)):
            press(
                O,
                [
                    (-0.103, v.width - 0.171, 0.223, 0.088),
                    (-0.069, v.width - 0.017, 0.278, 0.123),
                    (0.057, v.width - 0.015, 0.276, 0.121),
                    (0.092, v.width - 0.057, 0.223, 0.096),
                ],
                ch,
                n=4,
            )
            for k in sides:
                box((k * v.x * 0.684, -0.134, 0), (0.137, 0.077, 0.237), iron, 0.017)
            if not front:
                numberboard((0, -0.148, 0), v.id, rot=O)


def pane(
    p,
    w,
    h,
    r=0.121,
    trim=SEAL,
    glass="J244558",
    rot=None,
    shine=1,
    divider=None,
    open=False,
    slide=False,
):
    """Flush glass and a rounded weatherstrip in a local -Y frame."""
    r = min(w * 0.401, h * 0.396, r)
    with at(p, rot):
        gasket(O, w, h, r, 0.032, trim, F, n=3, k=6)
        start = len(source.model.active.v)
        flat_panel(O, w - 0.028, h - 0.029, 0.033, r - 0.008, glass, n=4)
        if not open:
            inv = source.model.linear.inverted()
            center = source.model.offset

            def reflection(vertex):
                q = inv @ (vertex - center)
                return "J" + glass_color(0.5 + q.x / w, 0.511 + q.z / h)[-6:]

            grade(start, reflection)
        if shine:
            for j in range(shine):
                a = -w * 0.316 + j * 0.087
                b = h * 0.13
                tube(
                    [
                        (a, -0.016, b - 0.031),
                        (a + 0.042, -0.017, b + 0.059),
                        (a + 0.119, -0.016, h * 0.411),
                    ],
                    0.009 if j else 0.015,
                    "J83aaba",
                    n=6,
                )
        if divider:
            for j in divider:
                box((j, -0.032, 0), (0.039, 0.029, h), trim, 0.004)
        if slide:
            box((0.0, -0.03, h * 0.242), (w, 0.031, 0.028), NICKEL, 0.006)


def sidepane(x, y, z, w, h, r=0.119, trim=SEAL, **kw):
    pane((x, y, z), w, h, r, trim, rot=(0, 0, P / 2), **kw)


def windscreen(center, w, h, angle, face="van"):
    with at(center, rot=(-angle, 0, 0)):
        if face in ("school", "post", "bus"):
            for s in sides:
                with at(scale=(s, 1, 1)):
                    pane(
                        (w * 0.254, 0, 0),
                        w * 0.481,
                        h,
                        0.101,
                        SEAL,
                        shine=1 if s < 0 else 0,
                    )
        else:
            pane(O, w, h, 0.179 if face == "round" else 0.136, SEAL, shine=2)
            if face == "round":
                box((0, -0.027, 0), (0.052, 0.044, h), BEAD, 0.011)
        for s in sides:
            with at((w * 0.257 * s, 0, -h * 0.347)):
                beam(
                    (-0.081, -0.046, -0.23 * h),
                    (0.042, -0.046, 0.096 * h),
                    0.023,
                    iron,
                    0.004,
                )
                beam(
                    (-0.154, -0.061, -0.082), (0.27, -0.061, 0.149), 0.031, SEAL, 0.008
                )
                stick(
                    (-0.081, 0.042, -0.238 * h),
                    (-0.081, -0.047, -0.23 * h),
                    0.021,
                    CHROME,
                    n=8,
                )


def cab(v, front=None, top=None, face="van", markers=False):
    z = top if top else v.z
    a, b = front if front is not None else v.a, v.end
    waist = v.waist
    k = v.corner

    def line(h):
        return a + 0.012 + v.rake * (h - waist)

    press(
        (0, 0, 0),
        [
            (
                v.deck - 0.061,
                v.width - 0.082,
                b - a - 0.097,
                k - 0.023,
                (a + b + 0.077) / 2,
            ),
            (v.deck + 0.042, v.width - 0.011, b - a - 0.013, k, (a + b + 0.013) / 2),
            (waist, v.width, b - a - 0.012, k, (a + b + 0.012) / 2),
            (
                z - 0.119,
                v.width - 0.012,
                b - line(z - 0.119),
                k,
                (line(z - 0.119) + b) / 2,
            ),
            (
                z + 0.004,
                v.width - 0.058,
                b - line(z) - 0.042,
                k - 0.031,
                (line(z) + b + 0.037) / 2,
            ),
        ],
        v.color,
        n=5,
    )
    roofgap = 0.319 if face in ("bus", "school") else 0.261 if markers else 0.213
    h = z - waist - roofgap
    middle = waist + 0.5 * h
    windscreen(
        (0, line(middle) - 0.014, middle),
        v.width - 2 * k + 0.023,
        h * sqrt(1 + v.rake * v.rake),
        atan(v.rake),
        face,
    )
    if markers:
        for m in row(5, v.width * 0.17):
            with at((m, line(z - 0.136), z - 0.146)):
                flat_panel(O, 0.134, 0.077, 0.064, 0.037, CHROME)
                flat_panel((0, -0.036, 0), 0.104, 0.046, 0.034, 0.017, AMBER)
    for s in sides:
        with at(scale=(s, 1, 1)):
            u, w = line(z) + k + 0.019, b - k - 0.015
            length = w - u
            x = v.x + 0.007
            assert length > 0.44, (u, w)
            sidepane(
                x,
                (u + w) * 0.5,
                middle,
                length,
                h,
                0.093,
                SEAL,
                shine=1 if s > 0 else 0,
                divider=[-length * 0.279] if length > 0.822 else [],
            )
            # Driver door outlines and a pull below the quarterlight.
            path = [
                (x - 0.016, u - 0.071, z - 0.158),
                (x - 0.016, u - 0.101, waist + 0.015),
                (x - 0.016, u - 0.151, waist - 0.126),
                (x - 0.016, u - 0.139, v.deck - 0.017),
                (x - 0.016, w + 0.045, v.deck - 0.031),
                (x - 0.016, w + 0.083, v.deck + 0.037),
                (x - 0.016, w + 0.083, z - 0.156),
            ]
            tube(path, 0.013, tone(v.color, 0.63), n=6)
            box(
                (x, w - 0.089, waist - 0.124),
                (0.059, 0.179, 0.064),
                tone(v.color, 0.731),
                0.019,
            )
            box(
                (x + 0.023, w - 0.098, waist - 0.114),
                (0.052, 0.182, 0.036),
                CHROME,
                0.016,
            )
            stalk(
                (v.x, u + 0.109, waist - 0.015), SEAL, 0.9 if v.id < 1166 else 1.0, True
            )
    bounds_body(
        (0, (a + b) * 0.5, (v.deck + z) * 0.5),
        (v.width - 0.039, b - a - 0.058, z - v.deck),
    )


def front_mask(v, face="van"):
    a, x = v.a, v.x
    h = 1.048 if face == "school" else v.waist - 0.203
    if wear_face(v, a - 0.021, h, v.waist, v.z):
        return
    style = 0 if face in ("school", "round") else 2 if face == "bus" else 1
    pair_lights(x * 0.677, a - 0.021, h - 0.019, 0.15 if style != 2 else 0.115, style)
    garnish_grille(
        (0, a - 0.013, h - 0.099),
        v.width * 0.411,
        0.357 if face != "round" else 0.266,
        CHROME,
        1 if face == "school" else 0,
        5 if face != "school" else 12,
    )
    for s in sides:
        with at(scale=(s, 1, 1)):
            if style == 0:
                disk(
                    (x * 0.694, a + 0.021, h - 0.264),
                    0.079,
                    0.144,
                    CHROME,
                    n=12,
                    b=0.014,
                )
                disk((x * 0.694, a - 0.05, h - 0.264), 0.06, 0.051, AMBER, n=12)
            if face == "round":
                tube(
                    [
                        (0.056, a - 0.026, h + 0.099),
                        (0.361, a - 0.028, h + 0.139),
                        (0.719 * x, a - 0.031, h + 0.148),
                        (0.83 * x, a + 0.015, h + 0.123),
                        (x - 0.052, a + 0.092, h + 0.119),
                        (x - 0.011, a + 0.19, h + 0.107),
                    ],
                    0.021,
                    CHROME,
                    n=8,
                )
                if s == 1:
                    disk((0, a - 0.043, h + 0.098), 0.112, 0.09, v.top, n=12, b=0.01)


def coach_roof(v, start=None, finish=None, top=None, col=None, spin=False):
    a = v.a + v.rake * (v.z - v.waist) if start is None else start
    b = v.b if finish is None else finish
    y = (a + b) / 2
    d = b - a
    x = v.width
    z = v.z if top is None else top
    c = col or v.top
    k = v.corner + 0.02
    with at((0, y, z)):
        press(
            O,
            [
                (-0.091, x - 0.007, d - 0.067, k),
                (-0.048, x + 0.044, d + 0.071, k + 0.036),
                (-0.018, x + 0.047, d + 0.085, k + 0.048),
                (0.027, x + 0.003, d + 0.036, k),
                (0.075, x - 0.201, d - 0.118, k),
                (0.093, x - 0.427, d - 0.354, k),
            ],
            c,
            n=4,
        )
        gasket(
            (0, 0, -0.044),
            x + 0.051,
            d + 0.084,
            k + 0.034,
            0.021,
            BEAD if v.id < 1167 else iron,
            Z,
            n=4,
            k=7,
        )
        if not spin:
            socket("Roof", (0, 0, 0.093))


def rear_doors(v, opening=None, glass=True):
    # In Godot a positive yaw carries the left free edge aft (-Z).
    q = v.q
    top = v.z
    z = v.deck + 0.037
    h = v.open if opening is None else opening
    y = v.b
    w = q - 0.034
    z0 = z + 0.5 * h
    for s in sides:
        with at(scale=(s, 1, 1)):
            # Door post and tail lamps are fixed to the shell.
            box((q + 0.061, y - 0.102, z0), (0.123, 0.161, h + 0.084), v.color, 0.017)
            box((q + 0.089, y - 0.019, z + 0.279), (0.109, 0.073, 0.432), SEAL, 0.029)
            for i, lamp in enumerate((BEAD, BRAKE, AMBER)):
                box(
                    (q + 0.089, y + 0.021, z + 0.154 + 0.133 * i),
                    (0.097, 0.051, 0.118),
                    lamp,
                    0.021,
                )
            tag = "Hatch" + sign(s)
            p = (q, y + 0.043, z0)
            limits = [0, 105] if s < 0 else [-105, 0]
            with limb(tag, p, "y", limits):
                pose_set("doors", [tag])
                x = q * 0.5 - 0.002
                box((x, y - 0.04, z0), (w, 0.089, h), SEAL, 0.026, k=2)
                box(
                    (x, y - 0.003, z0),
                    (w - 0.038, 0.063, h - 0.047),
                    v.color,
                    0.028,
                    k=2,
                )
                box(
                    (x, y - 0.077, z0),
                    (w - 0.076, 0.031, h - 0.084),
                    tint(v.color, "957d64", 0.17),
                    0.011,
                )
                if glass:
                    pane(
                        (x, y + 0.032, z + 0.692 * h),
                        w - 0.179,
                        h * 0.412,
                        0.124,
                        iron,
                        rot=(0, 0, P),
                        shine=1 if s < 0 else 0,
                    )
                else:
                    gasket(
                        (x, y + 0.032, z + 0.695 * h),
                        w - 0.199,
                        h * 0.397,
                        0.117,
                        0.013,
                        tone(v.color, 0.886),
                        Y,
                        n=3,
                        k=6,
                    )
                box(
                    (0.101, y + 0.049, z + 0.348 * h),
                    (0.071, 0.074, 0.236),
                    iron,
                    0.024,
                )
                box(
                    (0.101, y + 0.087, z + 0.344 * h),
                    (0.043, 0.023, 0.169),
                    CHROME,
                    0.009,
                )
                if v.id in (1160, 1163, 1164, 1165, 1166, 1168):
                    color = {
                        1160: "db4834",
                        1163: WHEAT,
                        1164: "fff4df",
                        1165: "ffe2a8",
                        1166: BINNACLE,
                        1168: WHEAT,
                    }[v.id]
                    box(
                        (x, y + 0.027, z + 0.186),
                        (w - 0.043, 0.027, 0.139),
                        color,
                        0.012,
                    )
                    box(
                        (x, y + 0.031, z + 0.084),
                        (w - 0.057, 0.024, 0.033),
                        color,
                        0.009,
                    )
                for k in sides:
                    dz = z0 + k * h * 0.281
                    box(
                        (q - 0.052, y + 0.036, dz), (0.112, 0.026, 0.049), CHROME, 0.007
                    )
                    cyl((q, y + 0.043, dz), 0.026, 0.103, CHROME, b=0.007, n=10)
                bounds_body((x, y - 0.023, z0), (w, 0.089, h), key=tag)
            for k in sides:
                dz = z0 + k * h * 0.281
                for t in sides:
                    zz = dz + t * 0.069
                    cyl((q, y + 0.043, zz), 0.028, 0.032, iron, b=0.004, n=10)
                    beam(
                        (q, y + 0.043, zz),
                        (q + 0.087, y - 0.039, zz),
                        0.027,
                        iron,
                        0.006,
                    )
    socket("RearLoad", (0, y + 0.003, z - 0.011))


def coach_floor(v):
    box(
        (0, v.mid, v.deck + 0.005),
        (v.width - 0.171, v.span - 0.117, 0.041),
        SEAL,
        0.012,
    )
    box(
        (0, v.b - 0.047, v.deck + 0.013), (v.width - 0.241, 0.116, 0.032), CHROME, 0.009
    )
    for i in row(7, v.width * 0.113):
        box((i, v.mid, v.deck + 0.024), (0.019, v.span - 0.23, 0.008), iron, 0.004)
    box(
        (0, v.end - 0.007, (v.deck + v.z) / 2),
        (v.width - 0.094, 0.114, v.z - v.deck),
        tint(v.color, "594335", 0.102),
        0.027,
    )
    for s in sides:
        with at(scale=(s, 1, 1)):
            box(
                (v.x - 0.101, v.mid, v.z - 0.094),
                (0.166, v.span - 0.091, 0.066),
                ivory,
                0.019,
            )
            bounds_body(
                (v.x - 0.061, v.mid, (v.deck + v.z) / 2), (0.112, v.span, v.z - v.deck)
            )
    bounds_body((0, v.mid, v.z - 0.026), (v.width - 0.154, v.span, 0.166))


def van(v):
    face = "round" if v.id in (1161, 1162, 1163, 1164) else "van"
    skirt(v)
    bumper(v, CHROME if face == "round" else BINNACLE)
    cab(v, face=face, markers=v.id == 1160)
    front_mask(v, face)
    coach_floor(v)
    coach_roof(v)
    rear_doors(v, glass=v.id != 1161)
    for s in sides:
        with at(scale=(s, 1, 1)):
            if v.id == 1164 and s == 1:
                continue
            box(
                (v.x - 0.058, v.mid - 0.042, (v.z + v.deck) * 0.5 - 0.048),
                (0.111, v.span + 0.097, v.z - v.deck + 0.018),
                v.color,
                0.033,
                k=2,
            )


def wall_sign(v, s, y, z, w, h, edge, region=(0, 0, 100, 100), r=0.058, offset=0):
    with at(((v.x + offset) * s, y, z), rot=(0, 0, s * P / 2)):
        plate(O, w, h, 0.043, r, edge, region=region)


def vent_cap(p, w, d, c=BEAD):
    with at(p):
        press(
            O,
            [
                (-0.024, w - 0.071, d - 0.069, 0.082),
                (0.03, w, d, 0.074),
                (0.106, w - 0.034, d - 0.026, 0.071),
                (0.149, w - 0.158, d - 0.153, 0.061),
            ],
            c,
        )
        for x in row(6, w * 0.129):
            box((x, 0, 0.148), (0.049, d * 0.653, 0.027), tone(c, 0.656), 0.009)


def bench(p, w, d, h, c, cover):
    with at(p):
        for y in row(2, d - 0.171):
            box((0, y, h * 0.5), (w - 0.183, 0.101, h), iron, 0.023)
        box((0, 0, h - 0.063), (w, d, 0.163), c, 0.043)
        for y in row(4, d * 0.247):
            box((0, y, h + 0.044), (w - 0.048, d * 0.246, 0.12), cover, 0.057, k=2)


def stretcher(v):
    with at((-0.229, v.b - 1.427, v.deck + 0.035)):
        socket("Stretcher", O)
        for s in sides:
            with at(scale=(s, 1, 1)):
                for t in sides:
                    with at((0.293, t * 0.81, 0)):
                        cyl(O, 0.088, 0.067, SEAL, X, n=14, b=0.019)
                        cyl((0.033, 0, 0), 0.046, 0.018, CHROME, X, n=10, b=0.005)
                for t in sides:
                    beam(
                        (0.293, t * 0.809, 0.035),
                        (0.292, -t * 0.538, 0.391),
                        0.048,
                        CHROME,
                        0.011,
                    )
                tube(
                    [
                        (0.339, -0.816, 0.391),
                        (0.343, -0.716, 0.544),
                        (0.343, -0.623, 0.579),
                        (0.343, 0.652, 0.579),
                        (0.341, 0.744, 0.544),
                        (0.339, 0.837, 0.386),
                    ],
                    0.027,
                    brass,
                    n=8,
                )
        box((0, 0, 0.38), (0.716, 2.081, 0.096), iron, 0.034)
        box((0, 0, 0.459), (0.658, 2.036, 0.153), "F4aaeaa", 0.064, k=2)
        box((0, -0.741, 0.558), (0.55, 0.46, 0.147), "Ff9efd4", 0.069, k=2)
        for y in (-0.231, 0.441):
            box((0, y, 0.538), (0.674, 0.078, 0.022), SEAL, 0.008)
            box((-0.114, y, 0.549), (0.101, 0.091, 0.032), NICKEL, 0.009)
    for x in row(3, 0.522):
        box((x, v.end + 0.251, v.deck + 0.81), (0.504, 0.446, 1.523), "d7dcda", 0.034)
        for j in range(3):
            box(
                (x, v.end + 0.475, v.deck + 0.373 + j * 0.402),
                (0.451, 0.079, 0.342),
                "e8f7f0",
                0.022,
            )
            box(
                (x, v.end + 0.518, v.deck + 0.466 + j * 0.402),
                (0.126, 0.021, 0.031),
                iron,
                0.008,
            )
    bench(
        (0.67, v.mid + 0.462, v.deck + 0.019), 0.457, 1.968, 0.48, "d5d7c5", "F6bb3b0"
    )


def ambulance(v):
    van(v)
    coral = "dd402f"
    art = Print(v.color, 256, 112)
    art.text("253653", "MEDIC", 49, 59, 94, 49, track=1.847, slant=0.15)
    art.text("194757", "RIVERTON", 49, 18, 84, 19, track=3.371)
    for s in sides:
        with at(scale=(s, 1, 1)):
            for z, h, c in [
                (1.248, 0.241, coral),
                (1.073, 0.046, "d03629"),
                (0.986, 0.038, "efbd3b"),
            ]:
                box(
                    (v.x + 0.008, v.mid - 0.037, z),
                    (0.051, v.span - 0.256, h),
                    c,
                    0.014,
                )
            for k in range(4):
                with at((v.x + 0.021, v.b - 0.448 - k * 0.241, 1.248), SIDE):
                    poly(
                        [
                            (-0.12, -0.11),
                            (-0.041, -0.11),
                            (0.096, 0),
                            (-0.041, 0.112),
                            (-0.121, 0.112),
                            (0.021, 0.0),
                        ],
                        0.018,
                        0.016,
                        "ffd143",
                    )
            with at((v.x + 0.013, v.end + 0.738, 1.958), rot=(0, 0, P / 2)):
                # A white relief cross on teal, with a coral pulse trace.
                flat_panel(O, 0.893, 0.891, 0.072, 0.186, CHROME)
                flat_panel((0, -0.044, 0), 0.851, 0.854, 0.031, 0.169, "168885")
                pts = [
                    (-0.118, -0.314),
                    (0.117, -0.314),
                    (0.117, -0.114),
                    (0.312, -0.114),
                    (0.312, 0.113),
                    (0.117, 0.113),
                    (0.117, 0.314),
                    (-0.118, 0.314),
                    (-0.118, 0.113),
                    (-0.312, 0.113),
                    (-0.312, -0.114),
                    (-0.118, -0.114),
                ]
                poly(pts, 0.067, 0.044, white, F)
                tube(
                    [
                        (-0.24, -0.091, 0.002),
                        (-0.126, -0.091, 0.002),
                        (-0.044, -0.091, 0.147),
                        (0.037, -0.091, -0.156),
                        (0.114, -0.091, 0.0),
                        (0.241, -0.091, 0.0),
                    ],
                    0.018,
                    coral,
                    n=6,
                )
            sidepane(
                v.x + 0.012, v.b - 0.675, 1.966, 0.799, 0.739, 0.108, SEAL, slide=True
            )
            for y in (v.end + 0.322, v.b - 0.321):
                flat_panel((v.x, y, v.z - 0.193), 0.134, 0.33, 0.081, 0.062, iron, X)
                flat_panel(
                    (v.x + 0.049, y, v.z - 0.192),
                    0.114,
                    0.271,
                    0.044,
                    0.055,
                    "D539adf",
                    X,
                )
            for y in (v.end + 0.042, v.b - 0.148):
                box(
                    (v.x * 0.731, y, v.z + 0.082),
                    (0.271, 0.233, 0.112),
                    "D577bf1",
                    0.037,
                )
            box(
                (v.x * 0.502, v.b - 0.033, v.sill + 0.126),
                (0.113, 0.47, 0.138),
                iron,
                0.029,
            )
        wall_sign(v, s, v.mid - 0.109, 1.946, 1.109, 0.523, v.color)
    service_light((0, v.a + 0.898, v.z + 0.093), 1.668, ("D548ce9", "Debf6fa"))
    vent_cap((0, 0.137, v.z + 0.093), 0.928, 1.065)
    box((0, v.b + 0.195, v.sill + 0.111), (1.57, 0.232, 0.084), SEAL, 0.023)
    for x in row(10, 0.138):
        box((x, v.b + 0.227, v.sill + 0.154), (0.055, 0.123, 0.014), CHROME, 0.004)
    stretcher(v)
    note(emergency="ambulance")
    edit(
        "Replace the clinic box with a fitted ambulance. Give it an ECG badge, linked lamps, ribbed boarding step and opening rear doors onto a strapped stretcher, crew bench and locker drawers."
    )


def loaf(h=1.0, d=0.237, advert=True):
    with at(scale=(d, h, d)):
        sections(
            [
                (-0.49, 0.256, 0.241),
                (-0.448, 0.701, 0.654),
                (-0.326, 0.906, 0.837),
                (-0.086, 1, 0.924),
                (0.228, 0.988, 0.906),
                (0.381, 0.788, 0.784),
                (0.46, 0.458, 0.416),
                (0.48, 0.193, 0.201),
            ],
            "c76f31",
            n=16 if advert else 9,
            q=0.874,
            axis=Y,
            shade=lambda p, i, a: tint("e28943", "fcd08c", 0.207 + 0.392 * p.z),
        )
        if not advert:
            return
        for j, y in enumerate(row(4, 0.168)):
            z = [0.861, 0.914, 0.901, 0.871][j]
            pts = [(x, y + 0.137 * x, z - 0.46 * x * x) for x in row(7, 0.164)]
            flute(
                pts,
                [0.047, 0.059, 0.068, 0.079, 0.067, 0.059, 0.041],
                "ffe2a1",
                0.048,
                Y,
                n=7,
            )


def baker(v):
    van(v)
    art = Print(v.color, 384, 144)
    art.text("95352c", "DAWN", 49, 61, 73, 51, track=1.857, slant=0.05, arch=6)
    art.text("6c4832", "BAKERY", 50, 18, 66, 21, track=3.166)
    art.line("d5693d", 1.01, (6, 18), (14, 18))
    art.line("d5693d", 1.01, (86, 18), (94, 18))
    for t in sides:
        for j in range(3):
            x = 50 + t * (39 + j * 2)
            art.line("dd974a", 2.11, (x, 43 + 11 * j), (x + t * 4, 48 + 11 * j))
            art.line(
                "dc8841", 1.417, (x - t * 0.51, 41 + 11 * j), (x - t * 2, 49 + 11 * j)
            )
    for s in sides:
        wall_sign(v, s, v.mid - 0.018, 1.635, 2.777, 0.807, v.color)
        with at(scale=(s, 1, 1)):
            box(
                (v.x + 0.016, v.mid - 0.04, 1.081),
                (0.081, v.span - 0.247, 0.108),
                v.top,
                0.023,
            )
            box(
                (v.x + 0.013, v.mid - 0.048, 2.192),
                (0.073, v.span - 0.246, 0.183),
                v.top,
                0.018,
            )
            for j, y in enumerate(row(10, (v.span - 0.39) * 0.101)):
                with at((v.x + 0.018, v.mid - 0.047 + y, 2.098)):
                    cyl(O, 0.141, 0.061, v.top, X, b=0.011, n=14)
                    cyl((0.031, 0, 0), 0.068, 0.014, "d95737", X, b=0.003, n=11)
            for y in (v.end + 0.17, v.b - 0.229):
                box((v.x, y, 1.597), (0.046, 0.043, 1.227), v.top, 0.011)
            for y in row(3, 1.171):
                box(
                    (0.786, v.mid + 0.041 + y, 1.553),
                    (0.071, 0.081, 1.275),
                    NICKEL,
                    0.014,
                )
            for j in range(3):
                z = v.deck + 0.21 + j * 0.356
                box(
                    (0.584, v.mid - 0.013, z),
                    (0.522, 2.851, 0.083),
                    board("b47c46"),
                    0.018,
                )
                box(
                    (0.356, v.mid - 0.013, z + 0.059),
                    (0.056, 2.885, 0.133),
                    board("b47c46"),
                    0.014,
                )
                for y in row(3, 0.897):
                    with at((0.577, v.mid - 0.009 + y, z + 0.138)):
                        loaf(0.786, 0.143, False)
    with at((0, 0.329, v.z + 0.098)):
        luggage_rack(1.544, 2.579, 7, NICKEL)
        for j, x in enumerate(row(3, 0.451)):
            with at((x, 0.036 * (j - 1), 0.332)):
                loaf(2.501 - 0.171 * abs(j - 1), 0.24)
    edit(
        "Letter the Dawn Bakery wagon in red under scalloped trim. Rest three scored advertising loaves on the roof rack and fill the two-sided bread shelves inside."
    )


def daisy(p, r, col, center="faa82b", rot=None):
    with at(p, rot, scale=r):
        for i in range(8):
            with at(rot=(0, 0, T * i / 8)):
                ell(
                    (0.0, 0.591, 0.103),
                    (0.256, 0.491, 0.152),
                    col,
                    (0.269, 0, 0),
                    n=8,
                    m=4,
                )
        ell((0, 0, 0.195), (0.381, 0.377, 0.252), center, n=10, m=6)
        ell((0, 0, -0.041), (0.362, 0.365, 0.17), "326443", n=9, m=4)


def planter(p, w, d, h):
    with at(p):
        press(
            O,
            [
                (0, w - 0.064, d - 0.087, 0.052),
                (h * 0.817, w, d, 0.07),
                (h, w - 0.011, d - 0.018, 0.068),
            ],
            board("bc6947"),
            n=3,
        )
        gasket(
            (0, 0, 0.817 * h),
            w + 0.018,
            d + 0.012,
            0.058,
            0.029,
            board("e5a16b"),
            Z,
            n=3,
            k=6,
        )
        flat_panel((0, 0, h), w - 0.124, d - 0.127, 0.038, 0.061, "5b352a", Z, n=3)


def florist(v):
    van(v)
    for s in sides:
        with at(scale=(s, 1, 1)):
            x = v.x
            colors = ["fff6c9", "ffb2b6", "ffffdc"]
            # Tapered stems curl across the painted body.
            for j, y in enumerate(row(3, 0.676)):
                p = (x + 0.038, y + v.mid - 0.071, 1.639 + 0.127 * (1 - j % 2))
                daisy(p, 0.236 + 0.049 * (j % 2), colors[j], rot=SIDE)
                q = V(p)
                stem = [
                    q + V((-0.027, 0.071, -0.063)),
                    q + V((-0.026, 0.144, -0.241)),
                    q + V((-0.037, 0.126, -0.386)),
                    V((x + 0.013, p[1] - 0.043, 1.139)),
                    V((x - 0.018, p[1] - 0.119, 1.013)),
                ]
                tube(stem, 0.024, "2f8469", n=7)
                with at(stem[-2], SIDE):
                    leafbud(O, 0.244, "4e915b", rot=(0, 0, -0.891))
            box(
                (x, v.mid - 0.018, 0.953),
                (0.074, v.span - 0.284, 0.089),
                "186e60",
                0.032,
            )
            box((x, v.mid - 0.018, 0.891), (0.061, v.span - 0.298, 0.027), WHEAT, 0.011)
    with at((0, v.mid - 0.064, v.z + 0.086)):
        planter(O, 1.209, 1.914, 0.212)
        for j in range(7):
            a = j * 2.399
            x = 0.341 * cos(a) if j else 0
            y = 0.653 * sin(a) if j else 0
            p = (x * 1.348, y * 1.231, 0.579 + 0.137 * cos(j * 0.914))
            stick((x, y, 0.181), p, 0.018, "427349", n=7)
            with at((x, y, 0.24), rot=(0, 0, a - P * 0.51)):
                leafbud(O, 0.251, "81b955", rot=(0.514, 0, 0.17))
            daisy(
                p,
                0.231 if j else 0.266,
                ["f17885", "fff1ca", "ffa546", "ab81d0"][j % 4],
                rot=(0.832, 0, a - P / 2),
            )
    planter((0, v.end + 0.497, v.deck + 0.012), 1.439, 0.781, 0.415)
    with at((0, v.end + 0.491, v.deck + 0.405)):
        for j, x in enumerate(row(4, 0.311)):
            stick((x, 0, 0), (x, 0.014, 0.542 + 0.071 * (j % 2)), 0.013, "56863b", n=7)
            leafbud((x, 0.0, 0.044), 0.274, "3e7857", rot=(0.441, 0.249, 0.717))
            daisy(
                (x, 0, 0.496 + 0.064 * (j % 2)),
                0.163,
                ["d68494", "ef523a", "ffda96", "ffeeda"][j],
                rot=(-0.291, 0, 0),
            )
    socket("Arrangement", (0, v.b - 0.683, v.deck + 0.031))
    edit(
        "Make a mint florist van with daisy stems curling out of the waist band. Add a roof planter in seven blooms and a second rack with an open loading bay behind it."
    )


def horizon_art(a, base):
    # Printed panorama cut against a cream quarter panel.
    a.disk("ed9951", 56, 63, 10, 28)
    a.fill(
        "9cc296",
        [
            (0, 29),
            (22, 61),
            (31, 42),
            (42, 51),
            (52, 71),
            (62, 43),
            (81, 57),
            (100, 41),
            (100, 0),
            (0, 0),
        ],
    )
    a.fill(
        "42887a",
        [
            (0, 19),
            (26, 46),
            (29, 41),
            (48, 27),
            (63, 46),
            (76, 72),
            (86, 34),
            (100, 27),
            (100, 0),
            (0, 0),
        ],
    )
    a.fill(
        "245969",
        [
            (0, 19),
            (21, 33),
            (39, 20),
            (57, 38),
            (70, 29),
            (89, 32),
            (100, 40),
            (100, 0),
            (0, 0),
        ],
    )
    for x, y, h in [(12, 19, 49), (18, 16, 33), (84, 11, 45), (91, 19, 56)]:
        for j in range(3):
            a.fill(
                base,
                [
                    (x - 4 + j, y + h * (j * 0.193)),
                    (x + 4 - j, y + h * (j * 0.193)),
                    (x, y + h * (0.598 + j * 0.2)),
                ],
            )


def camper(v):
    van(v)
    w = v.span
    x = v.x
    art = Print(WHEAT, 256, 96)
    horizon_art(art, "123c47")
    for s in sides:
        with at(scale=(s, 1, 1)):
            box((x, v.mid - 0.041, 1.202), (0.056, w - 0.151, 0.515), WHEAT, 0.017)
            box(
                (x + 0.016, v.mid - 0.064, 0.941),
                (0.061, w - 0.215, 0.047),
                "c1843c",
                0.011,
            )
            for j in range(2):
                y = v.end + 0.841 + 1.331 * j
                sidepane(
                    x + 0.017,
                    y,
                    1.923,
                    1.189,
                    0.756,
                    0.136,
                    BEAD,
                    divider=[-0.159],
                    shine=2 if j == 0 else 0,
                    slide=True,
                )
            for z in row(5, 0.112):
                box(
                    (x + 0.012, v.b - 0.587, 1.885 + z),
                    (0.089, 0.538, 0.053),
                    WHEAT,
                    0.019,
                    rot=(0, 0.25, 0),
                )
            # A camping bench on the left, a wash-up station opposite.
            if s < 0:
                bench(
                    (0.561, v.mid + 0.461, v.deck + 0.019),
                    0.697,
                    2.239,
                    0.474,
                    "674d3a",
                    "Fdd9051",
                )
                box(
                    (0.859, v.mid + 0.467, v.deck + 0.717),
                    (0.199, 2.258, 0.53),
                    "Fce7846",
                    0.067,
                )
                for j, y in enumerate(row(2, 1.424)):
                    box(
                        (0.738, v.mid + 0.356 + y, v.deck + 0.859),
                        (0.14, 0.47, 0.433),
                        "Ffff2b9",
                        0.066,
                        rot=(0.229, 0, 0),
                    )
            else:
                box(
                    (0.678, v.mid + 0.014, v.deck + 0.384),
                    (0.531, 2.67, 0.716),
                    board("bb7945"),
                    0.038,
                )
                box(
                    (0.667, v.mid + 0.014, v.deck + 0.776),
                    (0.608, 2.724, 0.097),
                    WHEAT,
                    0.037,
                )
                # Sink and gooseneck tap
                flat_panel(
                    (0.629, v.mid + 0.616, v.deck + 0.821),
                    0.431,
                    0.587,
                    0.063,
                    0.083,
                    CHROME,
                    Z,
                )
                flat_panel(
                    (0.624, v.mid + 0.618, v.deck + 0.844),
                    0.357,
                    0.517,
                    0.032,
                    0.069,
                    "476070",
                    Z,
                )
                tube(
                    [
                        (0.798, v.mid + 0.221, v.deck + 0.811),
                        (0.798, v.mid + 0.221, v.deck + 1.023),
                        (0.765, v.mid + 0.288, v.deck + 1.088),
                        (0.733, v.mid + 0.446, v.deck + 1.056),
                    ],
                    0.029,
                    CHROME,
                    n=9,
                )
                for yy in (v.mid - 0.939, v.mid - 0.396):
                    cyl((0.629, yy, v.deck + 0.831), 0.188, 0.061, iron, b=0.016, n=14)
        wall_sign(v, s, v.mid + 0.19, 1.217, 1.936, 0.389, WHEAT, offset=0.043)
    # Wedge-shaped canvas loft under a hardtop and roof vent.
    p = (0, v.mid - 0.409, v.z + 0.092)
    with at(p):
        press(
            (0, 0, 0),
            [
                (-0.023, 1.634, 4.022, 0.145),
                (0.176, 1.576, 3.989, 0.154),
                (0.266, 1.393, 3.718, 0.128),
            ],
            "Fdfa454",
        )
        for s in sides:
            for y in row(3, 1.141):
                ell(
                    (s * 0.789, y, 0.118),
                    (0.036, 0.371, 0.086),
                    BINNACLE,
                    n=12,
                    m=6,
                    q=0.717,
                )
        press(
            (0, 0, 0.203),
            [
                (-0.046, 1.638, 4.062, 0.166),
                (0.047, 1.656, 4.041, 0.179),
                (0.114, 1.504, 3.962, 0.197),
            ],
            WHEAT,
            n=3,
        )
        vent_cap((0, 0.856, 0.32), 0.762, 0.873)
    edit(
        "Fit the tourer with a screened canvas loft, a hand-drawn sunrise wrap, sliding windows and opening rear access to the banquette, twin hob and wash-up sink."
    )


def cone(p, r=0.324):
    with at(p, scale=r):
        turned(
            O,
            [
                (0.126, -0.176),
                (0.174, 0.121),
                (0.731, 1.578),
                (0.787, 1.601),
                (0.807, 1.924),
                (0.921, 1.957),
                (0.945, 2.081),
                (0.919, 2.132),
            ],
            "cb7c3e",
            n=19,
            shade=lambda a, r, z, i: tint("b46532", "fbb95b", 0.189 * z + 0.091 * i),
        )
        for s in sides:
            for j in range(9):
                seq = []
                for k in range(10):
                    t = k / 9
                    a = T * j / 9 + s * 2.116 * t
                    rad = 0.176 + 0.554 * t
                    seq.append((rad * cos(a), rad * sin(a), 0.104 + t * 1.442))
                tube(seq, 0.021, "edb965", n=5)
        for i, (x, y, z, c) in enumerate(
            [
                (-0.421, -0.169, 2.432, "f67188"),
                (0.449, -0.132, 2.439, "67cab4"),
                (0.009, 0.381, 2.348, "d9a25c"),
                (0.013, 0, 3.062, "fff2d7"),
            ]
        ):
            ell((x, y, z), (0.627, 0.611, 0.58), c, n=15, m=9, q=0.891)
            for a, b in circle(7):
                ell(
                    (x + a * 0.51, y + b * 0.486, z - 0.231),
                    (0.189, 0.176, 0.166),
                    c,
                    n=8,
                    m=4,
                )
        ell((0.034, -0.021, 3.681), (0.214, 0.209, 0.216), "Jd7333e", n=13, m=7)
        tube(
            [(0.034, 0, 3.731), (0.071, 0.016, 3.939), (0.199, 0.02, 4.161)],
            0.038,
            "684027",
            n=7,
        )


def counter(v, y, w, base, top):
    x = v.x
    # The lower cabinet and upper header meet narrow posts. The customer
    # can see through this opening all the way to the illustrated menu.
    for s in sides:
        u = y + s * (w / 2 + 0.176)
        box(
            (x - 0.061, u, (v.deck + v.z) * 0.5 - 0.039),
            (0.113, 0.452, v.z - v.deck + 0.026),
            v.color,
            0.034,
        )
    box(
        (x - 0.137, y, (base + v.deck) / 2),
        (0.266, w + 0.183, base - v.deck + 0.097),
        v.color,
        0.036,
    )
    box(
        (x - 0.164, y, (top + v.z) / 2 - 0.037),
        (0.336, w + 0.119, v.z - top + 0.081),
        WHEAT,
        0.031,
    )
    box((x - 0.119, y, base), (0.642, w + 0.124, 0.101), CHROME, 0.026)
    box((x - 0.277, y, base - 0.083), (0.474, w + 0.091, 0.097), WHEAT, 0.031)
    for t in sides:
        p = (x - 0.049, y + t * (w * 0.5 - 0.048), (top + base) / 2)
        box(p, (0.112, 0.089, top - base + 0.046), BEAD, 0.021)
    box((x + 0.038, y, top - 0.033), (0.141, w + 0.301, 0.121), v.color, 0.037)
    # Capture the canopy rod in collars outside the moving sleeve.
    p = (x + 0.173, y, top - 0.033)
    for t in sides:
        yh = y + t * (w * 0.5 + 0.0835)
        cyl((p[0], yh, p[2]), 0.073, 0.077, CHROME, Y, b=0.01, n=12)
        box((x + 0.088, yh, p[2]), (0.224, 0.058, 0.067), iron, 0.016)
    return p


def folding_awning(name, p, w, h, cols, shade=9, raised=0):
    with limb(name, p, "z", [-raised, 101 - raised]):
        pose_set("awning", [name])
        if raised:
            source.model.info.setdefault("stowed", {})[name] = -raised
        with at(p, rot=(0, -radians(raised), 0)):
            cyl(O, 0.048, w + 0.087, iron, Y, b=0.009, n=12)
            for j, y in enumerate(row(shade, w / shade)):
                c = cols[j % len(cols)]
                # A rounded valance is stitched along the bottom edge.
                box((0, y, -h * 0.493), (0.073, w / shade - 0.001, h * 0.989), c, 0.006)
                cyl((0, y, -h + 0.027), w / shade * 0.497, 0.077, c, X, n=14, b=0.009)
            cyl((0.024, 0.0, -h + 0.102), 0.023, w + 0.035, BEAD, Y, b=0.006, n=11)
            bounds_body((0, 0, -h * 0.51), (0.072, w, h), key=name)


def ice_cream_van(v):
    van(v)
    x = v.x
    w = v.span - 0.648
    y = v.mid - 0.062
    rose = "eb556e"
    mint = "4db4a1"
    p = counter(v, y, w, 1.203, 2.312)
    folding_awning("HatchCover", p, w, 0.804, (rose, "fff3d9"), 11)
    # Back wall tubs under the serving window are clear of the stowed blind.
    art = Print("fff3d4", 384, 160)
    art.rect(mint, 50, 50, 98, 95, 17)
    art.rect("fff5da", 50, 50, 94, 87, 13)
    art.text(rose, "SCOOPS", 49, 56, 78, 43, slant=0.148, track=1.795, arch=7)
    art.text("287165", "ICE CREAM", 50, 21, 48, 13, track=3)
    wall_sign(v, -1, v.mid, 1.779, 2.584, 1.033, WHEAT, offset=0.008, r=0.183)
    wall_sign(
        v, 1, v.mid - 0.042, 1.865, 2.219, 0.873, WHEAT, offset=-2 * x + 0.121, r=0.184
    )
    box((-0.674, v.mid - 0.073, 1.144), (0.57, 2.811, 0.69), mint, 0.044)
    for j, yy in enumerate(row(6, 0.352)):
        c = ["77c6b8", "e8b24a", "fb8899", "c1d55a", "99766b", "829fde"][j]
        with at((0.874, y + yy, 1.251)):
            turned(
                O,
                [
                    (0.099, -0.013),
                    (0.117, 0.212),
                    (0.125, 0.214),
                    (0.125, 0.25),
                    (0.108, 0.258),
                ],
                c,
                n=12,
            )
            ring((0, 0, 0.067), 0.106, 0.011, WHEAT, Z, n=12, k=6)
            ell((0, 0, 0.257), (0.109, 0.111, 0.073), WHEAT, n=10, m=5)
            stick(O, (0.091, 0.012, 0.428), 0.018, "c26c44", n=7)
        with at((-0.621, y + yy, 1.489)):
            cyl(O, 0.144, 0.102, WALL, b=0.012, n=11)
            cyl((0, 0, 0.044), 0.124, 0.067, c, b=0.014, n=11)
    for s in sides:
        with at(scale=(s, 1, 1)):
            box(
                (x - 0.014, v.mid - 0.032, 0.973),
                (0.104, v.span - 0.402, 0.093),
                WHEAT,
                0.029,
            )
            box(
                (x + 0.021, v.mid - 0.051, 0.902),
                (0.059, v.span - 0.387, 0.044),
                mint,
                0.014,
            )
            star((x + 0.042, v.a + 0.412, 1.108), 0.096, BEAD, 0.056, 5, 0.517, X)
            flat_panel((x, v.a + 0.416, 1.106), 0.253, 0.258, 0.064, 0.123, rose, X)
            box((x + 0.011, v.a + 0.94, 1.109), (0.047, 1.17, 0.045), WHEAT, 0.009)
    cone((0, -0.613, v.z + 0.126), 0.36)
    cyl((0, -0.613, v.z + 0.094), 0.193, 0.081, CHROME, b=0.021, n=15)
    with at((0, v.a + 0.211, v.z - 0.147)):
        box(O, (1.731, 0.313, 0.131), rose, 0.058)
        for u in row(11, 0.134):
            ell((u, -0.137, -0.035), 0.057, "Lfff0bf", n=9, m=6)
    socket("Serve", (x + 0.186, y, 1.258))
    edit(
        "Split the SCOOPS van at the serving window. Hinge its strawberry valance above six sample cups and turn a waffle cone with crossed ridges and four scoops for the illuminated roof."
    )


def deck_seat(x, y, z, w, col):
    with at((x, y, z)):
        box((0, 0, 0.196), (0.191, 0.23, 0.39), iron, 0.041)
        box((0, 0, 0.422), (w, 0.476, 0.146), col, 0.056)
        box((0, 0.196, 0.721), (w, 0.109, 0.661), col, 0.048, rot=(-0.091, 0, 0))
        tube(
            [
                (-w * 0.305, 0.214, 0.996),
                (-w * 0.305, 0.251, 1.119),
                (w * 0.305, 0.251, 1.119),
                (w * 0.305, 0.214, 0.996),
            ],
            0.023,
            NICKEL,
            n=6,
        )


def boarding(v, start, z, stripcolor):
    # Two offset sliding door leaves leave the width of the aisle clear.
    x = v.x
    w = 1.011
    y = start + 0.5 * w
    top = z - 0.158
    low = v.sill + 0.16
    h = top - low
    box((x - 0.027, y, top + 0.082), (0.14, w + 0.181, 0.221), v.color, 0.034)
    box((x + 0.122, y, top + 0.067), (0.257, 2.372, 0.116), stripcolor, 0.032)
    for side in sides:
        y1 = y + side * (w * 0.5 + 0.039)
        box(
            (x - 0.147, y1, (top + v.deck) * 0.5),
            (0.303, 0.088, top - v.deck + 0.092),
            v.color,
            0.022,
        )
        box(
            (x - 0.04, y1, (top + v.deck) * 0.5),
            (0.149, 0.131, top - v.deck + 0.092),
            SEAL,
            0.017,
        )
        tube(
            [
                (x - 0.191, y1, v.deck + 0.016),
                (x - 0.17, y1 - 0.094 * side, v.deck + 0.149),
                (x - 0.17, y1 - 0.094 * side, top - 0.123),
                (x - 0.191, y1, top + 0.021),
            ],
            0.027,
            brass,
            n=7,
        )
    for s in sides:
        key = "EntryForward" if s < 0 else "EntryAft"
        limits = [0, 0.539] if s < 0 else [-0.539, 0]
        p = (x + 0.141, y + w * 0.251 * s, low + h / 2)
        with limb(key, p, "z", limits, "slide"):
            pose_set("entry", [key])
            with at(p):
                box(O, (0.083, 0.492, h), iron, 0.021)
                for j in sides:
                    y1 = 0.213 * s
                    hh = h * 0.441 if j > 0 else h * 0.377
                    sidepane(
                        0.043,
                        0,
                        j * h * 0.213,
                        0.39,
                        hh,
                        0.061,
                        SEAL,
                        shine=1 if j > 0 else 0,
                    )
                    box(
                        (0.045, y1, h * 0.011 + j * h * 0.188),
                        (0.048, 0.035, 0.418 * h),
                        stripcolor,
                        0.007,
                    )
                box((0.041, 0, -h * 0.46), (0.039, 0.451, 0.068), stripcolor, 0.014)
                bounds_body(O, (0.081, 0.492, h), key=key)
    box((x - 0.015, y, low - 0.043), (0.482, w + 0.137, 0.077), iron, 0.014)
    box((x + 0.169, y, low - 0.029), (0.138, w + 0.086, 0.057), stripcolor, 0.009)
    box(
        (x + 0.003, y, (v.deck + low) * 0.5),
        (0.132, w - 0.048, v.deck - low + 0.044),
        SEAL,
        0.012,
    )
    for j in range(2):
        box(
            (x + 0.014 - j * 0.094, y, low + (j + 1) * 0.148),
            (0.144, w - 0.016, 0.072),
            NICKEL,
            0.011,
        )
    socket("Entry", (x + 0.171, y, low - 0.012))


def window_run(v, a, b, z, n, accent, band=True, open=False, h=None, base=None):
    length = b - a
    y = (a + b) * 0.5
    x = v.x
    low = v.deck if base is None else base
    w = length / n
    # Passenger windows are inset inside a bright beltline.
    box(
        (x - 0.061, y, (z + low) * 0.5 - 0.047),
        (0.113, length + 0.09, z - low + 0.027),
        v.color,
        0.037,
    )
    hh = h if h else min(z - v.waist - 0.204, 1.089)
    bottom = z - 0.211 - hh
    if band:
        box(
            (x + 0.003, y, bottom + hh * 0.5),
            (0.037, length - 0.03, hh + 0.094),
            BINNACLE,
            0.013,
        )
    for j, u in enumerate(row(n, w)):
        sidepane(
            x + (0.026 if band else 0.014),
            y + u,
            bottom + hh * 0.5,
            w - 0.113,
            hh,
            0.071,
            SEAL if band else BEAD,
            shine=int(j in (0, 2)),
            slide=hh > 0.76,
        )
    for z0, h0 in [
        (bottom - 0.116, 0.106 if v.id != 1166 else 0.058),
        (bottom - 0.234, 0.029),
    ]:
        box((x + 0.015, y, z0), (0.063, length - 0.079, h0), accent, 0.007)


def coach_interior(v, levels, accent, entry_start):
    access = entry_start + 1.01
    z = v.z
    coach_floor(v)
    for s in sides:
        with at(scale=(s, 1, 1)):
            a = v.end - 0.061
            b = v.b - 0.121
            if s > 0:
                boarding(v, entry_start, levels[0], accent)
                if entry_start > a + 0.169:
                    box(
                        (
                            v.x - 0.059,
                            (entry_start + a) / 2,
                            (levels[0] + v.deck) * 0.5 - 0.051,
                        ),
                        (0.111, entry_start - a + 0.026, levels[0] - v.deck + 0.008),
                        v.color,
                        0.023,
                    )
                a = access + 0.05
            n = round((b - a) / 0.954)
            window_run(v, a, b, levels[0], n, accent, band=v.id != 1166)
            if len(levels) > 1:
                window_run(
                    v,
                    v.a + 0.434,
                    b,
                    levels[1],
                    8,
                    accent,
                    h=1.064,
                    base=levels[0] - 0.126,
                )
            if v.id == 1166:
                for z in (1.046, 1.159):
                    box(
                        (v.x + 0.016, (a + b) * 0.5, z),
                        (0.062, b - a, 0.056),
                        BINNACLE,
                        0.014,
                    )
            if v.id == 1168:
                box(
                    (v.x + 0.003, (a + b) / 2, v.deck + 0.187),
                    (0.061, b - a - 0.103, 0.174),
                    WHEAT,
                    0.019,
                )
        start = v.end + 0.553 if s < 0 else access + 0.676
        count = int((v.b - 0.489 - start) / 0.921) + 1
        for j in range(count):
            deck_seat(
                s * 0.682,
                start + j * 0.931,
                v.deck + 0.017,
                0.649,
                "F3a5b68" if j % 2 else "F4e837f",
            )
    if v.id != 1167:
        rear_doors(v, opening=levels[0] - v.deck - 0.196)
    else:
        box(
            (0, v.b - 0.066, (levels[1] + v.deck) / 2 - 0.038),
            (v.width - 0.157, 0.163, levels[1] - v.deck + 0.018),
            v.color,
            0.036,
        )
        box(
            (0, v.mid - 0.793, levels[0] - 0.042),
            (v.width - 0.063, v.length - 0.693, 0.17),
            v.color,
            0.028,
        )
        for h in (levels[0] - 0.761, levels[1] - 0.768):
            pane(
                (0, v.b + 0.012, h),
                v.width - 0.437,
                1.009,
                0.099,
                BINNACLE,
                rot=(0, 0, P),
                divider=[0],
                shine=2,
            )
        for s in sides:
            taillight((s * v.x * 0.732, v.b - 0.018, v.deck + 0.119), w=0.239, h=0.109)


def marquee(v, y, z, w, h=0.27, region=(0, 0, 100, 100), rear=False):
    with at((0, y, z), (0, 0, P if rear else 0)):
        flat_panel(O, w + 0.126, h + 0.066, 0.231, 0.051, BINNACLE)
        plate((0, -0.114, 0), w, h, 0.023, 0.029, iron, region=region)


def passenger(v):
    school = v.id == 1166
    double = v.id == 1167
    front = v.a
    face = "school" if school else "bus"
    levels = [2.493, v.z] if double else [v.z]
    if school:
        front = v.a + 1.307
        v.end += 1.307
        v.mid += 1.307 * 0.5
        v.span -= 1.307
    skirt(v)
    if school:
        # Long rounded bonnet on a chassis with skirted front fenders.
        press(
            (0, v.a + 0.74, 0),
            [
                (v.deck - 0.099, 1.854, 1.352, 0.168),
                (v.deck + 0.051, 1.801, 1.464, 0.199),
                (1.293, 1.663, 1.455, 0.178),
                (1.402, 1.509, 1.423, 0.183),
                (1.46, 1.239, 1.298, 0.211),
            ],
            v.color,
        )
        for s in sides:
            with at(scale=(s, 1, 1)):
                box(
                    (0.948, v.a + 0.864, 1.095),
                    (0.421, 1.344, 0.264),
                    v.color,
                    0.103,
                    k=2,
                )
                for j in range(4):
                    box(
                        (0.827, v.a + 0.621 + 0.108 * j, 1.226),
                        (0.069, 0.043, 0.149),
                        BINNACLE,
                        0.01,
                    )
    bumper(v, iron if school else CHROME)
    cab(v, front=front, top=levels[0], face=face)
    if double:
        press(
            (0, v.a + 1.034, 0),
            [
                (levels[0] - 0.152, v.width - 0.046, 1.901, 0.198),
                (levels[1] - 0.197, v.width - 0.036, 1.748, 0.136, 0.096),
                (levels[1] - 0.036, v.width - 0.052, 1.688, 0.131, 0.119),
            ],
            v.color,
        )
        pane(
            (0, v.a + 0.184, levels[1] - 0.734),
            v.width - 0.384,
            1.061,
            0.104,
            BINNACLE,
            rot=(-0.079, 0, 0),
            divider=[0],
        )
    coach_roof(v, front + (levels[0] - v.waist) * v.rake)
    front_mask(v, face)
    coach_interior(
        v, levels, BEAD if double else BINNACLE if school else "ffcd65", v.end + 0.214
    )
    if v.id != 1165:
        vent_cap((0, v.end + 0.784, v.z + 0.092), 0.809, 1.076)
    if v.id in (1166, 1167):
        vent_cap((0, v.b - 1.596, v.z + 0.092), 0.889, 1.174)
    return (0, front + 0.065, levels[0] - 0.163)


def hotel(v):
    p = passenger(v)
    art = Print("15314a", 384, 80)
    art.text("ffcd6d", "GRAND HOTEL", 50, 48, 93, 66, track=2.186)
    marquee(v, p[1], p[2], 1.567, 0.236)
    for s in sides:
        with at(scale=(s, 1, 1)):
            y = 0.281
            for i in row(5, 0.218):
                star(
                    (v.x + 0.038, y + i, 1.268),
                    0.099,
                    "ffcd6d",
                    0.093,
                    5,
                    0.501,
                    X,
                    phase=P,
                )
            box((v.x, 0.389, 1.101), (0.063, 2.15, 0.067), WHEAT, 0.012)
    with at((0, 1.379, v.z + 0.092)):
        z = luggage_rack(1.799, 2.639, 8, NICKEL)
        with at((0, 0, z)):
            luggage(-0.796, 1.407, 0.672, 0.439, "c54839", "e7b461")
            with at((0, 0.043, 0), rot=(0, 0, P)):
                luggage(0, 1.323, 0.697, 0.437, "ce8347", "803f34")
            luggage(0.785, 1.547, 0.67, 0.403, "e9c768", "964a36")
    edit(
        "Send the azure Grand Hotel shuttle out with a five-star beltline, three fitted travelling cases and twin glass entry doors that part onto the aisle."
    )


def school(v):
    p = passenger(v)
    art = Print(v.color, 384, 256)
    art.text(BINNACLE, "SCHOOL BUS", 49, 84, 92, 20, track=1.973)
    art.rect("c72332", 50, 34, 52, 68)
    art.text(white, "STOP", 50, 34, 39, 18, track=1.413)
    marquee(v, p[1], p[2], 1.208, 0.231, (0, 69, 100, 99))
    for s in sides:
        with at(scale=(s, 1, 1)):
            for i in range(2):
                c = "Xdb302b" if i else "Efd963b"
                disk(
                    (0.812 + i * 0.193, p[1] - 0.032, p[2] - 0.059),
                    0.103,
                    0.246,
                    iron,
                    b=0.019,
                    n=12,
                )
                disk(
                    (0.812 + i * 0.193, p[1] - 0.147, p[2] - 0.06),
                    0.086,
                    0.072,
                    c,
                    b=0.017,
                    n=12,
                )
            for j in range(4):
                box(
                    (v.x - 0.024, v.a + 0.643 + j * 0.143, v.deck - 0.054),
                    (0.066, 0.048, 0.214),
                    iron,
                    0.017,
                    rot=(0.211, 0, 0),
                )
    # Folded stop paddle opens across the passing lane when boarding.
    pivot = (-v.x - 0.147, v.end + 0.589, 1.479)
    box((-v.x - 0.067, pivot[1], pivot[2]), (0.155, 0.083, 0.195), SEAL, 0.009)
    with limb("StopPaddle", pivot, "y", [0, 91]):
        pose_set("entry", ["StopPaddle"])
        with at(pivot):
            beam((0, 0.043, 0), (0, 0.331, 0), 0.066, iron, 0.011)
            for t in sides:
                with at((0, 0.569, 0), rot=(0, 0, t * P / 2)):
                    panel = [
                        (0.347 * cos(a + P / 8), 0.347 * sin(a + P / 8))
                        for a in (T * j / 8 for j in range(8))
                    ]
                    if t == 1:
                        poly(panel, 0, 0.049, white, F)
                    plate(
                        (0, -0.029, 0),
                        0.616,
                        0.616,
                        0.016,
                        0.027,
                        "bd2831",
                        loop=[(0.934 * x, 0.934 * y) for x, y in panel],
                        region=(26, 0, 74, 67),
                    )
                    for j in sides:
                        disk((0, -0.041, j * 0.19), 0.037, 0.031, "Xff4739", n=11)
    note(emergency="school")
    edit(
        "Lengthen the school bus bonnet, slot the broad front wings, split the glazing at the driver and hinge a lettered STOP paddle opposite the boarding stairs."
    )


def double_decker(v):
    p = passenger(v)
    art = Print("201d29", 384, 96)
    art.text("ffc46d", "35", 12, 51, 17, 67, track=1.497)
    art.text("fff5cf", "HARBOUR", 61, 51, 71, 61, track=2.023)
    marquee(v, p[1], p[2], 1.664, 0.248)
    for s in sides:
        with at(scale=(s, 1, 1)):
            box((v.x + 0.013, 0.07, 2.403), (0.058, 8.903, 0.144), WHEAT, 0.017)
            for i in range(4):
                box(
                    (v.x, v.b - 0.619, 1.066 + 0.102 * i),
                    (0.068, 0.771, 0.041),
                    BINNACLE,
                    0.012,
                )
    box((0, v.b - 0.044, 2.389), (v.width - 0.166, 0.241, 0.114), WHEAT, 0.03)
    edit(
        "Route the red six-wheeler to the harbour. Stack the two panoramas over a cream waistline, articulate the boarding doors and space the tandem rear axles inside rolled arch lips."
    )


def trolley_bus(v):
    p = passenger(v)
    art = Print("203546", 384, 96)
    art.text("ffc13c", "7", 11, 51, 12, 65)
    art.text("fff0c7", "MARKET", 58, 51, 69, 66, track=2.091)
    marquee(v, p[1], p[2], 1.389, 0.232)
    q = (0, -0.342, v.z + 0.097)
    with at(q):
        box(O, (1.849, 0.712, 0.127), NICKEL, 0.043)
        for s in sides:
            with at(scale=(s, 1, 1)):
                for j in range(4):
                    cyl(
                        (0.656, 0, 0.057 + j * 0.055),
                        0.154 - j * 0.011,
                        0.061,
                        iron,
                        n=12,
                        b=0.009,
                    )
                p = (0.656, 0.0, 0.358)
                key = "Pole" + sign(s)
                with limb(key, p, "x", [-16, 12]), at(p):
                    pose_set("poles", [key])
                    tip = (0, 4.021, 1.469)
                    stick((0, 0.038, 0.011), tip, 0.053, iron, r2=0.031, n=10)
                    cyl(O, 0.104, 0.347, CHROME, X, b=0.021, n=18)
                    cyl(O, 0.067, 0.398, NICKEL, X, b=0.017, n=12)
                    tube(
                        [(0, 3.851, 1.451), (0, 4.012, 1.517), (0, 4.229, 1.499)],
                        0.052,
                        brass,
                        n=9,
                    )
                    socket("Wire" + sign(s), (0, 4.012, 1.558))
    for y in row(7, 0.142):
        box((0, -2.749 + y, v.z + 0.121), (1.481, 0.077, 0.163), iron, 0.027)
    edit(
        "Wire the jade trolleybus for the market route. Add a louvred resistor rack, roof insulators and independently hinged poles with bronze collectors and named wire shoes."
    )


def volume(p, w, d, h, c, rot=None):
    with at(p, rot):
        box(
            (0, 0, h * 0.49),
            (w * 0.943, d * 0.937, h * 0.863),
            "ffefd4",
            min(0.017, h * 0.112),
        )
        for s in (0.063, 0.942):
            box((0, 0, h * s), (w, d, 0.127 * h), c, 0.014)
        box((w * 0.469, 0, h * 0.502), (0.107 * w, d, h), c, 0.026)
        for s in sides:
            box(
                (w * 0.518, d * 0.347 * s, h * 0.514),
                (0.031 * w, 0.053 * d, h * 0.946),
                brass,
                0.005,
            )
        box(
            (w * 0.521, 0, h * 0.516),
            (0.029 * w, 0.373 * d, h * 0.579),
            tint(c, BEAD, 0.414),
            0.011,
        )


def shelf(p, w, n, h):
    colors = [
        "a5373c",
        "1a6c78",
        "deaf42",
        "ed7641",
        "81699b",
        "5f9c69",
        "4b6b8c",
        "a64c48",
        "c78940",
    ]
    with at(p):
        for side in sides:
            box(
                (-0.153, side * w * 0.5, h * 0.5),
                (0.41, 0.084, h + 0.148),
                board("d49a5c"),
                0.016,
            )
        for j in range(n + 1):
            dz = h * j / n
            box((-0.131, 0, dz), (0.443, w + 0.143, 0.057), board("e7b775"), 0.017)
            if j == n:
                break
            y = -w * 0.5 + 0.118
            i = 0
            while y < w * 0.5 - 0.113:
                col = colors[(i + 3 * j + 4 * (i % 3)) % len(colors)]
                ht = h / n - 0.083 - 0.051 * (i % 3)
                wd = 0.097 + 0.019 * (i % 5)
                with at((-0.056, y, dz + 0.029), rot=(0, 0, 0.026 * cos(i))):
                    # Cloth on the spine, a page block inset along its top.
                    box((0, 0, 0.5 * ht), (0.271, wd, ht), col, 0.011)
                    box((-0.028, 0, ht), (0.183, wd * 0.73, 0.008), WHEAT, 0)
                    box((0.136, 0, ht * 0.73), (0.009, wd * 0.671, 0.027), BEAD, 0)
                    if i % 2 == 0:
                        box(
                            (0.139, 0, ht * 0.171), (0.009, wd * 0.891, 0.018), brass, 0
                        )
                y += 0.112 + 0.019 * ((i + 0.5) % 5)
                i += 1


def library_bus(v):
    skirt(v)
    bumper(v, NICKEL)
    cab(v, face="bus")
    front_mask(v, "bus")
    coach_floor(v)
    coach_roof(v)
    rear_doors(v)
    box(
        (-v.x + 0.057, v.mid - 0.04, (v.deck + v.z) * 0.5 - 0.048),
        (0.116, v.span + 0.092, v.z - v.deck + 0.017),
        v.color,
        0.041,
    )
    y = v.mid - 0.087
    w = v.span - 0.631
    base = 1.213
    top = 2.799
    p = counter(v, y, w, base, top)
    folding_awning("SideShade", p, w, 1.049, ("ffefd3", "834d99"), 17, raised=76)
    shelf((v.x - 0.051, y, base + 0.073), w - 0.311, 3, top - base - 0.316)
    box(
        (v.x - 0.416, y, base + 0.698),
        (0.094, w - 0.174, 1.319),
        board("452636"),
        0.021,
    )
    for j in range(3):
        for i in range(3):
            box(
                (-0.827, v.mid - 0.253 + 1.409 * i - 1.406, v.deck + 0.14 + 0.431 * j),
                (0.451, 1.376, 0.078),
                board("bf7e48"),
                0.016,
            )
    art = Print("4b335c", 384, 192)
    art.rect("efbf58", 50, 50, 98, 97, 9)
    art.rect("4b335c", 50, 50, 95, 91, 8)
    art.text("ffce63", "RIVERTON", 50, 72, 58, 16, track=2.737)
    art.text("fff2da", "LIBRARY", 50, 41, 82, 34, track=2.142)
    for s in sides:
        art.line("f1c57b", 1.117, (50 + 32 * s, 72), (50 + 42 * s, 72))
        art.line("db9851", 1.373, (50 + 11 * s, 18), (50 + 32 * s, 18))
    art.disk("ffefb1", 50, 17, 1.261, 2.45)
    wall_sign(v, -1, v.mid, 2.046, 3.687, 1.339, "efbf58", r=0.166)
    for s in sides:
        with at(scale=(s, 1, 1)):
            box((v.x + 0.008, y, 1.068), (0.076, w - 0.091, 0.133), "efbf58", 0.014)
    with at((0, -0.68, v.z + 0.089), rot=(0, 0, 0.071)):
        volume(O, 1.076, 1.624, 0.249, "d94a41")
        volume((0.035, -0.047, 0.247), 1.028, 1.413, 0.272, "2a7668", (0, 0, 0.189))
        volume((-0.061, 0.014, 0.519), 0.971, 1.461, 0.218, "ed993d", (0, 0, -0.204))
    socket("Returns", (v.x + 0.18, y - 0.516, base + 0.066))
    edit(
        "Shelve three rows of cloth-bound books under an operable striped awning. Turn a stack of gilt-edged volumes into the library roof sign and letter the Riverton Library plaque."
    )
