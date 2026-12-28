"""All sounds of the run, made from sums of waves and noise. Nothing recorded, nothing borrowed."""
import numpy as np, wave, os
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100; O = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/sound/"); R = np.random.default_rng(5)
T = lambda d: np.arange(int(d * SR)) / SR
def nz(d): return R.standard_normal(int(d * SR))
def bp(x, a, b, n=2): return sosfilt(butter(n, [a, min(b, 20000)], "band", fs=SR, output="sos"), x)
def lp(x, a, n=2): return sosfilt(butter(n, a, "low", fs=SR, output="sos"), x)
def env(d, a, p=4.): t = T(d); return np.minimum(t / a, 1) * np.exp(-p * t / d)
def osc(f): return np.sin(2 * np.pi * np.cumsum(f) / SR)
def room(x, d=.5, w=.18): h = nz(d) * np.exp(-7 * T(d) / d); h = lp(h, 5200); y = fftconvolve(x, h / np.sqrt((h ** 2).sum())); return np.pad(x, (0, len(y) - len(x))) + y * w
def save(n, x, peak=.8, loop=False):
    x = x / (np.abs(x).max() + 1e-9) * peak
    if not loop: k = min(400, len(x) // 4); x[-k:] *= np.linspace(1, 0, k)
    with wave.open(O + n + ".wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
def mix(L, d): y = np.zeros(int(d * SR)); [y.__setitem__(slice(int(t * SR), int(t * SR) + len(x)), y[int(t * SR):int(t * SR) + len(x)] + x[:max(0, len(y) - int(t * SR))]) for t, x in L]; return y
def pluck(f, d=1.2, b=.5): # a plucked string
    n = int(SR / f); buf = lp(R.uniform(-1, 1, n), 1500 + 5000 * b); o = np.zeros(int(d * SR)); k = len(o) // n + 1; cur = buf
    for i in range(k): s = o[i * n:(i + 1) * n]; s[:] = cur[:len(s)]; cur = (cur + np.roll(cur, 1)) * .4982
    return o * np.minimum(T(d) / .002, 1)
def flute(f, d, glide=None, vib=5.2): # breathy bamboo flute
    t = T(d); fr = np.full(len(t), f * 1.); 
    if glide: fr = f + (glide - f) * np.exp(-t / .05)
    fr = fr * (1 + .006 * np.sin(2 * np.pi * vib * t) * np.minimum(t / .35, 1)); e = np.minimum(t / .06, 1) * np.minimum((d - t) / .09, 1); p = np.cumsum(fr) / SR * 2 * np.pi; return (np.sin(p) + .32 * np.sin(2 * p) + .10 * np.sin(3 * p) + bp(nz(d), f * .9, f * 2.4) * .10) * np.clip(e, 0, 1)
def tabla(kind): # low drum with a bend, or a sharp ring
    if kind == "ge": d = .42; t = T(d); return osc(78 + 60 * np.exp(-t / .03) + 18 * np.sin(np.minimum(t / .2, 1) * np.pi)) * env(d, .002, 5) + bp(nz(d), 200, 900) * env(d, .001, 60) * .5
    if kind == "na": d = .22; t = T(d); return (np.sin(2 * np.pi * 392 * t) + .7 * np.sin(2 * np.pi * 788 * t) + .4 * np.sin(2 * np.pi * 1180 * t)) * env(d, .001, 7) + bp(nz(d), 2000, 7000) * env(d, .001, 70) * .6
    d = .10; return bp(nz(d), 500, 2600) * env(d, .001, 14)
def bell(f, d=.9): t = T(d); return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * k) for m, a, k in ((1, 1, 5), (2.76, .5, 9), (5.4, .25, 16), (.5, .3, 4)))
def sfx():
    t = T(.34); save("jump", bp(nz(.34), 400, 2400) * np.sin(np.pi * t / .34) ** 2 * .8 + osc(260 + 520 * t / .34) * env(.34, .02, 5) * .35, .55)
    t = T(.5); w = np.sin(np.pi * t / .5) ** 1.5 * (.5 + .5 * np.sin(2 * np.pi * 9 * t)); save("flip", bp(nz(.5), 500, 3600) * w + osc(330 + 700 * t) * env(.5, .02, 5) * .3, .6)
    save("land", lp(nz(.2), 420) * env(.2, .002, 9) * 3 + osc(110 - 200 * T(.2)) * env(.2, .002, 8) + bp(nz(.2), 1500, 5000) * env(.2, .002, 14) * .25, .6)
    for i in range(4): d = .09; save("step%d" % i, lp(nz(d), 500 + 90 * i) * env(d, .002, 8) * 2 + bp(nz(d), 2200, 6500) * env(d, .004, 9) * .30, .30)
    t = T(.55); save("slide", bp(nz(.55), 700, 4200) * np.minimum(t / .04, 1) * (1 - t / .55) ** 1.3 * (1 + .4 * np.sin(2 * np.pi * 31 * t)), .5)
    t = T(.24); save("swish", bp(nz(.24), 900, 6500) * np.sin(np.pi * np.minimum(t / .16, 1)) ** 3, .55)
    y = mix([(0, tabla("te") * 2.2), (0, osc(320 * np.exp(-T(.12) * 9)) * env(.12, .001, 7) * 1.4)] + [(.015 + R.random() * .22, (np.sin(2 * np.pi * R.uniform(700, 1700) * T(.07)) + bp(nz(.07), 900, 4000)) * env(.07, .001, 8) * R.uniform(.2, .7)) for _ in range(12)], .5); save("crack", room(y, .3, .2), .85)
    for i, f in enumerate((587.3, 659.3, 784, 880, 987.8, 1174.7, 1318.5, 1568)): x = bell(f, .42) * .8 + osc(f * .5 * (1 + .5 * np.exp(-T(.42) / .012))) * env(.42, .002, 9) * .7; save("drop%d" % i, x, .42)
    save("power", room(mix([(i * .06, flute(f, .45) * .4 + np.pad(bell(f * 2, .4), (0, int(.45 * SR) - int(.4 * SR))) * .5) for i, f in enumerate((587.3, 740, 880, 1174.7))], .9), .7, .3), .7)
    save("place", room(mix([(0, bell(293.7, 2)), (.16, bell(440, 1.8) * .7), (.32, bell(587.3, 1.7) * .6)], 2.1), 1.2, .4), .55)
    y = mix([(0, lp(nz(.9), 1400) * env(.9, .004, 6) * 2.4), (.02, bp(nz(1.0), 1200, 7000) * env(1.0, .03, 5) * .9)] + [(.15 + R.random() * .9, osc(np.linspace(R.uniform(350, 700), R.uniform(800, 1700), int(.05 * SR))) * np.sin(np.pi * T(.05) / .05) * R.uniform(.1, .35)) for _ in range(16)], 1.5); save("splash", room(y, .4, .2), .8)
    t = T(.35); save("ouch", (osc(420 - 260 * t / .35) + .5 * osc(840 - 520 * t / .35)) * env(.35, .01, 4) * .5 + lp(nz(.35), 600) * env(.35, .002, 10) * 2, .6)
    # bees: many small saws, each wandering
    d = 3.0; t = T(d); y = sum((lambda f, p: (((np.cumsum(f * (1 + .035 * np.sin(2 * np.pi * (R.integers(1, 9) / d) * t + p))) / SR + p) % 1) * 2 - 1) * (.6 + .4 * np.sin(2 * np.pi * R.integers(1, 7) / d * t + p)))(R.uniform(165, 260), R.random() * 6) for _ in range(16)); y = bp(y, 170, 3200); k = int(.25 * SR); y[:k] = y[:k] * np.linspace(0, 1, k) + y[-k:] * np.linspace(1, 0, k); save("bees", y[:-k], .5, True)
    d = .5; t = T(d); f = 95 + 45 * np.sin(np.pi * t / d) + 9 * lp(nz(d), 30) * 6; p = np.cumsum(f) / SR; s = sum(((p * m) % 1 * 2 - 1) / m for m in (1, 1.01)); y = sum(bp(s, a, b) * g for a, b, g in ((300, 700, 1), (900, 1500, .6), (2100, 2900, .25))) * (.6 + .4 * np.sign(np.sin(2 * np.pi * 33 * t))) * np.sin(np.pi * t / d) ** .6; save("boar", room(mix([(0, y), (.36, y[:int(.3 * SR)] * .7)], .9), .3, .15), .7)
    d = .26; t = T(d); y = lambda f: (osc(f * (1 + .25 * np.sin(np.pi * t / d))) + .7 * osc(2.02 * f * (1 + .25 * np.sin(np.pi * t / d))) + .4 * osc(3.05 * f + 0 * t)) * np.sin(np.pi * t / d) ** .7 * (1 + .25 * bp(nz(d), 400, 2000)); save("hornbill", room(mix([(0, y(520)), (.27, y(610)), (.50, y(560) * .8)], .85), .6, .3), .5)
    d = 1.15; t = T(d); f = np.interp(t, (0, .12, .4, .75, 1.15), (300, 560, 690, 620, 380)) * (1 + .02 * np.sin(2 * np.pi * 27 * t)); p = np.cumsum(f) / SR; s = sum(np.sin(2 * np.pi * p * m) / m ** .8 for m in range(1, 9)); save("elephant", room((s + bp(nz(d), 700, 3500) * .5) * np.minimum(t / .05, 1) * np.minimum((d - t) / .25, 1), .8, .3), .7)
    save("quill", mix([(i * .035 + R.random() * .012, bp(nz(.03), 1800, 6500) * env(.03, .001, 6) * R.uniform(.4, 1)) for i in range(9)], .4), .45)
    save("tap", osc(500 * np.exp(-T(.09) * 6)) * env(.09, .001, 7) + bp(nz(.09), 1500, 5000) * env(.09, .001, 14) * .4, .4)
    save("lose", room(mix([(i * .19, flute(f, .30 if i < 3 else .8, f * 1.06) * .6) for i, f in enumerate((587.3, 554.4, 523.3, 440))], 1.5), .8, .3), .6)
    d = 6.; y = bp(nz(d), 1800, 9000) * .5 + lp(nz(d), 700) * .3; k = int(.5 * SR); y[:k] = y[:k] * np.linspace(0, 1, k) + y[-k:] * np.linspace(1, 0, k); save("rain", y[:-k], .30, True)
def birds():
    d = 16.; L = []
    for _ in range(15):
        t0 = R.random() * (d - 1.6); f = R.uniform(1900, 3600); n = R.integers(2, 6); dn = R.uniform(.07, .15)
        for k in range(n): t = T(dn); L.append((t0 + k * dn * 1.35, osc(f * (1 + R.uniform(-.25, .3) * t / dn + .02 * np.sin(2 * np.pi * 40 * t))) * np.sin(np.pi * t / dn) ** 1.4 * R.uniform(.05, .22)))
    y = mix(L, d) + bp(nz(d), 200, 900) * .012; k = int(.3 * SR); y[:k] *= np.linspace(0, 1, k); y[-k:] *= np.linspace(1, 0, k); save("birds", y, .30, True)
    d = 8.; t = T(d); y = sum(np.sin(2 * np.pi * f * t) * (np.sin(2 * np.pi * r * t) > .1) * a for f, r, a in ((3520, 14, .5), (4100, 11.5, .35), (2900, 8, .3))); save("crickets", lp(y, 6000) + bp(nz(d), 300, 900) * .05, .14, True)
def music(): # a quick tune in raga Bhupali's five notes, D: plucked strings, bamboo flute, tabla. 132 beats a minute, 16 bars, joins itself
    B = 60 / 132; bars = 16; d = bars * 4 * B; S = {-5: 220, -4: 246.9, -3: 185, 0: 293.7, 1: 329.6, 2: 370, 3: 440, 4: 493.9, 5: 587.3, 6: 659.3, 7: 740, 8: 880, 9: 987.8, 10: 1174.7}; L = []; ge, na, te = tabla("ge"), tabla("na"), tabla("te")
    def add(t, x, g): L.append((t % d, x * g))
    for b in range(bars):
        root = (0, 0, 3, 0, 4, 4, 3, 0)[b % 8]
        for i in range(8): st = b * 4 + i / 2; n = (root, root + 2, root + 3, root + 5, root + 3, root + 2, root + 3, root + 1)[i]; add(st * B + (.012 if i % 2 else 0), pluck(S[min(max(n, 0), 10)], .7, .45), .30 if i % 2 else .42)
        add(b * 4 * B, pluck(S[root] / 2, 1.5, .2), .75); add((b * 4 + 2) * B, pluck(S[root] / 2, 1.2, .2), .5)
        for i, h in enumerate("G.nTG.nnG.nTGGnT"): 
            if h != ".": add((b * 4 + i / 4) * B + R.uniform(0, .004), {"G": ge, "n": na, "T": te}[h], {"G": .62, "n": .20, "T": .32}[h] * (1.15 if i % 8 == 0 else 1))
        for i in range(8): add((b * 4 + i / 2 + .25) * B, bp(nz(.05), 6000, 14000) * env(.05, .002, 7), .10)
    tune = [(4, [(0, 5, 1), (1, 4, .5), (1.5, 3, .5), (2, 5, 1.5), (3.5, 6, .5), (4, 7, 1), (5, 6, .5), (5.5, 5, .5), (6, 3, 2)]), (6, [(0, 5, .5), (.5, 6, .5), (1, 7, 1), (2, 8, 1.5), (3.5, 7, .5), (4, 6, .5), (4.5, 7, .5), (5, 5, 2.6)]), (8, [(0, 8, 1.5), (1.5, 9, .5), (2, 8, .5), (2.5, 7, .5), (3, 6, 1), (4, 7, 1), (5, 6, .5), (5.5, 5, .5), (6, 4, 1), (7, 3, 1)]), (10, [(0, 3, .5), (.5, 4, .5), (1, 5, .5), (1.5, 6, .5), (2, 7, 1.5), (3.5, 6, .5), (4, 5, 1), (5, 6, 1), (6, 5, 2)]), (12, [(0, 10, 1.5), (1.5, 9, .5), (2, 8, 1), (3, 7, 1), (4, 8, 1), (5, 6, 1), (6, 7, 2)]), (14, [(0, 8, .5), (.5, 7, .5), (1, 6, .5), (1.5, 5, .5), (2, 6, .5), (2.5, 5, .5), (3, 4, .5), (3.5, 3, .5), (4, 4, 1), (5, 5, 2.6)])]
    for b, ns in tune:
        last = None
        for t, n, l in ns: add((b * 4 + t) * B, flute(S[n], l * B * .96, S.get(last)), .34); last = n
    y = np.zeros(int(d * SR) + SR * 3)
    for t, x in L: i = int(t * SR); y[i:i + len(x)] += x
    h = nz(1.2) * np.exp(-6 * T(1.2)); h = lp(h, 4200); y = y + fftconvolve(y, h / np.sqrt((h ** 2).sum()))[:len(y)] * .16; n = int(d * SR); y[:len(y) - n] += y[n:]; y = np.tanh(y[:n] / np.abs(y).max() * 1.5); save("music", y, .7, True)
sfx(); birds(); music(); print(len(os.listdir(O)), "sounds")
