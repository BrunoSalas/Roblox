# Genera Planos.lua y planos.json del short "Me dejó por uno con Robux".
# Marco de la Casa2: L(a, b, y) = E2 + n2*a + p2*b (+y);  D(a, b, c) = dirección n2*a + p2*b + arriba*c.
import json, math
n2 = (-0.74, -0.67); m = math.hypot(*n2); n2 = (n2[0] / m, n2[1] / m)
p2 = (0.67, -0.74); m = math.hypot(*p2); p2 = (p2[0] / m, p2[1] / m)
E2 = (36.3 + n2[0] * 1.7, 36.8 + n2[1] * 1.7)
def L(a, b, y=0): return (E2[0] + n2[0] * a + p2[0] * b, y, E2[1] + n2[1] * a + p2[1] * b)
def D(a, b, c): return (n2[0] * a + p2[0] * b, c, n2[1] * a + p2[1] * b)
# banca
BS = (10.5, 2.0, 18.2)
FB = (-0.5, -0.87); m = math.hypot(*FB); FB = (FB[0] / m, FB[1] / m)
SB = (-FB[1], FB[0])
def B(f, s, y): return (BS[0] + FB[0] * f + SB[0] * s, y, BS[2] + FB[1] * f + SB[1] * s)
def DB(f, s, c): return (FB[0] * f + SB[0] * s, c, FB[1] * f + SB[1] * s)
# Casa8 (aprox.; la puerta mira hacia n8)
n8 = (-0.919, -0.394); s8 = (-n8[1], n8[0])
def D8(n, s, c): return (n8[0] * n + s8[0] * s, c, n8[1] * n + s8[1] * s)

P = []
def sh(t0, t1, **k): P.append(dict(t0=t0, t1=t1, **k))
# ---- acto 1: la casa de Luna (0–14) ----
sh(0.0, 0.8, s="Max", d=D(1, 0.35, 0.25), dist=7.5, ly=-0.8, fov=58, mov="whip")
sh(0.8, 1.7, s="Max", d=D(-1, 0.3, 0.3), dist=5.2, ly=-0.8, fov=45, mov="in")
sh(1.7, 2.3, s="RamoMax", d=D(-0.7, 0.45, 0.5), dist=2.6, fov=45, mov="snap")
sh(2.3, 3.2, p=L(0.5, 0, 3.6), cam=L(12, -3.2, 5.6), fov=55, mov="out")
sh(3.2, 3.9, s="Max", d=D(-0.5, 0.85, 0.12), dist=4.6, ly=-0.4, fov=45, mov="snap")
sh(3.9, 4.7, p=L(1.2, 0, 4.0), cam=L(6.6, 4.6, 4.4), fov=50, mov="in")
sh(4.7, 5.4, s="Max", d=D(-0.55, -0.85, 0.22), dist=4.0, ly=-0.4, fov=42, mov="snap", dutch=7, shake=True)
sh(5.4, 6.0, p=L(1.6, 0, 3.2), cam=L(5.0, -3.6, 1.8), fov=55, mov="in")
sh(6.0, 6.9, s="Brad", d=D(1, -0.6, -0.22), dist=5.0, ly=0.2, fov=50, mov="in")
sh(6.9, 7.8, s="Max", d=D(-0.5, 0.85, 0.15), dist=4.4, ly=-0.4, fov=42, mov="still")
sh(7.8, 8.3, p=L(3.5, 0, 3.0), cam=L(4.0, -9.5, 4.2), fov=55, mov="in")
sh(8.3, 9.5, s="Luna", d=D(1, 0.55, 0.15), dist=4.4, ly=-0.5, fov=44, mov="still")
sh(9.5, 10.4, s="Max", d=D(-0.45, -0.9, 0.15), dist=4.2, ly=-0.4, fov=42, mov="in")
sh(10.4, 11.2, p=L(9.5, -8.5, 2.2), cam=L(3.6, -3.4, 4.2), fov=52, mov="out")
sh(11.2, 12.2, s="Llaves", d=D(1, -0.5, 0.3), dist=3.2, fov=45, mov="in", shake=True)
sh(12.2, 12.8, s="Brad", d=D(1, -0.5, 0.15), dist=4.2, ly=-0.4, fov=42, mov="in")
sh(12.8, 13.4, p=L(5.2, -1.0, 0.6), cam=L(2.8, -2.4, 1.4), fov=50, mov="still")
sh(13.4, 14.0, p=L(3.6, -0.2, 3.2), cam=L(8.8, 5.6, 6.0), fov=55, mov="out", dutch=5)
# ---- banca bajo la lluvia (14–20) ----
sh(14.0, 15.2, p=B(0.2, 0, 1.4), cam=B(1.6, -0.3, 15), fov=50, mov="in", rain=True)
sh(15.2, 16.1, s="Max", d=DB(1, -0.45, 0.15), dist=4.6, ly=-0.4, fov=44, mov="still", rain=True)
sh(16.1, 16.9, s="Marchitas", d=DB(1, 0.25, 0.6), dist=2.8, fov=45, mov="in", rain=True)
sh(16.9, 17.5, p=B(2.6, -0.4, 0.15), cam=B(4.4, -0.2, 1.3), fov=48, mov="in", rain=True)
sh(17.5, 18.5, s="Max", d=DB(1, 0.15, 0.2), dist=5.0, ly=-0.4, fov=45, mov="snap", rain=True)
sh(18.5, 20.0, s="Max", d=DB(1, 0.2, 0.15), dist=4.4, ly=-0.3, fov=42, mov="in", rain=True)
# ---- montaje de trabajos (20–30) ----
sh(20.0, 20.9, s="Max", d=D(1, -0.3, 0.3), dist=6.4, ly=0.8, fov=50, mov="in")
sh(20.9, 21.6, s="Masa", d=D(1, 0.6, -0.05), dist=4.5, fov=48, mov="snap")
sh(21.6, 22.6, p=L(-0.3, 16.0, 3.6), cam=L(5.0, 13.0, 4.8), fov=50, mov="out")
sh(22.6, 23.5, s="Max", d=D8(0.6, -0.8, 0.2), dist=7.0, ly=-0.6, fov=50, mov="in")
sh(23.5, 24.3, s="Patinete", d=D8(1, 0.1, 0.3), dist=6.5, ly=1.8, fov=50, mov="still")
sh(24.3, 25.4, s="Max", d=D8(-0.35, 1, 0.2), dist=4.6, ly=-0.5, fov=46, mov="in")
sh(25.4, 26.3, s="Max", d=D(1, 0.25, 0.2), dist=5.0, ly=-0.4, fov=45, mov="in")
sh(26.3, 27.1, s="Sofi", d=D(1, -0.4, 0.25), dist=5.0, ly=-0.4, fov=45, mov="snap")
sh(27.1, 28.0, s="Cafe", d=D(1, -0.35, 0.65), dist=2.4, fov=45, mov="in")
sh(28.0, 28.8, s="Max", d=D(1, -0.25, 0.15), dist=3.8, ly=-0.3, fov=42, mov="still")
sh(28.8, 29.4, s="Sofi", d=D(1, -0.3, 0.02), dist=4.4, ly=-0.2, fov=42, mov="in")
sh(29.4, 30.0, s="Pila", d=D(1, 0.25, 0.55), dist=3.6, ly=0.4, fov=45, mov="in")
# ---- acto 3: Max vuelve (30–40) ----
sh(30.0, 30.8, s="AutoMax", d=D(1, -0.3, 0.06), dist=7.0, ly=1.0, fov=50, mov="snap")
sh(30.8, 31.8, p=L(8.8, 4.0, 2.0), cam=L(17.0, -4.0, 5.5), fov=55, mov="still")
sh(31.8, 32.6, s="MaxTraje", d=D(1, 0.6, 0.35), dist=5.2, ly=-0.4, fov=45, mov="in")
sh(32.6, 33.4, s="MaxTraje", d=D(-0.3, 1, -0.25), dist=4.6, ly=0.3, fov=52, mov="in")
sh(33.4, 34.2, s="Luna", d=D(-0.6, 1, 0.15), dist=4.2, ly=-0.4, fov=44, mov="snap")
sh(34.2, 35.0, p=L(3.0, 3.0, 3.0), cam=L(0.2, -2.6, 5.0), fov=55, mov="in")
sh(35.0, 36.2, s="Luna", d=D(-0.1, -1, 0.18), dist=3.6, ly=-0.4, fov=44, mov="still")
sh(36.2, 37.4, s="Luna", d=D(0.1, -1, 0.15), dist=3.0, ly=-0.3, fov=42, mov="in")
sh(37.4, 38.4, s="MaxTraje", d=D(0.15, 1, 0.2), dist=4.0, ly=-0.4, fov=44, mov="still")
sh(38.4, 39.4, p=L(4.0, 4.8, 3.6), cam=L(0.4, -1.2, 4.8), fov=50, mov="in")
sh(39.4, 40.4, s="Sofi", d=D(1, -0.4, 0.15), dist=6.0, ly=-0.4, fov=45, mov="still")
# ---- el giro (40–50) ----
sh(40.4, 41.2, s="MaxTraje", d=D(-1, 0.2, 0.2), dist=5.5, ly=-0.5, fov=50, mov="whip")
sh(41.2, 42.0, s="Luna", d=D(-0.45, 1, 0.15), dist=3.2, ly=-0.4, fov=44, mov="snap", dutch=6)
sh(42.0, 42.8, p=L(3.6, 12.0, 3.5), cam=L(9.5, 9.0, 4.6), fov=50, mov="in")
sh(42.8, 43.6, s="Sofi", d=D(1, 0.5, 0.6), dist=4.6, ly=-0.4, fov=42, mov="snap")
sh(43.6, 44.6, p=L(2.3, 12.5, 3.6), cam=L(6.0, 20.5, 4.4), fov=48, mov="in")
sh(44.6, 45.8, s="MaxTraje", d=D(-1, -0.45, 0.25), dist=4.6, ly=-0.4, fov=45, mov="still")
sh(45.8, 46.8, s="Sofi", d=D(1, -0.7, 0.1), dist=3.0, ly=-0.3, fov=42, mov="in")
sh(46.8, 47.6, s="RamoNuevo", d=D(0.25, 1, 0.45), dist=2.8, fov=45, mov="snap")
sh(47.6, 48.5, s="Luna", d=D(0.5, 1, 0.12), dist=4.0, ly=-0.3, fov=42, mov="snap", dutch=7)
sh(48.5, 50.0, p=L(2.2, 12.6, 3.3), cam=L(10.0, 15.2, 6.0), fov=50, mov="out")
# ---- era alquilado (50–55) ----
sh(50.0, 50.9, s="Brad", d=D(1, -0.45, 0.35), dist=4.2, ly=-0.4, fov=45, mov="in")
sh(50.9, 51.8, s="Lambo", d=D(1, 0.35, 0.3), dist=13.0, ly=1.2, fov=50, mov="still", shake=True)
sh(51.8, 52.8, s="Brad", d=D(1, 0.15, 0.1), dist=3.4, ly=-0.3, fov=42, mov="snap", dutch=6, shake=True)
sh(52.8, 53.8, p=L(4.6, -8.5, 1.0), cam=L(1.6, -11.5, 2.4), fov=52, mov="in")
sh(53.8, 55.0, p=L(9.0, -8.0, 2.4), cam=L(14.5, -1.0, 7.0), fov=55, mov="out")
# ---- cierre (55–60) ----
sh(55.0, 60.0, p=L(5.0, 2.0, 3.0), cam=L(16.0, 8.0, 12.0), fov=60, mov="still", sky=True)

TOTAL = 60.0
for i, x in enumerate(P): x["n"] = i + 1
for a, b in zip(P, P[1:]): assert abs(a["t1"] - b["t0"]) < 1e-6, (a, b)
assert abs(P[-1]["t1"] - TOTAL) < 1e-6
def v(t): return "V(%.2f, %.2f, %.2f)" % t
def f(x):
    if isinstance(x, bool): return "true" if x else "false"
    if isinstance(x, str): return '"%s"' % x
    if isinstance(x, tuple): return v(x)
    return ("%.2f" % x).rstrip("0").rstrip(".") if isinstance(x, float) else str(x)
orden = ["n", "t0", "t1", "s", "p", "d", "cam", "dist", "ly", "fov", "mov", "dutch", "shake", "rain", "sky", "lock"]
lines = ["-- Planos del short \"Me dejó por uno con Robux\" (ModuleScript en ReplicatedStorage/ShortRobux/Planos). Generado por planos_gen.py",
         "local V = Vector3.new", "local P = {}", "P.total = %.1f" % TOTAL, "P.planos = {"]
for x in P:
    lines.append("\t{" + ", ".join("%s = %s" % (k, f(x[k])) for k in orden if k in x) + "},")
lines += ["}", "return P", ""]
open("Planos.lua", "w").write("\n".join(lines))
json.dump(P, open("../planos.json", "w"), indent=1)
d = [x["t1"] - x["t0"] for x in P]
print(len(P), "planos; media %.2f s; <0.95: %d; max %.2f" % (sum(d) / len(d), sum(1 for x in d if x < 0.95), max(d)))
