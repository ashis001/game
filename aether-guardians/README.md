# Aether Guardians: Tower Under Siege

Original 3D isometric hero tower-defence for Android (Godot 4.7), inspired by the hero-defence genre.
Defend the Aether Spire at the centre of a futuristic city by deploying six original heroes against
three invading factions over 25 campaign waves, plus Endless Siege.

## Run
- Desktop: open the folder in Godot 4.7 and press Play.
- Android: `Godot --headless --path . --export-debug "Android" builds/android/AetherGuardians.apk`, then `adb install -r builds/android/AetherGuardians.apk`.

## Controls (phone)
Tap a hero card, then tap the city to deploy (green ring = valid). Drag to pan, pinch to zoom, twist to rotate (limited).
Tap a deployed hero for upgrade / targeting / move. Tap a glowing card (or ULTIMATE) to fire the ultimate.

## Content
- Heroes (high-poly, rigged, 30k tris each, built by `art/blender/heroes.py`): Aether, Aegis, Tempest, Nexus, Silkstrike, Skyblade.
- Factions (`art/blender/enemies.py`): Null Legion, Void Dominion, Crimson Marauders. 5 units + 1 boss each.
- Sectors: Neon District, Harbor Rift, Skyline Heights, Spire Core. Boss waves 6, 12, 18 and 25.

## Code map
| System | File |
|---|---|
| GameManager (menus, flow) | `scripts/game_manager.gd` |
| Battle (spatial queries, boss intro, results) | `scripts/battle.gd` |
| WaveManager / EnemySpawner | `scripts/systems/wave_manager.gd`, `enemy_spawner.gd` |
| HeroManager + deployment | `scripts/systems/hero_manager.gd` |
| Hero combat + abilities | `scripts/entities/hero.gd` |
| Enemy AI + bosses | `scripts/entities/enemy.gd` |
| Projectiles (pooled) / DamageSystem | `scripts/combat/` |
| ResourceManager / Save / Audio | `scripts/systems/` |
| CameraController | `scripts/systems/camera_rig.gd` |
| UI (HUD, world overlay, kit) | `scripts/ui/` |
| City, roads, AStar paths | `scripts/world/city.gd` |

## Testing hooks
- `AG_FRESH=1` resets the save.
- `AG_AUTO=1 AG_SPEED=4` runs the battle on autopilot with a log.
- `AG_SHOTS="3,10" AG_SHOT_DIR=/path` saves screenshots.
- `Godot --headless --path . -s res://tools/check_all.gd` parse-checks all scripts.
