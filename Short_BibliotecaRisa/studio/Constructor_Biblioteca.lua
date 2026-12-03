-- Constructor del set "Biblioteca" (short "No te rías en la biblioteca"). Modo edición. Repetible: borra y rehace.
-- Origen O = (6000,40,6000). Ejes locales: +z hacia la cámara principal, la mesa en (0,0,0).
local V, C3 = Vector3.new, Color3.fromRGB
local O = CFrame.new(6000, 40, 6000)
local old = workspace:FindFirstChild("Biblioteca") if old then old:Destroy() end
local S = Instance.new("Model") S.Name = "Biblioteca"
local rng = Random.new(11)
local function P(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = O * cf x.Anchored = true x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end x.Parent = par return x
end
local CF = CFrame.new
local WOOD, WOOD2, WOODD = C3(132, 86, 52), C3(105, 66, 40), C3(72, 44, 28)
local BOOKC = {C3(170, 40, 40), C3(40, 90, 160), C3(46, 120, 70), C3(200, 150, 40), C3(120, 60, 140), C3(30, 30, 35), C3(210, 200, 180), C3(180, 90, 40), C3(70, 140, 150)}
-- ===== sala
local sala = Instance.new("Model") sala.Name = "Sala" sala.Parent = S
P(sala, "Piso", V(52, 1, 34), CF(0, -0.5, 1), C3(150, 100, 62), Enum.Material.WoodPlanks)
P(sala, "Alfombra", V(14, 0.08, 9), CF(0, 0.05, 0.5), C3(140, 40, 45), Enum.Material.Fabric)
P(sala, "AlfombraBorde", V(14.6, 0.06, 9.6), CF(0, 0.03, 0.5), C3(200, 160, 70), Enum.Material.Fabric)
local PARED = C3(70, 98, 78)
P(sala, "ParedFondo", V(52, 18, 1), CF(0, 9, -10.5), PARED, Enum.Material.Plaster)
P(sala, "ParedFrente", V(52, 18, 1), CF(0, 9, 18.5), PARED, Enum.Material.Plaster)
P(sala, "ParedIzq", V(1, 18, 30), CF(-26.5, 9, 4), PARED, Enum.Material.Plaster)
P(sala, "ParedDer", V(1, 18, 30), CF(26.5, 9, 4), PARED, Enum.Material.Plaster)
P(sala, "Techo", V(54, 1, 31), CF(0, 18.5, 4), C3(225, 215, 195), Enum.Material.Plaster)
for _, z in ipairs({-9.95, 17.95}) do P(sala, "Zocalo", V(52, 4, 0.12), CF(0, 2, z), WOOD2, Enum.Material.Wood) P(sala, "Moldura", V(52, 0.3, 0.3), CF(0, 4.1, z), WOODD, Enum.Material.Wood) end
for _, x in ipairs({-25.95, 25.95}) do P(sala, "Zocalo", V(0.12, 4, 28), CF(x, 2, 4), WOOD2, Enum.Material.Wood) end
-- vigas del techo
for x = -21, 21, 7 do P(sala, "Viga", V(1, 1, 30), CF(x, 17.6, 4), WOODD, Enum.Material.Wood) end
-- lámparas colgantes
for _, p in ipairs({V(-12, 0, 0), V(0, 0, 0), V(12, 0, 0), V(-12, 0, 10), V(0, 0, 10), V(12, 0, 10)}) do
	P(sala, "Cable", V(0.1, 3.5, 0.1), CF(p.X, 16.2, p.Z), C3(30, 30, 30), Enum.Material.Metal)
	local pan = P(sala, "Pantalla", V(1.4, 2.4, 2.4), CF(p.X, 14.1, p.Z) * CFrame.Angles(0, 0, math.pi / 2), C3(46, 110, 70), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	local b = P(sala, "Foco", V(0.9, 0.9, 0.9), CF(p.X, 13.4, p.Z), C3(255, 230, 170), Enum.Material.Neon, Enum.PartType.Ball)
	local l = Instance.new("PointLight") l.Name = "Luz" l.Brightness = 1.6 l.Range = 26 l.Color = C3(255, 214, 160) l.Shadows = true l.Parent = b
end
-- ventanas falsas en la pared izquierda (luz de tarde)
for _, z in ipairs({-2, 10}) do
	P(sala, "Ventana", V(0.2, 7, 5), CF(-25.9, 9, z), C3(255, 226, 170), Enum.Material.Neon)
	P(sala, "MarcoV", V(0.4, 0.4, 5.4), CF(-25.8, 12.6, z), WOODD, Enum.Material.Wood)
	P(sala, "MarcoV", V(0.4, 0.4, 5.4), CF(-25.8, 5.4, z), WOODD, Enum.Material.Wood)
	P(sala, "MarcoV", V(0.4, 7.4, 0.3), CF(-25.8, 9, z), WOODD, Enum.Material.Wood)
end
-- ===== estante con libros (frente hacia +z). devuelve modelo
local function estante(par, n, cx, cz, w, h, d, niveles, rot)
	local m = Instance.new("Model") m.Name = n m.Parent = par
	local base = CF(cx, 0, cz) * CFrame.Angles(0, rot or 0, 0)
	local function L(s, off, c, mat) local p = P(m, "Mueble", s, CF(), c, mat or Enum.Material.Wood) p.CFrame = O * base * off return p end
	L(V(w, h, 0.2), CF(0, h / 2, -d / 2 + 0.1), WOODD)
	L(V(0.3, h, d), CF(-w / 2 + 0.15, h / 2, 0), WOOD)
	L(V(0.3, h, d), CF(w / 2 - 0.15, h / 2, 0), WOOD)
	L(V(w + 0.3, 0.35, d + 0.2), CF(0, h + 0.17, 0), WOOD2)
	local nivH = (h - 0.6) / niveles
	for i = 0, niveles do L(V(w - 0.3, 0.2, d), CF(0, 0.3 + i * nivH, 0), WOOD) end
	for i = 0, niveles - 1 do
		local y0 = 0.4 + i * nivH
		local x = -w / 2 + 0.35
		while x < w / 2 - 0.6 do
			local bw = rng:NextNumber(0.22, 0.42)
			local bh = math.min(nivH - 0.35, rng:NextNumber(1.0, 1.55))
			local tilt = (rng:NextNumber() < 0.07) and math.rad(rng:NextNumber(8, 16)) or 0
			local c = BOOKC[rng:NextInteger(1, #BOOKC)]
			local p = P(m, "Libro", V(bw, bh, d - 0.5), CF(), c, Enum.Material.SmoothPlastic)
			p.CFrame = O * base * CF(x + bw / 2, y0 + bh / 2, 0.05) * CFrame.Angles(0, 0, tilt)
			x = x + bw + 0.02
			if rng:NextNumber() < 0.06 then x = x + 0.5 end
		end
	end
	return m
end
-- estantes fijos del fondo (izquierda y centro) y pared derecha
local fijos = Instance.new("Model") fijos.Name = "EstantesFijos" fijos.Parent = S
for i, x in ipairs({-22, -17.5, -13, -8.5, -4, 0.5}) do estante(fijos, "Fijo" .. i, x, -9.1, 4.4, 8, 1.6, 4) end
estante(fijos, "FijoDer1", 25.2, 12, 4.4, 8, 1.6, 4, -math.pi / 2)
-- ===== DOMINÓ: 5 estantes libres (frente +z), caen hacia +x girando sobre su arista inferior derecha
local dom = Instance.new("Model") dom.Name = "Domino" dom.Parent = S
for i = 1, 5 do
	local x = 5 + (i - 1) * 4.3
	local m = estante(dom, "D" .. i, x, -5, 3.8, 9, 1.6, 4)
	m:SetAttribute("Pivote", V(x + 1.9, 0, -5)) -- arista inferior derecha (local)
end
-- ===== mesa de lectura
local mesa = Instance.new("Model") mesa.Name = "Mesa" mesa.Parent = S
P(mesa, "Tapa", V(10, 0.4, 4.2), CF(0, 3.3, 0), C3(120, 76, 44), Enum.Material.Wood)
P(mesa, "Canto", V(10.2, 0.25, 4.4), CF(0, 3.05, 0), WOODD, Enum.Material.Wood)
for _, p in ipairs({V(-4.6, 0, -1.7), V(4.6, 0, -1.7), V(-4.6, 0, 1.7), V(4.6, 0, 1.7)}) do P(mesa, "Pata", V(0.45, 2.95, 0.45), CF(p.X, 1.47, p.Z), WOODD, Enum.Material.Wood) end
-- lámpara de banquero
P(mesa, "LampBase", V(0.9, 0.15, 0.6), CF(0, 3.58, -1.2), C3(190, 150, 60), Enum.Material.Metal)
P(mesa, "LampPalo", V(0.12, 1.0, 0.12), CF(0, 4.1, -1.2), C3(190, 150, 60), Enum.Material.Metal)
local pl = P(mesa, "LampPantalla", V(1.3, 0.35, 0.6), CF(0, 4.6, -1.05) * CFrame.Angles(math.rad(-15), 0, 0), C3(30, 120, 70), Enum.Material.Glass)
local ll = Instance.new("SpotLight") ll.Brightness = 3 ll.Range = 10 ll.Angle = 80 ll.Face = Enum.NormalId.Bottom ll.Color = C3(255, 220, 160) ll.Parent = pl
-- pila de libros y libro abierto
local cols = {C3(170, 40, 40), C3(40, 90, 160), C3(200, 150, 40)}
for i = 1, 3 do P(mesa, "Pila", V(1.6, 0.35, 1.1), CF(4.0, 3.68 + (i - 1) * 0.36, -0.6) * CFrame.Angles(0, math.rad(i * 9), 0), cols[i]) end
P(mesa, "AbiertoMax", V(1.6, 0.12, 1.1), CF(-2.0, 3.56, -0.6), C3(240, 232, 210))
P(mesa, "LomoMax", V(0.08, 0.14, 1.1), CF(-2.0, 3.6, -0.6), C3(120, 40, 40))
-- sillas (Max a la izquierda, Leo a la derecha) del lado del fondo, mirando a +z
for i, x in ipairs({-1.9, 1.9}) do
	local s = Instance.new("Model") s.Name = (i == 1) and "SillaMax" or "SillaLeo" s.Parent = mesa
	P(s, "Asiento", V(2.4, 0.3, 2.2), CF(x, 2.0, -3.2), WOOD, Enum.Material.Wood)
	P(s, "Respaldo", V(2.4, 3.2, 0.3), CF(x, 3.7, -4.25), WOOD, Enum.Material.Wood)
	for _, p in ipairs({V(-1.05, 0, -0.95), V(1.05, 0, -0.95), V(-1.05, 0, 0.95), V(1.05, 0, 0.95)}) do P(s, "Pata", V(0.25, 1.85, 0.25), CF(x + p.X, 0.93, -3.2 + p.Z), WOODD, Enum.Material.Wood) end
end
-- libro gordo de Leo (lo anima el rodaje)
local lg = P(S, "LibroLeo", V(1.9, 0.6, 1.4), CF(1.9, 3.8, -0.6), C3(150, 30, 120), Enum.Material.SmoothPlastic)
P(S, "LibroLeoPaginas", V(1.75, 0.5, 1.3), CF(1.9, 3.8, -0.55), C3(245, 238, 215)).Parent = lg
-- ===== escritorio de la bibliotecaria (izquierda), mirando hacia +x
local esc = Instance.new("Model") esc.Name = "Escritorio" esc.Parent = S
P(esc, "Frente", V(1.2, 3.4, 6), CF(-10.5, 1.7, 4), WOOD2, Enum.Material.Wood)
P(esc, "Tapa", V(2.6, 0.3, 6.4), CF(-11.1, 3.5, 4), C3(120, 76, 44), Enum.Material.Wood)
P(esc, "Lateral", V(2.4, 3.4, 0.3), CF(-11.2, 1.7, 1.0), WOOD2, Enum.Material.Wood)
P(esc, "Lateral", V(2.4, 3.4, 0.3), CF(-11.2, 1.7, 7.0), WOOD2, Enum.Material.Wood)
P(esc, "Timbre", V(0.5, 0.25, 0.5), CF(-10.6, 3.78, 2.2), C3(200, 170, 70), Enum.Material.Metal, Enum.PartType.Cylinder).CFrame = O * CF(-10.6, 3.78, 2.2) * CFrame.Angles(0, 0, math.pi / 2)
P(esc, "Sello", V(0.35, 0.5, 0.35), CF(-11.4, 3.9, 5.5), C3(60, 30, 25))
for i = 1, 4 do P(esc, "PilaE", V(1.2, 0.3, 0.9), CF(-11.3, 3.8 + (i - 1) * 0.31, 6.2) * CFrame.Angles(0, math.rad(i * 13), 0), BOOKC[i + 2]) end
local cq = P(esc, "CartelQuiet", V(0.15, 0.9, 2.0), CF(-10.0, 4.1, 4.0) * CFrame.Angles(0, 0, math.rad(-10)), C3(240, 235, 220))
local sgq = Instance.new("SurfaceGui") sgq.Face = Enum.NormalId.Right sgq.CanvasSize = Vector2.new(300, 130) sgq.Parent = cq
local tq = Instance.new("TextLabel") tq.Size = UDim2.fromScale(1, 1) tq.BackgroundTransparency = 1 tq.Text = "QUIET" tq.Font = Enum.Font.FredokaOne tq.TextScaled = true tq.TextColor3 = C3(160, 30, 30) tq.Parent = sgq
P(esc, "SillaB", V(2, 0.3, 2), CF(-13.0, 2.0, 4), WOOD, Enum.Material.Wood)
P(esc, "RespB", V(0.3, 3.0, 2), CF(-14.0, 3.6, 4), WOOD, Enum.Material.Wood)
P(esc, "PataB", V(1.8, 1.85, 1.8), CF(-13.0, 0.93, 4), WOODD, Enum.Material.Wood)
-- ===== cartel SILENCE (sobre la pared del fondo, detrás de Max)
local cs = P(S, "CartelSilence", V(8, 2.4, 0.3), CF(-1.0, 11.2, -9.85), C3(250, 244, 228))
P(S, "CartelMarco", V(8.5, 2.9, 0.2), CF(-1.0, 11.2, -9.95), WOODD, Enum.Material.Wood)
local sgs = Instance.new("SurfaceGui") sgs.Face = Enum.NormalId.Front sgs.CanvasSize = Vector2.new(800, 240) sgs.Parent = cs
-- Front de una parte sin rotar mira a -z: girar el cartel para que mire a +z
cs.CFrame = O * CF(-1.0, 11.2, -9.85) * CFrame.Angles(0, math.pi, 0)
local ts = Instance.new("TextLabel") ts.Size = UDim2.fromScale(1, 1) ts.BackgroundTransparency = 1 ts.Text = "🤫 SILENCE" ts.Font = Enum.Font.FredokaOne ts.TextScaled = true ts.TextColor3 = C3(170, 30, 30) ts.Parent = sgs
-- detalles: globo terráqueo, planta, reloj
P(S, "Maceta", V(1.4, 1.6, 1.4), CF(-6.5, 0.8, -7.5), C3(160, 80, 50), Enum.Material.Slate, Enum.PartType.Cylinder).CFrame = O * CF(-6.5, 0.8, -7.5) * CFrame.Angles(0, 0, math.pi / 2)
P(S, "Planta", V(2.6, 2.6, 2.6), CF(-6.5, 2.8, -7.5), C3(60, 130, 60), Enum.Material.Grass, Enum.PartType.Ball)
local reloj = P(S, "Reloj", V(0.3, 2.2, 2.2), CF(12, 13.5, -9.9), C3(240, 235, 220), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
reloj.CFrame = O * CF(12, 13.5, -9.85) * CFrame.Angles(0, math.pi / 2, 0)
P(S, "Globo", V(1.6, 1.6, 1.6), CF(-17, 4.3, 8), C3(60, 120, 180), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
P(S, "GloboPie", V(0.4, 3.5, 0.4), CF(-17, 1.75, 8), WOODD, Enum.Material.Wood)
-- mesas de fondo de relleno a la derecha delantera
P(S, "MesaChica", V(5, 0.3, 3), CF(14, 3.1, 9), C3(120, 76, 44), Enum.Material.Wood)
P(S, "MesaChicaPie", V(0.6, 3, 0.6), CF(14, 1.5, 9), WOODD, Enum.Material.Wood)
S.Parent = workspace
local n = 0 for _, d in ipairs(S:GetDescendants()) do if d:IsA("BasePart") then n += 1 d.CastShadow = d.Name ~= "Ventana" end end
print("Biblioteca OK partes", n)
return n
