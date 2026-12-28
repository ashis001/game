# live.py: keeps live.html up to date with the newest pictures of the sculpt. Only reads the model's folder. Stops by itself after 3 hours.
import os, time, json, re, html, hashlib
from PIL import Image, ImageFile
L = os.path.dirname(os.path.abspath(__file__)); D = os.path.join(L, '..', 'cottagecore_adventurer'); os.makedirs(L + '/p', exist_ok=True)
start, hist, last = time.time(), [], {}
SHOW = [('match0', 'Your sheet  |  the model  |  both on top of each other'), ('sides', 'All four sides'), ('face', 'Face'), ('match1', 'Second view beside the sheet'), ('match2', 'Third view beside the sheet')]
def outs():
    s = os.path.join(D, 'src'); return [os.path.join(s, d) for d in os.listdir(s) if d.startswith('out_') and d != 'out_lamp']
def newest(tag):
    c = [os.path.join(o, f'{m}_{tag}.png') for o in outs() for m in ('draft', 'light', 'final')]; c = [p for p in c if os.path.isfile(p)]
    return max(c, key=os.path.getmtime) if c else None
def small(p, name, w):
    try:
        if time.time() - os.path.getmtime(p) < 1: return None
        i = Image.open(p).convert('RGB'); i.thumbnail((w, 2000)); i.save(f'{L}/p/{name}.tmp', 'JPEG', quality=86); os.replace(f'{L}/p/{name}.tmp', f'{L}/p/{name}.jpg'); return f'p/{name}.jpg'
    except Exception: return None   # half written: next time
while time.time() - start < 3 * 3600:
    try:
        for tag, _ in SHOW:
            p = newest(tag)
            if p and last.get(tag) != os.path.getmtime(p):
                m = os.path.getmtime(p)
                if small(p, tag, 1500): last[tag] = m
        raw = newest('match0_raw')
        if raw and (not hist or hist[-1][1] != os.path.getmtime(raw)):
            m = os.path.getmtime(raw); n = f'h{int(m)}'
            if small(raw, n, 420): hist.append((n, m))
        parts = {}
        for o in outs():
            for d in os.listdir(o):
                if d.startswith('parts_') and os.path.isdir(os.path.join(o, d)):
                    for f in os.listdir(os.path.join(o, d)):
                        if f.endswith('.json') and f != 'parts.json': parts[f[:-5]] = max(parts.get(f[:-5], 0), os.path.getmtime(os.path.join(o, d, f)))
        lines = {'MATCH': 0, 'PARTLY': 0, 'NO': 0, 'ASK': 0, '': 0}
        for b in (D + '/brief.md', D + '/src/brief.md'):
            if os.path.isfile(b):
                for l in open(b, encoding='utf8'):
                    c = [x.strip() for x in l.strip().strip('|').split('|')]
                    if len(c) == 7 and c[0].isdigit(): v = c[5].upper(); lines[v if v in lines else ''] += 1
                break
        ago = lambda t: (lambda s: f'{s} s ago' if s < 90 else f'{s//60} min ago')(int(time.time() - t))
        h = '<!doctype html><meta charset=utf-8><meta http-equiv=refresh content=10><title>Live sculpt</title><style>body{font:16px system-ui;background:#1d1f1c;color:#eee;margin:20px}img{max-width:100%;border-radius:8px;display:block}h2{font-size:17px;margin:22px 0 8px}.r{display:flex;gap:10px;overflow-x:auto}.r img{height:260px;width:auto;max-width:none}.t span{display:inline-block;background:#35523a;border-radius:6px;padding:4px 9px;margin:3px}small{color:#aaa}</style>'
        h += f'<h1 style="font-size:22px;margin:0">Cottagecore Adventurer: live sculpt</h1><small>Refreshes every 10 seconds. Page updated {time.strftime("%H:%M:%S")}.' + (f' Newest picture: {ago(max(last.values()))}.' if last else '') + '</small>'
        n = sum(lines.values()); h += f'<h2>Checked against your sheet</h2>{lines["MATCH"]} of {n} details match, {lines["PARTLY"]} partly, {lines["NO"]} wrong, {lines[""]} not judged yet' if n else ''
        for tag, cap in SHOW:
            if tag in last: h += f'<h2>{cap}</h2><img src="p/{tag}.jpg?{int(last[tag])}">'
            if tag == 'match0' and hist: h += '<h2>How it grew, oldest first</h2><div class=r>' + ''.join(f'<div><img src="p/{a}.jpg"><small>{time.strftime("%H:%M:%S", time.localtime(b))}</small></div>' for a, b in hist) + '</div>'
        h += f'<h2>Parts that exist ({len(parts)})</h2><div class=t>' + ''.join(f'<span>{html.escape(p.replace("_", " "))}</span>' for p in sorted(parts)) + '</div>'
        open(L + '/live.tmp', 'w', encoding='utf8').write(h); os.replace(L + '/live.tmp', L + '/live.html')
    except Exception as e: print(time.strftime('%H:%M:%S'), repr(e), flush=True)
    time.sleep(4)
