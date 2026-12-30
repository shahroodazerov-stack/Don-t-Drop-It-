"""Faces for the courier company, its customers and the valley crowd.
The face is eased from the neck to an oval fitting block. Design the chin,
temples, brows and smile in the lower half. The top seats every loose hat.
"""

import random
from dataclasses import dataclass
from packs import *

APRICOT = "f0a06b"
NUTMEG = "9f4e32"
TOFFEE = "c8784f"
PORCELAIN = "ffcca5"
HAZEL = "82442e"
CHESTNUT = "623129"
COCOA = "382231"
OXBLOOD = "843629"
CORNSILK = "f7b35a"
PEPPER = "423644"
PEARL = "efe2ce"


@dataclass
class Face:
    skin: str = APRICOT
    hair: str = COCOA
    cut: str = "crop"
    mood: str = "grin"
    jaw: float = 1.0
    length: float = 1.0
    cheek: float = 1.0
    forehead: float = 1.0
    bridge: float = 1.0
    nose: float = 0.032
    brow: float = 0.011
    iris: str = "875131"
    eyes: float = 0.029
    set_apart: float = 0.086
    level: float = 0.002
    tilt: float = 0
    smirk: float = 0.008
    open: float = 1
    lips: float = 0.065
    facial: str = ""
    specs: str = ""
    lash: bool = False
    age: float = 0
    freckles: int = 0
    gaze: float = 0.05
    look: tuple = (0.037, -0.038, 0.091)
    shine: str = "e29450"
    part: int = 1
    studs: bool = False
    cheek_color: str = "d64d33"
    scar: bool = False

    def __post_init__(self):
        # Hair is yarn. The character's own numbers pick the lump of clay.
        self.hair = "w" + self.hair[-6:]
        self.rnd = random.Random(repr((self.skin, self.hair, self.cut, self.iris, self.look)))
        self.kind = self.rnd.choice(("pear", "long", "square", "button"))
        self.snout = self.rnd.choice(("bulb", "droop", "hook", "button"))
        self.teeth = self.rnd.choice(("gap", "buck", "row", "row"))

    def blush(self, f):
        return tint(self.skin, self.cheek_color, f)


def foundation(d):
    """A lump of clay with a round scalp for the hats and any chin it likes."""
    jowl, chin, drop, out = {
        "pear": (1.20, 1.16, 1.03, 0.010),
        "long": (0.95, 1.02, 1.17, 0.018),
        "square": (1.08, 1.34, 1.04, 0.004),
        "button": (1.06, 0.86, 0.95, 0.0),
    }[d.kind]
    chin *= d.jaw
    jowl *= d.cheek
    if d.facial in ("full", "round", "braided"):
        jowl = min(jowl, 1.0)  # the beard does the jowls
    rows = [
        (-0.212, 0.050 * chin, 0.052, -0.052 - out),
        (-0.204, 0.096 * chin, 0.097, -0.047 - out),
        (-0.180, 0.140 * chin, 0.138, -0.030 - out),
        (-0.145, 0.176 * (chin + 2 * jowl) / 3, 0.166, -0.020 - out * 0.6),
        (-0.108, 0.189 * min(jowl, 1.12), 0.180, -0.012),
        (-0.070, 0.203 * min(jowl, 1.04), 0.187, -0.008),
        (-0.035, 0.204, 0.185, -0.003),
        (0.004, 0.203, 0.181),
        (0.040, 0.203 * d.forehead, 0.182),
        (0.080, 0.201 * d.forehead, 0.181),
        (0.111, 0.193, 0.173),
        (0.127, 0.184, 0.167),
        (0.149, 0.17, 0.15),
        (0.184, 0.139, 0.123),
        (0.215, 0.1, 0.089),
        (0.229, 0.039, 0.036),
    ]
    lean = d.rnd.uniform(-0.05, 0.05)
    wave = d.rnd.uniform(0, T)

    def heat(p, i, a):
        x = abs(p.x)
        glow = exp(-(((x - 0.125) / 0.055) ** 2) - ((p.z + 0.075) / 0.042) ** 2)
        c = tint(d.skin, d.cheek_color, 0.5 * glow * max(0.0, -sin(a)))
        return tint(c, "7c301f", 0.09 * (p.z < -0.172) + 0.05 * max(0, sin(5 * a + 31 * p.z)))

    def press(p, i, a):
        # Thumbed into shape, so never quite level or even.
        low = max(0.0, -p.z)
        k = 1 + 0.011 * sin(3 * a + wave + 17 * p.z) if p.z < 0.07 else 1
        return (p.x * k + lean * low, p.y * k, p.z * (d.length * drop if p.z < 0 else 1))

    start = len(source.model.active.f)
    sections(rows, d.skin, 36, 0.96, shade=heat, warp=press)
    for s in sides if d.facial not in ("full", "round", "braided") else ():  # one always a little fatter
        r = (0.052 if d.kind == "long" else 0.062) + 0.005 * s * (1 if lean > 0 else -1)
        oval_form(
            (s * 0.122 * jowl, -0.128, -0.078 * d.length),
            (r, r * 0.86, r * 0.80),
            d.blush(0.30),
            (0, 0.2 * s, 0.35 * s),
            n=18,
            m=12,
        )
    return probe(first=start)


def nose_shape(d, f):
    k = 0.45 + 0.55 * d.nose / 0.032
    c = d.blush(0.36)

    def warm(v):
        return tint(d.blush(0.26), d.cheek_color, 0.24 * max(0, -v.y) + 0.12 * max(0, -v.z))

    p = decal(f, 0, -0.040)
    if d.snout == "button":
        oval_form(p + V((0.003, -0.016, 0)) * k, V((0.036, 0.034, 0.032)) * k, c, n=18, m=12, shade=warm)
        return
    r, at0 = {
        "bulb": ((0.053, 0.052, 0.047), (0.004, -0.032, -0.002)),
        "droop": ((0.040, 0.045, 0.054), (-0.004, -0.034, -0.012)),
        "hook": ((0.038, 0.040, 0.036), (0.004, -0.050, -0.014)),
    }[d.snout]
    oval_form(p + V(at0) * k, V(r) * k, c, (-0.16, 0, 0.1), n=20, m=14, shade=warm)
    if d.snout != "bulb":
        flute(
            [p + V((0, 0.012, 0.062)), p + V((0, -0.006, 0.040)), p + V((0.002, -0.026 * k, 0.012)), p + V(at0) * k],
            [0.014, 0.021, 0.027 * k, 0.026 * k],
            d.blush(0.2),
            n=12,
        )
    for s in sides:
        oval_form(p + V((s * r[0] * 0.86, at0[1] * 0.42, at0[2] - r[2] * 0.36)) * k, V((0.017, 0.020, 0.014)) * k, c, n=12)


def pinna(d):
    with part("Ears", (0, 0.014, -0.03)):
        for s in sides:
            with at(
                (s * (0.202 * d.cheek + 0.004), 0.008, -0.034 + 0.006 * s),
                (-0.097, 0.368 * s, 0.467 * s),
            ):
                round_ear(
                    O,
                    (0.050, 0.056, 0.078),
                    d.blush(0.143),
                    tint(d.skin, "ab3931", 0.648),
                    n=16,
                )
                brush(
                    [
                        (-0.016 * s, -0.021, -0.02),
                        (0.036 * s, -0.019, 0.002),
                        (0.015 * s, -0.017, 0.04),
                        (-0.01 * s, -0.017, 0.029),
                    ],
                    0.007,
                    d.blush(0.173),
                    k=6,
                )
                if d.studs:
                    ell((0.009 * s, -0.022, -0.051), 0.011, gilt, n=10, m=6)


def brow_line(d, f, s, closed):
    """Snipped yarn pushed into the clay."""
    c = tint(d.hair, "35212e", 0.3)
    bush = d.brow / 0.011 * (1.25 if d.age > 0.5 else 1)
    lift = d.level + 0.055 + 0.004 * s
    lift += {"wow": 0.022, "laugh": 0.010, "joy": 0.012, "stern": -0.012}.get(d.mood, 0) + (0.008 if closed else 0)
    tilt = {"stern": -0.38, "wow": 0.12, "laugh": 0.10}.get(d.mood, 0.04) + 5 * s * d.smirk
    for k in range(7):
        x = (k / 6 - 0.5) * 0.074
        z = lift - x * tilt - abs(x) * 0.16
        p = decal(f, s * (d.set_apart + 0.004 + x), z, 0.002)
        b = d.rnd.uniform(-0.007, 0.007) + x * 0.2
        flute(
            [p + V((0, 0.007, -0.013)), p + V((s * b, -0.011, 0.003)), p + V((s * (2 * b + 0.005), -0.010, 0.015 + d.rnd.uniform(0, 0.007)))],
            [0.0095 * bush, 0.0090 * bush, 0.0035],
            c,
            n=6,
        )
    if d.scar and s == 1:
        x = d.set_apart
        stroke(f, [(x + 0.021, 0.099), (x + 0.016, 0.068), (x + 0.013, 0.043)], 0.0045, tint(d.skin, ivory, 0.4), k=5)


def gaze_at(d, f):
    """Black beads under heavy clay lids, the same eyes as the rest of the cast."""
    ink = "J17120f"
    pts = {s: decal(f, d.set_apart * s, d.level + 0.004 * s, 0.002) for s in sides}
    lid = {"stern": 0.26, "wow": 0.86, "laugh": 0.60, "smile": 0.52}.get(d.mood, 0.60) - 0.28 * d.age
    open_s = []
    for s in sides:
        closed = d.mood == "joy" or (d.mood == "wink" and s == d.part)
        brow_line(d, f, s, closed)
        r = d.eyes * (1.22 if s < 0 else 1.13)
        cut = -0.36 if closed else lid + 0.05 * s

        def shell(size, low, high, c):
            # The part of a ball between two heights, closed where it is cut.
            e0, e1 = asin(max(-0.97, low)), asin(min(0.97, high))
            rings = []
            for j in range(9):
                e = e0 + (e1 - e0) * j / 8
                rings.append([(size * cos(e) * cos(a), size * cos(e) * sin(a), size * sin(e)) for a in (T * i / 18 for i in range(18))])
            skin(rings, c)

        with at(pts[s], (0, 0.10 * s, 0.32 * s), scale=r):
            shell(1.24, cut, 1, d.blush(0.06))
            shell(1.20, -1, cut - 0.07 if closed else -0.62, d.blush(0.20))
            if closed:
                oval_form((0, 0, cut * 1.22), (1.16, 1.16, 0.10), "2b1a18", n=16, m=6)
            if d.lash:
                for a in (0.35, 0.75, 1.15):
                    q = V((s * sin(a), -cos(a), 0)) * 1.18 + V((0, 0, cut))
                    flute([q, q + V((s * 0.30 * sin(a) + s * 0.1, -0.20, 0.16)), q + V((s * 0.55 * sin(a) + s * 0.2, -0.24, 0.44))], [0.11, 0.09, 0.03], "35202b", n=5)
        if not closed:
            open_s.append((s, r))
        for j in range(d.freckles):
            u, l, r0 = [
                (0.039, -0.050, 0.0062), (0.012, -0.056, 0.0050), (0.050, -0.074, 0.0050), (-0.029, -0.053, 0.0042),
                (0.070, -0.052, 0.0048), (0.022, -0.082, 0.0046), (-0.019, -0.066, 0.0042), (0.066, -0.080, 0.0044),
            ][j]
            ell(decal(f, s * (d.set_apart + u), l), (r0, 0.6 * r0, r0), tint(d.skin, "64221c", 0.5), n=7, m=4)
    if not open_s:
        return
    source.model.info.setdefault("blinks", {})["Eyes"] = wink_axis(Z)
    with part("Eyes", (pts[1] + pts[-1]) * 0.5):
        for s, r in open_s:
            ell(pts[s] + V((0, -0.002, 0)), r, ink, n=18, m=12)


def curved_patch(f, x0, z0, w, h, c, power=0.0, depth=0.003, k=13):
    # Thin tapered bands that sit on the shifting planes of a cheek.
    rows = []
    for i in range(k + 1):
        u = 2 * i / k - 1
        z = z0(u)
        v = h(u)
        a = x0 + u * w
        points = []
        for t, r in [
            (-1, -0.0016),
            (1, -0.0016),
            (1, depth * 0.77),
            (0.51, depth),
            (0, depth * 1.02),
            (-0.51, depth),
            (-1, depth * 0.77),
        ]:
            q = decal(f, a, z + t * v)
            q.y -= r
            points.append(q)
        rows.append(points)
    skin(rows, c)


def smile_line(d, f):
    """A cut in the clay with a rolled lower lip and whatever teeth are left."""
    dark, bone = "43191c", "f1e6cc"
    lip = d.blush(0.42)
    w = d.lips * 1.22
    z0 = -0.120 * d.length - (0.010 if d.snout == "droop" else 0)
    # corner height, gap at the middle, taller at one side
    corner, gap = {
        "stern": (-0.014, 0.006), "smile": (0.022, 0.008), "wink": (0.024, 0.009), "wow": (-0.004, 0.048),
        "laugh": (0.030, 0.050), "joy": (0.026, 0.030), "grin": (0.026, 0.026),
    }.get(d.mood, (0.022, 0.012))
    if d.mood == "wow":
        w *= 0.52

    def centre(u):
        return z0 + corner * u * u + d.smirk * u

    def half(u):
        return 0.0022 + gap * 0.5 * d.open * max(0, 1 - u * u) ** 0.6

    curved_patch(f, 0, centre, w, half, dark, depth=0.004)
    if gap > 0.02:
        curved_patch(f, 0, lambda u: centre(u * 0.6) - 0.55 * half(u * 0.6), w * 0.6, lambda u: 0.0005 + 0.30 * half(u * 0.6) * (1 - u * u) ** 0.6, "c65e5c", depth=0.0062)
    spots = {"gap": ((-0.42, 0.020), (0.30, 0.024)), "buck": ((-0.15, 0.021), (0.15, 0.019)), "row": ((-0.58, 0.014), (-0.30, 0.017), (0.02, 0.016), (0.33, 0.018), (0.60, 0.013))}[d.teeth]
    if gap < 0.02:
        spots = spots[:1] if d.teeth == "gap" else spots if d.teeth == "buck" and d.mood != "stern" else ()
    for u, wide in spots:
        tall = max(0.012, min(0.020, half(u) * 1.15)) * d.rnd.uniform(0.85, 1.15)
        p = decal(f, u * w, centre(u) + half(u) - tall * 0.42, 0.004)
        box(p, (wide, 0.010, tall), bone, 0.004, (0, d.rnd.uniform(-0.12, 0.12), u * 0.5))
    line = (-1.05, -0.6, 0, 0.6, 1.05)
    c1 = lambda u: max(-1, min(1, u))
    stroke(f, [(w * u, centre(c1(u)) + half(c1(u)) + 0.003) for u in line], 0.0062, d.blush(0.12), k=12, n=7)
    stroke(f, [(w * u * 0.92, centre(c1(u)) - half(c1(u)) - 0.005) for u in line], 0.0105, lip, k=12, n=8, tips=(0.3, 0.3))
    for s in sides:  # a thumbnail dent at each corner
        ell(decal(f, s * w * 1.06, centre(s) + 0.002), (0.007, 0.005, 0.010), d.blush(0.5), n=8, m=5)


def hairline(d, f):
    """Continuous temple and nape strip follows the shape of this skull."""
    col = d.hair
    full = d.cut in (
        "crop",
        "twists",
        "curls",
        "puffs",
        "bob",
        "page",
        "quiff",
        "long",
        "side_tail",
        "bun",
        "braid",
    )

    def edge(a):
        hair = 0.109 - 0.244 * min(1, max(0, (sin(a) + 0.69) * 0.741)) ** 0.785
        sideburn = -0.045 * exp(-(((sin(a) + 0.392) / 0.101) ** 2))
        return (
            hair
            + sideburn
            + 0.006 * sin(a * 6.0 + 0.997 * d.part)
            + 0.004 * sin(13 * a)
            - max(0, sin(a))
            * (
                0.008 + 0.021 * max(0, sin(16 * a + 1.61 * sin(5 * a))) ** 2
                if full
                else 0.004
            )
        )

    def point(a, t, weight):
        z = edge(a)
        z = z + (0.13 - z) * t
        ray = V((cos(a), sin(a), 0))
        p, n = f((cos(a), sin(a), z), -ray)
        if p is None:
            raise ValueError(("hairline", z, a))
        return p + ray * weight

    if d.cut != "bald":
        waves = []
        cols = []
        for t, w in [
            (0, -0.01),
            (0.008, 0.005),
            (0.13, 0.012),
            (0.311, 0.013),
            (0.576, 0.011),
            (0.883, 0.009),
            (1, 0.005),
        ]:

            def detail0(a):
                return (
                    (0.002 + 0.007 * (1 - t) * max(0, sin(a)))
                    * cos(16 * a + 1.61 * sin(5 * a) + 1.264 * t * (1 - 0.8 * sin(a)))
                    if full
                    else 0
                )

            ring0 = [
                point(a, t, w + detail0(a)) for a in (T * j / 72 for j in range(72))
            ]
            waves.append(ring0)
        for z, x, y in [
            (0.148, 0.186, 0.168),
            (0.174, 0.171, 0.155),
            (0.207, 0.137, 0.129),
            (0.228, 0.109, 0.092),
            (0.249, 0.05, 0.046),
            (0.253, 0.017, 0.015),
        ]:
            waves.append(
                [(x * cos(a), y * sin(a), z) for a in (T * j / 72 for j in range(72))]
            )
        skin(waves, col, cap=False)
        cyl((0, 0, 0.251), 0.018, 0.005, col, n=16, b=0.001)
        if d.cut != "buzz":
            for s in sides:
                with at(scale=(s, 1, 1)):
                    lock(
                        [
                            (0.149, -0.126, 0.099),
                            (0.201, -0.099, 0.07),
                            (0.202, -0.051, -0.011),
                            (0.201, -0.064, -0.039),
                        ],
                        0.028,
                        col,
                        0.596,
                        Y,
                        n=10,
                        root=0.396,
                    )
    if d.cut in ("crop", "short", "spikes"):
        with at(scale=(d.part, 1, 1)):
            for i, (p, q, r, h) in enumerate(
                [
                    (
                        (0.08, -0.138, 0.1),
                        (0.141, -0.146, 0.114),
                        (0.17, -0.108, 0.04),
                        0.042,
                    ),
                    (
                        (0.017, -0.143, 0.111),
                        (-0.014, -0.19, 0.106),
                        (-0.104, -0.169, 0.069),
                        0.037,
                    ),
                    (
                        (0.121, -0.128, 0.109),
                        (0.094, -0.196, 0.081),
                        (-0.018, -0.195, 0.081),
                        0.041,
                    ),
                    (
                        (-0.076, -0.107, 0.108),
                        (-0.123, -0.169, 0.076),
                        (-0.18, -0.1, 0.025),
                        0.033,
                    ),
                    (
                        (-0.019, -0.132, 0.116),
                        (-0.082, -0.187, 0.1),
                        (-0.165, -0.134, 0.052),
                        0.034,
                    ),
                ]
            ):
                lock(
                    [p, q, r],
                    h,
                    tint(col, d.shine, 0.047 * (i % 3)),
                    0.824,
                    Z,
                    n=10,
                    steps=8,
                    root=0.245,
                )
    if d.cut == "bald":
        with part("SideLocks", (0, 0.126, 0.051)):
            tonsure(d, f)
    if d.cut == "buzz":
        # A low widow's peak set around the temples.
        for s in sides:
            stroke(
                f,
                [(0, 0.083), (s * 0.059, 0.12), (s * 0.123, 0.1), (s * 0.181, 0.028)],
                0.015,
                col,
                rise=0.145,
                k=9,
            )


def face(d, hat=None):
    f = foundation(d)
    nose_shape(d, f)
    gaze_at(d, f)
    smile_line(d, f)
    pinna(d)
    hairline(d, f)
    head_block()
    if d.facial:
        beard(d, f)
    if d.specs:
        eyeglasses(d)
    coiffure(d, hat is not None)
    socket("Face", decal(f, 0, -0.019, 0.061))
    socket("Hat", (0, 0, 0.127))
    if hat:
        with part("Headwear", (0, 0, 0.127)), at((0, 0, 0.127)):
            hat()


def head_block():
    # Compress only the upper skull. A soft limit keeps the layers distinct
    # and leaves a hair-thin gap at the edge of the circular hat band.
    shape = [
        (0.081, 0.239),
        (0.092, 0.214),
        (0.104, 0.205),
        (0.113, 0.196),
        (0.119, 0.194),
        (0.128, 0.193),
        (0.144, 0.19),
        (0.166, 0.178),
        (0.18, 0.172),
        (0.212, 0.144),
        (0.227, 0.124),
        (0.246, 0.084),
        (0.26, 0.031),
    ]
    m = source.model
    inv = m.linear.inverted()
    for v in m.active.v:
        p = inv @ (v - m.offset)
        if p.z < 0.081:
            continue
        r = hypot(p.x, p.y / 0.926)
        for (a, b), (c, e) in zip(shape, shape[1:]):
            if p.z <= c:
                limit = b + (e - b) * (p.z - a) / (c - a)
                if r > limit - 0.004:
                    remain = (
                        limit - 0.004 + 0.004 * (1 - exp(-(r - limit + 0.004) / 0.012))
                    ) / r
                    p.x *= remain
                    p.y *= remain
                    v[:] = m.world(p)
                break


def eyeglasses(d):
    with part("Spectacles", (0, -0.183, 0.001)):
        if d.specs == "snow":
            with at((0, 0.015, 0.014)):
                oval_mask(d)
            return
        metal = (
            "58322b"
            if d.specs == "square"
            else "221e32" if d.specs == "sun" else "Me6a142"
        )
        r = 0.063 if d.specs == "round" else 0.069
        for s in sides:
            with at((s * d.set_apart, -0.209, d.level), (0.03, 0, s * 0.227)):
                if d.specs == "round":
                    ring(O, r, 0.0067, metal, F, n=22, k=7)
                else:
                    gasket(O, 0.14, 0.106, 0.031, 0.0075, metal, F, 5, 7)
                if d.specs == "sun":
                    flat_panel(O, 0.137, 0.101, 0.007, 0.03, "J203753", F, 5)
                    for dx in (-0.026, -0.012):
                        beam(
                            (dx, -0.005, 0.034),
                            (dx + 0.024, -0.005, -0.016),
                            0.006,
                            "648493",
                            0.001,
                        )
                box((s * (r + 0.006), 0.0, 0.01), (0.031, 0.017, 0.025), metal, 0.005)
                disk((s * (r + 0.009), -0.009, 0.011), 0.006, 0.004, gilt, n=9)
                tube(
                    [
                        (s * (r + 0.012), 0, 0.013),
                        (s * (r + 0.021), 0.031, 0.025),
                        (s * (r + 0.033), 0.131, 0.024),
                        (s * (r + 0.031), 0.171, -0.018),
                    ],
                    0.0068,
                    metal,
                    n=7,
                )
        bridge = bez(
            [
                (-0.032, -0.224, 0.006 + d.level),
                (0, -0.232, 0.031 + d.level),
                (0.032, -0.224, 0.006 + d.level),
            ],
            8,
        )
        tube(bridge, 0.006, metal, n=8)


def tuft(x, y, z, w, h, depth, c, t):
    oval_form(
        (x, y, z),
        (w, depth, h),
        c,
        (-0.116, t, 0.12),
        n=14,
        m=8,
        warp=lambda v: v * (1 + 0.024 * sin(v.x * 7.431 + v.z * 13.44)),
        shade=lambda v: tint(c, "f3a55a", 0.058 * max(0, v.z - 0.134 * v.y)),
    )


def comb(d):
    """Sweep the forelock back into the part. A narrow strip of reflected
    light runs along each broad lock rather than each individual strand.
    """
    c = d.hair
    with at(scale=(d.part, 1, 1)):
        # Three unequal waves with a break over the temple.
        main = [
            (0.067, -0.035, 0.203),
            (0.049, -0.165, 0.217),
            (-0.054, -0.214, 0.124),
            (-0.187, -0.139, 0.12),
            (-0.207, -0.063, 0.024),
        ]
        branch = [
            (0.068, -0.04, 0.193),
            (0.141, -0.123, 0.176),
            (0.187, -0.121, 0.105),
            (0.213, -0.052, 0.038),
        ]
        lock(main, 0.091, c, 0.636, right=Z, n=14, steps=12, root=0.784, tip=0.071)
        lock(
            branch,
            0.086,
            tint(c, d.shine, 0.064),
            0.676,
            right=Z,
            n=13,
            steps=10,
            root=0.741,
            tip=0.126,
        )
        lock(
            [
                (0.045, -0.142, 0.14),
                (0.024, -0.219, 0.138),
                (-0.043, -0.202, 0.081),
                (-0.12, -0.183, 0.099),
            ],
            0.031,
            tint(c, d.shine, 0.039),
            0.791,
            right=Z,
            n=10,
            steps=9,
            root=0.361,
        )
        for s in sides:
            path = [
                (0.176 * s, -0.079, 0.096),
                (0.212 * s, -0.047, 0.048),
                (0.223 * s, -0.065, -0.001),
                (0.196 * s, -0.084, -0.065),
            ]
            lock(path, 0.024, c, 0.667, Y, n=9)
        tuft(-0.03, -0.024, 0.18, 0.171, 0.088, 0.149, c, 0.046)


def braid(d, s):
    c = d.hair
    with at(scale=(s, 1, 1)):
        path = [
            (0.152, 0.042, 0.065),
            (0.223, 0.096, -0.041),
            (0.213, -0.062, -0.132),
            (0.208, -0.145, -0.174),
            (0.202, -0.161, -0.218),
        ]
        lock(path, 0.066, c, 0.851, right=X, n=11, steps=11, root=0.667, tip=0.422)
        pts = bez(path, 10)
        for j, p in enumerate(pts[1:]):
            a = 0.061 - j * 0.002
            t = -1 if j % 2 else 1
            with at(p):
                tuft(
                    0.017 * t,
                    -0.006,
                    0,
                    a * 0.756,
                    a,
                    a * 0.782,
                    tint(c, d.shine, 0.038 * (j % 3)),
                    0.757 * t,
                )
        p = pts[-1]
        with at(p, (0.351, 0.128, 0)):
            cyl((0, 0, -0.012), 0.043, 0.031, MAIL_RED, n=15, b=0.004)
            for j in sides:
                lock(
                    [
                        (j * 0.011, 0, -0.019),
                        (j * 0.027, -0.011, -0.063),
                        (j * 0.048, -0.021, -0.091),
                    ],
                    0.032,
                    c,
                    0.892,
                    n=9,
                    root=0.643,
                )
            ell((0, -0.043, -0.009), 0.009, gilt, n=10)


def coiffure(d, hat):
    c = d.hair
    if (
        d.cut
        in (
            "side_tail",
            "bun",
            "quiff",
            "long",
            "bob",
            "page",
            "puffs",
            "twists",
            "curls",
            "spikes",
        )
        and not hat
    ):
        with part("Coiffure", (0, 0.014, 0.114)):
            if d.cut in ("side_tail", "bun", "quiff", "long", "bob", "page"):
                comb(d)
            if d.cut == "puffs":
                puffs(d)
            if d.cut == "spikes":
                windswept(d)
            if d.cut in ("curls", "twists"):
                soft_rolls(d)
            if d.cut == "side_tail":
                with at(scale=(d.part, 1, 1)):
                    band = (0.148, 0.133, 0.119)
                    with at(band, (0.299, 0.807, 0.374)):
                        cyl(O, 0.082, 0.053, weave("176d82"), n=20, b=0.009)
                        ring((0, 0, 0.012), 0.081, 0.0046, PARCHMENT, Z, n=22, k=6)
                    pts = [
                        band,
                        (0.296, 0.169, 0.27),
                        (0.434, 0.133, 0.143),
                        (0.357, 0.095, -0.119),
                    ]
                    lock(
                        pts,
                        0.114,
                        c,
                        0.838,
                        right=Y,
                        n=15,
                        steps=13,
                        root=0.517,
                        tip=0.172,
                    )
                    lock(
                        [
                            band,
                            (0.353, 0.163, 0.183),
                            (0.335, 0.038, 0.064),
                            (0.447, 0.085, -0.066),
                        ],
                        0.078,
                        tint(c, d.shine, 0.038),
                        0.783,
                        right=Y,
                        n=12,
                        steps=10,
                        root=0.38,
                    )
                    lock(
                        [
                            band,
                            (0.21, 0.147, 0.069),
                            (0.374, 0.081, -0.011),
                            (0.307, 0.091, -0.078),
                        ],
                        0.071,
                        c,
                        0.823,
                        right=Y,
                        n=10,
                        steps=9,
                        root=0.569,
                    )
            if d.cut == "bun":
                with at((-0.034, 0.129, 0.216), (-0.635, 0, 0.173)):
                    turned(
                        O,
                        [
                            (0.058, -0.07),
                            (0.082, -0.05),
                            (0.095, -0.025),
                            (0.106, 0.022),
                            (0.091, 0.063),
                            (0.043, 0.089),
                            (0.014, 0.074),
                        ],
                        c,
                        n=28,
                        warp=lambda a, r, z, i: orbit(
                            a, r * (1 + 0.066 * sin(7 * a + 21 * z)), z, 1.03
                        ),
                    )
                    ring((0, 0, -0.034), 0.089, 0.016, weave("1a706a"), Z, n=19, k=6)
                    for j in range(5):
                        with at(rot=(0, 0, 1.256 * j)):
                            lock(
                                [
                                    (0.093, -0.011, -0.019),
                                    (0.123, -0.021, 0.041),
                                    (0.069, 0.068, 0.099),
                                    (0.022, 0.011, 0.083),
                                ],
                                0.039,
                                tint(c, d.shine, 0.083 * (j % 2)),
                                right=Y,
                                n=9,
                                root=0.61,
                            )
                    stick(
                        (-0.127, -0.061, -0.021),
                        (0.114, 0.086, 0.082),
                        0.005,
                        gilt,
                        0.009,
                        n=8,
                    )
                    ell((0.114, 0.086, 0.082), 0.021, PARCHMENT, n=11)
    if hat and d.cut == "side_tail":
        with part("SideLocks", (0, 0.108, 0.0)), at(scale=(d.part, 1, 1)):
            root = (0.176, 0.103, -0.034)
            with at((0.186, 0.119, -0.031), (0.212, 1.106, 0.35)):
                cyl(O, 0.069, 0.046, weave("b73547"), n=16, b=0.005)
                ring(O, 0.066, 0.007, brass, Z, n=16, k=6)
            for j in range(3):
                end = (0.371 - 0.056 * j, 0.117 - 0.077 * j, -0.246 + 0.026 * j)
                path = [
                    root,
                    (0.312, 0.143 - 0.033 * j, -0.012),
                    (0.371 - 0.042 * j, 0.136 - 0.029 * j, -0.13),
                    (0.289 - 0.026 * j, 0.078 - 0.047 * j, -0.189),
                    end,
                ]
                lock(
                    path,
                    0.076,
                    tint(c, d.shine, j * 0.099),
                    0.853,
                    Y,
                    n=11,
                    steps=11,
                    root=0.509,
                    tip=0.064,
                )
    if hat and d.cut == "long" and source.model.info["wearing"][0] == "veil":
        with part("Coiffure", (0, 0.014, 0.114)):
            bridal_wave(d)
    if d.cut in ("page", "bob", "long"):
        with part("SideLocks", (0, 0.095, 0.024)):
            bob(d, hat)
    if d.cut == "twists":
        with part("SideLocks", (0, 0.018, 0.038)):
            twists(d)
    if d.cut == "braid":
        with part("SideLocks", (0, 0.039, 0.041)):
            for s in sides:
                braid(d, s)


def beard(d, f):
    c = d.hair
    with part("Whiskers", (0, -0.115, -0.105)):
        if d.facial in ("full", "round", "braided", "chin"):
            w = 0.198 * d.jaw
            length = 0.064 if d.facial == "full" else 0.048
            rows = []
            for h, rx, ry in [
                (-0.174, 0.081, 0.068),
                (-0.211, 0.103, 0.121),
                (-0.218, 0.142, 0.154),
                (-0.191, 0.174, 0.166),
                (-0.152, w, 0.178),
                (-0.112, w, 0.181),
                (-0.088, w - 0.008, 0.173),
                (-0.094, w - 0.03, 0.145),
            ]:
                if d.facial == "chin":
                    rx *= 0.56
                rows.append((h, rx, ry, -0.024))

            def contour(p, i, a):
                beard0 = max(0, -sin(a)) ** 10
                y = p.y - 0.011 * max(0, -sin(a))
                h = (
                    p.z * d.length
                    - 0.007 * cos(a * 9)
                    + max(0, (i - 3) / 4) * (0.079 * (1 - beard0) - 0.071 * beard0)
                )
                return (p.x, y, h)

            sections(
                rows,
                c,
                n=35,
                warp=contour,
                shade=lambda p, i, a: tint(c, d.shine, 0.051 * (1 + sin(8 * a))),
            )
            for j in (range(-2, 3) if d.facial == "chin" else range(-3, 4)):
                x = j * (0.035 if d.facial == "chin" else 0.042) * d.jaw
                y = -0.169 + 0.047 * (j / 3) ** 2
                h = -0.161 + 0.061 * (j / 3) ** 2
                lock(
                    [
                        (x, y, h + 0.03),
                        (x * 1.11, y - 0.021, h - 0.029),
                        (x * 0.831, y - 0.002, h - length - 0.009 * cos(3.2 * j)),
                    ],
                    0.042,
                    tint(c, d.shine, 0.041 * (j % 3)),
                    0.627,
                    right=X,
                    root=0.414,
                )
        if d.facial == "braided":
            # Keep the split plaits out over the collar when the head turns.
            for s in sides:
                with at(scale=(s, 1, 1)):
                    p = [
                        (0.066, -0.165, -0.174),
                        (0.085, -0.211, -0.211),
                        (0.09, -0.229, -0.243),
                        (0.067, -0.239, -0.306),
                    ]
                    lock(
                        p,
                        0.041,
                        tint(c, "855441", 0.26),
                        0.762,
                        X,
                        n=12,
                        steps=9,
                        root=0.633,
                        tip=0.452,
                    )
                    for j, v in enumerate(bez(p, 6)):
                        odd = 1 if j % 2 else -1
                        tuft(
                            v.x + 0.017 * odd,
                            v.y - 0.028,
                            v.z,
                            0.023 - j * 0.0006,
                            0.04 - j * 0.001,
                            0.021,
                            tint(c, "b0978b", 0.163 * (j % 3)),
                            0.843 * odd,
                        )
                    with at((0.068, -0.245, -0.319), (0.087, 0.213, 0)):
                        cyl(O, 0.04, 0.023, brass, b=0.003, n=12)
                        cyl((0, 0, -0.005), 0.041, 0.007, "923131", b=0.001, n=12)
                        lock(
                            [(0, 0, 0), (0, -0.012, -0.048), (0.045, -0.018, -0.077)],
                            0.04,
                            c,
                            0.871,
                            X,
                            n=10,
                            root=0.551,
                        )
        if d.facial != "chin":
            h = -0.086 * d.length
            for s in sides:
                with at((0, -0.016, 0), scale=(s, 1.04, 1)):
                    if d.facial == "handlebar":
                        path = [
                            (-0.003, -0.193, h),
                            (0.053, -0.239, h - 0.02),
                            (0.141, -0.209, h - 0.018),
                            (0.153, -0.144, h + 0.076),
                            (0.113, -0.134, h + 0.044),
                        ]
                    else:
                        path = [
                            (-0.005, -0.186, h),
                            (0.033, -0.223, h + 0.019),
                            (0.092, -0.193, h - 0.004),
                            (0.112, -0.155, h - 0.039),
                        ]
                    lock(
                        path,
                        0.019 if d.facial != "handlebar" else 0.031,
                        c,
                        0.733,
                        Z,
                        n=11,
                        steps=11,
                        root=0.617,
                        tip=0.079,
                    )


def tonsure(d, f):
    # Light at the temples, combed around each ear. The unbroken top
    # of the skull still accepts the same hat block.
    c = d.hair
    for s in sides:
        with at(scale=(s, 1, 1)):
            for j in range(4):
                p = [
                    (0.177, -0.087, 0.077 - j * 0.027),
                    (0.241, -0.052, 0.033 - j * 0.014),
                    (0.199, 0.096, 0.061 - 0.039 * j),
                    (0.062, 0.189, -0.009 - 0.034 * j),
                ]
                lock(
                    p,
                    0.037,
                    tint(c, "a48d86", 0.066 * j),
                    0.697,
                    Z,
                    n=10,
                    steps=10,
                    root=0.423,
                    tip=0.131,
                )
            lock(
                [
                    (0.168, -0.088, 0.074),
                    (0.213, -0.068, 0.064),
                    (0.197, -0.067, -0.061),
                ],
                0.029,
                c,
                0.515,
                Y,
                n=9,
            )
    for j in [-1, 0, 1]:
        brush(
            [
                (-0.167, 0.097, -0.035 + j * 0.032),
                (0, 0.244, -0.056 + j * 0.033),
                (0.169, 0.103, -0.032 + j * 0.032),
            ],
            0.048,
            tint(c, "867573", 0.093 * (j + 1)),
            k=12,
            n=10,
            tips=(0.652, 0.652),
        )


def puff(p, r, c, seed=0):
    # Scalloped outline with a few spiral curls turned out at the edge.
    with at(p, (0.103, 0.117, 0.527 * seed), scale=r):

        def wave(v):
            a = atan2(v.y, v.x)
            return v * (
                0.977
                + 0.109 * sin(6 * a + v.z * 3.4 + seed) * (0.98 - abs(v.z))
                + 0.037 * cos(10 * v.z + sin(3 * a))
            )

        oval_form(
            O,
            (1, 1, 1.03),
            c,
            n=26,
            m=14,
            warp=wave,
            shade=lambda v: tint(c, "e38754", max(0, 0.086 * v.z)),
        )
        for i in range(6):
            a = i * T / 6 + 0.151 * seed
            z = 0.368 * cos(5 * a + seed)
            with at((0.809 * cos(a), 0.808 * sin(a), z), (0.21, 0.42, a)):
                ell(
                    (0, 0, 0),
                    (0.367, 0.417, 0.429),
                    tint(c, "955440", 0.071 * (i % 3)),
                    n=10,
                    m=7,
                )
                if i in (1, 4):
                    lock(
                        [
                            (0.071, 0, 0.178),
                            (0.519, 0.261, 0.291),
                            (0.535, -0.264, 0.004),
                            (0.31, -0.046, -0.096),
                        ],
                        0.114,
                        tint(c, "dd8755", 0.166),
                        0.673,
                        n=8,
                        root=0.793,
                    )


def puffs(d):
    c = d.hair
    for s in sides:
        with at(scale=(s, 1, 1)):
            with at((0.184, 0.04, 0.144), (0.062, 1.121, 0.19)):
                ring(O, 0.069, 0.022, weave("e64a47"), Z, n=16, k=6)
                cyl(O, 0.072, 0.055, weave("d1434a"), n=15, b=0.01)
            puff((0.276, 0.073, 0.179 + 0.017 * s), 0.139, c, s + 1)
    for j in range(5):
        x = (j - 2) * 0.079
        y = -0.161 + 0.016 * (j - 2) ** 2
        z = 0.176 - 0.011 * (j - 2) ** 2
        with at((x, y, z), (0.356, -x * 4, x * 4)):
            lock(
                [
                    (0.022, 0.064, 0.053),
                    (-0.039, -0.078, 0.018),
                    (0.022, -0.082, -0.062),
                    (0.051, -0.039, -0.069),
                ],
                0.062,
                tint(c, d.shine, 0.04 * (j % 2)),
                0.847,
                Y,
                n=10,
                root=0.848,
                tip=0.141,
            )
    tuft(0.0, -0.051, 0.188, 0.171, 0.094, 0.16, c, 0.015)


def windswept(d):
    # Four banks of swept tips in the wake of the race car.
    c = d.hair
    with at(scale=(d.part, 1, 1)):
        for row in range(3):
            for j in range(-2, 3):
                a = j / 2
                x = 0.154 * a
                y = -0.124 + 0.108 * row + 0.054 * a * a
                z = 0.132 + 0.04 * row - 0.03 * row * row - 0.048 * a * a
                p = (x, y, z)
                peak = (
                    x * 1.6 + 0.044,
                    0.213 + 0.087 * row - 0.081 * a * a,
                    0.398 - 0.061 * row - 0.136 * a * a + 0.047 * sin(j * 2.605 + row),
                )
                path = [
                    p,
                    (x * 0.971 - 0.042, y - 0.017, z + 0.116),
                    (peak[0] * 0.935, peak[1] - 0.191, peak[2] - 0.023),
                    peak,
                ]
                lock(
                    path,
                    0.079 * (1 - 0.178 * a * a),
                    tint(c, d.shine, 0.039 * ((j + row) % 3)),
                    0.833,
                    right=X,
                    n=11,
                    steps=9,
                    root=0.671,
                    tip=0.041,
                )
        for s in sides:
            lock(
                [
                    (0.154 * s, 0.016, 0.009),
                    (0.241 * s, 0.047, 0.079),
                    (0.213 * s, 0.231, 0.116),
                ],
                0.076,
                c,
                0.704,
                Z,
                n=10,
                root=0.559,
            )


def bob(d, hat):
    # The cheek is open. The back bells out under the brim then curls
    # in again. Upper layer slotted around the shearling ear cups.
    c = d.hair
    long = d.cut == "long"
    high = d.cut == "page"
    for j in range(-7, 8):
        t = j / 7
        a = P / 2 - 1.998 * t
        x = sin(1.998 * t)
        y = cos(1.998 * t)
        length = (
            0.211 + 0.026 * cos(7.4 * t + 0.622 * d.part) + 0.077 * long - 0.067 * high
        )
        side = 0.03 * abs(t) ** 4
        w = 0.184 - side
        x0 = 0.211 * x
        if long:
            w *= 0.868
            if abs(t) > 0.841:
                length += 0.064
                y -= 0.145
        p = [
            (0.154 * x, 0.114 * y, 0.061),
            (0.234 * x, 0.194 * y, 0.047),
            (0.26 * x, 0.226 * y, -0.12),
            (0.224 * x, 0.217 * y, -length),
            (0.19 * x, w * y, -length + 0.019 * cos(24 * t)),
        ]
        tang = (cos(1.998 * t), -sin(1.998 * t), 0.0)
        lock(
            p,
            0.065,
            tint(c, d.shine, 0.042 * (j % 3)),
            0.72,
            tang,
            n=10,
            steps=9,
            root=0.318,
            tip=0.317,
        )
    if long:
        for s in sides:
            with at(scale=(s, 1, 1)):
                path = [
                    (0.162, -0.079, 0.073),
                    (0.24, -0.141, -0.036),
                    (0.16, -0.207, -0.176),
                    (0.126, -0.19, -0.277),
                    (0.214, -0.172, -0.319),
                ]
                lock(
                    path,
                    0.049,
                    tint(c, d.shine, 0.131),
                    0.724,
                    X,
                    n=11,
                    steps=11,
                    root=0.321,
                    tip=0.078,
                )


def soft_rolls(d):
    c = d.hair
    twist0 = d.cut == "twists"
    tuft(0, -0.006, 0.158, 0.197, 0.122, 0.185, c, 0)
    # Two off-centre ridges rolled across the crown.
    for i in range(11):
        a = T * i / 11 + 0.348
        radius = 0.164 + 0.026 * sin(6 * a)
        height = 0.118 + 0.032 * sin(4 * a) + 0.013 * cos(3 * a)
        if sin(a) < -0.3:
            height += 0.052
        pts = []
        for j in range(6):
            v = j / 5
            th = a + v * 0.583 * d.part
            w = radius * (0.519 + v * 0.862)
            pts.append(
                (
                    w * cos(th),
                    w * 0.97 * sin(th),
                    height + 0.071 + 0.022 * sin(v * P) - 0.101 * (v**2),
                )
            )
        lock(
            pts,
            0.082,
            tint(c, d.shine, 0.035 * ((i * 13) % 3)),
            0.952,
            Z,
            n=12,
            steps=10,
            root=0.854,
            tip=0.096,
        )
    for j in range(5):
        a = T * j / 5 + 0.318
        x = 0.096 * cos(a)
        y = 0.086 * sin(a)
        tuft(
            x,
            y,
            0.226 + 0.014 * sin(3 * a),
            0.091,
            0.071,
            0.094,
            tint(c, d.shine, 0.053 * (j % 3)),
            a,
        )
    for j in range(-2, 3):
        y = -0.173 + 0.014 * j * j
        a = 0.25 * j
        with at(
            (0.077 * j, y, 0.15 - 0.003 * j * j + 0.008 * cos(2 * j)),
            (-0.2, 0.117 * j, a),
        ):
            lock(
                [
                    (0.034, 0.04, 0.064),
                    (-0.03, -0.031, 0.044),
                    (-0.042, -0.107, -0.038),
                    (0.01, -0.044, -0.06),
                    (0.023, -0.022, -0.018),
                ],
                0.053 if not twist0 else 0.043,
                tint(c, d.shine, 0.034 * (j % 2)),
                0.81,
                Y,
                n=10,
                steps=10,
                root=0.66,
                tip=0.164,
            )


def twists(d):
    c = d.hair
    for s in sides:
        with at(scale=(s, 1, 1)):
            for j in range(4):
                a = 0.632 * j - 0.184
                x = 0.203 * cos(a)
                y = 0.172 * sin(a)
                z = -0.211 + 0.085 * a + 0.038 * sin(a * 7.43)
                path = [
                    (0.88 * x, 0.89 * y, 0.079),
                    (1.33 * x, 1.228 * y, -0.01),
                    (1.28 * x, 1.109 * y - 0.022, z + 0.064),
                    (1.095 * x, 0.966 * y - 0.066, z),
                ]
                t = (0.012, 0.036, 0.867)
                lock(path, 0.044, c, 0.92, X, n=11, steps=9, root=0.837, tip=0.477)
                pts = bez(path, 24)
                for strand in range(2):
                    line = []
                    for k, p in enumerate(pts):
                        angle = k * 0.729 + P * strand
                        r = 0.023 + 0.006 * sin(0.127 * k)
                        line.append(p + V((r * cos(angle), r * sin(angle), 0.0)))
                    tube(line, 0.014, tint(c, d.shine, 0.064 + strand * 0.034), n=6)
                ell(pts[-1], 0.031, c, n=9)
                if j == 0 or j == 2:
                    with at(pts[-2], (0.198, -0.143, 0)):
                        cyl(O, 0.042, 0.036, brass, n=13, b=0.005)
                        cyl(O, 0.043, 0.012, TRIM_BEAD, n=12, b=0.002)


TRIM_BEAD = "1c858f"


def bridal_wave(d):
    # Side part under the wedding circlet and a twisted knot behind.
    c = d.hair
    with at((0, 0.069, 0.219), (-0.251, 0.084, 0.641)):
        oval_form(
            O,
            (0.118, 0.129, 0.106),
            c,
            n=18,
            warp=lambda v: v * (1 + 0.042 * cos(5 * atan2(v.x, v.y) + 4 * v.z)),
        )
        for j in range(5):
            with at(rot=(0.0, 0.0, T * j / 5)):
                lock(
                    [
                        (0.098, 0, -0.038),
                        (0.151, 0.008, 0.041),
                        (0.037, 0.099, 0.113),
                        (-0.035, 0.046, 0.079),
                    ],
                    0.049,
                    tint(c, "e98543", 0.095),
                    right=Y,
                    n=10,
                    steps=9,
                    root=0.715,
                    tip=0.171,
                )
    for j in range(4):
        x = 0.064 - j * 0.034
        p = [
            (x, 0.026, 0.221),
            (x + 0.017, -0.081, 0.259),
            (x - 0.093, -0.157, 0.213),
            (-0.199, -0.083, 0.114),
        ]
        lock(
            p,
            0.054,
            tint(c, "ff975b", 0.128 * (j % 2)),
            right=Z,
            n=10,
            steps=11,
            root=0.871,
        )
    for j in range(2):
        lock(
            [
                (0.101 - j * 0.024, 0.008, 0.201),
                (0.17, -0.094, 0.213),
                (0.187, -0.044, 0.127),
            ],
            0.067,
            tint(c, "ffbd68", 0.067 * j),
            right=Z,
            n=11,
            steps=9,
            root=0.67,
        )
    lock(
        [
            (0.102, -0.159, 0.104),
            (0.014, -0.201, 0.067),
            (-0.055, -0.179, 0.113),
            (-0.183, -0.129, 0.063),
        ],
        0.029,
        tint(c, "fa9447", 0.078),
        right=Z,
        n=10,
        steps=10,
        root=0.481,
    )


def oval_mask(d):
    # One-piece mirrored lens, dipping slightly to clear the bridge.
    path = [
        (-0.174, -0.093, 0.0),
        (-0.178, -0.136, 0.0),
        (-0.163, -0.177, 0.0),
        (-0.099, -0.212, 0.0),
        (-0.047, -0.225, 0.0),
        (-0.032, -0.227, 0.018),
        (0.0, -0.231, 0.031),
    ]
    full = path + [(-x, y, z) for x, y, z in path[-2::-1]]
    for r, c, w, h, nose in [
        (0, "2b2542", 0.024, 0.072, 0.038),
        (0.02, "df6476", 0.013, 0.069, 0.033),
        (0.03, "J274660", 0.009, 0.057, 0.032),
    ]:
        span = []
        for x, y, z in full:
            hi = (0.91 + 0.083 * cos(x * 12)) * h
            low = -hi + z * (nose / 0.031)
            span.append(
                [
                    (x, y - r - w, low + 0.012),
                    (x, y - r - w, hi - 0.011),
                    (x, y - r - w * 0.72, hi),
                    (x, y - r, hi),
                    (x, y - r + w, hi - 0.01),
                    (x, y - r + w, low + 0.01),
                    (x, y - r, low),
                    (x, y - r - w * 0.64, low),
                ]
            )
        skin(span, c)
    for s in sides:
        for x in [0.081, 0.107]:
            beam(
                (s * (x - 0.023), -0.266 + (x - 0.093) * 0.3, 0.041),
                (s * (x + 0.009), -0.25 + (x - 0.092) * 0.6, -0.032),
                0.008,
                "a3e4e4",
                0.002,
            )
        box((s * 0.178, -0.1, 0.006), (0.032, 0.102, 0.061), "5c455c", 0.011)
        box((s * 0.187, -0.112, 0.006), (0.023, 0.068, 0.009), "ffbd42", 0.003)
