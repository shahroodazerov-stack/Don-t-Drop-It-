"""Stage and inspect the unsigned Godot iPhone project in a clean export."""

import json
from pathlib import Path
import plistlib
import re
import struct
import zipfile

PROJECT = "DontDropIt.xcodeproj"
SETTINGS = f"{PROJECT}/project.pbxproj"
OPTIONS = "DontDropIt/export_options.plist"
INFO = "DontDropIt/DontDropIt-Info.plist"
ASSETS = "DontDropIt/Images.xcassets"
ICONS = f"{ASSETS}/AppIcon.appiconset"


def require(valid, message):
    if not valid:
        raise ValueError(message)


def prepare(project: Path):
    # Godot insists on a nonempty team even when it only writes a project.
    # Only the disposable git archive receives this preflight value.
    cfg = project / "export_presets.cfg"
    raw = cfg.read_text(encoding="utf-8")
    field = 'application/app_store_team_id=""'
    require(raw.count(field) == 1, "Expected one iPhone preset with a blank team")
    cfg.write_text(raw.replace(field, 'application/app_store_team_id="UNASSIGNED"'), encoding="utf-8")


def archive(folder: Path, output: Path):
    """Package exactly the fresh project and its device and simulator libraries."""
    pbx = folder / SETTINGS
    text = pbx.read_text(encoding="utf-8")
    team = r"(?m)^[ \t]*(?:DEVELOPMENT_TEAM|DevelopmentTeam) = UNASSIGNED;[ \t]*\n"
    text = re.sub(team, "", text)
    require("UNASSIGNED" not in text, "Unexpected signing setting in project")
    pbx.write_text(text, encoding="utf-8")
    opts = folder / OPTIONS
    data = plistlib.loads(opts.read_bytes())
    data.pop("teamID", None)
    data.pop("provisioningProfiles", None)
    opts.write_bytes(plistlib.dumps(data))
    # The game uses its own rendered postcards and asks for no hardware access.
    info = folder / INFO
    data = plistlib.loads(info.read_bytes())
    for key in ("NSCameraUsageDescription", "NSPhotoLibraryUsageDescription", "NSMicrophoneUsageDescription"):
        if data.get(key) == "":
            del data[key]
    info.write_bytes(plistlib.dumps(data))
    with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED, compresslevel=3) as zf:
        for path in sorted(folder.rglob("*")):
            if path.is_file():
                zf.write(path, path.relative_to(folder).as_posix())


def verify(zf: zipfile.ZipFile) -> str:
    """Check the actual Xcode handoff, including artwork and the privacy manifest."""
    text = zf.read(SETTINGS).decode()
    require('TARGETED_DEVICE_FAMILY = "1";' in text, "Expected iPhone target")
    require("UNASSIGNED" not in text and "DEVELOPMENT_TEAM =" not in text, "Unexpected team")
    require("teamID" not in plistlib.loads(zf.read(OPTIONS)), "Team ID in export settings")
    require("DontDropIt.pck in Resources" in text, "Xcode does not embed the game")
    require(f"{PROJECT}/xcshareddata/xcschemes/DontDropIt.xcscheme" in zf.namelist(), "Missing scheme")
    info = plistlib.loads(zf.read(INFO))
    require(set(info["UISupportedInterfaceOrientations"]) == {
        "UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"
    }, "Expected both landscape orientations")
    require(info["UIFileSharingEnabled"] and info["LSSupportsOpeningDocumentsInPlace"],
            "Postcards unavailable in Files")
    require(info["UILaunchStoryboardName"] == "Launch Screen", "Missing launch screen")
    require(zf.getinfo("DontDropIt/Launch Screen.storyboard").file_size, "Missing storyboard")
    for scale in (2, 3):
        require(zf.getinfo(f"{ASSETS}/SplashImage.imageset/splash@{scale}x.png").file_size, "No launch art")
    privacy = plistlib.loads(zf.read("PrivacyInfo.xcprivacy"))
    require(privacy["NSPrivacyTracking"] is False and privacy["NSPrivacyAccessedAPITypes"],
            "Unexpected privacy manifest")
    icons = json.loads(zf.read(f"{ICONS}/Contents.json"))["images"]
    require(any(i["size"] == "1024x1024" for i in icons), "Missing store icon")
    for icon in icons:
        raw = zf.read(f"{ICONS}/{icon['filename']}")
        pixels = int(icon["size"].split("x")[0]) * int(icon["scale"].removesuffix("x"))
        require(raw[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II", raw[16:24]) == (pixels, pixels),
                f"Incorrect icon size for {icon['filename']}")
        require(raw[25] == 2, f"Expected opaque RGB in {icon['filename']}")
    sdk = plistlib.loads(zf.read("DontDropIt.xcframework/Info.plist"))
    slices = set()
    for lib in sdk["AvailableLibraries"]:
        if lib["SupportedPlatform"] == "ios" and "arm64" in lib["SupportedArchitectures"]:
            name = f"DontDropIt.xcframework/{lib['LibraryIdentifier']}/{lib['LibraryPath']}"
            require(zf.getinfo(name).file_size > 0, f"Missing engine library {name}")
            slices.add(lib.get("SupportedPlatformVariant", "device"))
    require(slices == {"device", "simulator"}, "Missing device or simulator slice")
    return "DontDropIt.pck"
