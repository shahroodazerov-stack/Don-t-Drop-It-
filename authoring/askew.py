"""Set houses and shops a little crooked at export, like models cut and glued by hand.

Everything below the highest usable door stays true, so doors, ramps, stairs
and vehicle bays keep their authored clearances. Above it each building gets its own lean,
flare, twist, roof height and sagging ridge.
"""

from random import Random

import numpy as np

# Lowest height at which a building starts to bend.
HEAD = 2.95
# The atrium lift needs a straight shaft.
CROOKED = (set(range(485, 505)) | set(range(555, 564))) - {494, 496, 558, 559, 560}
CROOKED |= {517, 519, 520, 521, 522, 523, 525, 565, 568, 575, 576, 578, 580, 581, 582}


class Askew:
    """A warp in asset space, Godot axes, for one building."""

    grain = 0.8

    def __init__(self, ident, lo, hi, passages):
        r = Random(ident * 7919)
        self.lo, self.hi = lo, hi
        self.head = max(
            [HEAD] + [p["point"][1] + p["height"] + 0.1 for p in passages.values()]
        )
        self.rise = hi[1] - self.head
        # A short run above a high balcony bends less, not more sharply.
        much = min(1.0, max(0.0, self.rise) / 4.5)
        tall = hi[1] > 13
        self.lean = r.choice((-1, 1)) * r.uniform(0.55, 1.0)
        self.nod = r.uniform(-0.2, 0.2)
        self.flare = r.choice((-0.12, 0.1, 0.16, 0.2)) * (0.7 if tall else 1)
        self.twist = r.choice((-1, 1)) * r.uniform(0.03, 0.08)
        self.lift = r.uniform(-0.04, 0.09) if tall else r.uniform(0.08, 0.5)
        self.sag = 0.0 if tall else r.uniform(0.45, 0.8)
        self.along = 0 if hi[0] - lo[0] > hi[2] - lo[2] else 2
        self.mid = (lo + hi) / 2
        for key in ("lean", "nod", "flare", "twist", "lift", "sag"):
            setattr(self, key, getattr(self, key) * much)

        k = self.along
        self.rows = np.linspace(self.head, hi[1], 9)
        self.bays = np.linspace(lo[k], hi[k], 8)

    def planes(self):
        for y in self.rows[:-1]:
            yield 1, y
        if self.sag:
            for x in self.bays[1:-1]:
                yield self.along, x

    def __call__(self, points):
        p = np.array(points, np.float64)
        # Both curves run straight between cuts, so a roof deck stays under
        # its tiles however differently the two are divided.
        t = np.clip((self.rows - self.head) / self.rise, 0, 1)
        y = p[:, 1]
        bow = np.interp(y, self.rows, t * t * (3 - 2 * t))
        # Flare most at the eaves, then let the roof close again.
        s = 1 + self.flare * np.interp(y, self.rows, np.sin(t * np.pi * 0.72))
        a = self.twist * np.clip((y - self.head) / self.rise, 0, 1)
        u = 2 * (self.bays - self.bays[0]) / (self.bays[-1] - self.bays[0]) - 1
        dip = np.interp(p[:, self.along], self.bays, 1 - u * u)
        x, z = p[:, 0] - self.mid[0], p[:, 2] - self.mid[2]
        p[:, 0] = self.mid[0] + s * (x * np.cos(a) + z * np.sin(a))
        p[:, 2] = self.mid[2] + s * (z * np.cos(a) - x * np.sin(a))
        p[:, 0] += self.lean * bow
        p[:, 2] += self.nod * bow
        p[:, 1] += (self.lift * self.rise - self.sag * dip) * bow
        return p


class Cab:
    """A nose, windscreen lean and roof for one lorry, van or bus."""

    grain = 0.1

    def __init__(self, end, front, axle, waist, top, deck, full, step=0.0475, **shape):
        # Recipes face -Y; Godot faces +Z.
        self.back, self.nose, self.axle = -end, -front, -axle
        self.waist, self.top, self.deck, self.full = waist, top, deck, full
        # Half the height of the ledge where the nose meets the cab.
        self.step = step
        for key in ("snout", "pinch", "droop", "lean", "flare", "dome", "lift"):
            setattr(self, key, shape.get(key, 0.0))

    def planes(self):
        yield 2, self.back
        yield 2, self.axle
        yield 2, (self.axle + self.nose) / 2
        yield 2, (self.back + self.axle) / 2
        yield 1, self.waist - self.step
        yield 1, self.waist + self.step
        for k in (0.35, 0.7, 0.9):
            yield 1, self.waist + (self.top - self.waist) * k

    def __call__(self, points):
        p = np.array(points, np.float64)
        x, y, z = p.T.copy()
        depth = np.clip((z - self.back) / (self.nose - self.back), 0, 1)
        ahead = np.clip((z - self.axle) / (self.nose - self.axle), 0, 1.25)
        below = np.clip((self.waist + self.step - y) / (2 * self.step), 0, 1)
        ahead = ahead * below
        t = np.clip((y - self.waist) / (self.top - self.waist), 0, 1.3)
        # Lorry cabs stand clear of the load. A van roof runs into its body.
        w = (z > self.back - 1e-6) * 1.0 if self.full else depth
        p[:, 0] = x * (1 - self.pinch * ahead) * (
            1 + w * (self.flare * t - self.dome * t**3)
        )
        height = np.clip((y - self.deck) / (self.waist - self.deck), 0, 1)
        p[:, 1] = y - self.droop * ahead * height
        p[:, 1] += self.lift * (self.top - self.waist) * t * w
        p[:, 2] = z + self.snout * ahead + self.lean * t * depth
        return p


def cut(tris, which, columns, axis, level, offset, grain=0.8):
    """Split triangles where a plane crosses them, interpolating each column."""
    d = columns[0][:, axis] + offset - level
    side = d[tris] > 0
    near = np.abs(d[tris]) < 1e-4
    crossed = (side & ~near).any(1) & (~side & ~near).any(1)
    # The warp moves small trim by millimetres at most between its corners.
    crossed &= np.ptp(columns[0][tris], axis=1).max(1) > grain
    if not crossed.any():
        return tris, which, columns
    sel, flags = tris[crossed], side[crossed]
    lone = np.where(
        flags.sum(1) == 1, flags.argmax(1), (~flags).argmax(1)
    )
    row = np.arange(len(sel))
    a, b, c = (sel[row, (lone + i) % 3] for i in range(3))
    edges = np.sort(np.concatenate([np.stack([a, b], 1), np.stack([a, c], 1)]), 1)
    pairs, inverse = np.unique(edges, axis=0, return_inverse=True)
    inverse = inverse.ravel()
    p, q = pairs.T
    f = (d[p] / (d[p] - d[q]))[:, None]
    base = len(columns[0])
    columns = [
        None
        if col is None
        else np.concatenate(
            [col, (col[p] * (1 - f) + col[q] * f).astype(col.dtype)]
        )
        for col in columns
    ]
    ab, ac = base + inverse[: len(sel)], base + inverse[len(sel) :]
    fresh = np.concatenate(
        [np.stack(v, 1) for v in ((a, ab, ac), (ab, b, c), (ab, c, ac))]
    )
    kind = np.tile(which[crossed], 3)
    v = columns[0][fresh]
    area = np.linalg.norm(np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0]), axis=1)
    keep = area > 1e-9
    return (
        np.concatenate([tris[~crossed], fresh[keep]]).astype(tris.dtype),
        np.concatenate([which[~crossed], kind[keep]]),
        columns,
    )


def bend(warp, tris, which, pos, normals, rgba, uvs, origin):
    """Warp one node, returning positions relative to its own moved origin."""
    columns = [pos, normals, rgba, uvs]
    for axis, level in warp.planes():
        tris, which, columns = cut(
            tris, which, columns, axis, level, origin[axis], warp.grain
        )
    pos, normals, rgba, uvs = columns
    world = pos + origin
    moved = warp(world)
    # Carry normals through the warp with two nearby tangent points.
    helper = np.where(np.abs(normals[:, :1]) < 0.7, [[1.0, 0, 0]], [[0, 1.0, 0]])
    tangent = np.cross(normals, helper)
    tangent /= np.linalg.norm(tangent, axis=1)[:, None]
    other = np.cross(normals, tangent)
    step = 0.004
    n = np.cross(
        warp(world + tangent * step) - moved, warp(world + other * step) - moved
    )
    n /= np.linalg.norm(n, axis=1)[:, None]
    home = warp(np.array([origin]))[0]
    return tris, which, (moved - home).astype(np.float32), n.astype(np.float32), rgba, uvs
