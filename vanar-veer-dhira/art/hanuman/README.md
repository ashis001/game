# Hanuman ji

1.95 m, powerful, calm and devoted. Short golden-orange fur, noble face with kind, steady eyes, a vermilion mark on the forehead, long tail raised in a high curve. Tall tiered gold mukut, necklace, long rudraksha garland, sacred thread, armlets, bracelets, anklets and earrings, red-orange dhoti with a gold border, long red upper cloth over his left shoulder, golden gada. Shown with respect: he is never hurt and never loses, so there is no Hit and no Yield.

- `Hanuman_game.glb`: for Godot. Skeleton, 9 face shapes, movements, one 2048 sheet. Meshes `Hanuman_Body`, `Hanuman_Face`, `Hanuman_Gada`; 44,684 triangles in all.
- `Hanuman_rigged.blend`: the same for editing.
- Movements: Idle and Walk (1.03 m/s, gada resting on his right shoulder), Namaste (gada in the bend of his arm), Kneel (down on one knee, gada standing beside him, palms joined, head bowed; holds the last frame).
- The gada is its own mesh on `RightHandProp`; that bone also moves it out of the hand in Namaste and Kneel.
- `src/`: `build.py` (body from `kit/vanara.py`, hair, light versions), `model.mjs` (ornaments, cloths, gada), `rig.py`, `moves_extra.py` (his own way of carrying, bowing and kneeling). Build again with `kit/make.sh art/hanuman <work folder>`.
- `renders/`: look, face close-up, faces, hands, bend, movements.

Not done or not perfect:
- No flying, leaping, carrying or fighting movements yet; only the four in the brief. The upper cloth was tuned for calm movement and must be checked again when faster ones are added.
- Fur on body and face is mostly painted, with standing locks only on the outline, to stay under 45,000 triangles.
- Dark notches at the upper edge of the bracers, seen from behind; fingers pass slightly into each other when the palms are joined, seen only close up.
- Not yet tried inside Godot or on a phone.
