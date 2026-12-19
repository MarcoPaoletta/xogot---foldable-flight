# Foldable Flight: assets in the project

Setup of 2026-12-19. Every pack is CC0, plus our own fan. **No Kenney, no Meshy, anywhere.** Licenses per pack in `THIRD_PARTY_NOTICES.md` and in each pack folder. Measurements were taken with Blender 5.2 headless on the files in this repo (glTF/FBX import, rest pose or first frame, Blender Z up = Godot Y up). Verify each scale once in Xogot after import and log it in `docs/BUILD_NOTES.md`.

## What is in

| Folder | What | Count | Source |
| :-- | :-- | --: | :-- |
| `assets/packs/quaternius-plush-rabbits/` | The 5 Quaternius plush rabbit variants (GLB, rigged, 30 clips each) | 5 | Poly Pizza, links in its `LICENSE.txt` |
| `assets/packs/gobkit-character-pack-vol20/` | The 3 chosen specialists only, plus the shared `Texture001.png`, the pack `README.txt` and `LICENSE.txt` | 3 | https://gobkit.com/freebies (`gobkit-human020-pack.zip`) |
| `assets/packs/quaternius-ultimate-stylized-nature/` | All 63 FBX models, 16 textures | 63 | Official Quaternius Drive folder (see its `LICENSE.txt`) |
| `assets/packs/kaykit-platformer-pack-1.0-free/` | Free tier, glTF only (370 models: neutral plus blue, green, red, yellow), `License.txt`; previews in `_previews/` (ignored by Godot) | 370 | https://kaylousberg.itch.io/kaykit-platformer |
| `assets/own/fan/` | Our fan: `fan.glb`, preview, README; Blender source in `source/` (ignored by Godot) | 1 | Made by Letta Corporation |
| `assets/own/coin/` | Empty: the coin is built by the builder (see below) | 0 | |

The contact sheet of Marco's decision named "the two KayKit packs" of sheet 4: they are the same KayKit Platformer Pack (one card shows the contents, the other a sample scene). There is no second KayKit pack to download.

## Cast

| Role (GDD Section 3) | File | Notes |
| :-- | :-- | :-- |
| **Biscuit** (hero, boy) | `quaternius-plush-rabbits/Rabbit_Blond.glb` | Golden tousled hair, dark green jacket. Add the navy aviator cap with goggles (GDD). |
| **Mochi** (sweetheart, girl) | `quaternius-plush-rabbits/Rabbit_Pigtails.glb` | Mint pigtails. Jacket to lavender, big pink bow (GDD). |
| Spare variants | `Rabbit_Grey.glb`, `Rabbit_CyanHair.glb`, `Rabbit.glb` (no hair) | Not in the cast; available for crowd or credits. |
| **Rivet**, specialist level 1 | `gobkit-character-pack-vol20/CraneOperator.glb` | Yellow hard hat, lime hi vis shirt, ear defenders. Matches Concept 10 left. |
| **Ruler**, specialist level 2 | `gobkit-character-pack-vol20/LandSurveyor.glb` | Orange helmet, yellow and orange vest, holds a measuring staff. Concept 10 center. |
| **Skye**, specialist level 3 | `gobkit-character-pack-vol20/SiteCarpenter.glb` | Blue helmet, blue shirt with yellow braces, hammer. Concept 10 right. |

Not copied from Gobkit Vol.20: SitePainter (the painter is excluded by Marco), SiteBricklayer, SiteWelder, SiteEngineer, SiteForeman. They are in the same zip if ever needed.

### Character measurements

| File | Height | Width x depth | Origin | Tris | Meshes |
| :-- | --: | :-- | :-- | --: | :-- |
| `Rabbit_Blond.glb` | 3.930 | 2.263 x 2.305 | feet (min Y -0.005) | 5,522 | `Rabbit`, `Eyes`, `Hair` |
| `Rabbit_Pigtails.glb` | 3.930 | 2.908 x 2.305 | feet | 5,843 | `Rabbit`, `Eyes`, `Hair` |
| `Rabbit_Grey.glb` | 3.930 | 2.263 x 2.327 | feet | 5,089 | `Rabbit`, `Eyes`, `Hair` |
| `Rabbit_CyanHair.glb` | 3.930 | 2.263 x 2.326 | feet | 2,767 | `Rabbit`, `Eyes`, `Hair` |
| `Rabbit.glb` | 3.930 | 2.263 x 2.305 | feet | 2,282 | `Rabbit`, `Eyes` |
| `CraneOperator.glb` | 0.155 | 0.138 x 0.107 | feet (min Y -0.001) | 3,724 | `CraneOperator` |
| `LandSurveyor.glb` | 0.154 | 0.139 x 0.112 | feet | 3,372 | `LandSurveyor` |
| `SiteCarpenter.glb` | 0.153 | 0.165 x 0.131 | feet | 3,150 | `SiteCarpenter` |

Units are glTF units (metres in Godot). The rabbits are huge (armature scale 100) and the Gobkit workers are tiny (armature scale 0.01): **scale on the instance, never on the source file.**

**Suggested scales** (GDD: workers about 1.3 times the rabbit height):

| Target | Rabbit scale | Worker scale |
| :-- | --: | --: |
| Rabbit 1.0 m, worker 1.3 m | 0.2545 | 8.45 (CraneOperator), 8.46 (LandSurveyor), 8.48 (SiteCarpenter) |
| Rabbit 0.8 m, worker 1.04 m | 0.2036 | 6.76 |

Pick one in the first import against the fan (1.01 m diameter at scale 1) and the KayKit pad (2 m) and log it.

### Animations

* **Rabbits** (all 5 share the skeleton `CharacterArmature` and 30 clips, names as `CharacterArmature|...|<Clip>`): Idle, Walk, Run, Jump, Jump_Idle, Jump_Land, Wave, Yes, No, Duck, HitReact, Death, Punch, Sword, Idle_Holding, Walk_Holding, Run_Holding, Sitting_Start, Sitting_Idle, Sitting_Eating, Sitting_End, Chop_Start, Chop_Loop, Chop_End, Pan_Start, Pan_Loop, Pan_End, Assembly_Start, Assembly_Loop, Assembly_End. There is **no Cheer**: use Yes or Jump for cheering, Wave for the reunion, Sitting_Idle for riding the plane, Idle_Holding for carrying the paper.
* **Gobkit workers** (one skeleton shared by the whole pack, 7 clips @ 30 fps): Idle, Walk, Run, Death, Hit, Attack, Special. Special is **wave** for CraneOperator and LandSurveyor and **cheer** for SiteCarpenter. Loop Idle, Walk and Run in the import settings (Advanced Import, clip, Loop Mode Linear).

### Recolor structure (checked on import of the files)

* **Rabbits:** one material `AtlasMaterial` over a shared texture atlas (embedded image named `Sushi_Atlas.png`). Hair is a separate mesh (`Hair`), so the hair can get its own override material; the jacket and body share the atlas, so a jacket recolor means a duplicated atlas PNG with the jacket area repainted, or a hue shift on that UV area. Log the method used.
* **Gobkit:** one material and one baked texture per model (plus the shared `Texture001.png` atlas).

**Known import noise (measured on the setup import, Godot 4.8):** each Gobkit GLB prints 13 times `ERROR: glTF import: Sparse indices buffer view size did not exactly match the expected size.` (39 lines, the only errors of the import). It is harmless: loaded headless after the import, each worker has 1 mesh with the expected triangles and its `AnimationPlayer` with all 7 clips, and the rabbits, the fan and the nature FBX load clean. Do not try to fix the files.

## Nature: Quaternius Ultimate Stylized Nature (FBX)

63 models, all in `FBX/`: BirchTree 1 to 5, MapleTree 1 to 5 (red autumn leaves), NormalTree 1 to 5, PineTree 1 to 5, PalmTree 1 to 5, DeadTree 1 to 10, Bush, Bush_Flowers, Bush_Large, Bush_Large_Flowers, Bush_Small, Bush_Small_Flowers, Flower_1, Flower_2, Flower_1_Clump to Flower_5_Clump, Grass_Small, Grass_Large, Grass_Large_Extruded, Plant_1, Plant_2, Plant_Flowers, Petals_1 to 4, Rock_1 to 5.

**The FBX files carry material names but no texture paths.** Godot imports them with empty materials: build one material per name below (alpha scissor for every *Leaves*, *Flowers* and *Grass* texture, cull disabled on leaves) and assign them in the import settings or on the instances.

| Material name in the FBX | Texture in `Textures/` |
| :-- | :-- |
| `BirchTree_Bark` | `BirchTree_Bark.jpg` |
| `BirchTree_Leaves` | `BirchTree_Leaves.png` (yellow) |
| `MapleTree_Bark` | `MapleTree_Bark.jpg` |
| `MapleTree_Leaves` | `MapleTree_Leaves.png` (red) or `MapleTree_Leaves_BW.png` (grey, tint it pink or lilac for the far island) |
| `NormalTree_Bark` | `NormalTree_Bark.jpg` |
| `NormalTree_Leaves` | `NormalTree_Leaves.png` (green) |
| `PineTree_Bark` | `PineTree_Bark.jpg` |
| `PineTree_Leaves` | `PineTree_Leaves.png` |
| `PalmTree_Trunk` | `PalmTree_Trunk.jpg` |
| `PalmTree_Leaves` | `PalmTree_Leaves.png` |
| `Bush_Leaves` | `Bush_Leaves.png` (green) |
| `Flowers` | `Flowers.png` (four flowers and two leaves on one atlas) |
| `Grass` | `Grass.png` (vertical gradient) |
| `Rock` | `Rocks.png` |
| (none) | `Leaves_BW.png`: a white leaf mask to tint any foliage |

`Grass_Large.fbx` has no material at all: give it the `Grass` material.

**Measured sizes (metres, Blender FBX import at scale 1; confirm Godot's FBX import gives the same):**

| Model | H | W x D | Tris |
| :-- | --: | :-- | --: |
| BirchTree_1 / 2 / 3 / 4 / 5 | 5.45 / 7.57 / 5.75 / 4.22 / 5.52 | about 3 x 2.5 | 3.6k to 7.7k |
| MapleTree_1 / 2 / 3 / 4 / 5 | 6.64 / 6.71 / 6.99 / 3.60 / 7.28 | 6 to 9 wide | 1.3k to 6.7k |
| NormalTree_1 / 2 / 3 / 4 / 5 | 6.87 / 6.56 / 5.28 / 5.10 / 2.98 | 3 to 5.7 wide | 2.2k to 8.5k |
| PineTree_1 / 2 / 3 / 4 / 5 | 4.50 / 6.91 / 2.35 / 4.49 / 4.30 | 1.8 to 4.8 wide | 0.8k to 2.7k |
| PalmTree_1 to 5 | 1.80 to 5.28 | 3.5 to 5.6 wide | 0.26k to 0.47k |
| DeadTree_1 to 10 | 2.60 to 7.13 | | 0.8k to 5.3k |
| Bush, Bush_Flowers | 0.69, 0.76 | 1.09 x 1.05 | 400, 478 |
| Bush_Large(_Flowers), Bush_Small(_Flowers) | 1.22 to 1.26, 0.78 to 0.82 | 1.9 x 0.75 | 190 to 402 |
| Flower_1 / Flower_2 / Flower_N_Clump | 0.49 / 0.36 / 0.45 to 0.67 | | 34 to 620 |
| Grass_Small / Grass_Large / Grass_Large_Extruded | 0.39 / 0.49 / 0.51 | | 58 / 108 / 516 |
| Plant_1 / Plant_2 / Plant_Flowers | 0.69 / 0.55 / 1.18 | 1.2 to 1.5 | 160 to 420 |
| Petals_1 to 4 | 0.16 to 0.63 | | 6 to 90 |
| Rock_1 / 2 / 3 / 4 / 5 | 1.08 / 1.13 / 1.31 / 2.15 / 1.70 | 0.7 to 1.3 | 202 to 712 |

Performance (GDD Section 19): the big trees reach 8.5k tris each; use them as a few hero trees, fill with PineTree_5, PalmTree and bushes, and MultiMesh grass and flowers.

**Not downloaded on purpose** (all on the same Drive folder, `Textures/`): `BirchTree_Bark.png` (23 MB), `MapleTree_Bark.png` (22 MB), `NormalTree_Bark.png` (21 MB), `PineTree_Bark.png` (15 MB), `PalmTree_Trunk.png` (21 MB) and the normal maps `BirchTree_Bark_Normal.png`, `MapleTree_Bark_Normal.png`, `NormalTree_Bark_Normal.png`, `PineTree_Bark_Normal.png` (19 to 23 MB each), `PalmTree_Trunk_Normal.png` (9 MB). The 2K JPG bark textures in `Textures/` are the same art at a mobile friendly size. Anonymous downloads of that folder answer "Quota exceeded"; if a normal map is ever wanted, download it on the Mac from https://drive.google.com/drive/folders/19URsLKhVHqEiiTOG37NM-ypJrEb9HgOI while signed in to Google.

## Props: KayKit Platformer Pack 1.0, free tier (glTF)

`gltf/neutral/` (38 models) plus 83 models in each color folder `gltf/blue/`, `green/`, `red/`, `yellow/` (names end in `_<color>`). One shared material `platformer` over `platformer_texture.png` per folder. Measured: 1 unit per grid cell (`platform_1x1x1` is 1 x 1 x 1 m, `platform_2x2x1` is 2 x 2 x 1 m).

Useful for this game:

* **Shop pads:** `platform_2x2x1_<color>` (2 m square, GDD asks 1.8 m: scale 0.9), `platform_decorative_*`, `button_base_<color>`, `spring_pad_<color>`, `platform_arrow_2x2x1_<color>`.
* **Signs:** `sign`, `signage_arrow_stand_<color>`, `signage_arrow_wall_<color>`, `signage_arrows_left/right`, `flag_A/B/C_<color>`.
* **Rewards and dressing:** `star_<color>`, `heart_<color>`, `diamond_<color>`, `hoop_<color>`, `railing_*`, `floor_wood_*`, `pillar_*`, `structure_A/B/C`, `cone`, `ball`.
* **No coin** in the pack (see below).

The pack mixes in color by folder: paper rows mint and butter yellow, specialists lilac, fan coral (GDD Section 11) are tints on top of these, so prefer `neutral` or retint `platformer_texture.png` copies.

## Our fan

`assets/own/fan/fan.glb`: 3 meshes, 3,064 tris. `Cage` (mint `Fan_Cage`), `Blades` (cream `Fan_Blades`, origin on the spin axis), `Hub` (coral `Fan_Hub`, child of `Blades`). Diameter 1.012 m, depth 0.272 m, origin at the fan centre. Wind comes out toward +Z in Godot; blades spin around the local Z of `Blades`. Full notes and the GDScript one liner in `assets/own/fan/README.md`. For the "giant fan" of the GDD, scale the instance (for example 3 to 4 m across at level 0, growing per level).

## Coin: to build

No chosen pack has a coin. GDD Section 17 decides it: our own beveled disc with a folded paper plane emblem (gold with a heart), copper, silver and gold, under 300 tris, built by the builder in the Xogot Modeler or by code, saved in `assets/own/coin/` or as `scenes/props/coin.tscn`. Never a bare cylinder.

## Not provided at setup (the builder adds them, GDD Sections 14 and 15)

* **Font:** one OFL Google Font (Fredoka, Baloo 2 or Nunito Black), license beside it in `assets/fonts/`.
* **Audio:** CC0 or CC-BY music and SFX, logged in `docs/AUDIO_LICENSES.md` and `THIRD_PARTY_NOTICES.md`. Never Kenney.

## Pending downloads

None. Every pack named in the GDD is in the repo.
