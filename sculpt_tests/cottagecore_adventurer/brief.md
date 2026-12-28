# Brief: Cottagecore Adventurer (from the sheet)

Look: high-poly, stylised as drawn. Neutral pose of the front, side and back view. Three props beside him. Expressions not made.
Feeling: friendly, curious, a little shabby and well looked after. The lines that do it: big low eyes, head a third of the height, wide hat, bell-shaped cloak, short legs, toes turned out.
Pixels are sheet pixels. Front middle = column 296, ground = row 545, 1 px = 2.8 mm, so he is 1.142 m tall (size invented). The side view is drawn mirrored: it shows his left side (acorn, front bag), so it is compared with `reference/sheet_mirrored.png`.

## Lines

| # | from | group | must be true | picture | verdict | what the picture shows |
|---|---|---|---|---|---|---|
| 1 | S | outline | back outline agrees with crop 893,128,306,427 | src/out_adventurer/final_match2.png | MATCH | 92 % agree; the only place wider than 3 % is the second bag (line 24) |
| 2 | S | outline | side outline agrees with crop 564,128,206,427 of the mirrored sheet | src/out_adventurer/final_match1.png | ASK | 89 % agree. Left over: the scarf end and the second bag behind him, which only the back view draws, and the front bag, set about 4 cm further forward to fit the front view |
| 3 | S | outline | front outline agrees with crop 143,128,306,427 | src/out_adventurer/final_match0.png | MATCH | 95 % agree, no difference wider than 1.2 % of the height |
| 4 | S | proportion | head with hat from row 137 to chin row 264, soles at row 545 | src/out_adventurer/final_match0.png | MATCH | hat top, chin and soles lie on the drawn lines in the overlay |
| 5 | S | pose | arms hang out at the sides, palms in, finger tips at 145 px, row 398 | work/cmp_hand_l.png | MATCH | tips end within about 2 px of the drawn ones, same slope of the forearm |
| 6 | S | face | large dark brown eyes 20.6 px from the middle, row 223, light at upper left | work/cmp_face.png | MATCH | same place and size, big light at upper left, small one below right |
| 7 | S | face | thick short brows, inner end higher than outer end | work/cmp_face.png | MATCH | two arched brows at row 205, brown, outer end drops |
| 8 | S | face | small round nose, closed smile 24 px wide at row 249 | work/cmp_face.png | MATCH | button nose without bridge, one curved closed line with small corners |
| 9 | S | face | freckles over nose and cheeks, pink cheeks | src/out_adventurer/final_eyes.png | MATCH | about 27 brown dots on cheeks and nose bridge over a pink blush |
| 10 | S | head | round ears stick out beside the hair, rows 217 to 242 | src/out_adventurer/final_face_three_quarter.png | MATCH | ear with rim, bowl and lobe stands clear between two groups of locks |
| 11 | S | head | messy brown hair: fringe with points, locks before and behind the ear | work/cmp_side_head.png | MATCH | 13 fringe locks, pointed clumps before and behind the ear, no bald place |
| 12 | S | clothes | felt hat with wide drooping brim, brown band, notches in the brim | work/cmp_hat.png | MATCH | brim tips at 91 px, band under the crown, notches on both sides and behind |
| 13 | S | clothes | crown bends backwards into a hanging tip | work/cmp_side_head.png | MATCH | tip hangs behind at the same row as drawn, with a crease at its root |
| 14 | S | back | behind, the crown shows no tip | work/cmp_back_top.png | ASK | side view has a hanging tip, back view has none: both cannot be true, the tip was built |
| 15 | S | clothes | acorn with cap and stem on his left side of the band | work/cmp_hat.png | ASK | built as the front view shows it, whole nut visible; the side view draws it about 9 cm further back |
| 16 | S | clothes | mustard scarf in two loops with double cream check lines | work/cmp_scarf.png | MATCH | two loops at rows 268 and 283, check of double cream lines both ways |
| 17 | S | clothes | scarf end with fringe hangs in front at columns 317 to 351, fringe to row 362 | work/cmp_scarf.png | MATCH | same place and length, nine twisted tassels |
| 18 | S | back | second scarf end with fringe comes from under the hood behind | work/cmp_back_mid.png | MATCH | comes out under the hood edge, ends at the same row, nine tassels |
| 19 | S | back | the end behind can also be seen in the side view | src/out_adventurer/final_match1.png | ASK | the back view draws the end, the side view leaves it out: it was built and so stands behind the back |
| 20 | S | clothes | green cloak with wide half sleeves, two front points at row 438, one behind at row 446 | src/out_adventurer/final_match0.png | MATCH | points at the drawn rows, slit between them, stitched hem line |
| 21 | S | clothes | hood lies on the back with a middle seam | src/out_adventurer/final_hood_and_scarf_back.png | MATCH | thick folded roll with seam, V shape as in the back view |
| 22 | S | clothes | leaf embroidery: sprig, leaf pairs at the points, leaves on sleeves and hem behind | work/cmp_poncho.png | PARTLY | all groups there, raised and outlined; the sprig has six leaves and the drawing about eight |
| 23 | S | clothes | satchel with flap, buckle, side panel at his left hip, rows 369 to 440 | work/cmp_bag.png | MATCH | lies on the cloak, same rows, flap, brass buckle, side panel and strap end at its upper left corner; the drawing tilts it about 8 degrees more |
| 24 | S | clothes | second satchel at his right hip | work/cmp_back_mid.png | ASK | drawn only in the back view; built small and behind the right hip, so that in front only a narrow edge shows, as on the sheet. The back view draws it further out |
| 25 | S | clothes | strap crosses the chest with a square buckle, loose end and keeper | work/cmp_scarf.png | MATCH | buckle within 2 px of the drawn place, tongue and keeper below it |
| 26 | S | clothes | side view: strap falls almost straight from the chest to the front edge of the bag | work/cmp_side_mid.png | PARTLY | strap follows the front of the cloak and turns back to the bag just above it; the drawing lets it fall straighter |
| 27 | S | clothes | crossed cord lacing at the neck slit | src/out_adventurer/final_scarf_and_lacing.png | MATCH | two twisted cords cross over the slit under the scarf |
| 28 | S | clothes | cream shirt: puffed sleeves with folds and cuff, hem in the front slit | src/out_adventurer/final_left_hand_outside.png | MATCH | puffed sleeve, gathers above a turned cuff; pleated hem seen in the slit |
| 29 | S | clothes | brown baggy trousers, wide turned cuffs at rows 483 to 496 | work/cmp_legs.png | MATCH | legs bulge over the cuffs at the drawn row |
| 30 | S | clothes | sewn patches: orange on his right knee, grey on his left | work/cmp_legs.png | MATCH | both at the drawn place, 20 dark stitches each, stitches bolder than drawn |
| 31 | S | clothes | side view: the patch on his left knee is orange | work/cmp_side_low.png | ASK | front view says his left patch is grey, side view says orange: built after the front view |
| 32 | S | feet | round brown lace-up boots with bow, tongue, thick sole, toes turned out 24 degrees | src/out_adventurer/final_boots.png | MATCH | cap seam, heel seam, bow, tongue, sole with a step before the heel |
| 33 | S | hands | hands with a thumb and four separate fingers | work/cmp_hand_l.png | MATCH | four fingers and a thumb, slightly bent, nails; width of palm and fingers now as drawn |
| 34 | S | colour | warm soft colours: straw hat, olive green, mustard, leather brown | src/out_adventurer/final_match0.png | MATCH | colours.py: hat, hair, scarf, cloak, trousers, shirt, boots and cheek agree once the light is taken out |
| 35 | S | surface | cloth looks like cloth, leather like leather | src/out_adventurer/final_scarf_and_lacing.png | MATCH | fine weave on scarf and cloak, smooth shine on strap and buckle |
| 36 | S | feeling | friendly and curious child, not a doll | src/out_adventurer/final_face.png | MATCH | wide eyes, small one-line smile, fringe in the forehead |
| 37 | G | props | wooden lantern with ring, stepped roof, X bars and warm light | work/cmp_props.png | MATCH | ring, two roof steps, crossed bars on all sides, glowing panes, feet |
| 38 | G | props | grey metal watering can with rust, sprout, two handles, half lid and rose | work/cmp_props.png | MATCH | all there; light rust near the foot, two-leaf sprout in front |
| 39 | G | props | acorn pouch: quilted cap, stem, stitched seam, looped cord | work/cmp_props.png | MATCH | leaning acorn, crossed lines on the cap, pale stitches, cord loop at the right |
| 40 | G | props | props are separate models and stand beside him | src/out_group/final_group.png | MATCH | lantern on his right, can and pouch on his left, none touches him |
| 41 | S | surface | underside of hat, cloak and boots is closed and tidy | work/under.png | MATCH | soles with heel step, lined cloak, brim shaded below, nothing hangs loose |
| 42 | I | forbidden | no part floats, pokes through another or lies double | src/out_adventurer/final_close.png | MATCH | 18 close pictures without a hole or a stray piece; the numbers check says the same |
| 43 | S | clothes | layers from outside in, front left hip: hand, bag, cloak, trousers; the bag lies on the cloak | work/cmp_bag.png | MATCH | bag in front of the cloak, cloak pushed in behind it, no torn edge |

## Labels of the sheet

Wooden lantern: line 37. Watering can: 38. Acorn pouch: 39.

## Table of joints and measures

x = pixels from the middle, row = pixel row, half = half width, s = side column (674 = body middle, larger = forward)

| point | x | row | half | s | source |
|---|---|---|---|---|---|
| hat top | 0 | 137 | 9 | 641 | front, side |
| band | 0 | 186 | 51 | 669 | front, side |
| brim tip | 91 | 212 | - | 678 | front |
| brim back edge | 0 | 242 | - | 595 | side |
| eye | 20.6 | 223.5 | 8.3 | 706 | front; depth from side |
| nose tip | 0 | 235 | 6 | 724.6 | front, side |
| mouth middle | 0 | 249 | 12 | 712 | front |
| ear | 48 | 229.5 | 10 | 664 | front, side |
| chin | 0 | 264.5 | 14 | 706 | front, side |
| scarf upper loop | 0 | 268 | 45 | 679 | front |
| scarf lower loop | 0 | 283.5 | 56 | 677 | front |
| shoulder | 46 | 300 | 14 | 668 | invented, under the cloak |
| elbow | 90 | 340 | 16.8 | 668 | invented, in the sleeve |
| cuff | 111.5 | 362.5 | 10 | 670 | front |
| wrist | 114 | 366.5 | 6 | 671 | front |
| finger tips | 145 | 398 | - | 668 | front |
| cloak front point | 22 | 438 | - | 745 | front, side |
| cloak back point | 0 | 446 | - | 605 | back, side |
| hip | 31 | 404 | 30 | 679 | front, side |
| knee | 34 | 452 | 27.5 | 679 | front, side |
| trouser cuff | 33 | 490 | 19.6 | 676 | front, side |
| ankle | 33 | 503 | 11.4 | 673 | front, side |
| boot toe | 47 | 535 | 15 | 706 | front, side |

## Blind test

A child of about eight stands and waits for the next walk in the woods. He is friendly and curious. He wears a floppy felt hat with an acorn in the band. A mustard check scarf goes twice round his neck. His green cloak has leaves sewn on it, and he or someone else made it by hand. The cloak is frayed at the edge. He carries two leather bags, so he collects things. His trousers were mended twice, and his boots are strong and worn. A lantern, a watering can and an acorn pouch say garden and forest, not battle. Cheapest places: the blotchy colour on hat and cloak, the plain backs of the trousers, and the strap end at the front bag.

Compared with the sheet: the same story. The sheet is a little lighter and softer.
