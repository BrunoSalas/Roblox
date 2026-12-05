-- Constructor del set de "Un solo respawn" (ejecutar en Edit sobre una copia de SerieMax_Base).
-- Barranco al sureste (eje x, centro z=118, suelo y=0, bordes y=16), puente viejo en x=100,
-- parque con trampolín cerrado en (56,0,118) y pancarta de la fiesta en el escenario.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local T = workspace.Terrain
local old = workspace:FindFirstChild("SetUSR") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "SetUSR"
-- 1) quitar decorado en la zona
for _, c in ipairs(workspace.Pueblo.Decorado:GetChildren()) do
	local p = c:IsA("Model") and c:GetPivot().Position or (c:IsA("BasePart") and c.Position)
	if p and p.X > 36 and p.X < 140 and p.Z > 76 and p.Z < 160 then c:Destroy() end
end
-- 2) terreno: bordes del barranco
local function sm(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
for x = 64, 136, 4 do
	for z = 72, 164, 4 do
		local dz = math.abs(z - 118)
		local h = 0
		if dz >= 10 and dz <= 22 then h = 16 elseif dz > 22 then h = 16 * sm(1 - (dz - 22) / 18) end
		h = h * sm((x - 64) / 12)
		if math.sqrt(x * x + z * z) > 172 then h = 0 end
		if h >= 1 then
			local roca = dz < 15
			T:FillBlock(CF(x, h / 2, z), V(4, h, 4), roca and Enum.Material.Rock or Enum.Material.Ground)
			if not roca then T:FillBlock(CF(x, h - 1, z), V(4, 2, 4), Enum.Material.LeafyGrass) end
		end
	end
	task.wait()
end
-- piedras en el fondo del barranco y arroyo
T:FillBlock(CF(108, 0.6, 125), V(48, 1.2, 4), Enum.Material.Water)
for i, p in ipairs({V(80, 0, 111), V(92, 0, 126.5), V(118, 0, 110), V(126, 0, 127)}) do T:FillBall(p, 2 + i % 2, Enum.Material.Rock) end
local function parte(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local rng = Random.new(7)
local function madera() local k = rng:NextNumber(0.75, 1.1) return C3(130 * k, 88 * k, 52 * k) end
-- 3) puente viejo
local P = Instance.new("Model") P.Name = "PuenteViejo" P.Parent = S
local Y = 16.4
local function tramo(nombre, z0, z1, hinge)
	local m = Instance.new("Model") m.Name = nombre m.Parent = P
	local zc, L = (z0 + z1) / 2, math.abs(z1 - z0)
	local b = parte(m, "Bisagra", V(1, 1, 1), CF(100, Y, hinge or zc), C3(60, 60, 60)) b.Transparency = 1 b.CanCollide = false
	m.PrimaryPart = b
	local n = math.floor(L / 2 + 0.5)
	for i = 0, n - 1 do
		local z = math.min(z0, z1) + 1 + i * 2
		local pl = parte(m, "Tabla", V(9 + rng:NextNumber(-0.3, 0.3), 0.6, 1.8), CF(100 + rng:NextNumber(-0.25, 0.25), Y - 0.3, z) * CFrame.Angles(math.rad(rng:NextNumber(-1.5, 1.5)), math.rad(rng:NextNumber(-2, 2)), 0), madera(), Enum.Material.WoodPlanks)
	end
	for _, x in ipairs({96, 104}) do
		parte(m, "Larguero", V(0.8, 1.2, L), CF(x, Y - 1.2, zc), C3(95, 62, 38), Enum.Material.Wood)
		parte(m, "Baranda", V(0.4, 0.4, L), CF(x + (x < 100 and -0.4 or 0.4), Y + 3, zc) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-1, 1))), C3(110, 74, 44), Enum.Material.Wood)
		for zz = math.min(z0, z1) + 0.5, math.max(z0, z1) - 0.4, 3.2 do
			parte(m, "Poste", V(0.5, 3.4, 0.5), CF(x + (x < 100 and -0.4 or 0.4), Y + 1.4, zz), C3(105, 70, 42), Enum.Material.Wood)
		end
	end
	return m
end
tramo("FijoN", 102, 108) tramo("FijoS", 128, 134)
local MN = tramo("MitadN", 108, 117.4, 108)
local MS = tramo("MitadS", 118.6, 128, 128)
for i, z in ipairs({117.0, 118.0, 119.0}) do parte(P, "TablaSuelta" .. i, V(9, 0.6, 0.9), CF(100, Y - 0.3, z), madera(), Enum.Material.WoodPlanks) end
-- grieta en una tabla de la mitad norte (cerca del centro)
parte(MN, "Grieta", V(3.4, 0.05, 0.12), CF(99.2, Y + 0.03, 115.6) * CFrame.Angles(0, math.rad(25), 0), C3(25, 18, 12))
parte(MN, "Grieta2", V(2.2, 0.05, 0.1), CF(101.6, Y + 0.03, 115.2) * CFrame.Angles(0, math.rad(-35), 0), C3(25, 18, 12))
-- pilares en los bordes
for _, z in ipairs({107.5, 128.5}) do for _, x in ipairs({95.6, 104.4}) do parte(P, "Pilar", V(1.4, 18, 1.4), CF(x, Y - 9, z), C3(85, 56, 34), Enum.Material.Wood) end end
-- guirnaldas: banderines y luces sobre la baranda
local cols = {C3(230, 60, 60), C3(250, 200, 50), C3(70, 160, 230), C3(90, 200, 110), C3(240, 130, 200)}
local G = Instance.new("Folder") G.Name = "Guirnaldas" G.Parent = P
for _, x in ipairs({95.4, 104.6}) do
	for i = 0, 31 do
		local z = 102.5 + i
		local sag = 1.2 * math.sin(((z - 102) % 8) / 8 * math.pi)
		local f = parte(G, "Banderin", V(0.1, 0.9, 0.7), CF(x, Y + 5.4 - sag, z), cols[i % 5 + 1], Enum.Material.Fabric, Enum.PartType.Wedge)
		f.CFrame = CF(x, Y + 5.4 - sag, z) * CFrame.Angles(math.pi, 0, 0)
		if i % 2 == 0 then local l = parte(G, "Luz", V(0.35, 0.35, 0.35), CF(x, Y + 5.9 - sag, z + 0.5), C3(255, 220, 140), Enum.Material.Neon, Enum.PartType.Ball) end
	end
	for _, z in ipairs({102.3, 110.3, 118, 125.7, 133.7}) do parte(G, "Mastil", V(0.3, 6, 0.3), CF(x, Y + 3, z), C3(105, 70, 42), Enum.Material.Wood) end
end
-- 4) parque con trampolín cerrado
local TR = Instance.new("Model") TR.Name = "Trampolin" TR.Parent = S
local c0 = V(56, 0, 118)
local base = parte(TR, "Base", V(1, 1, 1), CF(c0), C3(0, 0, 0)) base.Transparency = 1 base.CanCollide = false TR.PrimaryPart = base
local lona = parte(TR, "Lona", V(0.2, 11, 11), CF(c0 + V(0, 2.6, 0)) * CFrame.Angles(0, 0, math.pi / 2), C3(25, 25, 30), Enum.Material.Fabric, Enum.PartType.Cylinder)
for i = 0, 23 do
	local a = i / 24 * math.pi * 2
	local p = c0 + V(math.cos(a) * 6.1, 2.75, math.sin(a) * 6.1)
	parte(TR, "Aro", V(0.7, 0.5, 1.7), CFrame.lookAt(p, c0 + V(0, 2.75, 0)), C3(40, 120, 220), Enum.Material.SmoothPlastic)
	if i % 2 == 0 then parte(TR, "Resorte", V(0.15, 0.15, 0.7), CFrame.lookAt(c0 + V(math.cos(a) * 5.6, 2.6, math.sin(a) * 5.6), c0 + V(0, 2.6, 0)), C3(190, 190, 200), Enum.Material.Metal) end
end
for i = 0, 5 do
	local a = i / 6 * math.pi * 2 + 0.26
	parte(TR, "Pata", V(0.4, 2.6, 0.4), CF(c0 + V(math.cos(a) * 6, 1.3, math.sin(a) * 6)), C3(150, 150, 160), Enum.Material.Metal)
	if i % 2 == 0 then parte(TR, "Rueda", V(0.5, 1, 1), CF(c0 + V(math.cos(a) * 6, 0.5, math.sin(a) * 6)) * CFrame.Angles(0, -a, 0), C3(25, 25, 28), Enum.Material.Rubber, Enum.PartType.Cylinder) end
end
local CE = Instance.new("Model") CE.Name = "Cerrado" CE.Parent = TR
for _, a in ipairs({45, -45}) do parte(CE, "Cinta", V(13, 0.5, 0.06), CF(c0 + V(0, 3.4, 0)) * CFrame.Angles(0, math.rad(a), 0) * CFrame.Angles(0, 0, math.rad(4)), C3(250, 215, 40), Enum.Material.SmoothPlastic) end
local cad = parte(CE, "Candado", V(0.9, 1, 0.5), CF(c0 + V(-6.1, 2.1, 0)), C3(200, 170, 60), Enum.Material.Metal)
parte(CE, "Cadena", V(0.2, 0.2, 3), CF(c0 + V(-6.1, 2.7, 0)), C3(150, 150, 155), Enum.Material.DiamondPlate)
local poste = parte(CE, "PosteCartel", V(0.4, 5, 0.4), CF(c0 + V(-7.6, 2.5, -3.5)), C3(105, 70, 42), Enum.Material.Wood)
local cartel = parte(CE, "Cartel", V(5, 2.4, 0.3), CF(c0 + V(-7.6, 4.6, -3.5)) * CFrame.Angles(0, math.rad(-90), 0), C3(235, 225, 200), Enum.Material.Wood)
local function letrero(p, txt, col, cara)
	local g = Instance.new("SurfaceGui") g.Face = cara or Enum.NormalId.Front g.CanvasSize = Vector2.new(400, 200) g.Parent = p
	local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = 1 t.Text = txt t.TextScaled = true t.Font = Enum.Font.FredokaOne t.TextColor3 = col t.Parent = g
	return t
end
letrero(cartel, "CLOSED", C3(200, 30, 30))
letrero(cartel, "CLOSED", C3(200, 30, 30), Enum.NormalId.Back)
-- pelota y bancas del parque
parte(S, "Pelota", V(1.6, 1.6, 1.6), CF(46, 0.8, 104), C3(230, 70, 60), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
for i, p in ipairs({V(44, 0, 132), V(42, 0, 104)}) do
	local bm = Instance.new("Model") bm.Name = "Banca" bm.Parent = S
	parte(bm, "Asiento", V(6, 0.4, 1.8), CF(p + V(0, 1.4, 0)), C3(120, 80, 48), Enum.Material.WoodPlanks)
	parte(bm, "Respaldo", V(6, 1.6, 0.3), CF(p + V(0, 2.4, i == 1 and 0.9 or -0.9)), C3(120, 80, 48), Enum.Material.WoodPlanks)
	for _, dx in ipairs({-2.6, 2.6}) do parte(bm, "Pata", V(0.4, 1.2, 1.6), CF(p + V(dx, 0.6, 0)), C3(60, 60, 65), Enum.Material.Metal) end
end
parte(S, "Piedra", V(1.6, 1.1, 1.6), CF(64, 0.45, 112), C3(120, 120, 125), Enum.Material.Slate, Enum.PartType.Ball)
-- 5) pancarta de la fiesta junto al escenario
local esc = workspace.Pueblo.Escenario
local ec = esc:GetBoundingBox()
local look = (V(0, ec.Y + 5, 0) - V(ec.X, ec.Y + 5, ec.Z)) * V(1, 0, 1)
local pc = CFrame.lookAt(V(ec.X, 15, ec.Z) - look.Unit * 4, V(ec.X, 15, ec.Z) - look.Unit * 4 + look)
local pan = parte(S, "Pancarta", V(16, 5, 0.2), pc, C3(250, 235, 180), Enum.Material.Fabric)
for _, dx in ipairs({-8.2, 8.2}) do parte(S, "MastilPancarta", V(0.4, 17.5, 0.4), pc * CF(dx, -6.2, 0), C3(105, 70, 42), Enum.Material.Wood) end
local tl = letrero(pan, "TOWN PARTY\nON THE OLD BRIDGE!", C3(210, 50, 60)) tl.Parent.CanvasSize = Vector2.new(640, 200)
S.Parent = workspace
return "OK set; pancarta en " .. tostring(pc.Position)
