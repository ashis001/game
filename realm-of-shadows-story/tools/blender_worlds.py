"""Themed world props for Realm of Shadows (water / lava / crystal), modelled procedurally in Blender.

Run:  Blender -b -P tools/blender_worlds.py -- <out_root> <render_dir> [theme]
Exports <out_root>/<theme>/<name>.glb (one root mesh per file, named like the file) and renders a
contact sheet per theme to <render_dir>/themes_<theme>.png.
Conventions: metres, +Z up in Blender (glTF converts to +Y up), origin at the base centre on the ground.
Materials are plain Principled BSDF (base colour, metallic, roughness, emission) so Godot imports them as-is.
"""
import bpy, bmesh, math, sys, os, random
from mathutils import Vector, Matrix, Quaternion, noise

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT_ROOT = argv[0] if argv else "/tmp/themes"
RENDER_DIR = argv[1] if len(argv) > 1 else "/tmp"
ONLY = argv[2].split(",") if len(argv) > 2 else None

TAU = math.tau
Z = Vector((0, 0, 1))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


# ------------------------------------------------------------------ materials
def mat(name, base, metal=0.0, rough=0.5, emit=None, strength=0.0, coat=0.0, spec=None):
    m = bpy.data.materials.new(name)
    try:
        m.use_nodes = True
    except Exception:
        pass
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*base, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if coat:
        b.inputs["Coat Weight"].default_value = coat
    if spec is not None:
        b.inputs["Specular IOR Level"].default_value = spec
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = strength
    m.diffuse_color = (*base, 1)
    return m


# ------------------------------------------------------------------ bmesh helpers
def mtx(loc=(0, 0, 0), rot=None, scale=(1, 1, 1)):
    S = Matrix.Diagonal((*scale, 1))
    R = Matrix.Identity(4)
    if rot is not None:
        R = rot.to_matrix().to_4x4()
    return Matrix.Translation(Vector(loc)) @ R @ S


def to_obj(bm, mats, smooth=None, name="part"):
    if smooth is not None:
        for f in bm.faces:
            f.smooth = smooth
    me = bpy.data.meshes.new(name)
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    o = bpy.data.objects.new(name, me)
    scene.collection.objects.link(o)
    return o


def look_rot(direction):
    return Z.rotation_difference(Vector(direction).normalized())


def uvsphere(r, loc, m, seg=12, scale=(1, 1, 1), rot=None, smooth=True):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=max(4, seg // 2), radius=r)
    bmesh.ops.transform(bm, matrix=mtx(loc, rot, scale), verts=bm.verts)
    return to_obj(bm, [m], smooth)


def icosphere(r, loc, m, sub=1, scale=(1, 1, 1), jitter=0.0, rng=None, smooth=False):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    if jitter and rng:
        for v in bm.verts:
            v.co *= 1 + rng.uniform(-jitter, jitter)
    bmesh.ops.transform(bm, matrix=mtx(loc, None, scale), verts=bm.verts)
    return to_obj(bm, [m], smooth)


def box(size, loc, m, bev=0.0, rot=None, seg=2):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.transform(bm, matrix=mtx(loc, rot, size), verts=bm.verts)
    o = to_obj(bm, [m], False)
    if bev:
        md = o.modifiers.new("bev", "BEVEL")
        md.width = bev
        md.segments = seg
        md.limit_method = "ANGLE"
        md.harden_normals = True
        for p in o.data.polygons:
            p.use_smooth = True
    return o


def torus(R, r, loc, m, rot=None, seg=24, mseg=8):
    bm = bmesh.new()
    rings = []
    for i in range(seg):
        a = i * TAU / seg
        c = Vector((math.cos(a) * R, math.sin(a) * R, 0))
        d = Vector((math.cos(a), math.sin(a), 0))
        rings.append([bm.verts.new(c + d * math.cos(b * TAU / mseg) * r + Z * math.sin(b * TAU / mseg) * r) for b in range(mseg)])
    for i in range(seg):
        for k in range(mseg):
            bm.faces.new((rings[i][k], rings[(i + 1) % seg][k], rings[(i + 1) % seg][(k + 1) % mseg], rings[i][(k + 1) % mseg]))
    bmesh.ops.transform(bm, matrix=mtx(loc, rot), verts=bm.verts)
    return to_obj(bm, [m], True)


def tube(path, radii, mats, seg=10, smooth=True, cap0=True, cap1=True, rfn=None, mat_idx=None, twist=0.0):
    """Sweep a circle along a polyline (parallel-transport frames). radii per point."""
    path = [Vector(p) for p in path]
    n = len(path)
    bm = bmesh.new()
    T = [(path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized() for i in range(n)]
    ref = Z if abs(T[0].z) < 0.95 else Vector((1, 0, 0))
    N = T[0].cross(ref).normalized()
    rings = []
    for i in range(n):
        if i > 0:
            N = T[i - 1].rotation_difference(T[i]) @ N
            N = (N - T[i] * N.dot(T[i])).normalized()
        B = T[i].cross(N)
        ring = []
        for k in range(seg):
            a = k * TAU / seg + twist * i
            r = radii[i] * (rfn(i, k) if rfn else 1.0)
            ring.append(bm.verts.new(path[i] + (N * math.cos(a) + B * math.sin(a)) * r))
        rings.append(ring)
    for i in range(n - 1):
        for k in range(seg):
            f = bm.faces.new((rings[i][k], rings[i][(k + 1) % seg], rings[i + 1][(k + 1) % seg], rings[i + 1][k]))
            f.smooth = smooth
            if mat_idx:
                f.material_index = mat_idx(i, k)
    if cap0:
        f = bm.faces.new(list(reversed(rings[0])))
        f.smooth = smooth
        if mat_idx:
            f.material_index = mat_idx(0, 0)
    if cap1:
        tip = bm.verts.new(path[-1] + T[-1] * radii[-1] * 0.8)
        for k in range(seg):
            f = bm.faces.new((rings[-1][k], rings[-1][(k + 1) % seg], tip))
            f.smooth = smooth
            if mat_idx:
                f.material_index = mat_idx(n - 2, k)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return to_obj(bm, mats, None)


def lathe_bm(profile, seg=24, jitter=None):
    """profile: list of (r, z) from bottom to top. r==0 collapses to an axis vertex."""
    bm = bmesh.new()
    rows = []
    for (r, z) in profile:
        if r < 1e-6:
            rows.append([bm.verts.new((0, 0, z))])
        else:
            row = []
            for k in range(seg):
                a = k * TAU / seg
                p = Vector((math.cos(a) * r, math.sin(a) * r, z))
                if jitter:
                    p = jitter(p, k)
                row.append(bm.verts.new(p))
            rows.append(row)
    for i in range(len(rows) - 1):
        A, B = rows[i], rows[i + 1]
        for k in range(seg):
            if len(A) == 1 and len(B) == 1:
                continue
            if len(A) == 1:
                bm.faces.new((A[0], B[(k + 1) % seg], B[k]))
            elif len(B) == 1:
                bm.faces.new((A[k], A[(k + 1) % seg], B[0]))
            else:
                bm.faces.new((A[k], A[(k + 1) % seg], B[(k + 1) % seg], B[k]))
    if len(rows[0]) > 1:
        bm.faces.new(list(reversed(rows[0])))
    if len(rows[-1]) > 1:
        bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def grid_bm(fn, nu, nv, closed_u=False, bm=None):
    bm = bm or bmesh.new()
    cols = nu if closed_u else nu + 1
    V = [[bm.verts.new(fn(i / nu, j / nv)) for j in range(nv + 1)] for i in range(cols)]
    for i in range(nu):
        i2 = (i + 1) % cols
        for j in range(nv):
            try:
                bm.faces.new((V[i][j], V[i2][j], V[i2][j + 1], V[i][j + 1]))
            except ValueError:
                pass
    return bm


def subdivide(bm, cuts=2):
    bmesh.ops.subdivide_edges(bm, edges=list(bm.edges), cuts=cuts, use_grid_fill=True)


def veins(bm, idx, freq, width, recess, seed, only=None, freq2=None):
    """Tag faces lying on a noise 'ridge' with material idx and sink them slightly: glowing cracks."""
    off = Vector((seed * 7.13, seed * 3.71, seed * 5.37))
    val = {}
    for v in bm.verts:
        n = abs(noise.noise(v.co * freq + off))
        if freq2:
            n = min(n, abs(noise.noise(v.co * freq2 + off * 1.7)) * 1.3)
        val[v] = n
    marked = set()
    for f in bm.faces:
        if only and not only(f):
            continue
        if sum(val[v] for v in f.verts) / len(f.verts) < width:
            f.material_index = idx
            marked.update(f.verts)
    bm.normal_update()
    for v in marked:
        v.co -= v.normal * recess
    return len(marked)


def cracks(bm, m, rng, count, length, width, step=0.06, bias=None, bias_k=0.35, branch=0.5, filt=None, lift=0.006):
    """Glowing crack strips that crawl over the surface of `bm` (zig-zag random walks, with forks)."""
    from mathutils.bvhtree import BVHTree
    bm.normal_update()
    bvh = BVHTree.FromBMesh(bm)
    faces = [f for f in bm.faces if (filt is None or filt(f))]
    if not faces:
        return None
    wts = [f.calc_area() for f in faces]
    out = bmesh.new()

    def ribbon(pts, nrms, w):
        if len(pts) < 2:
            return
        n = len(pts)
        rows = []
        for i in range(n):
            t = i / (n - 1)
            tan = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)])
            if tan.length < 1e-7:
                tan = Vector((1, 0, 0))
            side = nrms[i].cross(tan.normalized()).normalized()
            wi = w * (0.25 + 0.75 * math.sin(math.pi * min(1.0, t * 1.1)) ** 0.6) + 0.002
            c = pts[i] + nrms[i] * lift
            rows.append((out.verts.new(c + side * wi / 2), out.verts.new(c + nrms[i] * lift * 0.6), out.verts.new(c - side * wi / 2)))
        for i in range(n - 1):
            a, b = rows[i], rows[i + 1]
            out.faces.new((a[0], a[1], b[1], b[0]))
            out.faces.new((a[1], a[2], b[2], b[1]))

    def walk(p, d, L, w, depth):
        pts, nrms = [], []
        steps = max(2, int(L / step))
        zig = 1
        for i in range(steps):
            loc, nrm, idx, dist = bvh.find_nearest(p)
            if loc is None:
                break
            pts.append(loc)
            nrms.append(nrm)
            d = d - nrm * d.dot(nrm)
            if bias is not None:
                b = Vector(bias) - nrm * Vector(bias).dot(nrm)
                d = d + b * bias_k
            if d.length < 1e-6:
                break
            d.normalize()
            zig = -zig
            side = nrm.cross(d)
            dd = (d + side * zig * rng.uniform(0.25, 0.7)).normalized()
            p = loc + dd * step
            if depth < 2 and i > 1 and rng.random() < branch / steps * 2:
                bd = (d + side * rng.choice((-1, 1)) * rng.uniform(0.8, 1.4)).normalized()
                walk(loc, bd, L * 0.45, w * 0.65, depth + 1)
        ribbon(pts, nrms, w)

    for c in range(count):
        f = rng.choices(faces, weights=wts)[0]
        p = f.calc_center_median()
        d = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1))).normalized()
        walk(p, d, length * rng.uniform(0.7, 1.2), width, 0)
    return to_obj(out, [m], False)


def rock_bm(r, scale, seed, sub=2, amp=0.22, freq=1.3, cut=0.0):
    """Displaced icosphere; verts below z=cut (relative) are flattened onto the cut plane."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    off = Vector((seed * 1.37, seed * 2.11, seed * 0.73))
    for v in bm.verts:
        d = v.co.normalized()
        n = noise.noise(d * freq + off) + 0.45 * noise.noise(d * freq * 2.7 + off * 1.3)
        v.co = d * r * (1 + amp * n)
        v.co.x *= scale[0]
        v.co.y *= scale[1]
        v.co.z *= scale[2]
    zmin = min(v.co.z for v in bm.verts)
    zc = zmin + (max(v.co.z for v in bm.verts) - zmin) * cut
    for v in bm.verts:
        if v.co.z < zc:
            v.co.z = zc
        v.co.z -= zc
    return bm


def crystal_bm(base, direction, length, radius, sides=6, tip=0.3, rng=None, two_tone=True, bury=0.15):
    """Faceted crystal: prism + pointed tip. Faces above the mid ring use material index 1."""
    rng = rng or random.Random(1)
    bm = bmesh.new()
    rot0 = rng.uniform(0, TAU)
    jit = [1 + rng.uniform(-0.15, 0.15) for _ in range(sides)]
    levels = [(-bury * length, 1.0), ((1 - tip) * 0.55 * length, 1.04), ((1 - tip) * length, 0.92)]
    rows = []
    for z, s in levels:
        rows.append([bm.verts.new((math.cos(rot0 + k * TAU / sides) * radius * s * jit[k],
                                   math.sin(rot0 + k * TAU / sides) * radius * s * jit[k], z)) for k in range(sides)])
    tipv = bm.verts.new((rng.uniform(-0.12, 0.12) * radius, rng.uniform(-0.12, 0.12) * radius, length))
    for i in range(len(rows) - 1):
        for k in range(sides):
            f = bm.faces.new((rows[i][k], rows[i][(k + 1) % sides], rows[i + 1][(k + 1) % sides], rows[i + 1][k]))
            f.material_index = 1 if (two_tone and i >= 1) else 0
    for k in range(sides):
        f = bm.faces.new((rows[-1][k], rows[-1][(k + 1) % sides], tipv))
        f.material_index = 1 if two_tone else 0
    bm.faces.new(list(reversed(rows[0])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.transform(bm, matrix=mtx(base, look_rot(direction)), verts=bm.verts)
    for f in bm.faces:
        f.smooth = False
    return bm


def crystal(base, direction, length, radius, mats, **kw):
    return to_obj(crystal_bm(base, direction, length, radius, **kw), mats, None)


def bezier(p0, p1, p2, p3, n):
    p0, p1, p2, p3 = map(Vector, (p0, p1, p2, p3))
    out = []
    for i in range(n):
        t = i / (n - 1)
        u = 1 - t
        out.append(p0 * u ** 3 + p1 * 3 * u * u * t + p2 * 3 * u * t * t + p3 * t ** 3)
    return out


def apply_mods(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    for md in list(o.modifiers):
        bpy.ops.object.modifier_apply(modifier=md.name)


def join(objs, name):
    for o in objs:
        apply_mods(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.object
    o.name = name
    o.data.name = name
    return o


def finish(objs, name, height, recenter=True, sink=0.0, rot_z=0.0):
    """Join, scale uniformly to `height`, put base centre at the origin, apply transforms."""
    o = join(objs, name)
    me = o.data
    if rot_z:
        me.transform(Matrix.Rotation(rot_z, 4, "Z"))
    zs = [v.co.z for v in me.vertices]
    zmin, zmax = min(zs), max(zs)
    s = height / (zmax - zmin) if height else 1.0
    if recenter:
        xs = [v.co.x for v in me.vertices]
        ys = [v.co.y for v in me.vertices]
        cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    else:
        cx = cy = 0.0
    me.transform(Matrix.Translation((-cx, -cy, -zmin)))
    me.transform(Matrix.Diagonal((s, s, s, 1)))
    me.transform(Matrix.Translation((0, 0, -sink * (height or 1.0))))
    me.update()
    return o


def tri_count(o):
    o.data.calc_loop_triangles()
    return len(o.data.loop_triangles)


def export(o, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True)


# ================================================================== WATER
W_TRUNK = mat("PalmTrunk", (0.55, 0.36, 0.2), 0.0, 0.75)
W_TRUNK_D = mat("PalmTrunkRing", (0.3, 0.18, 0.09), 0.0, 0.85)
W_FROND = mat("PalmFrond", (0.09, 0.42, 0.06), 0.0, 0.5)
W_FROND2 = mat("PalmFrondLight", (0.2, 0.58, 0.07), 0.0, 0.5)
W_RACHIS = mat("PalmRachis", (0.55, 0.6, 0.2), 0.0, 0.6)
W_COCO = mat("Coconut", (0.32, 0.18, 0.07), 0.0, 0.55, coat=0.2)
W_CORAL = mat("CoralOrange", (1.0, 0.42, 0.22), 0.0, 0.55)
W_CORAL_P = mat("CoralPink", (1.0, 0.36, 0.55), 0.0, 0.5)
W_CORAL_T = mat("CoralTip", (1.0, 0.75, 0.6), 0.0, 0.45, emit=(1.0, 0.55, 0.45), strength=0.35)
W_BRAIN = mat("BrainPurple", (0.48, 0.2, 0.72), 0.0, 0.5)
W_BRAIN_G = mat("BrainTeal", (0.08, 0.7, 0.68), 0.0, 0.45, emit=(0.05, 0.6, 0.6), strength=0.5)
W_SHELL = mat("ShellCream", (1.0, 0.88, 0.75), 0.0, 0.18, coat=1.0)
W_SHELL_P = mat("ShellPink", (1.0, 0.55, 0.6), 0.0, 0.18, coat=1.0)
W_STAR = mat("Starfish", (1.0, 0.42, 0.08), 0.0, 0.6)
W_STAR_B = mat("StarBump", (1.0, 0.78, 0.35), 0.0, 0.5)
W_KELP = mat("Kelp", (0.18, 0.55, 0.14), 0.0, 0.45)
W_KELP_D = mat("KelpStem", (0.28, 0.36, 0.1), 0.0, 0.6)
W_BLADDER = mat("KelpBladder", (0.7, 0.62, 0.18), 0.0, 0.35, coat=0.5)
W_ROCK = mat("SeaRock", (0.3, 0.37, 0.46), 0.0, 0.85)
W_MOSS = mat("SeaMoss", (0.12, 0.42, 0.2), 0.0, 0.8)
W_BARN = mat("Barnacle", (0.85, 0.82, 0.74), 0.0, 0.6)
W_BARN_D = mat("BarnacleHole", (0.08, 0.07, 0.07), 0.0, 0.8)
W_WOOD = mat("MastWood", (0.46, 0.29, 0.15), 0.0, 0.75)
W_WOOD_D = mat("MastWoodDark", (0.26, 0.16, 0.08), 0.0, 0.85)
W_WOOD_L = mat("MastSplinter", (0.78, 0.6, 0.38), 0.0, 0.7)
W_IRON = mat("MastIron", (0.18, 0.2, 0.22), 0.7, 0.45)
W_SAIL = mat("Sail", (0.74, 0.66, 0.5), 0.0, 0.85)
W_ROPE = mat("Rope", (0.72, 0.58, 0.36), 0.0, 0.85)


def build_palm():
    rng = random.Random(11)
    parts = []
    H, NR, n = 6.1, 13, 110
    path, radii = [], []
    for i in range(n):
        t = i / (n - 1)
        path.append((1.25 * t ** 1.9, 0.12 * math.sin(t * math.pi), H * t))
        fr = (t * NR) % 1.0
        r = (0.3 + (0.17 - 0.3) * t) * (0.86 + 0.2 * fr ** 2.2) + 0.28 * max(0.0, 1 - t * 9) ** 2
        radii.append(r)

    def ring_mat(i, k):
        return 1 if ((i / (n - 1)) * NR) % 1.0 > 0.82 else 0
    parts.append(tube(path, radii, [W_TRUNK, W_TRUNK_D], seg=12, mat_idx=ring_mat, cap1=False))
    C = Vector(path[-1])
    parts.append(uvsphere(0.27, C + Z * 0.02, W_TRUNK_D, 12, scale=(1, 1, 0.8)))
    # fibrous frond boots around the crown
    for k in range(9):
        a = k * TAU / 9
        d = Vector((math.cos(a), math.sin(a), 0.9)).normalized()
        parts.append(crystal(C - Z * 0.25 + Vector((math.cos(a), math.sin(a), 0)) * 0.12, d, 0.42, 0.07,
                             [W_TRUNK_D, W_TRUNK], sides=4, tip=0.6, rng=rng))
    # coconuts
    for k in range(5):
        a = k * TAU / 5 + 0.3
        parts.append(uvsphere(0.15, C + Vector((math.cos(a) * 0.24, math.sin(a) * 0.24, -0.3 - 0.06 * (k % 2))),
                              W_COCO, 12, scale=(1, 1, 1.12)))
    # fronds
    NF = 8
    for f in range(NF):
        az = f * TAU / NF + rng.uniform(-0.2, 0.2)
        kind = f % 3
        L = rng.uniform(3.3, 3.8) if kind else rng.uniform(2.6, 3.0)
        rise = (0.15, 0.32, 0.55)[kind] + rng.uniform(-0.06, 0.06)
        droop = (0.85, 0.8, 0.95)[kind] + rng.uniform(-0.08, 0.08)
        h = Vector((math.cos(az), math.sin(az), 0))
        pts = [C + h * (L * s) + Z * (L * (rise * s - droop * s ** 2.4)) + Z * 0.1 for s in [i / 15 for i in range(16)]]
        parts.append(tube(pts, [0.06 * (1 - i / 16) + 0.012 for i in range(16)], [W_RACHIS], seg=6))
        bm = bmesh.new()
        NL = 28
        for j in range(NL):
            s = 0.1 + 0.88 * j / (NL - 1)
            p = C + h * (L * s) + Z * (L * (rise * s - droop * s ** 2.4)) + Z * 0.1
            T = (h + Z * (rise - 2.4 * droop * s ** 1.4)).normalized()
            side0 = Z.cross(T).normalized()
            l = 1.05 * math.sin(math.pi * min(1.0, s * 1.05)) ** 0.55 + 0.12
            w = 0.075
            for sd in (-1, 1):
                side = side0 * sd
                tip = p + side * l * 0.72 + T * l * 0.3 - Z * l * 0.72
                m1 = p + side * l * 0.4 + T * l * 0.12 - Z * l * 0.2 + Z * 0.03
                m2 = m1 + T * w * 1.1
                tip2 = tip + T * 0.03
                a = bm.verts.new(p)
                b = bm.verts.new(p + T * w)
                vm1, vm2 = bm.verts.new(m1), bm.verts.new(m2)
                vt1, vt2 = bm.verts.new(tip), bm.verts.new(tip2)
                bm.faces.new((a, b, vm2, vm1))
                bm.faces.new((vm1, vm2, vt2, vt1))
        parts.append(to_obj(bm, [W_FROND if f % 2 else W_FROND2], True))
    return finish(parts, "palm_tree", 7.0, recenter=False)


def build_coral_branch():
    rng = random.Random(5)
    parts = []
    parts.append(to_obj(rock_bm(0.28, (1.1, 1, 0.45), 3, sub=2, amp=0.25, cut=0.35), [W_ROCK], False))

    def branch(p, d, L, r, depth):
        pts, rad = [p], [r]
        cur = Vector(p)
        dd = Vector(d).normalized()
        for i in range(1, 7):
            dd = (dd + Z * 0.12 + Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), 0)) * 0.12).normalized()
            cur = cur + dd * (L / 6)
            pts.append(cur.copy())
            rad.append(r * (1 - 0.22 * i / 6))
        m = [W_CORAL, W_CORAL, W_CORAL_P, W_CORAL_P][min(depth, 3)]
        parts.append(tube(pts, rad, [m], seg=9, cap0=(depth == 0), cap1=False))
        if depth:
            parts.append(uvsphere(rad[0] * 1.02, pts[0], m, 7))
        # little polyp bumps
        for i in (2, 4):
            q = Vector(pts[i]) + Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1))).normalized() * rad[i] * 0.9
            parts.append(uvsphere(rad[i] * 0.35, q, W_CORAL_T, 6))
        if depth >= 3:
            parts.append(uvsphere(rad[-1] * 1.25, pts[-1], W_CORAL_T, 10))
            return
        kids = 2 if depth < 2 else rng.choice((2, 3))
        for c in range(kids):
            a = rng.uniform(0, TAU)
            nd = (dd + Vector((math.cos(a), math.sin(a), 0)) * rng.uniform(0.5, 0.9)).normalized()
            branch(pts[-1], nd, L * rng.uniform(0.62, 0.78), rad[-1] * 0.97, depth + 1)

    for t in range(3):
        a = t * TAU / 3 + 0.4
        branch(Vector((math.cos(a) * 0.08, math.sin(a) * 0.08, 0.15)),
               Vector((math.cos(a) * 0.35, math.sin(a) * 0.35, 1)), rng.uniform(0.5, 0.65), 0.1, 0)
    return finish(parts, "coral_branch", 1.5)


def build_coral_brain():
    """Meandering ridges: a displaced purple dome over a slightly smaller teal core that shows in the grooves."""
    parts = []
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=5, radius=0.45)
    off = Vector((3.1, 1.7, 2.2))
    for v in bm.verts:
        d = v.co.normalized()
        g = math.sin(noise.noise(d * 1.25 + off) * 13.0 + d.z * 2.0)
        ridge = 1 - abs(g) ** 3          # broad rounded ridges, narrow grooves
        v.co = d * 0.45 * (0.86 + 0.14 * ridge + 0.015 * noise.noise(d * 3 + off))
        v.co.z *= 0.8
    for v in bm.verts:
        if v.co.z < -0.08:
            v.co.z = -0.08
    parts.append(to_obj(bm, [W_BRAIN], True))
    core = uvsphere(0.45 * 0.925, (0, 0, 0), W_BRAIN_G, 40, scale=(1, 1, 0.8))
    for v in core.data.vertices:
        v.co.z = max(v.co.z, -0.07)
    parts.append(core)
    parts.append(to_obj(rock_bm(0.4, (1.2, 1.15, 0.3), 8, sub=2, amp=0.2, cut=0.3), [W_ROCK], False))
    parts[-1].location.z = -0.15
    return finish(parts, "coral_brain", 0.8)


def build_seashell():
    parts = []
    R, SPREAD, HD, NR = 0.5, 0.95, 0.16, 11

    def rib(u, v):
        return 0.022 * v * abs(math.sin(u * NR * math.pi)) ** 0.7

    def pt(u, v, top):
        a = (u * 2 - 1) * SPREAD
        r = R * v
        dome = HD * 4 * v * (1 - v) ** 0.85 * max(0.0, math.cos((u * 2 - 1) * math.pi / 2)) ** 0.45
        z = dome if top else -0.45 * dome
        return Vector((math.sin(a) * r, math.cos(a) * r, z + rib(u, v) * (1 if top else 1)))
    bm = grid_bm(lambda u, v: pt(u, v, True), 44, 16)
    grid_bm(lambda u, v: pt(u, v, False), 44, 16, bm=bm)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        c = f.calc_center_median()
        rr = c.xy.length / R
        f.material_index = 1 if (int(rr * 7) % 2 == 1 and c.z > -0.001) else 0
    sh = to_obj(bm, [W_SHELL, W_SHELL_P], True)
    parts.append(sh)
    # hinge ears
    for sx in (-1, 1):
        parts.append(box((0.08, 0.07, 0.035), (sx * 0.045, 0.025, 0.0), W_SHELL, 0.012))
    o = join(parts, "seashell_tmp")
    o.data.transform(Matrix.Rotation(math.radians(62), 4, "X"))
    return finish([o], "seashell", 0.6, sink=0.02)


def build_starfish():
    rng = random.Random(4)
    parts = []
    RO, RI, H = 0.2, 0.065, 0.065

    def arm(a):
        return (0.5 + 0.5 * math.cos(5 * a)) ** 1.6

    def pt(u, v, top):
        a = u * TAU
        af = arm(a)
        Rr = RI + (RO - RI) * af
        r = Rr * v
        h = H * (0.45 + 0.55 * af) * (1 - v ** 2) ** 0.55 + 0.035 * v ** 3 * af
        z = h if top else (0.035 * v ** 3 * af if v > 0.999 else 0.0)
        if not top and v >= 0.999:
            z = 0.035 * af
        return Vector((math.cos(a) * r, math.sin(a) * r, z if top else z))
    bm = grid_bm(lambda u, v: pt(u, v, True), 80, 8, closed_u=True)
    grid_bm(lambda u, v: pt(u, v, False), 80, 8, closed_u=True, bm=bm)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    parts.append(to_obj(bm, [W_STAR], True))
    # bumps along each arm
    for k in range(5):
        a = k * TAU / 5
        for j in range(1, 7):
            v = j / 7.5
            Rr = RO
            r = Rr * v
            h = H * (1 - v ** 2) ** 0.55 + 0.035 * v ** 3
            for off in ((0,) if j % 2 else (-0.16, 0.16)):
                aa = a + off * (1 - v * 0.6)
                parts.append(uvsphere(0.013 * (1.2 - v * 0.6), (math.cos(aa) * r, math.sin(aa) * r, h + 0.002),
                                      W_STAR_B, 8))
    parts.append(uvsphere(0.02, (0, 0, H + 0.004), W_STAR_B, 8))
    return finish(parts, "starfish", None)


def build_kelp():
    rng = random.Random(9)
    parts = []
    stalks = [(2.2, 0.0), (1.85, 1.6), (1.5, 3.1), (1.2, 4.4), (1.65, 5.5)]
    for si, (h, az) in enumerate(stalks):
        base = Vector((math.cos(az) * 0.12, math.sin(az) * 0.12, 0))
        lean = Vector((math.cos(az), math.sin(az), 0)) * 0.12
        ph = rng.uniform(0, TAU)

        def P(z):
            return base + lean * z + Vector((0.13 * math.sin(z * 2.4 + ph), 0.09 * math.cos(z * 1.9 + ph), z))
        n = 18
        pts = [P(h * i / (n - 1)) for i in range(n)]
        parts.append(tube(pts, [0.03 - 0.015 * i / n for i in range(n)], [W_KELP_D], seg=6))
        z = 0.28
        side = 1
        while z < h - 0.15:
            p = P(z)
            ang = az + side * 1.4 + rng.uniform(-0.4, 0.4)
            out = Vector((math.cos(ang), math.sin(ang), 0))
            d = (out + Z * 1.1).normalized()
            nrm = d.cross(out.cross(Z)).normalized()
            wide = out.cross(Z).normalized()
            L = rng.uniform(0.42, 0.55)

            def leaf(u, v, p=p, d=d, wide=wide, nrm=nrm, L=L):
                w = 0.095 * math.sin(math.pi * min(1, u ** 0.7)) + 0.004
                c = p + d * (L * u) - nrm * (0.12 * u * u) + out * 0
                return c + wide * ((v * 2 - 1) * w) + nrm * (0.03 * math.sin(u * 16) * abs(v * 2 - 1))
            parts.append(to_obj(grid_bm(leaf, 10, 2), [W_KELP], True))
            parts.append(uvsphere(0.035, p + d * 0.02, W_BLADDER, 8, scale=(1, 1, 1.3)))
            z += rng.uniform(0.2, 0.26)
            side = -side
        # crown blade
        top = P(h)
        dtop = (P(h) - P(h - 0.1)).normalized()
        wide = dtop.cross(Z).normalized() if abs(dtop.z) < 0.99 else Vector((1, 0, 0))
        nrm = dtop.cross(wide).normalized()

        def crown(u, v):
            w = 0.075 * math.sin(math.pi * min(1, u ** 0.6)) + 0.003
            c = top + dtop * (0.45 * u) + nrm * (0.08 * u * u)
            return c + wide * ((v * 2 - 1) * w) + nrm * (0.025 * math.sin(u * 18) * abs(v * 2 - 1))
        parts.append(to_obj(grid_bm(crown, 10, 2), [W_KELP], True))
    # holdfast
    for k in range(7):
        a = k * TAU / 7
        pts = bezier((0, 0, 0.12), (math.cos(a) * 0.12, math.sin(a) * 0.12, 0.1),
                     (math.cos(a) * 0.22, math.sin(a) * 0.22, 0.02), (math.cos(a) * 0.3, math.sin(a) * 0.3, -0.02), 6)
        parts.append(tube(pts, [0.04, 0.035, 0.03, 0.025, 0.02, 0.015], [W_KELP_D], seg=6))
    parts.append(uvsphere(0.12, (0, 0, 0.06), W_KELP_D, 10, scale=(1.2, 1.2, 0.7)))
    return finish(parts, "kelp", 2.2, sink=0.0)


def build_sea_rock():
    rng = random.Random(21)
    parts = []
    bm = rock_bm(1.0, (1.25, 1.05, 1.0), 13, sub=3, amp=0.25, freq=1.2, cut=0.08)
    for f in bm.faces:
        n = f.normal
        if n.z > 0.62 or (n.z > 0.35 and noise.noise(f.calc_center_median() * 2.2) > 0.1):
            f.material_index = 1
    bm.normal_update()
    cand = [(f.calc_center_median(), f.normal.copy()) for f in bm.faces if -0.3 < f.normal.z < 0.45 and f.calc_center_median().z > 0.12]
    parts.append(to_obj(bm, [W_ROCK, W_MOSS], False))
    rng.shuffle(cand)
    for (c, n) in cand[:30]:
        s = rng.uniform(0.6, 1.3)
        bmb = lathe_bm([(0.065 * s, -0.02), (0.06 * s, 0.02 * s), (0.04 * s, 0.055 * s), (0.026 * s, 0.06 * s)], seg=8)
        bmesh.ops.transform(bmb, matrix=mtx(c, look_rot(n)), verts=bmb.verts)
        parts.append(to_obj(bmb, [W_BARN], False))
        parts.append(uvsphere(0.022 * s, c + n * 0.058 * s, W_BARN_D, 6, scale=(1, 1, 0.4), rot=look_rot(n)))
    for k in range(4):
        a = rng.uniform(0, TAU)
        parts.append(to_obj(rock_bm(rng.uniform(0.18, 0.3), (1.2, 1, 0.7), 30 + k, sub=1, amp=0.3),
                            [W_ROCK], False))
        parts[-1].location = (math.cos(a) * 1.35, math.sin(a) * 1.15, 0)
    return finish(parts, "sea_rock", 2.0)


def build_shipwreck_mast():
    rng = random.Random(33)
    parts = []
    lean = Vector((0.18, 0.08, 1)).normalized()
    top_h = 4.35
    n = 14
    pts = [lean * (top_h * i / (n - 1)) for i in range(n)]
    parts.append(tube(pts, [0.19 - 0.04 * i / n for i in range(n)], [W_WOOD], seg=12, cap1=False,
                      rfn=lambda i, k: 1 + 0.03 * math.sin(k * 2.1 + i)))
    TOP = pts[-1]
    q = look_rot(lean)
    # jagged broken top: splinters + fresh-wood cap
    parts.append(to_obj(lathe_bm([(0.15, 0), (0.0, 0.02)], seg=12), [W_WOOD_L], False))
    parts[-1].matrix_world = mtx(TOP, q)
    for k in range(9):
        a = k * TAU / 9 + rng.uniform(-0.15, 0.15)
        p = TOP + q @ Vector((math.cos(a) * 0.1, math.sin(a) * 0.1, -0.02))
        d = q @ Vector((math.cos(a) * 0.25, math.sin(a) * 0.25, 1)).normalized()
        parts.append(crystal(p, d, rng.uniform(0.15, 0.55), 0.05, [W_WOOD, W_WOOD_L], sides=4, tip=0.7, rng=rng))
    # iron bands
    for z in (0.7, 1.9, 3.0, 3.95):
        parts.append(torus(0.19 - 0.04 * z / top_h + 0.012, 0.028, lean * z, W_IRON, rot=q, seg=20, mseg=6))
        for k in range(6):
            a = k * TAU / 6
            parts.append(uvsphere(0.018, lean * z + q @ Vector((math.cos(a), math.sin(a), 0)) * (0.2 - 0.04 * z / top_h + 0.03),
                                  W_IRON, 6))
    # yard (cross spar), snapped on one side
    YC = lean * 3.45
    ydir = Vector((0.05, 1, -0.22)).normalized()
    ya, yb = YC - ydir * 1.5, YC + ydir * 0.95
    parts.append(tube([ya + (yb - ya) * (i / 6) for i in range(7)], [0.075, 0.085, 0.09, 0.09, 0.085, 0.08, 0.075],
                      [W_WOOD_D], seg=10))
    for k in range(5):
        a = k * TAU / 5
        parts.append(crystal(yb, (ydir + Vector((math.cos(a), 0, math.sin(a))) * 0.3).normalized(),
                             rng.uniform(0.1, 0.3), 0.035, [W_WOOD_D, W_WOOD_L], sides=4, tip=0.7, rng=rng))
    parts.append(torus(0.11, 0.03, YC, W_ROPE, rot=look_rot(lean), seg=14, mseg=6))
    # torn sail scrap hanging from the yard
    side = ydir.cross(Z).normalized()
    sw, sh = 1.75, 1.55

    def sail(u, v):
        tear = 0.35 * (noise.noise(Vector((u * 6.0, 1.3, 0.2))) + 0.5) * v ** 6 + 0.25 * u * v ** 4
        vv = v * (1 - tear)
        p = ya + ydir * (0.2 + u * sw) - Z * (vv * sh * (1 - 0.25 * u)) + Z * 0.02
        return p + side * (0.28 * math.sin(math.pi * u) * math.sin(math.pi * vv * 0.9) + 0.04 * math.sin(u * 13 + vv * 5) + 0.1)
    bm = grid_bm(sail, 14, 10)
    rng2 = random.Random(3)
    holes = [f for f in bm.faces if rng2.random() < 0.06 and f.calc_center_median().z < YC.z - 0.4]
    bmesh.ops.delete(bm, geom=holes, context="FACES")
    parts.append(to_obj(bm, [W_SAIL], True))
    # ropes to the deck
    for (a, b, sag) in ((ya + ydir * 0.1, Vector((-0.4, -1.35, 0.25)), 0.35), (yb, Vector((0.6, 1.1, 0.25)), 0.25),
                        (TOP - lean * 0.3, Vector((1.2, -0.3, 0.25)), 0.3)):
        m = 16
        rp = [a + (b - a) * (i / (m - 1)) - Z * sag * math.sin(math.pi * i / (m - 1)) for i in range(m)]
        parts.append(tube(rp, [0.025] * m, [W_ROPE], seg=6))
    # broken deck planks at the base
    for k in range(7):
        L = rng.uniform(1.1, 2.0)
        c = Vector((rng.uniform(-0.25, 0.25), (k - 3) * 0.29, 0.06 + 0.012 * (k % 3)))
        rot = Matrix.Rotation(rng.uniform(-0.08, 0.08), 4, "Z") @ Matrix.Rotation(rng.uniform(-0.05, 0.05), 4, "X")
        parts.append(box((L, 0.26, 0.08), c, W_WOOD if k % 2 else W_WOOD_D, 0.02, rot=rot.to_quaternion()))
        for sx in (-1, 1):
            parts.append(uvsphere(0.018, c + Vector((sx * (L / 2 - 0.1), 0, 0.045)), W_IRON, 6))
    for y in (-0.75, 0.75):
        parts.append(box((0.18, 2.1, 0.06), (0.55, y * 0.6 + 0.2, 0.0), W_WOOD_D, 0.02))
    # rope coil
    for i in range(3):
        parts.append(torus(0.2 - i * 0.02, 0.035, (-0.65, 0.45, 0.18 + i * 0.06), W_ROPE, seg=18, mseg=6))
    parts.append(box((0.5, 0.5, 0.42), (0.75, -0.55, 0.21), W_WOOD_D, 0.04,
                     rot=Quaternion(Z, 0.5)))
    for z in (0.08, 0.34):
        parts.append(box((0.53, 0.53, 0.05), (0.75, -0.55, z), W_IRON, 0.01, rot=Quaternion(Z, 0.5)))
    return finish(parts, "shipwreck_mast", 5.0, recenter=False, rot_z=math.radians(-80))


# ================================================================== LAVA
L_OBS = mat("Obsidian", (0.03, 0.025, 0.045), 0.0, 0.12, coat=0.7)
L_LAVA = mat("LavaGlow", (1.0, 0.25, 0.02), 0.0, 0.4, emit=(1.0, 0.22, 0.01), strength=2.2)
L_LAVA_HOT = mat("LavaHot", (1.0, 0.45, 0.08), 0.0, 0.3, emit=(1.0, 0.4, 0.05), strength=3.0)
L_BASALT = mat("Basalt", (0.13, 0.1, 0.1), 0.0, 0.85)
L_BASALT_L = mat("BasaltAsh", (0.24, 0.2, 0.19), 0.0, 0.9)
L_CHAR = mat("Charcoal", (0.07, 0.055, 0.05), 0.0, 0.8)
L_EMBER = mat("Ember", (1.0, 0.25, 0.02), 0.0, 0.5, emit=(1.0, 0.22, 0.01), strength=2.5)
L_MAGMA = mat("MagmaCrystal", (0.35, 0.02, 0.005), 0.0, 0.3, emit=(0.55, 0.025, 0.0), strength=1.0, spec=0.15)
L_MAGMA_T = mat("MagmaTip", (0.7, 0.1, 0.005), 0.0, 0.3, emit=(0.85, 0.16, 0.0), strength=1.0, spec=0.15)
L_BONE = mat("Bone", (0.9, 0.84, 0.7), 0.0, 0.55)
L_BONE_D = mat("BoneShade", (0.72, 0.64, 0.5), 0.0, 0.65)
L_SOCKET = mat("Socket", (0.06, 0.03, 0.02), 0.0, 0.8)


def faceted_rock(r, scale, seed, mats, sub=1, amp=0.25, cuts=2, cut=0.15, vein=None):
    bm = rock_bm(r, scale, seed, sub=sub, amp=amp, cut=cut)
    if cuts:
        subdivide(bm, cuts)
    if vein:
        veins(bm, 1, *vein, seed=seed)
    return to_obj(bm, mats, False)


def build_obsidian_spire():
    rng = random.Random(7)
    parts = []

    def shard(base, d, L, r, seed, sides=6):
        bm = bmesh.new()
        rot0 = rng.uniform(0, TAU)
        rows = []
        lv = [(-0.1, 1.0), (0.25, 0.92), (0.5, 0.78), (0.72, 0.58), (0.86, 0.38)]
        for (t, s) in lv:
            jit = [1 + rng.uniform(-0.18, 0.18) for _ in range(sides)]
            sh = Vector((rng.uniform(-0.06, 0.06), rng.uniform(-0.06, 0.06), 0)) * L * t
            rows.append([bm.verts.new(Vector((math.cos(rot0 + k * TAU / sides + t * 0.5) * r * s * jit[k],
                                              math.sin(rot0 + k * TAU / sides + t * 0.5) * r * s * jit[k], t * L)) + sh)
                         for k in range(sides)])
        tip = bm.verts.new((rng.uniform(-0.1, 0.1) * r, rng.uniform(-0.1, 0.1) * r, L))
        for i in range(len(rows) - 1):
            for k in range(sides):
                bm.faces.new((rows[i][k], rows[i][(k + 1) % sides], rows[i + 1][(k + 1) % sides], rows[i + 1][k]))
        for k in range(sides):
            bm.faces.new((rows[-1][k], rows[-1][(k + 1) % sides], tip))
        bm.faces.new(list(reversed(rows[0])))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.transform(bm, matrix=mtx(base, look_rot(d)), verts=bm.verts)
        cr = cracks(bm, L_LAVA, rng, 2 + int(L * 1.2), L * 0.75, 0.035 + 0.035 * r, step=0.07 + 0.04 * r, bias=Z, bias_k=0.5,
                    filt=lambda f: f.calc_center_median().z > 0.05)
        if cr:
            parts.append(cr)
        return to_obj(bm, [L_OBS], False)

    parts.append(shard((0, 0, 0), (0.06, 0.03, 1), 4.0, 0.55, 1, 7))
    for k, (L, r) in enumerate(((2.3, 0.33), (1.6, 0.27), (1.15, 0.22), (1.9, 0.3), (0.8, 0.18))):
        a = k * TAU / 5 + rng.uniform(-0.3, 0.3)
        base = Vector((math.cos(a) * 0.45, math.sin(a) * 0.45, 0))
        parts.append(shard(base, (math.cos(a) * 0.45, math.sin(a) * 0.45, 1), L, r, 10 + k, 5 + k % 2))
    for k in range(6):
        a = rng.uniform(0, TAU)
        parts.append(faceted_rock(rng.uniform(0.15, 0.28), (1.2, 1, 0.7), 40 + k, [L_BASALT], sub=1, cuts=0))
        parts[-1].location = (math.cos(a) * 0.95, math.sin(a) * 0.95, 0)
    return finish(parts, "obsidian_spire", 4.0)


def build_lava_boulder():
    rng = random.Random(3)
    parts = []
    bm = rock_bm(0.9, (1.2, 1.0, 0.95), 5, sub=3, amp=0.26, freq=1.2, cut=0.12)
    parts.append(cracks(bm, L_LAVA, rng, 9, 1.3, 0.07, step=0.07, branch=0.8, filt=lambda f: f.calc_center_median().z > 0.1))
    parts.append(to_obj(bm, [L_BASALT], False))
    for k in range(4):
        a = rng.uniform(0, TAU)
        parts.append(faceted_rock(rng.uniform(0.14, 0.24), (1.2, 1, 0.7), 60 + k, [L_BASALT_L], sub=1, cuts=0))
        parts[-1].location = (math.cos(a) * 1.15, math.sin(a) * 0.95, 0)
    return finish(parts, "lava_boulder", 1.5)


def build_charred_tree():
    rng = random.Random(17)
    parts = []

    def limb(pts, r0, r1, seg=10, ember=True, cap0=True):
        n = len(pts)
        rad = [r0 + (r1 - r0) * (i / (n - 1)) ** 0.8 for i in range(n)]
        off = Vector((rng.uniform(0, 50), rng.uniform(0, 50), 0))

        def mi(i, k):
            if ember and i >= n - 2:
                return 1
            c = Vector(pts[i]) + Vector((math.cos(k * TAU / seg), math.sin(k * TAU / seg), 0)) * 0.5
            return 0
        parts.append(tube(pts, rad, [L_CHAR, L_EMBER], seg=seg, mat_idx=mi, cap0=cap0,
                          rfn=lambda i, k: 1 + 0.08 * math.sin(k * 2.7 + i * 0.9)))

    def twisty(p0, d, L, n, curl, up=0.25):
        pts = [Vector(p0)]
        dd = Vector(d).normalized()
        a = rng.uniform(0, TAU)
        for i in range(1, n):
            a += curl
            dd = (dd + Vector((math.cos(a), math.sin(a), 0)) * 0.22 + Z * up * 0.3).normalized()
            pts.append(pts[-1] + dd * (L / (n - 1)))
        return pts

    trunk = twisty((0, 0, 0), (0.1, 0.05, 1), 3.4, 28, 0.28, up=0.4)
    limb(trunk, 0.36, 0.16, seg=14, ember=False)
    tb = bmesh.new()
    tb.from_mesh(parts[-1].data)
    parts.append(cracks(tb, L_EMBER, rng, 6, 1.4, 0.045, step=0.07, bias=Z, bias_k=0.4, filt=lambda f: f.calc_center_median().z > 0.4))
    tb.free()
    for k in range(6):
        a = k * TAU / 6 + 0.3
        rp = bezier((0, 0, 0.5), (math.cos(a) * 0.3, math.sin(a) * 0.3, 0.3),
                    (math.cos(a) * 0.6, math.sin(a) * 0.6, 0.05), (math.cos(a) * 0.95, math.sin(a) * 0.95, -0.05), 7)
        limb(rp, 0.15, 0.03, seg=7, ember=False)

    def grow(p, d, L, r, depth):
        pts = twisty(p, d, L, 9, rng.uniform(-0.7, 0.7), up=0.2)
        limb(pts, r, r * 0.35 if depth > 0 else 0.03, seg=8, ember=(depth == 0), cap0=True)
        if depth > 0:
            for c in range(2 if depth == 1 else rng.choice((2, 3))):
                t = rng.uniform(0.55, 1.0)
                q = pts[int(t * (len(pts) - 1))]
                a = rng.uniform(0, TAU)
                nd = (Vector(d) + Vector((math.cos(a), math.sin(a), 0)) * 0.9 + Z * 0.3).normalized()
                grow(q, nd, L * 0.6, r * 0.5, depth - 1)
            if depth == 1:
                parts.append(uvsphere(0.05, pts[-1], L_EMBER, 8))

    top = trunk[-1]
    for k in range(3):
        a = k * TAU / 3 + 0.5
        grow(top, (math.cos(a), math.sin(a), 0.9), 2.0, 0.14, 2)
    for t, a in ((0.45, 2.0), (0.62, 4.5)):
        q = trunk[int(t * (len(trunk) - 1))]
        grow(q, (math.cos(a), math.sin(a), 0.5), 1.3, 0.1, 1)
    return finish(parts, "charred_tree", 6.0, recenter=False)


def build_magma_crystal():
    rng = random.Random(25)
    parts = []
    bm = rock_bm(0.6, (1.25, 1.1, 0.55), 9, sub=2, amp=0.3, cut=0.3)
    parts.append(cracks(bm, L_LAVA, rng, 8, 0.6, 0.04, step=0.045, filt=lambda f: f.calc_center_median().z > 0.04))
    parts.append(to_obj(bm, [L_BASALT], False))
    spec = [(1.4, 0.2, (0.05, 0.02, 1), (0, 0)), (1.0, 0.15, (0.5, 0.1, 1), (0.2, 0.05)), (0.85, 0.14, (-0.45, 0.3, 1), (-0.18, 0.12)),
            (0.7, 0.12, (-0.2, -0.6, 1), (-0.05, -0.22)), (0.6, 0.11, (0.4, -0.6, 1), (0.18, -0.18)),
            (0.5, 0.07, (-0.9, -0.2, 1), (-0.35, -0.05)), (0.55, 0.075, (0.9, 0.5, 1), (0.36, 0.2)),
            (0.42, 0.06, (0.1, 0.9, 1), (0.05, 0.33)), (0.4, 0.06, (-0.3, -1.0, 1), (-0.1, -0.38))]
    for (L, r, d, (x, y)) in spec:
        parts.append(crystal((x, y, 0.22), d, L, r, [L_MAGMA, L_MAGMA_T], sides=6, tip=0.3, rng=rng))
    return finish(parts, "magma_crystal", 1.5)


def build_volcanic_vent():
    rng = random.Random(31)
    parts = []
    prof = [(1.3, 0.0), (1.18, 0.35), (0.98, 0.85), (0.78, 1.35), (0.62, 1.75), (0.55, 1.97), (0.47, 2.0),
            (0.4, 1.88), (0.33, 1.68), (0.0, 1.62)]
    off = Vector((2.0, 5.0, 1.0))

    def jit(p, k):
        d = Vector((p.x, p.y, 0)).normalized()
        n = noise.noise(p * 1.8 + off)
        return p + d * 0.1 * n + Z * 0.05 * noise.noise(p * 2.5 + off * 2)
    bm = lathe_bm(prof, seg=18, jitter=jit)
    subdivide(bm, 4)
    for f in bm.faces:
        c = f.calc_center_median()
        if c.xy.length < 0.41 and 1.4 < c.z < 1.92:
            f.material_index = 2 if c.z < 1.72 else 1
    parts.append(cracks(bm, L_LAVA, rng, 9, 1.5, 0.07, step=0.08, bias=-Z, bias_k=0.45, branch=0.7,
                        filt=lambda f: f.calc_center_median().z > 1.5 and f.calc_center_median().xy.length > 0.47))
    parts.append(to_obj(bm, [L_BASALT, L_LAVA, L_LAVA_HOT], False))
    parts.append(to_obj(lathe_bm([(0.36, 1.66), (0.25, 1.7), (0.0, 1.72)], seg=18), [L_LAVA_HOT], True))
    for k in range(8):
        a = k * TAU / 8 + rng.uniform(-0.2, 0.2)
        parts.append(faceted_rock(rng.uniform(0.16, 0.3), (1.2, 1, 0.75), 70 + k, [L_BASALT_L], sub=1, cuts=0))
        rr = rng.uniform(1.25, 1.5)
        parts[-1].location = (math.cos(a) * rr, math.sin(a) * rr, 0)
    for k in range(5):
        a = k * TAU / 5
        parts.append(faceted_rock(0.1, (1.2, 1, 0.8), 90 + k, [L_BASALT], sub=1, cuts=0))
        parts[-1].location = (math.cos(a) * 0.52, math.sin(a) * 0.52, 1.93)
    return finish(parts, "volcanic_vent", 2.0)


def bone(p0, p1, r, parts, m=L_BONE):
    p0, p1 = Vector(p0), Vector(p1)
    d = (p1 - p0).normalized()
    side = d.cross(Z if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized()
    n = 6
    pts = [p0 + (p1 - p0) * (i / (n - 1)) for i in range(n)]
    rad = [r * (1.25 - 0.5 * math.sin(math.pi * i / (n - 1))) for i in range(n)]
    parts.append(tube(pts, rad, [m], seg=8))
    for e in (p0, p1):
        for s in (-1, 1):
            parts.append(uvsphere(r * 1.05, e + side * s * r * 0.75, m, 8))


def skull(loc, rot_z, parts, tilt=0.0, s=1.0):
    q = Quaternion(Z, rot_z) @ Quaternion(Vector((1, 0, 0)), tilt)
    L = Vector(loc)

    def P(x, y, z):
        return L + q @ (Vector((x, y, z)) * s)
    parts.append(uvsphere(0.12 * s, P(0, 0.01, 0.02), L_BONE, 16, scale=(0.95, 1.12, 1.0), rot=q))
    parts.append(uvsphere(0.085 * s, P(0, -0.085, -0.04), L_BONE, 12, scale=(1.0, 0.85, 0.95), rot=q))
    parts.append(box((0.13 * s, 0.09 * s, 0.045 * s), P(0, -0.09, -0.1), L_BONE_D, 0.015 * s, rot=q))
    for sx in (-1, 1):
        parts.append(uvsphere(0.032 * s, P(sx * 0.045, -0.138, -0.018), L_SOCKET, 10, scale=(1, 0.45, 1.05), rot=q))
        parts.append(uvsphere(0.03 * s, P(sx * 0.047, -0.13, 0.022), L_BONE, 10, scale=(1.35, 0.8, 0.55), rot=q))
        parts.append(uvsphere(0.03 * s, P(sx * 0.085, -0.06, -0.05), L_BONE, 8, rot=q))   # cheekbones
    parts.append(uvsphere(0.016 * s, P(0, -0.155, -0.06), L_SOCKET, 8, scale=(1, 0.5, 1.4), rot=q))
    for k in range(6):
        x = (k - 2.5) * 0.017
        parts.append(box((0.013 * s, 0.012 * s, 0.022 * s), P(x, -0.152, -0.085), L_BONE, 0.003 * s, rot=q))


def build_bone_pile():
    rng = random.Random(13)
    parts = []
    off = Vector((1, 2, 3))
    bm = lathe_bm([(0.5, 0.0), (0.44, 0.07), (0.3, 0.15), (0.14, 0.2), (0.0, 0.21)], seg=20,
                  jitter=lambda p, k: p + Z * 0.03 * noise.noise(p * 4 + off))
    parts.append(to_obj(bm, [L_BASALT_L], True))
    for i in range(26):
        layer = i / 26
        rad = 0.42 * (1 - layer * 0.75)
        a = rng.uniform(0, TAU)
        c = Vector((math.cos(a) * rng.uniform(0, rad), math.sin(a) * rng.uniform(0, rad), 0.12 + layer * 0.42))
        b = rng.uniform(0, TAU)
        L = rng.uniform(0.26, 0.42)
        d = Vector((math.cos(b), math.sin(b), rng.uniform(-0.35, 0.35))).normalized()
        bone(c - d * L / 2, c + d * L / 2, rng.uniform(0.022, 0.03), parts, L_BONE if i % 3 else L_BONE_D)
    # a rib arc or two
    for k in range(4):
        a = 0.8 + k * 0.1
        pts = [Vector((0.25 + 0.04 * k, -0.15, 0.2)) + Vector((math.cos(t) * 0.2, 0, math.sin(t) * 0.18))
               for t in [math.pi * j / 8 for j in range(9)]]
        pts = [Matrix.Rotation(0.5, 3, "Z") @ (p + Vector((0, k * 0.06, 0))) for p in pts]
        parts.append(tube(pts, [0.014] * 9, [L_BONE], seg=6))
    skull((0.02, -0.05, 0.6), 0.2, parts, tilt=-0.15, s=1.15)
    skull((-0.32, -0.28, 0.27), -0.6, parts, tilt=0.2, s=1.0)
    skull((0.36, -0.2, 0.25), 0.8, parts, tilt=-0.4, s=0.95)
    return finish(parts, "bone_pile", 0.8)


# ================================================================== CRYSTAL
C_CYAN = mat("CrystalCyan", (0.02, 0.5, 0.9), 0.0, 0.15, emit=(0.0, 0.2, 0.6), strength=1.0, spec=0.15)
C_CYAN_T = mat("CrystalCyanTip", (0.15, 0.85, 1.0), 0.0, 0.12, emit=(0.0, 0.45, 0.85), strength=1.0, spec=0.15)
C_VIO = mat("CrystalViolet", (0.32, 0.08, 0.85), 0.0, 0.15, emit=(0.18, 0.02, 0.6), strength=1.0, spec=0.15)
C_VIO_T = mat("CrystalVioletTip", (0.62, 0.3, 1.0), 0.0, 0.12, emit=(0.4, 0.12, 0.9), strength=1.0, spec=0.15)
C_PINK = mat("CrystalPink", (0.9, 0.12, 0.55), 0.0, 0.15, emit=(0.55, 0.03, 0.3), strength=1.0, spec=0.15)
C_PINK_T = mat("CrystalPinkTip", (1.0, 0.4, 0.8), 0.0, 0.12, emit=(0.85, 0.18, 0.55), strength=1.0, spec=0.15)
C_STONE = mat("CaveStone", (0.27, 0.25, 0.36), 0.0, 0.85)
C_STONE_L = mat("CaveStoneLight", (0.42, 0.4, 0.52), 0.0, 0.8)
C_BARK = mat("CrystalBark", (0.36, 0.3, 0.48), 0.0, 0.6)
C_MOSS = mat("GlowMoss", (0.25, 0.7, 0.55), 0.0, 0.7, emit=(0.15, 0.6, 0.5), strength=0.4)
C_STEM = mat("MushStem", (0.92, 0.88, 0.78), 0.0, 0.55)
C_CAP = mat("MushCap", (0.32, 0.12, 0.62), 0.0, 0.4, coat=0.4)
C_GILL = mat("MushGill", (0.05, 0.85, 0.75), 0.0, 0.4, emit=(0.02, 0.8, 0.7), strength=1.8)
C_SPOT = mat("MushSpot", (0.2, 1.0, 0.85), 0.0, 0.3, emit=(0.1, 1.0, 0.8), strength=2.0)
C_RUNE = mat("RuneGlow", (0.1, 0.8, 1.0), 0.0, 0.3, emit=(0.05, 0.75, 1.0), strength=3.0)
C_PANEL = mat("RuneInset", (0.17, 0.16, 0.24), 0.0, 0.9)

PAIRS = [(C_CYAN, C_CYAN_T), (C_VIO, C_VIO_T), (C_PINK, C_PINK_T)]


def crystal_spray(center, items, rng, parts, palette=(0, 1)):
    for i, (L, r, d, (x, y)) in enumerate(items):
        pr = PAIRS[palette[i % len(palette)]]
        parts.append(crystal((center[0] + x, center[1] + y, center[2]), d, L, r, list(pr), sides=6, tip=0.28, rng=rng))


def build_crystal_cluster():
    rng = random.Random(41)
    parts = []
    parts.append(faceted_rock(0.85, (1.25, 1.1, 0.45), 12, [C_STONE, C_MOSS], sub=1, amp=0.3, cuts=2, cut=0.3,
                              vein=(1.8, 0.05, 0.0)))
    spec = [(2.0, 0.28, (0.05, 0.05, 1), (0, 0)), (1.45, 0.22, (0.55, 0.15, 1), (0.3, 0.05)),
            (1.3, 0.2, (-0.5, 0.35, 1), (-0.26, 0.15)), (1.0, 0.17, (-0.25, -0.65, 1), (-0.1, -0.3)),
            (0.85, 0.15, (0.55, -0.6, 1), (0.28, -0.25)), (0.65, 0.12, (-0.95, -0.25, 1), (-0.5, -0.1)),
            (0.75, 0.13, (0.95, 0.55, 1), (0.52, 0.25)), (0.55, 0.11, (0.15, 0.95, 1), (0.05, 0.42)),
            (0.45, 0.09, (-0.7, 0.8, 1), (-0.35, 0.38)), (0.4, 0.08, (0.2, -1.0, 1), (0.1, -0.45))]
    crystal_spray((0, 0, 0.28), spec, rng, parts)
    return finish(parts, "crystal_cluster", 2.0)


def build_crystal_tree():
    rng = random.Random(51)
    parts = []
    n = 16
    trunk = [Vector((0.25 * math.sin(t * 2.6), 0.18 * math.sin(t * 1.7 + 1), 3.3 * t)) for t in [i / (n - 1) for i in range(n)]]
    rad = [0.36 - 0.18 * (i / (n - 1)) + 0.2 * max(0, 1 - i / 3) ** 2 for i in range(n)]
    parts.append(tube(trunk, rad, [C_BARK], seg=12, twist=0.12, cap1=False,
                      rfn=lambda i, k: 1 + 0.12 * math.sin(k * 3 + i * 0.6)))
    for k in range(5):
        a = k * TAU / 5 + 0.4
        rp = bezier((0, 0, 0.5), (math.cos(a) * 0.35, math.sin(a) * 0.35, 0.35),
                    (math.cos(a) * 0.7, math.sin(a) * 0.7, 0.08), (math.cos(a) * 1.0, math.sin(a) * 1.0, -0.05), 7)
        parts.append(tube(rp, [0.16, 0.13, 0.1, 0.08, 0.06, 0.05, 0.03], [C_BARK], seg=8))
    top = trunk[-1]
    ends = []
    for k in range(5):
        a = k * TAU / 5 + rng.uniform(-0.2, 0.2)
        up = rng.uniform(0.6, 1.1)
        L = rng.uniform(1.4, 1.9)
        d = Vector((math.cos(a), math.sin(a), up)).normalized()
        start = trunk[-1 - (k % 3)]
        pts = bezier(start, start + Z * 0.6, start + d * L * 0.7 + Z * 0.2, start + d * L, 8)
        parts.append(tube(pts, [0.17 - 0.12 * i / 7 for i in range(8)], [C_BARK], seg=8))
        ends.append((pts[-1], d))
    ends.append((top + Z * 0.9, Z))
    parts.append(tube([top, top + Z * 0.5, top + Z * 0.95], [0.16, 0.12, 0.08], [C_BARK], seg=8))
    for idx, (e, d) in enumerate(ends):
        pr = PAIRS[(0, 1, 0, 2, 1, 0)[idx]]
        R = rng.uniform(0.38, 0.48) if idx < 5 else 0.5
        parts.append(icosphere(R, e, pr[0], sub=2, jitter=0.12, rng=rng, scale=(1, 1, 0.85)))
        for j in range(11):
            u = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-0.3, 1))).normalized()
            u = (u + d * 0.7).normalized()
            parts.append(crystal(e + u * R * 0.4, u, rng.uniform(0.6, 1.25), rng.uniform(0.1, 0.17),
                                 list(pr if j % 4 else PAIRS[(idx + 1) % 3]), sides=6, tip=0.3, rng=rng))
    # little crystals at the roots
    crystal_spray((0.75, -0.4, 0.0), [(0.4, 0.08, (0.3, -0.3, 1), (0, 0)), (0.28, 0.06, (0.6, 0.1, 1), (0.08, 0.05))], rng, parts)
    crystal_spray((-0.6, 0.6, 0.0), [(0.35, 0.07, (-0.3, 0.3, 1), (0, 0)), (0.22, 0.05, (-0.6, 0, 1), (-0.07, 0))], rng, parts, (1, 2))
    return finish(parts, "crystal_tree", 6.0, recenter=False)


def build_glow_mushroom():
    rng = random.Random(61)
    parts = []

    def mushroom(loc, H, RC, lean, parts, spots=10):
        loc = Vector(loc)
        n = 10
        stem = [loc + Vector((lean[0] * t * t, lean[1] * t * t, H * 0.86 * t)) for t in [i / (n - 1) for i in range(n)]]
        rs = RC * 0.2
        rad = [rs * (1.0 + 0.6 * max(0, 1 - i / 2.5) ** 2 - 0.15 * i / n) for i in range(n)]
        parts.append(tube(stem, rad, [C_STEM], seg=12, cap1=False))
        top = stem[-1]
        tq = look_rot(stem[-1] - stem[-2])
        # skirt ring on the stem
        if H > 1:
            ri = stem[int(n * 0.62)]
            bmr = lathe_bm([(rs * 0.95, 0.05), (rs * 1.55, -0.1), (rs * 1.6, -0.16), (rs * 0.95, -0.02)], seg=16)
            bmesh.ops.transform(bmr, matrix=mtx(ri, look_rot(stem[int(n * 0.62) + 1] - ri)), verts=bmr.verts)
            parts.append(to_obj(bmr, [C_STEM], True))
        capz = H * 0.17
        prof = [(RC * 1.0, -0.02 * RC), (RC * 1.04, 0.04 * RC), (RC * 0.95, capz * 0.55), (RC * 0.75, capz * 0.95),
                (RC * 0.45, capz * 1.25), (RC * 0.0, capz * 1.38)]
        bmc = lathe_bm(prof, seg=28)
        bmesh.ops.transform(bmc, matrix=mtx(top, tq), verts=bmc.verts)
        parts.append(to_obj(bmc, [C_CAP], True))
        # glowing underside
        under = [(RC * 0.98, -0.03 * RC), (RC * 0.6, -0.01 * RC + capz * 0.1), (rs * 1.05, capz * 0.25)]
        bmu = lathe_bm(under, seg=28)
        bmesh.ops.transform(bmu, matrix=mtx(top, tq), verts=bmu.verts)
        parts.append(to_obj(bmu, [C_GILL], True))
        # gills: thin radial fins below the cap
        if H > 1:
            for k in range(28):
                a = k * TAU / 28
                d = Vector((math.cos(a), math.sin(a), 0))
                mid = d * (rs + RC * 0.95) * 0.5 + Z * (-0.02 * RC)
                bq = tq @ Quaternion(Z, a)
                parts.append(box((RC * 0.95 - rs, 0.012, 0.05 * RC), top + tq @ mid, C_GILL, 0, rot=bq))
        # spots on the cap: sample the cap profile, sit each spot on the surface along its normal
        segs = [(Vector(prof[i]), Vector(prof[i + 1])) for i in range(2, len(prof) - 1)]
        for k in range(spots):
            a = rng.uniform(0, TAU) if k else 0.0
            si = rng.randrange(len(segs)) if k else len(segs) - 1
            p0, p1 = segs[si]
            t = rng.uniform(0.15, 0.85) if k else 1.0
            rz = p0.lerp(p1, t)
            tan = (p1 - p0).normalized()
            n2 = Vector((-tan.y, tan.x))        # outward normal in (r, z)
            if n2.y < 0:
                n2 = -n2
            nrm = Vector((math.cos(a) * n2.x, math.sin(a) * n2.x, n2.y)).normalized()
            pos = Vector((math.cos(a) * rz.x, math.sin(a) * rz.x, rz.y))
            sr = RC * rng.uniform(0.07, 0.12)
            parts.append(uvsphere(sr, top + tq @ (pos + nrm * sr * 0.05), C_SPOT, 10, scale=(1, 1, 0.3),
                                  rot=tq @ look_rot(nrm)))

    mushroom((0, 0, 0), 2.5, 1.05, (0.25, 0.1), parts, spots=16)
    mushroom((0.85, -0.45, 0), 0.75, 0.32, (0.12, -0.05), parts, spots=5)
    mushroom((-0.7, -0.55, 0), 0.5, 0.22, (-0.08, -0.04), parts, spots=4)
    mushroom((-0.45, 0.75, 0), 0.62, 0.26, (-0.05, 0.08), parts, spots=4)
    for k in range(3):
        a = rng.uniform(0, TAU)
        parts.append(faceted_rock(rng.uniform(0.12, 0.2), (1.2, 1, 0.7), 80 + k, [C_STONE], sub=1, cuts=0))
        parts[-1].location = (math.cos(a) * 0.7, math.sin(a) * 0.7, 0)
    return finish(parts, "glow_mushroom", 2.5, recenter=False)


def build_crystal_shard_small():
    rng = random.Random(71)
    parts = []
    parts.append(faceted_rock(0.24, (1.25, 1.05, 0.45), 17, [C_STONE], sub=1, amp=0.3, cuts=0, cut=0.3))
    spec = [(0.6, 0.085, (0.1, 0.05, 1), (0, 0)), (0.42, 0.07, (0.6, 0.2, 1), (0.1, 0.03)),
            (0.34, 0.06, (-0.6, 0.35, 1), (-0.09, 0.05)), (0.26, 0.05, (-0.1, -0.8, 1), (-0.02, -0.1)),
            (0.2, 0.04, (0.7, -0.6, 1), (0.1, -0.08))]
    crystal_spray((0, 0, 0.08), spec, rng, parts, palette=(1, 0))
    return finish(parts, "crystal_shard_small", 0.6)


GLYPHS = [
    [(1, 0, 1, 2), (0, 2, 1, 1.2), (2, 2, 1, 1.2), (0.4, 0.5, 1.6, 0.5)],
    [(0, 0, 2, 2), (0, 2, 2, 0), (1, 0, 1, 2)],
    [(0, 0, 0, 2), (0, 2, 2, 1.2), (2, 1.2, 0, 0.6)],
    [(1, 0, 2, 1), (2, 1, 1, 2), (1, 2, 0, 1), (0, 1, 1, 0), (1, 0.6, 1, 1.4)],
    [(0.2, 0, 0.2, 2), (1.8, 0, 1.8, 2), (0.2, 1, 1.8, 1), (0.2, 2, 1.8, 2)],
]


def build_rune_monolith():
    rng = random.Random(81)
    parts = []
    D = 0.5
    # tapered slab with a pointed top (profile in XZ, extruded along Y)
    prof = [(-0.65, 0.25), (0.65, 0.25), (0.58, 2.95), (0.3, 3.4), (-0.28, 3.42), (-0.56, 2.98)]
    bm = bmesh.new()
    fv = [bm.verts.new((x, -D / 2, z)) for x, z in prof]
    bv = [bm.verts.new((x, D / 2, z)) for x, z in prof]
    bm.faces.new(fv)
    bm.faces.new(list(reversed(bv)))
    for i in range(len(prof)):
        j = (i + 1) % len(prof)
        bm.faces.new((fv[j], fv[i], bv[i], bv[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    slab = to_obj(bm, [C_STONE_L], False)
    md = slab.modifiers.new("bev", "BEVEL")
    md.width = 0.05
    md.segments = 2
    md.harden_normals = True
    for p in slab.data.polygons:
        p.use_smooth = True
    parts.append(slab)
    # carved inset panels front and back
    for sy in (-1, 1):
        parts.append(box((0.78, 0.04, 2.45), (0, sy * (D / 2), 1.62), C_PANEL, 0.01))
    # plinth (two tiers)
    parts.append(box((1.75, 0.95, 0.18), (0, 0, 0.09), C_STONE, 0.04))
    parts.append(box((1.5, 0.75, 0.12), (0, 0, 0.22), C_STONE, 0.03))
    # runes
    w = 0.045
    for sy in (-1, 1):
        y = sy * (D / 2 + 0.018)
        for gi in range(4):
            g = GLYPHS[(gi + (0 if sy < 0 else 2)) % len(GLYPHS)]
            cx, cz, s = 0.0, 0.62 + gi * 0.6, 0.2
            for (x0, z0, x1, z1) in g:
                a = Vector((cx + (x0 - 1) * s, 0, cz + z0 * s))
                b = Vector((cx + (x1 - 1) * s, 0, cz + z1 * s))
                L = (b - a).length + w
                ang = math.atan2(b.z - a.z, b.x - a.x)
                mid = (a + b) / 2
                parts.append(box((L, 0.02, w), (mid.x, y, mid.z), C_RUNE, 0, rot=Quaternion(Vector((0, 1, 0)), -ang)))
        # side borders of the panel
        for sx in (-1, 1):
            parts.append(box((0.025, 0.02, 2.3), (sx * 0.33, y, 1.62), C_RUNE))
        parts.append(uvsphere(0.07, (0, y - sy * 0.005, 3.08), C_RUNE, 12, scale=(1, 0.3, 1)))
    # moss + rubble
    for k in range(5):
        a = rng.uniform(0, TAU)
        parts.append(faceted_rock(rng.uniform(0.1, 0.18), (1.2, 1, 0.7), 85 + k, [C_STONE], sub=1, cuts=0))
        parts[-1].location = (math.cos(a) * 1.0, math.sin(a) * 0.7, 0)
    for (x, z) in ((-0.3, 3.35), (0.15, 3.38)):
        parts.append(icosphere(0.13, (x, 0, z), C_MOSS, sub=1, scale=(1.6, 2.2, 0.5), jitter=0.15, rng=rng))
    return finish(parts, "rune_monolith", 3.5)


# ================================================================== driver
THEMES = {
    "water": [build_palm, build_coral_branch, build_coral_brain, build_seashell, build_starfish, build_kelp,
              build_sea_rock, build_shipwreck_mast],
    "lava": [build_obsidian_spire, build_lava_boulder, build_charred_tree, build_magma_crystal, build_volcanic_vent,
             build_bone_pile],
    "crystal": [build_crystal_cluster, build_crystal_tree, build_glow_mushroom, build_crystal_shard_small,
                build_rune_monolith],
}
FLOOR = {"water": (0.4, 0.36, 0.29), "lava": (0.11, 0.095, 0.09), "crystal": (0.15, 0.15, 0.2)}
SKY = {"water": (0.32, 0.45, 0.6), "lava": (0.12, 0.07, 0.06), "crystal": (0.08, 0.08, 0.14)}


def clear_objects():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for me in list(bpy.data.meshes):
        if me.users == 0:
            bpy.data.meshes.remove(me)


def setup_render():
    scene.render.engine = "CYCLES"
    try:
        prefs = bpy.context.preferences.addons["cycles"].preferences
        prefs.compute_device_type = "METAL"
        prefs.get_devices()
        for d in prefs.devices:
            d.use = True
        scene.cycles.device = "GPU"
    except Exception:
        pass
    scene.cycles.samples = 80
    try:
        scene.cycles.use_denoising = True
    except Exception:
        pass
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 900
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Punchy"


def layout_and_render(theme, objs):
    """Tall props in a back row, small ones in a closer front row; camera fits the back row."""
    info = []
    for o in objs:
        vs = [v.co for v in o.data.vertices]
        w = max(v.x for v in vs) - min(v.x for v in vs)
        h = max(v.z for v in vs)
        cx = (max(v.x for v in vs) + min(v.x for v in vs)) / 2
        info.append((o, w, h, cx))
    back = [i for i in info if i[2] >= 2.4]
    front = [i for i in info if i[2] < 2.4]

    def row(items, y, gap):
        total = sum(i[1] for i in items) + gap * (len(items) - 1)
        x = -total / 2
        for (o, w, h, cx) in items:
            o.location = (x + w / 2 - cx, y, 0)
            x += w + gap
        return total
    wb = row(back, 2.0, 0.8)
    maxh = max(i[2] for i in back) if back else 2
    wf = row(front, -2.6 if back else 0, 0.7)
    width = max(wb, wf + 2.0)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    scene.collection.objects.link(cam)
    cam.data.lens = 40
    scene.camera = cam
    corners = []
    for (o, w, h, cx) in info:
        vs = o.data.vertices
        for i in range(0, len(vs), 5):
            corners.append(vs[i].co + Vector(o.location))
    look = Vector((0, 0.2, maxh * 0.34))
    dirv = Vector((0, -0.93, 0.47)).normalized()
    cam.rotation_euler = (-dirv).to_track_quat("-Z", "Y").to_euler()
    dist = 3.0
    from bpy_extras.object_utils import world_to_camera_view
    for it in range(200):
        cam.location = look + dirv * dist
        bpy.context.view_layer.update()
        pr = [world_to_camera_view(scene, cam, c) for c in corners]
        if all(0.03 < p.x < 0.97 and 0.04 < p.y < 0.96 and p.z > 0 for p in pr):
            break
        dist *= 1.04
    # recentre with lens shift, then tighten so the props fill ~92% of the frame
    for it in range(6):
        bpy.context.view_layer.update()
        pr = [world_to_camera_view(scene, cam, c) for c in corners]
        x0, x1 = min(p.x for p in pr), max(p.x for p in pr)
        y0, y1 = min(p.y for p in pr), max(p.y for p in pr)
        cam.data.shift_x += ((x0 + x1) / 2 - 0.5)
        cam.data.shift_y += ((y0 + y1) / 2 - 0.5) * (900 / 1600)
        fill = max((x1 - x0) / 0.92, (y1 - y0) / 0.9)
        dist *= 1 + (fill - 1) * 0.9
        cam.location = look + dirv * dist
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0))
    fl = bpy.context.object
    fl.data.materials.append(mat("Floor_" + theme, FLOOR[theme], 0.0, 0.75))
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = 3.0 if theme == "water" else 2.2
    sun.data.angle = math.radians(6)
    sun.data.color = (1.0, 0.93, 0.82)
    sun.rotation_euler = (math.radians(48), 0, math.radians(-35))
    scene.collection.objects.link(sun)
    for loc, en, col in (((dist * 0.6, -dist * 0.5, dist * 0.5), 260, (0.7, 0.8, 1.0)),
                         ((-dist * 0.4, dist * 0.5, dist * 0.4), 220, (1.0, 0.85, 0.7))):
        L = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA"))
        L.data.energy = en * 0.5 * (dist / 6) ** 2
        L.data.size = dist * 0.5
        L.data.color = col
        L.location = loc
        L.rotation_euler = (look - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(L)
    world = bpy.data.worlds.new("w_" + theme)
    scene.world = world
    try:
        world.use_nodes = True
    except Exception:
        pass
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (*SKY[theme], 1)
    bg.inputs[1].default_value = 0.3
    scene.render.filepath = os.path.join(RENDER_DIR, "themes_%s.png" % theme)
    bpy.ops.render.render(write_still=True)


setup_render()
report = []
for theme, builders in THEMES.items():
    if ONLY and theme not in ONLY:
        continue
    clear_objects()
    objs = []
    for b in builders:
        o = b()
        o.location = (0, 0, 0)
        path = os.path.join(OUT_ROOT, theme, o.name + ".glb")
        export(o, path)
        vs = [v.co for v in o.data.vertices]
        dims = (max(v.x for v in vs) - min(v.x for v in vs), max(v.y for v in vs) - min(v.y for v in vs), max(v.z for v in vs) - min(v.z for v in vs))
        report.append("%s/%s tris=%d size=%.2fx%.2fx%.2f mats=%d" % (theme, o.name, tri_count(o), *dims, len(o.data.materials)))
        objs.append(o)
    solo = os.environ.get("SOLO")
    if solo:   # debug: render only some props (close-up check)
        keep = solo.split(",")
        for o in objs:
            if o.name not in keep:
                bpy.data.objects.remove(o, do_unlink=True)
        objs = [o for o in bpy.data.objects if o.name in keep]
    layout_and_render(theme, objs)
print("\n".join(report))
print("DONE")
