# Gilu, the palm squirrel

The little guide: 0.30 m to the ears (tail and tufts a little higher), three cream stripes, a red thread with a seed.

| File | What it is |
|---|---|
| `Gilu_game.glb` | for the game: two meshes, `Gilu_Face` (9 face shapes) and `Gilu_Body`, 60 bones, 5 movements |
| `Gilu_rigged.blend` | the same, to work on in Blender |
| `renders/` | look, face, hands, bends, movements |
| `src/make.sh <work folder>` | rebuilds everything from nothing; stops before the export if a movement fails its check |

14,504 triangles (Body 9,918, Face 4,586), slightly over the 14,000 aimed for. One material, one 1024 sheet (colour, normal, roughness). For a 2048 sheet, change `src/size.txt`.

Face shapes: BlinkLeft BlinkRight EyesWide MouthOpen MouthO Smile Sad BrowUp Angry.

## Movements (30 frames a second, he stays in place)

| Name | Length | Loop | Notes |
|---|---|---|---|
| Idle | 5.0 s | yes | quick looks with holds, nose, blinks, tail flicks |
| Run | 0.4 s | yes | bounding on four legs. Move him at **1.26 m/s** so hands and feet do not slide; change the playing speed in the same proportion |
| Talk | 4.0 s | yes | open hands, mouth and brows. The mouth does not follow a recorded voice |
| Point | 3.2 s | no | looks at the player, then points to **his own left** (+X). Starts and ends standing |
| Cheer | 1.6 s | yes | two jumps, the second with legs apart and eyes shut |

Tail, ears and seed swing inside the clips; nothing has to be simulated in the game.

## Known limits

- The tail is fluffy strips over a solid core; close up from behind, single strips can be told apart.
- With the eyes shut, the brow fur looks slightly crumpled from very near.
- At the tightest moment of Run the knees rise a little above the back.
- Point has no version to the right.
- Not yet tried in Godot or on a phone; the .glb was only opened again in Blender.
