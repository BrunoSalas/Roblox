import sys, json
sys.path.insert(0, "/home/claude/ep")
from sim import validar
S = []
def a(t0, t1, **k): S.append(dict(t0=t0, t1=t1, **k))
# convenciones: d = dirección sujeto->cámara. Mía mira +z, la cita (D) mira -z, Max (W=35.6,-7.4) mira -x.
MIA_F = (-0.45, 0.3, 0.87)
CITA_F = (-0.5, 0.3, -0.82)   # cara de la cita desde el SO (detrás-izq de Mía)
MAX_F = (-0.2, 0.3, -0.97)     # cara de Max 3/4 desde el SO
PERFIL = (26.8, 4.9, -6.2)      # dos en perfil desde el oeste
# 1 título
a(0, 0.8, p=(33, 3, -6), cam=(18, 10, -6), fov=60, mov="whip")
a(0.8, 1.7, s="Mia", d=(0.9, 0.2, 0.45), dist=6.5, ly=-1, fov=48, mov="in")
a(1.7, 2.4, s="Max", d=(-1, 0.45, 0.15), dist=6.5, ly=-1, fov=48, mov="in", ok=("Mesa1",))
a(2.4, 3.0, p=(34, 3.6, -7), cam=(31, 5.2, -13.6), fov=55, mov="out", ok=("Mia", "Max"))
# tacaño
a(3.0, 3.9, s="Pancho", d=CITA_F, dist=5.2, ly=-0.7, fov=45, mov="snap")
a(3.9, 4.6, s="Mia", d=MIA_F, dist=4.8, ly=-0.7, fov=45, mov="in")
a(4.6, 5.4, s="Cuenta", d=(-0.35, 0.85, -0.4), dist=3.0, ly=0, fov=45, mov="snap", ok=("Pancho", "Mia", "Max"))
a(5.4, 6.2, s="Pancho", d=CITA_F, dist=4.2, ly=-0.5, fov=42, mov="in")
a(6.2, 7.0, s="Pancho", d=(-0.5, 0.2, -0.85), dist=3.2, ly=-0.3, fov=40, mov="snap", shake=True, dutch=6)
a(7.0, 8.2, p=(33.8, 4.4, -4.4), cam=(29.5, 5.6, -10.2), fov=52, mov="in", ok=("Pancho", "Max", "Mia"))
a(8.2, 9.0, s="Mia", d=(-0.55, 0.22, 0.83), dist=4.4, ly=-0.6, fov=42, mov="still")
a(9.0, 10.0, p=(33, 4.3, -6), cam=PERFIL, fov=55, mov="out", dutch=5, ok=("Pancho", "Mia", "Max"))
# presumido
a(10.0, 10.8, s="Heli", cam=(31, 6, 3), ly=2.5, fov=42, mov="in", shake=True)
a(10.8, 11.6, s="Max", d=MAX_F, dist=5.5, ly=-0.8, fov=45, mov="snap", shake=True, dutch=6)
a(11.6, 12.4, p=(33, 3.6, -6), cam=(29.3, 7, -4.2), fov=52, mov="snap", shake=True, ok=("Mia",))
a(12.4, 13.4, p=(31.5, 2.5, 10.5), cam=(24.5, 4.5, 3.5), fov=58, mov="out", ok=("Rico",))
a(13.4, 14.2, s="Rico", d=(0.25, 0.15, -1), dist=6.5, ly=-0.8, fov=48, mov="in")
a(14.2, 15.0, s="Mia", d=MIA_F, dist=4.6, ly=-0.6, fov=42, mov="snap")
a(15.0, 15.9, s="Rico", d=CITA_F, dist=4.4, ly=-0.5, fov=42, mov="in")
a(15.9, 16.7, s="Pan", d=(-1, 0.35, 0.1), dist=3.0, ly=0, fov=42, mov="snap", ok=("Rico", "Mia", "Max"))
a(16.7, 17.4, s="Rico", d=(-0.7, 0.25, -0.7), dist=4.6, ly=-0.5, fov=45, mov="still")
a(17.4, 18.0, s="Max", d=MAX_F, dist=4.4, ly=-0.5, fov=42, mov="in")
# celoso
a(18.0, 18.8, p=(34, 4.3, -6.5), cam=PERFIL, fov=55, mov="in", ok=("Mia", "Max", "Kevin"))
a(18.8, 19.6, s="Mia", d=MIA_F, dist=4.6, ly=-0.6, fov=42, mov="snap")
a(19.6, 20.6, s="Kevin", d=CITA_F, dist=3.9, ly=-0.4, fov=40, mov="in", dutch=6)
a(20.6, 21.6, s="Max", d=(0.2, 0.3, -1), dist=7, ly=-1, fov=50, mov="still")
a(21.6, 22.6, s="Kevin", cam=(39.4, 4.6, -13.6), ly=-1, fov=48, mov="in")
a(22.6, 23.8, p=(39.4, 3, -8), cam=(32.5, 5, -13.8), fov=55, mov="out", ok=("Kevin", "Max", "Barril"))
a(23.8, 24.3, p=(40.2, 4, -6), cam=(36.5, 5.4, -1.0), fov=55, mov="snap", ok=("Kevin", "Max"))
a(24.3, 25.0, s="Max", d=(-0.85, 0.15, 0.5), dist=4.6, ly=-0.6, fov=44, mov="snap", shake=True)
a(25.0, 25.7, p=(39.5, 1, -6.5), cam=(36.2, 4.2, -3.8), fov=52, mov="still", ok=("Kevin", "Max"))
a(25.7, 26.4, s="Kevin", d=(-0.1, 0.25, 1.0), dist=5, ly=-0.6, fov=44, mov="in", dutch=5)
a(26.4, 27.0, s="Max", d=(-0.95, 0.15, 0.3), dist=5.5, ly=-1, fov=46, mov="out")
# gamer
a(27.0, 27.8, s="Pixel", d=CITA_F, dist=4.4, ly=-0.6, fov=42, mov="snap")
a(27.8, 28.8, s="Mia", d=MIA_F, dist=4.6, ly=-0.6, fov=42, mov="in")
a(28.8, 29.6, s="Consola", d=(0.15, 0.75, -0.65), dist=3.6, ly=0, fov=48, mov="still", ok=("Pixel",))
a(29.6, 30.6, p=(33, 4.3, -6), cam=PERFIL, fov=55, mov="in", ok=("Mia", "Pixel", "Max"))
a(30.6, 31.6, s="Mia", d=MIA_F, dist=3.9, ly=-0.4, fov=40, mov="in")
a(31.6, 32.8, p=(31, 3, -7), cam=(24.5, 6.5, -1.5), fov=55, mov="out", ok=("Mia", "Pixel", "Max"))
a(32.8, 33.8, s="Pixel", d=CITA_F, dist=3.8, ly=-0.4, fov=42, mov="in")
a(33.8, 34.6, s="Pixel", d=(-0.3, 0.15, -1), dist=6, ly=-1, fov=50, mov="snap", shake=True)
a(34.6, 35.6, p=(33, 3, -5), cam=(25, 8.5, -8.5), fov=55, mov="out", dutch=6, ok=("Pixel", "Max"))
a(35.6, 36.4, s="Cuenta", d=(-0.45, 0.8, -0.3), dist=3.0, ly=0, fov=42, mov="snap", ok=("Pixel", "Max"))
a(36.4, 37.0, s="Pixel", d=CITA_F, dist=4.2, ly=-0.5, fov=44, mov="still")
# de verdad
a(37.0, 37.8, s="Leo", d=(0.85, 0.3, 0.5), dist=6.5, ly=-1, fov=48, mov="in")
a(37.8, 38.8, s="Mia", d=(0.45, 0.3, 0.85), dist=4.6, ly=-0.6, fov=42, mov="snap")
a(38.8, 39.8, p=(33, 4.6, -6), cam=(28.2, 5.0, -6.6), fov=50, mov="in", ok=("Leo", "Mia"))
a(39.8, 41.0, s="Mia", d=MIA_F, dist=4.0, ly=-0.5, fov=40, mov="in")
a(41.0, 42.2, p=(33, 4.3, -6), cam=PERFIL, fov=55, mov="in", ok=("Mia", "Leo"))
a(42.2, 43.2, s="Leo", d=CITA_F, dist=4.2, ly=-0.5, fov=42, mov="still")
a(43.2, 44.2, s="Mia", d=(0.75, 0.22, 0.6), dist=4.4, ly=-0.5, fov=42, mov="still")
a(44.2, 45.2, s="Max", d=(-0.2, 0.3, -1), dist=6.5, ly=-1, fov=48, mov="in")
a(45.2, 46.0, s="Cuenta", d=(-0.4, 0.85, -0.35), dist=3.0, ly=0, fov=42, mov="snap", ok=("Leo", "Mia", "Max"))
a(46.0, 46.8, s="Max", d=(-0.45, 0.08, -0.9), dist=4.2, ly=-0.2, fov=40, mov="snap")
a(46.8, 48.0, p=(34, 3, -6), cam=(25, 7.5, -10), fov=55, mov="out", ok=("Mia", "Leo", "Max"))
# tropiezo (casa 2)
a(48.0, 49.2, s="Leo", d=(0.45, 0.15, -0.94), dist=8, ly=-1, fov=50, mov="out", ok=("Mia",))
a(49.2, 50.4, s="Mia", d=(0.6, 0.15, -0.8), dist=5, ly=-0.8, fov=45, mov="in")
a(50.4, 51.2, p=(36.0, 0.8, 36.3), cam=(39.6, 1.8, 33.6), fov=50, mov="snap", ok=("Leo", "Mia"))
a(51.2, 52.0, p=(36.1, 1.0, 36.6), cam=(32.1, 7.0, 33.0), fov=50, mov="snap", shake=True, ok=("Leo", "Mia"))
a(52.0, 53.2, p=(35.6, 3, 35.0), cam=(29.8, 4.5, 29.6), fov=50, mov="in", ok=("Leo", "Mia"))
a(53.2, 54.0, s="Mia", d=(-0.98, 0.12, 0.19), dist=4.2, ly=-0.5, fov=42, mov="still")
# final: Max limpia, vuelven los 4 rechazados, se congelan todos, Max se desmaya
a(54.0, 55.4, s="Max", d=(-0.75, 0.35, 0.45), dist=5.5, ly=-1, fov=46, mov="in")
a(55.4, 56.6, p=(33, 3.4, -6), cam=(30.5, 6.5, -15.5), fov=55, mov="out", ok=("Pancho", "Rico", "Kevin", "Pixel", "Max"))
a(56.6, 57.4, s="Consola", d=(-0.7, 0.75, 0.0), dist=3.4, ly=0, fov=50, mov="in", ok=("Pixel",))
a(57.4, 58.0, p=(33.5, 3.0, -6.6), cam=(33.5, 10, -13.5), fov=55, mov="in", ok=("Pancho", "Rico", "Kevin", "Pixel", "Max"))
a(58.0, 58.9, p=(33, 3.4, -6), cam=(25, 6, -2.5), fov=55, mov="snap", shake=True, dutch=6, ok=("Pancho", "Rico", "Kevin", "Pixel", "Max"))
a(58.9, 59.7, s="Max", d=(0.35, 0.12, -1), dist=4.3, ly=-0.4, fov=44, mov="in")
a(59.7, 60.5, p=(36.3, 1.0, -10.4), cam=(38.8, 5.5, -14.2), fov=50, mov="snap", shake=True, ok=("Max",))
a(60.5, 62.0, p=(34, 2.5, -7.5), cam=(33, 17, -19), fov=60, mov="out", ok=("Pancho", "Rico", "Kevin", "Pixel", "Max"))
for i, sh in enumerate(S): sh["n"] = i + 1
if __name__ == "__main__":
    prev = 0
    for sh in S:
        assert abs(sh["t0"] - prev) < 1e-9 and sh["t1"] - sh["t0"] <= 2.5, sh; prev = sh["t1"]
    malos = validar(S)
    print("planos", len(S), "malos", len(malos))
    if "--lua" in sys.argv:
        def v(t): return "V(%s)" % ", ".join(str(x) for x in t)
        out = ['-- Planos del short "Tipos de jugadores en una cita" (ModuleScript en ReplicatedStorage/ShortCita/Planos)', "local V = Vector3.new", "local P = {}", "P.total = 62.0", "P.planos = {"]
        for sh in S:
            f = [f"n = {sh['n']}", f"t0 = {sh['t0']}", f"t1 = {sh['t1']}"]
            if "s" in sh: f.append(f's = "{sh["s"]}"')
            if "p" in sh: f.append("p = " + v(sh["p"]))
            if "cam" in sh: f.append("cam = " + v(sh["cam"]))
            if "d" in sh: f.append("d = " + v(sh["d"]))
            for key in ["dist", "ly", "fov"]:
                if key in sh: f.append(f"{key} = {sh[key]}")
            f.append(f'mov = "{sh["mov"]}"')
            if "dutch" in sh: f.append(f"dutch = {sh['dutch']}")
            if sh.get("shake"): f.append("shake = true")
            out.append("\t{" + ", ".join(f) + "},")
        out += ["}", "return P", ""]
        open("/home/claude/ep/studio/Planos.lua", "w").write("\n".join(out))
        json.dump(S, open("/home/claude/ep/planos.json", "w"), ensure_ascii=False, indent=0)
        print("Planos.lua escrito")
