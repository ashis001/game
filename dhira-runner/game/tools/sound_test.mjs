import { readFileSync } from 'fs';
const src = readFileSync(new URL('./portal_test.mjs', import.meta.url), 'utf8');
const imp = src.match(/import \{[^}]*open[^}]*\} from '([^']+)'/)[1];
const { open, wait } = await import(new URL(imp, import.meta.url));
const p = await open({ w: 800, h: 600, url: 'http://localhost:8773/dhira-runner/builds-test/index.html'.replace('builds-test', 'store/' + (process.argv[2] || 'playgama')), readyWhen: `!document.getElementById('load')`, before: async (send) => {
  await send('Page.addScriptToEvaluateOnNewDocument', { source: `(()=>{window.__c=[];window.__ctx=[];const c=AudioNode.prototype.connect;AudioNode.prototype.connect=function(to,...r){__c.push(this.constructor.name+'>'+to.constructor.name);if(!__ctx.includes(this.context))__ctx.push(this.context);if(to instanceof AudioDestinationNode){const a=this.context.createAnalyser();a.fftSize=4096;c.call(this,a);(window.__an=window.__an||[]).push(a)}return c.call(this,to,...r)};window.__peak=()=>(window.__an||[]).map(a=>{const d=new Float32Array(a.fftSize);a.getFloatTimeDomainData(d);return d.reduce((m,v)=>Math.max(m,Math.abs(v)),0)})})()` });
} });
const j = p.js, st = () => j('__ctx.map(x=>x.state).join()+" "+Math.max(...__peak()).toFixed(3)'); await wait(1500);
const kind = process.argv[3];
console.log(kind, 'start', await st());
for (let n = 1; n <= 4; n++) {
  if (kind === 'mouse') for (const type of ['mousePressed', 'mouseReleased']) { await p.send('Input.dispatchMouseEvent', { type, x: 400, y: 300, button: 'left', buttons: type === 'mousePressed' ? 1 : 0, clickCount: 1 }); await wait(90); }
  if (kind === 'touch') { await p.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: 400, y: 300 }] }); await wait(90); await p.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] }); }
  if (kind === 'key') for (const type of ['keyDown', 'keyUp']) { await p.send('Input.dispatchKeyEvent', { type, key: ' ', code: 'Space', windowsVirtualKeyCode: 32 }); await wait(90); }
  await wait(700); console.log(kind, 'press', n, await st());
}
p.close(); process.exit();
