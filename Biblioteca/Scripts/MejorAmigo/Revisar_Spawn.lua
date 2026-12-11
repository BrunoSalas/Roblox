-- Revisión en modo edición: calibra, recorre los 53 s y lista choques de cuerpos y de cámara.
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortSpawn.Escena:Clone() m.Parent = RS.ShortSpawn m.Name = "EscenaTmp"
local m2 = RS.ShortSpawn.Planos:Clone() m2.Parent = RS.ShortSpawn m2.Name = "PlanosTmp"
local E = require(m) local P = require(m2)
m:Destroy() m2:Destroy()
local t0 = os.clock()
E.preparar(workspace)
print(string.format("PREPARAR %.2fs", os.clock() - t0))
local malos = E.revisar(_G.PASO or 0.1, P.total)
print("CHOQUES " .. #malos)
for i = 1, math.min(#malos, 400), 5 do print(table.concat(malos, "  |  ", i, math.min(i + 4, #malos))) end
-- cámara: no puede quedar dentro de nada ni bajo el suelo
local SET = workspace.SetAbrazos
local env = {SET, workspace.SetSpawn.Cartel, workspace.ActoresSpawn}
if workspace:FindFirstChild("Pueblo") then table.insert(env, workspace.Pueblo) end
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = env
local cm = {}
for t = 0, P.total - 0.01, 0.1 do
	E.aplicar(t)
	local pos, obj, fov, sp = P.camara(t, E)
	local fuera = pos.Y < E.piso(pos.X, pos.Z) + 0.3
	local hits = {}
	for _, q in ipairs(workspace:GetPartBoundsInRadius(pos, 0.3, op)) do if q.Transparency < 1 then table.insert(hits, q) end end
	-- algo tapa al sujeto (raycast cámara -> objetivo)
	local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {SET.Arboles, SET.Banco, SET.Farol, workspace.Pueblo, workspace.SetSpawn.Cartel}
	local r = workspace:Raycast(pos, (obj - pos) * 0.92, rp)
	if fuera or #hits > 0 or r then
		local k = "plano " .. sp.n .. (fuera and " FUERA" or (#hits > 0 and (" en " .. hits[1]:GetFullName():gsub("Workspace.", "")) or (" TAPA " .. r.Instance:GetFullName():gsub("Workspace.", ""))))
		if not cm[k] then cm[k] = {t, t} else cm[k][2] = t end
	end
end
local n = 0
local cl = {} for k, r in pairs(cm) do n = n + 1 table.insert(cl, string.format("CAM %.1f-%.1f %s", r[1], r[2], k)) end table.sort(cl) for i = 1, #cl, 4 do print(table.concat(cl, "  |  ", i, math.min(i + 3, #cl))) end
print("CAMARA problemas " .. n)
E.aplicar(0) E.luz(0)
_G.ESP = E _G.PSP = P
if not _G.SP_VER then workspace.ActoresSpawn:Destroy() end
return true
