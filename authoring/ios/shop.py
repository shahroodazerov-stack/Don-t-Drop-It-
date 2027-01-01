"""Add the local StoreKit scheme and Google's sample ad unit to a fresh iOS export."""

import json
from pathlib import Path
import plistlib
from xml.etree import ElementTree as ET

HERE = Path(__file__).resolve().parent
PROJ = "DontDropIt.xcodeproj"
SCHEME = f"{PROJ}/xcshareddata/xcschemes"
TEST_APP = "ca-app-pub-3940256099942544~1458002511"
SDK = "https://github.com/googleads/swift-package-manager-google-mobile-ads.git"
PACKAGE = "DAAE63F8A38D426100B29801"
PRODUCT = "DAAE63F8A38D426100B29802"
LINK = "DAAE63F8A38D426100B29803"


def once(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f"Unexpected Xcode template around {old}")
    return text.replace(old, new)


def add_package(text):
    additions = f"""
        {PACKAGE} = {{isa = XCRemoteSwiftPackageReference; repositoryURL = "{SDK}";
            requirement = {{kind = exactVersion; version = 12.14.0; }}; }};
        {PRODUCT} = {{isa = XCSwiftPackageProductDependency; package = {PACKAGE}; productName = GoogleMobileAds; }};
        {LINK} = {{isa = PBXBuildFile; productRef = {PRODUCT}; }};
"""
    text = once(text, "objects = {", "objects = {" + additions)
    text = once(text, "isa = PBXProject;", f"isa = PBXProject;\n\t\t\tpackageReferences = ({PACKAGE},);")
    text = once(text, "isa = PBXNativeTarget;",
                f"isa = PBXNativeTarget;\n\t\t\tpackageProductDependencies = ({PRODUCT},);")
    pos = text.index("files = (", text.index("isa = PBXFrameworksBuildPhase;")) + len("files = (")
    text = text[:pos] + f"\n\t\t\t\t{LINK}," + text[pos:]
    if text.count("OTHER_LDFLAGS = ") != 2:
        raise ValueError("Missing target linker settings")
    return text.replace('OTHER_LDFLAGS = "', 'OTHER_LDFLAGS = "-ObjC ')


def catalog():
    products = []
    for i, (key, paints) in enumerate([("rally", "Hairpin, Pit crew and Club racer"),
                                        ("coast", "Sunset, Sea glass and Sardine")]):
        name = key.title() + " paint pack"
        products.append(dict(displayPrice="2.99", familyShareable=False, internalID=str(710001+i),
                             localizations=[dict(description=paints, displayName=name, locale="en_US")],
                             productID="local.dontdropit." + key, referenceName=name, type="NonConsumable"))
    return dict(identifier="63ECBE09-EB19-4D8A-807D-79E6D144B828", products=products,
                nonRenewingSubscriptions=[], subscriptionGroups=[], settings={"_locale": "en_US",
                "_storefront": "USA", "_failTransactionsEnabled": False}, version={"major": 3, "minor": 0})


def install(root: Path):
    pbx = root / PROJ / "project.pbxproj"
    cpp = root / "DontDropIt/dummy.cpp"
    swift = root / "DontDropIt/dummy.swift"
    info = root / "DontDropIt/DontDropIt-Info.plist"
    scheme = ET.parse(root / SCHEME / "DontDropIt.xcscheme")
    launch = scheme.find("LaunchAction")
    env = ET.SubElement(launch, "EnvironmentVariables")
    ET.SubElement(env, "EnvironmentVariable", key="DDI_LOCAL_STORE", value="1", isEnabled="YES")
    ET.SubElement(launch, "StoreKitConfigurationFileReference", identifier="../../Paint.storekit")
    settings = plistlib.loads(info.read_bytes())
    settings["GADApplicationIdentifier"] = TEST_APP
    settings["GADDelayAppMeasurementInit"] = True
    init = "void godot_apple_embedded_plugins_initialize() {"
    native = once(cpp.read_text(), init, 'extern "C" void ddi_start_test_counter();\n' +
                  init + '\n    ddi_start_test_counter();')
    text = add_package(pbx.read_text())
    # Keep local test coins, photos and sample purchases in a separate app.
    key = "PRODUCT_BUNDLE_IDENTIFIER = io.github.shahroodazerov-stack.dontdropit"
    if text.count(key + ";") != 2:
        raise ValueError("Unexpected test bundle identifier")
    text = text.replace(key + ";", key + ".testshop;")
    settings["CFBundleDisplayName"] = "DDI Test Shop"
    cpp.write_text(native)
    swift.write_text(swift.read_text() + "\n" + (HERE / "Counter.swift").read_text())
    pbx.write_text(text)
    info.write_bytes(plistlib.dumps(settings))
    (root / "Paint.storekit").write_text(json.dumps(catalog(), indent=2) + "\n")
    ET.indent(scheme)
    scheme.write(root / SCHEME / "Test Shop.xcscheme", encoding="utf-8", xml_declaration=True)
    (root / "TEST SHOP.txt").write_text(
        "Test build only. Do not submit this target to the App Store.\n"
        "In Xcode let Swift packages resolve, set your signing team and select Test Shop.\n"
        "Under Run > Options, confirm Paint.storekit before playing.\n"
        "Open Workshop > Paint, page 3. Test Buy and Restore purchases.\n"
        "Replay the cake delivery until Watch ad appears, then try it.\n"
        "Open Test Shop.csv in the app folder in Files before relaunching. Counts reset at launch.\n"
        "Use only Google's test ads. See docs/IPHONE.md for device checks.\n")


def verify(zf):
    info = plistlib.loads(zf.read("DontDropIt/DontDropIt-Info.plist"))
    pbx = zf.read(f"{PROJ}/project.pbxproj").decode()
    test = ET.fromstring(zf.read(f"{SCHEME}/Test Shop.xcscheme"))
    regular = ET.fromstring(zf.read(f"{SCHEME}/DontDropIt.xcscheme"))
    swift = zf.read("DontDropIt/dummy.swift")
    if (info.get("GADApplicationIdentifier") != TEST_APP or not info.get("GADDelayAppMeasurementInit")
            or pbx.count(".dontdropit.testshop;") != 2 or info.get("CFBundleDisplayName") != "DDI Test Shop"
            or b"Test Shop.csv" not in swift
            or SDK not in pbx or "12.14.0" not in pbx
            or [pbx.count(key) for key in (LINK, PRODUCT, PACKAGE)] != [2, 3, 3]
            or b"ca-app-pub-3940256099942544/1712485313" not in swift
            or b"ddi_start_test_counter();" not in zf.read("DontDropIt/dummy.cpp")
            or json.loads(zf.read("Paint.storekit")) != catalog()
            or regular.find(".//EnvironmentVariable[@key='DDI_LOCAL_STORE']") is not None
            or test.find(".//EnvironmentVariable[@key='DDI_LOCAL_STORE'][@value='1']") is None
            or test.find(".//StoreKitConfigurationFileReference[@identifier='../../Paint.storekit']") is None):
        raise ValueError("Incomplete test shop wiring")
