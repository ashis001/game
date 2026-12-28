# brief_check.py: is every line of brief.md proved by a fresh picture?   python3 brief_check.py brief.md [--model out_NAME/parts_light/parts.json] [--min 25] [--strict]
# Line: | # | from G/S/I | group | must be true | picture | verdict MATCH/PARTLY/NO/ASK | what the picture shows |
# --model: a file written by the last build; a picture older than it does not count.  --min: 25 for a character, 10 for a prop.  Ends with code 0 only when nothing is open.
import sys, os, re
A = sys.argv[1:]
def opt(k, d=None):
    if k in A:
        i = A.index(k); v = A[i+1]; del A[i:i+2]; return v
    return d
model, need = opt('--model'), int(opt('--min', 25))
if not A or not os.path.exists(A[0]): sys.exit('usage: python3 brief_check.py brief.md [--model FILE] [--min 25]')
if model and not os.path.exists(model): sys.exit('no file ' + model + ': build the model first')
base, built = os.path.dirname(os.path.abspath(A[0])), os.path.getmtime(model) if model else 0
CHARACTER = ['outline', 'proportion', 'pose', 'face', 'hands', 'feet', 'clothes', 'colour', 'surface', 'back', 'feeling', 'forbidden']
WISH = re.compile(r'\b(looks? (good|fine|nice|right|correct|great|ok)|seems? (good|fine|right|correct)|as (wanted|planned|described)|all good|perfect|no problem)\b', re.I)
rows, bad = [], []
for n, l in enumerate(open(A[0], encoding='utf8'), 1):
    if not re.match(r'\s*\|\s*\d+\s*\|', l): continue
    c = [x.strip() for x in l.strip().strip('|').split('|')]
    if len(c) != 7: bad.append(f'text line {n}: {len(c)} columns instead of 7 (no | inside a cell)'); continue
    rows.append(c)
words = lambda s: re.findall(r'[a-z0-9.]+', s.lower())
seen, open_, ask, ok = {}, [], [], 0
for num, src, group, must, pic, verdict, saw in rows:
    v, why = verdict.upper(), None
    if src.upper() not in ('G', 'S', 'I'): bad.append(f'{num}: "from" must be G, S or I')
    if len(words(must)) < 4: bad.append(f'{num}: "{must}" is too short to be checked in a picture')
    paths = [p.strip(' `') for p in pic.split(',') if p.strip(' `')]
    find = lambda p: next((q for q in (os.path.join(base, p), p) if os.path.isfile(q)), None)
    if v == 'ASK' and len(words(saw)) >= 5: ask.append((num, must, saw)); continue
    if not v: why = 'not looked at yet'
    elif v not in ('MATCH', 'PARTLY', 'NO', 'ASK'): why = f'verdict "{verdict}" is not MATCH, PARTLY, NO or ASK'
    elif v == 'ASK': why = 'ASK needs a reason'
    elif not paths: why = 'no picture named'
    elif [p for p in paths if not find(p)]: why = 'picture is missing: ' + ', '.join(p for p in paths if not find(p))
    elif built and min(os.path.getmtime(find(p)) for p in paths) < built: why = 'picture is older than the model: look again'
    elif len(words(saw)) < 5: why = 'say what the picture shows, in five words or more'
    elif WISH.search(saw): why = f'"{WISH.search(saw).group(0)}" is a wish, not a description'
    elif words(saw) == words(must): why = 'the remark repeats the wish: describe the picture'
    elif ' '.join(words(saw)) in seen: why = 'same remark as line ' + seen[' '.join(words(saw))]
    elif v != 'MATCH': why = v + ': ' + saw
    if saw: seen.setdefault(' '.join(words(saw)), num)
    if why: open_.append((num, src.upper(), v, must, why))
    else: ok += 1
if len(rows) < need: bad.append(f'only {len(rows)} lines, {need} needed: describe more of it')
if need >= 25:
    have = {r[2].lower() for r in rows}; miss = [g for g in CHARACTER if not any(g.rstrip('s') in h for h in have)]
    if miss: bad.append('no line about: ' + ', '.join(miss))
for b in bad: print('BRIEF ', b)
rank = {'NO': 0, 'PARTLY': 1, '': 2}
for num, src, v, must, why in sorted(open_, key=lambda r: ((r[2] in ('MATCH',)), 'GSI'.find(r[1]) == 2, rank.get(r[2], 2))): print(f'OPEN   {num} [{src}] {must}\n         {why}')
for num, must, saw in ask: print(f'ASK    {num} {must}\n         {saw}')
print(f'\n{ok} of {len(rows)} lines match, {len(open_)} open, {len(ask)} for the user, {len(bad)} faults in the brief itself')
if not bad and not open_: print('EVERY LINE MATCHES' + (', except those to ask the user about' if ask else '') + '. Now do the blind test.')
sys.exit(1 if bad or open_ else 0)
