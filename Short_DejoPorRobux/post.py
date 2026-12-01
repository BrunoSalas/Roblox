"""Post-producción del short "Me dejó por uno con Robux" (Max, Luna, Brad y Sofi).
Corta la toma por las marcas (verde = inicio, negro = final), la endereza a 9:16, mezcla las voces en español
(Piper), música y efectos generados por código, quema subtítulos en inglés + carteles con emoji
y cierra con fade out, la pregunta y "Subscribe for more".

Uso: python3 post.py <toma.mkv> <F0> <FN> <x y w h del recorte>
"""
import wave, subprocess, os, sys, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont

A = os.path.dirname(os.path.abspath(__file__))
TOMA = sys.argv[1]
F0, FN = int(sys.argv[2]), int(sys.argv[3])
CX, CY, CW, CH = (int(v) for v in sys.argv[4:8])
FPS, TOTAL, SR = 30, 60.0, 44100
FADE_V = (55.4, 2.0)   # la imagen se apaga a negro; textos encima
os.makedirs(os.path.join(A, "audio"), exist_ok=True)
os.makedirs(os.path.join(A, "final", "carteles"), exist_ok=True)
print("historia en la toma:", (FN - F0) / FPS, "s (esperado", TOTAL, ")")
def leer(p):
    w = wave.open(p); assert w.getframerate() == SR, p
    return np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768

# ---------- subtítulos (diálogo en inglés, ASS) ----------
VOCES = json.load(open(os.path.join(A, "audio", "voces.json")))
EN = {1: "Today I'm asking her to be my girlfriend!", 2: "Luna?", 3: "And who's this guy?",
      4: "Sorry, Max... he has a 3-story house and a Lamborghini.", 5: "Three stories, bro.",
      6: "Respawn and try again!", 7: "It's on the house. You got this!", 8: "Thanks, Sofi.",
      9: "Max... were you always this handsome?", 10: "You were there for me since day one.", 11: "For me?",
      12: "Why won't it start?!", 13: None, 14: None}
NOMBRE = {"MAX": "Max", "LUN": "Luna", "BRA": "Brad", "SOF": "Sofi", "NAR": ""}
def ass_t(x): return f"{int(x // 3600)}:{int(x % 3600 // 60):02}:{x % 60:05.2f}"
def srt_t(x): return f"{int(x // 3600):02}:{int(x % 3600 // 60):02}:{int(x % 60):02},{int(round((x % 1) * 1000)):03}"
def partir(t, n=26):
    pal, l, out = t.split(), "", []
    for p in pal:
        if len(l) + len(p) + 1 > n and l: out.append(l); l = p
        else: l = (l + " " + p).strip()
    out.append(l); return "\\N".join(out)
subs = []
for v in VOCES:
    en = EN.get(v["id"])
    if not en: continue
    subs.append([v["t0"], v["t0"] + max(v["dur"], 1.0) + 0.25, en, NOMBRE[v["quien"]]])
subs.sort()
for k in range(len(subs) - 1): subs[k][1] = min(subs[k][1], subs[k + 1][0] - 0.03)
POP = r"{\fad(80,80)\t(0,120,\fscx112\fscy112)\t(120,220,\fscx100\fscy100)}"
COL = {"Max": "&H00FFE9C8&", "Luna": "&H00C8B4FF&", "Brad": "&H0050D7FF&", "Sofi": "&H00FFC8F0&"}
ev, srt = [], []
for a, b, en, q in subs:
    ev.append(f"Dialogue: 0,{ass_t(a)},{ass_t(b)},Sub,,0,0,0,,{POP}{{\\c{COL.get(q, '&H00FFFFFF&')}}}{partir(en)}")
    srt.append((a, b, (q + ": " if q else "") + en))
EXTRA_SRT = [(0.1, 2.9, "Today I ask her out 💐"), (20.1, 29.8, "Day 47 saving Robux…"), (51.8, 55.0, "It was a rental 💀"),
             (55.4, 57.9, "Did Luna deserve a second chance? 👇"), (57.9, 60.0, "Subscribe for more 🔔")]
srt = sorted(srt + EXTRA_SRT)
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,66,&H00FFFFFF,&H00FFFFFF,&H00140F0F,&H78000000,0,0,0,0,100,100,0,0,1,7,3,2,90,90,560,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(ev) + "\n"
open(os.path.join(A, "final", "textos.ass"), "w", encoding="utf-8").write(ass)
with open(os.path.join(A, "final", "subtitulos_en.srt"), "w", encoding="utf-8") as f:
    for i, (a, b, x) in enumerate(srt, 1): f.write(f"{i}\n{srt_t(a)} --> {srt_t(b)}\n{x}\n\n")

# ---------- carteles con emoji (PNG, libass no dibuja emoji a color) ----------
FT = "/usr/share/fonts/truetype/google-fonts/ofl/archivoblack/ArchivoBlack-Regular.ttf"
FE = "/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf"
def emoji(ch, alto):
    f = ImageFont.truetype(FE, 109)
    im = Image.new("RGBA", (160, 160), (0, 0, 0, 0)); ImageDraw.Draw(im).text((10, 10), ch, font=f, embedded_color=True)
    im = im.crop(im.getbbox()); return im.resize((int(im.width * alto / im.height), alto), Image.LANCZOS)
def cartel(nombre, lineas, tam, color, emo=None, y=0, caja=None):
    """lineas: lista de textos; el emoji va al final de la última línea. Devuelve ruta del PNG (1080 de ancho)."""
    f = ImageFont.truetype(FT, tam)
    alto_l = int(tam * 1.18)
    W, H = 1080, alto_l * len(lineas) + 60
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    if caja:
        im2 = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d2 = ImageDraw.Draw(im2)
        d2.rounded_rectangle((40, 10, W - 40, H - 10), radius=40, fill=caja); im = Image.alpha_composite(im, im2); d = ImageDraw.Draw(im)
    for i, l in enumerate(lineas):
        e = emoji(emo, int(tam * 1.05)) if (emo and i == len(lineas) - 1) else None
        tw = d.textlength(l, font=f) + ((e.width + 18) if e else 0)
        x0 = (W - tw) / 2; yy = 30 + i * alto_l
        d.text((x0, yy), l, font=f, fill=color, stroke_width=max(6, tam // 9), stroke_fill=(20, 15, 15))
        if e: im.alpha_composite(e, (int(x0 + d.textlength(l, font=f) + 18), int(yy + tam * 0.02)))
    p = os.path.join(A, "final", "carteles", nombre + ".png"); im.save(p); return p, H
AMAR, BLANCO, ROSA = (255, 214, 10), (255, 255, 255), (255, 120, 170)
CARTELES = [  # (png, y, t0, t1)
    (*cartel("novia", ["TODAY I ASK", "HER OUT"], 96, BLANCO, "💐"), 230, 0.1, 2.95),
    (*cartel("dia47", ["DAY 47", "SAVING ROBUX…"], 80, AMAR, "💸"), 230, 20.1, 29.85),
    (*cartel("alquilado", ["IT WAS", "A RENTAL"], 112, AMAR, "💀"), 260, 51.8, 55.0),
    (*cartel("pregunta", ["DID LUNA DESERVE", "A SECOND CHANCE?"], 78, BLANCO, "👇"), 640, 55.4, 60.0),
    (*cartel("suscribete", ["SUBSCRIBE", "FOR MORE"], 104, (255, 255, 255), "🔔", caja=(220, 30, 40, 235)), 1080, 57.9, 60.0),
]

# ---------- música y efectos (generados por código, libres de derechos) ----------
rng = np.random.default_rng(9)
N = int(TOTAL * SR)
mus = np.zeros(N + SR * 3); fxm = np.zeros(N + SR * 3)
def add(sig, t, g=1.0, dst=None):
    d = mus if dst is None else dst
    i = int(t * SR); j = min(len(d), i + len(sig))
    if j > i: d[i:j] += sig[: j - i] * g
def osc(freq, dur, kind="sine"):
    n = int(dur * SR)
    f = np.asarray(freq, float) if np.ndim(freq) else np.full(n, float(freq))
    ph = np.cumsum(f[:n]) / SR
    if kind == "sine": return np.sin(2 * np.pi * ph)
    if kind == "square": return np.sign(np.sin(2 * np.pi * ph)) * 0.6
    if kind == "tri": return 2 * np.abs(2 * (ph % 1) - 1) - 1
    if kind == "saw": return 2 * (ph % 1) - 1
def env(n, a=0.005, r=0.05):
    e = np.ones(n); na, nr = int(a * SR), int(r * SR)
    if na: e[:na] = np.linspace(0, 1, na)
    if nr and nr < n: e[-nr:] *= np.linspace(1, 0, nr)
    return e
def lp(x, k=6): return np.convolve(x, np.ones(k) / k, mode="same")
def nota(m): return 440 * 2 ** ((m - 69) / 12)
def ruido(n): return rng.standard_normal(n)
def piano(m, dur, g, t, dst=None):
    n = int(dur * SR); s = (osc(nota(m), dur) + 0.4 * osc(nota(m) * 2, dur) + 0.15 * osc(nota(m) * 3, dur)) * np.exp(-np.linspace(0, 3.2, n)) * env(n, 0.004, 0.08)
    add(s, t, g, dst)
def pad(ms, dur, g, t):
    n = int(dur * SR); s = sum(lp(osc(nota(m) * (1 + 0.003 * k), dur, "saw"), 18) for k, m in enumerate(ms)) * env(n, 0.4, 0.6)
    add(s, t, g)
def kick(t, g=1.0):
    n = int(0.18 * SR); add(osc(np.linspace(140, 45, n), 0.18) * np.exp(-np.linspace(0, 9, n)), t, 0.55 * g)
def snare(t, g=1.0):
    n = int(0.16 * SR); add(lp(ruido(n), 2) * np.exp(-np.linspace(0, 12, n)) + 0.4 * osc(190, 0.16) * np.exp(-np.linspace(0, 14, n)), t, 0.22 * g)
def hat(t, g=1.0):
    n = int(0.04 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 14, n)), t, 0.06 * g)
def bajo(m, dur, g, t):
    n = int(dur * SR); add(lp(osc(nota(m), dur, "saw"), 10) * np.exp(-np.linspace(0, 2.5, n)) * env(n, 0.005, 0.05), t, g)

# 0–3: romántico (piano en Do mayor)
for k, m in enumerate([60, 64, 67, 72, 67, 64, 69, 72]): piano(m, 0.9, 0.16, 0.05 + k * 0.36)
pad([48, 55, 64], 3.2, 0.03, 0.0)
# 3–14: telenovela dramática (La menor, cuerdas + golpes)
for k, (acc, t0) in enumerate([([57, 60, 64], 4.6), ([53, 57, 60], 7.4), ([52, 56, 59], 10.2), ([57, 60, 64], 12.4)]):
    pad(acc, 2.9, 0.05, t0)
    for i, m in enumerate(acc): piano(m - 12, 1.6, 0.12, t0 + i * 0.05)
for t0 in (8.3, 9.7, 11.1): piano(69, 1.2, 0.1, t0); piano(72, 1.2, 0.07, t0 + 0.4)
# 14–20: triste bajo la lluvia (piano lento)
for k, m in enumerate([69, 67, 64, 62, 64, 60, 59, 57, 60, 64, 62, 60]): piano(m, 1.4, 0.15, 14.1 + k * 0.48)
pad([45, 52, 60], 3.2, 0.04, 14.0); pad([41, 48, 57], 3.0, 0.04, 17.0)
# 17.5→20: sube el ánimo (respawn)
for k, m in enumerate([60, 64, 67, 72]): piano(m, 0.5, 0.14, 18.3 + k * 0.12)
# 20–30: montaje animado (pop con batería)
bpm = 120; beat = 60 / bpm
prog = [36, 43, 45, 41]
t = 20.0; b = 0
while t < 29.9:
    r = prog[(b // 8) % 4]
    if b % 2 == 0: kick(t); bajo(r, beat * 0.9, 0.18, t)
    if b % 4 == 2: snare(t)
    hat(t + beat / 2, 0.8)
    if b % 2 == 0: piano(r + 24 + [0, 4, 7, 12][(b // 2) % 4], beat, 0.08, t)
    t += beat / 2; b += 1
# 30–40: llegada con estilo (groove de bajo)
t = 30.0; b = 0
gro = [33, None, 33, 36, None, 38, 36, None]
while t < 40.2:
    m = gro[b % 8]
    if m: bajo(m, beat * 0.45, 0.22, t)
    if b % 2 == 0: kick(t, 0.8)
    if b % 4 == 2: snare(t, 0.7)
    hat(t + beat / 4, 0.6)
    t += beat / 2; b += 1
# 40–50: giro romántico (piano dulce + pad)
for k, m in enumerate([72, 76, 79, 84, 79, 76, 77, 81, 84, 81, 77, 76, 74, 79, 83, 86, 83, 79, 76, 72]): piano(m, 0.8, 0.11, 40.4 + k * 0.48)
for t0, acc in ((40.4, [48, 55, 64]), (43.3, [41, 53, 60]), (46.2, [43, 55, 62]), (48.4, [48, 55, 64])): pad(acc, 3.0, 0.04, t0)
# 50–55: comedia (silencio tenso + trombón triste)
# 55–60: final suave
for k, m in enumerate([60, 64, 67, 71, 72]): piano(m, 1.6, 0.1, 55.4 + k * 0.5)
pad([48, 55, 64, 71], 4.5, 0.035, 55.4)

def sfx(tipo, t, g=1.0):
    D = fxm
    if tipo == "whoosh":
        n = int(0.6 * SR); add(lp(ruido(n), 30) * np.sin(np.linspace(0, np.pi, n)) ** 2, t, 0.5 * g, D)
    elif tipo == "pasos":
        for k in range(4):
            n = int(0.05 * SR); add(lp(ruido(n), 3) * np.exp(-np.linspace(0, 16, n)), t + k * 0.25, 0.3 * g, D)
    elif tipo == "puerta":
        n = int(0.7 * SR); f = 280 + 120 * np.sin(np.linspace(0, 9, n))
        add(lp(osc(f, 0.7, "saw"), 4) * env(n, 0.05, 0.2) * 0.4, t, 0.35 * g, D)
    elif tipo == "dun":
        for k, m in enumerate([45, 44, 40]):
            d_ = 0.35 if k < 2 else 1.4
            n = int(d_ * SR); s = (lp(osc(nota(m), d_, "saw"), 6) + osc(nota(m - 12), d_)) * np.exp(-np.linspace(0, 2.5, n)) * env(n, 0.005, 0.1)
            add(s, t + k * 0.4, 0.45 * g, D)
    elif tipo == "llaves":
        for k in range(10):
            s = osc(nota(rng.integers(96, 104)), 0.08) * np.exp(-np.linspace(0, 12, int(0.08 * SR))); add(s, t + k * 0.11 + rng.uniform(0, 0.04), 0.12 * g, D)
    elif tipo == "chaching":
        n = int(0.06 * SR); add(np.diff(ruido(n + 1)) * np.exp(-np.linspace(0, 10, n)), t, 0.4 * g, D)
        for k, m in enumerate([91, 96]):
            s = osc(nota(m), 0.5) * np.exp(-np.linspace(0, 5, int(0.5 * SR))); add(s, t + 0.12 + k * 0.08, 0.16 * g, D)
    elif tipo == "golpe":
        n = int(0.3 * SR); add(osc(np.linspace(200, 60, n), 0.3) * np.exp(-np.linspace(0, 7, n)), t, 0.7 * g, D)
    elif tipo == "trueno":
        n = int(2.4 * SR); add(lp(ruido(n), 40) * np.exp(-np.linspace(0, 3, n)) * (1 - np.exp(-np.linspace(0, 20, n))), t, 1.2 * g, D)
    elif tipo == "lluvia":
        n = int(6.0 * SR); add(lp(ruido(n), 2) * env(n, 0.5, 0.6), t, 0.07 * g, D)
    elif tipo == "pop":
        n = int(0.12 * SR); add(osc(np.linspace(400, 1200, n), 0.12) * env(n, 0.002, 0.06), t, 0.35 * g, D)
    elif tipo == "ding":
        for k, m in enumerate([84, 88, 91, 96]):
            s = osc(nota(m), 0.5) * np.exp(-np.linspace(0, 5, int(0.5 * SR))); add(s, t + k * 0.07, 0.13 * g, D)
    elif tipo == "moto":
        n = int(1.6 * SR); tt = np.arange(n) / SR
        add(lp(osc(90 + 30 * tt, 1.6, "saw"), 8) * (0.7 + 0.3 * np.sin(2 * np.pi * 22 * tt)) * env(n, 0.1, 0.4), t, 0.2 * g, D)
    elif tipo == "toctoc":
        for k in range(3):
            n = int(0.09 * SR); add(osc(np.linspace(260, 160, n), 0.09) * np.exp(-np.linspace(0, 14, n)), t + k * 0.28, 0.6 * g, D)
    elif tipo == "slide":
        n = int(0.6 * SR); add(lp(ruido(n), 12) * np.sin(np.linspace(0, np.pi, n)), t, 0.15 * g, D)
    elif tipo == "monedas":
        for k in range(8):
            s = osc(nota(rng.integers(90, 98)), 0.15, "square") * np.exp(-np.linspace(0, 9, int(0.15 * SR))); add(lp(s, 2), t + k * 0.07, 0.07 * g, D)
    elif tipo == "motor":
        n = int(2.4 * SR); tt = np.arange(n) / SR; f = 55 + 60 * (1 - tt / 2.4)
        add(lp(osc(f, 2.4, "saw"), 6) * (0.75 + 0.25 * np.sin(2 * np.pi * 30 * tt)) * env(n, 0.05, 0.5), t, 0.3 * g, D)
    elif tipo == "frenazo":
        n = int(0.7 * SR); add(osc(np.linspace(1900, 1500, n), 0.7) * env(n, 0.02, 0.25) * (0.6 + 0.4 * ruido(n) * 0.2), t, 0.08 * g, D)
    elif tipo == "brillo":
        for k in range(6):
            s = osc(nota(96 + (k % 3) * 4), 0.25) * np.exp(-np.linspace(0, 7, int(0.25 * SR))); add(s, t + k * 0.06, 0.07 * g, D)
    elif tipo == "gasp":
        n = int(0.4 * SR); add(lp(ruido(n), 4) * env(n, 0.02, 0.2) * np.linspace(1, 0.3, n), t, 0.25 * g, D)
    elif tipo == "arranque":  # marcha del motor que no prende
        for k in range(7):
            n = int(0.22 * SR); tt = np.arange(n) / SR
            add(lp(osc(70 + 15 * np.sin(2 * np.pi * 9 * tt), 0.22, "saw"), 5) * env(n, 0.01, 0.06), t + k * 0.26, 0.4 * g, D)
        n = int(0.3 * SR); add(lp(ruido(n), 8) * np.exp(-np.linspace(0, 6, n)), t + 1.9, 0.5 * g, D)
    elif tipo == "trombon":
        for k, m in enumerate([62, 61, 60, 59]):
            d_ = 0.32 if k < 3 else 0.9
            n = int(d_ * SR); f = np.full(n, nota(m)) * (1 + 0.012 * np.sin(np.linspace(0, 30 * d_, n)))
            add(lp(osc(f, d_, "square"), 6) * env(n, 0.02, 0.12), t + k * 0.34, 0.18 * g, D)
    elif tipo == "campana":
        for k, m in enumerate([88, 93]):
            s = osc(nota(m), 1.0) * np.exp(-np.linspace(0, 4, int(1.0 * SR))); add(s, t + k * 0.12, 0.13 * g, D)

EFECTOS = [("whoosh", 0.0), ("pasos", 0.05, 0.6), ("puerta", 3.25), ("dun", 4.7), ("pasos", 3.95, 0.5), ("golpe", 7.8, 0.4),
           ("llaves", 10.7), ("llaves", 11.6, 0.8), ("chaching", 12.35), ("golpe", 12.95, 0.5), ("whoosh", 13.4, 0.6),
           ("trueno", 13.95), ("lluvia", 14.0), ("pop", 18.35), ("whoosh", 20.0), ("whoosh", 20.9, 0.6), ("ding", 21.7, 0.6),
           ("whoosh", 22.6, 0.8), ("moto", 22.6), ("toctoc", 24.5), ("ding", 25.45, 0.7), ("slide", 26.2), ("monedas", 29.4),
           ("motor", 29.9), ("frenazo", 31.7), ("whoosh", 32.6, 0.6), ("brillo", 33.6), ("pasos", 33.6, 0.5), ("brillo", 36.2, 0.6),
           ("whoosh", 40.4), ("pasos", 40.5, 0.6), ("pasos", 41.6, 0.6), ("pop", 42.85), ("brillo", 46.8), ("campana", 47.0),
           ("gasp", 47.6), ("golpe", 48.5, 0.4), ("arranque", 50.9), ("trombon", 52.9), ("golpe", 54.0, 0.5), ("whoosh", 55.0, 0.6),
           ("pop", 57.9)]
for tipo, tt, *g in EFECTOS: sfx(tipo, tt, *(g or [1.0]))

mus = mus[:N]; fx = fxm[:N]
vz = np.zeros(N)
for v in VOCES:
    c = leer(os.path.join(A, "audio", "voces", f"v{v['id']:02}.wav"))
    i = int(v["t0"] * SR); j = min(N, i + len(c)); vz[i:j] += c[: j - i]
env_v = np.convolve(np.abs(vz), np.ones(int(0.25 * SR)) / int(0.25 * SR), "same")
duck = 1 - 0.6 * np.clip(env_v / 0.04, 0, 1)
mus = mus / max(1e-6, np.abs(mus).max()) * 0.45
fx = fx / max(1e-6, np.abs(fx).max()) * 0.7
final = mus * duck + fx * (1 - 0.35 * np.clip(env_v / 0.04, 0, 1)) + vz * 0.95
fade = np.ones(N); nf = int(0.8 * SR); fade[-nf:] = np.linspace(1, 0, nf) ** 1.5
final *= fade
final = final / max(1e-6, np.abs(final).max()) * 0.9
with wave.open(os.path.join(A, "audio", "mezcla.wav"), "wb") as q:
    q.setnchannels(1); q.setsampwidth(2); q.setframerate(SR); q.writeframes((final * 32767).astype(np.int16).tobytes())

# ---------- video final ----------
def video(salida, crf, extra):
    ins = ["-i", TOMA, "-i", os.path.join(A, "audio", "mezcla.wav")]
    for p, h, y, a, b in CARTELES: ins += ["-loop", "1", "-t", f"{TOTAL:.2f}", "-i", p]
    fc = (f"[0:v]select=between(n\\,{F0}\\,{FN - 1}),setpts=N/{FPS}/TB,crop={CW}:{CH}:{CX}:{CY},transpose=2,"
          f"scale=1080:1920:flags=lanczos,setsar=1,fps={FPS},split=3[sa][sb][sc]"
          # el plano 26 (20.9–21.6) quedó tapado por el toldo: se reemplaza por un acercamiento del plano 25
          f";[sa]trim=0:20.9,setpts=PTS-STARTPTS[pa];[sb]trim=20.15:20.85,setpts=PTS-STARTPTS,"
          f"crop=iw/1.3:ih/1.3:(iw-iw/1.3)/2:(ih-ih/1.3)*0.3,scale=1080:1920:flags=lanczos,setsar=1[pb]"
          f";[sc]trim=21.6:{TOTAL},setpts=PTS-STARTPTS[pc];[pa][pb][pc]concat=n=3:v=1:a=0,"
          f"fade=t=out:st={FADE_V[0]}:d={FADE_V[1]},ass={os.path.join(A, 'final', 'textos.ass')}[v0]")
    prev = "v0"
    for k, (p, h, y, a, b) in enumerate(CARTELES):
        fc += (f";[{k + 2}:v]format=rgba,fade=t=in:st={a}:d=0.15:alpha=1,fade=t=out:st={b - 0.15}:d=0.15:alpha=1[c{k}]"
               f";[{prev}][c{k}]overlay=0:{y}:enable='between(t,{a},{b})'[v{k + 1}]")
        prev = f"v{k + 1}"
    subprocess.run(["ffmpeg", "-v", "error", "-y", *ins, "-filter_complex", fc, "-map", f"[{prev}]", "-map", "1:a",
                    "-t", f"{TOTAL:.3f}", "-c:v", "libx264", "-crf", str(crf), *extra, "-preset", "veryfast", "-pix_fmt", "yuv420p",
                    "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", salida], check=True)
tmp = os.path.join(A, "final", "short_final.tmp.mp4")
video(tmp, 21, ["-maxrate", "3000k", "-bufsize", "6000k"])
os.replace(tmp, os.path.join(A, "final", "short_final.mp4"))
print("Listo: final/short_final.mp4", os.path.getsize(os.path.join(A, "final", "short_final.mp4")) // 1024, "KB")
