# Character kit

How every character of Vanar Veer Dhira is built, so they share one skeleton, one look and one set of movements.
The two approved models set the bar: look at `../dhira/renders/`, `../dhira/rig/renders/` and `../krodhasura/renders/` before starting. Rich layered detail, warm painted colours, living faces. Flat, plain or low-poly looking work is rejected.

Looks for each character: [BRIEFS.md](BRIEFS.md). Sculpting craft, recipes, faults and cures: [`3D_MODEL_GUIDE.md`](../../../3D_MODEL_GUIDE.md) at the top of the game folder. Its toolkit is here as `sculpt.mjs`. Skeleton and movements, once part of that guide: [MAKE_IT_MOVE.md](MAKE_IT_MOVE.md).

## A character folder

```
art/<name>/
  src/name.txt        the name used for all objects, e.g. Sugriva
  src/clips.txt       movements, e.g. Idle,Walk,Talk,Cheer
  src/size.txt        sheet size when it is not 2048
  src/model.mjs       clothes, armour, hair, ornaments, sculpted with sculpt.mjs (optional)
  src/build.py        stage 1: makes the H_ and L_ parts, ends with parts.save(W+'/1_parts.blend')
  src/rig.py          stage 3: skeleton, weights, face shapes, ends with rig.finish(W+'/3_rigged.blend')
  src/moves_extra.py  this character's own movements (optional)
  renders/            front, three-quarter, side, back; face close-up; faces; movements
  README.md           what it is, triangles, movements, what is not done
  <Name>_game.glb, <Name>_rigged.blend     written by make.sh
```

`kit/make.sh art/<name> <work folder> [all|paint|rig] [clip,clip]` runs all stages, checks, and exports. Naming clips makes only those and skips the export. Work files (blend stages, logs, test pictures) go in your scratch work folder, never in the project.

## The stages

1. **Parts.** `H_<x>` = detailed part, used only for its looks. `L_<x>` = light part that goes into the game. Bodies come ready made: `human.py` (men, women, demons), `vanara.py` (from Dhira), `bear.py`. Clothes and gear: sculpt with `sculpt.mjs`, bring in with `parts.load_sculpt(folder)`, make the light version with `quad` (cloth that bends), `fewer` (rigid things), `locks` (hair, fur), `lathe`, `grid`. Say where each light part takes its looks from with `parts.tag(o, ['H_..'], uv=..)`. Give metal the `Gold`, `Metal` or `Iron` material: the sheet carries metal too.
2. **Paint.** `bake.py`, no work needed. Cloth that comes out duller than the sculpt: `tag(.., gain=1.3)`.
3. **Skeleton.** `skeleton.Rig(name, J, hold=..)`; add your own bones with `bone`, hanging things with `chain` (they swing by themselves); `create()`; one weight rule per part (`skin`, `hands`, `feet`, `legs`, `rigid`, `near`, `locks`, `hang`, `cape`); `merge([...], 'Body')`, `merge([...], 'Face')`, `prop(..)` for things held; `finish(path)`.
4. **Movements.** `moves.py` has Idle, Walk, Run, Talk, Namaste, Bless, Cheer, Guard, Strike, Hit, Yield for every body. Numbers are written in Dhira's size and fitted. `hold` is `none`, `staff`, `spear`, `cane`, `onehand`, `shield` (weapon right, shield left) or `bow` (left hand). Facts for the movements go to `Rig(.., arm_out=.03, stance=1.1, angry=.3, smile=0, tempo=1)`: hands further from a wide body, wider feet, resting mood, speed.

`J`, the joints (metres, facing -Y, left side = +X): `spine` 7 points (hips start, spine, chest, upper chest, neck, head, crown), `CL SH EL WR` collar to wrist, `HP KN AN ball toeEnd` hip to toe end, `aF pN aS` directions of the fingers, out of the palm, and towards the thumb side, `fingers` 4 lists of 5 points (palm start, knuckle, two joints, tip), `thumb` 4 points, `EYE ER` eye centre and radius, optional `ear` (2 points), `hairTop` (2 points), `tail` (points), `palm`, `chest_out`. Dhira's own numbers are in `../dhira/rig/src/joints.json`.

Real height matters, all characters stand together: Dhira 1.46 m.

## Worked example and test pictures

`example/src/` sends Dhira through the whole kit: read its `build.py` and `rig.py` first.
Pictures to judge by, one sheet each: `kit/gpu.sh <Blender> -b <work>/3_rigged.blend -P kit/test_poses.py -- <out.png> look` (then `face`, `hands`, `bend`; `hide=Staff` hides a prop). Movements: `film.py`, see its first lines.
Dhira's own scripts in `../dhira/rig/src/` show the finer tricks: the face laid out in rings with eyelids and lips that part (`1_light_mesh.py`), and the face shapes (`3_skeleton.py`).

## Borrowed movements

`borrow.py` plays 89 free CC0 human movements (sword combos, block, shield, roll, knock-back, slide, jumps, climb, death, sitting, talking) on any of our bodies. List: `python3 borrow.py`. Use: in `src/moves_extra.py`, `from borrow import *` then `borrow('Roll','Roll',P,clip)`. Look at the pictures afterwards: long props can pass through the floor.
Clips that contain falling or dying are for ordinary soldiers only, never for the Ramayan's figures.

## Rules

- **Pictures and paint go through the queue:** `kit/gpu.sh <blender command>`. Only two may run at once on this Mac; a third runs out of graphics memory and leaves black or missing pictures without any error. `make.sh` already does this. While shaping, use small pictures (300 to 400 pixels, 8 samples), and look at one sheet with several views instead of many files.
- **Never more than 4 Blender processes of your own at once.** Other helpers are working on the same Mac.
- **Your files only:** your character folder, your scratch folder, and the kit file you were told you own. Need a change in another kit file? Work around it in your own folder and report it.
- No git commands that change anything, no downloads, no installs, nothing outside the project and your scratch folder. Leave the clients' folders, other games and other people's processes alone. Stop only processes you started, by their id.
- Delete only files you made, one by one or with a guarded path (`"${W:?}/name"`).
- Everything original: shapes, patterns and armour are our own. Copy no existing game, film, television show or artist.

## Respect

Shri Ram, Sita Mata, Lakshman ji and Hanuman ji are worshipped. They are shown calm, kind, strong and beautiful, fully and modestly dressed, never hurt, afraid, angry at the viewer or comical; they get no Strike, Guard, Hit or Yield movement. Dhira must never be mistaken for Hanuman ji, nor any soldier or villager. Demons have fantasy skin (slate blue, copper, moss green, ash violet) and features that suggest no real people. No blood anywhere.

## Finished means

- `make.sh` ends with weights good and every movement `pass`.
- You looked at pictures of: all four sides; the face close up; blink, smile, talk, sad and angry faces; open hand, half closed and fist; one deep bend (squat or arm up); and three moments of every movement. Every fault you saw is fixed or written in the README.
- Inside the budget: 45,000 triangles and a 2048 sheet for a named figure, 14,000 and 1024 for a soldier or villager who appears in crowds.
- The folder holds everything in the list above, with `renders/<Name>_look.png` (four sides and face) and `renders/<Name>_moves.png`.
