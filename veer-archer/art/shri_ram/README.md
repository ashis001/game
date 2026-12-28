# Shri Ram, prince of Ayodhya in forest exile

A worshipped figure: calm, kind, fully dressed, never hurt or angry. Made entirely by code from `kit/human.py`; no bought or downloaded model, pattern or costume.

- `ShriRam_game.glb`: the file for the game. One 2048 sheet (colour, normal, roughness), skeleton, 9 face shapes, the movements.
- `ShriRam_rigged.blend`: the same figure in Blender, with every movement.
- `renders/`: `ShriRam_look.png` (four sides and face), `ShriRam_moves.png` (three moments of every movement), `ShriRam_faces.png` (blink, smile, talk and so on), `ShriRam_poses.png` (hands and deep bends).
- `src/`: `look.py` face and colours, `dress.py` cloth, beads, flowers and hair as reusable functions, `build.py` all parts, `rig.py` bones and hanging cloth, `moves_extra.py` how he carries the bow.

Rebuild from `art`: `kit/make.sh shri_ram <empty work folder>`.

| | |
|---|---|
| Height | 1.86 m, 2.0 m with the hair knot |
| Triangles | 32,568 (body and clothes 23,930, head 8,096, bow 542) |
| Movements | Idle, Walk, Bless, Namaste |
| Prop | `Bow` in the left hand (`LeftHandProp`) |
| Hanging parts that swing | front and back pleats, two sash ends, upper cloth, garland, five groups of hair |

In Namaste both palms are needed, so the bow leans in the crook of his left arm and returns to the hand at the end.

`dress.py` is written for the other exile figures too: `Dhoti`, `fan` (pleats), `ribbon_on` (sash, upper cloth), `rudraksha` (beads), `flower`, `leaf`, `Hair` (combed-up hair, coiled knot, loose locks) work on any body from `human()`.

## Not done

- No movement for drawing the bow or taking an arrow; the arrows are fixed in the quiver.
- The string of the bow is part of the bow mesh and does not bend.
- Seen close up: the beads are cut like small diamonds on the light mesh, and the hair line on the temples is slightly stepped.
- In Walk the upper end of the bow passes close in front of the left shoulder.
