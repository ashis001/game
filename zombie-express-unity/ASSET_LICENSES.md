# Asset licenses: Zombie Express, Last Train Out (Unity)

Everything in `Assets/ZombieExpress/Resources` is listed here. Items marked **attribution required** must be credited in the game's credits screen or store page before release.

## Made for this project (original)
| Asset | How it was made |
|---|---|
| ArmoredLocomotive | Modelled, painted and baked procedurally by `Tools/loco/` (Baku + Blender) |
| TankCar (fuel tender), Boxcar (storage), WorkshopCar, TurretCar | Modelled procedurally in Blender by `Tools/build_train_assets.py` |
| Track, Platform, Canopy, TicketBooth, SpikeBarricade, WheelsetProp | Same script |
| StationBuilding, TelegraphPole, ConcreteSlab, Rubble, Kerb, Searchlight, Litter0-2 | Same script |
| TREE_*, FOL_Bush*, FOL_Carpet*, FOL_LeafLitter, `Textures/Fx/*` | `Tools/build_trees.py`, `Tools/make_fx_textures.py` (leaf and bark scans: Poly Haven island_tree_01, CC0) |
| FOL_Tuft, FOL_TuftDry, FOL_TuftWide, FOL_TallWeed, grass_atlas | `Tools/build_foliage.py` |
| All sound effects and both music loops | Synthesised at runtime by `Scripts/Core/AudioKit.cs` (no audio files) |
| Particle textures, UI panels, circles, rounded rects | Generated at runtime by `Scripts/Core/Art.cs` |
| `UI/portrait.png` | Rendered from the Survivor model by a Blender script |

## CC0 / public domain (no attribution needed)
| Asset | Source |
|---|---|
| Survivor (rigged, ~24 animations) | Poly Pizza `Btfn3G5Xv4` (Quaternius) |
| AssaultRifle, Pistol, Shotgun | Poly Pizza `Bgvuu4CUMV`, `J3i9KDQ3kt`, `ZmPTnh7njL` |
| ShippingContainer, SupplyBox | Poly Pizza `dQXRtm5GbO`, `ykZ23x9d6p` |
| Locomotive (unused alternative) | Poly Pizza `WY84FHug9s` |
| Zombie bodies, skins, clothes, hair (ZombieWorker, Old, Woman, Runner, Brute, Spitter, Exploder, Screamer) | MakeHuman / MPFB and its CC0 packs: system assets, skins02, suits01, shirts01, pants01 (files.makehumancommunity.org) |
| BarrelLarge | KayKit Dungeon Remastered (Kay Lousberg) |
| PH_* models (barrel, crates, road barrier, chain-link fence, searchlight, street lamp, utility box, grass, jerrycan, dead trunk, mossy rocks, tool chest) | Poly Haven |
| Textures: aerial_grass_rock, forrest_ground_01, gravel_floor_02, brown_mud_leaves_01, concrete, asphalt, rust, corrugated_iron, wood | Poly Haven |
| PH2_* props, other FOL_* plants, `Textures/Impostors/*` (renders of Poly Haven trees) | Poly Haven |
| Textures: metal_plate_02, rust_coarse_01, weathered_planks, rusty_corrugated_iron, red_brick_03, plastered_stone_wall, cracked_concrete, concrete_floor_damaged_01, grass_ground, forest_ground_04, gravel_stones, leaf_scattered_gravel, and the variants `Tools/derive_textures.py` makes from them | Poly Haven |

## Attribution required
| Asset | License | Credit line |
|---|---|---|
| Zombie animations except Run (taken from ZombieRealistic, kept in `SourceModels/`) | CC BY 4.0 | Poly Pizza `xqEzosAVYX`: credit the author shown on that page |
| Warehouse, WaterTower, FuelTank, Sandbags, PoliceCar, BaggageCart, Trolley, CoalTender | CC BY 4.0 (Polyfork) | "3D models from polyfork.dev" |
| UI icons (`Resources/UI/Icons/*.png`) | CC BY 3.0 | "Icons by Lorc, Delapouite and contributors, game-icons.net" |

## Open-source licenses
| Asset | License |
|---|---|
| PineTree1, PineTree2, DeadTree, Rock, Bush | MIT (see the original repo's `LICENSE_repo_MIT.txt` in the Godot project) |
| Bebas Neue, Oswald fonts | SIL Open Font License 1.1 (license texts are next to the fonts) |

## Check before release
| Asset | Status |
|---|---|
| ZombieHorde | **Source not recorded.** No longer used by the game; kept in `SourceModels/` only. Do not ship it. |
| DeadOak | Provided by you (`dead_oak_unibody_rigged.glb`). Confirm you have the rights to it. |
