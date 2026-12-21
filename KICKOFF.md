# Foldable Flight: kickoff

Two prompts, pasted by Marco on the Mac, in this order. Prompt A prepares the Mac (Claude Code, no build). Prompt B is the recorded build.

> **Builder model:** it is named only in the line Marco pastes (`You are the <Model> build.`). Write that model in `docs/records/MEASUREMENT_LOG.md` at the start of the build.
>
> **Prompt A is already done on Marco's Mac (2026-12-21).** Go straight to Prompt B.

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

Paste in a new Claude Code session opened in `~/Games/Xogot/xogot---foldable-flight`, permissions on bypass:

```text
Read AGENTS.md, skills/game-dev/SKILL.md and docs/GDD.md. Then build the full game, no stop, without asking me anything. You are the <Model> build.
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
