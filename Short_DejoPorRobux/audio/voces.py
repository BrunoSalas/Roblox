# Voces en español (Piper) para "Me dejó por uno con Robux"
import wave, io, json, os, numpy as np
from piper import PiperVoice, SynthesisConfig
M = os.environ.get("PIPER_ES", "/home/claude/voces_dl/")
VOCES = {  # personaje: (modelo, speaker, velocidad, tono)
    "MAX": ("vits-piper-es_MX-claude-high/es_MX-claude-high", None, 0.95, 1.0),
    "BRA": ("vits-piper-es_MX-ald-medium/es_MX-ald-medium", None, 1.05, 0.92),
    "LUN": ("vits-piper-es_AR-daniela-high/es_AR-daniela-high", None, 1.0, 1.0),
    "SOF": ("vits-piper-es_ES-sharvard-medium/es_ES-sharvard-medium", 1, 0.95, 1.06),
    "NAR": ("vits-piper-es_ES-davefx-medium/es_ES-davefx-medium", None, 1.0, 1.0),
}
LINEAS = [  # (id, quien, inicio, texto, max_dur)
    (1, "MAX", 0.2, "¡Hoy le pido que sea mi novia!", 2.4),
    (2, "MAX", 4.4, "¿Luna?", 0.8),
    (3, "BRA", 5.7, "¿Y este quién es?", 1.4),
    (4, "LUN", 8.3, "Lo siento, Max... él tiene casa de tres pisos, y Lamborghini.", 3.7),
    (5, "BRA", 12.3, "Tres pisos, bro.", 1.3),
    (6, "MAX", 17.7, "¡Respawn y otra vez!", 1.6),
    (7, "SOF", 26.5, "Invita la casa. ¡Tú puedes!", 1.8),
    (8, "MAX", 28.6, "Gracias, Sofi.", 1.1),
    (9, "LUN", 35.9, "Max... ¿siempre fuiste tan guapo?", 2.4),
    (10, "MAX", 44.6, "Estuviste conmigo desde el día uno.", 2.1),
    (11, "SOF", 43.5, "¿Para mí?", 1.0),
    (12, "BRA", 51.5, "¿Por qué no prende?", 1.4),
    (13, "NAR", 55.3, "¿Luna merecía una segunda oportunidad?", 2.4),
    (14, "NAR", 58.0, "¡Suscríbete para más!", 1.6),
]
cache = {}; SR = 44100
def sint(q, tx, esc):
    mod, spk, vel, tono = VOCES[q]
    if mod not in cache: cache[mod] = PiperVoice.load(M + mod + ".onnx")
    b = io.BytesIO()
    with wave.open(b, "wb") as w:
        cache[mod].synthesize_wav(tx, w, syn_config=SynthesisConfig(speaker_id=spk, length_scale=vel * esc))
    b.seek(0); w = wave.open(b); sr = w.getframerate()
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    idx = np.where(np.abs(x) > 0.02)[0]
    x = x[max(0, idx[0] - int(0.02 * sr)): idx[-1] + int(0.06 * sr)]
    n = int(len(x) * SR / sr / tono)  # tono>1 = más agudo (y algo más rápido)
    return np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x)
os.makedirs("voces", exist_ok=True); info = []
for i, q, t0, tx, md in LINEAS:
    esc = 1.0
    for _ in range(6):
        x = sint(q, tx, esc)
        if len(x) / SR <= md: break
        esc *= max(0.75, md / (len(x) / SR) * 0.98)
    x = x / max(1e-6, np.abs(x).max()) * 0.9
    with wave.open(f"voces/v{i:02}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
    info.append(dict(id=i, quien=q, t0=t0, dur=round(len(x) / SR, 2), max=md, texto=tx))
for r in info: print(r, "LARGO" if r["dur"] > r["max"] + 0.05 else "")
json.dump(info, open("voces.json", "w"), indent=0, ensure_ascii=False)
