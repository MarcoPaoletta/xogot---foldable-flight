# Setup import, 2026-12-19

* Engine: Godot `4.8.stable.official.6b1d9928d` (console build), command `--headless --path <project> --import`.
* Exit code: **0**. Full log: `setup-import-headless.log` (ANSI colors stripped).
* `.import` files created outside `skills/`: 485.
* Errors: 39, all `glTF import: Sparse indices buffer view size did not exactly match the expected size.` from the three Gobkit GLBs (13 each). Harmless: a headless load afterwards gave CraneOperator 1 mesh, 3,724 tris, 7 clips; LandSurveyor 3,372 tris, 7 clips; SiteCarpenter 3,150 tris, 7 clips; Rabbit_Blond 3 meshes, 5,522 tris, 30 clips; fan 3 meshes, 3,064 tris; BirchTree_1.fbx 4,598 tris.
* `project.godot` after the import: unchanged, still `config/features=PackedStringArray("4.8", "GL Compatibility")`.
