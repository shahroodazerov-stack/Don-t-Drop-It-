# Your first delivery

[Download for Windows x64](https://codeload.github.com/Sazeri02/godot-game-3/zip/refs/heads/windows-playtest) · [Watch 55 seconds of gameplay](https://raw.githubusercontent.com/Sazeri02/godot-game-3/main/docs/play/Dont-Drop-It-Gameplay.mp4) · [Build from source](DEVELOPMENT.md)

![The Bluebell waits under the work lights at the garage](play/title.jpg)

## Start the game

**Windows** — Save the ZIP and choose **Extract All**. Open the extracted folder. Double-click **Assemble.cmd** once and wait for **Ready**. Open **DontDropIt.exe**. Keep **DontDropIt.pck** beside it. The command file only joins local pieces so the build can travel as a single GitHub download. The game is an unsigned playtest. See the [Windows branch](https://github.com/Sazeri02/godot-game-3/tree/windows-playtest) for checksums and instructions.

**Godot** — Import [game/project.godot](../game/project.godot) in the standard Godot 4.8 editor, allow the initial import to finish and press F5. This works without Blender.

Choose **Open garage** and **Hit the road**. On a new profile this loads *Something blue*. Bring the wedding cake to the orchard before the guests sit down.

![The job board with the first eight deliveries](play/board.jpg)

## Drive the Bluebell

| Action | Keyboard | Controller |
|---|---|---|
| Accelerate | W or ↑ | Right trigger |
| Brake and reverse | S or ↓ | Left trigger |
| Steer | A / D or ← / → | Left stick |
| Brace the load | Space | A |
| Handbrake | Shift | B |
| Horn | H | X |
| Look behind | Hold B | Hold left bumper |
| Cycle camera | C | Y |
| Recover | R | D-pad down |
| Photo mode | P | D-pad up |
| Pause | Esc | Start |
| Choose a menu item | Enter or click | A |
| Go back | Esc | B |
| Change pages | Page Up / Page Down | Bumpers |

The truck follows a road from pickup to handoff. You control speed, braking, steering and cargo balance. Ease off before the bend. The little gold mark on the dial suggests a pace for the road ahead. A high load keeps moving when you steer back. Tap **brace** as the needle leaves the green, then release to let the strap recharge.

![Driving the cake over the orchard approach](play/cake.jpg)

Stop at closed crossings. Pass animals slowly. Turn the horn into an extra tip by greeting a roadside crew when the prompt appears. Try a short burst of the handbrake on a tight bend once you know how far your load swings.

**Training** helps with steering and slows for corners. **Classic** helps follow the road. **Manual** leaves cornering to you. Find these in Settings → Driving. After a spill you can choose Training for just that delivery. A normal recovery costs six seconds. An equipped recovery tool may cover the cost.

## House Specials

*Something blue* and the five jobs on the eighth page of the board each have one rule of their own. Three things ride on the truck. Every one that arrives is a star. Losing one never stops the run, losing the last one does. Then let go of the gas and press it again, or tap anywhere, and you are straight back at the start. The flag shows your best distance. The tip is the score to beat.

| Job | The rule |
|---|---|
| Something blue | Steer toward the side the cake leans |
| Flying fish | The fish jump. Drive under the ring to catch them |
| Bear with me | The engine wakes Maple. Let go and coast |
| Wild goose chase | Stay ahead of Mother Goose and honk to scare her |
| Piano forte, brakes no | No brakes. Hit the hay to slow down |
| Melting point | Keep the ice swan in the shade of the cloud |

## What earns stars

These rules cover every other delivery.


- Get the load to its destination.
- Finish at 84% condition or better without a penalized recovery.
- Meet the collection goal and beat the listed time. The magnet needs tools in place of stamps.

The two bonus stars are independent. Top scores, time comparisons, purchases, settings and keepsakes save locally. Finish four jobs in a district to open the next. The seventh district ends with a delivery to the launch pad.

![The two toppers, their full-size counterparts and the three-star receipt](play/wedding.jpg)

## Change what you carry

**Job board** has 56 story deliveries across seven districts. Pick **Freight board** for all 187 repeatable orders from the start. Search by name or four-digit model number, try a category or use **Surprise me**.

| | |
|---|---|
| ![Maple on a forest road](play/bear.jpg) | ![Aquarium in a harbour town](play/docks.jpg) |
| **Maple the Bear** wakes up to jolts and horns. Coast across the planks. | **The aquarium** sloshes back after a turn. Give the water a moment to settle. |
| ![A horseshoe magnet pulling tools around the truck](play/magnet.jpg) | ![The spring drawer with a truck on the workshop floor](play/lift.jpg) |
| **The magnet** pulls loose tools towards you. Keep well clear of heavy metal. | **The workshop** lets you preview a part first. Buy an upgrade once, then refit it for free. |

Fresh food, live animals, rolling cargo, tall stacks, fragile goods, overheated cargo and haunted objects have different risks. Read the ticket before setting off. If a job needs special equipment the garage lends a suitable rig. The loan leaves your saved build intact.

## Back at the garage

![Looking towards the open door of the garage](play/garage.jpg)

Select the truck or open **Vehicle shed** to change vehicles. The Workshop Special has a choice of beds and engines. The Bluebell can tow trailers. The workshop shows available parts for your current truck. You can try out springs, restraints and other tools, see which ones affect speed, grip or balance, then choose a paint colour. Visit the trophy shelf to display a keepsake.

Open the model gallery to browse all **1,500** pieces, rotate them, try moving parts and take pictures. The album keeps photos from the gallery and the road. In photo mode, drag to orbit and use the wheel to zoom. The shutter hides the interface for the saved frame.

| | |
|---|---|
| ![A shark seen through the in-game camera](play/surprise.jpg) | ![The local photo album](play/album.jpg) |
| **Photo safari** has 18 subjects. Follow a clue to the indicated job, find the animal and photograph it through the camera. | **Postcard album** keeps your photos together. Star a favourite, revisit the subject or open the folder for the full PNG. |

Use the settings gear for remappable keys, on-screen pedals, graphics detail, units, captions, screen shake and volume. The game saves to Godot's `user://` directory. On Windows it is normally `%APPDATA%\Godot\app_userdata\Don't Drop It!\`. Close the game before copying this folder to back up your progress.
