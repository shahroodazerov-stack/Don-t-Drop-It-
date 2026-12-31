"""Seamless surfaces for the handmade look: one shade map and one normal map per stuff.

    python authoring/stuffs.py            # writes game/materials/*.png

The shade map multiplies whatever colour a model already has, so it stays close to white.
handmade.gd decides which surface of the library is made of which stuff.
"""
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[1] / "game/materials"
N = 512
rnd = np.random.default_rng(8)
Y, X = np.mgrid[0:N, 0:N] / N


def noise(low, high, tilt=1.):
    """Tileable band noise, low..high in cycles per tile, scaled to -1..1."""
    f = np.hypot(*np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N))
    spectrum = np.fft.fft2(rnd.standard_normal((N, N))) * ((f >= low) & (f <= high)) / np.maximum(f, 1) ** tilt
    a = np.fft.ifft2(spectrum).real
    return a / np.abs(a).max()


def fibres(count, length, width, bend=.6):
    """Short loose hairs laid over each other. Later ones lie on top."""
    h = np.zeros((N, N))
    for k in range(count):
        p, a, turn = rnd.random(2) * N, rnd.random() * 2 * np.pi, rnd.normal(0, bend) / length
        level = .35 + .65 * rnd.random()
        for _ in range(int(length * (.5 + rnd.random()))):
            i, j = int(p[0]) % N, int(p[1]) % N
            h[i, j] = max(h[i, j], level)
            p += np.sin(a), np.cos(a)
            a += turn
    f = np.hypot(*np.meshgrid(np.fft.fftfreq(N), np.fft.fftfreq(N)))
    return np.fft.ifft2(np.fft.fft2(h) * np.exp(-(f * width * 4.4) ** 2)).real


def unit(h):
    return (h - h.min()) / (h.max() - h.min())


def clay():
    press = noise(2, 9, 1.5)
    h = press * .9 + noise(20, 90, .8) * .10
    for _ in range(26):  # thumbs: an oval of ridges, bent round a whorl
        cx, cy, a, r = *rnd.random(2), rnd.random() * np.pi, rnd.uniform(.055, .095)
        dx, dy = (X - cx + .5) % 1 - .5, (Y - cy + .5) % 1 - .5
        u, v = dx * np.cos(a) + dy * np.sin(a), dy * np.cos(a) - dx * np.sin(a)
        fade = np.clip(1 - (u / r) ** 2 - (v / r / 1.45) ** 2, 0, 1) ** .7
        d = np.hypot(u, (v + r * .5) * .62) + .004 * press
        h += fade * (.085 * np.sin(d * 2 * np.pi * 92) - .20)
    shade = .93 + .07 * press - .05 * unit(noise(40, 200, .3))
    return h, shade, 5.2


def foil():
    """Kitchen foil, crumpled and smoothed flat again."""
    p = rnd.random((130, 2))
    tilt = rnd.normal(0, 1, (130, 2))
    best, h = np.full((N, N), 9.), np.zeros((N, N))
    for (x, y), (a, b) in zip(p, tilt):
        dx, dy = (X - x + .5) % 1 - .5, (Y - y + .5) % 1 - .5
        d = np.hypot(dx, dy)
        h = np.where(d < best, (a * dx + b * dy) * 1.5, h)
        best = np.minimum(best, d)
    f = np.hypot(*np.meshgrid(np.fft.fftfreq(N), np.fft.fftfreq(N)))
    h = np.fft.ifft2(np.fft.fft2(h) * np.exp(-(f * 9) ** 2)).real + noise(3, 14) * .05
    return h, .95 + .05 * noise(4, 30), 8.


def felt():
    f = fibres(9000, 46, 1.1)
    h = unit(f) + noise(3, 12) * .35
    return h, .78 + .25 * unit(f) + .05 * noise(3, 14), 2.6


def yarn():
    """Wool wound round something: strands side by side, each with its own twist."""
    strands = 14
    v = (Y + .012 * np.sin(2 * np.pi * X) + .006 * np.sin(2 * np.pi * (2 * X + .3))) * strands
    row, t = np.floor(v) % strands, v % 1
    lift = rnd.uniform(.72, 1, strands)[row.astype(int)]
    h = np.sqrt(np.clip(1 - (2 * t - 1) ** 2, 0, 1)) * lift
    ply = np.sin(2 * np.pi * (X * 22 + t * 1.1 + rnd.random(strands)[row.astype(int)]))
    hair = unit(fibres(3500, 34, .9))
    h = h + .11 * ply * (h > .3) + .16 * hair
    return h, .52 + .42 * unit(h) + .10 * hair, 5.


def knit():
    n = 8
    u, v, h = X * n % 1, Y * n % 1, np.zeros((N, N))
    for s in (-1, 1):  # the same stitch the puppets wear, see puppets.py
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                x, y, a = u - (.5 + s * .235 + dx), (1 - v) - (.5 + dy), s * .40
                p, q = x * np.cos(a) - y * np.sin(a), x * np.sin(a) + y * np.cos(a)
                d = (p / .235) ** 2 + (q / .74) ** 2
                h = np.maximum(h, np.sqrt(np.clip(1 - d, 0, 1)) * (.86 + .14 * (.5 - y)) + .06 * np.sin((q * 5 + p * 9) * 2 * np.pi) * (d < .8))
    hair = unit(fibres(3000, 30, .9))
    h = h + .14 * hair
    return h, .42 + .52 * unit(h) + .08 * hair, 6.


def weave():
    """Coarse sacking, over one and under one."""
    n = 32
    a, b = X * n, Y * n
    over = (np.floor(a) + np.floor(b)) % 2
    slub = 1 + .3 * noise(4, 40)
    warp = np.sqrt(np.clip(1 - (2 * (a % 1) - 1) ** 2, 0, 1)) * (.62 + .38 * np.sin(np.pi * (b % 1)) * over)
    weft = np.sqrt(np.clip(1 - (2 * (b % 1) - 1) ** 2, 0, 1)) * (.62 + .38 * np.sin(np.pi * (a % 1)) * (1 - over))
    h = np.where(over > 0, np.maximum(warp, weft * .8), np.maximum(weft, warp * .8)) * slub + .12 * unit(fibres(2500, 30, .8))
    return h, .62 + .36 * unit(h), 2.6


def card():
    """Grey board: pulp flecks, a few scuffs and the ghost of the corrugation."""
    pulp = unit(fibres(5200, 16, .9, 1.4))
    h = .30 * pulp + .10 * np.sin(2 * np.pi * X * 24) + .25 * noise(3, 10)
    flecks = unit(fibres(240, 10, .8, 1.))
    return h, .93 + .06 * pulp - .16 * flecks + .02 * np.sin(2 * np.pi * X * 24), 2.2


def brush():
    """House paint put on with a stiff brush."""
    f = np.fft.fftfreq(N) * N
    fx, fy = np.meshgrid(f, f)
    streak = np.fft.ifft2(np.fft.fft2(rnd.standard_normal((N, N))) * np.exp(-(fx / 5) ** 2) * (np.abs(fy) > 6) * np.exp(-(fy / 110) ** 2)).real
    streak /= np.abs(streak).max()
    return streak * .30 + noise(2, 8) * .45, .955 + .055 * streak + .035 * noise(2, 9), 3.2


SIDECAR = """[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://materials/%s"

[params]

compress/mode=0
compress/normal_map=%d
mipmaps/generate=true
detect_3d/compress_to=0
"""

SHEET = """[remap]

importer="2d_array_texture"
type="CompressedTexture2DArray"

[deps]

source_file="res://materials/%s"

[params]

compress/mode=0
compress/channel_pack=0
mipmaps/generate=true
slices/horizontal=1
slices/vertical=8
"""


def sheets():
    """Stack the maps, so one material can wear any stuff. The order is that of handmade.gdshaderinc."""
    for tag in ("shade", "normal"):
        name = "stuffs_%s.png" % tag
        sheet = Image.new("RGB", (N, N * 8))
        for i, stuff in enumerate(("clay", "foil", "felt", "yarn", "knit", "weave", "card", "brush")):
            sheet.paste(Image.open(OUT / ("%s_%s.png" % (stuff, tag))), (0, N * i))
        sheet.save(OUT / name, optimize=True)
        (OUT / (name + ".import")).write_text(SHEET % name)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for make in (clay, foil, felt, yarn, knit, weave, card, brush):
        h, shade, relief = make()
        dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * relief
        dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * relief
        n = np.dstack((-dx, dy, np.ones_like(h)))
        n /= np.linalg.norm(n, axis=2, keepdims=True)
        for tag, image in (("shade", np.dstack([np.clip(shade, 0, 1)] * 3)), ("normal", n * .5 + .5)):
            name = "%s_%s.png" % (make.__name__, tag)
            Image.fromarray((image * 255).round().astype(np.uint8)).save(OUT / name, optimize=True)
            (OUT / (name + ".import")).write_text(SIDECAR % (name, tag == "normal"))
        if make is felt:  # the menus are cut from a thinner, evenly dyed cloth
            flat = np.clip(.965 + .34 * (shade - shade.mean()), 0, 1)
            Image.fromarray((np.dstack([flat] * 3) * 255).round().astype(np.uint8)).save(OUT.parent / "lettering/felt.png")
        print(make.__name__, "shade %.2f..%.2f" % (shade.min(), shade.max()), "slope %.2f" % np.abs(dx).mean())
    sheets()
