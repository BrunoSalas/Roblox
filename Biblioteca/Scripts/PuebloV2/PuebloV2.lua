-- PuebloV2: mejora el pueblo base de la serie (acogedor y moderno).
--  * Exteriores de todas las casas: camino de lajas, macetas, jardín, farol de puerta, buzón, basureros,
--    aire acondicionado, paneles solares (algunas) y bicicleta (Max y Leo).
--  * Interiores reales: Casa1 = casa de Max (2 pisos con escalera), Casa2 = casa de Leo, Panaderia = cafetería.
-- Todo nuevo va en workspace.PuebloV2 (Exteriores / Interiores). Los muros macizos originales se guardan en
-- ServerStorage.PuebloV2_Original. Uso (barra de comandos): require(ReplicatedStorage.PaquetePueblo.PuebloV2).construir()
local M = {}
local V, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad = math.rad
local C3 = Color3.fromRGB
local MAT = Enum.Material

local RAIZ, EXT, INT
local function part(par, nombre, size, cf, color, mat, extra)
	local p = Instance.new("Part")
	p.Name = nombre; p.Size = size; p.CFrame = cf; p.Color = color or C3(200, 200, 200)
	p.Material = mat or MAT.SmoothPlastic; p.Anchored = true; p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then for k, v in pairs(extra) do p[k] = v end end
	p.Parent = par
	return p
end
local function cil(par, nombre, largo, diam, cf, color, mat, extra) -- eje X del cilindro = cf.RightVector
	local p = part(par, nombre, V(largo, diam, diam), cf, color, mat, extra)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function bola(par, nombre, d, cf, color, mat)
	local p = part(par, nombre, V(d, d, d), cf, color, mat or MAT.Grass)
	p.Shape = Enum.PartType.Ball
	return p
end
local function modelo(par, nombre) local m = Instance.new("Model"); m.Name = nombre; m.Parent = par; return m end
local function luz(p, color, brillo, rango, sombras)
	local l = Instance.new("PointLight"); l.Color = color or C3(255, 214, 160); l.Brightness = brillo or 1.2
	l.Range = rango or 14; l.Shadows = sombras ~= false; l.Parent = p; return l
end
local function texto(p, cara, txt, color, fondo, fuente)
	local g = Instance.new("SurfaceGui"); g.Face = cara; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 60; g.LightInfluence = 0.6; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = fondo and 0 or 1
	t.BackgroundColor3 = fondo or C3(0, 0, 0); t.TextColor3 = color or C3(255, 255, 255); t.TextScaled = true
	t.Font = fuente or Enum.Font.FredokaOne; t.Text = txt; t.Parent = g
	return t
end

-- ===================== revisión de espacio (nada encima de otra cosa, nada flotando) =====================
local function sueloEn(pos)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("Baseplate") }
	local r = workspace:Raycast(pos + V(0, 30, 0), V(0, -60, 0), rp)
	return r and r.Position.Y or 0
end
local BLANDOS = { Pasto = true, Flor = true } -- adornos del suelo que se pueden quitar si estorban
local function libre(m, ignorar) -- true si el modelo m no se mete en nada (salvo terreno, 'ignorar' y adornos blandos)
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { workspace.Terrain, m }
	if workspace:FindFirstChild("Baseplate") then table.insert(ex, workspace.Baseplate) end
	for _, x in ipairs(ignorar or {}) do table.insert(ex, x) end
	op.FilterDescendantsInstances = ex
	local quitar = {}
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			local s = p.Size - V(0.12, 0.12, 0.12)
			if s.X > 0 and s.Y > 0 and s.Z > 0 then
				for _, o in ipairs(workspace:GetPartBoundsInBox(p.CFrame, s, op)) do
					if BLANDOS[o.Name] and o:IsDescendantOf(workspace.Pueblo) then quitar[o] = true
					else return false, o end
				end
			end
		end
	end
	for o in pairs(quitar) do o.Parent = nil end
	return true
end
local OMITIDOS = {}
local function colocar(m, ignorar)
	local ok, o = libre(m, ignorar)
	if not ok then table.insert(OMITIDOS, m.Name .. "x" .. o.Name); m:Destroy() end
	return ok
end

-- ===================== exteriores =====================
local function marcoCasa(casa)
	local mu = casa:FindFirstChild("Muros") or RAIZ.Original[casa.Name].Muros
	return mu.CFrame, mu.Size
end
local function enSuelo(F, x, z, yaw)
	local p = (F * CF(x, 0, z)).Position
	local y = sueloEn(p)
	local look = F.LookVector
	return CF(p.X, y, p.Z) * CFrame.fromEulerAnglesYXZ(0, math.atan2(-look.X, -look.Z) + (yaw or 0), 0)
end

local function camino(par, F, H, D)
	for i = 0, 4 do
		local m = modelo(par, "Laja")
		local c = enSuelo(F, (i % 2 == 0) and 0.15 or -0.15, -D / 2 - 2.9 - i * 1.75)
		part(m, "Laja", V(2.6, 0.2, 1.3), c * CF(0, 0.08, 0), C3(176, 170, 160), MAT.Slate)
		colocar(m)
	end
end
local function maceta(par, F, x, z, D)
	local m = modelo(par, "Maceta")
	local c = enSuelo(F, x, z)
	part(m, "Maceta", V(1.3, 1.3, 1.3), c * CF(0, 0.65, 0), C3(70, 72, 78), MAT.Concrete)
	bola(m, "Arbusto", 1.7, c * CF(0, 1.75, 0), C3(70, 140, 70), MAT.LeafyGrass)
	colocar(m)
end
local function jardin(par, F, x0, x1, z, rng)
	if x1 - x0 < 1.6 then return end
	local m = modelo(par, "Jardin")
	local c = enSuelo(F, (x0 + x1) / 2, z)
	part(m, "Tierra", V(x1 - x0, 0.3, 1.1), c * CF(0, 0.14, 0), C3(95, 70, 50), MAT.Ground)
	local n = math.max(1, math.floor((x1 - x0) / 1.5))
	for i = 1, n do
		local ox = -(x1 - x0) / 2 + (i - 0.5) * (x1 - x0) / n
		if i % 2 == 1 then bola(m, "Arbusto", 1.1, c * CF(ox, 0.75, 0), C3(60 + rng:NextInteger(0, 30), 130, 65), MAT.LeafyGrass)
		else
			local cols = { C3(255, 120, 150), C3(255, 210, 80), C3(190, 140, 255), C3(255, 255, 255) }
			part(m, "Tallo", V(0.15, 0.6, 0.15), c * CF(ox, 0.6, 0), C3(70, 130, 60), MAT.Grass)
			bola(m, "Flor", 0.55, c * CF(ox, 1.05, 0), cols[rng:NextInteger(1, #cols)], MAT.SmoothPlastic)
		end
	end
	colocar(m)
end
local function buzon(par, F, x, z, nombre)
	local m = modelo(par, "Buzon")
	local c = enSuelo(F, x, z, math.pi)
	part(m, "Poste", V(0.3, 3, 0.3), c * CF(0, 1.5, 0), C3(60, 60, 65), MAT.Metal)
	local b = part(m, "Caja", V(1.0, 0.9, 1.5), c * CF(0, 3.45, 0), C3(40, 45, 55), MAT.Metal)
	part(m, "Bandera", V(0.08, 0.6, 0.25), c * CF(0.54, 3.8, 0.3), C3(220, 60, 60), MAT.SmoothPlastic)
	texto(b, Enum.NormalId.Left, nombre, C3(255, 255, 255))
	texto(b, Enum.NormalId.Right, nombre, C3(255, 255, 255))
	colocar(m)
end
local function basureros(par, F, x, z)
	local m = modelo(par, "Basureros")
	local c = enSuelo(F, x, z, math.pi / 2)
	for i, col in ipairs({ C3(50, 120, 70), C3(50, 90, 160) }) do
		local ox = (i - 1.5) * 1.35
		part(m, "Tacho", V(1.15, 2.0, 1.15), c * CF(ox, 1.0, 0), col, MAT.Plastic)
		part(m, "Tapa", V(1.25, 0.15, 1.25), c * CF(ox, 2.08, 0), col:Lerp(C3(0, 0, 0), 0.25), MAT.Plastic)
	end
	colocar(m)
end
local function aire(par, F, x, z)
	local m = modelo(par, "AireAcond")
	local c = enSuelo(F, x, z, math.pi / 2)
	part(m, "Base", V(1.9, 0.2, 1.2), c * CF(0, 0.1, 0), C3(130, 130, 130), MAT.Concrete)
	local u = part(m, "Unidad", V(1.7, 1.4, 1.0), c * CF(0, 0.92, 0), C3(225, 228, 230), MAT.Metal)
	cil(m, "Rejilla", 0.06, 1.05, c * CF(0.15, 0.92, -0.52) * ANG(0, rad(90), 0), C3(60, 60, 60), MAT.DiamondPlate)
	colocar(m)
end
local function bici(par, F, x, z, color)
	local m = modelo(par, "Bicicleta")
	local c = enSuelo(F, x, z, 0)
	for _, oz in ipairs({ -1.25, 1.25 }) do
		cil(m, "Rueda", 0.18, 2.1, c * CF(0, 1.05, oz), C3(30, 30, 30), MAT.Rubber)
	end
	part(m, "Cuadro", V(0.15, 0.15, 2.4), c * CF(0, 1.5, 0), color, MAT.Metal)
	part(m, "Tubo", V(0.15, 1.2, 0.15), c * CF(0, 1.95, 0.35), color, MAT.Metal)
	part(m, "Asiento", V(0.4, 0.15, 0.7), c * CF(0, 2.6, 0.45), C3(25, 25, 25), MAT.Fabric)
	part(m, "Manubrio", V(1.4, 0.12, 0.12), c * CF(0, 2.65, -1.05), C3(40, 40, 40), MAT.Metal)
	part(m, "Horquilla", V(0.12, 1.6, 0.12), c * CF(0, 1.85, -1.1), color, MAT.Metal)
	part(m, "Pata", V(0.1, 0.12, 0.1), c * CF(0.25, 0.06, 0.2), C3(40, 40, 40), MAT.Metal)
	colocar(m)
end
local function farolPuerta(par, F, casa, y)
	local m = modelo(par, "FarolPuerta")
	local mf = casa:FindFirstChild("MarcoPuerta")
	local base = F * CF(0, y, 0)
	local z = F:PointToObjectSpace(mf.Position).Z - 0.15
	part(m, "Soporte", V(0.6, 0.6, 0.5), F * CF(0, y, z - 0.25), C3(35, 35, 40), MAT.Metal)
	local f = part(m, "Lampara", V(0.9, 0.7, 0.9), F * CF(0, y - 0.55, z - 0.6), C3(255, 236, 190), MAT.Neon)
	luz(f, C3(255, 205, 140), 1.1, 12)
	colocar(m, { casa })
end
local function solares(par, casa, F)
	local m = modelo(par, "PanelesSolares")
	for _, t in ipairs(casa:GetChildren()) do
		if t.Name == "Tejado" and F:PointToObjectSpace(t.Position).Z < 0 and t.Size.X > 12 then
			for _, ox in ipairs({ -3.4, 0, 3.4 }) do
				part(m, "Panel", V(3.0, 0.12, 3.8), t.CFrame * CF(ox, 0.42, 0.2), C3(28, 38, 70), MAT.Glass, { Reflectance = 0.15 })
				part(m, "Marco", V(3.1, 0.08, 3.9), t.CFrame * CF(ox, 0.36, 0.2), C3(200, 200, 205), MAT.Metal)
			end
		end
	end
	colocar(m, { casa })
end

local function decorarCasa(casa, i)
	local F, S = marcoCasa(casa)
	local W, H, D = S.X, S.Y, S.Z
	local rng = Random.new(1000 + i)
	local par = modelo(EXT, casa.Name)
	local esc = casa:FindFirstChild("Escalon")
	if esc then
		local m = modelo(par, "Tapete")
		part(m, "Tapete", V(3.2, 0.06, 1.2), esc.CFrame * CF(0, 0.33, -0.2), C3(150, 70, 55), MAT.Fabric)
		colocar(m, { casa })
	end
	camino(par, F, H, D)
	maceta(par, F, -3.35, -D / 2 - 1.45, D)
	maceta(par, F, 3.35, -D / 2 - 1.45, D)
	jardin(par, F, -W / 2 + 0.6, -4.25, -D / 2 - 1.35, rng)
	jardin(par, F, 4.25, W / 2 - 0.6, -D / 2 - 1.35, rng)
	local nombre = ({ Casa1 = "MAX", Casa2 = "LEO", Panaderia = "PAN" })[casa.Name] or ("N°" .. i)
	if casa.Name ~= "Panaderia" then buzon(par, F, 3.4, -D / 2 - 10.0, nombre) end
	basureros(par, F, W / 2 + 1.25, -D / 2 + 2.2)
	aire(par, F, -W / 2 - 1.3, D / 2 - 2.6)
	local mp = casa:FindFirstChild("MarcoPuerta")
	if mp then farolPuerta(par, F, casa, F:PointToObjectSpace(mp.Position).Y + mp.Size.Y / 2 + 0.6) end
	if i % 3 == 1 or casa.Name == "Casa1" then solares(par, casa, F) end
	if casa.Name == "Casa1" then bici(par, F, -W / 2 - 1.1, -D / 2 + 2.6, C3(40, 170, 200)) end
	if casa.Name == "Casa2" then bici(par, F, -W / 2 - 1.1, -D / 2 + 2.6, C3(230, 80, 60)) end
end

-- ===================== muros huecos =====================
-- Cambia el muro macizo por 4 paredes de 0.6 con huecos para puerta y ventanas, piso y techo.
local function rects(w, h, huecos) -- rectángulos que cubren [-w/2,w/2]x[-h/2,h/2] menos los huecos
	local ys = { -h / 2, h / 2 }
	for _, q in ipairs(huecos) do table.insert(ys, math.clamp(q[3], -h / 2, h / 2)); table.insert(ys, math.clamp(q[4], -h / 2, h / 2)) end
	table.sort(ys)
	local out = {}
	for k = 1, #ys - 1 do
		local y0, y1 = ys[k], ys[k + 1]
		if y1 - y0 > 0.01 then
			local ym = (y0 + y1) / 2
			local xs = {}
			for _, q in ipairs(huecos) do if ym > q[3] and ym < q[4] then table.insert(xs, { q[1], q[2] }) end end
			table.sort(xs, function(a, b) return a[1] < b[1] end)
			local x = -w / 2
			for _, s in ipairs(xs) do
				if s[1] - x > 0.01 then table.insert(out, { x, s[1], y0, y1 }) end
				x = math.max(x, s[2])
			end
			if w / 2 - x > 0.01 then table.insert(out, { x, w / 2, y0, y1 }) end
		end
	end
	return out
end
local function vaciar(casa, colorPared, colorPiso, alturaTecho)
	local mu = casa.Muros
	local F, S = mu.CFrame, mu.Size
	local W, H, D, t = S.X, S.Y, S.Z, 0.6
	local m = modelo(INT, casa.Name .. "_Paredes")
	-- huecos: {cara, u0,u1, v0,v1}
	local huecos = { F = {}, B = {}, L = {}, R = {} }
	for _, p in ipairs(casa:GetChildren()) do
		if p.Name == "Vidrio" or p.Name == "Puerta" then
			local l = F:PointToObjectSpace(p.Position)
			local hw = (p.Name == "Puerta") and 2.0 or 1.7
			local hh = (p.Name == "Puerta") and 3.5 or 1.7
			local cara, u
			if math.abs(l.Z + D / 2) < 0.6 then cara, u = "F", l.X
			elseif math.abs(l.Z - D / 2) < 0.6 then cara, u = "B", -l.X
			elseif math.abs(l.X + W / 2) < 0.6 then cara, u = "L", -l.Z
			elseif math.abs(l.X - W / 2) < 0.6 then cara, u = "R", l.Z end
			if cara then table.insert(huecos[cara], { u - hw, u + hw, l.Y - hh, l.Y + hh }) end
			if p.Name == "Vidrio" then p.Material = MAT.SmoothPlastic; p.Transparency = 0.55 end
		end
	end
	local function pared(cara, ancho, cfCentro)
		for _, r in ipairs(rects(ancho, H, huecos[cara])) do
			local w, h = r[2] - r[1], r[4] - r[3]
			part(m, "Pared", V(w, h, t), cfCentro * CF((r[1] + r[2]) / 2, (r[3] + r[4]) / 2, 0), colorPared, MAT.SmoothPlastic)
		end
	end
	pared("F", W, F * CF(0, 0, -D / 2 + t / 2))
	pared("B", W, F * CF(0, 0, D / 2 - t / 2) * ANG(0, math.pi, 0))
	pared("L", D - 2 * t, F * CF(-W / 2 + t / 2, 0, 0) * ANG(0, math.pi / 2, 0))
	pared("R", D - 2 * t, F * CF(W / 2 - t / 2, 0, 0) * ANG(0, -math.pi / 2, 0))
	-- la cara exterior conserva el color del muro original
	for _, p in ipairs(m:GetChildren()) do p.Color = mu.Color; p.Material = mu.Material end
	-- revestimiento interior (otra capa fina de color distinto, por dentro)
	local m2 = modelo(INT, casa.Name .. "_Interior")
	for _, p in ipairs(m:GetChildren()) do
		local c = p:Clone(); c.Size = V(p.Size.X, p.Size.Y, 0.05)
		c.CFrame = p.CFrame * CF(0, 0, t / 2 - 0.005) -- asoma 0.02 por la cara interior (+Z local)
		c.Color = colorPared; c.Material = MAT.SmoothPlastic; c.Name = "Revestimiento"; c.Parent = m
	end
	local yP = -H / 2 + 0.05
	part(m2, "Piso", V(W - 2 * t, 0.1, D - 2 * t), F * CF(0, yP, 0), colorPiso, MAT.WoodPlanks)
	local techoY = alturaTecho or (H / 2 - 0.2)
	part(m2, "Techo", V(W - 2 * t, 0.4, D - 2 * t), F * CF(0, techoY, 0), C3(245, 243, 238), MAT.SmoothPlastic)
	-- guardar el muro macizo y abrir la puerta hacia adentro (bisagra a la derecha)
	local orig = RAIZ.Original:FindFirstChild(casa.Name) or modelo(RAIZ.Original, casa.Name)
	mu.Parent = orig
	local pu = casa:FindFirstChild("Puerta")
	if pu then
		local pom = casa:FindFirstChild("Pomo")
		local l = F:PointToObjectSpace(pu.Position)
		local cerrada = pu.CFrame
		pu.CFrame = F * CF(2.0 - 0.2, l.Y, -D / 2 + t + 2.05) * ANG(0, math.pi / 2, 0)
		if pom then pom.CFrame = pu.CFrame * cerrada:ToObjectSpace(pom.CFrame) end
	end
	return F, W, H, D, t, -H / 2 + 0.1, m2
end

-- ===================== muebles (cf = centro en el piso; el frente del mueble mira a -Z) =====================
local MADERA, MADERA_OSC = C3(176, 130, 88), C3(110, 78, 52)
local function sofa(par, cf, largo, color)
	local m = modelo(par, "Sofa")
	part(m, "Base", V(largo, 1.0, 2.6), cf * CF(0, 0.6, 0), color:Lerp(C3(0, 0, 0), 0.2), MAT.Fabric)
	part(m, "Cojines", V(largo - 1.2, 0.45, 2.1), cf * CF(0, 1.32, -0.15), color, MAT.Fabric)
	part(m, "Respaldo", V(largo, 1.7, 0.6), cf * CF(0, 1.95, 1.0), color:Lerp(C3(0, 0, 0), 0.1), MAT.Fabric)
	for _, s in ipairs({ -1, 1 }) do part(m, "Brazo", V(0.6, 1.0, 2.6), cf * CF(s * (largo / 2 - 0.3), 1.6, 0), color:Lerp(C3(0, 0, 0), 0.2), MAT.Fabric) end
	part(m, "Cojin", V(1.0, 0.9, 0.3), cf * CF(-largo / 2 + 1.2, 1.95, 0.55) * ANG(rad(-15), 0, 0), C3(250, 200, 90), MAT.Fabric)
	part(m, "Cojin", V(1.0, 0.9, 0.3), cf * CF(largo / 2 - 1.2, 1.95, 0.55) * ANG(rad(-15), 0, 0), C3(120, 190, 200), MAT.Fabric)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		part(m, "Pata", V(0.2, 0.1, 0.2), cf * CF(sx * (largo / 2 - 0.3), 0.05, sz * 1.1), C3(40, 30, 25), MAT.Wood)
	end end
	return m
end
local function mesaBaja(par, cf, w, d)
	local m = modelo(par, "MesaCentro")
	part(m, "Tablero", V(w, 0.25, d), cf * CF(0, 1.2, 0), MADERA, MAT.Wood)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		part(m, "Pata", V(0.2, 1.07, 0.2), cf * CF(sx * (w / 2 - 0.25), 0.535, sz * (d / 2 - 0.25)), MADERA_OSC, MAT.Wood)
	end end
	part(m, "Revista", V(0.9, 0.06, 1.2), cf * CF(-0.5, 1.355, 0.1) * ANG(0, rad(12), 0), C3(230, 80, 80), MAT.SmoothPlastic)
	cil(m, "Taza", 0.5, 0.4, cf * CF(0.7, 1.575, -0.2) * ANG(0, 0, rad(90)), C3(250, 250, 250), MAT.SmoothPlastic)
	return m
end
local function tv(par, cf, w)
	local m = modelo(par, "MuebleTV")
	part(m, "Mueble", V(w, 1.3, 1.4), cf * CF(0, 0.65, 0), C3(240, 236, 228), MAT.Wood)
	part(m, "Zocalo", V(w - 0.2, 0.08, 1.3), cf * CF(0, 1.34, 0), MADERA_OSC, MAT.Wood)
	local tw = math.min(w - 0.8, 4.2)
	part(m, "Pie", V(0.8, 0.3, 0.6), cf * CF(0, 1.53, 0.1), C3(30, 30, 32), MAT.Metal)
	part(m, "Soporte", V(0.25, 0.5, 0.25), cf * CF(0, 1.93, 0.1), C3(30, 30, 32), MAT.Metal)
	local p = part(m, "Pantalla", V(tw, tw * 0.58, 0.18), cf * CF(0, 2.18 + tw * 0.29, 0.1), C3(15, 15, 20), MAT.Glass, { Reflectance = 0.2 })
	part(m, "Consola", V(1.0, 0.25, 0.8), cf * CF(w / 2 - 0.8, 1.505, -0.1), C3(245, 245, 245), MAT.SmoothPlastic)
	return m
end
local function alfombra(par, cf, w, d, color)
	local m = modelo(par, "Alfombra")
	part(m, "Alfombra", V(w, 0.04, d), cf * CF(0, 0.02, 0), color, MAT.Fabric)
	part(m, "Borde", V(w - 0.6, 0.045, d - 0.6), cf * CF(0, 0.025, 0), color:Lerp(C3(255, 255, 255), 0.35), MAT.Fabric)
	return m
end
local function planta(par, cf, alto)
	local m = modelo(par, "Planta")
	cil(m, "Maceta", 1.1, 1.2, cf * CF(0, 0.55, 0) * ANG(0, 0, rad(90)), C3(235, 230, 222), MAT.Concrete)
	bola(m, "Hojas", alto or 1.8, cf * CF(0, 1.1 + (alto or 1.8) / 2, 0), C3(70, 145, 75), MAT.LeafyGrass)
	return m
end
local function lamparaPie(par, cf)
	local m = modelo(par, "LamparaPie")
	cil(m, "Base", 0.15, 1.0, cf * CF(0, 0.075, 0) * ANG(0, 0, rad(90)), C3(40, 40, 40), MAT.Metal)
	part(m, "Poste", V(0.15, 4.4, 0.15), cf * CF(0, 2.35, 0), C3(40, 40, 40), MAT.Metal)
	local p = cil(m, "Pantalla", 1.0, 1.3, cf * CF(0, 4.9, 0) * ANG(0, 0, rad(90)), C3(255, 240, 210), MAT.Fabric)
	luz(p, C3(255, 215, 165), 0.9, 12)
	return m
end
local function librero(par, cf, w, alto, rng)
	local m = modelo(par, "Librero")
	local cols = { C3(200, 70, 60), C3(60, 110, 180), C3(240, 200, 80), C3(90, 160, 100), C3(230, 230, 230), C3(150, 90, 160) }
	part(m, "Fondo", V(w, alto, 0.15), cf * CF(0, alto / 2, 0.475), C3(235, 232, 225), MAT.Wood)
	for _, s in ipairs({ -1, 1 }) do part(m, "Lado", V(0.15, alto, 1.1), cf * CF(s * (w / 2 - 0.075), alto / 2, 0), C3(235, 232, 225), MAT.Wood) end
	local nivel = 4
	for k = 0, nivel do
		local y = 0.1 + k * (alto - 0.2) / nivel
		part(m, "Repisa", V(w - 0.3, 0.12, 0.95), cf * CF(0, y, 0.0), C3(235, 232, 225), MAT.Wood)
		if k < nivel then
			local x = -w / 2 + 0.35
			while x < w / 2 - 0.6 do
				local bw = 0.2 + rng:NextNumber() * 0.2
				local bh = 0.7 + rng:NextNumber() * 0.25
				if rng:NextNumber() < 0.85 then
					part(m, "Libro", V(bw, bh, 0.7), cf * CF(x + bw / 2, y + 0.06 + bh / 2, 0.05), cols[rng:NextInteger(1, #cols)], MAT.SmoothPlastic)
				end
				x = x + bw + 0.03
			end
		end
	end
	return m
end
local function cuadro(par, cf, w, h, color) -- cf = centro en la pared (frente hacia -Z)
	local m = modelo(par, "Cuadro")
	part(m, "Marco", V(w, h, 0.12), cf, C3(40, 35, 30), MAT.Wood)
	part(m, "Lienzo", V(w - 0.3, h - 0.3, 0.05), cf * CF(0, 0, -0.07), color, MAT.SmoothPlastic)
	part(m, "Forma", V((w - 0.3) * 0.45, (h - 0.3) * 0.45, 0.05), cf * CF(w * 0.12, -h * 0.08, -0.1), color:Lerp(C3(255, 255, 255), 0.55), MAT.SmoothPlastic)
	return m
end
local function lamparaTecho(par, cf, largo, color) -- cf = punto del techo
	local m = modelo(par, "LamparaTecho")
	part(m, "Cable", V(0.08, largo, 0.08), cf * CF(0, -largo / 2, 0), C3(30, 30, 30), MAT.SmoothPlastic)
	local p = cil(m, "Campana", 0.7, 1.4, cf * CF(0, -largo - 0.35, 0) * ANG(0, 0, rad(90)), color or C3(40, 40, 45), MAT.Metal)
	local b = bola(m, "Foco", 0.5, cf * CF(0, -largo - 0.75, 0), C3(255, 240, 210), MAT.Neon)
	luz(b, C3(255, 216, 170), 1.6, 18)
	return m
end
local function cocina(par, cf, largo, conFregadero)
	local m = modelo(par, "Cocina")
	part(m, "Muebles", V(largo, 2.6, 1.8), cf * CF(0, 1.3, 0), C3(245, 245, 242), MAT.SmoothPlastic)
	part(m, "Zocalo", V(largo, 0.3, 1.6), cf * CF(0, 0.15, 0.05), C3(60, 60, 62), MAT.SmoothPlastic)
	part(m, "Encimera", V(largo + 0.1, 0.2, 1.9), cf * CF(0, 2.7, 0), C3(70, 72, 76), MAT.Granite)
	local n = math.floor(largo / 1.8)
	for k = 0, n - 1 do
		local x = -largo / 2 + (k + 0.5) * largo / n
		part(m, "Tirador", V(0.7, 0.08, 0.06), cf * CF(x, 2.25, -0.92), C3(60, 60, 60), MAT.Metal)
		part(m, "Junta", V(0.04, 2.2, 0.04), cf * CF(x + largo / n / 2, 1.4, -0.91), C3(210, 210, 210), MAT.SmoothPlastic)
	end
	-- anafe
	part(m, "Anafe", V(2.0, 0.06, 1.4), cf * CF(largo / 2 - 1.4, 2.83, 0), C3(20, 20, 22), MAT.Glass)
	for _, o in ipairs({ { -0.45, -0.3 }, { 0.45, -0.3 }, { -0.45, 0.35 }, { 0.45, 0.35 } }) do
		cil(m, "Hornalla", 0.04, 0.5, cf * CF(largo / 2 - 1.4 + o[1], 2.87, o[2]) * ANG(0, 0, rad(90)), C3(80, 80, 85), MAT.Metal)
	end
	if conFregadero then
		part(m, "Fregadero", V(1.8, 0.08, 1.2), cf * CF(-largo / 2 + 1.6, 2.81, 0), C3(190, 195, 200), MAT.Metal)
		part(m, "Grifo", V(0.15, 0.9, 0.15), cf * CF(-largo / 2 + 1.6, 3.25, 0.55), C3(190, 195, 200), MAT.Metal)
		part(m, "Pico", V(0.15, 0.15, 0.6), cf * CF(-largo / 2 + 1.6, 3.65, 0.3), C3(190, 195, 200), MAT.Metal)
	end
	cil(m, "Olla", 0.6, 0.8, cf * CF(largo / 2 - 1.85, 3.16, -0.3) * ANG(0, 0, rad(90)), C3(200, 70, 60), MAT.Metal)
	part(m, "Tabla", V(1.2, 0.1, 0.8), cf * CF(0, 2.85, -0.1), MADERA, MAT.Wood)
	return m
end
local function alacenas(par, cf, largo) -- cf en el piso, pegado a la pared
	local m = modelo(par, "Alacenas")
	part(m, "Alacena", V(largo, 1.9, 1.1), cf * CF(0, 5.9, 0.35), C3(245, 245, 242), MAT.SmoothPlastic)
	local n = math.floor(largo / 1.8)
	for k = 0, n - 1 do
		local x = -largo / 2 + (k + 0.5) * largo / n
		part(m, "Tirador", V(0.06, 0.5, 0.06), cf * CF(x + 0.6, 5.5, -0.23), C3(60, 60, 60), MAT.Metal)
	end
	return m
end
local function heladera(par, cf)
	local m = modelo(par, "Heladera")
	part(m, "Cuerpo", V(2.2, 5.6, 2.0), cf * CF(0, 2.8, 0), C3(215, 220, 225), MAT.Metal)
	part(m, "Linea", V(2.22, 0.06, 2.02), cf * CF(0, 3.6, 0), C3(150, 155, 160), MAT.Metal)
	part(m, "Manija", V(0.1, 1.2, 0.12), cf * CF(0.85, 4.4, -1.06), C3(90, 90, 95), MAT.Metal)
	part(m, "Manija", V(0.1, 1.2, 0.12), cf * CF(0.85, 2.8, -1.06), C3(90, 90, 95), MAT.Metal)
	part(m, "Iman", V(0.4, 0.4, 0.04), cf * CF(-0.4, 4.6, -1.02), C3(250, 200, 60), MAT.SmoothPlastic)
	return m
end
local function silla(par, cf, color)
	local m = modelo(par, "Silla")
	part(m, "Asiento", V(1.4, 0.2, 1.4), cf * CF(0, 2.0, 0), color or MADERA, MAT.Wood)
	part(m, "Respaldo", V(1.4, 1.6, 0.2), cf * CF(0, 2.9, 0.6), color or MADERA, MAT.Wood)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		part(m, "Pata", V(0.16, 1.9, 0.16), cf * CF(sx * 0.55, 0.95, sz * 0.55), C3(40, 40, 42), MAT.Metal)
	end end
	return m
end
local function mesa(par, cf, w, d, alto)
	local m = modelo(par, "Mesa")
	alto = alto or 2.8
	part(m, "Tablero", V(w, 0.25, d), cf * CF(0, alto - 0.125, 0), MADERA, MAT.Wood)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		part(m, "Pata", V(0.22, alto - 0.25, 0.22), cf * CF(sx * (w / 2 - 0.3), (alto - 0.25) / 2, sz * (d / 2 - 0.3)), C3(40, 40, 42), MAT.Metal)
	end end
	return m
end
local function mesaRedonda(par, cf, d)
	local m = modelo(par, "MesaRedonda")
	cil(m, "Tablero", 0.2, d, cf * CF(0, 2.7, 0) * ANG(0, 0, rad(90)), C3(250, 248, 242), MAT.Marble)
	part(m, "Pie", V(0.25, 2.6, 0.25), cf * CF(0, 1.3, 0), C3(40, 40, 42), MAT.Metal)
	cil(m, "Base", 0.1, 1.2, cf * CF(0, 0.05, 0) * ANG(0, 0, rad(90)), C3(40, 40, 42), MAT.Metal)
	cil(m, "Taza", 0.45, 0.4, cf * CF(0.3, 3.03, 0) * ANG(0, 0, rad(90)), C3(250, 250, 250), MAT.SmoothPlastic)
	return m
end
local function cama(par, cf, ancho, colorManta) -- cabecera en +Z
	local m = modelo(par, "Cama")
	part(m, "Base", V(ancho, 0.9, 7.0), cf * CF(0, 0.55, 0), MADERA, MAT.Wood)
	part(m, "Colchon", V(ancho - 0.2, 0.7, 6.8), cf * CF(0, 1.35, 0), C3(250, 250, 250), MAT.Fabric)
	part(m, "Manta", V(ancho, 0.25, 4.4), cf * CF(0, 1.78, -1.2), colorManta, MAT.Fabric)
	part(m, "Doblez", V(ancho, 0.3, 0.6), cf * CF(0, 1.83, 1.2), C3(250, 250, 250), MAT.Fabric)
	part(m, "Almohada", V(ancho - 0.8, 0.5, 1.2), cf * CF(0, 1.95, 2.6), C3(245, 245, 250), MAT.Fabric)
	part(m, "Cabecera", V(ancho + 0.2, 3.2, 0.35), cf * CF(0, 1.6, 3.65), MADERA_OSC, MAT.Wood)
	return m
end
local function mesita(par, cf)
	local m = modelo(par, "MesaDeNoche")
	part(m, "Mueble", V(1.5, 1.8, 1.4), cf * CF(0, 0.9, 0), C3(240, 236, 228), MAT.Wood)
	part(m, "Cajon", V(1.2, 0.5, 0.05), cf * CF(0, 1.3, -0.72), MADERA, MAT.Wood)
	cil(m, "BaseLampara", 0.6, 0.5, cf * CF(0, 2.1, 0) * ANG(0, 0, rad(90)), C3(60, 60, 60), MAT.Metal)
	local p = cil(m, "Pantalla", 0.7, 0.9, cf * CF(0, 2.75, 0) * ANG(0, 0, rad(90)), C3(255, 235, 200), MAT.Fabric)
	luz(p, C3(255, 210, 160), 0.7, 9)
	return m
end
local function escritorioGamer(par, cf, w)
	local m = modelo(par, "EscritorioGamer")
	part(m, "Tablero", V(w, 0.2, 2.2), cf * CF(0, 2.6, 0), C3(30, 30, 34), MAT.SmoothPlastic)
	for _, s in ipairs({ -1, 1 }) do part(m, "Pata", V(0.3, 2.5, 1.8), cf * CF(s * (w / 2 - 0.3), 1.25, 0), C3(30, 30, 34), MAT.Metal) end
	part(m, "Led", V(w - 0.6, 0.06, 0.06), cf * CF(0, 2.47, -1.05), C3(170, 80, 255), MAT.Neon)
	for _, ox in ipairs({ -1.3, 1.3 }) do
		part(m, "Pie", V(0.2, 0.7, 0.2), cf * CF(ox, 3.05, 0.5), C3(25, 25, 25), MAT.Metal)
		local mon = part(m, "Monitor", V(2.4, 1.45, 0.15), cf * CF(ox, 3.95, 0.45) * ANG(0, rad(ox > 0 and -12 or 12), 0), C3(15, 15, 20), MAT.SmoothPlastic)
		part(m, "Imagen", V(2.2, 1.25, 0.04), mon.CFrame * CF(0, 0, -0.09), ox > 0 and C3(80, 170, 255) or C3(90, 210, 120), MAT.Neon, { Transparency = 0.25 })
	end
	part(m, "Teclado", V(1.8, 0.08, 0.6), cf * CF(0, 2.74, -0.5), C3(20, 20, 22), MAT.SmoothPlastic)
	part(m, "Mouse", V(0.25, 0.08, 0.4), cf * CF(1.3, 2.74, -0.5), C3(20, 20, 22), MAT.SmoothPlastic)
	part(m, "Torre", V(0.9, 2.0, 1.9), cf * CF(w / 2 - 0.95, 1.0, 0.05), C3(25, 25, 28), MAT.SmoothPlastic)
	part(m, "LuzTorre", V(0.05, 1.6, 1.5), cf * CF(w / 2 - 1.42, 1.0, 0.05), C3(80, 220, 255), MAT.Neon)
	return m
end
local function sillaGamer(par, cf)
	local m = modelo(par, "SillaGamer")
	cil(m, "Base", 0.12, 1.6, cf * CF(0, 0.2, 0) * ANG(0, 0, rad(90)), C3(25, 25, 25), MAT.Metal)
	part(m, "Columna", V(0.25, 1.5, 0.25), cf * CF(0, 1.0, 0), C3(40, 40, 40), MAT.Metal)
	part(m, "Asiento", V(1.7, 0.4, 1.7), cf * CF(0, 1.95, 0), C3(30, 30, 34), MAT.Fabric)
	part(m, "Respaldo", V(1.6, 2.6, 0.35), cf * CF(0, 3.4, 0.75), C3(30, 30, 34), MAT.Fabric)
	part(m, "Franja", V(0.4, 2.4, 0.37), cf * CF(0, 3.45, 0.75), C3(170, 80, 255), MAT.Fabric)
	return m
end
local function ropero(par, cf, w)
	local m = modelo(par, "Ropero")
	part(m, "Cuerpo", V(w, 6.0, 1.8), cf * CF(0, 3.0, 0), C3(240, 236, 228), MAT.Wood)
	part(m, "Division", V(0.05, 5.6, 0.04), cf * CF(0, 3.0, -0.92), MADERA, MAT.Wood)
	for _, s in ipairs({ -1, 1 }) do part(m, "Manija", V(0.08, 1.0, 0.08), cf * CF(s * 0.25, 3.2, -0.95), C3(70, 70, 70), MAT.Metal) end
	return m
end
local function puf(par, cf, color)
	local m = modelo(par, "Puf")
	local p = bola(m, "Puf", 2.1, cf * CF(0, 0.95, 0), color, MAT.Fabric)
	p.Size = V(2.2, 1.9, 2.2)
	return m
end
local function baranda(par, cf, largo) -- cf en el borde del piso
	local m = modelo(par, "Baranda")
	part(m, "Pasamanos", V(largo, 0.2, 0.25), cf * CF(0, 3.2, 0), C3(40, 40, 42), MAT.Metal)
	local n = math.floor(largo / 1.2)
	for k = 0, n do
		part(m, "Barrote", V(0.12, 3.1, 0.12), cf * CF(-largo / 2 + 0.15 + k * (largo - 0.3) / n, 1.55, 0), C3(40, 40, 42), MAT.Metal)
	end
	return m
end

-- ===================== Casa de Max (Casa1, 2 pisos) =====================
local function casaMax()
	local casa = workspace.Pueblo.Casa1
	local F, W, H, D, t, y0, mi = vaciar(casa, C3(242, 238, 230), C3(170, 120, 80))
	local par = modelo(INT, "CasaMax")
	local rng = Random.new(77)
	local xi, zi = W / 2 - t, D / 2 - t -- 7.4, 5.9
	local function L(x, y, z, yaw) return F * CF(x, y0 + y, z) * ANG(0, yaw or 0, 0) end
	-- losa del 2º piso (hueco para la escalera)
	local yLosa = 0.9 -- centro local; piso de arriba en 1.2
	local hx0, hx1, hz0 = -6.2, 0.8, 3.3
	part(mi, "Losa", V(2 * xi, 0.6, hz0 + zi), F * CF(0, yLosa, (-zi + hz0) / 2), C3(170, 120, 80), MAT.WoodPlanks)
	part(mi, "Losa", V(hx0 + xi, 0.6, zi - hz0), F * CF((-xi + hx0) / 2, yLosa, (hz0 + zi) / 2), C3(170, 120, 80), MAT.WoodPlanks)
	part(mi, "Losa", V(xi - hx1, 0.6, zi - hz0), F * CF((hx1 + xi) / 2, yLosa, (hz0 + zi) / 2), C3(170, 120, 80), MAT.WoodPlanks)
	part(mi, "CieloRaso", V(2 * xi, 0.05, hz0 + zi), F * CF(0, yLosa - 0.32, (-zi + hz0) / 2), C3(245, 243, 238), MAT.SmoothPlastic)
	-- escalera: sube de x=4 (planta baja) hacia -x hasta el piso de arriba, pegada a la pared del fondo
	local subir = (yLosa + 0.3) - (-H / 2 + 0.1) -- 9.1
	local n = 12
	local paso = subir / n
	local esc = modelo(par, "Escalera")
	for k = 1, n do
		local x = 4.0 - (k - 0.5) * 0.85
		local h = k * paso
		part(esc, "Escalon", V(0.85, h, 2.5), F * CF(x, -H / 2 + 0.1 + h / 2, zi - 1.25), MADERA, MAT.Wood)
	end
	baranda(esc, F * CF((hx0 + 2.0 + hx1) / 2, yLosa + 0.3, hz0 - 0.15), hx1 - hx0 - 2.0)
	-- PLANTA BAJA: sala (izquierda) y cocina-comedor (derecha)
	alfombra(par, L(-4.6, 0, -2.0), 5.4, 5.0, C3(90, 120, 160))
	sofa(par, L(-4.6, 0, -4.45, math.pi), 5.2, C3(70, 90, 130))
	mesaBaja(par, L(-4.6, 0, -1.6), 3.0, 1.6)
	tv(par, L(-4.6, 0, 2.3), 5.0)
	planta(par, L(-6.7, 0, 0.4), 1.4)
	cocina(par, L(xi - 0.9, 0, -1.0, math.pi / 2), 6.8, true)
	alacenas(par, L(xi - 0.9, 0, -3.4, math.pi / 2), 1.8)
	heladera(par, L(xi - 1.1, 0, 4.6, math.pi / 2))
	mesa(par, L(3.0, 0, -0.2), 2.2, 3.4)
	for _, z in ipairs({ -1.0, 0.6 }) do
		silla(par, L(1.4, 0, z, -math.pi / 2), C3(230, 225, 215))
		silla(par, L(4.6, 0, z, math.pi / 2), C3(230, 225, 215))
	end
	lamparaTecho(par, F * CF(-4.0, yLosa - 0.35, -1.5), 1.3)
	lamparaTecho(par, F * CF(3.0, yLosa - 0.35, -1.2), 1.3, C3(240, 240, 240))
	-- PISO DE ARRIBA: cuarto de Max
	local y1 = yLosa + 0.3
	local function A(x, y, z, yaw) return F * CF(x, y1 + y, z) * ANG(0, yaw or 0, 0) end
	cama(par, A(4.6, 0, 2.0), 4.2, C3(110, 70, 160))
	mesita(par, A(1.6, 0, 5.0))
	escritorioGamer(par, A(0, 0, -zi + 1.15, math.pi), 5.2)
	sillaGamer(par, A(0, 0, -2.6))
	ropero(par, A(-xi + 0.95, 0, -3.9, -math.pi / 2), 3.0)
	alfombra(par, A(-2.0, 0, -0.6), 5.2, 4.0, C3(200, 170, 120))
	puf(par, A(-3.6, 0, 0.4), C3(250, 200, 70))
	planta(par, A(xi - 0.9, 0, -zi + 0.9), 1.5)
	cuadro(par, F * CF(xi - 0.07, y1 + 3.8, 3.0) * ANG(0, -math.pi / 2, 0) * ANG(0, math.pi, 0), 2.4, 1.6, C3(80, 150, 230))
	lamparaTecho(par, F * CF(1.0, H / 2 - 0.4, 0.5), 0.9)
	return par
end

-- ===================== Casa de Leo (Casa2, 1 piso) =====================
local function casaLeo()
	local casa = workspace.Pueblo.Casa2
	local F, W, H, D, t, y0, mi = vaciar(casa, C3(236, 240, 244), C3(190, 150, 110))
	local par = modelo(INT, "CasaLeo")
	local xi, zi = W / 2 - t, D / 2 - t -- 8.4, 5.9
	local function L(x, y, z, yaw) return F * CF(x, y0 + y, z) * ANG(0, yaw or 0, 0) end
	alfombra(par, L(-4.6, 0, -0.8), 6.0, 5.6, C3(220, 120, 90))
	tv(par, L(-5.4, 0, -zi + 0.75, math.pi), 4.4)
	sofa(par, L(-4.8, 0, 2.6), 5.8, C3(230, 160, 70))
	mesaBaja(par, L(-4.8, 0, -0.4), 3.0, 1.6)
	planta(par, L(-xi + 0.8, 0, zi - 0.8), 2.0)
	librero(par, L(-1.1, 0, zi - 0.6), 2.4, 5.4, Random.new(5))
	cocina(par, L(4.6, 0, zi - 0.95), 7.4, true)
	alacenas(par, L(4.6, 0, zi - 0.95), 5.4)
	heladera(par, L(xi - 1.1, 0, 2.9, math.pi / 2))
	cama(par, L(xi - 2.25, 0, -2.0, math.pi), 4.0, C3(230, 90, 70)) -- cabecera contra el frente
	mesita(par, L(xi - 5.2, 0, -zi + 0.75))
	mesa(par, L(2.4, 0, 0.6), 2.4, 2.4)
	silla(par, L(2.4, 0, 2.2, 0), C3(240, 240, 240))
	silla(par, L(2.4, 0, -1.0, math.pi), C3(240, 240, 240))
	lamparaPie(par, L(-2.6, 0, -zi + 0.8))
	cuadro(par, F * CF(-4.8, y0 + 5.2, zi - 0.07) * ANG(0, math.pi, 0), 3.0, 1.8, C3(90, 170, 120))
	lamparaTecho(par, F * CF(-4.2, H / 2 - 0.4, 0.4), 1.2)
	lamparaTecho(par, F * CF(3.8, H / 2 - 0.4, 1.0), 1.2, C3(240, 240, 240))
	return par
end

-- ===================== Panadería-cafetería =====================
local function panaderia()
	local casa = workspace.Pueblo.Panaderia
	local F, W, H, D, t, y0, mi = vaciar(casa, C3(250, 240, 222), C3(150, 105, 70))
	local par = modelo(INT, "Cafeteria")
	local xi, zi = W / 2 - t, D / 2 - t -- 9.4, 7.4
	local function L(x, y, z, yaw) return F * CF(x, y0 + y, z) * ANG(0, yaw or 0, 0) end
	-- mostrador con vitrina
	local mo = modelo(par, "Mostrador")
	part(mo, "Mueble", V(11, 3.2, 2.0), L(0, 1.6, 2.4), C3(120, 80, 55), MAT.Wood)
	part(mo, "Frente", V(11.05, 2.6, 0.1), L(0, 1.5, 1.37), C3(245, 240, 230), MAT.WoodPlanks)
	part(mo, "Encimera", V(11.2, 0.2, 2.2), L(0, 3.3, 2.4), C3(240, 240, 238), MAT.Marble)
	part(mo, "Vitrina", V(6.0, 1.4, 1.8), L(-2.0, 4.1, 2.4), C3(220, 240, 250), MAT.SmoothPlastic, { Transparency = 0.6 })
	for k = 0, 5 do
		bola(mo, "Pan", 0.7, L(-4.4 + k * 0.95, 3.75, 2.2), C3(205, 150, 80), MAT.SmoothPlastic)
	end
	for k = 0, 3 do part(mo, "Torta", V(0.8, 0.5, 0.8), L(-4.0 + k * 1.3, 3.65, 2.85), C3(250, 220, 230), MAT.SmoothPlastic) end
	part(mo, "Caja", V(1.2, 0.9, 1.0), L(3.6, 3.85, 2.6), C3(40, 40, 45), MAT.SmoothPlastic)
	part(mo, "PantallaCaja", V(0.9, 0.6, 0.06), L(3.6, 4.6, 2.4) * ANG(rad(-20), 0, 0), C3(80, 200, 255), MAT.Neon)
	-- barra trasera con cafetera
	local ba = modelo(par, "BarraTrasera")
	part(ba, "Mueble", V(12, 2.9, 1.6), L(0, 1.45, zi - 0.8), C3(245, 245, 242), MAT.SmoothPlastic)
	part(ba, "Encimera", V(12.1, 0.2, 1.7), L(0, 3.0, zi - 0.8), C3(70, 72, 76), MAT.Granite)
	part(ba, "Cafetera", V(2.2, 1.6, 1.2), L(-3.0, 3.9, zi - 0.9), C3(190, 195, 200), MAT.Metal)
	part(ba, "Molino", V(0.7, 1.5, 0.7), L(-1.2, 3.85, zi - 0.9), C3(40, 40, 40), MAT.Metal)
	for k = 0, 3 do cil(ba, "Taza", 0.45, 0.45, L(1.0 + k * 0.7, 3.325, zi - 1.0) * ANG(0, 0, rad(90)), C3(250, 250, 250), MAT.SmoothPlastic) end
	-- repisas de pan en la pared del fondo
	for k = 0, 2 do
		part(ba, "Repisa", V(12, 0.2, 1.0), L(0, 4.7 + k * 1.4, zi - 0.5), C3(120, 80, 55), MAT.Wood)
		for j = 0, 8 do
			local cols = { C3(200, 140, 70), C3(170, 110, 55), C3(225, 175, 100) }
			local p = part(ba, "PanRepisa", V(1.0, 0.55, 0.6), L(-5.2 + j * 1.3, 5.08 + k * 1.4, zi - 0.5), cols[(j + k) % 3 + 1], MAT.SmoothPlastic)
		end
	end
	-- pizarra del menú (arriba de las repisas, en la pared del fondo)
	local piz = part(par, "Pizarra", V(7, 1.6, 0.12), L(0, 9.4, zi - 0.06), C3(35, 45, 40), MAT.Slate)
	texto(piz, Enum.NormalId.Front, "CAFÉ · PAN · TORTAS", C3(250, 245, 230))
	-- mesas
	for _, p in ipairs({ { -6.3, -5.2 }, { 6.3, -5.2 }, { -6.3, -1.0 }, { 6.3, -1.0 } }) do
		mesaRedonda(par, L(p[1], 0, p[2]), 2.2)
		silla(par, L(p[1] - 1.9, 0, p[2], -math.pi / 2), C3(60, 60, 62))
		silla(par, L(p[1] + 1.9, 0, p[2], math.pi / 2), C3(60, 60, 62))
	end
	planta(par, L(-xi + 0.8, 0, zi - 0.8), 2.2)
	planta(par, L(xi - 0.8, 0, zi - 0.8), 2.2)
	for _, x in ipairs({ -5, 0, 5 }) do lamparaTecho(par, F * CF(x, H / 2 - 0.4, -2.5), 2.0, C3(50, 50, 55)) end
	lamparaTecho(par, F * CF(0, H / 2 - 0.4, 2.4), 2.6, C3(200, 160, 90))
	return par
end

local function terrazaPanaderia()
	local casa = workspace.Pueblo.Panaderia
	local F, S = marcoCasa(casa)
	local D = S.Z
	for _, x in ipairs({ -6.2, 6.2 }) do
		local m = modelo(EXT:FindFirstChild("Panaderia") or EXT, "MesaTerraza")
		local c = enSuelo(F, x, -D / 2 - 3.6)
		cil(m, "Tablero", 0.2, 2.0, c * CF(0, 2.7, 0) * ANG(0, 0, rad(90)), C3(250, 248, 242), MAT.Marble)
		part(m, "Pie", V(0.25, 2.6, 0.25), c * CF(0, 1.3, 0), C3(40, 40, 42), MAT.Metal)
		cil(m, "Base", 0.1, 1.2, c * CF(0, 0.05, 0) * ANG(0, 0, rad(90)), C3(40, 40, 42), MAT.Metal)
		for _, s in ipairs({ -1, 1 }) do
			local cs = c * CF(s * 1.85, 0, 0) * ANG(0, s * math.pi / 2, 0)
			part(m, "Asiento", V(1.4, 0.2, 1.4), cs * CF(0, 2.0, 0), C3(60, 60, 62), MAT.Metal)
			part(m, "Respaldo", V(1.4, 1.6, 0.2), cs * CF(0, 2.9, 0.6), C3(60, 60, 62), MAT.Metal)
			for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
				part(m, "Pata", V(0.16, 1.9, 0.16), cs * CF(sx * 0.55, 0.95, sz * 0.55), C3(40, 40, 42), MAT.Metal)
			end end
		end
		colocar(m, { casa })
	end
	local m = modelo(EXT:FindFirstChild("Panaderia") or EXT, "Caballete")
	local c = enSuelo(F, 3.4, -D / 2 - 6.2, math.pi)
	local p = part(m, "Pizarra", V(1.8, 2.6, 0.15), c * CF(0, 1.3, 0) * ANG(rad(10), 0, 0), C3(35, 45, 40), MAT.Slate)
	texto(p, Enum.NormalId.Back, "HOY:\nPAN CALIENTE", C3(250, 245, 230))
	part(m, "Pata", V(0.15, 2.6, 0.15), c * CF(0, 1.3, 0.45) * ANG(rad(-10), 0, 0), MADERA, MAT.Wood)
	colocar(m, { casa })
end

function M.construir()
	if workspace:FindFirstChild("PuebloV2") then workspace.PuebloV2:Destroy() end
	RAIZ = { Original = game.ServerStorage:FindFirstChild("PuebloV2_Original") or Instance.new("Folder") }
	RAIZ.Original.Name = "PuebloV2_Original"; RAIZ.Original.Parent = game.ServerStorage
	local f = Instance.new("Folder"); f.Name = "PuebloV2"; f.Parent = workspace
	EXT = Instance.new("Folder"); EXT.Name = "Exteriores"; EXT.Parent = f
	INT = Instance.new("Folder"); INT.Name = "Interiores"; INT.Parent = f
	OMITIDOS = {}
	casaMax(); casaLeo(); panaderia()
	local i = 0
	for _, c in ipairs(workspace.Pueblo:GetChildren()) do
		if c:IsA("Model") and (c.Name:match("^Casa%d+$") or c.Name == "Panaderia" or c.Name == "CasaAbuelaTuca") then
			i = i + 1
			local ok, e = pcall(decorarCasa, c, tonumber(c.Name:match("%d+")) or (20 + i))
			if not ok then warn("EXT", c.Name, e) end
		end
	end
	terrazaPanaderia()
	local n = 0
	for _, p in ipairs(f:GetDescendants()) do if p:IsA("BasePart") then n += 1 end end
	print("PUEBLOV2 listo:", n, "piezas; omitidos por choque:", #OMITIDOS, table.concat(OMITIDOS, ", "))
end

-- Revisión: piezas de muebles que se meten en otros muebles o en paredes (con 0.1 de tolerancia)
function M.revisar()
	local f = workspace.PuebloV2
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude
	local malos, vistos = {}, {}
	for _, mod in ipairs(f.Interiores:GetDescendants()) do
		if mod:IsA("Model") and mod.Parent:IsA("Model") and not mod.Name:match("_") then
			op.FilterDescendantsInstances = { mod, workspace.Terrain }
			for _, p in ipairs(mod:GetDescendants()) do
				if p:IsA("BasePart") then
					local s = p.Size - V(0.2, 0.2, 0.2)
					if s.X > 0 and s.Y > 0 and s.Z > 0 then
						for _, o in ipairs(workspace:GetPartBoundsInBox(p.CFrame, s, op)) do
							local otro = o:FindFirstAncestorWhichIsA("Model")
							local k = mod.Name .. ">" .. (otro and otro.Name or o.Name) .. "." .. o.Name
							if not vistos[k] and o.Name ~= "Piso" and o.Name ~= "Losa" and o.Name ~= "Alfombra" and o.Name ~= "Borde" then
								vistos[k] = true; table.insert(malos, mod.Parent.Name .. ":" .. k)
							end
						end
					end
				end
			end
		end
	end
	print("REVISAR choques:", #malos, table.concat(malos, " | "))
end

-- Cámara de edición para mirar un punto (sin rodaje)
function M.mirar(desde, hacia)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.lookAt(desde, hacia)
	cam.Focus = CFrame.new(hacia)
end
return M
