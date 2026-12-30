"""Traffic tyres, carriage bodies and lights in metres. All vehicles face -Y.

The radius in 'roll' is the distance from the axle to the contact patch.
Steering and wheel spin use separate, concentric nodes. Do not put the
steering pivots on the centreline, as that would rotate the entire axle.
"""

from pelt import *
from pelt import bounds_body as _bounds_body
from screenprint import plate, print_face, illustrated, round_rect
from faces11 import FACES

CHROME = "Hccd7da"
NICKEL = "Ma6b5be"
BEAD = "Mfff4db"
SEAL = "R242738"
WALL = "R3a3640"
TREAD = "R2d2a34"
SUN = "ffb544"
WHEAT = "fff1cf"
BINNACLE = "273347"
MIRROR = "J97c9d4"
LOW = "163b53"
HIGH = "538995"
TINT = "G75b2cb"
AMBER = "Jf38a22"
BRAKE = "Jbb2336"
LASER = "Jf5e1a0"


def bounds_body(p, d, kind="box", key="Hull"):
    """Record the rest transform of a box, including tilted equipment."""
    axes0 = [source.model.linear @ V(axis) for axis in (X, Z, F)]
    _bounds_body(
        p,
        (d[0] * axes0[0].length, d[1] * axes0[2].length, d[2] * axes0[1].length),
        kind,
        key,
    )
    basis = []
    for axis in axes0:
        x, y, z = axis.normalized()
        basis.append(V((x, z, -y)))
    if basis[0].cross(basis[1]).dot(basis[2]) < 0:
        basis[0] = -basis[0]
    if any(abs(v[i]) < 0.999999 for i, v in enumerate(basis)):
        source.model.info["bodies"][-1]["basis_columns"] = [
            [round(e, 7) for e in v] for v in basis
        ]


def glass_color(v, t):
    # Cool sky line above the reflected shoulder of the road.
    u = min(1, max(0, 0.12 + 0.23 * v + 0.71 * t))
    k = 0.127 if t < 0.21 else 0
    return tint(LOW, HIGH, u - k)


def pose_set(g, ids):
    if ids:
        table = source.model.info.setdefault("traffic", {})
        table.setdefault(g, []).extend(ids)


def revolver(key, p, axis="x", radius=None, turn=None):
    """Articulate one corner with a concentric steering knuckle."""

    @contextmanager
    def pivot():
        with part(key, p):
            motion(key, axis)
            yield

    @contextmanager
    def assembly():
        if radius is not None:
            source.model.info.setdefault("roll", {})[key] = round(radius, 6)
        if turn:
            name = key.replace("Wheel", "Knuckle")
            if key == name:
                name = "Knuckle" + key
            with limb(name, p, "y", [-turn, turn]):
                pose_set("steer", [name])
                with pivot():
                    yield
        else:
            with pivot():
                yield

    return assembly()


def radial(rad, width, rimcol, kind="road", line=CHROME):
    """Pressed rim variants share one shouldered sidewall.
    The axle terminates inside the recessed rear of the hub.
    """
    offroad = kind in ("lug", "mud", "trail")
    sport = kind in ("race", "sport")
    classic = kind in ("white", "wire", "cap")
    heavy = kind in ("heavy", "deep", "work", "lug", "mud")
    d = 0.576 if heavy else 0.645 if sport else 0.562
    n = 24
    crown = 0.914 if offroad else 1
    with at(scale=(width, rad, rad)):
        profile = [
            (d - 0.018, -0.4),
            (0.778, -0.499),
            (0.903 * crown, -0.469),
            (0.982 * crown, -0.308),
            (crown, -0.159),
            (crown, 0.152),
            (0.98 * crown, 0.336),
            (0.908 * crown, 0.467),
            (0.782, 0.505),
            (0.624, 0.484),
            (d - 0.015, 0.408),
        ]
        if offroad:
            profile[1] = (0.734, -0.472)
            for t in sides:
                for j in range(14 if kind != "trail" else 17):
                    count = 14 if kind != "trail" else 17
                    # Fit the outer lug corner to the tyre’s rolling circle.
                    d1 = 0.222 if kind != "trail" else 0.174
                    dy = 0.5 * (0.577 * sin(0.431) + d1 * cos(0.431))
                    a = P + T * (j + (0.5 if t < 0 else 0)) / count + asin(dy)
                    with at(rot=(a, 0, 0)):
                        box(
                            (t * 0.219, 0, sqrt(1 - dy * dy) - 0.061),
                            (0.577, d1, 0.122),
                            WALL,
                            0,
                            rot=(0, 0, 0.431 * t),
                        )
        else:
            # Cut a single circumferential water channel in the tread.
            profile[5:5] = [(1, -0.069), (0.968, -0.047), (0.968, 0.043), (1, 0.06)]
        lathe(O, profile, TREAD, n, X, False, True)
        if classic:
            lathe(
                O,
                [
                    (d - 0.015, 0.471),
                    (0.726, 0.511),
                    (0.807, 0.507),
                    (0.828, 0.495),
                    (0.786, 0.467),
                    (d + 0.004, 0.432),
                ],
                "Rfff3dc",
                n,
                X,
                False,
                True,
            )
        elif sport:
            lathe(
                O,
                [(d, 0.438), (0.666, 0.498), (0.691, 0.501), (0.699, 0.463)],
                line,
                n,
                X,
                False,
                True,
            )
        else:
            lathe(
                O,
                [(d, 0.421), (0.726, 0.511), (0.779, 0.514), (0.805, 0.483)],
                "R433e48",
                n,
                X,
                False,
                True,
            )
        depth = 0.29 if heavy and kind != "work" else 0.359
        lathe(
            O,
            [
                (d, -0.391),
                (d, 0.419),
                (d + 0.013, 0.468),
                (d - 0.029, 0.499),
                (d - 0.082, 0.462),
                (d - 0.116, depth),
                (0.337, depth - 0.029),
                (0.146, depth + 0.014),
            ],
            rimcol,
            n,
            X,
        )
        if sport:
            cyl((0.386, 0, 0), d - 0.128, 0.065, iron, X, 0, n=18)
            for j in range(5):
                with at(rot=(T * j / 5, 0, 0)):
                    outline = [
                        (-0.06, 0.104),
                        (-0.052, 0.337),
                        (-0.071, 0.521),
                        (0.105, 0.521),
                        (0.061, 0.339),
                        (0.071, 0.115),
                    ]
                    with at((0.427, 0, 0), SIDE):
                        poly(outline, 0, 0.081, CHROME)
        elif kind == "wire":
            cyl((0.386, 0, 0), d - 0.127, 0.061, iron, X, 0, n=18)
            for j in range(13):
                with at(rot=(T * j / 13, 0, 0)):
                    stick((0.456, 0.0, 0.178), (0.41, 0.161, 0.473), 0.014, NICKEL, n=5)
                    stick((0.483, 0, 0.156), (0.434, -0.193, 0.46), 0.013, CHROME, n=5)
        elif kind not in ("cap", "white"):
            for j in range(6):
                with at(rot=(T * j / 6, 0, 0)):
                    ell(
                        (depth + 0.012, 0, d - 0.183),
                        (0.025, 0.077, 0.043),
                        SEAL,
                        n=7,
                        m=4,
                    )
        if classic:
            d0 = 0.379 if kind == "cap" else 0.31 if kind == "white" else 0.231
            lathe(
                O,
                [
                    (d0, 0.31),
                    (d0, 0.462),
                    (d0 * 0.887, 0.543),
                    (d0 * 0.544, 0.591),
                    (d0 * 0.172, 0.607),
                ],
                CHROME,
                16,
                X,
            )
            cyl((0.607, 0, 0), 0.08, 0.026, brass, X, b=0, n=9)
        else:
            cyl(
                (depth + 0.043, 0, 0),
                0.27 if heavy else 0.226,
                0.186,
                rimcol,
                X,
                b=0.038,
                n=14,
            )
            cyl(
                (depth + 0.156, 0, 0),
                0.11 if heavy else 0.088,
                0.075,
                iron if not heavy else NICKEL,
                X,
                b=0.014,
                n=10,
            )
            for a, b in circle(6 if heavy else 4):
                t = 0.198 if heavy else 0.158
                cyl((depth + 0.161, a * t, b * t), 0.036, 0.063, CHROME, X, b=0, n=6)


def yaw_clearance(r, w):
    # Swept sidewall envelope at lock. Body rails and sill panels
    # stay outside it even for tyres inflated for farm tracks.
    return w * 0.541 + r * 0.386 + 0.014


def axle(
    label,
    track,
    y,
    r,
    w,
    c,
    kind="road",
    steer=False,
    names=None,
    line=CHROME,
    tie=True,
):
    shoulder = track * 0.5
    if tie:
        gap = w * 0.47 + 0.029 + r * 0.038
        cyl((0, y, r), min(0.063, r * 0.118), track - 2 * gap, iron, X, b=0.006, n=10)
        for s in sides:
            x = (shoulder - w * 0.616 - 0.076 - 0.246 * r) * s
            cyl((x, y, r), r * 0.331, w * 0.212, gun, X, b=0.012, n=12)
            beam(
                (x, y - r * 0.564, r * 1.286),
                (x, y + r * 0.564, r * 1.286),
                (0.081, 0.077),
                iron,
                0.009,
            )
    for index, s in enumerate(sides):
        tag = ("L" if s < 0 else "R") + str(label)
        key = names[index] if names else "Wheel_" + tag
        p = (s * shoulder, y, r)
        with revolver(key, p, "x", r, 20 if steer else None), at(p, scale=(s, 1, 1)):
            radial(r, w, c, kind, line)


def wheels(w, a, b, centers, r, tire_w, paint, kind="road", edge=CHROME, steer=True):
    track = w - tire_w * 0.95
    rail = track * 0.5 - yaw_clearance(r, tire_w)
    middle = 0.5 * (a + b)
    box((0, middle, r + 0.014), (2 * rail, b - a - 0.293, 0.22), iron, 0.055)
    for s in sides:
        box(
            (s * (rail - 0.074), middle, r - 0.069),
            (0.116, b - a - 0.376, 0.103),
            SEAL,
            0.015,
        )
    top = 2 * r + 0.096
    for j, y in enumerate(centers):
        axle(j + 1, track, y, r, tire_w, paint, kind, steer and j == 0, line=edge)
        cyl((0, y, r), 0.146 * r, 2 * rail + 0.008, gun, X, b=0, n=10)
        # A dark inner wheel well closes the sightline across the chassis.
        for s in sides:
            box(
                (s * (rail - 0.028), y, r * 1.37),
                (0.048, 2 * r + 0.243, r * 1.599),
                SEAL,
                0.019,
            )
    note(wheel_radius=r, axles=len(centers), ground=0)
    if len(centers) > 1:
        note(wheelbase=round(centers[-1] - centers[0], 5), track=round(track, 5))


def arch_cut(ys, r, base, extra=0.055):
    """Contour the bottom edge of a monocoque up and around each tyre."""
    rows = []
    rad = r + extra
    for y in ys:
        rows.append((y - rad - 0.042, base))
        rows.append((y - rad - 0.012, base + 0.018))
        for j in range(15):
            x = -cos(P * j / 14)
            rows.append((y + x * rad, r + sin(P * j / 14) * rad))
        rows.append((y + rad + 0.012, base + 0.018))
        rows.append((y + rad + 0.042, base))
    return rows


def arch_band(x, y, z, r, c, thin=0.031, more=0.029, back=SEAL, deep=0.045):
    """Rolled edge and a sliver of lining on the wheel opening."""
    rows = []
    for j in range(17):
        a = -0.16 + j * (P + 0.32) / 16
        dy, dz = cos(a), sin(a)
        rows.append(
            [
                (x + d, y + (r + b) * dy, z + (r + b) * dz)
                for d, b in [
                    (-deep, 0.0),
                    (-deep, thin),
                    (0.0, thin + 0.008),
                    (more * 0.794, thin),
                    (more, thin * 0.507),
                    (more * 0.863, 0.002),
                    (0.006, -0.006),
                ]
            ]
        )
    skin([k[::-1] for k in rows], c)
    if back:
        tube([(q[5][0] - 0.006, q[5][1], q[5][2]) for q in rows], 0.009, back, n=6)


def taillight(p, c=BRAKE, shape=0, w=0.245, h=0.137):
    """Viewed from the rear, in a local frame where +X points outboard."""
    with at(p, (0, 0, P)):
        if shape == 1:
            disk(O, h * 0.65, 0.106, CHROME, b=0.014, n=15)
            disk((0, -0.046, 0), h * 0.56, 0.073, c, b=0.014, n=15)
            disk((0, -0.08, 0), h * 0.269, 0.012, "Je8422a", n=13)
        else:
            flat_panel(O, w + 0.033, h + 0.036, 0.118, 0.044, iron, n=3)
            flat_panel((0, -0.053, 0), w + 0.013, h + 0.02, 0.042, 0.037, BEAD, n=3)
            flat_panel((0, -0.076, 0.021), w, 0.63 * h, 0.042, 0.028, c, n=3)
            flat_panel(
                (0, -0.075, -0.318 * h), w * 0.936, h * 0.286, 0.042, 0.015, AMBER, n=2
            )


def spot(p, r=0.129, body=CHROME, col="fff1ad", lit=True):
    with at(p, axes(F), r):
        turned(
            O,
            [
                (0.872, -0.526),
                (1, -0.253),
                (1.034, 0.03),
                (0.992, 0.21),
                (0.857, 0.264),
                (0.801, 0.216),
            ],
            body,
            n=18,
        )
        turned(
            O,
            [
                (0.86, 0.211),
                (0.852, 0.284),
                (0.666, 0.427),
                (0.345, 0.508),
                (0.121, 0.515),
            ],
            ("L" if lit else "J") + col,
            n=18,
            shade=lambda a, r, z, i: tint(
                col, "da863f", 0.276 * (1 - z) - 0.311 * r * sin(a)
            ),
        )
        ell((-0.242, 0.392, 0.436), (0.271, 0.128, 0.083), white, n=9, m=4)


def beacon(p, col="Xdf3528", r=0.12):
    with at(p, scale=r):
        turned(
            O,
            [
                (0.93, -0.179),
                (1.081, -0.071),
                (1.107, 0.22),
                (1.007, 0.31),
                (0.762, 0.334),
            ],
            iron,
            n=15,
        )
        turned(
            O,
            [
                (0.925, 0.23),
                (0.889, 1.083),
                (0.781, 1.299),
                (0.514, 1.37),
                (0.131, 1.384),
            ],
            col,
            n=15,
        )
        cyl((0, 0, 0.484), 0.931, 0.1, CHROME, b=0, n=16)
        cyl((0, 0, 0.876), 0.914, 0.067, mix(col, "fffbdc", 0.451), b=0, n=16)


def numberboard(p, ident, c=BINNACLE, rot=None, w=0.453, h=0.159):
    with at(p, rot or (0, 0, P)):
        flat_panel(O, w, h, 0.041, 0.022, c, n=2)
        flat_panel((0, -0.022, 0), w - 0.024, h - 0.018, 0.012, 0.016, WHEAT, n=2)
        digits((0.031, -0.032, 0), str(ident), h * 0.582, c)
        disk((-0.143, -0.031, 0), 0.039, 0.019, "256a7d", n=10, b=0.002)
        for s in sides:
            disk((s * (w * 0.5 - 0.033), -0.033, 0), 0.009, 0.009, iron, n=6, b=0)


def stalk(p, c, scale=1, tall=False):
    with at(p, scale=scale):
        if not tall:
            beam((-0.079, 0.014, -0.033), (0.101, -0.037, 0.057), 0.047, iron, 0.009)
            with at((0.157, -0.057, 0.067), (-0.075, -0.076, 0.186)):
                press(
                    O,
                    [
                        (-0.064, 0.166, 0.097, 0.042),
                        (-0.018, 0.247, 0.141, 0.069),
                        (0.034, 0.248, 0.144, 0.069),
                        (0.061, 0.217, 0.123, 0.059),
                    ],
                    c,
                    (-P / 2, 0, 0),
                    n=3,
                )
                flat_panel((0, 0.061, 0), 0.198, 0.106, 0.016, 0.048, CHROME, Y, n=3)
                flat_panel(
                    (0, 0.071, 0.004), 0.172, 0.091, 0.008, 0.042, MIRROR, Y, n=3
                )
        else:
            tube(
                [
                    (-0.072, -0.01, -0.112),
                    (0.05, -0.119, -0.124),
                    (0.153, -0.231, -0.127),
                    (0.231, -0.231, -0.023),
                    (0.231, -0.23, 0.25),
                ],
                0.028,
                iron,
                n=7,
            )
            with at((0.225, -0.212, 0.19), rot=(0, 0, 0.228)):
                press(
                    O,
                    [
                        (-0.053, 0.127, 0.338, 0.06),
                        (-0.031, 0.197, 0.419, 0.074),
                        (0.014, 0.196, 0.428, 0.078),
                        (0.04, 0.19, 0.4, 0.079),
                    ],
                    c,
                    (-P / 2, 0, 0),
                    n=3,
                )
                flat_panel((0, 0.042, 0), 0.156, 0.371, 0.019, 0.072, MIRROR, Y, n=3)


def pair_lights(x, front, z, r=0.141, style=0, c=CHROME):
    for s in sides:
        tag = "L" if s < 0 else "R"
        with at((s * x, front, z), scale=(s, 1, 1)):
            if style == 1:
                flat_panel(O, r * 2.83, r * 1.63, 0.134, r * 0.347, SEAL, n=3)
                flat_panel((0, -0.06, 0), r * 2.67, r * 1.431, 0.061, r * 0.269, c, n=3)
                flat_panel(
                    (-0.137 * r, -0.093, 0),
                    r * 2.137,
                    r * 1.14,
                    0.047,
                    r * 0.193,
                    "Lffe79e",
                    n=3,
                )
                flat_panel(
                    (r * 1.076, -0.082, 0),
                    r * 0.259,
                    r * 1.179,
                    0.052,
                    r * 0.096,
                    AMBER,
                    n=2,
                )
            elif style == 2:
                for k in sides:
                    spot((k * r * 1.017, 0, 0), r, c)
            else:
                spot(O, r, c)
            socket("Headlight_" + tag, (0, -0.153, 0))


def garnish_grille(p, w, h, edge=CHROME, kind=0, n=5):
    with at(p):
        flat_panel(O, w, h, 0.141, min(h * 0.418, 0.083), edge, n=3)
        flat_panel(
            (0, -0.066, 0),
            w - 0.043,
            h - 0.049,
            0.036,
            min(h * 0.371, 0.062),
            SEAL,
            n=3,
        )
        if kind == 1:
            for x in row(n, (w - 0.081) / n):
                box((x, -0.091, 0), (0.023, 0.018, h - 0.076), edge, 0.004)
        else:
            for j, z in enumerate(row(n, (h - 0.064) / n)):
                box(
                    (0, -0.091, z),
                    (w - 0.087 - 0.009 * (j - n * 0.5) ** 2, 0.022, 0.019),
                    edge,
                    0.004,
                )


def wear_face(v, front, z, waist, tip):
    """Lamps, grille and trim from the FACES table; False if there is none."""
    face = FACES.get(v.id)
    if not face:
        return False
    x = v.x
    source.model.face = dict(
        face.shape,
        end=v.end,
        front=v.a,
        axle=v.axles[0] - v.r - 0.07,
        waist=waist,
        top=tip,
        deck=v.deck,
        full=v.id >= 1170,
    )
    snout = face.shape.get("snout", 0)
    if snout > 0.15:
        bounds_body(
            (0, v.a - snout * 0.5, (v.deck + waist) * 0.5),
            (v.width * 0.8, snout, waist - v.deck),
        )
    # Fittings stay on the nose, clear of the step below the windscreen.
    brim = waist - 0.08
    h = min(z + face.raise_, brim - face.r * 1.24)
    dark = tone(v.color, 0.62)
    if face.extra == "single":
        spot((0, front - 0.03, h), face.r, CHROME)
        for s in sides:
            spot((s * x * 0.72, front, h - 0.16), 0.085, CHROME)
            socket("Headlight_" + ("L" if s < 0 else "R"), (s * x * 0.72, front - 0.153, h - 0.16))
    else:
        pair_lights(x * face.spread, front, h, face.r, face.lamp, CHROME)
    w, tall, kind, n = face.grille
    lip = 0.76 if face.extra == "lips" else 0.5
    floor = v.deck - 0.02 if v.id >= 1170 else v.sill + 0.33
    tall = min(tall, (brim - floor) / (2 * lip))
    middle = max(floor + tall * lip, min(z - 0.08, brim - tall * lip))
    if face.extra == "single":
        middle = floor + tall * 0.5
    garnish_grille((0, front + 0.016, middle), v.width * w, tall, v.edge if v.id >= 1170 else CHROME, kind, n)
    if face.extra == "lips":
        ring_path = [
            (v.width * w * 0.62 * cos(a), front - 0.05, middle + tall * 0.74 * sin(a))
            for a in (T * j / 24 for j in range(24))
        ]
        tube(ring_path, 0.026, v.top, n=8, loop=True)
    if face.extra in ("lashes", "visor") and face.lamp == 0:
        # A painted lid over each lamp gives it a look of its own.
        for s in sides:
            with at((s * x * face.spread, front - 0.035, h)):
                arc(O, face.r * 1.16, 0.034, dark, 0.25, P - 0.5, F, n=14, k=7)
    if face.extra == "vee":
        for s in sides:
            tube(
                [
                    (0, front - 0.034, middle - tall * 0.72),
                    (s * x * 0.34, front - 0.034, waist - 0.2),
                    (s * x * 0.93, front + 0.02, waist - 0.09),
                ],
                0.024,
                CHROME,
                n=8,
            )
    if face.extra == "visor":
        with at((0, front + 0.1, tip - 0.1), rot=(0.42, 0, 0)):
            box((0, -0.08, 0), (v.width * 0.9, 0.36, 0.045), dark, 0.02)
    if face.extra == "stacks":
        for s in sides:
            at_x = s * (x - 0.03)
            cyl((at_x, v.end + 0.07, (v.deck + tip) * 0.5 + 0.2), 0.062, tip - v.deck + 0.3, CHROME, n=14)
            cyl((at_x, v.end + 0.07, v.deck + 0.62), 0.088, 0.7, NICKEL, n=14)
    return True
