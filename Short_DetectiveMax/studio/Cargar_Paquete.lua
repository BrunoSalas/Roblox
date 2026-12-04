-- Carga el paquete de scripts del short "Detective Max" (generado por cargar.py)
local RS = game:GetService("ReplicatedStorage")
local P = RS:FindFirstChild("PaqueteDetective") if P then P:Destroy() end
P = Instance.new("Folder") P.Name = "PaqueteDetective" P.Parent = RS
local function mk(cls, n, src) local s = Instance.new(cls) s.Name = n s.Source = src if cls == "LocalScript" then s.Enabled = false end s.Parent = P return s end
mk("ModuleScript", "Constructor", [=====[-- Constructor del set "Casa Noir" (short Detective Max): sala-comedor con cocina, cuarto cerrado con techo,
-- ventana con persiana (franjas de luz), puerta a un pasillo iluminado, lámpara de escritorio, caja de pizza y porción.
-- Todo en workspace.SetDetective. Suelo local y = 0. Nada flota: cada pieza se apoya en el suelo, la pared o un mueble.
local V, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local rad = math.rad
local O = V(600, 300, -500)
local function W(x, y, z) return O + V(x, y, z) end
local old = workspace:FindFirstChild("SetDetective") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetDetective" SET.Parent = workspace
local function carpeta(n, p) local f = Instance.new("Folder") f.Name = n f.Parent = p or SET return f end
local ESTR, MUEB, PROPS, LUCES = carpeta("Estructura"), carpeta("Muebles"), carpeta("Props"), carpeta("Luces")
local function part(nombre, size, cf, color, mat, padre, shape)
	local p = Instance.new("Part") p.Name = nombre p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.CanCollide = true p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = padre or ESTR return p
end
local function wedge(nombre, size, cf, color, mat, padre)
	local p = Instance.new("WedgePart") p.Name = nombre p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.CanCollide = false p.CanTouch = false p.Parent = padre return p
end
-- caja apoyada: centro en x,z, base en y0, de alto h
local function bloque(nombre, x, z, y0, sx, h, sz, color, mat, padre, rotY)
	return part(nombre, V(sx, h, sz), CF(W(x, y0 + h / 2, z)) * CFrame.Angles(0, rad(rotY or 0), 0), color, mat, padre)
end
local function modelo(n, padre) local m = Instance.new("Model") m.Name = n m.Parent = padre return m end

-- ======== paleta ========
local MADERA, MADERA_OSC = C3(150, 104, 66), C3(96, 64, 42)
local PARED, PARED_BAJA, ZOCALO = C3(214, 196, 168), C3(120, 72, 58), C3(232, 222, 205)
local TECHO = C3(236, 230, 218)
local BLANCO = C3(240, 238, 232)

-- ======== cuarto: x -11..11, z -9..11, alto 10 ========
local X0, X1, Z0, Z1, ALTO, GR = -11, 11, -9, 11, 10, 0.6
part("Piso", V(X1 - X0 + 2, 1, Z1 - Z0 + 2), CF(W(0, -0.5, 1)), MADERA, Enum.Material.WoodPlanks)
part("Techo", V(X1 - X0 + 2, 0.6, Z1 - Z0 + 2), CF(W(0, ALTO + 0.3, 1)), TECHO, Enum.Material.Plaster)
-- pared con huecos: lista de rectángulos (u = coordenada a lo largo de la pared, y)
local function pared(nombre, eje, fijo, u0, u1, huecos)
	-- divide en franjas verticales alrededor de los huecos
	local cortes = {u0, u1}
	for _, h in ipairs(huecos) do table.insert(cortes, h.u0) table.insert(cortes, h.u1) end
	table.sort(cortes)
	for i = 1, #cortes - 1 do
		local a, b = cortes[i], cortes[i + 1]
		if b - a > 0.01 then
			local segs = {{0, ALTO}}
			for _, h in ipairs(huecos) do
				if a >= h.u0 - 1e-3 and b <= h.u1 + 1e-3 then segs = {{0, h.y0}, {h.y1, ALTO}} end
			end
			for _, s in ipairs(segs) do
				if s[2] - s[1] > 0.01 then
					local cu, cy, lu, ly = (a + b) / 2, (s[1] + s[2]) / 2, b - a, s[2] - s[1]
					local size = eje == "x" and V(lu, ly, GR) or V(GR, ly, lu)
					local pos = eje == "x" and W(cu, cy, fijo) or W(fijo, cy, cu)
					part(nombre, size, CF(pos), PARED, Enum.Material.Plaster)
				end
			end
		end
	end
end
local PUERTA = {u0 = -7.5, u1 = -2.5, y0 = 0, y1 = 8}
local VENTANA = {u0 = 0, u1 = 5, y0 = 3.4, y1 = 7.8}
pared("ParedFrente", "x", Z0 - GR / 2, X0 - GR, X1 + GR, {PUERTA})
pared("ParedFondo", "x", Z1 + GR / 2, X0 - GR, X1 + GR, {})
pared("ParedIzq", "z", X0 - GR / 2, Z0, Z1, {VENTANA})
pared("ParedDer", "z", X1 + GR / 2, Z0, Z1, {})
-- zócalo y friso (panel bajo de madera oscura con moldura) en las paredes sin muebles
local function friso(x0, x1, z0, z1, salvo)
	local largo = math.max(x1 - x0, z1 - z0)
	local ex = (x1 - x0) > (z1 - z0)
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	local s = ex and V(largo, 3.2, 0.1) or V(0.1, 3.2, largo)
	part("Friso", s, CF(W(cx, 1.6, cz)), PARED_BAJA, Enum.Material.Wood)
	local m = ex and V(largo, 0.16, 0.18) or V(0.18, 0.16, largo)
	part("Moldura", m, CF(W(cx, 3.25, cz)), ZOCALO, Enum.Material.Wood)
end
friso(X0 + 0.05, X0 + 0.15, -9, -0.15) friso(X0 + 0.05, X0 + 0.15, 5.15, 11)
friso(X1 - 0.15, X1 - 0.05, -9, 11)
friso(-2.4, 11, Z0 + 0.05, Z0 + 0.15) friso(-11, -7.6, Z0 + 0.05, Z0 + 0.15)
-- moldura de techo
for _, d in ipairs({{0, Z0 + 0.12, 22, 0.25}, {0, Z1 - 0.12, 22, 0.25}}) do part("Cornisa", V(d[3], 0.35, d[4]), CF(W(d[1], ALTO - 0.18, d[2])), ZOCALO, Enum.Material.Wood) end
for _, d in ipairs({{X0 + 0.12, 1}, {X1 - 0.12, 1}}) do part("Cornisa", V(0.25, 0.35, 20), CF(W(d[1], ALTO - 0.18, d[2])), ZOCALO, Enum.Material.Wood) end

-- ======== puerta y pasillo (z -9..-14) ========
local PA = carpeta("Pasillo", ESTR)
part("PisoPasillo", V(7, 1, 6), CF(W(-5, -0.5, -12)), MADERA_OSC, Enum.Material.WoodPlanks, PA)
part("TechoPasillo", V(7, 0.6, 6), CF(W(-5, 8.6, -12)), TECHO, Enum.Material.Plaster, PA)
part("FondoPasillo", V(7, 9, 0.6), CF(W(-5, 4, -14.6)), C3(242, 226, 196), Enum.Material.Plaster, PA)
part("LadoPasilloI", V(0.6, 9, 6), CF(W(-8.3, 4, -12)), C3(242, 226, 196), Enum.Material.Plaster, PA)
part("LadoPasilloD", V(0.6, 9, 6), CF(W(-1.7, 4, -12)), C3(242, 226, 196), Enum.Material.Plaster, PA)
-- marco de la puerta
for _, x in ipairs({-7.62, -2.38}) do part("MarcoPuerta", V(0.25, 8.1, 0.8), CF(W(x, 4.05, Z0 - 0.3)), BLANCO, Enum.Material.Wood) end
part("DintelPuerta", V(5.5, 0.3, 0.8), CF(W(-5, 8.15, Z0 - 0.3)), BLANCO, Enum.Material.Wood)
-- hoja de la puerta abierta hacia el pasillo (apoyada contra la pared del pasillo)
local hoja = part("HojaPuerta", V(0.22, 7.9, 4.6), CF(W(-7.95, 3.96, -11.6)), C3(118, 70, 46), Enum.Material.Wood, PA)
part("Pomo", V(0.25, 0.25, 0.25), CF(W(-7.75, 3.6, -13.4)), C3(212, 172, 80), Enum.Material.Metal, PA, Enum.PartType.Ball)
-- lámpara del pasillo (contraluz de la entrada)
local lp = part("LamparaPasillo", V(1.2, 0.3, 1.2), CF(W(-5, 8.15, -12.5)), C3(255, 236, 200), Enum.Material.Neon, LUCES, Enum.PartType.Cylinder)
lp.CFrame = CF(W(-5, 8.15, -12.5)) * CFrame.Angles(0, 0, rad(90)) lp.CanCollide = false
local lz = Instance.new("PointLight") lz.Name = "Luz" lz.Color = C3(255, 214, 160) lz.Brightness = 6 lz.Range = 16 lz.Shadows = true lz.Parent = lp
-- contraluz de la puerta: foco del pasillo que apunta a la espalda de quien está en la puerta
local cz = part("LuzContra", V(0.5, 0.5, 0.5), CFrame.lookAt(W(-5, 7.6, -13.8), W(-5, 3.6, -9.0)), C3(255, 255, 255), Enum.Material.SmoothPlastic, LUCES)
cz.Transparency = 1 cz.CanCollide = false cz.CastShadow = false cz.CanQuery = false
local czl = Instance.new("SpotLight") czl.Name = "Luz" czl.Face = Enum.NormalId.Front czl.Angle = 70 czl.Range = 14 czl.Brightness = 14 czl.Color = C3(255, 226, 180) czl.Shadows = true czl.Parent = cz
-- cuadro y perchero en el pasillo
part("CuadroPasillo", V(0.1, 2.2, 1.8), CF(W(-1.95, 4.8, -12)), C3(60, 90, 120), Enum.Material.SmoothPlastic, PA)

-- ======== ventana con persiana (pared izquierda, z 0..5) ========
local VEN = carpeta("Ventana", SET)
part("Vidrio", V(0.08, VENTANA.y1 - VENTANA.y0, VENTANA.u1 - VENTANA.u0), CF(W(X0 - 0.35, (VENTANA.y0 + VENTANA.y1) / 2, 2.5)), C3(200, 220, 240), Enum.Material.Glass, VEN).Transparency = 0.85
VEN.Vidrio.CastShadow = false VEN.Vidrio.CanQuery = false
for _, z in ipairs({-0.12, 5.12}) do part("MarcoVentana", V(0.7, VENTANA.y1 - VENTANA.y0 + 0.5, 0.25), CF(W(X0 - 0.2, (VENTANA.y0 + VENTANA.y1) / 2, z)), BLANCO, Enum.Material.Wood, VEN) end
part("Alfeizar", V(1.0, 0.18, 5.8), CF(W(X0 + 0.05, VENTANA.y0 - 0.09, 2.5)), BLANCO, Enum.Material.Wood, VEN)
part("DintelVentana", V(0.7, 0.25, 5.5), CF(W(X0 - 0.2, VENTANA.y1 + 0.12, 2.5)), BLANCO, Enum.Material.Wood, VEN)
-- caja de la persiana y tablillas (la Escena las baja/inclina)
part("CajaPersiana", V(0.5, 0.35, 5.3), CF(W(X0 + 0.35, VENTANA.y1 - 0.05, 2.5)), C3(230, 225, 210), Enum.Material.SmoothPlastic, VEN)
local tab = carpeta("Tablillas", VEN)
for i = 1, 15 do
	local p = part("Tablilla" .. i, V(0.42, 0.035, 5.0), CF(W(X0 + 0.35, VENTANA.y1 - 0.35 - (i - 1) * 0.29, 2.5)), C3(236, 230, 214), Enum.Material.SmoothPlastic, tab)
	p.CanCollide = false
end
part("BarraPersiana", V(0.45, 0.08, 5.05), CF(W(X0 + 0.35, VENTANA.y0 + 0.12, 2.5)), C3(200, 194, 180), Enum.Material.SmoothPlastic, VEN).CanCollide = false
local cordon = part("Cordon", V(0.05, 3.9, 0.05), CF(W(X0 + 1.0, VENTANA.y1 - 2.0, 4.8)), C3(240, 236, 226), Enum.Material.Fabric, VEN)
cordon.CanCollide = false
part("Soporte", V(0.75, 0.08, 0.08), CF(W(X0 + 0.7, VENTANA.y1 - 0.08, 4.8)), C3(200, 194, 180), Enum.Material.SmoothPlastic, VEN).CanCollide = false
part("Borla", V(0.16, 0.25, 0.16), CF(W(X0 + 1.0, VENTANA.y1 - 4.1, 4.8)), C3(240, 236, 226), Enum.Material.Fabric, VEN).CanCollide = false
-- cortinas a los lados (apoyadas en la barra)
part("BarraCortina", V(0.12, 0.12, 8.2), CF(W(X0 + 0.55, VENTANA.y1 + 0.55, 2.5)), C3(70, 52, 40), Enum.Material.Wood, VEN)
for _, z in ipairs({-0.9, 5.9}) do
	for k = 0, 2 do
		part("Cortina", V(0.22, VENTANA.y1 + 0.5 - 1.2, 0.45), CF(W(X0 + 0.5 + (k % 2) * 0.12, (VENTANA.y1 + 0.5 + 1.2) / 2, z + (k - 1) * 0.42)), C3(120, 40, 46), Enum.Material.Fabric, VEN).CanCollide = false
	end
end
-- exterior: fondo nocturno/diurno y la luz que entra por la persiana
local EXT = carpeta("Exterior", SET)
local fondo = part("FondoCielo", V(0.5, 30, 40), CF(W(-40, 8, 2.5)), C3(150, 190, 230), Enum.Material.SmoothPlastic, EXT)
fondo.CastShadow = false
for i, h in ipairs({9, 13, 7, 11, 15, 8}) do
	part("EdificioLejano", V(2, h, 4), CF(W(-36, h / 2 - 2, -10 + i * 4.2)), C3(70, 76, 96), Enum.Material.Concrete, EXT).CastShadow = false
end
part("SueloExterior", V(30, 1, 50), CF(W(-27, -0.5, 2.5)), C3(70, 90, 60), Enum.Material.Grass, EXT).CastShadow = false
local sol = part("LuzVentana", V(1, 1, 1), CFrame.lookAt(W(-20, 11, 2.5), W(-4, 1.5, 3.0)), C3(255, 255, 255), Enum.Material.SmoothPlastic, LUCES)
sol.Transparency = 1 sol.CanCollide = false sol.CastShadow = false sol.CanQuery = false
local sl = Instance.new("SpotLight") sl.Name = "Luz" sl.Face = Enum.NormalId.Front sl.Angle = 30 sl.Range = 45 sl.Brightness = 3 sl.Shadows = true
sl.Color = C3(255, 236, 200) sl.Parent = sol

-- ======== cocina (pared del fondo, z 8.8..11) ========
local CO = carpeta("Cocina", MUEB)
local GAB, GAB2, ENCIMERA = C3(110, 140, 128), C3(92, 120, 108), C3(232, 228, 220)
bloque("BaseGabinetes", -2, 9.95, 0, 12, 0.35, 2.0, C3(50, 40, 34), Enum.Material.Wood, CO)
bloque("Gabinetes", -2, 9.95, 0.35, 12, 2.45, 2.1, GAB, Enum.Material.Wood, CO)
bloque("Encimera", -2, 9.85, 2.8, 12.3, 0.22, 2.35, ENCIMERA, Enum.Material.Marble, CO)
for i = 0, 5 do
	local x = -7.5 + i * 2
	part("PuertaGabinete", V(1.8, 2.0, 0.08), CF(W(x, 1.58, 8.86)), GAB2, Enum.Material.Wood, CO)
	part("Jalador", V(0.5, 0.08, 0.12), CF(W(x, 2.35, 8.78)), C3(200, 200, 205), Enum.Material.Metal, CO)
end
bloque("Azulejos", -2, Z1 - 0.06, 3.02, 12.3, 2.3, 0.1, C3(220, 236, 236), Enum.Material.Glacier, CO)
bloque("GabineteAlto", -2, 10.25, 5.6, 12, 2.4, 1.3, GAB, Enum.Material.Wood, CO)
for i = 0, 5 do part("PuertaAlta", V(1.8, 2.1, 0.08), CF(W(-7.5 + i * 2, 6.8, 9.57)), GAB2, Enum.Material.Wood, CO) end
local tira = part("LuzBajoGabinete", V(11.5, 0.08, 0.3), CF(W(-2, 5.56, 9.85)), C3(255, 240, 210), Enum.Material.Neon, LUCES)
tira.CanCollide = false
local sfl = Instance.new("SurfaceLight") sfl.Name = "Luz" sfl.Face = Enum.NormalId.Bottom sfl.Angle = 80 sfl.Range = 6 sfl.Brightness = 1.2 sfl.Color = C3(255, 228, 190) sfl.Parent = tira
-- fregadero, estufa, refrigerador
bloque("Fregadero", -5, 9.8, 2.9, 2.2, 0.14, 1.4, C3(190, 196, 200), Enum.Material.Metal, CO)
local grifo = bloque("Grifo", -5, 10.6, 3.02, 0.18, 1.0, 0.18, C3(200, 204, 210), Enum.Material.Metal, CO)
part("GrifoPico", V(0.14, 0.14, 0.8), CF(W(-5, 3.95, 10.25)), C3(200, 204, 210), Enum.Material.Metal, CO)
bloque("Estufa", 0.5, 9.85, 3.02, 2.4, 0.08, 1.8, C3(40, 40, 44), Enum.Material.SmoothPlastic, CO)
for _, d in ipairs({{-0.1, 9.4}, {1.1, 9.4}, {-0.1, 10.3}, {1.1, 10.3}}) do
	local q = part("Hornilla", V(0.06, 0.6, 0.6), CF(W(d[1], 3.12, d[2])) * CFrame.Angles(0, 0, rad(90)), C3(70, 70, 74), Enum.Material.Metal, CO, Enum.PartType.Cylinder)
end
local olla = part("Olla", V(0.9, 0.9, 0.9), CF(W(-0.1, 3.57, 9.4)) * CFrame.Angles(0, 0, rad(90)), C3(180, 60, 50), Enum.Material.SmoothPlastic, CO, Enum.PartType.Cylinder)
olla.Size = V(0.8, 0.9, 0.9) olla.CFrame = CF(W(-0.1, 3.53, 9.4)) * CFrame.Angles(0, 0, rad(90))
local refri = bloque("Refrigerador", 7.2, 9.85, 0, 2.8, 7.2, 2.2, C3(230, 232, 236), Enum.Material.SmoothPlastic, CO)
part("RefriLinea", V(2.82, 0.05, 0.05), CF(W(7.2, 4.6, 8.73)), C3(170, 172, 178), Enum.Material.Metal, CO)
for _, y in ipairs({5.9, 3.4}) do part("RefriJalador", V(0.12, 0.9, 0.15), CF(W(6.1, y, 8.66)), C3(190, 192, 198), Enum.Material.Metal, CO) end
-- imanes y una foto de Max y Leo en el refri
part("Iman", V(0.3, 0.3, 0.05), CF(W(7.6, 5.6, 8.73)), C3(230, 70, 70), Enum.Material.SmoothPlastic, CO)
part("FotoRefri", V(0.9, 0.7, 0.03), CF(W(7.9, 5.1, 8.74)) * CFrame.Angles(0, 0, rad(-6)), C3(250, 250, 245), Enum.Material.SmoothPlastic, CO)
-- encimera: frutero, tetera, tarro
part("Frutero", V(0.25, 1.0, 1.0), CF(W(-1.8, 3.04, 9.6)) * CFrame.Angles(0, 0, rad(90)), C3(240, 240, 236), Enum.Material.SmoothPlastic, CO, Enum.PartType.Cylinder)
for k, c in ipairs({C3(220, 50, 40), C3(240, 200, 40), C3(90, 170, 60)}) do
	part("Fruta", V(0.34, 0.34, 0.34), CF(W(-1.95 + (k - 2) * 0.24, 3.35, 9.55 + (k % 2) * 0.18)), c, Enum.Material.SmoothPlastic, CO, Enum.PartType.Ball)
end
part("Tetera", V(0.7, 0.6, 0.7), CF(W(-3.3, 3.32, 10.0)), C3(70, 110, 140), Enum.Material.SmoothPlastic, CO, Enum.PartType.Ball)
bloque("Tarro", -6.9, 10.1, 3.02, 0.5, 0.7, 0.5, C3(200, 160, 110), Enum.Material.SmoothPlastic, CO)
-- microondas
bloque("Microondas", 3.0, 10.15, 3.02, 1.6, 0.95, 1.2, C3(50, 50, 56), Enum.Material.SmoothPlastic, CO)
part("MicroVidrio", V(0.9, 0.6, 0.04), CF(W(2.8, 3.5, 9.53)), C3(20, 22, 26), Enum.Material.Glass, CO)

-- ======== mesa del comedor (centro 0,1; tablero 6.4 x 3.6, alto 2.7) ========
local ME = carpeta("Mesa", MUEB)
local TOPE = 2.3
part("Tablero", V(6.4, 0.2, 3.6), CF(W(0, TOPE - 0.1, 1.0)), MADERA_OSC, Enum.Material.Wood, ME)
part("Faldon", V(6.0, 0.25, 3.2), CF(W(0, TOPE - 0.32, 1.0)), C3(80, 52, 34), Enum.Material.Wood, ME)
for _, x in ipairs({-2.85, 2.85}) do for _, z in ipairs({-0.45, 2.45}) do
	part("PataMesa", V(0.3, TOPE - 0.2, 0.3), CF(W(x, (TOPE - 0.2) / 2, z)), C3(80, 52, 34), Enum.Material.Wood, ME)
end end
-- tapete bajo la mesa (no coplanar con el piso)
local tap = part("Tapete", V(10, 0.04, 8.6), CF(W(0, 0.03, 1.8)), C3(130, 52, 48), Enum.Material.Fabric, MUEB)
tap.CanCollide = false
part("TapeteBorde", V(9.2, 0.045, 7.8), CF(W(0, 0.035, 1.8)), C3(176, 120, 70), Enum.Material.Fabric, MUEB).CanCollide = false
part("TapeteCentro", V(8.6, 0.05, 7.2), CF(W(0, 0.04, 1.8)), C3(130, 52, 48), Enum.Material.Fabric, MUEB).CanCollide = false

-- ======== sillas: dos sospechosos (z 4.4, mirando -z) y una vacía en la cabecera ========
local SI = carpeta("Sillas", MUEB)
local ASIENTO = 0.63
local function silla(nombre, x, z, mira)
	local m = modelo(nombre, SI)
	local base = CFrame.lookAt(W(x, 0, z), W(x, 0, z) + mira)
	local function p(n, s, off, c, mat) local q = part(n, s, base * off, c or MADERA, mat or Enum.Material.Wood, m) return q end
	p("Asiento", V(1.7, 0.18, 0.9), CF(0, ASIENTO - 0.09, 0))
	p("Cojin", V(1.5, 0.12, 0.8), CF(0, ASIENTO + 0.06, 0), C3(150, 60, 56), Enum.Material.Fabric)
	for _, sx in ipairs({-0.72, 0.72}) do for _, sz in ipairs({-0.33, 0.33}) do p("Pata", V(0.16, ASIENTO - 0.18, 0.16), CF(sx, (ASIENTO - 0.18) / 2, sz)) end end
	for _, sx in ipairs({-0.72, 0.72}) do p("Poste", V(0.16, 2.9, 0.16), CF(sx, ASIENTO + 1.45, 0.47)) end
	p("Respaldo", V(1.6, 0.6, 0.12), CF(0, ASIENTO + 2.5, 0.47))
	p("Travesano", V(1.5, 0.14, 0.1), CF(0, ASIENTO + 1.4, 0.47))
	m.PrimaryPart = m.Asiento
	return m
end
silla("SillaNico", -2.1, 5.4, V(0, 0, -1))
silla("SillaLeo", 2.0, 5.4, V(0, 0, -1))
silla("SillaCabecera", -4.6, 1.0, V(1, 0, 0))

-- ======== lámpara de escritorio (base en la mesa) ========
local LA = modelo("Lampara", PROPS)
local LB = W(-2.6, TOPE, 0.35)
local function lpart(n, s, cf, c, mat, shape) local q = part(n, s, cf, c, mat or Enum.Material.Metal, LA, shape) q.CanCollide = false return q end
local base = lpart("Base", V(0.18, 0.9, 0.9), CF(LB + V(0, 0.09, 0)) * CFrame.Angles(0, 0, rad(90)), C3(40, 70, 52), Enum.Material.Metal, Enum.PartType.Cylinder)
lpart("Interruptor", V(0.16, 0.1, 0.2), CF(LB + V(0.3, 0.22, -0.2)), C3(30, 30, 30), Enum.Material.SmoothPlastic)
lpart("Brazo", V(0.12, 1.25, 0.12), CF(LB + V(0, 0.8, 0)), C3(40, 70, 52), Enum.Material.Metal)
local art = lpart("Articulacion", V(0.22, 0.22, 0.22), CF(LB + V(0, 1.45, 0)), C3(200, 180, 120), Enum.Material.Metal, Enum.PartType.Ball)
local cab = lpart("Cabeza", V(0.75, 0.62, 0.62), CF(LB + V(0, 1.45, 0)), C3(40, 70, 52), Enum.Material.Metal, Enum.PartType.Cylinder)
cab.CastShadow = false art.CastShadow = false
local foco = lpart("Foco", V(0.05, 0.46, 0.46), CF(LB + V(0, 1.45, 0)), C3(255, 236, 190), Enum.Material.Neon, Enum.PartType.Cylinder)
local sp = Instance.new("SpotLight") sp.Name = "Luz" sp.Face = Enum.NormalId.Right sp.Angle = 70 sp.Range = 16 sp.Brightness = 0 sp.Shadows = true sp.Color = C3(255, 222, 170) sp.Parent = foco
local pt = Instance.new("PointLight") pt.Name = "Resplandor" pt.Range = 5 pt.Brightness = 0 pt.Color = C3(255, 214, 160) pt.Parent = foco

-- ======== caja de pizza (vacía) y porción ========
local PZ = modelo("CajaPizza", PROPS)
local CB = W(2.2, TOPE, 0.6)
local CARTON, CARTON2 = C3(205, 170, 120), C3(184, 148, 100)
local function cpart(n, s, cf, c, mat) local q = part(n, s, cf, c, mat or Enum.Material.Cardboard, PZ) q.CanCollide = false return q end
local giro = CFrame.Angles(0, rad(76), 0)
local cc = CF(CB) * giro
cpart("Fondo", V(1.9, 0.04, 1.9), cc * CF(0, 0.02, 0), CARTON)
for _, d in ipairs({{0, 0.95}, {0, -0.95}}) do cpart("Lado", V(1.9, 0.22, 0.04), cc * CF(0, 0.11, d[2]), CARTON2) end
for _, d in ipairs({{0.95, 0}, {-0.95, 0}}) do cpart("Lado", V(0.04, 0.22, 1.9), cc * CF(d[1], 0.11, 0), CARTON2) end
local tapa = cpart("Tapa", V(1.9, 0.04, 1.9), cc * CF(0, 0.22, 0.95) * CFrame.Angles(rad(-75), 0, 0) * CF(0, 0, 0.95), CARTON)
cpart("Grasa", V(1.2, 0.012, 1.2), cc * CF(0.1, 0.045, -0.05), C3(170, 120, 60), Enum.Material.SmoothPlastic).Transparency = 0.25
for k = 1, 6 do cpart("Miga", V(0.08, 0.04, 0.06), cc * CF(-0.5 + k * 0.17, 0.06, -0.3 + (k % 3) * 0.25), C3(214, 160, 80), Enum.Material.SmoothPlastic) end
local logo = cpart("Logo", V(0.05, 1.0, 1.0), tapa.CFrame * CFrame.Angles(0, 0, rad(90)), C3(200, 50, 40), Enum.Material.SmoothPlastic) logo.Shape = Enum.PartType.Cylinder

-- porción: triángulo isósceles plano hecho con cuñas. Marco local: centro de la porción, punta hacia -Z, borde en +Z.
-- La punta (2 cuñas) se oculta al morder; la parte trasera es un trapecio (rectángulo + 2 cuñas).
local PO = modelo("Porcion", PROPS)
local L, HW, GZ = 1.15, 0.42, 0.07
local LT = 0.42 local LB = L - LT
local A = HW * LT / L
local QUESO, SALSA, BORDE = C3(250, 196, 80), C3(214, 70, 40), C3(214, 150, 70)
local B0 = CF(W(0, -40, 0))
local function ppart(n, cls, s, off, c)
	local q = Instance.new(cls) q.Name = n q.Size = s q.CFrame = B0 * off q.Color = c q.Material = Enum.Material.SmoothPlastic
	q.Anchored = true q.CanCollide = false q.CanTouch = false q.Parent = PO return q
end
local zt = -L / 2 + LT / 2            -- centro de la punta
local zb = -L / 2 + LT + LB / 2       -- centro de la parte trasera
local R90, Rm90 = CFrame.Angles(0, 0, rad(90)), CFrame.Angles(0, 0, rad(-90))
ppart("Trasera", "Part", V(2 * A, GZ, LB), CF(0, 0, zb), QUESO)
ppart("TraseraL", "WedgePart", V(GZ, HW - A, LB), CF(-A - (HW - A) / 2, 0, zb) * R90, QUESO)
ppart("TraseraR", "WedgePart", V(GZ, HW - A, LB), CF(A + (HW - A) / 2, 0, zb) * Rm90, QUESO)
ppart("Punta", "WedgePart", V(GZ, A, LT), CF(-A / 2, 0, zt) * R90, QUESO)
ppart("Punta", "WedgePart", V(GZ, A, LT), CF(A / 2, 0, zt) * Rm90, QUESO)
local bd = ppart("Borde", "Part", V(2 * HW + 0.08, 0.17, 0.17), CF(0, 0.02, L / 2 + 0.05), BORDE) bd.Shape = Enum.PartType.Cylinder
for k, d in ipairs({{0.17, 0.32}, {-0.15, 0.36}, {0.0, 0.05}, {0.04, -0.33}}) do
	local q = ppart(k == 4 and "PepPunta" or "Pep", "Part", V(0.025, 0.19, 0.19), CF(d[1], GZ / 2 + 0.01, d[2]) * R90, SALSA)
	q.Shape = Enum.PartType.Cylinder
end
ppart("Salsa", "Part", V(2 * A * 0.8, 0.01, LB * 0.7), CF(0, GZ / 2 + 0.004, zb - 0.05), C3(236, 120, 50))
PO.PrimaryPart = PO.Trasera

-- ======== sala: estante, cuadros, sofá, planta, lámpara de pie ========
local SA = carpeta("Sala", MUEB)
local LBX, LBZ = 6.2, Z0 + 0.85
part("LibreroFondo", V(4.2, 6.4, 0.1), CF(W(LBX, 3.2, Z0 + 0.25)), MADERA_OSC, Enum.Material.Wood, SA)
for _, sx in ipairs({-2.05, 2.05}) do part("LibreroLado", V(0.1, 6.4, 1.2), CF(W(LBX + sx, 3.2, LBZ)), MADERA_OSC, Enum.Material.Wood, SA) end
for k = 0, 4 do part("Estante", V(4.0, 0.12, 1.2), CF(W(LBX, 0.06 + k * 1.55, LBZ)), C3(84, 56, 36), Enum.Material.Wood, SA) end
part("LibreroTope", V(4.3, 0.15, 1.3), CF(W(LBX, 6.47, LBZ)), C3(70, 46, 30), Enum.Material.Wood, SA)
local rngL = Random.new(5)
for k = 0, 3 do
	local x = LBX - 1.9
	while x < LBX + 1.6 do
		local w = rngL:NextNumber(0.16, 0.3) local h = rngL:NextNumber(0.7, 1.15)
		local c = ({C3(150, 50, 50), C3(50, 80, 140), C3(210, 180, 90), C3(60, 120, 80), C3(230, 230, 220)})[rngL:NextInteger(1, 5)]
		bloque("Libro", x + w / 2, LBZ, 0.12 + k * 1.55, w, h, 0.85, c, Enum.Material.SmoothPlastic, SA)
		x = x + w + 0.03
	end
end
-- sofá contra la pared derecha
local SO = modelo("Sofa", SA)
local function so(n, s, p) part(n, s, CF(W(p.X, p.Y, p.Z)), C3(62, 84, 120), Enum.Material.Fabric, SO) end
so("Base", V(2.6, 1.4, 6.5), V(9.4, 0.7, -3.5))
so("Respaldo", V(0.8, 2.2, 6.5), V(10.3, 2.5, -3.5))
for _, z in ipairs({-6.95, -0.05}) do so("Brazo", V(2.6, 2.0, 0.6), V(9.4, 1.0, z)) end
for _, z in ipairs({-5.0, -2.0}) do so("Cojin", V(2.0, 0.4, 2.9), V(9.2, 1.6, z)) end
-- cuadros
part("Cuadro", V(0.1, 2.4, 3.4), CF(W(X1 - 0.12, 6.0, -3.5)), C3(40, 36, 30), Enum.Material.Wood, SA)
part("CuadroLienzo", V(0.06, 2.0, 3.0), CF(W(X1 - 0.18, 6.0, -3.5)), C3(220, 150, 80), Enum.Material.SmoothPlastic, SA)
part("CuadroSol", V(0.04, 0.8, 0.8), CF(W(X1 - 0.22, 6.3, -2.8)) * CFrame.Angles(0, 0, 0), C3(250, 220, 120), Enum.Material.SmoothPlastic, SA)
part("CuadroCerro", V(0.04, 0.9, 2.2), CF(W(X1 - 0.22, 5.5, -4.0)), C3(120, 90, 60), Enum.Material.SmoothPlastic, SA)
part("Reloj", V(0.12, 1.3, 1.3), CF(W(X1 - 0.12, 7.0, 4.5)) * CFrame.Angles(0, 0, rad(90)), BLANCO, Enum.Material.SmoothPlastic, SA, Enum.PartType.Cylinder)
part("RelojAguja", V(0.04, 0.5, 0.06), CF(W(X1 - 0.2, 7.15, 4.5)), C3(30, 30, 30), Enum.Material.SmoothPlastic, SA)
part("RelojAguja2", V(0.04, 0.06, 0.4), CF(W(X1 - 0.2, 7.0, 4.6)), C3(30, 30, 30), Enum.Material.SmoothPlastic, SA)
-- planta en maceta (esquina)
bloque("Maceta", 9.9, 9.9, 0, 1.0, 1.2, 1.0, C3(170, 92, 60), Enum.Material.Slate, SA)
for k = 0, 5 do
	local a = k * 1.05
	local q = part("Hoja", V(0.18, 1.6, 0.6), CF(W(9.9 + math.cos(a) * 0.3, 2.0, 9.9 + math.sin(a) * 0.3)) * CFrame.Angles(0, -a, rad(20)), C3(60, 130, 70), Enum.Material.SmoothPlastic, SA)
	q.CanCollide = false
end
-- lámpara de pie junto al sofá
bloque("PieLampara", 9.6, 1.4, 0, 0.9, 0.12, 0.9, C3(40, 40, 40), Enum.Material.Metal, SA)
bloque("PosteLampara", 9.6, 1.4, 0.12, 0.12, 4.6, 0.12, C3(40, 40, 40), Enum.Material.Metal, SA)
local pant = bloque("Pantalla", 9.6, 1.4, 4.7, 1.3, 1.0, 1.3, C3(240, 226, 196), Enum.Material.Fabric, LUCES)
local pl2 = Instance.new("PointLight") pl2.Name = "Luz" pl2.Range = 10 pl2.Brightness = 0.6 pl2.Color = C3(255, 214, 160) pl2.Parent = pant
-- perchero junto a la puerta
bloque("Perchero", -9.6, -7.8, 0, 0.16, 6.2, 0.16, C3(70, 46, 30), Enum.Material.Wood, SA)
bloque("PercheroPie", -9.6, -7.8, 0, 1.1, 0.12, 1.1, C3(70, 46, 30), Enum.Material.Wood, SA)
part("Paraguas", V(0.3, 2.8, 0.3), CF(W(-9.3, 1.45, -7.55)) * CFrame.Angles(rad(-8), 0, rad(8)), C3(40, 40, 60), Enum.Material.Fabric, SA)

-- ======== lámpara colgante sobre la mesa ========
local col = part("Cable", V(0.05, 2.4, 0.05), CF(W(0, ALTO - 1.2, 1.0)), C3(30, 30, 30), Enum.Material.SmoothPlastic, LUCES)
col.CanCollide = false
local pan = part("PantallaColgante", V(1.4, 0.7, 1.4), CF(W(0, ALTO - 2.6, 1.0)), C3(60, 92, 70), Enum.Material.Metal, LUCES)
pan.CanCollide = false
local fco = part("FocoColgante", V(0.5, 0.5, 0.5), CF(W(0, ALTO - 2.95, 1.0)), C3(255, 240, 210), Enum.Material.Neon, LUCES, Enum.PartType.Ball)
fco.CanCollide = false fco.CastShadow = false
local cl = Instance.new("PointLight") cl.Name = "Luz" cl.Range = 20 cl.Brightness = 1.4 cl.Color = C3(255, 226, 190) cl.Shadows = true cl.Parent = fco

-- todo anclado y sin colisión de toque
for _, d in ipairs(SET:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true d.CanTouch = false end end
print("SET Detective OK", #SET:GetDescendants())
local ok = pcall(function() game.Lighting.Technology = Enum.Technology.Future end)
-- cámara de edición mirando el set
local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Fixed
cam.CFrame = CFrame.lookAt(W(6, 7, -7.5), W(-1, 2, 3)) cam.Focus = CF(W(0, 2, 2))

return true
]=====])
mk("ModuleScript", "Escena", [=====[-- Escena del short "Detective Max: ¿Quién se comió la última pizza?" (ModuleScript ReplicatedStorage/ShortDetective/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas, sin física). Las poses de contacto (manos en la mesa, lámpara,
-- lupa, porción, cara) se calculan con un buscador de ángulos sobre medidas reales: nadie atraviesa a nadie.
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminación.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(600, 300, -500)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
local SET = workspace:WaitForChild("SetDetective")
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function sal(k) k = math.clamp(k, 0, 1) return 1 - (1 - k) ^ 2 end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function ven(s, a, b, c, d) return math.min(u(s, a, b), 1 - u(s, c, d)) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, 1) end return CFrame.lookAt(p, p + d.Unit) end
local function dlerp(a, b, k) return plano(a).Unit:Lerp(plano(b).Unit, k) end
local FUERA = CF(0, -300, 0)
E.FUERA = FUERA
local TOPE = 2.3
-- piso: el tapete (x ±5, z -2.5..6.1) está 0.065 sobre la madera
local function piso(x, z) if math.abs(x - O.X) <= 5 and (z - O.Z) >= -2.5 and (z - O.Z) <= 6.1 then return O.Y + 0.065 end return O.Y end
E.piso = piso
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end

-- ================= utilidades de medida =================
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end
local function radio(p) if p.Name:find("Hand") then return 0.3 end return math.min(p.Size.X, p.Size.Y, p.Size.Z) / 2 end

-- ================= rig cinemático (igual que Ctrl+Z) =================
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
	R.orden, R.cuerpo, R.juntas = {}, {[root] = true}, {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do
		local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do
			if not visto[x.to] then
				visto[x.to] = true
				local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
				if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name R.cuerpo[x.to] = true R.juntas[x.e.name] = true end
				table.insert(R.orden, o) table.insert(cola, x.to)
			end
		end
	end
	for _, p in ipairs(R.partes) do if not visto[p] then table.insert(R.orden, {p = root, c = p, rel = R.rest[root]:ToObjectSpace(R.rest[p])}) end end
	for _, p in ipairs(R.partes) do p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = true end
	local bajo = 1e9
	for _, p in ipairs(R.partes) do if p.Transparency < 1 and p ~= root then for _, q in ipairs(esquinas(R.rest[p], p.Size)) do bajo = math.min(bajo, q.Y) end end end
	R.alt = R.rest[root].Position.Y - bajo
	function R.fk(rootCF, ang, roto)
		local cfs = {[root] = rootCF}
		for _, o in ipairs(R.orden) do
			local pc = cfs[o.p]
			local c
			if roto and roto[o.c] then c = roto[o.c]
			else
				local a = o.piv and ang and ang[o.name]
				if a then c = pc * o.piv * CFrame.Angles(rad(a.X), rad(a.Y), rad(a.Z)) * o.pivi * o.rel else c = pc * o.rel end
			end
			cfs[o.c] = c
		end
		return cfs
	end
	R.lista, R.cfl = {}, {}
	function R.poner(cfs)
		local n = 0
		for _, p in ipairs(R.partes) do n = n + 1 R.lista[n] = p R.cfl[n] = cfs[p] or FUERA end
		workspace:BulkMoveTo(R.lista, R.cfl, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- piezas por nombre (las visibles con el mismo nombre en ambos lados se guardan en listas)
	R.por = {}
	for _, p in ipairs(R.partes) do R.por[p.Name] = R.por[p.Name] or {} table.insert(R.por[p.Name], p) end
	return R
end
local function minY(R, cfs, nombres)
	local mn = 1e9
	for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	return mn
end

-- ================= poses =================
local function mezclar(a, b, k)
	local r = {}
	for n, x in pairs(a) do r[n] = x end
	for n, y in pairs(b) do r[n] = (r[n] or V()):Lerp(y, k) end
	for n, x in pairs(a) do if b[n] == nil then r[n] = x:Lerp(V(), k) end end
	return r
end
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end return r end
local function escala(a, k) local r = {} for n, x in pairs(a) do r[n] = x * k end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}

-- marcas (local)
local D = W(-5, 0, -9.0)        -- puerta
local VW = W(-8.75, 0, 3.6)    -- junto a la ventana (mira -x)
local M0 = W(-0.5, 0, -2.35)   -- Max frente a la mesa (mira +z)
local K = W(5.4, 0, 5.1)      -- Max arrodillado junto a Leo (mira -x)
local PP = W(0.35, 0, -3.0)     -- Max al final de la deducción
local LS, NS = W(6.3, 0, 0.3), W(7.4, 0, 3.4) -- Leo y Nico de pie al inicio
local SIL = {Nico = W(-2.1, 0, 5.4), Leo = W(2.0, 0, 5.4)}
local LP = W(0.15, TOPE, -0.2)   -- donde cae la porción
local CUERPO = {"V_Torso", "V_Cinturon", "V_BrazoSup", "V_Antebrazo", "V_Puno", "V_Muslo", "V_Pierna", "V_Pie", "V_Cabeza"}

-- ================= buscador de brazos =================
-- devuelve ang (Shoulder/Elbow del lado) que lleva el puño a 'obj' desde la pose 'base'
local function alcanzar(R, rootCF, base, lado, obj, rango)
	local mano = R.m:FindFirstChild(lado .. "Hand")
	local sh, el = lado .. "Shoulder", lado .. "Elbow"
	rango = rango or {}
	local best, bp = 1e9, nil
	local function prueba(x, z, e)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a[sh] = (a[sh] or V()) + vv(x, 0, z) a[el] = vv(e)
		local c = R.fk(rootCF, a)
		local h = c[mano].Position
		local d = (h - obj).Magnitude
		if rango.abajo and h.Y < obj.Y - 0.02 then d = d + 3 end
		if rango.mesa then
			for _, pn in ipairs({lado .. "UpperArm", lado .. "LowerArm"}) do
				local pp = R.m[pn]
				for _, q in ipairs(esquinas(c[pp], pp.Size * 0.85)) do
					local l = q - O
					if l.X > -3.25 and l.X < 3.25 and l.Z > -0.85 and l.Z < 2.85 and l.Y > TOPE - 0.5 and l.Y < TOPE + 0.05 then d = d + 1 end
				end
			end
		end
		if d < best then best = d bp = {x, z, e} end
	end
	for x = rango.x0 or -40, rango.x1 or 180, 15 do for z = -75, 75, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
	local b0 = bp
	for x = b0[1] - 12, b0[1] + 12, 3 do for z = b0[2] - 12, b0[2] + 12, 3 do for e = math.max(0, b0[3] - 12), math.min(160, b0[3] + 12), 3 do prueba(x, z, e) end end end
	local r = {} r[sh] = (base[sh] or V()) + vv(bp[1], 0, bp[2]) r[el] = vv(bp[3])
	return r, best
end

-- busca cadera y rodilla para que el muslo y la tibia apunten a las direcciones dadas (mundo)
local function solPierna(R, rootCF, base, lado, dM, dT)
	local UL, LL = R.m[lado .. "UpperLeg"], R.m[lado .. "LowerLeg"]
	local hip, knee = lado .. "Hip", lado .. "Knee"
	local a = {} for n, q in pairs(base) do a[n] = q end
	local bh, bz, bc = 0, 0, 1e9
	for h = -100, 160, 4 do for z = -24, 24, 8 do
		a[hip] = vv(h, 0, z) a[knee] = vv(0)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[UL].UpVector):Dot(dM.Unit)
		if cost < bc then bc = cost bh = h bz = z end
	end end
	for h = bh - 3, bh + 3, 1 do for z = bz - 6, bz + 6, 2 do
		a[hip] = vv(h, 0, z) a[knee] = vv(0)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[UL].UpVector):Dot(dM.Unit)
		if cost < bc then bc = cost bh = h bz = z end
	end end
	a[hip] = vv(bh, 0, bz)
	local bk, bkz, kc = 0, 0, 1e9
	for k = -160, 160, 4 do for kz = -90, 90, 15 do
		a[knee] = vv(k, 0, kz)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[LL].UpVector):Dot(dT.Unit)
		if cost < kc then kc = cost bk = k bkz = kz end
	end end
	local b0, b1 = bk, bkz
	for k = b0 - 4, b0 + 4, 1 do for kz = b1 - 15, b1 + 15, 3 do
		a[knee] = vv(k, 0, kz)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[LL].UpVector):Dot(dT.Unit)
		if cost < kc then kc = cost bk = k bkz = kz end
	end end
	return vv(bh, 0, bz), vv(bk, 0, bkz), bc + kc
end

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Leo", 0.45, "29867778048698887956962035332"},
	{"Max", 2.7, "8999479655498888873877423710565232221"},
	{"Max", 9.5, "49767955088656533016754593249500676422322"},
	{"Nico", 11.85, "866997823873279834866750332"},
	{"Max", 13.9, "609888005957776219745930762664768966650074028550221"},
	{"Max", 18.65, "06986289406984276633200000000259969778711774553443"},
	{"Leo", 21.35, "4697976788355332"},
	{"Max", 22.35, "578898376634410000000068304978402964555554"},
	{"Nico", 25.35, "688332000000006972362298479438"},
	{"Max", 26.85, "46779853049666434576432"},
	{"Max", 28.9, "961079500985277730475777643666532310"},
	{"Max", 31.3, "968979984272044695548876404402476421"},
	{"Max", 33.6, "85203789876553100000002698696850494087525543"},
	{"Max", 41.0, "019844559421973377745542"},
	{"Max", 46.6, "387601877592770867559646754323"},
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
E.boca = boca

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresDetective") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresDetective" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortDetective"):WaitForChild("Reparto")
	for _, n in ipairs({"Max", "Leo", "Nico"}) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		-- extras de Max: mancha de salsa en la bufanda y el borde de la porción asomando del bolsillo
		if n == "Max" then
			local buf = m:FindFirstChild("BufandaPunta")
			if buf then
				local function pieza(nm, s, cf, c, sh)
					local q = Instance.new("Part") q.Name = nm q.Size = s q.CFrame = cf q.Color = c q.Material = Enum.Material.SmoothPlastic
					q.CanCollide = false q.Massless = true q.CastShadow = false if sh then q.Shape = sh end q.Parent = m
					local w = Instance.new("WeldConstraint") w.Part0 = buf w.Part1 = q w.Parent = q
					return q
				end
				local fr = buf.CFrame * CF(0.04, -0.2, -buf.Size.Z / 2 - 0.006)
				pieza("Mancha", V(0.016, 0.21, 0.21), fr * CFrame.Angles(0, rad(90), 0), C3(196, 36, 26), Enum.PartType.Cylinder)
				pieza("ManchaGota", V(0.016, 0.09, 0.09), fr * CF(-0.07, -0.15, 0) * CFrame.Angles(0, rad(90), 0), C3(196, 36, 26), Enum.PartType.Cylinder)
				pieza("ManchaGota2", V(0.016, 0.06, 0.06), fr * CF(0.09, 0.12, 0) * CFrame.Angles(0, rad(90), 0), C3(196, 36, 26), Enum.PartType.Cylinder)
			end
			local ut = m:FindFirstChild("UpperTorso")
			local asomo = Instance.new("Part") asomo.Name = "Asomo" asomo.Shape = Enum.PartType.Cylinder
			asomo.Size = V(0.36, 0.13, 0.13) asomo.Color = C3(214, 150, 70) asomo.Material = Enum.Material.SmoothPlastic
			asomo.CanCollide = false asomo.Massless = true asomo.CFrame = ut.CFrame * CF(0.55, -0.37, -0.5) * CFrame.Angles(0, 0, rad(-12)) asomo.Parent = m
			local w = Instance.new("WeldConstraint") w.Part0 = ut w.Part1 = asomo w.Parent = asomo
		end
		-- pecas de Nico
		if n == "Nico" then
			local pl = m:FindFirstChild("CaraPlano")
			if pl then
				for k, d in ipairs({{0.26, 0.56}, {0.31, 0.6}, {0.21, 0.6}, {0.74, 0.56}, {0.69, 0.6}, {0.79, 0.6}}) do
					local f = Instance.new("Frame") f.Name = "Peca" f.AnchorPoint = Vector2.new(0.5, 0.5) f.Size = UDim2.fromScale(0.025, 0.025)
					f.Position = UDim2.fromScale(d[1], d[2]) f.BackgroundColor3 = C3(200, 120, 80) f.BorderSizePixel = 0 f.Parent = pl.Cara.R
					local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = f
				end
			end
		end
		m.Parent = F
		A[n] = rig(m)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
	end
	E.focos.ManoD = function() return A.Max.m.RightHand.Position end
	E.focos.Mancha = function() local p = A.Max.m:FindFirstChild("Mancha") return p and p.Position end
	-- props del set
	local PR = SET.Props
	P.lampara = PR.Lampara
	P.cab, P.foco, P.art = P.lampara.Cabeza, P.lampara.Foco, P.lampara.Articulacion
	P.piv = P.art.Position
	P.luzLamp, P.resplandor = P.foco.Luz, P.foco.Resplandor
	E.focos.Lampara = function() return P.cab.Position end
	P.caja = PR.CajaPizza
	E.focos.Caja = function() return P.caja.Fondo.Position + V(0, 0.2, 0) end
	P.porcion = PR.Porcion
	P.porRel = {} for _, q in ipairs(P.porcion:GetDescendants()) do if q:IsA("BasePart") then P.porRel[q] = P.porcion.PrimaryPart.CFrame:ToObjectSpace(q.CFrame) end end
	-- centro geométrico de la porción (la Trasera está desplazada hacia el borde)
	P.porCentro = CF(0, 0, 0.2125)
	E.focos.Porcion = function() return P._porPos or LP end
	P.tablillas = {}
	for i = 1, 15 do P.tablillas[i] = SET.Ventana.Tablillas["Tablilla" .. i] P.tablillas[i]:SetAttribute("Y0", P.tablillas[i].Position.Y) end
	P.barra = SET.Ventana.BarraPersiana
	-- lupa (se crea aquí, en la mano derecha de Max)
	local lu = Instance.new("Model") lu.Name = "Lupa" lu.Parent = F
	P.lupa = {}
	local function lp(nm, s, off, c, mat, sh, tr)
		local q = Instance.new("Part") q.Name = nm q.Size = s q.Color = c q.Material = mat or Enum.Material.SmoothPlastic
		q.Anchored = true q.CanCollide = false q.CanQuery = false q.CastShadow = false q.Transparency = tr or 0 if sh then q.Shape = sh end q.Parent = lu
		table.insert(P.lupa, {q, off}) return q
	end
	lp("Mango", V(0.6, 0.14, 0.14), CF(0, 0, -0.25) * CFrame.Angles(0, rad(90), 0), C3(70, 40, 24), Enum.Material.Wood, Enum.PartType.Cylinder)
	for k = 0, 31 do
		local a = k / 32 * math.pi * 2
		lp("Aro", V(0.085, 0.07, 0.08), CF(0, 0, -0.95) * CF(math.cos(a) * 0.37, 0, math.sin(a) * 0.37) * CFrame.Angles(0, -a, 0), C3(205, 165, 75), Enum.Material.Metal)
	end
	lp("Vidrio", V(0.03, 0.72, 0.72), CF(0, 0, -0.95) * CFrame.Angles(0, 0, rad(90)), C3(200, 230, 255), Enum.Material.Glass, Enum.PartType.Cylinder, 0.55)
	E.focos.Lupa = function() return P._lupaPos or W(3, 1, 3) end
	-- gota de sudor de Nico
	P.gota = Instance.new("Part") P.gota.Name = "Gota" P.gota.Shape = Enum.PartType.Ball P.gota.Size = V(0.14, 0.14, 0.14)
	P.gota.Color = C3(150, 210, 255) P.gota.Material = Enum.Material.Glass P.gota.Transparency = 0.2 P.gota.Anchored = true P.gota.CanCollide = false P.gota.CanQuery = false P.gota.CastShadow = false P.gota.Parent = F
	-- luces de personaje (relleno suave frente a la cara, solo en la parte noir) y brillo de la lupa/porción
	P.caraLuz = {}
	for _, n in ipairs({"Max", "Leo", "Nico"}) do
		local q = Instance.new("Part") q.Name = "LuzCara" .. n q.Size = V(0.2, 0.2, 0.2) q.Transparency = 1 q.Anchored = true q.CanCollide = false q.CanQuery = false q.CastShadow = false q.Parent = F
		local l = Instance.new("PointLight") l.Name = "Luz" l.Range = 7 l.Brightness = 0 l.Shadows = false l.Color = C3(255, 214, 172) l.Parent = q
		P.caraLuz[n] = q
	end
	local lz = Instance.new("PointLight") lz.Name = "LuzLupa" lz.Range = 6 lz.Brightness = 1.8 lz.Color = C3(255, 226, 180) lz.Shadows = false
	lz.Parent = P.lupa[#P.lupa][1]
	local pl = Instance.new("PointLight") pl.Name = "LuzPorcion" pl.Range = 5 pl.Brightness = 0 pl.Color = C3(255, 200, 120) pl.Shadows = false
	pl.Parent = P.porcion.PrimaryPart P.luzPorcion = pl
	E.calibrar()
end

-- ================= calibraciones (todas por medida) =================
local function sentado(R, silla)
	local pie = mira(silla + V(0, 0, -0.42), V(0, 0, -1))
	local tope = O.Y + 0.75 + 0.02
	local fl = piso(silla.X, silla.Z)
	local root0 = pie * CF(0, R.alt, 0)
	local fwd = root0.LookVector
	local best
	for _, inc in ipairs({0, 0.15, 0.3, 0.45, 0.6, 0.8}) do
		local ang = {Waist = vv(-3)}
		for _, lado in ipairs({"Left", "Right"}) do
			local h, k = solPierna(R, root0, ang, lado, fwd + V(0, -0.08, 0), V(0, -1, 0) + fwd * inc)
			ang[lado .. "Hip"] = h ang[lado .. "Knee"] = k
		end
		local c = R.fk(root0, ang)
		local root = root0 + V(0, tope - minY(R, c, {"V_Muslo", "Faldon", "FaldonBorde"}), 0)
		c = R.fk(root, ang)
		local err = minY(R, c, {"V_Pie", "Suela"}) - (fl + 0.01)
		if err >= -0.005 then best = {err = err, k = inc, root = root, ang = ang} break end
		best = best or {err = err, k = inc, root = root, ang = ang}
	end
	-- manos sobre los muslos
	local c = R.fk(best.root, best.ang)
	for _, lado in ipairs({"Left", "Right"}) do
		local mus = c[R.m[lado .. "UpperLeg"]]
		local rod = c[R.m[lado .. "LowerLeg"]]
		local obj = mus.Position:Lerp(rod.Position, 0.35) + V(0, 0.78, 0)
		local r = alcanzar(R, best.root, best.ang, lado, obj, {x0 = -30, x1 = 120})
		for n, q in pairs(r) do best.ang[n] = q end
	end
	best.k = math.floor(best.k * 100)
	return best
end

function E.calibrar()
	local Mx, Lx, Nx = A.Max, A.Leo, A.Nico
	cal.Leo = sentado(Lx, SIL.Leo)
	cal.Nico = sentado(Nx, SIL.Nico)
	local function raiz(R, p, d) return mira(V(p.X, piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
	-- Max en M0: mano en la barbilla
	local rM = raiz(Mx, M0, V(0, 0, 1))
	local c0 = Mx.fk(rM, {})
	local cab = c0[Mx.m.Head]
	cal.BARBILLA = alcanzar(Mx, rM, {}, "Right", (cab * CF(0.42, -1.4, -0.5)).Position)
	-- se inclina sobre la mesa: ambas manos apoyadas (busca paso y cintura)
	do
		local mejor
		for _, dz in ipairs({0.3, 0.5, 0.7}) do for _, wa in ipairs({18, 26, 34}) do
			local r = raiz(Mx, M0 + V(0, 0, dz), V(0, 0, 1))
			local base = {Waist = vv(-wa), Neck = vv(wa * 0.6)}
			local izq, e1 = alcanzar(Mx, r, base, "Left", V(M0.X + 0.95, O.Y + TOPE + 0.52, O.Z - 0.35), {abajo = true, mesa = true})
			local der, e2 = alcanzar(Mx, r, base, "Right", V(M0.X - 0.85, O.Y + TOPE + 0.52, O.Z - 0.5), {abajo = true, mesa = true})
			local e = e1 + e2
			if not mejor or e < mejor.e then mejor = {e = e, dz = dz, ang = suma(suma(base, izq), der), base = base, r = r} end
		end end
		cal.APOYO = mejor
		-- pose intermedia: manos por encima de la mesa antes de apoyarlas
		local izq2 = alcanzar(Mx, mejor.r, mejor.base, "Left", V(M0.X + 0.95, O.Y + TOPE + 1.25, O.Z - 0.6), {mesa = true})
		local der2 = alcanzar(Mx, mejor.r, mejor.base, "Right", V(M0.X - 0.85, O.Y + TOPE + 1.25, O.Z - 0.7), {mesa = true})
		cal.APOYO_ARRIBA = suma(suma(mejor.base, izq2), der2)
		print(string.format("CAL apoyo dz=%.1f err=%.2f", mejor.dz, mejor.e))
	end
	-- interruptor y cabeza de la lámpara
	do
		local LPos = SET.Props.Lampara.Interruptor.Position
		local r = raiz(Mx, M0 + V(0, 0, 0.35), V(0, 0, 1))
		local base = {Waist = vv(-22)}
		local a, e = alcanzar(Mx, r, base, "Right", LPos + V(0, 0.42, -0.05), {abajo = true, mesa = true})
		cal.INTERRUPTOR = suma(base, a)
		cal.INTERRUPTOR_ARRIBA = suma(base, alcanzar(Mx, r, base, "Right", LPos + V(0.1, 1.15, -0.45), {mesa = true}))
		local b, e2 = alcanzar(Mx, r, base, "Right", P.piv + V(0.2, 0.0, -0.5), {mesa = true})
		cal.EMPUJA = suma(base, b)
		print(string.format("CAL interruptor %.2f cabeza %.2f", e, e2))
	end
	-- ventana: cordón con la mano izquierda (alto y bajo)
	do
		local r = raiz(Mx, VW, V(-1, 0, 0))
		local cord = SET.Ventana.Cordon
		local e1, e2
		cal.CORDON_ALTO, e1 = alcanzar(Mx, r, {}, "Left", V(cord.Position.X + 0.05, O.Y + 6.1, cord.Position.Z))
		cal.CORDON_BAJO, e2 = alcanzar(Mx, r, {}, "Left", V(cord.Position.X + 0.05, O.Y + 5.0, cord.Position.Z))
		print(string.format("CAL cordon %.2f %.2f", e1, e2))
	end
	-- sombrero (puerta): mano derecha al ala
	do
		local r = raiz(Mx, D, V(0, 0, 1))
		local c = Mx.fk(r, {Neck = vv(-8)})
		cal.SOMBRERO = alcanzar(Mx, r, {Neck = vv(-8)}, "Right", (c[Mx.m.Head] * CF(0.35, 0.75, -1.2)).Position)
		cal.CHASQUIDO = alcanzar(Mx, r, {}, "Right", (c[Mx.m.Head] * CF(0.9, -0.55, -1.3)).Position)
	end
	-- arrodillado junto a Leo (rodilla derecha al piso, pie izquierdo adelante)
	do
		local pieK = mira(V(K.X, piso(K.X, K.Z), K.Z), V(-1, 0, 0))
		local root = pieK * CF(0, Mx.alt, 0)
		local fwd = root.LookVector
		local fl = piso(K.X, K.Z)
		local ang = {Waist = vv(-6)}
		local h, k = solPierna(Mx, root, ang, "Right", V(0, -1, 0) + fwd * 0.08, -fwd + V(0, -0.05, 0))
		ang.RightHip = h ang.RightKnee = k
		local c = Mx.fk(root, ang)
		root = root + V(0, (fl + 0.03) - minY(Mx, c, {"V_Pierna", "BotaCana", "BotaBorde", "V_Muslo"}), 0)
		-- pierna izquierda: muslo adelante con la inclinación que deja el pie a ras
		local mejor
		for _, sl in ipairs({-0.5, -0.4, -0.3, -0.2, -0.1, 0, 0.1, 0.2, 0.3, 0.4}) do
			local a2 = {} for n, q in pairs(ang) do a2[n] = q end
			local h2, k2 = solPierna(Mx, root, a2, "Left", fwd + V(0, sl, 0), V(0, -1, 0) + fwd * 0.12)
			a2.LeftHip = h2 a2.LeftKnee = k2
			local c2 = Mx.fk(root, a2)
			local yl = 1e9
			for _, p in ipairs(Mx.por["Suela"]) do local cc = c2[p] if cc and (cc.Position - c2[Mx.m.LeftFoot].Position).Magnitude < 0.6 then for _, q in ipairs(esquinas(cc, p.Size)) do yl = math.min(yl, q.Y) end end end
			local e = yl - (fl + 0.01)
			if e >= -0.01 and (not mejor or e < mejor.e) then mejor = {e = e, h = h2, k = k2} end
		end
		if mejor then ang.LeftHip = mejor.h ang.LeftKnee = mejor.k else print("AVISO: pie izquierdo sin apoyo") end
		-- pie derecho (punta) que no atraviese el piso
		local bestA, bA = 0, 1e9
		for a = -80, 80, 5 do
			local a2 = {} for n, q in pairs(ang) do a2[n] = q end a2.RightAnkle = vv(a)
			local c2 = Mx.fk(root, a2)
			local yr = 1e9 for _, p in ipairs(Mx.por["Suela"]) do local cc = c2[p] if cc and (cc.Position - c2[Mx.m.RightFoot].Position).Magnitude < 0.6 then for _, q in ipairs(esquinas(cc, p.Size)) do yr = math.min(yr, q.Y) end end end
			local e = yr - fl
			if e >= 0 and e < bA then bA = e bestA = a end
		end
		ang.RightAnkle = vv(bestA)
		cal.KNEEL = {root = root, ang = ang}
		-- la lupa sobre el zapato derecho de Leo
		local cl = Lx.fk(cal.Leo.root, cal.Leo.ang)
		local zap = cl[Lx.m.RightFoot].Position
		cal.LENTE = zap + V(0.15, 0.85, -0.15)
		cal.MANO_LUPA = cal.LENTE + V(1.0, 0.05, 0)
		local neck = {Neck = vv(-28, -10)}
		cal.LUPA = suma(suma(ang, neck), alcanzar(Mx, root, suma(ang, neck), "Right", cal.MANO_LUPA, {mesa = true}))
		-- silencio: palma izquierda arriba
		cal.SILENCIO = alcanzar(Mx, root, ang, "Left", (root * CF(-1.45, 1.9, -0.35)).Position)
		print(string.format("CAL kneel rootY=%.2f lh=%d lk=%d rh=%d rk=%d ra=%d", root.Position.Y - O.Y, ang.LeftHip.X, ang.LeftKnee.X, ang.RightHip.X, ang.RightKnee.X, bestA))
	end
	-- deducción: señala a Leo desde PP
	do
		local r = raiz(Mx, PP, V(0, 0, 1))
		local c = Mx.fk(r, {})
		local hom = c[Mx.m.RightUpperArm].Position + V(0, 0.4, 0)
		local leoCab = Lx.fk(cal.Leo.root, cal.Leo.ang)[Lx.m.Head].Position
		cal.SENALA = alcanzar(Mx, r, {}, "Right", hom + (leoCab - hom).Unit * 2.4)
		-- agarrar la porción en la mesa (paso al frente + cintura)
		local mejor
		for _, dz in ipairs({0.4, 0.6, 0.8}) do for _, wa in ipairs({20, 30, 40}) do
			local r2 = raiz(Mx, PP + V(0, 0, dz), V(0, 0, 1))
			local base = {Waist = vv(-wa), Neck = vv(wa * 0.5)}
			local a, e = alcanzar(Mx, r2, base, "Right", LP + V(0, 0.6, -0.15), {abajo = true, mesa = true})
			if not mejor or e < mejor.e then mejor = {e = e, dz = dz, ang = suma(base, a), base = base, r = r2} end
		end end
		cal.AGARRA = mejor
		cal.AGARRA_ARRIBA = suma(mejor.base, alcanzar(Mx, mejor.r, mejor.base, "Right", LP + V(0, 1.3, -0.35), {mesa = true}))
		-- a la boca
		local r3 = raiz(Mx, PP, V(0, 0, 1))
		local c3 = Mx.fk(r3, {})
		cal.BOCA = alcanzar(Mx, r3, {}, "Right", (c3[Mx.m.Head] * CF(-0.15, -0.45, -1.35)).Position)
		print(string.format("CAL agarra dz=%.1f err=%.2f", mejor.dz, mejor.e))
	end
	-- Leo: palma a la cara; Nico: secarse la frente; Nico levanta el dedo
	do
		local cl = Lx.fk(cal.Leo.root, cal.Leo.ang)
		cal.FACEPALM = alcanzar(Lx, cal.Leo.root, cal.Leo.ang, "Right", (cl[Lx.m.Head] * CF(0, 0.05, -1.05)).Position)
		local cn = Nx.fk(cal.Nico.root, cal.Nico.ang)
		cal.FRENTE = alcanzar(Nx, cal.Nico.root, cal.Nico.ang, "Left", (cn[Nx.m.Head] * CF(0.1, 0.45, -1.0)).Position)
		cal.DEDO = alcanzar(Nx, cal.Nico.root, cal.Nico.ang, "Right", (cn[Nx.m.Head] * CF(0.9, 1.4, -0.6)).Position)
		cal.MANOS_ARRIBA_L = alcanzar(Lx, cal.Leo.root, cal.Leo.ang, "Left", (cl[Lx.m.Head] * CF(-0.85, 1.25, -0.45)).Position)
		cal.MANOS_ARRIBA_R = alcanzar(Lx, cal.Leo.root, cal.Leo.ang, "Right", (cl[Lx.m.Head] * CF(0.85, 1.25, -0.45)).Position)
		-- de pie al inicio
		local rl = raiz(Lx, LS, V(-1, 0, -0.15))
		local cl2 = Lx.fk(rl, {})
		cal.LEO_GRITA = suma(alcanzar(Lx, rl, {}, "Left", (cl2[Lx.m.Head] * CF(-1.15, 1.5, -0.35)).Position), alcanzar(Lx, rl, {}, "Right", (cl2[Lx.m.Head] * CF(1.15, 1.5, -0.35)).Position))
		local rn = raiz(Nx, NS, V(-0.8, 0, -0.6))
		local cn2 = Nx.fk(rn, {})
		cal.NICO_NERVIOS = suma(alcanzar(Nx, rn, {}, "Left", (cn2[Nx.m.Head] * CF(-0.3, -1.45, -0.85)).Position), alcanzar(Nx, rn, {}, "Right", (cn2[Nx.m.Head] * CF(0.3, -1.45, -0.85)).Position))
	end
	print(string.format("CAL sentado Leo inc=%d err=%.2f Nico inc=%d err=%.2f", cal.Leo.k, cal.Leo.err, cal.Nico.k, cal.Nico.err))
end

-- ================= MAX =================
local CAMINO_K = {W(6.6, 0, 6.1), W(5.4, 0, 5.1)}
local CAMINO_D = {W(5.4, 0, 5.1), W(6.2, 0, 5.7), W(6.3, 0, 4.0), W(6.3, 0, -3.0), W(0.35, 0, -3.0)}
local function recorrido(pts, k)
	local L, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d L = L + d end
	local x = k * L
	for i = 1, #pts - 1 do
		if x <= seg[i] or i == #pts - 1 then local f = math.clamp(x / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], f), (pts[i + 1] - pts[i]) end
		x = x - seg[i]
	end
end
local function raizDe(R, p, d) return mira(V(p.X, piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
-- giro de la acusación (cámara lenta 34.95..36.4)
local TS, TL = 34.95, 36.4
local function lenta(t) if t < TS then return t elseif t < TL then return TS + (t - TS) * 0.3 end return t - (TL - TS) * 0.7 end
E.lenta = lenta

local function fMax(t)
	local ang = respirar(t, 0)
	local root
	local extra = {}
	if t < 4.6 then
		-- puerta: se acomoda la fedora y habla
		root = raizDe(A.Max, D, V(0, 0, 1))
		local k = ven(t, 2.3, 2.6, 3.0, 3.4)
		ang = hacia(ang, cal.SOMBRERO, k)
		ang = suma(ang, {Neck = vv(-8 * k)})
		if t >= 4.2 then ang = hacia(ang, cal.CHASQUIDO, u(t, 4.2, 4.5)) end
	elseif t < 5.1 then
		root = raizDe(A.Max, D, V(0, 0, 1))
		ang = hacia(ang, cal.CHASQUIDO, 1)
		local s = t - 4.72 -- chasquido: la mano salta y vuelve
		if s > 0 and s < 0.2 then ang = suma(ang, {RightElbow = vv(-18 * math.sin(math.pi * s / 0.2)), RightWrist = vv(-25 * math.sin(math.pi * s / 0.2))}) end
	elseif t < 6.0 then
		-- ventana: tira del cordón
		root = raizDe(A.Max, VW, V(-1, 0, 0))
		local k = u(t, 5.2, 5.75)
		ang = hacia(ang, mezclar(cal.CORDON_ALTO, cal.CORDON_BAJO, k), 1)
		ang = suma(ang, {Neck = vv(10)})
	elseif t < 6.95 then
		-- enciende la lámpara y la gira hacia las sillas
		root = raizDe(A.Max, M0 + V(0, 0, 0.35 * ven(t, 6.0, 6.15, 6.75, 6.95)), V(0, 0, 1))
		ang = hacia(ang, cal.INTERRUPTOR_ARRIBA, ven(t, 6.0, 6.18, 6.45, 6.58))
		ang = hacia(ang, cal.INTERRUPTOR, ven(t, 6.16, 6.3, 6.38, 6.5))
		ang = hacia(ang, cal.EMPUJA, ven(t, 6.56, 6.7, 6.8, 6.95))
	elseif t < 13.3 then
		root = raizDe(A.Max, M0, V(0, 0, 1))
		-- empuja la lámpara hacia Nico (8.75-9.3)
		if t >= 8.6 and t < 9.45 then
			root = raizDe(A.Max, M0 + V(0, 0, 0.35 * ven(t, 8.6, 8.75, 9.25, 9.45)), V(0, 0, 1))
			ang = hacia(ang, cal.EMPUJA, ven(t, 8.6, 8.8, 9.2, 9.45))
		else
			-- mano en la barbilla mientras pregunta
			ang = hacia(ang, cal.BARBILLA, ven(t, 9.4, 9.7, 12.9, 13.3))
			ang = suma(ang, {Neck = vv(-4, -12 * u(t, 9.3, 9.6))})
		end
	elseif t < 16.55 then
		-- se inclina sobre la mesa
		local k = ven(t, 13.3, 13.75, 16.2, 16.55)
		local ap = cal.APOYO
		root = raizDe(A.Max, M0 + V(0, 0, ap.dz * k), V(0, 0, 1))
		ang = hacia(ang, cal.APOYO_ARRIBA, ven(t, 13.3, 13.55, 16.25, 16.55))
		ang = hacia(ang, ap.ang, ven(t, 13.5, 13.75, 16.15, 16.35))
		ang = suma(ang, {Neck = vv(0, -14 * k)})
	elseif t < 17.75 then
		-- fuera de cuadro (elipsis): aparece junto a Leo y da los últimos pasos
		local k = u(t, 17.3, 17.75)
		local p, d = recorrido(CAMINO_K, k)
		root = raizDe(A.Max, p, d) + V(0, 0.06 * math.abs(math.sin((t - 17.3) * 9)), 0)
		ang = suma(ang, caminar((t - 17.3) * 9, 0.8 * (1 - u(t, 17.55, 17.75))))
	elseif t < 28.4 then
		-- se arrodilla, lupa, silencio
		local kn = cal.KNEEL
		local k = u(t, 17.75, 18.35)
		local de = raizDe(A.Max, K, V(-1, 0, 0))
		if t >= 27.95 then k = 1 - u(t, 27.95, 28.5) end
		root = de:Lerp(kn.root, k)
		local pose = mezclar({}, kn.ang, k)
		-- lupa (sale de la gabardina 18.0-18.5)
		local kl = u(t, 18.2, 18.65) * (1 - u(t, 24.5, 24.9))
		pose = mezclar(pose, cal.LUPA, kl * k)
		if t >= 20.1 and t < 21.2 then pose = suma(pose, {Neck = vv(4 * math.sin((t - 20.1) * 9))}) end -- olfatea
		-- mira hacia arriba a Leo (22.3-24.6)
		if t >= 21.25 then pose = suma(pose, {Neck = vv(26 * ven(t, 21.25, 21.5, 24.4, 24.7), 12 * ven(t, 21.25, 21.5, 24.4, 24.7))}) end
		-- silencio en la sala (palma izquierda)
		pose = hacia(pose, cal.SILENCIO, ven(t, 26.8, 27.0, 27.9, 28.2))
		ang = suma(ang, pose)
		extra.lupa = t >= 18.2 and t < 28.0
	elseif t < 33.3 then
		-- se levanta y camina pensando (mano en la barbilla)
		local k = u(t, 28.5, 33.3)
		local p, d = recorrido(CAMINO_D, k)
		d = dlerp(V(-1, 0, 0), d, u(t, 28.5, 28.85))
		root = raizDe(A.Max, p, d) + V(0, 0.05 * math.abs(math.sin((t - 28.5) * 7)), 0)
		ang = suma(ang, caminar((t - 28.5) * 7, 0.6 * (1 - u(t, 33.0, 33.3))))
		ang = hacia(ang, cal.BARBILLA, u(t, 28.6, 29.0))
		ang = suma(ang, {Neck = vv(-6 + 4 * math.sin(t * 1.3), 10 * math.sin(t * 0.8))})
	else
		local s = lenta(t)
		-- 33.3-33.6 gira hacia la cámara (de espaldas a los sospechosos)
		local yaw
		if s < 34.45 then
			yaw = 90 - 90 * u(s, 33.3, 33.6) -- de -x a -z (de frente a la cámara)
			ang = hacia(ang, cal.BARBILLA, 1 - u(s, 34.3, 34.5))
			ang = suma(ang, {Neck = vv(-10 * u(s, 33.7, 34.3))})
		elseif s < 34.7 then -- anticipación: se encoge y gira un poco al lado contrario
			local k = u(s, 34.45, 34.7)
			yaw = -18 * k
			ang = suma(ang, {Waist = vv(-6 * k, 15 * k), Neck = vv(-10, -25 * k), LeftKnee = vv(-10 * k), RightKnee = vv(-10 * k), LeftHip = vv(6 * k), RightHip = vv(6 * k)})
		else -- giro de 198° con sobrepaso y asentado
			local k = sal((s - 34.7) / 0.2)
			local ov = 14 * math.sin(math.clamp((s - 34.9) / 0.45, 0, 1) * math.pi) * (1 - u(s, 34.9, 35.6))
			yaw = -18 + 198 * k + ov
			ang = hacia(ang, cal.SENALA, u(s, 34.72, 34.92) * (1 - u(t, 37.0, 37.7)))
			ang = suma(ang, {Neck = vv(-4)})
			-- después de la caída: mira la porción, ojo tiembla, la agarra, la muerde, mira a cámara
			if t >= 36.5 then ang = suma(ang, {Neck = vv(-22 * ven(t, 36.6, 36.9, 38.5, 38.8))}) end
			if t >= 38.7 then
				local ag = cal.AGARRA
				local k2 = ven(t, 38.7, 39.35, 39.6, 40.0)
				ang = hacia(ang, cal.AGARRA_ARRIBA, ven(t, 38.7, 39.1, 39.55, 39.9))
				ang = hacia(ang, ag.ang, ven(t, 39.05, 39.35, 39.5, 39.7))
				extra.dz = ag.dz * k2
				ang = hacia(ang, cal.BOCA, u(t, 39.6, 40.15) * (1 - u(t, 40.6, 41.0) * 0.6))
				if t >= 40.3 and t < 40.9 then ang = suma(ang, {Neck = vv(3 * math.sin((t - 40.3) * 30))}) end -- mastica
				if t >= 40.7 then ang = suma(ang, {Neck = vv(4, -28 * u(t, 40.7, 41.0))}) end -- a cámara
				if t >= 43.6 then ang = suma(ang, {Neck = vv(0, 28 * u(t, 43.6, 44.0))}) end
			end
		end
		local p = PP + V(0, 0, extra.dz or 0)
		local d = CFrame.Angles(0, rad(yaw), 0).LookVector
		root = raizDe(A.Max, p, d)
		extra.giro = s
	end
	return root, ang, extra
end

-- ================= LEO =================
local function fLeo(t)
	local ang = respirar(t, 1.3)
	local root
	if t < 4.8 then
		root = raizDe(A.Leo, LS, V(-1, 0, -0.15))
		local k = ven(t, 0.35, 0.55, 1.9, 2.3)
		ang = hacia(ang, cal.LEO_GRITA, k)
		ang = suma(ang, {Waist = vv(-6 * k), Neck = vv(10 * k + 3 * math.sin(t * 22) * k)})
		if t >= 2.3 then ang = suma(ang, {Neck = vv(0, -30 * u(t, 2.3, 2.6))}) end -- mira hacia la puerta
		return root, ang
	end
	local c = cal.Leo
	root = c.root
	ang = suma(ang, c.ang)
	-- se miran con Nico (7.2-8.3)
	ang = suma(ang, {Neck = vv(0, 28 * ven(t, 7.2, 7.45, 8.0, 8.3))})
	-- mira hacia abajo a Max con la lupa
	ang = suma(ang, {Neck = vv(-22 * ven(t, 18.2, 18.6, 21.1, 21.3), -24 * ven(t, 18.2, 18.6, 24.6, 25.0))})
	-- ¡Son nuevos! manos arriba
	local kb = ven(t, 21.3, 21.45, 22.0, 22.3)
	ang = hacia(ang, suma(cal.MANOS_ARRIBA_L, cal.MANOS_ARRIBA_R), kb)
	-- acusado: se echa atrás (en cámara lenta)
	local s = lenta(t)
	local kj = ven(s, 34.85, 35.05, 35.6, 36.2)
	ang = suma(ang, {Waist = vv(2 * kj), Neck = vv(14 * kj)})
	-- mira a Max con sospecha
	ang = suma(ang, {Neck = vv(0, 12 * ven(t, 36.6, 37.0, 42.2, 42.4))})
	-- palma a la cara
	local kf = u(t, 42.45, 42.75)
	ang = hacia(ang, cal.FACEPALM, kf)
	if t >= 42.45 then ang = suma(ang, {Neck = vv(-10 * kf), LeftShoulder = vv(0)}) end
	return root, ang
end

-- ================= NICO =================
local function fNico(t)
	local ang = respirar(t, 2.2)
	if t < 4.8 then
		local root = raizDe(A.Nico, NS, V(-0.8, 0, -0.6))
		ang = hacia(ang, cal.NICO_NERVIOS, 1)
		ang = suma(ang, {Neck = vv(0, 18 * ven(t, 0.4, 0.7, 2.0, 2.4))})
		if t >= 2.3 then ang = suma(ang, {Neck = vv(0, -35 * u(t, 2.3, 2.6))}) end
		ang = suma(ang, {Waist = vv(2 * math.sin(t * 17))}) -- tiembla
		return root, ang
	end
	local c = cal.Nico
	local root = c.root
	ang = suma(ang, c.ang)
	ang = suma(ang, {Neck = vv(0, -28 * ven(t, 7.2, 7.45, 8.0, 8.3))})
	-- se encoge ante la lámpara
	ang = suma(ang, {Neck = vv(-10 * ven(t, 9.0, 9.3, 13.2, 13.6), 6 * ven(t, 9.0, 9.3, 13.2, 13.6))})
	-- traga saliva
	if t >= 16.75 and t < 17.25 then ang = suma(ang, {Neck = vv(-7 * math.sin(math.pi * (t - 16.75) / 0.5))}) end
	-- mira la mancha y levanta el dedo
	ang = suma(ang, {Neck = vv(-14 * ven(t, 24.6, 24.9, 27.9, 28.3), -20 * ven(t, 24.6, 24.9, 27.9, 28.3))})
	ang = hacia(ang, cal.DEDO, ven(t, 25.3, 25.55, 27.75, 28.1))
	-- tiembla todo el interrogatorio
	if t > 8.6 and t < 36.4 then ang = suma(ang, {Waist = vv(0.8 * math.sin(t * 19))}) end
	-- sobresalto en la acusación
	local s = lenta(t)
	ang = suma(ang, {Neck = vv(8 * ven(s, 34.85, 35.0, 35.5, 36.0))})
	-- se seca la frente aliviado
	local kf = ven(t, 42.55, 42.85, 43.7, 44.0)
	ang = hacia(ang, suma(cal.FRENTE, {LeftShoulder = vv(0, 0, 8 * math.sin((t - 42.85) * 9))}), kf)
	return root, ang
end

-- ================= ropa con inercia (gabardina y bufanda) =================
local function aleteo(s)
	-- golpe al girar (34.7) y oscilación amortiguada
	if s < 34.72 then return 0 end
	local x = s - 34.72
	return math.exp(-x * 3.2) * math.sin(x * 13 + 0.3) * 1.0 + (x < 0.25 and x / 0.25 or 0) * 0.15 * math.exp(-x * 2)
end
local function ropa(cfs, s)
	local Mx = A.Max
	local a = aleteo(s)
	local abre = 0
	if s >= 34.72 then abre = math.clamp(math.sin(math.clamp((s - 34.72) / 0.35, 0, 1) * math.pi * 0.5), 0, 1) * math.exp(-math.max(0, s - 35.1) * 2.5) end
	for _, p in ipairs(Mx.por["Faldon"] or {}) do
		local c = cfs[p] if c then
			local lado = (c:ToObjectSpace(cfs[Mx.root]).Position.X > 0) and -1 or 1
			local th = rad(10 + 30 * math.abs(a)) * lado * math.min(1, math.abs(a) * 3)
			cfs[p] = c * CF(0, p.Size.Y / 2, 0) * CFrame.Angles(rad(-12 * a), 0, th) * CF(0, -p.Size.Y / 2, 0)
		end
	end
	for _, p in ipairs(Mx.por["FaldonBorde"] or {}) do
		local c = cfs[p] if c then
			local lado = (c:ToObjectSpace(cfs[Mx.root]).Position.X > 0) and -1 or 1
			local th = rad(10 + 30 * math.abs(a)) * lado * math.min(1, math.abs(a) * 3)
			local h = 0.9 / 2 + 0.47
			cfs[p] = c * CF(0, h, 0) * CFrame.Angles(rad(-12 * a), 0, th) * CF(0, -h, 0)
		end
	end
	-- solapa derecha se abre (deja salir la porción)
	for _, nm in ipairs({"SolapaD", "SolapaI"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] if c then
				local sg = (nm == "SolapaD") and 1 or -1
				local ang = rad(75 * abre * ((nm == "SolapaD") and 1 or 0.45))
				cfs[p] = c * CF(sg * p.Size.X / 2, 0, 0) * CFrame.Angles(0, -sg * ang, 0) * CF(-sg * p.Size.X / 2, 0, 0)
			end
		end
	end
	-- punta de la bufanda: sigue el movimiento con retraso
	for _, nm in ipairs({"BufandaPunta", "Mancha", "ManchaGota", "ManchaGota2", "Fleco0", "Fleco1", "Fleco2", "Fleco3"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] local b = Mx.por["BufandaPunta"][1]
			if c and cfs[b] and (c.Position - cfs[b].Position).Magnitude < 1.2 then
				local piv = cfs[b] * CF(0, b.Size.Y / 2, 0)
				local rot = CFrame.Angles(rad(-35 * math.abs(a)), 0, rad(25 * a))
				cfs[p] = piv * rot * piv:ToObjectSpace(c)
			end
		end
	end
end

-- ================= iluminación =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Detective") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Detective" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
	end
	local noir = (t >= 4.8 and t < TL)
	local LU = SET.Luces
	if noir then
		L.ClockTime = 0 L.Brightness = 0.3 L.Ambient = C3(20, 20, 30) L.OutdoorAmbient = C3(18, 20, 32)
		L.ExposureCompensation = 0.2 L.EnvironmentDiffuseScale = 0.05 L.EnvironmentSpecularScale = 0.2
		cc.Saturation = -0.5 cc.Contrast = 0.32 cc.Brightness = 0.02 cc.TintColor = C3(226, 232, 255)
		if E._bloom then E._bloom.Intensity = 0.8 E._bloom.Threshold = 1.4 E._bloom.Size = 30 end
		if E._atm then E._atm.Density = 0.05 E._atm.Haze = 0 E._atm.Glare = 0 end
		if E._sun then E._sun.Enabled = false end
		LU.FocoColgante.Luz.Enabled = false LU.FocoColgante.Color = C3(80, 76, 70)
		LU.LamparaPasillo.Luz.Enabled = false LU.LamparaPasillo.Color = C3(90, 86, 80)
		LU.LuzBajoGabinete.Luz.Enabled = false LU.LuzBajoGabinete.Color = C3(70, 70, 70)
		LU.Pantalla.Luz.Enabled = false
		local v = LU.LuzVentana.Luz v.Color = C3(170, 192, 255) v.Brightness = 14 * u(t, 5.15, 5.6) + 4 v.Angle = 34
		LU.LuzContra.Luz.Enabled = false
		SET.Exterior.FondoCielo.Color = C3(30, 40, 78) SET.Exterior.FondoCielo.Material = Enum.Material.Neon
		for _, b in ipairs(SET.Exterior:GetChildren()) do if b.Name == "EdificioLejano" then b.Color = C3(18, 20, 30) end end
		-- lámpara de escritorio (clic a las 6.35, zumbido: leve parpadeo inicial)
		local on = t >= 6.35
		local fl = (t >= 6.35 and t < 6.55) and (0.6 + 0.4 * math.sin(t * 90)) or 1
		P.luzLamp.Enabled = on P.resplandor.Enabled = on
		P.luzLamp.Brightness = 5 * fl P.resplandor.Brightness = 1.0 * fl P.luzLamp.Angle = 55 P.luzLamp.Range = 16
		P.foco.Color = on and C3(255, 236, 190) or C3(90, 86, 76)
		P.foco.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
	else
		L.ClockTime = 14.2 L.Brightness = 2.2 L.Ambient = C3(104, 96, 88) L.OutdoorAmbient = C3(128, 128, 136)
		L.ExposureCompensation = 0.15 L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
		cc.Saturation = 0.18 cc.Contrast = 0.12 cc.Brightness = 0.02 cc.TintColor = C3(255, 248, 238)
		if E._bloom then E._bloom.Intensity = 0.45 E._bloom.Threshold = 1.8 E._bloom.Size = 24 end
		if E._atm then E._atm.Density = 0.1 E._atm.Haze = 0.2 E._atm.Glare = 0 end
		LU.FocoColgante.Luz.Enabled = true LU.FocoColgante.Color = C3(255, 240, 210)
		LU.LamparaPasillo.Luz.Enabled = true LU.LamparaPasillo.Color = C3(255, 236, 200)
		LU.LamparaPasillo.Luz.Brightness = (t < 4.8) and 9 or 3
		LU.LuzContra.Luz.Enabled = (t >= 2.3 and t < 4.8)
		if t >= 2.3 and t < 4.8 then L.ExposureCompensation = -1.1 L.Ambient = C3(40, 36, 34) L.OutdoorAmbient = C3(60, 60, 66) LU.FocoColgante.Luz.Enabled = false LU.Pantalla.Luz.Enabled = false end
		LU.LuzBajoGabinete.Luz.Enabled = true LU.LuzBajoGabinete.Color = C3(255, 240, 210)
		LU.Pantalla.Luz.Enabled = true
		local v = LU.LuzVentana.Luz v.Color = C3(255, 236, 200) v.Brightness = 3 v.Angle = 30
		SET.Exterior.FondoCielo.Color = C3(150, 190, 230) SET.Exterior.FondoCielo.Material = Enum.Material.SmoothPlastic
		for _, b in ipairs(SET.Exterior:GetChildren()) do if b.Name == "EdificioLejano" then b.Color = C3(120, 130, 150) end end
		local on = t >= TL -- después del giro la lámpara sigue prendida, pero la sala está iluminada
		P.luzLamp.Enabled = on P.resplandor.Enabled = on P.luzLamp.Brightness = 2 P.resplandor.Brightness = 0.4
		P.foco.Color = on and C3(255, 236, 190) or C3(90, 86, 76)
		P.foco.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
	end
end

-- ================= apoyo de pies =================
local function apoyar(R, root, ang)
	local c = R.fk(root, ang)
	local sube = 0
	for _, n in ipairs({"Suela", "V_Pie", "LeftFoot", "RightFoot"}) do
		for _, p in ipairs(R.por[n] or {}) do
			local cc = c[p]
			if cc then
				local fl = piso(cc.Position.X, cc.Position.Z) + 0.005
				for _, q in ipairs(esquinas(cc, p.Size)) do if fl - q.Y > sube then sube = fl - q.Y end end
			end
		end
	end
	if sube > 0 then root = root + V(0, sube, 0) c = R.fk(root, ang) end
	return c
end

-- ================= aplicar =================
function E.aplicar(t)
	local Mx = A.Max
	-- MAX
	local rM, aM, ex = fMax(t)
	local cfsM = apoyar(Mx, rM, aM)
	ropa(cfsM, ex.giro or 0)
	Mx.poner(cfsM)
	local asomo = Mx.m:FindFirstChild("Asomo")
	if asomo then asomo.LocalTransparencyModifier = (t >= 34.93) and 1 or 0 end
	-- LEO y NICO
	local rL, aL = fLeo(t)
	local cfsL = (t < 4.8) and apoyar(A.Leo, rL, aL) or A.Leo.fk(rL, aL) A.Leo.poner(cfsL)
	local rN, aN = fNico(t)
	local cfsN = (t < 4.8) and apoyar(A.Nico, rN, aN) or A.Nico.fk(rN, aN) A.Nico.poner(cfsN)
	-- PERSIANA: arriba (día) -> baja e inclina (5.2-5.75) -> sube de golpe con la luz (36.4)
	local baja = u(t, 5.2, 5.75) * (t < TL and 1 or 0)
	local inc = rad(-38 * u(t, 5.55, 5.8)) * (t < TL and 1 or 0)
	for i, s in ipairs(P.tablillas) do
		local y0 = s:GetAttribute("Y0")
		local arriba = O.Y + 7.45 - (i - 1) * 0.028
		local y = arriba + (y0 - arriba) * baja
		s.CFrame = CF(s.Position.X, y, s.Position.Z) * CFrame.Angles(0, 0, inc)
	end
	local yb = O.Y + 7.42 + ((O.Y + 3.52) - (O.Y + 7.42)) * baja
	P.barra.CFrame = CF(P.barra.Position.X, yb, P.barra.Position.Z)
	-- LÁMPARA: apunta a la mesa, luego a las sillas (6.55-6.9), luego a Nico (8.8-9.3)
	local obj
	local sillas = W(0, 3.2, 5.4)
	local nico = W(-2.1, 3.7, 5.4)
	if t < 6.55 then obj = W(-0.4, TOPE, 1.4)
	elseif t < 8.8 then obj = W(-0.4, TOPE, 1.4):Lerp(sillas, u(t, 6.55, 6.9))
	elseif t < 17.6 then obj = sillas:Lerp(nico, u(t, 8.8, 9.3) * (1 - u(t, 17.2, 17.6)))
	else obj = sillas end
	local hcf = CFrame.lookAt(P.piv, obj) * CFrame.Angles(0, rad(90), 0)
	P.cab.CFrame = hcf * CF(0.12, 0, 0)
	P.foco.CFrame = hcf * CF(0.48, 0, 0)
	-- LUPA
	local lupaVis = ex.lupa
	if lupaVis then
		local h = cfsM[Mx.m.RightHand].Position
		local haciaLente = plano(cal.LENTE - h)
		if haciaLente.Magnitude < 0.2 then haciaLente = cfsM[Mx.root].LookVector end
		local base = CFrame.lookAt(h, h + haciaLente.Unit)
		for _, x in ipairs(P.lupa) do x[1].CFrame = base * x[2] end
		P._lupaPos = (base * CF(0, 0, -0.95)).Position
	else for _, x in ipairs(P.lupa) do x[1].CFrame = FUERA end end
	-- PORCIÓN: bolsillo -> vuelo en cámara lenta -> mesa -> mano -> mordida
	local pcf
	local porVis = t >= 34.93
	if porVis then
		local fin = CF(LP + V(0, 0.065, 0)) * CFrame.Angles(0, rad(25), 0)
		if t < TL then
			local k = math.clamp((t - 34.93) / (TL - 34.93), 0, 1)
			if not E._salida then E._salida = (cfsM[Mx.m.UpperTorso] * CF(0.55, -0.3, -0.75)).Position end
			local p0 = E._salida
			local pos = p0:Lerp(fin.Position, k) + V(0, 1.25 * math.sin(math.pi * k), 0)
			pcf = CF(pos) * CFrame.Angles(k * 7.5, k * 4.5, k * 2.1) * (fin - fin.Position):Lerp(CF(), 1 - k)
		elseif t < 39.45 then
			local rebote = (t < TL + 0.2) and 0.06 * math.sin(math.pi * (t - TL) / 0.2) or 0
			pcf = fin + V(0, rebote, 0)
		else
			local h = cfsM[Mx.m.RightHand].Position + V(0, 0.33, 0)
			local cab = cfsM[Mx.m.Head]
			local boca = (cab * CF(0, -0.35, -0.7)).Position
			local k = u(t, 39.45, 39.9)
			local mano = CFrame.lookAt(h, boca) * CF(0, 0, -0.25)
			pcf = fin:Lerp(mano, k)
		end
	else E._salida = nil end
	if pcf then
		P._porPos = pcf.Position
		local mordida = t >= 40.25
		for q, r in pairs(P.porRel) do
			if mordida and (q.Name == "Punta" or q.Name == "PepPunta") then q.CFrame = FUERA else q.CFrame = pcf * P.porCentro * r end
		end
	else for q in pairs(P.porRel) do q.CFrame = FUERA end P._porPos = nil end
	-- LUCES DE PERSONAJE
	local noir = (t >= 4.8 and t < TL)
	for n, q in pairs(P.caraLuz) do
		local cfs = (n == "Max") and cfsM or ((n == "Leo") and cfsL or cfsN)
		local cab = cfs[A[n].m.Head]
		q.CFrame = cab * CF(0.4, -0.35, -2.3)
		q.Luz.Range = 9 q.Luz.Brightness = noir and ((n == "Max") and ((t >= 33.4) and 1.3 or 1.5) or 0.35) or 0
	end
	if P.luzPorcion then P.luzPorcion.Brightness = (t >= 34.93 and t < TL) and 1.5 or 0 P.luzPorcion.Range = 5 end
	-- GOTA DE SUDOR de Nico (11.9-12.9 y 16.6-17.4)
	local gv = false
	for _, g in ipairs({{11.9, 12.9}, {16.55, 17.4}, {25.3, 26.2}}) do
		if t >= g[1] and t < g[2] then
			local k = (t - g[1]) / (g[2] - g[1])
			local cab = cfsN[A.Nico.m.Head]
			P.gota.CFrame = cab * CF(0.72, 0.45 - 0.6 * k * k, -0.25)
			P.gota.Size = V(0.12, 0.16 + 0.04 * k, 0.12)
			gv = true
		end
	end
	if not gv then P.gota.CFrame = FUERA end
	return cfsM, cfsL, cfsN
end

-- ================= caras por tiempo real =================
E.caras = {
	{0, "Leo", "decidido"}, {0, "Nico", "preocupado"}, {0, "Max", "decidido"}, {2.3, "Leo", "sorpresa"}, {2.3, "Nico", "sorpresa"},
	{2.75, "Max", "sospecha"}, {4.6, "Max", "decidido"}, {6.9, "Leo", "normal"}, {6.9, "Nico", "preocupado"},
	{9.4, "Max", "sospecha"}, {9.6, "Nico", "miedo"}, {13.3, "Max", "decidido"}, {16.5, "Max", "sospecha"},
	{18.5, "Leo", "sospecha"}, {21.3, "Leo", "decidido"}, {22.3, "Max", "sospecha"}, {22.4, "Leo", "preocupado"},
	{24.6, "Nico", "sorpresa"}, {25.3, "Nico", "preocupado"}, {26.85, "Max", "decidido"}, {28.4, "Max", "sospecha"},
	{33.6, "Max", "decidido"}, {34.95, "Leo", "sorpresa"}, {34.95, "Nico", "miedo"},
	{36.5, "Max", "sorpresa"}, {36.7, "Leo", "sospecha"}, {36.7, "Nico", "sorpresa"}, {37.6, "Max", "preocupado"},
	{38.7, "Max", "normal"}, {40.3, "Max", "feliz"}, {40.9, "Max", "decidido"}, {42.45, "Leo", "preocupado"}, {42.6, "Nico", "feliz"},
	{43.9, "Max", "feliz"},
}
local function R_(m) local p = m:FindFirstChild("CaraPlano") return p and p.Cara.R end
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
	-- boca con la voz (sincronía labial) + ojo que tiembla
	for n, a in pairs(A) do
		local R = R_(a.m)
		if R then
			local k, habla = boca(n, t)
			if n == "Max" and t >= 40.3 and t < 40.9 then k = 0.25 + 0.25 * math.sin((t - 40.3) * 30) habla = true end -- mastica
			if habla then
				R.Boca.Tapa.Visible = k < 0.15
				R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
				R.Boca.Rotation = 0
				a._hablo = true
			elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "normal") end
			if n == "Max" and t >= 37.6 and t < 38.6 then
				local tw = (math.sin(t * 47) > 0.3) and 0.1 or 0.26
				R.OjoD.Size = UDim2.fromScale(0.12, tw) R.CejaD.Rotation = (tw < 0.2) and 18 or -6
			end
		end
	end
end
function E.parpadear(t)
	for n, a in pairs(A) do
		local off = (n == "Leo") and 0.9 or ((n == "Nico") and 1.7 or 0)
		local on = ((t + off) % 2.7) < 0.12
		if n == "Nico" and t > 8.6 and t < 36.4 then on = ((t + off) % 1.1) < 0.1 end -- parpadea nervioso
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Estructura, SET.Muebles, SET.Ventana, SET.Props.Lampara, SET.Props.CajaPizza}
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
	local malos = {}
	local lista2 = {}
	local function nota(k, t)
		local r = malos[k]
		if r and t - r[2] <= paso * 1.6 then r[2] = t else r = {t, t} malos[k] = r table.insert(lista2, {k, r}) end
	end
	for t = 0, total or 49, paso do
		E.aplicar(t)
		for _, x in ipairs(lista) do x.q.CFrame = x.p.CFrame end
		for _, x in ipairs(lista) do
			if x.p.Position.Y > O.Y - 50 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.SetDetective.", ""), t) end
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
function E.miniatura()
	E.aplicar(20)
	E.luz(20)
	local Mx = A.Max
	local root = raizDe(Mx, PP + V(0, 0, 0.3), V(0.12, 0, 1))
	local c0 = Mx.fk(root, {})
	local cab0 = c0[Mx.m.Head]
	local base = {Neck = vv(-4, 6, 0), Waist = vv(-6)}
	local der = alcanzar(Mx, root, base, "Right", (cab0 * CF(0.75, -1.0, -0.95)).Position)
	local ang = suma(base, der)
	local c = Mx.fk(root, ang)
	ropa(c, 34.9)
	Mx.poner(c)
	pcall(Caras.poner, Mx.m, "sospecha")
	local cab = c[Mx.m.Head]
	-- lupa delante del ojo, de frente a la cámara
	local h = c[Mx.m.RightHand].Position
	local lente = (cab * CF(0.32, 0.05, -1.1)).Position
	local haciaCam = (cab * CF(0, 0, -5)).Position - lente
	local bcf = CFrame.lookAt(h, h + (lente - h).Unit * 0.95, haciaCam.Unit)
	bcf = CFrame.lookAt(h, lente, haciaCam.Unit)
	for _, x in ipairs(P.lupa) do x[1].CFrame = bcf * x[2] end
	-- la porción asomando del bolsillo
	local ut = c[Mx.m.UpperTorso]
	local pc = ut * CF(0.55, -0.05, -0.68) * CFrame.Angles(rad(-75), rad(15), 0)
	for q, r in pairs(P.porRel) do q.CFrame = pc * P.porCentro * r end
	P.luzPorcion.Brightness = 1.2
	P.caraLuz.Max.Luz.Brightness = 1.6
	P.caraLuz.Max.CFrame = cab * CF(-0.6, -0.2, -2.6)
	local asomo = Mx.m:FindFirstChild("Asomo") if asomo then asomo.LocalTransparencyModifier = 1 end
	return CFrame.lookAt((cab * CF(-0.55, -0.55, -5.2)).Position, (cab * CF(0, -0.85, 0)).Position)
end
return E
]=====])
mk("ModuleScript", "Planos", [=====[-- Planos de "Detective Max" (ModuleScript en ReplicatedStorage/ShortDetective/Planos)
-- s = foco (Max, Leo, Nico, Caja, Lampara, ManoD, Lupa, Mancha, Porcion) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición. mov: in / out / still / snap / grua (cam -> cam2, p -> p2) / orbita (orb = {radio, alto, ang0, ang1})
local V = Vector3.new
local O = V(600, 300, -500)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 49.0
P.planos = {
	-- EL CRIMEN
	{t0 = 0.0, t1 = 1.1, s = "Caja", d = V(-0.45, 0.85, -0.6), dist = 3.0, fov = 44, mov = "snap", shake = true},
	{t0 = 1.1, t1 = 2.3, p = W(6.4, 3.6, 1.3), cam = W(0.0, 4.4, -4.8), fov = 46, mov = "in"},
	{t0 = 2.3, t1 = 4.6, p = W(-5, 4.3, -9.0), cam = W(-3.7, 1.7, -3.4), fov = 42, mov = "in"},
	{t0 = 4.6, t1 = 5.1, s = "ManoD", d = V(0.2, 0.15, 1), dist = 2.6, fov = 40, mov = "still"},
	-- MONTAJE NOIR
	{t0 = 5.1, t1 = 6.0, p = W(-10.3, 4.6, 2.6), cam = W(-6.5, 4.6, 6.8), fov = 50, mov = "in"},
	{t0 = 6.0, t1 = 6.9, s = "Lampara", d = V(0.45, 0.1, 0.9), dist = 2.2, fov = 46, mov = "in"},
	{t0 = 6.9, t1 = 8.6, p = W(0, 3.4, 5.4), cam = W(0.9, 4.0, -0.6), fov = 46, mov = "in"},
	-- INTERROGATORIO A NICO
	{t0 = 8.6, t1 = 9.4, p = W(-2.1, 3.4, 5.2), cam = W(2.6, 4.4, -3.6), fov = 40, mov = "still"},
	{t0 = 9.4, t1 = 11.6, s = "Max", d = V(0.3, -0.08, 1), dist = 4.8, ly = -0.45, fov = 40, mov = "in"},
	{t0 = 11.6, t1 = 13.3, s = "Nico", d = V(0.22, 0.04, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "still"},
	{t0 = 13.3, t1 = 14.6, p = W(-0.6, 3.6, 0.2), cam = W(-6.0, 3.1, -3.4), fov = 46, mov = "in", dutch = 6},
	{t0 = 14.6, t1 = 16.4, s = "Max", d = V(-0.25, -0.12, 1), dist = 4.2, ly = -0.35, fov = 40, mov = "in", dutch = 5},
	{t0 = 16.4, t1 = 17.5, s = "Nico", d = V(0.3, 0.0, -1), dist = 3.2, ly = -0.15, fov = 38, mov = "still"},
	-- LOS ZAPATOS DE LEO
	{t0 = 17.5, t1 = 18.6, p = W(3.7, 2.6, 4.9), cam = W(7.9, 3.9, 1.0), fov = 46, mov = "in"},
	{t0 = 18.6, t1 = 21.2, s = "Lupa", d = V(0.25, 1, -0.55), dist = 2.2, fov = 40, mov = "in"},
	{t0 = 21.2, t1 = 22.2, s = "Leo", d = V(0.12, 0.08, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "in", shake = true},
	{t0 = 22.2, t1 = 24.6, s = "Max", d = V(-1, -0.1, -0.8), dist = 4.2, ly = -0.25, fov = 40, mov = "in"},
	-- LA PISTA
	{t0 = 24.6, t1 = 25.3, s = "Mancha", d = V(-0.6, 0.75, -0.3), dist = 1.7, fov = 34, mov = "in"},
	{t0 = 25.3, t1 = 26.8, s = "Nico", d = V(0.4, 0.05, -1), dist = 4.3, ly = 0.1, fov = 42, mov = "still"},
	{t0 = 26.8, t1 = 28.4, p = W(4.8, 3.1, 5.0), cam = W(2.4, 3.7, 2.4), fov = 44, mov = "in"},
	-- LA DEDUCCIÓN
	{t0 = 28.4, t1 = 31.0, s = "Max", mov = "orbita", orb = {5.0, 0.4, -70, -125}, ly = -0.6, fov = 44},
	{t0 = 31.0, t1 = 33.4, s = "Max", d = V(-1, 0.02, -0.55), dist = 5.0, ly = -0.35, fov = 40, mov = "in"},
	{t0 = 33.4, t1 = 34.5, s = "Max", d = V(0.12, -0.02, -1), dist = 4.6, ly = -0.35, fov = 38, mov = "in"},
	{t0 = 34.5, t1 = 34.95, p = W(0.4, 3.6, -2.6), cam = W(-2.6, 3.4, -6.0), fov = 46, mov = "snap", shake = true},
	-- EL GIRO
	{t0 = 34.95, t1 = 36.6, p = W(0.35, 3.3, -2.8), cam = W(0.7, 2.8, 0.7), fov = 52, mov = "in"},
	{t0 = 36.6, t1 = 37.6, p = W(0.3, 3.4, 1.4), cam = W(-6.4, 6.4, -4.3), fov = 50, mov = "still"},
	{t0 = 37.6, t1 = 38.6, s = "Max", d = V(0.15, -0.45, 1), dist = 2.4, ly = -0.4, fov = 34, mov = "still"},
	{t0 = 38.6, t1 = 40.8, s = "Max", d = V(0.55, 0.08, 1), dist = 4.2, ly = -0.7, fov = 42, mov = "in"},
	{t0 = 40.8, t1 = 42.4, s = "Max", d = V(-0.55, 0.0, 1), dist = 3.8, ly = -0.2, fov = 38, mov = "still"},
	{t0 = 42.4, t1 = 44.0, p = W(0, 2.8, 5.4), cam = W(0, 3.5, -0.4), fov = 52, mov = "in"},
	-- CIERRE
	{t0 = 44.0, t1 = 46.5, p = W(0.3, 3.4, 0.0), cam = W(-5.5, 6.0, 7.4), p2 = W(0.3, 3.0, 0.4), cam2 = W(-7.6, 8.4, 9.2), fov = 46, fov2 = 52, mov = "grua"},
	{t0 = 46.5, t1 = 49.0, p = W(0.3, 3.0, 0.4), cam = W(-7.6, 8.4, 9.2), fov = 52, mov = "still"},
}
for i, x in ipairs(P.planos) do x.n = i end

-- cámara del plano en el tiempo t (la usan el rodaje y la revisión)
local ultimo = {}
function P.camara(t, E, sp)
	if not sp then sp = P.planos[1] for _, x in ipairs(P.planos) do if t >= x.t0 then sp = x end end end
	local base
	if sp.s then
		local f = E.focos[sp.s]
		base = f and f()
		if not base or base.Y < O.Y - 50 then base = ultimo[sp.n] or sp.p or W(0, 3, 1) end
	else base = sp.p end
	ultimo[sp.n] = base
	local lt = t - sp.t0
	local du = sp.t1 - sp.t0
	local u = math.clamp(lt / du, 0, 1)
	local e = u * u * (3 - 2 * u)
	local objetivo = base + V(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then if lt < 0.25 then k = 1.45 - 0.45 * (lt / 0.25) else k = 1 - 0.05 * (lt - 0.25) / math.max(du - 0.25, 0.1) end end
	local pos
	local fov = sp.fov or 50
	if sp.mov == "grua" then
		objetivo = sp.p:Lerp(sp.p2, e) pos = sp.cam:Lerp(sp.cam2, e)
		fov = fov + ((sp.fov2 or fov) - fov) * e
	elseif sp.mov == "orbita" then
		local o = sp.orb local a = math.rad(o[3] + (o[4] - o[3]) * e)
		pos = objetivo + V(math.cos(a) * o[1], o[2], math.sin(a) * o[1])
	elseif sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	return pos, objetivo, fov, sp, lt
end
return P
]=====])
mk("ModuleScript", "Instalar", [=====[-- Instalador del short "Detective Max" (ModuleScript; se ejecuta con require desde la barra de comandos en modo edición).
-- Apaga los scripts de otros episodios, crea a Nico (y lo guarda en el Reparto), arma ReplicatedStorage/ShortDetective
-- (Reparto, Escena, Planos) y el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V, C3 = Vector3.new, Color3.fromRGB
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Detective") then s.Enabled = false end end end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
workspace.StreamingEnabled = false
-- ===== Nico: vecino nervioso (nuevo) a partir del cuerpo articulado de Leo =====
local viejo = SS.Reparto:FindFirstChild("Nico") if viejo then viejo:Destroy() end
local nico = SS.Reparto.Leo:Clone() nico.Name = "Nico"
local PIEL, SUETER, SUETER2, PANTALON, PELO, ZAP = C3(250, 218, 186), C3(214, 168, 58), C3(176, 132, 40), C3(118, 84, 60), C3(206, 96, 42), C3(150, 52, 48)
for _, p in ipairs(nico:GetDescendants()) do
	if p:IsA("BasePart") then
		if p:IsA("UnionOperation") then p.UsePartColor = true end
		local n = p.Name
		if n == "V_Cabeza" or n == "V_Puno" then p.Color = PIEL
		elseif n == "V_Torso" or n == "V_BrazoSup" or n == "V_Antebrazo" then p.Color = SUETER p.Material = Enum.Material.Fabric
		elseif n == "FranjaBaja" or n == "PunoRojo" then p.Color = SUETER2 p.Material = Enum.Material.Fabric
		elseif n == "Camiseta" then p.Color = SUETER2 p.Size = V(0.3, 0.3, 0.04)
		elseif n == "Parche" then p:Destroy()
		elseif n == "CuelloBlanco" then p.Color = C3(245, 245, 240)
		elseif n == "V_Cinturon" or n == "V_Muslo" or n == "V_Pierna" or n == "Doblez" then p.Color = PANTALON p.Material = Enum.Material.Fabric
		elseif n == "V_Pie" then p.Color = ZAP
		elseif n == "Suela" then p.Color = C3(240, 240, 235)
		elseif n == "Pelo" or n:find("^Punta") then p.Color = PELO
		elseif n == "GafasMarco" or n == "Puente" then p.Color = C3(60, 40, 30)
		elseif n == "Lente" then p.Color = C3(210, 235, 255) p.Material = Enum.Material.Glass p.Transparency = 0.55
		end
	end
end
-- rizos: las puntas del pelo más redondas
for _, p in ipairs(nico:GetChildren()) do if p:IsA("BasePart") and p.Name:find("^Punta") then p.Size = p.Size * V(1.1, 0.8, 1.1) end end
local hum = nico:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayName = "Nico" end
nico:ScaleTo(0.94)
nico.Parent = SS.Reparto
-- ===== carpeta del short =====
local x = RS:FindFirstChild("ShortDetective") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortDetective" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo", "Nico"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_Detective") if y then y:Destroy() end
local r = PAQ.Rodaje_Detective:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO Detective: Nico en el Reparto, ShortDetective listo, rodaje en StarterPlayerScripts")
return true
]=====])
mk("ModuleScript", "Revisar", [=====[-- Revisión en modo edición: calibra, recorre los 49 s y lista choques de cuerpos y de cámara.
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortDetective.Escena:Clone() m.Parent = RS.ShortDetective m.Name = "EscenaTmp"
local m2 = RS.ShortDetective.Planos:Clone() m2.Parent = RS.ShortDetective m2.Name = "PlanosTmp"
local E = require(m) local P = require(m2)
m:Destroy() m2:Destroy()
local t0 = os.clock()
E.preparar(workspace)
print(string.format("PREPARAR %.2fs", os.clock() - t0))
local malos = E.revisar(_G.PASO or 0.1, P.total)
print("CHOQUES " .. #malos)
for i = 1, #malos do print(malos[i]) end
-- cámara: dentro del cuarto y sin atravesar nada
local SET = workspace.SetDetective
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = {SET.Estructura, SET.Muebles, SET.Ventana, SET.Props, workspace.ActoresDetective}
local cm = {}
for t = 0, P.total - 0.01, 0.1 do
	E.aplicar(t)
	local pos, obj, fov, sp = P.camara(t, E)
	local l = pos - E.O
	local fuera = l.X < -10.7 or l.X > 10.7 or l.Z < -8.7 or l.Z > 10.7 or l.Y < 0.3 or l.Y > 9.6
	local hits = workspace:GetPartBoundsInRadius(pos, 0.3, op)
	if fuera or #hits > 0 then
		local k = "plano " .. sp.n .. (fuera and " FUERA" or (" en " .. hits[1]:GetFullName():gsub("Workspace.SetDetective.", "")))
		if not cm[k] then cm[k] = {t, t} else cm[k][2] = t end
	end
end
local n = 0
for k, r in pairs(cm) do n = n + 1 print(string.format("CAM %.1f-%.1f %s", r[1], r[2], k)) end
print("CAMARA problemas " .. n)
_G.EDET = E _G.PDET = P
if not _G.DM_VER then workspace.ActoresDetective:Destroy() end
return true
]=====])
mk("ModuleScript", "Vista", [=====[-- Vista previa en edición: deja la escena en el tiempo _G.TV y pone la cámara del plano (sin giro vertical).
local RS = game:GetService("ReplicatedStorage")
local T = _G.TV or 10
local E, P = _G.EDET, _G.PDET
if not E then
	local m = RS.ShortDetective.Escena:Clone() m.Parent = RS.ShortDetective local m2 = RS.ShortDetective.Planos:Clone() m2.Parent = RS.ShortDetective
	E = require(m) P = require(m2) m:Destroy() m2:Destroy()
	_G.EDET = E _G.PDET = P
end
if not workspace:FindFirstChild("ActoresDetective") then E.preparar(workspace) end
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
mk("LocalScript", "Rodaje_Detective", [=====[-- Rodaje de "Detective Max" (LocalScript en StarterPlayerScripts/Rodaje_Detective)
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

local carpeta = RS:WaitForChild("ShortDetective")
local E = require(carpeta:WaitForChild("Escena"))
local Planos = require(carpeta:WaitForChild("Planos"))
local vieja = workspace:FindFirstChild("ActoresDetective") if vieja then vieja:Destroy() end
E.preparar(workspace)
E.aplicar(0) E.luz(0)
cam.CFrame = CFrame.lookAt(E.W(0, 5, -6), E.W(0, 3, 1)) * CFrame.Angles(0, 0, math.rad(90))
task.wait(3) -- deja cargar texturas y sombras
if workspace:GetAttribute("MiniaturaDetective") then
	tapa.Visible = false
	local cf = E.miniatura()
	RunService:BindToRenderStep("MiniDetective", Enum.RenderPriority.Camera.Value + 1, function()
		cam.FieldOfView = 36
		cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	end)
	print("MINIATURA lista")
	return
end
local T0 = os.clock() + 1.5
print("READY T0 fijado")
local plano_n, hecho = 0, false
RunService:BindToRenderStep("RodajeDetective", Enum.RenderPriority.Camera.Value + 1, function()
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
print("PAQUETE cargado")
