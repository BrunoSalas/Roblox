-- Constructor del set de "Max no tiene freno": lobby cerrado con botón VELOCIDAD x10 y una pista de obby en forma de gota
-- que sale por la puerta y vuelve a entrar. Todo en workspace.SetSinFreno con origen O = (1500, 400, -1500); suelo en y local 0.
-- Se ejecuta con require desde el paquete (necesita el ModuleScript hermano "Ruta").
local Ruta = require(script.Parent:WaitForChild("Ruta"))
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = Ruta.O
local function W(x, y, z) return O + V(x, y, z) end
local old = workspace:FindFirstChild("SetSinFreno") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "SetSinFreno"
local rng = Random.new(7)
local SM = Enum.SurfaceType.Smooth
local MAT = Enum.Material
local function F(n, par) local f = Instance.new("Folder") f.Name = n f.Parent = par or S return f end
local function P(par, n, size, cf, color, mat, props)
	local p = Instance.new("Part") p.Name = n p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or MAT.SmoothPlastic p.Anchored = true p.CanCollide = false p.TopSurface = SM p.BottomSurface = SM
	if props then for k, v in pairs(props) do p[k] = v end end
	p.Parent = par p:SetAttribute("CF0", p.CFrame) return p
end
local function texto(p, cara, tx, col, fondo, font, ppu)
	local sg = Instance.new("SurfaceGui") sg.Name = "Texto" sg.Face = cara sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud sg.PixelsPerStud = ppu or 60
	sg.LightInfluence = 0.6 sg.Parent = p
	local tl = Instance.new("TextLabel") tl.Name = "L" tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = fondo and 0 or 1
	if fondo then tl.BackgroundColor3 = fondo end
	tl.Text = tx tl.TextColor3 = col tl.Font = font or Enum.Font.FredokaOne tl.TextScaled = true tl.Parent = sg
	local st = Instance.new("UIStroke") st.Thickness = 3 st.Color = C3(20, 16, 40) st.Parent = tl
	return tl
end
local CYL = Enum.PartType.Cylinder
local VERT = CFrame.Angles(0, 0, rad(90))

-- ================= SUELOS =================
local SU = F("Suelos")
P(SU, "Pasto", V(900, 2, 900), CF(W(0, -1, 0)), C3(96, 152, 66), MAT.Grass)
-- lobby: piso de baldosas 16x16 (top y = 0.3)
for i = 0, 3 do for j = 0, 3 do
	P(SU, "Baldosa", V(4, 0.3, 4), CF(W(-6 + i * 4, 0.15, -6 + j * 4)), ((i + j) % 2 == 0) and C3(236, 240, 248) or C3(196, 206, 228), MAT.SmoothPlastic)
end end
-- recta de salida/entrada (x -4.5..4.5, z 8..22)
local COLS = {C3(255, 96, 96), C3(255, 172, 64), C3(250, 222, 76), C3(96, 212, 112), C3(76, 182, 255), C3(156, 116, 255), C3(255, 116, 200)}
for k = 0, 6 do P(SU, "Recta", V(9, 0.3, 2), CF(W(0, 0.15 + (k % 2) * 0.01, 9 + k * 2)), COLS[k % #COLS + 1]) end
P(SU, "Umbral", V(8, 0.3, 0.6), CF(W(0, 0.15, 8.0)), C3(60, 64, 78), MAT.DiamondPlate)
-- pista: baldosas a lo largo de la gota (solo donde z > 22)
local PI = F("Pista", SU)
local nb = 0
local s = 0
while s < Ruta.L do
	local p, d = Ruta.pos(s)
	if p.Z > 22.5 then
		nb = nb + 1
		local cf = CFrame.lookAt(W(p.X, 0, p.Z), W(p.X, 0, p.Z) + d)
		P(PI, "Tramo", V(9, 0.3, 3.3), cf * CF(0, 0.15 + (nb % 2) * 0.012, 0), COLS[(nb // 2) % #COLS + 1])
		-- bordes de neón a ambos lados
		for _, x in ipairs({-4.65, 4.65}) do P(PI, "Borde", V(0.3, 0.36, 3.3), cf * CF(x, 0.18, 0), C3(0, 214, 255), MAT.Neon) end
	end
	s = s + 3.0
end

-- ================= LOBBY: muros, spawn, botón =================
local LO = F("Lobby")
local MURO, MURO2, TRIM = C3(64, 70, 104), C3(80, 88, 128), C3(0, 214, 255)
local fondo = P(LO, "MuroFondo", V(18, 8, 1), CF(W(0, 4, -8.5)), MURO, MAT.SmoothPlastic)
P(LO, "MuroIzq", V(1, 8, 17), CF(W(-8.5, 4, 0)), MURO2)
P(LO, "MuroDer", V(1, 8, 17), CF(W(8.5, 4, 0)), MURO2)
P(LO, "MuroFrenteIzq", V(4.5, 8, 1), CF(W(-6.25, 4, 8.5)), MURO2)
P(LO, "MuroFrenteDer", V(4.5, 8, 1), CF(W(6.25, 4, 8.5)), MURO2)
P(LO, "Dintel", V(8, 1.4, 1), CF(W(0, 7.3, 8.5)), MURO)
for _, q in ipairs({{V(18.2, 0.35, 1.2), W(0, 8.1, -8.5)}, {V(1.2, 0.35, 17.2), W(-8.5, 8.1, 0)}, {V(1.2, 0.35, 17.2), W(8.5, 8.1, 0)}, {V(18.2, 0.35, 1.2), W(0, 8.1, 8.5)}}) do
	P(LO, "Remate", q[1], CF(q[2]), TRIM, MAT.Neon)
end
-- cartel LOBBY en la cara interior del muro del fondo (mira a +Z)
local cart = P(LO, "CartelLobby", V(9, 2.2, 0.2), CF(W(0, 6.8, -7.9)), C3(30, 24, 60))
texto(cart, Enum.NormalId.Back, "LOBBY", C3(255, 214, 40), C3(30, 24, 60), Enum.Font.FredokaOne, 50)
-- cartel de la puerta por fuera (mira a +Z)
local cp = P(LO, "CartelPista", V(7.6, 1.2, 0.2), CF(W(0, 7.3, 9.05)), C3(30, 24, 60))
texto(cp, Enum.NormalId.Back, "OBBY", C3(255, 255, 255), C3(30, 24, 60), Enum.Font.FredokaOne, 50)
-- grieta (aparece con el choque; la Escena la muestra/oculta con Transparency)
local GR = F("Grieta", LO)
for k, q in ipairs({{0, 0, 0, 2.6}, {35, 0.7, 0.6, 1.6}, {-40, -0.8, 0.5, 1.7}, {80, 0.3, -0.9, 1.3}, {-75, -0.4, -1.0, 1.4}, {150, 1.0, -0.4, 1.1}}) do
	P(GR, "Raja" .. k, V(q[4], 0.14, 0.06), CF(W(1.5 + q[2], 3.3 + q[3], -7.96)) * CFrame.Angles(0, 0, rad(q[1])), C3(24, 22, 34), MAT.SmoothPlastic, {Transparency = 1})
end
-- spawn
P(LO, "Spawn", V(4.2, 0.12, 4.2), CF(W(-1.5, 0.36, -4.2)), C3(150, 156, 170), MAT.DiamondPlate)
P(LO, "SpawnAro", V(0.14, 4.6, 4.6), CF(W(-1.5, 0.43, -4.2)) * VERT, C3(0, 255, 150), MAT.Neon, {Shape = CYL})
-- botón VELOCIDAD x10 (plato redondo amarillo con texto, sobre la línea de salida de Max)
local BT = F("Boton", LO)
P(BT, "Base", V(0.3, 4.4, 4.4), CF(W(-1.5, 0.45, 2.5)) * VERT, C3(40, 40, 52), MAT.Metal, {Shape = CYL})
local boton = P(BT, "Plato", V(0.12, 3.8, 3.8), CF(W(-1.5, 0.66, 2.5)) * VERT, C3(255, 200, 30), MAT.Neon, {Shape = CYL})
-- rótulo acostado: su cara Front mira hacia arriba y el texto se lee desde la puerta del lobby
local tapa = P(BT, "Rotulo", V(3.3, 1.9, 0.05), CF(W(-1.5, 0.74, 2.5)) * CFrame.Angles(0, rad(180), 0) * CFrame.Angles(rad(90), 0, 0), C3(255, 200, 30), MAT.SmoothPlastic, {Transparency = 1})
local tl = texto(tapa, Enum.NormalId.Front, "VELOCIDAD\nx10", C3(40, 20, 10), nil, Enum.Font.FredokaOne, 80)
tl.TextScaled = false tl.TextSize = 42 tl.LineHeight = 0.9
local bl = Instance.new("PointLight") bl.Name = "Luz" bl.Range = 9 bl.Brightness = 1.2 bl.Color = C3(255, 200, 60) bl.Parent = boton
-- letrero vertical junto al botón (mira a la izquierda del lobby, legible desde la puerta)
P(LO, "PosteLetrero", V(0.3, 4.6, 0.3), CF(W(-5.6, 2.6, 2.5)), C3(70, 70, 80), MAT.Metal)
local lt = P(LO, "Letrero", V(0.2, 1.8, 3.4), CF(W(-5.6, 5.0, 2.5)), C3(255, 200, 30))
texto(lt, Enum.NormalId.Right, "¡SIN FRENOS!", C3(255, 255, 255), C3(200, 40, 40), Enum.Font.FredokaOne, 50)
-- decorado del lobby: banca, maceta, dispensador de jugo
P(LO, "BancaAsiento", V(1.4, 0.35, 4.5), CF(W(-6.6, 1.3, -5.2)), C3(150, 104, 62), MAT.WoodPlanks)
for _, z in ipairs({-6.9, -3.5}) do P(LO, "BancaPata", V(1.2, 0.85, 0.3), CF(W(-6.6, 0.725, z)), C3(60, 60, 70), MAT.Metal) end
P(LO, "Maceta", V(1.8, 1.4, 1.8), CF(W(6.9, 1.0, 6.4)), C3(200, 120, 70), MAT.Brick)
P(LO, "Planta", V(2.4, 2.4, 2.4), CF(W(6.9, 2.9, 6.4)), C3(80, 170, 70), MAT.LeafyGrass, {Shape = Enum.PartType.Ball})
P(LO, "Dispensador", V(1.6, 3.2, 1.2), CF(W(7.3, 1.9, -6.2)), C3(230, 70, 70), MAT.SmoothPlastic)
P(LO, "DispVidrio", V(1.2, 1.2, 0.1), CF(W(7.3, 2.6, -5.56)), C3(255, 170, 60), MAT.Neon)

-- ================= OBSTÁCULOS de la pista =================
local OB = F("Obstaculos")
for i = 1, 2 do
	local p, d = Ruta.pos(Ruta.sAt(Ruta.SALTOS[i][1]))
	local cf = CFrame.lookAt(W(p.X, 0, p.Z), W(p.X, 0, p.Z) + d)
	P(OB, "KillBrick" .. i, V(8.4, 0.5, 1.3), cf * CF(0, 0.45, 0), C3(255, 30, 40), MAT.Neon)
end
-- barra giratoria (la Escena la hace girar; el poste queda fuera de la pista)
do
	local p, d = Ruta.pos(Ruta.sAt(Ruta.SALTOS[3][1]))
	local cf = CFrame.lookAt(W(p.X, 0, p.Z), W(p.X, 0, p.Z) + d)
	local lado = cf.RightVector
	local centro = (cf * CF(-6.2, 0, 0)).Position -- a 6.2 del centro de la pista, hacia afuera o adentro
	P(OB, "PostePiv", V(1.2, 2.6, 1.2), CF(centro + V(0, 1.3, 0)), C3(60, 60, 70), MAT.Metal)
	local barra = P(OB, "Barra", V(11, 0.55, 0.55), CF(centro + V(0, 1.35, 0)), C3(255, 40, 60), MAT.Neon)
	barra:SetAttribute("PIV", centro + V(0, 1.35, 0))
	barra:SetAttribute("DIRCRUCE", (cf.Position - centro).Unit)
end
-- banderas checkpoint (afuera de la pista, lado exterior de la gota)
local BA = F("Banderas")
local function bandera(nombre, base, col)
	local m = Instance.new("Model") m.Name = nombre m.Parent = BA
	P(m, "Mastil", V(0.3, 6.5, 0.3), CF(base + V(0, 3.25, 0)), C3(235, 235, 235), MAT.Metal)
	P(m, "Tela", V(0.12, 1.8, 2.6), CF(base + V(0, 5.5, 1.35)), col, MAT.Fabric)
	P(m, "Pie", V(1.2, 0.3, 1.2), CF(base + V(0, 0.15, 0)), C3(90, 90, 100), MAT.Metal)
	m:SetAttribute("BASE", base)
	return m
end
local CENTRO = W(0, 0, 55)
for i, t in ipairs(Ruta.CHECKS) do
	local p = Ruta.pos(Ruta.sAt(t))
	local wp = W(p.X, 0, p.Z)
	local fuera = V(wp.X - CENTRO.X, 0, wp.Z - CENTRO.Z).Unit
	bandera("Check" .. i, wp + fuera * 6.0, C3(150, 150, 160))
end
-- la que Max arranca (junto a la recta de regreso)
bandera("CheckFinal", W(5.0, 0.3, 19.5), C3(150, 150, 160))

-- ================= RELLENO: árboles, flores, montañas =================
local RE = F("Relleno")
local HOJA = {C3(70, 130, 60), C3(86, 150, 70), C3(60, 116, 56), C3(98, 160, 74)}
local function arbol(x, z, e)
	e = e or 1
	P(RE, "Tronco", V(1.2 * e, 5 * e, 1.2 * e), CF(W(x, 2.5 * e - 0.1, z)), C3(104, 72, 46), MAT.Wood)
	local c = HOJA[rng:NextInteger(1, #HOJA)]
	P(RE, "Copa", V(4.6 * e, 3.6 * e, 4.6 * e), CF(W(x, 6.4 * e, z)) * CFrame.Angles(0, rad(rng:NextNumber(0, 90)), 0), c, MAT.Grass)
	P(RE, "Copa2", V(3.0 * e, 2.4 * e, 3.0 * e), CF(W(x, 8.9 * e, z)) * CFrame.Angles(0, rad(rng:NextNumber(0, 90)), 0), c, MAT.Grass)
end
local function lejosDePista(x, z, m)
	if x > -10 and x < 10 and z > -10 and z < 24 then return false end
	for i = 1, #Ruta.pts, 3 do local q = Ruta.pts[i] if (q.X - x) ^ 2 + (q.Z - z) ^ 2 < m * m then return false end end
	return true
end
local na = 0
for x = -70, 70, 7 do for z = -40, 120, 7 do
	local xx, zz = x + rng:NextNumber(-2.5, 2.5), z + rng:NextNumber(-2.5, 2.5)
	local dentro = (xx > -18 and xx < 18 and zz > 40 and zz < 72)
	if lejosDePista(xx, zz, 9.5) and (dentro or rng:NextNumber() < 0.55) then arbol(xx, zz, rng:NextNumber(0.8, 1.3)) na = na + 1 end
end end
local FLOR = {C3(255, 90, 120), C3(255, 220, 60), C3(255, 255, 255), C3(160, 110, 255)}
for k = 1, 120 do
	local x, z = rng:NextNumber(-40, 40), rng:NextNumber(-15, 95)
	if lejosDePista(x, z, 6) then P(RE, "Flor", V(0.5, 0.5, 0.5), CF(W(x, 0.25, z)), FLOR[rng:NextInteger(1, #FLOR)], MAT.SmoothPlastic, {Shape = Enum.PartType.Ball}) end
end
-- montañas de bloques en el horizonte
local MO = F("Montanas")
local function montana(cx, cz, base, niveles)
	local h = 9
	for k = 0, niveles - 1 do
		local f = 1 - k / niveles
		local sz = base * (0.25 + 0.75 * f)
		local col = (k < 2) and C3(84, 140, 62) or ((k < niveles - 2) and ((k % 2 == 0) and C3(128, 124, 120) or C3(104, 100, 98)) or C3(245, 248, 252))
		local mat = (k < 2) and MAT.Grass or ((k < niveles - 2) and MAT.Slate or MAT.Snow)
		P(MO, "Bloque", V(sz, h, sz * rng:NextNumber(0.8, 1.1)), CF(W(cx, h * (k + 0.5) - 0.5, cz)) * CFrame.Angles(0, rad(rng:NextNumber(-8, 8)), 0), col, mat)
	end
end
for a = 0, 330, 30 do
	local r = rng:NextNumber(170, 230)
	montana(math.cos(rad(a)) * r, 40 + math.sin(rad(a)) * r, rng:NextNumber(60, 90), rng:NextInteger(6, 10))
end
-- ================= PROPS =================
local PR = F("Props")
P(PR, "Vaso", V(0.5, 0.75, 0.5), CF(W(0, -300, 0)), C3(255, 150, 40), MAT.Glass, {Transparency = 0.15})
P(PR, "Pajita", V(0.08, 0.7, 0.08), CF(W(0, -300, 0)), C3(255, 255, 255))
-- chispas del freno (en un bloque invisible que la Escena pone bajo los pies)
local ch = P(PR, "Chispas", V(1, 0.2, 1), CF(W(0, -300, 0)), C3(0, 0, 0), MAT.SmoothPlastic, {Transparency = 1})
local pe = Instance.new("ParticleEmitter") pe.Name = "PE" pe.Enabled = false
pe.Texture = "rbxasset://textures/particles/sparkles_main.dds" pe.Color = ColorSequence.new(C3(255, 230, 120), C3(255, 120, 30))
pe.LightEmission = 1 pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
pe.Lifetime = NumberRange.new(0.15, 0.4) pe.Rate = 160 pe.Speed = NumberRange.new(8, 16) pe.SpreadAngle = Vector2.new(35, 35)
pe.Acceleration = V(0, -40, 0) pe.Parent = ch
-- estela de velocidad (Trail entre dos attachments en un bloque invisible que sigue a Max)
local es = P(PR, "Estela", V(0.2, 0.2, 0.2), CF(W(0, -300, 0)), C3(0, 0, 0), MAT.SmoothPlastic, {Transparency = 1})
local a0 = Instance.new("Attachment") a0.Name = "A0" a0.Position = V(0, 1.6, 0) a0.Parent = es
local a1 = Instance.new("Attachment") a1.Name = "A1" a1.Position = V(0, -1.6, 0) a1.Parent = es
local tr = Instance.new("Trail") tr.Name = "Trail" tr.Attachment0 = a0 tr.Attachment1 = a1 tr.Lifetime = 0.35 tr.Enabled = false
tr.Color = ColorSequence.new(C3(120, 230, 255), C3(255, 255, 255)) tr.LightEmission = 0.8
tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1)}) tr.FaceCamera = true tr.Parent = es
S.Parent = workspace
print(string.format("SET SinFreno OK: tramos=%d arboles=%d L=%.1f vmax=%.1f", nb, na, Ruta.L, Ruta.VMAX))
return true
