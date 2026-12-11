"""Voces del short AFK con Kokoro. uso: python3 voces.py [ids...]"""
import json, subprocess, wave, sys, os
import numpy as np
from kokoro_onnx import Kokoro
K = Kokoro("/mnt/user-data/uploads/voces_kokoro/kokoro-v1.0.onnx", "/mnt/user-data/uploads/voces_kokoro/voices-v1.0.bin")
VOCES = {"Max": ("em_alex", 0.95, -1.0), "Leo": ("em_santa", 0.98, -1.5)}
SOLO = set(sys.argv[1:])
def tts(txt, voz, vel):
    partes = []
    for k, trozo in enumerate(txt.split("|")):
        s, sr = K.create(trozo.strip(), voice=voz, speed=vel, lang="es")
        nz = np.nonzero(np.abs(s) > 0.01)[0]; s = s[max(0, nz[0] - 800): nz[-1] + 1600] if len(nz) else s
        if k: partes.append(np.zeros(int(sr * 0.28)))
        partes.append(s)
    return np.concatenate(partes), sr
def guardar(s, sr, st, out):
    raw = "/tmp/kraw.wav"
    with wave.open(raw, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(s, -1, 1) * 32767).astype(np.int16).tobytes())
    r = 2 ** (st / 12)
    af = (f"asetrate={sr}*{r:.4f},aresample=44100,atempo={1 / r:.4f}," if st else "aresample=44100,") + \
         "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,highpass=f=70,acompressor=threshold=-18dB:ratio=3,loudnorm=I=-16"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-af", af, "-ar", "44100", "-ac", "1", out], check=True)
for l in json.load(open("guion.json", encoding="utf8"))["lineas"]:
    q, key, txt = l["quien"], str(l["id"]), l.get("tts", l["texto"])
    if SOLO and key not in SOLO: continue
    out = f"audio/voces/v{int(l['id']):02}.wav"
    voz, vel, st = VOCES[q]; vel = l.get("vel", vel)
    fx = l.get("fx")
    if fx == "robot": vel, st = 0.82, -3.0
    if fx == "susurro": vel = 0.82
    s, sr = tts(txt, voz, vel); guardar(s, sr, st, out)
    if fx == "robot":
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", out, "-af", "tremolo=f=28:d=0.35,aphaser=type=t:speed=2,loudnorm=I=-16", "-ar", "44100", "-ac", "1", out + ".tmp.wav"], check=True); os.replace(out + ".tmp.wav", out)
    if fx == "susurro":
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", out, "-af", "highpass=f=300,lowpass=f=6000,volume=-5dB", "-ar", "44100", "-ac", "1", out + ".tmp.wav"], check=True); os.replace(out + ".tmp.wav", out)
    w = wave.open(out); print(f"v{int(key):02} {q:4} {w.getnframes() / 44100:5.2f}s hueco {l['fin']-l['inicio']:.1f}  {txt}")
