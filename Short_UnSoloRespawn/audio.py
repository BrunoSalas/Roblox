# Mezcla de audio de "Un solo respawn": voz Piper + efectos sincronizados con Rodaje_UnSolo + música generada
import numpy as np, wave, json
SR = 48000; DUR = 57.5; N = int(SR * DUR)
rng = np.random.default_rng(11)
mix = np.zeros((N, 2))
def t2i(t): return int(t * SR)
def add(sig, t, gain=1.0, pan=0.0):
    i = t2i(t); s = sig * gain
    if s.ndim == 1: s = np.stack([s * (1 - max(0, pan)), s * (1 + min(0, pan))], 1)
    if i < 0: s = s[-i:]; i = 0
    j = min(N, i + len(s)); mix[i:j] += s[:j - i]
def env(n, a=0.005, r=0.05):
    e = np.ones(n); na = max(1, int(a * SR)); nr = max(1, int(r * SR))
    e[:na] = np.linspace(0, 1, na); e[-nr:] *= np.linspace(1, 0, nr); return e
def tt(d): return np.arange(int(d * SR)) / SR
def noise(d): return rng.standard_normal(int(d * SR))
def fil(x, lo=None, hi=None):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    if lo: X[f < lo] = 0
    if hi: X[f > hi] = 0
    return np.fft.irfft(X, len(x))
def rd(path):
    w = wave.open(path); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    if sr != SR: x = np.interp(np.linspace(0, len(x) - 1, int(len(x) * SR / sr)), np.arange(len(x)), x)
    return x
def sweep(d, f0, f1): t = tt(d); f = np.interp(t, [0, d], [f0, f1]); return np.sin(2 * np.pi * np.cumsum(f) / SR)
# ---------- efectos ----------
def whoosh(a, d, g, lo=300, hi=5000): t = tt(d); add(fil(noise(d), lo, hi) * np.sin(np.pi * t / d) ** 2, a, g)
def golpe(a, g=0.5): t = tt(0.6); add(fil(noise(0.6), 30, 350) * np.exp(-t * 8) * 2 + np.sin(2 * np.pi * 55 * t) * np.exp(-t * 9), a, g)
def piezas(a, n=7):
    for k in range(n):
        t = tt(0.09); f = rng.uniform(900, 2200)
        add((np.sin(2 * np.pi * f * t) + fil(noise(0.09), 1500, 7000) * 0.6) * np.exp(-t * 45), a + 0.05 + k * rng.uniform(0.04, 0.11), 0.07, rng.uniform(-0.6, 0.6))
def respawn(a):
    for k, f in enumerate((1047, 1319, 1568, 2093)):
        t = tt(0.4); add(np.sin(2 * np.pi * f * t) * np.exp(-t * 7), a + 0.06 * k, 0.05)
    add(sweep(0.7, 300, 1500) * env(int(0.7 * SR), 0.02, 0.35), a, 0.06)
def paso(a, g=0.18, pan=0): t = tt(0.1); add(fil(noise(0.1), 100, 1800) * np.exp(-t * 50) + 0.5 * np.sin(2 * np.pi * 90 * t) * np.exp(-t * 40), a, g, pan)
def boing(a, g=0.08, f0=180):
    d = 0.45; t = tt(d); f = f0 * (1 + 1.6 * np.exp(-t * 9)) * (1 + 0.04 * np.sin(2 * np.pi * 18 * t))
    add(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 6) * (1 - np.exp(-t * 300)), a, g, rng.uniform(-0.4, 0.4))
def crujido(a, d, g):
    t = tt(d); k = (np.sin(2 * np.pi * rng.uniform(25, 40) * t) > 0.6).astype(float)
    add(fil(noise(d) * k, 200, 2500) * np.sin(np.pi * t / d), a, g)
def grillos(a, b, g):
    t = tt(b - a); ch = np.sin(2 * np.pi * 4300 * t) * ((np.sin(2 * np.pi * 16 * t) > 0.6) * (np.sin(2 * np.pi * 0.9 * t) > 0)).astype(float)
    add(ch * env(len(t), 0.2, 0.3), a, g, 0.3)
whoosh(0.0, 1.05, 0.12)                                # caída del cielo
golpe(1.0, 0.55); piezas(1.0, 8); respawn(3.1)
x = 8.6
while x < 13.4: paso(x, 0.05, -0.2); x += 0.75             # paso lentísimo del vecino
x = 15.6
while x < 17.5: paso(x, 0.06, 0.2); x += 0.8                # cartero
whoosh(17.85, 0.95, 0.1); golpe(18.75, 0.5); piezas(18.75, 7); respawn(19.5)
grillos(23.4, 25.3, 0.012)                                 # silencio incómodo
t = tt(0.5); add(sweep(0.5, 2400, 2600) * env(len(t), 0.05, 0.2) * 0.4 + fil(noise(0.5), 1500, 4000) * 0.1, 25.25, 0.05)  # megáfono
crujido(30.7, 0.8, 0.12); crujido(31.7, 0.9, 0.16)
t = tt(1.4); add(fil(noise(1.4), 40, 2500) * np.exp(-t * 3) * 2.2 + np.sin(2 * np.pi * 48 * t) * np.exp(-t * 4), 32.95, 0.55)  # ¡CRAC!
for k in range(3): t = tt(0.5); add(fil(noise(0.5), 300, 3000) * np.exp(-t * 7), 33.65 + k * 0.08, 0.1, (k - 1) * 0.5)  # tablas al agua
for k in range(15): t = tt(0.08); add(np.sin(2 * np.pi * 1760 * t) * env(len(t), 0.003, 0.02), 35.42 + k / 6, 0.035)  # "1" en rojo
x = 37.95
while x < 39.3: paso(x, 0.16, 0.15 * np.sin(x * 9)); x += 0.17   # Max corre
golpe(39.75, 0.45); piezas(39.75, 7); respawn(40.7)
t = tt(2.1); add(fil(noise(2.1), 50, 500) * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t)) * env(len(t), 0.1, 0.3), 42.1, 0.12)  # ruedas
whoosh(43.95, 0.5, 0.07)
for a in (44.45, 45.05, 45.2, 45.3, 45.4, 45.5, 45.6, 45.75, 45.9, 46.0): boing(a, 0.085, rng.uniform(150, 230))
for k in range(16): boing(46.3 + k * 0.22 + rng.uniform(0, 0.1), 0.04, rng.uniform(140, 260))
t = tt(4.0); add(fil(noise(4.0), 300, 3000) * (0.6 + 0.4 * np.sin(2 * np.pi * 2.3 * t)) * env(len(t), 0.4, 0.8), 45.8, 0.045)  # festejo
for k in range(6): a = 50.0 + k * 0.6 + rng.uniform(0, 0.3); add(sweep(0.22, 3300, 4300) * env(int(0.22 * SR), 0.01, 0.08), a, 0.035, rng.uniform(-0.7, 0.7))  # pájaros
t = tt(1.8); add(sum(np.sin(2 * np.pi * f * t) for f in (233, 247, 349)) * np.exp(-t * 2) * (1 - np.exp(-t * 60)), 51.95, 0.08)  # sting ∞→1
t = tt(0.7); add(np.sin(2 * np.pi * 50 * t) * np.exp(-t * 5), 51.95, 0.4)
for k, f in enumerate((1047, 1319, 1568)): t = tt(0.6); add(np.sin(2 * np.pi * f * t) * np.exp(-t * 6), 54.95 + 0.07 * k, 0.05)  # llamado
# ---------- música ----------
def pluck(f, d=0.3): t = tt(d); return (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * 2 * f * t)) * np.exp(-t * 9)
def bajo(f, d=0.35): t = tt(d); return np.sin(2 * np.pi * f * t) * np.exp(-t * 6)
beat = 60 / 118 / 2
def melodia(a, b, notas, bajos, g=0.045, gb=0.06):
    x, k = a, 0
    while x < b:
        n = notas[k % len(notas)]
        if n: add(pluck(n), x, g, 0.2)
        if k % 2 == 0: add(bajo(bajos[(k // 2) % len(bajos)]), x, gb, -0.15)
        x += beat; k += 1
melodia(0.9, 17.6, [523, 0, 659, 523, 784, 0, 659, 587, 523, 0, 440, 494, 523, 0, 392, 0], [131, 196, 165, 196])      # pueblo raro y alegre
melodia(19.5, 23.3, [440, 0, 523, 0, 494, 0, 392, 0], [110, 165], 0.035, 0.05)                                     # incómodo
melodia(26.2, 32.9, [659, 784, 880, 784, 659, 523, 587, 659], [131, 196, 175, 196], 0.05, 0.07)                       # fiesta
for a, b in [(33.4, 37.9)]:                                                                                        # tensión
    x = a
    while x < b: p = (x - a) / (b - a); add(bajo(49, 0.2), x, 0.16 + 0.05 * p); x += 0.42 - 0.18 * p
    t = tt(b - a); add(fil(noise(b - a), 200, 900) * np.linspace(0, 1, len(t)) ** 2 * env(len(t), 0.1, 0.05), a, 0.05)
melodia(38.0, 42.0, [392, 0, 392, 440, 0, 494, 0, 523], [98, 131], 0.04, 0.07)                                     # decidido
t = tt(2.4); add(sweep(2.4, 200, 800) * np.linspace(0, 1, len(t)) ** 2 * 0.5, 42.0, 0.05)                           # subida
melodia(44.4, 49.8, [784, 659, 784, 880, 1047, 880, 784, 659], [131, 175, 196, 131], 0.05, 0.07)                      # celebración nocturna
t = tt(49.8 - 45.7); pad = sum(np.sin(2 * np.pi * f * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.25 * t + i)) for i, f in enumerate((262, 330, 392)))
add(pad * env(len(t), 0.8, 0.6), 45.7, 0.025)
t = tt(DUR - 52.0); pad = sum(np.sin(2 * np.pi * f * t) for f in (220, 262, 330)) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.3 * t))
add(pad * env(len(t), 1.0, 1.0), 52.0, 0.025)                                                                      # misterio final
# ---------- voz ----------
g = json.load(open('guion.json', encoding='utf-8'))
def voz(i, t, gn=0.9):
    v = rd(f'audio/voces/v{i:02}.wav'); out = v.copy()
    for dly, att in [(0.031, 0.12), (0.057, 0.08), (0.09, 0.05)]:
        d = int(dly * SR); out[d:] += v[:-d] * att
    add(out, t, gn)
for L in g['lineas']: voz(L['id'], L['inicio'])
# ---------- master ----------
fade = np.ones(N); nf = int(0.6 * SR); fade[-nf:] = np.linspace(1, 0, nf); mix *= fade[:, None]
vm = np.concatenate([mix[t2i(L['inicio']):t2i(L['inicio'] + L['duracion'])] for L in g['lineas'][:9]]).mean(1)
vr = 20 * np.log10(np.sqrt((vm ** 2).mean())); sc = 10 ** ((-16.5 - vr) / 20); mix *= sc
mix = np.tanh(mix * 1.1) / np.tanh(1.1) * 0.95
w = wave.open('audio/mezcla.wav', 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((np.clip(mix, -1, 1) * 32767).astype(np.int16).tobytes()); w.close()
print('mezcla ok', DUR, 's, escala', round(sc, 2))
