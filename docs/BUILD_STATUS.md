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

## Could not complete

Nothing so far. Open items carried forward:
* Draw calls are over budget (see `records/PERFORMANCE.md`).
* The look is brighter than the concepts (see `BUILD_NOTES.md`).
