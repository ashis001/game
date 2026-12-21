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
| Medkit | H | D-pad up |
| Pause | Esc | Start |
| Skip a scene | Hold Space | Hold B |

On a touch screen: left thumb moves, right thumb aims and fires.

## How the infected think
- **Director** (`scripts/director.gd`): measures stress, then runs build up, peak, fade and rest, as in Left 4 Dead. Nothing new spawns during the rest. A hidden rank (0.7 to 1.6) eases off or pushes harder.
- **Senses** (`scripts/zombie.gd`): a view cone, hearing, packs that tell each other, and a search of the last place they saw you before giving up. A quiet strike from behind kills at once.
- **Horde**: goes for the train or for you, and tears at any barricade in its way. Barricades cost 4 wood at the marked spots.
- **Combat**: centred shots hit the head, shotguns can take a leg, walkers can grab.
- **Between waves**: 16 seconds to resupply at the workshop car. Drops favour what you lack; rare power-ups last 20 seconds on the ground.

## Rebuilding
- `tools/build_mac.sh [icon.icns]` makes the Mac app (Apple silicon). It uses the installed Godot program as the engine because the official Mac export template is not on this Mac. It is signed for this Mac only, not for sale or sharing.
- `tools/gen_levels.py` lays out the four places beyond the station (`data/*`); `tools/build_places.py` models their buildings in Blender.
- `tools/make_sounds.py` cuts the recorded sounds; `tools/make_audio.py` makes the synthesised ones (run it first, it writes some of the same names); `tools/make_fx.py` makes the effect textures.
- `tools/character/` builds the survivor in Blender. It needs the MakeHuman packs (makehuman_system_assets, pants01, shirts01) unpacked first.

## Testing
`Godot --path . -- --bot=ui` checks menus and controls; `--bot=rules` checks each zombie and director rule; `--bot=play:0` (to 5) plays a mission, `--bot=rookie:0` plays it badly; `--bot=tour:1` photographs a place; `--bot=end` shows the ending; `--bot=perf:0` (to 5) measures frame times. Tests use their own save file.
