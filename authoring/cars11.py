"""Individual body panels for Riverton's family cars and fleet saloons."""

from wheels11 import *
from faces11 import CARS
from dataclasses import dataclass


@dataclass
class Car:
    ident: int
    width: float
    nose: float
    tail: float
    front: float
    back: float
    r: float
    w: float
    sill: float
    rise: float
    c: str
    roof: str
    accent: str
    rim: str
    tire: str
    windshield: float
    rear: float
    rake: float
    drop: float
    corner: float = 0.226
    arch: float = 0.139
    rounding: float = 0.074
    camber: float = 0.119
    overhang: float = 0.126
    taper: float = 0.134
    doors: tuple = (0.53,)

    def __post_init__(self):
        self.half = self.width * 0.5
        self.axes = [self.front, self.back]
        self.low = self.r * 0.741
        self.m = 0.5 * (self.windshield + self.rear)
        self.top = self.sill + self.rise


def skins11(car):
    """The floor and shoulder are continuous. The wing openings are cut
    directly into that surface before applying the bright wheel trim.
    """
    c = car.c
    x = car.half
    a, b = car.nose, car.tail
    z = car.sill
    r = car.r
    rise = car.arch
    # Front and rear bumpers follow the contour, inset at the ends.
    slices = [
        (a, car.low + 0.119, 0.809, z - 0.124),
        (a + 0.056, car.low + 0.047, 0.927, z - 0.064),
        (a + 0.137, car.low + 0.008, 0.978, z - 0.039),
    ]
    for y, h in arch_cut(car.axes, r, car.low, 0.055):
        shoulder = z - 0.007 + 0.027 * cos(0.918 * y)
        xscale = min(1, (y - a) / 0.298, (b - y) / 0.267)
        if y < car.windshield:
            k = (car.windshield - y) / (car.windshield - a)
            shoulder -= k * k * car.rounding
        if y > car.rear:
            k = (y - car.rear) / (b - car.rear)
            shoulder -= k * k * car.rounding * 0.771
        slices.append((y, h, 1 - 0.021 * (1 - xscale), shoulder))
    slices += [
        (b - 0.152, car.low + 0.004, 0.993, z - 0.019),
        (b - 0.066, car.low + 0.049, 0.956, z - 0.062),
        (b, car.low + 0.108, 0.837, z - 0.103),
    ]
    if car.ident == 1156:
        # Unlike a sealed saloon, the interior has a pressed footwell.
        slices.extend(
            (y, car.low, 1, z + 0.021 - 0.037 * y * y)
            for y in (-0.902, -0.849, -0.787, 0.59, 0.671, 0.736)
        )
        slices.sort()
    assert all(i[0] < j[0] for i, j in zip(slices, slices[1:])), slices
    start = len(source.model.active.f)
    n = len(source.model.active.v)
    rows = []
    # The flank tucks under the sill. A second belt line marks the base
    # of the cabin and widens gradually over the arch of the front axle.
    for y, low, scale, top in slices:
        h = top - low
        assert h > 0.079, (car.ident, y, h)
        e = min(rise, h * 0.413)
        k = x * scale
        t = min(0.127, 0.257 * h)
        ring0 = [
            (0.0, top),
            (0.68 * k, top - 0.009),
            (0.861 * k, top - 0.024),
            (0.938 * k, top - 0.368 * e),
            (0.982 * k, top - 0.629 * e),
            (k, top - e),
            (0.991 * k, low + t),
            (0.962 * k, low + 0.293 * t),
            (0.911 * k, low),
            (0.604 * k, low),
            (0.0, low),
        ]
        if car.ident == 1156:
            zz = min(top, 0.536 + min(1, max(0, (abs(y + 0.092) - 0.7) * 8.5)) * 0.5)
            ring0[:2] = [
                (0, zz),
                (0.679 * k, zz - 0.009),
                (0.761 * k, zz + 0.159 * (top - zz)),
                (0.817 * k, top - 0.024),
            ]
        rows.append(
            [(u, y, v) for u, v in ring0] + [(-u, y, v) for u, v in ring0[-2:0:-1]]
        )
    skin(rows, c)

    def shade(p):
        k = max(0, min(1, (p.z - 0.238) / (z - 0.238)))
        col = tint(c, "252638", 0.28 * (1 - k) ** 2)
        # Small reflected kick just below the crown.
        return tint(col, "fff3d7", 0.117 * exp(-(((p.z - z + 0.057) / 0.067) ** 2)))

    grade(n, shade)
    return probe(first=start)


def cabin(car):
    # A tapered panoramic cabin with rounded corners, a pronounced rubber
    # channel and a crown pressed in a different colour.
    c = car.c
    h = car.rise
    z = car.sill
    q = car.windshield
    p = car.rear
    x = car.half
    k = car.corner

    def end(t):
        delta = max(0, min(1, t))
        f = q + car.rake * (0.734 * delta + 0.266 * delta * delta)
        b = p - car.drop * (0.784 * delta + 0.216 * delta * delta)
        w = x - 0.076 - car.taper * (0.53 * delta + 0.47 * delta * delta)
        return w, f, b

    def loop(t, d, zz):
        w, a, b = end(t)
        return [
            (u, v + 0.5 * (a + b), z + h * t + zz)
            for u, v in rim(2 * (w + d), b - a + 2 * d, k + d, 5)
        ]

    def layers(pts, col, closed=False):
        skin([loop(*v) for v in pts], col, closed=closed)

    # Tinted laminated glass is opaque on background traffic. The open
    # touring car and work cabs are fitted with transparent windshields.
    v0 = len(source.model.active.v)
    layers(
        [
            (-0.052, -0.046, 0),
            (0.0, 0, 0),
            (0.11, 0.002, 0),
            (0.263, 0.005, 0),
            (0.623, 0.004, 0),
            (0.861, 0, 0),
            (0.996, -0.008, 0),
            (1.015, -0.016, 0),
        ],
        "J1d4059",
    )

    def shade(p):
        t = (p.z - z) / h
        v = 0.711 * abs(p.x) / x + 0.289 * (p.y - q) / (p0 - q)
        base0 = "J" + glass_color(v, t)[-6:]
        return tint(base0, "101d2e", 0.32 * (t > 0.86) + 0.17 * (p.y > car.m))

    p0 = car.rear
    grade(v0, shade)
    layers(
        [
            (-0.03, -0.028, -0.046),
            (-0.021, 0.056, -0.021),
            (0.031, 0.045, 0.007),
            (0.071, 0.021, 0),
            (0.08, -0.033, 0),
        ],
        c,
        True,
    )
    layers(
        [
            (0.068, -0.011, -0.016),
            (0.068, 0.038, -0.014),
            (0.068, 0.042, 0.006),
            (0.071, 0.006, 0.023),
            (0.079, -0.029, 0.002),
        ],
        SEAL,
        True,
    )
    roofw, ra, rb = end(1.0)
    layers(
        [
            (0.91, -0.016, -0.006),
            (0.912, 0.021, -0.003),
            (0.943, 0.049, 0.005),
            (1.0, 0.064, 0),
            (1.0, -0.022, 0.03),
        ],
        SEAL,
        True,
    )
    # Rounded gutters fitted between the tinted cabin and roof crown.
    layers(
        [
            (0.965, -0.006, -0.024),
            (0.968, 0.054, -0.019),
            (0.972, 0.081, 0.0),
            (1, 0.091, 0.011),
            (1, 0.076, 0.022),
            (1, 0.043, 0.026),
        ],
        car.accent,
    )
    crown = car.camber
    layers(
        [
            (1, 0.063, 0),
            (1, 0.076, 0.016),
            (1, 0.067, 0.386 * crown),
            (1, 0.033, 0.625 * crown),
            (1, -0.051, 0.847 * crown),
            (1, -0.19, crown),
        ],
        car.roof,
    )
    post = "fff0d9" if car.ident in (1155, 1159) else c

    # Near-corner posts curve to meet the crown. The outer lip hides
    # the windshield edge and the slim pair of wipe arms are below it.
    def ep(t, s, xstep):
        w, a, b = end(t)
        return (
            w - 0.016 + xstep * 0.612,
            (a + k * 0.381 if s < 0 else b - k * 0.381) + s * xstep * 0.519,
            z + h * t,
        )

    for side in sides:
        with at(scale=(side, 1, 1)):
            for direction in sides:
                rad = 0.068 if direction < 0 else 0.083
                line = [ep(i / 8, direction, 0.0) for i in range(9)]
                tube(line, rad, post, n=10)
                tube(
                    [ep(i / 8, direction, 0.076) for i in range(9)],
                    0.014,
                    car.accent,
                    n=6,
                )
            for k1 in car.doors:
                rows = []
                for j in range(6):
                    t = j / 5
                    w, aa, bb = end(t)
                    y = q + k1 * (p - q) + (0.17 - 0.219 * k1) * t
                    rows.append(
                        [
                            (w + dx, y + dy, z + h * t)
                            for dx, dy in rim(0.071, 0.106, 0.023, 2)
                        ]
                    )
                skin(rows, post if car.ident != 1153 else SEAL)
            # Slim top rail on the side windows and a sweep of sky along
            # the front and back lights.
            w, aa, bb = end(0.878)
            beam(
                (w, aa + k * 0.24, z + 0.878 * h),
                (w, bb - k * 0.24, z + 0.878 * h),
                0.024,
                car.accent,
                0.005,
            )
            if side == 1:
                path = []
                for u, t0 in [(0.14, 0.221), (0.389, 0.155), (0.714, 0.114)]:
                    w, aa, _ = end(t0)
                    path.append((w * u, aa - 0.021, z + h * t0))
                tube(path, 0.014, SEAL, n=6)
                for p1, p2 in zip(path, path[1:]):
                    beam(p1, p2, 0.024, iron, 0.004)
                stick(
                    (x * 0.449, car.windshield - 0.041, z + 0.018),
                    path[0],
                    0.014,
                    NICKEL,
                    n=7,
                )
            # Glass highlights narrow toward the lower end.
            for j in range(2 if side < 0 else 1):
                arr = []
                for t0 in [0.49, 0.621, 0.857]:
                    w, aa, bb = end(t0)
                    ratio = (0.617 if side < 0 else 0.32) + 0.113 * t0 + j * 0.081
                    xx = ratio * min(w, w - k + 0.084)
                    arr.append((xx, aa - 0.005, z + h * t0))
                flute(
                    arr,
                    [0.005, 0.017 if j == 0 else 0.009, 0.026 if j == 0 else 0.009],
                    "J83afbf",
                    [0.004, 0.007, 0.005],
                    X,
                    n=6,
                )
    socket("Roof", (0, (ra + rb) / 2, car.top + crown))
    return car.top + crown


def flank(pos, y, z, amount=0):
    p, n = pos((3, y, z), (-1, 0, 0))
    if p is None:
        raise ValueError(("No side", y, z))
    return V((p.x + amount, y, z))


def wrap(pos, controls, h, col, depth=0.009):
    """Paint a tapered side flash along actual door pressings."""
    rows = []
    for item in controls:
        y, z, *hs = item
        r = 0.5 * (hs[0] if hs else h)
        # Clockwise looking along +Y
        cut = [
            flank(pos, y, z + a * r, b)
            for b, a in [(-0.014, 1), (depth, 1), (depth, -1), (-0.014, -1)]
        ]
        rows.append(cut)
    skin(rows, col)


def upper(pos, x, y, extra=0.0):
    p, n = pos((x, y, 5), (0, 0, -1))
    if p is None:
        raise ValueError(("No lid", x, y))
    return p + V((0, 0, extra))


def side_trim(car, pos):
    w = car.width
    z = car.sill
    accent = car.accent
    end = car.tail
    a = car.nose
    x = car.half
    h = car.low + 0.071
    f = car.front + car.r + 0.153
    b = car.back - car.r - 0.153
    e = car.r + 0.055
    for side in sides:
        with at(scale=(side, 1, 1)):
            for y in car.axes:
                arch_band(x - 0.007, y, car.r, e, accent, 0.023, 0.024, SEAL, 0.073)
            # The seams turn into the sill at the leading edge and follow
            # the rear arch on shorter models.
            joins = (
                [f]
                + [
                    car.windshield + k * (car.rear - car.windshield) + 0.052
                    for k in car.doors
                ]
                + [b]
            )
            for j, y in enumerate(joins):
                if y <= f - 0.05 or y >= b + 0.05:
                    continue
                y0 = y - 0.027
                from0 = z - 0.038
                coords = [
                    (y0, from0),
                    (y0 - 0.021, z - 0.133),
                    (y0 + 0.019, z - 0.287),
                    (y + 0.031, h + 0.161),
                    (y + 0.006, h + 0.035),
                    (y - 0.057 if j else y + 0.066, h),
                ]
                tube(
                    [flank(pos, q, t, 0.003) for q, t in coords],
                    0.009,
                    tone(car.c, 0.574),
                    n=5,
                )
                if j == 0:
                    continue
                # flush pull and round escutcheon
                yy = y - 0.169
                p = flank(pos, yy, z - 0.173, 0.008)
                with at(p):
                    flat_panel(
                        O, 0.066, 0.198, 0.028, 0.031, tone(car.c, 0.581), X, n=3
                    )
                    box((0.027, 0, 0.004), (0.055, 0.213, 0.035), accent, 0.016)
                    cyl((0.052, 0.084, 0.005), 0.025, 0.018, iron, X, n=10, b=0.004)
                    cyl((0.065, 0.084, 0.008), 0.013, 0.01, chrome, X, n=9, b=0.002)
            box(
                (x - 0.037, (f + b) * 0.5, h - 0.009),
                (0.083, b - f + 0.092, 0.061),
                accent,
                0.018,
            )
            y = car.windshield + (0.239 if car.ident != 1156 else 0.151)
            stalk(
                flank(pos, y, z - 0.088, 0.0),
                car.c,
                0.943 if car.ident != 1157 else 0.788,
            )
            for t, yy in [(-1, a + 0.111), (1, end - 0.12)]:
                x0 = flank(pos, yy, z - 0.261)[0]
                ell(
                    (x0, yy, z - 0.261),
                    (0.023, 0.068, 0.034),
                    AMBER if t < 0 else BRAKE,
                    n=10,
                    m=6,
                    q=0.751,
                )


def nose_trim(car, pos, style=0):
    x = car.half
    z = car.sill
    b = car.tail
    a = car.nose
    r = car.r
    c = car.c
    ident = car.ident
    # Curved pressed bumpers with contrasting impact blocks.
    for t in sides:
        front = t < 0
        p = a if front else b
        with at((0, p, car.low + 0.144), rot=(0, 0, 0 if front else P)):
            points = [
                (-x * 0.964, 0.113, 0),
                (-x * 0.917, 0.009, 0.004),
                (-x * 0.834, -0.047, 0.019),
                (-x * 0.62, -0.071, 0.023),
                (0, -0.082, 0.021),
                (x * 0.62, -0.071, 0.023),
                (x * 0.834, -0.047, 0.019),
                (x * 0.917, 0.009, 0.004),
                (x * 0.964, 0.113, 0),
            ]
            flute(points, 0.083, car.accent, 0.067, Z, n=9, q=0.673)
            for s in sides:
                box(
                    (s * x * 0.561, -0.087, 0.004),
                    (0.103, 0.151, 0.204),
                    SEAL if ident not in (1152, 1159) else CHROME,
                    0.031,
                )
            if not front:
                numberboard((0, -0.163, 0.028), ident, rot=(0, 0, 0))
    if ident != 1157:
        w = 0.72 * x
        h = 0.247 if ident != 1159 else 0.328
        garnish_grille(
            (0, a - 0.012, z - 0.317),
            w,
            h,
            car.accent,
            1 if ident in (1155, 1158, 1159) else 0,
            10 if ident in (1155, 1158, 1159) else 4,
        )
    pair_lights(
        x * (0.686 if style == 2 else 0.714),
        a - 0.024,
        z - 0.262,
        0.112 if style == 2 else 0.141 if style == 0 else 0.139,
        style,
        car.accent,
    )
    for s in sides:
        with at(scale=(s, 1, 1)):
            if ident != 1152:
                taillight(
                    ((0.84 if ident == 1158 else 0.697) * x, b - 0.002, z - 0.211),
                    shape=int(ident in (1150, 1156, 1157)),
                    w=x * (0.191 if ident == 1158 else 0.293),
                    h=0.147,
                )
            if ident in (1150, 1152, 1156, 1157, 1159):
                # Low indicator in a small bezelled well.
                disk((x * 0.732, a - 0.011, z - 0.454), 0.061, 0.105, CHROME, n=12)
                disk((x * 0.732, a - 0.061, z - 0.454), 0.046, 0.061, AMBER, n=12)
            if s > 0 or ident in (1152, 1153, 1156, 1159):
                p = (x * 0.612, b - 0.117, car.low - 0.028)
                with at(p, rot=(-P / 2, 0, 0)):
                    turned(
                        O,
                        [
                            (0.061, -0.243),
                            (0.057, 0.162),
                            (0.055, 0.194),
                            (0.039, 0.203),
                            (0.034, 0.165),
                            (0.029, 0.112),
                        ],
                        iron,
                        n=12,
                    )
                    ring((0, 0, 0.181), 0.051, 0.009, CHROME, Z, n=12, k=5)
    if ident != 1157:
        box((0, b + 0.014, z - 0.183), (0.253, 0.066, 0.04), car.accent, 0.019)
        disk((0, b + 0.034, z - 0.233), 0.034, 0.044, iron, n=10)


def base11(car, style=0):
    if car.ident in CARS:
        source.model.face = dict(
            CARS[car.ident],
            end=car.tail,
            front=car.nose,
            axle=car.front - car.r - 0.06,
            waist=car.sill + 0.02,
            top=car.top,
            deck=car.low,
            full=True,
        )
    skin0 = skins11(car)
    wheels(
        car.width,
        car.nose,
        car.tail,
        car.axes,
        car.r,
        car.w,
        car.rim,
        car.tire,
        car.accent,
    )
    side_trim(car, skin0)
    nose_trim(car, skin0, style)
    if car.ident != 1156:
        cabin(car)
    a, b = car.nose, car.tail
    bounds_body(
        (0, (a + b) / 2, (car.low + car.sill) * 0.5),
        (car.width * 0.979, b - a + 0.103, car.sill - car.low),
    )
    bounds_body(
        (0, car.m, car.sill + car.rise * 0.5),
        (car.width - 0.23, car.rear - car.windshield - 0.3, car.rise + 0.05),
    )
    return skin0


def pebble():
    car = Car(
        1150,
        1.605,
        -1.844,
        1.663,
        -1.109,
        1.018,
        0.299,
        0.19,
        1.021,
        0.581,
        "7ac69d",
        WHEAT,
        CHROME,
        "e2ced1",
        "cap",
        -0.924,
        1.39,
        0.366,
        0.291,
        0.291,
        0.191,
        0.096,
        0.11,
        0.17,
        0.117,
        (),
    )
    f = base11(car)
    # Road salt bead on the handle shoulder; satin fold-back roof.
    for s in sides:
        with at(scale=(s, 1, 1)):
            wrap(
                f,
                [
                    (-1.538, 0.754, 0.014),
                    (-1.107, 0.799),
                    (-0.42, 0.786),
                    (0.48, 0.773),
                    (1.109, 0.759),
                    (1.45, 0.72, 0.024),
                ],
                0.043,
                BEAD,
            )
            pts = [
                upper(f, 0.346 + t * 0.16, car.nose + 0.196 + u, 0.0)
                for t, u in [(0, 0.0), (0.26, 0.27), (0.54, 0.591), (0.651, 0.78)]
            ]
            tube(pts, 0.021, tint(car.c, ivory, 0.317), n=7)
    z = car.top + car.camber
    flat_panel((0, 0.205, z - 0.004), 0.91, 1.169, 0.049, 0.081, SEAL, Z)
    flat_panel((0, 0.205, z + 0.018), 0.874, 1.137, 0.023, 0.067, "J335869", Z)
    with limb("Sunroof", (0, 0.007, z + 0.062), "z", [-0.483, 0], "slide"):
        press(
            (0, -0.023, z + 0.058),
            [
                (-0.012, 0.948, 0.737, 0.077),
                (0.01, 0.945, 0.729, 0.079),
                (0.028, 0.901, 0.676, 0.085),
            ],
            "F284664",
            n=3,
        )
        for j in range(4):
            box(
                (0, -0.253 + j * 0.182, z + 0.085),
                (0.876, 0.027, 0.021),
                "F42647b",
                0.007,
            )
    for s in sides:
        box((0.497 * s, 0.183, z + 0.022), (0.043, 1.271, 0.074), CHROME, 0.014)
    for s in sides:
        with at((0, car.nose - 0.127, car.sill - 0.236), scale=(s, 1, 1)):
            tube(
                [
                    (0, 0, 0.008),
                    (0.068, 0, 0.071),
                    (0.093, 0, 0.079),
                    (0.173, 0, 0.052),
                ],
                0.014,
                CHROME,
                n=6,
            )
    disk((0, car.nose - 0.109, car.sill - 0.228), 0.055, 0.05, car.c, n=14)
    edit(
        "Round the mint hatchback into a pebble profile. Roll the metal lip around all four tyres, give the glass a reflected horizon and slide the canvas roof backwards between bright rails."
    )


def luggage(y, w, d, h, c, strap):
    # Hard leather cases rest on the ash roof slats.
    with at((0, y, 0)):
        press(
            O,
            [
                (-0.006, w - 0.076, d - 0.072, 0.048),
                (0.036, w, d, 0.096),
                (0.697 * h, w, d, 0.09),
                (0.716 * h, w - 0.008, d - 0.009, 0.085),
            ],
            c,
        )
        press(
            O,
            [
                (0.704 * h, w + 0.006, d + 0.008, 0.093),
                (0.787 * h, w + 0.013, d + 0.016, 0.1),
                (0.939 * h, w - 0.048, d - 0.041, 0.084),
                (h, w - 0.089, d - 0.089, 0.077),
            ],
            tint(c, ivory, 0.098),
        )
        gasket((0, 0, h * 0.744), w + 0.01, d + 0.013, 0.101, 0.012, strap, Z, n=3, k=6)
        for s in sides:
            x = w * 0.295 * s
            with at((x, 0, 0)):
                ys = d * 0.5
                strip(
                    [
                        (0, -ys, 0.031),
                        (0, -ys - 0.016, 0.093),
                        (0, -ys - 0.017, h - 0.092),
                        (0, -ys - 0.008, h - 0.059),
                        (0, -ys + 0.032, h - 0.007),
                        (0, -ys + 0.061, h + 0.007),
                        (0, ys - 0.058, h + 0.006),
                        (0, ys - 0.026, h - 0.002),
                        (0, ys + 0.014, h - 0.052),
                        (0, ys + 0.012, 0.052),
                        (0, ys - 0.013, 0.016),
                    ],
                    0.057,
                    0.017,
                    strap,
                )
                box((0, -ys - 0.028, h * 0.518), (0.078, 0.037, 0.069), brass, 0.011)
                box((0, -ys - 0.04, h * 0.513), (0.053, 0.019, 0.041), strap, 0.005)
            for t in sides:
                with at((w * 0.5 * s, d * 0.5 * t, h * 0.856), scale=(s, t, 1)):
                    ell(
                        (-0.041, -0.041, 0),
                        (0.057, 0.057, 0.047),
                        tone(c, 0.784),
                        n=10,
                        m=6,
                        q=0.662,
                    )
        tube(
            [
                (-0.152, -ys + 0.021, h * 0.438),
                (-0.151, -ys - 0.042, h * 0.447),
                (-0.12, -ys - 0.073, h * 0.479),
                (0.12, -ys - 0.073, h * 0.479),
                (0.151, -ys - 0.042, h * 0.447),
                (0.152, -ys + 0.021, h * 0.438),
            ],
            0.022,
            strap,
            n=7,
        )


def luggage_rack(w, d, n=6, bright=CHROME):
    for s in sides:
        for y in row(3, d * 0.462):
            box((s * (w * 0.5 - 0.099), y, 0.027), (0.118, 0.091, 0.162), iron, 0.011)
            box((s * (w * 0.5 - 0.098), y, 0.086), (0.131, 0.131, 0.049), bright, 0.017)
        box((s * (w * 0.5 - 0.076), 0, 0.079), (0.067, d * 0.963, 0.067), bright, 0.014)
        box((s * w * 0.5, 0, 0.196), (0.044, d, 0.092), bright, 0.017)
        cyl((0, s * d * 0.49, 0.224), 0.021, w, bright, X, b=0.004, n=10)
        for y in row(n, d * 0.863 / n):
            box((s * (w * 0.5 - 0.019), y, 0.151), (0.058, 0.041, 0.134), bright, 0.012)
    for j, y in enumerate(row(n, d * 0.863 / n)):
        box(
            (0, y, 0.104),
            (w, 0.139, 0.039),
            board("d79154" if j % 2 else "e3b778"),
            0.012,
        )
    return 0.124


def summer():
    car = Car(
        1151,
        1.894,
        -2.375,
        2.268,
        -1.461,
        1.498,
        0.36,
        0.224,
        1.122,
        0.648,
        "15807f",
        WHEAT,
        CHROME,
        "396569",
        "white",
        -0.966,
        2.034,
        0.429,
        0.217,
        0.241,
        0.153,
        0.063,
        0.103,
        0.12,
        0.112,
        (0.368, 0.689),
    )
    f = base11(car, 1)
    for s in sides:
        with at(scale=(s, 1, 1)):
            # Walnut panel, hand-fitted at the tips to clear each tyre.
            oak = "e7ac6c"
            yz = [
                (-1.967, 0.862, 0.048),
                (-1.826, 0.874, 0.132),
                (-1.441, 0.888, 0.159),
                (-1.127, 0.888, 0.165),
                (-0.949, 0.884, 0.163),
                (0.084, 0.884, 0.164),
                (0.885, 0.886, 0.17),
                (1.298, 0.879, 0.173),
                (1.68, 0.874, 0.172),
                (1.915, 0.861, 0.141),
                (2.017, 0.871, 0.046),
            ]
            wrap(f, yz, 0.16, board("a86537"), 0.019)
            for k in sides:
                path = [flank(f, y, z + 0.5 * k * h, 0.019) for y, z, h in yz]
                tube(path, 0.021, oak, n=7)
            for i in (0, 4, 5, 6, -1):
                y, z, h = yz[i]
                box(flank(f, y, z, 0.019), (0.038, 0.039, h + 0.026), oak, 0.008)
            for k in range(3):
                # ventilation openings beneath the rear quarter light
                box(
                    flank(f, 1.997 - k * 0.061, 1.007),
                    (0.053, 0.029, 0.076),
                    BEAD,
                    0.009,
                    rot=(0.26, 0, 0),
                )
            tube(
                [
                    upper(f, 0.467, car.nose + 0.263),
                    upper(f, 0.451, -1.543),
                    upper(f, 0.424, -1.091),
                ],
                0.013,
                CHROME,
                n=8,
            )
    with at((0, 0.627, car.top + car.camber)):
        z = luggage_rack(1.376, 1.917, 7)
        with at((0, 0, z)):
            luggage(-0.428, 1.237, 0.738, 0.366, "c86235", "613631")
            with at(rot=(0, 0, P)):
                luggage(-0.428, 1.011, 0.619, 0.35, "873f33", "db9551")
    bounds_body((0, 0.627, car.top + 0.331), (1.351, 1.84, 0.522))
    edit(
        "Inset framed walnut into the shoulder of the surf-green estate, split its long windows and strap two stitched travel cases to the raised timber rack."
    )


def cruiser():
    car = Car(
        1152,
        1.985,
        -2.723,
        2.589,
        -1.713,
        1.677,
        0.371,
        0.224,
        1.093,
        0.486,
        "ef6653",
        "fff4d6",
        CHROME,
        "e76451",
        "white",
        -0.916,
        1.587,
        0.458,
        0.466,
        0.327,
        0.152,
        0.091,
        0.117,
        0.119,
        0.176,
        (0.501,),
    )
    f = base11(car, 2)
    for s in sides:
        with at(scale=(s, 1, 1)):
            # Swept, cast tail fins and bullet tail lamps.
            pts = [
                (0.534, 1.023, 0.91, 0.048),
                (1.034, 1.098, 0.893, 0.08),
                (1.514, 1.196, 0.853, 0.099),
                (2.033, 1.369, 0.837, 0.11),
                (2.487, 1.501, 0.821, 0.124),
                (2.604, 1.521, 0.811, 0.128),
                (2.706, 1.51, 0.834, 0.069),
            ]
            skin(
                [
                    [
                        (x + u * r, y, z + (top - z) * k)
                        for u, k in [
                            (0, 0.008),
                            (-0.75, 0.127),
                            (-0.873, 0.629),
                            (-0.338, 0.988),
                            (0, 1),
                            (0.499, 0.973),
                            (1, 0.511),
                            (0.91, 0.131),
                        ]
                    ]
                    for y, top, z, r in pts
                    for x in [0.896 + 0.026 * (y - 0.526) / 2.163]
                ],
                car.c,
            )
            tube(
                [
                    (0.891 + 0.026 * (y - 0.526) / 2.163, y, top + 0.004)
                    for y, top, z, r in pts
                ],
                0.026,
                NICKEL,
                n=8,
            )
            tube(
                [
                    (0.9 + 0.031 * (y - 0.526) / 2.163, y, top + 0.017)
                    for y, top, z, r in pts
                ],
                0.013,
                CHROME,
                n=7,
            )
            for z, r in [(1.293, 0.108), (1.004, 0.082)]:
                with at((0.923, 2.652, z), (-P / 2, 0, 0), r):
                    turned(
                        O,
                        [
                            (0.942, -1.581),
                            (1.122, -0.604),
                            (1.174, 0.197),
                            (0.938, 0.371),
                        ],
                        CHROME,
                        n=16,
                    )
                    turned(
                        O,
                        [(1, 0.249), (0.91, 0.71), (0.519, 1.081), (0.192, 1.196)],
                        BRAKE,
                        n=16,
                        shade=lambda a, r, h, i: tint(BRAKE, "ff4d29", h * 0.644),
                    )
            flash = [
                (-2.411, 0.772, 0.018),
                (-1.828, 0.85, 0.051),
                (-1.348, 0.873, 0.079),
                (-0.828, 0.807, 0.138),
                (-0.029, 0.724, 0.129),
                (0.671, 0.766, 0.168),
                (1.167, 0.855, 0.164),
                (1.677, 0.896, 0.119),
                (2.028, 0.898, 0.124),
                (2.381, 0.959, 0.039),
            ]
            wrap(f, flash, 0.113, WHEAT, 0.017)
            for k in sides:
                tube(
                    [flank(f, y, z + k * h * 0.5, 0.022) for y, z, h in flash],
                    0.015,
                    CHROME,
                    n=6,
                )
            tube(
                [
                    upper(f, 0.402, -2.414),
                    upper(f, 0.467, -1.954),
                    upper(f, 0.571, -1.259),
                ],
                0.019,
                tint(car.c, WHEAT, 0.424),
                n=7,
            )
            for i in range(3):
                beam(
                    flank(f, -2.195 + i * 0.09, 0.932),
                    flank(f, -2.177 + i * 0.09, 0.819, 0.018),
                    0.032,
                    CHROME,
                    0.007,
                )
    p = upper(f, 0, -2.177)
    with at(p):
        ell((0, 0, 0.038), (0.058, 0.301, 0.066), CHROME, n=13, m=6)
        with at((0, 0.139, 0.056), SIDE):
            poly(
                [(-0.172, 0.0), (-0.061, 0.105), (0.19, 0.149), (0.084, 0)],
                0,
                0.039,
                CHROME,
            )
    edit(
        "Sweep the rear wings into cast fins with paired bullet tail lamps. Add a hood jet, whitewall discs and a curved two-tone flash pinned under the brightwork."
    )


def rally():
    car = Car(
        1153,
        1.93,
        -2.193,
        2.119,
        -1.387,
        1.309,
        0.336,
        0.241,
        0.973,
        0.411,
        "ed611b",
        "f78127",
        SEAL,
        "d67c28",
        "race",
        -0.93,
        1.607,
        0.539,
        0.573,
        0.199,
        0.119,
        0.077,
        0.084,
        0.091,
        0.203,
        (0.471,),
    )
    f = base11(car, 1)
    art = Print("fff5d4", 128)
    art.disk(BINNACLE, 50, 50, 48)
    art.disk("fff5d4", 50, 50, 44)
    art.text(BINNACLE, "11", 48, 51, 57, 58, track=1.93, slant=0.091)
    # Sequential hand-laid stripes span the bonnets and roof.
    for s in sides:
        with at(scale=(s, 1, 1)):
            for x, w, c in [(0.143, 0.224, BEAD), (0.307, 0.049, "35334a")]:
                for a, b in [
                    (car.nose + 0.111, car.windshield + 0.048),
                    (car.rear - 0.061, car.tail - 0.12),
                ]:
                    strip(
                        [upper(f, x, a + (b - a) * t / 8, 0.003) for t in range(9)],
                        w,
                        0.012,
                        c,
                    )
                z = car.top + car.camber
                strip(
                    [
                        (x, y, z + dz)
                        for y, dz in [
                            (-0.38, -0.047),
                            (-0.33, -0.017),
                            (-0.199, 0.004),
                            (0.837, 0.004),
                            (0.983, -0.009),
                            (1.023, -0.039),
                        ]
                    ],
                    w,
                    0.015,
                    c,
                )
            # Wide front air dam, two extra road lights and rear aerofoil.
            box((0.393, car.nose - 0.141, 0.37), (0.103, 0.227, 0.107), SEAL, 0.018)
            spot((0.331, car.nose - 0.214, 0.481), 0.162, iron, "ffe56f")
            beam(
                (0.382, car.nose - 0.19, 0.31),
                (0.321, car.nose - 0.22, 0.473),
                0.082,
                iron,
                0.011,
            )
            with at((0.608, 1.843, 0.956)):
                with at(rot=SIDE):
                    poly(
                        [
                            (-0.142, -0.02),
                            (-0.044, 0.25),
                            (0.134, 0.332),
                            (0.225, 0.331),
                            (0.093, -0.014),
                        ],
                        0.0,
                        0.078,
                        BINNACLE,
                    )
                box(O, (0.113, 0.291, 0.034), gun, 0.01)
            box(
                (0.868, 1.961, 1.236),
                (0.052, 0.37, 0.179),
                car.c,
                0.038,
                rot=(0.176, 0, 0),
            )
            flash = [
                (-1.478, 0.775, 0.022),
                (-0.953, 0.711, 0.17),
                (-0.786, 0.558, 0.132),
                (-0.124, 0.476, 0.183),
                (0.639, 0.667, 0.187),
                (1.221, 0.811, 0.081),
                (1.77, 0.818, 0.019),
            ]
            wrap(f, flash, 0.1, BINNACLE, 0.011)
            box((0.949, -0.07, 0.319), (0.083, 1.953, 0.147), BINNACLE, 0.026)
            for j in range(3):
                beam(
                    flank(f, 0.326 + j * 0.112, 0.822),
                    flank(f, 0.394 + j * 0.112, 0.671, 0.031),
                    (0.059, 0.049),
                    BEAD,
                    0.004,
                )
        with at((0.981 * s, -0.289, 0.627), rot=(0, 0, s * P / 2)):
            plate(O, 0.563, 0.563, 0.068, 0.267, BEAD)
    press(
        (0, 1.957, 1.254),
        [
            (-0.044, 1.691, 0.292, 0.057),
            (0.031, 1.761, 0.338, 0.054),
            (0.071, 1.709, 0.202, 0.058, 0.029),
        ],
        BINNACLE,
        rot=(0.134, 0, 0),
    )
    flat_panel((0, -2.158, 0.26), 1.902, 0.516, 0.103, 0.117, iron, Z)
    edit(
        "Lower the coupe onto five-spoke rims and an air dam. Finish number eleven in tangerine, with twin bonnet stripes, a stencil roundel, fog lamps and a shaped rear wing."
    )


def taxi():
    car = Car(
        1154,
        1.92,
        -2.264,
        2.044,
        -1.364,
        1.287,
        0.341,
        0.21,
        1.087,
        0.617,
        "f8b821",
        WHEAT,
        NICKEL,
        "ffcd47",
        "road",
        -1.062,
        1.617,
        0.411,
        0.446,
        0.251,
        0.161,
        0.082,
        0.125,
        0.143,
        0.171,
        (0.418,),
    )
    f = base11(car)
    art = Print("fff1bf", 256, 96)
    art.rect("e59e28", 50, 50, 99, 98, 8)
    art.rect("ffeeac", 50, 50, 96, 88, 6)
    art.text("172837", "TAXI", 50, 51, 79, 61, track=2.02)
    for s in sides:
        with at(scale=(s, 1, 1)):
            # Two staggered rows are painted between the doors.
            for j in range(22):
                y0 = -1.025 + j * 0.0891
                for k in range(2):
                    wrap(
                        f,
                        [(y0, 0.683 + 0.089 * k), (y0 + 0.0886, 0.683 + 0.089 * k)],
                        0.0886,
                        WHEAT if (k + j) % 2 else ink,
                        0.012,
                    )
            for t in sides:
                tube(
                    [
                        flank(f, y, 0.7275 + 0.094 * t, 0.015)
                        for y in (-1.025, -0.631, 0.079, 0.743, 0.934)
                    ],
                    0.013,
                    BINNACLE,
                    n=6,
                )
            for i in range(3):
                x = 0.461 + i * 0.077
                tube([upper(f, x, -1.677), upper(f, x, -1.362)], 0.016, CHROME, n=7)
    z = car.top + car.camber
    with at((0, 0.064, z)):
        press(
            O,
            [
                (-0.034, 0.633, 0.328, 0.078),
                (0.041, 0.677, 0.366, 0.072),
                (0.064, 0.603, 0.331, 0.071),
            ],
            BINNACLE,
        )
        press(
            O,
            [
                (0.061, 0.657, 0.331, 0.061),
                (0.244, 0.581, 0.197, 0.071),
                (0.269, 0.542, 0.119, 0.058),
            ],
            "Lfce6a3",
        )
        for s in sides:
            with at(rot=(0, 0, 0 if s < 0 else P)):
                with at((0, -0.154, 0.146), rot=(-0.28, 0, 0)):
                    plate(O, 0.519, 0.181, 0.024, 0.036, "Lfff1bf")
            cyl((s * 0.314, 0, 0.139), 0.052, 0.041, "A63e6ad", X, b=0.006, n=11)
    edit(
        "Bend two rows of checker paint around the yellow cab and fit a backlit TAXI lantern that reads in both directions, complete with a pair of green fare lights."
    )


def guard(p, w, h, c=iron):
    with at(p):
        for s in sides:
            y = s * w * 0.5
            beam((y, 0.123, -0.055), (y, -0.086, 0.063), 0.078, c, 0.009)
            beam((y, -0.076, 0.046), (y, -0.071, h - 0.043), 0.074, c, 0.009)
        for z in (h * 0.329, h - 0.073):
            cyl((0, -0.071, z), 0.038, w + 0.027, c, X, 0.005, 10)
        tube(
            [
                (-w * 0.783, 0.083, h * 0.611),
                (-w * 0.748, -0.023, h * 0.542),
                (-w * 0.644, -0.074, h * 0.533),
                (w * 0.654, -0.074, h * 0.529),
                (w * 0.749, -0.023, h * 0.544),
                (w * 0.786, 0.078, h * 0.588),
            ],
            0.026,
            c,
            n=8,
        )


def service_light(p, w=1.445, cols=("D539adf", "Xeb3429"), base=iron):
    with at(p):
        for s in sides:
            box((s * w * 0.326, 0, 0.011), (0.137, 0.201, 0.139), base, 0.024)
        flat_panel((0, 0, 0.088), w, 0.319, 0.092, 0.102, base, Z, n=3)
        flat_panel((0, 0, 0.204), w * 0.315, 0.282, 0.164, 0.067, WHEAT, Z, n=3)
        for j, s in enumerate(sides):
            with at((s * w * 0.328, 0, 0.128)):
                press(
                    O,
                    [
                        (-0.026, w * 0.348, 0.283, 0.094),
                        (0.134, w * 0.335, 0.273, 0.089),
                        (0.161, w * 0.292, 0.242, 0.084),
                    ],
                    cols[j],
                )
                gasket(
                    (0, 0, 0.036), w * 0.352, 0.283, 0.093, 0.011, CHROME, Z, n=3, k=6
                )
                for x in sides:
                    cyl(
                        (x * 0.089, 0, 0.088),
                        0.062,
                        0.284,
                        mix(cols[j], white, 0.357),
                        Y,
                        n=10,
                        b=0.004,
                    )
        for s in sides:
            for l in range(4):
                box(
                    (0, s * 0.142, 0.154 + l * 0.028),
                    (w * 0.237, 0.031, 0.013),
                    iron,
                    0.003,
                )


def patrol():
    white = "fdf6e4"
    car = Car(
        1155,
        2.019,
        -2.494,
        2.259,
        -1.415,
        1.341,
        0.363,
        0.231,
        1.067,
        0.532,
        "233d64",
        white,
        NICKEL,
        "244064",
        "sport",
        -0.967,
        1.388,
        0.417,
        0.433,
        0.267,
        0.156,
        0.052,
        0.108,
        0.15,
        0.125,
        (0.469,),
    )
    f = base11(car, 1)
    for s in sides:
        with at(scale=(s, 1, 1)):
            xs = [0.328, 0.362, 0.53, 0.799, 0.911, 0.951, 0.973]
            skin(
                [
                    [flank(f, y, z, 0.011) for z in xs[::-1]]
                    + [flank(f, y, z, -0.039) for z in xs]
                    for y in (-0.836, -0.726, -0.361, -0.022, 0.161)
                ],
                white,
            )
            path = [
                (-2.164, 0.834, 0.023),
                (-1.424, 0.858, 0.061),
                (-0.899, 0.844, 0.064),
                (-0.863, 0.844, 0.067),
            ]
            wrap(f, path, 0.04, "ffbd31", 0.019)
            wrap(
                f,
                [
                    (0.137, 0.776, 0.065),
                    (0.712, 0.794, 0.066),
                    (1.344, 0.861, 0.057),
                    (1.962, 0.883, 0.024),
                ],
                0.06,
                "ffbd31",
                0.019,
            )
            p = flank(f, -0.379, 0.659, 0.024)
            with at(p, rot=(0, 0, P / 2)):
                pts = []
                for j in range(12):
                    a = T * j / 12
                    r = 0.265 if j % 2 == 0 else 0.145
                    pts.append((r * sin(a), r * cos(a)))
                poly(pts, 0, 0.039, "d38623", F)
                poly(
                    [(x * 0.884, z * 0.884) for x, z in pts], 0.023, 0.019, "ffd448", F
                )
                disk((0, -0.037, 0), 0.084, 0.033, "243b61", n=12)
                disk((0, -0.056, 0), 0.065, 0.027, brass, n=11)
    guard((0, car.nose - 0.196, 0.391), 1.152, 0.493)
    with at(upper(f, 0.684, 1.789)):
        cyl(O, 0.057, 0.082, BINNACLE, n=12)
        stick((0, 0, 0.013), (0.032, 0.079, 0.737), 0.016, iron, 0.009, n=8)
        ell((0.032, 0.079, 0.737), 0.022, SEAL, n=8, m=4)
    service_light((0, 0.152, car.top + car.camber))
    note(emergency="patrol")
    edit(
        "Panel the deep navy interceptor with ivory doors and pinned brass patrol stars. Add a paired light bar, split push guard and tapered rear whip."
    )


def bucket(p, c="813d29", fabric="cf7742", s=1):
    with at(p, scale=s):
        press(
            O,
            [
                (-0.097, 0.517, 0.527, 0.147),
                (0.004, 0.625, 0.582, 0.136),
                (0.089, 0.589, 0.603, 0.133),
                (0.128, 0.524, 0.587, 0.134),
            ],
            c,
        )
        box((0, -0.031, 0.116), (0.431, 0.486, 0.067), fabric, 0.032, k=2)
        for x in row(4, 0.109):
            box((x, -0.047, 0.14), (0.101, 0.411, 0.047), fabric, 0.022)
        with at((0, 0.233, 0.169), rot=(-0.181, 0, 0)):
            press(
                O,
                [
                    (-0.186, 0.611, 0.192, 0.092),
                    (0.099, 0.631, 0.179, 0.084),
                    (0.397, 0.557, 0.152, 0.067),
                    (0.52, 0.466, 0.131, 0.065),
                    (0.541, 0.39, 0.084, 0.038),
                ],
                c,
            )
            for x in row(4, 0.102):
                box((x, -0.087, 0.222), (0.099, 0.079, 0.387), fabric, 0.037)
            box((0, -0.013, 0.529), (0.344, 0.178, 0.162), WHEAT, 0.066, k=2)
            gasket(
                (0, -0.12, 0.221),
                0.379,
                0.37,
                0.051,
                0.009,
                tint(fabric, ivory, 0.427),
                F,
                n=3,
                k=6,
            )


def pilot_wheel(p, r=0.202, c=board("ae6c3a"), m=CHROME, angle=1.983):
    # Normal aims back towards the driver's face.
    with at(p, rot=(-angle, 0, 0), scale=r):
        ring(O, 1, 0.105, c, n=24, k=7)
        for i in range(3):
            with at(rot=(0, 0, T * i / 3)):
                beam((0, 0.068, 0), (0, 0.976, 0.039), (0.146, 0.114), m, 0.024)
        cyl(O, 0.266, 0.379, m, b=0.058, n=11)
        cyl((0, 0, 0.206), 0.164, 0.071, c, b=0.024, n=13)


def roadster():
    car = Car(
        1156,
        1.846,
        -2.244,
        2.019,
        -1.437,
        1.381,
        0.355,
        0.211,
        1.016,
        0.446,
        "c73131",
        WHEAT,
        CHROME,
        "e2c8af",
        "wire",
        -0.881,
        0.783,
        0.302,
        0.133,
        0.218,
        0.169,
        0.087,
        0.103,
        0.111,
        0.139,
        (),
    )
    f = base11(car)
    saddle = "783426"
    press(
        (0, -0.076, 0.484),
        [
            (-0.023, 1.397, 1.422, 0.113),
            (0.086, 1.414, 1.413, 0.127),
            (0.114, 1.292, 1.321, 0.114),
        ],
        "F492330",
    )
    with at((0, -0.804, 0.943)):
        box(O, (1.474, 0.241, 0.252), saddle, 0.073, k=2)
        flat_panel(
            (0, 0.127, 0.01), 1.342, 0.196, 0.052, 0.053, board("ae643e"), Y, n=3
        )
        for x in (-0.479, -0.311, 0.023, 0.143):
            with at((x, 0.152, 0.016), rot=(0, 0, P)):
                gauge(O, 0.073 if x < 0 else 0.051, ivory)
        for x in (0.273, 0.353):
            ell((x, 0.151, 0.019), 0.027, brass, n=11, m=4)
        beam((0.451, 0.159, 0.024), (0.579, 0.159, 0.024), 0.021, CHROME, 0.008)
    for s in sides:
        with at(scale=(s, 1, 1)):
            bucket((0.362, -0.093, 0.622))
            box((0.719, -0.06, 0.797), (0.073, 1.517, 0.56), saddle, 0.033)
            box((0.735, -0.031, 1.036), (0.12, 1.397, 0.113), saddle, 0.041)
            beam((0.692, 0.064, 0.864), (0.692, -0.19, 0.858), 0.037, CHROME, 0.016)
            tube(
                [
                    (0.693, -0.811, 1.034),
                    (0.739, -0.779, 1.065),
                    (0.742, 0.587, 1.065),
                    (0.651, 0.683, 1.055),
                ],
                0.032,
                saddle,
                n=9,
            )
            wrap(
                f,
                [
                    (-1.844, 0.852, 0.031),
                    (-1.384, 0.853, 0.05),
                    (-0.931, 0.761, 0.068),
                    (-0.568, 0.689, 0.077),
                    (0.404, 0.705, 0.051),
                    (0.873, 0.812, 0.059),
                    (1.417, 0.838, 0.062),
                    (1.789, 0.863, 0.021),
                ],
                0.069,
                WHEAT,
                0.012,
            )
            for i in range(4):
                beam(
                    flank(f, -0.885 + i * 0.068, 0.811),
                    flank(f, -0.93 + i * 0.068, 0.684),
                    0.026,
                    CHROME,
                    0.005,
                )
            with at((0.411, 0.952, 1.033)):
                box(O, (0.768, 0.419, 0.168), saddle, 0.081, k=2)
                box(
                    (-0.013, 0.019, 0.073),
                    (0.708, 0.274, 0.066),
                    tint(saddle, BEAD, 0.126),
                    0.028,
                )
                for t in sides:
                    box(
                        (t * 0.201, 0.006, 0.057), (0.06, 0.397, 0.123), "572421", 0.022
                    )
            tube(
                [
                    upper(f, 0.617, -2.038),
                    upper(f, 0.492, -1.475),
                    upper(f, 0.443, -1.016),
                ],
                0.017,
                tint(car.c, WHEAT, 0.347),
                n=7,
            )
    box((0, -0.048, 0.711), (0.166, 1.124, 0.188), saddle, 0.05, k=2)
    tube(
        [(0, -0.232, 0.738), (0, -0.241, 0.81), (0, -0.201, 0.929)], 0.017, NICKEL, n=8
    )
    ell((0, -0.201, 0.929), 0.055, BINNACLE, n=11, m=6)
    wheel = (-0.363, -0.436, 1.019)
    stick((-0.364, -0.713, 0.912), wheel, 0.031, SEAL, n=10)
    pilot_wheel(wheel)
    # Rounded heat-bent screen framed with polished metal.
    with at((0, -0.761, 1.306), rot=(-0.413, 0, 0)):
        flat_panel(O, 1.532, 0.569, 0.029, 0.103, TINT, F, n=5)
        gasket(O, 1.529, 0.563, 0.108, 0.028, CHROME, n=5, k=9)
        for s in sides:
            beam(
                (s * 0.753, 0, -0.231), (s * 0.795, 0.043, -0.383), 0.062, CHROME, 0.011
            )
        tube(
            [(0.096, 0, 0.264), (0.095, 0.014, 0.217), (0.091, 0.169, 0.209)],
            0.012,
            CHROME,
            n=8,
        )
        flat_panel((0.09, 0.165, 0.207), 0.256, 0.096, 0.039, 0.049, BINNACLE, Y)
        flat_panel((0.09, 0.19, 0.207), 0.223, 0.077, 0.02, 0.035, MIRROR, Y)
    with at(upper(f, 0, -1.744)):
        press(
            O,
            [
                (-0.048, 0.598, 0.671, 0.11),
                (0.093, 0.486, 0.539, 0.094),
                (0.112, 0.439, 0.467, 0.085),
            ],
            car.c,
        )
        flat_panel((0, -0.299, 0.04), 0.366, 0.069, 0.066, 0.026, BINNACLE)
        tube(
            [
                (-0.164, -0.328, 0.021),
                (-0.119, -0.331, 0.061),
                (0.12, -0.331, 0.061),
                (0.167, -0.329, 0.02),
            ],
            0.012,
            CHROME,
            n=7,
        )
    with at((0, -2.283, 0.842)):
        ell(O, (0.079, 0.043, 0.071), car.c, n=13, m=6)
        leafbud((0, -0.024, 0.059), 0.116, "579750", rot=(0.871, 0, -1.227))
    edit(
        "Open a true footwell below the swept glass screen. Detail the Orchard roadster with a walnut instrument panel, wood-rim wheel, honey fluted seats, bonnet scoop and spoked wire hubs."
    )


def rear_spare(p, rad, width, color, cover=False):
    with at(p):
        cyl((0, -width * 0.646, 0), rad * 0.274, width * 0.612, iron, Y, n=13, b=0.011)
        with at(rot=(0, 0, P / 2)):
            radial(rad, width, color, "cap" if cover else "trail")
            if cover:
                lathe(
                    O,
                    [
                        (rad * 0.888, width * 0.216),
                        (rad * 0.911, width * 0.365),
                        (rad * 0.838, width * 0.557),
                        (rad * 0.689, width * 0.726),
                        (0.083, width * 0.747),
                    ],
                    color,
                    21,
                    X,
                )
                ring((width * 0.661, 0, 0), rad * 0.779, 0.017, BEAD, X, n=21, k=6)
                cyl((width * 0.742, 0, 0), rad * 0.327, 0.027, CHROME, X, n=13, b=0.01)


def bubble():
    car = Car(
        1157,
        1.533,
        -1.327,
        1.229,
        -0.703,
        0.662,
        0.264,
        0.168,
        1.032,
        0.66,
        "ab99d9",
        "fff7d8",
        CHROME,
        "a591c5",
        "cap",
        -0.978,
        0.928,
        0.281,
        0.291,
        0.411,
        0.166,
        0.101,
        0.157,
        0.112,
        0.13,
        (),
    )
    f = base11(car)
    for s in sides:
        with at(scale=(s, 1, 1)):
            # Curled chrome flourish on either flank.
            wrap(
                f,
                [
                    (-0.903, 0.694, 0.013),
                    (-0.561, 0.753, 0.047),
                    (-0.338, 0.706, 0.074),
                    (0.113, 0.567, 0.12),
                    (0.373, 0.68, 0.071),
                    (0.701, 0.725, 0.027),
                ],
                0.067,
                BEAD,
                0.016,
            )
            tube(
                [
                    flank(f, y, z, 0.015)
                    for y, z in [
                        (-0.871, 0.681),
                        (-0.587, 0.723),
                        (-0.267, 0.614),
                        (-0.112, 0.541),
                        (0.141, 0.493),
                        (0.31, 0.552),
                        (0.489, 0.658),
                    ]
                    if not (y < -0.5 and z < 0.619)
                ],
                0.014,
                CHROME,
                n=7,
            )
            ell(
                (0.146, car.nose - 0.013, 0.742),
                (0.051, 0.032, 0.038),
                tone(car.c, 0.35),
                n=11,
                m=6,
            )
    # Small air grille curves under the stamped oval badge.
    for j in range(3):
        z = 0.516 + 0.054 * j
        pts = [
            (x, car.nose - 0.011, z + 0.06 * (x / 0.333) ** 2) for x in row(7, 0.082)
        ]
        tube(pts, 0.019, BINNACLE, n=7)
    with at((0, car.nose - 0.022, 0.865)):
        disk(O, 0.093, 0.053, CHROME, n=13)
        disk((0, -0.024, 0), 0.062, 0.029, car.c, n=13)
        star((0, -0.041, 0), 0.048, WHEAT, 0.013, 4, 0.414)
    rear_spare((0, car.tail + 0.123, 0.716), 0.273, 0.18, car.c, True)
    with at((0, 0.074, car.top + car.camber)):
        cyl(O, 0.051, 0.09, CHROME, n=11)
        stick((0, 0, 0.037), (0, 0.086, 0.342), 0.012, iron, 0.008, n=7)
        ell((0, 0.086, 0.341), (0.074, 0.071, 0.076), "Jf66e4a", n=13, m=8)
    edit(
        "Push the microcar roof into a domed bubble with pearl trim, a matching cover on the rear spare, little curved bonnet vents and a cherry-red aerial ball."
    )


def ridge():
    car = Car(
        1158,
        2.012,
        -2.319,
        2.365,
        -1.41,
        1.48,
        0.427,
        0.3,
        1.224,
        0.734,
        "557338",
        "667f3f",
        SEAL,
        "caad6f",
        "trail",
        -1.143,
        2.148,
        0.331,
        0.108,
        0.207,
        0.136,
        0.047,
        0.078,
        0.084,
        0.11,
        (0.322, 0.663),
    )
    f = base11(car, 1)
    for s in sides:
        with at(scale=(s, 1, 1)):
            for y in car.axes:
                arch_band(0.989, y, 0.427, 0.52, SEAL, 0.047, 0.062, None, 0.093)
            wrap(
                f,
                [
                    (-2.156, 1.068, 0.041),
                    (-1.458, 1.031, 0.041),
                    (-0.939, 0.937, 0.094),
                    (-0.756, 0.889, 0.092),
                    (0.589, 0.89, 0.091),
                    (1.47, 1.023, 0.042),
                    (1.98, 1.093, 0.021),
                ],
                0.085,
                "d2af5b",
                0.023,
            )
            box((0.981, -0.019, 0.371), (0.234, 1.732, 0.087), SEAL, 0.028)
            for y in row(11, 0.144):
                box((1.033, y, 0.414), (0.082, 0.039, 0.013), NICKEL, 0.005)
            for i in range(2):
                for z in (0.615, 1.037):
                    box(
                        (0.996, -0.858 + i * 1.095, z),
                        (0.053, 0.099, 0.087),
                        BINNACLE,
                        0.019,
                    )
            for j in range(4):
                box(
                    flank(f, 2.002 - j * 0.092, 1.099),
                    (0.027, 0.037, 0.121),
                    BINNACLE,
                    0.009,
                    rot=(0.288, 0, 0),
                )
    rear_spare((-0.173, car.tail + 0.176, 0.974), 0.412, 0.292, car.rim)
    guard((0, car.nose - 0.189, 0.471), 1.183, 0.657)
    with at((0, 0.682, car.top + car.camber)):
        luggage_rack(1.518, 2.373, 8, iron)
        beam((-0.628, -1.108, 0.137), (0.628, -1.108, 0.137), 0.067, iron, 0.011)
        for x in row(4, 0.307):
            box((x, -1.108, 0.207), (0.051, 0.071, 0.191), iron, 0.009)
            spot((x, -1.12, 0.272), 0.124, WALL, "ffdd6f")
    for x in (0.372, 0.662):
        tube(
            [
                (x, 2.276, 0.547),
                (x, 2.422, 0.526),
                (x, 2.542, 0.593),
                (x, 2.556, 1.8),
                (x, 2.446, 1.969),
                (x, 2.29, 2.033),
                (x, 2.031, 2.028),
                (x, 1.939, 1.942),
            ],
            0.037,
            CHROME,
            n=8,
        )
    for z in row(5, 0.246):
        beam((0.366, 2.545, 1.211 + z), (0.667, 2.545, 1.211 + z), 0.039, SEAL, 0.008)
    edit(
        "Raise the Ridge truck on block-tread tyres with wide flares and aluminium steps. Carry a full-size spare beside a ladder to the timber roof deck and four rally lamps."
    )


def wedding():
    from handprops import rosebud
    from jubilee import ribbons

    car = Car(
        1159,
        2.071,
        -3.587,
        3.222,
        -2.456,
        2.279,
        0.39,
        0.235,
        1.115,
        0.526,
        "fff2d8",
        "fff7ee",
        CHROME,
        "f1dbc9",
        "white",
        -2.19,
        2.164,
        0.426,
        0.417,
        0.251,
        0.161,
        0.067,
        0.118,
        0.136,
        0.147,
        (0.26, 0.51, 0.763),
    )
    f = base11(car, 2)
    art = Print("faf0d6", 256, 112)
    art.rect("b64e48", 50, 50, 99, 99, 6)
    art.rect("fff1d3", 50, 50, 95, 91, 5)
    art.text("be3a49", "JUST", 50, 71, 41, 26, track=1.85)
    art.text("743d35", "MARRIED", 51, 34, 87, 34, track=1.887, slant=0.133)
    for s in sides:
        with at(scale=(s, 1, 1)):
            wrap(
                f,
                [
                    (-3.373, 0.889, 0.011),
                    (-2.446, 0.902, 0.031),
                    (-1.944, 0.819, 0.051),
                    (0.01, 0.806, 0.047),
                    (1.788, 0.817, 0.052),
                    (2.26, 0.898, 0.032),
                    (2.862, 0.935, 0.023),
                ],
                0.05,
                brass,
                0.013,
            )
            for j in (0, 1):
                stripe = []
                for k in range(14):
                    t = k / 13
                    x = 0.018 + 0.791 * t + 0.078 * j * (0.7 + t)
                    y = -3.341 + t * (1.288 + 0.125 * j)
                    stripe.append(upper(f, x, y, 0.017 + 0.015 * j))
                strip(
                    stripe,
                    0.131 if j == 0 else 0.046,
                    0.023,
                    "Ff67185" if j == 0 else "Ffbb9be",
                    X,
                )
            with at(flank(f, -2.048, 1.064)):
                ribbons(
                    (0.084, 0.131, -0.081), rot=(0, 0, P * 0.56), scale=0.488, tail=0.71
                )
                leafbud((0.079, 0.117, -0.073), 0.176, "5b984b", rot=(0.169, 0, -0.517))
    p = upper(f, 0, -3.218)
    with at(p):
        for j in range(8):
            leafbud(
                (0, 0, 0.083),
                0.433,
                "62904c" if j % 2 else "377153",
                rot=(0.127 + (j % 3) * 0.189, 0, T * j / 8),
            )
        ell((0, 0, 0.063), (0.244, 0.161, 0.084), "50723c", n=14, m=7)
        for j, (x, y, z, c, r) in enumerate(
            [
                (0, 0.037, 0.224, "ed4470", 0.156),
                (-0.173, 0.014, 0.167, "ff8a98", 0.122),
                (0.176, 0.029, 0.182, "f24a69", 0.119),
                (0, -0.116, 0.164, "ff9693", 0.094),
            ]
        ):
            rosebud((x, y, z), c, (y * 1.64, x * 1.89, 0.859 * j), r)
        ribbons((0, -0.187, 0.097), scale=0.526, tail=0.765)
    with at((0, car.tail + 0.093, 0.868), (0, 0, P)):
        box((0, 0.065, 0), (0.71, 0.131, 0.242), BEAD, 0.027)
        plate(O, 0.947, 0.371, 0.059, 0.057, "cc625a")
    # The rear knot is clear of the bumper. Each string gets a different
    # azimuth and length so the cans read separately at road speed.
    cyl((0, car.tail + 0.251, 0.33), 0.0095, 0.386, brass, X, b=0.001, n=16)
    for s in sides:
        beam(
            (s * 0.179, car.tail - 0.119, 0.432),
            (s * 0.179, car.tail + 0.254, 0.332),
            0.024,
            brass,
            0.006,
        )
    for j in range(3):
        x = (j - 1) * 0.117
        p = (x, car.tail + 0.251, 0.33)
        with limb("Tin" + str(j + 1), p, "x", [-1, 11]):
            with at(p):
                h = (j - 1) * 0.231
                y = [0.834, 1.117, 0.947][j]
                a = (h, y, -0.198)
                lathe(
                    O,
                    [
                        (0.01045, -0.004),
                        (0.013, -0.009),
                        (0.022, -0.009),
                        (0.027, -0.005),
                        (0.027, 0.005),
                        (0.022, 0.009),
                        (0.013, 0.009),
                        (0.01045, 0.004),
                    ],
                    brass,
                    16,
                    X,
                    False,
                    True,
                )
                tube(
                    [
                        (0, 0.022, 0),
                        (h * 0.258, y * 0.149, -0.051),
                        (h * 0.612, y * 0.489, -0.144),
                        a,
                    ],
                    0.012,
                    "Ff5bd7e",
                    n=6,
                )
                with at(a, rot=(-1.541, 0, -h * 0.96)):
                    turned(
                        O,
                        [
                            (0.086, -0.017),
                            (0.094, 0.013),
                            (0.09, 0.162),
                            (0.098, 0.198),
                            (0.084, 0.204),
                            (0.081, 0.184),
                            (0.079, 0.01),
                        ],
                        CHROME,
                        n=13,
                    )
                    ring((0, 0, 0.028), 0.093, 0.008, brass, n=13, k=6)
                    ring((0, 0, 0.167), 0.093, 0.008, NICKEL, n=13, k=6)
                    cyl((0, 0, 0.104), 0.092, 0.049, "dc5871", n=13, b=0.004)
    pose_set("rattle", ["Tin1", "Tin2", "Tin3"])
    edit(
        "Tie a rose corsage and satin ribbons to the long ivory limousine. Letter the JUST MARRIED rear plaque and suspend three individually animated tin cans behind the bumper."
    )
