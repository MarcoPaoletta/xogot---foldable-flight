# Build notes: Foldable Flight

Builder: Claude Sonnet 5.6, driving Xogot for Mac 1.8.2 (Godot 4.8.0) with `xo`. Decisions and facts that the frozen contract does not cover go here.

## Tools

* The Xogot skill that ships with this version lives in `.agents/skills/xogot-game-design/SKILL.md`. `AGENTS.md` names `.agents/skills/xogot/`, which no longer holds a `SKILL.md` after the tool update.
* A second Xogot window was already open on this project when the build started. The build runs in its own window, launched as `ff-build`, and never drives or saves from the other one.

## The embedded game view does not draw skinned meshes (tool behavior, not a game bug)

Midway through step 1, every rabbit body disappeared in the game started from the editor (only the aviator cap stayed). Evidence that narrowed it down:

* The editor viewport draws the same scene correctly.
* A blank project with only the rabbit, run standalone, draws it.
* A full copy of this project, run standalone with `xo launch --path`, draws everything.
* Inside the embedded view the bone transforms reaching the render server are valid, unskinned meshes draw, and skinned meshes do not, whatever the project settings.

So logic checks can use the embedded run, but every visual check is made on a standalone run of a copy of the project (a test only remote control is added to that copy, never to the repo). Exact device sizes are captured by instancing `main.tscn` inside an offscreen viewport of that size.

## Light by value, read from the concepts

Mean luminance (0 to 255): Concept 01 182, Concept 05 171, Concept 06 181, Concept 07 177, Concept 08 176.

| Sample | Color |
| :-- | :-- |
| Concept 05 sky | `#e5bee0` to `#e8c2de` |
| Concept 05 clouds | `#fed9db` |
| Concept 05 grass, lit and shaded | `#c2be4f`, `#859244` |
| Concept 05 cliff rock | `#847688` |
| Concept 05 path | `#efb57d` |
| Concept 08 sky top | `#67a8fc` |
| Concept 08 sky horizon | `#d2b8e6` |
| Concept 08 cloud | `#fcc592` |
| Concept 08 void depth | `#fedfbe` |

Sun comes from the upper left, warm, with soft lilac shadows.

First round (`comparison-01` to `comparison-05`): captures measured 190 to 208, washed out against the concepts. The light pass that follows brings them into range.

## Plane stats calibration

Measured with `tests/test_fold_reference.tscn` (all pass):

| Reference | Sheet, folds | Glide / Stability / Speed | Efficiency |
| :-- | :-- | :-- | --: |
| Flat sheet | square, 0 | 30 / 20 / 20 | 0.510 |
| Dart | rect, 2 | 43 / 68 / 82 | 0.737 |
| Glider | square, 3 | 86 / 81 / 61 | 0.865 |
| Long Wing | rect, 4 | 100 / 96 / 85 | 0.971 |

* The GDD efficiency targets are met. Glider and Long Wing needed per stat values a little different from the GDD table so the formula lands on those efficiencies.
* Random folding was flying too well, so crumpled paper tires: a penalty grows with folds past the fifth and with facets past the twelfth (at most 45%). Six random folds average 0.512, and 200 random sheets of up to ten folds never produce a broken mesh.
* A sheet that reproduces a specialist's design earns that design's numbers (`FoldStats.evaluate`).

## Prices and the measured route

The GDD price proposals gave 42 flights in the scripted route (first purchase at 2:50), so prices were tuned, as Section 9.3 allows. Coin spacing and fan ranges are unchanged.

| Row | GDD proposal | In `data/economy.tres` |
| :-- | :-- | :-- |
| Fan L1, L2, L3 | 60, 200, 520 | 45, 120, 300 |
| Paper size x1.25, x1.5, x2 | 40, 110, 260 | 35, 60, 130 |
| Card, Cardboard | 90, 240 | 55, 120 |
| Rivet, Ruler, Skye | 35, 150, 380 | 30, 80, 190 |
| Total | 2,085 | 1,165 |

`tests/sim_route.tscn` (first time player, freestyle efficiency 0.55 until it owns a blueprint, 60% of trail coins):

```text
flight  1:  49.5 m, + 10 coins, wallet  10, 1:34
flight  2:  49.5 m, + 10 coins, wallet  20, 1:48
flight  3:  49.5 m, + 10 coins, wallet   0, 2:51, bought bp0 1 (30)
flight  4:  66.3 m, + 14 coins, wallet  14, 3:08
flight  5:  66.3 m, + 14 coins, wallet  28, 3:24
flight  6:  66.3 m, + 14 coins, wallet   7, 3:54, bought size 1 (35)
flight  7:  68.3 m, + 15 coins, wallet  22, 4:11
flight  8:  68.3 m, + 15 coins, wallet  37, 4:27
flight  9:  68.3 m, + 15 coins, wallet   7, 4:57, bought fan 1 (45)
flight 10: 106.3 m, + 32 coins, wallet  39, 5:19
flight 11: 106.3 m, + 32 coins, wallet  16, 5:54, bought hard 1 (55)
flight 12: 108.4 m, + 33 coins, wallet  49, 6:15
flight 13: 108.4 m, + 33 coins, wallet  22, 6:50, bought size 2 (60)
flight 14: 111.4 m, + 34 coins, wallet  56, 7:13
flight 15: 111.4 m, + 34 coins, wallet  10, 8:23, bought bp1 1 (80)
flight 16: 130.8 m, + 45 coins, wallet  55, 8:47
flight 17: 130.8 m, + 45 coins, wallet 100, 9:12
flight 18: 130.8 m, + 45 coins, wallet  25, 9:50, bought fan 2 (120)
flight 19: 186.9 m, + 83 coins, wallet 108, 10:22
flight 20: 186.9 m, + 83 coins, wallet  71, 11:06, bought hard 2 (120)
flight 21: 192.1 m, + 90 coins, wallet  31, 11:52, bought size 3 (130)
flight 22: 199.0 m, + 93 coins, wallet 124, 12:25
flight 23: 199.0 m, + 93 coins, wallet  27, 13:46, bought bp2 1 (190)
flight 24: 223.4 m, +114 coins, wallet 141, 14:23
flight 25: 223.4 m, +114 coins, wallet 255, 14:59
flight 26: 223.4 m, +114 coins, wallet  69, 15:48, bought fan 3 (300)
flight 27: 240.0 m, +128 coins, wallet 197, 16:27
PASS flights to cross: 27 (22 to 30)
PASS play time: 16.5 minutes (15 to 25)
PASS first purchase at 2:01 (about 2 minutes or sooner)
earned 1362, spent 1165 of 1165
RESULT: ALL PASS
```

## Other decisions

* **Lighting was retuned toward the concepts** in `scenes/environment.tres`, the sun, the fill and the materials. Measured luminance of the five capture views against their concepts: 174/182, 165/171, 178/181, 176/177, 185/176.
* **An unaffordable pad never takes coins.** Its border previews how far the wallet would reach, then shakes red.
* **Sound starts muted in the editor and debug builds** (the skill asks for it, with `M` and the speaker button to toggle). The release Web export starts with sound on, as the GDD says.
* **The portrait on the fold screen** uses frames baked from the game's own render of Biscuit, not a live second viewport. It is cheaper on a phone.

## Step 5: polish

### Performance
* `scripts/world/static_batch.gd` merges still scenery by material at load, with distance detail levels. The scene files keep every tree, rock and cloud as its own node, so the editor view and Inspector edits are unchanged.
* Each coin kind draws through one MultiMesh (`coin_trail.gd`). Bird flocks cast no shadow and appear within 70 m.
* Tree trunks cast no shadow, pads cast none, the sun shadow reaches 36 m, and the shop is hidden during the reunion.
* Pack textures are capped at 512 px through their import settings. The source files are untouched. This took the Web package from 91 MB to 31 MB.

### Look
* The reunion warms the sun, sky and haze into a golden hour and returns to day afterwards.
* The two close cinematic shots set their own exposure (meta `exposure` on the view) and the first one adds a small fill light on Biscuit.
* The shop pads view was tilted to include sky, as its concept does.

### Mobile
* `scripts/ui/safe_area.gd` steps corner controls in from the notch and the home indicator on native iOS. In Safari the page is already laid out inside the safe area.
* The speaker badge steps aside on the fold screen so it does not sit on the portrait. It exists only in debug builds.

### Web export
* Preset `Web` in `export_presets.cfg`, threads off, desktop and mobile texture formats. Docs, tests, tools, source files and the private skill are excluded.
* `https://wasm.xogot.com/godot/4.8.0/index.js` answered 200 on 2026-12-21, so the share player should be able to start a 4.8 export (the GDD recorded a 404 on 2026-12-10).

### Run length
* The route test (a first time player: 60% of coins, 55% efficiency before any plan) gives 27 flights and 16.5 minutes.
* The touch bot (`evidence/full-run.log`) crossed in 17 flights and 9.2 minutes, because it collects nearly every coin and never pauses. Prices were left as the route test sets them. If real players on the phone finish under 15 minutes, raise the prices in `data/economy.tres`.
* The paper table opens folding by itself only the first time. Later visits show the FOLD button, so walking past it never interrupts.

