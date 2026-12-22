# Mobile checklist (GDD Section 19)

Checked on the Mac that builds the game, with real touch events. No physical iPhone or iPad was available to the builder.

| # | Item | Result | Evidence |
| --: | :-- | :-- | :-- |
| 1 | Every screen at 2532x1170, 2388x1668 and 1920x1080, nothing clipped or under the notch | Pass (notch and home indicator simulated on the iPhone size) | `iphone_screens.png`, `ipad_screens.png`, `full_hd_screens.png` |
| 2 | Folding with a fingertip, snaps, Undo, Reset, Mirror, no folds from button taps | Pass | All three plans reach 100% by touch: `../blueprints-contact-sheet.png`. A button tap left the fold count unchanged |
| 3 | Joystick and walking onto pads | Pass in the bot run | `../full-run.log` |
| 4 | Steering with one thumb, either side | Pass in Chrome touch emulation and in the bot run | `../full-run.log` |
| 5 | A second finger never breaks folding or steering | Pass: fold count stayed 0 under the second finger and steering held 0.5 | two finger test |
| 6 | Real iOS Safari: audio unlock, app switching, rotation | **Waiting for Marco**. The portrait card was checked at 1170x2532: `portrait_rotate_card.png` | |
| 7 | Frame rate during a coin chain and the fan blast | **Waiting for Marco** on the phone. On the Mac, see `../../records/PERFORMANCE.md` | |
| 8 | Haptics on and off | The setting gates every buzz in code. Feeling it needs the phone: **Waiting for Marco** | `scripts/audio.gd` |
| 9 | Full run on an iPhone, timed | **Waiting for Marco** | |
