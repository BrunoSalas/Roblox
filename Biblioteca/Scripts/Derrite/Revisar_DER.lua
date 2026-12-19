-- Revisión en modo edición: arma los actores, recorre los 65 s y lista choques de cuerpos y de cámara. Luego lo borra todo.
local RS = game:GetService("ReplicatedStorage")
local F = RS:WaitForChild("ShortDER")
local m = F.Escena:Clone() m.Parent = F m.Name = "EscenaTmp"
local m2 = F.Planos:Clone() m2.Parent = F m2.Name = "PlanosTmp"
local ok, err = pcall(function()
	local E = require(m) local P = require(m2)
	local t0 = os.clock()
	E.preparar(workspace)
	print(string.format("PREPARAR %.2fs", os.clock() - t0))
	local malos = E.revisar(_G.PASO or 0.25, P.total)
	print("CHOQUES " .. #malos)
	print("REVISION en curso: camara...")
	for i = 1, math.min(#malos, 300), 4 do print(table.concat(malos, "  |  ", i, math.min(i + 3, #malos))) end
	local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = {workspace.CiudadDeMax}
	local cm, lista = {}, {}
	for t = 0, P.total - 0.01, 0.2 do
		if math.floor(t * 5) % 4 == 0 then task.wait() end
		E.aplicar(t)
		local pos, obj, fov, sp = P.camara(t, E)
		local hits = {}
		for _, q in ipairs(workspace:GetPartBoundsInRadius(pos, 0.4, op)) do if q.Transparency < 1 then table.insert(hits, q) end end
		local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {workspace.CiudadDeMax}
		local r = workspace:Raycast(pos, (obj - pos) * 0.9, rp)
		if #hits > 0 or (r and r.Instance.Transparency < 0.5) then
			local k = "plano " .. sp.n .. ((#hits > 0) and (" en " .. hits[1]:GetFullName():gsub("Workspace.", "")) or (" TAPA " .. r.Instance:GetFullName():gsub("Workspace.", "")))
			if not cm[k] then cm[k] = {t, t} table.insert(lista, k) else cm[k][2] = t end
		end
	end
	print("CAMARA problemas " .. #lista)
	for _, k in ipairs(lista) do print(string.format("%05.1f-%05.1f %s", cm[k][1], cm[k][2], k)) end
end)
m:Destroy() m2:Destroy()
for _, n in ipairs({"ActoresDER", "PropsDER"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
if not ok then warn("REVISAR error: " .. tostring(err)) end
return true
