# Diary

Started 12:29, 23 December 2026. Look: high-poly (given). Path 2.

ROUND 0   the sheet
SEE       three views at one scale; front and back agree within 1 pixel, so the figure can be built straight from pixel numbers
COMPARED  trace.py read: painted ground shadow was taken for figure at --tol 40, 60 and 75
WHY       shadow is only a little darker than the paper, and brown like the boots
CHANGE    a copy of the sheet with the shadow painted out (work/clean.py); the figure is untouched
RESULT    red line runs round the figure in all three views, also at the soles

Tool fault met: without THREE set, web.sh changes to plain WebGL and there every picture shows 2.2 times too much (camera distance counts with 11 degrees, the lens with 24). Cost: one wrong round of looking. From now on work/b.sh sets THREE.

ROUND 1   first whole build (web.sh 1.5, 922,000 triangles)
SEE       ears one colour, no pink hollow
WHY       blend from ear colour to skin colour ran the wrong way round
CHANGE    sstep(3,-3) to sstep(-3,3), same for the feelers
SEE       cream cloth shows between chin and collar; sheet shows a dark gap 4 px high
CHANGE    top of the chest from row 298 to 309, inside of the collar dark
SEE       bag strap stands off the belly, 2 px of air seen from the side
CHANGE    distance over the cloth 2.3 to .9, a bump only where it crosses the shoulder strap
SEE       bag front edge ragged: it meets the ribs almost flat
CHANGE    bag end squarer, power 2.25 to 2.8
SEE       tail a straight cone; sheet: drop with a hollow upper edge
CHANGE    radius at X 30 from 11.8 to 9.8, at X 37 from 7 to 6.2, blob fuller
SEE       star patches smear over the top of the sleeve in the side view
CHANGE    patches wrap round the sleeve from 50 degrees on instead of being projected
SEE       turn-up edge jagged; crotch folds too deep; blush too red; back strap ends as a cut box on the bib
CHANGE    ribs run out at row 480; fold .9 to .5; blush paler; strap ends at row 350

ROUND 2   looked at head, front, legs, side of the sleeve beside the sheet
SEE       ears brown with a hard edge at X 74
WHY       the feeler colour also won on the ears (its distance is a constant 12 far away)
CHANGE    feeler colour only where the feeler is nearer than 9
SEE       star is a spiky ball, sheet: one clean five-pointed star from front and from side
CHANGE    one star in a plane at 45 degrees, 1.41 times as wide, so both views show the drawn star
SEE       bag a barrel with a square lower corner; sheet: slanted top, round lower corner
CHANGE    body also cut with the outline of the front drawing
SEE       collar ribs broad blotches, cord and knit ribs too dark, neck shows light blue
CHANGE    rib lines .55 px measured along the collar, ribs .5 to .3 and .62 to .36, neck dark, collar front 2 px higher
SEE       bag strap has a step at the bib, shoulder straps stick out beside the collar
CHANGE    bag strap lies on a smoothed body; shoulder strap 2 px further in, 1.7 thick
SEE       eye rim too black and wide, gold crescent too far in, fold over the eye too strong, no star on the outside of the sleeve
CHANGE    rim 1.9 to 1.2, crescent from 3.7 to 2.5 px, fold relief halved, one more star on the outside

ROUND 3   whole figure again, side view of the strap
SEE       air between bag strap and belly in the side view (3 px)
CHANGE    blend of chest and trunk under the strap 7 to 2.5, offset 1 to .2
SEE       straps crimped where sleeve meets chest
CHANGE    straps lie on a softer surface there, blend 6 to 13
SEE       flap stops 8 px short of the strap end
CHANGE    flap goes 12 px further round

ROUND 4   (pause 12:50 to 13:21) measured with parts.py and close.py: 108 of 192 and 26 of 192. Front near, side weak
SEE       places that turn away 10 to 25 too dark in every part
WHY       the sheet paints them nearly as bright as the front
CHANGE    colour lifted up to 17% where the clay turns away, from a smoothed slope (first try from the mesh gave speckles, thrown away)
SEE       stars too yellow, blush too weak, belly plus strap 5 px beyond the outline in the side view
CHANGE    star colours paler, blush 88%, belly 1.3 px in, strap 2.3 thick
NOTE      the large patches on the head in the even pictures come from the photograph itself (its corner darkening counts in steps); close.py takes them for lines nobody drew
ROUND 5   zoomed on bag, straps, buckles
SEE       shoulder straps bend out to X 49 at the collar, sheet 45 and straight
CHANGE    path 3 px further in; back end stops at the bib
SEE       wire loops twisted, buttons pale, tab pale
CHANGE    loop built in one plane; button R 6.3 darker; tab in the colour of the side panel
SEE       top of the bag straight, sheet hollow between X 45 and 63
CHANGE    outline of the front drawing now cuts after the flap swells, new points
SEE       chin too blue-grey
CHANGE    blue at the chin .75 to .35, lilac rim
ROUND 6
SEE       loops 5 px too far in, buttons 1.5 in and 2.5 low, straps 4 in; tail in the side view swells upwards, sheet hollow; bag strap crumpled at the neck
CHANGE    moved by those amounts; tail centre line runs back faster (Y 67 to 70, 75 to 80, 82 to 87); bag strap over the shoulder at X 42 instead of 46
ROUND 7   close.py pictures of all front and back parts with LINES
SEE       drawn dark borders of straps and loop missing; side seam of the bag 4 px too far out; back stud 3 px out; hip pocket 1.5 px in; cord lines still too strong; no shadow under the collar; laces are crumbs
CHANGE    borders painted, seam, stud and pocket moved, cord .3 to .22, shadow painted, laces rebuilt round the shaft
ROUND 8   check_all: no fault in the numbers; two wire loops had an open seam
CHANGE    loops overlap their own ends and are closed; strap lies 3 px lower on the belly; neck part of the strap smooth now
ROUND 9   watch_1, 32 windows
SEE       step in the outline of the hip at row 440, cord lines swirl there
WHY       body ended too early above the legs; ribs changed from body to leg within 18 px
CHANGE    body wide down to row 446, ribs change over 66 px
SEE       hard crease across the back straps
WHY       a blend value jumped from 13 to 6 at row 325
CHANGE    goes over 24 px
SEE       toe cap light from behind, swirl in the ear a button, crescent in the eye too strong, small star too dark, low head too green, crotch fold too deep
CHANGE    each one softened towards the sheet
ROUND 10  hip 2 px too wide where body and legs melt; side of the head too lilac, blush too far forward
CHANGE    body 1.6 to 3 px narrower there; lilac .5 to .22 on the side; blush centre X 50 to 51.5
ROUND 11  blush ran on to the ear in the side view
CHANGE    it ends 20 px behind the eye now
ROUND 12  watch_3: rim of the head from behind green-grey, sheet lilac-blue; stitches on bag and pocket washed out in the light version
CHANGE    lilac-blue rim on the back of the head; triangles moved from head to eyes, overalls and bag
ROUND 13  a thin slit of air beside the bag strap in the side view
CHANGE    strap 1.2 px closer in front, 3 px closer behind
ROUND 14  open lines of watch_5: ribs on legs bend at the hip, corner at row 440, crotch fold and ticks too dark, sole too dark behind, boot wrinkles missing
CHANGE    ribs narrow together with the leg, step of the hip pocket removed, relief .34 to .27, two wrinkles on each heel
ROUND 15  smile 12% wider and heavier than drawn (seen in window view0_row2_col2)
CHANGE    half width 14.2 to 12.9, narrower groove, smaller corner dimples
END       delivered with open lines: see work/watch_7/watch.md and brief.md. Not finished by the guide's conditions; no blind test by another person.

ROUND 16  second pair of eyes (not the maker), 23 Dec 2026
SEE       bag a wide belt from the side; streaks in the eyes; star shadow on the forehead; stars thin from three quarters; toe caps too light; nape too dark; nostrils too long
CHANGE    side outline with a round bottom; smooth dome for the eye; Glow casts no shadow; stars as cushions; boots browner; nape lighter; nostrils shorter
RESULT    check_all no fault (high and light); parts.py 117 of 192 (light 116); close.py --ink 3: 51 of 192. Open: side view of bag, hand, sleeve stars and eye, where the sheet contradicts itself
