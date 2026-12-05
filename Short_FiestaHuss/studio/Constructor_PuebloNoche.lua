-- Constructor del set "Pueblo de noche" para el short "Everybody goes out partying… except me" (Huss Huss Huss).
-- Calle a lo largo de X (norte = +Z), suelo a y = 0 local. Crea workspace.SetFiesta. Todo anclado; nada flota.
-- Casa de Max al fondo de la calle (mira +X), cancha al sur, callejón y cochera de Leo al norte, casa de la fiesta junto a la cochera.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-900, 400, 900)
local function W(x, y, z) return O + V(x, y, z) end
local M = Enum.Material
local old = workspace:FindFirstChild("SetFiesta") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetFiesta" SET.Parent = workspace
local function carpeta(n, p) local f = Instance.new("Folder") f.Name = n f.Parent = p or SET return f end
local SU, ED, CM, GA, CL, CA, CJ, CALLE, LU, FI, GL, PR =
	carpeta("Suelos"), carpeta("Edificios"), carpeta("CasaMax"), carpeta("Garaje"), carpeta("CasaLeo"), carpeta("Cancha"),
	carpeta("Callejon"), carpeta("Calle"), carpeta("Luces"), carpeta("Fiesta"), carpeta("Globos"), carpeta("Props")
local rng = Random.new(7)

local function pz(par, nm, s, cf, col, mat, ex)
	local p = Instance.new("Part") p.Name = nm p.Size = s p.CFrame = cf p.Color = col p.Material = mat or M.SmoothPlastic
	p.Anchored = true p.CanCollide = false p.CanTouch = false p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if ex then for k, v in pairs(ex) do p[k] = v end end
	p.Parent = par return p
end
-- caja por esquinas locales (x0..x1, y0..y1, z0..z1)
local function caja(par, nm, x0, x1, y0, y1, z0, z1, col, mat, ex)
	return pz(par, nm, V(x1 - x0, y1 - y0, z1 - z0), CF(W((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)), col, mat, ex)
end

-- ================= suelos (todo lo que se pisa va en Suelos: la escena hace raycast aquí) =================
caja(SU, "Pasto", -140, 140, -2, 0, -110, 110, C3(38, 52, 34), M.Grass)
caja(SU, "Asfalto", -33, 60, -0.3, 0.03, -5, 5, C3(48, 50, 56), M.Asphalt)
caja(SU, "AceraNorte", -33, 60, -0.3, 0.12, 5, 9, C3(112, 112, 118), M.Concrete)
caja(SU, "AceraSur", -33, 60, -0.3, 0.12, -9, -5, C3(112, 112, 118), M.Concrete)
caja(SU, "PlazaMax", -36, -33, -0.3, 0.12, -9, 9, C3(120, 116, 110), M.Pavement)
caja(SU, "PisoMax", -49.4, -36, -0.3, 0.3, -7.4, 7.4, C3(110, 74, 48), M.WoodPlanks)
caja(SU, "PisoCancha", -14, 4, -0.3, 0.06, -28, -9, C3(56, 66, 92), M.Concrete)
caja(SU, "PisoCallejon", -0.6, 4, -0.3, 0.06, 9, 24, C3(70, 70, 74), M.Concrete)
caja(SU, "PisoGaraje", 4.6, 12.4, -0.3, 0.15, 9, 20.4, C3(132, 130, 124), M.Concrete)
caja(SU, "JardinLeo", 13, 30, -0.3, 0.08, 9, 12.5, C3(46, 70, 40), M.Grass)
-- marcas de la calle (sobre el asfalto, no coplanares)
for x = -30, 58, 6 do caja(CALLE, "Linea", x, x + 2.8, 0.03, 0.045, -0.15, 0.15, C3(210, 205, 170), M.SmoothPlastic, {CastShadow = false}) end
caja(SU, "BordilloN", -33, 60, 0.03, 0.16, 4.9, 5.1, C3(150, 150, 150), M.Concrete)
caja(SU, "BordilloS", -33, 60, 0.03, 0.16, -5.1, -4.9, C3(150, 150, 150), M.Concrete)

-- ================= ventanas de fachada =================
-- fachada que mira -Z en z = zf; ventana de ancho w, de y0 a y1, centrada en x
local function ventanaZ(par, x, y0, y1, w, zf, vidrio, nm)
	local g = pz(par, nm or "Vidrio", V(w, y1 - y0, 0.12), CF(W(x, (y0 + y1) / 2, zf - 0.04)), vidrio or C3(22, 26, 40), M.Glass, {Reflectance = 0.12})
	local mc = C3(214, 208, 196)
	pz(par, "Marco", V(w + 0.5, 0.25, 0.3), CF(W(x, y1 + 0.12, zf - 0.12)), mc)
	pz(par, "Alfeizar", V(w + 0.8, 0.22, 0.55), CF(W(x, y0 - 0.11, zf - 0.25)), mc)
	pz(par, "MarcoI", V(0.25, y1 - y0, 0.28), CF(W(x - w / 2 - 0.12, (y0 + y1) / 2, zf - 0.12)), mc)
	pz(par, "MarcoD", V(0.25, y1 - y0, 0.28), CF(W(x + w / 2 + 0.12, (y0 + y1) / 2, zf - 0.12)), mc)
	pz(par, "Travesano", V(w, 0.14, 0.18), CF(W(x, y0 + (y1 - y0) * 0.62, zf - 0.08)), mc)
	return g
end
-- fachada que mira +Z en z = zf (lado sur de la calle)
local function ventanaZs(par, x, y0, y1, w, zf)
	pz(par, "Vidrio", V(w, y1 - y0, 0.12), CF(W(x, (y0 + y1) / 2, zf + 0.04)), C3(22, 26, 40), M.Glass, {Reflectance = 0.12})
	local mc = C3(200, 196, 186)
	pz(par, "Marco", V(w + 0.5, 0.25, 0.3), CF(W(x, y1 + 0.12, zf + 0.12)), mc)
	pz(par, "Alfeizar", V(w + 0.8, 0.22, 0.55), CF(W(x, y0 - 0.11, zf + 0.25)), mc)
end
-- edificio macizo con fachada norte (mira -Z) o sur (mira +Z)
local function edificio(nm, x0, x1, z0, z1, h, col, colTecho, lado)
	local f = carpeta(nm, ED)
	caja(f, "Cuerpo", x0, x1, 0, h, z0, z1, col, M.Plaster)
	caja(f, "Cornisa", x0 - 0.3, x1 + 0.3, h, h + 0.6, z0 - 0.3, z1 + 0.3, colTecho, M.Concrete)
	caja(f, "Zocalo", x0 - 0.05, x1 + 0.05, 0, 0.9, z0 - 0.05, z1 + 0.05, C3(col.R * 255 * 0.6, col.G * 255 * 0.6, col.B * 255 * 0.6), M.Brick)
	local pisos = math.floor(h / 5.2)
	local nv = math.max(2, math.floor((x1 - x0) / 4.2))
	for k = 0, pisos - 1 do
		for i = 1, nv do
			local x = x0 + (x1 - x0) * (i - 0.5) / nv
			local y0 = 2.4 + k * 5.2
			if lado == "norte" then ventanaZ(f, x, y0, y0 + 2.8, 2.0, z0) else ventanaZs(f, x, y0, y0 + 2.8, 2.0, z1) end
		end
	end
	return f
end

-- ================= casa de Max (al fondo de la calle, fachada en x = -36 mirando +X) =================
do
	local f = CM
	local pared, trim = C3(104, 114, 146), C3(222, 216, 204)
	local XF0, XF1 = -36.6, -36       -- grosor del muro frontal
	-- muro frontal con hueco de ventana (z -5..0, y 3.2..7.2) y puerta (z 2..5, y 0.3..7.3)
	local H = 10
	caja(f, "MuroF_a", XF0, XF1, 0, H, -8, -5, pared, M.Plaster)
	caja(f, "MuroF_b", XF0, XF1, 0, 3.2, -5, 0, pared, M.Plaster)
	caja(f, "MuroF_c", XF0, XF1, 7.2, H, -5, 0, pared, M.Plaster)
	caja(f, "MuroF_d", XF0, XF1, 0, H, 0, 0.8, pared, M.Plaster)
	caja(f, "MuroF_e", XF0, XF1, 7.3, H, 0.8, 5.4, pared, M.Plaster)
	caja(f, "MuroF_f", XF0, XF1, 0, H, 5.4, 8, pared, M.Plaster)
	caja(f, "MuroAtras", -50, -49.4, 0, H, -8, 8, pared, M.Plaster)
	caja(f, "MuroS", -50, -36, 0, H, -8, -7.4, pared, M.Plaster)
	caja(f, "MuroN", -50, -36, 0, H, 7.4, 8, pared, M.Plaster)
	caja(f, "Techo", -50.4, -35.6, H, H + 0.6, -8.4, 8.4, C3(70, 60, 64), M.Concrete)
	caja(f, "Pretil", -50.4, -35.6, H + 0.6, H + 1.4, -8.4, -8.0, C3(70, 60, 64), M.Concrete)
	caja(f, "Pretil2", -50.4, -35.6, H + 0.6, H + 1.4, 8.0, 8.4, C3(70, 60, 64), M.Concrete)
	caja(f, "Pretil3", -36.0, -35.6, H + 0.6, H + 1.4, -8.4, 8.4, C3(70, 60, 64), M.Concrete)
	caja(f, "CieloRaso", -49.4, -36.6, H - 0.4, H, -7.4, 7.4, C3(60, 58, 64), M.Plaster)
	caja(f, "Zocalo", -36.05, -35.95, 0, 0.8, -8, -5, C3(70, 74, 96), M.Brick)
	-- ventana
	pz(f, "VidrioMax", V(0.08, 4, 5), CF(W(-36.3, 5.2, -2.5)), C3(190, 205, 235), M.SmoothPlastic, {Transparency = 0.88, Reflectance = 0.06, CastShadow = false})
	pz(f, "MarcoSup", V(0.5, 0.3, 5.6), CF(W(-35.9, 7.35, -2.5)), trim)
	pz(f, "Alfeizar", V(0.9, 0.25, 6.0), CF(W(-35.75, 3.08, -2.5)), trim)
	pz(f, "MarcoIzq", V(0.4, 4.2, 0.3), CF(W(-35.95, 5.2, -5.15)), trim)
	pz(f, "MarcoDer", V(0.4, 4.2, 0.3), CF(W(-35.95, 5.2, 0.15)), trim)
	pz(f, "AlfeizarIn", V(0.7, 0.18, 5.2), CF(W(-36.85, 3.1, -2.5)), C3(150, 120, 90), M.Wood)
	-- puerta ancha (bisagra en z = 5.4, se abre hacia afuera)
	local pu = pz(f, "Puerta", V(0.22, 6.96, 4.6), CF(W(-36.3, 0.32 + 3.48, 3.1)), C3(92, 52, 40), M.Wood)
	pz(f, "Pomo", V(0.18, 0.22, 0.22), CF(W(-36.12, 3.6, 1.3)), C3(212, 180, 90), M.Metal, {Shape = Enum.PartType.Ball})
		pz(f, "MarcoPuerta", V(0.45, 0.3, 5.2), CF(W(-35.95, 7.45, 3.1)), trim)
	pz(SU, "Escalon", V(1.6, 0.18, 5.0), CF(W(-35.2, 0.21, 3.1)), C3(150, 146, 140), M.Concrete)
	pz(f, "NumeroCasa", V(0.1, 0.6, 0.9), CF(W(-35.94, 8.3, 3.1)), C3(30, 30, 34))
	-- interior (casi a oscuras): repisa, sofá, lámpara apagada, cuadro
	caja(f, "Repisa", -49.2, -48.0, 0.3, 7.5, -6.8, -2.0, C3(84, 58, 40), M.Wood)
	for k = 1, 4 do caja(f, "Libros", -49.0, -48.3, 0.3 + 1.7 * k, 0.3 + 1.7 * k + 1.0, -6.5, -2.4, C3(60 + 30 * k, 50, 70 - 8 * k), M.SmoothPlastic) end
	caja(f, "SofaBase", -47.5, -44.5, 0.3, 1.9, 1.0, 6.6, C3(70, 60, 90), M.Fabric)
	caja(f, "SofaRespaldo", -47.5, -46.6, 1.9, 3.8, 1.0, 6.6, C3(70, 60, 90), M.Fabric)
	caja(f, "Mesita", -43.6, -41.8, 0.3, 2.0, -6.8, -5.0, C3(84, 58, 40), M.Wood)
	pz(f, "Lampara", V(1.1, 1.0, 1.1), CF(W(-42.7, 2.6, -5.9)), C3(220, 210, 180), M.Fabric)
	caja(f, "Cuadro", -49.35, -49.25, 4.5, 6.8, 1.5, 5.0, C3(160, 130, 90), M.Wood)
	caja(SU, "Alfombra", -46, -39, 0.3, 0.33, -3.5, 3.5, C3(110, 50, 60), M.Fabric)
	-- jardincito frente a la casa
	caja(f, "Maceta", -35.4, -34.4, 0.12, 1.0, -7.4, -6.4, C3(150, 80, 50), M.Brick)
	pz(f, "Arbusto", V(1.4, 1.2, 1.4), CF(W(-34.9, 1.55, -6.9)), C3(40, 70, 40), M.LeafyGrass, {Shape = Enum.PartType.Ball})
	caja(f, "Buzon", -34.0, -33.6, 0.12, 3.2, 6.6, 6.9, C3(60, 60, 66), M.Metal)
	caja(f, "BuzonCaja", -34.4, -33.2, 3.2, 4.0, 6.4, 7.1, C3(40, 70, 130), M.Metal)
end

-- ================= edificios de la calle =================
edificio("N1", -31, -17, 9, 22, 10.4, C3(126, 110, 96), C3(70, 62, 58), "norte")
edificio("N2", -16, -0.6, 9, 24, 15.6, C3(98, 106, 120), C3(64, 66, 74), "norte")
edificio("S1", -31, -16, -22, -9, 10.4, C3(120, 104, 112), C3(66, 58, 62), "sur")
edificio("S2", 6, 20, -22, -9, 10.4, C3(110, 120, 104), C3(60, 66, 58), "sur")
edificio("S3", 21, 38, -22, -9, 15.6, C3(122, 112, 100), C3(66, 60, 56), "sur")
edificio("N4", 31, 46, 9, 24, 10.4, C3(104, 100, 120), C3(60, 58, 70), "norte")
-- fin de la calle: árboles oscuros y siluetas lejanas
for i = 1, 26 do
	local x = rng:NextNumber(48, 80) local z = rng:NextNumber(-30, 30)
	local h = rng:NextNumber(7, 13)
	caja(ED, "Tronco", x - 0.4, x + 0.4, 0, h * 0.5, z - 0.4, z + 0.4, C3(50, 40, 32), M.Wood)
	pz(ED, "Copa", V(h * 0.55, h * 0.6, h * 0.55), CF(W(x, h * 0.72, z)), C3(26, 44, 30), M.LeafyGrass, {Shape = Enum.PartType.Ball})
end
for i = 1, 14 do
	local x = -60 + i * 9 local h = rng:NextNumber(18, 34)
	caja(ED, "Lejano", x, x + 8, 0, h, 60, 68, C3(24, 26, 38), M.Concrete)
	caja(ED, "Lejano", x, x + 8, 0, h, -68, -60, C3(24, 26, 38), M.Concrete)
end

-- ================= cancha de básquet (sur, x -14..4, z -28..-9) =================
do
	local f = CA
	-- líneas (no coplanares con el piso)
	local lc = C3(220, 220, 225)
	local function linea(x0, x1, z0, z1) caja(f, "Linea", x0, x1, 0.06, 0.075, z0, z1, lc, M.SmoothPlastic, {CastShadow = false}) end
	linea(-13.6, 3.6, -27.7, -27.5) linea(-13.6, 3.6, -9.5, -9.3) linea(-13.6, -13.4, -27.6, -9.4) linea(3.4, 3.6, -27.6, -9.4)
	linea(-13.6, 3.6, -18.6, -18.4)
	linea(-7.5, -2.5, -22, -21.8) linea(-7.5, -7.3, -27.6, -21.9) linea(-2.7, -2.5, -27.6, -21.9)
	-- reja: postes + barras (frente con portón abierto x -6..-4)
	local rc = C3(150, 156, 162)
	local function poste(x, z) pz(f, "Poste", V(0.22, 7.2, 0.22), CF(W(x, 3.6, z)), rc, M.Metal) end
	local function tramoX(x0, x1, z)
		for x = x0, x1 + 0.01, 0.6 do pz(f, "Barra", V(0.06, 6.9, 0.06), CF(W(x, 3.48, z)), rc, M.Metal, {CastShadow = true}) end
		for _, y in ipairs({0.4, 2.4, 4.6, 6.9}) do pz(f, "Larguero", V(x1 - x0, 0.1, 0.1), CF(W((x0 + x1) / 2, y, z)), rc, M.Metal) end
		poste(x0, z) poste(x1, z)
	end
	local function tramoZ(z0, z1, x)
		for z = z0, z1 + 0.01, 0.6 do pz(f, "Barra", V(0.06, 6.9, 0.06), CF(W(x, 3.48, z)), rc, M.Metal) end
		for _, y in ipairs({0.4, 2.4, 4.6, 6.9}) do pz(f, "Larguero", V(0.1, 0.1, z1 - z0), CF(W(x, y, (z0 + z1) / 2)), rc, M.Metal) end
		poste(x, z0) poste(x, z1)
	end
	tramoX(-14, -6.2, -9.6) tramoX(-3.8, 4, -9.6)
	tramoZ(-28, -9.6, -14) tramoZ(-28, -9.6, 4) tramoX(-14, 4, -28)
	-- portón abierto (hoja girada hacia adentro)
	pz(f, "HojaPorton", V(0.1, 6.0, 2.0), CF(W(-6.6, 3.1, -10.6)), rc, M.Metal)
	-- aro
	pz(f, "PosteAro", V(0.45, 10.5, 0.45), CF(W(-5, 5.25, -27.3)), C3(60, 64, 70), M.Metal)
	pz(f, "Tablero", V(4.2, 2.8, 0.18), CF(W(-5, 9.6, -26.6)), C3(235, 235, 235), M.SmoothPlastic)
	pz(f, "Cuadro", V(1.6, 1.1, 0.04), CF(W(-5, 9.1, -26.49)), C3(200, 60, 50), M.SmoothPlastic)
	pz(f, "Brazo", V(0.25, 0.25, 0.8), CF(W(-5, 9.6, -27.0)), C3(60, 64, 70), M.Metal)
	for k = 0, 15 do
		local a = k / 16 * math.pi * 2
		pz(f, "Aro", V(0.16, 0.1, 0.32), CF(W(-5 + math.cos(a) * 0.75, 8.55, -25.75 + math.sin(a) * 0.75)) * CFrame.Angles(0, -a, 0), C3(220, 90, 40), M.Metal)
	end
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		pz(f, "Red", V(0.04, 1.1, 0.04), CF(W(-5 + math.cos(a) * 0.62, 7.95, -25.75 + math.sin(a) * 0.62)) * CFrame.Angles(math.sin(a) * 0.25, 0, -math.cos(a) * 0.25), C3(230, 230, 230), M.Fabric)
	end
	-- balón
	local b = pz(f, "Balon", V(1.0, 1.0, 1.0), CF(W(-6, 0.56, -13.5)), C3(214, 104, 38), M.SmoothPlastic, {Shape = Enum.PartType.Ball})
	for k, r in ipairs({CFrame.Angles(0, 0, 0), CFrame.Angles(0, rad(90), 0)}) do
		local q = pz(f, "Costura", V(0.04, 1.01, 1.01), b.CFrame * r, C3(30, 20, 16), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
		q.Size = V(0.05, 1.02, 1.02)
		local w = Instance.new("WeldConstraint") w.Part0 = b w.Part1 = q w.Parent = q
	end
	-- banca
	caja(f, "Banca", -13.2, -11.2, 0.06, 1.6, -24, -19, C3(90, 66, 48), M.Wood)
	-- reflector viejo
	pz(f, "PosteReflector", V(0.4, 14, 0.4), CF(W(-13.6, 7, -10.2)), C3(70, 72, 78), M.Metal)
	local rf = pz(f, "Reflector", V(1.6, 1.0, 0.8), CF(W(-12.9, 13.6, -10.9)) * CFrame.Angles(rad(-35), rad(-30), 0), C3(200, 215, 255), M.Neon)
	local sl = Instance.new("SpotLight") sl.Name = "Luz" sl.Face = Enum.NormalId.Front sl.Angle = 75 sl.Range = 36 sl.Brightness = 2.4 sl.Color = C3(180, 200, 255) sl.Shadows = true sl.Parent = rf
	rf.Parent = LU
end

-- ================= callejón (x 0..4, entre N2 y la cochera) =================
do
	local f = CJ
	caja(f, "Contenedor", 2.4, 3.9, 0.06, 2.6, 17.5, 21.5, C3(40, 80, 60), M.Metal)
	caja(f, "TapaCont", 2.3, 4.0, 2.6, 2.8, 17.4, 21.6, C3(30, 60, 44), M.Metal)
	caja(f, "Cajas", -0.5, 0.6, 0.06, 1.4, 20.5, 22.5, C3(140, 110, 70), M.Cardboard)
	caja(f, "Cajas2", -0.5, 0.3, 1.4, 2.3, 21.0, 22.2, C3(150, 118, 76), M.Cardboard)
	caja(f, "Fondo", -0.6, 4, 0, 12, 23.6, 24, C3(80, 80, 86), M.Brick)
	caja(f, "Tuberia", -0.6, -0.35, 0.06, 15.6, 13.5, 13.75, C3(90, 92, 96), M.Metal)
	-- foco desnudo al fondo
	local fo = pz(f, "Foco", V(0.4, 0.5, 0.4), CF(W(2.5, 7.2, 23.3)), C3(200, 220, 255), M.Neon)
	local pl = Instance.new("PointLight") pl.Name = "Luz" pl.Range = 16 pl.Brightness = 1.2 pl.Color = C3(170, 195, 255) pl.Shadows = true pl.Parent = fo
	fo.Parent = LU
	-- sombra (silueta plana sobre el muro de la cochera, x = 3.97, mira -X). Se anima en la escena.
	local s = Instance.new("Model") s.Name = "Sombra" s.Parent = f
	local sc = C3(6, 8, 14)
	local function sp(nm, sz, off, sh)
		local q = pz(s, nm, sz, CF(W(3.975, 0, 15.5)) * off, sc, M.SmoothPlastic, {Transparency = 0.25, CastShadow = false, CanQuery = false})
		if sh then q.Shape = sh end
		q:SetAttribute("Off", true)
		return q
	end
	-- partes con su desplazamiento local (y, z) guardado en atributos
	local partes = {
		{"Cabeza", V(0.02, 1.9, 1.9), 7.3, 0.0, Enum.PartType.Cylinder},
		{"Torso", V(0.02, 3.0, 2.3), 4.9, 0.0},
		{"Cadera", V(0.02, 1.0, 2.1), 3.0, 0.0},
		{"PiernaI", V(0.02, 3.0, 0.9), 1.4, -0.6},
		{"PiernaD", V(0.02, 3.0, 0.9), 1.4, 0.6},
		{"BrazoI", V(0.02, 2.4, 0.7), 6.6, -1.1},
		{"BrazoD", V(0.02, 2.4, 0.7), 6.6, 1.1},
		{"Globo", V(0.02, 2.0, 2.0), 7.6, -1.6, Enum.PartType.Cylinder},
	}
	for _, x in ipairs(partes) do
		local q = sp(x[1], x[2], CF(0, x[3], x[4]), x[5])
		if x[5] == Enum.PartType.Cylinder then q.Size = V(0.02, x[2].Y, x[2].Z) q.CFrame = q.CFrame * CFrame.Angles(0, 0, 0) end
		q:SetAttribute("Y", x[3]) q:SetAttribute("Z", x[4])
	end
end

-- ================= cochera de Leo (x 4..13, z 9..21, frente en z = 9) =================
do
	local f = GA
	local pared = C3(150, 128, 104)
	local H = 8
	caja(f, "MuroF_I", 4, 4.8, 0, H, 9, 9.6, pared, M.Brick)
	caja(f, "MuroF_D", 12.2, 13, 0, H, 9, 9.6, pared, M.Brick)
	caja(f, "Dintel", 4.8, 12.2, 7.05, H, 9, 9.6, pared, M.Brick)
	caja(f, "MuroO", 4, 4.6, 0, H, 9.6, 21, pared, M.Brick)
	caja(f, "MuroE", 12.4, 13, 0, H, 9.6, 21, pared, M.Brick)
	caja(f, "MuroAtras", 4, 13, 0, H, 20.4, 21, pared, M.Brick)
	caja(f, "Techo", 3.7, 13.1, H, H + 0.5, 8.7, 21.3, C3(66, 58, 54), M.Concrete)
	caja(f, "CieloRaso", 4.6, 12.4, H - 0.3, H, 9.6, 20.4, C3(170, 160, 150), M.Plaster)
	caja(f, "CajaRollo", 4.9, 12.1, 6.6, 7.6, 9.65, 10.7, C3(110, 110, 116), M.Metal)
	-- portón enrollable: 7 tablillas (se animan)
	local tf = carpeta("Porton", f)
	for i = 1, 7 do
		local y = 0.2 + (i - 0.5) * 0.985
		local q = pz(tf, "Tablilla" .. i, V(7.36, 0.97, 0.16), CF(W(8.5, y, 9.3)), C3(196, 196, 202), M.Metal)
		q:SetAttribute("Y0", y - O.Y + O.Y)
	end
	-- manija (en la tablilla 3)
	local mj = pz(tf, "Manija", V(1.4, 0.22, 0.22), CF(W(8.5, 0.2 + 2.5 * 0.985, 9.12)), C3(60, 60, 66), M.Metal)
	-- luz que se escapa por debajo (rendija)
	pz(f, "Rendija", V(7.3, 0.07, 0.05), CF(W(8.5, 0.185, 9.21)), C3(255, 176, 90), M.Neon, {CastShadow = false})
	local rl = pz(f, "LuzRendija", V(0.2, 0.2, 0.2), CF(W(8.5, 0.3, 8.6)), C3(0, 0, 0), M.SmoothPlastic, {Transparency = 1, CastShadow = false, CanQuery = false})
	local p2 = Instance.new("PointLight") p2.Name = "Luz" p2.Range = 5 p2.Brightness = 1.2 p2.Color = C3(255, 170, 90) p2.Shadows = false p2.Parent = rl
	rl.Parent = LU
	-- interior: banco de trabajo, repisas, herramientas, bicicleta
	caja(f, "Banco", 9.0, 12.3, 0.15, 3.0, 19.0, 20.3, C3(120, 86, 56), M.Wood)
	caja(f, "Repisa", 4.7, 5.5, 3.6, 3.8, 10.2, 12.4, C3(120, 86, 56), M.Wood)
	caja(f, "Pintura", 4.75, 5.4, 3.8, 4.5, 10.4, 11.0, C3(60, 120, 200), M.Metal)
	caja(f, "Pintura2", 4.75, 5.4, 3.8, 4.5, 11.3, 11.9, C3(200, 80, 60), M.Metal)
	caja(f, "Tablero", 12.3, 12.38, 3.2, 6.0, 10.2, 12.4, C3(150, 130, 100), M.Wood)
	caja(f, "Inflador", 5.0, 5.6, 0.15, 1.6, 12.8, 13.4, C3(200, 40, 40), M.Metal)
	-- focos y guirnaldas del garaje (se encienden al abrir)
	local lz = carpeta("LucesGaraje", f)
	local function bombillo(par, pos, col)
		return pz(par, "Bombillo", V(0.22, 0.22, 0.22), CF(pos), col, M.Neon, {Shape = Enum.PartType.Ball, CastShadow = false, CanQuery = false})
	end
	local cols = {C3(255, 196, 120), C3(255, 150, 90), C3(255, 220, 150), C3(255, 120, 140), C3(150, 220, 255)}
	local k = 0
	for _, tramo in ipairs({{V(4.8, 7.5, 9.8), V(12.2, 7.5, 9.8)}, {V(4.8, 7.4, 10), V(4.8, 7.4, 20.2)}, {V(12.2, 7.4, 10), V(12.2, 7.4, 20.2)}, {V(4.8, 7.45, 20.2), V(12.2, 7.45, 20.2)}}) do
		local a, b = W(0, 0, 0) + tramo[1], W(0, 0, 0) + tramo[2]
		local n = math.floor((b - a).Magnitude / 0.7)
		for i = 0, n do k = k + 1 local p = a:Lerp(b, i / n) - V(0, 0.18 * math.sin(math.pi * ((i % 4) / 4)), 0) bombillo(lz, p, cols[k % #cols + 1]) end
	end
	local fo = pz(lz, "FocoGaraje", V(0.8, 0.3, 0.8), CF(W(8.5, 7.55, 15)), C3(255, 230, 180), M.Neon, {CastShadow = false})
	local pl = Instance.new("PointLight") pl.Name = "Luz" pl.Range = 16 pl.Brightness = 2.2 pl.Color = C3(255, 196, 130) pl.Shadows = true pl.Parent = fo
	local pl2 = Instance.new("PointLight") pl2.Name = "Luz2" pl2.Range = 10 pl2.Brightness = 1.2 pl2.Color = C3(255, 170, 110) pl2.Shadows = false
	local fo2 = pz(lz, "Relleno", V(0.2, 0.2, 0.2), CF(W(8.5, 5.5, 11.0)), C3(0, 0, 0), M.SmoothPlastic, {Transparency = 1, CastShadow = false, CanQuery = false})
	pl2.Parent = fo2
end

-- ================= globos =================
local COLS = {C3(232, 62, 70), C3(250, 196, 40), C3(60, 150, 235), C3(150, 90, 210), C3(70, 200, 120), C3(250, 120, 180), C3(255, 140, 50), C3(240, 240, 245)}
local function globo(par, pos, r, col, tira)
	local b = pz(par, "Globo", V(r * 2, r * 2.3, r * 2), CF(pos) * CFrame.Angles(0, rng:NextNumber(0, 6.28), rng:NextNumber(-0.25, 0.25)), col, M.SmoothPlastic, {Reflectance = 0.12})
	local m = Instance.new("SpecialMesh") m.MeshType = Enum.MeshType.Sphere m.Parent = b
	local n = pz(par, "Nudo", V(r * 0.28, r * 0.25, r * 0.28), b.CFrame * CF(0, -r * 1.18, 0), col, M.SmoothPlastic)
	if tira then pz(par, "Cuerda", V(0.03, tira, 0.03), b.CFrame * CF(0, -r * 1.2 - tira / 2, 0), C3(235, 235, 235), M.SmoothPlastic, {CastShadow = false}) end
	return b
end
do
	local GG = carpeta("Garaje", GL)
	local fl = 0.15
	-- montón contra el fondo (dos capas) y a los lados
	local function monton(x0, x1, z0, z1, capas)
		for capa = 1, capas do
			for x = x0, x1, 1.25 do for z = z0, z1, 1.25 do
				if rng:NextNumber() < 0.92 then
					local r = rng:NextNumber(0.55, 0.72)
					local y = fl + r * 1.15 + (capa - 1) * 1.55 + rng:NextNumber(0, 0.1)
					globo(GG, W(x + rng:NextNumber(-0.2, 0.2) + (capa - 1) * 0.6, y, z + rng:NextNumber(-0.2, 0.2) + (capa - 1) * 0.6), r, COLS[rng:NextInteger(1, #COLS)])
				end
			end end
		end
	end
	monton(5.3, 11.7, 17.4, 19.9, 2)
	monton(5.3, 5.9, 13.0, 16.6, 2)
	monton(11.1, 11.7, 12.6, 16.6, 2)
	-- en el techo (tocan el cielo raso) con cuerdas, solo cerca de los muros
	for _, p in ipairs({{11.6, 12.2}, {11.3, 14.8}, {6.4, 16.2}, {10.6, 16.6}, {7.6, 18.2}, {9.6, 17.6}}) do
		local r = rng:NextNumber(0.6, 0.72)
		globo(GG, W(p[1], 7.7 - r * 1.15, p[2]), r, COLS[rng:NextInteger(1, #COLS)], 2.4)
	end
	-- globos sueltos frente a la casa (aparecen en la fiesta)
	local GF = carpeta("Fiesta", GL)
	for i = 1, 16 do
		local x, z
		x = rng:NextNumber(13.8, 17.6) z = rng:NextNumber(5.85, 6.9)
		local r = rng:NextNumber(0.55, 0.7)
		local fy = (z >= 5) and 0.12 or 0.03
		globo(GF, W(x, fy + r * 1.15, z), r, COLS[rng:NextInteger(1, #COLS)])
	end
	-- atados a los postes de la pancarta
	for _, x in ipairs({13.6, 29.4}) do
		for k = 1, 3 do globo(GF, W(x + (k - 2) * 0.9, 9.4 + k * 0.25, 9.4 + (k % 2) * 0.4), 0.62, COLS[rng:NextInteger(1, #COLS)]) end
	end
end

-- ================= casa de Leo (la de la fiesta, x 13..30, fachada en z = 12.5) =================
do
	local f = CL
	local col, techo = C3(196, 168, 120), C3(120, 70, 56)
	caja(f, "Cuerpo", 13, 30, 0, 12, 12.5, 26, col, M.Plaster)
	caja(f, "Cornisa", 12.7, 30.3, 12, 12.6, 12.2, 26.3, techo, M.Concrete)
	caja(f, "Zocalo", 12.95, 30.05, 0, 0.9, 12.45, 26.05, C3(120, 100, 76), M.Brick)
	-- ventanas iluminadas (se controlan desde la escena)
	local vf = carpeta("VentanasFiesta", f)
	for i, x in ipairs({15.4, 18.0, 25.0, 27.6}) do ventanaZ(vf, x, 2.4, 5.6, 2.0, 12.5, C3(90, 54, 30), "VentanaFiesta") end
	for i, x in ipairs({15.4, 18.0, 21.5, 25.0, 27.6}) do ventanaZ(vf, x, 7.6, 10.4, 2.0, 12.5, C3(90, 54, 30), "VentanaFiesta") end
	for _, g in ipairs(vf:GetChildren()) do if g.Name == "VentanaFiesta" then g.Material = M.Neon g.Transparency = 0 end end
	-- puerta
	caja(f, "Puerta", 20.2, 22.8, 0.08, 6.6, 12.38, 12.5, C3(150, 40, 40), M.Wood)
	pz(f, "MarcoPuerta", V(3.2, 0.3, 0.3), CF(W(21.5, 6.75, 12.35)), C3(230, 224, 210))
	caja(f, "Escalon", 20.4, 22.6, 0.08, 0.3, 11.7, 12.5, C3(160, 156, 150), M.Concrete)
	local fa = pz(f, "FarolPuerta", V(0.5, 0.7, 0.5), CF(W(21.5, 7.45, 12.25)), C3(90, 60, 30), M.Neon)
	-- seto (vecinos escondidos detrás)
	caja(f, "SetoI", 14.2, 19.6, 0.08, 2.2, 9.1, 9.75, C3(36, 72, 40), M.LeafyGrass)
	caja(f, "SetoD", 23.4, 28.8, 0.08, 2.2, 9.1, 9.75, C3(36, 72, 40), M.LeafyGrass)
	-- postes de la pancarta
	for _, x in ipairs({13.6, 29.4}) do pz(FI, "PostePancarta", V(0.35, 9.2, 0.35), CF(W(x, 4.68, 9.4)), C3(230, 230, 236), M.Wood) end
	pz(FI, "BarraPancarta", V(15.8, 0.25, 0.25), CF(W(21.5, 8.85, 9.4)), C3(230, 230, 236), M.Wood)
	local pa = pz(FI, "Pancarta", V(15.4, 1.9, 0.1), CF(W(21.5, 8.75 - 0.95, 9.45)), C3(250, 214, 70), M.Fabric)
	local sg = Instance.new("SurfaceGui") sg.Name = "Texto" sg.Face = Enum.NormalId.Front sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud sg.PixelsPerStud = 60 sg.LightInfluence = 0.6 sg.Parent = pa
	local tl = Instance.new("TextLabel") tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = 1 tl.Text = "¡FELIZ SPAWN DAY, MAX!" tl.Font = Enum.Font.FredokaOne
	tl.TextScaled = true tl.TextColor3 = C3(200, 50, 80) tl.Parent = sg
	local pd = Instance.new("UIPadding") pd.PaddingTop = UDim.new(0.12, 0) pd.PaddingBottom = UDim.new(0.12, 0) pd.Parent = tl
	-- guirnaldas de la fiesta (poste -> fachada)
	local GZ = carpeta("Guirnaldas", FI)
	local cols = {C3(255, 90, 90), C3(255, 210, 80), C3(90, 200, 255), C3(140, 255, 140), C3(255, 140, 220)}
	local k = 0
	local function tramo(a, b, comba)
		local n = math.floor((b - a).Magnitude / 0.75)
		for i = 0, n do
			k = k + 1
			local s = i / n
			local p = a:Lerp(b, s) - V(0, comba * 4 * s * (1 - s), 0)
			pz(GZ, "Bombillo", V(0.26, 0.26, 0.26), CF(p), cols[k % #cols + 1], M.SmoothPlastic, {Shape = Enum.PartType.Ball, CastShadow = false, CanQuery = false})
		end
	end
	tramo(W(13.6, 9.2, 9.4), W(21.5, 11.6, 12.4), 0.6)
	tramo(W(29.4, 9.2, 9.4), W(21.5, 11.6, 12.4), 0.6)
	tramo(W(13.2, 11.9, 12.3), W(29.8, 11.9, 12.3), 0.35)
	tramo(W(13.6, 9.2, 9.4), W(12.8, 8.2, 9.0), 0.1)
	-- luces de la fiesta (frente a las ventanas, apagadas al inicio)
	local LF = carpeta("LucesFiesta", FI)
	for i, x in ipairs({15.4, 18.0, 21.5, 25.0, 27.6}) do
		local q = pz(LF, "Calor", V(0.2, 0.2, 0.2), CF(W(x, 4.5, 11.6)), C3(0, 0, 0), M.SmoothPlastic, {Transparency = 1, CastShadow = false, CanQuery = false})
		local l = Instance.new("PointLight") l.Name = "Luz" l.Range = 11 l.Brightness = 0 l.Color = C3(255, 180, 110) l.Shadows = false l.Parent = q
	end
	local q = pz(LF, "Calor", V(0.2, 0.2, 0.2), CF(W(21.5, 9.0, 8.0)), C3(0, 0, 0), M.SmoothPlastic, {Transparency = 1, CastShadow = false, CanQuery = false})
	local l = Instance.new("PointLight") l.Name = "Luz" l.Range = 16 l.Brightness = 0 l.Color = C3(255, 190, 120) l.Shadows = false l.Parent = q
	local q2 = pz(LF, "Calor", V(0.2, 0.2, 0.2), CF(W(12.5, 5.0, 1.0)), C3(0, 0, 0), M.SmoothPlastic, {Transparency = 1, CastShadow = false, CanQuery = false})
	local l2 = Instance.new("PointLight") l2.Name = "Luz" l2.Range = 14 l2.Brightness = 0 l2.Color = C3(255, 186, 120) l2.Shadows = false l2.Parent = q2
	fa.Parent = LF
end

-- ================= faroles =================
local function farol(x, z, dz)
	local f = Instance.new("Model") f.Name = "Farol" f.Parent = CALLE
	local mc = C3(46, 50, 58)
	pz(f, "Base", V(0.8, 0.6, 0.8), CF(W(x, 0.42, z)), mc, M.Metal)
	pz(f, "Poste", V(0.32, 12, 0.32), CF(W(x, 6.1, z)), mc, M.Metal)
	pz(f, "Brazo", V(0.22, 0.22, 2.4), CF(W(x, 12.0, z + dz * 1.1)), mc, M.Metal)
	pz(f, "Cabeza", V(1.0, 0.5, 1.4), CF(W(x, 11.85, z + dz * 2.2)), mc, M.Metal)
	local fo = pz(f, "Foco", V(0.8, 0.12, 1.1), CF(W(x, 11.55, z + dz * 2.2)), C3(225, 232, 255), M.Neon, {CastShadow = false})
	local sl = Instance.new("SpotLight") sl.Name = "Luz" sl.Face = Enum.NormalId.Bottom sl.Angle = 95 sl.Range = 24 sl.Brightness = 2.6 sl.Color = C3(196, 210, 255) sl.Shadows = true sl.Parent = fo
end
farol(-25, 8.3, -1) farol(-7, 8.3, -1) farol(32, 8.3, -1)
farol(-21, -8.3, 1) farol(9, -8.3, 1) farol(36, -8.3, 1)

-- ================= luna (luz fría que entra por la ventana de Max) =================
do
	local lm = pz(LU, "LunaVentana", V(0.3, 0.3, 0.3), CF(W(-30.5, 9.0, -3.2), W(-37.6, 5.4, -2.5)), C3(0, 0, 0), M.SmoothPlastic, {Transparency = 1, CastShadow = false, CanQuery = false})
	local sl = Instance.new("SpotLight") sl.Name = "Luz" sl.Face = Enum.NormalId.Front sl.Angle = 30 sl.Range = 16 sl.Brightness = 2.2 sl.Color = C3(160, 185, 255) sl.Shadows = true sl.Parent = lm
end

-- ================= regalo (lo lleva un vecino) =================
do
	local g = Instance.new("Model") g.Name = "Regalo" g.Parent = PR
	local b = pz(g, "Caja", V(1.1, 0.9, 1.1), CF(W(0, -200, 0)), C3(200, 40, 60), M.SmoothPlastic)
	pz(g, "Cinta1", V(1.12, 0.92, 0.2), b.CFrame, C3(250, 220, 90), M.SmoothPlastic)
	pz(g, "Cinta2", V(0.2, 0.92, 1.12), b.CFrame, C3(250, 220, 90), M.SmoothPlastic)
	pz(g, "Lazo", V(0.5, 0.3, 0.5), b.CFrame * CF(0, 0.55, 0), C3(250, 220, 90), M.SmoothPlastic, {Shape = Enum.PartType.Ball})
	g.PrimaryPart = b
end

-- posición original de cada pieza (la escena siempre parte de aquí)
for _, p in ipairs(SET:GetDescendants()) do if p:IsA("BasePart") then p:SetAttribute("CF0", p.CFrame) end end
print("CONSTRUIDO SetFiesta: " .. #SET:GetDescendants() .. " objetos")
