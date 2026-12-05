# Voces de "¿Qué significa hus hus hus?"
# - Frases habladas: Kokoro TTS local (misma voz de Max que en "Cuando tienes Ctrl+Z en la vida real": em_alex, vel 1.06, +1 semitono).
# - Las líneas "hus hus hus": audio original del meme (audio/huss/huss_A.wav / huss_B.wav, sacado de Short_FiestaHuss),
#   con un poco de tono distinto por personaje; "Todos" = varias capas.
# uso: python voces.py [ids...]
import wave, sys, json, subprocess, numpy as np, imageio_ffmpeg
from kokoro_onnx import Kokoro
FF = imageio_ffmpeg.get_ffmpeg_exe()
K = Kokoro("C:/Users/salas/voces_kokoro/kokoro-v1.0.onnx", "C:/Users/salas/voces_kokoro/voices-v1.0.bin")
SOLO = {int(a) for a in sys.argv[1:]}
G = json.load(open("guion.json", encoding="utf8"))
SR = 44100
# personaje: (voz kokoro, velocidad, semitonos)
VOCES = {"Max": ("em_alex", 1.06, 1.0), "Alcalde": ("em_santa", 0.95, -1.5), "Vecino1": ("em_alex", 1.0, -3.0),
         "Cartero": ("em_santa", 1.05, 1.0), "Panadera": ("ef_dora", 1.0, 0.0), "Abuela": ("ef_dora", 0.88, 2.0)}
HUS = {"Max": 1.06, "Vecino1": 0.93, "Cartero": 1.08}
CORO = [(0.84, 0.0), (0.95, 0.025), (1.0, 0.05), (1.12, 0.015), (1.25, 0.04)]

def leer(p):
    w = wave.open(p); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(1)
    return x, w.getframerate()
def guardar(x, sr, p):
    with wave.open(p, "wb") as o: o.setnchannels(1); o.setsampwidth(2); o.setframerate(sr); o.writeframes((np.clip(x, -1, 1) * 32767).astype(np.int16).tobytes())
def ffmpeg(x, sr, af):
    guardar(x, sr, "audio/_in.wav")
    subprocess.run([FF, "-v", "error", "-y", "-i", "audio/_in.wav", "-af", af, "-ar", str(SR), "-ac", "1", "audio/_out.wav"], check=True)
    return leer("audio/_out.wav")[0]
def kokoro(txt, voz, vel, st):
    partes = []
    for k, trozo in enumerate(txt.split("|")):
        s, sr = K.create(trozo.strip(), voice=voz, speed=vel, lang="es")
        nz = np.nonzero(np.abs(s) > 0.01)[0]; s = s[max(0, nz[0] - 800): nz[-1] + 1600] if len(nz) else s
        if k: partes.append(np.zeros(int(sr * 0.3)))
        partes.append(s)
    s = np.concatenate(partes); r = 2 ** (st / 12)
    af = (f"asetrate={sr}*{r:.4f},aresample={SR},atempo={1 / r:.4f}," if st else f"aresample={SR},") + \
         "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,highpass=f=70,acompressor=threshold=-18dB:ratio=3"
    return ffmpeg(s, sr, af)

HA, srh = leer("audio/huss/huss_A.wav"); HB, _ = leer("audio/huss/huss_B.wav")
n_hus = 0
for L in G["lineas"]:
    i, tx, mx, q = L["id"], L["texto"], L["max"], L["quien"]
    es_hus = "hus" in tx.lower()
    if es_hus: n_hus += 1
    if SOLO and i not in SOLO: continue
    if es_hus:
        base = HA if n_hus % 2 == 1 else HB
        tono = lambda r: ffmpeg(base, srh, f"asetrate={srh}*{r:.4f},aresample={SR}")
        if q == "Todos":
            capas = [(tono(r), d) for r, d in CORO]
            n = max(len(c) + int(d * SR) for c, d in capas); x = np.zeros(n)
            for c, d in capas: o = int(d * SR); x[o:o + len(c)] += c
        else:
            x = tono(HUS.get(q, 1.0))
    else:
        voz, vel, st = VOCES[q]; vel = L.get("vel", vel)
        for _ in range(5):
            x = kokoro(L.get("tts", tx), voz, vel, st)
            if len(x) / SR <= mx: break
            vel = min(1.5, vel * (len(x) / SR) / mx * 1.02)
    x = x / np.abs(x).max() * 0.85
    guardar(x, SR, f"audio/voces/v{i:02}.wav")
    print(f"v{i:02} {q:8} {L['inicio']:5.1f} {len(x)/SR:5.2f}s (max {mx}) {'[meme] ' if es_hus else ''}{tx}")
