"""Turn Godot's Web export into a site that streams its pack in small parts.

    godot --headless --path game --export-release Web
    python authoring/web.py build/Web

authoring/web/first.txt lists what a new player meets, in order. Resources up to
the first blank line load before the title. The next group loads on the way
to the cake delivery. The rest of the
career follows and downloads ahead of the player. Everything else downloads when
the game first reads it. A stale list only makes loading slower. To renew it:

    godot --verbose --path game -s res://tests/startup.gd -- --qa - trace > title.log
    XDG_DATA_HOME="$(mktemp -d)" godot --headless --verbose --path game --fixed-fps 30 \\
        -s res://tests/playthrough.gd -- sharp 420 > one.log
    godot --headless --verbose --path game \\
        -s res://tests/game.gd -- --qa - career fast > two.log
    python authoring/web.py trace title.log one.log two.log

The first log uses a real renderer (Xvfb also works). Without one, omit it.
In that case we load all of the material maps up front to be safe.
"""
import hashlib
import json
from pathlib import Path
import re
import shutil
import struct
import sys

HERE = Path(__file__).resolve().parent / "web"
BYTES = 512 * 1024
HEADER = 104
IMPORTED = ".godot/imported/"


def require(valid, message):
    if not valid:
        raise SystemExit(message)


def original(name):
    """.godot/imported/0475_rope_coil.glb-440045aa....scn is 0475_rope_coil.glb"""
    return re.sub(r"-[0-9a-f]{32}\..*$", "", name.removeprefix(IMPORTED))


def trace(*logs):
    """List what Godot loaded in its --verbose logs, in order. A gap follows the garage."""
    names = {}
    materials = dict.fromkeys(sorted(path.name for path in (HERE.parents[1] / "game/materials").rglob("*.png")), True)
    garage = cake = None
    for log in logs:
        lines = Path(log).read_text(errors="replace").splitlines()
        if any(line.startswith(("ERROR:", "SCRIPT ERROR:", "handle_crash:", "ISSUE ")) for line in lines):
            raise SystemExit(f"Refusing to rebuild the loading order from a failed run in {log}")
        for line in lines:
            if match := re.match(r"Loading resource: res://(" + re.escape(IMPORTED) + r"\S+)", line):
                names[original(match[1])] = True
            elif garage is None and (line == "Title ready" or re.match(r"[\d.]+ opening", line)):
                # Headless Godot omits the detail maps. Once we have seen
                # the real title, put the remaining ones on the first road.
                if line != "Title ready":
                    names.update(materials)
                garage = len(names)
                names.update(materials)
            elif cake is None and re.match(r"[\d.]+ paid  job 0 ", line):
                cake = len(names)
    require(garage, "Start with tests/startup.gd in trace mode or tests/playthrough.gd")
    names = list(names)
    # The packing stamps and departure sounds must be available immediately.
    # Otherwise drawing the progress screen itself blocks the download.
    groups = split_opening(names[:garage], names[garage:cake] if cake else [], names[cake or garage:])
    (HERE / "first.txt").write_text("\n\n".join("\n".join(group) for group in groups if group) + "\n")


def split_opening(garage, cake, rest):
    stamps = {"page_00.png", "page_19.png", "page_23.png", "ready.ogg", "close.ogg"}
    # A clean trace never plays the spill sound.
    if cake and "flop.ogg" in rest:
        rest.remove("flop.ogg")
        cake.append("flop.ogg")
    # Opening the pause menu and resuming should never seek across the pack.
    menu = {"page.ogg", "tick.ogg", "press.ogg", "write.ogg", "back.ogg", "confirm.ogg"}
    early = stamps | menu
    return (garage + [n for n in cake if n in early] + [n for n in rest if n in menu],
            [n for n in cake if n not in early], [n for n in rest if n not in menu])


def reorder(data, garage, career, cake_count=0):
    """Rewrite a Godot PCK v4 in the order it is needed. Returns the pack and where both lists end."""
    head = data[:40]
    magic, version, _, _, _, flags, base, directory = struct.unpack("<4s5IQQ", head)
    require((magic, version, flags) == (b"GDPC", 4, 2), "Expected a plain Godot PCK v4")
    at = directory
    count, = struct.unpack_from("<I", data, at)
    at += 4
    files = {}
    for _ in range(count):
        length, = struct.unpack_from("<I", data, at)
        name = data[at + 4:at + 4 + length]
        at += 4 + length
        files[name.rstrip(b"\0").decode()] = (name, *struct.unpack_from("<QQ16sI", data, at))
        at += 36
    rank = {name: i for i, name in enumerate(garage + career)}

    def place(name):
        if not name.startswith(IMPORTED):
            # Scripts, settings and small sidecars are needed all over the game.
            return -1, name
        return rank.get(original(name), len(rank)), name

    # The directory follows the header, because Godot reads it on startup.
    size = 4 + sum(4 + len(record[0]) + 36 for record in files.values())
    start_of_files = HEADER + size + -(HEADER + size) % 32
    body = bytearray(start_of_files)
    records = bytearray(struct.pack("<I", count))
    seen = {}
    ends = {}
    for name in sorted(files, key=place):
        raw, start, length, digest, flag = files[name]
        if (digest, length) not in seen:
            body += bytes(-len(body) % 32)
            seen[digest, length] = len(body) - start_of_files
            body += data[base + start:base + start + length]
        for key, limit in (("first", len(garage)), ("cake", len(garage) + cake_count), ("career", len(rank))):
            if place(name)[0] < limit:
                ends[key] = -(-len(body) // BYTES)
        records += struct.pack("<I", len(raw)) + raw + struct.pack("<QQ16sI", seen[digest, length], length, digest, flag)
    body[:HEADER] = data[:HEADER]
    struct.pack_into("<QQ", body, 24, start_of_files, HEADER)
    body[HEADER:HEADER + size] = records
    return bytes(body), ends


def patch(path, *changes):
    text = path.read_text()
    for old, new in changes:
        require(text.count(old) == 1, f"{path.name} no longer has exactly one: {old}")
        text = text.replace(old, new)
    path.write_text(text)


def opening(site, index):
    """Keep the engine's real settings. Draw the road through both loading stages."""
    page = site / "index.html"
    exported = page.read_text()
    config = re.search(r"const GODOT_CONFIG = (\{[^\n]+\});", exported)
    require(config and "const GODOT_THREADS_ENABLED = false;" in exported, "Expected a single-threaded Web export")
    files = json.loads(config[1])["fileSizes"]
    total = files["index.wasm"] + min(index["size"], index["first"] * index["bytes"])
    template = (HERE / "opening.html").read_text()
    page.write_text(template.replace("$GODOT_CONFIG", config[1]).replace("$OPENING_BYTES", str(total)))
    game = HERE.parents[1] / "game"
    for asset in ("ui/wordmark.svg", "lettering/Grandstander.ttf", "lettering/Grandstander-OFL.txt", "branding/Bluebell.png"):
        shutil.copyfile(game / asset, site / Path(asset).name)
    for name in ("opening.css", "opening.js"):
        shutil.copyfile(HERE / name, site / name)


def build(site):
    groups = [part.split() for part in (HERE / "first.txt").read_text().split("\n\n")]
    garage, cake, career = groups if len(groups) == 3 else (groups[0], [], groups[1])
    source = site / "index.pck"
    data, ends = reorder(source.read_bytes(), garage, cake + career, len(cake))
    folder = site / "pack"
    folder.mkdir()
    parts = []
    for at in range(0, len(data), BYTES):
        part = data[at:at + BYTES]
        # Named by content, so a browser never mixes parts of two versions.
        parts.append(hashlib.sha256(part).hexdigest()[:16])
        (folder / f"{parts[-1]}.bin").write_bytes(part)
    index = {"size": len(data), "bytes": BYTES, **ends, "parts": parts}
    (site / "pack.json").write_text(json.dumps(index))
    for name in ("pack.js", "shaders.js", "shaders.json"):
        (site / name).write_text((HERE / name).read_text())
    source.unlink()
    patch(site / "index.js",
          ('Module["copyToFS"]=GodotFS.copy_to_fs;', 'Module["copyToFS"]=GodotFS.copy_to_fs;Module["FS"]=FS;'),
          ("this.preloadFile(pack, pack),", "Pack.open(preloader),"),
          # Propagate an interrupted stream to the preloader's retry handler.
          ("controller.close();\n\t\t\t\t});", "controller.close();\n\t\t\t\t}, error => controller.error(error));"),
          ("for (const file of preloader.preloadedFiles) {",
           "Pack.mount(me.rtenv['FS'], me.config.mainPack || `${me.config.executable}.pck`);\n\t\t\t\t\t\tfor (const file of preloader.preloadedFiles) {"))
    opening(site, index)
    print(f"{len(parts)} parts, {len(data) / 1e6:.0f} MB in all, {ends['first'] * BYTES / 1e6:.0f} MB before the game starts")


if __name__ == "__main__":
    if sys.argv[1] == "trace":
        trace(*sys.argv[2:])
    else:
        build(Path(sys.argv[1]))
