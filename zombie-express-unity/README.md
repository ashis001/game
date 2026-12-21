# Zombie Express: Last Train Out (Unity 6 · URP · Android first)

A top-down zombie train-defense game. You arrive at a station on an armoured train and scavenge three fuel cans. Each refuel fires the boiler, and the noise brings a horde wave. You defend the train while engine pressure builds, rescue a trapped mechanic, then board and depart. Between stations you upgrade the train, weapons and crew.

## Setup (one time)
1. Install **Unity Hub**, then **Unity 6.3 LTS** with the **Android Build Support** module (it includes OpenJDK and the SDK/NDK).
2. In Unity Hub, create a new project with the **Universal 3D** template. That gives you URP, the Input System and the correct package versions.
3. Close Unity. Copy this project's `Assets/ZombieExpress` folder into the new project's `Assets/`.
4. Open the project. On first import, `ZESetup` runs automatically. It:
   * creates `Assets/ZombieExpress/Scenes/Main.unity` (one `GameBoot` object) and adds it to Build Settings;
   * adds the particle shaders to *Always Included Shaders*;
   * sets Android to landscape, IL2CPP, ARM64 and min API 26.
   You can run it again from **Zombie Express ▸ Setup Project**.
5. Open **Main.unity** and press Play.
6. If Unity asks about the input backend, choose **Both**. The code supports the new Input System and the legacy one.

## Controls
| | Touch (Android) | Keyboard and mouse | Gamepad |
|---|---|---|---|
| Move | Left floating stick | WASD | Left stick |
| Aim and fire | Drag or hold the fire stick | Mouse and left button | Right stick and RT |
| Sprint | Sprint button | Shift | Left-stick click |
| Dodge roll | Dodge button | Space | A |
| Melee | Knife button | F | RB |
| Reload | Reload button | R | X |
| Switch weapon | Weapon panel | Q / Tab / 1–3 | Y |
| Interact (hold) | Context button | E | B |
| Medkit | Medkit button | H | — |
| Pause | Pause button | Esc | Start |

To test touch controls in the editor: **Settings ▸ Touch controls ▸ Always**.

## Code map (`Assets/ZombieExpress/Scripts`)
| Folder | What's there |
|---|---|
| `Core/` | `GameBoot` (states, world build and teardown), `GameData` (weapons, zombies, upgrades, recipes, missions), `SaveSystem` (atomic JSON plus a `.bak` copy), `GameInput`, `CameraRig` (SmoothDamp follow, trauma shake, hit-stop, URP post), `AudioKit` (procedural audio), `Fx`, `Art`, `Combat` |
| `Player/` | `PlayerController` (CharacterController, dodge, melee, stamina, aim assist), `WeaponSystem` (assault rifle, shotgun, pistol) |
| `Enemies/` | `Zombie`: walker, runner, brute, spitter, exploder, screamer, each with its own attack. `ZombieDirector`: ambient spawns, wave patterns, screamer reinforcements, acid |
| `Train/` | `Train`: path-following consist, per-car HP, visual upgrades. `TrainTurret` |
| `World/` | `StationBuilder`: the station level, lighting and a runtime NavMesh. `Interactables`: crates, fuel, action points, pickups |
| `Mission/` | `MissionDirector`: the objective flow, waves, repair, rescue, depart, results |
| `UI/` | `HUD`, `Menus` (main menu, depot tabs, settings, pause, results, defeat), `TouchControls`, `UIKit` |

## The station level
`Tools/gen_station.py` writes the level (`Resources/Data/station_layout.json` and `station_splat.png`): props, foliage, trees, lights, wires, gameplay spots, camera framing, fog and grade. `StationBuilder` in Unity and `Tools/preview_station.py` in Blender both build from those files. Colours in the data are linear; `StationLayout.Col` encodes them for Unity.

Material values live in `Editor/ze_materials.json`. After editing it, reimport `Resources/Models`.

`SourceTextures/` is the full texture library for the tools and does not ship. `Resources/Textures/` holds only what the game loads by name.

### Atmosphere
* `Shaders/ZEFoliage.shader`: every tree, bush and blade. Two-sided, alpha-clipped, instanced, with gusting wind and light through the leaves.
* `World/Atmosphere.cs`: wind global, ground mist, light shafts, dust, wind-blown leaves, headlight beams.
* Trees beside the camera are shadow-only (`"only": true` in the layout): the low sun needs them for shade, but drawing them would block the view.
* Sun, sky, fog, grade, wind and camera framing are in `lighting()` and `gameplay()` in `Tools/gen_station.py`.

## Regenerating assets (Blender 5.x, headless; run from the project root)
```bash
Z=Assets/ZombieExpress
python3 Tools/derive_textures.py                                                        # grey / weathered variants
blender -b -P Tools/build_train_assets.py -- $Z/SourceTextures $Z/Resources/Models       # add names to build only some
python3 Tools/make_fx_textures.py                                                       # leaf atlas, bark, smoke, flame, mist, shafts
Tools/loco/make.sh                                                                       # locomotive: model, paint, bake (needs Baku)
Tools/zombies/make.sh <mhpacks>                                                          # zombies: body, clothes, rot, bake, animations (needs MPFB)
blender -b -P Tools/build_foliage.py -- $Z/Resources/Models                              # grass tufts
blender -b -P Tools/build_trees.py -- $Z/Resources/Models                                # trees, bushes, carpet grass, leaf litter
python3 Tools/gen_station.py                                                            # level layout
blender -b -P Tools/preview_station.py -- preview.png day 3 -7                           # or: night; --fast for a draft; --clip=1:120 for frames
```
`Tools/convert_polyhaven.py` converts the downloaded Poly Haven models (kept outside the project, in `../ph_downloads`).

`Tools/zombies/make.sh` needs the MPFB extension in Blender and the five MakeHuman CC0 packs named in `ASSET_LICENSES.md`, unpacked together into one folder. Who each zombie is (body, clothes, wounds) is set in `Tools/zombies/cast.py`.

## Status
* `Docs/preview_day.mp4` predates the new locomotive and zombies.
* The rods and wheels are driven by `Scripts/Train/RunningGear.cs` from the model's rest pose; object names in `Tools/loco/model.js` must match.
* `Docs/preview_day.png` and `Docs/preview_night.png` are **Blender** renders of the level data, not Unity screenshots. Expect to adjust exposure in Unity.
* The C# has **not been compiled yet**: Unity isn't installed on the machine where it was written. Expect a few compile fixes on first open.
* Licenses: see `ASSET_LICENSES.md`. Two models are flagged there to check before release.
