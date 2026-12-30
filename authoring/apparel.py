"""Tailored clothes and shoes. Joint positions are in the standing frame."""

from dataclasses import dataclass
from portrait import *

DUNGAREE = "2a3a56"
PETROL = "1d555d"
BLUECOAT = "38547b"
DEEP = "233047"
SAIL = "f9efda"
STRAW = "f9c453"
SAFETY = "e56b26"
EVERGREEN = "25614c"
TOMATO = "bc2b33"
TRUFFLE = "442d2d"
MUD = "81422a"


@dataclass
class Outfit:
    top: str = BLUECOAT
    trim: str = "91bad5"
    pants: str = DUNGAREE
    coat: str = "shirt"
    sleeve: str = "rolled"
    collar: str = "kerchief"
    tie: str = SAFETY
    width: float = 0.218
    waist: float = 0.939
    depth: float = 1.0
    shoulders: float = 1.0
    shoes: str = MUD
    sole: str = "trainer"
    shorts: bool = False
    gloves: str = ""
    mark: str = ""
    extra: str = ""
    belt: bool = True
    step: float = 0.0
    roll: float = 0.0
    neat: float = 0.0
    leg: float = 1
    boot: float = 1.0
    length: float = 1.0

    def __post_init__(self):
        """Working clothes are knitted, tailoring and trousers are felt."""
        if self.extra != "plaid":
            stuff = "k" if self.coat in ("shirt", "vest", "coveralls", "apron", "dungarees") else "f"
            self.top = stuff + self.top[-6:]
        self.pants = "f" + self.pants[-6:]

    @property
    def seat(self):
        return 0.201 * self.leg

    @property
    def boot_lift(self):
        return 0.078 if self.sole == "skate" else 0

    @property
    def shoulder(self):
        return self.width * self.shoulders * 0.916 + 0.021


def footbed(c, lining, skin, accent, sole, side):
    """Shaped last with a raised toe, pinched waist and flatter rear heel."""
    ath = sole in ("trainer", "skate")
    high = sole == "high"
    dress = sole == "formal"
    black = "R241e2d"
    base = tint(c, "27161a", 0.375)
    upper = ("R" if not dress else "J") + c
    welt = (
        "f2dec0" if ath else "a26a3f" if high else "bf8950" if not dress else "592c22"
    )
    sections(
        [
            (0, 0.082, 0.137, -0.047),
            (0.007, 0.094, 0.146, -0.047),
            (0.021, 0.096, 0.15, -0.047),
            (0.026, 0.093, 0.148, -0.047),
        ],
        black,
        n=22,
        q=0.773,
        warp=lambda p, i, a: (p.x * (1 - 0.139 * sin(a)), p.y, p.z),
    )

    def spring(p, i, a):
        return p.x * (1 - 0.128 * sin(a)), p.y, p.z + 0.008 * max(0, -sin(a)) ** 5

    sections(
        [
            (0.009, 0.095, 0.149, -0.047),
            (0.015, 0.097, 0.15, -0.047),
            (0.032, 0.096, 0.151, -0.047),
            (0.039, 0.095, 0.15, -0.047),
            (0.044, 0.087, 0.143, -0.047),
        ],
        welt,
        n=24,
        q=0.764,
        warp=spring,
    )
    if ath:
        sections(
            [(0.026, 0.097, 0.151, -0.047), (0.031, 0.097, 0.152, -0.047)],
            accent,
            n=24,
            q=0.762,
            warp=spring,
        )
    sections(
        [
            (0.036, 0.09, 0.149, -0.046),
            (0.055, 0.098, 0.15, -0.044),
            (0.083, 0.096, 0.141, -0.038),
            (0.098, 0.091, 0.126, -0.025),
            (0.117, 0.087, 0.104, -0.007),
            (0.146, 0.079, 0.086, 0.006),
            (0.16, 0.066, 0.062, 0.008),
        ],
        upper,
        n=22,
        q=0.803,
        warp=lambda p, i, a: (
            p.x * (1 - 0.14 * sin(a)),
            p.y,
            p.z + 0.012 * max(0, -sin(a)) ** 6 if i in (0, 1) else p.z,
        ),
        shade=lambda p, i, a: tint(c, base, 0.424 * max(0, sin(a))),
    )
    last = probe()

    def top(x, y, r):
        p, n = last((x, y, 0.41), (0, 0, -1))
        assert p is not None, (x, y)
        return p + n * r

    if not dress:
        # Toe patch seam follows the upper instead of bridging the air.
        line = [
            top(x, -0.127 - 0.01 * cos(x * 23), 0.001)
            for x in np.linspace(-0.083, 0.083, 11)
        ]
        tube(line, 0.0035, tint(c, welt, 0.57), n=6)
    for s in sides:
        # Appliqué on the quarters, distinct on trainers and work boots.
        def outside(y, z, w):
            p, n = last((0.268 * s, y, z), (-s, 0, 0))
            if p is not None:
                return p + n * w
            raise ValueError(("missed upper", s, y, z))

        if ath:
            line = [
                outside(y, z, 0.0042)
                for y, z in [
                    (-0.111, 0.068),
                    (-0.094, 0.074),
                    (-0.063, 0.078),
                    (-0.038, 0.073),
                    (-0.012, 0.064),
                    (0.033, 0.088),
                    (0.055, 0.097),
                ]
            ]
            flute(
                line,
                [0.002, 0.007, 0.008, 0.011, 0.015, 0.009, 0.003],
                lining,
                0.0051,
                right=Z,
                n=6,
            )
        elif not dress:
            line = [
                outside(y, z, 0.0011)
                for y, z in [
                    (-0.102, 0.096),
                    (-0.079, 0.069),
                    (-0.05, 0.054),
                    (-0.028, 0.057),
                    (0.017, 0.072),
                    (0.046, 0.084),
                ]
            ]
            tube(line, 0.003, base, n=6)
    if dress:
        path = [
            top(x, -0.093 - 0.011 * abs(x / 0.071), 0.003)
            for x in np.linspace(-0.071, 0.071, 11)
        ]
        strip(path, 0.037, 0.009, base, Y)
        with at(top(0.039 * side, -0.099, 0.011), (-0.62, 0, -0.19 * side)):
            gasket(O, 0.049, 0.027, 0.007, 0.004, gilt, Z, n=2, k=6)
            box(O, (0.007, 0.026, 0.006), brass, 0.002)
    else:
        cord0 = lining if ath else CHAMOIS if not high else tint(c, ink, 0.543)
        for j in range(3):
            y = -0.117 + j * 0.021
            for s in sides:
                end = top(s * 0.044, y, 0.002)
                ell(
                    end,
                    (0.008, 0.008, 0.004),
                    brass if not ath else steel,
                    rot=(-0.367, 0.22 * s, 0),
                    n=8,
                    m=4,
                )
            tube(
                [
                    top(x, y - 0.005 * cos(x * 31), 0.0043)
                    for x in np.linspace(-0.042, 0.042, 7)
                ],
                0.0042,
                cord0,
                n=6,
            )
    if high:
        box((0, 0.086, 0.13), (0.041, 0.021, 0.097), base, 0.007, rot=(0.028, 0, 0))
    elif ath:
        box((0, 0.089, 0.103), (0.044, 0.026, 0.081), accent, 0.009, rot=(0.183, 0, 0))
    for j in range(5):
        box(
            (0, -0.14 + j * 0.047, 0.006),
            (0.126 if j < 3 else 0.109, 0.023, 0.012),
            black,
            0.003,
            rot=(0, 0, 0.14 * (-1) ** j),
        )


def skate_gear(s):
    box((0, -0.041, 0.071), (0.108, 0.213, 0.023), gun, 0.007)
    for j, y in enumerate([-0.115, 0.032]):
        box((0, y, 0.06), (0.134, 0.039, 0.026), steel, 0.006)
        cyl((0, y, 0.039), 0.013, 0.19, gun, X, b=0.002, n=10)
        key = "Roll" + sign(s) + str(j + 1)
        with part(key, (0, y, 0.039)):
            oblique(key, X)
            for t in sides:
                with at((0.078 * t, y, 0.039), axes((t, 0, 0))):
                    cyl(O, 0.039, 0.042, "f27722", n=16, b=0.004)
                    cyl((0, 0, 0.021), 0.027, 0.006, "faf2d6", n=13, b=0.002)
                    cyl((0, 0, 0.024), 0.014, 0.005, gun, n=10, b=0.001)
    cyl((0, -0.176, 0.052), 0.024, 0.051, "f27722", axis=(0, -0.37, -1), n=12)


def leg_chain(d, o, s):
    shorts = o.shorts
    tag = sign(s)
    x = s * 0.106 * o.leg
    hip = (x, 0.021, 0.675)
    knee = (x * 1.055, -0.042 + s * o.step * 0.477, 0.382)
    ankle = (x * 1.155, 0.021 + s * o.step, 0.128 + o.boot_lift)
    k, t, b = "Shin" + tag, "Thigh" + tag, "Foot" + tag
    color = weave(o.pants)
    width = o.leg
    knee_w = (0.073 if shorts else 0.087) * width
    with limb(t, hip, "x", [-130, 61]):
        line = [
            V(hip).lerp(V(knee), u)
            for u in [-0.14, 0.0, 0.237, 0.566, 0.79, 0.911, 1, 1.099, 1.166]
        ]
        rs = [0.085, 0.093, 0.099, 0.093, 0.09, 0.087, 0.082, 0.069, 0.038]
        if shorts:
            rs = [0.08, 0.087, 0.087, 0.079, 0.074, 0.071, 0.069, 0.06, 0.042]
        flute(
            line,
            [w * width for w in rs],
            d.skin if shorts else color,
            [w * 1.19 * width for w in rs],
            q=0.84,
            n=14,
            creases=0 if shorts else 0.027,
        )
        if shorts:
            path = [
                V(hip).lerp(V(knee), u) for u in [-0.126, 0.23, 0.462, 0.571, 0.617]
            ]
            flute(
                path,
                [
                    0.092 * width,
                    0.102 * width,
                    0.106 * width,
                    0.103 * width,
                    0.091 * width,
                ],
                color,
                [0.119, 0.123, 0.123, 0.12, 0.111],
                q=0.81,
                n=15,
            )
            flute(
                [path[-3], path[-2], path[-1]],
                [0.108 * width, 0.109 * width, 0.098 * width],
                weave(tint(o.pants, ivory, 0.137)),
                [0.128, 0.131, 0.125],
                n=16,
                q=0.837,
            )
        else:
            path = [v + V((s * r * width, 0, 0)) for v, r in zip(line[1:7], rs[1:7])]
            tube(path, 0.0032, weave(tint(o.pants, ivory, 0.192)), n=6)
            brush(
                [
                    line[4] + width * V((s * 0.068, -0.067, 0.017)),
                    line[4] + width * V((0, -0.13, -0.006)),
                    line[4] + width * V((-s * 0.052, -0.085, 0.019)),
                ],
                0.008,
                tint(color, "17142d", 0.14),
            )
        with limb(k, knee, "x", [-44, 145]):
            low = V(ankle)
            top = V(knee)
            r = (
                [0.043, 0.061, 0.066, 0.072, 0.074, 0.073, 0.048]
                if shorts
                else [0.06, 0.072, 0.078, 0.081, 0.089, 0.083, 0.038]
            )
            flute(
                [
                    low.lerp(top, v)
                    for v in [-0.127, 0.0, 0.294, 0.499, 0.726, 0.945, 1.163]
                ],
                [j * width for j in r],
                d.skin if shorts else color,
                [j * 1.113 * width for j in r],
                n=14,
                q=0.881,
                creases=0.0 if shorts else 0.024,
            )
            if o.sole == "high":
                path = [low.lerp(top, u) for u in [-0.054, 0.093, 0.247, 0.601, 0.773]]
                flute(
                    path,
                    [w * width for w in [0.079, 0.086, 0.093, 0.102, 0.105]],
                    "R" + o.shoes,
                    [w * width for w in [0.09, 0.095, 0.104, 0.114, 0.119]],
                    n=16,
                    q=0.835,
                )
                flute(
                    [low.lerp(top, u) for u in [0.684, 0.704, 0.796, 0.811]],
                    [w * width for w in [0.104, 0.109, 0.11, 0.107]],
                    o.trim,
                    [w * width for w in [0.113, 0.122, 0.122, 0.115]],
                    n=16,
                    q=0.833,
                )
                p = low.lerp(top, 0.619)
                box(
                    p + V((0.1 * width * s, 0, 0)),
                    (0.021, 0.069, 0.044),
                    tone(o.shoes, 0.675),
                    0.004,
                    rot=(0.244, 0, 0),
                )
                cyl(p + V((s * 0.112 * width, 0, 0)), 0.012, 0.009, brass, X, n=10)
            elif shorts:
                for a0, a1, r, col in [
                    (-0.061, 0.664, 0.079, "ffebc6"),
                    (0.606, 0.706, 0.083, "eee1c7"),
                    (0.551, 0.59, 0.081, o.trim),
                    (0.48, 0.512, 0.081, o.trim),
                ]:
                    flute(
                        [low.lerp(top, u) for u in [a0, a1]],
                        r * width,
                        weave(col),
                        r * 1.177 * width,
                        n=15,
                    )
            else:
                # Pressed cuffs or a soft double turn, just over the heel.
                cuff = tint(color, "cddaea", 0.038 if o.sole == "formal" else 0.201)
                path = [low.lerp(top, u) for u in [0.119, 0.132, 0.246, 0.285, 0.334]]
                flute(
                    path,
                    [j * width for j in [0.081, 0.086, 0.086, 0.084, 0.073]],
                    cuff,
                    [j * width for j in [0.089, 0.092, 0.095, 0.093, 0.081]],
                    n=16,
                    q=0.822,
                    creases=0.028,
                )
                p = low.lerp(top, 0.39)
                if o.sole != "formal":
                    brush(
                        [
                            p + V((-0.065, -0.048, 0.019)),
                            p + V((0, -0.108, -0.021)),
                            p + V((0.067, -0.052, -0.019)),
                        ],
                        0.012,
                        tint(color, cream, 0.098),
                    )
                else:
                    stick(
                        low + V((0, -0.077, 0.049)),
                        top + V((0, -0.095, -0.082)),
                        0.004,
                        tint(color, cream, 0.079),
                        n=6,
                    )
            with limb(b, ankle, "x", [-116, 106]):
                with at((ankle[0], ankle[1], 0), rot=(0, 0, s * 0.129)):
                    socket("Sole" + tag, (0, -0.047, 0))
                    socket("Heel" + tag, (0, 0.069, 0))
                    socket("Toe" + tag, (0, -0.157, 0))
                    if o.sole == "skate":
                        skate_gear(s)
                    with at((0, 0, o.boot_lift), scale=(o.boot, o.boot, 1.0)):
                        footbed(o.shoes, SAIL, d.skin, o.trim, o.sole, s)
    return dict(hip=t, knee=k, ankle=b, phase=0 if s < 0 else 0.5)


def trousers(d, o, size):
    w = o.seat
    c = weave(o.pants)
    sections(
        [
            (0.56, 0.12, 0.093, 0.023),
            (0.608, w * 0.9, 0.151, 0.022),
            (0.68, w, 0.149, 0.011),
            (0.727, w, 0.147, 0.0),
            (0.797, w * 0.861, 0.131, 0.0),
        ],
        c,
        n=22,
        q=0.731,
        shade=lambda p, i, a: tint(c, "101327", 0.14 * (1 - i / 4)),
    )
    if not o.shorts and o.coat not in (
        "formal",
        "coat",
        "tux",
        "slicker",
        "gown",
        "lab",
        "frock",
        "tunic",
        "dress",
    ):
        for s in sides:
            with at((0.095 * s, 0.153, 0.671), rot=(0.096, 0, -0.3 * s)):
                flat_panel(O, 0.129, 0.078, 0.022, 0.024, tint(c, ivory, 0.038), Y, n=3)
                tube(
                    [(-0.049, 0.011, 0.021), (0, 0.012, -0.023), (0.052, 0.011, 0.02)],
                    0.0027,
                    tint(c, CHAMOIS, 0.468),
                    n=6,
                )
    socket("Belt", (0, -0.168, 0.754))
    socket("Seat", (0, 0.02, 0.56))
    chains = [leg_chain(d, o, s) for s in sides]
    pace = 0.542
    dip = 0.041
    if o.sole == "skate":
        note(roller_radius=round(0.039 * size, 7))
        pace = 0.449
        dip = 0.038
    if o.coat == "apron":
        pace = 0.467
        dip = 0.028
    if o.coat in ("gown", "dress", "frock", "tunic"):
        pace = 0.363 if o.coat in ("gown", "dress") else 0.414
        dip = 0.019
        with part("Skirt", (0, 0, 0.773)):
            fitted_skirt(o)
    note(
        stride={
            "travel": round(pace * size, 6),
            "chains": chains,
            "dip": round(size * dip, 6),
        }
    )


def facing(f, coords, offset=0.0):
    return [decal(f, x, z, offset) for x, z in coords]


def applique(f, outline, c, h=0.008, base=-0.005):
    """Sample both boundaries and lay a turned cloth panel against the front."""
    area = sum(
        x * b - y * a for (x, y), (a, b) in zip(outline, outline[1:] + outline[:1])
    )
    if area < 0:
        outline = outline[::-1]
    # Each strip follows the underlying curved cloth closely at the corners.
    skin([facing(f, outline, r) for r in [base, h]], c, flat=True)


def seam(f, a, b, r, c, offset=0.002, n=8):
    x, z = a
    y, w = b
    pts = [
        decal(f, x + t * (y - x), z + t * (w - z), offset) for t in np.linspace(0, 1, n)
    ]
    tube(pts, r, c, n=6)


def buttons(f, x, z, count, step, c, base, r=0.011, offset=0.008):
    for j in range(count):
        p = decal(f, x, z - step * j, offset)
        with at(p, (0, 0, x * 3.54)):
            disk(O, r, 0.007, c, b=0.002, n=10)
            for s in sides:
                ell(
                    (s * r * 0.317, -0.004, 0), (0.00164, 0.001, 0.0019), base, n=6, m=4
                )


def pocket(f, x, z, w, h, cloth, rim0, flap=True, stud=brass):
    pts = [
        (x + u * w, z + v * h)
        for u, v in [
            (-0.5, 0.5),
            (-0.5, -0.269),
            (-0.363, -0.387),
            (0, -0.532),
            (0.363, -0.387),
            (0.5, -0.269),
            (0.5, 0.5),
            (0, 0.5),
        ]
    ]
    applique(f, pts, cloth, 0.007)
    for a, b in zip(pts[:6], pts[1:7]):
        seam(f, a, b, 0.00176, rim0, 0.0075, 4)
    if flap:
        outline = [
            (x + u * w, z + v * h)
            for u, v in [
                (-0.54, 0.528),
                (-0.54, 0.312),
                (0, 0.114),
                (0.54, 0.312),
                (0.54, 0.528),
                (0, 0.528),
            ]
        ]
        applique(f, outline, tint(cloth, ivory, 0.082), 0.013, -0.002)
        buttons(f, x, z + h * 0.255, 1, 0, stud, "422824", 0.008, 0.010)
    else:
        seam(f, pts[0], pts[-2], 0.005, rim0, 0.0073)


def kerchief(c, accent=SAIL):
    """Fold the square across the front and knot the free ends to one side."""
    light = tint(c, ivory, 0.293)
    dark = tint(c, "532320", 0.361)

    def warp(a, r, z, j):
        flare = max(0, -sin(a + 0.139))
        length = max(0, 1 - z / 0.114)
        return (
            r * cos(a) * (1.11 - 0.096 * length),
            r * (1 + flare * 0.185 * length) * sin(a) - 0.01,
            1.132 + z - 0.107 * flare**7 * length - 0.019 * cos(a + 0.667),
        )

    profile = [
        (0.167, 0.0),
        (0.179, 0.008),
        (0.178, 0.022),
        (0.163, 0.048),
        (0.172, 0.067),
        (0.162, 0.077),
        (0.119, 0.103),
        (0.112, 0.107),
        (0.106, 0.099),
    ]
    turned(
        O,
        profile,
        weave(c),
        n=33,
        warp=warp,
        shade=lambda a, r, z, j: tint(c, dark, 0.51 * max(0, cos(z * 124 + sin(a)))),
    )
    arr = [warp(a, 0.179, 0.018, 0) for a in np.arange(33) * T / 33]
    tube(arr, 0.0046, weave(accent), n=6, loop=True)
    with at((0.111, -0.144, 1.157), (0.068, 0.168, 0.574)):
        for j in [0, 1]:
            path = [
                (0, 0, 0),
                (0.043 + 0.015 * j, -0.035, 0.02 - 0.041 * j),
                (0.096 - 0.011 * j, -0.013, 0.04 - 0.083 * j),
                (0.13 - 0.022 * j, 0.01, 0.046 - 0.109 * j),
            ]
            flute(
                path,
                [0.019, 0.03, 0.035, 0.003],
                weave(c),
                [0.01, 0.017, 0.024, 0.003],
                Z,
                n=10,
            )
            tube(
                [V(p) + V((0, -0.012, 0.004)) for p in path[:3]],
                0.0029,
                weave(light),
                n=6,
            )
        oval_form(
            (0.01, -0.008, 0.0),
            (0.039, 0.042, 0.044),
            weave(c),
            (0.124, 0.293, 0.197),
            q=0.715,
            n=14,
        )
        brush(
            [(-0.02, -0.033, 0.012), (-0.004, -0.054, 0.0), (0.039, -0.039, -0.009)],
            0.0035,
            weave(dark),
            k=6,
        )


def belt(o):
    leather = BRIDLE
    w = o.width * o.waist
    y = 0.157 * o.depth

    def p(a, r, z, j):
        return (
            w * r * cos(a),
            y * r * sin(a) + 0.009,
            0.736 + z + 0.004 * cos(2 * a) + 0.009 * sin(a - 0.184),
        )

    turned(
        O,
        [
            (0.936, 0),
            (1.039, 0.002),
            (1.05, 0.008),
            (1.051, 0.053),
            (1.04, 0.057),
            (0.93, 0.057),
        ],
        leather,
        32,
        warp=p,
        closed=True,
    )
    for j in range(5):
        a = T * (j - 0.151) / 5
        x, y1, z = p(a, 1.041, 0.034, 0)
        box(
            (x, y1, z),
            (0.031, 0.015, 0.083),
            weave(o.pants),
            0.003,
            rot=(0, 0, a + P / 2),
        )
    with at((0, -y * 1.039, 0.751)):
        box(O, (0.098, 0.024, 0.06), TRUFFLE, 0.009)
        gasket((0, -0.011, 0), 0.087, 0.053, 0.01, 0.007, brass, n=2, k=6)
        box((0.015, -0.016, 0), (0.061, 0.009, 0.008), brass, 0.002)


def profile(o):
    w = o.width
    amt = o.waist
    d = o.depth
    # Waist, easing above the belt, ribcage and slanted shoulder yoke.
    return [
        (0.723, w * amt * 0.871, 0.13 * d, 0.003),
        (0.763, w * amt * 0.966, 0.147 * d, 0.008),
        (0.792, w * amt * 1.018, 0.153 * d, 0.007),
        (0.808, w * amt * 1.061, 0.155 * d, 0.006),
        (0.842, w * amt * 1.059, 0.16 * d, 0.003),
        (0.916, w * max(0.912, amt), 0.162 * d, 0.0),
        (0.991, w * 0.986, 0.168 * d, -0.002),
        (1.069, w * o.shoulders, 0.159 * d, 0.0),
        (1.12, w * o.shoulders * 0.94, 0.149 * d, 0.004),
        (1.162, w * o.shoulders * 0.789, 0.12 * d, 0.007),
        (1.19, 0.111, 0.1, 0.004),
        (1.193, 0.074, 0.068, 0.002),
    ]


def chest(d, o):
    c = weave(o.top)
    r = weave(o.trim)
    dark = tint(c, "202136", 0.39)

    def weight(p, i, a):
        press0 = max(0, 1 - abs(0.842 - p.z) * 6)
        q = press0 * (0.003 * cos(8 * a - 10 * p.z) + 0.0025 * sin(11 * a + 24 * p.z))
        return (
            p.x + cos(a) * q,
            p.y + sin(a) * q,
            p.z + 0.01 * press0 * sin(3 * a + 0.668) + max(0, p.z - 1) * 0.066 * cos(a),
        )

    if o.extra == "plaid":
        cabin_checks()
        sections(
            profile(o),
            c,
            n=36,
            q=0.908,
            warp=weight,
            paint=lambda p, i, a: (
                0.011 + 0.978 * acos(cos(a)) / P,
                0.027 + (p.z - 0.718) * 1.86,
            ),
        )
    else:
        sections(
            profile(o),
            c,
            n=30,
            q=0.908,
            warp=weight,
            shade=lambda p, i, a: tint(
                c, dark, 0.32 * (i in (1, 2, 5)) + 0.228 * (p.y > 0)
            ),
        )
    return probe()


def courier_shirt(d, o, f):
    c = weave(o.top)
    dark = tint(c, "152643", 0.24)
    line = tint(c, ivory, 0.489)
    seam(f, (0, 0.794), (0, 1.152), 0.019, dark, -0.002)
    seam(f, (0.091 * 0.151, 0.802), (0.091 * 0.151, 1.144), 0.0022, line, 0.011)
    buttons(f, 0, 1.004, 4, 0.055, brass, "67261f", 0.011, 0.017)
    pocket(f, 0.103, 0.968, 0.113, 0.123, tint(c, ivory, 0.056), line)
    pocket(f, -0.107, 0.967, 0.114, 0.124, dark, tint(dark, ivory, 0.468), False)
    # The enamelled cap device also appears on one breast pocket.
    if not o.extra:
        flight_badge(
            decal(f, -0.106, 0.971, 0.004),
            0.589,
            rot=(0, 0, -0.404),
            accent="ffbe43",
            base=DEEP,
        )
    elif o.extra == "plaid":
        for j in range(3):
            with at(
                decal(f, -0.124 + 0.023 * j, 1.045, 0.018),
                (0.088, -0.047 + 0.112 * j, 0.089),
            ):
                cyl(
                    O,
                    0.009,
                    0.113 - 0.022 * j,
                    SAFETY if j == 0 else MAIZE,
                    n=8,
                    b=0.0009,
                )
                cyl((0, 0, 0.056 - 0.011 * j), 0.009, 0.02, brass, n=8, b=0.001)
                cyl((0, 0, 0.067 - 0.011 * j), 0.009, 0.015, "d44448", n=9, b=0.002)
    elif o.extra == "ranch":
        ranch(o, f)
    for s in sides:
        with at(scale=(s, 1, 1)):
            applique(
                f,
                [(0.151, 1.057), (0.098, 1.146), (0.026, 1.12), (0.065, 1.024)],
                tint(c, ivory, 0.143),
                0.01,
            )
    for x, z, s in [(0.064, 0.862, 1), (0.146, 0.869, -1), (-0.152, 0.87, 1)]:
        stroke(
            f,
            [(x - 0.013, z - 0.049), (x, z - 0.009), (x + 0.019 * s, z + 0.01)],
            0.005,
            tint(c, ivory, 0.084),
            rise=-0.11,
        )


def jacket(d, o, bag):
    f = chest(d, o)
    sections(
        [
            (1.095, 0.091, 0.083),
            (1.173, 0.097, 0.097),
            (1.255, 0.091, 0.091),
            (1.34, 0.095, 0.091),
        ],
        d.skin,
        n=18,
    )
    if o.coat == "shirt":
        courier_shirt(d, o, f)
    elif o.coat == "lab":
        whitecoat(o, f)
    elif o.coat in ("dungarees", "coveralls"):
        overalls(d, o, f)
    elif o.coat == "vest":
        waistcoat(d, o, f)
    elif o.coat in ("parka", "puffer"):
        snow_coat(o, f)
    elif o.coat == "uniform" and o.extra == "epaulettes":
        sea_coat(o, f)
    elif o.coat == "uniform":
        uniform(d, o, f)
    elif o.coat in ("tux", "formal"):
        dress_coat(d, o, f)
    elif o.coat in ("coat", "slicker"):
        storm_coat(d, o, f)
    elif o.coat == "gown":
        bodice(d, o, f)
    elif o.coat == "apron":
        vendor_apron(o, f)
    elif o.coat == "marine":
        bretagne(o, f)
    elif o.extra == "juggle":
        harlequin(o, f)
    elif o.coat in ("tunic", "dress", "frock"):
        tailored(o, f)
    elif o.coat in ("tee", "jersey"):
        league(d, o, f)
    else:
        raise ValueError(o.coat)
    if o.coat in ("slicker", "coat") and o.extra == "reflective":
        night_bands(o, f)
    if o.collar == "kerchief":
        kerchief(o.tie)
    elif o.collar == "tie":
        necktie(o.tie, f)
    elif o.collar == "medal":
        medal(o, f)
    elif o.collar == "bow":
        butterfly(o.tie, f)
    elif o.collar == "scarf":
        scarf(o)
    if o.extra in ("illusion", "royal", "stars"):
        cloak(o)
    if o.extra == "orbit":
        instruments(o)
    if o.extra in ("announce", "showboat", "band"):
        braid_shoulders(o, f)
    if o.extra == "buoyancy":
        life_vest(o, f)
    if o.extra == "rescue":
        beach_guard(o, f)
    if o.extra == "rosette":
        boutonniere(f)
    if o.belt:
        belt(o)
    if o.extra in ("utility", "ranch"):
        pouches(o)
    if o.extra == "camera":
        camera_strap(o, f)
    if o.extra == "pilot":
        flight_badge(
            decal(f, -0.129, 1.012, 0.012), 0.62, (0.156, 0.0, -0.446), "ffc345"
        )
    # Keep bare coats clean. For a removable pack the webbing belongs
    # to the new item, but it still has to follow this wearer's jacket.
    rear = max(v.y for v in source.model.active.v) / source.world_scale()
    y = max(0.179, rear + 0.006)
    mount = (0, y, 0.967)
    socket("Back", mount)
    harness(o, y, bag is not None)
    if bag:
        with part("Backpack", mount), at(mount):
            bag()


def harness(o, y, wearing):
    col = BRIDLE if o.coat not in ("puffer", "parka", "vest", "tunic") else DEEP
    routes = []
    garment = probe()
    for s in sides:
        x = o.width * 0.723
        path = [
            (s * 0.088, y + 0.014, 1.048),
            (s * x, y - 0.032, 1.08),
            (s * x, 0.094, 1.141),
            (s * x, 0.061, 1.172),
            (s * x, -0.013, 1.188),
            (s * x, -0.078, 1.169),
            (s * x, -0.114, 1.122),
            (s * (x + 0.009), -0.116, 1.065),
            (s * (x + 0.024), -0.13, 0.981),
            (s * (x + 0.032), -0.112, 0.901),
            (s * (x + 0.039), -0.097, 0.859),
            (s * (x + 0.049), -0.012, 0.819),
            (s * (x + 0.046), 0.077, 0.831),
            (s * 0.127, y - 0.037, 0.872),
            (s * 0.084, y + 0.014, 0.891),
        ]
        for j in range(1, len(path) - 1):
            u, v, z = path[j]
            x0 = u * o.shoulders
            y0 = v * o.depth if 1 < j < 13 else v
            if 2 <= j <= 5:
                top, _ = garment((x0, y0, 1.7), (0, 0, -1))
                if top:
                    z = max(z, min(1.223, top.z + 0.007))
            elif j in (1, 6, 7, 8, 9, 10, 12, 13):
                t = 1 if v > 0 else -1
                hits = []
                for dx in (-0.02, -0.006, 0.006, 0.02):
                    p, _ = garment((x0 + dx, t * 0.6, z), (0, -t, 0))
                    if p:
                        hits.append(t * p.y + 0.009)
                if hits:
                    y0 = t * max(t * y0, max(hits))
                if t > 0:
                    y0 = min(y0, y - 0.014)
            elif j == 11:
                x0 = s * max(abs(x0), o.width * o.waist * 1.084)
            path[j] = (x0, y0, z)
        if not wearing:
            routes.append(
                [
                    [round(x, 5), round(z - 0.967, 5), round(y - v, 5)]
                    for x, v, z in path
                ]
            )
            continue
        # Terminate at the two inner eyes of the fitted shoulder pad.
        path[0] = (0.088 * s, y - 0.012, 1.048)
        path[-1] = (0.084 * s, y - 0.012, 0.891)
        strip(path, 0.037, 0.012, col)
        strip(
            [(u, v + 0.005 * (1 if v > 0 else -1), w) for u, v, w in path],
            0.019,
            0.005,
            tint(col, MAIZE, 0.193),
        )
        q = path[7]
        with at((q[0], q[1] - 0.009, q[2]), (0.085, 0.099 * s, 0.17 * s)):
            catch(O, 0.034, brass, col)
        for z0 in [1.048, 0.891]:
            box((s * 0.087, y - 0.019, z0), (0.046, 0.037, 0.064), col, 0.009)
            disk((s * 0.087, y - 0.003, z0), 0.012, 0.005, brass, n=11, b=0.001)
    if routes:
        note(shoulder_web=routes)


def overalls(d, o, f):
    jeans = weave(o.pants)
    with at(scale=(1, 1, 1)):
        rows = [(z, rx + 0.011, ry + 0.011, y) for z, rx, ry, y in profile(o)[:5]]
        sections(rows, jeans, n=28, q=0.862)
    for s in sides:
        x = o.width * 0.537 * s
        path = [
            (x * 0.81, -0.176, 0.969),
            (x, -0.152, 1.076),
            (x, -0.105, 1.147),
            (x, -0.027, 1.193),
            (x, 0.074, 1.176),
            (x, 0.129, 1.114),
            (x, 0.156, 1.01),
            (x, 0.15, 0.826),
        ]
        strip(path, 0.052, 0.016, jeans)
        catch((x * 0.871, -0.18, 0.993), 0.041, brass, o.pants)
        disk((x * 0.856, -0.19, 0.961), 0.009, 0.007, brass, n=9)
    drape(
        f,
        [
            (0.791, -0.154, 0.154),
            (0.821, -0.162, 0.162),
            (0.922, -0.156, 0.156),
            (0.972, -0.144, 0.144),
            (0.994, -0.134, 0.134),
        ],
        jeans,
        0.016,
    )
    flat_panel((0, -0.176, 0.899), 0.231, 0.132, 0.038, 0.019, jeans)
    box((0, -0.191, 0.913), (0.189, 0.018, 0.094), tint(jeans, ivory, 0.092), 0.008)
    seam0 = [
        (-0.089, -0.199, 0.949),
        (-0.089, -0.199, 0.879),
        (0, -0.199, 0.872),
        (0.089, -0.199, 0.879),
        (0.089, -0.199, 0.949),
    ]
    tube(seam0, 0.0025, CHAMOIS, n=5)
    # A grease pencil in the bib and a folded cotton neck.
    cyl((0.062, -0.19, 0.954), 0.009, 0.104, "ef7332", n=7, b=0.001)
    cyl((0.062, -0.19, 1.0), 0.0094, 0.015, steel, n=8)
    ring((0, 0, 1.175), 0.114, 0.018, weave(o.trim), Z, n=22, k=7)


def pouches(o):
    for s in sides:
        with at((s * 0.186, -0.105, 0.758), (0, 0.031 * s, 0.619 * s)):
            box(O, (0.134, 0.089, 0.123), BRIDLE, 0.02, k=2)
            box((0, -0.037, 0.023), (0.138, 0.044, 0.07), SADDLE, 0.011)
            box((0, -0.056, -0.001), (0.03, 0.013, 0.042), BRIDLE, 0.006)
            disk((0, -0.064, -0.01), 0.009, 0.006, brass, n=9)


def necktie(c, f):
    outline = [
        (-0.041, 1.127),
        (0.041, 1.127),
        (0.011, 1.084),
        (0.03, 0.974),
        (0.0, 0.951),
        (-0.03, 0.974),
        (-0.011, 1.084),
    ]
    drape(
        f,
        [
            (0.95, -0.002, 0.002),
            (0.969, -0.034, 0.034),
            (1.011, -0.026, 0.026),
            (1.078, -0.017, 0.017),
            (1.105, -0.027, 0.027),
        ],
        weave(c),
        0.025,
    )
    with at(decal(f, 0, 1.112, 0.012), (0.36, 0, 0)):
        box(O, (0.062, 0.04, 0.051), weave(tone(c, 0.873)), 0.011, k=2)


def waistcoat(d, o, f):
    c = weave(o.trim)
    chest0 = weave(o.top)
    for s in sides:
        # Placket and pressed shirt collars.
        drape(
            f,
            [
                (0.773, 0.002, 0.137),
                (0.814, 0.002, 0.153),
                (0.866, 0.002, 0.163),
                (0.925, 0.002, 0.171),
                (0.956, 0.002, 0.177),
                (0.997, 0.022, 0.183),
                (1.044, 0.054, 0.184),
                (1.097, 0.081, 0.174),
                (1.134, 0.103, 0.139),
                (1.152, 0.112, 0.124),
            ],
            c,
            0.012,
            s,
        )
        applique(
            f,
            [
                (x * s, z)
                for x, z in [
                    (0.003, 1.144),
                    (0.067, 1.167),
                    (0.103, 1.145),
                    (0.066, 1.062),
                ]
            ],
            tint(chest0, ivory, 0.296),
            0.019,
        )
        seam(
            f,
            (s * 0.006, 0.969),
            (s * 0.113, 1.157),
            0.006,
            tint(c, ivory, 0.238),
            0.013,
        )
        seam(
            f,
            (s * 0.072, 0.849),
            (s * 0.141, 0.863),
            0.006,
            tint(c, ivory, 0.179),
            0.015,
        )
    buttons(f, 0, 0.936, 3, 0.059, brass, TRUFFLE, 0.011, 0.015)
    path = [(-0.144, 0.0, 0.863), (-0.12, -0.144, 0.746), (-0.028, -0.169, 0.811)]
    wire = [
        decal(f, x, z, 0.017 - 0.0059 * (abs(x + 0.087) > 0.045))
        for x, _, z in bez(path, 8)
    ]
    tube(wire, 0.0036, brass, n=6)
    for p in [wire[0], wire[-1]]:
        disk(p, 0.008, 0.013, gilt, n=10)


def uniform(d, o, f):
    c = weave(o.top)
    seam(f, (0, 0.766), (0, 1.163), 0.018, tint(c, ink, 0.643), -0.002)
    seam(f, (0, 0.796), (0, 1.146), 0.0046, steel, 0.013)
    box(decal(f, 0, 1.112, 0.017), (0.021, 0.016, 0.052), gun, 0.004)
    ring((0, 0.0, 1.177), 0.126, 0.025, c, Z, n=24, k=7)
    band = weave(o.trim)
    if o.extra == "chef":
        kitchen_white(o, f)
    elif o.extra == "racer":
        speed_stripes(o, f)
    elif o.extra == "reflective":
        for s in sides:
            x = o.width * 0.548 * s
            path = [
                (x, -0.145, 0.788),
                (x, -0.15, 0.939),
                (x, -0.158, 1.041),
                (x, -0.123, 1.139),
                (x, -0.043, 1.183),
                (x, 0.066, 1.178),
                (x, 0.131, 1.116),
                (x, 0.159, 0.982),
                (x, 0.141, 0.774),
            ]
            strip(path, 0.061, 0.018, band)
            strip(
                [(a, b - (-0.008 if b > 0 else 0.008), c) for a, b, c in path],
                0.025,
                0.01,
                "e0ece7",
            )
        for z, h, w, col in [
            (0.899, 0.063, 0.015, band),
            (0.9, 0.027, 0.019, "d9e3db"),
        ]:
            rows = [
                (z + b * h, o.width * o.waist + w, 0.162 * o.depth + w, 0)
                for b in [-0.5, 0.5]
            ]
            sections(rows, col, 28, q=0.886)
        pocket(
            f, -0.071, 1.018, 0.082, 0.103, tint(c, red, 0.234), tint(c, ivory, 0.33)
        )
    else:
        for s in sides:
            pocket(
                f,
                s * 0.098,
                0.974,
                0.114,
                0.128,
                tint(c, "25283d", 0.12),
                tint(c, ivory, 0.43),
            )


def drape(f, cuts, c, h=0.007, s=1, n=8):
    """Cut rows over a convex chest with extra cloth between the seams."""
    loft = []
    for z, u, v in cuts:
        x0, x1 = sorted([u * s, v * s])
        bottom = [decal(f, x, z, -0.004) for x in np.linspace(x1, x0, n)]
        front = [decal(f, x, z, h) for x in np.linspace(x0, x1, n)]
        loft.append(front + bottom)
    skin(loft, c)


def butterfly(c, f):
    p = decal(f, 0, 1.121, 0.025)
    dark = tint(c, "361a34", 0.458)
    with at(p, (0.384, -0.067, 0)):
        for s in sides:
            with at(scale=(s, 1, 1)):
                path = [
                    (0.011, 0, 0),
                    (0.04, 0, 0),
                    (0.071, -0.007, 0.002),
                    (0.087, -0.002, 0.004),
                    (0.094, -0.002, 0.005),
                ]
                flute(
                    path,
                    [0.009, 0.022, 0.04, 0.042, 0.034],
                    weave(c),
                    [0.011, 0.021, 0.031, 0.029, 0.021],
                    Z,
                    n=12,
                    q=0.72,
                )
                oval_form(
                    (0.058, -0.023, 0),
                    (0.034, 0.011, 0.018),
                    weave(tint(c, MAIZE, 0.184)),
                    (0, -0.082, 0),
                    n=12,
                )
                brush(
                    [
                        (0.006, -0.019, 0.002),
                        (0.041, -0.039, 0.001),
                        (0.083, -0.035, 0.011),
                    ],
                    0.005,
                    dark,
                    k=6,
                )
        oval_form(O, (0.031, 0.035, 0.034), weave(c), (0.07, 0, 0.134), q=0.629, n=13)


def dress_coat(d, o, f):
    c = weave(o.top)
    edge = weave(o.trim)
    formal = o.coat == "formal"
    liner = weave(SAIL)
    drape(
        f,
        [
            (0.906, -0.009, 0.009),
            (0.965, -0.033, 0.033),
            (0.997, -0.057, 0.057),
            (1.057, -0.081, 0.081),
            (1.113, -0.119, 0.119),
            (1.151, -0.094, 0.094),
            (1.172, -0.056, 0.056),
        ],
        liner,
        0.009,
    )
    for s in sides:
        applique(
            f,
            [
                (s * x, z)
                for x, z in [
                    (0.003, 1.136),
                    (0.066, 1.163),
                    (0.103, 1.14),
                    (0.068, 1.058),
                ]
            ],
            weave("fff6e1"),
            0.016,
            0.001,
        )
        # Broad notch above an inset silk lapel.
        drape(
            f,
            [
                (0.889, 0.001, 0.017),
                (0.961, 0.024, 0.078),
                (1.052, 0.068, 0.141),
                (1.093, 0.084, 0.157),
                (1.109, 0.095, 0.12),
                (1.116, 0.104, 0.142),
                (1.149, 0.086, 0.121),
                (1.161, 0.077, 0.095),
            ],
            edge,
            0.016,
            s,
        )
        seam(
            f,
            (s * 0.016, 0.901),
            (s * 0.145, 1.082),
            0.003,
            tint(edge, ivory, 0.328),
            0.016,
        )
        seam(
            f,
            (s * 0.043, 0.953),
            (s * 0.094, 1.104),
            0.003,
            tint(edge, ivory, 0.286),
            0.016,
        )
        seam(f, (s * 0.081, 0.803), (s * 0.173, 0.831), 0.012, edge, 0.008)
    buttons(
        f,
        0.006,
        0.911,
        3,
        0.057,
        brass if formal else "J141c31",
        "f4d698",
        0.012,
        0.002,
    )
    # Hem easing over the seat below a normal jacket length.
    sections(
        [
            (0.669, 0.215 * o.leg, 0.16, 0.01),
            (0.675, 0.229 * o.leg, 0.169, 0.008),
            (0.712, 0.232 * o.leg, 0.167, 0.008),
            (0.759, max(0.188, o.width * o.waist), 0.146 * o.depth, 0.005),
            (0.794, o.width * o.waist * 0.935, 0.132 * o.depth, 0.006),
        ],
        c,
        n=28,
        q=0.77,
        warp=lambda p, i, a: (p.x, p.y, p.z + 0.026 * max(0, -sin(a)) ** 19),
    )
    if not formal:
        applique(
            f,
            [
                (0.081, 0.987),
                (0.114, 1.039),
                (0.135, 1.006),
                (0.154, 1.033),
                (0.174, 0.999),
            ],
            weave(o.tie),
            0.014,
        )
        seam(f, (0.079, 0.983), (0.166, 1.002), 0.012, edge, 0.009)


def boutonniere(f):
    p = decal(f, -0.117, 1.041, 0.015)
    with at(p, (0.169, -0.228, -0.48)):
        stick((0, -0.001, -0.059), (0, -0.015, 0.018), 0.006, "518242", n=7)
        leaf_pin((0, -0.009, -0.021), (-0.061, -0.01, 0.008), 0.021)
        leaf_pin((0.006, -0.009, -0.027), (0.051, -0.011, 0.011), 0.018)
        rosebud((0.002, -0.029, 0.015), "c32641", rot=(1.571, 0, 0), r=0.044)
        ell((-0.02, -0.026, -0.024), 0.012, PARCHMENT, n=10)
        ell((0.019, -0.029, -0.014), 0.009, PARCHMENT, n=9)
        box((0, -0.017, -0.044), (0.024, 0.024, 0.028), gilt, 0.005)


def scarf(o):
    c = weave(o.tie)
    # One end wrapped in a loop, the other has a contrast fringed tip.
    turned(
        (0, -0.005, 1.179),
        [
            (0.113, -0.041),
            (0.176, -0.056),
            (0.183, -0.038),
            (0.17, -0.015),
            (0.18, 0.016),
            (0.167, 0.033),
            (0.164, 0.049),
            (0.115, 0.064),
            (0.097, 0.046),
        ],
        c,
        35,
        warp=lambda a, r, z, i: (
            r * cos(a) * 1.104,
            r * sin(a),
            z + 0.017 * cos(2 * a + 0.137 * i),
        ),
        closed=True,
    )
    for z in [-0.032, 0.011]:
        tube(
            [
                (
                    0.193 * cos(a),
                    -0.005 + 0.179 * sin(a),
                    1.179 + z + 0.017 * cos(2 * a + 0.5),
                )
                for a in np.arange(30) * T / 30
            ],
            0.0047,
            tint(c, ivory, 0.205),
            n=6,
            loop=True,
        )
    path = [
        (0.063, -0.13, 1.178),
        (0.091, -0.18, 1.094),
        (0.088, -0.187, 0.994),
        (0.112, -0.193, 0.919),
        (0.155, -0.172, 0.861),
    ]
    strip(path, 0.096, 0.024, c)
    for u in [0.857, 0.891]:
        x = 0.155 - (u - 0.861) * 0.71
        beam(
            (x - 0.036, -0.183, u - 0.018),
            (x + 0.034, -0.185, u + 0.028),
            (0.011, 0.021),
            SAIL,
            0.002,
        )
    for j in range(-3, 4):
        x = 0.155 + 0.012 * j
        z = 0.868 + 0.008 * j
        lock(
            [
                (x, -0.174, z),
                (x + 0.015, -0.173, z - 0.016),
                (x + 0.034, -0.169 + 0.006 * sin(5 * j), z - 0.029),
            ],
            0.0067,
            c,
            right=X,
            n=7,
            steps=4,
            root=0.8,
            tip=0.583,
        )
    oval_form(
        (0.051, -0.163, 1.147),
        (0.058, 0.042, 0.048),
        c,
        (-0.243, 0.141, 0.147),
        q=0.757,
        n=14,
    )


def medal(o, f):
    for s in sides:
        path0 = [
            (0.097 * s, 0.061, 1.183),
            (0.118 * s, -0.026, 1.203),
            (0.098 * s, -0.122, 1.166),
            (0.021 * s, -0.197, 1.031),
        ]
        strip(path0, 0.035, 0.013, weave("164c81"))
        strip(
            [(x, y - 0.006, z + 0.003) for x, y, z in path0], 0.011, 0.006, weave(SAIL)
        )
    with at((0, -0.199, 0.973), (0.093, 0.097, 0.0)):
        box((0, 0, 0.063), (0.079, 0.022, 0.022), brass, 0.005)
        ring((0, 0.0, 0.05), 0.019, 0.005, gilt, Y, n=13, k=6)
        disk(O, 0.061, 0.021, "Mbe6922", b=0.004, n=22)
        disk((0, -0.011, 0), 0.056, 0.009, gilt, n=24, b=0.003)
        ring((0, -0.016, 0), 0.049, 0.003, brass, Y, n=22, k=6)
        poly(
            [
                (-0.023, 0.019),
                (-0.005, 0.035),
                (0.009, 0.035),
                (0.009, -0.021),
                (0.026, -0.021),
                (0.026, -0.033),
                (-0.023, -0.033),
                (-0.023, -0.022),
                (-0.006, -0.022),
                (-0.006, 0.012),
                (-0.023, 0.001),
            ],
            0.016,
            0.007,
            "J964219",
            F,
        )


def speed_stripes(o, f):
    for s in sides:
        path0 = [
            (0.122 * s, 0.139, 0.778),
            (0.158 * s, 0.132, 0.982),
            (0.163 * s, 0.115, 1.09),
            (0.147 * s, 0.067, 1.159),
            (0.14 * s, -0.037, 1.181),
            (0.138 * s, -0.121, 1.104),
            (0.14 * s, -0.148, 0.958),
            (0.134 * s, -0.129, 0.767),
        ]
        strip(path0, 0.071, 0.022, weave(o.trim))
        strip(
            [
                (x - 0.008 * s, y + 0.01 * (1 if y > 0 else -1), z + 0.007)
                for x, y, z in path0
            ],
            0.014,
            0.009,
            weave("ffc845"),
        )
    with ticket("b52623", 192, 160) as a:
        a.rect("fff5d3", 50, 50, 91, 91, 10)
        a.text(DEEP, "08", 50, 50, 69, 68, 1.148, slant=0.103)
    plate(
        (0, 0.151, 1.071), 0.182, 0.128, 0.023, 0.018, o.trim, rot=(P / 2 - 0.19, 0, P)
    )
    for s in sides:
        for j in range(2):
            ell(
                decal(f, s * 0.092, 0.91 - j * 0.032, 0.006),
                (0.043, 0.013, 0.013),
                o.trim if j else DEEP,
                (0, 0.01, 0.253 * s),
                n=11,
                m=6,
            )


def storm_coat(d, o, f):
    c = weave(o.top)
    band = weave(o.trim)
    sections(
        [
            (0.614, 0.211 * o.leg, 0.156, 0.013),
            (0.621, 0.225 * o.leg, 0.167, 0.019),
            (0.672, 0.227 * o.leg, 0.171, 0.019),
            (0.78, o.width * o.waist, 0.158 * o.depth, 0.013),
            (0.829, o.width * o.waist * 0.97, 0.152 * o.depth, 0.008),
        ],
        c,
        n=26,
        q=0.798,
        warp=lambda p, i, a: (p.x, p.y, p.z + 0.038 * max(0, -sin(a)) ** 4),
    )
    seam(f, (0.022, 0.752), (0.022, 1.151), 0.021, tint(c, ink, 0.258), -0.005)
    for s in sides:
        buttons(f, s * 0.063, 1.084, 4, 0.074, brass, TRUFFLE, 0.014, 0.004)
        seam(f, (s * 0.104, 0.806), (s * 0.167, 0.886), 0.013, band, 0.009)
    sections(
        [
            (0.712, o.width * o.waist + 0.018, 0.171, 0.014),
            (0.758, o.width * o.waist + 0.014, 0.172, 0.011),
        ],
        TRUFFLE,
        26,
        q=0.815,
    )
    box((0, -0.17, 0.734), (0.097, 0.024, 0.061), brass, 0.008)
    box((0, -0.18, 0.734), (0.074, 0.011, 0.04), TRUFFLE, 0.003)
    box((0.026, -0.188, 0.735), (0.048, 0.008, 0.01), brass, 0.003)


def fitted_skirt(o):
    from jubilee import ribbons

    gown = o.coat == "gown"
    wedding = o.extra == "bridal"
    c = weave(o.top)
    lining = weave(tint(o.top, "a26d51", 0.371))
    embroidery = weave(o.trim)
    # Front bell clears the knee in full stride. A box pleat against
    # the spine leaves room for a long instrument case behind the wearer.
    rolled = (
        0.155
        if gown
        else 0.276 if o.coat == "dress" else 0.412 if o.coat == "frock" else 0.548
    )
    w = 1 if gown else 0.64 if o.coat == "tunic" else 0.806
    x = o.width * o.waist

    def hem(a, t, w0):
        u = pow(t, 0.797)
        swing = sin(3 * a - 0.413) * 0.007 + sin(6 * a + 0.15) * 0.009
        h = 0.784 - (0.784 - rolled) * t + swing * t - 0.014 * max(0, sin(a)) * t
        radius = (x + 0.031) * (1 - u) + w * (0.431 + 0.023 * cos(4 * a + 0.428)) * u
        w1 = 0.171 + (0.219 if gown else 0.237) * u
        back = 0.178 + (
            0.014 * t * t + 0.113 * (max(0, t - 0.696) / 0.304) ** 2
            if gown
            else 0.011 * t + 0.065 * t**4 if o.coat == "dress" else 0.015 * t
        )
        ry = (back + w1) / 2
        bias = (back - w1) / 2
        # Pleats begin as a gathering at the waist and spread out across
        # a scalloped lower border.
        q = 0.897 if gown else 0.772
        fold = 0.024 * cos(14 * a + 0.658 * t) + 0.011 * sin(7 * a + 0.313 * t)
        r = 1 + (fold * (0.417 + 0.618 * t)) * w0
        return V(
            (
                radius * signedpow(cos(a), q) * r,
                bias + ry * signedpow(sin(a), q) * r,
                h + 0.011 * max(0, cos(14 * a + 0.658 * t)) * t * t,
            )
        )

    n = 70

    def row(t, k=1, offset=0.0):
        arr = []
        for j in range(n):
            a = T * j / n
            p = hem(a, t, k)
            arr.append(p + V((offset * cos(a), offset * sin(a), 0)))
        return arr

    outer = [
        row(t) for t in (1, 0.961, 0.893, 0.77, 0.6, 0.417, 0.205, 0.108, 0.054, 0.0)
    ]
    inner = [row(t, 0.88, -0.015) for t in (0, 0.192, 0.632, 0.968, 1)]
    skin(outer + inner, c, closed=True)
    for t0, thick, col in (
        [
            (0.952, 0.009, embroidery),
            (0.998, 0.004, embroidery),
            (0.931, 0.004, gloss(SAIL)),
        ]
        if gown
        else [(0.976, 0.007, embroidery)]
    ):
        tube(row(t0, 1, 0.001), thick, col, n=6, loop=True)
    if gown:
        # Looped garland above the bottom seam.
        arr = []
        for j in range(140):
            a = T * j / 140
            t = 0.831 + 0.049 * cos(14 * a)
            arr.append(hem(a, t, 1) + V((0.003 * cos(a), 0.003 * sin(a), 0)))
        tube(arr, 0.0041, weave("ffdea2") if wedding else brass, n=6, loop=True)
        for j in range(14):
            a = T * (j + 0.5) / 14
            with at(hem(a, 0.783, 1), (0, 0, a + P / 2)):
                if wedding:
                    blossom(
                        (0, -0.006, 0),
                        0.025,
                        "eca0a5",
                        "fff0cc",
                        rot=(-0.189, 0, 0),
                        petals=5,
                    )
                else:
                    jewel((0, -0.007, 0), (-0.201, 0, 0), "247761", w=0.018, h=0.021)
    if wedding:
        with part("Sash", (0, 0.146, 0.755)):
            ribbons((0, 0.168, 0.751), (-0.076, 0.053, P), 0.453, weave("ef7b87"), 0.91)


def bodice(d, o, f):
    c = weave(o.top)
    hem = weave(o.trim)
    wedding = o.extra == "bridal"
    # A fitted band sits above the gathering of the skirt.
    w = o.width * o.waist
    turned(
        O,
        [
            (w - 0.03, 0.753),
            (w + 0.03, 0.759),
            (w + 0.035, 0.767),
            (w + 0.028, 0.789),
            (w + 0.033, 0.817),
            (w + 0.029, 0.832),
            (w - 0.026, 0.836),
        ],
        hem,
        n=32,
        warp=lambda a, r, z, i: (
            r * cos(a),
            r * sin(a) * (0.181 / (w + 0.029)),
            z + 0.012 * cos(a),
        ),
        closed=True,
    )
    if wedding:
        for s in sides:
            seam(
                f, (s * 0.097, 0.829), (s * 0.157, 1.058), 0.006, weave("f9dfd6"), 0.001
            )
            seam(
                f, (s * 0.041, 0.829), (s * 0.083, 1.064), 0.005, weave("feddd6"), 0.002
            )
        # Folded sweetheart edge across the shoulders.
        p = [
            (-0.173, 1.091),
            (-0.121, 1.113),
            (-0.09, 1.115),
            (-0.054, 1.106),
            (0, 1.067),
            (0.053, 1.106),
            (0.09, 1.115),
            (0.121, 1.113),
            (0.173, 1.091),
        ]
        curved = facing(f, p, 0.005)
        tube(curved, 0.012, weave(SAIL), n=9)
        tube(facing(f, [(x, z - 0.014) for x, z in p], 0.01), 0.0036, hem, n=7)
        applique(
            f,
            [
                (-0.129, 1.131),
                (-0.093, 1.139),
                (-0.047, 1.12),
                (0, 1.087),
                (0.047, 1.12),
                (0.093, 1.139),
                (0.129, 1.131),
                (0.075, 1.175),
                (-0.075, 1.175),
            ],
            d.skin,
            0.006,
        )
        p = [
            (-0.087, 1.167),
            (-0.069, 1.144),
            (0, 1.107),
            (0.069, 1.144),
            (0.087, 1.167),
        ]
        necklace = bez([(x, 0, z) for x, z in p], 17)
        for v in necklace:
            ell(decal(f, v.x, v.z, 0.011), 0.009, gloss("fff2c6"), n=8, m=5)
        jewel(decal(f, 0, 1.11, 0.018), (0.242, 0, 0), "d34f67", w=0.016, h=0.024)
        rosebud((-0.081, -0.16, 0.791), "e87379", rot=(1.43, 0.12, -0.43), r=0.047)
        buttons(f, 0, 1.026, 5, 0.043, gloss("f6ddaf"), o.trim, 0.008, 0.004)
    else:
        for s in sides:
            for z in [0.944, 0.899, 0.854]:
                seam(f, (0, z - 0.018), (0.132 * s, z + 0.024), 0.008, hem, 0.003)
                buttons(f, 0.131 * s, z + 0.024, 1, 0, gilt, o.top, 0.013, 0.006)
        ring((0, 0, 1.189), 0.127, 0.027, hem, Z, n=22, k=7)


def vendor_apron(o, f):
    c = weave(o.trim)
    apron = tint(c, o.top, 0.15)
    detail = tint(c, TRUFFLE, 0.413)
    for s in sides:
        x = 0.099 * s
        path = [
            (s * 0.104, -0.171, 1.01),
            (x, -0.142, 1.115),
            (x, -0.082, 1.17),
            (0.117 * s, 0.016, 1.193),
            (0.108 * s, 0.103, 1.156),
            (0.094 * s, 0.145 * o.depth, 1.09),
            (0.075 * s, 0.163 * o.depth, 0.989),
            (0.037 * s, 0.164 * o.depth, 0.885),
            (0.015 * s, 0.16 * o.depth, 0.81),
        ]
        strip(path, 0.038, 0.011, c)
        disk((x, -0.168, 1.044), 0.012, 0.014, brass, n=10)
    # Continuous front panel. Flare the tail away from bent knees.
    n = 16
    rows = []
    for h, w, front in [
        (0.527, 0.247, -0.313),
        (0.548, 0.248, -0.311),
        (0.668, 0.237, -0.221),
        (0.746, 0.229, -0.184),
        (0.813, 0.191, -0.176),
        (0.868, 0.156, -0.177),
        (0.955, 0.14, -0.182),
        (1.029, 0.123, -0.174),
        (1.058, 0.119, -0.168),
    ]:
        points = []
        for j in range(n + 1):
            u = (2 * j / n) - 1
            y = front + 0.074 * u**2 * (0.676 if h > 0.89 else 1)
            if h < 0.693:
                y += 0.008 * sin(3 * P * u)
            z = h + (0.008 * sin(4 * u + 0.688) if h < 0.675 else 0)
            points.append((u * w, y, z))
        rows.append(points)
    with part("Apron", (0, -0.133, 0.802)):
        surface(rows, apron, back=weave(o.trim), thickness=0.012)
        for pts in [rows[0], rows[-1], [r[0] for r in rows], [r[-1] for r in rows]]:
            tube(pts, 0.0061, detail, n=7)
    x = o.width * o.waist
    sections([(0.769, x + 0.02, 0.174), (0.811, x + 0.024, 0.173)], c, n=28, q=0.851)
    with at((0, -0.221, 0.705), (-0.418, 0, 0)):
        flat_panel(O, 0.273, 0.131, 0.044, 0.031, c, n=4)
        box((0, -0.022, 0.041), (0.269, 0.013, 0.022), detail, 0.004)
        for offset in [-0.054, 0.067]:
            box((offset, -0.024, 0), (0.004, 0.008, 0.111), detail, 0.002)
        if o.extra == "blossoms":
            ring((0.066, -0.007, 0.108), 0.027, 0.009, "971e42", Y, n=13, k=6)
            ring((0.124, -0.006, 0.105), 0.027, 0.009, "971e42", Y, n=13, k=6)
            beam((0.066, -0.007, 0.084), (0.097, -0.006, 0.039), 0.011, steel, 0.002)
            beam((0.124, -0.007, 0.084), (0.086, -0.006, 0.047), 0.011, steel, 0.002)
            blossom((-0.074, -0.022, -0.004), 0.039, SAIL, "ef9038")
        elif o.extra == "paint":
            for j in range(3):
                with at((0.072 - 0.037 * j, 0.002, 0), (0, 0.209 - 0.237 * j, 0)):
                    cyl((0, 0, 0.074), 0.01, 0.107, "233f69", n=9, b=0.001)
                    cyl((0, 0, 0.141), 0.013, 0.041, brass, n=10)
                    lock(
                        [(0, 0, 0.151), (0, 0.012, 0.186), (0.014, 0, 0.213)],
                        0.021,
                        ["a53232", "18418a", "e4ac32"][j],
                        root=0.63,
                        tip=0.336,
                    )
    bow = V((0, 0.161, 0.77))
    with at(bow, (0, -0.039, P)):
        for s in sides:
            path = [
                (0, 0, 0),
                (0.038 * s, -0.051, 0.031),
                (0.079 * s, -0.045, 0.029),
                (0.112 * s, -0.02, 0.006),
                (0.096 * s, 0.014, -0.013),
                (0.031 * s, 0, -0.006),
            ]
            strip(path, 0.037, 0.009, c, Z)
        ell(O, (0.031, 0.032, 0.028), c, n=10)
    if o.extra == "orchard":
        orchard_apple((0.0, -0.183, 0.969), 0.042, "ad2425", 0.13, 0.135)
    if o.extra == "badge":
        with ticket("ffefcc", 224, 160) as a:
            a.line("a52c3f", 3, (4, 4), (96, 4), (96, 96), (4, 96), loop=True)
            a.text("96213e", "MIETTE", 50, 49, 79, 27, 1.191, slant=0.093)
            a.line("a52c3f", 2, (25, 22), (75, 22))
            a.line("a52c3f", 2, (25, 77), (75, 77))
        plate(
            (0, -0.184, 0.954),
            0.178,
            0.107,
            0.015,
            0.012,
            "d67978",
            rot=(P / 2 + 0.058, 0, 0),
        )
    elif o.extra == "paint":
        for x, z, r, col in [
            (-0.094, 0.982, 0.027, "265590"),
            (-0.068, 0.948, 0.017, "265590"),
            (0.073, 0.904, 0.024, "be3440"),
            (0.091, 0.93, 0.009, "d9752c"),
            (0.013, 0.621, 0.028, "17564b"),
        ]:
            y = -0.184 + 0.037 * abs(x / 0.124) ** 2 if z > 0.8 else -0.259
            oval_form((x, y, z), (r, 0.009, r * 1.103), col, (0.0, 0.17, x * 2), n=11)
    elif o.extra == "blossoms":
        with at((0, -0.185, 0.935), (0.176, 0, 0.0)):
            blossom(O, 0.054, "fff6d6", "e08b15")
            leaf_pin((0, -0.007, -0.021), (-0.079, 0.006, -0.016), 0.023)
            leaf_pin((0, -0.007, -0.021), (0.046, 0.0, -0.063), 0.022)


def camera_strap(o, f):
    for s in sides:
        x = 0.132 * s
        path = [
            (x, 0.052, 1.159),
            (x, -0.006, 1.198),
            (x, -0.081, 1.153),
            (0.148 * s, -0.136, 1.084),
            (0.139 * s, -0.167, 1.018),
            (0.065 * s, -0.199, 0.833),
        ]
        strip(path, 0.029, 0.012, "37212c")
        strip([(x0, y - 0.006, z + 0.005) for x0, y, z in path], 0.009, 0.007, MAIZE)
        ring((0.064 * s, -0.199, 0.828), 0.018, 0.005, brass, Y, n=10, k=6)
    with at((0, -0.198, 0.798), (0.083, 0.031, 0.021)):
        disk(O, 0.073, 0.039, "282739", b=0.007, n=18)
        ring((0, -0.017, 0), 0.059, 0.006, gun, F, n=16, k=5)
        for s in sides:
            box((s * 0.028, -0.019, 0.0), (0.022, 0.013, 0.067), gun, 0.004)


def kitchen_white(o, f):
    # Wide folded section above two columns of removable cloth buttons.
    c = weave("f5efdc")
    drape(
        f,
        [
            (0.795, -0.121, 0.13),
            (0.83, -0.134, 0.131),
            (0.945, -0.131, 0.13),
            (1.034, -0.13, 0.121),
            (1.083, -0.128, 0.087),
            (1.152, -0.064, 0.041),
        ],
        c,
        0.018,
    )
    for s in sides:
        seam(f, (s * 0.117, 0.816), (s * 0.116, 1.052), 0.003, weave(o.trim), 0.018)
        buttons(f, s * 0.084, 1.027, 4, 0.058, "2c2334", "e8b969", 0.011, 0.02)
    for s in sides:
        seam(f, (s * 0.142, 0.816), (s * 0.185, 0.868), 0.009, weave(o.trim), 0.002)
    sections(
        [
            (0.744, 0.265, 0.152, 0.0),
            (0.759, 0.271, 0.16, 0.0),
            (0.782, 0.268, 0.164, 0.0),
            (0.793, 0.252, 0.155, 0.0),
        ],
        weave(o.trim),
        n=24,
        q=0.793,
    )


def stripe(o, z, h, c):
    """Bias the outer edge by about 8 mm. The two edges of the band
    are cut on the same pattern as the jacket underneath."""
    cuts = profile(o)
    rows = []
    for height in [z - h * 0.5, z, z + h * 0.5]:
        for p, q in zip(cuts, cuts[1:]):
            if p[0] <= height <= q[0]:
                t = (height - p[0]) / (q[0] - p[0])
                _, x, y, cy = np.array(p) * (1 - t) + np.array(q) * t
                rows.append((height, x + 0.009, y + 0.009, cy))
                break
    sections(
        rows,
        weave(c),
        n=30,
        q=0.888,
        warp=lambda p, i, a: (
            p.x,
            p.y,
            p.z
            + 0.003 * sin(3 * a + 0.668) * max(0, 1 - abs(0.842 - p.z) * 6)
            + max(0, p.z - 1) * 0.066 * cos(a),
        ),
    )


def bretagne(o, f):
    for i in range(6):
        stripe(o, 0.813 + i * 0.05, 0.026, o.trim)
    if o.extra == "gelato":
        for s in sides:
            applique(
                f,
                [
                    (s * x, z)
                    for x, z in [
                        (0.001, 1.145),
                        (0.073, 1.158),
                        (0.113, 1.109),
                        (0.052, 1.047),
                    ]
                ],
                weave(o.trim),
                0.014,
            )
        with at((-0.119, -0.157, 0.963), (0.09, -0.151, -0.537)):
            disk(O, 0.063, 0.021, o.tie, b=0.008, n=18)
            disk((0, -0.009, 0.0), 0.053, 0.013, SAIL, b=0.005, n=18)
            poly(
                [(-0.024, 0.016), (0.024, 0.016), (0.0, -0.041)],
                0.018,
                0.006,
                "e89129",
                F,
            )
            for s in sides:
                disk(
                    (s * 0.012, -0.019, 0.021),
                    0.017,
                    0.006,
                    o.tie if s > 0 else "8cbb62",
                    n=12,
                )
    else:
        ring((0, 0, 1.182), 0.131, 0.026, weave(o.trim), Z, n=22, k=7)


def tailored(o, f):
    # Continuation of the box pleat into a narrow, fitted body.
    cloth = weave(o.top)
    facing = weave(o.trim)
    if o.coat == "tunic":
        ring((0, 0, 1.184), 0.134, 0.024, facing, Z, n=20, k=6)
        drape(
            f,
            [
                (0.787, -0.073, 0.073),
                (0.823, -0.109, 0.109),
                (0.956, -0.109, 0.109),
                (1.069, -0.126, 0.126),
                (1.117, -0.103, 0.103),
                (1.146, -0.067, 0.067),
            ],
            tint(cloth, ink, 0.231),
            0.01,
        )
        for j in range(4):
            z = 1.083 - 0.067 * j
            w = 0.098 - j * 0.01
            wire = facing_path(f, [(-w, z), (0, z - 0.035), (w, z)], 0.013)
            tube(wire, 0.006, o.trim, n=7)
            for p in [wire[0], wire[-1]]:
                disk(p, 0.014, 0.014, gilt, b=0.003, n=10)
        for s in sides:
            with at((s * 0.172, -0.028, 1.153), (0, 0.264 * s, 0)):
                oval_form(O, (0.085, 0.092, 0.027), facing, n=14)
                for i in range(6):
                    a = T * i / 12
                    lock(
                        [
                            (0.076 * s * sin(a), 0.079 * cos(a), 0),
                            (0.097 * s * sin(a), 0.101 * cos(a), -0.049),
                        ],
                        0.009,
                        o.trim,
                        right=Y,
                        n=7,
                        steps=4,
                        root=0.797,
                        tip=0.817,
                    )
    else:
        seam(f, (0.024, 0.778), (0.024, 1.111), 0.017, tint(cloth, ink, 0.314))
        buttons(f, 0.024, 1.066, 5, 0.061, gloss("ffdbad"), TRUFFLE, 0.013, 0.012)
        for s in sides:
            seam(f, (s * 0.094, 0.8), (s * 0.157, 0.897), 0.011, facing, 0.005)
            applique(
                f,
                [
                    (x * s, z)
                    for x, z in [
                        (0.002, 1.143),
                        (0.048, 1.173),
                        (0.101, 1.15),
                        (0.125, 1.116),
                        (0.103, 1.085),
                        (0.068, 1.068),
                    ]
                ],
                facing,
                0.016,
            )
        stripe(o, 0.804, 0.051, o.trim)
        with at((0, -0.172, 0.807)):
            gasket(O, 0.108, 0.057, 0.021, 0.006, brass, F, n=4, k=6)
            jewel((0, -0.003, 0.0), None, "26537b", 0.027, 0.023)


def facing_path(f, arc, r=0.0):
    return [decal(f, p.x, p.z, r) for p in bez([(x, 0.0, z) for x, z in arc], 9)]


def night_bands(o, f):
    # Matching silver strips over the shoulders and around the waist.
    for s in sides:
        x = o.width * 0.533 * s
        line = [
            (x, -0.144, 0.742),
            (x, -0.157, 0.882),
            (x, -0.177, 1.036),
            (x, -0.134, 1.113),
            (x, -0.071, 1.176),
            (x, 0.019, 1.19),
            (x, 0.108, 1.156),
            (x, 0.15, 1.048),
            (x, 0.151, 0.972),
            (x, 0.143, 0.746),
        ]
        strip(line, 0.052, 0.02, "e56728")
        strip(
            [
                (u, v + 0.01 * (1 if v > 0 else -1), z + 0.009 if z > 1.12 else z)
                for u, v, z in line
            ],
            0.031,
            0.011,
            o.trim,
        )
    for d, h, c in [(0.024, 0.061, "e66628"), (0.026, 0.033, o.trim)]:
        sections(
            [
                (0.856 - h * 0.5, o.width * o.waist + d, 0.162 * o.depth + d),
                (0.856 + h * 0.5, o.width * o.waist + d, 0.166 * o.depth + d),
            ],
            c,
            n=26,
            q=0.859,
        )
    ring((0, 0.002, 1.17), 0.141, 0.039, weave(o.top), Z, n=22, k=7)


def league(d, o, f):
    ring((0, 0, 1.177), 0.124, 0.021, weave(o.trim), Z, n=28, k=7)
    stripe(o, 0.804, 0.039, o.trim)
    if o.extra == "skate":
        with ticket("5b427e", 176, 144) as a:
            a.line("cfeb54", 6, (1, 88), (99, 88))
            a.text("ffffff", "27", 54, 49, 68, 56, 1.18, slant=0.27)
            a.line("cfeb54", 5, (1, 9), (99, 9))
        plate((0, -0.159, 0.977), 0.163, 0.129, 0.024, 0.011, "674995")
        stripe(o, 1.102, 0.018, o.trim)
    elif o.extra == "flock":
        with at((0, -0.179, 0.965), (0.016, 0, 0)):
            # Patch with a ewe's dark face under a tuft of cream wool.
            flat_panel(O, 0.231, 0.173, 0.017, 0.069, weave("862922"), F, n=6)
            for i in range(7):
                a = T * i / 7
                ell(
                    (0.051 * cos(a), -0.012, 0.036 * sin(a)),
                    (0.034, 0.011, 0.033),
                    weave(SAIL),
                    n=10,
                    m=6,
                )
            oval_form((0, -0.027, -0.004), (0.051, 0.012, 0.052), "3a2331", n=12)
            for s in sides:
                ell(
                    (s * 0.061, -0.027, 0.011),
                    (0.029, 0.009, 0.011),
                    TRUFFLE,
                    (0, s * 0.733, 0),
                    n=10,
                )
                disk((s * 0.021, -0.04, -0.001), 0.006, 0.006, SAIL, b=0.001, n=8)
            for j in [-1, 0, 1]:
                ell((j * 0.027, -0.039, 0.037), (0.021, 0.007, 0.016), SAIL, n=9, m=5)
        stripe(o, 1.084, 0.019, o.trim)
    else:
        for s in sides:
            for j in range(2):
                seam(
                    f,
                    (0.154 * s, 1.102 - 0.04 * j),
                    (0.061 * s, 0.994 - 0.04 * j),
                    0.012,
                    weave(o.trim),
                    0.0,
                )


def whitecoat(o, f):
    collar = weave(o.trim)
    coat = weave(o.top)
    # Long hem and a shaped shirt inset behind contrasting lapels.
    drape(
        f,
        [
            (0.914, -0.004, 0.004),
            (0.977, -0.031, 0.031),
            (1.061, -0.092, 0.092),
            (1.131, -0.104, 0.104),
            (1.163, -0.059, 0.059),
        ],
        collar,
        0.011,
    )
    for s in sides:
        drape(
            f,
            [
                (0.904, 0.008, 0.019),
                (0.962, 0.037, 0.085),
                (1.064, 0.067, 0.161),
                (1.093, 0.078, 0.111),
                (1.106, 0.086, 0.153),
                (1.139, 0.089, 0.127),
                (1.156, 0.077, 0.101),
            ],
            tint(coat, "adc7d4", 0.195),
            0.017,
            s,
        )
        seam(f, (s * 0.019, 0.923), (s * 0.159, 1.061), 0.0036, collar, 0.017)
        pocket(f, s * 0.124, 0.853, 0.101, 0.112, coat, collar, False)
    buttons(f, 0.004, 0.957, 4, 0.059, gloss("7eb6c9"), DEEP, 0.011, 0.002)
    sections(
        [
            (0.571, 0.222 * o.leg, 0.173, 0.002),
            (0.583, 0.237 * o.leg, 0.191, 0.0),
            (0.658, 0.237 * o.leg, 0.174, 0.004),
            (0.77, o.width * o.waist * 1.014, 0.155 * o.depth, 0.0),
            (0.814, o.width * o.waist * 0.97, 0.143 * o.depth, 0.002),
        ],
        coat,
        n=28,
        q=0.74,
        warp=lambda p, i, a: (p.x, p.y, p.z + 0.044 * max(0, -sin(a)) ** 18),
    )
    if o.extra == "stethoscope":
        tube(
            [
                (0.106, 0.054, 1.193),
                (0.138, 0.076, 1.202),
                (0, 0.144, 1.208),
                (-0.114, 0.071, 1.205),
                (-0.139, -0.019, 1.182),
                (-0.156, -0.123, 1.108),
                (-0.149, -0.171, 1.013),
                (-0.119, -0.174, 0.983),
            ],
            0.0093,
            "17445a",
            n=8,
        )
        disk((-0.12, -0.176, 0.987), 0.036, 0.021, steel, b=0.004, n=18)
        disk((-0.12, -0.187, 0.987), 0.029, 0.007, "174558", b=0.002, n=16)
        ring((-0.12, -0.191, 0.987), 0.018, 0.0035, "Maaccd6", Y, n=14, k=6)
        tube(
            [
                (0.106, 0.054, 1.193),
                (0.131, -0.034, 1.179),
                (0.144, -0.14, 1.068),
                (0.14, -0.166, 0.986),
            ],
            0.0093,
            "17445a",
            n=8,
        )
        for s in sides:
            path = [
                (0.14, -0.166, 0.986),
                (0.14 + 0.054 * s, -0.185, 0.971),
                (0.14 + 0.049 * s, -0.185, 0.906),
                (0.14 + 0.012 * s, -0.18, 0.888),
            ]
            pts = bez(path, 9)
            tube(pts, 0.0064, chrome, n=7)
            ell(pts[-1], 0.011, "163438", n=9)
        # A small six-spoked medical star and pin, off the centre line.
        with at((-0.078, -0.171, 0.919), (0.038, 0, -0.151)):
            disk(O, 0.037, 0.012, "14709b", n=16, b=0.004)
            for a in [0, P / 3, -P / 3]:
                box((0, -0.007, 0), (0.013, 0.005, 0.051), SAIL, 0.002, rot=(0, a, 0))
    if o.extra == "flight":
        flight_badge(decal(f, -0.114, 0.999, 0.002), 0.61, (0.112, 0, -0.397))
        for j in range(2):
            cyl(
                (0.088 + 0.027 * j, -0.154, 0.947),
                0.011,
                0.093,
                "b92b32" if j else DEEP,
                n=9,
            )


def sea_coat(o, f):
    # The captain's buttoning crosses under the beard. Four rows of paired
    # brass buttons sit above a raised dark belt and gold watch chain.
    c = weave(o.top)
    edge = weave(o.trim)
    drape(
        f,
        [
            (0.779, -0.128, 0.084),
            (0.944, -0.16, 0.096),
            (1.113, -0.151, 0.096),
            (1.17, -0.063, 0.078),
        ],
        tint(c, ink, 0.085),
    )
    for s in sides:
        buttons(f, s * 0.064, 1.072, 4, 0.077, brass, tint(c, ink, 0.2), 0.016, 0.013)
        for j in range(4):
            cyl(
                decal(f, s * 0.064, 1.072 - 0.077 * j, 0.005),
                0.009,
                0.025,
                TRUFFLE,
                Y,
                n=8,
            )
        x = s * o.width * 0.732
        with at((x, 0.0, 1.146), (0, s * 0.293, 0)):
            flat_panel(O, 0.164, 0.11, 0.038, 0.024, tint(c, ink, 0.462), Z)
            flat_panel((0, 0, 0.017), 0.143, 0.094, 0.011, 0.018, edge, Z)
            disk((-s * 0.044, 0, 0.028), 0.016, 0.012, brass, Z, n=12)
            for i in range(3):
                box(
                    (s * (0.01 + 0.021 * i), 0, 0.028),
                    (0.0094, 0.085, 0.009),
                    tint(c, ink, 0.482),
                    0.002,
                )
        seam(f, (s * 0.17, 1.098), (s * 0.111, 1.042), 0.008, edge, 0.008)
    cord_points = [
        decal(
            f,
            0.06 + 0.112 * t,
            0.906 - 0.061 * sin(t * P) - 0.012 * t,
            0.01 + 0.012 * sin(t * P),
        )
        for t in np.linspace(0, 1, 13)
    ]
    tube(cord_points, 0.0048, brass, n=6)
    for p in cord_points[::2]:
        ell(p, 0.006, gilt, n=8, m=4)
    disk(decal(f, 0.132, 0.996, 0.012), 0.036, 0.027, NIGHT, n=14)
    navy_badge(decal(f, 0.132, 0.996, 0.023), 0.041, brass, NIGHT)


def life_vest(o, f):
    # Each front float follows its own shoulder. Binding continues behind
    # the head so the open V reads as an inflated safety collar.
    tangerine = "f17922"
    burnt = "af3421"
    ink0 = "22293c"
    for s in sides:
        span = [
            (0.824, 0.032, 0.147),
            (0.854, 0.013, 0.18),
            (0.99, 0.014, 0.189),
            (1.055, 0.043, 0.194),
            (1.115, 0.077, 0.173),
            (1.157, 0.098, 0.149),
        ]
        drape(f, span, burnt, 0.043, s=s)
        drape(
            f,
            [
                (z + 0.008 if i == 0 else z, u + 0.009, v - 0.007)
                for i, (z, u, v) in enumerate(span)
            ],
            tangerine,
            0.049,
            s=s,
        )
        tube([decal(f, s * u, z, 0.048) for z, u, v in span], 0.007, "fa9943", n=7)
        arc = [
            (s * 0.116, -0.111, 1.113),
            (s * 0.123, -0.09, 1.154),
            (s * 0.13, -0.016, 1.184),
            (s * 0.127, 0.058, 1.177),
            (s * 0.116, 0.1, 1.145),
            (s * 0.097, 0.146, 1.068),
            (s * 0.082, 0.142, 0.948),
            (s * 0.082, 0.125, 0.85),
        ]
        flute(
            arc,
            [0.077, 0.073, 0.058, 0.052, 0.058, 0.092, 0.096, 0.086],
            tangerine,
            [0.042, 0.041, 0.037, 0.042, 0.044, 0.059, 0.063, 0.046],
            n=15,
            q=0.721,
        )
        for i in range(2):
            z = 0.913 + 0.106 * i
            seam(f, (s * 0.049, z), (s * 0.175, z - 0.003), 0.014, ink0, 0.052)
            box((0, -0.228, z), (0.088, 0.023, 0.034), ink0, 0.005)
            if s > 0:
                box((0, -0.243, z), (0.052, 0.014, 0.045), "M969d97", 0.004)
                box((0, -0.252, z), (0.035, 0.007, 0.025), ink0, 0.003)
        seam(f, (s * 0.098, 1.071), (s * 0.134, 1.094), 0.017, "ffeac1", 0.057)
    hook = decal(f, 0.116, 0.957, 0.068)
    with at(hook, (0, 0.19, 0)):
        box((0, 0, 0.003), (0.026, 0.028, 0.051), "fedc38", 0.006)
        cyl((0, -0.006, 0.0), 0.016, 0.031, "fedc38", X, b=0.002, n=12)
        cyl((0, -0.007, 0.0), 0.008, 0.033, "633e15", X, n=12)
        ring((0, 0, 0.031), 0.011, 0.003, brass, Y, n=12, k=5)
    tube(
        [
            hook + V((0.007, 0, 0.022)),
            (0.114, -0.215, 0.99),
            (0.1, -0.221, 1.006),
            (0.076, -0.216, 0.983),
            (0.056, -0.22, 0.958),
            (0.042, -0.228, 0.977),
            (0.02, -0.223, 1.016),
        ],
        0.003,
        ink0,
        n=6,
    )


def snow_coat(o, f):
    edge = weave(o.trim)
    c = weave(o.top)
    # Soft horizontal baffles. Leave a visible indentation at each stitch line.
    rows = profile(o)

    def measure(z, i):
        return np.interp(z, [p[0] for p in rows], [p[i] for p in rows])

    loft = []
    for j in range(5):
        for dz, a in [
            (0, 0.007),
            (0.013, 0.016),
            (0.041, 0.02),
            (0.064, 0.018),
            (0.078, 0.014),
        ]:
            z = 0.752 + j * 0.081 + dz
            loft.append((z, measure(z, 1) + a, measure(z, 2) + a, measure(z, 3)))
    body = sections(
        loft,
        c,
        n=32,
        q=0.881,
        warp=lambda p, i, a: (p.x, p.y, p.z + 0.016 * cos(a * 2)),
        shade=lambda p, i, a: tint(c, ink, 0.187 if i % 5 == 0 else 0.016),
    )
    g = probe()
    ring((0, 0.007, 1.165), 0.144, 0.048, edge, Z, n=28, k=8)
    ell((0, 0.082, 1.133), (0.199, 0.118, 0.071), c, n=21, m=9)
    seam(g, (0, 0.765), (0, 1.139), 0.019, NIGHT, 0.003, n=31)
    seam(g, (0, 0.765), (0, 1.139), 0.0093, edge, 0.016, n=31)
    for s in sides:
        seam(g, (s * 0.096, 0.814), (s * 0.178, 0.909), 0.009, edge, 0.011)
        seam(g, (s * 0.073, 1.055), (s * 0.157, 1.055), 0.012, edge, 0.012)
    p = decal(g, 0, 1.108, 0.034)
    with at(p):
        box(O, (0.027, 0.021, 0.058), gun, 0.005)
        ring((0, -0.017, -0.039), 0.021, 0.005, brass, Y, n=12, k=6)
        tube(
            [(0, -0.018, -0.061), (0.013, -0.015, -0.094), (0.016, -0.009, -0.119)],
            0.007,
            "de622b",
            n=7,
        )


def beach_guard(o, f):
    # White lifering and rope surround the raised rescue patch.
    with ticket("cc292a", 256, 184) as a:
        a.disk("fff7dd", 50, 63, 24, 34)
        a.disk("cc292a", 50, 63, 15, 21)
        for s in sides:
            for t in sides:
                a.line(
                    "f99337",
                    6,
                    (50 + s * 11, 63 + t * 15),
                    (50 + s * 16.6, 63 + t * 23),
                )
        a.text("fff4d4", "RESCUE", 50, 14, 91, 18, 0.95)
    plate((0, -0.165, 0.978), 0.172, 0.126, 0.019, 0.014, o.top)
    for s in sides:
        for i in range(2):
            seam(
                f,
                (s * (0.051 + 0.037 * i), 1.151),
                (s * (0.146 + 0.023 * i), 1.091),
                0.009,
                weave(o.trim),
                0.009,
            )
    strap = "254552"
    tube(
        [
            (-0.134, -0.045, 1.181),
            (-0.128, -0.123, 1.158),
            (-0.124, -0.159, 1.104),
            (-0.115, -0.164, 1.046),
            (-0.137, -0.158, 1.076),
            (-0.146, -0.121, 1.148),
            (-0.126, 0.002, 1.173),
        ],
        0.0035,
        strap,
        n=6,
    )
    box((-0.117, -0.168, 1.034), (0.026, 0.019, 0.052), "ffad23", 0.006)
    box((-0.117, -0.18, 1.041), (0.018, 0.008, 0.01), NIGHT, 0.001)


def cabin_checks():
    # The square repeat is folded at the side seams and scaled down on
    # the sleeves. A warm running stitch breaks the two-colour checks.
    with ticket("ca3931", 448, 320) as a:
        for i in range(5):
            a.rect("902230", 10 + 20 * i, 50, 10, 100)
            a.rect("982437", 50, 14 + 28 * i, 100, 14)
            for j in range(4):
                a.rect("462039", 10 + 20 * i, 14 + 28 * j, 10, 14)
            a.line("ed6641", 0.539, (20 * i, 0), (20 * i, 100))
            a.line("e96044", 0.719, (0, 28 * i), (100, 28 * i))
            a.line("361c29", 0.973, (20 * i + 2, 0), (20 * i + 2, 100))


def ranch(o, f):
    # Western yokes and double pearl snaps. The rolled rawhide hangs
    # from the belt on the left side and stays clear of the grip.
    for s in sides:
        seam(f, (s * 0.036, 1.113), (s * 0.112, 1.05), 0.006, "fff3d8", 0.008)
        seam(f, (s * 0.112, 1.05), (s * 0.198, 1.115), 0.006, "fff3d8", 0.008)
        for j in range(2):
            disk(
                decal(f, s * (0.084 + 0.042 * j), 0.998, 0.014),
                0.009,
                0.024,
                "fff6df",
                n=9,
            )
    with at((-0.236, 0.011, 0.667), (0.114, 0, 0.207)):
        for j in range(3):
            ring(
                (-0.009 * j, -0.003 * j, 0.003 * j),
                0.13 - 0.005 * j,
                0.0085,
                "dd913a",
                X,
                n=23,
                k=6,
            )
        for j in range(3):
            ring(
                (-0.006 * j, 0.066 - j * 0.006, 0.103),
                0.022,
                0.006,
                "944532",
                (0, 0.87, -0.48),
                n=11,
                k=5,
            )
        box((0.019, 0.007, 0.131), (0.088, 0.048, 0.031), "884a21", 0.004)
        tube(
            [
                (-0.009, 0.01, 0.119),
                (-0.027, 0.072, 0.079),
                (-0.023, 0.068, -0.019),
                (-0.026, 0.011, -0.097),
                (-0.024, 0.042, -0.123),
            ],
            0.008,
            "e29a3b",
            n=6,
        )


def instruments(o):
    with at((0.0, -0.212, 0.975), (0.017, 0, 0)):
        flat_panel(O, 0.215, 0.136, 0.046, 0.027, "333544", F)
        flat_panel((0, -0.023, 0.0), 0.195, 0.117, 0.015, 0.022, steel, F)
        with at((-0.037, -0.034, 0)):
            disk(O, 0.048, 0.019, gun, n=24)
            disk((0, -0.011, 0), 0.039, 0.008, "fff3d8", n=19)
            for i in range(8):
                a = (i - 3.5) * 0.503
                box(
                    (0.034 * sin(a), -0.016, 0.034 * cos(a)),
                    (0.003, 0.004, 0.008),
                    NIGHT if i <= 5 else "cb2516",
                    0.0006,
                    rot=(0, a, 0),
                )
            with part("Gauge", O):
                oblique("Gauge", F, [-94, 94])
                box((0, -0.024, 0.011), (0.005, 0.006, 0.04), "c22b2b", 0.002)
                disk((0, -0.023, 0), 0.008, 0.013, gun, n=11)
        for i, c in enumerate(["L88eac0", "Lf89e2c", "9e3736"]):
            z = 0.033 - i * 0.034
            flat_panel((0.053, -0.031, z), 0.054, 0.028, 0.013, 0.008, gun, F)
            flat_panel((0.053, -0.038, z), 0.044, 0.018, 0.007, 0.006, c, F)
        for s in sides:
            line = [
                (0.091 * s, 0.005, -0.023),
                (0.119 * s, 0.003, -0.054),
                (0.142 * s, 0.042, -0.103),
                (0.147 * s, 0.089, -0.116),
                (0.124 * s, 0.12, -0.122),
            ]
            tube(line, 0.011, "404152", n=7)
            cyl((0.143 * s, 0.083, -0.116), 0.018, 0.04, steel, Y, n=12)
            cyl((0.137 * s, 0.094, -0.116), 0.02, 0.022, "cf6326", Y, n=12)


def braid_shoulders(o, f):
    braid0 = "efac2d" if o.extra != "showboat" else "f8ead0"
    for s in sides:
        x = s * (o.width * 0.794)
        with at((x, 0.0, 1.184), (0.011, 0.212 * s, 0)):
            oval_form(O, (0.104, 0.077, 0.021), braid0, n=19, m=9)
            oval_form((0, 0, 0.012), (0.091, 0.063, 0.014), weave(o.top), n=19, m=8)
            disk((-s * 0.056, 0, 0.022), 0.019, 0.013, brass, Z, n=12, b=0.003)
            if o.extra != "showboat":
                for a in np.linspace(-1.566, 1.566, 13):
                    tube(
                        [
                            (0.092 * s * cos(a), 0.067 * sin(a), 0),
                            (0.099 * s * cos(a), 0.073 * sin(a), -0.026),
                            (0.101 * s * cos(a), 0.08 * sin(a), -0.051),
                        ],
                        0.008,
                        braid0,
                        n=6,
                    )
        if o.extra == "showboat":
            for j in range(3):
                with at(
                    decal(f, s * 0.111, 1.081 - j * 0.087, 0.009), (0.114, 0, s * 0.384)
                ):
                    disk(O, 0.047, 0.021, "8b1e26", b=0.003, n=19)
                    star((0, -0.012, 0.001), 0.04, "ffebd7", 0.006)
    if o.extra == "band":
        for j in range(4):
            z = 1.112 - j * 0.071
            pts = [
                decal(f, x, z - 0.024 + 0.026 * (x / 0.15) ** 2, 0.027)
                for x in np.linspace(-0.144, 0.144, 13)
            ]
            tube(pts, 0.0083, braid0, n=7)
            for p in (pts[0], pts[-1]):
                disk(p, 0.016, 0.046, brass, n=14)


def harlequin(o, f):
    # Alternating satin diamonds follow the curvature of the chest.
    colors = ["236d81", "ef735b", "ffde4c", "b02d52"]
    for j in range(3):
        for i in range(-1, 2):
            x = i * 0.105
            z = 0.85 + j * 0.09
            applique(
                f,
                [(x - 0.048, z), (x, z - 0.043), (x + 0.048, z), (x, z + 0.043)],
                weave(colors[(i + j + 1) % 4]),
                0.009,
            )
            if i == 0:
                disk(decal(f, x, z, 0.016), 0.014, 0.022, brass, n=10)
    ring((0, 0, 1.166), 0.124, 0.031, SAIL, Z, n=24, k=7)
    # Double frill around the neck.
    for j in range(15):
        a = T * j / 15
        with at((0.157 * cos(a), 0.146 * sin(a), 1.145), (0, 0.265, a)):
            oval_form(O, (0.065, 0.048, 0.027), weave("fff5d5"), n=12, m=7)
            oval_form(
                (-0.007, 0, 0.027), (0.051, 0.038, 0.021), weave("ffecdb"), n=11, m=6
            )
            ell((0.055, 0.0, -0.022), 0.013, brass, n=8, m=6)
    stripe(o, 0.795, 0.041, o.trim)


def cloak(o):
    stage = o.extra == "illusion"
    royal = o.extra == "royal"
    color = weave("392657" if stage else "802039" if royal else "2e316a")
    edge = weave("ae2546" if stage else "e9a442")
    with part("Mantle", (0, 0.109, 1.169)):

        def pleat(a, t):
            width = o.width * (0.848 + 0.211 * t) + 0.088 * t
            h = 0.887 if royal else 0.748 if stage else 0.804
            y = 0.173 + 0.107 * t**2 + 0.051 * t - (0.038 + 0.076 * t * t) * a * a
            if t < 0.18:
                y -= (0.089 + 0.136 * a * a) * max(0, 1 - t / 0.18) ** 2
            y += 0.019 * cos(a * P * 4 + 0.279 * t) * (0.719 + t * 0.278)
            z = (
                1.182
                - 0.019 * a * a
                - h * t
                + 0.05 * t**4 * (0.56 * cos(a * P * 4 + 0.275) + a * a)
            )
            return V((a * width + 0.031 * t**2, y, z))

        rows = [
            [pleat(a, t) for a in np.linspace(-1, 1, 37)] for t in np.linspace(0, 1, 22)
        ]
        surface(rows, color, back=edge, thickness=0.01)
        for t in [0.925, 0.958]:
            tube(
                [pleat(a, t) + V((0, 0.002, 0)) for a in np.linspace(-1, 1, 37)],
                0.0065,
                edge,
                n=6,
            )
        for s in sides:
            tube([pleat(s, t) for t in np.linspace(0, 1, 22)], 0.01, edge, n=6)

        # Sew the motif through the velvet with a curved satin inlay.
        def icon(u, v, r, c):
            outline = []
            for j in range(10):
                a = j * P / 5
                t = r if j % 2 == 0 else r * 0.49
                outline.append(pleat(u + t * 3.284 * sin(a), v - 1.237 * t * cos(a)))
            for a, b in zip(outline, outline[1:] + outline[:1]):
                p = pleat(u, v)
                mesh(
                    [p + V((0, 0.012, 0)), a + V((0, 0.012, 0)), b + V((0, 0.012, 0))],
                    [(0, 1, 2)],
                    c,
                )
            tube([p + V((0, 0.013, 0)) for p in outline], 0.0038, edge, n=6, loop=True)
            stick(
                pleat(u, v) - V((0, 0.012, 0)),
                pleat(u, v) + V((0, 0.013, 0)),
                r * 0.218,
                brass,
                n=8,
            )

        icon(0.014, 0.685, 0.097, brass)
        if not royal:
            for i, (a, t) in enumerate(
                [
                    (-0.416, 0.388),
                    (0.391, 0.507),
                    (-0.571, 0.754),
                    (0.616, 0.286),
                    (0.77, 0.786),
                    (-0.695, 0.624),
                ]
            ):
                icon(a, t, 0.021 + 0.007 * (i % 3), gilt)
        else:
            for j in range(16):
                u = -0.919 + j * 0.122
                p = pleat(u, 0.199)
                ell(p, (0.028, 0.029, 0.041), nap("f7f0d4"), n=11, m=7)
                if j % 3 == 0:
                    ell(
                        p + V((0, 0.026, -0.011)),
                        (0.004, 0.007, 0.014),
                        NIGHT,
                        n=8,
                        m=5,
                    )
        for s in sides:
            path = [
                pleat(s * 0.781, 0.074),
                (0.148 * s, 0.047, 1.186),
                (0.151 * s, -0.068, 1.166),
                (0.136 * s, -0.142, 1.119),
            ]
            strip(path, 0.076, 0.016, color, X)
            disk((s * 0.136, -0.149, 1.119), 0.036, 0.031, brass, n=17)
            jewel(
                (s * 0.136, -0.168, 1.118),
                (0.0, 0, s * 0.417),
                "bf3047" if not royal else "277a66",
                w=0.02,
                h=0.024,
            )
