# Dhira: the game version

The approved sculpt made light enough for a game, with a skeleton, a moving face and the first six movements.

- `Dhira_game.glb`: the file for the game (Godot 4). Body, face, staff, one painted material, all movements.
- `Dhira_rigged.blend`: the same in Blender 5.3, pictures packed inside. Movements are in the NLA editor; unmute one to see it.
- `renders/`: game version against the sculpt, hands, faces, movement video.
- `src/`: how it is made. `src/make.sh <work folder>` rebuilds everything from `../Dhira_sculpt.blend` in about 2 minutes and prints the checks.

| | |
|---|---|
| Triangles | 49,300 with the staff (the sculpt has 1.1 million faces) |
| Bones | 96: spine, arms, legs, toes, 5 palm-and-finger chains per hand, eyes, ears, tail (10), scarf, sash, front and back cloth, conch, hair |
| Face shapes | BlinkLeft, BlinkRight, EyesWide, MouthOpen, MouthO, Smile, Sad, BrowUp, Angry |
| Paint | One 2048 sheet: colour, bumps, and shadow + roughness |

## Movements (30 frames a second)

| Name | Length | Loops | Note |
|---|---|---|---|
| Idle | 4.0 s | yes | Breathes, looks about, blinks |
| Walk | 1.0 s | yes | Move Dhira at **0.80 m/s** so the feet do not slide |
| Run | 0.67 s | yes | Move Dhira at **3.6 m/s** |
| Jump | 1.47 s | no | Leaves the floor at 0.45 s, lands at 1.1 s; rises 0.5 m by itself |
| StaffCombo | 3.07 s | no | Three hits: sweep at 0.55 s, overhead at 1.33 s, thrust at 2.1 s |
| BlowConch | 4.73 s | no | Horn sounds from 2.0 to 3.4 s. **Hide `Dhira_Staff`** during it: both hands are needed |

Set Idle, Walk and Run to loop in the game; a .glb file cannot carry that setting.
The staff is its own mesh on the bone `RightHandProp`, so another weapon can replace it. `LeftHandProp` is the same place in the left hand.

## Checked

`src/check_moves.py` measures the real skin on every frame: no foot goes below the floor, planted feet keep one speed, loops join exactly, and the left hand stays within 1 mm of the staff in the attack. `src/test_poses.py` makes the hand, face, leg and body test pictures.

## Not done yet

- Not tried on a phone. A lighter version for low-cost phones will probably be needed.
- Movements for climbing, swinging, dodging, blocking, getting hit, carrying, the tail grab, the other weapons, and lip shapes matched to speech.
- Scarf, sash and tail movement is saved inside each movement. It does not yet react to the player turning.
