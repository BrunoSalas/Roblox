-- Constructor del set "Casa Noir" (short Detective Max): sala-comedor con cocina, cuarto cerrado con techo,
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
