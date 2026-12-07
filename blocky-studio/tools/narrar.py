"""Narration for a blocky-studio project with Max's Piper voice (es_MX-claude-high), without espeak.
usage: python narrar.py <model.onnx> <script.txt> <narration.wav> <words.json>
Each sentence is synthesised on its own and joined with short pauses. Word times come from the voice itself:
the onset of word k is where the synthesis of the sentence's first k words ends (durations are deterministic, noise_w 0),
so words.json needs no speech recogniser. Same post-processing as the series' earlier shorts: pitch x1.06, peak 0.85."""
import sys, re, json, wave
import numpy as np, onnxruntime as ort
from g2p_es import sentence

MODEL, SCRIPT, OUT, WORDS = sys.argv[1:5]
LS = float(__import__("os").environ.get("LS", "0.95"))  # length_scale (lower = faster); the series used 0.88 to 0.95
TONO = 1.06          # pitch / speed up by resampling, as in voces.py of earlier shorts
SR, OSR = 22050, 44100
PAUSE, PARA, COMMA = 0.30, 0.42, 0.16   # between sentences / paragraphs / clauses (seconds)

cfg = json.load(open(MODEL + ".json", encoding="utf-8")); M = cfg["phoneme_id_map"]
S = ort.InferenceSession(MODEL, providers=["CPUExecutionProvider"])

def ids(ph):
    out = M["^"] + M["_"]
    for c in ph:
        if c not in M: raise SystemExit(f"phoneme {c!r} not in the voice ({ph})")
        out += M[c] + M["_"]
    return out + M["$"]

def synth(ph):
    x = np.array([ids(ph)], dtype=np.int64)
    a = S.run(None, {"input": x, "input_lengths": np.array([x.shape[1]], dtype=np.int64),
                     "scales": np.array([0.667, LS, 0.0], dtype=np.float32)})[0].squeeze().astype(float)
    return a

def speech_bounds(a, rel=0.03):
    idx = np.where(np.abs(a) > rel * np.abs(a).max())[0]  # about -30 dB under the peak: keeps quiet s and f
    return (idx[0], idx[-1]) if len(idx) else (0, len(a) - 1)

text = open(SCRIPT, encoding="utf-8").read()
paras = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip()]
audio, words, t = [np.zeros(int(0.15 * SR))], [], 0.15
for pi, para in enumerate(paras):
    toks = para.split()
    sents, cur = [], []
    for w in toks:
        cur.append(w)
        if re.search(r"[.!?…][\"'”»)]*$", w): sents.append(cur); cur = []
    if cur: sents.append(cur)
    for si, sw in enumerate(sents):
        # a sentence is spoken clause by clause (split at , ; :) so no pause sits inside a synthesis: word onsets
        # are then where the synthesis of the clause's first k words ends
        clauses, cur = [], []
        for w in sw:
            cur.append(w)
            if w.endswith((",", ";", ":")): clauses.append(cur); cur = []
        if cur: clauses.append(cur)
        for ci, cw in enumerate(clauses):
            full = synth(sentence(" ".join(cw)))
            s0, s1 = speech_bounds(full)
            s0 = max(0, s0 - int(0.02 * SR)); s1 = min(len(full), s1 + int(0.05 * SR))
            seg = full[s0:s1]; dur = len(seg) / SR
            onsets = [0.0]
            for k in range(1, len(cw)):
                pre = synth(sentence(" ".join(cw[:k])))
                onsets.append(min(dur - 0.1, max(onsets[-1] + 0.05, (speech_bounds(pre)[1] - s0) / SR)))
            for k, w in enumerate(cw):
                end = onsets[k + 1] if k + 1 < len(cw) else dur - 0.05
                words.append({"w": w, "t": t + onsets[k], "end": t + max(onsets[k] + 0.05, end)})
            audio.append(seg); t += dur
            if ci < len(clauses) - 1: audio.append(np.zeros(int(COMMA * SR))); t += COMMA
        gap = PARA if si == len(sents) - 1 else PAUSE
        if pi == len(paras) - 1 and si == len(sents) - 1: gap = 0.5
        audio.append(np.zeros(int(gap * SR))); t += gap
        print(f"{t:6.2f}s  {' '.join(sw)}", flush=True)

a = np.concatenate(audio)
n = int(len(a) * OSR / SR / TONO)
a = np.interp(np.linspace(0, len(a) - 1, n), np.arange(len(a)), a)
a = a / np.abs(a).max() * 0.85
with wave.open(OUT, "wb") as o:
    o.setnchannels(1); o.setsampwidth(2); o.setframerate(OSR); o.writeframes((a * 32767).astype(np.int16).tobytes())
for w in words: w["t"] = round(w["t"] / TONO, 3); w["end"] = round(w["end"] / TONO, 3)
speech_end = round(words[-1]["end"] + 0.04, 3)
json.dump({"speech_end": speech_end, "words": words}, open(WORDS, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print(f"{len(words)} words, {len(a) / OSR:.1f} s of audio, speech ends at {speech_end:.2f} s -> {OUT}, {WORDS}")
