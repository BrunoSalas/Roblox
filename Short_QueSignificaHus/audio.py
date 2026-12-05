# Mezcla de "¿Qué significa hus hus hus?": voces (Kokoro + audio del meme) + efectos y música generados por código.
# uso: python audio.py  -> audio/mezcla.wav (48 kHz estéreo, 49.5 s)
import json, wave, numpy as np
SR = 48000; DUR = 49.5; N = int(DUR * SR)
rng = np.random.default_rng(7)
def media(x, w):
    c = np.cumsum(np.concatenate([[0], x])); h = w // 2
    i = np.clip(np.arange(len(x)) - h, 0, len(x)); j = np.clip(np.arange(len(x)) + w - h, 0, len(x))
    return (c[j] - c[i]) / w
def t2i(t): return int(t * SR)
def tt(d): return np.arange(int(d * SR)) / SR
def env(n, a=0.005, r=0.05):
    e = np.ones(n); na, nr = min(n, int(a * SR)), min(n, int(r * SR))
    if na: e[:na] = np.linspace(0, 1, na)
    if nr: e[-nr:] *= np.linspace(1, 0, nr)
    return e
def noise(d): return rng.standard_normal(int(d * SR))
def fil(x, lo=None, hi=None):
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    if lo: F[f < lo] = 0
    if hi: F[f > hi] = 0
    return np.fft.irfft(F, len(x))
def add(sig, t, g=1.0, pan=0.0, dst=None):
    i = t2i(t); n = min(len(sig), N - i)
    if n <= 0: return
    dst[i:i + n, 0] += sig[:n] * g * (1 - max(0, pan)); dst[i:i + n, 1] += sig[:n] * g * (1 + min(0, pan))
def rd(p):
    w = wave.open(p); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    if sr != SR: x = np.interp(np.linspace(0, len(x) - 1, int(len(x) * SR / sr)), np.arange(len(x)), x)
    return x
voces = np.zeros((N, 2)); mix = np.zeros((N, 2)); mus = np.zeros((N, 2)); amb = np.zeros((N, 2))
G = json.load(open("guion.json", encoding="utf8"))
for L in G["lineas"]:
    v = rd(f"audio/voces/v{L['id']:02}.wav"); v = v / max(1e-6, np.abs(v).max())
    g = 0.95 if "hus" in L["texto"].lower() else 0.85
    add(v, L["inicio"], g, 0, voces)
habla = np.abs(voces[:, 0]); w = int(0.25 * SR)
duck = 1 - 0.65 * np.clip(media(habla, w) * 6, 0, 1)
# ---------- efectos ----------
def whoosh(t, d=0.35, g=0.18): x = noise(d); add(fil(x, 300, 3000) * np.sin(np.linspace(0, np.pi, len(x))) ** 2, t - d * 0.5, g, 0, mix)
def pop(t, g=0.35, f=600): x = tt(0.12); add(np.sin(2 * np.pi * (f + 900 * np.exp(-x * 40)) * x) * np.exp(-x * 30), t, g, 0, mix)
def golpe(t, g=0.5, f=70, d=0.35): x = tt(d); add(np.sin(2 * np.pi * f * x * (1 + 0.5 * np.exp(-x * 20))) * np.exp(-x * 9), t, g, 0, mix)
def paso(t, g=0.06, pan=0.0): x = tt(0.07); add(fil(noise(0.07), 100, 1200) * np.exp(-x * 60), t, g, pan, mix)
def ding(t, f=1320, g=0.15, d=0.8): x = tt(d); add((np.sin(2 * np.pi * f * x) + 0.4 * np.sin(2 * np.pi * 2.01 * f * x)) * np.exp(-x * 5), t, g, 0, mix)
for t in [0.9, 1.7, 4.4, 7.3, 10.4, 14.0, 18.0, 20.6, 28.6, 36.0]: whoosh(t)
pop(2.5, 0.45); golpe(2.5, 0.35)                         # HUS HUS HUS en grande
for k in range(6): paso(0.1 + k * 0.35, 0.05, -0.2)      # Max llega a la plaza
ding(4.45, 1568, 0.12)                                    # campanita de la panadería
pop(5.9, 0.2, 400)                                        # el pan cambia de mano
for k in range(10): paso(16.35 + k * 0.18, 0.07, 0.3)    # el cartero sale corriendo
whoosh(16.4, 0.5, 0.25)
# el chile
x = tt(0.18); add(fil(noise(0.18), 800, 6000) * np.exp(-x * 25), 24.05, 0.35, 0, mix)   # ñam
x = tt(1.0); add(fil(noise(1.0), 2000, 9000) * env(len(x), 0.05, 0.2) * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * x)), 24.2, 0.22, 0, mix)  # vapor
x = tt(1.0); add(np.sin(2 * np.pi * (900 + 1400 * x) * x) * env(len(x), 0.05, 0.1), 24.2, 0.08, 0, mix)  # silbato de tetera
# desarme y respawn
golpe(25.2, 0.7, 55, 0.6); pop(25.2, 0.4, 300)
x = noise(0.5); add(fil(x, 200, 4000) * np.exp(-tt(0.5) * 8), 25.2, 0.35, 0, mix)
for k in range(9): x = tt(0.06); add(np.sin(2 * np.pi * (500 + 120 * k) * x) * np.exp(-x * 50), 25.5 + k * 0.08, 0.12, (k % 3 - 1) * 0.4, mix)
for k, f in enumerate([523, 659, 784, 1047]): ding(26.5 + k * 0.07, f, 0.12, 0.6)
pop(32.0, 0.25, 500)
pop(33.6, 0.3, 450)
for k in range(14): paso(34.8 + k * 0.1, 0.05, (k % 5 - 2) * 0.3)  # todos se van
# ---------- ambiente ----------
pajaros = np.zeros(N)
for k in range(40):
    t0 = rng.uniform(0, 28.0); x = tt(0.12); f = rng.uniform(2800, 4200)
    s = np.sin(2 * np.pi * (f + 600 * np.sin(2 * np.pi * 18 * x)) * x) * np.exp(-x * 20) * 0.02
    i = t2i(t0); pajaros[i:i + len(s)] += s[:N - i]
murmullo = fil(noise(DUR), 150, 900) * 0.05
gm_ = np.zeros(N); gm_[:t2i(4.4)] = 1; gm_[t2i(7.3):t2i(10.4)] = 1; gm_[t2i(28.6):t2i(35.2)] = 1
gm_ = media(gm_, int(0.2 * SR))
tt_ = np.arange(N) / SR
grillos = np.zeros(N)
for c in range(3):
    f = 4200 + c * 380
    grillos += np.sin(2 * np.pi * f * tt_) * (np.sin(2 * np.pi * (2.3 + c * 0.4) * tt_) > 0.6) * (0.5 + 0.5 * np.sin(2 * np.pi * 37 * tt_)) * 0.01
noche = np.clip((tt_ - 35.4) / 0.8, 0, 1)
a = pajaros * (1 - noche) + murmullo * gm_ + grillos * noche
amb[:, 0] += a; amb[:, 1] += np.roll(a, 97)
# ---------- música: ukelele/pizzicato alegre de día, tarde más lenta, noche suave ----------
def nota(t, f, g, d=0.3, pan=0.0):
    x = tt(d); s = (np.sin(2 * np.pi * f * x) + 0.5 * np.sin(2 * np.pi * 2 * f * x) + 0.2 * np.sin(2 * np.pi * 3 * f * x)) * np.exp(-x * 9)
    add(s, t, g, pan, mus)
PROG = [(261.6, 329.6, 392.0), (196.0, 246.9, 293.7), (220.0, 261.6, 329.6), (174.6, 220.0, 261.6)]
B = 0.3; t = 0.0; nb = 0
while t < 28.4:
    c = PROG[(nb // 8) % 4]
    nota(t, c[nb % 3] * (2 if nb % 4 == 3 else 1), 0.05, 0.25, 0.2 if nb % 2 else -0.2)
    if nb % 4 == 0: nota(t, c[0] / 2, 0.06, 0.5)
    t += B; nb += 1
# pausa cómica en el desarme
t = 28.6; nb = 0
while t < 35.2:
    c = PROG[(nb // 6) % 4]; nota(t, c[nb % 3], 0.045, 0.4); t += 0.42; nb += 1
t = 36.0; nb = 0
MEL = [392.0, 329.6, 293.7, 261.6, 293.7, 329.6, 261.6, 196.0]
while t < DUR - 0.5:
    nota(t, MEL[nb % len(MEL)], 0.04, 0.9); t += 0.8; nb += 1
gm = np.ones(N); gm[t2i(25.1):t2i(26.4)] = 0.15
gm[t2i(DUR - 1.2):] *= np.linspace(1, 0, N - t2i(DUR - 1.2))
gm = media(gm, int(0.15 * SR))
total = voces + mix + amb * (0.6 + 0.4 * duck)[:, None] + mus * (gm * (0.4 + 0.6 * duck))[:, None]
total[t2i(DUR - 0.6):] *= np.linspace(1, 0, N - t2i(DUR - 0.6))[:, None]
pk = np.abs(total).max(); total = np.tanh(total / pk * 1.15) * 0.92
with wave.open("audio/mezcla.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((total * 32767).astype(np.int16).tobytes())
print("mezcla lista", total.shape[0] / SR, "s")
