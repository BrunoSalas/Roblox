# Genera Cargar_Paquete.lua: crea ReplicatedStorage.PaqueteSinFreno con todos los scripts (fuente embebida)
# y, con el argumento 1, arma el set; siempre instala el short. Se ejecuta en Studio con "Ejecutar script" (archivo).
# uso: python3 cargar.py Cargar_Paquete.lua [1]
import sys
def esc(t): return "".join(ch if ord(ch) < 128 else "\\u{%x}" % ord(ch) for ch in t)
r = lambda f: esc(open(f, encoding="utf-8").read())
mods = [("ModuleScript", "Ruta", r("Ruta_SinFreno.lua")),
        ("ModuleScript", "Constructor", r("Constructor_PistaLobby.lua")),
        ("ModuleScript", "Escena", r("Escena_SinFreno.lua")),
        ("ModuleScript", "Planos", r("Planos_SinFreno.lua")),
        ("ModuleScript", "Instalar", r("Instalar_SinFreno.lua")),
        ("ModuleScript", "Revisar", r("Revisar_SinFreno.lua")),
        ("ModuleScript", "Vista", r("Vista_SinFreno.lua")),
        ("LocalScript", "Rodaje_SinFreno", r("Rodaje_SinFreno.client.lua"))]
construir = len(sys.argv) > 2 and sys.argv[2] == "1"
out = ['-- Carga el paquete de scripts del short "Max no tiene freno" (generado por cargar.py)',
       'local RS = game:GetService("ReplicatedStorage")',
       'local P = RS:FindFirstChild("PaqueteSinFreno") if P then P:Destroy() end',
       'P = Instance.new("Folder") P.Name = "PaqueteSinFreno" P.Parent = RS',
       'local function mk(cls, n, src) local s = Instance.new(cls) s.Name = n s.Source = src if cls == "LocalScript" then s.Enabled = false end s.Parent = P return s end']
for cls, n, src in mods:
    assert "]=====]" not in src
    out.append('mk("%s", "%s", [=====[%s]=====])' % (cls, n, src))
if construir:
    out.append('local c = P.Constructor:Clone() c.Parent = P require(c) c:Destroy()')
out.append('local i = P.Instalar:Clone() i.Parent = P require(i) i:Destroy()')
out.append('print("PAQUETE SinFreno cargado")')
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(out) + "\n")
print(sys.argv[1])
