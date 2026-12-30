"""Blender modeling vocabulary. XYZ in metres, -Y is the face of a model.
Each part stores a batch of connected or loose shells. Pivots stay in asset space
until assembly so transforming a whole subassembly never moves its hinge twice.
"""

from math import *
from contextlib import contextmanager
from functools import lru_cache
from collections import defaultdict
from random import Random
import mathutils
from mathutils import Vector as V, Matrix, Euler, Quaternion
from mathutils.geometry import tessellate_polygon

P = pi
T = tau
Z = (0, 0, 1)
X = (1, 0, 0)
Y = (0, 1, 0)
F = (0, -1, 0)
O = (0, 0, 0)
sides = (-1, 1)
# sRGB swatches. Prefixes select separate physical surfaces.
ink = "252438"
coal = "373646"
slate = "53586a"
fog = "9fb0bb"
gray = "7c858d"
white = "fff9ee"
ivory = "ffebc8"
cream = "f5d9a1"
red = "de493b"
cherry = "b62f3a"
wine = "763144"
coral = "fb7151"
peach = "f6af78"
orange = "f58225"
gold = "f6b82c"
lemon = "ffe36a"
lime = "aacf50"
leaf = "659648"
green = "378368"
pine = "235650"
mint = "83d2a2"
aqua = "4fc5c7"
teal = "237987"
sky = "6ab9e6"
blue = "3385c2"
navy = "30537e"
indigo = "484981"
lilac = "b398d4"
purple = "805596"
pink = "f08ca1"
rose = "db577b"
blush = "ffd2c9"
umber = "553531"
bark = "794535"
wood = "ae6740"
oak = "cf8b4d"
honey = "e2a45e"
sand = "e9c082"
stone = "ae9c92"
clay = "c46646"
choc = "432931"
rubber = "R272637"
tire = "R353341"
iron = "M404657"
gun = "M627080"
steel = "Ma4b7c5"
chrome = "Md5e3e8"
brass = "Md79631"
copper = "Mba6d43"
gilt = "Mffd160"
glass = "Ga5e8fd"
water = "W41cde3"
lamp = "Lffe196"
ice = "b0e6f4"
pane = "3b687d"
eye = "211e2c"


@lru_cache(None)
def pigment(c):
    tag = c[0] if len(c) == 7 else "C"
    assert tag in "CMRLWGTPBFJHEADVNSKUQIXYZOawfkcb", c
    h = c[-6:]
    rgb = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    return tag, tuple(rgb)


def tone(c, f):
    """Multiply sRGB channels. f=1 leaves paint unchanged."""
    return c[:-6] + "".join(
        f"{min(255,max(0,round(255*q*f))):02x}" for q in pigment(c)[1]
    )


def mix(c, d, t):
    return c[:-6] + "".join(
        f"{round(255*(a*(1-t)+b*t)):02x}" for a, b in zip(pigment(c)[1], pigment(d)[1])
    )


def xyz(p):
    return (p, p, p) if isinstance(p, (int, float)) else p


def mat(rot=None):
    if rot is None:
        return Matrix.Identity(3)
    if isinstance(rot, Matrix):
        return rot.to_3x3()
    if isinstance(rot, Quaternion):
        return rot.to_matrix()
    return Euler(rot, "XYZ").to_matrix()


def aim(v):
    return V(v).normalized().to_track_quat("Z", "Y").to_matrix()


def axes(axis):
    if isinstance(axis, str):
        axis = {"x": X, "y": Y, "z": Z, "f": F}[axis.lower()]
    return V(Z).rotation_difference(V(axis).normalized()).to_matrix()


class Piece:
    def __init__(self, name, pos, parent):
        self.name, self.pos, self.parent = name, V(pos), parent
        self.v = []
        self.f = []
        self.n = []
        self.c = []
        self.m = []
        # Each contiguous range corresponds to one modeling operation. These
        # retain semantic boundaries even when a cap needs a split normal.
        self.shells = []

    def add(self, verts, faces, col, norms=None):
        surface, rgb = pigment(col)
        start = len(self.v)
        if model.stage >= 4:
            self.shells.append(
                (start, start + len(verts), len(self.f), len(self.f) + len(faces), col)
            )
        self.v.extend(verts)
        self.n.extend(norms if norms is not None else [None] * len(verts))
        self.f.extend(tuple(start + i for i in f) for f in faces)
        self.c.extend([rgb] * len(verts))
        self.m.extend([surface] * len(faces))


class Model:
    def __init__(self, seed):
        self.seed = seed
        self.rand = Random(seed)
        self.linear = Matrix.Identity(3)
        self.offset = V(O)
        self.active = Piece("Hull", O, None)
        self.parts = {"Hull": self.active}
        self.info = {}
        self.edits = []
        self.interiors = defaultdict(list)

    def world(self, p):
        return self.offset + self.linear @ V(p)


def detail(description):
    if model.stage >= 2:
        if description not in model.changes:
            model.changes.append(description)
        return True
    return False


def polished():
    return model.stage >= 4


def edit(description):
    """Describe the artist's post-catalog change independently of the first passes."""
    if not polished():
        return False
    if description and description not in model.edits:
        model.edits.append(description)
    return True


def refined():
    return model.stage >= 1


def reset(seed, stage=3):
    global model
    model = Model(seed)
    model.stage = stage
    model.changes = []
    return model


def rng():
    return model.rand


def note(**kwargs):
    model.info.update(kwargs)


@contextmanager
def at(p=O, rot=None, scale=1):
    a, b = model.linear, model.offset
    model.offset = model.world(p)
    model.linear = a @ mat(rot) @ Matrix.Diagonal(V(xyz(scale)))
    try:
        yield
    finally:
        model.linear, model.offset = a, b


@contextmanager
def part(name, pivot=O):
    """Pivot in the current frame. No coordinate change. Use at() to move space."""
    old = model.active
    if name in model.parts:
        raise ValueError("Repeated part " + name)
    piece = Piece(name, model.world(pivot), old.name if old.name != "Hull" else None)
    model.parts[name] = piece
    model.active = piece
    try:
        yield
    finally:
        model.active = old


def socket(name, pos=O):
    with part("Mount_" + name, pos):
        pass


def mesh(verts, faces, col, norms=None):
    M = model.linear
    off = model.offset
    v = [off + M @ V(x) for x in verts]
    if M.determinant() < 0:
        faces = [tuple(reversed(f)) for f in faces]
    if norms is not None:
        N = M.inverted().transposed()
        norms = [(N @ V(x)).normalized() if x is not None else None for x in norms]
    model.active.add(v, faces, col, norms)


@lru_cache(128)
def cube_net(k):
    """Topology of 6 welded patches. Sample a spherical octant per corner."""
    count = 2 * k + 2
    vals = [(-1, i / k) for i in range(k, -1, -1)] + [(1, i / k) for i in range(k + 1)]
    idx = {}
    vert = []
    normal = []
    faces = []
    for axis in range(3):
        for edge in (0, count - 1):

            def get(i, j):
                q = [0] * 3
                q[axis] = edge
                q[(axis + 1) % 3] = i
                q[(axis + 2) % 3] = j
                h = tuple(q)
                if h not in idx:
                    idx[h] = len(vert)
                    vert.append(tuple(vals[x][0] for x in q))
                    normal.append(
                        tuple(V(tuple(vals[x][0] * vals[x][1] for x in q)).normalized())
                    )
                return idx[h]

            for i in range(count - 1):
                for j in range(count - 1):
                    f = (get(i, j), get(i + 1, j), get(i + 1, j + 1), get(i, j + 1))
                    faces.append(f if edge else f[::-1])
    return vert, faces, normal


def world_scale():
    return max(v.length for v in model.linear.col)


def save_volume(kind, values):
    """Conservative interior of an opaque convex primitive. Runtime culling only."""
    if model.linear.determinant() == 0:
        return
    model.interiors[model.active.name].append(
        (
            kind,
            len(model.active.v),
            tuple(model.offset),
            tuple(map(tuple, model.linear.inverted())),
            tuple(values),
        )
    )


@lru_cache(1)
def chamfer_net():
    """24 vertices, 6 face quads + 12 edge quads + 8 corner triangles."""
    signs = []
    normals = []
    lookup = {}
    for a in sides:
        for b in sides:
            for c in sides:
                for axis in range(3):
                    s = (a, b, c)
                    lookup[s, axis] = len(signs)
                    signs.append(s)
                    normals.append(tuple(s[j] if j == axis else 0 for j in range(3)))
    faces = []

    def add(indices):
        ps = [V(signs[i]) + V(normals[i]) for i in indices]
        if (ps[1] - ps[0]).cross(ps[2] - ps[0]).dot(sum(ps, V(O))) < 0:
            indices.reverse()
        faces.append(tuple(indices))

    for axis in range(3):
        a, b = (axis + 1) % 3, (axis + 2) % 3
        for s in sides:
            ids = []
            for u, v in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
                sign = [0] * 3
                sign[axis], sign[a], sign[b] = s, u, v
                ids.append(lookup[tuple(sign), axis])
            add(ids)
            for t in sides:
                ids = []
                for i, j in ((-1, axis), (-1, a), (1, a), (1, axis)):
                    sign = [0] * 3
                    sign[axis], sign[a], sign[b] = s, t, i
                    ids.append(lookup[tuple(sign), j])
                add(ids)
    for start in range(0, 24, 3):
        add([start, start + 1, start + 2])
    return signs, faces, normals


def box(p, d, c, b=None, rot=None, k=1):
    d = xyz(d)
    if min(d) <= 0:
        raise ValueError(("nonpositive box size", p, d))
    if not refined():
        b = 0
    b = min(min(d) * 0.495, min(d) * 0.13 if b is None else b)
    with at(p, rot):
        small = False
        if polished():
            unit = world_scale()
            radius = b * unit
            size = max(d) * unit
            if radius < 0.0016 and size < 0.31:
                b = 0
            if radius < 0.029:
                k = min(k, 1)
            elif radius < 0.066:
                k = min(k, 2)
            small = k == 1 and (radius <= 0.042 or size < 0.58)
            if pigment(c)[0] not in "GWLT" and min(d) * unit > 0.012:
                # The box remaining after shaving a bevel width off two axes
                # is fully internal even at rounded corners.
                core = [s * 0.5 - b for s in d]
                core[core.index(max(core))] += b
                save_volume("box", core)
        if b <= 0:
            verts = []
            faces = []
            norms = []
            for a in range(3):
                for s in sides:
                    i = len(verts)
                    for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                        q = [0] * 3
                        q[a] = s
                        q[(a + 1) % 3] = x
                        q[(a + 2) % 3] = y
                        verts.append([f * j * 0.5 for f, j in zip(d, q)])
                        norms.append([s if j == a else 0 for j in range(3)])
                    faces.append(
                        (i, i + 1, i + 2, i + 3) if s == 1 else (i + 3, i + 2, i + 1, i)
                    )
            mesh(verts, faces, c, norms)
        elif small:
            signs, faces, norms = chamfer_net()
            core = [s * 0.5 - b * 0.77 for s in d]
            vs = [
                tuple(x * d0 + y * b * 0.77 for x, d0, y in zip(s, core, n))
                for s, n in zip(signs, norms)
            ]
            mesh(vs, faces, c, norms)
        else:
            signs, faces, norms = cube_net(k)
            core = [a * 0.5 - b for a in d]
            verts = [
                tuple(x * u + b * v for x, u, v in zip(core, sg, n))
                for sg, n in zip(signs, norms)
            ]
            mesh(verts, faces, c, norms)
    return p


def base(p, d, c, b=None, rot=None, k=1):
    box((p[0], p[1], p[2] + d[2] * 0.5), d, c, b, rot, k)


@lru_cache(None)
def circle(n):
    return [(cos(i * T / n), sin(i * T / n)) for i in range(n)]


def band_faces(a, b, n):
    return [(a + j, a + (j + 1) % n, b + (j + 1) % n, b + j) for j in range(n)]


def lathe(p, profile, c, n=20, axis=Z, cap=True, closed=False, flat=False):
    """Revolve (radius,height) samples from bottom to top, optional hollow loop."""
    if not all(r > 0 for r, z in profile):
        raise ValueError(profile)
    if not refined():
        n = max(5, n * 2 // 3)
    with at(p, axes(axis)):
        verts = [(x * r, y * r, z) for r, z in profile for x, y in circle(n)]
        fs = []
        for i in range(len(profile) - 1):
            fs += band_faces(i * n, i * n + n, n)
        last = (len(profile) - 1) * n
        if closed:
            fs += band_faces(last, 0, n)
        elif cap:
            for j in (0, last):
                o = len(verts)
                verts.extend(verts[j : j + n])
                fs.append(
                    tuple(range(o, o + n)) if j else tuple(reversed(range(o, o + n)))
                )
        if flat:
            facet(verts, fs, c)
        else:
            mesh(verts, fs, c)


def cyl(p, r, h, c, axis=Z, b=None, n=16, r2=None):
    r2 = r if r2 is None else r2
    if h <= 0 or min(r, r2) <= 0:
        raise ValueError((p, r, h, c))
    if not refined():
        b = 0
    b = min(0.45 * h, 0.7 * r, 0.7 * r2, min(h, r, r2) * 0.11 if b is None else b)
    a = h * 0.5
    if polished():
        unit = world_scale()
        radius = unit * max(r, r2)
        if radius < 0.025:
            n = min(n, 8)
        elif radius < 0.055:
            n = min(n, 10)
        elif radius < 0.098:
            n = min(n, 14)
        if b * unit < 0.0024 or (radius < 0.055 and b * unit < 0.004):
            b = 0
        if pigment(c)[0] not in "GWLT" and unit * min(h, r, r2) > 0.022:
            with at(p, axes(axis)):
                save_volume("cylinder", ((min(r, r2) - b) * cos(P / n), a))
    pr = (
        [(r, -a), (r2, a)]
        if b <= 0
        else [(r - b, -a), (r, -a + b), (r2, a - b), (r2 - b, a)]
    )
    lathe(p, pr, c, n, axis)


def disk(p, r, h, c, axis=Y, b=None, n=16):
    cyl(p, r, h, c, axis, b, n)


def facet(v, f, c):
    vs = []
    fs = []
    for face in f:
        fs.append(tuple(range(len(vs), len(vs) + len(face))))
        vs.extend(v[j] for j in face)
    mesh(vs, fs, c)


def signedpow(a, p):
    return copysign(abs(a) ** p, a)


@lru_cache(256)
def globe(n, m, q):
    v = [(0, 0, -1)]
    for j in range(1, m):
        z = P * (j / m - 0.5)
        r = cos(z)
        for x, y in circle(n):
            v.append((signedpow(r * x, q), signedpow(r * y, q), signedpow(sin(z), q)))
    top = len(v)
    v.append((0, 0, 1))
    fs = []
    for i in range(m - 2):
        fs += band_faces(1 + i * n, 1 + (i + 1) * n, n)
    for j in range(n):
        fs.append((0, 1 + (j + 1) % n, 1 + j))
        fs.append((top, top - n + j, top - n + (j + 1) % n))
    return v, fs


def ell(p, r, c, rot=None, n=12, m=None, q=1):
    """Soft clay ellipsoid with optional superellipse exponent q."""
    if not refined():
        n = max(6, n * 2 // 3)
    if polished():
        size = max(xyz(r)) * world_scale()
        if size < 0.023:
            n = min(n, 8)
        elif size < 0.052:
            n = min(n, 10)
        if size < 0.052 and m is None:
            m = 4
    v, f = globe(n, m or max(6, 2 * round(n / 4)), q)
    with at(p, rot, r):
        mesh(v, f, c, v if q == 1 else None)


def stick(a, b, r, c, r2=None, n=10, bev=0):
    d = V(b) - V(a)
    if d.length < 0.000001:
        raise ValueError((a, b))
    cyl((V(a) + V(b)) * 0.5, r, d.length, c, d, bev, n, r2)


def beam(a, b, w, c, bv=None, roll=0):
    d = V(b) - V(a)
    u, v = (w, w) if isinstance(w, (int, float)) else w
    box((V(a) + V(b)) * 0.5, (u, v, d.length), c, bv, aim(d) @ mat((0, 0, roll)))


def capsule(a, b, r, c, r2=None, n=12):
    r2 = r2 or r
    stick(a, b, r, c, r2, n)
    ell(a, r, c, n=n)
    ell(b, r2, c, n=n)


def tube(path, r, c, n=8, loop=False, caps=True):
    """Parallel transport along a polyline. Radii can vary at every point."""
    if not refined():
        n = max(4, n * 2 // 3)
    if polished():
        w = (r if isinstance(r, (int, float)) else max(r)) * world_scale()
        if w < 0.016:
            n = min(n, 5)
        elif w < 0.047:
            n = min(n, 6)
    pts = list(map(V, path))
    l = len(pts)
    rad = [r] * l if isinstance(r, (int, float)) else r
    assert len(rad) == l and l >= 2 and min(rad) > 0, (pts, rad)
    verts = []
    faces = []
    norm = []
    for i, p in enumerate(pts):
        u = (p - pts[i - 1]).normalized() if loop or i else V(O)
        v = (pts[(i + 1) % l] - p).normalized() if loop or i + 1 < l else V(O)
        t = (u + v).normalized()
        if polished() and t.length_squared < 0.000001:
            t = u if u.length_squared else v
        if i == 0:
            h = t.cross(V(Z) if abs(t.z) < 0.95 else V(X)).normalized()
        elif polished():
            # Rotation-minimizing transport avoids a collapsed section after
            # a square corner when a projection would give a zero vector.
            h = (previous.rotation_difference(t) @ h).normalized()
        else:
            h = (h - t * t.dot(h)).normalized()
        previous = t
        w = t.cross(h).normalized()
        for x, y in circle(n):
            norm.append(h * x + w * y)
            verts.append(p + norm[-1] * rad[i])
        if i:
            faces += band_faces((i - 1) * n, i * n, n)
    if loop:
        faces += band_faces((l - 1) * n, 0, n)
    elif caps:
        for j in (0, (l - 1) * n):
            o = len(verts)
            verts.extend(verts[j : j + n])
            norm.extend([None] * n)
            faces.append(
                tuple(range(o, o + n)) if j else tuple(reversed(range(o, o + n)))
            )
    mesh(verts, faces, c, norm)


def ring(p, r, w, c, axis=Z, n=20, k=8):
    with at(p, axes(axis)):
        tube([(x * r, y * r, 0) for x, y in circle(n)], w, c, k, True)


def arc(p, r, w, c, start=0, end=P, axis=F, n=12, k=8):
    with at(p, axes(axis)):
        tube(
            [
                (
                    r * cos(start + (end - start) * i / n),
                    r * sin(start + (end - start) * i / n),
                    0,
                )
                for i in range(n + 1)
            ],
            w,
            c,
            k,
        )


def bez(points, k=12):
    """De Casteljau curve through control polygon."""
    out = []
    for i in range(k + 1):
        work = list(map(V, points))
        while len(work) > 1:
            work = [a.lerp(b, i / k) for a, b in zip(work, work[1:])]
        out.append(work[0])
    return out


def curl(points, r, c, k=12, n=8):
    tube(bez(points, k), r, c, n)


def poly(points, z, depth, c, axis=Z):
    """Extrude a simple 2D outline with crisp edges. F maps xy to xz."""
    pts = list(points)
    l = len(pts)
    if (
        sum(
            x * pts[(i + 1) % l][1] - y * pts[(i + 1) % l][0]
            for i, (x, y) in enumerate(pts)
        )
        < 0
    ):
        pts.reverse()
    v = [(x, y, z + a * depth * 0.5) for a in sides for x, y in pts]
    f = band_faces(0, l, l)
    for tri in tessellate_polygon([[V(x) for x in v[:l]]]):
        f.append(tuple(reversed(tri)))
        f.append(tuple(i + l for i in tri))
    with at(rot=axes(axis)):
        facet(v, f, c)


def star(p, r, c, depth=None, points=5, ratio=0.51, axis=F, phase=P / 2):
    with at(p, axes(axis)):
        poly(
            [
                (
                    cos(phase + i * P / points) * r * (ratio if i % 2 else 1),
                    sin(phase + i * P / points) * r * (ratio if i % 2 else 1),
                )
                for i in range(points * 2)
            ],
            0,
            depth or r * 0.13,
            c,
        )


def bolt(p, r, axis=F, c=steel):
    cyl(p, r, r * 0.7, c, axis, 0, 6)


def studs(a, b, count, r, axis=F, c=steel):
    for i in range(count):
        bolt(V(a).lerp(V(b), i / max(1, count - 1)), r, axis, c)


def stripes(p, w, h, c=ink, count=4):
    with at(p):
        gap = w / count
        for i in range(count):
            x = -w / 2 + gap * (i + 0.5)
            poly(
                [
                    (x - gap * 0.48, -h / 2),
                    (x, -h / 2),
                    (x + gap * 0.48, h / 2),
                    (x, h / 2),
                ],
                0,
                min(0.006, h * 0.05),
                c,
                F,
            )


def peeper(p, r, c=eye, shine=True):
    ell(p, r, c)
    if shine:
        ell(V(p) + V((-0.23, -0.89, 0.36)) * r, r * 0.24, white, n=8)


def smile(p, r, c=choc):
    with at(p):
        curl(
            [
                (-r, 0, 0),
                (-0.5 * r, -0.17 * r, -0.8 * r),
                (0.5 * r, -0.17 * r, -0.8 * r),
                (r, 0, 0),
            ],
            r * 0.105,
            c,
            10,
        )


def row(count, spacing):
    return [(i - (count - 1) * 0.5) * spacing for i in range(count)]
