# Voces de Max (Piper es_MX-claude-high) para "Night 2 of 99"
import wave, io, sys, numpy as np
from piper import PiperVoice, SynthesisConfig
MOD = sys.argv[1]  # ruta a es_MX-claude-high.onnx
SOLO = {int(a) for a in sys.argv[2:]}  # opcional: ids a regenerar
LINEAS = [
 (1, "Regla del bosque: si el fuego se apaga... vienen ellos.", 0.95),
 (2, "Solo necesito leña. Fácil.", 1.0),
 (3, "Pancho, tú vigila el fuego. ¿Trato?", 0.95),
 (4, "¿Pancho? Dime que esos ojos son tuyos.", 0.95),
 (5, "¡Respawn y otra vez!", 0.95),
 (6, "Ok... tú eres el genio.", 1.0),
 (7, "¡Suscríbete para la próxima noche!", 0.95),
]
V = PiperVoice.load(MOD); SR = 44100; TONO = 1.06
for i, tx, esc in LINEAS:
    if SOLO and i not in SOLO: continue
    b = io.BytesIO()
    with wave.open(b, "wb") as w: V.synthesize_wav(tx, w, syn_config=SynthesisConfig(length_scale=esc))
    b.seek(0); w = wave.open(b); sr = w.getframerate()
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    idx = np.where(np.abs(x) > 0.02)[0]; x = x[max(0, idx[0]-int(.02*sr)): idx[-1]+int(.06*sr)]
    n = int(len(x) * SR / sr / TONO); x = np.interp(np.linspace(0, len(x)-1, n), np.arange(len(x)), x)
    x = x / np.abs(x).max() * 0.85
    with wave.open(f"audio/voces/v{i:02}.wav", "wb") as o:
        o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes((x*32767).astype(np.int16).tobytes())
    print(f"v{i:02} {len(x)/SR:5.2f}s {tx}")
