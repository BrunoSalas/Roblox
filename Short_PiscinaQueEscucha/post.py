"""Post-producción del short "La piscina que escucha" (serie de Max).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16,
pone la voz de Max (Piper TTS, clips por línea en audio/voces/vNN.wav), música y efectos
generados por código, quema subtítulos en inglés y termina con fade out a negro.

Uso: python3 post.py <toma.mkv> <F0> <FN> <x y w h del recorte>
"""
import wave, subprocess, os, sys
import numpy as np

A = os.path.dirname(os.path.abspath(__file__))
TOMA = sys.argv[1]
F0, FN = int(sys.argv[2]), int(sys.argv[3])
CX, CY, CW, CH = (int(v) for v in sys.argv[4:8])
FPS = 30
TOTAL = 56.0
FIN = TOTAL
FADE = 1.8
SR = 44100
VOZ_GAIN = 0.0  # 0 = sin voces (solo subtítulos); 0.9 = con la voz de Max
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final"), exist_ok=True)
print("historia en la toma:", (FN - F0) / FPS, "s (esperado", TOTAL, ")")

def leer(p):
    w = wave.open(p); assert w.getframerate() == SR, p
    return np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768

# ---------- voz de Max (Piper) ----------
# (clip, inicio en el video, subtítulo en inglés)
VOZ = [
    (1, 0.75, "No splashing? Easy!"),
    (2, 3.1, "Turns out this pool has a weird rule..."),
    (3, 11.0, "Step... step... step..."),
    (4, 22.9, "No... not now..."),
    (5, 24.9, "Ah... aah..."),
    (6, 27.3, "ACHOO!"),
    (7, 34.1, "Uh... hello?"),
    (8, 39.9, "It was a duck!"),
    (9, 47.0, "Respawn and try again!"),
    (10, 52.4, "Would YOU have sneezed?"),
]
voz = np.zeros(int((FIN + 2) * SR))
tiempos = []
for ci, t0, en in VOZ:
    c = leer(os.path.join(A, "audio", "voces", f"v{ci:02}.wav"))
    c = c / max(1e-6, np.abs(c).max()) * 0.95
    if ci == 6: c = c * 1.0
    i = int(t0 * SR); j = min(len(voz), i + len(c)); voz[i:j] += c[: j - i]
    tiempos.append((t0, t0 + len(c) / SR, en))

# ---------- subtítulos y textos ----------
def ass_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h}:{mm:02}:{s:05.2f}"
def srt_t(x):
    h, mm, s = int(x // 3600), int(x % 3600 // 60), x % 60
    return f"{h:02}:{mm:02}:{int(s):02},{int(round((s % 1) * 1000)):03}"
POP = r"{\fad(100,80)\t(0,140,\fscx112\fscy112)\t(140,240,\fscx100\fscy100)}"
ev, srt = [], []
for k, (a, b, en) in enumerate(tiempos):
    ultima = k == len(tiempos) - 1
    b2 = max(b + 0.35, a + 1.2)
    if k + 1 < len(tiempos): b2 = min(b2, tiempos[k + 1][0] - 0.05)
    if ultima: b2 = TOTAL - 0.4
    ev.append(f"Dialogue: 0,{ass_t(a)},{ass_t(b2)},{'Pregunta' if ultima else 'Sub'},,0,0,0,,{POP}{en}")
    srt.append((a, b2, en))
for a, b, txt in [(7.0, 10.0, "RULE: THE WATER IS LISTENING"), (28.2, 29.6, "SPLASH!"), (41.0, 42.3, "SQUEAK!")]:
    ev.append(f"Dialogue: 1,{ass_t(a)},{ass_t(b)},Titulo,,0,0,0,,{POP}{txt}")
    srt.append((a, b, txt))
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
Style: Titulo,Archivo Black,82,&H000AD6FF,&H000AD6FF,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,9,4,8,70,70,260,1
Style: Pregunta,Archivo Black,78,&H00F0C94C,&H00F0C94C,&H001E1A1A,&H64000000,0,0,0,0,100,100,0,0,1,9,4,5,80,80,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(ev) + "\n"
open(os.path.join(A, "final", "textos.ass"), "w", encoding="utf-8").write(ass)
with open(os.path.join(A, "final", "subtitulos_en.srt"), "w", encoding="utf-8") as f:
    for i, (a, b, x) in enumerate(srt, 1):
        f.write(f"{i}\n{srt_t(a)} --> {srt_t(b)}\n{x}\n\n")

# ---------- música y efectos (generados por código, libres de derechos) ----------
rng = np.random.default_rng(3)
N = int(FIN * SR)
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

# música: pizzicato "de puntillas" en Re menor, sube a Fa mayor al final
bpm = 112; beat = 60 / bpm
prog_m = [(38, [62, 65, 69]), (34, [62, 65, 70]), (36, [60, 64, 67]), (33, [61, 64, 69])]   # Dm Bb C A
prog_M = [(41, [65, 69, 72]), (38, [62, 65, 69]), (46, [65, 70, 74]), (48, [64, 67, 72])]   # F Dm Bb C
mel = [74, None, 77, 76, 74, None, 72, 74, 69, None, 70, 69, 67, None, 69, None]
t = 0.0; b = 0
while t < TOTAL:
    final = t >= 45.6
    if 27.2 <= t < 28.4 or 38.0 <= t < 39.3:  # silencio dramático (estornudo / el patito sale)
        t += beat; b += 1; continue
    tension = 20.0 <= t < 27.2
    ojos = 30.0 <= t < 38.0
    prog = prog_M if final else prog_m
    root, ch = prog[(b // 4) % 4]
    vol = 0.9 if final else (0.45 if (tension or ojos) else 0.7)
    s = osc(nota(root), beat * 0.3, "tri") * np.exp(-np.linspace(0, 7, int(beat * 0.3 * SR))); add(s, t, 0.2 * vol)
    if not ojos:
        for k, mm in enumerate(ch):
            s = osc(nota(mm), 0.12) * np.exp(-np.linspace(0, 9, int(0.12 * SR))); add(s, t + beat / 2 + k * 0.04, 0.05 * vol)
    if not tension and not ojos:
        mm = mel[b % len(mel)]
        if mm:
            s = osc(nota(mm + (12 if final else 0)), beat * 0.35, "tri") * np.exp(-np.linspace(0, 6, int(beat * 0.35 * SR))); add(s, t, 0.07 * vol)
    if ojos and b % 2 == 0:  # "dun... dun..." grave
        s = osc(nota(root - 12), beat * 0.9) * np.exp(-np.linspace(0, 3, int(beat * 0.9 * SR))); add(s, t, 0.22)
    t += beat; b += 1
# redoble suave de tensión antes del estornudo
n = int(2.9 * SR); add(lp(ruido(n), 3) * np.linspace(0, 1, n) ** 2 * 0.06 + osc(np.linspace(220, 660, n), 2.9) * np.linspace(0, 1, n) ** 2 * 0.05, 24.4)

def sfx(tipo, t, g=1.0):
    D = sfxm
    if tipo == "whoosh":
        n = int(0.8 * SR); add(lp(ruido(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.5 * g, D)
    elif tipo == "aterriza":
        n = int(0.3 * SR); add(osc(np.linspace(120, 50, n), 0.3) * np.exp(-np.linspace(0, 8, n)) + 0.3 * lp(ruido(n), 8) * np.exp(-np.linspace(0, 12, n)), t, 0.8 * g, D)
    elif tipo == "burbujas":
        for k in range(10):
            m = int(0.07 * SR); fq = rng.uniform(500, 1300); add(osc(np.linspace(fq, fq * 1.8, m), 0.07) * env(m, 0.003, 0.03), t + k * 0.12, 0.14 * g, D)
    elif tipo == "tap":
        n = int(0.08 * SR); add(lp(ruido(n), 2) * np.exp(-np.linspace(0, 20, n)), t, 0.35 * g, D)
    elif tipo == "onda":
        n = int(0.9 * SR); add(osc(np.linspace(900, 500, n), 0.9) * np.exp(-np.linspace(0, 4, n)) * (1 + 0.5 * np.sin(np.linspace(0, 60, n))), t, 0.1 * g, D)
    elif tipo == "regla":
        for k, mm in enumerate([81, 86, 93]):
            s = osc(nota(mm), 0.45) * np.exp(-np.linspace(0, 5, int(0.45 * SR))); add(s, t + k * 0.08, 0.13 * g, D)
    elif tipo == "cri":
        n = int(0.12 * SR); add(lp(osc(np.linspace(1400, 1700, n), 0.12, "square"), 3) * env(n, 0.003, 0.05), t, 0.07 * g, D)
    elif tipo == "crujido":
        for k in range(6):
            n = int(0.05 * SR); add(lp(ruido(n), 2) * np.exp(-np.linspace(0, 10, n)), t + k * 0.07 + rng.uniform(0, 0.03), 0.4 * g, D)
        n = int(0.6 * SR); add(osc(np.linspace(180, 140, n), 0.6, "square") * np.exp(-np.linspace(0, 5, n)) * 0.3, t, 0.4 * g, D)
    elif tipo == "splash":
        n = int(1.2 * SR); s = lp(ruido(n), 5) * np.exp(-np.linspace(0, 4, n)); add(s, t, 0.6 * g, D)
        n = int(0.25 * SR); add(osc(np.linspace(300, 80, n), 0.25) * np.exp(-np.linspace(0, 8, n)), t, 0.5 * g, D)
    elif tipo == "chorrito":
        n = int(0.35 * SR); add(lp(ruido(n), 4) * np.sin(np.linspace(0, np.pi, n)), t, 0.25 * g, D)
    elif tipo == "squeak":
        n = int(0.45 * SR); f = np.concatenate([np.linspace(900, 1700, n // 2), np.linspace(1700, 1100, n - n // 2)]) * (1 + 0.03 * np.sin(np.linspace(0, 2 * np.pi * 30, n)))
        add(lp(osc(f, 0.45, "square"), 3) * env(n, 0.01, 0.12), t, 0.35 * g, D)
    elif tipo == "pop":
        n = int(0.14 * SR); add(osc(np.linspace(300, 1300, n), 0.14) * env(n, 0.002, 0.07), t, 0.5 * g, D)
        for k in range(7):
            m = int(0.06 * SR); add(lp(ruido(m), 4) * np.exp(-np.linspace(0, 8, m)), t + 0.05 + k * 0.06, 0.25 * g, D)
    elif tipo == "reaparecer":
        for k, mm in enumerate([72, 76, 79, 84]):
            s = osc(nota(mm), 0.22) * np.exp(-np.linspace(0, 6, int(0.22 * SR))); add(s, t + k * 0.06, 0.18 * g, D)
    elif tipo == "ding":
        for k, mm in enumerate([88, 95]):
            s = osc(nota(mm), 0.5) * np.exp(-np.linspace(0, 5, int(0.5 * SR))); add(s, t + k * 0.09, 0.16 * g, D)
    elif tipo == "ola":
        n = int(1.6 * SR); add(lp(ruido(n), 12) * np.sin(np.linspace(0, np.pi, n)), t, 0.6 * g, D)

EFECTOS = [("whoosh", 0.0), ("aterriza", 0.5), ("burbujas", 5.0), ("tap", 7.0), ("onda", 7.05), ("regla", 7.1),
           ("tap", 8.3), ("onda", 8.35, 1.3),
           ("cri", 11.4), ("cri", 13.0), ("cri", 14.6), ("cri", 16.2), ("crujido", 17.0), ("onda", 17.05), ("cri", 19.6),
           ("splash", 28.2, 1.4), ("onda", 28.3), ("chorrito", 29.3), ("burbujas", 30.2), ("burbujas", 31.2), ("burbujas", 32.0),
           ("burbujas", 37.6, 1.4), ("ola", 38.0), ("splash", 38.1, 1.2), ("squeak", 41.0), ("splash", 41.1, 0.9), ("whoosh", 41.2),
           ("aterriza", 44.3), ("pop", 44.35), ("reaparecer", 45.6), ("ding", 46.8), ("squeak", 50.2, 0.6)]
for tipo, tt, *g in EFECTOS:
    sfx(tipo, tt, *(g or [1.0]))

# mezcla: la música baja bajo la voz
mus = mix[:N].copy(); fx = sfxm[:N].copy(); vz = voz[:N]
env_v = np.convolve(np.abs(vz), np.ones(4410) / 4410, mode="same")
duck = 1 - 0.6 * np.clip(env_v / 0.05, 0, 1) * (1 if VOZ_GAIN > 0 else 0)
mus = mus / max(1e-6, np.abs(mus).max()) * 0.45 * duck
fx = fx / max(1e-6, np.abs(fx).max()) * 0.6
final = mus + fx + vz * VOZ_GAIN
fade = np.ones(N); nf = int(FADE * SR); fade[-nf:] = np.linspace(1, 0, nf) ** 1.5
final *= fade
final = final / max(1e-6, np.abs(final).max()) * 0.9
with wave.open(os.path.join(A, "audio", "mezcla.wav"), "wb") as q:
    q.setnchannels(1); q.setsampwidth(2); q.setframerate(SR); q.writeframes((final * 32767).astype(np.int16).tobytes())

# ---------- video final ----------
tmp = os.path.join(A, "final", "short_final.tmp.mp4")
vf = (f"select=between(n\\,{F0}\\,{FN - 1}),setpts=N/{FPS}/TB,"
      f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,setsar=1,fps={FPS},"
      f"ass={os.path.join(A, 'final', 'textos.ass')},fade=t=out:st={FIN - FADE:.2f}:d={FADE}")
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", TOMA, "-i", os.path.join(A, "audio", "mezcla.wav"),
                "-t", f"{FIN:.3f}", "-map", "0:v", "-map", "1:a", "-vf", vf,
                "-c:v", "libx264", "-crf", "21", "-maxrate", "3200k", "-bufsize", "6400k", "-preset", "veryfast", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", tmp], check=True)
os.replace(tmp, os.path.join(A, "final", "short_final.mp4"))
print("Listo: final/short_final.mp4")
