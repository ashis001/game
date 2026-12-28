// node tools/portal_test.mjs : checks the ad flow of the Y8 and GameDistribution builds against stand-in SDKs. Needs PORT serving the game folder's parent.
import { open, wait } from './pilot.mjs';
const S = (process.env.S || '/tmp') + '/tb/', base = `http://localhost:${process.env.PORT || 8773}/`;
export const fake = {
  y8: `window.__ads=0;window.y8={emitReadyEvent(){dispatchEvent(new Event('y8sdk.ready'))},sdk(){return{init(a,b){window.__init=[a,b]},showAd(o){window.__ads++;if(window.__skip){o.afterAd();o.adBreakDone({breakStatus:'frequencyCapped'});return Promise.resolve()}setTimeout(()=>{window.__open=1;o.beforeAd()},200);setTimeout(()=>{window.__open=0;o.afterAd();o.adBreakDone({breakStatus:'viewed'})},1500);return Promise.resolve()}}}};`,
  gamedistribution: `window.__ads=0;setTimeout(()=>GD_OPTIONS.onEvent({name:'SDK_READY'}),50);window.gdsdk={showAd(){window.__ads++;const e=n=>GD_OPTIONS.onEvent({name:n});if(window.__skip){e('SDK_GAME_START');return Promise.reject('too soon')}return new Promise(r=>{setTimeout(()=>{window.__open=1;e('SDK_GAME_PAUSE')},200);setTimeout(()=>{window.__open=0;e('SDK_GAME_START');r()},1500)})}};` };
fake.playgama = `window.__ads=0;window.__log=[];window.__store=JSON.parse(sessionStorage.__store||'{}');(()=>{const h={},on=(e,f)=>(h[e]=f);window.__fire=(e,v)=>h[e](v);window.bridge={EVENT_NAME:{AUDIO_STATE_CHANGED:'a',PAUSE_STATE_CHANGED:'p',INTERSTITIAL_STATE_CHANGED:'i'},initialize(){__log.push('init '+(document.querySelector('canvas')&&document.querySelector('canvas').width>300?'LATE':'first'));return new Promise(r=>setTimeout(()=>{__log.push('started');r()},300))},setGameLoadingProgress(p){__log.push('p'+Math.round(p))},platform:{isAudioEnabled:true,on,sendMessage(m){__log.push(m)}},storage:{get:async k=>k.map(x=>__store[x]??null),set:async(k,v)=>{__store[k]=v;window.__sets=(window.__sets||0)+1;sessionStorage.__store=JSON.stringify(__store)}},advertisement:{isInterstitialSupported:true,on,showInterstitial(){__ads++;if(window.__skip){h.i('failed');return}setTimeout(()=>{window.__open=1;h.i('opened')},200);setTimeout(()=>{window.__open=0;h.i('closed')},1500)}}}})();`;
let bad = 0; const ok = (n, v) => { console.log(v ? 'ok  ' : 'FAIL', n); if (!v) bad++; };
for (const kind of (process.argv[2] || 'y8,gamedistribution,playgama').split(',')) for (const mode of ['ads', 'blocked']) {
  console.log(`--- ${kind}, ${mode}`);
  const p = await open({ w: 800, h: 600, url: base + `tiny-bastion-${kind}/index.html`, before: async (send, on) => {
    // Listens to what really reaches the speakers.
    await send('Page.addScriptToEvaluateOnNewDocument', { source: `(()=>{const c=AudioNode.prototype.connect;AudioNode.prototype.connect=function(to,...r){if(to instanceof AudioDestinationNode){const a=this.context.createAnalyser();a.fftSize=4096;c.call(this,a);window.__peak=()=>{const d=new Float32Array(a.fftSize);a.getFloatTimeDomainData(d);return d.reduce((m,v)=>Math.max(m,Math.abs(v)),0)}}return c.call(this,to,...r)}})()` });
    await send('Fetch.enable', { patterns: [{ urlPattern: '*y8.min.js*' }, { urlPattern: '*main.min.js*' }, { urlPattern: '*playgama-bridge.js*' }] });
    on('Fetch.requestPaused', (e) => mode === 'blocked' ? send('Fetch.failRequest', { requestId: e.requestId, errorReason: 'BlockedByClient' }) : send('Fetch.fulfillRequest', { requestId: e.requestId, responseCode: 200, responseHeaders: [{ name: 'content-type', value: 'text/javascript' }], body: Buffer.from(fake[kind]).toString('base64') }));
  } });
  const { js, tap } = p, vis = (id) => js(`!document.getElementById('${id}').classList.contains('hidden')`), ads = () => js('window.__ads||0');
  const title = await vis('title'); await p.shot(`${S}${kind}-${mode}-start.png`);
  if (kind === 'gamedistribution') {
    ok('new player sees the Play button', title); await tap('#playBtn');
    if (mode === 'ads') { await wait(600); ok('ad opens before the game', await js('window.__open===1') && await vis('title')); await wait(1700); } else await wait(400);
    ok('battle starts afterwards', !(await vis('title')) && await js('!__tf.game.demo && __tf.game.sector===1'));
  } else ok('new player starts in battle', !title && await js('!__tf.game.demo'));
  await js(`dispatchEvent(new Event('blur'))`); await wait(100); ok('clicking away pauses', await vis('pause'));
  await js(`dispatchEvent(new Event('focus'))`); await tap('#resumeBtn'); ok('resume works', !(await vis('pause')));
  const n = await ads(); await js(`__tf.game.sim.over='victory';__tf.showResult()`); await wait(2200); await p.shot(`${S}${kind}-${mode}-result.png`);
  let loud = 0; for (let i = 0; i < 10; i++) { loud = Math.max(loud, await js('window.__peak?__peak():-1')); await wait(80); }
  await tap('#resNext'); await tap('#resNext').catch(() => {});
  if (mode === 'ads') { await wait(200); const at = () => js('__tf.world.renderer.info.render.frame'); const f1 = await at(); await wait(300); ok('picture stands still during the ad', f1 === await at()); await wait(250); const q = await js('__peak()'), on = await js('window.__open===1'); ok(`sound before the ad (${loud.toFixed(4)}), silent during it (${q.toFixed(6)})`, loud > 0.001 && q < 0.0001 && on); }
  if (mode === 'ads') { await wait(100); ok('one ad between battles, even on a double press', (await ads()) === n + 1 && await vis('result')); await wait(1700); } else await wait(300);
  ok('next realm opens', await js('__tf.game.sector===2') || await vis('intro'));
  if (mode === 'ads') { await js(`window.__skip=1;__tf.startSector(1)`); await wait(300); await js(`__tf.game.sim.over='defeat';__tf.showResult()`); await wait(900); await tap('#resRetry'); await wait(400); ok('a skipped ad does not hold the player', !(await vis('result'))); }
  if (kind !== 'playgama') ok('progress is saved', (await js(`JSON.parse(localStorage.getItem('tinyFrontline.save')).best`)) === 1);
  else {
    ok('nothing in localStorage', (await js('localStorage.length')) === 0);
    if (mode === 'ads') {
      const log = await js('window.__log'); console.log('     ', log.join(' '), '| saves', await js('window.__sets'));
      ok('bridge first, then progress, then game_ready', log[0] === 'init first' && log[1] === 'started' && log[2][0] === 'p' && log.indexOf('p100') < log.indexOf('game_ready') && log.includes('level_completed'));
      await js(`__tf.startSector(1)`); await wait(300); await js(`__fire('p',true)`); await wait(100); ok('platform pause pauses the game', await vis('pause')); await js(`__fire('p',false)`);
      await p.send('Page.reload'); await wait(2500); ok('progress survives a reload', (await js('__tf.save.best')) === 1 && await vis('title'));
    }
  }
  const logs = p.logs.filter((l) => !/ERR_BLOCKED/.test(l)); ok('no console problems ' + logs, !logs.length); p.close();
}
console.log(bad ? bad + ' FAILED' : 'ALL OK'); process.exit(bad ? 1 : 0);
