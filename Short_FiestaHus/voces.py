# Voces de Max (Piper es_MX-claude-high) para "Todos de fiesta... menos yo"
# uso: python voces.py <ruta a es_MX-claude-high.onnx> [ids...]
import wave, io, sys, json, numpy as np
from piper import PiperVoice, SynthesisConfig
MOD = sys.argv[1]; SOLO = {int(a) for a in sys.argv[2:]}
G = json.load(open("guion.json", encoding="utf8"))
ESC = {3: 1.05, 4: 1.0, 6: 1.15, 8: 0.85, 9: 0.82, 10: 0.78, 11: 0.9, 13: 1.1}  # ritmo por línea
V = PiperVoice.load(MOD); SR = 44100; TONO = 1.06
for L in G["lineas"]:
    i, tx, mx = L["id"], L["texto"], L["max"]
    if SOLO and i not in SOLO: continue
    esc = ESC.get(i, 0.92)
    for _ in range(6):
        b = io.BytesIO()
        with wave.open(b, "wb") as w: V.synthesize_wav(tx, w, syn_config=SynthesisConfig(length_scale=esc))
        b.seek(0); w = wave.open(b); sr = w.getframerate()
        x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
        idx = np.where(np.abs(x) > 0.02)[0]; x = x[max(0, idx[0]-int(.02*sr)): idx[-1]+int(.06*sr)]
        n = int(len(x) * SR / sr / TONO); x = np.interp(np.linspace(0, len(x)-1, n), np.arange(len(x)), x)
        if len(x) / SR <= mx: break
        esc *= max(0.75, mx / (len(x) / SR) * 0.98)
    x = x / np.abs(x).max() * 0.85
    with wave.open(f"audio/voces/v{i:02}.wav", "wb") as o:
        o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes((x*32767).astype(np.int16).tobytes())
    print(f"v{i:02} {L['inicio']:5.1f} {len(x)/SR:5.2f}s (max {mx}) {tx}")
