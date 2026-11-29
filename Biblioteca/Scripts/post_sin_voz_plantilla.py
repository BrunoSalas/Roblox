"""Post-producción del short "Max at every IQ level" (serie de Max).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16,
pone música y efectos generados por código, quema los textos en inglés y termina con fade out.
Sin voz.

Uso: python3 post.py <toma.mkv> <F0> <FN> <x y w h del recorte>
"""
import wave, subprocess, os, sys
import numpy as np

A = os.path.dirname(os.path.abspath(__file__))
TOMA = sys.argv[1]
F0, FN = int(sys.argv[2]), int(sys.argv[3])
CX, CY, CW, CH = (int(v) for v in sys.argv[4:8])
FPS = 30
TOTAL = 35.0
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
INF = r"{\fnDejaVu Sans\b1}∞{\fnArchivo Black\b0}"
TEXTOS = [  # (inicio, fin, estilo, texto ass, texto srt)
    (0.10, 2.50, "Titulo", "MAX AT EVERY\\NIQ LEVEL", "Max at every IQ level"),
    (2.50, 8.45, "Nivel", "1 IQ", "1 IQ"),
    (7.70, 8.45, "Sub", "Respawn and try again!", "Respawn and try again!"),
    (8.50, 14.95, "Nivel", "100 IQ", "100 IQ"),
    (15.0, 23.95, "Nivel", "1000 IQ", "1000 IQ"),
    (24.0, 31.95, "Nivel", INF + " IQ", "Infinite IQ"),
    (25.9, 26.9, "Sub", "Ctrl + Delete", "Ctrl + Delete"),
    (32.2, 34.9, "Pregunta", "What's YOUR IQ?", "What's YOUR IQ?"),
]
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
Style: Nivel,Archivo Black,128,&H000AD6FF,&H000AD6FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,11,5,8,60,60,240,1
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

# música: chiptune alegre en Do; cada nivel de IQ sube un tono y gana capas
bpm = 128; beat = 60 / bpm
prog = [(48, [64, 67, 72]), (45, [64, 69, 72]), (41, [65, 69, 72]), (43, [62, 67, 71])]  # C Am F G
mel = [72, 76, 79, 76, 77, 76, 74, None, 72, 74, 76, 79, 81, 79, 76, None]
SECC = [(0.0, 2.5, 0, 1), (2.5, 8.5, 0, 2), (8.5, 15.0, 2, 3), (15.0, 24.0, 4, 3), (24.0, 32.0, 7, 4), (32.0, 35.0, 0, 2)]
t = 0.0; b = 0
while t < TOTAL:
    if 5.85 <= t < 6.5 or 26.75 <= t < 27.0:  # silencio en el golpe y en el borrado
        t += beat / 2; b += 1; continue
    tr, capas = next((s[2], s[3]) for s in SECC if s[0] <= t < s[1])
    root, ch = prog[(b // 8) % 4]
    if b % 2 == 0:
        s = osc(nota(root + tr), beat * 0.45, "tri") * np.exp(-np.linspace(0, 5, int(beat * 0.45 * SR))); add(s, t, 0.22)
        if capas >= 2: kick(t)
    else:
        if capas >= 2: hat(t)
        for k, mm in enumerate(ch):
            s = osc(nota(mm + tr), 0.1, "square") * np.exp(-np.linspace(0, 10, int(0.1 * SR))); add(lp(s, 4), t + k * 0.02, 0.035)
    if capas >= 3:
        mm = mel[b % len(mel)]
        if mm:
            s = osc(nota(mm + tr), beat * 0.42, "square") * np.exp(-np.linspace(0, 4, int(beat * 0.42 * SR))); add(lp(s, 3), t, 0.06)
    if capas >= 4 and b % 2 == 1: hat(t + beat / 4, 0.8)
    t += beat / 2; b += 1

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
    elif tipo == "golpe":
        n = int(0.3 * SR); add(osc(np.linspace(200, 60, n), 0.3) * np.exp(-np.linspace(0, 7, n)), t, 0.8 * g, D)

EFECTOS = [("whoosh", 0.0), ("golpe", 2.5), ("pasos", 3.3), ("whoosh", 5.0, 0.7), ("boom", 5.9), ("chisporroteo", 6.0),
           ("reaparecer", 7.6), ("golpe", 8.5)]
for tt in (9.3, 10.3, 11.3, 12.2, 13.0): EFECTOS += [("salto", tt), ("aterriza", tt + 0.6, 0.6)]
EFECTOS += [("ding", 14.0, 0.7), ("golpe", 15.0)]
for k in range(6): EFECTOS.append(("pop", 17.8 + k * 0.27))
EFECTOS += [("pasos", 19.4), ("pasos", 20.6), ("ding", 22.3), ("golpe", 24.0, 1.2), ("click", 24.8), ("teclas", 25.9),
            ("borrar", 26.8), ("salto", 28.6), ("aterriza", 29.2), ("reaparecer", 32.0), ("pasos", 33.6, 0.8), ("whoosh", 34.3)]
for tipo, tt, *g in EFECTOS:
    sfx(tipo, tt, *(g or [1.0]))

mus = mix[:N].copy(); fx = sfxm[:N].copy()
mus = mus / max(1e-6, np.abs(mus).max()) * 0.5
fx = fx / max(1e-6, np.abs(fx).max()) * 0.75
final = mus + fx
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
                "-c:v", "libx264", "-crf", "21", "-maxrate", "3200k", "-bufsize", "6400k", "-preset", "veryfast", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", tmp], check=True)
os.replace(tmp, os.path.join(A, "final", "short_final.mp4"))
print("Listo: final/short_final.mp4")
