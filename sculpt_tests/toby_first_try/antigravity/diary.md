# Toby — Sculpting Diary

## Round 1 (draft — Baku Cycles workbench)
Pictures: `work/r1/draft_sides.png`, `work/r1/draft_close.png`, `work/r1/draft_match0.png`, `work/r1/draft_match1.png`
Good: Scale and height match sheet overlays closely (`0.645 x 0.463 x 1.678 m`). `turn:0` and `turn:90` align front and side figures accurately. `hand_left` has clean smooth fingers. No `HOLE` or `FLAT` warnings.

- **ROUND 1 part: hair (`HairCap` + `Hair`)**
  - SEE: Huge bald patch across top/back of crown; hair locks stick out like thin spiky brown bananas.
  - COMPARED: sheet `hair_detail.png` & `fig3_full.png` show dense, thick, overlapping wavy curls smoothly covering entire dome down to nape.
  - WHY: `foreCut` carved horizontally across the upper head; `placeCurl` lifted curls too far out with sharp tips (`tipTaper: 0.10`).
  - CHANGE: Rebuild `hairCapSdf` cleanly so only the front face (`y < HY - 0.035 && z < 1.505`) and ear pockets are carved. Rebuild `Hair` with plump thick S-curved overlapping wavy curls (`tipTaper: 0.48`, hugging the dome, ~140 lush locks).

- **ROUND 1 part: right arm sleeve, cuff & hand (`Hoodie` + `WristCuffs` + `Hands`)**
  - SEE: Right hand thumb pokes right through puffy green sleeve; wrist cuff completely hidden inside sleeve.
  - COMPARED: sheet `front_meas.png`: cuff cleanly visible at `x=88..112, y=375..394`; hand emerges cleanly upward-left.
  - WHY: Elbow puff sphere was centered too close to `WR_R` (`[-0.235, -0.055, 0.892]`, `r=0.078`), swallowing cuff and thumb.
  - CHANGE: Move right elbow ball down/out (`[-0.246, -0.025, 0.855]`, `r=0.068`), cleanly terminate sleeve behind cuff, position cuff visibly at `WR_R`, shift right hand cleanly outside cuff with thumb oriented inward-up.

- **ROUND 1 part: face (`Head` + `Eyes` + `Eyebrows`)**
  - SEE: Lower eyelid rims show bumpy dots; nose too long/droopy in side profile; cheeks slightly low/pinched; green hair/cap covers brows; forehead/chin slightly recessed vs Fig 3.
  - COMPARED: sheet `front_meas` & `side_meas`: smooth round-oval cheeks, cute straight-bridged button nose protruding cleanly, smooth round wide-eyed eyelids, crisp white sclera around brown iris, thick clean rounded brows.
  - CHANGE: Smooth eyelid cut (larger blend, move `Math.max` eye cavity slightly deeper), reshape nose shorter & rounder (no droop), raise cheeks & round chin/forehead to match Fig 3, lift eyebrows proud of forehead, shrink iris slightly (`IR=0.45`, `PU=0.23`) for crisp wide-eyed Pixar expression, widen teeth & smile slightly.

- **ROUND 1 part: kangaroo pocket & inner tee collar (`Hoodie` + `InnerTee`)**
  - SEE: Pocket floats as a thin wafer in front of belly in side view and looks like an egg in front view; hoodie neck leaks green triangles over white inner tee.
  - COMPARED: sheet `front_meas` & `side_meas`: crisp trapezoid pouch attached seamlessly to hoodie belly; clean white tee triangle visible in hoodie V-opening.
  - CHANGE: Anchor pocket deep inside torso belly (`y` back to `-0.02`), crisp rounded trapezoid (`halfW 0.142 -> 0.095`), recessed slanted pocket openings; cleanly carve `neckV` out of `hoodieTorso` and `hoodSdf`.

- **ROUND 1 part: hoodie rib, joggers & sleeves (`HoodieRib` + `Joggers` + `Hoodie`)**
  - SEE: Dark horizontal gap between hoodie bottom and narrow ribbed hem; left sleeve slightly lumpy; jogger pelvis sticks slightly far back.
  - CHANGE: Widen & raise `HoodieRib` (`rx=0.176`, `z=0.612..0.680`) tucked smoothly inside hoodie bottom; smooth both sleeves with larger `smin`; balance jogger thigh/calf profile to match `side_meas`.

- **ROUND 1 part: shoes (`ShoeRight` + `ShoeLeft`)**
  - SEE: White sole sticks out too far behind heel and sides; white criss-cross shoelaces buried inside upper.
  - CHANGE: Tighten cupsole perimeter tightly around upper (+4 mm lip, vertical cupsole sidewall), lift flat criss-cross white laces outside upper instep, crisp diagonal white side stripe and white heel tab.
