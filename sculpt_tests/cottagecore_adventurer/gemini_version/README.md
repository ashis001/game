# Gemini's version of the Cottagecore Adventurer

Made by Gemini on 23 December 2026 from the same sheet, with only `3D_MODEL_GUIDE.md`. Four rounds on the character, two on the props. Unchanged files in `models/`.

Outline shared with the sheet (our full sculpt in brackets), measured the same way for both: front 78 % (88), side 73 % (83), back 75 % (85).

Faults: eyes inside out, so they look empty in Blender; tall pointed hat; narrow face, ears hidden; cloak closed like a sack, with dents in place of leaves; bag turned edge-on, strap not touching it, second bag missing; boots like tubes, no ankles.

Why it did not see the eyes: the guide's `snap.mjs` draws both sides of every surface, and `check_all.py` tests INSIDE OUT only on closed pieces. The eyes are open pieces.

Our own light file `models/adventurer.glb` (99,484 triangles) also lost detail: knee patches and most of the scarf hidden, fingers run together. `adventurer.blend` is right.
