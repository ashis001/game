# Cozy Alien Forager: brief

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
| 1 | S | outline | front black shape: two arched feelers with stars, round head, two pointed ears, wide sleeves, short legs | models/alien_picture.png | MATCH | front outline carries feelers, stars, head, ears, wide sleeves and short legs |
| 2 | S | outline | side black shape: round head over a narrow collar, belly in front, tail behind | models/alien_picture.png | ASK | side outline has head, collar, belly and tail; the bag spans the hip because the front drawing needs it there |
| 3 | S | outline | back black shape is the front one mirrored, with the bag at picture left | models/alien_picture.png | MATCH | back outline mirrors the front one, bag at picture left |
| 4 | S | proportion | head with collar is almost half the height: crown row 174, chin row 298, soles row 533 | models/alien_picture.png | MATCH | crown, chin and soles lie on the drawn rows beside the sheet |
| 5 | S | proportion | head 141 pixels wide, trousers 140, both hands 292 from tip to tip | models/alien_picture.png | MATCH | head, trousers and hand span are as wide as on the sheet |
| 6 | S | pose | stands upright, arms held out and down at about 41 degrees, hands open | models/alien_picture.png | MATCH | upright, arms out and down, hands open |
| 7 | S | pose | his right foot stands about 13 pixels further forward, as the side view shows | models/alien_picture.png | MATCH | his right boot stands in front of the left one in the side picture |
| 8 | S | head | crown lilac, face mint, lower rim blue-grey, soft runs between them | src/web_forager/sheet.png | PARTLY | lilac crown into mint, but at the back the lilac reaches too far down and the nape is too dark |
| 9 | S | head | ears point up, out and backwards at the same time, tip at row 221 in front and side | src/web_forager/sheet.png | MATCH | ears run up, out and back in front, three quarter and side pictures |
| 10 | S | head | each ear has a rim, a pink hollow with a purple shadow and one round swirl | src/web_forager/sheet.png | PARTLY | rim and pink hollow are there, the swirl is a filled knob and not a ring |
| 11 | S | head | both feelers rise at the crown, arch at row 151 and end in a glowing star | models/alien_picture.png | PARTLY | two arching feelers with a star each; the stars shine but have no soft glow round them |
| 12 | S | face | eyes 35 by 35 pixels, 40 pixels of skin between them, inner lower corner pulled down | work/watch_7/view0_row2_col2.png | MATCH | eye size and gap agree with the sheet window |
| 13 | S | face | eye dark brown above, warm brown below, gold crescent outside, two white light spots | work/watch_7/view0_row2_col2.png | MATCH | dark above, brown below, gold crescent outside, two white spots |
| 14 | S | face | thin smile 28 pixels wide, corners up, lowest point at row 278 | work/watch_7/view0_row2_col2.png | MATCH | thin smile of the same width and height, corners up |
| 15 | S | face | two tiny nostril strokes at row 262, no nose built up | work/watch_7/view0_row2_col2.png | PARTLY | two short slanted strokes, but nearly twice as long as drawn |
| 16 | S | face | soft blush under each eye with pale specks | work/watch_7/view0_row2_col2.png | MATCH | pink blush with pale specks below both eyes |
| 17 | S | hands | three fingers and a thumb on each hand, mint back, lilac tips | src/web_forager/sheet.png | MATCH | three fingers and a thumb, mint back and lilac tips in hand_side |
| 18 | S | hands | fingers and palm as thick as drawn: palm 17 pixels, thumb 10 pixels in front | work/watch_7/view0_row3_col1.png | MATCH | palm and fingers cover the drawn ones |
| 19 | S | feet | short boots, round toe caps turned outwards, dark sole, turn-ups lie over the shafts | work/watch_7/view0_row4_col2.png | PARTLY | boots, caps and turn-ups agree; sole is flat where the drawing curves |
| 20 | S | clothes | collar of two knitted rolls lies over straps and sweater, the head rests in it | work/watch_7/view0_row2_col2.png | PARTLY | thick collar with ribs over the straps, its lower edge about 5 px too high |
| 21 | S | clothes | layers in front from outside: bag, bag strap, buckles, bib, sweater | work/watch_7/view0_row3_col2.png | MATCH | bag, strap, loops, bib and sweater lie in that order |
| 22 | S | clothes | sleeve bands from the top: yellow, cream, yellow, ribbed cuff | work/watch_7/view0_row3_col1.png | MATCH | yellow, cream, yellow, ribbed cuff |
| 23 | S | clothes | one yellow and two cream stars on each sleeve, in front and behind | models/alien_picture.png | MATCH | one yellow and two cream stars in front and behind; one more outside for the side view |
| 24 | S | clothes | bib with patch pocket, stitch lines, two round buttons, two wire loops | work/watch_7/view0_row3_col2.png | MATCH | bib, pocket, stitches, two buttons, two loops |
| 25 | S | clothes | waistband of two seams at rows 397 and 405, fly line below it | work/watch_7/view0_row3_col2.png | MATCH | two waistband seams and the fly below |
| 26 | S | clothes | ribbed cloth: thin upright ribs every 4 to 5 pixels on all trousers | src/web_forager/sheet.png | PARTLY | ribs on all trousers, but they still curve at the outer hip |
| 27 | S | clothes | one stitched patch on each knee | work/watch_7/view0_row4_col2.png | MATCH | one patch with ticks on each knee |
| 28 | S | clothes | turn-ups are lighter than the trousers and bulge outwards | work/watch_7/view0_row4_col2.png | MATCH | lighter turn-ups that bulge |
| 29 | S | props | bag hangs at his left hip, flap over its face, darker side strip towards the front | work/watch_7/view0_row3_col3.png | MATCH | bag at his left hip with flap, stitched face and darker side strip |
| 30 | S | props | bag strap runs from his right shoulder to the bag at his left hip, front and back | models/alien_picture.png | MATCH | strap from his right shoulder to the bag in front and behind |
| 31 | S | back | drop shaped tail comes out of the seat and points to his right, tip up | models/alien_picture.png | PARTLY | drop tail towards his right; from the side its upper edge is not hollow enough |
| 32 | S | back | back bib with two straps, cream knit with V stitches between them | work/watch_7/view2_row2_col2.png | MATCH | two straps, bib and V-knit between them |
| 33 | S | back | two knee folds and one fold below the seat | work/watch_7/view2_row4_col2.png | MATCH | knee folds and the seat fold are there |
| 34 | S | colour | overalls warm brown, sweater honey and cream, bag light tan, skin mint and lilac | models/alien_picture.png | PARTLY | same colour families, boots and trousers redder from behind, chin and nape darker |
| 35 | S | surface | knit ribs run along the sleeves and round the collar | src/web_forager/sheet.png | PARTLY | ribs run along sleeves and collar, more regular than the hand-drawn knit |
| 36 | G | surface | high-poly: no visible corners in any outline, detail survives close up | src/web_forager/sheet.png | MATCH | no corners in outlines in the close pictures, 2.0 million triangles |
| 37 | G | feeling | calm, kind and content; soft round shapes and large shining eyes | src/web_forager/sheet.png | MATCH | quiet smile and large shining eyes |
| 38 | S | feeling | cosy: thick soft clothes, everything rounded, nothing sharp | models/alien_picture.png | MATCH | thick soft clothes with rounded edges |
| 39 | S | forbidden | no lantern, watering can or seed pouch, and no other expression | models/alien_picture.png | MATCH | no props and no second expression |
| 40 | I | surface | places no view shows, inner arms, under the bag, soles, are closed and coloured | src/web_forager/sheet.png | ASK | no open edges by numbers; the underside was not photographed from below |
| 41 | I | proportion | 0.90 m tall without the feelers, so one sheet pixel is 2.5 mm | models/alien_picture.png | MATCH | 0.90 m to the crown, 0.966 m with feelers by check_all |
