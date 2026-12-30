"""Wildlife proportions, directed contour lofts and surface-set facial features.

Lengths are in metres. Each character faces -Y. The positive X limbs carry
the suffix _R, as for the human fittings. The named joints are rigid and
overlap softly at shoulders and hocks, like a jointed wood carving.
"""

from forms import *
from growth import spread, vary, world_point, rad
from screenprint import Print, round_loop


def nap(c):
    """Balance the undercoat tile in the painted sRGB palette."""
    return "a" + tone(c, 1.1)[-6:]


def tint(c, light, f):
    return mix(c, light, min(1, max(0, f)))


def sections(rows, c, n=20, q=0.94, axis=Z, shade=None, warp=None, paint=None):
    """Rise along Z or go from chest to rump along Y.
    Rows give station, two radii, transverse offset, then lateral offset.
    Work in local coordinates for painting a pattern on a curved shape.
    """
    rings = []
    colors = []
    tex = []
    for i, row in enumerate(rows):
        s, w, h, *shift = row
        cy, cx = (shift + [0, 0])[:2]
        assert min(w, h) > 0
        pts = []
        for j in range(n):
            a = T * j / n
            u = signedpow(cos(a), q)
            v = signedpow(sin(a), q)
            p = V(
                (cx + w * u, cy + h * v, s)
                if axis == Z
                else (cx + w * u, s, cy - h * v)
            )
            if warp:
                p = V(warp(p, i, a))
            pts.append(p)
            if shade:
                colors.append(pigment(shade(p, i, a))[1])
            if paint:
                tex.append(paint(p, i, a))
        rings.append(pts)
    obj = source.model.active
    first = len(obj.v)
    skin(rings, "Iffffff" if paint else c)
    if colors:
        obj.c[first:] = colors + colors[:n] + colors[-n:]
    if paint:
        if not hasattr(obj, "mapping"):
            obj.mapping = {}
        obj.mapping[first] = tex + tex[:n] + tex[-n:]


def barrel(rows, c, n=20, **kw):
    sections(rows, c, n, axis=Y, **kw)


def oval_form(p, r, c, rot=None, q=0.96, n=16, m=None, warp=None, shade=None):
    """A soft volume, optionally warped and coloured in its unit space."""
    v, f = globe(n, m or max(6, 2 * round(n / 4)), q)
    pts = [V(w) for w in v]
    obj = source.model.active
    start = len(obj.v)
    with at(p, rot, r):
        mesh([warp(a.copy()) for a in pts] if warp else pts, f, c)
    if shade:
        obj.c[start:] = [pigment(shade(a))[1] for a in pts]


def flute(
    path,
    rx,
    c,
    ry=None,
    right=X,
    n=10,
    q=1,
    colors=None,
    cap=True,
    creases=0,
    paint=None,
):
    """An elliptical limb, tail or hair lock carried along a space curve."""
    path = [V(z) for z in path]
    k = len(path)
    if ry == None:
        ry = rx
    if isinstance(rx, (float, int)):
        rx = [rx] * k
    if isinstance(ry, (float, int)):
        ry = [ry] * k
    assert len(rx) == len(ry) == k
    rings = []
    cols = []
    last = V(right)
    for j, p in enumerate(path):
        d = (path[min(k - 1, j + 1)] - path[max(j - 1, 0)]).normalized()
        if abs(d.dot(last.normalized())) > 0.986:
            last = d.orthogonal().normalized()
        v = d.cross(last).normalized()
        u = v.cross(d)
        last = u
        assert min(rx[j], ry[j]) > 0 and u.length > 0.99
        ring0 = []
        for l in range(n):
            a = T * l / n
            scallop = 1 - creases * (1 - cos(4 * a))
            ring0.append(
                p
                + scallop
                * (u * rx[j] * signedpow(cos(a), q) + v * ry[j] * signedpow(sin(a), q))
            )
            if colors:
                cols.append(pigment(colors(j, a) if callable(colors) else colors[j])[1])
        rings.append(ring0)
    node = source.model.active
    first = len(node.c)
    skin(rings, "Iffffff" if paint else c, cap=cap)
    if paint:
        if not hasattr(node, "mapping"):
            node.mapping = {}
        tex = [
            paint(p, j, T * i / n)
            for j, row in enumerate(rings)
            for i, p in enumerate(row)
        ]
        node.mapping[first] = tex + (tex[:n] + tex[-n:] if cap else [])
    if colors:
        node.c[first:] = cols + (cols[:n] + cols[-n:] if cap else [])


def brush(points, r, c, k=7, n=7, tips=(0.18, 0.12), roundness=0.53):
    """Taper the ends of a curved marking or whisker."""
    path = bez(points, k)
    radii = []
    for j in range(k + 1):
        u = j / k
        m = tips[0] * (1 - u) + tips[1] * u
        radii.append(r * (m + (1 - m) * sin(P * u) ** roundness))
    flute(path, radii, c, n=n)


def lock(points, w, c, thick=0.59, right=X, n=9, steps=7, root=0.322, tip=0.061):
    path = bez(points, steps)
    widths = [
        w * (root * (1 - u) + tip * u + max(0, sin(P * u)) ** 0.81 * (1 - 0.456 * u))
        for u in (i / steps for i in range(steps + 1))
    ]
    flute(
        path, widths, c, [x * thick for x in widths], right, n, q=0.867, creases=0.046
    )


def decal(f, x, z, depth=0.0):
    p, normal = f((x, -12, z), Y)
    if p is None:
        raise ValueError(("missed face", x, z))
    return p + normal * depth


def stroke(f, points, r, c, k=8, n=6, tips=(0.19, 0.11), rise=0.26):
    v = bez([(x, 0, z) for x, z in points], k)
    line = [decal(f, p.x, p.z, r * rise) for p in v]
    radii = [
        r
        * (
            tips[0] * (1 - j / k)
            + tips[1] * j / k
            + (1 - max(tips)) * (max(0, sin(P * j / k))) ** 0.38
        )
        for j in range(k + 1)
    ]
    flute(line, radii, c, right=Y, n=n)


def snout(p, w, h, d, c, rot=None):
    """An upside-down pear, wider across the top with a soft highlight."""
    with at(p, rot, (w, d, h)):
        oval_form(
            O,
            (1, 1, 1),
            c,
            n=16,
            m=8,
            q=0.872,
            warp=lambda v: (v.x * (1 + 0.23 * v.z), v.y - 0.122 * v.z, v.z),
            shade=lambda v: tint(c, "d6a18c", 0.147 * max(0, v.z)),
        )
        ell(
            (-0.256, -0.946, 0.418),
            (0.253, 0.077, 0.101),
            mix(c, "ffdfb9", 0.33),
            (0, -0.249, 0),
            n=9,
        )


def wink_axis(up):
    axis0 = (source.model.linear @ V(up)).normalized()
    return [round(a, 6) for a in (axis0.x, axis0.z, -axis0.y)]


def eyeset(
    f,
    x,
    z,
    r,
    iris="6a3d26",
    h=1.162,
    sclera=0.0,
    pupil=0.802,
    yaw=0.38,
    tilt=0,
    gaze=(0, 0),
    key="Eyes",
    sink=0.044,
    lash=0,
    edge="482f32",
):
    """Let eyes close about a common local eyelid line, even on a tilted head."""
    pts = {s: decal(f, x * s, z, -r * sink) for s in sides}
    source.model.info.setdefault("blinks", {})[key] = wink_axis(Z)
    with part(key, (pts[1] + pts[-1]) * 0.5):
        for s in sides:
            with at(pts[s], (tilt, 0, s * yaw), (r, r, r * h)):
                # A black bead sewn into a felt socket, as on the residents.
                oval_form(O, (1.16, 0.40, 1.14), edge, n=14, m=8)
                ell((s * gaze[0] * 0.3, -0.16, 0), (0.96, 0.62, 0.96), "J15110f", n=16, m=10)
                if lash:
                    brush(
                        [
                            (-s * 0.71, -0.181, 0.56),
                            (0, -0.236, 1.241),
                            (s * 0.914, -0.131, 1.146),
                            (s * 1.243, -0.046, 0.335),
                        ],
                        lash,
                        edge,
                        n=5,
                    )


def round_ear(p, scale, c, lining, rot=None, n=18):
    """Scaphal bowl with a deep central shadow and a rolled outer rim."""
    with at(p, rot, scale):
        rings = []
        cols = []
        for rad0, y, col in [
            (0.098, 0.462, c),
            (0.647, 0.363, c),
            (0.927, 0.187, c),
            (1, -0.122, c),
            (0.866, -0.372, c),
            (0.665, -0.417, c),
            (0.573, -0.328, mix(c, lining, 0.735)),
            (0.486, -0.022, lining),
            (0.113, 0.052, tone(lining, 0.782)),
        ]:
            rings.append(
                [
                    (rad0 * cos(a), y, rad0 * sin(a))
                    for a in (T * j / n for j in range(n))
                ]
            )
            cols.extend([pigment(col)[1]] * n)
        obj = source.model.active
        start = len(obj.c)
        skin(rings, c)
        obj.c[start:] = cols + cols[:n] + cols[-n:]


def ear(p, rot, size, c, inside, flop=0, side=0, edge=None, tip=0.07, n=12):
    """Tapered ear, cupped inside, base at zero. Grows upward."""
    with at(p, rot, size):
        profile = [
            (-0.102, 0.312),
            (0.074, 0.625),
            (0.326, 0.975),
            (0.56, 1),
            (0.774, 0.722),
            (0.914, 0.438),
            (1, tip),
        ]
        if edge is None:
            edge = c

        def shape(p, i, a):
            x, y, z = p
            return (
                x + side * z * z,
                y
                + flop * z * z
                + (0.921 * max(0, -sin(a)) ** 4) * min(1, 3 * z + 0.602) * (1 - z**3),
                z,
            )

        def shade(p, i, a):
            if i in (0, 6):
                return c
            if sin(a) < -0.72 and (i in (2, 3, 4, 5)):
                return tint(
                    inside, edge, min(0.614, abs(cos(a)) * 0.45 + (i == 5) * 0.32)
                )
            return edge if i > 4 else c

        sections(
            [(z, w, w * 0.652) for z, w in profile], c, n=n, warp=shape, shade=shade
        )


def sign(s):
    return "_L" if s < 0 else "_R"


def limb(key, pivot, axis="x", limits=(-32, 32), action="rot"):
    @contextmanager
    def node():
        with part(key, pivot):
            motion(key, axis, list(limits), action)
            yield

    return node()


def resthead(center, pivot, rot=None, scale=1, arc=21, name="Head"):
    @contextmanager
    def transform():
        with limb(name, pivot, "y", [-arc, arc]):
            socket("Look" if name == "Head" else name + "Look", center)
            with at(center, rot, scale):
                yield

    return transform()


def bounds_body(p, d, kind="box", key="Hull"):
    """Local root broad-phase shapes. No display-only mesh is auto-converted."""
    source.model.info.setdefault("bodies", []).append(
        dict(
            p=world_point(p),
            size=[round(z, 6) for z in (d[0], d[2], d[1])],
            kind=kind,
            part=key,
        )
    )


def hoof(w, h, c, split=True, edge=None):
    """Contact at z=0. The front of a cloven hoof opens into a shallow V."""
    edge = edge or mix(c, "e9c391", 0.32)
    depth = w * (1.15 if split else 1.29)
    rows = [
        (0, 0.888, 1),
        (0.139, 1, 1.084),
        (0.371, 0.98, 1.03),
        (0.766, 0.81, 0.888),
        (0.94, 0.788, 0.737),
        (1, 0.689, 0.692),
    ]

    def foot(p, i, a):
        seam = max(0, -sin(a)) ** 2 * exp(-16 * cos(a) ** 2) if split else 0
        return p.x, p.y + w * 0.334 * seam * (1 - i / 7), p.z * (1 - 0.351 * seam)

    sections(
        [(h * t, w * dx, depth * dy, w * (0.4 * t - 0.336)) for t, dx, dy in rows],
        c,
        n=16,
        q=0.862,
        warp=foot,
        shade=lambda p, i, a: tint(
            c, edge, (0.618 if i == 1 else 0.036) * (0.4 + 0.6 * abs(cos(a)))
        ),
    )
    if split:
        face = probe(first=len(source.model.active.f) - 82)
        stroke(
            face,
            [(0, 0.041 * h), (0, 0.476 * h), (0, 0.611 * h)],
            0.036 * w,
            tone(c, 0.566),
            k=4,
            n=5,
        )


def paw(w, h, c, toes=3, nails=None):
    """Soft paw with a flattened sole and individually formed toe pads."""
    sections(
        [
            (0, 0.802 * w, 0.897 * w, -0.032 * w),
            (0.23 * h, w, 1.213 * w, -0.145 * w),
            (0.565 * h, 0.946 * w, 1.116 * w, -0.128 * w),
            (0.869 * h, 0.718 * w, 0.742 * w, 0.085 * w),
            (h, 0.541 * w, 0.611 * w, 0.106 * w),
        ],
        c,
        n=12,
        q=0.921,
    )
    for i in range(toes):
        u = (i - (toes - 1) * 0.5) * 1.787 / toes
        v = -1.038 + 0.361 * u * u
        oval_form(
            (u * w, v * w, 0.401 * h),
            (w * 1.231 / toes, w * 0.533, h * 0.398),
            c,
            (0.141, 0, 0.232 * u),
            n=9,
            m=6,
            q=0.892,
            warp=lambda v: (v.x, v.y, max(-0.861, v.z)),
        )
        if nails:
            lock(
                [
                    (u * w, (v - 0.212) * w, 0.426 * h),
                    (u * 1.059 * w, (v - 0.634) * w, 0.351 * h),
                    (u * 1.086 * w, (v - 0.813) * w, 0.141 * h),
                ],
                0.112 * w,
                nails,
                thick=1.07,
                n=6,
                steps=3,
            )


def stance(
    legs,
    step,
    low,
    tip,
    style="split",
    upper=None,
    feet=None,
    shape=1,
    shoal=False,
    rear="Back",
    sole_prefix="Foot_",
    legs_prefix=None,
    shoulder=None,
    paint=None,
):
    """Front and rear pair. Each tuple is lateral spacing, longitudinal
    position, shoulder height, fetlock height, shin width, hoof half-width,
    optionally hoof displacement, knee bias, shoulder thickness and upper tint.
    The measured two-link chain is used by the Godot foot placement code.
    """
    shifts = {"Front": 0, rear: 0.274}
    for end, vals in zip(("Front", rear), legs):
        x, y, high, toe, r, w, *settings = vals
        offset, bias, bulk, coat0 = (settings + [0, 0.181, 1, upper][len(settings) :])[
            :4
        ]
        if not coat0:
            coat0 = low
        back = end == rear
        for s in sides:
            key = legs_prefix(end, s) if legs_prefix else end + sign(s)
            hock = "Knee_" + key
            foot = "Ankle_" + key
            bottom = sole_prefix + key
            h = high - toe
            bend = h * bias * (-1 if back else 1)
            hip = V((s * x, y, high))
            knee = V((s * x, y + offset * 0.471 + bend, high - 0.477 * h))
            ankle = V((s * x, y + offset, toe))
            with limb(key, hip, "x", [-58, 58]):
                p0 = hip.lerp(knee, -0.28)
                # Hind haunches project forward into the flank. The upper
                # mass follows the knee instead of stretching with the shin.
                path = [
                    p0,
                    hip.lerp(knee, -0.08),
                    hip.lerp(knee, 0.192),
                    hip.lerp(knee, 0.437),
                    hip.lerp(knee, 0.746),
                    knee,
                    hip.lerp(knee, 1.12),
                    hip.lerp(knee, 1.16),
                ]
                path[2].y += (1 if not back else -1) * 0.088 * h * bulk
                path[3].y += (1 if not back else -1) * 0.079 * h * bulk
                f = bulk * r
                rx = [
                    f * 0.722,
                    f * 1.619,
                    f * 1.886,
                    f * 1.736,
                    r * 1.255,
                    r * 1.12,
                    r * 0.873,
                    r * 0.387,
                ]
                ry = [
                    v
                    * (
                        1.12 + (0.24 if back else 0.151) * bulk
                        if j in range(1, 4)
                        else 1.02
                    )
                    for j, v in enumerate(rx)
                ]
                if shoulder:
                    shoulder(key, hip, knee, r, coat0, low)
                else:
                    flute(
                        path,
                        rx,
                        coat0,
                        ry=ry,
                        n=12,
                        colors=None if paint else [coat0] * 5 + [low] * 3,
                        paint=paint,
                    )
                with limb(hock, knee, "x", [-79, 79]):
                    path = [
                        knee.lerp(ankle, t)
                        for t in (
                            -0.144,
                            -0.055,
                            0.063,
                            0.289,
                            0.66,
                            0.824,
                            0.96,
                            1.116,
                        )
                    ]
                    path[3].y += (-1 if back else 1) * r * 0.286
                    path[4].y += (-1 if back else 1) * r * 0.353
                    rs = [
                        r * v
                        for v in (
                            0.416,
                            0.943,
                            1.096,
                            0.939,
                            0.817,
                            0.916,
                            0.868,
                            0.457,
                        )
                    ]
                    flute(path, rs, low, ry=[x * shape for x in rs], n=10, paint=paint)
                    with limb(foot, ankle, "x", [-64, 64]):
                        with at((ankle.x, ankle.y, 0)):
                            if feet:
                                feet(key, w, toe, tip)
                            elif style in ("split", "shoe"):
                                hoof(w, toe * 1.259, tip, style == "split")
                            else:
                                paw(
                                    w,
                                    toe * 1.275,
                                    tip,
                                    toes=4 if style == "pads" else 3,
                                    nails="e6c796" if style == "claws" else None,
                                )
                            socket(bottom)
            step0 = source.model.info.setdefault(
                "stride", {"travel": step, "chains": []}
            )
            step0["chains"].append(
                dict(
                    hip=key,
                    knee=hock,
                    ankle=foot,
                    sole=bottom,
                    phase=(shifts[end] + (0.5 if s > 0 else 0)) % 1,
                )
            )


def rhythm(**tracks):
    """Repeated animal gesture. Values are amplitude in degrees or metres,
    cycles per beat, starting phase in turns, and optional bias."""
    curves = source.model.info.setdefault("rhythm", {})
    for name, values in tracks.items():
        row = source.model.info["motion"][name]
        amplitude, frequency, phase, bias = (
            list(values) + [1, 0, 0][len(values) - 1 :]
        )[:4]
        assert frequency > 0 and int(frequency) == frequency
        lo, hi = row["range"]
        assert lo - 0.000001 <= bias - abs(amplitude) and hi + 0.000001 >= bias + abs(
            amplitude
        ), (name, lo, hi, amplitude, bias)
        curves[name] = [amplitude, frequency, phase, bias]
