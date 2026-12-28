# Asset licenses: Zombie Express, Last Train Out (Godot)

Everything the game ships is listed here. `Tools/` paths refer to the sister project `zombie-express-unity`, where those models were made. Items marked **attribution required** must be credited in the game's credits screen or store page before release.

## Made for this project (original)
| Asset | How it was made |
|---|---|
| ArmoredLocomotive | Modelled, painted and baked procedurally by `Tools/loco/` (Baku + Blender) |
| TankCar (fuel tender), Boxcar (storage), WorkshopCar, TurretCar | Modelled procedurally in Blender by `Tools/build_train_assets.py` |
| Track, Platform, Canopy, TicketBooth, SpikeBarricade, WheelsetProp | Same script |
| StationBuilding, TelegraphPole, ConcreteSlab, Rubble, Kerb, Searchlight, Litter0-2 | Same script |
| TREE_*, FOL_Bush*, FOL_Carpet*, FOL_LeafLitter, `Textures/Fx/*` | `Tools/build_trees.py`, `Tools/make_fx_textures.py` (leaf and bark scans: Poly Haven island_tree_01, CC0) |
| FOL_Tuft, FOL_TuftDry, FOL_TuftWide, FOL_TallWeed, grass_atlas | `Tools/build_foliage.py` |
| LogPile, LogJam, LumberStack, SawShed, Cabin, RailBridge, RoadBridge, Container, Factory, Chimney, Tank, Crane, Crucible, GatePost, GateBoom, Tent, Beacon, Lighthouse, Ship, Pier, Boat, Cottage | Modelled in Blender by `tools/build_places.py` |
| Engine, wind, horn, ship horn, brake, chuff, steam, turret spin-up, interface and a few other sounds | Synthesised by `tools/make_audio.py` (ship horn and fire ignition by `tools/make_sounds.py`) |
| SMG, LMG, MarksmanRifle, Revolver, PipeBomb and their icons | Modelled in Blender by `tools/make_guns.py` |
| Muzzle flash, blood, shockwave textures | `tools/make_fx.py` |
| Weapon icons `w_*.png` | Rendered from the weapon models |
| `UI/portrait.png` | Rendered from the Survivor model by a Blender script |

## CC0 / public domain (no attribution needed)
| Asset | Source |
|---|---|
| Survivor (Hero) body, clothes, hair | MakeHuman / MPFB CC0 packs; vest, backpack, scarf and pads made for this project |
| Survivor animations | Poly Pizza `Btfn3G5Xv4` (Quaternius) |
| AssaultRifle, Pistol, Shotgun | Poly Pizza `Bgvuu4CUMV`, `J3i9KDQ3kt`, `ZmPTnh7njL` |
| ShippingContainer, SupplyBox | Poly Pizza `dQXRtm5GbO`, `ykZ23x9d6p` |
| Locomotive (unused alternative) | Poly Pizza `WY84FHug9s` |
| Zombie bodies, skins, clothes, hair (ZombieWorker, Old, Woman, Runner, Brute, Spitter, Exploder, Screamer) | MakeHuman / MPFB and its CC0 packs: system assets, skins02, suits01, shirts01, pants01 (files.makehumancommunity.org) |
| BarrelLarge | KayKit Dungeon Remastered (Kay Lousberg) |
| PH_* models (barrel, crates, road barrier, chain-link fence, searchlight, street lamp, utility box, grass, jerrycan, dead trunk, mossy rocks, tool chest) | Poly Haven |
| Textures: aerial_grass_rock, forrest_ground_01, gravel_floor_02, brown_mud_leaves_01, concrete, asphalt, rust, corrugated_iron, wood | Poly Haven |
| PH2_* props, other FOL_* plants, `Textures/Impostors/*` (renders of Poly Haven trees) | Poly Haven |
| Textures: metal_plate_02, rust_coarse_01, weathered_planks, rusty_corrugated_iron, red_brick_03, plastered_stone_wall, cracked_concrete, concrete_floor_damaged_01, grass_ground, forest_ground_04, gravel_stones, leaf_scattered_gravel, and the variants `Tools/derive_textures.py` makes from them | Poly Haven |

### Recorded sound and music, cut by `tools/make_sounds.py`. Every page below is marked CC0 on opengameart.org/content/
| Files in `audio/` | Page |
|---|---|
| audio: ar*, pistol*, shotgun*, turret | OpenGameArt.org, `the-free-firearm-sound-library` |
| audio: reload | OpenGameArt.org, `gun-reload-sounds` |
| audio: reload_pistol | OpenGameArt.org, `handgun-reload-sound-effect` |
| audio: reload_shotgun, shotgun racking | OpenGameArt.org, `shotgun-reload-sound-effects` |
| audio: growl*, zdeath*, zhit*, part of scream | OpenGameArt.org, `zombies-sound-pack` |
| audio: scream, part of boss | OpenGameArt.org, `zombie-noises-and-moans` |
| audio: moan* | OpenGameArt.org, `(file `undead-moans.zip`)` |
| audio: brute*, boss | OpenGameArt.org, `monster-sound-effects-pack` |
| audio: hit, crit, saw, woodbreak, repair, search, crank, genstart, gate, match, pickup, fuel, splash, click, dry, part of slam and explode | OpenGameArt.org, `100-cc0-sfx` |
| audio: explode, slam, low end of the guns | OpenGameArt.org, `25-cc0-bang-firework-sfx` |
| audio: splat* | OpenGameArt.org, `2-wooden-squish-splatter-sequences` |
| audio: soft*, stone* | OpenGameArt.org, `fantozzis-footsteps-grasssand-stone` |
| audio: fire, part of ignite | OpenGameArt.org, `fire-crackling` |
| audio: music_calm | OpenGameArt.org, `ambient-horror-track-01` |
| audio: music_combat | OpenGameArt.org, `horror-atmosphere (Juhani Junkala)` |
| audio: music_menu | OpenGameArt.org, `zombies-march` |
| audio: music_finale | OpenGameArt.org, `last-fight-dead-z-pandemic` |
| audio: music_end | OpenGameArt.org, `the-end-dead-z-pandemic` |

## Attribution required
| Asset | License | Credit line |
|---|---|---|
| Zombie animations except Run (taken from ZombieRealistic, kept in `SourceModels/`) | CC BY 4.0 | "Zombie" by bachosoftdesign, via Poly Pizza (`xqEzosAVYX`) |
| Warehouse, WaterTower, FuelTank, Sandbags, PoliceCar, BaggageCart, Trolley, CoalTender | CC BY 4.0 (Polyfork) | "3D models from polyfork.dev" |
| UI icons (`ui/icons/*.png`, except `w_*.png`) | CC BY 3.0 | "Icons by Lorc, Delapouite and contributors, game-icons.net" |

## Open-source licenses
| Asset | License |
|---|---|
| PineTree1, PineTree2, DeadTree, Rock, Bush | MIT (see the original repo's `LICENSE_repo_MIT.txt` in the Godot project) |
| Bebas Neue, Oswald fonts | SIL Open Font License 1.1 (license texts are next to the fonts) |
