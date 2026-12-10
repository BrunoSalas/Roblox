-- Carga el paquete de scripts del short "When the police ask for Robux" (generado por cargar.py)
local RS = game:GetService("ReplicatedStorage")
local P = RS:FindFirstChild("PaqueteCoima") if P then P:Destroy() end
P = Instance.new("Folder") P.Name = "PaqueteCoima" P.Parent = RS
local function mk(cls, n, src) local s = Instance.new(cls) s.Name = n s.Source = src if cls == "LocalScript" then s.Enabled = false end s.Parent = P return s end
mk("ModuleScript", "Constructor", [=====[-- Constructor del set de "When the police ask for Robux" (carretera entre montañas de bloques con control policial).
-- Ejecutar en Edit (lo llama el paquete). Todo en workspace.SetCoima con origen O = (-1500, 400, 1500); suelo en y local 0.
-- Las piezas que se mueven guardan su CFrame original en el atributo CF0.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-1500, 400, 1500)
local function W(x, y, z) return O + V(x, y, z) end
local old = workspace:FindFirstChild("SetCoima") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "SetCoima"
local rng = Random.new(42)
local SM = Enum.SurfaceType.Smooth
local function F(n, par) local f = Instance.new("Folder") f.Name = n f.Parent = par or S return f end
local function M(n, par) local m = Instance.new("Model") m.Name = n m.Parent = par or S return m end
local function P(par, n, size, cf, color, mat, props)
	local p = Instance.new("Part") p.Name = n p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.CanCollide = false p.TopSurface = SM p.BottomSurface = SM
	if props then for k, v in pairs(props) do p[k] = v end end
	p.Parent = par p:SetAttribute("CF0", p.CFrame) return p
end
local function texto(p, cara, tx, col, fondo, font, escala)
	local sg = Instance.new("SurfaceGui") sg.Name = "Texto" sg.Face = cara sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud sg.PixelsPerStud = 60
	sg.LightInfluence = 1 sg.Parent = p
	local tl = Instance.new("TextLabel") tl.Name = "L" tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = fondo and 0 or 1
	if fondo then tl.BackgroundColor3 = fondo end
	tl.Text = tx tl.TextColor3 = col tl.Font = font or Enum.Font.GothamBlack tl.TextScaled = true tl.Parent = sg
	if escala then local c = Instance.new("UITextSizeConstraint") c.MaxTextSize = escala c.Parent = tl end
	return tl
end
local CYL = Enum.PartType.Cylinder
local VERT = CFrame.Angles(0, 0, rad(90))

-- ================= SUELOS =================
local SU = F("Suelos")
P(SU, "Pasto", V(900, 2, 900), CF(W(0, -1, 0)), C3(96, 150, 64), Enum.Material.Grass)
P(SU, "Asfalto", V(700, 0.2, 14), CF(W(0, -0.04, 0)), C3(58, 60, 66), Enum.Material.Asphalt)
for _, z in ipairs({-9.5, 9.5}) do P(SU, "Berma", V(700, 0.16, 5), CF(W(0, -0.05, z)), C3(150, 138, 112), Enum.Material.Pebble) end
-- explanada de la caseta
P(SU, "Explanada", V(22, 0.22, 10), CF(W(10, -0.03, -14.5)), C3(170, 168, 160), Enum.Material.Concrete)
local MAR = F("Marcas")
for _, z in ipairs({-6.55, 6.55}) do P(MAR, "Linea", V(700, 0.04, 0.25), CF(W(0, 0.075, z)), C3(240, 240, 235)) end
for x = -340, 340, 8 do P(MAR, "Raya", V(4, 0.04, 0.3), CF(W(x, 0.075, 0)), C3(250, 200, 40)) end
-- línea de PARE pintada frente al control
P(MAR, "Pare", V(0.8, 0.04, 6.2), CF(W(-6, 0.075, 3.3)), C3(240, 240, 235))

-- ================= MONTAÑAS DE BLOQUES =================
local MO = F("Montanas")
local TIERRA, ROCA, ROCA2, NIEVE, PASTO2 = C3(120, 96, 70), C3(128, 124, 120), C3(104, 100, 98), C3(245, 248, 252), C3(84, 140, 62)
local function montana(cx, cz, base, niveles, nieve)
	local h = 9
	for k = 0, niveles - 1 do
		local f = 1 - k / niveles
		local s = base * (0.25 + 0.75 * f)
		local col = (k < 2) and PASTO2 or ((k < niveles - 2 or not nieve) and ((k % 2 == 0) and ROCA or ROCA2) or NIEVE)
		local mat = (k < 2) and Enum.Material.Grass or ((col == NIEVE) and Enum.Material.Snow or Enum.Material.Slate)
		local dx, dz = rng:NextNumber(-0.08, 0.08) * s, rng:NextNumber(-0.08, 0.08) * s
		P(MO, "Bloque", V(s, h, s * rng:NextNumber(0.8, 1.1)), CF(W(cx + dx, h * (k + 0.5) - 0.5, cz + dz)) * CFrame.Angles(0, rad(rng:NextNumber(-8, 8)), 0), col, mat)
	end
end
for x = -330, 330, 55 do
	montana(x + rng:NextNumber(-12, 12), -95 - rng:NextNumber(0, 50), rng:NextNumber(55, 85), rng:NextInteger(6, 10), true)
	montana(x + 20 + rng:NextNumber(-12, 12), 100 + rng:NextNumber(0, 50), rng:NextNumber(55, 85), rng:NextInteger(6, 10), true)
	montana(x + rng:NextNumber(-10, 10), -55 - rng:NextNumber(0, 10), rng:NextNumber(26, 38), rng:NextInteger(2, 4), false)
	montana(x + 25 + rng:NextNumber(-10, 10), 58 + rng:NextNumber(0, 10), rng:NextNumber(26, 38), rng:NextInteger(2, 4), false)
end
for _, x in ipairs({-360, 360}) do for z = -80, 80, 60 do montana(x, z, 90, 9, true) end end

-- ================= RELLENO: árboles, arbustos, rocas, cercas, letreros =================
local RE = F("Relleno")
local HOJA = {C3(70, 130, 60), C3(86, 150, 70), C3(60, 116, 56), C3(98, 160, 74)}
local function arbol(x, z, e)
	e = e or 1
	P(RE, "Tronco", V(1.2 * e, 5 * e, 1.2 * e), CF(W(x, 2.5 * e - 0.1, z)), C3(104, 72, 46), Enum.Material.Wood)
	local c = HOJA[rng:NextInteger(1, #HOJA)]
	P(RE, "Copa", V(4.6 * e, 3.6 * e, 4.6 * e), CF(W(x, 6.4 * e, z)) * CFrame.Angles(0, rad(rng:NextNumber(0, 90)), 0), c, Enum.Material.Grass)
	P(RE, "Copa2", V(3.0 * e, 2.4 * e, 3.0 * e), CF(W(x, 8.9 * e, z)) * CFrame.Angles(0, rad(rng:NextNumber(0, 90)), 0), c, Enum.Material.Grass)
end
local function libre(x, z)
	if math.abs(z) < 15 then return false end
	if x > -2 and x < 24 and z > -24 and z < -6 then return false end
	return true
end
for g = 1, 26 do
	local gx, gz = rng:NextNumber(-170, 170), (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(18, 48)
	for k = 1, rng:NextInteger(2, 4) do
		local x, z = gx + rng:NextNumber(-7, 7), gz + rng:NextNumber(-6, 6)
		if libre(x, z) then arbol(x, z, rng:NextNumber(0.8, 1.25)) end
	end
end
for k = 1, 50 do
	local x, z = rng:NextNumber(-160, 160), (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(13, 40)
	if libre(x, z) then
		if rng:NextNumber() < 0.6 then P(RE, "Arbusto", V(2.4, 1.6, 2.2), CF(W(x, 0.7, z)) * CFrame.Angles(0, rad(rng:NextNumber(0, 90)), 0), HOJA[rng:NextInteger(1, 4)], Enum.Material.Grass)
		else P(RE, "Roca", V(2.2, 1.4, 1.8) * rng:NextNumber(0.6, 1.3), CF(W(x, 0.5, z)) * CFrame.Angles(rad(rng:NextNumber(-10, 10)), rad(rng:NextNumber(0, 90)), 0), ROCA, Enum.Material.Slate) end
	end
end
-- postes de cerca a los lados de la berma
for x = -150, 150, 6 do
	for _, z in ipairs({-13, 13}) do
		if not (z < 0 and x > -22 and x < 26) then
			P(RE, "Poste", V(0.4, 2.2, 0.4), CF(W(x, 1.0, z)), C3(150, 112, 74), Enum.Material.Wood)
			P(RE, "Travesano", V(6, 0.25, 0.18), CF(W(x + 3, 1.5, z)), C3(160, 120, 80), Enum.Material.Wood)
		end
	end
end
-- letrero de aviso antes del control (lo ve Max al llegar)
do
	local x, z = -52, 12.6
	P(RE, "PosteLetrero", V(0.35, 6, 0.35), CF(W(x, 3, z)), C3(120, 122, 128), Enum.Material.Metal)
	local l = P(RE, "Letrero", V(6.4, 3.2, 0.2), CF(W(x, 5.6, z - 0.2)), C3(250, 200, 40))
	texto(l, Enum.NormalId.Front, "SOAR CHECKPOINT\nAHEAD", C3(25, 25, 25))
	texto(l, Enum.NormalId.Back, "SOAR CHECKPOINT\nAHEAD", C3(25, 25, 25))
end

-- ================= CASETA POLICIAL =================
local CA = F("Caseta")
do
	local cx, cz = 12, -16
	local BL, AZ, AZ2 = C3(236, 238, 242), C3(30, 56, 120), C3(24, 40, 86)
	P(CA, "Zocalo", V(9, 0.6, 8), CF(W(cx, 0.3, cz)), C3(150, 150, 150), Enum.Material.Concrete)
	-- paredes (frente con puerta y ventana hacia la carretera, +Z)
	P(CA, "ParedAtras", V(8.6, 7, 0.5), CF(W(cx, 4.1, cz - 3.75)), BL, Enum.Material.Plaster)
	P(CA, "ParedIzq", V(0.5, 7, 7.5), CF(W(cx - 4.05, 4.1, cz)), BL, Enum.Material.Plaster)
	P(CA, "ParedDer", V(0.5, 7, 7.5), CF(W(cx + 4.05, 4.1, cz)), BL, Enum.Material.Plaster)
	-- frente: puerta a la izquierda (x = cx-2.2), ventana a la derecha
	P(CA, "FrenteA", V(1.2, 7, 0.5), CF(W(cx - 3.6, 4.1, cz + 3.75)), BL, Enum.Material.Plaster)
	P(CA, "FrenteDintel", V(2.6, 1.6, 0.5), CF(W(cx - 1.8, 6.8, cz + 3.75)), BL, Enum.Material.Plaster)
	P(CA, "FrenteB", V(4.6, 2.8, 0.5), CF(W(cx + 1.75, 2.0, cz + 3.75)), BL, Enum.Material.Plaster)
	P(CA, "FrenteC", V(4.6, 1.2, 0.5), CF(W(cx + 1.75, 7.0, cz + 3.75)), BL, Enum.Material.Plaster)
	P(CA, "Ventana", V(4.4, 3.0, 0.1), CF(W(cx + 1.75, 4.9, cz + 3.72)), C3(150, 190, 220), Enum.Material.SmoothPlastic, {Transparency = 0.55})
	P(CA, "MarcoVentana", V(4.8, 0.25, 0.6), CF(W(cx + 1.75, 3.4, cz + 3.9)), AZ2)
	P(CA, "Puerta", V(2.2, 5.4, 0.2), CF(W(cx - 1.8, 3.3, cz + 3.4)) * CF(-0.9, 0, 0) * CFrame.Angles(0, rad(-70), 0) * CF(1.1, 0, 0), AZ, Enum.Material.Metal)
	P(CA, "Franja", V(8.7, 0.7, 7.6), CF(W(cx, 1.3, cz)), AZ, Enum.Material.SmoothPlastic)
	-- techo con alero
	P(CA, "Techo", V(10.4, 0.6, 9.6), CF(W(cx, 7.9, cz + 0.4)), AZ2, Enum.Material.Metal)
	local cartel = P(CA, "Cartel", V(7, 1.4, 0.25), CF(W(cx, 9.0, cz + 4.3)), AZ)
	texto(cartel, Enum.NormalId.Back, "POLICE", C3(255, 255, 255))
	local bal = P(CA, "Baliza", V(0.8, 0.6, 0.8), CF(W(cx + 3.6, 8.5, cz + 3.6)), C3(40, 90, 255), Enum.Material.Neon)
	-- interior oscuro (para que la ventana no se vea vacía)
	P(CA, "Escritorio", V(3.6, 2.6, 1.6), CF(W(cx + 1.6, 1.9, cz + 1.6)), C3(110, 80, 56), Enum.Material.Wood)
	P(CA, "PisoInt", V(7.6, 0.1, 7), CF(W(cx, 0.65, cz)), C3(120, 120, 120), Enum.Material.Concrete)
	-- barrera junto a la caseta (subida, no corta la carretera)
	P(CA, "PosteBarrera", V(0.8, 3.6, 0.8), CF(W(cx + 8, 1.8, -7.8)), C3(240, 240, 240), Enum.Material.Metal)
	for k = 0, 5 do
		local col = (k % 2 == 0) and C3(220, 40, 40) or C3(245, 245, 245)
		P(CA, "Pluma", V(1.4, 0.35, 0.35), CF(W(cx + 8, 3.4, -7.8)) * CFrame.Angles(0, 0, rad(78)) * CF(0.7 + k * 1.4, 0, 0), col)
	end
	-- banca y tacho junto a la caseta
	P(CA, "Banca", V(4, 0.3, 1.2), CF(W(cx - 7.5, 1.3, cz + 2)), C3(120, 84, 54), Enum.Material.Wood)
	for _, dx in ipairs({-1.6, 1.6}) do P(CA, "PataBanca", V(0.3, 1.2, 1), CF(W(cx - 7.5 + dx, 0.6, cz + 2)), C3(60, 60, 64), Enum.Material.Metal) end
	P(CA, "Tacho", V(1.4, 2, 1.4), CF(W(cx + 6, 1.0, cz + 1)), C3(40, 110, 60), Enum.Material.Metal, {Shape = Enum.PartType.Block})
end

-- ================= CONOS =================
local CO = F("Conos")
for i, x in ipairs({8, 12, 16, 20, 24}) do
	local c = M("Cono" .. i, CO)
	P(c, "Base", V(1.4, 0.18, 1.4), CF(W(x, 0.15, 0)), C3(30, 30, 30))
	P(c, "Cuerpo", V(1.6, 0.9, 0.9), CF(W(x, 1.05, 0)) * CFrame.Angles(0, 0, rad(90)), C3(255, 110, 20), Enum.Material.SmoothPlastic, {Shape = CYL})
	P(c, "Banda", V(0.25, 0.75, 0.75), CF(W(x, 1.25, 0)) * CFrame.Angles(0, 0, rad(90)), C3(250, 250, 250), Enum.Material.SmoothPlastic, {Shape = CYL})
	P(c, "Punta", V(0.6, 0.55, 0.55), CF(W(x, 2.1, 0)) * CFrame.Angles(0, 0, rad(90)), C3(255, 110, 20), Enum.Material.SmoothPlastic, {Shape = CYL})
end
-- señal PARE portátil (la pone Chávez)
do
	local x, z = 5.6, -8.4
	P(CO, "PostePare", V(0.25, 4.6, 0.25), CF(W(x, 2.3, z)), C3(200, 200, 200), Enum.Material.Metal)
	local s = P(CO, "Pare", V(0.15, 2.0, 2.0), CF(W(x, 4.9, z)) * CFrame.Angles(0, rad(90), 0) * VERT, C3(210, 30, 30), Enum.Material.SmoothPlastic, {Shape = CYL})
	local t = P(CO, "PareTexto", V(1.8, 0.7, 0.05), CF(W(x, 4.9, z + 0.1)), C3(210, 30, 30))
	texto(t, Enum.NormalId.Back, "STOP", C3(255, 255, 255))
	texto(t, Enum.NormalId.Front, "STOP", C3(255, 255, 255))
	local b = P(CO, "BasePare", V(1.6, 0.3, 1.6), CF(W(x, 0.18, z)), C3(40, 40, 40))
end

-- ================= PATRULLERO (mira +X; asiento del conductor al lado -Z) =================
local PA = M("Patrullero")
do
	local base = CF(W(-12, 0, -10.5))
	local function Q(n, s, off, col, mat, props) return P(PA, n, s, base * off, col, mat, props) end
	local NEG, BLA, VID = C3(22, 24, 30), C3(242, 244, 248), C3(120, 160, 200)
	local b = Q("Base", V(11, 0.5, 5.4), CF(0, 1.0, 0), NEG, Enum.Material.Metal)
	PA.PrimaryPart = b
	-- carrocería: capó y maletera negros, puertas blancas
	Q("Capo", V(3.2, 1.3, 5.4), CF(3.9, 1.9, 0), NEG, Enum.Material.Metal)
	Q("Maletera", V(2.2, 1.3, 5.4), CF(-4.4, 1.9, 0), NEG, Enum.Material.Metal)
	Q("PuertaIzq", V(5.6, 1.3, 0.3), CF(-0.3, 1.9, -2.55), BLA, Enum.Material.Metal)
	Q("PuertaDer", V(5.6, 1.3, 0.3), CF(-0.3, 1.9, 2.55), BLA, Enum.Material.Metal)
	Q("Piso", V(5.6, 0.3, 4.8), CF(-0.3, 1.15, 0), C3(40, 40, 44))
	Q("Paragolpes", V(0.5, 0.7, 5.6), CF(5.6, 1.3, 0), C3(60, 60, 66), Enum.Material.Metal)
	Q("ParagolpesT", V(0.5, 0.7, 5.6), CF(-5.6, 1.3, 0), C3(60, 60, 66), Enum.Material.Metal)
	-- cabina alta (cabe Max sentado con su fedora): pilares, techo, ventanas transparentes (SmoothPlastic, no Glass)
	for _, z in ipairs({-2.45, 2.45}) do
		Q("PilarA", V(0.3, 3.5, 0.3), CF(2.45, 4.15, z) * CFrame.Angles(0, 0, rad(-22)), NEG)
		Q("PilarB", V(0.3, 3.3, 0.3), CF(-0.6, 4.15, z), NEG)
		Q("PilarC", V(0.3, 3.5, 0.3), CF(-3.2, 4.15, z) * CFrame.Angles(0, 0, rad(20)), NEG)
		Q("VentanaLat", V(5.2, 3.0, 0.08), CF(-0.4, 4.1, z), VID, Enum.Material.SmoothPlastic, {Transparency = 0.82})
	end
	Q("Techo", V(5.0, 0.25, 5.1), CF(-0.45, 5.9, 0), BLA, Enum.Material.Metal)
	Q("Parabrisas", V(0.08, 3.5, 4.8), CF(2.45, 4.15, 0) * CFrame.Angles(0, 0, rad(-22)), VID, Enum.Material.SmoothPlastic, {Transparency = 0.86})
	Q("Luneta", V(0.08, 3.5, 4.8), CF(-3.2, 4.15, 0) * CFrame.Angles(0, 0, rad(20)), VID, Enum.Material.SmoothPlastic, {Transparency = 0.8})
	-- asientos y volante
	for _, z in ipairs({-1.2, 1.2}) do
		Q("Asiento", V(1.6, 0.5, 1.7), CF(-0.6, 1.4, z), C3(60, 50, 44), Enum.Material.Fabric)
		Q("Respaldo", V(0.4, 2.4, 1.7), CF(-1.6, 2.75, z) * CFrame.Angles(0, 0, rad(-10)), C3(60, 50, 44), Enum.Material.Fabric)
	end
	Q("Tablero", V(0.9, 0.9, 4.8), CF(1.95, 2.9, 0), C3(36, 36, 40))
	Q("Columna", V(0.9, 0.2, 0.2), CF(1.4, 3.15, -1.2) * CFrame.Angles(0, 0, rad(-35)), C3(30, 30, 30))
	Q("Volante", V(0.15, 1.25, 1.25), CF(1.0, 3.4, -1.2) * CFrame.Angles(0, 0, rad(-25)), C3(30, 30, 30), Enum.Material.SmoothPlastic, {Shape = CYL})
	-- ruedas
	for _, x in ipairs({3.6, -3.6}) do for _, z in ipairs({-2.6, 2.6}) do
		Q("Rueda", V(0.9, 2.0, 2.0), CF(x, 1.0, z) * CFrame.Angles(0, rad(90), 0) * VERT, C3(20, 20, 22), Enum.Material.SmoothPlastic, {Shape = CYL})
		Q("Tapacubo", V(0.95, 1.0, 1.0), CF(x, 1.0, z) * CFrame.Angles(0, rad(90), 0) * VERT, C3(180, 182, 190), Enum.Material.Metal, {Shape = CYL})
	end end
	-- faros
	for _, z in ipairs({-1.9, 1.9}) do
		Q("Faro", V(0.2, 0.45, 1.0), CF(5.55, 2.0, z), C3(255, 250, 220), Enum.Material.Neon)
		Q("Stop", V(0.2, 0.45, 1.0), CF(-5.55, 2.0, z), C3(200, 20, 20), Enum.Material.Neon)
	end
	-- barra de luces
	Q("BarraLuces", V(1.0, 0.3, 3.6), CF(-0.45, 6.17, 0), C3(30, 30, 34))
	local r = Q("LuzRoja", V(0.9, 0.4, 1.6), CF(-0.45, 6.45, -0.9), C3(255, 30, 30), Enum.Material.Neon)
	local a = Q("LuzAzul", V(0.9, 0.4, 1.6), CF(-0.45, 6.45, 0.9), C3(30, 80, 255), Enum.Material.Neon)
	for _, q in ipairs({r, a}) do local l = Instance.new("PointLight") l.Name = "Luz" l.Range = 14 l.Brightness = 2 l.Color = q.Color l.Shadows = false l.Parent = q end
	-- rótulos POLICE en ambas puertas
	for _, z in ipairs({-2.72, 2.72}) do
		local t = Q("Rotulo", V(4.2, 0.9, 0.05), CF(-0.3, 1.95, z), BLA)
		texto(t, z < 0 and Enum.NormalId.Front or Enum.NormalId.Back, "POLICE", C3(20, 40, 110), nil, Enum.Font.GothamBlack)
		local t2 = t
	end
	PA:SetAttribute("CF0", b.CFrame)
	for _, q in ipairs(PA:GetDescendants()) do if q:IsA("BasePart") then q:SetAttribute("REL", b.CFrame:ToObjectSpace(q.CFrame)) end end
end

-- ================= SCOOTER (mira +X; puños a los lados ±Z) =================
local SC = M("Scooter")
do
	local base = CF(W(-0.5, 0, 3.6))
	local function Q(n, s, off, col, mat, props) return P(SC, n, s, base * off, col, mat, props) end
	local MOR, TUR = C3(140, 60, 220), C3(40, 220, 200)
	local d = Q("Deck", V(3.4, 0.28, 1.0), CF(-0.1, 0.62, 0), MOR, Enum.Material.Metal)
	SC.PrimaryPart = d
	Q("Lija", V(3.2, 0.04, 0.85), CF(-0.1, 0.78, 0), C3(30, 30, 34), Enum.Material.Sand)
	Q("Neon", V(3.0, 0.08, 0.9), CF(-0.1, 0.44, 0), TUR, Enum.Material.Neon)
	local glow = Instance.new("PointLight") glow.Name = "Luz" glow.Color = TUR glow.Range = 6 glow.Brightness = 1.2 glow.Shadows = false glow.Parent = SC.Neon
	Q("Llama1", V(0.9, 0.05, 0.05), CF(-0.6, 0.66, -0.52) * CFrame.Angles(0, 0, rad(8)), C3(255, 140, 30), Enum.Material.Neon)
	Q("Llama2", V(0.9, 0.05, 0.05), CF(-0.6, 0.66, 0.52) * CFrame.Angles(0, 0, rad(8)), C3(255, 140, 30), Enum.Material.Neon)
	Q("RuedaD", V(0.4, 1.0, 1.0), CF(1.8, 0.5, 0) * CFrame.Angles(0, rad(90), 0) * VERT, C3(25, 25, 25), Enum.Material.SmoothPlastic, {Shape = CYL})
	Q("RuedaT", V(0.4, 1.0, 1.0), CF(-1.9, 0.5, 0) * CFrame.Angles(0, rad(90), 0) * VERT, C3(25, 25, 25), Enum.Material.SmoothPlastic, {Shape = CYL})
	Q("LlantaD", V(0.42, 0.55, 0.55), CF(1.8, 0.5, 0) * CFrame.Angles(0, rad(90), 0) * VERT, TUR, Enum.Material.Neon, {Shape = CYL})
	Q("LlantaT", V(0.42, 0.55, 0.55), CF(-1.9, 0.5, 0) * CFrame.Angles(0, rad(90), 0) * VERT, TUR, Enum.Material.Neon, {Shape = CYL})
	Q("Horquilla", V(0.25, 1.0, 0.25), CF(1.75, 0.95, 0) * CFrame.Angles(0, 0, rad(10)), C3(200, 200, 210), Enum.Material.Metal)
	Q("Barra", V(0.3, 3.0, 0.3), CF(1.48, 2.3, 0) * CFrame.Angles(0, 0, rad(10)), MOR, Enum.Material.Metal)
	Q("Manubrio", V(0.25, 0.25, 2.2), CF(1.22, 3.8, 0), C3(200, 200, 210), Enum.Material.Metal)
	Q("PunoI", V(0.32, 0.32, 0.55), CF(1.22, 3.8, -1.05), C3(30, 30, 30), Enum.Material.Rubber)
	Q("PunoD", V(0.32, 0.32, 0.55), CF(1.22, 3.8, 1.05), C3(30, 30, 30), Enum.Material.Rubber)
	Q("Faro", V(0.15, 0.35, 0.35), CF(1.45, 3.4, 0), C3(255, 250, 220), Enum.Material.Neon)
	Q("Pata", V(0.12, 0.9, 0.12), CF(-0.6, 0.35, 0.45) * CFrame.Angles(rad(30), 0, 0), C3(160, 160, 170), Enum.Material.Metal, {Transparency = 1})
	SC:SetAttribute("CF0", d.CFrame)
	for _, q in ipairs(SC:GetDescendants()) do if q:IsA("BasePart") then q:SetAttribute("REL", d.CFrame:ToObjectSpace(q.CFrame)) end end
end

-- ================= PROPS de mano =================
local PR = F("Props")
local FUERA = CF(0, -300, 0)
do
	-- teléfono de Max (pantalla hacia su cara: cara Back del part)
	local t = P(PR, "Telefono", V(0.5, 0.95, 0.08), FUERA, C3(20, 20, 24), Enum.Material.SmoothPlastic)
	local sg = Instance.new("SurfaceGui") sg.Name = "Pantalla" sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(100, 190) sg.LightInfluence = 0 sg.Brightness = 1.6 sg.Parent = t
	local fondo = Instance.new("Frame") fondo.Size = UDim2.fromScale(1, 1) fondo.BackgroundColor3 = C3(30, 30, 50) fondo.Parent = sg
	local live = Instance.new("TextLabel") live.Name = "Live" live.Size = UDim2.fromScale(0.9, 0.2) live.Position = UDim2.fromScale(0.05, 0.05) live.BackgroundColor3 = C3(230, 30, 40)
	live.Text = "● LIVE  1" live.TextColor3 = C3(255, 255, 255) live.Font = Enum.Font.GothamBlack live.TextScaled = true live.Parent = fondo
	local inv = Instance.new("TextLabel") inv.Name = "Inventario" inv.Size = UDim2.fromScale(0.9, 0.4) inv.Position = UDim2.fromScale(0.05, 0.4) inv.BackgroundTransparency = 1
	inv.Text = "100 R$" inv.TextColor3 = C3(120, 255, 140) inv.Font = Enum.Font.GothamBlack inv.TextScaled = true inv.Visible = false inv.Parent = fondo
	-- camarita trasera (lado que mira a los policías)
	P(PR, "Lente", V(0.14, 0.14, 0.04), FUERA, C3(10, 10, 12), Enum.Material.Glass)
	-- libreta de Chávez y su rollo de papel
	P(PR, "Libreta", V(0.75, 0.95, 0.14), FUERA, C3(40, 60, 120), Enum.Material.SmoothPlastic)
	P(PR, "Hoja", V(0.68, 0.88, 0.02), FUERA, C3(250, 250, 240))
	P(PR, "Rollo", V(0.66, 1, 0.02), FUERA, C3(252, 252, 246))
	P(PR, "Lapiz", V(0.09, 0.8, 0.09), FUERA, C3(250, 200, 40))
	-- POS de Ramos
	local pos = P(PR, "POS", V(0.62, 1.05, 0.3), FUERA, C3(46, 48, 56), Enum.Material.SmoothPlastic)
	local ps = P(PR, "PantallaPOS", V(0.5, 0.42, 0.04), FUERA, C3(60, 220, 120), Enum.Material.Neon)
	local sg2 = Instance.new("SurfaceGui") sg2.Name = "Texto" sg2.Face = Enum.NormalId.Front sg2.CanvasSize = Vector2.new(120, 100) sg2.LightInfluence = 0 sg2.Parent = ps
	local l2 = Instance.new("TextLabel") l2.Size = UDim2.fromScale(1, 1) l2.BackgroundTransparency = 1 l2.Text = "250 R$" l2.TextColor3 = C3(10, 40, 20) l2.Font = Enum.Font.GothamBlack l2.TextScaled = true l2.Parent = sg2
	P(PR, "Teclas", V(0.5, 0.42, 0.04), FUERA, C3(200, 200, 205))
	P(PR, "Ticket", V(0.36, 0.5, 0.02), FUERA, C3(250, 250, 244))
end

S.Parent = workspace
print("SetCoima ok")
return true
]=====])
mk("ModuleScript", "Escena", [=====[-- Escena del short "When the police ask for Robux" (ModuleScript ReplicatedStorage/ShortCoima/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas, sin física), igual que en "Everybody goes out partying".
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminación.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-1500, 400, 1500)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 61.8
local SET = workspace:WaitForChild("SetCoima")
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

-- ================= suelo por raycast (con caché) =================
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

-- ================= rig cinemático =================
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
	for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	return mn
end
local PIES = {"Suela", "V_Pie"}

-- ================= poses =================
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end
local function flexion(k) return {LeftHip = vv(55 * k), RightHip = vv(55 * k), LeftKnee = vv(-90 * k), RightKnee = vv(-90 * k), LeftAnkle = vv(35 * k), RightAnkle = vv(35 * k), Waist = vv(-14 * k)} end

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}
local NOMBRES = {"Max", "Chavez", "Ramos"}

-- ================= marcas (local) =================
local M0 = W(0.2, 0, 1.25)         -- Max de pie frente a los policías (mira -Z)
local DM = V(-0.08, 0, -1)
local C0 = W(3.4, 0, -1.4)        -- Chávez da la señal de alto (mira -X, hacia Max que llega)
local C1 = W(-2.4, 0, -3.2)       -- Chávez frente a Max
local R0 = W(12.6, 0, -10.1)      -- Ramos en la puerta de la caseta
local R1 = W(3.4, 0, -3.0)        -- Ramos frente a Max
local R2 = W(2.6, 0, -1.9)       -- Ramos se acerca (la coima)
local function dirA(a, b) return plano(b - a).Unit end
local SCOOT0 = W(-0.5, 0, 3.6)    -- scooter parado
-- recorrido del scooter con Max: velocidad 11 hasta 4.9 y frena hasta 6.2
local function xScooter(t)
	if t < 4.9 then return -7.65 - 11 * (4.9 - t) end
	if t < 6.2 then local s = t - 4.9 return -7.65 + 11 * s - 0.5 * (11 / 1.3) * s * s end
	if t < 50.9 then return -0.5 end
	local s = t - 50.9 return -0.5 + 0.5 * 7 * s * s
end
E.xScooter = xScooter
-- patrullero: arranca en 55.6 y se incorpora al carril norte
local AUTO_T = 55.6
local function autoCF(t)
	local s = math.max(0, t - AUTO_T)
	local d = 0.5 * 3.2 * s * s
	local x = -12 + d
	local k = math.clamp((d - 4) / 20, 0, 1)
	local z = -10.5 + 7 * suave(k)
	local dk = (k > 0 and k < 1) and (7 * 6 * k * (1 - k) / 20) or 0
	local yaw = math.atan2(-dk, 1)
	return CF(W(x, 0, z)) * CFrame.Angles(0, yaw, 0)
end
E.autoCF = autoCF

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Max", 0.30, "98797687216985184487455310000000697147876427418469797765735648732122000000795961495699764363"},
	{"Chavez", 6.30, "16977945069743774511973532100000022644787887221"},
	{"Max", 8.80, "799302898653"},
	{"Ramos", 9.60, "7737999965857505957961038623625611431100000496781487861498418748763330663121"},
	{"Chavez", 14.00, "89934899884236761666341053200000058856089606741029869688863539946532055211"},
	{"Chavez", 17.90, "5998615655200000069874594624866168413744840120000007797651985087644864615964430221"},
	{"Ramos", 22.20, "8777787664100000077796878089947676411000000855895385478319965077402892148895283557554211"},
	{"Ramos", 26.75, "779119678459489216218610168531175232"},
	{"Max", 28.70, "49979850889988896782675204986432242"},
	{"Ramos", 30.55, "89782855845599753218735322"},
	{"Max", 32.20, "469897109787762237654321"},
	{"Ramos", 33.50, "589965795498678477303532"},
	{"Max", 34.85, "9418659789556896658663573333321"},
	{"Ramos", 36.60, "9972783148872243330000006049747765621976743431"},
	{"Max", 39.00, "6966127779962239621453200000158979569735977774172354553211"},
	{"Ramos", 42.00, "5797511000001799198356987756789845376622221"},
	{"Max", 51.00, "46976439302854535125322"},
	{"Max", 55.60, "3869821787733310000000169696147647876543253"},
	{"Max", 57.95, "779983685995917628758640188654211"},
	{"Max", 59.75, "38660177759519449673994477542332"},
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
	for x = rango.x0 or -40, rango.x1 or 180, 15 do for z = -75, 75, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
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

-- ================= props =================
local function scooterCF(t)
	local x = xScooter(t)
	local cf = CF(W(x, 0, SCOOT0.Z - O.Z))
	-- parado con la pata: se inclina un poco hacia +Z
	local inc = (t >= 7.0 and t < 50.9) and u(t, 7.0, 7.4) * (1 - u(t, 50.5, 50.9)) or 0
	return cf * CFrame.Angles(rad(6 * inc), 0, 0)
end
E.scooterCF = scooterCF
local DECK_Y = 0.78 -- altura de la lija sobre el suelo

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresCoima") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresCoima" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortCoima"):WaitForChild("Reparto")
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
	local function cf0(p) return p:GetAttribute("CF0") or p.CFrame end
	-- modelos del set que se mueven
	P.scooter = {} for _, q in ipairs(SET.Scooter:GetDescendants()) do if q:IsA("BasePart") then table.insert(P.scooter, {q, q:GetAttribute("REL")}) end end
	P.auto = {} for _, q in ipairs(SET.Patrullero:GetDescendants()) do if q:IsA("BasePart") then table.insert(P.auto, {q, q:GetAttribute("REL")}) end end
	P.luzR, P.luzA = SET.Patrullero.LuzRoja, SET.Patrullero.LuzAzul
	P.baliza = SET.Caseta.Baliza
	local PR = SET.Props
	P.tel, P.lente = PR.Telefono, PR.Lente
	P.libreta, P.hoja, P.rollo, P.lapiz = PR.Libreta, PR.Hoja, PR.Rollo, PR.Lapiz
	P.pos, P.posPant, P.teclas, P.ticket = PR.POS, PR.PantallaPOS, PR.Teclas, PR.Ticket
	E.focos.Scooter = function() return scooterCF(E._t or 0).Position + V(0.6, 1.4, 0) end
	E.focos.Rueda = function() return scooterCF(E._t or 0) * V(-0.6, 0.6, 0) end
	E.focos.POS = function() return P.pos.Position end
	E.focos.Telefono = function() return P.tel.Position end
	E.focos.Libreta = function() return P.libreta.Position end
	E.focos.Auto = function() return (autoCF(E._t or 0) * CF(0, 3.2, 0)).Position end
	E.calibrar()
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Ch, Ra = A.Max, A.Chavez, A.Ramos
	-- Max en el scooter (mira +X): mano derecha en el puño, izquierda con el teléfono (selfie)
	do
		local sc = CF(SCOOT0)
		local r = raizDe(Mx, SCOOT0 + V(-0.45, 0, 0), V(1, 0, 0), O.Y + DECK_Y)
		local base = {Waist = vv(-4), LeftHip = vv(-6), RightHip = vv(8), LeftKnee = vv(-10), RightKnee = vv(-14)}
		cal.RIDE_BASE = base
		local puno = (sc * CF(1.22, 3.8, 1.05)).Position
		local c = Mx.fk(r, base)
		local cab = c[Mx.m.Head]
		cal.RIDE = suma(suma(base, alcanzar(Mx, r, base, "Right", puno + V(-0.05, 0.12, 0))), alcanzar(Mx, r, base, "Left", (cab * CF(-0.75, -0.05, -1.75)).Position))
		cal.RIDE_MIRA_C = cabeza(Mx, r, cal.RIDE, C0 + V(0, 4.5, 0))
	end
	-- Max de pie frente a los policías
	do
		local r = raizDe(Mx, M0, DM)
		local c = Mx.fk(r, {})
		local cab = c[Mx.m.Head]
		cal.TEL = alcanzar(Mx, r, {}, "Left", (cab * CF(-0.75, -1.55, -1.25)).Position)           -- teléfono filmando
		cal.TEL_MIRA = alcanzar(Mx, r, {}, "Left", (cab * CF(-0.35, -0.9, -1.35)).Position)       -- teléfono para mirarlo
		cal.MIRA_TEL = cabeza(Mx, r, cal.TEL_MIRA, (cab * CF(-0.35, -0.9, -1.35)).Position)
		local D = Mx.m.V_Torso.Size.Z
		local ut = c[Mx.m.UpperTorso]
		cal.BOLSI = suma(alcanzar(Mx, r, {}, "Left", (ut * CF(-0.6, -0.7, -D / 2 - 0.2)).Position, {x0 = -60, x1 = 90}), alcanzar(Mx, r, {}, "Right", (ut * CF(0.6, -0.7, -D / 2 - 0.2)).Position, {x0 = -60, x1 = 90}))
		cal.FEDORA = alcanzar(Mx, r, {}, "Right", (cab * CF(0.7, 0.85, -0.55)).Position)
		cal.CALMA = alcanzar(Mx, r, {}, "Right", (cab * CF(0.7, -1.2, -1.6)).Position)
		cal.SENALA_POS = alcanzar(Mx, r, {}, "Right", M0:Lerp(R2, 0.3) + V(0, 3.1, 0))
		cal.MIRA_C = cabeza(Mx, r, {}, C1 + V(0, 4.6, 0))
		cal.MIRA_R = cabeza(Mx, r, {}, R1 + V(0, 4.5, 0))
		cal.MIRA_R2 = cabeza(Mx, r, {}, R2 + V(0, 4.4, 0))
		cal.MIRA_ATRAS = {Neck = vv(-4, -70), Waist = vv(0, -25)}
		cal.MANO_ARRIBA = alcanzar(Mx, r, {}, "Right", (cab * CF(1.0, 0.1, -1.0)).Position)
	end
	-- Chávez: alto, libreta, escribir, señalar
	do
		local r = raizDe(Ch, C0, V(-1, 0, 0.1))
		local c = Ch.fk(r, {})
		local cab = c[Ch.m.Head]
		cal.ALTO = alcanzar(Ch, r, {}, "Right", (cab * CF(0.55, 0.85, -1.25)).Position)
		local r1 = raizDe(Ch, C1, dirA(C1, M0))
		local c1 = Ch.fk(r1, {})
		local cab1 = c1[Ch.m.Head]
		cal.LIB_POS = r1:ToObjectSpace(cab1 * CF(-0.25, -2.0, -1.05))
		cal.LIBRETA = alcanzar(Ch, r1, {}, "Left", (cab1 * CF(-0.3, -2.05, -1.0)).Position)
		cal.ESCRIBE = alcanzar(Ch, r1, {}, "Right", (cab1 * CF(-0.05, -1.95, -1.1)).Position)
		cal.SENALA_SC = alcanzar(Ch, r1, {}, "Right", SCOOT0 + V(0, 1.5, 0))
		cal.CH_MIRA_M = cabeza(Ch, r1, {}, M0 + V(0, 4.6, 0))
		cal.CH_MIRA_LIB = {Neck = vv(-22, 0)}
	end
	-- Ramos: hablar, POS, señalar la fedora, taparse la cara
	do
		local r = raizDe(Ra, R1, dirA(R1, M0))
		local c = Ra.fk(r, {})
		local cab = c[Ra.m.Head]
		cal.RA_ABRE = alcanzar(Ra, r, {}, "Left", (cab * CF(-1.1, -1.4, -1.0)).Position)
		cal.RA_SENALA_SOMB = alcanzar(Ra, r, {}, "Left", R1 + V(0, 4.4, 0) + ((M0 + V(0, 5.6, 0)) - (R1 + V(0, 4.4, 0))).Unit * 2.3)
		cal.RA_TAPA = alcanzar(Ra, r, {}, "Left", (cab * CF(0.05, 0.05, -0.75)).Position)
		cal.RA_SENALA_TEL = alcanzar(Ra, r, {}, "Left", R1 + V(0, 3.2, 0) + ((M0 + V(-0.5, 2.6, -1.0)) - (R1 + V(0, 3.2, 0))).Unit * 2.0)
		local r2 = raizDe(Ra, R2, dirA(R2, M0))
		local base2 = {Waist = vv(-12), Neck = vv(8)}
		local c2 = Ra.fk(r2, base2)
		local cab2 = c2[Ra.m.Head]
		cal.RA_INCLINA = base2
		cal.POS_MANO = suma(base2, alcanzar(Ra, r2, base2, "Right", (cab2 * CF(0.2, -1.6, -1.15)).Position))
		cal.POS_REL = r2:ToObjectSpace(cab2 * CF(0.2, -1.6, -1.15))
		cal.RA_MIRA_M = cabeza(Ra, r, {}, M0 + V(0, 4.6, 0))
	end
	-- en el scooter huyendo: Chávez adelante (puños), Ramos atrás (manos en los hombros de Chávez)
	do
		local sc = CF(SCOOT0)
		local rc = raizDe(Ch, SCOOT0 + V(0.45, 0, 0), V(1, 0, 0), O.Y + DECK_Y)
		local basec = {Waist = vv(-8), LeftKnee = vv(-12), RightKnee = vv(-12), LeftHip = vv(6), RightHip = vv(6)}
		cal.HUYE_C = suma(suma(basec, alcanzar(Ch, rc, basec, "Right", (sc * CF(1.22, 3.92, 1.05)).Position)), alcanzar(Ch, rc, basec, "Left", (sc * CF(1.22, 3.92, -1.05)).Position))
		cal.HUYE_C_ROOT = sc:ToObjectSpace((plantar(Ch, SCOOT0 + V(0.45, 0, 0), V(1, 0, 0), cal.HUYE_C, nil, O.Y + DECK_Y)))
		local cc = Ch.fk(sc * cal.HUYE_C_ROOT, cal.HUYE_C)
		local ut = cc[Ch.m.UpperTorso]
		local rr = raizDe(Ra, SCOOT0 + V(-1.45, 0, 0), V(1, 0, 0), O.Y + DECK_Y)
		local baser = {Waist = vv(-6), LeftKnee = vv(-8), RightKnee = vv(-8)}
		cal.HUYE_R = suma(suma(baser, alcanzar(Ra, rr, baser, "Right", (ut * CF(0.8, 0.6, 0.85)).Position)), alcanzar(Ra, rr, baser, "Left", (ut * CF(-0.8, 0.6, 0.85)).Position))
		cal.HUYE_R_ROOT = sc:ToObjectSpace((plantar(Ra, SCOOT0 + V(-1.45, 0, 0), V(1, 0, 0), cal.HUYE_R, nil, O.Y + DECK_Y)))
	end
	-- Max sentado al volante del patrullero (pose relativa al auto)
	do
		local car = autoCF(0)
		local seat = car * CF(-0.6, 1.65, -1.2)
		local ang = {LeftHip = vv(84, 0, -4), RightHip = vv(84, 0, 4), LeftKnee = vv(-78), RightKnee = vv(-78), LeftAnkle = vv(-6), RightAnkle = vv(-6), Waist = vv(4)}
		local root = mira(seat.Position, V(1, 0, 0)) * CF(0, Mx.alt, 0)
		local c = Mx.fk(root, ang)
		local mn = minY(Mx, c, {"V_Muslo", "Faldon", "FaldonBorde"})
		-- el muslo se apoya en el asiento; la cadera se corre hacia atrás hasta el respaldo
		root = root + V(0, seat.Position.Y + 0.02 - mn, 0) + V(0.15, 0, 0)
		local vol = car * CF(1.0, 3.4, -1.2) * CFrame.Angles(0, 0, rad(-25))
		local ang2 = suma(suma(ang, alcanzar(Mx, root, ang, "Left", (vol * CF(0, 0.15, -0.55)).Position)), alcanzar(Mx, root, ang, "Right", (vol * CF(0, 0.15, 0.55)).Position))
		cal.SENTADO = ang2
		cal.SENTADO_REL = car:ToObjectSpace(root)
		cal.SENT_MIRA_CAM = cabeza(Mx, root, ang2, (car * CF(1.3, 4.3, 1.0)).Position)
		cal.SENT_MIRA_FRENTE = {Neck = vv(-4, 0)}
	end
	print("CAL listo")
end

-- ================= MAX =================
local function fMax(t)
	local ang = respirar(t, 0)
	local ex = {}
	local root, c
	if t < 6.5 then
		-- en el scooter
		local sc = scooterCF(t)
		local p = sc * V(-0.45, 0, 0)
		ang = suma(ang, cal.RIDE)
		-- frena: se echa atrás; después mira a Chávez
		ang = suma(ang, {Waist = vv(-8 * ven(t, 4.9, 5.3, 5.9, 6.3))})
		ang = hacia(ang, suma(cal.RIDE, cal.RIDE_MIRA_C), u(t, 5.0, 5.5))
		root, c = plantar(A.Max, V(p.X, 0, p.Z), V(1, 0, 0), ang, nil, O.Y + DECK_Y)
		ex.tel = "selfie"
		ex.viento = (t < 5.2) and 1 or 0.3
	elseif t < 55.3 then
		-- se baja (6.5-7.3) y queda frente a los policías
		local p, d = M0, DM
		local fy
		if t < 6.85 then
			-- saltito hacia -Z para bajarse del scooter
			local k = u(t, 6.5, 6.85)
			p = (SCOOT0 + V(-0.45, 0, 0)):Lerp(W(-1.2, 0, 1.9), k)
			fy = O.Y + DECK_Y * (1 - k) + 0.9 * math.sin(math.pi * k) + 0.06 * k
			d = dlerp(V(1, 0, 0), V(-0.3, 0, -1), u(k, 0.6, 1))
			ang = suma(ang, flexion(0.35 * math.sin(math.pi * k)))
		elseif t < 7.45 then
			local q, dd, cam = andar({W(-1.2, 0, 1.9), M0}, 6.85, 7.45, t, 0.6)
			p = q d = dlerp(V(-0.3, 0, -1), DM, u(t, 6.85, 7.4))
			ang = suma(ang, cam)
		end
		local base = hacia(ang, cal.TEL, u(t, 6.6, 7.2))
		ang = base
		-- mira a quien habla
		local mira = cal.MIRA_C
		if t >= 9.4 and t < 14.0 then mira = cal.MIRA_R end
		if t >= 22.2 and t < 33.4 then mira = cal.MIRA_R2 end
		if t >= 33.4 and t < 44.1 then mira = cal.MIRA_R end
		if t >= 44.1 and t < 50.0 then mira = cal.MIRA_C end
		ang = suma(ang, mira)
		-- "¿Mi qué?": cabeza ladeada
		ang = suma(ang, {Neck = vv(0, 0, 10 * ven(t, 8.8, 9.0, 9.4, 9.7))})
		-- busca en los bolsillos (13.3-14.5)
		local kb = ven(t, 13.3, 13.6, 14.3, 14.6)
		if kb > 0 then
			ang = hacia(ang, cal.BOLSI, kb)
			ang = suma(ang, {LeftElbow = vv(8 * math.sin(t * 20) * kb), RightElbow = vv(8 * math.sin(t * 20 + 1) * kb), Neck = vv(-18 * kb)})
		end
		-- "multa": se echa atrás
		ang = suma(ang, {Waist = vv(-5 * ven(t, 18.5, 18.8, 20.0, 20.5))})
		-- "¿Tienen POS para coimas?": señala el POS
		ang = suma(ang, {Neck = vv(-4, 0, -8 * ven(t, 28.6, 28.9, 30.1, 30.4))})
		-- mira el teléfono (inventario 31.9-33.3)
		local kt = ven(t, 31.7, 32.0, 33.2, 33.5)
		ang = hacia(ang, suma(cal.TEL_MIRA, cal.MIRA_TEL), kt)
		-- "La fedora no se negocia": se agarra el ala
		local kf = ven(t, 34.7, 35.0, 36.2, 36.6)
		ang = hacia(ang, cal.FEDORA, kf)
		ang = suma(ang, {Waist = vv(-6 * kf)})
		-- "Tranquilo, jefe": mano en calma, sube y baja
		local kc = ven(t, 38.9, 39.2, 40.6, 41.0)
		ang = hacia(ang, cal.CALMA, kc)
		ang = suma(ang, {RightElbow = vv(8 * math.sin(t * 7) * kc)})
		-- alerta de donación (44.4): mira el teléfono, sorprendido
		local ka = ven(t, 44.4, 44.7, 46.4, 46.8)
		ang = hacia(ang, suma(cal.TEL_MIRA, cal.MIRA_TEL), ka)
		-- se van corriendo: mira atrás (50.0-52.4)
		if t >= 50.0 then
			local km = u(t, 50.0, 50.35) * (1 - u(t, 52.3, 52.7))
			ang = hacia(ang, suma(ang, cal.MIRA_ATRAS), km)
			ang = hacia(ang, cal.MANO_ARRIBA, ven(t, 51.0, 51.25, 51.9, 52.2))
		end
		-- segunda alerta (52.5-55.2)
		ang = hacia(ang, suma(cal.TEL_MIRA, cal.MIRA_TEL), ven(t, 52.5, 52.8, 55.0, 55.3))
		root, c = plantar(A.Max, p, d, ang, nil, fy)
		ex.tel = "mano"
		ex.inventario = kt > 0.3
	else
		-- al volante
		local car = autoCF(t)
		root = car * cal.SENTADO_REL
		ang = suma(cal.SENTADO, respirar(t, 0))
		ang = hacia(ang, suma(cal.SENTADO, cal.SENT_MIRA_CAM), u(t, 57.75, 58.1))
		c = A.Max.fk(root, ang)
		ex.sentado = true
		ex.viento = 0
	end
	return root, c, ex
end

-- ================= CHÁVEZ =================
local function fChavez(t)
	local ang = respirar(t, 1.1)
	local ex = {}
	local p, d = C1, dirA(C1, M0)
	if t < 50.0 then
		if t < 5.6 then
			p, d = C0, V(-1, 0, 0.1)
			ang = hacia(ang, cal.ALTO, u(t, 4.3, 4.6) * (1 - u(t, 5.4, 5.7)))
		elseif t < 6.9 then
			local q, dd, cam = andar({C0, C0 + V(-2.6, 0, -0.4), C1}, 5.6, 6.9, t, 0.9)
			p = q d = dlerp(dd, dirA(C1, M0), u(t, 6.4, 6.9))
			ang = suma(ang, cam)
		end
		ang = hacia(ang, cal.LIBRETA, u(t, 5.7, 6.4))
		ang = suma(ang, cal.CH_MIRA_M)
		-- "Su SOAR": asiente
		ang = suma(ang, {Neck = vv(-7 * ven(t, 8.0, 8.15, 8.3, 8.5))})
		-- escribe la multa (14.9-17.7): mira la libreta
		local ke = ven(t, 14.8, 15.1, 17.5, 17.8)
		ang = hacia(ang, cal.ESCRIBE, ke)
		ang = suma(ang, {RightElbow = vv(6 * math.sin(t * 24) * ke), RightShoulder = vv(0, 0, 3 * math.sin(t * 17) * ke)})
		ang = hacia(ang, suma(ang, cal.CH_MIRA_LIB), ke)
		-- "al depósito": señala el scooter
		ang = hacia(ang, cal.SENALA_SC, ven(t, 20.5, 20.8, 21.7, 22.1))
		-- asiente con Ramos
		ang = suma(ang, {Neck = vv(-6 * (ven(t, 25.8, 25.95, 26.1, 26.3) + ven(t, 31.0, 31.15, 31.3, 31.5)))})
		-- "Chávez." (46.6): se pone firme; "Ahora." (49.6): suelta la libreta
		local kf = u(t, 46.6, 46.8)
		ang = suma(ang, {Waist = vv(5 * kf), Neck = vv(6 * kf)})
		ang = hacia(ang, {LeftShoulder = V(), LeftElbow = vv(10)}, u(t, 49.6, 49.8))
		ex.lib = (t < 6.0) and "nada" or ((t < 49.62) and "mano" or "cae")
		if t >= 48.3 then ang = suma(ang, {LeftShoulder = vv(0, 0, 1.5 * math.sin(t * 50)), RightShoulder = vv(0, 0, 1.5 * math.sin(t * 47))}) end -- tiembla
		local root, c = plantar(A.Chavez, p, d, ang)
		return root, c, ex
	end
	if t < 50.9 then return nil, nil, {lib = "cae"} end
	-- huyen en el scooter
	local root = scooterCF(t) * cal.HUYE_C_ROOT
	ang = suma(cal.HUYE_C, respirar(t, 1.1))
	ex.lib = "cae"
	return root, A.Chavez.fk(root, ang), ex
end

-- ================= RAMOS =================
local function fRamos(t)
	local ang = respirar(t, 2.3)
	local ex = {}
	local p, d = R1, dirA(R1, M0)
	if t < 50.0 then
		if t < 6.4 then p, d = R0, V(-0.3, 0, 1)
			ang = suma(ang, {Neck = vv(0, -20 * u(t, 4.3, 4.8))})
		elseif t < 9.4 then
			local q, dd, cam = andar({R0, W(8.6, 0, -5.0), R1}, 6.4, 9.4, t, 1)
			p = q d = dlerp(dd, dirA(R1, M0), u(t, 9.0, 9.4))
			ang = suma(ang, cam)
		end
		if t >= 9.0 then ang = suma(ang, cal.RA_MIRA_M) end
		-- explica (9.6-13.4): mano abierta
		ang = hacia(ang, cal.RA_ABRE, ven(t, 9.7, 10.0, 12.9, 13.3))
		ang = suma(ang, {LeftElbow = vv(10 * math.sin(t * 6) * ven(t, 9.7, 10.0, 12.9, 13.3))})
		-- mira a ambos lados (21.9-22.7)
		ang = suma(ang, {Neck = vv(0, 38 * math.sin((t - 21.9) * math.pi * 2.5) * ven(t, 21.9, 22.05, 22.6, 22.75))})
		-- se acerca e inclina (22.7-23.3) y vuelve (35.4-35.9)
		local kc = u(t, 22.7, 23.3) * (1 - u(t, 32.9, 33.4))
		if kc > 0 then
			p = R1:Lerp(R2, kc) d = dirA(p, M0)
			ang = suma(ang, {Waist = vv(-12 * kc), Neck = vv(8 * kc)})
			if (t > 22.7 and t < 23.3) or (t > 32.9 and t < 33.4) then ang = suma(ang, caminar((t - 22.7) * 10, 0.4)) end
		end
		-- POS (24.9-31.9)
		local kp = u(t, 24.8, 25.3) * (1 - u(t, 33.2, 33.6))
		ang = hacia(ang, cal.POS_MANO, kp)
		ex.pos = (t >= 24.95 and t < 33.4) and "mano" or ((t >= 33.4 and t < 49.62) and "funda" or "nada")
		if t >= 49.62 then ex.pos = "cae" end
		-- señala la fedora (33.5-34.8)
		ang = hacia(ang, cal.RA_SENALA_SOMB, ven(t, 33.5, 33.8, 34.6, 34.9))
		-- ve la cámara y se tapa la cara (36.6-38.9)
		ang = hacia(ang, cal.RA_SENALA_TEL, ven(t, 36.6, 36.8, 37.2, 37.4))
		ang = hacia(ang, cal.RA_TAPA, ven(t, 37.3, 37.6, 38.8, 39.2))
		-- "Ah. Una persona no es nadie": se relaja, hombros
		ang = suma(ang, {LeftShoulder = vv(0, 0, -8 * ven(t, 42.0, 42.2, 42.5, 42.8)), RightShoulder = vv(0, 0, 8 * ven(t, 42.0, 42.2, 42.5, 42.8))})
		-- "Ramos." (47.46): se pone firme
		local kf = u(t, 47.46, 47.66)
		ang = suma(ang, {Waist = vv(6 * kf), Neck = vv(5 * kf)})
		if t >= 48.3 then ang = suma(ang, {LeftShoulder = vv(0, 0, 1.5 * math.sin(t * 46)), RightShoulder = vv(0, 0, 1.5 * math.sin(t * 52))}) end
		local root, c = plantar(A.Ramos, p, d, ang)
		return root, c, ex
	end
	if t < 50.9 then return nil, nil, {pos = "cae"} end
	local root = scooterCF(t) * cal.HUYE_R_ROOT
	ang = suma(cal.HUYE_R, respirar(t, 2.3))
	return root, A.Ramos.fk(root, ang), {pos = "cae"}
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
	-- MAX
	local rM, cM, exM = fMax(t)
	ropa(cM, t, exM.viento or 0)
	A.Max.poner(cM)
	-- POLICÍAS
	local rC, cC, exC = fChavez(t)
	A.Chavez.poner(cC)
	local rR, cR, exR = fRamos(t)
	A.Ramos.poner(cR)
	-- SCOOTER
	local sc = scooterCF(t)
	local giro = CFrame.Angles(0, 0, 0)
	local lst, cfl = {}, {}
	for i, x in ipairs(P.scooter) do lst[i] = x[1] cfl[i] = sc * CF(0, 0.62, 0) * CF(0, -0.62, 0) * (CF(-0.1, 0.62, 0) * x[2]) end
	workspace:BulkMoveTo(lst, cfl, Enum.BulkMoveMode.FireCFrameChanged)
	-- PATRULLERO
	local car = autoCF(t)
	local lst2, cfl2 = {}, {}
	for i, x in ipairs(P.auto) do lst2[i] = x[1] cfl2[i] = car * CF(0, 1, 0) * x[2] end
	workspace:BulkMoveTo(lst2, cfl2, Enum.BulkMoveMode.FireCFrameChanged)
	-- luces que destellan (rojo/azul alternado)
	local fase = (t * 3.2) % 1
	local rojo = fase < 0.5
	P.luzR.Color = rojo and C3(255, 40, 40) or C3(90, 20, 20) P.luzR.Luz.Brightness = rojo and 3 or 0
	P.luzA.Color = rojo and C3(20, 30, 90) or C3(40, 90, 255) P.luzA.Luz.Brightness = rojo and 0 or 3
	P.baliza.Color = (((t * 1.6) % 1) < 0.5) and C3(40, 90, 255) or C3(20, 30, 70)
	-- TELÉFONO de Max (pantalla hacia su cara)
	if exM.tel then
		local mano = cM[A.Max.m.LeftHand]
		local cab = cM[A.Max.m.Head].Position
		local pos = (mano * CF(0, -0.35, 0)).Position
		local cf = CFrame.lookAt(pos, cab)
		P.tel.CFrame = cf
		P.lente.CFrame = cf * CF(0.12, 0.3, 0.06)
	else P.tel.CFrame = FUERA P.lente.CFrame = FUERA end
	local pan = P.tel.Pantalla.Frame
	pan.Inventario.Visible = exM.inventario and true or false
	-- LIBRETA, HOJA, ROLLO, LÁPIZ (Chávez)
	local suelo = O.Y + 0.08
	if exC.lib == "mano" and cC then
		local rootC = cC[A.Chavez.root]
		local lib = rootC * cal.LIB_POS * CFrame.Angles(rad(-55), 0, 0)
		P.libreta.CFrame = lib P.hoja.CFrame = lib * CF(0, 0, -0.08)
		P._libCF = lib
		local mano = cC[A.Chavez.m.RightHand]
		P.lapiz.CFrame = mano * CF(0, -0.45, 0) * CFrame.Angles(rad(-30), 0, 0)
		-- el rollo de la multa se desenrolla hasta el piso (16.3-17.4) y se rompe (21.9)
		local k = lin(t, 16.3, 17.4)
		if k > 0 and t < 21.9 then
			local top = (lib * CF(0, -0.47, -0.08)).Position
			local L = math.max(0.05, (top.Y - suelo) * k)
			P.rollo.Size = V(0.62, L, 0.02)
			P.rollo.CFrame = CF(top - V(0, L / 2, 0)) * (lib - lib.Position):Lerp(CF(), 0.85)
		else P.rollo.CFrame = FUERA end
	elseif exC.lib == "cae" then
		local base = P._libCF or CF(C1 + V(0, 3, 0))
		local cf = caer(base, t, 49.62, suelo + 0.07)
		P.libreta.CFrame = cf P.hoja.CFrame = cf * CF(0, 0, -0.08)
		local lp = caer(base * CF(0.6, 0.2, 0), t, 49.66, suelo + 0.05)
		P.lapiz.CFrame = lp
		P.rollo.CFrame = FUERA
	else P.libreta.CFrame = FUERA P.hoja.CFrame = FUERA P.lapiz.CFrame = FUERA P.rollo.CFrame = FUERA end
	-- POS (Ramos)
	local function ponerPOS(cf)
		P.pos.CFrame = cf
		P.posPant.CFrame = cf * CF(0, 0.22, -0.16)
		P.teclas.CFrame = cf * CF(0, -0.22, -0.16)
		local kt = lin(t, 26.9, 27.6)
		if t >= 26.9 and t < 33.4 then P.ticket.Size = V(0.36, 0.05 + 0.5 * kt, 0.02) P.ticket.CFrame = cf * CF(0, 0.53 + 0.25 * kt, 0.05) else P.ticket.CFrame = FUERA end
	end
	if exR.pos == "mano" and cR then
		local mano = cR[A.Ramos.m.RightHand]
		local cab = cM[A.Max.m.Head].Position
		local pos = (mano * CF(0, -0.45, 0)).Position
		local cf = CFrame.lookAt(pos, cab) * CFrame.Angles(rad(-15), 0, 0)
		ponerPOS(cf) P._posCF = cf
	elseif exR.pos == "funda" and cR then
		local lt = cR[A.Ramos.m.LowerTorso]
		ponerPOS(lt * CF(1.15, -0.2, 0) * CFrame.Angles(0, rad(90), 0))
		P._posCF = P.pos.CFrame
	elseif exR.pos == "cae" then
		local base = P._posCF or CF(R1 + V(0, 2.5, 0))
		ponerPOS((caer(base, t, 49.66, suelo + 0.15)))
		P.ticket.CFrame = FUERA
	else ponerPOS(FUERA) P.ticket.CFrame = FUERA end
	E._cM, E._cC, E._cR = cM, cC, cR
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "feliz"}, {4.6, "Max", "sorpresa"}, {6.2, "Max", "normal"}, {8.8, "Max", "sospecha"}, {13.3, "Max", "preocupado"},
	{18.6, "Max", "sorpresa"}, {20.4, "Max", "preocupado"}, {28.6, "Max", "sospecha"}, {31.8, "Max", "preocupado"}, {34.7, "Max", "decidido"},
	{38.9, "Max", "feliz"}, {42.2, "Max", "normal"}, {44.4, "Max", "sorpresa"}, {47.0, "Max", "feliz"}, {50.0, "Max", "sorpresa"},
	{51.0, "Max", "preocupado"}, {52.6, "Max", "sorpresa"}, {54.3, "Max", "preocupado"}, {55.3, "Max", "decidido"}, {57.9, "Max", "feliz"},
	{0, "Chavez", "sospecha"}, {6.3, "Chavez", "normal"}, {14.6, "Chavez", "decidido"}, {22.2, "Chavez", "sospecha"}, {36.6, "Chavez", "preocupado"},
	{42.0, "Chavez", "normal"}, {45.0, "Chavez", "sorpresa"}, {46.6, "Chavez", "miedo"},
	{0, "Ramos", "feliz"}, {21.9, "Ramos", "sospecha"}, {24.9, "Ramos", "feliz"}, {33.4, "Ramos", "sospecha"}, {36.6, "Ramos", "sorpresa"},
	{37.4, "Ramos", "preocupado"}, {42.0, "Ramos", "feliz"}, {45.0, "Ramos", "sorpresa"}, {47.46, "Ramos", "miedo"},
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
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación (tarde soleada) =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Coima") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Coima" cc.Parent = L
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
	cc.Enabled = true cc.Saturation = 0.22 cc.Contrast = 0.16 cc.Brightness = 0 cc.TintColor = C3(255, 247, 236)
	if E._bloom then E._bloom.Intensity = 0.4 E._bloom.Threshold = 1.6 E._bloom.Size = 24 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
	if E._sky then pcall(function() E._sky.StarCount = 0 E._sky.CelestialBodiesShown = true end) end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Caseta, SET.Conos, SET.Relleno, SET.Patrullero}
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
	local opS = OverlapParams.new() opS.FilterType = Enum.RaycastFilterType.Include opS.FilterDescendantsInstances = {SET.Scooter}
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
				local sentado = (x.n == "Max" and t >= 55.3)
				if not sentado then
					for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.SetCoima.", ""), t) end
					-- el scooter solo cuenta para quien no va montado
					local montado = (x.n == "Max" and t < 6.6) or (x.n ~= "Max" and t >= 50.9)
					if not montado then for _, q in ipairs(workspace:GetPartsInPart(x.q, opS)) do nota(x.q.Name .. " x Scooter." .. q.Name, t) end end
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
-- Max con el teléfono, sorprendido; Ramos le muestra el POS; Chávez con la libreta. Cámara baja.
function E.miniatura()
	E.aplicar(26.0) E.luz(26.0)
	pcall(Caras.poner, A.Max.m, "sorpresa") pcall(Caras.poner, A.Ramos.m, "feliz") pcall(Caras.poner, A.Chavez.m, "sospecha")
	local cab = E._cM[A.Max.m.Head].Position
	return CFrame.lookAt(cab + V(0.35, -0.4, -7.6), cab + V(0.75, -1.1, 0))
end
return E
]=====])
mk("ModuleScript", "Planos", [=====[-- Planos de "When the police ask for Robux" (ModuleScript en ReplicatedStorage/ShortCoima/Planos)
-- s = foco (Max, Chavez, Ramos, Scooter, Rueda, POS, Telefono, Libreta, Auto) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición; o auto = {camL, objL} (cámara pegada al patrullero). mov: in / out / still / snap / whip
local V = Vector3.new
local O = V(-1500, 400, 1500)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 61.8
P.planos = {
	-- LLEGADA (stream)
	{t0 = 0.0, t1 = 1.4, s = "Max", d = V(1, 0.12, -0.45), dist = 6.5, ly = -0.7, fov = 59, mov = "in"},
	{t0 = 1.4, t1 = 2.6, s = "Max", d = V(0.12, 0.12, 1), dist = 12.0, ly = -1.8, fov = 65, mov = "still"},
	{t0 = 2.6, t1 = 3.7, s = "Rueda", d = V(0.55, 0.3, 0.8), dist = 7.5, ly = 0.8, fov = 57, mov = "in"},
	{t0 = 3.7, t1 = 4.9, s = "Max", d = V(1, 0.02, 0.15), dist = 4.3, ly = -0.3, fov = 51, mov = "in"},
	{t0 = 4.9, t1 = 6.2, s = "Chavez", d = V(-1, 0.05, 0.35), dist = 5.2, ly = -0.8, fov = 57, mov = "snap"},
	{t0 = 6.2, t1 = 7.3, p = W(0.6, 2.8, -0.2), cam = W(1.2, 4.0, 13.5), fov = 65, mov = "still"},
	-- EL CONTROL
	{t0 = 7.3, t1 = 8.7, s = "Chavez", d = V(0.75, 0.05, 0.45), dist = 4.2, ly = -0.4, fov = 54, mov = "in"},
	{t0 = 8.7, t1 = 9.6, s = "Max", d = V(0.15, 0, -1), dist = 3.9, ly = -0.2, fov = 51, mov = "still", dutch = 5},
	{t0 = 9.6, t1 = 11.4, s = "Ramos", d = V(-0.95, 0.05, 0.35), dist = 4.6, ly = -0.6, fov = 57, mov = "in"},
	{t0 = 11.4, t1 = 13.3, p = W(0.6, 2.9, -0.6), cam = W(-3.8, 6.2, 9.8), fov = 68, mov = "in"},
	{t0 = 13.3, t1 = 14.6, s = "Max", d = V(0.15, 0.12, -1), dist = 5.0, ly = -1.3, fov = 59, mov = "in"},
	{t0 = 14.6, t1 = 16.2, s = "Chavez", d = V(0.75, 0.12, 0.45), dist = 3.8, ly = -0.9, fov = 54, mov = "in"},
	{t0 = 16.2, t1 = 17.8, p = W(-1.3, 1.9, -1.1), cam = W(-2.7, 2.6, 3.3), fov = 65, mov = "still"},
	{t0 = 17.8, t1 = 19.4, s = "Chavez", d = V(0.75, 0, 0.45), dist = 3.7, ly = -0.3, fov = 49, mov = "in", dutch = 5},
	{t0 = 19.4, t1 = 20.4, s = "Max", d = V(0.15, 0, -1), dist = 3.7, ly = -0.2, fov = 49, mov = "snap"},
	{t0 = 20.4, t1 = 22.0, s = "Scooter", d = V(0.55, 0.3, 1), dist = 5.4, fov = 59, mov = "in"},
	-- LA COIMA
	{t0 = 22.0, t1 = 23.0, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.9, ly = -0.3, fov = 51, mov = "still"},
	{t0 = 23.0, t1 = 24.4, p = W(2.6, 4.3, -1.9), cam = W(-0.4, 4.9, 3.9), fov = 59, mov = "in"},
	{t0 = 24.4, t1 = 25.6, p = W(1.7, 3.0, -1.2), cam = W(2.6, 5.2, 3.0), fov = 57, mov = "snap"},
	{t0 = 25.6, t1 = 26.8, s = "Ramos", d = V(-0.95, 0.05, 0.35), dist = 4.0, ly = -0.6, fov = 54, mov = "in"},
	{t0 = 26.8, t1 = 28.6, p = W(0.2, 4.4, 1.1), cam = W(5.2, 5.6, -1.0), fov = 54, mov = "in"},
	{t0 = 28.6, t1 = 30.5, s = "Max", d = V(0.15, 0, -1), dist = 4.1, ly = -0.3, fov = 51, mov = "in"},
	{t0 = 30.5, t1 = 31.9, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.7, ly = -0.2, fov = 49, mov = "in"},
	{t0 = 31.9, t1 = 33.4, s = "Max", d = V(0.35, 0.05, -1), dist = 4.0, ly = -0.6, fov = 54, mov = "in"},
	{t0 = 33.4, t1 = 34.8, s = "Ramos", d = V(-0.95, 0.05, 0.35), dist = 4.6, ly = -0.6, fov = 57, mov = "in"},
	{t0 = 34.8, t1 = 36.5, s = "Max", d = V(0.3, 0.05, -1), dist = 4.0, ly = -0.1, fov = 51, mov = "in"},
	-- LA CÁMARA
	{t0 = 36.5, t1 = 37.6, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.7, ly = -0.2, fov = 49, mov = "snap"},
	{t0 = 37.6, t1 = 38.9, p = W(1.8, 3.6, -0.9), cam = W(5.4, 4.4, 5.0), fov = 62, mov = "still"},
	{t0 = 38.9, t1 = 40.4, s = "Max", d = V(0.15, 0, -1), dist = 4.2, ly = -0.3, fov = 51, mov = "in"},
	{t0 = 40.4, t1 = 41.9, p = W(0.5, 3.0, -0.4), cam = W(-6.2, 5.0, 8.4), fov = 62, mov = "in"},
	{t0 = 41.9, t1 = 44.2, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 4.3, ly = -0.3, fov = 51, mov = "in"},
	-- LA DONACIÓN
	{t0 = 44.2, t1 = 45.7, s = "Max", d = V(0.15, -0.05, -1), dist = 3.7, ly = -0.2, fov = 51, mov = "snap"},
	{t0 = 45.7, t1 = 47.3, s = "Chavez", d = V(0.75, 0, 0.45), dist = 3.7, ly = -0.2, fov = 49, mov = "in"},
	{t0 = 47.3, t1 = 48.3, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.7, ly = -0.2, fov = 49, mov = "snap"},
	{t0 = 48.3, t1 = 49.6, p = W(0.5, 3.9, -3.1), cam = W(4.5, 4.6, 1.8), fov = 62, mov = "in", dutch = 6},
	{t0 = 49.6, t1 = 50.0, p = W(0.5, 0.5, -2.6), cam = W(4.6, 1.5, 1.0), fov = 70, mov = "still", shake = true},
	{t0 = 50.0, t1 = 51.0, s = "Max", d = V(0.3, 0, -1), dist = 3.7, ly = -0.2, fov = 51, mov = "still"},
	{t0 = 51.0, t1 = 52.7, p = W(6, 2.6, 3.4), cam = W(-5.5, 4.2, 9.5), fov = 70, mov = "still"},
	{t0 = 52.7, t1 = 55.3, s = "Max", d = V(0.15, 0.05, -1), dist = 4.1, ly = -0.3, fov = 51, mov = "in"},
	-- EL PATRULLERO
	{t0 = 55.3, t1 = 57.8, s = "Auto", d = V(1, 0.22, 0.6), dist = 13.0, fov = 57, mov = "in"},
	{t0 = 57.8, t1 = 61.8, auto = {V(1.35, 4.25, 1.05), V(-0.5, 4.15, -1.2)}, fov = 70, mov = "in"},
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
	if sp.auto then
		local car = E.autoCF(t)
		local objetivo = car * sp.auto[2]
		local cam = car * sp.auto[1]
		return objetivo + (cam - objetivo) * k, objetivo, fov, sp, lt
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
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	return pos, objetivo, fov, sp, lt
end
return P
]=====])
mk("ModuleScript", "Instalar", [=====[-- Instalador del short "When the police ask for Robux" (ModuleScript; se ejecuta con require desde el paquete).
-- Apaga los scripts de otros shorts, guarda el set de la fiesta en ServerStorage, crea a los suboficiales Chávez y Ramos
-- (cuerpo articulado de Leo con uniforme) y arma ReplicatedStorage/ShortCoima (Reparto, Escena, Planos) + el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Coima") then s.Enabled = false end end
end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax", "ActoresFiesta", "ActoresCoima"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
-- sets de otros shorts: se guardan (no se borran)
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder") guard.Name = "SetsGuardados" guard.Parent = SS
for _, n in ipairs({"SetFiesta", "SetQSH", "SetDetective"}) do local z = workspace:FindFirstChild(n) if z then z.Parent = guard end end
workspace.StreamingEnabled = false

-- ===== suboficiales (desde el cuerpo de Leo) =====
local POLI = {
	-- nombre, piel, pelo, gafas, escala
	{"Chavez", C3(198, 140, 100), C3(30, 24, 22), false, 1.0},
	{"Ramos", C3(176, 122, 86), C3(20, 18, 18), true, 0.97},
}
local AZUL, AZUL2, NEGRO, ORO = C3(32, 46, 92), C3(44, 62, 120), C3(22, 22, 26), C3(232, 186, 62)
local function pegar(m, parte, n, s, off, col, mat, shape)
	local b = m[parte]
	local p = Instance.new("Part") p.Name = n p.Size = s p.Color = col p.Material = mat or Enum.Material.SmoothPlastic
	p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.CFrame = b.CFrame * off p.Parent = m
	local w = Instance.new("WeldConstraint") w.Part0 = b w.Part1 = p w.Parent = p
	return p
end
for _, d in ipairs(POLI) do
	local viejo = SS.Reparto:FindFirstChild(d[1]) if viejo then viejo:Destroy() end
	local m = SS.Reparto.Leo:Clone() m.Name = d[1]
	local PIEL, PELO, GAFAS = d[2], d[3], d[4]
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			if p:IsA("UnionOperation") then p.UsePartColor = true end
			local n = p.Name
			if n == "V_Cabeza" or n == "V_Puno" then p.Color = PIEL
			elseif n == "V_Torso" or n == "V_BrazoSup" or n == "V_Antebrazo" then p.Color = AZUL2 p.Material = Enum.Material.Fabric
			elseif n == "FranjaBaja" or n == "PunoRojo" then p.Color = AZUL p.Material = Enum.Material.Fabric
			elseif n == "Camiseta" then p.Color = C3(235, 235, 240)
			elseif n == "Parche" then p:Destroy()
			elseif n == "CuelloBlanco" then p.Color = AZUL
			elseif n == "V_Cinturon" then p.Color = NEGRO
			elseif n == "V_Muslo" or n == "V_Pierna" or n == "Doblez" then p.Color = AZUL p.Material = Enum.Material.Fabric
			elseif n == "V_Pie" then p.Color = NEGRO
			elseif n == "Suela" then p.Color = C3(30, 30, 30)
			elseif n == "Pelo" then p.Color = PELO
			elseif n:find("^Punta") then p:Destroy()
			elseif n == "GafasMarco" or n == "Puente" or n == "Lente" then if not GAFAS then p:Destroy() end
			end
		end
	end
	local H = m.Head
	local hs = H.Size
	-- gorra policial: copa, banda, visera y placa
	pegar(m, "Head", "GorraCopa", V(hs.X + 0.22, 0.5, hs.Z + 0.3), CF(0, hs.Y / 2 + 0.2, 0.02), AZUL, Enum.Material.Fabric)
	pegar(m, "Head", "GorraBanda", V(hs.X + 0.12, 0.22, hs.Z + 0.12), CF(0, hs.Y / 2 - 0.02, 0), NEGRO)
	pegar(m, "Head", "Visera", V(hs.X * 0.8, 0.08, 0.55), CF(0, hs.Y / 2 - 0.08, -hs.Z / 2 - 0.22) * CFrame.Angles(math.rad(-10), 0, 0), NEGRO, Enum.Material.SmoothPlastic)
	pegar(m, "Head", "PlacaGorra", V(0.3, 0.26, 0.05), CF(0, hs.Y / 2 + 0.22, -hs.Z / 2 - 0.15), ORO, Enum.Material.Metal)
	-- placa en el pecho, radio al hombro, cinturón con funda
	local D = m.V_Torso.Size.Z
	pegar(m, "UpperTorso", "Placa", V(0.32, 0.38, 0.05), CF(-0.5, 0.25, -D / 2 - 0.04), ORO, Enum.Material.Metal)
	pegar(m, "UpperTorso", "Bolsillos", V(1.5, 0.08, 0.05), CF(0, 0.02, -D / 2 - 0.03), AZUL)
	pegar(m, "UpperTorso", "Radio", V(0.3, 0.45, 0.2), CF(0.62, 0.55, -D / 2 - 0.1), NEGRO)
	pegar(m, "LowerTorso", "Funda", V(0.35, 0.55, 0.4), CF(0.95, -0.1, 0), NEGRO)
	if d[1] == "Chavez" then
		-- bigote (delante del plano de la cara)
		pegar(m, "Head", "Bigote", V(0.62, 0.13, 0.06), CF(0, -0.2, -hs.Z / 2 - 0.08), PELO)
	end
	local hum = m:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayName = d[1] end
	m:ScaleTo(d[5])
	m.Parent = SS.Reparto
end
-- ===== carpeta del short =====
local x = RS:FindFirstChild("ShortCoima") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortCoima" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Chavez", "Ramos"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_Coima") if y then y:Destroy() end
local r = PAQ.Rodaje_Coima:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO Coima: Chavez y Ramos en el Reparto, ShortCoima listo, rodaje en StarterPlayerScripts")
return true
]=====])
mk("ModuleScript", "Revisar", [=====[-- Revisión en modo edición: calibra, recorre los 62 s y lista choques de cuerpos y de cámara.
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
]=====])
mk("ModuleScript", "Vista", [=====[-- Vista previa en edición: deja la escena en el tiempo _G.TV y pone la cámara del plano (sin giro vertical).
local RS = game:GetService("ReplicatedStorage")
local T = _G.TV or 10
local E, P = _G.ECO, _G.PCO
if not E then
	local m = RS.ShortCoima.Escena:Clone() m.Parent = RS.ShortCoima local m2 = RS.ShortCoima.Planos:Clone() m2.Parent = RS.ShortCoima
	E = require(m) P = require(m2) m:Destroy() m2:Destroy()
	_G.ECO = E _G.PCO = P
end
if not workspace:FindFirstChild("ActoresCoima") then E.preparar(workspace) end
for _, t in ipairs({math.max(0, T - 0.5), T}) do E.aplicar(t) end
E.parpadear(T) E.ponerCaras(T)
if _G.LUZ then E.luz(T) end
local pos, obj, fov, sp = P.camara(T, E)
local c = workspace.CurrentCamera c.CameraType = Enum.CameraType.Scriptable
c.CFrame = CFrame.lookAt(pos, obj) * CFrame.Angles(0, 0, math.rad(sp.dutch or 0)) c.FieldOfView = fov
game:GetService("Selection"):Set({})
print("VISTA t=" .. T .. " plano " .. sp.n)
return true
]=====])
mk("LocalScript", "Rodaje_Coima", [=====[-- Rodaje de "When the police ask for Robux" (LocalScript en StarterPlayerScripts/Rodaje_Coima)
-- Toda la escena se anima en el cliente con el mismo reloj que la cámara. Vertical por giro de 90°.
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

local carpeta = RS:WaitForChild("ShortCoima")
local E = require(carpeta:WaitForChild("Escena"))
local Planos = require(carpeta:WaitForChild("Planos"))
local vieja = workspace:FindFirstChild("ActoresCoima") if vieja then vieja:Destroy() end
E.preparar(workspace)
E.aplicar(0) E.luz(0)
cam.CFrame = CFrame.lookAt(E.W(-20, 5, 4), E.W(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(90))
task.wait(3) -- deja cargar texturas y sombras
if workspace:GetAttribute("MiniaturaCoima") then
	tapa.Visible = false
	local cf = E.miniatura(workspace:GetAttribute("MiniaturaCoima"))
	E.parpadear(0)
	RunService:BindToRenderStep("MiniCoima", Enum.RenderPriority.Camera.Value + 1, function()
		cam.FieldOfView = 40
		cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	end)
	print("MINIATURA lista")
	return
end
local T0 = os.clock() + 1.5
print("READY T0 fijado")
local plano_n, hecho = 0, false
RunService:BindToRenderStep("RodajeCoima", Enum.RenderPriority.Camera.Value + 1, function()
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
local i = P.Instalar:Clone() i.Parent = P require(i) i:Destroy()
print("PAQUETE Coima cargado")
