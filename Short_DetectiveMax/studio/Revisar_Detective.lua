-- Revisión en modo edición: calibra, recorre los 49 s y lista choques de cuerpos y de cámara.
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortDetective.Escena:Clone() m.Parent = RS.ShortDetective m.Name = "EscenaTmp"
local m2 = RS.ShortDetective.Planos:Clone() m2.Parent = RS.ShortDetective m2.Name = "PlanosTmp"
local E = require(m) local P = require(m2)
m:Destroy() m2:Destroy()
local t0 = os.clock()
E.preparar(workspace)
print(string.format("PREPARAR %.2fs", os.clock() - t0))
local malos = E.revisar(_G.PASO or 0.1, P.total)
print("CHOQUES " .. #malos)
for i = 1, #malos do print(malos[i]) end
-- cámara: dentro del cuarto y sin atravesar nada
local SET = workspace.SetDetective
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = {SET.Estructura, SET.Muebles, SET.Ventana, SET.Props, workspace.ActoresDetective}
local cm = {}
for t = 0, P.total - 0.01, 0.1 do
	E.aplicar(t)
	local pos, obj, fov, sp = P.camara(t, E)
	local l = pos - E.O
	local fuera = l.X < -10.7 or l.X > 10.7 or l.Z < -8.7 or l.Z > 10.7 or l.Y < 0.3 or l.Y > 9.6
	local hits = workspace:GetPartBoundsInRadius(pos, 0.3, op)
	if fuera or #hits > 0 then
		local k = "plano " .. sp.n .. (fuera and " FUERA" or (" en " .. hits[1]:GetFullName():gsub("Workspace.SetDetective.", "")))
		if not cm[k] then cm[k] = {t, t} else cm[k][2] = t end
	end
end
local n = 0
for k, r in pairs(cm) do n = n + 1 print(string.format("CAM %.1f-%.1f %s", r[1], r[2], k)) end
print("CAMARA problemas " .. n)
_G.EDET = E _G.PDET = P
if not _G.DM_VER then workspace.ActoresDetective:Destroy() end
return true
