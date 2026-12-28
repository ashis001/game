import re,json
R='''feeler arches out to a five-pointed star, lilac ear with purple hollow|feeler arches to a thick bevelled star, ear with pink hollow and raised rim|star about 1 px larger and faceted, painted glow round it is missing|OPEN
lilac crown with pale spots, two feeler roots ending in ink strokes, eye tops|lilac cap with four white spots, two feeler roots with short grooves, eye tops|spots whiter than drawn, brow folds clearer; ink outline not built|SAME
his left feeler with star, ear pointing up and out, head side|left feeler with bevelled star, ear with a shaded hollow, darker head side|star faceted without glow, ear hollow greyer in this light|OPEN
ear lobe with a ring swirl, blush, yellow shoulder, star on cream band|ear lobe with a filled round knob, blush, ribbed yellow shoulder, star on cream|swirl is a filled knob, the sheet draws an open ring|OPEN
big brown eyes, two tiny nostril dashes, thin smile, blush, high rolled collar|big brown eyes, two cut nostril strokes, smile groove, blush, collar with deep ribs|nostril strokes nearly twice as long as drawn, chin and jaw much darker, collar bottom about 5 px higher|OPEN
his left ear with ring swirl, blush on the cheek edge, shoulder star|left ear with round knob, darker cheek edge with blush, shoulder with star|swirl is a filled knob, cheek edge darker than drawn|OPEN
puffed sleeve in yellow and cream with three stars, cuff, lilac fingertips|puffed ribbed sleeve with three raised stars, ribbed cuff, hand with lilac tips|cloth is even ribs, the sheet has loose hand-drawn knit strokes|OPEN
bib with stitched pocket, crossing strap, two buckles, waistband, fly, soft folds|bib with stitched pocket, thinner crossing strap, two wire loops, waistband, fly, dark fold|fold above the crotch clearly darker than drawn, bag strap thinner|OPEN
satchel with slanted leaf flap, dashed stitching, button, darker strip at left|satchel with slanted flap running on to the right edge, stitches, raised button|flap runs on round the side because one bag must serve the front, side and back drawings|ASK
trouser edge falling to a turn-up with two bulges, round boot below|trouser edge without step, turn-up with two bulges, round tan boot below|outline within about 1 px|SAME
two stitched knee patches, lighter turn-ups, brown boots with curved dark soles|two raised knee patches with tick stitches, turn-ups, tan boots, flat soles|soles are flat below, the drawing curves them about 3 px|OPEN
bottom of the satchel over the trouser side, patch, turn-up and boot|satchel bottom in shade, ribbed trouser side, patch edge, turn-up and boot|bag bottom darker in this light, seam 2 px higher|SAME
near feeler ends in a round ball, far feeler carries the glowing star|both feelers lie behind each other and end in one visible star|front and back drawings show two stars, the side drawing shows a ball|ASK
round lilac skull with cloudy speckles, pointed ear with pink hollow|round lilac skull with faint speckles and white spots, ear with thick rim|the white spots belong to the back drawing and show here, the side drawing has none|ASK
profile with smile corner, nostril dot, round blush, eye set back|profile with eye close to the front, blush below it, smile hardly visible|a smile and eyes placed as in the front drawing cannot show so far back in profile|ASK
ear with ring swirl, blue nape, tilted collar, strap, one large star|ear with knob, darker nape, tilted collar, strap, three smaller stars on cream|the stars follow the front and back drawings, with one more added outside|ASK
pocket seen from the side, diagonal bag strap, waistband, narrowing trousers|bib pocket on a round belly, strap along the front, bag over the waistband|the front drawing needs the bag before the hip, the side drawing behind the hand|ASK
one large star, hand hanging before a small satchel, tail with hollow top|small stars, hand higher before a wide wrapped satchel, thick straight-topped tail|tail lacks the hollow upper edge and is thicker, hand about 10 px too high|OPEN
far leg stepping forward, its boot higher up, patch with ragged edge|far leg slightly forward behind the near one, both boots on one floor line|the drawing looks from slightly above, a model on a flat floor cannot show both|ASK
satchel bottom, side seam down the leg, turn-up with double seam, boot|wide satchel bottom, plain ribbed leg, turn-up with double seam, creased boot|side seam cannot be made out, wrinkles at the back edge missing|OPEN
star at the arch end, lilac ear back fading to mint at the head|bevelled star at the arch end, greyer ear back with a mint root|star has no glow, ear back duller than drawn|OPEN
large mint middle with a narrow lilac rim, four soft pale spots|broad lilac cap over a smaller mint middle, four bright white spots|lilac reaches too far down, spots too white|OPEN
right star and feeler, lilac ear tip, pale blue-mint skull edge|right bevelled star and feeler, lilac ear tip, darker green skull edge|star has no glow, skull edge darker than drawn|OPEN
wavy ear edge, sloping yellow shoulder, cream band carrying a yellow star|wavy ear edge with sharper notches, ribbed shoulder, star on the cream band|notches at the ear bottom sharper than drawn|OPEN
mint nape turning blue-lilac, rolled collar, two straps, V-shaped knit panel|dark blue nape, deeply ribbed collar, two straps, V-shaped knit panel|nape much darker than drawn, collar bottom about 5 px higher, bag strap thinner|OPEN
right ear back with rounded lobe, shoulder slope, star on cream band|right ear back with a pointed lobe, ribbed shoulder slope, star on cream|lobe has small sharp notches where the sheet is round|OPEN
sleeve with three stars, satchel with curling flap and a small tab|ribbed sleeve with three stars, satchel with lower hanging flap and larger tab|flap edge hangs about 3 px lower, tab about 2 px bigger|OPEN
ribbed bib back, waistband, straight strap, curved drop-shaped tail pointing right|ribbed bib back, waistband, slightly wavy strap, fuller drop-shaped tail pointing right|tail fuller, its upper edge less hollow, strap thinner|OPEN
right sleeve with three stars, slanted cuff, hand, curved hip pocket|right ribbed sleeve with three stars, slanted cuff, hand, angular hip pocket|pocket mouth ends in a sharper corner than drawn|OPEN
satchel bottom beside the thigh, trouser edge, turn-up, boot with wrinkles|shaded satchel bottom, trouser edge, turn-up, boot with two cut wrinkles|satchel bottom darker, wrinkles slightly longer|SAME
seat fold below the tail, two knee folds, turn-ups, plain brown heels|dark seat fold, two double knee folds, turn-ups with ridges, redder heels|seat fold too dark, boots redder and darker than the sheet, sole line straight|OPEN
straight ribs down the right leg, bulging turn-up, boot toe outwards|ribs curving inwards at the hip, bulging turn-up, darker boot toe|ribs on the outer hip curve inwards, on the sheet they run straight|OPEN'''.split('\n')
p='work/watch_7/watch.md';o=[]
for l in open(p):
    m=re.match(r'\| (\d+) \| (\S+) \|',l)
    if m:l=f'| {m[1]} | {m[2]} | '+' | '.join(R[int(m[1])-1].split('|'))+' |\n'
    o.append(l)
open(p,'w').write(''.join(o))
V=json.load(open('work/verdicts.json'))
for v in V.values():v[0]=v[0].replace('watch_6','watch_7')
V['15'][1:]=['PARTLY','two short slanted strokes, but nearly twice as long as drawn']
V['8'][1:]=['PARTLY','lilac crown into mint, but at the back the lilac reaches too far down and the nape is too dark']
V['10'][1:]=['PARTLY','rim and pink hollow are there, the swirl is a filled knob and not a ring']
V['11'][1:]=['PARTLY','two arching feelers with a star each; the stars shine but have no soft glow round them']
V['20'][1:]=['PARTLY','thick collar with ribs over the straps, its lower edge about 5 px too high']
V['34'][1:]=['PARTLY','same colour families, boots and trousers redder from behind, chin and nape darker']
json.dump(V,open('work/verdicts.json','w'))
