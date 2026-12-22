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

### Plan limits
Start (from Marco's screenshot of the Claude app, taken just before the build prompt, Max plan):
5 hour window 15% used (2x promo, resets 9:40 PM), weekly all models 74% used (resets Wed 7:00 PM). A free limit reset was offered and, as far as this log knows, not used.
These windows are account wide, so the change from start to end is an upper bound for this build.

### Interventions by Marco
| Time | What |
| :-- | :-- |
| 20:25 | Kickoff line (first sent as "Claude Opus 5.6 build") |
| 20:26 | Corrected to "Claude Sonnet 5.6 build" |
| about 20:40 | Interrupted the run, updated the CLI, then sent "COntinue no stop, just updated the CLI" |

Token counts per session are in `USAGE_LOG.md` (read from the local transcripts).
