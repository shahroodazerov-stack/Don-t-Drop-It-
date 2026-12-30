"""Arm posing and reversible hand grips.

The bind pose is the character's own gesture. Each finger chain has a second
pose around the 36 mm standard tool grip. Keep rotations in joint space,
including the wrist, so fitting an item never changes a limb's length.
"""

from apparel import *

UNIT = Matrix.Identity(3)
UPPER = 0.287
LOWER = 0.258
DOWN = V((0, 0, -1))


def quat(basis):
    q = basis.to_quaternion().normalized()
    return [round(x, 8) for x in [q.x, q.z, -q.y, q.w]]


def twist(a, axis="Z"):
    return Matrix.Rotation(a, 3, axis)


def swing(aim, flat=DOWN):
    return V(flat).rotation_difference(V(aim).normalized()).to_matrix()


def goal(s, pose):
    """Right handed descriptions mirrored about the sagittal plane."""
    if pose == "wave":
        u, l = (0.25, -0.045, -0.111), (0.049, -0.063, 0.266)
        orientation = twist(-s * 0.158, "Y") @ twist(s * 1.49) @ twist(-1.388, "X")
    elif pose == "cheer":
        u, l = (0.229, -0.087, 0.17), (0.051, -0.056, 0.271)
        orientation = twist(s * 0.155, "Y") @ twist(s * 0.41) @ twist(-1.27, "X")
    elif pose == "waist":
        u, l = (0.212, 0.015, -0.17), (-0.156, -0.154, -0.084)
        orientation = twist(-s * 0.932) @ twist(0.69, "X") @ twist(0.308 * s, "Y")
    elif pose == "point":
        u, l = (0.224, -0.198, -0.021), (0.227, -0.166, 0.059)
        orientation = twist(s * 0.883) @ twist(-0.251, "X") @ twist(s * 0.17, "Y")
    elif pose == "show":
        u, l = (0.126, -0.068, -0.243), (0.051, -0.23, 0.056)
        orientation = twist(s * 0.372) @ twist(s * 1.305, "Y") @ twist(0.103, "X")
    elif pose in ("down", "rest", "stride"):
        u = (
            0.088,
            0.068 * s if pose == "stride" else 0.035 if pose == "rest" else -0.016,
            -0.277,
        )
        l = (
            0.044,
            (
                0.083 * s - 0.076
                if pose == "stride"
                else 0.001 if pose == "rest" else -0.101
            ),
            -0.242,
        )
        orientation = swing((s * l[0], l[1] - 0.068, l[2]), F) @ twist(s * 0.195, "Y")
    elif pose == "touch":
        u, l = (0.077, -0.126, -0.245), (-0.173, -0.188, 0.039)
        orientation = twist(-s * 0.897) @ twist(-0.053, "X") @ twist(s * 0.657, "Y")
    elif pose == "serve":
        u, l = (0.081, -0.084, -0.254), (-0.007, -0.25, -0.007)
        orientation = UNIT
    elif pose == "drum":
        u, l = (0.142, -0.089, -0.226), (-0.078, -0.196, 0.138)
        orientation = twist(-s * 0.67) @ twist(1.97, "X") @ twist(P, "Z")
    elif pose == "toss":
        u, l = (0.181, -0.042, -0.208), (0.099, -0.209, 0.163)
        orientation = twist(s * 0.372) @ twist(s * 1.305, "Y") @ twist(0.103, "X")
    elif pose == "front":
        u, l = (0.068, -0.137, -0.212), (-0.146, -0.238, 0.093)
        orientation = UNIT
    elif pose == "high":
        u, l = (0.203, -0.121, -0.144), (0.025, -0.201, 0.18)
        orientation = UNIT
    elif pose == "hold":
        u, l = (0.141, -0.059, -0.241), (0.024, -0.257, 0.046)
        orientation = UNIT
    elif pose == "read":
        u, l = (0.127, -0.076, -0.248), (0.078, -0.231, -0.113)
        orientation = twist(-0.138, "X")
    elif pose == "carry":
        u, l = (0.155, -0.084, -0.222), (0.058, -0.258, 0.019)
        orientation = UNIT
    else:
        raise ValueError(pose)
    return swing((u[0] * s, *u[1:])), swing((l[0] * s, *l[1:])), orientation


def wrist(s):
    return V((s * 0.034, 0.091, -0.008))


def positions(s, o, pose):
    # The universal carrying pose clears a long skirt as well as work clothes.
    a, b, c = goal(s, pose)
    shoulder = V((o.shoulder * s, -0.003, 1.095))
    elbow = shoulder + a @ DOWN * UPPER
    joint = elbow + b @ DOWN * LOWER
    grip0 = joint - c @ wrist(s)
    return shoulder, elbow, joint, grip0


def digits(s, palm, gesture, c, gloved=False):
    """A clay mitt: three fat fingers in two groups. The index can point alone."""
    sign0 = sign(s)
    up = gesture in ("wave", "point", "show", "toss")
    free = gesture in ("waist", "down", "rest", "touch", "stride")
    r = 0.0225 if not gloved else 0.0230
    out = (0.0183 + r) / 0.0340  # keep the grip clear of a tool
    oval_form(
        (0.052 * s, 0.031, 0.0),
        (0.034, 0.060, 0.072),
        c,
        (0.024, 0.019 * s, 0.091 * s),
        q=0.757,
        n=16,
    )
    oval_form(
        (0.030 * s, 0.068, 0.0),
        (0.042, 0.038, 0.062),
        c,
        (0, 0.017 * s, 0.146 * s),
        q=0.827,
        n=12,
    )
    oval_form((0.034 * s, 0.084, -0.008), (0.044, 0.034, 0.046), c, n=12)
    if gloved:
        oval_form(
            (0.065 * s, 0.035, 0.0), (0.005, 0.03, 0.041), tone(c, 1.251), n=12, q=0.761
        )

    def hinge(name, origin, amount, parent, arc):
        change = twist(amount)
        rot = parent @ change @ parent.inverted()
        key = name + sign0
        arm = source.model.info["grasp"]["Grip" + sign0]
        arm["turns"][key] = quat(rot.inverted())

        @contextmanager
        def on():
            with part(key, origin):
                oblique(key, Z, arc)
                with at(origin, change), at(-V(origin)):
                    yield parent @ change

        return on()

    # Each contact arc passes outside a polished 18.3 mm radius spindle.
    for part0, ids in [("Index", [2]), ("Fingers", [0, 1])]:
        open0 = (
            1 if (up and (gesture != "point" or ids == [2])) else 0.582 if free else 0
        )
        a1 = 0.819 * s * open0
        a2 = 1.613 * s * open0
        root = (0.042 * out * s, -0.011 * out, 0)
        joint = (0.0075 * out * s, -0.0341 * out, 0)
        with hinge(part0, root, a1, palm, [-65, 65]) as first:
            for i in ids:
                z = (i - 1) * 0.0415
                w = r * (0.911 if i == 0 else 1)
                a = [
                    (0.044 * s, 0.001, z),
                    (0.042 * s, -0.013, z),
                    (0.031 * s, -0.024, z),
                    (0.018 * s, -0.032, z),
                    (0.007 * s, -0.0341, z),
                ]
                a = [(x * out, y * out, h) for x, y, h in a]
                flute(a, [w * 0.81, w, w, w, 0.97 * w], c, right=Z, n=9, q=0.884)
                ell((joint[0], joint[1], z), w * 0.99, c, n=9, m=6)
            with hinge(part0 + "Tip", joint, a2, first, [-95, 95]):
                for i in ids:
                    z = (i - 1) * 0.0415
                    w = r * (0.911 if i == 0 else 1)
                    top = (
                        -0.0338 * s,
                        0.001 if i == 1 else -0.006,
                        z,
                    )
                    p = [
                        (0.01 * s, -0.0341, z),
                        (-0.011 * s, -0.035, z),
                        (-0.027 * s, -0.025, z),
                        (-0.0335 * s, -0.014, z),
                        top,
                    ]
                    p = [(x * out, y * out, h) for x, y, h in p]
                    top = p[-1]
                    flute(
                        p,
                        [0.96 * w, w, 0.99 * w, 0.97 * w, 0.93 * w],
                        c,
                        right=Z,
                        n=8,
                        q=0.885,
                    )
                    ell(top, 0.93 * w, c, n=9, m=6)
    # Thumb rolls back from the index on a greeting or a presenting hand.
    omega = -s * (0.566 if up else 0.312 if free else 0)
    with hinge("Thumb", (0.011 * s, 0.065, 0.031), omega, palm, [-61, 61]):
        line = [
            (0.023 * s, 0.061, 0.016),
            (0.003 * s, 0.055, 0.033),
            (-0.018 * s, 0.050, 0.054),
            (-0.038 * s, 0.030, 0.056),
            (-0.047 * s, 0.006, 0.040),
        ]
        flute(line, [0.031, 0.031, 0.029, 0.027, 0.026], c, right=Z, n=10)
        ell(line[-1], 0.026, c, n=10, m=6)


def sleeve_top(o, d, s):
    short = o.sleeve == "short"
    c = weave(o.top)
    color = weave(o.trim)
    if short:
        oval_form((0, 0, -0.241), (0.068, 0.067, 0.102), d.skin, n=14)
    end = 0.19 if short else UPPER
    width = 1.095 if o.coat in ("puffer", "parka") else 0.926 if o.width < 0.205 else 1
    path = [
        (0, 0, z)
        for z in [
            0.081,
            0.063,
            0.032,
            0,
            -0.092,
            -end * 0.739,
            -end + 0.023,
            -end,
            -end - 0.026,
            -end - 0.048,
        ]
    ]
    rs = [0.038, 0.063, 0.081, 0.089, 0.088, 0.084, 0.076, 0.074, 0.061, 0.036]
    check_uv = (
        (lambda p, i, a: (0.046 + 0.382 * acos(cos(a)) / P, 0.093 + (0.1 - p.z) * 1.86))
        if o.extra == "plaid"
        else None
    )
    flute(
        path,
        [r * width for r in rs],
        c,
        [r * width * 1.07 for r in rs],
        n=16,
        q=0.919,
        creases=0.028,
        paint=check_uv,
    )
    if o.extra == "patrol":
        with at((s * 0.088, 0, -0.074), SIDE):
            disk(O, 0.059, 0.026, "fbdfbf", Z, b=0.005, n=15)
            disk((0, 0, s * 0.013), 0.051, 0.012, "254365", Z, b=0.003, n=15)
            for a in range(3):
                box(
                    (0, 0, s * 0.02),
                    (0.021, 0.081, 0.007),
                    SAIL,
                    0.003,
                    rot=(0, 0, P * a / 3),
                )
    for v in [0, 1] if short else [0]:
        z = -(0.151 + 0.026 * v if short else 0.188)
        cyl(
            (0, 0, z),
            width * (0.086 if short else 0.085),
            0.018 if v == 0 else 0.014,
            color if short else tint(c, ivory, 0.102),
            n=16,
            b=0.002,
        )
    if o.coat == "shirt" and not o.extra:
        with at((s * width * 0.087, 0, -0.064), SIDE):
            flat_panel(O, 0.084, 0.104, 0.017, 0.022, color, Z)
            flat_panel((0, 0, 0.01 * s), 0.074, 0.093, 0.008, 0.019, weave(DEEP), Z)
            for i in range(2):
                for t in sides:
                    beam(
                        (0, 0.004 - 0.019 * i, 0.016 * s),
                        (0.024 * t, 0.019 - 0.019 * i, 0.016 * s),
                        0.009,
                        STRAW,
                        0.002,
                    )


def sleeve_end(o, d, s):
    long = o.sleeve == "long"
    c = weave(o.top)
    trim = weave(o.trim)
    color = c if long else d.skin
    r = 1.12 if long else 1
    path = [
        (0, 0, z)
        for z in [0.041, 0.022, -0.018, -0.065, -0.127, -0.209, -0.257, -0.281]
    ]
    widths = [0.034, 0.056, 0.064, 0.063, 0.059, 0.051, 0.044, 0.026]
    flute(path, [w * r for w in widths], color, [w * 1.038 * r for w in widths], n=15)
    if o.sleeve == "rolled":
        sections(
            [
                (-0.091, 0.074, 0.074),
                (-0.085, 0.083, 0.081),
                (-0.065, 0.086, 0.084),
                (-0.052, 0.083, 0.083),
                (-0.045, 0.086, 0.086),
                (-0.017, 0.083, 0.084),
                (-0.01, 0.079, 0.077),
            ],
            trim,
            n=16,
            warp=lambda p, i, a: (p.x, p.y, p.z + 0.005 * cos(2 * a + 0.196 * i)),
        )
        ring((0, 0, -0.077), 0.082, 0.0037, tint(c, ivory, 0.201), Z, n=16, k=5)
        box((0.078 * s, 0, -0.044), (0.022, 0.048, 0.108), c, 0.007)
        cyl((0.091 * s, 0, -0.069), 0.011, 0.007, brass, X, n=10)
    if o.extra == "epaulettes":
        for j in range(3):
            cyl(
                (0, 0, -0.166 + 0.023 * j),
                0.077 + j * 0.0027,
                0.012,
                weave(o.trim),
                n=16,
                b=0.002,
            )
        ring((s * 0.072, -0.001, -0.075), 0.014, 0.004, brass, (s, 0, 0), n=10, k=6)
    if long or o.gloves:
        base = o.gloves or o.top
        cyl((0, 0, -0.216), 0.067, 0.066, base if o.gloves else trim, n=16, b=0.008)
        cyl((0, 0, -0.194), 0.068, 0.011, weave(o.trim), n=16, b=0.002)
        cyl((0.067 * s, 0, -0.225), 0.01, 0.009, brass, X, n=10)


def put_arm(d, o, s, gesture, tool=None, flip=False):
    suffix = sign(s)
    slot = "Grip" + suffix
    pose0 = gesture or ("hold" if tool else "down")
    shoulder, elbow, joint, p = positions(s, o, pose0)
    a, b, c = goal(s, pose0)
    u, l, r = goal(s, "carry")
    moves = [u @ a.inverted(), l @ b.inverted(), r @ c.inverted()]
    aim = positions(s, o, "carry")[3]
    data = {"pose": pose0, "goal": world_point(aim), "basis": quat(c), "turns": {}}
    source.model.info.setdefault("grasp", {})[slot] = data
    for i, key in enumerate(["Shoulder", "Elbow", "Hand"]):
        relative = moves[i] if i == 0 else moves[i - 1].inverted() @ moves[i]
        data["turns"][key + suffix] = quat(relative)
    with limb(
        "Shoulder" + suffix, shoulder, "y" if o.extra == "juggle" else "x", [-157, 108]
    ):
        with at(shoulder, a):
            sleeve_top(o, d, s)
        with limb("Elbow" + suffix, elbow, "x", [-134, 135]):
            with at(elbow, b):
                sleeve_end(o, d, s)
            with limb(
                "Hand" + suffix, joint, "x" if pose0 == "drum" else "z", [-58, 58]
            ):
                with at(p, c):
                    socket(slot)
                    digits(
                        s,
                        c,
                        "hold" if tool else pose0,
                        o.gloves or d.skin,
                        bool(o.gloves),
                    )
                    if tool:
                        with part("Tool" + suffix), at(
                            rot=(0, 0, P if s < 0 and flip else 0)
                        ):
                            tool()
