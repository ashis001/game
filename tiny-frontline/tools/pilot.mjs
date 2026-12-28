// Drives the game in a separate, hidden Chrome. Used by the test scripts in this folder.
import { spawn } from 'child_process'; import fs from 'fs'; import os from 'os'; import path from 'path';
export const wait = (ms) => new Promise((r) => setTimeout(r, ms));
export async function open({ w = 1280, h = 720, touch = false, scale = 1, port = 9400 + Math.floor(Math.random() * 500), url = undefined, save = null, slow = 1, env = '', before = null, readyWhen = `!!window.__tf && document.getElementById('loading').classList.contains('hidden')` } = {}) {
  const dir = fs.mkdtempSync(path.join(process.env.S || os.tmpdir(), 'chrome-'));
  const c = spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', ['--headless=new', '--remote-debugging-port=' + port, '--user-data-dir=' + dir, '--no-first-run', '--use-angle=metal', '--mute-audio', `--window-size=${w},${h}`, 'about:blank'], { stdio: 'ignore' });
  process.on('exit', () => c.kill());
  let t; for (let i = 0; i < 60 && !t; i++) { await wait(250); try { t = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((x) => x.type === 'page'); } catch {} }
  const ws = new WebSocket(t.webSocketDebuggerUrl); await new Promise((r) => (ws.onopen = r));
  let id = 0; const wants = {}, logs = [], hooks = {};
  ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id) wants[d.id]?.(d.result || d.error); hooks[d.method]?.(d.params);
    if (d.method === 'Runtime.consoleAPICalled' && ['error', 'warning'].includes(d.params.type)) logs.push(d.params.args.map((a) => a.value ?? a.description).join(' ').slice(0, 400));
    if (d.method === 'Runtime.exceptionThrown') logs.push('THROWN ' + (d.params.exceptionDetails.exception?.description || d.params.exceptionDetails.text).slice(0, 400)); };
  const send = (method, params = {}) => new Promise((r) => { wants[++id] = r; ws.send(JSON.stringify({ id, method, params })); });
  const js = async (e) => { const r = await send('Runtime.evaluate', { expression: e, awaitPromise: true, returnByValue: true }); if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description || r.exceptionDetails.text); return r.result?.value; };
  await send('Runtime.enable'); await send('Page.enable');
  await send('Emulation.setDeviceMetricsOverride', { width: w, height: h, deviceScaleFactor: scale, mobile: touch });
  if (touch) await send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 3 });
  await send('Emulation.setCPUThrottlingRate', { rate: slow });
  if (save) await send('Page.addScriptToEvaluateOnNewDocument', { source: `if(!sessionStorage.s){sessionStorage.s=1;localStorage.setItem('tinyFrontline.save',${JSON.stringify(JSON.stringify(save))})}` });
  if (before) await before(send, (m, f) => (hooks[m] = f));
  await send('Page.navigate', { url: url || 'http://localhost:8770/index.html' });
  let ready = false; for (let i = 0; i < 300 && !ready; i++) { await wait(100); ready = await js(readyWhen).catch(() => false); }
  if (!ready) { console.log('never ready', logs, await js(`fetch('https://sdk.crazygames.com/crazygames-sdk-v3.js').then(r=>r.status,String).then(f=>JSON.stringify({f,hidden:document.hidden,t:performance.now(),sdk:!!window.CrazyGames?.SDK,env:window.CrazyGames?.SDK?.environment,tf:!!window.__tf,load:document.getElementById('loading').className,txt:document.getElementById('loading').innerText,frames:[...document.querySelectorAll('iframe,script')].map(x=>x.src)}))`).catch(String)); process.exit(1); }
  const click = async (x, y) => { if (touch) { await send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] }); await wait(40); await send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] }); } else { await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x, y }); await send('Input.dispatchMouseEvent', { type: 'mousePressed', x, y, button: 'left', clickCount: 1 }); await wait(30); await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x, y, button: 'left', clickCount: 1 }); } await wait(120); };
  const at = (sel) => js(`(()=>{const e=document.querySelector(${JSON.stringify(sel)});if(!e)return null;const r=e.getBoundingClientRect();if(!r.width)return null;const x=r.x+r.width/2,y=r.y+r.height/2,t=document.elementFromPoint(x,y);return {x,y,free:!!t&&(e===t||e.contains(t)),in:r.x>=-1&&r.y>=-1&&r.right<=innerWidth+1&&r.bottom<=innerHeight+1}})()`);
  const tap = async (sel) => { const p = await at(sel); if (!p) throw new Error('not visible: ' + sel); if (!p.free) logs.push('COVERED ' + sel); await click(p.x, p.y); };
  const shot = async (f) => fs.writeFileSync(f, Buffer.from((await send('Page.captureScreenshot', { format: 'png' })).data, 'base64'));
  return { send, js, click, tap, at, shot, logs, close: () => { ws.close(); c.kill(); } };
}
