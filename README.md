# Foldable Flight

A tiny plush rabbit is stuck on his grassy island, and the one he loves waits across a deep, cloudy void. Fold a sheet of paper into any plane you like, climb on top, and let a giant fan blast you over the edge. How you fold decides how you fly. Steer with one finger to grab coins, spend them on Roblox style floor pads (a stronger fan, bigger and harder paper, blueprints from three aerodynamics specialists), and fly a little farther every time, until one day you make it across.

Letta Corporation entry for **Xogot Jam 5** (theme: Foldable), submitted outside the competition because Letta Corporation works with Xogot. Built in **Xogot for Mac (Godot 4.8)** through Xogot's `xo` command line and its `xogot` skill. Mobile first: iPhone and iPad, landscape.

**State of this repo:** the tag `setup-finished` is the empty project before the build: project settings, the GDD, the concepts and the imported asset packs. The build lands on top of it, one commit per step and the tags `step-1` to `step-5`.

## How to run

1. Install [Xogot for Mac](https://xogot.com) (Godot 4.8 based).
2. Clone this repo and open the folder in Xogot. If Xogot offers a one time project conversion, accept it.
3. Press Play. Controls (touch first, mouse and keyboard mirror them) are listed here once the build defines them in `project.godot`.

Do not open this project in a newer desktop Godot: one save changes the version stamp and Xogot stops opening it.

## How the GDD was created

1. **Start from what exists.** The asset packs were chosen and imported first and measured (scales, clips, materials in `docs/ASSETS.md`), so every object the GDD names is a real file path.
2. **Behaviour with numbers, never code.** Fold efficiency, fan ranges, coin bands, prices and the session length are all numbers in `docs/GDD.md`.
3. **An acceptance test per pillar and per non trivial mechanic** (the reference planes, the distance gate, the sim route, the pad drain).
4. **Scope written down:** a cut list, a numbered build order in five checkpoints (each ends with a run, a screenshot check and a commit), and an asset bank with a fallback for what no pack has (the coin).
5. **Versioned after each round of play** by adding a superseding section, never rewritten. The first build is one prompt: follow `docs/GDD.md`.
6. **Iterate with screenshots:** twelve concept images in `docs/concept/` are the visual target, and the agent compares its own screenshots, taken through `xo`, against them before reporting back.

The design was worked out in a day of ideation with Claude (`docs/ideation/`), then the concepts were generated with an AI image tool from the real pack previews (prompts in `docs/concept/prompts/`).

## Repo layout

| Path | What |
| :-- | :-- |
| `docs/GDD.md` | The build contract |
| `docs/concept/` | The twelve concepts and their prompts |
| `docs/ideation/` | Day 1 ideation |
| `docs/ASSETS.md`, `docs/ASSET_RESTORE.md` | What is in `assets/`, measurements, sources |
| `docs/evidence/` | Setup import log, later the build evidence |
| `assets/packs/` | CC0 packs, untouched |
| `assets/own/` | Our own models (the fan, later the coin) |
| `scenes/`, `scripts/`, `data/`, `tests/` | The game (built on top of `setup-finished`) |
| `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `KICKOFF.md` | Instructions for the AI builder |

## License

Code, scenes and documents: MIT (`LICENSE`). The `assets/` folder includes third party assets under their own licenses, listed in `THIRD_PARTY_NOTICES.md`.

## Credits

* Game design, direction and recording: Marco Paoletta, [Letta Corporation](https://www.youtube.com/@lettacorporation).
* Plush Rabbits and Ultimate Stylized Nature Pack: [Quaternius](https://quaternius.com) (CC0).
* Character Pack Vol.20: [Gobkit](https://gobkit.com/freebies) (CC0).
* Platformer Pack: [Kay Lousberg, KayKit](https://kaylousberg.itch.io/kaykit-platformer) (CC0).
* The fan: Letta Corporation.
* Built with [Xogot](https://xogot.com) for Mac. The builder model is recorded in the measurement log of the build.
