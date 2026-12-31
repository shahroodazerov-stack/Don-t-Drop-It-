"""Lunch at the roadside. Keep recognizable labels and food components."""

from fracture15 import *
from pantry import ginger, malt, vanilla, chocolate


def basket_roll():
    lunch = Original(
        220,
        "Bread tumbled out",
        "Tipped the wickerwork onto its red liner, cracked the rim and pulled the carrying loop loose. The six scored baguettes and two rolls now land individually",
    )
    with loose(
        "Basket",
        (-0.692, 0.451),
        (1.318, 0.196, -0.162),
        origin=(0, 0, 0.271),
        kind="roll",
    ):
        lunch.take(pick=range(29), cut=plane((-0.56, 0.004, -1), -0.733, "f2c681"))
    # Cut side of the basket rim. A broken tie remains under the reed.
    with loose("Handle", (-1.04, -0.313), (0.033, -0.054, -0.389)):
        lunch.take(pick=[26], cut=plane((0.56, -0.004, 1), 0.733, "f2c681"))
        for j in range(3):
            ring((0.631 - 0.02 * j, 0.046, 0.538), 0.047, 0.007, "be7136", Y, n=10, k=5)
    layout = [
        (0.049, 0.499, -0.364),
        (0.521, 0.557, 0.269),
        (0.786, 0.027, 0.347),
        (0.182, -0.166, -0.281),
        (-0.381, -0.486, -0.816),
        (0.212, -0.589, -1.014),
    ]
    for j, (x, y, a) in enumerate(layout):
        lunch.drop(
            "Baton" + str(j),
            (x, y),
            (-1.433 + (j % 2) * 0.074, 0.073 * j, a),
            pick=range(29 + 13 * j, 42 + 13 * j),
            kind="roll",
            support=(
                ["Baton0", "Baton1"]
                if j == 2
                else ["Baton1", "Baton2", "Baton3"] if j == 5 else []
            ),
        )
    for k, p in enumerate([(1.252, -0.596), (-0.825, -0.864)]):
        lunch.drop(
            "Roll" + str(k),
            p,
            (-0.286, 0.271, 0.342),
            pick=range(107 + k * 4, 111 + k * 4),
            kind="bounce",
        )
    crumbs((0.036, -0.157), 1.217, 0.955, [malt, "fbd589", ginger], 32, 0.021, 29)


def deconstructed_burger():
    burger = Original(
        221,
        "Stack fell apart",
        "Slipped the patty across folded lettuce and scattered the tomato slices. The onion rings, sesame crown and cloth pennant tumble separately with a smear of ketchup",
    )
    with at((-0.51, 0.176, 0)):
        burger.take(pick=range(3))
    burger.drop(
        "Patty",
        (-0.331, 0.041),
        (0.053, 0.093, 0.163),
        pick=[3, 4],
        height=0.199,
        kind="settle",
    )
    for j, (x, y, h, a) in enumerate(
        [
            (-0.439, -0.152, 0.423, 0),
            (-0.19, 0.301, 0.411, 0.063),
            (0.239, -0.513, 0.016, 0.182),
            (-0.403, -0.781, 0.023, 0.021),
            (-0.749, 0.079, 0.367, -0.18),
        ]
    ):
        burger.drop(
            "Tomato" + str(j),
            (x, y),
            (a, a, j * 0.317),
            pick=range(5 + j * 6, 11 + j * 6),
            height=h,
            kind="settle",
        )
    for j, (x, y, z, a) in enumerate(
        [
            (-0.427, 0.049, 0.503, 0.061),
            (0.094, -0.796, 0.07, -0.162),
            (-0.795, -0.569, 0.039, 0.517),
        ]
    ):
        burger.drop(
            "Onion" + str(j),
            (x, y),
            (a, -a * 0.3, 0.612 * j),
            pick=[35 + j * 2, 36 + j * 2],
            height=z,
            kind="bounce",
        )
    burger.drop(
        "Top", (0.683, 0.189), (0.057, 0.194, 0.31), pick=range(41, 81), kind="bounce"
    )
    burger.drop("Flag", (0.816, -0.655), (-1.312, 0, -0.643), pick=range(81, 87))
    pool(
        "Ketchup",
        (-0.549, -0.417),
        0.826,
        0.548,
        "Jc62623",
        0.031,
        0.078,
        3,
        12,
        "ffa975",
    )
    crumbs((0.387, -0.087), 0.896, 0.889, [malt, "fff3c1", ginger], 26, 0.023, 16)


def maple_slide():
    pancakes = Original(
        222,
        "Syrup spill",
        "Shingled the four sliding pancakes, kept their browned edges, ran syrup from the tilted stack into the road and separated the butter and blueberries",
    )
    with at((-0.573, 0.227, 0)):
        pancakes.take(
            pick=range(7),
            bend=lambda p: (
                p.x + 0.424 * max(0, p.z - 0.18),
                p.y,
                p.z - 0.212 * p.x * max(0, p.z - 0.18),
            ),
        )
    for i, (x, y, t, ang) in enumerate(
        [
            (0.017, 0.162, 0.458, 0.091),
            (0.344, 0.142, 0.413, 0.041),
            (0.722, 0.061, 0.329, 0.104),
            (1.056, -0.118, 0.217, -0.224),
        ]
    ):
        pancakes.drop(
            "Flapjack" + str(4 + i),
            (x, y),
            (ang, t, 0.17 * i),
            pick=[7 + i],
            height=[0.198, 0.124, 0.033, 0.019][i],
            kind="settle",
        )
    # Keep butter and a thin syrup cap. The rest of the maple runs downhill.
    pancakes.drop(
        "Syrup",
        (1.088, -0.128),
        (-0.224, 0.217, 0.514),
        pick=[11, 12, 13],
        height=0.02,
        scale=(1, 1, 0.462),
        kind="settle",
    )
    pancakes.drop(
        "Butter", (0.639, -0.675), (0.049, -0.035, 0.517), pick=[14], height=0.018
    )
    for j, p in enumerate(
        [(-0.882, -0.535), (-0.697, -0.49), (0.517, -0.873), (1.173, -0.675)]
    ):
        pancakes.drop(
            "Berry" + str(j),
            p,
            (0.31, 0.721, 0.516 * j),
            pick=[15 + 2 * j, 16 + 2 * j],
            kind="roll",
        )
    pool(
        "Maple", (0.673, -0.407), 1.081, 0.521, "Jb7571a", 0.035, -0.169, 6, 9, "ffb561"
    )
    for j, x in enumerate([0.372, 0.129]):
        curl(
            [
                (x, -0.302, 0.319 + j * 0.062),
                (x - 0.014, -0.411, 0.327),
                (x - 0.013, -0.439, 0.035),
                (x + 0.047, -0.467, 0.028),
            ],
            0.042,
            "Ja3461d",
        )


def noodles_to_go():
    ramen = Original(
        223,
        "Cup overturned",
        "Rolled the blue wave bowl onto its rim. The gold-banded chopsticks, two eggs, scallions and spiral fish cakes sit in a tangle of noodles and broth",
    )
    ramen.drop(
        "Cup", (-0.397, 0.294), (1.168, -0.177, -0.476), pick=range(58), kind="roll"
    )
    pool(
        "Broth", (0.267, -0.371), 1.093, 0.684, "Jdb722e", 0.032, 0.039, 3, 11, "ffbd65"
    )
    for j in range(5):
        ramen.drop(
            "Noodle" + str(j),
            (0.275 + j * 0.041, -0.389 + 0.079 * sin(3 * j)),
            (0.016 * j, 0.02, 0.71 * j),
            pick=[59 + j],
            height=0.015 + 0.014 * j,
            kind="settle",
        )
    for j, p in enumerate([(0.799, 0.024), (0.09, -0.811)]):
        ramen.drop(
            "Egg" + str(j),
            p,
            (-0.096, 0.123, 0.792 * j),
            pick=[64 + j * 2, 65 + j * 2],
            height=0.019,
            kind="bounce",
        )
    for j, p in enumerate([(0.675, -0.484), (0.931, -0.411), (-0.219, -0.535)]):
        ramen.drop(
            "Spiral" + str(j),
            p,
            (-0.073, 0.234, -0.471 + j * 0.76),
            pick=[68 + j * 2, 69 + j * 2],
            height=0.019,
            kind="bounce",
        )
    for j in range(14):
        a = j * 2.377
        x = 0.267 + 0.767 * cos(a)
        y = -0.341 + 0.492 * sin(a)
        with at((x, y, 0.036), (0, 0.091 * sin(a), a)):
            cyl(O, 0.031, 0.061, leaf, X, n=10)
            disk((0.03, 0, 0), 0.026, 0.011, "a6c561", X, n=10)
    for j, (x, y) in enumerate([(-0.381, -0.902), (1.173, 0.04)]):
        ramen.drop(
            "Stick" + str(j),
            (x, y),
            (0.049, 1.231 - 0.066 * j, 0.312 + 1.021 * j),
            pick=range(88 + j * 5, 93 + j * 5),
            kind="roll",
        )


def wonky_fondue():
    fountain = Original(
        224,
        "Bent fountain",
        "Slumped the chocolate tower towards one lip of the brass basin without disturbing the red heater or dial. A thick spill feeds the pool and shorter runs hang off the rim",
    )
    with at((-0.403, 0.031, 0)):
        fountain.take(pick=range(23))

    def bent(v):
        x, y, z = v
        a = 0.3 * soften((z - 0.482) / 0.843)
        return (
            x * cos(a) + max(0, z - 0.523) * sin(a),
            y - 0.146 * max(0, z - 0.542),
            0.52 + (z - 0.52) * cos(a) - x * sin(a),
        )

    with part("Folds", (-0.403, 0.031, 0.512)), at((-0.403, 0.031, 0)):
        fountain.take(pick=range(23, 44), bend=bent)
        role("Folds", "settle")
    # One thick spill over the low lip, then runs of uneven length that stop short.
    for j, (a, foot, r) in enumerate(
        [
            (-0.38, 0.045, 0.1),
            (-0.16, 0.045, 0.125),
            (0.08, 0.045, 0.11),
            (-0.95, 0.27, 0.05),
            (-1.35, 0.39, 0.044),
            (-1.9, 0.2, 0.052),
            (-2.5, 0.36, 0.046),
            (0.75, 0.31, 0.05),
        ]
    ):
        v = V((cos(a), sin(a), 0))
        path = [
            V((-0.403, 0.031, z)) + d * v
            for z, d in [
                (0.56, 0.42),
                (0.6, 0.63),
                (0.52, 0.735),
                ((0.52 + foot) / 2, 0.755 if foot > 0.1 else 0.8),
                (foot, 0.75 if foot > 0.1 else 0.86),
            ]
        ]
        curl(path, r, "J743424", n=10)
        if foot > 0.1:
            ell(path[-1], (r * 1.25, r * 1.25, r * 1.6), "J743424", n=10, m=7)
    pool(
        "Cocoa",
        (0.479, -0.312),
        1.147,
        0.755,
        "J743424",
        0.051,
        0.076,
        12,
        11,
        "d99b6c",
    )


def pavement_preserves():
    jars = Original(
        225,
        "Broken jam crate",
        "Sheared the front rail. Rolled two fruit-labelled jars away from the three survivors and left a broken one with a detached checked lid, stained glass and red jam",
    )
    front = [
        8,
        10,
        12,
        14,
        19,
        21,
        *range(188, 192),
        *range(328, 332),
        *range(464, 468),
    ]
    with at((-0.261, 0.346, 0)):
        jars.take(
            skip=front
            + list(range(64, 126))
            + list(range(196, 262))
            + list(range(336, 400))
        )
    for j, (p, rot, pick) in enumerate(
        [
            ((0.799, -0.179), (-0.371, 1.624, -0.81), range(196, 262)),
            ((-0.137, -0.644), (0.413, -1.611, -0.39), range(336, 400)),
        ]
    ):
        jars.drop(("Marmalade", "Damson")[j], p, rot, pick=pick, kind="roll")
    cut = plane((0.196, 0.104, 1), 0.367, "ccf6ff")
    jars.drop(
        "Broken",
        (-0.791, -0.299),
        (0.249, -1.273, 1.155),
        pick=[64, 65, 66, 67, 68, *range(120, 126)],
        cut=invert(cut),
        kind="settle",
    )
    jars.drop(
        "Lid",
        (-1.197, -0.647),
        (0.086, 0.148, 0.264),
        pick=range(69, 120),
        height=0.001,
        kind="bounce",
    )
    jars.drop(
        "Rail",
        (0.039, -0.89),
        (-1.434, 0.07, 0.131),
        pick=[
            8,
            10,
            12,
            14,
            19,
            21,
            *range(188, 192),
            *range(328, 332),
            *range(464, 468),
        ],
    )
    pool(
        "Jam", (-0.778, -0.466), 0.819, 0.556, "Jae173c", 0.039, 0.036, 15, 13, "fc8b95"
    )
    fragments(
        (-0.836, -0.347, 0),
        0.611,
        0.524,
        17,
        ["G9addec", "Jceeff2", blush],
        0.068,
        0.017,
        17,
    )
    with loose("Splinter", (0.355, -0.316), (0, 0, 0.162)):
        split_board(O, 0.563, 0.122, 0.041, board("bf8254"))


def pizza_avalanche():
    pizza = Original(
        226,
        "Pile scattered",
        "Shuffled the matching red and green pizza boxes down the pile and kept the tomato artwork on the loose lid. Dropped pepperoni rounds and basil sit in a small smear of sauce",
    )
    with at((-0.736, 0.269, 0)):
        pizza.take(pick=range(81))
    pose = [
        (-0.541, 0.173, 0.108, 0.164),
        (-0.312, 0.126, 0.203, 0.081),
        (-0.006, 0.188, 0.453, 0.262),
        (0.813, 0.21, 0.199, -0.093),
        (1.238, 0.302, 0.256, 0.113),
        (-0.638, -0.72, -0.051, -0.171),
        (0.104, -0.781, -0.074, 0.226),
    ]
    for j, (x, y, b, a) in enumerate(pose):
        pizza.drop(
            "Box" + str(j + 5),
            (x, y),
            (0.033 if j < 5 else 0.172, b, a),
            pick=range(81 + j * 27, 108 + j * 27 if j < 6 else 269),
            height=[0.365, 0.399, 0.44, 0.169, 0.007, 0.002, 0.029][j],
            kind="fall",
        )
    pizza.drop(
        "Pizza",
        (1.062, -0.812),
        (0.076, 0.128, 0.317),
        pick=range(269, 298),
        skip=[294, 296],
        height=0.078,
        kind="bounce",
    )
    pizza.drop(
        "Lid",
        (-0.571, -0.782),
        (-1.252, 0.149, -0.363),
        "Lid",
        support="Box10",
        kind="fall",
    )
    for j, p in enumerate([(1.534, -1.029), (1.651, -0.732)]):
        pizza.drop("Pepperoni" + str(j), p, (0.01, 0.031, 0.271), pick=[294 + j * 2])
    pool("Sauce", (1.241, -0.661), 0.45, 0.439, "Jda4a27", 0.017, -0.425, 4, 5)
    crumbs((0.827, -0.869), 0.689, 0.501, [malt, ginger, vanilla], 12, 0.023, 15)


def tart_wedges():
    tart = Original(
        228,
        "Tart cracked into wedges",
        "Split the scalloped, toasted crust into four custard wedges. Kept the seeded strawberries and twisted peaks of cream and sent a little crown of mint over the edge",
    )
    with at((-0.457, 0.199, 0)):
        tart.take(pick=[0, 1, 2])
    poses = [
        (-0.42, 0.237, 0.014),
        (-0.482, 0.293, 0.039),
        (-0.481, -0.491, 0.142),
        (0.388, -0.31, -0.221),
    ]
    for j, (x, y, a) in enumerate(poses):
        first = 0.239 + j * P / 2
        last = first + P / 2
        # Open cut sections of the crimped crust from its original profile.
        with loose(
            "Slice" + str(j),
            (x, y),
            (0.034, -0.091, a),
            height=[0.084, 0.069, 0.049, 0.018][j],
            kind="settle",
        ):
            k = 22

            def section(phi):
                f = 0.015 * cos(26 * phi)
                return [
                    ((r + f) * cos(phi), (r + f) * sin(phi), z)
                    for r, z in [
                        (0.002, 0.085),
                        (0.492, 0.086),
                        (0.541, 0.117),
                        (0.615, 0.227),
                        (0.62, 0.266),
                        (0.601, 0.283),
                        (0.552, 0.278),
                        (0.504, 0.209),
                        (0.006, 0.207),
                    ]
                ]

            # Use an inner core to avoid negative radii at the center.
            frames = [section(first + (last - first) * i / k) for i in range(k + 1)]
            for row0 in frames:
                row0[0] = (0, 0, 0.085)
                row0[-1] = (0, 0, 0.207)
            skin([q[::-1] for q in frames], malt)
            wedge((0, 0, 0.204), 0.558, 0.115, "Jfff1cd", first, last, n=48)
            for i in range(11):
                phi = (T * i / 11 + 0.074 - first) % T
                if phi < P / 2:
                    tart.take(pick=range(5 + 19 * i, 24 + 19 * i))
            for i in range(6):
                phi = (T * i / 6 - 0.323 - first) % T
                if phi < P / 2:
                    tart.take(pick=range(214 + 18 * i, 232 + 18 * i))
            for h, col in [(0.117, "eba851"), (0.184, "e49432"), (0.252, "e6ba68")]:
                for radius in (0.187, 0.318, 0.407):
                    ell(
                        (radius * cos(first), radius * sin(first), h),
                        (0.022, 0.016, 0.013),
                        col,
                        (0, 0, first),
                        n=7,
                        m=4,
                    )
    tart.drop(
        "Mint",
        (0.237, -0.794),
        (0.08, 0.397, 0.216),
        pick=range(322, 345),
        kind="roll",
        height=0.016,
    )
    pool(
        "Filling",
        (0.319, -0.457),
        0.839,
        0.594,
        "Jc72c47",
        0.036,
        0.143,
        15,
        8,
        "ff8e99",
    )
    crumbs((-0.072, -0.017), 1.077, 0.916, [malt, vanilla, ginger], 24, 0.028, 3)
