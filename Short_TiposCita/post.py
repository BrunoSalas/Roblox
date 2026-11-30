"""Post-producción del short "Types of players on a first date" (Max de mesero).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16,
pone música y efectos generados por código, quema los textos en inglés y termina con fade out.
Sin voz.

Uso: python3 post.py <toma.mkv> <F0> <FN> <x y w h del recorte>
"""
import wave, subprocess, os, sys
import numpy as np
def leer(p):
    w = wave.open(p); assert w.getframerate() == 44100, p
    return np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768

A = os.path.dirname(os.path.abspath(__file__))
TOMA = sys.argv[1]
F0, FN = int(sys.argv[2]), int(sys.argv[3])
CX, CY, CW, CH = (int(v) for v in sys.argv[4:8])
FPS = 30
TOTAL = 62.0
FADE = 1.0
SR = 44100
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final"), exist_ok=True)
print("historia en la toma:", (FN - F0) / FPS, "s (esperado", TOTAL, ")")

# ---------- textos ----------
def ass_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h}:{mm:02}:{s:05.2f}"
def srt_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h:02}:{mm:02}:{int(s):02},{int(round((s % 1) * 1000)):03}"
POP = r"{\fad(100,80)\t(0,140,\fscx115\fscy115)\t(140,240,\fscx100\fscy100)}"
TEXTOS = [  # (inicio, fin, estilo, texto ass, texto srt)
    (0.10, 2.95, "Titulo", "TYPES OF PLAYERS\\NON A FIRST DATE", "Types of players on a first date"),
    (3.00, 9.95, "Nivel", "#1 THE\\NCHEAPSKATE", "#1 The cheapskate"),
    (10.0, 17.95, "Nivel", "#2 THE\\NSHOW-OFF", "#2 The show-off"),
    (18.0, 26.95, "Nivel", "#3 THE\\NJEALOUS ONE", "#3 The jealous one"),
    (27.0, 36.95, "Nivel", "#4 THE GAMER", "#4 The gamer"),
    (37.0, 53.95, "Nivel", "#5 THE\\NREAL ONE", "#5 The real one"),
    (55.4, 60.4, "Nivel", "BONUS:\\NTHE REJECTS", "Bonus: the rejects"),
    (60.5, 61.95, "Pregunta", "WHICH ONE\\NARE YOU?\\N{\\fs70}Be honest", "Which one are you? Be honest"),
]
# ---------- voces (Piper TTS, un clip por línea en audio/voces/vNN.wav) ----------
import json
VOCES = json.load(open(os.path.join(A, "audio", "voces.json")))
NOMBRE = {"MIA": "Mia", "MAX": "Max", "PAN": "Pancho", "RIC": "Rico", "KEV": "Kevin", "PIX": "Pixel", "LEO": "Leo", "NAR": ""}
def partir(t, n=24):
    pal, l, out = t.split(), "", []
    for p in pal:
        if len(l) + len(p) + 1 > n and l: out.append(l); l = p
        else: l = (l + " " + p).strip()
    out.append(l); return "\\N".join(out)
for v in VOCES:
    if v["quien"] == "NAR" and v["id"] not in (4, 27, 28): continue   # el resto ya está en los carteles
    a, b = v["t0"], v["t0"] + max(v["dur"], 0.9) + 0.15
    quien = NOMBRE[v["quien"]]
    tx = v["texto"].replace("G G!", "GG!").replace("che", "che—") if v["id"] == 3 else v["texto"].replace("G G!", "GG!")
    TEXTOS.append((a, min(b, 61.95), "Sub", partir(tx), (quien + ": " if quien else "") + tx))
subs = sorted([x for x in TEXTOS if x[2] == "Sub"]); TEXTOS = [x for x in TEXTOS if x[2] != "Sub"]
for k, x in enumerate(subs):
    fin = x[1] if k + 1 == len(subs) else min(x[1], subs[k + 1][0] - 0.02)
    TEXTOS.append((x[0], fin, x[2], x[3], x[4]))
ev, srt = [], []
for a, b, st, txt, en in TEXTOS:
    ev.append(f"Dialogue: {1 if st != 'Sub' else 0},{ass_t(a)},{ass_t(b)},{st},,0,0,0,,{POP}{txt}")
    srt.append((a, b, en))
srt.sort()
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,70,&H00FFFFFF,&H00FFFFFF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,7,3,2,90,90,600,1
Style: Titulo,Archivo Black,92,&H00FFFFFF,&H00FFFFFF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,10,4,8,60,60,250,1
Style: Nivel,Archivo Black,104,&H000AD6FF,&H000AD6FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,11,5,8,60,60,240,1
Style: Pregunta,Archivo Black,96,&H00F0C94C,&H00F0C94C,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,10,4,5,70,70,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(ev) + "\n"
open(os.path.join(A, "final", "textos.ass"), "w", encoding="utf-8").write(ass)
with open(os.path.join(A, "final", "subtitulos_en.srt"), "w", encoding="utf-8") as f:
    for i, (a, b, x) in enumerate(srt, 1):
        f.write(f"{i}\n{srt_t(a)} --> {srt_t(b)}\n{x}\n\n")

# ---------- música y efectos (generados por código, libres de derechos) ----------
rng = np.random.default_rng(5)
N = int(TOTAL * SR)
mix = np.zeros(N + SR * 3)
sfxm = np.zeros(N + SR * 3)
def add(sig, t, gain=1.0, dst=None):
    d = mix if dst is None else dst
    i = int(t * SR); j = min(len(d), i + len(sig))
    if j > i: d[i:j] += sig[: j - i] * gain
def osc(freq, dur, kind="sine"):
    n = int(dur * SR)
    f = np.asarray(freq, float) if np.ndim(freq) else np.full(n, float(freq))
    ph = np.cumsum(f[:n]) / SR
    if kind == "sine": return np.sin(2 * np.pi * ph)
    if kind == "square": return np.sign(np.sin(2 * np.pi * ph)) * 0.6
    if kind == "tri": return 2 * np.abs(2 * (ph % 1) - 1) - 1
def env(n, a=0.005, r=0.05):
    e = np.ones(n); na, nr = int(a * SR), int(r * SR)
    if na: e[:na] = np.linspace(0, 1, na)
    if nr and nr < n: e[-nr:] *= np.linspace(1, 0, nr)
    return e
def lp(x, k=6): return np.convolve(x, np.ones(k) / k, mode="same")
def nota(m): return 440 * 2 ** ((m - 69) / 12)
def ruido(n): return rng.standard_normal(n)
def kick(t, g=1.0):
    n = int(0.18 * SR); add(osc(np.linspace(140, 45, n), 0.18) * np.exp(-np.linspace(0, 9, n)), t, 0.5 * g)
def hat(t, g=1.0):
    n = int(0.04 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 14, n)), t, 0.06 * g)

# música: lo-fi alegre de cita (Fmaj7 Em7 Dm7 Cmaj7); cada tipo cambia el tono y las capas
bpm = 104; beat = 60 / bpm
prog = [(41, [64, 69, 72, 76]), (40, [62, 67, 71, 74]), (38, [60, 65, 69, 72]), (36, [59, 64, 67, 71])]
mel = [76, None, 79, 77, 76, None, 74, 72, 74, None, 76, 74, 72, None, 69, None]
SECC = [(0.0, 3.0, 0, 2), (3.0, 6.25, 0, 3), (6.25, 10.0, 99, 0), (10.0, 18.0, 2, 4), (18.0, 27.0, -2, 3),
        (27.0, 33.8, 3, 2), (33.8, 37.0, 3, 4), (37.0, 50.9, 5, 4), (50.9, 51.6, 99, 0), (51.6, 54.0, 5, 3), (54.0, 55.4, 0, 2), (55.4, 57.8, 7, 4), (57.8, 62.0, 99, 0)]
t = 0.0; b = 0
while t < TOTAL:
    tr, capas = next((s_[2], s_[3]) for s_ in SECC if s_[0] <= t < s_[1])
    if tr == 99: t += beat / 2; b += 1; continue
    root, ch = prog[(b // 8) % 4]
    if b % 2 == 0:
        s_ = osc(nota(root + tr), beat * 0.5, "tri") * np.exp(-np.linspace(0, 4, int(beat * 0.5 * SR))); add(s_, t, 0.24)
        if capas >= 2 and b % 4 == 0: kick(t, 0.8)
    else:
        if capas >= 2: hat(t, 0.7)
    if b % 4 == 0:
        for k, mm in enumerate(ch):
            s_ = osc(nota(mm + tr), beat * 1.6) * np.exp(-np.linspace(0, 2.5, int(beat * 1.6 * SR))); add(lp(s_, 3), t + k * 0.015, 0.05)
    if capas >= 3:
        mm = mel[b % len(mel)]
        if mm:
            s_ = osc(nota(mm + tr), beat * 0.45, "tri") * np.exp(-np.linspace(0, 3, int(beat * 0.45 * SR))); add(s_, t, 0.09)
    if capas >= 4 and b % 2 == 1: hat(t + beat / 4, 0.6)
    t += beat / 2; b += 1
# tartamudeo de "lag" justo antes del corte
for t_lag, t_src in ((6.25, 5.95), (57.8, 57.5)):
    for k in range(5):
        seg = mix[int(t_src * SR): int((t_src + 0.12) * SR)].copy(); add(seg, t_lag + k * 0.12, 0.8 - k * 0.15)

def sfx(tipo, t, g=1.0):
    D = sfxm
    if tipo == "whoosh":
        n = int(0.6 * SR); add(lp(ruido(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.5 * g, D)
    elif tipo == "pasos":
        for k in range(5):
            n = int(0.05 * SR); add(lp(ruido(n), 3) * np.exp(-np.linspace(0, 16, n)), t + k * 0.24, 0.3 * g, D)
    elif tipo == "boom":
        n = int(1.0 * SR); add(osc(np.linspace(90, 30, n), 1.0) * np.exp(-np.linspace(0, 5, n)) + 0.6 * lp(ruido(n), 6) * np.exp(-np.linspace(0, 6, n)), t, 1.0 * g, D)
    elif tipo == "chisporroteo":
        for k in range(14):
            n = int(0.03 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 10, n)), t + rng.uniform(0, 1.4), 0.3 * g, D)
    elif tipo == "reaparecer":
        for k, mm in enumerate([72, 76, 79, 84]):
            s = osc(nota(mm), 0.22) * np.exp(-np.linspace(0, 6, int(0.22 * SR))); add(s, t + k * 0.06, 0.2 * g, D)
    elif tipo == "salto":
        n = int(0.22 * SR); add(osc(np.linspace(300, 700, n), 0.22, "square") * env(n, 0.003, 0.08), t, 0.12 * g, D)
    elif tipo == "aterriza":
        n = int(0.25 * SR); add(osc(np.linspace(120, 50, n), 0.25) * np.exp(-np.linspace(0, 8, n)) + 0.3 * lp(ruido(n), 8) * np.exp(-np.linspace(0, 12, n)), t, 0.6 * g, D)
    elif tipo == "pop":
        n = int(0.12 * SR); add(osc(np.linspace(400, 1200, n), 0.12) * env(n, 0.002, 0.06), t, 0.35 * g, D)
    elif tipo == "ding":
        for k, mm in enumerate([84, 88, 91, 96]):
            s = osc(nota(mm), 0.5) * np.exp(-np.linspace(0, 5, int(0.5 * SR))); add(s, t + k * 0.07, 0.14 * g, D)
    elif tipo == "click":
        n = int(0.03 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 20, n)), t, 0.5 * g, D)
    elif tipo == "teclas":
        for k in range(3):
            n = int(0.04 * SR); add(lp(ruido(n), 2) * np.exp(-np.linspace(0, 18, n)), t + k * 0.12, 0.45 * g, D)
    elif tipo == "borrar":
        n = int(1.6 * SR); f = np.linspace(1200, 80, n)
        add(osc(f, 1.6, "square") * np.linspace(1, 0, n) ** 1.5 * 0.4 + lp(ruido(n), 20) * np.sin(np.linspace(0, np.pi, n)) * 0.6, t, 0.5 * g, D)
    elif tipo == "glitch":
        for k in range(10):
            n = int(0.05 * SR); add(np.sign(np.sin(np.linspace(0, rng.uniform(40, 200), n))) * 0.5 * env(n, 0.001, 0.01), t + k * 0.06, 0.25 * g, D)
    elif tipo == "moneda":
        for k, mm in enumerate([88, 95]):
            s = osc(nota(mm), 0.25, "square") * np.exp(-np.linspace(0, 8, int(0.25 * SR))); add(lp(s, 2), t + k * 0.08, 0.1 * g, D)
    elif tipo == "helice":
        n = int(4.0 * SR); tt = np.arange(n) / SR
        add(lp(ruido(n), 12) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 11 * tt))) * np.minimum(1, tt / 0.6) * np.minimum(1, (4.0 - tt) / 1.0), t, 0.55 * g, D)
    elif tipo == "foto":
        n = int(0.08 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 12, n)), t, 0.5 * g, D)
        add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 12, n)), t + 0.09, 0.35 * g, D)
    elif tipo == "enojo":
        n = int(0.5 * SR); add(osc(90, 0.5, "square") * env(n, 0.01, 0.1) * (0.6 + 0.4 * np.sin(np.linspace(0, 60, n))), t, 0.12 * g, D)
    elif tipo == "crash":
        for k in range(8):
            n = int(0.12 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 9, n)), t + k * 0.05, 0.35 * g, D)
            s = osc(nota(rng.integers(90, 100)), 0.15) * np.exp(-np.linspace(0, 10, int(0.15 * SR))); add(s, t + k * 0.05, 0.12 * g, D)
    elif tipo == "blips":
        for k in range(14):
            s = osc(nota(rng.integers(72, 90)), 0.06, "square") * env(int(0.06 * SR), 0.002, 0.02); add(s, t + k * 0.21, 0.05 * g, D)
    elif tipo == "victoria":
        for k, mm in enumerate([72, 76, 79, 84, 79, 84]):
            s = osc(nota(mm), 0.18, "square") * np.exp(-np.linspace(0, 4, int(0.18 * SR))); add(lp(s, 3), t + k * 0.11, 0.12 * g, D)
    elif tipo == "huh":
        n = int(0.35 * SR); add(osc(np.linspace(300, 520, n), 0.35, "tri") * env(n, 0.01, 0.1), t, 0.18 * g, D)
    elif tipo == "chispas":
        for k in range(6):
            s = osc(nota(96 + (k % 3) * 3), 0.2) * np.exp(-np.linspace(0, 7, int(0.2 * SR))); add(s, t + k * 0.05, 0.07 * g, D)
    elif tipo == "chirrido":
        for k in range(5):
            n = int(0.16 * SR); add(osc(np.linspace(1500, 2100, n), 0.16) * env(n, 0.01, 0.05), t + k * 0.5, 0.05 * g, D)
    elif tipo == "trombon":
        for k, mm in enumerate([62, 61, 60, 59]):
            d_ = 0.32 if k < 3 else 0.9
            n = int(d_ * SR); f = np.full(n, nota(mm)) * (1 + 0.012 * np.sin(np.linspace(0, 30 * d_, n)))
            add(lp(osc(f, d_, "square"), 6) * env(n, 0.02, 0.12), t + k * 0.34, 0.16 * g, D)
    elif tipo == "golpe":
        n = int(0.3 * SR); add(osc(np.linspace(200, 60, n), 0.3) * np.exp(-np.linspace(0, 7, n)), t, 0.8 * g, D)

EFECTOS = [("whoosh", 0.0), ("pasos", 0.2, 0.6), ("pop", 3.0), ("click", 4.8), ("glitch", 6.25), ("moneda", 8.7), ("moneda", 8.85, 0.7),
           ("golpe", 10.0, 0.7), ("helice", 10.0), ("whoosh", 11.2, 0.9), ("pasos", 12.6), ("ding", 15.95, 0.6), ("foto", 16.75), ("foto", 17.3),
           ("pop", 18.0), ("chispas", 18.7, 0.7), ("enojo", 19.4), ("pasos", 21.0, 0.5), ("pasos", 22.2, 0.5), ("salto", 24.3), ("crash", 24.4),
           ("enojo", 24.95), ("golpe", 25.7, 0.6), ("pop", 27.0), ("blips", 27.2), ("blips", 30.2), ("pasos", 31.7, 0.6), ("victoria", 33.8),
           ("huh", 36.25), ("pop", 37.0), ("pasos", 37.1, 0.6), ("chispas", 39.8), ("ding", 40.0, 0.5), ("pasos", 43.7, 0.5), ("moneda", 46.0),
           ("ding", 46.2, 0.6), ("whoosh", 48.0, 0.7), ("pasos", 48.2, 0.5), ("golpe", 50.95), ("aterriza", 51.3), ("whoosh", 54.0, 0.7), ("chirrido", 54.3),
           ("whoosh", 55.4), ("pasos", 55.5, 0.6), ("foto", 55.8), ("enojo", 55.8), ("blips", 55.6, 0.8), ("click", 57.55),
           ("glitch", 57.8), ("glitch", 58.4, 0.7), ("huh", 58.95), ("trombon", 59.4), ("golpe", 60.1), ("aterriza", 60.25), ("whoosh", 60.5, 0.6)]
for tipo, tt, *g in EFECTOS:
    sfx(tipo, tt, *(g or [1.0]))

mus = mix[:N].copy(); fx = sfxm[:N].copy()
vz = np.zeros(N)
for v in VOCES:
    c = leer(os.path.join(A, "audio", "voces", f"v{v['id']:02}.wav"))
    i = int(v["t0"] * SR); j = min(N, i + len(c)); vz[i:j] += c[: j - i]
env_v = np.convolve(np.abs(vz), np.ones(int(0.25 * SR)) / int(0.25 * SR), "same")
duck = 1 - 0.65 * np.clip(env_v / 0.04, 0, 1)
mus = mus / max(1e-6, np.abs(mus).max()) * 0.5
fx = fx / max(1e-6, np.abs(fx).max()) * 0.75
final = mus * duck + fx * (1 - 0.35 * np.clip(env_v / 0.04, 0, 1)) + vz * 0.95
fade = np.ones(N); nf = int(FADE * SR); fade[-nf:] = np.linspace(1, 0, nf) ** 1.5
final *= fade
final = final / max(1e-6, np.abs(final).max()) * 0.9
with wave.open(os.path.join(A, "audio", "mezcla.wav"), "wb") as q:
    q.setnchannels(1); q.setsampwidth(2); q.setframerate(SR); q.writeframes((final * 32767).astype(np.int16).tobytes())

# ---------- video final ----------
tmp = os.path.join(A, "final", "short_final.tmp.mp4")
vf = (f"select=between(n\\,{F0}\\,{FN - 1}),setpts=N/{FPS}/TB,"
      f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,setsar=1,fps={FPS},"
      f"ass={os.path.join(A, 'final', 'textos.ass')},fade=t=out:st={TOTAL - FADE:.2f}:d={FADE}")
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", TOMA, "-i", os.path.join(A, "audio", "mezcla.wav"),
                "-t", f"{TOTAL:.3f}", "-map", "0:v", "-map", "1:a", "-vf", vf,
                "-c:v", "libx264", "-crf", "21", "-maxrate", "2900k", "-bufsize", "5800k", "-preset", "veryfast", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", tmp], check=True)
os.replace(tmp, os.path.join(A, "final", "short_final.mp4"))
print("Listo: final/short_final.mp4")
