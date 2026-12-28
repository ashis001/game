---
name: sculpt-3d-model
description: Sculpt a detailed 3D model of anything (character, creature, weapon, armour, prop, building, plant) from scratch, either from a description or idea in words, or matched to a character sheet, concept sheet or picture. Works with Baku (`ba`) first, three.js second, plain WebGL third. Use when asked to create, sculpt, remake or fix a 3D model.
---

# Sculpt a 3D model from scratch

A model is one JavaScript file that describes clay, cloth, metal and hair as maths. The toolkit at the end of this file turns it into a model, lights it, photographs it, and lays it over your reference picture. Changing a number and looking again takes seconds, so quality comes from the **look loop**: build, look at the pictures, write down every fault, fix them, look again. The first round always looks wrong.

There are two ways into the work, and one way of finishing it:

| The user gives you | Follow | Worked example, with every round | Judge against |
|---|---|---|---|
| words, an idea, or only a name | **Path 1**: invent the character, write your own sheet, build it | Dhira, a young monkey scout (`dhira.mjs`) | the user's words and your own sheet |
| a character sheet, concept sheet or picture | **Path 2**: read and measure the sheet, build it, lay it over the sheet | Krodhasura, a three-armed demon (`krodhasura.mjs`); a buffalo demon's head from one drawing (`buffalo.mjs`); a clothed child, in the diary | the sheet, part by part |
| both | Path 2 for everything the sheet shows, Path 1 for what only the words say or the sheet hides | | both; when they disagree, ask |

Both paths write the same file, `brief.md`: a numbered list of everything that must be true of this model. Both end at the same gate, "Compare with the brief": every line is compared with a fresh picture until every line is a MATCH.

## Before you start

**One question.** Ask which look is wanted, unless the request already says it:

> Which look should it have?
> 1. **Low-poly:** few triangles, clear simple shapes.
> 2. **High-poly:** smooth and detailed.
> 3. **Ultra-realistic:** as close to real as possible.

The look decides triangles, detail and checks: see "Which look was asked for". Building from scratch is the normal way and needs no question. Only when the user asks for a ready free model as the start, see "When the user wants a free CC0 model as the start".

**Then work alone.** Judge your own pictures, find the faults, fix them and look again. The user should never be the one who finds a fault you could have seen. Choose sensible answers for small open points and mention them at the end. Stop for the user at these moments only:

| Stop | Show | Go on when |
|---|---|---|
| A download or an install is needed | name, source, licence, size | the user says yes |
| The words and the sheet disagree about something large (number of arms, a man or a woman, the main colour) | both places, and what you would choose | the user answers |
| **The model is finished** | four sides, face, hands, the comparison with the sheet or the brief, and what still differs | the user approves |

When the user reports a fault, fix it **and nothing else**, prove with `close.py --before` that the rest stayed as it was, search the whole model for the same kind of fault, and add it to the faults table.

This needs an agent that can run commands and **look at pictures**. If you cannot open an image, say so at the start: sculpting blind gives a mannequin.

## Which tools, in this order

The shapes are the same with all three, because `kit.mjs` makes them in plain JavaScript. The tool only colours, lights and photographs them.

| Order | Tool | Use it when | Command |
|---|---|---|---|
| **1** | **Baku** (`ba`) | it is installed, or the user allows it. Best light, skin and metal, and the only one with fine brush strokes | `./make.sh` |
| **2** | **three.js** | Baku is missing, or you want a quick round or a page to turn with the mouse | `THREE=/its/folder ./web.sh` |
| **3** | **WebGL** without any library | three.js is missing too. Any browser of today can do it | `./web.sh`, it changes over by itself |

No browser either: `snap.mjs` draws the pictures with Node alone. **Blender is not one of the ways.** Baku brings what it needs; two small helpers (`join_parts.py`, `under.py`) use Blender directly, and you can do without both. Never stop, and never ask for an installation, only because Blender is missing. Every check in this guide runs in all three ways.

## Setup

1. `ba --version` prints a version (tested on 0.7.5). No Baku: go on with way 2 or 3. Node 18+, Python with numpy and Pillow, and `ffmpeg` are also needed. When one is missing, ask the user before installing anything.
2. Unpack the toolkit next to the model, for example into `art/<model>/src`:

```bash
node -e 'const fs=require("fs"),[,g,o]=process.argv;fs.mkdirSync(o,{recursive:true});for(const m of fs.readFileSync(g,"utf8").matchAll(/^```\w* file=(\S+)\n([\s\S]*?)^```$/gm)){fs.mkdirSync(require("path").dirname(o+"/"+m[1]),{recursive:true});fs.writeFileSync(o+"/"+m[1],m[2],{mode:m[1].endsWith(".sh")?0o755:0o644});console.log(m[1])}' 3D_MODEL_GUIDE.md art/mymodel/src
```

   Read this guide down to "Toolkit"; open the code below it only when you need a detail.

3. Prove it works: `./make.sh lamp.mjs lamp draft`, then open `out_lamp/draft_sides.png`. A brass lamp with flowers means the setup is good. `lamp.mjs` is also the short example of the file format.
4. See what is possible: `./web.sh dhira.mjs dhira 1.5` and `./web.sh krodhasura.mjs krod 1.5` (about 15 seconds each), then look at `web_dhira/sheet.png` and `web_krod/sheet.png`. **This is the level to reach.** Read the file that belongs to your path before you write your own: how a face, a hand, a scarf, an armour plate is made. Take the methods, never the numbers.

| Command | Gives | Use for |
|---|---|---|
| `./make.sh model.mjs NAME draft` | plain grey light, about 5 seconds | shape and pose |
| `./make.sh model.mjs NAME light` | real light, small pictures, about 20 seconds | materials and colour |
| `./make.sh model.mjs NAME final` | full size, saves `NAME.blend`, 1 to 2 minutes | delivery |
| `./turntable.sh NAME out_NAME` | 10 second turning video, about 2 minutes, after `final` | delivery |

Put `SHOTS="face,match"` in front to photograph only some views, and `ONLY=Head,Crown` to rebuild only those parts. Run `final` and the video in the background. Finish with `ba --session NAME session.shutdown`.

**No Baku where you work?** Use `web.sh` with three.js, or without it (section "The second and third way"): it needs only Node. No Node either: write the shapes in Python from the formulas below, build joined parts as one surface, and render your own pictures. In a `.glb` Y is up and the front looks towards +Z: write each point (x, y, z) as (x, z, -y).

## How to think

These habits made the good models. Use them on both paths.

1. **Start with who, not with shapes.** Every shape is the answer to a question about this person: why is the back bent, why is the scarf red, why are the hands large? A shape without a reason is filler.
2. **Ask which part carries the feeling.** Anger sits in the brow, youth in large eyes and a short jaw, weight in the hips and feet. Spend most rounds there.
3. **Go from large to small.** Outline, then proportions, then pose, then big forms, then face and hands, then clothes, then surface, then colour, then the last hairs. A fault in a large thing makes all small work on top of it worthless.
4. **Decide between redrawing and adjusting.** When the layout is wrong (the face reads as another creature, the pose is another pose), throw that part away and draw it again. When the layout is right, move numbers by 5 to 20%.
5. **Find the cause before the cure.** "The arm looks weak" is what you see. "The elbow is 38 cm in front of the shoulder, so we look along the arm" is a cause, and it names the number to change.
6. **Be suspicious of what you made.** Before you call it finished, look for the three cheapest-looking places and enlarge them. Zoom in on places nobody asked about: back of the waist, heels, underside, behind the ear.
7. **Every repair disturbs its neighbours.** Look at them in the same round.

## Work as two people

The usual bad result is a **mannequin**: smooth tubes for arms, a ball for a head, clothes painted on. It happens when an agent writes the whole figure once, sees no error message, and stops. Good characters came from the same tools used in another way: **a maker and a watcher**. You are both, one after the other.

- **The maker** changes the numbers of the clay.
- **The watcher** did not see the code. They see only the pictures and the drawing or description, and write down what they see. They are hard to please and never write "looks good" without naming what they compared.

After every picture the watcher writes into `diary.md`, **before** the maker touches anything:

```text
ROUND 7   part: raised arm
SEE       elbow points at the viewer; the forearm looks half as long as in the drawing
COMPARED  drawing: elbow at pixel 498,328 = x -1.06, z 2.75 m.  model: x -1.00, y -.38
WHY       the elbow lies 38 cm in front of the shoulder, so we look along the arm
TRIED     round 5: hand moved forward. FAILED: forearm longer, but the arm is still twisted
CHANGE    elbow y -.38 to -.20, hand up 9 cm
EXPECT    upper arm goes out sideways, forearm stands up
RESULT    (after the next picture) as expected, but the biceps is now too soft
```

Rules of the diary:

1. One entry for each part that is wrong. "Improve the face" is not an entry; "the inner end of the brow is 4 mm too high" is.
2. Give the number before and after. No number means you guessed.
3. Write failures too, under TRIED. The next idea must differ from the ones that failed.
4. Fill in RESULT from the new picture, not from what you meant to do.
5. The figure is finished when the watcher has looked at every part close up in the last round and wrote no new entry. A character takes 8 to 15 rounds, a prop at least 4. A character after two or three rounds is a mannequin.

With a sheet, COMPARED holds measured places on sheet and model. Without one, it quotes the number of a line in `brief.md`. Two files, two jobs: `brief.md` says what must be true, `diary.md` says what was wrong and what helped.

### The watcher's look

The maker cannot see their own faults. While building they decided "the bag hangs at the left hip", so afterwards they look for a bag at the left hip, find it, and are satisfied. The watcher starts from the other end: from the sheet, with no idea what was intended. That one change of direction finds most faults.

**Who.** When you can start another agent, give this job to a fresh one. Hand over only the sheet or the user's words, the pictures and this section; no code, no brief, no diary, no "I think it is finished". Otherwise be the watcher yourself: close the code, and do not open `brief.md` until the form is full.

**When.** After the first round in real light, after every large change, and before you say finished. At least twice for each model: once to find, once on the final build to confirm.

**How.**

1. `python3 watch.py make out_NAME final watch_1` cuts sheet and model into the same windows, sheet left, model right, and writes the form `watch_1/watch.md`. Without a sheet add `--words`: then the close-ups are compared with the user's words and your own sheet. It reads the pictures of `make.sh`. After `web.sh` write `web_NAME light` instead of `out_NAME final`.
2. Open one window. **Look only at the left half** and write what the sheet shows. Then look at the right half and write what the model shows. Only then compare. Writing first stops the eye from repairing the picture.
3. Ask these seven questions in every window. They are in this order because the first ones are missed most:

| # | Question | A real fault it found |
|---|---|---|
| 1 | **Order:** what lies on top of what? Name the layers from the outside in | bag beside the cloak; on the sheet it lay on it |
| 2 | **Extra:** what is in the model and not on the sheet? | a second bag standing 9 cm out |
| 3 | **Missing or covered:** what is on the sheet and cannot be seen in the model? | lower half of the acorn behind the brim |
| 4 | **Thickness:** how wide is it, against the thing next to it? Position and length can be right and width wrong | thin fingers with the tips in the right place |
| 5 | **Turn:** which faces can I see: front, side, top? How is it tilted? | the bag showed its side, the sheet its front |
| 6 | **Count and shape:** how many; round, square or pointed; where are the corners? | six leaves for eight |
| 7 | **Edge and surface:** torn, stepped, blotchy, poking through? | cloak torn beside the bag |

4. Write each difference with its size and the likely cause, and the verdict: `SAME`, `OPEN` or `ASK`. In doubt it is OPEN. Never write "small, does not matter": the maker decides the order of repairs, not whether a fault exists.
5. Judge colour only with `colours.py`. The eye is fooled by the light and the background.
6. Only now read `brief.md`. A fault you found although all its lines said MATCH means that a line is missing or too weak. **Add the line first,** then repair the model.
7. The maker takes the OPEN lines, largest first, at most five a round, each with a diary entry.
8. After a repair, look at three places: the repaired part, everything that touches it, and the same spot from behind and from below. A repair that fits the drawing often tears something the drawing does not show.
9. Build the final model, `watch.py make` into a **new** folder, and look again as if for the first time. Done when `python3 watch.py check watch_2 --model out_NAME/parts_final/parts.json` prints `THE WATCHER FOUND NOTHING MORE`.

The tool can count words, not see. If you fill the form without opening the pictures, it passes and the model stays wrong.

**How one fault was found and cured, start to end.** *Left half:* "Brown satchel lies on the lower left corner of the cloak, its front turned to me, left side panel visible, cloak edge runs behind it." *Right half:* "Satchel hangs to the right of the cloak, I see mostly its side, cloak edge ends before it." *Difference:* order wrong and turned too far. *Why:* bag centre 670, that is the middle of the body from front to back; the cloak there reaches forward to about 700. *Brief:* it only said "satchel at his left hip", so a line about the layers was added. *Repair:* centre 670 to 703, turned to the viewer. *Looked again:* right in front, but in the side view it was now too far forward: 703 to 695. *Neighbours:* cloak torn beside it, so the dent was made in finer steps. *Looked again:* clean from front, side and below. One fault, three rounds, and each round began with looking, not with changing.

**Mannequin test, on the bare body, before any clothes.** One yes means: go on with the body.

- Could this body belong to any other character?
- Do arm and thigh have the same thickness all along?
- Seen from the side, is the body one straight column (no curve in the back, neck not leaning forward)?
- Is the join of arm and chest a line, not a stretch of muscle?
- Do the hands look like mittens or forks? Are knees and elbows missing?
- Is the head a ball with things stuck on? Is there no eye socket, cheekbone or jaw edge?

## Part by part: the method for anything

An agent that is told "check the hands" checks hands. Give it an alien, a clock or a temple and it has nothing to check, so it invents plain lumps. So this method names no body part. **You find out which parts this subject has, and every one of them gets the same treatment.** An alien without neck or fingers simply has other lines in its list.

### Step 1: make the list, `parts.md`

Go over the subject from the outside in and from the top down, once for each view. One line for each part in each view that shows it:

```text
| part | view | box | how it is shaped | how it meets its neighbours | what is on it, counted |
|---|---|---|---|---|---|
| feeler left | 0 | 212,40,38,96 | thin stalk, bends out, ends in a flat leaf | grows out of the brow, skin folds round the root | 9 rings, 2 dark spots, 1 split tip |
| back shell | 2 | 180,150,140,120 | low dome of plates, wider than the waist | plate edges lie over the soft skin | 7 plates, 1 ridge, about 30 pores |
```

- **What is a part?** Anything a stranger could point at and name, or anything with its own edge, colour or material. When you hesitate between one part and two, take two. A box that holds more than a third of the figure is refused: divide it.
- **view** is the number of the `match` entry. The same part seen from the back is a new line, because it looks different there. **What only the back view shows is forgotten most often.**
- **box** is `X,Y,W,H` in sheet pixels, tight round the part. Enlarge the sheet to read it.
- The last three columns are written **from the sheet, before you build**. Count. "Some folds" is not an answer; "3 big folds from the left shoulder, 1 seam in the middle" is. When a part is really bare, write `none` and why: you will be asked about it.

```bash
python3 parts.py list parts.md web_NAME/parts/parts.json       # or a small file {"match":[...]} before anything is built
```

It paints everything blue that belongs to no part. Go on until it prints `THE LIST IS COMPLETE`. A list made from memory of what such a thing "usually" has fails here, and that is the purpose.

### Step 2: build each part in three sizes

For every line, in this order, and never the next size before the one above it is right:

1. **Big form:** outline and thickness from this view and from the side. With a sheet, draw its outline with `outline.py` and build from those points. Not a ball, tube or box, unless the sheet draws one.
2. **Medium forms:** at least three things that change its surface: fold, ridge, dent, plate, muscle, groove, seam, step. They come out of its last column.
3. **Small things and edge:** what is counted there, then the rim: rolled, torn, stitched, sharp, worn. Most cheap-looking parts have the big form and nothing after it.

And one thing between parts: **the border.** At every place where two parts meet, decide what happens: grows out of, lies on, is tucked under, is pressed in, hangs from. Build that. A part that simply ends inside another looks stuck on.

### Step 3: let the numbers judge each part

```bash
python3 parts.py test parts.md web_NAME/parts/parts.json web_NAME/NAME.glb parts_1
```

It photographs the model from the views of the sheet, cuts out each part and writes `parts_1/NN_part.png`: sheet, model, and the difference (blue: missing form, orange: too much, red: a drawn line that the model does not have). It measures:

| Word | Meaning | Limit | Usual cause |
|---|---|---|---|
| SHAPE | how much of the outline agrees in this box | 85% | size, place or turn is wrong; do this first, the others depend on it |
| PLACE | another colour than the sheet has at that spot | 20% | something lies on top that should be under it, is shifted, or is painted wrong |
| LINES | drawn lines that the model does not have | 20% | folds, seams, plates or ornaments not built |
| PLAIN | an empty place larger than on the sheet, or too little detail | 1.35 times | step 2 stopped after the big form |
| BACK | bright pink in the picture | none | the surface is inside out or open: a game engine shows a hole |

Repair from the largest fault down, then test again into a new folder. It ends with `EVERY PART IS CLOSE`.

**Your own marks do not count before these numbers do.** An agent once filled 44 lines of its brief with MATCH 41 times; the numbers said that not one of 20 parts was close. When the brief says MATCH and this test says WEAK, the test is right until a picture proves that the sheet itself is the reason. Then write the reason and ASK. Never move a box or cross out a line to make a number better.

**The numbers cannot see beauty.** A part may pass and still look cheap, lifeless or wrong in the hand. After the test, open every picture and ask the ten questions. Test the light version (`--max`) as well: it often loses exactly the small things you built.

**Not on the sheet, or no sheet:** put `-` as the view and a camera as the box (`x,y,z,size,turn`, metres, as in `closeups`). It then looks for empty places and pink ones in the model alone, and names every piece of the model that is missing in the list.

### Step 4: look as closely as the user will

The user does not measure outlines. They look at the one thing they care about, large, from the front, the side and between, often in another viewer than yours, and they remember how it looked last time. A model can pass step 3 at 98% and be refused at first sight. So do what they do, **before** they do it, and do not hand over until this step is clean. It works for any subject; what "the thing they care about" is, you decide first:

1. **Name the heart of the subject:** the one to three places by which people recognise it (a face, a badge, the front of a car, the blade of a sword, the door of a temple). In `parts.md` every single thing in it gets **its own line and its own tight box, in every view that shows it**. "Front, with two lamps, a grille, a badge and a bumper" is one line that hides a wrong badge; make it five lines or more. `close.py` says `DIVIDE` when a box holds four things or more.
2. **Run it:**
   ```bash
   python3 close.py parts.md web_NAME/parts/parts.json web_NAME/NAME.glb close_1
   python3 close.py parts.md web_NAME/parts/parts.json web_NAME/NAME.glb close_2 --before last/NAME.glb --meant "badge,left lamp"
   ```
   It photographs the model in the even light of a drawing and enlarges every part to the same size: sheet, model, sheet lines in cyan on the model, version before.

   | Word | Meaning | Usual cause, and what to do |
   |---|---|---|
   | DIVIDE | several things in one box | give each its own line, run again |
   | LINES | drawn inner lines are missing on the model, or lie elsewhere | outline right, inside guessed. Read the points off with `outline.py --line`, move the form there |
   | EXTRA line | the model shows a line nobody drew | a fold where two shapes or two rows of numbers meet, a dent, a seam: blend wider, smooth the numbers across |
   | TONE patchy | one colour is much less even than on the sheet | painted shade on top of real shade: take the paint away first; then look for a fold |
   | COLOUR | hue, strength or brightness of the main colour is off | change it by the numbers printed, not by eye |
   | CHANGED, not meant | a part you did not want to touch looks different | undo that part. See rule 5 |

   **A sheet with ink lines round everything:** a model has no ink, so every such line counts as missing. Measure how wide the drawn line is in sheet pixels, times 3, and add `--ink 3` (or that number): the model gets the same lines for the comparison only. Paint only those lines on the model that mark a real seam, fold or border. **Very small boxes** (under about 25 sheet pixels) make a shift of one pixel look large: there the picture decides, not the word.

   **Measure the heart of the subject by hand as well:** width, height and distance of its three to five main features, sheet against model, in the diary. A mouth 12% too wide was marked SAME three times and found only when somebody had to write both widths down.

3. **Open every picture, also of the parts that pass.** For each one ask: if I cover the left half, would I still know it is the same thing? Which line of the cyan drawing has no form under it? Is a border between two parts soft where the sheet has it soft, and sharp where it is sharp? Does something look stuck on, like a ball on a plate?
4. **Turn it.** The sheet's own views, then 30 to 45 degrees between them, where faults hide that fit both views. Then **a second light and another viewer:** open the finished `.glb` on a dark ground without your own page. Shine that turns dark paint grey, folds and dark bands show there first.
5. **Change only what was asked.** Keep the version the user saw last as `last/`. When they name one part, that part is `--meant`, everything else must not be CHANGED. An improvement nobody asked for is a new risk: people have already accepted the rest. When they say "the one before was better", put exactly that version back from `last/`, then carry over only the parts they did not complain about.
6. **Repeat, largest fault first, until** every line passes, or the line has a reason in the diary that the sheet itself causes (its views disagree, the paper is blurred, a thing hangs in front). At most five changes a round; a new folder each time.

**Measure the finished file, never a step before it.** When something still happens after the shape is measured (making it slimmer, bending, reducing triangles), it moves forms that were right. Run step 3 and 4 on the file you deliver.

**When two views of the sheet disagree** about the same height or width, measure both, write the two numbers, build the one the user will look at first, and say so in the report. If they refuse that one, only then go between the two.

**Turn every sentence of the user into a line that a check can fail.** "It looks wrong" becomes: which part, in which view, which of the words above. Fix it, then search all other parts for the same word. Only ask when no picture shows what they mean.

**What it cannot see:** likeness, beauty, expression. In its first test a refused face and an accepted one differed by only a few points; what separated them was `CHANGED, not meant`. In a part full of ornament a line is always near, so a demon's belt mask passed although its horns were plainly larger than drawn: for such parts take a smaller box round each piece and trust the picture. For metal ignore COLOUR, because this light shows no reflections. Its limits were set on one stylised person and are not laws. The pictures decide.

**What to ask the user for,** once, at the start, when the likeness of a real person or product matters: the coloured sheet **and** the same drawing as clean outlines, front and side at the same height, as large as possible. Outlines give the shape, the coloured sheet gives colour and light. Do not wait for it: start with what there is.

## Path 1: from a description, or from your own idea

You have words and no picture, so nothing can tell you that a shape is wrong, except a sheet that you write yourself first. **Invent on paper, then build what is on the paper.** Agents that skip this build "a man with a crown".

### 1.1 Collect the words, then the gaps

Put every fact from the user into `brief.md` as its own line, in the user's words, marked **G** (given). Given lines are fixed: you may never trade one away. Then list what is missing and invent it, marked **I**. You may change an I line later, but on paper first.

### 1.2 Answer who this is

Write a short answer to each, then the shape it leads to. If an answer leads to no shape, dig further.

- Age, body, height, health? What do they do all day, and what has it done to back, hands, feet and skin?
- What do they want, and what are they afraid of? What does the face do when nobody is looking?
- Where do they live, how warm is it, what is cloth made of there? What is worn out, repaired, or a gift?
- What do they carry, and why that? Every prop tells one piece of the story, or it goes.
- **What must they never look like?** An existing character, a sacred figure, a cliche. Write the features that would cause it, and forbid them by name.
- What would a friend recognise from 50 metres away, as a black shape?

### 1.3 Turn the answers into choices with numbers

This is how Dhira came about. The request was one line: a young monkey-folk soldier, a frightened village lookout who becomes brave.

| Fact about the person | Choice | Number in the model |
|---|---|---|
| Young, not yet strong | large head, slim arms, short jaw | 1.46 m tall, about 4 heads; upper arm radius 3.1 cm, first made at 3.6 and too grown-up |
| A lookout: his work is seeing | the eyes are the main feature, amber on brown fur | eyeball radius 4 cm on a head 27 cm wide, iris large, one light spot |
| Frightened, but stays | small closed smile with one corner alive, brows a little raised | mouth 9.8 cm wide, a curve and not a line, corners dimpled |
| Must be liked at once | round shapes everywhere, nothing pointed but the hair | cheeks, ears, muzzle all built from ellipsoids melted 2 to 5 cm |
| Lives in warm hills | bare chest, cotton dhoti, bare feet that can grip | dhoti ivory with maroon and gold border |
| A guard must sound an alarm | conch on a cord at the chest | the one white thing on him, so it is noticed |
| Poor village, no armour | bamboo staff, leather wrist bands, ankle wraps | staff longer than he is |
| Seen from far away | one strong red accent that moves: the scarf with two long ends | `#c22c12`, used nowhere else as a large area |
| Must never look like the sacred Hanuman | no crown, no mace, no gold jewellery, no big muscles | forbidden lines in the brief |

Look at the pattern: fact, choice, number. Fill the same table for your character before any code. Then settle:

- **Shape language:** round and friendly, square and steady, or sharp and dangerous. Everything on the character follows it, also buttons.
- **One outline feature** (his: wind-blown crest, curling tail and scarf ends) and one place for the eye to rest (his: the face).
- **4 to 6 colours**, one of them the accent, light against dark where you want people to look.

**When the words are only one line,** for example "make an alien", the danger is greatest: you would build the first picture that comes to mind, a grey head with big eyes, and leave everything else plain. So let one answer pull the next one. This works for a creature, a tool or a building alike:

| Question | Example answer | What it becomes on the model |
|---|---|---|
| Where is it from, and what does that place do to it? | a dark, wet cave world | pale skin, thin where the light glows through, drops on the back |
| How does it move, or how is it used? | it climbs walls | six limbs, broad pads with grooves instead of fingers |
| How does it eat, see, breathe, or: how does it work inside? | it feels sound | no eyes; four feelers with rings, a plate that trembles |
| What protects it, and where is it weak? | overlapping plates on the back, a soft belly | 7 plates with worn edges, folds between them |
| What has happened to it? | an old fall | one plate cracked and grown together badly |
| What is it made of? At least three materials that differ | wet skin, dull shell, glassy pads | three surfaces and three ways they meet |
| What would nobody expect? One thing only | it carries its young in a fold | the place where the eye rests |

Then write its `parts.md` with the camera form: **12 lines or more for a creature or person, 8 for an object**, each with form, border and at least three counted things. If you cannot fill a line, you have not yet invented that part. Do it now, on paper, not with the clay.

### 1.4 Write your own sheet

Now write the brief as if you described a drawing to someone who must copy it: 25 lines or more for a character, 10 for a prop. Cover outline, proportions, pose, head, face, hands, feet, every garment (material, thickness, how it is fastened, how it is worn), props, colours, surface, back view, feeling, and what is forbidden. Each line must be answerable from a picture:

| Weak line | Line that can be checked |
|---|---|
| He looks brave | Chin level, chest open, brows raised at the inner end, corners of the mouth up |
| Nice fur | Locks 4 to 6 mm wide, 3 to 5 cm long, falling down and back, cream on chest and cheeks |
| Big scarf | Scarf goes twice round, hides the neck fully, two ends hang on his left to the hip |

A complete example is `dhira_brief.md` in the toolkit: 26 lines, each with the picture that proves it.

Take the body numbers from "Get the exact shape", part B. Every character gets its own.

**Done when** another agent could build the same character from `brief.md` alone, `brief_check.py` accepts the file (it then lists every line as open), and `parts.md` has no empty field.

### 1.5 Build it, and let the pictures argue with the brief

Follow "Build it" below. In Path 1 a round can show that the **idea** was wrong, not the clay. Then change the I line first, note why in `diary.md`, and change the model after it. Never bend a line afterwards to fit what you happened to build.

**Dhira's real rounds.** Picture: `guide_pictures/dhira_rounds.jpg`.

| Round | What the picture showed | What was changed |
|---|---|---|
| 1 | Hair like a pinecone, a grown human face, a blank mouth. Every part was there, and it was not him | Not adjusted: **drawn again**. New outline for the bare face (11 points), new places for brow, nose, lids; a smile; a new kind of hair lock with grooves, sunk root and pointed tip |
| 2 | Now a lively young monkey. Hair stood off in a clump, bald gaps, visible seams | Hair rooted on the raised surface instead of the skull, spacing 12.5 to 10.8 mm, crest in 13 rows, pleats redrawn |
| 3 | Reads well. Seams in rings of cloth, everything still too smooth | Ring ends joined, strands coloured along their length, 51 brush strokes on face, hands, feet and cloth |
| 4 | First real light: pale, washed out, arms too heavy | Colours richer (fur `#b0713a` to `#a4622c`), arms slimmer by a sixth, fur finer |
| 5 | "This looks like a hero", so the search began for what was still cheap: black nostrils, plastic scarf, wrong reflections in the pupils | Nostril colour softer, cloth shine .5 to .18, light spot moved |
| 6 | Whole figure fine. Zoomed into places nobody had asked about: conch floats 1.4 cm in front of the chest, heels too flat | Conch and cord moved onto the chest, heels rebuilt, a small light added for the eyes |
| 7 | A faint cross-shaped patch on both cheeks, seen only in the large face picture | Final video stopped. Colour jumps measured along the cheek: a wide brush stroke had followed the edges of the mesh. Brush setting changed |
| 8 | Clean from four sides and close up | Finished |

Three things to copy: the first head was thrown away without regret; "good" was the signal to start zooming in; a tiny flaw stopped the final render.

## Path 2: from a character sheet

The sheet is the judge now. Your taste counts only where the sheet is silent. The aim: someone who knows the sheet recognises the model at once, and finds every labelled thing on it.

### 2.1 Read the whole sheet before you measure

Look at it at full size, then cut it into 4 to 8 pieces, enlarge each three times and look at every piece:

```bash
ffmpeg -i sheet.png -vf "crop=W:H:X:Y,scale=3*iw:-1" piece.png
```

A sheet has more than a front view. Use everything on it. This is what Krodhasura's gave (`guide_pictures/krodhasura_sheet.jpg`):

| On the sheet | What it is good for |
|---|---|
| Front view | widths, pose, what overlaps what. The main judge |
| Back view, turned a little | straps, hair length, back armour. It also proved the number of arms |
| Head drawings | shape of the horns, the profile of nose and jaw that the front view cannot show |
| Weapon and badge drawings | exact outlines, traced in their own pixels |
| Size chart, "14 ft", next to a human | the real scale: 4.27 m over 607 pixels, so 7 mm a pixel |
| Black outline in the size chart | what must be readable from far away |
| Colour squares | the palette, checked against pixels of the front view |
| Written labels | every label is a part that must exist, so it is a line in the brief. Spelling mistakes in the sheet are not part of the design |
| A second form ("Phase 2") | not asked for: say in the report that it was not made |

**Count, never assume.** Limbs, fingers, horns, straps, layers, spikes, rings. A person has two arms, so an agent sees two; Krodhasura has **three**, one on his left and two on his right, and only front, back and black outline together proved it.

**When the views contradict each other,** believe what two of them agree on; then the front view; then the detail drawing for shapes inside a part. Write down the choice for the user. **What no view shows,** invent with Path 1, in the style of the rest, marked I.

**One thing drawn in two places** (a bag in front of the hip from the front, behind the hand from the side) cannot be right in all views. Count the views: the place that two of them show wins, then the front. In the view that loses, still give it the drawn **outline**: the right size, the same round corners, the same fittings. A shape stretched to satisfy two views turns into something else in the third (a satchel became a belt), and that is what the user sees first. Look at it from 45 degrees too, and name the conflict in the report.

**Never build the average of two views.** An acorn on a hat sat at the front in one drawing and 9 cm further back in another. Built between them, it was half hidden behind the brim and wrong in both. Choose one view, match it exactly, and mark the line ASK. **A thing seen in only one view** must stay hidden in the others: a second bag that only the back view shows belongs behind the hip, not beside it.

**Which side does the side view show?** Often the artist drew it facing the wrong way. Look for a one-sided thing (bag, badge, parting): if a figure facing right carries on this near side what the front view puts on their left, the drawing is mirrored. Then flip the whole sheet once and use the copy for this view:

```bash
ffmpeg -i sheet.png -vf hflip sheet_mirrored.png     # a crop X,Y,W,H becomes (sheet width - X - W),Y,W,H
```

In `match`, `turn:0` shows the front, `turn:180` the back, `turn:270` the model's left side with the face pointing left.

**Write the order of layers,** from the outside in, for every place where things overlap: "bag over cloak over strap end over trousers". An outline cannot show it, so it needs its own line in the brief.

### 2.2 Write the brief from the sheet

One line for each visible thing: name, material, colour, where it sits in pixels, left or right, what covers it, how many. Every line is marked **S** (sheet) and names the crop `X,Y,W,H` where it can be seen. Read colours from pixels, then lift them a little, because a painting already contains shadow. Say also what the sheet makes you feel, and which lines of the drawing do it: heavy, slow, cruel: low brow, jaw wider than the cheeks, head sunk between the shoulders.

The parts themselves, their boxes, borders and counted details go into `parts.md` (see "Part by part"). The brief keeps what is not a part: proportion, pose, layers, colours, feeling, labels.

**Done when** `parts.py list` prints `THE LIST IS COMPLETE`, and every label has a line in the brief.

### 2.3 Measure

Follow "Get the exact shape", part A: `trace.py read`, the table of joints, `lengths`. Every number in the model file is then a pixel of the sheet times one scale.

### 2.4 Build in the order that shows mistakes early

For Krodhasura: scale and joints first; then bare body, hands, face and horns, photographed alone; then hair; then armour, clothes and weapons; then the camera that matches the sheet; then surface and colour. Armour hides nothing that is badly posed.

### 2.5 Compare five ways, every round

1. **Overlay** of the whole figure (`match`, written by `make.sh`): scale, outline, pose. The scale comes first. While it is wrong, every other comparison lies.
2. **Same window side by side**, enlarged, on one grid, for every hand, arm, foot, face, weapon and badge: `./compare.sh sheet.png CROP out_NAME/light_match0_raw.png X,Y,W,H part.png`. CROP is the crop of the `match` entry, X,Y,W,H the window in sheet pixels. Read the corners of each shape off both grids; one square is 25 sheet pixels, so 25 times `k` metres. **The overlay hides local faults; this finds them.**
3. **Part test,** `parts.py test`: every part against its own place on the sheet, in numbers. It finds what you no longer see: the plain part, the missing line, the part nobody looked at.
4. **Turned views** at 40, 90 and 180 degrees: a match from the front proves nothing about depth.
5. **The user's look,** `close.py` ("Part by part", step 4): inner lines, evenness of colour, and what changed although nobody asked.

Write each difference with its size: "sheet: fist 47 pixels wide, model 39". Then change that number.

**Then colour, as numbers.** `python3 colours.py sheet.png CROP out_NAME/light_match0_raw.png hat:300,150 hair:255,203 ...` with a point in the middle of each large colour, away from lines and shadows. It first takes out the light that lies on everything, then names the parts whose colour is really different. Do not trust your impression: colours that looked too pale by eye were darkened, and the numbers then showed them further from the sheet than before.

`make.sh` deletes the pictures of its last run in the same mode. Copy them to `work/r1`, `work/r2`, ... after every round, or you have nothing to compare the new round with.

**Props drawn from above, or at an angle,** cannot be scored with `match`, which looks straight ahead. Put sheet and model side by side with the camera raised (`high` in `closeups`; below 0 it stands under the floor of the web page and shows black, so look from below with `snap.mjs` on a model turned over, or with `under.py`) and judge parts, counts and proportions. Give each prop its own small model file, and one more file that puts everything together.

**Krodhasura's real rounds.** Pictures: `guide_pictures/krodhasura_match.jpg`, `guide_pictures/krodhasura_arm.jpg`.

| Round | Compared with the sheet | What was changed |
|---|---|---|
| 1, bare | body like a pipe, arms thin, chest and back without groups of muscle | arms 20% thicker, chest and back wider, muscles melted wider; camera that matches the sheet added |
| 2, dressed | first full demon. Everything there; lion heads, belt demon, ribs and face were weak copies | face, both lions, belt demon, ribs, legs and sword rebuilt against their detail drawings; skin colour less blue |
| 3 | much closer. Ribs, brow and mane still lumpy, stance too narrow | wider and lower forms, wider stance, then the first real light |
| 4 | metals black or like yellow plastic, belly cloth and buckle dull, ribs still loud | metal colours greyer, a brighter room for metal to mirror, three ribs instead of four |
| 5 | back view, wrist, cloth colour | ribs softer once more, knob at the wrist removed |
| 6 | a new number check said that parts of the crown and necklace had shrunk to nothing. No picture had shown it | the cause fixed in the tool, so in all models |
| **called finished** | **and the user saw at once: the sword hand is wrong, the arms are weak** | |
| 7 | each hand and arm on the grid beside the sheet, for the first time | hands rebuilt so that the fingers close on the handle, three hand sizes instead of one, stronger arms, claw hand shorter and thicker |
| 8 | the raised arm fitted from the front and was twisted from every other side | elbow moved outwards, forearm upright, checked from four directions |

The two lessons that cost most: **put every hand and arm beside the sheet before you say "finished"**, and **look at every limb from a side the sheet does not show**.

## Build it (both paths)

### Block in every part

Build all parts rough before detailing one. Use the building block that fits (see "Building blocks"). Put each repeated thing in a function: one finger, one plate, one strand. For a character, get the bare body, hands and face right first, then dress it. Work in metres at true size, Z up, facing -Y; the picture's left is -X. For a hand that holds something, place the object first, then the hand on it, then the wrist, then the elbow. Buildings and vehicles are sized against a 1.7 m person: door 2.1 m, step 0.17 m, railing 1 m.

Done when every part of the brief is visible in `draft_sides.png`, and the outline is right in all four views and in the overlay.

### Run the look loop

Every round: make the pictures, let the watcher write (next section), fix the biggest shape faults first, then surfaces, then colour. Details of a round are in "Check and fix". Read the terminal too: `HOLE` and `FLAT` name parts that are broken. Move to `light` as soon as the shapes hold, because materials change the look more than small shapes do. Give every important part its own close-up in `closeups`.

Done when "Finished" in "Check and fix" is true.

### Add the finest layer

Three sizes of detail make a surface believable: big forms, medium folds or muscles, small pores or scratches. The materials add the small layer. You add the medium one, plus colour that follows shape: `cavity()` gives darker creases, `noise()` breaks up flat areas, edges and tips go lighter, thin skin goes warmer.

Then sculpt by hand with `brush()` strokes, passed to `M.done({strokes})`: eyelid and smile creases, veins, knuckles, tendons, chips, dents, cloth gathers. These break the perfect look of formulas.

### Pass the gate: compare with the brief

`brief.md` is a table, and `brief_check.py` reads it. One line, one thing that must be true:

```text
| # | from | group | must be true | picture | verdict | what the picture shows |
|---|---|---|---|---|---|---|
| 1 | G | outline | crest, tail and scarf ends stand out in the black shape | out_x/light_sides.png | MATCH | all three leave the body outline in front, side and back |
| 2 | S | hands | upper right fist is as wide as the shaft is long between guard and lion | cmp_fist.png | PARTLY | fist 39 px, sheet 47 px: 17% too small |
| 3 | I | clothes | scarf hides the neck fully | | | |
```

- **from:** G given by the user, S seen on the sheet, I invented. **group:** outline, proportion, pose, head, face, hands, feet, clothes, props, colour, surface, back, feeling, forbidden (add your own).
- **verdict:** MATCH, PARTLY or NO. **what the picture shows:** what you see there now, with sizes; not the wish repeated and not "looks good".
- With a sheet, the picture for a part is its `compare.sh` picture, so that sheet and model are both in it.
- **PARTLY** is work you can still do. **ASK** is a thing only the user can decide, because the sheet contradicts itself or the tool cannot do it. An ASK line also says what you built and why. "It was hard" is PARTLY.
- `brief.md` and `diary.md` exist before the first picture. Written afterwards, they only describe what you happened to build.

```bash
python3 brief_check.py brief.md --model out_NAME/parts_light/parts.json     # or web_NAME/NAME.glb
```

It counts a line as open when it has no verdict, no picture, a picture older than the model, an empty remark, or a verdict other than MATCH. So after a change you look again; old answers do not count. It prints the next lines to work on. It cannot see: a false MATCH passes, and only you are cheated by it. Open the picture for every line, then write.

This finds real faults. When Dhira's brief was written, the line "five separate fingers" named the picture `hand_outside`, and that picture showed the sash: the camera stood on the wrong side of him. Nobody had noticed before a line asked for it.

**The blind test, once before the end.** Forget the brief. Look only at the four sides and the face and write ten sentences: who is this, how old, what do they do, what do they feel, what are they wearing, which part is cheapest? Then compare with the user's words or the sheet. Where your ten sentences and the brief tell different stories, the model is wrong even if every line matches: add the missing line and go on.

**Done when** `parts.py test` prints `EVERY PART IS CLOSE` for the file you deliver, `close.py` prints `NOTHING LEFT FOR THE USER TO FIND BY NUMBERS` (or each open line has its reason from the sheet), `brief_check.py` prints `EVERY LINE MATCHES`, `watch.py check` prints `THE WATCHER FOUND NOTHING MORE` for the final build, the blind test tells the same story, and "Finished" in "Check and fix" is true. A line that cannot be reached (the tool cannot do it, the sheet contradicts itself) gets the verdict `ASK` with the reason, and goes into the report to the user. Never call it MATCH.

### Deliver

Open the saved file in a viewer (`node web.mjs model.glb view` makes one) and confirm part count, materials and no missing files. Send the pictures, with the overlay when there was a sheet. Say plainly what differs from the sheet or the words, what you invented, and what was not made.

When a fault appeared that this guide does not list, add it to the faults table, and add any helper you had to write to the toolkit.

## Get the exact shape: every body is new

**There is no standard body in this guide.** The numbers in the example files belong to those characters alone. Never copy, scale or start from them, and never reuse the body of your last character: a body that was not measured for this character comes out as a mannequin.

Accuracy does not come from a good eye. It comes from reading numbers off the drawing and measuring the model against it, again and again. Do these steps in this order.

### A. With a drawing or sheet (Path 2)

1. **Cut out one view.** Choose a crop `X,Y,W,H` that holds one figure. Find the pixel row of the top of the skull (not hair, crown or horns) and of the soles, and decide the real height between them.
2. **Let the tool read it:**
   ```bash
   python3 trace.py read sheet.png 300,60,590,665 83,712 3.8 out/front
   ```
   Open `out/front_grid.png`. The red line must run round the figure and nothing else. A soft painted shadow on the ground is the usual intruder: raise `--tol` to about 75, or cut it away. When neither helps (a shadow as dark as pale cloth), paint the shadow and guide lines over with the paper colour in a **copy** of the sheet, and use that copy in `match` too, because `parts.py` and `close.py` know no `--cut`. Shadow, smoke, text or a neighbour inside the line: add `--cut x0,y0,x1,y1`. Bits missing: lower `--tol`. A part with the colour of the paper (white shirt on white paper) shows as a hole with a red rim: the tool names a pixel in it, add `--fill x,y`. `parts.py` takes `--fill` too. The tool prints the `match` entry and, every 4% of the height, where the figure starts and ends in metres.
3. **Read the joints off the grid picture.** Write this table into `brief.md`, with pixel numbers from the yellow labels. Clothes hide joints: find them at the bend, where folds meet, or halfway between two known ones.

   | Point | pixel x, y | half width there, pixels | depth y and where it came from |
   |---|---|---|---|
   | skull top, chin, neck, shoulder L and R, elbow L and R, wrist L and R, ribs, waist, hips, crotch, knee L and R, ankle L and R, toe tip L and R | | | side view, back view or anatomy |

   At least 20 rows. Read left and right separately: a drawn pose is never symmetric. Count the limbs again.
4. **Turn the table into clay** with `body.mjs`. One function turns pixels into metres, so every number in the file is a number from the drawing:
   ```js
   import {body, lengths} from './body.mjs';
   const k=.00604, cx=662, g=712;                                                  // printed by trace.py
   const R=(y,left,right,front,back,n)=>[(g-y)*k,((left+right)/2-cx)*k,(right-left)/2*k,front,back,n]; // one slice of the trunk
   const P=(x,y,depth,r,name)=>[(x-cx)*k,depth,(g-y)*k,r*k,name];                   // one point of a limb
   const b=body({torso:[R(545,628,705,-.2,.22), R(430,590,752,-.36,.36), R(355,608,740,-.36,.32), R(275,588,740,-.42,.42), R(225,625,705,-.18,.3) /* bottom to top, 8 or more */],
     limbs:{armR:[P(588,250,.05,33,'SH'), P(550,288,-.08,31), P(512,315,-.2,25,'EL'), P(500,285,-.24,27), P(495,255,-.25,20,'WR')] /* armL, legL, legR, a third arm, a tail */}});
   lengths(b.J); M.part('Body','Skin',()=>mesh(b.f,...b.box,.01),colour);
   ```
   The trunk needs a slice wherever its width changes: crotch, hips, waist, lowest rib, chest, armpit, collar, neck. A limb needs a point at every joint **and** at the thickest place between two joints.
5. **Depth.** Do the same with the side view: `read` it, then take front and back edge of each slice from its table. No side view: chest depth is 0.65 to 0.75 of its width, waist 0.7 to 0.8, a fat belly 0.9 to 1.1, neck 1. Then `lengths(b.J)`: `UNEQUAL` means an elbow, knee or wrist lies nearer to or further from the viewer; change its depth until left and right agree within 10%. Drawings often show a limb shorter than it can be: keep the real length and let the joint move a little in the picture. People notice a short limb long before a shifted elbow.
6. **Measure the model against the drawing**, before any muscle, cloth or colour:
   ```bash
   ./make.sh model.mjs NAME draft && python3 trace.py score out_NAME/parts_draft --bare
   ```
   It names places where the body sticks out of the drawing, in centimetres, with the picture pixel. Move that slice or point by that number. `--bare` is done at 97% inside, with nothing wider than 2% of the height. Being inside is not enough: in `draft_match0.png` naked places (face, chest, arms) must fill the drawing to its edge, and clothed places stay smaller by the thickness of the cloth.
7. **Again when dressed**, without `--bare`, after every round. Work down the list from the top: `MISSING` add clay, `TOO MUCH` take away. Done at 90% agreement for a clean drawing, with no difference wider than 3% of the height that you cannot explain in `brief.md` (smoke, loose hair, a line of text). Pass the same `--cut` and `--tol` as before.
8. **The same for every view on the sheet**, one `match` entry each, `turn` 180 for the back, 90 or 270 for a side. A figure that fits only from the front is wrong in depth.
9. **Then the small shapes the same way.** Face, hand, weapon and crown each get their own crop and their own table: eye corners, nose wings, mouth corners, jaw corner, ear top and bottom. Check with `compare.sh`.

The outline of the figure cannot show what lies inside it. For that, draw the outline of each part (next section) and compare positions with `compare.sh`.

### Draw the outline of every part: `outline.py`

`trace.py` draws the red line round the **whole figure**. That is one line, and it ends where the figure meets the paper. A collar, a blade in a hand, a plate on a shoulder, a window in a wall lie inside it. For those draw the red line round **each part**, with this tool. It works for anything that has an edge or a colour of its own. Picture: `guide_pictures/outline_tool.jpg`.

1. **Choose the best drawing of the part.** A detail drawing beside the figure is better than the small version on the figure. The more pixels, the better.
2. **Draw a box** round it, a little larger than the part.
3. **Mark it.** Enlarge the box, look, and give places in sheet pixels, as single points or as strokes:
   - `--in`: strokes along the middle of the part, through **every** colour and shade it has. A dark half without a stroke is lost.
   - `--paper`: one point on the empty paper in every bay beside the part.
   - `--out`: strokes on every neighbour that touches it.
   ```bash
   python3 outline.py draw sheet.png 1112,378,86,280 out/sword --own 1.0 \
     --in 1178,400-1156,440-1144,500-1140,560-1149,585-1147,645 1133,440-1135,500 1130,580-1168,580 --paper 1190,500 1115,500 1190,620 1130,620 1130,400 1117,600
   ```
4. **Open `out/sword.png` and follow the red line with your eyes, all the way round.** It must run round this part and nothing else. Do not go on with a wrong line; everything built from it is wrong too.

| The red line | Do this |
|---|---|
| cuts a piece of the part off | add an `--in` stroke in that piece |
| runs out into a neighbour | add an `--out` stroke on the neighbour, close to the border |
| takes paper with it, or stops before the black ink line | add a `--paper` point in that bay |
| both sides have the same colour (black hair on a black collar), or something covers the part | read the corners off the grid yourself and give them: `--line 620,71 634,88 ...`. The tool draws them; look again. Where the part is hidden, continue its line as the visible ends point |
| has too many points for a simple shape, or too few for a curved one | `--fine 1.5`, or `--fine .4` |

5. **Build from the points.** The tool prints `const outline=[...]`. `--own 1.0` gives the part alone, 1.0 m high, with its middle at 0,0. `--k --cx --ground` (from the `match` entry) gives the points where they are on the model.

| The part is | Build it so |
|---|---|
| flat: blade, badge, plate, crown, sign, leaf, patch | `plate(outline,{...})`, then stand it up with `frame` (below) |
| round about a middle axis: bottle, turned leg, bell, helmet | take one side of the line as the profile of `lathe` |
| long and bent: horn, tail, tentacle, arm, branch | go along it in 6 to 12 steps. At each step take the two points that face each other: their middle is the path, half their distance the radius of `tube` or `cone` |
| a body with depth: head, shell, shoe, bag | draw the line in the front view **and** in the side view. The front gives width, the side depth, at the same heights |
| cloth: sleeve, coat, cape | the line is its hem and border: end the `sheet` or clay exactly there, then add thickness and folds |

   ```js
   // the points lie flat (x right, y up). frame turns them upright, facing the viewer: middle, right, up, out
   M.part('Sword','Metal',()=>warp(paint(plate(outline,{th:.012,rim:.012,rimH:.004,h:.003}),(x,y,z)=>hex('#8a8680')),frame([0,0,.5],[1,0,0],[0,0,1],[0,-1,0])));
   ```
6. **Lay the model over it.** The same marks find the part in the picture of the model:
   ```bash
   python3 outline.py match out/horn.json 40,18,229,281 web_NAME/light_match0_raw.png      # the crop of the match entry
   ```
   Red is the drawing, blue the model, and it says where to move the line and by how many pixels (times `k` = metres). Change the shape, build, match again, until it prints `OK`. First look whether the blue line found the right part at all. When it did not, the model has no clear edge or another colour there, and that is the fault to repair first.

Draw the line for every part whose shape a stranger would notice. Keep the `.png` and `.json` files beside `parts.md`: after every change `match` runs again in a second. A line does not show depth, so look from the side as well.

### B. From words, without a drawing (Path 1)

`figure()` in `body.mjs` makes slices and limbs from 19 numbers. It has no defaults: a missing number stops it, and it prints `MANNEQUIN` when the numbers are those of an average adult. Take the person from your brief (age, sex, work, food, health, how do they stand?), then choose. Lengths and widths count in heads:

| Body | heads tall | shoulders | chest w, d | waist w, d | hips w, d | belly | upper arm, thigh | crotch | stoop | stance |
|---|---|---|---|---|---|---|---|---|---|---|
| Average adult (only for comparing) | 7.5 | 2.1 | 1.45, 1.0 | 1.15, .85 | 1.5, 1.0 | 0 | .45, .75 | .48 | 0 | .9 |
| Child of 5 | 4.8 | 1.35 | 1.0, .8 | 1.0, .8 | 1.05, .8 | .12 | .3, .48 | .41 | 0 | .6 |
| Thin old person | 6.7 | 1.6 | 1.15, .85 | 1.05, .85 | 1.35, .95 | .18 | .26, .46 | .45 | .6 | .7 |
| Runner, long legs | 7.8 | 1.75 | 1.25, .85 | .9, .7 | 1.42, 1.0 | 0 | .33, .8 | .5 | 0 | .7 |
| Warrior | 7.8 | 2.7 | 1.9, 1.2 | 1.3, .95 | 1.5, 1.05 | 0 | .65, .95 | .49 | .1 | 1.2 |
| Fat merchant | 6.8 | 2.2 | 1.9, 1.5 | 2.2, 1.9 | 2.1, 1.6 | .5 | .6, 1.0 | .43 | 0 | 1.1 |
| Brute, ogre | 7 | 3.3 | 2.4, 1.7 | 1.9, 1.6 | 1.9, 1.4 | .35 | .95, 1.1 | .42 | .45 | 1.6 |

Rows are starting points, not bodies. Mix two rows and move at least five numbers by 10% or more for this one person, or your characters will be brothers. Two characters of one story that stand side by side as black shapes must be told apart.

```js
import {figure, body} from './body.mjs';
const b=body(figure({height:2.3,heads:7,shoulders:3.3,chest:[2.4,1.7],waist:[1.9,1.6],hips:[1.9,1.4],belly:.35,neck:[.95,.15],armLength:3.1,upperArm:.95,forearm:.8,wrist:.45,thigh:1.1,knee:.75,calf:.8,ankle:.45,crotch:.42,stoop:.45,stance:1.6,armAngle:32}));
```

### C. From body to character

The clay from A or B is a measured core, smooth like a doll. **A smooth core left as it is reads as a mannequin.** Add, in this order, and look after each:

1. **Real head, hands and feet**, each from its own recipe. Leave the egg away.
2. **What lies under the skin:** collarbones, shoulder blades, spine groove, ribs, hip bones, kneecaps, elbow points, ankle knobs. Strong on thin and old people, soft on fat ones and children.
3. **Muscle or fat**, 8 or more forms for a naked trunk, `smin`ned on as in "Body and muscles": a warrior gets chest, belly blocks, back wings, biceps, calves; a fat person gets rolls that hang and overlap, a double chin, soft inner arms; an old one gets loose skin and sunken temples.
4. **Weight and habit:** hips over the standing leg, one shoulder lower, head forward, feet turned out by 7 to 15 degrees.
5. Then clothes over it, thickness first, folds second. Run `score` again: detail must not change the measured outline.

### Make it a person, and dress it: `dress.mjs`

A clean check is not a good model. Another agent's first Ravan passed `check_all.py` and still looked like a toy: chest like a shelf, collar like a tray in front of the neck, feet like shoes of clay, cape like a board, blank eyes, no mouth. Use these instead of inventing them:

| Need | Use | Mind |
|---|---|---|
| Muscles and bones on `body()` | `bare = muscles(b, {chest, belly, back, arms, legs, bones})`, 0 none, 1 trained, 1.5 giant | Needs joints named `armL.SH EL WR`, `legL.HP KN AN`. Then add what is typical for this person by hand |
| Feet | `foot({ankle:b.J['legL.AN'], heading:10, length:.3, r:.045})`, join to the leg with `smin(.., .02)` | Length = forearm. Nails: `nails` gives place and direction. Sandal or shoe: build it over this foot |
| A map of neck, chest, shoulders and back | `K = mantle(bare, {neck, reach:.34})`; `K.at(turn, metres from neck, lift)` | turn 0 front, .25 his left, .5 back |
| Collar, necklace, shoulder armour, fur collar | `collar(bag, K, {from, to, th, lift, col})`, two or three over each other with rising `lift` | `from` and `to` may be functions of the turn: pointed, scalloped, wider over the shoulders. It goes **all the way round** |
| Gems, studs, pendants on it | `gems(K, 24, .09, lift)` gives places and directions | Each in a small gold setting |
| Cape, cloak, shawl | `cape(bag, b.f, K, {start, s, open, hem, flare, folds, col})` | Start it **under** the collar. Give it `b.f`, not `bare`: faster |

`dress_test.mjs` shows how these are called. It is a test of the helpers with an egg for a head, not a model to copy.

**The face decides.** Give it half of your rounds and its own fine grid (1 to 2 mm). In head heights from the chin: mouth line .19, underside of nose .30, eyes .48, brow .58, hairline .85. Mouth .33 wide, eye .16 wide with one eye between them, nose .2 wide. Every main face has:

- an eye of **white, coloured iris, black pupil and a light spot**, with lids over the ball. Glowing eyes keep a pupil; two yellow ovals are dead eyes;
- two lips with a dark line between them, also under a moustache. A moustache is 60 or more thin locks from the middle outwards, never one tube;
- hair on the head, temples and nape where a crown or helmet leaves them open. Nobody is bald by accident;
- cheekbones, eye sockets, folds beside the nose, and a jaw edge that separates face and neck.

See "A human face that looks human" under Recipes.

**More than one head or arm:** the extra ones are at least two thirds as large as the main one, overlap behind it, have the same skin, and each has a different turn and expression. Hide the roots of the necks behind collar and shoulders: long bare necks look like tentacles.

**Then ask: would this pass in a shop?** Count the levels of detail on each garment. One flat colour with one border is level one and is not finished. Rich clothing has three: big shape, medium parts (folds, plates, trims, tassels, chains), small parts (studs, engraving, stitches). A king needs three on crown, collar, belt, bracers and skirt.

**Animals and things** use the same steps: a horse is a `loft` trunk turned along y with `warp`, four `limb`s and a neck; a vase is slices only; a machine is traced corner by corner.

| You see | Cause | Cure |
|---|---|---|
| Every character has the same body | numbers copied from the example or the last character | Delete them. Steps A or B from the beginning |
| Mannequin | the core was dressed but never got bones, muscles and habit | Part C, points 2 to 4 |
| Fits from the front, wrong from the side | depth invented | Step 5, then a `match` entry for the side |
| `score` is low, yet it looks right | shadow, smoke or text taken for figure, or wrong ground row | Open the grid picture, `--cut` it, check TOP and GROUND |
| Everything is shifted the same way | wrong `cx` or ground | Use the entry that `read` prints |
| `score` is high, yet it looks wrong | right outline, wrong inside or wrong feeling | `compare.sh` on the face and hands; the worked buffalo example |

## Check and fix: every model, every part, every round

This section replaces taste. It is for low-poly, high-poly and ultra-realistic work, for a hero, a teapot, a rivet or a single dot. `brief.md` asks whether it is the right model; this section asks whether it is well made. You are not asked whether the model looks good. You are asked small questions with a yes or a no, and every no has a cure. **"Looks good", "looks fine" and "seems correct" are not answers.** Write what you see: "the left thumb starts 2 cm above the palm".

### The round

Do these seven steps in this order, every round. Keep the answers in `diary.md` beside the model.

1. **Numbers.** Run the check on the saved file and fix every `FAULT` line first:
   ```bash
   python3 check_all.py model.glb --max 10000 --person
   ```
   `--person` only for an upright human shape. With a bag or buckle near a hand it may report loose fingers: look at the hand, and ignore the line when the hand is whole. `--free` for something that does not stand on the ground. `--flies Spark,Dust` for materials that may hang in the air. From a Baku model, first write the `.glb` (without the fine strokes, which exist only in Baku):
   ```bash
   node web.mjs out_NAME/parts_final out_NAME/NAME
   ```
   `web.mjs` also turns surfaces that face the wrong way and says so. Then the parts: `python3 parts.py test ...` (see "Part by part"). Fix every `WEAK` line, the largest first. With a sheet then `python3 close.py ...` (step 4 there), with `--before` from the second round on.
2. **List.** The check ends with a `LOOK` list: every kind of piece, down to the smallest, each with a camera. Copy all lines into `diary.md`. A piece you did not list is a piece you did not check.
3. **Pictures.** Paste the cameras into `closeups` and render: four sides, every line of the list from the front, and each once more turned by 50 to 90 degrees. In `closeups`, `at` is the middle, `size` how many metres to show (the picture is a little wider), `turn` the degrees round the model, `high` how far the camera is raised (0 level, .3 from above). From below: `under.py`. Without Baku, point your own camera at `at` with a picture width of `size` metres.
4. **Describe, then judge.** For each picture first write one sentence about what is really there, as if for someone who cannot see it. Then answer the questions below. This order stops you from seeing what you meant to build.
5. **Log** every no as a diary entry (see "Work as two people"). With a sheet: put the part beside the sheet with `compare.sh` first. Update the verdicts in `brief.md`.
6. **Fix** in this order: missing part, position and size, joints, outline, surface, colour, tiny things. Change at most five things a round, so you know what helped.
7. **Look again** at the changed place **and its neighbours**, beside the picture from the round before. Worse than before? Undo it and take the next cure.

**Finished** when all seven are true: `parts.py test` prints `EVERY PART IS CLOSE` for the file you deliver; with a sheet, `close.py` prints `NOTHING LEFT FOR THE USER TO FIND BY NUMBERS`, or each open line has its reason from the sheet; `watch.py check` prints `THE WATCHER FOUND NOTHING MORE` for the final build; the check prints `no fault in the numbers`; every line of the list has only yes answers from two directions; `brief_check.py` prints `EVERY LINE MATCHES`; and a second full round, in real light, with back and underside, found nothing new.

**Stuck:** the same fault survives three rounds. Changing the number is then the wrong cure: build that part another way (another building block, another order, one surface instead of two).

**Numbers clean and picture bad?** The picture wins, always. `no fault in the numbers` only means that nothing is broken. It says nothing about beauty: most of the work starts there.

### Ten questions for every part, also the smallest

| # | Question | How to see it | When the answer is no |
|---|---|---|---|
| 1 | Is it there, and the right count? | Count against the parts list: fingers, buttons, straps, petals | Add it. Look inside its neighbour first, it is often buried |
| 2 | Would a stranger name it from its black outline? | Imagine it filled black, front and side | Exaggerate its most typical feature by 20 to 30% (not for ultra-realistic: measure again) |
| 3 | Is its size right against its neighbour? | Measure both in the picture and divide; compare with the reference or the measures below | Scale the part, not the neighbour |
| 4 | Does it grow out of its neighbour or sit firmly on it? | Side view: no gap, no step, no straight cut line | Living or poured things: one surface (table of joints). Made things: sink the root 10 to 20% and add what holds it, such as a strap, nail, seam or collar |
| 5 | Is the thickness believable? | Look at the edge, not the face | Cloth 5 to 10 mm, leather 4 to 8, armour 3 to 6, paper-thin only for leaves and feathers |
| 6 | Is it free of flat or perfectly round stretches? | Any area larger than a palm without a change of shape or colour? | Add one medium form: fold, dent, muscle, bevel, groove |
| 7 | Does the colour follow the shape? | Darker in corners, lighter on edges, never one flat colour | `cavity()` dark by 30 to 50%, edges lighter by 15%, `noise()` 5 to 10% |
| 8 | Does it look like its material? | Look at this part alone: metal, skin, cloth or plastic? | Change the material first, then roughness, then colour |
| 9 | Are left and right alike, but not copies? | Compare both sides in the front view | Same size and height, small differences in folds, hair and wear |
| 10 | Is it right from behind, below and close? | The pictures of step 3 | Close it, continue the pattern round, paint the back |

### Examples for common parts

These are only examples of answers for things that come up often. **Your subject's own parts are in `parts.md`, and they count more.** When a part of yours is not here, look at a photo or drawing of the real thing nearest to it, and write its line yourself: what must be true, and what cures it.

| Part | Must be true | Cure |
|---|---|---|
| Head | Eyes at half its height; five eye widths across; ears from brow to nose tip; in the side view brow, nose, lips and chin step forwards | Move the features first, reshape the skull second |
| Eye | The lid covers the top of the iris; one light spot; a dark line under the upper lid; it sits in a socket behind the brow | Push the ball back 3 to 5 mm, lower the lid, add the spot |
| Nose | No line where it starts; the bridge flows into the brow; wings and two dark holes | One surface with the head, joint 8 to 15 mm wide |
| Mouth | A dark line between two lips, corners sunk into the cheek, lips curve round the teeth | Carve the line; keep lips crisp, never let a joining step melt them |
| Ear | A rim, a hollow and a lobe; tilted back 10 to 15 degrees; not a disc | Rebuild from a curved tube on a shallow bowl |
| Hair | Hides the skull; locks of three sizes; roots flat on the head; a few loose locks break the outline | More small locks between the big ones, darker cap below |
| Fur | No bald line where it stops; follows growth; shorter on the face | Thin it out over 5 to 10 cm, halve the width |
| Hand | As long as chin to hairline; palm a little hollow, not a box; knuckles on a curve; middle finger longest; thumb turned a quarter and starting low at the wrist | Round the palm edges, move finger roots onto a curve, one surface |
| Shoulder | Neck, shoulder and arm in one falling line, no cap standing up | One surface from chest to sleeve or arm; lower the top of the arm to the collarbone |
| Elbow, knee | A bone point outside, a crease inside, never a ball | Same radius through the joint, small knob, crease on the inner side |
| Foot, boot | As long as the forearm; heel, arch and ball; sole thicker at the heel | Lengthen, add heel and a bend across the toes |
| Cloth | Folds start where it is held (shoulder, belt, elbow) and fan out; hems wavy, with thickness | 3 to 7 folds per pull point, different lengths, 5 to 15 mm deep; hem moved up and down 1 to 2 cm |
| Belt, strap | Presses into what it holds; the cloth bulges above and below; it has an end | Narrow the cloth below it by 5 to 10 mm |
| Metal, armour | Bevelled edge, bright worn rim, dark grooves, something fastens it | Bevel 1 to 3 mm, add rivets or straps, lighten the metal colour |
| Wood, stone | No two planks or blocks alike, edges chipped, dirt low, grain along the length | Vary size by 5 to 10%, turn each by 1 to 2 degrees |
| Plant | Leaves grow from a stem, get smaller to the tip, 3 or more greens | Root every leaf on a branch, vary turn and size |
| Machine, vehicle | Every moving thing has an axle or hinge; wheels touch the ground; panels have gaps | Add the axle; gaps as dark lines of 2 to 4 mm |
| Tiny things: rivet, button, stitch, bead, freckle, dot | Sits on the surface, sunk by a third; has its own shadow line; evenly spaced but not perfect; still visible in the final picture | Place with `push()`, dark ring round it, vary by 5%. Smaller than two pixels in the final view: paint it instead of building it |

### Table of joints

Most cheap-looking models have one cause: parts were finished alone and pushed into each other. The check calls it `SHOULDER`, `HAND` or `NOSE`; look for the same fault on spouts, handles, branches, horns, tails and wings.

| Joint | Build it as |
|---|---|
| Chest and arm or sleeve; hip and thigh; neck and head; nose and head; fingers, palm and forearm; branch and trunk; spout and pot | One clay function with `smin`, blend width about a quarter of the thinner part, then one `mesh()` |
| Boot and trouser, glove and sleeve, hair and head, eye and socket, horn and skin | Two pieces that overlap by 1 to 3 cm, with a cuff, lid, hair or shadow line over the meeting place |
| Sword and hand, bag and belt | Two pieces that touch, with a visible reason: fingers round it, a loop, a nail |

When the parts already exist as separate pieces, `join_parts.py` (needs Blender) makes one surface of them, keeps the colours and fills the notch. Then look again: it softens small colour borders. So **keep lips, eyes, trims and hems out of it** (`not` boxes), and build a hem or cuff as its own narrow strip, because a painted border on few triangles becomes jagged.

### Which look was asked for

| | Low-poly | High-poly | Ultra-realistic |
|---|---|---|---|
| Triangles for a figure | 5,000 to 15,000 | 30,000 to 100,000 | millions |
| Triangles for a prop | 100 to 2,000 | 2,000 to 20,000 | as many as needed |
| Detail comes from | outline, big planes, clear colour areas | medium folds and muscles, fine colour | all three sizes: form, fold, pore |
| Exaggerate | head, hands and feet 10 to 20% larger | a little | nothing: measure everything |
| Extra questions | Is every triangle visible in the outline or needed for a bend? Round things: 8 sides small, 12 to 16 large? Do colour borders run along edges? Are 3 to 5 clear colours used? | Are there no visible corners in the outline? Do folds survive in the grey picture without colour? | Are pores, thread, scratches and tiny hairs visible close up? Is every surface a bit uneven, worn or dirty? Is skin redder at nose, ears, knuckles? Do eyes look wet? |
| Typical failure | doll joints, box hands, blank face | plastic: too smooth, one roughness everywhere | too clean, too symmetric, dead eyes |

### Measures for a person

Height 7.5 heads (realistic), 6 (friendly low-poly), 5 (child or stylised). Shoulders 2 to 2.6 heads wide. Crotch at half the height. Elbow at the waist, wrist at the crotch, fingertips at mid-thigh. Neck a third of a head visible, leaning slightly forward. Knee at a quarter of the height. For animals, plants and things without measures here, take them from two photos or drawings and write them into `brief.md` before building.

### How the thinking goes: a real example

A buffalo demon's head from one drawing. Copy the pattern: see, cause, change, look again.

| What was seen | Cause | Change | After |
|---|---|---|---|
| Face wet and black like tar | skin colour too dark, seen without real light | lighter hide colour, judged in `light` | right |
| Horn tips glow red | the material lets light through thin tips | material `Shell` to `Leather`, tip near black | right |
| A hard border between fur and bare forehead | the rule for hairs switched at one spot | the chance of a hair falls slowly over 8 cm | right |
| Neck is a straight stump; the overlay shows it 6 cm short at the back | end locks all hang from one ring | neck longer by 6 cm, locks rooted at different heights, aimed inwards | right |
| The overlay fits, yet it does not look angry | brow too thin and melted into the skull | brow thicker by 2 to 4 mm, blend 35 to 20 mm, folds deeper | the drawing's look |
| Everything looks finished; the check still finds an eyeball inside out and a 3 mm crumb beside the eye | a mirrored part kept its old winding; noise cut off a bit of clay | turn direction with the side; keep only the biggest piece | clean |

The brow shows why an overlay is not enough: ask what feeling or purpose the thing has, and which part carries it. The last row shows why looking is not enough.

A second one, a low-poly villager made by another agent with this guide before this section existed. It reported five finished rounds, but the arms stood in the shoulders like a doll's, the fingers were stuck on a box, and the figure lay on its back in the file. The guide had told it to find faults, but not which ones.

## Diary of real work: what was seen, tried, failed and changed

The rounds of each character stand in Path 1 and Path 2. Here is the detail inside those rounds, for the parts that were hardest. All three were sculpted from nothing with this toolkit: a monkey scout (1.46 m), a three-armed demon (4.65 m, from a sheet) and a buffalo demon's head (from one drawing); their files are in the toolkit. The numbers belong to them alone, never copy them. **Copy the way of working.** Lengths in metres unless marked.

### How a face grows: the scout's head, layer by layer

A face is never one shape. This one has 14, melted in this order, each with its own melting width. Wide melting first for the mass, narrow last for the features:

| Order | Shape | Size | Melted over | What it does |
|---|---|---|---|---|
| 1 | skull | radius .134, .134, .12 | | the back and top |
| 2 | front of the face, lower and further forward | .115, .09, .105 | .05 | a face is not the front of a ball |
| 3 | jaw | .09, .076, .05 | .035 | narrows downwards |
| 4 | cheeks | .045, .044, .037 | .03 | |
| 5 | muzzle, mouth area | .063, .056, .041 | .028 | mouth stands out from the face |
| 6 | chin | .036, .034, .021 | .022 | separates mouth and neck |
| 7 | brow, a bent bar over the eyes | .0115 to .0135 thick | .024 | gives the eyes their shadow |
| 8 | bridge of the nose | .0095 to .0135 thick | .03 | |
| 9 | tip and wings of the nose | .025 and .0105 | .014, .007 | narrow, or the nose turns to putty |
| 10 | nostrils, cut away | .006 | .004 | |
| 11 | mouth line: a curve, not a straight cut | groove 6.8 mm deep, 2.4 mm half width | | soft lip rolls .0034 above and below, a dimple at each corner |
| 12 | lids: a shell 4.6 mm over the eyeball | .0451 | .011 | |
| 13 | eye opening cut out of the shell: almond, outer corner higher | 34 mm to each side | .0035 | |
| 14 | room for the eyeball, cut away | ball .0405 | | the ball is its own part behind the lids |

Mesh for the head 1.9 mm, for the body 3.6 mm. Then colour by place: warmer cheeks, nose and lower lip, a dark line on the upper lid, dark in the nostrils and the mouth line.

**Round 1 failed:** the first head was built, photographed, and did not read as the lively young face that was wanted. The numbers were not nudged. The whole layout of face and fur was drawn again: the bare area as an outline of 11 points, new places for brow, nose and lids. Fur strands became flat locks with grooves, a sunk root and a pointed tip.
**Then small steps:** colours richer (fur `#b0713a` to `#a4622c`, skin `#e6ab80` to `#d9986a`) because real light washed them out; blush weaker, .80 to .75; heels, the light spot in the eyes and the cheeks checked in close-up.
**Lesson:** wrong layout: draw it again. Right layout: move numbers by 5 to 20%.

### How a body gets strong: the demon

| Seen beside the sheet | Changed | Result |
|---|---|---|
| Arms thinner than the drawing, body like a pipe | arms 20% thicker; chest half width .47 to .51; side muscle .155 to .17; back muscles thicker and melted wider, .045 to .08 | heavier, still lumpy |
| Ribs look like thorns | rib shapes wider and lower: thickness .03 to .062, moved inwards from .435 to .418 | **not enough**, still lumps |
| Same ribs, second try | melting .028 to .045, inwards to .392 | **better, still loud from the front** |
| Same ribs, third try | three ribs instead of four, melting .055 | read as muscle under skin |
| Skin too blue beside the sheet | `#7b8494` to `#878a94` | close to the sheet |
| Crossguard and blade of the sword, traced from their own drawing, too large beside the hand | scale of that one drawing .00268 to .00255 m per pixel | fits the hand |

**Lesson:** a detail that looks wrong is usually too thin and too sharp. Make it wider, lower and more melted before you remove it. And every drawing on a sheet has its own scale: check each one before you trace from it.

### The face of the demon: three tries at the nose fold

The sheet shows a broad snarl. **Try 1:** nose wider, .158 to .176, jaw balls out from .128 to .15, brow lower and thicker. Better, but the fold from nose to mouth was a hard scratch: 16 mm deep, 13 mm wide. **Try 2:** 13 mm deep, 21 mm wide, and a second small fold beside it deleted. **Try 3:** the middle groove softer too, .013 to .009 deep, 16 to 24 mm wide. Now it was skin, not a cut. Teeth went the other way, up to a third longer, because at viewing distance they vanished.

### The arm that looked finished and was wrong

This cost the most rounds and shows best how to compare.

1. The full set of pictures was ready and called good. **The user saw what the maker had missed:** the hands did not hold the weapons, the arm was weak. The maker had judged the whole figure and never put one hand beside the sheet.
2. **Same window of sheet and model side by side, four times enlarged, same grid** (`compare.sh`). Now it could be measured: upper hand too small, elbow in the wrong place, forearm as thick as the upper arm.
3. **Hand:** a ready "fist" laid on the handle left gaps. New way: turn the palm to the handle first, then bend each finger joint until it touches. The wrist needed to know where the elbow is; without that it bent more than a wrist can.
4. **One size for all hands was wrong.** Measured on the sheet they are .172, .12 and .162, not .142 for all.
5. **Arm, round 1:** joints read from the grid, biceps bunched by the bend of the elbow. Strong now. **Round 2:** forearm 13% slimmer than the upper arm; bracers and straps longer and closed.
6. **Claw hand:** became strong, but the wrist plate sank into the thicker hand, the fingers were too long (length .98 to .80) and straps disappeared in the skin (lifted .004 to .022). **Every repair disturbs its neighbours: look at them in the same round.**
7. **It matched from the front and was still wrong.** The elbow stood 38 cm in front of the shoulder, so from any other side the arm was short and twisted. Elbow to y -.20, x -1.06, hand up; then photographed from front, 40°, 85° and behind. The melting of the arm muscles was cut to 55 to 70%, because they had blurred into each other.
8. Thumb laid across the fingers; its claw made longer.

**Lessons:** a match from one side proves nothing about depth. Compare part by part, not the whole figure. When a person says "the hand looks weak", check every hand, and arm and wrist too.

### Fits the drawing, yet has no life: the buffalo demon

The overlay fitted at horns, eyes, nose and mouth, and he still looked bored. **Asked:** which part carries the anger? The brow. It was 2 to 4 mm too thin and melted away over 35 mm. **Changed:** thicker, melted over 20 mm, folds deeper, mouth level. That one change made the character. Earlier in the same head: a stump of a neck (6 cm longer, tufts at different heights), a hard border between fur and skin (the hairs now thin out over 8 cm), glowing horn tips (another material, tip nearly black).

### The same guide in another agent's hands: a ten-headed king

| Round | How they worked | Result |
|---|---|---|
| 1 | four rounds of its own, checked mostly by numbers | no fault in the numbers, and a toy: chest a shelf, collar a tray in front of the neck, feet lumps, blank eyes, no mouth, side heads on long bare necks |
| 2 | twelve faults written as **where, what, cause, change** | a real face, ten heads, muscles, folds. New faults: skin showing through the skirt, forehead marks smeared, neck stumps behind, sword through the cape |

Between the rounds the toolkit gained ready helpers for muscles, feet, collar and cape, and somebody looked hard and wrote exact faults. Both mattered; only the second is up to you. **Be that person for yourself.** The skin came through the skirt after the triangles were reduced, so: cut away skin that clothes cover, and judge the final reduced file, not the fine one. Marks thinner than the triangles must be parts of their own, not colours on points.

### A child in a cloak: a fresh agent, one sheet, only this file

A cottage adventurer from a sheet with three views and three props (`guide_pictures/adventurer_match.jpg`). The agent had never seen the project. It needed 48 minutes, 12 rounds for the character and 4 for the props. The first result was close: outline 93, 92 and 95% in front, side and back, no fault in the numbers. A second pair of eyes then went through it as described in "The watcher's look" and found what 42 honest lines in the brief had let through:

| Seen by the second person | Why the maker missed it | Change |
|---|---|---|
| the bag hangs beside the cloak; on the sheet it lies **on** it | the brief said "satchel at his left hip, rows 369 to 440", and that was true | layer order becomes a line of the brief; bag moved 7 cm forward, cloak pushed in behind it |
| a second bag stands 9 cm out in the front view | "built as in the back view" | moved behind the hip; front outline 93 to 95%, largest difference 8% to 1.2% of his height |
| hands thin | tips and slope matched, width was never compared | `thick` 1.2 to 1.42, half palm 9.5 to 10.3 pixels |
| lower half of the acorn hidden | average of two views | front view chosen |
| cloak torn beside the moved bag, a ragged strip under the sleeve, the acorn's point through the brim | came with the cures; only the enlarged close-ups and the picture from below showed them | finer steps in the dent; the cut for the sleeve kept 4 pixels away from the folds; acorn 3 pixels higher |
| hat, hair and cloak "too pale" | they were not: the second person judged by eye, darkened them, and the numbers got worse | put back; `colours.py` is now part of the round |

**What it teaches.** A true line can still be too weak: write what lies on what, how thick, and how it is turned. Every cure needs its own look at the neighbours. And the second person is wrong sometimes too, so measure.


### One line for the figure was not enough

The user asked whether this guide says how the red line is drawn that they had seen round the demon. It did, for the whole figure only; for a single part it said "trace the outline" and gave no tool. So `outline.py` was made and tried on a sword, a badge, two horns, a shirt and a jacket. **Try 1:** only marks inside the part. The line left the tips of the sword and the dark half of a horn outside. **Try 2:** the even area round every mark outside was taken away as a whole. Sword and badge were right; horn and jacket were eaten up, because their neighbours were as dark as they were. **Try 3:** that rule for paper only (`--paper`), plain marks for neighbours (`--out`). All six usable. Still rough: the border between horn and fur, the jacket beside the watch; and the strap cuts the shirt in two, so the tool takes only the larger piece and says so. A drawn circle of 80 pixels was measured as 80. Laid over the buffalo head, the horn agreed by 84 to 86%, depending on how finely the model was built. The picture showed at once that the model's horn leans a few pixels too far outwards, and also that the blue line had taken a tuft of fur with it: look before you believe the number.

### Another agent's adventurer: 41 of 44 lines MATCH, and still wrong

An agent on another machine got this guide and the sheet of a child in a cloak. It passed the checks it could run and reported success. The user saw at once that it was neither close nor good. What was found, how, and what was changed here:

| What was wrong | How it was found | Why the guide had let it pass | Changed |
|---|---|---|---|
| A garment's back was a smooth lump, where the sheet draws folds and a seam | sheet and model cut out side by side, back view | the checks named fixed human parts; this one was in no table | the method "Part by part": the subject's own list, the same questions for each |
| 41 lines marked MATCH; outlines agreed only by 73 to 78% | both models measured in the same way: 78, 73 and 75% against 88, 83 and 85% of a better one | the maker gave the marks | `parts.py test` counts before any mark: 0 of 20 parts close, against 15 of 20 |
| Eyes were dark holes in another viewer | all 672 triangles that look forward lay at the back of the ball | our pictures drew both sides of every surface | pink backs in `snap.mjs`, `BACK TO FRONT` in `check_all.py`, `web.mjs` turns them |
| It compared 12 windows by hand, because `watch.py` found no pictures | read in its diary | the match pictures came only from Baku | `web.sh` writes them as well |
| Our own light file had lost its knee patches and most of a scarf | opened beside the full file; then pink in the new pictures | 28 pieces faced inwards; nobody tested the light file | light files pass the part test too |

The last line matters: **the check that was built for someone else's fault found ours at once.** After each new check, run it on everything you made before.

### A likeness: outline 98%, refused again and again

A stylised man in a suit, from a sheet with front, side and back. He stands for a real person, so "about right" was wrong. The checks of that day were content; the user was not. Each refusal below is one that this guide should have found alone, and now asks for:

| The user said | What was really wrong, and how it was found | What helped | Now found by |
|---|---|---|---|
| "The shape is not matching", "like a mannequin", then "like a cylinder" | the outline agreed, the inner planes were guessed; seen when sheet and model lay side by side at one scale | front built as one surface from rows of measured points: how far forward at each width and height | LINES, own box for every feature |
| "Not in a straight line as in the sheet" | features had been placed by eye; the ruler over both pictures showed 1 to 3 sheet pixels | every inner line read off with a grid | LINES |
| "Merged" (two neighbours that the sheet keeps apart) | their border had been blended away | a groove along the drawn line | LINES missing |
| "Slightly long, going outside" | front and side drawing of the sheet disagree by 6 pixels, one was followed; and slimming had moved the place after measuring | measured in the finished file, place taken out of the slimming, middle of both views | "when two views disagree", "measure the finished file" |
| "The face before is better" | while the hair was rebuilt, mouth, eyes and beard were "improved" too | old version back, only the hair kept | CHANGED, not meant: six parts of the face |
| "Not detailed, not matching" (one small form) | it had one big form only. First try: right pieces, hard joins, "balls stuck on". Second try: blended by about their own radius | five small forms: ridge, tip, two wings, openings | LINES missing 20%, afterwards 10% |
| "Some colour is mismatching" | seen in the user's own viewer: a fold beside the forehead, grey shine on painted beard, top too bright and bottom too dark | wider blend, smoothed table, low shine, less painted shade, colour moved by numbers | COLOUR strength +7, afterwards 0 to +2 |

One repair broke something each time: smoothing the table cut the ends of the eyebrows off square, because their paint stopped at a fixed depth. It was seen only because the neighbours were looked at afterwards.

**The lesson:** none of these needed the user's eye. They needed large pictures, one box for each thing, both views, the version before, and the patience to look before saying "finished".

### A fresh agent and an alien: what the guide alone gives

An agent that knew only this guide and one sheet (front, side, back, 1344 pixels wide) built a big-headed alien in dungarees in 50 minutes and 15 rounds. Front, back and face were close at first sight. By itself it found brown ears, spiky stars, a floating strap, a step in the hip and the wide smile. It reported plainly that it was **not** finished, and that was right. A second pair of eyes then found in one look:

| Seen | Why the first agent let it stand | Now |
|---|---|---|
| Side view: the bag a wide belt instead of a satchel | it had satisfied front and back, and stopped there | "One thing drawn in two places" |
| Ragged streaks in the eyes | seen in no window, because the photo tool shows no shine | look at the web page's close-ups too; row "facet pattern" |
| Shadow of the glowing star on the forehead | written down as "comes from the lamp" | `Glow` casts no shadow |
| Stars thin from three quarters | listed, not repaired | cushion |
| Hundreds of false marks | ink lines; corner darkening of `snap.mjs` counted in steps on a round head | `--ink`; darkening repaired |

**The lesson:** a fault you can name is a fault you can repair. Before the report, take each line of "what still differs" and ask: does the sheet cause it? If not, it is the next round's work, not a line in the report.

## Building blocks

All from `kit.mjs`. Lengths in metres, colours from `hex('#rrggbb')`. `bag` is a `new Bag()`, which collects many pieces into one part.

| Need | Use |
|---|---|
| Bodies, faces, masks, rocks, anything soft or joined | A clay function `(x,y,z) => distance` from `ell` `sph` `cone` `frameEll` `frameBox`, joined with `smin(a,b,k)`, carved with `smax(a,-b,k)`; `k` is how softly they blend. Then `mesh(fn, low, high, gridSize)` |
| Armour, crowns, blades, badges, shields, signs, planks | `plate(outline, {th, rim, rimH, dome, edge, relief})` from a flat outline; `both(half)` mirrors a half outline; `edge` sharpens a blade |
| Pots, wheels, posts, stems, rings of trim | `lathe(bag, [[radius,height],...], centre, colour, {axis})` |
| Horns, ropes, cords, tails, chains, beads, dreadlocks | `bag.tube(path, radius, around, along, colour, {flat, mod, loop, strand})`; `spline(points)` makes the path |
| Claws, tusks, thorns, spikes; flat teeth | `spike(bag, root, bend, tip, radius, colour)`; `tooth(bag, gum, edge, halfWidth, colour)` |
| Hanging, torn or folded cloth | `sheet(bag, (s,v) => point, thickness, across, along, colour)`; make the length depend on `s` for a torn hem |
| Belts, bandages, arm bands, necklaces: anything that hugs clay | `strapOn(bag, clay, path, width, thickness, across, along, colour, {off, loop})`; `ringAt(centre, axis, radius)` makes a path round a limb |
| Scarves, flags, free straps | `ribbon(bag, path, width, direction, thickness, across, along, colour, folds)` |
| Hands | `hand({curl, spread, thumb, wrist})`, in half palm widths: x to the fingertips, y to the thumb, z out of the palm. Returns clay `f`, its box, and finger `tips` for nails or claws |
| A hand holding something | `g = grip({at, along, fingers, elbow, size, r, right})`, then `hand({bar:g.bar, wrist:g.wrist, thumb:'fist' or 'hilt'})` and place it with `frame(g.o, g.x, g.y, g.z, size)`. Every finger joint closes until it touches the bar |
| One hair lock, leaf, petal, feather, flame | `bag.lock(root, bend, tip, outward, width, thickness, colour)` |
| Fur, feathers, scales, flower heads, leaves on a tree | `scatter(bag, clay, points, spacing, keep, rng)`; `keep(point)` returns `null` or `{dir,len,w,col,lift}` |
| Any other surface | `bag.grid(nu, nv, (u,v) => point, colour)` |
| Build at the origin, then place | `paint(mesh, colour)`, then `warp(mesh, fn)` with `frame(origin,X,Y,Z,scale)`, `axes(facing, up)` and `bend(radius)`; `join([...])` makes one part |
| Left and right copies | `mirrorX(mesh)`, `warp` with `-x`, or `Math.abs(x)` inside the clay |
| A mark, leaf or stitch that lies on a surface | Shoot a line at the clay from the front (step along the ray by the distance the clay function returns, until it is nearly 0), then `push()` it out a little. Refuse a hit that is much deeper than its neighbours: at a cut edge the line flies past and lands on the inside of the back |
| Points on or above the clay | `push(clay, nearPoint, height)`, `settle(clay, point, clearance)`, `grad(clay, x,y,z)` for the outward direction |
| Dirt and shadow in creases | `cavity(clay, point, reach)`: 1 in the open, near 0 inside a crease |
| Randomness, noise | `rng(seed)`, `noise(x,y,z)` about -0.7 to 0.7 |

Add parts with `M.part(name, material, () => meshOrBagOut, colour)`. Several parts are built at the same time, so keep shared shapes outside the function and give each `M.part` its own `Bag`.

Materials: `Skin` (soft, young), `Hide` (tough, demons, animals, giants), `Hair` (dark hair), `Fur`, `Eye`, `Cloth`, `Leather`, `Shell` (horn, bone, claws, teeth), `Wood`, `Metal` (polished), `Iron` (worn), `Stone`, `Clay`, `Leaf`, `Gem`, `Glow`, `Paint`.

Grid size: about 1/900 of the model's height for faces, hands and anything with painted edges, 1/450 for the rest.

## Recipes

**Face.** Skull and face ellipsoids, then jaw, cheeks, muzzle, brow ridge, nose bridge, tip and wings, each blended. Eyes: a ball, a slightly larger lid ball blended into the face, then cut the almond opening and the ball's hole out of the clay. Big iris, dark pupil, dark upper lash line, light spot. Mouth: carve one curved groove, raise soft lips above and below, dimple the corners. Add colour: warm nose, cheeks and ears.

**Human face.** See "A human face that looks human" below.

**Beast or demon face.** Move everything away from handsome: nose short, broad and flat with big wings and wrinkles across the bridge; jaw as wide as the cheeks; brow ridge low enough to touch the eyes; eyes narrow, tilted and small; mouth arched, corners down, dark inside, teeth touching, tusks outside the lip.

**Body and muscles.** Ribcage, belly, pelvis and neck first, blended widely. Then each muscle as a stretched ellipsoid along its real direction, sunk until about a quarter shows. For limbs, take three directions from the joints: along the bone, towards the inside of the bend, and across. Place biceps, triceps and forearm muscles with those, and any pose works.

**Gripping hand.** Place the handle first, then call `grip`: `at` is the middle of the grip, `along` the handle's direction towards the thumb (for a sword, towards the blade), `fingers` the direction from wrist to knuckles, `elbow` the arm's joint. Turn `fingers` until the drawing's side of the hand faces the viewer: the palm looks along `g.z`. A sword held low shows the palm side: the fingers point down and slightly inwards, the blade continues the forearm's line, the thumb crosses in front beside the guard (`thumb:'hilt'`). A club on the shoulder shows curled fingers with the thumb lying over them (`thumb:'fist'`). Use the same `g.o` as the arm's wrist. A fist is about as wide as the face from cheek to cheek; brutes have larger ones. Check it from the front and from the outside.

**Claw hand.** `hand({curl:[[...] per finger], thick:1.3, lens:.8, spread:.18})` with a short bent thumb and claws longer than the last finger joint. Thin long fingers read as weak, thick short ones as strong.

**Strong arm.** Shoulder, elbow and wrist from the drawing, upper arm thickest at the biceps, forearm about 85% of it, elbow a small knob and not a ball. A bent arm bunches the biceps: shorter, higher, closer to the forearm. Blend muscles by 2 cm on a 4 m body so grooves stay visible. Armour sits on top of the shoulder and leaves the biceps free; bracers run from just below the elbow to the wrist. A weapon carried on the shoulder: elbow out to the side and only slightly forward, forearm upright, wrist straight, palm to the front, shaft sloping up behind the neck.

**Foot.** Heel ball, ankle knobs, arch, ball of the foot, toes as short cones; flatten the sole with `smax`.

**Fur and hair.** Darken the clay under it, then `scatter` thin locks: width about 1/10 of length, spacing about twice the width, direction following gravity and growth, 30% random turn. Long hero locks on top for the outline. Wide short locks look like scales. Long hair and dreadlocks first lie on the skull from the crown back, then fall; `settle` every path point so none cuts into the shoulders.

**Armour.** One function draws a plate: outline, gold rim, steel middle, dark line where they meet, a few raised studs. Bend each plate round its limb with `bend`, tilt lower edges outwards, overlap in layers. Sculpted heads on armour (lion, skull, demon) are small clay functions facing +z, painted with `cavity`, with `bag.lock` flames for a mane.

**Cloth.** Clay for baggy shapes, with folds as sine waves that fan out from where the cloth is pulled; `sheet` for hanging pieces. Keep the body under it 1 cm smaller. Finish hems with a border line, or darken torn ones. Embroidery is colour: distance to a spiral or wave under a few millimetres turns gold. Raised embroidery is thin leaves and tubes laid on the clay (see "A mark, leaf or stitch").

**Clothed from head to foot.** When no body can be seen, build only what shows: head, hands, ankles, and a plain core inside the sleeves and trousers. Still write the joints in the table, marked I, because the clothes hang from them.

**Hat with a brim.** The crown is a clay `loft` measured from the band upwards; when the hat sits tilted, shear the heights so that the band lies flat in its own frame. The brim is a `grid` from the band to an edge curve taken from the front (width) and the side (front and back height), with thickness, a rolled edge, a slight sag and a few notches of different size. Cut skull and hair away under it. Then look from below.

**Cloak or poncho with openings.** One closed outer shape first, body bell and sleeve cones blended; then a shell: `smax(outer, -(outer + thickness), soft)`; then the cuts: neck, front slit, sleeve mouth, and a hem whose height depends on the direction. Folds belong to the outer shape, so that both faces of the cloth follow. Keep each cut a little further out than the deepest fold, or it leaves ragged strips. The hood is two `limb` rolls lying on the back.

**Bag and strap.** The bag is a rounded box in its own frame (width, up, out of the flap), so that it can be moved and turned as one thing. Flap, side panel and seams are small steps and grooves in the same clay. Where it presses into cloth, push the cloth in with `smax(cloth, gap - bag, soft)`, also for everything in front of the bag, in steps smaller than a quarter of the bag's thickness. The strap is a path on the cloth **without** that dent, smoothed, and ends in a tab on the bag. A back bag hangs on the outside of the cloth without a dent.

**Laces.** For each pair of holes two short tubes that cross, one 1 mm higher than the other; a bow of two loops, two ends and a knot.

**Checked cloth.** Lines are colour, taken from the length along the cloth and the way round it, in real units, so that squares stay square. On a scarf keep them faint in the folds.

**Clumpy cartoon hair.** A darker cap on the skull, then 30 to 60 fat locks as flattened tubes with a pointed end: fringe, before the ear, behind the ear, two rows at the nape. Three sizes. Each root is under the hat or under another lock.

**Relaxed hanging hand.** `hand({curl:[[.1,.22,.18],[.14,.24,.2],[.2,.28,.22],[.26,.32,.25]], spread:.1, thick:1.4})`: every finger a little more bent than the one before it, thumb loose beside the palm. Compare the width of palm and fingers with the sheet, not only the tips.

**Weapon.** Trace the outline from the detail drawing in its own pixels (`outline.py draw ... --own LENGTH`), build it flat with `plate` or `lathe` along one axis, then place it with `frame`. Bright worn edge, darker middle, stain near the tip.

**Building or large prop.** Build one bay, pillar, window or roof tier as a function and repeat it with small random turns, sizes and colours. Repeated moulding is a `lathe` or a stepped clay box. Bevel every edge, sink the base into the ground, let dirt gather low and moss sit on upper faces, and place one human-sized thing beside it for scale.

Give ground an irregular round edge so it reads as a base, not a cut square. Put lamps and small props near the door, where light reaches them.

**Plant or tree.** Trunk and branches are chains of `cone` blended as clay, all starting well inside the trunk; roots follow the ground through `settle`; leaves are `scatter` over loose balls at the branch ends, two greens plus a few warm ones.

**Glow.** `Glow` material with deep orange or blue colours; strength near 1.6, higher turns white. Tint the skin around it.

### A human face that looks human

People forgive a wrong boot and never a wrong face. These lessons come from human heads that were first rejected as "alien" and later approved. Work in this order: grey clay without colour (paint hides wrong shapes), head and neck together, beside the sheet at the same camera if there is one, and only then hair, colour and body.

**Why a face looks alien, and the cure:**

| You see | Cause | Cure |
|---|---|---|
| Alien, doll | head or eyes enlarged "for beauty" | ordinary head size; an eye is a fifth of the face width, with one eye width between the two |
| Egg with features | forehead too high and wide, skull round like a ball | lower the hairline by up to a quarter of the forehead; flatten the temples; the back of the skull is its own mass |
| Upside-down triangle | jaw too narrow under wide cheeks | firm jaw corner below the ear, level with the mouth |
| Staring | whole iris visible | upper lid covers the top of the iris, lower lid touches it; the lid has a thickness of 2 to 3 mm |
| Surprised or feminine by accident | brows high, thin, curved | brows low and nearly straight, fuller near the nose, made of single hairs |
| Mask with a hole for a mouth | lips as two tubes, or a white bar of teeth | closed soft lips, lower lip fuller, corners sunk; teeth only when the character speaks or snarls |
| Nose stuck on | bridge without sides | a bridge with a top plane and two side planes that run into brow and cheek |
| Head on a pipe | neck a cylinder ending on a flat shelf | two neck muscles in a V from behind the ears to the pit of the throat, Adam's apple for a man, collarbones, shoulders that slope up to the neck |
| No border between jaw and neck | jaw melted into the neck | a real underside of the jaw, so that a shadow separates the two |
| Plastic, sunburnt | one strong even skin colour, too shiny | paler and less saturated base; warmer nose, cheeks, ears; warm shadows, never grey; high roughness; pores |
| Doll lashes | fan of long lashes | a dark line on the upper lid and very short lashes |

**Age and sex are different heads, not different paint.** A woman's: narrower, tapering jaw, slimmer neck, larger almond eyes, softer brow ridge, fuller lips. An old person's: temples and cheeks sunk, upper lids heavy, nose and ears longer, corners of the mouth down, skin hanging at jaw and neck. Never put the measured numbers of one face on another person: it gives lumps, and a family of brothers.

**Marks on the face** (paint, scars, tattoos, forehead signs) are thin parts of their own with crisp edges, not colours on points.

**Know the limit.** Clay functions reach a strong stylised face, a creature or a clean heroic face. A face that passes for a photograph is the hardest thing in this guide. Say so honestly in the report, and show the face early.

### Remaking another agent's cartoon boy (Toby, December 2026)

The first version had every part, yet did not look like the sheet. Patching it part by part would have kept its proportions, so the shapes were rebuilt from measured slices. Questions that found the faults:

- **Are the widths and depths read from the sheet at many heights, in front and side view?** A table of slices (height, half width, front, back) joined smoothly matched the outline in the first draft. Balls melted together by eye had not.
- **Does a measured point use the same origin as the part it is built in?** A stripe sat too far back because the part's own offset was counted twice.
- **Is a repeated thing laid in rows?** Regular rows with alternating direction read as wheat or basket work. Give each piece its own place, turn and size, with a smallest distance between them.
- **Was a thing traced in one view projected onto a surface that belongs to another view?** Pieces landed on the face, and mirrored pieces collided on the middle line. Take each region from the view that shows it best, and stop before the middle.
- **Is there depth between the pieces, or only lines?** Flat pieces look like plastic: raise them, darken the sides, lighten the crown, make the surface duller. Strand lines should be felt, not seen as stripes.
- **Does a loose mass break its own outline?** Detail inside a smooth outline still reads as a helmet. Give the pieces uneven heights and set big loose ones on the edge of each view. A loose end bends back towards the mass: straight and pointed it reads as a horn, blunt it reads as a sausage. Look at every other view after each addition, since a piece placed for the front can hang over the face from the side.
- **Can it be given a skeleton?** (Found by the user, not by the checks.) A pose copied from the sheet is not a rest pose. Make a second version from the same source with both sides mirrored and the limbs straight and away from the body. Parts that must move alone may not share skin past their joint: cut the mesh there and count the pieces. Then bend it once with a simple warp before calling it ready. Look at every hand from four sides, not only from the front.
- **Can the clay leave its box after a change in melting width?** The hood got two holes, and the HOLE warning was silent because `quiet` was set. Leave `quiet` off for parts that must be closed.
- **Did a small round coloured edge survive the reduction in triangles?** The iris became ragged. Keep such parts with `--keep`, and look at the reduced file itself.

## Faults and cures

| You see | Cause | Cure |
|---|---|---|
| A part is recognisable but its shape is "about right" | It was built by eye, without its own outline | `outline.py draw`, build from the points, `outline.py match` |
| Everything is there, and still it looks cheap | Parts stopped after the big form | `parts.py test`, look for PLAIN; then step 2 of "Part by part" |
| Front is good, back or side is a plain lump | The list had lines only for the front view | One line for each part in **each** view that shows it |
| The outline fits at 98% and the user still says it is not the same | Only the outline was matched; inner lines were guessed | Own box for every inner thing, `close.py`, look at LINES |
| A fold runs through a smooth surface | Two shapes cut each other with a narrow blend, or rows of measured numbers bend suddenly at one column | Wider `smax`/`smin` there; smooth the table across that place, then test the edges of what lies on it (they move) |
| One colour looks like several patches | Shade was painted where the light already makes shade | Remove most painted shade, balance light and dark places by the numbers of TONE |
| Painted hair, print or dirt looks grey in another viewer | It has the shine of the surface under it | Low shine for that material (`LOWSHINE` in `web.mjs`), or its own part |
| A small form looks like balls stuck on | Its pieces are right in place but joined too hard | Blend each into the big form by about its own radius; keep a sharp line only where the sheet draws one |
| Right while building, wrong when finished | A later step (slimming, bending, reducing) moved it | Measure the finished file, take that place out of the later step |
| "The one before was better" | Parts were changed that nobody named | Put it back, `--before` with `--meant` |
| Smooth body shows blotches or a facet pattern in shine only | The surface comes from "distance to an outline", which has creases inside | Make a bulge from a smooth formula (ellipse), keep the outline only for the edge |
| A glowing thing throws a dark shadow | It was lit like any other part | Material `Glow` casts none in `web.mjs`; give it its own part |
| Flat ornament is a thin edge in the three-quarter view | It lies in one plane | Make it a cushion, about half as thick as wide |
| Round parts look darker at the edges than on the sheet | A painter keeps edges light, a lamp does not | Lift the colour up to 15% where the smooth clay slope turns away; take the slope from the clay function, not from the triangles, which gives speckles |
| Pictures did not change after a repair, or are paler than before | The build failed, or three.js was not found and WebGL drew them | Read the last lines of `web.sh`: `THE BUILD FAILED`, `NO three.js found` |
| Your marks say MATCH, the user says no | You compared with what you meant to build | Numbers of `parts.py` first, your own marks second |
| Bright pink, or holes in a game engine though your pictures were fine | Triangles face inwards; many viewers hide it by drawing both sides | Export with `web.mjs`, which turns them; check with `check_all.py` |
| Patches, loops or fingers gone in the light version | The reducer took them first | `--keep` for those parts, then `parts.py test` on the light file |
| Steel or gold is black | Metal shows only what it mirrors, and dark metal colours stay dark | Use lighter metal colours (steel near `#77736d`); the toolkit already gives metal a bright room to mirror |
| Gold looks like yellow plastic | Colour too strong and even | Greyer gold (`#b39661`), dark brown in grooves through `cavity` |
| Skin glows like wax, red fingers | Light passes too deep on a big or tough body | `Hide` instead of `Skin`, darker base colour |
| Thin fingers glow red on a small or cartoon character | The light depth of `Skin` suits a large face | In `load.js`, `Skin`: `sss` from .35 to about .16 |
| `smin/smax needs a third number` | The blend width was forgotten | Add it; 0 gives a hard join |
| Cloth torn or stepped beside a bag, belt or arm | The dent was made in coarse steps, or a cut slices through folds | Finer steps, softer `smax`; keep the cut outside the deepest fold |
| `web.sh` ends slightly above the triangle limit, or a checked pattern smears | The reducer stops close to the number, and colour lives on the points | Ask for half a percent less with `--max`; keep patterned parts finer with `--keep Scarf:3` |
| Black hair looks grey | Fur sheen on dark colours | `Hair` material, colours near `#09080a` |
| Pale, plastic look | Colours too light, one flat colour | Darker richer colours, mix by shape and noise |
| Bark, roots or soil look wet | `Wood` is polished timber | `Clay` for bark and earth |
| An arm looks withered or weak | Hand too small, armour hanging over the biceps, elbow a smooth ball, forearm pointing at the viewer | Measure with `compare.sh`; lift the armour, enlarge the hand, bring the hand forward so the forearm shows its length |
| The pose feels wrong although the overlay fits | Depth guessed: limb points at the viewer | Compare limb lengths, then look at close-ups turned 40, 90 and 180 degrees |
| A hand looks broken on a handle | Knuckles shown where the drawing shows the palm, or curls guessed | `grip()` with `fingers` turned, `hand({bar})` |
| `GRIP` message | Wrist bent too far, or fingers along the handle | Move the elbow or turn `fingers` |
| Fingers like strings of beads | Joints wider than the bones | Same radius through the joint, blend about 0.03 |
| Zig-zag or chain pattern in a mane | Locks set in rows | Golden-ratio angles (`i*0.618 % 1`), random length, swept back |
| Muscles like balloons or thorns | They sit on the body instead of in it | Sink them, raise the blend, use fewer |
| Creases on a face look like worms | Groove too thin and deep | Width 0.02 m or more, half the depth |
| Teeth like pegs with gaps | Pointed shape used for flat teeth | `tooth()`, half width slightly over half the spacing |
| Painted edges are ragged | Grid coarser than the painted line | Smaller grid size for that part |
| A knob or step at a joint | Two overlapping ends do not line up | Shorten the hidden stub, cover it with a band |
| One part hides another that the drawing shows | Depth or size guessed | Use the overlay; move the front part, then the joint |
| Fur like a pinecone or leaves | Locks too wide, dark roots | Halve the width, double the count, lower contrast |
| Short face fur looks like stubble or tar drops, and the wrinkles vanish | Hairs too thick, spread evenly over the folds | Hair half as wide on the front of the face; skip most hairs on brow, bridge and snout with a soft random edge; make the folds about 5 mm high |
| A hard line where fur stops | The fur rule switches at one position | Let the chance of a hair fall slowly over 5 to 10 cm |
| The scowl is missing although the overlay fits | Brow ridge too thin, blended too softly into the skull | Thicker ridge that sinks towards the nose, blend about 0.02, its shadow falls on the eye |
| Horn or claw tip glows red or pale | `Shell` lets light through thin tips | `Leather` with a near-black tip colour |
| A neck or bust ends in a straight stump | End locks hang straight down from one ring | Root them at different heights and aim them inwards, longest in the middle |
| Bald patches in fur | Locks rooted under the raised surface | Scatter on the raised surface, `sink` near 0 |
| Hair like a helmet, wig or tuft | It stands off and starts at one line | Let it lie on the skull before it falls |
| Face looks human or blank when it should not | Small mouth, long face, thin nose | See the two face recipes |
| `HOLE` message, or holes | Clay reached the edge of its box | Make the box bigger |
| `FLAT` message, or a part you wrote is missing | A piece shrank to a line: zero radius, two equal path points, or an outline drawn twice | Check that piece's radius and path. On a `lathe` that starts or ends at radius 0 a few percent are only the closed middle: fine when the picture shows no hole |
| Cross-shaped crease in smooth skin | Baku measured the brush along edges | Use `brush()`, which sets straight-line distance for wide strokes |
| Body pokes through clothes | Same surface twice | Shrink the body there with `smax(body, cloth + 0.012)` |
| Things float beside the body | Placed by eye from the front | Look from the side; place with `push()` |
| Dead eyes | No light spot in them | Turn the head or move the `Spark` light |
| Twist or crack in a closed ring | Tube ends do not meet | `loop:true` and `bag.out(true)` |

## Exact tools and exact maths

This is everything the method uses. Every shape is computed by the code in the Toolkit. No image-to-3D generator, no photo scan and no hand sculpting program is part of it. When you work in another language, build these formulas and you get the same shapes.

### Tools

| Job | Tool (version it was tested with) | File |
|---|---|---|
| Shapes | Node.js 25.4, plain JavaScript, no packages (18+ is enough) | `kit.mjs`, `body.mjs`, `dress.mjs` |
| Red outline of one part, its points, and the same line on the model | Python with numpy and Pillow | `outline.py` |
| Red outline of the whole figure, its widths | Python 3.14 with numpy 2.5 and Pillow 12.3 | `trace.py` |
| **Way 1:** fine brush strokes, light, pictures | Baku `ba` 0.7.5 (its renderer is Cycles) | `load.js`, `shoot.js`, `make.sh` |
| **Way 2:** light, pictures, web page | three.js r187 in headless Chrome | `web.mjs`, `web.sh` |
| **Way 3:** the same without a library | WebGL 2, written out in `web.mjs`, in headless Chrome | `web.mjs`, `web.sh` |
| Pictures with nothing installed but Node | own small renderer on the processor | `snap.mjs` |
| Fewer triangles | own reducer in Node | `light.mjs` |
| Fault check in numbers | Python with numpy | `check_all.py` |
| Every part against its place on the sheet | Python with numpy and Pillow, Node | `parts.py` |
| Inner lines, even colour, unasked changes: every part as large as the user looks at it | Python with numpy and Pillow, Node | `close.py` |
| Every line of the brief proved by a fresh picture | Python | `brief_check.py` |
| Joining separate parts into one surface (only if you have it) | Blender 5.3 with its Python | `join_parts.py` |
| Cropping sheets, turning video | ffmpeg 8 | `turntable.sh` |
| Making the watcher look at every window | Python with Pillow | `watch.py` |
| Colours of sheet and model at the same places | Python with Pillow | `colours.py` |
| Pictures from below (only if you have it; else a camera with `high` below 0) | Blender | `under.py` |
| Judging the result | the agent's own eyes on every picture | "Check and fix" |

### Maths of the shape

Units are metres, Z up, front -Y. Clay is a **signed distance function** `f(x,y,z)`: below 0 inside, 0 on the skin, above 0 outside.

| Step | Formula | In code |
|---|---|---|
| Ellipsoid, centre c, radii r | `p=(x-c)/r`, `k0=length(p)`, `k1=length(p/r)`, `f=k0*(k0-1)/k1` | `ell` |
| Limb from a to b, radii r0, r1 | `t=clamp(dot(x-a,b-a)/dot(b-a,b-a),0,1)`, `f=length(x-a-t*(b-a))-(r0+(r1-r0)*t)` | `cone` |
| Melt two shapes over width k | `h=max(k-abs(a-b),0)/k`, `f=min(a,b)-h*h*k/4` | `smin` |
| Cut or limit softly | `smax(a,b,k)=-smin(-a,-b,k)` | `smax` |
| Soft step | `t=clamp((x-a)/(b-a),0,1)`, `t*t*(3-2*t)` | `sstep` |
| Curve through points a b c d, between b and c | Catmull-Rom: `.5*(2b+(c-a)u+(2a-5b+4c-d)u²+(3b-a-3c+d)u³)` | `spline` |
| Direction out of the skin | `n=normalise(f(x+e)-f(x-e), f(y+e)-f(y-e), f(z+e)-f(z-e))`, e = 1.2 mm | `grad` |
| Put a point on the skin, or `off` above it | up to 14 times `p=p-0.9*(f(p)-off)*n`, stop below 0.2 mm | `push`, `settle` |
| How deep a crease is, for dark colour | `clamp(f(p+n*d)/d,0,1)`: 1 open, 0 deep. d = 2 cm | `cavity` |
| Wrinkles, pores, uneven colour | Perlin gradient noise with fade `t³(6t²-15t+10)`, always the same seed | `noise` |
| Flat plates and outlines | signed distance to a polygon: nearest edge, sign by counting crossings | `sdPoly` |

**Clay to surface:** naive surface nets on a grid of size h. In each cell whose corners change sign, put one point at the average of the crossings on its edges (`t=va/(va-vb)`); join the points of the four cells round every crossed grid edge into one quad. Blocks of 8 x 8 x 8 cells with `abs(f)>10h` at the middle are skipped, which makes it fast. Rule: h is at most a third of the thinnest detail. Face 1 to 2 mm, hand 2 mm, body 5 to 6 mm.

**Thin things** (hair, trims, cloth, chains) are not clay. They are grids of points swept along a curve: `tube` with side `b` made square to the direction d by `b-d*dot(b,d)`, `ribbon`, `sheet`, and `lathe` for round things.

**Smooth normals and colour:** colours are given per point in sRGB and stored linear: `c<=.04045 ? c/12.92 : ((c+.055)/1.055)^2.4`.

### Maths of matching a sheet

1. **Scale:** `metres per pixel = real height / (ground row - top row)`. Then `x=(column-cx)*k`, `z=(ground-row)*k`. Example: 2.25 m over 900 pixels gives k = 0.0025, so a shoulder 120 pixels from the middle lies at 0.30 m.
2. **Paper:** fit `colour = c0+c1x+c2y+c3xy+c4x²+c5y²` by least squares to the border of the crop, eight times, each time only with pixels that already fit.
3. **Figure:** a pixel belongs to it when the red, green and blue differences to that paper add up to more than `--tol` (30). Small gaps are closed, the largest connected piece is kept.
4. **Widths:** the first and last figure pixel in a row give the width at that height; front view gives width, side view gives depth. These numbers go into `body()`.
5. **Agreement:** `pixels in both / pixels in either`, drawing against model. `trace.py score` prints it with the widest differences in cm: more than 1.2% of the height is listed. Repair the largest first.

Without a side view the depth is an estimate. Say so to the user.

### Maths of the other steps

- **Fewer triangles:** quadric edge collapse (Garland and Heckbert). Each point keeps the sum of its planes `w*(ax+by+cz+d)²`, w = triangle area; the edge with the lowest sum goes first. Open borders get extra planes with weight 20 times the edge length squared, colour borders cost more, and a collapse that turns a triangle by more than about 78° (cosine below 0.2) is refused.
- **Joining parts:** voxel remesh in Blender with `grid` about a third of the thinnest part, then smoothing only near the seam (factor .5, 6 rounds), then reduction to the wanted number.

### Light and camera

| | Baku | three.js |
|---|---|---|
| Camera | 100 mm lens, 36 mm high sensor | 24° view |
| Lights | 5 area lights: warm key 92, cool fill 30, warm rim 120, cool rim 70, small spark 7, for a 1.45 m model, times (height/1.45)² | 3 directional: warm key 2.6 with shadow, cool fill .7, warm rim 2.2, plus a mirrored room |
| Tone | AgX, Medium High Contrast | ACES Filmic, exposure 1.05 |
| Quality | 24 samples with noise removal, or `params.samples` | live, 2048 shadow map |
| Material | Principled BSDF | the same roughness and metal numbers |

A long lens keeps a face in true proportion. A wide one makes noses big and ears small: never judge a likeness with it.

## The second and third way: three.js, or plain WebGL

The shapes (`kit.mjs`, `body.mjs`) are plain JavaScript. Baku only colours, lights and photographs them, and three.js can do that too, or WebGL without any library. `web.sh` runs the whole way in one command. It takes three.js when it finds it (`vendor/` or `THREE=`), else plain WebGL, and says which:

```bash
./web.sh model.mjs NAME 1.5                              # shapes, NAME.glb, NAME.html to turn with the mouse, sheet.png with four sides and all closeups
./web.sh model.mjs NAME 2 --max 60000 --keep Head:3      # the same with few triangles; the part Head keeps three times its share
node snap.mjs any.glb look.png "0,-0.1,1.6,0.35,0"       # pictures of any .glb, also without a browser or graphics card
```

It never downloads anything. Missing browser: it still writes the `.glb` and draws the sheet with `snap.mjs`. With `match` entries in the model it also writes `light_match0_raw.png` and so on, so `compare.sh`, `watch.py`, `colours.py`, `trace.py score` and `parts.py` all work without Baku. **Do not write your own `.glb` exporter, picture maker or triangle reducer. They are here and tested.**

Measured on one buffalo head with fur, ten pictures: Baku `light` 24 seconds, `web.sh` 14 seconds. The web way does not use the queue for graphics memory, so several models can be checked side by side.

| Work | three.js, or plain WebGL | Baku |
|---|---|---|
| Shape, pose, joints, colours: rounds 1 to 4 | **use this**: fast, turns live, runs where nothing can be installed | same shapes, slower pictures |
| Low-poly and high-poly models | **use this**, also for the final pictures | also possible |
| `check_all.py`, `trace.py` | work without either | |
| Fewer triangles | `--max` | also possible |
| Gold, steel, cloth, horn, eyes, glow | good | better: real mirrors |
| Skin that lets light through, soft shadows in corners, pores, weave, fur shine | simple imitation, or missing | **use this** for ultra-realistic work and the last pictures |
| Fine strokes (`strokes` in `M.done`) | not made: build wrinkles and veins into the clay function | **use this** |

Rules for the web way:

- Judge colours in `sheet.png`, never in a `snap.mjs` picture: that one has simple light and no real metal.
- **Bright pink in a `snap.mjs` picture** is the back of a surface: inside out or open. Never deliver with pink in it. `BACK TO FRONT` in `check_all.py` is the same fault in numbers.
- `--max` cannot save thin hair: locks shrink to nothing and the fur goes bald. Scatter fewer and wider locks in the model, or set `--keep Fur:4`.
- Look at the close-ups again after `--max`. Fingers, eyelids and lips suffer first; give them `--keep`.
- The work stays the same. A faster picture is for more rounds, not for fewer checks.

## Baku facts

- The JavaScript is close to Blender's Python: `D` is `bpy.data`, `C` is `bpy.context`; keyword arguments become one object, `keyframe_insert('location', {frame: 1})`.
- Script paths must be absolute; `fs` reads only below `--root`. A failed script undoes its scene changes; its message is in `out_NAME/load.js.log`.
- One session keeps Blender warm. It closes itself after about 10 idle minutes; `make.sh` starts it again.
- The first real render in a session takes longer. Render one job at a time on a Mac.
- Brush kinds: inflate, deflate, crease, ridge, flatten, pinch, grab, smooth, clay.
- `ba describe <command> --full` lists every option.

## When the user wants a free CC0 model as the start

1. **Search** for the thing itself and for useful pieces of it (a body, a hand, horns). Places with CC0 work: MakeHuman (bodies), Blender Studio's Human Base Meshes, Poly Haven (props, plants, surfaces), Quaternius (simple figures), Smithsonian Open Access (scans), OpenGameArt and Sketchfab filtered to CC0.
2. **Check the licence on the model's own page.** It must say CC0 or public domain. "Free", "free for personal use", CC-BY and "editorial" are not CC0. Leave out copies of characters from games, films or brands, whatever the page claims.
3. **Look at the preview** beside the wanted quality. If nothing is good enough, say so with the pictures and ask whether to build from scratch.
4. **Show the choice** with name, link, licence, size and picture, and download only after a yes. Unpack into its own empty folder. Write name, author, link, licence and date into the model's README.
5. **Open it in Blender** and check: real height in metres, facing -Y, Z up, feet at 0, loose or doubled points, inside-out faces.
6. **Modify it until it is a new design:** proportions, face, hands and outline first, then new clothes, hair and props built with the toolkit, new colours, the finest layer . Write the brief first, as on Path 1 or 2, and pass the same gate. A recoloured download is not finished.

## Toolkit

Unpack these with the setup command; reading them is only needed to change how they work.

```js file=kit.mjs
// kit.mjs: clay shapes, surface mesher, tubes, ribbons, fur. Metres, Z up, the model faces -Y.
import fs from 'fs';
export const V = {
  add:(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]], sub:(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]], mul:(a,s)=>[a[0]*s,a[1]*s,a[2]*s],
  dot:(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2], cross:(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],
  len:a=>Math.hypot(a[0],a[1],a[2]), norm:a=>{const l=Math.hypot(a[0],a[1],a[2])||1;return [a[0]/l,a[1]/l,a[2]/l];}, mix:(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t] };
export const clamp=(x,a=0,b=1)=>x<a?a:x>b?b:x, lerp=(a,b,t)=>a+(b-a)*t, sstep=(a,b,x)=>{const t=clamp((x-a)/(b-a));return t*t*(3-2*t);};
export const smin=(a,b,k)=>{ if(!(k>0)&&k!==0&&!(k<0)) throw new Error('smin/smax needs a third number: how softly to blend'); if(k<=0) return Math.min(a,b); const h=Math.max(k-Math.abs(a-b),0)/k; return Math.min(a,b)-h*h*k*.25; };
export const smax=(a,b,k)=>-smin(-a,-b,k);
// ---- noise
const P=new Uint8Array(512); { let s=1337; const r=()=>(s=(s*16807)%2147483647)/2147483647; const p=[...Array(256).keys()]; for(let i=255;i>0;i--){const j=Math.floor(r()*(i+1));[p[i],p[j]]=[p[j],p[i]];} for(let i=0;i<512;i++)P[i]=p[i&255]; }
const G=(h,x,y,z)=>{h&=15;const u=h<8?x:y,v=h<4?y:(h===12||h===14)?x:z;return((h&1)?-u:u)+((h&2)?-v:v);};
export function noise(x,y,z){const X=Math.floor(x),Y=Math.floor(y),Z=Math.floor(z);x-=X;y-=Y;z-=Z;const f=t=>t*t*t*(t*(t*6-15)+10),u=f(x),v=f(y),w=f(z);const a=X&255,b=Y&255,c=Z&255;
  const A=P[a]+b,AA=P[A&511]+c,AB=P[(A+1)&511]+c,B=P[a+1]+b,BA=P[B&511]+c,BB=P[(B+1)&511]+c;
  return lerp(lerp(lerp(G(P[AA&511],x,y,z),G(P[BA&511],x-1,y,z),u),lerp(G(P[AB&511],x,y-1,z),G(P[BB&511],x-1,y-1,z),u),v),lerp(lerp(G(P[(AA+1)&511],x,y,z-1),G(P[(BA+1)&511],x-1,y,z-1),u),lerp(G(P[(AB+1)&511],x,y-1,z-1),G(P[(BB+1)&511],x-1,y-1,z-1),u),v),w);}
export function rng(seed){let s=seed%2147483647||1;return()=>(s=(s*16807)%2147483647)/2147483647;}
// ---- shapes: each returns a distance function
export const ell=(c,r)=>(x,y,z)=>{const a=(x-c[0])/r[0],b=(y-c[1])/r[1],d=(z-c[2])/r[2];const k0=Math.sqrt(a*a+b*b+d*d),e=a/r[0],f=b/r[1],g=d/r[2],k1=Math.sqrt(e*e+f*f+g*g);return k1<1e-9?-Math.min(r[0],r[1],r[2]):k0*(k0-1)/k1;};
export const sph=(c,r)=>(x,y,z)=>Math.sqrt((x-c[0])**2+(y-c[1])**2+(z-c[2])**2)-r;
export const cone=(a,b,r0,r1)=>{const d=V.sub(b,a),L=V.dot(d,d);return(x,y,z)=>{const px=x-a[0],py=y-a[1],pz=z-a[2];let t=(px*d[0]+py*d[1]+pz*d[2])/L;t=t<0?0:t>1?1:t;return Math.sqrt((px-d[0]*t)**2+(py-d[1]*t)**2+(pz-d[2]*t)**2)-(r0+(r1-r0)*t);};};
export const frameEll=(c,ax,r)=>{const e=ell([0,0,0],r);return(x,y,z)=>{const p=[x-c[0],y-c[1],z-c[2]];return e(V.dot(p,ax[0]),V.dot(p,ax[1]),V.dot(p,ax[2]));};};
export const frameBox=(c,ax,h,r)=>(x,y,z)=>{const p=[x-c[0],y-c[1],z-c[2]];const q=[0,1,2].map(i=>Math.abs(V.dot(p,ax[i]))-h[i]+r);return Math.hypot(Math.max(q[0],0),Math.max(q[1],0),Math.max(q[2],0))+Math.min(Math.max(q[0],q[1],q[2]),0)-r;};
export function spline(pts){ // Catmull-Rom through points -> f(t) 0..1
  const n=pts.length-1;return t=>{const s=clamp(t)*n,i=Math.min(Math.floor(s),n-1),u=s-i;const p=k=>pts[clamp(k,0,n)];const a=p(i-1),b=p(i),c=p(i+1),d=p(i+2);return b.map((_,j)=>.5*((2*b[j])+(-a[j]+c[j])*u+(2*a[j]-5*b[j]+4*c[j]-d[j])*u*u+(-a[j]+3*b[j]-3*c[j]+d[j])*u*u*u));};}
// ---- mesher: naive surface nets on a grid, skipping blocks far from the surface
let PART='';export function mesh(sdf,lo,hi,h,quiet){ // quiet: no warning when the clay runs out of the box on purpose
  const n=[0,1,2].map(i=>Math.ceil((hi[i]-lo[i])/h)+1),[nx,ny,nz]=n,B=8,g=new Float32Array(nx*ny*nz);const id=(i,j,k)=>i+nx*(j+ny*k);
  for(let k=0;k<nz;k+=B)for(let j=0;j<ny;j+=B)for(let i=0;i<nx;i+=B){const c=sdf(lo[0]+(i+B/2)*h,lo[1]+(j+B/2)*h,lo[2]+(k+B/2)*h),far=Math.abs(c)>B*h*1.25;
    for(let z=k;z<Math.min(k+B,nz);z++)for(let y=j;y<Math.min(j+B,ny);y++)for(let x=i;x<Math.min(i+B,nx);x++)g[id(x,y,z)]=far?c:sdf(lo[0]+x*h,lo[1]+y*h,lo[2]+z*h);}
  let hit='';for(let k=0;k<nz;k++)for(let j=0;j<ny;j++)for(let i=0;i<nx;i++)if((i<2||j<2||k<2||i>nx-3||j>ny-3||k>nz-3)&&g[id(i,j,k)]<0){hit=[i<2?'-x':i>nx-3?'+x':'',j<2?'-y':j>ny-3?'+y':'',k<2?'-z':k>nz-3?'+z':''].filter(Boolean).join();k=nz;j=ny;break;}
  if(hit&&!quiet)console.error('HOLE in '+PART+': clay reaches the '+hit+' side of its box, make the box bigger: '+JSON.stringify([lo,hi]));
  const vid=new Int32Array(nx*ny*nz).fill(-1),pos=[];
  for(let k=0;k<nz-1;k++)for(let j=0;j<ny-1;j++)for(let i=0;i<nx-1;i++){let sx=0,sy=0,sz=0,c=0,m=0;const v=[];for(let q=0;q<8;q++){const d=g[id(i+(q&1),j+((q>>1)&1),k+(q>>2))];v.push(d);if(d<0)m|=1<<q;}
    if(m===0||m===255)continue;for(let a=0;a<8;a++)for(let b=0;b<3;b++){const e=a|(1<<b);if(e===a)continue;if((v[a]<0)!==(v[e]<0)){const t=v[a]/(v[a]-v[e]);sx+=(a&1)+(b===0?t:0);sy+=((a>>1)&1)+(b===1?t:0);sz+=(a>>2)+(b===2?t:0);c++;}}
    vid[id(i,j,k)]=pos.length/3;pos.push(lo[0]+(i+sx/c)*h,lo[1]+(j+sy/c)*h,lo[2]+(k+sz/c)*h);}
  const f=[];const quad=(a,b,c,d,flip)=>flip?f.push(a,d,c,b):f.push(a,b,c,d);
  for(let k=1;k<nz-1;k++)for(let j=1;j<ny-1;j++)for(let i=1;i<nx-1;i++){const a=g[id(i,j,k)]<0;
    if(a!==(g[id(i+1,j,k)]<0))quad(vid[id(i,j-1,k-1)],vid[id(i,j,k-1)],vid[id(i,j,k)],vid[id(i,j-1,k)],!a);
    if(a!==(g[id(i,j+1,k)]<0))quad(vid[id(i-1,j,k-1)],vid[id(i-1,j,k)],vid[id(i,j,k)],vid[id(i,j,k-1)],!a);
    if(a!==(g[id(i,j,k+1)]<0))quad(vid[id(i-1,j-1,k)],vid[id(i,j-1,k)],vid[id(i,j,k)],vid[id(i-1,j,k)],!a);}
  return {p:new Float32Array(pos),f:new Int32Array(f),s:4};}
export function grad(sdf,x,y,z,e=.0012){return V.norm([sdf(x+e,y,z)-sdf(x-e,y,z),sdf(x,y+e,z)-sdf(x,y-e,z),sdf(x,y,z+e)-sdf(x,y,z-e)]);}
export function push(sdf,p,off=0){let q=[...p];for(let i=0;i<14;i++){const d=sdf(...q)-off;if(Math.abs(d)<2e-4)break;q=V.add(q,V.mul(grad(sdf,...q),-d*.9));}return q;}
// ---- growing meshes: many small pieces in one object
export class Bag{constructor(){this.p=[];this.f=[];this.c=[];}
  grid(nu,nv,fn,col,{closeU=false,capV=false,strand=false}={}){const o=this.p.length/3,f0=this.f.length;for(let j=0;j<=nv;j++)for(let i=0;i<(closeU?nu:nu+1);i++){const q=fn(i/nu,j/nv);this.p.push(...q);this.c.push(...col(i/nu,j/nv,q),strand?.05+.9*i/nu:0);}
    const w=closeU?nu:nu+1;for(let j=0;j<nv;j++)for(let i=0;i<nu;i++){const a=o+j*w+i,b=o+j*w+(i+1)%w;this.f.push(a,b,b+w,a+w);}
    if(capV)for(const j of[0,nv]){let m=[0,0,0];for(let i=0;i<w;i++)for(let k=0;k<3;k++)m[k]+=this.p[(o+j*w+i)*3+k]/w;const c=this.p.length/3;this.p.push(...m);this.c.push(...col(.5,j/nv,m),strand?.5:0);for(let i=0;i<nu;i+=1){const a=o+j*w+i,b=o+j*w+(i+1)%w;j?this.f.push(a,b,c,c):this.f.push(b,a,c,c);}}
    const ring=closeU&&!capV&&V.len(V.sub(this.p.slice(o*3,o*3+3),this.p.slice((o+nv*w)*3,(o+nv*w)*3+3)))<1e-6;if(closeU&&(capV||ring)){let vol=0;const T=i=>[this.p[i*3],this.p[i*3+1],this.p[i*3+2]];for(let i=f0;i<this.f.length;i+=4){const[q,r,s,u]=this.f.slice(i,i+4).map(T);vol+=V.dot(q,V.cross(r,s))+V.dot(q,V.cross(s,u));}if(vol<0)for(let i=f0;i<this.f.length;i+=4){const x=this.f[i],y=this.f[i+1],z=this.f[i+2],w2=this.f[i+3];if(z===w2){this.f[i]=y;this.f[i+1]=x;}else{this.f[i+1]=w2;this.f[i+3]=y;}}}
    return this;}
  tube(curve,rad,nu,nv,col,{up=[0,0,1],flat=1,mod=null,loop=false,strand=false}={}){const e=1e-3;let u0=null;const fr=[];for(let j=0;j<=nv;j++){const t=j/nv,c=curve(t),d=V.norm(V.sub(curve(Math.min(1,t+e)),curve(Math.max(0,t-e))));let b=loop?up:(u0||up);const off=w=>V.sub(w,V.mul(d,V.dot(w,d)));let w=off(b);if(V.len(w)<.02)w=off(u0||[0,1,0]);if(V.len(w)<.02)w=off([1,0,0]);b=V.norm(w);u0=b;fr.push([c,b,V.cross(d,b)]);}
    return this.grid(nu,nv,(u,v)=>{const[c,b,s]=fr[Math.round(v*nv)],a=u*2*Math.PI;let r=rad(v);if(mod)r*=mod(u,v);return V.add(c,V.add(V.mul(s,Math.cos(a)*r),V.mul(b,Math.sin(a)*r*flat)));},col,{closeU:true,capV:!loop,strand});}
  // A fur or hair lock: flat clump with strand grooves, sunk root, long pointed tip. a=root, b=bend, c=tip, n=outward, side=S-curve
  lock(a,b,c,n,w,th,col,{seg=9,side=0,ns=10}={}){const q=t=>V.add(V.add(V.mul(a,(1-t)*(1-t)),V.mul(b,2*t*(1-t))),V.mul(c,t*t));const sd=V.norm(V.cross(V.sub(c,a),n)),L=V.len(V.sub(c,a));const sq=t=>V.add(q(t),V.mul(sd,side*L*Math.sin(t*Math.PI*1.5)*t));
    const sec=[...Array(ns).keys()].map(i=>{const x=i/ns*2*Math.PI-Math.PI/2,up=Math.sin(x)>0;const g=up?1+.3*Math.cos(Math.cos(x)*Math.PI*2.6):1;return[Math.cos(x),Math.sin(x)*(up?.78*g:.5)];});
    return this.grid(ns,seg,(u,v)=>{const i=Math.round(u*ns)%ns,m=sq(v),d=V.norm(V.sub(sq(Math.min(1,v+.02)),sq(Math.max(0,v-.02))));let o=V.norm(V.sub(n,V.mul(d,V.dot(n,d))));const s=V.cross(d,o),k=v<.25?lerp(.7,1,sstep(0,.25,v)):Math.max(.015,1-Math.pow((v-.25)/.75,1.55));return V.add(m,V.add(V.mul(s,sec[i][0]*w*k),V.mul(o,sec[i][1]*th*Math.sqrt(k))));},(u,v,p)=>col(v,Math.max(0,Math.sin(u*2*Math.PI-Math.PI/2))),{closeU:true,capV:true,strand:true});}
  out(weld=false){if(weld){const m=new Map(),re=[],P=[],Cc=[];for(let i=0;i<this.p.length/3;i++){const k=[0,1,2].map(j=>Math.round(this.p[i*3+j]*2e5)).join();if(!m.has(k)){m.set(k,P.length/3);P.push(...this.p.slice(i*3,i*3+3));Cc.push(...this.c.slice(i*4,i*4+4));}re.push(m.get(k));}this.p=P;this.c=Cc;this.f=this.f.map(i=>re[i]);}
    return{p:new Float32Array(this.p),f:new Int32Array(this.f),c:new Float32Array(this.c),s:4};}}
export const hex=h=>[1,3,5].map(i=>{const c=parseInt(h.slice(i,i+2),16)/255;return c<=.04045?c/12.92:((c+.055)/1.055)**2.4;});
export function sdPoly(poly,x,y){let d=1e9,s=1;for(let i=0,j=poly.length-1;i<poly.length;j=i++){const[ax,ay]=poly[i],[bx,by]=poly[j];const ex=bx-ax,ey=by-ay,wx=x-ax,wy=y-ay,t=clamp((wx*ex+wy*ey)/(ex*ex+ey*ey));d=Math.min(d,(wx-ex*t)**2+(wy-ey*t)**2);const c1=y>=ay,c2=y<by,c3=ex*wy>ey*wx;if((c1&&c2&&c3)||(!c1&&!c2&&!c3))s=-s;}return s*Math.sqrt(d);}
// ---- mirrored copy of a mesh across x=0 (build one hand or foot, get two)
export function mirrorX(m){const o=m.p.length/3,p=new Float32Array(o*6),f=new Int32Array(m.f.length*2);p.set(m.p);f.set(m.f);for(let i=0;i<o;i++){p[(o+i)*3]=-m.p[i*3];p[(o+i)*3+1]=m.p[i*3+1];p[(o+i)*3+2]=m.p[i*3+2];}
  for(let i=0;i<m.f.length;i+=4){const[a,b,c,d]=m.f.slice(i,i+4);f.set([a+o,d+o,c+o,b+o],m.f.length+i);}return{p,f,s:4};}
// ---- lathe: profile [[radius,height],...] spun round an axis through c. For pots, lamps, wheels, posts
export function lathe(bag,prof,c,col,{axis=[0,0,1],nu=64,nv=90,mod=null}={}){const s=spline(prof),x=V.norm(Math.abs(axis[2])>.9?V.cross([0,1,0],axis):V.cross(axis,[0,0,1])),y=V.cross(axis,x);
  return bag.grid(nu,nv,(u,v)=>{const[r0,z]=s(v),r=Math.max(1e-5,r0)*(mod?mod(u,v):1),a=u*2*Math.PI;return V.add(c,V.add(V.mul(axis,z),V.add(V.mul(x,Math.cos(a)*r),V.mul(y,Math.sin(a)*r))));},col,{closeU:true,capV:true});}
// ---- ribbon: flat cloth with thickness along path(v). wid(v,s) width, wdir(v) width direction, wave(s,v) folds
export function ribbon(bag,path,wid,wdir,th,nu,nv,col,wave=()=>0){const e=1e-3;return bag.grid(nu*2,nv,(u,v)=>{const k=u*2,top=k<=1,s=top?k:2-k,c=path(v),d=V.norm(V.sub(path(Math.min(1,v+e)),path(Math.max(0,v-e))));let w=wdir(v);w=V.norm(V.sub(w,V.mul(d,V.dot(w,d))));const n=V.cross(d,w),edge=Math.min(1,Math.min(s,1-s)*nu*.9);
  return V.add(c,V.add(V.mul(w,(s-.5)*wid(v,s)),V.mul(n,wave(s,v)+(top?1:-1)*th*.5*(.35+.65*edge))));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:true});}
// ---- scatter locks evenly over clay. keep(p) returns null, or {dir,len,w,col(v,ridge),lift,sp}. For fur, feathers, leaves, petals, scales
export function scatter(bag,sdf,pts,space,keep,R,{sink=-.0015,seg=6,ns=6,eps=.004,jitter=.3}={}){const rr=(a,b)=>a+(b-a)*R(),cell=new Map(),n=pts.length/3;let made=0;
  for(let t=0;t<n*1.2;t++){const i=Math.floor(R()*n)*3,p=[pts[i],pts[i+1],pts[i+2]],o=keep(p);if(!o)continue;const sp=space*(o.sp||1),g=p.map(v=>Math.floor(v/space));let ok=true;
    for(let a=-1;a<2&&ok;a++)for(let b=-1;b<2&&ok;b++)for(let c=-1;c<2&&ok;c++)for(const q of cell.get([g[0]+a,g[1]+b,g[2]+c].join())||[])if((q[0]-p[0])**2+(q[1]-p[1])**2+(q[2]-p[2])**2<sp*sp){ok=false;break;}
    if(!ok)continue;const k=g.join();cell.has(k)?cell.get(k).push(p):cell.set(k,[p]);const nn=grad(sdf,...p,eps);let d=V.norm(V.sub(o.dir,V.mul(nn,V.dot(o.dir,nn))));d=V.norm(V.add(d,V.mul(V.cross(d,nn),rr(-jitter,jitter))));
    const l=o.len*rr(.8,1.25),a=V.add(p,V.mul(nn,sink)),li=(o.lift??.16)*rr(.7,1.35);bag.lock(a,V.add(a,V.add(V.mul(d,l*.5),V.mul(nn,l*li*1.25+.1*o.w))),V.add(a,V.add(V.mul(d,l),V.mul(nn,l*li*.75))),nn,o.w*rr(.8,1.25),o.w*(o.thick??.6),o.col,{seg,side:rr(-.12,.12),ns});made++;}return made;}
// ---- one brush stroke for Baku. pts: one point or a list. Wide soft brushes use straight-line distance, fine creases follow the surface
export const brush=(op,pts,radius,strength,x={})=>({op,...(Array.isArray(pts[0])?{curve:pts}:{at:pts}),radius,strength,...(op==='crease'||op==='pinch'?{}:{topology_aware:false}),...x});
// ---- collects parts, writes them for Baku. col(x,y,z) gives linear rgb; Bags already carry colours
export class Model{constructor(out){if(!out)throw new Error('give an output folder');this.out=out;this.parts=[];this.lo=[9e9,9e9,9e9];this.hi=[-9e9,-9e9,-9e9];fs.mkdirSync(out,{recursive:true});}
  // part: like add, but the shape is a function, so parts can be split over processes (SHARD=0/4) or kept from the last run (ONLY=Name,Name)
  part(name,mat,make,col){const k=this.k=(this.k??-1)+1,side=`${this.out}/${name}.json`,[i,n]=(process.env.SHARD||'0/1').split('/').map(Number),only=process.env.ONLY;
    if(process.env.SHARD){if(k%n!==i||(only&&!only.split(',').includes(name)&&fs.existsSync(side)))return this;const t=Date.now();this.inPart=1;PART=name;this.add(name,make(),mat,col);this.inPart=0;fs.writeFileSync(side,JSON.stringify({part:this.parts.at(-1),box:this.box}));console.log(name,((Date.now()-t)/1000).toFixed(1)+'s');return this;}
    if(process.env.MERGE){const s=JSON.parse(fs.readFileSync(side));this.parts.push(s.part);for(let k=0;k<3;k++){this.lo[k]=Math.min(this.lo[k],s.box[0][k]);this.hi[k]=Math.max(this.hi[k],s.box[1][k]);}return this;}
    return this.add(name,make(),mat,col);}
  add(name,m,mat,col){if(process.env.SHARD&&!this.inPart)return this;{let flat=0;const n=m.f.length/4,P=i=>[m.p[i*3],m.p[i*3+1],m.p[i*3+2]];for(let i=0;i<m.f.length;i+=4){const[a,b,c,d]=[P(m.f[i]),P(m.f[i+1]),P(m.f[i+2]),P(m.f[i+3])];if(V.len(V.cross(V.sub(c,a),V.sub(m.f[i+2]===m.f[i+3]?b:d,b)))<1e-10&&V.len(V.cross(V.sub(b,a),V.sub(c,a)))<1e-10)flat++;}if(flat/n>.03)console.error(`FLAT in ${name}: ${Math.round(flat/n*100)}% of it has no surface, a piece has collapsed`);}const b=[[9e9,9e9,9e9],[-9e9,-9e9,-9e9]];for(let i=0;i<m.p.length;i++){b[0][i%3]=Math.min(b[0][i%3],m.p[i]);b[1][i%3]=Math.max(b[1][i%3],m.p[i]);}this.box=b;const n=m.p.length/3;if(!n)throw new Error(name+' is empty');if(col){m.c=new Float32Array(n*4);for(let i=0;i<n;i++)m.c.set([...col(m.p[i*3],m.p[i*3+1],m.p[i*3+2]),0],i*4);}
    for(let i=0;i<n;i++)for(let k=0;k<3;k++){const v=m.p[i*3+k];if(!Number.isFinite(v))throw new Error(name+' has a broken point '+i);this.lo[k]=Math.min(this.lo[k],v);this.hi[k]=Math.max(this.hi[k],v);}
    const F=[],S=[];for(let i=0;i<m.f.length;i+=4){const[a,b,c,d]=m.f.slice(i,i+4);if(c===d){F.push(a,b,c);S.push(3);}else{F.push(a,b,c,d);S.push(4);}}
    const w=(k,a)=>fs.writeFileSync(`${this.out}/${name}.${k}`,Buffer.from(a.buffer,a.byteOffset,a.byteLength));w('p',m.p);w('f',new Int32Array(F));w('s',new Int32Array(S));w('c',m.c);this.parts.push({name,mat,verts:n,faces:S.length});return this;}
  done({strokes={},closeups=[],match=[],backdrop=[.085,.15,.145]}={}){if(process.env.SHARD)return;if(typeof strokes==='function')strokes=strokes();fs.writeFileSync(`${this.out}/parts.json`,JSON.stringify({parts:this.parts,lo:this.lo,hi:this.hi,strokes,closeups,match,backdrop}));console.log(this.parts.map(p=>`${p.name} ${p.verts}`).join(', '));console.log('size',this.hi.map((v,i)=>(v-this.lo[i]).toFixed(3)).join(' x '),'m');}}

// ---- build flat or at the origin, then colour it there and move it into place
export function paint(m,col){const n=m.p.length/3;m.c=new Float32Array(n*4);for(let i=0;i<n;i++)m.c.set([...col(m.p[i*3],m.p[i*3+1],m.p[i*3+2]),0],i*4);return m;}
export function warp(m,fn){const p=new Float32Array(m.p.length);for(let i=0;i<p.length;i+=3)p.set(fn(m.p[i],m.p[i+1],m.p[i+2]),i);const q=[m.p[0],m.p[1],m.p[2]],e=1e-4,o=fn(...q),j=[0,1,2].map(k=>V.sub(fn(...q.map((v,i)=>i===k?v+e:v)),o));let f=m.f;if(V.dot(j[0],V.cross(j[1],j[2]))<0){f=new Int32Array(m.f);for(let i=0;i<f.length;i+=4){const[a,b,c,d]=m.f.slice(i,i+4);c===d?f.set([b,a,c,c],i):f.set([a,d,c,b],i);}}return{p,f,c:m.c,s:4};}
export const frame=(o,X,Y,Z,s=1)=>(x,y,z)=>[0,1,2].map(i=>o[i]+(X[i]*x+Y[i]*y+Z[i]*z)*s); // local axes -> world
export const axes=(N,up=[0,0,1])=>{const Z=V.norm(N),Y=V.norm(V.sub(up,V.mul(Z,V.dot(up,Z))));return[V.cross(Y,Z),Y,Z];}; // [right, up, out] for a thing facing N
export const bend=(R,Ry=0)=>(x,y,z)=>[Math.sin(x/R)*(R+z),y,Math.cos(x/R)*(R+z)-R-(Ry?y*y/(2*Ry):0)]; // wrap round a limb of radius R
export const join=ms=>{let n=0,k=0;for(const m of ms){n+=m.p.length;k+=m.f.length;}const p=new Float32Array(n),c=new Float32Array(n/3*4),f=new Int32Array(k);let i=0,j=0;for(const m of ms){p.set(m.p,i);c.set(m.c,i/3*4);f.set(m.f.map(v=>v+i/3),j);i+=m.p.length;j+=m.f.length;}return{p,f,c,s:4};};
export const both=half=>[...half,...half.filter(p=>p[0]!==0).reverse().map(p=>[-p[0],p[1]])]; // right half of an outline, top to bottom -> whole outline
// ---- plate: armour, crowns, blades, badges. poly = flat outline (x right, y up), z is out. relief(x,y,e) adds height, e = distance in from the edge
export function plate(poly,{th=.02,rim=.02,rimH=.01,dome=0,domeW=.1,round=.004,edge=0,h=.006,relief=null,top=0}={}){const xs=poly.map(p=>p[0]),ys=poly.map(p=>p[1]),lo=[Math.min(...xs)-3*h,Math.min(...ys)-3*h],hi=[Math.max(...xs)+3*h,Math.max(...ys)+3*h];
  const f=(x,y,z)=>{const s=sdPoly(poly,x,y),e=-s;if(s>3*h)return s;const b=dome*sstep(0,domeW,e);let t=th;if(rimH)t+=rimH*(1-sstep(rim*.8,rim*1.05,e));if(edge)t=Math.min(t,.002+Math.max(0,e)*edge);if(relief)t+=relief(x,y,e);const lowSide=edge?-b-z-t:b-z;return smax(smax(s,z-b-t,round),lowSide,round*.5);};
  return mesh(f,[...lo,(edge?-th-rimH-top:0)-3*h],[...hi,th+rimH+dome+top+4*h],h);}
export const edgeOf=(poly,x,y)=>-sdPoly(poly,x,y);
// ---- sheet: thick cloth or skin from any surface(s,v) -> point. Torn hems: let the surface length depend on s
export function sheet(bag,surf,th,nu,nv,col){const e=2e-3;return bag.grid(nu*2,nv,(u,v)=>{const k=u*2,up=k<=1,s=up?k:2-k,c=surf(s,v),a=V.sub(surf(Math.min(1,s+e),v),surf(Math.max(0,s-e),v)),b=V.sub(surf(s,Math.min(1,v+e)),surf(s,Math.max(0,v-e))),n=V.norm(V.cross(a,b)),r=Math.min(1,Math.min(s,1-s)*nu*.9,(1-v)*nv*.7+.2);return V.add(c,V.mul(n,(up?1:-1)*th*.5*(.3+.7*r)));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:true});}
// ---- spike: claw, thorn, tusk, tooth. Curves from a to c by way of b
export const spike=(bag,a,b,c,r,col,{nu=14,nv=16,mod=null,blunt=.02,up=[.31,.77,.55],flat=1}={})=>{const q=t=>V.add(V.add(V.mul(a,(1-t)**2),V.mul(b,2*t*(1-t))),V.mul(c,t*t));return bag.tube(q,v=>r*Math.max(blunt,Math.pow(1-v,.72)),nu,nv,col,{mod,up,flat});};
// ---- flat-ended tooth, side by side with its neighbours. a = gum, c = biting edge
export const tooth=(bag,a,c,w,col,{flat=.62,up=[0,1,0]}={})=>bag.tube(t=>V.mix(a,c,t),v=>w*(.8+.24*Math.sin(Math.PI*Math.min(1,v*.75)))*(v>.86?Math.sqrt(Math.max(.05,1-((v-.86)/.14)**2*.85)):1),14,16,col,{up,flat});
// ---- hand, measured in half palm widths: x to the fingertips, y to the thumb side, z out of the palm. curl = bend of each finger joint
// ---- holding something: grip() turns the hand round a handle, hand({bar}) closes every finger joint until it touches it
// at = middle of the grip, along = handle direction on the thumb side, fingers = from wrist to knuckles, size = half palm width, r = handle radius, elbow = where the arm comes from
export function grip({at,along,fingers,elbow=null,right=true,size,r}){const T=V.norm(along),x=V.norm(fingers),y=V.norm(V.sub(T,V.mul(x,V.dot(T,x)))),z=right?V.cross(y,x):V.cross(x,y),zc=.4+r/size,lean=V.dot(T,x);if(Math.abs(lean)>.6)console.error('GRIP: fingers run along the handle, turn them more across it');const o=V.sub(at,V.add(V.mul(x,1.35*size),V.mul(z,zc*size))),e=elbow&&V.norm(V.sub(elbow,o));if(e&&V.dot(e,x)>-.55)console.error('GRIP: the wrist is bent more than a wrist can, move the elbow or turn the fingers');return{x,y,z,o,wrist:e?[V.dot(e,x)*1.3,V.dot(e,y)*1.3,V.dot(e,z)*1.3]:[-1.3,0,0],bar:{p:[1.35,0,zc],d:[lean,V.dot(T,y),0],r:r/size}};}
const toLine=(a,b,{p,d})=>{let m=9;for(let k=0;k<=12;k++){const q=V.sub(V.mix(a,b,k/12),p);m=Math.min(m,V.len(V.sub(q,V.mul(d,V.dot(q,d)))));}return m;};
export const THUMB={open:[[.3,.75,.3],[1.0,1.35,.55],[1.6,1.6,.85],[2.05,1.6,1.1]],fist:[[.3,.7,.35],[.72,1.24,1.1],[1.06,.86,1.84],[1.2,.12,1.95]],hilt:[[.3,.7,.35],[.72,1.28,1.0],[1.36,1.26,1.5],[1.9,1.0,1.56]]};
export function hand({curl=[.25,.45,.35],spread=.12,thumb='open',thick=1,lens=1,wrist=1.6,bar=null}={}){if(typeof thumb==='string')thumb=THUMB[thumb];const F=[[1.75,.74,.29,1.0],[1.86,.25,.3,1.1],[1.78,-.25,.29,1.02],[1.58,-.72,.255,.83]],cone3=[],tips=[],kn=[];
  F.forEach(([a,b,r,l],i)=>{r*=thick;const cv=Array.isArray(curl[0])?curl[i]:curl,sp=spread*(1.5-i);let p=[a,b,0],an=0;const seg=[cone([a-.9,b*.75,-.02],p,r,r*1.05)];kn.push(sph([a,b,-.1],r*1.12));[1.02,.74,.56].forEach((k,j)=>{if(bar){const lim=[1.7,1.85,1.25][j],a0=an;let w=0;for(;w<lim;w+=.02){const e=V.add(p,V.mul(V.norm([Math.cos(a0+w+.02),sp*(j?.6:1),Math.sin(a0+w+.02)]),k*l*lens));if(toLine(V.mix(p,e,.25),e,bar)<bar.r+r*(1-.06*j)*.94)break;}an+=w;}else an+=cv[j];const d=V.norm([Math.cos(an),sp*(j?.6:1),Math.sin(an)]),q=V.add(p,V.mul(d,k*l*lens));seg.push(cone(p,q,r*(1-.05*j),r*(.94-.06*j)),sph(q,r*(j<2?.97:.86)));if(j===2)tips.push({p:q,d,r:r*.86,n:V.norm([Math.sin(an),0,-Math.cos(an)])});p=q;});cone3.push(seg);});
  const T=thumb,tr=.33*thick,ts=[cone(T[0],T[1],tr*1.25,tr*1.02),sph(T[1],tr*1.06),cone(T[1],T[2],tr,tr*.95),sph(T[2],tr),cone(T[2],T[3],tr*.95,tr*.78)],td=V.norm(V.sub(T[3],T[2]));tips.push({p:T[3],d:td,r:tr*.8,n:V.norm(V.add(V.mul(V.norm(V.cross(td,[0,0,1])),-.6),[0,0,-.5]))});
  const palm=frameBox([.95,0,0],[[1,0,0],[0,1,0],[0,0,1]],[.95,1,.36],.32),pads=[frameEll([.62,.62,.32],[[1,0,0],[0,1,0],[0,0,1]],[.62,.4,.34]),frameEll([.72,-.6,.26],[[1,0,0],[0,1,0],[0,0,1]],[.66,.36,.28])],wr=cone(Array.isArray(wrist)?wrist:[-wrist,0,0],[.3,0,0],.64,.62);
  const f=(x,y,z)=>{let d=smin(palm(x,y,z),wr(x,y,z),.45);for(const p of pads)d=smin(d,p(x,y,z),.25);for(const k of kn)d=smin(d,k(x,y,z),.14);let g=9;for(const s of cone3){let q=9;for(const c of s)q=smin(q,c(x,y,z),.035);g=smin(g,q,.03);}d=smin(d,g,.12);let t=9;for(const c of ts)t=smin(t,c(x,y,z),.1);d=smin(d,t,lerp(.22,.035,sstep(.5,1.25,Math.hypot(x-T[0][0],y-T[0][1],z-T[0][2]))));if(z<.1&&x<2)for(const[a,b]of F)d-=.05*Math.exp(-(((y-b*(.6+.22*x))/.1)**2))*sstep(-.3,.6,x)*sstep(a+.1,a-.4,x)*sstep(.05,-.2,z);return d;};
  return{f,tips,lo:[-2.45,-2.1,-2.1],hi:[4.9,2.4,3.3]};}
// ---- 1 on open surface, towards 0 inside creases: use it to paint dirt and shadow into any clay
export const cavity=(sdf,p,d=.02)=>{const n=grad(sdf,...p,d*.25);return clamp(sdf(p[0]+n[0]*d,p[1]+n[1]*d,p[2]+n[2]*d)/d);};
export const settle=(sdf,p,off)=>sdf(...p)<off?push(sdf,p,off):p; // lift a point out of the clay, leave it alone when already clear
// ---- strap that hugs clay: belts, bands, wraps, necklaces. path(t) runs near the surface
export function strapOn(bag,sdf,path,wid,th,nu,nv,col,{off=.004,loop=false,wave=null}={}){const rows=[],T=t=>loop?(t%1+1)%1:clamp(t);for(let j=0;j<=nv;j++){const t=j/nv,p=push(sdf,path(T(t)),off),n=grad(sdf,...p,.01),d=V.norm(V.sub(path(T(t+.004)),path(T(t-.004))));rows.push([p,V.norm(V.cross(n,d)),n]);}
  return bag.grid(nu*2,nv,(u,v)=>{const k=u*2,top=k<=1,s=top?k:2-k,[p,w]=rows[Math.round(v*nv)],W=typeof wid==='function'?wid(v):wid,e=Math.min(1,Math.min(s,1-s)*nu*.8),q=push(sdf,V.add(p,V.mul(w,(s-.5)*W)),off),n=grad(sdf,...q,.01);return V.add(q,V.mul(n,(top?th*(.45+.55*e):0)+(wave?wave(s,v):0)));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:!loop});}
export const ringAt=(c,axis,r)=>{const a=V.norm(axis),x=V.norm(Math.abs(a[2])>.9?V.cross([0,1,0],a):V.cross(a,[0,0,1])),y=V.cross(a,x);return t=>V.add(c,V.add(V.mul(x,Math.cos(t*2*Math.PI)*r),V.mul(y,Math.sin(t*2*Math.PI)*r)));};
```

```js file=load.js
// load.js: parts -> Baku objects with materials, turntable, camera, light, detail. params: {parts, samples}
import {Vector} from 'mathutils';
const info=JSON.parse(fs.read(params.parts+'/parts.json')),{lo,hi}=info,H=Math.max(hi[2]-lo[2],(hi[0]-lo[0])*.8,(hi[1]-lo[1])*.8),U=H/1.45,mid=[(lo[0]+hi[0])/2,(lo[1]+hi[1])/2,(lo[2]+hi[2])/2];
for(const o of [...D.objects])D.objects.remove(o,{do_unlink:true});for(const k of ['meshes','lights','cameras','materials'])for(const m of [...D[k]])D[k].remove(m);
// r roughness, sss skin glow, coat varnish, sheen cloth softness, metal, glow light; mix [amount, spots per model], bump [strength, depth mm, grain scale]
const MAT={Hide:{r:.5,sss:.07,coat:.06,mix:[.42,46],bump:[.42,1.1,150],pores:true},Hair:{r:.42,strands:true},Skin:{r:.56,sss:.35,sheen:.1,mix:[.22,70],bump:[.16,.7,420]},Fur:{r:.66,sss:.08,sheen:.3,strands:true},Eye:{r:.06,coat:1},Cloth:{r:.88,sheen:.18,mix:[.36,24],weave:true},Leather:{r:.5,coat:.12,mix:[.6,40],bump:[.4,1.2,170]},Shell:{r:.3,sss:.15,coat:.35,bump:[.12,.8,60]},Wood:{r:.55,coat:.15,mix:[.5,36],bump:[.2,.8,120]},
  Metal:{r:.34,metal:1,mix:[.4,30],bump:[.16,.8,90],vary:.3},Iron:{r:.46,metal:.85,mix:[.6,34],bump:[.3,1.1,70],vary:.3},Stone:{r:.88,mix:[.5,18],bump:[.6,3,70]},Clay:{r:.8,mix:[.3,26],bump:[.35,1.2,150]},Leaf:{r:.6,sss:.2,sheen:.1,mix:[.35,40],bump:[.25,.8,130]},Gem:{r:.05,coat:1,trans:.6},Glow:{r:.6,glow:params.glow||1.6},Paint:{r:.45,coat:.2,mix:[.12,20]}};
const mats={},node=(t,k,x)=>{const n=t.nodes.new(k);for(const[a,b]of Object.entries(x||{}))n[a]=b;return n;};
const math=(t,op,a,b)=>{const n=node(t,'ShaderNodeMath',{operation:op});[a,b].forEach((v,i)=>{if(v===undefined)return;if(typeof v==='number')n.inputs[i].default_value=v;else t.links.new(v,n.inputs[i]);});return n.outputs[0];};
for(const k of new Set(info.parts.map(p=>p.mat))){const v=MAT[k];if(!v)throw new Error('no material '+k+', use one of '+Object.keys(MAT));const m=D.materials.new(k);m.use_nodes=true;const t=m.node_tree,b=[...t.nodes].find(n=>n.bl_idname==='ShaderNodeBsdfPrincipled'),a=node(t,'ShaderNodeVertexColor',{layer_name:'Color'}),set=(n,x)=>{if(x!==undefined)b.inputs[n].default_value=x;};
  t.links.new(a.outputs['Color'],b.inputs['Base Color']);set('Roughness',v.r);set('Subsurface Weight',v.sss||0);set('Subsurface Scale',.014*U);set('Coat Weight',v.coat||0);set('Coat Roughness',.08);set('Sheen Weight',v.sheen||0);set('Sheen Roughness',.4);set('Metallic',v.metal||0);set('Transmission Weight',v.trans||0);
  if(v.glow){t.links.new(a.outputs['Color'],b.inputs['Emission Color']);set('Emission Strength',v.glow);}
  const co=node(t,'ShaderNodeTexCoord').outputs['Object'],nz=(s,d=3)=>{const n=node(t,'ShaderNodeTexNoise');n.inputs['Scale'].default_value=s/U;n.inputs['Detail'].default_value=d;t.links.new(co,n.inputs['Vector']);return n.outputs[0];};
  let hgt=null,mul=null,st=.3,di=.7;
  if(v.strands){const ph=math(t,'ADD',math(t,'MULTIPLY',a.outputs['Alpha'],95),math(t,'MULTIPLY',nz(60,2),3.5));hgt=math(t,'ADD',math(t,'MULTIPLY',math(t,'SINE',ph),.6),math(t,'MULTIPLY',math(t,'SINE',math(t,'MULTIPLY',ph,2.37)),.4));st=.55;mul=math(t,'ADD',math(t,'MULTIPLY',hgt,.16),math(t,'ADD',math(t,'MULTIPLY',nz(14,2),.35),.83));}
  if(v.weave){const x=node(t,'ShaderNodeSeparateXYZ');t.links.new(co,x.inputs[0]);const f=2100/Math.sqrt(U);hgt=math(t,'ADD',math(t,'MULTIPLY',math(t,'MULTIPLY',math(t,'SINE',math(t,'MULTIPLY',math(t,'ADD',x.outputs[0],x.outputs[1]),f)),math(t,'SINE',math(t,'MULTIPLY',x.outputs[2],f))),.3),math(t,'MULTIPLY',nz(45,4),1.1));di=1.1;}
  if(v.bump){hgt=nz(v.bump[2],4);if(v.pores){const w=node(t,'ShaderNodeTexVoronoi');w.inputs['Scale'].default_value=230/U;t.links.new(co,w.inputs['Vector']);hgt=math(t,'ADD',math(t,'MULTIPLY',hgt,1.1),math(t,'MULTIPLY',w.outputs[0],.7));}st=v.bump[0];di=v.bump[1];}
  if(hgt){const n=node(t,'ShaderNodeBump');t.links.new(hgt,n.inputs['Height']);n.inputs['Strength'].default_value=st;n.inputs['Distance'].default_value=di*.001*U;t.links.new(n.outputs[0],b.inputs['Normal']);}
  if(v.mix)mul=math(t,'ADD',math(t,'MULTIPLY',nz(v.mix[1],4),v.mix[0]),1-v.mix[0]/2);
  if(v.vary)t.links.new(math(t,'ADD',math(t,'MULTIPLY',nz(22,4),v.vary),v.r-v.vary/2),b.inputs['Roughness']);
  if(mul){const s=node(t,'ShaderNodeVectorMath',{operation:'SCALE'});t.links.new(a.outputs['Color'],s.inputs[0]);t.links.new(mul,s.inputs['Scale']);t.links.new(s.outputs[0],b.inputs['Base Color']);}
  mats[k]=m;}
const rd=(p,T)=>{const b=fs.read_bytes(p);return new T(b.buffer.slice(b.byteOffset,b.byteOffset+b.byteLength));},link=o=>{C.scene.collection.objects.link(o);return o;};
const stand=link(D.objects.new('Stand',null));
for(const p of info.parts){const me=D.meshes.new(p.name),ob=link(D.objects.new(p.name,me));me.materials.append(mats[p.mat]);const f=`${params.parts}/${p.name}`;await bulk.mesh_upload({object:p.name,positions:rd(f+'.p',Float32Array),face_vertices:rd(f+'.f',Int32Array),face_sizes:rd(f+'.s',Int32Array),colors:rd(f+'.c',Float32Array),color_domain:'POINT',smooth:true});ob.parent=stand;}
const strokes={};for(const[object,list]of Object.entries(info.strokes))for(let i=0;i<list.length;i+=128){const r=await ba.mesh.sculpt_strokes({object,space:'object',strokes:list.slice(i,i+128)});strokes[object]=(strokes[object]||0)+r.strokes_applied;}
// the model turns, light and camera stay: frames 1-4 = front, three-quarter, side, back; 11+ = close-ups; 101-160 = full turn
const turn=(a,f)=>{stand.rotation_euler=[0,0,a*Math.PI/180];stand.keyframe_insert('rotation_euler',{frame:f});};[0,32,90,196].forEach((a,i)=>turn(a,i+1));info.closeups.forEach((c,i)=>turn(c.turn||0,11+i));for(let i=0;i<=60;i++)turn(i*6,101+i);
const at=(ob,p,t)=>{ob.location=p;ob.rotation_euler=new Vector([t[0]-p[0],t[1]-p[1],t[2]-p[2]]).to_track_quat('-Z','Y').to_euler();},w=(x,y,z)=>[x*U,y*U,lo[2]+z*U];
const lamp=(n,e,c,s,p,t,gloss=true)=>{const L=D.lights.new(n,'AREA');L.energy=e*U*U;L.color=c;L.shape='DISK';L.size=s*U;const o=link(D.objects.new(n,L));at(o,w(...p),w(...t));o.visible_glossy=gloss;};
lamp('Key',92,[1,.9,.78],1.9,[-1.7,-2.9,2.6],[0,0,.85]);lamp('Fill',30,[.72,.84,1],2.6,[2.8,-2.2,1.4],[0,0,.8],false);lamp('RimA',120,[1,.78,.5],.9,[1.7,2.3,2.3],[0,0,1]);lamp('RimB',70,[.7,.85,1],.9,[-2,2,1.7],[0,0,.9]);lamp('Spark',7,[1,.97,.92],.4,[-.75,-3.2,2.1],[0,0,1.2]);
let wd=C.scene.world;if(!wd){wd=D.worlds.new('World');C.scene.world=wd;}wd.use_nodes=true;const bg=[...wd.node_tree.nodes].find(n=>n.bl_idname==='ShaderNodeBackground');bg.inputs['Color'].default_value=[.62,.56,.47,1];{ // polished metal is only as bright as what it mirrors: mirror rays see a much brighter room than the one that lights the model
 const t=wd.node_tree,lp=node(t,'ShaderNodeLightPath');t.links.new(math(t,'ADD',math(t,'MULTIPLY',lp.outputs['Is Glossy Ray'],params.mirror??.75),.24),bg.inputs['Strength']);}
{const pr=[[-9,0],[1.6,0]];for(let i=1;i<=24;i++){const a=i/24*Math.PI/2;pr.push([1.6+2.4*Math.sin(a),2.4-2.4*Math.cos(a)]);}pr.push([4,12]);const p=[],q=[],s=[];pr.forEach(([y,z])=>p.push(...w(-14,y,z),...w(14,y,z)));for(let i=0;i<pr.length-1;i++){q.push(2*i,2*i+1,2*i+3,2*i+2);s.push(4);}
 const fl=link(D.objects.new('Backdrop',D.meshes.new('Backdrop')));await bulk.mesh_upload({object:'Backdrop',positions:new Float32Array(p),face_vertices:new Int32Array(q),face_sizes:new Int32Array(s),smooth:true});const m=D.materials.new('Backdrop');m.use_nodes=true;const b=[...m.node_tree.nodes].find(n=>n.bl_idname==='ShaderNodeBsdfPrincipled');b.inputs['Base Color'].default_value=[...info.backdrop,1];b.inputs['Roughness'].default_value=.9;fl.data.materials.append(m);}
const cd=D.cameras.new('Cam'),cam=link(D.objects.new('Cam',cd));cd.lens=100;cd.sensor_fit='VERTICAL';cd.sensor_height=36;C.scene.camera=cam;{const R2=2*Math.max(-lo[0],hi[0],-lo[1],hi[1]),V2=Math.max(hi[2]-lo[2],R2/1.15);at(cam,[0,-V2*3.35,mid[2]+V2*.14],[0,0,mid[2]]);}
for(const[i,m]of(info.match||[]).entries()){const[x,y,mw,mh]=m.crop,d=D.cameras.new('Match'+i),o=link(D.objects.new('Match'+i,d));d.type='ORTHO';d.ortho_scale=Math.max(mw,mh)*m.k;const cx=(x+mw/2-m.cx)*m.k,cz=(m.ground-y-mh/2)*m.k;at(o,[cx,-H*4,cz],[cx,0,cz]);turn(m.turn||0,51+i);}
const s=C.scene;s.render.engine='CYCLES';s.cycles.samples=params.samples||24;s.cycles.use_denoising=true;s.cycles.use_adaptive_sampling=true;s.cycles.max_bounces=6;s.render.use_persistent_data=true;s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';
const sh=s.display.shading;sh.light='STUDIO';sh.color_type='VERTEX';sh.show_cavity=true;sh.cavity_type='BOTH';C.view_layer.update();
return {parts:info.parts.length,strokes};
```

```js file=shoot.js
// shoot.js: pictures. params: {parts, out (absolute folder), final (bool), tag}
// SHOTS=face,sides,match limits what is photographed
const want=n=>!params.shots||params.shots.split(',').includes(n);const info=JSON.parse(fs.read(params.parts+'/parts.json')),preset=params.final?'scene':'workbench',T=params.tag||'look';
const R2=2*Math.max(-info.lo[0],info.hi[0],-info.lo[1],info.hi[1]),AR=Math.min(1.15,Math.max(.62,R2/(info.hi[2]-info.lo[2]))),BIG=params.final&&!params.quick;if(want('sides'))await ba.render.contact_sheet({path:`${params.out}/${T}_sides.png`,frames:[1,2,3,4],labels:['front','three quarter','side','back'],cols:4,tile_width:Math.round((BIG?1000:560)*AR),tile_height:BIG?1000:560,preset});
const shots=[];for(const[i,c]of info.closeups.entries()){if(!want(c.label))continue;const a=(c.turn||0)*Math.PI/180,[x,y,z]=c.at,t=[x*Math.cos(a)-y*Math.sin(a),x*Math.sin(a)+y*Math.cos(a),z],d=c.size*3.2;const path=`${params.out}/${T}_${c.label.replace(/ /g,'_')}.png`;
  await ba.render.frame({path,frame:11+i,view:{location:[t[0],t[1]-d,t[2]+d*(c.high??.12)],target:t,lens:85},width:BIG?1000:560,height:BIG?1000:560,preset});shots.push(path);}
if(shots.length)await ba.render.contact_sheet({path:`${params.out}/${T}_close.png`,images:shots,labels:info.closeups.map(c=>c.label).filter(want),cols:Math.min(3,shots.length),tile_width:640,tile_height:640});
for(const[i,m]of(info.match||[]).entries()){if(!want('match'))continue;const z=760/m.crop[3];await ba.render.frame({path:`${params.out}/${T}_match${i}_raw.png`,frame:51+i,camera:'Match'+i,width:Math.round(m.crop[2]*z/2)*2,height:760,preset});}
return shots.length;
```

```bash file=make.sh
#!/bin/bash
# make.sh <model.mjs> <session name> <draft|light|final> [out folder]: shape, load, sculpt, light, photograph
# draft: seconds, no light. light: real light at small size, for judging materials. final: full size, saves the .blend
# SHOTS="face,match,sides" ./make.sh ... photographs just those
# ONLY=Head,Crown ./make.sh ... rebuilds just those parts and keeps the rest from the last run of the same mode
set -e; export PATH="$HOME/.local/bin:$PATH"; H="$(cd "$(dirname "$0")" && pwd)"; M=$1; N=$2; MODE=${3:-draft}; O=${4:-$H/out_$N}; mkdir -p "$O"; O="$(cd "$O" && pwd)"
if [ $MODE = final ]; then Q=1; F=true; S=40; elif [ $MODE = light ]; then Q=1.3; F=true; S=20; else Q=1.5; F=false; S=16; fi
PD=parts_$MODE; J=${JOBS:-5}; for i in $(seq 0 $((J-1))); do SHARD=$i/$J node "$M" "$O/$PD" $Q & P="$P $!"; done; for p in $P; do wait $p || exit 1; done; MERGE=1 node "$M" "$O/$PD" $Q; rm -f "${O:?}/${MODE:?}"_*.png
R(){ ba --session "$N" script.run --root "$O" --path "$H/$1" --params "$2" --timeout_ms 170000 --max_heap_mb 4000 > "$O/$1.log" 2>&1 || { head -c 1200 "$O/$1.log"; echo; exit 1; }; }
R load.js "{\"parts\":\"$PD\",\"samples\":$S}"; R shoot.js "{\"parts\":\"$PD\",\"out\":\"$O\",\"final\":$F,\"quick\":$([ $MODE = light ] && echo true || echo false),\"shots\":\"$SHOTS\",\"tag\":\"$MODE\"}"
# side by side with the reference: reference | model | the two laid over each other
node -e 'const m=JSON.parse(require("fs").readFileSync(process.argv[1])).match||[];m.forEach((x,i)=>console.log([i,x.image,x.crop[2]+":"+x.crop[3]+":"+x.crop[0]+":"+x.crop[1]].join(" ")))' "$O/$PD/parts.json" | while read I IMG CR; do W="$O/${MODE}_match${I}"; [ -f "${W}_raw.png" ] || continue; [ -f "$H/$IMG" ] || { echo "no sheet at $H/$IMG, so no overlay"; continue; }; ffmpeg -nostdin -y -v error -i "$H/$IMG" -i "${W}_raw.png" -filter_complex "[0]crop=$CR,scale=-2:760,format=rgb24[a];[1]format=rgb24[b];[a][b]scale2ref[a2][b2];[a2]split[a3][a4];[b2]split[b3][b4];[a4][b4]blend=all_expr='(A+B)/2'[c];[a3][b3][c]hstack=3" "$W.png"; done
if [ $MODE = final ]; then ba --session "$N" session.save --path "$O/$N.blend" --compress true | head -c 160; echo; fi
ls "$O"/$MODE*.png
```

```bash file=turntable.sh
#!/bin/bash
# turntable.sh <session name> <out folder>: 10 second video of the model that make.sh loaded (about 2 minutes, run it in the background)
export PATH="$HOME/.local/bin:$PATH"; N=$1; O="$(cd "$2" && pwd)"; mkdir -p "$O/tt"; rm -f "${O:?}/tt"/f_*.png
W=$(node -e 'const p=JSON.parse(require("fs").readFileSync(process.argv[1])),r=2*Math.max(-p.lo[0],p.hi[0],-p.lo[1],p.hi[1]);console.log(2*Math.round(480*Math.min(1.15,Math.max(.62,r/(p.hi[2]-p.lo[2])))))' "$O/parts_final/parts.json")
for i in $(seq 101 160); do ba --session "$N" render.frame --path "$O/tt/f_$i.png" --frame $i --width $W --height 960 --samples 14 --attach none >/dev/null || { echo "frame $i failed"; exit 1; }; done
ffmpeg -y -v error -stream_loop 1 -framerate 12 -start_number 101 -i "$O/tt/f_%d.png" -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart "$O/turntable.mp4" && ls -la "$O/turntable.mp4"
```

```bash file=compare.sh
#!/bin/bash
# compare.sh <picture> <crop x,y,w,h from the match entry> <..._match0_raw.png> <x,y,w,h to look at> <out.png>
# the same window of the drawing and of the model, side by side, four times enlarged, with the same grid (one square = 25 picture pixels)
IFS=, read -r CX CY CW CH <<< "$2"; IFS=, read -r X Y W H <<< "$4"; G="scale=$((W*4)):$((H*4)),drawgrid=w=100:h=100:t=1:c=white@0.3"
ffmpeg -y -v error -i "$1" -i "$3" -filter_complex "[0]crop=$W:$H:$X:$Y,$G[a];[1]scale=$CW:$CH,crop=$W:$H:$((X-CX)):$((Y-CY)),$G[b];[a][b]hstack" "$5" && echo "$5"
```

```python file=watch.py
# watch.py: makes the watcher compare every window of sheet and model, and refuses an empty or lazy answer. Needs Python with Pillow.
# python3 watch.py make out_NAME final watch_1        cuts every match view into windows: sheet left, model right. After web.sh write: make web_NAME light watch_1. Each half (sheet, model) needs 8 words or more of its own, no sentence twice. Writes watch_1/*.png and the form watch_1/watch.md
# python3 watch.py make out_NAME final watch_1 --words    no sheet (path 1): the close-up pictures instead, to compare with the user's words
# python3 watch.py check watch_1 [--model out_NAME/parts_final/parts.json]        ends with code 0 only when every window is judged and none is OPEN
import sys,os,re,json,glob
A=sys.argv[1:];HEAD='| # | picture | the sheet or the words show | the model shows | difference, with size and cause | verdict |\n|---|---|---|---|---|---|\n'
if len(A)<2 or A[0] not in('make','check'):sys.exit(open(__file__).read().split('import sys')[0])
if A[0]=='make':
    from PIL import Image,ImageStat
    O,mode,out=A[1:4];os.makedirs(out,exist_ok=True);md=os.path.join(out,'watch.md');rows=[]
    if os.path.exists(md):sys.exit(md+' exists: a new look gets a new folder, so that the old answers stay')
    J=json.load(open(f'{O}/parts_{mode}/parts.json'))
    if '--words' in A:
        rows=[os.path.relpath(p,out) for p in sorted(glob.glob(f'{O}/{mode}_*.png')) if not re.search('_(close|match).*png',p)]
    else:
        if not J.get('match'):sys.exit('no match entry in the model: use --words, or add one')
        for i,m in enumerate(J['match']):
            src=os.path.join(O,'..',m['image'])
            x,y,w,h=map(int,m['crop']);a=Image.open(src).convert('RGB').crop((x,y,x+w,y+h));b=Image.open(f'{O}/{mode}_match{i}_raw.png').convert('RGB').resize((w,h),3)
            nx=max(1,round(w/100)) if w<=400 else 4;ny=max(1,min(5,round(nx*h/w)));W,H=w/nx,h/ny;px,py=W*.15,H*.15      # windows overlap, so nothing falls between two
            for r in range(ny):
                for c in range(nx):
                    q=tuple(int(v) for v in(max(0,c*W-px),max(0,r*H-py),min(w,(c+1)*W+px),min(h,(r+1)*H+py)))
                    s=a.crop(q)
                    if max(ImageStat.Stat(s).stddev)<9:continue                                # empty paper
                    z=560/max(s.size);n=(round(s.width*z),round(s.height*z));p=Image.new('RGB',(n[0]*2+12,n[1]),(255,0,255));p.paste(s.resize(n,3),(0,0));p.paste(b.crop(q).resize(n,3),(n[0]+12,0))
                    f=f'view{i}_row{r+1}_col{c+1}.png';p.save(os.path.join(out,f));rows.append(f)
    open(md,'w').write('# What the watcher saw\n\nVerdict: SAME, OPEN (to be fixed) or ASK (only the user can decide). Answer the seven questions of "The watcher\'s look" for every line.\n\n'+HEAD+''.join(f'| {i+1} | {f} | | | | |\n' for i,f in enumerate(rows)));print(len(rows),'windows. Open each picture, then fill',md);sys.exit()
d=A[1];built=os.path.getmtime(A[A.index('--model')+1]) if '--model' in A else 0;bad=[];n=0;seen={};W=lambda s:re.findall(r'[a-z0-9.]+',s.lower());V={'SAME':0,'OPEN':0,'ASK':0}
for l in open(os.path.join(d,'watch.md'),encoding='utf8'):
    if not re.match(r'\|\s*\d+\s*\|',l):continue
    c=[x.strip() for x in l.strip().strip('|').split('|')];n+=1
    if len(c)!=6:bad.append(f'{c[0]}: {len(c)} columns instead of 6');continue
    k,pic,sheet,model,diff,v=c;p=os.path.join(d,pic);v=v.upper()
    if not os.path.isfile(p):bad.append(f'{k}: no picture {pic}')
    elif built and os.path.getmtime(p)<built:bad.append(f'{k}: the picture is older than the model: make a new folder and look again')
    if v not in V:bad.append(f'{k} {pic}: not judged');continue
    V[v]+=1
    if len(W(sheet))<8 or len(W(model))<8:bad.append(f'{k} {pic}: describe both halves, eight words or more each')
    elif W(sheet)==W(model):bad.append(f'{k} {pic}: both halves have the same words: describe what each one really shows')
    if ' '.join(W(model)) in seen and W(model):bad.append(f'{k} {pic}: copied from line '+seen[' '.join(W(model))])
    seen[' '.join(W(model))]=k
    if v=='OPEN':bad.append(f'{k} {pic}: OPEN: {diff or "say what differs"}')
    if v=='ASK' and len(W(diff))<5:bad.append(f'{k} {pic}: ASK needs a reason')
for b in bad:print(b)
print(f'\n{n} windows: {V["SAME"]} same, {V["OPEN"]} open, {V["ASK"]} for the user, {len(bad)} still to do')
if n and not bad:print('THE WATCHER FOUND NOTHING MORE')
sys.exit(0 if n and not bad else 1)
```

```python file=colours.py
# colours.py: colour of the sheet and of the model at the same places, as numbers.
# python3 colours.py sheet.png CROP out_NAME/light_match0_raw.png hat:300,150 cheek:272,238:2 ...    CROP = x,y,w,h of the match entry; name:x,y[:radius] in sheet pixels
import sys,statistics as st
from PIL import Image
S=Image.open(sys.argv[1]).convert('RGB');x0,y0,w,h=map(int,sys.argv[2].split(','));T=Image.open(sys.argv[3]).convert('RGB').resize((w,h),3)
def med(I,x,y,q):
    p=[I.getpixel((a,b)) for a in range(max(0,x-q),min(I.width,x+q+1)) for b in range(max(0,y-q),min(I.height,y+q+1))]
    if not p:sys.exit(f'{x},{y} lies outside the picture')
    return [int(st.median(c)) for c in zip(*p)]
L=[]
for a in sys.argv[4:]:
    n,xy,*q=a.split(':');x,y=map(int,xy.split(','));q=int(q[0]) if q else 3;s,m=med(S,x,y,q),med(T,x-x0,y-y0,q);L.append((n,s,m,[(u+3)/(v+3) for u,v in zip(s,m)]))
mid=[st.median(l[3][i] for l in L) for i in range(3)]   # what the light does to everything
print('light of the whole picture, sheet / model:',*['%.2f'%v for v in mid])
for n,s,m,q in L:
    d=[a/b for a,b in zip(q,mid)];far=max(abs(v-1) for v in d)
    print('%-12s sheet #%02x%02x%02x  model #%02x%02x%02x  '%(n,*s,*m)+('ok' if far<.15 else 'CHANGE: multiply its red, green, blue by '+' '.join('%.2f'%v for v in d)))
```

```python file=under.py
# under.py: three pictures from below, without the floor. Blender -b out_NAME/NAME.blend --python under.py -- /full/path/out_folder
import bpy,sys
from mathutils import Vector
out=sys.argv[-1];o=bpy.data.objects.get('Backdrop')
if o:bpy.data.objects.remove(o)
P=[x.matrix_world@Vector(c) for x in bpy.data.objects if x.type=='MESH' for c in x.bound_box];lo=[min(p[i] for p in P) for i in range(3)];hi=[max(p[i] for p in P) for i in range(3)];H=max(hi[i]-lo[i] for i in range(3))
s=bpy.context.scene;s.render.engine='BLENDER_WORKBENCH';s.display.shading.light='STUDIO';s.display.shading.color_type='VERTEX';s.display.shading.show_cavity=True
s.render.resolution_x=s.render.resolution_y=900;u=bpy.data.objects.new('u',bpy.data.cameras.new('u'));s.collection.objects.link(u);s.camera=u;u.data.lens=62
for n,z,d in[('soles',0,(.15,-.5,-1)),('middle',.35,(.25,-.75,-1)),('top',.85,(0,-1,-.9))]:
    at=Vector(((lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]+z*(hi[2]-lo[2])));v=Vector(d).normalized();u.location=at+v*H*1.25;u.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler();s.render.filepath=f'{out}/under_{n}.png';bpy.ops.render.render(write_still=True)
```

```python file=check_all.py
# check_all.py: checks EVERY piece of a model, down to one rivet. Any subject, any style. Needs Python with numpy, not Blender.
# python3 check_all.py model.glb [--max TRIANGLES] [--person] [--flies name,name]     --person: upright human shape   --flies: materials that may hang free   --free: it does not stand on the ground
# It prints numbers for faults a computer can see, then the LOOK list: every kind of piece with a camera for its close-up. The look decides, not the numbers.
import sys,json,struct,numpy as np
A=sys.argv[1:];opt=lambda k,d:A[A.index(k)+1] if k in A else d
D=open(A[0],'rb').read();MAXT=int(opt('--max',0));FLY=[x for x in opt('--flies','').lower().split(',') if x]
n=struct.unpack('<I',D[12:16])[0];J=json.loads(D[20:20+n]);B=D[28+n:]
def acc(i):
    a=J['accessors'][i];v=J['bufferViews'][a['bufferView']];t={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']];k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
    o=v.get('byteOffset',0)+a.get('byteOffset',0);w=np.dtype(t).itemsize*k;st=v.get('byteStride') or w;r=np.frombuffer(B,'u1',st*(a['count']-1)+w,o)
    return (np.frombuffer(r.tobytes(),t) if st==w else np.lib.stride_tricks.as_strided(r,(a['count'],w),(st,1)).copy().view(t)).reshape(a['count'],k)
def local(o):
    if 'matrix' in o:return np.array(o['matrix'],float).reshape(4,4).T
    x,y,z,w=o.get('rotation',(0,0,0,1));m=np.eye(4);m[:3,:3]=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])*np.array(o.get('scale',(1,1,1)));m[:3,3]=o.get('translation',(0,0,0));return m
P=[];T=[];MT=[];names=[];plain=set();two=set();off=0
def walk(i,m):
    global off
    o=J['nodes'][i];m=m@local(o)
    if 'mesh' in o:
        q=np.eye(4) if 'skin' in o else m
        for p in J['meshes'][o['mesh']]['primitives']:
            if p.get('mode',4)!=4:continue
            v=acc(p['attributes']['POSITION']).astype(float);P.append(v@q[:3,:3].T+q[:3,3]);ix=acc(p['indices']).astype(np.int64).ravel() if 'indices' in p else np.arange(len(v));T.append(ix[:len(ix)//3*3].reshape(-1,3)+off);off+=len(v)
            mm=J.get('materials',[{}])[p['material']] if 'material' in p else {};nm=o.get('name','part')+'/'+mm.get('name','no material');pb=mm.get('pbrMetallicRoughness',{})
            if nm not in names:names.append(nm)
            if mm.get('doubleSided'):two.add(nm)
            MT.append(np.full(len(T[-1]),names.index(nm)))
            if not('COLOR_0' in p['attributes'] or 'baseColorTexture' in pb or 'baseColorFactor' in pb or any(mm.get('emissiveFactor',[0]))):plain.add(nm)
    for c in o.get('children',[]):walk(c,m)
for r in J['scenes'][J.get('scene',0)]['nodes']:walk(r,np.eye(4))
P=np.concatenate(P);T=np.concatenate(T);MT=np.concatenate(MT);bad=[]
def say(ok,name,text,cure=''):
    print(('ok     ' if ok else 'FAULT  ')+name+': '+text+('' if ok else '\n       cure: '+cure))
    if not ok:bad.append(name)
lo=P.min(0);hi=P.max(0);S=(hi-lo).max()
_,W=np.unique(np.round((P-lo)/S*2e5).astype(np.int64),axis=0,return_inverse=True);W=W.ravel();N=W.max()+1;Q=np.zeros((N,3));Q[W]=P;F=W[T]
g=(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2]);dead=int((~g).sum());F=F[g];M=MT[g]
L=np.arange(N) # pieces: every point takes the smallest number it can reach
while True:
    a=L[F].min(1);K=L.copy()
    for k in range(3):np.minimum.at(K,L[F[:,k]],a)
    while not np.array_equal(K,K[K]):K=K[K]
    if np.array_equal(K,L):break
    L=K
_,I=np.unique(L[F[:,0]],return_inverse=True);I=I.ravel();n=I.max()+1;tri=Q[F]
E=np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]),1);ek,ei,ec=np.unique(E[:,0]*N+E[:,1],return_index=True,return_counts=True);EI=np.tile(I,3)
nopen=np.bincount(EI[ei[ec==1]],minlength=n);cnt=np.bincount(I,minlength=n);l=np.full((n,3),1e9);h=-l;
for k in range(3):np.minimum.at(l,I,tri[:,k]);np.maximum.at(h,I,tri[:,k])
mid=(l+h)/2;dim=h-l;vol=np.bincount(I,(np.einsum('ij,ij->i',tri[:,0]-mid[I],np.cross(tri[:,1]-mid[I],tri[:,2]-mid[I])))/6,minlength=n);mat=np.zeros(n,int);mat[I]=M
nm=lambda i:names[mat[i]];at=lambda i:'(%.3f, %.3f, %.3f)'%(mid[i][0],-mid[i][2],mid[i][1]) # shown in Blender axes
some=lambda ix:'; '.join('%s at %s, %.1f mm'%(nm(i),at(i),dim[i].max()*1000) for i in ix[:4])+(' ...' if len(ix)>4 else '')
print('%d triangles, %d separate pieces, %.3f x %.3f x %.3f m, skeleton %s, %d movements'%(len(T),n,*(hi-lo),'yes' if J.get('skins') else 'no',len(J.get('animations',[]))))
if MAXT:say(len(T)<=MAXT,'TRIANGLES','%d of %d'%(len(T),MAXT),'save on hidden faces, undersides and round things seen small; never on the face or the joints')
'--free' in A or say(abs(lo[1])<.02*S,'GROUND','lowest point at %.3f, y up'%lo[1],'a .glb is Y up, front towards +Z, standing on 0. Export with export_yup, or write every point (x,y,z) as (x,z,-y)')
say(dead<=len(T)*.002,'DEAD TRIANGLES','%d without area'%dead,'merge points that lie on each other')
inv=[i for i in range(n) if not nopen[i] and vol[i]<-1e-4*max(dim[i].prod(),1e-15)];say(not inv,'INSIDE OUT','%d pieces %s'%(len(inv),some(inv)),'recalculate the normals outward, or swap two corners of each triangle')
key=np.round(np.concatenate([mid/S*2e4,dim/S*2e4,cnt[:,None]],1)).astype(np.int64);_,di,dc=np.unique(key,axis=0,return_index=True,return_counts=True);dup=[i for i,c in zip(di,dc) if c>1];say(not dup,'TWICE','%d pieces lie in the same place %s'%(len(dup),some(dup)),'delete the copy; two equal faces flicker')
say(not plain,'NO COLOUR',', '.join(sorted(plain)) or 'every part has a colour','give it a material colour, point colours or a painted sheet')
# floating: points on every triangle, in small cells; a piece must share or neighbour a cell with another piece
c=S/250;ar=np.linalg.norm(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]),axis=1)/2;k=np.clip(np.ceil(ar/(c*c)*3),1,4000).astype(int);R=np.repeat(np.arange(len(F)),k);rs=np.random.RandomState(1);u=rs.rand(len(R));v=np.sqrt(rs.rand(len(R)));pt=tri[R,0]*(1-v)[:,None]+tri[R,1]*(v*(1-u))[:,None]+tri[R,2]*(u*v)[:,None]
pt=np.concatenate([pt,tri.reshape(-1,3)]);pi=np.concatenate([I[R],np.repeat(I,3)]);ce=((pt-lo)/c).astype(np.int64)+2;X=300;code=lambda q:(q[:,0]*X+q[:,1])*X+q[:,2]
# which side of each piece can be seen from outside, from 26 directions
fr=np.zeros(n);be=np.zeros(n);nr=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]);sm=pt[:len(R)];sc=S/150
for d in [np.array(q,float) for q in np.ndindex(3,3,3) if q!=(1,1,1)]:
    d=(d-1)/np.linalg.norm(d-1);u=np.cross(d,[1,0,0] if abs(d[1])>.9 else [0,1,0]);u/=np.linalg.norm(u);v=np.cross(d,u);X2=((sm@u)/sc).round().astype(np.int64);Y2=((sm@v)/sc).round().astype(np.int64);co=(X2-X2.min())*4096+Y2-Y2.min();dp=sm@d;order=np.lexsort((-dp,co));_,first=np.unique(co[order],return_index=True);w=R[order[first]];s=nr[w]@d;fr+=np.bincount(I[w],s>0,n);be+=np.bincount(I[w],s<=0,n)
wrong=[i for i in np.argsort(-be) if be[i]>12 and be[i]>1.5*fr[i] and nm(i) not in two and (nopen[i] or vol[i]<=0) and i not in inv];say(not wrong,'BACK TO FRONT','%d pieces show only their back %s'%(len(wrong),some(wrong)),'a game engine shows a hole there. Swap two corners of each triangle, or export with web.mjs, which turns them')
u=np.unique(np.stack([code(ce),pi],1),axis=0);U=u[:,0];V=u[:,1];par=np.arange(n)
def root(a):
    while par[a]!=a:par[a]=par[par[a]];a=par[a]
    return a
first=np.unique(U,return_index=True);rep=dict(zip(first[0].tolist(),V[first[1]].tolist()))
same=np.searchsorted(first[0],U);A1=np.stack([V,V[first[1]][same]],1);pairs=[A1[A1[:,0]!=A1[:,1]]]
cu=first[0];cv=V[first[1]]
for dx in(-1,0,1):
    for dy in(-1,0,1):
        for dz in(-1,0,1):
            s=(dx*X+dy)*X+dz
            if s<=0:continue
            j=np.searchsorted(cu,cu+s);j[j==len(cu)]=0;m=cu[j]==cu+s;pairs.append(np.stack([cv[m],cv[j[m]]],1))
pairs=np.unique(np.concatenate(pairs),axis=0)
for a,b in pairs:
    a,b=root(a),root(b)
    if a!=b:par[a]=b
grp=np.array([root(i) for i in range(n)]);gc=np.bincount(grp,cnt,minlength=n);main=gc.argmax();fl=[i for i in range(n) if grp[i]!=main and not any(x in nm(i).lower() for x in FLY)]
say(not fl,'FLOATING','%d pieces touch nothing (gap over %.1f mm) %s'%(len(fl),c*1000,some(fl)),'push the root into its neighbour, or name the material in --flies if it really hangs free')
hol=[i for i in range(n) if 0<nopen[i]<=max(12,.02*cnt[i]*1.5) and cnt[i]>60 and nopen[i]>=3];print('note   OPEN EDGES: %d pieces with a small hole %s. Close it, or cover it, or check it is a hem'%(len(hol),some(hol)))
if '--person' in A:
    q0=lo[1];Hh=P[:,1].max()-lo[1]
    if abs(lo[1])>=.02*S and hi[2]-lo[2]>hi[1]-lo[1]:l,h,vv=np.stack([l[:,0],l[:,2],-h[:,1]],1),np.stack([h[:,0],h[:,2],-l[:,1]],1),0;q0=lo[2];Hh=hi[2]-lo[2]
    if abs(lo[1])>=.02*S and abs(hi[1])<.02*S and hi[1]-lo[1]>hi[2]-lo[2]:l,h=np.stack([l[:,0],-h[:,1],-h[:,2]],1),np.stack([h[:,0],-l[:,1],-l[:,2]],1);q0=0
    if '--height' in A:Hh=float(opt('--height',0))
    o=np.array([(lo[0]+hi[0])/2 if '--height' not in A else 0,q0,0]);l=(l-o)/Hh;h=(h-o)/Hh;m=(l+h)/2;d=h-l;solid=(nopen==0)&(vol/Hh**3>6e-7)
    for s,w in((1,'left'),(-1,'right')):
        fa=h[:,0] if s>0 else -l[:,0];ne=l[:,0] if s>0 else -h[:,0]
        ok=((fa>.15)&(ne<.02)&(h[:,1]>.72)&(l[:,1]<.8)).any();say(ok,'SHOULDER '+w,'arm or sleeve and chest are '+('one surface' if ok else 'separate pieces'),'make chest and sleeve one surface (table of joints)')
        k=int((solid&(s*m[:,0]>.2)&(m[:,1]>.3)&(m[:,1]<.9)&(d.max(1)<.066)&(d.max(1)>.03)).sum());say(k<3,'HAND '+w,'%d loose finger-sized pieces'%k,'make fingers, palm and forearm one surface (table of joints)')
    k=(solid&(m[:,1]>.87)&(m[:,1]<.97)&(abs(m[:,0])<.012)&(d[:,1]>.022)&(d[:,1]<.06)&(d[:,0]<.035)).any();say(not k,'NOSE','a separate piece stuck on the face' if k else 'part of the face','pull it out of the surface of the head')
print('\nLOOK at each line close up, front and side. It is done when every line has been seen without a fault.')
sz=np.maximum(dim.max(1),1e-9);sk=np.stack([mat,np.round(np.log(sz/S)/np.log(1.6)).astype(int)],1);_,inv2,c2=np.unique(sk,axis=0,return_inverse=True,return_counts=True);inv2=inv2.ravel()
rows=sorted(range(len(c2)),key=lambda k:-sz[inv2==k].max())
for k in rows:
    ix=np.where(inv2==k)[0];i=ix[np.argsort(sz[ix])[len(ix)//2]];p=mid[i];print("%5d x %-28s %8.1f mm  {label:'%s', at:[%.3f,%.3f,%.3f], size:%.3f, turn:%d}"%(len(ix),nm(i)[-28:],sz[i]*1000,nm(i).split('/')[-1],p[0],-p[2],p[1],max(sz[i]*2.2,S*.02),0 if p[2]>=(lo[2]+hi[2])/2 else 180))
print('\nRESULT '+('no fault in the numbers. Now the pictures.' if not bad else '%d faults: %s'%(len(bad),', '.join(bad))));sys.exit(bool(bad))
```

```python file=join_parts.py
# join_parts.py: makes one surface out of parts that were only pushed into each other (arm + chest, fingers + palm, nose + head, spout + pot, branch + trunk).
# Blender -b -P join_parts.py -- in.glb out.glb jobs.json [turn]     turn: 'up' when the model lies on its back
# jobs: [{"box":[[x0,y0,z0],[x1,y1,z1]], "materials":["Cloth"], "grid":0.006, "soft":6, "seam":0.03, "triangles":900, "fill":0, "not":[]}]   Blender axes, metres
#   box: pieces lying completely inside it are joined   grid: about a third of the thinnest part   soft: smoothing rounds near a seam   seam: how far from a seam it reaches   not: list of boxes whose pieces stay out, such as lips   fill: fills the notch at a seam, metres; 0 for fingers, or they grow together
import bpy,bmesh,sys,json,math,numpy as np
from mathutils import Matrix,Vector
from mathutils.bvhtree import BVHTree
a=sys.argv[sys.argv.index('--')+1:];jobs=json.load(open(a[2]));bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=a[0])
ms=[o for o in bpy.data.objects if o.type=='MESH']
bpy.context.view_layer.update()
def sel(l):
    bpy.ops.object.select_all(action='DESELECT')
    for o in l:o.select_set(True)
    bpy.context.view_layer.objects.active=l[0]
sel(ms)
if len(ms)>1:bpy.ops.object.join()
ob=bpy.context.view_layer.objects.active;m=ob.matrix_world.copy();ob.parent=None;ob.matrix_world=Matrix();ob.data.transform((Matrix.Rotation(-math.pi/2,4,'X') if 'up' in a[3:] else Matrix())@m)
def tris(o):o.data.calc_loop_triangles();return len(o.data.loop_triangles)
bm=bmesh.new();bm.from_mesh(ob.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=1e-6);bm.to_mesh(ob.data);bm.free();ob.data.update()
def pieces(bm):
    seen=set()
    for v in bm.verts:
        if v in seen:continue
        st=[v];seen.add(v);c=[]
        while st:
            x=st.pop();c.append(x)
            for e in x.link_edges:
                y=e.other_vert(x)
                if y not in seen:seen.add(y);st.append(y)
        yield c
for J in jobs:
    lo,hi=J['box'];want=set(J.get('materials',[]));names=[m.name for m in ob.data.materials]
    bm=bmesh.new();bm.from_mesh(ob.data);take=[]
    inside=lambda c,b:all(b[0][k]-1e-6<=v.co[k]<=b[1][k]+1e-6 for v in c for k in range(3))
    for c in pieces(bm):
        if not any(inside(c,b) for b in J.get('not',[])) and all(lo[k]-1e-6<=v.co[k]<=hi[k]+1e-6 for v in c for k in range(3)):
            fs={f for v in c for f in v.link_faces}
            if not want or all(names[f.material_index] in want for f in fs):take.append((c,fs))
    print('JOB',J['box'],len(take),'pieces')
    assert len(take)>1,'nothing to join: check the box and the materials'
    ca=ob.data.color_attributes[0] if ob.data.color_attributes else None;cn,ct,cd=(ca.name,ca.data_type,ca.domain) if ca else ('','','');ca=bool(ca);trees=[];src=[]
    lay=(bm.loops.layers.float_color or bm.loops.layers.color) if ca and cd=='CORNER' else (bm.verts.layers.float_color or bm.verts.layers.color) if ca else None
    L=lay.get(cn) if lay else None;keep=bmesh.new();idx=0
    for c,fs in take:
        vs=[v.co.copy() for v in c];ix={v:i for i,v in enumerate(c)};fl=[[ix[v] for v in f.verts] for f in fs];col=[]
        for f in fs:col.append((f.material_index,[Vector((l[L] if cd=='CORNER' else l.vert[L])) for l in f.loops] if L else None))
        trees.append(BVHTree.FromPolygons(vs,fl));src.append((vs,fl,col));nv=[keep.verts.new(v) for v in vs]
        for f in fl:
            try:keep.faces.new([nv[i] for i in f])
            except ValueError:pass
    bmesh.ops.delete(bm,geom=[v for c,_ in take for v in c],context='VERTS');bm.to_mesh(ob.data);bm.free()
    me=bpy.data.meshes.new('join');bmesh.ops.recalc_face_normals(keep,faces=keep.faces);keep.to_mesh(me);keep.free();o=bpy.data.objects.new('join',me);bpy.context.scene.collection.objects.link(o);sel([o])
    def vox():r=o.modifiers.new('r','REMESH');r.mode='VOXEL';r.voxel_size=J['grid'];bpy.ops.object.modifier_apply(modifier='r')
    def grow(x):r=o.modifiers.new('g','DISPLACE');r.mid_level=0;r.strength=x;bpy.ops.object.modifier_apply(modifier='g')
    vox()
    if J.get('fill'):
        for x in(J['fill'],-J['fill']):grow(x);vox() # swell and shrink: the notch at the seam stays filled
    # a seam is where two old pieces are both near: smooth only there, so that the rest keeps its shape
    g=o.vertex_groups.new(name='seam');s=J.get('seam',.03);w0=[]
    for v in o.data.vertices:
        d=sorted((t.find_nearest(v.co)[3] or 0) for t in trees);w=max(0,1-d[1]/s);w0.append(w);g.add([v.index],w,'REPLACE')
    b=o.modifiers.new('s','SMOOTH');b.factor=.5;b.iterations=J.get('soft',6);b.vertex_group='seam';bpy.ops.object.modifier_apply(modifier='s')
    n=tris(o);d=o.modifiers.new('d','DECIMATE');d.ratio=min(1,J['triangles']/n);d.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
    for mt in ob.data.materials:o.data.materials.append(mt)
    def near(p):
        b=min(((t.find_nearest(p),i) for i,t in enumerate(trees)),key=lambda q:q[0][3]);(q,_,f,_),i=b;vs,fl,col=src[i];mi,cl=col[f]
        if cl is None:return mi,None
        w=[1/max((vs[k]-q).length,1e-5)**2 for k in fl[f]];return mi,sum((c*x for c,x in zip(cl,w)),Vector((0,0,0,0)))/sum(w)
    for f in o.data.polygons:f.material_index=near(f.center)[0];f.use_smooth=True
    if ca:
        vc=[near(v.co)[1] for v in o.data.vertices];cc=o.data.color_attributes.new(cn,ct,cd);at='color_srgb' if ct=='BYTE_COLOR' else 'color'
        if cd=='CORNER':
            for l in o.data.loops:setattr(cc.data[l.index],at,vc[l.vertex_index])
        else:
            for i,c in enumerate(vc):setattr(cc.data[i],at,c)
    print('  joined',n,'->',tris(o),'triangles');sel([ob,o]);bpy.context.view_layer.objects.active=ob;bpy.ops.object.join()
print('TOTAL',tris(ob));sel([ob])
bpy.ops.export_scene.gltf(filepath=a[1],export_yup=True,export_animations=False,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
```

```python file=trace.py
# trace.py: reads the shape out of a drawing as numbers, and says in centimetres where the model differs from it. Needs Python with numpy and pillow.
# python3 trace.py read  sheet.png X,Y,W,H TOP,GROUND METRES out_prefix [--cx PIXEL] [--tol 30] [--cut x0,y0,x1,y1 ...]
#    crop with ONE figure in ONE view; TOP and GROUND = pixel rows of the top of the head and the soles, METRES = real height between them
#    -> out_prefix_grid.png (enlarged, pixel numbers on the grid, red line = the outline it found), out_prefix_mask.png and a table of widths from top to ground
# python3 trace.py score out_NAME/parts_draft [folder the picture paths in match start from] [--tol 30] [--cut ...] [--mask file.png] [--only Part,Part]
#    uses the match entries of the model -> how much of the outline agrees, the worst places in cm, and *_diff.png: grey = both, BLUE = only in the drawing (add there), RED = only in the model (take away)
# --bare: for the body before clothes and weapons: how much of the body lies inside the drawing, and only the places where it sticks out
# --fill x,y ...: this gap is body, not paper (a white shirt, a pale face on pale paper). --solid: fill every gap inside the outline. --tol: higher when paper is taken for figure, lower when bits of the figure are missing. --cut: boxes of text, arrows or a neighbour to ignore. --mask: your own black and white picture of the crop, white = figure
import sys,json,os,math,numpy as np
from PIL import Image,ImageDraw,ImageFilter
A=sys.argv[1:];num=lambda s:[float(v) for v in s.split(',')]
def opt(k,d=None):return A[A.index(k)+1] if k in A else d
def cuts():
    r=[]
    if '--cut' in A:
        for s in A[A.index('--cut')+1:]:
            if s.startswith('--'):break
            r.append([int(v) for v in num(s)])
    return r
def fills():
    r=[]
    if '--fill' in A:
        for s in A[A.index('--fill')+1:]:
            if s.startswith('--'):break
            r.append(num(s))
    return r
def flood(free,seeds):
    """all free pixels that can be reached from the seeds"""
    h,w=free.shape;seen=np.zeros_like(free);st=[(y,x) for y,x in seeds if free[y,x]]
    for y,x in st:seen[y,x]=1
    while st:
        y,x=st.pop()
        for b,a in((y+1,x),(y-1,x),(y,x+1),(y,x-1)):
            if 0<=b<h and 0<=a<w and free[b,a] and not seen[b,a]:seen[b,a]=1;st.append((b,a))
    return seen
def figure(img,crop,tol,cut):
    """the figure in the crop: what differs from the paper, holes filled, largest piece only"""
    x,y,w,h=[int(v) for v in crop];f=np.asarray(img.convert('RGB').crop((x,y,x+w,y+h)).filter(ImageFilter.GaussianBlur(.6)),float);Y,X=np.mgrid[0:h,0:w];X=X/w-.5;Y=Y/h-.5
    B=np.stack([np.ones_like(X),X,Y,X*Y,X*X,Y*Y],-1).reshape(-1,6);q=f.reshape(-1,3);e=(X*X+Y*Y).ravel();ok=(np.abs(X).ravel()>.46)|(np.abs(Y).ravel()>.46);med=np.median(q[ok],0);ok&=np.abs(q-med).sum(1)<90
    for i in range(8):
        c=np.linalg.lstsq(B[ok],q[ok],rcond=None)[0];d=np.abs(q-B@c).sum(1);ok=d<max(tol*.8,12)
    m=(d>tol).reshape(h,w)
    for a,b,c_,d_ in cut:m[max(0,b-y):max(0,d_-y),max(0,a-x):max(0,c_-x)]=0
    m=np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MaxFilter(3)))>0
    edge=[(0,i) for i in range(w)]+[(h-1,i) for i in range(w)]+[(i,0) for i in range(h)]+[(i,w-1) for i in range(h)]
    o=m;m=~flood(~m,edge);gap=m&~o
    while gap.any(): # a large patch of paper inside the outline is a gap, such as between the legs over a painted shadow
        s=tuple(np.argwhere(gap)[0]);p=flood(gap,[s]);gap&=~p
        if p.sum()>.004*m.sum() and '--solid' not in A and not any(0<=int(v-y)<p.shape[0] and 0<=int(u-x)<p.shape[1] and p[int(v-y),int(u-x)] for u,v in fills()):m&=~p;print('gap left open at picture pixel %d,%d. If that is body, add --fill %.0f,%.0f'%(lambda q:(q[1]+x,q[0]+y)*2)(np.argwhere(p)[len(np.argwhere(p))//2]))
    m=np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3)))>0
    best=None;left=m.copy()
    while left.any():
        s=tuple(np.argwhere(left)[0]);p=flood(left,[s]);left&=~p
        if best is None or p.sum()>best.sum():best=p
    if best is None:sys.exit('nothing found: lower --tol')
    return best
def border(m):
    p=np.pad(m,1);return m&~(p[:-2,1:-1]&p[2:,1:-1]&p[1:-1,:-2]&p[1:-1,2:])
def runs(r):
    d=np.flatnonzero(np.diff(np.concatenate([[0],r.astype(int),[0]])));return [(a,b) for a,b in zip(d[::2],d[1::2]) if b-a>2]
def read():
    img=Image.open(A[1]);crop=num(A[2]);top,gr=num(A[3]);H=float(A[4]);out=A[5];k=H/(gr-top);x0,y0=int(crop[0]),int(crop[1]);m=figure(img,crop,float(opt('--tol',30)),cuts())
    Image.fromarray((m*255).astype('u1')).save(out+'_mask.png')
    ys=np.flatnonzero(m.any(1));cx=float(opt('--cx',0)) or x0+np.median([np.flatnonzero(m[y]).mean() for y in ys[len(ys)//8:len(ys)//2]])
    z=max(2,min(4,int(2400//max(m.shape))));g=img.convert('RGB').crop((x0,y0,x0+m.shape[1],y0+m.shape[0])).resize((m.shape[1]*z,m.shape[0]*z),3);a=np.array(g);b=np.asarray(Image.fromarray((border(m)*255).astype('u1')).resize(g.size,0))>0;a[b]=[255,40,40];g=Image.fromarray(a);d=ImageDraw.Draw(g,'RGBA')
    for v in range((x0//25+1)*25,x0+m.shape[1],25):d.line([((v-x0)*z,0),((v-x0)*z,g.size[1])],(255,255,255,120 if v%50==0 else 50));v%50==0 and d.text(((v-x0)*z+2,1),str(v),(255,255,0,255))
    for v in range((y0//25+1)*25,y0+m.shape[0],25):d.line([(0,(v-y0)*z),(g.size[0],(v-y0)*z)],(255,255,255,120 if v%50==0 else 50));v%50==0 and d.text((1,(v-y0)*z+1),str(v),(255,255,0,255))
    g.save(out+'_grid.png');print('k = %.5f metres per pixel, cx = %.1f, ground = %g. match entry: {crop:[%s],k:%.5f,cx:%.1f,ground:%g}'%(k,cx,gr,A[2],k,cx,gr))
    print('Open %s_grid.png first: the red line must run round the figure and nothing else.\nheight%%  pixel row  z m    pieces across, left to right: from x to x in metres (width)'%out)
    for p in range(100,-1,-4):
        y=int(round(gr-(gr-top)*p/100))-y0
        if 0<=y<m.shape[0]:print('%5d %9d %7.3f   '%(p,y+y0,(gr-y-y0)*k)+'   '.join('%+.3f to %+.3f (%.3f)'%((a+x0-cx)*k,(b+x0-cx)*k,(b-a)*k) for a,b in runs(m[y])))
def score():
    d=A[1];base=A[2] if len(A)>2 and not A[2].startswith('--') else next((b for b in(os.path.join(os.path.abspath(d),'../..'),os.path.join(os.path.abspath(d),'..'),os.path.dirname(os.path.abspath(__file__))) if any(os.path.exists(os.path.join(b,q['image'])) for q in json.load(open(d+'/parts.json')).get('match',[]))),'.');I=json.load(open(d+'/parts.json'));only=opt('--only');bad=0
    if not I.get('match'):sys.exit('no match entry in M.done({match:[...]})')
    pts=[]
    for p in I['parts']:
        if only and p['name'] not in only.split(','):continue
        v=np.fromfile('%s/%s.p'%(d,p['name']),'<f4').reshape(-1,3);f=np.fromfile('%s/%s.f'%(d,p['name']),'<i4');s=np.fromfile('%s/%s.s'%(d,p['name']),'<i4');o=np.concatenate([[0],np.cumsum(s)[:-1]]);t=np.stack([f[o],f[o+1],f[o+2]],1);q=o[s==4];t=np.concatenate([t,np.stack([f[q],f[q+2],f[q+3]],1)]);pts.append((v,t))
    for i,c in enumerate(I['match']):
        k=c['k'];x0,y0,w,h=[int(v) for v in c['crop']];t=math.radians(c.get('turn',0));m=np.asarray(Image.open(opt('--mask')).convert('L').resize((w,h)))>127 if '--mask' in A else figure(Image.open(os.path.join(base,c['image'])),c['crop'],float(opt('--tol',30)),cuts());n=np.zeros((h,w),bool);rs=np.random.RandomState(1)
        for v,tr in pts:
            q=np.stack([c['cx']+(v[:,0]*math.cos(t)-v[:,1]*math.sin(t))/k-x0,c['ground']-v[:,2]/k-y0],1);T=q[tr];l=np.maximum(np.linalg.norm(T[:,1]-T[:,0],axis=1),np.linalg.norm(T[:,2]-T[:,0],axis=1));r=np.clip(np.ceil(l*l*2),1,20000).astype(int);R=np.repeat(np.arange(len(T)),r);u=rs.rand(len(R));e=np.sqrt(rs.rand(len(R)));P=np.concatenate([q,T[R,0]*(1-e)[:,None]+T[R,1]*(e*(1-u))[:,None]+T[R,2]*(e*u)[:,None]]).astype(int);g=(P[:,0]>=0)&(P[:,0]<w)&(P[:,1]>=0)&(P[:,1]<h);n[P[g,1],P[g,0]]=1
        iou=(m&n).sum()/(m|n).sum();im=np.full((h,w,3),25,'u1');im[m&n]=150;im[m&~n]=[60,110,255];im[n&~m]=[255,60,50];out='%s_match%d_diff.png'%(os.path.normpath(d),i);Image.fromarray(im).resize((w*2,h*2),0).save(out)
        print('match%d: %.0f%% %s. Picture: %s'%((i,100*(m&n).sum()/max(n.sum(),1),'of the bare body lies inside the drawing',out) if '--bare' in A else (i,iou*100,'of the two outlines agree',out)));H=np.flatnonzero(m.any(1));res=[]
        for a in np.linspace(H[0],H[-1],25)[:-1].astype(int):
            b=min(h,a+max(2,(H[-1]-H[0])//24));M=m[a:b];N=n[a:b]
            for s in runs((M^N).mean(0)>.6):
                if s[1]-s[0]<max(3,.012*(H[-1]-H[0])):continue
                blue=M[:,s[0]:s[1]].mean()>.5
                if blue and '--bare' in A:continue
                res.append(((s[1]-s[0])*k,blue,(c['ground']-y0-(a+b)/2)*k,((s[0]+s[1])/2+x0-c['cx'])*k,(s[0]+s[1])//2+x0,(a+b)//2+y0))
        res.sort(reverse=True)
        for s in res[:12]:print('  %5.1f cm %s at height %.2f m, x %+.2f m (picture pixel %d,%d)'%(s[0]*100,'MISSING, add clay' if s[1] else 'TOO MUCH, take away',*s[2:]))
        print('  widest difference %.1f%% of the height'%(100*res[0][0]/((H[-1]-H[0])*k)) if res else '  no difference wider than 1.2% of the height')
if len(A)<2 or A[0] not in('read','score'):sys.exit(open(__file__).read().split('import sys')[0])
read() if A[0]=='read' else score()
```

```python file=parts.py
# parts.py: every part of ANY subject, tested against its own place on the sheet. It knows no hands, hoods or wheels: you list the parts, it measures them. Needs Python with numpy and Pillow, and Node for snap.mjs.
# python3 parts.py list  parts.md PARTS.json                 is the list complete? Which places of the drawing belong to no part? Writes parts_map0.png ... No model needed
# python3 parts.py test  parts.md PARTS.json model.glb OUT   photographs the model from the views of the sheet, measures every part, writes OUT/NN_part.png (sheet | model | what is missing in red) and OUT/result.md
# PARTS.json: web_NAME/parts/parts.json or out_NAME/parts_light/parts.json (they hold the match entries), or your own file {"match":[...]}. The sheet is looked for from the toolkit folder; --base DIR names another. --tol N, --fill x,y ..., --solid as in trace.py (--fill last)
# parts.md, one line for each part in each view that shows it. view = number of the match entry, box = X,Y,W,H in sheet pixels, tight round the part:
# | part | view | box | how it is shaped | how it meets its neighbours | what is on it, counted |
# No sheet (path 1): view = -, box = x,y,z,size,turn (a camera, as in closeups). Then it measures how bare each part is.
import sys,os,re,json,math,subprocess,numpy as np
from PIL import Image,ImageFilter,ImageDraw
A=sys.argv[1:];opt=lambda k,d=None:A[A.index(k)+1] if k in A else d
if len(A)<3 or A[0] not in('list','test'):sys.exit(open(__file__).read().split('import sys')[0])
H=os.path.dirname(os.path.abspath(__file__));src=open(H+'/trace.py').read();T={'__file__':H+'/trace.py'}
keep=sys.argv;sys.argv=['trace.py','none'];
try:exec(src.split('if len(A)<2 or A[0]')[0],T)
finally:sys.argv=keep
I=json.load(open(A[2]));here=os.path.dirname(os.path.abspath(A[2]));cand=[os.path.normpath(os.path.join(here,u)) for u in('../..','.','..')];base=opt('--base') or next((c for c in cand if (I.get('match') or [{}])[0].get('image') and os.path.exists(os.path.join(c,I['match'][0]['image']))),cand[0]);tol=float(opt('--tol',30));MT=I.get('match') or [];bad=[];R=[]
for l in open(A[1],encoding='utf8'):
    c=[x.strip() for x in l.strip().strip('|').split('|')]
    if len(c)<6 or c[0].lower() in('part','') or set(c[0])<=set('-: '):continue
    try:R.append((c[0],c[1],[float(v) for v in c[2].split(',')],c[3:6]))
    except ValueError:bad.append(f'{c[0]}: the box "{c[2]}" is not numbers')
W=lambda s:re.findall(r'\w+',s)
for n,v,b,d in R:
    for k,t in zip(('shape','joins','what is on it'),d):
        if len(W(t))<(2 if k=='what is on it' else 3) and not re.match(r'none\b',t,re.I):bad.append(f'{n}, view {v}: "{k}" needs a few words more, or "none"')
    if not re.search(r'\d|none|one|two|three|four|five|six|seven|eight|nine|ten|many|both',d[2],re.I):bad.append(f'{n}, view {v}: count what is on it')
T['A'][:]=['none']+(A[A.index('--fill'):] if '--fill' in A else [])+(['--solid'] if '--solid' in A else []) # gaps of the figure that have the colour of the paper
def sheet(i):
    m=MT[i];x,y,w,h=[int(v) for v in m['crop']];im=Image.open(os.path.join(base,m['image'])).convert('RGB');return im.crop((x,y,x+w,y+h)),T['figure'](im,m['crop'],tol,[])
def big(im,q=3):return im.resize((im.width*q,im.height*q),3)
def gray(im,s):return np.asarray(im.convert('L').filter(ImageFilter.GaussianBlur(s)),float)
def grow(m,r):return np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MaxFilter(2*int(r)+1)))>0
def edge(g):
    y,x=np.gradient(g);return np.hypot(x,y)
def lines(im,m,s):
    """the drawn or modelled lines inside the figure: thin ridges of strong change, strength measured against the picture itself"""
    q=np.asarray(im.filter(ImageFilter.GaussianBlur(s)),float);e=np.max([edge(q[...,k]) for k in range(3)],0);return e*m
def bare(l,m,step=2):
    """radius of the largest round place inside m that no line crosses"""
    free=m&~l;r=0
    while free.any():
        r+=step;free=np.asarray(Image.fromarray((np.pad(free,step)*255).astype('u1')).filter(ImageFilter.MinFilter(2*step+1)))[step:-step,step:-step]>0
        if r>400:break
    return r
if R and R[0][1]!='-':
    S=[sheet(i) for i in range(len(MT))]
    for i,(im,m) in enumerate(S):
        x0,y0,w,h=[int(v) for v in MT[i]['crop']];cov=np.zeros((h,w),bool);g=big(im);d=ImageDraw.Draw(g)
        for n,v,b,_ in R:
            if v!=str(i):continue
            x,y,bw,bh=[int(q) for q in b];s=m[max(0,y-y0):y-y0+bh,max(0,x-x0):x-x0+bw]
            if s.sum()>.35*m.sum():bad.append(f'{n}, view {i}: the box holds {100*s.sum()/m.sum():.0f}% of the figure. Divide it into smaller parts');continue
            if s.size==0 or s.sum()<20:bad.append(f'{n}, view {i}: nothing of the figure lies in this box');continue
            cov[max(0,y-y0):y-y0+bh,max(0,x-x0):x-x0+bw]=1;d.rectangle([(x-x0)*3,(y-y0)*3,(x-x0+bw)*3,(y-y0+bh)*3],outline=(255,0,0),width=2);d.text(((x-x0)*3+3,(y-y0)*3+2),n,fill=(200,0,0))
        miss=m&~cov;f=100*miss.sum()/m.sum();a=np.array(g);a[np.asarray(Image.fromarray((miss*255).astype('u1')).resize(g.size,0))>0]=[60,110,255];g=Image.fromarray(a);out=os.path.join(os.path.dirname(os.path.abspath(A[1])),f'parts_map{i}.png');g.save(out)
        if f>2:
            c=np.argwhere(miss);bad.append(f'view {i}: {f:.0f}% of the figure belongs to no part (blue in {out}), for example at pixel {int(np.median(c[:,1]))+x0},{int(np.median(c[:,0]))+y0}')
names=list(dict.fromkeys(n for n,*_ in R));print(f'{len(names)} parts, {len(R)} lines')
if len(names)<8:bad.append('fewer than 8 parts: look again, layer by layer from the outside in')
for b in bad:print('LIST  ',b)
if A[0]=='list':print('THE LIST IS COMPLETE' if not bad else f'{len(bad)} things to do in the list');sys.exit(1 if bad else 0)
glb,OUT=A[3],A[4];os.makedirs(OUT,exist_ok=True);res=[];safe=lambda s:re.sub(r'\W+','_',s)
if R and R[0][1]!='-':
    r=subprocess.run(['node',H+'/snap.mjs',glb,OUT+'/view','--match',A[2]],capture_output=True,text=True);print(*[l for l in (r.stdout+r.stderr).split('\n') if 'BACK' in l or 'rror' in l],sep='\n')
    V=[]
    for i,(im,m) in enumerate(S):
        M=Image.open(f'{OUT}/view_match{i}_raw.png').convert('RGBA');n=np.asarray(M)[...,3]>127;paper=tuple(int(v) for v in np.median(np.asarray(im)[~m],0)) if (~m).any() else (240,230,210);p=Image.new('RGB',M.size,paper);p.paste(M,(0,0),M);a=big(im);q=np.asarray(big(Image.fromarray((m*255).astype('u1'))))>127
        inn=lambda k:~grow(~k,7);V.append((a,p,q,n,lines(a,q&inn(q),3),lines(p,n&inn(n),3)))
    LV=np.percentile(np.concatenate([v[4][v[2]] for v in V]),72);LM=np.percentile(np.concatenate([v[5][v[3]] for v in V]),72)
    for i,v in enumerate(V): # colour in its place: soft pictures, the light of the whole view taken out
        a,p,q,m,e,f=v;fh=np.flatnonzero(q.any(1));fh=fh[-1]-fh[0];soft=lambda im:np.asarray(im.filter(ImageFilter.GaussianBlur(float(.007*fh))),float)+8;x,y=soft(a),soft(p);b=q&m;c=x/y;c=c/np.median(c[b],0);lc=np.log(c);br=lc.mean(2);d=np.maximum(np.abs(lc-br[...,None]).max(2)/.3,np.abs(br)/.75);V[i]=(a,p,q,m,e>LV,f>LM,d,fh)
    for j,(n,v,b,_) in enumerate(R):
        i=int(v)
        if i>=len(V):continue
        x0,y0,w,h=[int(q) for q in MT[i]['crop']];x,y,bw,bh=[int(q) for q in b];s=np.s_[max(0,(y-y0)*3):(y-y0+bh)*3,max(0,(x-x0)*3):(x-x0+bw)*3];a,p,q,m,L,K,d,fh=V[i]
        if q[s].sum()<100:continue
        P3=np.asarray(p)[s].astype(int);pink=((P3[...,0]>200)&(P3[...,1]<60)&(P3[...,2]>120)).mean()*100;q,m,L,K,d=q[s],m[s],L[s],K[s],d[s];both=q&m;iou=both.sum()/(q|m).sum();near=grow(K,.008*fh);lost=L&~near&both;rec=1-lost.sum()/max((L&both).sum(),1);amt=(K&both).sum()/max((L&both).sum(),1);bs,bm=bare(L&q,q)/fh*100,bare(K&m,m)/fh*100;col=(d[both]<1).mean() if both.any() else 0
        why=[]
        if iou<.85:why.append(f'SHAPE: only {iou*100:.0f}% of its outline agrees')
        if col<.8:why.append(f'PLACE: {100-col*100:.0f}% of it has another colour than the sheet at that spot')
        if rec<.8:why.append(f'LINES: {100-rec*100:.0f}% of the drawn lines are not in the model')
        if amt<.65 or bm>1.35*bs and bm-bs>.6:why.append(f'PLAIN: largest empty place {bm:.1f}% of the height, sheet {bs:.1f}%; amount of detail {amt:.2f} of the sheet')
        if pink>.5:why.append('BACK: pink places, the surface is inside out or open')
        g=np.asarray(a.crop((s[1].start,s[0].start,s[1].start+q.shape[1],s[0].start+q.shape[0]))).copy();g3=np.asarray(p)[s].copy();mk=(g*.35+150).astype('u1');mk[q&~m]=[60,110,255];mk[m&~q]=[255,150,40];mk[grow(lost,2)]=[230,0,0]
        z=max(1,520/max(q.shape));o=np.concatenate([g,np.full((q.shape[0],6,3),255,'u1'),g3,np.full((q.shape[0],6,3),255,'u1'),mk],1);o=Image.fromarray(o);f=f'{j+1:02d}_{safe(n)}_v{i}.png';o.resize((round(o.width*z),round(o.height*z)),3).save(f'{OUT}/{f}');res.append((n,v,iou,col,rec,amt,bs,bm,why,f))
else:
    C=[(n,b) for n,_,b,_ in R];r=subprocess.run(['node',H+'/snap.mjs',glb,OUT+'/all.png']+[','.join(str(q) for q in b) for n,b in C],capture_output=True,text=True,env={**os.environ,'SIZE':'420'});print(*[l for l in (r.stdout+r.stderr).split('\n') if 'BACK' in l or 'rror' in l],sep='\n');im=Image.open(OUT+'/all.png').convert('RGB');cols=im.width//420
    for j,(n,b) in enumerate(C):
        k=j+4;p=im.crop((k%cols*420,k//cols*420,k%cols*420+420,k//cols*420+420));g=np.asarray(p).astype(int);m=np.abs(g-g[0,0]).max(2)>10;m=grow(~grow(~m,2),2);e=lines(p,m&~grow(~m,3),1.2);K=e>4.5;bm=bare(K&m,m,2)/420*100;P3=g;pink=((P3[...,0]>200)&(P3[...,1]<60)&(P3[...,2]>120)).mean()*100;why=[]
        if m.mean()<.08:why.append('EMPTY: the camera hardly sees anything')
        if bm>9 and not re.match(r'none\b',R[j][3][2],re.I):why.append(f'PLAIN: a round place of {2*bm:.0f}% of the picture has no fold, edge, line or change of colour')
        if pink>.3:why.append('BACK: pink places, the surface is inside out or open')
        f=f'{j+1:02d}_{safe(n)}.png';p.resize((840,840),3).save(f'{OUT}/{f}');res.append((n,'-',1,1,1,1,0,bm,why,f))
    J=json.loads((lambda D:D[20:20+int.from_bytes(D[12:16],'little')])(open(glb,'rb').read()));low=' '.join(names).lower().replace('_',' ');un=[o for o in dict.fromkeys(q.get('name','part') for q in J['nodes'] if 'mesh' in q) if not any(len(w)>2 and w.rstrip('s') in low for w in re.split(r'[\W_]+',o.lower()))]
    if un:bad.append('in the model and not in the list: '+', '.join(un));print('LIST  ',bad[-1])
with open(OUT+'/result.md','w') as f:
    f.write('| part | view | outline | colour in place | lines | amount of detail | empty place, sheet | model | to do | picture |\n|---|---|---|---|---|---|---|---|---|---|\n')
    for n,v,iou,col,rec,amt,bs,bm,why,p in sorted(res,key=lambda r:(-len(r[8]),r[2]+r[3]+r[4])):f.write(f'| {n} | {v} | {iou*100:.0f}% | {col*100:.0f}% | {rec*100:.0f}% | {amt:.2f} | {bs:.1f} | {bm:.1f} | {"; ".join(why) or "ok"} | {p} |\n')
for r in sorted(res,key=lambda r:(-len(r[8]),r[2]+r[3]+r[4])):
    if r[8]:print(f'WEAK   {r[0]} (view {r[1]})  {OUT}/{r[9]}\n         '+'\n         '.join(r[8]))
for n,v,b,d in R:
    if re.match(r'none\b',d[2],re.I):print(f'ASK    {n} (view {v}) is written down as bare: "{d[2]}". Is that true on the sheet, or did you stop too early?')
weak=sum(bool(r[8]) for r in res);print(f'\n{len(res)-weak} of {len(res)} parts are close, {weak} weak, {len(bad)} things to do in the list. Table: {OUT}/result.md');
if not weak and not bad:print('EVERY PART IS CLOSE. Now look at each picture yourself: numbers do not see beauty')
sys.exit(1 if weak or bad else 0)
```

```python file=close.py
# close.py: looks at every part of ANY subject as closely as the user will. Finds what an outline test cannot: inner lines in the wrong place, one colour that is patchy or of another tone, and changes nobody asked for. Needs Python with numpy and Pillow.
# python3 close.py parts.md PARTS.json model.glb OUT [--before old.glb] [--meant "part,part"] [--only "part,part"] [--ink 3]
# --ink N: the sheet has dark ink lines round everything. The model gets the same for this comparison only, N pixels of a match picture wide (sheet pixels x 3); measure the drawn line first
#    parts.md, PARTS.json: the same as for parts.py. It photographs the model itself, in an even light, because a sheet has no lamp from one side
#    --before      the last version the user saw. --meant: the parts you wanted to change. Every other part must stay as it was
#    -> OUT/NN_part.png (sheet | model | sheet lines in cyan on the model | version before) and OUT/close.md
# DIVIDE  the box holds several things: give each its own line in parts.md, or a wrong one hides among right ones
# LINES   how far the drawn inner lines lie from the nearest line of the model, in hundredths of the box; share of drawn lines without a partner. EXTRA line: share of the model's lines that nobody drew (a fold, a dent, a seam between two pieces)
# TONE    the main colour of the part: how much brighter its light places are than its dark ones, on the sheet and on the model
# COLOUR  the main colour itself: difference to the sheet in hue (degrees), strength and brightness
# CHANGED part of the box that looks different from the version before
import sys,os,re,json,glob,colorsys,subprocess,numpy as np
from PIL import Image,ImageFilter,ImageDraw
A=sys.argv[1:]
if len(A)<4:sys.exit(open(__file__).read().split('import sys')[0])
opt=lambda k:A[A.index(k)+1] if k in A else None
low=lambda s:[q.strip().lower() for q in (s or '').split(',') if q.strip()]
MT=json.load(open(A[1]))['match'];here=os.path.dirname(os.path.abspath(A[1]));OUT=A[3];os.makedirs(OUT,exist_ok=True);old=opt('--before');meant=low(opt('--meant'));only=low(opt('--only'));ink=opt('--ink') or '0'
for f in glob.glob(OUT+'/[0-9][0-9]_*.png'):os.remove(f)
base=next((c for c in(os.path.join(here,'../..'),here,'.') if os.path.exists(os.path.join(c,MT[0]['image']))),'.')
H=os.path.dirname(os.path.abspath(__file__))
def shoot(g,name):return subprocess.Popen(['node',H+'/snap.mjs',g,f'{OUT}/{name}','--match',A[1]],env={**os.environ,'LIGHT':'even','INK':ink},stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
job=[(k,shoot(g,k)) for k,g in(('new',A[2]),('old',old)) if g]
for k,p in job:
    say=p.communicate()[0]
    if p.returncode:sys.exit(f'{k} model: {say}')
shots=lambda k:[Image.open(f'{OUT}/{k}_match{i}_raw.png').convert('RGB') for i in range(len(MT))]
sheets=[Image.open(os.path.join(base,m['image'])).convert('RGB') for m in MT];new=shots('new');was=shots('old') if old else None
N=420                                                            # the longer side of every part, in pixels: large parts and small ones are judged alike
def cut(im,i,b,sheet):
    x,y,w,h=b;c=MT[i]['crop'];z=N/max(w,h);k=1 if sheet else im.width/c[2];o=(0,0) if sheet else c[:2]
    return im.resize((max(8,round(w*z)),max(8,round(h*z))),3,box=((x-o[0])*k,(y-o[1])*k,(x-o[0]+w)*k,(y-o[1]+h)*k))
def cutsafe(im,i,b,sheet):
    c=MT[i]['crop'];x,y,w,h=b;x0,y0=max(x,c[0]),max(y,c[1]);x1,y1=min(x+w,c[0]+c[2]),min(y+h,c[1]+c[3]);return cut(im,i,(x0,y0,x1-x0,y1-y0),sheet)
def edges(im,s):
    q=np.asarray(im.filter(ImageFilter.GaussianBlur(s)),float).mean(2);y,x=np.gradient(q);return np.hypot(x,y),np.arctan2(y,x)
def thin(e,a):                                                    # keep only the crest of a line
    h,w=e.shape;Y,X=np.mgrid[0:h,0:w];dx,dy=np.rint(np.cos(a)).astype(int),np.rint(np.sin(a)).astype(int)
    g=lambda s:e[np.clip(Y+s*dy,0,h-1),np.clip(X+s*dx,0,w-1)];return (e>=g(1))&(e>g(-1))
def strong(im):                                                  # clear lines only: a fixed share of the strongest edge in this part
    e,a=edges(im,N/75);t=thin(e,a);m=int(N*.03);t[:m]=t[-m:]=0;t[:,:m]=t[:,-m:]=0;top=np.quantile(e,.985);t&=e>=max(1.1,.27*top);return t,a
def far(sa,ma):                                                   # distance from each line of the first picture to the nearest line of the second that runs the same way
    (s,a),(m,b)=sa,ma;P=np.argwhere(s);Q=np.argwhere(m);ta=a[s];tb=b[m];top=N*.15
    if len(P)<40:return np.zeros(1)
    if len(Q)<5:return np.full(9,top)
    k=max(1,len(P)//900);P,ta=P[::k],ta[::k];return np.array([min((np.hypot(*(Q-p).T)+np.where(np.abs(np.cos(tb-t))<.7,top,0)).min(),top) for p,t in zip(P,ta)])
PAPER=[np.median(np.concatenate([np.asarray(s.crop((m['crop'][0],m['crop'][1],m['crop'][0]+6,m['crop'][1]+6))).reshape(-1,3)]),0) for s,m in zip(sheets,MT)]
def main(im,paper):                                           # the largest even colour of the part and where it is
    q=np.asarray(im.filter(ImageFilter.GaussianBlur(3)),float);f=q.reshape(-1,3);f=f[np.abs(f-paper).max(1)>26]
    if len(f)<.05*q[...,0].size:return None,None
    s=f.sum(1)+1
    c=np.c_[f[:,0]/s,f[:,1]/s]*40;b=np.c_[np.rint(c),np.rint(f.mean(1)/28)].astype(int);u,n=np.unique(b[f.mean(1)>14],axis=0,return_counts=True)
    if not len(u):return None,None
    top=u[n.argmax()];near=(np.abs(b-top).max(1)<=1);return np.median(f[near],0),q
def places(q,c,wide):                                             # same kind of colour (hue), any brightness within reason
    s=q.sum(2)+1;d=np.hypot(q[...,0]/s-c[0]/c.sum(),q[...,1]/s-c[1]/c.sum());l=q.mean(2)/c.mean();return (d<.045)&(l>1/wide)&(l<wide)
def box(a,g):return np.asarray(Image.fromarray(a.astype('u1')).filter(ImageFilter.BoxBlur(g)),float)
rows=[]
for l in open(A[0],encoding='utf8'):
    c=[x.strip() for x in l.strip().strip('|').split('|')]
    if len(c)>5 and c[1].isdigit() and int(c[1])<len(MT):rows.append((c[0],int(c[1]),[float(v) for v in c[2].split(',')],c[5]))
T=[];bad=0
for j,(n,i,b,things) in enumerate(rows):
    if only and n.lower() not in only:continue
    S,M=cutsafe(sheets[i],i,b,1),cutsafe(new[i],i,b,0);M=M.resize(S.size,3);say=[]
    kinds=[t for t in re.split(r',|;| and ',things) if re.search(r'[a-z]{3}',t)]
    if len(kinds)>=4:say.append(f'DIVIDE: {len(kinds)} things in one box')
    q=(max(8,round(b[2])),max(8,round(b[3])));coarse=M.resize(q,Image.BOX).resize(S.size,3) # the model as coarse as the sheet, or its fine lines count as faults
    ls,lm=strong(S),strong(coarse);d,x=far(ls,lm),far(lm,ls);off,gone,extra=100*np.median(d)/N,100*(d>.045*N).mean(),100*(x>.045*N).mean();line=f'{off:.1f}, {gone:.0f}%, {extra:.0f}%'
    if off>1.8 or gone>15:say.append('LINES')
    if extra>25:say.append('EXTRA line')
    cs,qs=main(S,PAPER[i]);tone=col='-'
    if cs is not None:
        ps=places(qs,cs,1.7);qm=np.asarray(M.filter(ImageFilter.GaussianBlur(3)),float);both=np.asarray(Image.fromarray((ps*255).astype('u1')).filter(ImageFilter.MinFilter(9)))>0
        if both.sum()>.06*both.size:
            cm=np.median(qm[both],0);pm=places(qm,cm,1.9)&both
            if pm.sum()>.04*both.size:
                g=max(6,N//24);sp=[]
                for q in(qs,qm):
                    v=box(np.where(pm,q.mean(2),0),g);w=box(pm*255.,g)/255;k=(w>.35)&pm;v=v[k]/w[k];sp.append((np.quantile(v,.95)-np.quantile(v,.05))/np.median(v)*100 if k.sum()>50 else 0)
                tone=f'{sp[0]:.0f}% / {sp[1]:.0f}%'
                if sp[1]>max(1.45*sp[0],sp[0]+11):say.append('TONE patchy')
                hs,hm=[colorsys.rgb_to_hsv(*(np.median(q[pm],0)/255)) for q in(qs,qm)];dh=((hm[0]-hs[0])*360+180)%360-180
                col=f'{dh:+.0f} deg {100*(hm[1]-hs[1]):+.0f} {100*(hm[2]-hs[2]):+.0f}'
                if min(hs[1],hm[1])>.18 and abs(dh)>9 or min(hs[2],hm[2])>.3 and (abs(hm[1]-hs[1])>.055 or abs(hm[2]-hs[2])>.1):say.append('COLOUR')
    ch='-';O=None
    if was:
        O=cutsafe(was[i],i,b,0).resize(S.size,3);z=np.abs(np.asarray(O.filter(ImageFilter.GaussianBlur(3)),float)-np.asarray(M.filter(ImageFilter.GaussianBlur(3)),float)).max(2);f=100*(z>16).mean();ch=f'{f:.0f}%'
        if f>4 and n.lower() not in meant:say.append('CHANGED, not meant')
    w,h=S.size;pic=Image.new('RGB',(w*(4 if O else 3)+10*(3 if O else 2),h+16),(20,20,20));ov=np.asarray(M).copy();ln=np.asarray(Image.fromarray((ls[0]*255).astype('u1')).filter(ImageFilter.MaxFilter(3)))>0;ov[ln]=(0,255,255)
    for k,im in enumerate([S,M,Image.fromarray(ov)]+([O] if O else [])):pic.paste(im,(k*(w+10),16));ImageDraw.Draw(pic).text((k*(w+10)+2,2),('sheet','model','sheet lines on the model','before')[k],fill=(255,255,255))
    fn=f"{j+1:02d}_{re.sub(r'[^A-Za-z0-9]+','_',n)}_v{i}.png";pic.save(OUT+'/'+fn);bad+=bool(say);T.append((n,i,line,tone,col,ch,'; '.join(say) or 'ok',fn))
hd='| part | view | LINES off, missing, extra | TONE spread, sheet / model | COLOUR hue, strength, brightness | CHANGED | result | picture |'
s=hd+'\n|'+'---|'*8+'\n'+''.join('| '+' | '.join(str(v) for v in r)+' |\n' for r in T);open(OUT+'/close.md','w').write(s);print(s)
print(f'{len(T)-bad} of {len(T)} parts pass. '+('NOTHING LEFT FOR THE USER TO FIND BY NUMBERS. Now open every picture.' if not bad else 'Open the picture of every part that is not ok, repair the largest fault first, run again into a new folder.'));sys.exit(bad>0)
```

```python file=outline.py
# outline.py: the outline of ONE part of a drawing (horn, blade, plate, sleeve, eye, wheel, window), also when it lies inside the figure. Draws it as a red line and gives its points. Needs Python with numpy and Pillow.
# python3 outline.py draw sheet.png X,Y,W,H OUT/name --in x,y ... [--out x,y ...] [--paper x,y ...] [--k METRES --cx PIXEL --ground PIXEL] [--own METRES] [--fine 0.7]
#    X,Y,W,H  box round the part, a little larger than it. Everything on the rim of the box counts as "not the part"
#    --in     places inside the part, --out places that are not: x,y or a stroke x,y-x,y-x,y. All in sheet pixels. A stroke through EVERY colour of the part.
#    --paper  places on the empty paper beside the part, one in every bay of it. The even area round each is taken away as a whole, which makes this edge exact
#    --k ...  as in the match entry: points in metres on the model. --own 0.42: the part alone, 0.42 m high, middle at 0,0 (for plate() of a blade or badge drawn apart)
#    --fine   how far a point may lie from the line, in pixels. Smaller = more points
#    -> OUT/name.png (red line, numbered points, grid; green = your --in, blue = --out, light blue = --paper), OUT/name.json, and the points as code
# python3 outline.py draw sheet.png X,Y,W,H OUT/name --line x,y x,y x,y ...    you read the corners off the grid yourself; the tool draws them so that you can see whether they lie on the part
# python3 outline.py match OUT/name.json CROP out_NAME/light_match0_raw.png    finds the same part in the picture of the model: red = drawing, blue = model, agreement and the widest differences. CROP = crop of the match entry
import sys,os,json,heapq,numpy as np
from PIL import Image,ImageDraw,ImageFilter
A=sys.argv[1:]
if len(A)<4 or A[0] not in('draw','match'):sys.exit(open(__file__).read().split('import sys')[0])
opt=lambda k,d=None:A[A.index(k)+1] if k in A else d
def many(k):
    r=[]
    if k in A:
        for s in A[A.index(k)+1:]:
            if s.startswith('--'):break
            r.append([[float(v) for v in p.split(',')] for p in s.split('-')])
    return r
def cells(seeds,x0,y0,w,h):
    r=set()
    for a,b in((p,q) for s in seeds for p,q in zip(s,s[1:] or s)):
        n=int(max(abs(a[0]-b[0]),abs(a[1]-b[1])))*2+1
        for t in np.linspace(0,1,n):
            x=int(a[0]+(b[0]-a[0])*t-x0);y=int(a[1]+(b[1]-a[1])*t-y0)
            if 0<=x<w and 0<=y<h:r.add((y,x))
            else:print('%g,%g lies outside the box'%tuple(a));break
    return r
def wand(I,seeds,tol=20):
    """the even area round a seed that has its colour: the paper, a wall, the sky"""
    h,w=I.shape[:2];m=np.zeros((h,w),bool)
    for y,x in seeds:
        if m[y,x]:continue
        c=np.median(I[max(0,y-2):y+3,max(0,x-2):x+3].reshape(-1,3),0);ok=np.abs(I-c).max(2)<tol;st=[(y,x)];m[y,x]=1
        while st:
            y,x=st.pop()
            for v,u in((y+1,x),(y-1,x),(y,x+1),(y,x-1)):
                if 0<=v<h and 0<=u<w and ok[v,u] and not m[v,u]:m[v,u]=1;st.append((v,u))
    return m
def near(m,r):return np.asarray(Image.fromarray((m*255).astype('u1')).filter(ImageFilter.MaxFilter(2*r+1)))>0
def walk(I,seeds,extra):
    """cost of the cheapest way from the seeds to every pixel; a change of colour is expensive"""
    h,w=extra.shape;D=np.full((h,w),1e9);q=[];gx,gy=np.abs(I[:,1:]-I[:,:-1]).max(2),np.abs(I[1:]-I[:-1]).max(2);n=np.median(np.concatenate([gx.ravel(),gy.ravel()]));sx=(np.maximum(0,gx-n)/9+.03).tolist();sy=(np.maximum(0,gy-n)/9+.03).tolist();e=extra.tolist();d=D.tolist()
    for y,x in seeds:d[y][x]=0;q.append((0,y,x))
    heapq.heapify(q)
    while q:
        c,y,x=heapq.heappop(q)
        if c>d[y][x]:continue
        for b,a,s in((y,x+1,sx[y][x] if x<w-1 else 0),(y,x-1,sx[y][x-1] if x else 0),(y+1,x,sy[y][x] if y<h-1 else 0),(y-1,x,sy[y-1][x] if y else 0)):
            if s:
                n=c+s+e[b][a]
                if n<d[b][a]:d[b][a]=n;heapq.heappush(q,(n,b,a))
    return np.array(d)
def part(img,box,ins,outs,paper=()):
    """-> field: above 0 inside the part, for the box"""
    x0,y0,w,h=box;im=img.convert('RGB').crop((x0,y0,x0+w,y0+h));I=np.asarray(im.filter(ImageFilter.GaussianBlur(.5)),float);a=cells(ins,x0,y0,w,h);o=cells(outs,x0,y0,w,h);pap=wand(I,cells(paper,x0,y0,w,h));b={tuple(q) for q in np.argwhere(pap)}|o|{(y,x) for y in range(h) for x in(0,w-1)}|{(y,x) for x in range(w) for y in(0,h-1)};b-=a
    if not a:sys.exit('give at least one --in place inside the box')
    z=np.zeros((h,w));p,q=walk(I,a,z),walk(I,b,z);B=(I/22).astype(int)
    for _ in range(2): # learn the colours of both sides, then divide again
        m=p<q;H=[]
        for s in(m,~m):
            g=np.zeros((12,12,12));np.add.at(g,tuple(B[s].T),1);g=np.pad(g,1);g=sum(np.roll(g,(i,j,k),(0,1,2)) for i in(-1,0,1) for j in(-1,0,1) for k in(-1,0,1))[1:-1,1:-1,1:-1];H.append((g/max(g.sum(),1))[tuple(B.reshape(-1,3).T)].reshape(h,w)+1e-6)
        c=H[0]/(H[0]+H[1]);p,q=walk(I,a,.5*(1-c)),walk(I,b,.5*c)
    f=np.clip((q-p)/(p+q+1e-9)*4,-1,1);m=f>0;keep=np.zeros_like(m);st=[s for s in a if m[s]] # only what hangs together with a seed
    for s in st:keep[s]=1
    while st:
        y,x=st.pop()
        for v,u in((y+1,x),(y-1,x),(y,x+1),(y,x-1)):
            if 0<=v<h and 0<=u<w and m[v,u] and not keep[v,u]:keep[v,u]=1;st.append((v,u))
    if pap.any():
        r=max(2,round(.02*max(w,h)));keep|=near(keep,r)&near(pap,r)&~pap # the ink line between the part and the paper belongs to the part
    return np.where(keep,1.,0.)
def contour(f,s=4):
    """the longest edge line of the field, in pixels of the box"""
    h,w=f.shape;F=np.asarray(Image.fromarray((np.pad(f,2)*255).astype('u1')).resize(((w+4)*s,(h+4)*s),2).filter(ImageFilter.GaussianBlur(s*.6)),float)>127;seg={}
    E=np.pad(F,1).astype(int)
    for y,x in np.argwhere(E[1:-1,1:-1]==1): # edges of the enlarged pixels, inside on the left hand
        if not E[y,x+1]:seg.setdefault((x+1,y),[]).append((x,y))
        if not E[y+2,x+1]:seg.setdefault((x,y+1),[]).append((x+1,y+1))
        if not E[y+1,x]:seg.setdefault((x,y),[]).append((x,y+1))
        if not E[y+1,x+2]:seg.setdefault((x+1,y+1),[]).append((x+1,y))
    best=[];big=0
    while seg:
        p0=next(iter(seg));p=p0;L=[]
        while p in seg:
            L.append(p);n=seg[p].pop()
            if not seg[p]:del seg[p]
            p=n
        big+=len(L)>40*s*.5;best=max(best,L,key=len)
    if big>1:print('PIECES: %d lines were found, only the longest is used. A neighbour that cuts the part in two: run once for each piece, or read the hidden corners yourself with --line'%big)
    P=np.array(best,float);n=2*s+1;P=sum(np.roll(P,i,0) for i in range(-s//2,s//2+1))/(len(range(-s//2,s//2+1)));return P/s-2
def thin(P,e):
    """fewest points that stay within e of the line (Douglas-Peucker); corners stay"""
    def go(a,b):
        if b-a<2:return []
        d=P[b%len(P)]-P[a];l=np.hypot(*d);q=P[a+1:b]-P[a];r=np.abs(d[0]*q[:,1]-d[1]*q[:,0])/l if l>1e-9 else np.hypot(*q.T);i=int(r.argmax())
        return go(a,a+1+i)+[a+1+i]+go(a+1+i,b) if r[i]>e else []
    j=int(np.hypot(*(P-P[0]).T).argmax());i=int(np.hypot(*(P-P[j]).T).argmax());P=np.roll(P,-i,0);j=(j-i)%len(P);sys.setrecursionlimit(9999);return P[[0]+go(0,j)+[j]+go(j,len(P))]
def fill(P,w,h,s=4):
    m=Image.new('L',(w*s,h*s));ImageDraw.Draw(m).polygon([(x*s,y*s) for x,y in P],fill=255);return np.asarray(m)>127
def grid(img,box,z):
    x0,y0,w,h=box;g=img.convert('RGB').crop((x0,y0,x0+w,y0+h)).resize((w*z,h*z),3);d=ImageDraw.Draw(g,'RGBA');n=next(q for q in(5,10,25,50) if max(w,h)/q<=16)
    for v in range((x0//n+1)*n,x0+w,n):d.line([((v-x0)*z,0),((v-x0)*z,h*z)],(255,255,255,70));d.text(((v-x0)*z+2,1),str(v),(255,230,0,255),stroke_width=1,stroke_fill=(0,0,0,255))
    for v in range((y0//n+1)*n,y0+h,n):d.line([(0,(v-y0)*z),(w*z,(v-y0)*z)],(255,255,255,70));d.text((1,(v-y0)*z+1),str(v),(255,230,0,255),stroke_width=1,stroke_fill=(0,0,0,255))
    return g,d
def ring(d,P,z,col,w=2):q=[(x*z,y*z) for x,y in P];d.line(q+q[:1],col,w)
if A[0]=='draw':
    img=Image.open(A[1]);x0,y0,w,h=box=[int(float(v)) for v in A[2].split(',')];out=A[3];os.makedirs(os.path.dirname(os.path.abspath(out)),exist_ok=True);ins,outs,paper,line=many('--in'),many('--out'),many('--paper'),many('--line')
    if x0<0 or y0<0 or x0+w>img.width or y0+h>img.height:sys.exit('the box leaves the picture (%d x %d)'%img.size)
    if line:P=T=np.array([p[0] for p in line])-[x0,y0]
    else:P=contour(part(img,box,ins,outs,paper));T=thin(P,float(opt('--fine',.7)))
    z=max(2,min(10,1200//max(w,h)));g,d=grid(img,box,z);ring(d,P,z,(255,30,30,255),3)
    for i,(x,y) in enumerate(T):
        d.ellipse([x*z-3,y*z-3,x*z+3,y*z+3],fill=(255,255,255,255),outline=(255,0,0,255));(len(T)<40 or i%5==0) and d.text((x*z+4,y*z-5),str(i),(255,255,255,255),stroke_width=1,stroke_fill=(160,0,0,255))
    for S,c in((ins,(40,230,60,255)),(outs,(60,120,255,255)),(paper,(90,230,255,255))):
        for s in S:q=[((p[0]-x0)*z,(p[1]-y0)*z) for p in s];d.line(q,c,4) if len(q)>1 else None;a=q[0];d.ellipse([a[0]-5,a[1]-5,a[0]+5,a[1]+5],fill=c)
    g.save(out+'.png');lo,hi=T.min(0),T.max(0)
    if opt('--own'):k=float(opt('--own'))/(hi[1]-lo[1]);c=(lo+hi)/2;M=(T-c)*[k,-k]
    elif opt('--k'):k=float(opt('--k'));M=(T+[x0-float(opt('--cx')),y0-float(opt('--ground'))])*[k,-k]
    else:k=1;M=T+[x0,y0]
    if len(M)>2 and np.sum(M[:,0]*np.roll(M[:,1],-1)-M[:,1]*np.roll(M[:,0],-1))<0:M=M[::-1];T=T[::-1]
    json.dump({'sheet':os.path.abspath(A[1]),'box':box,'in':ins,'out':outs,'paper':paper,'pixels':(P[::max(1,len(P)//400)]+[x0,y0]).round(2).tolist(),'points':M.round(4).tolist()},open(out+'.json','w'))
    area=fill(P,w,h).mean();print('%s.png: %d points, %.1f x %.1f pixels%s'%(out,len(T),*(hi-lo),' = %.3f x %.3f m'%tuple((hi-lo)*k) if k!=1 else ''))
    if not line and area<.05:print('SMALL: the part fills only %.0f%% of the box. Give more --in places, or draw a tighter box'%(area*100))
    if not line and (lo.min()<1.5 or (np.array([w,h])-hi).min()<1.5):print('RIM: the line touches the box. Make the box larger there')
    print('LOOK at the picture: does the red line run round this part and nothing else?\nconst outline='+json.dumps(M.round(4 if k!=1 else 1).tolist(),separators=(',',':'))+';'+('' if k!=1 else '   // sheet pixels'))
else:
    J=json.load(open(A[1]));x0,y0,w,h=box=J['box'];cx,cy,cw,ch=[int(float(v)) for v in A[2].split(',')];M=Image.open(A[3]).convert('RGBA');bg=Image.new('RGB',M.size,(236,232,222));bg.paste(M,(0,0),M);M=bg.resize((cw,ch),3);full=Image.new('RGB',(max(cx+cw,x0+w),max(cy+ch,y0+h)),(236,232,222));full.paste(M,(cx,cy))
    P=np.array(J['pixels'])-[x0,y0];Q=contour(part(full,box,J['in'] or [[(P.mean(0)+[x0,y0]).tolist()]],J['out'],J.get('paper') or []));a,b=fill(P,w,h),fill(Q,w,h);z=max(2,min(10,900//max(w,h)));L=[]
    for im in(Image.open(J['sheet']),full):g,d=grid(im,box,z);ring(d,Q,z,(60,120,255,255),3);ring(d,P,z,(255,30,30,255),3);L.append(g)
    o=Image.new('RGB',(w*z*2+10,h*z),(255,255,255));o.paste(L[0],(0,0));o.paste(L[1],(w*z+10,0));f=A[1][:-5]+'_match.png';o.save(f);iou=(a&b).sum()/(a|b).sum();size=np.hypot(*np.ptp(P,0))
    print('%s: %.0f%% of the two outlines agree. Red: drawing, blue: model'%(f,iou*100));D=np.array([np.hypot(*(Q-p).T).min() for p in P]);seen=np.zeros(len(P),bool);n=0
    for i in np.argsort(-D):
        if seen[i] or D[i]<.03*size or n>5:continue
        n+=1;seen|=np.hypot(*(P-P[i]).T)<.15*size;q=Q[np.hypot(*(Q-P[i]).T).argmin()];print('  at sheet pixel %.0f,%.0f the line of the model lies %.1f pixels away (%.0f%% of the part): move it by %+.1f to the right, %+.1f down'%(*(P[i]+[x0,y0]),D[i],100*D[i]/size,*(P[i]-q)))
    print('OK: closer than 85%' if iou>=.85 else 'WEAK. First look whether BOTH lines found the right part; if the blue one did not, the model has another colour or no clear edge there');sys.exit(0 if iou>=.85 else 1)
```

```js file=body.mjs
// body.mjs: a bare body from YOUR numbers. It holds no ready body and no default sizes on purpose: a missing number stops the run.
import {V,clamp,lerp,sstep,smin,spline,ell} from './kit.mjs';
// torso, neck, tail, animal trunk: slices from bottom to top, each [z, centre x, half width, front y, back y, squareness 2 = oval, 3 = boxy]
export const loft=rows=>{const s=spline(rows.map(r=>[...r.slice(0,5),r[5]??2.2])),N=rows.length*40,T=[...Array(N+1).keys()].map(i=>s(i/N)),z0=T[0][0],z1=T[N][0];
  return(x,y,z)=>{const q=clamp(z,z0,z1);let a=0,b=N;while(b-a>1){const m=(a+b)>>1;T[m][0]<=q?a=m:b=m;}const t=clamp((q-T[a][0])/((T[b][0]-T[a][0])||1)),L=i=>lerp(T[a][i],T[b][i],t),w=Math.max(L(2),1e-3),d=Math.max((L(4)-L(3))/2,1e-3),n=L(5),k=Math.pow(Math.pow(Math.abs(x-L(1))/w,n)+Math.pow(Math.abs(y-(L(3)+L(4))/2)/d,n),1/n),e=(k-1)*Math.min(w,d),h=Math.abs(z-q);return h>0?Math.hypot(Math.max(e,0),h):e;};};
// arm, leg, tail, tentacle: points along the middle, each [x,y,z, radius, name of the joint or nothing]
export const limb=pts=>{const s=spline(pts.map(p=>p.slice(0,4))),N=(pts.length-1)*8,T=[...Array(N+1).keys()].map(i=>s(i/N));
  return(x,y,z)=>{let d=9e9;for(let i=0;i<N;i++){const a=T[i],b=T[i+1],ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],px=x-a[0],py=y-a[1],pz=z-a[2],t=clamp((px*ux+py*uy+pz*uz)/(ux*ux+uy*uy+uz*uz||1));d=Math.min(d,Math.hypot(px-ux*t,py-uy*t,pz-uz*t)-lerp(a[3],b[3],t));}return d;};};
// body({torso:[rows], limbs:{armL:[points], armR:[...], legL:[...], ...}, blend:.5}) -> {f clay, box, J named joints}. Limbs melt into the trunk only near their root, so an arm hanging beside the ribs stays free
export function body({torso,limbs={},head,blend=.5}){const t0=loft(torso),e=head&&egg(head),t=e?(x,y,z)=>smin(t0(x,y,z),e(x,y,z),head.size*.12):t0,L=Object.entries(limbs).map(([n,p])=>[limb(p),p[0],p]),J={},lo=[9,9,9],hi=[-9,-9,-9],grow=(p,r)=>p.forEach((v,i)=>{lo[i]=Math.min(lo[i],v-r);hi[i]=Math.max(hi[i],v+r);});
  if(head)grow(head.at,head.size*.6+.03);for(const r of torso){grow([r[1]-r[2],r[3],r[0]],.03);grow([r[1]+r[2],r[4],r[0]],.03);}for(const[n,p]of Object.entries(limbs))for(const q of p){grow(q.slice(0,3),q[3]*1.25+.03);if(q[4])J[n+'.'+q[4]]=q.slice(0,3);}
  return{J,box:[lo,hi],trunk:t0,limbs,f:(x,y,z)=>{let d=t(x,y,z);for(const[f,r]of L){const e=f(x,y,z),k=r[3]*blend*2*lerp(1,.12,sstep(r[3]*1.3,r[3]*3,Math.hypot(x-r[0],y-r[1],z-r[2])));d=smin(d,e,k);}return d;}};}
// lengths(J): prints every bone in metres and warns when left and right differ. Names: armL.SH armL.EL armL.WR legL.HP legL.KN legL.AN and the same with R
export function lengths(J){for(const[a,b]of[['SH','EL'],['EL','WR'],['HP','KN'],['KN','AN']]){const v=['L','R'].map(s=>{const l=(a==='SH'||a==='EL')?'arm'+s:'leg'+s;return J[l+'.'+a]&&J[l+'.'+b]?V.len(V.sub(J[l+'.'+a],J[l+'.'+b])):0;});if(v[0]||v[1])console.log(`${a}-${b} left ${v[0].toFixed(3)} right ${v[1].toFixed(3)}${v[0]&&v[1]&&Math.abs(v[0]-v[1])>.1*Math.max(...v)?'   UNEQUAL: change the depth (y) of a joint':''}`);}}
// figure(t): slices and limbs of an upright body when there is no drawing to trace. Lengths and widths in HEAD HEIGHTS, except height (metres), crotch (part of the height), armAngle (degrees)
const NEED={height:0,heads:7.5,shoulders:2.1,chest:[1.45,1],waist:[1.15,.85],hips:[1.5,1],belly:0,neck:[.55,.35],armLength:2.6,upperArm:.45,forearm:.38,wrist:.24,thigh:.75,knee:.48,calf:.5,ankle:.3,crotch:.48,stoop:0,stance:.9,armAngle:35};
export function figure(t){const miss=Object.keys(NEED).filter(k=>t[k]===undefined);if(miss.length)throw new Error('decide these for THIS character, there is no default: '+miss.join(', '));
  const rel=(a,b)=>Array.isArray(b)?Math.max(...b.map((v,i)=>rel(a[i],v))):b?Math.abs(a/b-1):Math.abs(a)/.3,far=Object.keys(NEED).filter(k=>k!=='height'&&k!=='armAngle'&&rel(t[k],NEED[k])>.12);if(far.length<5)console.error(`MANNEQUIN: only ${far.length} of the numbers differ from an average adult (${far.join(', ')||'none'}). Look at who this is and change at least 5`);
  const H=t.height,h=H/t.heads,zS=H-h*(1+t.neck[1]),zC=H*t.crotch,sp=zS-zC,fy=q=>-t.stoop*h*q*q,row=(q,w,d,n,b=0)=>[zC+sp*q,0,w*h/2,fy(Math.max(q,0))-d*h/2-b*h,fy(Math.max(q,0))+d*h/2,n],uA=t.upperArm*h/2,mid=(a,b)=>[(a[0]+b[0])/2,(a[1]+b[1])/2],n2=[t.neck[0],t.neck[0]];
  const torso=[row(-.05,t.hips[0]*.62,t.hips[1]*.6,2.2),row(.14,...t.hips,2.3,t.belly*.35),row(.3,...mid(t.hips,t.waist),2.2,t.belly*.9),row(.46,...t.waist,2.2,t.belly),row(.62,...mid(t.waist,t.chest),2.3,t.belly*.45),row(.78,...t.chest,2.5),row(.9,t.shoulders-t.upperArm*.9,t.chest[1]*.8,2.4),row(.97,lerp(t.neck[0],t.shoulders-t.upperArm,.62),t.chest[1]*.62,2.2),row(1.04,t.neck[0]*1.35,t.neck[0]*1.15,2.1),[H-h*.8,0,t.neck[0]*h/2,fy(1.2)-t.neck[0]*h/2,fy(1.2)+t.neck[0]*h/2,2]];
  const a=t.armAngle*Math.PI/180,L=t.armLength*h,S=[t.shoulders*h/2-uA,fy(.95),zS-uA*.9],on=(q,r,fwd,n)=>[S[0]+Math.sin(a)*L*q,S[1]-fwd*h,S[2]-Math.cos(a)*L*q,r*h/2,n],F=t.forearm;
  const arm=[on(0,t.upperArm*1.08,0,'SH'),on(.28,t.upperArm,0),on(.5,(t.upperArm+F)*.44,-.02,'EL'),on(.64,F,.03),on(.86,(F+t.wrist)*.5,.1),on(1,t.wrist,.14,'WR')];
  const zA=t.ankle*h*.75,zH=zC+h*.22,x0=t.hips[0]*h*.25,x1=t.stance*h/2,at=(q,r,y,n)=>[lerp(x0,x1,q),y*h,lerp(zH,zA,q),r*h/2,n],leg=[at(0,t.thigh*.98,0,'HP'),at(.22,t.thigh,0),at(.5,t.knee,-.05,'KN'),at(.68,t.calf,.06),at(.88,(t.calf+t.ankle*2)/3,.06),at(1,t.ankle,.05,'AN')],m=l=>l.map(p=>[-p[0],...p.slice(1)]);
  return{torso,limbs:{armL:arm,armR:m(arm),legL:leg,legR:m(leg)},head:{at:[0,fy(1.25)-.02*h,H-h/2],size:h}};}
const egg=({at,size})=>ell(at,[size*.36,size*.43,size*.5]); // place holder for the head that figure() asks for. Give body() no head once you sculpt the real one
```

```js file=dress.mjs
// dress.mjs: what turns a smooth measured body into a person, and clothes that really lie on it. Everything is measured on YOUR clay, so it follows any body. Metres, front = -Y.
import {V,clamp,lerp,sstep,smin,smax,ell,cone,frameEll,push,grad,sheet,Bag,noise} from './kit.mjs';
const ray=(f,o,d,far=3)=>{let t=0;for(let i=0;i<90&&t<far;i++){const s=f(...V.add(o,V.mul(d,t)));if(s<4e-4)break;t+=Math.max(s*.8,4e-4);}return V.add(o,V.mul(d,t));};
// muscles(b, {chest, belly, back, arms, legs, bones}): b from body(). 0 = none, 1 = trained man, 1.5 = giant. fat people: 0 to .3, thin old ones: 0 with bones 1. Returns clay
export function muscles(b,{chest=0,belly=0,back=0,arms=0,legs=0,bones=.5}={}){const T=b.trunk,L=[],C=[],J=b.J,m=(p)=>[-p[0],p[1],p[2]],top=J['armL.SH'],hip=J['legL.HP'];if(!top||!hip)throw new Error('muscles needs the joints armL.SH and legL.HP');
  const zS=top[2],sp=zS-hip[2],rA=b.limbs.armL[0][3],F=(x,z)=>ray(T,[x,-2,z],[0,1,0]),B=(x,z)=>ray(T,[x,2,z],[0,-1,0]),hw=z=>Math.abs(ray(T,[2,(F(0,z)[1]+B(0,z)[1])/2,z],[-1,0,0])[0]);
  const on=(p,r,k,sink=.55,dir=[1,0,0],s=1)=>{const n=grad(T,...p,.01),x=V.norm(V.sub(dir,V.mul(n,V.dot(dir,n)))),z=V.cross(x,n),c=V.sub(p,V.mul(n,r[1]*sink*s));L.push([frameEll(c,[x,n,z],r),k]);if(Math.abs(p[0])>.004)L.push([frameEll(m(c),[m(x),m(n),m(z)],r),k]);};
  if(chest>0){const z=zS-.13*sp,w=hw(z),r=sp*.052*(.6+.5*chest);on(F(w*.42,z),[w*.5,r,sp*.15],sp*.05,.5,[1,0,.22]);on(F(w*.74,z+.05*sp),[w*.36,r*.9,sp*.09],sp*.06,.5,[1,0,.55]);const g=w*.045;C.push((x,y,zz)=>y<0?.32*r*Math.exp(-((x/g)**2))*sstep(z-.2*sp,z-.08*sp,zz)*sstep(z+.18*sp,z+.08*sp,zz):0);}
  if(belly>0){for(let i=0;i<4;i++){const z=zS-(.36+.125*i)*sp,w=hw(z);on(F(w*.2,z),[w*.19,sp*.026*(.5+.6*belly),sp*(i===3?.085:.058)],sp*.022,.45);}for(let i=0;i<3;i++){const z=zS-(.3+.085*i)*sp;on(F(hw(z)*.72,z),[sp*.095,sp*.02*(.5+.6*belly),sp*.032],sp*.025,.45,[1,0,-.65]);}}
  if(back>0){const z=zS-.3*sp,w=hw(z);on(B(w*.66,z),[w*.4,sp*.05*(.6+.5*back),sp*.25],sp*.06,.5,[1,0,.2]);on(B(w*.42,zS-.08*sp),[w*.36,sp*.04*(.6+.5*back),sp*.12],sp*.05,.5,[1,0,-.25]);on(B(w*.13,zS-.6*sp),[w*.13,sp*.03,sp*.26],sp*.05,.5);C.push((x,y,zz)=>y>0?.018*sp*back*Math.exp(-((x/(w*.055))**2))*sstep(hip[2],hip[2]+.15*sp,zz)*sstep(zS+.05*sp,zS-.1*sp,zz):0);}
  if(bones>0){const a=F(hw(zS)*.12,zS+.02*sp),e=V.add(top,[-rA*.35,-rA*.72,rA*.62]),r=sp*.015*(.6+.7*bones);for(const s of[1,-1])L.push([cone([a[0]*s,a[1]+r*.2,a[2]],[e[0]*s,e[1],e[2]],r,r*1.15),sp*.022]);}
  for(const[n,p]of Object.entries(b.limbs)){const arm=n.startsWith('arm'),k=arm?arms:legs,i=p.findIndex(q=>q[4]===(arm?'EL':'KN')),q=p.findIndex(q=>q[4]===(arm?'WR':'AN'));if(!k&&!bones||i<0||q<0)continue;const A=p[0].slice(0,3),M=p[i].slice(0,3),E=p[q].slice(0,3),d1=V.norm(V.sub(M,A)),d2=V.norm(V.sub(E,M)),l1=V.len(V.sub(M,A)),l2=V.len(V.sub(E,M)),r0=p[0][3],r1=p[i][3],f=V.norm(V.sub([0,-1,0],V.mul(d1,-d1[1]))),f2=V.norm(V.sub([0,-1,0],V.mul(d2,-d2[1]))),sd=A[0]<0?-1:1,o=V.norm(V.sub([sd,0,.25],V.mul(d1,V.dot([sd,0,.25],d1)))),o2=V.norm(V.cross(d2,f2)),e=(c,ax,r,kk)=>L.push([frameEll(c,ax,r),kk]),at=(c,...a)=>a.reduce((x,[v,s])=>V.add(x,V.mul(v,s)),c),g=.55+.5*k;
   if(arm&&k){e(at(A,[o,r0*.3],[d1,r0*.55]),[d1,o,V.cross(d1,o)],[r0*1.55,r0*.92*g,r0*1.12],r0*.35);e(at(A,[d1,l1*.58],[f,r0*.36*g]),[d1,f,V.cross(d1,f)],[l1*.3,r0*.62*g,r0*.66],r0*.3);e(at(A,[d1,l1*.52],[f,-r0*.4*g]),[d1,f,V.cross(d1,f)],[l1*.36,r0*.6*g,r0*.68],r0*.35);e(at(M,[d2,l2*.24],[o2,r1*.35]),[d2,o2,V.cross(d2,o2)],[l2*.3,r1*.75*g,r1*.8],r1*.4);e(at(M,[d2,l2*.24],[o2,-r1*.35]),[d2,o2,V.cross(d2,o2)],[l2*.28,r1*.7*g,r1*.78],r1*.4);}
   if(!arm&&k){e(at(A,[d1,l1*.52],[f,r0*.4]),[d1,f,V.cross(d1,f)],[l1*.42,r0*.5*g,r0*.6],r0*.35);for(const s of[1,-1])e(at(M,[d1,-l1*.13],[f,r1*.5],[[1,0,0],s*r1*.55]),[d1,f,V.cross(d1,f)],[l1*.13,r1*.42*g,r1*.42],r1*.35);for(const s of[1,-1])e(at(M,[d2,l2*(s>0?.27:.32)],[f2,-r1*.5*g],[[1,0,0],s*r1*.36]),[d2,f2,V.cross(d2,f2)],[l2*.25,r1*.62*g,r1*.52],r1*.4);}
   if(bones){if(arm)L.push([cone(at(M,[f,-r1*.55]),at(M,[f,-r1*.6],[d1,r1*.1]),r1*.42,r1*.4),r1*.4]);else L.push([ell(at(M,[f,r1*.72]),[r1*.5,r1*.32,r1*.6]),r1*.3]);}}
  const N=L.map(([f,k])=>[f,k]);return(x,y,z)=>{let d=b.f(x,y,z);if(d>sp*.35)return d-sp*.12;for(const[f,k]of N)d=smin(d,f(x,y,z),k);for(const c of C)d+=c(x,y,z);return d;};}
// foot({ankle, heading, length, r}): heel, arch, ball and five toes that are apart. ankle = joint, heading = degrees outwards (left +, right -). -> {f, box, nails:[{at, dir, w}]}
export function foot({ankle,heading=10,length,r,right=ankle[0]<0}){const a=heading*Math.PI/180*(right?-1:1),X=[Math.cos(a)*(right?-1:1),Math.sin(a)*(right?-1:1),0],D=[Math.sin(a),-Math.cos(a),0],l=length,w=(fwd,out,z)=>[ankle[0]+D[0]*fwd*l+X[0]*out*l,ankle[1]+D[1]*fwd*l+X[1]*out*l,z*l],h=ankle[2]/l; // out = towards the little toe
  const b=[[cone([...ankle],w(-.04,0,.17),r,.105*l),.05],[ell(w(-.13,0,.1),[.115*l,.12*l,.1*l]),.05],[cone(w(.0,.01,.17),w(.36,-.03,.085),.1*l,.075*l),.06],[cone(w(-.1,.045,.07),w(.36,.09,.055),.065*l,.055*l),.05],[ell(w(.43,-.075,.06),[.085*l,.085*l,.058*l]),.05],[ell(w(.4,.075,.05),[.075*l,.08*l,.05*l]),.05],[ell(w(-.03,-.095,.27),[.035*l,.04*l,.035*l]),.03],[ell(w(-.05,.095,.24),[.035*l,.04*l,.035*l]),.03]];
  const toes=[[.45,-.105,.7,-.1,.052],[.46,-.035,.72,-.02,.036],[.45,.022,.685,.04,.034],[.43,.072,.64,.092,.032],[.4,.118,.585,.142,.03]].map(([y,x,y1,x1,q])=>{const A=w(y,x,q+.012),M=w((y+y1)/2,(x+x1)/2,q*1.25+.012),E=w(y1,x1,q*.95);return{f:[cone(A,M,q*l,q*.92*l),cone(M,E,q*.92*l,q*.95*l)],E,q};});
  const f=(x,y,z)=>{let d=9;for(const[g,k]of b)d=d===9?g(x,y,z):smin(d,g(x,y,z),k*l);let t=9;for(const{f:[p,q]}of toes)t=Math.min(t,smin(p(x,y,z),q(x,y,z),.02*l));d=smin(d,t,.022*l);return smax(d,-z+.002,.012*l);},p=w(.2,0,0),R=l*.75;
  return{f,box:[[p[0]-R,p[1]-R,-.01],[p[0]+R,p[1]+R,ankle[2]+r*1.3]],nails:toes.map(({E,q})=>({at:V.add(E,[D[0]*q*l*.45,D[1]*q*l*.45,q*l*.72]),dir:D,w:q*l*.62}))};}
// mantle(clay, {neck:[x,y,z], reach}): walks from the neck over chest, back and shoulders. at(turn, s, lift) = point s metres from the neck, lift above the skin; turn 0 = front, .25 = his left, .5 = back
export function mantle(clay,{neck,reach=.4,na=96,ds=.006}){const ns=Math.ceil(reach/ds),G=[];for(let i=0;i<na;i++){const a=i/na*2*Math.PI,d=[Math.sin(a),-Math.cos(a),0];let o=V.add(neck,V.mul(d,.6)),t=0;let p=[...neck];for(let k=0;k<400&&clay(...p)<0;k++)p=V.add(p,V.mul(d,.002));p=push(clay,p);const row=[p];for(let j=0;j<ns;j++){const n=grad(clay,...p,.012),w=[d[0],d[1],-.55],t=V.norm(V.sub(w,V.mul(n,V.dot(w,n))));p=push(clay,V.add(p,V.mul(t,ds)));row.push(p);}G.push(row);}
  for(let k=0;k<6;k++)for(let j=0;j<=ns;j++){const c=G.map(r=>r[j]);for(let i=0;i<na;i++)G[i][j]=V.add(V.mul(c[i],.5),V.mul(V.add(c[(i+1)%na],c[(i+na-1)%na]),.25));}
  const at=(u,s,lift=0)=>{const A=((u%1)+1)%1*na,i=Math.floor(A)%na,t=A-Math.floor(A),S=clamp(s/ds,0,ns-1e-6),j=Math.floor(S),v=S-j,q=V.mix(V.mix(G[i][j],G[(i+1)%na][j],t),V.mix(G[i][j+1],G[(i+1)%na][j+1],t),v),n=grad(clay,...q,.015);const p=V.add(q,V.mul(n,lift));return clay(...p)<lift*.8?push(clay,p,lift):p;};return{at,reach};}
// collar(bag, M, {from, to, th, col}): a closed ring that lies on chest, shoulders and back. from and to in metres from the neck, numbers or functions of the turn, so an edge can be pointed or scalloped
export function collar(bag,M,{from,to,th=.012,lift=.004,rim=.35,col,nu=160,nv=14}){const F=typeof from==='function'?from:()=>from,T=typeof to==='function'?to:()=>to;const prof=w=>{const v=1-w;return v<.42?[v/.42,1]:v<.5?[1,1-(v-.42)/.08]:v<.92?[1-(v-.5)/.42,0]:[0,(v-.92)/.08];};
  return bag.grid(nu,nv*2,(u,v)=>{const[s,h]=prof(v),e=Math.min(s,1-s)*2;return M.at(u,lerp(F(u),T(u),s),lift+h*th*(1+(e<.22?rim:0)));},(u,v,p)=>{const[s,h]=prof(v);return col(u,s,p);},{closeU:true});}
// gems(M, n, s, lift, turnFrom, turnTo) -> [{at, out}] places in a row on the mantle
export const gems=(M,n,s,lift,a=0,b=1)=>[...Array(n).keys()].map(i=>{const u=lerp(a,b,b-a>=1?i/n:n>1?i/(n-1):.5),S=typeof s==='function'?s(u):s,p=M.at(u,S,lift);return{at:p,out:V.norm(V.sub(M.at(u,S,lift+.02),p)),turn:u};});
// cape(bag, clay, M, {s, open, hem, flare, folds}): lies on the shoulders, then falls in real folds that start small at the top. s = metres from the neck where it leaves the back, open = half the front opening in turns, hem = height of the lower edge
export function cape(bag,clay,M,{start=.03,s=.17,open=.2,hem=.12,flare=.35,folds=9,deep=.05,th=.008,clear=.03,col,nu=130,nv=56,seed=3}){const memo=new Map(),drop=(u)=>{const h=Math.round(u*1e4);if(!memo.has(h))memo.set(h,{p:M.at(u,s,clear*.7),o:V.norm([Math.sin(u*2*Math.PI),-Math.cos(u*2*Math.PI),0])});return memo.get(h);};
  return sheet(bag,(q,v)=>{const u=open+(1-2*open)*q,k=.2;if(v<k)return M.at(u,lerp(start,s,v/k),clear*(.25+.45*v/k));const{p,o}=drop(u),t=(v-k)/(1-k),H=p[2]-hem,ph=folds*2*Math.PI*(q+.03*Math.sin(q*17+seed)),wave=Math.sin(ph)*.72+.28*Math.sin(ph*1.7+seed),amp=deep*sstep(0,.45,t)*(.45+.55*t)*(.75+.5*noise(q*5,seed,1)),out=flare*H*.5*Math.pow(t,1.25)+amp*(wave+.6);let r=[p[0]*(1+.28*flare*t)+o[0]*out,p[1]+o[1]*out*.8,p[2]-H*t-.012*Math.sin(ph)*t];for(let i=0;i<14;i++){const c=clay(...r);if(c>=clear*.8)break;const e=Math.max(.004,(clear*.8-c)*.9);r=[r[0]+o[0]*e*.5,r[1]+e,r[2]];}return r;},th,nu,nv,col);}
```

```js file=dress_test.mjs
import {mesh,smin,hex,Model,Bag,V,lathe,ell} from './kit.mjs';import {figure,body} from './body.mjs';import {muscles,foot,mantle,collar,cape,gems} from './dress.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1),g=figure({height:2.0,heads:7.9,shoulders:2.75,chest:[1.85,1.2],waist:[1.35,.98],hips:[1.5,1.05],belly:.02,neck:[.68,.28],armLength:2.7,upperArm:.62,forearm:.52,wrist:.3,thigh:.98,knee:.6,calf:.66,ankle:.36,crotch:.485,stoop:.05,stance:1.15,armAngle:24});
const b=body(g),bare=muscles(b,{chest:1,belly:.9,back:1,arms:1,legs:1}),L=foot({ankle:b.J['legL.AN'],length:.3,r:.045}),R=foot({ankle:b.J['legR.AN'],length:.3,r:.045}),skin=hex('#6d5560'),gold=hex('#c79a4e'),dark=hex('#2a2224');
M.part('Body','Hide',()=>mesh((x,y,z)=>smin(z<.35?smin(bare(x,y,z),Math.min(L.f(x,y,z),R.f(x,y,z)),.02):bare(x,y,z),9,.01),[b.box[0][0],-.4,-.012],[b.box[1][0],.4,2.02],.0065*Q),()=>skin);
const neck=[0,0,b.J['armL.SH'][2]+.1],K=mantle(bare,{neck,reach:.34});
M.part('Collar','Metal',()=>{const B=new Bag();collar(B,K,{from:.02,to:u=>.13+.035*Math.cos(u*4*Math.PI)+.008*Math.cos(u*24*2*Math.PI),col:(u,s)=>s<.12||s>.86?gold:dark});collar(B,K,{from:.012,to:.055,lift:.018,col:()=>gold});return B.out(true);});
M.part('Gems','Gem',()=>{const B=new Bag();for(const p of gems(K,24,.09,.02))lathe(B,[[.001,-.004],[.011,0],[.008,.006],[.001,.008]],p.at,()=>hex('#a30d16'),{axis:p.out,nu:12,nv:8});return B.out();});
M.part('Cape','Cloth',()=>{const B=new Bag();cape(B,b.f,K,{s:.2,open:.27,hem:.1,start:.06,col:(u,v)=>v>.95||u<.03||u>.97?gold:hex('#7a1420')});return B.out();});
M.done({closeups:[{label:'feet',at:[0,-.1,.1],size:.6,turn:20},{label:'chest',at:[0,-.1,1.4],size:.8,turn:25},{label:'back',at:[0,.1,1.3],size:.9,turn:180}]});
```

```bash file=web.sh
#!/bin/bash
# web.sh <model.mjs> <name> [coarseness 1.5] [more for web.mjs: --max 60000 --keep Head:3]: shapes, .glb, web page and picture sheet, without Baku or Blender
# three.js: put three.module.js and three.core.js (npm package "three", folder build) in vendor/ beside this file, or set THREE=/their/folder. Browser: set CHROME when it is not found.
# Without three.js the page is drawn with plain WebGL. Without a browser you still get the .glb and a sheet drawn by snap.mjs.
# With match entries in the model file it also writes light_match0_raw.png ..., so compare.sh, watch.py (watch.py make web_NAME light ...), colours.py and parts.py work without Baku
# The model file lies beside kit.mjs. Everything is written to web_<name>/ in this folder, whatever folder you call it from: bash /path/web.sh model.mjs NAME 1.5
set -e; H="$(cd "$(dirname "$0")" && pwd)"; M=$1; N=$2; Q=${3:-1.5}; shift; shift; [ $# -gt 0 ] && shift; O="$H/web_$N"
[ -f "$M" ] || M="$H/$(basename "$M")"; [ -f "$M" ] || { echo "web.sh: no model file $(basename "$M") here or in $H"; exit 1; }
[ -f "$(dirname "$M")/kit.mjs" ] || { echo "web.sh: put $M into the toolkit folder $H, beside kit.mjs, because it imports ./kit.mjs"; exit 1; }
mkdir -p "$O"; rm -f "$O"/sheet.png "$O"/light_match*_raw.png; T=${THREE:-$H/vendor}; q=$H; while [ ! -f "$T/three.core.js" ] && [ "$q" != / ]; do for t in "$q"/vendor "$q"/*/vendor "$q"/node_modules/three/build; do [ -f "$t/three.core.js" ] && T=$t && break; done; q=$(dirname "$q"); done; [ -f "$T/three.core.js" ] || { T=; echo "web.sh: NO three.js found, plain WebGL is used: colours are paler. Set THREE=/its/folder"; }
J=${JOBS:-5}; for i in $(seq 0 $((J-1))); do SHARD=$i/$J node "$M" "$O/parts" $Q & P="$P $!"; done; for p in $P; do wait $p || { echo "web.sh: THE BUILD FAILED, the error stands above; the old pictures are removed"; exit 1; }; done; MERGE=1 node "$M" "$O/parts" $Q
node "$H/web.mjs" "$O/parts" "$O/$N" ${T:+"$T"} "$@"
C=$CHROME; for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "$(command -v google-chrome || true)" "$(command -v chromium || true)" "$(command -v chromium-browser || true)"; do [ -z "$C" ] && [ -x "$c" ] && C=$c; done
rm -f "$O/sheet.png"; HA=$(node -e 'const n=4+(JSON.parse(require("fs").readFileSync(process.argv[1])).closeups||[]).length;console.log(Math.max(1200,Math.ceil(n/4)*400))' "$O/parts/parts.json"); if [ -n "$C" ]; then "$C" --headless=new --user-data-dir="$O/browser" --no-first-run --screenshot="$O/sheet.png" --window-size=1600,${HEIGHT:-$HA} --virtual-time-budget=15000 "file://$O/$N.html#sheet" >"$O/browser.log" 2>&1 || true; fi
[ -s "$O/sheet.png" ] || node "$H/snap.mjs" "$O/$N.glb" "$O/sheet.png" $(node -e 'for(const c of JSON.parse(require("fs").readFileSync(process.argv[1])).closeups)console.log([...c.at,c.size,c.turn||0].join(","))' "$O/parts/parts.json")
if grep -q '"match":\[{' "$O/parts/parts.json"; then node "$H/snap.mjs" "$O/$N.glb" "$O/light" --match "$O/parts/parts.json"; ln -sfn parts "$O/parts_light"; fi
ls "$O/$N".* "$O/sheet.png"
```

```js file=web.mjs
// web.mjs: the model without Baku or Blender. Writes a coloured .glb and a web page (three.js, or plain WebGL when three.js is missing) that opens with a double click and can be turned with the mouse.
// 1) node model.mjs out/parts 2      shapes; a larger last number = coarser and fewer triangles (1 full, 1.5 draft, 2 to 4 for a light game model)
// 2) node web.mjs out/parts out/model [folder with three.module.js and three.core.js] [--max 60000] [--keep Head:3,Hands:2]     --max: triangles for the whole model, --keep: parts that get 3 or 2 times their share
//    -> out/model.glb, and out/model.html: with three.js when the folder is given, else with plain WebGL
//    CLOSE="x,y,z,size,turn x,y,z,size,turn" adds close-ups to it.  Instead of out/parts you may give any finished .glb with point colours: node web.mjs other.glb out/view vendor     (its pictures and page, nothing else is changed)
//    model.html#sheet shows front, three quarter, side, back and every close-up at once: photograph it with  chrome --headless=new --screenshot=sheet.png --window-size=1600,1300 --virtual-time-budget=20000 file:///.../model.html#sheet
import fs from 'fs';import path from 'path';import {lighten} from './light.mjs';
const V=process.argv.slice(2),opt=k=>{const i=V.indexOf(k);return i<0?'':V.splice(i,2)[1];},MAX=+opt('--max'),KEEP=Object.fromEntries(opt('--keep').split(',').filter(Boolean).map(s=>s.split(':'))),[D,O,T3]=V;if(!O){console.log(fs.readFileSync(process.argv[1],'utf8').split('\nimport fs')[0]);process.exit(1);}
const glb=f=>{const d=fs.readFileSync(f),l=d.readUInt32LE(12),J=JSON.parse(d.subarray(20,20+l)),b=d.subarray(28+l),A=i=>{const a=J.accessors[i],v=J.bufferViews[a.bufferView],k={SCALAR:1,VEC2:2,VEC3:3,VEC4:4}[a.type],[w,g]={5121:[1,'readUInt8'],5123:[2,'readUInt16LE'],5125:[4,'readUInt32LE'],5126:[4,'readFloatLE']}[a.componentType],o=(v.byteOffset||0)+(a.byteOffset||0),s=v.byteStride||w*k,m=k<2||w===4?1:w===1?255:65535,r=[];for(let i=0;i<a.count;i++)for(let c=0;c<k;c++)r.push(b[g](o+i*s+c*w)/m);return[r,k];},lo=[9e9,9e9,9e9],hi=[-9e9,-9e9,-9e9],P=[];
 for(const n of J.nodes){if(n.mesh===undefined)continue;if(n.matrix||n.rotation||n.scale||n.translation)console.error(n.name+' is moved by its node: apply that first, it is shown at its raw place');for(const p of J.meshes[n.mesh].primitives){const[v]=A(p.attributes.POSITION),M=(J.materials||[])[p.material]||{},f=M.pbrMetallicRoughness||{},w=f.baseColorFactor||[1,1,1],[c,k]=p.attributes.COLOR_0!==undefined?A(p.attributes.COLOR_0):[null,0],C=new Uint8Array(v.length/3*4);for(let i=0;i<v.length/3;i++){for(let j=0;j<3;j++)C[i*4+j]=Math.round(255*Math.min(1,w[j]*(c?c[i*k+j]:1)));C[i*4+3]=255;const q=[v[i*3],-v[i*3+2],v[i*3+1]];for(let j=0;j<3;j++){lo[j]=Math.min(lo[j],q[j]);hi[j]=Math.max(hi[j],q[j]);}}
  const glow=(M.emissiveFactor||[0]).some(x=>x>0)||M.name==='Glow';let m=M.name in MAT?M.name:'G'+P.length;if(!(m in MAT))MAT[m]=[f.roughnessFactor??1,f.metallicFactor??1,glow?1.2:0];P.push({name:n.name||'part',mat:m,q:new Float32Array(v),C,X:new Uint32Array(p.indices!==undefined?A(p.indices)[0]:v.keys())});}}
 return{lo,hi,P,closeups:(process.env.CLOSE||'').split(' ').filter(Boolean).map((s,i)=>{const[x,y,z,size,turn]=s.split(',').map(Number);return{label:'close '+(i+1),at:[x,y,z],size,turn};})};};
const LOWSHINE={Skin:.35,Hair:.8}; // painted dark hair on skin must not shine grey in any viewer
const MAT={Hide:[.55,0],Hair:[.72,0],Skin:[.7,0],Fur:[.75,0],Eye:[.08,0],Cloth:[.9,0],Leather:[.55,0],Shell:[.35,0],Wood:[.6,0],Metal:[.32,1],Iron:[.48,.85],Stone:[.9,0],Clay:[.8,0],Leaf:[.6,0],Gem:[.06,0],Glow:[.6,0,1.6],Paint:[.45,0]};
const OWN=!D.endsWith('.glb'),I=OWN?JSON.parse(fs.readFileSync(D+'/parts.json')):glb(D),rd=(p,k,T)=>{const b=fs.readFileSync(`${D}/${p}.${k}`);return new T(b.buffer.slice(b.byteOffset,b.byteOffset+b.byteLength));};
// roughness, metal, extra: the web cousins of the Baku materials. No light inside the skin and no real mirrors, so skin gets a warm sheen and metal a painted room
const turned=!OWN?I.P:I.parts.map(p=>{const v=rd(p.name,'p',Float32Array),f=rd(p.name,'f',Int32Array),s=rd(p.name,'s',Int32Array),c=rd(p.name,'c',Float32Array),n=v.length/3,t=[];let o=0;
  const L=(a,b)=>(v[a*3]-v[b*3])**2+(v[a*3+1]-v[b*3+1])**2+(v[a*3+2]-v[b*3+2])**2,tri=(a,b,d)=>{if(L(a,b)>1e-14&&L(b,d)>1e-14&&L(a,d)>1e-14)t.push(a,b,d);};
  for(const k of s){const[a,b,d,e]=[f[o],f[o+1],f[o+2],f[o+3]];o+=k;if(k===3)tri(a,b,d);else if(L(a,d)<=L(b,e)){tri(a,b,d);tri(a,d,e);}else{tri(a,b,e);tri(b,d,e);}} // the shorter diagonal
  const q=new Float32Array(n*3),C=new Uint8Array(n*4),X=new Uint32Array(t);for(let i=0;i<n;i++){q[i*3]=v[i*3];q[i*3+1]=v[i*3+2];q[i*3+2]=-v[i*3+1];for(let k=0;k<3;k++)C[i*4+k]=Math.round(255*Math.min(1,Math.max(0,c[i*4+k])));C[i*4+3]=255;} // Z up -> Y up, front to +Z
  return{name:p.name,mat:p.mat,q,C,X};});
// every loose piece is looked at from 26 sides. Seen mostly from behind: turned round. A thin sheet seen from both sides: drawn on both sides (doubleSided), or a game engine shows a hole there
{const N0=turned.reduce((a,p)=>a+p.q.length/3,0),L=new Int32Array(N0).map((_,i)=>i),same=L.slice(),root=a=>{while(L[a]!==a){L[a]=L[L[a]];a=L[a];}return a;},key=new Map();let o=0;const at=[];
 for(const p of turned){at.push(o);key.clear();for(let i=0;i<p.q.length/3;i++){const k=Math.round(p.q[i*3]*2e4)+','+Math.round(p.q[i*3+1]*2e4)+','+Math.round(p.q[i*3+2]*2e4);if(key.has(k)){same[o+i]=key.get(k);L[root(o+i)]=root(key.get(k));}else key.set(k,o+i);}for(let i=0;i<p.X.length;i+=3){const a=root(o+p.X[i]);L[root(o+p.X[i+1])]=a;L[root(o+p.X[i+2])]=root(a);}o+=p.q.length/3;}
 const R=300,lo=[I.lo[0],I.lo[2],-I.hi[1]],hi=[I.hi[0],I.hi[2],-I.lo[1]],m=lo.map((v,i)=>(v+hi[i])/2),k=R/(Math.hypot(...hi.map((v,i)=>v-lo[i]))*1.02),z=new Float32Array(R*R),who=new Int32Array(R*R),front={},behind={};
 for(let dx=-1;dx<2;dx++)for(let dy=-1;dy<2;dy++)for(let dz=-1;dz<2;dz++){if(!dx&&!dy&&!dz)continue;const l=Math.hypot(dx,dy,dz),d=[dx/l,dy/l,dz/l],e=Math.abs(d[1])>.9?[1,0,0]:[0,1,0],u0=[e[1]*d[2]-e[2]*d[1],e[2]*d[0]-e[0]*d[2],e[0]*d[1]-e[1]*d[0]],lu=Math.hypot(...u0),u=u0.map(v=>v/lu),v=[d[1]*u[2]-d[2]*u[1],d[2]*u[0]-d[0]*u[2],d[0]*u[1]-d[1]*u[0]];z.fill(-1e9);who.fill(0);
  turned.forEach((p,pi)=>{const q=p.q,Y=new Float32Array(q.length);for(let i=0;i<q.length;i+=3){const a=q[i]-m[0],b=q[i+1]-m[1],c=q[i+2]-m[2];Y[i]=R/2+k*(a*u[0]+b*u[1]+c*u[2]);Y[i+1]=R/2+k*(a*v[0]+b*v[1]+c*v[2]);Y[i+2]=a*d[0]+b*d[1]+c*d[2];}
   for(let i=0;i<p.X.length;i+=3){const[a,b,c]=[p.X[i]*3,p.X[i+1]*3,p.X[i+2]*3],ar=(Y[b]-Y[a])*(Y[c+1]-Y[a+1])-(Y[c]-Y[a])*(Y[b+1]-Y[a+1]);if(Math.abs(ar)<1e-9)continue;const id=(ar>0?1:-1)*(root(at[pi]+p.X[i])+1);
    for(let y=Math.max(0,Math.ceil(Math.min(Y[a+1],Y[b+1],Y[c+1])));y<=Math.min(R-1,Math.max(Y[a+1],Y[b+1],Y[c+1]));y++)for(let x=Math.max(0,Math.ceil(Math.min(Y[a],Y[b],Y[c])));x<=Math.min(R-1,Math.max(Y[a],Y[b],Y[c]));x++){const s=((Y[b]-x)*(Y[c+1]-y)-(Y[c]-x)*(Y[b+1]-y))/ar,t=((Y[c]-x)*(Y[a+1]-y)-(Y[a]-x)*(Y[c+1]-y))/ar;if(s<0||t<0||s+t>1)continue;const h=s*Y[a+2]+t*Y[b+2]+(1-s-t)*Y[c+2],j=y*R+x;if(h>z[j]){z[j]=h;who[j]=id;}}}});
  for(const w of who)if(w)(w>0?front:behind)[Math.abs(w)-1]=((w>0?front:behind)[Math.abs(w)-1]||0)+1;}
 const sure=(p,pi,r)=>{let vol=0;const E=new Map(),q=p.q;for(let i=0;i<p.X.length;i+=3){if(root(at[pi]+p.X[i])!==r)continue;const t=[p.X[i],p.X[i+1],p.X[i+2]],[a,b,c]=t.map(j=>[q[j*3]-m[0],q[j*3+1]-m[1],q[j*3+2]-m[2]]);vol+=a[0]*(b[1]*c[2]-b[2]*c[1])+a[1]*(b[2]*c[0]-b[0]*c[2])+a[2]*(b[0]*c[1]-b[1]*c[0]);for(let j=0;j<3;j++){const x=same[at[pi]+t[j]],y=same[at[pi]+t[(j+1)%3]],e=x<y?x+'_'+y:y+'_'+x;E.set(e,(E.get(e)||0)+1);}}for(const n of E.values())if(n&1)return 0;return vol;}; // a closed piece knows its outside by its volume
 const note=[],known=new Map();turned.forEach((p,pi)=>{let f=0,b=0,n=0;const flip=new Set();for(let i=0;i<p.X.length;i+=3){const r=root(at[pi]+p.X[i]),F=front[r]||0,B=behind[r]||0;if(B>F){if(!known.has(r))known.set(r,sure(p,pi,r));if(known.get(r)>0)continue;flip.add(r);const s=p.X[i+1];p.X[i+1]=p.X[i+2];p.X[i+2]=s;n++;}}
  const mine=new Set();for(let i=0;i<p.X.length;i+=3)mine.add(root(at[pi]+p.X[i]));for(const r of mine){const F=front[r]||0,B=behind[r]||0;f+=Math.max(F,B);b+=Math.min(F,B);}p.two=b>.04*(f+b);if(n)note.push(`${p.name}: ${flip.size} pieces turned round`);if(p.two)note.push(`${p.name}: seen from both sides`);});if(note.length)console.log('surfaces: '+note.join('; '));}
if(MAX){let w=turned.map(p=>p.X.length/3),k=turned.map((p,i)=>w[i]*(+KEEP[p.name]||1)),sum=k.reduce((a,b)=>a+b),give=k.map((v,i)=>Math.min(w[i],Math.max(60,v/sum*MAX)));turned.forEach((p,i)=>{if(give[i]<w[i])Object.assign(p,lighten(p,Math.floor(give[i])),{two:p.two});});}
const P=turned.map(({name,mat,q,C,X,two})=>{const n=q.length/3,N=new Float32Array(n*3);
  for(let i=0;i<X.length;i+=3){const[a,b,d]=[X[i]*3,X[i+1]*3,X[i+2]*3],u=[q[b]-q[a],q[b+1]-q[a+1],q[b+2]-q[a+2]],w=[q[d]-q[a],q[d+1]-q[a+1],q[d+2]-q[a+2]],m=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]];for(const j of[a,b,d])for(let k=0;k<3;k++)N[j+k]+=m[k];}
  for(let i=0;i<n;i++){const l=Math.hypot(N[i*3],N[i*3+1],N[i*3+2]);if(l>0)for(let k=0;k<3;k++)N[i*3+k]/=l;else N[i*3+1]=1;}
  return{name,mat,q,N,C,X,two};});
const tris=P.reduce((a,p)=>a+p.X.length/3,0),bufs=[],J={asset:{version:'2.0',generator:'web.mjs'},scene:0,scenes:[{nodes:P.map((_,i)=>i)}],nodes:[],meshes:[],materials:[],accessors:[],bufferViews:[]};let off=0;
const acc=(a,ct,type,target,x={})=>{const b=Buffer.from(a.buffer,a.byteOffset,a.byteLength);J.bufferViews.push({buffer:0,byteOffset:off,byteLength:b.length,target});J.accessors.push({bufferView:J.bufferViews.length-1,componentType:ct,count:a.length/{SCALAR:1,VEC3:3,VEC4:4}[type],type,...x});bufs.push(b);off+=b.length;return J.accessors.length-1;},ids={};
P.forEach((p,i)=>{const mk=p.mat+(p.two?'2':'');if(!(mk in ids)){const m=MAT[p.mat];if(!m)throw new Error('no material '+p.mat);ids[mk]=J.materials.length;J.materials.push({name:p.mat,...(p.two?{doubleSided:true}:{}),pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:m[1],roughnessFactor:m[0]},...(LOWSHINE[p.mat]?{extensions:{KHR_materials_specular:{specularFactor:LOWSHINE[p.mat]}}}:{})});if(LOWSHINE[p.mat])J.extensionsUsed=['KHR_materials_specular'];}
  const lo=[9e9,9e9,9e9],hi=[-9e9,-9e9,-9e9];for(let k=0;k<p.q.length;k++){lo[k%3]=Math.min(lo[k%3],p.q[k]);hi[k%3]=Math.max(hi[k%3],p.q[k]);}
  J.nodes.push({name:p.name,mesh:i});J.meshes.push({name:p.name,primitives:[{attributes:{POSITION:acc(p.q,5126,'VEC3',34962,{min:lo,max:hi}),NORMAL:acc(p.N,5126,'VEC3',34962),COLOR_0:acc(p.C,5121,'VEC4',34962,{normalized:true})},indices:acc(p.X,5125,'SCALAR',34963),material:ids[mk]}]});});
J.buffers=[{byteLength:off}];let js=Buffer.from(JSON.stringify(J));js=Buffer.concat([js,Buffer.alloc((4-js.length%4)%4,32)]);const h=Buffer.alloc(20),g=Buffer.alloc(8);h.write('glTF',0);h.writeUInt32LE(2,4);h.writeUInt32LE(28+js.length+off,8);h.writeUInt32LE(js.length,12);h.write('JSON',16);g.writeUInt32LE(off,0);g.write('BIN\0',4);
fs.mkdirSync(path.dirname(path.resolve(O)),{recursive:true});fs.writeFileSync(O+'.glb',Buffer.concat([h,js,g,...bufs]));console.log(`${O}.glb  ${tris} triangles  ${(fs.statSync(O+'.glb').size/1e6).toFixed(1)} MB`);
// plain WebGL2, no library: the third way, for places without Baku and without three.js. Same camera, same light directions, one shadow, simpler metal
const bare=(_,DATA,lo,hi,closeups)=>{const dec=(s,T)=>{const b=atob(s),u=new Uint8Array(b.length);for(let i=0;i<b.length;i++)u[i]=b.charCodeAt(i);return new T(u.buffer);},cv=document.createElement('canvas'),g=cv.getContext('webgl2',{antialias:true,preserveDrawingBuffer:true});document.body.append(cv);if(!g){document.title='no WebGL2';return;}
 const H=hi[2]-lo[2],mid=(lo[2]+hi[2])/2,W=Math.max(H,2*Math.max(-lo[0],hi[0],-lo[1],hi[1])/1.05),nm=v=>{const l=Math.hypot(...v);return v.map(x=>x/l);},cr=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],dt=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
 const prog=(v,f)=>{const p=g.createProgram();for(const[t,s]of[[g.VERTEX_SHADER,v],[g.FRAGMENT_SHADER,f]]){const o=g.createShader(t);g.shaderSource(o,'#version 300 es\nprecision highp float;'+s);g.compileShader(o);if(!g.getShaderParameter(o,g.COMPILE_STATUS))throw new Error(g.getShaderInfoLog(o));g.attachShader(p,o);}g.bindAttribLocation(p,0,'p');g.bindAttribLocation(p,1,'n');g.bindAttribLocation(p,2,'c');g.linkProgram(p);return p;};
 const A=prog('in vec3 p,n;in vec4 c;uniform mat4 M,L;out vec3 P,N,C;out vec4 Q;void main(){P=p;N=n;C=c.rgb;Q=L*vec4(p,1.);gl_Position=M*vec4(p,1.);}',`in vec3 P,N,C;in vec4 Q;uniform vec3 E,m;uniform float h;uniform highp sampler2DShadow S;out vec4 o;
  vec3 room(vec3 d){return mix(vec3(.10,.09,.08),vec3(.55,.6,.7),smoothstep(-.4,1.,d.y))+vec3(2.4,2.1,1.6)*smoothstep(.72,.95,dot(d,normalize(vec3(-.6,.6,.6))))+vec3(1.6,1.1,.7)*smoothstep(.8,.97,dot(d,normalize(vec3(.5,.4,-.8))));}
  void main(){vec3 n=normalize(N),v=normalize(E-P),c=C;if(!gl_FrontFacing)n=-n;float r=m.x,k=m.y,s=0.;vec3 q=Q.xyz/Q.w*.5+.5;for(int x=-1;x<2;x++)for(int y=-1;y<2;y++)s+=texture(S,vec3(q.xy+vec2(x,y)/1800.,q.z-.0025));s/=9.;
  vec3 a=vec3(0.),b=vec3(0.),F=mix(vec3(.04),c,k);float e=mix(180.,6.,sqrt(r));for(int i=0;i<3;i++){vec3 l=normalize(i==0?vec3(-1.2,1.4,2.):i==1?vec3(2.,.5,1.4):vec3(1.3,1.1,-1.8)),u=i==0?vec3(2.6,2.3,1.9)*s:i==1?vec3(.5,.57,.7):vec3(2.2,1.6,1.);float d=max(dot(n,l),0.);a+=u*d/3.14;b+=u*d*pow(max(dot(n,normalize(l+v)),0.),e)*(e+8.)/25.;}
  float f=pow(1.-max(dot(n,v),0.),5.);vec3 z=c*(1.-k)*(a+.32*mix(vec3(.5,.42,.36),vec3(.8,.86,1.),n.y*.5+.5))+F*b+(F+(1.-F)*f*(1.-r)*.6)*room(reflect(-v,n))*mix(.9,.25,r);if(m.z>0.)z=c*m.z;z*=.95;z=(z*(2.51*z+.03))/(z*(2.43*z+.59)+.14);o=vec4(pow(clamp(z,0.,1.),vec3(1./2.2)),1.);}`),B=prog('in vec3 p;uniform mat4 M;void main(){gl_Position=M*vec4(p,1.);}','out vec4 o;void main(){o=vec4(1.);}');
 const buf=(i,a,n,t,z)=>{g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ARRAY_BUFFER,a,g.STATIC_DRAW);g.enableVertexAttribArray(i);g.vertexAttribPointer(i,n,t,z,0,0);},mk=(q,N,C,X,m,two)=>{const va=g.createVertexArray();g.bindVertexArray(va);buf(0,q,3,g.FLOAT,false);buf(1,N,3,g.FLOAT,false);buf(2,C,4,g.UNSIGNED_BYTE,true);g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ELEMENT_ARRAY_BUFFER,X,g.STATIC_DRAW);return{va,n:X.length,m,two};};
 const O=DATA.map(p=>mk(dec(p.q,Float32Array),dec(p.N,Float32Array),dec(p.C,Uint8Array),dec(p.X,Uint32Array),p.m,p.two)),f=H*4,y=lo[2]-.001*H;O.push(mk(new Float32Array([-f,y,-f,-f,y,f,f,y,f,f,y,-f]),new Float32Array([0,1,0,0,1,0,0,1,0,0,1,0]),new Uint8Array(Array(4).fill([11,9,8,255]).flat()),new Uint32Array([0,1,2,0,2,3]),[.95,0,0],1));
 const view=(e,a)=>{const z=nm(e.map((v,i)=>v-a[i])),x=nm(cr([0,1,0],z)),y=cr(z,x);return[x[0],y[0],z[0],0,x[1],y[1],z[1],0,x[2],y[2],z[2],0,-dt(x,e),-dt(y,e),-dt(z,e),1];},mul=(a,b)=>{const o=[];for(let c=0;c<4;c++)for(let r=0;r<4;r++)o.push(a[r]*b[c*4]+a[4+r]*b[c*4+1]+a[8+r]*b[c*4+2]+a[12+r]*b[c*4+3]);return o;};
 const s=W*.95,ld=nm([-1.2,1.4,2]),L=mul([1/s,0,0,0,0,1/s,0,0,0,0,-1/(3*s),0,0,0,-1,1],view(ld.map((v,i)=>v*s*3+[0,mid,0][i]),[0,mid,0])),T=g.createTexture(),fb=g.createFramebuffer(),Z=2048;g.bindTexture(g.TEXTURE_2D,T);g.texStorage2D(g.TEXTURE_2D,1,g.DEPTH_COMPONENT24,Z,Z);for(const[k,v]of[[g.TEXTURE_COMPARE_MODE,g.COMPARE_REF_TO_TEXTURE],[g.TEXTURE_MIN_FILTER,g.LINEAR],[g.TEXTURE_MAG_FILTER,g.LINEAR],[g.TEXTURE_WRAP_S,g.CLAMP_TO_EDGE],[g.TEXTURE_WRAP_T,g.CLAMP_TO_EDGE]])g.texParameteri(g.TEXTURE_2D,k,v);
 g.enable(g.DEPTH_TEST);g.bindFramebuffer(g.FRAMEBUFFER,fb);g.framebufferTexture2D(g.FRAMEBUFFER,g.DEPTH_ATTACHMENT,g.TEXTURE_2D,T,0);g.drawBuffers([g.NONE]);g.viewport(0,0,Z,Z);g.clear(g.DEPTH_BUFFER_BIT);g.useProgram(B);g.uniformMatrix4fv(g.getUniformLocation(B,'M'),false,L);for(const o of O){g.bindVertexArray(o.va);g.drawElements(g.TRIANGLES,o.n,g.UNSIGNED_INT,0);}g.bindFramebuffer(g.FRAMEBUFFER,null);
 const U=n=>g.getUniformLocation(A,n),shot=(x,y,w,h,turn,at,size,up)=>{const a=turn*Math.PI/180,d=size/2/Math.tan(5.5*Math.PI/180),e=[at[0]+Math.sin(a)*d,at[1]+d*up,at[2]+Math.cos(a)*d],n=d*.05,f=d+H*12,t=1/Math.tan(5.5*Math.PI/180);g.viewport(x,y,w,h);g.scissor(x,y,w,h);g.enable(g.SCISSOR_TEST);g.clearColor(.29,.27,.25,1);g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);g.useProgram(A);g.uniformMatrix4fv(U('M'),false,mul([t*h/w,0,0,0,0,t,0,0,0,0,(f+n)/(n-f),-1,0,0,2*f*n/(n-f),0],view(e,at)));g.uniformMatrix4fv(U('L'),false,L);g.uniform3fv(U('E'),e);
  for(const o of O){if(o.two)g.disable(g.CULL_FACE);else g.enable(g.CULL_FACE);g.uniform3fv(U('m'),o.m.slice(0,3).concat([0,0,0]).slice(0,3));g.bindVertexArray(o.va);g.drawElements(g.TRIANGLES,o.n,g.UNSIGNED_INT,0);}},D=Math.min(2,devicePixelRatio),fit=()=>{cv.width=innerWidth*D;cv.height=innerHeight*D;cv.style.width=innerWidth+'px';};fit();
 if(location.hash==='#sheet'){const v=[[0,'front'],[-32,'three quarter'],[-90,'side'],[180,'back']].map(([t,n])=>[t,[0,mid,0],W*1.1,.08,n]).concat(closeups.map(c=>[-(c.turn||0),[c.at[0],c.at[2],-c.at[1]],c.size*1.15,c.high??.12,c.label])),n=Math.min(4,v.length),rows=Math.ceil(v.length/n),w=Math.floor(cv.width/n),h=Math.floor(cv.height/rows);v.forEach(([t,a,s,u,l],i)=>{const r=Math.floor(i/n);shot((i%n)*w,cv.height-(r+1)*h,w,h,t,a,s*Math.max(1,h/w),u);const d=document.createElement('b');d.textContent=l;d.style.cssText=`left:${(i%n)*w/D+6}px;top:${r*h/D+4}px`;document.body.append(d);});document.title='ready';return;}
 let a=-20,u=.1,z=1.15,down=0;const draw=()=>shot(0,0,cv.width,cv.height,a,[0,mid,0],W*z*Math.max(1,cv.height/cv.width),u);addEventListener('resize',()=>{fit();draw();});cv.style.touchAction='none';addEventListener('pointerdown',()=>down=1);addEventListener('pointerup',()=>down=0);addEventListener('pointermove',e=>{if(down){a-=e.movementX*.4;u=Math.max(-.15,Math.min(1.5,u+e.movementY*.005));draw();}});addEventListener('wheel',e=>{z=Math.max(.15,Math.min(3,z*(1+e.deltaY*.001)));draw();});draw();document.title='ready';};
{const uri=s=>'data:text/javascript;base64,'+Buffer.from(s).toString('base64'),core=T3&&uri(fs.readFileSync(T3+'/three.core.js')),mod=T3&&uri(fs.readFileSync(T3+'/three.module.js','utf8').replaceAll(/(['"])\.\/three\.core\.js\1/g,JSON.stringify(core)));
 const b64=a=>Buffer.from(a.buffer,a.byteOffset,a.byteLength).toString('base64'),data=P.map(p=>({n:p.name,two:p.two?1:0,m:MAT[p.mat],k:p.mat,q:b64(p.q),N:b64(p.N),C:b64(p.C),X:b64(p.X)}));
 const page=(THREE,DATA,lo,hi,closeups)=>{const dec=(s,T)=>{const b=atob(s),u=new Uint8Array(b.length);for(let i=0;i<b.length;i++)u[i]=b.charCodeAt(i);return new T(u.buffer);},t0=performance.now();
  const R=new THREE.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});R.setPixelRatio(Math.min(2,devicePixelRatio));R.shadowMap.enabled=true;R.shadowMap.type=THREE.PCFSoftShadowMap;R.toneMapping=THREE.NeutralToneMapping??THREE.ACESFilmicToneMapping;R.toneMappingExposure=1.22;document.body.append(R.domElement);
  const S=new THREE.Scene();S.background=new THREE.Color('#4a4540');const H=hi[2]-lo[2],G=new THREE.Group();S.add(G);
  {const e=new THREE.Scene(),box=(c,i,s,p)=>{const m=new THREE.Mesh(new THREE.BoxGeometry(...s),new THREE.MeshBasicMaterial({color:new THREE.Color(c).multiplyScalar(i),side:THREE.DoubleSide}));m.position.set(...p);e.add(m);};box('#66666a',.6,[20,20,20],[0,0,0]);box('#fff0dc',6,[5,3,.2],[-5,6,6]);box('#c8dcff',4,[3,6,.2],[7,2,3]);box('#fff0e0',5,[4,4,.2],[4,4,-8]);box('#ffffff',5,[6,.2,4],[0,9,0]);S.environment=new THREE.PMREMGenerator(R).fromScene(e,.03).texture;S.environmentIntensity=.75;}
  const lamp=(c,i,p,sh)=>{const l=new THREE.DirectionalLight(c,i);l.position.set(...p.map(v=>v*H));l.target.position.set(0,H/2,0);S.add(l,l.target);if(sh){l.castShadow=true;l.shadow.mapSize.set(2048,2048);const k=l.shadow.camera;k.left=k.bottom=-H;k.right=k.top=H;k.near=.01;k.far=H*8;l.shadow.normalBias=H*.004;l.shadow.radius=5;}};lamp('#fff3e6',1.9,[-1.2,1.9,2],1);lamp('#f4efee',1.25,[1.5,1.1,2.2]);lamp('#fff2e4',1.9,[1.3,1.6,-1.8]);
  for(const p of DATA){const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(dec(p.q,Float32Array),3));g.setAttribute('normal',new THREE.BufferAttribute(dec(p.N,Float32Array),3));g.setAttribute('color',new THREE.BufferAttribute(dec(p.C,Uint8Array),4,true));g.setIndex(new THREE.BufferAttribute(dec(p.X,Uint32Array),1));
   const soft=['Skin','Hide','Cloth','Fur'].includes(p.k),m=new THREE.MeshPhysicalMaterial({vertexColors:true,roughness:p.m[0],metalness:p.m[1],specularIntensity:p.k==='Skin'?.35:p.k==='Hair'?.8:1,sheen:soft?.35:0,sheenRoughness:.5,sheenColor:new THREE.Color(p.k==='Cloth'?'#887766':'#aa5544'),clearcoat:['Eye','Gem'].includes(p.k)?1:0,side:p.two?THREE.DoubleSide:THREE.FrontSide});if(p.k==='Skin'||p.k==='Hair')m.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <lights_physical_fragment>','#include <lights_physical_fragment>\nfloat dk=smoothstep(.015,.12,dot(vColor.rgb,vec3(.33)));material.specularColor*=mix(.3,1.,dk);\n#ifdef USE_SHEEN\nmaterial.sheenColor*=dk;\n#endif');};if(p.m[2]){m.emissive=new THREE.Color('#ffffff');m.emissiveIntensity=p.m[2];m.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <emissivemap_fragment>','totalEmissiveRadiance*=vColor.rgb;');};}
   const o=new THREE.Mesh(g,m);o.castShadow=p.k!=='Glow';o.receiveShadow=true;G.add(o);}
  const fl=new THREE.Mesh(new THREE.CircleGeometry(H*4,48),new THREE.MeshStandardMaterial({color:'#3a3632',roughness:.95}));fl.rotation.x=-Math.PI/2;fl.position.y=lo[2]-.001*H;fl.receiveShadow=true;S.add(fl);
  const W=Math.max(hi[2]-lo[2],2*Math.max(-lo[0],hi[0],-lo[1],hi[1])/1.05),cam=new THREE.PerspectiveCamera(11,1,H*.01,H*60),mid=(lo[2]+hi[2])/2,look=(turn,at,size,up)=>{const a=turn*Math.PI/180,d=size/2/Math.tan(5.5*Math.PI/180);cam.position.set(at[0]+Math.sin(a)*d,at[1]+d*up,at[2]+Math.cos(a)*d);cam.lookAt(...at);};
  if(location.hash==='#sheet'){const v=[[0,'front'],[-32,'three quarter'],[-90,'side'],[180,'back']].map(([t,n])=>[t,[0,mid,0],W*1.1,.08,n]).concat(closeups.map(c=>[-(c.turn||0),[c.at[0],c.at[2],-c.at[1]],c.size*1.15,c.high??.12,c.label])),n=Math.min(4,v.length),w=innerWidth/n,rows=Math.ceil(v.length/n),h=innerHeight/rows;R.setSize(innerWidth,innerHeight);R.setScissorTest(true);
   v.forEach(([t,a,s,u,l],i)=>{const x=(i%n)*w,y=innerHeight-(Math.floor(i/n)+1)*h;R.setViewport(x,y,w,h);R.setScissor(x,y,w,h);cam.aspect=w/h;cam.updateProjectionMatrix();look(t,a,s*Math.max(1,h/w),u);R.render(S,cam);const d=document.createElement('b');d.textContent=l;d.style.cssText=`left:${x+6}px;top:${Math.floor(i/n)*h+4}px`;document.body.append(d);});document.title='ready '+Math.round(performance.now()-t0)+' ms';return;}
  let a=-20,u=.1,z=1.15,down=0;const size=()=>{R.setSize(innerWidth,innerHeight);cam.aspect=innerWidth/innerHeight;cam.updateProjectionMatrix();},draw=()=>{look(a,[0,mid,0],W*z*Math.max(1,1/cam.aspect),u);R.render(S,cam);};size();addEventListener('resize',()=>{size();draw();});R.domElement.style.touchAction='none';addEventListener('pointerdown',()=>down=1);addEventListener('pointerup',()=>down=0);addEventListener('pointermove',e=>{if(down){a-=e.movementX*.4;u=Math.max(-.15,Math.min(1.5,u+e.movementY*.005));draw();}});addEventListener('wheel',e=>{z=Math.max(.15,Math.min(3,z*(1+e.deltaY*.001)));draw();});draw();document.title='ready '+Math.round(performance.now()-t0)+' ms';};
 fs.writeFileSync(O+'.html',`<!doctype html><meta charset=utf-8><meta name=viewport content="width=device-width"><title>loading</title><style>body{margin:0;overflow:hidden;background:#222}canvas{display:block}b{position:absolute;color:#ffe;font:13px sans-serif}</style><script type=module>${T3?`import * as THREE from ${JSON.stringify(mod)};(${page})`:`const THREE=0;(${bare})`}(THREE,${JSON.stringify(data)},${JSON.stringify(I.lo)},${JSON.stringify(I.hi)},${JSON.stringify(I.closeups)});</script>`);console.log(O+'.html  drawn with '+(T3?'three.js':'plain WebGL (no three.js folder given)'));}
```

```js file=light.mjs
// light.mjs: fewer triangles with plain Node (no Blender): joins the edges that matter least first, keeps outlines, open borders and colour borders. 1 million triangles take about 20 seconds: start from a coarser model instead (last number of node model.mjs)
// used by web.mjs --max; lighten({q: xyz numbers, C: 4 colour bytes per point, X: corner numbers}, wanted triangles)
export function lighten({q,C,X},want){const n=q.length/3,nt=X.length/3,Q=new Float64Array(n*10),T=Uint32Array.from(X),dead=new Uint8Array(nt),P=Float64Array.from(q),col=Float32Array.from(C),ver=new Uint32Array(n),gone=new Uint8Array(n),at=Array.from({length:n},()=>[]);let left=nt;
 let lo=[9e9,9e9,9e9],hi=[-9e9,-9e9,-9e9];for(let i=0;i<P.length;i++){lo[i%3]=Math.min(lo[i%3],P[i]);hi[i%3]=Math.max(hi[i%3],P[i]);}const S=Math.max(...hi.map((v,i)=>v-lo[i]))||1;for(let i=0;i<P.length;i++)P[i]=(P[i]-lo[i%3])/S;
 const plane=(i,a,b,c,d,w)=>{const o=i*10;[a*a,a*b,a*c,a*d,b*b,b*c,b*d,c*c,c*d,d*d].forEach((v,k)=>Q[o+k]+=v*w);},nor=(a,b,c)=>{const ux=P[b*3]-P[a*3],uy=P[b*3+1]-P[a*3+1],uz=P[b*3+2]-P[a*3+2],vx=P[c*3]-P[a*3],vy=P[c*3+1]-P[a*3+1],vz=P[c*3+2]-P[a*3+2];return[uy*vz-uz*vy,uz*vx-ux*vz,ux*vy-uy*vx];};
 const E=new Map();for(let t=0;t<nt;t++){const v=[T[t*3],T[t*3+1],T[t*3+2]],m=nor(...v),l=Math.hypot(...m);if(l>0){const[a,b,c]=m.map(x=>x/l),d=-(a*P[v[0]*3]+b*P[v[0]*3+1]+c*P[v[0]*3+2]);for(const i of v)plane(i,a,b,c,d,l+1e-9);}for(let k=0;k<3;k++){at[v[k]].push(t);const a=v[k],b=v[(k+1)%3],e=Math.min(a,b)*n+Math.max(a,b);const r=E.get(e);r===undefined?E.set(e,t):E.set(e,-1);}}
 for(const[e,t]of E)if(t>=0){const a=Math.floor(e/n),b=e%n,m=nor(T[t*3],T[t*3+1],T[t*3+2]),u=[0,1,2].map(k=>P[b*3+k]-P[a*3+k]),w=[u[1]*m[2]-u[2]*m[1],u[2]*m[0]-u[0]*m[2],u[0]*m[1]-u[1]*m[0]],l=Math.hypot(...w);if(l>0){const[x,y,z]=w.map(v=>v/l),d=-(x*P[a*3]+y*P[a*3+1]+z*P[a*3+2]),g=(u[0]**2+u[1]**2+u[2]**2)*20;plane(a,x,y,z,d,g);plane(b,x,y,z,d,g);}} // open borders stay
 const cost=(a,b,x,y,z)=>{let s=0;const f=k=>Q[a*10+k]+Q[b*10+k];return f(0)*x*x+2*f(1)*x*y+2*f(2)*x*z+2*f(3)*x+f(4)*y*y+2*f(5)*y*z+2*f(6)*y+f(7)*z*z+2*f(8)*z+f(9);},H=[];
 const push=e=>{let i=H.length;H.push(e);while(i){const p=(i-1)>>1;if(H[p][0]<=e[0])break;H[i]=H[p];i=p;}H[i]=e;},pop=()=>{const r=H[0],e=H.pop();if(H.length){let i=0;for(;;){let c=2*i+1;if(c>=H.length)break;if(c+1<H.length&&H[c+1][0]<H[c][0])c++;if(H[c][0]>=e[0])break;H[i]=H[c];i=c;}H[i]=e;}return r;};
 const offer=(a,b)=>{const A=[P[a*3],P[a*3+1],P[a*3+2]],B=[P[b*3],P[b*3+1],P[b*3+2]],M=A.map((v,k)=>(v+B[k])/2),L=(A[0]-B[0])**2+(A[1]-B[1])**2+(A[2]-B[2])**2,dc=(Math.abs(col[a*4]-col[b*4])+Math.abs(col[a*4+1]-col[b*4+1])+Math.abs(col[a*4+2]-col[b*4+2]))/255;let best=null;for(const[p,t]of[[M,.5],[A,0],[B,1]]){const c=Math.max(0,cost(a,b,...p))+L*L*(.02+dc*dc*3)+1e-14*L;if(!best||c<best[0])best=[c,a,b,ver[a],ver[b],p,t];}push(best);};
 for(const e of E.keys())offer(Math.floor(e/n),e%n);
 while(left>want&&H.length){const[,a,b,va,vb,p,t]=pop();if(gone[a]||gone[b]||ver[a]!==va||ver[b]!==vb)continue;let bad=0;const near=i=>{const s=new Set();for(const f of at[i])if(!dead[f])for(let k=0;k<3;k++)s.add(T[f*3+k]);s.delete(i);return s;},na=near(a),nb=near(b);let c=0;for(const i of na)if(nb.has(i))c++;if(c>2)continue; // would pinch the surface
  for(const[i,o]of[[a,b],[b,a]]){for(const f of at[i]){if(dead[f])continue;const v=[T[f*3],T[f*3+1],T[f*3+2]];if(v.includes(o))continue;const m=nor(...v),s=[P[i*3],P[i*3+1],P[i*3+2]];P[i*3]=p[0];P[i*3+1]=p[1];P[i*3+2]=p[2];const w=nor(...v);P[i*3]=s[0];P[i*3+1]=s[1];P[i*3+2]=s[2];if(m[0]*w[0]+m[1]*w[1]+m[2]*w[2]<.2*Math.hypot(...m)*Math.hypot(...w)){bad=1;break;}}if(bad)break;}if(bad)continue; // would fold over
  for(let k=0;k<3;k++)P[a*3+k]=p[k];for(let k=0;k<3;k++)col[a*4+k]+=(col[b*4+k]-col[a*4+k])*t;for(let k=0;k<10;k++)Q[a*10+k]+=Q[b*10+k];gone[b]=1;ver[a]++;
  for(const f of at[b]){if(dead[f])continue;for(let k=0;k<3;k++)if(T[f*3+k]===b)T[f*3+k]=a;if(T[f*3]===T[f*3+1]||T[f*3+1]===T[f*3+2]||T[f*3]===T[f*3+2]){dead[f]=1;left--;}else at[a].push(f);}at[b]=[];at[a]=at[a].filter(f=>!dead[f]);const s=near(a);for(const i of s){offer(a,i);}}
 const id=new Int32Array(n).fill(-1),p2=[],c2=[],x2=[];for(let t=0;t<nt;t++)if(!dead[t])for(let k=0;k<3;k++){const v=T[t*3+k];if(id[v]<0){id[v]=p2.length/3;for(let j=0;j<3;j++)p2.push(P[v*3+j]*S+lo[j]);c2.push(...[0,1,2].map(j=>Math.round(col[v*4+j])),255);}x2.push(id[v]);}
 return{q:new Float32Array(p2),C:new Uint8Array(c2),X:new Uint32Array(x2)};}
```

```js file=snap.mjs
// snap.mjs: pictures of any .glb with plain Node: no browser, no graphics card, no Blender. Simple light, for judging shape, joints and colour, not materials.
// Bright pink = you see the BACK of a surface: that part is inside out or open there, and a game engine shows a hole.
// node snap.mjs model.glb out/x --match parts.json     the model from the viewpoints of its match entries (sheet), for parts.py: out/x_match0_raw.png ... parts.json lies in the parts folder of the last build
// node snap.mjs model.glb sheet.png ["x,y,z,size,turn,label" ...]     front, three quarter, side, back, then your close-ups. x,y,z in Blender axes as check_all.py prints them (Z up, front -Y), size = width in metres, turn in degrees
import fs from 'fs';import zlib from 'zlib';
const V=process.argv.slice(2),mi=V.indexOf('--match'),MJ=mi<0?null:JSON.parse(fs.readFileSync(V.splice(mi,2)[1])),[F,O,...CL]=V,D=fs.readFileSync(F),jl=D.readUInt32LE(12),J=JSON.parse(D.subarray(20,20+jl)),B=D.subarray(28+jl),S=+process.env.SIZE||420,EVEN=process.env.LIGHT==='even',INK=+process.env.INK||0; // LIGHT=even: soft light from the viewer without shine, as a sheet is drawn; for close.py
const acc=i=>{const a=J.accessors[i],v=J.bufferViews[a.bufferView],k={SCALAR:1,VEC2:2,VEC3:3,VEC4:4}[a.type],[w,g]={5121:[1,'readUInt8'],5123:[2,'readUInt16LE'],5125:[4,'readUInt32LE'],5126:[4,'readFloatLE']}[a.componentType],st=v.byteStride||w*k,o=(v.byteOffset||0)+(a.byteOffset||0),r=new Float64Array(a.count*k),d=a.normalized||a.componentType===5121&&k>1?(w===1?255:65535):1;for(let n=0;n<a.count;n++)for(let c=0;c<k;c++)r[n*k+c]=B[g](o+n*st+c*w)/(a.componentType===5126?1:d);r.k=k;return r;};
const mul=(a,b)=>{const r=Array(16).fill(0);for(let i=0;i<4;i++)for(let j=0;j<4;j++)for(let k=0;k<4;k++)r[j*4+i]+=a[k*4+i]*b[j*4+k];return r;},I4=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],loc=n=>{if(n.matrix)return n.matrix;const[x,y,z,w]=n.rotation||[0,0,0,1],[a,b,c]=n.scale||[1,1,1],t=n.translation||[0,0,0];return[(1-2*(y*y+z*z))*a,2*(x*y+z*w)*a,2*(x*z-y*w)*a,0,2*(x*y-z*w)*b,(1-2*(x*x+z*z))*b,2*(y*z+x*w)*b,0,2*(x*z+y*w)*c,2*(y*z-x*w)*c,(1-2*(x*x+y*y))*c,0,...t,1];};
const P=[],C=[],T=[],G=[],K1=[],NM=[],PN=[];const walk=(i,m)=>{const n=J.nodes[i];m=mul(m,loc(n));if(n.mesh!==undefined)for(const p of J.meshes[n.mesh].primitives){if((p.mode??4)!==4)continue;const q=n.skin!==undefined?I4:m,det=q[0]*(q[5]*q[10]-q[6]*q[9])-q[4]*(q[1]*q[10]-q[2]*q[9])+q[8]*(q[1]*q[6]-q[2]*q[5]),v=acc(p.attributes.POSITION),c=p.attributes.COLOR_0!==undefined?acc(p.attributes.COLOR_0):null,M=(J.materials||[])[p.material]||{},b=M.pbrMetallicRoughness?.baseColorFactor||[1,1,1],e=M.emissiveFactor||[0,0,0],o=P.length/3,ix=p.indices!==undefined?acc(p.indices):null,n3=v.length/3;
   for(let k=0;k<n3;k++){const[x,y,z]=[v[k*3],v[k*3+1],v[k*3+2]];P.push(q[0]*x+q[4]*y+q[8]*z+q[12],q[1]*x+q[5]*y+q[9]*z+q[13],q[2]*x+q[6]*y+q[10]*z+q[14]);for(let j=0;j<3;j++)C.push(Math.min(1,b[j]*(c?c[k*c.k+j]:1)+e[j]*.6));}for(let k=0;k<(ix?ix.length:n3);k++)T.push(o+(ix?ix[k]:k));for(let k=0;k<(ix?ix.length:n3)/3;k++){G.push(M.name==='Glow'||e.some(x=>x>0)?1:0);K1.push(M.doubleSided?0:det<0?-1:1);PN.push(NM.length);}NM.push(n.name||J.meshes[n.mesh].name||'part');}for(const c of n.children||[])walk(c,m);};
for(const r of J.scenes[J.scene||0].nodes)walk(r,I4);
const lo=[9e9,9e9,9e9],hi=[-9e9,-9e9,-9e9],N=new Float64Array(P.length);for(let i=0;i<P.length;i++){lo[i%3]=Math.min(lo[i%3],P[i]);hi[i%3]=Math.max(hi[i%3],P[i]);}
const key=new Map(),W=new Int32Array(P.length/3),E=Math.max(...hi.map((v,i)=>v-lo[i]))*1e-5;for(let i=0;i<W.length;i++){const k=Math.round(P[i*3]/E)+','+Math.round(P[i*3+1]/E)+','+Math.round(P[i*3+2]/E);if(!key.has(k))key.set(k,i);W[i]=key.get(k);}
for(let t=0;t<T.length;t+=3){const[a,b,c]=[T[t]*3,T[t+1]*3,T[t+2]*3],u=[0,1,2].map(k=>P[b+k]-P[a+k]),w=[0,1,2].map(k=>P[c+k]-P[a+k]),n=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]];for(const i of[a,b,c])for(let k=0;k<3;k++)N[W[i/3]*3+k]+=n[k];}
const mid=lo.map((v,i)=>(v+hi[i])/2),full=Math.max(hi[1]-lo[1],2*Math.max(hi[0]-mid[0],hi[2]-mid[2]))*1.08,views=[[...mid,full,0],[...mid,full,-32],[...mid,full,-90],[...mid,full,180],...CL.map(c=>{const[x,y,z,s,t]=c.split(',').map(Number);return[x,z,-y,s||full/4,-(t||0)];})],cols=Math.min(4,views.length),rows=Math.ceil(views.length/cols);
const nrm=v=>{const l=Math.hypot(...v)||1;return v.map(x=>x/l);},L1=nrm([-.6,.8,.75]),L2=nrm([.9,.2,.4]),L3=nrm([.5,.6,-.9]);
const back={};
function draw([cx,cy,cz,size,turn],SW,SH){ // -> SW x SH pixels, red green blue and figure yes/no
 const A=2,R=SW*A,RH=SH*A,z=new Float32Array(R*RH).fill(-1e9),px=new Float32Array(R*RH*3).fill(.09),id=new Int32Array(R*RH).fill(-1),own=new Int32Array(R*RH).fill(-1),a=turn*Math.PI/180,ca=Math.cos(a),sa=Math.sin(a),k=R/size,X=new Float64Array(P.length),K=new Float32Array(P.length);
 for(let i=0;i<P.length;i+=3){const x=P[i]-cx,y=P[i+1]-cy,d=P[i+2]-cz;X[i]=R/2+(x*ca-d*sa)*k;X[i+1]=RH/2-y*k;X[i+2]=x*sa+d*ca;const w=W[i/3]*3,n=nrm([N[w],N[w+1],N[w+2]]),v=[n[0]*ca-n[2]*sa,n[1],n[0]*sa+n[2]*ca],s=v[2]<-.15?-1:1,dot=L=>Math.max(0,s*(v[0]*L[0]+v[1]*L[1]+v[2]*L[2])),l=.2+.08*v[1]+.95*dot(L1)+.16*dot(L2)+.3*dot(L3),sp=Math.pow(dot(nrm([L1[0],L1[1],L1[2]+1])),30)*.18;for(let j=0;j<3;j++)K[i+j]=EVEN?C[i+j]*(.42+.62*Math.abs(v[2])+.1*v[1]+.05*(v[0]<0?-v[0]:0)):C[i+j]*l+sp;}
 for(let t=0;t<T.length;t+=3){const[a,b,c]=[T[t]*3,T[t+1]*3,T[t+2]*3],x0=Math.max(0,Math.floor(Math.min(X[a],X[b],X[c]))),x1=Math.min(R-1,Math.ceil(Math.max(X[a],X[b],X[c]))),y0=Math.max(0,Math.floor(Math.min(X[a+1],X[b+1],X[c+1]))),y1=Math.min(RH-1,Math.ceil(Math.max(X[a+1],X[b+1],X[c+1])));if(x0>x1||y0>y1)continue;const ar=(X[b]-X[a])*(X[c+1]-X[a+1])-(X[c]-X[a])*(X[b+1]-X[a+1]);if(Math.abs(ar)<1e-9)continue;const g=G[t/3],bk=K1[t/3]*ar>0,pn=PN[t/3];
  for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const u=((X[b]-x)*(X[c+1]-y)-(X[c]-x)*(X[b+1]-y))/ar,v=((X[c]-x)*(X[a+1]-y)-(X[a]-x)*(X[c+1]-y))/ar,w=1-u-v;if(u<0||v<0||w<0)continue;const d=u*X[a+2]+v*X[b+2]+w*X[c+2],i=y*R+x;if(d<=z[i])continue;z[i]=d;own[i]=pn;id[i]=bk?pn:-1;for(let j=0;j<3;j++)px[i*3+j]=bk?[1,0,.55][j]:g?C[a+j]*1.1:u*K[a+j]+v*K[b+j]+w*K[c+j];}}
 const e=6*A,occ=(i,x,y)=>{let s=0;const at=(q,p)=>{const X2=Math.round(x+q*e),Y2=Math.round(y+p*e);if(X2<0||Y2<0||X2>=R||Y2>=RH)return 0;const h=z[Y2*R+X2]-z[i];return h>size*.12?0:Math.max(h,-size*.12);};for(const[q,p]of[[1,0],[0,1],[.7,.7],[-.7,.7]])s+=2*Math.min(1,Math.max(0,(at(q,p)+at(-q,-p))/size/.008-.25));return 1-s*.075;}, // corners get darker; both sides are weighed together, so a round surface that only turns away stays even
  ink=(i,x,y)=>{if(!INK)return 1;let k=1;for(const[q,p]of[[1,0],[-1,0],[0,1],[0,-1]]){const X2=x+Math.round(q*INK*A/2),Y2=y+Math.round(p*INK*A/2);if(X2<0||Y2<0||X2>=R||Y2>=RH)continue;const j=Y2*R+X2;if(own[j]!==own[i]||Math.abs(z[j]-z[i])>size*.012)k=.12;}return k;}; // INK=3: a line of 3 pixels round every part and before every step in depth, like the ink of a drawing
 let fig=0,cnt={};for(let i=0;i<z.length;i++)if(z[i]>-1e8){fig++;if(id[i]>=0)cnt[NM[id[i]]]=(cnt[NM[id[i]]]||0)+1;}for(const n in cnt)back[n]=Math.max(back[n]||0,cnt[n]/fig*100);
 const im=Buffer.alloc(SW*SH*4);for(let y=0;y<SH;y++)for(let x=0;x<SW;x++){let on=0;for(let j=0;j<3;j++){let s=0;for(let b=0;b<A;b++)for(let c=0;c<A;c++){const i=(y*A+b)*R+x*A+c,f=z[i]>-1e8;if(!j&&f)on++;s+=px[i*3+j]*(f&&id[i]<0?occ(i,x*A+c,y*A+b)*ink(i,x*A+c,y*A+b):1);}s/=A*A;im[(y*SW+x)*4+j]=255*Math.min(1,Math.max(0,s<.0031?s*12.9:1.055*Math.pow(s,1/2.4)-.055));}im[(y*SW+x)*4+3]=on>=2?255:0;}
 return im;}
const crc=b=>{let c=~0;for(const x of b){c^=x;for(let k=0;k<8;k++)c=c>>>1^(c&1?0xEDB88320:0);}return~c>>>0;},ch=(t,d)=>{const l=Buffer.alloc(4),q=Buffer.concat([Buffer.from(t),d]),e=Buffer.alloc(4);l.writeUInt32BE(d.length);e.writeUInt32BE(crc(q));return Buffer.concat([l,q,e]);};
const png=(f,im,w,h,n)=>{const hd=Buffer.alloc(13);hd.writeUInt32BE(w,0);hd.writeUInt32BE(h,4);hd[8]=8;hd[9]=n===4?6:2;const raw=Buffer.alloc((w*n+1)*h);for(let y=0;y<h;y++)im.copy(raw,y*(w*n+1)+1,y*w*n,(y+1)*w*n);
 fs.writeFileSync(f,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch('IHDR',hd),ch('IDAT',zlib.deflateSync(raw)),ch('IEND',Buffer.alloc(0))]));};
if(MJ){if(!(MJ.match||[]).length){console.log('no match entry in M.done({match:[...]})');process.exit(1);}
 MJ.match.forEach((m,i)=>{const[x,y,w,h]=m.crop,q=3,u=(x+w/2-m.cx)*m.k,a=(m.turn||0)*Math.PI/180,f=`${O}_match${i}_raw.png`;png(f,draw([u*Math.cos(a),(m.ground-y-h/2)*m.k,u*Math.sin(a),w*m.k,-(m.turn||0)],w*q,h*q),w*q,h*q,4);console.log(f);});}
else{const w=S*cols,h=S*rows,im=Buffer.alloc(w*h*3,70);views.forEach((v,q)=>{const s=draw(v,S,S),ox=(q%cols)*S,oy=Math.floor(q/cols)*S;for(let i=0;i<S*S;i++)for(let j=0;j<3;j++)im[((oy+Math.floor(i/S))*w+ox+i%S)*3+j]=s[i*4+j];});png(O,im,w,h,3);console.log(`${O}  ${w} x ${h}, ${T.length/3} triangles, ${views.length} views`);}
const seen=Object.entries(back).filter(e=>e[1]>.05).sort((a,b)=>b[1]-a[1]);if(seen.length)console.log('BACK SIDE SEEN (pink): '+seen.map(([n,p])=>`${n} ${p.toFixed(1)}%`).join(', ')+' of the figure. Turn the surface round, close the part, or give it two sides');
```

```python file=brief_check.py
# brief_check.py: is every line of brief.md proved by a fresh picture?   python3 brief_check.py brief.md [--model out_NAME/parts_light/parts.json] [--min 25] [--strict]
# Line: | # | from G/S/I | group | must be true | picture | verdict MATCH/PARTLY/NO/ASK | what the picture shows |
# --model: a file written by the last build; a picture older than it does not count.  --min: 25 for a character, 10 for a prop.  Ends with code 0 only when nothing is open.
import sys, os, re
A = sys.argv[1:]
def opt(k, d=None):
    if k in A:
        i = A.index(k); v = A[i+1]; del A[i:i+2]; return v
    return d
model, need = opt('--model'), int(opt('--min', 25))
if not A or not os.path.exists(A[0]): sys.exit('usage: python3 brief_check.py brief.md [--model FILE] [--min 25]')
if model and not os.path.exists(model): sys.exit('no file ' + model + ': build the model first')
base, built = os.path.dirname(os.path.abspath(A[0])), os.path.getmtime(model) if model else 0
CHARACTER = ['outline', 'proportion', 'pose', 'face', 'hands', 'feet', 'clothes', 'colour', 'surface', 'back', 'feeling', 'forbidden']
WISH = re.compile(r'\b(looks? (good|fine|nice|right|correct|great|ok)|seems? (good|fine|right|correct)|as (wanted|planned|described)|all good|perfect|no problem)\b', re.I)
rows, bad = [], []
for n, l in enumerate(open(A[0], encoding='utf8'), 1):
    if not re.match(r'\s*\|\s*\d+\s*\|', l): continue
    c = [x.strip() for x in l.strip().strip('|').split('|')]
    if len(c) != 7: bad.append(f'text line {n}: {len(c)} columns instead of 7 (no | inside a cell)'); continue
    rows.append(c)
words = lambda s: re.findall(r'[a-z0-9.]+', s.lower())
seen, open_, ask, ok = {}, [], [], 0
for num, src, group, must, pic, verdict, saw in rows:
    v, why = verdict.upper(), None
    if src.upper() not in ('G', 'S', 'I'): bad.append(f'{num}: "from" must be G, S or I')
    if len(words(must)) < 4: bad.append(f'{num}: "{must}" is too short to be checked in a picture')
    paths = [p.strip(' `') for p in pic.split(',') if p.strip(' `')]
    find = lambda p: next((q for q in (os.path.join(base, p), p) if os.path.isfile(q)), None)
    if v == 'ASK' and len(words(saw)) >= 5: ask.append((num, must, saw)); continue
    if not v: why = 'not looked at yet'
    elif v not in ('MATCH', 'PARTLY', 'NO', 'ASK'): why = f'verdict "{verdict}" is not MATCH, PARTLY, NO or ASK'
    elif v == 'ASK': why = 'ASK needs a reason'
    elif not paths: why = 'no picture named'
    elif [p for p in paths if not find(p)]: why = 'picture is missing: ' + ', '.join(p for p in paths if not find(p))
    elif built and min(os.path.getmtime(find(p)) for p in paths) < built: why = 'picture is older than the model: look again'
    elif len(words(saw)) < 5: why = 'say what the picture shows, in five words or more'
    elif WISH.search(saw): why = f'"{WISH.search(saw).group(0)}" is a wish, not a description'
    elif words(saw) == words(must): why = 'the remark repeats the wish: describe the picture'
    elif ' '.join(words(saw)) in seen: why = 'same remark as line ' + seen[' '.join(words(saw))]
    elif v != 'MATCH': why = v + ': ' + saw
    if saw: seen.setdefault(' '.join(words(saw)), num)
    if why: open_.append((num, src.upper(), v, must, why))
    else: ok += 1
if len(rows) < need: bad.append(f'only {len(rows)} lines, {need} needed: describe more of it')
if need >= 25:
    have = {r[2].lower() for r in rows}; miss = [g for g in CHARACTER if not any(g.rstrip('s') in h for h in have)]
    if miss: bad.append('no line about: ' + ', '.join(miss))
for b in bad: print('BRIEF ', b)
rank = {'NO': 0, 'PARTLY': 1, '': 2}
for num, src, v, must, why in sorted(open_, key=lambda r: ((r[2] in ('MATCH',)), 'GSI'.find(r[1]) == 2, rank.get(r[2], 2))): print(f'OPEN   {num} [{src}] {must}\n         {why}')
for num, must, saw in ask: print(f'ASK    {num} {must}\n         {saw}')
print(f'\n{ok} of {len(rows)} lines match, {len(open_)} open, {len(ask)} for the user, {len(bad)} faults in the brief itself')
if not bad and not open_: print('EVERY LINE MATCHES' + (', except those to ask the user about' if ask else '') + '. Now do the blind test.')
sys.exit(1 if bad or open_ else 0)
```

```md file=dhira_brief.md
# Dhira: brief

Who: a young monkey-folk lookout from a poor hill village. His work is seeing and sounding the alarm. He is frightened easily and stays anyway. Must never look like the sacred Hanuman.
Look: high-poly, round and friendly shapes, one red accent.

| # | from | group | must be true | picture | verdict | what the picture shows |
|---|---|---|---|---|---|---|
| 1 | G | feeling | young, friendly, a little unsure, but standing firm | out_dhira/light_face.png, out_dhira/light_sides.png | MATCH | small closed smile, wide amber eyes, chin level, feet planted |
| 2 | G | props | carries a bamboo staff taller than himself | out_dhira/light_sides.png | MATCH | staff beside him ends about a hand above the crest |
| 3 | G | props | a conch hangs on a cord at the chest | out_dhira/light_conch_and_sash.png | MATCH | white shell with two gold rings lies on the chest fur, cord runs up under the scarf |
| 4 | G | forbidden | no crown, no mace, no gold jewellery, no big muscles | out_dhira/light_sides.png | MATCH | head bare except hair, thin arms, only a few brass studs on the wrist bands |
| 5 | I | outline | crest, tail and scarf ends stand outside the body shape | out_dhira/light_sides.png | MATCH | crest above the head, tail makes a big hook in the side view, two scarf ends beside the hip |
| 6 | I | proportion | about four heads tall, legs a little shorter than a grown-up's | out_dhira/light_sides.png | MATCH | head with hair is a quarter of the height, crotch below the middle |
| 7 | I | proportion | arms slim, no thicker than the neck is wide | out_dhira/light_sides.png | MATCH | upper arm with fur about a third of the head width |
| 8 | I | pose | arms held away from the body, feet a hip apart, palms seen from the side | out_dhira/light_sides.png | MATCH | arms hang out at about 40 degrees, gap between both ankles |
| 9 | I | head | large round ears, set at eye height, pink inside | out_dhira/light_eyes.png, out_dhira/light_face_side.png | MATCH | ear top at the brow, lobe at the nose, warm pink bowl with a rim |
| 10 | I | face | amber eyes are the largest feature, one main light spot each | out_dhira/light_eyes.png | MATCH | iris nearly fills the opening, black pupil, white spot high on both |
| 11 | I | face | upper lid covers the top of the iris | out_dhira/light_eyes.png | MATCH | dark lid line cuts the upper edge of both irises |
| 12 | I | face | a curved smile line with corners sunk into the cheeks | out_dhira/light_eyes.png | MATCH | one dark curve, dimple at each end, soft lip below |
| 13 | I | face | short flat monkey nose with two soft nostrils | out_dhira/light_eyes.png, out_dhira/light_face.png | MATCH | small pink tip, brown holes without black edges |
| 14 | I | face | bare skin forms a heart: peak of fur in the middle of the forehead | out_dhira/light_eyes.png | MATCH | fur point runs down between the brows, skin arches over both eyes |
| 15 | I | hands | five separate fingers with dark nails, skin joined to the wrist under a leather band | out_dhira/light_hand.png, out_dhira/light_hand_outside.png | MATCH | thumb and fingers separate, brown nails, band covers the wrist all round |
| 16 | I | feet | bare feet with a big toe that stands apart to grip | out_dhira/light_feet.png | MATCH | big toe points inwards away from four smaller toes, nails on all |
| 17 | I | clothes | red scarf goes round twice and hides the neck fully | out_dhira/light_face.png, out_dhira/light_face_side.png | MATCH | thick folds from chin to collarbone, no neck skin visible from front or side |
| 18 | I | clothes | two scarf ends hang down his left side behind the arm, gold stripes at the hem | out_dhira/light_sides.png, out_dhira/light_tail_and_back.png | MATCH | two red ends in the back view, down to the hip, two gold lines on each |
| 19 | I | clothes | ivory dhoti, baggy to below the knee, pleats in front, maroon and gold border | out_dhira/light_sides.png, out_dhira/light_conch_and_sash.png | MATCH | six pleats under the sash, full round legs, dark red band with a gold line at the hem |
| 20 | I | clothes | teal sash with a knot and two short ends on his left | out_dhira/light_conch_and_sash.png | MATCH | cloth ring above the pleats, ends with gold tips hang from the knot |
| 21 | I | clothes | maroon wraps round both ankles, three or more turns | out_dhira/light_feet.png | MATCH | four rolls of cloth on each ankle, fur ends inside them |
| 22 | I | colour | red scarf is the strongest colour and the only large red area | out_dhira/light_sides.png | MATCH | eye goes to the scarf first; other reds are thin dark borders |
| 23 | I | colour | honey brown fur, cream on chest, cheeks and tail tip | out_dhira/light_sides.png, out_dhira/light_face.png | MATCH | cream fan on the chest, cream sideburns, pale end of the tail |
| 24 | I | surface | fur in thin pointed locks that fall down and back | out_dhira/light_face.png, out_dhira/light_face_side.png | MATCH | locks sweep backwards on the head, downwards on shoulders and arms, no bald patch |
| 25 | I | surface | leather has stitches and studs, cloth shows its weave | out_dhira/light_hand.png, out_dhira/light_hand_outside.png | MATCH | pale stitches along both edges of the band, row of brass studs |
| 26 | I | back | tail grows from the lower back through the dhoti and curls up | out_dhira/light_tail_and_back.png, out_dhira/light_sides.png | MATCH | root sits under the sash, tail hangs, then turns up into a hook |
```

```js file=lamp.mjs
// lamp.mjs: temple oil lamp with a marigold garland on a carved stone. Small example that uses every kind of building block
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,cone,mesh,push,Bag,hex,lathe,scatter,brush,Model} from './kit.mjs';
const [,,OUT,q]=process.argv,Q=+(q||1),M=new Model(OUT),R=rng(5),rr=(a,b)=>a+(b-a)*R(),mx=(a,b,t)=>V.mix(a,b,clamp(t)),TAU=Math.PI*2;
const C={brass:hex('#c8923a'),dark:hex('#6b4316'),stone:hex('#8d8578'),moss:hex('#5f6b3c'),deep:hex('#4b453d'),org:hex('#f08a12'),yel:hex('#ffc02a'),red:hex('#b8420a'),leaf:hex('#4c7a2c'),oil:hex('#8a5a10')};
// 1. stone: clay carved with petals, chipped by noise
const stone=(x,y,z)=>{const r=Math.hypot(x,y),a=Math.atan2(y,x),p=Math.abs(Math.sin(a*6));let d=Math.max(r-(.105+.012*p*sstep(.055,.02,Math.abs(z-.03))),Math.abs(z-.03)-.03);d=smax(d,r+z-.158,.008);d=smin(d,Math.max(r-.078,Math.abs(z-.066)-.012),.006);
  if(Math.abs(d)<.012)d+=.0028*(1-sstep(0,.16,Math.abs(p-.12)))*(z<.052?1:0)+.0022*noise(x*42,y*42,z*42)+.0035*sstep(.35,.6,noise(x*22+7,y*22,z*22));return d;};
M.part('Stone','Stone',()=>mesh(stone,[-.135,-.135,-.012],[.135,.135,.094],.0016*Q),(x,y,z)=>{let c=mx(C.stone,C.deep,.5+.7*noise(x*30,y*30,z*30));c=mx(c,C.deep,.7*(1-sstep(0,.2,Math.abs(Math.sin(Math.atan2(y,x)*6))))*(z<.05?1:0));return mx(c,C.moss,.75*sstep(.1,.45,noise(x*18,y*18+4,z*26))*sstep(.05,.0,z));});
// 2. brass lamp: lathe for the stem, clay for the bowl with five spouts, beads round the rim
const br=new Bag(),bc=(x,y,z)=>mx(C.brass,C.dark,.35+.6*noise(x*36,y*36,z*36));
lathe(br,[[.052,.074],[.054,.082],[.034,.09],[.014,.1],[.02,.112],[.011,.124],[.012,.15],[.022,.158],[.011,.166],[.013,.186],[.026,.196]],[0,0,0],(u,v,p)=>bc(...p),{nu:72,nv:200,mod:(u,v)=>1+(v<.2?.03*Math.cos(u*TAU*12):0)});
const spout=[...Array(5).keys()].map(i=>{const a=-Math.PI/2+i/5*TAU;return[Math.cos(a),Math.sin(a)];}),Z=.215;
const bowl=(x,y,z)=>{let o=ell([0,0,Z],[.066,.066,.03])(x,y,z),i=ell([0,0,Z+.006],[.06,.06,.028])(x,y,z);for(const[c,s]of spout){o=smin(o,cone([c*.045,s*.045,Z-.002],[c*.088,s*.088,Z+.007],.02,.0085)(x,y,z),.016);i=smin(i,cone([c*.045,s*.045,Z+.006],[c*.094,s*.094,Z+.014],.0155,.0055)(x,y,z),.014);}return smax(smax(o,-i,.0025),z-Z-.0085,.002);};
M.part('Bowl','Metal',()=>mesh(bowl,[-.115,-.115,.175],[.115,.115,.235],.0013*Q),bc);
for(let k=0;k<60;k++){const a=k/60*TAU,g=Math.min(...spout.map(([c,s])=>Math.hypot(c-Math.cos(a),s-Math.sin(a))));if(g>.36)br.tube(t=>[Math.cos(a)*(.0655+.0052*t),Math.sin(a)*(.0655+.0052*t),Z+.004],v=>.0033*Math.sqrt(Math.max(.02,1-(2*v-1)**2)),10,8,(u,v,p)=>bc(...p));}
M.add('Brass',br.out(),'Metal');
const oil=new Bag();oil.grid(48,8,(u,v)=>[Math.cos(u*TAU)*.052*v,Math.sin(u*TAU)*.052*v,Z-.004],()=>C.oil,{closeU:true});M.add('Oil',oil.out(),'Gem');
// 3. flames: soft teardrops that glow
const fl=new Bag(),wick=new Bag();for(const[c,s]of spout){const b=[c*.088,s*.088,Z+.0095],sw=rr(-.004,.004);wick.tube(t=>V.add(b,[c*(t-1)*.024,s*(t-1)*.024,-.004+t*.006]),()=>.0022,8,8,()=>C.deep);fl.tube(t=>V.add(b,[sw*t*t,0,.003+.034*t]),v=>.0078*Math.sin(Math.PI*Math.pow(v,.62))+.0002,20,24,(u,v)=>mx(hex('#fff0b0'),hex('#ff8a1c'),sstep(.25,.95,v)));}
M.add('Flames',fl.out(),'Glow').add('Wicks',wick.out(),'Cloth');
// 4. garland: marigolds from scattered petals, leaves between them
const gar=new Bag(),lf=new Bag();for(let k=0;k<17;k++){const a=k/17*TAU+.1,c=[Math.cos(a)*.121,Math.sin(a)*.121,.0165+.004*Math.sin(k*2.4)],r=rr(.0135,.0165),up=V.norm([Math.cos(a)*.75,Math.sin(a)*.75,.75]),ball=ell(c,[r*.78,r*.78,r*.78]),tone=k%3?C.org:C.yel;
  scatter(gar,ball,mesh(ball,c.map(v=>v-.02),c.map(v=>v+.02),.0016,1).p,.0029,p=>{const n=V.norm(V.sub(p,c)),f=V.dot(n,up);if(p[2]<.003)return null;const j=rr(-.2,.35);return{dir:V.add(V.mul(up,-1),V.mul(n,.01)),len:lerp(.0095,.006,clamp(f)),w:.0024,lift:lerp(.5,1.1,clamp(f)),thick:.3,col:(v)=>mx(mx(C.red,tone,sstep(0,.5,v)),C.yel,j+.4*sstep(.7,1,v))};},R,{sink:-.001,seg:5});
  gar.tube(t=>V.add(c,V.mul(up,(t-.5)*r*1.5)),v=>r*.8*Math.sqrt(Math.max(.01,1-(2*v-1)**2)),16,10,()=>mx(C.red,tone,.35));
  for(const s of[-1,1]){const b=V.add(c,[Math.cos(a+s*1.2)*.008,Math.sin(a+s*1.2)*.008,-.004]),t=V.add(b,[Math.cos(a+s*.5)*.026,Math.sin(a+s*.5)*.026,-.006]);lf.lock(b,V.add(V.mix(b,t,.5),[0,0,.007]),t,[0,0,1],.0062,.0012,v=>mx(C.leaf,C.moss,.5*v),{seg:9,ns:10});}}
M.add('Garland',gar.out(),'Leaf').add('Leaves',lf.out(),'Leaf');
// 5. hand-sculpt pass: chips and wear a formula would not give
const on=(x,y,z)=>push(stone,[x,y,z]),cut=(a,z,d,s)=>brush('crease',[on(Math.cos(a)*.11,Math.sin(a)*.11,z),on(Math.cos(a+.12)*.108,Math.sin(a+.12)*.108,z+d)],.006,s);
M.done({strokes:{Stone:[cut(-1.9,.02,.022,.0022),cut(-.7,.045,-.02,.0018),cut(1.4,.03,.02,.002),brush('deflate',on(-.09,-.06,.06),.02,.004),brush('flatten',on(.1,-.03,.058),.016,.6)]},
  closeups:[{label:'flame',at:[0,-.07,.225],size:.1,high:.35},{label:'garland',at:[0,-.12,.03],size:.1,high:.3},{label:'stem',at:[0,0,.14],size:.15}],backdrop:[.05,.075,.12]});
```

### Path 1, the whole file of the finished scout

```js file=dhira.mjs
// dhira.mjs: a young monkey scout invented from words (path 1). Run ./web.sh dhira.mjs dhira 1.5  or  ./make.sh dhira.mjs dhira draft.  Study how it is built. The numbers are this one person's
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,frameBox,spline,mesh,grad,push,Bag,hex,sdPoly,Model} from './kit.mjs';
const OUT=process.argv[2],Q=+(process.argv[3]||1);if(process.env.SHARD)process.exit(0);const M=new Model(OUT); // built in one go
const C={fur:hex('#a4622c'),dark:hex('#643516'),deep:hex('#4a2812'),gold:hex('#cf8b42'),cream:hex('#ecd0a0'),skin:hex('#d9986a'),blush:hex('#c4634a'),palm:hex('#c98a68'),lip:hex('#b8644c'),nail:hex('#5a3a2a'),
  red:hex('#c22c12'),redD:hex('#8f1f12'),ivory:hex('#e9d8b4'),ivoryD:hex('#cdb88d'),maroon:hex('#7d1f2b'),brass:hex('#c9973a'),teal:hex('#17616a'),tealD:hex('#0d3f47'),leather:hex('#5b351d'),leatherL:hex('#8a5a33'),bamboo:hex('#b98d47'),bambooD:hex('#6f4c20'),shell:hex('#f4e9d6'),pink:hex('#e2a58f')};
const mx=(a,b,t)=>V.mix(a,b,clamp(t));
// 'true' at the end of mesh(): the clay is open there on purpose. The scarf hides the neck, the wrist bands the hands, the wraps the ankles. The staff stands beside him, so check_all.py calls it FLOATING
const emit=(name,m,mat,col)=>M.add(name,m,mat,col);
const mir=f=>(x,y,z)=>f(Math.abs(x),y,z);
// ================= HEAD =================
const HZ=1.25,EYE=[.052,-.089,HZ+.012],ER=.0405;
const maskPts=[[0,.05],[.022,.069],[.052,.078],[.084,.064],[.104,.034],[.104,0],[.094,-.036],[.084,-.066],[.064,-.104],[.032,-.128],[0,-.133]];
const maskPoly=(()=>{const s=spline(maskPts),r=[];for(let i=0;i<=60;i++)r.push(s(i/60));return[...r,...r.slice(1,-1).reverse().map(p=>[-p[0],p[1]])];})();
export const faceMask=(x,y,z)=>y>.0?.05:sdPoly(maskPoly,x,z-HZ)+Math.max(0,y+.03)*.8; // <0 inside bare face
const h=(x,y,z)=>[x,y,HZ+z];
const shapes={skull:ell(h(0,.018,.032),[.134,.134,.12]),face:ell(h(0,-.042,-.028),[.115,.09,.105]),cheek:ell(h(.07,-.07,-.05),[.045,.044,.037]),muz:ell(h(0,-.108,-.077),[.063,.056,.041]),bridge:cone(h(0,-.108,.024),h(0,-.142,-.034),.0095,.0135),tip:ell(h(0,-.157,-.0415),[.025,.0125,.0115]),ala:ell(h(.0195,-.152,-.0445),[.0105,.0095,.008]),nos:ell(h(.0115,-.1652,-.0486),[.0062,.008,.0036]),
  chin:ell(h(0,-.104,-.117),[.036,.034,.021]),jaw:ell(h(0,-.03,-.085),[.09,.076,.05]),brow:cone(h(.0,-.122,.047),h(.088,-.086,.058),.0115,.0135),lid:sph(EYE,ER+.0046),ball:sph(EYE,ER+.0006)};
const mouthZ=x=>HZ-.0835+7.2*x*x-420*Math.pow(x,4), MW=.049;
const earN=V.norm([.6,-.78,.08]),earU=V.norm(V.sub([.12,.1,1],V.mul(earN,V.dot([.12,.1,1],earN)))),earS=V.cross(earU,earN),earC=h(.158,.012,.012);if(earS[0]<0)earS.forEach((v,i)=>earS[i]=-v);
const ear=frameEll(earC,[earS,earU,earN],[.05,.057,.0125]),earIn=frameEll(V.add(earC,V.add(V.mul(earN,.0125),V.mul(earS,.004))),[earS,earU,earN],[.036,.043,.0125]),earLobe=frameEll(V.add(earC,V.add(V.mul(earN,.006),V.mul(earS,-.016))),[earS,earU,earN],[.012,.02,.007]);
const lidOpen=(x,y,z)=>{const u=x-EYE[0],v=z-EYE[2]-u*.16,q=1-(u/(u>0?.0352:.0342))**2;if(q<0)return Math.hypot(Math.max(0,Math.abs(u)-.0335),Math.max(0,Math.abs(v)-.004))+.0015;const up=.0205*Math.pow(q,.6)*(1+u*3.2);return Math.max(v-up,-.0175*Math.pow(q,.8)-v);};
const headBase=mir((x,y,z)=>{const s=shapes;let d=smin(s.skull(x,y,z),s.face(x,y,z),.05);d=smin(d,s.jaw(x,y,z),.035);d=smin(d,s.cheek(x,y,z),.03);d=smin(d,s.muz(x,y,z),.028);d=smin(d,s.chin(x,y,z),.022);d=smin(d,s.brow(x,y,z),.024);d=smin(d,s.bridge(x,y,z),.03);
  d=smin(d,cone([0,.02,HZ-.09],[0,.025,1.0],.052,.05)(x,y,z),.03);return d;});
const headCoat=(x,y,z)=>headBase(x,y,z)-.0055*sstep(-.002,.009,faceMask(Math.abs(x),y,z));
const headSdf=(x0,y,z)=>{const x=Math.abs(x0),s=shapes;let d=headBase(x0,y,z);const m=faceMask(x,y,z);
  d-=.0055*sstep(-.002,.009,m); // fur rises around the bare face
  d=smin(d,s.tip(x,y,z),.014);d=smin(d,s.ala(x,y,z),.007);d=smax(d,-s.nos(x,y,z),.004);if(y<-.09&&z<HZ-.05&&z>HZ-.115){const e=1-sstep(MW*.72,MW*1.12,x),dz=z-mouthZ(x);d+=.0068*e*Math.exp(-((dz/.0024)**2))-.0034*e*(Math.exp(-(((dz-.0075)/.0055)**2))+1.15*Math.exp(-(((dz+.0085)/.006)**2)));d+=.0016*Math.exp(-((x/.0032)**2))*sstep(-.052,-.056,z-HZ)*sstep(.004,.009,dz);d+=.0042*Math.exp(-(((x-MW*.98)**2+(z-mouthZ(MW*.98))**2)/.000028));}
  d=smin(d,s.lid(x,y,z),.011);
  if(y<EYE[1]+.004)d=smax(d,-lidOpen(x,y,z),.0035);d=Math.max(d,-s.ball(x,y,z));
  let e=smax(ear(x,y,z),-earIn(x,y,z),.006);e=smin(e,earLobe(x,y,z),.008);d=smin(d,e,.012);
  if(m>.004&&Math.abs(d)<.02&&z>1.1){const a=Math.atan2(z-HZ+.02,x),r=Math.hypot(x,z-HZ+.02)+Math.max(0,y+.06)*.9;const n=noise(a*24+3,r*11,y*5)+.5*noise(a*50,r*22,y*9+9);const eI=ear(x,y,z)<.004?0:1;d-=eI*sstep(.004,.02,m)*.003*(1-Math.abs(n)*2);}
  return d;};
const headCol=(x0,y,z)=>{const x=Math.abs(x0),m=faceMask(x,y,z),zl=z-HZ;let f=mx(C.fur,C.dark,sstep(-.01,.12,y)*.75+sstep(.08,.16,zl)*.4);const a=Math.atan2(zl+.02,x);f=mx(f,C.gold,clamp(noise(a*16+3,(Math.hypot(x,zl)+y)*17,2)*.25));f=mx(f,C.dark,.6*sstep(.006,.02,m));f=mx(f,C.cream,sstep(.03,.0,m)*sstep(.03,-.06,zl)*.75);f=mx(f,C.deep,sstep(.012,.002,m)*sstep(.04,.07,zl)*.45);
  let s=mx(C.skin,C.blush,.6*Math.exp(-((x-.078)**2+(zl+.043)**2)/.0005));s=mx(s,C.cream,.62*sstep(.074,.05,Math.hypot(x,(zl+.088)*1.25))*sstep(-.03,-.055,zl));s=mx(s,mx(C.blush,C.lip,.35),(.75*sstep(.026,.012,Math.hypot(x*.85,(zl+.0425)*1.45))));
  if(shapes.nos(x,y,z)<.0028)s=mx(s,hex('#5a2418'),.8*sstep(.0028,.0002,shapes.nos(x,y,z)));const dz=z-mouthZ(x),me=1-sstep(MW*.8,MW*1.05,x);if(y<-.09){s=mx(s,C.lip,.6*me*sstep(.0135,.006,Math.abs(dz+.0005)));s=mx(s,hex('#5a2018'),.85*me*Math.exp(-((dz/.0022)**2)));}
  const lo=lidOpen(x,y,z);if(y<-.05&&lo<.0075){const up=z>EYE[2]+(x-EYE[0])*.16;s=mx(s,up?hex('#2a140a'):C.dark,(up?.95:.4)*sstep(.041,.036,Math.abs(x-EYE[0]))*sstep(-.036,-.024,x-EYE[0])*sstep(up?.0062:.004,.002,lo));}
  s=mx(s,C.blush,.3*Math.exp(-(((Math.hypot(x-EYE[0],z-EYE[2])-.043)/.007)**2)));let c=mx(s,f,sstep(-.004,.004,m));
  const ed=ear(x,y,z);if(ed<.003&&x>.118){const inn=earIn(x,y,z)<.004;c=inn?mx(C.skin,C.blush,.45):mx(C.fur,C.dark,.35);}return c;};
let t0=Date.now();const log=(...a)=>console.log(...a,((Date.now()-t0)/1000).toFixed(1)+'s');
emit('Head',mesh(headSdf,[-.225,-.185,1.06],[.225,.175,1.43],.0019*Q,true),'Skin',headCol);log('head');
// ================= BODY =================
const SH=[.142,.008,.985],EL=[.292,.026,.79],WR=[.424,-.012,.602],HP=[.066,.004,.655],KN=[.092,-.02,.375],AN=[.106,.022,.095];
const tailC=spline([[0,.06,.70],[0,.15,.665],[0.01,.27,.60],[.03,.40,.60],[.06,.50,.70],[.075,.50,.86],[.05,.42,.985],[.0,.34,1.0],[-.03,.315,.93]]),tailR=t=>lerp(.031,.017,Math.pow(t,.7));
const tailSeg=[];for(let i=0;i<28;i++)tailSeg.push([cone(tailC(i/28),tailC((i+1)/28),tailR(i/28),tailR((i+1)/28)),tailC((i+.5)/28)]);
const tailSdf=(x,y,z)=>{if(y<.03)return .2;let d=.5;for(const[s,c]of tailSeg){if((x-c[0])**2+(y-c[1])**2+(z-c[2])**2<.012)d=smin(d,s(x,y,z),.004);else d=Math.min(d,Math.max(.03,Math.hypot(x-c[0],y-c[1],z-c[2])-.06));}return d;};
const B={rib:ell([0,.004,.925],[.118,.086,.125]),pec:ell([.05,-.05,.965],[.06,.036,.045]),waist:cone([0,.004,.84],[0,.006,.745],.081,.088),pel:ell([0,.008,.69],[.105,.088,.075]),clav:cone([0,.012,1.035],[.135,.01,1.0],.03,.036),trap:cone([0,.03,1.08],[.1,.02,1.0],.035,.03),lat:ell([.075,.035,.9],[.045,.05,.085]),
  del:ell([.146,.008,.976],[.04,.04,.044]),ua:cone(SH,EL,.031,.025),bi:ell(V.add(V.mix(SH,EL,.52),[0,-.012,0]),[.028,.0265,.05]),fa:cone(EL,WR,.0265,.021),fam:ell(V.add(V.mix(EL,WR,.27),[.004,0,.002]),[.0295,.0295,.045]),
  th:cone(HP,KN,.066,.043),glu:ell([.055,.05,.665],[.055,.05,.06]),kn:ell([.093,-.028,.378],[.04,.038,.042]),sh:cone(KN,AN,.041,.027),calf:ell([.1,.026,.285],[.036,.038,.07]),abd:ell([0,-.058,.82],[.055,.026,.075])};
const legAx=t=>{const p=t<.55?V.mix([.062,.004,.66],[.1,-.022,.38],t/.55):V.mix([.1,-.022,.38],[.1,.012,.262],(t-.55)/.45);return p;};
const dh={hip:ell([0,.008,.695],[.122,.106,.085]),up:cone([.06,.008,.665],[.102,-.012,.47],.082,.083),lo:cone([.102,-.012,.47],[.103,-.004,.345],.083,.064),cuff:cone([.104,-.004,.34],[.102,.008,.3],.058,.05)};
const dhOut=(x,y,z)=>smin(smin(smin(dh.up(x,y,z),dh.lo(x,y,z),.03),dh.cuff(x,y,z),.02),dh.hip(x,y,z),.045);
const bodySdf0=(x0,y,z)=>{const x=Math.abs(x0);let d=1;if(z>.55){d=B.rib(x,y,z);d=smin(d,B.waist(x,y,z),.05);d=smin(d,B.pel(x,y,z),.05);d=smin(d,B.lat(x,y,z),.04);d=smin(d,B.clav(x,y,z),.035);d=smin(d,B.trap(x,y,z),.03);d=smin(d,B.pec(x,y,z),.022);d=smin(d,B.abd(x,y,z),.03);d=smin(d,B.del(x,y,z),.03);}
  if(x>.1){d=smin(d,B.ua(x,y,z),.03);d=smin(d,B.bi(x,y,z),.02);d=smin(d,B.fa(x,y,z),.018);d=smin(d,B.fam(x,y,z),.02);}
  if(z<.8){d=smin(d,B.th(x,y,z),.03);d=smin(d,B.glu(x,y,z),.035);d=smin(d,B.kn(x,y,z),.02);d=smin(d,B.sh(x,y,z),.02);d=smin(d,B.calf(x,y,z),.025);}
  if(z<.745&&z>.3&&x<.24)d=smax(d,dhOut(x,y,z)+.012*sstep(.3,.325,z),.004);
  return smin(d,tailSdf(x0,y,z),.03);};
const strands=(p,o,dir,f=1)=>{const q=V.sub(p,o),a=V.dot(q,dir),r=V.sub(q,V.mul(dir,a));const w=.35*noise(q[0]*22,q[1]*22,q[2]*22);const n=noise(r[0]*78*f+dir[0]*a*15+w,r[1]*78*f+dir[1]*a*15+w,r[2]*78*f+dir[2]*a*15+5)+.45*noise(r[0]*160*f+dir[0]*a*30,r[1]*160*f+dir[1]*a*30+3,r[2]*160*f+dir[2]*a*30);return 1-Math.abs(n)*2;};
const DU=V.norm(V.sub(EL,SH)),DF=V.norm(V.sub(WR,EL)),DS=V.norm(V.sub(AN,KN));
const furD=(x0,y,z)=>{const x=Math.abs(x0),p=[x,y,z];if(tailSdf(x0,y,z)<.03&&y>.1){let b=0,bd=9;for(let i=0;i<tailSeg.length;i++){const c=tailSeg[i][1],e=(x0-c[0])**2+(y-c[1])**2+(z-c[2])**2;if(e<bd){bd=e;b=i;}}return strands([x0,y,z],[0,0,0],V.norm(V.sub(tailC((b+1)/28),tailC(b/28))),1)*1.1;}
  const wa=sstep(.13,.19,x)*(z>.5?1:0);if(wa>0){const k=sstep(EL[2]+.03,EL[2]-.03,z);const a=lerp(strands(p,SH,DU),strands(p,EL,DF),k);return wa<1?lerp(strands(p,[0,0,0],[0,0,-1]),a,wa):a;}return strands(p,[0,0,0],z<.4?DS:[0,0,-1]);};
const bodySdf=(x,y,z)=>{const d=bodySdf0(x,y,z);return Math.abs(d)<.02?d-.0018*furD(x,y,z):d;};
const bodyCol=(x0,y,z)=>{const x=Math.abs(x0);const f=furD(x0,y,z);let c=mx(C.fur,C.dark,sstep(.0,.09,y)*.8);c=mx(c,C.dark,.55);c=mx(c,C.deep,clamp(-f*.5));const front=sstep(.02,-.05,y)*sstep(.105,.055,x)*sstep(.6,.7,z);c=mx(c,C.cream,front*(.85+.15*f));
  if(x>.15&&z>.5){const c0=V.mix(EL,WR,clamp((EL[2]-z)/(EL[2]-WR[2])));c=mx(c,C.cream,.2*sstep(.004,.03,(c0[0]-x)*.75+(c0[2]-z)*.4));c=mx(c,C.dark,.55*sstep(.7,.6,z));}
  if(y>.12){const t=clamp((y-.12)/.3);c=mx(c,C.dark,t*.35);}return c;};
emit('Body',mesh(bodySdf,[-.49,-.155,.05],[.49,.56,1.13],.0036*Q),'Fur',bodyCol);log('body');
// ================= HANDS =================
const aF=V.norm(V.sub(WR,EL)),pN=V.norm(V.sub([-.8,-.05,-.57],V.mul(aF,V.dot([-.8,-.05,-.57],aF)))),aS=(()=>{const s=V.cross(aF,pN);return s[1]>0?V.mul(s,-1):s;})();
const L=(f,s,n)=>V.add(WR,V.add(V.mul(aF,f),V.add(V.mul(aS,s),V.mul(pN,n))));
const fing=[[.074,.031,.058,.3],[.08,.0105,.067,.07],[.077,-.0105,.063,-.1],[.068,-.030,.049,-.32]].map(([f,s,l,sp],i)=>{const r=i===3?.0088:.0098,a=L(f,s,0),dir=(c)=>V.norm(V.add(V.add(V.mul(aF,Math.cos(c)),V.mul(pN,Math.sin(c))),V.mul(aS,sp*.75)));const b=V.add(a,V.mul(dir(.12),l*.42)),c=V.add(b,V.mul(dir(.38),l*.33)),e=V.add(c,V.mul(dir(.62),l*.25));return{b,c,e,r,dn:dir(.62),s:[cone(L(f-.03,s*.8,-.001),a,r,r+.0008),cone(a,b,r+.0006,r),sph(b,r+.0009),cone(b,c,r,r*.95),sph(c,r*1.03),cone(c,e,r*.95,r*.88)]};});
const T0=L(.022,.026,.006),T1=L(.052,.056,.016),T2=L(.077,.07,.021),T3=L(.094,.076,.022),thumb=[cone(T0,T1,.0155,.0125),cone(T1,T2,.0122,.0112),sph(T2,.0116),cone(T2,T3,.0112,.0095)];
const palm=frameBox(L(.046,0,.001),[aF,aS,pN],[.034,.038,.0125],.0115),then=frameEll(L(.036,.026,.011),[aF,aS,pN],[.03,.018,.014]),hypo=frameEll(L(.04,-.024,.009),[aF,aS,pN],[.032,.016,.012]),wrist=cone(L(-.07,0,0),L(.018,0,0),.0245,.0215);
const nailE=[...fing.map(f=>[f.e,f.dn,f.r]),[T3,V.norm(V.sub(T3,T2)),.0098]].map(([e,d,r],i)=>{const back=i===4?V.norm(V.add(V.mul(pN,-.55),V.mul(aS,.7))):V.norm(V.sub(V.mul(pN,-1),V.mul(d,V.dot(V.mul(pN,-1),d))));const n=V.norm(V.sub(back,V.mul(d,V.dot(back,d))));return frameEll(V.add(e,V.add(V.mul(n,r*.62),V.mul(d,r*.42))),[d,V.cross(d,n),n],[r*.85,r*.62,r*.34]);});
const handR=(x,y,z)=>{let d=smin(palm(x,y,z),wrist(x,y,z),.02);d=smin(d,then(x,y,z),.012);d=smin(d,hypo(x,y,z),.012);let fd=1;for(const f of fing){let e=1;for(const s of f.s)e=smin(e,s(x,y,z),.0035);fd=Math.min(fd,e);}d=smin(d,fd,.0055);let t=1;for(const s of thumb)t=smin(t,s(x,y,z),.005);d=smin(d,t,.011);for(const n of nailE)d=smin(d,n(x,y,z),.0012);return d;};
const handCol=(x0,y,z)=>{const x=Math.abs(x0),q=V.sub([x,y,z],WR),n=V.dot(q,pN),f=V.dot(q,aF);for(const k of nailE)if(k(x,y,z)<.0009)return C.nail;let c=mx(C.dark,C.palm,sstep(-.004,.006,n));c=mx(c,C.palm,.35*sstep(.07,.12,f));c=mx(c,C.blush,.25*sstep(.004,.014,n));return mx(C.dark,c,sstep(.0,.03,f));};
{const lo=[.36,-.12,.42],hi=[.55,.08,.68],m=mesh(handR,lo,hi,.0018*Q,true);const o=m.p.length/3,p=new Float32Array(o*6);p.set(m.p);for(let i=0;i<o;i++){p[(o+i)*3]=-m.p[i*3];p[(o+i)*3+1]=m.p[i*3+1];p[(o+i)*3+2]=m.p[i*3+2];}const f=new Int32Array(m.f.length*2);f.set(m.f);for(let i=0;i<m.f.length;i+=4){f[m.f.length+i]=m.f[i]+o;f[m.f.length+i+1]=m.f[i+3]+o;f[m.f.length+i+2]=m.f[i+2]+o;f[m.f.length+i+3]=m.f[i+1]+o;}emit('Hands',{p,f},'Skin',handCol);}log('hands');
// ================= FEET =================
const fA=.17,Fd=[Math.sin(fA),-Math.cos(fA),0],Fs=[Math.cos(fA),Math.sin(fA),0],Fp=(f,s,z)=>[AN[0]+Fd[0]*f+Fs[0]*s,AN[1]+Fd[1]*f+Fs[1]*s,z];
const toes=[[.118,.019,.05,.0112,.1],[.115,.0385,.044,.0102,.24],[.104,.0555,.036,.0095,.4]].concat([[.118,-.002,.052,.0118,-.03]]).map(([f,s,l,r,a])=>{const d=[Math.cos(a),Math.sin(a)],p=k=>Fp(f+d[0]*l*k,s+d[1]*l*k,0);const q=(k,z)=>{const v=p(k);v[2]=z;return v;};return{e:q(1,r*.95),r,s:[cone(q(-.5,.02),q(.45,.0185),r+.001,r+.0005),sph(q(.45,.0185),r+.001),cone(q(.45,.0185),q(1,r*.95),r,r*.92)]};});
const big={r:.0145,e:Fp(.137,-.05,.0135),s:[cone(Fp(.05,-.022,.024),Fp(.1,-.043,.021),.017,.0145),sph(Fp(.1,-.043,.021),.0152),cone(Fp(.1,-.043,.021),Fp(.137,-.05,.0135),.0143,.0128)]};
const footB=[cone([AN[0],AN[1],.17],[AN[0],AN[1]-.004,.075],.0265,.029),ell(Fp(-.032,0,.031),[.031,.036,.031]),cone(Fp(-.01,0,.045),Fp(.065,.006,.034),.034,.03),frameEll(Fp(.085,.014,.024),[Fd,Fs,[0,0,1]],[.046,.044,.0235])];
const footR=(x,y,z)=>{let d=1;for(const s of footB)d=smin(d,s(x,y,z),.026);let t=1;for(const o of toes){let e=1;for(const s of o.s)e=smin(e,s(x,y,z),.004);t=Math.min(t,e);}d=smin(d,t,.007);let b=1;for(const s of big.s)b=smin(b,s(x,y,z),.006);d=smin(d,b,.012);return smax(d,.0025-z,.006);};
const toeN=[...toes,big].map(o=>ell([o.e[0]+Fd[0]*o.r*.4,o.e[1]+Fd[1]*o.r*.4,o.e[2]+o.r*.62],[o.r*.62,o.r*.75,o.r*.34]));
const footS=(x,y,z)=>{let d=footR(x,y,z);for(const n of toeN)d=smin(d,n(x,y,z),.0012);return d;};
const footCol=(x0,y,z)=>{const x=Math.abs(x0);for(const n of toeN)if(n(x,y,z)<.0009)return C.nail;const f=(x-AN[0])*Fd[0]+(y-AN[1])*Fd[1];let c=mx(C.dark,C.palm,sstep(.06,.12,f)*.6);return mx(C.palm,c,sstep(.004,.014,z));};
{const m=mesh(footS,[.015,-.2,-.006],[.22,.105,.165],.0021*Q,true);const o=m.p.length/3,p=new Float32Array(o*6);p.set(m.p);for(let i=0;i<o;i++){p[(o+i)*3]=-m.p[i*3];p[(o+i)*3+1]=m.p[i*3+1];p[(o+i)*3+2]=m.p[i*3+2];}const f=new Int32Array(m.f.length*2);f.set(m.f);for(let i=0;i<m.f.length;i+=4){f[m.f.length+i]=m.f[i]+o;f[m.f.length+i+1]=m.f[i+3]+o;f[m.f.length+i+2]=m.f[i+2]+o;f[m.f.length+i+3]=m.f[i+1]+o;}emit('Feet',{p,f},'Skin',footCol);}log('feet');
// ================= EYES =================
{const b=new Bag();for(const s of[1,-1]){const c=[EYE[0]*s,EYE[1],EYE[2]];b.grid(56,40,(u,v)=>{const t=.02+v*(Math.PI-.04),a=u*2*Math.PI;let r=ER;r+=.0018*Math.exp(-((t/.55)**4));return[c[0]+Math.sin(t)*Math.cos(a)*r,c[1]-Math.cos(t)*r,c[2]+Math.sin(t)*Math.sin(a)*r];},(u,v)=>{const t=v*Math.PI,a=u*2*Math.PI;const IR=.63,PU=.31;if(t<PU)return hex('#0b0604');if(t<IR){const k=(t-PU)/(IR-PU);let c=mx(hex('#7a3a0a'),hex('#f0a51e'),sstep(0,.75,k)*(.8+.2*Math.sin(a*23)));c=mx(c,hex('#ffd060'),.6*sstep(.0,-1,Math.sin(a))*sstep(.1,.5,k));return mx(c,hex('#3a1705'),sstep(.8,1,k));}return mx(hex('#f4ece0'),hex('#d9b9a4'),sstep(.7,1.35,t));},{closeU:true,capV:true});}emit('Eyes',b.out(),'Eye');}
// ================= FUR LOCKS =================
const R=rng(77),rr=(a,b)=>a+(b-a)*R();
const furTone=(base,k=1)=>{const j=rr(-1,1);const b=mx(base,j>0?C.gold:C.deep,Math.abs(j)*.16*k);return(v,ridge)=>mx(mx(b,C.deep,.28*k*(1-sstep(0,.4,v))+.12*k*(1-ridge)*(1-v)),C.gold,k*(.34*sstep(.35,1,v)+.1*ridge));};
const HC=h(0,.018,.03),hair=new Bag(),tuft=new Bag();
// scatter locks evenly over a surface. keep(p) -> null or {dir,len,w,tone,lift}
function scatter(bag,sdf,pts,space,keep,{sink=-.0035,seg=7,eps=.004}={}){const cell=new Map(),key=(a,b,c)=>a+','+b+','+c,n=pts.length/3;let made=0;for(let t=0;t<n*1.2;t++){const i=Math.floor(R()*n)*3,p=[pts[i],pts[i+1],pts[i+2]];const o=keep(p);if(!o)continue;const sp=space*(o.sp||1),g=p.map(v=>Math.floor(v/space));let ok=true;for(let a=-1;a<2&&ok;a++)for(let b=-1;b<2&&ok;b++)for(let c=-1;c<2&&ok;c++)for(const q of cell.get(key(g[0]+a,g[1]+b,g[2]+c))||[])if((q[0]-p[0])**2+(q[1]-p[1])**2+(q[2]-p[2])**2<sp*sp){ok=false;break;}if(!ok)continue;const k=key(...g);cell.has(k)?cell.get(k).push(p):cell.set(k,[p]);
    const nn=grad(sdf,...p,eps);let d=V.norm(V.sub(o.dir,V.mul(nn,V.dot(o.dir,nn))));const s=V.cross(d,nn),j=rr(-.3,.3);d=V.norm(V.add(d,V.mul(s,j)));const l=o.len*rr(.8,1.25),a=V.add(p,V.mul(nn,sink)),li=(o.lift??.16)*rr(.7,1.35);bag.lock(a,V.add(a,V.add(V.mul(d,l*.5),V.mul(nn,l*li*1.25+.002))),V.add(a,V.add(V.mul(d,l),V.mul(nn,l*li*.75))),nn,o.w*rr(.8,1.25),o.w*.6,furTone(o.tone),{seg:6,side:rr(-.12,.12),ns:6});made++;}return made;}
const surf=(sdf,lo,hi,hh)=>mesh(sdf,lo,hi,hh,true).p;
// head coat: swept away from the face, down the sides, over the back
const headPts=surf(headCoat,[-.21,-.17,1.08],[.21,.175,1.42],.0035);
let nl=scatter(hair,headCoat,headPts,.0076,p=>{const x=Math.abs(p[0]),m=faceMask(x,p[1],p[2]),zl=p[2]-HZ;if(m<.0025||zl<-.145||(m<.012&&zl>.03&&x<.034))return null;if(ear(x,p[1],p[2])<.006)return null;const s=Math.sign(p[0])||1,top=sstep(.06,.12,zl),back=sstep(-.02,.09,p[1]);
  const dir=[s*clamp(x/.035)*lerp(.55,.12,back),lerp(.75,.35,back),lerp(-.55,-.95,back)+top*.75];const rim=sstep(.03,.008,m);let tone=mx(C.fur,C.dark,.55*back+.2*top);tone=mx(tone,C.cream,.7*rim*sstep(.035,-.05,zl));return{dir,len:lerp(.036,.058,back)*(1-.25*rim),w:lerp(.0028,.0037,back),tone,lift:lerp(.2,.24,back),sp:lerp(.85,1,back)};},{sink:-.002});
function headLock(az,el,len,lift,sweep,w,tone,{th=.55,bend=.5,curl=0,side=0,seg=14}={}){const d=[Math.sin(az)*Math.cos(el),-Math.cos(az)*Math.cos(el),Math.sin(el)];let a=push(headCoat,V.add(HC,V.mul(d,.12)),-.006);const n=grad(headCoat,...a);const s=V.norm(V.sub(sweep,V.mul(n,V.dot(sweep,n))));hair.lock(a,V.add(a,V.add(V.mul(n,len*lift),V.mul(s,len*bend))),V.add(a,V.add(V.mul(n,len*(lift*.5+curl)),V.mul(s,len))),n,w,w*th,furTone(tone),{seg,side,ns:12});}
// crown: windswept, back and to one side
for(let r=0;r<16;r++){const f=r/15,el0=lerp(.66,2.35,f),cnt=Math.round(24+7*Math.sin(f*Math.PI)),spread=lerp(1.2,1.5,Math.sin(f*Math.PI)),len=lerp(.095,.07,f)+.05*Math.sin(Math.min(1,f*1.5)*Math.PI),lift=lerp(.62,.24,Math.pow(f,.7));
  for(let i=0;i<cnt;i++){const u=(i+.5+rr(-.35,.35))/cnt*2-1,az=u*spread,back=el0>Math.PI/2,e2=back?Math.PI-el0:el0,a2=back?Math.PI-az:az,cen=1-.5*u*u;
    headLock(a2,e2+rr(-.07,.07)-.12*u*u,len*cen*rr(.75,1.25),lift*rr(.7,1.25)*(1-.45*u*u),[u*.45+rr(-.2,.2)+.2,1,lerp(.1,-.9,f)-.3*u*u],rr(.0045,.0085),mx(C.fur,C.dark,.12+.38*f),{side:rr(-.13,.13)});}}
for(const[az,len,s,w]of[[-.02,.088,[.8,-.3,-.45],.0125],[.1,.08,[.85,-.25,-.4],.011],[.22,.07,[.9,-.2,-.35],.0105],[-.14,.066,[-.5,-.35,-.5],.0105],[-.26,.058,[-.75,-.2,-.4],.0095],[.36,.056,[.85,0,-.4],.009],[.05,.05,[.7,-.35,-.5],.0075]])headLock(az,.68,len,.42,s,w,mx(C.fur,C.gold,.2),{bend:.6,curl:-.22,side:rr(-.1,.1)});
for(const s of[1,-1]){ // cheek ruff in layers
  for(let r=0;r<4;r++)for(let i=0;i<30;i++){const t=(i+rr(-.45,.45))/29,z=lerp(.03,-.128,t),x=lerp(.118,.05,Math.pow(clamp(t),1.6));let a=push(headCoat,[x*s,-.034+r*.013,HZ+z],-.004);const n=grad(headCoat,...a),len=lerp(.04,.066,Math.sin(clamp(t)*2.8))*rr(.85,1.2),dir=V.norm([s*lerp(.75,.12,t),.42-r*.1,lerp(-.3,-1,t)]);hair.lock(a,V.add(a,V.add(V.mul(dir,len*.5),V.mul(n,len*.2))),V.add(a,V.add(V.mul(dir,len),V.mul(n,len*.03))),n,rr(.0026,.0046),.0026,furTone(mx(C.gold,C.cream,.75-r*.2),.6),{seg:9,side:rr(-.1,.1)});}
  for(let i=0;i<9;i++){const t=i/8;let a=push(headSdf,[s*lerp(.02,.09,t),-.13,HZ+lerp(.044,.0565,Math.sin(t*2.35))],-.0015);const n=grad(headCoat,...a),len=lerp(.02,.026,t),dir=V.norm([s*.95,.12,lerp(.5,-.2,t)]);hair.lock(a,V.add(a,V.add(V.mul(dir,len*.5),V.mul(n,.004))),V.add(a,V.add(V.mul(dir,len),V.mul(n,.001))),n,.0058,.004,()=>mx(C.deep,C.dark,.15),{seg:6,ns:8});}
  for(let i=0;i<18;i++){const t=(i+rr(-.4,.4))/17,a=V.add(earC,V.add(V.mul(earS,lerp(-.03,-.014,Math.sin(t*3))),V.add(V.mul(earU,lerp(-.03,.032,t)),V.mul(earN,.003)))),f=v=>[v[0]*s,v[1],v[2]],dir=V.norm(V.add(V.mul(earN,.45),V.add(V.mul(earS,.8),V.mul(earU,lerp(-.2,.5,t)))));hair.lock(f(a),f(V.add(a,V.mul(dir,.017))),f(V.add(a,V.add(V.mul(dir,rr(.026,.04)),V.mul(earU,-.006)))),f(earN),.0023,.0016,furTone(mx(C.cream,C.gold,.2),.3),{seg:6,ns:6});}
  // rim fur around the ear
  for(let i=0;i<46;i++){const q=lerp(-.9,3.6,i/45)+rr(-.04,.04),e=V.add(V.mul(earS,Math.cos(q)),V.mul(earU,Math.sin(q))),a=V.add(earC,V.add(V.mul(earS,Math.cos(q)*.046),V.add(V.mul(earU,Math.sin(q)*.053),V.mul(earN,-.004)))),f=v=>[v[0]*s,v[1],v[2]],l=rr(.017,.028),dir=V.norm(V.add(V.mul(e,.8),V.add(V.mul(earN,-.45),[.0,.45,-.35])));hair.lock(f(a),f(V.add(a,V.mul(dir,l*.5))),f(V.add(a,V.add(V.mul(dir,l),[0,.003,-.002]))),f(earN),.003,.002,furTone(mx(C.fur,C.dark,.3)),{seg:5,ns:6});}}
emit('Hair',hair.out(),'Fur');log('hair '+nl);
// body coat: only where skin shows between the clothes
const bodyPts=surf(bodySdf0,[-.49,-.155,.05],[.49,.56,1.13],.004),tDir=(x,y,z)=>{let b=0,bd=9;for(let i=0;i<tailSeg.length;i++){const c=tailSeg[i][1],e=(x-c[0])**2+(y-c[1])**2+(z-c[2])**2;if(e<bd){bd=e;b=i;}}return[V.norm(V.sub(tailC((b+1)/28),tailC(b/28))),b/28];};
nl=scatter(tuft,bodySdf0,bodyPts,.0083,p=>{const x=Math.abs(p[0]),y=p[1],z=p[2],s=Math.sign(p[0])||1;
  if(y>.115&&tailSdf(p[0],y,z)<.012){const[d,t]=tDir(p[0],y,z);return{dir:d,len:lerp(.04,.056,t),w:.0033,tone:mx(C.fur,C.dark,.3+.3*t),lift:.17,sp:.85};}
  if(x>.16&&z>.5){const t=(EL[2]-z)/(EL[2]-WR[2]);if(t>.66)return null;const c0=V.mix(EL,WR,clamp(t));const inn=sstep(.0,.03,(c0[0]-x)*.75+(c0[2]-z)*.4);const d=z>EL[2]?DU:DF;return{dir:[d[0]*s,d[1]+.12,d[2]],len:.042,w:.0033,tone:mx(mx(C.fur,C.dark,.2+.4*clamp(t)),C.cream,.22*inn),lift:.17};}
  if(z>1.05||(z<.765&&z>.292)||z<.185)return null;
  if(z<.3)return{dir:[0,.12,-1],len:.042,w:.0034,tone:mx(C.fur,C.dark,.35),lift:.14};
  const front=sstep(.02,-.05,y)*sstep(.11,.06,x);const ruff=front*sstep(.88,.94,z);
  return{dir:[s*(ruff>.4?x*1.5:lerp(.35,.1,front)),0,-1],len:lerp(.036,.056,ruff)*(front>.6&&ruff<.3?.62:1),w:lerp(.0033,.0044,ruff),tone:mx(mx(C.fur,C.dark,.55*sstep(.0,.08,y)),C.cream,.88*front),lift:lerp(.1,.2,ruff)*(front>.6&&ruff<.3?.6:1)};},{sink:-.0015});
// shoulder tufts and forearm cuffs, a little longer
for(const s of[1,-1]){for(let i=0;i<60;i++){const a=rr(-1.2,3.6),e=rr(.1,1);let p=push(bodySdf0,V.add([SH[0]*s,SH[1],SH[2]],[s*(.03+.02*e)*Math.max(.1,Math.cos(a*.4)),.045*Math.sin(a),.03*(1-e)]),-.004);const n=grad(bodySdf0,...p,.004),d=V.norm([s*.55,rr(-.2,.35),-.85]),l=rr(.045,.065);tuft.lock(p,V.add(p,V.add(V.mul(d,l*.5),V.mul(n,l*.2))),V.add(p,V.add(V.mul(d,l),V.mul(n,l*.08))),n,rr(.0035,.0055),.003,furTone(mx(C.fur,C.dark,.25)),{seg:9,side:rr(-.1,.1)});}
  for(let i=0;i<54;i++){const a=(i+rr(-.4,.4))/54*2*Math.PI,q=V.norm(V.cross(DF,[0,1,0])),u=V.cross(DF,q),c=V.mix(EL,WR,.44+rr(0,.08)),o=V.add(V.mul(q,Math.cos(a)),V.mul(u,Math.sin(a))),p=V.add(c,V.mul(o,.022)),l=rr(.038,.055),f=v=>[v[0]*s,v[1],v[2]];tuft.lock(f(p),f(V.add(p,V.add(V.mul(DF,l*.5),V.mul(o,l*.3)))),f(V.add(p,V.add(V.mul(DF,l),V.mul(o,l*.26)))),f(o),rr(.0032,.0048),.0028,furTone(mx(C.fur,C.dark,.45)),{seg:8,side:rr(-.08,.08)});}}
{let up=[1,0,0];const e=tailC(1),d=V.norm(V.sub(tailC(1),tailC(.98)));up=V.norm(V.sub([1,0,0],V.mul(d,d[0])));const s=V.cross(d,up);for(let r=0;r<9;r++)for(let i=0;i<22;i++){const a=(i+r*.4+rr(-.3,.3))/22*2*Math.PI,o=V.add(V.mul(up,Math.cos(a)),V.mul(s,Math.sin(a))),p=V.add(e,V.add(V.mul(o,.013-r*.0015),V.mul(d,-.075+r*.0112))),l=rr(.07,.115),fl=.3-r*.028;tuft.lock(p,V.add(p,V.add(V.mul(d,l*.45),V.mul(o,l*fl*1.35))),V.add(p,V.add(V.mul(d,l),V.mul(o,l*fl*.55))),o,rr(.0038,.0064),.0036,furTone(mx(mx(C.fur,C.dark,.4),C.cream,clamp(r/5)),lerp(1,.5,r/6)),{seg:11,side:rr(-.13,.13)});}}
emit('Tufts',tuft.out(),'Fur');log('tufts '+nl);
// ================= CLOTHES =================
const twoPi=2*Math.PI,scarf=new Bag();
const loop=(cx,cy,cz,rx,ry,tilt,rW,seed,flat)=>scarf.tube(t=>{const a=t*twoPi+1.12;const x=cx+rx*Math.cos(a),y=cy+ry*Math.sin(a);return[x,y,cz+tilt*(y-cy)+.006*Math.sin(a*2+seed)+.004*Math.sin(a*5+seed)];},v=>rW*(1+.1*Math.sin(v*twoPi*2+seed)+.05*Math.sin(v*twoPi*5+seed*2)),56,150,(u,v)=>{const g=Math.sin(u*twoPi*5+2.2*Math.sin(v*twoPi*2+seed)+seed);return mx(mx(C.red,C.redD,.5*sstep(.1,-1,g)),hex('#e8622e'),.35*sstep(.5,1,g));},{up:[0,0,1],loop:true,flat,mod:(u,v)=>1+.085*Math.sin(u*twoPi*5+2.2*Math.sin(v*twoPi*2+seed)+seed)+.04*Math.sin(u*twoPi*11+3*Math.sin(v*twoPi*3+seed))});
loop(0,.008,1.056,.098,.093,.3,.037,1,1.02);loop(0,.004,1.098,.082,.082,.2,.031,3.4,.95);
// knot and tails at the back left
const knotP=[.055,.105,1.075];scarf.tube(t=>V.add(knotP,[.028*Math.cos(t*Math.PI),.016+.012*Math.sin(t*Math.PI),.03*(t-.5)*2]),v=>.021*(1+.15*Math.sin(v*9)),24,18,(u,v)=>mx(C.red,C.redD,.4*Math.abs(Math.sin(u*twoPi*4))),{mod:(u)=>1+.1*Math.sin(u*twoPi*5)});
const ribbon=(bag,path,wid,wdir,th,nu,nv,col,wave)=>{const e=1e-3;for(const side of[0]){bag.grid(nu*2,nv,(u,v)=>{const k=u*2,top=k<=1,s=top?k:2-k;const c=path(v),d=V.norm(V.sub(path(Math.min(1,v+e)),path(Math.max(0,v-e))));let w=wdir(v);w=V.norm(V.sub(w,V.mul(d,V.dot(w,d))));const n=V.cross(d,w);const off=wave(s,v),W=wid(v,s);const edge=Math.min(1,Math.min(s,1-s)*nu*.9);return V.add(c,V.add(V.mul(w,(s-.5)*W),V.mul(n,off+(top?1:-1)*th*.5*(.35+.65*edge))));},(u,v)=>col(u*2<=1?u*2:2-u*2,v),{closeU:true,capV:true});}};
for(const[k,len,dx,sd]of[[0,.5,.09,0],[1,.38,.2,2.1]]){const pth=spline([[.05+.01*k,.118,1.075],[.06+dx*.35,.165,1.03],[.055+dx*.8,.205,.93-.02*k],[.05+dx*1.1,.19+.03*k,1.075-len*.68],[.045+dx*1.35,.235+.03*k,1.075-len]]);
  ribbon(scarf,pth,(v,s)=>lerp(.04,.115-.015*k,sstep(0,.45,v)),()=>[1,.25,0],.0055,20,64,(s,v)=>{let c=mx(C.red,C.redD,.55*sstep(.2,-1,Math.sin(s*twoPi*2.5+sd+v*2)));if(v>.86&&v<.9)c=C.brass;if(v>.915&&v<.93)c=C.brass;return c;},(s,v)=>.011*sstep(0,.3,v)*Math.sin(s*twoPi*2.1+sd+v*2.4)+.012*v*Math.sin(v*7+s*2+sd));}
emit('Scarf',scarf.out(true),'Cloth');log('scarf');
// Dhoti: loose, gathered under the knee
const dhSdf=(x0,y,z)=>{const x=Math.abs(x0);let l=smin(dh.up(x,y,z),dh.lo(x,y,z),.03);l=smin(l,dh.cuff(x,y,z),.02);let d=smin(l,dh.hip(x,y,z),.045);
  if(Math.abs(d)<.03){const t=clamp((.76-z)/.46),c=legAx(t),a=Math.atan2(y-c[1],x-c[0]);const side=x0<0?1.7:0;
    const drape=Math.sin(a*7+side+(z-.5)*16*Math.cos(a)+1.6*noise(x*7+side,y*7,z*6)),fine=Math.sin(a*17+side*2+(z-.4)*30*Math.sin(a+.6));const g=sstep(.42,.33,z);
    d-=(.0068*(1-Math.sqrt(drape*drape+.02))*1.35-.004)*sstep(.755,.66,z)*(1-g*.35)+.0016*fine*(.4+g);}
  d=Math.max(d,z-.757);d=smax(d,.293-z,.004);
  const inner=Math.min(cone([.1,.004,.40],[.102,.008,.25],.052,.043)(x,y,z));return smax(d,-Math.max(inner,z-.345),.004);};
emit('Dhoti',mesh(dhSdf,[-.225,-.145,.28],[.225,.155,.77],.0027*Q),'Cloth',(x0,y,z)=>{const x=Math.abs(x0);let c=mx(C.ivory,C.ivoryD,.4*clamp(.5+noise(x0*14,y*14,z*9)));if(z<.318)c=C.maroon;if(z>.319&&z<.3245)c=C.brass;return c;});log('dhoti');
// Front pleats and back tuck, sash, knot
const cloth2=new Bag();
{const pth=spline([[0,-.078,.752],[0,-.099,.712],[0,-.1185,.655],[0,-.121,.55],[0,-.114,.44],[0,-.106,.365]]);ribbon(cloth2,pth,v=>lerp(.062,.128,v),()=>[1,0,0],.005,40,60,(s,v)=>{let c=mx(C.ivory,C.ivoryD,.55*sstep(.2,-1,Math.sin(s*twoPi*5)));if(v>.885)c=C.maroon;if(v>.862&&v<.885)c=C.brass;if(v>.955&&v<.968)c=C.brass;return c;},(s,v)=>lerp(.004,.0085,v)*Math.sin(s*twoPi*5)-.014*Math.pow(Math.abs(s-.5)*2,2)*0+.006*v*Math.sin(s*5+v*4)-.012*Math.cos((s-.5)*Math.PI)*-1);}
{const pth=spline([[0,.1,.742],[.004,.128,.68],[.0,.13,.6],[0,.125,.53]]);ribbon(cloth2,pth,v=>lerp(.05,.085,v),()=>[-1,0,0],.005,24,30,(s,v)=>v>.88?C.maroon:mx(C.ivory,C.ivoryD,.5*sstep(.2,-1,Math.sin(s*twoPi*4))),(s,v)=>lerp(.004,.007,v)*Math.sin(s*twoPi*4));}
emit('Pleats',cloth2.out(),'Cloth');
const sash=new Bag();const sashLoop=(cz,rx,ry,til,r,sd)=>sash.tube(t=>{const a=t*twoPi+Math.PI/2;return[rx*Math.cos(a),.006+ry*Math.sin(a),cz+til*rx*Math.cos(a)+.003*Math.sin(3*a+sd)];},v=>r*(1+.05*Math.sin(v*twoPi*4+sd)),40,130,(u,v)=>{const g=Math.sin(u*twoPi*5+1.5*Math.sin(v*twoPi*3+sd));return mx(C.teal,C.tealD,.55*sstep(.2,-1,g));},{up:[0,0,1],loop:true,flat:1.75,mod:(u,v)=>1+.08*Math.sin(u*twoPi*5+1.5*Math.sin(v*twoPi*3+sd))});
sashLoop(.742,.102,.099,.06,.0165,.5);sashLoop(.752,.1045,.1015,-.12,.0125,2);
{const k=[.088,-.07,.742];sash.tube(t=>V.add(k,[.02*Math.cos(t*Math.PI),-.012-.012*Math.sin(t*Math.PI),.022*(t-.5)*2]),v=>.017,24,14,(u)=>mx(C.teal,C.tealD,.5*Math.abs(Math.sin(u*twoPi*3))),{mod:u=>1+.1*Math.sin(u*twoPi*4)});
 for(const[dx,l,sd]of[[.03,.17,0],[.062,.13,1.8]]){const p=spline([[k[0],k[1]-.02,k[2]],[k[0]+dx*.5,k[1]-.045,k[2]-l*.35],[k[0]+dx,k[1]-.045,k[2]-l*.7],[k[0]+dx*1.15,k[1]-.05,k[2]-l]]);ribbon(sash,p,v=>lerp(.026,.05,v),()=>[.8,.6,0],.0045,14,34,(s,v)=>v>.88?C.brass:mx(C.teal,C.tealD,.5*sstep(.2,-1,Math.sin(s*twoPi*2+sd))),(s,v)=>.005*Math.sin(s*twoPi*2+sd+v*2));}}
emit('Sash',sash.out(true),'Cloth');log('sash');
// Wrist bands, ankle wraps
const lea=new Bag(),wrap=new Bag();for(const s of[1,-1]){const a=V.mix(EL,WR,.62),b=V.add(WR,V.mul(aF,.012)),m=p=>[p[0]*s,p[1],p[2]];
  const prof=v=>{const e=Math.min(v,1-v);return lerp(.0355,.0305,v)+.0035*sstep(.11,.05,e)-.03*sstep(.012,0,e)*.18;};
  lea.tube(t=>m(V.mix(a,b,t)),prof,44,40,(u,v)=>{const e=Math.min(v,1-v);let c=mx(C.leather,C.leatherL,.35+.5*noise(u*20,v*9,s));if(e<.1)c=C.leatherL;if(e>.13&&e<.155&&Math.sin(u*twoPi*26)>0)c=C.cream;return c;},{up:[0,1,0]});
  for(let i=0;i<3;i++){const t=.3+i*.2,c=V.mix(a,b,t),o=V.norm(V.sub([.7,-.75,.35],V.mul(aF,V.dot([.7,-.75,.35],aF))));const p=V.add(c,V.mul(o,prof(t)-.0015));lea.tube(k=>m(V.add(p,V.mul(o,k*.0065))),v=>.0075*Math.sqrt(1-v*v*.9),16,6,()=>C.brass,{up:[0,1,0]});}
  // wrapped cloth on the ankle
  const n=5;for(let i=0;i<n;i++){const z=.105+i*.0165;wrap.tube(t=>{const q=t*twoPi;return[s*(AN[0]-.001*i+(.0305+.0012*i)*Math.cos(q)),AN[1]-.0065*(i*.22)+(.0315+.0012*i)*Math.sin(q),z+(i%2?1:-1)*.0045*Math.sin(q+i)];},v=>.0052,14,54,(u,v)=>mx(C.maroon,hex('#4c1018'),.35*(i%2)+.3*Math.abs(Math.sin(u*twoPi))),{flat:2.05});}}
emit('Leather',lea.out(),'Leather');emit('Wraps',wrap.out(),'Cloth');
// Conch on its cord
const con=new Bag(),CO=[.0,-.117,.85],cA=V.norm([.9,-.05,-.42]),cN=V.norm(V.sub([0,-1,.1],V.mul(cA,V.dot([0,-1,.1],cA)))),cS=V.cross(cA,cN),Lc=.13;
const cprof=spline([[.001],[.0085],[.0165],[.0265],[.0295],[.025],[.018],[.0115],[.0075],[.0045]]);
con.grid(64,110,(u,v)=>{const a=u*twoPi,tw=v*twoPi*5.2;let r=cprof(v)[0]*1.2;const sp=(((a-tw)/twoPi)%1+1)%1;const amt=sstep(.62,.3,v);r*=1+.17*amt*(Math.pow(1-sp,2)-.35)+.05*amt*Math.max(0,Math.sin(a*8))*(sp<.25?1:0);const dn=Math.cos(a-.6);if(v>.36&&dn>.55)r*=1-.42*sstep(.55,.95,dn)*sstep(.36,.46,v)*sstep(1,.85,v);if(v>.36&&dn>.2&&dn<.62)r*=1+.16*Math.sin((dn-.2)/.42*Math.PI)*sstep(.36,.5,v);const x=(v-.45)*Lc;return V.add(CO,V.add(V.mul(cA,x),V.add(V.mul(cN,Math.cos(a)*r),V.mul(cS,Math.sin(a)*r))));},(u,v)=>{const a=u*twoPi,dn=Math.cos(a-.6),sp=(((a-v*twoPi*5.2)/twoPi)%1+1)%1;let c=mx(C.shell,hex('#d9b48c'),.55*Math.pow(1-sp,3)*sstep(.62,.3,v)+.25*Math.max(0,noise(u*9,v*14,1)));if(v>.36&&dn>.55)c=mx(c,C.pink,sstep(.55,.85,dn));return c;},{closeU:true,capV:true});
emit('Conch',con.out(),'Shell');
const cord=new Bag();for(const s of[1,-1]){const p=spline([[s*.075,-.06,1.03],[s*.07,-.1,.985],[s*.05,-.12,.94],[s*.036,-.12,.89],[s*.026,-.122,.866+s*-.01]]);cord.tube(t=>{const q=p(t);return t<.8?push(bodySdf0,q,.016):q;},()=>.0036,10,60,(u,v)=>mx(C.leatherL,C.leather,.5+.5*Math.sin(v*150+u*twoPi)),{mod:(u,v)=>1+.14*Math.sin(v*150+u*twoPi)});}
for(const t of[.30,.62]){const c=V.add(CO,V.mul(cA,(t-.45)*Lc)),r=cprof(t)[0]*1.2+.0028;cord.tube(k=>{const a=k*twoPi;return V.add(c,V.add(V.mul(cN,Math.cos(a)*r),V.mul(cS,Math.sin(a)*r)));},()=>.0032,10,40,()=>C.brass,{up:cA,flat:1.6});}
emit('Cord',cord.out(),'Leather');
// Staff
const st=new Bag(),SX=.60,SY=-.05;const nodes=[.18,.42,.66,.9,1.14,1.38];st.tube(t=>[SX+.004*Math.sin(t*5),SY,.0+t*1.62],v=>{const z=v*1.62;let r=.0138;for(const n of nodes)r+=.0032*Math.exp(-(((z-n)/.006)**2));if(z<.05||z>1.57)r=.0172-.004*sstep(1.6,1.62,z);return r;},24,240,(u,v)=>{const z=v*1.62;if(z<.05||z>1.57)return C.brass;let c=mx(C.bamboo,C.bambooD,.35+.4*noise(u*14,z*5,2));for(const n of nodes)c=mx(c,C.bambooD,Math.exp(-(((z-n)/.012)**2)));return c;});
for(let i=0;i<13;i++){const z=.70+i*.0125;st.tube(t=>{const a=t*twoPi;return[SX+.0155*Math.cos(a)+.002,SY+.0155*Math.sin(a),z+.0035*Math.sin(a+i)];},()=>.0036,8,30,()=>mx(C.maroon,C.redD,i%2*.4),{flat:1.9});}
emit('Staff',st.out(),'Wood');log('props');
// ================= SCULPT STROKES for Baku's brushes (points sit on the surface) =================
const on=(f,p)=>push(f,p,0),H=(x,y,z)=>on(headSdf,[x,y,HZ+z]),st2=(op,pts,radius,strength,x={})=>({op,...(Array.isArray(pts[0])?{curve:pts}:{at:pts}),radius,strength,...((radius>.0115&&op!=='crease')||op==='inflate'&&radius>.0085?{topology_aware:false}:{}),...x});
const arc=(r,a0,a1,n,kz=1)=>[...Array(n).keys()].map(i=>{const a=lerp(a0,a1,i/(n-1));return H(EYE[0]+Math.cos(a)*r,-.14,EYE[2]-HZ+Math.sin(a)*r*kz+Math.cos(a)*r*.13);});
const m={mirror:'x'};const HeadS=[st2('inflate',H(.071,-.12,-.044),.034,.0042,m),st2('deflate',H(.098,-.06,.022),.03,.0016,m),
 st2('crease',[H(.034,-.15,-.043),H(.047,-.145,-.056),H(.057,-.135,-.074),H(.057,-.13,-.09)],.0095,.0019,m),
 st2('crease',arc(.036,2.7,.45,9,.86),.0065,.0019,m),st2('crease',arc(.0375,3.5,5.8,8,.8),.0065,.0011,m),
 st2('ridge',[H(.014,-.14,.046),H(.045,-.13,.058),H(.078,-.11,.055)],.015,.0021,m),
 st2('crease',[H(-.02,-.14,-.104),H(0,-.15,-.1015),H(.02,-.14,-.104)],.009,.0017),st2('inflate',H(0,-.14,-.12),.021,.0024),
 st2('crease',[H(.027,-.16,-.034),H(.0335,-.15,-.042),H(.0315,-.15,-.052)],.0055,.0012,m),st2('inflate',H(0,-.17,-.041),.012,.0014),
 st2('deflate',H(0,-.14,.018),.013,.0014),st2('inflate',H(.02,-.155,-.072),.018,.0016,m)];
{const e=(a,b)=>V.add(earC,V.add(V.mul(earS,a),V.add(V.mul(earU,b),V.mul(earN,.004))));HeadS.push(st2('ridge',[[-.014,-.022],[.004,-.012],[.012,.006],[.004,.024]].map(q=>on(headSdf,e(...q))),.009,.0026,m));}
const hn=(f,s,n)=>on(handR,L(f,s,n)),HandS=[];
for(const s of[.03,.0105,-.0105,-.029])HandS.push(st2('ridge',[hn(.012,s*.5,-.03),hn(.045,s*.85,-.03),hn(.072,s,-.03)],.0065,.0011,m),st2('inflate',hn(.078,s,-.03),.008,.0011,m));
HandS.push(st2('crease',[hn(.068,.036,.03),hn(.058,.012,.03),hn(.05,-.012,.03),hn(.052,-.034,.03)],.0055,.0013,m),st2('crease',[hn(.06,.036,.03),hn(.044,.016,.03),hn(.024,.004,.03),hn(.008,.004,.03)],.0055,.0014,m),st2('crease',[hn(.066,-.036,.03),hn(.062,-.012,.03),hn(.07,.01,.03)],.0045,.001,m),st2('inflate',hn(.036,.028,.03),.018,.0016,m));
for(const f of fing)for(const c of[f.b,f.c]){const u=V.mul(V.norm(V.cross(f.dn,pN)),.007);HandS.push(st2('crease',[on(handR,V.add(V.add(c,V.mul(pN,.012)),u)),on(handR,V.add(V.add(c,V.mul(pN,.012)),V.mul(u,-1)))],.0036,.0007,m));}
const F2=(f,s,z)=>on(footS,Fp(f,s,z)),FootS=[];for(const[f,s]of[[.1,.018],[.098,.036],[.09,.052],[.1,0]])FootS.push(st2('ridge',[F2(.04,s*.5,.08),F2(.075,s*.8,.07),F2(f,s,.06)],.0075,.0011,m));FootS.push(st2('inflate',on(footS,[AN[0]+.04,AN[1]-.004,.075]),.016,.0036,m),st2('inflate',on(footS,[AN[0]-.04,AN[1]-.008,.08]),.016,.0036,m));
const DhS=[];for(let i=0;i<14;i++){const a=i/14*twoPi+.2,c=Math.cos(a),s=Math.sin(a);if(s<-.75)continue;const p=(z,k)=>on(dhSdf,[c*.14*k,.006+s*.13*k,z]);DhS.push(st2(i%2?'crease':'ridge',[p(.738,.9),p(.7,1),p(.655+.02*(i%3),1.05)],.015,.0032));}
M.done({strokes:{Head:HeadS,Hands:HandS,Feet:FootS,Dhoti:DhS},closeups:[{label:'face',at:[0,-.05,1.25],size:.5,turn:-28},{label:'face side',at:[0,-.05,1.25],size:.5,turn:85},{label:'eyes',at:[0,-.12,1.255],size:.24},
  {label:'conch and sash',at:[0,-.1,.82],size:.42,turn:20},{label:'hand',at:[-.45,-.03,.56],size:.26},{label:'hand outside',at:[-.45,-.03,.56],size:.26,turn:80},{label:'feet',at:[0,-.08,.1],size:.42,turn:20},{label:'tail and back',at:[0,.2,.8],size:.8,turn:180}]});
```

### Path 2, the whole file of the finished demon. Its sheet is `guide_pictures/krodhasura_sheet.jpg`; put it at `../reference/sheet.png` to get the overlay

```js file=krodhasura.mjs
// krodhasura.mjs: boss demon traced from the concept sheet. Metres, 14 ft tall. +x is his left arm (viewer's right)
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,frameBox,spline,mesh,grad,push,Bag,hex,sdPoly,mirrorX,lathe,scatter,brush,Model,paint,warp,frame,axes,bend,join,both,plate,edgeOf,sheet,spike,hand,grip,cavity,settle,strapOn,ringAt,tooth} from './kit.mjs';
const [,,OUT,q]=process.argv,Q=+(q||1),M=new Model(OUT),TAU=Math.PI*2,mx=(a,b,t)=>V.mix(a,b,clamp(t)),abs=Math.abs,sin=Math.sin,cos=Math.cos;
const K=4.27/607,P=(px,py,y=0,cx=662)=>[(px-cx)*K,y,(712-py)*K]; // sheet pixels -> metres
const C=Object.fromEntries(Object.entries({skin:'#7f828c',skinD:'#4b4e5a',deep:'#1f1f26',mauve:'#6e5a68',scar:'#6e1b16',mouth:'#2a0f10',lip:'#5f5562',nail:'#2c2622',nailT:'#7d6c55',bone:'#d8c49a',boneD:'#7a5f3c',horn:'#7d6b54',hornD:'#2f2620',hair:'#09080a',hairL:'#29262b',
  gold:'#b39661',goldD:'#4a3a22',steel:'#77736d',steelD:'#36322e',steelL:'#c4c2bd',leather:'#5a3f2c',leatherD:'#24170f',red:'#681f1b',redD:'#2c0b0c',fur:'#7c2822',brown:'#3a3029',brownD:'#1a1512',grey:'#8f8a90',cor:'#4a2320',corD:'#190c0c',corL:'#a08064',blood:'#5a0d0c'}).map(([k,v])=>[k,hex(v)]));
const seg=(p,a,b)=>{const d=V.sub(b,a),t=clamp(V.dot(V.sub(p,a),d)/V.dot(d,d));return V.len(V.sub(p,V.add(a,V.mul(d,t))));};
// ================= pose: joints
const GB=[-1.235,-.2,3.51],MB=[1.035,1.1,4.18],SH=V.norm(V.sub(MB,GB)); // mace shaft direction, and where the hand holds it
const HW=.142,HM=.172,HS=.12,HC=.162,H1=grip({at:GB,along:SH,fingers:[-.16,.06,.97],elbow:[-1.06,-.2,2.75],size:HM,r:.067}),KD=V.norm([-.79,0,-.615]),KB=[-.835,-.3,1.862],H2=grip({at:KB,along:KD,fingers:[.25,-.35,-.9],elbow:[-.67,.30,2.46],size:HS,r:.05}),H3={o:[1.135,-.13,1.985],x:V.norm([.04,-.16,-1])};H3.y=V.norm(V.sub([-.62,-.78,0],V.mul(H3.x,V.dot([-.62,-.78,0],H3.x))));H3.z=V.cross(H3.x,H3.y);
const A1={S:[-.57,.02,3.09],E:[-1.06,-.2,2.75],W:H1.o},A2={S:[-.44,.08,3.0],E:[-.68,.30,2.46],W:H2.o},A3={S:[.65,.02,3.16],E:[1.015,.15,2.62],W:H3.o};
// ================= clay: arms with real muscle groups
function arm({S,E,W},big=1){const d1=V.norm(V.sub(E,S)),d2=V.norm(V.sub(W,E)),L1=V.len(V.sub(E,S)),L2=V.len(V.sub(W,E));let i=V.sub(d2,V.mul(d1,V.dot(d1,d2)));i=V.len(i)<.15?[0,-1,0]:V.norm(i);const h=V.norm(V.cross(d1,i)),i2=V.norm(V.sub(i,V.mul(d2,V.dot(i,d2)))),h2=V.cross(d2,i2),at=(o,...m)=>m.reduce((p,[v,k])=>V.add(p,V.mul(v,k)),o),s=S[0]<0?-1:1,out=V.norm(V.sub([s,-.12,.35],V.mul(d1,V.dot([s,-.12,.35],d1)))),oc=V.cross(d1,out),b=big,fl=clamp((1-V.dot(d1,d2))/1.4),g=.87*big;
  const pr=[[cone(S,E,.125*b,.088*b),0],[frameEll(at(S,[out,.055*b],[d1,.1]),[d1,out,oc],[.25*b,.145*b,.165*b]),.045],[frameEll(at(S,[out,.03],[oc,.1*b],[d1,.1]),[d1,out,oc],[.21*b,.12*b,.1*b]),.03],[frameEll(at(S,[out,.03],[oc,-.1*b],[d1,.1]),[d1,out,oc],[.21*b,.12*b,.1*b]),.03],
    [frameEll(at(S,[d1,L1*(.56+.04*fl)],[i,(.082+.052*fl)*b],[h,.036*b]),[d1,i,h],[(.215-.03*fl)*b,(.098+.022*fl)*b,(.08+.012*fl)*b]),.02],[frameEll(at(S,[d1,L1*(.55+.04*fl)],[i,(.075+.046*fl)*b],[h,-.044*b]),[d1,i,h],[(.205-.03*fl)*b,(.092+.02*fl)*b,(.074+.012*fl)*b]),.016],[frameEll(at(S,[d1,L1*.52],[i,-.07*b],[h,.055*b]),[d1,i,h],[.25*b,.09*b,.08*b]),.035],[frameEll(at(S,[d1,L1*.46],[i,-.075*b],[h,-.055*b]),[d1,i,h],[.24*b,.095*b,.08*b]),.03],
    [sph(at(E,[i,-.045*b]),.066*b),.03],[cone(E,at(W,[d2,-.05]),.09*g,.082*g),.045],[frameEll(at(E,[d2,L2*.24],[h2,.055*g],[i2,.02]),[d2,h2,i2],[.23*g,.085*g,.1*g]),.03],[frameEll(at(E,[d2,L2*.25],[h2,-.058*g],[i2,.01]),[d2,h2,i2],[.24*g,.08*g,.098*g]),.028],[frameEll(at(E,[d2,L2*.2],[i2,-.05*g]),[d2,h2,i2],[.22*g,.07*g,.06*g]),.028],[cone(at(E,[d2,L2*.7]),at(W,[d2,-.07]),.085*g,.074*g),.05]];
  const ca=cone(S,E,.24*b,.2*b),cb=cone(E,W,.2*b,.16*b);const some=(m,n)=>(x,y,z)=>{let d=9;for(let k=m;k<n;k++)d=smin(d,pr[k][0](x,y,z),.03);return d;};if(process.env.LENGTHS)console.error('ARM upper',L1.toFixed(2),'fore',L2.toFixed(2),'wrist',W.map(v=>v.toFixed(2)).join());return{d1,d2,i,h,i2,h2,L1,L2,S,E,W,up:some(0,8),fore:some(9,pr.length),f:(x,y,z)=>{const c=Math.min(ca(x,y,z),cb(x,y,z));if(c>.16)return c;let d=pr[0][0](x,y,z);for(let k=1;k<pr.length;k++)d=smin(d,pr[k][0](x,y,z),pr[k][1]*(k===4||k===5?.55:k===6||k===7?.7:1));return d;}};}
const a1=arm(A1,1.32),a2=arm(A2,1.22),a3=arm(A3,1.32);
// ================= clay: torso
const sy=.02,torsoP=[[ell([0,.05,2.95],[.51,.33,.47]),0],[ell([0,.02,2.45],[.42,.295,.46]),.12],[ell([0,.03,2.08],[.43,.31,.3]),.08],[cone([0,.07,3.2],[.52,.05,3.17],.235,.17),.1],[cone([.05,.13,3.52],[.5,.09,3.27],.115,.09),.07],[cone([0,.08,3.2],[0,.03,3.62],.2,.18),.06],
  [cone([.17,.03,3.6],[.045,-.2,3.31],.042,.034),.035],[cone([.06,-.215,3.285],[.47,-.105,3.33],.026,.03),.06],
  [frameEll([.235,-.235,3.03],[V.norm([1,.25,.12]),V.norm([-.25,1,0]),[0,0,1]],[.3,.14,.195]),.05],[frameEll([.3,-.225,2.95],[V.norm([1,.3,.25]),V.norm([-.3,1,0]),[0,0,1]],[.2,.12,.12]),.05],
  [ell([.43,.13,2.9],[.17,.24,.4]),.07],[ell([.26,.275,3.08],[.2,.1,.18]),.03],[ell([.25,.255,2.76],[.16,.11,.26]),.03],[cone([.095,.235,2.25],[.085,.29,3.1],.085,.075),.08],[ell([.36,-.04,2.5],[.125,.22,.23]),.06],
  ...[0,1,2].map(i=>[frameEll([.385-.024*i,-.13-.034*i,2.85-.095*i],[V.norm([.5,-.75,-.4]),V.norm([.8,.55,0]),V.norm([.2,-.3,.9])],[.12,.06,.047]),.055])],
  absP=[[2.775,.1,.066,-.262],[2.64,.103,.063,-.268],[2.505,.1,.063,-.268],[2.35,.094,.085,-.25]].map(([z,x,rz,y])=>frameBox([x,y,z],[V.norm([1,.28,0]),V.norm([-.28,1,0]),[0,0,1]],[.092,.05,rz],.045));
const torso=(x,y,z)=>{let d=torsoP[0][0](x,y,z);if(d>.7)return d-.3;for(let k=1;k<torsoP.length;k++)d=smin(d,torsoP[k][0](x,y,z),torsoP[k][1]*1.5);let a=9;for(const f of absP)a=Math.min(a,f(x,y,z));d=smin(d,a,.06);
  if(y<0)d+=.009*Math.exp(-((x/.024)**2))*sstep(2.2,2.35,z)*sstep(3.28,3.18,z);else d+=.03*Math.exp(-((x/.03)**2))*sstep(2.2,2.4,z)*sstep(3.4,3.2,z);
  if(y<-.1){d-=.012*Math.exp(-((x-.335)**2+(z-2.945)**2)/.00022);d+=.015*Math.exp(-(x*x+(z-2.405)**2)/.0004);}return d;};
// ================= clay: head (HY pushes it forward like the drawing)
const HY=.09,hp=(x,y,z)=>[x,y-HY,z],EYE=[.1,-.168,3.83];
const earD=V.norm([.15,.03,.205]),earN=V.norm(V.sub([.5,-.85,.05],V.mul(earD,V.dot([.5,-.85,.05],earD)))),earA=V.cross(earN,earD),earB=[.185,.015,3.745],eP=(u,a,n)=>V.add(earB,V.add(V.mul(earD,u),V.add(V.mul(earA,a),V.mul(earN,n))));
const headP=[[ell([0,.06,3.965],[.2,.245,.215]),0],[ell([0,-.05,3.77],[.182,.205,.23]),.06],[ell([0,-.085,3.605],[.176,.172,.11]),.05],[sph([.15,-.015,3.65],.08),.05],[ell([.137,-.172,3.775],[.06,.056,.04]),.03],[cone([.02,-.25,3.858],[.112,-.2,3.9],.038,.034),.035],[cone([.112,-.2,3.9],[.138,-.13,3.89],.034,.02),.08],[ell([0,-.225,3.88],[.035,.03,.05]),.03],
  [cone([0,-.238,3.862],[0,-.276,3.79],.03,.042),.025],[ell([0,-.297,3.768],[.043,.036,.03]),.02],[ell([.054,-.264,3.757],[.037,.04,.031]),.012],[ell([.075,-.215,3.7],[.088,.078,.052]),.035],[ell([0,-.19,3.535],[.072,.062,.045]),.04],[ell([.135,-.1,3.7],[.045,.09,.075]),.04]],
  lipL=[[0,-.272,3.588],[.055,-.266,3.582],[.105,-.243,3.562],[.152,-.195,3.53]],lipU=[[0,-.278,3.702],[.055,-.272,3.704],[.11,-.246,3.69],[.156,-.19,3.625]],lips=[lipL,lipU].map((l,k)=>l.slice(1).map((p,i)=>cone(l[i],p,(k?.015:.022)*(1-.18*i),(k?.015:.022)*(1-.18*(i+1))))).flat(),
  ear=[cone(earB,eP(.1,.0,0),.034,.04),frameEll(eP(.115,-.004,0),[earD,earA,earN],[.13,.052,.02]),cone(eP(.13,0,0),eP(.275,-.004,.005),.026,.003)],earC=frameEll(eP(.12,-.004,.021),[earD,earA,earN],[.105,.034,.016]);
const mouthD=(x,y,z)=>{const zz=z+2.6*x*x;return Math.max(ell([0,-.25,3.645],[.15,.17,.046])(x,y,zz),y+.165);};
const eyeU=(x,z)=>{const u=x-EYE[0],w=z-EYE[2]+.004-.34*u;return abs(w)-.0175*(1-(u/.047)**2)-(w>0?-.002:.001);};
const head=(x,y0,z)=>{const y=y0+HY;let d=headP[0][0](x,y,z);if(d>.45)return d-.2;for(let k=1;k<headP.length;k++)d=smin(d,headP[k][0](x,y,z),headP[k][1]*1.4);
  d=smax(d,-ell([.1,-.262,3.83],[.058,.045,.026])(x,y,z),.03);d=smin(d,sph(EYE,.054)(x,y,z),.012);
  d+=.013*Math.exp(-((seg([x,y,z],[.092,-.262,3.765],[.172,-.19,3.625])/.021)**2));d+=.012*Math.exp(-((seg([x,y,z],[.017,-.27,3.86],[.03,-.24,3.93])/.008)**2));for(const h of[0,.018,.036])d+=.009*Math.exp(-((seg([x,y,z],[0,-.275,3.81+h],[.05,-.25,3.828+h])/.006)**2));
  d=smax(d,-mouthD(x,y,z),.012);let l=9;for(const s of lips)l=smin(l,s(x,y,z),.01);d=smin(d,l,.016);
  if(y<-.1)d=smax(d,-Math.max(eyeU(x,z)*.8,y+.12),.006);d=smax(d,-sph(EYE,.0475)(x,y,z),.003);d=smax(d,-ell([.032,-.302,3.742],[.018,.024,.0125])(x,y,z),.008);
  let e=9;for(const s of ear)e=smin(e,s(x,y,z),.03);e=smax(e,-earC(x,y,z),.022);return smin(d,e,.025);};
// scars: red cuts traced on the front (sheet pixels from the enlarged crop) and on the back
const cp=(x,y)=>[(370+x/3-660)*K,(712-40-y/3)*K],SC=[[[690,690],[725,715],[765,745]],[[955,690],[1010,712],[1055,700]],[[760,775],[785,800],[800,835]],[[925,850],[950,815],[985,775]],[[880,880],[905,868],[945,875]],[[800,985],[830,1000],[870,970]],[[1000,1000],[1050,985]],[[690,880],[735,905]],[[1030,860],[1080,900]],[[740,640],[760,665]],[[940,960],[960,1010],[950,1040]]].map(l=>l.map(([a,b])=>cp(a,b)));
const SB=[[[-.2,3.12],[-.13,3.02],[-.1,2.93]],[[.12,2.75],[.2,2.68]],[[.28,3.0],[.33,2.9],[.36,2.78]],[[-.33,2.85],[-.27,2.72]]],armSc=[[[1.02,3.0],[.96,2.88]],[[-.9,2.78],[-.8,2.7]],[[.8,2.85],[.9,2.76],[.93,2.68]]];
const lineD=(L,x,z)=>{let d=9;for(const l of L)for(let i=1;i<l.length;i++){const[ax,az]=l[i-1],[bx,bz]=l[i],ex=bx-ax,ez=bz-az,t=clamp(((x-ax)*ex+(z-az)*ez)/(ex*ex+ez*ez)),w=1+.9*((i-1+t)/(l.length-1)*2-1)**2;d=Math.min(d,Math.hypot(x-ax-ex*t,z-az-ez*t)*w);}return d;};
const scarD=(x,y,z)=>{const j=.012*noise(x*28,y*28,z*28);return z>3.3?9:y<.02?Math.min(lineD(SC,x+j,z+j),lineD(armSc,x+j,z)):lineD(SB,x+j,z);};
const skin=(x0,y,z)=>{const x=abs(x0);let d=torso(x,y,z);if(z>3.3)d=smin(d,head(x,y,z),.07);const a=x0<0?smin(a1.f(x0,y,z),a2.f(x0,y,z),.05):a3.f(x0,y,z);d=smin(d,a,.075);if(abs(d)<.02){d+=.004*noise(x0*9,y*9,z*9)*.6;const s=scarD(x0,y,z);if(s<.02)d+=.006*Math.exp(-((s/.007)**2));}return d;};
const scalp=(x,y,z)=>{const y2=y+HY;return z-lerp(4.0,3.72,sstep(-.12,.1,y2))+(abs(x)-.18)*.3;};
const skinCol=(x0,y,z)=>{const x=abs(x0),y2=y+HY,n=noise(x0*6,y*6,z*6),n2=noise(x0*22,y*22,z*22);let c=mx(C.skin,C.skinD,.42+.75*n+.45*n2);const cv=cavity(skin,[x0,y,z],.03),c2=cavity(skin,[x0,y,z],.009);c=mx(C.deep,c,.05+.95*sstep(.3,1.0,cv));c=mx(C.deep,c,.35+.65*sstep(.35,.95,c2));c=mx(c,V.mul(C.skin,1.3),.25*sstep(.97,1,cv)+.3*sstep(.1,.5,n2)*sstep(.9,1,cv));
  c=mx(c,C.mauve,.35*sstep(.1,.5,noise(x0*4+9,y*4,z*4)));const s=scarD(x0,y,z);if(s<.03)c=mx(c,C.scar,.95*sstep(.012,.004,s)+.35*sstep(.03,.008,s));
  if(z>3.45){const e=Math.hypot(x-EYE[0],(z-EYE[2])*1.25);if(y2<-.13)c=mx(c,hex('#7a2412'),.8*sstep(.075,.035,e));if(mouthD(x,y2,z)<.006&&y2>-.262)c=mx(C.mouth,c,sstep(.001,.012,mouthD(x,y2,z)));let l=9;for(const q2 of lips)l=Math.min(l,q2(x,y2,z));c=mx(C.lip,c,sstep(-.004,.006,l)*.9+.1);if(z>3.9||y2>-.05)c=mx(c,C.hair,sstep(-.02,.04,scalp(x,y,z)));let er=Math.min(...ear.map(f=>f(x,y2,z)));if(er<.012)c=mx(c,C.mauve,.6*sstep(.02,-.002,earC(x,y2,z))+.2);if(y2<-.02&&z<3.6)c=mx(c,C.hair,.55*sstep(3.57,3.5,z)*sstep(3.44,3.48,z));}
  return c;};
const ZC=3.41;
M.part('Body','Hide',()=>mesh((x,y,z)=>smax(smax(skin(x,y,z),z-ZC,0),1.86-z,0),[-1.5,-.66,1.8],[1.4,.62,3.5],.0095*Q),skinCol);
M.part('Head','Hide',()=>mesh((x,y,z)=>smax(skin(x,y,z),ZC-.006-z,0),[-.52,-.56,3.35],[.52,.42,4.28],.0048*Q),skinCol);
// ================= hands: gripping the mace, gripping the sword, open claw
const hands=[[H1,hand({bar:H1.bar,thumb:'fist',spread:.02,thick:1.08,wrist:H1.wrist}),0,HM],[H2,hand({bar:H2.bar,thumb:'hilt',spread:.02,thick:1.08,wrist:H2.wrist}),0,HS],[H3,hand({curl:[[.14,.5,.72],[.1,.42,.66],[.12,.46,.66],[.2,.52,.66]],spread:.18,lens:.8,thick:1.28,wrist:1.2,thumb:[[.3,.7,.3],[.72,1.22,.55],[1.28,1.44,.78],[1.62,1.3,1.05]]}),1,HC]];
M.part('Hands','Hide',()=>join(hands.map(([F,h,cor,sz])=>warp(paint(mesh(h.f,h.lo,h.hi,.036*Q),(x,y,z)=>{const cv=cavity(h.f,[x,y,z],.16),n=noise(x*2,y*2,z*2);let c=mx(C.skin,C.skinD,.4+.9*n);c=mx(C.deep,c,.1+.9*sstep(.2,.95,cv));const far=sstep(1.6,3.6,Math.hypot(x,z));c=mx(c,C.skinD,.4*far);if(cor){c=mx(c,mx(V.mul(C.corD,1.3),C.cor,.35+.5*n),.94*sstep(.6,2.6,Math.hypot(x,z*1.2)+.9*n));c=mx(c,C.scar,.75*sstep(.32,.5,noise(x*3.1+5,y*3.1,z*3.1))*sstep(.3,1.5,x));}return c;}),frame(F.o,F.x,F.y,F.z,sz)))));
M.part('Claws','Shell',()=>{const b=new Bag();for(const[F,h,cor,sz]of hands){const w=frame(F.o,F.x,F.y,F.z,sz);for(const t of h.tips){const L=cor?(t===h.tips[4]?1.3:1.15):t===h.tips[4]?1.0:.42,a=V.sub(t.p,V.mul(t.d,t.r*.7)),m=V.add(V.add(t.p,V.mul(t.d,L*.55)),V.mul(t.n,.16)),e=V.add(V.add(t.p,V.mul(t.d,L*.95)),V.mul(t.n,-L*.32));spike(b,w(...a),w(...m),w(...e),t.r*(cor?.98:.8)*sz,(u,v)=>mx(mx(C.nail,C.nailT,.45),C.nail,v*1.3+(cor?.5:0)),{nu:14,nv:18});}}return b.out();});
// ================= eyes, teeth, tusks, horns
M.part('Eyes','Glow',()=>{const b=new Bag();for(const s of[-1,1]){const c=hp(s*EYE[0],EYE[1],EYE[2]);b.grid(40,28,(u,v)=>{const a=u*TAU,t=v*1.5,r=.0465;return V.add(c,[sin(t)*cos(a)*r,-cos(t)*r,sin(t)*sin(a)*r]);},(u,v)=>mx(mx(hex('#ffc04a'),hex('#ff6208'),sstep(.06,.28,v)),hex('#5a0c02'),sstep(.28,.6,v)),{closeU:true});}return b.out();});
M.part('Teeth','Shell',()=>{const b=new Bag(),tc=(u,v)=>mx(C.boneD,C.bone,sstep(.0,.45,v)),yf=x=>-.243+2.4*x*x;for(const s of[-1,1]){
  [[.0155,.04,.0158],[.0465,.041,.0158],[.077,.068,.0172],[.105,.042,.014],[.128,.034,.011]].forEach(([x,l,r],i)=>{const zt=3.705-2.2*x*x,a=hp(s*x,yf(x),zt),e=hp(s*x*1.02,yf(x)-.004,zt-l-.008);i===2?spike(b,a,V.mix(a,e,.5),e,r*1.05,tc,{nv:14}):tooth(b,a,e,r*1.02,tc);});
  [[.0155,.045,.0158],[.0465,.046,.0158],[.077,.046,.0158],[.146,.026,.01]].forEach(([x,l,r])=>{const zt=3.582-2.5*x*x,a=hp(s*x,yf(x)+.004,zt),e=hp(s*x,yf(x),zt+l+.012);tooth(b,a,e,r*1.02,tc);});
  spike(b,hp(s*.106,-.222,3.53),hp(s*.126,-.34,3.6),hp(s*.166,-.29,3.775),.035,(u,v)=>mx(mx(C.boneD,C.bone,sstep(.1,.5,v)),C.boneD,.25*sin(u*TAU*5)),{nu:22,nv:36,mod:(u,v)=>1+.03*sin(u*TAU*5)});}return b.out();});
const hornP=[[.13,-.05,3.985],[.2,-.045,4.005],[.325,.03,4.06],[.44,.14,4.17],[.462,.22,4.31],[.385,.25,4.42],[.318,.235,4.5],[.345,.2,4.6]].map(p=>[p[0],p[1]-HY*.6,p[2]]);
M.part('Horns','Shell',()=>{const b=new Bag();for(const s of[-1,1]){const c=spline(hornP.map(p=>[p[0]*s,p[1],p[2]])),rg=v=>{const f=(v*24)%1;return f<.7?f/.7:(1-f)/.3;};b.tube(c,v=>.084*Math.pow(1-v*.985,.78),40,260,(u,v,p)=>{const g=rg(v)*(1-sstep(.75,.95,v))+sstep(.75,.95,v)*.5;return mx(mx(C.hornD,C.horn,.15+.85*g+.35*noise(p[0]*30,p[1]*30,p[2]*30)),C.hornD,sstep(.72,1,v)*.8+.5*sstep(.12,0,v));},{mod:(u,v)=>1+(.10*rg(v)-.03+.035*sin(u*TAU*3+v*9))*(1-sstep(.7,.95,v))});}return b.out();});
// ================= hair
const R=rng(77),rr=(a,b)=>a+(b-a)*R(),hairC=(k)=>(u,v,p)=>mx(C.hair,C.hairL,.15+.5*noise(p[0]*30+k,p[1]*30,p[2]*14)+.25*sin(u*TAU)),beads=[];
const shaft=t=>V.add(GB,V.mul(SH,t)),shaftClear=(p,r)=>{const d=V.sub(p,GB),t=V.dot(d,SH),c=V.sub(d,V.mul(SH,t)),l=V.len(c);return l<r&&t>.4&&t<2.3?V.add(p,V.mul([c[0]/l,c[1]/l,c[2]/l],r-l)):p;};
const dreads=[];{const add=(pts,r,k=1)=>{const o={r,ph:rr(0,9),k:rr(8,15)};o.c=spline(pts.map((p,i)=>i<1?p:shaftClear(settle(skin,p,r*1.15*k),.072+r)));dreads.push(o);};
  const onSkull=(a,z,r)=>{const e=Math.sqrt(Math.max(.02,1-((z-3.965)/.215)**2));return V.add(push((x,y,zz)=>head(abs(x),y,zz),[sin(a)*.2*e,-.03+cos(a)*.24*e,z],r*.8),[0,0,0]);};
  for(let row=0;row<5;row++){const n=[13,14,13,11,8][row];for(let i=0;i<n;i++){const f=(i+.5*(row%2)+rr(-.15,.15))/(n-1)*2-1,a=f*[1.62,1.7,1.6,1.45,1.2][row],z0=[3.86,3.96,4.05,4.12,4.16][row],r=rr(.021,.032),w=.02*row,end=rr(2.98,3.28)+(abs(f)>.7?.05:0),sw=rr(-.05,.05),dx=sin(a),dy=cos(a),pts=[onSkull(a*(1-.12*row),z0+.02,-.01)];
    if(z0>4)pts.push(onSkull(a,3.98,r+w));pts.push(onSkull(a,3.84,r+w+.012));pts.push([dx*(.235+w)+sw*.3,-.03+dy*(.265+w),3.66],[dx*(.27+w)+sw,-.0+dy*(.3+w),3.46],[dx*(.31+w)+sw*1.6,.03+dy*(.36+w),(3.46+end)/2],[dx*(.33+w)+sw*2.2,.03+dy*(.38+w),end]);add(pts,r);}}
  for(const s of[-1,1])for(const[x,y,e,r]of[[.235,-.12,3.03,.034],[.285,-.05,3.12,.027],[.205,-.06,3.2,.022],[.31,.03,3.05,.025]]){add([[s*.185,-.03,3.88],[s*(x+.0),y*.3,3.74],[s*(x+.015),y*.8,3.52],[s*(x+.02),y-.2,3.32],[s*(x+.0),y-.26,3.16],[s*(x-.01),y-.27,e]],r);dreads.at(-1).front=1;}}
M.part('Dreads','Hair',()=>{const b=new Bag();for(const{c,r,ph,k}of dreads)b.tube(c,v=>r*(1-.45*v*v)*(v>.94?Math.sqrt(Math.max(.02,(1-v)/.06)):1),12,72,hairC(ph),{strand:true,mod:(u,v)=>1+.16*sin(v*k*TAU*.8+u*TAU*2+ph)+.12*noise(v*18+ph,u*3,ph)});return b.out();});
M.part('TopHair','Hair',()=>{const b=new Bag(),pts=mesh((x,y,z)=>smax(head(abs(x),y,z),3.9-z,0),[-.3,-.42,3.88],[.3,.34,4.24],.012,1);return scatter(b,(x,y,z)=>head(abs(x),y,z),pts.p,.02,p=>scalp(p[0],p[1],p[2])<.02||p[2]<3.915||abs(p[0])>.212?null:{dir:V.norm([p[0]*1.2,1,.12-(p[1]>.05?.9:0)]),len:.15,w:.013,lift:.17,thick:.7,col:(v,g)=>mx(C.hair,C.hairL,.25+.5*v*g)},rng(9),{seg:8,ns:8}),b.out();});
M.part('Beard','Hair',()=>{const b=new Bag(),f=(x,y,z)=>head(abs(x),y,z),pts=mesh(f,[-.24,-.42,3.45],[.24,.04,3.9],.008,1);
  scatter(b,f,pts.p,.0118,p=>{const x=abs(p[0]),y=p[1]+HY,z=p[2];let l=9;for(const s of lips)l=Math.min(l,s(x,y,z));const top=lerp(3.56,3.79,sstep(.1,.18,x))+.05*noise(p[0]*40,y*40,z*9);if(l<.006||z>top||y>.06||(y>-.02&&z<3.6&&x<.09))return null;const ch=sstep(.13,.03,x)*sstep(3.6,3.54,z);return{dir:[p[0]*.6,-.35-.3*ch,-1],len:lerp(.075,.13,ch),w:.0085,lift:.22,thick:.65,col:(v,g)=>mx(C.hair,C.hairL,.2+.55*g*v)};},rng(4),{seg:7,ns:6});
  for(let i=0;i<46;i++){const u=rr(-1,1),v=rr(0,1),a=push(f,[u*.085,-.3-HY+.02*v,3.5+.05*v]),L=lerp(.19,.1,abs(u))*rr(.8,1.15);b.lock(a,V.add(a,[u*.03,-.035,-L*.45]),V.add(a,[u*.01-a[0]*.45,-.0+rr(-.015,.03),-L]),[0,-1,.1],.012,.009,(v2,g)=>mx(C.hair,C.hairL,.15+.5*g),{seg:10,ns:8});}
  scatter(b,f,pts.p,.0058,p=>{const x=abs(p[0]),y=p[1]+HY,z=p[2],t=(x-.025)/.13;if(t<0||t>1||y>-.12)return null;const zc=lerp(3.862,3.925,t);return abs(z-zc)<lerp(.019,.011,t)?{dir:[Math.sign(p[0])*1,.2,.4+.5*t],len:.055,w:.0062,lift:.25,thick:.7,col:()=>C.hair}:null;},rng(6),{seg:6,ns:6});return b.out();});
// ================= paint for metal, leather
const gold=(f,d=.014)=>(x,y,z)=>{const n=noise(x*24,y*24,z*24),cv=cavity(f,[x,y,z],d),c2=cavity(f,[x,y,z],d*3.5);return mx(C.goldD,mx(C.gold,C.goldD,.18+.5*n),(.06+.94*sstep(.3,.95,cv))*(.3+.7*sstep(.2,.9,c2)));};
const goldAt=(x,y,z,k=1)=>mx(C.goldD,C.gold,k*(.75+.5*noise(x*30,y*30,z*30))),steelAt=(x,y,z,k=1)=>mx(C.steelD,C.steel,k*(.6+.7*noise(x*11,y*11,z*11)+.35*noise(x*40,y*40,z*40)));
const leaCol=(s,v)=>{const e=Math.min(s,1-s);return e<.1?mx(C.leather,C.goldD,.3):mx(C.leatherD,C.leather,.35+.65*sstep(.1,.25,e)+.3*noise(s*5,v*40,2));},bandGold=(s,v)=>{const e=Math.min(s,1-s),z=abs(((v*22)%1)*2-1);return e<.2?mx(C.goldD,C.gold,sstep(0,.08,e)):abs(s-.2-.6*z)<.09?C.gold:mx(C.leatherD,C.leather,.5);};
// steel plate, gold rim, raised tear studs. studs: [x,y,size]
function armour(poly,{rim=.022,studs=[],tint=null,all=false,...o}={}){const st=(x,y)=>{let b=9;for(const[a,c,s]of studs){const u=(x-a)/(s*.62),v=(y-c)/s;b=Math.min(b,(abs(u)+abs(v))*.92);}return b;},r0=o.relief;
  const m=plate(poly,{rim,rimH:.009,h:.005*Q,...o,relief:(x,y,e)=>(r0?r0(x,y,e):0)+.010*sstep(1.15,.95,st(x,y))-.006*sstep(.62,.5,st(x,y))+.012*Math.max(0,.45-st(x,y)),top:.03+(o.top||0)});
  return paint(m,(x,y,z)=>{const e=edgeOf(poly,x,y),s=st(x,y),g=e<rim*1.02||(s<1.2&&s>.55)||all,cr=Math.exp(-(((e-rim*1.15)/.007)**2));let c=g?goldAt(x,y,z):tint?tint(x,y,z):steelAt(x,y,z);if(s<=.55)c=mx(C.boneD,C.bone,.4);return mx(c,C.leatherD,.8*cr+.35*sstep(.3,.6,noise(x*17,y*17,z*17+5)));});}
const put=(m,O,N,up=[0,0,1],bd=null)=>{const[X,Y,Z]=axes(N,up),f=frame(O,X,Y,Z);return warp(m,bd?(x,y,z)=>f(...bd(x,y,z)):f);},flip=m=>warp(m,(x,y,z)=>[-x,y,z]),pair=m=>join([m,flip(m)]);
const torus=(b,c,X,Y,rx,ry,r,col,nu=10,nv=40)=>b.tube(t=>V.add(c,V.add(V.mul(X,cos(t*TAU)*rx),V.mul(Y,sin(t*TAU)*ry))),()=>r,nu,nv,col,{loop:true,up:V.cross(X,Y)});
const disc=(b,c,n,R0,col)=>lathe(b,[[.001,.3],[.2,.28],[.3,.15],[.44,.13],[.52,.24],[.62,.24],[.7,.13],[.86,.13],[.93,.23],[1,.16],[1,-.12]].map(([a,h])=>[a*R0,h*R0]),c,col,{axis:n,nu:36,nv:60});
const spiral=(x,y,cx,cy,r,turns=1.6,dir=1)=>{const u=x-cx,v=y-cy,q=Math.hypot(u,v)/r;if(q>1.05)return 9;const a=(Math.atan2(v,u)*dir/TAU+1)%1;let d=9;for(let k=0;k<3;k++){const w=(a+k)/turns;if(w<=1)d=Math.min(d,abs(q-w)*r);}return d;};
// ================= crown
const crP=both([[0,.64],[.056,.475],[.03,.41],[.062,.36],[.042,.30],[.055,.24],[.095,.215],[.128,.255],[.118,.315],[.148,.37],[.168,.475],[.19,.355],[.2,.29],[.186,.24],[.225,.2],[.262,.155],[.295,.185],[.32,.12],[.36,.08],[.43,.085],[.375,.02],[.34,-.045],[.26,-.04],[.19,-.005],[.13,.045],[.07,.04],[0,-.02]]),crW=(x,y,z)=>{const th=x/.24,o=.02+z+Math.max(0,y)*.07;return[(.21+o)*sin(th),-.03-(.262+o)*cos(th),3.9+y];};
const skull=(x0,y,z)=>{const x=abs(x0);let d=smin(ell([0,.2,0],[.6,.62,.6])(x,y,z),ell([0,-.35,.15],[.38,.42,.38])(x,y,z),.25);d=smin(d,ell([.33,-.1,.3],[.16,.12,.2])(x,y,z),.12);d=smax(d,-ell([.24,.04,.56],[.17,.17,.26])(x,y,z),.06);d=smax(d,-ell([0,-.2,.6],[.07,.12,.2])(x,y,z),.04);return d+.035*Math.exp(-((((x*8)%1-.5)/.22)**2))*sstep(-.36,-.42,y)*sstep(-.8,-.7,y)*sstep(0,.3,z)+.05*Math.exp(-(((y+.55)/.03)**2))*sstep(0,.3,z);};
M.part('Crown','Metal',()=>{const rel=(x0,y,e)=>{const x=abs(x0),s=Math.min(spiral(x,y,.1,.115,.05,1.7),spiral(x,y,.215,.075,.05,1.7,-1),spiral(x,y,.3,.03,.036,1.4));return .009*sstep(.009,.004,s)+.007*sstep(.004,.0,abs(Math.hypot(x,(y-.12)*.85)-.068)-.004)+.01*sstep(1,.6,Math.min(Math.hypot(x/.018,(y-.33)/.024),Math.hypot(x/.02,(y-.47)/.04),Math.hypot((x-.165)/.014,(y-.21)/.018)));};
  const m=plate(crP,{th:.013,rim:.011,rimH:.006,h:.0036*Q,relief:rel,top:.02});paint(m,(x,y,z)=>{const e=edgeOf(crP,x,y),r=rel(x,y,e);return mx(C.goldD,goldAt(x,y,z),.22+.78*Math.max(sstep(.014,.008,e),sstep(.002,.007,r)));});
  const sk=paint(mesh(skull,[-.8,-1,-.8],[.8,1,.8],.035*Q),gold(skull,.12)),b=new Bag();for(let i=-16;i<=16;i++){const s=i*.021,y=abs(s)<.1?lerp(-.0,.055,sstep(0,.075,abs(s))):lerp(.055,-.025,sstep(.12,.33,abs(s))),c=crW(s,y+.012,.016);b.tube(t=>V.add(c,[0,-.0,(t-.5)*.012]),v=>.006*Math.sqrt(Math.max(.03,1-(2*v-1)**2)),8,6,()=>C.gold);}
  return join([warp(m,crW),warp(sk,(x,y,z)=>crW(x*.052,.118+y*.056,.012+z*.05)),b.out()]);});
// ================= rings, beads, necklaces
const front=dreads.filter(d=>d.front);
M.part('Rings','Metal',()=>{const b=new Bag(),g=(u,v,p)=>goldAt(...p);for(const s of[-1,1])torus(b,[s*.212,-.105,3.672],[s*.8,-.6,0],[0,0,1],.03,.038,.0062,g);
  const bead=(d,v,l)=>{const L=l/1.1;b.tube(t=>d.c(v+(t-.5)*L),t=>d.r*(1.22+.16*sin(t*TAU*3-1.2))*(1-.3*v),18,26,g);};for(const d of front){const v=d.r>.03?.42:.5;if(d.r<.0265||(d.r<.03&&d.r>.0265&&0))continue;bead(d,v,d.r>.03?.1:.05);if(d.r>.03)bead(d,.8,.035);}dreads.forEach((d,i)=>{if(!d.front&&i%4===1)bead(d,.55+.3*((i*.37)%1),.05);});return b.out();});
const neck=(z0,z1,x,yf)=>{const n=40,p=[];for(let i=0;i<=n;i++){const a=i/n*TAU,k=(1-cos(a))/2;p.push(push(skin,[x*sin(a)*(1-.15*k),lerp(-yf,.3,k),lerp(z0,z1,Math.pow(k,.62))],.02));}p[n]=p[0];return spline(p);},N1=neck(3.25,3.47,.25,.36),N2=neck(3.03,3.47,.31,.4);
M.part('Cords','Leather',()=>{const b=new Bag();for(const c of[N1,N2])b.tube(c,()=>.011,10,200,(u,v,p)=>mx(C.leatherD,C.leather,.6),{mod:(u,v)=>1+.15*sin(v*300+u*TAU)});return b.out();});
M.part('Tooth_necklace','Shell',()=>{const b=new Bag(),bc=(u,v)=>mx(mx(C.boneD,C.bone,sstep(0,.35,v)),C.boneD,.2*sin(u*TAU*4)+.3*sstep(.8,1,v)),fang=(c,t,l,r,cu)=>{const a=c((t+1)%1),n=grad(skin,...a,.02),k=t>.5?t-1:t,d=V.norm([k*2.2,0,-1]);const p=V.add(a,V.mul(n,.012)),m=V.add(p,V.add(V.mul(d,l*.55),V.mul(n,.012))),e0=V.add(p,V.add(V.mul(d,l),[-k*cu,0,0])),e=settle(skin,e0,.012);spike(b,p,settle(skin,m,.03),e,r,bc,{nu:14,nv:20});};
  fang(N2,0,.23,.042,0);for(const s of[-1,1]){fang(N2,s*.05,.17,.026,.7);fang(N2,s*.095,.15,.022,.7);fang(N2,s*.135,.1,.017,.5);fang(N1,s*.045,.1,.019,.4);fang(N1,s*.085,.09,.017,.4);fang(N1,s*.125,.08,.014,.3);}fang(N1,0,.17,.034,0);
  for(const[c,ts]of[[N1,[.025,.065,.105,.145,.17]],[N2,[.027,.073,.115,.155,.18]]])for(const t of ts)for(const s of[t,1-t]){const p=c(s);b.tube(k=>V.add(p,[0,0,(k-.5)*.034]),v=>.017*Math.sqrt(Math.max(.03,1-(2*v-1)**2)),12,10,()=>mx(C.boneD,C.bone,.3));}return b.out();});
M.part('Necklace_caps','Metal',()=>{const b=new Bag();for(const[c,r]of[[N1,.036],[N2,.045]]){const p=c(0),n=grad(skin,...p,.02);b.tube(t=>V.add(V.add(p,V.mul(n,.014)),[0,0,.02-.06*t]),v=>r*(1.02-.12*v+.1*sin(v*TAU*2)),24,20,(u,v,q)=>goldAt(...q));}return b.out();});
// ================= pauldrons: cap, crest shield, sculpted lion, horn, arm lames. Built on his left, mirrored
const PC=[.61,.03,3.17],PN=V.norm([.66,-.64,.36]),LN=V.norm([.82,-.55,.12]),LO=V.add(V.add(PC,V.mul(PN,.34)),[-.045,-.02,.055]),LS=.97;
const lion=(x0,y,z)=>{const x=abs(x0),a=Math.atan2(x,y),r=Math.hypot(x,y);let d=ell([0,.02,.0],[.2,.22,.07])(x,y,z);d=smin(d,ell([0,.045,.04],[.142,.155,.1])(x,y,z),.03);d=smin(d,ell([.035,.125,.095],[.055,.07,.055])(x,y,z),.03);d=smin(d,cone([.024,.066,.17],[.122,.125,.105],.026,.017)(x,y,z),.014);
  d=smax(d,-ell([.072,.036,.15],[.042,.023,.05])(x,y,z),.01);d=smin(d,ell([.069,.036,.108],[.025,.015,.02])(x,y,z),.003);d=smin(d,cone([0,.08,.155],[0,-.005,.215],.032,.036)(x,y,z),.025);d=smin(d,ell([0,-.012,.24],[.042,.026,.026])(x,y,z),.014);d=smin(d,ell([.044,-.05,.195],[.05,.042,.056])(x,y,z),.018);d=smin(d,ell([.108,-.015,.09],[.04,.06,.045])(x,y,z),.02);
  d=smin(d,ell([0,-.165,.13],[.07,.035,.075])(x,y,z),.03);d=smax(d,-ell([0,-.115,.2],[.06,.036,.1])(x,y,z),.012);d+=.007*Math.exp(-((x/.006)**2))*sstep(-.02,-.04,y)*sstep(.15,.18,z);for(const k of[0,1,2])d+=.004*Math.exp(-(((abs(y-.0-.02*k+.35*x))/.004)**2))*sstep(.05,.03,x)*sstep(.17,.2,z);for(const k of[0,1,2])d+=.005*Math.exp(-(((y-.11-.028*k+.5*x)/.0065)**2))*sstep(.07,.04,x)*sstep(.1,.13,z);return d;};
const maneOf=()=>{const b=new Bag(),r3=rng(31),N=54;for(const s of[-1,1])for(let i=0;i<N;i++){const f=i/N,a=((i*.618034+.11*s)%1)*2.7+.03,R1=.215-.085*f+.012*(r3()-.5),e=.012+.085*f,u=[sin(a)*s,cos(a)],L=(.23-.06*f)*(.8+.4*r3())*(1-.35*sstep(1.6,2.5,a)),dn=.35*L*sstep(.3,1.7,a),wv=.03*(r3()-.5);
  const p=[u[0]*R1*.88,u[1]*R1*.96+.02,e-.03],q2=[p[0]+u[0]*L*.55-u[1]*wv,p[1]+u[1]*L*.5-dn*.25+u[0]*wv,e+.04],c=[p[0]+u[0]*L*.88+u[1]*wv*1.4,p[1]+u[1]*L*.85-dn,e-.03];b.lock(p,q2,c,[u[0]*.3,u[1]*.3,1],.024+.008*r3(),.018,(v,g)=>mx(C.goldD,C.gold,.08+.8*sstep(0,.45,v)*(.4+.6*g)),{seg:12,ns:14,side:.25*(r3()-.5)});}return b.out();};
// his right arm is raised, so that guard rides up and in
const pauldPair=m=>join([m,warp(m,(x,y,z)=>{const g=.9,x1=(x-PC[0])*g,y1=(y-PC[1])*g,Z=(z-PC[2])*g,k=cos(.2),q=sin(.2),X=x1*k-y1*q,Y=x1*q+y1*k,c=cos(.14),n=sin(.14);return[-(PC[0]-.13+X*c-Z*n),PC[1]+.02+Y,PC[2]+.03+X*n+Z*c];})]);
const crest=both([[0,.40],[.15,.34],[.235,.22],[.33,-.0],[.3,-.13],[.24,-.155],[.23,-.215],[0,-.30]]),lame=both([[0,.075],[.25,.085],[.24,-.045],[0,-.105]]),n3=V.norm(V.sub(PN,V.mul(a3.d1,V.dot(PN,a3.d1))));
M.part('Pauldrons','Metal',()=>{const cap=(x,y,z)=>{let d=Math.max(ell(PC,[.345,.335,.35])(x,y,z),-ell(PC,[.32,.31,.325])(x,y,z));d=smax(d,-((x-.45)*.9+(z-3.05)*.35),.008);return smax(d,-((z-3.02)*.95+(x-.6)*.55),.008);},ce=(x,y,z)=>Math.min((x-.45)*.9+(z-3.05)*.35,(z-3.02)*.95+(x-.6)*.55);
  const m1=paint(mesh((x,y,z)=>cap(x,y,z)-.008*sstep(.035,.028,ce(x,y,z))-.012*sstep(.0,.1,((ce(x,y,z)+.02)%.12))*0-.009*sstep(.028,.02,abs((ce(x,y,z)%.125)-.02)),[.28,-.38,2.74],[1.06,.42,3.6],.0062*Q),(x,y,z)=>{const q2=abs((ce(x,y,z)%.125)-.02);return q2<.025?goldAt(x,y,z):mx(mx(steelAt(x,y,z),C.goldD,.45),C.leatherD,.7*sstep(.036,.026,q2));});
  const cr=armour(crest,{rim:.032,th:.018,rimH:.014,dome:.03,domeW:.16,all:false,tint:(x,y,z)=>mx(C.goldD,C.gold,.45+.5*noise(x*20,y*20,z*20)),relief:(x,y)=>.012*sstep(.012,.006,spiral(abs(x),y,.27,-.09,.06,1.6)),top:.02}),li=join([paint(mesh(lion,[-.34,-.34,-.12],[.34,.34,.32],.005*Q),gold(lion,.016)),maneOf()]);
  const O=V.add(V.add(PC,V.mul(PN,.315)),[0,0,.05]),bd=(x,y,z)=>{const[a,b,c]=bend(.42)(x,y,z);return[a,b,c-(b>.1?(b-.1)**2*.35:0)-(b<0?b*b*.7:0)];},parts=[m1,put(cr,O,PN,[0,0,1],bd),warp(li,(()=>{const[X,Y,Z]=axes(LN);return frame(LO,X,Y,Z,LS);})())];
  const lm=(a,k,n,o)=>put(armour(lame,{rim:.02,th:.012,studs:[[0,-.01,.022],[.12,.02,.018],[-.12,.02,.018]]}),V.add(V.add(a.S,V.mul(a.d1,k)),V.mul(n,o)),n,V.mul(a.d1,-1),bend(.24)),n1=V.norm(V.sub([-.45,-.62,.62],V.mul(a1.d1,V.dot([-.45,-.62,.62],a1.d1))));
  return join([pauldPair(join(parts)),lm(a3,.2,n3,.285),lm(a3,.3,n3,.268),lm(a1,.17,n1,.27)]);});
M.part('Lion_fangs','Shell',()=>{const b=new Bag(),[X,Y,Z]=axes(LN),f=frame(LO,X,Y,Z,LS),bc=(u,v)=>mx(C.boneD,C.bone,.2+.8*v);for(const s of[-1,1]){spike(b,f(s*.034,-.078,.222),f(s*.036,-.1,.232),f(s*.032,-.128,.222),.011,bc);spike(b,f(s*.04,-.152,.18),f(s*.042,-.13,.2),f(s*.038,-.108,.2),.01,bc);for(const x of[.01])spike(b,f(s*x,-.085,.23),f(s*x,-.095,.235),f(s*x,-.107,.232),.006,bc);}
  const h=V.add(PC,[.13,.05,.3]);spike(b,h,V.add(h,[.13,-.02,.16]),V.add(h,[.1,-.06,.46]),.062,(u,v)=>mx(mx(C.boneD,C.bone,sstep(0,.6,v)),C.hornD,.55*sstep(.75,1,v)+.3*sstep(.15,0,v)+.18*sin(v*70)),{nu:24,nv:50,mod:(u,v)=>1+.03*sin(v*70)*(1-v)});return pauldPair(b.out());});
// ================= straps, bosses, spine, arm bands
const bossF=push(skin,[.41,-.35,3.19],.014),bossB=push(skin,[.33,.45,3.17],.014),crossP=push(skin,[0,.45,2.79],.02);
M.part('Straps','Leather',()=>{const b=new Bag(),half=spline([bossF,[.44,-.2,3.38],[.42,.06,3.46],[.37,.3,3.33],bossB,[.16,.38,2.96],crossP,[-.17,.36,2.65],[-.36,.27,2.52],[-.47,.05,2.42]].map(p=>push(skin,p,.012)));for(const s of[1,-1])strapOn(b,skin,t=>{const p=half(t);return[p[0]*s,p[1],p[2]];},.08,.016,8,150,leaCol,{off:s>0?.006:.012});
  for(const[a,ks]of[[a1,[.1,.24,.38,.52,.66,.8,.94]],[a2,[.2,.33,.46,.59,.72,.84,.96]],[a3,[.5,.64,.78,.92]]])ks.forEach((k,i)=>{const c=V.add(a.E,V.mul(a.d2,a.L2*k*.9));strapOn(b,a.fore,ringAt(c,V.add(a.d2,[0,.05*(i%2?1:-1),.04]),.22),.105,.02+.004*(i%2),8,72,(s,v)=>mx(leaCol(s,v),C.redD,a===a3?.35:.1),{off:a===a3?.022:.008,loop:true});});return b.out();});
M.part('Bosses','Metal',()=>{const b=new Bag(),g=(u,v,p)=>mx(C.goldD,goldAt(...p),.35+.65*abs(sin(v*TAU*2.4)));for(const s of[-1,1])for(const p of[bossF,bossB]){const n=grad(skin,...p,.05);disc(b,[p[0]*s,p[1],p[2]],[n[0]*s,n[1],n[2]],.1,g);}
  for(const[a,k,w]of[[a1,.36,.075],[a2,.42,.07],[a3,.58,.07]])strapOn(b,a.up,ringAt(V.add(a.S,V.mul(a.d1,a.L1*k)),a.d1,.24),w,.016,12,120,bandGold,{off:.004,loop:true});
  const dm=armour([[0,.11],[.085,0],[0,-.11],[-.085,0]],{rim:.02,th:.02,studs:[[0,0,.035]],all:true});return join([b.out(),put(dm,V.add(crossP,[0,.02,0]),[0,1,.05])]);});
M.part('Spine_bones','Shell',()=>{const b=new Bag();for(let i=0;i<10;i++){const z=3.3-.088*i;if(abs(z-2.79)<.06)continue;const p=push(skin,[0,.5,z],-.015),r=.034-.0012*i;spike(b,V.add(p,[0,0,.03]),V.add(p,[0,.075,.02]),V.add(p,[0,.085,-.055]),r,(u,v)=>mx(C.boneD,C.bone,.15+.8*v),{nu:14,nv:18});for(const s of[-1,1])spike(b,p,V.add(p,[s*.035,.03,.005]),V.add(p,[s*.06,.012,-.02]),r*.6,()=>mx(C.boneD,C.bone,.45),{nu:10,nv:10});}return b.out();});
// ================= bracers on the right arms, corrupted gauntlet on the left
const bracer=both([[0,.4],[.065,.32],[.125,.19],[.108,.02],[.132,-.17],[.1,-.285],[0,-.315]]),armN=(a,v)=>V.norm(V.sub(v,V.mul(a.d2,V.dot(v,a.d2)))),B1=[[a1,armN(a1,[-1,-.35,-.1])],[a2,armN(a2,[-1,-.45,.1])]];
const brO=([a,n])=>{const c=V.add(a.E,V.mul(a.d2,a.L2*.46));let k=.05;while(k<.3&&a.fore(...V.add(c,V.mul(n,k)))<0)k+=.004;return V.add(c,V.mul(n,k+.045));};
const gOut=[[-.165,.17],[-.1,.2],[-.03,.36],[.03,.25],[.1,.33],[.12,.17],[.185,.05],[.15,-.12],[.13,-.24],[.0,-.35],[-.1,-.27],[-.155,-.15],[-.11,-.03],[-.18,.05]],gN=armN(a3,[.72,-.7,.05]),gO=V.add(V.add(a3.E,V.mul(a3.d2,a3.L2*.52)),V.mul(gN,.165)),ridge=(x,y,s=1)=>1-Math.min(1,abs(noise(x*9*s+3,y*6*s,1.7)+.25*noise(x*22*s,y*17*s,4))*3.4);
M.part('Bracers','Metal',()=>{const l=B1.map(q2=>put(armour(bracer,{rim:.02,th:.014,studs:[[0,.17,.03],[0,-.13,.03]],dome:.012,domeW:.05}),brO(q2),q2[1],V.mul(q2[0].d2,-1),bend(.16)));
  const g=plate(gOut.map(p=>p),{th:.014,rim:.02,rimH:.012,h:.005*Q,dome:.02,domeW:.09,relief:(x,y,e)=>.034*Math.pow(ridge(x,y),1.6)*sstep(.015,.04,e),top:.05});paint(g,(x,y,z)=>{const e=edgeOf(gOut,x,y),r=ridge(x,y);return e<.02?goldAt(x,y,z):mx(C.corD,mx(C.cor,C.corL,sstep(.72,1,r)*.85),.1+.9*sstep(.15,.7,r));});
  const cuff=armour(both([[0,.11],[.13,.09],[.115,-.05],[0,-.14]]),{rim:.02,th:.012,tint:(x,y,z)=>mx(C.corD,C.cor,.5+noise(x*30,y*30,z))});
  return join([...l,put(g,gO,gN,V.mul(a3.d2,-1),bend(.175)),put(cuff,V.add(V.add(H3.o,V.mul(H3.x,.045)),V.mul(H3.z,-.128)),V.norm(V.sub(V.mul(H3.x,-.12),H3.z)),V.mul(H3.x,-1),(x,y,z)=>bend(.17)(x*1.25,y*1.2,z))]);});
M.part('Arm_spikes','Shell',()=>{const b=new Bag(),bc=(u,v)=>mx(mx(C.hornD,C.horn,.4+.6*v),C.bone,.5*sstep(.3,.9,v)),cc=(u,v)=>mx(mx(C.corD,C.cor,.5+v),C.corL,.75*sstep(.35,.95,v));for(const q2 of B1){const[X,Y,Z]=axes(q2[1],V.mul(q2[0].d2,-1)),f=frame(brO(q2),X,Y,Z);for(const[y,l]of[[.26,.105],[.08,.12],[-.1,.105]])spike(b,f(0,y-.02,.01),f(0,y-.01,l*.7),f(0,y+l*.75,l*1.05),.034,bc,{nu:16,nv:20});}
  const[X,Y,Z]=axes(gN,V.mul(a3.d2,-1)),g=frame(gO,X,Y,Z);for(const[x,y,z,dx,dy,dz,r]of[[.03,.2,.03,.07,.4,.1,.055],[.12,.15,.0,.13,.24,.05,.045],[.14,.03,.0,.17,.16,.07,.045],[.13,-.09,.0,.16,.13,.05,.038],[.11,-.2,.0,.14,.1,.04,.032],[-.04,.08,.04,.02,.2,.13,.04],[.02,-.06,.045,.04,.15,.13,.036],[-.05,-.17,.04,-.02,.12,.09,.028],[-.08,.2,.02,-.03,.2,.05,.03]])spike(b,g(x,y,z),g(x+dx*.75,y+dy*.25,z+dz*.8),g(x+dx,y+dy,z+dz),r,cc,{nu:16,nv:24,mod:(u,v)=>1+.1*sin(u*TAU*4)*(1-v)});return b.out();});
// ================= hips: belt, fur, buckle, plates, cloth, chains
const hA=(z,o)=>lerp(.5,.655,clamp((2.14-z)/.75,-.1,1.3))+o,hB=(z,o)=>lerp(.405,.47,clamp((2.14-z)/.75,-.1,1.3))+o,hip=(th,z,o=0)=>[hA(z,o)*sin(th),.025-hB(z,o)*cos(th),z],waist=(x,y,z)=>{const q2=Math.hypot(x/.5,(y-.025)/.405);return(q2-1)*.44;};
M.part('Belt','Leather',()=>{const b=new Bag();strapOn(b,waist,t=>[.5*sin(t*TAU),.025-.405*cos(t*TAU),2.24],.19,.03,14,200,(s,v)=>{const e=Math.min(s,1-s);return e<.13?mx(C.goldD,C.gold,.15+.35*sstep(.02,.07,e)):mx(C.leatherD,C.leather,.55+.5*noise(v*60,s*6,1)-.4*sstep(.17,.13,e));},{off:.02,loop:true});return b.out();});
M.part('Belt_studs','Metal',()=>{const b=new Bag();for(let i=0;i<18;i++){const a=(i+.5)/18*TAU;if(abs(sin(a))<.3&&cos(a)>0)continue;const p=[.545*sin(a),.025-.45*cos(a),2.24];lathe(b,[[.001,.03],[.02,.026],[.03,.012],[.036,.018],[.046,.016],[.05,-.02]],p,(u,v,q2)=>v<.34?hex('#b5672a'):goldAt(...q2),{axis:V.norm([sin(a)/.5,-cos(a)/.4,0]),nu:24,nv:30});}return b.out();});
M.part('Belt_fur','Fur',()=>{const b=new Bag(),r2=rng(21);for(const[z,up,o,n]of[[2.335,1,.012,3200],[2.145,-1,.02,3200]]){const pts=[];for(let i=0;i<n;i++){const a=r2()*TAU,q2=[(.5+o)*sin(a),.025-(.405+o)*cos(a),z+(r2()-.5)*.07];pts.push(...q2);}scatter(b,(x,y,zz)=>waist(x,y,zz)-o,pts,.021,p=>({dir:[p[0]*.25,p[1]*.25,up],len:.125,w:.0145,lift:.42,thick:.6,col:(v,g)=>mx(C.redD,C.fur,.15+.85*v+.2*g)}),r2,{seg:7,ns:8,jitter:.45,sink:-.004});}return b.out();});
const demon=(x0,y,z)=>{const x=abs(x0),q2=y+(x-.08)*-.5;let d=ell([0,0,0],[.2,.25,.075])(x,y,z);d=smin(d,ell([0,.085,.03],[.125,.085,.08])(x,y,z),.03);d=smin(d,cone([.016,.03,.15],[.155,.125,.08],.036,.022)(x,y,z),.012);d=smax(d,-ell([.082,.004,.125],[.056,.028,.055])(x,q2,z),.01);d=smin(d,ell([.08,.004,.083],[.036,.017,.026])(x,q2,z),.003);d=smin(d,ell([0,-.02,.15],[.045,.04,.045])(x,y,z),.014);d=smin(d,ell([.05,-.04,.128],[.034,.029,.034])(x,y,z),.008);d=smax(d,-ell([.032,-.056,.165],[.015,.012,.03])(x,y,z),.006);d=smin(d,ell([.138,-.03,.055],[.045,.05,.05])(x,y,z),.02);
  const m=Math.hypot(x/.122,(y+.132-.25*x*(x>.05?x-.05:0))/.06);d=smin(d,Math.hypot((m-1)*.064,(z-.094)*.8)-.017,.014);d=smax(d,-Math.max((m-.93)*.06,.03-z),.007);d=smin(d,ell([0,-.225,.06],[.1,.055,.06])(x,y,z),.045);for(const k of[0,1,2])d+=.007*Math.exp(-(((y-.075-.034*k-.6*x)/.0065)**2))*sstep(.05,.02,x)*sstep(.06,.09,z);{const rr=Math.hypot(x,y-.03),an=Math.atan2(x,y-.03);for(const k of[.2,.46,.74])d+=.010*Math.exp(-(((an-k-.12*Math.sin(rr*26))*rr/.0085)**2))*sstep(.05,.09,rr)*sstep(.2,.14,rr)*sstep(.0,.05,z);}return d+.009*Math.exp(-((seg([x,y,z],[.07,-.04,.13],[.15,-.12,.08])/.009)**2));};
const bkO=[0,-.475,2.21];
M.part('Buckle','Metal',()=>{const f=frame(bkO,[1,0,0],[0,0,1],[0,-1,0]),b=new Bag(),g=(u,v,p)=>mx(goldAt(...p),C.goldD,.45*sstep(.2,0,v)+.2*sin(v*60));const a=paint(mesh(demon,[-.26,-.32,-.12],[.26,.3,.24],.0052*Q),(x,y,z)=>{const m=Math.hypot(x/.122,(y+.132)/.06);return m<.88&&z<.09?C.leatherD:gold(demon,.016)(x,y,z);});
  for(const s of[-1,1]){spike(b,[s*.115,.12,.05],[s*.27,.17,.08],[s*.2,.38,.12],.058,g,{nu:20,nv:40,mod:(u,v)=>1+.05*sin(v*70)*(1-v)});spike(b,[s*.14,-.03,.05],[s*.34,-.1,.1],[s*.17,-.38,.13],.055,g,{nu:20,nv:40});spike(b,[s*.15,.07,.01],[s*.36,.04,.03],[s*.26,-.16,.05],.045,g,{nu:18,nv:30});
    for(const[x,l,r]of[[.016,.03,.013],[.045,.034,.013],[.08,.066,.017]]){spike(b,[s*x,-.082,.1],[s*x,-.095,.112],[s*x,-.082-l,.108],r,(u,v)=>mx(C.goldD,C.bone,.4+.5*v),{blunt:.2});spike(b,[s*x,-.185,.1],[s*x,-.165,.112],[s*x,-.185+l*.9,.108],r,(u,v)=>mx(C.goldD,C.bone,.4+.5*v),{blunt:.2});}}
  const top=armour(both([[0,.36],[.12,.29],[.17,.16],[.12,.05],[0,.02]]),{rim:.022,th:.014,all:false,tint:(x,y,z)=>mx(C.goldD,C.gold,.5)});return warp(join([a,b.out(),warp(top,(x,y,z)=>[x,y+.01,z-.02-y*.12])]),f);});
const chev=(w,h1,h2)=>both([[0,h1],[w,h1],[w*1.06,-h2*.15],[0,-h2]]);
M.part('Tassets','Metal',()=>{const out=[],F=[1,0,0];for(let i=0;i<3;i++){const z=1.86-.2*i,w=.18+.006*i;out.push(warp(armour(chev(w,.17,.19),{rim:.021,th:.016,studs:[[0,-.105,.036],[.11,-.0,.03],[-.11,-.0,.03]],dome:.012,domeW:.08}),(x,y,zz)=>{const[a,,c]=bend(.42)(x,y,zz);return[a,-(.505-.012*i+c-y*.05),z+y];}));}
  out.push(warp(armour(chev(.25,.2,.27),{rim:.024,th:.016,studs:[[0,-.17,.034],[.16,-.02,.03],[-.16,-.02,.03]],relief:(x,y)=>.008*sstep(.012,.004,abs(y-.04+abs(x)*.62)),dome:.01}),(x,y,zz)=>{const[a,,c]=bend(.5)(x,y,zz);return[-a,.545+c-y*.06,1.9+y];}));
  const side=[[-.47,.15],[.45,.15],[.46,-.02],[.4,-.15],[-.33,-.17],[-.43,-.02]];const pl=[];for(let i=0;i<3;i++){const z=1.97-.185*i;pl.push(warp(armour(side,{rim:.022,th:.014,h:.0055*Q,studs:[[-.31,-.04,.036],[-.1,-.05,.03],[.12,-.05,.03],[.33,-.04,.036]]}),(x,y,zz)=>hip(1.58+(x-.02*i)/.565,z+y,.075-.012*i+zz-y*.2)));}
  const st=both([[0,.36],[.042,.36],[.044,-.27],[.052,-.3],[0,-.37]]),ps=warp(armour(st,{rim:.011,th:.012,h:.0045*Q,studs:[.24,.12,0,-.12,-.29].map(y=>[0,y,.02]),tint:(x,y,z)=>mx(C.leatherD,C.leather,.4+noise(x*20,y*20,z))}),(x,y,zz)=>hip(.60+x/.5,1.72+y,.085+zz-y*.05));
  return join([...out,pair(join([...pl,ps]))]);});
const jag=(s,k,a=.09)=>a*noise(s*7+k,k,.5)+a*.8*abs(noise(s*17+k,2,k))+a*.35*noise(s*47,k,1);
M.part('Cloth','Cloth',()=>{const b=new Bag(),red=(s,v,L,k,em)=>{const x=(s-.5)*.5,y=v*L,n=noise(s*5+k,v*7,k);let c=mx(C.redD,C.red,.62+.8*n+.28*sin(s*TAU*2.5+1));c=mx(c,C.redD,.5*sstep(.35,0,v));const e=Math.min(s,1-s);if(em){let d=9;for(const[a,q2,r]of[[.13,.97,.07],[.05,.86,.055],[.2,.8,.05],[.15,.68,.05],[.07,1.1,.05]])d=Math.min(d,spiral(abs(x),y,a,q2,r,1.7,a>.1?1:-1));const vine=abs(abs(x)-.03-.05*sin(y*16)**2);c=mx(c,C.gold,.62*Math.max(sstep(.008,.004,d),y>.62&&y<1.2?sstep(.006,.003,vine):0));}
      if(e<.03)c=mx(c,C.goldD,.6);return mx(c,C.leatherD,.75*sstep(.95,1,v)+.4*sstep(.88,1,v));};
  const Lf=s=>1.16+.17*(1-(2*s-1)**2)+jag(s,3,.1);sheet(b,(s,v)=>{const f=sin(s*TAU*2.5+1+.6*v);return[(s-.5)*lerp(.4,.56,v)+.012*f*v,-.4-.045*v-.03*f*(.25+v)-.02*(1-v),2.1-Lf(s)*v];},.009,150,220,(s,v)=>red(s,v,Lf(s),3,true));
  const Lb=s=>1.02+.2*(1-(2*s-1)**2)+jag(s,8,.12);sheet(b,(s,v)=>{const f=sin(s*TAU*3+.5+.7*v);return[-(s-.5)*lerp(.6,.72,v),.445+.075*v+.034*f*(.25+v),2.1-Lb(s)*v];},.009,80,120,(s,v)=>red(s,v,Lb(s),8,false));
  for(const q2 of[1,-1]){const Ls=s=>.8+.05*sin(s*9)+jag(s,q2*5+7,.15);sheet(b,(s,v)=>{const th=.42+s*2.3,f=sin(s*TAU*6+v),p=hip(th,2.12-Ls(s)*v,.012+.022*f*v+.05*v);return[p[0]*q2,p[1],p[2]];},.009,150,80,(s,v)=>mx(red(s,v,.8,q2+4,false),mx(C.leather,C.boneD,.3),.8*sstep(.86,.93,v+.03*noise(s*30,1,1))));}
  const Lg=s=>1.34+.1*sin(s*8)+jag(s,14,.3);sheet(b,(s,v)=>[(s-.5)*.55*(1-.25*v)+.12,.3+.05*sin(s*TAU*1.5+v*2)*(.3+v),2.0-Lg(s)*v],.007,70,110,(s,v)=>mx(C.grey,C.brownD,.1+.5*noise(s*6,v*9,3)+.4*sstep(.93,1,v)));return b.out();});
M.part('Chains','Metal',()=>{const b=new Bag();for(const s of[-1,1])for(const[t0,t1,n]of[[.5,1.55,11],[2.75,1.7,11]]){const c=t=>{const p=hip(lerp(t0,t1,t),2.1-.2*sin(Math.PI*t)-.06*t,.115);return[p[0]*s,p[1],p[2]];};for(let i=0;i<n;i++){const t=(i+.5)/n,p=c(t),T=V.norm(V.sub(c(t+.02),c(t-.02))),N=V.norm(V.sub([p[0],p[1],0],V.mul(T,V.dot([p[0],p[1],0],T)))),B=V.cross(T,N);torus(b,p,T,i%2?V.norm(V.add(N,V.mul(B,.6))):V.norm(V.sub(B,V.mul(N,.5))),.04,.023,.0085,(u,v,q2)=>steelAt(...q2,1.5),8,26);}}return b.out();});
// ================= trousers and lower legs. leg: local space with the ankle over the origin, toes to -y, outside = +x
const LEG=[{s:1,a:[.69,.03],k:[.6,-.05],yw:.2},{s:-1,a:[-.59,.03],k:[-.585,-.05],yw:-.62}],leg=L=>(x,y,z)=>{y*=1.17;const X=x*1.2*L.s,t=clamp((z-.25)/.81,0,1.15),c=cos(L.yw*(1-.35*t)),n=sin(L.yw*(1-.35*t));return[X*c-y*n+lerp(L.a[0],L.k[0],t),X*n+y*c+lerp(L.a[1],L.k[1],t),z];},legs=m=>join(LEG.map(L=>warp(m,leg(L))));
const tr=LEG.map(L=>[cone([L.s*.24,.03,1.92],[L.k[0]*.93,-.01,1.32]  ,.28,.265),ell([L.k[0]*.97,-.02,1.24],[.27,.275,.23]),cone([L.k[0],-.02,1.12],[L.k[0]*1.01,-.01,.93],.19,.165)]),trouser=(x,y,z)=>{let d=ell([0,.03,2.0],[.43,.36,.24])(x,y,z);const T=x>0?tr[0]:tr[1];let l=9;T.forEach((f,i)=>l=smin(l,f(x,y,z),.09));d=smin(d,l,.1);if(d<.06){const a=Math.atan2(y,x-(x>0?.55:-.53)),w=sstep(1.62,1.25,z);d+=w*.016*sin(z*46+3.2*noise(x*4,y*4,z*3)+1.6*sin(a*2))+.012*(1-w)*sin(a*7+z*9+3*noise(x*3,y*3,z*3))+.008*noise(x*14,y*14,z*9);}return smax(d,.95-z,.01);};
M.part('Trousers','Cloth',()=>mesh(trouser,[-.9,-.4,.9],[.92,.46,2.3],.011*Q),(x,y,z)=>mx(C.brownD,mx(C.brown,C.brownD,.3+.7*noise(x*7,y*7,z*7)),.15+.85*sstep(.3,.95,cavity(trouser,[x,y,z],.03))));
const calf=(x,y,z)=>smax(smax(smin(cone([0,.03,.2],[0,.06,.7],.108,.165)(x,y,z),cone([0,.06,.7],[0,.03,1.03],.165,.155)(x,y,z),.05),z-1.02,.01),.21-z,.01);
M.part('Boots','Leather',()=>legs(paint(mesh(calf,[-.25,-.2,.15],[.25,.3,1.08],.009*Q),(x,y,z)=>mx(C.steelD,C.steel,.35+.6*noise(x*12,y*12,z*8)))));
M.part('Boot_straps','Leather',()=>{const b=new Bag();[.28,.46,.68,.9].forEach((z,i)=>strapOn(b,calf,ringAt([0,.05,z],[0,.04*(i%2?1:-1),1],.2),.055,.014,8,60,leaCol,{off:.003,loop:true}));return legs(b.out());});
const grv=both([[0,.31],[.175,.25],[.15,.02],[.17,-.19],[.155,-.27],[0,-.31]]),knee=both([[0,.24],[.165,.12],[.145,-.12],[0,-.23]]),inst=both([[0,.1],[.12,.075],[.135,-.075],[0,-.1]]);
const gB=(x,y,z)=>{const[a,b,c]=bend(.19)(x,y,z);return[a,-.128+.03*sstep(.25,-.05,y)*0-c+(y<-.12?-.9*(y+.12)**2:0),.6+b];},kB=(x,y,z)=>{const[a,b,c]=bend(.24)(x,y,z);return[a,-.2-c+b*b*.8,1.075+b];},iA=axes([0,-.66,.75],[0,1,.6]),iB=(x,y,z)=>frame([0,-.15,.205],...iA)(...bend(.15)(x,y,z));
M.part('Greaves','Metal',()=>{const g=armour(grv,{rim:.024,th:.016,relief:(x,y,e)=>.022*Math.max(0,1-abs(x)/.09),studs:[[.095,.17,.04],[-.095,.17,.04],[.09,.02,.036],[-.09,.02,.036],[.095,-.13,.034],[-.095,-.13,.034]],top:.03}),k=armour(knee,{rim:.026,th:.018,dome:.05,domeW:.13,studs:[[0,.15,.034],[-.09,.05,.026],[.09,-.09,.022],[-.08,-.07,.022]]}),i=armour(inst,{rim:.02,th:.013,studs:[[.06,0,.024],[-.06,0,.024]],relief:(x,y)=>.012*Math.max(0,1-abs(x)/.03)});return legs(join([warp(g,gB),warp(k,kB),warp(i,iB)]));});
M.part('Leg_spikes','Shell',()=>{const b=new Bag(),bc=(u,v)=>mx(mx(C.hornD,C.horn,.5+.6*v),C.bone,.55*sstep(.3,.95,v)),sp=(w,a,m,c,r)=>spike(b,w(...a),w(...m),w(...c),r,bc,{nu:18,nv:26});sp(kB,[.03,-.02,.05],[.06,-.03,.2],[.11,.13,.23],.05);for(const[y,l]of[[.17,.15],[.02,.13],[-.13,.11]])sp((x,yy,z)=>[x,yy,z],[.13,.02,.6+y],[.13+l*.75,.02,.6+y],[.13+l,.0,.6+y+l*.85],.032);return legs(b.out());});
const toe=[[-.105,-.40,.055,-.1],[-.038,-.425,.043,-.02],[.024,-.41,.04,.05],[.079,-.375,.037,.14],[.125,-.33,.034,.24]].map(([x,y,r,a])=>{const d=[sin(a),-cos(a),0],e=[x+d[0]*.03,y,r*.95],b=[x*.8,-.2,.075],m=[lerp(b[0],e[0],.55),lerp(b[1],e[1],.55),r*1.45];return{e,d,r,s:[cone(b,m,r*1.02,r),sph(m,r*1.08),cone(m,e,r,r*.92)]};}),foot=(x,y,z)=>{let d=ell([0,.095,.075],[.088,.095,.08])(x,y,z);d=smin(d,cone([0,.035,.3],[0,.03,.14],.1,.1)(x,y,z),.06);d=smin(d,cone([0,.0,.14],[0,-.2,.085],.095,.08)(x,y,z),.06);d=smin(d,ell([.005,-.215,.06],[.14,.1,.062])(x,y,z),.05);for(const s of[-1,1])d=smin(d,sph([s*.078,.045,.17],.03)(x,y,z),.04);let g=9;for(const t of toe){let q2=9;for(const f of t.s)q2=smin(q2,f(x,y,z),.015);g=smin(g,q2,.008);}d=smin(d,g,.03);if(z>.06)for(const t of toe)d-=.008*Math.exp(-((seg([x,y,z],[t.e[0]*.5,-.08,.14],[t.e[0]*.85,-.27,.1])/.012)**2));return smax(d,.004-z,.012);};
M.part('Feet','Hide',()=>legs(paint(mesh(foot,[-.22,-.52,-.02],[.24,.24,.44],.0062*Q),(x,y,z)=>{const n=noise(x*14,y*14,z*14);return mx(C.deep,mx(C.skin,C.skinD,.6+.9*n),.1+.9*sstep(.25,.97,cavity(foot,[x,y,z],.02)));})));
M.part('Toe_claws','Shell',()=>{const b=new Bag();for(const{e,d,r}of toe){const a=V.add(V.sub(e,V.mul(d,r*.3)),[0,0,r*.25]);spike(b,a,V.add(V.add(e,V.mul(d,r*2.1)),[0,0,r*.75]),V.add(V.add(e,V.mul(d,r*2.9)),[0,0,-r*.7]),r*.74,(u,v)=>mx(mx(C.nailT,C.boneD,.4),C.nail,.25+.9*v),{nu:16,nv:20});}return legs(b.out());});
const sX=V.norm(V.sub([-.45,-.1,.88],V.mul(KD,V.dot([-.45,-.1,.88],KD)))),sZ=V.cross(sX,KD),sF=(x,y,z)=>V.add(KB,V.add(V.mul(sX,x),V.add(V.mul(KD,y),V.mul(sZ,z)))),kp=([x,y])=>[(x-583)*.00255,(840-y)*.00255];
// ================= Vreeshika Gada (mace)
const mF=(()=>{const[X,Y,Z]=axes(SH,[0,-1,0]),f=frame(GB,X,Y,Z);const more=V.len(V.sub(MB,GB))-2.475;return(x,y,z)=>f(x,y,z+more*sstep(.7,1.8,z));})(),BC=2.475,bR=.345,sect=5,ballUV=(x,y,z)=>{const r=Math.hypot(x,y,z),lat=Math.asin(clamp(z/r,-1,1)),w=TAU/sect,a=((Math.atan2(y,x)+TAU+w*.25)%w)-w/2;return[a*cos(lat),lat,r];},ballG=(x,y,z)=>{const[u,v]=ballUV(x,y,z),dm=abs(u)/.33+abs(v)/.42;return Math.max(sstep(.06,.04,abs(dm-1)*.36),sstep(.045,.03,abs(dm-.72)*.36)*.8,dm>1.1?sstep(.022,.012,abs(abs(v)-.62)):0,dm>1?sstep(.02,.012,abs(v)):0);},ball=(x,y,z)=>{const r=Math.hypot(x,y,z);if(abs(r-bR)>.05)return r-bR;const[u,v]=ballUV(x,y,z),dm=abs(u)/.33+abs(v)/.42,g=ballG(x,y,z),sc=Math.min(spiral(abs(u),abs(v),.36,.3,.12,1.7),spiral(abs(u),abs(v),.2,.48,.09,1.5));return r-bR-.011*g-.05*Math.max(0,.55-dm)+.005*sstep(.02,.008,sc)-.004*noise(x*30,y*30,z*30);};
M.part('Mace','Metal',()=>{const b=new Bag(),g=(u,v,p)=>goldAt(...p),st=(u,v,p)=>mx(mx(C.steel,C.leather,.25),C.steelL,.12+.3*noise(p[0]*40,p[1]*40,p[2]*7)),L=(pr,c,o)=>lathe(b,pr,[0,0,0],c,{nu:48,nv:120,...o}),ringP=(t,r,w)=>[[r*.8,t-w],[r*1.12,t-w*.8],[r*1.16,t-w*.35],[r*1.0,t],[r*1.16,t+w*.35],[r*1.12,t+w*.8],[r*.8,t+w]];
  L(ringP(-.5,.085,.05),g);L(ringP(.64,.085,.045),g);L([[.06,.62],[.062,1],[.06,1.5],[.066,1.93]],st);L([[.07,1.9],[.105,1.905],[.108,1.93],[.09,1.945],[.092,1.99],[.1,2.04],[.125,2.05],[.128,2.075],[.112,2.09],[.13,2.14],[.165,2.19],[.2,2.2],[.215,2.225],[.2,2.25],[.21,2.27]],(u,v,p)=>{const z=abs(((u*10)%1)*2-1),band=(v>.2&&v<.36)||(v>.6&&v<.76),q2=(v-(v<.5?.2:.6))/.16;return band&&abs(q2-z)>.2?mx(C.goldD,C.steelD,.4):goldAt(...p);},{nu:80,nv:160});
  const pm=(x,y,z)=>{const a=((Math.atan2(y,x)+TAU)%(TAU/6))-TAU/12,r=Math.hypot(x,y)*cos(a),t=-z,p=t<.1?lerp(.05,.1,sstep(0,.1,t)):.1*(1-(t-.1)/.27);return smax((r-p)*.85,Math.max(-t-.0,t-.37),.004);},pmM=paint(mesh((x,y,z)=>pm(x,y,z)+.006*Math.exp(-(((Math.hypot(x,y)-.03)/.005)**2)),[-.13,-.13,-.4],[.13,.13,.03],.0055*Q),(x,y,z)=>mx(steelAt(x,y,z,1.3),C.steelL,.3)),bl=paint(mesh(ball,[-.4,-.4,-.4],[.4,.4,.4],.0048*Q),(x,y,z)=>{const[u,v]=ballUV(x,y,z),dm=abs(u)/.33+abs(v)/.42,g2=ballG(x,y,z);let c=mx(C.steelD,mx(C.steel,C.leather,.3),.45+.6*noise(x*9,y*9,z*9)+.4*noise(x*35,y*35,z*35));if(dm<.6)c=mx(C.steel,C.steelL,.35);c=mx(c,C.goldD,.6*sstep(.025,.01,Math.min(spiral(abs(u),abs(v),.36,.3,.12,1.7),spiral(abs(u),abs(v),.2,.48,.09,1.5))));return mx(c,goldAt(x,y,z),g2);});
  const spk=(n,l,r)=>lathe(b,[[r*1.35,-.02],[r*1.45,.012],[r*1.15,.022],[r,.025],[r*.72,.025+l*.3],[r*.42,.025+l*.62],[.002,.025+l]],V.add([0,0,BC],V.mul(n,bR-.006)),(u,v,p)=>v<.34?goldAt(...p,.8):mx(mx(C.steel,C.blood,.15),C.steelL,.25+.5*v),{axis:n,nu:24,nv:50});
  const w=TAU/sect;for(let i=0;i<sect;i++){const a0=i*w-w*.25;for(const[da,lat,l,r]of[[0,0,.17,.052],[w/2,.72,.16,.05],[w/2,-.72,.15,.046],[w*.0,1.12,.08,.028],[0,-.62,.075,.026]]){const a=a0+da;spk([cos(a)*cos(lat),sin(a)*cos(lat),sin(lat)],l,r);}}spk([0,0,1],.2,.058);
  return warp(join([b.out(),warp(pmM,(x,y,z)=>[x,y,z-.545]),warp(bl,(x,y,z)=>[x,y,z+BC])]),mF);});
M.part('Grips','Leather',()=>{const b=new Bag();b.tube(t=>mF(0,0,-.47+1.08*t),()=>.067,32,260,(u,v)=>{const k=Math.min(abs(((v*13+u)%1)-.5),abs(((v*13-u+4)%1)-.5));return mx(mx(C.leather,C.redD,.45),C.leatherD,.3+.7*sstep(.12,.0,k));},{mod:(u,v)=>1+.07*sstep(.1,.02,Math.min(abs(((v*13+u)%1)-.5),abs(((v*13-u+4)%1)-.5)))});
  b.tube(t=>sF(0,-.2+.4*t,0),()=>.05,24,120,(u,v)=>mx(mx(C.leather,C.redD,.5),C.leatherD,.4+.5*sin(v*TAU*13+u*TAU)),{mod:(u,v)=>1+.07*sin(v*TAU*13+u*TAU)});return b.out();});
// ================= serrated Khadga (sword), outline read from the detail drawing
const blade=[[552,735],[548,712],[540,668],[513,652],[530,610],[540,560],[543,500],[540,440],[527,420],[530,376],[502,374],[506,330],[517,285],[535,247],[553,238],[540,216],[572,168],[615,128],[662,99],[714,78],[682,132],[657,188],[645,240],[641,291],[623,308],[624,335],[643,360],[623,386],[619,440],[621,505],[638,518],[624,532],[624,550],[639,561],[626,575],[626,592],[641,605],[628,620],[628,640],[642,654],[631,668],[630,680],[642,692],[629,712],[625,735]].map(kp);
M.part('Khadga','Metal',()=>{const vein=(x,y)=>abs(x-.012*sin(y*15)-.012*noise(y*9,1,1)-.02*(y-.7)*(y>.7?1:0)),bl=plate(blade,{th:.021,rimH:0,rim:.01,edge:.42,h:.0052*Q,round:.003,relief:(x,y,e)=>-.006*sstep(.045,.06,e)+(y<1.25&&y>.4?.005*sstep(.009,.004,vein(x,y)):0),top:.01});
  paint(bl,(x,y,z)=>{const e=edgeOf(blade,x,y),n=noise(x*30,y*12,z*30);let c=mx(mx(C.steel,C.steelL,.32+.6*n),C.steelL,.85*sstep(.05,.012,e));c=mx(c,C.steelD,.55*sstep(.05,.065,e)*(.5+n));if(y<1.25&&y>.4)c=mx(c,C.gold,sstep(.01,.005,vein(x,y)));return mx(c,C.blood,.8*sstep(-.05,.62,noise(x*9+2,y*5,3)+.45*noise(x*46,y*17,7)+.3*noise(x*110,y*60,2)+.55*sstep(1.1,1.8,y)-.2)*sstep(.7,1.3,y));});
  const gd=both([[583,655],[592,690],[606,707],[640,716],[655,722],[662,706],[676,700],[683,722],[677,752],[662,772],[652,752],[625,752],[606,766],[583,772]].map(kp)),g=armour(gd,{rim:.011,th:.034,rimH:.006,dome:.024,domeW:.07,h:.005*Q,all:true,studs:[[0,.27,.05]]}),b=new Bag(),gc=(u,v,p)=>goldAt(...p);
  lathe(b,[[.04,-.185],[.06,-.195],[.062,-.215],[.045,-.225],[.02,-.23]],[0,0,0],gc,{axis:[0,1,0],nu:24,nv:40});const pm=armour(both([[0,-.215],[.045,-.215],[.052,-.25],[.075,-.3],[.112,-.352],[.055,-.338],[0,-.33]]),{rim:.01,th:.034,rimH:.006,dome:.016,domeW:.05,h:.004*Q,all:true,studs:[[0,-.285,.024]]});return warp(join([bl,g,warp(g,(x,y,z)=>[x,y,-z]),pm,warp(pm,(x,y,z)=>[x,y,-z]),b.out()]),sF);});
// ================= hand-sculpt pass: things a formula does not give
M.done({strokes:()=>{const o=(x,y,z)=>push(skin,[x,y-HY,z]),s=[];for(const k of[-1,1])s.push(brush('crease',[o(k*.06,-.24,3.93),o(k*.1,-.22,3.955),o(k*.15,-.17,3.96)],.012,.0035),brush('crease',[o(k*.155,-.17,3.8),o(k*.175,-.12,3.79)],.01,.003));
    const v=[];for(const[a,pts]of[[a1,[[.2,.06],[.45,.1],[.7,.05]]],[a2,[[.2,.06],[.45,.1],[.7,.04]]],[a3,[[.15,.08],[.35,.02],[.45,.09]]]]){const f=(t,h)=>push(a.f,V.add(V.add(a.S,V.mul(a.d1,a.L1*t*1.1)),V.add(V.mul(a.i,.22),V.mul(a.h,h))));v.push(brush('ridge',pts.map(([t,h])=>f(t,h)),.018,.011));const g=(t,h)=>push(a.f,V.add(V.add(a.E,V.mul(a.d2,a.L2*t)),V.add(V.mul(a.i2,.2),V.mul(a.h2,h))));v.push(brush('ridge',[g(.02,.02),g(.16,-.05),g(.3,.0),g(.42,-.03)],.016,.01),brush('ridge',[g(.12,-.04),g(.24,.07),g(.36,.05)],.014,.008));}for(const k of[-1,1]){const p=(x,z)=>push(skin,[k*x,-.5,z]);v.push(brush('ridge',[p(.3,2.62),p(.25,2.5),p(.27,2.4),p(.2,2.33)],.016,.008),brush('ridge',[p(.42,3.12),p(.33,3.08),p(.3,3.0),p(.22,2.97)],.015,.007),brush('crease',[p(.04,3.2),p(.2,3.12),p(.36,3.1)],.02,.004),brush('crease',[p(.05,3.1),p(.2,3.05),p(.4,3.06)],.02,.004));}return{Head:s,Body:v};},
  closeups:[{label:'face',at:[0,-.35,3.83],size:.62},{label:'face side',at:[0,-.05,3.95],size:.85,turn:80},{label:'chest',at:[0,-.3,3.0],size:.95},{label:'lion shoulder',at:[.85,-.25,3.3],size:.75,turn:-25},{label:'belt',at:[0,-.45,2.0],size:.95},{label:'legs',at:[.05,-.2,.75],size:1.25},{label:'corrupted arm',at:[1.05,-.1,2.0],size:.85,turn:-20},{label:'raised arm',at:[-.95,0,3.15],size:1.5},{label:'raised arm turned',at:[-.95,0,3.15],size:1.5,turn:40},{label:'raised arm behind',at:[-.95,0,3.15],size:1.5,turn:180},{label:'claw hand',at:[1.1,-.2,1.75],size:.75},{label:'mace',at:[1.04,.85,4.18],size:.8},{label:'sword hand',at:[-.87,-.3,1.95],size:.72},{label:'sword arm',at:[-.75,-.1,2.35],size:1.35},{label:'sword hand outside',at:[-.87,-.2,1.95],size:.9,turn:70},{label:'back',at:[0,.4,3.0],size:1.3,turn:180},{label:'mace hand',at:[-1.2,-.2,3.42],size:.75},{label:'sword',at:[-1.9,-.4,1.2],size:1.15}],
  match:[{image:'../reference/sheet.png',crop:[290,30,590,700],k:K,cx:662,ground:712},{image:'../reference/sheet.png',crop:[40,205,370,510],k:.0094,cx:190,ground:700,turn:172}],backdrop:[.15,.135,.115]});
```

### Path 2 from one small drawing: a head with fur, horns and anger

```js file=buffalo.mjs
// buffalo.mjs: demon buffalo head from the character sheet. Metres, faces -Y. f = forward (-y), X = |x|. The drawing shows it turned 50 degrees.
import {V,clamp,lerp,sstep,smin,smax,noise,rng,ell,sph,cone,frameEll,spline,mesh,grad,push,Bag,hex,lathe,scatter,sheet,cavity,brush,Model,settle} from './kit.mjs';
const [,,OUT,q]=process.argv,Q=+(q||1),M=new Model(OUT),TAU=Math.PI*2,mx=(a,b,t)=>V.mix(a,b,clamp(t)),G=(x,s)=>Math.exp(-((x/s)**2)),P=(X,f,z)=>[X,-f,z];
const C={hide:hex('#4a403a'),dark:hex('#1d1815'),deep:hex('#0d0a09'),light:hex('#7b6d61'),warm:hex('#5c4438'),nose:hex('#2a2422'),pink:hex('#7a5449'),hornL:hex('#c4b08c'),hornM:hex('#86725a'),hornD:hex('#120e0b'),gold:hex('#b08a48'),goldD:hex('#4d3717'),fur:hex('#2e2723'),furT:hex('#83756a')};
// ---------------- eye frame
const EYE=P(.116,.166,.512),EN=V.norm([.80,-.59,.06]),ET=V.norm(V.cross([0,0,1],EN)),EU=V.cross(EN,ET); // ET points to the nose side after the flip below
const T0=V.dot(ET,[0,-1,0])>0?ET:V.mul(ET,-1),TL=.42,EA=V.add(V.mul(T0,Math.cos(TL)),V.mul(EU,-Math.sin(TL))),EB=V.add(V.mul(EU,Math.cos(TL)),V.mul(T0,Math.sin(TL)));
const eyeL=(X,y,z)=>{const p=[X-EYE[0],y-EYE[1],z-EYE[2]];return[V.dot(p,EA),V.dot(p,EB),V.dot(p,EN)];};
const ax=(d,up=[0,0,1])=>{const a=V.norm(d),c=V.norm(V.cross(up,a));return[a,c,V.cross(a,c)];};
// ---------------- clay
const S=[ // shape, blend
 [ell(P(0,.05,.675),[.125,.13,.092]),0],[ell(P(0,.13,.61),[.125,.125,.13]),.08],[cone(P(0,.10,.575),P(0,.292,.305),.108,.076),.09],
 [ell(P(.045,.330,.288),[.058,.072,.066]),.05],[ell(P(.02,.352,.262),[.062,.052,.052]),.04],
 [ell(P(.022,.285,.180),[.052,.075,.036]),.03],[cone(P(.035,.24,.20),P(.075,.05,.32),.042,.092),.06],
 [ell(P(.085,.055,.42),[.068,.105,.125]),.06],[ell(P(.10,-.01,.55),[.075,.09,.11]),.08]];
const brow=cone(P(.062,.250,.508),P(.146,.182,.572),.029,.040),browT=cone(P(.142,.170,.575),P(.155,.095,.560),.034,.022),lidBall=sph(EYE,.041),ball=sph(EYE,.0342),cheek=cone(P(.108,.165,.450),P(.080,.285,.345),.026,.018),wing=cone(P(.040,.378,.330),P(.078,.345,.326),.017,.017),wing2=cone(P(.078,.345,.326),P(.092,.318,.292),.017,.012),nos=frameEll(P(.066,.376,.298),ax([.70,-.62,.30]),[.032,.026,.019]),nos2=cone(P(.080,.350,.290),P(.094,.322,.276),.010,.004);
const nA=cone(P(0,-.02,.57),P(0,-.385,.545),.165,.215),nB=cone(P(0,-.08,.42),P(0,-.265,.255),.18,.165),K=1/.84;
const neck=(x,y,z)=>smin(nA(x*K,y,z),nB(x*K,y,z),.18)*.92;
const zm=f=>.206+.010*Math.sin(clamp((f-.20)/.19)*Math.PI)+.004*sstep(.245,.20,f);
const face=(x,y,z)=>{const X=Math.abs(x),f=-y;let d=9;for(const[s,k]of S)d=smin(d,s(X,y,z),k);
  d=smin(d,brow(X,y,z),.020);d=smin(d,browT(X,y,z),.03);d=smin(d,cheek(X,y,z),.05);d=smin(d,wing(X,y,z),.018);d=smin(d,wing2(X,y,z),.014);
  const[a,b,c]=eyeL(X,y,z),r=Math.hypot(a,b,c);if(r<.13){d=smax(d,-ell([.028,.0,.034],[.026,.022,.022])(a,b,c),.03);d=smin(d,lidBall(X,y,z),.012);const w=.036,h=b>0?.0098:.0155,o=smax(Math.abs(b+.001)-h*(1-(a/w)**2),-c+.004,.003);d=smax(d,-o,.005);d=smax(d,-ball(X,y,z)+.0,.001);}
  if(Math.abs(d)<.03){ // folds and wrinkles, laid on top
    if(c>-.03&&r<.13){const an=Math.atan2(b,a),low=sstep(.35,-.5,b/Math.max(r,1e-4)),rr=r+.004*noise(X*60,y*60,z*60);d-=.0085*low*(G(rr-.052,.0055)+.9*G(rr-.069,.0065)+.8*G(rr-.088,.008))*sstep(.125,.095,r);d-=.004*sstep(.2,.8,b/Math.max(r,1e-4))*(G(rr-.047,.004)+.7*G(rr-.058,.004));}
    const wf=sstep(.05,.0,Math.abs(f-.27)-.03)*sstep(.10,.02,X);d-=.0019*wf*Math.sin((z-.55*f+.18*X)*190+2.2*noise(x*22,y*22,z*22))*sstep(.40,.45,z)*sstep(.56,.50,z); // bridge
    d-=.0052*sstep(.55,.60,z)*sstep(.72,.66,z)*sstep(.11,.05,X)*sstep(.1,.16,f)*Math.sin((X*1.1+z*.35)*150+3*noise(x*16,y*16,z*16)); // frown
    d-=.0042*sstep(.20,.24,f)*sstep(.35,.31,f)*sstep(.24,.27,z)*sstep(.42,.36,z)*sstep(.045,.07,X)*Math.sin((f*.8+z*1.0)*170+2.5*noise(x*20,y*20,z*20)); // side of the snout
    d-=.0032*noise(x*28,y*28,z*28)+.0015*noise(x*75,y*75,z*75);
    d+=.009*G(z-zm(f),.0055)*sstep(.196,.222,f);d-=.0035*G(z-zm(f)+.014,.008)*sstep(.21,.25,f);
    d+=.004*G(X,.004)*sstep(.36,.38,f)*sstep(.30,.27,z);}
  if(f>.27){d=smax(d,-nos(X,y,z),.007);d=smax(d,-nos2(X,y,z),.005);}
  return d;};
const all=(x,y,z)=>smin(face(x,y,z),neck(x,y,z)+.014*noise(x*9,y*9,z*9),.07);
const FL=[-.20,-.43,.10],FH=[.20,.075,.80];
const hideCol=(x,y,z)=>{const X=Math.abs(x),f=-y,p=[x,y,z],n=grad(all,x,y,z,.004);let c=mx(C.hide,C.light,.30*noise(x*11,y*11,z*11)+.18+.22*clamp(n[2]));c=mx(c,C.dark,.75*(1-cavity(all,p,.016)));c=mx(c,C.dark,.35*(1-cavity(all,p,.05)));c=mx(c,C.dark,.55*sstep(.1,-.8,n[2]));
  const nz=sstep(.325,.365,f+.12*(.30-z))*sstep(.20,.215,z);c=mx(c,C.nose,.8*nz);c=mx(c,C.light,.35*nz*clamp(n[2]));c=mx(c,C.warm,.5*sstep(.235,.20,z)*sstep(.2,.26,f));
  if(nos(X,y,z)<.006||nos2(X,y,z)<.003)c=mx(c,C.deep,.9);c=mx(c,C.deep,.85*G(z-zm(f),.006)*sstep(.20,.23,f));
  const[a,b,e]=eyeL(X,y,z),r=Math.hypot(a,b);if(e>-.01){c=mx(c,C.deep,.75*sstep(.052,.034,Math.hypot(a*.85,b*1.25)));c=mx(c,hex('#7c2410'),.38*sstep(.050,.024,Math.hypot(a*.8,b*1.3)));}
  return mx(c,C.dark,.6*sstep(.02,-.06,f));};
const biggest=m=>{const n=m.p.length/3,r=new Int32Array(n).map((_,i)=>i),f=i=>{while(r[i]!==i)i=r[i]=r[r[i]];return i;};for(let i=0;i<m.f.length;i+=4)for(let k=1;k<4;k++)r[f(m.f[i])]=f(m.f[i+k]);const c=new Map();for(let i=0;i<n;i++)c.set(f(i),(c.get(f(i))||0)+1);const b=[...c].sort((x,y)=>y[1]-x[1])[0][0],q=[];for(let i=0;i<m.f.length;i+=4)if(f(m.f[i])===b)q.push(m.f[i],m.f[i+1],m.f[i+2],m.f[i+3]);return{...m,f:new Int32Array(q)};}; // drops crumbs of clay
M.part('Head','Hide',()=>biggest(mesh(all,FL,FH,.0013*Q,1)),hideCol);
M.part('Neck','Hide',()=>mesh((x,y,z)=>all(x,y,z)+.002,[-.27,-.10,-.04],[.27,.76,.90],.0045*Q,1),()=>C.deep);
// ---------------- eyes: burning coals
M.part('Eyes','Glow',()=>{const b=new Bag();for(const s of[-1,1])b.grid(72,40,(u,v)=>{const t=v*Math.PI,a=u*TAU*s,r=.0338;const l=[Math.sin(t)*Math.cos(a)*r,Math.sin(t)*Math.sin(a)*r,Math.cos(t)*r],w=V.add(EYE,V.add(V.add(V.mul(EA,l[0]),V.mul(EB,l[1])),V.mul(EN,l[2])));return[w[0]*s,w[1],w[2]];},(u,v)=>{const r=v*Math.PI*.0338*1.25,n=.0016*noise(Math.cos(u*TAU)*5,Math.sin(u*TAU)*5,v*30);let c=mx([.95,.55,.10],[.85,.20,.006],sstep(.002,.0075,r+n));c=mx(c,[.42,.030,.001],sstep(.0065,.013,r+n));c=mx(c,[.05,.003,.001],sstep(.0125,.020,r+n));return mx(c,[.004,.001,.001],sstep(.021,.030,r));},{closeU:true});return b.out();});
// ---------------- horns: flattened, deep growth rings at the root, smooth and dark at the tip
const HP=[P(.05,.045,.672),P(.16,0,.675),P(.28,-.026,.652),P(.395,-.065,.672),P(.472,-.115,.752),P(.482,-.131,.868),P(.41,-.127,.972),P(.262,-.089,1.052)],hs=spline(HP),HR=spline([.080,.086,.078,.073,.060,.047,.030,.001].map(v=>[v])),hr=v=>Math.max(.0008,HR(v)[0])/1.34;
const RG=[];{const r=rng(11);let v=.12;while(v<.62){RG.push([v,.004+.006*r(),(.35+1.0*r()*r()+.2)*sstep(.66,.35,v)]);v+=.016+.030*r()*(r()+.4)+.03*sstep(.35,.6,v);}}
const ringH=(v,a)=>{const w=v+.005*Math.sin(a*2+1)+.007*noise(Math.cos(a)*2,Math.sin(a)*2,v*14);let h=0;for(const[r,s,k]of RG)h+=k*(G(w-r-.004,s*1.3)-.9*G(w-r+.004,s*.7));return h;};
M.part('Horns','Leather',()=>{const b=new Bag();for(const s of[-1,1])b.tube(t=>{const p=hs(t);return[p[0]*s,p[1],p[2]];},hr,128,Math.round(760/Q),(u,v,p)=>{const a=u*TAU,h=ringH(v,a),up=Math.sin(a);let c=mx(C.hornL,C.hornM,sstep(.18,.52,v)+.35*noise(u*16,v*24,3));c=mx(c,C.hornD,sstep(.40,.80,v)*.95);c=mx(c,C.hornD,.88*sstep(.55,-.35,up+.35*noise(u*20,v*30,7))*sstep(.8,.5,v));c=mx(c,C.hornD,.75*clamp(-h));c=mx(c,C.hornL,.30*clamp(h));c=mx(c,C.hornD,.45*sstep(.1,.5,noise(u*70,v*7,9)));return mx(c,C.hornM,.22*sstep(.45,.95,up)*sstep(.5,.7,v)*sstep(.9,.75,v));},{up:[0,0,1],flat:1.34,mod:(u,v)=>{const a=u*TAU;return 1+.060*ringH(v,a)+.020*noise(Math.cos(a)*3,Math.sin(a)*3,v*16)+.012*noise(Math.cos(a)*14,Math.sin(a)*14,v*5)*sstep(1,.7,v)+.05*Math.max(0,Math.cos(a*2))*sstep(.8,.4,v);}});return b.out();});
// ---------------- ears: hanging cups, the right one torn
const eR=P(.150,-.005,.530),eT=P(.385,-.122,.462),eM=P(.275,-.045,.515),eq=t=>V.add(V.add(V.mul(eR,(1-t)**2),V.mul(eM,2*t*(1-t))),V.mul(eT,t*t)),eW=V.norm([.10,-.12,.98]),eN=V.norm([.10,-.93,-.34]);
const ear=(torn,inn)=>(s,v)=>{const k=2*s-1,w=.066*Math.pow(Math.sin(Math.PI*Math.pow(clamp(v*.985+.012),.62)),.8)+.012*(1-v);let W=w*(k<0?1.0:.95);if(torn&&k<0)W*=1-.62*G(v-.62,.030)-.30*G(v-.80,.022)+.10*G(v-.55,.03);W*=1+.03*noise(v*14,k*3,torn?5:9);const cup=.052*Math.pow(1-v,.55)*(1-k*k)*(v<.05?1:1),c=eq(v);return V.add(c,V.add(V.mul(eW,k*W*(inn?.88:1)),V.mul(eN,-cup+(inn?.0052+.004*(1-k*k):0))));};
const flip=(s,p)=>s<0?[-p[0],p[1],p[2]]:p;
M.part('Ears','Hide',()=>{const b=new Bag();for(const s of[-1,1]){sheet(b,(u,v)=>flip(s,ear(s<0,0)(u,v)),.008,60,160,(u,v)=>mx(C.hide,C.dark,.3+.6*noise(u*6,v*9,2)));sheet(b,(u,v)=>flip(s,ear(s<0,1)(u,v*.95+.01)),.003,60,160,(u,v)=>{const e=Math.min(u,1-u)*2;let c=mx(C.dark,C.pink,sstep(-.1,.75,e)*sstep(1.05,.6,v)*sstep(.0,.22,v));return mx(c,C.dark,.5*Math.max(0,Math.sin(u*TAU*3+v*3))*sstep(.7,.2,v)+.25*noise(u*9,v*20,4));});}return b.out();});
// ---------------- nose ring
M.part('Ring','Metal',()=>{const b=new Bag(),c=P(0,.402,.248),an=-.16,x=[Math.cos(an),Math.sin(an),0],z=V.norm([.0,.42,1]),R=.058;b.tube(t=>{const a=t*TAU;return V.add(c,V.add(V.mul(x,Math.cos(a)*R),V.mul(z,Math.sin(a)*R)));},v=>.0088,40,260,(u,v,p)=>mx(C.gold,C.goldD,.35+.8*noise(p[0]*70,p[1]*70,p[2]*70)),{up:V.cross(x,z),loop:true,mod:(u,v)=>1+.05*noise(u*5,v*40,2)});return b.out(true);});
// ---------------- fur
const far=(p,s)=>{let m=9;for(let i=0;i<=14;i++){const t=i/28,c=hs(t);m=Math.min(m,V.len(V.sub([Math.abs(p[0]),p[1],p[2]],c))-hr(t)*1.2);}return m>s;};
const tone=(k,l=0)=>v=>mx(mx(C.deep,C.fur,sstep(0,.35,v)),C.furT,(sstep(.35,1,v)*.55+l)*k);
M.part('FurNeck','Hair',()=>{const b=new Bag(),R=rng(3),m=mesh(all,[-.27,-.09,-.04],[.27,.76,.90],.0040,1);scatter(b,all,m.p,.0092*Math.sqrt(Q),p=>{const f=-p[1],X=Math.abs(p[0]);if(f>.075||!far(p,.0))return null;if(f>-.02&&p[2]>.47&&X>.12)return null;const top=sstep(.10,.02,X)*sstep(.55,.68,p[2]),l=.074+.05*noise(p[0]*8,p[1]*8,p[2]*8)+.03*sstep(.3,.08,p[2]);return{dir:[p[0]*.8,.42+.5*top-.55*sstep(.45,.15,p[2]),-1+1.25*top],len:l,w:.0040+.0024*R(),lift:.16+.35*top,thick:.5,col:tone(.55+.5*R()+.9*noise(p[0]*14,p[1]*14,p[2]*14),.04+.25*Math.max(0,noise(p[0]*9+4,p[1]*9,p[2]*9)))};},R,{seg:7,ns:6,jitter:.45});return b.out();});
M.part('FurFace','Hair',()=>{const b=new Bag(),R=rng(7),m=mesh(all,[-.2,-.34,.1],[.2,.075,.80],.0024,1);scatter(b,all,m.p,.0036*Math.sqrt(Q),p=>{const f=-p[1],X=Math.abs(p[0]),z=p[2],[a,e,c]=eyeL(X,p[1],z);if(f>.335||(c>-.03&&Math.hypot(a,e*1.15)<.050+.050*R())||!far(p,.002))return null;if(z<.235&&f>.17)return null;const crest=sstep(.64,.74,z),jaw=sstep(.44,.28,z)*sstep(.17,.09,f),bridge=sstep(.13,.25,f);if(R()<.45*sstep(.10,.17,f)*sstep(.40,.46,z)||R()<.95*sstep(.17,.29,f+.05*sstep(.02,.09,X)*sstep(.42,.32,z)))return null;const l=lerp(lerp(.021,.034,crest),.045,jaw)*(1-.62*bridge)*(c>-.03?lerp(.5,1,sstep(.06,.13,Math.hypot(a,e))):1);return{dir:[p[0]*1.6*(1-.4*crest)+.3*Math.sign(p[0])*jaw,.75-.5*crest+.2*jaw,.45*(1-jaw)+.7*crest-1.1*jaw],len:l,w:lerp(lerp(.0020,.0012,bridge),.0036,Math.max(crest,jaw)),lift:.10+.05*crest+.10*jaw,thick:.35,col:tone(.7+.6*R(),.10*(1-crest))};},R,{seg:6,ns:6,jitter:.35,sink:-.0006});return b.out();});
M.part('Locks','Hair',()=>{const b=new Bag(),R=rng(21),r=(a,c)=>a+(c-a)*R(),lock=(p,d,l,w,k=1)=>{const o=push(all,p,-.004),n=grad(all,...o,.006),e=V.norm(d);b.lock(o,V.add(o,V.add(V.mul(e,l*.5),V.mul(n,l*.16))),V.add(o,V.add(V.mul(e,l),[0,0,-l*.06])),n,w,w*.5,tone(k,.04),{seg:12,ns:8,side:r(-.2,.2)});};
  for(let i=0;i<230;i++){const f=r(-.46,.06),x=r(-.055,.055)*(1+f*-.6);lock([x,-f,.86],[x*4+r(-.35,.35),.75+r(-.3,.3),.75+r(-.35,.35)],r(.05,.10)*(f<-.3?1.35:1),r(.0035,.007),r(.6,1.2));} // crest
  for(let i=0;i<190;i++){const t=R(),s=R()<.5?-1:1;lock([s*r(.0,.10),-lerp(.20,-.10,t),lerp(.12,.10,t)],[s*r(-.1,.3),r(-.1,.4),-1],r(.045,.10)*lerp(.75,1.25,t),r(.0035,.006),r(.5,1));} // beard
  for(let i=0;i<420;i++){const a=r(0,TAU),q=Math.sqrt(R()),ca=Math.cos(a),sa=Math.sin(a);lock([ca*.15*q,.255+sa*.15*q,lerp(.06,.16,q*R())],[-ca*.30*q,-sa*.30*q-.12,-1],r(.05,.15)*lerp(1.15,.7,q),r(.004,.008),r(.5,1.1));} // fringe under the neck
  for(let i=0;i<150;i++){const s=R()<.5?-1:1,t=R();lock([s*.17,-lerp(.10,-.03,t),lerp(.25,.48,t)],[s*.35,.55,-1],r(.045,.085),r(.0035,.006),r(.7,1.3));} // jaw ruff
  for(let i=0;i<70;i++){const s=R()<.5?-1:1,a=r(-1.2,1.2);lock([s*(.125+.01*R()),-.03-.05*Math.sin(a),.675+.07*a],[s*1,.15,.1*a+r(-.2,.2)],r(.025,.05),r(.0022,.004),r(.8,1.4));} // over the horn roots
  return b.out();});
M.part('Whiskers','Hair',()=>{const b=new Bag(),R=rng(31),r=(a,c)=>a+(c-a)*R();for(let i=0;i<120;i++){const s=R()<.5?-1:1,lip=i%4===0,p=push(all,lip?[s*.09,-r(.26,.35),r(.225,.26)]:[s*r(0,.06),-r(.22,.36),.12],-.001),n=grad(all,...p,.004),d=V.norm(V.add(n,[r(-.4,.4),r(-.4,.2),-.5])),l=r(.02,lip?.05:.045);b.tube(t=>V.add(p,V.add(V.mul(d,l*t),[0,0,-l*.35*t*t])),v=>.0007*(1-.85*v),5,8,()=>C.furT);}
  for(const s of[-1,1])for(let i=0;i<7;i++){const p=push(all,[s*r(.13,.17),-r(.17,.21),r(.58,.60)],0),d=V.norm([s*r(.7,1),r(-.6,-.2),r(.1,.4)]),l=r(.02,.05);b.tube(t=>V.add(p,V.add(V.mul(d,l*t),[0,0,-l*.3*t*t])),v=>.0007*(1-.85*v),5,8,()=>C.deep);}
  for(const s of[-1,1])for(let i=0;i<260;i++){const v=.02+.9*R(),k=R()<.5?r(0,.12):r(.80,1),o=flip(s,ear(s<0,0)(k,v)),d=V.norm(flip(s,V.add(V.mul(eW,k<.5?-.5:.5),[.7,-.35+r(-.3,.3),r(-.35,.1)]))),l=r(.012,.03);b.lock(o,V.add(o,V.mul(d,l*.5)),V.add(o,V.add(V.mul(d,l),[0,0,-l*.2])),[0,-1,0],.0016,.0008,tone(1),{seg:5,ns:6});}
  return b.out();});
const hs2=(pts,op,r,st)=>[-1,1].map(s=>brush(op,pts.map(([X,f,z])=>push(all,[s*X,-f,z],0)),r,st));
M.done({strokes:()=>({Head:[ // by hand: veins on cheek and snout, scowl lines, lip corner
 ...hs2([[.13,.17,.44],[.11,.22,.40],[.10,.26,.365],[.09,.29,.345]],'ridge',.0075,.0042),...hs2([[.11,.22,.40],[.12,.20,.36],[.115,.21,.325]],'ridge',.006,.0034),...hs2([[.14,.10,.47],[.145,.09,.42],[.135,.11,.37],[.125,.13,.33]],'ridge',.008,.0040),
 ...hs2([[.050,.250,.500],[.047,.235,.535],[.052,.215,.565]],'crease',.012,.006),...hs2([[.028,.255,.505],[.022,.24,.545],[.026,.215,.585]],'crease',.010,.0045),...hs2([[.090,.215,.535],[.115,.190,.565],[.140,.150,.600]],'crease',.010,.0045),
 ...hs2([[.075,.215,.225],[.082,.200,.205],[.080,.195,.185]],'crease',.010,.005),...hs2([[.085,.250,.33],[.090,.235,.285],[.086,.222,.245]],'crease',.012,.005),...hs2([[.095,.30,.345],[.105,.275,.31],[.098,.275,.27]],'crease',.010,.0045)]}),
 closeups:[{label:'face',at:[-.05,-.27,.42],size:.42,turn:50,high:.02},{label:'eye',at:[-.12,-.19,.51],size:.17,turn:50,high:.02},{label:'nose',at:[-.03,-.36,.27],size:.2,turn:50,high:.02},{label:'horn',at:[-.25,.02,.72],size:.42,turn:40,high:.05},{label:'ear',at:[-.26,.05,.5],size:.24,turn:50,high:0},{label:'behind',at:[0,.2,.55],size:.7,turn:215}],
 match:[{image:'../reference/sheet.png',crop:[40,18,229,281],k:.004,cx:175,ground:295,turn:50}],backdrop:[.17,.155,.13]});
```
