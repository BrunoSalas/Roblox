"""Post-producción del short "Cuando tu amigo conoce un atajo" (serie de Max).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16, pone las voces en español
(Kokoro TTS, clips en audio/voces/vNN.wav), música y efectos generados por código, quema subtítulos en inglés
y termina con fade out (sin "CONTINUARÁ").

Uso: python3 post.py <toma.mkv> <F0> <FN> <x y w h del recorte>
"""
import wave, subprocess, os, sys
import numpy as np

A = os.path.dirname(os.path.abspath(__file__))
TOMA = sys.argv[1]
F0, FN = int(sys.argv[2]), int(sys.argv[3])
CX, CY, CW, CH = (int(v) for v in sys.argv[4:8])
FPS = 30
TOTAL = (FN - F0) / FPS
FADE = 2.2
SR = 44100
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final"), exist_ok=True)
print("historia en la toma:", TOTAL, "s (esperado 60)")

def leer(p):
    w = wave.open(p); assert w.getframerate() == SR, p
    return np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768

# ---------- voces (español) + subtítulos (inglés) ----------
# (clip, inicio, personaje, subtítulo en inglés)
VOZ = [
    (1, 0.2, "Leo", "The obby? Nah. I know a shortcut."),
    (2, 3.9, "Max", "This is Leo. He arrived on the red truck yesterday... and already thinks he's an expert."),
    (3, 8.9, "Noob", "The normal path takes five minutes."),
    (4, 12.2, "Leo", "Five minutes is for noobs."),
    (5, 14.4, "Leo", "Behind the rock!"),
    (6, 18.35, "Max", "Respawn and try again!"),
    (7, 19.7, "Leo", "That was the fake one. This bridge is secret."),
    (8, 22.5, "Max", "Leo... that bridge is glowing."),
    (9, 25.0, "Leo", "It glows because it's special."),
    (10, 28.9, "Max", "Respawn... and try again."),
    (11, 31.2, "Leo", "Last one. The belt takes you straight to the finish."),
    (12, 38.0, "Max", "Respawn... and... try again..."),
    (13, 41.8, "Leo", "Technically, you made progress."),
    (14, 43.8, None, ""),  # "Cuarenta minutos después..." va como título en pantalla
    (15, 47.1, "Noob", "Why did you take forty minutes?"),
    (16, 50.9, "Leo", "It was an experience shortcut."),
]
voz = np.zeros(int((TOTAL + 2) * SR))
subs = []
for ci, t0, quien, en in VOZ:
    c = leer(os.path.join(A, "audio", "voces", f"v{ci:02}.wav"))
    c = c / max(1e-6, np.abs(c).max()) * 0.95
    i = int(t0 * SR); j = min(len(voz), i + len(c)); voz[i:j] += c[: j - i]
    if en: subs.append((t0, t0 + len(c) / SR, quien, en))

def ass_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h}:{mm:02}:{s:05.2f}"
def srt_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h:02}:{mm:02}:{int(s):02},{int(round((s % 1) * 1000)):03}"
def partir(txt, n=26):  # parte en 2 líneas si es largo
    if len(txt) <= n: return txt, txt
    pal = txt.split(" "); mejor = None
    for k in range(1, len(pal)):
        a, b = " ".join(pal[:k]), " ".join(pal[k:])
        d = abs(len(a) - len(b))
        if mejor is None or d < mejor[0]: mejor = (d, a, b)
    return mejor[1] + "\\N" + mejor[2], txt
POP = r"{\fad(90,80)\t(0,130,\fscx110\fscy110)\t(130,230,\fscx100\fscy100)}"
ev, srt = [], []
for k, (a, b, quien, en) in enumerate(subs):
    b2 = max(b + 0.3, a + 1.1)
    if k + 1 < len(subs): b2 = min(b2, subs[k + 1][0] - 0.05)
    txt, plano = partir(en)
    ev.append(f"Dialogue: 0,{ass_t(a)},{ass_t(b2)},{quien},,0,0,0,,{POP}{txt}")
    srt.append((a, b2, f"{quien.upper()}: {plano}"))
TITULOS = [(0.2, 3.6, "Titulo", "WHEN YOUR FRIEND\\NKNOWS A SHORTCUT"),
           (14.9, 17.3, "Titulo", "SHORTCUT #1:\\NINVISIBLE WALL"),
           (25.0, 27.2, "Titulo", "SHORTCUT #2:\\N\"SECRET\" BRIDGE"),
           (32.2, 34.4, "Titulo", "SHORTCUT #3:\\NTHE BELT"),
           (43.75, 45.55, "Tarjeta", "40 MINUTES\\NLATER..."),
           (54.0, 57.0, "Titulo", "RULE: IN AN OBBY,\\NTHE LONG WAY IS\\NTHE SHORT WAY"),
           (57.0, TOTAL - 0.3, "Pregunta", "Do you have a\\Nfriend like Leo?")]
for a, b, st, txt in TITULOS:
    ev.append(f"Dialogue: 1,{ass_t(a)},{ass_t(b)},{st},,0,0,0,,{POP}{txt}")
    srt.append((a, b, txt.replace("\\N", " ")))
srt.sort()
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Max,Archivo Black,66,&H00F5E07A,&H00F5E07A,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,7,3,2,90,90,600,1
Style: Leo,Archivo Black,66,&H00FFFFFF,&H00FFFFFF,&H001A1AA0,&H64000000,0,0,0,0,100,100,0,0,1,7,3,2,90,90,600,1
Style: Noob,Archivo Black,66,&H0040E6FF,&H0040E6FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,7,3,2,90,90,600,1
Style: Titulo,Archivo Black,76,&H000AD6FF,&H000AD6FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,9,4,8,70,70,250,1
Style: Tarjeta,Archivo Black,110,&H00FFFFFF,&H00FFFFFF,&H00401030,&H64000000,0,0,0,0,100,100,0,0,1,9,4,5,70,70,0,1
Style: Pregunta,Archivo Black,80,&H00F0C94C,&H00F0C94C,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,9,4,5,80,80,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(ev) + "\n"
open(os.path.join(A, "final", "textos.ass"), "w", encoding="utf-8").write(ass)
with open(os.path.join(A, "final", "subtitulos_en.srt"), "w", encoding="utf-8") as f:
    for i, (a, b, x) in enumerate(srt, 1):
        f.write(f"{i}\n{srt_t(a)} --> {srt_t(b)}\n{x}\n\n")

# ---------- música y efectos (generados por código, libres de derechos) ----------
rng = np.random.default_rng(12)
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
def pluck(m, dur=0.28, brillo=6):  # cuerda pulsada tipo ukelele (Karplus-Strong simple)
    n = int(dur * SR); p = int(SR / nota(m)); buf = rng.uniform(-1, 1, p); out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]; buf[i % p] = 0.5 * (buf[i % p] + buf[(i + 1) % p]) * 0.996
    return out * np.exp(-np.linspace(0, brillo, n))

# música: ukelele + bajo saltarín en Do mayor (C G Am F), 116 bpm; para en seco con el scratch
bpm = 116; beat = 60 / bpm
prog = [(36, [60, 64, 67]), (43, [59, 62, 67]), (45, [60, 64, 69]), (41, [60, 65, 69])]
mel = [72, 74, 76, None, 79, 76, 74, None, 72, 74, 76, 79, 81, 79, 76, None]
cache = {}
def pl(m, d=0.28):
    k = (m, d)
    if k not in cache: cache[k] = pluck(m, d)
    return cache[k]
t = 0.0; b = 0
while t < TOTAL:
    pausa = (26.75 <= t < 27.4) or (43.45 <= t < 45.75) or (49.75 <= t < 50.85)
    if pausa: t += beat; b += 1; continue
    final = t >= 45.75
    vol = 0.6 if final else 1.0
    root, ch = prog[(b // 4) % 4]
    s = osc(nota(root), beat * 0.45, "tri") * np.exp(-np.linspace(0, 6, int(beat * 0.45 * SR))); add(s, t, 0.22 * vol)
    if b % 2 == 1:
        for k, mm in enumerate(ch): add(pl(mm, 0.22), t + k * 0.012, 0.09 * vol)
    else:
        for k, mm in enumerate(ch): add(pl(mm, 0.18), t + beat / 2 + k * 0.012, 0.06 * vol)
    mm = mel[b % len(mel)]
    if mm and not (0.0 <= t < 0.2): add(pl(mm + (0 if t < 45 else -12), 0.3), t, 0.07 * vol)
    if b % 4 == 2:  # palmada suave
        n = int(0.06 * SR); add(lp(ruido(n), 2) * np.exp(-np.linspace(0, 18, n)), t, 0.05 * vol)
    t += beat; b += 1

def sfx(tipo, t, g=1.0):
    D = sfxm
    if tipo == "whoosh":
        n = int(0.6 * SR); add(lp(ruido(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.5 * g, D)
    elif tipo == "bocina":
        n = int(0.55 * SR); s = (osc(392, 0.55, "square") + osc(494, 0.55, "square")) * env(n, 0.02, 0.08); add(lp(s, 5), t, 0.18 * g, D)
        add(lp(s, 5), t + 0.65, 0.18 * g, D)
    elif tipo == "boing":
        n = int(0.6 * SR); f = 180 + 260 * np.exp(-np.linspace(0, 5, n)) * (1 + 0.35 * np.sin(np.linspace(0, 2 * np.pi * 14, n)))
        add(osc(f, 0.6) * np.exp(-np.linspace(0, 4, n)), t, 0.6 * g, D)
        n = int(0.08 * SR); add(lp(ruido(n), 3) * np.exp(-np.linspace(0, 12, n)), t, 0.4 * g, D)
    elif tipo == "vidrio":
        for k, m in enumerate([96, 100, 103]):
            n = int(0.5 * SR); add(osc(nota(m), 0.5) * np.exp(-np.linspace(0, 7, n)), t + k * 0.02, 0.06 * g, D)
    elif tipo == "caida":
        n = int(1.2 * SR); add(osc(np.linspace(900, 180, n), 1.2) * env(n, 0.01, 0.3), t, 0.12 * g, D)
        add(lp(ruido(n), 25) * np.linspace(0.2, 1, n) * env(n, 0.05, 0.3), t, 0.25 * g, D)
    elif tipo.startswith("respawn"):
        base = {"respawn_alto": 84, "respawn_medio": 77, "respawn_grave": 67}[tipo]
        for k, d in enumerate([0, 4, 7, 12]):
            m = base + d - (0.35 if tipo == "respawn_grave" and k == 3 else 0)
            s = osc(nota(m), 0.25) * np.exp(-np.linspace(0, 6, int(0.25 * SR))); add(s, t + k * (0.06 if tipo == "respawn_alto" else 0.09), 0.17 * g, D)
    elif tipo == "neon":
        n = int(6.6 * SR); s = (osc(120, 6.6) + 0.5 * osc(240, 6.6)) * (0.8 + 0.2 * np.sin(np.linspace(0, 2 * np.pi * 30, n))); add(s * env(n, 0.4, 0.3), t, 0.035 * g, D)
    elif tipo == "desarme":
        for k in range(9):
            n = int(0.05 * SR); add(lp(ruido(n), 2) * np.exp(-np.linspace(0, 10, n)), t + k * 0.03 + rng.uniform(0, 0.02), 0.45 * g, D)
        n = int(0.14 * SR); add(osc(np.linspace(300, 1300, n), 0.14) * env(n, 0.002, 0.07), t + 0.02, 0.4 * g, D)
        n = int(0.35 * SR); add(osc(np.linspace(160, 50, n), 0.35) * np.exp(-np.linspace(0, 7, n)), t, 0.6 * g, D)
    elif tipo == "salto":
        n = int(0.25 * SR); add(osc(np.linspace(300, 700, n), 0.25) * env(n, 0.005, 0.1), t, 0.25 * g, D)
    elif tipo == "motor":
        n = int(5.4 * SR); s = lp(ruido(n), 40) * 0.6 + osc(70, 5.4, "square") * 0.25 * (0.7 + 0.3 * np.sin(np.linspace(0, 2 * np.pi * 22, n)))
        add(lp(s, 8) * env(n, 0.3, 0.4), t, 0.2 * g, D)
    elif tipo == "pasos_rapidos":
        for k in range(int(2.0 / 0.11)):
            n = int(0.04 * SR); add(lp(ruido(n), 3) * np.exp(-np.linspace(0, 16, n)), t + k * 0.11, 0.25 * g, D)
    elif tipo == "scratch":
        n = int(0.45 * SR); f = np.concatenate([np.linspace(300, 1600, n // 2), np.linspace(1600, 200, n - n // 2)])
        add(lp(ruido(n), 4) * 0.6 + osc(f, 0.45, "square") * 0.25, t, 0.4 * g, D)
    elif tipo == "sorbo":
        n = int(0.5 * SR); s = lp(ruido(n), 6) * (0.5 + 0.5 * np.sign(np.sin(np.linspace(0, 2 * np.pi * 9, n)))) * env(n, 0.02, 0.1); add(s, t, 0.25 * g, D)
    elif tipo == "badumtss":
        for k, tt in enumerate([0, 0.16]):
            n = int(0.18 * SR); add(osc(np.linspace(220 - 40 * k, 90, n), 0.18) * np.exp(-np.linspace(0, 8, n)), t + tt, 0.5 * g, D)
        n = int(0.9 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 5, n)), t + 0.36, 0.18 * g, D)
    elif tipo == "fanfarria":
        for k, m in enumerate([72, 76, 79, 84]):
            d = 0.7 if k == 3 else 0.14
            s = (osc(nota(m), d, "square") * 0.5 + osc(nota(m), d)) * env(int(d * SR), 0.01, 0.12); add(lp(s, 4), t + k * 0.13, 0.12 * g, D)
    elif tipo == "ding":
        for k, mm in enumerate([88, 95]):
            s = osc(nota(mm), 0.45) * np.exp(-np.linspace(0, 5, int(0.45 * SR))); add(s, t + k * 0.08, 0.14 * g, D)

EFECTOS = [("whoosh", 0.0), ("whoosh", 3.85, 0.8), ("bocina", 4.1), ("ding", 14.9), ("boing", 16.3), ("vidrio", 16.3), ("caida", 16.6),
           ("respawn_alto", 18.2), ("neon", 20.6), ("ding", 25.0), ("desarme", 27.3), ("respawn_medio", 28.6),
           ("ding", 32.2), ("motor", 32.2), ("salto", 33.9), ("pasos_rapidos", 34.6), ("caida", 36.7, 0.8), ("respawn_grave", 37.8),
           ("scratch", 43.5), ("whoosh", 45.6, 0.6), ("sorbo", 46.2), ("sorbo", 49.85, 0.7), ("badumtss", 53.65), ("fanfarria", 54.0), ("ding", 57.0, 0.8)]
for tipo, tt, *g in EFECTOS:
    sfx(tipo, tt, *(g or [1.0]))

# mezcla: la música baja bajo las voces
mus = mix[:N].copy(); fx = sfxm[:N].copy(); vz = voz[:N]
env_v = np.convolve(np.abs(vz), np.ones(4410) / 4410, mode="same")
duck = 1 - 0.55 * np.clip(env_v / 0.04, 0, 1)
mus = mus / max(1e-6, np.abs(mus).max()) * 0.42 * duck
fx = fx / max(1e-6, np.abs(fx).max()) * 0.6
final = mus + fx + vz * 0.95
fade = np.ones(N); nf = int(FADE * SR); fade[-nf:] = np.linspace(1, 0, nf) ** 1.5
final *= fade
final = final / max(1e-6, np.abs(final).max()) * 0.92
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
