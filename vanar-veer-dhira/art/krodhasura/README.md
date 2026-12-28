# Krodhasura, the Blood-Iron Warlord: the sculpt

Boss of Vanar Veer Dhira, built from the concept sheet in `reference/sheet.png` with `3D_MODEL_GUIDE.md`. No bought or downloaded models. Look approved on 22 December 2026.

- `Krodhasura_sculpt.blend`: the full sculpt in named parts, posed as on the sheet. 4.65 m to the tip of the crown. Opens in Blender 5.3.
- `renders/`: sheet comparisons (front and back), all sides, close-ups, turning video.
- `src/`: how it is made. `krodhasura.mjs` is the demon; the other files are the guide's toolkit.

Rebuild from `src`: `./make.sh krodhasura.mjs kro final <folder>`, then `./turntable.sh kro <folder>`.

**Three arms:** the front view, back view and black outline on the sheet all show two right arms (mace above, sword below) and one left arm (corrupted), so the model has three.

Not made: the "Phase 2" roaring head with lava cracks, the smoke round the left arm, the embers on the mace, a light version for phones, the skeleton and animations.
