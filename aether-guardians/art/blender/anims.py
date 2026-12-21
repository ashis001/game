"""Shared humanoid animation sets. Rotations are degrees about armature axes:
X: + swings a hanging limb BACK / tips an upright bone FORWARD.   Z: + turns toward character's left (+X).
Y: + swings a hanging limb toward -X (so: L arm outward = -Y, R arm outward = +Y)."""

def merge(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            if k in out:
                a = out[k]; out[k] = (a[0] + v[0], a[1] + v[1], a[2] + v[2])
            else:
                out[k] = v
    return out

def guard(arms_out=12, elbow=-25):
    """A ready stance: arms slightly out, elbows bent."""
    return {"upperarm.L": (0, -arms_out, 0), "upperarm.R": (0, arms_out, 0),
            "forearm.L": (elbow, 0, 0), "forearm.R": (elbow, 0, 0),
            "thigh.L": (-6, -3, 0), "thigh.R": (4, 3, 0), "shin.L": (10, 0, 0), "shin.R": (6, 0, 0),
            "foot.L": (-4, 0, 0), "foot.R": (-8, 0, 0)}

def base_set(c, style):
    """idle, move, hit, victory, defeat, deploy. style: dict of tweaks (heavy, agile, hover)."""
    heavy = style.get("heavy", 0.0)
    agile = style.get("agile", 0.0)
    hover = style.get("hover", False)
    g = guard(style.get("arms_out", 12), style.get("elbow", -25))
    if hover:
        g = merge(g, {"thigh.L": (-14, 0, 0), "thigh.R": (-2, 0, 0), "shin.L": (28, 0, 0), "shin.R": (40, 0, 0),
                      "foot.L": (20, 0, 0), "foot.R": (25, 0, 0), "wing.L": (0, 0, 0)})
    wings = "wing.L" in [b[0] for b in c.bones]
    breathe = merge(g, {"chest": (-2, 0, 0), "upperarm.L": (0, -3, 0), "upperarm.R": (0, 3, 0), "head": (2, 0, 0)})
    bob = 0.06 if hover else 0.012
    if wings:
        up = merge(g, {"wing.L": (0, -22, 6), "wing.R": (0, 22, -6)})
        dn = merge(breathe, {"wing.L": (0, 16, -4), "wing.R": (0, -16, 4)})
        c.anim("idle", [(1, up, {"hips": (0, 0, 0.04)}), (16, dn, {"hips": (0, 0, -bob)}), (31, up, {"hips": (0, 0, 0.04)})], loop=True)
    else:
        c.anim("idle", [
            (1, g, {"hips": (0, 0, 0)}),
            (31, breathe, {"hips": (0, 0, -bob)}),
            (61, g, {"hips": (0, 0, 0)}),
        ], loop=True)

    if hover:
        tilt = {"spine": (12, 0, 0), "chest": (6, 0, 0), "thigh.L": (-18, 0, 0), "thigh.R": (-8, 0, 0),
                "shin.L": (40, 0, 0), "shin.R": (55, 0, 0), "upperarm.L": (25, -18, 0), "upperarm.R": (25, 18, 0),
                "forearm.L": (-30, 0, 0), "forearm.R": (-30, 0, 0)}
        tilt = merge(tilt, {"wing.L": (0, -10, 14), "wing.R": (0, 10, -14)})
        c.anim("move", [(1, tilt, {"hips": (0, 0, 0)}), (13, merge(tilt, {"chest": (2, 0, 4), "wing.L": (0, 18, 0), "wing.R": (0, -18, 0)}), {"hips": (0, 0, 0.05)}),
                        (25, tilt, {"hips": (0, 0, 0)})], loop=True)
    else:
        stride = 32 - heavy * 8 + agile * 8
        arm = 26 - heavy * 10
        lean = 6 + agile * 8
        def step(s):
            return {"thigh.L": (-stride * s, 0, 0), "thigh.R": (stride * s, 0, 0),
                    "shin.L": (max(0, 30 * s) + 8, 0, 0), "shin.R": (max(0, -30 * s) + 8, 0, 0),
                    "foot.L": (-10 * s, 0, 0), "foot.R": (10 * s, 0, 0),
                    "upperarm.L": (arm * s, -10, 0), "upperarm.R": (-arm * s, 10, 0),
                    "forearm.L": (-35, 0, 0), "forearm.R": (-35, 0, 0),
                    "spine": (lean, 0, -6 * s), "chest": (2, 0, 10 * s), "head": (-lean * 0.6, 0, -4 * s)}
        mid = {"thigh.L": (0, 0, 0), "thigh.R": (0, 0, 0), "shin.L": (45, 0, 0), "shin.R": (10, 0, 0),
               "upperarm.L": (0, -10, 0), "upperarm.R": (0, 10, 0), "forearm.L": (-35, 0, 0), "forearm.R": (-35, 0, 0),
               "spine": (lean, 0, 0), "head": (-lean * 0.6, 0, 0)}
        mid2 = dict(mid); mid2["shin.L"] = (10, 0, 0); mid2["shin.R"] = (45, 0, 0)
        up = 0.035 + agile * 0.02
        c.anim("move", [(1, step(1), {"hips": (0, 0, -0.03)}), (7, mid, {"hips": (0, 0, up)}),
                        (13, step(-1), {"hips": (0, 0, -0.03)}), (19, mid2, {"hips": (0, 0, up)}),
                        (25, step(1), {"hips": (0, 0, -0.03)})], loop=True)

    hit = merge(g, {"spine": (-14, 0, 8), "chest": (-10, 0, 0), "head": (-16, 0, 0), "upperarm.L": (-20, -20, 0),
                    "upperarm.R": (-20, 20, 0), "forearm.L": (-50, 0, 0), "forearm.R": (-50, 0, 0)})
    c.anim("hit", [(1, g), (4, hit, {"hips": (0, 0.06, -0.02)}), (14, g)])

    fist = merge(g, {"upperarm.R": (-160, 25, 0), "forearm.R": (-15, 0, 0), "upperarm.L": (-10, -25, 0),
                     "chest": (-8, 0, 0), "head": (-12, 0, 0), "spine": (-4, 0, 0)})
    c.anim("victory", [(1, g), (10, merge(g, {"spine": (12, 0, 0), "shin.L": (30, 0, 0), "shin.R": (30, 0, 0),
                                               "thigh.L": (-25, 0, 0), "thigh.R": (-25, 0, 0)}), {"hips": (0, 0, -0.12)}),
                       (18, fist, {"hips": (0, 0, 0.05)}), (40, fist, {"hips": (0, 0, 0.0)}),
                       (55, merge(fist, {"upperarm.R": (10, 0, 0)}))])

    kneel = {"thigh.L": (-80, 0, 0), "shin.L": (85, 0, 0), "thigh.R": (10, 0, 0), "shin.R": (100, 0, 0), "foot.R": (-40, 0, 0),
             "spine": (25, 0, 0), "chest": (10, 0, 0), "head": (20, 0, 0), "upperarm.L": (-20, 0, 0), "upperarm.R": (15, 10, 0),
             "forearm.L": (-40, 0, 0)}
    c.anim("defeat", [(1, g), (12, kneel, {"hips": (0, 0, -0.42)}), (40, merge(kneel, {"head": (15, 0, 0)}), {"hips": (0, 0, -0.44)})])

    land = merge(g, {"thigh.L": (-50, 0, 0), "thigh.R": (-40, 0, 0), "shin.L": (90, 0, 0), "shin.R": (80, 0, 0), "foot.L": (-30, 0, 0),
                     "foot.R": (-30, 0, 0), "spine": (25, 0, 0), "upperarm.L": (-30, -35, 0), "upperarm.R": (30, 35, 0)})
    if hover:
        c.anim("deploy", [(1, merge(g, {"spine": (30, 0, 0), "wing.L": (0, -40, 0), "wing.R": (0, 40, 0)}), {"hips": (0, 0, 2.5)}),
                          (14, merge(g, {"wing.L": (0, 30, 0), "wing.R": (0, -30, 0)}), {"hips": (0, 0, -0.1)}), (26, g)])
        return
    c.anim("deploy", [(1, merge(g, {"thigh.L": (-30, 0, 0), "shin.L": (60, 0, 0)}), {"hips": (0, 0, 1.2)}),
                      (8, land, {"hips": (0, 0, -0.35)}), (16, land, {"hips": (0, 0, -0.33)}), (26, g)])
