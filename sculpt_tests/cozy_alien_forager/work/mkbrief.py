# lines: from, group, must
B='''S|outline|front black shape: two arched feelers with stars, round head, two pointed ears, wide sleeves, short legs|0,185,138,310,402
S|outline|side black shape: round head over a narrow collar, belly in front, tail behind|1
S|outline|back black shape is the front one mirrored, with the bag at picture left|2
S|proportion|head with collar is almost half the height: crown row 174, chin row 298, soles row 533|0
S|proportion|head 141 pixels wide, trousers 140, both hands 292 from tip to tip|0
S|pose|stands upright, arms held out and down at about 41 degrees, hands open|0
S|pose|his right foot stands about 13 pixels further forward, as the side view shows|1
S|head|crown lilac, face mint, lower rim blue-grey, soft runs between them|0
S|head|ears point up, out and backwards at the same time, tip at row 221 in front and side|0,1
S|head|each ear has a rim, a pink hollow with a purple shadow and one round swirl|0
S|head|both feelers rise at the crown, arch at row 151 and end in a glowing star|0,2
S|face|eyes 35 by 35 pixels, 40 pixels of skin between them, inner lower corner pulled down|0
S|face|eye dark brown above, warm brown below, gold crescent outside, two white light spots|0
S|face|thin smile 28 pixels wide, corners up, lowest point at row 278|0
S|face|two tiny nostril strokes at row 262, no nose built up|0
S|face|soft blush under each eye with pale specks|0
S|hands|three fingers and a thumb on each hand, mint back, lilac tips|1
S|hands|fingers and palm as thick as drawn: palm 17 pixels, thumb 10 pixels in front|0
S|feet|short boots, round toe caps turned outwards, dark sole, turn-ups lie over the shafts|0
S|clothes|collar of two knitted rolls lies over straps and sweater, the head rests in it|0,1
S|clothes|layers in front from outside: bag, bag strap, buckles, bib, sweater|0
S|clothes|sleeve bands from the top: yellow, cream, yellow, ribbed cuff|0
S|clothes|one yellow and two cream stars on each sleeve, in front and behind|0,2
S|clothes|bib with patch pocket, stitch lines, two round buttons, two wire loops|0
S|clothes|waistband of two seams at rows 397 and 405, fly line below it|0
S|clothes|ribbed cloth: thin upright ribs every 4 to 5 pixels on all trousers|0,2
S|clothes|one stitched patch on each knee|0
S|clothes|turn-ups are lighter than the trousers and bulge outwards|0
S|props|bag hangs at his left hip, flap over its face, darker side strip towards the front|0
S|props|bag strap runs from his right shoulder to the bag at his left hip, front and back|0,2
S|back|drop shaped tail comes out of the seat and points to his right, tip up|2,1
S|back|back bib with two straps, cream knit with V stitches between them|2
S|back|two knee folds and one fold below the seat|2
S|colour|overalls warm brown, sweater honey and cream, bag light tan, skin mint and lilac|0
S|surface|knit ribs run along the sleeves and round the collar|0
G|surface|high-poly: no visible corners in any outline, detail survives close up|c
G|feeling|calm, kind and content; soft round shapes and large shining eyes|c
S|feeling|cosy: thick soft clothes, everything rounded, nothing sharp|c
S|forbidden|no lantern, watering can or seed pouch, and no other expression|0
I|surface|places no view shows, inner arms, under the bag, soles, are closed and coloured|u
I|proportion|0.90 m tall without the feelers, so one sheet pixel is 2.5 mm|0'''
out='''# Cozy Alien Forager: brief

Who: a small, calm alien who gathers plants and seeds. Warm hand-knitted clothes, a bag for finds, stars that light its way. It should feel gentle and content.
What does that on the sheet: a very large round head, big dark shining eyes set low, a small closed smile, short legs, thick sleeves, no hard corner anywhere.
Look asked for: high-poly, smooth and detailed, stylised like the sheet.

Scale: k = 0.0025 m per sheet pixel. Ground row 533.5. Middle: front 339.5, side 682, back 1015.5. In `forager.mjs` every number is a sheet pixel: X from the middle of the front view, Y from the middle of the side view, row from the top.

## Joints, in sheet pixels (X from 339.5; left and right agree within 1 pixel)

| Point | X, row | half width | depth Y and source |
|---|---|---|---|
| crown | 0, 174 | | 0, side view |
| widest head | 0, 235 | 71 | -67 to 68, side |
| chin | 0, 298 | | -20 to 5, side |
| neck (hidden) | 0, 305 | 30 | I |
| shoulder L, R | +-40, 335 | 27 | 8, side |
| elbow L, R (hidden in the puff) | +-80, 367 | 29 | 13, side |
| wrist L, R | +-113, 398 | 18 | 9, side |
| palm L, R | +-124, 405 | 9 | 7, side |
| middle fingertip L, R | +-139, 426 | 5 | 7, side |
| thumb tip L, R | +-116, 425 | 5 | -9, side |
| chest | 0, 345 | 48 | -44 to 45, side |
| waist | 0, 392 | 66 | -54 to 53, side |
| hips | 0, 425 | 70 | -50 to 51, side |
| crotch | 0, 456 | | |
| knee L | 34.5, 468 | 31 | -25 to 37, side |
| knee R | -34.5, 468 | 31 | -38 to 24, side |
| ankle L | 32.5, 505 | 18.5 | -11 to 29, side |
| ankle R | -32.5, 505 | 18.5 | -24 to 16, side |
| toe L | 45, 528 | 14 | -28, side |
| toe R | -45, 528 | 14 | -42, side |
| feeler root L, R | +-32, 193 | 7 | -23, side |
| feeler top L, R | +-62, 151 | 4 | -56, side |
| star L, R | +-85, 176 | 13 | -87, side |
| tail root, tip | -6, 427 and -41, 443 | 17, 4 | 44 and 88, side |

## Where the views contradict each other, and what was chosen

- Feelers: front and back show a star on both; the side view shows a ball on the near one and a lower arch on the far one. Built: two stars, arch of the front view.
- Bag: front view needs it in front of the hip (X 32 to 92), side view only behind (Y 0 to 62), back view behind (X 42 to 93). No single bag does all three. Built: a bag that wraps the hip, widths of front and back view.
- Bag button: seen in all three views at places one button cannot have. Built: two studs.
- Yellow star on the sleeve: front and back view each show one near the edge, the side view shows one in the middle. Built: one in front, one behind.
- Arms: in the side view hand and bands lie about 10 pixels lower than in front and back. Built: front and back.
- Eye in the side view: drawn 10 pixels further back than the front view allows. Built: front view, eye turned outwards as far as it goes.
- Far boot in the side view stands 10 pixels higher (drawn from above). Built: on the ground.

| # | from | group | must be true | picture | verdict | what the picture shows |
|---|---|---|---|---|---|---|
'''
rows=[l.split('|') for l in B.split('\n')]
import json,os
V=json.load(open('work/verdicts.json')) if os.path.exists('work/verdicts.json') else {}
for i,(s,g,m,_) in enumerate(rows,1):
    p,v,w=V.get(str(i),['','',''])
    out+=f'| {i} | {s} | {g} | {m} | {p} | {v} | {w} |\n'
open('brief.md','w').write(out);print(len(rows))
