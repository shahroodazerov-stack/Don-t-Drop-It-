"""Stage and inspect the unsigned Godot iPhone project in a clean export."""

import json
from pathlib import Path
import plistlib
import re
import struct
from xml.etree import ElementTree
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


def verify_launch(zf: zipfile.ZipFile):
    # Godot appends an artwork hash to the imageset. Follow the image view's
    # real reference so that stray, unreferenced artwork cannot pass the test.
    storyboard = ElementTree.fromstring(zf.read("DontDropIt/Launch Screen.storyboard"))
    view = storyboard.find(".//imageView[@image]")
    require(view is not None and view.get("contentMode") == "center", "Missing centered launch image")
    folder = f"{ASSETS}/{view.attrib['image']}.imageset"
    variants = json.loads(zf.read(f"{folder}/Contents.json"))["images"]
    by_scale = {v["scale"]: v["filename"] for v in variants if "filename" in v}
    for scale in (2, 3):
        raw = zf.read(f"{folder}/{by_scale[f'{scale}x']}")
        require(raw[:8] == b"\x89PNG\r\n\x1a\n" and
                struct.unpack(">II", raw[16:24]) == (316 * scale, 221 * scale),
                f"Incorrect @{scale}x launch artwork")


def verify(zf: zipfile.ZipFile) -> str:
    """Check the actual Xcode handoff, including artwork and the privacy manifest."""
    text = zf.read(SETTINGS).decode()
    require('TARGETED_DEVICE_FAMILY = "1";' in text, "Expected iPhone target")
    require(set(re.findall(r"IPHONEOS_DEPLOYMENT_TARGET = ([^;]+);", text)) == {"15.0"},
            "Expected iOS 15 deployment target in every configuration")
    identifiers = set(re.findall(r"PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);", text))
    require(len(identifiers) == 1 and re.fullmatch(r"[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+", next(iter(identifiers))),
            "Invalid or inconsistent iPhone bundle identifier")
    require("UNASSIGNED" not in text and "DEVELOPMENT_TEAM =" not in text, "Unexpected team")
    require("teamID" not in plistlib.loads(zf.read(OPTIONS)), "Team ID in export settings")
    require("DontDropIt.pck in Resources" in text, "Xcode does not embed the game")
    require(f"{PROJECT}/xcshareddata/xcschemes/DontDropIt.xcscheme" in zf.namelist(), "Missing scheme")
    info = plistlib.loads(zf.read(INFO))
    require(info.get("CFBundleIdentifier") == "$(PRODUCT_BUNDLE_IDENTIFIER)", "Bundle identifier mismatch")
    require(not any(key.endswith("UsageDescription") for key in info),
            "The game does not use the physical camera, Photos or microphone")
    require(set(info["UISupportedInterfaceOrientations"]) == {
        "UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"
    }, "Expected both landscape orientations")
    require(info["UIFileSharingEnabled"] and info["LSSupportsOpeningDocumentsInPlace"],
            "Postcards unavailable in Files")
    require(info["UILaunchStoryboardName"] == "Launch Screen", "Missing launch screen")
    verify_launch(zf)
    privacy = plistlib.loads(zf.read("PrivacyInfo.xcprivacy"))
    require(privacy["NSPrivacyTracking"] is False and not privacy.get("NSPrivacyTrackingDomains")
            and not privacy.get("NSPrivacyCollectedDataTypes") and privacy["NSPrivacyAccessedAPITypes"],
            "Unexpected tracking, data collection or missing privacy reasons")
    icons = json.loads(zf.read(f"{ICONS}/Contents.json"))["images"]
    require(any(i["size"] == "1024x1024" for i in icons), "Missing store icon")
    for icon in icons:
        raw = zf.read(f"{ICONS}/{icon['filename']}")
        # A universal catalogue includes an 83.5 pt @2x icon. The 1024 px
        # single-size store image doesn't need a scale attribute.
        scale = int(icon.get("scale", "1x").removesuffix("x"))
        pixels = tuple(float(side) * scale for side in icon["size"].split("x"))
        require(raw[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II", raw[16:24]) == pixels,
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
