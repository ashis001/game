"""Blender: builds the forest animals from soft shapes. Run: Blender -b -P make.py [-- name]
Each shape belongs to a bone. The shapes melt into one skin; every point follows the bones whose shapes are nearest."""
import bpy, math, random, sys, os
import numpy as np
from mathutils import Vector, noise, Matrix
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/animals"); V = Vector
def hexc(h): return tuple(((int(h[i:i + 2], 16) / 255) ** 2.2) for i in (1, 3, 5)) + (1,)
def mixc(a, b, k): k = max(0, min(1, k)); return tuple(x + (y - x) * k for x, y in zip(a, b))
class Beast:
    def __init__(s, name): s.name = name; s.parts = []; s.hard = []; s.bones = {}; bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(4)
    def bone(s, n, head, parent=None): s.bones[n] = (V(head), parent)
    def limb(s, b, a, c, r0, r1, sx=1.): s.parts.append((b, V(a), V(c), r0, r1, sx)) # a soft capsule from a to c
    def ball(s, b, c, r, sx=1.): s.limb(b, c, V(c) + V((0, 0.0001, 0)), r, r, sx)
    def cone(s, b, a, c, r, col, tip=None, n=7, flat=1.): s.hard.append(("cone", b, V(a), V(c), r, col, tip or col, n, flat))
    def orb(s, b, c, r, col, sq=(1, 1, 1)): s.hard.append(("orb", b, V(c), r, col, sq))
    def sheet(s, b, pts, col, edge=None): s.hard.append(("sheet", b, [V(p) for p in pts], col, edge or col))
    def build(s, voxel, faces, paint, rough=0.0, smooth=10):
        import bmesh
        bm = bmesh.new()
        for b, a, c, r0, r1, sx in s.parts:
            n = max(2, int((c - a).length / (min(r0, r1) * .35)) + 1)
            for i in range(n): k = i / (n - 1); r = r0 + (r1 - r0) * k; bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r, matrix=Matrix.Translation(a.lerp(c, k)) @ Matrix.Diagonal((sx, 1, 1, 1)))
        me = bpy.data.meshes.new(s.name); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(s.name, me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True)
        m = o.modifiers.new("r", "REMESH"); m.mode = "VOXEL"; m.voxel_size = voxel; m2 = o.modifiers.new("s", "SMOOTH"); m2.factor = .5; m2.iterations = smooth; m3 = o.modifiers.new("d", "DECIMATE"); dg = bpy.context.evaluated_depsgraph_get(); m3.ratio = min(1, faces / max(1, len(o.evaluated_get(dg).data.polygons) * 1.0) * .5)
        for q in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=q.name)
        me = o.data; me.calc_loop_triangles(); names = list(s.bones); vs = [v.co.copy() for v in me.vertices]; ns = [v.normal.copy() for v in me.vertices]; W = np.full((len(vs), len(names)), 9.0); P = np.array(vs)
        for b, a, c, r0, r1, sx in s.parts:
            A, C = np.array(a), np.array(c); d = C - A; t = np.clip(((P - A) @ d) / max(1e-9, d @ d), 0, 1); q = P - (A + t[:, None] * d); q[:, 0] /= sx; W[:, names.index(b)] = np.minimum(W[:, names.index(b)], np.linalg.norm(q, axis=1) - (r0 + (r1 - r0) * t))
        W = np.exp(-(W - W.min(axis=1, keepdims=True)) / (voxel * 1.5)); W[W < .04] = 0; W /= W.sum(axis=1, keepdims=True); cols = [paint(v, n, names[int(W[i].argmax())]) for i, (v, n) in enumerate(zip(vs, ns))]
        if rough:
            for i, v in enumerate(me.vertices): v.co += ns[i] * noise.noise(vs[i] * 9) * rough
        faces_ = [tuple(p.vertices) for p in me.polygons]; vs = [v.co.copy() for v in me.vertices]; w = [{names[j]: float(W[i, j]) for j in np.nonzero(W[i])[0]} for i in range(len(vs))]
        for h in s.hard:
            k0 = len(vs)
            if h[0] == "cone":
                _, b, a, c, r, col, tip, n, flat = h; d = (c - a).normalized(); u = d.orthogonal().normalized() if abs(d.x) > .9 else d.cross(V((1, 0, 0))).normalized(); q = d.cross(u)
                for k, rr in ((0, 1.), (.5, .66), (.82, .3)):
                    for i in range(n): t = i / n * math.tau; vs.append(a.lerp(c, k) + (u * math.cos(t) * flat + q * math.sin(t)) * r * rr); cols.append(mixc(hexc(col), hexc(tip), k)); w.append({b: 1})
                vs.append(c); cols.append(hexc(tip)); w.append({b: 1})
                for l in range(2):
                    for i in range(n): j = (i + 1) % n; faces_.append((k0 + l * n + i, k0 + l * n + j, k0 + (l + 1) * n + j, k0 + (l + 1) * n + i))
                for i in range(n): faces_.append((k0 + 2 * n + i, k0 + 2 * n + (i + 1) % n, k0 + 3 * n))
            elif h[0] == "orb":
                _, b, c, r, col, sq = h; bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=14, v_segments=10, radius=r)
                for v in bm.verts: vs.append(c + V((v.co.x * sq[0], v.co.y * sq[1], v.co.z * sq[2]))); cols.append(hexc(col)); w.append({b: 1})
                for p in bm.faces: faces_.append(tuple(k0 + v.index for v in p.verts))
                bm.free()
            else: # a thin feather or ear: a fan with two sides
                _, b, pts, col, edge = h; m = sum(pts, V((0, 0, 0))) / len(pts); nn = (pts[1] - pts[0]).cross(pts[-1] - pts[0]).normalized() * .006
                for sgn in (1, -1):
                    k1 = len(vs); vs.append(m + nn * sgn); cols.append(hexc(col)); w.append({b: 1})
                    for p in pts: vs.append(p + nn * sgn * .3); cols.append(hexc(edge)); w.append({b: 1})
                    for i in range(len(pts)): t = (k1, k1 + 1 + i, k1 + 1 + (i + 1) % len(pts)); faces_.append(t if sgn > 0 else t[::-1])
        bpy.data.objects.remove(o); me = bpy.data.meshes.new(s.name); me.from_pydata(vs, [], faces_); me.update(); o = bpy.data.objects.new(s.name, me); bpy.context.scene.collection.objects.link(o)
        ca = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT"); 
        for i, c in enumerate(cols): ca.data[i].color = c
        me.color_attributes.active_color = ca
        for p in me.polygons: p.use_smooth = True
        mt = bpy.data.materials.new(s.name); mt.use_nodes = True; at = mt.node_tree.nodes.new("ShaderNodeVertexColor"); at.layer_name = "Col"; mt.node_tree.links.new(at.outputs[0], mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"]); me.materials.append(mt)
        ad = bpy.data.armatures.new("Rig"); ao = bpy.data.objects.new("Rig", ad); bpy.context.scene.collection.objects.link(ao); bpy.context.view_layer.objects.active = ao; bpy.ops.object.mode_set(mode="EDIT")
        for n, (h, p) in s.bones.items(): b = ad.edit_bones.new(n); b.head = h; b.tail = h + V((0, 0, .1)); b.roll = 0
        for n, (h, p) in s.bones.items():
            if p: ad.edit_bones[n].parent = ad.edit_bones[p]
        bpy.ops.object.mode_set(mode="OBJECT")
        for n in names: o.vertex_groups.new(name=n)
        for i, d in enumerate(w):
            for n, k in d.items(): o.vertex_groups[n].add([i], k, "REPLACE")
        o.parent = ao; md = o.modifiers.new("Armature", "ARMATURE"); md.object = ao
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, s.name + ".glb"), export_format="GLB", export_vertex_color="ACTIVE", export_animations=False, export_all_influences=False); print("MADE", s.name, len(vs), "points", len(faces_), "faces")
N = lambda v, s, o=0: noise.noise(V((v.x * s + o, v.y * s, v.z * s))) # -1..1
def eyes(B, b, x, y, z, r, iris="#5a3315", brow=None, look=(.0, -.5, .0)):
    for s in (-1, 1):
        c = V((s * x, y, z)); B.orb(b, c, r, "#fbf6ea"); d = V((s * .72, -.68 + look[1] * .1, .12)).normalized(); B.orb(b, c + d * r * .46, r * .68, iris); B.orb(b, c + d * r * .72, r * .46, "#14100f"); B.orb(b, c + d * r * 1.02 + V((s * -.1, -.05, .35)) * r, r * .17, "#ffffff")
        if brow: B.cone(b, c + V((-s * r * .7, -r * .55, r * .75)), c + V((s * r * 1.15, -r * .1, r * 1.35)), r * .34, brow, n=6)
def legs(B, x, yf, yb, top, r, foot, nail=None): # front and back, left and right, two bones each
    for n, y in (("F", yf), ("B", yb)):
        for sd, s in (("L", 1), ("R", -1)):
            b = n + sd; k = top * .48; bend = -.03 if n == "F" else .06; B.bone(b + "1", (s * x, y, top), "Body"); B.bone(b + "2", (s * x, y + bend * -1, k), b + "1"); B.limb(b + "1", (s * x * .92, y, top), (s * x, y - bend, k), r * 1.5, r * .95); B.limb(b + "2", (s * x, y - bend, k), (s * x, y, foot), r * .95, r * .85); B.ball(b + "2", (s * x, y - r * .35, foot), r * 1.02)
            if nail:
                for t in (-.6, 0, .6): B.orb(b + "2", (s * x + math.sin(t) * r * .95, y - r * .35 - math.cos(t) * r * .92, foot - r * .45), r * .28, nail, (1, .7, 1))
def boar():
    B = Beast("boar"); B.bone("Body", (0, 0, .58)); B.bone("Head", (0, -.42, .66), "Body"); B.bone("Tail", (0, .60, .68), "Body"); B.bone("EarL", (.13, -.52, .86), "Head"); B.bone("EarR", (-.13, -.52, .86), "Head")
    B.limb("Body", (0, .38, .58), (0, 0, .60), .25, .29); B.limb("Body", (0, 0, .60), (0, -.30, .66), .29, .30); B.ball("Body", (0, .44, .56), .24); B.limb("Head", (0, -.42, .66), (0, -.66, .60), .235, .17); B.limb("Head", (0, -.66, .59), (0, -.94, .50), .15, .095); B.ball("Head", (0, -.97, .49), .10); B.limb("Head", (0, -.62, .47), (0, -.84, .42), .10, .055)
    legs(B, .16, -.30, .38, .46, .072, .06, "#2b211e"); B.limb("Tail", (0, .62, .68), (0, .76, .62), .024, .018); B.ball("Tail", (0, .80, .55), .04)
    for s, b in ((1, "EarL"), (-1, "EarR")): B.limb(b, (s * .13, -.52, .84), (s * .20, -.48, 1.00), .055, .022, .7)
    for s in (-1, 1): B.cone("Head", (s * .085, -.84, .44), (s * .17, -.90, .55), .030, "#e9dcb8", "#fffaf0"); B.cone("Head", (s * .165, -.895, .54), (s * .15, -.86, .66), .020, "#fff6df", "#fffaf0"); B.orb("Head", (s * .035, -1.062, .50), .020, "#3a2020", (1, .5, 1.3))
    eyes(B, "Head", .135, -.66, .71, .046, "#7a3d17", "#2a1c18")
    for i in range(46): # the mane stands up
        k = i / 45; y = -.62 + k * .95; z = .84 + .13 * math.sin(math.pi * min(1, k * 1.25)) - max(0, k - .7) * .3; h = .17 * math.sin(math.pi * (k * .85 + .13)); x = random.uniform(-.035, .035); B.cone("Head" if k < .22 else "Body", (x, y, z - .05), (x * 2.2, y + .07 + random.uniform(-.02, .03), z + h), .026, "#2b1d1a", random.choice(("#8f5a34", "#b47a45", "#5a3727")), 5)
    A, D, L, S = (hexc(c) for c in ("#7a5138", "#40291f", "#b98a62", "#d9917f"))
    def paint(v, n, b):
        c = mixc(A, D, (v.z - .62) * 2.6 + N(v, 5) * .35); c = mixc(c, L, (-n.z - .1) * .8 + N(v, 7) * .15); c = mixc(c, L, .5 if b == "Head" and v.y < -.72 and v.y > -.9 and v.z < .56 else 0)
        if v.y < -.985: c = S
        if b[-1] == "2" and v.z < .20: c = mixc(c, D, .9)
        streak = N(V((v.x * 3, v.y * .6, v.z * 3)), 14); return mixc(c, D if streak < 0 else L, max(0, abs(streak) - .2) * .7)
    B.build(.022, 16000, paint, .006)
def porcupine():
    B = Beast("porcupine"); B.bone("Body", (0, 0, .24)); B.bone("Head", (0, -.24, .24), "Body"); B.limb("Body", (0, .16, .24), (0, -.10, .25), .19, .19); B.limb("Head", (0, -.24, .25), (0, -.36, .20), .125, .08); B.limb("Head", (0, -.36, .19), (0, -.45, .165), .06, .042); legs(B, .11, -.14, .16, .15, .036, .035)
    for s in (-1, 1): B.ball("Head", (s * .10, -.24, .36), .042, .6)
    B.orb("Head", (0, -.495, .18), .028, "#2a1a1a"); eyes(B, "Head", .070, -.345, .275, .034, "#4a2a14")
    for i in range(330):
        t = random.uniform(-1.25, 1.25); k = random.uniform(-.55, 1); c = V((0, .02 + k * .20, .25)); d = V((math.sin(t), .55 + k * .65, math.cos(t) * 1.0)).normalized(); r = V((math.sin(t) * .17, .02 + k * .24, .25 + math.cos(t) * .17)); L = random.uniform(.17, .34) * (1.0 if k > -.2 else .6); m = r + d * L; q = r + d * L * .55; B.cone("Body", r, m, .0115, random.choice(("#3a2a26", "#e8d9b6", "#5a3f33")), random.choice(("#fff6df", "#3a2622", "#fff6df")), 4)
    A, D, L = hexc("#8a6248"), hexc("#4d3529"), hexc("#d8b48c"); B.build(.014, 9000, lambda v, n, b: mixc(mixc(A, D, (v.z - .24) * 4 + N(v, 12) * .4), L, (.75 if b == "Head" and v.z < .22 else 0) + max(0, -n.z) * .6), .003)
def elephant():
    B = Beast("elephant"); B.bone("Body", (0, .1, 1.0)); B.bone("Head", (0, -.55, 1.22), "Body"); B.bone("Tail", (0, .74, 1.1), "Body"); B.bone("EarL", (.27, -.62, 1.38), "Head"); B.bone("EarR", (-.27, -.62, 1.38), "Head")
    B.limb("Body", (0, .42, .98), (0, -.05, 1.02), .42, .46); B.limb("Body", (0, -.05, 1.02), (0, -.36, 1.08), .46, .39); B.limb("Head", (0, -.60, 1.32), (0, -.82, 1.26), .32, .27); B.ball("Head", (.11, -.68, 1.50), .20); B.ball("Head", (-.11, -.68, 1.50), .20)
    for s in (-1, 1): B.ball("Head", (s * .16, -.90, 1.14), .125)
    p = [(0, -1.02, 1.16), (0, -1.16, .96), (0, -1.22, .74), (0, -1.22, .52), (0, -1.27, .33), (0, -1.40, .23)]; rr = [.150, .120, .098, .082, .070, .060]
    for i in range(5): B.bone("Trunk%d" % (i + 1), p[i], "Trunk%d" % i if i else "Head"); B.limb("Trunk%d" % (i + 1), p[i], p[i + 1], rr[i], rr[i + 1])
    B.limb("Head", (0, -.90, 1.22), p[0], .20, .15); B.limb("Head", (0, -.82, 1.02), (0, -.95, .96), .10, .06); legs(B, .25, -.30, .46, .72, .125, .13, "#f3dfc6"); B.limb("Tail", (0, .80, 1.12), (0, .92, .74), .035, .022); B.ball("Tail", (0, .93, .68), .045)
    for s, b in ((1, "EarL"), (-1, "EarR")):
        for q, r in (((.40, -.50, 1.36), .13), ((.54, -.42, 1.26), .16), ((.56, -.40, 1.06), .15), ((.44, -.48, .96), .10), ((.36, -.54, 1.18), .12)): B.parts.append((b, V((s * q[0], q[1], q[2])), V((s * q[0] * 1.04, q[1] + .001, q[2] - .02)), r * .62, r * .62, 1.0))
        B.cone("Head", (s * .16, -.98, 1.08), (s * .20, -1.16, 1.02), .038, "#efe0bd", "#fffaf0", 8); 
    eyes(B, "Head", .235, -.86, 1.36, .058, "#6b3f1c")
    for i in range(16): t = random.uniform(-.9, .9); B.cone("Head", (t * .20, -.70 + random.uniform(-.10, .10), 1.655), (t * .42, -.78 + random.uniform(-.16, .10), 1.76), .010, "#6d6470", "#a58f86", 4)
    for i in range(26): # a garland of marigolds
        t = i / 26 * math.tau; c = V((math.sin(t) * .46, -.42 - .06 * math.cos(t) - .03, 1.10 + math.cos(t) * .44)); B.orb("Body", c, .052, ("#f29a24", "#f7c233", "#e2622a")[i % 3], (1, 1, 1))
    A, D, L, P = (hexc(c) for c in ("#8d8a96", "#5d5a6a", "#c0b8bb", "#e2a39a"))
    def paint(v, n, b):
        c = mixc(A, D, (.9 - v.z) * .5 + N(v, 3) * .4); c = mixc(c, L, max(0, n.z) * .35 + N(v, 6) * .12)
        if b.startswith("Ear") and n.y < -.1: c = mixc(c, P, .7)
        if b.startswith("Trunk") and n.y > .2: c = mixc(c, P, .35)
        if b.startswith("Trunk") or b[-1] == "1" or b[-1] == "2": c = mixc(c, D, .35 * max(0, math.sin(v.z * 95 + N(v, 5) * 2)) ** 6)
        if b == "Head" and v.y < -.75 and v.z > 1.2: c = mixc(c, P, .35 * max(0, N(v, 22)) * 2)
        return c
    B.build(.034, 20000, paint, .004, 7)
def hornbill():
    B = Beast("hornbill"); B.bone("Body", (0, 0, 0)); B.bone("Head", (0, -.20, .06), "Body"); B.bone("Tail", (0, .20, 0), "Body"); B.limb("Body", (0, .16, 0), (0, -.10, .0), .085, .125); B.limb("Head", (0, -.16, .03), (0, -.31, .11), .08, .07); B.ball("Head", (0, -.36, .13), .088)
    B.limb("Head", (0, -.42, .12), (0, -.60, .10), .050, .036, .75); B.limb("Head", (0, -.60, .10), (0, -.74, .04), .036, .012, .75); B.limb("Head", (0, -.40, .205), (0, -.55, .20), .045, .030, .8)
    eyes(B, "Head", .068, -.385, .155, .026, "#c33a22")
    for s, b in ((1, "WingL"), (-1, "WingR")):
        B.bone(b + "1", (s * .09, -.03, .05), "Body"); B.bone(b + "2", (s * .42, -.05, .05), b + "1"); B.limb(b + "1", (s * .09, -.05, .05), (s * .42, -.07, .05), .040, .026); B.limb(b + "2", (s * .42, -.07, .05), (s * .66, -.02, .05), .026, .014)
        for i in range(8): x = .10 + i * .042; B.sheet(b + "1", [(s * x, -.06, .052 + i * .001), (s * (x + .062), -.06, .053), (s * (x + .068), .27, .045), (s * (x + .03), .31, .042), (s * (x - .008), .27, .045)], "#23252f", "#4a4d5c" if i % 2 else "#f4efe2")
        for i in range(9): a = i / 8 * 1.25; d = V((s * math.cos(1.45 - a), math.sin(1.45 - a), 0)); o = V((s * (.42 + i * .027), -.05 + i * .004, .054)); q = V((-d.y, d.x, 0)) * .034; L = .30 + .10 * math.sin(a * 2); B.sheet(b + "2", [o - q, o + q, o + d * L * .8 + q, o + d * L, o + d * L * .8 - q], "#1d1f28", "#f4efe2" if i in (2, 3, 4) else "#3d4050")
    for i in range(7): a = (i - 3) * .13; d = V((math.sin(a), math.cos(a), 0)); q = V((d.y, -d.x, 0)) * .038; o = V((0, .18, .01 + i * .001)); B.sheet("Tail", [o - q * .6, o + q * .6, o + d * .46 + q, o + d * .52, o + d * .46 - q], "#f4efe2", "#1d1f28" if i % 2 else "#f4efe2")
    K, Wt, Y, O = (hexc(c) for c in ("#262833", "#f6f0e0", "#f3b92e", "#dd5a23"))
    def paint(v, n, b):
        if b == "Head" and v.y < -.425 or (b == "Head" and v.z > .185 and v.y < -.375): return mixc(Y, O, (v.z - .13) * 9 + N(v, 14) * .3 if v.z > .17 else (-.60 - v.y) * 7)
        if b == "Head": return mixc(Wt, hexc("#f3d37a"), .5 + N(v, 20)) if v.y > -.33 else K
        return mixc(K, Wt, (-n.z) * 1.6 - .2)
    B.build(.011, 9000, paint, 0, 5)
def bee():
    B = Beast("bee"); B.bone("Body", (0, 0, 0)); B.limb("Body", (0, .05, 0), (0, .13, -.012), .062, .046); B.ball("Body", (0, -.03, .01), .058); B.ball("Body", (0, -.105, .008), .050)
    for s in (-1, 1): B.orb("Body", (s * .034, -.138, .022), .026, "#231512"); B.orb("Body", (s * .038, -.157, .034), .008, "#ffffff"); B.cone("Body", (s * .010, -.150, .052), (s * .055, -.150, .070), .009, "#2a1712", n=5); B.cone("Body", (s * .014, -.13, .05), (s * .045, -.19, .105), .006, "#2a1712", n=5)
    B.cone("Body", (0, .16, -.018), (0, .235, -.03), .016, "#2a1712", "#0d0a0a", 6); Y, K, F = hexc("#f6b024"), hexc("#33201a"), hexc("#ffe39a"); B.build(.010, 1800, lambda v, n, b: (K if math.sin(v.y * 88 + .5) > .15 else Y) if v.y > .015 else (F if v.y > -.075 else Y), 0, 4)
if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["boar", "porcupine", "elephant", "hornbill", "bee"]
    for n in a: globals()[n]()
