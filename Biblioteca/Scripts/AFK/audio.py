# Mezcla de "Si te quedas AFK, alguien más te juega": voces de Max y Leo (Kokoro) + efectos y música generados por código.
# Salida: audio/mezcla.wav (48 kHz estéreo, 42.5 s) y audio/tiempos.json (inicio/fin real de cada línea de voz)
import numpy as np, wave, json, os, subprocess
SR = 48000; DUR = 42.5; N = int(SR * DUR)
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
# saltos del vecino, pasos de los que caminan
for t in np.arange(0.3, 11.0, 0.625): x = tt(0.08); add(fil(noise(0.08), 100, 1200) * np.exp(-x * 50), t, 0.03, 0.4)
for t in np.arange(7.7, 10.6, 0.42): paso(t, 0.05)
# el contador de Leo baja: bips cada vez más rápidos; 3, 2, 1 en rojo; 0 grave
for t in np.arange(11.2, 13.0, 0.3): bip(t, 900, 0.05, 0.06)
for t in (13.0, 13.6, 14.2): bip(t, 1250, 0.16, 0.14)
bip(14.8, 420, 0.28, 0.5)
glitch(14.85, 0.5, 0.1)
# Leo se para rígido y camina como robot (servos)
for t in (16.35, 16.9, 17.25, 17.6):
    x = tt(0.16); add(np.sign(np.sin(2 * np.pi * (180 + 300 * x / 0.16) * x)) * env(len(x), 0.01, 0.05) * 0.4, t, 0.05)
for t in np.arange(17.7, 20.2, 0.25):
    x = tt(0.08); add(np.sign(np.sin(2 * np.pi * 260 * x)) * env(len(x), 0.005, 0.03) * 0.4, t, 0.03)
# Max se queda quieto: su contador baja rapidísimo
for k_, t in enumerate(np.arange(25.3, 27.1, 0.11)): bip(t, 800 + 20 * k_, 0.05, 0.05)
# destello a la sala AFK y zumbido de la sala
whoosh(26.9, 0.5, 0.18); chin(27.15, 0.12)
zumbido(27.2, 33.0, 0.07)
for t in np.arange(27.7, 29.6, 0.45): paso(t, 0.05)
golpe(30.05, 0.12)
for t in np.arange(31.35, 32.95, 0.2): paso(t, 0.06, -0.2); paso(t + 0.1, 0.05, 0.2)
whoosh(32.7, 0.5, 0.18); chin(32.95, 0.12)
# vuelta a la plaza; el contador de Max sigue en 0
for t in np.arange(34.7, 36.6, 0.45): paso(t, 0.05)
bip(35.2, 420, 0.22, 0.5); bip(35.8, 420, 0.18, 0.5)
x = tt(2.5); add(fil(noise(2.5), 60, 300) * env(len(x), 1.0, 1.2), 36.6, 0.14)
# ---------- ambiente de plaza ----------
a = fil(noise(DUR), 80, 900) * 0.12
for k_ in range(10):
    t0 = rng.uniform(0.5, 26)
    x = tt(0.35); f = rng.uniform(2800, 4200)
    ch = np.sin(2 * np.pi * (f + 600 * np.sin(2 * np.pi * 14 * x)) * x) * env(len(x), 0.02, 0.15) * 0.04
    i = t2i(t0); a[i:i + len(ch)] += ch
a[t2i(27.2):t2i(33.0)] *= 0.1
amb[:, 0] += a; amb[:, 1] += np.roll(a, 211)
# ---------- música: pizzicato juguetón (plaza) -> pulso de tensión -> nada en la sala -> drone al final ----------
B = 60 / 120
def pluck(f, t, g, pan=0.0):
    x = tt(0.35); add((np.sin(2 * np.pi * f * x) + 0.3 * np.sin(2 * np.pi * 2 * f * x)) * np.exp(-x * 14), t, g, pan, mus)
NOTAS = [392, 494, 587, 494, 440, 523, 659, 523]
t = 0.3; k_ = 0
while t < 11.0:
    pluck(NOTAS[k_ % 8], t, 0.06, 0.3 if k_ % 2 else -0.3)
    if k_ % 4 == 0: pluck(98, t, 0.09)
    t += B / 2; k_ += 1
t = 15.0
while t < 27.0:
    x = tt(0.4); add(np.sin(2 * np.pi * 55 * x) * np.exp(-x * 6) + 0.3 * fil(noise(0.4), 40, 200) * np.exp(-x * 10), t, 0.12, 0, mus)
    t += 0.75 if t < 25.3 else 0.3
x = tt(8.0); dr = (np.sin(2 * np.pi * 73.4 * x) + 0.6 * np.sin(2 * np.pi * 110 * x * (1 + 0.003 * np.sin(2 * np.pi * 0.3 * x))) + 0.4 * np.sin(2 * np.pi * 155.6 * x))
add(fil(dr, 50, 1500) * env(len(x), 2.5, 2.0), 34.4, 0.12, 0, mus)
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
