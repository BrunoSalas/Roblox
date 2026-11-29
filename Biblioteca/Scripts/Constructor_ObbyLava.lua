-- Constructor del obby flotante de lava (barra de comandos). Crea workspace.ObbyIQ. Reutilizable.
local O = Vector3.new(0, 70, 0)
local V = Vector3.new local C3 = Color3.fromRGB
local M = Enum.Material
local old = workspace:FindFirstChild("ObbyIQ") if old then old:Destroy() end
local root = Instance.new("Folder") root.Name = "ObbyIQ" root.Parent = workspace
local function fol(n) local x = Instance.new("Folder") x.Name = n x.Parent = root return x end
local function p(par, n, s, pos, c, mat, rot)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = CFrame.new(O + pos) * (rot or CFrame.new())
	x.Anchored = true x.Color = c x.Material = mat or M.SmoothPlastic
	x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth x.Parent = par return x
end
local isla = fol("Islas")
local function islaEn(z, nombre)
	local f = Instance.new("Folder") f.Name = nombre f.Parent = isla
	p(f, "Pasto", V(20, 1, 14), V(0, -0.5, z), C3(96, 158, 64), M.Grass)
	p(f, "Tierra", V(19.6, 3, 13.6), V(0, -2.5, z), C3(122, 88, 58), M.Ground)
	p(f, "Roca1", V(16, 5, 11), V(0.5, -6.3, z), C3(112, 106, 100), M.Rock, CFrame.Angles(0, math.rad(4), 0))
	p(f, "Roca2", V(10, 5, 7), V(-0.5, -10.8, z + 0.5), C3(104, 98, 94), M.Rock, CFrame.Angles(0, math.rad(-7), math.rad(3)))
	p(f, "Roca3", V(5, 4, 3.6), V(0.8, -14.6, z), C3(96, 92, 88), M.Rock, CFrame.Angles(0, math.rad(12), 0))
end
islaEn(-7, "Inicio")
islaEn(31, "Meta")
-- canal de basalto bajo la lava
local canal = fol("Canal")
p(canal, "Fondo", V(22, 1, 24), V(0, -3.5, 12), C3(58, 54, 54), M.Basalt)
p(canal, "ParedI", V(1, 4, 24), V(-10.5, -2, 12), C3(70, 64, 62), M.Basalt)
p(canal, "ParedD", V(1, 4, 24), V(10.5, -2, 12), C3(70, 64, 62), M.Basalt)
p(canal, "RocaBajo1", V(20, 4, 22), V(0, -6, 12), C3(100, 95, 92), M.Rock)
p(canal, "RocaBajo2", V(12, 5, 14), V(1, -10, 11), C3(96, 92, 88), M.Rock, CFrame.Angles(0, math.rad(6), 0))
-- lava en baldosas (para borrarla por partes)
local lava = fol("Lava")
local i = 0
for zi, z in ipairs({2, 6, 10, 14, 18, 22}) do
	for xi, x in ipairs({-8, -4, 0, 4, 8}) do
		i = i + 1
		local t = p(lava, "L" .. zi .. "_" .. xi, V(4, 2, 4), V(x, -2, z), C3(255, 110, 30), M.CrackedLava)
		t.CastShadow = false
		if (zi + xi) % 3 == 0 then
			local f = Instance.new("Fire") f.Size = 3 f.Heat = 5 f.Color = C3(255, 120, 20) f.SecondaryColor = C3(255, 220, 60) f.Parent = t
		end
		if (zi + xi) % 4 == 1 then
			local l = Instance.new("PointLight") l.Color = C3(255, 120, 40) l.Brightness = 2 l.Range = 14 l.Parent = t
		end
	end
end
-- pilares de parkour
local pil = fol("Pilares")
for k, q in ipairs({V(-6, 0, 5), V(-3, 0, 10), V(-6, 0, 15), V(-3, 0, 20)}) do
	p(pil, "Pilar" .. k, V(3, 3, 3), V(q.X, -1.5, q.Z), C3(150, 150, 156), M.Slate)
end
-- puente (aparece en el Director)
local pu = fol("Puente")
for k, z in ipairs({2, 6, 10, 14, 18, 22}) do
	local b = p(pu, "Tabla" .. k, V(3.6, 0.8, 4), V(6, -0.4, z), C3(163, 112, 64), M.WoodPlanks)
	b.Transparency = 1 b.CanCollide = false
	local s = Instance.new("Sparkles") s.SparkleColor = C3(255, 240, 140) s.Enabled = false s.Parent = b
end
-- banderas de checkpoint
local ban = fol("Banderas")
for k, q in ipairs({V(-8.5, 0, -12.5), V(8.5, 0, 36.5)}) do
	p(ban, "Poste" .. k, V(0.4, 7, 0.4), q + V(0, 3.5, 0), C3(230, 230, 230), M.Metal)
	p(ban, "Tela" .. k, V(0.15, 2, 3), q + V(0, 6, 1.6), C3(60, 200, 90), M.Fabric)
end
local sp = Instance.new("SpawnLocation") sp.Name = "Spawn" sp.Size = V(6, 0.1, 6) sp.CFrame = CFrame.new(O + V(0, 0.05, -10))
sp.Anchored = true sp.Enabled = false sp.Duration = 0 sp.Neutral = true sp.Color = C3(200, 200, 205) sp.TopSurface = Enum.SurfaceType.Smooth sp.Parent = root
local sel = p(root, "SelArea", V(20, 2.2, 24), V(0, -2, 12), C3(255, 255, 255)) sel.Transparency = 1 sel.CanCollide = false
-- árboles reutilizados del pueblo
local arboles = {}
for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "Arbol" and d:IsA("Model") and d.Parent ~= root then table.insert(arboles, d) if #arboles >= 2 then break end end end
for k, q in ipairs({V(7.5, 0, -11.5), V(-7.5, 0, 35.5), V(-8, 0, 27)}) do
	local a = arboles[(k - 1) % math.max(#arboles, 1) + 1]
	if a then
		local c = a:Clone() c.Parent = isla
		local cf, s = c:GetBoundingBox()
		local off = c:GetPivot().Position - cf.Position
		c:PivotTo(CFrame.new(O + q + V(off.X * 0, off.Y + s.Y / 2, off.Z * 0)) * CFrame.Angles(0, math.rad(k * 70), 0))
	end
end
print("OBBY listo", #lava:GetChildren(), #arboles)
