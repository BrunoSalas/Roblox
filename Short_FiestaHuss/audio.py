# Mezcla de "Everybody goes out partying… except me": voces Kokoro + "huss huss huss" (audio que pasó el usuario)
# + efectos y música generados por código. Salida: audio/mezcla.wav (48 kHz estéreo, 57.4 s)
import numpy as np, wave, subprocess
SR = 48000; DUR = 57.4; N = int(SR * DUR)
rng = np.random.default_rng(23)
mix = np.zeros((N, 2)); mus = np.zeros((N, 2)); amb = np.zeros((N, 2))
def t2i(t): return int(t * SR)
def add(sig, t, gain=1.0, pan=0.0, dst=None, hasta=None):
    dst = mix if dst is None else dst
    i = t2i(t); s = sig * gain
    if hasta is not None: s = s[:max(0, t2i(hasta) - i)]
    if s.ndim == 1: s = np.stack([s * (1 - max(0, pan)), s * (1 + min(0, pan))], 1)
    if i < 0: s = s[-i:]; i = 0
    j = min(N, i + len(s))
    if j > i: dst[i:j] += s[:j - i]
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
def sweep(f0, f1, d):
    t = tt(d); f = np.linspace(f0, f1, len(t)); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def rd(path, tempo=1.0):
    if tempo != 1.0:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", path, "-af", f"atempo={tempo}", "-ar", str(SR), "-ac", "1", "/tmp/tmp_t.wav"], check=True); path = "/tmp/tmp_t.wav"
    w = wave.open(path); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    if sr != SR: x = np.interp(np.linspace(0, len(x) - 1, int(len(x) * SR / sr)), np.arange(len(x)), x)
    return x
def fade(x, a=0.01, r=0.1): return x * env(len(x), a, r)

# ---------- voces ----------
VOZ = [(1, 0.25), (2, 10.3), (3, 15.6), (4, 23.2), (5, 31.0), (6, 35.0), (7, 37.6), (8, 39.6), (10, 51.3), (11, 55.1)]
voces = np.zeros((N, 2))
for i, t in VOZ:
    v = rd(f"audio/voces/v{i:02}.wav")
    add(v / max(1e-6, np.abs(v).max()) * 0.8, t, 1.0, 0, voces)
habla = np.abs(voces[:, 0])
# envolvente de voz para bajar música/ambiente bajo los diálogos (ducking)
k = int(0.12 * SR); hv = np.convolve(habla, np.ones(k) / k, mode="same"); duck = 1 - 0.65 * np.clip(hv / 0.08, 0, 1)

# ---------- HUSS HUSS HUSS (audio original que pasó el usuario) ----------
huss = rd("audio/huss/original.wav"); huss = huss / np.abs(huss).max()
def huss_en(t, g, lejos=0.0, tempo=1.0, hasta=None, pan=0.0):
    x = huss if tempo == 1.0 else rd("audio/huss/original.wav", tempo)
    x = x / np.abs(x).max()
    if lejos > 0:   # lejano: menos agudos y un poco de eco
        x = fil(x, 80, 5200 - 3800 * lejos)
        eco = np.zeros(len(x) + int(0.11 * SR)); eco[:len(x)] += x; eco[int(0.11 * SR):] += 0.3 * x; x = eco
    add(fade(x, 0.005, 0.15), t, g, pan, mix, hasta)
huss_en(7.75, 0.22, lejos=0.8, hasta=10.2, pan=0.3)          # Max lo oye a lo lejos
huss_en(12.8, 0.30, lejos=0.6, hasta=15.55, pan=-0.35)        # cancha: viene "de la izquierda"
huss_en(15.6, 0.18, lejos=0.6, hasta=17.35, pan=-0.35)
huss_en(17.6, 0.55, lejos=0.25, hasta=20.5)                    # callejón: más cerca
huss_en(20.3, 0.55, lejos=0.25, hasta=21.65)
huss_en(22.2, 0.30, lejos=0.35, hasta=25.1)                    # bajo la voz de Max
huss_en(25.1, 0.55, lejos=0.2, tempo=1.25, hasta=27.3)          # se acelera
huss_en(27.25, 0.75, lejos=0.1, tempo=1.45, hasta=28.6)         # desesperado; 28.6 silencio total
huss_en(48.75, 0.9, hasta=51.25)                                # Leo sin aire, al final

# ---------- ambiente nocturno (grillos + viento), se corta en el silencio ----------
d = DUR
viento = fil(noise(d), 60, 500) * 0.25
grillos = np.zeros(N)
for c in range(3):
    f = 4200 + c * 380; tt_ = np.arange(N) / SR
    pulso = (np.sin(2 * np.pi * (2.3 + c * 0.4) * tt_) > 0.6) * (0.5 + 0.5 * np.sin(2 * np.pi * 37 * tt_))
    grillos += np.sin(2 * np.pi * f * tt_) * pulso * 0.012
a = viento + grillos
ga = np.ones(N); ga[t2i(28.55):t2i(29.8)] = 0; ga[t2i(29.8):] = 0.25
ga[:t2i(0.6)] = np.linspace(0, 1, t2i(0.6))
amb[:, 0] += a * ga; amb[:, 1] += np.roll(a, 97) * ga

# ---------- efectos ----------
def golpe(t, g=0.5, f=70, d=0.35):
    x = tt(d); add(np.sin(2 * np.pi * f * x) * np.exp(-x * 14) + fil(noise(d), 60, 900) * np.exp(-x * 20) * 0.6, t, g)
def paso(t, g=0.08, pan=0.0):
    x = tt(0.12); add(fil(noise(0.12), 120, 1800) * np.exp(-x * 40) + 0.4 * np.sin(2 * np.pi * 90 * x) * np.exp(-x * 30), t, g, pan)
def pasos(a_, b, p=0.42, g=0.07):
    x = a_
    while x < b: paso(x, g * rng.uniform(0.8, 1.1)); x += p
def whoosh(t, d=0.4, g=0.25):
    n = fil(noise(d), 300, 5000); e = np.sin(np.pi * np.linspace(0, 1, len(n))) ** 2; add(n * e, t, g)
def palmada(t, g=0.25):
    x = tt(0.08); add(fil(noise(0.08), 900, 6000) * np.exp(-x * 60), t, g)
# puerta de Max (rechinido) y salida
add(sweep(500, 820, 0.5) * env(int(0.5 * SR), 0.05, 0.15) * (0.6 + 0.4 * np.sin(2 * np.pi * 26 * tt(0.5))), 9.9, 0.05)
pasos(10.3, 12.6, 0.4); pasos(12.9, 14.7, 0.38, 0.06); pasos(17.35, 18.5, 0.42, 0.06); pasos(22.3, 25.8, 0.55, 0.045)
# balón que rebota (botes reales de la escena)
tb, h = 12.0, 3.4
while h > 0.05 and tb < 17.4:
    dd = 2 * np.sqrt(2 * h / 30); tb += dd; h *= 0.62
    if tb < 17.4: golpe(tb, 0.18 * min(1, h / 1.5 + 0.2), 110, 0.25)
# sombra desaparece (21.65): pequeño golpe sordo
golpe(21.65, 0.12, 60)
# mano en la manija (metal) y temblor
x = tt(0.15); add(fil(noise(0.15), 1500, 7000) * np.exp(-x * 40) * 0.6 + 0.3 * np.sin(2 * np.pi * 1400 * x) * np.exp(-x * 30), 27.1, 0.18)
# inhala (28.35)
add(fil(noise(0.6), 400, 3000) * np.sin(np.pi * np.linspace(0, 1, int(0.6 * SR))) ** 2, 28.35, 0.05)
# portón enrollable sube (29.8-30.4)
dd = 0.65; x = tt(dd)
rodillo = fil(noise(dd), 200, 4000) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 38 * x))) * env(len(x), 0.02, 0.2)
add(rodillo, 29.8, 0.35); golpe(30.42, 0.4, 70)
# luz cálida (pad) al abrirse
for k_, f in enumerate((220, 277, 330)): add(np.sin(2 * np.pi * f * tt(2.0)) * env(int(2.0 * SR), 0.3, 1.2), 29.85, 0.03)
# globo que se escapa (pffffrrrt): diente de sierra con tono que sube y vibra + soplido
dd = 1.7; x = tt(dd)
f = 140 + 90 * x / dd + 25 * np.sin(2 * np.pi * 11 * x)
saw = 2 * ((np.cumsum(f) / SR) % 1) - 1
add(fil(saw, 80, 3000) * env(len(x), 0.01, 0.3) * (0.7 + 0.3 * np.sin(2 * np.pi * 23 * x)) + fil(noise(dd), 800, 6000) * 0.25 * env(len(x), 0.01, 0.3), 30.9, 0.22)
# ¡SORPRESA!: golpe + cornetas + confeti
golpe(34.8, 0.5, 55, 0.5)
for k_, f in enumerate((523, 659, 784)):
    x = tt(0.7); s_ = 2 * ((f * x) % 1) - 1
    add(fil(s_, 200, 4000) * env(len(x), 0.02, 0.25), 35.0 + 0.04 * k_, 0.05, (k_ - 1) * 0.5)
add(fil(noise(1.2), 3000, 10000) * np.exp(-tt(1.2) * 3) * (np.sin(2 * np.pi * 31 * tt(1.2)) > 0.3), 35.0, 0.08)
# pancarta que cae (tela)
add(fil(noise(0.35), 500, 4000) * env(int(0.35 * SR), 0.01, 0.2), 35.25, 0.12)
# baile: palmadas, giros, mortal, aterrizaje, aplausos
for t in (41.75, 42.25): palmada(t, 0.35)
whoosh(42.6, 0.45, 0.2); whoosh(43.35, 0.45, 0.2)
whoosh(44.05, 0.85, 0.35); golpe(44.95, 0.45, 80)
for k_ in range(26): palmada(45.3 + k_ * 0.06 + rng.uniform(0, 0.05), 0.1 * rng.uniform(0.6, 1.0))
# Leo intenta y cae sentado sobre los globos
whoosh(47.5, 0.4, 0.15); golpe(48.5, 0.5, 65)
x = tt(0.25); add(fil(noise(0.25), 300, 2500) * np.exp(-x * 18), 48.52, 0.25)   # globos aplastados
add(fil(noise(0.9), 800, 5000) * env(int(0.9 * SR), 0.05, 0.5) * (np.sin(2 * np.pi * 6 * tt(0.9)) > 0), 48.6, 0.05)  # risitas del público
# pulgar arriba: brillo; suscríbete: campanita
for k_, f in enumerate((1568, 2093)): add(np.sin(2 * np.pi * f * tt(0.6)) * np.exp(-tt(0.6) * 6), 53.05 + 0.06 * k_, 0.05)
for k_, f in enumerate((1047, 1319, 1568)): add(np.sin(2 * np.pi * f * tt(0.8)) * np.exp(-tt(0.8) * 5), 55.0 + 0.07 * k_, 0.06)

# ---------- música ----------
# tensión (dron grave que crece) 7.75 -> 28.55
dd = 28.55 - 7.75; x = tt(dd)
dron = (np.sin(2 * np.pi * 55 * x) + 0.5 * np.sin(2 * np.pi * 82.4 * x) + 0.25 * np.sin(2 * np.pi * 110 * x * (1 + 0.003 * np.sin(x))))
dron *= np.linspace(0.3, 1.0, len(x)) * env(len(x), 1.5, 0.02)
add(dron, 7.75, 0.05, 0, mus)
# fiesta (120 bpm) desde 34.8
B = 0.5; t0 = 34.8
def kick(t): x = tt(0.3); add(np.sin(2 * np.pi * (50 + 90 * np.exp(-x * 30)) * x) * np.exp(-x * 9), t, 0.55, 0, mus)
def clap(t): x = tt(0.15); add(fil(noise(0.15), 1000, 7000) * np.exp(-x * 30), t, 0.22, 0, mus)
def hat(t): x = tt(0.05); add(fil(noise(0.05), 7000, 14000) * np.exp(-x * 90), t, 0.09, 0.2, mus)
ACORDES = [(261.6, 329.6, 392.0), (220.0, 261.6, 329.6), (174.6, 220.0, 261.6), (196.0, 246.9, 293.7)]
BAJO = [65.4, 55.0, 43.7, 49.0]
t = t0; nb = 0
while t < DUR - 0.2:
    kick(t)
    if nb % 2 == 1: clap(t)
    hat(t + B / 2)
    c = (nb // 4) % 4
    if nb % 4 == 0:
        x = tt(4 * B); bass = np.sign(np.sin(2 * np.pi * BAJO[c] * x)) * 0.5 + np.sin(2 * np.pi * BAJO[c] * x)
        add(fil(bass, 30, 400) * env(len(x), 0.01, 0.1), t, 0.12, 0, mus)
    for f in ACORDES[c]:
        x = tt(0.22); add((2 * ((f * x) % 1) - 1) * np.exp(-x * 10), t + B / 2, 0.03, 0, mus)
    t += B; nb += 1
# volumen de la música: entra con el golpe, baja bajo diálogos, sube en el baile, baja en el jadeo de Leo, sale al final
gm = np.ones(N)
gm[t2i(34.8):] = 0.85
gm[t2i(41.2):t2i(47.2)] = 1.15
gm[t2i(48.6):t2i(51.25)] = 0.35
gm[t2i(DUR - 1.2):] *= np.linspace(1, 0, N - t2i(DUR - 1.2))
gm = np.convolve(gm, np.ones(int(0.15 * SR)) / int(0.15 * SR), mode="same")
total = voces + mix + amb * (0.5 + 0.5 * duck)[:, None] + mus * (gm * (0.45 + 0.55 * duck))[:, None]
total[t2i(28.62):t2i(29.8)] *= 0.02   # 1 s de silencio total antes del giro
total[t2i(DUR - 0.6):] *= np.linspace(1, 0, N - t2i(DUR - 0.6))[:, None]
pk = np.abs(total).max(); total = np.tanh(total / pk * 1.15) * 0.92
with wave.open("audio/mezcla.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((total * 32767).astype(np.int16).tobytes())
print("mezcla lista", total.shape[0] / SR, "s")
