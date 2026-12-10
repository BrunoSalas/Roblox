# Mezcla de "En este pueblo, cada abrazo te da una vida": voz de Max (Kokoro) + efectos y música generados por código.
# Salida: audio/mezcla.wav (48 kHz estéreo, 100 s) y audio/tiempos.json (inicio/fin real de cada línea de voz)
import numpy as np, wave, json, os, subprocess
SR = 48000; DUR = 100.0; N = int(SR * DUR)
rng = np.random.default_rng(23)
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
    if i < 0: s = s[-i:]; i = 0
    j = min(N, i + len(s))
    if j > i: dst[i:j] += s[:j - i]
def rd(p):
    w = wave.open(p); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    if sr != SR: x = np.interp(np.linspace(0, len(x) - 1, int(len(x) * SR / sr)), np.arange(len(x)), x)
    return x
# ---------- voz de Max: cada línea en su lugar; si no cabe, se acelera un poco (máx. 12 %) ----------
G = json.load(open("guion.json", encoding="utf8"))
tiempos = {}
for L in G["lineas"]:
    p = f"audio/voces/v{L['id']:02}.wav"
    if not os.path.exists(p): continue
    v = rd(p)
    hueco = L["fin"] - L["inicio"]
    d = len(v) / SR
    if d > hueco:
        r = min(1.12, d / hueco)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", p, "-af", f"atempo={r:.4f}", "-ar", str(SR), "/tmp/vfit.wav"], check=True)
        v = rd("/tmp/vfit.wav"); d = len(v) / SR
    v = v / max(1e-6, np.abs(v).max())
    add(v, L["inicio"], 0.85, 0.0, voces)
    tiempos[str(L["id"])] = {"inicio": L["inicio"], "fin": round(L["inicio"] + d, 3)}
json.dump(tiempos, open("audio/tiempos.json", "w"), indent=1)
k = int(0.15 * SR); hv = np.convolve(np.abs(voces[:, 0]), np.ones(k) / k, mode="same"); duck = 1 - 0.65 * np.clip(hv / 0.07, 0, 1)
# ---------- efectos ----------
def whoosh(t, d=0.35, g=0.12): x = noise(d); add(fil(x, 300, 4000) * np.sin(np.linspace(0, np.pi, len(x))) ** 2, t - d * 0.5, g)
def paso(t, g=0.05, pan=0.0, madera=False):
    x = tt(0.09)
    s = fil(noise(0.09), 80, 900 if madera else 1400) * np.exp(-x * (40 if madera else 55))
    if madera: s = s + 0.6 * np.sin(2 * np.pi * 180 * x) * np.exp(-x * 45)
    add(s, t, g, pan)
def latido(t, g=0.32):
    for dt, gg in ((0, 1.0), (0.24, 0.7)):
        x = tt(0.22); add(np.sin(2 * np.pi * (52 + 30 * np.exp(-x * 30)) * x) * np.exp(-x * 16) * gg, t + dt, g)
def pop(t, g=0.2, f=880):     # corazón que se suma: "pop" brillante + campanita
    x = tt(0.09); add(np.sin(2 * np.pi * (f * 0.5 + f * 1.5 * np.exp(-x * 60)) * x) * np.exp(-x * 40), t, g)
    x = tt(0.6); add((np.sin(2 * np.pi * f * 2 * x) + 0.35 * np.sin(2 * np.pi * f * 3.01 * x)) * np.exp(-x * 7), t + 0.03, g * 0.35)
def brillo(t, d, g=0.06):     # destellos (el corazón vuela)
    for k_ in range(int(d * 14)):
        f = rng.uniform(2200, 4200); x = tt(0.25)
        add(np.sin(2 * np.pi * f * x) * np.exp(-x * 18), t + k_ / 14, g * rng.uniform(0.5, 1), rng.uniform(-0.5, 0.5))
def rebote(t, g=0.12): x = tt(0.16); add(np.sin(2 * np.pi * (120 + 160 * np.exp(-x * 40)) * x) * np.exp(-x * 22), t, g)
# latido del único corazón de Max (inicio y la duda)
for t in np.arange(2.6, 6.9, 0.84): latido(t, 0.22)
for t in np.arange(44.35, 47.0, 0.7): latido(t, 0.3)
# parejas que se abrazan: pop +1
for t in (13.2, 15.2, 16.9): pop(t, 0.18, 990)
# pasos de los que caminan (suaves)
for k_ in range(30): paso(7.0 + k_ * 0.2, 0.025, rng.uniform(-0.4, 0.4))
# puente: pasos de madera, resbalón y agua
for t in np.arange(23.2, 25.2, 0.42): paso(t, 0.08, 0, True)
x = tt(0.5); add(fil(noise(0.5), 300, 3000) * np.exp(-x * 7), 25.25, 0.16)      # resbala
whoosh(25.3, 0.4, 0.12)
for t in np.arange(26.2, 27.3, 0.3): paso(t, 0.08, 0, True)
x = tt(5.0); add(fil(noise(5.0), 400, 2500) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.7 * x)) * env(len(x), 0.6, 0.8), 22.9, 0.05)   # arroyo
# niños con la pelota
for k_ in range(4): rebote(27.0 + 1.45 * (k_ + 1), 0.1)
# la niña se apaga: tono frío que baja
x = tt(7.0); add(np.sin(2 * np.pi * (330 - 40 * x / 7) * x) * env(len(x), 1.5, 2.0) * 0.5 + np.sin(2 * np.pi * 495 * x) * env(len(x), 1.5, 2.0) * 0.2, 35.8, 0.04)
# pasos de Max hacia ella
for t in np.arange(49.6, 53.4, 0.5): paso(t, 0.06)
whoosh(53.9, 0.4, 0.08)
# el corazón pasa a ella
brillo(57.0, 1.35, 0.06); pop(58.35, 0.2, 880)
x = tt(0.9); add(np.sin(2 * np.pi * (660 - 300 * x / 0.9) * x) * np.exp(-x * 3), 57.0, 0.07)   # se va el corazón (baja)
# Max se desvanece: aire frío
x = tt(5.5); add(fil(noise(5.5), 2000, 7000) * env(len(x), 1.5, 1.5), 59.0, 0.03)
# ella lo abraza de vuelta: dos pops
pop(69.9, 0.24, 880); pop(70.35, 0.26, 1175)
# la multitud: un pop grande por cada llegada
for i, t in enumerate((81.3, 82.3, 83.3, 84.3, 85.3)): pop(t, 0.22, 880 * 2 ** (i / 12 * 2))
for i in range(5):
    for k_ in range(8): paso(78.4 + i + k_ * 0.3, 0.02, rng.uniform(-0.6, 0.6))
# festejo (aplausos suaves)
for k_ in range(40):
    t0 = rng.uniform(85.5, 87.9); x = tt(0.05); add(fil(noise(0.05), 800, 6000) * np.exp(-x * 80), t0, 0.05, rng.uniform(-0.7, 0.7))
# suscríbete
for k_, f in enumerate((1047, 1319, 1568)):
    x = tt(0.8); add((np.sin(2 * np.pi * f * x) + 0.4 * np.sin(2 * np.pi * 2.01 * f * x)) * np.exp(-x * 5), 97.6 + 0.07 * k_, 0.06)
# cortes grandes con whoosh suave
for t in (6.9, 22.9, 32.6, 76.0, 87.8): whoosh(t, 0.35, 0.07)
# ---------- ambiente: brisa, pájaros ----------
a = fil(noise(DUR), 80, 900) * 0.14
for k_ in range(26):
    t0 = rng.uniform(1, DUR - 2); x = tt(0.35); f = rng.uniform(2800, 4200)
    ch = np.sin(2 * np.pi * (f + 600 * np.sin(2 * np.pi * 14 * x)) * x) * env(len(x), 0.02, 0.15) * 0.04
    i = t2i(t0); a[i:i + len(ch)] += ch
amb[:, 0] += a; amb[:, 1] += np.roll(a, 211)
# ---------- música: piano suave (Do - Sol - Lam - Fa), se vacía en el abrazo y vuelve más llena ----------
B = 60 / 76
ACORDES = [(261.6, 329.6, 392.0), (196.0, 246.9, 293.7), (220.0, 261.6, 329.6), (174.6, 220.0, 261.6)]
def nota(f, t, d, g, pan=0.0):
    x = tt(d)
    s = (np.sin(2 * np.pi * f * x) + 0.45 * np.sin(2 * np.pi * 2 * f * x) * np.exp(-x * 3) + 0.15 * np.sin(2 * np.pi * 3 * f * x) * np.exp(-x * 5))
    add(s * np.exp(-x * 1.6) * env(len(x), 0.004, 0.25), t, g, pan, mus)
t = 0.0; nb = 0
while t < DUR - 1.0:
    c = (nb // 8) % 4
    ac = ACORDES[c]
    if nb % 8 == 0: nota(ac[0] / 2, t, B * 4, 0.10)                      # bajo
    arp = (ac[0], ac[1], ac[2], ac[1] * 2, ac[2], ac[1], ac[0] * 2, ac[2])
    nota(arp[nb % 8], t, B * 1.5, 0.045, 0.25 if nb % 2 else -0.25)       # arpegio
    t += B / 2; nb += 1
# cuerdas (pad) que entran cuando la gente llega
x = tt(14.0); pad = sum(np.sin(2 * np.pi * f * x * (1 + 0.002 * np.sin(2 * np.pi * 5 * x))) for f in (261.6, 329.6, 392.0, 523.2))
add(fil(pad, 100, 3000) * env(len(x), 3.0, 4.0) / 4, 77.0, 0.08, 0, mus)
gm = np.ones(N)
gm[t2i(32.6):t2i(53.0)] = 0.55          # la niña: la música se achica
gm[t2i(53.0):t2i(65.2)] = 0.0           # el abrazo y desaparecer: silencio
gm[t2i(65.2):t2i(77.0)] = 0.7
gm[t2i(77.0):] = 1.15
gm = np.convolve(gm, np.ones(int(0.6 * SR)) / int(0.6 * SR), mode="same")
# dron suave mientras se desvanece
x = tt(11.0); dron = np.sin(2 * np.pi * 65.4 * x) + 0.5 * np.sin(2 * np.pi * 98 * x); add(dron * env(len(x), 1.5, 2.0), 54.5, 0.04, 0, mix)
total = voces + mix + amb * (0.45 + 0.55 * duck)[:, None] + mus * (gm * (0.4 + 0.6 * duck))[:, None]
total[:t2i(0.3)] *= np.linspace(0, 1, t2i(0.3))[:, None]
total[t2i(DUR - 0.6):] *= np.linspace(1, 0, N - t2i(DUR - 0.6))[:, None]
pk = np.abs(total).max(); total = np.tanh(total / pk * 1.2) * 0.92
os.makedirs("audio", exist_ok=True)
with wave.open("audio/mezcla.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((total * 32767).astype(np.int16).tobytes())
print("mezcla lista", total.shape[0] / SR, "s;", len(tiempos), "líneas de voz")
