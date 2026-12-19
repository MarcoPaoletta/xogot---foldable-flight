# Foldable Flight: kickoff

Two prompts, pasted by Marco on the Mac, in this order. Prompt A prepares the Mac (Claude Code, no build). Prompt B is the recorded build.

> **BUILDER MODEL: TBD (Marco decides).** Replace every `<BUILDER MODEL>` below with the exact model and effort (and the app it runs in) before pasting Prompt B, and write the same line in `docs/records/MEASUREMENT_LOG.md` at the start of the build.

## Prompt A: Claude Code on the Mac (setup only)

Paste in Claude Code opened in `~/Games/Xogot` (create the folder if it does not exist).

```text
Set up the Foldable Flight project on this Mac for a Xogot for Mac build. Do not build the game and do not create or edit scenes or scripts.

1. Clone: mkdir -p ~/Games/Xogot, then gh repo clone MarcoPaoletta/xogot---foldable-flight ~/Games/Xogot/xogot---foldable-flight (if the folder exists, git pull it instead). Check that git describe --tags --exact-match setup-finished resolves.
2. Game dev skill: git -C ~/Skills/game-dev pull, then python3 ~/Skills/game-dev/install_to_project.py ~/Games/Xogot/xogot---foldable-flight. Check that git check-ignore -v skills/game-dev/SKILL.md prints a rule and git ls-files skills prints nothing. The repo is public: skills/ is never committed.
3. Assets: the four CC0 packs and our fan are already committed (assets/packs/quaternius-plush-rabbits, gobkit-character-pack-vol20, quaternius-ultimate-stylized-nature, kaykit-platformer-pack-1.0-free, and assets/own/fan). Only check the folders exist and that nothing in the project comes from Kenney or Meshy. Do not download anything.
4. Xogot for Mac 4.8: confirm the app is installed and xo works (which xo, xo --version, xo doctor). Open the project from the command line (xo launch --editor ~/Games/Xogot/xogot---foldable-flight, or the launch command xo --help shows), accept the one time project conversion if Xogot asks, and poll xo list until an editor instance shows this project. Wait until Xogot finishes importing the packs.
5. Xogot skill file: install Xogot's skill file for terminal agents at project scope (Xogot, Editor Settings, AI, External agents, Skills for Terminal Agents) so it ends in .agents/skills/xogot/SKILL.md. If xo has a command for it, run it; otherwise give me the clicks. .agents/ is never committed.
6. Verify xo connects: one read only call (the project settings) and one editor screenshot saved to /private/tmp. Change nothing in the project.
7. git status must be clean apart from ignored files. Report to me in Spanish: project path, last commit and where setup-finished points, which packs are in, Xogot and xo versions, whether the skill file is installed, whether xo connected, and anything I must do before pasting the build prompt.
```

## Prompt B: the build (recorded, no stop)

Builder: `<BUILDER MODEL>` (Marco fills it in), inside or alongside Xogot for Mac 4.8 open on `~/Games/Xogot/xogot---foldable-flight`. Attach a screenshot of the plan limits (five hour and weekly) when the app allows it.

```text
Let's build Foldable Flight, our Xogot Jam 5 game, in Xogot for Mac: follow docs/GDD.md and build the whole game end to end without stopping. Read AGENTS.md first, then skills/game-dev/SKILL.md, docs/GDD.md, KICKOFF.md, docs/ASSETS.md, the Xogot skill file in .agents/skills/xogot/SKILL.md, and look at the twelve concepts in docs/concept/ at full size. Use only Xogot's own tools (xo and the xogot skill), use only the assets already in assets/ plus what you author (no Kenney, no Meshy), commit and tag step-1 to step-5 as the GDD says with plain messages, verify everything yourself by playing, keep the measurement log from your first action, and give me one report at the end. You are the <BUILDER MODEL> build; my plan limits at the start are in the attached screenshot.
```

## Run order (for the builder)

1. Read everything `AGENTS.md` lists. Confirm Xogot answers through `xo` (`xo doctor`, `xo list`, one read only call).
2. Write the build start (local time), the model and the plan limits from Marco's screenshot in `docs/records/MEASUREMENT_LOG.md`. If there is no screenshot, write "plan limits at start: not provided" and keep going.
3. Follow the five checkpoints of GDD Section 20 in order. Log the time of each one, commit, tag `step-N`, push, keep going.
4. Concept match after every visual step (GDD Section 1), evidence in `docs/evidence/`.
5. Performance and the mobile checklist (GDD Section 19), numbers in `docs/PERFORMANCE.md`.
6. Full playtests until every item of the definition of done (GDD Section 24) has its evidence.

## Stops

The only valid stop is a genuine external blocker: Xogot or `xo` cannot be reached after you retried and diagnosed. Anything else is decided, logged in `docs/BUILD_NOTES.md`, and the build continues.

## Final report

First line: `PLAN LIMITS AT END: send me a screenshot now`. Then, in Spanish for Marco: what you saw while playing (in words, not test counts), the definition of done with evidence paths, the `Could not complete` list, the measurement log summary in Marco's cost order, and the request to play it on his iPhone.
