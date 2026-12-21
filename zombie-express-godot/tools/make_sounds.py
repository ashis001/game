"""Cuts the recorded CC0 sounds (see ASSET_LICENSES.md) into game one-shots in audio/. Usage: python3 -I tools/make_sounds.py <folder of unpacked packs> <folder of loose downloads> <audio folder> [--list]"""
import subprocess, sys, os, wave
import numpy as np
X, D, OUT = sys.argv[1:4]; SR = 44100
def load(p, pitch=1.0, af=""):
    f = (f"asetrate={int(SR*pitch)},aresample={SR}" if pitch != 1 else f"aresample={SR}") + ("," + af if af else "")
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-af", f"aresample={SR}," + f, "-ac", "1", "-f", "f32le", "-"], capture_output=True)
    a = np.frombuffer(r.stdout, "<f4").copy()
    if not len(a): print("EMPTY", p, r.stderr[-200:])
    return a
def onsets(a, gap=.35, k=.3):
    n = 441; e = np.abs(a[:len(a) // n * n]).reshape(-1, n).max(1); t = e.max() * k; o = []; last = -99
    for i, v in enumerate(e):
        if v > t and (i - last) * .01 > gap: o.append(max(0, i * n - 300))
        if v > t: last = i
    return o
def trim(a, k=.03):
    i = np.where(np.abs(a) > np.abs(a).max() * k)[0]; return a[max(0, i[0] - 200):i[-1] + 800]
def fade(a, s):
    n = min(len(a), int(s * SR)); a = a.copy(); a[-n:] *= np.linspace(1, 0, n) ** 1.6; a[:40] *= np.linspace(0, 1, 40); return a
def mix(*ps):
    n = max(int(o * SR) + len(a) for a, g, o in ps); m = np.zeros(n, "f4")
    for a, g, o in ps: i = int(o * SR); m[i:i + len(a)] += a * g
    return m
def sat(a, d=1.0): a = a / (np.abs(a).max() + 1e-9); return np.tanh(a * d) / np.tanh(d)
def save(n, a, peak=.9):
    a = a / (np.abs(a).max() + 1e-9) * peak
    with wave.open(os.path.join(OUT, n + ".wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(a, -1, 1) * 32767).astype("<i2").tobytes())
    print(n, round(len(a) / SR, 2), "rms", round(float(np.sqrt((a * a).mean())), 3))
F, C, B, Z, M = X + "/fire/Prepared SFX Library/", X + "/cc/", X + "/bang/", X + "/zom/zombies/zombie-", X + "/mon/monster_sfx_pack/monster-"
def shot(p, i, L, pitch=1.0, f=.5): a = load(p, pitch); o = onsets(a); s = o[i % len(o)]; return fade(a[s:s + int(L * SR)], f)
if "--list" in sys.argv:
    for r, _, fs in os.walk(F):
        for f in [f for f in fs if f[0] != "."]: a = load(os.path.join(r, f)); print(f, round(len(a) / SR, 1), [round(x / SR, 2) for x in onsets(a)])
    for f in ("shot/ShotgunSounds/Rack.mp3", "shot/ShotgunSounds/4 Shell Reload.mp3"): a = load(X + "/" + f); print(f, [round(x / SR, 2) for x in onsets(a, .15)])
    sys.exit()
# guns: two microphone positions give natural variation; light saturation brings the body forward
low = load(B + "cannon_01.ogg", .8)
for i in range(3):
    p = [.98, 1.03, 1.0][i]; save("ar%d" % i, sat(mix((shot(F + "AR-15/" + ("D_24P.wav", "D_32P.wav")[i % 2], i, .85, p), 1, 0), (low[:9000] / np.abs(low).max(), .18, 0)), 1.9))
    save("pistol%d" % i, sat(shot(F + "1911/" + ("A_34P.wav", "A_42P.wav")[i % 2], i, .7, [1, 1.04, .97][i]), 1.7), .82)
    rack = trim(load(X + "/shot/ShotgunSounds/Rack.mp3")); g = shot(F + "Mossberg/" + ("N_26P.wav", "N_30P.wav")[i % 2], i, 1.1, [1, .96, 1.03][i]); g = g / np.abs(g).max()
    save("shotgun%d" % i, mix((sat(mix((g, 1, 0), (low / np.abs(low).max(), .3, 0)), 2.2), 1, 0), (rack / np.abs(rack).max(), .22, .32)), .95)
save("turret", sat(shot(F + "AR-15/D_32P.wav", 0, .5, .86), 2.4))
save("reload", trim(load(D + "/assaultriflereload1_0.wav")), .8); save("reload_shotgun", fade(trim(load(X + "/shot/ShotgunSounds/4 Shell Reload.mp3")), .1), .8); save("reload_pistol", trim(load(D + "/reload.wav")), .8)
# the infected: the packs' own voices, lowered by size
for i, (n, p) in enumerate(((1, .86), (9, .8), (18, .84), (12, .78), (15, .82), (21, .8), (3, .85), (24, .8))): save("growl%d" % (i + 1), trim(load(Z + f"{n}.wav", p)), .8)
for i, n in enumerate((1, 2, 3, 4)): save("moan%d" % (i + 1), trim(load(X + f"/undead/undead-{n}.ogg", .95)), .75)
for i, n in enumerate((16, 5, 8)): save(("zdeath", "zdeath2", "zdeath3")[i], trim(load(Z + f"{n}.wav", .76)), .85)
for i, n in enumerate((7, 10, 4)): save("zhit%d" % (i + 1), trim(load(Z + f"{n}.wav", .9)), .7)
for i, n in enumerate((6, 8, 1)): save("brute%d" % (i + 1), sat(trim(load(M + f"{n}.wav", .62)), 1.5), .95)
s = trim(load(X + "/znoise/zombienoise1.ogg", 1.3)); save("scream", sat(mix((s / np.abs(s).max(), 1, 0), (trim(load(Z + "17.wav", 1.5)), .6, .04)), 1.8), .95)
save("boss", sat(mix((trim(load(M + "6.wav", .42)), 1, 0), (trim(load(X + "/znoise/zombienoise2.ogg", .6)), .7, .05)), 1.8), .98)
# impacts and tools
cr = load(X + "/split/extreme_splatter/crack12.mp3.flac"); o = onsets(cr, .25, .25); print("splats", len(o)); spl = lambda i, L=.5: fade(cr[o[i % len(o)]:o[i % len(o)] + int(L * SR)], .25)
for i in range(3): save("splat%d" % (i + 1), spl(i * 2 + 1), .85)
h = load(C + "hit_02.ogg", .8); save("hit", mix((h / np.abs(h).max(), .8, 0), (spl(2, .22) / .5, .3, 0)), .75); h = load(C + "hit_04.ogg", .8); save("crit", mix((h / np.abs(h).max(), 1, 0), (spl(3, .4) / .5, .45, 0)), .9)
ex = load(B + "bang_06.ogg", .7); e2 = load(C + "explosion.ogg", .6); save("explode", sat(mix((ex / np.abs(ex).max(), 1, 0), (e2 / np.abs(e2).max(), .9, 0), (load(B + "cannon_02.ogg", .6), .8, .02)), 2.2), .98)
sl = load(C + "slam_02.ogg", .6); save("slam", sat(mix((sl / np.abs(sl).max(), 1, 0), (load(B + "cannon_01.ogg", .6), .7, 0)), 1.8), .95)
save("saw", fade(sat(mix(*[(load(C + "tools_0%d.ogg" % (1 + k % 5), .8 + .05 * k), .9, k * .42) for k in range(7)]), 1.4), .3), .8)
save("woodbreak", sat(mix((load(C + "wooden_02.ogg", .6), 1, 0), (load(C + "slam_01.ogg", .7), .9, .06), (load(C + "wooden_03.ogg", .7), .9, .16), (load(C + "wooden_01.ogg", .55), 1, .3), (load(C + "slam_05.ogg", .6), .8, .46)), 1.5))
save("repair", mix((load(C + "tools_03.ogg"), 1, 0), (load(C + "metal_03.ogg", .9), .6, .34)), .75); save("search", mix((load(C + "wooded_box_open.ogg"), 1, 0), (load(C + "paper_02.ogg"), .5, .25)), .8)
save("crank", mix(*[(load(C + "machine_02.ogg", .8 + .06 * k), .9, k * .55) for k in range(4)]), .8); save("genstart", fade(sat(mix(*[(load(C + "machine_01.ogg", .6 + .05 * k), .5 + .05 * k, k * .22) for k in range(9)]), 1.5), .5), .85)
save("gate", fade(mix((load(C + "door_01.ogg", .6), 1, 0), (load(C + "metal_12.ogg", .6), .8, 2.6)), .4), .85); save("match", load(C + "paper_01.ogg", 1.4), .5)
save("pickup", load(C + "metal_11.ogg", 1.2), .6); save("fuel", mix((load(C + "metal_07.ogg", .8), .8, 0), (load(C + "splash_02.ogg", .9), .5, .2)), .8); save("splash", load(C + "splash_01.ogg", .9), .8); save("click", load(C + "switch_01.ogg"), .5); save("dry", load(C + "switch_01.ogg", 1.5), .6)
for i, n in enumerate(("L1", "R1", "L2", "R2", "L3", "R3")):
    save("soft%d" % i, trim(load(X + f"/foot/Fantozzi-footsteps/ogg/Fantozzi-Sand{n}.ogg")), .6); save("stone%d" % i, trim(load(X + f"/foot/Fantozzi-footsteps/ogg/Fantozzi-Stone{n}.ogg")), .6)
# still synthesised: no free recording of these was found. The ship reuses the engine's whistle, an octave down.
hn = load(os.path.join(OUT, "horn.wav"), .42); save("ship", fade(mix((hn, 1, 0), (load(os.path.join(OUT, "horn.wav"), .63), .4, 0)), .8), .9)
g = np.random.default_rng(3); n = g.normal(0, 1, int(1.6 * SR)); k = np.ones(60) / 60; n = np.convolve(n, k, "same"); t = np.arange(len(n)) / SR; fr = load(D + "/fire-1.ogg")[:len(n)]; n[:len(fr)] += fr / np.abs(fr).max() * .12; save("ignite", (n * np.minimum(t / .12, 1) * np.exp(-t * 2.4)).astype("f4"), .85)
