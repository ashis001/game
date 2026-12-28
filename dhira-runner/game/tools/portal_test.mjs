// node tools/portal_test.mjs : ad flow of the website builds in ../store, with stand-in adverts. Needs a server on port 8773 in the folder above dhira-runner.
import { open, wait } from '../../../tiny-frontline/tools/pilot.mjs'; import fs from 'fs';
const S = (process.env.S || '/tmp') + '/tb/dhira-';
export const fake = {
  y8: `window.__ads=0;window.y8={emitReadyEvent(){dispatchEvent(new Event('y8sdk.ready'))},sdk(){return{init(a,b){window.__init=[a,b]},showAd(o){window.__ads++;if(window.__skip){o.afterAd();o.adBreakDone({breakStatus:'frequencyCapped'});return Promise.resolve()}setTimeout(()=>{window.__open=1;o.beforeAd()},200);setTimeout(()=>{window.__open=0;o.afterAd();o.adBreakDone({breakStatus:'viewed'})},1500);return Promise.resolve()}}}};`,
  gamedistribution: `window.__ads=0;setTimeout(()=>GD_OPTIONS.onEvent({name:'SDK_READY'}),50);window.gdsdk={showAd(){window.__ads++;const e=n=>GD_OPTIONS.onEvent({name:n});if(window.__skip){e('SDK_GAME_START');return Promise.reject('too soon')}return new Promise(r=>{setTimeout(()=>{window.__open=1;e('SDK_GAME_PAUSE')},200);setTimeout(()=>{window.__open=0;e('SDK_GAME_START');r()},1500)})}};` };
fake.playgama = `window.__ads=0;window.__log=[];window.__store=JSON.parse(sessionStorage.__store||'{}');(()=>{const h={},on=(e,f)=>(h[e]=f);window.__fire=(e,v)=>h[e](v);window.bridge={EVENT_NAME:{AUDIO_STATE_CHANGED:'a',PAUSE_STATE_CHANGED:'p',INTERSTITIAL_STATE_CHANGED:'i'},initialize(){__log.push('init '+(document.querySelector('canvas')&&document.querySelector('canvas').width>300?'LATE':'first'));return new Promise(r=>setTimeout(()=>{__log.push('started');r()},300))},setGameLoadingProgress(p){__log.push('p'+Math.round(p))},platform:{isAudioEnabled:true,on,sendMessage(m){__log.push(m)}},storage:{get:async k=>k.map(x=>__store[x]??null),set:async(k,v)=>{__store[k]=v;window.__sets=(window.__sets||0)+1;sessionStorage.__store=JSON.stringify(__store)}},advertisement:{isInterstitialSupported:true,on,showInterstitial(){__ads++;if(window.__skip){h.i('failed');return}setTimeout(()=>{window.__open=1;h.i('opened')},200);setTimeout(()=>{window.__open=0;h.i('closed')},1500)}}}})();`;
let bad = 0; const ok = (n, v) => { console.log(v ? 'ok  ' : 'FAIL', n); if (!v) bad++; };
for (const kind of ['gamedistribution', 'playgama']) for (const mode of ['ads', 'blocked']) {
  console.log(`--- ${kind}, ${mode}`);
  const p = await open({ w: 800, h: 600, url: `http://localhost:8773/dhira-runner/store/${kind}/index.html`, readyWhen: `!!window.__plays && !document.getElementById('load')`, before: async (send, on) => {
    await send('Page.addScriptToEvaluateOnNewDocument', { source: `window.__plays=[];window.__out=[];const L=console.log;console.log=(...a)=>{__out.push(a.join(' '));L(...a)};let D;Object.defineProperty(window,'dhira',{get:()=>D,set(v){D=v;let f=v.play;v.play=o=>{__plays.push(!!o);f(o)};const m=v.onMute;v.onMute=g=>m(x=>{window.__mute=x;g(x)})}})` });
    // Listens to what really reaches the speakers.
    await send('Page.addScriptToEvaluateOnNewDocument', { source: `(()=>{const c=AudioNode.prototype.connect;AudioNode.prototype.connect=function(to,...r){if(to instanceof AudioDestinationNode){const a=this.context.createAnalyser();a.fftSize=4096;c.call(this,a);(window.__an=window.__an||[]).push(a);window.__peak=()=>Math.max(...__an.map(x=>{const d=new Float32Array(x.fftSize);x.getFloatTimeDomainData(d);return d.reduce((m,v)=>Math.max(m,Math.abs(v)),0)}))}return c.call(this,to,...r)}})()` });
    await send('Fetch.enable', { patterns: [{ urlPattern: '*main.min.js*' }, { urlPattern: '*playgama-bridge.js*' }] });
    on('Fetch.requestPaused', (e) => mode === 'blocked' ? send('Fetch.failRequest', { requestId: e.requestId, errorReason: 'BlockedByClient' }) : send('Fetch.fulfillRequest', { requestId: e.requestId, responseCode: 200, responseHeaders: [{ name: 'content-type', value: 'text/javascript' }], body: Buffer.from(fake[kind]).toString('base64') }));
  } });
  const { js, send } = p, ads = () => js('window.__ads||0'), plays = () => js('window.__plays.join()');
  const key = async (k, code, v) => { for (const type of ['keyDown', 'keyUp']) { await send('Input.dispatchKeyEvent', { type, key: k, code, windowsVirtualKeyCode: v }); await wait(50); } };
  await wait(1500); await p.shot(`${S}${kind}-${mode}-start.png`);
  await key(' ', 'Space', 32); await wait(700);
  if (mode === 'ads') { ok(kind === 'playgama' ? 'no ad before the first run' : 'ad after the first press', (await ads()) === (kind === 'playgama' ? 0 : 1)); if (kind !== 'playgama') { ok('muted during the ad', await js('window.__mute===true&&window.__open===1')); ok('the run waits for the ad', (await plays()) === ''); } }
  for (let i = 0; i < 40 && !(await plays()); i++) await wait(250);
  ok('the run starts', (await plays()) === 'true'); ok('sound is back', (await js('window.__mute')) === false);
  if (kind === 'playgama') { await key('Escape', 'Escape', 27); await wait(200); ok('Esc does nothing', (await plays()) === 'true'); }
  await js(`dispatchEvent(new Event('blur'))`); await wait(100); ok('silent when the player leaves', await js('window.__mute===true')); await js(`dispatchEvent(new Event('focus'))`);
  if (kind === 'playgama' && mode === 'ads') { await js(`__fire('p',true)`); await wait(300); ok('platform pause pauses the run', (await plays()) === 'true,false'); await js(`__fire('p',false)`); }
  else { await key('p', 'KeyP', 80); await wait(300); ok('P pauses', (await plays()).endsWith('false')); }
  await p.click(400, 300); await wait(300); ok('a click goes on', (await plays()).endsWith('true')); await key('p', 'KeyP', 80); await wait(300); await key(' ', 'Space', 32); await wait(300); ok('SPACE goes on', (await plays()).endsWith('true'));
  let lost = false, run = 0; for (let i = 0; i < 240 && !lost; i++) { await wait(500); run = Math.max(run, await js('window.__peak?__peak():-1')); lost = await js(`window.__out.some(l=>l.startsWith('LOST'))`); if (i % 8 === 7 && (await plays()).endsWith('false') && !lost) await key(' ', 'Space', 32); }
  ok('the run ends', lost); await wait(5000); await p.shot(`${S}${kind}-${mode}-over.png`);
  let loud = 0; for (let i = 0; i < 15; i++) { loud = Math.max(loud, await js('window.__peak?__peak():-1')); await wait(80); }
  const n = await ads(), k = (await plays()).split(',').length; await key(' ', 'Space', 32); await key(' ', 'Space', 32); await wait(500);
  if (mode === 'ads') { ok('one ad after the run, even on a double press', (await ads()) === n + 1); ok('next run waits', (await plays()).split(',').length === k); if (await js('window.__open===1')) { const q = await js('__peak()'); ok(`sound before the ad (run ${run.toFixed(4)}, end screen ${loud.toFixed(4)}), silent during it (${q.toFixed(6)})`, run > 0.001 && q < 0.0001); const pic = async () => (await send('Page.captureScreenshot', { format: 'png' })).data; const f1 = await pic(); await wait(400); const same = f1 === await pic(); ok('picture stands still during the ad', same); } }
  for (let i = 0; i < 40 && (await plays()).split(',').length === k; i++) await wait(250);
  ok('next run starts by itself', (await plays()).endsWith('true')); ok('no second ad at its start', mode === 'blocked' || (await ads()) === n + 1);
  if (kind === 'playgama') { ok('nothing in browser storage', await js(`(async()=>localStorage.length===0&&(await indexedDB.databases()).length===0)()`)); if (mode === 'ads') { console.log('     ', (await js('__log.join(" ")')).slice(0, 160), '…', (await js('__log.slice(-3).join(" ")'))); ok('saved in their storage', await js(`!!__store.dhira_runner`)); } }
  else ok('progress is saved', await js(`(localStorage.getItem('dhira_runner')||'').includes('honey')`));
  ok('no errors ' + p.logs.filter((l) => !/ERR_BLOCKED/.test(l)), !p.logs.filter((l) => !/ERR_BLOCKED/.test(l)).length); p.close();
}
console.log(bad ? bad + ' FAILED' : 'ALL OK'); process.exit(bad ? 1 : 0);
