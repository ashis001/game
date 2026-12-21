// Weathered paint for the engine, baked to one atlas. params: {size, samples, out}
// Albedo carries the crease grime; the mask map is Unity's layout (R metallic, A smoothness).
const IDX = ['IRON', 'STEEL', 'RED', 'BRASS', 'FRAME', 'GLASS', 'LAMP', 'RAIL', 'PLATE', 'COAL', 'DARK', 'SMOKE'];
//            base colour (linear)     metal rough rust  wear
const PAINT = { IRON: [.062, .066, .075, .5, .40, .46, .9], STEEL: [.13, .13, .134, .75, .36, .42, 1], RED: [.115, .027, .019, .15, .6, .60, .9], BRASS: [.30, .165, .05, .85, .40, .34, .7],
  FRAME: [.055, .052, .05, .3, .62, .62, .6], GLASS: [.02, .03, .036, 0, .1, 0, 0], LAMP: [.8, .6, .3, 0, .4, 0, 0], RAIL: [.17, .10, .048, .65, .48, .46, .8],
  PLATE: [.085, .09, .092, .45, .5, .5, .9], COAL: [.016, .016, .018, 0, .42, 0, .25], DARK: [.012, .011, .011, .1, .8, .1, 0], SMOKE: [.045, .046, .05, .4, .52, .46, .7] };
const m = D.materials.get('ZE_Loco'); m.use_nodes = true; const nt = m.node_tree; for (const n of Array.from(nt.nodes)) nt.nodes.remove(n);
const N = (t, set = {}) => { const n = nt.nodes.new(t); for (const k in set) n[k] = set[k]; return n; }, L = (a, b) => nt.links.new(a, b);
const isS = v => typeof v === 'object' && !Array.isArray(v), put = (v, i) => { if (isS(v)) L(v, i); else i.default_value = v; };
const M = (op, a, b, c) => { const n = N('ShaderNodeMath', { operation: op }); put(a, n.inputs[0]); if (b !== undefined) put(b, n.inputs[1]); if (c !== undefined) put(c, n.inputs[2]); return n.outputs[0]; };
const add = (a, b) => M('ADD', a, b), mul = (a, b) => M('MULTIPLY', a, b), sub = (a, b) => M('SUBTRACT', a, b);
const step = (v, lo, hi, a = 0, b = 1) => { const n = N('ShaderNodeMapRange', { interpolation_type: 'SMOOTHSTEP' }); put(v, n.inputs[0]); [lo, hi, a, b].forEach((x, i) => put(x, n.inputs[i + 1])); return n.outputs[0]; };
const mix = (f, a, b, mode = 'MIX') => { const n = N('ShaderNodeMix', { data_type: 'RGBA', blend_type: mode }); put(f, n.inputs[0]); put(a, n.inputs[6]); put(b, n.inputs[7]); return n.outputs[2]; };
const geo = N('ShaderNodeNewGeometry'), P = geo.outputs.get('Position'), sp = N('ShaderNodeSeparateXYZ'); L(P, sp.inputs[0]); const [px, py, pz] = [0, 1, 2].map(i => sp.outputs[i]);
const noise = (scale, det, sc = [1, 1, 1], rough = .55) => { const mp = N('ShaderNodeMapping'); mp.inputs.get('Scale').default_value = sc; L(P, mp.inputs[0]); const n = N('ShaderNodeTexNoise'); L(mp.outputs[0], n.inputs.get('Vector')); n.inputs.get('Scale').default_value = scale; n.inputs.get('Detail').default_value = det; n.inputs.get('Roughness').default_value = rough; return n.outputs[0]; };
const kind = N('ShaderNodeVertexColor', { layer_name: 'Kind' }), ks = N('ShaderNodeSeparateColor'); L(kind.outputs[0], ks.inputs[0]);
const ramp = fn => { const r = N('ShaderNodeValToRGB'); r.color_ramp.interpolation = 'CONSTANT'; const e = r.color_ramp.elements; while (e.length > 1) e.remove(e[e.length - 1]); IDX.forEach((k, i) => { const s = i ? e.new(i / 16) : e[0]; s.position = i / 16; s.color = fn(PAINT[k]); }); L(ks.outputs[0], r.inputs[0]); return r; };
const base = ramp(p => [p[0], p[1], p[2], 1]).outputs[0], prm = ramp(p => [p[3], p[4], p[5], p[6]]), pc = N('ShaderNodeSeparateColor'); L(prm.outputs[0], pc.inputs[0]);
const [metal, rough, rustA, wear] = [pc.outputs[0], pc.outputs[1], pc.outputs[2], prm.outputs[1]];
// creases, exposed edges
const ao = N('ShaderNodeAmbientOcclusion', { samples: 12 }); ao.inputs.get('Distance').default_value = .45; const occ = ao.outputs.get('AO');
const aos = N('ShaderNodeAmbientOcclusion', { samples: 8 }); aos.inputs.get('Distance').default_value = .07; const crease = sub(1, aos.outputs.get('AO'));
const bev = N('ShaderNodeBevel', { samples: 6 }); bev.inputs[0].default_value = .014; const dt = N('ShaderNodeVectorMath', { operation: 'DOT_PRODUCT' }); L(bev.outputs[0], dt.inputs[0]); L(geo.outputs.get('Normal'), dt.inputs[1]);
const n1 = noise(1.1, 6), n2 = noise(7, 6, [1, 1, 1], .65), n3 = noise(34, 4), streak = noise(6, 5, [1.3, 1.3, .13], .6), nz = N('ShaderNodeSeparateXYZ'); L(geo.outputs.get('Normal'), nz.inputs[0]); const up = nz.outputs[2];
const edge = mul(mul(step(dt.outputs.get('Value'), .995, .93), step(n2, .42, .6)), wear);
// rust: grows in creases, runs down in streaks, stronger low on the engine and on the red / frame parts
const low = step(pz, 1.9, .5), side = sub(1, M('ABSOLUTE', up));
const rv = add(add(mul(n1, .55), mul(n2, .35)), add(mul(crease, .38), add(mul(mul(step(streak, .48, .7), side), .30), add(mul(low, .1), mul(sub(rustA, .4), .55)))));
const rust = mul(step(rv, .60, .76), step(rustA, .0, .08));
const rr = N('ShaderNodeValToRGB'); L(add(mul(n3, .6), mul(n2, .45)), rr.inputs[0]); { const e = rr.color_ramp.elements; e[0].position = .32; e[0].color = [.03, .014, .008, 1]; e[1].position = .75; e[1].color = [.25, .085, .026, 1]; const c = e.new(.54); c.color = [.105, .036, .015, 1]; }
// lettering, worn off like the paint
const decal = (file, y, z, w, h) => { const im = D.images.load(params.dir + '/' + file, { check_existing: true }); im.colorspace_settings.name = 'Non-Color'; const cv = N('ShaderNodeCombineXYZ'); L(add(M('DIVIDE', mul(sub(py, y), M('SIGN', px)), w), .5), cv.inputs[0]); L(add(M('DIVIDE', sub(pz, z), h), .5), cv.inputs[1]); const t = N('ShaderNodeTexImage', { extension: 'CLIP' }); t.image = im; L(cv.outputs[0], t.inputs[0]); return mul(t.outputs[0], M('GREATER_THAN', M('ABSOLUTE', px), 1.29)); };
const letter = mul(add(decal('decal_number.png', -4.2, 1.93, .92, .46), decal('decal_kr.png', -5.74, 2.1, .7, .35)), step(n2, .36, .5, .12, .8));
// layers
let col = mix(1, base, (() => { const c = N('ShaderNodeCombineColor'), v = add(.62, mul(n1, .74)); for (let i = 0; i < 3; i++) L(v, c.inputs[i]); return c.outputs[0]; })(), 'MULTIPLY');
col = mix(letter, col, [.5, .45, .34, 1]);
col = mix(mul(step(streak, .52, .75), mul(side, .45)), col, [.028, .024, .021, 1]);                                        // dark water runs
col = mix(mul(edge, .7), col, [.36, .345, .33, 1]); col = mix(mul(rust, .88), col, rr.outputs[0]);
const soot = mul(step(up, .2, .9), mul(step(M('ABSOLUTE', sub(py, 3.2)), 3.4, .4), step(n1, .35, .62))); col = mix(mul(soot, mul(.65, step(pz, 2.9, 3.3))), col, [.014, .013, .013, 1]);
const dust = mul(add(mul(step(up, .35, .95), .34), mul(low, .42)), mul(step(add(mul(n1, .5), mul(n2, .5)), .3, .8), sub(1, soot))); col = mix(mul(dust, step(rustA, 0, .08, .3, 1)), col, [.17, .135, .098, 1]);
col = mix(1, col, (() => { const c = N('ShaderNodeCombineColor'), v = mul(step(occ, .05, .85, .34, 1), step(crease, .1, .75, 1, .55)); for (let i = 0; i < 3; i++) L(v, c.inputs[i]); return c.outputs[0]; })(), 'MULTIPLY');
const bare = sub(1, M('MAXIMUM', rust, mul(dust, .8))), metalF = M('MAXIMUM', mul(metal, bare), mul(edge, .5));
const roughF = M('MINIMUM', .95, add(add(rough, mul(sub(n2, .5), .28)), add(mul(rust, .34), mul(M('MAXIMUM', dust, soot), .3)))), ms = N('ShaderNodeCombineColor'); L(metalF, ms.inputs[0]); L(occ, ms.inputs[1]); L(sub(1, roughF), ms.inputs[2]);
// relief: rounded edges, slightly dented plate, pitted rust
const bp = N('ShaderNodeBump'); bp.inputs.get('Strength').default_value = .55; bp.inputs.get('Distance').default_value = .012; L(add(add(mul(noise(2.6, 2), .9), mul(n2, .14)), mul(rust, mul(n3, .55))), bp.inputs.get('Height')); L(bev.outputs[0], bp.inputs.get('Normal'));
const pb = N('ShaderNodeBsdfPrincipled'), out = N('ShaderNodeOutputMaterial'), em = N('ShaderNodeEmission'); L(bp.outputs[0], pb.inputs.get('Normal')); L(col, pb.inputs.get('Base Color')); L(metalF, pb.inputs.get('Metallic')); L(roughF, pb.inputs.get('Roughness'));
// bake
const sc = C.scene; sc.render.engine = 'CYCLES'; sc.cycles.device = 'GPU'; sc.cycles.samples = params.samples; sc.cycles.use_denoising = false; sc.render.bake.margin = Math.max(2, params.size / 1024); sc.render.bake.use_clear = false;
const target = N('ShaderNodeTexImage'); nt.nodes.active = target; const obs = Array.from(D.objects).filter(o => o.type === 'MESH'); for (const o of D.objects) o.select_set(o.type === 'MESH'); C.view_layer.objects.active = D.objects.get('Body');
const lampImg = D.images.new('lampsink', 64, 64), lm = D.materials.get('ZE_Lamp'); lm.use_nodes = true; const lt = lm.node_tree.nodes.new('ShaderNodeTexImage'); lt.image = lampImg; lm.node_tree.nodes.active = lt;
const t0 = Date.now(), files = [], times = [];
for (const [name, type, src, srgb] of [['albedo', 'EMIT', col, true], ['mask', 'EMIT', ms.outputs[0], false], ['normal', 'NORMAL', null, false]]) {
  const old = D.images.get('loco_' + name); if (old) D.images.remove(old); const im = D.images.new('loco_' + name, params.size, params.size, { float_buffer: false }); im.colorspace_settings.name = srgb ? 'sRGB' : 'Non-Color'; target.image = im;
  if (src) { L(src, em.inputs[0]); L(em.outputs[0], out.inputs[0]); } else L(pb.outputs[0], out.inputs[0]);
  bpy.ops.object.bake({ type }); const path = params.out + '/loco_' + name + '.png'; await ba.image.save({ image: im.name, path, raw: true }); files.push(path); times.push(Math.round((Date.now() - t0) / 1000));
}
L(pb.outputs[0], out.inputs[0]); nt.nodes.remove(target); lm.node_tree.nodes.remove(lt); D.images.remove(lampImg); return { files, times };
