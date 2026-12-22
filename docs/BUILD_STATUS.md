# Build status

Updated at each checkpoint. The definition of done is GDD Section 24.

## Step 1: core verb and world (tag `step-1`)

Done:
* Launch settings, packs imported and logged.
* The hero's island, the far island, the void and the sky.
* Biscuit with controller, joystick and camera, and the paper table.
* The fold screen with all sheet shapes, snaps, mirror, undo, reset and live stats.
* The 3D plane built from the folded sheet.
* Reference plane test passing (`tests/test_fold_reference.tscn`).

Already wired beyond step 1 and still to be verified in their own steps: fan launch, flight, coin trails, splash and result card, shop pads, specialists, opening cinematic, title screen.

## Step 2: launch and flight (tag `step-2`)

Done:
* Fan with spin and blast, launch cradle, forgiving glider sim.
* Distance gate table passing, all 16 distances within 5 percent, fan L2 never crosses, Long Wing with fan L3 does (`tests/test_flight_table.tscn`).
* Touch and keyboard steering with bank and soft walls, coin trails in three bands, bird flocks and floating rocks with stumbles.
* Splash, result card, Fly again and Back to the island.

## Step 3: economy (tag `step-3`)

Done:
* Wallet, coin juice on pickup and on spending, every pad row of Section 11, prices from `data/economy.tres`.
* Route test passing: 27 flights, 16.5 minutes, first purchase at 2:01 (`tests/sim_route.tscn`).
* Purchase contact sheet: `evidence/purchase-contact-sheet.png`.

## Step 4: progression and story (tag `step-4`)

Done:
* Fan levels grow on the island (extra ring at L2, gold rim and sparkles at L3), and the launch view steps back with them.
* Paper size and hardness change the plane on the cradle and in flight.
* Specialists, blueprint drawer, ghost, match percentage and 100% stamp with the specialist's face. By touch, all three plans reach 100%: `evidence/blueprints-contact-sheet.png`.
* Opening cinematic and ending, filmed at 2532x1170: `evidence/cinematic-contact-sheet.png`, `evidence/ending-contact-sheet.png`, `evidence/fan-and-paper-levels.png`.

Bugs found and fixed while filming:
* Biscuit walked backwards (a rotated node in the scene offset every facing).
* Every purchase raised a script error after spawning its confetti, so the fan never grew.

## Step 5: polish (tag `step-5`)

Done:
* Concept match for all twelve concepts: `evidence/comparison-final.png`, every pair within 10 points of mean brightness.
* Original music (three seamless loops of 51 to 53 s), wind and 20 effects, synthesised for this game (`AUDIO_LICENSES.md`), with buses, ducking and pitch variation.
* Haptics with a setting to turn them off, F1 presenter panel, F2 viewpoints, F3 clean frames.
* Performance pass: every screen at or under 250 draw calls and 300k triangles (`records/PERFORMANCE.md`).
* Safe areas, the portrait card and the two finger checks (`evidence/mobile/`).
* Web export, 31.7 MB zipped, played with touch input at iPhone size in Chrome.
* A full run from Play to the reunion by a bot that only sends touch events (`evidence/full-run.log`).

## Definition of done (GDD Section 24)

| # | Requirement | State | Evidence |
| --: | :-- | :-- | :-- |
| 1 | Concept comparison for all twelve | Done | `evidence/comparison-final.png` |
| 2 | Reference planes, flight table and route tests | Done | `evidence/tests.log` |
| 3 | Full run on an iPhone, 15 to 25 minutes | **Waiting for Marco** | Bot run on the Mac took 9.2 minutes, the route test 16.5: `evidence/full-run.log` |
| 4 | Pads drain exactly, rows and fan levels show feedback | Done | `evidence/purchase-contact-sheet.png`, `evidence/fan-and-paper-levels.png` |
| 5 | Cinematic and ending, Skip works | Done | `evidence/cinematic-contact-sheet.png`, `evidence/ending-contact-sheet.png` |
| 6 | Mobile checklist | Partly: items 6, 7 and 9 need a real iPhone | `evidence/mobile/CHECKLIST.md` |
| 7 | Main scene shows the whole world, element scenes open | Done | `scenes/` |
| 8 | Clean diagnostics and console | Done | `evidence/full-run.log` |
| 9 | Web export uploaded and playable, tags pushed | Export played locally, tags pushed. **Upload is Marco's** | `BUILD_NOTES.md` |
| 10 | Playtest in words, iPhone play requested | Done in the final report | |

## Could not complete

* The run on a physical iPhone, real iOS Safari (audio unlock, app switching, rotation) and feeling the haptics. These need the device.
* Uploading to itch.io and games.xogot.com.
