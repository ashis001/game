"""Rot, wounds, blood and dirt. One procedural shader per body part, baked into a single atlas."""
import bpy
import numpy as np


class G:
    """Small helper: node graph as function calls."""
    def __init__(s, nt): s.nt = nt; s.tc = s.n("TexCoord"); s.P = s.n("NewGeometry").outputs["Position"]
    def n(s, t): return s.nt.nodes.new("ShaderNode" + t)
    def link(s, v, sock):
        if hasattr(v, "node"): s.nt.links.new(v, sock)
        else: sock.default_value = (*v, 1) if isinstance(v, (tuple, list)) and len(v) == 3 and sock.type == 'RGBA' else v
    def m(s, op, a, b=0., c=0., clamp=False):
        n = s.n("Math"); n.operation = op; n.use_clamp = clamp
        for i, v in enumerate((a, b, c)): s.link(v, n.inputs[i])
        return n.outputs[0]
    def ramp(s, v, lo, hi):      # smooth 0..1
        n = s.n("MapRange"); n.interpolation_type = 'SMOOTHSTEP'
        for i, x in enumerate((v, lo, hi)): s.link(x, n.inputs[i])
        return n.outputs[0]
    def mix(s, f, a, b, mode='MIX'):
        n = s.n("Mix"); n.data_type = 'RGBA'; n.blend_type = mode; n.clamp_factor = True
        s.link(f, n.inputs[0]); s.link(a, n.inputs[6]); s.link(b, n.inputs[7]); return n.outputs[2]
    def at(s, scale=(1, 1, 1), off=(0, 0, 0)):
        n = s.n("Mapping"); s.link(s.P, n.inputs[0]); n.inputs[1].default_value = off; n.inputs[3].default_value = scale; return n.outputs[0]
    def noise(s, scale, off, detail=4, rough=.55, warp=0., stretch=(1, 1, 1)):
        n = s.n("TexNoise"); s.link(s.at(stretch, off), n.inputs["Vector"]); n.inputs["Scale"].default_value = scale
        n.inputs["Detail"].default_value = detail; n.inputs["Roughness"].default_value = rough; n.inputs["Distortion"].default_value = warp; return n.outputs[0]
    def near(s, c, r0, r1):      # 1 inside r0, 0 beyond r1
        n = s.n("VectorMath"); n.operation = 'DISTANCE'; s.link(s.P, n.inputs[0]); n.inputs[1].default_value = c; return s.ramp(n.outputs["Value"], r1, r0)


def luma_mean(img):
    px = np.array(img.pixels[:], dtype=np.float32).reshape(-1, 4)[::37]; px = px[px[:, 3] > .5] if (px[:, 3] > .5).any() else px
    lin = np.where(px[:, :3] <= .04045, px[:, :3] / 12.92, ((px[:, :3] + .055) / 1.055) ** 2.4)
    return float((lin @ [.2126, .7152, .0722]).mean())


def material(name, role, tex, tint, d, info):
    mat = bpy.data.materials.new(name); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); g = G(nt); seed = d["seed"] * 7.3
    o = lambda k: (seed + k, seed * .7 - k, k * 1.9)
    uv = g.n("UVMap"); uv.uv_map = "src"; eyes = [tuple(float(v) for v in e) for e in info["eyes"]]; H = info["height"]
    mid = tuple((a + b) / 2 for a, b in zip(*eyes)); mouth = (.006 * (d['seed'] % 3 - 1), mid[1] - .012, mid[2] - .084); chest = (0, mid[1] + .02, mid[2] - .36)
    z = g.n("SeparateXYZ"); g.link(g.P, z.inputs[0]); z = z.outputs[2]
    if "diffus" in tex:
        t = g.n("TexImage"); t.image = bpy.data.images.load(tex["diffus"], check_existing=True); g.link(uv.outputs[0], t.inputs[0])
        mean = max(luma_mean(t.image), .004); bw = g.n("RGBToBW"); g.link(t.outputs[0], bw.inputs[0]); lum = g.m('DIVIDE', bw.outputs[0], mean); raw = t.outputs[0]
    else: lum, raw = 1., (.5, .5, .5)
    if d.get("plain") and role == "cloth":      # cover the print on the chest
        k = g.near((0, chest[1] - .10, chest[2] - .02), .125, .155); lum = g.m('ADD', g.m('MULTIPLY', lum, g.m('SUBTRACT', 1., k)), g.m('MULTIPLY', k, .42)); raw = g.mix(k, raw, (.02, .05, .12))
    grey = g.n("CombineColor"); [g.link(g.m('MINIMUM', lum, 2.2), grey.inputs[i]) for i in range(3)]; base = g.mix(1., grey.outputs[0], tuple(c * (.36 if role == "skin" else .27) for c in tint), 'MULTIPLY')
    fine, rough, bump = g.noise(90, o(1)), .85, 0.
    if role == "eye":
        col = g.mix(g.ramp(lum, .5, .15), (.60, .56, .42), (.16, .13, .09)); rough = .25; bump = fine
    elif role == "teeth":
        col = g.mix(g.noise(120, o(2)), (.34, .26, .13), (.16, .09, .05)); rough = .4; bump = fine
    elif role == "hair":
        col = g.mix(g.ramp(g.noise(14, o(3)), .45, .7), base, (.05, .04, .03)); bump = g.noise(60, o(4), stretch=(4, 4, .4))
    else:
        patch, grain = g.noise(7, o(5), 6, .62, .6), g.noise(38, o(6), 5, .65)
        dirt = g.m('MULTIPLY', g.ramp(g.noise(5.5, o(7), 7, .68, .4), .42, .68), g.m('ADD', .55, g.ramp(z, .9, .05)), clamp=True)
        drip = g.noise(26, o(8), 4, .6, .3, (1, 1, .16)); B = d["blood"]
        splat = g.ramp(g.m('ADD', g.noise(4.2, o(9), 7, .7, .8), g.m('MULTIPLY', drip, .22)), .80 - .13 * B, .86 - .13 * B)
        clot = g.noise(15, o(16), 8, .74, .5); reach = g.m('MAXIMUM', g.m('MULTIPLY', g.near((.05 * (d['seed'] % 3 - 1), chest[1], chest[2] + .03 * (d['seed'] % 4)), .0, .30), .80), g.near(mouth, .012, .072))
        bib = g.ramp(g.m('ADD', g.m('MULTIPLY', reach, .62), g.m('ADD', g.m('MULTIPLY', drip, .55), g.m('MULTIPLY', clot, 1.15))), 1.27 - .17 * B, 1.36 - .17 * B)
        blood = g.m('MAXIMUM', splat, bib)
        if role == "skin":
            # original skin keeps its pores and wrinkles; colour drains to grey-green, bruised and veined
            hs = g.n("HueSaturation"); hs.inputs["Saturation"].default_value = .6; hs.inputs["Value"].default_value = .34; g.link(raw, hs.inputs["Color"])
            col = g.mix(.28, base, hs.outputs[0])
            col = g.mix(g.m('MULTIPLY', g.ramp(patch, .42, .60), .78), col, (.060, .056, .036))
            col = g.mix(g.m('MULTIPLY', g.ramp(g.noise(9, o(10), 5), .50, .66), .65), col, (.095, .035, .034))
            v = g.n("TexVoronoi"); v.feature = 'DISTANCE_TO_EDGE'; v.inputs["Scale"].default_value = 17
            wv = g.n("VectorMath"); wv.operation = 'ADD'; g.link(g.P, wv.inputs[0]); nz = g.n("TexNoise"); nz.inputs["Scale"].default_value = 12; g.link(g.P, nz.inputs["Vector"])
            sc = g.n("VectorMath"); sc.operation = 'SCALE'; sc.inputs["Scale"].default_value = .06; g.link(nz.outputs["Color"], sc.inputs[0]); g.link(sc.outputs[0], wv.inputs[1]); g.link(wv.outputs[0], v.inputs["Vector"])
            vein = g.m('MULTIPLY', g.ramp(v.outputs[0], .045, .0), g.ramp(g.noise(5, o(11)), .48, .62)); col = g.mix(g.m('MULTIPLY', vein, .7), col, (.06, .035, .06))
            hole = g.noise(8.5, o(12), 5, .6, .9); gash = g.ramp(hole, .615, .655); rim = g.ramp(hole, .555, .62)
            col = g.mix(rim, col, (.085, .022, .02)); col = g.mix(gash, col, g.mix(g.ramp(grain, .4, .62), (.20, .018, .012), (.035, .006, .005)))
            sock = g.m('MAXIMUM', g.near(eyes[0], .014, .042), g.near(eyes[1], .014, .042)); col = g.mix(g.m('MULTIPLY', sock, .88), col, (.035, .016, .014))
            col = g.mix(g.near(mouth, .012, .04), col, (.05, .008, .007))
            bump = g.m('ADD', g.m('MULTIPLY', grain, .5), g.m('ADD', g.m('MULTIPLY', gash, -1.5), g.m('MULTIPLY', rim, .6))); rough = g.m('SUBTRACT', .62, g.m('MULTIPLY', gash, .16)); dirt = g.m('MULTIPLY', dirt, .6)
        else:
            hs = g.n("HueSaturation"); hs.inputs["Saturation"].default_value = .25; g.link(raw, hs.inputs["Color"]); col = g.mix(.10, base, hs.outputs[0])
            col = g.mix(g.m('MULTIPLY', g.ramp(patch, .40, .70), .6), col, g.mix(1., col, (.42, .36, .28), 'MULTIPLY'))
            rip = g.noise(7, o(13), 5, .62, 1.1, (1, 1, 2.6)); hole, edge = g.ramp(rip, .672, .684), g.ramp(rip, .640, .676)
            if tex.get("shoe"): hole = edge = 0.
            col = g.mix(g.m('MULTIPLY', edge, .8), col, (.05, .035, .025)); col = g.mix(hole, col, g.mix(g.ramp(grain, .42, .6), tuple(c * .30 for c in d["rot"]), (.11, .012, .01)))
            weave = g.noise(240, o(14), 2); fold = g.noise(9, o(15), 4, .5, 1.2, (1, 1, .45))
            bump = g.m('ADD', g.m('ADD', g.m('MULTIPLY', weave, .15), g.m('MULTIPLY', fold, 2.2)), g.m('ADD', g.m('MULTIPLY', hole, -1.6), g.m('MULTIPLY', edge, .5))); rough = .9
        col = g.mix(g.m('MULTIPLY', dirt, .75), col, g.mix(grain, (.075, .052, .032), (.13, .095, .06)))
        if d.get("bile"):
            bl = g.ramp(g.m('ADD', g.m('MULTIPLY', g.m('MAXIMUM', g.near(chest, .0, .34), g.near(mouth, .01, .075)), .5), g.m('ADD', g.m('MULTIPLY', drip, 1.1), g.m('MULTIPLY', clot, .5))), 1.06, 1.20); col = g.mix(g.m('MULTIPLY', bl, .72), col, g.mix(g.ramp(clot, .4, .62), (.055, .062, .014), (.14, .155, .035))); rough = g.m('SUBTRACT', rough, g.m('MULTIPLY', bl, .25))
        col = g.mix(g.m('MULTIPLY', blood, .88), col, g.mix(g.ramp(clot, .40, .62), (.022, .0065, .0045), (.062, .0085, .0065))); rough = g.m('SUBTRACT', rough, g.m('MULTIPLY', blood, .18))
    if d.get("_sores") and role in ("skin", "cloth"):      # inflamed, split skin around every boil
        ring = 0.
        for c, r in d["_sores"]: ring = g.m('MAXIMUM', ring, g.near(tuple(c), r * .9, r * 1.2 + .022))
        col = g.mix(g.m('MULTIPLY', ring, .85), col, g.mix(grain, (.16, .022, .012), (.05, .010, .007))); rough = g.m('SUBTRACT', rough, g.m('MULTIPLY', ring, .15))
    ao = g.n("AmbientOcclusion"); ao.samples = 4; ao.inputs["Distance"].default_value = .12
    col = g.mix(1., col, g.mix(ao.outputs["AO"], (.30, .27, .25), (1, 1, 1)), 'MULTIPLY')
    bn = g.n("Bump"); bn.inputs["Strength"].default_value = .75; bn.inputs["Distance"].default_value = .004 if role != "eye" else .0003; g.link(bump, bn.inputs["Height"])
    if "normal" in tex:
        ni = g.n("TexImage"); ni.image = bpy.data.images.load(tex["normal"], check_existing=True); ni.image.colorspace_settings.name = 'Non-Color'; g.link(uv.outputs[0], ni.inputs[0])
        nm = g.n("NormalMap"); nm.uv_map = "src"; g.link(ni.outputs[0], nm.inputs["Color"]); g.link(nm.outputs[0], bn.inputs["Normal"])
    bsdf, em, out = g.n("BsdfPrincipled"), g.n("Emission"), g.n("OutputMaterial"); g.link(bn.outputs[0], bsdf.inputs["Normal"])
    rv = g.n("Value"); rv.outputs[0].default_value = .5; rs = g.m('ADD', rough, 0.); rc = g.n("CombineColor"); [g.link(rs, rc.inputs[i]) for i in range(3)]
    target = g.n("TexImage")
    def mode(kind, image):
        target.image = image; nt.nodes.active = target
        if kind == 'NORMAL': g.link(bsdf.outputs[0], out.inputs[0])
        else: g.link(col if kind == 'COLOR' else rc.outputs[0], em.inputs[0]); g.link(em.outputs[0], out.inputs[0])
    return mat, mode


def bake(ob, modes, size, folder, prefix):
    """Bakes colour, relief and smoothness of the joined mesh into <folder>/<prefix>_albedo|normal|mask.png."""
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.use_denoising = False
    sc.cycles.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 5      # parallel GPU bakes can deadlock on Metal
    sc.render.bake.margin = 6; sc.render.bake.use_clear = True
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob; got = {}
    for kind in ('COLOR', 'ROUGH', 'NORMAL'):
        im = bpy.data.images.new(kind, size, size, alpha=False, float_buffer=kind != 'COLOR'); im.colorspace_settings.name = 'sRGB' if kind == 'COLOR' else 'Non-Color'
        for m in modes: m(kind, im)
        bpy.ops.object.bake(type='NORMAL' if kind == 'NORMAL' else 'EMIT', uv_layer="atlas"); got[kind] = im
    def save(im, name): im.filepath_raw = f"{folder}/{prefix}_{name}.png"; im.file_format = 'PNG'; im.save()
    nrm = bpy.data.images.new("n8", size, size, alpha=False); nrm.colorspace_settings.name = 'Non-Color'; nrm.pixels.foreach_set(np.array(got['NORMAL'].pixels[:], dtype=np.float32))
    r = np.array(got['ROUGH'].pixels[:], dtype=np.float32).reshape(-1, 4); k = np.zeros_like(r); k[:, 3] = np.clip(1 - r[:, 0], 0, 1)
    mask = bpy.data.images.new("m8", size, size, alpha=True); mask.colorspace_settings.name = 'Non-Color'; mask.alpha_mode = 'CHANNEL_PACKED'; mask.pixels.foreach_set(k.ravel())
    save(got['COLOR'], "albedo"); save(nrm, "normal"); save(mask, "mask")
