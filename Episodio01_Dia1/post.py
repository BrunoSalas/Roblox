"""Post-producción del Ep. 1: corta la grabación, genera música/efectos,
textos en pantalla y subtítulos en inglés (ASS + SRT) y arma final/short_final.mp4."""
import json, wave, subprocess, os
import numpy as np

A = os.path.dirname(os.path.abspath(__file__))
g = json.load(open(os.path.join(A, "guion.json"), encoding="utf-8"))
INICIO = 7.000          # segundo de la grabación donde empieza T0 (fin del cuadro verde)
TOTAL = g["duracion_total"]
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final"), exist_ok=True)

# ---------- tiempos de cada toma ----------
t = 0.0
for tm in g["tomas"]:
    tm["ini"] = t
    t += tm["duracion"]
assert abs(t - TOTAL) < 1e-6

# ---------- subtítulos y textos ----------
def ass_t(x):
    h, m, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h}:{m:02}:{s:05.2f}"
def srt_t(x):
    h, m, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h:02}:{m:02}:{int(s):02},{int(round((s % 1) * 1000)):03}"

eventos, srt = [], []
POP = r"{\fad(100,80)\t(0,140,\fscx112\fscy112)\t(140,240,\fscx100\fscy100)}"
for tm in g["tomas"]:
    d = tm["dialogo"]
    if d.get("texto_en"):
        a, b = tm["ini"] + 0.15, tm["ini"] + tm["duracion"] - 0.1
        eventos.append(f"Dialogue: 0,{ass_t(a)},{ass_t(b)},Sub,,0,0,0,,{POP}{d['texto_en']}")
        srt.append((a, b, d["texto_en"]))
    for tx in tm.get("texto_pantalla", []):
        a, b = tm["ini"] + tx["desde"], tm["ini"] + tx["hasta"]
        estilo = "Pregunta" if tm["id"] == 12 else "Titulo"
        eventos.append(f"Dialogue: 1,{ass_t(a)},{ass_t(b)},{estilo},,0,0,0,,{POP}{tx['en']}")

ass = f"""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,84,&H00FFFFFF,&H00FFFFFF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,8,3,2,90,90,620,1
Style: Titulo,Archivo Black,92,&H000AD6FF,&H000AD6FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,10,4,8,80,80,300,1
Style: Pregunta,Archivo Black,96,&H00F0C94C,&H00F0C94C,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,10,4,5,80,80,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(eventos) + "\n"
open(os.path.join(A, "final", "textos.ass"), "w", encoding="utf-8").write(ass)
with open(os.path.join(A, "final", "subtitulos_en.srt"), "w", encoding="utf-8") as f:
    for i, (a, b, x) in enumerate(srt, 1):
        f.write(f"{i}\n{srt_t(a)} --> {srt_t(b)}\n{x}\n\n")

# ---------- música y efectos (todo generado por código) ----------
SR = 44100
rng = np.random.default_rng(1)
N = int(TOTAL * SR)
mix = np.zeros(N + SR)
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

bpm = 112; beat = 60 / bpm
prog = [(45, [57, 60, 64]), (41, [57, 60, 65]), (48, [55, 60, 64]), (43, [55, 59, 62])]   # Am F C G
melo = [69, 72, 76, 74, 72, None, 69, 71, 72, 76, 79, 77, 76, None, 74, 72]
t = 0.0; b = 0
while t < TOTAL:
    epico = t >= 44.5
    root, ch = prog[(b // 4) % 4]
    vol = 1.35 if epico else (0.55 if t < 3 else 1.0)
    for k, mm in enumerate([root, root + 12]):
        s = osc(nota(mm), beat * 0.45, "tri") * env(int(beat * 0.45 * SR), 0.003, 0.08); add(s, t + k * beat / 2, 0.2 * vol)
    for k, mm in enumerate(ch):
        s = lp(osc(nota(mm), beat * 0.3, "square"), 10) * np.exp(-np.linspace(0, 6, int(beat * 0.3 * SR))); add(s, t + k * beat / 4 + beat / 4, 0.05 * vol)
    for k in range(2):
        mm = melo[(b * 2 + k) % len(melo)]
        if mm:
            s = osc(nota(mm + (12 if epico else 0)), beat * 0.42, "tri") * np.exp(-np.linspace(0, 4, int(beat * 0.42 * SR))); add(s, t + k * beat / 2, 0.08 * vol)
    if t >= 3:
        hh = rng.standard_normal(int(0.03 * SR)); hh = (hh - lp(hh, 3)) * np.exp(-np.linspace(0, 8, len(hh))); add(hh, t + beat / 2, 0.05 * vol)
    if epico and b % 2 == 0:
        kk = osc(np.linspace(120, 45, int(0.18 * SR)), 0.18) * np.exp(-np.linspace(0, 6, int(0.18 * SR))); add(kk, t, 0.35)
    t += beat; b += 1

def sfx(tipo, t, dur=None):
    if tipo == "whoosh":
        n = int(0.9 * SR); add(lp(rng.standard_normal(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.55)
    elif tipo == "golpe":
        n = int(0.25 * SR); add(osc(np.linspace(140, 50, n), 0.25) * np.exp(-np.linspace(0, 9, n)), t, 0.8)
        add(lp(rng.standard_normal(n), 8) * np.exp(-np.linspace(0, 14, n)), t, 0.4)
    elif tipo == "boing":
        n = int(0.7 * SR); f = np.linspace(260, 900, n) * (1 + 0.2 * np.sin(np.linspace(0, 2 * np.pi * 14, n)))
        add(osc(f, 0.7) * env(n, 0.003, 0.25), t, 0.45)
    elif tipo == "pop":
        n = int(0.14 * SR); add(osc(np.linspace(300, 1300, n), 0.14) * env(n, 0.002, 0.07), t, 0.55)
        for k in range(6):
            m = int(0.06 * SR); add(lp(rng.standard_normal(m), 4) * np.exp(-np.linspace(0, 8, m)), t + 0.05 + k * 0.05, 0.18)
    elif tipo == "reaparecer":
        for k, mm in enumerate([72, 76, 79, 84]):
            s = osc(nota(mm), 0.22) * np.exp(-np.linspace(0, 6, int(0.22 * SR))); add(s, t + k * 0.06, 0.18)
    elif tipo == "salto":
        n = int(0.18 * SR); add(lp(osc(np.linspace(250, 720, n), 0.18, "square"), 6) * env(n, 0.002, 0.08), t, 0.22)
    elif tipo == "caida":
        n = int(dur * SR); f = np.linspace(1500, 300, n)
        add(osc(f, dur) * env(n, 0.05, 0.3) * (1 + 0.15 * np.sin(np.linspace(0, 2 * np.pi * 6 * dur, n))), t, 0.18)
    elif tipo == "ding":
        for k, mm in enumerate([88, 95]):
            s = osc(nota(mm), 0.5) * np.exp(-np.linspace(0, 5, int(0.5 * SR))); add(s, t + k * 0.09, 0.2)
    elif tipo == "fanfarria":
        for k, mm in enumerate([67, 72, 76, 79]):
            d = 0.16 if k < 3 else 0.6
            s = lp(osc(nota(mm), d, "square"), 5) * env(int(d * SR), 0.005, 0.1); add(s, t + k * 0.13, 0.16)
    elif tipo == "tension":
        for k in range(4):
            s = osc(nota(52), 0.08) * env(int(0.08 * SR), 0.002, 0.04); add(s, t + k * 0.5, 0.25)

for tipo, tt, *d in [("whoosh", 0.0), ("golpe", 2.0), ("boing", 8.8), ("tension", 17.0), ("pop", 19.3),
                     ("reaparecer", 20.5), ("pop", 24.4), ("salto", 25.9), ("salto", 26.9), ("salto", 27.9),
                     ("caida", 29.0, 3.4), ("ding", 34.4), ("salto", 38.0), ("fanfarria", 39.6),
                     ("caida", 40.3, 1.6), ("reaparecer", 42.0), ("reaparecer", 47.6)]:
    sfx(tipo, tt, *(d or [None]))

mix = mix[:N]
f = int(0.25 * SR); mix[-f:] *= np.linspace(1, 0, f)
mix = mix / max(1e-6, np.abs(mix).max()) * 0.89
with wave.open(os.path.join(A, "audio", "mezcla.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype(np.int16).tobytes())

# ---------- video final ----------
tmp = os.path.join(A, "final", "short_final.tmp.mp4")
vf = ("crop=1044:1856:18:30,scale=1080:1920:flags=lanczos,setsar=1,fps=30,"
      f"ass={os.path.join(A, 'final', 'textos.ass')}")
subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{INICIO:.3f}", "-i", os.path.join(A, "crudo", "raw.mkv"),
                "-i", os.path.join(A, "audio", "mezcla.wav"), "-t", str(TOTAL),
                "-map", "0:v", "-map", "1:a", "-vf", vf,
                "-c:v", "libx264", "-crf", "18", "-preset", "veryfast", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", tmp], check=True)
os.replace(tmp, os.path.join(A, "final", "short_final.mp4"))
print("Listo: final/short_final.mp4")
