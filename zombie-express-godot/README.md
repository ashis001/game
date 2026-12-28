# Zombie Express: Last Train Out

Godot 4.7.2 project. Open `project.godot` in Godot, or play `builds/Zombie Express.app`.

Six missions in five places along one railway line, from Kestrel Station to the sea, with an ending. Each stop has its own job (fuel, log jams, survivors, generators, signal fires); every job done wakes another wave. Level up to learn nine skills, upgrade the train, earn up to three stars per stop.

| Action | Keyboard and mouse | Gamepad |
|---|---|---|
| Move / sprint | WASD / Shift | Left stick / press it |
| Aim / fire | Mouse / left button | Right stick / RT |
| Steady aim | Right button | LT |
| Dodge | Space | B |
| Use (hold) | E | A |
| Reload | R | X |
| Switch gun | Q or 1, 2, 3 | Y |
| Melee, shove off a grab | F | Press right stick |
| Crouch (quiet, harder to see) | C | LB |
| Pipe bomb | G | RB |
| Medkit | H | D-pad up |
| Pause | Esc | Start |
| Skip a scene | Hold Space | Hold B |

Keys can be changed in Settings. On a touch screen: left thumb moves, right thumb aims and fires.

## What else is in it
- **Armory**: seven guns, three slots (`Defs.W`; `slot`, `level` and `cost` decide where and when). Models: `tools/make_guns.py`.
- **Pipe bombs** (`scripts/bomb.gd`): everything that is not huge runs to the beeping.
- **Hints** (`scripts/coach.gd`), **medals** (`scripts/feats.gd`), **daily run** (`Run.start(date)`). All local; nothing goes online.
- **Settings**: difficulty, keys, display and button size, vibration, flashes, frame limit. "Keep it smooth" lowers sharpness when frames run late.
- `store/`: listing, privacy policy and pictures, as drafts.

## How the infected think
- **Director** (`scripts/director.gd`): measures stress, then runs build up, peak, fade and rest, as in Left 4 Dead. Nothing new spawns during the rest. A hidden rank (0.7 to 1.6) eases off or pushes harder.
- **Senses** (`scripts/zombie.gd`): a view cone, hearing, packs that tell each other, and a search of the last place they saw you before giving up. A quiet strike from behind kills at once.
- **Horde**: goes for the train or for you, and tears at any barricade in its way. Barricades cost 4 wood at the marked spots.
- **Combat**: centred shots hit the head, shotguns can take a leg, walkers can grab.
- **Between waves**: 16 seconds to resupply at the workshop car. Drops favour what you lack; rare power-ups last 20 seconds on the ground.

## The endless line

`scripts/run.gd` builds every stop from the run's seed: place, day or night, job, special rules, cover, job sites, packs, radio lines and difficulty. Every fifth stop has a boss. Damage to the train carries over, one of three upgrades is chosen after each stop, and the run is saved between stops.

## How the survivor moves

`scripts/rig.gd` keeps a weight-bearing foot where it landed and takes small steps when the body turns on the spot. `scripts/anim.gd` changes between walk and run without losing step. Bodies are simulated 60 times a second and drawn between those steps (`shown()` in `player.gd`, `_process` in `zombie.gd`), so anything that follows the player on screen should use `shown()`.

## Android

- Test build: `Godot --headless --path . --export-debug Android builds/android/ZombieExpress.apk`, then `adb install -r` it.
- Google Play file: `tools/build_play.sh` (needs an upload key, not made yet; never run so far). The test build is about 177 MB, under Play's 200 MB base limit. Keep new model textures VRAM-compressed (`compress/mode=2`) or it grows back.
- Frame pacing is off: with it on, the game froze on a black screen in the emulator. Phones use a plain texture filter, because the sharper one goes past the 16 sampler slots some drivers allow.

## Rebuilding
- `tools/build_mac.sh [icon.icns]` makes the Mac app (Apple silicon). It uses the installed Godot program as the engine because the official Mac export template is not on this Mac. It is signed for this Mac only, not for sale or sharing.
- `tools/gen_levels.py` lays out the four places beyond the station (`data/*`); `tools/build_places.py` models their buildings in Blender.
- `tools/make_sounds.py` cuts the recorded sounds; `tools/make_audio.py` makes the synthesised ones (run it first, it writes some of the same names); `tools/make_fx.py` makes the effect textures.
- `tools/character/` builds the survivor in Blender. It needs the MakeHuman packs (makehuman_system_assets, pants01, shirts01) unpacked first.

## Testing
`Godot --path . -- --bot=ui` checks menus and controls; `--bot=rules` checks each zombie and director rule; `--bot=play:0` (to 5) plays a mission, `--bot=rookie:0` plays it badly; `--bot=tour:1` photographs a place; `--bot=end` shows the ending; `--bot=perf:0` (to 5) measures frame times. Tests use their own save file.

Newer modes: `endless:<seed>` (`STOP=<n>` starts further on, `ROOKIE=1` plays badly), `gen:<first stop>` checks that generated stops can be played, `move` measures foot sliding and judder, `resume` checks saving a run, `kit` checks guns, bombs, medals, keys and the daily run, `pages` photographs every menu, `boom` an explosion in steps (add `--fixed-fps 60`), `store:<mission>` the store pictures.
