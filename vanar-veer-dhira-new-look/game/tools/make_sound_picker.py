import json
L=json.load(open('/private/tmp/claude-501/s/663880097891/scratchpad/oga/pick/list.json'))
import base64,glob,os
json.dump({os.path.basename(f)[:-4]:base64.b64encode(open(f,'rb').read()).decode() for f in sorted(glob.glob('a/*.mp3'))},open('clips.json','w'))
open('index.html','w').write('''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Dhira sound picker</title>
<meta name="claude:search" content="A sound picker for the game Vanar Veer Dhira. Play the sound now used for each action and up to four other choices, tap the best one or say none is good, then copy the list of choices. Deep green page with large round play buttons, grouped by character.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Baloo+2:wght@600;700&family=Mukta:wght@400;600&display=swap">
<style>
:root{color-scheme:light dark;--bg:light-dark(#fff,#0f2417);--ink:light-dark(#10291a,#eef7ec);--top:#14532d;--soft:light-dark(#e4f3df,#1b3a27);--hot:#ffc93c;--mute:light-dark(#4a6152,#a9c4b0);--bad:light-dark(#b3261e,#ff9b91)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.5 Mukta,system-ui,sans-serif;overflow-x:clip;padding-bottom:104px}
header{background:var(--top);color:#fff;padding:28px max(5vw,16px)}h1,h2{font-family:"Baloo 2",system-ui,sans-serif;line-height:1.05;margin:0}h1{font-size:clamp(34px,7vw,50px)}header p{margin:10px 0 0;max-width:60ch}
main{padding:0 max(5vw,16px);max-width:1000px;margin:auto}h2{font-size:26px;margin:34px 0 8px}
.r{padding:14px 0 16px;border-top:1px solid var(--soft)}.r b{font-size:19px;font-weight:600}.r small{color:var(--mute);font-size:15px;margin-left:8px}
.o{display:flex;flex-wrap:wrap;gap:10px;margin-top:10px}.c{display:flex;border-radius:26px;background:var(--soft);overflow:hidden}
button{font:600 16px Mukta,system-ui,sans-serif;border:0;color:inherit;background:none;min-height:48px;cursor:pointer}button:focus-visible{outline:3px solid var(--hot);outline-offset:-3px}
.p{width:52px;background:var(--top);color:#fff}.p svg{width:18px;height:18px;fill:currentColor;vertical-align:middle}.p.on{background:var(--hot);color:#10291a}
.s{padding:0 16px}.s[aria-pressed=true]{background:var(--hot);color:#10291a}.n{padding:0 16px;border-radius:26px;box-shadow:inset 0 0 0 2px var(--soft);color:var(--bad)}.n[aria-pressed=true]{background:#b3261e;color:#fff;box-shadow:none}
footer{position:fixed;inset:auto 0 0;background:var(--top);color:#fff;padding:12px max(5vw,16px) calc(12px + env(safe-area-inset-bottom,0px));display:flex;gap:14px;align-items:center;justify-content:space-between}
#copy{background:var(--hot);color:#10291a;border-radius:26px;padding:0 22px}#box{width:100%;font:16px/1.4 Mukta,sans-serif;padding:10px;border-radius:10px;border:2px solid var(--soft);background:var(--bg);color:var(--ink);margin-top:26px}
</style></head><body><header><h1>Pick the sounds</h1><p>Tap the round play button to listen. Then tap the name of the best one. If all are bad, tap None is good. If you skip a sound, it stays as it is now.</p><p>New: the soldier, lizard, shaman and troll have new voices. Only the dog sounds like a dog.</p></header><main id="m"></main>
<footer><span id="t" role="status">0 picked</span><button id="copy">Copy my picks</button></footer>
<script>{
const L='''+json.dumps(L)+''';
const $=i=>document.getElementById(i),K='dhira-picks-1',N={A:'Now',B:'1',C:'2',D:'3',E:'4'},P='<svg viewBox="0 0 10 10" aria-hidden="true"><path d="M2 1l7 4-7 4z"/></svg>';
let pick={};try{pick=JSON.parse(localStorage.getItem(K))||{};const V='dhira-voices';if(localStorage.getItem(V)!=='2'){for(const k in pick)if(/^(soldier|lizard|shaman|troll)_/.test(k))delete pick[k];localStorage.setItem(V,'2')}}catch(e){} // the four voices were made new, so old picks for them no longer fit
const start=d=>{if(d&&d.pick&&d.v===2)pick=d.pick;
let g='';$('m').innerHTML=L.map(x=>(x.g!==g?'<h2>'+(g=x.g)+'</h2>':'')+`<div class="r"><b>${x.l}</b><small id="s-${x.k}"></small><div class="o">`+x.o.map(o=>`<div class="c"><button class="p" data-f="${x.k}_${o}" aria-label="Play ${x.l}, ${N[o]}">${P}</button><button class="s" data-k="${x.k}" data-o="${o}">${o==='A'?'Now':'Choice '+N[o]}</button></div>`).join('')+`<button class="n" data-k="${x.k}" data-o="none">None is good</button></div></div>`).join('')+'<textarea id="box" rows="4" readonly aria-label="Your picks as text"></textarea>';show()};
const text=()=>'My sound picks: '+L.filter(x=>pick[x.k]).map(x=>x.k+'='+(pick[x.k]==='none'?'none':N[pick[x.k]].toLowerCase())).join(', ');
const show=()=>{document.querySelectorAll('[data-o]').forEach(b=>b.setAttribute('aria-pressed',pick[b.dataset.k]===b.dataset.o));L.forEach(x=>$('s-'+x.k).textContent=pick[x.k]?'Picked':'');const n=L.filter(x=>pick[x.k]).length;$('t').textContent=n+' of '+L.length+' picked';$('box').value=text();try{localStorage.setItem(K,JSON.stringify(pick))}catch(e){}};
let C=null;const get=()=>{$('t').textContent='Loading the sounds...';return fetch('clips.json').then(r=>{if(!r.ok)throw 0;return r.json()}).then(d=>{C=d;show()}).catch(()=>{$('t').textContent='The sounds did not load. Tap play to try again.'})};get();
const au=new Audio();let cur=null;const off=()=>{cur&&cur.classList.remove('on');cur=null};au.onended=off;
document.addEventListener('click',e=>{const b=e.target.closest('button');if(!b)return;
if(b.dataset.f){if(!C){get();return}const same=b===cur;au.pause();off();if(same)return;cur=b;b.classList.add('on');au.src='data:audio/mpeg;base64,'+C[b.dataset.f];au.play().catch(()=>{if(cur===b){off();$('t').textContent='This sound did not play. Tap again.'}})}
else if(b.dataset.o){const k=b.dataset.k;if(pick[k]===b.dataset.o)delete pick[k];else pick[k]=b.dataset.o;show()}
else if(b.id==='copy'){const ok=()=>{$('t').textContent='Copied. Paste it in the chat.'},no=()=>{$('box').scrollIntoView();$('box').select();$('t').textContent='Copy the text in the box.'};navigator.clipboard?navigator.clipboard.writeText(text()).then(ok,no):no()}});
const h=window.claude?.hot;h?.snapshot?.(()=>({pick,v:2}));h?.ready?h.ready(start):start(h?.data);
}</script></body></html>''')
