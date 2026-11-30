# Simulador aproximado de posiciones + validador de planos (línea de visión y cámara fuera de objetos)
import math, json, sys
import numpy as np
V = lambda x, y, z: np.array([x, y, z], float)
def unit(v): n = np.linalg.norm(v); return v / n if n > 1e-9 else v
Y0 = 0.2
M, D, W, K = V(33, Y0, -9.1), V(33, Y0, -2.9), V(36.4, Y0, -7.4), V(41.0, Y0, -5.0)
MI = V(26.5, Y0, -9.1); MAXE = V(35.4, Y0, -4.2); RS0 = V(31.5, 0, 10.6)
KW1, KH, KX, KP = V(36.6, Y0, -4.4), V(37.2, Y0, -10.8), V(37.3, Y0, -7.4), V(39.5, Y0, -6.9)
LI = V(26.5, Y0, -2.9)
n2 = unit(V(-0.74, 0, -0.67)); u2 = -n2; p2 = unit(V(0.67, 0, -0.74))
E2 = V(36.3, 0, 36.8) + n2 * 1.7; LS = E2 + n2 * 6.5; MS, ME = LS + p2 * 1.8, E2 + p2 * 1.8; LIE = E2 + u2 * 1.5
PARK = None
RE, KE, PE, XE = D, M, V(29.9, Y0, -6), V(36.1, Y0, -6)
MW, MB = V(37.4, Y0, -10.6), V(35.7, Y0, -8.6)
MFD = unit(V(0.35, 0, -1)); MLIE = MB + MFD * 1.9
def lerp(a, b, t0, t1, t): k = min(max((t - t0) / (t1 - t0), 0), 1); return a + (b - a) * k
def pos(nm, t):
    if nm == "Mia":
        if t < 2.4: return lerp(MI, M, 0, 2.4, t)
        if t < 31.6: return M
        if t < 33.8: return lerp(M, MI + V(-1.5, 0, -1), 31.6, 33.8, t)
        if t < 37: return None
        if t < 48: return M
        if t < 50.9: return lerp(MS, ME, 48, 50.9, t)
        if t < 54: return ME
        return None
    if nm == "Max":
        if t < 0.6: return K
        if t < 2.6: return lerp(K, W, 0.6, 2.6, t)
        if t < 6.8: return W
        if t < 7.2: return lerp(W, MAXE, 6.8, 7.2, t)
        if t < 10: return MAXE
        if t < 20.6: return W
        if t < 22.4: return lerp(W, K, 20.6, 22.4, t)
        if t < 27: return K
        if t < 37: return W
        if t < 43.6: return K
        if t < 45.2: return lerp(K, W, 43.6, 45.2, t)
        if t < 48: return W
        if t < 54: return None
        if t < 55.4: return W
        if t < 57.0: return MW
        if t < 57.5: return lerp(MW, MB, 57.0, 57.5, t)
        if t < 59.7: return MB
        return MLIE + V(0, -3.4, 0)
    if t >= 55.4 and nm in ("Pancho", "Rico", "Kevin", "Pixel"):
        return {"Pancho": PE, "Rico": RE, "Kevin": KE, "Pixel": XE}[nm]
    if nm == "Pancho": return D if 3 <= t < 10 else None
    if nm == "Rico":
        if t < 12.4 or t >= 18.2: return None
        if t < 12.6: return RS0
        return lerp(RS0, D, 12.6, 14.8, t)
    if nm == "Kevin":
        if t < 18 or t >= 27: return None
        if t < 21: return D
        if t < 22: return lerp(D, KW1, 21, 22, t)
        if t < 23.2: return lerp(KW1, KH, 22, 23.2, t)
        if t < 23.8: return KH
        if t < 24: return lerp(KH, KX, 23.8, 24, t)
        return lerp(KX, KP, 24, 24.25, t)
    if nm == "Pixel": return D if 27 <= t < 37.2 else None
    if nm == "Leo":
        if t < 37 or t >= 54: return None
        if t < 39: return lerp(LI, D, 37, 39, t)
        if t < 48: return D
        if t < 50.9: return lerp(LS, E2, 48, 50.9, t)
        if t < 52.6: return LIE + V(0, -3.4, 0)   # tirado
        return E2 + u2 * 0.6
NOMBRES = ["Mia", "Max", "Pancho", "Rico", "Kevin", "Pixel", "Leo"]
def head(nm, t):
    p = pos(nm, t)
    return None if p is None else p + V(0, 4.5, 0)
# obstáculos estáticos: (tipo, datos)
OBS = []
def cyl(x, z, r, y0, y1, nm): OBS.append(("c", x, z, r, y0, y1, nm))
for nm, x, z, umb in [("Mesa1", 33, -6, 0), ("Mesa2", 28.5, -12.5, 1), ("Mesa3", 28, 0.5, 1), ("Mesa4", 37.5, 2.5, 1)]:
    cyl(x, z, 1.9, 2.6, 3.1, nm + "Tapa"); cyl(x, z, 0.25, 0, 2.7, nm + "Pata")
    if umb: cyl(x, z, 3.5, 7.2, 9.0, nm + "Sombrilla"); cyl(x, z, 0.15, 3.2, 8.5, nm + "Palo")
cyl(39.3, -8.9, 1.2, 0, 3.3, "Barril")
cyl(27.2, -14.6, 0.3, 0, 9, "Poste"); cyl(27.2, 5.2, 0.3, 0, 9, "Poste2")
def dentro_static(q):
    x, y, z = q
    for o in OBS:
        _, ox, oz, r, y0, y1, nm = o
        if y0 <= y <= y1 and (x - ox) ** 2 + (z - oz) ** 2 <= r * r: return nm
    if x > 40.9 and -17 < z < 6 and y < 13: return "Fachada"
    if 39.0 < x and -14 < z < 2 and 9.0 < y < 10.2: return "Toldo"
    # casa 2: plano de fachada
    door = V(37.1, 0, 37.5)
    if np.dot(q - door, n2) < 0.2 and np.linalg.norm((q - door) * V(1, 0, 1)) < 14: return "Casa2"
    return None
def heli_box(t):
    if t < 9.8 or t > 18.2: return None
    k = min(max((t - 10) / 2.3, 0), 1); k = k * k * (3 - 2 * k)
    y = 26 * (1 - k)
    return (V(26.5, y, 11.7), V(40, y + 5.5, 15.3))
def dentro(q, t, ign=()):
    s = dentro_static(q)
    if s: return s
    hb = heli_box(t)
    if hb is not None and np.all(q >= hb[0]) and np.all(q <= hb[1]): return "Heli"
    for nm in NOMBRES:
        if nm in ign: continue
        p = pos(nm, t)
        if p is None: continue
        if p[1] < -1:  # tirado: caja baja
            c = p + V(0, 3.4, 0)
            if np.linalg.norm((q - c) * V(1, 0, 1)) < 1.6 and q[1] < 1.8: return nm
            continue
        if (q[0] - p[0]) ** 2 + (q[2] - p[2]) ** 2 < 1.25 ** 2 and p[1] - 0.1 <= q[1] <= p[1] + 5.9: return nm
    return None
PROPS = {"Pan": V(33, 3.2, -4.7), "Cuenta": V(33, 3.05, -5.0), "MesaMarca": V(33, 2.9, -6)}
def punto(sh, t):
    s = sh.get("s")
    if s:
        if s in NOMBRES: return head(s, t)
        if s == "Heli":
            hb = heli_box(t); return V(31, hb[0][1], 13.5) if hb is not None else None
        if s == "Consola":
            h = head("Pixel", t)
            return h + (V(-1.05, -1.95, 0) if t >= 55.4 else V(0, -1.95, -1.05))
        if s == "Ramo": return head("Leo", t) + V(0.4, -1.4, -0.8)
        if s == "MaxTirado": return MLIE + V(0, 1, 0)
        return PROPS[s]
    return np.array(sh["p"], float)
def campos(sh, t):
    base = punto(sh, t)
    if base is None: return None, None
    tgt = base + V(0, sh.get("ly", 0), 0)
    lt = t - sh["t0"]; du = sh["t1"] - sh["t0"]; u = min(max(lt / du, 0), 1); e = u * u * (3 - 2 * u)
    mv = sh.get("mov", "still"); k = 1
    if mv == "in": k = 1 - 0.12 * e
    elif mv == "out": k = 1 + 0.12 * e
    elif mv == "snap": k = (1.4 - 0.4 * (lt / 0.3)) if lt < 0.3 else 1 - 0.05 * (lt - 0.3) / max(du - 0.3, 0.1)
    if "cam" in sh: cp = tgt + (np.array(sh["cam"], float) - tgt) * k
    else: cp = tgt + unit(np.array(sh["d"], float)) * sh["dist"] * k
    return cp, tgt
def validar(planos, verbose=True):
    malos = []
    for sh in planos:
        probs = []
        subj = sh.get("s")
        ign = tuple(sh.get("ok", ()))
        for t in np.linspace(sh["t0"] + 0.02, sh["t1"] - 0.02, 4):
            cp, tgt = campos(sh, t)
            if cp is None: probs.append(f"t{t:.1f} sin sujeto"); continue
            d = dentro(cp, t)
            if d: probs.append(f"t{t:.1f} cam dentro de {d}")
            for nm in NOMBRES:
                h = head(nm, t)
                if h is not None and h[1] > 0 and np.linalg.norm(cp - h) < 2.0: probs.append(f"t{t:.1f} cam pegada a {nm}")
            # línea de visión (hasta 80% para no chocar con el sujeto)
            n = 30
            for i in range(1, n):
                q = cp + (tgt - cp) * (i / n) * 0.82
                b = dentro(q, t, ign=(subj,) + ign if subj else ign)
                if b and not (b.endswith("Tapa") and q[1] < tgt[1] - 0.6 and "mesa" in sh.get("ok", ())):
                    probs.append(f"t{t:.1f} tapa {b} ({i/n*0.82:.2f})"); break
        if probs:
            malos.append((sh["n"], sorted(set(probs))))
    if verbose:
        for n, p in malos: print(n, p[:4])
    return malos
def primer_plano(planos):
    out = []
    for sh in planos:
        subj = sh.get("s"); okk = sh.get("ok", ())
        fov = sh.get("fov", 50)
        hits = set()
        for t in np.linspace(sh["t0"] + 0.05, sh["t1"] - 0.05, 3):
            cp, tgt = campos(sh, t)
            if cp is None: continue
            dsub = np.linalg.norm(tgt - cp); dv = unit(tgt - cp)
            for nm in NOMBRES:
                if nm == subj or nm in okk: continue
                p = pos(nm, t)
                if p is None or p[1] < -1: continue
                for yy in (1.5, 3.0, 4.5):
                    q = p + V(0, yy, 0); w = q - cp; dist = np.linalg.norm(w)
                    ang = math.degrees(math.acos(max(-1, min(1, np.dot(unit(w), dv)))))
                    if dist < 1.05 * dsub and ang < fov * 0.5: hits.add(f"{nm}@{ang:.0f}°")
        if hits: out.append((sh["n"], sorted(hits)))
    for o in out: print("PRIMER PLANO", o)
    return out

def mesa_tapa(planos):
    """Avisa si la tapa de una mesa se mete entre la cámara y el pecho del sujeto."""
    out = []
    for sh in planos:
        subj = sh.get("s")
        if subj not in NOMBRES: continue
        for t in np.linspace(sh["t0"] + 0.05, sh["t1"] - 0.05, 3):
            cp, tgt = campos(sh, t)
            h = head(subj, t)
            if cp is None or h is None or h[1] < 0: continue
            pecho = h + V(0, -1.6, 0)
            for i in range(1, 25):
                q = cp + (pecho - cp) * (i / 25)
                b = dentro_static(q)
                if b and b.endswith("Tapa"):
                    out.append((sh["n"], f"t{t:.1f}")); break
    vistos = sorted(set(n for n, _ in out))
    for n in vistos: print("MESA TAPA PECHO en plano", n)
    return vistos
