// Entry: builds the engine's objects in the open (empty) Baku scene. params: {dir}
import { build, K } from './model.js'; import { pack, cornerUVs, insideOut } from './kit.js';
for (const o of Array.from(D.objects)) D.objects.remove(o);
for (const x of Array.from(D.materials)) D.materials.remove(x); for (const x of Array.from(D.images)) if (x.name.startsWith('loco_')) D.images.remove(x);
const { parts, empties } = build(); const density = pack(parts, 6 / 4096);
const mat = n => D.materials.get(n) || D.materials.new(n); const body = mat('ZE_Loco'), lamp = mat('ZE_Lamp'); const rep = []; let root = null, total = 0, solids = 0;
for (const p of parts) {
  const chk = insideOut(p); if (chk.bad) throw new Error(p.name + ' has bad solids ' + JSON.stringify(chk)); solids += chk.solids; if (p.master) continue;
  const me = D.meshes.new(p.name), ob = D.objects.new(p.name, me); C.scene.collection.objects.link(ob); me.materials.append(body); me.materials.append(lamp);
  const pos = new Float32Array(p.pos.length * 3); p.pos.forEach((v, i) => { for (let k = 0; k < 3; k++) pos[i * 3 + k] = v[k] - p.pivot[k]; });
  const fv = new Int32Array(p.faces.flat()), fs = new Int32Array(p.faces.map(f => f.length)), mi = new Int32Array(p.kind.map(k => k === K.LAMP ? 1 : 0)), col = new Float32Array(fv.length * 4); let c = 0;
  p.faces.forEach((f, i) => { for (let j = 0; j < f.length; j++, c++) col[c * 4] = p.kind[i] / 16 + 1 / 32, col[c * 4 + 3] = 1; });
  await bulk.mesh_upload({ object: p.name, positions: pos, face_vertices: fv, face_sizes: fs, uvs: new Float32Array(cornerUVs(p)), uv_name: 'UVMap', material_indices: mi, colors: col, color_name: 'Kind', smooth: true });
  me.polygons.foreach_set('use_smooth', p.smooth.map(s => s ? 1 : 0)); me.update(); ob.location = p.pivot; if (p.name === 'Body') root = ob; else ob.parent = root;
  const t = p.faces.reduce((a, f) => a + f.length - 2, 0); total += t; rep.push([p.name, t]);
}
for (const [n, l] of empties) { const e = D.objects.new(n, null); C.scene.collection.objects.link(e); e.location = l; e.parent = root; }
return { triangles: total, solids_checked: solids, islands: parts.reduce((a, p) => a + p.islands.length, 0), px_per_m_at_4k: Math.round(density * 4096), rep };
