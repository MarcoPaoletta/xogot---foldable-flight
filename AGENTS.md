# AGENTS.md: Foldable Flight

Read this whole file before you touch the project. It applies to every agent (Claude Code, Codex, Antigravity, Xogot Chat agents or any other).

## What this is

Foldable Flight, a cute pastel 3D mobile game for Xogot Jam 5 (theme Foldable): fold a sheet of paper into any plane, ride a giant fan across a cloudy void, collect coins, buy upgrades on Roblox style floor pads, reach Mochi. Letta Corporation x Xogot, 6 month agreement. Submitted outside the competition.

- **Engine: Xogot for Mac (Godot 4.8), Compatibility renderer, landscape, iPhone and iPad first.** The project is stamped `4.8` with `GL Compatibility` (the Web export to itch.io needs it). If Xogot asks to convert the project on the first open, accept once and never change the stamp again. Never open this project in a desktop Godot.
- **Builder: the model Marco names in the kickoff line** (see `KICKOFF.md`), driving Xogot for Mac with Xogot's `xo` command line and Xogot's `xogot` skill file (installed from Xogot for Mac, Editor Settings, AI, External agents, at project scope in `.agents/skills/xogot/`, ignored by Git). Use only Xogot's own tools: no other editor bridge, MCP server or plugin.

## Read first, in this order

1. `skills/game-dev/SKILL.md` and the references `docs/GDD.md` Section 0 names. It is a local private copy, never committed (see Privacy). On the Mac: `git -C ~/Skills/game-dev pull` and `python3 ~/Skills/game-dev/install_to_project.py "<this project>"`.
2. `docs/GDD.md`: the build contract. Where the GDD and the skill differ, the GDD wins.
3. `KICKOFF.md`: run order, stops, final report.
4. `docs/ASSETS.md`: what is in `assets/`, the cast files, scales, clips, materials.
5. `.agents/skills/xogot/SKILL.md`: every `xo` command. For commands, it wins.
6. The twelve images in `docs/concept/`, at full size. `docs/ideation/` holds the day 1 ideation for context only.

## Rules that decide success

1. **Assets:** the CC0 packs in `assets/packs/`, our fan in `assets/own/fan/`, and what you author. **No Kenney and no Meshy anywhere** (models, UI, audio, fonts). Fonts and audio you add must be CC0, CC-BY or SIL OFL, logged in `docs/AUDIO_LICENSES.md`, `docs/ASSET_RESTORE.md` and `THIRD_PARTY_NOTICES.md`. Scales and tints go on instances, never on the source files.
2. **Modular saved scenes** (GDD Section 18, skill Rule 1c): every element is its own saved scene; `scenes/main.tscn` shows the whole world in the editor before Play.
3. **Product ready from the first frame:** no default Godot UI or font, no placeholders, no grey boxes, no debug overlays left on.
4. **Mobile first:** verified at iPhone and iPad landscape (GDD Section 19).
5. **Records** (GDD Sections 23 and 25): `docs/BUILD_NOTES.md`, `docs/PERFORMANCE.md`, `docs/BUILD_STATUS.md`, `docs/evidence/`, and `docs/records/MEASUREMENT_LOG.md` in Marco's cost order (measured first, flat subscriptions named as such, API pricing last and labeled as a figure nobody paid).
6. **The contract is frozen:** never edit `docs/GDD.md`, `docs/ASSETS.md`, this file, `CLAUDE.md`, `GEMINI.md`, `KICKOFF.md`, `README.md`, `LICENSE` or the concepts. Decisions go in `docs/BUILD_NOTES.md`. The GDD is versioned only by Marco, by adding a superseding section.
7. **Commits:** plain messages that say what the step was, no AI attribution lines. Annotated tags `step-1` to `step-5` at the checkpoints of GDD Section 20, pushed. Never name a state "V1" or "version N": Marco names versions. Never move the `setup-finished` tag.
8. **No exports** other than the Web export of GDD Section 22.
9. **Never stop until the definition of done** (GDD Section 24). Verifying is something you do, not something you ask.

## Mac setup and no stop rules (2026-12-21)

- **xo is not on the PATH.** Use `/Applications/Xogot.app/Contents/MacOS/xo` (Xogot for Mac 1.8.2, Godot 4.8.0). `xo --version` does not exist: use `xo doctor` and `xo list`. If no editor shows this project, run `xo launch --editor <this folder>` yourself and poll `xo list`.
- **This is a Xogot project:** the bundled `xo` is the tool. Skip the skill's steps about downloading the xo addon or CLI from the Godot Asset Store. Read `skills/game-dev/references/xogot-xo/xogot-xo.md` before the first edit.
- **Xogot skill file:** `.agents/skills/xogot/` is version 1.10.2, copied from the installed app. An older global copy (`xogot-game-design`, 1.7.4) may also be offered to you: ignore it. If the folder is missing, copy it again from `/Applications/Xogot.app/Contents/Resources/XogotUI_AITools.bundle/Contents/Resources/Skills/xogot-game-design`.
- **Editor noise:** Xogot prints `Error loading resource: res://materials/*.tres` when it opens the project. Those files are not referenced by this project. Do not create them.
- **Keep the Mac awake:** start `caffeinate -dims` in the background at the beginning and end it when you finish.
- **Usage log:** `python3 -E -P tools/usage_snapshot.py "start" --since <build start>`, then once per checkpoint and at the end. Missing plan limits never stop the build.
- **What only Marco can do, and never blocks you:** the run on a physical iPhone, real iOS Safari and haptics checks, and uploading to itch.io or games.xogot.com. Do everything up to that point (local Web export served and played in a browser, every screen at the iPhone and iPad sizes, touch emulation) and list the rest in the report as `Waiting for Marco`. Do not publish the game or create accounts. Pushing commits and `step-N` tags to this repo is expected.
- **No stop:** a finished step, test, commit or tag is the start of the next one. Do not end your turn with a plan, a summary or a question while anything in GDD Section 24 is still open. After a context compaction or an interruption, read `docs/BUILD_STATUS.md` and `git log` and continue from there, so keep that file current.

## What is already in the project (setup, tag `setup-finished`)

- `project.godot`: 4.8, GL Compatibility, 1920 x 1080 landscape, Jolt Physics, no main scene yet. Validated with a headless import on Godot 4.8 stable (log in `docs/evidence/`).
- `docs/GDD.md`, `docs/concept/` (12 concepts plus their prompts), `docs/ideation/`, `docs/ASSETS.md`, `docs/ASSET_RESTORE.md`.
- `assets/packs/` (Quaternius plush rabbits, Gobkit Vol.20 specialists, Quaternius Ultimate Stylized Nature, KayKit Platformer free) and `assets/own/fan/`. `assets/own/coin/` is empty on purpose: you build the coin (GDD Section 17).
- Empty `scenes/`, `scripts/`, `data/`, `tests/`, `assets/fonts/`, `assets/audio/`. Everything else is built by you.

## Privacy (hard rule)

`skills/` holds a private skill. It is ignored by Git and must never be committed, pushed, exported or packaged. Also ignored: `.godot/`, `.agents/`, builds and credentials. Before every commit run `git status` and confirm nothing under `skills/` or `.agents/` is staged. This repo is public.
