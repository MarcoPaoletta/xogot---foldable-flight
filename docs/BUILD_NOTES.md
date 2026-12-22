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

## Other decisions

* **Sound starts muted in the editor and debug builds** (the skill asks for it, with `M` and the speaker button to toggle). The release Web export starts with sound on, as the GDD says.
* **The portrait on the fold screen** uses frames baked from the game's own render of Biscuit, not a live second viewport. It is cheaper on a phone.
