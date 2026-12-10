# Mezcla de "When the police ask for Robux": voces Kokoro + efectos y música generados por código.
# Salida: audio/mezcla.wav (48 kHz estéreo, 61.8 s)
import numpy as np, wave, json
SR = 48000; DUR = 61.8; N = int(SR * DUR)
rng = np.random.default_rng(11)
mix = np.zeros((N, 2)); mus = np.zeros((N, 2)); amb = np.zeros((N, 2)); voces = np.zeros((N, 2))
def t2i(t): return int(t * SR)
def tt(d): return np.arange(int(d * SR)) / SR
def env(n, a=0.005, r=0.05):
    e = np.ones(n); na = max(1, min(n, int(a * SR))); nr = max(1, min(n, int(r * SR)))
    e[:na] = np.linspace(0, 1, na); e[-nr:] *= np.linspace(1, 0, nr); return e
def noise(d): return rng.standard_normal(int(d * SR))
def fil(x, lo=None, hi=None):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    if lo: X[f < lo] = 0
    if hi: X[f > hi] = 0
    return np.fft.irfft(X, len(x))
def add(sig, t, g=1.0, pan=0.0, dst=None):
    dst = mix if dst is None else dst
    i = t2i(t); s = sig * g
    if s.ndim == 1: s = np.stack([s * (1 - max(0, pan)), s * (1 + min(0, pan))], 1)
    j = min(N, i + len(s))
    if j > i: dst[i:j] += s[:j - i]
def rd(p):
    w = wave.open(p); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    if sr != SR: x = np.interp(np.linspace(0, len(x) - 1, int(len(x) * SR / sr)), np.arange(len(x)), x)
    return x
# ---------- voces ----------
G = json.load(open("guion.json", encoding="utf8"))
PAN = {"Max": 0.0, "Chavez": -0.12, "Ramos": 0.12, "TTS": 0.0}
for L in G["lineas"]:
    v = rd(f"audio/voces/v{L['id']:02}.wav"); v = v / max(1e-6, np.abs(v).max())
    add(v, L["inicio"], 0.82 if L["quien"] != "TTS" else 0.9, PAN[L["quien"]], voces)
k = int(0.15 * SR); hv = np.convolve(np.abs(voces[:, 0]), np.ones(k) / k, mode="same"); duck = 1 - 0.7 * np.clip(hv / 0.07, 0, 1)
# ---------- efectos ----------
def golpe(t, g=0.5, f=70, d=0.35): x = tt(d); add(np.sin(2 * np.pi * f * x * (1 + 0.5 * np.exp(-x * 20))) * np.exp(-x * 9), t, g)
def whoosh(t, d=0.35, g=0.18): x = noise(d); add(fil(x, 300, 4000) * np.sin(np.linspace(0, np.pi, len(x))) ** 2, t - d * 0.5, g)
def paso(t, g=0.06, pan=0.0): x = tt(0.08); add(fil(noise(0.08), 100, 1400) * np.exp(-x * 55), t, g, pan)
def ding(t, f=1320, g=0.15, d=0.8): x = tt(d); add((np.sin(2 * np.pi * f * x) + 0.4 * np.sin(2 * np.pi * 2.01 * f * x)) * np.exp(-x * 5), t, g)
def sirena(t, d, g, rapida=False):
    x = tt(d)
    if rapida: f = 950 + 450 * np.sign(np.sin(2 * np.pi * 3.0 * x))
    else: f = 700 + 600 * (0.5 - 0.5 * np.cos(2 * np.pi * x / d))
    s = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * 0.5 + np.sin(2 * np.pi * np.cumsum(f) / SR)
    add(fil(s, 300, 4000) * env(len(x), 0.05, 0.25), t, g)
def caja(t, g=0.3):   # caja registradora (donación)
    x = tt(0.6); add((np.sin(2 * np.pi * 2093 * x) + np.sin(2 * np.pi * 2637 * x)) * np.exp(-x * 7), t, g)
    x = tt(0.12); add(fil(noise(0.12), 2000, 9000) * np.exp(-x * 30), t - 0.08, g * 0.6)
# scooter eléctrico: zumbido que baja al frenar
x = tt(6.3); f = 180 + 60 * np.clip((4.9 - x) / 4.9, 0, 1) * (x < 4.9) + 180 * np.clip((6.2 - x) / 1.3, 0, 1) * (x >= 4.9) * 0.4
zz = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.3 * np.sin(2 * np.pi * np.cumsum(2 * f) / SR)
amp = np.where(x < 4.9, 1, np.clip((6.2 - x) / 1.3, 0, 1)); add(fil(zz, 60, 1500) * amp * env(len(x), 0.3, 0.2), 0, 0.06)
add(fil(noise(6.3), 200, 2500) * amp * 0.5, 0, 0.04)                 # viento
add(fil(noise(0.9), 1500, 6000) * env(int(0.9 * SR), 0.02, 0.5), 4.95, 0.08)   # freno
sirena(4.3, 0.9, 0.12)                                                # "¡wiu!" de alto
whoosh(6.6, 0.3, 0.15); golpe(6.85, 0.25, 90, 0.2)                     # salto del scooter
for k_ in range(4): paso(6.95 + k_ * 0.16, 0.06)
for k_ in range(8): paso(6.5 + k_ * 0.38, 0.05, 0.3)                  # Ramos sale de la caseta
for k_ in range(5): paso(13.35 + k_ * 0.2, 0.04)                       # palmadas en los bolsillos
x = tt(2.8); add(fil(noise(2.8), 2500, 8000) * (0.5 + 0.5 * np.sin(2 * np.pi * 9 * x)) * env(len(x), 0.05, 0.1), 14.9, 0.025)   # lápiz
x = tt(1.1); add(fil(noise(1.1), 800, 6000) * env(len(x), 0.02, 0.3) * (0.6 + 0.4 * np.sin(2 * np.pi * 30 * x)), 16.3, 0.12)    # rollo de papel
x = tt(0.25); add(fil(noise(0.25), 1500, 7000) * np.exp(-x * 20), 21.9, 0.18)    # arranca el ticket
for k_, f in enumerate((1568, 1175)): ding(25.0 + k_ * 0.12, f, 0.07, 0.4)       # POS se enciende
for k_ in range(6): add(np.sin(2 * np.pi * 900 * tt(0.04)) * np.exp(-tt(0.04) * 60), 26.9 + k_ * 0.11, 0.05)  # imprime el ticket
for k_, f in enumerate((660, 880)): ding(31.9 + k_ * 0.07, f, 0.08, 0.3)           # inventario
whoosh(36.55, 0.3, 0.15)
caja(44.4, 0.35); ding(44.45, 1760, 0.12, 1.0)                                    # donación 200
golpe(46.6, 0.18, 60); golpe(47.46, 0.18, 60)
golpe(49.98, 0.3, 120, 0.15); golpe(50.0, 0.25, 90, 0.2)                          # caen libreta y POS
for k_ in range(6): paso(50.0 + k_ * 0.12, 0.07, -0.3)                            # salen corriendo
x = tt(2.0); add(fil(np.sin(2 * np.pi * np.cumsum(160 + 160 * x / 2) / SR), 60, 1500) * env(len(x), 0.05, 0.4), 50.9, 0.08)   # scooter se va
caja(52.45, 0.3); ding(52.5, 1760, 0.1, 0.8)                                      # donación 1
x = tt(0.2); add(fil(noise(0.2), 300, 3000) * np.exp(-x * 25), 55.3, 0.15)        # puerta del auto
sirena(55.5, 6.0, 0.13, rapida=True)
x = tt(6.0); add(fil(np.sin(2 * np.pi * np.cumsum(70 + 60 * x / 6) / SR), 40, 600) * env(len(x), 0.3, 0.3), 55.6, 0.12)   # motor
for k_, f in enumerate((1047, 1319, 1568)): ding(59.75 + 0.07 * k_, f, 0.07, 0.8)  # suscríbete
# cortes con whoosh suave en cambios grandes
for t in (6.2, 22.0, 44.2, 50.0, 55.3): whoosh(t, 0.3, 0.1)
# ---------- ambiente: viento suave y pájaros ----------
a = fil(noise(DUR), 80, 900) * 0.18
for k_ in range(16):
    t0 = rng.uniform(7, DUR - 2); x = tt(0.35); f = rng.uniform(2800, 4200)
    ch = np.sin(2 * np.pi * (f + 600 * np.sin(2 * np.pi * 14 * x)) * x) * env(len(x), 0.02, 0.15) * 0.05
    i = t2i(t0); a[i:i + len(ch)] += ch
amb[:, 0] += a; amb[:, 1] += np.roll(a, 211)
# ---------- música: groove de comedia (bajo saltarín + pizzicato) ----------
B = 60 / 112
NOTAS = [(98.0, 146.8), (110.0, 164.8), (87.3, 130.8), (98.0, 146.8)]
t = 0.2; nb = 0
while t < DUR - 0.5:
    c = (nb // 8) % 4
    x = tt(0.22)
    f = NOTAS[c][nb % 2]
    add(fil(np.sin(2 * np.pi * f * x) + 0.4 * np.sign(np.sin(2 * np.pi * f * x)), 30, 600) * np.exp(-x * 9), t, 0.09, 0, mus)
    if nb % 2 == 1:
        x = tt(0.12); add(fil(noise(0.12), 2000, 9000) * np.exp(-x * 40), t, 0.035, 0.2, mus)
    if nb % 4 == 2:
        x = tt(0.3); ff = NOTAS[c][1] * 4
        add(np.sin(2 * np.pi * ff * x) * np.exp(-x * 14), t, 0.035, -0.2, mus)
    t += B / 2; nb += 1
gm = np.ones(N)
gm[t2i(44.3):t2i(50.1)] = 0.0       # silencio tenso durante la donación
gm[t2i(50.1):t2i(55.3)] = 0.6
gm[t2i(55.3):] = 1.1
gm = np.convolve(gm, np.ones(int(0.2 * SR)) / int(0.2 * SR), mode="same")
# dron tenso bajo la donación
x = tt(5.6); dron = np.sin(2 * np.pi * 55 * x) + 0.5 * np.sin(2 * np.pi * 58.3 * x); add(dron * env(len(x), 0.4, 0.6), 44.5, 0.06, 0, mix)
total = voces + mix + amb * (0.4 + 0.6 * duck)[:, None] + mus * (gm * (0.35 + 0.65 * duck))[:, None]
total[:t2i(0.3)] *= np.linspace(0, 1, t2i(0.3))[:, None]
total[t2i(DUR - 0.6):] *= np.linspace(1, 0, N - t2i(DUR - 0.6))[:, None]
pk = np.abs(total).max(); total = np.tanh(total / pk * 1.2) * 0.92
with wave.open("audio/mezcla.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((total * 32767).astype(np.int16).tobytes())
print("mezcla lista", total.shape[0] / SR, "s")
