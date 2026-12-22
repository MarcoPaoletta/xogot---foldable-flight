# Measurement log: Foldable Flight

Builder model: **Claude Sonnet 5.6** (named in Marco's kickoff line, and the model the session actually runs), driving Xogot for Mac 1.8.2 (Godot 4.8.0) with `xo`.

## 1. Measured and attributable to this game

Build start: **2026-12-21 20:25 (ART, UTC-3)**.

| Checkpoint | Start | End | Wall clock |
| :-- | :-- | :-- | --: |
| step-1 | 20:25 | 22:00 | 1 h 35 min |
| step-2 | 22:00 | 22:03 | 3 min |
| step-3 | 22:03 | 22:09 | 6 min |
| step-4 | 22:09 | 22:33 | 24 min |
| step-5 | 22:33 | 23:58 | 1 h 25 min |

Total wall clock: **3 h 33 min** (20:25 to 23:58).

### Tokens (from `tools/usage_snapshot.py`, at 23:54)
One lead session, 515 messages: input 1,050, cache write 1,861,953, cache read 130,899,031, output 640,916.
Share of the weekly quota: **4 points at most** (74% to 78%, see the two readings below).

### Plan limits
Start (from Marco's screenshot of the Claude app, taken just before the build prompt, Max plan):
5 hour window 15% used (2x promo, resets 9:40 PM), weekly all models 74% used (resets Wed 7:00 PM). A free limit reset was offered and, as far as this log knows, not used.
These windows are account wide, so the change from start to end is an upper bound for this build.

End (from Marco's screenshot, sent after the final report): 5 hour window 23% used (2x promo, resets Tue 2:40 AM), weekly all models **78%** used (resets Wed 7:00 PM).
The weekly change is **74% to 78%: 4 points**, the upper bound for this build. The page shows whole percentages. The 5 hour window reset at 9:40 PM during the build, so its two readings belong to different windows and are not subtracted.

### Interventions by Marco
| Time | What |
| :-- | :-- |
| 20:25 | Kickoff line (first sent as "Claude Opus 5.6 build") |
| 20:26 | Corrected to "Claude Sonnet 5.6 build" |
| about 20:40 | Interrupted the run, updated the CLI, then sent "COntinue no stop, just updated the CLI" |

Token counts per session are in `USAGE_LOG.md` (read from the local transcripts).

## 2. Flat subscriptions
Claude Max 5x (USD 100 per month) ran this build, and ChatGPT for Codex (USD 20 per month) is also active. Both run every project Marco has, so no amount is assigned to this game.

## 3. API pricing equivalent
About USD 27 at Claude Sonnet 5.6 list prices (input 2, one hour cache write 4, cache read 0.10, output 10, per million tokens, read from the Anthropic pricing page on 2026-12-21). Nobody paid this figure.

