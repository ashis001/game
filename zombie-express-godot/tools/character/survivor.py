"""The player: MakeHuman body and clothes, home-made vest, pack, scarf and pads, and the Quaternius survivor clips moved to the Mixamo rig.
blender -b -P survivor.py -- <mhpacks folder> <Survivor.fbx (clips)> <out folder> [texture size]"""
import bpy, bmesh, math, os, sys
import numpy as np
from mathutils import Matrix, Quaternion, Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import body, paint
PACKS, CLIPS, OUT = sys.argv[sys.argv.index('--') + 1:][:3]; SIZE = int((sys.argv[sys.argv.index('--') + 1:] + [2048])[3]); NAME = "Hero"
short = lambda n: n.split(':')[-1]; L, R = ("Left", "L"), ("Right", "R")
D = dict(macro=dict(gender=1, age=.5, muscle=.74, weight=.46, height=.58, proportions=.75), face={"cheek/l-cheek-bones-incr": .4, "cheek/r-cheek-bones-incr": .4}, skin="young_caucasian_male", rot=(1, 1, 1), jaw=0., seed=3,
    wear=[("toigo_fisherman_sweater", (1, 1, 1)), ("toigo_wool_pants", (1, 1, 1)), ("shoes03", (1, 1, 1))], hair=("short02", (1, 1, 1)))
# linear colours
COL = {"sweater": (.085, .095, .052), "pants": (.10, .078, .052), "shoes": (.040, .026, .016), "hair": (.030, .018, .010), "vest": (.052, .046, .030), "strap": (.028, .022, .016), "pouch": (.066, .055, .034), "pack": (.075, .066, .040), "roll": (.12, .045, .025), "scarf": (.30, .045, .018), "pad": (.022, .022, .022), "metal": (.35, .33, .30)}

# ---- clips
MAP = {'Hips': 'Hips', 'Spine': 'Abdomen', 'Spine1': 'Torso', 'Spine2': 'Chest', 'Neck': 'Neck', 'Head': 'Head'}
for a, b in (L, R): MAP.update({a + 'UpLeg': 'UpperLeg.' + b, a + 'Leg': 'LowerLeg.' + b, a + 'Foot': 'Foot.' + b, a + 'Shoulder': 'Shoulder.' + b, a + 'Arm': 'UpperArm.' + b, a + 'ForeArm': 'LowerArm.' + b})
HANDS = {'LeftHand': 'Wrist.L', 'RightHand': 'Wrist.R'}      # only their position is used, to aim the forearms
NEXT = {'Spine': 'Spine1', 'Spine1': 'Spine2', 'Neck': 'Head'}
for a, _ in (L, R): NEXT.update({a + 'Arm': a + 'ForeArm', a + 'ForeArm': a + 'Hand', a + 'UpLeg': a + 'Leg', a + 'Leg': a + 'Foot'})
KEEP = ("Idle_Gun", "Idle_Neutral", "Idle_Gun_Pointing", "Run", "Run_Back", "Run_Left", "Run_Right", "Walk", "Roll", "Death", "Interact", "Punch_Right", "Kick_Right", "HitRecieve", "Wave", "Sword_Slash")


def read_clips():
    body.reset(); bpy.ops.import_scene.fbx(filepath=CLIPS); ob = next(o for o in bpy.data.objects if o.type == 'ARMATURE'); ob.animation_data_create(); W = ob.matrix_world.copy()
    names = {k: v for k, v in MAP.items() if v in ob.data.bones}; print('Z missing source bones', [v for v in MAP.values() if v not in ob.data.bones], [b.name for b in ob.data.bones][:40])
    rest = {k: W @ ob.data.bones[v].matrix_local for k, v in names.items()}; res = {}
    for act in bpy.data.actions:
        n = act.name.split('|')[-1]
        if n not in KEEP or n in res: continue
        ob.animation_data.action = act
        if act.slots: ob.animation_data.action_slot = act.slots[0]
        f0, f1 = act.frame_range; fr = np.linspace(f0, f1, max(2, round(f1 - f0) + 1)); rows, hips = [], []
        for f in fr:
            bpy.context.scene.frame_set(int(f), subframe=f - int(f)); bpy.context.view_layer.update()
            rows.append({k: (W @ ob.pose.bones[v].matrix).to_quaternion().normalized() @ rest[k].to_quaternion().normalized().inverted() for k, v in names.items()}); hips.append((W @ ob.pose.bones['Hips'].matrix).translation - rest['Hips'].translation)
        res[n] = (rows, hips, (fr - f0) / bpy.context.scene.render.fps)
    heads = {k: m.translation.copy() for k, m in rest.items()}; heads.update({k: (W @ ob.data.bones[v].matrix_local).translation.copy() for k, v in HANDS.items()}); return heads, res


def animate(rig, src, clips):
    W = rig.matrix_world; rest = {b.name: W @ b.matrix_local for b in rig.data.bones}; full = {short(b.name): b.name for b in rig.data.bones}; pos = {k: rest[v].translation for k, v in full.items()}
    fix = {k: (pos[NEXT[k]] - pos[k]).rotation_difference(src[NEXT[k]] - src[k]) if k in NEXT and NEXT[k] in src else Quaternion() for k in MAP}
    legs = lambda h: (h["Hips"] - h["LeftFoot"]).z
    ratio = legs(pos) / legs(src); sc = bpy.context.scene; sc.render.fps = 30; rig.animation_data_create(); rep = {}
    for clip, (rows, hips, t) in clips.items():
        frames, low = [], []
        loop = clip.startswith(("Run", "Walk")); go = hips[-1] - hips[0]
        for i, row in enumerate(rows):
            pose, basis = {}, {}
            for b in rig.data.bones:
                k = short(b.name); Rm = rest[b.name]; follow = pose[b.parent.name] @ rest[b.parent.name].inverted() @ Rm if b.parent else Rm
                rot = row[k] @ fix[k] @ Rm.to_quaternion() if k in row else follow.to_quaternion(); h = hips[i].copy()
                if loop: f = t[i] / t[-1]; h.x -= go.x * f; h.y -= go.y * f
                loc = Rm.translation + h * ratio if k == "Hips" else follow.translation; pose[b.name] = Matrix.Translation(loc) @ rot.to_matrix().to_4x4(); basis[b.name] = follow.inverted() @ pose[b.name]
            frames.append(basis); low.append(min(pose[full[k]].translation.z - pos[k].z for k in ("LeftToeBase", "RightToeBase", "LeftFoot", "RightFoot")))
        lift = -min(low) if clip not in ("Death", "Roll") else 0; rep[clip] = (round(lift, 3), round(float(t[-1]), 2), [round(v, 2) for v in go])
        act = bpy.data.actions.new(clip); act.use_fake_user = True; rig.animation_data.action = act; hb = full["Hips"]; up = rest[hb].to_quaternion().inverted() @ Vector((0, 0, lift)); last = {}
        for i, basis in enumerate(frames):
            for n, m in basis.items():
                pb = rig.pose.bones[n]; pb.rotation_mode = 'QUATERNION'; r = m.to_quaternion()
                if n in last and last[n].dot(r) < 0: r = -r
                last[n] = r; pb.rotation_quaternion = r; pb.keyframe_insert("rotation_quaternion", frame=float(t[i]) * 30 + 1)
                if n == hb: pb.location = m.translation + up; pb.keyframe_insert("location", frame=float(t[i]) * 30 + 1)
    for pb in rig.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
    return rep


# ---- gear
def shell(src, keep, push, thick, name):
    """A layer of gear cut from the clothes underneath: it inherits their weights, so it bends with the body."""
    me = src.data.copy(); ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    for g in src.vertex_groups: ob.vertex_groups.new(name=g.name)
    gi = {g.index: short(g.name) for g in src.vertex_groups}; ok = {v.index: keep(v.co, {gi[g.group]: g.weight for g in v.groups if g.group in gi}) for v in me.vertices}
    bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm, geom=[f for f in bm.faces if not all(ok[v.index] for v in f.verts)], context='FACES')
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.normal_update()
    for _ in range(3): bmesh.ops.smooth_vert(bm, verts=[v for v in bm.verts], factor=.4, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bm.normal_update()
    for v in bm.verts: v.co += v.normal * push
    bm.to_mesh(me); bm.free(); md = ob.modifiers.new("s", 'SOLIDIFY'); md.thickness = thick; md.offset = 1; bpy.context.view_layer.objects.active = ob; ob.select_set(True); bpy.ops.object.modifier_apply(modifier="s")
    while me.uv_layers: me.uv_layers.remove(me.uv_layers[0])
    return ob


def lump(name, rig, weights, parts):
    """Bevelled boxes, rolls and rings rigidly attached to the given bones. part: (kind, centre, size, rotation, bevel)"""
    bm = bmesh.new()
    for kind, c, s, rot, bev in parts:
        t = bmesh.new(); m = Matrix.Translation(c) @ rot.to_4x4()
        if kind == "box":
            bmesh.ops.create_cube(t, size=1, matrix=Matrix.Diagonal((*s, 1))); bmesh.ops.bevel(t, geom=t.edges[:], offset=bev, segments=2, profile=.6, affect='EDGES')
        elif kind == "roll": bmesh.ops.create_cone(t, cap_ends=True, segments=14, radius1=s[0], radius2=s[0], depth=s[1], matrix=Matrix.Rotation(math.pi / 2, 4, 'Y')); bmesh.ops.bevel(t, geom=[e for e in t.edges if len(e.link_faces) == 2 and any(len(f.verts) > 4 for f in e.link_faces)], offset=bev, segments=2, affect='EDGES')
        t.transform(m); me = bpy.data.meshes.new("t"); t.to_mesh(me); t.free(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    for b, w in weights.items(): ob.vertex_groups.new(name="mixamorig:" + b).add(range(len(me.vertices)), w, 'REPLACE')
    ob.parent = rig; return ob


def scarf(rig, c, rx, ry):
    """Two loose wraps round the neck with a knotted tail down the chest."""
    bm = bmesh.new(); N, M = 40, 10; rng = np.random.default_rng(4); ph = rng.uniform(0, 6.28, 6)
    for w, (dz, k, th) in enumerate(((0, 1.0, .030), (.030, .86, .025))):
        ring = []
        for i in range(N):
            a = 2 * math.pi * i / N; wob = 1 + .06 * math.sin(3 * a + ph[w]) + .04 * math.sin(7 * a + ph[w + 2]); d = Vector((math.cos(a), math.sin(a), 0)); p = c + Vector((d.x * rx * k * wob, d.y * ry * k * wob, dz - .035 * max(0, -d.y) + .01 * math.sin(5 * a + ph[4])))
            ring.append([bm.verts.new(p + d * math.cos(b) * th * .8 + Vector((0, 0, math.sin(b) * th * (1.15 + .2 * math.sin(4 * a + b * 2))))) for b in (2 * math.pi * j / M for j in range(M))])
        for i in range(N):
            for j in range(M): bm.faces.new((ring[i][j], ring[(i + 1) % N][j], ring[(i + 1) % N][(j + 1) % M], ring[i][(j + 1) % M]))
    for f in bm.faces: f.smooth = True
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); me = bpy.data.meshes.new("scarf"); bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new("scarf", me); bpy.context.scene.collection.objects.link(ob); ob.parent = rig
    ob.vertex_groups.new(name="mixamorig:Spine2").add(range(len(me.vertices)), .65, 'REPLACE'); ob.vertex_groups.new(name="mixamorig:Neck").add(range(len(me.vertices)), .35, 'REPLACE'); return ob


def decimate(ob, target):
    n = body.tris(ob)
    if n <= target: return
    md = ob.modifiers.new("d", 'DECIMATE'); md.ratio = target / n; md.use_collapse_triangulate = True; bpy.context.view_layer.objects.active = ob; ob.modifiers.move(ob.modifiers.find("d"), 0); bpy.ops.object.modifier_apply(modifier="d")


def material(ob, role, tex, info, wrist):
    mat = bpy.data.materials.new("p_" + ob.name); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); g = paint.G(nt); H = info["height"]; uv = g.n("UVMap"); uv.uv_map = "src"
    sep = g.n("SeparateXYZ"); g.link(g.P, sep.inputs[0]); X, Y, Z = sep.outputs; grain = g.noise(38, (3, 1, 2), 5, .65); patch = g.noise(6, (1, 5, 2), 6, .62, .5); lum = 1.; raw = (.5, .5, .5)
    if "diffus" in tex:
        t = g.n("TexImage"); t.image = bpy.data.images.load(tex["diffus"], check_existing=True); g.link(uv.outputs[0], t.inputs[0]); bw = g.n("RGBToBW"); g.link(t.outputs[0], bw.inputs[0]); lum = g.m('DIVIDE', bw.outputs[0], max(paint.luma_mean(t.image), .004)); raw = t.outputs[0]
    k = g.m('MINIMUM', lum, 1.8); grey = g.n("CombineColor"); [g.link(k, grey.inputs[i]) for i in range(3)]; bump = 0.; rough = .88; metal = 0.
    if role == "skin":
        col = g.mix(1., raw, (.78, .62, .52), 'MULTIPLY'); bump = g.m('MULTIPLY', g.noise(220, (1, 2, 3), 3), .25); rough = .55
        eyes = info["eyes"]; mouth = (0, (eyes[0][1] + eyes[1][1]) / 2 - .012, eyes[0][2] - .080)       # stubble
        beard = g.m('MULTIPLY', g.near(mouth, .035, .085), g.ramp(g.noise(160, (4, 4, 4), 3), .35, .6)); beard = g.m('MULTIPLY', beard, g.ramp(Z, eyes[0][2] - .02, eyes[0][2] - .055)); col = g.mix(g.m('MULTIPLY', beard, .62), col, (.06, .035, .022))
        col = g.mix(g.m('MULTIPLY', g.ramp(patch, .48, .7), .35), col, (.12, .075, .045))
        ax = g.m('ABSOLUTE', X); glove = g.ramp(ax, wrist - .035, wrist - .030); tip = g.ramp(ax, wrist + .128, wrist + .132); glove = g.m('SUBTRACT', glove, tip, clamp=True); col = g.mix(glove, col, g.mix(grain, (.020, .016, .012), (.045, .034, .022))); bump = g.m('ADD', bump, g.m('MULTIPLY', glove, g.noise(120, (2, 2, 2), 3)))
    elif role == "eye": col = g.mix(.0, raw, raw); rough = .2
    elif role == "teeth": col = (.5, .46, .38); rough = .4
    else:
        c = COL[role]; col = g.mix(1., grey.outputs[0], c, 'MULTIPLY') if "diffus" in tex else g.mix(g.ramp(patch, .3, .7), tuple(v * .75 for v in c), tuple(v * 1.2 for v in c)); weave = g.noise(260, (7, 1, 4), 2)
        fold = g.noise(10, (2, 7, 5), 4, .5, 1.1, (1, 1, .5)); bump = g.m('ADD', g.m('MULTIPLY', weave, .3), g.m('MULTIPLY', fold, 1.6 if role in ("sweater", "pants", "scarf", "pack", "roll") else .5))
        if role == "scarf": st = g.n("TexWave"); st.inputs["Scale"].default_value = 9; st.inputs["Distortion"].default_value = 3; g.link(g.P, st.inputs["Vector"]); col = g.mix(g.ramp(st.outputs[1], .80, .9), col, (.09, .035, .02))
        if role == "hair": bump = g.noise(70, (1, 1, 1), 3, stretch=(4, 4, .5)); rough = .6
        if role == "metal": metal = 1.; rough = .4
        if role in ("pad", "shoes"): rough = .6
        wear = g.ramp(g.noise(22, (9, 3, 1), 6, .7), .56, .70); col = g.mix(g.m('MULTIPLY', wear, .35), col, tuple(min(1, v * 2.4 + .02) for v in c))
        dirt = g.m('MULTIPLY', g.ramp(g.noise(5, (6, 6, 1), 6, .66, .4), .40, .68), g.m('ADD', .25, g.ramp(Z, .65, .0)), clamp=True); col = g.mix(g.m('MULTIPLY', dirt, .6), col, g.mix(grain, (.07, .05, .032), (.12, .09, .06)))
    ao = g.n("AmbientOcclusion"); ao.samples = 4; ao.inputs["Distance"].default_value = .09; col = g.mix(1., col, g.mix(ao.outputs["AO"], (.28, .25, .23), (1, 1, 1)), 'MULTIPLY')
    bn = g.n("Bump"); bn.inputs["Strength"].default_value = .7; bn.inputs["Distance"].default_value = .004 if role != "eye" else 0; g.link(bump, bn.inputs["Height"])
    if "normal" in tex:
        ni = g.n("TexImage"); ni.image = bpy.data.images.load(tex["normal"], check_existing=True); ni.image.colorspace_settings.name = 'Non-Color'; g.link(uv.outputs[0], ni.inputs[0]); nm = g.n("NormalMap"); nm.uv_map = "src"; g.link(ni.outputs[0], nm.inputs["Color"]); g.link(nm.outputs[0], bn.inputs["Normal"])
    bsdf, em, out = g.n("BsdfPrincipled"), g.n("Emission"), g.n("OutputMaterial"); g.link(bn.outputs[0], bsdf.inputs["Normal"]); rc = g.n("CombineColor"); g.link(metal, rc.inputs[0]); g.link(rough, rc.inputs[1]); rc.inputs[2].default_value = 1; target = g.n("TexImage")
    def mode(kind, image):
        target.image = image; nt.nodes.active = target
        if kind == 'NORMAL': g.link(bsdf.outputs[0], out.inputs[0])
        else: g.link(col if kind == 'COLOR' else rc.outputs[0], em.inputs[0]); g.link(em.outputs[0], out.inputs[0])
    return mat, mode


src, clips = read_clips(); body.reset(); rig, parts, info = body.build(NAME, D, PACKS); rig.name = NAME + "_rig"; get = lambda n: next(p[0] for p in parts if n in p[0].name)
skin = next(p[0] for p in parts if p[1] == "skin"); H = info["height"] = max(v.co.z for v in skin.data.vertices); B = {short(b.name): b.head_local.copy() for b in rig.data.bones}; wrist = abs(B["LeftHand"].x)
bm = bmesh.new(); bm.from_mesh(skin.data)      # skin under the clothes only costs triangles and pokes through
bmesh.ops.delete(bm, geom=[f for f in bm.faces if not (f.calc_center_median().z > B["Neck"].z - .05 and abs(f.calc_center_median().x) < .13 or abs(f.calc_center_median().x) > wrist - .05)], context='FACES'); bm.to_mesh(skin.data); bm.free()
top, pants = get("sweater"), get("wool"); dep = bpy.context.evaluated_depsgraph_get(); tor = lambda w: sum(w.get(k, 0) for k in ("Spine", "Spine1", "Spine2", "Hips", "Neck"))
sh = B["LeftArm"]; cz = B["Spine2"].z
vest = shell(top, lambda c, w: tor(w) > .42 and B["Spine"].z + .01 < c.z < sh.z + .035 and abs(c.x) < sh.x * .92 and not (abs(c.x) < .075 and c.z > sh.z - .035), .010, .014, "vest")
belt = shell(top, lambda c, w: tor(w) > .7 and B["Hips"].z - .005 < c.z < B["Hips"].z + .055, .012, .012, "strap")
def knee(c, w): return min((c - B[s + "Leg"] - Vector((0, 0, -.01))).length for s in ("Left", "Right")) < .115 and c.y < B["LeftLeg"].y - .02
pad = shell(pants, knee, .006, .014, "pad")
def hit(x, z, back=False):
    """Surface of the vest (else the sweater) seen from the front or back."""
    o = Vector((x, 1 if back else -1, z)); d = Vector((0, -1 if back else 1, 0)); best = None
    for ob in (vest, belt, top):
        ok, p, n, _ = ob.ray_cast(o, d)
        if ok and (best is None or (p - o).length < (best[0] - o).length): best = (p, n)
    return best or (Vector((x, .12 if back else -.12, z)), -d)
I3 = Matrix.Identity(3); face = lambda n: Matrix.Rotation(math.atan2(n.x, -n.y) if n.y < 0 else math.atan2(-n.x, n.y), 3, 'Z'); pouches = []
for x in (-.095, -.032, .032, .095): p, n = hit(x, cz - .115); pouches += [("box", p + n * .016, (.054, .040, .105), face(n), .008), ("box", p + n * .024 + Vector((0, 0, .044)), (.058, .034, .034), face(n), .007)]
p, n = hit(.085, cz + .055); pouches += [("box", p + n * .014, (.050, .032, .088), face(n), .008)]; p, n = hit(-.085, cz + .06); pouches += [("box", p + n * .010, (.085, .024, .050), face(n), .006)]
pouch = lump("pouch", rig, {"Spine1": .5, "Spine2": .5}, pouches); hip = []
for x in (-1, 1): hip += [("box", Vector((x * .185, .015, B["Hips"].z + .0)), (.050, .100, .120), I3, .012)]
hipb = lump("hip", rig, {"Hips": 1.}, hip); p, _ = hit(0, cz, True); y = p.y
pack = lump("pack", rig, {"Spine1": .4, "Spine2": .6}, [("box", Vector((0, y + .085, cz - .015)), (.300, .170, .400), I3, .045), ("box", Vector((0, y + .178, cz - .07)), (.220, .060, .200), I3, .022), ("box", Vector((0, y + .085, cz + .185)), (.310, .185, .060), I3, .025), ("box", Vector((.172, y + .075, cz - .08)), (.060, .105, .180), I3, .022), ("box", Vector((-.172, y + .075, cz - .08)), (.060, .105, .180), I3, .022)])
roll = lump("roll", rig, {"Spine1": .4, "Spine2": .6}, [("roll", Vector((0, y + .085, cz + .255)), (.062, .390), I3, .012)])
straps = lump("strap2", rig, {"Spine1": .4, "Spine2": .6}, [("box", Vector((x, y + .085, cz + .0)), (.028, .190, .440), I3, .008) for x in (-.09, .09)] + [("box", Vector((x, y + .085, cz + .255)), (.026, .136, .136), I3, .02) for x in (-.11, .11)])
neck = B["Neck"]; sc_ = scarf(rig, Vector((0, neck.y - .005, neck.z + .012)), .100, .100)
budget = {"skin": 7000, "eye": 300, "teeth": 300}; all_ = []
for ob, role, tex, tint in parts: r = role if role in budget else "shoes" if "shoes" in ob.name else "hair" if role == "hair" else "sweater" if ob == top else "pants"; all_.append((ob, r, tex, budget.get(r, {"shoes": 1600, "hair": 1600}.get(r, 4200))))
all_ += [(vest, "vest", {}, 2600), (belt, "strap", {}, 500), (pad, "pad", {}, 500), (pouch, "pouch", {}, 9999), (hipb, "pouch", {}, 9999), (pack, "pack", {}, 9999), (roll, "roll", {}, 999), (straps, "strap", {}, 999), (sc_, "scarf", {}, 1700)]
modes, obs, stats = [], [], {}
for ob, role, tex, n in all_:
    decimate(ob, n); me = ob.data; bpy.context.view_layer.update()
    print('Z part', ob.name, role, len(me.polygons), len(me.uv_layers), ob.mode, ob.hide_get())
    if not me.uv_layers: me.uv_layers.new(name="src"); bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.2, island_margin=.01); bpy.ops.object.mode_set(mode='OBJECT')
    me.uv_layers[0].name = "src"
    for l in list(me.uv_layers)[1:]: me.uv_layers.remove(l)
    uv = np.empty(len(me.loops) * 2); me.uv_layers[0].uv.foreach_get("vector", uv); me.uv_layers.new(name="atlas").uv.foreach_set("vector", uv)
    m, mode = material(ob, role, tex, info, wrist); me.materials.clear(); me.materials.append(m); modes.append(mode); obs.append(ob); stats[role] = stats.get(role, 0) + body.tris(ob)
    for p in me.polygons: p.use_smooth = True; p.material_index = 0
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in obs]; bpy.context.view_layer.objects.active = skin; bpy.ops.object.join(); ob = skin; ob.name = NAME
ob.data.uv_layers.active = ob.data.uv_layers["atlas"]; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method='FRACTION', margin=.003, shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
os.makedirs(OUT, exist_ok=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 6; sc.cycles.use_denoising = False; sc.cycles.device = 'CPU'; sc.render.bake.margin = 8
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
for kind, name in (('COLOR', "albedo"), ('MASK', "mask"), ('NORMAL', "normal")):
    im = bpy.data.images.new(kind, SIZE, SIZE, alpha=False, float_buffer=False); im.colorspace_settings.name = 'sRGB' if kind == 'COLOR' else 'Non-Color'
    for m in modes: m(kind, im)
    bpy.ops.object.bake(type='NORMAL' if kind == 'NORMAL' else 'EMIT', uv_layer="atlas"); im.filepath_raw = f"{OUT}/z_{name}.png"; im.file_format = 'PNG'; im.save()
keep = bpy.data.materials.new("ZE_" + NAME); ob.data.materials.clear(); ob.data.materials.append(keep)
for p in ob.data.polygons: p.material_index = 0
ob.data.uv_layers.remove(ob.data.uv_layers["src"]); bones = {b.name for b in rig.data.bones}; [ob.vertex_groups.remove(g) for g in list(ob.vertex_groups) if g.name not in bones]
bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4); bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False); loose = sum(1 for v in ob.data.vertices if not v.groups); rep = animate(rig, src, clips); rig.select_set(True)
bpy.ops.export_scene.fbx(filepath=f"{OUT}/{NAME}.fbx", use_selection=True, object_types={'ARMATURE', 'MESH'}, path_mode='RELATIVE', embed_textures=False, apply_scale_options='FBX_SCALE_UNITS', axis_forward='-Z', axis_up='Y', add_leaf_bones=False, bake_anim=True, bake_anim_use_all_actions=True, bake_anim_use_nla_strips=False, bake_anim_force_startend_keying=True, bake_anim_simplify_factor=.3, mesh_smooth_type='FACE', use_tspace=True)
print('Z', 'tris', body.tris(ob), stats, 'height', round(H, 2), 'loose', loose, 'clips', rep)
