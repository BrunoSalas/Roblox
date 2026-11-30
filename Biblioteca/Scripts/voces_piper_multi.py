import wave, io, json, numpy as np
from piper import PiperVoice, SynthesisConfig
M = "modelos/"
VOCES = {  # personaje: (modelo, speaker, velocidad)
    "NAR": ("ryan-medium/en-us-ryan-medium", None, 0.95),
    "MIA": ("lessac-medium/en-us-lessac-medium", None, 0.9),
    "MAX": ("libritts-high/en-us-libritts-high", 135, 0.9),
    "PAN": ("libritts-high/en-us-libritts-high", 495, 0.85),
    "RIC": ("libritts-high/en-us-libritts-high", 342, 1.0),
    "KEV": ("libritts-high/en-us-libritts-high", 288, 0.85),
    "PIX": ("libritts-high/en-us-libritts-high", 666, 0.8),
    "LEO": ("libritts-high/en-us-libritts-high", 90, 0.95),
}
LINEAS = [  # (id, quien, inicio, texto, max_dur)
    (1, "NAR", 0.15, "Types of players, on a first date!", 2.7),
    (2, "NAR", 3.0, "Number one. The cheapskate.", 1.9),
    (3, "PAN", 5.0, "Oh, the bill? Let me just che", 1.25),
    (4, "NAR", 6.7, "His wifi died. Right now.", 1.7),
    (5, "MIA", 8.55, "Seriously?", 1.2),
    (6, "NAR", 10.0, "Number two. The show-off.", 1.9),
    (7, "RIC", 14.85, "Bring me the most expensive thing!", 1.9),
    (8, "MAX", 16.1, "One Robux.", 0.8),
    (9, "RIC", 16.95, "This is going on my story.", 1.05),
    (10, "NAR", 18.0, "Number three. The jealous one.", 1.9),
    (11, "MIA", 18.95, "Thank you!", 0.9),
    (12, "MAX", 24.3, "Aaah!", 0.6),
    (13, "KEV", 24.95, "Why did you wave at her, huh?!", 1.5),
    (14, "MAX", 26.45, "I just work here!", 0.95),
    (15, "NAR", 27.0, "Number four. The gamer.", 1.6),
    (16, "MIA", 28.6, "Hello? Are you even listening?", 1.9),
    (17, "MIA", 30.6, "Okay. I'm leaving.", 1.1),
    (18, "PIX", 33.85, "G G! Too easy!", 1.3),
    (19, "PIX", 36.15, "Wait. Where did she go?", 0.95),
    (20, "NAR", 37.0, "Number five. The real one.", 1.8),
    (21, "LEO", 38.85, "These are for you.", 1.0),
    (22, "MIA", 40.0, "Aww, they're beautiful!", 1.4),
    (23, "MAX", 46.1, "Thanks for the tip!", 1.1),
    (24, "LEO", 50.85, "Whoa!", 0.6),
    (25, "MIA", 51.75, "Are you okay?", 0.95),
    (26, "LEO", 52.85, "Best date ever.", 1.1),
    (27, "NAR", 55.45, "Bonus. The rejects came back. Together.", 2.3),
    (28, "NAR", 57.9, "Wifi died. For all of them.", 1.05),
    (29, "MAX", 58.95, "I quit.", 0.7),
    (30, "NAR", 60.45, "Which one are you?", 1.4),
]
cache = {}
SR = 44100
def sint(quien, texto, esc):
    mod, spk, vel = VOCES[quien]
    if mod not in cache: cache[mod] = PiperVoice.load(M + mod + ".onnx")
    b = io.BytesIO()
    with wave.open(b, "wb") as w:
        cache[mod].synthesize_wav(texto, w, syn_config=SynthesisConfig(speaker_id=spk, length_scale=vel * esc))
    b.seek(0); w = wave.open(b); sr = w.getframerate()
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    # recortar silencios
    idx = np.where(np.abs(x) > 0.02)[0]
    x = x[max(0, idx[0] - int(0.02 * sr)): idx[-1] + int(0.06 * sr)]
    n = int(len(x) * SR / sr)
    return np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x)
import os; os.makedirs("clips", exist_ok=True)
info = []
for i, q, t0, tx, md in LINEAS:
    esc = 1.0
    for _ in range(6):
        x = sint(q, tx, esc)
        if len(x) / SR <= md or i == 3: break
        esc *= max(0.75, md / (len(x) / SR) * 0.98)
    if i == 3:  # Pancho se corta por el lag
        x = x[: int(md * SR)]; x[-200:] *= np.linspace(1, 0, 200)
    if q == "PIX":  # Pixel un poco más agudo (más rápido = más agudo)
        n = int(len(x) / 1.12); x = np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x)
    x = x / max(1e-6, np.abs(x).max()) * 0.9
    with wave.open(f"clips/v{i:02}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
    info.append((i, q, t0, round(len(x) / SR, 2), md, tx))
for r in info: print(r, "LARGO" if r[3] > r[4] + 0.05 else "")
json.dump([dict(id=i, quien=q, t0=t0, dur=d, texto=tx) for i, q, t0, d, md, tx in info], open("voces.json", "w"), indent=0)
