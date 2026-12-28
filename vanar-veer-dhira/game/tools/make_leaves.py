# our own soft leaf rustle, made with numpy: many small dry ticks and moving air. Writes assets/sound/leaves1..3.wav only; the approved sounds are not touched.
import numpy as np, wave, re
S = 44100; L = {}
def band(n, lo, hi, r):
    f = np.fft.rfft(r.normal(size=n)); q = np.fft.rfftfreq(n, 1 / S); f *= 1 / (1 + (lo / np.maximum(q, 1)) ** 4) / (1 + (q / hi) ** 4); x = np.fft.irfft(f, n); return x / np.abs(x).max()
for k in range(3):
    r = np.random.default_rng(20 + k); n = int(S * 1.7); t = np.arange(n) / S; swell = np.sin(np.pi * np.clip(t / 1.7, 0, 1) ** .7) ** 1.6
    x = band(n, 900, 5200, r) * swell * .35 * (1 + .35 * np.sin(2 * np.pi * (3.1 + k * .4) * t + k))
    for i in range(150):
        a = min(int(r.beta(2, 2.6) * (n - 3000)), n - 2600); m = int(r.integers(350, 2400)); x[a:a + m] += band(m, r.uniform(1500, 3000), r.uniform(4500, 8500), r) * np.exp(-np.arange(m) / m * 5) * np.minimum(np.arange(m) / 60, 1) * r.uniform(.05, .28) * swell[a]
    x *= np.minimum(1, (n - np.arange(n)) / 4000); x *= .55 / np.abs(x).max(); w = wave.open(f'assets/sound/leaves{k + 1}.wav', 'wb'); w.setparams((1, 2, S, 0, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
    b = x[:len(x) // 2205 * 2205].reshape(-1, 2205); L[f'leaves{k + 1}.wav'] = round(float(20 * np.log10(np.sqrt((b ** 2).mean(1)).max())), 1)
p = 'scripts/loud.gd'; s = re.sub(r', "leaves\d\.wav": [-\d.]+', '', open(p).read()); i = s.rindex('}'); open(p, 'w').write(s[:i] + ''.join(f', "{a}": {v}' for a, v in L.items()) + s[i:]); print(L)
