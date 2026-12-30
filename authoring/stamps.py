"""Pack transparent proof renders into catalog pages for the Godot garage.

Run after proof.py. IDs do not depend on alphabetical order. An asset keeps
the same atlas coordinates after a redesign. Only render affected pages when
passing IDs to this script, e.g. --first 1270 --last 1324.
"""

from pathlib import Path
import argparse
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PAGES = ROOT / "game" / "stamps"
WIDTH, HEIGHT, N = 224, 192, 8
CELL = N * N


RESIDENTS = range(1065, 1115)  # shown as head and shoulders


def place(page, index, stamp, bust=False):
    mask = stamp.getchannel("A").point(lambda level: 255 if level > 8 else 0)
    left, top, right, bottom = mask.getbbox()
    if bust:
        # Centre on the head, wherever the arms are.
        rows = mask.crop((left, top, right, top + (bottom - top) // 4))
        a, _, b, _ = rows.getbbox()
        tall = round((bottom - top) * 0.47)
        half = round(tall * WIDTH / HEIGHT / 2)
        mid = left + (a + b) // 2
        left, right, bottom = max(0, mid - half), min(stamp.width, mid + half), top + tall
    tile = stamp.crop((left, top, right, bottom))
    tile.thumbnail((WIDTH - 12, HEIGHT - 14), Image.Resampling.LANCZOS)
    assert tile.width > 0 and tile.height > 0
    x = index % N * WIDTH + (WIDTH - tile.width) // 2
    y = index // N * HEIGHT + (HEIGHT - tile.height) // 2
    page.paste(tile, (x, y))


def pack(opts):
    PAGES.mkdir(exist_ok=True)
    sources = {}
    for path in sorted((ROOT / "game" / "catalog").glob("*.json")):
        for entry in json.loads(path.read_text()):
            if entry.get("revision", 3) != 4:
                continue
            sources[entry["id"]] = opts.source / (Path(entry["file"]).stem + ".png")
    high = opts.last or max(sources)
    for number in range((opts.first - 1) // CELL, (high - 1) // CELL + 1):
        if not opts.partial and any(
            number * CELL + i + 1 not in sources
            for i in range(min(CELL, 1500 - number * CELL))
        ):
            raise RuntimeError(
                "Page contains unreviewed models, finish V4 before packing"
            )
        sheet = Image.new("RGBA", (WIDTH * N, HEIGHT * N))
        count = 0
        for i in range(CELL):
            path = sources.get(number * CELL + i + 1)
            if path:
                with Image.open(path) as im:
                    assert im.mode == "RGBA", path
                    place(sheet, i, im, number * CELL + i + 1 in RESIDENTS)
                count += 1
        file = PAGES / f"page_{number:02}.png"
        sheet.save(file, optimize=False, compress_level=3)
        print(file.name, count, "proofs", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=ROOT / ".scratch/stills")
    parser.add_argument("--first", type=int, default=1)
    parser.add_argument("--last", type=int)
    parser.add_argument("--partial", action="store_true")
    pack(parser.parse_args())
