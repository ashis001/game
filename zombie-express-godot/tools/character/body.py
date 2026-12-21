"""Builds one dressed, rigged body: a list of mesh parts plus the Mixamo-named armature."""
import bpy, bmesh, glob, importlib, os, re
import numpy as np
P = "bl_ext.blender_org.mpfb"


def services():
    if P not in bpy.context.preferences.addons: bpy.ops.preferences.addon_enable(module=P)
    g = lambda n, c: getattr(importlib.import_module(f"{P}.services.{n}"), c)
    return g("humanservice", "HumanService"), g("targetservice", "TargetService"), g("locationservice", "LocationService")


def reset():
    for c in (bpy.data.objects, bpy.data.meshes, bpy.data.armatures, bpy.data.materials, bpy.data.actions, bpy.data.images, bpy.data.lights, bpy.data.cameras, bpy.data.curves):
        for x in list(c): c.remove(x)


def mhmat(path):
    """diffuse / normal texture paths from a MakeHuman material file."""
    out = {}
    for line in open(path, errors="ignore"):
        m = re.match(r"\s*(diffuseTexture|normalmapTexture)\s+(.+?)\s*$", line)
        if m:
            p = os.path.join(os.path.dirname(path), m.group(2))
            if os.path.exists(p): out[m.group(1)[:6]] = p
    return out


def find(packs, kind, name, ext):
    hits = sorted(glob.glob(os.path.join(packs, kind, name, "*" + ext)))
    if not hits: raise FileNotFoundError(f"{kind}/{name}/*{ext}")
    return hits[0]


def settle(ob):
    """Apply everything except the armature, so masks really remove hidden skin."""
    bpy.ops.object.select_all(action='DESELECT'); ob.hide_set(False); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    if ob.data.shape_keys: bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
    for m in list(ob.modifiers):
        if m.type == 'ARMATURE': continue
        if m.type == 'SUBSURF': ob.modifiers.remove(m); continue
        bpy.ops.object.modifier_apply(modifier=m.name)


def tris(ob): return sum(len(p.vertices) - 2 for p in ob.data.polygons)


def build(name, d, packs):
    HS, TS, LS = services()
    mac = TS.get_default_macro_info_dict(); mac.update(proportions=.5); mac.update(d["macro"]); mac["race"] = {"asian": 0, "caucasian": 1, "african": 0}
    body = HS.create_human(macro_detail_dict=mac)
    face = dict(d["face"]); face["expression/units/caucasian/mouth-open"] = d.get("jaw", .55); face["expression/units/caucasian/eyebrows-left-down"] = face["expression/units/caucasian/eyebrows-right-down"] = .8
    for t, w in face.items():
        f = LS.get_mpfb_data("targets") + "/" + t + ".target.gz"
        if not os.path.exists(f): raise FileNotFoundError(f)
        TS.load_target(body, f, weight=w)
    TS.bake_targets(body)
    rig = HS.add_builtin_rig(body, "mixamo"); parts = []
    def add(kind, folder, tint, role):
        o = HS.add_mhclo_asset(find(packs, kind, folder, ".mhclo"), body, asset_type=kind.capitalize(), subdiv_levels=0, material_type="NONE")
        mats = sorted(glob.glob(os.path.join(packs, kind, folder, "*.mhmat"))); parts.append((o, role, mhmat(mats[0]) if mats else {}, tint)); return o
    for g, tint in d["wear"]: add("clothes", g, tint, "cloth")
    if d["hair"]: add("hair", d["hair"][0], d["hair"][1], "hair")
    eyes = add("eyes", "low-poly", (1, 1, 1), "eye"); parts[-1] = (eyes, "eye", {"diffus": sorted(glob.glob(os.path.join(packs, "eyes", "materials", "brown*.png")))[0]}, (1, 1, 1))
    add("teeth", "teeth_base", (1, 1, 1), "teeth")
    parts.append((body, "skin", mhmat(find(packs, "skins", d["skin"], ".mhmat")), d["rot"]))
    for o, *_ in parts: settle(o)
    ev = np.array([v.co for v in eyes.data.vertices]); info = {"eyes": [ev[ev[:, 0] > 0].mean(0), ev[ev[:, 0] < 0].mean(0)]}
    return rig, parts, info
