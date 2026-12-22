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

## Could not complete

Nothing so far. Open items carried forward:
* Draw calls are over budget (see `records/PERFORMANCE.md`).
* The look is brighter than the concepts (see `BUILD_NOTES.md`).
