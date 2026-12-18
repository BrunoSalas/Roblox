# Versión FINAL de la Ciudad de Max (ya no whiteblocking): toma el plano de ciudad.py y lo viste.
# Materiales reales, techos a dos aguas en las casas, ventanas con vidrio, carteles en fachadas,
# muebles armados con piezas, árboles y palmeras mejores, faroles con luz e iluminación de tarde.
# Revisa: 0 solapes entre grupos y nada flotando. Salida: CiudadMax_Final.rbxlx
import runpy, sys, math, random
from collections import defaultdict
from xml.sax.saxutils import escape
sys.argv = ["ciudad.py", "/tmp/_blockout.rbxlx"]
C = runpy.run_path("ciudad.py")
P0, BLD, K = C["P"], C["BLD"], C["K"]
random.seed(11)
M = dict(liso=272, plastico=256, neon=288, madera=512, tablas=528, marmol=784, pizarra=800, concreto=816, granito=832,
         pavimento=836, ladrillo=848, adoquin=880, metal=1088, pasto=1280, hojas=1284, arena=1296, tela=1312, asfalto=1376,
         vidrio=1568, alfombra=2305, ceramica=2306, tejas=2307, tejas2=2308, cuero=2309, yeso=2310, goma=2311)
Q = []   # piezas finales
def pz(n, a, b, color, mat, g, forma=1, transp=0.0, col=True, refl=0.0, rot=None, luz=None, gui=None, clase="Part", tam=None):
    a = tuple(a); b = tuple(b)
    assert all(b[k] > a[k] + 1e-6 for k in range(3)), (n, a, b)
    Q.append(dict(n=n, a=a, b=b, c=tuple(int(v) for v in color), m=M[mat], g=g, f=forma, t=transp, col=col, r=refl, rot=rot, luz=luz, gui=gui, clase=clase, tam=tam))
def sub(p, fx0, fx1, fy0, fy1, fz0, fz1):
    """sub-caja por fracciones del AABB de p"""
    a, b = p["a"], p["b"]; d = [b[k] - a[k] for k in range(3)]
    return (a[0] + d[0] * fx0, a[1] + d[1] * fy0, a[2] + d[2] * fz0), (a[0] + d[0] * fx1, a[1] + d[1] * fy1, a[2] + d[2] * fz1)
def caja_abs(a, b, d0, d1):  # helper
    return a, b

# ------------------------------------------------------------------ edificios: datos escalados
B = {}
for g, d in BLD.items():
    B[g] = dict(d, x0=d["x0"] * K, x1=d["x1"] * K, z0=d["z0"] * K, z1=d["z1"] * K)
def edificio_de(x, z):
    for g, d in B.items():
        if d["x0"] <= x <= d["x1"] and d["z0"] <= z <= d["z1"]: return g, d
    return None, None
ESTILO = {   # muros, piso, techo
    "CASA_MAX": ((205, 222, 240), "yeso", (165, 120, 80), "tablas", (70, 95, 135)),
    "CASA_LEO": ((245, 225, 200), "yeso", (170, 125, 85), "tablas", (175, 75, 60)),
    "ESCUELA": ((190, 110, 85), "ladrillo", (205, 205, 195), "ceramica", None),
    "EXPEDIENTES": ((120, 80, 65), "ladrillo", (90, 60, 50), "alfombra", None),
    "COMISARIA": ((215, 225, 240), "yeso", (185, 190, 200), "ceramica", None),
    "SUPERMERCADO": ((235, 238, 230), "yeso", (238, 238, 235), "ceramica", None),
    "CAFE": ((200, 130, 95), "ladrillo", (225, 215, 200), "ceramica", None),
    "TIENDA": ((230, 225, 245), "yeso", (215, 215, 220), "ceramica", None),
    "METRO": ((180, 185, 190), "concreto", (150, 150, 155), "pizarra", None),
}
TECHOS_CASA = [(70, 95, 135), (175, 75, 60), (80, 120, 85), (110, 100, 95)]
def estilo(g):
    n = g[3:]
    if n in ESTILO: return ESTILO[n]
    if n.startswith("CASA"):
        k = hash(n) % 4
        return (None, "yeso", (165, 120, 80), "tablas", TECHOS_CASA[k])
    return (None, "yeso", (200, 200, 200), "ceramica", None)

# ------------------------------------------------------------------ orientación de muebles
def frente_hacia_centro(p):
    cx = (p["a"][0] + p["b"][0]) / 2; cz = (p["a"][2] + p["b"][2]) / 2
    g, d = edificio_de(cx, cz)
    if not d: return ("z", -1)
    rx = (d["x0"] + d["x1"]) / 2 - cx; rz = (d["z0"] + d["z1"]) / 2 - cz
    return ("x", 1 if rx > 0 else -1) if abs(rx) > abs(rz) else ("z", 1 if rz > 0 else -1)
def frente_corto(p):
    """el frente de un mueble largo mira por su eje corto, hacia el centro del cuarto"""
    a, b = p["a"], p["b"]
    e = "z" if (b[0] - a[0]) >= (b[2] - a[2]) else "x"
    cx = (a[0] + b[0]) / 2; cz = (a[2] + b[2]) / 2
    g, d = edificio_de(cx, cz)
    if not d: return (e, -1)
    if e == "z": return (e, 1 if (d["z0"] + d["z1"]) / 2 > cz else -1)
    return (e, 1 if (d["x0"] + d["x1"]) / 2 > cx else -1)
def lado_pared(p):
    """eje y signo hacia la pared más cercana del edificio"""
    cx = (p["a"][0] + p["b"][0]) / 2; cz = (p["a"][2] + p["b"][2]) / 2
    g, d = edificio_de(cx, cz)
    if not d: return ("z", 1)
    ops = [(p["a"][0] - d["x0"], ("x", -1)), (d["x1"] - p["b"][0], ("x", 1)), (p["a"][2] - d["z0"], ("z", -1)), (d["z1"] - p["b"][2], ("z", 1))]
    return min(ops)[1]
def frac(eje, s, f0, f1):
    """fracción a lo largo de un eje, medida desde el lado 's' (+1 = lado alto)"""
    return (1 - f1, 1 - f0) if s > 0 else (f0, f1)

def caja_en(p, eje, s, fA0, fA1, fy0, fy1, fT0=0.0, fT1=1.0):
    """fA* = fracción a lo largo de 'eje' contada desde el lado s; fT* = fracción en el otro eje horizontal"""
    a0, a1 = frac(eje, s, fA0, fA1)
    if eje == "x": return sub(p, a0, a1, fy0, fy1, fT0, fT1)
    return sub(p, fT0, fT1, fy0, fy1, a0, a1)

MUEBLES_COLOR = dict(madera=(150, 105, 70), clara=(200, 165, 120), oscuro=(45, 45, 50), metal=(160, 165, 170), blanco=(240, 240, 236))
def patas(p, g, alto_frac, color=(60, 60, 62), mat="metal", grosor=0.35):
    a, b = p["a"], p["b"]; h = (b[1] - a[1]) * alto_frac
    for x in (a[0], b[0] - grosor):
        for z in (a[2], b[2] - grosor):
            pz("Pata", (x, a[1], z), (x + grosor, a[1] + h, z + grosor), color, mat, g)

def tv_moderna(p):
    """Mueble bajo con cajones y patas, barra de sonido, consola, planta y TV de pantalla plana encendida."""
    g = p["g"]; a, b = p["a"], p["b"]
    e, s = frente_corto(p)                  # e = eje del frente (corto), s = hacia dónde mira
    if e == "z": U0, U1, D0, D1 = a[0], b[0], a[2], b[2]
    else: U0, U1, D0, D1 = a[2], b[2], a[0], b[0]
    Lu, Dd = U1 - U0, D1 - D0
    y0 = a[1]
    def box(n, u0, u1, v0, v1, w0, w1, color, mat, **kw):
        # w medido desde el fondo (0) hacia el frente (Dd)
        if s > 0: d0, d1 = D0 + w0, D0 + w1
        else: d0, d1 = D1 - w1, D1 - w0
        if e == "z": pz(n, (U0 + u0, y0 + v0, d0), (U0 + u1, y0 + v1, d1), color, mat, g, **kw)
        else: pz(n, (d0, y0 + v0, U0 + u0), (d1, y0 + v1, U0 + u1), color, mat, g, **kw)
    alto_m = 1.7; pata = 0.3
    blanco = (238, 236, 230); madera = (120, 85, 58); negro = (20, 20, 24)
    for u in (0.3, Lu - 0.6):
        for w in (0.15, Dd - 0.45):
            box("Pata", u, u + 0.3, 0, pata, w, w + 0.3, (40, 40, 42), "metal")
    box("Mueble", 0, Lu, pata, alto_m, 0, Dd - 0.08, blanco, "madera")
    box("Tapa", 0, Lu, alto_m, alto_m + 0.12, 0, Dd, madera, "madera")
    n = 3
    for k in range(n):
        u0 = k * Lu / n + 0.12; u1 = (k + 1) * Lu / n - 0.12
        box("Cajon", u0, u1, pata + 0.12, alto_m - 0.12, Dd - 0.08, Dd - 0.02, (228, 226, 220), "madera")
        um = (u0 + u1) / 2
        box("Tirador", um - 0.5, um + 0.5, alto_m - 0.42, alto_m - 0.32, Dd - 0.02, Dd, (60, 60, 62), "metal")
    yt = alto_m + 0.12
    # TV: base, cuello, marco y pantalla
    ancho = min(Lu * (0.66 if Lu > 5.5 else 0.92), 7.5); alto = ancho * 0.56
    um = Lu / 2
    box("BaseTV", um - 1.2, um + 1.2, yt, yt + 0.12, 0.15, 0.75, negro, "metal")
    box("Cuello", um - 0.25, um + 0.25, yt + 0.12, yt + 0.9, 0.3, 0.5, negro, "metal")
    vb = yt + 0.9
    box("Marco", um - ancho / 2, um + ancho / 2, vb, vb + alto, 0.25, 0.5, negro, "liso")
    box("Pantalla", um - ancho / 2 + 0.15, um + ancho / 2 - 0.15, vb + 0.15, vb + alto - 0.15, 0.5, 0.53, (10, 12, 18), "vidrio", refl=0.25)
    box("Imagen", um - ancho / 2 + 0.25, um + ancho / 2 - 0.25, vb + 0.25, vb + alto - 0.25, 0.53, 0.54, (60, 110, 170), "neon", transp=0.55, col=False)
    box("Logo", um - 0.3, um + 0.3, vb + 0.03, vb + 0.12, 0.5, 0.51, (200, 200, 205), "metal", col=False)
    box("Led", um + ancho / 2 - 0.5, um + ancho / 2 - 0.35, vb + 0.04, vb + 0.11, 0.5, 0.51, (255, 60, 60), "neon", col=False)
    # barra de sonido delante de la TV, consola y planta en las puntas
    box("BarraSonido", um - ancho * 0.3, um + ancho * 0.3, yt, yt + 0.3, Dd - 0.4, Dd - 0.08, (30, 30, 34), "tela")
    if Lu > 5.5:
        box("Consola", 0.3, 1.5, yt, yt + 0.35, 0.3, 1.2, (245, 245, 245), "liso")
        box("Maceta", Lu - 1.1, Lu - 0.3, yt, yt + 0.8, 0.3, 1.1, (230, 228, 222), "concreto")
        box("Hojas", Lu - 1.3, Lu - 0.1, yt + 0.8, yt + 2.0, 0.1, 1.3, (70, 145, 75), "hojas", forma=0)
    return True

NUM_CAJA = [0]
def caja_super(p):
    """Caja de supermercado: mostrador largo (en el sentido de la salida) con cinta, zona de embolsado,
    registradora con pantalla, terminal de tarjeta, banquito del cajero y poste con el número de caja."""
    NUM_CAJA[0] += 1
    g = p["g"]; a, b = p["a"], p["b"]
    cx = (a[0] + b[0]) / 2; cz = (a[2] + b[2]) / 2; y0 = a[1]
    x0, x1 = cx - 1.6, cx + 0.6              # mostrador de 2.2 de ancho
    z0, z1 = cz - 3.8, cz + 3.8              # 7.6 de largo, hacia la salida (-z)
    gris = (70, 75, 85); blanco = (236, 236, 232)
    pz("Zocalo", (x0 + 0.1, y0, z0 + 0.1), (x1 - 0.1, y0 + 0.3, z1 - 0.1), (40, 40, 44), "metal", g)
    pz("Mueble", (x0, y0 + 0.3, z0), (x1, y0 + 3.1, z1), gris, "metal", g)
    pz("Frente", (x0 - 0.05, y0 + 0.5, z0 + 0.3), (x0, y0 + 2.9, z1 - 0.3), blanco, "liso", g)
    pz("Cinta", (x0 + 0.15, y0 + 3.1, z0 + 3.2), (x1 - 0.15, y0 + 3.3, z1 - 0.2), (25, 25, 28), "goma", g)
    pz("Rodillo", (x0 + 0.1, y0 + 3.1, z0 + 3.0), (x1 - 0.1, y0 + 3.35, z0 + 3.2), (180, 180, 185), "metal", g)
    pz("Embolsado", (x0 + 0.15, y0 + 3.1, z0 + 0.2), (x1 - 0.15, y0 + 3.2, z0 + 3.0), (190, 195, 200), "metal", g)
    pz("Borde", (x0, y0 + 3.1, z0), (x1, y0 + 3.6, z0 + 0.2), (190, 195, 200), "metal", g)
    pz("Separador", (x0 + 0.3, y0 + 3.3, z1 - 2.0), (x1 - 0.3, y0 + 3.6, z1 - 1.8), (230, 200, 60), "plastico", g)
    # registradora del lado del cajero (+x)
    pz("Registradora", (x1 - 0.9, y0 + 3.1, z0 + 3.0), (x1 - 0.1, y0 + 3.6, z0 + 4.4), (35, 35, 38), "liso", g)
    pz("PiePantalla", (x1 - 0.6, y0 + 3.6, z0 + 3.55), (x1 - 0.4, y0 + 4.4, z0 + 3.75), (35, 35, 38), "metal", g)
    pz("Pantalla", (x1 - 0.75, y0 + 4.4, z0 + 3.2), (x1 - 0.55, y0 + 5.4, z0 + 4.1), (20, 20, 24), "liso", g)
    pz("ImagenCaja", (x1 - 0.55, y0 + 4.5, z0 + 3.3), (x1 - 0.53, y0 + 5.3, z0 + 4.0), (90, 200, 140), "neon", g, col=False)
    pz("Tarjetero", (x0 + 0.2, y0 + 3.1, z0 + 4.7), (x0 + 0.7, y0 + 3.5, z0 + 5.3), (30, 30, 33), "liso", g)
    # banquito del cajero
    pz("PataBanco", (x1 + 1.0, y0, cz - 0.6), (x1 + 1.3, y0 + 2.6, cz - 0.3), (60, 60, 62), "metal", g)
    pz("AsientoBanco", (x1 + 0.6, y0 + 2.6, cz - 1.0), (x1 + 1.7, y0 + 2.9, cz + 0.1), (40, 40, 44), "cuero", g)
    # poste con número de caja y luz arriba
    pz("PosteCaja", (x0 + 0.85, y0 + 3.6, z1 - 0.5), (x0 + 1.05, y0 + 8.0, z1 - 0.3), (190, 195, 200), "metal", g)
    pz("NumeroCaja", (x0 + 0.45, y0 + 8.0, z1 - 0.6), (x0 + 1.45, y0 + 9.4, z1 - 0.2), (220, 60, 60), "neon", g,
       gui=[gui_texto(5, str(NUM_CAJA[0]), (255, 255, 255)), gui_texto(2, str(NUM_CAJA[0]), (255, 255, 255))])
    return True

def detallar_mueble(p, nombre):
    g = p["g"]; a, b = p["a"], p["b"]
    W = [b[0] - a[0], b[1] - a[1], b[2] - a[2]]
    largo_x = W[0] >= W[2]
    col = p["c"]
    if nombre in ("Sofa", "Sillon"):
        e = "z" if largo_x else "x"
        cx = (a[0] + b[0]) / 2; cz = (a[2] + b[2]) / 2
        _, d = edificio_de(cx, cz)
        if d: sc = (1 if (d["z0"] + d["z1"]) / 2 > cz else -1) if e == "z" else (1 if (d["x0"] + d["x1"]) / 2 > cx else -1)
        else: sc = 1
        s = -sc   # el respaldo va del lado contrario al centro del cuarto
        pz("Base", *caja_en(p, e, s, 0, 1, 0, 0.42), [v * 0.8 for v in col], "tela", g)
        pz("Respaldo", *caja_en(p, e, s, 0, 0.28, 0.42, 1.0), [v * 0.9 for v in col], "tela", g)
        if e == "z":
            pz("Cojines", *sub(p, 0.12, 0.88, 0.42, 0.55, *frac("z", s, 0.28, 1.0)), col, "tela", g)
            pz("Brazo", *sub(p, 0, 0.12, 0.42, 0.72, *frac("z", s, 0.28, 1.0)), [v * 0.8 for v in col], "tela", g)
            pz("Brazo", *sub(p, 0.88, 1, 0.42, 0.72, *frac("z", s, 0.28, 1.0)), [v * 0.8 for v in col], "tela", g)
        else:
            pz("Cojines", *sub(p, *frac("x", s, 0.28, 1.0), 0.42, 0.55, 0.12, 0.88), col, "tela", g)
            pz("Brazo", *sub(p, *frac("x", s, 0.28, 1.0), 0.42, 0.72, 0, 0.12), [v * 0.8 for v in col], "tela", g)
            pz("Brazo", *sub(p, *frac("x", s, 0.28, 1.0), 0.42, 0.72, 0.88, 1), [v * 0.8 for v in col], "tela", g)
        return True
    if nombre in ("Mesa", "MesaRatona", "MesaCentro", "EscritorioProfe", "EscritorioMax", "EscritorioVale", "EscritorioJefe", "Escritorio", "Pupitre"):
        madera = MUEBLES_COLOR["oscuro"] if nombre == "Escritorio" else (col if nombre.startswith("Escritorio") or nombre == "Pupitre" else MUEBLES_COLOR["madera"])
        pz("Tablero", *sub(p, 0, 1, 0.9, 1.0, 0, 1), madera, "madera", g)
        patas(p, g, 0.9, (55, 55, 58), "metal", 0.3)
        if nombre in ("EscritorioMax", "EscritorioVale", "EscritorioJefe", "Escritorio", "EscritorioProfe"):
            pz("Cajonera", *sub(p, 0.68, 0.95, 0.1, 0.88, 0.1, 0.9), [v * 0.8 for v in madera], "madera", g)
        return True
    if nombre == "Silla":
        # respaldo del lado contrario a la mesa más cercana
        cx = (a[0] + b[0]) / 2; cz = (a[2] + b[2]) / 2
        mejor = None
        for q in P0:
            if q["g"].startswith("m_Mesa_") or q["g"].startswith("m_Mesa"):
                mx = (q["a"][0] + q["b"][0]) / 2; mz = (q["a"][2] + q["b"][2]) / 2
                d2 = (mx - cx) ** 2 + (mz - cz) ** 2
                if mejor is None or d2 < mejor[0]: mejor = (d2, mx - cx, mz - cz)
        if mejor and abs(mejor[1]) > abs(mejor[2]): e, s = "x", (-1 if mejor[1] > 0 else 1)
        elif mejor: e, s = "z", (-1 if mejor[2] > 0 else 1)
        else: e, s = "z", 1
        pz("Asiento", *sub(p, 0, 1, 0.48, 0.58, 0, 1), MUEBLES_COLOR["clara"], "madera", g)
        pz("Respaldo", *caja_en(p, e, s, 0, 0.15, 0.58, 1.0), MUEBLES_COLOR["clara"], "madera", g)
        patas(p, g, 0.48, (50, 50, 52), "metal", 0.18)
        return True
    if nombre == "TV":
        return tv_moderna(p)
    if nombre in ("Cama", "Catre"):
        e = "x" if not largo_x and False else ("x" if W[0] > W[2] else "z")
        s = lado_pared(p)[1] if lado_pared(p)[0] == e else 1
        pz("Base", *sub(p, 0, 1, 0, 0.35, 0, 1), MUEBLES_COLOR["madera"], "madera", g)
        pz("Colchon", *sub(p, 0.03, 0.97, 0.35, 0.6, 0.03, 0.97), (245, 245, 245), "tela", g)
        if e == "x":
            pz("Manta", *sub(p, *frac("x", -s, 0.0, 0.7), 0.6, 0.68, 0, 1), col, "tela", g)
            pz("Almohada", *sub(p, *frac("x", s, 0.08, 0.22), 0.6, 0.75, 0.12, 0.88), (250, 250, 255), "tela", g)
            if nombre == "Cama": pz("Cabecera", *sub(p, *frac("x", s, 0, 0.03), 0.35, 1.0, 0, 1), [v * 0.7 for v in MUEBLES_COLOR["madera"]], "madera", g)
        else:
            pz("Manta", *sub(p, 0, 1, 0.6, 0.68, *frac("z", -s, 0.0, 0.7)), col, "tela", g)
            pz("Almohada", *sub(p, 0.12, 0.88, 0.6, 0.75, *frac("z", s, 0.08, 0.22)), (250, 250, 255), "tela", g)
            if nombre == "Cama": pz("Cabecera", *sub(p, 0, 1, 0.35, 1.0, *frac("z", s, 0, 0.03)), [v * 0.7 for v in MUEBLES_COLOR["madera"]], "madera", g)
        return True
    if nombre == "Caja":
        return caja_super(p)
    if nombre in ("Mesada", "Barra", "Mostrador", "Recepcion"):
        cuerpo = {"Mesada": MUEBLES_COLOR["blanco"], "Barra": (120, 85, 60), "Mostrador": (140, 95, 65), "Recepcion": (90, 100, 130), "Caja": (70, 75, 85)}[nombre]
        pz("Cuerpo", *sub(p, 0.02, 0.98, 0, 0.92, 0.02, 0.98), cuerpo, "madera", g)
        pz("Encimera", *sub(p, 0, 1, 0.92, 1.0, 0, 1), (60, 62, 66) if nombre != "Mostrador" else (240, 238, 232), "granito" if nombre != "Mostrador" else "marmol", g)
        return True
    if nombre in ("Gondola", "Estante"):
        e = "x" if W[0] < W[2] else "z"      # eje corto
        base = (230, 230, 232)
        pz("Base", *sub(p, 0, 1, 0, 0.08, 0, 1), base, "metal", g)
        if e == "x": pz("Panel", *sub(p, 0.45, 0.55, 0.08, 1.0, 0, 1), base, "metal", g)
        else: pz("Panel", *sub(p, 0, 1, 0.08, 1.0, 0.45, 0.55), base, "metal", g)
        cols = [(220, 70, 60), (240, 200, 70), (70, 140, 210), (90, 180, 110), (240, 140, 60), (180, 100, 190)]
        niveles = [0.08, 0.32, 0.56, 0.8]
        for k, y0 in enumerate(niveles):
            pz("Repisa", *sub(p, 0, 1, y0 + 0.0, y0 + 0.03, 0, 1), base, "metal", g) if k > 0 else None
            n = max(2, int(max(W[0], W[2]) // 1.6))
            for j in range(n):
                f0 = j / n + 0.08 / n; f1 = (j + 1) / n - 0.08 / n
                c = cols[(j + k) % len(cols)]
                if e == "x":
                    pz("Productos", *sub(p, 0.05, 0.43, y0 + 0.03, y0 + 0.2, f0, f1), c, "liso", g)
                    pz("Productos", *sub(p, 0.57, 0.95, y0 + 0.03, y0 + 0.2, f0, f1), c, "liso", g)
                else:
                    pz("Productos", *sub(p, f0, f1, y0 + 0.03, y0 + 0.2, 0.05, 0.43), c, "liso", g)
                    pz("Productos", *sub(p, f0, f1, y0 + 0.03, y0 + 0.2, 0.57, 0.95), c, "liso", g)
        return True
    if nombre == "Heladeras":
        e, s = frente_corto(p)
        pz("Cuerpo", *caja_en(p, e, -s, 0, 0.8, 0, 1), (225, 228, 232), "metal", g)
        n = max(2, int(max(W[0], W[2]) // 4))
        for j in range(n):
            f0 = j / n + 0.01; f1 = (j + 1) / n - 0.01
            if e == "x": pz("Puerta", *sub(p, *frac("x", s, 0.0, 0.2), 0.04, 0.96, f0, f1), (190, 225, 245), "liso", g, transp=0.35)
            else: pz("Puerta", *sub(p, f0, f1, 0.04, 0.96, *frac("z", s, 0.0, 0.2)), (190, 225, 245), "liso", g, transp=0.35)
        return True
    if nombre in ("Pizarron", "Pizarra"):
        pz("Marco", *sub(p, 0, 1, 0, 1, 0, 1), (130, 95, 65), "madera", g)
        return "pizarra"
    if nombre == "Mapa":
        pz("Mapa", *sub(p, 0, 1, 0, 1, 0, 1), (245, 245, 245), "liso", g)
        return "mapa"
    if nombre in ("Archivero", "Casilleros"):
        e, s = frente_corto(p)
        color = (150, 155, 160) if nombre == "Archivero" else (110, 140, 190)
        pz("Cuerpo", *caja_en(p, e, -s, 0, 0.94, 0, 1), color, "metal", g)
        n = 3 if nombre == "Archivero" else max(2, int(max(W[0], W[2]) // 2))
        for j in range(n):
            if nombre == "Archivero":
                f = (j + 0.5) / n
                pz("Manija", *caja_en(p, e, s, 0, 0.06, f - 0.02, f + 0.02, 0.35, 0.65), (60, 60, 60), "metal", g)
            else:
                f0 = (j + 0.45) / n; f1 = (j + 0.55) / n
                if e == "x": pz("Rejilla", *sub(p, *frac("x", s, 0, 0.06), 0.75, 0.85, f0, f1), (60, 60, 60), "metal", g)
                else: pz("Rejilla", *sub(p, f0, f1, 0.75, 0.85, *frac("z", s, 0, 0.06)), (60, 60, 60), "metal", g)
        return True
    if nombre == "Molinetes":
        n = 4
        for j in range(n):
            f0 = j / (n - 1) * 0.9; f1 = f0 + 0.1
            if W[0] > W[2]: pz("Poste", *sub(p, f0, f1, 0, 1, 0, 1), (90, 95, 100), "metal", g)
            else: pz("Poste", *sub(p, 0, 1, 0, 1, f0, f1), (90, 95, 100), "metal", g)
        return True
    if nombre == "Bajada":
        for j in range(5):
            f0 = j / 5; f1 = (j + 1) / 5
            if W[0] > W[2]: pz("Escalon", *sub(p, 0, 1, 0, 1 - j * 0.18, f0, f1), (120, 120, 125), "concreto", g)
            else: pz("Escalon", *sub(p, f0, f1, 0, 1 - j * 0.18, 0, 1), (120, 120, 125), "concreto", g)
        return True
    if nombre == "Banca":
        pz("Asiento", *sub(p, 0, 1, 0.5, 0.65, 0, 1), MUEBLES_COLOR["clara"], "tablas", g)
        patas(p, g, 0.5, (50, 50, 52), "metal", 0.3)
        return True
    return False

def carro(p):
    """Auto hueco: ruedas, piso, puertas bajas, capó, baúl, 2 asientos lado a lado, parantes, techo y vidrios sin colisión."""
    g = p["g"]; a, b = p["a"], p["b"]; c = p["c"]
    lz = (b[2] - a[2]) > (b[0] - a[0])            # eje largo
    def S(fw0, fw1, fy0, fy1, fl0, fl1):          # fracciones: ancho, alto, largo
        return sub(p, fw0, fw1, fy0, fy1, fl0, fl1) if lz else sub(p, fl0, fl1, fy0, fy1, fw0, fw1)
    oscuro = [v * 0.75 for v in c]
    for (w0, w1) in ((0, 0.11), (0.89, 1)):
        for (l0, l1) in ((0.1, 0.28), (0.72, 0.9)):
            if w0 == 0:
                pz("Rueda", *S(0.02, 0.11, 0, 0.3, l0, l1), (25, 25, 25), "goma", g)
                pz("Llanta", *S(0.0, 0.02, 0.08, 0.22, l0 + 0.04, l1 - 0.04), (190, 190, 195), "metal", g)
            else:
                pz("Rueda", *S(0.89, 0.98, 0, 0.3, l0, l1), (25, 25, 25), "goma", g)
                pz("Llanta", *S(0.98, 1.0, 0.08, 0.22, l0 + 0.04, l1 - 0.04), (190, 190, 195), "metal", g)
    pz("Piso", *S(0.11, 0.89, 0.12, 0.26, 0, 1), (40, 40, 42), "metal", g)
    pz("Capo", *S(0.11, 0.89, 0.26, 0.5, 0.01, 0.28), c, "metal", g, refl=0.1)
    pz("Baul", *S(0.11, 0.89, 0.26, 0.5, 0.82, 1), c, "metal", g, refl=0.1)
    for (w0, w1) in ((0.11, 0.17), (0.83, 0.89)):
        pz("Puerta", *S(w0, w1, 0.26, 0.5, 0.28, 0.82), oscuro, "metal", g, refl=0.1)
    pz("Faro", *S(0.15, 0.3, 0.38, 0.46, 0, 0.01), (255, 245, 210), "neon", g)
    pz("Faro", *S(0.7, 0.85, 0.38, 0.46, 0, 0.01), (255, 245, 210), "neon", g)
    for (w0, w1) in ((0.2, 0.47), (0.53, 0.8)):
        pz("Asiento", *S(w0, w1, 0.26, 0.38, 0.45, 0.66), (45, 45, 50), "cuero", g)
        pz("Respaldo", *S(w0, w1, 0.38, 0.66, 0.66, 0.71), (45, 45, 50), "cuero", g)
    pz("Tablero", *S(0.15, 0.85, 0.5, 0.6, 0.32, 0.37), (35, 35, 38), "liso", g)
    pz("Volante", *S(0.27, 0.4, 0.5, 0.6, 0.37, 0.39), (30, 30, 30), "goma", g)
    for (w0, w1) in ((0.11, 0.15), (0.85, 0.89)):
        for (l0, l1) in ((0.3, 0.33), (0.76, 0.79)):
            pz("Parante", *S(w0, w1, 0.5, 0.93, l0, l1), oscuro, "metal", g)
    pz("Techo", *S(0.11, 0.89, 0.93, 1.0, 0.3, 0.79), c, "metal", g, refl=0.1)
    pz("Parabrisas", *S(0.15, 0.85, 0.5, 0.93, 0.3, 0.32), (150, 195, 225), "liso", g, transp=0.55, col=False)
    pz("Luneta", *S(0.15, 0.85, 0.5, 0.93, 0.77, 0.79), (150, 195, 225), "liso", g, transp=0.55, col=False)
    for (w0, w1) in ((0.11, 0.13), (0.87, 0.89)):
        pz("Ventanilla", *S(w0, w1, 0.5, 0.93, 0.33, 0.76), (150, 195, 225), "liso", g, transp=0.6, col=False)

def gui_texto(cara, texto, color=(255, 255, 255), fondo=None):
    return dict(cara=cara, texto=texto, color=color, fondo=fondo)

# ------------------------------------------------------------------ conversión pieza por pieza
GRUPOS0 = defaultdict(list)
for i, p in enumerate(P0): GRUPOS0[p["g"]].append(i)
hechos = set()
for gname, lista in GRUPOS0.items():
    ps = [P0[i] for i in lista]
    # árboles: tronco + 3 copas
    if gname.startswith("arbol"):
        tr = next(p for p in ps if p["n"] == "Tronco"); co = next(p for p in ps if p["n"] == "Copa")
        cx = (tr["a"][0] + tr["b"][0]) / 2; cz = (tr["a"][2] + tr["b"][2]) / 2
        pz("Tronco", (cx - 0.5, tr["a"][1], cz - 0.5), (cx + 0.5, tr["b"][1], cz + 0.5), (105, 80, 60), "madera", gname, forma=1)
        r = (co["b"][0] - co["a"][0]) / 2; y = co["a"][1]
        verde = random.choice([(75, 140, 70), (90, 155, 75), (65, 125, 65), (100, 150, 80)])
        pz("Copa", (cx - r, y, cz - r), (cx + r, y + 2 * r, cz + r), verde, "hojas", gname, forma=0)
        r2 = r * 0.7
        pz("Copa", (cx - r2 + r * 0.35, y + r * 0.9, cz - r2), (cx + r2 + r * 0.35, y + r * 0.9 + 2 * r2, cz + r2), [v * 1.08 for v in verde], "hojas", gname, forma=0)
        pz("Copa", (cx - r2 - r * 0.3, y + r * 0.7, cz - r2 + r * 0.2), (cx + r2 - r * 0.3, y + r * 0.7 + 2 * r2, cz + r2 + r * 0.2), [v * 0.92 for v in verde], "hojas", gname, forma=0)
        continue
    if gname.startswith("palmera"):
        tr = next(p for p in ps if p["n"] == "Tronco"); ho = next(p for p in ps if p["n"] == "Hojas"); co = next(p for p in ps if p["n"] == "Coco")
        cx = (tr["a"][0] + tr["b"][0]) / 2; cz = (tr["a"][2] + tr["b"][2]) / 2
        pz("Tronco", tr["a"], tr["b"], (150, 115, 80), "madera", gname)
        y0, y1 = ho["a"][1], ho["b"][1]
        pz("Hoja", (ho["a"][0], y0 + 0.3, cz - 0.7), (ho["b"][0], y1 - 0.3, cz + 0.7), (70, 145, 70), "hojas", gname)
        pz("Hoja", (cx - 0.7, y0 + 0.3, ho["a"][2]), (cx + 0.7, y1 - 0.3, ho["b"][2]), (80, 155, 75), "hojas", gname)
        pz("Copete", (cx - 1.4, y0, cz - 1.4), (cx + 1.4, y1, cz + 1.4), (65, 135, 65), "hojas", gname)
        pz("Coco", co["a"], co["b"], (110, 80, 50), "madera", gname, forma=0)
        continue
    if gname in ("cancha", "arco1", "arco2", "juegos", "tobogan", "columpio", "fuente", "suelo", "lago", "muelle"):
        continue
    if gname.startswith(("m_Molinetes", "m_Bajada")) or (gname.startswith("m_Mapa")):
        continue
    if gname.startswith(("auto",)):
        for p in ps: carro(p)
        continue
    for p in ps:
        n = p["n"]; g = gname; a, b = p["a"], p["b"]
        if p.get("clase") == "SpawnLocation":
            pz("SpawnLocation", a, b, (90, 130, 200), "liso", g, clase="SpawnLocation"); continue
        if g.startswith("m_"):
            nombre = g.split("_")[1]
            r = detallar_mueble(p, nombre)
            if r == "pizarra":
                cara = None
                Q[-1]["gui"] = None
                # tablero verde/negro encima del marco (mismo volumen, se marca con un texto)
                Q[-1]["c"] = (50, 75, 60) if nombre == "Pizarron" else (40, 50, 45)
                Q[-1]["m"] = M["pizarra"]
            elif r == "mapa":
                pass
            elif not r:
                pz(n, a, b, p["c"], "liso", g, transp=p["t"], col=p["col"])
            continue
        if g.startswith("ed_"):
            muros, mmat, piso_c, piso_m, techo_c = estilo(g)
            muro_c = muros or p["c"]
            if n == "Muro": pz(n, a, b, muro_c, mmat, g)
            elif n == "Vidrio": pz(n, a, b, (175, 215, 235), "liso", g, transp=0.45, refl=0.1)
            elif n == "Marco": pz(n, a, b, (245, 242, 235), "madera", g)
            elif n == "Piso" and g == "ed_METRO": continue
            elif n in ("Piso",): pz(n, a, b, piso_c, piso_m, g)
            elif n == "Losa": pz(n, a, b, piso_c, piso_m, g)
            elif n == "Escalon": pz(n, a, b, (150, 110, 75), "tablas", g)
            elif n == "Techo": pz(n, a, b, (150, 150, 155), "concreto", g)
            elif n == "Tabique": pz(n, a, b, (238, 235, 228), "yeso", g)
            elif n == "Toldo": pz(n, a, b, p["c"], "tela", g)
            elif n == "Barrote": pz(n, a, b, (70, 70, 75), "metal", g)
            else: pz(n, a, b, p["c"], "liso", g)
            continue
        if g.startswith("luz_"):
            pz("Lampara", a, b, (255, 244, 220), "neon", g, luz=dict(brillo=1.6, rango=24)); continue
        if g.startswith("reja"):
            pz("Barrote", a, b, (70, 70, 75), "metal", g); continue
        if g.startswith("farol"):
            if n == "Luz": pz("Luz", a, b, (255, 230, 170), "neon", g, luz=dict(brillo=1.2, rango=28))
            else: pz(n, a, b, (55, 58, 62), "metal", g)
            continue
        m = {"Suelo": ("pasto", (95, 150, 78)), "Avenida": ("asfalto", (58, 60, 64)), "Cruce": ("asfalto", (58, 60, 64)), "CruceEste": ("asfalto", (58, 60, 64)),
             "CruceOeste": ("asfalto", (58, 60, 64)), "CalleNS": ("asfalto", (58, 60, 64)), "AnilloNorte": ("asfalto", (58, 60, 64)),
             "AnilloSur": ("asfalto", (58, 60, 64)), "AnilloEste": ("asfalto", (58, 60, 64)), "AnilloOeste": ("asfalto", (58, 60, 64)),
             "Linea": ("liso", (240, 240, 235)), "Vereda": ("pavimento", (205, 202, 195)), "VeredaAnillo": ("pavimento", (205, 202, 195)),
             "Plaza": ("adoquin", (195, 180, 160)), "BaseFuente": ("marmol", (225, 222, 215)), "Columna": ("marmol", (225, 222, 215)),
             "Agua": ("liso", (90, 160, 210)), "Senda": ("adoquin", (190, 180, 165)), "SendaParque": ("adoquin", (190, 180, 165)),
             "Cerco": ("madera", (245, 245, 240)), "Arenero": ("arena", (230, 210, 165)), "Cancha": ("liso", (70, 130, 190)),
             "Estacionamiento": ("asfalto", (75, 77, 80)), "Lago": ("liso", (80, 150, 200)), "Mar": ("liso", (60, 140, 195)),
             "Muelle": ("tablas", (165, 125, 85)), "Paseo": ("tablas", (175, 135, 95)), "Arena": ("arena", (232, 212, 165)),
             "Colina": ("pasto", (85, 135, 72)), "Cable": ("liso", (25, 25, 25)), "Pilote": ("madera", (110, 85, 60)), "Tabla": ("tablas", (175, 135, 95)),
             "Rampa": ("tablas", (175, 135, 95)), "Torre": ("concreto", (200, 205, 215)), "Cornisa": ("concreto", (175, 178, 185)),
             "Entrada": ("vidrio", (60, 80, 100)), "Poste": ("metal", (60, 62, 66)), "Cruceta": ("madera", (130, 100, 75)),
             "Alcantarilla": ("metal", (60, 60, 62)), "Arco": ("metal", (245, 245, 245)), "Banca": ("tablas", (175, 130, 90)),
             "Kiosco": ("madera", (240, 200, 110)), "Helados": ("yeso", (250, 205, 220)), "Tacho": ("metal", (60, 105, 75)),
             "Hidrante": None, "Macetero": ("concreto", (170, 168, 165)), "Arbusto": ("hojas", (80, 145, 70)), "Roca": ("pizarra", (125, 125, 122)),
             "Boya": ("plastico", (240, 120, 50)), "Tela": ("tela", None), "Palo": ("metal", (240, 240, 240)), "Toalla": ("tela", None),
             "Red": ("tela", (245, 245, 245)), "Luces": ("metal", (35, 35, 38)), "Verde": ("neon", (90, 230, 110)), "Placa": ("metal", None),
             "Brazo": ("metal", (60, 62, 66)), "Cabina": ("liso", (200, 55, 55)), "TechoCabina": ("metal", (50, 50, 52)),
             "Buzon": ("metal", (50, 75, 150)), "Riel": ("metal", (80, 80, 85)), "Barrera": ("plastico", (240, 140, 50)),
             "Cono": ("plastico", (245, 130, 40)), "Bolardo": ("metal", (60, 62, 66)), "Pared": ("liso", None), "Banco": ("tablas", (175, 130, 90))}.get(n)
        if m is None:
            pz(n, a, b, p["c"], "liso" if p["m"] in (272, 256) else {1376: "asfalto", 1280: "pasto", 1568: "liso", 288: "neon", 512: "madera", 816: "concreto", 1296: "arena"}.get(p["m"], "liso"),
               g, forma=p["f"], transp=p["t"], col=p["col"])
        else:
            mat, color = m
            transp = p["t"]; refl = 0.0
            if n in ("Agua", "Lago", "Mar"): transp, refl = 0.25, 0.15
            pz(n, a, b, color or p["c"], mat, g, forma=p["f"], transp=transp, col=p["col"], refl=refl)
        if n == "Placa" and g.startswith("senal"):
            Q[-1]["gui"] = [gui_texto(5, "PARE"), gui_texto(2, "PARE")]

# ------------------------------------------------------------------ CANCHA de fútbol mejorada (junto a la escuela)
cp = next(p for p in P0 if p["n"] == "Cancha")
X0, _, Z0 = cp["a"]; X1, YC, Z1 = cp["b"]
G = "cancha"
BL = (250, 250, 250)
pz("Borde", (X0, 0, Z0), (X1, YC, Z1), (185, 95, 70), "concreto", G)                       # margen color ladrillo
ix0, ix1, iz0, iz1 = X0 + 4, X1 - 4, Z0 + 4, Z1 - 4                                          # campo
yC = YC + 0.08
pz("Campo", (ix0, YC, iz0), (ix1, yC, iz1), (60, 145, 80), "liso", G)
for k in range(8):                                                                           # franjas de pasto
    if k % 2: pz("Franja", (ix0 + k * (ix1 - ix0) / 8, yC, iz0), (ix0 + (k + 1) * (ix1 - ix0) / 8, yC + 0.01, iz1), (70, 158, 88), "liso", G, col=False)
yL0, yL1 = yC + 0.01, yC + 0.04
def linea(x0, x1, z0, z1): pz("Linea", (x0, yL0, z0), (x1, yL1, z1), BL, "liso", G, col=False)
w = 0.35
linea(ix0, ix1, iz0, iz0 + w); linea(ix0, ix1, iz1 - w, iz1); linea(ix0, ix0 + w, iz0, iz1); linea(ix1 - w, ix1, iz0, iz1)
xm = (ix0 + ix1) / 2; zm = (iz0 + iz1) / 2
linea(xm - w / 2, xm + w / 2, iz0, iz1)
# círculo central: disco blanco + disco verde encima (cilindros acostados en vertical)
ROTV = (0, -1, 0, 1, 0, 0, 0, 0, 1)
for dia, yy, color in ((13, yL0, BL), (12.3, yL0 + 0.015, (60, 145, 80))):
    pz("Circulo", (xm - dia / 2, yy, zm - dia / 2), (xm + dia / 2, yy + 0.02, zm + dia / 2), color, "liso", G, forma=2, col=False, rot=ROTV, tam=(0.02, dia, dia))
pz("Punto", (xm - 0.5, yL0 + 0.03, zm - 0.5), (xm + 0.5, yL0 + 0.05, zm + 0.5), BL, "liso", G, forma=2, col=False, rot=ROTV, tam=(0.02, 1, 1))
# áreas
for lado in (-1, 1):
    xg = ix0 if lado < 0 else ix1
    for (prof, ancho) in ((9, 22), (3.5, 12)):
        xa, xb = sorted((xg, xg - lado * prof))
        linea(xa, xb, zm - ancho / 2, zm - ancho / 2 + w); linea(xa, xb, zm + ancho / 2 - w, zm + ancho / 2)
        xl = xg - lado * prof
        linea(min(xl, xl + w * -lado), max(xl, xl + w * -lado), zm - ancho / 2, zm + ancho / 2)
    # arco: postes, travesaño, red al fondo y costados (fuera del campo, sobre el margen)
    ga = "arco%s" % ("Oeste" if lado < 0 else "Este")
    xf = xg + lado * 0.0
    xp0, xp1 = (xg - 0.4, xg) if lado < 0 else (xg, xg + 0.4)
    xr0, xr1 = (xg - 2.8, xg - 2.6) if lado < 0 else (xg + 2.6, xg + 2.8)
    for zz in (zm - 5.2, zm + 4.8):
        pz("Poste", (xp0, yC, zz), (xp1, yC + 7, zz + 0.4), BL, "metal", ga)
    pz("Travesano", (xp0, yC + 7, zm - 5.2), (xp1, yC + 7.4, zm + 5.2), BL, "metal", ga)
    pz("Red", (xr0, yC, zm - 5.2), (xr1, yC + 7, zm + 5.2), (240, 240, 240), "tela", ga, transp=0.6)
    xa, xb = (xr1, xp0) if lado < 0 else (xp1, xr0)
    pz("RedTecho", (xa, yC + 7, zm - 5.2), (xb, yC + 7.2, zm + 5.2), (240, 240, 240), "tela", ga, transp=0.6)
    for zz in (zm - 5.2, zm + 5.0):
        pz("RedLado", (xa, yC, zz), (xb, yC + 7, zz + 0.2), (240, 240, 240), "tela", ga, transp=0.6)
# reja perimetral (postes + malla) con entrada del lado de la escuela (+z)
gr = "reja_cancha"
alto = 9
def tramo_x(x0, x1, z):
    pz("Malla", (x0, YC, z - 0.06), (x1, YC + alto, z + 0.06), (200, 205, 210), "metal", gr, transp=0.7)
def tramo_z(x, z0, z1):
    pz("Malla", (x - 0.06, YC, z0), (x + 0.06, YC + alto, z1), (200, 205, 210), "metal", gr, transp=0.7)
fx0, fx1, fz0, fz1 = X0 + 0.6, X1 - 0.6, Z0 + 0.6, Z1 - 0.6
entrada = (xm - 4, xm + 4)
tramo_x(fx0 + 0.3, entrada[0], fz1); tramo_x(entrada[1], fx1 - 0.3, fz1)
tramo_x(fx0 + 0.3, fx1 - 0.3, fz0); tramo_z(fx0, fz0 + 0.3, fz1 - 0.3); tramo_z(fx1, fz0 + 0.3, fz1 - 0.3)
n = int((fx1 - fx0) // 6)
for k in range(n + 1):
    x = fx0 + k * (fx1 - fx0) / n
    for z in (fz0, fz1):
        if entrada[0] - 0.4 < x < entrada[1] + 0.4 and z == fz1: continue
        pz("PosteReja", (x - 0.3, YC, z - 0.3), (x + 0.3, YC + alto + 0.4, z + 0.3), (90, 95, 100), "metal", gr)
n = int((fz1 - fz0) // 6)
for k in range(1, n):
    z = fz0 + k * (fz1 - fz0) / n
    for x in (fx0, fx1):
        pz("PosteReja", (x - 0.3, YC, z - 0.3), (x + 0.3, YC + alto + 0.4, z + 0.3), (90, 95, 100), "metal", gr)
for x in entrada:
    pz("PosteReja", (x - 0.3, YC, fz1 - 0.3), (x + 0.3, YC + alto + 0.4, fz1 + 0.3), (90, 95, 100), "metal", gr)
# bancos de suplentes (entre la reja y la línea, lado de la escuela)
for xb in (xm - 14, xm + 6):
    gb = "suplentes%d" % int(xb)
    pz("Asiento", (xb, YC, iz1 + 1.0), (xb + 8, YC + 2.4, iz1 + 2.6), (60, 90, 160), "plastico", gb)
    pz("Respaldo", (xb, YC + 2.4, iz1 + 2.2), (xb + 8, YC + 4.2, iz1 + 2.6), (60, 90, 160), "plastico", gb)
# torres de luz en las 4 esquinas (dentro de la reja)
for (x, z) in ((ix0 - 2.2, iz0 - 2.2), (ix1 + 2.2, iz0 - 2.2), (ix0 - 2.2, iz1 + 2.2), (ix1 + 2.2, iz1 + 2.2)):
    gt = "torreLuz%d_%d" % (int(x), int(z))
    pz("Poste", (x - 0.4, YC, z - 0.4), (x + 0.4, YC + 22, z + 0.4), (90, 95, 100), "metal", gt)
    pz("Foco", (x - 1.6, YC + 22, z - 1.0), (x + 1.6, YC + 24, z + 1.0), (255, 245, 215), "neon", gt, luz=dict(brillo=2.0, rango=45))
# gradas afuera, del lado sur (entre la cancha y la vereda)
gg = "gradas"
for k in range(3):
    pz("Grada", (X0 + 8, 0, Z0 - 1.4 * (k + 1)), (X1 - 8, 1.0 * (3 - k), Z0 - 1.4 * k), (170, 172, 178), "concreto", gg)
pz("Pelota", (xm - 0.8, yC, zm - 0.8), (xm + 0.8, yC + 1.6, zm + 0.8), (250, 250, 250), "liso", "pelota", forma=0)

# ------------------------------------------------------------------ PARQUE DE JUEGOS (entre las casas)
ar = next(p for p in P0 if p["n"] == "Arenero")
X0, _, Z0 = ar["a"]; X1, _, Z1 = ar["b"]
GJ = "parqueJuegos"
def rotZ(t): c, s_ = math.cos(t), math.sin(t); return (c, -s_, 0, s_, c, 0, 0, 0, 1)
def rotX(t): c, s_ = math.cos(t), math.sin(t); return (1, 0, 0, 0, c, -s_, 0, s_, c)
def girada(n, centro, tam, rot, color, mat, g, **kw):
    """pieza girada: la caja de revisión es la envolvente de la pieza girada"""
    R = rot; hx, hy, hz = tam[0] / 2, tam[1] / 2, tam[2] / 2
    ex = abs(R[0]) * hx + abs(R[1]) * hy + abs(R[2]) * hz
    ey = abs(R[3]) * hx + abs(R[4]) * hy + abs(R[5]) * hz
    ez = abs(R[6]) * hx + abs(R[7]) * hy + abs(R[8]) * hz
    cx, cy, cz = centro
    pz(n, (cx - ex, cy - ey, cz - ez), (cx + ex, cy + ey, cz + ez), color, mat, g, rot=rot, tam=tam, **kw)
yP = 0.3
pz("PisoGoma", (X0, 0, Z0), (X1, yP, Z1), (70, 140, 95), "goma", GJ)
# arenero con borde de madera en la esquina
ax0, ax1, az0, az1 = X0 + 2, X0 + 13, Z0 + 2, Z0 + 12
for (a_, b_) in (((ax0, yP, az0), (ax1, yP + 1.0, az0 + 0.6)), ((ax0, yP, az1 - 0.6), (ax1, yP + 1.0, az1)),
                 ((ax0, yP, az0 + 0.6), (ax0 + 0.6, yP + 1.0, az1 - 0.6)), ((ax1 - 0.6, yP, az0 + 0.6), (ax1, yP + 1.0, az1 - 0.6))):
    pz("BordeArenero", a_, b_, (160, 120, 80), "madera", "arenero")
pz("Arena", (ax0 + 0.6, yP, az0 + 0.6), (ax1 - 0.6, yP + 0.6, az1 - 0.6), (235, 215, 165), "arena", "arenero")
pz("Balde", (ax0 + 3, yP + 0.6, az0 + 3), (ax0 + 3.8, yP + 1.4, az0 + 3.8), (230, 70, 70), "plastico", "arenero")
pz("Pala", (ax0 + 5, yP + 0.6, az0 + 5), (ax0 + 6.4, yP + 0.75, az0 + 5.4), (70, 120, 220), "plastico", "arenero")
# tobogán: torre con 4 postes, plataforma, techo, escalera y rampa inclinada
tx0, tz0 = X0 + 4, Z1 - 12; tx1, tz1 = tx0 + 6, tz0 + 6
GT = "toboganTorre"
for x in (tx0, tx1 - 0.6):
    for z in (tz0, tz1 - 0.6):
        pz("Poste", (x, yP, z), (x + 0.6, yP + 11, z + 0.6), (230, 80, 70), "metal", GT)
pz("Plataforma", (tx0 + 0.6, yP + 6, tz0 + 0.6), (tx1 - 0.6, yP + 6.5, tz1 - 0.6), (240, 200, 70), "plastico", GT)
pz("Techo", (tx0 - 0.4, yP + 11, tz0 - 0.4), (tx1 + 0.4, yP + 11.6, tz1 + 0.4), (70, 130, 210), "plastico", GT)
pz("Baranda", (tx0 + 0.6, yP + 6.5, tz1 - 0.9), (tx1 - 0.6, yP + 8.5, tz1 - 0.6), (240, 200, 70), "plastico", GT)
pz("Baranda", (tx0 + 0.6, yP + 6.5, tz0 + 0.6), (tx1 - 0.6, yP + 8.5, tz0 + 0.9), (240, 200, 70), "plastico", GT)
# escalera de peldaños por el lado -x
for k in range(6):
    y = yP + 0.9 + k * 1.0
    pz("Peldano", (tx0 - 1.2, y, tz0 + 1.6), (tx0, y + 0.3, tz1 - 1.6), (90, 95, 100), "metal", GT)
for z in (tz0 + 1.3, tz1 - 1.6):
    pz("Larguero", (tx0 - 1.2, yP, z), (tx0 - 0.9, yP + 7.2, z + 0.3), (90, 95, 100), "metal", GT)
# rampa del tobogán hacia +x, inclinada
L = 10.0; ang = math.atan2(6.2, L)
largo = math.hypot(L, 6.2)
cx = tx1 + L / 2; cy = yP + 6.5 / 2 + 0.2; cz = (tz0 + tz1) / 2
girada("Rampa", (cx, cy, cz), (largo, 0.3, 2.6), rotZ(-ang), (240, 200, 70), "plastico", "toboganRampa")
for dz in (-1.45, 1.45):
    girada("Borde", (cx, cy + 0.45, cz + dz), (largo, 0.9, 0.3), rotZ(-ang), (230, 80, 70), "plastico", "toboganRampa")
# columpios: 4 postes, viga, 2 asientos con cadenas
sx0, sz0 = X1 - 13, Z1 - 11
sx1, sz1 = sx0 + 12, sz0 + 6
GC = "columpios"
for x in (sx0, sx1 - 0.6):
    for z in (sz0, sz1 - 0.6):
        pz("Poste", (x, yP, z), (x + 0.6, yP + 10, z + 0.6), (60, 120, 200), "metal", GC)
pz("Viga", (sx0, yP + 10, sz0), (sx1, yP + 10.6, sz1), (60, 120, 200), "metal", GC)
for xm_ in (sx0 + 3.6, sx0 + 8.4):
    zc = (sz0 + sz1) / 2
    for dz in (-0.9, 0.9):
        pz("Cadena", (xm_ - 0.06, yP + 2.6, zc + dz - 0.06), (xm_ + 0.06, yP + 10, zc + dz + 0.06), (150, 150, 155), "metal", GC)
    pz("Asiento", (xm_ - 0.8, yP + 2.3, zc - 1.1), (xm_ + 0.8, yP + 2.6, zc + 1.1), (30, 30, 34), "goma", GC)
# subibaja
bx, bz = X0 + 19, Z0 + 5
pz("Pivote", (bx - 0.6, yP, bz - 0.6), (bx + 0.6, yP + 1.6, bz + 0.6), (90, 95, 100), "metal", "subibaja")
girada("Tabla", (bx, yP + 2.2, bz), (10, 0.35, 1.2), rotZ(0.12), (230, 80, 70), "madera", "subibaja")
# calesita
mx, mz = X1 - 7, Z0 + 7
ROTV = (0, -1, 0, 1, 0, 0, 0, 0, 1)
pz("Calesita", (mx - 3.5, yP, mz - 3.5), (mx + 3.5, yP + 0.5, mz + 3.5), (240, 200, 70), "plastico", "calesita", forma=2, rot=ROTV, tam=(0.5, 7, 7))
pz("Eje", (mx - 0.3, yP + 0.5, mz - 0.3), (mx + 0.3, yP + 3.5, mz + 0.3), (90, 95, 100), "metal", "calesita")
for (dx, dz) in ((2.4, 0), (-2.4, 0), (0, 2.4), (0, -2.4)):
    pz("Manija", (mx + dx - 0.15, yP + 0.5, mz + dz - 0.15), (mx + dx + 0.15, yP + 2.8, mz + dz + 0.15), (230, 80, 70), "metal", "calesita")
# caballitos de resorte
for (x, z, c) in ((X0 + 20, Z0 + 15, (240, 140, 60)), (X0 + 25, Z0 + 15, (120, 190, 110))):
    gq = "resorte%d" % int(x)
    pz("Resorte", (x - 0.3, yP, z - 0.3), (x + 0.3, yP + 1.4, z + 0.3), (150, 150, 155), "metal", gq)
    pz("Cuerpo", (x - 0.6, yP + 1.4, z - 1.3), (x + 0.6, yP + 2.6, z + 1.3), c, "plastico", gq)
    pz("Cabeza", (x - 0.5, yP + 2.6, z + 0.6), (x + 0.5, yP + 3.6, z + 1.5), c, "plastico", gq)
# cerco bajo de madera con entrada del lado +x
gf = "cercoJuegos"
def tablas_x(x0, x1, z):
    pz("Riel", (x0, yP + 1.4, z - 0.1), (x1, yP + 1.7, z + 0.1), (245, 245, 240), "madera", gf)
    pz("Riel", (x0, yP + 2.6, z - 0.1), (x1, yP + 2.9, z + 0.1), (245, 245, 240), "madera", gf)
def tablas_z(x, z0, z1):
    pz("Riel", (x - 0.1, yP + 1.4, z0), (x + 0.1, yP + 1.7, z1), (245, 245, 240), "madera", gf)
    pz("Riel", (x - 0.1, yP + 2.6, z0), (x + 0.1, yP + 2.9, z1), (245, 245, 240), "madera", gf)
e0, e1 = (Z0 + Z1) / 2 - 3, (Z0 + Z1) / 2 + 3
fx0, fx1, fz0, fz1 = X0 + 0.4, X1 - 0.4, Z0 + 0.4, Z1 - 0.4
tablas_x(fx0 + 0.2, fx1 - 0.2, fz0); tablas_x(fx0 + 0.2, fx1 - 0.2, fz1); tablas_z(fx0, fz0 + 0.2, fz1 - 0.2)
tablas_z(fx1, fz0 + 0.2, e0); tablas_z(fx1, e1, fz1 - 0.2)
postes = []
for k in range(int((fx1 - fx0) // 3) + 1):
    x = fx0 + k * (fx1 - fx0) / int((fx1 - fx0) // 3)
    postes += [(x, fz0), (x, fz1)]
for k in range(1, int((fz1 - fz0) // 3)):
    z = fz0 + k * (fz1 - fz0) / int((fz1 - fz0) // 3)
    postes.append((fx0, z))
    if not (e0 - 0.3 < z < e1 + 0.3): postes.append((fx1, z))
postes += [(fx1, e0), (fx1, e1)]
for (x, z) in postes:
    pz("Estaca", (x - 0.2, yP, z - 0.2), (x + 0.2, yP + 3.3, z + 0.2), (245, 245, 240), "madera", gf)
pz("Cartel", (fx1 + 0.3, yP + 4.0, e0 - 0.5), (fx1 + 0.5, yP + 6.0, e1 + 0.5), (60, 120, 70), "madera", gf,
   gui=[gui_texto(0, "PARQUE DE JUEGOS", (255, 240, 200))])
pz("PosteCartel", (fx1 + 0.3, yP, e0 - 0.5), (fx1 + 0.5, yP + 4.0, e0 - 0.3), (245, 245, 240), "madera", gf)
pz("PosteCartel", (fx1 + 0.3, yP, e1 + 0.3), (fx1 + 0.5, yP + 4.0, e1 + 0.5), (245, 245, 240), "madera", gf)
# bancas para los papás
for (x, z) in ((X0 + 16, Z1 - 3), (X0 + 26, Z1 - 3)):
    gb = "bancaJuegos%d" % int(x)
    pz("Asiento", (x, yP, z - 0.8), (x + 5, yP + 2.2, z + 0.8), (175, 130, 90), "tablas", gb)
    pz("Respaldo", (x, yP + 2.2, z + 0.4), (x + 5, yP + 4.0, z + 0.8), (175, 130, 90), "tablas", gb)

# ------------------------------------------------------------------ FUENTE de la plaza (redonda, dos niveles, con chorros)
col0 = next(p for p in P0 if p["n"] == "Columna")
FX = (col0["a"][0] + col0["b"][0]) / 2; FZ = (col0["a"][2] + col0["b"][2]) / 2
yb = next(p for p in P0 if p["n"] == "Plaza")["b"][1]
GF = "fuentePlaza"
ROTV = (0, -1, 0, 1, 0, 0, 0, 0, 1)
def disco(n, d, y0, h, color, mat, g, **kw):
    pz(n, (FX - d / 2, y0, FZ - d / 2), (FX + d / 2, y0 + h, FZ + d / 2), color, mat, g, forma=2, rot=ROTV, tam=(h, d, d), **kw)
PIEDRA = (226, 222, 212); AGUAc = (95, 170, 215)
disco("Solado", 26, yb, 0.06, (175, 160, 140), "adoquin", "fuenteSolado", col=False)
disco("AnilloSolado", 24, yb + 0.06, 0.04, (205, 195, 175), "marmol", "fuenteSolado", col=False)
disco("Escalon", 17, yb, 0.5, PIEDRA, "marmol", GF)
disco("Pileta", 15, yb + 0.5, 1.8, PIEDRA, "marmol", GF)
disco("Agua", 13.6, yb + 2.3, 0.05, AGUAc, "liso", GF, transp=0.3, refl=0.2, col=False)
disco("Pedestal", 2.6, yb + 2.3, 3.2, PIEDRA, "marmol", GF)
disco("Plato", 7, yb + 5.5, 0.6, PIEDRA, "marmol", GF)
disco("AguaPlato", 6.2, yb + 6.1, 0.05, AGUAc, "liso", GF, transp=0.3, refl=0.2, col=False)
disco("Columna", 1.2, yb + 6.1, 2.4, PIEDRA, "marmol", GF)
disco("PlatoChico", 3.2, yb + 8.5, 0.4, PIEDRA, "marmol", GF)
pz("Remate", (FX - 0.7, yb + 8.9, FZ - 0.7), (FX + 0.7, yb + 10.3, FZ + 0.7), PIEDRA, "marmol", GF, forma=0)
# chorros: hilos de agua que caen del plato al estanque (sin colisión)
for k in range(8):
    t = k * math.pi / 4
    x = FX + math.cos(t) * 3.3; z = FZ + math.sin(t) * 3.3
    pz("Chorro", (x - 0.12, yb + 2.35, z - 0.12), (x + 0.12, yb + 5.5, z + 0.12), (170, 215, 245), "neon", GF, transp=0.55, col=False)
for k in range(4):
    t = k * math.pi / 2 + math.pi / 4
    x = FX + math.cos(t) * 1.35; z = FZ + math.sin(t) * 1.35
    pz("Chorro", (x - 0.1, yb + 6.15, z - 0.1), (x + 0.1, yb + 8.5, z + 0.1), (170, 215, 245), "neon", GF, transp=0.55, col=False)
pz("Surtidor", (FX - 0.15, yb + 10.3, FZ - 0.15), (FX + 0.15, yb + 12.5, FZ + 0.15), (190, 225, 250), "neon", GF, transp=0.5, col=False)
# luces dentro del estanque
for k in range(4):
    t = k * math.pi / 2
    x = FX + math.cos(t) * 5.5; z = FZ + math.sin(t) * 5.5
    pz("LuzAgua", (x - 0.3, yb + 2.3, z - 0.3), (x + 0.3, yb + 2.4, z + 0.3), (200, 235, 255), "neon", GF, col=False, luz=dict(brillo=0.8, rango=10))
# 4 canteros con flores alrededor
for k in range(4):
    t = k * math.pi / 2
    x = FX + math.cos(t) * 11; z = FZ + math.sin(t) * 11
    gc = "cantero%d" % k
    pz("Cantero", (x - 1.4, yb, z - 1.4), (x + 1.4, yb + 1.2, z + 1.4), PIEDRA, "marmol", gc)
    pz("Tierra", (x - 1.1, yb + 1.2, z - 1.1), (x + 1.1, yb + 1.3, z + 1.1), (95, 70, 50), "pasto", gc)
    for j, c in enumerate(((240, 90, 120), (250, 210, 70), (190, 120, 230), (250, 250, 250))):
        fx = x + (-0.5 if j % 2 else 0.5); fz = z + (-0.5 if j < 2 else 0.5)
        pz("Flor", (fx - 0.45, yb + 1.3, fz - 0.45), (fx + 0.45, yb + 2.2, fz + 0.45), c, "liso", gc, forma=0)

# ------------------------------------------------------------------ METRO: entrada con molinetes, escalera bajo tierra y andén con tren
dm = B["ed_METRO"]
MX0, MX1, MZ0, MZ1 = dm["x0"], dm["x1"], dm["z0"], dm["z1"]
tK = 0.8 * K
ix0, ix1, iz0, iz1 = MX0 + tK, MX1 - tK, MZ0 + tK, MZ1 - tK
xm = (MX0 + MX1) / 2
hx0, hx1 = xm - 4, xm + 4                    # hueco de la escalera
hz1 = iz1 - 8.8; hz0 = hz1 - 24              # la escalera baja hacia -z
YF = -14.0                                   # piso del andén
def rect_menos_hueco(x0, x1, z0, z1, h):
    """rectángulos que cubren [x0,x1]x[z0,z1] sin el hueco h=(hx0,hx1,hz0,hz1)"""
    a0, a1, b0, b1 = h
    out = [(x0, x1, z0, b0), (x0, x1, b1, z1), (x0, a0, b0, b1), (a1, x1, b0, b1)]
    return [r for r in out if r[1] - r[0] > 1e-6 and r[3] - r[2] > 1e-6]
# suelo partido alrededor del hueco
s0 = next(p for p in P0 if p["g"] == "suelo")
for (x0, x1, z0, z1) in rect_menos_hueco(s0["a"][0], s0["b"][0], s0["a"][2], s0["b"][2], (hx0, hx1, hz0, hz1)):
    pz("Suelo", (x0, s0["a"][1], z0), (x1, s0["b"][1], z1), (95, 150, 78), "pasto", "suelo")
# piso del edificio partido alrededor del hueco
for (x0, x1, z0, z1) in rect_menos_hueco(ix0, ix1, iz0, iz1, (hx0, hx1, hz0, hz1)):
    pz("Piso", (x0, 0, z0), (x1, 0.3, z1), (150, 150, 155), "pizarra", "ed_METRO")
GM = "metroEntrada"
# barandas alrededor del hueco
for (a_, b_) in (((hx0 - 0.3, 0.3, hz0 - 0.3), (hx0, 3.8, hz1)), ((hx1, 0.3, hz0 - 0.3), (hx1 + 0.3, 3.8, hz1)), ((hx0, 0.3, hz0 - 0.3), (hx1, 3.8, hz0))):
    pz("Baranda", a_, b_, (190, 195, 200), "metal", GM, transp=0.0)
# molinetes: 5 gabinetes con 4 pasos, con brazo amarillo
mz0, mz1 = hz1 + 3.0, hz1 + 4.4
xs = [xm - 9 + k * 4.5 for k in range(5)]
for x in xs:
    pz("Molinete", (x - 0.6, 0.3, mz0), (x + 0.6, 3.6, mz1), (70, 75, 85), "metal", GM)
    pz("Lector", (x - 0.5, 3.6, mz1 - 0.6), (x + 0.5, 3.75, mz1 - 0.1), (90, 200, 140), "neon", GM, col=False)
for k in range(4):
    x = (xs[k] + xs[k + 1]) / 2
    pz("Brazo", (x - 1.6, 2.4, (mz0 + mz1) / 2 - 0.08), (x + 1.6, 2.55, (mz0 + mz1) / 2 + 0.08), (240, 200, 60), "metal", GM, col=False)
for x in (ix0, ix1 - 1.4):
    gq = "maquinaBoletos%d" % int(x)
    pz("Maquina", (x, 0.3, iz1 - 7), (x + 1.4, 6.0, iz1 - 4), (40, 110, 190), "metal", gq)
    pz("PantallaMaquina", (x + (1.4 if x == ix0 else -0.02), 3.5, iz1 - 6.5), (x + (1.42 if x == ix0 else 0.0), 5.0, iz1 - 4.5), (150, 220, 255), "neon", gq, col=False)
pz("MapaMetro", (ix0, 3.0, hz0 + 4), (ix0 + 0.3, 8.0, hz0 + 14), (245, 245, 245), "liso", GM, gui=[gui_texto(0, "MAPA DEL METRO  ·  LÍNEA 1", (40, 60, 120))])
# escalera bajo tierra (18 escalones macizos)
n = 18; run = (hz1 - hz0) / n
for k in range(n):
    ytop = 0.3 - (k + 0.6) * (0.3 - YF) / n
    z1 = hz1 - k * run; z0 = z1 - run
    pz("Escalon", (hx0, YF, z0), (hx1, ytop, z1), (150, 150, 155), "concreto", "metroEscalera")
for (x0, x1) in ((hx0 - 0.6, hx0), (hx1, hx1 + 0.6)):
    pz("ParedEscalera", (x0, YF, hz0), (x1, -2.0, hz1), (235, 235, 230), "ceramica", "metroEscalera")
# andén subterráneo
SX0, SX1 = MX0 - 6, MX1 + 6
SZ0, SZ1 = -96.0, MZ1 - 3
GS = "metroAnden"
PZ = SZ0 + 11                                # borde del andén (vía detrás)
blanco = (240, 240, 236)
pz("PisoAnden", (SX0 + 1, YF - 1, PZ), (SX1 - 1, YF, SZ1 - 1), (215, 210, 200), "ceramica", GS)
pz("BordeAmarillo", (SX0 + 1, YF, PZ), (SX1 - 1, YF + 0.03, PZ + 1.0), (245, 205, 50), "liso", GS, col=False)
pz("FosoVia", (SX0 + 1, YF - 2.5, SZ0 + 1), (SX1 - 1, YF - 1.5, PZ), (90, 85, 80), "pizarra", GS)
pz("ParedFoso", (SX0 + 1, YF - 1.5, PZ - 0.6), (SX1 - 1, YF - 1.0, PZ), (180, 180, 178), "concreto", GS)
for (x0, x1, z0, z1) in ((SX0, SX0 + 1, SZ0, SZ1), (SX1 - 1, SX1, SZ0, SZ1), (SX0 + 1, SX1 - 1, SZ0, SZ0 + 1), (SX0 + 1, SX1 - 1, SZ1 - 1, SZ1)):
    pz("ParedAnden", (x0, YF - 2.5, z0), (x1, -2.6, z1), blanco, "ceramica", GS)
    if z1 - z0 < 2:   # franja azul en las paredes largas
        zz0, zz1 = (z1, z1 + 0.05) if z0 == SZ0 else (z0 - 0.05, z0)
        pz("Franja", (x0, YF + 4, zz0), (x1, YF + 5, zz1), (40, 90, 170), "liso", GS, col=False)
for (x0, x1, z0, z1) in rect_menos_hueco(SX0 + 1, SX1 - 1, SZ0 + 1, SZ1 - 1, (hx0 - 0.6, hx1 + 0.6, hz0, hz1)):
    pz("TechoAnden", (x0, -3.2, z0), (x1, -2.6, z1), (225, 225, 222), "concreto", GS)
# rieles y durmientes
yv = YF - 1.5
for zr in (SZ0 + 4.5, SZ0 + 7.5):
    pz("Riel", (SX0 + 1, yv, zr - 0.15), (SX1 - 1, yv + 0.4, zr + 0.15), (150, 150, 155), "metal", "metroVia")
x = SX0 + 2
while x < SX1 - 2:
    pz("Durmiente", (x, yv, SZ0 + 3.5), (x + 0.8, yv + 0.15, SZ0 + 3.9), (110, 85, 60), "madera", "metroVia%d" % int(x)) if False else None
    x += 2.5
# tren de 3 vagones apoyado en los rieles
yt = yv + 0.4
largo = (SX1 - SX0 - 6) / 3
for k in range(3):
    x0 = SX0 + 2 + k * (largo + 1); x1 = x0 + largo
    gv = "vagon%d" % k
    z0, z1 = SZ0 + 2.5, SZ0 + 9.5
    pz("Caja", (x0, yt, z0), (x1, yt + 8, z1), (235, 238, 242), "metal", gv, refl=0.15)
    pz("Franja", (x0, yt + 2.2, z1), (x1, yt + 2.9, z1 + 0.05), (40, 90, 170), "liso", gv, col=False)
    pz("Ventanas", (x0 + 1, yt + 4, z1), (x1 - 1, yt + 6.2, z1 + 0.06), (40, 60, 80), "vidrio", gv, refl=0.3, col=False)
    for f in (0.25, 0.75):
        dx = x0 + (x1 - x0) * f
        pz("Puerta", (dx - 1.4, yt + 0.6, z1), (dx + 1.4, yt + 7.0, z1 + 0.08), (180, 185, 190), "metal", gv, col=False)
        pz("VidrioPuerta", (dx - 1.1, yt + 4, z1 + 0.08), (dx + 1.1, yt + 6.4, z1 + 0.1), (60, 80, 100), "vidrio", gv, col=False)
    if k == 0:
        pz("Frente", (x0 - 0.05, yt + 4, z0 + 1), (x0, yt + 6.5, z1 - 1), (40, 60, 80), "vidrio", gv, col=False)
        pz("Faro", (x0 - 0.05, yt + 1.5, z0 + 1), (x0, yt + 2.2, z0 + 2), (255, 245, 210), "neon", gv, col=False)
        pz("Faro", (x0 - 0.05, yt + 1.5, z1 - 2), (x0, yt + 2.2, z1 - 1), (255, 245, 210), "neon", gv, col=False)
        pz("Linea1", (x0 + 2, yt + 6.6, z1), (x0 + 5, yt + 7.6, z1 + 0.06), (40, 90, 170), "liso", gv, col=False,
           gui=[gui_texto(2, "L1", (255, 255, 255))])
# columnas, bancas, carteles y luces del andén
for x in (SX0 + 10, xm, SX1 - 10):
    if hx0 - 1 < x < hx1 + 1: x = hx1 + 8
    pz("Columna", (x - 0.8, YF, PZ + 9), (x + 0.8, -3.2, PZ + 10.6), (235, 235, 230), "ceramica", "colAnden%d" % int(x))
for x in (SX0 + 4, SX0 + 18, SX1 - 22, SX1 - 8):
    gb = "bancaAnden%d" % int(x)
    pz("Asiento", (x, YF, PZ + 4), (x + 5, YF + 2.2, PZ + 5.4), (40, 90, 170), "plastico", gb)
    pz("Respaldo", (x, YF + 2.2, PZ + 5.0), (x + 5, YF + 4.0, PZ + 5.4), (40, 90, 170), "plastico", gb)
pz("CartelAnden", (xm - 6, -5.6, PZ + 2.0), (xm + 6, -4.0, PZ + 2.3), (40, 90, 170), "liso", "cartelAnden",
   gui=[gui_texto(5, "ANDÉN  ·  LÍNEA 1", (255, 255, 255)), gui_texto(2, "ANDÉN  ·  LÍNEA 1", (255, 255, 255))])
pz("ColganteAnden", (xm - 0.1, -4.0, PZ + 2.05), (xm + 0.1, -3.2, PZ + 2.25), (60, 60, 62), "metal", "cartelAnden")
pz("CartelSalida", (hx0, -4.2, hz0 - 0.4), (hx1, -3.2, hz0 - 0.1), (30, 140, 70), "liso", "cartelSalida", gui=[gui_texto(5, "SALIDA", (255, 255, 255))])
nx = int((SX1 - SX0) // 14); nz = int((SZ1 - PZ) // 14)
for i in range(nx):
    for j in range(nz):
        cx = SX0 + (i + 0.5) * (SX1 - SX0) / nx; cz = PZ + (j + 0.5) * (SZ1 - PZ) / nz
        if hx0 - 1 < cx < hx1 + 1 and hz0 - 1 < cz < hz1 + 1: continue
        pz("Lampara", (cx - 2, -3.45, cz - 0.6), (cx + 2, -3.2, cz + 0.6), (255, 248, 230), "neon", "luzAnden%d_%d" % (i, j), luz=dict(brillo=1.4, rango=22))

# ------------------------------------------------------------------ techos de las casas (a dos aguas) y parapetos
for g, d in B.items():
    x0, x1, z0, z1, H = d["x0"], d["x1"], d["z0"], d["z1"], d["H"]
    yb = H + 0.8
    if d["nombre"].startswith("CASA"):
        techo_c = estilo(g)[4]
        alto = 9.0; zm = (z0 + z1) / 2
        ov = 1.2
        # cuña con la pendiente hacia -Z (frente) y otra girada 180°
        pz("Tejado", (x0 - ov, yb, z0 - ov), (x1 + ov, yb + alto, zm), techo_c, "tejas", g, clase="WedgePart")
        pz("Tejado", (x0 - ov, yb, zm), (x1 + ov, yb + alto, z1 + ov), techo_c, "tejas", g, clase="WedgePart", rot=(-1, 0, 0, 0, 1, 0, 0, 0, -1))
        cx = x0 + (x1 - x0) * 0.75
        pz("Chimenea", (cx - 1.5, yb, zm + 3), (cx + 1.5, yb + alto + 2, zm + 6), (150, 80, 65), "ladrillo", g)
    else:
        for (a, b) in (((x0, yb, z0), (x1, yb + 1.4, z0 + 0.8)), ((x0, yb, z1 - 0.8), (x1, yb + 1.4, z1)),
                       ((x0, yb, z0 + 0.8), (x0 + 0.8, yb + 1.4, z1 - 0.8)), ((x1 - 0.8, yb, z0 + 0.8), (x1, yb + 1.4, z1 - 0.8))):
            pz("Parapeto", a, b, (175, 175, 180), "concreto", g)
        pz("AireTecho", (x0 + 4, yb, z0 + 4), (x0 + 8, yb + 3, z0 + 7), (200, 202, 205), "metal", g)

# ------------------------------------------------------------------ carteles en las fachadas
CARTEL = {"CASA_MAX": None, "CASA_LEO": None, "ESCUELA": "ESCUELA", "EXPEDIENTES": "OFICINA DE EXPEDIENTES", "COMISARIA": "COMISARÍA",
          "SUPERMERCADO": "SUPERMERCADO", "CAFE": "CAFÉ", "TIENDA": "TIENDA", "METRO": "METRO"}
for g, d in B.items():
    texto = CARTEL.get(d["nombre"])
    if not texto: continue
    xm = (d["x0"] + d["x1"]) / 2; w = min(22, (d["x1"] - d["x0"]) * 0.7)
    y0, y1 = 11.8, 14.6
    if d["frente"] == "-z":
        pz("Cartel", (xm - w / 2, y0, d["z0"] - 0.45), (xm + w / 2, y1, d["z0"] - 0.15), (40, 40, 45), "metal", g, gui=[gui_texto(5, texto, (255, 240, 200))])
    else:
        pz("Cartel", (xm - w / 2, y0, d["z1"] + 0.15), (xm + w / 2, y1, d["z1"] + 0.45), (40, 40, 45), "metal", g, gui=[gui_texto(2, texto, (255, 240, 200))])
# cartelitos de plaza, playa y helados
for p in P0:
    if p["n"] == "Helados":
        a, b = p["a"], p["b"]
        pz("CartelHelados", (a[0] + 1, b[1] - 2.0, a[2] - 0.3), (b[0] - 1, b[1] - 0.4, a[2]), (255, 255, 255), "liso", "helados", gui=[gui_texto(5, "HELADOS", (230, 80, 140))])

# ------------------------------------------------------------------ torre: bandas de ventanas por fuera
for p in P0:
    if p["n"] == "Torre":
        a, b = p["a"], p["b"]
        for k in range(6):
            y0 = k * 14 + 3.5; y1 = y0 + 7
            if y1 > b[1] - 1: break
            pz("Ventanal", (a[0] + 1, y0, a[2] - 0.2), (b[0] - 1, y1, a[2]), (120, 170, 210), "vidrio", "edificio", transp=0.1, refl=0.3)
            pz("Ventanal", (a[0] + 1, y0, b[2]), (b[0] - 1, y1, b[2] + 0.2), (120, 170, 210), "vidrio", "edificio", transp=0.1, refl=0.3)
            pz("Ventanal", (a[0] - 0.2, y0, a[2] + 1), (a[0], y1, b[2] - 1), (120, 170, 210), "vidrio", "edificio", transp=0.1, refl=0.3)
            pz("Ventanal", (b[0], y0, a[2] + 1), (b[0] + 0.2, y1, b[2] - 1), (120, 170, 210), "vidrio", "edificio", transp=0.1, refl=0.3)

# ------------------------------------------------------------------ LAGO DE LOS PATOS (parque): estanque orgánico con rocas, muelle, patos, nenúfares y juncos
rl = random.Random(77)
ROTVd = (0, -1, 0, 1, 0, 0, 0, 0, 1)
def discoL(n, x, z, d, y0, h, color, mat, g, **kw):
    pz(n, (x - d / 2, y0, z - d / 2), (x + d / 2, y0 + h, z + d / 2), color, mat, g, forma=2, rot=ROTVd, tam=(h, d, d), **kw)
LOB = [(100, -118, 30), (116, -114, 26), (88, -120, 18), (108, -127, 16)]
def dentro(x, z, m=0.0):
    return any((x - cx) ** 2 + (z - cz) ** 2 <= (d / 2 - m) ** 2 for cx, cz, d in LOB)
YW = 0.35
AGUA_L = (38, 108, 150)
for k, (cx, cz, d) in enumerate(LOB):
    pz("FondoLago", (cx - d / 2, 0.0, cz - d / 2), (cx + d / 2, 0.02 + k * 0.004, cz + d / 2), (60, 95, 90), "pizarra", "lagoP_agua", forma=2, rot=ROTVd, tam=(0.02 + k * 0.004, d, d), col=False)
    discoL("Agua", cx, cz, d, 0.05, YW - 0.05 + k * 0.002, AGUA_L, "liso", "lagoP_agua", refl=0.12, col=False)
# borde de rocas sobre el contorno del estanque
CX0, CZ0 = 103, -118
borde = []
for i in range(720):
    t = i / 720 * 2 * math.pi
    for (cx, cz, d) in LOB:
        x, z = cx + math.cos(t) * d / 2, cz + math.sin(t) * d / 2
        if dentro(x, z, 0.3): continue
        borde.append((x, z))
per = []
for p in borde:
    if all(math.hypot(p[0] - q[0], p[1] - q[1]) >= 2.1 for q in per): per.append(p)
per.sort(key=lambda p: math.atan2(p[1] - CZ0, p[0] - CX0))
def en_muelle(x, z, m=1.4):
    return (70.5 - m < x < 86 + m and -118.85 - m < z < -114.15 + m) or (86 - m < x < 92.35 + m and -120.85 - m < z < -112.15 + m)
GR = [(118, 116, 110), (132, 128, 120), (105, 100, 95), (140, 132, 118)]
for k, (x, z) in enumerate(per):
    if en_muelle(x, z): continue
    d = rl.uniform(1.8, 2.7)
    pz("Roca", (x - d / 2, 0.25 - d / 2, z - d / 2), (x + d / 2, 0.25 + d / 2, z + d / 2), rl.choice(GR), "pizarra", "lagoP_rocas", forma=0)
    if k % 3 == 0:
        e = d * 0.6; dx, dz = (x - CX0), (z - CZ0); L = math.hypot(dx, dz); ox, oz = dx / L * 1.3, dz / L * 1.3
        pz("Roca", (x + ox - e / 2, 0.15 - e / 2, z + oz - e / 2), (x + ox + e / 2, 0.15 + e / 2, z + oz + e / 2), rl.choice(GR), "pizarra", "lagoP_rocas", forma=0)
for (x, z, d) in ((85.0, -110.9, 1.9), (87.4, -109.4, 2.2), (89.9, -107.7, 2.0)):
    pz("Roca", (x - d / 2, 0.25 - d / 2, z - d / 2), (x + d / 2, 0.25 + d / 2, z + d / 2), rl.choice(GR), "pizarra", "lagoP_rocas", forma=0)
# juncos en la orilla (sin colisión)
for k, (x, z) in enumerate(per):
    if k % 5 != 2 or en_muelle(x, z, 3): continue
    dx, dz = (CX0 - x), (CZ0 - z); L = math.hypot(dx, dz); bx, bz = x + dx / L * 1.8, z + dz / L * 1.8
    for j in range(5):
        jx, jz = bx + rl.uniform(-0.8, 0.8), bz + rl.uniform(-0.8, 0.8); h = rl.uniform(2.0, 3.4)
        pz("Junco", (jx - 0.08, YW, jz - 0.08), (jx + 0.08, YW + h, jz + 0.08), (95, 140, 70), "hojas", "lagoP_juncos", col=False)
        if j % 2 == 0: pz("Espiga", (jx - 0.13, YW + h, jz - 0.13), (jx + 0.13, YW + h + 0.55, jz + 0.13), (110, 75, 45), "tela", "lagoP_juncos", col=False)
# nenúfares con flores
for (x, z, d) in [(96, -124, 2.2), (98.5, -126, 1.6), (104, -110, 2.0), (122, -122, 2.4), (124.5, -119.5, 1.7), (91, -112, 1.8), (110, -131, 2.0)]:
    if not dentro(x, z, 1.8): continue
    discoL("Nenufar", x, z, d, YW, 0.05, (70, 150, 70), "hojas", "lagoP_nenufares", col=False)
    if d > 1.9: pz("Flor", (x - 0.3, YW + 0.05, z - 0.3), (x + 0.3, YW + 0.65, z + 0.3), (245, 150, 190), "liso", "lagoP_nenufares", forma=0, col=False)
# islita con arbusto y una roca
discoL("Isla", 119, -115, 6.5, 0.0, 0.7, (95, 150, 78), "pasto", "lagoP_isla")
pz("Arbusto", (117.6, 0.7, -116.4), (120.4, 3.5, -113.6), (80, 145, 70), "hojas", "lagoP_isla", forma=0)
pz("Arbusto", (119.5, 0.7, -117.6), (121.5, 2.7, -115.6), (95, 160, 80), "hojas", "lagoP_isla", forma=0)
pz("Roca", (116.2, 0.3, -114.1), (117.6, 1.7, -112.7), (125, 120, 112), "pizarra", "lagoP_isla", forma=0)
# patos: mamá y dos patitos
def pato(x, z, s, cuerpo, g, mira=1):
    pz("Cuerpo", (x - 0.9 * s, YW - 0.1, z - 0.55 * s - 0.05), (x + 0.9 * s, YW + 1.0 * s, z + 0.55 * s + 0.05), cuerpo, "liso", g, forma=2)
    hx = x + 0.75 * s * mira
    pz("Cabeza", (hx - 0.42 * s, YW + 0.95 * s, z - 0.42 * s), (hx + 0.42 * s, YW + 1.79 * s, z + 0.42 * s), cuerpo, "liso", g, forma=0)
    bx = hx + 0.42 * s * mira
    pz("Pico", (min(bx, bx + 0.45 * s * mira), YW + 1.22 * s, z - 0.16 * s), (max(bx, bx + 0.45 * s * mira), YW + 1.42 * s, z + 0.16 * s), (245, 150, 40), "liso", g)
    pz("Cola", (x - 1.15 * s * mira if mira > 0 else x + 0.9 * s, YW + 0.55 * s, z - 0.2 * s), (x - 0.9 * s if mira > 0 else x + 1.15 * s, YW + 1.0 * s, z + 0.2 * s), cuerpo, "liso", g)
pato(110, -114, 1.0, (250, 250, 245), "lagoP_pato1", 1)
pato(107.4, -115.2, 0.55, (250, 215, 70), "lagoP_pato2", 1)
pato(107.0, -112.6, 0.55, (250, 215, 70), "lagoP_pato3", 1)
# muelle de madera desde la senda oeste
GM = "lagoP_muelle"; MAD = (165, 125, 85); MAD2 = (120, 90, 62)
pz("Tablero", (70.5, 0.45, -118.5), (86, 0.7, -114.5), MAD, "tablas", GM)
pz("Plataforma", (86, 0.45, -120.5), (92, 0.7, -112.5), MAD, "tablas", GM)
for x in (74, 78, 82):
    for z0 in (-118.85, -114.5):
        pz("Poste", (x - 0.175, 0.0, z0), (x + 0.175, 2.6, z0 + 0.35), MAD2, "madera", GM)
for (x, z0) in ((86, -120.85), (86, -112.5), (92, -120.85), (92, -112.5), (89, -120.85), (89, -112.5)):
    pz("Poste", (x - 0.175, 0.0, z0), (x + 0.175, 2.6, z0 + 0.35), MAD2, "madera", GM)
pz("Poste", (92.0, 0.0, -117.5), (92.35, 2.6, -115.5), MAD2, "madera", GM)
pz("Baranda", (73.8, 2.6, -118.85), (86.2, 2.85, -118.5), MAD2, "madera", GM)
pz("Baranda", (73.8, 2.6, -114.5), (86.2, 2.85, -114.15), MAD2, "madera", GM)
pz("Baranda", (85.8, 2.6, -120.85), (92.2, 2.85, -120.5), MAD2, "madera", GM)
pz("Baranda", (85.8, 2.6, -112.5), (92.2, 2.85, -112.15), MAD2, "madera", GM)
pz("Baranda", (92.0, 2.6, -120.85), (92.35, 2.85, -112.15), MAD2, "madera", GM)
pz("Salvavidas", (91.6, 1.0, -117.4), (92.0, 2.4, -116.0), (240, 90, 50), "plastico", GM, col=False)
pz("FranjaAro", (91.55, 1.55, -117.45), (91.6, 1.85, -115.95), (250, 250, 250), "plastico", GM, col=False)
# farolito al final del muelle
pz("PosteFarol", (86.3, 0.7, -112.15), (86.6, 5.5, -111.85), (55, 58, 62), "metal", "lagoP_farol0")
pz("Luz", (85.95, 5.5, -112.5), (86.95, 6.3, -111.5), (255, 230, 170), "neon", "lagoP_farol0", luz=dict(brillo=1.0, rango=20))
# faroles del parque
for k, (x, z) in enumerate([(80, -104), (130, -131), (131, -101)]):
    g = "lagoP_farol%d" % (k + 1)
    pz("Base", (x - 0.5, 0.0, z - 0.5), (x + 0.5, 0.4, z + 0.5), (55, 58, 62), "metal", g)
    pz("Poste", (x - 0.18, 0.4, z - 0.18), (x + 0.18, 7.0, z + 0.18), (55, 58, 62), "metal", g)
    pz("Luz", (x - 0.55, 7.0, z - 0.55), (x + 0.55, 8.0, z + 0.55), (255, 230, 170), "neon", g, luz=dict(brillo=1.2, rango=26))
    pz("Sombrero", (x - 0.75, 8.0, z - 0.75), (x + 0.75, 8.3, z + 0.75), (55, 58, 62), "metal", g)
# bancas mirando al agua (asiento, respaldo, patas)
def banca_lago(x, z, eje, frente, g):
    if eje == "x":
        pz("Asiento", (x - 2.6, 1.2, z - 0.8), (x + 2.6, 1.5, z + 0.8), (175, 130, 90), "tablas", g)
        zb = z + 0.8 * (-frente)
        pz("Respaldo", (x - 2.6, 1.5, min(zb, zb - 0.25 * frente)), (x + 2.6, 3.0, max(zb, zb - 0.25 * frente)), (175, 130, 90), "tablas", g)
        for xx in (x - 2.2, x + 2.2): pz("Pata", (xx - 0.15, 0.0, z - 0.7), (xx + 0.15, 1.2, z + 0.7), (55, 58, 62), "metal", g)
    else:
        pz("Asiento", (x - 0.8, 1.2, z - 2.6), (x + 0.8, 1.5, z + 2.6), (175, 130, 90), "tablas", g)
        xb = x + 0.8 * (-frente)
        pz("Respaldo", (min(xb, xb - 0.25 * frente), 1.5, z - 2.6), (max(xb, xb - 0.25 * frente), 3.0, z + 2.6), (175, 130, 90), "tablas", g)
        for zz in (z - 2.2, z + 2.2): pz("Pata", (x - 0.7, 0.0, zz - 0.15), (x + 0.7, 1.2, zz + 0.15), (55, 58, 62), "metal", g)
banca_lago(100, -139.5, "x", 1, "lagoP_banca1")    # mira a +z (al agua)
banca_lago(115, -138.5, "x", 1, "lagoP_banca2")
banca_lago(136, -112, "z", -1, "lagoP_banca3")     # mira a -x
banca_lago(96, -97.5, "x", -1, "lagoP_banca4")     # mira a -z
# tacho junto a una banca
pz("Tacho", (105.5, 0.0, -140.5), (106.9, 2.4, -139.1), (60, 105, 75), "metal", "lagoP_tacho")
pz("Tapa", (105.4, 2.4, -140.6), (107.0, 2.6, -139.0), (45, 80, 58), "metal", "lagoP_tacho")
# cartel de madera junto a la senda
GC = "lagoP_cartel"
for z in (-125.2, -121.8):
    pz("Poste", (72.0, 0.0, z - 0.15), (72.3, 4.2, z + 0.15), MAD2, "madera", GC)
pz("Tabla", (71.8, 2.4, -125.5), (72.0, 4.0, -121.5), MAD, "tablas", GC, gui=[gui_texto(3, "LAGO DE LOS PATOS", (255, 245, 220))])
# canteros de flores
for k, (x, z) in enumerate([(132, -136), (79, -132)]):
    g = "lagoP_flores%d" % k
    pz("Borde", (x - 2.2, 0.0, z - 1.4), (x + 2.2, 0.6, z + 1.4), (150, 115, 80), "madera", g)
    pz("Tierra", (x - 2.0, 0.6, z - 1.2), (x + 2.0, 0.7, z + 1.2), (95, 70, 50), "pasto", g)
    for j in range(6):
        fx = x - 1.5 + (j % 3) * 1.5; fz = z - 0.6 + (j // 3) * 1.2
        c = [(240, 90, 120), (250, 210, 70), (190, 120, 230), (250, 250, 250), (250, 140, 60), (240, 90, 120)][j]
        pz("Flor", (fx - 0.45, 0.7, fz - 0.45), (fx + 0.45, 1.6, fz + 0.45), c, "liso", g, forma=0)

# ================================================================== revisión
def solapa(p, q, eps=0.01):
    return all(p["a"][k] < q["b"][k] - eps and q["a"][k] < p["b"][k] - eps for k in range(3))
idx = [i for i, p in enumerate(Q) if p["col"] and p["g"] != "suelo" and p["clase"] != "WedgePart"]
celda = 30; rej = defaultdict(list)
for i in idx:
    a, b = Q[i]["a"], Q[i]["b"]
    for cx in range(int(math.floor(a[0] / celda)), int(math.floor(b[0] / celda)) + 1):
        for cz in range(int(math.floor(a[2] / celda)), int(math.floor(b[2] / celda)) + 1):
            rej[(cx, cz)].append(i)
choques = set()
for lista in rej.values():
    for ii in range(len(lista)):
        for jj in range(ii + 1, len(lista)):
            i, j = lista[ii], lista[jj]
            if Q[i]["g"] == Q[j]["g"]: continue
            if solapa(Q[i], Q[j]): choques.add("%s(%s) x %s(%s)" % (Q[i]["n"], Q[i]["g"], Q[j]["n"], Q[j]["g"]))
# techos (cuñas): revisar su caja contra copas de árboles y otras cosas altas
for i, p in enumerate(Q):
    if p["clase"] != "WedgePart": continue
    for j, q in enumerate(Q):
        if q["g"] == p["g"] or not q["col"] or q["g"] == "suelo": continue
        if solapa(p, q): choques.add("Tejado(%s) x %s(%s)" % (p["g"], q["n"], q["g"]))
print("FINAL piezas", len(Q), "choques", len(choques))
for c in sorted(choques)[:40]: print("  ", c)

# ================================================================== escribir
def c3u(c): return (0xFF << 24) | (max(0, min(255, c[0])) << 16) | (max(0, min(255, c[1])) << 8) | max(0, min(255, c[2]))
ref = [0]
def nref():
    ref[0] += 1; return "RBX%d" % ref[0]
def xml_part(p):
    a, b = p["a"], p["b"]
    cx, cy, cz = [(a[k] + b[k]) / 2 for k in range(3)]
    sx, sy, sz = [b[k] - a[k] for k in range(3)]
    if p["f"] == 0:
        d = min(sx, sy, sz); sx = sy = sz = d
    if p.get("tam"): sx, sy, sz = p["tam"]
    R = p["rot"] or (1, 0, 0, 0, 1, 0, 0, 0, 1)
    s = ['<string name="Name">%s</string>' % escape(p["n"]), '<bool name="Anchored">true</bool>',
         '<bool name="CanCollide">%s</bool>' % ("true" if p["col"] else "false"),
         '<CoordinateFrame name="CFrame"><X>%.3f</X><Y>%.3f</Y><Z>%.3f</Z>' % (cx, cy, cz) +
         "".join('<R%d%d>%g</R%d%d>' % (r // 3, r % 3, R[r], r // 3, r % 3) for r in range(9)) + '</CoordinateFrame>',
         '<Vector3 name="size"><X>%.3f</X><Y>%.3f</Y><Z>%.3f</Z></Vector3>' % (sx, sy, sz),
         '<Color3uint8 name="Color3uint8">%d</Color3uint8>' % c3u(p["c"]), '<token name="Material">%d</token>' % p["m"],
         '<float name="Transparency">%g</float>' % p["t"], '<float name="Reflectance">%g</float>' % p["r"],
         '<token name="TopSurface">0</token>', '<token name="BottomSurface">0</token>']
    if p["clase"] == "Part": s.append('<token name="shape">%d</token>' % p["f"])
    if p["clase"] == "SpawnLocation": s.append('<float name="Duration">0</float><bool name="Neutral">true</bool><token name="shape">1</token>')
    hijos = ""
    if p["luz"]:
        hijos += ('<Item class="PointLight" referent="%s"><Properties><string name="Name">Luz</string><float name="Brightness">%g</float>'
                  '<float name="Range">%g</float><bool name="Shadows">true</bool><Color3 name="Color"><R>1</R><G>0.9</G><B>0.75</B></Color3></Properties></Item>') % (nref(), p["luz"]["brillo"], p["luz"]["rango"])
    for gtx in (p["gui"] or []):
        col = gtx["color"]
        hijos += ('<Item class="SurfaceGui" referent="%s"><Properties><string name="Name">Texto</string><token name="Face">%d</token>'
                  '<token name="SizingMode">1</token><float name="PixelsPerStud">40</float><float name="LightInfluence">0.3</float></Properties>'
                  '<Item class="TextLabel" referent="%s"><Properties><string name="Name">Texto</string><string name="Text">%s</string>'
                  '<UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2><bool name="TextScaled">true</bool>'
                  '<float name="BackgroundTransparency">1</float><Color3 name="TextColor3"><R>%g</R><G>%g</G><B>%g</B></Color3>'
                  '</Properties></Item></Item>') % (nref(), gtx["cara"], nref(), escape(gtx["texto"]), col[0] / 255, col[1] / 255, col[2] / 255)
    return '<Item class="%s" referent="%s"><Properties>%s</Properties>%s</Item>' % (p["clase"], nref(), "".join(s), hijos)
def zona(p):
    a, b = p["a"], p["b"]; cx = (a[0] + b[0]) / 2; cz = (a[2] + b[2]) / 2
    if p["g"] == "suelo": return "Terreno"
    if p["g"] in ("calles", "lineas", "veredas") or p["g"].startswith("rp"): return "Calles"
    if cz < -125 * K: return "Playa"
    if max(abs(cx), abs(cz)) > 125 * K: return "Borde"
    if cx > 0 and cz > 0: return "Centro"
    if cx < 0 and cz > 0: return "Residencial"
    if cx < 0 and cz < 0: return "Civico"
    return "Parque"
NOMBRES = {"ed_CASA_MAX": "CasaDeMax", "ed_CASA_LEO": "CasaDeLeo", "ed_ESCUELA": "Escuela", "ed_EXPEDIENTES": "OficinaExpedientes",
           "ed_COMISARIA": "Comisaria", "ed_SUPERMERCADO": "Supermercado", "ed_CAFE": "Cafe", "ed_TIENDA": "Tienda", "ed_METRO": "Metro"}
carpetas = defaultdict(lambda: defaultdict(list))
for p in Q: carpetas[zona(p)][p["g"]].append(p)
out = ['<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">', '<Item class="Workspace" referent="%s"><Properties><string name="Name">Workspace</string></Properties>' % nref(),
       '<Item class="Folder" referent="%s"><Properties><string name="Name">CiudadDeMax</string></Properties>' % nref()]
for zn, grupos in sorted(carpetas.items()):
    out.append('<Item class="Folder" referent="%s"><Properties><string name="Name">%s</string></Properties>' % (nref(), zn))
    for g, lista in sorted(grupos.items()):
        modelo = len(lista) > 1 and g not in ("calles", "lineas", "veredas")
        if modelo: out.append('<Item class="Model" referent="%s"><Properties><string name="Name">%s</string></Properties>' % (nref(), escape(NOMBRES.get(g, g))))
        out.extend(xml_part(p) for p in lista)
        if modelo: out.append('</Item>')
    out.append('</Item>')
out.append('</Item></Item>')
out.append('<Item class="Lighting" referent="%s"><Properties><string name="Name">Lighting</string><float name="ClockTime">15.8</float><float name="Brightness">2.6</float>'
           '<float name="GeographicLatitude">35</float><Color3 name="Ambient"><R>0.4</R><G>0.42</G><B>0.46</B></Color3>'
           '<Color3 name="OutdoorAmbient"><R>0.5</R><G>0.52</G><B>0.58</B></Color3><float name="ExposureCompensation">0.15</float>'
           '<bool name="GlobalShadows">true</bool></Properties>'
           '<Item class="Atmosphere" referent="%s"><Properties><string name="Name">Atmosphere</string><float name="Density">0.28</float><float name="Haze">0.6</float>'
           '<float name="Glare">0.2</float><Color3 name="Color"><R>0.78</R><G>0.82</G><B>0.9</B></Color3><Color3 name="Decay"><R>0.92</R><G>0.78</G><B>0.66</B></Color3></Properties></Item>'
           '<Item class="BloomEffect" referent="%s"><Properties><string name="Name">Bloom</string><float name="Intensity">0.4</float><float name="Size">24</float><float name="Threshold">1.8</float></Properties></Item>'
           '<Item class="ColorCorrectionEffect" referent="%s"><Properties><string name="Name">Color</string><float name="Saturation">0.15</float><float name="Contrast">0.08</float></Properties></Item>'
           '<Item class="SunRaysEffect" referent="%s"><Properties><string name="Name">Rayos</string><float name="Intensity">0.12</float></Properties></Item>'
           '</Item>' % (nref(), nref(), nref(), nref(), nref()))
out.append('</roblox>')
open("CiudadMax_Final.rbxlx", "w", encoding="utf-8").write("".join(out))
import json; json.dump(dict(piezas=len(Q), choques=sorted(choques)), open("revision_final.json", "w"), ensure_ascii=False, indent=1)
# modelo suelto del lago, para insertar en un lugar ya abierto sin regenerar toda la ciudad
_lg = defaultdict(list)
for p in Q:
    if p["g"].startswith("lagoP_"): _lg[p["g"]].append(p)
_o = ['<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">', '<Item class="Model" referent="%s"><Properties><string name="Name">LagoDeLosPatos</string></Properties>' % nref()]
for g, lista in sorted(_lg.items()):
    _o.append('<Item class="Model" referent="%s"><Properties><string name="Name">%s</string></Properties>' % (nref(), g))
    _o.extend(xml_part(p) for p in lista)
    _o.append('</Item>')
_o.append('</Item></roblox>')
open("LagoParque.rbxmx", "w", encoding="utf-8").write("".join(_o))
print("lago piezas", sum(len(v) for v in _lg.values()))
