-- Carga el paquete de scripts del short "Max no tiene freno" (generado por cargar.py)
local RS = game:GetService("ReplicatedStorage")
local P = RS:FindFirstChild("PaqueteSinFreno") if P then P:Destroy() end
P = Instance.new("Folder") P.Name = "PaqueteSinFreno" P.Parent = RS
local function mk(cls, n, src) local s = Instance.new(cls) s.Name = n s.Source = src if cls == "LocalScript" then s.Enabled = false end s.Parent = P return s end
mk("ModuleScript", "Ruta", [=====[-- Recorrido de Max en "Max no tiene freno" (ModuleScript). Lo usan el Constructor (para poner obst\u{e1}culos y banderas)
-- y la Escena (para mover a Max). Pista en forma de gota: sale del lobby por la puerta, da la vuelta y vuelve a entrar.
local V = Vector3.new
local R = {}
R.O = V(1500, 400, -1500)
function R.W(x, y, z) return R.O + V(x, y, z) end
local CTRL = {{-1.5, 2.5}, {-1.5, 12}, {-2.5, 22}, {-10, 34}, {-24, 46}, {-27, 64}, {-14, 79}, {6, 81}, {23, 68}, {25, 48}, {12, 33}, {3, 22}, {1.5, 12}, {1.5, 2}, {1.5, -6.9}}
R.CTRL = CTRL
-- Catmull-Rom muestreado
local P = {CTRL[1]}
for _, c in ipairs(CTRL) do table.insert(P, c) end
table.insert(P, CTRL[#CTRL])
local pts = {}
for i = 2, #P - 2 do
	local p0, p1, p2, p3 = V(P[i - 1][1], 0, P[i - 1][2]), V(P[i][1], 0, P[i][2]), V(P[i + 1][1], 0, P[i + 1][2]), V(P[i + 2][1], 0, P[i + 2][2])
	for k = 0, 19 do
		local u = k / 20
		table.insert(pts, 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u * u * u))
	end
end
table.insert(pts, V(CTRL[#CTRL][1], 0, CTRL[#CTRL][2]))
local cum = {0}
for i = 2, #pts do cum[i] = cum[i - 1] + (pts[i] - pts[i - 1]).Magnitude end
R.L = cum[#cum]
R.pts, R.cum = pts, cum
-- posici\u{f3}n (local, y=0) y direcci\u{f3}n a una distancia s del inicio
function R.pos(s)
	s = math.clamp(s, 0, R.L)
	local lo, hi = 1, #cum
	while hi - lo > 1 do local m = (lo + hi) // 2 if cum[m] <= s then lo = m else hi = m end end
	local f = (s - cum[lo]) / math.max(1e-6, cum[hi] - cum[lo])
	local d = pts[hi] - pts[lo]
	return pts[lo]:Lerp(pts[hi], f), (d.Magnitude > 1e-6 and d.Unit or V(0, 0, 1))
end
-- perfil de velocidad: arranca en 4.0, a tope desde 4.5, frena desde 14.2 y choca en 17.6
R.T_SALE, R.T_FRENO, R.T_CHOQUE = 4.0, 14.2, 17.6
local function prof(t)
	if t < 4.0 then return 0 end
	if t < 4.5 then local k = (t - 4) / 0.5 return k * k * (3 - 2 * k) end
	if t < 14.2 then return 1 end
	return 1 - 0.45 * (t - 14.2) / 3.4
end
local DT = 0.01
local tabla, S = {}, 0
local n = math.floor((R.T_CHOQUE - R.T_SALE) / DT + 0.5)
for i = 0, n do tabla[i] = S S = S + prof(R.T_SALE + i * DT) * DT end
local escala = R.L / tabla[n]
R.VMAX = escala
function R.sAt(t)
	if t <= R.T_SALE then return 0 end
	if t >= R.T_CHOQUE then return R.L end
	local x = (t - R.T_SALE) / DT
	local i = math.floor(x)
	local a, b = tabla[i], tabla[math.min(n, i + 1)]
	return (a + (b - a) * (x - i)) * escala
end
function R.vel(t) return prof(t) * escala end
-- saltos (centro, duraci\u{f3}n, altura)
R.SALTOS = {{7.0, 0.5, 2.6}, {8.4, 0.5, 2.6}, {12.2, 0.55, 3.4}}
function R.altura(t)
	for _, j in ipairs(R.SALTOS) do
		local k = (t - (j[1] - j[2] / 2)) / j[2]
		if k > 0 and k < 1 then return j[3] * 4 * k * (1 - k), k end
	end
	return 0, nil
end
R.CHECKS = {9.8, 10.5, 11.2}  -- banderas que pasa (se ponen verdes)
R.T_AGARRA = 15.4             -- arranca la \u{fa}ltima bandera
return R
]=====])
mk("ModuleScript", "Constructor", [=====[-- Constructor del set de "Max no tiene freno": lobby cerrado con bot\u{f3}n VELOCIDAD x10 y una pista de obby en forma de gota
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
		-- bordes de ne\u{f3}n a ambos lados
		for _, x in ipairs({-4.65, 4.65}) do P(PI, "Borde", V(0.3, 0.36, 3.3), cf * CF(x, 0.18, 0), C3(0, 214, 255), MAT.Neon) end
	end
	s = s + 3.0
end

-- ================= LOBBY: muros, spawn, bot\u{f3}n =================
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
-- bot\u{f3}n VELOCIDAD x10 (plato redondo amarillo con texto, sobre la l\u{ed}nea de salida de Max)
local BT = F("Boton", LO)
P(BT, "Base", V(0.3, 4.4, 4.4), CF(W(-1.5, 0.45, 2.5)) * VERT, C3(40, 40, 52), MAT.Metal, {Shape = CYL})
local boton = P(BT, "Plato", V(0.12, 3.8, 3.8), CF(W(-1.5, 0.66, 2.5)) * VERT, C3(255, 200, 30), MAT.Neon, {Shape = CYL})
-- r\u{f3}tulo acostado: su cara Front mira hacia arriba y el texto se lee desde la puerta del lobby
local tapa = P(BT, "Rotulo", V(3.3, 1.9, 0.05), CF(W(-1.5, 0.74, 2.5)) * CFrame.Angles(0, rad(180), 0) * CFrame.Angles(rad(90), 0, 0), C3(255, 200, 30), MAT.SmoothPlastic, {Transparency = 1})
local tl = texto(tapa, Enum.NormalId.Front, "VELOCIDAD\nx10", C3(40, 20, 10), nil, Enum.Font.FredokaOne, 80)
tl.TextScaled = false tl.TextSize = 42 tl.LineHeight = 0.9
local bl = Instance.new("PointLight") bl.Name = "Luz" bl.Range = 9 bl.Brightness = 1.2 bl.Color = C3(255, 200, 60) bl.Parent = boton
-- letrero vertical junto al bot\u{f3}n (mira a la izquierda del lobby, legible desde la puerta)
P(LO, "PosteLetrero", V(0.3, 4.6, 0.3), CF(W(-5.6, 2.6, 2.5)), C3(70, 70, 80), MAT.Metal)
local lt = P(LO, "Letrero", V(0.2, 1.8, 3.4), CF(W(-5.6, 5.0, 2.5)), C3(255, 200, 30))
texto(lt, Enum.NormalId.Right, "\u{a1}SIN FRENOS!", C3(255, 255, 255), C3(200, 40, 40), Enum.Font.FredokaOne, 50)
-- decorado del lobby: banca, maceta, dispensador de jugo
P(LO, "BancaAsiento", V(1.4, 0.35, 4.5), CF(W(-6.6, 1.3, -5.2)), C3(150, 104, 62), MAT.WoodPlanks)
for _, z in ipairs({-6.9, -3.5}) do P(LO, "BancaPata", V(1.2, 0.85, 0.3), CF(W(-6.6, 0.725, z)), C3(60, 60, 70), MAT.Metal) end
P(LO, "Maceta", V(1.8, 1.4, 1.8), CF(W(6.9, 1.0, 6.4)), C3(200, 120, 70), MAT.Brick)
P(LO, "Planta", V(2.4, 2.4, 2.4), CF(W(6.9, 2.9, 6.4)), C3(80, 170, 70), MAT.LeafyGrass, {Shape = Enum.PartType.Ball})
P(LO, "Dispensador", V(1.6, 3.2, 1.2), CF(W(7.3, 1.9, -6.2)), C3(230, 70, 70), MAT.SmoothPlastic)
P(LO, "DispVidrio", V(1.2, 1.2, 0.1), CF(W(7.3, 2.6, -5.56)), C3(255, 170, 60), MAT.Neon)

-- ================= OBST\u{c1}CULOS de la pista =================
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

-- ================= RELLENO: \u{e1}rboles, flores, monta\u{f1}as =================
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
-- monta\u{f1}as de bloques en el horizonte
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
]=====])
mk("ModuleScript", "Escena", [=====[-- Escena del short "Max no tiene freno" (ModuleScript ReplicatedStorage/ShortSinFreno/Escena)
-- Cuerpos movidos por cinem\u{e1}tica propia (piezas ancladas), mismo sistema que "When the police ask for Robux".
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminaci\u{f3}n.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local CARP = RS:WaitForChild("ShortSinFreno")
local Ruta = require(CARP:WaitForChild("Ruta"))
local O = Ruta.O
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 31.0
local SET = workspace:WaitForChild("SetSinFreno")
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function lin(s, a, b) return math.clamp((s - a) / (b - a), 0, 1) end
local function ven(s, a, b, c, d) return math.min(u(s, a, b), 1 - u(s, c, d)) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, 1) end return CFrame.lookAt(p, p + d.Unit) end
local function dlerp(a, b, k) local r = plano(a).Unit:Lerp(plano(b).Unit, k) if r.Magnitude < 1e-3 then return plano(b).Unit end return r.Unit end
local FUERA = CF(0, -300, 0)
E.FUERA = FUERA
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end

-- ================= suelo por raycast (con cach\u{e9}) =================
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {SET.Suelos}
local cache = {}
local function piso(x, z)
	local k = math.floor(x * 10 + 0.5) * 100000 + math.floor(z * 10 + 0.5)
	local y = cache[k]
	if not y then
		local r = workspace:Raycast(V(x, O.Y + 30, z), V(0, -60, 0), rp)
		y = r and r.Position.Y or O.Y
		cache[k] = y
	end
	return y
end
E.piso = piso
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end

-- ================= rig cinem\u{e1}tico =================
local function rig(m)
	local R = {m = m, partes = {}, rest = {}}
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then R.rest[p] = p.CFrame table.insert(R.partes, p) end end
	local root = m:FindFirstChild("HumanoidRootPart") R.root = root
	local edges = {}
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			table.insert(edges, {a = j.Attachment0.Parent, b = j.Attachment1.Parent, piv = j.Attachment0.CFrame, name = j.Name})
		elseif j:IsA("Motor6D") and j.Part0 and j.Part1 then
			table.insert(edges, {a = j.Part0, b = j.Part1, piv = j.C0, name = j.Name})
		elseif (j:IsA("JointInstance") or j:IsA("WeldConstraint")) and j.Part0 and j.Part1 then
			table.insert(edges, {a = j.Part0, b = j.Part1})
		elseif j:IsA("RigidConstraint") and j.Attachment0 and j.Attachment1 then
			table.insert(edges, {a = j.Attachment0.Parent, b = j.Attachment1.Parent})
		end
	end
	table.sort(edges, function(x, y) return (x.piv and 1 or 0) > (y.piv and 1 or 0) end)
	local adj = {}
	for _, e in ipairs(edges) do
		if e.a:IsA("BasePart") and e.b:IsA("BasePart") then
			adj[e.a] = adj[e.a] or {} table.insert(adj[e.a], {e = e, to = e.b, fwd = true})
			adj[e.b] = adj[e.b] or {} table.insert(adj[e.b], {e = e, to = e.a, fwd = false})
		end
	end
	R.orden = {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do
		local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do
			if not visto[x.to] then
				visto[x.to] = true
				local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
				if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name end
				table.insert(R.orden, o) table.insert(cola, x.to)
			end
		end
	end
	for _, p in ipairs(R.partes) do if not visto[p] then table.insert(R.orden, {p = root, c = p, rel = R.rest[root]:ToObjectSpace(R.rest[p])}) end end
	for _, p in ipairs(R.partes) do p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = true end
	local bajo = 1e9
	for _, p in ipairs(R.partes) do if p.Transparency < 1 and p ~= root then for _, q in ipairs(esquinas(R.rest[p], p.Size)) do bajo = math.min(bajo, q.Y) end end end
	R.alt = R.rest[root].Position.Y - bajo
	function R.fk(rootCF, ang)
		local cfs = {[root] = rootCF}
		for _, o in ipairs(R.orden) do
			local pc = cfs[o.p]
			local c
			local a = o.piv and ang and ang[o.name]
			if a then c = pc * o.piv * CFrame.Angles(rad(a.X), rad(a.Y), rad(a.Z)) * o.pivi * o.rel else c = pc * o.rel end
			cfs[o.c] = c
		end
		return cfs
	end
	R.lista, R.cfl = {}, {}
	function R.poner(cfs)
		local n = 0
		for _, p in ipairs(R.partes) do n = n + 1 R.lista[n] = p R.cfl[n] = cfs and cfs[p] or FUERA end
		workspace:BulkMoveTo(R.lista, R.cfl, Enum.BulkMoveMode.FireCFrameChanged)
	end
	R.por = {}
	for _, p in ipairs(R.partes) do R.por[p.Name] = R.por[p.Name] or {} table.insert(R.por[p.Name], p) end
	return R
end
local function minY(R, cfs, nombres)
	local mn = 1e9
	if nombres then
		for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	else
		for _, p in ipairs(R.partes) do if p ~= R.root and cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end
	end
	return mn
end
local PIES = {"Suela", "V_Pie"}

-- ================= poses =================
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end return r end
local function sobre(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = y end return r end
local function escalar(a, k) local r = {} for n, x in pairs(a) do r[n] = x * k end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
-- correr: piernas largas, rodillas muy dobladas (sin brazos: los pone la pose "naruto")
local function correr(fase, amp)
	local s, c = math.sin(fase), math.cos(fase)
	return {LeftHip = vv(48 * s * amp), RightHip = vv(-48 * s * amp),
		LeftKnee = vv(-(0.5 + 0.5 * c) * 75 * amp), RightKnee = vv(-(0.5 - 0.5 * c) * 75 * amp),
		LeftAnkle = vv(10 * s * amp), RightAnkle = vv(-10 * s * amp)}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end
local function flexion(k) return {LeftHip = vv(55 * k), RightHip = vv(55 * k), LeftKnee = vv(-90 * k), RightKnee = vv(-90 * k), LeftAnkle = vv(35 * k), RightAnkle = vv(35 * k), Waist = vv(-14 * k)} end
-- signos (se verifican en la vista previa): inclinarse adelante = Waist negativo (como flexion)
local ADELANTE = -1

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}
local NOMBRES = {"Max", "Leo"}

-- ================= marcas (local) =================
local MAX_INI = W(-1.5, 0, -0.4)                  -- Max mira el bot\u{f3}n
local BOTON = W(-1.5, 0, 2.5)
local BOTON_Y = O.Y + 0.73
local MURO_Z = -8.0
local CHOQUE = W(1.5, 0, -6.9)                   -- pies de Max pegado al muro
local MAX_FIN = W(2.0, 0, -5.8)                   -- de pie despu\u{e9}s de levantarse
local LEO0 = W(5.8, 0, -2.2)
local LEO1 = W(5.8, 0, -3.6)
local PUERTA = W(0, 0, 14)
local function dirA(a, b) return plano(b - a).Unit end
E.marcas = {MAX_INI = MAX_INI, BOTON = BOTON, CHOQUE = CHOQUE, MAX_FIN = MAX_FIN, LEO0 = LEO0, LEO1 = LEO1}

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Max", 0.30, "5969545949641067425775223200000019810796377797666657625765421"},
	{"Leo", 4.80, "4997114321000000499820431100000388763775706985311596532"},
	{"Max", 7.70, "9515996567724757863542"},
	{"Max", 10.00, "52199656772476784452"},
	{"Max", 12.60, "9560696595549841684478754421"},
	{"Max", 14.60, "6987948864100000079989458864100000499768850696543"},
	{"Max", 22.40, "3994079520954757776643"},
	{"Leo", 23.90, "89755650159889338658843067475459821121"},
	{"Max", 26.30, "87149766978835889550568597487526403531"},
	{"Max", 28.70, "5973198859369178868964875334"},
}
local function boca(nombre, t)
	for _, l in ipairs(LIP) do
		if l[1] == nombre and t >= l[2] then
			local i = math.floor((t - l[2]) * 20) + 1
			if i <= #l[3] then
				local a = tonumber(l[3]:sub(i, i)) or 0
				local b = tonumber(l[3]:sub(i + 1, i + 1)) or a
				local f = (t - l[2]) * 20 - (i - 1)
				return (a + (b - a) * f) / 9, true
			end
		end
	end
	return 0, false
end

-- ================= buscadores (brazo y cabeza) =================
local function alcanzar(R, rootCF, base, lado, obj, rango)
	local mano = R.m:FindFirstChild(lado .. "Hand")
	local sh, el = lado .. "Shoulder", lado .. "Elbow"
	rango = rango or {}
	local best, bp = 1e9, nil
	local function prueba(x, z, e)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a[sh] = (a[sh] or V()) + vv(x, 0, z) a[el] = vv(e)
		local c = R.fk(rootCF, a)
		local d = (c[mano].Position - obj).Magnitude
		if d < best then best = d bp = {x, z, e} end
	end
	for x = rango.x0 or -60, rango.x1 or 180, 15 do for z = -90, 90, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
	local b0 = bp
	for x = b0[1] - 12, b0[1] + 12, 3 do for z = b0[2] - 12, b0[2] + 12, 3 do for e = math.max(0, b0[3] - 12), math.min(160, b0[3] + 12), 3 do prueba(x, z, e) end end end
	local r = {} r[sh] = (base[sh] or V()) + vv(bp[1], 0, bp[2]) r[el] = vv(bp[3])
	return r, best
end
local function cabeza(R, rootCF, base, obj)
	local best, bx, by = 1e9, 0, 0
	local function prueba(x, y)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a.Neck = vv(x, y)
		local c = R.fk(rootCF, a)
		local h = c[R.m.Head]
		local d = 1 - h.LookVector:Dot((obj - h.Position).Unit)
		if d < best then best = d bx = x by = y end
	end
	for x = -40, 40, 8 do for y = -80, 80, 8 do prueba(x, y) end end
	local x0, y0 = bx, by
	for x = x0 - 6, x0 + 6, 2 do for y = y0 - 6, y0 + 6, 2 do prueba(x, y) end end
	return {Neck = vv(bx, by)}
end

-- ================= plantar =================
local function raizDe(R, p, d, fy) return mira(V(p.X, fy or piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
local function plantar(R, p, d, ang, nombres, fy)
	local f = fy or piso(p.X, p.Z)
	local root = mira(V(p.X, f, p.Z), d) * CF(0, R.alt, 0)
	local c = R.fk(root, ang)
	local mn = minY(R, c, nombres or PIES)
	root = root + V(0, f + 0.01 - mn, 0)
	return root, R.fk(root, ang)
end
local function recorrido(pts, k)
	local L, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d L = L + d end
	local x = k * L
	for i = 1, #pts - 1 do
		if x <= seg[i] or i == #pts - 1 then local f = math.clamp(x / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], f), (pts[i + 1] - pts[i]), x end
		x = x - seg[i]
	end
end
local function andar(pts, t0, t1, t, amp)
	local k = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local kk = k < 0.12 and (k * k / 0.24) or (k > 0.88 and (1 - (1 - k) ^ 2 / 0.24) or (0.06 + (k - 0.12) * (0.88 / 0.76)))
	kk = math.clamp(kk, 0, 1)
	local p, d, dist = recorrido(pts, kk)
	local fuerza = (amp or 1) * math.min(1, k / 0.1, (1 - k) / 0.1)
	if k <= 0 or k >= 1 then fuerza = 0 end
	return p, d, caminar(dist * 1.55, fuerza), fuerza
end
-- giro hacia atr\u{e1}s alrededor de los pies (ang en grados; positivo = de espaldas)
local function volcar(R, pies, d, ang, k, fy)
	local piv = mira(pies, d)
	local root0 = piv * CF(0, R.alt, 0)
	local root = piv * CFrame.Angles(rad(k), 0, 0) * piv:ToObjectSpace(root0)
	local c = R.fk(root, ang)
	local mn = minY(R, c)
	local f = fy or piso(pies.X, pies.Z)
	if mn < f + 0.01 then root = root + V(0, f + 0.01 - mn, 0) c = R.fk(root, ang) end
	return root, c
end

-- ================= preparaci\u{f3}n =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresSinFreno") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresSinFreno" F.Parent = destino
	E.carpeta = F
	local src = CARP:WaitForChild("Reparto")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		m.Parent = F
		A[n] = rig(m)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
	end
	local PR = SET.Props
	P.vaso, P.pajita, P.chispas, P.estela = PR.Vaso, PR.Pajita, PR.Chispas, PR.Estela
	P.grieta = {} for _, q in ipairs(SET.Lobby.Grieta:GetChildren()) do table.insert(P.grieta, q) end
	P.plato = SET.Lobby.Boton.Plato
	P.barra = SET.Obstaculos.Barra
	P.checks = {}
	for i = 1, #Ruta.CHECKS do P.checks[i] = SET.Banderas["Check" .. i] end
	P.final = SET.Banderas.CheckFinal
	P.finalPartes = {}
	for _, q in ipairs(P.final:GetChildren()) do if q:IsA("BasePart") then P.finalPartes[q.Name] = {q, q:GetAttribute("CF0")} end end
	E.focos.MaxPies = function() local r = E._rootM return r and (r * CF(0, -A.Max.alt + 0.6, 0)).Position end
	E.focos.Boton = function() return BOTON + V(0, 0.8, 0) end
	E.focos.Muro = function() return W(1.5, 3.3, MURO_Z) end
	E.focos.Bandera = function() return P.final.Mastil.Position end
	for i = 1, #Ruta.CHECKS do E.focos["Check" .. i] = function() return P.checks[i].Tela.Position end end
	E.calibrar()
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Le = A.Max, A.Leo
	do
		local r = raizDe(Mx, MAX_INI, V(0, 0, 1))
		local c = Mx.fk(r, {})
		local cab = c[Mx.m.Head]
		cal.MIRA_BOTON = cabeza(Mx, r, {}, BOTON + V(0, 0.7, 0))
		cal.MIRA_LEO_INI = cabeza(Mx, r, {}, LEO0 + V(0, 4.5, 0))
		cal.SENALA_BOTON = alcanzar(Mx, r, {}, "Right", BOTON + V(0.3, 2.2, -0.6))
		cal.MANOS_CADERA = suma(alcanzar(Mx, r, {}, "Left", (c[Mx.m.LowerTorso] * CF(-1.05, 0.2, 0)).Position, {x0 = -60, x1 = 60}),
			alcanzar(Mx, r, {}, "Right", (c[Mx.m.LowerTorso] * CF(1.05, 0.2, 0)).Position, {x0 = -60, x1 = 60}))
		-- correr "naruto": brazos rectos hacia atr\u{e1}s
		local lean = {Waist = vv(ADELANTE * 22)}
		local cl = Mx.fk(r, lean)
		local ut = cl[Mx.m.UpperTorso]
		cal.NARUTO = suma(lean, suma(alcanzar(Mx, r, lean, "Left", (ut * CF(-1.0, -1.2, 2.6)).Position, {x0 = -120, x1 = 60}),
			alcanzar(Mx, r, lean, "Right", (ut * CF(1.0, -1.2, 2.6)).Position, {x0 = -120, x1 = 60})))
		-- frenar: echado atr\u{e1}s, brazos arriba agit\u{e1}ndose
		local atras = {Waist = vv(-ADELANTE * 16)}
		local ca = Mx.fk(r, atras)
		local cab2 = ca[Mx.m.Head]
		cal.FRENO = suma(atras, suma(alcanzar(Mx, r, atras, "Left", (cab2 * CF(-1.6, 1.4, 0.2)).Position), alcanzar(Mx, r, atras, "Right", (cab2 * CF(1.6, 1.4, 0.2)).Position)))
		-- arrancar la bandera: mano derecha a la derecha, a la altura del pecho
		cal.AGARRA = alcanzar(Mx, r, atras, "Right", (ca[Mx.m.UpperTorso] * CF(3.2, 0.2, -0.3)).Position)
		cal.LLEVA = alcanzar(Mx, r, atras, "Right", (ca[Mx.m.UpperTorso] * CF(1.6, 1.6, 0.6)).Position)
		-- estrella contra el muro (mira -Z): manos arriba a los lados, en el plano del muro
		local rc = raizDe(Mx, CHOQUE, V(0, 0, -1))
		local cc = Mx.fk(rc, {})
		local cabc = cc[Mx.m.Head]
		cal.ESTRELLA = suma(alcanzar(Mx, rc, {}, "Left", (cabc * CF(-1.9, 0.0, 0.4)).Position), alcanzar(Mx, rc, {}, "Right", (cabc * CF(1.9, 0.0, 0.4)).Position))
		-- de pie al final (mira +Z): sombrero, pulgar, mirar a Leo, mirar a c\u{e1}mara
		local rf = raizDe(Mx, MAX_FIN, V(0, 0, 1))
		local cf_ = Mx.fk(rf, {})
		local cabf = cf_[Mx.m.Head]
		cal.FEDORA = alcanzar(Mx, rf, {}, "Right", (cabf * CF(0.7, 0.85, -0.55)).Position)
		cal.PULGAR = alcanzar(Mx, rf, {}, "Right", (cabf * CF(0.55, -0.5, -1.9)).Position)
		cal.SENALA_CAM = alcanzar(Mx, rf, {}, "Right", (cabf * CF(0.3, -0.3, -2.4)).Position)
		cal.FIN_MIRA_LEO = cabeza(Mx, rf, {}, LEO1 + V(0, 4.6, 0))
		cal.FIN_MIRA_ATRAS = cabeza(Mx, rf, {}, W(1.5, 5.6, -8))
	end
	do
		local r = raizDe(Le, LEO0, dirA(LEO0, MAX_INI))
		local c = Le.fk(r, {})
		local cab = c[Le.m.Head]
		cal.VASO = alcanzar(Le, r, {}, "Right", (c[Le.m.UpperTorso] * CF(0.55, -0.8, -0.9)).Position)
		cal.SORBO = alcanzar(Le, r, {}, "Right", (cab * CF(0.15, -0.55, -0.75)).Position)
		cal.LEO_MIRA_MAX = cabeza(Le, r, {}, MAX_INI + V(0, 4.4, 0))
		cal.LEO_MIRA_PUERTA = cabeza(Le, r, {}, PUERTA + V(0, 3.5, 0))
		cal.LEO_GRITA = alcanzar(Le, r, {}, "Left", (cab * CF(-0.4, -0.1, -0.7)).Position)
		cal.LEO_MIRA_MURO = cabeza(Le, r, {}, W(1.5, 3.5, MURO_Z))
		local r1 = raizDe(Le, LEO1, dirA(LEO1, MAX_FIN))
		local c1 = Le.fk(r1, {})
		local cab1 = c1[Le.m.Head]
		cal.VASO1 = alcanzar(Le, r1, {}, "Right", (c1[Le.m.UpperTorso] * CF(0.55, -0.8, -0.9)).Position)
		cal.OFRECE = alcanzar(Le, r1, {}, "Right", (MAX_FIN + V(0, 3.0, 0)):Lerp(c1[Le.m.UpperTorso].Position, 0.45))
		cal.SORBO1 = alcanzar(Le, r1, {}, "Right", (cab1 * CF(0.15, -0.55, -0.75)).Position)
		cal.ABRE1 = alcanzar(Le, r1, {}, "Left", (cab1 * CF(-1.2, -1.4, -1.0)).Position)
		cal.LEO1_MIRA_MAX = cabeza(Le, r1, {}, MAX_FIN + V(0, 4.4, 0))
		cal.LEO1_MIRA_SUELO = cabeza(Le, r1, {}, W(1.5, 0.8, -4.5))
	end
	print("CAL listo")
end

-- ================= MAX =================
local T_SALE, T_FRENO, T_CHOQUE = Ruta.T_SALE, Ruta.T_FRENO, Ruta.T_CHOQUE
local T_DESPEGA, T_SUELO, T_TUMBADO, T_ARRIBA, T_GIRA = 18.6, 19.15, 19.55, 21.5, 22.1
local function fMax(t)
	local ang = respirar(t, 0)
	local ex = {viento = 0}
	local root, c
	if t < 3.4 then
		-- mira el bot\u{f3}n, despu\u{e9}s a Leo, se frota las manos (manos a la cadera)
		ang = suma(ang, cal.MIRA_BOTON)
		ang = hacia(ang, sobre(ang, cal.MIRA_LEO_INI), ven(t, 1.6, 1.9, 2.6, 2.9))
		ang = hacia(ang, suma(ang, cal.MANOS_CADERA), ven(t, 0.2, 0.6, 2.6, 3.1))
		root, c = plantar(A.Max, MAX_INI, V(0, 0, 1), ang)
	elseif t < T_SALE then
		-- dos pasos al bot\u{f3}n (sube al plato)
		local q, dd, cam = andar({MAX_INI, BOTON}, 3.4, T_SALE, t, 0.9)
		ang = suma(ang, cam)
		ang = suma(ang, cal.MIRA_BOTON)
		local fy = (q - BOTON).Magnitude < 2.6 and BOTON_Y or nil
		root, c = plantar(A.Max, q, V(0, 0, 1), ang, nil, fy)
	elseif t < T_CHOQUE then
		local s = Ruta.sAt(t)
		local p, d = Ruta.pos(s)
		local wp = W(p.X, 0, p.Z)
		local k0 = u(t, T_SALE, T_SALE + 0.45)
		-- carrera
		local run = suma(correr(s * 0.62, 1), cal.NARUTO)
		ang = hacia(ang, suma(ang, run), k0)
		local salto, ks = Ruta.altura(t)
		if ks then ang = hacia(ang, suma(ang, flexion(0.55)), math.sin(math.pi * ks)) end
		-- "...esto es un problema": mira adelante, sin naruto
		-- freno: echado atr\u{e1}s, pies fijos, brazos agit\u{e1}ndose
		local kf = u(t, T_FRENO, T_FRENO + 0.35)
		if kf > 0 then
			local fr = suma(cal.FRENO, {LeftHip = vv(-38), RightHip = vv(12), LeftKnee = vv(-8), RightKnee = vv(-45),
				LeftShoulder = vv(0, 0, 18 * math.sin(t * 17)), RightShoulder = vv(0, 0, -18 * math.sin(t * 19))})
			ang = hacia(ang, suma(respirar(t, 0), fr), kf)
			-- agarra la bandera
			local ka = ven(t, Ruta.T_AGARRA - 0.35, Ruta.T_AGARRA - 0.05, Ruta.T_AGARRA + 0.25, Ruta.T_AGARRA + 0.6)
			ang = hacia(ang, sobre(ang, cal.AGARRA), ka)
			if t > Ruta.T_AGARRA + 0.25 then ang = hacia(ang, sobre(ang, cal.LLEVA), u(t, Ruta.T_AGARRA + 0.25, Ruta.T_AGARRA + 0.6)) end
		end
		local fy = ((wp - BOTON).Magnitude < 2.6) and BOTON_Y or nil
		root, c = plantar(A.Max, wp, d, ang, nil, fy)
		if salto > 0 then root = root + V(0, salto, 0) c = A.Max.fk(root, ang) end
		ex.viento = 1
		ex.corre = true
		ex.chispas = kf > 0.5
		ex.dir = d
	elseif t < T_SUELO then
		-- pegado al muro en estrella; resbala hacia abajo
		ang = suma(cal.ESTRELLA, {LeftHip = vv(0, 0, -12), RightHip = vv(0, 0, 12)})
		local alto = 0.5 * (1 - u(t, T_DESPEGA, T_SUELO))
		local temblor = (t < T_CHOQUE + 0.35) and 0.08 * math.sin(t * 90) * (1 - lin(t, T_CHOQUE, T_CHOQUE + 0.35)) or 0
		root, c = plantar(A.Max, CHOQUE + V(temblor, 0, 0), V(0, 0, -1), ang, nil, nil)
		root = root + V(0, alto, 0) c = A.Max.fk(root, ang)
		ex.pegado = true
	elseif t < T_ARRIBA then
		-- cae de espaldas, queda tumbado y se levanta
		ang = hacia(suma(cal.ESTRELLA, {LeftHip = vv(0, 0, -12), RightHip = vv(0, 0, 12)}), {}, u(t, 20.6, 21.3))
		local k = 88 * u(t, T_SUELO, T_TUMBADO) * (1 - u(t, 20.5, T_ARRIBA))
		if t > T_TUMBADO and t < 20.5 then k = 88 + 2 * math.sin((t - T_TUMBADO) * 18) * (1 - lin(t, T_TUMBADO, 20.0)) end
		root, c = volcar(A.Max, CHOQUE, V(0, 0, -1), ang, k)
		ex.tumbado = k > 45
	else
		-- de pie: gira hacia la c\u{e1}mara, se acomoda el sombrero, pulgar arriba, mira a Leo, pregunta
		local d = dlerp(V(0, 0, -1), V(0.25, 0, 1), u(t, T_ARRIBA + 0.25, T_GIRA))
		local p = CHOQUE:Lerp(MAX_FIN, u(t, T_ARRIBA - 0.1, T_ARRIBA + 0.45))
		if t < T_GIRA + 0.1 then ang = suma(ang, caminar((t - T_ARRIBA) * 9, 0.5 * ven(t, T_ARRIBA, T_ARRIBA + 0.1, T_GIRA - 0.1, T_GIRA))) end
		ang = hacia(ang, suma(ang, cal.FEDORA), ven(t, 22.0, 22.2, 22.4, 22.6))
		ang = hacia(ang, suma(ang, cal.PULGAR), ven(t, 22.5, 22.75, 23.6, 23.9))
		ang = hacia(ang, suma(ang, cal.FIN_MIRA_LEO), ven(t, 23.8, 24.1, 25.8, 26.1))
		ang = hacia(ang, suma(ang, cal.FIN_MIRA_ATRAS), ven(t, 25.0, 25.3, 25.7, 26.0))
		ang = hacia(ang, suma(ang, cal.SENALA_CAM), ven(t, 27.3, 27.6, 28.2, 28.5))
		ang = hacia(ang, suma(ang, cal.SENALA_CAM), ven(t, 29.2, 29.5, 30.6, 31.0))
		root, c = plantar(A.Max, p, d, ang)
	end
	E._rootM = root
	return root, c, ex
end

-- ================= LEO =================
local function fLeo(t)
	local ang = respirar(t, 1.3)
	local ex = {vaso = true}
	local p, d = LEO0, dirA(LEO0, MAX_INI)
	if t < 20.0 then
		ang = suma(ang, cal.VASO)
		ang = hacia(ang, suma(respirar(t, 1.3), cal.SORBO), ven(t, 2.4, 2.7, 3.2, 3.5))
		ex.sorbe = ven(t, 2.4, 2.7, 3.2, 3.5) > 0.5
		-- mira a Max; cuando sale disparado gira todo el cuerpo hacia la puerta; al volver, hacia el muro
		d = dlerp(dlerp(dirA(LEO0, MAX_INI), dirA(LEO0, PUERTA), u(t, 4.1, 4.55)), dirA(LEO0, CHOQUE), u(t, 17.0, 17.4))
		ang = suma(ang, escalar(cal.LEO_MIRA_MAX, 1 - u(t, 4.1, 4.45)))
		if t > 4.1 and t < 4.6 then ang = suma(ang, caminar((t - 4.1) * 12, 0.35 * ven(t, 4.1, 4.2, 4.45, 4.6))) end
		-- grita a la puerta con la mano en la boca
		ang = hacia(ang, suma(ang, cal.LEO_GRITA), ven(t, 4.7, 5.0, 7.4, 7.8))
		ang = suma(ang, {Waist = vv(ADELANTE * 6 * ven(t, 4.7, 5.0, 7.4, 7.8))})
		-- se encoge con el golpe
		ang = suma(ang, {Waist = vv(-ADELANTE * 8 * ven(t, 17.6, 17.7, 18.2, 18.8))})
	elseif t < 21.4 then
		local q, dd, cam = andar({LEO0, LEO1}, 20.0, 21.4, t, 0.8)
		p = q d = dlerp(dirA(LEO0, CHOQUE), dirA(LEO1, MAX_FIN), u(t, 20.0, 21.2))
		ang = suma(suma(ang, cam), cal.VASO1)
		ang = suma(ang, cal.LEO1_MIRA_SUELO)
	else
		p, d = LEO1, dirA(LEO1, MAX_FIN)
		ang = suma(ang, cal.VASO1)
		ang = hacia(ang, suma(respirar(t, 1.3), cal.OFRECE), ven(t, 21.4, 21.7, 22.3, 22.6))
		local mira = hacia(cal.LEO1_MIRA_SUELO, cal.LEO1_MIRA_MAX, u(t, 21.2, 21.7))
		ang = suma(ang, mira)
		-- "Ni siquiera saliste del lobby": mano abierta se\u{f1}alando alrededor
		ang = hacia(ang, suma(ang, cal.ABRE1), ven(t, 24.0, 24.3, 25.5, 25.9))
		ang = suma(ang, {LeftElbow = vv(10 * math.sin(t * 6) * ven(t, 24.0, 24.3, 25.5, 25.9))})
		ang = hacia(ang, suma(respirar(t, 1.3), suma(cal.SORBO1, mira)), ven(t, 26.6, 26.9, 27.5, 27.8))
		ex.sorbe = ven(t, 26.6, 26.9, 27.5, 27.8) > 0.5
	end
	local root, c = plantar(A.Leo, p, d, ang)
	return root, c, ex
end

-- ================= ropa de Max (gabardina y bufanda con viento) =================
local function ropa(cfs, t, a)
	local Mx = A.Max
	a = math.clamp(a + 0.25 * math.sin(t * 9) * math.min(1, math.abs(a)), -1.2, 1.2)
	for _, nm in ipairs({"Faldon", "FaldonBorde"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] if c then
				local h = (nm == "Faldon") and p.Size.Y / 2 or (0.9 / 2 + 0.47)
				cfs[p] = c * CF(0, h, 0) * CFrame.Angles(rad(22 * a), 0, 0) * CF(0, -h, 0)
			end
		end
	end
	for _, nm in ipairs({"BufandaPunta", "BufandaAtras", "Fleco0", "Fleco1", "Fleco2", "Fleco3"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] local b = Mx.por["BufandaPunta"] and Mx.por["BufandaPunta"][1]
			if nm == "BufandaAtras" then b = p end
			if c and b and cfs[b] and (c.Position - cfs[b].Position).Magnitude < 1.2 then
				local piv = cfs[b] * CF(0, b.Size.Y / 2, 0)
				local rot = CFrame.Angles(rad(55 * a), 0, rad(10 * math.sin(t * 13) * a))
				cfs[p] = piv * rot * piv:ToObjectSpace(c)
			end
		end
	end
end

-- ================= aplicar =================
local function caer(cf0, t, t0, yfin)
	local s = math.max(0, t - t0)
	local y = cf0.Position.Y - 0.5 * 40 * s * s
	if y <= yfin then
		return CF(V(cf0.Position.X, yfin, cf0.Position.Z)) * CFrame.Angles(0, rad(30), 0) * CFrame.Angles(rad(90), 0, 0), true
	end
	return CF(V(cf0.Position.X, y, cf0.Position.Z)) * (cf0 - cf0.Position) * CFrame.Angles(rad(s * 300), 0, rad(s * 120)), false
end
function E.aplicar(t)
	E._t = t
	local rM, cM, exM = fMax(t)
	ropa(cM, t, exM.viento or 0)
	A.Max.poner(cM)
	local rL, cL, exL = fLeo(t)
	A.Leo.poner(cL)
	-- VASO de Leo
	if exL.vaso then
		local mano = cL[A.Leo.m.RightHand]
		local cf = mano * CF(0, -0.45, 0)
		cf = CF(cf.Position) * CFrame.Angles(0, select(2, cf:ToEulerAnglesYXZ()), 0)
		if exL.sorbe then cf = cf * CFrame.Angles(rad(-25), 0, 0) end
		P.vaso.CFrame = cf
		P.pajita.CFrame = cf * CF(0.1, 0.55, 0) * CFrame.Angles(0, 0, rad(-12))
	else P.vaso.CFrame = FUERA P.pajita.CFrame = FUERA end
	-- bot\u{f3}n: brilla m\u{e1}s al pisarlo
	local kb = ven(t, 3.85, 4.0, 4.4, 5.2)
	P.plato.Color = C3(255, 200 + 55 * kb, 30 + 200 * kb)
	P.plato.Luz.Brightness = 1.2 + 4 * kb
	-- estela y chispas
	if exM.corre then
		local tor = cM[A.Max.m.UpperTorso]
		P.estela.CFrame = tor * CF(0, -0.3, 0.6)
		P.estela.Trail.Enabled = t > T_SALE + 0.25
	else P.estela.Trail.Enabled = false P.estela.CFrame = FUERA end
	if exM.chispas then
		P.chispas.CFrame = (rM * CF(0, -A.Max.alt + 0.1, -0.5)) * CFrame.Angles(rad(-160), 0, 0)
		P.chispas.PE.Enabled = true
	else P.chispas.PE.Enabled = false P.chispas.CFrame = FUERA end
	-- barra giratoria: cruza la pista justo cuando salta Max
	do
		local piv = P.barra:GetAttribute("PIV") local dc = P.barra:GetAttribute("DIRCRUCE")
		local th = math.atan2(-dc.Z, dc.X) + 5.0 * (t - Ruta.SALTOS[3][1])
		P.barra.CFrame = CF(piv) * CFrame.Angles(0, th, 0) * CF(5.5, 0, 0)
	end
	-- banderas checkpoint: se ponen verdes al pasar
	for i, m in ipairs(P.checks) do
		local on = t >= Ruta.CHECKS[i]
		m.Tela.Color = on and C3(40, 210, 80) or C3(150, 150, 160)
		local k = ven(t, Ruta.CHECKS[i], Ruta.CHECKS[i] + 0.1, Ruta.CHECKS[i] + 0.2, Ruta.CHECKS[i] + 0.5)
		m.Tela.Size = V(0.12, 1.8 * (1 + 0.25 * k), 2.6 * (1 + 0.25 * k))
	end
	-- bandera final: la arranca y la lleva; con el choque cae al piso
	do
		local lst, cfl = {}, {}
		local base
		if t >= Ruta.T_AGARRA and t < T_CHOQUE then
			local mano = cM[A.Max.m.RightHand]
			-- el m\u{e1}stil cuelga de la mano inclinado hacia atr\u{e1}s
			local d = exM.dir or V(0, 0, -1)
			base = CFrame.lookAt(mano.Position, mano.Position + d) * CFrame.Angles(rad(-55), 0, 0) * CF(0, -3.6, 0)
			P._banderaCF = base
		elseif t >= T_CHOQUE then
			local b0 = P._banderaCF or CF(W(3.2, 2, -6.5))
			local s = math.max(0, t - T_CHOQUE)
			local k = u(t, T_CHOQUE, T_CHOQUE + 0.55)
			-- queda apoyada contra el muro, a la derecha de Max
			local B, T = W(6.8, 0.3, -6.6), W(6.0, 6.6, -7.85)
			local up = (T - B).Unit
			local fin = CFrame.fromMatrix(B, V(0, 0, 1):Cross(up).Unit, up)
			base = b0:Lerp(fin, k)
		end
		for n, x in pairs(P.finalPartes) do
			table.insert(lst, x[1])
			if base then
				local rel = (CF(P.final:GetAttribute("BASE"))):ToObjectSpace(x[2])
				table.insert(cfl, base * rel)
			else table.insert(cfl, x[2]) end
		end
		workspace:BulkMoveTo(lst, cfl, Enum.BulkMoveMode.FireCFrameChanged)
		local verde = t >= Ruta.T_AGARRA
		P.finalPartes.Tela[1].Color = verde and C3(40, 210, 80) or C3(150, 150, 160)
	end
	-- grieta del muro
	local vg = t >= T_CHOQUE
	for _, q in ipairs(P.grieta) do q.Transparency = vg and 0 or 1 end
	E._cM, E._cL, E._exM = cM, cL, exM
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "decidido"}, {1.9, "Max", "feliz"}, {3.4, "Max", "decidido"}, {4.0, "Max", "sorpresa"}, {5.0, "Max", "feliz"},
	{12.3, "Max", "preocupado"}, {14.0, "Max", "miedo"}, {17.6, "Max", "sorpresa"}, {19.5, "Max", "normal"}, {21.6, "Max", "decidido"},
	{22.4, "Max", "feliz"}, {24.2, "Max", "sospecha"}, {25.2, "Max", "preocupado"}, {26.3, "Max", "feliz"},
	{0, "Leo", "normal"}, {3.4, "Leo", "sospecha"}, {4.0, "Leo", "sorpresa"}, {4.8, "Leo", "preocupado"}, {8.5, "Leo", "normal"},
	{17.1, "Leo", "sorpresa"}, {17.6, "Leo", "miedo"}, {19.6, "Leo", "preocupado"}, {21.2, "Leo", "normal"}, {23.9, "Leo", "sospecha"}, {26.3, "Leo", "feliz"},
}
local function R_(m) local p = m:FindFirstChild("CaraPlano") return p and p.Cara.R end
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
	for n, a in pairs(A) do
		local R = R_(a.m)
		if R then
			local k, habla = boca(n, t)
			if habla then
				R.Boca.Tapa.Visible = k < 0.15
				R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
				R.Boca.Rotation = 0
				a._hablo = true
			elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "normal") end
		end
	end
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if n == "Max" and t >= 19.55 and t < 20.4 then on = true end -- mareado en el piso
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminaci\u{f3}n (tarde soleada) =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_SinFreno") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_SinFreno" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	L.ClockTime = 16.3 L.GeographicLatitude = 35
	L.Brightness = 3.2 L.ExposureCompensation = 0.1 L.ShadowSoftness = 0.08
	L.Ambient = C3(70, 75, 95) L.OutdoorAmbient = C3(118, 124, 145) L.ColorShift_Top = C3(255, 236, 205)
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	cc.Enabled = true cc.Saturation = 0.25 cc.Contrast = 0.16 cc.Brightness = 0 cc.TintColor = C3(255, 247, 236)
	if E._bloom then E._bloom.Intensity = 0.4 E._bloom.Threshold = 1.6 E._bloom.Size = 24 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
	if E._sky then pcall(function() E._sky.StarCount = 0 E._sky.CelestialBodiesShown = true end) end
end

-- ================= revisi\u{f3}n de choques (modo edici\u{f3}n) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Lobby, SET.Obstaculos, SET.Relleno, SET.Banderas}
	local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = env
	local sondas = Instance.new("Folder") sondas.Name = "Sondas" sondas.Parent = workspace
	local lista = {}
	for n, a in pairs(A) do
		for _, p in ipairs(a.partes) do
			if CUERPO_N[p.Name] then
				local q = Instance.new("Part") q.Name = n .. "." .. p.Name q.Size = p.Size * 0.8 q.Anchored = true q.CanCollide = false q.Transparency = 1 q.Parent = sondas
				q:SetAttribute("Actor", n)
				table.insert(lista, {p = p, q = q, n = n})
			end
		end
	end
	local opA = OverlapParams.new() opA.FilterType = Enum.RaycastFilterType.Include opA.FilterDescendantsInstances = {sondas}
	local malos, lista2 = {}, {}
	local function nota(k, t)
		local r = malos[k]
		if r and t - r[2] <= paso * 1.6 then r[2] = t else r = {t, t} malos[k] = r table.insert(lista2, {k, r}) end
	end
	for t = 0, total or E.TOTAL, paso do
		E.aplicar(t)
		for _, x in ipairs(lista) do x.q.CFrame = x.p.CFrame end
		for _, x in ipairs(lista) do
			if x.p.Position.Y > O.Y - 50 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do
					local nombre = q:GetFullName():gsub("Workspace.SetSinFreno.", "")
					local llevada = q:IsDescendantOf(P.final) and t >= Ruta.T_AGARRA - 0.35
					if not llevada and not nombre:find("Grieta") then nota(x.q.Name .. " x " .. nombre, t) end
				end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					if m and m ~= x.n and x.n < m then nota(x.q.Name .. " x " .. q.Name, t) end
				end
				local bajo = 1e9 for _, c in ipairs(esquinas(x.p.CFrame, x.p.Size)) do bajo = math.min(bajo, c.Y) end
				if bajo < piso(x.p.Position.X, x.p.Position.Z) - 0.12 then nota(x.q.Name .. " bajo el piso", t) end
			end
		end
	end
	sondas:Destroy()
	local out = {}
	for _, x in ipairs(lista2) do table.insert(out, string.format("%04.1f-%04.1f %s", x[2][1], x[2][2], x[1])) end
	table.sort(out)
	return out
end

-- ================= miniatura (pose propia, no es un cuadro del video) =================
-- Max a toda velocidad con cara de miedo, la bandera en la mano y el muro LOBBY delante; c\u{e1}mara baja frente a \u{e9}l.
function E.miniatura()
	E.aplicar(16.6) E.luz(16.6)
	pcall(Caras.poner, A.Max.m, "miedo")
	local cab = E._cM[A.Max.m.Head].Position
	return CFrame.lookAt(cab + V(0.8, -0.6, -6.5), cab + V(0.3, -0.6, 0))
end
return E
]=====])
mk("ModuleScript", "Planos", [=====[-- Planos de "Max no tiene freno" (ModuleScript en ReplicatedStorage/ShortSinFreno/Planos)
-- s = foco + d (direcci\u{f3}n hacia la c\u{e1}mara) + dist; rel = d en el marco de Max (adelante = -Z local);
-- o p = punto + cam = posici\u{f3}n; pov = c\u{e1}mara en la cabeza de Max mirando a p. mov: in / out / still / snap / whip
local V = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local Ruta = require(RS:WaitForChild("ShortSinFreno"):WaitForChild("Ruta"))
local O = Ruta.O
local function W(x, y, z) return O + V(x, y, z) end
-- punto de la pista en el tiempo t (lado = studs a la derecha del sentido de marcha, alto = studs sobre el piso)
local function pista(t, lado, alto)
	local p, d = Ruta.pos(Ruta.sAt(t))
	local der = V(-d.Z, 0, d.X)
	return W(p.X, 0.3 + (alto or 0), p.Z) + der * (lado or 0)
end
local P = {}
P.total = 31.0
P.planos = {
	-- EL BOT\u{d3}N
	{t0 = 0.0, t1 = 1.0, s = "Max", d = V(0.5, 0.12, 1), dist = 6.5, ly = -0.8, fov = 55, mov = "in"},
	{t0 = 1.0, t1 = 1.9, p = W(-1.5, 0.8, 2.5), cam = W(-0.6, 4.6, 6.4), fov = 50, mov = "in"},
	{t0 = 1.9, t1 = 2.6, s = "Max", d = V(0.2, 0.05, 1), dist = 3.6, ly = -0.2, fov = 50, mov = "still", dutch = 5},
	{t0 = 2.6, t1 = 3.4, s = "Leo", d = V(-1, 0.1, 0.35), dist = 4.5, ly = -0.6, fov = 54, mov = "in"},
	{t0 = 3.4, t1 = 4.0, p = W(-1.5, 0.9, 2.0), cam = W(1.4, 1.4, 6.5), fov = 55, mov = "still"},
	{t0 = 4.0, t1 = 4.5, p = W(-1.5, 2.5, 7), cam = W(4.0, 4.4, -6.6), fov = 66, mov = "still", shake = true},
	-- \u{bf}D\u{d3}NDE EST\u{c1} EL FRENO?
	{t0 = 4.5, t1 = 5.6, s = "Leo", d = V(-0.25, 0.1, 1), dist = 4.2, ly = -0.4, fov = 52, mov = "in"},
	{t0 = 5.6, t1 = 6.4, p = W(-6, 2.5, 32), cam = W(2.8, 4.6, -5.6), fov = 40, mov = "in"},
	-- LA CARRERA
	{t0 = 6.4, t1 = 7.6, s = "Max", rel = true, d = V(0.25, 0.1, -1), dist = 6.0, ly = -0.6, fov = 60, mov = "in"},
	{t0 = 7.6, t1 = 8.7, s = "Max", rel = true, d = V(1, 0.05, -0.15), dist = 6.5, ly = -1.0, fov = 62, mov = "still"},
	{t0 = 8.7, t1 = 9.6, s = "Max", rel = true, d = V(0.1, 1, -0.25), dist = 11, fov = 60, mov = "still"},
	{t0 = 9.6, t1 = 10.2, s = "Max", rel = true, d = V(-1, 0.12, 0.6), dist = 7.0, ly = -0.6, fov = 60, mov = "in"},
	{t0 = 10.2, t1 = 11.1, s = "Max", rel = true, d = V(0.15, 0.05, -1), dist = 3.6, ly = -0.2, fov = 50, mov = "in", dutch = -6},
	{t0 = 11.1, t1 = 11.9, p = pista(11.25, 0, 2.4), cam = pista(11.95, 7.5, 1.6), fov = 62, mov = "whip"},
	{t0 = 11.9, t1 = 12.6, p = pista(12.2, 0, 1.6), cam = pista(12.2, 9.5, 0.9), fov = 60, mov = "still"},
	{t0 = 12.6, t1 = 13.4, pov = true, p = W(0, 3, -2), fov = 55, mov = "in"},
	{t0 = 13.4, t1 = 14.2, s = "Max", rel = true, d = V(0.2, 0.05, -1), dist = 3.8, ly = -0.2, fov = 50, mov = "in"},
	-- EL FRENO
	{t0 = 14.2, t1 = 15.0, s = "MaxPies", rel = true, d = V(1, 0.15, -0.4), dist = 4.5, fov = 58, mov = "still"},
	{t0 = 15.0, t1 = 15.9, s = "Max", cam = W(-4.0, 4.0, 12.5), ly = -0.8, fov = 58, mov = "still"},
	{t0 = 15.9, t1 = 16.7, s = "Max", rel = true, d = V(0.15, 0.05, -1), dist = 3.7, ly = -0.2, fov = 50, mov = "still", dutch = 8, shake = true},
	{t0 = 16.7, t1 = 17.6, p = W(1.5, 3.0, 6), cam = W(-2.5, 3.6, -6.8), fov = 62, mov = "in"},
	-- EL CHOQUE
	{t0 = 17.6, t1 = 18.2, p = W(1.5, 3.2, -7.4), cam = W(5.6, 3.6, -5.0), fov = 58, mov = "snap", shake = true},
	{t0 = 18.2, t1 = 19.0, p = W(1.5, 3.0, -7.4), cam = W(-3.5, 4.0, -5.2), fov = 56, mov = "still"},
	{t0 = 19.0, t1 = 19.9, p = W(1.5, 1.2, -6.0), cam = W(-4.6, 3.0, -1.5), fov = 60, mov = "out"},
	{t0 = 19.9, t1 = 20.9, p = W(1.6, 0.5, -4.8), cam = W(1.7, 13, -4.4), fov = 55, mov = "still"},
	{t0 = 20.9, t1 = 22.3, p = W(3.3, 3.2, -5.0), cam = W(1.0, 4.2, 3.5), fov = 54, mov = "in"},
	-- R\u{c9}CORD PERSONAL
	{t0 = 22.3, t1 = 23.8, s = "Max", d = V(0.2, 0.05, 1), dist = 3.9, ly = -0.3, fov = 50, mov = "in"},
	{t0 = 23.8, t1 = 25.6, s = "Leo", d = V(-0.6, 0.1, 0.25), dist = 4.2, ly = -0.3, fov = 52, mov = "in"},
	{t0 = 25.6, t1 = 26.3, p = W(0.5, 3.5, -4), cam = W(-3.5, 6.0, 5.5), fov = 62, mov = "out"},
	{t0 = 26.3, t1 = 28.6, s = "Max", d = V(0.12, 0.05, 1), dist = 4.0, ly = -0.2, fov = 50, mov = "in"},
	{t0 = 28.6, t1 = 31.0, p = W(1.5, 3.0, -5.0), cam = W(0.0, 5.0, 12.0), fov = 52, mov = "out"},
}
for i, x in ipairs(P.planos) do x.n = i end

local ultimo = {}
function P.camara(t, E, sp)
	if not sp then sp = P.planos[1] for _, x in ipairs(P.planos) do if t >= x.t0 then sp = x end end end
	local lt = t - sp.t0
	local du = sp.t1 - sp.t0
	local uu = math.clamp(lt / du, 0, 1)
	local e = uu * uu * (3 - 2 * uu)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then if lt < 0.25 then k = 1.45 - 0.45 * (lt / 0.25) else k = 1 - 0.05 * (lt - 0.25) / math.max(du - 0.25, 0.1) end end
	local fov = sp.fov or 50
	if sp.pov then
		local r = E._rootM
		local cab = E.focos.Max()
		local fwd = r and r.LookVector or V(0, 0, -1)
		local pos = cab + V(fwd.X, 0, fwd.Z).Unit * 2.6 + V(0, 0.3, 0)
		return pos, sp.p, fov * (2 - k), sp, lt
	end
	local base
	if sp.s then
		local f = E.focos[sp.s]
		base = f and f()
		if not base or base.Y < O.Y - 50 then base = ultimo[sp.n] or sp.p or W(0, 3, 0) end
	else base = sp.p end
	ultimo[sp.n] = base
	local objetivo = base + V(0, sp.ly or 0, 0)
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else
		local d = sp.d
		if sp.rel and E._rootM then
			local lv = E._rootM.LookVector
			local f = V(lv.X, 0, lv.Z).Unit
			local der = V(-f.Z, 0, f.X)
			-- d local: X = derecha, Y = arriba, Z = atr\u{e1}s (adelante es -Z)
			d = der * d.X + V(0, d.Y, 0) - f * d.Z
		end
		pos = objetivo + d.Unit * sp.dist * k
	end
	return pos, objetivo, fov, sp, lt
end
return P
]=====])
mk("ModuleScript", "Instalar", [=====[-- Instalador del short "Max no tiene freno" (ModuleScript; se ejecuta con require desde el paquete).
-- Apaga los scripts de otros shorts, guarda los sets de otros shorts en ServerStorage/SetsGuardados
-- y arma ReplicatedStorage/ShortSinFreno (Reparto Max y Leo, Ruta, Escena, Planos) + el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("SinFreno") then s.Enabled = false end end
end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax", "ActoresFiesta", "ActoresCoima", "ActoresSinFreno"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder") guard.Name = "SetsGuardados" guard.Parent = SS
for _, n in ipairs({"SetFiesta", "SetQSH", "SetDetective", "SetCoima"}) do local z = workspace:FindFirstChild(n) if z then z.Parent = guard end end
workspace.StreamingEnabled = false
local x = RS:FindFirstChild("ShortSinFreno") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortSinFreno" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Ruta:Clone().Parent = f
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_SinFreno") if y then y:Destroy() end
local r = PAQ.Rodaje_SinFreno:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO SinFreno: Max y Leo en el reparto, ShortSinFreno listo, rodaje en StarterPlayerScripts")
return true
]=====])
mk("ModuleScript", "Revisar", [=====[-- Revisi\u{f3}n en modo edici\u{f3}n: calibra, recorre los 31 s y lista choques de cuerpos y de c\u{e1}mara.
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
-- c\u{e1}mara: que no quede dentro de paredes, \u{e1}rboles ni actores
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
]=====])
mk("ModuleScript", "Vista", [=====[-- Vista previa en edici\u{f3}n: deja la escena en el tiempo _G.TV y pone la c\u{e1}mara del plano (sin giro vertical).
local RS = game:GetService("ReplicatedStorage")
local T = _G.TV or 10
local E, P = _G.ESF, _G.PSF
if not E then
	local m = RS.ShortSinFreno.Escena:Clone() m.Parent = RS.ShortSinFreno local m2 = RS.ShortSinFreno.Planos:Clone() m2.Parent = RS.ShortSinFreno
	E = require(m) P = require(m2) m:Destroy() m2:Destroy()
	_G.ESF = E _G.PSF = P
end
if not workspace:FindFirstChild("ActoresSinFreno") then E.preparar(workspace) end
for _, t in ipairs({math.max(0, T - 0.5), T}) do E.aplicar(t) end
E.parpadear(T) E.ponerCaras(T)
if _G.LUZ then E.luz(T) end
local pos, obj, fov, sp = P.camara(T, E)
local c = workspace.CurrentCamera c.CameraType = Enum.CameraType.Scriptable
c.CFrame = CFrame.lookAt(pos, obj) * CFrame.Angles(0, 0, math.rad(90 + (sp.dutch or 0))) c.FieldOfView = fov
game:GetService("Selection"):Set({})
print("VISTA t=" .. T .. " plano " .. sp.n)
return true
]=====])
mk("LocalScript", "Rodaje_SinFreno", [=====[-- Rodaje de "Max no tiene freno" (LocalScript en StarterPlayerScripts/Rodaje_SinFreno)
-- Toda la escena se anima en el cliente con el mismo reloj que la c\u{e1}mara. Vertical por giro de 90\u{b0}.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
UIS.MouseIconEnabled = false
if plr.Character then plr.Character:Destroy() end
plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui

local carpeta = RS:WaitForChild("ShortSinFreno")
local E = require(carpeta:WaitForChild("Escena"))
local Planos = require(carpeta:WaitForChild("Planos"))
local vieja = workspace:FindFirstChild("ActoresSinFreno") if vieja then vieja:Destroy() end
E.preparar(workspace)
E.aplicar(0) E.luz(0)
cam.CFrame = CFrame.lookAt(E.W(0, 5, 12), E.W(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90))
task.wait(3) -- deja cargar texturas y sombras
if workspace:GetAttribute("MiniaturaSinFreno") then
	tapa.Visible = false
	local cf = E.miniatura(workspace:GetAttribute("MiniaturaSinFreno"))
	E.parpadear(0)
	RunService:BindToRenderStep("MiniSinFreno", Enum.RenderPriority.Camera.Value + 1, function()
		cam.FieldOfView = 40
		cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	end)
	print("MINIATURA lista")
	return
end
local T0 = os.clock() + 1.5
print("READY T0 fijado")
local plano_n, hecho = 0, false
RunService:BindToRenderStep("RodajeSinFreno", Enum.RenderPriority.Camera.Value + 1, function()
	local t = os.clock() - T0
	if t < 0 then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif t >= Planos.total then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	else tapa.Visible = false end
	local tt = math.clamp(t, 0, Planos.total - 0.001)
	local ok, err = pcall(E.aplicar, tt)
	if not ok then warn("aplicar: " .. tostring(err)) end
	pcall(E.luz, tt)
	E.parpadear(tt) E.ponerCaras(tt)
	local pos, obj, fov, sp, lt = Planos.camara(tt, E)
	if sp.n ~= plano_n and t >= 0 then plano_n = sp.n print(string.format("SHOT %d %.2f %.2f", sp.n, sp.t0, sp.t1)) end
	if t >= Planos.total and not hecho then hecho = true print("DONE") end
	local u = math.clamp(lt / (sp.t1 - sp.t0), 0, 1)
	local roll = 90 + (sp.dutch or 0)
	if sp.mov == "whip" then roll = roll - 360 * (1 - u) ^ 3 end
	local cf = CFrame.lookAt(pos, obj)
	if sp.shake and lt > 0.03 then
		local a = math.max(0, 0.5 - (lt - 0.03))
		cf = cf * CFrame.new(math.sin(t * 70) * a * 0.3, math.sin(t * 53) * a * 0.3, 0)
	end
	cam.FieldOfView = fov
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
end)
]=====])
local c = P.Constructor:Clone() c.Parent = P require(c) c:Destroy()
local i = P.Instalar:Clone() i.Parent = P require(i) i:Destroy()
print("PAQUETE SinFreno cargado")
