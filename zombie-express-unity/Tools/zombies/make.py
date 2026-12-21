"""One zombie, start to finish: body > clothes > low-poly > atlas > bake > animate > FBX.
blender -b -P make.py -- <name> <mhpacks folder> <clips.npz> <Resources/Models> [texture size]"""
import bpy, bmesh, math, os, random, sys
import numpy as np
from mathutils import Matrix, Quaternion, Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import body, cast, paint
a = sys.argv[sys.argv.index('--') + 1:]; NAME, PACKS, CLIPS, OUT = a[:4]; SIZE = int(a[4]) if len(a) > 4 else 1024
D = cast.CAST[NAME]; random.seed(D["seed"]); np.random.seed(D["seed"]); short = lambda n: n.split(':')[-1]
BUDGET = {"skin": 4600, "cloth": 2900, "shoe": 700, "hair": 900, "eye": 172, "teeth": 420}


def decimate(ob, target, keep=()):
    n = body.tris(ob)
    if n <= target: return
    md = ob.modifiers.new("d", 'DECIMATE'); md.ratio = target / n; md.use_collapse_triangulate = True
    if keep:      # faces and hands hold on to their detail
        vg = ob.vertex_groups.new(name="_free"); idx = {ob.vertex_groups[k].index for k in keep if k in ob.vertex_groups}
        for v in ob.data.vertices: vg.add([v.index], 1 - .85 * min(1, sum(g.weight for g in v.groups if g.group in idx)), 'REPLACE')
        md.vertex_group = "_free"; md.vertex_group_factor = 1.5
    bpy.context.view_layer.objects.active = ob; ob.modifiers.move(ob.modifiers.find("d"), 0)
    for _ in range(6):      # the protected areas make the plain ratio miss its target
        dg = bpy.context.evaluated_depsgraph_get(); ev = ob.evaluated_get(dg); k = len(ev.to_mesh().loop_triangles) or sum(len(p.vertices) - 2 for p in ev.data.polygons)
        if abs(k - target) < target * .05: break
        md.ratio = min(1, max(.02, md.ratio * target / k))
    bpy.ops.object.modifier_apply(modifier="d")
    if keep: ob.vertex_groups.remove(ob.vertex_groups["_free"])


def rag(ob, amount):
    """Frayed hems: open edges of the cloth are pulled in or let down by uneven amounts."""
    bm = bmesh.new(); bm.from_mesh(ob.data); edge = [v for v in bm.verts if v.is_boundary]; move = []
    for v in edge:
        inner = [e.other_vert(v) for e in v.link_edges if not e.is_boundary]
        if inner and v.co.z < .86 * D["_h"]: d = sum((i.co for i in inner), Vector()) / len(inner) - v.co; move.append((v, d * random.uniform(-.25, amount)))
    for v, d in move: v.co += d if d.length < .07 else d.normalized() * .07
    bm.to_mesh(ob.data); bm.free()


def atlas(ob, role, weights):
    """Second UV set: every island scaled to its real surface area, faces and hands given extra pixels."""
    me = ob.data; src = me.uv_layers[0]; src.name = "src"
    for l in list(me.uv_layers)[1:]: me.uv_layers.remove(l)
    uv = np.empty(len(me.loops) * 2); src.uv.foreach_get("vector", uv); uv = uv.reshape(-1, 2); parent = list(range(len(me.polygons)))
    def root(i):
        while parent[i] != i: parent[i] = parent[parent[i]]; i = parent[i]
        return i
    seen = {}
    for p in me.polygons:
        for l in p.loop_indices: k = (me.loops[l].vertex_index, round(uv[l, 0], 5), round(uv[l, 1], 5)); parent[root(p.index)] = root(seen.setdefault(k, p.index))
    isl = {}
    for p in me.polygons: isl.setdefault(root(p.index), []).append(p)
    head = {g.index for g in ob.vertex_groups if short(g.name) in ("Head", "Neck")}; new = uv.copy()
    for k, ps in isl.items():
        ls = [l for p in ps for l in p.loop_indices]; a3 = sum(p.area for p in ps); a2 = 0
        for p in ps: q = uv[list(p.loop_indices)]; x, y = q[:, 0], q[:, 1]; a2 += abs(np.dot(x, np.roll(y, -1)) - np.dot(y, np.roll(x, -1))) / 2
        vs = {v for p in ps for v in p.vertices}; hw = np.mean([sum(g.weight for g in me.vertices[v].groups if g.group in head) for v in vs])
        new[ls] = uv[ls] * math.sqrt(a3 / max(a2, 1e-9)) * (weights.get(role, 1) * (1 + .9 * hw if role == "skin" else 1))
    at = me.uv_layers.new(name="atlas"); at.uv.foreach_set("vector", new.ravel()); return len(isl)


def swell(parts, lumps):
    """Hulking shoulders, bloated bellies: body and clothes pushed outwards together. (x mirrored, y, z/height, radius, amount)"""
    for ob, role, *_ in parts:
        if role in ("eye", "teeth", "hair"): continue
        me = ob.data; co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3); add = np.zeros_like(co)
        for x, y, z, r, amt in lumps:
            for sx in ((x, -x) if x else (0,)):
                c = np.array((sx, y, z * D["_h"])); core = np.array((sx * .8, .02, z * D["_h"])); w = np.clip(1 - np.linalg.norm((co - c) * (1, .8, 1), axis=1) / (r * 1.7), 0, 1); w = w * w * (3 - 2 * w)
                v = co - core; v[:, 2] *= .35; add += v / np.maximum(np.linalg.norm(v, axis=1), 1e-6)[:, None] * (w * amt)[:, None]
        me.vertices.foreach_set("co", (co + add).ravel()); me.update()


def spots(skin, n):
    """Where the boils sit: clustered on bare skin above the waist, sparing the face."""
    P = [p for p in skin.data.polygons if .58 * D["_h"] < p.center.z < .95 * D["_h"] and abs(p.center.x) < .50 and not (p.center.z > .87 * D["_h"] and p.center.y < -.04)]
    w = np.array([p.area for p in P]); w /= w.sum(); seeds = [P[i].center.copy() for i in np.random.choice(len(P), 7, p=w)]; out = []
    for i in np.random.choice(len(P), n * 60, p=w):
        c = P[i].center; r = random.choice((.010, .013, .018, .024, .034)); near = min((c - s).length for s in seeds)
        if len(out) < n and random.random() < math.exp(-(near / .085) ** 2) + .04 and all((c - q).length > (r + s) * .9 for q, s in out): out.append((c.copy(), r))
    return out


def sores(surface, rig, kind, n):
    """Swollen glowing boils, sitting on whatever is outermost and following its bones."""
    bm = bmesh.new(); lay = bm.verts.layers.deform.verify()
    for c, r in D["_sores"]:
        ok, at, nrm, f = surface.closest_point_on_mesh(c); gs = surface.data.vertices[surface.data.polygons[f].vertices[0]].groups
        m = Matrix.Translation(at - nrm * r * .30) @ nrm.to_track_quat('Z', 'Y').to_matrix().to_4x4() @ Matrix.Diagonal((r * random.uniform(.85, 1.15), r, r * .85, 1))
        for v in bmesh.ops.create_icosphere(bm, subdivisions=2 if r > .02 else 1, radius=1, matrix=m)["verts"]:
            for g in gs: v[lay][g.group] = g.weight
    for f in bm.faces: f.smooth = True
    me = bpy.data.meshes.new("sores"); bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new("sores", me); bpy.context.scene.collection.objects.link(ob)
    for g in surface.vertex_groups: ob.vertex_groups.new(name=g.name)
    for l in ("src", "atlas"): me.uv_layers.new(name=l)
    me.materials.append(bpy.data.materials.new("ZE_" + kind)); return ob


def animate(rig):
    """World-space retarget, solved bone by bone in closed form."""
    C = np.load(CLIPS); names = [str(b) for b in C["bones"]]; ix = {b: i for i, b in enumerate(names)}; W = rig.matrix_world; rest = {b.name: W @ b.matrix_local for b in rig.data.bones}
    full = {short(b.name): b.name for b in rig.data.bones}; pos = {k: rest[v].translation for k, v in full.items()}; src = {b: Vector(C["heads"][i]) for b, i in ix.items()}
    fix = {b: ((pos[str(n)] - pos[b]).rotation_difference(src[str(n)] - src[b]) if str(n) in full and str(n) in src and b in full else Quaternion()) for b, n in zip(names, C["next"])}
    legs = lambda h: (h["Hips"] - h["LeftToeBase"]).z
    ratio = legs(pos) / legs(src); sc = bpy.context.scene; sc.render.fps = 24; rig.animation_data_create(); report = {}
    donor = lambda k: k if k in ix else next((c for c in (k.replace("Ring", "Middle"), k.replace("Pinky", "Middle")) if c in ix), None)
    for clip in (str(c) for c in C["names"]):
        q, hip, t = C[clip + "_q"], C[clip + "_h"], C[clip + "_t"]; frames = []; low = []
        for i in range(len(t)):
            pose, basis = {}, {}
            for b in rig.data.bones:
                k, d = short(b.name), None; d = donor(k); R = rest[b.name]; follow = pose[b.parent.name] @ rest[b.parent.name].inverted() @ R if b.parent else R
                rot = Quaternion(q[i][ix[d]]) @ fix[d] @ R.to_quaternion() if d else follow.to_quaternion()
                loc = R.translation + Vector(hip[i]) * ratio if k == "Hips" else follow.translation
                pose[b.name] = Matrix.Translation(loc) @ rot.to_matrix().to_4x4(); basis[b.name] = follow.inverted() @ pose[b.name]
            frames.append(basis); low.append(min(pose[full[k]].translation.z - pos[k].z for k in ("LeftToeBase", "RightToeBase")))
        lift = -min(low) if not clip.startswith("Die") else 0; report[clip] = round(lift, 3)
        act = bpy.data.actions.new(clip); act.use_fake_user = True; rig.animation_data.action = act; hb = full["Hips"]; up = rest[hb].to_quaternion().inverted() @ Vector((0, 0, lift)); last = {}
        for i, basis in enumerate(frames):
            for n, m in basis.items():
                pb = rig.pose.bones[n]; pb.rotation_mode = 'QUATERNION'; r = m.to_quaternion()
                if n in last and last[n].dot(r) < 0: r = -r
                last[n] = r; pb.rotation_quaternion = r; pb.keyframe_insert("rotation_quaternion", frame=float(t[i]) + 1)
                if n == hb: pb.location = m.translation + up; pb.keyframe_insert("location", frame=float(t[i]) + 1)
    for pb in rig.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
    return report


body.reset(); rig, parts, info = body.build(NAME, D, PACKS); rig.name = NAME + "_rig"
info["height"] = D["_h"] = max(v.co.z for o, r, *_ in parts if r == "skin" for v in o.data.vertices)
if D.get("bulge"): swell(parts, D["bulge"])
if D.get("sores"): D["_sores"] = spots(next(p[0] for p in parts if p[1] == "skin"), D["sores"][1])
n_cloth = sum(1 for p in parts if p[1] == "cloth" and "shoes" not in p[0].name); modes = []; obs = []; stats = {}
for ob, role, tex, tint in parts:
    if "shoes" in ob.name: role = "shoe"; tex["shoe"] = True
    if role == "cloth": weld = bmesh.new(); weld.from_mesh(ob.data); bmesh.ops.remove_doubles(weld, verts=weld.verts, dist=1e-5); weld.to_mesh(ob.data); weld.free()
    decimate(ob, BUDGET[role] // (n_cloth if role == "cloth" else 1), ("mixamorig:Head", "mixamorig:LeftHand", "mixamorig:RightHand") if role == "skin" else ())
    if role == "cloth": rag(ob, .75)
    isl = atlas(ob, role, {"eye": 1.5, "teeth": .8, "shoe": .75, "hair": .9}); m, mode = paint.material("p_" + ob.name, "cloth" if role == "shoe" else role, tex, tint, D, info)
    ob.data.materials.clear(); ob.data.materials.append(m); modes.append(mode); obs.append(ob); stats[role] = stats.get(role, 0) + body.tris(ob)
    for p in ob.data.polygons: p.use_smooth = True; p.material_index = 0
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in obs]; bpy.context.view_layer.objects.active = obs[-1]; bpy.ops.object.join(); ob = obs[-1]; ob.name = NAME
ob.data.uv_layers.active = ob.data.uv_layers["atlas"]; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method='FRACTION', margin=.004, shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
folder = os.path.join(OUT, NAME); os.makedirs(folder, exist_ok=True); paint.bake(ob, modes, SIZE, folder, "z")
keep = bpy.data.materials.new("ZE_" + NAME); ob.data.materials.clear(); ob.data.materials.append(keep)
for p in ob.data.polygons: p.material_index = 0
if D.get("sores"):
    s = sores(ob, rig, *D["sores"]); stats["sores"] = body.tris(s); bpy.ops.object.select_all(action='DESELECT'); s.select_set(True); ob.select_set(True); bpy.context.view_layer.objects.active = ob; bpy.ops.object.join()
ob.data.uv_layers.remove(ob.data.uv_layers["src"])
bones = {b.name for b in rig.data.bones}; [ob.vertex_groups.remove(g) for g in list(ob.vertex_groups) if g.name not in bones]
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4); bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
loose = sum(1 for v in ob.data.vertices if not v.groups); lift = animate(rig); rig.select_set(True)
uv = np.empty(len(ob.data.loops) * 2); ob.data.uv_layers[0].uv.foreach_get("vector", uv)
bpy.ops.export_scene.fbx(filepath=os.path.join(folder, NAME + ".fbx"), use_selection=True, object_types={'ARMATURE', 'MESH'}, path_mode='RELATIVE', embed_textures=False, apply_scale_options='FBX_SCALE_UNITS',
    axis_forward='-Z', axis_up='Y', add_leaf_bones=False, bake_anim=True, bake_anim_use_all_actions=True, bake_anim_use_nla_strips=False, bake_anim_force_startend_keying=True, bake_anim_simplify_factor=.4, mesh_smooth_type='FACE', use_tspace=True)
print('Z', NAME, 'tris', body.tris(ob), stats, 'height', round(D["_h"], 2), 'unweighted', loose, 'uv range', uv.min().round(3), uv.max().round(3), 'lift', lift)
