---
title: "Foldable Flight: Build GDD"
subtitle: "Letta Corporation entry for Xogot Jam 5 (theme: Foldable), submitted outside the competition. Built in Xogot for Mac through Xogot's `xo` command line and its `xogot` skill. Mobile first: iPhone and iPad."
---

# Foldable Flight

A tiny plush rabbit is stuck on his grassy island; the one he loves waits on the other side of a deep, cloudy void. Fold a sheet of paper into any plane you want, climb on top, and let a giant fan blast you over the edge. How you folded decides how you fly, steer with one finger to grab coins in the air, and spend them on Roblox style floor pads: a stronger fan, bigger and harder paper, and blueprints from three aerodynamics specialists. Every flight goes a little farther, until one day you make it across.

| Item | Value |
| :-- | :-- |
| Jam | Xogot Jam 5, theme **Foldable** ("a theme about changing shape"). Submission window closes 2027-01-04 07:59:59 UTC (2027-01-04 04:59 ART). Submitted outside the competition (Letta works with Xogot). |
| Engine | Xogot for Mac, Godot 4.8 as shipped by Xogot. **Compatibility renderer** (the Web export to itch.io requires it, and it runs on every iPhone and iPad). Never change the project's version stamp in another Godot build. |
| Builder | The model named in Marco's kickoff line, driving Xogot for Mac with `xo` and the `xogot` skill, plus the local `skills/game-dev/` copy. One autonomous run. |
| Platform | **Mobile first: iPhone and iPad, LANDSCAPE.** Also plays in a desktop browser (itch.io, games.xogot.com) with mouse and keyboard. |
| Input | Touch first (virtual joystick, drag to fold, drag to steer, big buttons). Mouse and keyboard as a mirror of the same actions. |
| Session | 15 to 25 minutes from Play to the reunion for a first time player (Section 9 tunes it). The F1 panel jumps to any stage in seconds for the video. |
| Single player | Yes. No multiplayer, no online features, no accounts. |
| Assets | CC0 packs only (Quaternius Plush Rabbits, Gobkit Character Pack Vol.20, Quaternius Ultimate Stylized Nature, KayKit Platformer), plus two models of our own (the fan, the coin). **No Kenney, no Meshy, ever.** Section 15. |

![Concept 1: key art. The hero rides his paper plane over the void, the fan blows from his island, the sweetheart waves from her forest.](concept/01-key-art.png)

## Quick gameplay: read this first (mandatory, details in `skills/game-dev/references/quick-gameplay/quick-gameplay.md`)

**Few mechanics. One island, one void, one ending. Everything polished.**
The video shows 60 to 90 seconds of gameplay, so the fold, the launch and the flight must look great on the first try. The game is small on purpose and the whole of it is built in this run.

1. **Signature mechanic:** free paper folding. Drag a corner or an edge of the sheet with one finger, the flap lifts and folds over in 3D along a glowing crease, and three stat bars (Glide, Stability, Speed) react live. It must be on screen within 10 s after the opening cinematic ends: the paper table is the first objective.
2. **Supporting mechanics (two):** (a) the launch and the flight: the fan blasts the plane off the cliff and the player steers left and right with one finger to collect coins; (b) Roblox style floor pads: stand on a pad, its bar fills, the upgrade pops into the world.
3. **Stages (one map, three visually distinct moments), all built now:**

   | # | Setting / look | What it shows on camera | Target time |
   | :-- | :-- | :-- | :-- |
   | 1 | Opening cinematic: hero close-up in front of trees, the void, the sweetheart's forest, the island reveal (Concepts 2 to 5) | The story in 30 to 45 s with cute speech bubbles | 30 to 45 s |
   | 2 | The hero's island: flat pastel meadow, the fan at the cliff, the paper table, the specialists, the pad rows (Concepts 5, 6, 9, 10, 11) | Folding, buying on pads, hiring specialists, upgrading the fan | the hub, revisited every run |
   | 3 | The void: pastel clouds far below, coin trails in three value bands, birds and floating rocks, the far island growing on the horizon (Concepts 7, 8) | Launch, finger steering, coins, the distance bar creeping toward the heart | 10 to 35 s per flight |
   | 4 | The sweetheart's forest at golden sunset (Concept 12) | The landing and the reunion, the end card | 20 to 30 s |

4. **Not built:** multiplayer, online leaderboards, accounts, saving progress to disk, cosmetics or plane decoration, weather, wind zones that change per run, more islands, a map screen, voice acting, gamepad support, in app purchases or ads.
5. **Cut order: none.** This document is sized to be built complete in one run. Never trade polish for speed. If something proves genuinely impossible in Xogot, keep going with everything else and list it under `Could not complete` with the reason and what you tried.
6. **Build order rule:** a checkpoint is not closed until everything before it passes the perceptual gate (juice, render, themed UI, zero placeholders).

**Acceptance.**

* From the end of the cinematic, the player is folding paper in under 10 s.
* A first time player reaches the reunion in 15 to 25 minutes without the debug panel; with F1 the whole progression can be shown in under 2 minutes.
* Every stage reads as distinct in a thumbnail size frame.
* No more than 3 mechanics exist.

## Build directive: read first

1. This document is the build contract. Where it states a number, use it. Where it leaves a detail open, pick the simplest option that keeps the game beautiful and readable, write the decision in `docs/BUILD_NOTES.md`, and move on.
2. **The whole game is built in this one run**, following the five checkpoints of Section 20 without stopping between them. There is no first pass scope and no planned later iteration: every concept image in `docs/concept/` has its screen, moment or camera in the build you hand over.
3. **The fold is the heart of the game and gets the most care.** It must feel tactile, forgiving and readable on a phone: the flap animates over in 3D, crease lines stay visible, the bars move, and any shape flies at least a little.
4. **Nobody wins on the first try, and nobody feels cheated.** A perfect plane on the starting fan still falls into the void (Section 8). Every run pays coins, and every purchase visibly flies farther.
5. **Mobile first is a judging criterion of the jam.** Every screen is designed and verified at iPhone landscape and iPad landscape before desktop (Section 17).
6. The game is filmed. It must look finished from the first frame: no default Godot UI, no default font, no placeholders, no debug overlays left on, no grey boxes, no primitive stand ins.
7. **Every game element has its own saved scene** (Rule 1c of the skill), authored through Xogot's editor tools via `xo`, and `scenes/main.tscn` shows the whole world in the editor before Play: both islands, the void dressing, the fan, the table, the specialists, every pad, the coin trail layout.
8. Cozy and cute: no death, no game over screen. Falling into the clouds is a soft "splash", a short laugh, and you are back on the island with your coins.
9. **Build the whole game end to end without stopping and without asking whether to continue.** Verifying is something you do, not something you ask. The only valid stop is a genuine external blocker (Xogot or `xo` cannot be reached after you retried). Give one report at the end.
10. Use only Xogot's own tools: `xo` and the `xogot` skill. Do not install or connect any other editor bridge or MCP.

## 0. Project structure and tools

| Piece | What |
| :-- | :-- |
| Repo | **Public from the first commit** (`skills/game-dev/references/xogot-project-repo/`): MIT `LICENSE` in the name of Letta Corporation with the note that `assets/` carries assets under their own licenses, `THIRD_PARTY_NOTICES.md`, `README.md`, `docs/GDD.md` (this document). The `setup-finished` tag sits on the commit with the empty project, docs, concepts and imported packs. `skills/` follows the installer's decision for a public repo (local and ignored). |
| Main scene | `res://scenes/main.tscn`: title, cinematic, the world and every screen. |
| Folders | `assets/packs/<pack>/`, `assets/own/fan/`, `assets/own/coin/`, `assets/fonts/`, `assets/audio/`, `scenes/` (world, actors, props, pads, fold, flight, ui, fx), `scripts/` mirroring it, `data/` (economy, blueprints, dialogue), `tests/`, `docs/`. |
| Autoloads | `Game` (run state, wallet, owned upgrades, signals) and `Audio` (buses, pools, mute). Nothing else. |
| Concepts | `docs/concept/01-key-art.png` to `docs/concept/12-ending-reunion.png` (Section 16). |
| Skill references to read | `quick-gameplay`, `concept-match`, `launch-settings`, `mobile-ui-touch`, `tycoon-juice` (unlock pads), `roblox-style-games` (checkpoints), `third-person-camera`, `player-controller`, `menu-camera-cuts`, `screen-fade-transition`, `playtest-qa-gates`, `xogot-xo`, `xogot-project-repo`, `asset-restore`. This GDD wins where they differ. |

## 1. Concept match protocol (mandatory, the first and the last visual test)

The concept images are not mood boards. Each one has a camera in the game (`ConceptCam_*` nodes in the saved scenes, Tab snaps through them in development builds only) and the build reproduces its camera angle, framing, palette, light and prop placement.

| Concept | Camera node | What must match |
| :-- | :-- | :-- |
| 01 Key art | `ConceptCam_KeyArt` (also the title screen camera) | Plane mid void, fan on the left island blowing, sweetheart waving on the right, coin arc |
| 02 Cinematic 1 | `CineShot_1` | Hero close-up, ONLY trees, bushes and flowers behind him |
| 03 Cinematic 2 | `CineShot_2` | Over the shoulder across the void, tiny sweetheart on the far island |
| 04 Cinematic 3 | `CineShot_4` | Sweetheart close-up in her forest |
| 05 Island reveal | `CineShot_6` | High angle of the island: fan at the cliff, table, specialists in a row, pad rows |
| 06 Folding UI | the fold screen | Layout of shape buttons left, sheet center, bars right, launch button bottom right |
| 07 Launch | `LaunchCam` | Fan diagonal below and behind, rabbit on the plane, wind lines |
| 08 Flight | `FlightCam` | Chase view behind the plane, coin trail ahead, far island on the horizon, HUD |
| 09 Shop pads | `ConceptCam_PaperPads` | Pad row with prices and upgrade icons, hero on a filling pad |
| 10 Specialists | `ConceptCam_Specialists` | Three workers in a row with blueprint holograms and their pads |
| 11 Fan pads | `ConceptCam_FanPads` | Three pads beside the fan |
| 12 Reunion | `CineShot_End` | Hug in the forest, hearts, crumpled plane |

1. **The hero's island is authored by hand** to reproduce Concept 05 (positions of fan, table, specialists and pad rows read off the image). The far island is authored to reproduce Concepts 03, 04 and 12.
2. **After every visual milestone**, take a screenshot from each relevant camera at 2532 by 1170 (iPhone landscape), compose concept left and capture right with `skills/game-dev/references/concept-match/compose_comparison.py`, save it numbered in `docs/evidence/comparison-NN.png`, never overwrite. Fix the biggest mismatch first in the skill's fixed order. Expect five to ten rounds.
3. **Light by value, measured on the concepts:** read the sky gradient, grass color, cloud color, sun direction and mean luminance off concepts 01, 05 and 08 with a color picker and write them in `docs/BUILD_NOTES.md` before tuning. The look is bright and pastel: a frame darker than the concept by more than 10 points of mean luminance (0 to 255) is a blocking bug, fixed with exposure, ambient and sun before materials.
4. **Known differences between the concepts and this spec (the spec wins):** the prices painted on the pads of Concepts 09, 10 and 11 are placeholders, the real prices come from Section 9.2; Concept 09 shows an "x1" pad, which is not built (x1 is the starting paper), so that row holds x1.25, x1.5, x2 and the hardness pad; some concepts show Biscuit without his aviator cap or Skye with a darker helmet, the cast table of Section 3 wins; the coins in the concepts carry a star, ours carry the folded plane emblem (Section 17).
5. Final: `docs/evidence/comparison-final.png` (a grid of all twelve pairs) is item 1 of the definition of done.

## 2. Pillars

1. **Your fold, your flight.** Total freedom on the sheet, and the plane in the air is visibly the shape you made.
2. **Always flies, never wins by luck.** Any shape glides somewhat; distance is gated by the fan, so progress is earned.
3. **Numbers that climb.** Coins rain, pads fill, the fan grows, the distance bar creeps toward the heart: the Roblox satisfaction loop.
4. **Cute and tender.** Plush rabbits, pastel world, short sweet lines, a happy reunion. No danger, only distance.
5. **Made for the thumb.** Every action is one drag or one tap on an iPhone in landscape.

## 3. Cast

| Character | Model | Look | Role |
| :-- | :-- | :-- | :-- |
| **Biscuit** (hero) | Quaternius Plush Rabbit, blond hair variant | White plush, golden blond tousled hair, dark green jacket; reads clearly as a boy: add a small navy aviator cap with goggles on his head (own simple attached mesh, or the closest pack hat; log the choice) | Player character |
| **Mochi** (sweetheart) | Quaternius Plush Rabbit, pigtails variant | Mint pigtails; reads clearly as a girl: recolor the jacket to lavender and attach a big pink bow | Waits on the far island |
| **Rivet**, specialist level 1 | Gobkit Vol.20, yellow hard hat worker | Yellow helmet, lime vest | Sells the Dart blueprint |
| **Ruler**, specialist level 2 | Gobkit Vol.20, orange helmet with yellow shirt | Orange helmet, yellow shirt | Sells the Glider blueprint |
| **Skye**, specialist level 3 | Gobkit Vol.20, light blue helmet with blue shirt | Light blue helmet, blue shirt | Sells the Long Wing blueprint |

Rules: the Gobkit painter is not used. Check on import whether the five Plush Rabbit variants differ by material or by texture atlas and recolor accordingly; log it. Rabbits and Gobkit workers must read as one world: same toon light response, matched saturation, and worker scale about 1.3 times the rabbit height so they read as grown ups. Every character uses its pack animations (idle, walk, run, wave, cheer where available) with blends of 0.75 s (skill rule); never a T pose on camera.

## 4. Opening cinematic (30 to 45 s, skippable)

Plays after the title on first Play. A big **Skip** button (top right, 120 px tall touch target) skips to shot 7. Speech bubbles are rounded white cards with a soft drop shadow, the speaker's name in a small colored tab, text at least 44 px on the 1080 canvas, typed on at 40 characters per second with a soft pop per word; tap anywhere to finish the line, tap again to continue. Every camera move is a tween with ease in out; no cuts except where noted. Letterbox bars slide in (8 percent of the height) for the cinematic and slide out at shot 7.

| Shot | Camera | Action | Line |
| :-- | :-- | :-- | :-- |
| 1 (Concept 02) | `CineShot_1`: eye level, 2.2 m from Biscuit, 35 mm feel, shallow depth of field. Slow push in of 0.4 m over 5 s | Biscuit stands in a corner of his island with his back to a dense group of round trees; ONLY trees, bushes and flowers are visible behind him. Ears droop, he sighs (squash) | **Biscuit:** "Oh no... my sweet Mochi is on the other side of the void." |
| 2 (Concept 03) | Orbit 180 degrees around Biscuit in 2.5 s, ending over his shoulder looking out | The void opens up: clouds far below, the far island tiny on the horizon, Mochi a small figure at its edge | none (wind swell in the music) |
| 3 | Fly over the void: rise 25 m and pitch down 30 degrees to show the depth, travel toward the far island over 5 s, pitching up to level as it arrives | Clouds drift, birds cross, the depth reads | none |
| 4 (Concept 04) | `CineShot_4`: drop down to Mochi's eye level, 2 m away, in her calm forest | Mochi clasps her hands at her cheek, blushes, small hearts float | **Mochi:** "Biscuit! I miss you, my cutie patootie!" then **Mochi:** "Come over here soon? I saved you the best carrot." |
| 5 | Fast orbit back over the void to Biscuit, 1.2 s, ease out | Biscuit stands up straight, ears up, determined | **Biscuit:** "Yes, my love. I'll find a way!" |
| 6 (Concept 05) | `CineShot_6`: rise to a high angle above his island (pitch about 50 degrees down), slow orbit of 20 degrees | The reveal: the fan at the cliff, the paper table, the three specialists, the pad rows. Each element pops a soft highlight ring as the camera passes | **Biscuit:** "I have a few things on this island to get back to you." then **Biscuit:** "Let me see what I can come up with." |
| 7 | Glide down to the gameplay camera behind Biscuit (1.0 s), letterbox out, HUD fades in | Control starts; a bouncing objective arrow points at the paper table | none |

**Acceptance:** the cinematic runs 30 to 45 s without skipping; Skip works from any shot; in shot 1 no fan, table, pad or specialist is visible in frame (verified by screenshot); every line fits its bubble on iPhone landscape without clipping.

## 5. Core loop

1. **Walk** the island with the virtual joystick (left thumb). The objective arrow always points at the next useful thing.
2. **Fold** at the paper table: step on the table's mat pad, the fold screen opens (Section 6).
3. **Launch:** tap the plane button. The camera returns to the island, Biscuit hops onto the finished plane, which sits on the launch cradle in front of the fan. Tap the big **FAN** button. The fan spins up (0.6 s) and the plane blasts off (Section 8).
4. **Fly:** drag one finger left and right to steer, collect coins, dodge birds and floating rocks (Section 10).
5. **Splash:** the plane sinks into the cloud sea. A result card: distance, best distance, coins this flight. Tap **Back to the island** (or **Fly again**, which reuses the same plane and goes straight to step 3).
6. **Spend:** walk onto pads to buy fan levels, paper sizes, paper hardness and blueprints (Section 11).
7. Repeat until the fan and the plane carry you across (Section 13).

Run rhythm target: first run about 90 s (first fold), later runs 35 to 50 s each thanks to **Fly again**.

## 6. The folding system (signature mechanic)

### 6.1 What the player does

* The fold screen shows the sheet from above on a pastel cutting mat (Concept 06), lit softly, in 3D.
* **Fold:** touch near any point of the sheet's current outline and drag inward. A dashed crease line appears, perpendicular bisector of the drag (the classic "bring this point to here" fold): the part of the paper on the touched side of the line previews lifted and semi transparent over the rest. Release to commit: the flap rotates 180 degrees around the crease in 3D (0.35 s, ease out back), lands with a paper slap sound, a tiny dust of paper fibers and a 4 percent squash of the whole sheet.
* **Forgiving snaps:** the crease snaps to angles in steps of 7.5 degrees, and to the sheet's center axis, existing vertices and edge midpoints when within 4 percent of the sheet width. A snapped crease glows mint and plays a soft tick.
* **Limits:** at most 10 folds. A fold whose flap is smaller than 2 percent of the sheet area is rejected with a red shake (never a dead touch). Folding stacks layers freely; the plane gets visibly thicker where layers pile up.
* **Undo** (one step, unlimited) and **Reset** (new sheet) buttons. **Mirror mode** toggle (on by default): every fold that does not cross the center axis is mirrored to the other half automatically, so a beginner gets symmetric planes; off for full freedom.
* **Done:** tap the plane button. The sheet crease along the center axis animates into a 3D plane (Section 6.4) and the camera shows it from three quarters for 1 s.

### 6.2 Sheet shapes

Chosen with the big buttons on the left (Concept 06): **Square**, **Rectangle** (ratio 1 to 1.414, like an A4), **Circle** (32 sided), **Hexagon**, **Polygon** (a stepper picks 3 to 12 sides). Every shape has the **same area** at paper size 1 (so no shape is a free upgrade); the nose direction is always "up" on the screen, and the center axis is the vertical line through the shape's centroid. Changing the shape resets the sheet with a quick paper swap animation.

### 6.3 Data model (behavior, not code)

* The sheet is a **flat polygon** in sheet space (2D, units where the sheet area at size 1 equals 1).
* The folded state is a **list of facets**: each facet is a convex polygon in sheet space with a layer index and a 2D transform (a composition of reflections) that maps it from its original place to its current place.
* **A fold** is a line (point plus direction) in current space and the side being moved. Applying it splits every facet crossed by the line, reflects the facets on the moving side across the line, and puts them on top (new layer indices above the current maximum, in reverse order so the stacking is physically plausible).
* The **silhouette** is the union of all facets in current space. The **thickness map** is the layer count per point.
* The **fold history** (the list of lines and sides, plus the sheet shape and size) fully defines a plane, so Undo is a replay, blueprints are fold histories, and **Fly again** reuses it.
* Crease lines are kept as segments in sheet space and drawn on the paper texture so the plane shows its folds in flight.

### 6.4 From folded sheet to 3D plane

* The 3D plane is the silhouette in current space, with the nose at the top of the screen. The center axis becomes the keel: the two halves are bent down along it to a dihedral of 8 degrees (more if the shape is narrow), with a small keel strip under the axis where the layers pile up.
* Thickness: 0.004 m per layer at paper size 1, scaled with size, so a nose with six layers looks chunky.
* Material: off white paper with a subtle fiber texture, crease lines in soft grey, a slight rim light so it pops against the clouds.
* Biscuit sits on top of the plane over its center of mass, holding the front edge.

### 6.5 Shape to flight parameters (forgiving physics)

Computed from the folded state when the player taps Done, and live while folding (the bars move after each fold):

| Measure | How | Feeds |
| :-- | :-- | :-- |
| Wing area A | Silhouette area divided by the sheet area | Glide |
| Span b | Silhouette width across the axis | Glide, Stability |
| Aspect ratio | b squared over A | Glide (higher is better, capped) |
| Nose weight | Distance from the layer weighted centroid (mass) to the silhouette centroid (pressure), along the axis, as a fraction of length. Mass ahead of pressure is stable | Stability |
| Symmetry | Overlap of the silhouette with its mirror across the axis (0 to 1) | Stability; an asymmetric plane drifts to one side |
| Nose sharpness | Width of the silhouette in its first 15 percent of length, relative to span | Speed |
| Mass | Total layers times area | Speed (more), Glide (less) |

Three stats from 0 to 100 (each with a **floor of 20**, so no plane is useless): **Glide**, **Stability**, **Speed**. The **plane efficiency** that gates distance is:

`efficiency = 0.35 + 0.65 * Q`, where `Q = (0.45 * Glide + 0.35 * Stability + 0.20 * Speed) / 100`.

So the worst possible fold still has an efficiency of 0.35 and flies a short, wobbly flight; a perfect plane reaches about 0.97. Reference planes to calibrate (the builder writes measured values in `BUILD_NOTES.md` and the blueprints of Section 12 must land on them within 0.03):

| Reference | Sheet | Expected stats (G / S / Sp) | Efficiency |
| :-- | :-- | :-- | :-- |
| Unfolded flat sheet | Square | 30 / 20 / 20 | about 0.53 |
| Crumpled mess (random 6 folds) | any | 20 to 35 each | 0.45 to 0.55 |
| Dart (Rivet's blueprint) | Rectangle | 45 / 70 / 85 | about 0.73 |
| Glider (Ruler's blueprint) | Square | 80 / 75 / 55 | about 0.87 |
| Long Wing (Skye's blueprint) | Rectangle | 95 / 92 / 78 | about 0.97 |

A clever freestyle fold may match or beat a blueprint: that is allowed and celebrated ("New best plane!" sticker).

**In flight:** low Stability adds a visible wobble (roll oscillation up to 12 degrees) and pitch bobbing; asymmetry adds a constant drift the player can counter with the finger; high Speed shortens the flight time; Glide stretches it. The plane NEVER spins out or crashes on its own: the sim clamps roll and pitch.

**Acceptance:** each reference plane, built by its fold history in a test scene, returns its expected efficiency within 0.03 (`tests/test_fold_reference.tscn`, run with `xo game eval --file`); a random fold sequence of 10 folds never produces an invalid mesh or an efficiency below 0.35; the flap animation never shows z fighting between layers (offset per layer); the bars animate (0.3 s tween) after every fold.

## 7. The fan

* **Our own model** (`assets/own/fan/fan.glb`, already in the repo): only the round mint wire cage, peach blades and a coral hub, no pole and no base. It stands at the cliff edge, mounted into a grassy mound, tilted 30 degrees up toward the void, behind and below the launch cradle (Concept 07).
* The blades are a separate node that spins: idle 0.2 turns per second; on launch it spins up to full speed in 0.6 s, with a motion blur disc fading in, wind line particles, leaves and petals blasting toward the void, and grass bending (shader) in a cone.
* **Fan levels** grow the fan visibly: L0 1.0 scale, L1 1.2 with a brighter cage, L2 1.45 with a second ring, L3 1.75 with a golden rim and sparkles. The upgrade plays a pop, dust ring and a camera focus beat.
* **The FAN button** is the biggest button in the HUD when the plane is loaded (160 px, coral, a fan icon that spins while pressed).

## 8. Launch and the distance gate

* The plane is launched with an impulse along the fan's axis. The flight sim is a forgiving glider: forward speed decays from the launch speed to a cruise speed, the descent rate is the forward speed divided by a glide ratio that comes from the plane's efficiency, and the flight ends when the plane sinks below the cloud line, 40 m under the island.
* **Void width: 240 m** from the hero's cliff to Mochi's landing meadow.
* **Distance gate (the core balance, tune the sim until these hold within 5 percent, measured by `tests/test_flight_table.tscn`):**

`distance = FanRange[level] * efficiency * (1 + paper size bonus + hardness bonus)`

| Fan level | FanRange | Bad plane (0.45) | Dart (0.73) | Glider (0.87) | Long Wing (0.97) |
| :-- | --: | --: | --: | --: | --: |
| L0 (start) | 90 m | 41 m | 66 m | 78 m | 87 m |
| L1 | 140 m | 63 m | 102 m | 122 m | 136 m |
| L2 | 200 m | 90 m | 146 m | 174 m | 194 m |
| L3 | 250 m | 113 m | 183 m | 218 m | 243 m |

* Crossing needs **fan L3 plus a plane of efficiency about 0.92 or better after bonuses**: the Long Wing alone just makes it, the Glider makes it with size x2 and hardness L2, a great freestyle plane makes it with some upgrades. With fan L2 nobody crosses, whatever the plane (max about 220 m). This is the "nobody wins first try" rule.
* **Landing:** a flight that reaches 240 m glides onto Mochi's meadow automatically (the steering hands off), triggering the ending (Section 13).

**Acceptance:** the table above, measured by the flight test for all 20 cells, within 5 percent; a flight with fan L2 and every upgrade maxed never reaches 240 m; a Long Wing with fan L3 and no other upgrade crosses.

## 9. Economy and tuning

### 9.1 Coins

* Coins float along weaving trails over the void, one coin every 4 m of trail, in three value bands so distance pays more:

| Band | Distance | Coin | Value |
| :-- | :-- | :-- | --: |
| A | 0 to 80 m | Copper coin | 1 |
| B | 80 to 160 m | Silver coin | 3 |
| C | 160 to 240 m | Gold coin with a heart emblem | 5 |

* Distance bonus at the splash: +1 coin per 10 m flown, tallied on the result card.
* Expected income per flight, with about 60 percent of trail coins collected: reaching 60 m about 15, 100 m about 31, 150 m about 58, 200 m about 98.
* Trails are authored in the saved world (instanced coin scenes along `Path3D` curves), weaving within the steering range so a player who steers well collects most of them. Collected coins respawn for the next flight.

### 9.2 Prices (proposals; tune with the measured route below)

| Pad | Level | Price | Effect |
| :-- | :-- | --: | :-- |
| Fan | L1 | 60 | FanRange 140 m |
| Fan | L2 | 200 | FanRange 200 m |
| Fan | L3 | 520 | FanRange 250 m |
| Paper size | x1.25 | 40 | +3 % distance, coin pickup radius 1.2 m |
| Paper size | x1.5 | 110 | +6 %, radius 1.4 m |
| Paper size | x2 | 260 | +10 %, radius 1.7 m (the plane is visibly bigger) |
| Paper hardness | Card (L1) | 90 | +2 %, Stability +10, half the wobble |
| Paper hardness | Cardboard (L2) | 240 | +5 %, Stability +20, no wobble, a matte brown look |
| Specialist | Rivet, Dart blueprint | 35 | Blueprint ghost (Section 12) |
| Specialist | Ruler, Glider blueprint | 150 | Blueprint ghost |
| Specialist | Skye, Long Wing blueprint | 380 | Blueprint ghost |

Paper size x1 at the start has a pickup radius of 1.0 m. Pads unlock in order within each row (the next pad of a row appears with a pop after the previous one is bought); all first pads are visible from the start. Total to buy everything: 2,085 coins.

### 9.3 Target route

A first time player who buys sensibly crosses after **22 to 30 flights in 15 to 25 minutes**. The builder verifies with `tests/sim_route.tscn`: a scripted player that folds the best blueprint it owns, collects 60 percent of trail coins, and buys the cheapest pad that raises expected distance, logging flights, coins and time in `docs/BUILD_NOTES.md`. If the route falls outside 22 to 30 flights, tune prices first, then coin spacing, never FanRange (the gate table is fixed).

### 9.4 Starting state

0 coins, fan L0, paper size x1, standard paper, no blueprints. The first flight with any plane earns enough (10 to 20) to buy Rivet's blueprint (35) by the second or third flight: the first purchase lands within about 2 minutes of Play.

## 10. Flight, steering and coins

* **Camera:** chase camera behind and 2 m above the plane, rigid position follow, smoothing only on rotation and FOV (`third-person-camera` reference). FOV widens from 60 to 72 degrees at launch speed and settles back.
* **Steering:** drag one finger anywhere on the lower 70 percent of the screen; horizontal finger offset from the touch point maps to a target lateral velocity (full deflection at 25 percent of the screen width). The plane banks into the turn (up to 25 degrees) and Biscuit leans. Keyboard: A and D or arrows; mouse: drag. No vertical control: altitude is the plane's business.
* **Steering range:** 14 m to each side of the center line; soft invisible walls with a gentle push back and a puff of wind.
* **Obstacles (light):** small bird flocks crossing and floating rocks with flowers in bands B and C. A hit costs a stumble: speed minus 15 percent, a feather or petal burst, a "boing", never a crash.
* **Coin pickup:** coins inside the pickup radius are magnetized in (0.15 s arc), each pickup plays a chime whose pitch climbs 5 percent per coin in a chain (resets after 1 s without a coin), a sparkle burst and a "+1/+3/+5" pop number; the HUD counter rolls up as each coin lands in it (tycoon-juice rule: never add first and animate later).
* **HUD in flight (Concept 08):** coin counter top left (at least 64 px digits), a distance bar top center from a rabbit icon to a heart icon with a marker for the best distance so far, current meters under it. Nothing else.
* **Splash:** the plane sinks into the cloud sea with a soft poof, the camera holds above for 0.8 s, then the result card slides up: distance (big), best distance, coins this flight with a per band tally, and two buttons: **Fly again** and **Back to the island**. A new best distance plays a ribbon and confetti.

## 11. Roblox style floor pads (the shop)

Read `skills/game-dev/references/tycoon-juice/` (unlock pads) before building.

* **Pad:** a glossy KayKit platform tile, square, 1.8 m wide, in the row's color (paper rows mint and butter yellow, specialists lilac, fan coral). On its top surface, the price in the game font (Label3D, at least 48 px equivalent on the phone) with a coin icon, and a border bar that fills around the pad. In front of the pad, hovering and slowly rotating, the upgrade it sells: the paper sheet at its size, the cardboard sheet, a mini fan with wind lines, or the specialist himself standing behind his pad.
* **Buying:** stand on the pad. After 0.3 s the bar starts filling; the drain accelerates (full price in 1.2 s for cheap pads, 2.0 s for the most expensive), the price counts down, coins fly from Biscuit to the pad in arcs. Completed: the pad flashes, the upgrade pops into the world with a back ease, a dust ring, confetti and a camera focus beat if it is off screen; the pad then shows a check mark and dims, and the next pad of the row rises from the ground.
* **Not enough coins:** the bar fills only to the fraction you can afford, then shakes red with a soft "nope" and the price pulses. Never a dead pad.
* **Rows (Concept 09, 10, 11):** paper size row (x1.25, x1.5, x2) and paper hardness row (Card, Cardboard) side by side near the paper table; the three specialists in a row on the opposite side, each behind his pad; the three fan pads beside the fan at the cliff.
* **Objective arrow:** a bouncing arrow above the next suggested target (the table first, then the cheapest useful affordable pad, else the fan button).

**Acceptance:** each pad drains exactly its price; an unaffordable pad never takes coins; the first purchase happens within about 2 minutes of Play on the sim route; the contact sheet of one purchase (8 frames) shows arc coins, filling bar, pop, dust and camera beat.

## 12. Specialists and the blueprint ghost

* Each specialist idles with his pack animation, waves when Biscuit is near, and shows a hovering hologram of his plane (light blue glowing outline, Concept 10).
* Buying a blueprint adds it to the blueprint drawer of the fold screen (a row of cards above the shape buttons, with one to three stars). Choosing a blueprint sets its sheet shape and shows the **ghost**: the target silhouette as a light blue glowing outline on the sheet, and the next fold line of its history as a pulsing dashed line with an arrow showing which way to fold.
* **Forgiving match:** a player fold within 8 degrees and 6 percent of the sheet width of the ghost line snaps exactly to it with a bright "ding" and a sparkle along the crease, then the next ghost line appears. A fold that does not match is still applied (freedom first), and the ghost shows a soft "Undo?" hint.
* **Match meter:** a percentage of how close the current fold history is to the blueprint (silhouette overlap times layer similarity), shown on the blueprint card. 100 percent plays a stamp animation with the specialist's face.
* Each specialist says one short line when bought: **Rivet:** "Pointy nose, fast plane. Classic!" **Ruler:** "Wide wings, long glide. Trust the math." **Skye:** "This one crosses oceans. Or voids."

**Acceptance:** following the ghost lines on a phone reproduces each blueprint at 100 percent match in under 40 s; the resulting plane's efficiency matches the reference table of Section 6.5 within 0.03.

## 13. The ending

1. When a flight passes 230 m with enough energy to reach 240 m, the game takes over the steering gently, the music swells and the camera moves to `CineShot_Land`: the plane glides into Mochi's meadow, bounces twice and slides to a stop, crumpling cutely.
2. Biscuit hops off, both rabbits run to each other, the camera cuts to `CineShot_End` (Concept 12): they hug, hearts and petals float, god rays through the trees. **Mochi:** "You made it! You folded your way to me!" **Biscuit:** "I'd fold a thousand planes for you."
3. End card: "Foldable Flight" logo, flights taken, coins collected, best plane (its efficiency and sheet shape), total time, credits button, **Keep flying** (back to the island with everything unlocked, for fun) and **Title**.

## 14. UI and HUD (iPhone and iPad first)

* **Orientation:** landscape only. Design canvas 1920 by 1080, stretch mode `canvas_items`, aspect **`expand`** (skill rule), safe areas respected on iPhones with a notch or Dynamic Island.
* **Size:** every touch target at least 120 px on the 1080 canvas (about 11 mm on an iPhone); body text at least 40 px; numbers that matter (coins, distance, prices) at least 64 px. Bigger is better.
* **Island HUD:** coin counter top left; a small best distance chip next to it; the virtual joystick fixed at the bottom left (appears where the left thumb touches within the left third, returns to its home spot on release); context button bottom right (FOLD at the table, FAN when the plane is loaded); a gear for settings top right.
* **Fold screen (Concept 06):** shape buttons left, blueprint drawer above them, sheet center, the three bars right (Glide mint, Stability butter yellow, Speed coral, each with an icon and a number), Undo, Reset and Mirror toggle along the bottom, the big plane button bottom right.
* **Flight HUD:** Section 10.
* **Theme:** one font from Google Fonts with an OFL license, round and friendly (try Fredoka, Baloo 2 and Nunito Black in the real HUD, pick one, commit it with its license). Pastel StyleBoxFlat panels with 24 px corner radius, soft shadows, buttons that scale to 1.06 on hover and 0.95 on press with a pop sound. No default Godot control anywhere.
* **Screens:** title (camera on `ConceptCam_KeyArt` with slow drift, logo built like a folded paper plane, Play, Settings), cinematic, island, fold, flight, result card, pause (resume, sound, music, restart run, title), settings (sound, music, vibration, mirror mode default), end card, credits. Every screen fades or slides in, cross fades both sides at once.
* **Haptics:** light haptic on fold commit, pad purchase, coin chain milestones and the splash (when the platform supports it; a setting turns it off).
* **No progress saved to disk** (skill rule): each launch starts fresh after the title. Only settings persist in `user://settings.cfg`.

## 15. Audio

Three hard rules: **(a) no chiptune and no 8 bit anywhere; (b) every music track loops seamlessly with at least 45 s of distinct material; (c) SFX are physical and satisfying, with random pitch variation (plus or minus 6 percent) so repeats never sound like a machine gun.**

* **Music:** island theme (warm acoustic, ukulele, soft glockenspiel, light percussion), flight theme (airy strings and pizzicato, a little faster, a wind bed underneath), ending theme (tender piano and strings). CC0 or CC-BY sources with the license logged in `docs/AUDIO_LICENSES.md`, or generated and declared.
* **SFX:** paper crinkle on touch, paper slap on fold commit, snap tick, rejected fold shake, fan spin up and whoosh, wind loop in flight that rises with speed, coin chimes with the climbing pitch, bird chirps, rock boing, cloud poof on splash, pad fill tick that accelerates, purchase pop and cheer, rabbit squeaks for each line of dialogue (no voice acting), hearts sparkle at the ending.
* Buses: Master, Music, SFX, UI. Music ducks 4 dB under dialogue.

## 16. Concept images (copy to `docs/concept/` at setup)

| File in the repo | Source | Shows |
| :-- | :-- | :-- |
| `01-key-art.png` | `docs/concept/01-key-art.png` (video folder `Concept/01 - Foldable Flight - Key Art.png`) | The whole fantasy in one frame; the title screen camera |
| `02-cinematic-hero.png` | `docs/concept/02-cinematic-hero.png` (video folder `Concept/02 - Foldable Flight - Cinematic 1 Hero Closeup.png`) | Shot 1 |
| `03-cinematic-void.png` | `docs/concept/03-cinematic-void.png` (video folder `Concept/03 - Foldable Flight - Cinematic 2 The Void.png`) | Shot 2 |
| `04-cinematic-sweetheart.png` | `docs/concept/04-cinematic-sweetheart.png` (video folder `Concept/04 - Foldable Flight - Cinematic 3 Sweetheart Closeup.png`) | Shot 4 |
| `05-island-reveal.png` | `docs/concept/05-island-reveal.png` (video folder `Concept/05 - Foldable Flight - Island Reveal.png`) | Shot 6 and the island layout |
| `06-folding-ui.png` | `docs/concept/06-folding-ui.png` (video folder `Concept/06 - Foldable Flight - Folding Screen UI.png`) | Fold screen layout |
| `07-launch.png` | `docs/concept/07-launch.png` (video folder `Concept/07 - Foldable Flight - Launch Moment.png`) | The launch |
| `08-flight-coins.png` | `docs/concept/08-flight-coins.png` (video folder `Concept/08 - Foldable Flight - Flight And Coins.png`) | Flight HUD and steering |
| `09-shop-pads.png` | `docs/concept/09-shop-pads.png` (video folder `Concept/09 - Foldable Flight - Roblox Shop Pads.png`) | Paper pads |
| `10-specialists.png` | `docs/concept/10-specialists.png` (video folder `Concept/10 - Foldable Flight - Specialists Row.png`) | Specialist pads and holograms |
| `11-fan-pads.png` | `docs/concept/11-fan-pads.png` (video folder `Concept/11 - Foldable Flight - Fan Level Pads.png`) | Fan pads |
| `12-ending-reunion.png` | `docs/concept/12-ending-reunion.png` (video folder `Concept/12 - Foldable Flight - Ending Reunion.png`) | The ending |

The concepts were generated with an AI image tool from the official pack previews; where a concept adds a detail the packs do not have (Biscuit's aviator cap, Mochi's bow and dress), the build adds a small simple attached mesh or a recolor, never a new character.

## 17. Assets (a bank, not a checklist)

| Need | Source | License | Notes |
| :-- | :-- | :-- | :-- |
| Biscuit, Mochi | Quaternius Plush Rabbits (Poly Pizza): https://poly.pizza/m/SwKX8OIlw8 , https://poly.pizza/m/cMsI6FDhNx | CC0 | Animated, 5 color variants. Blond for Biscuit, pigtails for Mochi |
| Specialists | Gobkit Character Pack Vol.20: https://gobkit.com/freebies | CC0 | Rigged, 7 clips. Not the painter |
| Nature (trees, bushes, flowers, rocks, grass, mushrooms) | Quaternius Ultimate Stylized Nature: https://quaternius.com/packs/ultimatestylizednature.html | CC0 | 63 assets with textures and normal maps |
| Pads, signs, small props, clouds blocks | KayKit Platformer Pack (free tier): https://kaylousberg.itch.io/kaykit-platformer | CC0 | 4 color variants per asset. No coin in it |
| Fan | Our own model, `assets/own/fan/fan.glb` (source `source/fan.blend` and `source/build_fan.py`) | Ours (MIT with the game) | Cage and blades only, blades a separate node |
| Coins (copper, silver, gold) | Our own model, a beveled disc with a folded paper plane emblem (gold has a heart), built by the agent in Blender or Xogot Modeler, three materials | Ours | Under 300 triangles; never a bare Godot cylinder |
| Paper plane | Generated at runtime from the fold (Section 6.4) | Ours | Material and crease texture authored |
| Cloud sea, sky | Shader and authored meshes | Ours | Pastel gradient sky, soft clouds far below |
| Font | Google Fonts, OFL | OFL | License file beside the font |
| Audio | Section 15 | Logged | |

Rules: **no Kenney, no Meshy.** Every import goes into `docs/ASSET_RESTORE.md` (pack, version, URL, license, original file names). Credits screen and `THIRD_PARTY_NOTICES.md` list every pack.

## 18. World and scene structure (modular, the editor is filmed)

* `scenes/main.tscn`: the root. Instances `world/hero_island.tscn`, `world/void.tscn`, `world/far_island.tscn`, `ui/ui_root.tscn`, `cinematic/opening.tscn`, `cinematic/ending.tscn`, the cameras, `WorldEnvironment` and the sun. Opening it in the editor shows the whole world.
* Elements, one saved scene each: `actors/biscuit.tscn`, `actors/mochi.tscn`, `actors/specialist.tscn` (inherited per level), `props/fan.tscn`, `props/paper_table.tscn`, `props/launch_cradle.tscn`, `props/coin.tscn` (inherited copper, silver, gold), `props/coin_trail.tscn`, `props/bird_flock.tscn`, `props/floating_rock.tscn`, `pads/shop_pad.tscn` (one scene, data driven by a pad resource), `fold/fold_screen.tscn`, `fold/paper_sheet.tscn`, `flight/paper_plane.tscn`, `flight/flight_director.tscn`, every HUD widget, every screen, every effect (`fx/coin_burst.tscn`, `fx/dust_ring.tscn`, `fx/confetti.tscn`, `fx/cloud_poof.tscn`, `fx/wind_lines.tscn`).
* Data: `data/economy.tres` (prices, effects, FanRange table, coin bands), `data/blueprints/*.tres` (fold histories), `data/dialogue.tres`. Tuning lives in these resources and the Inspector, never as constants in code.
* Physics layers: 1 world, 2 player, 3 pads, 4 coins, 5 obstacles, 6 triggers.

## 19. Performance and mobile testing

**Targets:** 60 fps on iPhone 13 class hardware and on a base iPad, in the iOS Safari web build and in Xogot's preview; 30 fps never acceptable on the island.

| Metric | Budget |
| :-- | --: |
| Draw calls, worst frame | 250 or less |
| Triangles, worst frame | 300k or less |
| Web build size (zipped) | 40 MB or less |
| Time from tap Play to the cinematic | 4 s or less on the iPhone web build |

Fixes in order: MultiMesh for grass and flowers, visibility ranges, shadows only from the sun on characters and the fan, fewer particles, then code.

**Mobile testing checklist (record each with a screenshot or short clip in `docs/evidence/mobile/`):**

1. Every screen at 2532 by 1170 (iPhone landscape), 2388 by 1668 (iPad landscape, 4:3 class) and 1920 by 1080; nothing clipped, nothing under the notch or the home indicator.
2. The fold works with a fingertip: corner drags, edge drags, snaps, Undo, Reset, Mirror; no accidental folds when tapping buttons.
3. The joystick never fights the camera; walking onto a pad with the thumb is easy.
4. Steering in flight with one thumb, either hand.
5. Multi touch: a second finger never breaks the fold or the steering.
6. The web build on real iOS Safari: audio starts after the first tap (unlock), no stuck audio after switching apps, rotation to portrait shows a friendly "turn your phone" card.
7. Frame rate held during a busy coin chain and the fan blast.
8. Haptics on and off.
9. A full run from Play to the reunion on an iPhone, timed and logged.

## 20. Build order: one run, five checkpoints (`skills/game-dev/references/roblox-style-games/`)

At the end of each stage: commit, annotated tag `step-N`, push, and keep going without stopping. Versions are named by Marco only.

| Tag | Stage | Content |
| :-- | :-- | :-- |
| `step-1` | Core verb and world | Project settings (Section 14, launch settings), packs imported and logged, the hero's island and the far island authored to Concepts 05 and 04, the void and the sky, Biscuit with controller, joystick and camera, the paper table, **the full fold screen** (Section 6) with all sheet shapes, the 3D plane from the fold, the reference plane test passing |
| `step-2` | Launch and flight | The fan with spin and blast, the launch cradle, the flight sim, the distance gate table passing, steering, coin trails in three bands, obstacles, splash and the result card, Fly again |
| `step-3` | Economy | Wallet, physical coin juice, the pads of Section 11 with all rows, prices from `economy.tres`, the sim route test within 22 to 30 flights |
| `step-4` | Grow | Fan levels visibly growing, paper size and hardness effects in the plane, the three specialists with blueprints, ghost, snaps and match meter, the opening cinematic, the ending and the end card |
| `step-5` | Polish | Concept match rounds to `comparison-final.png`, the juice pass, all screens and fades, audio, haptics, F1 panel, performance, the mobile checklist, the Web export, a fresh run from Play to the reunion |

## 21. Video ready

1. **F1 presenter panel** (also opened by a three finger tap on touch devices in development builds): +100 and +1000 coins, buy next pad of each row, set fan level 0 to 3, unlock all blueprints, auto fold the selected blueprint, launch now, jump to the ending, replay the cinematic, time scale 1x, 2x, 4x, "Erase all data, start over". Every action plays its normal feedback. Hidden by default, off in the release export.
2. **F2 showcase camera:** cycles every `ConceptCam_*` and `CineShot_*`.
3. **F3 hides the HUD** for clean frames.
4. The WOW in the first minute: the cinematic shows the whole island and the void; the first fold and the first launch come right after.

## 22. Jam submission notes

* **itch.io page** (https://itch.io/jam/xogot-jam-5): Web export (HTML5, Compatibility renderer), "Mobile friendly" checked, landscape orientation, fullscreen button on. The game page says plainly that this entry is **outside the competition** because Letta Corporation works with Xogot.
* **Declare AI use and how much** (jam rule): the game design and this GDD were written with Claude; the concept images were generated with an AI image tool; the code was written by the AI builder named in the measurement log, inside Xogot for Mac; the models are CC0 packs plus our own fan and coins; list the music and SFX sources. Say what Marco did by hand.
* **Declare every asset** with its license (Section 17), same text as `THIRD_PARTY_NOTICES.md`.
* **Made with Xogot:** say it was built in Xogot for Mac with `xo` and the `xogot` skill, and tested on iPhone and iPad.
* **Also publish on games.xogot.com** (Joseph wants the site filled). Known issue measured 2026-12-10: the share player loads `https://wasm.xogot.com/godot/<version>/index.js` and only `4.4.1` existed there, so a 4.8 export may not start on share.xogot.com. Check with `curl -s -o /dev/null -w "%{http_code}" https://wasm.xogot.com/godot/4.8.0/index.js`; if it is still 404, report it to Joseph and do not burn build time on it.
* Public GitHub repo linked from the page, MIT, ready for Joseph to fork.

## 23. Records

* `docs/BUILD_NOTES.md`: decisions, measured reference plane values, the flight table as measured, the sim route result, final light and camera values.
* `docs/ASSET_RESTORE.md`, `docs/AUDIO_LICENSES.md`, the font license.
* `docs/PERFORMANCE.md`: one row per checkpoint.
* `docs/evidence/`: comparisons, contact sheets, mobile checklist captures.
* `docs/BUILD_STATUS.md`: the definition of done with evidence paths and a `Could not complete` list (empty is the goal).

## 24. Definition of done

1. `docs/evidence/comparison-final.png` passes Section 1 for all twelve concepts.
2. Reference planes, flight table and sim route tests pass with their numbers logged.
3. A full run from Play to the reunion on an iPhone (web build) in 15 to 25 minutes, logged, without F1.
4. Every pad drains exactly its price; all rows, specialists and fan levels work and show their feedback.
5. The cinematic and the ending play as specified, Skip works, shot 1 shows only trees behind Biscuit.
6. The mobile checklist of Section 19 complete with evidence.
7. `scenes/main.tscn` shows the whole world in the editor; every element scene opens and an Inspector edit survives save, reopen and Play.
8. Clean script diagnostics and a clean console on a full run.
9. Web export uploaded and playable; tags `step-1` to `step-5` pushed.
10. A green test suite is not a playtest: the final report says in words what you saw while playing, and asks Marco to play it on his iPhone.

## 25. Measurement log

`docs/records/MEASUREMENT_LOG.md`, in this order (Marco's cost rule): (1) what was measured and attributable to this game: start and end time of each checkpoint, wall clock, number of agent turns, human interventions with their time, and the exact tokens from `tools/usage_snapshot.py` if available, expressed as the share of the plan's weekly quota they used; (2) the flat monthly subscriptions named as what they are (they run every project, no amount is assigned to this game); (3) last, one line with the API pricing equivalent, labeled as a figure nobody paid.

## 26. The game in one paragraph

Foldable Flight is a cute, pastel, mobile first 3D game in landscape. Biscuit, a plush rabbit, wants to cross a cloudy void to reach Mochi. The player folds a sheet of any shape freely with one finger (the signature mechanic), and the folded shape becomes a real 3D plane with Glide, Stability and Speed. A giant pastel fan launches the plane; the player steers with one finger to collect coins that are worth more the farther they float. Coins buy fan levels, bigger and harder paper and blueprints from three construction worker specialists, all on Roblox style floor pads that fill while you stand on them. The fan gates the distance, so nobody wins on the first try, and after 15 to 25 minutes Biscuit lands in Mochi's forest for a happy reunion. Build all of it in one run, in the five checkpoints of Section 20, as the model named in Marco's kickoff line.
