"""The six Aether Guardians. Every design is original: silhouettes, palettes and emblems were chosen
to avoid resembling any existing comic character."""
from charlib import Char
from anims import base_set, merge, guard

GLOW_BLUE = (0.35, 0.78, 1.0)
GLOW_CYAN = (0.2, 1.0, 0.95)
GLOW_GREEN = (0.25, 1.0, 0.45)
DARK = (0.09, 0.095, 0.11)
GUN = (0.22, 0.23, 0.26)
SILVER = (0.72, 0.74, 0.78)

def _legs(c, plate, trim, under=DARK, boot=None, knee=None, heavy=1.0):
    boot = boot or plate
    knee = knee or trim
    k = heavy
    c.box("hips", (0.30 * k, 0.22, 0.16), (0, 0.005, 0.95), (0, 0, 0), under, bevel=0.03, taper=(1.0, 1.0, 0.8, 0.9))
    for sd, x in (("L", 1), ("R", -1)):
        c.limb("thigh." + sd, (0.10 * x, 0, 0.98), (0.11 * x, 0, 0.54), 0.115 * k, 0.085 * k, under)
        c.box("thigh." + sd, (0.17 * k, 0.09, 0.32), (0.11 * x, -0.07, 0.76), (4, 0, 0), plate, taper=(1.0, 1.0, 0.8, 1.0))
        c.box("thigh." + sd, (0.07, 0.15 * k, 0.28), (0.19 * x * k, 0.0, 0.78), (0, 0, 0), plate, bevel=0.015)
        c.ball("shin." + sd, 0.085 * k, (0.11 * x, -0.045, 0.52), (1, 0.8, 1), color=knee, mat="metal")
        c.limb("shin." + sd, (0.11 * x, 0, 0.52), (0.11 * x, 0.02, 0.12), 0.09 * k, 0.065 * k, under)
        c.box("shin." + sd, (0.16 * k, 0.14 * k, 0.36), (0.11 * x, -0.035, 0.30), (-3, 0, 0), plate, taper=(1.0, 1.0, 0.75, 0.85))
        c.box("shin." + sd, (0.05, 0.02, 0.22), (0.11 * x, -0.11, 0.31), (-3, 0, 0), trim, bevel=0.008, subd=1)
        c.box("foot." + sd, (0.14 * k, 0.27, 0.10), (0.11 * x, -0.06, 0.05), (0, 0, 0), boot, taper=(0.85, 0.8, 1.0, 1.0))
        c.box("foot." + sd, (0.12 * k, 0.07, 0.05), (0.11 * x, -0.18, 0.03), (12, 0, 0), trim, bevel=0.01, subd=1)

def _arms(c, plate, trim, under=DARK, glove=None, big=1.0):
    glove = glove or plate
    for sd, x in (("L", 1), ("R", -1)):
        c.limb("upperarm." + sd, (0.21 * x, 0, 1.47), (0.25 * x, 0, 1.18), 0.085 * big, 0.07 * big, under)
        c.box("upperarm." + sd, (0.14 * big, 0.15 * big, 0.18), (0.24 * x, 0, 1.30), (0, 0, 0), plate, taper=(1.0, 1.0, 0.85, 0.85))
        c.ball("forearm." + sd, 0.072 * big, (0.25 * x, 0.0, 1.17), color=trim)
        c.limb("forearm." + sd, (0.25 * x, 0, 1.16), (0.27 * x, -0.02, 0.93), 0.07 * big, 0.055 * big, under)
        c.box("forearm." + sd, (0.14 * big, 0.145 * big, 0.21), (0.262 * x, -0.012, 1.03), (4, 0, 0), plate, taper=(0.88, 0.88, 1.08, 1.08))
        c.cyl("forearm." + sd, 0.078 * big, 0.078 * big, 0.035, (0.268 * x, -0.018, 0.95), (4, 0, 0), trim, seg=28)
        c.box("hand." + sd, (0.09, 0.105, 0.09), (0.275 * x, -0.025, 0.875), (0, 0, 0), glove, bevel=0.018)
        c.box("hand." + sd, (0.085, 0.10, 0.08), (0.278 * x, -0.03, 0.81), (8, 0, 0), glove, bevel=0.014, taper=(0.9, 0.85, 1, 1))
        c.box("hand." + sd, (0.035, 0.04, 0.07), (0.25 * x, -0.08, 0.86), (0, 0, 20 * x), trim, bevel=0.008, subd=1)

def _torso_base(c, under=DARK):
    c.limb("spine", (0, 0, 1.0), (0, 0, 1.34), 0.16, 0.19, under, seg=24)
    c.cyl("neck", 0.075, 0.07, 0.12, (0, 0, 1.56), color=under, seg=20)


# ======================================================================= AETHER
def aether():
    c = Char("aether")
    c.humanoid_rig()
    RED = (0.5, 0.06, 0.05); BRONZE = (0.75, 0.47, 0.2)
    _torso_base(c)
    # breastplate + hex core
    c.box("chest", (0.46, 0.29, 0.28), (0, -0.01, 1.40), (0, 0, 0), RED, taper=(1.1, 1.0, 0.8, 0.9, -0.01))
    c.box("chest", (0.36, 0.06, 0.17), (0, -0.15, 1.43), (8, 0, 0), RED, bevel=0.02)
    c.cyl("chest", 0.075, 0.075, 0.04, (0, -0.18, 1.42), (90, 0, 0), BRONZE, seg=6, subd=0, smooth=False)
    c.gem("chest", 0.055, 0.05, (0, -0.198, 1.42), (90, 0, 0), GLOW_BLUE, seg=6)
    c.mirror(c.box, "chest", (0.12, 0.03, 0.05), loc=(0.13, -0.155, 1.32), rot=(10, 0, -18), color=BRONZE, bevel=0.01, subd=1)
    c.mirror(c.box, "chest", (0.03, 0.02, 0.13), loc=(0.18, -0.16, 1.44), rot=(8, 0, -6), color=GLOW_BLUE, mat="glow", bevel=0.005, subd=1)
    # abdomen bands
    for i, z in enumerate((1.25, 1.18, 1.11)):
        c.box("spine", (0.35 - i * 0.02, 0.25, 0.065), (0, -0.012, z), (0, 0, 0), DARK if i % 2 else (0.18, 0.06, 0.05), bevel=0.012, subd=1)
    # belt + faulds
    c.box("hips", (0.38, 0.26, 0.075), (0, 0, 1.03), (0, 0, 0), BRONZE, bevel=0.015)
    c.cyl("hips", 0.035, 0.035, 0.02, (0, -0.135, 1.03), (90, 0, 0), GLOW_BLUE, mat="glow", seg=6, subd=0, smooth=False)
    c.box("hips", (0.16, 0.04, 0.15), (0, -0.135, 0.94), (-6, 0, 0), RED, taper=(1, 1, 0.75, 1))
    c.mirror(c.box, "hips", (0.12, 0.05, 0.15), loc=(0.17, -0.07, 0.94), rot=(-4, 10, -20), color=RED, taper=(1, 1, 0.8, 1))
    # pauldrons: layered
    for sd, x in (("L", 1), ("R", -1)):
        c.box("shoulder." + sd, (0.22, 0.25, 0.11), (0.27 * x, 0, 1.53), (0, -22 * x, 0), RED, bevel=0.035, taper=(0.75, 0.85, 1, 1))
        c.box("shoulder." + sd, (0.19, 0.24, 0.06), (0.31 * x, 0, 1.465), (0, -35 * x, 0), BRONZE, bevel=0.02)
        c.box("shoulder." + sd, (0.16, 0.22, 0.05), (0.33 * x, 0, 1.42), (0, -42 * x, 0), RED, bevel=0.02)
    _arms(c, RED, BRONZE)
    for sd, x in (("L", 1), ("R", -1)):
        c.cyl("hand." + sd, 0.025, 0.025, 0.01, (0.275 * x, 0.03, 0.86), (90, 0, 0), GLOW_BLUE, mat="glow", seg=16, subd=0)
        c.box("forearm." + sd, (0.025, 0.15, 0.11), (0.262 * x, -0.012, 1.04), (4, 0, 0), GLOW_BLUE, mat="glow", bevel=0.004, subd=1)
    _legs(c, RED, BRONZE)
    # helm: angular knight helm with T-visor and crest
    c.box("head", (0.25, 0.28, 0.27), (0, -0.01, 1.72), (0, 0, 0), RED, bevel=0.03, taper=(0.82, 0.9, 1.0, 1.0, 0.01))
    c.box("head", (0.2, 0.09, 0.15), (0, -0.135, 1.665), (-8, 0, 0), RED, bevel=0.02, taper=(1.0, 1, 0.7, 0.8))
    c.box("head", (0.18, 0.02, 0.03), (0, -0.152, 1.74), (0, 0, 0), GLOW_BLUE, mat="glow", bevel=0.005, subd=1)
    c.box("head", (0.03, 0.02, 0.08), (0, -0.18, 1.69), (-8, 0, 0), GLOW_BLUE, mat="glow", bevel=0.005, subd=1)
    c.mirror(c.box, "head", (0.03, 0.17, 0.13), loc=(0.13, -0.02, 1.70), rot=(0, 0, 0), color=BRONZE, bevel=0.01, subd=1, taper=(1, 0.8, 1, 1))
    c.box("head", (0.03, 0.3, 0.1), (0, 0.0, 1.88), (-10, 0, 0), BRONZE, bevel=0.01, taper=(0.6, 0.7, 1, 1))
    c.mirror(c.box, "head", (0.02, 0.09, 0.03), loc=(0.13, 0.05, 1.83), rot=(25, 0, -10), color=BRONZE, bevel=0.006, subd=1)
    c.cyl("neck", 0.085, 0.07, 0.05, (0, 0, 1.565), color=BRONZE, seg=24)
    # back thrusters
    c.box("chest", (0.3, 0.09, 0.28), (0, 0.16, 1.39), (0, 0, 0), DARK, bevel=0.025)
    for x in (1, -1):
        c.cyl("chest", 0.055, 0.045, 0.24, (0.1 * x, 0.22, 1.34), (8, 0, 0), GUN, seg=24)
        c.cyl("chest", 0.062, 0.062, 0.03, (0.1 * x, 0.23, 1.46), (8, 0, 0), BRONZE, seg=24)
        c.cyl("chest", 0.04, 0.03, 0.03, (0.1 * x, 0.235, 1.215), (8, 0, 0), GLOW_BLUE, mat="glow", seg=20)
        c.box("chest", (0.02, 0.08, 0.14), (0.17 * x, 0.23, 1.38), (10, 0, -10 * x), RED, bevel=0.008, subd=1)
    base_set(c, {"arms_out": 14, "elbow": -28})
    g = guard(14, -28)
    # PRIMARY: palm blast (release ~ frame 13)
    wind = merge(g, {"upperarm.R": (25, 10, 0), "forearm.R": (-70, 0, 0), "chest": (0, 0, -18), "spine": (0, 0, -6)})
    blast = merge(g, {"upperarm.R": (-88, 6, 0), "forearm.R": (5, 0, 0), "hand.R": (-60, 0, 0), "chest": (-4, 0, 12),
                      "spine": (0, 0, 6), "upperarm.L": (10, -20, 0), "thigh.R": (12, 0, 0), "thigh.L": (-14, 0, 0)})
    c.anim("attack", [(1, g), (8, wind), (13, blast), (17, merge(blast, {"upperarm.R": (12, 0, 0)})), (28, g)])
    # SKILL: homing missiles from shoulders (arms flare out, chest up) release ~ frame 14
    flare = merge(g, {"upperarm.L": (-30, -55, 0), "upperarm.R": (-30, 55, 0), "forearm.L": (-20, 0, 0), "forearm.R": (-20, 0, 0),
                      "chest": (-14, 0, 0), "head": (-10, 0, 0)})
    c.anim("skill", [(1, g), (8, merge(g, {"chest": (10, 0, 0), "spine": (8, 0, 0)}), {"hips": (0, 0, -0.06)}),
                     (14, flare, {"hips": (0, 0, 0.04)}), (24, flare), (34, g)])
    # ULTIMATE: Core Overdrive — charge (0-30), beam held (30-75), recover
    charge = merge(g, {"upperarm.L": (-40, -10, -30), "upperarm.R": (-40, 10, 30), "forearm.L": (-90, 0, 0), "forearm.R": (-90, 0, 0),
                       "spine": (14, 0, 0), "chest": (10, 0, 0), "thigh.L": (-30, 0, 0), "shin.L": (40, 0, 0), "thigh.R": (20, 0, 0), "shin.R": (30, 0, 0)})
    beam = merge(g, {"upperarm.L": (-74, 6, 0), "upperarm.R": (-74, -6, 0), "forearm.L": (25, 0, 0), "forearm.R": (25, 0, 0),
                     "hand.L": (-40, 0, 0), "hand.R": (-40, 0, 0), "chest": (4, 0, 0),
                     "thigh.L": (-16, 0, 0), "shin.L": (14, 0, 0), "thigh.R": (10, 0, 0), "shin.R": (8, 0, 0)})
    c.anim("ultimate", [(1, g), (24, charge, {"hips": (0, 0, -0.1)}), (32, beam, {"hips": (0, 0.03, -0.08)}),
                        (55, merge(beam, {"chest": (-3, 0, 0)}), {"hips": (0, 0.05, -0.08)}), (78, beam, {"hips": (0, 0.03, -0.08)}),
                        (92, g)])
    return c

# ======================================================================= AEGIS
def aegis():
    c = Char("aegis")
    c.humanoid_rig()
    NAVY = (0.07, 0.11, 0.28); SIL = SILVER; STEEL = (0.32, 0.36, 0.45)
    _torso_base(c)
    c.box("chest", (0.45, 0.28, 0.28), (0, -0.01, 1.40), (0, 0, 0), NAVY, taper=(1.12, 1.0, 0.82, 0.9, -0.01))
    c.box("chest", (0.34, 0.05, 0.15), (0, -0.15, 1.44), (8, 0, 0), SIL, bevel=0.02, taper=(1.0, 1, 0.6, 1))
    # chevron emblem (downward V of glow bars)
    c.mirror(c.box, "chest", (0.025, 0.02, 0.15), loc=(0.055, -0.18, 1.42), rot=(8, 0, 0), color=GLOW_CYAN, mat="glow", bevel=0.004, subd=1)
    c.box("chest", (0.03, 0.02, 0.03), (0, -0.18, 1.37), (8, 0, 0), GLOW_CYAN, mat="glow", bevel=0.004, subd=1)
    for i, z in enumerate((1.25, 1.18, 1.11)):
        c.box("spine", (0.34 - i * 0.02, 0.25, 0.065), (0, -0.012, z), (0, 0, 0), STEEL if i % 2 else NAVY, bevel=0.012, subd=1)
    c.box("hips", (0.37, 0.26, 0.075), (0, 0, 1.03), (0, 0, 0), SIL, bevel=0.015)
    # tabard front & back (cloth)
    c.box("hips", (0.2, 0.03, 0.42), (0, -0.14, 0.82), (-4, 0, 0), NAVY, mat="suit", bevel=0.01, taper=(1.0, 1, 0.8, 1))
    c.box("hips", (0.22, 0.03, 0.42), (0, 0.14, 0.82), (4, 0, 0), NAVY, mat="suit", bevel=0.01, taper=(1.0, 1, 0.8, 1))
    c.box("hips", (0.2, 0.035, 0.03), (0, -0.155, 0.62), (-4, 0, 0), SIL, bevel=0.006, subd=1)
    # tall collar + rounded pauldrons
    c.box("chest", (0.3, 0.26, 0.09), (0, 0.02, 1.55), (-8, 0, 0), STEEL, bevel=0.03, taper=(1.1, 1.1, 0.9, 0.9))
    for sd, x in (("L", 1), ("R", -1)):
        c.ball("shoulder." + sd, 0.13, (0.27 * x, 0, 1.50), (1.0, 1.05, 0.75), color=NAVY, subd=1)
        c.ring("shoulder." + sd, 0.115, 0.015, (0.27 * x, 0, 1.47), (0, -25 * x, 0), SIL, scale=(1, 1.05, 1))
    _arms(c, NAVY, SIL, glove=STEEL)
    _legs(c, NAVY, SIL, boot=STEEL)
    # helm: rounded with swept fin crest and narrow visor
    c.ball("head", 0.15, (0, -0.005, 1.72), (0.92, 1.05, 1.0), color=NAVY, subd=1)
    c.box("head", (0.2, 0.06, 0.035), (0, -0.14, 1.73), (0, 0, 0), GLOW_CYAN, mat="glow", bevel=0.008, subd=1, taper=(1, 1, 0.8, 1))
    c.box("head", (0.17, 0.08, 0.09), (0, -0.115, 1.64), (-10, 0, 0), SIL, bevel=0.02, taper=(1, 1, 0.75, 0.9))
    c.box("head", (0.035, 0.32, 0.12), (0, 0.03, 1.86), (-18, 0, 0), SIL, bevel=0.012, taper=(0.5, 0.6, 1, 1, 0.06))
    c.mirror(c.box, "head", (0.02, 0.14, 0.05), loc=(0.14, 0.03, 1.74), rot=(-20, 0, -8), color=SIL, bevel=0.008, subd=1, taper=(0.6, 0.6, 1, 1))
    # electromagnetic disc on left forearm: segmented ring + cyan core
    dl = (0.36, -0.02, 1.03)
    c.ring("forearm.L", 0.2, 0.025, dl, (0, 90, 0), SIL, seg=48)
    c.cyl("forearm.L", 0.19, 0.19, 0.03, dl, (0, 90, 0), STEEL, seg=6, subd=0, smooth=False)
    c.cyl("forearm.L", 0.12, 0.12, 0.05, dl, (0, 90, 30), NAVY, seg=6, subd=0, smooth=False)
    c.cyl("forearm.L", 0.065, 0.065, 0.07, dl, (0, 90, 0), GLOW_CYAN, mat="glow", seg=24, subd=0)
    for i in range(6):
        import math
        a = i * 60 * math.pi / 180
        c.box("forearm.L", (0.02, 0.05, 0.03), (dl[0] + 0.03, dl[1] + math.cos(a) * 0.155, dl[2] + math.sin(a) * 0.155), (i * 60 + 90, 0, 0), GLOW_CYAN, mat="glow", bevel=0.004, subd=1)
    base_set(c, {"arms_out": 10, "elbow": -40})
    g = merge(guard(10, -40), {"upperarm.L": (-25, 0, 0), "forearm.L": (-50, 0, 0)})
    # PRIMARY: cross-body backhand throw with the left arm (release ~ frame 12)
    wind = merge(g, {"upperarm.L": (-60, 60, 0), "forearm.L": (-60, 0, 0), "chest": (0, 0, -35), "spine": (0, 0, -12)})
    fling = merge(g, {"upperarm.L": (-80, -70, 0), "forearm.L": (10, 0, 0), "chest": (0, 0, 25), "spine": (0, 0, 10),
                      "thigh.L": (-15, 0, 0), "thigh.R": (14, 0, 0)})
    c.anim("attack", [(1, g), (8, wind), (12, fling), (16, fling), (28, g)])
    # ULTIMATE: Disc Storm — full spin wind-up, launch (release ~ frame 20)
    crouch = merge(wind, {"thigh.L": (-40, 0, 0), "shin.L": (50, 0, 0), "thigh.R": (-20, 0, 0), "shin.R": (40, 0, 0), "spine": (18, 0, 0)})
    launch = merge(fling, {"chest": (-12, 0, 0), "upperarm.L": (-40, 0, 0)})
    c.anim("ultimate", [(1, g), (12, crouch, {"hips": (0, 0, -0.14)}), (20, launch, {"hips": (0, 0, 0.06)}), (30, launch), (44, g)])
    return c


# ======================================================================= TEMPEST
def tempest():
    c = Char("tempest")
    c.humanoid_rig()
    IRON = (0.15, 0.16, 0.19); DEEP = (0.07, 0.075, 0.09); TRIM = (0.42, 0.45, 0.5)
    _torso_base(c)
    c.box("chest", (0.52, 0.32, 0.30), (0, -0.01, 1.39), (0, 0, 0), IRON, taper=(1.15, 1.0, 0.85, 0.92, -0.01))
    c.box("chest", (0.40, 0.06, 0.18), (0, -0.17, 1.42), (8, 0, 0), DEEP, bevel=0.02)
    # cyan circuit markings
    c.box("chest", (0.3, 0.02, 0.022), (0, -0.205, 1.47), (8, 0, 0), GLOW_CYAN, mat="glow", bevel=0.004, subd=1)
    c.mirror(c.box, "chest", (0.022, 0.02, 0.14), loc=(0.11, -0.2, 1.4), rot=(8, 0, 0), color=GLOW_CYAN, mat="glow", bevel=0.004, subd=1)
    c.gem("chest", 0.045, 0.09, (0, -0.205, 1.385), (90, 0, 0), GLOW_CYAN, seg=4)
    for i, z in enumerate((1.25, 1.18, 1.11)):
        c.box("spine", (0.38 - i * 0.02, 0.27, 0.065), (0, -0.012, z), (0, 0, 0), TRIM if i % 2 else IRON, bevel=0.012, subd=1)
    c.box("hips", (0.42, 0.28, 0.085), (0, 0, 1.03), (0, 0, 0), TRIM, bevel=0.015)
    c.mirror(c.box, "hips", (0.14, 0.06, 0.2), loc=(0.17, -0.06, 0.92), rot=(-4, 10, -18), color=IRON, taper=(1, 1, 0.8, 1))
    c.box("hips", (0.18, 0.05, 0.2), (0, -0.15, 0.92), (-6, 0, 0), IRON, taper=(1, 1, 0.7, 1))
    # massive stepped pauldrons with crystal spikes
    for sd, x in (("L", 1), ("R", -1)):
        c.box("shoulder." + sd, (0.27, 0.3, 0.14), (0.29 * x, 0, 1.55), (0, -18 * x, 0), IRON, bevel=0.035, taper=(0.75, 0.85, 1, 1))
        c.box("shoulder." + sd, (0.24, 0.29, 0.06), (0.33 * x, 0, 1.47), (0, -32 * x, 0), TRIM, bevel=0.02)
        c.gem("shoulder." + sd, 0.035, 0.16, (0.30 * x, 0.04, 1.63), (0, -20 * x, 0), GLOW_CYAN, seg=5)
        c.gem("shoulder." + sd, 0.025, 0.11, (0.36 * x, -0.04, 1.6), (10, -35 * x, 0), GLOW_CYAN, seg=5)
    _arms(c, IRON, TRIM, big=1.18)
    _legs(c, IRON, TRIM, heavy=1.15)
    for sd, x in (("L", 1), ("R", -1)):
        c.box("shin." + sd, (0.02, 0.02, 0.24), (0.11 * x, -0.125, 0.31), (-3, 0, 0), GLOW_CYAN, mat="glow", bevel=0.004, subd=1)
    # great helm with crystal horns
    c.box("head", (0.26, 0.29, 0.27), (0, -0.01, 1.72), (0, 0, 0), IRON, bevel=0.035, taper=(0.85, 0.92, 1.0, 1.0))
    c.box("head", (0.21, 0.02, 0.025), (0, -0.152, 1.72), (0, 0, 0), GLOW_CYAN, mat="glow", bevel=0.005, subd=1)
    c.box("head", (0.22, 0.09, 0.12), (0, -0.13, 1.64), (-6, 0, 0), DEEP, bevel=0.02, taper=(1, 1, 0.8, 0.9))
    c.mirror(c.gem, "head", 0.04, 0.3, loc=(0.13, 0.02, 1.86), rot=(-30, 0, -35), color=GLOW_CYAN, seg=5)
    c.cyl("neck", 0.1, 0.09, 0.06, (0, 0, 1.565), color=TRIM, seg=24)
    # crystal maul in right hand: long haft, block head, crystal faces
    hx, hy = -0.28, -0.03
    c.cyl("hand.R", 0.026, 0.026, 1.05, (hx, hy, 0.62), (0, 0, 0), (0.25, 0.2, 0.17), mat="suit", seg=14)
    for z in (1.0, 0.86, 0.72):
        c.cyl("hand.R", 0.032, 0.032, 0.03, (hx, hy, z), (0, 0, 0), TRIM, seg=14)
    c.box("hand.R", (0.22, 0.17, 0.17), (hx, hy, 0.1), (0, 0, 0), IRON, bevel=0.03, taper=(1.0, 1.0, 0.85, 0.85))
    c.cyl("hand.R", 0.1, 0.1, 0.26, (hx, hy, 0.1), (0, 90, 0), TRIM, seg=6, subd=0, smooth=False, scale=(1, 1, 1))
    for sx in (1, -1):
        c.gem("hand.R", 0.07, 0.16, (hx + sx * 0.15, hy, 0.1), (0, 90 * sx, 0), GLOW_CYAN, seg=6)
    c.gem("hand.R", 0.03, 0.12, (hx, hy, 0.22), (0, 0, 0), GLOW_CYAN, seg=5)
    base_set(c, {"heavy": 1.0, "arms_out": 16, "elbow": -20})
    g = merge(guard(16, -20), {"upperarm.R": (-10, 0, 0), "forearm.R": (-35, 0, 0)})
    # PRIMARY: overhead lightning call — raise maul, strike (release ~ frame 16)
    raise_ = merge(g, {"upperarm.R": (-165, 10, 0), "forearm.R": (-10, 0, 0), "chest": (-14, 0, -10), "head": (-18, 0, 0),
                       "upperarm.L": (-20, -40, 0)})
    point = merge(g, {"upperarm.R": (-95, 5, 0), "forearm.R": (0, 0, 0), "chest": (6, 0, 8), "thigh.L": (-20, 0, 0),
                      "shin.L": (20, 0, 0), "thigh.R": (12, 0, 0)})
    c.anim("attack", [(1, g), (10, raise_), (16, point, {"hips": (0, 0, -0.05)}), (22, point), (34, g)])
    # ULTIMATE: Skyfall Storm — two-handed raise, hold (call the storm), slam (release ~ frame 46)
    both = merge(g, {"upperarm.R": (-170, 20, 0), "upperarm.L": (-165, -30, 0), "forearm.R": (-5, 0, 0), "forearm.L": (-20, 0, 0),
                     "chest": (-16, 0, 0), "head": (-22, 0, 0), "spine": (-6, 0, 0)})
    slam = merge(g, {"upperarm.R": (-40, 0, 0), "upperarm.L": (-50, 10, 0), "forearm.L": (-30, 0, 0), "spine": (30, 0, 0),
                     "chest": (12, 0, 0), "thigh.L": (-50, 0, 0), "shin.L": (60, 0, 0), "thigh.R": (-20, 0, 0), "shin.R": (60, 0, 0)})
    c.anim("ultimate", [(1, g), (14, both, {"hips": (0, 0, 0.05)}), (40, merge(both, {"chest": (-4, 0, 0)}), {"hips": (0, 0, 0.08)}),
                        (46, slam, {"hips": (0, 0, -0.25)}), (60, slam, {"hips": (0, 0, -0.24)}), (76, g)])
    return c


# ======================================================================= NEXUS
def nexus():
    c = Char("nexus")
    c.humanoid_rig()
    WHITE = (0.86, 0.87, 0.9); BLACK = (0.03, 0.035, 0.04); EM = (0.05, 0.42, 0.22)
    # smooth synthetic body: capsule torso, sculpted chest panels
    c.limb("spine", (0, 0, 0.98), (0, 0, 1.34), 0.14, 0.17, BLACK, mat="metal", seg=28)
    c.ball("chest", 0.2, (0, -0.005, 1.41), (1.12, 0.78, 0.82), color=WHITE, subd=1, seg=32)
    c.mirror(c.ball, "chest", 0.09, loc=(0.085, -0.1, 1.43), scale=(1.1, 0.5, 0.8), color=WHITE, subd=1)
    c.box("chest", (0.035, 0.03, 0.2), (0, -0.155, 1.4), (6, 0, 0), EM, bevel=0.01, subd=1)
    c.mirror(c.box, "chest", (0.12, 0.02, 0.018), loc=(0.1, -0.15, 1.33), rot=(6, 0, -20), color=GLOW_GREEN, mat="glow", bevel=0.004, subd=1)
    c.ball("spine", 0.15, (0, -0.01, 1.18), (1.0, 0.75, 0.8), color=WHITE, subd=1)
    for z in (1.12, 1.2, 1.28):
        c.ring("spine", 0.125 if z != 1.2 else 0.135, 0.01, (0, -0.005, z), (0, 0, 0), EM, scale=(1.1, 0.8, 1))
    c.ball("hips", 0.15, (0, 0.0, 0.98), (1.1, 0.8, 0.7), color=BLACK, subd=1)
    c.box("hips", (0.3, 0.2, 0.05), (0, 0, 1.04), (0, 0, 0), EM, bevel=0.02)
    c.cyl("neck", 0.055, 0.05, 0.14, (0, 0, 1.56), color=BLACK, seg=20)
    for sd, x in (("L", 1), ("R", -1)):
        c.ball("shoulder." + sd, 0.095, (0.23 * x, 0, 1.48), (1.0, 1.0, 0.9), color=WHITE, subd=1)
        c.ring("shoulder." + sd, 0.08, 0.008, (0.23 * x, 0, 1.48), (0, 90, 0), GLOW_GREEN, mat="glow")
        c.limb("upperarm." + sd, (0.22 * x, 0, 1.46), (0.25 * x, 0, 1.18), 0.07, 0.058, WHITE, mat="metal")
        c.ball("forearm." + sd, 0.055, (0.25 * x, 0, 1.17), color=BLACK)
        c.limb("forearm." + sd, (0.25 * x, 0, 1.16), (0.27 * x, -0.02, 0.93), 0.06, 0.045, WHITE, mat="metal")
        c.box("forearm." + sd, (0.02, 0.02, 0.16), (0.27 * x, -0.07, 1.04), (4, 0, 0), GLOW_GREEN, mat="glow", bevel=0.004, subd=1)
        c.box("hand." + sd, (0.075, 0.09, 0.08), (0.275 * x, -0.025, 0.875), (0, 0, 0), BLACK, bevel=0.02)
        c.box("hand." + sd, (0.065, 0.08, 0.08), (0.278 * x, -0.03, 0.81), (8, 0, 0), BLACK, bevel=0.015, taper=(0.85, 0.8, 1, 1))
        c.limb("thigh." + sd, (0.1 * x, 0, 0.97), (0.11 * x, 0, 0.53), 0.1, 0.07, WHITE, mat="metal")
        c.ball("shin." + sd, 0.065, (0.11 * x, -0.02, 0.52), color=BLACK)
        c.limb("shin." + sd, (0.11 * x, 0, 0.51), (0.11 * x, 0.02, 0.11), 0.072, 0.05, WHITE, mat="metal")
        c.box("shin." + sd, (0.02, 0.02, 0.26), (0.11 * x, -0.06, 0.32), (-2, 0, 0), GLOW_GREEN, mat="glow", bevel=0.004, subd=1)
        c.box("foot." + sd, (0.1, 0.24, 0.08), (0.11 * x, -0.06, 0.045), (0, 0, 0), BLACK, bevel=0.03, taper=(0.8, 0.8, 1, 1))
    # head: smooth ovoid, black visor band, emerald brow crystal, two antenna fins
    c.ball("head", 0.13, (0, -0.005, 1.72), (0.9, 1.0, 1.15), color=WHITE, subd=1, seg=32)
    c.ball("head", 0.118, (0, -0.03, 1.71), (0.92, 0.95, 0.55), color=BLACK, subd=1)
    c.gem("head", 0.04, 0.09, (0, -0.135, 1.79), (100, 0, 0), GLOW_GREEN, seg=4, scale=(1, 1, 1))
    c.mirror(c.box, "head", (0.02, 0.12, 0.05), loc=(0.11, 0.04, 1.8), rot=(-25, 0, -15), color=EM, bevel=0.008, subd=1, taper=(0.5, 0.6, 1, 1))
    # floating halo behind the shoulders (signature silhouette)
    c.ring("chest", 0.26, 0.014, (0, 0.24, 1.6), (80, 0, 0), GLOW_GREEN, mat="glow", seg=56)
    c.ring("chest", 0.3, 0.01, (0, 0.25, 1.6), (80, 0, 0), WHITE, seg=56)
    c.box("chest", (0.06, 0.06, 0.14), (0, 0.17, 1.47), (10, 0, 0), WHITE, bevel=0.02)
    base_set(c, {"arms_out": 8, "elbow": -18, "agile": 0.3})
    g = guard(8, -18)
    # PRIMARY: two-finger point, crystal + palm beam (release ~ frame 10)
    aim = merge(g, {"upperarm.R": (-86, 0, 0), "forearm.R": (2, 0, 0), "hand.R": (-10, 0, 0), "head": (-6, 0, 8), "chest": (0, 0, 14),
                    "upperarm.L": (-30, -15, 0), "forearm.L": (-80, 0, 0)})
    c.anim("attack", [(1, g), (6, merge(g, {"upperarm.R": (-40, 0, 0), "forearm.R": (-50, 0, 0)})), (10, aim), (22, aim), (32, g)])
    # ULTIMATE: Prismatic Pulse — rise, both hands at brow, then thrust forward (release ~ frame 30)
    gather = merge(g, {"upperarm.L": (-120, -40, 0), "upperarm.R": (-120, 40, 0), "forearm.L": (-110, 0, 0), "forearm.R": (-110, 0, 0),
                       "chest": (-10, 0, 0), "head": (-12, 0, 0)})
    thrust = merge(g, {"upperarm.L": (-88, 12, 0), "upperarm.R": (-88, -12, 0), "forearm.L": (0, 0, 0), "forearm.R": (0, 0, 0),
                       "hand.L": (-50, 0, 0), "hand.R": (-50, 0, 0), "chest": (8, 0, 0), "thigh.L": (-22, 0, 0), "shin.L": (18, 0, 0),
                       "thigh.R": (14, 0, 0)})
    c.anim("ultimate", [(1, g), (20, gather, {"hips": (0, 0, 0.18)}), (30, thrust, {"hips": (0, 0.02, 0.1)}), (50, thrust, {"hips": (0, 0.04, 0.1)}),
                        (64, g)])
    return c


# ======================================================================= SILKSTRIKE
def silkstrike():
    c = Char("silkstrike")
    c.humanoid_rig()
    BLK = (0.04, 0.04, 0.05); CRIM = (0.55, 0.04, 0.09); GREY = (0.3, 0.3, 0.33); GLOW_R = (1.0, 0.18, 0.25)
    c.limb("spine", (0, 0, 0.98), (0, 0, 1.33), 0.13, 0.16, BLK, seg=24)
    c.box("chest", (0.38, 0.24, 0.26), (0, -0.005, 1.41), (0, 0, 0), BLK, mat="suit", bevel=0.05, taper=(1.08, 1.0, 0.82, 0.9))
    # crimson angular chest panels (asymmetric slash)
    c.box("chest", (0.3, 0.03, 0.05), (0.02, -0.125, 1.44), (8, 0, 24), CRIM, bevel=0.01, subd=1)
    c.box("chest", (0.22, 0.03, 0.04), (-0.03, -0.125, 1.36), (8, 0, 24), CRIM, bevel=0.01, subd=1)
    c.mirror(c.box, "chest", (0.08, 0.2, 0.06), loc=(0.19, 0, 1.52), rot=(0, -20, 0), color=CRIM, bevel=0.02)
    c.box("spine", (0.27, 0.2, 0.18), (0, -0.01, 1.2), (0, 0, 0), BLK, mat="suit", bevel=0.05)
    c.box("hips", (0.3, 0.21, 0.05), (0, 0, 1.03), (0, 0, 0), GREY, bevel=0.015)
    c.mirror(c.cyl, "hips", 0.03, 0.03, 0.08, loc=(0.16, -0.06, 0.99), rot=(0, 0, 0), color=CRIM, seg=12)
    c.cyl("neck", 0.055, 0.05, 0.12, (0, 0, 1.56), color=BLK, seg=20)
    for sd, x in (("L", 1), ("R", -1)):
        c.limb("upperarm." + sd, (0.2 * x, 0, 1.47), (0.25 * x, 0, 1.18), 0.068, 0.055, BLK)
        c.box("upperarm." + sd, (0.04, 0.12, 0.16), (0.265 * x, 0, 1.32), (0, 0, 0), CRIM, bevel=0.012, subd=1)
        c.limb("forearm." + sd, (0.25 * x, 0, 1.17), (0.27 * x, -0.02, 0.93), 0.058, 0.045, BLK)
        # web launcher: canister + rings + nozzle
        c.cyl("forearm." + sd, 0.06, 0.06, 0.16, (0.272 * x, -0.03, 1.0), (4, 0, 0), GREY, seg=20)
        for z in (1.06, 0.95):
            c.cyl("forearm." + sd, 0.068, 0.068, 0.02, (0.272 * x, -0.03, z), (4, 0, 0), SILVER, seg=20)
        c.cyl("forearm." + sd, 0.035, 0.035, 0.03, (0.272 * x, -0.03, 1.0), (4, 0, 0), GLOW_R, mat="glow", seg=12, scale=(1.85, 1.85, 5.6))
        c.cyl("forearm." + sd, 0.018, 0.012, 0.08, (0.272 * x, -0.1, 0.93), (70, 0, 0), SILVER, seg=10)
        c.box("hand." + sd, (0.07, 0.085, 0.075), (0.275 * x, -0.025, 0.875), (0, 0, 0), BLK, mat="suit", bevel=0.02)
        c.box("hand." + sd, (0.065, 0.08, 0.07), (0.278 * x, -0.03, 0.815), (8, 0, 0), CRIM, mat="suit", bevel=0.015)
        c.limb("thigh." + sd, (0.1 * x, 0, 0.97), (0.11 * x, 0, 0.53), 0.1, 0.07, BLK)
        c.box("thigh." + sd, (0.04, 0.03, 0.3), (0.11 * x, -0.085, 0.76), (4, 0, 0), CRIM, bevel=0.01, subd=1)
        c.ball("shin." + sd, 0.06, (0.11 * x, -0.035, 0.52), color=GREY)
        c.limb("shin." + sd, (0.11 * x, 0, 0.51), (0.11 * x, 0.02, 0.11), 0.07, 0.05, BLK)
        c.box("shin." + sd, (0.1, 0.1, 0.26), (0.11 * x, -0.02, 0.28), (-2, 0, 0), CRIM, bevel=0.02, taper=(1, 1, 0.8, 0.85))
        c.box("foot." + sd, (0.1, 0.24, 0.08), (0.11 * x, -0.06, 0.045), (0, 0, 0), BLK, bevel=0.03, taper=(0.8, 0.8, 1, 1))
    # helmet: smooth, single wraparound visor band, swept fins; short scarf tails
    c.ball("head", 0.125, (0, -0.005, 1.72), (0.95, 1.05, 1.12), color=BLK, subd=1, seg=32)
    c.ball("head", 0.11, (0, -0.045, 1.735), (1.12, 0.95, 0.32), color=GLOW_R, mat="glow", subd=1)
    c.mirror(c.box, "head", (0.02, 0.14, 0.06), loc=(0.11, 0.06, 1.78), rot=(-30, 0, -20), color=CRIM, bevel=0.008, subd=1, taper=(0.4, 0.6, 1, 1))
    c.box("neck", (0.2, 0.2, 0.07), (0, 0.0, 1.565), (0, 0, 0), CRIM, mat="suit", bevel=0.03)
    c.box("neck", (0.07, 0.03, 0.34), (0.04, 0.14, 1.42), (24, 0, 8), CRIM, mat="suit", bevel=0.01, taper=(0.5, 1, 1, 1))
    c.box("neck", (0.06, 0.03, 0.28), (-0.04, 0.13, 1.44), (20, 0, -6), CRIM, mat="suit", bevel=0.01, taper=(0.5, 1, 1, 1))
    # spool tanks on back
    c.mirror(c.cyl, "chest", 0.045, 0.045, 0.22, loc=(0.07, 0.15, 1.38), rot=(0, 0, 0), color=GREY, seg=16)
    base_set(c, {"agile": 1.0, "arms_out": 18, "elbow": -45})
    crouch = merge(guard(18, -45), {"thigh.L": (-30, -8, 0), "thigh.R": (-10, 8, 0), "shin.L": (45, 0, 0), "shin.R": (40, 0, 0),
                                    "spine": (18, 0, 0), "head": (-14, 0, 0)})
    # PRIMARY: snap web shot with right launcher (release ~ frame 7)
    shot = merge(crouch, {"upperarm.R": (-90, 0, 0), "forearm.R": (5, 0, 0), "hand.R": (40, 0, 0), "chest": (0, 0, 16)})
    c.anim("attack", [(1, crouch, {"hips": (0, 0, -0.1)}), (5, merge(crouch, {"upperarm.R": (-60, 0, 0), "forearm.R": (-60, 0, 0)}), {"hips": (0, 0, -0.1)}),
                      (7, shot, {"hips": (0, 0, -0.1)}), (13, shot, {"hips": (0, 0, -0.1)}), (20, crouch, {"hips": (0, 0, -0.1)})])
    # ULTIMATE: Web Dominion — leap, spread arms, fire both launchers (release ~ frame 16)
    leap = merge(guard(18, -45), {"thigh.L": (-70, 0, 0), "shin.L": (100, 0, 0), "thigh.R": (-40, 0, 0), "shin.R": (90, 0, 0),
                                  "upperarm.L": (-60, -60, 0), "upperarm.R": (-60, 60, 0), "forearm.L": (0, 0, 0), "forearm.R": (0, 0, 0),
                                  "spine": (25, 0, 0), "hand.L": (40, 0, 0), "hand.R": (40, 0, 0)})
    c.anim("ultimate", [(1, crouch, {"hips": (0, 0, -0.1)}), (8, merge(crouch, {"spine": (30, 0, 0)}), {"hips": (0, 0, -0.25)}),
                        (16, leap, {"hips": (0, 0, 1.1)}), (24, leap, {"hips": (0, 0, 1.0)}), (34, crouch, {"hips": (0, 0, -0.15)}),
                        (44, crouch, {"hips": (0, 0, -0.1)})])
    return c


# ======================================================================= SKYBLADE
def skyblade():
    c = Char("skyblade")
    c.humanoid_rig()
    c.bone("wing.L", (0.08, 0.16, 1.46), (0.4, 0.24, 1.56), "chest")
    c.bone("wing.R", (-0.08, 0.16, 1.46), (-0.4, 0.24, 1.56), "chest")
    NAVY = (0.06, 0.1, 0.24); SIL = SILVER; AMB = (1.0, 0.65, 0.2)
    _torso_base(c)
    c.box("chest", (0.42, 0.26, 0.26), (0, -0.01, 1.41), (0, 0, 0), NAVY, taper=(1.12, 1.0, 0.8, 0.9, -0.01))
    c.box("chest", (0.12, 0.05, 0.2), (0, -0.14, 1.42), (8, 0, 0), SIL, bevel=0.02, taper=(0.5, 1, 1, 1))
    c.mirror(c.box, "chest", (0.12, 0.04, 0.03), loc=(0.11, -0.14, 1.47), rot=(8, 0, -25), color=GLOW_CYAN, mat="glow", bevel=0.006, subd=1)
    for i, z in enumerate((1.25, 1.18, 1.11)):
        c.box("spine", (0.32 - i * 0.02, 0.24, 0.06), (0, -0.01, z), (0, 0, 0), SIL if i % 2 else NAVY, bevel=0.012, subd=1)
    c.box("hips", (0.34, 0.24, 0.07), (0, 0, 1.03), (0, 0, 0), SIL, bevel=0.015)
    for sd, x in (("L", 1), ("R", -1)):
        c.box("shoulder." + sd, (0.18, 0.22, 0.09), (0.25 * x, 0, 1.52), (0, -24 * x, 0), NAVY, bevel=0.03, taper=(0.7, 0.8, 1, 1))
        c.box("shoulder." + sd, (0.16, 0.2, 0.04), (0.28 * x, 0, 1.47), (0, -36 * x, 0), SIL, bevel=0.015)
    _arms(c, NAVY, SIL)
    # wrist blaster on right forearm
    c.box("forearm.R", (0.07, 0.2, 0.07), (-0.27, -0.09, 0.98), (-80, 0, 0), SIL, bevel=0.015)
    c.cyl("forearm.R", 0.02, 0.02, 0.03, (-0.27, -0.2, 0.96), (90, 0, 0), GLOW_CYAN, mat="glow", seg=12)
    _legs(c, NAVY, SIL)
    for sd, x in (("L", 1), ("R", -1)):
        c.cyl("foot." + sd, 0.05, 0.035, 0.06, (0.11 * x, 0.06, 0.02), (0, 0, 0), (0.2, 0.2, 0.22), seg=16)
        c.cyl("foot." + sd, 0.032, 0.032, 0.012, (0.11 * x, 0.06, -0.012), (0, 0, 0), GLOW_CYAN, mat="glow", seg=16)
    # flight helmet: rounded, amber goggles, swept back fin
    c.ball("head", 0.14, (0, 0.0, 1.72), (0.95, 1.1, 1.05), color=NAVY, subd=1, seg=32)
    c.mirror(c.cyl, "head", 0.045, 0.045, 0.04, loc=(0.05, -0.135, 1.73), rot=(90, 0, 0), color=SIL, seg=20)
    c.mirror(c.cyl, "head", 0.036, 0.036, 0.02, loc=(0.05, -0.158, 1.73), rot=(90, 0, 0), color=AMB, mat="glow", seg=20)
    c.box("head", (0.14, 0.06, 0.07), (0, -0.12, 1.645), (-10, 0, 0), SIL, bevel=0.02, taper=(1, 1, 0.75, 0.9))
    c.box("head", (0.03, 0.22, 0.08), (0, 0.08, 1.83), (-25, 0, 0), SIL, bevel=0.01, taper=(0.4, 0.5, 1, 1))
    # backpack wing mount + jets
    c.box("chest", (0.26, 0.1, 0.24), (0, 0.16, 1.42), (0, 0, 0), SIL, bevel=0.025)
    c.mirror(c.cyl, "chest", 0.04, 0.05, 0.14, loc=(0.07, 0.2, 1.27), rot=(0, 0, 0), color=(0.2, 0.2, 0.22), seg=16)
    c.mirror(c.cyl, "chest", 0.035, 0.035, 0.01, loc=(0.07, 0.2, 1.195), rot=(0, 0, 0), color=GLOW_CYAN, mat="glow", seg=16)
    # mechanical wings: 5 blade feathers each, with glowing edges
    import math
    for sd, x in (("L", 1), ("R", -1)):
        b = "wing." + sd
        c.box(b, (0.42, 0.05, 0.07), (0.28 * x, 0.2, 1.53), (0, -12 * x, 0), SIL, bevel=0.015)
        for i in range(5):
            ln = 0.75 - i * 0.1
            ang = (8 - i * 16)
            cx = (0.24 + i * 0.07) * x
            cz = 1.5 - 0.02 * i
            rad = math.radians(ang)
            px = cx + math.cos(rad) * ln * 0.5 * x
            pz = cz - math.sin(rad) * ln * 0.5 + 0.02
            c.box(b, (ln, 0.025, 0.09 - i * 0.008), (px, 0.24 + i * 0.012, pz), (0, ang * x, 0), NAVY if i % 2 else SIL, bevel=0.012,
                  taper=(1, 1, 1, 1))
            c.box(b, (ln * 0.9, 0.028, 0.012), (px, 0.24 + i * 0.012, pz - 0.035), (0, ang * x, 0), GLOW_CYAN, mat="glow", bevel=0.003, subd=1)
    base_set(c, {"hover": True, "arms_out": 14, "elbow": -30})
    g = merge(guard(14, -30), {"thigh.L": (-14, 0, 0), "thigh.R": (-2, 0, 0), "shin.L": (28, 0, 0), "shin.R": (40, 0, 0)})
    # PRIMARY: wrist blaster burst (release ~ frame 8)
    aim = merge(g, {"upperarm.R": (-80, 0, 0), "forearm.R": (0, 0, 0), "chest": (6, 0, 12), "wing.L": (0, -15, 0), "wing.R": (0, 15, 0)})
    c.anim("attack", [(1, g), (6, merge(g, {"upperarm.R": (-50, 0, 0)})), (8, aim), (12, merge(aim, {"upperarm.R": (6, 0, 0)})), (14, aim), (24, g)])
    # ULTIMATE: Skyfall Barrage — climb, wings back, dive, pull up (releases ~ frames 30-40)
    climb = merge(g, {"wing.L": (0, -45, 0), "wing.R": (0, 45, 0), "spine": (-20, 0, 0), "upperarm.L": (-150, 0, 0), "upperarm.R": (-150, 0, 0)})
    dive = merge(g, {"wing.L": (0, 10, 40), "wing.R": (0, -10, -40), "spine": (55, 0, 0), "chest": (15, 0, 0), "head": (-40, 0, 0),
                     "upperarm.L": (-80, 0, 0), "upperarm.R": (-80, 0, 0), "forearm.L": (0, 0, 0), "forearm.R": (0, 0, 0),
                     "thigh.L": (20, 0, 0), "thigh.R": (25, 0, 0), "shin.L": (10, 0, 0), "shin.R": (10, 0, 0)})
    c.anim("ultimate", [(1, g), (16, climb, {"hips": (0, 0, 2.6)}), (24, climb, {"hips": (0, 0, 3.0)}),
                        (32, dive, {"hips": (0, -1.2, 1.0)}), (42, dive, {"hips": (0, -1.6, 0.6)}), (56, g, {"hips": (0, 0, 0.2)}), (66, g)])
    return c


HEROES = {"aether": aether, "aegis": aegis, "tempest": tempest, "nexus": nexus, "silkstrike": silkstrike, "skyblade": skyblade}
