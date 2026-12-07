"""Writes story.json for "The Red Truck Brings Rules" (Max - Roblox Universe). One line per shot, with the word it starts on.
usage: python projects/camion-rojo/make_story.py   (run from the studio folder)"""
import json, os, math, random

HERE = os.path.dirname(os.path.abspath(__file__))
W = json.load(open(os.path.join(HERE, "words.json"), encoding="utf-8"))["words"]
fr = lambda i: round(W[i]["t"] * 30)
shots = []
CUE = [0]
loc = lambda w: fr(w) - fr(CUE[0])          # a word's local frame inside the current shot
def at(c):
    """sets the current shot's cue BEFORE the other arguments of S(...) are evaluated (Python evaluates left to right)"""
    CUE[0] = c; return c

# ================================================================ looks
BLUE_SKY = {"top": "#4f86d8", "horizon": "#b4d2f4", "gradientHeight": 0.5, "haze": "#e2edf9", "hazeHeight": 0.06, "cloudLight": "#ffffff", "cloudDark": "#aebcd8", "cloudCover": 0.36, "cloudScale": 1.3, "cloudSeed": 5}
DAY_POST = {"toneMapping": "none", "exposure": 1.0, "bloom": {"strength": 0.3, "radius": 0.6, "threshold": 0.92}, "ao": {"radius": 1.2, "intensity": 1.0}, "grade": {"saturation": 1.08, "contrast": 1.02, "lift": [0, 0, 0], "gain": [1, 1, 1], "gamma": 1, "vignette": 0}}
FOG = {"sky": BLUE_SKY, "fog": {"color": "#cfdcf2", "density": 0.004}, "post": DAY_POST,
       "lights": {"hemi": {"sky": "#dfe6ff", "ground": "#9a948c", "intensity": 0.95}, "key": {"color": "#fff0d8", "intensity": 3.2, "from": [0.55, 0.62, 0.6], "shadow": True}}}
DUSK = {"sky": {"top": "#7f5f96", "horizon": "#e8a0a0", "gradientHeight": 0.55, "haze": "#eab0a8", "hazeHeight": 0.06, "cloudLight": "#f6c8c0", "cloudDark": "#8f6488", "cloudCover": 0.5, "cloudScale": 1.2, "cloudSeed": 4},
        "fog": {"color": "#d8a8b0", "density": 0.004},
        "lights": {"hemi": {"sky": "#c79ab4", "ground": "#4a2a30", "intensity": 1.0}, "key": {"color": "#ffc4a4", "intensity": 2.2, "from": [0.4, 0.5, 0.8], "shadow": True}}}
NIGHT_POST = {"toneMapping": "none", "exposure": 1, "bloom": {"strength": 0.36, "radius": 0.8, "threshold": 0.92}, "ao": {"radius": 1.5, "intensity": 1}, "grade": {"saturation": 1.02, "contrast": 1.0, "lift": [0, 0, 0], "gain": [1.0, 0.98, 0.96], "gamma": 1, "vignette": 0}}
NIGHT_SKY = {"top": "#0e1430", "horizon": "#3a3466", "gradientHeight": 0.5, "haze": "#2a2850", "hazeHeight": 0.06, "cloudLight": "#4a4a78", "cloudDark": "#1a1a34", "cloudCover": 0.3, "cloudScale": 1.3, "cloudSeed": 7}
NIGHT_L = {"post": NIGHT_POST, "sky": NIGHT_SKY, "fog": {"color": "#1e2040", "density": 0.0045}, "lights": {"hemi": {"sky": "#7078a8", "ground": "#20202c", "intensity": 1.5}, "key": {"color": "#e4e6ff", "intensity": 2.4, "from": [0.35, 0.6, 0.8], "shadow": True}}}
LATE_POST = {"toneMapping": "none", "exposure": 0.85, "bloom": {"strength": 0.25, "radius": 0.6, "threshold": 0.95}, "ao": {"radius": 1.2, "intensity": 1.0}, "grade": {"saturation": 1.05, "contrast": 1.0, "lift": [0, 0, 0], "gain": [1.03, 0.99, 0.94], "gamma": 1, "vignette": 0}}
LATE = {"sky": {**BLUE_SKY, "top": "#6a8ac8", "horizon": "#f0c8a0", "cloudLight": "#ffe8d0"}, "fog": {"color": "#e8d0c0", "density": 0.0035},
        "lights": {"hemi": {"sky": "#e8cdb8", "ground": "#8a6a58", "intensity": 0.8}, "key": {"color": "#ffe2c0", "intensity": 2.6, "from": [0.5, 0.42, 0.7], "shadow": True}}, "post": LATE_POST}
KITCH_L = {"lights": {"hemi": {"sky": "#e6ddd2", "ground": "#8a7a6a", "intensity": 1.6}, "key": {"color": "#ffe6c0", "intensity": 2.5, "from": [-0.55, 0.6, 0.6], "shadow": True}}}
BARN_N = {"post": NIGHT_POST, "lights": {"hemi": {"sky": "#8a7a90", "ground": "#3a2a20", "intensity": 1.4}, "key": {"color": "#ffd0a0", "intensity": 2.2, "from": [-0.55, 0.6, 0.6], "shadow": True}}}

STREET_P = {"bowls": None, "houses": {"lit": 0.25}}
RIVER_P = {"ground": {"stone": "#cdb98e", "stoneDark": "#a8946c", "gap": "#8a7858"}}
BARN_P = {"chairs": [], "table": None, "wall": "#8a5a36", "wallDark": "#6a4226", "mortar": "#4a2e1a", "tile": "#7a5230", "tileDark": "#5a3a20",
          "stone": "#6a5038", "stoneDark": "#4a3626", "floor": "#b8955c", "floorDark": "#9a7a48", "ceiling": "#5a3a22", "window": {"z": -5.5, "width": 4, "y0": 6.5, "y1": 9.5, "glow": 0.6, "sky": "#f0d8a8"}}
SC = {
    "street":  dict(set="fireStreet", setParams=STREET_P, look="DAY_SUN", lookOverrides=FOG, shadow={"focus": [2, 0, -10], "extent": 44}),
    "streetD": dict(set="fireStreet", setParams={**STREET_P, "houses": {"lit": 0.5}}, look="DUSK_MAGENTA", lookOverrides=DUSK, shadow={"focus": [2, 0, -10], "extent": 44}),
    "streetN": dict(set="fireStreet", setParams={**STREET_P, "houses": {"lit": 0.75}}, look="NIGHT_EMBER", lookOverrides=NIGHT_L, shadow={"focus": [2, 0, -10], "extent": 44}),
    "streetL": dict(set="fireStreet", setParams=STREET_P, look="DAY_SUN", lookOverrides=LATE, shadow={"focus": [2, 0, -10], "extent": 44}),
    "river":   dict(set="waterStreet", setParams=RIVER_P, look="DAY_SUN", lookOverrides=FOG, shadow={"focus": [6, 0, -20], "extent": 60}),
    "riverD":  dict(set="waterStreet", setParams=RIVER_P, look="DUSK_MAGENTA", lookOverrides=DUSK, shadow={"focus": [6, 0, -20], "extent": 60}),
    "riverL":  dict(set="waterStreet", setParams=RIVER_P, look="DAY_SUN", lookOverrides=LATE, shadow={"focus": [6, 0, -20], "extent": 60}),
    "plaza":   dict(set="tabletPlaza", look="DAY_COOL", lookOverrides={**FOG}, shadow={"focus": [0, 0, -4], "extent": 30}),
    "plazaD":  dict(set="tabletPlaza", look="DUSK_MAGENTA", lookOverrides=DUSK, shadow={"focus": [0, 0, -4], "extent": 30}),
    "kitchen": dict(set="kitchen", setParams={"chairs": [], "table": None}, look="INTERIOR_NEUTRAL", lookOverrides=KITCH_L, shadow={"focus": [-4, 3, -3], "extent": 26}),
    "barn":    dict(set="kitchen", setParams=BARN_P, look="INTERIOR_NEUTRAL", lookOverrides=KITCH_L, shadow={"focus": [-4, 3, -3], "extent": 26}),
    "barnN":   dict(set="kitchen", setParams=BARN_P, look="INTERIOR_NEUTRAL", lookOverrides=BARN_N, shadow={"focus": [-4, 3, -3], "extent": 26}),
}

# ================================================================ props
def box(pos, size, color, **kw): return dict(shape="box", pos=list(pos), size=list(size), color=color, **kw)
def cyl(pos, r, h, color, **kw): return dict(shape="cyl", pos=list(pos), size=[r, h], color=color, **kw)
def moved(items, d, f0, f1, ease="linear"):
    """the items travel by d = (dx, dy, dz) INTO their positions between local frames f0 and f1"""
    out = []
    for it in items:
        it = dict(it); p = it["pos"]; it["from"] = [p[0] - d[0], p[1] - d[1], p[2] - d[2]]; it["f0"], it["f1"], it["ease"] = f0, f1, ease
        out.append(it)
    return out
def pop_in(items, f):
    return [{**it, "appear": f} for it in items]

RED, RED_D = "#c8281e", "#8a1a14"
def TRUCK(x, z, y=0.0, yaw=0):
    """the red truck: cab at +z, cargo bed behind it, black wheels, pale windscreen, glowing headlights"""
    s, c = math.sin(math.radians(yaw)), math.cos(math.radians(yaw))
    P = lambda dx, dy, dz: [x + dx * c + dz * s, y + dy, z - dx * s + dz * c]
    it = [box(P(0, 2.2, 3.2), [4.2, 3.0, 3.2], RED, rotY=yaw), box(P(0, 3.0, 4.85), [3.6, 1.2, 0.1], "#bfe0f0", rotY=yaw),
          box(P(0, 1.6, -1.6), [4.4, 1.6, 6.8], RED_D, rotY=yaw), box(P(0, 3.4, -1.6), [4.4, 2.2, 6.8], RED, rotY=yaw),
          box(P(0, 1.0, 4.9), [3.8, 0.5, 0.2], "#2a2422", rotY=yaw)]
    for dx in (-2.2, 2.2):
        for dz in (3.0, -3.4): it.append(cyl(P(dx, 0.9, dz), 0.9, 0.5, "#1e1a1a", rotZ=90, rotY=yaw))
    for dx in (-1.4, 1.4): it.append(box(P(dx, 1.7, 4.85), [0.6, 0.4, 0.1], "#fff4c8", glow=1.4, rotY=yaw))
    return it
def BARGE(x, z, y=0.25): return [box([x, y, z], [8, 0.8, 15], "#7a5a3a"), box([x, y + 0.45, z], [7.4, 0.12, 14.4], "#a8845a"),
                                  box([x - 3.9, y + 0.8, z], [0.3, 0.7, 15], "#5a3e26"), box([x + 3.9, y + 0.8, z], [0.3, 0.7, 15], "#5a3e26")]
def CRATE(x, z, y=0.0, s=1.8, lid=True, note=False):
    it = [box([x, y + s / 2, z], [s, s, s], "#b07a44"), box([x, y + s / 2, z + s / 2 + 0.01], [s * 0.96, 0.18, 0.04], "#7a4a24"),
          box([x, y + s * 0.2, z + s / 2 + 0.01], [s * 0.96, 0.14, 0.04], "#7a4a24"), box([x, y + s * 0.62, z + s / 2 + 0.03], [s * 0.55, s * 0.32, 0.03], "#f4efe2")]
    if lid: it.append(box([x, y + s + 0.08, z], [s * 1.06, 0.16, s * 1.06], "#8a5a30"))
    if note: it.append(box([x, y + s + 0.05, z], [s * 0.7, 0.04, s * 0.5], "#fffbe8", glow=0.35))
    return it
FLAG_C = "#38c060"
def FLAG(x, z, glow=0.0, color=FLAG_C, h=4.2):
    """a checkpoint flag: grey base, pole, square flag plate"""
    return [cyl([x, 0.15, z], 0.7, 0.3, "#8c8c96"), cyl([x, h / 2 + 0.3, z], 0.12, h, "#d8d8e0"),
            box([x + 0.9, h - 0.3, z], [1.7, 1.2, 0.08], color, glow=glow)]
def FLAG_PILE(x, z, n=9):
    it = []
    for k in range(n):
        it.append(box([x - 1.2 + (k % 3) * 1.2, 0.2 + (k // 3) * 0.32, z], [0.18, 0.18, 4.4], "#d8d8e0", rotY=(k * 37) % 20 - 10))
        it.append(box([x - 1.2 + (k % 3) * 1.2 + 0.4, 0.3 + (k // 3) * 0.32, z + 1.7], [0.9, 0.08, 1.2], FLAG_C, rotY=(k * 53) % 30))
    return it
def FLAG_ROWS(x0, z0, cols, rows, gap=2.6, glow=0.0):
    it = []
    for r in range(rows):
        for c in range(cols): it += FLAG(x0 + c * gap, z0 - r * gap, glow)
    return it
def DOOR(x, z, color="#6a4428"):
    return [box([x, 3.4, z], [3.2, 6.8, 0.4], "#d8d2c8"), box([x, 3.0, z + 0.22], [2.4, 6.0, 0.1], color), cyl([x + 0.8, 3.0, z + 0.32], 0.14, 0.12, "#e8c040", rotX=90),
            box([x, 7.4, z + 0.2], [3.6, 0.4, 0.6], "#9a4a40")]
def SQUARE_BREAD(x, y, z): return [box([x, y, z], [0.9, 0.9, 0.9], "#d89a48"), box([x, y + 0.46, z], [0.92, 0.06, 0.92], "#b8742a")]
def STAIRS(x, z, n=7):
    return [box([x, 0.4 + k * 0.8, z - k * 1.0], [5, 0.8 + k * 1.6 if False else 0.8, 1.0], "#a8a4a0") for k in range(n)] + \
           [box([x, (k * 0.8) / 2, z - k * 1.0], [5, k * 0.8 + 0.01, 1.0], "#8c8884") for k in range(1, n)]
def CHAIR(x, z, yaw=0): return [box([x, 1.6, z], [1.8, 0.2, 1.8], "#c8a070", rotY=yaw), box([x, 3.0, z - 0.85], [1.8, 2.8, 0.2], "#c8a070", rotY=yaw)] + \
                              [box([x + dx, 0.75, z + dz], [0.2, 1.5, 0.2], "#8a6a40") for dx in (-0.75, 0.75) for dz in (-0.75, 0.75)]
MAX_COL = {"skin": "#f0c49c", "coat": "#8a5a3a", "legs": "#7c543a", "hat": "#845a3c", "scarf": "#7630b0", "hair": "#6e462a"}
def PIECES(x, z, from_y=None, f0=0, f1=16, seed=1):
    """Max fallen apart: head, hat, torso, scarf, arms and legs on the ground. from_y: they drop from that height and bounce"""
    rnd = random.Random(seed)
    parts = [(cyl, dict(r=0.6, h=1.2, color=MAX_COL["skin"]), 0.6), (cyl, dict(r=1.2, h=0.1, color=MAX_COL["hat"]), 0.1), (box, dict(size=[2, 2, 1], color=MAX_COL["coat"]), 0.5),
             (box, dict(size=[2.0, 0.4, 1.1], color=MAX_COL["scarf"]), 0.2), (box, dict(size=[1, 1, 2], color=MAX_COL["coat"]), 0.5), (box, dict(size=[1, 1, 2], color=MAX_COL["coat"]), 0.5),
             (box, dict(size=[1, 1, 2], color=MAX_COL["legs"]), 0.5), (box, dict(size=[1, 1, 2], color=MAX_COL["legs"]), 0.5)]
    it = []
    for k, (fn, kw, y) in enumerate(parts):
        ang = k * 0.8 + rnd.random(); r = 0.6 + rnd.random() * 2.2
        px, pz = x + math.cos(ang) * r, z + math.sin(ang) * r * 0.7
        if fn is cyl: p = cyl([px, y, pz], kw["r"], kw["h"], kw["color"], rotZ=90 if k == 0 else 8, rotY=rnd.randint(0, 180))
        else: p = box([px, y, pz], kw["size"], kw["color"], rotY=rnd.randint(0, 180))
        if from_y is not None:
            p["from"] = [x + (px - x) * 0.2, from_y + k * 0.35, z + (pz - z) * 0.2]; p["f0"] = f0 + k; p["f1"] = f1 + k; p["ease"] = "bounce"
            p["fromRot"] = [0, 0, 0]
        it.append(p)
    return it

def BUILDING(x, z, w, h, d, wall, wall2, roof, mode="intact", f0=0, seed=1, c=1.6, door=True):
    """a building made of cubes. mode: intact | fall (cubes collapse onto the ground from f0) | rubble | rise (they fly back up from f0)"""
    rnd = random.Random(seed)
    nx, nz, ny = max(2, round(w / c)), max(2, round(d / c)), max(2, round(h / c))
    cells = []
    for j in range(ny):
        for i in range(nx):
            for k in range(nz):
                if 0 < i < nx - 1 and 0 < k < nz - 1: continue   # hollow inside
                col = wall if (i + j + k) % 2 else wall2
                if door and k == nz - 1 and i == nx // 2 and j < 2: col = "#5a3a24"
                if k == nz - 1 and j == ny - 2 and i in (1, nx - 2): col = "#5a8ab0"
                cells.append(([x + (i - (nx - 1) / 2) * c, c / 2 + j * c, z + (k - (nz - 1) / 2) * c], col, j))
    for i in range(nx):
        for k in range(nz): cells.append(([x + (i - (nx - 1) / 2) * c, c / 2 + ny * c, z + (k - (nz - 1) / 2) * c], roof, ny))
    it = []
    for p, col, j in cells:
        ang = rnd.random() * 6.283; r = (rnd.random() ** 0.6) * (max(w, d) * 0.9 + 2)
        rub = [x + math.cos(ang) * r, c / 2 + (c if rnd.random() < 0.25 else 0), z + math.sin(ang) * r]
        rr = [rnd.randint(-25, 25), rnd.randint(0, 90), rnd.randint(-25, 25)]
        if mode == "intact": it.append(box(p, [c, c, c], col))
        elif mode == "rubble": it.append(box(rub, [c, c, c], col, rotX=rr[0], rotY=rr[1], rotZ=rr[2]))
        elif mode == "fall":
            s0 = f0 + (ny - j) * 1.5 + rnd.random() * 6
            it.append({**box(rub, [c, c, c], col, rotX=rr[0], rotY=rr[1], rotZ=rr[2]), "from": p, "fromRot": [0, 0, 0], "f0": s0, "f1": s0 + 14, "ease": "bounce"})
        elif mode == "rise":
            s0 = f0 + j * 2.0 + rnd.random() * 5
            it.append({**box(p, [c, c, c], col), "from": rub, "fromRot": rr, "f0": s0, "f1": s0 + 12, "ease": "out"})
    return it
BAKERY = lambda mode="intact", f0=0, x=7, z=-18: BUILDING(x, z, 9, 6.5, 8, "#f0d9b0", "#e4c89c", "#c0503a", mode, f0, seed=3) + \
    ([box([x, 8.6, z + 4.2], [4, 1.4, 0.3], "#e8b040"), box([x, 8.6, z + 4.4], [1.2, 0.8, 0.2], "#c07a30")] if mode in ("intact", "rise") else [])
SCHOOL = lambda mode="intact", f0=0, x=6, z=-30: BUILDING(x, z, 13, 8, 9, "#e8c860", "#d8b448", "#3a6aa0", mode, f0, seed=5) + \
    ([box([x, 11.6, z], [2, 2.4, 2], "#d8b448"), box([x, 13.2, z], [2.6, 0.5, 2.6], "#3a6aa0"), cyl([x, 11.6, z + 1.05], 0.5, 0.1, "#f4efe2", rotX=90)] if mode in ("intact", "rise") else [])
TUCA_HOUSE = lambda mode="intact", f0=0, x=8, z=-16: BUILDING(x, z, 8, 6.5, 7, "#a8c8a0", "#94b88c", "#6a4a3a", mode, f0, seed=7)
def BRIDGE(mode="intact", f0=0, x=6, z=-24, y=2.6, seed=9):
    """a plank bridge across the river: a row of plank cubes and two posts; it falls into the water"""
    rnd = random.Random(seed); it = []
    for k in range(13):
        p = [x - 9.6 + k * 1.6, y, z]; col = "#a8845a" if k % 2 else "#94724a"
        if mode == "intact": it.append(box(p, [1.6, 0.4, 3.2], col))
        else:
            q = [p[0] + rnd.uniform(-1, 1), 0.15, z + rnd.uniform(-2.5, 2.5)]; rr = [rnd.randint(-15, 15), rnd.randint(-40, 40), rnd.randint(-15, 15)]
            if mode == "rubble": it.append(box(q, [1.6, 0.4, 3.2], col, rotX=rr[0], rotY=rr[1], rotZ=rr[2]))
            elif mode == "fall": s0 = f0 + abs(k - 6) * 1.2 + rnd.random() * 4; it.append({**box(q, [1.6, 0.4, 3.2], col, rotX=rr[0], rotY=rr[1], rotZ=rr[2]), "from": p, "fromRot": [0, 0, 0], "f0": s0, "f1": s0 + 12, "ease": "bounce"})
            elif mode == "rise": s0 = f0 + abs(k - 6) * 1.5 + rnd.random() * 4; it.append({**box(p, [1.6, 0.4, 3.2], col), "from": q, "fromRot": rr, "f0": s0, "f1": s0 + 12, "ease": "out"})
    it += [box([x - 10.6, y / 2, z], [0.6, y, 0.6], "#5a3e26"), box([x + 10.6, y / 2, z], [0.6, y, 0.6], "#5a3e26")]
    return it
RIVER_WATER = {"type": "water", "pos": [6, 0.05, -60], "size": [30, 180]}
def props(*items): return {"type": "props", "items": [dict(i) for i in items]}
def stall(x, z, col, rot=0):
    return [box([x, 1.3, z], [4.2, 2.6, 2.2], "#7a5a3c", rotY=rot), box([x, 2.75, z], [4.4, 0.3, 2.4], "#c9a878", rotY=rot),
            box([x - 2, 3.6, z - 1], [0.25, 7.2, 0.25], "#5a4030"), box([x + 2, 3.6, z - 1], [0.25, 7.2, 0.25], "#5a4030"),
            box([x, 7.3, z - 0.2], [5.2, 0.35, 3.4], col, rotX=14, rotY=rot), box([x - 1, 3.2, z], [0.9, 0.7, 0.9], "#d84a3a"), box([x + 0.6, 3.2, z], [1.1, 0.6, 0.9], "#e8b83a")]
def barrel(x, z): return [cyl([x, 0.9, z], 0.75, 1.8, "#6a4a30"), cyl([x, 1.5, z], 0.78, 0.14, "#2a2420")]
STREET_DRESS = stall(-6.6, -26, "#c8382c", 8) + stall(-6.2, -52, "#e8b83a", 5) + barrel(-8.4, -3) + barrel(-7.2, -3.6) + barrel(15, -10) + FLAG(-7.5, -12) + \
               [box([-7.8, 0.7, -9], [1.4, 1.4, 1.4], "#8a6a48", rotY=20), box([-7.6, 1.9, -9.1], [1.0, 1.0, 1.0], "#9a7a54", rotY=-15)]
PLAZA_DRESS = stall(-10.5, -16, "#c8382c", 20) + stall(11, -18, "#2f8f83", -20) + barrel(-6.5, -22) + barrel(-5.2, -23) + FLAG(13, -10)
KITCHEN_DRESS = [box([-10.5, 3.2, -10], [5, 6.4, 1.4], "#8a5a3a"), box([-10.5, 4.3, -9.25], [4.6, 0.15, 0.2], "#5a3a26"), box([3, 1.6, -9.8], [3.4, 3.2, 2], "#3a3a40"),
                 cyl([2.4, 3.55, -9.8], 0.6, 0.7, "#b0b4ba"), box([-3, 7.2, -10.8], [2.6, 2, 0.15], "#e8d8a8"), box([-3, 7.2, -10.72], [2.0, 1.4, 0.1], "#5a8ab0"),
                 box([-2, 0.03, -4], [11, 0.06, 7], "#3a7a5a"), box([-2, 0.045, -4], [9.6, 0.06, 5.6], "#c8a46a"), cyl([8, 0.9, -9.6], 0.8, 1.8, "#6a4a30"),
                 box([8.5, 4.6, -10.6], [4.2, 0.2, 0.9], "#6a4a30"), cyl([7.4, 5.1, -10.6], 0.4, 0.8, "#4a7a9a"), cyl([9.7, 5.15, -10.6], 0.3, 0.9, "#5a8a4a")]
HAY = lambda x, z: [box([x, 0.9, z], [3, 1.8, 2], "#d8b860"), box([x, 0.9, z + 1.01], [3, 0.12, 0.02], "#a88838")]
BARN_DRESS = HAY(-10, -8) + HAY(-7, -9) + HAY(-8.5, -8.5)[:1] + [box([-8.5, 2.7, -8.5], [3, 1.8, 2], "#d0b058")] + HAY(9, -9) + \
             [box([0, 9.5, -10.8], [26, 0.6, 0.6], "#4a2e1a"), box([-12, 5, -10.8], [0.6, 10, 0.6], "#4a2e1a"), box([12, 5, -10.8], [0.6, 10, 0.6], "#4a2e1a"), barrel(10.5, -5)[0], barrel(10.5, -5)[1]]
DRESS = {"street": STREET_DRESS, "streetD": STREET_DRESS, "streetN": STREET_DRESS, "streetL": STREET_DRESS, "plaza": PLAZA_DRESS, "plazaD": PLAZA_DRESS,
         "kitchen": KITCHEN_DRESS, "barn": BARN_DRESS, "barnN": BARN_DRESS}

# ================================================================ actors, cameras, crowds (helpers from the long-story example)
def A(ch, x, z, yaw=0, face="neutralTalk", faces=(), clips=(), **kw):
    a = {"character": ch, "pos": [x, z], **({} if yaw is None else {"yaw": yaw}), "faces": [{"f": 0, "v": face}] + [{"word": w, "v": v} for w, v in faces]}
    if clips: a["clips"] = [({"clip": c, "word": w} if isinstance(w, int) and w >= 0 else {"clip": c, "at": -w - 1000}) for c, w in clips]
    a.update(kw); return a
HELD = lambda clip: (clip, -990)
PAIR = {"neutralTalk": "eyesClosedTalk", "bigHappy": "laugh", "laugh": "bigHappy", "worried": "nervous", "nervous": "worried", "blank": "worried", "deadpan": "blank", "smug": "happyArcs",
        "dotSmile": "happyArcs", "happyArcs": "dotSmile", "angryFrown": "angryTalk", "angryTalk": "angryFrown", "hollowShock": "blank", "scream": "hollowShock", "grittedAngry": "angryTalk", "disgust": "deadpan"}

def cam(target, frm, push=0.2, whip=None, out=None, shake=None, fov=47, rise=0, pan=None, to=None):
    t = list(target); p0 = list(frm)
    near = math.dist(p0, t) < 9.5
    p1 = list(to) if to else [p0[i] + (t[i] - p0[i]) * (min(push, 0.05) if near else push * 1.3) for i in range(3)]; p1[1] += rise
    if not to: p1[0] += 0.9 * (1 if p0[0] >= t[0] else -1) * (-1 if len(shots) % 2 else 1)
    keys = []
    if whip: keys += [{"f": -1, "pos": p0, "target": [t[0] + whip, t[1], t[2]]}, {"f": 4, "pos": p0, "target": t, "ease": "easeOutCubic"}]
    else: keys += [{"u": 0, "pos": p0, "target": t}]
    t1 = pan if pan else t
    if out: keys += [{"u": 0.9, "pos": p1, "target": t1, "ease": "linear"}, {"u": 1.07, "pos": p1, "target": [t1[0] + out, t1[1], t1[2]], "ease": "easeInQuart"}]
    else: keys += [{"u": 1, "pos": p1, "target": t1, "ease": "linear"}]
    c = {"fov": fov, "keys": keys}
    if shake: c["shake"] = shake
    return c
def med(x, z, side=3.0, dist=11.5, h=4.4, ty=3.9, **kw): return cam([x, ty, z], [x + side, h, z + dist], **kw)
def close(x, z, side=1.6, dist=8.0, h=4.8, ty=4.7, **kw): return cam([x, ty, z], [x + side, h, z + dist], **kw)
def wide(x, z, side=7, dist=30, h=8, ty=5, **kw): return cam([x, ty, z], [x + side, h, z + dist], **kw)
def track(target, frm, delta, push=0.0, shake=None):
    t1 = [target[i] + delta[i] for i in range(3)]; p1 = [frm[i] + delta[i] + (t1[i] - frm[i] - delta[i]) * push for i in range(3)]
    c = {"fov": 47, "keys": [{"u": 0, "pos": list(frm), "target": list(target)}, {"u": 1, "pos": p1, "target": t1, "ease": "linear"}]}
    if shake: c["shake"] = shake
    return c
IMPACT = lambda f=0: [{"f0": f, "f1": f + 10, "ampDeg": [0.5, 0.5], "mode": "alt", "decay": 0.75}]
RUMBLE = lambda f=0, n=50: [{"f0": f, "f1": f + n, "ampDeg": [0.04, 0.5], "mode": "alt", "bursts": 2}]
def crowd(area, n, pal="water", facing=0, cheer=0.0, seed=1, **kw): return {"palette": pal, "count": n, "area": list(area), "facing": facing, "cheer": cheer, "seed": seed, **kw}
def TOWN(seed=1, cheer=0.0, z0=-70, z1=-16, mood="calm", walk=0.4, run=False, x0=-8, x1=14):
    w = dict(mood=mood, walk=walk, walkDir=0, bothWays=True, run=run)
    return [crowd([x0, z0, x1, z1], 30, "water", 0, cheer, seed, **w), crowd([x0, z0, x1, z1], 22, "fire", 0, cheer, seed + 7, **w),
            crowd([x0, z0 - 70, x1 + 2, z0 - 4], 24, "water", 0, cheer, seed + 3, **w)]
STEAM = lambda pos, n=10, size=4, color="#d8c8b0", op=0.35: {"type": "steam", "pos": list(pos), "count": n, "spread": 6, "rise": 7, "size": size, "color": color, "opacity": op}
DUST = lambda pos: STEAM(pos, 14, 6, "#c8b8a0", 0.45)

def S(id, cue, scene, actors, camera, vfx=(), crowds=(), sound=None, sfx=(), dress=True, **over):
    CUE[0] = cue
    vfx = list(vfx) + ([props(*DRESS[scene])] if scene in DRESS and dress else [])
    if scene.startswith("river"): vfx.append(dict(RIVER_WATER))
    for a in actors:   # the narrator is Max: his mouth follows the voice when he is on screen and not shocked
        if "talk" in a and a["talk"] is False: del a["talk"]
        elif a["character"] == "max" and "talk" not in a and a["faces"][0]["v"] in ("neutralTalk", "bigHappy", "smug", "dotSmile", "deadpan", "worried", "happyArcs", "laugh"): a["talk"] = True
    s = {"id": f"{len(shots) + 1:02d}_{id}", "cue": cue, **json.loads(json.dumps(SC[scene])), "actors": actors, "camera": camera}
    if vfx: s["vfx"] = vfx
    if crowds: s["crowds"] = list(crowds)
    if sound: s["sound"] = sound
    sx = [x for x in sfx if os.path.exists(os.path.join(HERE, "..", "..", "sfx", x["type"] + ".wav"))]
    if sx: s["sfx"] = sx
    for k, v in over.items():
        if isinstance(v, dict) and isinstance(s.get(k), dict): s[k] = {**s[k], **v}
        else: s[k] = v
    shots.append(s)
X = lambda t, w=None, at=None, **kw: {"type": t, **({"word": w} if w is not None else {}), **({"at": at} if at is not None else {}), **kw}
POPS = ["pop_soft_in", "pop_b", "pop_c", "bell_pop", "pop_soft"]; _p = [0]
def POP(w=None, at=None, **kw):
    _p[0] += 1; return X(POPS[_p[0] % len(POPS)], w, at, **kw)
WH = ["whoosh_air", "whoosh_short"]; _w = [0]
def WHOOSH(at=0):
    _w[0] += 1; return X(WH[_w[0] % 2], at=at)
TRANS = X("transition", at=0)

# ================================================================ A. the law (0-106)
L = lambda w: loc(w)
# 1 the river, the barge with the truck far off
CUE[0] = 0
S("world", at(0), "river", [], wide(6, -40, side=-14, dist=46, h=13, ty=3, push=0.22),
  vfx=[props(*moved(BARGE(6, -52) + TRUCK(6, -52, y=0.7, yaw=0), (0, 0, -10), 0, fr(8) - fr(0)))], crowds=[crowd([-16, -90, -10.5, -20], 14, "water", 90, 0, 3, walk=0.3, walkDir=0, bothWays=True)],
  sfx=[X("splash", at=0, gain=-8)])
S("truck", at(3), "river", [], cam([6, 2.8, -40], [13, 3.2, -28], push=0.18), vfx=[props(*moved(BARGE(6, -40) + TRUCK(6, -40, y=0.7), (0, 0, -3), 0, fr(8) - fr(3)))])
S("monday", at(8), "street", [A("max", 1, -6, -20, "dotSmile", look=[-0.04, 0]), A("panadera", 5, -9, -30, "happyArcs", look=[-0.04, 0])], med(2.5, -7, side=4, push=0.2, whip=8),
  crowds=TOWN(1, mood="calm", walk=0.3), sound="whoosh", sfx=[TRANS])
S("crosses", at(10), "river", [], cam([6, 2.5, -30], [-14, 8, 6], push=0.15, pan=[6, 2.5, -24]), vfx=[props(*moved(BARGE(6, -24) + TRUCK(6, -24, y=0.7), (0, 0, -16), 0, fr(19) - fr(10)))],
  sfx=[X("splash", at=8, gain=-6)])
S("onebox", at(19), "plaza", [A("max", -3, 2, 30, "bigHappy", look=[0.03, 0.03]), A("alcalde", 3.5, 1, -40, "smug", look=[-0.03, 0.03])],
  med(0, 0, side=1.5, dist=13, push=0.2), vfx=[props(*TRUCK(9, -9, yaw=-60)), props(*pop_in(CRATE(0, -1), loc(21)))], sfx=[POP(w=21)])
S("inside", at(23), "plaza", [], cam([0, 1.4, -1], [1.6, 2.6, 4.2], push=0.12), vfx=[props(*CRATE(0, -1))], sfx=[X("loading_soft", w=28, gain=-4)])
S("doors", at(32), "street", [A("max", 1, -6, 20, "smug", clips=[("shrugOut", 33)])], med(1.5, -7, side=-3, push=0.2, whip=-8), vfx=[props(*DOOR(-3.4, -9))], crowds=TOWN(2), sound="whoosh")
S("ding", at(41), "street", [A("cartero", 3, -10, 0, "blank", faces=[(46, "hollowShock")]), A("panadera", -2, -12, 10, "worried", faces=[(46, "laugh")])],
  wide(1, -12, side=6, dist=20, h=6, ty=4.2, push=0.22), vfx=[props(*DOOR(-4, -14), *DOOR(6, -22))], crowds=TOWN(3), sfx=[X("bell_pop", w=46), X("bell_pop", w=46, gain=-6)])
S("bread", at(47), "street", [A("panadera", 2, -8, -15, "neutralTalk", clips=[HELD("presentPlate")], talk=False, faces=[(51, "angryFrown")])],
  med(2.5, -8, side=2.5, push=0.2), vfx=[props(*BAKERY(x=8, z=-20), *SQUARE_BREAD(3.4, 3.2, -6.8))], crowds=TOWN(4, z1=-26))
S("notover", at(54), "street", [A("panadera", 2, -8, -15, "grittedAngry", clips=[HELD("presentPlate")], faces=[(57, "angryFrown")], look=[0.04, 0])],
  close(2, -8, push=0.05), vfx=[props(*BAKERY(x=8, z=-20), *SQUARE_BREAD(3.4, 3.2, -6.8))], crowds=TOWN(4, z1=-26), sfx=[POP(w=55)])
S("onerule", at(60), "plaza", [A("alcalde", 0, 0, 0, "angryTalk", clips=[("handUpQuick", 62)], talk=True)], med(0, 0, side=-2.5, push=0.22, whip=8), vfx=[props(*CRATE(2.5, 1.5))], sound="whoosh", sfx=[X("click", w=64)])
S("readfirst", at(68), "plaza", [A("alcalde", 0, 0, 10, "angryTalk", clips=[("pointUp", 71)], talk=True, faces=[(72, "angryFrown")])], close(0, 0, push=0.05), vfx=[props(*CRATE(2.5, 1.5))])
S("weird", at(75), "plaza", [A("max", 0, 0, 10, "smug", look=[0.03, -0.02])], med(0, 0, side=3, push=0.22, whip=-8), sound="whoosh")
S("more", at(80), "plaza", [A("alcalde", -3, 2, 40, "worried", look=[0.04, 0.02]), A("cartero", -6, -1, 50, "blank")], wide(2, -4, side=-4, dist=19, h=6, ty=4, push=0.2),
  vfx=[props(*TRUCK(5, -6, yaw=-60))], sfx=[X("riser", w=87, lead=1.84)])
S("flags", at(87), "plaza", [], cam([0, 1.0, -2], [2, 3.8, 6], push=0.15, shake=IMPACT(2)), vfx=[props(*pop_in(FLAG_PILE(0, -3), 0))], sound="hit", sfx=[POP(at=0), POP(at=3)])
S("hundred", at(88), "plaza", [A("alcalde", -2, 6, 0, "blank", look=[0, -0.04]), A("max", 3, 6, -10, "bigHappy")], wide(2, -6, side=3, dist=24, h=10, ty=2, push=0.2),
  vfx=[props(*FLAG_ROWS(-8, 0, 8, 4))], crowds=[crowd([-14, -16, 14, -11], 18, "water", 0, 0, 5, mood="stunned")], sfx=[X("pop_c", at=6), X("pop_b", at=12), X("pop_soft", at=18)])
S("nobody", at(95), "plaza", [A("alcalde", -2, 0, 20, "worried", clips=[("shrugOut", 96)]), A("cartero", 2.5, -0.5, -20, "blank", clips=[("shrugOut", 98)])],
  med(0, -0.5, side=1, dist=13, push=0.2), vfx=[props(*FLAG_ROWS(-8, -6, 8, 2))])
S("barn", at(100), "barn", [A("max", -1, 2, None, "dotSmile", clips=[("walk", -1000)], to=[-4, -4], talk=True)], cam([-3, 3.6, -3], [7, 5.4, 9], push=0.15),
  vfx=[props(*FLAG_PILE(-6, -6, 12), *FLAG_PILE(-2, -7, 9))], sfx=[TRANS])

# ================================================================ B. Max (107-174)
S("max", at(107), "street", [A("max", 0, -6, 10, "bigHappy", clips=[("wave", 107)])], med(0, -6, push=0.22, whip=9), crowds=TOWN(5), sound="whoosh", sfx=[POP(w=109)])
S("first", at(110), "street", [A("max", 0, -6, 10, "smug")], cam([0, 5, -6], [3, 1.4, 6], push=0.2), crowds=TOWN(5))
S("falls", at(117), "street", [A("max", 0, -6, 10, "deadpan", faces=[(121, "smug")])], close(0, -6, push=0.05), crowds=TOWN(5))
S("stairs", at(124), "street", [], cam([2, 2.5, -10], [8, 5, 2], push=0.15, shake=IMPACT(8)), vfx=[props(*STAIRS(2, -8), *PIECES(2, -6, from_y=5.5, f0=2, f1=16, seed=2))],
  crowds=TOWN(6), sound="hit", sfx=[X("pop", at=6), POP(at=12)])
S("chairs", at(129), "kitchen", [], cam([-2, 1.6, -4], [3, 3.8, 4], push=0.15, shake=IMPACT(8)), vfx=[props(*CHAIR(-3, -5), *PIECES(-2, -3.5, from_y=3.2, f0=2, f1=14, seed=3))], sfx=[X("pop", at=6), POP(at=10)])
S("standing", at(134), "street", [A("max", 0, -6, 10, "blank", faces=[(136, "hollowShock")])], med(0, -6, side=-2.5, push=0.2), crowds=TOWN(5))
S("harder", at(138), "street", [], cam([0, 0.6, -6], [2.4, 4.4, 2], push=0.15, shake=IMPACT(0)), vfx=[props(*PIECES(0, -6, from_y=2.6, f0=0, f1=12, seed=4))], crowds=TOWN(5), sound="hit")
S("apart", at(142), "street", [], cam([0, 0.8, -6], [-3, 3.2, 1], push=0.2), vfx=[props(*PIECES(0, -6, seed=5)), DUST([0, 0.5, -6])], crowds=TOWN(5), sfx=[POP(w=148)])
S("respawn", at(151), "street", [A("max", 4, -10, 0, "bigHappy", clips=[("handUpQuick", 153)])], med(4, -10, side=2, push=0.2, whip=8),
  vfx=[props(*FLAG(5.5, -11.5, glow=1.2))], crowds=TOWN(5), sound="whoosh", sfx=[X("bell_pop", at=2)])
S("kids", at(159), "street", [A("max", -2, -4, 30, "worried", look=[0.05, 0])], med(1, -7, side=-5, dist=12.5, push=0.2),
  crowds=[crowd([1, -12, 9, -6], 10, "fire", -60, 0.6, 9, mood="cheer"), crowd([1, -12, 9, -6], 6, "water", -60, 0.5, 10, mood="cheer")] + TOWN(11, z1=-22), sfx=[POP(w=165)])
S("everyone", at(167), "street", [A("panadera", -2, -10, 20, "laugh"), A("cartero", 3, -11, -15, "laugh"), A("alcalde", 0.5, -14, 0, "bigHappy")],
  wide(0.5, -12, side=5, dist=19, h=6, ty=4.2, push=0.22), crowds=[crowd([-8, -40, 14, -18], 40, "water", 0, 0.5, 12, mood="cheer"), crowd([-8, -40, 14, -18], 26, "fire", 0, 0.5, 13, mood="cheer")])

# ================================================================ C. Grandma Tuca (175-193)
S("tuca", at(175), "kitchen", [A("abuelaTuca", -5, -5, 50, "dotSmile"), A("max", -0.5, -3.5, -60, "happyArcs", talk=False)], cam([-3, 4.2, -4.5], [7.5, 4.8, 6], push=0.18), sfx=[TRANS])
S("whole", at(182), "kitchen", [A("abuelaTuca", -5, -5, 50, "neutralTalk", clips=[("pointUp", 183)], talk=True)], close(-5, -5, side=2.5, push=0.05))
S("bottom", at(187), "kitchen", [A("abuelaTuca", -5, -5, 50, "dotSmile", clips=[("reachForward", 187)], look=[0, 0.05], talk=True)], close(-5, -5, side=3.2, dist=7.6, push=0.05))
S("never", at(189), "kitchen", [A("max", -0.5, -3.5, -60, "deadpan", faces=[(191, "smug")])], close(-0.5, -3.5, side=-2.5, push=0.05))

# ================================================================ D. the box (194-331), dusk
S("arrives", at(194), "riverD", [], cam([6, 2.6, -22], [16, 4.4, -6], push=0.15), vfx=[props(*moved(BARGE(6, -22) + TRUCK(6, -22, y=0.7), (0, 0, -10), 0, fr(201) - fr(194), "out"))],
  sfx=[TRANS, X("splash", at=10, gain=-6)])
S("glasses", at(201), "plazaD", [A("alcalde", -6, -8, 30, "worried", clips=[("reachForward", 203)], look=[0, 0.05], faces=[(205, "nervous")])], wide(-2, -6, side=4, dist=18, h=5, ty=3.6, push=0.2),
  vfx=[props(*CRATE(2.5, -2))])
S("close", at(208), "plazaD", [A("max", 1, 0, -20, "smug", look=[0.03, 0.04])], cam([2, 2.8, -1.5], [-1.5, 1.6, 7], push=0.12), vfx=[props(*CRATE(2.5, -2))])
LID_OFF = [{**box([2.5, 1.88, -2], [1.9, 0.16, 1.9], "#8a5a30", rotZ=40, rotY=20), "pos": [4.6, 0.2, -1.2], "from": [2.5, 1.88, -2], "fromRot": [0, 0, 0], "f0": 2, "f1": 16, "ease": "bounce"}]
S("lid", at(213), "plazaD", [], cam([2.5, 1.6, -2], [4.5, 3.6, 3], push=0.1, shake=IMPACT(2)), vfx=[props(*CRATE(2.5, -2, lid=False, note=True), *LID_OFF)], sfx=[X("click", at=1), X("whoosh_quick", at=2)])
S("note", at(216), "plazaD", [A("max", 1, 0, -20, "blank", faces=[(222, "hollowShock")], look=[0.03, 0.05])], close(1, 0, side=-2, push=0.05),
  vfx=[props(*CRATE(2.5, -2, lid=False, note=True))], sfx=[X("riser_fear", w=226, lead=7.15, gain=-2)])
S("crack", at(226), "plazaD", [A("max", 1, 0, -20, "scream", clips=[("armsUp", 0)]), A("alcalde", -6, -8, 30, "hollowShock")], wide(-1, -4, side=2, dist=20, h=6, ty=4, push=0.18, shake=IMPACT(0)),
  vfx=[props(*CRATE(2.5, -2, lid=False, note=True))], crowds=[crowd([-14, -20, 14, -12], 20, "water", 0, 0, 14, mood="stunned")], sound="hit")
S("bakery", at(227), "streetD", [A("panadera", 1, -8, -20, "scream", clips=[("armsUp", 229)])], wide(4, -14, side=-6, dist=20, h=6, ty=4.2, push=0.18, shake=RUMBLE(loc(230), 30)),
  vfx=[props(*BAKERY("fall", loc(230), x=8, z=-20)), DUST([8, 1, -20])], crowds=TOWN(15, mood="panic", walk=0.6, run=True, z1=-30), sfx=[X("crowd_panic", at=0, dur="shot", gain=-4)])
S("school", at(233), "streetD", [], wide(6, -30, side=-8, dist=26, h=7, ty=5, push=0.2, shake=RUMBLE(6, 26)), vfx=[props(*SCHOOL("fall", 6)), DUST([6, 1, -30])],
  crowds=TOWN(16, mood="panic", walk=0.6, run=True, z1=-40), sound="hit", sfx=[X("crowd_panic", at=0, dur="shot", gain=-4)])
S("bridge", at(236), "riverD", [], cam([6, 2, -24], [-6, 5, -2], push=0.18, shake=RUMBLE(4, 24)), vfx=[props(*BRIDGE("fall", 4))], sfx=[X("splash", at=12), X("splash", at=18, gain=-6)])
S("town", at(239), "streetD", [], wide(4, -24, side=-10, dist=34, h=14, ty=4, push=0.2, shake=RUMBLE(0, 60)),
  vfx=[props(*BAKERY("rubble", x=8, z=-20), *SCHOOL("rubble"), *TUCA_HOUSE("fall", 8, x=-2, z=-40)), DUST([8, 1, -20]), DUST([6, 1, -30])],
  crowds=TOWN(17, mood="panic", walk=0.8, run=True), sfx=[X("crowd_panic", at=0, dur="shot", gain=0)])
S("mayor", at(247), "plazaD", [A("alcalde", 0, 0, 0, "scream", clips=[("armsUp", 249)], talk=True)], close(0, 0, push=0.05, shake=IMPACT(loc(250))), sound="whoosh",
  crowds=[crowd([-14, -20, 14, -12], 20, "water", 0, 0, 18, mood="panic", walk=0.5, run=True)])
S("alone", at(254), "streetD", [A("cartero", -2, -8, 20, "hollowShock")], wide(4, -22, side=-7, dist=24, h=6, ty=4, push=0.2, shake=RUMBLE(6, 30)),
  vfx=[props(*BUILDING(8, -24, 9, 6.5, 8, "#d8c0d8", "#c8acc8", "#5a4a7a", "fall", 4, seed=11))], crowds=TOWN(19, mood="stunned", walk=0.2, z1=-34), sound="hit")
def TAPE(f=None, fall=None):
    it = []
    for k in range(4):
        p = [5.6 + k * 1.1, 3 + (k % 2) * 1.2, -15.4]; q = box(p, [0.3, 3.4, 0.05], "#d8d8d0", rotZ=35 - k * 18)
        if f is not None: q["appear"] = f + k * 4
        if fall is not None: q.update({"from": list(p), "fromRot": [0, 0, 35 - k * 18], "f0": fall + k * 3, "f1": fall + k * 3 + 12, "ease": "bounce", "pos": [p[0], 0.1, -13.5], "rotZ": 90})
        it.append(q)
    return it
S("tape", at(260), "streetD", [A("cartero", 4.5, -12, 180, "grittedAngry", clips=[("reachForward", 261)])], med(5.5, -13, side=-5, dist=10, push=0.2),
  vfx=[props(*BUILDING(7, -19, 9, 6.5, 8, "#d8c0d8", "#c8acc8", "#5a4a7a", seed=12), *TAPE(f=loc(262)))], sfx=[X("click", w=262), X("click", w=264), X("whoosh_quick", w=265)])
S("tapebroke", at(267), "streetD", [A("cartero", 4.5, -12, 150, "hollowShock", look=[0.02, 0.05])], med(5.5, -13, side=4, dist=10, push=0.2, shake=IMPACT(loc(270))),
  vfx=[props(*BUILDING(7, -19, 9, 6.5, 8, "#d8c0d8", "#c8acc8", "#5a4a7a", "fall", loc(270) + 2, seed=12), *TAPE(fall=loc(270)))], sound="hit")
ROOF = lambda y0, y1, f0, f1: [{**box([2, y1, -8], [6, 0.8, 5], "#c0503a", rotZ=6), "from": [2, y0, -8], "f0": f0, "f1": f1, "ease": "in"}]
S("holds", at(272), "streetD", [A("panadera", 2, -8, 0, "grittedAngry", clips=[("armsUp", -1000)])], med(2, -8, side=2, dist=12.5, ty=5.2, h=5.4, push=0.2),
  vfx=[props(*ROOF(7.6, 7.3, 0, 40), *BAKERY("rubble", x=8, z=-20)), DUST([8, 1, -20])], crowds=TOWN(20, mood="worried", z1=-30))
S("heavy", at(281), "streetD", [A("panadera", 2, -8, 0, "scream", clips=[HELD("armsUp")])], cam([2, 5.4, -8], [3, 5.2, 1], push=0.05, shake=IMPACT(loc(283))),
  vfx=[props(*ROOF(7.3, 6.0, loc(283), loc(283) + 8))], sound="hit")
S("looking", at(287), "plazaD", [A("alcalde", -3, -2, 15, "worried", look=[0, 0]), A("cartero", 0.5, -3, 0, "nervous"), A("panadera", 4, -2, -15, "worried")],
  med(0.5, -2.5, side=0, dist=12, ty=4.2, push=0.2), crowds=[crowd([-12, -14, 12, -8], 18, "water", 0, 0, 21, mood="worried")])
S("look_box", at(292), "plazaD", [A("max", 1, 0, -20, "worried", look=[0.03, 0.05])], close(1, 0, side=-2, push=0.05), vfx=[props(*CRATE(2.5, -2, lid=False, note=True))])
LINE = lambda f: [{**box([2.5, 0.25, -0.98], [1.4, 0.12, 0.03], "#ffe890", glow=2.0), "appear": f}]
S("line", at(297), "plazaD", [], cam([2.5, 1.0, -2], [3.2, 2.8, 2.6], push=0.12, rise=-1.2), vfx=[props(*CRATE(2.5, -2, lid=False, note=True), *LINE(loc(300)))], sfx=[X("bell_pop", w=300)])
S("flagline", at(303), "plazaD", [], cam([2.5, 0.4, -0.9], [2.8, 0.9, 1.6], push=0.05), vfx=[props(*CRATE(2.5, -2, lid=False, note=True), *LINE(-10))],
  sfx=[X("riser_burst", w=311, lead=2.31)])
S("understood", at(311), "plazaD", [A("max", 1, 0, -10, "blank", faces=[(312, "bigHappy")])], close(1, 0, side=1.5, push=0.05), sound="hit", sfx=[X("camera_shutter", at=0)])
S("notdying", at(314), "streetD", [], wide(4, -24, side=-10, dist=30, h=10, ty=3, push=0.2),
  vfx=[props(*BAKERY("rubble", x=8, z=-20), *SCHOOL("rubble"), *TUCA_HOUSE("rubble", x=-2, z=-40)), DUST([8, 1, -20])], crowds=TOWN(22, mood="stunned", walk=0.1))
S("apartto", at(320), "streetD", [], cam([8, 1, -20], [2, 2.4, -11], push=0.15), vfx=[props(*BAKERY("rubble", x=8, z=-20))])
S("likeme", at(323), "plazaD", [A("max", 0, 0, 10, "smug")], close(0, 0, side=-1.6, push=0.05))
S("exceptme", at(326), "plazaD", [A("max", 0, 0, 10, "neutralTalk", faces=[(330, "bigHappy")], clips=[("handUpQuick", 330)])], cam([0, 5.2, 0], [2.5, 1.5, 9], push=0.2))

# ================================================================ E. the act (332-396), night
S("run", at(332), "streetN", [A("max", 2, 0, None, "bigHappy", clips=[("runLeaning", -1000)], to=[2, -16], talk=False)], track([2, 4, -2], [6, 4.6, 9], [0, 0, -16]),
  crowds=[crowd([-8, -60, -1, -6], 14, "water", 0, 0, 23, mood="stunned")], sound="whoosh", sfx=[TRANS])
S("takes", at(335), "barnN", [A("max", -3, -3, -20, "bigHappy", clips=[("reachForward", 336)])], cam([-4.5, 3, -5], [3, 4.6, 6], push=0.18),
  vfx=[props(*FLAG_PILE(-6, -6, 12), *FLAG_PILE(-2, -7, 9))], sfx=[X("click", w=336), POP(w=338)])
S("first_flag", at(339), "streetN", [A("max", 3, -9, 30, "angryTalk", clips=[("castForward", 340)])], med(4, -10.5, side=2, dist=13, push=0.2),
  vfx=[props(*BAKERY("rubble", x=8, z=-20), *pop_in(FLAG(6, -12), loc(341)))], sfx=[X("click", w=341)])
S("nothing", at(346), "streetN", [], cam([6, 3.2, -12], [3, 3.6, -4], push=0.05), vfx=[props(*FLAG(6, -12), *BAKERY("rubble", x=8, z=-20))])
S("again", at(347), "streetN", [A("max", 3, -9, 30, "bigHappy", clips=[("pointUp", 347)])], close(3, -9, side=1.4, push=0.05), sfx=[X("bell_pop", at=0)])
FLAG_DOWN = lambda f: [{**it, "from": [it["pos"][0], it["pos"][1] + 1.2, it["pos"][2]], "f0": f, "f1": f + 4, "ease": "in"} for it in FLAG(6, -12)]
S("deeper", at(351), "streetN", [A("max", 3, -9, 30, "grittedAngry", clips=[("castForward", 352)])], med(4.5, -11, side=3, push=0.2, shake=IMPACT(loc(353) + 4)),
  vfx=[props(*FLAG_DOWN(loc(353)), *BAKERY("rubble", x=8, z=-20))], sound="hit")
S("pop", at(355), "streetN", [], cam([6, 3.6, -12], [4, 3.8, -5], push=0.05, shake=IMPACT(0)), vfx=[props(*FLAG(6, -12, glow=2.2))], sfx=[X("pop", at=0, gain=2), X("bell_pop", at=1)])
S("rises", at(356), "streetN", [A("max", 1, -11, 40, "bigHappy", look=[0.05, -0.03])], wide(6, -18, side=6, dist=22, h=7, ty=4.5, push=0.18),
  vfx=[props(*FLAG(6, -12, glow=1.6), *BAKERY("rise", 4, x=8, z=-20))], sfx=[X("loading_anim", at=0, gain=-4)])
S("pop2", at(365), "streetN", [], wide(6, -30, side=8, dist=26, h=7, ty=5, push=0.2), vfx=[props(*pop_in(FLAG(0, -22, glow=1.8), 0), *SCHOOL("rise", loc(366)))], sfx=[X("bell_pop", w=366), X("loading_soft", w=366, gain=-4)])
S("pop3", at(367), "streetN", [], cam([6, 2, -24], [-6, 5, -2], push=0.15), vfx=[props(*pop_in(FLAG(-6, -24, glow=1.8), 0), *BRIDGE("rise", loc(368))), dict(RIVER_WATER)], sfx=[X("pop_c", w=368)],
  set="waterStreet", setParams=RIVER_P)
S("pop4", at(369), "streetN", [], wide(-2, -40, side=6, dist=24, h=7, ty=4.5, push=0.2), vfx=[props(*pop_in(FLAG(-6, -33, glow=1.8), 0), *TUCA_HOUSE("rise", loc(370), x=-2, z=-40))], sfx=[X("pop_b", w=370)])
S("restored", at(371), "streetN", [A("abuelaTuca", -2, -33, 0, "dotSmile")], wide(2, -30, side=-9, dist=38, h=17, ty=3, push=0.2),
  vfx=[props(*BAKERY(x=8, z=-20), *SCHOOL(), *TUCA_HOUSE(x=-2, z=-40), *FLAG(6, -12, glow=1.6), *FLAG(0, -22, glow=1.6), *FLAG(-6, -33, glow=1.6))])
S("standing", at(381), "streetN", [A("alcalde", -3, -10, 15, "blank", faces=[(388, "bigHappy")]), A("panadera", 1, -11, 0, "blank", faces=[(388, "laugh")]), A("cartero", 5, -10, -15, "blank", faces=[(388, "bigHappy")])],
  wide(1, -12, side=0, dist=18, h=5, ty=4.2, push=0.22), vfx=[props(*BAKERY(x=10, z=-24), *FLAG(7, -16, glow=1.4))],
  crowds=[crowd([-10, -30, 12, -15], 40, "water", 0, 0.6, 24, mood="cheer"), crowd([-10, -30, 12, -15], 26, "fire", 0, 0.6, 25, mood="cheer")], sfx=[X("crowd_cheer", w=388, dur="shot")])
S("thumb", at(390), "streetN", [A("abuelaTuca", 0, -6, 0, "dotSmile", clips=[("handUpQuick", 394)], faces=[(394, "bigHappy")])], close(0, -6, side=1.6, push=0.05), sfx=[X("pop_soft_in", w=394)])

# ================================================================ F. coda (397-440), late afternoon
S("tuesdays", at(397), "streetL", [A("panadera", 1, -9, -10, "deadpan")], wide(5, -18, side=-6, dist=20, h=6, ty=4.2, push=0.2),
  vfx=[props(*BAKERY("fall", loc(401), x=8, z=-22), *FLAG(4.5, -14, glow=0.6)), DUST([8, 1, -22])], crowds=TOWN(26, mood="calm", walk=0.5, z1=-30), sfx=[TRANS, X("pop", w=401, gain=-4)])
S("rebuilds", at(405), "streetL", [A("panadera", 1, -9, -10, "happyArcs")], wide(5, -18, side=6, dist=20, h=6, ty=4.2, push=0.2),
  vfx=[props(*BAKERY("rise", loc(407), x=8, z=-22), *FLAG(4.5, -14, glow=1.2))], crowds=TOWN(26, mood="calm", walk=0.5, z1=-30), sfx=[X("loading_soft", w=407, gain=-4)])
S("nobody", at(412), "streetL", [A("max", 0, -6, 10, "smug")], med(0, -6, push=0.22, whip=8),
  crowds=[crowd([3.5, -14, 10, -9], 8, "fire", -60, 0.4, 27, mood="cheer")] + TOWN(28, z1=-20), sound="whoosh")
S("allpieces", at(419), "streetL", [A("max", 0, -6, 0, "laugh"), A("alcalde", -3.5, -7, 20, "laugh"), A("cartero", 3.5, -7, -20, "bigHappy")],
  med(0, -6.5, side=0, dist=13, push=0.2), vfx=[props(*PIECES(-1.5, -4, seed=8)[:2])], crowds=TOWN(29, z1=-22), sfx=[POP(w=424)])
S("monday", at(425), "riverL", [], wide(6, -40, side=-14, dist=46, h=13, ty=3, push=0.22), vfx=[props(*moved(BARGE(6, -52) + TRUCK(6, -52, y=0.7), (0, 0, -10), 0, fr(432) - fr(425)))],
  crowds=[crowd([-16, -90, -10.5, -20], 14, "water", 90, 0, 3, walk=0.3, walkDir=0, bothWays=True)], sfx=[TRANS, X("splash", at=10, gain=-8)])
S("question", at(432), "streetL", [A("max", 0, -5, 0, "smug", clips=[("presentPlate", -990)])], close(0, -5, side=0.8, dist=8.4, push=0.05), vfx=[props(*CRATE(0.9, -3.2, y=2.4, s=1.2))])
S("subscribe", at(437), "streetL", [A("max", 0, -6, 0, "bigHappy", clips=[("wave", 437)])], med(0, -6, push=0.2), vfx=[props(*FLAG(2.5, -8, glow=1.4))], crowds=TOWN(30, z1=-20),
  sfx=[X("bell_pop", w=437)])

# every face stays alive: an actor left on one expression gets a second one half-way through the shot
for i, s in enumerate(shots):
    nxt = shots[i + 1]["cue"] if i + 1 < len(shots) else len(W) - 1
    if fr(nxt) - fr(s["cue"]) < 34 or nxt - s["cue"] < 2: continue
    for a in s["actors"]:
        if len(a["faces"]) == 1 and a["faces"][0]["v"] in PAIR:
            a["faces"].append({"word": s["cue"] + (nxt - s["cue"] + 1) // 2, "v": PAIR[a["faces"][0]["v"]]})
            if nxt - s["cue"] >= 6: a["faces"].append({"word": nxt - 1, "v": a["faces"][0]["v"]})

cues = [s["cue"] for s in shots]
assert cues == sorted(cues) and len(set(cues)) == len(cues), "cues must increase"
story = {"audio": "audio/camion-rojo.wav", "names": ["Max", "Pieces", "Tuca", "Grandma"], "sfx": [], "endHoldFrames": 32, "shots": shots}
json.dump(story, open(os.path.join(HERE, "story.json"), "w", encoding="utf-8"), indent=1)
print(f"{len(shots)} shots -> story.json; mean shot {W[-1]['end'] / len(shots):.2f} s")
