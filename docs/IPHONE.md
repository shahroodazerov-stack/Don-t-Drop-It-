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

## Test the shop

The game is free. This optional archive uses a separate bundle ID ending in `.testshop` and the display name **DDI Test Shop**. Keep the default export for the regular game. The test archive links the ad SDK even when the ordinary scheme is selected. Keep that archive out of App Store submissions.

```sh
python authoring/package.py --godot "$GODOT" --ref HEAD --out build/shop --build build/shop-export --test-shop Linux iOS
python authoring/package.py --verify --test-shop --out build/shop Linux iOS
```

1. Unzip **Dont-Drop-It-iOS-Xcode.zip** on a Mac and open **DontDropIt.xcodeproj**. Let Swift Package Manager resolve Google Mobile Ads 12.14.0 and its consent dependency. Set a signing team for a device.
2. Choose **Test Shop**. Under **Edit Scheme → Run → Options**, confirm the StoreKit configuration is **Paint.storekit** at the archive root. Under **Arguments**, check that `DDI_LOCAL_STORE=1` is enabled. Run from Xcode. Launching from the Home Screen omits the scheme environment.
3. Open **Workshop → Paint**. The first two pages remain free. Page three offers **Rally** (Hairpin, Pit crew, Club racer) and **Coast** (Sunset, Sea glass, Sardine). The two local non-consumables have US test prices of $2.99 each. The button uses StoreKit’s displayed price. No purchase improves a truck’s handling.
4. Preview a locked design and back out. Then cancel a purchase, try a successful purchase, select **Repaint** and restart from Xcode. Verify all three finishes in the pack. Use **Restore purchases** and the StoreKit transaction manager to test approval, refund and revocation. A pending order must leave the pack locked. Restoring a pack must leave a newer free colour in place.
5. Repeat a regular job without a promotion, district opening, daily bonus or prize. The offer also fits above a single keepsake on story jobs 9 through 55 (IDs 8 through 54). Double awards and the rocket finale stay clear. Confirm that **Again**, **Next job** and **Garage** work without an ad. On another eligible receipt, choose **Watch ad +75 coins**. Check cancellation during loading, consent, offline behaviour, skipping and a completed sample ad. Only the earned callback should add 75 coins. A long video must survive the 20-second loading timeout. Check the 90-second in-session cooldown. Where required, reopen **Ad privacy** from the Paint page.
6. Before relaunching, inspect **Files → On My iPhone → DDI Test Shop → Test Shop.csv**. The file contains counts for this launch. Ad requests, impressions and earned rewards are different events. A pending purchase that later clears can update entitlements without changing the original pending count. The report contains no player identifiers, transaction IDs or purchase receipts. Copy the file before the next test launch if you need to compare sessions.

The consent and sample ad flow needs network access. It requests non-personalised ads only after the player taps the offer. Google’s sample app and rewarded unit never pay revenue. The local catalog has no production products. The adapter keeps a pending reward under Application Support until the game acknowledges the same token after saving.

### Read a test run

Compare `adFirstTaps` with `adOffers` to see how often someone chose the video. Toggling the pay slip or retrying an unavailable video cannot add a second offer to the same delivery. Divide `adOffers` by `deliveries` to see how often the button appeared. A promotion, prize or cooldown can keep it off the receipt. A denominator of zero means there was no opportunity to measure that action.

`adRequested` includes retry attempts that reached the native adapter. Compare those with `adImpression` to spot loading and consent issues. `rallyPreviews` and `coastPreviews` count selections of locked paints, including repeated selections. One tester can make several purchases after resetting the local store. These numbers describe test actions. Measuring retention or sales requires separate evidence.

Before any commercial release, verify the build on hardware, set up real products and consent messaging, review age eligibility, SDK data handling and App Store disclosures, and validate transactions and ad callbacks in the appropriate sandboxes. The archive checks and Linux tests cannot exercise Apple’s payment sheet or Google’s iOS SDK.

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
