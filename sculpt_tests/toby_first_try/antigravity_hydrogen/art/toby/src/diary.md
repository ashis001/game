# Toby: Sculpt Diary

Model: `toby.mjs` (Path 2, from `toby_sheet.png`, high-poly Pixar-style cartoon).
Target: `final/toby.glb` + views (`front.png`, `side.png`, `back.png`, `three_quarter.png`, `face.png`) + `final/report.md`.

## Round Log

### ROUND 9 (Watch_2 inspection & face polish)
- **part: Sneaker laces (`Laces`) & toe-vamp bridge (`Shoes`)**
  - SEE: `Laces` bunched at `z=0.175` on top of the ankle collar (`light_shoes.png`, `check_all.py`) instead of along the tongue; white toe-vamp merged directly into white tongue without green separator.
  - WHY: `push(shoeLocal, [lx,ly,0.22], 0.004)` followed 3D gradient sideways onto the tall ankle collar wall; `vampD` overlapped `tongue` white zone.
  - CHANGE: Raycast `Laces` strictly vertically `-Z` onto `shoeLocal` (`onShoe(lx,ly,off)`) so all 3 X-laces sit cleanly on the tongue; pull `vampD` forward (`y=-0.145, ry=0.048`) so a crisp lime-green bridge separates toe vamp from tongue/laces.
- **part: Hoodie front V-collar**
  - SEE: White t-shirt exposed too low in front without folded green hoodie collar lapels framing it (`light_match0.png`).
  - WHY: `hoodieSdf` subtracted the neck-hole cone AFTER `hoodDrapeSdf`, eating away the front hood collar lapels.
  - CHANGE: Apply `hoodDrapeSdf` AFTER the torso neck-hole cutout so the folded V-collar wraps cleanly over the lower front of `Shirt`.
- **part: Side curl tips & chestnut tone**
  - SEE: A couple of pinched triangular curl tips above the ear (`light_face_side.png`), hair slightly orange-warm (`colours.py`).
  - CHANGE: Raise minimum curl tip radius (`0.38`) and sink side curls `-0.012` into `HairMass`; tune chestnut palette (`#9e6e4e` / `#68442e` / `#c89672`).

### ROUND 8 (Zero check_all faults, watch_1 side-by-side inspection)
- **part: Sneaker laces, sole height & colour panels (`view0_row5_col1`, `view1_row5_col1`)**
  - SEE: Laces still buried inside `instep`; sole too tall (`4.8 cm` vs `3.6 cm`); upper painted solid white above `z=0.118` instead of green eyestays + green tongue top; heel collar lacks dip under ankle.
  - CHANGE: Use `push(shoeLocal, [lx,ly,0.28], 0.005)` so all 3 X-laces sit cleanly outside; lower sole to `0.036 m`, carve collar ankle dip, paint green eyestay/tongue-tip and white vamp/stripe/collar.
- **part: Eyes, mouth orange glow & front hair (`view0_row1_col1`, `view0_row2_col1`)**
  - SEE: Eyes ~25% smaller than `fig1`; orange SSS glow around lower lip; smooth gap above front fringe curls.
  - CHANGE: Enlarge `ER=0.036` & `eyeOpen` (`rx=0.0305`), thicken `Brows` (`r=0.0165`), add recessed dark `Clay` `MouthBack` inside mouth & remove orange lip tint, add 4 front-center pompadour curls and round curl ends (`min 0.30`).
- **part: Hood front V-collar & right hand (`view0_row2_col1`, `view0_row3_col1`)**
  - SEE: White t-shirt looks like a high turtleneck in front of the green hood lapels; right hand ~10% small; pocket corners slightly boxy.
  - CHANGE: Sweep hood front lapels cleanly over the shirt base into a front V at `z=1.145`, lower shirt rim slightly (`z=1.186`), enlarge hands (`HS=0.0355`), and bevel kangaroo pocket top corners.

### ROUND 7 (Closed hood fix + colour tune)
- **part: White shirt chest poke-through & Shirt HOLE**
  - SEE: Small white square poking through green hoodie chest between drawstrings (`light_match0.png`, `light_sides.png`); `HOLE in Shirt` at `+z 1.24`.
  - WHY: `Shirt` lower cone radius `0.090` at `y=-0.022` reached `y=-0.112` in front of `Hoodie` chest (`y=-0.104`).
  - CHANGE: Shrink `Shirt` lower cone radius to `0.068` (safely behind hoodie) and expand `Shirt` box `+z` to `1.26`.
- **part: Sneaker laces buried in tongue**
  - SEE: `light_shoes.png` shows clean white tongue with zero laces visible.
  - WHY: `tongue` cone top reached `z=0.116..0.164` while `Laces` sat at `z=0.114..0.162`.
  - CHANGE: Slim `tongue` radius (`0.026->0.028`, lower by `6 mm`) and raise `Laces` `+0.010 m` above tongue surface.
- **part: Eyes, smile lip tint & hood collar height**
  - SEE: Eyes slightly small vs `fig1`, orange tint on lower lip rim (`light_face.png`), back hood rises too high behind neck (`light_match1.png`).
  - CHANGE: Enlarge `ER=0.0335` & eye opening (`rx=0.0285`), soften `lip` tint (`0.06`) with deeper interior cavity `#2a0d0c`, widen folded hood collar horizontally (`x=±0.145`) and lower back hood top (`z=1.185`).
- **part: Hair temple width & side curl smoothness**
  - SEE: `match0` shows hair `MISSING 4.9 cm` at upper temples (`z=1.54, x=±0.18`); `light_face_side.png` shows a few stubby curl ends.
  - CHANGE: Widen `HairMass` temple puffs (`x=±0.132, rx=0.064`), add lush side-temple S-curls, and soften curl end tapers (`pow(sin, 0.5)`).

### ROUND 6 (Light mode + 90k reduction + parts.py + check_all)
- **part: Back hood hole & clipped top**
  - SEE: Giant dark vertical hole down the back of the hood (`light_sides.png` back view) and clipped top rim (`light_face_side.png`).
  - WHY: `hoodHole` carved through the back of `backHood` and `Hoodie` box stopped at `y=0.24` (`HOLE in Hoodie`).
  - CHANGE: Enlarge `Hoodie` box (`y=0.30, z=1.36`) and `Ankles` box (`z=0.26`); remove `hoodHole` from back of hood, drape closed solid hood cleanly against upper back (`z=1.04..1.23`) with center fold & seam.
- **part: Sneaker laces & toe placement**
  - SEE: `light_shoes.png` shows the sloped instep completely burying all 3 criss-cross laces; `match0`/`match1` show shoes slightly short/narrow (`6.8 cm`).
  - WHY: `instep` top surface (`z=0.12..0.15`) sat higher than `Laces` (`z=0.10..0.148`).
  - CHANGE: Recess a shallow tongue/lace channel on `instep` and raise `Laces` by `+0.016 m` with 3 bold X-crossings; shift `AN_R/L` to `±0.124` and extend toe dome slightly forward.
- **part: Hair chestnut tone & side curls, shirt collar dots, pocket notches**
  - SEE: `colours.py` shows hair slightly too warm/orange (`b` needs lift for chestnut); side curls in `light_face_side.png` have short stub ends; tiny dots on `Shirt` collar edge (`light_face.png`); deep vertical notches on `pocketEntry`.
  - CHANGE: Tune chestnut hair (`#8f5e42` / `#5e3a26` / `#b68160`), lengthen & flatten side curls (`flat:0.72`), smooth `Shirt` collar clear of neck, soften `pocketEntry` depth (`y+0.118`), and widen hoodie hem slightly (`0.184`).

### ROUND 5 (Full clothed check via pictures + parts.py + colours.py)
- **part: Colours (hair & skin)**
  - SEE: `colours.py` reports hair too dark (`#754428` vs sheet `#c88b5e`), skin slightly pale/grey (`#d0b29d` vs sheet `#f0ac86`).
  - CHANGE: Lift hair palette (`#a86842` / `#6c3d22` / `#cf8d60`) and warm up skin (`#efb28d` / `#cf8762` / blush `#e5785d`).
- **part: Ears & raised right hand**
  - SEE: `parts.py` shows `right ear` / `left ear` at 54%/47% (too tucked in) and `right hand` at 63% (too close to torso); left hand fingers near thigh.
  - COMPARED: `fig1` ears reach `x=±0.176`; raised right hand sits at `x=-0.23..0.28`.
  - CHANGE: Move `earC` out to `x=0.150` (`earRoot` anchored at `0.105`) with flared normal; move `WR_R` out to `[-0.228,-0.115,0.975]`, `EL_R` to `[-0.252,-0.028,0.865]`, `HS=0.033`.
- **part: Hair profile & smoothness**
  - SEE: `light_face_side.png` & `27_hair_profile_v1.png` show lumpy curl bumps on side, front pompadour short by ~2.5 cm, back crown slightly high.
  - CHANGE: Push front pompadour curls forward to `y=-0.180`, soften `HairMass` bumpiness, increase hero curl ribbon coverage and smoothness (`seg`/`nv`).
- **part: Sneakers (`25_right_shoe_v0`, `34_shoe_side_v1`) & Joggers**
  - SEE: Missing sloped 40° instep/lace bridge (`34_shoe_side_v1.png`), ball-like tongue, only 1 visible lace bar (`light_shoes.png`); `Joggers` lacked knee/seam lines.
  - CHANGE: Rebuild `shoeLocal` with sloped instep wedge + tucked tongue + 3 criss-cross X-laces + side panel seam; align `AN_R/L` to `±0.120` with `12°` turn; add vertical side seam & knee folds on `Joggers`.
- **part: Shirt collar, brows, mouth & unified Hoodie+Hood**
  - SEE: Jagged rim on `Shirt` collar (`light_face.png`), thin brows, orange lip bleed at mouth corners, `Hood` stuck on back like a ball (`light_back_hood.png`), `SHOULDER` fault in `check_all.py` (hoodie top < 0.72*Hh), 4 `HOLE` box clips.
  - CHANGE: Thicken `Shirt` rim & refine grid; thicken `Brows` (`r=0.0135`); restrict dark mouth paint inside cavity; merge `Hood` + `Hoodie` into one sculpted SDF with back seam/folds; enlarge all 4 clipped bounding boxes.

### ROUND 4 (First full clothed model in light mode)
- **part: Hoodie torso & wrist cuts**
  - SEE: Huge rectangular bite missing on Toby's left side of hoodie (`light_match0.png`, `light_sides.png`) and jagged step on right shoulder (`light_match1.png`).
  - WHY: `cutWrist` was applied across the entire `x<-0.12` / `x>0.12` half-space instead of locally near the wrist, slicing off the torso & shoulder; also 6 bounding boxes had `HOLE` clips.
  - CHANGE: Restrict `cutWrist` to `< 0.085 m` around each wrist center and enlarge all 6 bounding boxes so zero `HOLE` occurs.
- **part: Shirt & hood collar**
  - SEE: Green circular dot poking through middle of white t-shirt chest (`light_face.png`, `light_match0.png`).
  - WHY: `Hood` `frontRim` cone reached `y=-0.078` at `z=1.148` where `Shirt` chest bulged to `-0.082`.
  - CHANGE: Pull `Hood` front V-collar slightly forward (`y=-0.095, z=1.140`) over `Shirt`, widen collar opening cleanly.
- **part: Curly hair**
  - SEE: Separated shiny sausage tubes with gaps showing scalp (`light_face.png`, `light_face_side.png`, `light_back_hood.png`), straight forehead hairline step, and long tentacle-like sideburns hanging past the chin.
  - COMPARED: `fig1` & `fig3_side` show a cohesive, matte-soft, lush cloud of layered S-curls covering crown, temples, and nape, with short sideburns ending at ear mid-height (`z=1.39`).
  - CHANGE: Build `HairMass` SDF cloud of 36+ blended curl puffs (`Fur` material, matte sheen) matching `fig1`/`fig3_side` dome + nape, plus 26 thick sculpted hero curl locks sunk 45% into `HairMass` with zero gaps and short ear-level sideburns.
- **part: Sneakers & joggers**
  - SEE: Sole sticks out like a flat UFO disc (`light_shoes.png`, `light_match1.png`), shoes too narrow/short (`MISSING 9.5 cm` in `match0`, `8.0 cm` in `match1`), joggers slightly narrow.
  - COMPARED: `fig1` & `fig3_side` sneakers have flush vertical white soles, `0.164 m` width, `0.33 m` length (`y=-0.212..+0.118`), matte leather/canvas look; joggers legs sit at `x=±0.114` with fuller calf gather.
  - CHANGE: Rebuild `shoeLocal` (`0.33 m` long, `0.164 m` wide, flush vertical sole), switch `Shoes` to `Leather`/`Cloth` matte finish, widen `Joggers` (`±0.114`) and `Ankles` overlap inside `Shoes`/`Joggers` so `FLOATING` clears.

### ROUND 3 (Bare head & hands refined -> adding hair, hoodie, joggers, shoes)
- **part: Forehead, eyes & teeth**
  - SEE: Subtle temple swell above eyes (`draft_face.png`), skull slightly tall, teeth slightly recessed/thin, hands show wrist stub step beside forearm end (`draft_hand_r.png`, `draft_hand_l.png`).
  - COMPARED: `fig1` forehead smooth & shorter (`skull` top `z=1.63`), eyes rounder, upper teeth cleanly visible behind upper lip, hands sit cleanly inside grey cuffs.
  - WHY: `face` corners bulged at `z=1.50`; `skull` `rz=0.145` was too tall; `hand()` built-in wrist stub overlapped forearm end.
  - CHANGE: Lower `skull` top `rz=0.132`, smooth `face` blend (`0.065`), raise smile corners (`smileMidZ`), move `Teeth` forward to `y=-0.156` right behind upper lip, move `EL_L/WR_L` slightly outward (`0.222 / 0.200`), trim hand wrist stub inside grey `Cuffs`, and add full `Hair`, `Shirt`, `Hoodie`, `Hood`, `Cuffs`, `Drawstrings`, `Joggers`, `Ankles`, `Shoes`, `Laces`.

### ROUND 2 (Bare head & hands check)
- **part: Hands (right & left)**
  - SEE: Right hand thumb points down-left instead of up-inward (`draft_hand_r.png`); left hand palm faces outward instead of inward (`draft_hand_l.png`), wrist stub steps out.
  - COMPARED: `fig1` right hand palm faces forward-up with thumb on upper-inner side; `fig1` & `fig3` left hand hangs with thumb forward (`-Y`) and palm inward (`-X`).
  - WHY: `zR` had `-0.45` Z so `cross(zR, fR)` pointed down; `zL` pointed `+X` instead of `-X`.
  - CHANGE: Set `zR = norm([0.22,-0.78,0.58])`, `fR = norm([-0.68,-0.38,0.62])`, `zL = [-1,0,0]`, `fL = norm([0,-0.08,-1])`, shift hand frames `-0.012` along `f` so wrists join cleanly.
- **part: Brow ridge, cheeks & jaw**
  - SEE: Two horizontal brow lumps + vertical crease on forehead (`draft_face.png`), narrow lower cheeks/jaw (`draft_match0.png`).
  - COMPARED: `fig1` & `fig3` have a completely smooth convex forehead, bold chestnut brows, and wide soft Pixar apple-cheeks/jaw.
  - WHY: `headShapes.brow` protruded too much; `cheek` (`0.056`) and `jaw` (`0.088`) were too narrow.
  - CHANGE: Remove `brow` bump, widen `cheek` (`x=0.062, rx=0.060`) and `jaw` (`rx=0.098`), enlarge `Brows` to match `fig1` (`w=0.0105`).
- **part: Eyes & mouth**
  - SEE: Iris too small (`IR=0.43`) giving a staring look; teeth look like a thin grey wire; lower lip tinted too dark (`draft_face.png`).
  - COMPARED: `fig1` has large warm brown irises (~58% of opening), bright clean white upper teeth band under upper lip, subtle skin-toned lower lip.
  - WHY: `IR=0.43` left too much sclera; `Teeth` tube was too round and recessed; `lipBot` tint `0.38` + `mouthPocket` bleed darkened lower lip.
  - CHANGE: Increase iris `IR=0.56, PU=0.27`, build `Teeth` as a clean bright curved band behind upper lip, reduce lip tint to `0.16` and narrow `mouthPocket` dark paint.

### ROUND 1 (Bare body + head draft)
- **part: Ears**
  - SEE: Both ears float ~3 cm detached outside the cheeks (`draft_face.png`, `draft_sides.png`).
  - COMPARED: `fig1` ears touch behind jawline (`x=±0.115..0.175`); `fig3` ear sits at `y=+0.035, z=1.39`.
  - WHY: `earC` was at `x=0.148` with thin `0.012` depth while head cheek ended at `x=0.112`.
  - CHANGE: Anchor ear root at `x=0.110` with a connecting root cone (`smin 0.014`) extending out to `x=0.168`.
- **part: Forehead, brow & nose**
  - SEE: Caveman-like protruding brow sausages, recessed forehead, long drooping nose (`draft_face_side.png`).
  - COMPARED: `fig3` has smooth full convex forehead (`y=-0.163`), no heavy brow ridge, cute upturned button nose (`y=-0.196, z=1.415`).
  - WHY: `brow` cones were `0.012` thick in front of a too-shallow `face` ellipsoid; `noseTip` was too low/far (`-0.204`).
  - CHANGE: Push `face`/`skull` forward (`-0.165`), soften `brow` into gentle brow-plane blend, sculpt upturned shorter button nose (`y=-0.180`, `r_y=0.015`).
- **part: Eyes & lids**
  - SEE: Jagged speckled craters around eye openings (`draft_face.png`, `draft_face_side.png`).
  - COMPARED: `fig1`/`fig3` have smooth thick curved eyelids cleanly framing big round eyes.
  - WHY: `eyeOpen` scaled `hypot` by `0.024` (bad SDF gradient) and fought `0.004` lid thickness on a `3.3 mm` grid.
  - CHANGE: Use clean plane-distance `eyeOpen` (`max(v-up, -low-v)`) with `0.006` thick lid rim, and lower `Head` grid to `0.0018*Q`.
- **part: Mouth & teeth**
  - SEE: Raw dark cutout slit with painted lower lip and no teeth (`draft_face.png`).
  - COMPARED: `fig1` has a warm crescent smile showing clean upper teeth arch, soft cheeks, and rounded lower lip.
  - WHY: `mouthCut` had bad SDF scaling and no separate Teeth/Tongue geometry.
  - CHANGE: Carve smooth curved oral cavity, sculpt gentle upper/lower lips with dimples, add separate `Teeth` and `Tongue` meshes.
- **part: Body box & neck split**
  - SEE: `HOLE in Body` at `-z` (`0.16`) and visible seam ring at `z=1.25` on neck.
  - WHY: Ankle reached `0.152 < 0.16`; `Head`/`Body` split was exposed mid-neck.
  - CHANGE: Extend `Body` box down to `0.12`, move split to `z=1.18` (hidden under collar).

