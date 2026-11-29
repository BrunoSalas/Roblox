"""Post-producción del Ep. 2 "Max y el Barrio Piscina" (serie de Max).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16,
pone las voces en español (grabadas aparte, voces de Windows), música y efectos
generados por código, quema subtítulos en inglés y termina con fade out a negro.

Uso: python3 post.py <toma.mkv> <voces.wav> <F0> <FN> <x y w h del recorte>
"""
import json, wave, subprocess, os, sys
import numpy as np

A = os.path.dirname(os.path.abspath(__file__))
TOMA, VOCES = sys.argv[1], sys.argv[2]
F0, FN = int(sys.argv[3]), int(sys.argv[4])
CX, CY, CW, CH = (int(v) for v in sys.argv[5:9])
FPS = 30
TOTAL = 55.5
FIN = TOTAL
FADE = 1.6
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final"), exist_ok=True)
print("historia en la toma:", (FN - F0) / FPS, "s (esperado", TOTAL, ")")
SR = 44100

# ---------- voces: cortar la grabación por silencios (13 líneas en orden) ----------
w = wave.open(VOCES); vx = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768; assert w.getframerate() == SR
e = np.array([np.sqrt((vx[i:i + 441] ** 2).mean()) for i in range(0, len(vx) - 441, 441)])
seg, s = [], None
for i, v in enumerate(e > 0.004):
    if v and s is None: s = i
    if not v and s is not None:
        if i - s > 3: seg.append((s, i))
        s = None
m = []
for a, b in seg:
    if m and a - m[-1][1] < 110: m[-1] = (m[-1][0], b)
    else: m.append((a, b))
assert len(m) == 13, len(m)
clips = [vx[max(0, a * 441 - 1500): b * 441 + 3000] for a, b in m]

def tempo(x, f):
    if abs(f - 1) < 1e-3: return x
    tmp_i, tmp_o = os.path.join(A, "audio", "_i.wav"), os.path.join(A, "audio", "_o.wav")
    with wave.open(tmp_i, "wb") as q:
        q.setnchannels(1); q.setsampwidth(2); q.setframerate(SR); q.writeframes((np.clip(x, -1, 1) * 32767).astype(np.int16).tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp_i, "-af", f"atempo={f}", tmp_o], check=True)
    q = wave.open(tmp_o); y = np.frombuffer(q.readframes(q.getnframes()), np.int16).astype(float) / 32768
    return y

# (índice de clip, inicio en el video, tempo, subtítulo en inglés)
VOZ = [
    (0, 0.45, 1.0, "Just a little rain!"),
    (1, 4.25, 1.0, "...Ok, not a little rain."),
    (2, 6.8, 1.0, "Finally, a living room with a pool!"),
    (3, 12.55, 1.0, "Make way, I'm going to the store!"),
    (4, 17.3, 1.0, "I'm okay!"),
    (5, 18.72, 1.0, "Cannonball!"),
    (6, 21.4, 1.1, "My turn. Perfect dive!"),
    (7, 26.4, 1.0, "Respawn and try again!"),
    (8, 29.85, 1.05, "Water taxi! Where to?"),
    (9, 32.45, 1.0, "Anywhere, just fast!"),
    (10, 34.6, 1.0, "Wheee!"),
    (11, 40.0, 1.0, "That's 5 Robux... or a cookie!"),
    (12, 48.0, 1.12, "What would you use if your neighborhood became a pool: kayak, water taxi, or floating couch?"),
]
voz = np.zeros(int((FIN + 2) * SR))
tiempos = []
for ci, t0, f, en in VOZ:
    c = tempo(clips[ci], f)
    c = c / max(1e-6, np.abs(c).max()) * 0.95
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
    b2 = max(b + 0.25, a + 1.1)
    if k + 1 < len(tiempos): b2 = min(b2, tiempos[k + 1][0] - 0.05)
    if ultima: b2 = TOTAL - 0.3
    ev.append(f"Dialogue: 0,{ass_t(a)},{ass_t(b2)},{'Pregunta' if ultima else 'Sub'},,0,0,0,,{POP}{en}")
    srt.append((a, b2, en))
for a, b, txt in [(15.4, 16.6, "HONK!"), (24.7, 27.8, "RULE: everything floats in water"), (43.0, 44.6, "GLUG!")]:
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

# música juguetona (F mayor); más brillante cuando sale el sol
bpm = 120; beat = 60 / bpm
prog = [(41, [65, 69, 72]), (38, [62, 65, 69]), (46, [65, 70, 74]), (48, [64, 67, 72])]   # F Dm Bb C
mel = [72, 74, 76, 72, None, 77, 76, 74, 72, None, 69, 70, 72, None, 74, 72]
t = 0.0; b = 0
while t < TOTAL:
    sol = t >= 43.0
    root, ch = prog[(b // 4) % 4]
    vol = 0.5 if t < 2.2 else (1.15 if sol else 0.9)
    for k, mm in enumerate([root, root + 12]):
        s = osc(nota(mm), beat * 0.42, "tri") * env(int(beat * 0.42 * SR), 0.003, 0.08); add(s, t + k * beat / 2, 0.18 * vol)
    for k, mm in enumerate(ch):
        s = lp(osc(nota(mm), beat * 0.25, "square"), 10) * np.exp(-np.linspace(0, 6, int(beat * 0.25 * SR))); add(s, t + k * beat / 4 + beat / 4, 0.04 * vol)
    for k in range(2):
        mm = mel[(b * 2 + k) % len(mel)]
        if mm:
            s = osc(nota(mm + (12 if sol else 0)), beat * 0.4, "tri") * np.exp(-np.linspace(0, 4, int(beat * 0.4 * SR))); add(s, t + k * beat / 2, 0.06 * vol)
    hh = rng.standard_normal(int(0.03 * SR)); hh = (hh - lp(hh, 3)) * np.exp(-np.linspace(0, 8, len(hh))); add(hh, t + beat / 2, 0.035 * vol)
    t += beat; b += 1

def ruido(n): return rng.standard_normal(n)
def sfx(tipo, t, dur=None):
    if tipo == "trueno":
        n = int(2.2 * SR); s = lp(ruido(n), 60) * np.exp(-np.linspace(0, 4, n)) * (1 + 0.6 * np.sin(np.linspace(0, 30, n))); add(s, t, 1.4)
    elif tipo == "lluvia":
        n = int(dur * SR); s = ruido(n) - lp(ruido(n), 2); s = lp(s, 3)
        e = np.ones(n); f = int(0.8 * SR); e[:f] = np.linspace(0, 1, f); e[-f:] = np.linspace(1, 0, f); add(s * e, t, 0.05)
    elif tipo == "agua_sube":
        n = int(2.2 * SR); s = lp(ruido(n), 25) * np.linspace(0.2, 1, n); s += osc(np.linspace(120, 300, n), 2.2) * 0.15 * np.linspace(0, 1, n); add(s * env(n, 0.05, 0.3), t, 0.5)
    elif tipo == "burbujas":
        for k in range(9):
            m = int(0.07 * SR); fq = rng.uniform(500, 1300); add(osc(np.linspace(fq, fq * 1.8, m), 0.07) * env(m, 0.003, 0.03), t + k * 0.11, 0.16)
    elif tipo == "splash":
        n = int(0.9 * SR); s = lp(ruido(n), 5) * np.exp(-np.linspace(0, 5, n)); add(s, t, 0.5 * (dur or 1))
    elif tipo == "bocina":
        n = int(0.7 * SR); s = lp(osc(370, 0.7, "square") + osc(466, 0.7, "square"), 6) * env(n, 0.01, 0.08); add(s, t, 0.35)
    elif tipo == "chorrito":
        n = int(0.35 * SR); s = lp(ruido(n), 4) * np.sin(np.linspace(0, np.pi, n)); add(s, t, 0.25)
    elif tipo == "whoosh":
        n = int(0.9 * SR); add(lp(ruido(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.5)
    elif tipo == "pop":
        n = int(0.14 * SR); add(osc(np.linspace(300, 1300, n), 0.14) * env(n, 0.002, 0.07), t, 0.5)
        for k in range(7):
            m = int(0.06 * SR); add(lp(ruido(m), 4) * np.exp(-np.linspace(0, 8, m)), t + 0.05 + k * 0.06, 0.2)
    elif tipo == "reaparecer":
        for k, mm in enumerate([72, 76, 79, 84]):
            s = osc(nota(mm), 0.22) * np.exp(-np.linspace(0, 6, int(0.22 * SR))); add(s, t + k * 0.06, 0.18)
    elif tipo == "cuac":
        for k in range(2):
            n = int(0.16 * SR); s = lp(osc(np.linspace(600, 420, n), 0.16, "square"), 4) * env(n, 0.005, 0.05); add(s, t + k * 0.22, 0.25)
    elif tipo == "motor":
        n = int(dur * SR); base = 90 + 25 * np.sin(np.linspace(0, 2 * np.pi * 4, n))
        s = lp(osc(base, dur, "square"), 14) * np.minimum(1, np.linspace(0, 6, n)) * np.minimum(1, np.linspace(6, 0, n)); add(s, t, 0.12)
    elif tipo == "boingito":
        n = int(0.3 * SR); f = np.linspace(400, 900, n) * (1 + 0.15 * np.sin(np.linspace(0, 2 * np.pi * 9, n)))
        add(osc(f, 0.3) * env(n, 0.003, 0.12), t, 0.13)
    elif tipo == "ladrido":
        for k in range(2):
            n = int(0.12 * SR); s = lp(osc(np.linspace(700, 380, n), 0.12, "square") + 0.4 * ruido(n), 3) * env(n, 0.003, 0.05); add(s, t + k * 0.25, 0.3)
    elif tipo == "ding":
        for k, mm in enumerate([88, 95]):
            s = osc(nota(mm), 0.5) * np.exp(-np.linspace(0, 5, int(0.5 * SR))); add(s, t + k * 0.09, 0.18)
    elif tipo == "glup":
        n = int(1.2 * SR); s = osc(np.linspace(220, 60, n), 1.2) * np.exp(-np.linspace(0, 2, n)) + 0.5 * lp(ruido(n), 30) * np.linspace(1, 0, n); add(s, t, 0.6)
        n = int(0.25 * SR); add(osc(np.linspace(400, 90, n), 0.25) * env(n, 0.002, 0.1), t + 1.1, 0.5)
    elif tipo == "brillo":
        for k, mm in enumerate([84, 88, 91, 96, 100]):
            s = osc(nota(mm), 0.3) * np.exp(-np.linspace(0, 6, int(0.3 * SR))); add(s, t + k * 0.05, 0.1)

EFECTOS = [("trueno", 0.35), ("trueno", 1.55), ("lluvia", 0.0, 43.4), ("agua_sube", 2.2), ("burbujas", 4.5),
           ("burbujas", 10.0), ("bocina", 15.4), ("whoosh", 15.6), ("splash", 16.35), ("chorrito", 17.3),
           ("trueno", 18.9), ("whoosh", 19.1), ("splash", 19.95, 1.6), ("splash", 20.6, 0.7), ("whoosh", 23.6),
           ("splash", 24.55, 1.3), ("pop", 24.6), ("burbujas", 25.2), ("reaparecer", 26.2), ("cuac", 28.85),
           ("motor", 29.6, 10.2), ("whoosh", 32.9), ("boingito", 34.15), ("boingito", 34.67), ("boingito", 35.2),
           ("whoosh", 35.3), ("boingito", 36.25), ("boingito", 37.3), ("ladrido", 38.6), ("ding", 41.9),
           ("glup", 43.0), ("brillo", 44.2), ("whoosh", 46.2), ("ding", 47.25)]
for tipo, tt, *d in EFECTOS:
    sfx(tipo, tt, *(d or [None]))

# bajar la música bajo las voces
mus = mix[:N].copy()
vz = voz[:N]
env_v = np.convolve(np.abs(vz), np.ones(4410) / 4410, mode="same")
duck = 1 - 0.55 * np.clip(env_v / 0.05, 0, 1)
mus = mus / max(1e-6, np.abs(mus).max()) * 0.55 * duck
final = mus + vz * 0.85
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
