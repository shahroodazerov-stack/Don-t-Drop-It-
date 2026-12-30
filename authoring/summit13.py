"""Glacier route landmarks at the mountain cableway and frozen bay."""

from sights13 import *
from mountains import timbers, snow_cap, ski_pair, snow, frost
from icefields import icicle
from pinewood13 import bench13
from limone13 import life_ring

blueice = "79bdd5"
darkice = "38729c"
iceblue = "21688e"
winter = "edf7f4"
hearth = "a43929"
sapphire = "255775"
rimblue = "32666e"


def starflake(p, r, col, rot=None):
    with at(p, rot, scale=r):
        for i in range(6):
            with at(rot=(0, i * P / 3, 0)):
                box((0, 0, 0.514), (0.113, 0.088, 0.916), col, 0.026)
                for t in sides:
                    beam((0, 0, 0.539), (t * 0.248, 0, 0.778), 0.108, col, 0.017)
        disk(O, 0.269, 0.142, col, n=6)
        disk((0, -0.089, 0), 0.158, 0.082, brass, n=6)


def crest(p, r, c):
    with at(p, scale=r):
        path = [
            (-1.0, 0.0),
            (-0.241, 0.653),
            (-0.035, 0.468),
            (0.418, 0.991),
            (0.996, 0),
        ]
        poly(path, 0, 0.131, c, F)
        poly(
            [
                (0.077, 0.594),
                (0.417, 0.991),
                (0.829, 0.246),
                (0.448, 0.489),
                (0.343, 0.373),
            ],
            0.072,
            0.047,
            winter,
            F,
        )
        poly(
            [
                (-0.241, 0.653),
                (0.119, 0.323),
                (-0.221, 0.453),
                (-0.329, 0.351),
                (-0.582, 0.358),
            ],
            0.086,
            0.049,
            winter,
            F,
        )


def ice_tower(p, r, h, k, flag=False):
    with at(p, scale=r):
        wall = h / r
        # Alternating silver insets and darker blue faces under the eave line.
        profile = [
            (1.095, 0),
            (1.122, 0.244),
            (1.085, 0.507),
            (1.031, 0.619),
            (0.968, 0.756),
            (0.958, wall - 0.347),
            (1.034, wall - 0.197),
            (1.056, wall),
        ]
        turned(
            O,
            profile,
            blueice,
            n=12,
            shade=lambda a, R, z, j: tone(
                blueice, 0.894 + 0.157 * (j >= 4) + 0.059 * cos(6 * a)
            ),
        )
        for z, R, c in [
            (0.512, 1.1, winter),
            (0.781, 1.023, frost),
            (wall - 0.32, 1.018, frost),
            (wall - 0.109, 1.093, snow),
        ]:
            cyl((0, 0, z), R, 0.132, c, n=12, b=0.017)
        for j in range(6):
            with at(rot=(0, 0, j * P / 3)):
                with at((0, -0.978, wall - 2.23)):
                    poly(arch_points(0.491, 1.49, 0.409), -0.061, 0.228, iceblue, F)
                    fanlight(0.507, 1.529, 0.422, winter, "225170", 0.039, 1)
                    poly(
                        [(-0.047, 0.641), (0.0, 0.461), (0.053, 0.651), (0.0, 0.861)],
                        0.114,
                        0.024,
                        "A8bddeb",
                        F,
                    )
                for s in sides:
                    beam(
                        (s * 0.433, -0.845, 0.653),
                        (s * 0.408, -0.845, wall - 0.137),
                        0.091,
                        "a8deeb",
                        0.018,
                    )
        post_box(O, 1.189, wall)
        with at((0, 0, wall)):
            turned(
                O,
                [
                    (1.109, -0.052),
                    (1.191, 0.084),
                    (1.089, 0.191),
                    (0.817, 0.422 * k),
                    (0.457, 0.669 * k),
                    (0.103, k),
                ],
                darkice,
                n=12,
                shade=lambda a, R, z, j: tone(
                    darkice, 0.933 + 0.174 * cos(6 * a) + 0.122 * z / k
                ),
            )
            for j in range(6):
                tube(
                    [
                        radial(j * P / 3, R, z)
                        for R, z in [
                            (1.142, 0.186),
                            (0.829, 0.422 * k),
                            (0.463, 0.669 * k),
                            (0.119, k),
                        ]
                    ],
                    0.034,
                    "9bdded",
                    n=6,
                )
                a = j * T / 6
                icicle(radial(a, 1.098, 0.053), 0.041, 0.134 + 0.167 * (j % 3))
            ell((0, 0, k), 0.119, brass, n=10)
            if flag:
                mast((0, 0, k), 0.893, "F3979af", 0.719)
            else:
                starflake((0, 0, k + 0.222), 0.321, winter)


def ice_citadel():
    edit(
        "Carved real depth behind the mirrored palace doors. The ice-statue pedestal sits inside the hall under a tall silver lantern tower. Each spire has a separate fluted cap and a string of icicles at the rim."
    )
    width = 10.793
    depth = 6.567
    h = 6.137
    plinth(width, depth, 0.396, blueice)
    front = swing_pair(
        0, 3.776, 0, 4.029, iceblue, winter, "Palace", "Gallery", True, 3, kind="walk"
    )
    level(
        width,
        depth,
        0.396,
        h,
        "acdaed",
        [
            [front],
            [],
            [hatch(0, 2.581, 1.066, 3.517, "hood", darkice, cols=4, rows=4)],
            [],
        ],
        cornice=winter,
    )
    base_box(width, depth, 0.396)
    base_box(width, 0.233, h, 0.396, 0, depth / 2)
    for s in sides:
        base_box(0.241, depth, h, 0.396, s * width / 2)
        base_box(3.251, 0.262, h, 0.396, s * 3.688, -depth / 2)
    with at((0, -depth / 2, 0)):
        for j in range(3):
            z = 0.392 - j * 0.131
            box(
                (0, -0.291 - 0.479 * j, z * 0.5),
                (4.388 + 0.331 * j, 0.527, z),
                frost,
                0.036,
            )
            base_box(4.343 + 0.331 * j, 0.524, z, 0, 0, -0.291 - 0.479 * j)
        for s in sides:
            with at((s * 2.182, -0.221, 0.328)):
                arc_post(O, 0.234, 4.213, winter, frost)
                ell((0, 0, 4.237), 0.329, "A84d5e8", n=12)
        archpts = [
            (1.999 * cos(a * P / 16), -0.134, 4.593 + 1.27 * sin(a * P / 16))
            for a in range(17)
        ]
        tube(archpts, 0.13, winter, n=8)
        starflake((0, -0.173, 5.419), 0.764, winter)
        socket("Entry", (0, -2.113, 0))
    with at((0, 0.618, 0.396)):
        turned(
            O,
            [
                (1.812, 0.0),
                (1.931, 0.093),
                (1.891, 0.219),
                (1.637, 0.264),
                (1.572, 0.411),
                (1.561, 0.494),
            ],
            iceblue,
            n=24,
        )
        ring((0, 0, 0.443), 1.542, 0.058, chrome, n=24, k=6)
        cyl((0, 0, 0.513), 1.649, 0.098, frost, n=24, b=0.016)
        dropoff("Statue", (0, 0, 0.562), 337)
        post_box(O, 1.804, 0.562)
    box((0, 0, 6.561), (width + 0.346, depth + 0.419, 0.322), blueice, 0.082)
    box((0, 0, 6.771), (width + 0.541, depth + 0.551, 0.214), snow, 0.094)
    for x in row(17, 0.446):
        icicle(
            (x, -3.521, 6.675), rng().uniform(0.067, 0.126), rng().uniform(0.447, 1.149)
        )
    for s in sides:
        ice_tower((s * 5.347, -3.063, 0), 1.641, 7.384, 1.744)
        ice_tower((s * 4.93, 2.99, 0), 1.484, 10.926, 2.341, True)
    ice_tower((0, 0.576, 6.779), 2.476, 6.142, 1.772)
    animate("Palace_A", 0.039, start=-47.5, wave=47.5, phase=-0.25)


def cable_station():
    edit(
        "Aligned a broad red bullwheel with both approaching wire centres. The outer platforms have real stair treads, a snow cornice and a glazed control gallery. The incoming socket accepts the glacier gondola by its overhead clamp."
    )
    width = 11.871
    depth = 12.449
    deck = 1.084
    eaves = 7.241
    h = 6.133
    gauge = 2.783
    for s in sides:
        x = s * 4.929
        box((x, 0, deck - 0.116), (2.015, depth, 0.232), biscuit, 0.037)
        base_box(2.011, depth, 0.263, deck - 0.251, x)
        box((s * 4.089, 0, deck + 0.009), (0.147, depth - 0.056, 0.018), gold, 0.003)
        with at((s * 5.083, 2.592, deck), rot=(0, 0, -s * P / 2)):
            bench13(O, 2.37, vermilion)
        for y0 in [-5.188, -0.673, 5.166]:
            beam(
                (s * 5.473, y0, 0.332),
                (s * 4.374, y0, deck - 0.097),
                0.182,
                pitchpine,
                0.019,
            )
        for y in [-5.186, -0.676, 5.161]:
            with at((s * 5.483, y, 0)):
                box((0, 0, 0.635), (0.986, 1.289, 1.271), "867767", 0.064)
                box((0, 0, 4.143), (0.384, 0.451, 6.049), umberbeam, 0.046)
                for z in [1.619, 6.741]:
                    box((0, 0, z), (0.494, 0.548, 0.213), hearth, 0.024)
                base_box(0.913, 1.231, 1.321)
                base_box(0.469, 0.48, eaves - 1.196, 1.196)
                beam((0, 0, 5.328), (-s * 1.661, 0, 6.977), 0.204, pitchpine, 0.019)
        for t in sides:
            with at((s * 5.801, t * 3.033, deck), rot=(0, 0, P / 2)):
                garden_rail(6.174, 1.046, vermilion, "cross")
        for i in range(6):
            z = deck - i * deck / 6
            y = -depth / 2 - 0.146 - i * 0.354
            box((x, y, z * 0.5), (2.043, 0.441, z), sillstone, 0.019)
            base_box(2.037, 0.421, z, 0, x, y)
        with at((s * 5.61, 0, 6.383), rot=(0, 0, s * P / 2)):
            box((0, 0.063, 0), (12.526, 0.247, 1.144), hearth, 0.071)
            for j, x in enumerate(row(7, 1.736)):
                with at((x, -0.081, 0)):
                    frame_lite(1.387, 0.743, oldwhite, 2, 1, 0.12, "305877")
    gable(
        width,
        depth,
        eaves,
        3.094,
        hearth,
        iceblue,
        rim=biscuit,
        over=0.566,
        ends=lambda j: None,
        profile="seam",
    )
    snow_cap(width, depth, eaves, 3.094, 0.577, depth=0.315)
    for y in row(4, 3.613):
        box((0, y, 7.013), (11.766, 0.287, 0.291), umberbeam, 0.024)
    for j in [0, 1]:
        with at(rot=(0, 0, j * P)):
            box((0, -6.177, 7.066), (12.128, 0.307, 0.364), umberbeam, 0.044)
            box((0, -6.244, 7.295), (11.663, 0.164, 0.269), winter, 0.043)
            if j == 0:
                for n in sides:
                    x0 = n * 4.892
                    box((x0, 0, 6.432), (1.118, 0.188, 0.817), hearth, 0.043)
                    enamel(
                        (x0, -0.123, 6.419),
                        "1" if n < 0 else "2",
                        0.532,
                        winter,
                        name=None,
                    )
                    beam((x0, 0, 6.734), (x0, 0, 7.051), 0.128, gun)
                clock13((0, -6.414, 8.637), 0.998, patina, winter, "Station")
                for t in sides:
                    crest((t * 2.718, -6.332, 7.736), 0.825, winter)
            else:
                box((0, -6.371, 8.241), (5.241, 0.246, 1.145), juniper, 0.076)
                enamel((0, -6.502, 8.242), "SUMMIT", 0.708, winter, width=4.412)
    # The moving wheel, the cable and the hub meet with a small radial running gap.
    hub = (0, 0.528, h)
    cyl((0, 0.528, 6.751), 0.267, 0.749, gun, n=12)
    box((0, 0.53, 7.063), (11.329, 0.643, 0.391), umberbeam, 0.043)
    with part("Bullwheel", hub), at(hub):
        cyl(O, 0.622, 0.467, hearth, n=22, b=0.061)
        cyl((0, 0, -0.256), 0.447, 0.136, brass, n=14, b=0.032)
        for z in [-0.093, 0.093]:
            ring((0, 0, z), 2.614, 0.107, hearth, n=40, k=7)
        for j in range(12):
            a = j * T / 12
            beam(radial(a, 0.536), radial(a, 2.661), (0.181, 0.154), hearth, 0.021)
            cyl(radial(a, 0.492, -0.226), 0.073, 0.099, chrome, n=8)
    motion("Bullwheel", "y")
    animate("Bullwheel", 42)
    tube(
        [
            (gauge * cos(i * P / 30), 0.528 + gauge * sin(i * P / 30), h)
            for i in range(31)
        ],
        0.048,
        iron,
        n=8,
    )
    # Fixed return saddle and stay at the far tangent of the wheel.
    box((0, 3.374, 6.322), (0.413, 0.171, 0.396), gun, 0.013)
    beam((0, 3.374, 6.447), (0, 5.429, 7.039), 0.174, hearth, 0.012)
    box((0, -3.684, 7.082), (11.277, 0.489, 0.411), umberbeam, 0.028)
    for i, s in enumerate(sides):
        x = s * gauge
        stop = -5.531
        stick((x, stop - 1.943, h), (x, 0.528, h), 0.04, iron, n=10)
        socket(f"Cable{i}", (x, stop, h))
        # Keep the receiving span outside the cable guide and its guards.
        with at((x, -3.684, h)):
            cyl((0, 0, 0.256), 0.211, 0.31, gun, X, n=12)
            for t in sides:
                box((t * 0.196, 0, 0.483), (0.123, 0.369, 0.682), hearth, 0.019)
        if i == 0:
            note(receive=dict(slot="Cable0", default=1203, yaw=180, attach="Wire"))
    socket("Entry", (4.911, -8.976, 0))


def ski_jump():
    from roadbed import Run

    edit(
        "Widened the starting deck for the pickup. The icy course drops from a flat run-in through a shallow bowl, then rises to a marked take-off edge. A starter hut, timing lights and a steel access ladder stand outside the rails."
    )
    width = 4.579
    length = 26.923
    deck = 10.701
    flat = 0.249

    class Descent(Run):
        def p(self, t, x=0, z=0):
            u = max(0, (t - flat) / (1 - flat))
            return V(
                (x, (t - 0.5) * length, z + deck - 6.66 * u * u * (3 - 2 * u) + u**5)
            )

        def tangent(self, t):
            u = max(0, (t - flat) / (1 - flat))
            return V(
                (0, length, (-39.96 * u * (1 - u) + 5 * u**4) / (1 - flat))
            ).normalized()

    run = Descent(length, width=width, sections=56, angle=0)
    run.path("ice", "FlyingFox", "In", "Out", "road", single=True)
    run.ribbon(
        [(-2.301, 0), (-1.772, 0), (0, 0), (1.771, 0), (2.301, 0)],
        "b9e2ef",
        shade=lambda t, x, z, i, j: mix(
            "73b4d5", winter, 0.767 - 0.291 * cos(x * 1.744) + 0.067 * sin(t * 31.41)
        ),
    )
    for s in sides:
        run.ribbon(
            [
                (s * 2.278, -0.183),
                (s * 2.422, -0.313),
                (s * 2.536, -0.152),
                (s * 2.531, 0.214),
                (s * 2.371, 0.294),
                (s * 2.279, 0.214),
            ],
            hearth,
            reverse=s < 0,
        )
        run.painted(s * 2.067, 0.089, iceblue, z=0.004)
        run.painted(s * 0.462, 0.069, snow, z=0.003)
        beam0 = [run.p(t, s * 2.349, -0.288) for t in run.marks()]
        tube(beam0, 0.131, gun, n=8)
    # Form a directional chord from the final metre of the actual meshes.
    for i in range(3):
        a = 0.891 + i * 0.033
        run.ribbon(
            [(-1.516, 0.006), (1.516, 0.006)],
            hearth if i == 2 else blueice,
            a,
            a + 0.012,
        )
    run.ribbon([(-2.354, -0.212), (2.354, -0.212)], gun, reverse=True)
    for t in (0, 1):
        p = run.p(t)
        box((0, p.y, p.z - 0.118), (4.944, 0.051, 0.212), steel, 0.014)
    pairs = []
    for j in range(7):
        t = 0.027 + j * 0.155
        p = run.p(t)
        z = p.z - 0.423
        y = p.y
        for s in sides:
            x = s * 1.913
            box((x, y, 0.28), (0.891, 1.223, 0.56), "818089", 0.048)
            box((x, y, z * 0.5), (0.274, 0.363, z), gun, 0.034)
            box((x, y, 0.713), (0.387, 0.44, 0.361), hearth, 0.028)
            if pairs:
                last, h = pairs[-1]
                beam((x, y, z - 0.173), (x, last, 0.638), (0.156, 0.146), steel, 0.014)
            if j < 2:
                beam((x, y, 0.506), (-x, y, z - 0.181), 0.119, steel)
            base_box(0.567, 0.816, z, 0, x, y)
        pairs.append((y, z))
        beam((-2.476, y, z), (2.476, y, z), 0.318, gun, 0.026)
    for s in sides:
        with at(run.p(1, s * 2.416, 0.134)):
            mast(O, 2.033, "Fef5c32", 0.831)
        for t in [0.673, 0.739, 0.808, 0.879]:
            with at(run.p(t, s * 2.369, 0.13)):
                cyl((0, 0, 0.378), 0.049, 0.876, gun, n=9)
                ell((0, 0, 0.824), 0.104, "Lffde6b", n=10)
    # The timekeeper can see the run through the glazed booth.
    y0 = run.p(0.123).y
    with at((-4.179, y0, deck)):
        box((0, 0, -0.233), (3.667, 4.195, 0.472), gun, 0.058)
        box((0, 0, 0.659), (3.034, 3.579, 1.337), hearth, 0.062)
        box((0, 0, 2.006), (2.861, 3.442, 1.406), "256184", 0.077)
        for j, d in four_sides(2.931, 3.381):
            for x in row(4, (d - 0.067) / 3):
                box((x, 0, 2.034), (0.107, 0.121, 1.47), biscuit, 0.014)
            if j in (0, 2):
                with at((0, -0.126, 0.719)):
                    enamel(O, "FOX", 0.556, winter, track=3, name=None)
        box((0, 0, 2.791), (3.462, 4.013, 0.238), hearth, 0.044)
        box((0, 0, 3.037), (3.601, 4.156, 0.38), snow, 0.17)
        mast((0, 0, 3.118), 1.975, "Fde482d", 1.237)
        for y in [-1.421, 1.421]:
            box((-1.19, y, -deck * 0.5), (0.281, 0.312, deck), gun, 0.026)
            beam((-1.19, y, -2.978), (1.491, y, -0.283), 0.239, gun, 0.017)
            base_box(0.315, 0.341, deck, -deck, -1.19, y)
        for x in [-0.411, 0.411]:
            cyl((x, -2.229, -deck * 0.5), 0.052, deck, gun, n=8)
        for i in range(32):
            z = -deck + 0.236 + 0.327 * i
            cyl((0, -2.229, z), 0.046, 0.892, steel, X, n=9)
        for s in sides:
            beam((s * 0.391, -2.272, -0.211), (s * 0.391, -1.765, -0.211), 0.123, gun)
        socket("Entry", (0, -3.082, -deck))
    # Three-part starting signal. The arm lifts away from the deck.
    with at((2.959, y0 + 1.868, deck)):
        beam((0, 0, -0.399), (-1.237, 0, -0.364), 0.187, gun)
        cyl((0, 0, 1.294), 0.111, 3.483, iron, n=9)
        box((0, 0, 2.336), (0.563, 0.356, 1.422), midnight, 0.092)
        for j, col in enumerate([green, gold, cherry]):
            disk((0, -0.187, 1.897 + j * 0.426), 0.168, 0.193, gloss(col), n=12)
        box((0, 0, 3.088), (0.292, 0.258, 0.221), gun, 0.024)
        disk((0, -0.198, 3.106), 0.114, 0.293, steel, n=10)
        with part("Signal", (0, -0.463, 3.106)):
            disk((0, -0.463, 3.106), 0.172, 0.218, hearth, n=12)
            box((0.652, -0.461, 3.106), (1.167, 0.128, 0.183), hearth, 0.033)
            box((1.059, -0.461, 3.106), (0.192, 0.142, 0.195), winter, 0.024)
        motion("Signal", "z", [0, 91])
    socket("Lip", (0, y0, deck))
    socket("Jump", run.p(1))
    note(jump_course="FlyingFox", launch=dict(vehicle=1, slot="Lip", yaw=180))


def bronze_sled():
    edit(
        "Set a bent copper racing sled on a turntable in the snow. Added curled runners, a pull loop and brass cross-ties. The timber seat tips uphill over a fluted greenstone pedestal and an engraved winner’s plaque."
    )
    greenstone = "4c756d"
    turned(
        O,
        [
            (3.744, 0),
            (3.861, 0.137),
            (3.806, 0.243),
            (3.084, 0.377),
            (2.862, 0.814),
            (2.796, 0.923),
            (2.423, 0.978),
        ],
        "738899",
        n=20,
        shade=lambda a, r, z, i: mix("5e7481", "afbdc4", z),
    )
    for j in range(12):
        with at(rot=(0, 0, j * T / 12)):
            oval_form(
                (0, -3.381, 0.273),
                (0.974, 0.49, 0.243),
                snow,
                (0.23, 0, 0),
                n=10,
                m=5,
                warp=lambda q: q * (1 + 0.062 * sin(q.x * 4.441)),
            )
    turned(
        O,
        [
            (2.762, 0.88),
            (2.897, 1.037),
            (2.723, 1.174),
            (2.379, 1.683),
            (2.306, 1.778),
            (2.089, 1.878),
        ],
        greenstone,
        n=20,
        shade=lambda a, r, z, i: tone(greenstone, 0.913 + 0.132 * cos(10 * a)),
    )
    ring((0, 0, 1.079), 2.823, 0.079, brass, n=20, k=6)
    with at((0, -2.523, 1.336), rot=(-0.439, 0, 0)):
        box(O, (2.713, 0.294, 0.713), brass, 0.117)
        enamel((0, -0.159, 0.01), "1926", 0.377, midnight, track=2.677, width=1.677)
        for s in sides:
            star((s * 1.051, -0.144, 0), 0.167, gilt, depth=0.101)
    post_box(O, 3.497, 0.974)
    post_box((0, 0, 0.842), 2.649, 1.033)
    with at((0, 0, 1.891)), part("Sled"):
        cyl((0, 0, 0.076), 1.987, 0.139, copper, n=24, b=0.025)
        for s in sides:
            with at(rot=(0, 0, 1.432)):
                with at((s * 0.971, 0, 0.071), rot=SIDE):
                    poly(
                        [(-0.312, 0), (1.721, 0), (1.621, 0.271), (-0.311, 1.072)],
                        0,
                        0.201,
                        brass,
                    )
        with at((0, 0, 0.996), rot=(-0.363, 0, 1.432)):
            for s in sides:
                x = s * 0.972
                path = [(x, 2.447, 0.047), (x, 2.226, 0), (x, -1.768, 0)]
                path += bez(
                    [
                        (x, -1.766, 0.0),
                        (x, -2.893, 0.02),
                        (x, -3.011, 1.133),
                        (x, -2.103, 1.438),
                    ],
                    9,
                )[1:]
                path += bez(
                    [
                        path[-1],
                        (x, -1.817, 1.538),
                        (x, -1.433, 1.227),
                        (x, -1.624, 1.126),
                    ],
                    8,
                )[1:]
                flute(path, 0.119, copper, ry=0.104, right=X, n=10, q=0.563)
                tube(
                    [V(q) + V((0, 0, -0.078)) for q in path[:12]], 0.051, "Hffca76", n=7
                )
                for y in [-1.439, -0.121, 1.486]:
                    beam(
                        (x, y, 0.052),
                        (s * 0.728, y - 0.229, 0.918),
                        (0.121, 0.141),
                        gilt,
                        0.023,
                    )
                    cyl((x, y, 0.04), 0.138, 0.267, brass, X, n=10)
                tube(
                    [(x, -1.679, 1.186), (x, -1.348, 1.078), (x, 2.31, 1.079)],
                    0.067,
                    brass,
                    n=8,
                )
            for y in [-1.721, -0.349, 1.207, 2.016]:
                beam((-0.999, y, 0.914), (0.999, y, 0.914), 0.121, copper)
            for x in row(6, 0.281):
                box((x, 0.219, 0.993), (0.249, 4.176, 0.144), stain(biscuit), 0.054)
                for t in [-1.667, 2.148]:
                    cyl((x, t, 1.074), 0.049, 0.052, gilt, n=8)
            curl(
                [
                    (-0.977, -2.117, 1.377),
                    (-0.401, -3.093, 1.144),
                    (0.413, -3.093, 1.147),
                    (0.981, -2.12, 1.38),
                ],
                0.051,
                pitchpine,
                n=8,
            )
            for t in sides:
                for y in [-1.414, 1.745]:
                    stick(
                        (t * 0.753, y, 0.922), (t * 0.961, y, 1.077), 0.071, brass, n=8
                    )
    motion("Sled", "y")
    animate("Sled", 9)
    socket("Entry", (0, -4.494, 0))


def yeti_pass():
    edit(
        "Formed an arch out of tilted ice buttresses and wrapped the summit mascot over it. A pair of stone horns, a woollen scarf, four blunt fingers and tufts of fur break the outline. Both pupils follow one side-to-side glance."
    )
    fur = "af5f8f2"
    pale = "e6f4ec"
    for s in sides:
        with at((s * 4.742, 0, 0)):

            def ice_color(v, i, a):
                return tone(blueice, 0.783 + 0.239 * i / 6 + 0.052 * cos(a * 7))

            sections(
                [
                    (0, 2.133, 3.049),
                    (0.318, 2.262, 3.171),
                    (0.894, 2.104, 3.027),
                    (2.144, 1.887, 2.949, 0.073, -s * 0.129),
                    (3.884, 1.798, 2.641, -0.117, -s * 0.379),
                    (4.672, 1.542, 2.47, -0.051, -s * 0.584),
                    (5.629, 1.219, 2.164, -0.014, -s * 0.66),
                ],
                blueice,
                n=12,
                q=0.61,
                shade=ice_color,
            )
            base_box(3.479, 5.733, 4.716, 0, -s * 0.27)
            for j in range(5):
                a = j * 0.614 - P / 2
                with at(
                    (s * 0.732 + s * 0.963 * cos(a), 2.079 * sin(a), 0),
                    rot=(0, 0.101 * s, a * s),
                ):
                    u = 2.146 + 0.667 * sin(1.97 * j)
                    sections(
                        [
                            (0, 0.813, 0.853),
                            (u * 0.749, 0.583, 0.511),
                            (u * 0.911, 0.531, 0.436),
                            (u, 0.194, 0.131),
                        ],
                        frost,
                        n=7,
                        q=0.737,
                    )
            oval_form((0, -0.261, 4.122), (1.822, 2.263, 1.119), fur, q=0.82, n=15, m=8)
            for j in range(4):
                x = (j - 1.423) * 0.783
                z = 3.658 + 0.211 * sin(j * 0.841)
                y = -2.327 + 0.12 * x * x
                oval_form(
                    (x, y, z),
                    (0.497, 0.648, 1.076 - 0.164 * (j % 3)),
                    fur,
                    rot=(-0.122, 0.161 * s, 0.093 * x),
                    q=0.813,
                    n=12,
                    m=7,
                    shade=lambda v: mix("8cbfd2", snow, 0.692 + 0.295 * v.z),
                )
                oval_form(
                    (x, y - 0.404, z - 0.484),
                    (0.298, 0.217, 0.345),
                    "99c8cf",
                    rot=(-0.119, 0, 0),
                    n=9,
                    m=5,
                )
            for j in range(3):
                with at((-0.481 * s + j * 0.522, -2.641, 0.108)):
                    ell(
                        (0, 0, 0.147),
                        (0.866, 0.684, 0.377 + 0.144 * j),
                        snow,
                        n=11,
                        m=5,
                    )
        # Temple locks and ridged horns.
        for j in range(3):
            p = (s * (3.263 + 0.369 * j), -0.992, 7.687 - 0.324 * j)
            lock(
                [
                    p,
                    (s * (4.029 + 0.334 * j), -1.462, 7.843 - 0.447 * j),
                    (s * (5.231 + 0.311 * j), -1.279, 6.963 - 0.658 * j),
                ],
                0.818,
                fur,
                thick=0.604,
                right=Y,
                n=11,
                steps=9,
            )
        horn = bez(
            [
                (s * 3.294, -0.281, 8.042),
                (s * 4.356, -1.462, 8.022),
                (s * 5.413, -1.116, 9.477),
                (s * 4.62, -0.663, 10.584),
            ],
            12,
        )
        radii = [0.841 * (1 - i / 12) ** 0.681 + 0.021 for i in range(13)]
        flute(
            horn,
            radii,
            "e5b269",
            right=Y,
            n=14,
            colors=lambda j, a: mix(
                "b46b37", "fae6ae", 0.151 + 0.052 * j + 0.143 * sin(a)
            ),
        )
        for j in [3, 5, 7]:
            axis = V(horn[j + 1]) - V(horn[j - 1])
            ring(horn[j], radii[j], 0.043, "eaa957", axis, n=14, k=6)
    # The red scarf can be read from behind the gate.
    oval_form((0, 0.312, 5.659), (4.881, 2.436, 0.849), "Fbd3438", q=0.768, n=23, m=9)
    for j in range(2):
        with at(
            (3.517 + j * 0.626, 2.596, 5.031), rot=(0, 0.221 if j == 0 else -0.304, 0)
        ):
            box((0, 0, -0.347), (0.667, 0.381, 3.385 - j * 0.459), "Fc73436", 0.155)
            for t in [-1, 1]:
                box((0, 0, -1.516 + 0.194 * t), (0.681, 0.399, 0.158), cream, 0.046)
            ell((0, -0.112, 1.006), (0.579, 0.547, 0.633), "Fc73436", n=11)
    base_box(8.687, 4.893, 2.381, 4.942)
    oval_form(
        (0, 0, 7.433),
        (4.897, 3.029, 2.843),
        fur,
        q=0.827,
        n=28,
        m=16,
        shade=lambda v: mix("a3cfdd", "fffdfa", 0.617 + 0.379 * v.z),
    )
    for i in range(9):
        a = 0.225 * i
        x = (i - 4) * 0.656
        z = 9.673 - 0.061 * x * x
        lock(
            [
                (x, -1.186, z - 0.541),
                (x + 0.141, -1.422, z + 0.771),
                (x + 0.819, -1.351, z + 1.024 - 0.291 * cos(5 * a)),
            ],
            0.571,
            fur,
            thick=0.597,
            right=X,
            n=9,
            steps=7,
        )
    oval_form((0, -2.946, 6.849), (2.923, 0.606, 1.662), "aabdeea", n=22, m=12, q=0.747)
    for s in sides:
        oval_form((s * 1.211, -3.408, 7.146), (0.877, 0.376, 0.93), "f7fb0c2", n=14, m=9)
        # Felt socket that the sewn bead slides across.
        disk((s * 1.211, -3.707, 7.179), 0.661, 0.232, "f5d8ea0", n=18, b=0.096)
        with at((s * 1.093, -3.421, 5.737), rot=(0, -0.147 * s, 0)):
            turned(
                O,
                [(0.041, -1.013), (0.253, -0.556), (0.293, -0.126), (0.241, 0.134)],
                ivory,
                n=12,
            )
        curl(
            [
                (s * 0.702, -3.493, 8.406),
                (s * 1.221, -3.431, 8.43),
                (s * 1.563, -3.411, 8.319),
                (s * 2.056, -3.264, 7.98),
            ],
            0.116,
            sapphire,
            k=8,
            n=8,
        )
        ell((s * 2.177, -3.361, 6.483), (0.411, 0.153, 0.247), "ef9d98", n=12)
    with part("Gaze", (0, -3.899, 7.194)):
        for s in sides:
            x = s * 1.155
            ell((x, -3.942, 7.196), (0.43, 0.105, 0.45), "J15110f", n=18, m=11)
    motion("Gaze", "x", [-0.183, 0.183], "slide")
    animate("Gaze", 0.081, wave=0.178)
    oval_form((0, -3.617, 6.559), (0.866, 0.574, 0.524), sapphire, n=15, m=8, q=0.872)
    for t in sides:
        ell((t * 0.341, -4.117, 6.419), (0.199, 0.093, 0.128), midnight, n=9, m=5)
    curl(
        [
            (-1.169, -3.437, 5.918),
            (-0.559, -3.542, 5.579),
            (0.502, -3.542, 5.556),
            (1.178, -3.428, 5.939),
        ],
        0.07,
        midnight,
    )
    crossing(4.786, 4.644, 4.417)


def fishing_village():
    edit(
        "Made the three fishing shacks separate log huts on runners. Numbered doors open onto their own ice holes and tackle benches. A line over the middle hole pays out as the float bobs."
    )
    for i, (x, y, a, c) in enumerate(
        [
            (-5.433, 0.481, -0.149, vermilion),
            (0, 2.327, 0.034, juniper),
            (5.399, -0.334, 0.206, board("d99334")),
        ]
    ):
        with at((x, y, 0), rot=(0, 0, a)):
            z = 0.347
            w = 3.529
            d = 3.452
            h = 2.521
            for s in sides:
                path = [
                    (s * 1.567, 1.922, 0.121),
                    (s * 1.567, -1.867, 0.121),
                    (s * 1.567, -2.161, 0.279),
                    (s * 1.567, -2.352, 0.543),
                ]
                flute(path, 0.132, umberbeam, ry=0.109, right=X, n=9, q=0.677)
            box((0, 0, z - 0.107), (3.811, 3.741, 0.214), biscuit, 0.027)
            base_box(w, d, 3.169)
            key = f"Hatch{i}"
            side = [
                hatch(
                    -0.047,
                    1.089,
                    0.947,
                    1.007,
                    "hood",
                    c,
                    cols=2,
                    rows=2,
                    glass_col="f5b35c",
                )
            ]
            front = [
                entry(
                    -0.68,
                    1.091,
                    0,
                    2.086,
                    c=umberbeam,
                    number=str(11 + i),
                    name=key,
                    key=f"Shack{i}",
                ),
                hatch(
                    0.871,
                    0.894,
                    0.952,
                    0.959,
                    "plain",
                    juniper,
                    cols=2,
                    rows=2,
                    glass_col="ffc065",
                ),
            ]
            timbers(w, d, z, h, [front, side, [], side], c, 0.374)
            gable(
                w,
                d,
                z + h,
                1.198,
                c,
                umberbeam,
                rim=biscuit,
                over=0.394,
                profile="seam",
                ends=lambda j: None,
                name=f"Roof{i}",
            )
            snow_cap(w, d, z + h, 1.198, 0.419, depth=0.269, drip=False)
            for s in sides:
                box((0, s * 2.212, 4.049), (0.361, 0.169, 0.317), frost, 0.031)
            box((0.983, 1.033, z + 3.317), (0.536, 0.554, 1.214), iron, 0.028)
            cyl((0.983, 1.033, z + 4.229), 0.197, 0.948, gun, n=10)
            cyl((0.983, 1.033, z + 4.547), 0.316, 0.146, iron, r2=0.149, n=10)
            ell((0.983, 1.033, z + 4.633), (0.264, 0.262, 0.118), snow, n=10, m=5)
            life_ring((0, d * 0.5 + 0.349, 1.543), 0.609, (0, 0, P))
            for j in range(5):
                with at((rng().uniform(-1.364, 1.367), d * 0.5 + 0.223, 0.036)):
                    oval_form((0, 0, 0.093), (0.861, 0.557, 0.331), snow, n=9, m=5)
            with at((0.971, -3.089, 0.0)):
                turned(
                    O,
                    [
                        (0.911, 0.0),
                        (0.993, 0.061),
                        (0.824, 0.158),
                        (0.742, 0.169),
                        (0.669, 0.096),
                        (0.618, 0.033),
                    ],
                    frost,
                    n=18,
                    shade=lambda a, r, z, j: mix(
                        "75b5c5", "edfffd", min(0.999, z * 5.341)
                    ),
                )
                cyl((0, 0, 0.078), 0.703, 0.061, "287692", n=20)
                ring((0, 0, 0.109), 0.459, 0.014, "69b3d3", n=17, k=5)
                socket(f"Fish{i}", (0, 0, 0.1085))
                # Leaning rod planted between the hole and a low seat.
                with at((0.937, 0.571, 0)):
                    box((0, 0, 0.209), (0.459, 0.531, 0.419), biscuit, 0.037)
                    box((0, 0, 0.441), (0.602, 0.733, 0.089), hearth, 0.027)
                    cyl((0, 0, 0.561), 0.206, 0.211, chrome, n=11)
                tip = (0, 0, 1.787)
                rod = bez(
                    [
                        (0.972, 0.607, 0.439),
                        (0.812, 0.463, 1.726),
                        (0.341, 0.117, 1.947),
                        tip,
                    ],
                    8,
                )
                tube(rod, 0.034, umberbeam, n=7)
                if i == 1:
                    with part("Line", (0, 0, 1.736)):
                        cyl((0, 0, 1.067), 0.011, 1.336, cream, n=7, b=0)
                    with part("Bob", (0, 0, 0.402)):
                        cyl((0, 0, 0.309), 0.059, 0.157, red, n=9)
                        ell((0, 0, 0.223), (0.109, 0.103, 0.107), porcelain, n=10)
                    motion("Bob", "y", [0, 0.171], "slide")
                    note(falls=[dict(cable="Line", driver="Bob", length=1.334)])
                    animate("Bob", 0.573, start=0.084, wave=0.081)
                else:
                    cyl((0, 0, 0.957), 0.012, 1.671, cream, n=7)
                    ell((0, 0, 0.154), (0.117, 0.113, 0.091), red, n=9)
    socket("Entry", (0, -4.744, 0))


def wind_cone(p, scale=1):
    with at(p, scale=scale):
        turned(
            O,
            [
                (0.319, 0),
                (0.374, 0.147),
                (0.351, 0.226),
                (0.173, 0.397),
                (0.114, 0.418),
                (0.059, 3.823),
            ],
            gun,
            n=10,
        )
        for j in range(4):
            cyl((0, 0, 0.837 + 0.719 * j), 0.109, 0.209, hearth if j % 2 else snow, n=9)
        with at((0, 0, 3.946)), part("Direction"):
            cyl(O, 0.126, 0.226, brass, n=10)
            for t in sides:
                stick(O, (0.506, 0.31 * t, 0), 0.029, porcelain, n=7)
            ring((0.506, 0, 0), 0.316, 0.038, hearth, X, n=14, k=6)

            def end(t, a):
                r = 0.318 - 0.186 * t
                return (
                    0.504 + 2.917 * t,
                    r * cos(a) + 0.113 * sin(t * 4.82),
                    r * sin(a) - 0.424 * t * t,
                )

            for j in range(7):
                col = "Fdc4639" if j % 2 == 0 else "Ffffbd9"
                surface(
                    [
                        [end((j + u * 0.5) / 7, k * T / 12) for k in range(13)]
                        for u in range(3)
                    ],
                    col,
                    back=col,
                    thickness=0.022,
                )
    motion("Direction", "y")
    animate("Direction", 0.074, start=21, wave=37)


def medevac():
    edit(
        "Cut a flush landing datum across the skid zone. Left the tail and rotor envelope clear between the perimeter beacons, windsock, medicine locker and the descending stretcher ramp."
    )
    h = 0.711
    r = 6.517
    n = 16
    turned(
        O,
        [
            (r - 0.481, 0),
            (r + 0.029, 0.219),
            (r, 0.482),
            (r + 0.061, 0.592),
            (r + 0.061, h - 0.069),
            (r, h),
        ],
        "576576",
        n=n,
        shade=lambda a, R, z, j: mix("333943", "647281", z / h),
    )
    # Inset H surfaces share one exact top for the skids.
    box((0, 0, h - 0.012), (3.188, 0.563, 0.036), porcelain, 0.006)
    for s in sides:
        box((s * 1.784, 0, h - 0.013), (0.569, 4.176, 0.038), porcelain, 0.008)
    turned(
        O,
        [
            (4.846, h - 0.037),
            (4.846, h + 0.007),
            (4.556, h + 0.007),
            (4.556, h - 0.033),
        ],
        porcelain,
        n=56,
        closed=True,
    )
    for j in range(n):
        a = j * T / n
        with at(rot=(0, 0, a)):
            w = (r + 0.066) * sin(P / n)
            y = -r * cos(P / n)
            # Chamfered pads and recessed light pockets leave an opening for the ramp.
            if j != 0:
                box((0, y + 0.124, h + 0.046), (2 * w, 0.187, 0.156), gun, 0.034)
                for t in sides:
                    box(
                        (t * w * 0.566, y + 0.119, h + 0.124),
                        (0.684, 0.192, 0.027),
                        gold,
                        0.006,
                    )
            box((w, y + 0.194, h + 0.094), (0.441, 0.369, 0.21), hearth, 0.023)
            cyl((w, y + 0.194, h + 0.247), 0.132, 0.183, gun, n=11, b=0.023)
            ell((w, y + 0.194, h + 0.352), (0.111, 0.111, 0.144), lamp, n=10, m=5)
            for i in range(2):
                offset = (j + (0.217 if i == 0 else 0.741)) * T / n
                p = radial(offset, r - 0.712, h - 0.041)
                cyl(p, 0.068, 0.092, steel, n=8, b=0.015)
            if j % 2 == 1:
                base_box(4.793, 11.951, h)
    # Direction of final approach, painted just within the white ring.
    poly(
        [
            (-0.522, -3.112),
            (0, -3.594),
            (0.527, -3.123),
            (0.53, -3.466),
            (0.0, -3.982),
            (-0.513, -3.451),
        ],
        h - 0.011,
        0.036,
        gold,
    )
    with at((0, -6.089, 0), rot=SIDE):
        poly(
            [(-2.682, 0), (0.369, 0), (0.358, 0.682), (-0.419, 0.725), (-2.679, 0.086)],
            0,
            2.201,
            gun,
        )
    for s in sides:
        x = s * 1.014
        beam((x, -8.737, 0.103), (x, -6.481, 0.712), (0.087, 0.101), hearth, 0.019)
        box((x, -6.401, 0.358), (0.141, 0.273, 0.696), gun, 0.017)
    for i in range(4):
        t = i / 4
        base_box(2.154, 0.568, 0.147 + 0.55 * t, 0, 0, -8.432 + t * 2.27)
    socket("Entry", (0, -9.012, 0))
    dropoff("Touchdown", (0, 0, h + 0.006), 1200)
    source.model.info["receive"]["origin"] = True
    with at((6.673, 0.116, 0)):
        box((0, 0, 0.297), (1.321, 1.713, 0.594), gun, 0.082)
        wind_cone((0, 0, 0.557), 1.064)
        base_box(0.922, 1.386, 4.593)
    with at((-6.588, 0.116, 0.0)):
        box((0, 0, 0.298), (1.773, 3.796, 0.596), gun, 0.051)
        base_box(1.792, 3.793, 2.296)
        box((0, 0, 1.413), (1.238, 2.921, 1.661), hearth, 0.056)
        box((0, 0, 2.294), (1.329, 3.037, 0.167), winter, 0.026)
        for j, d in four_sides(1.246, 2.952):
            z = 1.471
            box((0, -0.037, z), (0.793, 0.091, 0.226), winter, 0.011)
            box((0, -0.037, z), (0.224, 0.093, 0.802), winter, 0.011)
            if j % 2:
                for s in sides:
                    for y in [0.992, 1.828]:
                        box(
                            (s * 1.316, -0.037, y), (0.137, 0.187, 0.193), chrome, 0.026
                        )


def ice_house():
    edit(
        "Laid a hollow dome of individually battered snow blocks with offset joints. The blue vestibule opens into a lantern-lit room. A carved ice display holds the snow globe and two low bunks leave a central aisle."
    )
    r = 5.691
    z = 0.233
    turned(O, [(r + 0.239, 0), (r + 0.177, 0.127), (r - 0.063, z)], "97cbdc", n=32)
    post_box(O, r, z)
    rings = 10
    for j in range(rings):
        a0 = (j / rings) * 1.518
        a1 = ((j + 1) / rings) * 1.518
        count = round(21.617 * cos(a0)) + 2
        dt = T / count
        for k in range(count):
            a = (k + (0.5 if j % 2 else 0.0)) * dt - P / 2
            omit = j < 4 and (sin(a) < 0 and abs(cos(a)) < 0.25)
            if omit:
                continue
            rows = []
            c = stain("dbedf1", 0.047)
            # Four independently inset corners make visible narrow mortar lines.
            for f in [0, 0.087, 0.906, 1]:
                e = min(1, max(0, abs(f - 0.497) * 2.47 - 0.77))
                ang = a0 + 0.00022 + (a1 - a0 - 0.00044) * f
                rad = r * cos(ang)
                half = 0.497 * dt - 0.043 * e * dt
                rr = 0.025 * e
                corners = []
                for t in [-1, -0.322, 0.322, 1]:
                    corners.append(radial(a + t * half, rad - rr, z + r * sin(ang)))
                for t in [1, 0.322, -0.322, -1]:
                    corners.append(
                        radial(
                            a + t * half, max(0.061, rad - 0.604 + rr), z + r * sin(ang)
                        )
                    )
                rows.append(corners)
            skin(rows, c)
            if j == 1:
                with at(rot=(0, 0, a + P / 2)):
                    base_box(1.621, 0.597, 3.14, 0.142, 0, -5.116)
    ell((0, 0, 5.838), (0.978, 0.884, 0.224), snow, n=16, m=6)
    mast((0, 0, 5.881), 1.991, "Fec4934", 1.165)
    # The cut-out in the dome overlaps a short blue porch with a snow hood.
    with at((0, -5.288, z)):
        w = 3.158
        d = 3.983
        front = [
            entry(
                0, 1.338, 0, 2.211, iceblue, "9", "Door", "Vestibule", stepstone=False
            )
        ]
        level(w, d, 0, 2.819, blueice, [front, [], None, []], cornice=frost)
        box((0, 0, -z * 0.5), (w + 0.093, d + 0.062, z), frost, 0.019)
        box((0, 0, 2.812), (w + 0.093, d + 0.117, 0.163), darkice, 0.043)
        gable(
            w,
            d,
            2.858,
            0.837,
            frost,
            iceblue,
            over=0.223,
            rim=winter,
            ends=lambda j: None,
            profile="seam",
        )
        snow_cap(w, d, 2.858, 0.837, 0.27, depth=0.168, drip=False)
        starflake((0, -2.121, 2.892), 0.571, iceblue)
        for t in sides:
            lantern_bracket((t * 1.18, -2.072, 2.137), 1.316)
            base_box(0.234, d, 2.767, 0, t * w * 0.5)
            for j in range(4):
                ell(
                    (t * 1.684, 0.911 - j * 0.856, 0.083),
                    (0.667, 0.827, 0.264 + 0.21 * sin(2.33 * j)),
                    snow,
                    n=10,
                    m=6,
                )
        socket("Entry", (0, -3.989, -z))
    for j in range(2):
        h = z - j * 0.116
        box(
            (0, -7.437 - j * 0.447, h * 0.5),
            (2.192 + j * 0.296, 0.439, h),
            winter,
            0.016,
        )
    with at((0, 1.368, z)):
        turned(
            O,
            [
                (0.89, 0),
                (0.932, 0.079),
                (0.754, 0.264),
                (0.566, 0.531),
                (0.737, 0.723),
                (0.885, 0.924),
                (0.879, 1.017),
            ],
            blueice,
            n=10,
            shade=lambda a, r, z, k: mix("97e0e3", "416e97", z * 0.479),
        )
        cyl((0, 0, 1.036), 0.918, 0.102, frost, n=12, b=0.027)
        dropoff("Globe", (0, 0, 1.087), 258)
    for s in sides:
        with at((s * 3.392, 0.419, z)):
            box((0, 0, 0.276), (1.484, 3.071, 0.542), frost, 0.086)
            box((0, 0, 0.571), (1.371, 2.956, 0.188), "Fcf492e", 0.086)
            oval_form(
                (0, 1.116, 0.749), (0.581, 0.337, 0.143), snow, n=11, m=5, q=0.631
            )
    animate("Door", 0.037, start=-47, wave=47)
