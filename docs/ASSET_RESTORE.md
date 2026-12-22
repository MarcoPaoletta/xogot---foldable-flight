# Asset restore log

One row per imported pack: where it came from and how to get it again. The builder adds a row for every font, audio file or model it imports. Measurements and usage notes live in `docs/ASSETS.md`.

| Folder | Pack and version | Source URL | License | Original file names | Date |
| :-- | :-- | :-- | :-- | :-- | :-- |
| `assets/packs/quaternius-plush-rabbits/` | Quaternius plush rabbits, Poly Pizza GLB | https://poly.pizza/m/cMsI6FDhNx (Blond), /m/SwKX8OIlw8 (With pigtails), /m/KRnXIKJbqp (Grey), /m/RPZ9gxcFL3 (Cyan Hair), /m/mKev485XTR (Rabbit) | CC0 1.0 | Poly Pizza serves UUID names (`static.poly.pizza/<uuid>.glb`); renamed to `Rabbit_<variant>.glb` | 2026-12-19 |
| `assets/packs/gobkit-character-pack-vol20/` | Gobkit Free Character Pack Vol.20 | https://gobkit.com/freebies/human020/gobkit-human020-pack.zip | CC0 1.0 | Kept: `CraneOperator.glb`, `LandSurveyor.glb`, `SiteCarpenter.glb`, `Texture001.png`, `README.txt`, `LICENSE.txt` (names as shipped) | 2026-12-19 |
| `assets/packs/quaternius-ultimate-stylized-nature/` | Quaternius Ultimate Stylized Nature Pack | https://drive.google.com/drive/folders/1IV3bXHzkNvuNWFHPi4KPx-G4ghuxIuT- (folders `FBX/`, `Textures/`, bark JPGs from `glTF/`) | CC0 1.0 | Names as shipped | 2026-12-19 |
| `assets/packs/kaykit-platformer-pack-1.0-free/` | KayKit Platformer Pack 1.0 FREE | https://kaylousberg.itch.io/kaykit-platformer (upload "Free") | CC0 1.0 | `KayKit_Platformer_Pack_1.0_FREE/Assets/gltf/` kept as `gltf/`; `fbx`, `fbx(unity)`, `obj` and `Textures/` left out (duplicates); `contents.png` and `Samples/` in `_previews/` | 2026-12-19 |
| `assets/own/fan/` | Our fan | built with `source/build_fan.py` (Blender 5.2) | ours, MIT | `fan.glb` | 2026-12-19 |
| `assets/fonts/` | Fredoka (variable width and weight) | https://raw.githubusercontent.com/google/fonts/main/ofl/fredoka/ (`Fredoka[wdth,wght].ttf`, `OFL.txt`) | SIL OFL 1.1 | renamed to `Fredoka.ttf` and `Fredoka-OFL.txt` | 2026-12-21 |
| `assets/audio/` | All music and effects | built with `tools/make_audio.py` | ours, MIT (see `AUDIO_LICENSES.md`) | WAV, QOA on import | 2026-12-21 |
| `assets/own/` (birds, coin, fx, island, materials, props, sky, ui, wardrobe) | Our models, materials and images | built with `source/build_assets.py` (Blender) and in the Xogot editor; `ui/portrait/` frames are renders of the game | ours, MIT (the outfit recolour and the portraits derive from CC0 Quaternius art) | as named in the folders | 2026-12-21 |
