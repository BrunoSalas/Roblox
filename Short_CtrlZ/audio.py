# Mezcla de audio de "Cuando tienes Ctrl+Z en la vida real": voces Kokoro + efectos y música generados por código
import numpy as np, wave
SR = 48000; DUR = 60.0; N = int(SR * DUR)
rng = np.random.default_rng(9)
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
def tono(f, d, dec=6, harm=(1, 0.3)):
    t = tt(d); return sum(a * np.sin(2 * np.pi * f * (k + 1) * t) for k, a in enumerate(harm)) * np.exp(-t * dec)
def sweep(f0, f1, d):
    t = tt(d); f = np.linspace(f0, f1, len(t)); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def rd(path):
    w = wave.open(path); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    if sr != SR: x = np.interp(np.linspace(0, len(x) - 1, int(len(x) * SR / sr)), np.arange(len(x)), x)
    return x
# ---------- efectos ----------
def golpe(t, g=0.5):  # golpe seco grave
    d = tt(0.35); add(np.sin(2 * np.pi * 70 * d) * np.exp(-d * 14) + fil(noise(0.35), 60, 900) * np.exp(-d * 20) * 0.6, t, g)
def cachetada(t, g=0.6):
    d = tt(0.18); add(fil(noise(0.18), 900, 9000) * np.exp(-d * 40) + 0.4 * np.sin(2 * np.pi * 220 * d) * np.exp(-d * 30), t, g)
def click(t, g=0.35):
    d = tt(0.06); add(fil(noise(0.06), 1500, 9000) * np.exp(-d * 120) + 0.5 * np.sin(2 * np.pi * 1800 * d) * np.exp(-d * 90), t, g)
def rebobinar(t, d=0.7, g=0.22):  # cinta rebobinando: barrido descendente + chirridos
    x = sweep(1800, 300, d) * 0.6 + sweep(2400, 500, d) * 0.3
    x = x * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 28 * tt(d)))) + fil(noise(d), 2000, 7000) * 0.25
    add(x * env(len(x), 0.02, 0.1), t, g)
def glitch(t, d=0.35, g=0.18):
    x = np.sign(np.sin(2 * np.pi * 90 * tt(d))) * (rng.random(int(d * SR)) > 0.5) * 0.5 + fil(noise(d), 300, 6000) * 0.5
    add(x * env(len(x), 0.005, 0.05), t, g)
def pasos(a, b, paso=0.36, g=0.12, pan=0.2):
    x = a
    while x < b:
        d = tt(0.1); add(fil(noise(0.1), 150, 2500) * np.exp(-d * 45), x, g, pan); x += paso
# tecla cayendo + impacto + brillo
add(sweep(1400, 380, 0.8) * env(int(0.8 * SR), 0.05, 0.05), 0.0, 0.10)
add(fil(noise(0.8), 800, 6000) * np.linspace(0, 1, int(0.8 * SR)) ** 2, 0.0, 0.08)
golpe(0.8, 0.7)
for k, f in enumerate((1568, 2093, 2637)): add(tono(f, 1.2, 3, (1,)), 0.95 + 0.06 * k, 0.03)
# camión: motor acercándose, frenos, bocina
d = tt(2.8); f = 48 + 10 * np.linspace(0, 1, len(d))
motor = (np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * 0.5 + fil(noise(2.8), 40, 400)) * np.linspace(0.2, 1, len(d))
add(motor * env(len(d), 0.3, 0.4), 3.5, 0.10, -0.2)
add(fil(noise(0.6), 2500, 6000) * env(int(0.6 * SR), 0.05, 0.3) * (0.7 + 0.3 * np.sin(2 * np.pi * 40 * tt(0.6))), 5.9, 0.05)
for a in (6.3, 6.65):
    b = tt(0.28); add((np.sign(np.sin(2 * np.pi * 330 * b)) + np.sign(np.sin(2 * np.pi * 415 * b))) * env(len(b), 0.01, 0.05) * 0.5, a, 0.10)
golpe(6.95, 0.25)                    # puerta
pasos(8.0, 9.0, 0.22, 0.12, 0.3)     # Leo baja y camina
# intento 1
pasos(10.15, 10.45, 0.15, 0.1)
cachetada(10.8, 0.7)
add(sweep(900, 1500, 1.0) * env(int(1.0 * SR), 0.05, 0.2), 10.85, 0.05)   # gafas volando
add(fil(noise(0.4), 1500, 8000) * env(int(0.4 * SR), 0.01, 0.3), 11.85, 0.12)  # hojas
for p in (12.55, 17.15, 23.95): click(p + 0.05)
for a in (13.0, 17.6, 24.4): rebobinar(a); glitch(a, 0.3)
# intento 2
pasos(13.8, 14.5, 0.2, 0.1)
for k, f in enumerate((196, 247, 294, 392)): add(tono(f, 1.0, 2.5, (1, 0.5, 0.2)), 14.75 + 0.05 * k, 0.03)  # pose cool
d = tt(1.8); add((np.sign(np.sin(2 * np.pi * np.cumsum(np.linspace(40, 70, len(d))) / SR)) * 0.4 + fil(noise(1.8), 40, 500)) * env(len(d), 0.1, 0.6), 16.0, 0.11, -0.3)
add(sweep(600, 250, 0.45) * env(int(0.45 * SR), 0.01, 0.1), 16.45, 0.05)   # caída
d = tt(0.6); add(fil(noise(0.6), 100, 1800) * np.exp(-d * 7) * (1 + 0.5 * np.sin(2 * np.pi * 15 * d)), 16.9, 0.6)  # splash de lodo
golpe(16.9, 0.35)
# intento 3: grillos en el silencio incómodo
d = tt(1.3)
for k in range(2):
    c = np.sin(2 * np.pi * (4300 + 500 * k) * d) * ((np.sin(2 * np.pi * (15 + 4 * k) * d) > 0.5) * (np.sin(2 * np.pi * 1.1 * d + k) > 0)).astype(float)
    add(c * env(len(d), 0.2, 0.3), 20.4, 0.02, (-0.4, 0.4)[k])
# montaje
for a in (25.1, 27.3, 29.5, 31.7): rebobinar(a - 0.15, 0.3, 0.16); glitch(a, 0.2, 0.14); click(a - 0.2, 0.2)
add(fil(noise(0.3), 1000, 8000) * np.exp(-tt(0.3) * 10), 25.6, 0.3)                       # pop de confeti
add(sweep(600, 1200, 0.5) * env(int(0.5 * SR), 0.01, 0.2), 25.6, 0.07)                      # matasuegras
add(fil(noise(0.25), 1500, 9000) * np.exp(-tt(0.25) * 20), 28.2, 0.4); golpe(28.2, 0.3)    # desarme
for k in range(7): click(28.55 + k * 0.09 + rng.uniform(0, 0.04), 0.15)                     # piezas
for k, f in enumerate((523, 659, 784)): add(tono(f, 0.4, 5, (1, 0.4)), 30.8 + 0.08 * k, 0.04)  # saludo
for k in range(10): add(tono(880 * 2 ** (k / 12 * 1.2), 0.5, 6, (1,)), 31.75 + 0.04 * k, 0.03)  # arpa del ramo
# #27: rebobinado largo + música épica en cámara lenta
rebobinar(34.0, 0.8, 0.25); glitch(34.0, 0.3)
d = tt(8.6)
pad = sum(np.sin(2 * np.pi * f * d) for f in (98, 147, 196, 247, 294)) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.25 * d))
add(pad * env(len(d), 1.2, 0.05), 34.1, 0.035)
for a in np.arange(34.6, 42.6, 1.6):  # timbal lento
    golpe(a, 0.18)
add(fil(noise(1.0), 300, 3000) * np.linspace(0, 1, SR) ** 2, 36.0, 0.05)
golpe(37.0, 0.6); add(sweep(2000, 4000, 0.4) * env(int(0.4 * SR), 0.01, 0.3), 37.0, 0.05)  # choque de puños
for k, f in enumerate((392, 494, 587, 784)): add(tono(f, 2.0, 1.2, (1, 0.3)), 41.2 + 0.05 * k, 0.04)  # triunfo
# record scratch y silencio
d = tt(0.45); add((sweep(800, 200, 0.45) + fil(noise(0.45), 500, 4000) * 0.6) * env(len(d), 0.005, 0.1), 42.6, 0.25)
# desesperación + rotura
for k in range(6): click(47.25 + k * 0.1, 0.3)
d = tt(0.6); add(fil(noise(0.6), 1200, 11000) * np.exp(-d * 9), 47.8, 0.6); golpe(47.8, 0.4)
for k in range(10): click(48.1 + k * 0.07 + rng.uniform(0, 0.05), 0.18)
for k, f in enumerate((440, 330)): add(np.sign(np.sin(2 * np.pi * f * tt(0.22))) * env(int(0.22 * SR), 0.005, 0.03) * 0.5, 48.0 + 0.24 * k, 0.07)
# palmadas finales
cachetada(54.7, 0.55); cachetada(55.75, 0.6)
# ---------- música ----------
def pluck(f, d=0.35): t = tt(d); return (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * 2 * f * t) + 0.15 * np.sin(2 * np.pi * 3 * f * t)) * np.exp(-t * 9)
def loop(a, b, g, bpm=112):
    beat = 60 / bpm / 2; x = a; k = 0
    mel = [392, 0, 440, 392, 523, 0, 494, 440, 392, 0, 330, 392, 440, 0, 392, 0]
    bajo = [98, 98, 131, 131, 110, 110, 147, 147]
    while x < b:
        n = mel[k % 16]
        if n: add(pluck(n), x, g, 0.25)
        if k % 2 == 0: add(pluck(bajo[(k // 2) % 8], 0.4), x, g * 1.4, -0.2)
        x += beat; k += 1
loop(1.2, 12.9, 0.035)        # alegre y ligera
loop(13.7, 17.5, 0.035)
loop(18.3, 20.3, 0.03)
loop(25.1, 34.0, 0.045, 140)  # montaje más rápido
loop(56.0, DUR, 0.045, 120)   # final
# ---------- voces ----------
def voz(nom, t, g=0.95, est=1.0, pan=0.0):
    v = rd(f'audio/voces/{nom}.wav')
    if est != 1.0: v = np.interp(np.linspace(0, len(v) - 1, int(len(v) / est)), np.arange(len(v)), v)
    out = v.copy()
    for dly, att in [(0.029, 0.10), (0.051, 0.06)]:
        dd = int(dly * SR); out[dd:] += v[:-dd] * att
    add(out, t, g, pan)
VOCES = [('v01', 1.3), ('v02', 5.0), ('v03', 9.6), ('v04', 11.6), ('v05', 15.0), ('v07', 21.7), ('v08', 23.6),
         ('v09', 35.2), ('v10', 38.6), ('v11', 45.6), ('v12', 50.6), ('v13', 53.0), ('v14', 58.1)]
for n, t in VOCES: voz(n, t)
# las dos voces al mismo tiempo (Leo ajustado a la duración de Max)
lm, ll = len(rd('audio/voces/v06.wav')), len(rd('audio/voces/v06b.wav'))
voz('v06', 19.0, 0.85, 1.0, 0.25); voz('v06b', 19.0, 0.85, ll / lm, -0.25)
# campanita del llamado a suscribirse
for k, f in enumerate((1047, 1319, 1568)): add(tono(f, 0.6, 6, (1,)), 57.95 + 0.07 * k, 0.05)
# ---------- master ----------
fade = np.ones(N); nf = int(0.8 * SR); fade[-nf:] = np.linspace(1, 0, nf); mix *= fade[:, None]
vm = np.concatenate([mix[t2i(a):t2i(b)] for a, b in [(1.3, 3.9), (5.0, 9.0), (35.2, 37.0), (50.6, 51.9)]]).mean(1)
vr = 20 * np.log10(np.sqrt((vm ** 2).mean())); sc = 10 ** ((-16.5 - vr) / 20); mix *= sc
mix = np.tanh(mix * 1.1) / np.tanh(1.1) * 0.95
w = wave.open('audio/mezcla.wav', 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((np.clip(mix, -1, 1) * 32767).astype(np.int16).tobytes()); w.close()
print('mezcla ok', DUR, 's, escala', round(sc, 2))
