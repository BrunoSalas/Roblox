"""Post-producción del Ep. 1 "El pueblo que rebota" (serie de Max).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16,
genera música y efectos por código, quema subtítulos en inglés y deja
final/short_final.mp4 + final/subtitulos_en.srt.

Uso: python3 post.py <toma.mkv> <frame_inicio> <frame_negro> <x y w h del recorte>
Reutilizable: cambia guion.json, la lista EFECTOS y los números de la toma.
"""
import json, wave, subprocess, os, sys
import numpy as np

A = os.path.dirname(os.path.abspath(__file__))
TOMA = sys.argv[1] if len(sys.argv) > 1 else os.path.join(A, "tomas", "toma1.mkv")
F0 = int(sys.argv[2]) if len(sys.argv) > 2 else 174          # primer cuadro después del verde
FN = int(sys.argv[3]) if len(sys.argv) > 3 else 1851         # primer cuadro negro (fin)
CX, CY, CW, CH = (int(v) for v in sys.argv[4:8]) if len(sys.argv) > 7 else (211, 156, 1497, 842)
FPS = 30
g = json.load(open(os.path.join(A, "guion.json"), encoding="utf-8"))
TOTAL = g["duracion_total"]            # 55.9 s de historia
COLA = 2.6                             # segundos de tarjeta negra "CONTINUARÁ..."
FIN = TOTAL + COLA
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final"), exist_ok=True)
print("historia en la toma:", (FN - F0) / FPS, "s (esperado", TOTAL, ")")

# ---------- subtítulos y textos ----------
def ass_t(x):
    h, m, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h}:{m:02}:{s:05.2f}"
def srt_t(x):
    h, m, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h:02}:{m:02}:{int(s):02},{int(round((s % 1) * 1000)):03}"

POP = r"{\fad(100,80)\t(0,140,\fscx112\fscy112)\t(140,240,\fscx100\fscy100)}"
eventos, srt = [], []
t = 0.0
for l in g["lineas"]:
    a, b = t + 0.1, t + l["duracion"] - 0.05
    ultima = l is g["lineas"][-1]
    estilo = "Pregunta" if ultima else "Sub"
    eventos.append(f"Dialogue: 0,{ass_t(a)},{ass_t(b if not ultima else TOTAL)},{estilo},,0,0,0,,{POP}{l['texto_en']}")
    srt.append((a, b, l["texto_en"]))
    tp = l.get("texto_pantalla")
    if tp and not ultima:
        eventos.append(f"Dialogue: 1,{ass_t(t)},{ass_t(t + l['duracion'])},Titulo,,0,0,0,,{POP}{tp['en']}")
    t += l["duracion"]
# tarjeta final: el "CONTINUARÁ..." viene de Roblox; debajo va el inglés
eventos.append(f"Dialogue: 1,{ass_t(TOTAL + 0.3)},{ass_t(FIN)},Cola,,0,0,0,,{{\\fad(250,0)\\pos(540,1130)}}TO BE CONTINUED...")
srt.append((TOTAL + 0.3, FIN, "TO BE CONTINUED..."))

ass = f"""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,70,&H00FFFFFF,&H00FFFFFF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,7,3,2,90,90,600,1
Style: Titulo,Archivo Black,82,&H000AD6FF,&H000AD6FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,9,4,8,70,70,260,1
Style: Pregunta,Archivo Black,84,&H00F0C94C,&H00F0C94C,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,9,4,5,80,80,0,1
Style: Cola,Archivo Black,52,&H00C8C8C8,&H00C8C8C8,&H00000000,&H00000000,0,0,0,0,100,100,2,0,1,0,0,5,80,80,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(eventos) + "\n"
open(os.path.join(A, "final", "textos.ass"), "w", encoding="utf-8").write(ass)
with open(os.path.join(A, "final", "subtitulos_en.srt"), "w", encoding="utf-8") as f:
    for i, (a, b, x) in enumerate(srt, 1):
        f.write(f"{i}\n{srt_t(a)} --> {srt_t(b)}\n{x}\n\n")

# ---------- música y efectos (todo generado por código, libre de derechos) ----------
SR = 44100
rng = np.random.default_rng(7)
N = int(FIN * SR)
mix = np.zeros(N + SR * 2)
def add(sig, t, gain=1.0):
    i = int(t * SR); j = min(len(mix), i + len(sig))
    if j > i: mix[i:j] += sig[: j - i] * gain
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

# música alegre en Do mayor; se vuelve tensa (menor) entre 25.7 y 42.6 y épica al final
bpm = 116; beat = 60 / bpm
alegre = [(48, [60, 64, 67]), (45, [57, 60, 64]), (41, [57, 60, 65]), (43, [55, 59, 62])]   # C Am F G
tenso = [(45, [57, 60, 64]), (41, [56, 60, 65]), (40, [55, 59, 64]), (40, [56, 59, 64])]   # Am Fm-ish E
melA = [72, 76, 79, 76, 77, 74, 72, None, 74, 77, 81, 79, 76, None, 74, 72]
melT = [69, None, 72, 71, 69, None, 68, None]
t = 0.0; b = 0
while t < TOTAL:
    tension = 25.7 <= t < 42.6
    epico = t >= 46.9
    prog = tenso if tension else alegre
    root, ch = prog[(b // 4) % 4]
    vol = 0.6 if t < 1.0 else (1.3 if epico else 1.0)
    if t >= 51.5: vol *= 0.75
    for k, mm in enumerate([root, root + 12]):
        s = osc(nota(mm), beat * 0.45, "tri") * env(int(beat * 0.45 * SR), 0.003, 0.08); add(s, t + k * beat / 2, 0.2 * vol)
    for k, mm in enumerate(ch):
        s = lp(osc(nota(mm), beat * 0.3, "square"), 10) * np.exp(-np.linspace(0, 6, int(beat * 0.3 * SR))); add(s, t + k * beat / 4 + beat / 4, 0.05 * vol)
    mel = melT if tension else melA
    for k in range(2):
        mm = mel[(b * 2 + k) % len(mel)]
        if mm:
            s = osc(nota(mm + (12 if epico else 0)), beat * 0.42, "tri") * np.exp(-np.linspace(0, 4, int(beat * 0.42 * SR))); add(s, t + k * beat / 2, 0.075 * vol)
    hh = rng.standard_normal(int(0.03 * SR)); hh = (hh - lp(hh, 3)) * np.exp(-np.linspace(0, 8, len(hh))); add(hh, t + beat / 2, 0.045 * vol)
    if (epico or tension) and b % 2 == 0:
        kk = osc(np.linspace(120, 45, int(0.18 * SR)), 0.18) * np.exp(-np.linspace(0, 6, int(0.18 * SR))); add(kk, t, 0.3)
    t += beat; b += 1

def sfx(tipo, t, dur=None):
    if tipo == "whoosh":
        n = int(0.9 * SR); add(lp(rng.standard_normal(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.55)
    elif tipo == "boing":
        n = int(0.6 * SR); f = np.linspace(240, 820, n) * (1 + 0.2 * np.sin(np.linspace(0, 2 * np.pi * 14, n)))
        add(osc(f, 0.6) * env(n, 0.003, 0.25), t, 0.38)
    elif tipo == "boingito":
        n = int(0.3 * SR); f = np.linspace(400, 900, n) * (1 + 0.15 * np.sin(np.linspace(0, 2 * np.pi * 9, n)))
        add(osc(f, 0.3) * env(n, 0.003, 0.12), t, 0.2)
    elif tipo == "pop":
        n = int(0.14 * SR); add(osc(np.linspace(300, 1300, n), 0.14) * env(n, 0.002, 0.07), t, 0.55)
        for k in range(7):
            m = int(0.06 * SR); add(lp(rng.standard_normal(m), 4) * np.exp(-np.linspace(0, 8, m)), t + 0.05 + k * 0.06, 0.2)
    elif tipo == "reaparecer":
        for k, mm in enumerate([72, 76, 79, 84]):
            s = osc(nota(mm), 0.22) * np.exp(-np.linspace(0, 6, int(0.22 * SR))); add(s, t + k * 0.06, 0.18)
    elif tipo == "ding":
        for k, mm in enumerate([88, 95]):
            s = osc(nota(mm), 0.5) * np.exp(-np.linspace(0, 5, int(0.5 * SR))); add(s, t + k * 0.09, 0.2)
    elif tipo == "clank":
        n = int(0.35 * SR); s = sum(osc(fq, 0.35) for fq in (523, 1187, 1873)) * np.exp(-np.linspace(0, 9, n)); add(s, t, 0.16)
        add(lp(rng.standard_normal(n), 3) * np.exp(-np.linspace(0, 25, n)), t, 0.3)
    elif tipo == "brillo":
        for k, mm in enumerate([84, 88, 91, 96, 100]):
            s = osc(nota(mm), 0.3) * np.exp(-np.linspace(0, 6, int(0.3 * SR))); add(s, t + k * 0.05, 0.1)
    elif tipo == "motor":
        n = int(dur * SR); base = 55 + 8 * np.sin(np.linspace(0, 2 * np.pi * 3, n))
        s = lp(osc(base, dur, "square"), 20) * np.sin(np.linspace(0, np.pi, n)) ** 0.5
        add(s, t, 0.35)
    elif tipo == "aplausos":
        n = int(dur * SR); s = np.zeros(n)
        for _ in range(int(dur * 60)):
            i = rng.integers(0, n - 2000); m = int(0.02 * SR)
            s[i:i + m] += rng.standard_normal(m) * np.exp(-np.linspace(0, 10, m))
        s *= np.sin(np.linspace(0, np.pi, n)) ** 0.4
        add(s - lp(s, 4), t, 0.18)
    elif tipo == "tension":
        for k in range(4):
            s = osc(nota(52), 0.08) * env(int(0.08 * SR), 0.002, 0.04); add(s, t + k * 0.45, 0.22)
    elif tipo == "fanfarria":
        for k, mm in enumerate([67, 72, 76, 79]):
            d = 0.16 if k < 3 else 0.6
            s = lp(osc(nota(mm), d, "square"), 5) * env(int(d * SR), 0.005, 0.1); add(s, t + k * 0.13, 0.16)
    elif tipo == "cierre":   # acorde suspendido para la tarjeta "CONTINUARÁ..."
        d = COLA; n = int(d * SR)
        s = sum(osc(nota(mm), d, "tri") for mm in (57, 62, 64, 69)) * env(n, 0.02, 1.2)
        add(s, t, 0.12)
        add(osc(np.linspace(90, 40, int(0.4 * SR)), 0.4) * np.exp(-np.linspace(0, 5, int(0.4 * SR))), t, 0.5)

# tiempos atados a los eventos reales del Director (segundos desde T0)
EFECTOS = [("whoosh", 0.0), ("boing", 1.0), ("boingito", 2.2), ("boing", 4.25), ("boing", 7.2),
           ("boingito", 9.35), ("boingito", 9.85), ("boing", 11.0), ("boing", 12.4),
           ("boingito", 19.95), ("boingito", 20.35), ("tension", 21.1), ("boingito", 23.25),
           ("motor", 25.7, 2.6), ("aplausos", 28.6, 2.4), ("tension", 30.8), ("boing", 33.0),
           ("pop", 34.05), ("reaparecer", 35.75), ("ding", 39.4), ("clank", 41.6), ("brillo", 42.6),
           ("clank", 45.1), ("clank", 45.6), ("clank", 46.1), ("boing", 46.9), ("boing", 47.9),
           ("boing", 48.3), ("aplausos", 48.0, 2.2), ("fanfarria", 49.2), ("motor", 51.5, 4.4),
           ("tension", 54.3), ("cierre", TOTAL)]
for tipo, tt, *d in EFECTOS:
    sfx(tipo, tt, *(d or [None]))

mix = mix[:N]
f = int(0.4 * SR); mix[-f:] *= np.linspace(1, 0, f)
mix = mix / max(1e-6, np.abs(mix).max()) * 0.89
with wave.open(os.path.join(A, "audio", "mezcla.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype(np.int16).tobytes())

# ---------- video final ----------
tmp = os.path.join(A, "final", "short_final.tmp.mp4")
vf = (f"select=between(n\\,{F0}\\,{FN + int(COLA * FPS) + 2}),setpts=N/{FPS}/TB,"
      f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,setsar=1,fps={FPS},"
      f"ass={os.path.join(A, 'final', 'textos.ass')}")
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", TOMA, "-i", os.path.join(A, "audio", "mezcla.wav"),
                "-t", f"{FIN:.3f}", "-map", "0:v", "-map", "1:a", "-vf", vf,
                "-c:v", "libx264", "-crf", "18", "-preset", "veryfast", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", tmp], check=True)
os.replace(tmp, os.path.join(A, "final", "short_final.mp4"))
print("Listo: final/short_final.mp4")
