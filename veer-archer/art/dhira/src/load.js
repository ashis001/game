// Loads the raw clay parts into Baku and gives them materials. params: {parts:"<dir under root>"}
const info=JSON.parse(fs.read(params.parts+'/parts.json'));
for(const o of [...D.objects]) D.objects.remove(o,{do_unlink:true});
for(const m of [...D.meshes]) D.meshes.remove(m);
const MAT={Skin:{r:.56,sss:.35,sc:.014,coat:0,sheen:.1},Fur:{r:.66,sss:.08,sc:.01,coat:0,sheen:.3},Eye:{r:.06,sss:0,sc:.01,coat:1,sheen:0},Cloth:{r:.88,sss:0,sc:.01,coat:0,sheen:.18},Leather:{r:.5,sss:0,sc:.01,coat:.12,sheen:0},Shell:{r:.3,sss:.15,sc:.01,coat:.35,sheen:0},Wood:{r:.55,sss:0,sc:.01,coat:.15,sheen:0}};
const mats={};
for(const [k,v] of Object.entries(MAT)){let m=D.materials.get(k);if(!m){m=D.materials.new(k);}m.use_nodes=true;const t=m.node_tree;for(const n of [...t.nodes])if(n.bl_idname!=='ShaderNodeBsdfPrincipled'&&n.bl_idname!=='ShaderNodeOutputMaterial')t.nodes.remove(n);
  const b=[...t.nodes].find(n=>n.bl_idname==='ShaderNodeBsdfPrincipled');const a=t.nodes.new('ShaderNodeVertexColor');a.layer_name='Color';t.links.new(a.outputs['Color'],b.inputs['Base Color']);
  b.inputs['Roughness'].default_value=v.r;b.inputs['Subsurface Weight'].default_value=v.sss;b.inputs['Subsurface Scale'].default_value=v.sc;b.inputs['Coat Weight'].default_value=v.coat;b.inputs['Coat Roughness'].default_value=.08;b.inputs['Sheen Weight'].default_value=v.sheen;b.inputs['Sheen Roughness'].default_value=.4;mats[k]=m;}
const rd=(p,T)=>{const b=fs.read_bytes(p);return new T(b.buffer.slice(b.byteOffset,b.byteOffset+b.byteLength));};
const out=[];
for(const p of info.parts){const me=D.meshes.new(p.name),ob=D.objects.new(p.name,me);C.scene.collection.objects.link(ob);me.materials.append(mats[p.mat]);const f=`${params.parts}/${p.name}`;
  await bulk.mesh_upload({object:p.name,positions:rd(f+'.p',Float32Array),face_vertices:rd(f+'.f',Int32Array),face_sizes:rd(f+'.s',Int32Array),colors:rd(f+'.c',Float32Array),color_domain:'POINT',smooth:true});out.push(p.name+' '+p.faces);}
let root=D.objects.new('Dhira',null);C.scene.collection.objects.link(root);for(const p of info.parts)D.objects.get(p.name).parent=root;
// turntable stand: frame 1 front, 2 three-quarter, 3 side, 4 back, 5 other three-quarter
[0,32,90,196,-34].forEach((a,i)=>{root.rotation_euler=[0,0,a*Math.PI/180];root.keyframe_insert('rotation_euler',{frame:i+1});});
for(let i=0;i<=60;i++){root.rotation_euler=[0,0,i*6*Math.PI/180];root.keyframe_insert('rotation_euler',{frame:101+i});}
const sh=C.scene.display.shading;sh.light='STUDIO';sh.color_type='VERTEX';sh.show_cavity=true;sh.cavity_type='BOTH';sh.show_shadows=false;
C.view_layer.update();
return out;
