"""Add raised 3D details to the painted, rigged adventurer: eyes, lids, brows, mouth,
buckles, buttons, chest badge, boot straps, a real cape with the gold emblem.
    blender -b --python detail.py -- painted.glb out.glb preview_prefix
Face shapes use the face pixels of draw_face.py; body shapes use pixels of the sheet views.
"""
import bpy, bmesh, sys, math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
SRC, DST, PREV = sys.argv[sys.argv.index("--") + 1:]
VIEWS = "/Users/nitishpradhan/Desktop/game/hero-model/views"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
body = max((o for o in bpy.context.scene.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
rig = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
rig.data.pose_position = "REST"
bpy.context.view_layer.update()
me = body.data
P = [body.matrix_world @ v.co for v in me.vertices]
lo = Vector([min(p[i] for p in P) for i in range(3)])
hi = Vector([max(p[i] for p in P) for i in range(3)])
H = hi.z - lo.z
top = [p for p in P if p.z > lo.z + 0.9 * H]
cx = (min(p.x for p in top) + max(p.x for p in top)) / 2

polys = [list(p.vertices) for p in me.polygons]
uv = me.uv_layers[0].data
face_polys = [list(p.vertices) for p in me.polygons if all(uv[l].uv.x < 1000 / 1640 - 1e-4 for l in p.loop_indices)]
BODY, FACE = BVHTree.FromPolygons(P, polys), BVHTree.FromPolygons(P, face_polys)

def sheet_box(name):
    img = bpy.data.images.load(f"{VIEWS}/{name}_rgba.png")
    W, Hh = img.size
    a = np.array(img.pixels[:], np.float32).reshape(Hh, W, 4)[::-1, :, 3]
    ys, xs = np.where(a > 0.9)
    return xs.min(), xs.max(), ys.min(), ys.max()
FB, BB = sheet_box("front"), sheet_box("back")

def surface(x, z, back=False, tree=None):
    """Point on the body seen straight from the front (or back) at world x, z."""
    o, d = Vector((x, 3 if back else -3, z)), Vector((0, -1 if back else 1, 0))
    for t in ([tree] if tree else []) + [BODY]:
        hit = t.ray_cast(o, d)[0]
        if hit:
            return hit
    return None

def face_xz(px, py):
    return cx + (px - 500) * 0.00012 * H, lo.z + (0.90 - (py - 500) * 0.00012) * H

def sheet_xz(u, v, back=False):
    x0, x1, y0, y1 = BB if back else FB
    s = H / (y1 - y0)
    x = (u - (x0 + x1) / 2) * s
    return (cx - x if back else cx + x), lo.z + (y1 - v) * s

def mat(name, hexa, rough=0.7, metal=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    c = [(int(hexa[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]
    b.inputs["Base Color"].default_value = (*c, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    return m
WHITE = mat("eye white", "f4ede6", 0.35)
IRIS = mat("iris", "8a4522", 0.25)
IRIS2 = mat("iris dark", "4e2410", 0.25)
BLACK = mat("pupil", "120806", 0.2)
GLINT = mat("glint", "ffffff", 0.1)
LASH = mat("lash", "1d0f0d", 1.0)
CREASE = mat("crease", "8a5542", 0.8)
LIP = mat("lip", "bd6e62", 0.45)
LIPD = mat("lip line", "7d3830", 0.6)
GOLD = mat("trim gold", "c9973f", 0.32, 0.65)
LEATHER = mat("strap leather", "4e2a19", 0.6)
RED = mat("cape red", "8a2524", 0.85)
CREAM = mat("button", "cdb795", 0.5)

made = []
def obj(name, verts, faces, m, smooth=True):
    d = bpy.data.meshes.new(name); d.from_pydata([tuple(v) for v in verts], [], faces); d.update()
    d.materials.append(m)
    for p in d.polygons:
        p.use_smooth = smooth
    o = bpy.data.objects.new(name, d); bpy.context.scene.collection.objects.link(o)
    made.append(o)
    return o

def patch(pts, m, off, dome=0.0, to=face_xz, back=False, tree=FACE, flat=False, base=None):
    """A filled shape laid on the body surface, raised by `off` (and `dome` in the middle), in H."""
    n, R = len(pts), 5
    mid = (sum(p[0] for p in pts) / n, sum(p[1] for p in pts) / n)
    ring = []
    for i in range(n):
        a, b = pts[i], pts[(i + 1) % n]
        ring += [a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)]
    n = len(ring)
    if flat:
        ys = [surface(*to(*q), back, tree) for q in ring + [mid]]
        ys = [p.y for p in ys if p]
        base = max(ys) if back else min(ys)
    V, F = [], []
    for r in range(R + 1):
        t = 1 - r / R                       # 1 = rim, 0 = middle
        for q in ([mid] if r == R else ring):
            x, z = to(mid[0] + (q[0] - mid[0]) * t, mid[1] + (q[1] - mid[1]) * t)
            y = base
            if y is None:
                h = surface(x, z, back, tree)
                y = h.y if h else 0
            up = (off + dome * (1 - t * t)) * H
            V.append(Vector((x, y + up if back else y - up, z)))
    for r in range(R - 1):
        for i in range(n):
            j = (i + 1) % n
            F.append((r * n + i, r * n + j, (r + 1) * n + j, (r + 1) * n + i))
    for i in range(n):
        F.append(((R - 1) * n + i, (R - 1) * n + (i + 1) % n, R * n))
    # keep the normals pointing out of the body
    nrm = (V[F[0][1]] - V[F[0][0]]).cross(V[F[0][3]] - V[F[0][0]])
    if (nrm.y < 0) == back:
        F = [f[::-1] for f in F]
    return obj("patch", V, F, m)

def circle(cxp, cyp, rx, ry=None, k=14):
    ry = ry or rx
    return [(cxp + rx * math.cos(2 * math.pi * i / k), cyp + ry * math.sin(2 * math.pi * i / k)) for i in range(k)]

def stroke(pts, radii, m, off, to=face_xz, back=False, tree=FACE, sides=8, points=None):
    """A tapered raised line that follows the body surface."""
    if points is None:
        points = []
        for i in range(len(pts) - 1):
            for k in range(6):
                t = k / 6
                points.append((pts[i][0] + (pts[i + 1][0] - pts[i][0]) * t, pts[i][1] + (pts[i + 1][1] - pts[i][1]) * t))
        points.append(pts[-1])
        C = []
        for q in points:
            x, z = to(*q)
            h = surface(x, z, back, tree)
            C.append(Vector((x, (h.y if h else 0) + (off * H if back else -off * H), z)))
    else:
        C = points
    R = np.interp(np.linspace(0, 1, len(C)), np.linspace(0, 1, len(radii)), radii) * H
    V, F = [], []
    for i, c in enumerate(C):
        t = (C[min(i + 1, len(C) - 1)] - C[max(i - 1, 0)]).normalized()
        a = t.orthogonal().normalized() if i == 0 else (a - t * a.dot(t)).normalized()
        b = t.cross(a)
        V += [c + (a * math.cos(2 * math.pi * k / sides) + b * math.sin(2 * math.pi * k / sides)) * R[i] for k in range(sides)]
    for i in range(len(C) - 1):
        for k in range(sides):
            j = (k + 1) % sides
            F.append((i * sides + k, i * sides + j, (i + 1) * sides + j, (i + 1) * sides + k))
    F.append(tuple(range(sides))[::-1]); F.append(tuple(range((len(C) - 1) * sides, len(C) * sides)))
    return obj("stroke", V, F, m)

# ---------------- face ----------------
for ex, s in ((320, 1), (692, -1)):
    X = lambda dx: ex + s * dx
    patch([(X(-88), 522), (X(-60), 490), (X(0), 476), (X(55), 486), (X(84), 512), (X(52), 552), (X(-10), 566), (X(-62), 550)], WHITE, 0.0008, 0.0012)
    patch(circle(ex, 521, 41, 44), IRIS, 0.0023, 0.0004)
    patch(circle(ex, 517, 30, 31), IRIS2, 0.0029, 0.0003)
    patch(circle(ex, 518, 15, 17), BLACK, 0.0035, 0.0003)
    patch(circle(ex - 15, 500, 10), GLINT, 0.0041, 0.0002)
    stroke([(X(-106), 520), (X(-62), 482), (X(0), 468), (X(58), 479), (X(94), 512)], [0.0003, 0.0010, 0.0012, 0.0010, 0.0003], LASH, 0.0032)
    stroke([(X(-60), 558), (X(0), 570), (X(52), 559)], [0.0002, 0.0006, 0.0002], CREASE, 0.0012)
    stroke([(X(-78), 456), (X(0), 444), (X(70), 463)], [0.0001, 0.0005, 0.0001], CREASE, 0.0006)     # lid fold
    stroke([(X(-122), 420), (X(-60), 404), (X(20), 418), (X(96), 452)], [0.0002, 0.0011, 0.0013, 0.0007], LASH, 0.0024)
stroke([(438, 788), (478, 783), (510, 789), (542, 783), (582, 788)], [0.0003, 0.0009, 0.0008, 0.0009, 0.0003], LIPD, 0.0014)
patch([(452, 794), (482, 796), (510, 794), (540, 796), (570, 794), (545, 818), (510, 826), (478, 818)], LIP, 0.0004, 0.0016)
stroke([(468, 842), (510, 848), (552, 842)], [0.0001, 0.0005, 0.0001], CREASE, 0.0006)

# ---------------- outfit (front sheet pixels) ----------------
S = dict(to=sheet_xz, tree=None)
def frame(u0, v0, u1, v1, r, off, cut=4, m=GOLD):
    loop = [(u0 + cut, v0), (u1 - cut, v0), (u1, v0 + cut), (u1, v1 - cut), (u1 - cut, v1), (u0 + cut, v1), (u0, v1 - cut), (u0, v0 + cut), (u0 + cut, v0)]
    mid = [surface(*sheet_xz((u0 + u1) / 2, v)) for v in (v0, (v0 + v1) / 2, v1)]
    if not any(mid):
        print("MISS frame", u0, v0); return
    y = min(p.y for p in mid if p) - off * H
    C = []
    for a, b in zip(loop, loop[1:]):
        for k in range(4):
            x, z = sheet_xz(a[0] + (b[0] - a[0]) * k / 4, a[1] + (b[1] - a[1]) * k / 4)
            C.append(Vector((x, y, z)))
    C.append(C[0])
    stroke(None, [r], m, off, points=C)

# belt buckle: gold frame, leather inside, prong
patch([(488, 387), (522, 387), (522, 417), (488, 417)], LEATHER, 0.002, flat=True, **S)
frame(486, 385, 524, 419, 0.0027, 0.006, 7)
stroke([(505, 402), (531, 402)], [0.0017, 0.0010], GOLD, 0.009, **S)
# gold buckles on straps, belt and bracers
for u0, v0, u1, v1 in ((432, 401, 446, 415), (569, 398, 583, 412)):
    frame(u0, v0, u1, v1, 0.0015, 0.004, 3)
# bracer straps sit on the forearm bones, wherever this pose puts the arms
for side in ("L", "R"):
    bn = rig.data.bones["LowerArm." + side]
    a, b = rig.matrix_world @ bn.head_local, rig.matrix_world @ bn.tail_local
    for t in (0.42, 0.80):
        q = a.lerp(b, t)
        pts = [surface(q.x + k * 0.005 * H, q.z) for k in range(-3, 4)]
        pts = [p + Vector((0, -0.0025 * H, 0)) for p in pts if p and abs(p.y - q.y) < 0.05 * H]
        if len(pts) < 3:
            print("MISS bracer", side, t); continue
        stroke(None, [0.0024], LEATHER, 0, points=pts)
        m = pts[len(pts) // 2] + Vector((0, -0.003 * H, 0))
        r = 0.006 * H
        stroke(None, [0.0012], GOLD, 0, points=[m + Vector((i * r, 0, j * r)) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))])
# shirt buttons and chest badge
for v in (262, 280):
    patch(circle(507, v, 3.5), CREAM, 0.001, 0.0025, **S)
patch([(539, 255), (562, 255), (561, 268), (550, 278), (540, 268)], GOLD, 0.003, 0.002, **S)
stroke([(550, 258), (550, 272)], [0.0009], LEATHER, 0.0062, **S)
for v in (338, 362):                                    # vest studs
    for u in (478, 536):
        patch(circle(u, v, 3), GOLD, 0.0015, 0.002, **S)
# boots: two straps each with a buckle, and the V on the knee cuff
for u, lean in ((413, -1), (599, 1)):
    for v, w in ((884, 23), (911, 27)):
        stroke([(u + lean * 3 - w, v - 2), (u + lean * 3, v + 1), (u + lean * 3 + w, v - 2)], [0.0032], LEATHER, 0.002, **S)
        frame(u + lean * 3 - 7, v - 6, u + lean * 3 + 7, v + 7, 0.0013, 0.0075, 3)
    stroke([(u - 25, 800), (u - 2, 830), (u, 838), (u + 2, 830), (u + 25, 800)], [0.0016, 0.0022, 0.0016], GOLD, 0.003, **S)

# ---------------- cape ----------------
def sheet_half(v):
    pts = ((232, 62), (300, 58), (380, 52), (450, 60), (520, 66), (580, 72), (640, 66), (672, 40))
    return float(np.interp(v, [p[0] for p in pts], [p[1] for p in pts]))
NU, NV, VTOP, VBOT = 24, 40, 236, 662
def deepest(x, z):
    ys = [h.y for dx in (-0.012, 0, 0.012) for dz in (-0.012, 0, 0.012) if (h := surface(x + dx * H, z + dz * H, True))]
    return max(ys) if ys else None
grid = np.zeros((NV + 1, NU + 1, 3))
for j in range(NV + 1):
    for i in range(NU + 1):
        a = i / NU * 2 - 1
        v = VTOP + (VBOT - VTOP) * j / NV
        if j == NV:
            v += (-22, 8, -6, 14, -16, 4, 18)[i % 7]        # torn hem
        x, z = sheet_xz(511 + a * sheet_half(v), v, True)
        y = deepest(x, z)
        grid[j, i] = (x, y if y is not None else -9, z)
Y = grid[:, :, 1]
for i in range(NU + 1):                                    # hangs: never goes back inwards as it falls
    for j in range(NV + 1):
        if Y[j, i] < -5:
            Y[j, i] = Y[j - 1, i] if j else np.median(Y[0][Y[0] > -5])
        if j > 8:
            Y[j, i] = max(Y[j, i], Y[j - 1, i])
for _ in range(14):
    S2 = Y.copy()
    S2[1:-1] = (Y[:-2] + Y[2:] + 2 * Y[1:-1]) / 4
    S2[:, 1:-1] = (S2[:, :-2] + S2[:, 2:] + 2 * S2[:, 1:-1]) / 4
    Y[:] = np.maximum(S2, Y - 0.0004 * H)
for j in range(NV + 1):
    for i in range(NU + 1):
        t, a = j / NV, i / NU * 2 - 1
        Y[j, i] += H * (0.008 + 0.014 * t + 0.010 * t * math.sin(a * 10.5) + 0.004 * t * math.sin(a * 23 + 1))
V = [Vector(grid[j, i]) for j in range(NV + 1) for i in range(NU + 1)]
F = [(j * (NU + 1) + i, (j + 1) * (NU + 1) + i, (j + 1) * (NU + 1) + i + 1, j * (NU + 1) + i + 1) for j in range(NV) for i in range(NU)]
cape = obj("cape", V, F, RED)
CAPE = BVHTree.FromPolygons(V, F)
def on_cape(q):
    x, z = sheet_xz(*q, True)
    h = CAPE.ray_cast(Vector((x, 3, z)), Vector((0, -1, 0)))[0]
    return Vector((x, (h.y if h else max(Y.ravel())) + 0.0035 * H, z))
def emblem(line, radii):
    pts = []
    for a, b in zip(line, line[1:]):
        pts += [on_cape((a[0] + (b[0] - a[0]) * k / 8, a[1] + (b[1] - a[1]) * k / 8)) for k in range(8)]
    pts.append(on_cape(line[-1]))
    stroke(None, radii, GOLD, 0, points=pts)
emblem([(503, 260), (503, 292), (503, 350)], [0.0012, 0.0030, 0.0003])          # sword
emblem([(488, 280), (503, 272), (518, 280)], [0.0006, 0.0018, 0.0006])
emblem([(503, 268), (482, 300), (503, 326), (524, 300), (503, 268)], [0.0018])   # diamond
for s in (-1, 1):                                                                # wings
    emblem([(503 + s * 14, 296), (503 + s * 40, 288), (503 + s * 30, 303), (503 + s * 44, 303), (503 + s * 20, 320)], [0.0021, 0.0015, 0.0004])

# ---------------- follow the skeleton ----------------
names = [g.name for g in body.vertex_groups]
kd = KDTree(len(P))
for i, p in enumerate(P):
    kd.insert(p, i)
kd.balance()
def weights(o):
    groups = {}
    def add(n, idx, w):
        if n not in groups:
            groups[n] = o.vertex_groups.new(name=n)
        groups[n].add([idx], w, "REPLACE")
    for v in o.data.vertices:
        if o is cape:                              # the cape hangs from the back, legs do not pull it
            h = (v.co.z - lo.z) / H
            stops = ((0.30, "Hips"), (0.58, "Hips"), (0.68, "Spine"), (0.79, "Chest"))
            if h <= stops[0][0] or h >= stops[-1][0]:
                add(stops[0 if h <= stops[0][0] else -1][1], v.index, 1)
            else:
                for (a, na), (b, nb) in zip(stops, stops[1:]):
                    if a <= h <= b:
                        t = (h - a) / (b - a)
                        if na == nb:
                            add(na, v.index, 1)
                        else:
                            add(na, v.index, 1 - t); add(nb, v.index, t)
                        break
        else:
            _, i, _ = kd.find(v.co)
            for g in me.vertices[i].groups:
                add(names[g.group], v.index, g.weight)
for o in made:
    weights(o)
    o.modifiers.new("arm", "ARMATURE").object = rig
    o.parent = rig
    o.matrix_parent_inverse = rig.matrix_world.inverted()
bpy.ops.object.select_all(action="DESELECT")
for o in made:
    o.select_set(True)
bpy.context.view_layer.objects.active = cape
bpy.ops.object.join()
cape.name = "details"
rig.data.pose_position = "POSE"
bpy.ops.export_scene.gltf(filepath=DST, export_format="GLB", export_animation_mode="NLA_TRACKS")
print("DETAILED", DST, "detail faces", len(cape.data.polygons))

# ---------------- pictures ----------------
rig.data.pose_position = "REST"
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 600, 900
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 0.6
sc.render.film_transparent = True
l = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); l.data.energy = 2.2
sc.collection.objects.link(l)
cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"
c = (lo + hi) / 2
def shot(n, deg, z=None, scale=None):
    t = math.radians(deg)
    cam.data.ortho_scale = scale or H * 1.12
    cam.location = (c[0] + 3 * math.sin(t), c[1] - 3 * math.cos(t), c[2] if z is None else z)
    cam.rotation_euler = (math.radians(90), 0, t)
    l.rotation_euler = (math.radians(50), 0, t + math.radians(30))
    sc.render.filepath = f"{PREV}_{n}.png"; bpy.ops.render.render(write_still=True)
for n, deg in (("front", 0), ("quarter", 40), ("side", 90), ("back", 180)):
    shot(n, deg)
for n, deg in (("face", 0), ("face40", 40)):
    shot(n, deg, lo.z + 0.895 * H, 0.17 * H)
shot("belt", 0, lo.z + 0.64 * H, 0.27 * H)
shot("boots", 20, lo.z + 0.12 * H, 0.27 * H)
shot("cape", 180, lo.z + 0.68 * H, 0.36 * H)
# a walking frame, to see that the parts follow the bones
rig.data.pose_position = "POSE"
act = bpy.data.actions.get("Walk")
if act:
    for t in (rig.animation_data.nla_tracks if rig.animation_data else []):
        t.mute = t.name != "Walk"
    rig.animation_data.action = None
    sc.frame_set(int(act.frame_range[0] + (act.frame_range[1] - act.frame_range[0]) * 0.25))
    shot("walk", 60)
    shot("walkback", 200)
