// node tools/playtest.mjs [pc|phone|tall]  Plays the first battles with real clicks, visits every screen, saves pictures to $S/tb.
import { open, wait } from './pilot.mjs';
const kind = process.argv[2] || 'pc', S = (process.env.S || '/tmp') + '/tb/' + kind + '-';
const [w, h, touch] = { pc: [1280, 720, false, 9391], phone: [780, 360, true, 9392], tall: [390, 780, true, 9393] }[kind];
const p = await open({ w, h, url: process.env.URL, touch, scale: touch ? 2 : 1 });
const { js, tap, shot, at } = p;
const G = (e) => js(`(()=>{const g=__tf.game,s=g.sim;return ${e}})()`);
const vis = (id) => js(`!document.getElementById('${id}').classList.contains('hidden')`);
const audit = async (name) => { // every visible button must be on screen and not covered
  const bad = await js(`[...document.querySelectorAll('button')].filter(b=>b.offsetParent).map(b=>{const r=b.getBoundingClientRect(),x=r.x+r.width/2,y=r.y+r.height/2,t=document.elementFromPoint(x,y),sc=b.closest('.screen');const off=r.x<-1||r.y<-1||r.right>innerWidth+1||r.bottom>innerHeight+1;const top=[...document.querySelectorAll('.screen:not(.hidden)')].pop();if(top&&sc!==top)return 0;return off?'OFF '+b.textContent.trim().slice(0,20):!(t&&(b===t||b.contains(t)))?'COVERED '+b.textContent.trim().slice(0,20):0}).filter(Boolean)`);
  console.log(name.padEnd(10), bad.length ? bad : 'buttons ok'); await shot(S + name + '.png'); };
const T = Date.now(); const secs = () => ((Date.now() - T) / 1000).toFixed(1);
await audit('start');
const pad = async (i) => { const q = await js(`(()=>{const [x,y]=__tf.game.L.pads[${i}];const v=__tf.world.project(__tf.world.hq.position.clone().set(x-9.5,.1,y-5));return {x:v.x,y:v.y}})()`); await p.click(q.x, q.y); };
await pad(await G('g.arrowPad')); await audit('ring');
await tap('button.opt').catch(async () => { console.log('ring html', await js(`document.getElementById('overlay').innerHTML.slice(0,500)`)); });
console.log('towers', await G('s.towers.filter(Boolean).length'), 'wave', await G('s.wave'), 'at', secs());
let boons = 0, firstKill = 0;
for (let i = 0; i < 500 && !(await vis('result')); i++) {
  await wait(250);
  if (!firstKill && await G('s.stats.kills')) { firstKill = secs(); console.log('first kill at', firstKill, 's'); await shot(S + 'kill.png'); }
  if (await vis('boon')) { await wait(700); boons++; if (boons === 1) await audit('boon'); await tap('.boon-card:nth-child(2)').catch(() => tap('.boon-card')); await wait(500); if (await vis('boon')) p.logs.push('blessing screen stuck'); }
  await js(`(()=>{const g=__tf.game,s=g.sim;if(s.over||g.speedSet)return;g.speed=3;g.speedSet=1})()`);
  if (i % 6 === 0) await js(`(()=>{const g=__tf.game,s=g.sim,e=s.towers.findIndex(t=>!t);const b=g.bestPads().find(i=>!s.towers[i]);if(s.gold>=s.towerCost('rifle')&&b!==undefined&&s.towers.filter(Boolean).length<7)s.build(b,'rifle');else{const k=s.towers.findIndex(t=>t&&s.upgradeCost(t)&&s.gold>=s.upgradeCost(t));if(k>=0)s.upgrade(k)}if(s.canCallWave()&&!s.enemies.length)s.callWave()})()`);
}
await wait(2200); console.log('result', await js(`document.getElementById('resultTitle').textContent`), 'blessings', boons, 'at', secs()); await audit('result');
await tap('#resMenu'); await wait(700); await audit('gift'); await tap('#giftClaim'); await wait(500); await audit('war');
await tap('#levelsResearch'); await wait(400); await audit('academy'); await js(`[...document.querySelectorAll('.screen:not(.hidden) .btn')].find(b=>/back/i.test(b.textContent)).click()`); await wait(300);
await tap('#dailyBtn'); await wait(1500); console.log('daily', await G('!!g.L.daily')); await audit('daily');
await js(`(()=>{const s=__tf.game.sim;s.lives=1;s.wave=4;})()`); await js(`__tf.game.sim.over='defeat';__tf.showResult()`); await wait(900); await audit('lost');
await tap('#resRetry'); await wait(800); console.log('retry stays daily', await G('!!g.L.daily'));
await js(`__tf.startSector(2)`); await wait(500); await audit('intro');
console.log('save', await js(`localStorage.getItem('tinyFrontline.save')`)); console.log('problems', p.logs); p.close(); process.exit();
