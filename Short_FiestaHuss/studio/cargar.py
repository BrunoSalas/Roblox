# Genera Cargar_Paquete.lua: crea ReplicatedStorage.PaqueteFiesta con todos los scripts (fuente embebida)
# y, si CONSTRUIR/INSTALAR están en true, arma el set e instala el short. Se ejecuta con Ventana > Script > Ejecutar script.
import sys
r = lambda f: open(f, encoding="utf-8").read()
mods = [("ModuleScript", "Constructor", r("Constructor_PuebloNoche.lua") + "\nreturn true\n"),
        ("ModuleScript", "Escena", r("Escena_Fiesta.lua")),
        ("ModuleScript", "Planos", r("Planos_Fiesta.lua")),
        ("ModuleScript", "Instalar", r("Instalar_Fiesta.lua")),
        ("ModuleScript", "Revisar", r("Revisar_Fiesta.lua")),
        ("ModuleScript", "Vista", r("Vista_Fiesta.lua")),
        ("LocalScript", "Rodaje_Fiesta", r("Rodaje_Fiesta.client.lua"))]
construir = len(sys.argv) > 2 and sys.argv[2] == "1"
out = ['-- Carga el paquete de scripts del short "Everybody goes out partying" (generado por cargar.py)',
       'local RS = game:GetService("ReplicatedStorage")',
       'local P = RS:FindFirstChild("PaqueteFiesta") if P then P:Destroy() end',
       'P = Instance.new("Folder") P.Name = "PaqueteFiesta" P.Parent = RS',
       'local function mk(cls, n, src) local s = Instance.new(cls) s.Name = n s.Source = src if cls == "LocalScript" then s.Enabled = false end s.Parent = P return s end']
for cls, n, src in mods:
    assert "]=====]" not in src
    out.append('mk("%s", "%s", [=====[%s]=====])' % (cls, n, src))
if construir:
    out.append('local c = P.Constructor:Clone() c.Parent = P require(c) c:Destroy()')
out.append('local i = P.Instalar:Clone() i.Parent = P require(i) i:Destroy()')
out.append('print("PAQUETE cargado")')
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(out) + "\n")
print(sys.argv[1])
