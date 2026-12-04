"""Voces de "Detective Max" con Kokoro TTS (onnx, local). uso: python3 voces.py [ids...]"""
import json, subprocess, wave, sys
import numpy as np
from kokoro_onnx import Kokoro
K = Kokoro("/tmp/kok/kokoro-v1.0.onnx", "/tmp/kok/voices-v1.0.bin")
# voz, velocidad, semitonos
VOCES = {"Max": ("em_alex", 0.95, -1.0), "Leo": ("em_santa", 0.95, -1.5), "Nico": ("em_alex", 1.12, 3.5)}
SOLO = set(sys.argv[1:])
for l in json.load(open("guion.json"))["lineas"]:
    q, key, txt = l["quien"], str(l["id"]), l.get("tts", l["texto"])
    if SOLO and key not in SOLO: continue
    voz, vel, st = VOCES[q]; vel = l.get("vel", vel)
    partes = []
    for k, trozo in enumerate(txt.split("|")):
        s, sr = K.create(trozo.strip(), voice=voz, speed=vel, lang="es")
        nz = np.nonzero(np.abs(s) > 0.01)[0]; s = s[max(0, nz[0] - 800): nz[-1] + 1600] if len(nz) else s
        if k: partes.append(np.zeros(int(sr * 0.32)))
        partes.append(s)
    s = np.concatenate(partes)
    raw = f"/tmp/k{key}.wav"
    with wave.open(raw, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(s, -1, 1) * 32767).astype(np.int16).tobytes())
    r = 2 ** (st / 12)
    extra = ",vibrato=f=7:d=0.12" if q == "Nico" else ""   # temblor nervioso
    af = (f"asetrate={sr}*{r:.4f},aresample=44100,atempo={1 / r:.4f}" if st else "aresample=44100") + extra + \
         ",silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,highpass=f=70,acompressor=threshold=-18dB:ratio=3,loudnorm=I=-16"
    out = f"audio/voces/v{int(l['id']):02}.wav"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-af", af, "-ar", "44100", "-ac", "1", out], check=True)
    w = wave.open(out); print(f"{out} {q:5} {w.getnframes() / 44100:5.2f}s  {txt}")
