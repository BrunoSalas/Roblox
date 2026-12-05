# Mezcla de audio de "When you steal the BIGGEST egg in the server":
# voz de Max (Piper es_MX, audio/voces/vNN.wav) + efectos sincronizados con EscenaHG + música generada por código.
import numpy as np, wave, json
SR = 48000; DUR = 47.6; N = int(SR * DUR)
rng = np.random.default_rng(11)
mix = np.zeros((N, 2)); mus = np.zeros((N, 2))
def t2i(t): return int(t * SR)
def add(sig, t, gain=1.0, pan=0.0, dst=None):
    dst = mix if dst is None else dst
    i = t2i(t); s = sig * gain
    if s.ndim == 1: s = np.stack([s * (1 - max(0, pan)), s * (1 + min(0, pan))], 1)
    if i < 0: s = s[-i:]; i = 0
    j = min(N, i + len(s))
    if j > i: dst[i:j] += s[:j - i]
def tt(d): return np.arange(int(d * SR)) / SR
def env(n, a=0.005, r=0.05):
    e = np.ones(n); na = max(1, int(a * SR)); nr = max(1, int(r * SR))
    e[:na] = np.linspace(0, 1, na); e[-nr:] *= np.linspace(1, 0, nr); return e
def noise(d): return rng.standard_normal(int(d * SR))
def fil(x, lo=None, hi=None):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    if lo: X[f < lo] = 0
    if hi: X[f > hi] = 0
    return np.fft.irfft(X, len(x))
def sweep(d, f0, f1): t = tt(d); f = np.interp(t, [0, d], [f0, f1]); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def rd(path):
    w = wave.open(path); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    if sr != SR: x = np.interp(np.linspace(0, len(x) - 1, int(len(x) * SR / sr)), np.arange(len(x)), x)
    return x
# ---------- efectos ----------
def latido(a, g=0.5): t = tt(0.35); add(np.sin(2 * np.pi * 55 * t) * np.exp(-t * 12) + 0.6 * np.sin(2 * np.pi * 80 * t) * np.exp(-t * 18), a, g)
def paso(a, g=0.12, pan=0, pesado=False):
    d = 0.18 if pesado else 0.08; t = tt(d)
    s = fil(noise(d), 80, 2000) * np.exp(-t * (25 if pesado else 60))
    if pesado: s = s + 0.9 * np.sin(2 * np.pi * 60 * t) * np.exp(-t * 20)
    add(s, a, g, pan)
def pasos(a, b, dt, g, pesado=False):
    x = a; k = 0
    while x < b: paso(x, g, 0.25 * (1 if k % 2 else -1), pesado); x += dt; k += 1
def golpe(a, g=0.7): t = tt(0.5); add(fil(noise(0.5), 30, 600) * np.exp(-t * 9) + 1.2 * np.sin(2 * np.pi * 45 * t) * np.exp(-t * 7), a, g)
def crujido(a, g=0.12): t = tt(0.25); add(fil(noise(0.25), 1500, 6000) * (np.sin(2 * np.pi * 40 * t) > 0.3) * np.exp(-t * 8), a, g)
def whoosh(a, d, g, lo=300, hi=5000): t = tt(d); add(fil(noise(d), lo, hi) * np.sin(np.pi * t / d) ** 2, a, g)
def boing(a, g=0.25, f0=180, f1=520, d=0.45): t = tt(d); add(sweep(d, f0, f1) * np.sin(2 * np.pi * 9 * t) ** 2 * np.exp(-t * 4), a, g)
def chillido(a, g=0.3): t = tt(0.22); add(sweep(0.22, 2100, 3200) * env(len(t), 0.01, 0.08) * (1 + 0.3 * np.sin(2 * np.pi * 30 * t)), a, g)
def ding(a, g=0.15): t = tt(0.6); add((np.sin(2 * np.pi * 1320 * t) + 0.4 * np.sin(2 * np.pi * 2640 * t)) * np.exp(-t * 6), a, g)
def rugido(a, d=0.9, g=0.55):
    t = tt(d); f = 70 + 25 * np.sin(2 * np.pi * 6 * t)
    saw = 2 * ((np.cumsum(f) / SR) % 1) - 1
    s = fil(saw + 0.8 * noise(d), 40, 1800) * env(len(t), 0.04, 0.3) * (0.7 + 0.3 * np.sin(2 * np.pi * 11 * t))
    add(s, a, g)
def inhala(a, d=0.35, g=0.12): t = tt(d); add(fil(noise(d), 800, 5000) * (t / d) ** 2, a, g)
def suspiro(a, g=0.08): t = tt(0.8); add(fil(noise(0.8), 300, 2500) * np.sin(np.pi * t / 0.8) ** 2, a, g)
def grieta(a, g=0.2): t = tt(0.12); add(fil(noise(0.12), 2000, 9000) * np.exp(-t * 40), a, g)
def estallido(a, g=0.6):
    t = tt(0.7); add(fil(noise(0.7), 60, 8000) * np.exp(-t * 8) + 0.8 * np.sin(2 * np.pi * 70 * t) * np.exp(-t * 10), a, g)
    for k in range(10): add(np.sin(2 * np.pi * rng.uniform(2500, 5000) * tt(0.15)) * np.exp(-tt(0.15) * 25), a + 0.05 + k * 0.05, 0.05, rng.uniform(-0.8, 0.8))
def redoble(a, b, g0=0.03, g1=0.2):
    x = a
    while x < b:
        k = (x - a) / (b - a); t = tt(0.05)
        add(fil(noise(0.05), 150, 4000) * np.exp(-t * 60), x, g0 + (g1 - g0) * k, rng.uniform(-0.3, 0.3)); x += 0.045
def scratch(a, g=0.3): t = tt(0.35); add(fil(noise(0.35), 300, 4000) * np.abs(np.sin(2 * np.pi * 9 * t)) + 0.5 * sweep(0.35, 900, 200), a, g)
def pop(a, g=0.25): t = tt(0.12); add(np.sin(2 * np.pi * np.interp(t, [0, 0.12], [600, 1400]) * t) * np.exp(-t * 30), a, g)
def retumbo(a, d, g): t = tt(d); add(fil(noise(d), 20, 140) * env(len(t), 0.2, 0.3), a, g)
# 1. el huevo
for x in (0.15, 1.15, 2.15): latido(x, 0.45)
t = tt(0.8); add(fil(noise(0.8), 2000, 6000) * (0.5 + 0.5 * np.sin(2 * np.pi * 15 * t)) * env(len(t), 0.05, 0.1), 2.6, 0.05)  # se frota las manos
# 2. levantamiento
pasos(3.45, 4.0, 0.22, 0.08)
crujido(4.3, 0.1); whoosh(4.6, 0.7, 0.12, 100, 1500)
golpe(5.3, 0.55); crujido(5.35, 0.18)
retumbo(5.6, 3.0, 0.08)
# 3. guardián
ding(8.62, 0.12); retumbo(9.0, 0.6, 0.2); inhala(9.45, 0.35, 0.18); rugido(9.8, 0.85, 0.6)
# 4. persecución: pasos pesados de Max, pisotones del guardián, choque contra la frontera
pasos(11.4, 16.6, 0.62, 0.16, True)
pasos(11.4, 15.8, 0.45, 0.22, True)
boing(15.82, 0.3, 300, 90, 0.5); golpe(15.82, 0.35)
pasos(16.3, 17.2, 0.18, 0.18, True)
pasos(16.6, 21.0, 0.66, 0.14, True)
pasos(16.6, 20.1, 0.13, 0.06)
whoosh(17.75, 0.35, 0.12)
pasos(21.0, 25.6, 0.7, 0.13, True)
suspiro(22.95, 0.1)
# 5. llegada a la base
pasos(25.6, 26.8, 0.3, 0.14, True)
whoosh(26.85, 0.45, 0.12, 100, 2000)
golpe(27.3, 0.6); boing(27.5, 0.12, 140, 260, 0.3); boing(27.85, 0.08, 140, 240, 0.25)
golpe(27.75, 0.3)
# 6. eclosión
for x in (31.0, 32.0, 32.8): t = tt(0.5); add(fil(noise(0.5), 200, 3000) * np.abs(np.sin(2 * np.pi * 12 * t)) * np.exp(-t * 3), x, 0.12)
redoble(31.0, 34.15)
for x in (33.6, 33.8, 33.95, 34.05, 34.12): grieta(x, 0.22)
estallido(34.2, 0.55)
chillido(35.02, 0.32)
# 7. remate
scratch(38.35, 0.25)
chillido(41.62, 0.3)
pop(45.3, 0.3)
# ---------- música ----------
def nota(f, d, g, tipo="pad"):
    t = tt(d)
    if tipo == "pad": s = sum(np.sin(2 * np.pi * f * h * t) / h for h in (1, 2, 3)) * env(len(t), 0.4, 0.6)
    elif tipo == "bajo": s = (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t)) * np.exp(-t * 2.5)
    elif tipo == "metal": saw = 2 * ((f * t) % 1) - 1; s = fil(saw, 80, 2500) * env(len(t), 0.03, 0.2)
    elif tipo == "pluck": s = (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * 2 * f * t)) * np.exp(-t * 6)
    return s * g
def acorde(a, fs, d, g, tipo="pad"):
    for f in fs: add(nota(f, d, g, tipo), a, 1.0, 0, mus)
def timbal(a, g=0.4): t = tt(0.6); add(np.sin(2 * np.pi * np.interp(t, [0, 0.6], [95, 70]) * t) * np.exp(-t * 6), a, g, 0, mus)
# intro: acorde cálido sostenido (se corta antes del rugido)
acorde(0.0, (220, 277.2, 329.6), 9.5, 0.05)
# persecución épica "en cámara lenta" (70 bpm, mitad de tiempo)
B = 60 / 70
for k in range(int((25.6 - 11.4) / B)):
    a = 11.4 + k * B
    timbal(a, 0.35); timbal(a + B * 0.5, 0.15)
    raiz = (110, 110, 98, 87.3)[(k // 2) % 4]
    add(nota(raiz / 2, B, 0.35, "bajo"), a, 1.0, 0, mus)
    if k % 2 == 0: acorde(a, (raiz * 2, raiz * 2.52, raiz * 3), B * 2, 0.035, "metal")
# base: tema ligero
for k in range(5): acorde(25.7 + k * 1.05, (261.6, 329.6, 392.0), 0.9, 0.03, "pluck")
# remate y cierre: plucks juguetones
mel = (523.3, 587.3, 659.3, 523.3, 784.0, 659.3, 587.3, 523.3)
for k in range(int((47.6 - 39.9) / 0.43)):
    add(nota(mel[k % len(mel)], 0.4, 0.05, "pluck"), 39.9 + k * 0.43, 1.0, 0.2 * np.sin(k), mus)
    if k % 2 == 0: add(nota(130.8, 0.8, 0.12, "bajo"), 39.9 + k * 0.43, 1.0, 0, mus)
# silencio total de la eclosión: la música se apaga de 34.2 a 37.4
g = np.ones(N); i0, i1 = t2i(34.2), t2i(37.4); g[i0:i1] = 0
g[t2i(9.55):t2i(11.4)] = 0
mix += mus * g[:, None]
# ---------- voces (con ducking de música y efectos bajo cada línea) ----------
G = json.load(open("guion.json", encoding="utf8"))
duck = np.ones(N)
for L in G["lineas"]:
    v = rd("audio/voces/v%02d.wav" % L["id"])
    i0, i1 = t2i(L["inicio"] - 0.08), t2i(L["inicio"] + len(v) / SR + 0.1)
    duck[max(0, i0):min(N, i1)] = 0.5
k = int(0.08 * SR); duck = np.convolve(duck, np.ones(k) / k, mode="same")
mix *= duck[:, None]
for L in G["lineas"]:
    v = rd("audio/voces/v%02d.wav" % L["id"])
    add(v, L["inicio"], 0.95)
    print("voz", L["id"], L["inicio"], round(len(v) / SR, 2))
# ducking ligero de música y efectos bajo la voz no hace falta: voz al frente y limitador suave
pk = np.abs(mix).max(); mix = np.tanh(mix / pk * 1.6) * 0.9
f = np.linspace(0, 1, t2i(0.6)); mix[-len(f):] *= f[::-1, None]
w = wave.open("audio/mezcla.wav", "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((mix * 32767).astype(np.int16).tobytes()); w.close()
print("mezcla lista", DUR, "s")
