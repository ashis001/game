"""Who the zombies are. Bodies come from MakeHuman (MPFB), clothes and skins from its CC0 packs.
macro: MakeHuman sliders 0..1. cloth tints are linear multipliers on the garment texture."""
BROWN, OLIVE, GREY, RUST, DENIM = (.50, .38, .27), (.42, .42, .28), (.42, .41, .40), (.48, .26, .18), (.42, .46, .50)
GAUNT = {"head/head-fat-decr": .8, "cheek/l-cheek-volume-decr": 1, "cheek/r-cheek-volume-decr": 1, "cheek/l-cheek-bones-incr": .7, "cheek/r-cheek-bones-incr": .7, "eyes/l-eye-push1-in": .6, "eyes/r-eye-push1-in": .6, "eyes/l-eye-bag-incr": 1, "eyes/r-eye-bag-incr": 1}
CAST = {
 "ZombieWorker": dict(macro=dict(gender=1, age=.62, muscle=.50, weight=.46, height=.52), face=GAUNT, skin="middleage_caucasian_male", rot=(.50, .53, .40),
    wear=[("male_worksuit01", (.40, .30, .20)), ("shoes03", (.6, .5, .4))], hair=None, blood=.55, seed=1),
 "ZombieOld": dict(macro=dict(gender=1, age=.92, muscle=.36, weight=.36, height=.48), face=GAUNT, skin="old_caucasian_male", rot=(.55, .52, .42),
    wear=[("male_casualsuit03", BROWN), ("shoes01", (.5, .45, .4))], hair=None, blood=.7, seed=2),
 "ZombieWoman": dict(macro=dict(gender=0, age=.58, muscle=.40, weight=.36, height=.50), face=GAUNT, skin="middleage_caucasian_female", rot=(.50, .54, .46),
    wear=[("female_casualsuit01", (.55, .42, .36))], hair=("bob02", (.30, .26, .22)), blood=.6, plain=True, seed=3),
 "ZombieRunner": dict(macro=dict(gender=1, age=.45, muscle=.58, weight=.22, height=.56), face=GAUNT, skin="young_caucasian_male", rot=(.60, .54, .44),
    wear=[("toigo_basic_tucked_t-shirt", RUST), ("cortu_cargo_pants", (.75, .7, .6))], hair=("short02", (.35, .3, .25)), blood=.95, jaw=.85, seed=4),
 "ZombieBrute": dict(macro=dict(gender=1, age=.60, muscle=1.0, weight=.78, height=.80, proportions=.35), face={"head/head-scale-horiz-decr": .5, "head/head-scale-vert-decr": .6, "head/head-scale-depth-decr": .4, "neck/measure-neck-circ-incr": 1, "eyes/l-eye-push1-in": .6, "eyes/r-eye-push1-in": .6}, skin="middleage_caucasian_male", rot=(.60, .42, .36),
    wear=[("toigo_wool_pants", (.55, .50, .42)), ("shoes03", (.5, .42, .35))], hair=None, blood=.6, seed=5,
    bulge=[(.19, 0, .80, .16, .050), (.0, .06, .80, .24, .045), (.34, 0, .72, .17, .035), (.0, -.10, .70, .20, .025), (.10, 0, .40, .18, .025)]),
 "ZombieSpitter": dict(macro=dict(gender=1, age=.62, muscle=.25, weight=1.0, height=.50), face={"head/head-fat-incr": 1, "neck/measure-neck-circ-incr": 1, "stomach/stomach-tone-decr": .8}, skin="middleage_asian_male", rot=(.50, .62, .30),
    wear=[("namuhekam_male_polo_shirt", (.55, .56, .36)), ("toigo_wool_pants", (.5, .46, .40)), ("shoes04", (.5, .5, .5))], hair=None, blood=.35, bile=1, sores=("SoreGreen", 12), seed=6,
    bulge=[(0, -.14, .60, .24, .075), (.0, -.06, .86, .11, .030)]),
 "ZombieExploder": dict(macro=dict(gender=1, age=.66, muscle=.30, weight=1.0, height=.55), face={"head/head-fat-incr": 1, "stomach/stomach-pregnant-incr": .9, "neck/measure-neck-circ-incr": 1}, skin="old_caucasian_male", rot=(.66, .52, .32),
    wear=[("toigo_wool_pants", (.45, .40, .34))], hair=None, blood=.5, sores=("SoreOrange", 40), seed=7,
    bulge=[(0, -.16, .60, .30, .15), (.06, .10, .78, .20, .035), (.30, 0, .70, .10, .02)]),
 "ZombieScreamer": dict(macro=dict(gender=1, age=.78, muscle=.30, weight=.14, height=.66), face=GAUNT, skin="old_caucasian_male", rot=(.52, .56, .58),
    wear=[("toigo_male_suit_tie_and_jacket", (.62, .60, .58)), ("shoes04", (.5, .5, .5))], hair=("short04", (.6, .6, .6)), blood=.5, jaw=1.0, seed=8),
}
