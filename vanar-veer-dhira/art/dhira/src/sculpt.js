// Hand-sculpt pass: Baku brushes over the clay. params: {parts}
const S=JSON.parse(fs.read(params.parts+'/strokes.json')),out={};
for(const [object,strokes] of Object.entries(S)){const r=await ba.mesh.sculpt_strokes({object,space:'object',strokes});out[object]=[r.strokes_applied,r.vertices_affected,+r.max_displacement_mm.toFixed(2)];}
return out;
