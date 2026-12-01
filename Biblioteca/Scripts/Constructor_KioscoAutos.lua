-- Constructor del short "Me dejó por uno con Robux" (pegar en la barra de comandos y Ejecutar).
-- Crea workspace.SetRobux: kiosco "Pizza & Café" junto a la Casa2, Lamborghini dorado de Brad (convertible),
-- auto morado de Max (convertible) y patinete de reparto. Marco local de la Casa2: L(a, b) = E2 + n2*a + p2*b.
local V, C3 = Vector3.new, Color3.fromRGB
local old = workspace:FindFirstChild("SetRobux") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "SetRobux" S.Parent = workspace
local n2 = V(-0.74, 0, -0.67).Unit
local p2 = V(0.67, 0, -0.74).Unit
local E2 = V(36.3, 0, 36.8) + n2 * 1.7
local function L(a, b, y) return E2 + n2 * a + p2 * b + V(0, y or 0, 0) end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local SM = Enum.Material.SmoothPlastic
local function P(par, n, s, cf, c, mat, shape, cls)
	local x = Instance.new(cls or "Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.Color = c
	x.CanCollide = false x.CanQuery = false x.CanTouch = false
	x.Material = mat or SM x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end x.Parent = par return x
end
local function texto(part, cara, txt, col, fondo, canvas)
	local sg = Instance.new("SurfaceGui") sg.Face = cara sg.CanvasSize = canvas or Vector2.new(600, 140) sg.LightInfluence = 0.6 sg.Parent = part
	local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = fondo and 0 or 1
	if fondo then t.BackgroundColor3 = fondo end
	t.Text = txt t.Font = Enum.Font.FredokaOne t.TextScaled = true t.TextColor3 = col t.Parent = sg
	return t
end

-- ===================== KIOSCO "PIZZA & CAFÉ" =====================
local K = Instance.new("Model") K.Name = "Kiosco" K.Parent = S
local KF = CFrame.lookAt(L(1, 14), L(1, 14) + n2) -- -Z local = hacia la calle, +X local = p2
local function k(n, s, x, y, z, c, mat, shape, rot, cls)
	return P(K, n, s, KF * CFrame.new(x, y, z) * (rot or CFrame.new()), c, mat, shape, cls)
end
local MAD, ROJO, CREMA, BLANCO = C3(150, 100, 60), C3(205, 45, 45), C3(250, 238, 215), C3(248, 248, 245)
k("Piso", V(7.6, 0.2, 5.0), 0, 0.12, 0.4, C3(120, 85, 55), Enum.Material.WoodPlanks)
k("MostradorFrente", V(7.2, 3.0, 0.5), 0, 1.6, -1.45, CREMA, Enum.Material.Plaster)
k("FranjaRoja", V(7.25, 0.5, 0.52), 0, 2.4, -1.45, ROJO)
k("Zocalo", V(7.25, 0.3, 0.55), 0, 0.3, -1.45, C3(90, 60, 40), Enum.Material.Wood)
k("Cubierta", V(7.8, 0.2, 1.3), 0, 3.2, -1.35, MAD, Enum.Material.Wood)
k("ParedFondo", V(7.6, 8.0, 0.4), 0, 4.1, 2.9, CREMA, Enum.Material.Plaster)
k("ParedIzq", V(0.4, 8.0, 4.6), -3.6, 4.1, 0.6, CREMA, Enum.Material.Plaster)
k("ParedDer", V(0.4, 8.0, 4.6), 3.6, 4.1, 0.6, CREMA, Enum.Material.Plaster)
for i, x in ipairs({-3.6, 3.6}) do k("Poste", V(0.5, 8.2, 0.5), x, 4.1, -1.8, MAD, Enum.Material.Wood) end
for i = 0, 6 do
	local x = -3.3 + i * 1.1
	k("Toldo", V(1.12, 0.25, 5.8), x, 8.25, 0.0, (i % 2 == 0) and ROJO or BLANCO, Enum.Material.Fabric, nil, CFrame.Angles(math.rad(-8), 0, 0))
	k("Fleco", V(1.12, 0.45, 0.12), x, 7.75, -2.9, (i % 2 == 0) and ROJO or BLANCO, Enum.Material.Fabric)
end
local cartel = k("Cartel", V(6.4, 1.5, 0.3), 0, 9.35, -2.55, C3(40, 30, 28), Enum.Material.Wood)
texto(cartel, Enum.NormalId.Front, "PIZZA & CAFÉ", C3(255, 215, 90))
-- horno de pizza
k("HornoBase", V(2.4, 2.6, 1.8), 2.2, 1.4, 1.75, C3(150, 70, 50), Enum.Material.Brick)
k("HornoCupula", V(2.6, 2.2, 2.0), 2.2, 3.0, 1.85, C3(165, 80, 55), Enum.Material.Brick, BALL)
k("HornoBoca", V(1.1, 0.7, 0.12), 2.2, 3.0, 0.86, C3(255, 120, 30), Enum.Material.Neon)
k("Chimenea", V(0.6, 5.6, 0.6), 2.2, 6.6, 2.2, C3(120, 120, 125), Enum.Material.Metal)
-- caja registradora y cafetera
k("Caja", V(1.3, 0.7, 1.0), -1.5, 3.65, -1.2, C3(45, 45, 50), Enum.Material.Metal)
k("CajaPantalla", V(0.9, 0.5, 0.08), -1.5, 4.25, -1.45, C3(90, 255, 140), Enum.Material.Neon, nil, CFrame.Angles(math.rad(-20), 0, 0))
k("CajaCajon", V(1.2, 0.18, 0.05), -1.5, 3.45, -1.73, C3(70, 70, 75), Enum.Material.Metal)
k("Cafetera", V(0.9, 1.3, 0.8), -2.9, 3.95, -1.05, C3(200, 200, 205), Enum.Material.Metal)
k("CafeteraLuz", V(0.2, 0.2, 0.05), -2.9, 4.2, -1.47, C3(255, 60, 60), Enum.Material.Neon)
for i = 0, 2 do k("CajaPizza", V(1.4, 0.26, 1.4), 2.7, 3.43 + i * 0.27, -1.2, (i % 2 == 0) and C3(225, 190, 140) or C3(210, 175, 125), Enum.Material.Cardboard) end
local menu = k("Menu", V(3.2, 1.8, 0.1), -1.2, 6.0, 2.65, C3(35, 45, 40), Enum.Material.Slate)
texto(menu, Enum.NormalId.Front, "PIZZA R$5\nCAFÉ R$2", BLANCO, nil, Vector2.new(400, 220))
k("Repisa", V(3.0, 0.15, 0.7), -1.2, 4.6, 2.35, MAD, Enum.Material.Wood)
for i = 0, 3 do k("Taza", V(0.4, 0.45, 0.4), -2.4 + i * 0.75, 4.9, 2.35, (i % 2 == 0) and BLANCO or ROJO, SM, CYL, CFrame.Angles(0, 0, math.pi / 2)) end
for i, x in ipairs({-3.2, 3.2}) do
	k("Maceta", V(0.9, 0.9, 0.9), x, 0.45, -2.4, C3(170, 90, 60), Enum.Material.Brick)
	k("Planta", V(1.2, 1.2, 1.2), x, 1.3, -2.4, C3(70, 150, 70), Enum.Material.Grass, BALL)
end

-- ===================== AUTOS (convertibles) =====================
local function auto(nombre, col, mat, franja)
	local m = Instance.new("Model") m.Name = nombre m.Parent = S
	local function a(n, s, x, y, z, c, mt, shape, rot, cls)
		return P(m, n, s, CFrame.new(x, y, z) * (rot or CFrame.new()), c, mt, shape, cls)
	end
	local ch = a("Chasis", V(4.6, 1.0, 10.0), 0, 1.1, 0, col, mat)
	a("Morro", V(4.6, 0.7, 3.2), 0, 1.95, -3.4, col, mat, nil, nil, "WedgePart")
	a("Parabrisas", V(4.0, 1.1, 1.0), 0, 2.15, -1.45, C3(150, 200, 235), Enum.Material.Glass, nil, nil, "WedgePart").Transparency = 0.45
	a("Trasera", V(4.6, 0.7, 3.0), 0, 1.95, 3.5, col, mat)
	a("Interior", V(3.8, 0.3, 3.6), 0, 1.65, 0.4, C3(30, 28, 30), Enum.Material.Leather)
	a("PuertaIzq", V(0.3, 0.7, 3.6), -2.15, 1.95, 0.4, col, mat)
	a("PuertaDer", V(0.3, 0.7, 3.6), 2.15, 1.95, 0.4, col, mat)
	for _, x in ipairs({-0.95, 0.95}) do
		a("Asiento", V(1.5, 0.35, 1.5), x, 1.95, 0.7, C3(40, 32, 30), Enum.Material.Leather)
		a("Respaldo", V(1.5, 1.5, 0.35), x, 2.7, 1.5, C3(40, 32, 30), Enum.Material.Leather, nil, CFrame.Angles(math.rad(-10), 0, 0))
	end
	a("Volante", V(0.12, 0.95, 0.95), -0.95, 2.55, -0.55, C3(25, 25, 25), SM, CYL, CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.rad(25)))
	a("Aleron", V(4.4, 0.15, 1.0), 0, 3.0, 4.6, col, mat)
	for _, x in ipairs({-1.6, 1.6}) do a("Soporte", V(0.2, 0.8, 0.2), x, 2.55, 4.6, C3(25, 25, 25), Enum.Material.Metal) end
	for _, x in ipairs({-2.0, 2.0}) do for _, z in ipairs({-3.3, 3.3}) do
		a("Rueda", V(0.9, 2.0, 2.0), x, 1.0, z, C3(25, 25, 25), Enum.Material.Rubber, CYL)
		a("Rin", V(0.94, 1.15, 1.15), x, 1.0, z, (franja and C3(200, 200, 210)) or C3(250, 210, 80), Enum.Material.Metal, CYL)
	end end
	for _, x in ipairs({-1.55, 1.55}) do
		a("Faro", V(1.0, 0.3, 0.1), x, 1.75, -5.03, C3(255, 255, 235), Enum.Material.Neon)
		a("Calavera", V(1.1, 0.3, 0.1), x, 2.0, 5.03, C3(255, 40, 40), Enum.Material.Neon)
	end
	for _, x in ipairs({-0.7, 0.7}) do a("Escape", V(0.5, 0.45, 0.45), x, 0.85, 5.1, C3(150, 150, 155), Enum.Material.Metal, CYL, CFrame.Angles(0, math.pi / 2, 0)) end
	if franja then
		for _, x in ipairs({-0.45, 0.45}) do
			a("Franja", V(0.5, 0.06, 10.02), x, 1.62, 0, franja, SM)
			a("FranjaMorro", V(0.5, 0.06, 3.0), x, 2.3, -3.25, franja, SM, nil, CFrame.Angles(math.atan2(0.7, 3.2), 0, 0))
		end
	end
	m.PrimaryPart = ch ch.PivotOffset = CFrame.new(0, -1.1, 0)
	return m
end
local lambo = auto("Lambo", C3(232, 186, 60), Enum.Material.Foil, nil)
lambo:PivotTo(CFrame.lookAt(L(9.5, -8.5), L(9.5, -8.5) + n2))
local placa = P(lambo, "Placa", V(1.6, 0.5, 0.05), lambo.Chasis.CFrame * CFrame.new(0, 0.1, 5.03), C3(250, 250, 250))
texto(placa, Enum.NormalId.Back, "BRAD$", C3(30, 30, 30), nil, Vector2.new(320, 100))
local amax = auto("AutoMax", C3(105, 45, 170), Enum.Material.Metal, C3(245, 245, 245))
amax:PivotTo(CFrame.lookAt(L(8.8, 2.0), L(8.8, 2.0) - p2))

-- ===================== PATINETE DE REPARTO =====================
local pt = Instance.new("Model") pt.Name = "Patinete" pt.Parent = S
local function q(n, s, x, y, z, c, mt, shape, rot) return P(pt, n, s, CFrame.new(x, y, z) * (rot or CFrame.new()), c, mt, shape) end
local deck = q("Deck", V(1.0, 0.25, 3.0), 0, 0.45, 0, C3(220, 50, 50))
for _, z in ipairs({-1.4, 1.4}) do q("Rueda", V(0.3, 0.75, 0.75), 0, 0.38, z, C3(25, 25, 25), Enum.Material.Rubber, CYL) end
q("Tubo", V(0.2, 3.4, 0.2), 0, 2.1, -1.35, C3(60, 60, 65), Enum.Material.Metal)
q("Manubrio", V(1.8, 0.18, 0.18), 0, 3.8, -1.35, C3(60, 60, 65), Enum.Material.Metal)
for _, x in ipairs({-0.8, 0.8}) do q("Puno", V(0.35, 0.24, 0.24), x, 3.8, -1.35, C3(25, 25, 25), Enum.Material.Rubber) end
pt.PrimaryPart = deck deck.PivotOffset = CFrame.new(0, -0.45, 0)
pt:PivotTo(CFrame.new(0, -300, 0))
print("SETROBUX listo", #S:GetDescendants())
