# Dhira: the sculpt

Hero of Vanar Veer Dhira, sculpted from nothing with Baku (`ba` 0.7.5, headless Blender 5.3). No bought or downloaded models, and nothing from Realm of Shadows.

- `Dhira_sculpt.blend`: the full sculpt, 16 named parts, arms-out pose. Opens in Blender 5.3.
- `renders/`: front, three-quarter, side and back sheet, face, hero picture, turntable video.
- `src/`: how it is made. `model.mjs` shapes the clay, fur and clothes; `load.js` brings it into Baku; `sculpt.js` runs the brush strokes; `studio.js` sets lights and materials.

Rebuild everything (about 30 seconds): `src/final.sh <temporary folder>`, then `src/turntable.sh <same folder>`.

The light game version with skeleton, moving face and first movements is in [`rig/`](rig/README.md).
Baku note: for wide soft brushes use `topology_aware:false`; the default leaves a cross-shaped crease on grid meshes.
