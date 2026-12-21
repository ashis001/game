"""Synthesises every sound effect and the two music loops as 16-bit mono WAVs (original, procedural).
python3 tools/gen_audio.py"""
import numpy as np, wave, os

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)

def t(d):
    return np.arange(int(SR * d)) / SR

def env(n, a=0.005, r=0.2, curve=3.0):
    x = np.arange(n) / SR
    e = np.minimum(1.0, x / max(a, 1e-4))
    d = n / SR
    e *= np.clip(1.0 - (x - a) / max(d - a, 1e-4), 0, 1) ** curve
    return e

def noise(d):
    return rng.uniform(-1, 1, int(SR * d))

def lp(x, k=0.2):
    y = np.zeros_like(x); acc = 0.0
    for i, v in enumerate(x):
        acc += k * (v - acc); y[i] = acc
    return y

def sweep(f0, f1, d, shape="sine"):
    tt = t(d)
    f = np.geomspace(f0, f1, len(tt))
    ph = np.cumsum(2 * np.pi * f / SR)
    if shape == "saw":
        return 2 * ((ph / (2 * np.pi)) % 1.0) - 1
    if shape == "square":
        return np.sign(np.sin(ph))
    return np.sin(ph)

def save(name, x, gain=0.8):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    x = x / m * gain
    # tiny fade to avoid clicks
    f = min(200, len(x) // 4)
    x[:f] *= np.linspace(0, 1, f); x[-f:] *= np.linspace(1, 0, f)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[:len(p)] += p
    return out

def pad(x, d):
    return np.concatenate([np.zeros(int(SR * d)), x])

# ---------------- combat
save("bolt", sweep(1800, 300, 0.22, "saw") * env(int(SR * 0.22), 0.002, 0.2) * 0.6 + lp(noise(0.22), 0.4) * env(int(SR * 0.22), 0.001, 0.1, 6) * 0.5)
save("bolt_small", sweep(2400, 700, 0.12, "square") * env(int(SR * 0.12), 0.001, 0.1, 4) * 0.5, 0.55)
save("missile", lp(noise(0.6), 0.15) * env(int(SR * 0.6), 0.05, 0.6, 1.5) + sweep(300, 900, 0.6) * 0.2 * env(int(SR * 0.6)))
boom = lp(noise(0.9), 0.07) * env(int(SR * 0.9), 0.002, 0.9, 2.5) + sweep(120, 35, 0.9) * env(int(SR * 0.9), 0.002, 0.9, 2) * 0.9
save("explosion", boom, 0.9)
save("explosion_big", mix(lp(noise(1.6), 0.04) * env(int(SR * 1.6), 0.003, 1.6, 2.0), sweep(90, 25, 1.6) * env(int(SR * 1.6), 0.002, 1.6, 1.5) * 1.2,
                          pad(lp(noise(0.8), 0.2) * env(int(SR * 0.8), 0.001, 0.8, 4) * 0.4, 0.05)), 0.95)
crack = noise(0.45) * env(int(SR * 0.45), 0.001, 0.45, 5) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 37 * t(0.45))))
save("lightning", mix(crack, lp(noise(0.45), 0.3) * env(int(SR * 0.45), 0.001, 0.45, 3) * 0.6))
save("thunder", lp(lp(noise(2.0), 0.05), 0.2) * env(int(SR * 2.0), 0.02, 2.0, 1.2) * (1 + 0.5 * np.sin(2 * np.pi * 3 * t(2.0))), 0.9)
whoosh = lp(noise(0.35), 0.25) * np.sin(np.pi * np.linspace(0, 1, int(SR * 0.35))) ** 2
save("disc", mix(whoosh, sweep(500, 1400, 0.35) * 0.25 * env(int(SR * 0.35), 0.05, 0.35, 1)))
save("disc_hit", mix(sweep(1400, 900, 0.18) * env(int(SR * 0.18), 0.001, 0.18, 3), sweep(2100, 1700, 0.18) * 0.6 * env(int(SR * 0.18), 0.001, 0.18, 3),
                     noise(0.05) * env(int(SR * 0.05), 0.001, 0.05, 2) * 0.5))
save("web", mix(sweep(900, 250, 0.2, "saw") * env(int(SR * 0.2), 0.001, 0.2, 2) * 0.4, lp(noise(0.2), 0.5) * env(int(SR * 0.2), 0.001, 0.2, 3)))
save("beam", mix(sweep(220, 260, 0.9, "saw") * 0.35, sweep(440, 520, 0.9) * 0.4, lp(noise(0.9), 0.3) * 0.2) * env(int(SR * 0.9), 0.03, 0.9, 0.7))
save("charge", sweep(120, 1600, 1.0, "saw") * env(int(SR * 1.0), 0.6, 1.0, 0.3) * 0.5 + lp(noise(1.0), 0.2) * np.linspace(0, 0.4, int(SR)))
save("hit_metal", mix(sweep(1200, 600, 0.12, "square") * env(int(SR * 0.12), 0.001, 0.12, 4) * 0.4, noise(0.06) * env(int(SR * 0.06), 0.001, 0.06, 3)), 0.5)
save("hit_flesh", lp(noise(0.14), 0.12) * env(int(SR * 0.14), 0.001, 0.14, 3) + sweep(200, 90, 0.14) * env(int(SR * 0.14), 0.001, 0.14, 2) * 0.6, 0.55)
save("die_robot", mix(sweep(900, 60, 0.6, "square") * env(int(SR * 0.6), 0.001, 0.6, 1.5) * 0.4, lp(noise(0.5), 0.15) * env(int(SR * 0.5), 0.001, 0.5, 2)), 0.6)
save("die_alien", mix(sweep(500, 90, 0.55, "saw") * env(int(SR * 0.55), 0.01, 0.55, 1.2) * (1 + 0.6 * np.sin(2 * np.pi * 28 * t(0.55))), lp(noise(0.55), 0.1) * 0.3 * env(int(SR * 0.55))), 0.55)
save("spire_hit", mix(sweep(160, 90, 0.5) * env(int(SR * 0.5), 0.002, 0.5, 2), sweep(1600, 1500, 0.5) * 0.15 * env(int(SR * 0.5), 0.001, 0.5, 3), lp(noise(0.3), 0.2) * 0.3 * env(int(SR * 0.3))), 0.7)
save("deploy", mix(sweep(200, 1200, 0.35) * env(int(SR * 0.35), 0.2, 0.35, 0.5) * 0.4, pad(boom[:int(SR * 0.5)] * 0.7, 0.3)), 0.8)
save("ult", mix(sweep(150, 2400, 0.8, "saw") * env(int(SR * 0.8), 0.6, 0.8, 0.5) * 0.4, pad(lp(noise(0.8), 0.1) * env(int(SR * 0.8), 0.001, 0.8, 2), 0.6)), 0.85)
save("grenade", mix(sweep(600, 200, 0.25) * env(int(SR * 0.25), 0.001, 0.25, 2) * 0.5, lp(noise(0.25), 0.4) * 0.3 * env(int(SR * 0.25))))
save("enemy_shot", sweep(1300, 400, 0.14, "saw") * env(int(SR * 0.14), 0.001, 0.14, 3), 0.35)
save("roar", mix(lp(noise(2.2), 0.08) * env(int(SR * 2.2), 0.2, 2.2, 1.5), sweep(70, 45, 2.2, "saw") * 0.6 * env(int(SR * 2.2), 0.3, 2.2, 1.2) * (1 + 0.5 * np.sin(2 * np.pi * 9 * t(2.2)))), 0.9)

# ---------------- UI / flow
save("click", sweep(1800, 1200, 0.05) * env(int(SR * 0.05), 0.001, 0.05, 3), 0.4)
save("confirm", mix(sweep(660, 660, 0.12) * env(int(SR * 0.12), 0.002, 0.12, 2), pad(sweep(990, 990, 0.18) * env(int(SR * 0.18), 0.002, 0.18, 2), 0.08)), 0.45)
save("deny", sweep(220, 180, 0.2, "square") * env(int(SR * 0.2), 0.002, 0.2, 2), 0.35)
save("coin", mix(sweep(1320, 1320, 0.08) * env(int(SR * 0.08)), pad(sweep(1760, 1760, 0.2) * env(int(SR * 0.2), 0.001, 0.2, 2), 0.06)), 0.4)
horn = sum(sweep(f, f * 0.99, 1.4, "saw") for f in (110, 165, 220)) * env(int(SR * 1.4), 0.15, 1.4, 1.0)
save("wave", lp(horn, 0.08), 0.7)
save("warning", np.concatenate([sweep(880, 660, 0.25, "square") * env(int(SR * 0.25), 0.01, 0.25, 1)] * 3) * 0.6, 0.5)
def chord(fs, d, shape="sine"):
    return sum(sweep(f, f, d, shape) for f in fs) * env(int(SR * d), 0.02, d, 1.5)
save("victory", np.concatenate([chord([523, 659, 784], 0.3), chord([587, 740, 880], 0.3), chord([659, 784, 988, 1319], 1.4)]), 0.6)
save("defeat", np.concatenate([chord([392, 466, 587], 0.5, "saw"), chord([349, 415, 523], 0.5, "saw"), chord([262, 311, 392], 1.6, "saw")]) , 0.45)

# ---------------- music: two loops (battle 120bpm, menu ambient)
def music(bpm, bars, prog, bass_pat, lead, kick=True, dark=0.0):
    beat = 60.0 / bpm
    total = bars * 4 * beat
    n = int(SR * total)
    out = np.zeros(n)
    tt = np.arange(n) / SR
    for b in range(bars):
        root = prog[b % len(prog)]
        start = int(b * 4 * beat * SR)
        seg = int(4 * beat * SR)
        # pad chord
        for iv in (0, 3 + (0 if dark else 1), 7, 12):
            f = 55 * 2 ** ((root + iv) / 12) * 2
            ph = 2 * np.pi * f * tt[start:start + seg]
            out[start:start + seg] += 0.06 * (np.sin(ph) + 0.4 * np.sin(ph * 1.003 + 0.4))
        # bass
        for i, st in enumerate(bass_pat):
            if st is None:
                continue
            s0 = start + int(i * beat * 0.5 * SR); ln = int(beat * 0.45 * SR)
            f = 55 * 2 ** ((root + st) / 12)
            x = sweep(f, f, ln / SR, "saw")
            out[s0:s0 + ln] += lp(x, 0.08) * env(ln, 0.005, ln / SR, 1.5)[:len(x)] * 0.35
        # lead arpeggio
        for i, st in enumerate(lead):
            if st is None:
                continue
            s0 = start + int(i * beat * 0.25 * SR); ln = int(beat * 0.22 * SR)
            f = 220 * 2 ** ((root + st) / 12)
            x = sweep(f, f, ln / SR, "square") * 0.5 + sweep(f * 2, f * 2, ln / SR) * 0.5
            out[s0:s0 + ln] += x * env(ln, 0.002, ln / SR, 2) * 0.07
        if kick:
            for k in range(4):
                s0 = start + int(k * beat * SR); ln = int(0.25 * SR)
                out[s0:s0 + ln] += sweep(140, 40, 0.25) * env(ln, 0.001, 0.25, 3) * 0.55
                hs = s0 + int(beat * 0.5 * SR); hl = int(0.05 * SR)
                out[hs:hs + hl] += noise(0.05) * env(hl, 0.001, 0.05, 4) * 0.12
            for k in (1, 3):
                s0 = start + int(k * beat * SR); ln = int(0.18 * SR)
                out[s0:s0 + ln] += lp(noise(0.18), 0.5) * env(ln, 0.001, 0.18, 3) * 0.22
    return out

battle = music(124, 8, [0, 0, -4, -2, 0, 0, 3, -2], [0, 0, 12, 0, 0, 12, 7, 10], [0, 7, 12, 15, 12, 7, 3, 7, 0, 7, 12, 19, 15, 12, 7, 3], kick=True, dark=1)
save("music_battle", battle, 0.55)
menu = music(80, 8, [0, -4, -7, -2], [0, None, None, None, 7, None, None, None], [12, None, 19, None, 15, None, None, None, 12, None, 22, None, 19, None, None, None], kick=False, dark=1)
save("music_menu", lp(menu, 0.5), 0.5)
print("audio ok", len(os.listdir(OUT)))
