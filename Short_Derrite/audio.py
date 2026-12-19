# Mezcla de "La ciudad donde todos se derriten": voces de Max, Leo, Lula y Beto (Kokoro) + efectos y música generados por código.
# Salida: audio/mezcla.wav (48 kHz estéreo, 34.5 s) y audio/tiempos.json (inicio/fin real de cada línea de voz)
import numpy as np, wave, json, os, subprocess
SR = 48000; DUR = 65.0; N = int(SR * DUR)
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

def bip(t, f=1200, g=0.12, d=0.12):
    x = tt(d); add(np.sin(2 * np.pi * f * x) * env(len(x), 0.005, 0.04), t, g)
def zumbido(t0, t1, g=0.05):
    x = tt(t1 - t0); s = (np.sin(2 * np.pi * 55 * x) + 0.5 * np.sin(2 * np.pi * 110 * x) + 0.3 * fil(noise(t1 - t0), 80, 400)) * env(len(x), 0.4, 0.4)
    add(s, t0, g)

def chorro(t0, t1, g=0.07, pan=0.0):
    d = max(0.1, t1 - t0); x = fil(noise(d), 1800, 9000) * env(int(d * SR), 0.04, 0.12)
    add(x * (0.7 + 0.3 * np.sin(2 * np.pi * 9 * tt(d))), t0, g, pan)
def plink(t, g=0.07):
    x = tt(0.18); f = rng.uniform(900, 1500); add(np.sin(2 * np.pi * (f + 700 * np.exp(-x * 40)) * x) * np.exp(-x * 30), t, g, rng.uniform(-0.4, 0.4))
def goteo(t0, t1, per=0.32, g=0.06):
    t = t0
    while t < t1: plink(t + rng.uniform(-0.05, 0.05), g); t += per
def silbato(t, d=0.9, g=0.13):
    x = tt(d); f = 2900 + 120 * np.sign(np.sin(2 * np.pi * 26 * x)); add(np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(x), 0.01, 0.08) * 0.8 + fil(noise(d), 2500, 4000) * 0.05, t, g)
def cuac(t, g=0.11, f=420):
    for k in range(2):
        x = tt(0.14); s = np.sign(np.sin(2 * np.pi * (f + 90 * np.sin(2 * np.pi * 9 * x)) * x)) * 0.4
        add(fil(s, 300, 2600) * env(len(x), 0.01, 0.06), t + k * 0.17, g, 0.3)
def splash(t, g=0.45):
    x = tt(1.6); add((fil(noise(1.6), 200, 6000) * np.exp(-x * 3) + 0.8 * np.sin(2 * np.pi * (70 * np.exp(-x * 4)) * x) * np.exp(-x * 5)), t, g)
    for k in range(30): plink(t + 0.3 + rng.uniform(0, 1.6), 0.05)
def derretir(t, d=1.6, g=0.16):
    x = tt(d); f = 500 * np.exp(-x * 1.6); add((np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.5 + fil(noise(d), 200, 1200) * 0.4) * env(len(x), 0.05, 0.3), t, g)
def gentio(t, d=3.0, g=0.12):
    x = fil(noise(d), 300, 3000) * env(int(d * SR), 0.2, 0.8); add(x, t, g)
    for k in range(6): silbato(t + rng.uniform(0, d - 0.5), 0.35, 0.03)
def chisporroteo(t0, t1, g=0.025):
    d = t1 - t0; n = noise(d); n[np.abs(n) < 2.6] = 0; add(fil(n, 2000, 9000) * env(int(d * SR), 0.5, 0.5), t0, g)
# chorros de agua
for a, b in ((7.75, 9.0), (9.5, 10.3), (11.6, 12.25), (12.3, 12.95), (13.0, 13.65), (14.75, 15.8), (23.2, 24.4), (62.9, 64.4)): chorro(a, b)
for k in range(7): chorro(33.3 + k * 0.15, 39.5, 0.025, rng.uniform(-0.6, 0.6))
# gotas: sudor, derretirse, helado
goteo(0.4, 3.3, 0.35, 0.06); goteo(4.3, 7.5, 0.3, 0.05); goteo(17.2, 19.2, 0.28, 0.05); goteo(38.5, 41.6, 0.4, 0.05); goteo(42.0, 45.4, 0.25, 0.06)
derretir(5.0, 1.6, 0.08); derretir(44.0, 1.7, 0.2); derretir(17.6, 1.4, 0.07)
whoosh(4.6, 0.3, 0.06); whoosh(11.4, 0.4, 0.08); whoosh(13.85, 0.4, 0.08); whoosh(16.4, 0.4, 0.08); whoosh(19.3, 0.4, 0.08); whoosh(25.95, 0.45, 0.1)
chin(24.8, 0.14)                                       # pulgar arriba
cuac(26.3); cuac(27.0, 0.08, 480)
silbato(29.7, 1.0, 0.14); bip(30.7, 880, 0.08)
gentio(33.2, 3.0, 0.12); chisporroteo(33.2, 41.6)
whoosh(36.2, 0.5, 0.16)                                # whip a Leo
golpe(36.9, 0.18)
tictac(38.5, 41.7, 0.5, 0.06)
spawn(45.95, 0.18)
for k in range(9): paso(48.4 + k * 0.2, 0.07, 0.0, True)
whoosh(50.2, 0.6, 0.18)
splash(51.05, 0.5)
cuac(51.4, 0.12, 520); cuac(52.1, 0.1, 460); cuac(55.0, 0.06, 430)
silbato(56.75, 1.2, 0.16)
golpe(59.3, 0.12)
whoosh(62.75, 0.4, 0.1); spawn(62.85, 0.12)
# ---------- ambiente de parque y calle: aire caliente, pajaritos ----------
a = fil(noise(DUR), 80, 900) * 0.10
for k_ in range(14):
    t0 = rng.uniform(0.5, DUR - 1)
    x = tt(0.35); f = rng.uniform(2800, 4200)
    ch = np.sin(2 * np.pi * (f + 600 * np.sin(2 * np.pi * 14 * x)) * x) * env(len(x), 0.02, 0.15) * 0.035
    i = t2i(t0); a[i:i + len(ch)] += ch
amb[:, 0] += a; amb[:, 1] += np.roll(a, 211)
# ---------- música: verano, ukelele pizzicato en Fa (F C Dm Bb), 120 bpm; tensión 36.2-51; vuelve brillante tras la bombita ----------
B = 60 / 120
def piz(f, t, g, pan=0.0):
    x = tt(0.3); s_ = (np.sin(2 * np.pi * f * x) + 0.4 * np.sin(2 * np.pi * 2 * f * x) + 0.15 * np.sin(2 * np.pi * 3 * f * x)) * np.exp(-x * 16)
    add(s_ * env(len(x), 0.002, 0.04), t, g, pan, mus)
ACOR = [(175, 220, 262), (131, 165, 196), (147, 175, 220), (117, 147, 175)]
PAT = [0, 2, 1, 2, 0, 1, 2, 1]
def tramo(t, t1, k_=0, g=1.0):
    while t < t1:
        c = ACOR[(k_ // 8) % 4]
        piz(c[PAT[k_ % 8]] * 4, t, 0.045 * g, 0.3 if k_ % 2 else -0.3)
        if k_ % 4 == 0: piz(c[0], t, 0.09 * g)
        if k_ % 4 == 2: piz(c[2], t, 0.06 * g)
        t += B / 2; k_ += 1
tramo(0.0, 36.1); tramo(51.5, 64.6, 0, 1.15)
x = tt(15.0); dr = (np.sin(2 * np.pi * 58 * x) + 0.5 * np.sin(2 * np.pi * 87 * x)) * env(len(x), 0.6, 0.6) * 0.05   # dron de tensión
add(dr, 36.3, 1.0, 0.0, mus)
gm = np.ones(N)
gm = np.convolve(gm, np.ones(int(0.3 * SR)) / int(0.3 * SR), mode="same")
total = voces + mix + amb * (0.45 + 0.55 * duck)[:, None] + mus * (gm * (0.45 + 0.55 * duck))[:, None]
total[:t2i(0.3)] *= np.linspace(0, 1, t2i(0.3))[:, None]
total[t2i(DUR - 0.7):] *= np.linspace(1, 0, N - t2i(DUR - 0.7))[:, None]
pk = np.abs(total).max(); total = np.tanh(total / pk * 1.2) * 0.92
os.makedirs("audio", exist_ok=True)
with wave.open("audio/mezcla.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((total * 32767).astype(np.int16).tobytes())
print("mezcla lista", total.shape[0] / SR, "s;", len(tiempos), "líneas de voz")
