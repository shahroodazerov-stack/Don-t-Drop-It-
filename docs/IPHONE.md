# Run Don't Drop It! on iPhone

The iOS export produces an unsigned Xcode project for iPhone in either landscape orientation. It targets iOS 15 and later. You can generate and check the project on Linux. Building the app and signing for a device require Xcode on a Mac.

## Generate a project

Install Python 3.10 or newer, Git, the standard Godot 4.8 stable editor and its matching iOS export templates. Run these commands at the repository root. Set `GODOT` to your editor executable.

```sh
GODOT=godot4.8
python authoring/package.py --godot "$GODOT" --ref HEAD iOS
python authoring/package.py --verify iOS
```

The [packager](../authoring/package.py) imports the committed game in a clean directory. It leaves logs in `build/export` and writes `build/dist/Dont-Drop-It-iOS-Xcode.zip` and checksums. For a matching desktop build, use `Linux iOS` in both commands.

The [iPhone helper](../authoring/iphone.py) stages a temporary team value to satisfy Godot's export check and removes it before packaging. The archive check reads the final project, launch artwork, opaque app icons, privacy manifest, embedded game data and arm64 device and simulator frameworks. It cannot check the Xcode build, signing or device performance.

## Launch in Xcode

1. Unzip the archive on a Mac. Open `DontDropIt.xcodeproj`. Keep the adjacent PCK, frameworks, privacy file and resource folders together.
2. Choose the **DontDropIt** scheme and an iPhone simulator. Select **Product → Run**. On first launch, tap **Deliver the cake**.
3. For a device, select the **DontDropIt** target and open **Signing & Capabilities**. Select your development team and a unique bundle identifier you control. The preset uses `io.github.shahroodazerov-stack.dontdropit`. Keep automatic signing enabled and select the connected iPhone.
4. To test a release, build the **Release** configuration on hardware. Before uploading any archive, review the build number, signing, applicable privacy disclosures and store metadata in your own account.

## Test on hardware

Use a compact phone and a phone with a display cutout. Check both landscape directions. Record the device, OS, revision, renderer settings, cold launch time, memory peak and frame times. Run longer tests without the debugger attached.

| Test | What to check |
|---|---|
| First delivery | The splash gives way to the garage. The cake stays visible through the lift. Hold **Go**, steer with the other thumb and slide between arrows. No stuck pedal after lifting either thumb. |
| Interrupt a slide | Background the app, return and resume. Input starts neutral. No time or distance passes while paused. |
| House Specials | Catch a fish, honk at the goose, coast with Maple, hit the hay bales and follow the moving shade. Spill the last piece and retry immediately. |
| Rematch | Finish the cake, inspect **Total pay** and tap **Again**. Look for the striped plane when level with the previous run. Open the camera and check that the plane disappears. Disable **Race your best time** and repeat. |
| Freight | Drive **Glass Sheets**. At speed, check that each steering cue leaves space for the whole truck. On **Haunted Wardrobe**, honk during a shiver and check that the spirit retreats. Hold a pedal through a retry and confirm the new trip starts still. |
| Camera | Pause, photograph a safari subject and save a postcard. Verify the stamp, a single reward, correct orientation and a full-resolution PNG in Files. Return to the same paused position. |
| Cash and equipment | Finish a job, background during handoff and relaunch. Check that the reward appears once. Compare the wallet with the pay slip after a promotion, including the previous rank’s tip multiplier. Equip a keepsake and change trucks. A loan should leave the fitted truck intact. |
| Sustained play | Repeat wet and night drives, visit Riverton, run Rush hour, watch the rocket launch and page through the album. Check heat, audio after interruptions, haptics, memory growth and frame pacing with Instruments. |

## Local storage

The camera renders the game world. It needs no access to the device camera, microphone or Photos library. The preset enables document sharing so **Files → On My iPhone → Don’t Drop It! → postcards** exposes saved PNGs. **This also exposes the other documents in the app folder, including progress files.** Copy the whole folder while the game is closed for a backup. Closing the browser build and reopening the native app starts a separate profile.

The launch images and icon come from [the in-engine branding scene](../authoring/branding.gd). To change them, keep [the preset](../game/export_presets.cfg) and the archive checks in sync.
