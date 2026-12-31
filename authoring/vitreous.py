"""Cut crystal, leadwork and the fragile deliveries."""

from forms import *
from joinery import (
    porcelain_cup,
    walnut,
    beech,
    mahogany,
    plinth,
    bun_foot,
    cloth,
    bead,
)
from pantry import farm_box
from icing import piped_rose

bone = "fef0d8"
peacock = "1b708a"
herb = "356b69"
polished = "Mfbbe5b"


def drop(p, h, c="acdce7", rot=None):
    with at(p, rot, h):
        # Double cut octagonal spear with a narrow suspension cap.
        cyl((0, 0, -0.049), 0.039, 0.138, polished, n=7)
        ring((0, 0, -0.098), 0.071, 0.018, brass, F, n=10, k=5)
        rows = []
        for j, (r, z) in enumerate(
            [(0.024, -1), (0.234, -0.566), (0.206, -0.417), (0.054, -0.117)]
        ):
            rows.append(
                [
                    (r * cos(a + j * 0.278), r * sin(a + j * 0.278), z)
                    for a in [k * T / 7 for k in range(7)]
                ]
            )
        for j in range(3):
            for i in range(7):
                a, b = rows[j], rows[j + 1]
                u = (i + 1) % 7
                facet(
                    [a[i], a[u], b[u], b[i]],
                    [(0, 1, 2), (0, 2, 3)],
                    gloss(mix(c, "fffbe9", 0.41 + 0.32 * cos(j * 5.91 + i * 4.47))),
                )
        cyl((0, 0, -0.119), 0.059, 0.029, polished, n=9)


def crystal_lamp():
    turned(
        (0, 0, 0),
        [
            (0.023, 0.22),
            (0.101, 0.249),
            (0.126, 0.296),
            (0.131, 0.346),
            (0.167, 0.383),
            (0.168, 0.419),
            (0.112, 0.461),
            (0.078, 0.489),
            (0.044, 0.774),
            (0.072, 0.851),
            (0.062, 0.923),
            (0.046, 0.981),
            (0.117, 1.026),
            (0.134, 1.091),
            (0.086, 1.131),
        ],
        brass,
        20,
    )
    for z, r in [(0.313, 0.129), (0.413, 0.173), (0.899, 0.073), (1.052, 0.13)]:
        ring((0, 0, z), r, 0.012, gilt, n=24, k=6)
    drop((0, 0, 0.257), 0.254)
    for j in range(8):
        a = j * T / 8 + P / 8
        with at(rot=(0, 0, a)):
            h = 0.716 if j % 2 else 0.606
            r = 0.578 if j % 2 else 0.723
            cp = [
                (0.103, 0, 0.391),
                (0.298, 0, 0.251),
                (0.461, 0, 0.194),
                (r + 0.032, 0, 0.269),
                (r, 0, h - 0.068),
            ]
            curl(cp, 0.026, polished, k=19, n=8)
            curl(
                [
                    tuple(bez(cp, 17)[14]),
                    (r * 0.835, 0, 0.36),
                    (r * 0.771, 0, 0.231),
                    (r * 0.522, 0, 0.523),
                    (r * 0.774, 0, 0.491),
                    (r * 0.701, 0, 0.411),
                ],
                0.012,
                brass,
                k=16,
                n=6,
            )
            with at((r, 0, h)):
                turned(
                    O,
                    [
                        (0.019, -0.102),
                        (0.059, -0.077),
                        (0.071, -0.046),
                        (0.111, -0.026),
                        (0.103, -0.009),
                        (0.051, 0.007),
                        (0.046, 0.031),
                    ],
                    polished,
                    16,
                )
                cyl((0, 0, 0.109), 0.042, 0.19, gloss(bone), n=14, b=0.009)
                turned(
                    (0, 0, 0.192),
                    [
                        (0.016, 0),
                        (0.05, 0.036),
                        (0.052, 0.072),
                        (0.031, 0.114),
                        (0.009, 0.172),
                    ],
                    "Lffe19d",
                    n=12,
                    warp=lambda a, r, z, i: (r * cos(a) + z * z * 0.873, r * sin(a), z),
                )
                drop((0, 0, -0.074), 0.269 if j % 2 else 0.317)
            # Light catches on cut glass strings suspended from the upper collar.
            path = bez(
                [
                    (0.091, 0, 1.091),
                    (0.151, 0, 0.641),
                    (0.337, 0, 0.513),
                    (r, 0, h - 0.021),
                ],
                16,
            )
            tube(path, 0.006, gilt, n=5)
            for k, v in enumerate(path[1:-1]):
                ell(v, 0.021 if k % 4 else 0.029, gloss("d1eff3"), n=7, m=4)
            nxt = 0.578 if not j % 2 else 0.723
            far = 0.716 if not j % 2 else 0.606
            path = bez(
                [
                    (r, 0, h - 0.025),
                    (0.61, 0.056, 0.344),
                    (0.581, 0.287, 0.306),
                    (nxt * 0.7071, nxt * 0.7071, far - 0.025),
                ],
                12,
            )
            tube(path, 0.006, polished, n=6)
            for pt in path[1:-1:2]:
                ell(pt, 0.017, gloss("8bc4dc"), n=7, m=4)
            drop(path[6], 0.177, "79c0db")
    ring((0, 0, 1.185), 0.099, 0.019, brass, F, n=21)
    ring((0, 0, 1.324), 0.079, 0.018, polished, X, n=18)
    socket("Hang", (0, 0, 1.385))
    edit(
        "Bent eight alternating arms, connected them with strings of cut beads and hung seventeen faceted drops. Aligned the hanging socket with the inside of the top chain link"
    )


def crystal_vase():
    profile = [
        (0.21, 0),
        (0.265, 0.021),
        (0.275, 0.067),
        (0.22, 0.122),
        (0.182, 0.146),
        (0.218, 0.226),
        (0.342, 0.363),
        (0.386, 0.574),
        (0.343, 0.758),
        (0.235, 0.847),
        (0.178, 0.944),
        (0.174, 1.039),
        (0.218, 1.119),
        (0.288, 1.16),
        (0.282, 1.203),
        (0.27, 1.212),
        (0.246, 1.184),
        (0.143, 1.058),
        (0.132, 0.929),
        (0.188, 0.831),
        (0.31, 0.739),
        (0.352, 0.566),
        (0.312, 0.391),
        (0.167, 0.26),
        (0.118, 0.193),
    ]
    # Stable translucent lining behind the faceted outer cuts.
    turned(O, profile, "G5cd0e2", 36)
    for z, r, w, c in [
        (0.038, 0.267, 0.015, peacock),
        (0.089, 0.252, 0.012, gilt),
        (0.154, 0.184, 0.013, peacock),
        (0.911, 0.199, 0.013, gilt),
        (1.205, 0.271, 0.011, gilt),
        (1.162, 0.284, 0.012, "88e4ed"),
    ]:
        ring((0, 0, z), r, w, gloss(c) if len(c) == 6 else c, n=36, k=5)
    for k in range(16):
        with at(rot=(0, 0, k * T / 16)):
            # Six-sided cuts rise from the foot and meet a staggered second ring.
            for angle, profile0, s in [
                (0, [(0.183, 0.171), (0.334, 0.362), (0.39, 0.583)], 0.067),
                (P / 16, [(0.338, 0.366), (0.389, 0.576), (0.336, 0.756)], 0.075),
                (0, [(0.39, 0.58), (0.338, 0.753), (0.199, 0.911)], 0.066),
            ]:
                with at(rot=(0, 0, angle)):
                    (a, b), (c, d), (e, f) = profile0
                    p = [(a, 0, b), (c, s, d), (e, 0, f), (c, -s, d), (c + 0.033, 0, d)]
                    for i, sw in enumerate(["82c8dd", "408eb0", "d1f5f5", "60a9c5"]):
                        facet(
                            p,
                            [(i, (i + 1) % 4, 4)],
                            gloss(sw) if (i + k) % 3 == 0 else "W" + sw,
                        )
            tube(
                [
                    (0.174, 0, 0.956),
                    (0.176, 0, 1.041),
                    (0.221, 0, 1.115),
                    (0.28, 0, 1.153),
                ],
                0.009,
                "W8fe5f3",
                n=5,
            )
    edit(
        "Turned a hollow azure vase with a flared lip, a chased foot and three staggered rings of beveled lozenges. Alternated translucent cuts with pale facets to catch light"
    )


def porcelain():
    plate = gloss("fff9de")
    height = 0
    for j in range(13):
        key = "Plate_%02d" % (j + 1)
        pos = (0.054 * sin(j * 0.821), 0.035 * cos(j * 0.837), height)
        with part("Plate_%02d" % (j + 1), pos), at(pos, (0, 0, 0.421 * j)):
            turned(
                O,
                [
                    (0.172, 0),
                    (0.207, 0.005),
                    (0.209, 0.023),
                    (0.286, 0.036),
                    (0.388, 0.094),
                    (0.437, 0.104),
                    (0.441, 0.12),
                    (0.419, 0.129),
                    (0.364, 0.108),
                    (0.28, 0.057),
                    (0.223, 0.043),
                ],
                plate,
                32,
            )
            ring((0, 0, 0.121), 0.436, 0.008, gloss("2d659a"), n=32, k=5)
            if j == 12:
                ring((0, 0, 0.071), 0.302, 0.009, gilt, n=34, k=5)
                ring((0, 0, 0.108), 0.36, 0.008, gloss("2d659a"), n=34, k=5)
                for k in range(16):
                    with at(rot=(0, 0, k * T / 16)):
                        ell(
                            (0.397, 0, 0.124),
                            (0.029, 0.022, 0.004),
                            gloss("2b7494"),
                            (0, -0.379, 0),
                            n=8,
                            m=4,
                        )
                for k in range(6):
                    with at(rot=(0, 0, k * T / 6)):
                        ell(
                            (0.109, 0, 0.046),
                            (0.076, 0.035, 0.008),
                            gloss("2b7494"),
                            n=13,
                            m=6,
                        )
                        ell(
                            (0.123, 0.073, 0.046),
                            (0.047, 0.023, 0.008),
                            gloss(teal),
                            (0, 0, 0.831),
                            n=9,
                            m=4,
                        )
                cyl((0, 0, 0.049), 0.054, 0.013, gilt, n=18)
        if j:
            height -= settle(key, "Plate_%02d" % j, step=0.004, limit=0.047)
        height += 0.069
    note(stack_order=["Plate_%02d" % i for i in range(13, 0, -1)])
    edit(
        "Nested thirteen thin porcelain dishes on offset foot rings. Separated them at their true bases and painted cobalt edging with a radial flower on the visible dish"
    )


def chandelier():
    # The wheelbase of the skid leaves a void under the longest drop.
    pin = (0, 0, 1.4835)
    for s in sides:
        x = 0.837 * s
        box((x, 0, 0.054), (0.12, 1.332, 0.108), beech, 0.009)
        box((x, 0, 0.874), (0.084, 0.088, 1.579), board("bc8446"), 0.007)
        for t in sides:
            beam((x, 0.48 * t, 0.071), (x, 0, 0.642), (0.057, 0.064), beech, 0.006)
            bolt((x + 0.037 * s, t * 0.441, 0.12), 0.016, X)
            box((x, 0.61 * t, 0.057), (0.128, 0.113, 0.113), gun, 0.01)
        for z in [0.14, 1.596]:
            box((x, 0, z), (0.11, 0.117, 0.132), iron, 0.008)
            for sign in sides:
                bolt((x, sign * 0.066, z), 0.014, Y, brass)
        box((0, 0.503 * s, 0.049), (1.68, 0.074, 0.067), beech, 0.008)
        box((0.061 * s, 0, 1.554), (0.026, 0.073, 0.195), gun, 0.009)
    box((0, 0, 1.633), (1.755, 0.104, 0.087), board("a26536"), 0.009)
    cyl(pin, 0.018, 0.193, gun, X, n=12)
    for s in sides:
        bolt((s * 0.092, 0, 1.4835), 0.021, X, brass)
    with part("Chandelier", pin), at((0, 0, 0.12)):
        crystal_lamp()
    motion("Chandelier", "x", [-6, 6])
    note(clearance=["Chandelier"], travel_part="Hull")
    edit(
        "Pin the upper link into a removable timber skid for transport. The light swings separately inside the braces"
    )


def mirror():
    # Freestanding cheval frame, clear of the glass sweep at both feet.
    for s in sides:
        with at((s * 0.563, 0, 0)):
            for t in sides:
                bun_foot((0, t * 0.242, 0), 0.054, 0.087, walnut)
            plinth((0, 0, 0.102), 0.143, 0.637, 0.104, walnut)
            turned(
                (0, 0, 0.143),
                [
                    (0.082, 0),
                    (0.082, 0.083),
                    (0.061, 0.126),
                    (0.05, 0.204),
                    (0.047, 0.783),
                    (0.058, 0.841),
                    (0.069, 0.862),
                    (0.069, 1.059),
                    (0.057, 1.104),
                    (0.045, 1.254),
                    (0.071, 1.308),
                    (0.028, 1.369),
                ],
                board("84472e"),
                n=16,
            )
            for r, z in [
                (0.071, 0.246),
                (0.053, 0.933),
                (0.073, 1.035),
                (0.071, 1.172),
                (0.052, 1.395),
            ]:
                ring((0, 0, z), r, 0.009, brass, n=18, k=6)
            disk((s * 0.018, 0, 1.106), 0.038, 0.246, brass, X)
            ell((s * 0.146, 0, 1.106), (0.026, 0.044, 0.044), polished, n=14)
    for y in [-0.107, 0.107]:
        cyl((0, y, 0.149), 0.036, 1.153, walnut, X, n=14)
        for s in sides:
            disk((s * 0.449, y, 0.149), 0.043, 0.032, brass, X)
    p = (0, 0, 1.106)
    with part("Mirror", p), at(p, rot=(-0.073, 0, 0)):
        with at(scale=(0.54, 1, 1)):
            disk(O, 0.851, 0.085, walnut, n=54)
            disk((0, -0.042, 0), 0.774, 0.023, "Hdeecea", n=54)
            for y, r, w, c in [
                (-0.056, 0.795, 0.027, gilt),
                (-0.041, 0.85, 0.037, brass),
                (0.042, 0.811, 0.015, polished),
            ]:
                ring((0, y, 0), r, w, c, F, n=54, k=7)
            for j, (x, z) in enumerate(circle(62)):
                ell(
                    (x * 0.829, -0.069, z * 0.829),
                    (0.019, 0.015, 0.016),
                    polished,
                    n=7,
                    m=4,
                )
        for s in sides:
            with at((0, -0.046, 0.839), scale=(s, 1, 1)):
                curl(
                    [
                        (0, 0, 0.101),
                        (0.071, 0, 0.223),
                        (0.253, 0, 0.065),
                        (0.282, 0, -0.099),
                    ],
                    0.022,
                    brass,
                    k=16,
                )
                curl(
                    [
                        (0.264, 0, -0.088),
                        (0.341, 0, -0.271),
                        (0.118, 0, -0.111),
                        (0.257, 0, -0.057),
                    ],
                    0.019,
                    polished,
                    k=14,
                )
                for j in range(3):
                    with at((0.021, 0.002, 0.043), rot=(P / 2, 0, 0)):
                        lobe(
                            O,
                            (0.036, 0.14 - j * 0.013, 0.18),
                            gilt,
                            rot=(0, 0, -0.51 * j - 0.047),
                            curve=-0.087,
                            fold=0.058,
                        )
        turned(
            (0, -0.045, 0.808),
            [
                (0.025, 0),
                (0.041, 0.051),
                (0.026, 0.081),
                (0.039, 0.119),
                (0.012, 0.227),
            ],
            polished,
            n=14,
        )
        # Rebated wooden back with retaining tabs and cross-brace.
        for k in range(8):
            a = k * P / 4
            box(
                (0.424 * cos(a), 0.051, 0.789 * sin(a)),
                (0.058, 0.018, 0.052),
                brass,
                0.006,
            )
        box((0, 0.047, 0), (0.054, 0.016, 1.557), mahogany, 0.007)
    motion("Mirror", "x", [-12, 15])
    edit(
        "Turned the side supports, added a scroll crest and mounted a double-beaded silvered mirror on solid brass pivots. Added retaining clips to the wooden rear face"
    )


def stained_glass():
    lead = "M343149"
    ultramarine = "314576"

    # The pane is glazed all the way through. The landscape meets the arch
    # at the horizon line. Each color has its own fitted piece of glass.
    def panelet(points, c):
        poly(points, 0, 0.021, "W" + c, F)

    def seam(points, r=0.013):
        tube([(x, 0, z) for x, z in points], r, lead, n=7)

    r = 0.558
    y = 1.426
    rimcolor = board("4c3142")
    for s in sides:
        box((s * 0.624, 0, 0.758), (0.13, 0.138, 1.419), rimcolor, 0.012)
        box((s * 0.555, 0, 0.773), (0.031, 0.084, 1.377), lead, 0.005)
        for z in [0.196, y]:
            plinth((s * 0.62, 0, z), 0.177, 0.188, 0.087, brass)
        for t in sides:
            box((s * 0.623, t * 0.069, 0.817), (0.029, 0.016, 1.224), polished, 0.004)
    # Bottom blocks keep the upright panel stable on a cargo deck.
    plinth((0, 0, 0.103), 1.449, 0.272, 0.13, rimcolor)
    for s in sides:
        box((s * 0.592, 0, 0.054), (0.177, 0.397, 0.106), gun, 0.014)
        for t in sides:
            box((s * 0.592, t * 0.119, 0.133), (0.031, 0.043, 0.178), gun, 0.006)
    arc((0, 0, y), 0.619, 0.068, rimcolor, 0, pi, F, n=38, k=9)
    arc((0, 0, y), 0.554, 0.022, lead, 0, pi, F, n=34, k=8)
    for t in sides:
        arc((0, 0.067 * t, y), 0.619, 0.013, polished, 0, pi, F, n=38, k=6)
    for j in range(13):
        a, b = j * P / 13, (j + 1) * P / 13
        outline = [
            (v * cos(phi), y + v * sin(phi))
            for v, phi in [(0.209, a), (r, a), (r, b), (0.209, b)]
        ]
        panelet(outline, ["f39138", "ed4a38", "ffbd4a", "cf405e"][j % 4])
        seam(outline[:2], 0.011)
    seam([(-0.213, y), (-r, y)])
    panelet(
        [(0.211 * cos(n * P / 26), y + 0.211 * sin(n * P / 26)) for n in range(27)],
        "ffd03a",
    )
    arc((0, 0, y), 0.209, 0.014, lead, 0, P, F, n=26, k=7)
    seam([(-r, y), (r, y)])
    # Facet the peak, a pass and a cobalt river with matching vertices.
    ridge = [
        (-r, 1.111),
        (-0.403, 1.263),
        (-0.161, 1.021),
        (0.175, 1.347),
        (0.509, 1.073),
        (r, 1.104),
    ]
    for k, (a, b) in enumerate(zip(ridge, ridge[1:])):
        panelet(
            [a, b, (b[0], y), (a[0], y)],
            ["fcbb67", "fab85d", "ef7149", "ea7761", "efbc7f"][k],
        )
        if k:
            seam([a, (a[0], y)], 0.01)
    seam(ridge)
    far = [(-r, 0.838), (-0.314, 0.781), (-0.019, 0.904), (0.31, 0.861), (r, 0.78)]
    peak = (0.175, 1.347)
    panel_specs = [
        ([ridge[0], ridge[1], far[1], far[0]], "483c78"),
        ([ridge[1], ridge[2], far[1]], "695291"),
        ([ridge[2], peak, far[2], far[1]], "395989"),
        ([peak, ridge[4], far[3], far[2]], "48518c"),
        ([ridge[4], ridge[5], far[4], far[3]], "303e78"),
    ]
    for points, c in panel_specs:
        panelet(points, c)
    for a, b in [
        (ridge[1], far[1]),
        (ridge[2], far[1]),
        (peak, far[2]),
        (ridge[4], far[3]),
    ]:
        seam([a, b])
    seam(far)
    left = [far[1], (-0.12, 0.678), (-0.223, 0.522), (0.042, 0.397), (-0.289, 0.153)]
    right = [far[2], (0.172, 0.666), (0.006, 0.534), (0.391, 0.388), (0.211, 0.153)]
    for pts, s, pal in [
        (left, -1, ["398478", "58a477", "2b7775", "225463"]),
        (right, 1, ["267367", "74a54a", "368c68", "236557"]),
    ]:
        edge = [far[0]] if s < 0 else [far[4], far[3]]
        for j in range(4):
            nex = (r * s, pts[j + 1][1])
            panelet(edge + [pts[j], pts[j + 1], nex], pal[j])
            seam([pts[j + 1], nex])
            edge = [nex]
        seam(pts)
    for j in range(4):
        panelet(
            [left[j], right[j], right[j + 1], left[j + 1]],
            ["5ecece", "4db5ca", "2273a6", "3bb4b6"][j],
        )
        seam([left[j + 1], right[j + 1]])
    edit(
        "Lead came outlines a valley, folded ridges and a winding river below thirteen amber sunbeams. Glazed all the way through the arch and stood the frame in metal shoes for delivery"
    )


def lamp_shade():
    turned(
        O,
        [
            (0.22, 0),
            (0.274, 0.024),
            (0.276, 0.048),
            (0.211, 0.077),
            (0.182, 0.08),
            (0.113, 0.117),
        ],
        brass,
        32,
    )
    turned(
        O,
        [
            (0.134, 0.076),
            (0.161, 0.104),
            (0.157, 0.148),
            (0.131, 0.194),
            (0.187, 0.247),
            (0.228, 0.346),
            (0.204, 0.463),
            (0.119, 0.537),
            (0.071, 0.602),
            (0.076, 0.704),
            (0.111, 0.743),
        ],
        gloss(peacock),
        32,
        shade=lambda a, r, z, k: mix(
            "145373", "55aab5", 0.485 + 0.203 * cos(12 * a) + 0.296 * sin(11 * z)
        ),
    )
    for z, r, w in [
        (0.151, 0.153, 0.011),
        (0.28, 0.208, 0.006),
        (0.469, 0.204, 0.013),
        (0.692, 0.076, 0.009),
    ]:
        ring((0, 0, z), r, w, polished, n=32, k=5)
    cyl((0, 0, 0.91), 0.031, 0.431, brass, n=12)
    turned(
        (0, 0, 0.727),
        [(0.118, 0), (0.117, 0.033), (0.068, 0.068), (0.056, 0.156), (0.049, 0.162)],
        polished,
        18,
    )
    lathe(
        (0, 0, 0.975),
        [(0.066, 0), (0.071, 0.061), (0.042, 0.088), (0.052, 0.167)],
        gun,
        n=16,
    )
    ell((0, 0, 1.241), (0.119, 0.116, 0.167), "Lfff4bb", n=15)
    for s in sides:
        curl(
            [
                (s * 0.058, 0, 1.013),
                (s * 0.224, 0, 1.013),
                (s * 0.224, 0, 1.524),
                (s * 0.048, 0, 1.535),
            ],
            0.012,
            brass,
        )
    for x, y in circle(3):
        stick((0, 0, 1.532), (0.246 * x, 0.246 * y, 1.551), 0.009, brass, n=7)
    cyl((0, 0, 1.533), 0.071, 0.033, brass, n=14)
    turned(
        (0, 0, 1.539),
        [(0.031, 0), (0.039, 0.061), (0.053, 0.087), (0.046, 0.126), (0.014, 0.146)],
        polished,
        16,
    )

    # Pleats folded in the linen itself, with a contrasting inside.
    def fold(r, z, n):
        return [
            (
                (r + (-1) ** j * 0.015) * cos(j * T / n),
                (r + (-1) ** j * 0.015) * sin(j * T / n),
                z,
            )
            for j in range(n)
        ]

    a = fold(0.469, 0.965, 64)
    b = fold(0.245, 1.546, 64)
    skin([a, b], cloth("ea9077"), cap=False, flat=True)
    skin([b, a], cloth("ffe9bb"), cap=False, flat=True)
    for z, r in [(0.972, 0.472), (1.006, 0.458), (1.536, 0.254)]:
        ring((0, 0, z), r, 0.02, cloth(bone), n=48, k=6)
    # Draw inwards towards the switch as the cord moves.
    with part("Pull", (0.061, 0, 1.016)):
        stick((0.061, 0, 1.015), (0.312, 0, 0.655), 0.006, brass, n=6)
        ell((0.313, 0, 0.649), (0.029, 0.029, 0.046), polished, n=12)
    motion("Pull", "x", [-14, 14])
    edit(
        "Folded the linen shade around a brass harp and placed the bulb and switch inside. A movable chain hangs beside the ribbed two-tone glazed lamp body"
    )


def service():
    # One tray, three cups and a creamer and a separate lift-off lid.
    c = gloss("fff6db")
    cobalt = "2d5798"
    for y in [-0.292, 0.292]:
        box((0, y, 0.024), (1.071, 0.074, 0.048), walnut, 0.006)
    press(
        (0, 0, 0.043),
        [
            (0, 1.213, 0.847, 0.092),
            (0.026, 1.25, 0.872, 0.109),
            (0.117, 1.262, 0.883, 0.119),
            (0.123, 1.216, 0.857, 0.112),
            (0.043, 1.168, 0.789, 0.102),
        ],
        board("bc723e"),
    )
    for s in sides:
        with at((0.612 * s, 0, 0.103)):
            curl(
                [
                    (0, -0.179, 0),
                    (s * 0.193, -0.256, 0.054),
                    (s * 0.193, 0.256, 0.054),
                    (0, 0.179, 0),
                ],
                0.015,
                brass,
                16,
            )
            for t in [-0.174, 0.174]:
                disk((0, t, 0), 0.031, 0.064, brass, X, n=12)
    with at((-0.061, 0.136, 0.086)):
        turned(
            O,
            [
                (0.092, 0),
                (0.149, 0.016),
                (0.157, 0.051),
                (0.211, 0.079),
                (0.242, 0.143),
                (0.244, 0.224),
                (0.216, 0.285),
                (0.169, 0.326),
                (0.155, 0.381),
                (0.161, 0.388),
                (0.142, 0.388),
                (0.135, 0.313),
                (0.176, 0.241),
                (0.144, 0.161),
            ],
            c,
            32,
        )
        for r, z, w, sw in [
            (0.156, 0.031, 0.012, cobalt),
            (0.24, 0.141, 0.017, cobalt),
            (0.244, 0.179, 0.007, brass),
            (0.197, 0.307, 0.017, cobalt),
            (0.155, 0.383, 0.009, brass),
        ]:
            ring((0, 0, z), r, w, sw if len(sw) == 7 else gloss(sw), n=28, k=5)
        for j in range(12):
            with at(rot=(0, 0, T * j / 12)):
                ell(
                    (0.237, 0, 0.236),
                    (0.008, 0.037, 0.042),
                    gloss(cobalt),
                    (0.0, 0.237, 0),
                    n=10,
                )
                ell((0.245, 0, 0.24), (0.006, 0.013, 0.016), gloss(bone), n=8, m=4)
        with part("Lid", (0, 0, 0.394)):
            turned(
                O,
                [
                    (0.167, 0.39),
                    (0.176, 0.398),
                    (0.161, 0.418),
                    (0.129, 0.431),
                    (0.084, 0.465),
                    (0.041, 0.47),
                ],
                c,
                24,
            )
            ring((0, 0, 0.404), 0.167, 0.01, gloss(cobalt), n=24, k=5)
            cyl((0, 0, 0.478), 0.031, 0.049, brass, n=12)
            ell((0, 0, 0.512), (0.049, 0.049, 0.036), gloss(cobalt), n=12)
        # A curved porcelain spout, darker at the opening.
        path = bez(
            [
                (-0.155, 0, 0.111),
                (-0.345, 0, 0.111),
                (-0.309, 0, 0.371),
                (-0.431, 0, 0.423),
            ],
            19,
        )
        tube(path, [0.102 - 0.059 * k / 19 for k in range(20)], c, n=14)
        end = path[-1]
        axis = (end - path[-2]).normalized()
        ring(end, 0.04, 0.008, gloss(cobalt), axis, n=16, k=5)
        disk(end + axis * 0.003, 0.034, 0.006, ink, axis, n=16)
        curl(
            [(0.152, 0, 0.304), (0.401, 0, 0.419), (0.487, 0, 0.129), (0.19, 0, 0.106)],
            0.029,
            gloss(cobalt),
            k=16,
        )
    motion("Lid", "y", [0, 0.197], "slide")
    for j in range(3):
        with part("Cup_%d" % (j + 1), ((j - 1) * 0.367, -0.236, 0.086)):
            porcelain_cup(
                ((j - 1) * 0.367, -0.236, 0.086),
                0.095,
                bone,
                cobalt,
                rot=(0, 0, -0.312),
            )
        motion("Cup_%d" % (j + 1), "y", [0, 0.342], "slide")
    with at((0.434, 0.099, 0.088)):
        turned(
            O,
            [
                (0.061, 0),
                (0.078, 0.009),
                (0.091, 0.156),
                (0.069, 0.194),
                (0.072, 0.223),
                (0.045, 0.223),
                (0.054, 0.158),
            ],
            c,
            18,
        )
        ring((0, 0, 0.199), 0.07, 0.008, gloss(cobalt), n=18)
        ring((0, 0, 0.024), 0.081, 0.009, gloss(cobalt), n=18)
    edit(
        "Formed a curved tea spout with an open lip and turned matching cobalt china. Fitted three independent cups and saucers, a creamer and a lifting lid to a raised wooden serving tray"
    )


def bust():
    limestone = "ead8b6"
    hair = "a98a62"
    coat = "cbb48f"
    plinth((0, 0, 0.076), 0.746, 0.621, 0.152, board("3d3e46"))
    box((0, 0, 0.191), (0.638, 0.496, 0.156), "4e4c54", 0.018)
    plinth((0, 0, 0.284), 0.696, 0.567, 0.094, "6a6562", True)
    flat_panel((0, -0.251, 0.194), 0.386, 0.13, 0.02, 0.014, brass)
    digits((0, -0.265, 0.194), "1894", 0.068, "543227")
    for s in sides:
        disk((0.166 * s, -0.265, 0.195), 0.011, 0.011, gilt, n=9)
    turned(
        (0, 0, 0.316),
        [
            (0.231, 0),
            (0.264, 0.027),
            (0.251, 0.066),
            (0.158, 0.132),
            (0.166, 0.243),
            (0.204, 0.291),
        ],
        coat,
        26,
    )
    with at((0, 0, 0.384), scale=(1, 0.609, 1)):
        turned(
            O,
            [
                (0.232, 0.059),
                (0.419, 0.136),
                (0.487, 0.179),
                (0.511, 0.241),
                (0.453, 0.316),
                (0.302, 0.403),
                (0.148, 0.445),
            ],
            coat,
            28,
        )
    turned(
        (0, 0.011, 0.606),
        [(0.15, 0), (0.167, 0.207), (0.133, 0.284), (0.184, 0.412)],
        limestone,
        20,
    )
    # Broad collar lapels, with a relief post horn on one breast.
    for s in sides:
        with at(scale=(s, 1, 1)):
            # Fold the lapel across the sloping block.
            strip(
                [
                    (0.155, -0.112, 0.814),
                    (0.184, -0.194, 0.772),
                    (0.145, -0.273, 0.696),
                    (0.069, -0.31, 0.597),
                    (0.029, -0.254, 0.532),
                ],
                0.123,
                0.038,
                coat,
                right=(0.759, -0.05, -0.334),
            )
    with at((0.26, -0.237, 0.656), rot=(0, 0, 0.214)):
        ring((0, -0.007, 0), 0.052, 0.009, hair, F, n=13, k=5)
        stick(
            (-0.031, -0.008, -0.038),
            (0.061, -0.009, 0.046),
            0.009,
            limestone,
            0.023,
            n=8,
        )
    # The sitter looks just past the camera, with a turned-up postal cap.
    with at((0.012, -0.062, 0.827), rot=(0.054, -0.082, 0.236)):
        # Forward jaw, high temples and cheeks narrowing into the jawline.
        def form(a, r, z, i):
            return (
                r * cos(a),
                r * sin(a) * 0.957
                + [
                    -0.143,
                    -0.125,
                    -0.077,
                    -0.009,
                    0.018,
                    0.028,
                    0.032,
                    0.032,
                    0.044,
                    0.035,
                ][i],
                z,
            )

        turned(
            O,
            [
                (0.088, 0),
                (0.136, 0.03),
                (0.207, 0.118),
                (0.254, 0.229),
                (0.267, 0.336),
                (0.24, 0.468),
                (0.221, 0.53),
                (0.183, 0.586),
                (0.113, 0.611),
                (0.029, 0.623),
            ],
            limestone,
            28,
            form,
        )
        ell((0.0, 0.071, 0.404), (0.263, 0.239, 0.231), hair, n=18)
        for s in sides:
            ell(
                (s * 0.252, 0.015, 0.255),
                (0.048, 0.067, 0.091),
                limestone,
                (-0.224, 0.011, 0),
                n=12,
            )
            ell((s * 0.285, -0.012, 0.259), (0.021, 0.038, 0.054), hair, n=9)
            ell(
                (s * 0.225, -0.023, 0.36),
                (0.051, 0.072, 0.117),
                hair,
                (-0.389, 0.06, 0.0),
                n=12,
            )
            ell((s * 0.097, -0.199, 0.282), (0.076, 0.04, 0.049), coat, n=15, m=8)
            ell((s * 0.098, -0.236, 0.292), (0.03, 0.014, 0.034), "4b4038", n=12)
            ell((s * 0.09, -0.25, 0.304), 0.01, bone, n=8)
            tube(
                [
                    (s * 0.021, -0.237, 0.348),
                    (s * 0.094, -0.231, 0.372),
                    (s * 0.179, -0.177, 0.35),
                ],
                [0.015, 0.031, 0.013],
                hair,
                n=8,
            )
            ell((s * 0.127, -0.184, 0.222), (0.096, 0.057, 0.055), limestone, n=13)
            # Moustache sweeps from the philtrum to the upturned ends.
            tube(
                bez(
                    [
                        (0, -0.261, 0.16),
                        (s * 0.059, -0.319, 0.159),
                        (s * 0.149, -0.281, 0.081),
                        (s * 0.207, -0.21, 0.157),
                    ],
                    11,
                ),
                [
                    0.032,
                    0.041,
                    0.045,
                    0.045,
                    0.042,
                    0.039,
                    0.036,
                    0.03,
                    0.026,
                    0.021,
                    0.017,
                    0.008,
                ],
                hair,
                n=9,
            )
            ell((s * 0.113, -0.188, 0.097), (0.073, 0.053, 0.066), limestone, n=12)
        ell((0, -0.22, 0.107), (0.093, 0.047, 0.033), hair, n=11)
        ell((0, -0.209, 0.071), (0.094, 0.057, 0.068), limestone, n=13)
        turned(
            O,
            [
                (0.052, 0.18),
                (0.069, 0.213),
                (0.049, 0.257),
                (0.035, 0.347),
                (0.046, 0.359),
            ],
            limestone,
            14,
            lambda a, r, z, j: (r * cos(a), r * sin(a) - 0.322 + z * 0.306, z),
        )
        ell((0, -0.283, 0.207), (0.079, 0.073, 0.051), limestone, n=15, m=8)
        with at((0, 0, 0.412), rot=(0.036, 0.057, -0.044)):
            turned(
                O,
                [
                    (0.23, 0),
                    (0.267, 0.019),
                    (0.267, 0.081),
                    (0.311, 0.114),
                    (0.332, 0.15),
                    (0.314, 0.207),
                    (0.244, 0.232),
                    (0.183, 0.228),
                ],
                coat,
                24,
            )
            ring((0, 0, 0.052), 0.265, 0.012, hair, n=24, k=6)
            ell(
                (0, -0.193, 0.031),
                (0.238, 0.201, 0.026),
                hair,
                (0.191, 0.0, 0.0),
                n=20,
                m=7,
            )
            disk((0, -0.309, 0.141), 0.059, 0.043, limestone, n=16)
            with at((0, -0.333, 0.141)):
                box(O, (0.082, 0.012, 0.05), hair, 0.006)
                tube(
                    [
                        (-0.039, -0.011, 0.02),
                        (0, -0.011, -0.007),
                        (0.039, -0.011, 0.02),
                    ],
                    0.005,
                    limestone,
                    n=6,
                )
    note(presentation_yaw=180)
    edit(
        "Carved a local postmaster in warm stone. Modeled a three-quarter head, curled moustache, cap badge, lapels and service horn on a graduated museum plinth"
    )


def orrery():
    violet = gloss("372d56")
    for k in range(4):
        with at(rot=(0, 0, (k + 0.5) * T / 4)):
            bun_foot((0.292, 0, 0), 0.074, 0.116, brass)
            curl(
                [
                    (0.319, 0, 0.06),
                    (0.399, 0, 0.079),
                    (0.459, 0, 0.171),
                    (0.368, 0, 0.221),
                ],
                0.024,
                polished,
                12,
            )
    turned(
        O,
        [
            (0.295, 0.078),
            (0.398, 0.102),
            (0.43, 0.13),
            (0.421, 0.175),
            (0.39, 0.181),
            (0.383, 0.213),
            (0.416, 0.271),
            (0.413, 0.298),
            (0.291, 0.316),
            (0.253, 0.291),
        ],
        violet,
        32,
    )
    for z, r in [(0.122, 0.427), (0.172, 0.424), (0.26, 0.415), (0.299, 0.395)]:
        ring((0, 0, z), r, 0.013, polished, n=34, k=6)
    for k in range(18):
        with at(rot=(0, 0, T * k / 18)):
            poly(
                [(-0.054, 0.182), (0, 0.214), (0.054, 0.18), (0, 0.245)],
                0.4,
                0.013,
                brass,
                F,
            )
    # Open-clear shell and brass prongs instead of opaque concentric balls.
    p = (0, 0, 0.71)
    ell(p, 0.537, "G9280ed", n=36, m=24)
    for k in range(4):
        with at(rot=(0, 0, (k + 0.5) * T / 4)):
            path = [
                (0.418, 0, 0.192),
                (0.444, 0, 0.337),
                (0.537, 0, 0.488),
                (0.541, 0, 0.69),
            ]
            tube(path, [0.031, 0.033, 0.025, 0.011], brass, n=8)
            ell(
                (0.538, 0, 0.677),
                (0.019, 0.044, 0.071),
                polished,
                rot=(0, 0.153, 0),
                n=12,
            )
            ring((0.549, 0, 0.639), 0.034, 0.009, gilt, X, n=14, k=5)
            disk((0.551, 0, 0.64), 0.028, 0.023, violet, X, n=12)
    cyl((0, 0, 0.309), 0.148, 0.2, brass, n=16)
    with part("Orbit", p), at(p):
        cyl((0, 0, -0.193), 0.021, 0.312, polished, n=12)
        ell(O, 0.137, "Lffb036", n=18)
        for k, (radius, tilt, phase, planet, color) in enumerate(
            [
                (0.223, 0.941, 0.544, 0.044, "eb5d28"),
                (0.311, 1.167, 3.896, 0.068, "48abc5"),
                (0.39, 0.317, 2.33, 0.074, "e19b58"),
            ]
        ):
            with at(rot=(tilt, 0.187, k * 1.352 + 0.347)):
                ring(O, radius, 0.009, polished, Z, n=36, k=5)
                a = (radius * cos(phase), radius * sin(phase), 0)
                ell(a, planet, gloss(color), n=14)
                if k == 2:
                    ring(a, 0.094, 0.013, "d4a463", axis=(0, 0.6, 0.8), n=16, k=6)
                stick(
                    O,
                    (-radius * cos(phase), -radius * sin(phase), 0),
                    0.008,
                    brass,
                    n=7,
                )
    motion("Orbit", "y")
    # Reflected studio dashes along the silhouette, visible without screen reflections.
    with at(p, rot=(0, 0.084, -0.112)):
        for u, q in [(-0.402, 0.114), (-0.532, 0.075)]:
            path = []
            for k in range(10):
                a = 0.299 + 0.56 * k / 9
                path.append(
                    (0.536 * cos(a) * sin(u), -0.536 * cos(a) * cos(u), 0.536 * sin(a))
                )
            tube(
                path,
                [max(0.003, q * 0.137 * sin(0.349 * k)) for k in range(10)],
                "Wfafafa",
                6,
            )
    edit(
        "Set a miniature moving orrery inside smoked violet glass. Scroll feet, four inset claws and gold chevrons pick out the lacquer stand. The planets turn together around a lamp"
    )


def amphora():
    terracotta = "bc5526"
    soot = "36202a"
    profile = [
        (0.242, 0),
        (0.281, 0.014),
        (0.283, 0.062),
        (0.247, 0.089),
        (0.189, 0.101),
        (0.203, 0.123),
        (0.243, 0.197),
        (0.324, 0.293),
        (0.426, 0.458),
        (0.493, 0.667),
        (0.491, 0.754),
        (0.472, 0.824),
        (0.414, 0.897),
        (0.276, 0.961),
        (0.219, 1.021),
        (0.218, 1.116),
        (0.249, 1.182),
        (0.309, 1.231),
        (0.33, 1.264),
        (0.312, 1.301),
        (0.261, 1.309),
        (0.239, 1.271),
        (0.161, 1.093),
        (0.157, 0.959),
        (0.221, 0.876),
    ]
    turned(
        O,
        profile,
        gloss(terracotta),
        48,
        shade=lambda a, r, z, k: (
            mix(
                "ad4121",
                "ec9042",
                max(0.05, 0.42 + 0.141 * cos(a * 6) + 0.143 * cos(z * 12)),
            )
            if k < 19
            else mix(soot, terracotta, max(0, (z - 0.97) * 2))
        ),
    )
    for r, z, t in [
        (0.277, 0.035, 0.022),
        (0.207, 0.124, 0.021),
        (0.427, 0.458, 0.011),
        (0.475, 0.828, 0.024),
        (0.219, 1.046, 0.011),
        (0.32, 1.282, 0.021),
    ]:
        ring((0, 0, z), r, t, gloss(soot), n=40, k=6)
    for s in sides:
        with at(scale=(s, 1, 1)):
            tube(
                bez(
                    [
                        (0.392, 0, 0.882),
                        (0.79, 0, 0.968),
                        (0.584, 0, 1.363),
                        (0.432, 0, 1.254),
                        (0.221, 0, 1.115),
                    ],
                    19,
                ),
                [0.05 + 0.017 * cos(j * T / 19) for j in range(20)],
                gloss(soot),
                n=12,
            )
            ell((0.435, 0, 0.891), (0.053, 0.064, 0.07), gloss(terracotta), n=12)
            ell((0.202, 0, 1.119), (0.06, 0.063, 0.055), gloss(soot), n=14)
    for j in range(24):
        with at(rot=(0, 0, T * j / 24)):
            with at((0, -0.383, 0.388), rot=(0.506, 0, 0)):
                poly(
                    [(-0.045, 0.049), (0, -0.069), (0.045, 0.049)],
                    0,
                    0.017,
                    gloss(soot),
                    F,
                )
    # A running hare and olive leaves drawn onto the curved vessel.
    curves = profile[8:12]

    def on_wall(x, z, yaw):
        for (w1, z1), (w2, z2) in zip(curves, curves[1:]):
            if z1 <= z <= z2:
                r = w1 + (w2 - w1) * (z - z1) / (z2 - z1) + 0.004
                a = yaw + x / 0.484
                return r * sin(a), -r * cos(a), z
        raise ValueError(z)

    def silhouette(points, yaw):
        # Subdivide long spans before projecting so the belly cannot occlude the drawing.
        n = len(points)
        cx, cz = sum(x for x, z in points) / n, sum(z for x, z in points) / n
        count = max(1, ceil(max(hypot(x - cx, z - cz) for x, z in points) / 0.033))
        rows = [
            [
                on_wall(cx + (x - cx) * t / count, cz + (z - cz) * t / count, yaw)
                for x, z in points
            ]
            for t in range(1, count + 1)
        ]
        verts = [on_wall(cx, cz, yaw)] + sum(rows, [])
        faces = [(0, j + 1, (j + 1) % n + 1) for j in range(n)]
        for i in range(count - 1):
            for k in range(n):
                a = i * n + 1 + k
                b = i * n + 1 + (k + 1) % n
                faces.append((a, a + n, b + n, b))
        mesh(verts, faces, gloss(soot))

    for j in range(4):
        yaw = T * j / 4
        for px, z, w, d, a in [
            (-0.049, 0.631, 0.143, 0.065, 0.215),
            (0.102, 0.694, 0.071, 0.051, -0.18),
            (0.043, 0.769, 0.08, 0.019, -0.42),
            (0.073, 0.758, 0.079, 0.015, -0.763),
            (-0.183, 0.569, 0.129, 0.021, 0.288),
            (-0.17, 0.641, 0.03, 0.029, 0.21),
            (0.095, 0.599, 0.132, 0.018, 0.137),
        ]:
            points = []
            for u, v in circle(22):
                points.append(
                    (
                        px + w * u * cos(a) - d * v * sin(a),
                        z + w * u * sin(a) + d * v * cos(a),
                    )
                )
            silhouette(points, yaw)
        tube(
            [
                on_wall(0.345 + 0.019 * cos(q * 0.36), 0.559 + 0.012 * q, yaw)
                for q in range(18)
            ],
            0.006,
            gloss(soot),
            n=5,
        )
        for z, x, w in [
            (0.606, 0.294, 0.056),
            (0.687, 0.343, 0.047),
            (0.747, 0.286, 0.062),
        ]:
            silhouette(
                [(x + u * w, z + 0.029 * v + 0.91 * u * w) for u, v in circle(10)], yaw
            )
    edit(
        "Curved the handles into the neck of a hollow terracotta jar. Formed flared black slip bands and a frieze of running hares among olive leaves"
    )


def bulbs():
    def emblem():
        flat_panel(O, 0.313, 0.207, 0.023, 0.022, bone)
        with at((-0.062, -0.016, 0.005)):
            disk((0, 0, 0.011), 0.048, 0.011, navy, n=14)
            box((0, 0, -0.035), (0.051, 0.014, 0.031), navy)
            box((0, 0, -0.061), (0.042, 0.017, 0.01), navy)
            for i in [-1, 0, 1]:
                with at(rot=(0, 0.982 * i, 0)):
                    box((0, 0, 0.075), (0.008, 0.014, 0.021), navy)
        digits((0.068, -0.014, 0), "12", 0.09, navy)

    farm_box(1.318, 1.042, 0.371, "aa693a", 2, emblem)
    for y in [-0.14, 0.14]:
        box((0, y, 0.239), (1.136, 0.019, 0.326), sand, 0.003)
    for x in [-0.286, 0, 0.286]:
        box((x, 0, 0.238), (0.019, 0.834, 0.324), sand, 0.003)
    flat_panel((0, 0, 0.099), 1.175, 0.838, 0.075, 0.064, sand, Z)
    for j, y in enumerate(row(3, 0.282)):
        for k, x in enumerate(row(4, 0.284)):
            with at((x, y, 0.111)):
                # Paper sockets keep the threaded bases away from one another.
                lathe(
                    O,
                    [
                        (0.124, 0.003),
                        (0.109, 0.136),
                        (0.074, 0.155),
                        (0.051, 0.124),
                        (0.048, 0.033),
                    ],
                    cream,
                    n=12,
                )
                turned(
                    O,
                    [(0.039, 0.066), (0.053, 0.114), (0.057, 0.219), (0.061, 0.249)],
                    brass,
                    12,
                )
                tube(
                    [
                        (
                            0.057 * cos(t * 0.535),
                            0.057 * sin(t * 0.535),
                            0.251 - 0.0022 * t,
                        )
                        for t in range(46)
                    ],
                    0.008,
                    steel,
                    5,
                )
                turned(
                    O,
                    [
                        (0.061, 0.236),
                        (0.063, 0.304),
                        (0.089, 0.356),
                        (0.113, 0.401),
                        (0.124, 0.459),
                        (0.118, 0.502),
                        (0.092, 0.551),
                        (0.051, 0.576),
                        (0.013, 0.582),
                    ],
                    "Gfbefae",
                    18,
                )
                turned(
                    O, [(0.038, 0.238), (0.024, 0.315), (0.014, 0.372)], "Gfbf4e5", 10
                )
                with at(rot=(0, 0, 0.167 * sin(j + k))):
                    for s in sides:
                        stick(
                            (s * 0.006, 0, 0.271),
                            (s * 0.052, 0, 0.437),
                            0.004,
                            iron,
                            n=5,
                        )
                    tube(
                        [
                            (-0.052, 0, 0.437),
                            (-0.031, 0, 0.419),
                            (-0.011, 0, 0.443),
                            (0.016, 0, 0.41),
                            (0.036, 0, 0.439),
                            (0.053, 0, 0.437),
                        ],
                        0.005,
                        "Lfea728",
                        5,
                    )
                    curl(
                        [
                            (0.037, -0.101, 0.49),
                            (0.074, -0.089, 0.468),
                            (0.086, -0.079, 0.419),
                        ],
                        0.009,
                        "Wfffbd6",
                        6,
                        5,
                    )
    edit(
        "Counted twelve glass bulbs into divided paper sockets. Fitted separate threaded caps, inner stems and zigzag filaments. Both ends of the timber case carry the matching quantity and bulb symbol"
    )


def sheets():
    # Two banks lean into the central A-frame. Deck feet remain horizontal.
    wood1 = board("97522e")
    for s in sides:
        x = 0.446 * s
        box((x, 0, 0.065), (0.118, 1.041, 0.13), wood1, 0.011)
        for t in sides:
            beam((x, t * 0.26, 0.107), (x, t * 0.026, 2.039), 0.064, beech, 0.007)
            box((x, t * 0.429, 0.177), (0.111, 0.128, 0.201), gun, 0.008)
            bolt((x + 0.062 * s, t * 0.432, 0.179), 0.022, X)
    for y in [-0.18, 0.18]:
        box((0, y, 0.189), (1.163, 0.076, 0.087), wood1, 0.012)
    box((0, 0, 2.008), (1.205, 0.141, 0.128), wood1, 0.012)
    for s in sides:
        with at((0, s * 0.303, 0.138), rot=(s * 0.122, 0, 0)):
            box((0, s * 0.061, 0), (1.212, 0.211, 0.061), wood1, 0.007)
            box((0, s * 0.062, 0.036), (1.213, 0.179, 0.023), rubber, 0.006)
            for j in range(4):
                y = s * (0.015 + j * 0.038)
                h = 1.896 - j * 0.019
                flat_panel((0, y, 0.044 + h * 0.5), 1.184, h, 0.024, 0.018, "G8ee2df")
                gasket(
                    (0, y, 0.044 + h * 0.5),
                    1.175,
                    h - 0.011,
                    0.019,
                    0.012,
                    "W6ac9c9",
                    n=3,
                    k=5,
                )
                for x in [-0.294, 0.294]:
                    for z in (0.357, 1.414):
                        disk((x, y + 0.019 * s, z), 0.042, 0.018, cream, n=10)
            for j in range(2):
                tube(
                    [
                        (-0.427 + 0.113 * j, s * 0.141, 1.605),
                        (-0.139 + 0.113 * j, s * 0.141, 1.899),
                    ],
                    0.008 if not j else 0.005,
                    "Wfffee6",
                    6,
                )
    for x in [-0.311, 0.311]:
        strip(
            [
                (x, -0.479, 0.055),
                (x, -0.452, 0.147),
                (x, -0.219, 2.019),
                (x, -0.182, 2.079),
                (x, 0.181, 2.079),
                (x, 0.219, 2.019),
                (x, 0.452, 0.147),
                (x, 0.479, 0.055),
            ],
            0.058,
            0.016,
            cloth("ea7028"),
        )
        for s in sides:
            box(
                (x, s * 0.35, 0.929),
                (0.113, 0.056, 0.152),
                iron,
                0.013,
                (s * 0.126, 0, 0),
            )
            disk((x, s * 0.384, 0.924), 0.042, 0.033, brass)
            box((x, s * 0.44, 0.174), (0.086, 0.047, 0.041), gun, 0.006)
    edit(
        "Constructed a freestanding glazier’s A-frame with two raked racks, rubber sills and keeper blocks. Four green-edged panes on each side have cork spacers and share a pair of tension straps"
    )


def snow_globe():
    enamel = gloss("ab3639")
    snow = "fffaf1"
    turned(
        O,
        [
            (0.312, 0),
            (0.39, 0.016),
            (0.414, 0.041),
            (0.417, 0.076),
            (0.38, 0.09),
            (0.364, 0.176),
            (0.387, 0.214),
            (0.416, 0.249),
            (0.407, 0.294),
            (0.391, 0.31),
        ],
        enamel,
        38,
    )
    for r, z in [(0.413, 0.061), (0.37, 0.163), (0.416, 0.261), (0.397, 0.293)]:
        ring((0, 0, z), r, 0.011, polished, n=38, k=5)
    for k in range(13):
        with at(rot=(0, 0, T * k / 13)):
            star((0, -0.375, 0.128), 0.038, polished, 0.014, points=6)
    pos = (0, 0, 0.657)
    ell(pos, 0.55, "T99e3fc", n=36, m=24)
    # Snowbank and stone viaduct cross the narrow blue meltwater stream.
    turned(
        O,
        [(0.317, 0.27), (0.394, 0.312), (0.398, 0.336), (0.347, 0.354)],
        gloss("4897b3"),
        36,
    )
    for s in sides:
        ell((0.193 * s, 0.024, 0.349), (0.174, 0.269, 0.118), snow, n=17, m=9)
    with at((0, -0.087, 0.347)):
        outline = (
            [(-0.189, 0), (-0.081, 0)]
            + [
                (0.07 * cos(P - j * P / 10), 0.073 * sin(P - j * P / 10))
                for j in range(11)
            ]
            + [(0.088, 0), (0.189, 0), (0.189, 0.101), (-0.189, 0.101)]
        )
        poly(outline, 0, 0.112, "95786a", Y)
        box((0, 0, 0.111), (0.394, 0.122, 0.028), snow, 0.011)
        for s in sides:
            arc((0, 0.057 * s, 0), 0.081, 0.011, cream, 0, P, F, 10, 5)
    # A chapel with a lit tower and stained-glass lancets.
    with at((0.094, 0.094, 0.376), (0, 0, -0.252)):
        box((0, 0, 0.137), (0.254, 0.194, 0.232), ivory, 0.009)
        poly([(-0.127, 0.241), (0.127, 0.241), (0, 0.366)], 0, 0.198, bone, F)
        for s in sides:
            with at((0.074 * s, 0, 0.303), rot=(0, 0.693 * s, 0)):
                box(O, (0.207, 0.231, 0.031), cherry, 0.008)
                box((0, 0, 0.022), (0.216, 0.244, 0.037), snow, 0.013)
            for y in [-0.058, 0.018, 0.066]:
                ell((0.127 * s, y, 0.202), (0.009, 0.013, 0.031), "Lffb249", n=8)
        box((-0.035, -0.101, 0.209), (0.091, 0.106, 0.277), bone, 0.005)
        cyl((-0.035, -0.101, 0.431), 0.095, 0.207, "2e5868", r2=0.001, n=8)
        ell((-0.035, -0.101, 0.544), 0.024, gilt, n=10)
        for x in [-0.035, 0.066]:
            box(
                (x, -0.157 if x < 0 else -0.099, 0.212),
                (0.036, 0.01, 0.061),
                "Lffae39",
                0.004,
            )
    for x, y, h in [
        (-0.161, 0.066, 0.374),
        (-0.253, -0.03, 0.311),
        (0.279, 0.068, 0.271),
        (-0.048, 0.209, 0.423),
        (0.192, 0.231, 0.264),
    ]:
        for j in range(3):
            z = 0.391 + h * (0.201 + j * 0.237)
            r = (0.239 - 0.045 * j) * h
            cyl((x, y, z), r, h * 0.408, pine, n=9, r2=0.012)
            cyl((x, y, z + h * 0.094), r * 0.976, h * 0.323, snow, n=9, r2=0.007)
    # Tiny delivery van on the crossing.
    with at((0.008, -0.102, 0.482)):
        box((0, 0, 0.032), (0.154, 0.073, 0.042), red, 0.007)
        box((0.037, 0, 0.059), (0.066, 0.077, 0.064), sky, 0.012)
        box((0.037, 0, 0.093), (0.071, 0.082, 0.014), red, 0.006)
        box((-0.04, 0, 0.063), (0.058, 0.057, 0.046), honey, 0.003)
        for s in sides:
            for t in sides:
                disk((s * 0.047, t * 0.037, 0.01), 0.02, 0.016, ink, n=9)
    with part("Snowfall", pos):
        for k in range(96):
            z = rng().uniform(-0.48, 0.936)
            a = k * 2.399963
            r = sqrt(1 - z * z)
            ell(
                (0.488 * r * cos(a), 0.488 * r * sin(a), 0.657 + 0.488 * z),
                rng().uniform(0.005, 0.014),
                white,
                n=6,
                m=4,
            )
    motion("Snowfall", "y")
    note(clearance=["Snowfall"], presentation_yaw=180)
    edit(
        "Set a tiny delivery van on an arched stone bridge under the chapel steeple. Layered the snow on spruce boughs and both roof pitches. A separate ring of flakes turns inside the globe"
    )


def stoneware():
    def jug(p, r, h, c, mark, j):
        with at(p, scale=(r, r, h)):
            profiles = [
                [
                    (0.773, 0),
                    (0.879, 0.017),
                    (1, 0.146),
                    (0.984, 0.493),
                    (0.855, 0.629),
                    (0.419, 0.799),
                    (0.376, 0.899),
                    (0.43, 0.946),
                    (0.396, 0.966),
                    (0.273, 0.961),
                ],
                [
                    (0.642, 0),
                    (0.799, 0.029),
                    (0.911, 0.103),
                    (1, 0.365),
                    (0.953, 0.601),
                    (0.856, 0.709),
                    (0.551, 0.759),
                    (0.553, 0.821),
                    (0.67, 0.854),
                    (0.641, 0.893),
                    (0.453, 0.895),
                ],
                [
                    (0.679, 0),
                    (0.741, 0.011),
                    (0.864, 0.181),
                    (0.919, 0.405),
                    (0.724, 0.618),
                    (0.329, 0.677),
                    (0.29, 0.933),
                    (0.409, 0.956),
                    (0.381, 0.976),
                    (0.251, 0.973),
                ],
            ]
            profile = profiles[j]
            turned(
                O,
                profile,
                gloss(c),
                24,
                shade=lambda a, b, z, k: mix(
                    c,
                    mark,
                    max(
                        0.0,
                        min(
                            1,
                            (z - 0.319) * 2.014
                            + 0.226 * sin(a * 4)
                            + 0.071 * sin(11 * a),
                        ),
                    ),
                ),
            )
            # Unglazed buff foot with visible wheel rings.
            for z0 in [0.029, 0.076, 0.173]:
                r0 = next(
                    a + (c - a) * (z0 - b) / (d - b)
                    for (a, b), (c, d) in zip(profile, profile[1:])
                    if b <= z0 <= d
                )
                lathe(
                    (0, 0, z0),
                    [(r0, -0.011), (r0 + 0.022, 0), (r0, 0.011)],
                    "c28958" if z0 < 0.077 else gloss(c),
                    20,
                    cap=False,
                )
            rim = profile[-1]
            turned(
                (0, 0, rim[1] - 0.04),
                [
                    (rim[0] * 0.848, 0),
                    (rim[0] * 0.939, 0.039),
                    (rim[0] * 1.17, 0.064),
                    (rim[0] * 1.14, 0.143),
                    (rim[0], 0.151),
                ],
                board("b5814b"),
                16,
            )
        if j != 2:
            with at(
                p,
                rot=(0, 0, -1.158 if j == 1 else 0.191),
                scale=(-1 if not j else 1, 1, 1),
            ):
                curl(
                    [
                        (0.368 * r, 0, h * 0.812),
                        (r * 1.43, 0, h * 0.938),
                        (r * 1.461, 0, h * 0.472),
                        (r * 0.822, 0, h * 0.49),
                    ],
                    r * 0.119,
                    gloss(mark),
                    17,
                )

    jug((-0.367, -0.041, 0), 0.179, 0.764, "a5c6ac", "336860", 0)
    jug((0.027, 0.023, 0), 0.187, 0.632, "e8ae64", "884029", 1)
    jug((0.396, -0.073, 0), 0.153, 0.904, "cee3da", "235e7a", 2)
    edit(
        "Threw a cream jug, a squat ochre pot and a long-neck bottle with separate silhouettes. Dipped the shoulders in uneven glazes and left buff turning rings under the handles"
    )


def arrow_sign():
    # Double return path, with each glass tube starting and ending in a socket.
    sign = gloss("293657")
    outline = [
        (-0.876, -0.188),
        (0.189, -0.188),
        (0.189, -0.418),
        (0.87, 0),
        (0.189, 0.418),
        (0.189, 0.188),
        (-0.876, 0.188),
    ]
    with at((0, 0, 0.467)):
        poly(outline, 0, 0.12, sign, F)
        for s in sides:
            tube([(x, 0.056 * s, z) for x, z in outline], 0.016, chrome, n=6, loop=True)
        # Bent sign tubing follows the corners at a small radius.
        for k in range(2):
            path = (
                [
                    (-0.781, -0.024),
                    (-0.781, -0.087),
                    (-0.764, -0.106),
                    (0.271, -0.106),
                    (0.294, -0.126),
                    (0.294, -0.221),
                    (0.318, -0.228),
                    (0.663, -0.016),
                    (0.675, 0.002),
                    (0.651, 0.028),
                    (0.317, 0.235),
                    (0.294, 0.224),
                    (0.294, 0.126),
                    (0.271, 0.106),
                    (-0.766, 0.106),
                    (-0.781, 0.086),
                    (-0.781, 0.026),
                ]
                if k == 0
                else [(-0.627, 0.001), (0.391, 0.001), (0.476, 0.0)]
            )
            y = -0.128 if k == 0 else -0.123
            with part("Neon" if k == 0 else "Dash", (0, y, 0)):
                tube(
                    [(x, y, z) for x, z in path],
                    0.021 if not k else 0.016,
                    "Lff5031" if not k else "Lffda58",
                    n=8,
                )
                for x, z in (path[0], path[-1]):
                    disk((x, -0.088, z), 0.023, 0.081, gun, n=9)
        for x, z in [
            (-0.418, 0.106),
            (0.106, 0.106),
            (0.584, 0.069),
            (0.271, -0.106),
            (-0.294, -0.106),
        ]:
            disk((x, -0.091, z), 0.016, 0.062, chrome, n=8)
        for x in [-0.567, 0.211]:
            box((x, 0.087, 0), (0.13, 0.062, 0.297), iron, 0.017)
            box((x, 0.123, 0), (0.083, 0.015, 0.214), gun, 0.009)
            for s in sides:
                bolt((x, 0.134, 0.074 * s), 0.016, Y, brass)
            socket("Wall_" + ("L" if x < 0 else "R"), (x, 0.149, 0))
        box((-0.213, 0.096, 0), (0.356, 0.081, 0.181), gun, 0.016)
        for x in row(7, 0.029):
            box((x - 0.217, 0.139, 0.022), (0.014, 0.014, 0.088), iron, 0.003)
        curl(
            [
                (-0.342, 0.131, -0.062),
                (-0.311, 0.138, -0.279),
                (-0.031, 0.087, -0.426),
                (0.214, 0.147, -0.014),
            ],
            0.016,
            rubber,
            k=18,
        )
        # A pair of detachable feet for transport.
        with part("Feet", (0, 0.111, -0.467)):
            for x in [-0.567, 0.211]:
                box((x, 0.107, -0.284), (0.066, 0.062, 0.36), gun, 0.006)
                box((x, 0.008, -0.44), (0.165, 0.436, 0.054), iron, 0.012)
    note(travel_part="Feet", presentation_yaw=180)
    edit(
        "Bent a separate two-color neon tube and dash into a rolled metal channel. Added standoffs, a rear transformer and two wall sockets. The shipping feet detach for wall mounting"
    )
