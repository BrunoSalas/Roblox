"""Voces del short con Kokoro TTS (onnx, local). Cada personaje tiene voz, velocidad y tono propios.
Modelos: kokoro-v1.0.onnx + voices-v1.0.bin (github.com/thewh1teagle/kokoro-onnx, Apache 2.0)."""
import json, subprocess, wave
import numpy as np
from kokoro_onnx import Kokoro
K = Kokoro("/tmp/kok/kokoro-v1.0.onnx", "/tmp/kok/voices-v1.0.bin")
# personaje: (voz, velocidad, semitonos)
VOCES = {"Max": ("em_alex", 1.06, 1.0), "Leo": ("em_santa", 0.9, -1.5), "Noob": ("ef_dora", 0.86, 0.0)}
PRON = {"Respawn": "Respáun", "obby": "óbi", "Nah": "Na"}
for l in json.load(open("guion.json"))["lineas"]:
    q = l.get("quien")
    if q not in VOCES: continue
    voz, vel, st = VOCES[q]
    txt = l.get("tts", l["texto"])
    for a, b in PRON.items(): txt = txt.replace(a, b)
    vel = l.get("vel", vel)
    partes = []
    for k, trozo in enumerate(txt.split("|")):
        s, sr = K.create(trozo.strip(), voice=voz, speed=vel, lang="es")
        nz = np.nonzero(np.abs(s) > 0.01)[0]; s = s[max(0, nz[0] - 800): nz[-1] + 1600] if len(nz) else s
        if k: partes.append(np.zeros(int(sr * (0.45 if vel < 0.8 else 0.3))))
        partes.append(s)
    s = np.concatenate(partes)
    raw = f"/tmp/k{l['id']:02}.wav"
    with wave.open(raw, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(s, -1, 1) * 32767).astype(np.int16).tobytes())
    r = 2 ** (st / 12)
    af = (f"asetrate={sr}*{r:.4f},aresample=44100,atempo={1 / r:.4f}," if st else "aresample=44100,") + \
         "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,highpass=f=70,acompressor=threshold=-18dB:ratio=3,loudnorm=I=-16"
    out = f"audio/voces/v{l['id']:02}.wav"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-af", af, "-ar", "44100", "-ac", "1", out], check=True)
    w = wave.open(out); print(f"v{l['id']:02} {q:5} {w.getnframes() / 44100:5.2f}s  {l['texto']}")
