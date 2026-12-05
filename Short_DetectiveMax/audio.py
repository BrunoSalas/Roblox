# Mezcla de audio de "Detective Max: ¿Quién se comió la última pizza?": voces Kokoro + efectos y música por código
import numpy as np, wave
SR = 48000; DUR = 49.0; N = int(SR * DUR)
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
def golpe(t, g=0.5, f=70):
    d = tt(0.35); add(np.sin(2 * np.pi * f * d) * np.exp(-d * 14) + fil(noise(0.35), 60, 900) * np.exp(-d * 20) * 0.6, t, g)
def click(t, g=0.3, f=1800):
    d = tt(0.05); add(fil(noise(0.05), 1500, 9000) * np.exp(-d * 120) + 0.5 * np.sin(2 * np.pi * f * d) * np.exp(-d * 90), t, g)
def paso(t, g=0.13, pan=0.0):
    d = tt(0.12); add(fil(noise(0.12), 120, 1800) * np.exp(-d * 40) + 0.4 * np.sin(2 * np.pi * 90 * d) * np.exp(-d * 30), t, g, pan)
def pasos(a, b, p=0.4, g=0.12):
    x = a
    while x < b: paso(x, g * rng.uniform(0.8, 1.1)); x += p
def gota(t, g=0.12):
    add(sweep(1800, 700, 0.09) * np.exp(-tt(0.09) * 30), t, g)
def whoosh(t, d=0.4, g=0.25, up=True):
    n = fil(noise(d), 300, 5000); e = np.sin(np.pi * np.linspace(0, 1, len(n))) ** 2
    add(n * e * (np.linspace(0.3, 1, len(n)) if up else 1), t, g)
# dun dun duuun (metales graves)
def metal(f, d, g, t):
    x = tt(d); s = sum(a * np.sign(np.sin(2 * np.pi * f * h * x)) * 0.5 + a * np.sin(2 * np.pi * f * h * x) for h, a in ((1, 1), (2, 0.4), (3, 0.2)))
    add(fil(s, 40, 2500) * env(len(x), 0.01, 0.15) * np.exp(-x * (1.2 / d)), t, g)
metal(110, 0.22, 0.10, 0.02); metal(103.8, 0.22, 0.10, 0.27); metal(92.5, 1.0, 0.12, 0.52)
golpe(0.02, 0.35, 55)
# puerta / contraluz: zumbido del pasillo
add(fil(noise(2.2), 100, 300) * env(int(2.2 * SR), 0.3, 0.4) * 0.5, 2.3, 0.04)
# chasquido de dedos y apagón
add(fil(noise(0.04), 2500, 9000) * np.exp(-tt(0.04) * 160), 4.72, 0.7)
click(4.80, 0.4, 600); golpe(4.82, 0.35, 45)
add(sweep(240, 50, 0.6) * env(int(0.6 * SR), 0.005, 0.3), 4.82, 0.08)   # power down
# persiana bajando (traqueteo)
for k in range(14): click(5.2 + k * 0.04 + rng.uniform(0, 0.012), 0.10, 2600 + rng.uniform(-300, 300))
add(fil(noise(0.5), 800, 5000) * env(int(0.5 * SR), 0.02, 0.2), 5.2, 0.06)
# lámpara: clic + zumbido con parpadeo
click(6.33, 0.5, 900); golpe(6.34, 0.12, 120)
d = tt(0.9); add((np.sin(2 * np.pi * 100 * d) + 0.5 * np.sin(2 * np.pi * 200 * d)) * env(len(d), 0.02, 0.4) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 14 * d))), 6.35, 0.025)
# giro de la lámpara (rechinido) y empujón
add(sweep(900, 1300, 0.35) * env(int(0.35 * SR), 0.05, 0.1) * (0.6 + 0.4 * np.sin(2 * np.pi * 30 * tt(0.35))), 6.6, 0.04)
add(sweep(1100, 1500, 0.4) * env(int(0.4 * SR), 0.05, 0.1) * (0.6 + 0.4 * np.sin(2 * np.pi * 30 * tt(0.4))), 8.85, 0.045)
# sudor y saliva
for g in (12.85, 17.35, 26.15): gota(g)
d = tt(0.35); add(fil(noise(0.35), 150, 900) * np.sin(np.pi * np.linspace(0, 1, len(d))) + 0.5 * sweep(300, 120, 0.35) * np.sin(np.pi * np.linspace(0, 1, len(d))), 16.8, 0.3)  # gulp
# apoyar manos en la mesa
golpe(13.72, 0.25, 90); golpe(13.75, 0.2, 110)
# pasos a Leo, rodilla, lupa
pasos(17.3, 17.75, 0.22, 0.1); golpe(17.95, 0.3, 80)
for k, f in enumerate((2093, 2637, 3136)): add(tono(f, 0.8, 4, (1,)), 18.35 + 0.05 * k, 0.025)   # brillo de la lupa
# olfateo
for k in range(3): add(fil(noise(0.12), 2000, 7000) * np.sin(np.pi * np.linspace(0, 1, int(0.12 * SR))), 19.72 + k * 0.13, 0.12)
# pista: la mancha (acorde misterioso)
for k, f in enumerate((233, 277, 349, 415)): add(tono(f, 1.4, 1.6, (1, 0.2)), 24.6 + 0.03 * k, 0.03)
add(sweep(1200, 2400, 0.5) * env(int(0.5 * SR), 0.2, 0.2), 24.6, 0.02)
# "¡Silencio en la sala!": martillo de juez
golpe(26.95, 0.5, 160); golpe(27.2, 0.45, 160)
# caminata de la deducción
pasos(28.6, 33.3, 0.46, 0.09)
# redoble creciente
x = 33.55
while x < 34.68:
    k = (x - 33.55) / 1.13
    d = tt(0.05); add(fil(noise(0.05), 300, 6000) * np.exp(-d * 60), x, 0.05 + 0.2 * k)
    x += 0.07 - 0.03 * k
# giro + golpe orquestal en "¡CARA!"
whoosh(34.5, 0.3, 0.35)
for f in (65.4, 98, 130.8, 196, 261.6, 311): add(tono(f, 1.2, 2.2, (1, 0.5, 0.25)), 34.73, 0.05)
golpe(34.73, 0.6, 50)
# cámara lenta: drone grave + latidos + vuelo de la porción
d = tt(1.5); add((np.sin(2 * np.pi * 55 * d) + 0.4 * np.sin(2 * np.pi * 82.5 * d)) * env(len(d), 0.2, 0.2), 34.95, 0.06)
for b in (35.15, 35.75): golpe(b, 0.25, 50); golpe(b + 0.18, 0.18, 50)
add(fil(noise(1.4), 200, 1500) * np.sin(np.pi * np.linspace(0, 1, int(1.4 * SR))) * 0.6, 34.95, 0.06)
# ¡PLAF! + luces + disco rayado
d = tt(0.4); add(fil(noise(0.4), 100, 2500) * np.exp(-d * 12) * (1 + 0.6 * np.sin(2 * np.pi * 18 * d)), 36.4, 0.7)
golpe(36.4, 0.35, 70); click(36.41, 0.35, 700)
d = tt(0.45); add((sweep(900, 180, 0.45) + fil(noise(0.45), 500, 4000) * 0.6) * env(len(d), 0.005, 0.1), 36.42, 0.2)
# grillos en el silencio incómodo
d = tt(2.0)
for k in range(2):
    c = np.sin(2 * np.pi * (4300 + 500 * k) * d) * ((np.sin(2 * np.pi * (15 + 4 * k) * d) > 0.5) * (np.sin(2 * np.pi * 1.1 * d + k) > 0)).astype(float)
    add(c * env(len(d), 0.2, 0.3), 36.65, 0.018, (-0.4, 0.4)[k])
# ojo que tiembla (tics)
for k in range(8): click(37.65 + k * 0.12, 0.08, 3200)
# agarrar, mordisco y masticar
click(39.4, 0.15, 500)
d = tt(0.18); add(fil(noise(0.18), 800, 7000) * np.exp(-d * 25), 40.25, 0.6)        # crunch
for k in range(5): add(fil(noise(0.09), 200, 2000) * np.exp(-tt(0.09) * 30), 40.45 + k * 0.12, 0.18)
# remate de batería tras "Caso cerrado"
golpe(42.3, 0.25, 90); click(42.45, 0.2, 200); add(fil(noise(0.6), 5000, 12000) * np.exp(-tt(0.6) * 6), 42.6, 0.12)
# palmada en la cara
d = tt(0.18); add(fil(noise(0.18), 900, 9000) * np.exp(-d * 40) + 0.4 * np.sin(2 * np.pi * 220 * d) * np.exp(-d * 30), 42.7, 0.5)
# campanita del llamado a suscribirse
for k, f in enumerate((1047, 1319, 1568)): add(tono(f, 0.6, 6, (1,)), 46.55 + 0.07 * k, 0.05)
# ---------- música ----------
def pluck(f, d=0.35, dec=9): t = tt(d); return (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * 2 * f * t) + 0.15 * np.sin(2 * np.pi * 3 * f * t)) * np.exp(-t * dec)
def bajo(f, d=0.45): t = tt(d); return (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t)) * np.exp(-t * 5) * env(len(t), 0.01, 0.05)
def escobilla(t, g): d = tt(0.18); add(fil(noise(0.18), 3000, 10000) * np.exp(-d * 18), t, g, 0.3, mus)
def piano(fs, t, g, d=1.2): add(sum(pluck(f, d, 3) for f in fs), t, g, -0.2, mus)
# comedia ligera (día): pizzicato de suspenso
def pizzi(a, b, g):
    x = a; k = 0; mel = [392, 0, 466, 0, 392, 0, 349, 0]
    while x < b:
        n = mel[k % 8]
        if n: add(pluck(n, 0.2, 14), x, g, 0.2, mus)
        if k % 2 == 0: add(bajo(98, 0.25), x, g * 1.6, -0.2, mus)
        x += 0.25; k += 1
pizzi(0.9, 4.7, 0.05)
# jazz noir: contrabajo caminante + escobillas + acordes menores (90 bpm)
def noir(a, b, g):
    beat = 60 / 90; x = a; k = 0
    walk = [110, 131, 147, 165, 147, 131, 123, 110, 98, 110, 131, 117, 110, 104, 98, 92.5]
    acordes = [(220, 262, 330, 392), (196, 233, 294, 349), (175, 220, 262, 330), (165, 208, 247, 311)]
    while x < b:
        add(bajo(walk[k % 16]), x, g * 1.5, -0.2, mus)
        escobilla(x + beat * 0.66, g * 0.5)
        if k % 4 == 0: piano(acordes[(k // 4) % 4], x, g * 0.45)
        x += beat; k += 1
noir(6.9, 33.45, 0.05)
# final alegre (swing en mayor)
def outro(a, b, g):
    beat = 60 / 120; x = a; k = 0
    walk = [131, 165, 196, 220, 233, 220, 196, 165]
    while x < b:
        add(bajo(walk[k % 8], 0.35), x, g * 1.4, -0.2, mus)
        escobilla(x + beat * 0.66, g * 0.6)
        if k % 2 == 0: piano((262, 330, 392, 466) if (k // 4) % 2 == 0 else (349, 440, 523, 622), x, g * 0.4, 0.6)
        x += beat; k += 1
outro(42.3, DUR, 0.05)
# ---------- voces ----------
VO = [('v01', 0.45), ('v02', 2.7), ('v03', 9.5), ('v04', 11.85), ('v05', 13.9), ('v06', 18.65), ('v07', 21.35), ('v08', 22.35),
      ('v09', 25.35), ('v10', 26.85), ('v11', 28.9), ('v12', 31.3), ('v13', 33.6), ('v14', 41.0), ('v15', 46.6)]
voz_env = np.zeros(N)
for n, t in VO:
    v = rd(f'audio/voces/{n}.wav')
    if n == 'v09': cut = int((26.9 - 25.35) * SR); v = v[:cut] * env(cut, 0.005, 0.06)
    out = v.copy()
    noir_eco = 4.8 <= t < 36.4
    for dly, att in ([(0.031, 0.12), (0.057, 0.08), (0.11, 0.05)] if noir_eco else [(0.029, 0.08), (0.051, 0.05)]):
        dd = int(dly * SR); out[dd:] += v[:-dd] * att
    if n == 'v01': out = out * 1.05
    add(out, t, 0.95)
    i = t2i(t); voz_env[i:i + len(out)] = 1
# compresión lateral: la música baja cuando hay voz
k = int(0.15 * SR); sm = np.convolve(voz_env, np.ones(k) / k, mode='same')
mus *= (1 - 0.55 * sm)[:, None]
mix += mus
# ---------- master ----------
fade = np.ones(N); nf = int(0.7 * SR); fade[-nf:] = np.linspace(1, 0, nf); mix *= fade[:, None]
vm = np.concatenate([mix[t2i(a):t2i(b)] for a, b in [(2.7, 4.5), (9.5, 11.5), (28.9, 30.7), (41.0, 42.2)]]).mean(1)
vr = 20 * np.log10(np.sqrt((vm ** 2).mean())); sc = 10 ** ((-16.5 - vr) / 20); mix *= sc
mix = np.tanh(mix * 1.1) / np.tanh(1.1) * 0.95
w = wave.open('audio/mezcla.wav', 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((np.clip(mix, -1, 1) * 32767).astype(np.int16).tobytes()); w.close()
print('mezcla ok', DUR, 's, escala', round(sc, 2))
