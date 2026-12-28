# Jambavan, king of the bears

Very old, huge, gentle and wise: 2.15 m to the top of the skull (about 2.27 m with the crown). Dark-brown shaggy fur, silver on muzzle, brows, beard and chest, a pale crescent on the chest, small amber eyes. Old gold crown of lotus petals, wooden and gold beads with a sun pendant, deep-green shawl with a woven border, ochre waist cloth with pleats, tooled leather belt with a lotus-and-moon buckle, a pouch of healing herbs, arm, wrist, ankle and ear rings, and a gnarled staff topped with a carved lotus.

| File | What it is |
|---|---|
| `Jambavan_game.glb` | for the game: meshes `Jambavan_Body`, `Jambavan_Face`, prop `Jambavan_Staff`, one 2048 sheet |
| `Jambavan_rigged.blend` | the same in Blender |
| `renders/` | `Jambavan_look.png`, `Jambavan_moves.png`, `Jambavan_faces.png` |
| `src/` | `model.mjs` (clothes and staff, sculpted), `build.py`, `rig.py`, `moves_extra.py` (his short, heavy walk) |

Triangles: 43,042 in total (Body 32,299, Face 8,961, Staff 1,782). Body and fur come from `kit/bear.py` and `kit/bear.mjs`.

Movements (30 pictures a second): Idle 142 (loop), Walk 35 (loop, ground speed 0.70 m/s), Talk 142 (loop), Cheer 47.

Face shapes: BlinkLeft, BlinkRight, EyesWide, MouthOpen, MouthO, Smile, Sad, BrowUp, Angry.

Hanging parts with their own bones: beard (Beard1 to 3), back end of the shawl (ShawlA, ShawlB). The staff is its own mesh on `RightHandProp`.

Build again: `art/kit/make.sh art/jambavan <work folder>`

Not done: no run, fight or sitting movements; no voice shapes beyond MouthOpen and MouthO; not yet tried inside Godot or on a phone.
