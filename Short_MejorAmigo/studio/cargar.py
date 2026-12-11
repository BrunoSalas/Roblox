# Genera Cargar_Paquete.lua: crea ReplicatedStorage.PaqueteSpawn con todos los scripts (fuente embebida),
# con el argumento 1 arma el set; siempre instala el short. En Studio: Modelo/Archivo -> "Ejecutar script" con este archivo.
# uso: python3 cargar.py Cargar_Paquete.lua [1]
import sys
r = lambda f: open(f, encoding="utf-8").read()
mods = [("ModuleScript", "Constructor", r("Constructor_Spawn.lua")),
        ("ModuleScript", "Escena", r("Escena_Spawn.lua")),
        ("ModuleScript", "Planos", r("Planos_Spawn.lua")),
        ("ModuleScript", "Instalar", r("Instalar_Spawn.lua")),
        ("ModuleScript", "Revisar", r("Revisar_Spawn.lua")),
        ("ModuleScript", "Vista", r("Vista_Spawn.lua")),
        ("LocalScript", "Rodaje_Spawn", r("Rodaje_Spawn.client.lua"))]
construir = len(sys.argv) > 2 and sys.argv[2] == "1"
out = ['-- Carga el paquete de scripts del short "Todos aparecen con su mejor amigo" (generado por cargar.py)',
       'local RS = game:GetService("ReplicatedStorage")',
       'local P = RS:FindFirstChild("PaqueteSpawn") if P then P:Destroy() end',
       'P = Instance.new("Folder") P.Name = "PaqueteSpawn" P.Parent = RS',
       'local function mk(cls, n, src) local s = Instance.new(cls) s.Name = n s.Source = src if cls == "LocalScript" then s.Enabled = false end s.Parent = P return s end']
for cls, n, src in mods:
    assert "]=====]" not in src
    out.append('mk("%s", "%s", [=====[%s]=====])' % (cls, n, src))
if construir:
    out.append('local c = P.Constructor:Clone() c.Parent = P require(c) c:Destroy()')
out.append('local i = P.Instalar:Clone() i.Parent = P require(i) i:Destroy()')
out.append('print("PAQUETE Spawn cargado")')
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(out) + "\n")
print(sys.argv[1])
