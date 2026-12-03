# Voces (Piper es_MX-claude-high) para "No te rías en la biblioteca"
# uso: python voces.py audio/es_MX-claude-high.onnx
import wave, io, sys, numpy as np
from piper import PiperVoice, SynthesisConfig
MOD = sys.argv[1]
# id, texto, length_scale, tono (>1 = más agudo)
LINEAS = [
 (1, "¡Ja, ja, ja, ja, ja, ja!", 0.85, 1.08),   # Max explota de risa
 (2, "¡Achú!", 0.9, 1.30),                        # la bibliotecaria
 (3, "¡Suscríbete para ver más!", 0.95, 1.06),    # llamado final
]
V = PiperVoice.load(MOD); SR = 44100
for i, tx, esc, tono in LINEAS:
    b = io.BytesIO()
    with wave.open(b, "wb") as w: V.synthesize_wav(tx, w, syn_config=SynthesisConfig(length_scale=esc))
    b.seek(0); w = wave.open(b); sr = w.getframerate()
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    idx = np.where(np.abs(x) > 0.02)[0]; x = x[max(0, idx[0]-int(.02*sr)): idx[-1]+int(.06*sr)]
    n = int(len(x) * SR / sr / tono); x = np.interp(np.linspace(0, len(x)-1, n), np.arange(len(x)), x)
    x = x / np.abs(x).max() * 0.85
    with wave.open(f"audio/voces/v{i:02}.wav", "wb") as o:
        o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes((x*32767).astype(np.int16).tobytes())
    print(f"v{i:02} {len(x)/SR:5.2f}s {tx}")
