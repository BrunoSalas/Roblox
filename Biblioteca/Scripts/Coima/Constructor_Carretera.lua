-- Constructor del set de "When the police ask for Robux" (carretera entre montañas de bloques con control policial).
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
	local x, z = -38, 12.6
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
