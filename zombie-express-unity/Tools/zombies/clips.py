"""Reads the game's existing zombie clips once and stores them as rest-relative world rotations, so any
Mixamo-named body can wear them. The upright Run is new: the survivor's CC0 run from the waist down, the zombie
walk's reaching arms above.   blender -b -P clips.py -- <Resources/Models> <out.npz>"""
import bpy, sys
import numpy as np
from mathutils import Quaternion, Vector
MODELS, OUT = sys.argv[sys.argv.index('--') + 1:]
KEEP = ("Idle", "Walk", "Walk2", "Attack", "Headbutt", "Scream", "Hit_reaction", "Die", "Die2")
short = lambda n: n.split(':')[-1]
NEXT = {'LeftArm': 'LeftForeArm', 'LeftForeArm': 'LeftHand', 'LeftUpLeg': 'LeftLeg', 'LeftLeg': 'LeftFoot', 'LeftFoot': 'LeftToeBase', 'LeftShoulder': 'LeftArm'}
NEXT.update({k.replace('Left', 'Right'): v.replace('Left', 'Right') for k, v in list(NEXT.items())}); NEXT.update({'Spine': 'Spine1', 'Spine1': 'Spine2', 'Neck': 'Head'})
SURV = {'Hips': 'Hips', 'Spine': 'Abdomen', 'Spine1': 'Torso', 'Spine2': 'Chest', 'Neck': 'Neck', 'Head': 'Head'}
for a, b in (('Left', 'L'), ('Right', 'R')): SURV.update({a + 'UpLeg': 'UpperLeg.' + b, a + 'Leg': 'LowerLeg.' + b, a + 'Foot': 'Foot.' + b, a + 'ToeBase': 'PT.' + b})


def read(path, names, keep):
    for c in (bpy.data.objects, bpy.data.actions, bpy.data.armatures): [c.remove(x) for x in list(c)]
    bpy.ops.import_scene.fbx(filepath=path); ob = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
    ob.animation_data_create(); W = ob.matrix_world.copy(); bones = {short(b.name): b.name for b in ob.data.bones}
    names = names or {k: k for k in bones}; names = {k: bones[v] for k, v in names.items() if v in bones}
    rest = {k: (W @ ob.data.bones[b].matrix_local) for k, b in names.items()}
    res = {}
    for act in bpy.data.actions:
        n = act.name.split('|')[-1]
        if n not in keep or n in res: continue
        ob.animation_data.action = act
        if act.slots: ob.animation_data.action_slot = act.slots[0]
        f0, f1 = act.frame_range; fr = np.linspace(f0, f1, max(2, round((f1 - f0) / 2) + 1)); rows, hips = [], []
        for f in fr:
            bpy.context.scene.frame_set(int(f), subframe=f - int(f)); bpy.context.view_layer.update(); row = []
            for k, b in names.items():
                m = W @ ob.pose.bones[b].matrix
                row.append((m.to_quaternion().normalized() @ rest[k].to_quaternion().normalized().inverted())[:])
            rows.append(row); hips.append(((W @ ob.pose.bones[names['Hips']].matrix).translation - rest['Hips'].translation)[:])
        res[n] = (np.array(rows), np.array(hips), fr - f0)
    heads = {k: np.array(m.translation) for k, m in rest.items()}
    return list(names), heads, res


fps = {}
bones, heads, clips = read(f"{MODELS}/../../SourceModels/ZombieRealistic/ZombieRealistic.fbx", None, KEEP); fps['z'] = bpy.context.scene.render.fps
sb, sh, sc = read(f"{MODELS}/Survivor/Survivor.fbx", SURV, ("Run",)); fps['s'] = bpy.context.scene.render.fps
face = lambda h: h['LeftToeBase'][1] - h['LeftFoot'][1]
print('Z fps', fps, 'clips', {k: len(v[2]) for k, v in clips.items()}, 'toes point', face(heads), face(sh), 'left side', heads['LeftUpLeg'][0], sh['LeftUpLeg'][0])
Q = Quaternion; run, hip, t = sc['Run']; walk = clips['Walk'][0]; T = bones.index('Spine2'); rows = []
for i in range(len(t)):
    w = walk[round((.5 - .5 * np.cos(2 * np.pi * i / (len(t) - 1))) * 6)]; row = []      # there and back, so it loops
    lean = Q((1, 0, 0), .12)                                   # throws its weight forward
    chest = lean @ Q(run[i][sb.index('Spine2')])
    for j, k in enumerate(bones):
        if k in sb: q = Q(run[i][sb.index(k)]); q = lean @ q if k.startswith('Spine') else q
        else: q = lean @ Q(w[j])          # arms keep the walk's reach, level with the ground
        if k in ('Neck', 'Head'): q = chest.slerp(Q(), .6)
        row.append(q[:])
    rows.append(row)
scale = heads['Hips'][2] / sh['Hips'][2]; TALL = heads['HeadTop_End'][2]; print('Z source height', round(float(TALL), 2))
clips['Run'] = (np.array(rows), hip * scale, t)
# the game moves the zombie, so looping clips stay on the spot: take out the steady travel, keep the sway
for k in ('Walk', 'Walk2', 'Run'):
    q, h, t = clips[k]; go = h[-1] - h[0]; h = h - go * (t / t[-1])[:, None]; h[:, :2] -= h[:, :2].mean(0); clips[k] = (q, h, t)
    print('Z', k, 'travel removed', go.round(2), 'pace at 1.85 m tall', round(float(np.hypot(*go[:2])) / (t[-1] / 24) * 1.85 / TALL, 2), 'm/s')
out = {'bones': np.array(bones), 'heads': np.array([heads[b] for b in bones]), 'names': np.array(list(clips)), 'next': np.array([NEXT.get(b, '') for b in bones])}
for k, (a, b, c) in clips.items(): out[k + '_q'], out[k + '_h'], out[k + '_t'] = a, b, c
np.savez_compressed(OUT, **out)
