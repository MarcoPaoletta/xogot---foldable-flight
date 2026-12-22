# Performance

Measured with Godot's monitors on the Mac that builds the game (Apple A18 Pro), standalone debug run at 2816x1638, GL Compatibility. Budget (GDD Section 19): 250 draw calls, 300k triangles.

| Checkpoint | State | FPS | Draw calls | Triangles | Video memory |
| :-- | :-- | --: | --: | --: | --: |
| step-1 | title | 60 | 248 | 144k | 228 MB |
| step-1 | cinematic | 31 | 210 | 251k | 236 MB |
| step-1 | island | 60 | 539 | 274k | 239 MB |
| step-1 | fold screen | 60 | 656 | 209k | 244 MB |
| step-1 | loaded | 60 | 496 | 279k | 246 MB |
| step-1 | flight | 54 | 664 | 174k | 254 MB |
| step-2 | full 240 m flight, peak | 50 (low) | 753 | 278k | |

At step 1 the draw call budget is not met (island, fold screen and flight). It is fixed in the performance pass of step 5.
