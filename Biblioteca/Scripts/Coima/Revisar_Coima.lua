-- Revisión en modo edición: calibra, recorre los 62 s y lista choques de cuerpos y de cámara.
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortCoima.Escena:Clone() m.Parent = RS.ShortCoima m.Name = "EscenaTmp"
local m2 = RS.ShortCoima.Planos:Clone() m2.Parent = RS.ShortCoima m2.Name = "PlanosTmp"
local E = require(m) local P = require(m2)
m:Destroy() m2:Destroy()
local t0 = os.clock()
E.preparar(workspace)
print(string.format("PREPARAR %.2fs", os.clock() - t0))
local malos = E.revisar(_G.PASO or 0.1, P.total)
print("CHOQUES " .. #malos)
for i = 1, #malos do print(malos[i]) end
-- cámara: dentro del cuarto y sin atravesar nada
local SET = workspace.SetCoima
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = {SET.Caseta, SET.Conos, SET.Relleno, SET.Suelos, SET.Montanas, workspace.ActoresCoima}
local opAuto = OverlapParams.new() opAuto.FilterType = Enum.RaycastFilterType.Include opAuto.FilterDescendantsInstances = {SET.Patrullero}
local cm = {}
for t = 0, P.total - 0.01, 0.1 do
	E.aplicar(t)
	local pos, obj, fov, sp = P.camara(t, E)
	local fuera = pos.Y < E.piso(pos.X, pos.Z) + 0.3
	local hits = workspace:GetPartBoundsInRadius(pos, 0.3, op)
	if not sp.auto then for _, q in ipairs(workspace:GetPartBoundsInRadius(pos, 0.3, opAuto)) do table.insert(hits, q) end end
	if fuera or #hits > 0 then
		local k = "plano " .. sp.n .. (fuera and " FUERA" or (" en " .. hits[1]:GetFullName():gsub("Workspace.SetCoima.", "")))
		if not cm[k] then cm[k] = {t, t} else cm[k][2] = t end
	end
end
local n = 0
for k, r in pairs(cm) do n = n + 1 print(string.format("CAM %.1f-%.1f %s", r[1], r[2], k)) end
print("CAMARA problemas " .. n)
E.aplicar(0) E.luz(0)
_G.ECO = E _G.PCO = P
if not _G.CO_VER then workspace.ActoresCoima:Destroy() end
return true
