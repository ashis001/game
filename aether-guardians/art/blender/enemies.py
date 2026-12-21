"""Enemy factions: Null Legion (robots), Void Dominion (aliens), Crimson Marauders (raiders)."""
import math
from charlib import Char
from anims import merge, guard

# ---------------------------------------------------------------- shared enemy animation

def enemy_set(c, style=None, attack="shoot", flyer=False):
    st = style or {}
    heavy = st.get("heavy", 0.0)
    hunch = st.get("hunch", 0.0)
    fast = st.get("fast", 0.0)
    g = merge(guard(st.get("arms_out", 10), st.get("elbow", -30)), {"spine": (hunch, 0, 0), "head": (-hunch * 0.7, 0, 0)})
    if flyer and not st.get("stand"):
        g = merge(g, {"thigh.L": (-30, 0, 0), "thigh.R": (-30, 0, 0), "shin.L": (40, 0, 0), "shin.R": (40, 0, 0)})
    c.anim("idle", [(1, g), (21, merge(g, {"chest": (-3, 0, 0)}), {"hips": (0, 0, -0.015 if not flyer else -0.08)}), (41, g)], loop=True)
    if flyer:
        lean = merge(g, {"spine": (14, 0, 0)})
        c.anim("move", [(1, lean), (11, merge(lean, {"chest": (0, 0, 6)}), {"hips": (0, 0, 0.06)}), (21, lean)], loop=True)
    else:
        stride = 34 - heavy * 12 + fast * 10
        arm = 24 - heavy * 10
        def step(s):
            return merge(g, {"thigh.L": (-stride * s, 0, 0), "thigh.R": (stride * s, 0, 0),
                             "shin.L": (max(0, 34 * s) + 6, 0, 0), "shin.R": (max(0, -34 * s) + 6, 0, 0),
                             "upperarm.L": (arm * s, 0, 0), "upperarm.R": (-arm * s, 0, 0),
                             "spine": (6 + fast * 10, 0, -5 * s), "chest": (0, 0, 8 * s)})
        n = 20 if fast < 0.5 else 14
        if heavy > 0.5:
            n = 26
        h = n // 4
        c.anim("move", [(1, step(1), {"hips": (0, 0, -0.025)}), (1 + h, step(0), {"hips": (0, 0, 0.03)}),
                        (1 + 2 * h, step(-1), {"hips": (0, 0, -0.025)}), (1 + 3 * h, step(0), {"hips": (0, 0, 0.03)}),
                        (1 + 4 * h, step(1), {"hips": (0, 0, -0.025)})], loop=True)
    if attack == "shoot":
        aim = merge(g, {"upperarm.R": (-85, 0, 0), "forearm.R": (5, 0, 0), "upperarm.L": (-60, 0, 30), "forearm.L": (-40, 0, 0), "chest": (0, 0, 10)})
        c.anim("attack", [(1, g), (8, aim), (11, merge(aim, {"upperarm.R": (8, 0, 0), "chest": (-4, 0, 0)})), (14, aim), (24, g)])
    elif attack == "claw":
        up = merge(g, {"upperarm.R": (-140, 20, 0), "forearm.R": (-40, 0, 0), "upperarm.L": (-120, -20, 0), "forearm.L": (-40, 0, 0), "spine": (-6, 0, 0)})
        down = merge(g, {"upperarm.R": (-40, -10, 0), "forearm.R": (0, 0, 0), "upperarm.L": (-30, 10, 0), "forearm.L": (0, 0, 0), "spine": (30, 0, 0)})
        c.anim("attack", [(1, g), (8, up), (12, down, {"hips": (0, -0.08, -0.05)}), (22, g)])
    elif attack == "throw":
        back = merge(g, {"upperarm.R": (-150, 0, 0), "forearm.R": (-60, 0, 0), "chest": (-10, 0, -20)})
        fwd = merge(g, {"upperarm.R": (-70, 0, 0), "forearm.R": (0, 0, 0), "chest": (10, 0, 15), "spine": (10, 0, 0)})
        c.anim("attack", [(1, g), (10, back), (15, fwd), (26, g)])
    elif attack == "slam":
        up = merge(g, {"upperarm.R": (-160, 0, 0), "upperarm.L": (-160, 0, 0), "forearm.R": (-30, 0, 0), "forearm.L": (-30, 0, 0)})
        down = merge(g, {"upperarm.R": (-50, 0, 0), "upperarm.L": (-50, 0, 0), "spine": (30, 0, 0), "thigh.L": (-30, 0, 0), "shin.L": (40, 0, 0)})
        c.anim("attack", [(1, g), (12, up), (17, down, {"hips": (0, 0, -0.12)}), (30, g)])
    hit = merge(g, {"spine": (-16, 0, 6), "head": (-15, 0, 0), "upperarm.L": (-15, -15, 0), "upperarm.R": (-15, 15, 0)})
    c.anim("hit", [(1, g), (4, hit, {"hips": (0, 0.05, 0)}), (12, g)])
    if flyer:
        c.anim("death", [(1, g), (8, merge(g, {"spine": (-30, 0, 40)}), {"hips": (0, 0, 0.2)}), (24, merge(g, {"spine": (60, 0, 90)}), {"hips": (0, 0, -1.5)})])
    else:
        fall = {"spine": (-25, 0, 0), "chest": (-10, 0, 0), "head": (-20, 0, 0), "thigh.L": (-60, 0, 0), "thigh.R": (-40, 0, 0),
                "shin.L": (60, 0, 0), "shin.R": (40, 0, 0), "upperarm.L": (-60, -40, 0), "upperarm.R": (-60, 40, 0)}
        flat = {"spine": (-80, 0, 0), "head": (-20, 0, 10), "thigh.L": (-15, 0, 0), "thigh.R": (-5, 0, 0), "upperarm.L": (-150, -30, 0),
                "upperarm.R": (-130, 40, 0), "shin.L": (20, 0, 0)}
        c.anim("death", [(1, g), (6, fall, {"hips": (0, 0.1, -0.2)}), (16, flat, {"hips": (0, 0.35, -0.75)}), (30, flat, {"hips": (0, 0.36, -0.78)})])


def _thing_anims(c, body="body", extra=None, attack_rot=(-12, 0, 0)):
    """For non-humanoid rigs with a single 'body' root (+ optional bones)."""
    ex = extra or {}
    c.anim("idle", [(1, dict(ex.get("idle0", {})), {body: (0, 0, 0)}), (16, dict(ex.get("idle1", {})), {body: (0, 0, 0.06)}),
                    (31, dict(ex.get("idle0", {})), {body: (0, 0, 0)})], loop=True)
    c.anim("move", [(1, merge({body: (10, 0, 0)}, ex.get("move0", {}))), (11, merge({body: (12, 0, 3)}, ex.get("move1", {})), {body: (0, 0, 0.05)}),
                    (21, merge({body: (10, 0, 0)}, ex.get("move0", {})))], loop=True)
    c.anim("attack", [(1, {}), (8, merge({body: (-6, 0, 0)}, ex.get("atk0", {}))), (12, merge({body: attack_rot}, ex.get("atk1", {}))), (22, {})])
    c.anim("hit", [(1, {}), (4, {body: (-14, 6, 0)}, {body: (0, 0.06, 0)}), (12, {})])
    c.anim("death", [(1, {}), (8, merge({body: (-20, 30, 20)}, ex.get("die", {})), {body: (0, 0, 0.3)}),
                     (26, merge({body: (60, 80, 40)}, ex.get("die", {})), {body: (0, 0, ex.get("die_drop", -1.2))})])

# ================================================================== NULL LEGION
N_WHITE = (0.66, 0.68, 0.72); N_GRAPH = (0.12, 0.13, 0.15); N_RED = (1.0, 0.16, 0.1); N_STEEL = (0.38, 0.4, 0.44)

def _robot(name, h=1.0, wide=1.0, bulk=1.0, weapon="rifle", crest=False, cannons=False, target=10000):
    c = Char(name)
    c.target_tris = target
    c.humanoid_rig(h, wide)
    z = h; w = wide; b = bulk
    c.cyl("spine", 0.09 * b, 0.11 * b, 0.3 * z, (0, 0, 1.17 * z), color=N_GRAPH, seg=12, subd=0)
    for i in range(3):
        c.cyl("spine", 0.12 * b, 0.12 * b, 0.025 * z, (0, 0, (1.08 + i * 0.08) * z), color=N_STEEL, seg=12, subd=0)
    c.box("chest", (0.4 * w * b, 0.26 * b, 0.26 * z), (0, -0.01, 1.40 * z), (0, 0, 0), N_WHITE, bevel=0.02, subd=1, taper=(1.15, 1.0, 0.8, 0.9))
    c.box("chest", (0.18 * w, 0.03, 0.08 * z), (0, -0.14 * b, 1.42 * z), (6, 0, 0), N_GRAPH, bevel=0.01, subd=1)
    c.box("chest", (0.12 * w, 0.02, 0.02), (0, -0.16 * b, 1.42 * z), (6, 0, 0), N_RED, mat="glow", bevel=0.004, subd=0)
    c.box("hips", (0.3 * w * b, 0.2 * b, 0.12 * z), (0, 0, 0.98 * z), (0, 0, 0), N_GRAPH, bevel=0.02, subd=1)
    # head: angular sensor head with single visor strip
    c.box("head", (0.18 * b, 0.2 * b, 0.15 * z), (0, -0.01, 1.68 * z), (0, 0, 0), N_WHITE, bevel=0.025, subd=1, taper=(0.8, 0.9, 1, 1))
    c.box("head", (0.15 * b, 0.02, 0.03 * z), (0, -0.11 * b, 1.69 * z), (0, 0, 0), N_RED, mat="glow", bevel=0.005, subd=0)
    c.cyl("neck", 0.04, 0.04, 0.1 * z, (0, 0, 1.56 * z), color=N_GRAPH, seg=10, subd=0)
    if crest:
        c.box("head", (0.02, 0.22, 0.14 * z), (0, 0.03, 1.8 * z), (-15, 0, 0), N_RED, mat="glow", bevel=0.005, subd=0, taper=(0.3, 0.6, 1, 1))
        c.mirror(c.box, "chest", (0.03, 0.2, 0.35 * z), loc=(0.14 * w, 0.18, 1.3 * z), rot=(18, 0, -8), color=N_GRAPH, bevel=0.01, subd=0, taper=(0.4, 0.5, 1, 1))
    for sd, x in (("L", 1), ("R", -1)):
        sx = x * w
        c.box("shoulder." + sd, (0.15 * b, 0.17 * b, 0.1 * z), (0.24 * sx, 0, 1.5 * z), (0, -20 * x, 0), N_WHITE, bevel=0.02, subd=1)
        c.limb("upperarm." + sd, (0.21 * sx, 0, 1.46 * z), (0.25 * sx, 0, 1.18 * z), 0.045 * b, 0.04 * b, N_GRAPH, mat="metal", seg=10, subd=0)
        c.ball("forearm." + sd, 0.05 * b, (0.25 * sx, 0, 1.17 * z), color=N_STEEL, seg=12, rings=8, subd=0)
        c.box("forearm." + sd, (0.09 * b, 0.1 * b, 0.22 * z), (0.262 * sx, -0.012, 1.04 * z), (4, 0, 0), N_WHITE, bevel=0.015, subd=1)
        c.box("hand." + sd, (0.06 * b, 0.07 * b, 0.1 * z), (0.275 * sx, -0.02, 0.86 * z), (0, 0, 0), N_GRAPH, bevel=0.012, subd=1)
        c.limb("thigh." + sd, (0.10 * sx, 0, 0.96 * z), (0.11 * sx, 0, 0.54 * z), 0.06 * b, 0.05 * b, N_GRAPH, mat="metal", seg=10, subd=0)
        c.box("thigh." + sd, (0.12 * b, 0.12 * b, 0.26 * z), (0.11 * sx, -0.02, 0.76 * z), (0, 0, 0), N_WHITE, bevel=0.015, subd=1)
        c.ball("shin." + sd, 0.06 * b, (0.11 * sx, -0.02, 0.52 * z), color=N_STEEL, seg=12, rings=8, subd=0)
        c.box("shin." + sd, (0.11 * b, 0.12 * b, 0.36 * z), (0.11 * sx, 0.0, 0.3 * z), (0, 0, 0), N_WHITE, bevel=0.015, subd=1, taper=(1, 1, 0.8, 0.85))
        c.box("foot." + sd, (0.12 * b, 0.22 * b, 0.07 * z), (0.11 * sx, -0.04, 0.04 * z), (0, 0, 0), N_GRAPH, bevel=0.012, subd=1)
        c.box("shin." + sd, (0.02, 0.02, 0.2 * z), (0.11 * sx, -0.065 * b, 0.32 * z), (0, 0, 0), N_RED, mat="glow", bevel=0.003, subd=0)
    if weapon == "rifle":
        c.box("forearm.R", (0.06, 0.34, 0.08), (-0.27 * w, -0.14, 0.95 * z), (-80, 0, 0), N_GRAPH, bevel=0.01, subd=1)
        c.cyl("forearm.R", 0.02, 0.02, 0.02, (-0.27 * w, -0.31, 0.92 * z), (90, 0, 0), N_RED, mat="glow", seg=10, subd=0)
    elif weapon == "blade":
        c.box("forearm.R", (0.015, 0.06, 0.38 * z), (-0.28 * w, -0.03, 0.75 * z), (0, 0, 0), N_RED, mat="glow", bevel=0.004, subd=0, taper=(0.2, 0.3, 1, 1))
    if cannons:
        for x in (1, -1):
            c.cyl("chest", 0.07 * b, 0.07 * b, 0.4, (0.24 * x * w, 0.02, 1.68 * z), (90, 0, 0), N_GRAPH, seg=14, subd=0)
            c.cyl("chest", 0.05 * b, 0.05 * b, 0.02, (0.24 * x * w, -0.21, 1.68 * z), (90, 0, 0), N_RED, mat="glow", seg=14, subd=0)
            c.box("chest", (0.12 * b, 0.2, 0.12), (0.24 * x * w, 0.08, 1.6 * z), (0, 0, 0), N_WHITE, bevel=0.015, subd=1)
    return c

def null_scout():
    c = _robot("null_scout", h=0.82, bulk=0.85, weapon="blade")
    enemy_set(c, {"fast": 1.0, "hunch": 10}, attack="claw")
    return c

def null_infantry():
    c = _robot("null_infantry", h=1.0, weapon="rifle")
    enemy_set(c, {}, attack="shoot")
    return c

def null_mech():
    c = _robot("null_mech", h=1.2, wide=1.35, bulk=1.5, weapon="rifle", cannons=True)
    enemy_set(c, {"heavy": 1.0, "arms_out": 18}, attack="shoot")
    return c

def null_commander():
    c = _robot("null_commander", h=1.12, wide=1.1, bulk=1.15, weapon="rifle", crest=True)
    enemy_set(c, {}, attack="shoot")
    return c

def overlord_prime():
    c = _robot("overlord_prime", h=1.0, wide=1.5, bulk=1.8, weapon="rifle", crest=True, cannons=True, target=26000)
    c.ball("chest", 0.11, (0, -0.24, 1.38), (1, 0.6, 1), color=N_RED, mat="glow", seg=20, rings=12, subd=0)
    c.ring("chest", 0.13, 0.025, (0, -0.24, 1.38), (90, 0, 0), N_STEEL, seg=24, sseg=8)
    c.mirror(c.box, "head", (0.04, 0.18, 0.18), loc=(0.17, 0.0, 1.78), rot=(-20, 0, -25), color=N_WHITE, bevel=0.01, subd=1, taper=(0.3, 0.6, 1, 1))
    enemy_set(c, {"heavy": 1.0, "arms_out": 22}, attack="slam")
    return c

def null_drone():
    c = Char("null_drone")
    c.target_tris = 8000
    c.bone("body", (0, 0, 1.6), (0, 0, 1.8))
    c.bone("rotor", (0, 0, 1.8), (0, 0, 1.9), "body")
    c.ball("body", 0.24, (0, 0, 1.6), (1.0, 1.1, 0.7), color=N_WHITE, seg=20, rings=12, subd=1)
    c.ball("body", 0.2, (0, -0.05, 1.56), (1.0, 1.0, 0.6), color=N_GRAPH, seg=16, rings=10, subd=0)
    c.ball("body", 0.07, (0, -0.24, 1.58), color=N_RED, mat="glow", seg=14, rings=8, subd=0)
    for i in range(4):
        a = math.radians(45 + 90 * i)
        x, y = math.cos(a) * 0.38, math.sin(a) * 0.38
        c.box("body", (0.36, 0.05, 0.04), (x * 0.55, y * 0.55, 1.66), (0, 0, math.degrees(a)), N_GRAPH, bevel=0.01, subd=0)
        c.ring("rotor", 0.12, 0.015, (x, y, 1.7), (0, 0, 0), N_STEEL, seg=20, sseg=6)
        c.box("rotor", (0.22, 0.03, 0.006), (x, y, 1.7), (0, 0, 30 * i), N_RED, mat="glow", bevel=0, subd=0)
    c.cyl("body", 0.025, 0.025, 0.22, (0, -0.06, 1.42), (20, 0, 0), N_GRAPH, seg=8, subd=0)
    _thing_anims(c, "body", {"idle0": {"rotor": (0, 0, 0)}, "idle1": {"rotor": (0, 0, 0)}}, attack_rot=(-20, 0, 0))
    return c

# ================================================================== VOID DOMINION
V_CHITIN = (0.24, 0.07, 0.32); V_DARK = (0.06, 0.03, 0.08); V_FLESH = (0.42, 0.36, 0.5); V_GLOW = (0.85, 0.3, 1.0)

def _alien(name, h=1.0, wide=1.0, bulk=1.0, claws=False, shell=False, crown=False, staff=False, target=10000):
    c = Char(name)
    c.target_tris = target
    c.humanoid_rig(h, wide)
    z = h; w = wide; b = bulk
    c.limb("spine", (0, 0, 0.98 * z), (0, 0, 1.36 * z), 0.12 * b, 0.15 * b, V_FLESH, mat="suit", seg=12)
    c.ball("chest", 0.2 * b, (0, -0.01, 1.42 * z), (1.15 * w, 0.85, 0.85), color=V_CHITIN, seg=16, rings=10)
    for i in range(3):
        c.box("spine", (0.24 * b, 0.05, 0.04), (0, -0.12 * b, (1.1 + i * 0.08) * z), (8, 0, 0), V_CHITIN, bevel=0.015, subd=1, taper=(0.8, 1, 1, 1))
    c.mirror(c.box, "chest", (0.03, 0.02, 0.12), loc=(0.09 * w, -0.17 * b, 1.42 * z), rot=(8, 0, -15), color=V_GLOW, mat="glow", bevel=0.004, subd=0)
    c.ball("hips", 0.14 * b, (0, 0, 0.98 * z), (1.1 * w, 0.8, 0.7), color=V_DARK, seg=14, rings=8)
    # elongated, backward-swept skull with glowing eye slits
    c.ball("head", 0.11 * b, (0, 0.02, 1.7 * z), (0.85, 1.6, 0.95), rot=(20, 0, 0), color=V_CHITIN, seg=18, rings=10)
    c.ball("head", 0.08 * b, (0, -0.07, 1.66 * z), (0.9, 0.8, 0.9), color=V_FLESH, mat="suit", seg=14, rings=8)
    c.mirror(c.box, "head", (0.045, 0.02, 0.015), loc=(0.035, -0.135 * b, 1.69 * z), rot=(0, 0, -20), color=V_GLOW, mat="glow", bevel=0.003, subd=0)
    c.cyl("neck", 0.045 * b, 0.05 * b, 0.12 * z, (0, 0, 1.56 * z), color=V_FLESH, mat="suit", seg=10)
    if crown:
        for i in range(5):
            a = -50 + i * 25
            c.gem("head", 0.02, 0.18, (math.sin(math.radians(a)) * 0.09, 0.09, 1.78 * z), (-35, a * 0.4, 0), V_GLOW, seg=4)
    if shell:
        c.ball("chest", 0.26 * b, (0, 0.16, 1.4 * z), (1.0 * w, 0.6, 0.9), color=V_CHITIN, seg=18, rings=10)
        for i in range(4):
            c.gem("chest", 0.04, 0.2, (0, 0.3, (1.25 + i * 0.1) * z), (-70, 0, 0), V_GLOW, seg=4)
    for sd, x in (("L", 1), ("R", -1)):
        sx = x * w
        c.ball("shoulder." + sd, 0.09 * b, (0.22 * sx, 0, 1.5 * z), (1, 1, 0.8), color=V_CHITIN, seg=12, rings=8)
        c.gem("shoulder." + sd, 0.025, 0.14, (0.25 * sx, 0.02, 1.6 * z), (0, -25 * x, 0), V_CHITIN, mat="metal", seg=4)
        c.limb("upperarm." + sd, (0.21 * sx, 0, 1.46 * z), (0.25 * sx, 0, 1.18 * z), 0.05 * b, 0.04 * b, V_FLESH, seg=10)
        c.limb("forearm." + sd, (0.25 * sx, 0, 1.17 * z), (0.27 * sx, -0.02, 0.93 * z), 0.06 * b, 0.045 * b, V_CHITIN, mat="metal", seg=10)
        if claws:
            for k in range(3):
                c.gem("hand." + sd, 0.02, 0.32, (0.275 * sx + (k - 1) * 0.03, -0.03, 0.78 * z), (180, 0, 0), (0.85, 0.8, 0.75), mat="metal", seg=4)
        else:
            c.ball("hand." + sd, 0.05 * b, (0.275 * sx, -0.02, 0.86 * z), (0.8, 1, 1.3), color=V_FLESH, mat="suit", seg=10, rings=6)
        c.limb("thigh." + sd, (0.10 * sx, 0, 0.96 * z), (0.11 * sx, 0, 0.54 * z), 0.07 * b, 0.05 * b, V_FLESH, seg=10)
        c.box("thigh." + sd, (0.1 * b, 0.08, 0.24 * z), (0.11 * sx, -0.05, 0.76 * z), (0, 0, 0), V_CHITIN, bevel=0.02, subd=1)
        c.ball("shin." + sd, 0.055 * b, (0.11 * sx, -0.01, 0.53 * z), color=V_DARK, seg=10, rings=6)
        c.ball("foot." + sd, 0.04 * b, (0.11 * sx, 0.03, 0.09 * z), color=V_DARK, seg=8, rings=6)
        c.ball("forearm." + sd, 0.05 * b, (0.25 * sx, 0, 1.17 * z), color=V_DARK, seg=10, rings=6)
        # digitigrade-looking shin plate
        c.limb("shin." + sd, (0.11 * sx, 0, 0.53 * z), (0.11 * sx, 0.04, 0.1 * z), 0.055 * b, 0.04 * b, V_CHITIN, mat="metal", seg=10)
        c.gem("shin." + sd, 0.03, 0.14, (0.11 * sx, 0.07, 0.5 * z), (-110, 0, 0), V_CHITIN, mat="metal", seg=4)
        c.box("foot." + sd, (0.1 * b, 0.22, 0.06), (0.11 * sx, -0.04, 0.05 * z), (0, 0, 0), V_DARK, bevel=0.02, subd=1, taper=(0.5, 0.7, 1, 1))
    if not claws and not staff:
        # bio-cannon on right forearm
        c.ball("forearm.R", 0.075 * b, (-0.28 * w, -0.06, 1.0 * z), (1, 1.4, 1), color=V_CHITIN, seg=14, rings=8)
        c.ball("forearm.R", 0.04, (-0.28 * w, -0.16, 0.99 * z), color=V_GLOW, mat="glow", seg=10, rings=6)
    if staff:
        c.cyl("hand.R", 0.02, 0.02, 1.6, (-0.28 * w, -0.03, 0.85 * z), (0, 0, 0), V_DARK, seg=8)
        c.gem("hand.R", 0.07, 0.26, (-0.28 * w, -0.03, 1.72 * z), (0, 0, 0), V_GLOW, seg=5)
        c.ring("hand.R", 0.09, 0.012, (-0.28 * w, -0.03, 1.66 * z), (90, 0, 0), V_CHITIN, seg=16, sseg=6)
    return c

def void_soldier():
    c = _alien("void_soldier")
    enemy_set(c, {"hunch": 8}, attack="shoot")
    return c

def void_berserker():
    c = _alien("void_berserker", h=1.05, wide=1.15, bulk=1.25, claws=True)
    enemy_set(c, {"hunch": 28, "fast": 0.7, "arms_out": 20}, attack="claw")
    return c

def void_heavy():
    c = _alien("void_heavy", h=1.15, wide=1.35, bulk=1.5, shell=True)
    enemy_set(c, {"heavy": 1.0, "hunch": 10, "arms_out": 18}, attack="shoot")
    return c

def void_elite():
    c = _alien("void_elite", h=1.18, wide=1.05, bulk=1.1, crown=True, staff=True)
    enemy_set(c, {"hunch": 2}, attack="slam")
    return c

def void_crawler():
    c = Char("void_crawler")
    c.target_tris = 9000
    c.bone("body", (0, 0.15, 0.4), (0, -0.25, 0.42))
    c.ball("body", 0.26, (0, 0.12, 0.42), (1.0, 1.5, 0.6), color=V_CHITIN, seg=18, rings=10)
    c.ball("body", 0.16, (0, -0.25, 0.4), (1.0, 1.0, 0.8), color=V_DARK, seg=14, rings=8)
    for x in (1, -1):
        c.ball("body", 0.03, (0.06 * x, -0.38, 0.44), color=V_GLOW, mat="glow", seg=8, rings=6)
        c.gem("body", 0.03, 0.18, (0.08 * x, -0.42, 0.32), (110, 0, 15 * x), (0.85, 0.8, 0.75), mat="metal", seg=4)
    for i in range(4):
        c.gem("body", 0.04, 0.16, (0, 0.3 - i * 0.14, 0.62), (0, 0, 0), V_GLOW, seg=4)
    for sd, x in (("L", 1), ("R", -1)):
        for k, y in enumerate((-0.15, 0.08, 0.3)):
            n = "leg%d.%s" % (k, sd)
            c.bone(n, (0.2 * x, y, 0.42), (0.45 * x, y, 0.5), "body")
            c.bone(n + "b", (0.45 * x, y, 0.5), (0.6 * x, y, 0.0), n)
            c.limb(n, (0.18 * x, y, 0.42), (0.45 * x, y, 0.52), 0.035, 0.03, V_CHITIN, mat="metal", seg=8)
            c.limb(n + "b", (0.45 * x, y, 0.52), (0.6 * x, y, 0.0), 0.03, 0.01, V_DARK, mat="metal", seg=8)
    legs = {}
    legs2 = {}
    for sd, x in (("L", 1), ("R", -1)):
        for k in range(3):
            s = 1 if (k % 2 == 0) == (sd == "L") else -1
            legs["leg%d.%s" % (k, sd)] = (0, 0, 22 * s)
            legs2["leg%d.%s" % (k, sd)] = (0, 0, -22 * s)
    c.anim("idle", [(1, {}), (16, {"body": (3, 0, 0)}), (31, {})], loop=True)
    c.anim("move", [(1, legs, {"body": (0, 0, 0)}), (6, {}, {"body": (0, 0, 0.04)}), (11, legs2), (16, {}, {"body": (0, 0, 0.04)}), (21, legs)], loop=True)
    c.anim("attack", [(1, {}), (6, {"body": (-25, 0, 0)}, {"body": (0, 0.1, 0.1)}), (10, {"body": (20, 0, 0)}, {"body": (0, -0.25, 0)}), (20, {})])
    c.anim("hit", [(1, {}), (4, {"body": (-12, 0, 8)}), (12, {})])
    dead = {"body": (0, 170, 0)}
    for k in range(3):
        for sd in ("L", "R"):
            dead["leg%d.%s" % (k, sd)] = (0, 0, 0)
    c.anim("death", [(1, {}), (8, {"body": (0, 90, 0)}, {"body": (0, 0, 0.2)}), (18, dead, {"body": (0, 0, -0.1)}), (30, dead, {"body": (0, 0, -0.12)})])
    return c

def devourer():
    """Boss: a hulking maw-beast that crawls out of a portal."""
    c = Char("devourer")
    c.target_tris = 26000
    c.bone("body", (0, 0.4, 1.3), (0, -0.3, 1.4))
    c.bone("head", (0, -0.3, 1.4), (0, -0.9, 1.4), "body")
    c.bone("jaw", (0, -0.35, 1.2), (0, -0.95, 1.0), "head")
    c.ball("body", 0.75, (0, 0.35, 1.35), (1.0, 1.25, 0.8), color=V_CHITIN, seg=28, rings=16)
    c.ball("body", 0.62, (0, 0.3, 1.1), (1.05, 1.2, 0.7), color=V_FLESH, mat="suit", seg=24, rings=12)
    for i in range(6):
        c.gem("body", 0.09, 0.55, (0, 0.85 - i * 0.24, 1.85 - abs(i - 2.5) * 0.06), (-20, 0, 0), V_GLOW, seg=5)
    for x in (1, -1):
        for i in range(3):
            c.gem("body", 0.07, 0.45, (0.55 * x, 0.6 - i * 0.35, 1.6), (0, 40 * x, 0), V_CHITIN, mat="metal", seg=5)
    c.ball("head", 0.45, (0, -0.65, 1.45), (1.0, 1.0, 0.75), color=V_CHITIN, seg=24, rings=14)
    c.ball("head", 0.38, (0, -0.85, 1.3), (1.0, 0.7, 0.45), color=(0.35, 0.04, 0.15), mat="suit", seg=20, rings=10)
    for i in range(7):
        a = math.radians(-60 + i * 20)
        c.gem("head", 0.035, 0.18, (math.sin(a) * 0.3, -0.85 - math.cos(a) * 0.12, 1.36), (180, 0, 0), (0.9, 0.88, 0.8), mat="metal", seg=4)
    for x in (1, -1):
        for k in range(3):
            c.ball("head", 0.05, (0.18 * x + 0.05 * k * x, -0.95 + k * 0.08, 1.62), color=V_GLOW, mat="glow", seg=10, rings=6)
    c.ball("jaw", 0.36, (0, -0.8, 1.12), (1.0, 0.8, 0.35), color=V_CHITIN, seg=20, rings=10)
    for i in range(7):
        a = math.radians(-60 + i * 20)
        c.gem("jaw", 0.035, 0.18, (math.sin(a) * 0.28, -0.85 - math.cos(a) * 0.12, 1.2), (0, 0, 0), (0.9, 0.88, 0.8), mat="metal", seg=4)
    # four limbs (2 bones each) + two tentacles
    for sd, x in (("L", 1), ("R", -1)):
        for k, y in enumerate((-0.2, 0.75)):
            n = "limb%d.%s" % (k, sd)
            c.bone(n, (0.55 * x, y, 1.2), (0.95 * x, y - 0.1, 0.8), "body")
            c.bone(n + "b", (0.95 * x, y - 0.1, 0.8), (1.0 * x, y - 0.25, 0.0), n)
            c.limb(n, (0.5 * x, y, 1.25), (0.95 * x, y - 0.1, 0.8), 0.2, 0.15, V_CHITIN, mat="metal", seg=14)
            c.limb(n + "b", (0.95 * x, y - 0.1, 0.8), (1.0 * x, y - 0.25, 0.02), 0.14, 0.05, V_DARK, mat="metal", seg=14)
        t = "tent." + sd
        c.bone(t, (0.3 * x, 0.9, 1.7), (0.6 * x, 1.3, 2.3), "body")
        c.limb(t, (0.3 * x, 0.9, 1.7), (0.65 * x, 1.35, 2.4), 0.12, 0.03, V_FLESH, mat="suit", seg=12)
        c.ball(t, 0.06, (0.65 * x, 1.35, 2.42), color=V_GLOW, mat="glow", seg=10, rings=6)
    walk_a = {"limb0.L": (-20, 0, 0), "limb1.R": (-20, 0, 0), "limb0.R": (20, 0, 0), "limb1.L": (20, 0, 0), "tent.L": (10, 0, 0), "tent.R": (-10, 0, 0)}
    walk_b = {"limb0.L": (20, 0, 0), "limb1.R": (20, 0, 0), "limb0.R": (-20, 0, 0), "limb1.L": (-20, 0, 0), "tent.L": (-10, 0, 0), "tent.R": (10, 0, 0)}
    c.anim("idle", [(1, {"tent.L": (10, 0, 0), "tent.R": (-10, 0, 0)}), (25, {"jaw": (12, 0, 0), "tent.L": (-15, 0, 10), "tent.R": (15, 0, -10)}, {"body": (0, 0, 0.06)}),
                    (49, {"tent.L": (10, 0, 0), "tent.R": (-10, 0, 0)})], loop=True)
    c.anim("move", [(1, walk_a), (13, walk_b, {"body": (0, 0, 0.08)}), (25, walk_a)], loop=True)
    roar = {"head": (-30, 0, 0), "jaw": (40, 0, 0), "tent.L": (-40, 0, 20), "tent.R": (-40, 0, -20)}
    c.anim("attack", [(1, {}), (12, {"head": (-25, 0, 0), "jaw": (30, 0, 0), "body": (-8, 0, 0)}), (18, {"head": (25, 0, 0), "jaw": (10, 0, 0), "body": (10, 0, 0)}, {"body": (0, -0.4, -0.2)}), (32, {})])
    c.anim("roar", [(1, {}), (15, roar, {"body": (0, 0, 0.2)}), (45, merge(roar, {"head": (5, 0, 0)}), {"body": (0, 0, 0.25)}), (60, {})])
    c.anim("hit", [(1, {}), (4, {"head": (-10, 0, 6)}), (12, {})])
    c.anim("death", [(1, {}), (15, roar, {"body": (0, 0, 0.3)}), (40, {"body": (0, 0, 30), "head": (40, 0, 0), "jaw": (30, 0, 0)}, {"body": (0, 0, -0.9)})])
    return c

# ================================================================== CRIMSON MARAUDERS
M_RUST = (0.52, 0.12, 0.06); M_SCRAP = (0.34, 0.31, 0.27); M_LEATH = (0.22, 0.13, 0.07); M_GLOW = (1.0, 0.5, 0.12); M_CLOTH = (0.16, 0.14, 0.13)

def _raider(name, h=1.0, wide=1.0, bulk=1.0, gun="rifle", pack=None, target=10000):
    c = Char(name)
    c.target_tris = target
    c.humanoid_rig(h, wide)
    z = h; w = wide; b = bulk
    c.limb("spine", (0, 0, 0.98 * z), (0, 0, 1.34 * z), 0.13 * b, 0.16 * b, M_CLOTH, mat="suit", seg=12)
    c.box("chest", (0.38 * w * b, 0.25 * b, 0.25 * z), (0, -0.01, 1.4 * z), (0, 0, 0), M_LEATH, mat="suit", bevel=0.03, subd=1)
    c.box("chest", (0.3 * w * b, 0.05, 0.16 * z), (0.02, -0.13 * b, 1.42 * z), (6, 0, 8), M_RUST, bevel=0.015, subd=1)
    c.box("chest", (0.06, 0.28 * b, 0.04), (0.0, -0.0, 1.38 * z), (0, 0, 35), M_SCRAP, bevel=0.01, subd=0, taper=(1, 1, 1, 1))
    c.box("hips", (0.32 * w * b, 0.22 * b, 0.07), (0, 0, 1.03 * z), (0, 0, 0), M_SCRAP, bevel=0.015, subd=1)
    c.box("hips", (0.3 * w * b, 0.2, 0.25 * z), (0, 0.0, 0.88 * z), (0, 0, 0), M_CLOTH, mat="suit", bevel=0.02, subd=1, taper=(1, 1, 1.15, 1.1))
    # masked head: hood, goggles, respirator
    c.ball("head", 0.12 * b, (0, 0.0, 1.7 * z), (0.95, 1.05, 1.05), color=M_CLOTH, mat="suit", seg=16, rings=10)
    c.box("head", (0.14 * b, 0.08, 0.08), (0, -0.1 * b, 1.64 * z), (-10, 0, 0), M_SCRAP, bevel=0.02, subd=1)
    c.mirror(c.cyl, "head", 0.022, 0.022, 0.04, loc=(0.045, -0.15 * b, 1.63 * z), rot=(90, 0, 0), color=M_RUST, seg=10, subd=0)
    c.mirror(c.cyl, "head", 0.035, 0.035, 0.03, loc=(0.045, -0.115 * b, 1.73 * z), rot=(90, 0, 0), color=M_GLOW, mat="glow", seg=12, subd=0)
    c.box("head", (0.2 * b, 0.03, 0.025), (0, -0.09, 1.735 * z), (0, 0, 0), M_SCRAP, bevel=0.005, subd=0)
    c.cyl("neck", 0.05, 0.05, 0.1 * z, (0, 0, 1.56 * z), color=M_CLOTH, mat="suit", seg=10)
    for sd, x in (("L", 1), ("R", -1)):
        sx = x * w
        if x == 1:
            c.box("shoulder." + sd, (0.17 * b, 0.19 * b, 0.1), (0.25 * sx, 0, 1.51 * z), (0, -22, 0), M_RUST, bevel=0.02, subd=1)
            c.gem("shoulder." + sd, 0.02, 0.1, (0.28 * sx, 0, 1.58 * z), (0, -20, 0), M_SCRAP, mat="metal", seg=4)
        else:
            c.box("shoulder." + sd, (0.13 * b, 0.15 * b, 0.07), (0.24 * sx, 0, 1.5 * z), (0, 20, 0), M_LEATH, mat="suit", bevel=0.02, subd=1)
        c.limb("upperarm." + sd, (0.21 * sx, 0, 1.46 * z), (0.25 * sx, 0, 1.18 * z), 0.055 * b, 0.048 * b, M_CLOTH, seg=10)
        c.limb("forearm." + sd, (0.25 * sx, 0, 1.17 * z), (0.27 * sx, -0.02, 0.93 * z), 0.05 * b, 0.042 * b, M_LEATH, seg=10)
        c.cyl("forearm." + sd, 0.058 * b, 0.058 * b, 0.1, (0.265 * sx, -0.015, 1.0 * z), (4, 0, 0), M_SCRAP, seg=10, subd=0)
        c.box("hand." + sd, (0.065 * b, 0.08 * b, 0.1), (0.275 * sx, -0.02, 0.86 * z), (0, 0, 0), M_LEATH, mat="suit", bevel=0.02, subd=1)
        c.limb("thigh." + sd, (0.10 * sx, 0, 0.96 * z), (0.11 * sx, 0, 0.54 * z), 0.075 * b, 0.06 * b, M_CLOTH, seg=10)
        c.ball("shin." + sd, 0.06 * b, (0.11 * sx, -0.04, 0.52 * z), color=M_SCRAP, seg=10, rings=6)
        c.limb("shin." + sd, (0.11 * sx, 0, 0.52 * z), (0.11 * sx, 0.02, 0.12 * z), 0.06 * b, 0.05 * b, M_LEATH, seg=10)
        c.box("shin." + sd, (0.1 * b, 0.06, 0.2 * z), (0.11 * sx, -0.05, 0.3 * z), (0, 0, 0), M_RUST, bevel=0.015, subd=1)
        c.box("foot." + sd, (0.12 * b, 0.24 * b, 0.09), (0.11 * sx, -0.05, 0.045 * z), (0, 0, 0), M_LEATH, mat="suit", bevel=0.025, subd=1)
    if gun == "rifle":
        c.box("hand.R", (0.05, 0.45, 0.07), (-0.28 * w, -0.18, 0.88 * z), (0, 0, 0), M_SCRAP, bevel=0.01, subd=0)
        c.cyl("hand.R", 0.018, 0.018, 0.2, (-0.28 * w, -0.45, 0.9 * z), (90, 0, 0), (0.12, 0.12, 0.12), seg=8, subd=0)
        c.box("hand.R", (0.04, 0.06, 0.12), (-0.28 * w, -0.1, 0.8 * z), (10, 0, 0), M_LEATH, bevel=0.01, subd=0)
    elif gun == "launcher":
        c.cyl("hand.R", 0.06, 0.06, 0.5, (-0.28 * w, -0.15, 0.9 * z), (90, 0, 0), M_RUST, seg=12, subd=0)
        c.cyl("hand.R", 0.045, 0.045, 0.02, (-0.28 * w, -0.41, 0.9 * z), (90, 0, 0), M_GLOW, mat="glow", seg=12, subd=0)
    elif gun == "minigun":
        for i in range(6):
            a = math.radians(i * 60)
            c.cyl("hand.R", 0.016, 0.016, 0.6, (-0.28 * w + math.cos(a) * 0.04, -0.25, 0.9 * z + math.sin(a) * 0.04), (90, 0, 0), (0.15, 0.15, 0.15), seg=6, subd=0)
        c.cyl("hand.R", 0.09, 0.09, 0.2, (-0.28 * w, -0.05, 0.9 * z), (90, 0, 0), M_RUST, seg=12, subd=0)
        c.box("chest", (0.3, 0.2, 0.3), (0, 0.18, 1.36 * z), (0, 0, 0), M_SCRAP, bevel=0.02, subd=1)
    if pack == "grenades":
        c.box("chest", (0.26, 0.12, 0.3), (0, 0.17, 1.36 * z), (0, 0, 0), M_LEATH, mat="suit", bevel=0.03, subd=1)
        for i in range(3):
            c.ball("chest", 0.05, (-0.08 + i * 0.08, 0.24, 1.5 * z), color=M_RUST, seg=10, rings=6, subd=0)
            c.ball("chest", 0.02, (-0.08 + i * 0.08, 0.24, 1.56 * z), color=M_GLOW, mat="glow", seg=8, rings=4, subd=0)
    if pack == "barrel":
        c.cyl("chest", 0.14, 0.14, 0.34, (0, 0.2, 1.38 * z), (0, 0, 0), M_RUST, seg=14, subd=0)
        for zz in (1.27, 1.49):
            c.cyl("chest", 0.15, 0.15, 0.025, (0, 0.2, zz * z), (0, 0, 0), M_SCRAP, seg=14, subd=0)
        c.cyl("chest", 0.05, 0.05, 0.02, (0, 0.2, 1.56 * z), (0, 0, 0), M_GLOW, mat="glow", seg=10, subd=0)
        c.box("chest", (0.03, 0.02, 0.25), (0.0, 0.06, 1.48 * z), (30, 0, 0), M_GLOW, mat="glow", bevel=0, subd=0)
    if bulk > 1.3:
        c.box("chest", (0.5 * w, 0.32, 0.12), (0, -0.0, 1.55 * z), (0, 0, 0), M_SCRAP, bevel=0.03, subd=1)
        c.mirror(c.box, "thigh.L", (0.06, 0.18, 0.28), loc=(0.2 * w, -0.02, 0.78 * z), rot=(0, 0, 0), color=M_RUST, bevel=0.015, subd=1)
    return c

def marauder_infantry():
    c = _raider("marauder_infantry")
    enemy_set(c, {"fast": 0.6, "hunch": 6}, attack="shoot")
    return c

def marauder_grenadier():
    c = _raider("marauder_grenadier", bulk=1.05, gun="launcher", pack="grenades")
    enemy_set(c, {"hunch": 4}, attack="throw")
    return c

def heavy_raider():
    c = _raider("heavy_raider", h=1.12, wide=1.3, bulk=1.45, gun="minigun")
    enemy_set(c, {"heavy": 1.0, "arms_out": 18}, attack="shoot")
    return c

def explosive_raider():
    c = _raider("explosive_raider", h=0.95, gun="none", pack="barrel")
    enemy_set(c, {"fast": 1.0, "hunch": 16}, attack="throw")
    return c

def glider_raider():
    c = _raider("glider_raider", h=0.92, gun="rifle", target=11000)
    c.bone("board", (0, 0.2, 0.55), (0, -0.4, 0.55), "hips")
    c.box("board", (0.42, 1.3, 0.06), (0, -0.05, 0.02), (0, 0, 0), M_RUST, bevel=0.03, subd=1, taper=(1, 1, 1, 1))
    c.box("board", (0.36, 0.4, 0.1), (0, 0.4, 0.07), (0, 0, 0), M_SCRAP, bevel=0.02, subd=1)
    for x in (1, -1):
        c.cyl("board", 0.06, 0.08, 0.1, (0.17 * x, 0.55, -0.02), (0, 0, 0), M_SCRAP, seg=12, subd=0)
        c.cyl("board", 0.05, 0.05, 0.01, (0.17 * x, 0.55, -0.075), (0, 0, 0), M_GLOW, mat="glow", seg=12, subd=0)
        c.box("board", (0.5, 0.18, 0.03), (0.35 * x, 0.25, 0.02), (0, 0, -15 * x), M_LEATH, mat="suit", bevel=0.01, subd=0, taper=(0.4, 1, 1, 1))
    enemy_set(c, {"hunch": 10, "stand": True, "arms_out": 25}, attack="shoot", flyer=True)
    return c

def crimson_warlord():
    """Boss: the Warlord in an armoured flying gunship."""
    c = Char("crimson_warlord")
    c.target_tris = 26000
    c.bone("hull", (0, 0.8, 1.6), (0, -0.8, 1.6))
    c.bone("rotor.L", (1.25, 0.2, 2.0), (1.25, 0.2, 2.3), "hull")
    c.bone("rotor.R", (-1.25, 0.2, 2.0), (-1.25, 0.2, 2.3), "hull")
    c.bone("turret", (0, -1.0, 1.25), (0, -1.4, 1.25), "hull")
    c.box("hull", (1.0, 2.4, 0.6), (0, 0.0, 1.6), (0, 0, 0), M_RUST, bevel=0.08, subd=1, taper=(0.8, 0.9, 1.0, 1.0))
    c.box("hull", (0.8, 1.4, 0.35), (0, 0.3, 2.0), (0, 0, 0), M_SCRAP, bevel=0.06, subd=1, taper=(0.8, 0.8, 1, 1))
    c.box("hull", (0.6, 0.8, 0.4), (0, -1.25, 1.55), (12, 0, 0), M_RUST, bevel=0.08, subd=1, taper=(0.6, 0.6, 1, 1))
    c.ball("hull", 0.32, (0, -0.6, 2.0), (1.0, 1.4, 0.6), color=(0.9, 0.5, 0.2), mat="glow", seg=20, rings=10, subd=0)
    # warlord in cockpit: bust with horned helmet
    c.box("hull", (0.36, 0.25, 0.3), (0, -0.55, 2.2), (0, 0, 0), M_LEATH, mat="suit", bevel=0.04, subd=1)
    c.ball("hull", 0.13, (0, -0.55, 2.45), (1, 1.05, 1.1), color=M_SCRAP, seg=16, rings=10)
    c.mirror(c.gem, "hull", 0.03, 0.3, loc=(0.12, -0.5, 2.6), rot=(0, -40, 0), color=(0.85, 0.8, 0.7), mat="metal", seg=4)
    c.mirror(c.cyl, "hull", 0.03, 0.03, 0.03, loc=(0.045, -0.67, 2.47), rot=(90, 0, 0), color=M_GLOW, mat="glow", seg=10, subd=0)
    for x in (1, -1):
        c.box("hull", (1.1, 0.6, 0.12), (0.75 * x, 0.2, 1.75), (0, -6 * x, 0), M_SCRAP, bevel=0.04, subd=1)
        c.cyl("hull", 0.28, 0.28, 0.3, (1.25 * x, 0.2, 1.85), (0, 0, 0), M_RUST, seg=20)
        c.cyl("hull", 0.22, 0.22, 0.02, (1.25 * x, 0.2, 1.7), (0, 0, 0), M_GLOW, mat="glow", seg=20, subd=0)
        r = "rotor." + ("L" if x == 1 else "R")
        c.box(r, (1.0, 0.08, 0.02), (1.25 * x, 0.2, 2.05), (0, 0, 20), (0.12, 0.12, 0.12), bevel=0.01, subd=0)
        c.box(r, (1.0, 0.08, 0.02), (1.25 * x, 0.2, 2.05), (0, 0, 110), (0.12, 0.12, 0.12), bevel=0.01, subd=0)
        c.cyl("hull", 0.08, 0.08, 0.9, (0.45 * x, -0.4, 1.3), (90, 0, 0), (0.15, 0.15, 0.15), seg=10, subd=0)
        c.cyl("hull", 0.06, 0.06, 0.02, (0.45 * x, -0.86, 1.3), (90, 0, 0), M_GLOW, mat="glow", seg=10, subd=0)
        for k in range(3):
            c.box("hull", (0.12, 0.3, 0.12), (0.62 * x, 0.3 + k * 0.32, 1.28), (0, 0, 0), M_RUST, bevel=0.02, subd=0)
    c.cyl("turret", 0.18, 0.18, 0.2, (0, -1.0, 1.25), (0, 0, 0), M_SCRAP, seg=16)
    c.cyl("turret", 0.05, 0.05, 0.6, (0, -1.35, 1.25), (90, 0, 0), (0.12, 0.12, 0.12), seg=10, subd=0)
    c.box("hull", (0.4, 0.5, 0.5), (0, 1.25, 1.9), (0, 0, 0), M_SCRAP, bevel=0.04, subd=1)
    c.box("hull", (0.04, 0.4, 0.4), (0, 1.35, 2.3), (0, 0, 0), M_RUST, bevel=0.02, subd=0)
    spin_a = {"rotor.L": (0, 0, 0), "rotor.R": (0, 0, 0)}
    spin_b = {"rotor.L": (0, 0, 90), "rotor.R": (0, 0, -90)}
    c.anim("idle", [(1, spin_a), (4, spin_b, {"hull": (0, 0, 0.05)}), (7, spin_a)], loop=True)
    c.anim("move", [(1, merge(spin_a, {"hull": (8, 0, 0)})), (4, merge(spin_b, {"hull": (9, 0, 3)}), {"hull": (0, 0, 0.05)}), (7, merge(spin_a, {"hull": (8, 0, 0)}))], loop=True)
    c.anim("attack", [(1, spin_a), (6, merge(spin_b, {"turret": (0, 0, 20), "hull": (-5, 0, 0)})), (12, merge(spin_a, {"turret": (0, 0, -20), "hull": (-3, 0, 0)})), (18, spin_a)])
    c.anim("hit", [(1, spin_a), (4, merge(spin_b, {"hull": (-6, 8, 0)})), (10, spin_a)])
    c.anim("death", [(1, spin_a), (15, {"hull": (20, 40, 60)}, {"hull": (0, 0, -0.5)}), (40, {"hull": (40, 70, 200)}, {"hull": (0, 0, -1.6)})])
    return c

ENEMIES = {
    "null_scout": null_scout, "null_infantry": null_infantry, "null_mech": null_mech, "null_drone": null_drone,
    "null_commander": null_commander, "overlord_prime": overlord_prime,
    "void_soldier": void_soldier, "void_berserker": void_berserker, "void_heavy": void_heavy, "void_crawler": void_crawler,
    "void_elite": void_elite, "devourer": devourer,
    "marauder_infantry": marauder_infantry, "marauder_grenadier": marauder_grenadier, "glider_raider": glider_raider,
    "heavy_raider": heavy_raider, "explosive_raider": explosive_raider, "crimson_warlord": crimson_warlord,
}
