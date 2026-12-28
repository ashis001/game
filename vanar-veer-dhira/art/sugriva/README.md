# Sugriva, king of the vanaras

1.82 m, a seasoned adult vanara: golden-brown fur, lion-like mane with whiskers and beard, weathered face with a light muzzle. Gold crown with a sun disc, wide collar of gold and red stones, armlets, bracers and anklets, crimson dhoti with a gold border, dark blue sash, short cape, bronze-headed mace. Original design.

- `Sugriva_game.glb`: for Godot. Skeleton, 9 face shapes, movements, one 2048 sheet. Meshes `Sugriva_Body` (37,586 triangles), `Sugriva_Face` (5,841), `Sugriva_Mace` (1,500); 44,927 in all.
- `Sugriva_rigged.blend`: the same for editing.
- Movements: Idle, Walk (1.16 m/s), Run (5.14 m/s), Talk, Cheer. The mace is its own mesh on the right hand, so the game can hide it. Cape, sash ends, front and back cloth swing.
- `src/`: `build.py` (body from `kit/vanara.py`, mane, light versions), `model.mjs` (all the royal gear), `rig.py`. Build again with `kit/make.sh art/sugriva <work folder>`.
- `renders/`: look, face close-up, faces, hands, bend, movements.

Not done or not perfect:
- No fighting movements yet; only the five in the brief.
- In the run the cape flies up high and gathers at the shoulders.
- Small dark specks in the short fur at the forehead, seen only very close.
- Fur on arms and chest is mostly painted, with few standing locks, to stay under 45,000 triangles.
- Not yet tried inside Godot or on a phone.
