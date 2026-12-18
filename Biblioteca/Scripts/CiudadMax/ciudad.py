# Genera "Ciudad de Max" en whiteblocking (greybox) como lugar .rbxlx para Roblox Studio.
# Todo alineado a los ejes. Suelo con la cara de arriba en y=0. Personaje ~5 studs, puerta 4x7.5, piso 10.
# Revisa sola: 0 solapes entre grupos y ningún grupo flotando.
import random, math, sys, json
from xml.sax.saxutils import escape

random.seed(7)
P = []        # piezas: dict
GRUPOS = {}   # grupo -> lista de índices
ETQ = []      # etiquetas: (indice_pieza, texto, alto)

# paleta greybox (gris con tinte suave por zona para leer el plano)
SUELO = (124, 148, 120); CALLE = (70, 72, 76); VEREDA = (190, 190, 186); LINEA = (235, 235, 230)
BLANCO = (232, 232, 228); GRIS = (170, 170, 168); GRIS_OSC = (120, 120, 120); TECHO = (150, 150, 156)
AGUA = (110, 160, 200); VERDE = (95, 150, 95); TRONCO = (120, 100, 85); MUEBLE = (205, 195, 175)
ROJO = (200, 110, 100); AZUL = (110, 140, 200); AMARILLO = (225, 200, 110); MORADO = (160, 120, 200)
MAT = dict(liso=272, plastico=256, concreto=816, asfalto=1376, pasto=1280, vidrio=1568, neon=288, madera=512)

def caja(nombre, x0, x1, y0, y1, z0, z1, color=BLANCO, mat="liso", grupo=None, forma=1, transp=0.0, colision=True):
    assert x1 > x0 and y1 > y0 and z1 > z0, (nombre, x0, x1, y0, y1, z0, z1)
    i = len(P)
    g = grupo or ("g%d" % i)
    P.append(dict(n=nombre, a=(x0, y0, z0), b=(x1, y1, z1), c=color, m=MAT[mat], g=g, f=forma, t=transp, col=colision))
    GRUPOS.setdefault(g, []).append(i)
    return i

def etiqueta(i, texto, alto=6):
    ETQ.append((i, texto, alto))

# ------------------------------------------------------------------ suelo y calles
caja("Suelo", -175, 175, -2, 0, -350, 175, SUELO, "pasto", "suelo")
H_CALLE = 0.2
def calle(x0, x1, z0, z1, nombre="Calle"):
    return caja(nombre, x0, x1, 0, H_CALLE, z0, z1, CALLE, "asfalto", "calles")
# avenida (eje X, z -12..12) partida en los cruces
for x0, x1 in ((-175, -120), (-104, -10), (10, 104), (120, 175)):
    calle(x0, x1, -12, 12, "Avenida")
calle(-10, 10, -12, 12, "Cruce")
# calle norte-sur (x -10..10)
for z0, z1 in ((12, 104), (120, 175), (-104, -12), (-128, -120)):
    calle(-10, 10, z0, z1, "CalleNS")
# anillo
calle(-120, 120, 104, 120, "AnilloNorte"); calle(-120, 120, -120, -104, "AnilloSur")
calle(104, 120, -104, -12, "AnilloEste"); calle(104, 120, 12, 104, "AnilloEste")
calle(-120, -104, -104, -12, "AnilloOeste"); calle(-120, -104, 12, 104, "AnilloOeste")
calle(104, 120, -12, 12, "CruceEste"); calle(-120, -104, -12, 12, "CruceOeste")
# líneas de carril (encima del asfalto)
def raya(x0, x1, z0, z1):
    caja("Linea", x0, x1, H_CALLE, H_CALLE + 0.05, z0, z1, LINEA, "liso", "lineas", colision=False)
for x in range(-170, 170, 10):
    if not (-14 < x + 3 < 14 or -122 < x + 3 < -102 or 102 < x + 3 < 122 or -14 < x < 14):
        raya(x, x + 5, -0.25, 0.25)
for z in range(-125, 170, 10):
    if not (-16 < z + 3 < 16 or -122 < z + 3 < -102 or 102 < z + 3 < 122 or -16 < z < 16):
        raya(-0.25, 0.25, z, z + 5)
# pasos de cebra en el cruce central
for k in range(6):
    o = -8.5 + k * 3.2
    raya(o, o + 1.6, 13.5 - 1.5 + 0.0, 13.5 + 1.0) if False else None
for k in range(6):
    o = -8.5 + k * 3.2
    raya(o, o + 1.6, 7.5, 11.0); raya(o, o + 1.6, -11.0, -7.5)
for k in range(7):
    o = -10.5 + k * 3.2
    raya(-9.0 if False else 11.0 - 11.0 + 0.0 + 0.0, 0.01, 0, 0.01) if False else None
# veredas (0.6 de alto) alrededor de cada manzana interior
VH = 0.6
def vereda_marco(x0, x1, z0, z1, w=5, nombre="Vereda"):
    caja(nombre, x0, x1, 0, VH, z0, z0 + w, VEREDA, "concreto", "veredas")
    caja(nombre, x0, x1, 0, VH, z1 - w, z1, VEREDA, "concreto", "veredas")
    caja(nombre, x0, x0 + w, 0, VH, z0 + w, z1 - w, VEREDA, "concreto", "veredas")
    caja(nombre, x1 - w, x1, 0, VH, z0 + w, z1 - w, VEREDA, "concreto", "veredas")
MANZANAS = {"NE": (10, 104, 12, 104), "NO": (-104, -10, 12, 104), "SO": (-104, -10, -104, -12), "SE": (10, 104, -104, -12)}
for k, (x0, x1, z0, z1) in MANZANAS.items():
    vereda_marco(x0, x1, z0, z1)
# vereda exterior del anillo
for (a0, a1) in ((-125, -10), (10, 125)):
    caja("VeredaAnillo", a0, a1, 0, VH, 120, 125, VEREDA, "concreto", "veredas")
    caja("VeredaAnillo", a0, a1, 0, VH, -125, -120, VEREDA, "concreto", "veredas")
for (a0, a1) in ((-120, -12), (12, 120)):
    caja("VeredaAnillo", -125, -120, 0, VH, a0, a1, VEREDA, "concreto", "veredas")
    caja("VeredaAnillo", 120, 125, 0, VH, a0, a1, VEREDA, "concreto", "veredas")

# ------------------------------------------------------------------ utilidades de construcción
def arbol(x, z, y=0.0, g=None, alto=8, copa=7):
    g = g or ("arbol%d" % len(P))
    caja("Tronco", x - 0.6, x + 0.6, y, y + alto, z - 0.6, z + 0.6, TRONCO, "madera", g, forma=2 if False else 1)
    caja("Copa", x - copa / 2, x + copa / 2, y + alto - 1.5, y + alto - 1.5 + copa, z - copa / 2, z + copa / 2, VERDE, "pasto", g, forma=0)
    return g

def banca(x, z, y=0.0, eje="x"):
    g = "banca%d" % len(P)
    if eje == "x":
        caja("Banca", x - 2.5, x + 2.5, y, y + 1.8, z - 0.8, z + 0.8, MUEBLE, "madera", g)
    else:
        caja("Banca", x - 0.8, x + 0.8, y, y + 1.8, z - 2.5, z + 2.5, MUEBLE, "madera", g)

def farol(x, z, y=VH):
    g = "farol%d" % len(P)
    caja("Poste", x - 0.3, x + 0.3, y, y + 12, z - 0.3, z + 0.3, GRIS_OSC, "liso", g)
    caja("Luz", x - 0.9, x + 0.9, y + 12, y + 12.8, z - 0.9, z + 0.9, AMARILLO, "neon", g)

def huecos_rects(w, h, huecos):
    ys = sorted({0.0, h} | {max(0, min(h, v)) for q in huecos for v in (q[2], q[3])})
    out = []
    for y0, y1 in zip(ys, ys[1:]):
        if y1 - y0 < 1e-6: continue
        ym = (y0 + y1) / 2
        xs = sorted([(q[0], q[1]) for q in huecos if q[2] < ym < q[3]])
        x = 0.0
        for a, b in xs:
            if a - x > 1e-6: out.append((x, a, y0, y1))
            x = max(x, b)
        if w - x > 1e-6: out.append((x, w, y0, y1))
    return out

# Escala: personajes de 2 m (~7 studs). Piso a piso 14, puertas 5x10, ventanas 4x5, muros 0.8.
ALTO_PISO = 14
BLD = {}   # g -> datos del edificio (para la versión final)
def edificio_hueco(nombre, x0, x1, z0, z1, pisos, frente="-z", color=BLANCO, alto_piso=ALTO_PISO, ventanas=True, escalera=True, pisos_con_ventanas=None, caras_sin_ventanas=()):
    """Cascarón con muros de 0.8, puerta 5x10 al centro del frente, ventanas 4x5, losas y (opcional) escalera."""
    g = "ed_" + nombre
    t = 0.8; H = pisos * alto_piso
    def ventanas_en(largo, puerta_u=None):
        hs = []
        if not ventanas: return hs
        for p in range(pisos if pisos_con_ventanas is None else pisos_con_ventanas):
            yb = p * alto_piso
            n = max(1, int(largo // 10))
            for k in range(n):
                u = (k + 0.5) * largo / n
                if puerta_u is not None and p == 0 and abs(u - puerta_u) < 6: continue
                if u - 2 < 1 or u + 2 > largo - 1: continue
                hs.append((u - 2, u + 2, yb + 4.5, yb + 9.5))
        return hs
    caras = {"-z": (x0, x1, z0, "x"), "+z": (x0, x1, z1 - t, "x"), "-x": (z0 + t, z1 - t, x0, "z"), "+x": (z0 + t, z1 - t, x1 - t, "z")}
    for cara, (u0, u1, fijo, eje) in caras.items():
        largo = u1 - u0
        hs = [] if cara in caras_sin_ventanas else ventanas_en(largo, largo / 2 if cara == frente else None)
        if cara == frente:
            hs.append((largo / 2 - 2.5, largo / 2 + 2.5, 0, 10))
        for a, b, v0, v1 in huecos_rects(largo, H, hs):
            if eje == "x":
                caja("Muro", u0 + a, u0 + b, v0, v1, fijo, fijo + t, color, "liso", g)
            else:
                caja("Muro", fijo, fijo + t, v0, v1, u0 + a, u0 + b, color, "liso", g)
        # vidrio al medio del muro y marco por fuera (la puerta queda abierta, solo marco)
        afuera = {"-z": (z0 - 0.15, z0), "+z": (z1, z1 + 0.15), "-x": (x0 - 0.15, x0), "+x": (x1, x1 + 0.15)}[cara]
        for (a, b, v0, v1) in hs:
            puerta = (v0 == 0)
            piezas = [] if puerta else [("Vidrio", a, b, v0, v1, fijo + t / 2 - 0.1, fijo + t / 2 + 0.1)]
            m = 0.35
            marco = [(a - m, a, v0 if puerta else v0 - m, v1 + m), (b, b + m, v0 if puerta else v0 - m, v1 + m), (a, b, v1, v1 + m)]
            if not puerta: marco.append((a, b, v0 - m, v0))
            for (ma, mb, mv0, mv1) in marco:
                piezas.append(("Marco", ma, mb, mv0, mv1, afuera[0], afuera[1]))
            for (nm, pa, pb, pv0, pv1, w0, w1) in piezas:
                if eje == "x": i = caja(nm, u0 + pa, u0 + pb, pv0, pv1, w0, w1, color, "liso", g, transp=0.55 if nm == "Vidrio" else 0)
                else: i = caja(nm, w0, w1, pv0, pv1, u0 + pa, u0 + pb, color, "liso", g, transp=0.55 if nm == "Vidrio" else 0)
    BLD[g] = dict(x0=x0, x1=x1, z0=z0, z1=z1, H=H, pisos=pisos, frente=frente, nombre=nombre)
    xi0, xi1, zi0, zi1 = x0 + t, x1 - t, z0 + t, z1 - t
    caja("Piso", xi0, xi1, 0, 0.3, zi0, zi1, GRIS, "madera", g)
    for p in range(1, pisos):
        yl = p * alto_piso
        if not escalera:
            caja("Losa", xi0, xi1, yl, yl + 0.6, zi0, zi1, GRIS, "madera", g); continue
        n = 18; run = 1.15
        hx0 = xi0 + 0.8; hx1 = min(hx0 + n * run, xi1 - 0.8)
        run = (hx1 - hx0) / n
        if frente == "-z": hz0, hz1 = zi1 - 4.0, zi1
        else: hz0, hz1 = zi0, zi0 + 4.0
        if frente == "-z": caja("Losa", xi0, xi1, yl, yl + 0.6, zi0, hz0, GRIS, "madera", g)
        else: caja("Losa", xi0, xi1, yl, yl + 0.6, hz1, zi1, GRIS, "madera", g)
        caja("Losa", xi0, hx0, yl, yl + 0.6, hz0, hz1, GRIS, "madera", g)
        caja("Losa", hx1, xi1, yl, yl + 0.6, hz0, hz1, GRIS, "madera", g)
        base = (p - 1) * alto_piso + (0.3 if p == 1 else 0.6)
        sube = yl + 0.6 - base
        for k in range(n):
            caja("Escalon", hx0 + k * run, hx0 + (k + 1) * run, base, base + (n - k) * sube / n, hz0, hz1, GRIS_OSC, "madera", g)   # sube hacia -x
    caja("Techo", x0, x1, H, H + 0.8, z0, z1, TECHO, "liso", g)
    return g, (xi0, xi1, zi0, zi1), H

def tabique(g, x0, x1, z0, z1, alto, puertas=(), color=BLANCO):
    """Pared interior de 0.8 (a lo largo de X si es ancha en X) con huecos de puerta 5x10 en las posiciones dadas (coordenada a lo largo)."""
    if x1 - x0 >= z1 - z0:
        largo = x1 - x0
        hs = [(u - x0 - 2.5, u - x0 + 2.5, 0, 10) for u in puertas]
        for a, b, v0, v1 in huecos_rects(largo, alto, hs):
            caja("Tabique", x0 + a, x0 + b, 0.3 + v0 * (alto - 0.3) / alto if v0 > 0 else 0.3, v1 if v1 < alto else alto, z0, z1, color, "liso", g)
    else:
        largo = z1 - z0
        hs = [(u - z0 - 2.5, u - z0 + 2.5, 0, 10) for u in puertas]
        for a, b, v0, v1 in huecos_rects(largo, alto, hs):
            caja("Tabique", x0, x1, 0.3 + v0 * (alto - 0.3) / alto if v0 > 0 else 0.3, v1 if v1 < alto else alto, z0 + a, z0 + b, color, "liso", g)

S = 1.35   # alturas de muebles escaladas a personajes de 2 m
def mueble(nombre, x0, x1, y0, alto, z0, z1, color=MUEBLE):
    return caja(nombre, x0, x1, y0, y0 + alto * S, z0, z1, color, "liso", "m_%s_%d" % (nombre, len(P)))

def senda(x0, x1, z0, z1, y=0.0, h=0.2, nombre="Senda"):
    return caja(nombre, x0, x1, y, y + h, z0, z1, VEREDA, "concreto", "senda%d" % len(P))

def living(ix0, ix1, iz0, iz1, y=0.3, color=AZUL, lado_tv="+z"):
    """Sofá grande, mesa ratona y TV, dejando el centro libre."""
    if lado_tv == "+z":
        mueble("Sofa", ix0 + 1, ix0 + 8, y, 2.4, iz0 + 1, iz0 + 4, color)
        mueble("MesaRatona", ix0 + 2.5, ix0 + 6.5, y, 1.2, iz0 + 6.5, iz0 + 8.5)
        mueble("TV", ix0 + 1.5, ix0 + 7.5, y, 3.2, iz0 + 13, iz0 + 14.2, GRIS_OSC)
    else:
        mueble("Sofa", ix0 + 1, ix0 + 8, y, 2.4, iz1 - 4, iz1 - 1, color)
        mueble("MesaRatona", ix0 + 2.5, ix0 + 6.5, y, 1.2, iz1 - 8.5, iz1 - 6.5)
        mueble("TV", ix0 + 1.5, ix0 + 7.5, y, 3.2, iz1 - 14.2, iz1 - 13, GRIS_OSC)

# ------------------------------------------------------------------ NE: CENTRO (plaza, tienda, café, supermercado, edificio)
caja("Plaza", 15, 55, 0, 0.3, 17, 57, (205, 200, 190), "concreto", "plaza")
caja("BaseFuente", 31, 39, 0.3, 1.5, 33, 41, GRIS, "concreto", "fuente")
caja("Agua", 31.6, 38.4, 1.5, 1.6, 33.6, 40.4, AGUA, "vidrio", "fuente", transp=0.2, colision=False)
i = caja("Columna", 34.25, 35.75, 1.6, 5.5, 36.25, 37.75, GRIS, "concreto", "fuente")
etiqueta(i, "PLAZA CENTRAL", 7)
for (x, z, e) in ((24, 37, "z"), (46, 37, "z"), (35, 26, "x"), (35, 48, "x")):
    banca(x, z, 0.3, e)
for (x, z) in ((19.5, 21.5), (50.5, 21.5), (19.5, 52.5), (50.5, 52.5)):
    arbol(x, z, 0.3)
sp = caja("SpawnLocation", 25, 31, 0.3, 1.3, 21.5, 27.5, AZUL, "liso", "spawn")
P[sp]["clase"] = "SpawnLocation"
# tienda (hueca) y café (hueco), frente a la avenida
g, (ix0, ix1, iz0, iz1), H = edificio_hueco("TIENDA", 57, 71, 22, 46, 1, "-z", (218, 222, 228))
etiqueta(GRUPOS[g][0], "TIENDA (interior)", 16)
mueble("Mostrador", ix0 + 1, ix0 + 6, 0.3, 3.1, iz1 - 8, iz1 - 6)
mueble("Estante", ix1 - 2, ix1, 0.3, 5, iz0 + 6, iz1 - 2, GRIS)
mueble("Estante", ix0, ix0 + 2, 0.3, 5, iz0 + 6, iz1 - 11, GRIS)
caja("Toldo", 57.5, 70.5, 11.0, 11.4, 19.0, 22.0, ROJO, "liso", g)
g, (ix0, ix1, iz0, iz1), H = edificio_hueco("CAFE", 73, 97, 22, 46, 1, "-z", (236, 226, 214))
etiqueta(GRUPOS[g][0], "CAFÉ (interior)", 16)
mueble("Mostrador", ix0 + 4, ix1 - 4, 0.3, 3.1, iz1 - 8, iz1 - 6)
mueble("Barra", ix0 + 2, ix1 - 2, 0.3, 2.9, iz1 - 2, iz1)
for mx in (ix0 + 4, ix1 - 4):
    for mz in (iz0 + 4.5, iz0 + 11.5):
        mueble("Mesa", mx - 1.5, mx + 1.5, 0.3, 2.8, mz - 1.5, mz + 1.5)
        mueble("Silla", mx - 3.6, mx - 2.2, 0.3, 2.0, mz - 0.7, mz + 0.7, GRIS)
        mueble("Silla", mx + 2.2, mx + 3.6, 0.3, 2.0, mz - 0.7, mz + 0.7, GRIS)
caja("Toldo", 73.5, 96.5, 11.0, 11.4, 19.0, 22.0, AMARILLO, "liso", g)
# supermercado (hueco)
g, (ix0, ix1, iz0, iz1), H = edificio_hueco("SUPERMERCADO", 16, 56, 61, 96, 1, "-z", (222, 228, 220))
etiqueta(GRUPOS[g][0], "SUPERMERCADO (interior)", 16)
for k, x in enumerate((ix0 + 3, ix0 + 10, ix0 + 17)):            # cajas a la izquierda de la entrada
    mueble("Caja", x, x + 4.5, 0.3, 2.6, iz0 + 3.5, iz0 + 5.5, GRIS_OSC)
for x in (ix0 + 3, ix0 + 11, ix1 - 13, ix1 - 5):                  # góndolas (pasillos de 6)
    mueble("Gondola", x, x + 2, 0.3, 4.2, iz0 + 10, iz1 - 6)
mueble("Heladeras", ix0 + 1, ix1 - 1, 0.3, 5.2, iz1 - 2.2, iz1, (190, 215, 235))
# edificio de departamentos (macizo, 6 pisos)
g = "edificio"
i = caja("Torre", 66, 96, 0, 84, 54, 84, (210, 214, 222), "liso", g)
for k in range(1, 6):
    caja("Cornisa", 65.6, 96.4, k * 14 - 0.3, k * 14 + 0.3, 53.6, 84.4, GRIS, "liso", g)
caja("Entrada", 77.5, 84.5, 0, 10, 53.2, 54, GRIS_OSC, "liso", g)
etiqueta(i, "EDIFICIO (6 pisos, macizo)", 46)
# parada de bus en la vereda de la avenida
g = "parada"
caja("Pared", 38, 48, VH, VH + 8, 16.4, 16.8, (200, 220, 235), "vidrio", g, transp=0.3)
caja("Techo", 38, 48, VH + 8, VH + 8.4, 13.2, 16.8, GRIS, "liso", g)
for x in (38.2, 47.4):
    caja("Poste", x, x + 0.4, VH, VH + 8, 13.4, 13.8, GRIS_OSC, "liso", g)
caja("Banco", 40, 46, VH, VH + 2.4, 15.2, 16.4, MUEBLE, "madera", g)
etiqueta(GRUPOS[g][0], "PARADA DE BUS", 10)

# ------------------------------------------------------------------ NO: RESIDENCIAL (6 casas de 24x20, todas huecas)
lotes = [-85, -57, -29]
for fila, (zc0, zc1, frente) in enumerate(((24, 44, "-z"), (74, 94, "+z"))):
    for k, xc in enumerate(lotes):
        x0, x1 = xc - 12, xc + 12
        if fila == 0 and xc == -57:
            g, (ix0, ix1, iz0, iz1), H = edificio_hueco("CASA_MAX", x0, x1, zc0, zc1, 2, "-z", (215, 225, 240))
            etiqueta(GRUPOS[g][0], "CASA DE MAX (2 pisos)", 31)
            living(ix0, ix1, iz0, iz1, 0.3, AZUL, "+z")
            mueble("Mesada", ix1 - 2.2, ix1, 0.3, 2.8, iz0 + 1, iz0 + 10)
            mueble("Mesa", ix1 - 9, ix1 - 5, 0.3, 2.8, iz0 + 3, iz0 + 7)
            mueble("Cama", ix1 - 6.5, ix1 - 1, 14.6, 1.8, iz0 + 1, iz0 + 9.5, MORADO)
            mueble("Escritorio", ix0 + 1, ix0 + 7, 14.6, 2.8, iz0 + 1, iz0 + 3.6, GRIS_OSC)
        elif fila == 0 and xc == -29:
            g, (ix0, ix1, iz0, iz1), H = edificio_hueco("CASA_LEO", x0, x1, zc0, zc1, 1, "-z", (240, 225, 205))
            etiqueta(GRUPOS[g][0], "CASA DE LEO", 17)
            living(ix0, ix1, iz0, iz1, 0.3, (220, 150, 80), "+z")
            mueble("Cama", ix1 - 6.5, ix1 - 1, 0.3, 1.8, iz0 + 1, iz0 + 9.5, ROJO)
            mueble("Mesada", ix1 - 10, ix1 - 1, 0.3, 2.8, iz1 - 2.2, iz1)
        else:
            g, (ix0, ix1, iz0, iz1), H = edificio_hueco("CASA_%d_%d" % (fila, k), x0, x1, zc0, zc1, 2, frente,
                                                         random.choice([(228, 228, 224), (215, 222, 230), (232, 222, 210)]))
            etiqueta(GRUPOS[g][0], "CASA (interior)", 31)
            living(ix0, ix1, iz0, iz1, 0.3, random.choice([AZUL, ROJO, VERDE]), "+z" if frente == "-z" else "-z")
        if frente == "-z":
            senda(xc - 2, xc + 2, 17.6, zc0, 0.0, 0.2)
            caja("Cerco", x0 - 1, xc - 3.5, 0, 2.4, 17.2, 17.6, GRIS, "liso", "cerco%d" % len(P))
            caja("Cerco", xc + 3.5, x1 + 1, 0, 2.4, 17.2, 17.6, GRIS, "liso", "cerco%d" % len(P))
        else:
            senda(xc - 2, xc + 2, zc1, 98.4, 0.0, 0.2)
            caja("Cerco", x0 - 1, xc - 3.5, 0, 2.4, 98.4, 98.8, GRIS, "liso", "cerco%d" % len(P))
            caja("Cerco", xc + 3.5, x1 + 1, 0, 2.4, 98.4, 98.8, GRIS, "liso", "cerco%d" % len(P))
# auto de Max estacionado en la avenida frente a su casa (8 de ancho x 16 de largo x 9 de alto: entran 2 personajes)
caja("Auto", -65, -49, H_CALLE, H_CALLE + 9, 5, 13, AZUL, "liso", "autoMax")
etiqueta(len(P) - 1, "AUTO", 6)
caja("Arenero", -70, -46, 0, 0.3, 50, 70, (215, 200, 160), "concreto", "juegos")
g = "tobogan"
caja("Torre", -68, -63, 0.3, 8.3, 53, 58, ROJO, "liso", g)
caja("Rampa", -63, -53, 0.3, 3.3, 54.5, 56.5, AMARILLO, "liso", g)
g = "columpio"
caja("Poste", -52, -51.4, 0.3, 9.3, 60, 60.6, GRIS_OSC, "liso", g)
caja("Poste", -52, -51.4, 0.3, 9.3, 67.4, 68, GRIS_OSC, "liso", g)
caja("Barra", -52, -51.4, 9.3, 9.9, 60, 68, GRIS_OSC, "liso", g)
etiqueta(GRUPOS["juegos"][0], "JUEGOS", 6)
for (x, z) in ((-90, 59), (-80, 63), (-30, 52), (-30, 66), (-22, 59)):
    arbol(x, z)
banca(-40, 60, 0.0, "z")

# ------------------------------------------------------------------ SO: CÍVICO (escuela con aulas, Expedientes, cancha, estacionamiento)
g, (ix0, ix1, iz0, iz1), H = edificio_hueco("ESCUELA", -97, -47, -54, -22, 2, "+z", (226, 220, 200), escalera=False, pisos_con_ventanas=1, caras_sin_ventanas=("-z",))
etiqueta(GRUPOS[g][0], "ESCUELA (planta baja con aulas)", 31)
# pasillo al frente (z -34.6..-22.8) y dos aulas atrás separadas por un tabique
tabique(g, ix0, ix1, -35.4, -34.6, ALTO_PISO, puertas=(-85, -59))
tabique(g, -72.4, -71.6, iz0, -35.4, ALTO_PISO)
for (a0, a1) in ((ix0, -72.4), (-71.6, ix1)):
    mueble("Pizarron", a0 + 4, a1 - 4, 2.5, 3.0, iz0, iz0 + 0.4, (60, 80, 70))
    mueble("EscritorioProfe", (a0 + a1) / 2 - 2.5, (a0 + a1) / 2 + 2.5, 0.3, 2.8, iz0 + 3, iz0 + 5.4, (150, 110, 80))
    for fila_z in (iz0 + 8.5, iz0 + 13.0):
        for kx in range(3):
            cx = a0 + 4.5 + kx * (a1 - a0 - 9) / 2
            mueble("Pupitre", cx - 1.4, cx + 1.4, 0.3, 2.3, fila_z - 1.0, fila_z + 1.0, (180, 160, 120))
mueble("Casilleros", ix0 + 1, ix0 + 12, 0.3, 5, iz1 - 1.6, iz1, (150, 170, 200))
mueble("Casilleros", ix1 - 12, ix1 - 1, 0.3, 5, iz1 - 1.6, iz1, (150, 170, 200))
caja("Cancha", -97, -57, 0, 0.2, -96, -60, (150, 170, 190), "concreto", "cancha")
caja("Arco", -79, -75, 0.2, 5.2, -95.6, -95.2, BLANCO, "liso", "arco1")
caja("Arco", -79, -75, 0.2, 5.2, -60.8, -60.4, BLANCO, "liso", "arco2")
etiqueta(GRUPOS["cancha"][0], "CANCHA", 6)
g, (ix0, ix1, iz0, iz1), H = edificio_hueco("EXPEDIENTES", -43, -17, -50, -22, 1, "+z", (205, 205, 215))
etiqueta(GRUPOS[g][0], "OFICINA DE EXPEDIENTES (interior)", 17)
mueble("EscritorioMax", ix0 + 2, ix0 + 8, 0.3, 2.8, iz0 + 4, iz0 + 7, (150, 110, 80))
mueble("EscritorioVale", ix1 - 8, ix1 - 2, 0.3, 2.8, iz0 + 4, iz0 + 7, (150, 110, 80))
mueble("Pizarra", ix0 + 7, ix1 - 7, 0.3, 6.0, iz0, iz0 + 0.4, (60, 70, 65))
mueble("Archivero", ix0, ix0 + 2.4, 0.3, 5.0, iz1 - 9, iz1 - 5, GRIS)
mueble("Sillon", ix1 - 6, ix1 - 1, 0.3, 2.4, iz1 - 8, iz1 - 4.5, MORADO)
mueble("MesaCentro", ix1 - 6, ix1 - 2, 0.3, 1.2, iz1 - 13, iz1 - 10.5)
caja("Estacionamiento", -50, -17, 0, 0.2, -97, -58, (120, 122, 126), "asfalto", "parking")
for k in range(5):
    z = -95 + k * 7.5
    caja("Linea", -33.75, -33.25, 0.2, 0.25, z, z + 5.5, LINEA, "liso", "rp%d" % len(P), colision=False)
for (x, z, c) in ((-45, -92, ROJO), (-22, -84, AMARILLO), (-45, -69, VERDE)):
    caja("Auto", x - 4, x + 4, 0.2, 9.2, z - 8, z + 8, c, "liso", "auto%d" % len(P))
etiqueta(GRUPOS["parking"][0], "ESTACIONAMIENTO", 6)

# ------------------------------------------------------------------ SE: PARQUE, LAGO, METRO, COMISARÍA
caja("Lago", 52, 88, 0, 0.15, -90, -66, AGUA, "vidrio", "lago", transp=0.1)
etiqueta(GRUPOS["lago"][0], "LAGO", 4)
senda(15, 99, -54, -50, 0.0, 0.2, "SendaParque")
senda(43, 47, -99, -54, 0.0, 0.2, "SendaParque")
caja("Muelle", 47, 52, 0, 0.6, -80, -76, (160, 130, 100), "madera", "muelle")
g, (ix0, ix1, iz0, iz1), H = edificio_hueco("METRO", 17, 41, -46, -22, 1, "+z", (200, 210, 220), ventanas=False)
etiqueta(GRUPOS[g][0], "ENTRADA AL METRO", 17)
mueble("Molinetes", ix0 + 4, ix1 - 4, 0.3, 2.4, iz0 + 9, iz0 + 10)
i = mueble("Bajada", ix0 + 5, ix1 - 5, 0.3, 0.8, iz0 + 1, iz0 + 6, GRIS)
etiqueta(i, "BAJADA (placeholder)", 3)
mueble("Mapa", ix0, ix0 + 0.4, 2.5, 3.5, iz0 + 12, iz0 + 18, (230, 230, 230))
g, (ix0, ix1, iz0, iz1), H = edificio_hueco("COMISARIA", 64, 98, -48, -22, 1, "+z", (200, 210, 230))
etiqueta(GRUPOS[g][0], "COMISARÍA (interior)", 17)
# recepción al frente, celdas al fondo-izquierda, oficina al fondo-derecha
mueble("Recepcion", 74, 88, 0.3, 3.1, iz1 - 9, iz1 - 7, (120, 130, 160))
mueble("Banca", ix0 + 1, ix0 + 7, 0.3, 1.8, iz1 - 3, iz1 - 1.4, MUEBLE)
tabique(g, 84, 84.8, iz0, iz0 + 11, ALTO_PISO)
tabique(g, 74.6, 75.4, iz0, iz0 + 11, ALTO_PISO)     # divide 2 celdas
for (c0, c1) in ((ix0, 74.6), (75.4, 84)):
    mueble("Catre", c0 + 1, c0 + 6, 0.3, 1.6, iz0 + 1, iz0 + 3.2, GRIS)
    for k in range(8):                               # barrotes en la reja (sobre el piso)
        bx = c0 + 1.0 + k * (c1 - c0 - 2) / 7
        caja("Barrote", bx - 0.15, bx + 0.15, 0.3, 10, iz0 + 9.4, iz0 + 9.7, GRIS_OSC, "liso", "reja%d" % len(P))
etiqueta(GRUPOS[g][-1], "CELDAS", 12)
mueble("EscritorioJefe", 88, 95, 0.3, 2.8, iz0 + 3, iz0 + 6, (150, 110, 80))
mueble("Archivero", ix1 - 2.4, ix1, 0.3, 5, iz0 + 7, iz0 + 11, GRIS)
g = "kiosco"
caja("Kiosco", 47, 55, 0, 7, -32, -24, AMARILLO, "liso", g)
caja("Techo", 46, 56, 7, 7.6, -33, -23, ROJO, "liso", g)
etiqueta(GRUPOS[g][0], "KIOSCO", 10)
for (x, z) in ((70, -62), (95, -62), (92, -95), (60, -95), (25, -66), (32, -80), (22, -92), (95, -78), (36, -62)):
    arbol(x, z)
for (x, z, e) in ((60, -58, "x"), (82, -58, "x"), (40, -70, "z")):
    banca(x, z, 0.0, e)


# ------------------------------------------------------------------ faroles en las veredas de la avenida y la calle
for x in list(range(20, 100, 22)) + list(range(-98, -14, 22)):
    if not (36 < x < 50): farol(x, 14.5)
    farol(x, -14.5)
for z in list(range(24, 100, 22)) + list(range(-98, -14, 22)):
    farol(12.5, z); farol(-12.5, z)

# ------------------------------------------------------------------ mobiliario urbano (postes, hidrantes, semáforos, etc.)
NARANJA = (235, 140, 60); VERDE_OSC = (70, 105, 80); AZUL_OSC = (60, 80, 140)
def libre2d(x0, x1, z0, z1, y=VH):
    for p in P:
        if not p["col"] or p["g"] in ("suelo", "calles", "veredas") or p["g"].startswith("senda"): continue
        a, b = p["a"], p["b"]
        if b[1] <= y + 0.01: continue
        if x0 < b[0] and x1 > a[0] and z0 < b[2] and z1 > a[2]: return False
    return True
def hidrante(x, z, y=VH):
    g = "hidrante%d" % len(P)
    caja("Base", x - 0.6, x + 0.6, y, y + 0.3, z - 0.6, z + 0.6, ROJO, "liso", g)
    caja("Cuerpo", x - 0.45, x + 0.45, y + 0.3, y + 2.2, z - 0.45, z + 0.45, ROJO, "liso", g)
    caja("Boca", x - 0.8, x + 0.8, y + 1.3, y + 1.7, z - 0.2, z + 0.2, ROJO, "liso", g)
    caja("Tapa", x - 0.35, x + 0.35, y + 2.2, y + 2.6, z - 0.35, z + 0.35, AMARILLO, "liso", g)
def tacho(x, z, y=VH):
    g = "tacho%d" % len(P)
    caja("Tacho", x - 0.7, x + 0.7, y, y + 2.4, z - 0.7, z + 0.7, VERDE_OSC, "liso", g)
    caja("Tapa", x - 0.8, x + 0.8, y + 2.4, y + 2.6, z - 0.8, z + 0.8, GRIS_OSC, "liso", g)
def macetero(x, z, y=VH):
    g = "macetero%d" % len(P)
    caja("Macetero", x - 1.1, x + 1.1, y, y + 1.4, z - 1.1, z + 1.1, GRIS, "concreto", g)
    caja("Arbusto", x - 1.1, x + 1.1, y + 1.1, y + 3.3, z - 1.1, z + 1.1, VERDE, "pasto", g, forma=0)
def bolardo(x, z, y=VH):
    caja("Bolardo", x - 0.3, x + 0.3, y, y + 1.3, z - 0.3, z + 0.3, GRIS_OSC, "liso", "bolardo%d" % len(P))
def banca_v(x, z, eje, y=VH):
    banca(x, z, y, eje)
def buzon_correo(x, z, y=VH):
    g = "buzonCorreo%d" % len(P)
    i = caja("Buzon", x - 0.8, x + 0.8, y, y + 3.2, z - 0.7, z + 0.7, AZUL_OSC, "liso", g)
    etiqueta(i, "CORREO", 4)
def cabina(x, z, y=VH):
    g = "cabina%d" % len(P)
    i = caja("Cabina", x - 1.5, x + 1.5, y, y + 7.5, z - 1.5, z + 1.5, (200, 60, 60), "liso", g)
    caja("TechoCabina", x - 1.7, x + 1.7, y + 7.5, y + 7.9, z - 1.7, z + 1.7, GRIS_OSC, "liso", g)
    etiqueta(i, "TELÉFONO", 9)
def bicicletero(x, z, largo=6, eje="x", y=VH):
    g = "bicicletero%d" % len(P)
    if eje == "x":
        caja("Riel", x - largo / 2, x + largo / 2, y, y + 0.3, z - 0.3, z + 0.3, GRIS_OSC, "liso", g)
        for k in range(4):
            xx = x - largo / 2 + 0.6 + k * (largo - 1.2) / 3
            caja("Arco", xx - 0.15, xx + 0.15, y + 0.3, y + 2.4, z - 0.6, z + 0.6, GRIS_OSC, "liso", g)
    else:
        caja("Riel", x - 0.3, x + 0.3, y, y + 0.3, z - largo / 2, z + largo / 2, GRIS_OSC, "liso", g)
        for k in range(4):
            zz = z - largo / 2 + 0.6 + k * (largo - 1.2) / 3
            caja("Arco", x - 0.6, x + 0.6, y + 0.3, y + 2.4, zz - 0.15, zz + 0.15, GRIS_OSC, "liso", g)
    etiqueta(GRUPOS[g][0], "BICIS", 4)
def senal(x, z, texto, color=ROJO, y=VH):
    g = "senal%d" % len(P)
    caja("Poste", x - 0.2, x + 0.2, y, y + 7, z - 0.2, z + 0.2, GRIS_OSC, "liso", g)
    i = caja("Placa", x - 1.1, x + 1.1, y + 7, y + 9.2, z - 0.1, z + 0.1, color, "liso", g)
    etiqueta(i, texto, 3)
def semaforo(x, z, dx, dz, y=VH):
    """Poste en la esquina y brazo de 8 sobre la calle en dirección (dx,dz)."""
    g = "semaforo%d" % len(P)
    caja("Poste", x - 0.35, x + 0.35, y, y + 13, z - 0.35, z + 0.35, GRIS_OSC, "liso", g)
    L = 8.5
    if dx:
        a0, a1 = sorted((x, x + dx * L))
        caja("Brazo", a0, a1, y + 13, y + 13.5, z - 0.25, z + 0.25, GRIS_OSC, "liso", g)
        ex = x + dx * (L - 0.6)
        caja("Luces", ex - 0.6, ex + 0.6, y + 13.5, y + 16.5, z - 0.6, z + 0.6, (40, 40, 40), "liso", g)
    else:
        a0, a1 = sorted((z, z + dz * L))
        caja("Brazo", x - 0.25, x + 0.25, y + 13, y + 13.5, a0, a1, GRIS_OSC, "liso", g)
        ez = z + dz * (L - 0.6)
        caja("Luces", x - 0.6, x + 0.6, y + 13.5, y + 16.5, ez - 0.6, ez + 0.6, (40, 40, 40), "liso", g)
    caja("Verde", x - 0.3, x + 0.3, y + 9.5, y + 10.1, z - 0.3, z + 0.3, (90, 220, 110), "neon", g)
    caja("Placa", x - 2.2, x + 2.2, y + 10.6, y + 11.6, z - 0.08, z + 0.08, (40, 110, 70), "liso", g) if dx else \
        caja("Placa", x - 0.08, x + 0.08, y + 10.6, y + 11.6, z - 2.2, z + 2.2, (40, 110, 70), "liso", g)
    etiqueta(GRUPOS[g][-1], "AV. PRINCIPAL / CALLE MAX", 2)
def poste_luz_electrica(x, z, eje_brazo, y=VH):
    g = "posteElec%d" % len(P)
    caja("Poste", x - 0.4, x + 0.4, y, y + 18, z - 0.4, z + 0.4, (140, 115, 90), "madera", g)
    if eje_brazo == "z":
        caja("Cruceta", x - 0.3, x + 0.3, y + 15.4, y + 16.0, z - 3.0, z + 3.0, (140, 115, 90), "madera", g)
    else:
        caja("Cruceta", x - 3.0, x + 3.0, y + 15.4, y + 16.0, z - 0.3, z + 0.3, (140, 115, 90), "madera", g)
    return g
# 1) semáforos en las 4 esquinas del cruce central (brazos sobre la avenida y la calle)
semaforo(13.2, 15.2, 0, -1); semaforo(-13.2, -15.2, 0, 1)
semaforo(13.2, -15.2, -1, 0); semaforo(-13.2, 15.2, 1, 0)
# 2) señales de PARE donde el anillo cruza la avenida y la calle
for (x, z) in ((101.6, 14.6), (-101.6, -14.6), (14.6, 101.6), (-14.6, -101.6)):
    if libre2d(x - 1.2, x + 1.2, z - 0.4, z + 0.4): senal(x, z, "PARE")
# 3) piezas especiales
cabina(13.6, 35.0); buzon_correo(13.4, 40.5)
bicicletero(-70, -16.2, 6, "x"); bicicletero(81.5, 16.2, 5, "x") if libre2d(79, 84, 15.5, 17) else None
for x in range(16, 55, 4):                   # bolardos en el borde sur de la plaza (sobre la plaza)
    if libre2d(x - 0.3, x + 0.3, 17.2, 17.8, 0.3): bolardo(x, 17.5, 0.3)
# zona de obra en la vereda oeste del parque
g = "obra"
caja("Barrera", 10.6, 14.6, VH, VH + 2.4, -60.4, -60.0, NARANJA, "liso", g)
caja("Barrera", 10.6, 14.6, VH, VH + 2.4, -50.0, -49.6, NARANJA, "liso", g)
etiqueta(GRUPOS[g][0], "OBRA", 4)
for z in (-58.5, -55, -51.5):
    caja("Cono", 12.1, 13.1, VH, VH + 1.6, z - 0.5, z + 0.5, NARANJA, "liso", "obra")
# tapas de alcantarilla sobre la calle (planas, sin colisión)
for (x, z) in ((-60, 5), (60, -5), (5, 60), (-5, -60), (112, 40), (-112, -40), (40, 112), (-40, -112)):
    caja("Alcantarilla", x - 1.2, x + 1.2, H_CALLE, H_CALLE + 0.04, z - 1.2, z + 1.2, (50, 50, 52), "liso", "alc%d" % len(P), colision=False)
# 4) patrón a lo largo de las veredas de cada manzana: hidrante, tacho, macetero, banca (se saltan si estorban)
def poner(f, x, z, w, d, *extra):
    if libre2d(x - w / 2 - 0.3, x + w / 2 + 0.3, z - d / 2 - 0.3, z + d / 2 + 0.3):
        f(x, z, *extra); return True
    return False
for k, (x0, x1, z0, z1) in MANZANAS.items():
    tiras = [("S", x0 + 5, x1 - 5, z0 + 1.1, z0 + 3.9), ("N", x0 + 5, x1 - 5, z1 - 1.1, z1 - 3.9),
             ("O", z0 + 5, z1 - 5, x0 + 1.1, x0 + 3.9), ("E", z0 + 5, z1 - 5, x1 - 1.1, x1 - 3.9)]
    for lado, u0, u1, cordon, interior in tiras:
        u = u0 + 4; n = 0
        while u < u1 - 3:
            tipo = n % 4
            if lado in ("S", "N"):
                x, zc, zi = u, cordon, interior
                ok = (poner(hidrante, x, zc, 1.6, 1.2) if tipo == 0 else poner(tacho, x, zc, 1.6, 1.6) if tipo == 1
                      else poner(macetero, x, zi, 2.2, 2.2) if tipo == 2 else poner(banca_v, x, zi, 5.0, 1.6, "x"))
            else:
                zz, xc, xi = u, cordon, interior
                ok = (poner(hidrante, xc, zz, 1.6, 1.6) if tipo == 0 else poner(tacho, xc, zz, 1.6, 1.6) if tipo == 1
                      else poner(macetero, xi, zz, 2.2, 2.2) if tipo == 2 else poner(banca_v, xi, zz, 1.6, 5.0, "z"))
            n += 1; u += 9
# 5) postes de luz eléctrica con cables en la vereda exterior del anillo
def linea_postes(fijo, desde, hasta, eje):
    xs = []
    v = desde
    while v <= hasta:
        x, z = (v, fijo) if eje == "x" else (fijo, v)
        if libre2d(x - 0.5, x + 0.5, z - 0.5, z + 0.5): poste_luz_electrica(x, z, "z" if eje == "x" else "x"); xs.append(v)
        v += 24
    for a, b in zip(xs, xs[1:]):
        for off in (-2.6, 2.6):
            if eje == "x":
                caja("Cable", a, b, VH + 16.0, VH + 16.12, fijo + off - 0.06, fijo + off + 0.06, (30, 30, 30), "liso", "cable%d" % len(P), colision=False)
            else:
                caja("Cable", fijo + off - 0.06, fijo + off + 0.06, VH + 16.0, VH + 16.12, a, b, (30, 30, 30), "liso", "cable%d" % len(P), colision=False)
for fijo in (122.5, -122.5):
    linea_postes(fijo, -118, -14, "x"); linea_postes(fijo, 16, 120, "x")
    linea_postes(fijo, -114, -16, "z"); linea_postes(fijo, 16, 116, "z")

# ------------------------------------------------------------------ PLAYA (sur): paseo de madera, arena, mar y muelle
ARENA = (226, 208, 160); MADERA_C = (175, 140, 100)
caja("Paseo", -170, 170, 0, 0.4, -133, -128, MADERA_C, "madera", "paseo")
i = caja("Arena", -175, 175, 0, 0.3, -240, -133, ARENA, "plastico", "arena"); P[i]["m"] = 1296   # Sand (playa ancha)
etiqueta(i, "PLAYA", 6)
i = caja("Mar", -175, 175, 0, 0.25, -350, -240, AGUA, "vidrio", "mar", transp=0.15, colision=False)
etiqueta(i, "MAR", 5)
YA = 0.3
def sombrilla(x, z, color):
    g = "sombrilla%d" % len(P)
    caja("Palo", x - 0.15, x + 0.15, YA, YA + 6.5, z - 0.15, z + 0.15, BLANCO, "liso", g)
    caja("Tela", x - 3, x + 3, YA + 6.5, YA + 7.1, z - 3, z + 3, color, "liso", g)
def toalla(x, z, color):
    caja("Toalla", x - 1.3, x + 1.3, YA, YA + 0.05, z - 2.5, z + 2.5, color, "liso", "toalla%d" % len(P), colision=False)
def reposera(x, z):
    g = "reposera%d" % len(P)
    caja("Asiento", x - 1.1, x + 1.1, YA, YA + 1.2, z - 2.6, z + 1.0, BLANCO, "liso", g)
    caja("Respaldo", x - 1.1, x + 1.1, YA + 1.2, YA + 3.0, z + 0.4, z + 1.0, BLANCO, "liso", g)
def palmera(x, z, y=YA):
    g = "palmera%d" % len(P)
    caja("Tronco", x - 0.6, x + 0.6, y, y + 11, z - 0.6, z + 0.6, (160, 125, 85), "madera", g)
    caja("Hojas", x - 4, x + 4, y + 10.5, y + 12.0, z - 4, z + 4, (80, 150, 80), "pasto", g)
    caja("Coco", x - 0.8, x + 0.8, y + 9.4, y + 10.5, z - 0.8, z + 0.8, (110, 80, 50), "madera", g)
colores = [ROJO, AZUL, AMARILLO, MORADO, (90, 190, 170)]
k = 0
for fila, zf in enumerate((-148, -170, -192, -214)):
    for x in range(-150 + (11 if fila % 2 else 0), 151, 22):
        if -70 < x < -46 or 28 < x < 52 or -20 < x < -2 or 60 < x < 80: continue
        c = colores[k % len(colores)]; k += 1
        sombrilla(x, zf, c)
        toalla(x - 3.2, zf, colores[(k + 2) % len(colores)])
        reposera(x + 3.0, zf - 1.5)
for x in range(-160, 161, 20):
    palmera(x, -136.2)
# torre de salvavidas
g = "salvavidas"
for (dx, dz) in ((-1.6, -1.6), (1.6, -1.6), (-1.6, 1.6), (1.6, 1.6)):
    caja("Pata", 40 + dx - 0.25, 40 + dx + 0.25, YA, YA + 6, -228 + dz - 0.25, -228 + dz + 0.25, BLANCO, "liso", g)
caja("Plataforma", 37.6, 42.4, YA + 6, YA + 6.4, -230.4, -225.6, BLANCO, "liso", g)
caja("Caseta", 38.4, 41.6, YA + 6.4, YA + 10.4, -229.6, -226.4, ROJO, "liso", g)
caja("TechoCaseta", 38, 42, YA + 10.4, YA + 10.8, -230, -226, BLANCO, "liso", g)
caja("Escalera", 39.2, 40.8, YA, YA + 6.4, -225.6, -223.4, GRIS, "liso", g)
etiqueta(GRUPOS[g][0], "SALVAVIDAS", 12)
# vóley de playa
g = "voley"
caja("Poste", -59.3, -58.7, YA, YA + 8, -187, -186.4, BLANCO, "liso", g)
caja("Poste", -59.3, -58.7, YA, YA + 8, -175.6, -175.0, BLANCO, "liso", g)
caja("Red", -59.1, -58.9, YA + 5.5, YA + 8, -186.4, -175.6, (240, 240, 240), "liso", g, transp=0.4)
etiqueta(GRUPOS[g][0], "VÓLEY", 9)
# kiosco de helados sobre la arena, junto al paseo
g = "helados"
i = caja("Helados", -16, -4, YA, YA + 6, -140, -134.5, (250, 200, 220), "liso", g)
caja("Toldo", -16.5, -3.5, YA + 6, YA + 6.5, -142.5, -134.5, (240, 120, 160), "liso", g)
etiqueta(i, "HELADOS", 9)
# castillo de arena y rocas
g = "castillo"
caja("Base", 82, 86, YA, YA + 1, -232, -228, ARENA, "plastico", g)
caja("Torre", 82.5, 84, YA + 1, YA + 2.6, -231.5, -230, ARENA, "plastico", g)
caja("Torre", 84, 85.5, YA + 1, YA + 2.2, -230, -228.5, ARENA, "plastico", g)
for (x0, x1, z0, z1, h) in ((120, 128, -238, -232, 3), (128, 133, -239, -235, 2), (-141, -135, -238, -234, 2.5)):
    caja("Roca", x0, x1, YA, YA + h, z0, z1, (130, 130, 128), "concreto", "roca%d" % len(P))
# muelle de madera hacia el mar (sobre pilotes)
g = "muelle_playa"
for zz in range(-243, -284, -6):
    for xx in (66.6, 72.6):
        caja("Pilote", xx - 0.4, xx + 0.4, 0, 2.0, zz - 0.4, zz + 0.4, (120, 95, 70), "madera", g)
caja("Tabla", 66, 73.2, 2.0, 2.5, -284.5, -237, MADERA_C, "madera", g)
caja("Rampa", 66, 73.2, YA, 2.0, -237, -233, MADERA_C, "madera", g)
etiqueta(GRUPOS[g][0], "MUELLE", 6)
# boyas y bote
for (x, z) in ((-80, -275), (0, -290), (100, -285)):
    caja("Boya", x - 0.9, x + 0.9, 0.0, 1.6, z - 0.9, z + 0.9, NARANJA if 'NARANJA' in dir() else ROJO, "liso", "boya%d" % len(P), forma=0)

# ------------------------------------------------------------------ borde: bosque y colinas fuera del anillo
def ocupado(x0, x1, z0, z1):
    for p in P:
        if p["g"] in ("suelo",) or not p["col"]: continue
        a, b = p["a"], p["b"]
        if x0 < b[0] and x1 > a[0] and z0 < b[2] and z1 > a[2]:
            return True
    return False
for (x0, x1, z0, z1, h) in ((130, 165, 130, 165, 14), (140, 165, 40, 70, 10), (-165, -138, 130, 165, 18), (-165, -140, -70, -40, 12)):
    caja("Colina", x0, x1, 0, h, z0, z1, (120, 150, 115), "pasto", "colina%d" % len(P))
n = 0; intentos = 0
while n < 70 and intentos < 4000:
    intentos += 1
    x = random.uniform(-168, 168); z = random.uniform(-168, 168)
    if max(abs(x), abs(z)) < 130 or z < -126: continue
    if ocupado(x - 4, x + 4, z - 4, z + 4): continue
    arbol(x, z, 0.0, None, random.choice([7, 8, 10]), random.choice([6, 7, 8])); n += 1

# ================================================================== ESCALA GENERAL (más espacio)
# Todo el plano se agranda x1.5 en planta (calles, manzanas, edificios, cuartos). Los muebles, árboles,
# postes y adornos conservan su tamaño: solo se mueven a su nuevo lugar, así los interiores quedan más amplios.
K = 1.5
ESTRUCTURA = ("suelo", "calles", "lineas", "veredas", "plaza", "ed_", "senda", "cerco", "juegos", "cancha", "parking",
              "rp", "lago", "muelle", "edificio", "paseo", "arena", "mar", "colina", "cable", "posteElec")
def es_estructura(g): return g.startswith(ESTRUCTURA)
orig = [(p["a"], p["b"]) for p in P]
# contactos originales de cada mueble con una pared/estructura (para que siga pegado después de escalar)
contactos = {}
for g, lista in GRUPOS.items():
    if es_estructura(g): continue
    ga = [min(P[i]["a"][k] for i in lista) for k in range(3)]; gb = [max(P[i]["b"][k] for i in lista) for k in range(3)]
    for j, q in enumerate(P):
        if not es_estructura(q["g"]) or q["g"] in ("suelo",) or not q["col"]: continue
        a, b = q["a"], q["b"]
        if not (ga[1] < b[1] and a[1] < gb[1]): continue
        for ax, ot in ((0, 2), (2, 0)):
            if not (ga[ot] < b[ot] - 0.01 and a[ot] < gb[ot] - 0.01): continue
            if abs(ga[ax] - b[ax]) < 0.03: contactos.setdefault(g, {}).setdefault(ax, (j, "min"))
            elif abs(gb[ax] - a[ax]) < 0.03: contactos.setdefault(g, {}).setdefault(ax, (j, "max"))
for p in P:
    if es_estructura(p["g"]):
        p["a"] = (p["a"][0] * K, p["a"][1], p["a"][2] * K); p["b"] = (p["b"][0] * K, p["b"][1], p["b"][2] * K)
for g, lista in GRUPOS.items():
    if es_estructura(g): continue
    ga = [min(orig[i][0][k] for i in lista) for k in range(3)]; gb = [max(orig[i][1][k] for i in lista) for k in range(3)]
    d = [(ga[0] + gb[0]) / 2 * (K - 1), 0, (ga[2] + gb[2]) / 2 * (K - 1)]
    for ax, (j, lado) in contactos.get(g, {}).items():
        if lado == "min": d[ax] = P[j]["b"][ax] - ga[ax]
        else: d[ax] = P[j]["a"][ax] - gb[ax]
    for i in lista:
        P[i]["a"] = tuple(P[i]["a"][k] + d[k] for k in range(3)); P[i]["b"] = tuple(P[i]["b"][k] + d[k] for k in range(3))

# ================================================================== LUCES INTERIORES (paneles de techo con PointLight)
def caja_libre(a, b):
    for q in P:
        if not q["col"]: continue
        if all(a[k] < q["b"][k] - 0.01 and q["a"][k] < b[k] - 0.01 for k in range(3)): return False
    return True
for g, lista in list(GRUPOS.items()):
    if not g.startswith("ed_"): continue
    piso = next(P[i] for i in lista if P[i]["n"] == "Piso")
    techos = sorted({P[i]["a"][1] for i in lista if P[i]["n"] in ("Losa", "Techo")})
    x0, z0 = piso["a"][0], piso["a"][2]; x1, z1 = piso["b"][0], piso["b"][2]
    nx = max(1, int((x1 - x0) // 16)); nz = max(1, int((z1 - z0) // 16))
    for yt in techos:
        for ix in range(nx):
            for iz in range(nz):
                cx = x0 + (ix + 0.5) * (x1 - x0) / nx; cz = z0 + (iz + 0.5) * (z1 - z0) / nz
                a = (cx - 1.5, yt - 0.25, cz - 1.5); b = (cx + 1.5, yt, cz + 1.5)
                if caja_libre(a, b):
                    i = caja("Lampara", a[0], b[0], a[1], b[1], a[2], b[2], (255, 245, 220), "neon", "luz_" + g + "_%d" % len(P))
                    P[i]["luz"] = True

# ================================================================== revisión automática
def solapa(p, q, eps=0.01):
    return all(p["a"][k] < q["b"][k] - eps and q["a"][k] < p["b"][k] - eps for k in range(3))
choques = []
idx = [i for i, p in enumerate(P) if p["col"] and p["g"] != "suelo"]
# rejilla espacial para no comparar todo con todo
from collections import defaultdict
celda = 20; rej = defaultdict(list)
for i in idx:
    a, b = P[i]["a"], P[i]["b"]
    for cx in range(int(math.floor(a[0] / celda)), int(math.floor(b[0] / celda)) + 1):
        for cz in range(int(math.floor(a[2] / celda)), int(math.floor(b[2] / celda)) + 1):
            rej[(cx, cz)].append(i)
vistos = set()
for lista in rej.values():
    for ii in range(len(lista)):
        for jj in range(ii + 1, len(lista)):
            i, j = lista[ii], lista[jj]
            if (i, j) in vistos: continue
            vistos.add((i, j))
            if P[i]["g"] == P[j]["g"]: continue
            if solapa(P[i], P[j]):
                choques.append("%s(%s) x %s(%s)" % (P[i]["n"], P[i]["g"], P[j]["n"], P[j]["g"]))
# flotantes por grupo: el grupo debe tocar el suelo (y=0) o apoyarse sobre la cara de arriba de otro grupo
def apoya(i):
    p = P[i]; y = p["a"][1]
    if abs(y) < 0.02: return True
    for j, q in enumerate(P):
        if q["g"] == p["g"]: continue
        if abs(q["b"][1] - y) < 0.02 and p["a"][0] < q["b"][0] and q["a"][0] < p["b"][0] and p["a"][2] < q["b"][2] and q["a"][2] < p["b"][2]:
            return True
    return False
COLGADOS = ("m_Pizarron", "m_Mapa", "luz_")   # van colgados de la pared
flotan = [g for g, l in GRUPOS.items() if g != "suelo" and not g.startswith(COLGADOS) and not any(apoya(i) for i in l)]
print("piezas", len(P), "grupos", len(GRUPOS), "choques", len(choques), "flotan", len(flotan))
for c in choques[:40]: print("  CHOQUE", c)
for f in flotan[:40]: print("  FLOTA", f)

# ================================================================== escribir .rbxlx
def c3u(c): return (0xFF << 24) | (c[0] << 16) | (c[1] << 8) | c[2]
ref = [0]
def nref():
    ref[0] += 1; return "RBX%d" % ref[0]
def prop_part(p, nombre_override=None):
    a, b = p["a"], p["b"]
    cx, cy, cz = [(a[k] + b[k]) / 2 for k in range(3)]
    sx, sy, sz = [b[k] - a[k] for k in range(3)]
    if p["f"] == 0:
        d = min(sx, sy, sz); sx = sy = sz = d
    s = ['<string name="Name">%s</string>' % escape(nombre_override or p["n"]),
         '<bool name="Anchored">true</bool>', '<bool name="CanCollide">%s</bool>' % ("true" if p["col"] else "false"),
         '<CoordinateFrame name="CFrame"><X>%.3f</X><Y>%.3f</Y><Z>%.3f</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>' % (cx, cy, cz),
         '<Vector3 name="size"><X>%.3f</X><Y>%.3f</Y><Z>%.3f</Z></Vector3>' % (sx, sy, sz),
         '<Color3uint8 name="Color3uint8">%d</Color3uint8>' % c3u(p["c"]),
         '<token name="Material">%d</token>' % p["m"], '<token name="shape">%d</token>' % p["f"],
         '<float name="Transparency">%g</float>' % p["t"], '<token name="TopSurface">0</token>', '<token name="BottomSurface">0</token>']
    return "".join(s)
etq_de = defaultdict(list)
for i, tx, h in ETQ: etq_de[i].append((tx, h))
def gui(tx, h):
    return ('<Item class="BillboardGui" referent="%s"><Properties><string name="Name">Etiqueta</string><bool name="AlwaysOnTop">true</bool>'
            '<UDim2 name="Size"><XS>%g</XS><XO>0</XO><YS>2.2</YS><YO>0</YO></UDim2><Vector3 name="StudsOffset"><X>0</X><Y>%g</Y><Z>0</Z></Vector3>'
            '<float name="MaxDistance">260</float><float name="LightInfluence">0</float></Properties>'
            '<Item class="TextLabel" referent="%s"><Properties><string name="Name">Texto</string><string name="Text">%s</string>'
            '<UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2><bool name="TextScaled">true</bool>'
            '<float name="BackgroundTransparency">0.25</float><Color3 name="BackgroundColor3"><R>0.1</R><G>0.1</G><B>0.12</B></Color3>'
            '<Color3 name="TextColor3"><R>1</R><G>1</G><B>1</B></Color3></Properties></Item></Item>') % (nref(), max(6, 1.05 * len(tx)), h, nref(), escape(tx))
# agrupar en carpetas / modelos por zona
def zona(p):
    a, b = p["a"], p["b"]; cx = (a[0] + b[0]) / 2; cz = (a[2] + b[2]) / 2
    if p["g"] in ("suelo",): return "Terreno"
    if p["g"] in ("calles", "lineas", "veredas") or p["g"].startswith("rp"): return "Calles"
    if max(abs(cx), abs(cz)) > 125: return "Borde"
    if cx > 0 and cz > 0: return "Centro_NE"
    if cx < 0 and cz > 0: return "Residencial_NO"
    if cx < 0 and cz < 0: return "Civico_SO"
    return "Parque_SE"
carpetas = defaultdict(lambda: defaultdict(list))
for i, p in enumerate(P):
    carpetas[zona(p)][p["g"]].append(i)
out = ['<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">', '<Item class="Workspace" referent="%s"><Properties><string name="Name">Workspace</string></Properties>' % nref(),
       '<Item class="Folder" referent="%s"><Properties><string name="Name">CiudadBlockout</string></Properties>' % nref()]
for zn, grupos in sorted(carpetas.items()):
    out.append('<Item class="Folder" referent="%s"><Properties><string name="Name">%s</string></Properties>' % (nref(), zn))
    for g, lista in sorted(grupos.items()):
        if len(lista) > 1 and g not in ("calles", "lineas", "veredas"):
            out.append('<Item class="Model" referent="%s"><Properties><string name="Name">%s</string></Properties>' % (nref(), escape(g)))
        for i in lista:
            p = P[i]
            cls = p.get("clase", "Part")
            extra = '<float name="Duration">0</float><bool name="Neutral">true</bool>' if cls == "SpawnLocation" else ""
            luzxml = ('<Item class="PointLight" referent="%s"><Properties><string name="Name">Luz</string><float name="Brightness">1.6</float>'
                      '<float name="Range">22</float><bool name="Shadows">true</bool><Color3 name="Color"><R>1</R><G>0.93</G><B>0.82</B></Color3></Properties></Item>' % nref()) if p.get("luz") else ""
            out.append('<Item class="%s" referent="%s"><Properties>%s%s</Properties>%s%s</Item>' % (cls, nref(), prop_part(p), extra, luzxml, "".join(gui(tx, h) for tx, h in etq_de.get(i, []))))
        if len(lista) > 1 and g not in ("calles", "lineas", "veredas"):
            out.append('</Item>')
    out.append('</Item>')
out.append('</Item></Item>')
out.append('<Item class="Lighting" referent="%s"><Properties><string name="Name">Lighting</string><float name="ClockTime">14.5</float><float name="Brightness">2.5</float>'
           '<Color3 name="Ambient"><R>0.45</R><G>0.45</G><B>0.47</B></Color3><Color3 name="OutdoorAmbient"><R>0.55</R><G>0.55</G><B>0.58</B></Color3>'
           '<bool name="GlobalShadows">true</bool></Properties></Item>' % nref())
out.append('</roblox>')
open(sys.argv[1] if len(sys.argv) > 1 else "CiudadMax_Blockout.rbxlx", "w", encoding="utf-8").write("".join(out))
json.dump(dict(piezas=len(P), choques=choques, flotan=flotan), open("revision.json", "w"), ensure_ascii=False, indent=1)
