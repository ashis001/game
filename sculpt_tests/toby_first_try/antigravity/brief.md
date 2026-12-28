# Toby (Age 23) — Character Brief

Path 2: matched to `toby_sheet.png` (1344x756 px). High-poly, smooth and detailed Pixar-style cartoon boy in a relaxed standing pose (like Figures 1 and 2, without the backpack).

Scale: `k = 0.003 m/px`, `ground = 700 px` (`z = 0.000 m`), total height hair-top to sole = `558 px = 1.674 m`.
- Front crop (Fig 1): `{image:'../toby_sheet.png', crop:[55,125,240,585], k:0.003, cx:173.5, ground:700, turn:0}`
- Side crop (Fig 3, facing right -> model left side facing +X_sheet = -Y): `{image:'../toby_sheet.png', crop:[505,125,175,585], k:0.003, cx:588, ground:700, turn:270}` (note: check turn direction! `turn:270` points face left, so for Fig 3 facing right we use a mirrored sheet or `turn:90`!)

## Palette (from sheet swatches & sampled midtones)
- Lime hoodie & sneaker panels: `#B4E168` (swatches `#B4E168` / sampled `#BCDB6F`, lit `#C5D47B`, shade/rib `#929F52`)
- Off-white joggers, tee collar, drawstrings, shoe sole/vamp/stripe/collar/laces: `#F2F2F2` (sampled `#E8E8E4`–`#F4F3EF`, shaded folds `#CFCBC2`)
- Ribbed wrist & ankle cuffs: light cool-white/grey `#D8D9D5`
- Chestnut curly hair & eyebrows: `#7D4E35` (roots/crevices `#4A2B1B`, mid `#7D4E35`–`#8C542E`, warm sunlit tips `#B5784B`)
- Warm peach skin: `#F5C6A5` (lit `#F0BE9A`, cheek/nose/ear blush `#E08E6F`)
- Eyes: warm dark brown iris `#5A341D` (amber rim `#9A6030`), black pupil `#0B0705`, bright white sclera `#F5F2EC`

## Layer order (outside in)
- Head: curly hair locks over hair cap over skull/face; ears grow from sides of skull; eyebrows over forehead; eyelids over eyeballs; teeth & tongue recessed behind open smile lips.
- Upper body: white drawstrings hang in front of hoodie chest; kangaroo pocket sits puffed on lower front hoodie body; double-layer hood drapes over upper back and neck opening; hoodie collar wraps over white inner t-shirt collar over neck; ribbed hem finishes hoodie bottom; puffy sleeves end in ribbed wrist cuffs over wrists/hands.
- Lower body: hoodie ribbed hem overlaps top of baggy jogger sweatpants; joggers end in snug ribbed ankle cuffs over ankles; subtle peach ankle skin meets padded white shoe collar and lime tongue; criss-cross white laces sit over lime tongue; lime mudguard and diagonal white stripe wrap over white upper and thick white cupsole.

## Measured Joints & Bounds (front Fig 1 / side Fig 3, px -> m)
| Part / Joint | Front (x, y) px | Side x px | Model (x, y, z) m |
|---|---|---|---|
| Hair top | 173, 142 | 580, 146 | (0.000, 0.024, 1.674) |
| Skull top (est) | 173, 165 | 576, 165 | (0.000, 0.036, 1.605) |
| Hairline | 173, 196 | 620, 196 | (0.000, -0.096, 1.512) |
| Eyebrow L/R | 155/192, 208 | 624, 208 | (±0.055, -0.108, 1.476) |
| Eye L/R center | 155/191, 227 | 622, 227 | (±0.054, -0.102, 1.419) |
| Nose tip | 173, 249 | 649, 249 | (0.000, -0.183, 1.353) |
| Ear L/R | 122/225, 248 | 570, 248 | (±0.155, 0.054, 1.356) |
| Mouth center | 173, 267 | 636, 267 | (0.000, -0.144, 1.299) |
| Chin bottom | 173, 289 | 622, 289 | (0.000, -0.102, 1.233) |
| Neck top / base | 173, 289/316 | 584, 300 | (0.000, 0.012, 1.200/1.152) |
| Shoulder R / L | 122/224, 340 | 582, 340 | (±0.153, 0.018, 1.080) |
| Elbow R (raised) | 92, 412 | — | (-0.243, -0.025, 0.864) |
| Wrist R (raised) | 100, 384 | — | (-0.219, -0.115, 0.948) |
| Elbow L (relaxed) | 248, 428 | 584, 428 | (+0.225, 0.012, 0.816) |
| Wrist L (relaxed) | 250, 468 | 588, 468 | (+0.231, 0.000, 0.696) |
| Hoodie hem top/bot | 111–235, 476/496 | 536–636 | z = 0.672 / 0.612 |
| Crotch | 173, 520 | 582, 520 | (0.000, 0.018, 0.540) |
| Knee L/R | 140/206, 560 | 580, 560 | (±0.099, 0.024, 0.420) |
| Calf bulge L/R | 108–238, 588 | 539–608 | (±0.099, 0.042, 0.336) |
| Ankle cuff L/R | 139/207, 614–633 | 574, 623 | (±0.102, 0.042, 0.231) |
| Shoe heel / toe | 103–163, 642–700 | 548/649 | (±0.105, +0.120..-0.183, 0..0.174) |

## Requirements checklist
| # | from | group | must be true | picture | verdict | what the picture shows |
|---|---|---|---|---|---|---|
| 1 | G | style | High-poly smooth Pixar-style cartoon boy, Toby age 23 | | | |
| 2 | G | pose | Relaxed standing pose facing forward like Fig 1 (right arm open-palm greeting, left arm hanging relaxed), without backpack | | | |
| 3 | S | proportion | ~3.8 heads tall with hair (1.67 m), oversized rounded head, dropped-shoulder hoodie, chunky sneakers | | | |
| 4 | S | hair | Lush swirling chestnut-brown curly hair piled on crown, wave sweeping forward/left, full back coverage down to nape, sideburns before ears | | | |
| 5 | S | face | Friendly open smile showing white upper teeth and pink tongue hint; large round brown eyes with catchlights; thick rounded brows; rosy button nose; soft blush cheeks; sculpted ears | | | |
| 6 | S | neck | Slender neck emerging from jaw underside into white crew-neck inner t-shirt collar visible at hoodie V-opening | | | |
| 7 | S | hoodie | Oversized lime-green fleece hoodie (`#B4E168`) with rounded dropped shoulders, folded double-layer hood down back, ribbed bottom hem | | | |
| 8 | S | hoodie | Puffed trapezoidal front kangaroo pocket with slanted hand openings and soft depth | | | |
| 9 | S | hoodie | Two crisp off-white cylindrical drawstrings hanging vertically from small collar grommets with rounded tips | | | |
| 10 | S | hoodie | Ballooned sleeves gathering into snug cool-white ribbed wrist cuffs | | | |
| 11 | S | hands | Smooth warm-peach 5-finger Pixar hands: right palm open & tilted forward-up, left hand relaxed hanging with softly curled fingers | | | |
| 12 | S | pants | Baggy off-white jogger sweatpants with soft drape folds, distinct puffy calf gather, and snug ribbed ankle cuffs | | | |
| 13 | S | shoes | Chunky lime-green and white sneakers with thick flat white cupsole, white toe vamp, lime mudguard, diagonal white side stripe, white collar, lime tongue, and 3 criss-cross white laces | | | |
| 14 | S | back | Back view shows full sculpted curly hair to nape, rounded folded hood draped smoothly over upper back, clean hoodie folds, back of joggers, heel counter and white heel tabs | | | |
| 15 | S | side | Side view matches Fig 3 depth: nose/chin/forehead profile, ear placement, hood drape backward, puffy pocket protrusion, jogger calf bulge, 0.30 m chunky sneaker length | | | |
| 16 | S | forbidden | No backpack, no straps, no pink inside-out faces, no floating parts, no plastic shine on cloth/hair | | | |
| 17 | G | delivery | `final/toby.glb`, `final/front.png`, `final/side.png`, `final/back.png`, `final/three_quarter.png`, `final/face.png`, `final/report.md` | | | |
