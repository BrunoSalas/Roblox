-- Revisión en modo edición: calibra, recorre los 31 s y lista choques de cuerpos y de cámara.
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortSinFreno.Escena:Clone() m.Parent = RS.ShortSinFreno m.Name = "EscenaTmp"
local m2 = RS.ShortSinFreno.Planos:Clone() m2.Parent = RS.ShortSinFreno m2.Name = "PlanosTmp"
local E = require(m) local P = require(m2)
m:Destroy() m2:Destroy()
local t0 = os.clock()
E.preparar(workspace)
print(string.format("PREPARAR %.2fs", os.clock() - t0))
local malos = E.revisar(_G.PASO or 0.1, P.total)
print("CHOQUES " .. #malos)
for i = 1, #malos do print(malos[i]) end
-- cámara: que no quede dentro de paredes, árboles ni actores
local SET = workspace.SetSinFreno
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = {SET.Lobby, SET.Obstaculos, SET.Relleno, SET.Banderas, SET.Suelos, workspace.ActoresSinFreno}
local cm = {}
for t = 0, P.total - 0.01, 0.1 do
	E.aplicar(t)
	local pos, obj, fov, sp = P.camara(t, E)
	local fuera = pos.Y < E.piso(pos.X, pos.Z) + 0.3
	local hits = workspace:GetPartBoundsInRadius(pos, 0.3, op)
	local ok = {}
	for _, q in ipairs(hits) do if not q:IsDescendantOf(SET.Lobby.Grieta) then table.insert(ok, q) end end
	if fuera or #ok > 0 then
		local k = "plano " .. sp.n .. (fuera and " FUERA" or (" en " .. ok[1]:GetFullName():gsub("Workspace.SetSinFreno.", "")))
		if not cm[k] then cm[k] = {t, t} else cm[k][2] = t end
	end
end
local n = 0
for k, r in pairs(cm) do n = n + 1 print(string.format("CAM %.1f-%.1f %s", r[1], r[2], k)) end
print("CAMARA problemas " .. n)
E.aplicar(0) E.luz(0)
_G.ESF = E _G.PSF = P
if not _G.SF_VER then workspace.ActoresSinFreno:Destroy() end
return true
