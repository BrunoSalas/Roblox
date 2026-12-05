-- Constructor del set "When you steal the BIGGEST egg" (Edit, sobre la copia de SerieMax_Base).
-- Isla nueva al sur del pueblo (z 560-880): nido con huevo gigante y guardián, camino, base de Max y bases vecinas.
-- Suelo de actores en y = 0.05 (pasto de Terrain en y = 0, camino y pisos con la cara de arriba en y = 0.05).
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local old = workspace:FindFirstChild("SetHG") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "SetHG" S.Parent = workspace
local function F(n, par) local f = Instance.new("Folder") f.Name = n f.Parent = par or S return f end
local function M(n, par) local m = Instance.new("Model") m.Name = n m.Parent = par or S return m end
local function P(par, n, size, cf, color, mat, props)
	local p = Instance.new("Part") p.Name = n p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if props then for k, v in pairs(props) do p[k] = v end end
	p.Parent = par return p
end
local function bola(par, n, size, cf, color, mat, props)
	local p = P(par, n, size, cf, color, mat, props)
	local m = Instance.new("SpecialMesh") m.MeshType = Enum.MeshType.Sphere m.Parent = p
	return p
end
local function cil(par, n, largo, diam, cf, color, mat, props) -- cilindro con el eje en X local
	local p = P(par, n, V(largo, diam, diam), cf, color, mat, props) p.Shape = Enum.PartType.Cylinder return p
end
local SUELO = F("Suelo") -- capas planas (no cuentan como choque)
local ENT = F("Entorno") -- todo lo sólido (cuenta para la revisión de choques)
-- ================= 1) isla de Terrain =================
local T = workspace.Terrain
T:FillBlock(CF(0, -9, 720), V(400, 14, 340), Enum.Material.Sand)
T:FillBlock(CF(0, -7, 720), V(360, 14, 300), Enum.Material.Ground)
T:FillBlock(CF(0, -3, 720), V(352, 6, 292), Enum.Material.Grass)
T:FillBlock(CF(0, 3, 720), V(352, 6, 292), Enum.Material.Air)
-- lomas suaves en los bordes (horizonte de la isla)
for _, l in ipairs({{-150, 610, 40}, {150, 650, 46}, {-140, 840, 50}, {145, 830, 44}, {0, 885, 60}, {-80, 880, 40}, {85, 878, 42}}) do
	T:FillBall(V(l[1], -l[3] * 0.62, l[2]), l[3], Enum.Material.Grass)
end
-- ================= 2) camino del nido a la base =================
local CAM = C3(150, 112, 78)
P(SUELO, "Camino", V(9, 0.1, 150), CF(0, 0, 720), CAM, Enum.Material.Ground)
P(SUELO, "Camino", V(16, 0.1, 16), CF(0, -0.004, 806), CAM, Enum.Material.Ground)
for i = 0, 22 do -- piedritas sueltas a los costados del camino
	local z = 650 + i * 6.5 + (i * 37 % 5)
	local x = ((i % 2 == 0) and 1 or -1) * (6.2 + (i * 13 % 4) * 0.5)
	P(ENT, "Piedrita", V(0.9, 0.5, 0.8), CF(x, 0.25, z) * CFrame.Angles(0, i, 0), C3(130, 130, 135), Enum.Material.Slate)
end
-- ================= 3) el nido =================
local N = V(0, 0, 820)
local NIDO = M("Nido", ENT)
P(SUELO, "Paja", V(0.1, 15, 15), CF(N + V(0, 0, 0)) * CFrame.Angles(0, 0, rad(90)), C3(214, 178, 98), Enum.Material.Grass, {Shape = Enum.PartType.Cylinder})
for i = 0, 12 do -- anillo de troncos, abierto hacia el camino (-z)
	local a = rad(-145 + i * (290 / 12))
	local p = N + V(math.sin(a) * 8.2, 0.6, math.cos(a) * 8.2)
	cil(NIDO, "Tronco", 4.2, 1.2, CFrame.lookAt(p, N + V(0, 0.6, 0)) * CFrame.Angles(0, rad(90), 0) * CFrame.Angles(rad(i * 23), 0, 0), C3(115, 78, 48), Enum.Material.Wood)
	if i % 2 == 0 then cil(NIDO, "Tronco", 3.2, 0.9, CFrame.lookAt(p + V(0, 1.0, 0), N + V(0, 1.6, 0)) * CFrame.Angles(0, rad(90 + 20), 0), C3(132, 92, 58), Enum.Material.Wood) end
end
for i = 0, 15 do -- ramitas sobre la paja
	local a = rad(i * 22.5 + 7)
	local r = 5.8 + (i % 3) * 0.6
	P(NIDO, "Ramita", V(2.2, 0.18, 0.18), CF(N + V(math.sin(a) * r, 0.12, math.cos(a) * r)) * CFrame.Angles(0, a + 0.6, 0), C3(160, 120, 70), Enum.Material.Wood)
end
-- rocas alrededor del nido
for i = 0, 9 do
	local a = rad(i * 36 + 15)
	if math.abs(math.deg(a) - 180) > 30 then
		local r = 15 + (i % 3) * 2
		local s = 2.4 + (i % 4) * 0.7
		P(ENT, "Roca", V(s, s * 0.7, s * 0.9), CF(N + V(math.sin(a) * r, s * 0.3, math.cos(a) * r)) * CFrame.Angles(0.2, a, 0.1), C3(118, 118, 124), Enum.Material.Rock)
	end
end
-- frontera de la zona del nido (postes con banderines) en z = 803; hueco |x| < 8 para el camino
local ZONA = M("ZonaNido", ENT)
for x = -34, 34, 4.25 do
	if math.abs(x) >= 8 then
		P(ZONA, "Poste", V(0.45, 3.4, 0.45), CF(x, 1.7, 803), C3(120, 85, 55), Enum.Material.Wood)
		P(ZONA, "Banderin", V(0.12, 0.9, 1.1), CF(x, 3.0, 803 + 0.6), (math.floor(x) % 2 == 0) and C3(230, 60, 60) or C3(250, 245, 235), Enum.Material.Fabric)
	end
end
for _, sx in ipairs({-1, 1}) do
	P(ZONA, "Cuerda", V(25.5, 0.1, 0.1), CF(sx * 21.25, 3.3, 803), C3(235, 225, 200), Enum.Material.Fabric)
end
-- ================= 4) huevo gigante (props: el cliente lo mueve) =================
local PROPS = F("Props")
local HUEVO = M("HuevoG", PROPS)
local cuerpo = bola(HUEVO, "Cascaron", V(9, 12.5, 9), CF(N + V(0, 0.1 + 6.25, 0)), C3(250, 240, 220), Enum.Material.SmoothPlastic)
HUEVO.PrimaryPart = cuerpo
for i = 0, 13 do -- manchas moradas y doradas sobre la superficie del elipsoide
	local a, b = rad(i * 137.5), (i % 7) / 7 * 2 - 0.85
	local dir = V(math.cos(a) * math.sqrt(1 - b * b), b, math.sin(a) * math.sqrt(1 - b * b))
	local pos = N + V(0, 6.35, 0) + V(dir.X * 4.45, dir.Y * 6.2, dir.Z * 4.45)
	local s = 1.3 + (i % 3) * 0.5
	bola(HUEVO, "Mancha", V(s, s, 0.35), CFrame.lookAt(pos, pos + V(dir.X / 4.5, dir.Y / 6.25, dir.Z / 4.5)), (i % 3 == 0) and C3(240, 190, 40) or C3(150, 80, 220), Enum.Material.SmoothPlastic)
end
local luzH = Instance.new("PointLight") luzH.Name = "Brillo" luzH.Color = C3(255, 215, 120) luzH.Brightness = 1 luzH.Range = 16 luzH.Parent = cuerpo
local brillo = Instance.new("ParticleEmitter") brillo.Name = "Destellos" brillo.Texture = "rbxasset://textures/particles/sparkles_main.dds" brillo.Rate = 6 brillo.Lifetime = NumberRange.new(0.8, 1.4) brillo.Speed = NumberRange.new(0.5, 1.5) brillo.Size = NumberSequence.new(0.6) brillo.Color = ColorSequence.new(C3(255, 220, 120)) brillo.Parent = cuerpo
local estallido = Instance.new("ParticleEmitter") estallido.Name = "Estallido" estallido.Texture = "rbxasset://textures/particles/sparkles_main.dds" estallido.Rate = 0 estallido.Lifetime = NumberRange.new(0.6, 1.1) estallido.Speed = NumberRange.new(14, 22) estallido.SpreadAngle = Vector2.new(180, 180) estallido.Size = NumberSequence.new(1.2, 0) estallido.Color = ColorSequence.new(C3(255, 230, 150)) estallido.Parent = cuerpo
-- trozos de cáscara para la eclosión
local CASC = F("Cascaras", PROPS)
for i = 1, 8 do
	local p = P(CASC, "Trozo", V(2.6, 3.0, 0.45), CF(0, -400, 0), C3(250, 240, 220), Enum.Material.SmoothPlastic, {CanCollide = false})
	if i % 3 == 0 then p.Color = C3(240, 228, 205) end
end
-- ================= 5) el guardián (ave gigante; frente = -z local) =================
local G = M("Guardian", PROPS)
local GP = CF(16, 0, 826) * CFrame.Angles(0, rad(-120), 0)
local function g(n, size, off, color, mat, esfera)
	local p = (esfera and bola or P)(G, n, size, GP * off, color, mat or Enum.Material.SmoothPlastic)
	p.CanCollide = false
	return p
end
local NAR, NAR2, AMA, ROJ = C3(214, 112, 46), C3(240, 150, 70), C3(250, 200, 60), C3(220, 45, 45)
local piv = P(G, "Pivote", V(1, 1, 1), GP, NAR, nil, {Transparency = 1, CanCollide = false}) G.PrimaryPart = piv
g("Cuerpo", V(11, 9, 12), CF(0, 7.5, 0.5), NAR, nil, true)
g("Pecho", V(8.5, 7, 4), CF(0, 7.0, -4.2), NAR2, nil, true)
g("AlaD", V(2, 6, 9), CF(5.4, 7.8, 1), C3(190, 95, 40), nil, true)
g("AlaI", V(2, 6, 9), CF(-5.4, 7.8, 1), C3(190, 95, 40), nil, true)
g("Cola", V(3, 6, 3), CF(0, 10.5, 6.4) * CFrame.Angles(rad(-30), 0, 0), C3(170, 80, 35), nil, true)
g("Cabeza", V(5.2, 5.2, 5.2), CF(0, 13.2, -5.6), NAR, nil, true)
g("Cresta", V(0.9, 2.6, 3.4), CF(0, 16.3, -5.6), ROJ, nil, true)
g("Pico", V(1.9, 1.0, 2.6), CF(0, 12.9, -9.0), AMA, Enum.Material.SmoothPlastic, false)
g("PicoInf", V(1.6, 0.6, 2.1), CF(0, 12.2, -8.7), C3(225, 170, 40), Enum.Material.SmoothPlastic, false)
g("Barba", V(1.2, 1.8, 0.8), CF(0, 11.2, -8.0), ROJ, nil, true)
for _, sx in ipairs({-1, 1}) do
	local s = sx > 0 and "D" or "I"
	g("Ojo" .. s, V(1.3, 1.5, 0.6), CF(sx * 1.5, 14.0, -7.85), C3(255, 255, 255), nil, true)
	g("Pupila" .. s, V(0.65, 0.8, 0.3), CF(sx * 1.5, 14.0, -8.12), C3(20, 20, 25), nil, true)
	g("Parpado" .. s, V(1.45, 0.35, 0.7), CF(sx * 1.5, 14.0, -7.95), C3(180, 90, 38), nil, false)
	g("Ceja" .. s, V(1.6, 0.3, 0.4), CF(sx * 1.5, 15.0, -7.95) * CFrame.Angles(0, 0, sx * rad(-18)), C3(60, 30, 20), nil, false)
	g("Pata" .. s, V(0.8, 3.6, 0.8), CF(sx * 2.4, 1.8, 0), AMA, nil, false)
	g("Dedo" .. s, V(1.0, 0.4, 2.4), CF(sx * 2.4, 0.2, -0.8), AMA, nil, false)
end
-- ================= 6) base de Max (corral de 30 x 30, puerta al norte en z = 645) =================
local B = V(0, 0, 630)
local BASE = M("BaseMax", ENT)
P(SUELO, "PisoBase", V(29.6, 0.1, 29.6), CF(B), C3(90, 150, 220), Enum.Material.SmoothPlastic)
P(SUELO, "Anillo", V(0.1, 11, 11), CF(B + V(0, 0.01, -2)) * CFrame.Angles(0, 0, rad(90)), C3(255, 220, 90), Enum.Material.Neon, {Shape = Enum.PartType.Cylinder})
P(SUELO, "Plataforma", V(0.1, 10.2, 10.2), CF(B + V(0, 0.02, -2)) * CFrame.Angles(0, 0, rad(90)), C3(70, 120, 190), Enum.Material.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
local function cerca(par, a, b, col)
	local d = b - a
	local n = math.max(1, math.floor(d.Magnitude / 3.5))
	for i = 0, n do P(par, "Poste", V(0.5, 3.0, 0.5), CF(a + d * (i / n) + V(0, 1.5, 0)), col, Enum.Material.Wood) end
	for _, y in ipairs({1.1, 2.3}) do P(par, "Riel", V(0.25, 0.3, d.Magnitude), CFrame.lookAt(a + d / 2 + V(0, y, 0), b + V(0, y, 0)), col, Enum.Material.Wood) end
end
local MAD = C3(235, 235, 240)
cerca(BASE, B + V(-15, 0, -15), B + V(15, 0, -15), MAD)
cerca(BASE, B + V(-15, 0, -15), B + V(-15, 0, 15), MAD)
cerca(BASE, B + V(15, 0, -15), B + V(15, 0, 15), MAD)
cerca(BASE, B + V(-15, 0, 15), B + V(-5.5, 0, 15), MAD)
cerca(BASE, B + V(5.5, 0, 15), B + V(15, 0, 15), MAD)
-- arco de la puerta con el cartel MAX
for _, sx in ipairs({-1, 1}) do P(BASE, "ArcoPilar", V(0.9, 7.5, 0.9), CF(B + V(sx * 5.9, 3.75, 15)), C3(255, 200, 60), Enum.Material.SmoothPlastic) end
local cartel = P(BASE, "Cartel", V(13, 2.4, 0.4), CF(B + V(0, 7.9, 15)), C3(40, 90, 170), Enum.Material.SmoothPlastic)
for _, cara in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
	local sg = Instance.new("SurfaceGui") sg.Face = cara sg.PixelsPerStud = 40 sg.LightInfluence = 0.6 sg.Parent = cartel
	local tl = Instance.new("TextLabel") tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = 1 tl.Text = "MAX'S BASE" tl.TextScaled = true tl.Font = Enum.Font.FredokaOne tl.TextColor3 = C3(255, 255, 255) tl.TextStrokeTransparency = 0.3 tl.Parent = sg
end
-- incubadoras con huevos chicos en las esquinas de la entrada
for _, sx in ipairs({-1, 1}) do
	local c = B + V(sx * 11, 0, 7)
	P(BASE, "Incubadora", V(3.2, 0.6, 3.2), CF(c + V(0, 0.3, 0)), C3(200, 205, 215), Enum.Material.Metal)
	bola(BASE, "HuevoChico", V(1.6, 2.1, 1.6), CF(c + V(0, 1.65, 0)), sx > 0 and C3(140, 220, 150) or C3(150, 200, 250))
end
-- foco del momento épico (solo se enciende en la eclosión)
local foco = P(S, "FocoEpico", V(1, 1, 1), CF(B + V(0, 34, -2)), C3(0, 0, 0), nil, {Transparency = 1, CanCollide = false, CanQuery = false})
local sl = Instance.new("SpotLight") sl.Face = Enum.NormalId.Bottom sl.Angle = 34 sl.Range = 60 sl.Brightness = 9 sl.Color = C3(255, 215, 130) sl.Enabled = false sl.Parent = foco
-- ================= 7) bases vecinas (el servidor) =================
local OTRAS = {{V(-46, 0, 628), C3(230, 110, 110), C3(255, 160, 200)}, {V(46, 0, 628), C3(120, 200, 120), C3(250, 230, 120)}}
for k, o in ipairs(OTRAS) do
	local b, col, hc = o[1], o[2], o[3]
	local m = M("BaseVecina" .. k, ENT)
	P(SUELO, "PisoVecino", V(23.6, 0.1, 23.6), CF(b), col, Enum.Material.SmoothPlastic)
	cerca(m, b + V(-12, 0, -12), b + V(12, 0, -12), MAD) cerca(m, b + V(-12, 0, -12), b + V(-12, 0, 12), MAD)
	cerca(m, b + V(12, 0, -12), b + V(12, 0, 12), MAD) cerca(m, b + V(-12, 0, 12), b + V(-4, 0, 12), MAD) cerca(m, b + V(4, 0, 12), b + V(12, 0, 12), MAD)
	for i = 0, 3 do bola(m, "HuevoVecino", V(1.8, 2.4, 1.8), CF(b + V(-6 + i * 4, 1.25, -4 + (i % 2) * 3)), hc) end
end
-- ================= 8) la mascota diminuta =================
local MASC = M("Mascota", PROPS)
local MP = CF(0, -400, 0)
local mp = P(MASC, "Pivote", V(0.2, 0.2, 0.2), MP, C3(0, 0, 0), nil, {Transparency = 1, CanCollide = false}) MASC.PrimaryPart = mp
bola(MASC, "Cuerpo", V(0.95, 0.85, 1.0), MP * CF(0, 0.47, 0), C3(255, 225, 70), nil).CanCollide = false
bola(MASC, "Cabeza", V(0.7, 0.7, 0.7), MP * CF(0, 1.05, -0.22), C3(255, 230, 90), nil).CanCollide = false
P(MASC, "Pico", V(0.22, 0.14, 0.26), MP * CF(0, 1.0, -0.62), C3(255, 140, 40), nil, {CanCollide = false})
for _, sx in ipairs({-1, 1}) do
	bola(MASC, "Ojo", V(0.14, 0.18, 0.08), MP * CF(sx * 0.16, 1.14, -0.55), C3(20, 20, 25), nil).CanCollide = false
	bola(MASC, "Ala", V(0.18, 0.45, 0.6), MP * CF(sx * 0.5, 0.5, 0.05), C3(250, 205, 50), nil).CanCollide = false
	P(MASC, "Pata", V(0.08, 0.14, 0.08), MP * CF(sx * 0.18, 0.07, 0), C3(255, 140, 40), nil, {CanCollide = false})
end
-- trozo de cáscara que la mascota lleva en la cabeza
P(MASC, "Gorrito", V(0.6, 0.22, 0.6), MP * CF(0, 1.45, -0.2) * CFrame.Angles(0, 0, rad(10)), C3(250, 240, 220), nil, {CanCollide = false})
-- ================= 9) huevo chico del jugador random =================
bola(PROPS, "HuevoRunner", V(1.2, 1.55, 1.2), CF(0, -400, 0), C3(250, 250, 250), nil, {CanCollide = false})
-- ================= 10) árboles, flores y rocas de relleno (clonados del pueblo) =================
local DEC = workspace.Pueblo:FindFirstChild("Decorado")
local arboles, flores = {}, {}
for _, c in ipairs(DEC:GetChildren()) do
	if c.Name == "Arbol" and c:IsA("Model") then table.insert(arboles, c) end
	if c.Name == "Flor" then table.insert(flores, c) end
end
local VEG = M("Vegetacion", ENT)
local function libre(x, z)
	if math.abs(x) < 14 and z > 600 and z < 860 then return false end -- pasillo del camino
	if (V(x, 0, z) - N).Magnitude < 24 then return false end -- nido y guardián
	if math.abs(x) < 22 and math.abs(z - 630) < 22 then return false end -- base de Max
	for _, o in ipairs(OTRAS) do if math.abs(x - o[1].X) < 17 and math.abs(z - o[1].Z) < 17 then return false end end
	if math.abs(z - 803) < 4 and math.abs(x) < 38 then return false end -- frontera
	if z > 785 and z < 812 and x > 0 and x < 26 then return false end -- ruta del guardián
	return true
end
local rng = Random.new(7)
local puestos, intentos = 0, 0
local GRUPOS = {V(-40, 0, 790), V(42, 0, 800), V(-30, 0, 850), V(36, 0, 856), V(-55, 0, 720), V(58, 0, 715), V(-28, 0, 690), V(30, 0, 700), V(-80, 0, 650), V(82, 0, 660), V(0, 0, 870), V(-70, 0, 600), V(75, 0, 595), V(-22, 0, 760), V(24, 0, 755)}
while puestos < 70 and intentos < 800 do
	intentos += 1
	local c = GRUPOS[rng:NextInteger(1, #GRUPOS)]
	local x, z = c.X + rng:NextNumber(-14, 14), c.Z + rng:NextNumber(-14, 14)
	if libre(x, z) and #arboles > 0 then
		local a = arboles[rng:NextInteger(1, #arboles)]:Clone()
		for _, d in ipairs(a:GetDescendants()) do if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end end
		local s = rng:NextNumber(0.85, 1.35)
		pcall(function() a:ScaleTo(a:GetScale() * s) end)
		local cf, size = a:GetBoundingBox()
		local pv = a:GetPivot()
		local dy = pv.Position.Y - (cf.Position.Y - size.Y / 2)
		a:PivotTo(CF(x, dy - 0.15, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
		a.Parent = VEG
		puestos += 1
	end
end
local FL = F("Flores", SUELO)
for i = 1, 90 do
	local x, z = rng:NextNumber(-70, 70), rng:NextNumber(590, 860)
	if libre(x, z) and #flores > 0 then local f = flores[rng:NextInteger(1, #flores)]:Clone() f.Anchored = true f.CanCollide = false f.Position = V(x, f.Size.Y / 2 + 0.02, z) f.Parent = FL end
end
for i = 1, 26 do
	local x, z = rng:NextNumber(-90, 90), rng:NextNumber(580, 870)
	if libre(x, z) then local s = rng:NextNumber(1.5, 4) P(ENT, "Roca", V(s, s * 0.6, s * 0.8), CF(x, s * 0.22, z) * CFrame.Angles(0.15, rng:NextNumber(0, 6), 0.1), C3(120, 120, 126), Enum.Material.Rock) end
end
-- estado inicial de todo lo móvil
for _, d in ipairs(PROPS:GetDescendants()) do if d:IsA("BasePart") then d:SetAttribute("CF0", d.CFrame) end end
print("SET HG listo: arboles=" .. puestos .. " partes=" .. #S:GetDescendants())
