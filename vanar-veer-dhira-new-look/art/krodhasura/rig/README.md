# Krodhasura, game version

The three-armed boss, made from the approved sculpt `../Krodhasura_sculpt.blend` (which is untouched). 4.2 m tall to the tips of the horns, about three times Dhira. He faces -Y in Blender, +Z in the glb.

| File | What it is |
|---|---|
| `Krodhasura_game.glb` | for Godot: body, face, mace, sword, skeleton, 9 movements, one 2048 sheet with metal and glow |
| `Krodhasura_rigged.blend` | the same in Blender, for changes by hand |
| `sheets/` | the second colour sheet, see "The two colour sheets" |
| `renders/` | `Krodhasura_look.png` (four sides, face), `Krodhasura_compare.png` (sculpt above, game version below), `Krodhasura_faces.png`, `Krodhasura_hands.png`, `Krodhasura_bend.png`, `Krodhasura_moves.png` (three moments of each: Idle, Walk, Guard / MaceSmash, SwordSlash, Rage / BurningGrab, Hit, Yield) |
| `src/` | how it is made; `../../kit/make.sh <this folder> <work folder>` does everything |

**59,844 triangles**: body 49,358, face 6,062, mace 3,104, sword 1,320. Budget 60,000, because he is seen alone.

## Arms and bones

- **Left** = the burning arm with the thorn gauntlet. **Right** = the raised arm with the mace. **Third** = the lower right arm with the sword (`ThirdShoulder, ThirdUpperArm, ThirdLowerArm, ThirdHand` and all its fingers).
- 149 bones. Besides the usual ones: `LeftGuard`, `RightGuard` (shoulder guards), `LeftKnee`, `RightKnee` (knee plates), `Skirt...` (front, back and side plates, one bone per plate), `FrontCloth`, `BackClothL/R`, `GreyCloth`, `HairB1` to `HairB5`, `HairFL`, `HairFR`, `Necklace`. Cloth, plates, hair and necklace already swing inside the movements; the game does not have to move them.
- His rest pose is the sculpted fighting pose, not a neutral one. `src/kpose.py` teaches the shared tools about that.
- Face shapes: BlinkLeft BlinkRight EyesWide MouthOpen MouthO Smile Sad BrowUp Angry. In a roar the jaw turns 25 degrees; the teeth, tusks and beard follow.

## Weapons

`Krodhasura_Mace` hangs on the bone `RightHandProp`, `Krodhasura_Sword` on `ThirdHandProp`. Each is its own object, so the game can hide it or hand it over to physics. In Yield they fall and lie still by themselves.

## Movements (30 frames a second)

| Name | Frames | Loop | Notes |
|---|---|---|---|
| Idle | 150 | yes | two heavy breaths; the burning hand twitches and its fingers work |
| Walk | 49 | yes | ground speed 1.41 m/s |
| Guard | 90 | yes | all attacks start and end in this pose |
| MaceSmash | 100 | no | wind-up 0 to 38, **lands at frame 44** on the ground about 4 m in front of him, mace stays down until 64 (safe time to hit him) |
| SwordSlash | 80 | no | wind-up 0 to 31, sweeps from his right to his left 1.0 to 1.4 m above the ground, **dangerous from 34 to 39, straight ahead at 36**, reach 3.2 m |
| BurningGrab | 90 | no | wind-up 0 to 33, **the claws reach the hero at frame 38**, 2.7 m in front of him and 1.1 m above the ground, and are shut by 41; he pulls back from 52 |
| Rage | 150 | no | start of the second part of the fight: folds up until 36, roars from 44 to 104 with the burning arm raised |
| Hit | 26 | no | |
| Yield | 130 | no | mace leaves the hand at 20, sword at 26; on one knee at 66; head down at 112. Hold the last frame and turn him to smoke |

## The two colour sheets

The plan says no blood. In `Krodhasura_game.glb` the red marks of the sculpt are therefore changed: rust on the sword, broad strokes of dark war paint on chest, back and arms. `sheets/Krodhasura_basecolor_sculpt_marks.png` is the same sheet with the marks exactly as sculpted. Both fit the same model. To switch in Godot, open the glb's material and put the other picture in Albedo > Texture. If the model is ever built again, the second sheet has to be made again too, because the places on the sheet move: build with `KRO_MARKS=sculpt` into a second work folder, then run `src/second_sheet.py` (its first lines say how).

## Not done, or worth knowing

- The smoke at the end, the fire cracks in the face and the glow of the burning arm in the second part of the fight are effects for the game; they are not in the model.
- The strands of the thick hair locks are softer than in the sculpt, and there is a dark line in the shadow under the chin, where neck and body meet. Both are only seen in close-up.
- The knobbed end of the mace touches his own right shoulder armour while the mace lies on the ground (MaceSmash 44 to 72), and the mace touches the sword arm for a moment at SwordSlash 4 to 8.
- Smile and Sad are small, because teeth and tusks cover the mouth. He has no run and no fall movement.
- The movements were checked by numbers and in still pictures, not yet in Godot.
