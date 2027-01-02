"""Make and verify desktop builds and unsigned iPhone projects from tracked game files at one commit.

Needs Python 3.10+, Git and Godot 4.8 with matching release templates.
See docs/DEVELOPMENT.md. No editor cache, local configuration or optional
artwork from the working directory can leak into an exported package.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import plistlib
import re
import shutil
import struct
import subprocess
import tempfile
import zipfile

if __package__:
    from . import iphone
    from .ios import shop
else:
    import iphone
    from ios import shop

ROOT = Path(__file__).resolve().parents[1]
TARGETS = {
    "Linux": ("Linux", "DontDropIt.x86_64", "Linux-x86_64"),
    "Windows": ("Windows Desktop", "DontDropIt.exe", "Windows-x86_64"),
    "macOS": ("macOS", "DontDropIt.zip", "macOS"),
    "iOS": ("iOS", "DontDropIt.zip", "iOS-Xcode"),
}
START = {
    "Linux": """Extract the whole folder and start DontDropIt.x86_64 from it.
Keep DontDropIt.pck next to it. If your unzip utility dropped execute
permission, run chmod +x DontDropIt.x86_64 in that folder.""",
    "Windows": """Extract the whole folder and double-click DontDropIt.exe.
Keep DontDropIt.pck next to it. This is an unsigned development build.""",
    "macOS": """Extract the zip with Archive Utility. Leave the app bundle intact.
Built for Apple Silicon and Intel. This is an ad hoc development build
without Apple notarization. macOS may block it. You can also open the
Godot project in the official editor.""",
    "iOS": """Open DontDropIt.xcodeproj on a Mac with Xcode. Select the
DontDropIt target and an iPhone simulator, then press Run. For an iPhone,
select your team under Signing & Capabilities and use a bundle ID you
control. Keep the PCK, project and engine frameworks together.

This is an unsigned project. Build and test it in Xcode before distribution.
It contains no provisioning profile or Apple developer account.

Tap Deliver the cake. Hold Go with your right thumb and slide your left
thumb across the arrows to steer. Ease off before a bend. Turn toward a
leaning cake to catch it. Press the flame for a burst of speed. Pause in
the top right to adjust the controls or return to the garage.

To save or share a photo, open Files > On My iPhone > Don't Drop It! >
postcards. Leave bluebell.cfg in place. It holds your local progress.""",
    "Godot": """Import game/project.godot in Godot 4.8 (standard version).
Allow the first import to finish, then press F5 to play. Blender and
the authoring tools are not needed for this copy.""",
}


def welcome(target, revision):
    controls = "" if target == "iOS" else """
Choose Deliver the cake for the first job. Press Enter to confirm or
Esc to go back. You can also click the signs.

W / Up       Accelerate                Space   Boost or brace
S / Down     Brake                     Shift   Handbrake
A, D         Steer (or Left, Right)    H       Horn
C            Switch camera             B       Look back
P            Photo mode                R       Restart or recover
Esc          Pause

Ease off before the bend. When a load leans, steer in the same direction
to catch it. Try Training in Options for help with speed and steering.
"""
    return f"""DON'T DROP IT!
The valley delivery service
{target}    {revision}

{START[target]}
{controls}
Complete four jobs to open the next district. On the job board choose
Freight board to try all the cargo immediately. Borrowing a vehicle is
free. Your own build stays in the garage.

The game saves progress locally. Find the controls, sound levels,
display options and credits in the game. Engine and third-party
licences are available in the credits.

https://github.com/shahroodazerov-stack/Don-t-Drop-It-
"""


def require(valid, message):
    if not valid:
        raise ValueError(message)


def check_pack(fp):
    """Read a Godot PCK v4 directory and verify every payload, even small remaps."""
    size = fp.seek(0, 2)
    fp.seek(0)
    magic, version, major, minor, _, flags, base, directory = struct.unpack("<4s5IQQ", fp.read(40))
    require((magic, version, major, minor, flags) == (b"GDPC", 4, 4, 8, 2),
            "Expected a Godot 4.8 unencrypted stand-alone pack")
    require(40 <= base < directory < size - 4, "Invalid pack directory")
    fp.seek(directory)
    count, = struct.unpack("<I", fp.read(4))
    entries = {}
    for _ in range(count):
        length, = struct.unpack("<I", fp.read(4))
        require(0 < length < 4096, "Invalid pack entry")
        name = fp.read(length).rstrip(b"\x00").decode()
        offset, length, digest, flag = struct.unpack("<QQ16sI", fp.read(36))
        require(name not in entries and not flag and offset + base + length <= directory,
                f"Invalid directory record for {name}")
        entries[name] = (base + offset, length, digest)
    for key in ("project.binary", "main.tscn.remap", "play/game.gdc", "branding/Opening.png",
                "lettering/LondrinaSolid-OFL.txt", "lettering/Grandstander-OFL.txt"):
        require(key in entries, f"Missing {key}")
    imports = set()
    ids = []
    books = 0
    for name in sorted(entries, key=entries.get):
        offset, length, digest = entries[name]
        fp.seek(offset)
        data = fp.read(length)
        require(len(data) == length and hashlib.md5(data, usedforsecurity=False).digest() == digest,
                f"PCK checksum mismatch for {name}")
        require(not name.startswith(("tests/", "distance/")), f"Development file in pack {name}")
        if name == "branding/Opening.png":
            # The native splash is read before Godot has imported textures.
            require(data.startswith(b"\x89PNG\r\n\x1a\n") and len(data) >= 26,
                    "Missing native splash artwork")
        if name.startswith("catalog/") and name.endswith(".json"):
            books += 1
            for row in json.loads(data):
                ids.append(row["id"])
                require(row["file"].removeprefix("game/") + ".import" in entries, row["file"])
        if name.endswith((".remap", ".import")):
            paths = re.findall(rb'^path(?:\.[^=\n]+)?="res://([^"]+)"', data, re.M)
            require(paths, f"Missing target for {name}")
            for path in paths:
                target = path.decode()
                require(target in entries, f"{name} references absent {target}")
                imports.add(target)
    require(books == 16 and sorted(ids) == list(range(1, 1501)), "Incomplete model library")
    cues = sum(p.endswith(".oggvorbisstr") for p in imports)
    require(cues == 158, f"Expected 158 sound cues, got {cues}")
    print(f"Verified {count} pack entries, {len(ids)} models and {cues} audio cues.", flush=True)


def mac_members(zf):
    names = {member for member in zf.namelist() if member.endswith(".app/Contents/Info.plist")}
    require(len(names) == 1, "Missing macOS bundle")
    plist = names.pop()
    root = plist.removesuffix("Info.plist")
    info = plistlib.loads(zf.read(plist))
    require(info["CFBundleIdentifier"] == "com.sazeri02.dontdropit", "Unexpected bundle ID")
    require(root + "_CodeSignature/CodeResources" in zf.namelist(), "No code signature")
    exe = root + "MacOS/" + info["CFBundleExecutable"]
    require((zf.getinfo(exe).external_attr >> 16) & 0o111, "Executable bit is missing")
    with zf.open(exe) as binary:
        require(binary.read(8) == b"\xca\xfe\xba\xbe\0\0\0\2", "Expected a universal app")
        cpu = {struct.unpack(">5I", binary.read(20))[0] for _ in range(2)}
        require(cpu == {0x01000007, 0x0100000C}, "Missing x86_64 or arm64 slice")
    return root + "Resources/" + info["CFBundleExecutable"] + ".pck"


def verify(filename, target):
    """Check the actual distributed zip and the content imported by Godot."""
    print(f"Checking {filename}...", flush=True)
    with zipfile.ZipFile(filename) as zf:
        names = zf.namelist()
        require(len(names) == len(set(names)), "Duplicate member in zip")
        for name in names:
            p = PurePosixPath(name)
            require(not p.is_absolute() and ".." not in p.parts, f"Unexpected path {name}")
        require("START HERE.txt" in names, "Missing instructions")
        if target == "Godot":
            require(zf.testzip() is None, "Damaged source archive")
            require("game/project.godot" in names and "game/main.tscn" in names, "Missing project")
            require(not any(n.startswith(("game/distance/", "game/.godot/")) for n in names),
                    "Imported files included in source")
            require(sum(n.startswith("game/art/") and n.endswith(".glb") for n in names) == 1500,
                    "Incomplete model library")
            return
        if target == "macOS":
            pack = mac_members(zf)
        elif target == "iOS":
            pack = iphone.verify(zf)
            if "TEST SHOP.txt" in names:
                shop.verify(zf)
        else:
            exe = TARGETS[target][1]
            pack = "DontDropIt.pck"
            with zf.open(exe) as f:
                if target == "Linux":
                    require((zf.getinfo(exe).external_attr >> 16) & 0o111, "No executable permission")
                    header = f.read(20)
                    require(header[:5] == b"\x7fELF\x02" and header[18:] == b"\x3e\0",
                            "Not a Linux x86_64 executable")
                else:
                    header = f.read(64)
                    require(header[:2] == b"MZ", "Missing Windows executable")
                    f.seek(int.from_bytes(header[60:], "little"))
                    require(f.read(6) == b"PE\0\0\x64\x86", "Not a Windows x86_64 executable")
        # Read every file through to its end for the ZIP CRC check. Spool the
        # pack to disk so hundreds of MB need not be resident in memory.
        with tempfile.TemporaryFile() as tmp:
            for name in names:
                with zf.open(name) as f:
                    if name == pack:
                        shutil.copyfileobj(f, tmp, 2**20)
                    else:
                        while f.read(2**20):
                            pass
            check_pack(tmp)


def package(build, target, output, revision):
    output.mkdir(parents=True, exist_ok=True)
    suffix = TARGETS[target][2] if target in TARGETS else target
    filename = output / f"Dont-Drop-It-{suffix}.zip"
    temp = filename.with_suffix(".partial")
    if target == "Godot":
        shutil.copyfile(build / "source.zip", temp)
    elif target in ("macOS", "iOS"):
        shutil.copyfile(build / target / TARGETS[target][1], temp)
    with zipfile.ZipFile(temp, "a" if target in ("macOS", "iOS", "Godot") else "w",
                         compression=zipfile.ZIP_DEFLATED, compresslevel=3) as zf:
        if target in ("Linux", "Windows"):
            for path in (TARGETS[target][1], "DontDropIt.pck"):
                zf.write(build / target / path, arcname=path)
        zf.writestr("START HERE.txt", welcome(target, revision))
    verify(temp, target)
    temp.chmod(0o644)
    temp.replace(filename)
    return filename


def run_godot(engine, project, log, *args):
    print(f"Godot {' '.join(str(v) for v in args)}", flush=True)
    with log.open("wb") as out:
        proc = subprocess.run([engine, "--headless", "--path", project, *args], stdout=out,
                              stderr=subprocess.STDOUT)
    if proc.returncode or re.search(rb"\b(?:ERROR|FATAL):", log.read_bytes()):
        raise RuntimeError(f"Godot failed. See {log}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("targets", nargs="*", help="Linux Windows macOS Godot (default) or iOS")
    parser.add_argument("--ref", default="HEAD", help="Git revision to export")
    parser.add_argument("--godot", default="godot4.8")
    parser.add_argument("--out", type=Path, default=ROOT / "build" / "dist")
    parser.add_argument("--build", type=Path, default=ROOT / "build" / "export")
    parser.add_argument("--verify", action="store_true", help="Only check the existing zips")
    parser.add_argument("--test-shop", action="store_true", help="Include local StoreKit and AdMob sample IDs in iOS")
    args = parser.parse_args()
    if args.test_shop and "iOS" not in args.targets:
        parser.error("--test-shop needs the iOS target")
    targets = args.targets or ["Linux", "Windows", "macOS", "Godot"]
    for target in targets:
        if target not in TARGETS and target != "Godot":
            parser.error("Choose Linux, Windows, macOS, iOS or Godot")
    output = args.out.resolve()
    if args.verify:
        for target in targets:
            suffix = TARGETS[target][2] if target in TARGETS else target
            path = output / f"Dont-Drop-It-{suffix}.zip"
            verify(path, target)
            if args.test_shop and target == "iOS":
                with zipfile.ZipFile(path) as zf:
                    shop.verify(zf)
        return
    build = args.build.resolve()
    build.mkdir(parents=True, exist_ok=True)
    revision = subprocess.check_output(["git", "rev-parse", "--verify", args.ref + "^{commit}"],
                                       cwd=ROOT, text=True).strip()
    print(f"Exporting {revision}", flush=True)
    source = build / "source.zip"
    subprocess.run(["git", "archive", "--format=zip", "-5", "-o", source, revision, "game"],
                   cwd=ROOT, check=True)
    with tempfile.TemporaryDirectory(dir=build) as temp:
        if targets != ["Godot"]:
            project = Path(temp) / "game"
            with zipfile.ZipFile(source) as zf:
                zf.extractall(temp)
            run_godot(args.godot, project, build / "import.log", "--import")
            for target in targets:
                if target == "Godot":
                    continue
                preset, path, _ = TARGETS[target]
                (build / target).mkdir(exist_ok=True)
                exe = build / target / path
                exe.unlink(missing_ok=True)
                if target == "iOS":
                    # Export into a new directory. Godot emits sibling Xcode
                    # files even when the export path ends in .zip.
                    iphone.prepare(project)
                    folder = project.parent / "apple"
                    folder.mkdir()
                    run_godot(args.godot, project, build / "iOS.log",
                              "--export-release", preset, folder / path)
                    if args.test_shop:
                        shop.install(folder)
                    iphone.archive(folder, exe)
                    continue
                if target in ("Linux", "Windows"):
                    exe.with_suffix(".pck").unlink(missing_ok=True)
                run_godot(args.godot, project, build / f"{target}.log",
                          "--export-release", preset, exe)
                require(exe.exists(), f"Failed to export {target}")

    sums = []
    for target in targets:
        file = package(build, target, output, revision)
        digest = hashlib.sha256()
        with file.open("rb") as f:
            for block in iter(lambda: f.read(2**20), b""):
                digest.update(block)
        sums.append(f"{digest.hexdigest()}  {file.name}\n")
        print(sums[-1], end="", flush=True)
    (output / "Dont-Drop-It-SHA256.txt").write_text("".join(sums), encoding="utf-8")


if __name__ == "__main__":
    main()
