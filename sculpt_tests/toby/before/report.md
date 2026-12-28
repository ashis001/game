# Toby (Age 23) — 3D Model Report

## What was made
One high-poly, smooth, detailed still 3D model of **Toby (age 23)** in a relaxed standing pose inspired by Figures 1 and 2 of `toby_sheet.png` (without the backpack):
- **Pose**: relaxed forward-facing stance matching Figure 1 — right arm bent with open welcoming palm, left arm hanging relaxed with gently curled fingers, feet slightly turned outward (~8.5°).
- **Scale & orientation**: `0.651 x 1.678 x 0.424 m` in glTF (`final/toby.glb`, Y-up, facing `+Z`), grounded at `y = 0.000`. Source model built in Z-up, front `-Y` at `k = 0.003 m/px` matching Figure 1 & Figure 3.
- **Parts (19 parts, 160,017 triangles in `final/toby.glb`, 4.0 MB)**:
  - **Head, face, eyes, teeth, tongue, eyebrows**: smooth SDF-sculpted youthful round-oval head with rosy cheeks, rounded button nose, ears with outer rim/hollow/lobe, large glossy brown eyes with amber rim/pupil/catchlights, thick rounded brows, open friendly smile with curved white upper teeth and pink tongue.
  - **Hair (`HairCap` + `Hair`)**: sculpted inner hair cap plus layered wavy grooved ribbon-curls covering crown, swept forehead crest, temples, sideburns, behind ears, and nape.
  - **Inner tee & lime-green hoodie**: white crew-neck inner t-shirt collar visible inside the hoodie V-opening; oversized lime-green fleece hoodie (`#B0E45E`) with dropped shoulders, chunky double-layer hood draped down the back, puffed trapezoid kangaroo pocket, vertical-ribbed waistband hem, two cylindrical off-white drawstrings with metal grommets, and ballooned sleeves ending in cool-white ribbed wrist cuffs.
  - **Hands**: smooth 5-finger Pixar hands (`Hands`), right palm open & welcoming emerging cleanly from the ribbed cuff, left hand hanging relaxed with curled fingers.
  - **Joggers & ankles**: baggy off-white jogger sweatpants (`#ECECE9`) with soft folds, puffy gathered calves, snug cool-white ribbed ankle cuffs, and warm peach ankles peeking above the sneakers.
  - **Sneakers**: chunky lime-and-white low-top sneakers with thick flat white rubber cupsole & groove seam, white toe vamp, lime mudguard, diagonal white side stripe, padded white collar, white heel tab, lime tongue, and 3 pairs of raised criss-cross white flat shoelaces.

## Tools used
Followed `3D_MODEL_GUIDE.md` (Path 2, character sheet) using only tools already installed on the machine:
- **Shape authoring**: toolkit unpacked from `3D_MODEL_GUIDE.md` (`kit.mjs` SDF clay + surface nets + Bezier ribbon curls + `hand()`), Node.js v25.4.0 (`src/toby.mjs`).
- **Rendering & shaders**: **Baku (`ba` 0.7.5 / Cycles)** via `src/make.sh`, `src/load.js` (AgX Medium High Contrast, SSS skin, woven cloth, hair strands, glossy eyes), `src/shoot.js`, and `work/render_final.js` for the individual delivered PNGs.
- **GLB export & reduction**: `src/web.mjs` (quadric edge collapse to 160,017 triangles with `--keep` on hero parts).
- **Verification**: `trace.py`, `colours.py`, `check_all.py`, `parts.py test`, and `snap.mjs` across 5 look-loop rounds (`work/r1` through `work/r5` plus `work/final_build`).

## Verification summary (`final/toby.glb`)
- `GROUND`: lowest point `-0.000`, Y-up (`ok`)
- `DEAD TRIANGLES`: `0` (`ok`)
- `INSIDE OUT`: `0` (`ok`)
- `BACK TO FRONT`: `0` (`ok`)
- `TWICE`: `0` (`ok`)
- `FLOATING`: `0` (`ok`)
- `NO COLOUR`: every part has vertex colours (`ok`)
- `SHOULDER left/right` & `HAND left/right`: `ok`
- Note: `check_all.py` prints a false-positive `NOSE` warning for one front-crest hair curl sitting inside its heuristic face-center height box (`0.87..0.97` of total height); the nose itself is part of the continuous `Head` surface.
- `check_all.py` also notes an open edge at the base of the neck hidden inside `InnerTee`.
- `snap.mjs` inspection confirms zero bright-pink back faces on the reduced 160k-triangle `.glb`.
- `colours.py` measured `hoodie`, `pocket`, `pants`, `hair`, `skin`, and `shoe_lime` within tolerance (`ok`); `cheek` blush was boosted toward `#DF8A64` and reads slightly softer than the painted sheet under Cycles AgX lighting.

## What still differs from `toby_sheet.png`
1. **Hair curl flow & silhouette**: The individual locks are sculpted wavy grooved ribbons sitting snugly on the cap, which reads slightly more layered/tiled and less airy/swoopy than the hand-rendered loose S-spirals on the sheet, especially on the back crown.
2. **Side-profile eye & jaw softness**: In `side.png`, the profile eye sits deeper inside the socket behind the brow/cheek curve compared with Figure 3's larger protruding painted side eye, and the nose tip reads slightly sharper in straight profile.
3. **Kangaroo pocket & waistband transition**: The pocket bottom edge and hoodie ribbed waistband read slightly crisper/deeper-shaded than the soft fuzzy fleece seam on the sheet.
4. **Right hand & sleeve pose**: Figure 1's right forearm bends forward slightly with open fingers held together; the model matches this pose well from the front, though from the pure side view (`side.png`) the raised arm overlaps the torso rather than hanging straight down as in Figure 3 (which depicts both arms hanging).
5. **Material contrast in Cycles vs. illustration**: The sheet's fleece hoodie has fine fuzzy pilling/sub-millimetre fuzz and soft cream ambient fill; Cycles uses woven bump + sheen on vertex colours, producing slightly smoother edges and crisper contact shadows.
6. **Sneaker sole/stripe rounding**: The diagonal white side stripe and white toe-box border follow vertex colours on a dense grid rather than UV-mapped leather panels, so transitions are very slightly soft close up.
7. **Not included (as requested)**: Figure 4's walking pose, the backpack, and the four alternate expression heads on the right side of the sheet were not modelled.
