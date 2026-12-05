# Mezcla de audio de "Todos de fiesta... menos yo": voz Piper + efectos sincronizados con Rodaje_FH + música generada
import numpy as np, wave, json
SR = 48000; DUR = 52.5; N = int(SR * DUR)
rng = np.random.default_rng(23)
mix = np.zeros((N, 2))
def t2i(t): return int(t * SR)
def add(sig, t, gain=1.0, pan=0.0):
    i = t2i(t); s = sig * gain
    if s.ndim == 1: s = np.stack([s * (1 - max(0, pan)), s * (1 + min(0, pan))], 1)
    if i < 0: s = s[-i:]; i = 0
    j = min(N, i + len(s))
    if j > i: mix[i:j] += s[:j - i]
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
def patada(a, g=0.45): t = tt(0.25); add(fil(noise(0.25), 60, 1500) * np.exp(-t * 30) + 0.8 * np.sin(2 * np.pi * 95 * t) * np.exp(-t * 25), a, g)
def red(a, g=0.22): t = tt(0.6); add(fil(noise(0.6), 800, 6000) * np.exp(-t * 6) * (1 - np.exp(-t * 80)), a, g, 0.2)
def paso(a, g=0.08, pan=0): t = tt(0.08); add(fil(noise(0.08), 150, 2500) * np.exp(-t * 60), a, g, pan)
def correr(a, b, g=0.07, dt=0.16):
    x = a
    while x < b: paso(x, g, 0.2 * np.sin(x * 7)); x += dt
def silbato(a, d=0.5, g=0.12):
    t = tt(d); f = 2900 + 120 * np.sin(2 * np.pi * 38 * t)
    add(np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.01, 0.08) + fil(noise(d), 2500, 4000) * 0.15, a, g)
def multitud(a, d, g, lo=300, hi=2500, sube=False):
    t = tt(d); e = env(len(t), 0.15, 0.4)
    if sube: e *= np.clip(t / (d * 0.3), 0, 1)
    add(fil(noise(d), lo, hi) * (0.7 + 0.3 * np.sin(2 * np.pi * 3.1 * t)) * e, a, g)
def risas(a, b, g=0.05):
    x = a
    while x < b:
        f = rng.uniform(250, 420); d = 0.12; t = tt(d)
        add((np.sin(2 * np.pi * f * t) + 0.5 * fil(noise(d), 400, 3000)) * np.sin(np.pi * t / d) ** 2, x, g, rng.uniform(-0.6, 0.6))
        x += rng.uniform(0.13, 0.22)
def oooh(a, g=0.07): t = tt(1.0); add(fil(noise(1.0), 200, 900) * np.sin(np.pi * t) ** 2 * (1 - 0.3 * t), a, g)
def megafono(a, d=0.9, g=0.05): t = tt(d); add(fil(noise(d), 900, 3500) * (0.5 + 0.5 * (np.sin(2 * np.pi * 7 * t) > 0)) * env(len(t), 0.02, 0.1), a, g)
def whoosh(a, d, g, lo=300, hi=5000): t = tt(d); add(fil(noise(d), lo, hi) * np.sin(np.pi * t / d) ** 2, a, g)
def jadeo(a, g=0.05):  # aire de esfuerzo bajo cada "hus"
    for k in range(3): t = tt(0.16); add(fil(noise(0.16), 500, 4000) * np.sin(np.pi * t / 0.16) ** 2, a + k * 0.22, g)
# fiesta inicial (0 - 2.4)
multitud(0.0, 2.4, 0.05)
# entrenamiento: ciclos de 2 s (patea a +1.6, red a +1.88)
for s in (3.9, 5.9, 7.9, 9.9, 16.4, 18.4, 46.0):
    fin = s + 1.6
    if s == 46.0: fin = min(fin, 47.7)
    correr(s, fin, 0.06)
    if s + 1.6 < (47.7 if s == 46.0 else 99): patada(s + 1.6); red(s + 1.88)
for a in (5.0, 9.0, 16.6, 46.1): jadeo(a, 0.035)
risas(12.6, 16.3, 0.045)
t = tt(1.2); add(fil(noise(1.2), 400, 9000) * env(len(t), 0.1, 0.2), 16.4, 0.09)  # lluvia
for k in range(5): a = 18.85 + k * 0.22; add(sweep(0.2, 3300, 4200) * env(int(0.2 * SR), 0.01, 0.08), a, 0.03, rng.uniform(-0.7, 0.7))  # pájaros amanecer
whoosh(19.85, 0.3, 0.08)
megafono(20.9, 0.8); megafono(21.9, 0.6)
silbato(24.0, 0.7)
multitud(24.0, 7.5, 0.025, 200, 1200)
for n, tg in (("R1", 25.4), ("R2", 27.6), ("R3", 29.8)):
    correr(tg - 1.4, tg - 0.25, 0.05); patada(tg - 0.25, 0.4); red(tg, 0.2); oooh(tg + 0.1, 0.06)
# silencio incómodo con grillos tras el 0-3
t = tt(1.7); ch = np.sin(2 * np.pi * 4300 * t) * ((np.sin(2 * np.pi * 16 * t) > 0.6) * (np.sin(2 * np.pi * 0.9 * t) > 0)).astype(float)
add(ch * env(len(t), 0.2, 0.3), 30.0, 0.012, 0.3)
correr(31.0, 31.8, 0.08, 0.14)
for k, g0 in enumerate((31.8, 33.7, 35.6, 37.5)):
    correr(g0, g0 + 1.5, 0.08, 0.14); patada(g0 + 1.5, 0.55); red(g0 + 1.75, 0.25)
    multitud(g0 + 1.8, 1.6, 0.05 + 0.025 * k, 300, 3000, True)
whoosh(38.3, 0.6, 0.08)
silbato(40.6, 0.35); silbato(41.0, 0.35); silbato(41.4, 0.9)
multitud(39.3, 4.1, 0.13, 300, 3500)
multitud(43.4, 2.6, 0.06)
for k, f in enumerate((1047, 1319, 1568)): t = tt(0.6); add(np.sin(2 * np.pi * f * t) * np.exp(-t * 6), 50.0 + 0.07 * k, 0.05)  # llamado
# ---------- música ----------
BPM = 124; b = 60 / BPM
def bombo(a, g=0.22): t = tt(0.3); add(np.sin(2 * np.pi * np.cumsum(60 + 90 * np.exp(-t * 30)) / SR) * np.exp(-t * 9), a, g)
def hat(a, g=0.03): t = tt(0.05); add(fil(noise(0.05), 6000, 14000) * np.exp(-t * 80), a, g, 0.3)
def clap(a, g=0.05): t = tt(0.15); add(fil(noise(0.15), 900, 5000) * np.exp(-t * 25), a, g, -0.1)
def synth(f, d, g=1.0): t = tt(d); w = 2 * ((t * f) % 1) - 1; return fil(w, None, 3000) * env(len(t), 0.005, 0.08) * g
def fiesta(a, z, g=1.0):  # beat de fiesta
    k = 0; x = a; prog = [220, 220, 175, 196]
    while x < z:
        bombo(x, 0.22 * g); hat(x + b / 2, 0.03 * g)
        if k % 2 == 1: clap(x, 0.05 * g)
        f = prog[(k // 4) % 4]
        add(synth(f * 2, b * 0.45), x + b / 2, 0.03 * g); add(synth(f / 2, b * 0.9), x, 0.05 * g)
        x += b; k += 1
fiesta(0.0, 2.4)
t = tt(1.4); add(fil(noise(1.4), 100, 600) * np.exp(-t * 2) * 0.4, 2.4, 0.08)  # corte seco al "menos yo"
def pulso(a, z, f=55, g=0.12, per=0.5):  # latido de entrenamiento
    x = a
    while x < z: t = tt(0.25); add(np.sin(2 * np.pi * f * t) * np.exp(-t * 14), x, g); add(np.sin(2 * np.pi * f * t) * np.exp(-t * 14), x + 0.16, g * 0.6); x += per
pulso(3.9, 12.6, 55, 0.14, 0.5)
t = tt(12.6 - 3.9); add(sum(np.sin(2 * np.pi * f * t) for f in (110, 165, 220)) * env(len(t), 1.0, 0.5) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.25 * t)), 3.9, 0.012)
pulso(16.4, 20.0, 55, 0.12, 0.42)
t = tt(4.0); add(sweep(4.0, 220, 440) * env(len(t), 0.5, 0.5) * 0.4, 20.0, 0.03)  # anuncio
def marcha(a, z, notas, g=0.04):
    x = a; k = 0
    while x < z:
        n = notas[k % len(notas)]
        if n: add(synth(n, b * 0.4), x, g)
        if k % 2 == 0: bombo(x, 0.1)
        x += b / 2; k += 1
marcha(24.0, 29.9, [330, 0, 330, 392, 0, 330, 294, 0], 0.025)  # partido torpe
pulso(31.0, 31.8, 49, 0.18, 0.25)
marcha(31.8, 39.3, [440, 523, 659, 523, 440, 523, 659, 784], 0.035)  # remontada
for g0 in (33.55, 35.45, 37.35, 39.25):
    for k, f in enumerate((523, 659, 784)): add(synth(f, 0.25), g0 + 0.06 * k, 0.04)
fiesta(39.3, 46.0, 1.1)
t = tt(DUR - 46.0); pad = sum(np.sin(2 * np.pi * f * t) for f in (220, 277, 330)) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.3 * t))
add(pad * env(len(t), 0.8, 1.0), 46.0, 0.02)
pulso(46.0, 47.7, 55, 0.12, 0.5)
# ---------- voz ----------
g = json.load(open('guion.json', encoding='utf-8'))
def voz(i, t, gn=0.9):
    v = rd(f'audio/voces/v{i:02}.wav'); out = v.copy()
    for dly, att in [(0.031, 0.12), (0.057, 0.08), (0.09, 0.05)]:
        d = int(dly * SR); out[d:] += v[:-d] * att
    add(out, t, gn)
for L in g['lineas']: voz(L['id'], L['inicio'], 1.05 if L['id'] in (8, 9, 10, 11) else 0.9)
# ---------- master ----------
fade = np.ones(N); nf = int(0.6 * SR); fade[-nf:] = np.linspace(1, 0, nf); mix *= fade[:, None]
vm = np.concatenate([mix[t2i(L['inicio']):t2i(L['inicio'] + L['duracion'])] for L in g['lineas']]).mean(1)
vr = 20 * np.log10(np.sqrt((vm ** 2).mean())); sc = 10 ** ((-16.5 - vr) / 20); mix *= sc
mix = np.tanh(mix * 1.1) / np.tanh(1.1) * 0.95
w = wave.open('audio/mezcla.wav', 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((np.clip(mix, -1, 1) * 32767).astype(np.int16).tobytes()); w.close()
print('mezcla ok', DUR, 's, escala', round(sc, 2))
