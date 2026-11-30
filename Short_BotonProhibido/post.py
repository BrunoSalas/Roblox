"""Post-produccion del short "The Button You Should Never Press" (serie de Max).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16,
pone musica y efectos generados por codigo, quema los dialogos en ingles y termina con corte a negro.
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
HIST = 29.2          # historia
NEGRO = 0.8          # corte a negro al final
TOTAL = HIST + NEGRO
SR = 44100
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final"), exist_ok=True)
print("historia en la toma:", (FN - F0) / FPS, "s (esperado", HIST, ")")

# ---------- textos ----------
def ass_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h}:{mm:02}:{s:05.2f}"
def srt_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h:02}:{mm:02}:{int(s):02},{int(round((s % 1) * 1000)):03}"
POP = r"{\fad(80,60)\t(0,120,\fscx112\fscy112)\t(120,220,\fscx100\fscy100)}"
TEXTOS = [  # (inicio, fin, estilo, texto ass, texto srt)
    (0.55, 2.55, "Sub", "Nobody has ever survived\\Npressing that button.", "Nobody has ever survived pressing that button."),
    (2.60, 3.95, "Sub", "Then why is it even here?", "Then why is it even here?"),
    (4.80, 5.65, "Grito", "BRO, DON'T!", "BRO, DON'T!"),
    (7.00, 8.75, "Max", "What could possibly\\Ngo wrong?", "What could possibly go wrong?"),
    (9.40, 10.0, "Click", "*CLICK*", "*CLICK*"),
    (13.0, 14.2, "Max", "See? Nothing happened.", "See? Nothing happened."),
    (19.0, 20.8, "Grito", "WAIT... WHY ARE\\NWE FLOATING?!", "WAIT... WHY ARE WE FLOATING?!"),
    (24.0, 25.8, "Max", "Oh... so that's\\Nwhat it does.", "Oh... so that's what it does."),
    (27.2, 28.4, "Max", "Wait... RESET?", "Wait... RESET?"),
    (28.8, 29.2, "Click", "*CLICK*", "*CLICK*"),
]
ev, srt = [], []
for a, b, st, txt, en in TEXTOS:
    ev.append(f"Dialogue: 0,{ass_t(a)},{ass_t(b)},{st},,0,0,0,,{POP}{txt}")
    srt.append((a, b, en))
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,66,&H00FFFFFF,&H00FFFFFF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,7,3,2,80,80,560,1
Style: Max,Archivo Black,70,&H0040E0FF,&H0040E0FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,7,3,2,80,80,560,1
Style: Grito,Archivo Black,84,&H00FFFFFF,&H00FFFFFF,&H001010C8,&H64000000,0,0,0,0,100,100,0,0,1,9,3,2,70,70,560,1
Style: Click,Archivo Black,120,&H0000E8FF,&H0000E8FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,-8,1,10,4,5,70,70,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(ev) + "\n"
open(os.path.join(A, "final", "textos.ass"), "w", encoding="utf-8").write(ass)
with open(os.path.join(A, "final", "subtitulos_en.srt"), "w", encoding="utf-8") as f:
    for i, (a, b, x) in enumerate(srt, 1):
        f.write(f"{i}\n{srt_t(a)} --> {srt_t(b)}\n{x}\n\n")

# ---------- musica y efectos (generados por codigo, libres de derechos) ----------
rng = np.random.default_rng(9)
N = int(TOTAL * SR)
mus = np.zeros(N + SR * 3)
fx = np.zeros(N + SR * 3)
def add(sig, t, gain=1.0, dst=None):
    d = mus if dst is None else dst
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
def eco(x, d=0.18, g=0.35, k=3):
    y = x.copy()
    for i in range(1, k + 1):
        s = int(d * i * SR); y[s:] += x[:-s] * g ** i
    return y

# 1) suspenso (0 - 9.4): pulso grave tipo latido + tic-tac que acelera + pad que sube
t = 0.0
while t < 9.35:
    n = int(0.22 * SR); add(osc(np.linspace(70, 45, n), 0.22) * np.exp(-np.linspace(0, 8, n)), t, 0.55)
    add(osc(np.linspace(70, 45, n), 0.22) * np.exp(-np.linspace(0, 8, n)), t + 0.18, 0.35)
    t += 0.75 if t < 6 else 0.5
t = 0.0
while t < 9.35:
    n = int(0.03 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 18, n)), t, 0.05)
    t += 0.375 if t < 6 else 0.25
n = int(9.3 * SR); tt = np.arange(n) / SR
pad = sum(osc(nota(m) * (1 + 0.012 * tt / 9.3), 9.3, "tri") for m in (45, 52, 57))  # La menor que se tensa
add(lp(pad, 30) * np.linspace(0.1, 1, n) ** 1.6 * env(n, 0.5, 0.05), 0.0, 0.05)
# 2) 9.45 - 15.5: silencio total
# 3) 15.5 - 26.4: musica flotante (arpegio de caja musical con eco)
arp = [72, 76, 79, 84, 79, 76, 74, 77, 81, 86, 81, 77]
t = 15.6; k = 0
while t < 26.3:
    m = arp[k % len(arp)]
    s = osc(nota(m), 0.5) * np.exp(-np.linspace(0, 6, int(0.5 * SR)))
    add(eco(np.concatenate([s, np.zeros(SR)])), t, 0.09 if t < 23 else 0.06)
    if k % 4 == 0:
        b = osc(nota(m - 24), 1.2, "sine") * env(int(1.2 * SR), 0.2, 0.5); add(b, t, 0.10)
    t += 0.24; k += 1
n = int(10.8 * SR)
add(lp(sum(osc(nota(m), 10.8, "sine") for m in (60, 64, 67)), 20) * env(n, 1.5, 1.0), 15.6, 0.035)
# 4) 27.2 - 28.8: tension final (nota grave que sube)
n = int(1.6 * SR); add(osc(np.linspace(55, 110, n), 1.6, "square") * np.linspace(0.2, 1, n) * env(n, 0.05, 0.02), 27.2, 0.06)

def sfx(tipo, t, g=1.0):
    D = fx
    if tipo == "whoosh":
        n = int(0.5 * SR); add(lp(ruido(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.45 * g, D)
    elif tipo == "pasos":
        for k in range(int(g)):
            n = int(0.05 * SR); add(lp(ruido(n), 3) * np.exp(-np.linspace(0, 16, n)), t + k * 0.32, 0.25, D)
    elif tipo == "click":
        n = int(0.05 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 25, n)) + osc(1800, 0.05) * np.exp(-np.linspace(0, 30, n)) * 0.5, t, 0.9 * g, D)
        n = int(0.12 * SR); add(osc(np.linspace(160, 60, n), 0.12) * np.exp(-np.linspace(0, 12, n)), t, 0.6 * g, D)
    elif tipo == "golpe":
        n = int(0.35 * SR); add(osc(np.linspace(180, 50, n), 0.35) * np.exp(-np.linspace(0, 7, n)), t, 0.7 * g, D)
    elif tipo == "jadeo":
        n = int(0.5 * SR); add(lp(ruido(n), 8) * np.sin(np.linspace(0, np.pi, n)) * np.linspace(1, 0.3, n), t, 0.25 * g, D)
    elif tipo == "antigravedad":
        n = int(1.6 * SR); add(osc(np.linspace(120, 900, n), 1.6) * env(n, 0.05, 0.4) * 0.6 + lp(ruido(n), 25) * np.linspace(0, 1, n) * 0.3, t, 0.45 * g, D)
    elif tipo == "pop":
        n = int(0.12 * SR); add(osc(np.linspace(400, 1300, n), 0.12) * env(n, 0.002, 0.06), t, 0.4 * g, D)
    elif tipo == "sting":
        n = int(0.9 * SR)
        add(sum(osc(nota(m), 0.9, "square") for m in (48, 51, 54)) * np.exp(-np.linspace(0, 4, n)) * 0.35, t, 0.5 * g, D)

EFECTOS = [("whoosh", 0.75, 0.6), ("pasos", 0.9, 12), ("golpe", 4.8, 0.8), ("whoosh", 6.25, 0.5), ("click", 9.4),
           ("jadeo", 9.5), ("antigravedad", 15.55), ("whoosh", 18.0, 0.8), ("jadeo", 19.0, 0.8), ("whoosh", 21.6, 0.5),
           ("pasos", 14.6, 10), ("pop", 26.4), ("sting", 27.2), ("click", 28.8, 1.2)]
for tipo, tt, *g in EFECTOS:
    sfx(tipo, tt, *(g or [1.0]))

m = mus[:N].copy(); e = fx[:N].copy()
m = m / max(1e-6, np.abs(m).max()) * 0.45
e = e / max(1e-6, np.abs(e).max()) * 0.8
final = m + e
corte = int(HIST * SR) + int(0.05 * SR)  # silencio al cortar a negro (deja respirar el click)
final[corte:] *= np.linspace(1, 0, len(final) - corte) ** 6
final = final / max(1e-6, np.abs(final).max()) * 0.9
with wave.open(os.path.join(A, "audio", "mezcla.wav"), "wb") as q:
    q.setnchannels(1); q.setsampwidth(2); q.setframerate(SR); q.writeframes((final * 32767).astype(np.int16).tobytes())

# ---------- video final ----------
F1 = FN + int(NEGRO * FPS)
tmp = os.path.join(A, "final", "short_final.tmp.mp4")
vf = (f"select=between(n\\,{F0}\\,{F1 - 1}),setpts=N/{FPS}/TB,"
      f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,setsar=1,fps={FPS},"
      f"drawbox=x=0:y=0:w=iw:h=ih:color=black:t=fill:enable='gte(t\\,{HIST})',"
      f"ass={os.path.join(A, 'final', 'textos.ass')}")
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", TOMA, "-i", os.path.join(A, "audio", "mezcla.wav"),
                "-t", f"{TOTAL:.3f}", "-map", "0:v", "-map", "1:a", "-vf", vf,
                "-c:v", "libx264", "-crf", "21", "-maxrate", "3200k", "-bufsize", "6400k", "-preset", "veryfast", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", tmp], check=True)
os.replace(tmp, os.path.join(A, "final", "short_final.mp4"))
print("Listo: final/short_final.mp4")
