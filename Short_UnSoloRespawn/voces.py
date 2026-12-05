# Voces de Max (Piper es_MX-claude-high) para "Un solo respawn"
import wave, io, sys, numpy as np
from piper import PiperVoice, SynthesisConfig
MOD = sys.argv[1]  # ruta a es_MX-claude-high.onnx
SOLO = {int(a) for a in sys.argv[2:]}  # opcional: ids a regenerar
LINEAS = [
 (1, "En este pueblo, todos nacen con un solo respawn.", 0.92),
 (2, "Yo tengo infinitos.", 0.95),
 (3, "Aquí cada vecino lleva su número en la cabeza: un uno.", 0.9),
 (4, "Por eso nadie corre, nadie salta, y el trampolín del parque está cerrado desde siempre.", 0.88),
 (5, "La Abuela Tuca usa tres cascos. El Cartero reparte a dos por hora.", 0.9),
 (6, "Y a mí, que me caigo veinte veces al día, me miran como si hiciera trampa.", 0.88),
 (7, "¡Respawn y otra vez!... y nadie aplaude.", 0.95),
 (8, "Hasta que un día, el Alcalde organiza la fiesta del pueblo en el puente viejo.", 0.9),
 (9, "Todos celebran. Solo yo escucho que cruje.", 0.92),
 (10, "¡Crac! Se rompe. Todos quedan colgando. Si caen, se acabó su único respawn.", 0.9),
 (11, "Corro al trampolín... me tropiezo, me desarmo.", 0.92),
 (12, "¡Respawn y otra vez!", 0.95),
 (13, "Lo empujo justo debajo. Uno a uno, se sueltan... y rebotan.", 0.92),
 (14, "Esa noche, el pueblo con un solo respawn... saltó por primera vez.", 0.92),
 (15, "Pero esta mañana, mi número dice... uno.", 0.95),
 (16, "¿Qué harías tú con un solo respawn?", 0.95),
 (17, "¡Suscríbete para ver más!", 0.95),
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
