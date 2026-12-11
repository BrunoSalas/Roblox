# Mezcla de "Todos aparecen con su mejor amigo": voces de Max y Leo (Kokoro) + efectos y música generados por código.
# Salida: audio/mezcla.wav (48 kHz estéreo, 53 s) y audio/tiempos.json (inicio/fin real de cada línea de voz)
import numpy as np, wave, json, os, subprocess
SR = 48000; DUR = 53.0; N = int(SR * DUR)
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

def spawn(t, g=0.16):     # aparición: barrido brillante que sube + campanita
    x = tt(0.6); add(np.sin(2 * np.pi * (300 + 900 * x / 0.6) * x) * env(len(x), 0.02, 0.3) * 0.6, t - 0.15, g)
    pop(t + 0.1, g * 0.8, 1175)
def glitch(t, d=0.9, g=0.12):
    for k_ in range(int(d * 18)):
        x = tt(0.04); f = rng.uniform(200, 2400)
        add(np.sign(np.sin(2 * np.pi * f * x)) * 0.5 * rng.uniform(0.3, 1), t + k_ / 18, g, rng.uniform(-0.6, 0.6))
def golpe(t, g=0.3):
    x = tt(0.35); add((np.sin(2 * np.pi * (90 * np.exp(-x * 6)) * x) + 0.4 * fil(noise(0.35), 60, 800)) * np.exp(-x * 12), t, g)
def chin(t, g=0.18):
    for f in (2093, 2637, 3136):
        x = tt(0.9); add(np.sin(2 * np.pi * f * x) * np.exp(-x * 6), t, g / 3)
def tictac(t0, t1, per=0.25, g=0.05):
    k_ = 0
    for t in np.arange(t0, t1, per):
        x = tt(0.03); add(fil(noise(0.03), 2000, 7000) * np.exp(-x * 150), t, g * (1 if k_ % 2 else 0.7), 0.2 if k_ % 2 else -0.2); k_ += 1
# apariciones en el spawn (parejas, Max solo, Leo tarde)
for t in (0.5, 2.6, 7.9): spawn(t, 0.17)
spawn(4.5, 0.12)
# choque de manos
x = tt(0.08); add(fil(noise(0.08), 700, 6000) * np.exp(-x * 60), 8.55, 0.35)
# pasos de las parejas y de Max
for t in np.arange(1.7, 4.5, 0.3): paso(t, 0.03, 0.4)
for t in np.arange(3.5, 6.3, 0.3): paso(t, 0.03, -0.3)
for t in np.arange(6.4, 7.6, 0.4): paso(t, 0.05)
for t in np.arange(9.1, 11.8, 0.3): paso(t, 0.03, 0.3)
# el tiempo pasa: tic tac y viento
tictac(10.8, 14.2, 0.17, 0.05)
whoosh(10.9, 0.5, 0.1); whoosh(14.2, 0.4, 0.1)
for t in np.arange(14.3, 16.2, 0.45): paso(t, 0.05)
# años: whoosh en cada salto
for t in (18.4, 19.6, 20.8): whoosh(t, 0.45, 0.12)
# vecinos que pasan
for t in np.arange(21.9, 23.4, 0.32): paso(t, 0.025, 0.5)
for t in np.arange(24.3, 26.0, 0.32): paso(t, 0.025, -0.5)
# se va
for t in np.arange(26.7, 27.6, 0.45): paso(t, 0.05)
# lag del spawn y Leo que cae
glitch(27.6, 0.9, 0.12)
spawn(28.5, 0.14); whoosh(28.6, 0.4, 0.14); golpe(28.95, 0.34)
for t in np.arange(28.5, 30.4, 0.5): paso(t, 0.05)
# entrega del vaso y brindis
x = tt(0.2); add(fil(noise(0.2), 300, 3000) * np.exp(-x * 20), 44.8, 0.06)
chin(46.05, 0.22)
# festejo final y suscríbete
for k_ in range(30):
    t0 = rng.uniform(50.4, 52.6); x = tt(0.05); add(fil(noise(0.05), 800, 6000) * np.exp(-x * 80), t0, 0.04, rng.uniform(-0.7, 0.7))
for k_, f in enumerate((1047, 1319, 1568)):
    x = tt(0.8); add((np.sin(2 * np.pi * f * x) + 0.4 * np.sin(2 * np.pi * 2.01 * f * x)) * np.exp(-x * 5), 50.4 + 0.07 * k_, 0.06)
# ---------- ambiente: brisa, pájaros (de noche, grillos) ----------
a = fil(noise(DUR), 80, 900) * 0.14
for k_ in range(16):
    t0 = rng.uniform(1, DUR - 2)
    if 10.8 < t0 < 14.2: continue
    x = tt(0.35); f = rng.uniform(2800, 4200)
    ch = np.sin(2 * np.pi * (f + 600 * np.sin(2 * np.pi * 14 * x)) * x) * env(len(x), 0.02, 0.15) * 0.04
    i = t2i(t0); a[i:i + len(ch)] += ch
for t in np.arange(11.6, 13.0, 0.12):
    x = tt(0.05); i = t2i(t); ch = np.sin(2 * np.pi * 4500 * x) * env(len(x), 0.005, 0.02) * 0.03; a[i:i + len(ch)] += ch
amb[:, 0] += a; amb[:, 1] += np.roll(a, 211)
# ---------- música: piano suave (Do - Sol - Lam - Fa); se apaga en el lag y vuelve llena con Leo ----------
B = 60 / 80
ACORDES = [(261.6, 329.6, 392.0), (196.0, 246.9, 293.7), (220.0, 261.6, 329.6), (174.6, 220.0, 261.6)]
def nota(f, t, d, g, pan=0.0):
    x = tt(d)
    s = (np.sin(2 * np.pi * f * x) + 0.45 * np.sin(2 * np.pi * 2 * f * x) * np.exp(-x * 3) + 0.15 * np.sin(2 * np.pi * 3 * f * x) * np.exp(-x * 5))
    add(s * np.exp(-x * 1.6) * env(len(x), 0.004, 0.25), t, g, pan, mus)
t = 0.0; nb = 0
while t < DUR - 0.8:
    c = (nb // 8) % 4
    ac = ACORDES[c]
    if nb % 8 == 0: nota(ac[0] / 2, t, B * 4, 0.10)
    arp = (ac[0], ac[1], ac[2], ac[1] * 2, ac[2], ac[1], ac[0] * 2, ac[2])
    nota(arp[nb % 8], t, B * 1.5, 0.045, 0.25 if nb % 2 else -0.25)
    t += B / 2; nb += 1
x = tt(9.0); pad = sum(np.sin(2 * np.pi * f * x * (1 + 0.002 * np.sin(2 * np.pi * 5 * x))) for f in (261.6, 329.6, 392.0, 523.2))
add(fil(pad, 100, 3000) * env(len(x), 2.0, 3.0) / 4, 44.0, 0.08, 0, mus)
gm = np.ones(N)
gm[t2i(10.8):t2i(14.2)] = 0.6
gm[t2i(21.6):t2i(27.4)] = 0.55
gm[t2i(27.4):t2i(31.6)] = 0.0
gm[t2i(31.6):t2i(43.6)] = 0.5
gm[t2i(43.6):] = 1.15
gm = np.convolve(gm, np.ones(int(0.5 * SR)) / int(0.5 * SR), mode="same")
total = voces + mix + amb * (0.45 + 0.55 * duck)[:, None] + mus * (gm * (0.4 + 0.6 * duck))[:, None]
total[:t2i(0.3)] *= np.linspace(0, 1, t2i(0.3))[:, None]
total[t2i(DUR - 0.6):] *= np.linspace(1, 0, N - t2i(DUR - 0.6))[:, None]
pk = np.abs(total).max(); total = np.tanh(total / pk * 1.2) * 0.92
os.makedirs("audio", exist_ok=True)
with wave.open("audio/mezcla.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((total * 32767).astype(np.int16).tobytes())
print("mezcla lista", total.shape[0] / SR, "s;", len(tiempos), "líneas de voz")
