"""Voces de "Max has no brakes" con Kokoro TTS. uso: python3 voces.py [ids...]
Max: em_alex (-1 st, igual que en los shorts anteriores). Leo: em_santa +1 st, relajado."""
import json, subprocess, wave, sys, os
import numpy as np
from kokoro_onnx import Kokoro
KD = os.environ.get("KOKORO", "/mnt/user-data/uploads/voces_kokoro")
K = Kokoro(f"{KD}/kokoro-v1.0.onnx", f"{KD}/voices-v1.0.bin")
VOCES = {"Max": ("em_alex", 0.98, -1.0), "Leo": ("em_santa", 1.0, 1.0)}
SOLO = set(sys.argv[1:])
os.makedirs("audio/voces", exist_ok=True)
def tts(txt, voz, vel, pausa):
    partes = []
    for k, trozo in enumerate(txt.split("|")):
        s, sr = K.create(trozo.strip(), voice=voz, speed=vel, lang="es")
        nz = np.nonzero(np.abs(s) > 0.01)[0]; s = s[max(0, nz[0] - 800): nz[-1] + 1600] if len(nz) else s
        if k: partes.append(np.zeros(int(sr * pausa)))
        partes.append(s)
    return np.concatenate(partes), sr
def guardar(s, sr, st, out):
    raw = "/tmp/kraw.wav"
    with wave.open(raw, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(s, -1, 1) * 32767).astype(np.int16).tobytes())
    r = 2 ** (st / 12)
    af = (f"asetrate={sr}*{r:.4f},aresample=44100,atempo={1 / r:.4f}," if st else "aresample=44100,")
    af += "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,highpass=f=70,"
    af += "acompressor=threshold=-18dB:ratio=3,loudnorm=I=-16"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-af", af, "-ar", "44100", "-ac", "1", out], check=True)
for l in json.load(open("guion.json", encoding="utf8"))["lineas"]:
    q, key, txt = l["quien"], str(l["id"]), l.get("tts", l["texto"])
    if SOLO and key not in SOLO: continue
    out = f"audio/voces/v{int(l['id']):02}.wav"
    voz, vel, st = VOCES[q]; vel = l.get("vel", vel)
    s, sr = tts(txt, voz, vel, 0.24)
    guardar(s, sr, st, out)
    w = wave.open(out); print(f"v{int(key):02} {q:5} {w.getnframes() / 44100:5.2f}s  {txt}")
