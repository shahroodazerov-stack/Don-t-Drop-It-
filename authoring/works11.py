"""Cab-over trucks and the working equipment on their chassis."""

from coach11 import *


def crew(ident):
    i = ident - 1170
    paints = [
        "ce3233",
        "188b94",
        "91b945",
        "e7802b",
        "204e75",
        "fab431",
        "26785d",
        "fff4de",
        "c33a27",
        "1e5141",
    ]
    tops = [
        "cf302b",
        WHEAT,
        "387757",
        WHEAT,
        WHEAT,
        "ed821c",
        "fee3ad",
        "4388b7",
        "e27020",
        "d8ac71",
    ]
    radii = [0.46, 0.365, 0.488, 0.503, 0.49, 0.427, 0.455, 0.42, 0.5, 0.513]
    length = [7.61, 4.347, 7.581, 7.631, 7.951, 6.417, 7.893, 5.992, 5.897, 8.963][i]
    cab = [2.21, 1.625, 1.944, 1.976, 1.968, 1.936, 2.028, 1.826, 2.089, 1.997][i]
    width = 2.301 if i not in (1, 5, 7) else 1.982 if i == 1 else 2.121
    w = 0.329 if i != 1 else 0.274
    r = radii[i]
    h = 2 * r + 0.137 + (1.916 if i != 1 else 1.641)
    dual = i in (0, 2, 3, 4, 6, 9)
    v = Coach(
        ident,
        width,
        length,
        r,
        h,
        paints[i],
        tops[i],
        cab * 0.607,
        1.036 if dual else 0.901,
        w,
        BEAD,
        0.103,
        cab,
        h - 1.122,
        0.161,
        "lug" if i in (8, 9) else "deep",
    )
    if dual:
        v.axles.insert(1, v.axles[-1] - (2 * r + 0.314))
    v.low = v.deck - 0.414
    v.waist = v.z - 1.131
    v.edge = CHROME if i in (0, 4, 6, 9) else BINNACLE
    return v


def frame(v):
    r = v.r
    a, b = v.a, v.b
    x = v.x
    low = v.deck - 0.137
    wheels(v.width, a, b, v.axles, r, v.tire, v.rim, v.kind)
    for s in sides:
        with at(scale=(s, 1, 1)):
            box(
                (x * 0.479, 0.5 * (a + b), r * 1.562),
                (0.157, b - a - 0.118, r * 0.997),
                iron,
                0.034,
            )
            for j, y in enumerate(v.axles):
                c = v.color if j == 0 else IRON11
                arch_band(x - 0.031, y, r, r + 0.065, c, 0.063, 0.064, SEAL, 0.431)
                # Rubber splash strip hangs behind the wheel.
                box(
                    (x - 0.167, y + r + 0.091, r * 0.741),
                    (0.364, 0.036, r * 0.941),
                    SEAL,
                    0.019,
                )
                box(
                    (x - 0.149, y + r + 0.117, r * 0.442),
                    (0.264, 0.024, 0.043),
                    NICKEL,
                    0.008,
                )
            # Fluted running boards beneath the driver door.
            u = v.axles[0] - r - 0.124
            gap = u - a - 0.2
            for j in range(2):
                box(
                    (
                        x - 0.18 + 0.017 * j,
                        a + 0.203 + gap / 2,
                        v.deck - 0.328 + j * 0.158,
                    ),
                    (0.437, gap, 0.066),
                    CHROME,
                    0.017,
                )
                for i in row(3, gap * 0.236):
                    box(
                        (x - 0.064, a + 0.18 + gap / 2 + i, v.deck - 0.296 + j * 0.158),
                        (0.141, 0.032, 0.019),
                        SEAL,
                        0.007,
                    )
            # Strapped fuel tank between axles.
            u, vv = v.end + 0.071, v.axles[1] - r - 0.208
            d = min(vv - u, 1.398)
            h = low - 0.238
            with at((x - 0.284, u + d * 0.5, h)):
                box(O, (0.489, d, 0.458), iron, 0.091, k=2)
                for y in sides:
                    box((0.012, y * d * 0.307, 0), (0.501, 0.061, 0.471), NICKEL, 0.023)
                cyl((0.243, -0.097, 0.061), 0.081, 0.069, v.edge, X, b=0.014, n=13)
                cyl((0.273, -0.096, 0.061), 0.064, 0.028, SEAL, X, b=0.009, n=10)
                if vv - u - d > 0.373:
                    box(
                        (-0.049, (vv - u) * 0.5 + 0.097, 0),
                        (0.465, vv - u - d - 0.366, 0.381),
                        tone(v.color, 0.823),
                        0.04,
                    )
                    box(
                        (-0.054, (vv - u) * 0.5 + 0.097, 0.199),
                        (0.321, 0.262, 0.168),
                        gun,
                        0.019,
                    )
            for y in row(4, v.span * 0.263):
                disk(
                    (x, v.mid + y, v.deck - 0.067),
                    0.041,
                    0.047,
                    AMBER,
                    X,
                    b=0.009,
                    n=11,
                )
    # The chassis surface sits 3 cm above the rolling envelope.
    box(
        (0, 0.5 * (a + b), v.deck - 0.054),
        (v.width, b - a - 0.077, 0.11),
        tone(v.color, 0.776),
        0.029,
    )
    box(
        (0, v.mid, v.deck + 0.008),
        (v.width - 0.227, v.span - 0.227, 0.034),
        iron,
        0.014,
    )
    for y in row(5, (b - a) * 0.172):
        box(
            (0, (a + b) * 0.5 + y, low + 0.056),
            (v.width - 0.421, 0.112, 0.063),
            iron,
            0.016,
        )
    box(
        (0, a + 0.066, v.deck - 0.294),
        (v.width + 0.015, 0.318, 0.311),
        v.edge,
        0.061,
        k=2,
    )
    box((0, a + 0.058, v.deck - 0.127), (v.width - 0.233, 0.227, 0.213), v.color, 0.034)
    box((0, b - 0.093, v.deck - 0.278), (v.width - 0.066, 0.213, 0.231), iron, 0.038)
    for s in sides:
        with at(scale=(s, 1, 1)):
            ring(
                (x * 0.584, a - 0.094, v.deck - 0.343), 0.076, 0.022, iron, F, n=13, k=6
            )
            box(
                (x * 0.651, b - 0.097, v.deck - 0.181),
                (0.083, 0.121, 0.194),
                iron,
                0.019,
            )
            taillight((x * 0.772, b + 0.029, v.deck - 0.279), w=0.302, h=0.154)
    numberboard((0, b + 0.031, v.deck - 0.256), v.id)
    bounds_body(
        (0, (a + b) * 0.5, (v.deck + v.sill) * 0.5),
        (v.width - 0.035, v.length, v.deck - v.sill),
    )


IRON11 = "M444756"


def cab_over(v, emergency=False):
    frame(v)
    a, x = v.a, v.x
    b = v.end
    h = v.z
    w = v.width
    u = v.waist
    z = v.deck
    rake = 0.142
    d = b - a
    y = 0.5 * (a + b)
    c = v.color
    press(
        (0, y, 0),
        [
            (z - 0.126, w - 0.141, d - 0.082, 0.121),
            (z + 0.043, w, d, 0.181),
            (u - 0.112, w + 0.009, d + 0.029, 0.181),
            (u - 0.003, w, d + 0.011, 0.18),
            (u + 0.047, w - 0.094, d - 0.063, 0.197),
        ],
        c,
        n=4,
    )
    press(
        (0, y + 0.054, 0),
        [
            (u - 0.049, w - 0.113, d - 0.144, 0.14),
            (u + 0.071, w - 0.157, d - 0.204, 0.126),
        ],
        "363948",
        n=3,
    )
    box((0, b - 0.056, 0.5 * (u + h)), (w - 0.184, 0.107, h - u + 0.062), c, 0.021)
    pane(
        (0, b - 0.004, u + 0.596), w * 0.641, 0.481, 0.081, iron, rot=(0, 0, P), shine=0
    )
    box((0, a + 0.31, u + 0.052), (w - 0.178, 0.421, 0.206), BINNACLE, 0.053)
    pilot_wheel((-0.502, a + 0.614, u + 0.193), r=0.184, c=SEAL, m=iron, angle=1.946)
    stick(
        (-0.513, a + 0.347, u + 0.042), (-0.502, a + 0.609, u + 0.191), 0.037, iron, n=9
    )
    box((0, a + 0.517, u + 0.064), (0.277, 0.11, 0.174), iron, 0.044)
    for s in sides:
        with at(scale=(s, 1, 1)):
            deck_seat(0.523, b - 0.491, u + 0.006, min(0.657, w * 0.314), "F835849")
            socket("Seat" + sign(s), (0.523, b - 0.501, u + 0.489))
            beam(
                (x - 0.084, a + 0.119, u - 0.041),
                (x - 0.137, a + 0.119 + rake, h - 0.021),
                (0.119, 0.141),
                c,
                0.022,
            )
            beam(
                (x - 0.053, b - 0.092, u - 0.041),
                (x - 0.069, b - 0.063, h - 0.054),
                (0.137, 0.193),
                c,
                0.026,
            )
            p = ((x - 0.092), a + 0.311, u + 0.061)
            path = [
                p,
                (x - 0.097, b - 0.083, u + 0.06),
                (x - 0.106, b - 0.076, h - 0.079),
                (x - 0.108, a + 0.333, h - 0.079),
                (x - 0.106, a + 0.238, u + 0.098),
            ]
            tube(path, 0.033, SEAL, n=8, loop=True)
            # Unbroken transparent safety glass.
            with at(rot=SIDE):
                poly(
                    [
                        (a + 0.294, u + 0.059),
                        (b - 0.086, u + 0.059),
                        (b - 0.086, h - 0.079),
                        (a + 0.327, h - 0.079),
                        (a + 0.223, u + 0.081),
                    ],
                    x - 0.102,
                    0.019,
                    TINT,
                )
            beam(
                (x - 0.099, a + 0.68, u + 0.057),
                (x - 0.104, a + 0.734, h - 0.091),
                0.031,
                iron,
                0.004,
            )
            # Polished door latch with a thumb recess.
            box(
                (x - 0.01, b - 0.296, u - 0.129),
                (0.067, 0.236, 0.074),
                tone(c, 0.625),
                0.026,
            )
            box((x + 0.021, b - 0.317, u - 0.116), (0.04, 0.216, 0.039), CHROME, 0.017)
            tube(
                [
                    (x - 0.011, b - 0.176, u + 0.001),
                    (x + 0.003, b - 0.199, z + 0.151),
                    (x - 0.016, b - 0.241, z + 0.067),
                    (x - 0.01, a + 0.291, z + 0.049),
                    (x - 0.006, a + 0.238, u - 0.021),
                ],
                0.012,
                tone(c, 0.556),
                n=6,
            )
            stalk((x - 0.064, a + 0.408, u + 0.191), BINNACLE, 0.984, True)
            # Forward reflectors and marker lights over the windscreen.
            flat_panel(
                (x * 0.693, a + 0.144, h - 0.092), 0.174, 0.066, 0.132, 0.031, AMBER
            )
    # Windshield below a shallow visor, with the road reflected at the base.
    wind_h = h - u - 0.178
    p = (0, a + 0.077 + rake * 0.5, u + 0.053 + wind_h * 0.5)
    with at(p, rot=(-atan(rake / wind_h), 0, 0)):
        flat_panel(O, w - 0.249, wind_h + 0.051, 0.018, 0.082, TINT)
        gasket(O, w - 0.233, wind_h + 0.031, 0.081, 0.041, SEAL, F, n=3, k=7)
        if v.id in (1170, 1176, 1178):
            box(O, (0.054, 0.087, wind_h + 0.081), NICKEL, 0.013)
        for s in sides:
            u0 = s * x * 0.431
            zz = -wind_h * 0.5
            stick(
                (u0, 0.001, zz - 0.024),
                (u0 + 0.113, -0.054, zz + 0.116),
                0.015,
                iron,
                n=8,
            )
            beam(
                (u0 - 0.062, -0.054, zz + 0.061),
                (u0 + 0.36, -0.054, zz + 0.209),
                0.026,
                SEAL,
                0.007,
            )
    box((0, a + 0.229, h - 0.095), (w - 0.069, 0.311, 0.131), c, 0.042)
    coach_roof(v, start=a + 0.162, finish=b + 0.009, spin=True)
    wear_face(v, a - 0.037, u - 0.31, u, h)
    if emergency:
        service_light((0, a + 0.699, h + 0.092), 1.699, ("Xec452b", "Xff6336"))
        note(emergency="fire")
    elif v.id in (1171, 1172, 1175, 1177, 1178):
        beacon((-0.73, y, h + 0.082), "Eff991a", 0.141)
        note(emergency="works")
    bounds_body((0, y, (z + h) * 0.5), (w - 0.026, d - 0.011, h - z + 0.077))


def hazard_band(p, w, h=0.141, slope=0.487, cols=("e65932", "fff2c2")):
    with at(p):
        flat_panel(O, w, h, 0.041, 0.012, cols[1])
        n = max(2, round(w / (h * 1.452)))
        stripe = w / n
        for x in row(n, stripe):
            poly(
                [
                    (x - stripe * 0.465, -h * 0.452),
                    (x - 0.02 * stripe, -h * 0.452),
                    (x + stripe * 0.465, h * 0.452),
                    (x + 0.02 * stripe, h * 0.452),
                ],
                0.024,
                0.014,
                cols[0],
                F,
            )


def locker(p, w, h, shade=iron, panels=8):
    with at(p):
        flat_panel(O, w, h, 0.096, 0.071, shade)
        flat_panel((0, -0.053, 0.014), w - 0.068, h - 0.106, 0.036, 0.047, "788797")
        gap = (h - 0.161) / panels
        for z in row(panels, gap):
            box((0, -0.074, z + 0.027), (w - 0.116, 0.023, gap * 0.854), NICKEL, 0.008)
        box((0, -0.106, -h * 0.335), (w * 0.452, 0.065, 0.072), BINNACLE, 0.019)
        box((0, -0.151, -h * 0.334), (w * 0.37, 0.039, 0.027), CHROME, 0.01)


def pump_panel(v):
    z = v.deck
    y = v.mid + 0.046
    d = v.span - 0.166
    x = v.x
    r = v.color
    press(
        (0, y, z),
        [
            (0.016, v.width - 0.043, d - 0.026, 0.098),
            (0.114, v.width + 0.031, d, 0.087),
            (1.372, v.width + 0.032, d, 0.103),
            (1.492, v.width - 0.047, d - 0.042, 0.133),
        ],
        r,
    )
    box((0, y, z + 1.49), (v.width - 0.17, d - 0.291, 0.058), NICKEL, 0.023)
    for s in sides:
        with at(scale=(s, 1, 1)):
            for q in row(3, d * 0.31):
                with at((x + 0.013, y + q, z + 0.93), rot=(0, 0, P / 2)):
                    locker(O, 1.458, 0.883)
            for i, t in enumerate(row(4, 0.426)):
                cyl((x + 0.021, y + t, z + 0.199), 0.131, 0.173, iron, X, b=0.017, n=12)
                cyl(
                    (x + 0.147, y + t, z + 0.199),
                    0.099,
                    0.161,
                    CHROME,
                    X,
                    b=0.013,
                    n=12,
                )
                cyl(
                    (x + 0.224, y + t, z + 0.199),
                    0.058,
                    0.054,
                    "e6bd73",
                    X,
                    b=0.011,
                    n=8,
                )
                ell(
                    (x + 0.249, y + t, z + 0.199),
                    (0.031, 0.019, 0.087),
                    brass,
                    (0.71, 0, 0),
                    n=7,
                    m=4,
                )
            box((x + 0.014, y, z + 0.406), (0.061, d - 0.124, 0.107), BEAD, 0.026)
            box((x + 0.014, y, z + 1.431), (0.054, d - 0.174, 0.039), BEAD, 0.014)
            box((x + 0.007, v.a + 0.897, z + 0.144), (0.038, 1.524, 0.094), BEAD, 0.011)
            for q in (v.end + 0.213, v.b - 0.179):
                box((x + 0.043, q, z + 1.302), (0.093, 0.139, 0.133), "Xdc463d", 0.027)
            for q in row(2, 3.288):
                box((x + 0.081, y + q, z + 0.217), (0.246, 0.689, 0.241), SEAL, 0.027)
                flat_panel(
                    (x + 0.204, y + q, z + 0.217), 0.186, 0.599, 0.029, 0.028, CHROME, X
                )
    with at((0, v.b - 0.013, z + 0.853), rot=(0, 0, P)):
        locker(O, 1.667, 1.081, iron, 10)
        box((0, 0.009, -0.692), (1.755, 0.173, 0.189), IRON11, 0.011)
        hazard_band((0, -0.086, -0.692), 1.733, 0.177)
    for s in sides:
        box((s * 0.977, v.b - 0.014, z + 1.192), (0.141, 0.16, 0.361), "Xfb5331", 0.039)
    art = Print("be2a2a", 128)
    art.disk(BEAD, 50, 50, 49)
    art.disk("c73027", 50, 50, 44)
    art.text(BEAD, "8", 50, 51, 43, 64)
    for s in sides:
        wall_sign(v, s, v.a + 0.759, z + 0.47, 0.386, 0.386, BEAD, r=0.19)
    for x0 in row(3, 0.651):
        with at((x0, v.end + 0.791, z + 1.524)):
            flat_panel(O, 0.542, 0.956, 0.035, 0.077, IRON11, Z, n=3)
            for i, h in enumerate(row(4, 0.083)):
                gasket(
                    (0, 0, 0.039),
                    0.451 - h,
                    0.796 - h,
                    0.187 - h * 0.517,
                    0.031,
                    BEAD if i % 2 else brass,
                    Z,
                    n=5,
                    k=7,
                )
    bounds_body((0, y, z + 0.75), (v.width, d, 1.504))
    edit(
        "Cut six roller lockers and two banks of brass couplings into engine eight. Tuck the stabiliser feet into pockets below the white waistline and frame the hose bay with lamps."
    )


def lift_cage(p, w, d, c, edge=BEAD, signage=True):
    with at(p):
        press(
            O,
            [
                (0, w - 0.063, d - 0.067, 0.079),
                (0.041, w, d, 0.091),
                (0.338, w, d, 0.076),
                (0.392, w + 0.026, d + 0.021, 0.089),
            ],
            c,
            n=3,
        )
        flat_panel((0, 0, 0.39), w - 0.101, d - 0.072, 0.041, 0.073, BINNACLE, Z, n=3)
        for s in sides:
            for t in sides:
                beam(
                    (s * (w * 0.5 - 0.077), t * (d * 0.5 - 0.07), 0.323),
                    (s * (w * 0.5 - 0.077), t * (d * 0.5 - 0.07), 0.728),
                    0.047,
                    edge,
                    0.011,
                )
        for z in (0.411, 0.694):
            gasket((0, 0, z), w - 0.094, d - 0.099, 0.108, 0.029, edge, Z, n=3, k=8)
        if signage:
            hazard_band((0, -d * 0.5, 0.221), w - 0.223, 0.161)
        socket("Platform", (0, 0, 0.418))
        bounds_body((0, 0, 0.194), (w, d, 0.371), key=source.model.active.name)


def truss(p, q, w, h, m, cols):
    # Open truss, quarter-width sliding stage and handrail.
    v = V(q) - V(p)
    for s in sides:
        with at(scale=(s, 1, 1)):
            x = w * 0.5
            u = V((x, 0, 0))
            for z in (0, h):
                t = u + V((0, 0, z))
                beam(V(p) + t, V(q) + t, (0.059, 0.068), cols[0], 0.011)
            for j in range(2 * m):
                a = V(p) + v * (j / (2 * m)) + u
                b = V(p) + v * ((j + 1) / (2 * m)) + u
                stick(
                    a + V((0, 0, h * (j % 2))),
                    b + V((0, 0, h * ((j + 1) % 2))),
                    0.019,
                    cols[1],
                    n=7,
                )
    for j in range(2 * m + 1):
        a = V(p) + v * (j / (2 * m))
        cyl(a, 0.024, w + 0.011, cols[1], X, b=0.005, n=9)


def turntable(p, r, c):
    with at(p):
        turned(
            O,
            [
                (r * 0.773, -0.208),
                (r, -0.094),
                (r, -0.047),
                (r * 0.918, -0.019),
                (r * 0.913, -0.001),
            ],
            iron,
            n=22,
        )
        cyl((0, 0, -0.108), r * 0.989, 0.048, NICKEL, b=0.012, n=22)


def rotor_stand(p, r, c, h):
    with at(p):
        turned(
            O,
            [
                (r * 0.903, 0.0005),
                (r, 0.021),
                (r, 0.143),
                (r * 0.821, 0.201),
                (r * 0.738, 0.243),
            ],
            c,
            n=22,
        )
        for a, b in circle(10):
            cyl((a * r * 0.916, b * r * 0.916, 0.166), 0.033, 0.051, brass, n=6, b=0)


def fire(v):
    cab_over(v, True)
    pump_panel(v)
    y = v.mid + 0.726
    base = v.deck + 1.696
    p = (0, y, base)
    turntable(p, 0.729, v.color)
    with limb("Turntable", p, "y", [-112, 112]):
        rotor_stand(p, 0.722, v.color, 0.26)
        h = 3.462
        for s in sides:
            box((s * 0.543, y, h - 0.204), (0.163, 0.527, 0.711), v.color, 0.061, k=2)
            cyl((s * 0.618, y, h), 0.169, 0.144, NICKEL, X, b=0.018, n=13)
            cyl((s * 0.704, y, h), 0.081, 0.062, BINNACLE, X, b=0.012, n=12)
        joint = (0, y, h)
        q = (0, v.a + 0.763, 4.118)
        delta = V(q) - V(joint)
        with limb("Ladder", joint, "x", [-48, 0]):
            cyl(joint, 0.104, 0.92, iron, X, b=0.011, n=14)
            truss(joint, V(joint) + delta * 0.739, 0.784, 0.287, 7, (BEAD, NICKEL))
            # Guide shoes are fixed to the lower rail. A 2 mm gap
            # lets the narrower top truss extend past them.
            for k in (0.557, 0.706):
                for s in sides:
                    with at(V(joint) + k * delta):
                        cyl((s * 0.352, 0, 0.14), 0.058, 0.112, iron, X, b=0.007, n=11)
            with part("Extension", joint):
                oblique("Extension", delta, [0, 1.253], "slide")
                shift = V((0, 0, 0.139))
                truss(
                    V(joint) + 0.337 * delta + shift,
                    V(q) + shift,
                    0.531,
                    0.262,
                    7,
                    (NICKEL, CHROME),
                )
                tip = V(q) + shift
                cyl(tip, 0.087, 0.841, iron, X, b=0.011, n=14)
                with limb("Basket", tip, "x", [0, 48]):
                    for s in sides:
                        with at(tip):
                            x = 0.467 * s
                            cyl((x, 0, 0), 0.088, 0.09, v.color, X, b=0.011, n=13)
                            box(
                                (x, -0.134, 0.041), (0.071, 0.292, 0.107), NICKEL, 0.016
                            )
                    lift_cage(tip + V((0, -0.453, -0.118)), 1.276, 0.591, v.color)
    note(drive_ratios={"Ladder": {"Basket": -1}})
    pose_set("aerial", ["Ladder", "Extension", "Turntable"])
    edit(
        "Nest an extending truss inside the turntable ladder. Keep the hazard-striped basket level through 48 degrees of elevation and mount its floor socket inside the handrail."
    )


def sweeper(v):
    cab_over(v)
    z = v.deck
    x = v.x
    a = v.a
    y = v.mid + 0.083
    # Pinch the collector around a recessed bank of extractors.
    press(
        (0, y, z),
        [
            (0.011, v.width - 0.13, v.span - 0.274, 0.158),
            (0.112, v.width - 0.021, v.span - 0.158, 0.154),
            (0.624, v.width - 0.044, v.span - 0.169, 0.151),
            (1.139, v.width - 0.032, v.span - 0.261, 0.149, -0.012),
            (1.529, v.width - 0.131, v.span - 0.431, 0.221, 0.047),
            (1.716, v.width - 0.316, v.span - 0.837, 0.23, 0.071),
        ],
        v.color,
    )
    box((0, y, z + 1.734), (1.171, 1.026, 0.128), NICKEL, 0.052)
    for u in row(7, 0.137):
        box((u, y, z + 1.804), (0.029, 0.793, 0.041), BINNACLE, 0.011)
    for s in sides:
        with at(scale=(s, 1, 1)):
            for k in range(6):
                box(
                    (x - 0.017, y - 0.538 + 0.164 * k, z + 0.872),
                    (0.091, 0.066, 0.63),
                    BINNACLE,
                    0.016,
                    rot=(-0.312, 0, 0),
                )
            tube(
                [
                    (x - 0.14, y + 0.832, z + 0.767),
                    (x + 0.117, y + 0.482, z + 0.632),
                    (x + 0.166, y - 0.174, z + 0.182),
                    (x + 0.181, v.end + 0.104, 0.593),
                    (x + 0.135, v.end - 0.024, 0.371),
                ],
                0.136,
                SEAL,
                n=11,
            )
            for q in (0.273, 0.374, 0.502):
                cyl((x + 0.132, v.end - 0.012, q), 0.152, 0.037, NICKEL, b=0.004, n=11)
            box((x + 0.052, v.end - 0.035, 0.207), (0.396, 0.364, 0.172), IRON11, 0.039)
            # Outboard brushes sit below the nose on sprung arms.
            p = (1.121, a - 0.364, 0.146)
            beam(
                (0.538, a + 0.043, 0.543), (1.123, a - 0.363, 0.409), 0.109, iron, 0.019
            )
            cyl((p[0], p[1], 0.387), 0.111, 0.248, iron, n=13, b=0.017)
            tag = "Broom" + sign(s)
            with part(tag, p), at(p):
                motion(tag, "y")
                turned(
                    O,
                    [(0.371, 0.028), (0.361, 0.086), (0.243, 0.116), (0.102, 0.1165)],
                    "eb861e",
                    n=19,
                )
                cyl((0, 0, 0.086), 0.193, 0.057, CHROME, b=0.009, n=12)
                for j in range(21):
                    a0 = T * j / 21
                    with at(rot=(0, 0, a0)):
                        beam(
                            (0.247, 0.009, 0.056),
                            (0.389, 0.049, -0.116),
                            (0.091, 0.069),
                            SEAL if j % 4 else WALL,
                            0.009,
                        )
                cyl((0, 0, 0.043), 0.314, 0.089, WALL, b=0.017, n=17)
            pose_set("brush", [tag])
    with at((0, v.b - 0.022, z + 0.859), rot=(0, 0, P)):
        locker(O, 1.442, 0.931)
        box((0, 0.027, -0.564), (1.642, 0.159, 0.148), IRON11, 0.012)
        hazard_band((0, -0.063, -0.564), 1.619, 0.129)
    bounds_body((0, y, z + 0.821), (v.width - 0.061, v.span - 0.261, 1.602))
    for s in sides:
        with at(
            ((v.x + 0.011) * s, v.a + 0.781, v.deck + 0.258), rot=(0, 0, s * P / 2)
        ):
            disk(O, 0.208, 0.069, WHEAT, n=15, b=0.023)
            water_drop((0, -0.039, -0.036), 0.17, "278b9d")
    edit(
        "Curve the sweeper suction cowls up to the hopper. Open six angled exhaust slots per side and splay two counter-rotating brushes into separate bunches of bristles."
    )


def access_rail(p, q, width, steps, c=CHROME):
    a, b = V(p), V(q)
    for s in sides:
        shift = V((s * width / 2, 0.0, 0.0))
        stick(a + shift, b + shift, 0.034, c, n=9)
    for j in range(steps):
        cyl(a.lerp(b, (j + 0.51) / steps), 0.027, width, c, X, n=9, b=0.003)


def water_drop(p, r, c):
    with at(p, scale=r):
        poly(
            [
                (0, 1),
                (0.457, 0.183),
                (0.552, -0.126),
                (0.513, -0.404),
                (0.211, -0.668),
                (-0.118, -0.69),
                (-0.447, -0.482),
                (-0.547, -0.221),
                (-0.491, 0.116),
            ],
            0,
            0.159,
            c,
            F,
        )
        tube(
            [
                (-0.271, -0.066, -0.141),
                (-0.237, -0.083, -0.277),
                (-0.126, -0.081, -0.399),
            ],
            0.061,
            white,
            n=6,
        )


def refuse(v):
    cab_over(v)
    green = "387754"
    y = v.b - 1.071
    front = v.end + 0.129
    length = y - front - 0.146
    mid = front + length * 0.5
    z = v.deck
    top = z + 1.991
    c = v.color
    press(
        (0, mid, z),
        [
            (0.019, v.width - 0.21, length - 0.141, 0.198),
            (0.24, v.width - 0.021, length, 0.16),
            (0.558, v.width, length, 0.176),
            (1.688, v.width - 0.029, length, 0.156),
            (1.899, v.width - 0.192, length - 0.058, 0.21),
            (2.057, v.width - 0.386, length - 0.212, 0.249),
        ],
        green,
    )
    for s in sides:
        with at(scale=(s, 1, 1)):
            x = v.x
            box((x - 0.035, mid, z + 1.118), (0.119, length - 0.208, 1.463), c, 0.043)
            for j, u in enumerate(row(5, (length - 0.479) * 0.247)):
                beam(
                    (x + 0.027, mid + u - 0.144, z + 0.342),
                    (x + 0.027, mid + u + 0.127, z + 1.882),
                    (0.077, 0.072),
                    tone(c, 1.061),
                    0.008,
                )
            box(
                (x + 0.062, mid, z + 1.419),
                (0.043, length - 0.442, 0.126),
                WHEAT,
                0.022,
            )
            box((x + 0.068, mid, z + 1.279), (0.042, length - 0.451, 0.048), BEAD, 0.01)
            box(
                (x - 0.012, mid, z + 0.268), (0.111, length - 0.15, 0.101), green, 0.013
            )
            # A round depot mark made from three short turning arrows.
            with at((x + 0.091, mid, z + 0.917), SIDE):
                cyl(O, 0.393, 0.147, "32654d", n=21, b=0.023)
                for j in range(3):
                    with at(rot=(0, 0, j * T / 3 + 0.189)):
                        pts = [
                            (-0.244, 0.068),
                            (-0.131, 0.283),
                            (0.082, 0.283),
                            (0.112, 0.329),
                            (0.242, 0.24),
                            (0.118, 0.152),
                            (0.082, 0.194),
                            (-0.065, 0.195),
                            (-0.126, 0.083),
                        ]
                        poly(pts, 0.08, 0.021, WHEAT)
            x0 = 0.994
            cyl((x0, y, top), 0.154, 0.147, green, X, b=0.016, n=16)
            cyl((x0 + 0.066, y, top), 0.093, 0.078, CHROME, X, b=0.016, n=13)
            beam((x0, y, top), (x0, y - 0.58, top - 0.266), 0.141, green, 0.023)
    with limb("Compactor", (0, y, top), "x", [0, 69]):
        pose_set("press", ["Compactor"])
        with at((0, y, top)):
            cyl(O, 0.127, 1.839, iron, X, b=0.009, n=14)
            press(
                (0, 0, -1.842),
                [
                    (0.004, 1.772, 1.079, 0.126, 0.811),
                    (0.164, 1.794, 1.296, 0.131, 0.722),
                    (0.381, 1.833, 0.99, 0.113, 0.63),
                    (0.771, 1.817, 0.741, 0.105, 0.482),
                    (1.274, 1.811, 0.657, 0.093, 0.476),
                    (1.603, 1.812, 0.587, 0.099, 0.325),
                    (1.908, 1.732, 0.304, 0.097, 0.057),
                ],
                green,
            )
            for s in sides:
                with at(scale=(s, 1, 1)):
                    tube(
                        [
                            (0.817, 0.037, 0.038),
                            (0.831, 0.335, -0.367),
                            (0.831, 0.674, -0.957),
                            (0.884, 1.031, -1.582),
                        ],
                        0.047,
                        c,
                        n=9,
                    )
                    box((0.837, 1.116, -1.621), (0.131, 0.474, 0.192), SUN, 0.024)
            with at((0, 0.978, -1.081), rot=(-0.391, 0, P)):
                flat_panel(O, 1.481, 0.693, 0.137, 0.093, iron)
                flat_panel((0, -0.074, 0), 1.347, 0.546, 0.043, 0.077, SEAL)
                for j in row(6, 0.207):
                    box((j, -0.114, 0), (0.041, 0.074, 0.539), iron, 0.006)
            box((0, 1.231, -1.691), (1.991, 0.483, 0.319), SUN, 0.047)
            with at((0, 1.473, -1.682), rot=(0, 0, P)):
                hazard_band(O, 1.809, 0.219, cols=(iron, SUN))
            bounds_body((0, 0.711, -1.452), (1.911, 1.411, 0.742), key="Compactor")
    for q in row(3, 1.138):
        box((0, mid + q, z + 2.054), (1.582, 0.042, 0.062), tone(green, 1.178), 0.018)
    bounds_body((0, mid, z + 1.037), (v.width, length, 1.992))
    edit(
        "Rib a lime packer hopper and bend a second green scoop down around its dark throat. Swing the complete rear packer and striped tray clear of the body on a pair of trunnions."
    )


def cement(v):
    cab_over(v)
    z = v.deck
    y = v.mid - 0.217
    height = z + 1.317
    p = (0, y, height)
    alpha = 0.211
    axis = V((0, cos(alpha), sin(alpha)))
    pivot = V(p)
    profile = [
        (0.301, -2.193),
        (0.576, -1.966),
        (0.897, -1.544),
        (1.033, -0.916),
        (1.048, -0.481),
        (1.03, 0.226),
        (0.914, 0.814),
        (0.703, 1.344),
        (0.451, 1.859),
        (0.414, 2.071),
        (0.436, 2.146),
        (0.416, 2.213),
    ]
    # The stripe advances around the drum as it spins. Its underside is
    # just inside the hull of the vessel, so the edge stays bonded.
    with part("Mixer", p), at(p, rot=(alpha, 0, 0)):
        oblique("Mixer", Y)
        pose_set("drum", ["Mixer"])
        lathe(O, profile, WHEAT, 32, Y)

        def radius(u):
            for (r, a), (s, b) in zip(profile, profile[1:]):
                if a <= u <= b:
                    return r + (u - a) * (s - r) / (b - a)
            raise ValueError(u)

        for start in (-1.793,):
            rows = []
            for j in range(157):
                angle = T * j / 156 * 2.933
                points = []
                for dy, bias in [
                    (-0.202, -0.029),
                    (-0.202, 0.018),
                    (0.202, 0.018),
                    (0.202, -0.029),
                ]:
                    u = start + 0.222 + 3.169 * j / 156 + dy
                    r = radius(u) + bias
                    points.append((r * cos(angle), u, -r * sin(angle)))
                rows.append(points)
            skin(rows, v.color)
        for r, u in [(0.571, -1.951), (0.451, 1.868), (0.436, 2.138)]:
            ring((0, u, 0), r, 0.047, iron, Y, n=25, k=6)
    note(drum_axis=[round(t, 6) for t in (0, sin(alpha), -cos(alpha))])
    for s in sides:
        with at(p, rot=(alpha, 0, 0)):
            u = -2.279 if s < 0 else 2.337
            r = 0.383 if s < 0 else 0.477
            cyl((0, u, 0), r, 0.17 if s < 0 else 0.245, IRON11, Y, b=0.021, n=18)
            ring((0, u, 0), r, 0.031, CHROME, Y, n=21, k=6)
        pos = pivot + axis * u
        for k in sides:
            a = pos + V((k * 0.19, 0.115 if s > 0 else 0, -0.156))
            b = V((k * 0.574, pos.y + (0.539 if s > 0 else 0.16), z + 0.021))
            beam(a, b, 0.171, v.color, 0.031)
            cyl(b, 0.119, 0.129, iron, b=0.019, n=13)
    # Charging funnel behind the pour ring and a slewing half-round trough.
    with at((0, v.b + 0.101, z + 1.763)):
        turned(
            O,
            [
                (0.207, -0.417),
                (0.211, 0.021),
                (0.258, 0.063),
                (0.464, 0.55),
                (0.481, 0.616),
                (0.392, 0.617),
                (0.182, 0.141),
                (0.147, 0.073),
                (0.147, -0.39),
            ],
            CHROME,
            n=19,
            closed=True,
        )
        ring((0, 0, 0.226), 0.322, 0.029, v.color, Z, n=17, k=7)
        stick((0, -0.791, 0.091), (0, 0.0, 0.091), 0.224, iron, n=14)
        tube(
            [(0, 0, -0.317), (0, 0.014, -0.621), (0, 0.057, -0.742)], 0.149, iron, n=11
        )
    pp = (0, v.b + 0.151, z + 0.852)
    cyl((0, pp[1], pp[2] + 0.206), 0.237, 0.224, iron, n=16, b=0.023)
    with limb("Chute", pp, "y", [-51, 53]), at(pp):
        pose_set("chute", ["Chute"])
        cyl(O, 0.261, 0.185, IRON11, n=15, b=0.019)
        rows = []
        for j in range(8):
            y = -0.041 + 0.164 * j
            z0 = 0.045 - 0.053 * j
            r = 0.293 - 0.014 * j
            rows.append(
                [
                    (r * cos(a), y, z0 - r * sin(a))
                    for a in (P * k / 12 for k in range(13))
                ]
                + [
                    ((r - 0.048) * cos(a), y, z0 - (r - 0.048) * sin(a))
                    for a in (P * k / 12 for k in range(12, -1, -1))
                ]
            )
        skin(rows, NICKEL)
        for s in sides:
            beam(
                (s * 0.287, -0.041, 0.042),
                (s * 0.192, 1.109, -0.329),
                0.068,
                v.color,
                0.009,
            )
        socket("Pour", (0, 1.117, -0.486))
    access_rail(
        (-0.814, v.b - 0.091, z), (-0.814, v.b - 0.461, z + 1.971), 0.337, 8, NICKEL
    )
    for t in sides:
        beam(
            (-0.811 + t * 0.169, v.b - 0.383, z + 1.73),
            (-0.411, v.b - 0.593, z + 1.753),
            0.048,
            NICKEL,
            0.012,
        )
    bounds_body((0, y, z + 1.086), (2.094, 4.547, 2.079))
    edit(
        "Seat the concrete drum on tilted bearings. Wind two orange spirals around the rotating shell and articulate a tapered half-round discharge chute below the open charge hopper."
    )


def tanker(v):
    cab_over(v)
    x = v.x
    z = v.deck
    y = v.mid - 0.041
    hl = v.span * 0.473
    color = "efd7a6"
    crane_blue = "1c5069"
    with at((0, y, z + 1.149)):
        lathe(
            O,
            [
                (0.28, -hl),
                (0.71, -hl + 0.057),
                (0.96, -hl + 0.174),
                (1.057, -hl + 0.397),
                (1.069, -hl + 0.756),
                (1.064, hl - 0.653),
                (1.041, hl - 0.362),
                (0.938, hl - 0.144),
                (0.771, hl - 0.087),
                (0.419, hl - 0.014),
                (0.11, hl),
            ],
            color,
            30,
            Y,
        )
        for j, q in enumerate(row(3, 1.882)):
            with at((0, q, 0)):
                box((0, 0, -0.944), (1.674, 0.282, 0.376), gun, 0.057)
                lathe(
                    O,
                    [(1.033, -0.073), (1.084, -0.058), (1.087, 0.058), (1.046, 0.072)],
                    NICKEL,
                    29,
                    Y,
                    False,
                    True,
                )
                cyl((0, 0, 1.067), 0.359, 0.146, v.color, b=0.029, n=15)
                cyl((0, 0, 1.154), 0.309, 0.068, IRON11, b=0.014, n=16)
                for s in sides:
                    box((s * 0.291, 0, 1.143), (0.084, 0.115, 0.096), CHROME, 0.021)
                tube(
                    [
                        (-0.135, 0, 1.172),
                        (-0.1, 0, 1.251),
                        (0.097, 0, 1.253),
                        (0.142, 0, 1.173),
                    ],
                    0.021,
                    CHROME,
                    n=7,
                )
        for s in sides:
            with at(scale=(s, 1, 1)):
                box((1.047, 0, 0.112), (0.093, 4.957, 0.334), "d95032", 0.034)
                box((1.018, 0, -0.191), (0.111, 4.829, 0.071), "ec9b32", 0.026)
                with at((1.093, 0, 0.071), rot=(0, 0, P / 2)):
                    disk(O, 0.527, 0.147, v.color, b=0.017, n=24)
                    disk((0, -0.077, 0), 0.473, 0.033, WHEAT, b=0.011, n=21)
                    water_drop((0, -0.101, -0.071), 0.441, "e86428")
        # Meter and delivery hose carried on the rear apron.
        with at((-0.446, hl - 0.034, -0.165), rot=(0, 0, P)):
            disk(O, 0.476, 0.277, iron, n=18, b=0.048)
            for i in range(5):
                ring(
                    (0, -0.159 - 0.021 * i, 0),
                    0.376 - 0.053 * i,
                    0.036,
                    SEAL,
                    Y,
                    n=19,
                    k=7,
                )
            tube(
                [
                    (0.192, -0.214, 0),
                    (0.284, -0.261, -0.24),
                    (0.239, -0.179, -0.429),
                    (0.017, -0.146, -0.561),
                ],
                0.042,
                SEAL,
                n=9,
            )
            stick((0.012, -0.15, -0.56), (-0.227, -0.139, -0.59), 0.058, CHROME, n=10)
            socket("Nozzle", (-0.226, -0.141, -0.59))
    access_rail(
        (0.589, v.b + 0.062, z + 0.02), (0.589, v.b - 0.08, z + 2.187), 0.419, 8, CHROME
    )
    for zz in (0.26, 1.562):
        for xx in (0.387, 0.789):
            beam(
                (xx, v.b + 0.071, z + zz),
                (xx, v.b - 0.811, z + zz),
                0.047,
                CHROME,
                0.011,
            )
    bounds_body((0, y, z + 1.109), (2.12, hl * 2, 2.187))
    edit(
        "Round the tanker end caps under three bolted manways with folding grips. Fit a measured fuel drop and stripe, rear access ladder, delivery reel and socket at the brass nozzle."
    )


def toolbeds(v, accent):
    z = v.deck
    y = v.mid
    c = v.color
    x = v.x
    span = v.span - 0.291
    for s in sides:
        with at(scale=(s, 1, 1)):
            xx = x - 0.209
            box((xx, y, z + 0.332), (0.456, span, 0.649), c, 0.045, k=2)
            box((xx, y, z + 0.658), (0.479, span + 0.018, 0.068), accent, 0.026)
            for u in row(2, (span - 0.191) * 0.495):
                with at((x + 0.025, y + u, z + 0.354), rot=(0, 0, P / 2)):
                    flat_panel(O, span * 0.452, 0.427, 0.053, 0.044, BINNACLE)
                    flat_panel(
                        (0, -0.031, 0), span * 0.45 - 0.039, 0.39, 0.032, 0.039, accent
                    )
                    flat_panel((0, -0.054, 0.077), 0.327, 0.081, 0.043, 0.024, iron)
                    box((0, -0.077, 0.077), (0.274, 0.023, 0.041), CHROME, 0.007)
                    for i in sides:
                        cyl(
                            (i * 0.473, -0.047, -0.136),
                            0.023,
                            0.021,
                            CHROME,
                            Y,
                            n=8,
                            b=0.004,
                        )
            bounds_body((xx, y, z + 0.337), (0.471, span, 0.666))


def crane_jaws(p, width, drop, thick, c):
    """Fork around a moving pin. Width is the clear span."""
    for s in sides:
        with at(p, scale=(s, 1, 1)):
            x = 0.5 * (width + thick)
            box((x, 0, -0.473 * drop), (thick, 0.326, drop), c, 0.023)
            cyl((x, 0, 0), 0.169, thick, c, X, b=0.014, n=14)
            cyl((x + 0.5 * thick, 0, 0), 0.111, 0.061, CHROME, X, b=0.014, n=12)
            cyl((x + 0.5 * thick + 0.029, 0, 0), 0.066, 0.043, iron, X, n=8, b=0.008)


def sleeve(p, width, r=0.132):
    cyl(p, r, width - 0.003, IRON11, X, n=16, b=0.016)


def dolly(v):
    cab_over(v)
    toolbeds(v, "dd761f")
    z = v.deck
    y = v.end + 0.827
    root = (0, y, z + 0.205)
    turntable(root, 0.516, v.color)
    with limb("Crane_Slew", root, "y", [-29, 29]):
        rotor_stand(root, 0.509, v.color, 0.231)
        joint = V((0, y, z + 1.062))
        crane_jaws(joint, 0.519, 0.741, 0.114, v.color)
        q = V((0, v.b + 0.545, 3.087))
        with limb("Crane_Boom", joint, "x", [0, 34]):
            sleeve(joint, 0.519)
            a = joint.lerp(q, 0.628)
            b = joint.lerp(q, 0.873)
            beam(joint, a, (0.411, 0.391), v.color, 0.034)
            beam(a, b, (0.327, 0.303), "ee8c1f", 0.024)
            beam(b, q, (0.261, 0.217), iron, 0.016)
            for s in sides:
                offset = V((s * 0.206, 0, 0.051))
                beam(
                    joint.lerp(q, 0.099) + offset,
                    joint.lerp(q, 0.562) + offset,
                    0.071,
                    BEAD,
                    0.016,
                )
                for t in (0.165, 0.653):
                    with at(joint.lerp(q, t) + V((s * 0.151, 0, 0.224))):
                        cyl(O, 0.069, 0.087, iron, X, b=0.009, n=13)
                        cyl((s * 0.042, 0, 0), 0.037, 0.04, CHROME, X, b=0.009, n=12)
            # Chain guide and head sheave.
            beam(
                joint + V((0.0, 0.263, 0.26)),
                q + V((0.0, 0, 0.193)),
                0.042,
                iron,
                0.009,
            )
            cyl(q, 0.187, 0.416, iron, X, b=0.019, n=24)
            for s in sides:
                cyl(q + V((0.192 * s, 0, 0)), 0.128, 0.071, NICKEL, X, b=0.013, n=13)
            # The cable node starts at the rear fairlead. LibraryMotion
            # keeps its direction plumb even when the boom is raised.
            with part("Crane_Head", q), at(q):
                start = V((0, 0.1835, -0.095))
                length = 0.824
                end = start + V((0, 0, -length))
                with part("Crane_Line", start):
                    stick(start, end, 0.022, iron, n=9)
                with limb("Crane_Hook", end, "y", [-0.701, 0.519], "slide"), at(end):
                    cyl((0, 0, -0.093), 0.092, 0.184, v.color, b=0.017, n=12)
                    cyl((0, 0, -0.162), 0.097, 0.054, IRON11, b=0.011, n=14)
                    tube(
                        [
                            (0, 0, -0.143),
                            (0, 0, -0.246),
                            (0.021, 0, -0.337),
                            (0.092, 0, -0.382),
                            (0.169, 0, -0.37),
                            (0.237, 0, -0.311),
                            (0.256, 0, -0.232),
                        ],
                        [0.043, 0.047, 0.055, 0.053, 0.047, 0.034, 0.013],
                        CHROME,
                        n=9,
                    )
                    stick((0.021, 0, -0.198), (0.234, 0, -0.285), 0.011, brass, n=7)
                    socket("Crane_Lift", (0.119, 0, -0.334))
    # The cable's upper and lower ends terminate just shy of the
    # independent jaw and hook meshes.
    note(
        counterturn={"Crane_Head": "Crane_Boom"},
        falls=[dict(cable="Crane_Line", driver="Crane_Hook", length=length)],
    )
    pose_set("tow", ["Crane_Slew", "Crane_Boom", "Crane_Hook"])
    box((0, v.b + 0.031, 0.58), (0.277, 1.244, 0.181), iron, 0.026)
    box((0, v.b + 0.617, 0.59), (1.897, 0.227, 0.143), NICKEL, 0.028)
    for s in sides:
        x = s * 0.713
        box((x, v.b + 0.589, 0.63), (0.384, 0.232, 0.161), iron, 0.031)
        cyl((x, v.b + 0.607, 0.696), 0.067, 0.253, brass, b=0.014, n=11)
        socket("Tow" + sign(s), (x, v.b + 0.611, 0.823))
        if s == 1:
            hazard_band((0, v.a - 0.098, z - 0.304), 1.034, 0.176, cols=(SUN, ink))
    edit(
        "Put the recovery boom on a slewing base between tool lockers. Pin a telescoped arm to it, pay out a vertical cable as the hook descends and fit two hitch sockets to the wheel lift."
    )


def livestock(v):
    cab_over(v)
    c = "22614d"
    front = v.end + 0.13
    rear = v.b - 0.092
    length = rear - front
    mid = (front + rear) / 2
    deck = 1.3012
    x = 1.104
    box((0, mid, v.deck + 0.118), (v.width, length, 0.201), v.color, 0.026)
    for j, u in enumerate(row(11, 0.197)):
        box(
            (u, mid, deck - 0.057),
            (0.192, length, 0.114),
            board("bf9055" if j % 2 else "d1a56f"),
            0.008,
        )
    for s in sides:
        with at(scale=(s, 1, 1)):
            box((x, mid, deck + 0.199), (0.157, length, 0.521), v.color, 0.026)
            for j, y in enumerate(row(5, (length - 0.174) * 0.249)):
                box((x, mid + y, deck + 1.101), (0.133, 0.102, 2.246), c, 0.014)
                for h in (0.633, 1.319, 2.037):
                    cyl(
                        (x + 0.082, mid + y, deck + h),
                        0.031,
                        0.031,
                        CHROME,
                        X,
                        b=0.005,
                        n=8,
                    )
            for j in range(5):
                box(
                    (x - 0.037, mid, deck + 0.636 + j * 0.351),
                    (0.117, length, 0.226),
                    board(("b97943", "d89651", "ca894a")[j % 3]),
                    0.024,
                )
            for j, t in enumerate(sides):
                yy = mid + t * (length * 0.5 - 0.107)
                ring((x + 0.083, yy, deck + 0.288), 0.077, 0.017, CHROME, X, n=13, k=6)
                box((x + 0.054, yy, deck + 0.286), (0.067, 0.112, 0.072), iron, 0.019)
                socket("Tie" + sign(s) + str(j + 1), (x + 0.092, yy, deck + 0.284))
            tube(
                [
                    (x + 0.061, front + 0.043, deck + 2.103),
                    (x + 0.078, front + 0.077, deck + 2.249),
                    (x + 0.077, rear - 0.111, deck + 2.249),
                    (x + 0.049, rear - 0.043, deck + 2.092),
                ],
                0.033,
                CHROME,
                n=8,
            )
    for z in row(6, 0.357):
        box(
            (0, front + 0.061, deck + 1.141 + z),
            (2.073, 0.133, 0.229),
            board("c2884c"),
            0.018,
        )
    for s in sides:
        box((s * 0.742, front + 0.069, deck + 1.086), (0.116, 0.131, 2.171), c, 0.017)
    press(
        (0, mid, deck),
        [
            (2.184, 2.338, length + 0.008, 0.081),
            (2.242, 2.453, length + 0.085, 0.116),
            (2.327, 2.329, length + 0.014, 0.127),
            (2.39, 2.111, length - 0.089, 0.157),
        ],
        v.top,
    )
    # Leave a pocket for the retracting tongue behind the visible slats.
    # Full extension puts the shoe one millimetre above road level.
    p = (0, rear + 0.151, deck + 0.035)
    box((0, rear + 0.039, deck - 0.044), (1.831, 0.085, 0.087), board("ad6c37"), 0.008)
    for s in sides:
        with at(p, scale=(s, 1, 1)):
            cyl((0.998, 0, 0), 0.069, 0.145, c, X, b=0.008, n=13)
            box((1.023, -0.048, 0), (0.137, 0.251, 0.117), c, 0.027)
    with limb("Tailgate", p, "x", [-112.24, 0]), at(p):
        pose_set("gate", ["Tailgate"])
        cyl(O, 0.065, 1.848, CHROME, X, n=14, b=0.009)
        box((0, 0, 0.212), (1.816, 0.113, 0.347), v.color, 0.016)
        for j in range(5):
            box(
                (0, 0.072, 0.602 + j * 0.351),
                (1.971, 0.073, 0.216),
                board("cb8649"),
                0.016,
            )
        for s in sides:
            box((s * 0.818, 0.039, 1.078), (0.086, 0.123, 2.058), c, 0.018)
            for j in range(5):
                cyl(
                    (s * 0.818, 0.107, 0.596 + j * 0.353),
                    0.023,
                    0.023,
                    CHROME,
                    Y,
                    b=0.003,
                    n=8,
                )
        beam((-0.817, 0.103, 0.431), (0.817, 0.103, 2.041), 0.086, c, 0.021)
        box((0, -0.0735, 1.131), (1.644, 0.051, 1.973), board("815234"), 0.009)
        for j in range(8):
            box(
                (0, -0.099, 0.25 + 0.243 * j),
                (1.512, 0.018, 0.051),
                board("c58951"),
                0.006,
            )
        for s in sides:
            box((s * 0.795, -0.035, 1.148), (0.066, 0.082, 1.823), iron, 0.009)
        bounds_body((0, -0.047, 1.057), (1.951, 0.11, 2.109), key="Tailgate")
        with limb("Ramp", O, "y", [0, 1.358], "slide"):
            box((0, -0.014, 1.267), (1.513, 0.066, 1.714), board("c79056"), 0.003)
            box((0, -0.012, 2.096), (1.518, 0.062, 0.056), NICKEL, 0.004)
            bounds_body((0, -0.014, 1.267), (1.516, 0.066, 1.714), key="Ramp")
            socket("RampFoot", (0, 0.019, 2.124))
    note(drive_ratios={"Tailgate": {"Ramp": -1.358 / 112.24}}, ramp_width=1.513)
    socket("Deck", (0, mid, deck))
    note(deck_m=[2.014, round(length - 0.273, 5)], headroom=2.18)
    for s in sides:
        bounds_body((s * 1.083, mid, deck + 1.153), (0.126, length, 2.266))
    bounds_body((0, mid, deck - 0.108), (2.172, length, 0.216))
    bounds_body((0, mid, deck + 2.227), (2.292, length, 0.151))
    bounds_body((0, front + 0.064, deck + 1.061), (2.058, 0.134, 2.124))
    edit(
        "Build a timber stock box with four tie rings and a braced rear gate. Link the telescoping ramp to its hinge so the lower shoe meets the ground when the gate is down."
    )


def picker(v):
    cab_over(v)
    blue = "3479af"
    toolbeds(v, blue)
    z = v.deck
    y = v.b - 0.762
    root = V((0, y, z + 0.909))
    with at(root):
        cyl((0, 0, -0.542), 0.459, 0.871, blue, b=0.057, n=17)
        for h in (-0.677, -0.432, -0.271):
            cyl((0, 0, h), 0.467, 0.074, BEAD, b=0.01, n=16)
    turntable(root, 0.481, blue)
    with limb("Turntable", root, "y", [-56, 56]):
        rotor_stand(root, 0.476, blue, 0.236)
        joint = V((0, y, z + 1.479))
        elbow = V((0, v.end + 0.762, z + 2.134))
        tip = V((0, v.b + 0.126, z + 2.973))
        crane_jaws(joint, 0.684, 0.424, 0.104, blue)
        with limb("Boom", joint, "x", [-27, 0]):
            sleeve(joint, 0.684)
            for s in sides:
                t = V((s * 0.239, 0, 0))
                beam(joint + t, elbow + t, (0.172, 0.282), blue, 0.023)
                cyl(elbow + t, 0.221, 0.197, blue, X, b=0.021, n=13)
                cyl(
                    elbow + t + V((s * 0.081, 0, 0)),
                    0.142,
                    0.117,
                    NICKEL,
                    X,
                    b=0.011,
                    n=12,
                )
                d = elbow - joint
                tube(
                    [
                        joint + t + V((s * 0.076, 0.059, -0.029)),
                        joint + t + V((s * 0.071, -0.112, 0.006)),
                        elbow + t + V((s * 0.071, 0.052, -0.089)),
                        elbow + t + V((s * 0.043, -0.087, -0.106)),
                    ],
                    0.024,
                    SEAL,
                    n=8,
                )
            with limb("Forearm", elbow, "x", [0, 54]):
                sleeve(elbow, 0.281)
                beam(elbow, tip, (0.238, 0.306), WHEAT, 0.032)
                beam(tip.lerp(elbow, 0.217), tip, (0.176, 0.212), NICKEL, 0.021)
                cyl(tip, 0.11, 0.604, iron, X, b=0.012, n=13)
                with limb("Cage", tip, "x", [-27, 0]), at(tip):
                    for s in sides:
                        box(
                            (s * 0.346, 0.149, -0.012),
                            (0.086, 0.424, 0.133),
                            NICKEL,
                            0.016,
                        )
                        cyl((s * 0.346, 0, 0), 0.102, 0.086, blue, X, b=0.012, n=13)
                    with at(rot=(0, 0, P)):
                        lift_cage((0, -0.593, -0.351), 1.212, 0.787, blue)
    note(drive_ratios={"Boom": {"Forearm": -2, "Cage": 1}})
    pose_set("picker", ["Boom", "Turntable"])
    edit(
        "Fork the blue lift into twin lower booms round a nested white arm. Gear the elbow at twice the lower arm angle so the work basket stays level through its reach."
    )


def snowplow(v):
    cab_over(v)
    orange = "e9781f"
    cream = "fff0d2"
    x = v.x
    z = v.deck
    y = v.mid
    length = v.span - 0.217
    # Salt bin is broad at the top and tapers into the spreader.
    press(
        (0, y, z),
        [
            (0.027, 1.094, length - 0.156, 0.123),
            (0.293, 1.361, length - 0.054, 0.126),
            (0.997, v.width - 0.084, length, 0.119),
            (1.294, v.width - 0.049, length, 0.117),
        ],
        orange,
    )
    press(
        (0, y, z + 1.268),
        [
            (0, v.width + 0.071, length + 0.117, 0.153),
            (0.103, v.width + 0.083, length + 0.118, 0.151),
            (0.163, v.width - 0.021, length + 0.017, 0.131),
        ],
        v.color,
    )
    press(
        (0, y, z + 1.401),
        [
            (0, v.width - 0.128, length - 0.076, 0.171),
            (0.049, v.width - 0.107, length - 0.06, 0.168),
            (0.168, v.width - 0.234, length - 0.169, 0.242),
            (0.267, v.width - 0.497, length - 0.53, 0.272),
        ],
        "Fefeddf",
    )
    for s in sides:
        with at(scale=(s, 1, 1)):
            for q in row(3, length * 0.373):
                beam(
                    (0.714, y + q, z + 0.023),
                    (x, y + q, z + 1.298),
                    (0.096, 0.084),
                    v.color,
                    0.018,
                )
                box((0.907, y + q, z + 0.063), (0.437, 0.167, 0.119), v.color, 0.019)
            box((x - 0.011, y, z + 1.192), (0.081, length - 0.157, 0.109), cream, 0.017)
            # A pair of push struts converge below the yaw plate.
            beam(
                (0.614, v.a - 0.017, 0.612),
                (0.048, v.a - 0.888, 0.277),
                0.137,
                iron,
                0.026,
            )
            beam(
                (0.816, v.a + 0.153, 0.427),
                (0.327, v.a - 0.52, 0.426),
                0.089,
                NICKEL,
                0.019,
            )
            box((0.698, v.a - 0.043, 0.568), (0.374, 0.326, 0.286), v.color, 0.039)
            a0 = V((0.614, v.a - 0.017, 0.612))
            b0 = V((0.048, v.a - 0.888, 0.277))
            for t in (0.261, 0.581):
                with at(a0.lerp(b0, t), aim(b0 - a0)):
                    box(O, (0.149, 0.149, 0.063), BEAD, 0.011)
    p = (0, v.a - 0.931, 0.552)
    cyl((0, p[1], 0.343), 0.184, 0.179, iron, n=18, b=0.013)
    with limb("Blade", p, "y", [-14, 14]), at(p):
        pose_set("veer", ["Blade"])
        cyl((0, 0, 0), 0.178, 0.236, NICKEL, b=0.014, n=16)
        # Cupped and swept mouldboard, thickened behind the bottom edge.
        stations = [
            -1.663,
            -1.501,
            -1.106,
            -0.688,
            -0.156,
            0,
            0.156,
            0.688,
            1.106,
            1.501,
            1.663,
        ]

        def center(u):
            return 0.089 * u * u - 0.227

        profile = [
            (-0.486, 0.058),
            (-0.331, 0.067),
            (-0.133, 0.237),
            (-0.022, 0.451),
            (-0.068, 0.738),
            (-0.232, 1.019),
            (-0.349, 1.073),
            (-0.261, 0.872),
            (-0.169, 0.642),
            (-0.139, 0.451),
            (-0.234, 0.238),
            (-0.441, 0.126),
        ]

        def edge(u):
            return 0.049 * (abs(u) / 1.667) ** 2

        skin(
            [
                [
                    (u, center(u) + dy, h - 0.552 + edge(u) * max(0, h - 0.071))
                    for dy, h in profile
                ]
                for u in stations
            ],
            orange,
        )
        for h0, c in ((0.084, IRON11), (1.037, v.color)):
            band = [
                (
                    u,
                    center(u) + (-0.46 if h0 < 0.2 else -0.339),
                    h0 - 0.552 + edge(u) * (h0 - 0.071),
                )
                for u in stations
            ]
            flute(band, 0.069, c, 0.055, right=Z, n=8, q=0.716)
        for t in sides:
            for j in range(3):
                xx = t * (0.289 + 0.522 * j)
                u = center(xx)
                with at((xx, u, 0), SIDE):
                    poly(
                        [
                            (-0.221, 0.436),
                            (-0.047, 0.139),
                            (-0.008, -0.147),
                            (-0.278, -0.396),
                            (-0.147, -0.441),
                            (0.051, -0.121),
                            (0.054, 0.164),
                            (-0.137, 0.459),
                        ],
                        0,
                        0.071,
                        v.color,
                    )
            beam((0, 0.017, -0.031), (0.468 * t, -0.239, -0.032), 0.124, iron, 0.027)
            stick(
                (1.572 * t, -0.162, 0.127), (1.62 * t, -0.144, 0.974), 0.029, brass, n=8
            )
            cyl((1.617 * t, -0.145, 0.927), 0.051, 0.193, "Efb941e", n=11)
        bounds_body((0, -0.312, 0.028), (3.312, 0.657, 1.011), key="Blade")
    box((0, v.b - 0.21, z + 0.573), (0.513, 0.731, 0.977), v.color, 0.057)
    with at((0, v.b + 0.194, z + 0.049)):
        cyl(O, 0.164, 0.467, iron, n=13)
        cyl((0, 0, -0.211), 0.338, 0.083, NICKEL, n=16)
        hazard_band((0, 0.132, 0.266), 0.758, 0.121)
    bounds_body((0, y, z + 0.799), (v.width, length, 1.499))
    edit(
        "Cup the orange snow blade behind a replaceable dark cutting edge. Brace its yaw mount from below, fit tall amber guide poles and taper a covered salt hopper into the spreading disc."
    )


def timber(v):
    cab_over(v)
    x = v.x
    z = v.deck
    span = v.span - 0.217
    y = v.mid + 0.037
    # Clearances between stake faces set the six-log load.
    for q in row(3, span * 0.389):
        box((0, y + q, z + 0.074), (2.159, 0.157, 0.126), IRON11, 0.017)
        for s in sides:
            with at((s * 1.014, y + q, z), scale=(s, 1, 1)):
                box((0, 0, 0.974), (0.104, 0.147, 2.011), v.top, 0.017)
                box((0, 0, 0.204), (0.163, 0.211, 0.409), iron, 0.024)
                for h in (0.145, 1.819):
                    cyl((0.071, 0, h), 0.045, 0.049, CHROME, X, n=8, b=0.009)
                flat_panel((0.003, 0, 1.966), 0.154, 0.217, 0.106, 0.043, v.color, Z)
    # Two end chocks, one just behind the cabin and the other at the tail.
    for t in sides:
        box((0, y + t * span * 0.428, z + 0.089), (2.055, 0.12, 0.109), v.top, 0.011)
    placements = [
        (-0.63, 0.443),
        (0.0, 0.442),
        (0.63, 0.443),
        (-0.316, 0.964),
        (0.317, 0.966),
        (0.0, 1.482),
    ]
    skin_color = ["874324", "aa6031", "8b482b", "a25a35", "6f3b24", "9f542b"]
    for j, (u, hh) in enumerate(placements):
        c = skin_color[j]
        d = span - 0.16 - 0.231 * cos(j * 2.419)
        r = 0.309 if j < 3 else 0.313
        cy = y + 0.122 - 0.17 * sin(j * 2.52)
        with at((u, cy, z + hh)):
            # Chunky bark facets run the length of the trunk, with
            # asymmetric cambium and pith closer to the low side.
            sections(
                [
                    (-d * 0.5, r - 0.018, r - 0.016),
                    (-d * 0.49, r - 0.006, r - 0.003),
                    (-d * 0.272, r + 0.009, r - 0.002),
                    (0.041, r + 0.008, r + 0.01),
                    (0.293 * d, r - 0.009, r + 0.014),
                    (0.489 * d, r + 0.011, r - 0.009),
                    (0.5 * d, r, r - 0.012),
                ],
                board(c),
                n=16,
                q=0.922,
                axis=Y,
                shade=lambda pt, i, a: tint(
                    board(c), "421f11", 0.076 + 0.201 * (sin(6 * a + j) + 0.873)
                ),
            )
            for t in sides:
                with at((0, t * d * 0.5, 0), rot=(0, 0, 0 if t < 0 else P)):
                    disk((0, -0.004, 0.0), r * 0.856, 0.022, "e5a966", n=16, b=0.007)
                    for k, r0 in enumerate((0.059, 0.122, 0.199, 0.242)):
                        ring(
                            (0.031 - j * 0.004, -0.016, -0.026 + 0.004 * j),
                            r0,
                            0.007,
                            "b87945",
                            Y,
                            n=12,
                            k=5,
                        )
                    tube(
                        [
                            (-0.111, -0.017, -0.211),
                            (-0.083, -0.016, -0.174),
                            (-0.069, -0.017, -0.139),
                        ],
                        0.007,
                        "795033",
                        n=6,
                    )
            if j in (0, 2, 3, 4):
                s = 1 if j % 2 == 0 else -1
                for k in range(2):
                    phase = s * (1.054 + 0.189 * k)
                    a = V(
                        (
                            r * 0.876 * sin(phase),
                            -0.92 + 1.527 * k + 0.3 * sin(j),
                            r * 0.846 * cos(phase),
                        )
                    )
                    b = a + V((0.071 * sin(phase), 0.037, 0.074 * cos(phase)))
                    stick(a, b, 0.091, board(c), r2=0.057, n=9)
                    stick(
                        b,
                        b + V((0.007 * sin(phase), 0, 0.006 * cos(phase))),
                        0.041,
                        "e5a969",
                        n=8,
                    )
    for i, q in enumerate(row(2, span * 0.569)):
        with at((0, y + q, z)):
            for s in sides:
                with at(scale=(s, 1, 1)):
                    strip(
                        [
                            (1.089, 0, -0.019),
                            (0.996, 0, 0.422),
                            (0.931, 0, 0.633),
                            (0.304, 0, 1.672),
                            (0.189, 0, 1.751),
                            (-0.004, 0, 1.807),
                        ],
                        0.102,
                        0.023,
                        "Fce5929",
                        Y,
                    )
                    box((1.083, 0, 0.161), (0.083, 0.171, 0.182), CHROME, 0.018)
                    beam(
                        (1.117, -0.066, 0.18), (1.169, 0.112, 0.251), 0.043, iron, 0.006
                    )
    bounds_body((0, y, z + 0.887), (2.143, span, 1.842))
    edit(
        "Stagger six faceted trunks between bolted head stakes. Vary the bark, sawn end grain and trimmed branches, then bind the load with two orange ratchet straps."
    )
