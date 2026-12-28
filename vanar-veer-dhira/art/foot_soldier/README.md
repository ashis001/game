# Demon foot soldier (`FootSoldier`, 1.70 m to the crown, about 1.78 m with horns and crest)

13,066 triangles, one 1024 sheet, prop `Club` (right hand), hold `onehand`.
Movements: Idle, Walk, Run, Guard, Strike, Hit, KnockBack (borrowed CC0 movement, ends lying on his back), Yield, Cheer.

## Where it comes from
- `cc0_models/orc-warrior.glb` (CC0, AI-made) through `kit/adopt.py`: waist mail, belt, hip plates, loincloth and thighs, repainted, made lean (`src/own.py`, `src/adopt.json`). Head, arms, shoulder pads, boots and axe of the orc are not used.
- `kit/human.py` (MakeHuman, CC0), reshaped: head, neck, arms, clawed hands, shins, feet (`src/donor.py`).
- Our own: cuirass, shoulder plate, straps, bead belt, boss, wraps, horns, tusks, crest, club (`src/gear.py`).

Build: `kit/make.sh art/foot_soldier <work folder>`.

## Known faults
- In very wide steps the trousers spread like a short skirt, because the orc's thighs and mail are one skin.
- In the tightest fist (1.25) the claw tips show through the back of the hand; the normal grip is clean.
- The mail between hip plates and loincloth is coarse from close by.
- Not yet tried in Godot; the .glb was only read back in Blender.
