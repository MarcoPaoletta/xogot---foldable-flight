# Audio licenses

Every sound in the game is original. No samples, loops, recordings or third party audio are used.

| Files | How they were made | License |
| :-- | :-- | :-- |
| `assets/audio/music_island.wav`, `music_flight.wav`, `music_ending.wav` | Composed and synthesized by `tools/make_audio.py` (plucked string, bell, piano and bowed string models) | MIT, Letta Corporation |
| The 21 effects and the wind loop in `assets/audio/` | Synthesized by `tools/make_audio.py` | MIT, Letta Corporation |

To rebuild them: `python3 -E -P tools/make_audio.py` (standard library only). Xogot compresses them to QOA on import, and the music and wind loop seamlessly.
