-- Constructor del set de "Todos de fiesta... menos yo" (ejecutar en Edit sobre una copia de SerieMax_Base).
-- Cancha de fútbol al sur del pueblo (centro 0,0,132; largo en x de -26 a 26, ancho en z de 118 a 146),
-- reja al norte (z=116.5), 4 torres de luz, marcador al oeste, cartel del partido y pista de baile en la plaza.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local old = workspace:FindFirstChild("SetFH") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "SetFH"
local FC = V(0, 0, 132)
local function P(par, n, size, cf, color, mat, props)
	local p = Instance.new("Part") p.Name = n p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if props then for k, v in pairs(props) do p[k] = v end end
	p.Parent = par return p
end
local function M(n, par) local m = Instance.new("Model") m.Name = n m.Parent = par or S return m end
-- 1) quitar decorado en la zona de la cancha y su entorno
local quitados = 0
for _, c in ipairs(workspace.Pueblo.Decorado:GetChildren()) do
	local p = c:IsA("Model") and c:GetPivot().Position or (c:IsA("BasePart") and c.Position)
	if p and p.X > -40 and p.X < 40 and p.Z > 100 and p.Z < 158 then c:Destroy() quitados += 1 end
end
-- 1b) el camino del pueblo termina en el cartel (z=111) en vez de cruzar la cancha
for _, c in ipairs(workspace.Maqueta:GetChildren()) do
	if c:IsA("BasePart") and (c.Name == "Camino" or c.Name == "Bordillo") and c.Size.Z > 120 then
		local z0 = c.Position.Z - c.Size.Z / 2
		c.Size = V(c.Size.X, c.Size.Y, 111 - z0) c.CFrame = CF(c.Position.X, c.Position.Y, (z0 + 111) / 2)
	end
end
-- 1c) las barandas (Riel) del camino también terminan en z=111
for _, c in ipairs(workspace.Pueblo.Decorado:GetChildren()) do
	if c:IsA("BasePart") and c.Name == "Riel" and c.Size.Z > 100 then
		local z0 = c.Position.Z - c.Size.Z / 2
		if z0 + c.Size.Z > 111 then c.Size = V(c.Size.X, c.Size.Y, 111 - z0) c.CFrame = CF(c.Position.X, c.Position.Y, (z0 + 111) / 2) end
	end
end
-- 2) césped con franjas
local cancha = M("Cancha")
for i = 0, 7 do
	local x = -26 + 3.25 + i * 6.5
	P(cancha, "Franja", V(6.5, 0.2, 28), CF(x, 0.08, FC.Z), (i % 2 == 0) and C3(76, 150, 62) or C3(88, 168, 70), Enum.Material.Grass, {CanCollide = true})
end
P(cancha, "Borde", V(60, 0.16, 36), CF(0, 0.06, FC.Z), C3(70, 135, 58), Enum.Material.Grass)
-- 3) líneas blancas
local L = M("Lineas", cancha)
local BL = C3(245, 245, 245)
local function linea(a, b) local d = b - a P(L, "Linea", V(d.Magnitude + 0.3, 0.06, 0.3), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0), BL, Enum.Material.SmoothPlastic, {CanCollide = false}) end
local y = 0.2
linea(V(-26, y, 118), V(26, y, 118)) linea(V(-26, y, 146), V(26, y, 146))
linea(V(-26, y, 118), V(-26, y, 146)) linea(V(26, y, 118), V(26, y, 146))
linea(V(0, y, 118), V(0, y, 146))
for i = 0, 23 do local a1, a2 = i / 24 * math.pi * 2, (i + 1) / 24 * math.pi * 2 linea(FC + V(math.cos(a1) * 5, y, math.sin(a1) * 5), FC + V(math.cos(a2) * 5, y, math.sin(a2) * 5)) end
for _, sx in ipairs({-1, 1}) do
	local xg = 26 * sx
	linea(V(xg, y, 124), V(xg - 7 * sx, y, 124)) linea(V(xg - 7 * sx, y, 124), V(xg - 7 * sx, y, 140)) linea(V(xg - 7 * sx, y, 140), V(xg, y, 140))
	P(L, "Punto", V(0.6, 0.06, 0.6), CF(xg - 5 * sx, y, FC.Z), BL, nil, {CanCollide = false})
end
-- 4) arcos (Este = rival, Oeste = pueblo)
for _, info in ipairs({{"ArcoEste", 1}, {"ArcoOeste", -1}}) do
	local A = M(info[1], cancha)
	local sx, xg = info[2], 26 * info[2]
	local W, H, D = 8, 4.6, 2.6
	for _, zz in ipairs({FC.Z - W / 2, FC.Z + W / 2}) do P(A, "Poste", V(0.4, H, 0.4), CF(xg, H / 2, zz), BL, Enum.Material.Metal) end
	P(A, "Travesano", V(0.4, 0.4, W + 0.4), CF(xg, H, FC.Z), BL, Enum.Material.Metal)
	local red = C3(230, 230, 235)
	P(A, "RedFondo", V(0.1, H, W), CF(xg + D * sx, H / 2, FC.Z), red, Enum.Material.Fabric, {Transparency = 0.45, CanCollide = false})
	P(A, "RedTecho", V(D, 0.1, W), CF(xg + D / 2 * sx, H, FC.Z), red, Enum.Material.Fabric, {Transparency = 0.45, CanCollide = false})
	for _, zz in ipairs({FC.Z - W / 2, FC.Z + W / 2}) do P(A, "RedLado", V(D, H, 0.1), CF(xg + D / 2 * sx, H / 2, zz), red, Enum.Material.Fabric, {Transparency = 0.45, CanCollide = false}) end
	local cf = CFrame.lookAt(V(xg, 0, FC.Z), V(0, 0, FC.Z)) A.WorldPivot = cf
end
-- 5) reja al norte (lado del pueblo), con hueco de entrada en x = -2..2
local R = M("Reja")
for x = -30, 30, 4 do
	P(R, "Poste", V(0.35, 6, 0.35), CF(x, 3, 116.5), C3(90, 95, 105), Enum.Material.Metal)
	if x < 30 and not (x >= -2 and x < 2) then
		P(R, "Malla", V(4, 5.6, 0.08), CF(x + 2, 3, 116.5), C3(150, 155, 165), Enum.Material.DiamondPlate, {Transparency = 0.55, CanCollide = false})
		P(R, "Riel", V(4, 0.18, 0.18), CF(x + 2, 5.9, 116.5), C3(90, 95, 105), Enum.Material.Metal)
	end
end
-- 6) torres de luz en las 4 esquinas (SpotLight apagadas por defecto; el rodaje las prende)
for i, c in ipairs({V(-31, 0, 115), V(31, 0, 115), V(-31, 0, 149), V(31, 0, 149)}) do
	local T = M("Torre" .. i)
	P(T, "Mastil", V(0.8, 20, 0.8), CF(c.X, 10, c.Z), C3(110, 115, 125), Enum.Material.Metal)
	local foco = P(T, "Foco", V(4, 2.2, 0.8), CFrame.lookAt(V(c.X, 20.5, c.Z), FC + V(0, 0, 0)), C3(250, 248, 230), Enum.Material.Neon)
	local sl = Instance.new("SpotLight") sl.Name = "Luz" sl.Face = Enum.NormalId.Front sl.Angle = 75 sl.Range = 60 sl.Brightness = 3 sl.Color = C3(255, 245, 225) sl.Shadows = true sl.Enabled = false sl.Parent = foco
end
-- 7) marcador detrás del arco oeste, mirando a la cancha (+x)
do
	local MK = M("Marcador")
	local base = CFrame.lookAt(V(-36, 8, FC.Z), V(0, 8, FC.Z))
	for _, dz in ipairs({-5, 5}) do P(MK, "Pata", V(0.6, 8, 0.6), CF(-36, 4, FC.Z + dz), C3(60, 60, 70), Enum.Material.Metal) end
	local tab = P(MK, "Tablero", V(13, 6, 0.6), base, C3(25, 25, 35), Enum.Material.SmoothPlastic)
	local sg = Instance.new("SurfaceGui") sg.Name = "Gui" sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(650, 300) sg.LightInfluence = 0 sg.Parent = tab
	local function txt(n, pos, size, text, color, font)
		local t = Instance.new("TextLabel") t.Name = n t.Position = pos t.Size = size t.BackgroundTransparency = 1 t.Text = text t.TextColor3 = color t.Font = font or Enum.Font.FredokaOne t.TextScaled = true t.Parent = sg return t
	end
	txt("Pueblo", UDim2.fromScale(0.03, 0.05), UDim2.fromScale(0.42, 0.25), "PUEBLO", C3(90, 170, 255))
	txt("Ciudad", UDim2.fromScale(0.55, 0.05), UDim2.fromScale(0.42, 0.25), "CIUDAD", C3(255, 90, 90))
	txt("Goles", UDim2.fromScale(0.05, 0.32), UDim2.fromScale(0.9, 0.62), "0 - 0", C3(255, 220, 60), Enum.Font.GothamBlack)
	MK.WorldPivot = base
end
-- 8) cartel del partido en la entrada de la reja, mirando al pueblo (-z)
do
	local CA = M("Cartel")
	for _, x in ipairs({-9.5, 9.5}) do P(CA, "Palo", V(0.6, 12, 0.6), CF(x, 6, 111.5), C3(120, 85, 55), Enum.Material.Wood) end
	local base = CFrame.lookAt(V(0, 8.6, 111.5), V(0, 8.6, 100))
	local lona = P(CA, "Lona", V(18, 6, 0.3), base, C3(250, 245, 230), Enum.Material.Fabric)
	local sg = Instance.new("SurfaceGui") sg.Name = "Gui" sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(900, 300) sg.LightInfluence = 0.3 sg.Parent = lona
	local function txt(pos, size, text, color)
		local t = Instance.new("TextLabel") t.Position = pos t.Size = size t.BackgroundTransparency = 1 t.Text = text t.TextColor3 = color t.Font = Enum.Font.FredokaOne t.TextScaled = true
		local st = Instance.new("UIStroke") st.Thickness = 3 st.Color = C3(30, 30, 40) st.Parent = t t.Parent = sg
	end
	txt(UDim2.fromScale(0.03, 0.04), UDim2.fromScale(0.94, 0.5), "PUEBLO  vs  CIUDAD", C3(255, 200, 40))
	txt(UDim2.fromScale(0.05, 0.58), UDim2.fromScale(0.9, 0.36), "EL QUE PIERDA SE QUEDA SIN FIESTA", C3(230, 60, 60))
	CA.WorldPivot = base
end
-- 9) pista de baile en la plaza (6x6 baldosas de neón; el rodaje cambia sus colores)
do
	local PB = M("PistaBaile")
	for i = 0, 5 do for j = 0, 5 do
		P(PB, "Baldosa", V(2.9, 0.12, 2.9), CF(-7.5 + i * 3, 0.1, -7.5 + j * 3), C3(80, 80, 200), Enum.Material.Glass, {CanCollide = false, CastShadow = false, Reflectance = 0.15})
	end end
	local cols = {C3(255, 60, 160), C3(60, 200, 255), C3(255, 220, 60), C3(120, 255, 120), C3(200, 90, 255), C3(255, 120, 40)}
	for i = 1, 6 do
		local a = i / 6 * math.pi * 2
		local q = P(PB, "LuzFiesta", V(0.6, 0.6, 0.6), CF(math.cos(a) * 9, 9, math.sin(a) * 9), cols[i], Enum.Material.Neon, {CanCollide = false, Shape = Enum.PartType.Ball})
		local pl = Instance.new("PointLight") pl.Range = 18 pl.Brightness = 2.5 pl.Color = cols[i] pl.Enabled = false pl.Parent = q
	end
end
-- 10) balón (el rodaje lo mueve)
do
	local b = P(S, "Balon", V(1.4, 1.4, 1.4), CF(0, 0.9, FC.Z), C3(250, 250, 250), Enum.Material.SmoothPlastic, {Shape = Enum.PartType.Ball, CanCollide = false})
	for i, d in ipairs({V(0, 0, -1), V(0, 0, 1), V(1, 0, 0), V(-1, 0, 0), V(0, 1, 0), V(0, -1, 0)}) do
		local m = Instance.new("Part") m.Name = "Mancha" m.Shape = Enum.PartType.Ball m.Size = V(0.55, 0.55, 0.55) m.Color = C3(25, 25, 30) m.Material = Enum.Material.SmoothPlastic
		m.CFrame = b.CFrame + d * 0.5 m.Anchored = false m.CanCollide = false m.Massless = true m.Parent = b
		local w = Instance.new("WeldConstraint") w.Part0 = b w.Part1 = m w.Parent = m
	end
end
-- 11) lluvia (emisor apagado; el rodaje lo prende)
do
	local nube = P(S, "Lluvia", V(70, 1, 50), CF(0, 34, FC.Z), C3(200, 200, 210), nil, {Transparency = 1, CanCollide = false, CastShadow = false})
	local pe = Instance.new("ParticleEmitter") pe.Name = "Gotas" pe.Enabled = false pe.Rate = 1500 pe.Lifetime = NumberRange.new(0.5, 0.7)
	pe.Speed = NumberRange.new(70, 85) pe.EmissionDirection = Enum.NormalId.Bottom pe.Size = NumberSequence.new(0.12) pe.Squash = NumberSequence.new(-2.5)
	pe.Orientation = Enum.ParticleOrientation.VelocityParallel pe.Transparency = NumberSequence.new(0.35) pe.Color = ColorSequence.new(C3(190, 205, 230)) pe.LightEmission = 0.2
	pe.Shape = Enum.ParticleEmitterShape.Box pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume pe.Parent = nube
end
-- 12) árboles alrededor (relleno, en grupos y fuera de la cancha)
do
	local AR = M("Arboles")
	local r = Random.new(7)
	local spots = {V(-38, 0, 104), V(-44, 0, 120), V(-46, 0, 142), V(-36, 0, 154), V(38, 0, 104), V(44, 0, 122), V(42, 0, 146), V(34, 0, 156), V(-20, 0, 158), V(16, 0, 160)}
	for _, s in ipairs(spots) do
		for k = 1, 2 do
			local p = s + V(r:NextNumber(-3, 3), 0, r:NextNumber(-3, 3))
			local h = r:NextNumber(7, 11)
			P(AR, "Tronco", V(1.2, h, 1.2), CF(p.X, h / 2, p.Z), C3(105, 75, 50), Enum.Material.Wood)
			local cop = P(AR, "Copa", V(1, 1, 1) * r:NextNumber(7, 10), CF(p.X, h + 1.5, p.Z), C3(60 + r:NextInteger(0, 30), 130 + r:NextInteger(0, 30), 55), Enum.Material.LeafyGrass, {Shape = Enum.PartType.Ball})
		end
	end
end
S.Parent = workspace
return "SetFH ok, decorado quitado: " .. quitados
