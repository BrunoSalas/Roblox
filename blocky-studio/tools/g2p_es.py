"""Spanish (Latin American) text -> espeak-ng es-419 style phonemes for Piper, without espeak.
Rule based: seseo, b/d/g stops after a pause, m/n, (l for d) and fricatives elsewhere, trilled r at word start and
after n/l/s, stress by the written-accent rules with ˈ before the stressed vowel, unstressed function words."""
import re, unicodedata

OVERRIDE = {  # words the rules get wrong (English loans, sound words)
    "checkpoint": "tʃˈekpoint", "respawn": "respˈon", "ding": "dˈin", "crack": "kɾˈak", "pop": "pˈop",
    "max": "mˈaks", "roblox": "rˈoβloks",
}
UNSTRESSED = set("el la los las lo le les de del en y e o u a al que se me te nos mi mis tu tus su sus con por para sin un "
                 "ni si pero como cuando donde".split())
ACC = {"á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u"}
STRONG = set("aeo")

def nuclei(w):
    """indices of the vowel letters that carry each syllable nucleus (diphthongs merged)."""
    out, i = [], 0
    vow = lambda c: c in "aeiouáéíóúü"
    while i < len(w):
        if not vow(w[i]) or (w[i] == "u" and i > 0 and w[i - 1] in "qg" and i + 1 < len(w) and w[i + 1] in "eiéí"):
            i += 1; continue
        j = i
        while j + 1 < len(w) and vow(w[j + 1]): j += 1
        grp = list(range(i, j + 1))
        # split the group into nuclei: strong-strong splits, accented í/ú stand alone
        cur = [grp[0]]; groups = []
        for k in grp[1:]:
            a, b = w[cur[-1]], w[k]
            weak = lambda c: c in "iuü"
            if (a in "aeoáéó" and b in "aeoáéó") or a in "íú" or b in "íú":
                groups.append(cur); cur = [k]
            else:
                cur.append(k)
        groups.append(cur)
        for g in groups:  # nucleus = the strong or accented vowel, else the second weak one
            best = next((k for k in g if w[k] in "áéíóú"), None)
            if best is None: best = next((k for k in g if w[k] in "aeo"), g[-1])
            out.append(best)
        i = j + 1
    return out

def stressed_index(w):
    n = nuclei(w)
    if not n: return None
    acc = [k for k in n if w[k] in "áéíóú"]
    if acc: return acc[0]
    if len(n) == 1: return n[0]
    return n[-2] if w[-1] in "aeiouns" else n[-1]

def word(w, prev_end):
    """prev_end: 'pause', 'nasal', 'l', or 'other' (what came right before this word)."""
    w = w.lower()
    if w in OVERRIDE: return OVERRIDE[w]
    if re.fullmatch(r"y", w): return "i"
    st = None if w in UNSTRESSED else stressed_index(w)
    out, i = [], 0
    before = prev_end
    def emit(p, kind="other"):
        nonlocal before
        out.append(p); before = kind
    while i < len(w):
        c = w[i]; nx = w[i + 1] if i + 1 < len(w) else "#"; nx2 = w[i + 2] if i + 2 < len(w) else "#"
        mark = "ˈ" if i == st else ""
        if c in "aeoáéó": emit(mark + ACC.get(c, c), "vowel")
        elif c in "iuí ú".replace(" ", ""):
            base = ACC.get(c, c)
            nucleus = (i == st) or (i in nuclei(w))
            if nucleus: emit(mark + base, "vowel")
            else: emit("j" if base == "i" else "w", "vowel")
        elif c == "ü": emit("w", "vowel")
        elif c == "y":
            if i == len(w) - 1: emit("i", "vowel")
            else: emit("ʝ")
        elif c == "h": pass
        elif c in "bv": emit("b" if before in ("pause", "nasal") else "β")
        elif c == "d": emit("d" if before in ("pause", "nasal", "l") else "ð")
        elif c == "g":
            if nx in "eiéí": emit("x")
            else:
                emit("ɡ" if before in ("pause", "nasal") else "ɣ")
                if nx == "u" and nx2 in "eiéí": i += 1
        elif c == "c":
            if nx == "h": emit("tʃ"); i += 1
            elif nx in "eiéí": emit("s")
            else: emit("k")
        elif c == "q": emit("k"); i += 1 if nx == "u" else 0
        elif c == "z": emit("s")
        elif c == "j": emit("x")
        elif c == "ñ": emit("ɲ", "nasal")
        elif c == "l":
            if nx == "l": emit("ʝ"); i += 1
            else: emit("l", "l")
        elif c == "r":
            if nx == "r": emit("r"); i += 1
            elif i == 0 or before in ("nasal", "l", "s"): emit("r")
            else: emit("ɾ")
        elif c == "n": emit("m" if nx in "bpmv" else "n", "nasal")
        elif c == "m": emit("m", "nasal")
        elif c == "s": emit("s", "s")
        elif c == "x":
            emit("ks")
            if nx == "c" and nx2 in "eiéí": i += 1  # excepto: ks + e, not ks + s
        elif c in "ptfk": emit(c)
        elif c == "w": emit("w")
        i += 1
    return "".join(out)

def sentence(text):
    """phonemes for one sentence; keeps , . ! ? as Piper tokens."""
    text = text.replace("¡", "").replace("¿", "").replace("“", "").replace("”", "").replace('"', "").replace("…", ".")
    toks = re.findall(r"[\wáéíóúüñÁÉÍÓÚÜÑ']+|[,.!?;:]", text)
    out, prev = [], "pause"
    for t in toks:
        if re.fullmatch(r"[,.!?;:]", t):
            if out: out[-1] += t
            prev = "pause"; continue
        p = word(t, prev)
        if out and out[-1].endswith("n") and t.lower()[0] in "bpmv": out[-1] = out[-1][:-1] + "m"  # un poco -> um poco
        out.append(p)
        last = t.lower()[-1]
        prev = "nasal" if last in "nm" else ("l" if last == "l" else ("s" if last == "s" else "other"))
    return " ".join(out)

if __name__ == "__main__":
    for s in ["Bueno. Un poquito. Menos fácil.", "¡Suscríbete para ver más!", "Valió la pena.", "Dígas nada.",
              "Cada lunes, un camión rojo cruza el agua en una barcaza.", "La Abuela Tuca siempre dice una cosa.",
              "Me caigo de pie, que es más difícil.", "Ahí lo entendí.", "La cinta también se rompió.", "Hoy guerra güera."]:
        print(s, "->", sentence(s))
