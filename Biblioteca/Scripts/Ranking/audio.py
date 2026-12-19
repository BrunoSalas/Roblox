# Mezcla de "El ranking de amigos": voces Kokoro (Max, Leo, Heladero) + efectos y música generados por código.
# Salida: audio/mezcla.wav (48 kHz estéreo, 34.5 s) y audio/tiempos.json (inicio/fin real de cada línea de voz)
import numpy as np, wave, json, os, subprocess
SR = 48000; DUR = 50.0; N = int(SR * DUR)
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
def ding(t, g=0.16, f=1320):       # el número sube
    pop(t, g, f)
def bajon(t, g=0.16, f0=520):      # el número baja
    x = tt(0.35); add(np.sin(2 * np.pi * np.cumsum(f0 * np.exp(-x * 3)) / SR) * env(len(x), 0.005, 0.12), t, g)
def aplauso(t0, t1, g=0.09):
    t = t0
    while t < t1:
        x = tt(0.05); add(fil(noise(0.05), 800, 6000) * np.exp(-x * 90), t, g); t += 0.105
def papel(t, g=0.08):
    x = tt(0.4); add(fil(noise(0.4), 1500, 8000) * env(len(x), 0.01, 0.2) * (0.6 + 0.4 * np.sin(2 * np.pi * 23 * x)), t, g)
def obturador(t, g=0.07, pan=0.0):
    for dt in (0, 0.06):
        x = tt(0.03); add(fil(noise(0.03), 1500, 7000) * np.exp(-x * 160), t + dt, g, pan)
def chapoteo(t0, t1, g=0.06):
    t = t0
    while t < t1:
        x = tt(0.25); add(fil(noise(0.25), 300, 3500) * np.exp(-x * 14), t + rng.uniform(0, 0.1), g * rng.uniform(0.6, 1), rng.uniform(-0.3, 0.3)); t += 0.28
def resbalon(t, g=0.14):
    x = tt(0.45); add(np.sin(2 * np.pi * np.cumsum(900 * np.exp(-x * 4)) / SR) * env(len(x), 0.01, 0.15) * 0.7, t, g)
# transiciones
for t in (5.5, 8.5, 11.5, 18.6, 24.1, 26.7): whoosh(t, 0.35, 0.07)
whoosh(23.1, 0.45, 0.13); whoosh(35.2, 0.5, 0.15)                 # whips
ding(4.55, 0.16, 1320); ding(4.6, 0.12, 1568)                     # abrazo: 12->13, 40->41
pop(1.0, 0.12, 990); pop(6.8, 0.12, 1175); pop(10.0, 0.12, 1320)  # placas grandes
chin(12.0, 0.12)                                                  # pulgar arriba
for k in range(10): paso(18.8 + k * 0.33, 0.05, 0.0)
for k in range(5): paso(22.15 + k * 0.3, 0.045)
bip(19.0, 1500, 0.06); bip(19.25, 1500, 0.06)                     # 0:30
bajon(21.0, 0.08, 420); bajon(21.6, 0.08, 380)                    # le dan la espalda
aplauso(24.15, 25.1, 0.08); papel(25.3, 0.08)
golpe(26.2, 0.12)                                                 # el 1 que no se mueve
for k in range(6): paso(28.4 + k * 0.3, 0.05, 0.0)
resbalon(30.95, 0.15); whoosh(31.4, 0.5, 0.12)
splash(31.85, 0.48)
chapoteo(32.3, 38.6, 0.05)
gentio(31.6, 2.0, 0.08)
for k in range(10): obturador(33.8 + k * 0.25 + rng.uniform(0, 0.1), 0.06, rng.uniform(-0.6, 0.6))
for k in range(8): paso(35.25 + k * 0.15, 0.08, 0.0)
golpe(36.7, 0.1)
bajon(39.2, 0.16, 560); bajon(39.85, 0.16, 470); bajon(40.45, 0.18, 380)
goteo(38.8, 43.5, 0.3, 0.05)
chin(44.45, 0.1)                                                  # guiño
cuac(48.6, 0.07); cuac(49.2, 0.06, 470)
whoosh(47.8, 0.4, 0.08); spawn(47.95, 0.1)
# ---------- ambiente: calle/parque con pajaritos ----------
a = fil(noise(DUR), 80, 900) * 0.08
for k_ in range(12):
    t0 = rng.uniform(0.5, DUR - 1)
    x = tt(0.35); f = rng.uniform(2800, 4200)
    ch = np.sin(2 * np.pi * (f + 600 * np.sin(2 * np.pi * 14 * x)) * x) * env(len(x), 0.02, 0.15) * 0.035
    i = t2i(t0); a[i:i + len(ch)] += ch
amb[:, 0] += a; amb[:, 1] += np.roll(a, 211)
# ---------- música: pizzicato juguetón en Do (C Am F G) 116 bpm; tensión en la caída; cálida al final ----------
B = 60 / 116
def piz(f, t, g, pan=0.0):
    x = tt(0.3); s_ = (np.sin(2 * np.pi * f * x) + 0.4 * np.sin(2 * np.pi * 2 * f * x) + 0.15 * np.sin(2 * np.pi * 3 * f * x)) * np.exp(-x * 16)
    add(s_ * env(len(x), 0.002, 0.04), t, g, pan, mus)
ACOR = [(131, 165, 196), (110, 131, 165), (175, 220, 262), (196, 247, 294)]
PAT = [0, 2, 1, 2, 0, 1, 2, 1]
def tramo(t, t1, k_=0, g=1.0, acor=ACOR):
    while t < t1:
        c = acor[(k_ // 8) % 4]
        piz(c[PAT[k_ % 8]] * 4, t, 0.045 * g, 0.3 if k_ % 2 else -0.3)
        if k_ % 4 == 0: piz(c[0], t, 0.09 * g)
        if k_ % 4 == 2: piz(c[2], t, 0.06 * g)
        t += B / 2; k_ += 1
tramo(0.0, 31.2)
x = tt(7.2); dr = (np.sin(2 * np.pi * 58 * x) + 0.5 * np.sin(2 * np.pi * 87 * x)) * env(len(x), 0.4, 0.6) * 0.05
add(dr, 31.4, 1.0, 0.0, mus)
tramo(38.7, 49.8, 0, 0.9, [(175, 220, 262), (131, 165, 196), (110, 131, 165), (196, 247, 294)])
total = voces + mix + amb * (0.45 + 0.55 * duck)[:, None] + mus * (0.45 + 0.55 * duck)[:, None]
total[:t2i(0.3)] *= np.linspace(0, 1, t2i(0.3))[:, None]
total[t2i(DUR - 0.7):] *= np.linspace(1, 0, N - t2i(DUR - 0.7))[:, None]
pk = np.abs(total).max(); total = np.tanh(total / pk * 1.2) * 0.92
os.makedirs("audio", exist_ok=True)
with wave.open("audio/mezcla.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((total * 32767).astype(np.int16).tobytes())
print("mezcla lista", total.shape[0] / SR, "s;", len(tiempos), "líneas de voz")
