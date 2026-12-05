"""Voces de "Everybody goes out partying… except me" con Kokoro TTS (local). uso: python3 voces.py [ids...]"""
import json, subprocess, wave, sys
import numpy as np
from kokoro_onnx import Kokoro
K = Kokoro("/tmp/kok/kokoro-v1.0.onnx", "/tmp/kok/voices-v1.0.bin")
VOCES = {"Max": ("em_alex", 0.95, -1.0), "Leo": ("em_santa", 0.95, -1.5)}
GRUPO = [("em_alex", 1.0, 2.0), ("em_santa", 1.05, 0.0), ("ef_dora", 1.0, 0.0), ("ef_dora", 1.08, 3.0), ("em_alex", 0.97, -3.0)]
SOLO = set(sys.argv[1:])
def tts(txt, voz, vel):
    partes = []
    for k, trozo in enumerate(txt.split("|")):
        s, sr = K.create(trozo.strip(), voice=voz, speed=vel, lang="es")
        nz = np.nonzero(np.abs(s) > 0.01)[0]; s = s[max(0, nz[0] - 800): nz[-1] + 1600] if len(nz) else s
        if k: partes.append(np.zeros(int(sr * 0.32)))
        partes.append(s)
    return np.concatenate(partes), sr
def guardar(s, sr, st, out):
    raw = "/tmp/kraw.wav"
    with wave.open(raw, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(s, -1, 1) * 32767).astype(np.int16).tobytes())
    r = 2 ** (st / 12)
    af = (f"asetrate={sr}*{r:.4f},aresample=44100,atempo={1 / r:.4f}," if st else "aresample=44100,") + \
         "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,highpass=f=70,acompressor=threshold=-18dB:ratio=3,loudnorm=I=-16"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-af", af, "-ar", "44100", "-ac", "1", out], check=True)
for l in json.load(open("guion.json"))["lineas"]:
    q, key, txt = l["quien"], str(l["id"]), l.get("tts", l["texto"])
    if SOLO and key not in SOLO: continue
    out = f"audio/voces/v{int(l['id']):02}.wav"
    if q == "Vecinos":
        capas = []
        for i, (voz, vel, st) in enumerate(GRUPO):
            s, sr = tts("¡Sorpresa!", voz, vel)
            guardar(s, sr, st, f"/tmp/g{i}.wav")
            w = wave.open(f"/tmp/g{i}.wav"); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
            capas.append(np.concatenate([np.zeros(int(44100 * 0.03 * i)), x]))
        n = max(len(c) for c in capas); m = sum(np.pad(c, (0, n - len(c))) for c in capas); m = m / np.abs(m).max() * 0.9
        with wave.open(out, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(44100); w.writeframes((m * 32767).astype(np.int16).tobytes())
    else:
        voz, vel, st = VOCES[q]; vel = l.get("vel", vel)
        s, sr = tts(txt, voz, vel); guardar(s, sr, st, out)
    w = wave.open(out); print(f"{out} {q:7} {w.getnframes() / 44100:5.2f}s  {txt}")
