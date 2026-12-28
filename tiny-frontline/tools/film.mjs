// node tools/film.mjs <width> <height> <out.mp4>  Films one continuous staged battle from the real game, frame by frame. Needs ffmpeg.
import { open, wait } from './pilot.mjs'; import { spawn } from 'child_process';
const [W, H, out, only] = process.argv.slice(2), w = +W, h = +H, FPS = 30, SECS = 18;
const p = await open({ w, h }); await wait(800);
await p.js(`(()=>{const {save,world}=__tf;save.seed=11;save.best=9;save.tutorialDone=true;__tf.startSector(1);world.renderer.setAnimationLoop(null);
 world.renderer.setPixelRatio(1);world.quality=0;
 for(const e of document.body.children)if(e.id!=='scene'&&e.tagName!=='SCRIPT')e.style.display='none';
 const g=__tf.game,s=g.sim;s.lives=s.maxLives=9999;Object.defineProperty(g,'boonWait',{get:()=>false,set(){}});let ax=null,az=0;s.gold=1e6;g.speed=1;
 const T={1:'rifle',3:'rifle',5:'artillery',2:'emp',0:'rifle',12:'tank',7:'artillery',6:'rifle',13:'sam',4:'rifle',10:'artillery'};
 for(const i in T){s.build(+i,T[i]);if(i%2||i>9)s.upgrade(+i);if(i%3==0){s.upgrade(+i)}}
 s.gold=500;s.mods.crit=.1;s.mods.multi=1;s.startWave();
 const mix=['inf','inf','recon','mech','inf','inf','apc','inf','mech','medic','heli','inf','recon','tank','inf','mech','inf','heli','jet'];
 let t=0,n=0,k=0;const D=1/${FPS},P=${w < h};
 const smooth=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x)};
 const key=P?[[0,43,18],[4,38,12.5],[14,37,12],[18,43,17]]:[[0,43,18],[4,33,10.5],[14,32,10],[18,40,15]];
 window.step=(film)=>{ if((k-=D)<0){k=.62;const e=mix[n%mix.length];s.spawnEnemy(e,0,3,0,e==='tank'?1.5:3.4);if(n===12)s.spawnEnemy('boss',0,3,0,2);n++}
  g.update(D); if(window.__cast&&t>window.__cast[0]&&film){const c=window.__cast;window.__cast=c[1];s.spells.airstrike.cd=0;const e=s.enemies.filter(e=>e.alive).sort((a,b)=>b.progressRatio-a.progressRatio)[2];if(e)s.castAirstrike(e.x,e.y)}
  __tf.fx.shakeOffset(D,world.shakeOffset);world.tick(D); if(!film)return; let i=0;while(i<key.length-2&&t>key[i+1][0])i++;const a=key[i],b=key[i+1],x=smooth(a[0],b[0],t),m=j=>a[j]+(b[j]-a[j])*x;
  world.tilt=m(1)*Math.PI/180;world.baseDist=m(2);{const f=s.enemies.filter(e=>e.alive).sort((a,b)=>b.progressRatio-a.progressRatio).slice(0,9);let fx=0,fz=0;for(const e of f){fx+=e.x-9.5;fz+=e.y-5}const N=f.length||1,tx=f.length?fx/N+1:ax,tz=f.length?fz/N-.4:az;if(ax===null){ax=tx;az=tz}ax+=(tx-ax)*D*.7;az+=(tz-az)*D*.7;const wide=t<4?1-smooth(0,4,t):smooth(14.5,18,t);world.aimX=ax*(1-wide)+(P?ax*.6+2:.3)*wide;world.aimZ=az*(1-wide)}world.pan.set(0,0);world.zoom=1;world.updateCamera();world.render();t+=D;return world.renderer.domElement.toDataURL('image/jpeg',.94)};
 window.__cast=[6.2,[13.2,null]]; for(let i=0;i<${FPS}*19;i++)step(false); return 1})()`);
const ff = spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'image2pipe', '-r', FPS, '-c:v', 'mjpeg', '-i', '-', '-c:v', 'libx264', '-crf', '20', '-preset', 'slow', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', out], { stdio: ['pipe', 'inherit', 'inherit'] });
for (let i = 0; i < FPS * SECS; i++) { const u = await p.js('step(true)'); if (!ff.stdin.write(Buffer.from(u.split(',')[1], 'base64'))) await new Promise((r) => ff.stdin.once('drain', r)); }
ff.stdin.end(); await new Promise((r) => ff.on('close', r)); console.log(out, p.logs); p.close(); process.exit();
