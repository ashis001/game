// Studio: warm painted backdrop, soft key, sky fill, gold rim; strand detail and cloth weave in the materials.
const f=(n,o)=>{let L=D.lights.get(n);if(!L)L=D.lights.new(n,'AREA');let ob=D.objects.get(n);if(!ob){ob=D.objects.new(n,L);C.scene.collection.objects.link(ob);}
  L.energy=o.e;L.color=o.c;L.shape='DISK';L.size=o.s;ob.location=o.p;const d=[o.t[0]-o.p[0],o.t[1]-o.p[1],o.t[2]-o.p[2]];ob.rotation_euler=new Vector(d).to_track_quat('-Z','Y').to_euler();};
import {Vector} from 'mathutils';
f('Key',{e:92,c:[1,.9,.78],s:1.9,p:[-1.7,-2.9,2.6],t:[0,0,.85]});f('Fill',{e:30,c:[.72,.84,1],s:2.6,p:[2.8,-2.2,1.4],t:[0,0,.8]});
f('RimA',{e:120,c:[1,.78,.5],s:.9,p:[1.7,2.3,2.3],t:[0,0,1]});f('RimB',{e:70,c:[.7,.85,1],s:.9,p:[-2.0,2.0,1.7],t:[0,0,.9]});
f('EyeLight',{e:7,c:[1,.97,.92],s:.4,p:[-.75,-3.2,2.1],t:[0,0,1.24]});
for(const n of ['Fill','RimA','RimB'])D.objects.get(n).visible_glossy=n!=='Fill';
let w=C.scene.world;if(!w){w=D.worlds.new('World');C.scene.world=w;}w.use_nodes=true;const bg=[...w.node_tree.nodes].find(n=>n.bl_idname==='ShaderNodeBackground');bg.inputs['Color'].default_value=[.62,.56,.47,1];bg.inputs['Strength'].default_value=.22;
{const fl=D.objects.new('Floor',D.meshes.new('Floor'));C.scene.collection.objects.link(fl);const pr=[[-9,0],[1.6,0]];for(let i=1;i<=24;i++){const a=i/24*Math.PI/2;pr.push([1.6+2.4*Math.sin(a),2.4-2.4*Math.cos(a)]);}pr.push([4,12]);const p=[],q=[],s=[];pr.forEach(([y,z])=>p.push(-14,y,z,14,y,z));for(let i=0;i<pr.length-1;i++){q.push(2*i,2*i+1,2*i+3,2*i+2);s.push(4);}
await bulk.mesh_upload({object:'Floor',positions:new Float32Array(p),face_vertices:new Int32Array(q),face_sizes:new Int32Array(s),smooth:true});
let fm=D.materials.get('FloorM');if(!fm)fm=D.materials.new('FloorM');fm.use_nodes=true;const fb=[...fm.node_tree.nodes].find(n=>n.bl_idname==='ShaderNodeBsdfPrincipled');fb.inputs['Base Color'].default_value=[.085,.15,.145,1];fb.inputs['Roughness'].default_value=.9;fl.data.materials.append(fm);}
// materials
const node=(t,k,x)=>{const n=t.nodes.new(k);for(const[a,b]of Object.entries(x||{}))n[a]=b;return n;};
const math=(t,op,a,b)=>{const n=node(t,'ShaderNodeMath',{operation:op});[a,b].forEach((v,i)=>{if(v===undefined)return;if(typeof v==='number')n.inputs[i].default_value=v;else t.links.new(v,n.inputs[i]);});return n.outputs[0];};
for(const k of ['Fur','Skin','Cloth','Leather','Wood','Shell']){const m=D.materials.get(k),t=m.node_tree;const b=[...t.nodes].find(n=>n.bl_idname==='ShaderNodeBsdfPrincipled'),a=[...t.nodes].find(n=>n.bl_idname==='ShaderNodeVertexColor');
  for(const n of [...t.nodes])if(n!==b&&n!==a&&n.bl_idname!=='ShaderNodeOutputMaterial')t.nodes.remove(n);
  const co=node(t,'ShaderNodeTexCoord').outputs['Object'];const bump=node(t,'ShaderNodeBump');const nz=(s,d=3)=>{const n=node(t,'ShaderNodeTexNoise');n.inputs['Scale'].default_value=s;n.inputs['Detail'].default_value=d;t.links.new(co,n.inputs['Vector']);return n.outputs[0];};
  let hgt,mul=null,st=.3,di=.0006;
  if(k==='Fur'){const al=a.outputs['Alpha'],n1=nz(60,2);const ph=math(t,'ADD',math(t,'MULTIPLY',al,95),math(t,'MULTIPLY',n1,3.5));const s1=math(t,'SINE',ph),s2=math(t,'SINE',math(t,'MULTIPLY',ph,2.37));const h=math(t,'ADD',math(t,'MULTIPLY',s1,.6),math(t,'MULTIPLY',s2,.4));hgt=h;st=.55;di=.0007;mul=math(t,'ADD',math(t,'MULTIPLY',h,.16),math(t,'ADD',math(t,'MULTIPLY',nz(14,2),.35),.83));}
  else if(k==='Skin'){hgt=math(t,'ADD',math(t,'MULTIPLY',nz(420,2),.6),math(t,'MULTIPLY',nz(110,3),.6));st=.16;di=.0007;mul=math(t,'ADD',math(t,'MULTIPLY',nz(70,4),.22),.89);}
  else if(k==='Cloth'){const sx=node(t,'ShaderNodeSeparateXYZ');t.links.new(co,sx.inputs[0]);const a1=math(t,'SINE',math(t,'MULTIPLY',math(t,'ADD',sx.outputs[0],sx.outputs[1]),2100)),a2=math(t,'SINE',math(t,'MULTIPLY',sx.outputs[2],2100));hgt=math(t,'ADD',math(t,'MULTIPLY',math(t,'MULTIPLY',a1,a2),.5),math(t,'MULTIPLY',nz(45,4),1.1));st=.3;di=.0011;mul=math(t,'ADD',math(t,'MULTIPLY',nz(24,5),.36),.82);}
  else if(k==='Leather'){hgt=nz(170,5);st=.4;di=.0012;mul=math(t,'ADD',math(t,'MULTIPLY',nz(40,5),.6),.7);}
  else if(k==='Wood'){hgt=nz(120,5);st=.2;di=.0008;mul=math(t,'ADD',math(t,'MULTIPLY',nz(36,5),.5),.76);}
  else {hgt=nz(60,4);st=.12;di=.0008;}
  t.links.new(hgt,bump.inputs['Height']);bump.inputs['Strength'].default_value=st;bump.inputs['Distance'].default_value=di;t.links.new(bump.outputs[0],b.inputs['Normal']);
  if(mul){const v=node(t,'ShaderNodeVectorMath',{operation:'SCALE'});t.links.new(a.outputs['Color'],v.inputs[0]);t.links.new(mul,v.inputs['Scale']);t.links.new(v.outputs[0],b.inputs['Base Color']);}}
const s=C.scene;s.render.engine='CYCLES';s.cycles.samples=params.samples||48;s.cycles.use_denoising=true;s.cycles.use_adaptive_sampling=true;s.cycles.max_bounces=6;s.render.use_persistent_data=true;s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';s.view_settings.exposure=params.exposure??0;
return s.cycles.device;
