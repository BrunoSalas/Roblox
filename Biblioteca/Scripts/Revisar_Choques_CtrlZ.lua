-- Revisión en modo edición: calibra, recorre los 60 s y lista choques. Luego deja la escena en el tiempo T de vista.
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortCtrlZ.Escena:Clone() m.Parent = RS.ShortCtrlZ m.Name = "EscenaTmp"
local E = require(m)
E.preparar(workspace)
local malos = E.revisar(0.1)
print("CHOQUES " .. #malos)
for i = 1, #malos, 6 do print(table.concat(malos, " ; ", i, math.min(#malos, i + 5))) end
_G.ECZ = E
E.aplicar(_G.TVISTA or 10.8) E.ponerCaras(_G.TVISTA or 10.8)
m:Destroy()
