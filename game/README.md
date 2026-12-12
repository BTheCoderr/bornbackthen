# Born Back Then: Origins — Before First Light

Mobile-first source revision of the existing procedural Godot 4.3 GL Compatibility cottage. All code and geometry are local. No paid assets, plugins, external services or changes to the separate browser beta. This is an unsigned development project, not an IPA.

## Apply locally

The package includes replacement `game/morning.gd`, `game/project.godot`, `game/README.md` and the original byte-identical `game/morning.tscn`, so it can also run independently. It was prepared against the `main` source tree `439fcb64098d48a17879ddc009f656469f628bcf` (original morning.gd blob `72c23065d9c7ff7b5340efefddaccf69b6616694`). If you have local edits, back them up and compare before copying. No GitHub changes were made.

## Play and test on Mac

Install standard Godot 4.3 or a compatible maintained Godot 4 release from https://godotengine.org/download/macos/ (use matching export templates). Import `game/project.godot` in Project Manager. Press F5. Click on the floor to walk and on the highlighted hearth, breakfast and door in that order. Touch uses the same pointer routing; no camera controls are needed. Tap Play again after stepping outside.

From Terminal, with Godot.app in /Applications and the working directory set to the repo root (or the extracted package root):

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
"$GODOT" --headless --path game --editor --import
"$GODOT" --headless --path game -- --smoke
"$GODOT" --headless --path game -- --touch-smoke
"$GODOT" --path game --resolution 1280x720 -- --capture
```

For a single-command verification run (Python 3 required), use `python3 game/verify_morning.py` from the package root. It imports the project, runs both headless tests, runs a wide-window desktop touch test, and captures fresh PNGs. It rejects missing success markers, engine errors and timeouts and saves logs under `game/captures/qa-*`. Add `--headless-only` to skip graphical checks.

The first smoke preserves the original sequence and expectations. The second sends synthetic InputEventScreenTouch press/release events through Viewport.push_input to check a floor tap, rejected out-of-order breakfast, all three object taps, door movement and restart. It does not prove physical touch, screen safe areas, rendering or iOS performance. The capture command requires a graphical session and saves real rendered frames in `game/captures/01-cold-hearth.png` and `game/captures/02-lit-hearth.png`. Do not use headless mode for capture.

Expected state (not an observed runtime result):

| Stage | Time | Warmth | Hunger |
| --- | --- | --- | --- |
| Start | 06:00 | 22 | 74 |
| Hearth lit | 06:07 | 57 | 74 |
| Breakfast | 06:15 | 57 | 22 |
| Outside | 06:17 | 49 | 22 |

## Run on iPhone (local development only)

1. Install Xcode and its iOS platform components. Open Xcode once; agree to its license and sign in with your Apple ID in Settings > Accounts. A free Personal Team may be used for local signing, subject to Apple's provisioning limits; no distribution is requested.
2. In Godot use Editor > Manage Export Templates, download and install the templates matching your editor version.
3. Open Project > Export > Add > iOS. Use your own ten-character Team ID and a unique bundle identifier (example: `com.bthedream.bornbackthenorigins`). Keep GL Compatibility and landscape. Select Export Project (debug) into an empty folder outside the repository, e.g. `~/Desktop/Origins-iOS/Origins.xcodeproj` (if the exporter requests an IPA name, follow its Xcode-project-only option if available).
4. Open the generated Xcode project. Select the app target > Signing & Capabilities > Automatically manage signing and your team. Connect and trust your iPhone, enable Developer Mode if prompted, select your device in Xcode, then press Run. No archive/upload or App Store submission is needed. If the older templates do not work with your installed Xcode/iOS, use a maintained Godot 4 release and its matching templates, then rerun both tests.
5. Hold landscape. Verify notch/home-indicator clearance, floor taps, no walking through the bed/table/hearth, cold and lit visual states, breakfast, door and restart. Repeat on both landscape orientations only if you change the fixed orientation setting. A physical device is the acceptance target; simulator support varies with Godot template version.

Official guide: https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_ios.html

## Verification at handoff

Source inspection and static navigation/projection checks were possible. The environment had no Godot or Xcode executable and could not download Godot; neither smoke test, screenshots, desktop play, simulator nor physical iPhone play was verified. Camera and lighting values are a first unrendered tuning pass. No export preset with personal signing details is included.

### Interaction animation pass
Walking now swings the arms. On arrival the character faces the object and performs a timed reach, eating gesture (bread moves from table to hand and disappears), or latch gesture before walking outside. Stats advance only after the action finishes. Reset restores the breakfast prop. These are procedural poses, not motion-captured animations. Run the same verification runner; smoke assertions now also check breakfast visibility and reset. Runtime and visual validation remain pending.

### v0.4 — Cottage and clothing detail
Adds procedural shelf pottery, bedding seams, tableware, door hardware, floor grain, glowing coals, tunic trim, cuffs, pouch and facial detail. No new collision obstacles or lights. Visual quality and frame rate require Godot/device testing.

### v0.5 — Living World prototype
Complete the tutorial and tap Live your day to enter repeatable cottage free play. The clock advances one game minute per three real seconds. Warm, Eat, Rest and Chores are instant state transitions (not new animations); chores are a provisional household reward mechanic, not a village economy. Food and coins are counters, not a full inventory. No persistence yet. Run `"$GODOT" --headless --path game -- --life-smoke` for the additional state test. The existing touch test now checks entry into free play before resetting. All Godot runtime tests remain unverified.

## v0.6 — Persistence and trade
In free play, Market opens a trading interface (the cottage remains visible). Buy bread for two pennies or sell a ration for one. Home returns to cottage actions. Save writes a local versioned JSON file; Resume saved life appears at the opening screen. Position resets to the cottage entrance on resume. No offline time accrues. Run `python3 game/verify_morning.py` from the parent folder for all tests. The save smoke test uses a separate temporary slot.

## v0.7 Village
Finish the morning, select Live your day, then Market. Tap the square to walk, tap named villagers to hear a greeting, trade using the existing buttons, and select Home to return. Saves restore the area, not exact coordinates. NPCs move between two positions on alternating in-game hours; they do not yet have full schedules or collision. Buildings are exterior scenery. Run `godot --headless --path game -- --village-smoke` from the parent folder, or `python3 game/verify_morning.py`. Runtime and device verification pending.

## v0.8 — Make a Living
In free play, travel to Market, tap Agnes, Thomas or Alice to select a profession, then tap Work. Each shift advances one hour. Baking pays 3d (05–14), smithing 5d (07–18), farming 4d (06–17). Skills increase wages by 1d per 20 points. Conversation increases trust once per day; completed shifts also increase trust. Work requires adequate needs. These are game-balance values, not historical wage claims. Work is an instantaneous simulation action, not an animated workplace. Existing saves default to zero skills and trust.
Run `python3 game/verify_morning.py` from the extracted root, or `godot --headless --path game -- --work-smoke`. Runtime verification is pending.

## v0.9 Crime and Consequences
Walk near Agnes during market hours to steal bread. Nearby witnesses trigger a fine and trust loss. Outstanding fines block buying and work. Pay or surrender; custody advances time and returns you home. Crime counters persist in backward-compatible saves. Watch is stationary; no chase or prison interior yet. Run `python3 game/verify_morning.py` on Mac. Runtime not verified in authoring environment.

## v0.10 Estate economy
Estate menu: buy cottage for 40d after settling rent and fines; tenants accrue 2d at midnight. Buy one business at the market with skill 40, trust 30, no debts and 60/90/75d. Stock costs 4d per unit, maximum 20; one unit sells each midnight for 7/8/9d. No stock means no revenue. Older saves default to tenant and no business. Prices are gameplay values. Ownership is a simulation ledger, not a new building or physical shop. Rent arrears do not evict players. Run `python3 game/verify_morning.py --headless-only` from repository root.

## v0.11 Family and legacy
Use Estate to court the selected villager, propose, welcome a child, view family or continue as an adult heir. Seven simulation days equal one year of age (prototype pacing). Household members consume one ration daily each; shortages clamp at zero. Succession retains assets and debts, resets skills and household. This is a ledger prototype, not physical family NPCs. Run `python3 game/verify_morning.py --headless-only` from the repository root.

## v0.12 Character creation
Before the tutorial, tap Character to choose a name, background, trait, skin tone, hair color and shape, and tunic color. Apply to update the actor. Laborer preserves the original start; farmer starts with five rations and farming skill 12; merchant starts with 12 pennies; smith starts with smithing skill 12. Hardworking reduces shift energy cost by four; sociable adds two trust per eligible conversation. Identity is saved with the existing save format; older saves default to Rowan. Appearance is procedural and does not include a new rig. Heirs retain the existing appearance and identity in this prototype. Run `python3 verify_morning.py --headless-only` for all smoke checks including identity.
