// shoot.js: pictures. params: {parts, out (absolute folder), final (bool), tag}
// SHOTS=face,sides,match limits what is photographed
const want=n=>!params.shots||params.shots.split(',').includes(n);const info=JSON.parse(fs.read(params.parts+'/parts.json')),preset=params.final?'scene':'workbench',T=params.tag||'look';
const R2=2*Math.max(-info.lo[0],info.hi[0],-info.lo[1],info.hi[1]),AR=Math.min(1.15,Math.max(.62,R2/(info.hi[2]-info.lo[2]))),BIG=params.final&&!params.quick;if(want('sides'))await ba.render.contact_sheet({path:`${params.out}/${T}_sides.png`,frames:[1,2,3,4],labels:['front','three quarter','side','back'],cols:4,tile_width:Math.round((BIG?1000:560)*AR),tile_height:BIG?1000:560,preset});
const shots=[];for(const[i,c]of info.closeups.entries()){if(!want(c.label))continue;const a=(c.turn||0)*Math.PI/180,[x,y,z]=c.at,t=[x*Math.cos(a)-y*Math.sin(a),x*Math.sin(a)+y*Math.cos(a),z],d=c.size*3.2;const path=`${params.out}/${T}_${c.label.replace(/ /g,'_')}.png`;
  await ba.render.frame({path,frame:11+i,view:{location:[t[0],t[1]-d,t[2]+d*(c.high??.12)],target:t,lens:85},width:BIG?1000:560,height:BIG?1000:560,preset});shots.push(path);}
if(shots.length)await ba.render.contact_sheet({path:`${params.out}/${T}_close.png`,images:shots,labels:info.closeups.map(c=>c.label).filter(want),cols:Math.min(3,shots.length),tile_width:640,tile_height:640});
for(const[i,m]of(info.match||[]).entries()){if(!want('match'))continue;const z=760/m.crop[3];await ba.render.frame({path:`${params.out}/${T}_match${i}_raw.png`,frame:51+i,camera:'Match'+i,width:Math.round(m.crop[2]*z/2)*2,height:760,preset});}
return shots.length;
