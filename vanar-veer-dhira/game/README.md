# Vanar Veer Dhira: the game (Godot 4.7.2)

Level 1, First Watch. Play: `/Applications/Godot.app/Contents/MacOS/Godot --path .`

Controls: left thumb moves, right thumb looks, buttons Attack, Dodge, Block, Jump, Leap, Weapons, FPP/TPP. Keyboard: W A S D, F, Shift, Q, Space, E, B, V; drag the mouse to look.

Gameplay: three fights (the last is the cave troll). Raiders drop coins and experience; every level up gives one of three powers; each fight ends with a treasure chest; coins buy and improve weapons; clay pots hide coins; the Leap fills up with hits.

- `bag.gd` saved coins, level, weapons, powers and ALL prices and strengths; `loot.gd` coins, mangoes, chests, pots; `menu.gd` power cards and weapon shop; `icon.gd` button pictures.
- `raid.gd` the fights, rewards, effects and sounds; `foe.gd` the raiders; `dhira.gd` the player and both cameras; `hud.gd` touch controls; `fight_bot.gd` a test player using the same touch buttons.
- `ridge.gd` shape of the land; `level1.gd` light, plants, tower, huts; `story.gd` and `autoplay.gd` the chariot scene, kept for the story (`-- at=tower`).
- `tools/make_loot.py` (coin, chest, pot, mango, weapons), `tools/make_sounds.py` (own reward sounds), `tools/paint_troll.py` (repaints the CC0 troll, plain skin kept beside it): all our own work.
- Checks: `tools/check.sh` (each part of the level at the same time, plus a player who must lose), `tools/check.sh full` (whole level, about 100 s). Tests never touch the player's save.
- Story rules: the conch stays silent in level 1, so it is not a weapon; no mace for Dhira (Hanuman ji's sign); no blood, raiders burn away into light.

## Movement, entrances, camera and sound (22 December 2026)
- Physics engine: Jolt (`project.godot`). `raid.chunks()` makes real pieces of clay, earth or stone that fall, roll and vanish after about 4 s (at most 46 at once).
- Jump (`dhira.gd`, `_vault_*`): staff into the ground, push, legs up, a backward turn with one spin, staff whirl, landing. The Leap power starts the same way. `wind.gd` makes the air ribbons and leaves.
- Entrances (`entry.gd`): one short film per kind (`_hound`, `_soldier`, `_lizard`, `_shaman`, `_troll`), made of `shot(seconds, step)` calls: build-up, arrival, close look with the name, view over Dhira's shoulder that becomes the play camera. `view()` keeps the lens out of boulders. Shown the first time a kind appears; a tap skips it. A new enemy needs a line in `WHO`, its own film function and a line in the `match` of `foe()`; its short arrival for later waves is in `foe.gd` `_enter`.
- Ember hound: `tools/paint_hound.py` paints fur and glow, `gaze.gd` turns the head to its target over any clip, `_hunt` in `foe.gd` makes it circle and leap. Fire and ground cracks: `blaze.gd`, pictures from `tools/paint_fire.py`. Trap: a CPUParticles3D with explosiveness below 1 draws particles that have not started in black; use 1.0, or `preprocess` for a lasting fire.
- Layer 16 holds the true size of boulders and trunks for cameras only.
- `tools/clips.gd` photographs every demon clip. Test player options: `skipfilms` (taps through entrances), `nopics`; it prints seconds of film and frames with the camera inside something (must be 0).
- First person: the camera sits on the chest and only forearms, hands, hips, legs and staff are drawn (`assets/characters/Dhira_chest.res`). After changing Dhira's model make it again: `godot --headless --path . -- bake fpp`.
- Sound: recordings and their sources are listed in `../SOUNDS.md`; `tools/cut_sounds.py` then `tools/make_sounds.py` build them. Each demon kind has its own voice (`voice()` in `foe.gd`, one call at a time). In `sfx.gd`, `LEVEL` is the loudness that shall be heard; `loud.gd` holds the measured loudness of each file and is written by `tools/make_sounds.py`. A limiter keeps the output under -1.5 dB.
- Pictures of the jump: `tools/poses.sh` (or `tools/poses.sh fpp`). Trap in GDScript: an `else` after a one-line `if a: x; if b: y` belongs to the inner `if`.

## Level 2, The Deep Jungle (23 December 2026)

Opens from the win card of level 1 ("Into the jungle"), or by itself once level 1 is won (`Bag.stage` 2). Scene `level2.tscn`.

- `wild.gd` the endless land as pure numbers (places, trails, height) from one seed. `Ridge.wild` switches every height question to it.
- `grow.gd` builds one 32 m square on a helper thread; `level2.gd` plants it, one per frame, and removes far ones. `flora.gd` makes trees, palms, bananas, bamboo, vines; ferns and broad leaves are the CC0 scans.
- `room.gd` what stands in a place: camp, treasure glade, mango grove, lotus pool, old stones. `hunt.gd` camps, ambushes, Gilu as guide, growing difficulty (every fourth camp has a big one).
- `chart.gd` round map top right; `atlas.gd` big map (tap the small one, or M).
- Shadows of the giant trees come from simple hidden shapes (`Flora.shadow_of`); real crowns in the shadow pass halve the speed.
- Leaves between the camera and Dhira are cut away in `jungle_leaf.gdshader` (globals `hero`, `lens`).

Checks: `tools/tour.sh` pictures; `tools/camps.sh` camps 1 to 4; `tools/check_trails.gd` trails in 60 jungles; `tools/check_save.gd` saving; `-- shots=x cost` drawing cost. Test player: `res://level2.tscn -- play=<folder> camps=5 secs=500 seed=7 skipfilms`.


### Level 2 look (v2, natural)
- The first jungle was judged too bright and poor quality. Do not go back to `fresh` recolouring, green ambient light or a lawn-like floor.
- Own surfaces, so level 1 keeps its look: `jungle_leaf`, `jungle_bark`, `jungle_ground`. They ignore the engine's ambient light and use the global `amb`, which level2.gd sets every frame.
- Vertex COLOR.r of leaves = baked soft shadow, COLOR.g = 0 for petals. Ground COLOR.b = darkness under trees.
- `tools/paint_natural.py` paints the leaves, bumps and fallen leaves; `tools/light_scan.py` makes light copies of scans.
- The 3D picture shrinks by itself (down to about 0.6) when the speed stays under 38 fps.
- Movies record at the project's base size and ignore `--resolution`. For 1080p put viewport 1920x1080 and stretch scale 1.5 in a temporary `override.cfg`, then take it away.

### FPP fights
- Enemies keep `Foe.room()` (body length in front plus 1 m) from Dhira, only in FPP: `Raid._elbow_room`, the beasts' leap, the brute's charge and Dhira's own dash all use it.
- The view tilts to keep a near enemy's head in the picture when no finger turns it, and turns gently to the enemy while striking.
- Rings, stars, coins, life bars and the staff shrink or fade near the camera.
- `tools/eye.sh` plays camps 1 to 4 in FPP and prints "enemy in the face" frames (a bone nearer than 0.5 m); it should stay near 0. `tools/film.sh` records in 1080p.

## Finishing moves

`scripts/finish.gd` (class Finish, `raid.finish`) plays the end of an enemy. When: the last enemy of a wave, always the big ones, else at most one every 6 s (`REST`), only after a blow by hand from close by. All other enemies fall in their own way (`Foe._fall`: flip, spin, drop, roll, the shaman's own fire, stone breaking).

- Moves: slam, kick (on the planted pole), launch (up and struck down in the air), bat (a leaping beast struck away); `MOVES` says who gets which. Troll and brute have a short film each.
- During a move `d.acting` is true: Dhira cannot be hurt, the others wait, the buttons fade out.
- FPP: the camera stays on the chest and only turns; no flips and no "launch". The two big ones use the film camera.
- Look: `tools/moves.sh soldier:slam,hound:bat [fpp] [step=5] [full]` makes picture sheets in `shots/moves`. Film: `tools/film.sh out.avi res://level2.tscn -- shots=none movie out=DIR finish=soldier:slam,fpp:on,hound:bat`.
- Trap: a glowing Decal also paints far trees blue on the Mobile renderer. Ground has `layers = 3`, decals `cull_mask = 2`.

### Level 2 look (v3, smooth and painted, 24 December 2026)
- Leaves, grass and ground use our own painted pictures: `python3 tools/paint_soft.py` writes `assets/jungle/soft_*.png`. After it, turn mipmaps on for new files and import again.
- Tree kinds are in `flora.gd` (`TREES` with their form: height, trunk thickness, limbs, clouds; `SMALL`; `BUSHES`). The user wants many kinds: thin, small, leaning, tall; only the banyan is fat and it is rare. Not everything green: gold, copper, pink and dry trees stand between.
- Wind: `breeze.gd` starts a long soft gust every 10 to 15 s. Trees lean slowly, hold and ease back; the user called a quicker version "like earthquake", so nothing in `sway.gdshaderinc` may be fast. Trunk, crown, vines and shadow bend together through `shaders/sway.gdshaderinc` (global `wind`). Leaves fall from the real treetops (`shaders/falling.gdshader`), never from Dhira's spin.
- `-- shots=none windshow` films the wind with a still camera. Leaf sounds: `tools/make_leaves.py`.
### Demon life
- `life.gd` gives every demon breathing, blinking, looking, a jaw that moves with its voice, and springs for tails, ears and wings. Rigs are built in `../art/demon_army/src/` (`make.sh`).

## How demons attack (foe.gd)
- Each kind has several blows: `ART` (slow wind-up until, moments of hitting, start, sort). A blow = wind-up that hangs (`LEAD`), cut at the recorded speed (`PACE`), a step that ends at `MEET` metres from Dhira, short stop on contact, follow-through and `REST` (time to strike back). Combos only from level 2 or a later fight.
- `arc.gd` light track of the weapon (`EDGE`: far and near end of the blade in the bone's space). `flinch.gd` + `Dhira_hurt.res` (made by `tools/make_hurt.gd`, source `art/dhira/rig/src/hurt_moves.py`): Dhira doubles over; "over" and "horn" blows of the two giants throw Dhira down, 1.6 s, nobody hits meanwhile; never in FPP.
- `life.gd` turns the legs to the real walking direction; `STRIDE` = speed at which the feet do not slide. Measure with `tools/hits.gd`.
- Look: `tools/blows.sh soldier:Cut1,troll:Slam step=5` -> `shots/blows`. Film: `tools/film.sh out.avi res://level2.tscn -- shots=none cost_ movie blows=...`.
- Trap: a CPUParticles3D with a dark or solid colour draws a black dot until all particles have started: use `explosiveness = 1.0` for bursts.

## Android APK (24 December 2026)

- `tools/apk.sh` builds `builds/android/VanarVeerDhira.apk` (about 267 MB, arm64, package `org.vanarveerdhira.game`, 0.1.0, Godot's test key). Google Play needs an .aab and a private key instead.
- `scripts/phone.gd` (autoload Phone): draws the 3D picture at most 900 lines high, lowers it when slow, handles the Back button, saves when the player leaves.
- Tested on an Android emulator only: both levels, one full jungle camp, touch, weapons, Back, saving. The jungle ran at about 14 frames a second there; speed on a real phone is unknown.
- Traps: frame pacing must stay off (all-black screen). No `filter_linear_mipmap_anisotropic` with `repeat_enable` in shaders (the surface vanishes on the emulator); use a -0.7 bias. Level 1 ground uses two layered textures (`level1.gd` `layers()`); all pictures in one stack need the same size and import settings.
- Textures are GPU-compressed (mode 2): video memory fell from about 440 to 245 MB. A full re-import takes about 10 minutes.
- A Gradle build with the true 4.7.2 template failed once; the reason was not read.

## Boss endings and the one-take film (24 December 2026)

- Giants (troll, minotaur) always get their finishing film. If the last blow is the Leap, lightning or fire, the giant goes to state "spent" (staggers, takes no blows) until `finish.can_end()` allows the film; after 4 s it falls the ordinary way.
- One take from the boss into level 2: `tools/film.sh out.avi res://level1.tscn -- play=DIR nopics fight=2 goon camps=1 secs=100`.
