-- Carga el paquete de scripts del short "Everybody goes out partying" (generado por cargar.py)
local RS = game:GetService("ReplicatedStorage")
local P = RS:FindFirstChild("PaqueteFiesta") if P then P:Destroy() end
P = Instance.new("Folder") P.Name = "PaqueteFiesta" P.Parent = RS
local function mk(cls, n, src) local s = Instance.new(cls) s.Name = n s.Source = src if cls == "LocalScript" then s.Enabled = false end s.Parent = P return s end
mk("ModuleScript", "Constructor", [=====[-- Constructor del set "Pueblo de noche" para el short "Everybody goes out partying… except me" (Huss Huss Huss).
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

return true
]=====])
mk("ModuleScript", "Escena", [=====[-- Escena del short "Everybody goes out partying… except me" (ModuleScript ReplicatedStorage/ShortFiesta/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas, sin física). Los pies se plantan en el suelo real (raycast),
-- las manos llegan a su objetivo con un buscador de ángulos y E.revisar lista cualquier choque entre cuerpos o con el set.
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminación.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-900, 400, 900)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 57.4
local SET = workspace:WaitForChild("SetFiesta")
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

-- ================= utilidades de medida =================
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end

-- ================= rig cinemático (igual que Detective / Ctrl+Z) =================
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
	R.orden, R.juntas = {}, {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do
		local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do
			if not visto[x.to] then
				visto[x.to] = true
				local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
				if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name R.juntas[x.e.name] = true end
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
local function mezclar(a, b, k)
	local r = {}
	for n, x in pairs(a) do r[n] = x end
	for n, y in pairs(b) do r[n] = (r[n] or V()):Lerp(y, k) end
	for n, x in pairs(a) do if b[n] == nil then r[n] = x:Lerp(V(), k) end end
	return r
end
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
-- cuclillas / rebote (las rodillas se doblan; el plantado baja la cadera solo)
local function flexion(k) return {LeftHip = vv(55 * k), RightHip = vv(55 * k), LeftKnee = vv(-90 * k), RightKnee = vv(-90 * k), LeftAnkle = vv(35 * k), RightAnkle = vv(35 * k), Waist = vv(-14 * k)} end

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}
local NOMBRES = {"Max", "Leo", "V1", "V2", "V3", "V4", "V5"}
local VEC = {"V1", "V2", "V3", "V4", "V5"}

-- ================= marcas (local) =================
local MW = W(-38.6, 0, -2.5)          -- Max en la ventana (mira +X)
local MD0, MD1, MD2 = W(-38.4, 0, 3.0), W(-35.6, 0, 3.0), W(-33.6, 0, 2.4)
local GATE = W(-5.0, 0, -7.6)         -- Max frente al portón de la cancha (mira -Z)
local ALL = W(1.15, 0, 10.9)          -- Max en el callejón, espalda contra el muro oeste (mira +X)
local G = W(7.8, 0, 7.2)             -- Max frente al portón de la cochera (mira +Z)
local LGa = W(8.6, 0, 13.0)           -- Leo dentro de la cochera (mira -Z)
local LJ = W(11.6, 0, 4.2)
local G2 = W(6.0, 0, 5.6)            -- Max se hace a un lado (deja salir a Leo)            -- Leo junto a Max tras salir
local DM, DL = W(10.6, 0, 3.0), W(15.4, 0, 3.0)  -- baile
local SETO = {V1 = W(15.5, 0, 11.3), V2 = W(19.4, 0, 11.3), V3 = W(23.7, 0, 11.3), V4 = W(27.8, 0, 11.3)}
local CAMINO_V = {
	V1 = {W(-31.5, 0, -2.6), W(-26.0, 0, -2.4), W(-12.0, 0, -2.2)},
	V2 = {W(-32.0, 0, 1.6), W(-26.0, 0, 1.7), W(-14.0, 0, 1.8)},
	V3 = {W(-29.5, 0, -5.9), W(-24.0, 0, -5.8), W(-10.0, 0, -5.6)},
	V4 = {W(-32.6, 0, 5.4), W(-26.0, 0, 5.5), W(-16.0, 0, 5.6)},
}
local SALIDA_V = {V1 = 1.9, V2 = 1.6, V3 = 2.2, V4 = 2.6}
local VEL_V = {V1 = 3.0, V2 = 3.2, V3 = 3.4, V4 = 3.1}

-- ================= golpes de aire de Leo (inflando globos) =================
local HUSS = {}
for _, s in ipairs({{7.75, 9.6, 1.0}, {12.8, 17.2, 1.2}, {17.6, 22.0, 1.6}, {22.2, 26.8, 2.2}, {26.8, 28.6, 3.0}}) do
	local x = s[1] while x < s[2] - 0.02 do table.insert(HUSS, x) x = x + 1 / s[3] end
end
E.HUSS = HUSS
local function soplo(t)
	local b
	for _, h in ipairs(HUSS) do if h <= t then b = h else break end end
	if not b then return 0 end
	local p = (t - b) / 0.42
	if p < 1 then return math.sin(math.pi * p) end
	return 0
end
E.soplo = soplo

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Max", 0.25, "66854875085039983666431000000009948943465855878673117853204321000000003897768845414985321"},
	{"Max", 10.30, "169868894067978755775247451375332132"},
	{"Max", 15.60, "6952598616965147660653375321"},
	{"Max", 23.20, "894564963496302677652100000019756179734988418579946582376653321"},
	{"Leo", 31.00, "49975034311000000166876967168364398456641697216657511212"},
	{"VEC", 35.00, "28987699875787543321"},
	{"Max", 37.60, "596956589602978978777611486621321"},
	{"Leo", 39.60, "59986784585475854232"},
	{"Max", 51.30, "789540820299769810785863355765675411674321211000000016637279755986532"},
	{"Max", 55.10, "3876018775927718676596467543232"},
}
local function boca(nombre, t)
	for _, l in ipairs(LIP) do
		if (l[1] == nombre or (l[1] == "VEC" and nombre:sub(1, 1) == "V")) and t >= l[2] then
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
-- Leo jadeando al final (sin voz propia: la boca sigue el jadeo)
local JADEO = {48.8, 49.45, 50.1, 50.75}

-- ================= buscador de brazos =================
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
		if d < best then best = d bp = {x, z, e} end
	end
	for x = rango.x0 or -40, rango.x1 or 180, 15 do for z = -75, 75, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
	local b0 = bp
	for x = b0[1] - 12, b0[1] + 12, 3 do for z = b0[2] - 12, b0[2] + 12, 3 do for e = math.max(0, b0[3] - 12), math.min(160, b0[3] + 12), 3 do prueba(x, z, e) end end end
	local r = {} r[sh] = (base[sh] or V()) + vv(bp[1], 0, bp[2]) r[el] = vv(bp[3])
	return r, best
end
-- cabeza que mira a un punto (busca Neck)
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

-- ================= plantar en el suelo =================
local function raizDe(R, p, d) return mira(V(p.X, piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
local function plantar(R, p, d, ang, nombres)
	local f = piso(p.X, p.Z)
	local root = mira(V(p.X, f, p.Z), d) * CF(0, R.alt, 0)
	local c = R.fk(root, ang)
	local mn = minY(R, c, nombres or PIES)
	root = root + V(0, f + 0.01 - mn, 0)
	return root, R.fk(root, ang)
end
E.plantar = plantar

-- sube la raíz si alguna pieza visible quedó bajo el piso (para raíces calculadas a mano)
local function sinHundir(R, root, ang)
	local c = R.fk(root, ang)
	local sube = 0
	for _, p in ipairs(R.partes) do
		if p.Transparency < 1 and p ~= R.root and c[p] then
			local f = piso(c[p].Position.X, c[p].Position.Z) + 0.01
			for _, q in ipairs(esquinas(c[p], p.Size)) do if f - q.Y > sube then sube = f - q.Y end end
		end
	end
	if sube > 0 then root = root + V(0, sube, 0) c = R.fk(root, ang) end
	return root, c
end

-- recorrido por puntos con velocidad constante
local function recorrido(pts, k)
	local L, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d L = L + d end
	local x = k * L
	for i = 1, #pts - 1 do
		if x <= seg[i] or i == #pts - 1 then local f = math.clamp(x / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], f), (pts[i + 1] - pts[i]), x end
		x = x - seg[i]
	end
end
local function largo(pts) local L = 0 for i = 1, #pts - 1 do L = L + (pts[i + 1] - pts[i]).Magnitude end return L end
-- camina por pts entre t0 y t1 (arranca y frena suave); devuelve pos, dir, ang de caminar
local function andar(pts, t0, t1, t, amp)
	local k = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local kk = k < 0.12 and (k * k / 0.24) or (k > 0.88 and (1 - (1 - k) ^ 2 / 0.24) or (0.06 + (k - 0.12) * (0.88 / 0.76)))
	kk = math.clamp(kk, 0, 1)
	local p, d, dist = recorrido(pts, kk)
	local fuerza = (amp or 1) * math.min(1, k / 0.1, (1 - k) / 0.1)
	if k <= 0 or k >= 1 then fuerza = 0 end
	return p, d, caminar(dist * 1.55, fuerza), fuerza
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresFiesta") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresFiesta" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortFiesta"):WaitForChild("Reparto")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		-- rubor de Leo (cachetes rojos de tanto soplar)
		if n == "Leo" then
			local pl = m:FindFirstChild("CaraPlano")
			if pl then
				for _, d in ipairs({{0.24, 0.6}, {0.76, 0.6}}) do
					local f = Instance.new("Frame") f.Name = "Rubor" f.AnchorPoint = Vector2.new(0.5, 0.5) f.Size = UDim2.fromScale(0.17, 0.1)
					f.Position = UDim2.fromScale(d[1], d[2]) f.BackgroundColor3 = C3(240, 70, 70) f.BackgroundTransparency = 1 f.BorderSizePixel = 0 f.Parent = pl.Cara.R
					local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = f
				end
			end
		end
		m.Parent = F
		A[n] = rig(m)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
	end
	E.focos.ManoMax = function() return A.Max.m.RightHand.Position end
	-- props del set
	local function cf0(p) return p:GetAttribute("CF0") or p.CFrame end
	P.puerta = SET.CasaMax.Puerta
	P.puertaCF = cf0(P.puerta)
	P.bisagra = W(-36.3, 0, 5.4)
	P.slats = {} for i = 1, 7 do P.slats[i] = SET.Garaje.Porton["Tablilla" .. i] P.slats[i]:SetAttribute("Y0", cf0(P.slats[i]).Position.Y) end
	P.manija = SET.Garaje.Porton.Manija P.manijaY0 = cf0(P.manija).Position.Y
	E.focos.Manija = function() return P.manija.Position end
	P.rendija = SET.Garaje.Rendija
	E.focos.Rendija = function() return W(8.5, 0.6, 9.0) end
	P.balon = SET.Cancha.Balon
	P.balonRel = {} for _, q in ipairs(SET.Cancha:GetChildren()) do if q.Name == "Costura" then P.balonRel[q] = cf0(P.balon):ToObjectSpace(cf0(q)) end end
	E.focos.Balon = function() return P.balon.Position end
	P.sombra = SET.Callejon.Sombra
	P.pancarta = SET.Fiesta.Pancarta
	P.globosFiesta = {} for _, q in ipairs(SET.Globos.Fiesta:GetChildren()) do
		-- los de los postes (y > 9) siempre están; los del suelo aparecen en la fiesta
		local c0 = cf0(q)
		if c0.Position.Y < O.Y + 4 then table.insert(P.globosFiesta, {q, c0}) end
	end
	-- globo de Leo (el que infla y se le escapa)
	local g = Instance.new("Part") g.Name = "GloboLeo" g.Size = V(2, 2.3, 2) g.Color = C3(232, 62, 70) g.Material = Enum.Material.SmoothPlastic g.Reflectance = 0.12
	g.Anchored = true g.CanCollide = false g.CanQuery = false g.CastShadow = true g.Parent = F
	local me = Instance.new("SpecialMesh") me.MeshType = Enum.MeshType.Sphere me.Parent = g
	P.globo = g
	E.focos.Globo = function() return P.globo.Position end
	-- regalo del vecino
	P.regalo = SET.Props.Regalo
	-- pulgar de Max
	local pu = Instance.new("Part") pu.Name = "Pulgar" pu.Size = V(0.26, 0.5, 0.26) pu.Material = Enum.Material.SmoothPlastic
	pu.Anchored = true pu.CanCollide = false pu.CanQuery = false pu.Parent = F
	for _, q in ipairs(A.Max.por["V_Puno"] or {}) do pu.Color = q.Color break end
	P.pulgar = pu
	-- luces de cara (relleno) por actor
	P.caraLuz = {}
	for _, n in ipairs(NOMBRES) do
		local q = Instance.new("Part") q.Name = "LuzCara" .. n q.Size = V(0.2, 0.2, 0.2) q.Transparency = 1 q.Anchored = true q.CanCollide = false q.CanQuery = false q.CastShadow = false q.Parent = F
		local l = Instance.new("PointLight") l.Name = "Luz" l.Range = 7 l.Brightness = 0 l.Shadows = false l.Parent = q
		P.caraLuz[n] = q
	end
	E.calibrar()
end

-- ================= calibraciones (todas por medida) =================
function E.calibrar()
	local Mx, Lx = A.Max, A.Leo
	-- ventana: mano izquierda en el marco, cabeza un poco gacha
	do
		local r = raizDe(Mx, MW, V(1, 0, 0))
		local base = {Waist = vv(-6), Neck = vv(-12)}
		cal.VENTANA = base
		cal.MIRA_PUERTA = cabeza(Mx, r, {Waist = vv(-4)}, W(-37.5, 5.4, 6.0))
	end
	-- fedora al salir
	do
		local r = raizDe(Mx, MD2, V(1, 0, -0.15))
		local c = Mx.fk(r, {Neck = vv(-6)})
		cal.SOMBRERO = alcanzar(Mx, r, {Neck = vv(-6)}, "Right", (c[Mx.m.Head] * CF(0.35, 0.75, -1.2)).Position)
	end
	-- cancha: mira alrededor y luego a la derecha (hacia la cochera)
	do
		local r = raizDe(Mx, GATE, V(0, 0, -1))
		cal.CANCHA_I = cabeza(Mx, r, {}, W(-13, 4.5, -16))
		cal.CANCHA_D = cabeza(Mx, r, {}, W(6, 4.5, -11))
		cal.CANCHA_CALLE = cabeza(Mx, r, {}, W(10, 4.5, -2))
	end
	-- callejón: espalda al muro, mira la sombra
	do
		local r = raizDe(Mx, ALL, V(1, 0, 0))
		cal.SOMBRA = cabeza(Mx, r, {}, W(3.9, 5.6, 16.2))
		cal.PALMAS_MURO = suma(alcanzar(Mx, r, {}, "Left", W(0.15, 2.9, ALL.Z - O.Z - 1.0)), alcanzar(Mx, r, {}, "Right", W(0.15, 2.9, ALL.Z - O.Z + 1.0)))
	end
	-- manija del portón
	do
		local r = raizDe(Mx, G, V(0, 0, 1))
		local base = {Waist = vv(-6)}
		local m0 = P.manija.Position
		cal.MANIJA = suma(base, alcanzar(Mx, r, base, "Right", m0 + V(0.15, 0.05, -0.38)))
		cal.MANIJA_ALTA = suma(base, alcanzar(Mx, r, base, "Right", m0 + V(0.15, 2.4, -0.38)))
	end
	-- Max y Leo: palmas arriba, brazos abiertos, saludo, pulgar
	for _, n in ipairs({"Max", "Leo"}) do
		local R = A[n]
		local r = raizDe(R, DM, V(0, 0, -1))
		local c = R.fk(r, {})
		local cab = c[R.m.Head]
		cal[n .. "_CLAP"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.16, 2.0, -0.25)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.16, 2.0, -0.25)).Position))
		cal[n .. "_ABRE"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-1.6, 1.3, -0.4)).Position), alcanzar(R, r, {}, "Right", (cab * CF(1.6, 1.3, -0.4)).Position))
		cal[n .. "_SALUDO"] = alcanzar(R, r, {}, "Right", (cab * CF(1.25, 0.9, -0.5)).Position)
		cal[n .. "_ATRAS"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-1.1, -2.6, 0.9)).Position, {x0 = -90, x1 = 60}), alcanzar(R, r, {}, "Right", (cab * CF(1.1, -2.6, 0.9)).Position, {x0 = -90, x1 = 60}))
	end
	do
		local r = raizDe(Mx, DM, V(0, 0, -1))
		local c = Mx.fk(r, {})
		cal.PULGAR = alcanzar(Mx, r, {}, "Right", (c[Mx.m.Head] * CF(0.95, -1.9, -1.35)).Position)
		cal.MIRA_LEO = cabeza(Mx, r, {}, W(16.4, 1.6, 3.6))
	end
	-- Leo: globo en la boca (ambas manos), gritar, mirar la casa
	do
		local r = raizDe(Lx, LGa, V(0, 0, -1))
		local c = Lx.fk(r, {})
		local cab = c[Lx.m.Head]
		cal.GLOBO_CENTRO = cab * CF(0, -0.35, -1.75)
		local gc = cal.GLOBO_CENTRO.Position
		cal.GLOBO = suma(alcanzar(Lx, r, {}, "Left", (cal.GLOBO_CENTRO * CF(-0.72, -0.15, 0.15)).Position), alcanzar(Lx, r, {}, "Right", (cal.GLOBO_CENTRO * CF(0.72, -0.15, 0.15)).Position))
		cal.GRITA = suma(alcanzar(Lx, r, {}, "Left", (cab * CF(-1.15, 1.5, -0.35)).Position), alcanzar(Lx, r, {}, "Right", (cab * CF(1.15, 1.5, -0.35)).Position))
		cal.LEO_CASA = cabeza(Lx, r, {}, W(20, 5, 10))
		local r2 = raizDe(Lx, LJ, V(-1, 0, 0.25))
		cal.LEO_MAX = cabeza(Lx, r2, {}, W(6.0, 5.6, 5.6))
	end
	-- Leo sentado en el suelo (piernas al frente, se apoya atrás en los globos)
	do
		local ang = {LeftHip = vv(84, 0, -8), RightHip = vv(84, 0, 8), LeftKnee = vv(-18), RightKnee = vv(-12), Waist = vv(14), Neck = vv(10)}
		local p = DL + V(0, 0, 0.7)
		local root, c = plantar(Lx, p, V(0, 0, -1), ang, {"V_Muslo", "V_Cinturon", "Suela", "V_Pie", "V_Pierna"})
		local r = root
		cal.SENTADO = {root = root, ang = suma(suma(ang, alcanzar(Lx, r, ang, "Left", (r * CF(-1.3, -1.0, 0.9)).Position, {x0 = -90, x1 = 90})), alcanzar(Lx, r, ang, "Right", (r * CF(1.3, -1.0, 0.9)).Position, {x0 = -90, x1 = 90}))}
	end
	-- vecinos: brazos arriba; V1 lleva el regalo y luego lo esconde
	for _, n in ipairs(VEC) do
		local R = A[n]
		local r = raizDe(R, SETO[n] or SETO.V1, V(0, 0, -1))
		local c = R.fk(r, {})
		local cab = c[R.m.Head]
		cal[n .. "_ABRE"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.7, 1.8, -0.35)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.7, 1.8, -0.35)).Position))
		cal[n .. "_CLAP"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.15, -0.1, -0.9)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.15, -0.1, -0.9)).Position))
	end
	do
		local R = A.V1
		local r = raizDe(R, W(-24, 0, -3), V(1, 0, 0))
		local c = R.fk(r, {})
		local cab = c[R.m.Head]
		cal.REGALO_POS = r:ToObjectSpace(cab * CF(0, -2.05, -1.05))
		cal.REGALO = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.6, -2.05, -1.05)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.6, -2.05, -1.05)).Position))
		cal.ESCONDE_POS = r:ToObjectSpace(cab * CF(0, -2.6, 1.05))
		cal.ESCONDE = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.62, -2.6, 1.05)).Position, {x0 = -100, x1 = 60}), alcanzar(R, r, {}, "Right", (cab * CF(0.62, -2.6, 1.05)).Position, {x0 = -100, x1 = 60}))
	end
	print("CAL listo")
end

-- ================= MAX =================
local CAMINO_SALIDA = {MD0, MD1, MD2, W(-28, 0, 2.2), W(-20, 0, 1.6)}
local CAMINO_CANCHA = {W(-13.5, 0, -6.6), W(-8.0, 0, -7.4), GATE}
local CAMINO_CALLE = {W(-1.2, 0, 6.0), W(1.7, 0, 8.0), W(1.7, 0, 10.4), ALL}
local CAMINO_COCHERA = {ALL, W(1.7, 0, 10.2), W(1.7, 0, 8.4), W(2.4, 0, 6.8), W(5.0, 0, 6.4), G}
local GIRO_CASA = V(1, 0, 0.28)
local function fMax(t)
	local ang = respirar(t, 0)
	local p, d = MW, V(1, 0, 0)
	local nombres
	local libre -- root calculado aparte (salto)
	local ex = {}
	if t < 9.7 then
		-- en la ventana: frente cerca del cristal; al decir "menos yo" levanta la mirada (3.55)
		local pose = hacia(ang, cal.VENTANA, 1)
		pose = suma(pose, {Neck = vv(12 * u(t, 3.5, 3.95))})
		if t >= 7.75 then
			-- oye el jadeo: ceja y giro de cabeza hacia la puerta
			pose = hacia(pose, suma(cal.MIRA_PUERTA, {Waist = vv(-4)}), u(t, 8.05, 8.5))
			pose = hacia(pose, {LeftElbow = vv(80)}, u(t, 8.25, 8.55))
			pose = hacia(pose, {LeftShoulder = vv(-10), LeftElbow = vv(20)}, u(t, 8.55, 9.0))
		end
		ang = pose
	elseif t < 12.6 then
		-- sale por la puerta (9.9-10.4 se abre), se baja el ala de la fedora (11.0-11.6) y se va
		if t < 10.25 then p, d = MD0, V(1, 0, 0)
		else
			local q, dd, cam = andar(CAMINO_SALIDA, 10.25, 13.9, t, 1)
			p, d = q, dd
			ang = suma(ang, cam)
		end
		local k = ven(t, 10.95, 11.2, 11.55, 11.85)
		ang = hacia(ang, cal.SOMBRERO, k)
		ang = suma(ang, {Neck = vv(-8 * k)})
	elseif t < 17.4 then
		-- cancha: llega al portón (13.4-14.7), mira alrededor y a la derecha
		if t < 12.9 then p, d = W(-30, 0, 0), V(1, 0, 0) ex.oculto = true
		else
			local q, dd, cam = andar(CAMINO_CANCHA, 12.9, 14.75, t, 0.9)
			p, d = q, dd
			ang = suma(ang, cam)
			if t > 14.6 then d = dlerp(dd, V(0, 0, -1), u(t, 14.6, 15.0)) end
		end
		ang = hacia(ang, cal.CANCHA_I, ven(t, 15.0, 15.35, 15.9, 16.2))
		ang = hacia(ang, cal.CANCHA_D, u(t, 16.35, 16.7))
	elseif t < 22.2 then
		-- callejón: entra, espalda al muro, mira la sombra
		local q, dd, cam = andar(CAMINO_CALLE, 17.35, 18.55, t, 0.85)
		p, d = q, dd
		ang = suma(ang, cam)
		if t > 17.95 then d = dlerp(dd, V(1, 0, 0), u(t, 17.95, 18.45)) end
		ang = hacia(ang, cal.PALMAS_MURO, u(t, 18.6, 19.0))
		ang = hacia(ang, cal.SOMBRA, u(t, 18.9, 19.3) * (1 - 0.6 * u(t, 21.65, 22.0)))
		ang = suma(ang, {Waist = vv(2 * math.sin(t * 3))})
	elseif t < 26.8 then
		-- hacia la cochera, sigiloso
		local q, dd, cam = andar(CAMINO_COCHERA, 22.2, 25.9, t, 0.7)
		p, d = q, dd
		ang = suma(ang, cam)
		ang = suma(ang, {Waist = vv(-6), Neck = vv(4)})
		if t < 22.85 then d = dlerp(V(1, 0, 0), dd, u(t, 22.45, 22.85)) end
		if t > 25.3 then d = dlerp(dd, V(0, 0, 1), u(t, 25.3, 25.8)) end
	elseif t < 34.15 then
		-- mano a la manija, tiembla, inhala; el portón sube (29.8-30.4) y la mano sube con él
		p, d = G, V(0, 0, 1)
		local k = u(t, 26.8, 27.25)
		ang = hacia(ang, cal.MANIJA, k)
		if t > 27.4 and t < 28.1 then ang = suma(ang, {RightElbow = vv(2.5 * math.sin(t * 60)), RightShoulder = vv(1.5 * math.sin(t * 47))}) end
		-- inhala (28.4-29.3): pecho arriba
		local inh = ven(t, 28.35, 28.9, 29.4, 29.7)
		ang = suma(ang, {Waist = vv(5 * inh), Neck = vv(3 * inh)})
		if t >= 29.8 then
			ang = hacia(ang, cal.MANIJA_ALTA, u(t, 29.8, 30.15) * (1 - u(t, 30.2, 30.6)))
			if t >= 30.2 then ang = hacia(ang, {RightShoulder = V(), RightElbow = V()}, u(t, 30.2, 30.6)) end
			-- se echa un poco atrás de la sorpresa
			ang = suma(ang, {Waist = vv(8 * ven(t, 29.9, 30.2, 31.2, 31.8)), Neck = vv(6 * ven(t, 29.9, 30.2, 31.2, 31.8))})
		end
	elseif t < 41.2 then
		-- gira hacia la casa (34.2-34.7); primer plano: levanta la cabeza (la sombra del ala se retira)
		local q, dd, cam = andar({G, G2}, 34.2, 35.1, t, 0.6)
		p = q d = dlerp(V(0, 0, 1), GIRO_CASA, u(t, 34.2, 34.8))
		ang = suma(ang, cam)
		ang = suma(ang, {Neck = vv(-10 + 14 * u(t, 37.05, 37.55))})
		if t >= 39.6 then ang = suma(ang, {Neck = vv(0, 8 * u(t, 39.6, 39.9))}) end -- mira a Leo
	elseif t < 47.2 then
		-- BAILE
		p, d = DM, V(0, 0, -1)
		ang = suma(ang, flexion(0.18 + 0.12 * math.abs(math.sin((t - 41.2) * math.pi * 2))))
		if t < 42.6 then
			local clap = ven(t, 41.5, 41.75, 42.4, 42.6)
			ang = hacia(ang, cal.Max_ABRE, u(t, 41.3, 41.55) * (1 - clap))
			ang = hacia(ang, cal.Max_CLAP, clap * (0.5 + 0.5 * math.abs(math.cos((t - 41.75) * math.pi * 2))))
		elseif t < 43.8 then
			-- giro de espaldas (42.6-43.05), sostiene, giro de vuelta (43.35-43.8)
			local yaw = 180 * u(t, 42.6, 43.05) + 180 * u(t, 43.35, 43.8)
			d = (CFrame.Angles(0, rad(yaw), 0) * V(0, 0, -1))
			ang = hacia(ang, cal.Max_ABRE, 0.35)
		elseif t < 45.6 then
			-- mortal hacia atrás: anticipación 43.8-44.05, vuelo 44.05-44.9, aterrizaje 44.9-45.2
			local ant = u(t, 43.8, 44.05) * (1 - lin(t, 44.05, 44.15))
			ang = suma(ang, flexion(0.75 * ant))
			ang = hacia(ang, cal.Max_ATRAS, ant)
			if t >= 44.05 and t < 44.9 then
				local s = (t - 44.05) / 0.85
				local tuck = math.sin(math.pi * math.clamp((s - 0.1) / 0.75, 0, 1))
				local pose = {LeftHip = vv(105 * tuck), RightHip = vv(105 * tuck), LeftKnee = vv(-115 * tuck), RightKnee = vv(-115 * tuck), Waist = vv(-12 * tuck)}
				ang = hacia(respirar(t, 0), pose, 1)
				ang = hacia(ang, cal.Max_ABRE, 1 - tuck)
				ex.salto = s
			end
			if t >= 44.9 then
				local la = ven(t, 44.9, 45.0, 45.15, 45.5)
				ang = suma(ang, flexion(0.7 * la))
				ang = hacia(ang, cal.Max_ABRE, u(t, 45.05, 45.4))
			end
		else
			-- pose "¡ta-dá!" y luego saluda corriendo en el lugar
			ang = hacia(ang, cal.Max_ABRE, 1 - u(t, 46.3, 46.5))
			if t >= 46.4 then
				ang = suma(ang, caminar((t - 46.4) * 16, 0.5))
				ang = hacia(ang, suma(cal.Max_SALUDO, {RightElbow = vv(0, 0, 18 * math.sin((t - 46.4) * 14))}), u(t, 46.4, 46.6))
			end
		end
	elseif t < 51.2 then
		-- mira a Leo intentarlo; se ríe
		p, d = DM, V(0, 0, -1)
		ang = hacia(ang, cal.MIRA_LEO, u(t, 47.25, 47.6))
		ang = suma(ang, {Waist = vv(3 * math.sin(t * 18) * ven(t, 48.5, 48.7, 50.4, 50.8))})
	else
		-- a cámara: "Hasta yo." + pulgar arriba (53.0)
		p, d = DM, V(0, 0, -1)
		ang = suma(ang, {Neck = vv(-2, 6 * (1 - u(t, 51.2, 51.7)))})
		local kp = u(t, 52.95, 53.35)
		ang = hacia(ang, cal.PULGAR, kp)
		ex.pulgar = kp > 0.6
	end
	local root, c
	if ex.salto then
		-- arco del mortal: el giro va alrededor del centro del cuerpo
		local s = ex.salto
		local base0 = plantar(A.Max, DM, V(0, 0, -1), {})
		local h = 4 * 3.3 * s * (1 - s)
		local giro = 360 * suave((s - 0.04) / 0.92)
		local centro = base0 * CF(0, -0.6, 0)
		root = (centro + V(0, h, 0)) * CFrame.Angles(rad(giro), 0, 0) * CF(0, 0.6, 0)
		root, c = sinHundir(A.Max, root, ang)
	else
		root, c = plantar(A.Max, p, d, ang, nombres)
	end
	return root, c, ex
end

-- ================= LEO =================
local CAMINO_LEO = {LGa, W(8.6, 0, 11.8), W(9.6, 0, 10.2), W(9.8, 0, 7.6), LJ}
local function fLeo(t)
	local ang = respirar(t, 1.3)
	local p, d = LGa, V(0, 0, -1)
	local root, c
	local ex = {}
	if t < 30.6 then
		-- infla el globo (cada "huss" se inclina un poco); al abrirse el portón se congela
		ang = hacia(ang, cal.GLOBO, 1)
		local s = (t < 29.8) and soplo(t) or 0
		ang = suma(ang, {Waist = vv(-5 * s), Neck = vv(-4 * s)})
		ex.globo = "mano"
	elseif t < 34.1 then
		-- suelta el globo y grita con los brazos arriba
		local k = u(t, 30.6, 30.85)
		ang = hacia(ang, cal.GLOBO, 1 - k)
		ang = hacia(ang, suma(cal.GRITA, {LeftShoulder = vv(0, 0, 6 * math.sin(t * 9)), RightShoulder = vv(0, 0, -6 * math.sin(t * 9))}), u(t, 31.0, 31.3) * (1 - u(t, 33.6, 34.0)))
		ex.globo = (t < 30.9) and "mano" or "vuela"
	elseif t < 41.2 then
		ang = hacia(ang, cal.LEO_CASA, ven(t, 34.15, 34.5, 35.0, 35.3))
		if t >= 35.2 then
			local q, dd, cam = andar(CAMINO_LEO, 35.2, 37.1, t, 1)
			p, d = q, dd
			ang = suma(ang, cam)
			if t > 36.8 then d = dlerp(dd, V(-1, 0, 0.25), u(t, 36.8, 37.2)) end
			ang = hacia(ang, cal.LEO_MAX, u(t, 37.1, 37.4))
			-- "No lo sabías": niega con la cabeza
			if t >= 39.6 then ang = suma(ang, {Neck = vv(0, 12 * math.sin((t - 39.6) * 13) * (1 - u(t, 40.3, 40.6)))}) end
		end
		ex.globo = "fuera"
	elseif t < 47.2 then
		p, d = DL, V(0, 0, -1)
		ang = suma(ang, flexion(0.18 + 0.12 * math.abs(math.sin((t - 41.2) * math.pi * 2 + 0.4))))
		if t < 42.6 then
			local clap = ven(t, 41.5, 41.75, 42.4, 42.6)
			ang = hacia(ang, cal.Leo_ABRE, u(t, 41.3, 41.55) * (1 - clap))
			ang = hacia(ang, cal.Leo_CLAP, clap * (0.5 + 0.5 * math.abs(math.cos((t - 41.75) * math.pi * 2))))
		elseif t < 43.8 then
			local yaw = 180 * u(t, 42.62, 43.07) + 180 * u(t, 43.37, 43.82)
			d = (CFrame.Angles(0, rad(yaw), 0) * V(0, 0, -1))
			ang = hacia(ang, cal.Leo_ABRE, 0.35)
		elseif t < 46.4 then
			-- mira el mortal de Max y aplaude
			ang = suma(ang, {Neck = vv(8 * ven(t, 44.0, 44.3, 45.0, 45.3), 40 * u(t, 43.85, 44.1) * (1 - u(t, 45.4, 45.7)))})
			local clap = ven(t, 45.2, 45.35, 46.1, 46.3)
			ang = hacia(ang, cal.Leo_CLAP, clap * (0.5 + 0.5 * math.abs(math.cos((t - 45.35) * math.pi * 2.5))))
		else
			ang = suma(ang, caminar((t - 46.4) * 16, 0.5))
			ang = hacia(ang, suma(cal.Leo_SALUDO, {RightElbow = vv(0, 0, 18 * math.sin((t - 46.4) * 14))}), u(t, 46.4, 46.6))
		end
		ex.globo = "fuera"
	else
		ex.globo = "fuera"
		-- intento de mortal: se agacha (47.2-47.5), saltito (47.5-47.9), tambalea y cae sentado (48.15-48.6)
		if t < 47.9 then
			p, d = DL, V(0, 0, -1)
			local ant = u(t, 47.2, 47.5) * (1 - lin(t, 47.5, 47.6))
			ang = suma(ang, flexion(0.7 * ant))
			ang = hacia(ang, cal.Leo_ATRAS, ant)
			if t >= 47.5 then
				local s = (t - 47.5) / 0.4
				local h = 4 * 0.9 * s * (1 - s)
				local base0 = plantar(A.Leo, DL, V(0, 0, -1), {})
				ang = hacia(ang, cal.Leo_ABRE, 1)
				root = (base0 * CF(0, -0.6, 0) + V(0, h, 0)) * CFrame.Angles(rad(38 * math.sin(math.pi * s)), 0, 0) * CF(0, 0.6, 0)
				root, c = sinHundir(A.Leo, root, ang)
			end
		elseif t < 48.6 then
			-- tambalea con los brazos como molino y cae hacia atrás
			local k = u(t, 48.15, 48.6)
			local brazos = {LeftShoulder = vv(110 + 50 * math.sin(t * 22), 0, -30), RightShoulder = vv(110 + 50 * math.sin(t * 22 + 2), 0, 30)}
			local de = plantar(A.Leo, DL, V(0, 0, -1), hacia(respirar(t, 1), brazos, 1))
			root = de:Lerp(cal.SENTADO.root, k) * CFrame.Angles(rad(-12 * math.sin(math.pi * k)), 0, 0)
			ang = hacia(hacia(respirar(t, 1), brazos, 1), cal.SENTADO.ang, k)
			root, c = sinHundir(A.Leo, root, ang)
		else
			-- sentado entre los globos, jadeando
			local j = 0
			for _, h in ipairs(JADEO) do if t >= h and t < h + 0.5 then j = math.sin(math.pi * (t - h) / 0.5) end end
			ang = suma(cal.SENTADO.ang, {Waist = vv(-5 * j), Neck = vv(-7 * j)})
			root = cal.SENTADO.root
			c = A.Leo.fk(root, ang)
		end
	end
	if not root then root, c = plantar(A.Leo, p, d, ang) end
	return root, c, ex
end

-- ================= VECINOS =================
local function fVec(n, t)
	local ang = respirar(t, #n * 0.7)
	local ex = {}
	if t < 34.8 then
		local pts = CAMINO_V[n]
		if not pts or t < SALIDA_V[n] or t > 7.7 then return nil end
		local L = largo(pts)
		local t1 = SALIDA_V[n] + L / VEL_V[n]
		local q, dd, cam = andar(pts, SALIDA_V[n], t1, t, 1)
		ang = suma(ang, cam)
		if n == "V1" then
			-- regalo al frente; al pasar frente a la ventana de Max lo esconde detrás y mira
			local k = ven(t, 4.6, 5.0, 6.6, 7.0)
			ang = hacia(ang, hacia(cal.REGALO, cal.ESCONDE, k), 1)
			ang = suma(ang, {Neck = vv(4 * k, 50 * ven(t, 4.7, 5.0, 6.0, 6.4))})
			ex.regalo = k
		end
		local root, c = plantar(A[n], q, dd, ang)
		return root, c, ex
	end
	-- fiesta: escondidos detrás del seto (agachados) y saltan con "¡SORPRESA!"
	if not SETO[n] then return nil end
	local p, d = SETO[n], V(0, 0, -1)
	local sal = u(t, 34.85 + (#n % 3) * 0.04, 35.15 + (#n % 3) * 0.04)
	ang = suma(ang, flexion(0.95 * (1 - sal)))
	ang = suma(ang, {Waist = vv(13 * (1 - sal))})
	local idx = tonumber(n:sub(2)) or 1
	if t < 41.2 then
		ang = hacia(ang, {LeftElbow = vv(120), RightElbow = vv(120)}, math.min(1, sal * 2) * (1 - sal))
		ang = hacia(ang, cal[n .. "_ABRE"], sal)
		ang = suma(ang, {LeftShoulder = vv(0, 0, 8 * math.sin(t * 11 + idx)), RightShoulder = vv(0, 0, -8 * math.sin(t * 11 + idx))})
	else
		-- aplauden el baile; se ríen del intento de Leo
		local cl = 0.8 + 0.2 * math.abs(math.cos((t - 41.2) * math.pi * 2 + idx))
		ang = hacia(ang, cal[n .. "_CLAP"], cl)
		if t >= 47.9 then ang = suma(ang, {Waist = vv(4 * math.sin(t * 17 + idx))}) end
	end
	local root, c = plantar(A[n], p, d, ang)
	-- saltito de alegría
	local brinco = 0.55 * math.max(0, math.sin(math.pi * math.clamp((t - 35.0 - idx * 0.05) / 0.45, 0, 1)))
	if t > 35.0 and brinco > 0 then root = root + V(0, brinco, 0) c = A[n].fk(root, ang) end
	return root, c, ex
end

-- ================= ropa de Max (gabardina y bufanda con inercia) =================
local IMPULSOS = {{11.2, 0.4}, {34.25, 0.35}, {42.6, 0.8}, {43.35, 0.8}, {44.05, 1.2}, {44.92, 1.0}}
local function aleteo(t)
	local a = 0
	for _, im in ipairs(IMPULSOS) do
		local x = t - im[1]
		if x > 0 and x < 2.5 then a = a + im[2] * math.exp(-x * 3.2) * math.sin(x * 13 + 0.3) end
	end
	if t >= 44.05 and t < 44.9 then a = a + 0.9 end
	return math.clamp(a, -1.2, 1.2)
end
local function ropa(cfs, t, extra)
	local Mx = A.Max
	local a = aleteo(t) + (extra or 0)
	for _, nm in ipairs({"Faldon", "FaldonBorde"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] if c then
				local lado = (c:ToObjectSpace(cfs[Mx.root]).Position.X > 0) and -1 or 1
				local th = rad(10 + 30 * math.abs(a)) * lado * math.min(1, math.abs(a) * 3)
				local h = (nm == "Faldon") and p.Size.Y / 2 or (0.9 / 2 + 0.47)
				cfs[p] = c * CF(0, h, 0) * CFrame.Angles(rad(-14 * a), 0, th) * CF(0, -h, 0)
			end
		end
	end
	for _, nm in ipairs({"BufandaPunta", "Fleco0", "Fleco1", "Fleco2", "Fleco3"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] local b = Mx.por["BufandaPunta"] and Mx.por["BufandaPunta"][1]
			if c and b and cfs[b] and (c.Position - cfs[b].Position).Magnitude < 1.2 then
				local piv = cfs[b] * CF(0, b.Size.Y / 2, 0)
				local rot = CFrame.Angles(rad(-35 * math.abs(a)), 0, rad(25 * a))
				cfs[p] = piv * rot * piv:ToObjectSpace(c)
			end
		end
	end
end

-- ================= props =================
local ESCAPE = {V(10.8, 7.0, 14.2), V(6.2, 7.15, 16.4), V(10.0, 6.8, 18.6), V(7.2, 6.4, 15.6), V(8.2, 4.1, 18.4)}
local function catmull(pts, k)
	local n = #pts - 1
	local x = math.clamp(k, 0, 0.9999) * n
	local i = math.floor(x) + 1 local f = x - (i - 1)
	local p0, p1, p2, p3 = pts[math.max(1, i - 1)], pts[i], pts[i + 1], pts[math.min(#pts, i + 2)]
	return 0.5 * ((2 * p1) + (-p0 + p2) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (-p0 + 3 * p1 - 3 * p2 + p3) * f * f * f)
end
local function radioGlobo(t)
	local r = 0.3 + 0.6 * math.clamp((t - 7.75) / 22.0, 0, 1)
	if t < 29.8 then r = r + 0.05 * soplo(t) end
	return r
end
-- balón: botes que decaen desde 12.0
local BOTES = {}
do
	local tt, h = 12.0, 3.4
	while h > 0.05 and tt < 20 do local d = 2 * math.sqrt(2 * h / 30) table.insert(BOTES, {tt, d, h}) tt = tt + d h = h * 0.62 end
end
local function balon(t)
	local y, x = 0, -6 + 0.25 * math.max(0, t - 12)
	for _, b in ipairs(BOTES) do if t >= b[1] and t < b[1] + b[2] then local s = (t - b[1]) / b[2] y = 4 * b[3] * s * (1 - s) end end
	return W(x, 0.56 + y, -13.5)
end

-- ================= aplicar =================
function E.aplicar(t)
	-- MAX
	local rM, cM, exM = fMax(t)
	local Mx = A.Max
	ropa(cM, t, 0)
	if exM.oculto then Mx.poner(nil) else Mx.poner(cM) end
	-- LEO
	local rL, cL, exL = fLeo(t)
	A.Leo.poner(cL)
	-- VECINOS
	local cV = {}
	for _, n in ipairs(VEC) do
		local r, c, ex = fVec(n, t)
		cV[n] = c
		A[n].poner(c)
		if n == "V1" then
			if c and ex and ex.regalo then
				local rcf = cal.REGALO_POS:Lerp(cal.ESCONDE_POS, ex.regalo)
				P.regalo:PivotTo(r * rcf)
			else P.regalo:PivotTo(FUERA) end
		end
	end
	-- PUERTA de Max (bisagra en z = 5.4, abre hacia afuera)
	local ap = rad(-100 * u(t, 9.9, 10.4))
	local piv = CF(P.bisagra.X, P.puertaCF.Position.Y, P.bisagra.Z)
	P.puerta.CFrame = piv * CFrame.Angles(0, ap, 0) * piv:ToObjectSpace(P.puertaCF)
	local pomo = SET.CasaMax:FindFirstChild("Pomo")
	if pomo then pomo.CFrame = P.puerta.CFrame * CF(0.18, -0.2, -1.8) end
	-- PORTÓN de la cochera (enrollable)
	local g = 6.9 * (1 - (1 - u(t, 29.8, 30.4)) ^ 2) * ((t >= 29.8) and 1 or 0)
	for i, s in ipairs(P.slats) do
		local y = s:GetAttribute("Y0") + g
		if y + 0.49 > O.Y + 7.25 then s.CFrame = FUERA else s.CFrame = CF(W(8.5, 0, 9.3).X, y, W(8.5, 0, 9.3).Z) end
	end
	local ym = P.manijaY0 + g
	P.manija.CFrame = (ym + 0.11 > O.Y + 7.25) and FUERA or CF(W(8.5, 0, 9.12).X, ym, W(8.5, 0, 9.12).Z)
	P.rendija.Transparency = (g > 0.25) and 1 or 0
	-- BALÓN
	if t >= 11.0 and t < 17.6 then
		local bp = balon(t)
		local rot = CFrame.Angles(0, 0, -(bp.X - W(-6, 0, 0).X) / 0.5)
		P.balon.CFrame = CF(bp) * rot
	else P.balon.CFrame = CF(W(-6, 0.56, -13.5)) end
	for q, r in pairs(P.balonRel) do q.CFrame = P.balon.CFrame * r end
	-- SOMBRA del callejón (17.4-21.65): sube y baja con cada soplido; se va
	local vis = t >= 17.3 and t < 21.65
	local s = soplo(t)
	local base = CF(W(3.975, 0, 15.6))
	local rg = radioGlobo(t)
	for _, q in ipairs(P.sombra:GetChildren()) do
		if vis then
			local y, z = q:GetAttribute("Y"), q:GetAttribute("Z")
			local dy = -0.45 * s
			if q.Name == "Globo" then q.Size = V(0.02, rg * 3.0, rg * 3.0) z = -1.0 - rg * 1.4 y = 7.3 end
			if q.Name:find("Brazo") then dy = dy + 0 end
			q.CFrame = base * CF(0, (y + dy) * 1.0, z)
		else q.CFrame = FUERA end
	end
	-- GLOBO de Leo
	if exL.globo == "mano" then
		local cab = cL[A.Leo.m.Head]
		local r = rg
		P.globo.Size = V(r * 2, r * 2.3, r * 2)
		P.globo.CFrame = cab * CF(0, -0.35, -0.75 - r * 1.05) * CFrame.Angles(rad(90), 0, 0)
		P._globoSale = P.globo.Position
	elseif exL.globo == "vuela" then
		local k = lin(t, 30.9, 32.6)
		local pts = {P._globoSale or W(8.5, 5.4, 11.5)}
		for _, q in ipairs(ESCAPE) do table.insert(pts, W(q.X, q.Y, q.Z)) end
		local pos = catmull(pts, k)
		local r = 0.9 * (1 - 0.55 * k)
		P.globo.Size = V(r * 2, r * 2.3, r * 2)
		P.globo.CFrame = CF(pos) * CFrame.Angles(math.sin(t * 23) * 0.8, t * 9, math.cos(t * 19) * 0.8)
	else
		P.globo.CFrame = CF(W(8.2, 3.9, 18.4)) P.globo.Size = V(0.8, 0.92, 0.8)
	end
	-- PANCARTA: cae desenrollándose (35.25-35.6) con rebote
	local k = u(t, 35.25, 35.6)
	if t > 35.6 then k = 1 + 0.07 * math.exp(-(t - 35.6) * 5) * math.sin((t - 35.6) * 22) end
	local hpan = 1.9 * math.max(k, 0.02)
	P.pancarta.Size = V(15.4, hpan, 0.1)
	P.pancarta.CFrame = CF(W(21.5, 8.72 - hpan / 2, 9.45))
	P.pancarta.Transparency = (t < 35.25) and 1 or 0
	local tx = P.pancarta:FindFirstChild("Texto") if tx then tx.Enabled = t >= 35.25 end
	-- GLOBOS del suelo (fiesta): aparecen desde el baile
	for _, x in ipairs(P.globosFiesta) do x[1].CFrame = (t >= 41.2) and x[2] or FUERA end
	-- PULGAR
	if exM.pulgar then
		local h = cM[Mx.m.RightHand]
		P.pulgar.CFrame = CF(h.Position + V(0, 0.38, 0)) * (h - h.Position):Lerp(CF(), 0.6)
	else P.pulgar.CFrame = FUERA end
	-- LUCES de cara
	local calido = t >= 34.8
	for n, q in pairs(P.caraLuz) do
		local c = (n == "Max") and cM or ((n == "Leo") and cL or cV[n])
		if c and c[A[n].m.Head] and not (n == "Max" and exM.oculto) then
			local cab = c[A[n].m.Head]
			q.CFrame = cab * CF(0.4, -0.3, -2.4)
			local l = q.Luz
			if calido or (n == "Leo" and t >= 29.8) then l.Color = C3(255, 200, 150) l.Brightness = (n == "Max" or n == "Leo") and 0.45 or 0.25
			else l.Color = C3(160, 182, 255) l.Brightness = (n == "Max") and ((t < 9.7) and 1.8 or 0.75) or 0.4 end
			l.Range = 7.5
		else q.CFrame = FUERA end
	end
	E._cM, E._cL = cM, cL
	return cM, cL, cV
end

-- ================= caras =================
E.caras = {
	{0, "Max", "preocupado"}, {3.5, "Max", "normal"}, {7.95, "Max", "sospecha"}, {10.4, "Max", "decidido"}, {15.2, "Max", "sospecha"},
	{24.7, "Max", "feliz"}, {26.6, "Max", "decidido"}, {28.3, "Max", "preocupado"}, {29.9, "Max", "sorpresa"}, {37.6, "Max", "decidido"},
	{39.7, "Max", "feliz"}, {47.3, "Max", "sorpresa"}, {48.5, "Max", "feliz"},
	{0, "Leo", "decidido"}, {29.95, "Leo", "sorpresa"}, {31.0, "Leo", "preocupado"}, {34.2, "Leo", "feliz"}, {39.55, "Leo", "sospecha"},
	{41.2, "Leo", "feliz"}, {47.6, "Leo", "sorpresa"}, {48.6, "Leo", "preocupado"},
	{0, "V1", "feliz"}, {4.8, "V1", "sospecha"}, {6.6, "V1", "feliz"}, {0, "V2", "feliz"}, {0, "V3", "normal"}, {0, "V4", "feliz"}, {0, "V5", "feliz"},
	{34.8, "V1", "sorpresa"}, {34.8, "V2", "sorpresa"}, {34.8, "V3", "sorpresa"}, {34.8, "V4", "sorpresa"}, {34.8, "V5", "sorpresa"},
	{36.0, "V1", "feliz"}, {36.0, "V2", "feliz"}, {36.0, "V3", "feliz"}, {36.0, "V4", "feliz"}, {36.0, "V5", "feliz"},
	{47.9, "V2", "sorpresa"}, {47.9, "V4", "sorpresa"}, {48.6, "V2", "feliz"}, {48.6, "V4", "feliz"},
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
			if n == "Leo" and t >= 48.6 then
				for _, h in ipairs(JADEO) do if t >= h and t < h + 0.5 then k = 0.5 + 0.4 * math.sin(math.pi * (t - h) / 0.5) habla = true end end
			end
			if n == "Leo" and t < 30.6 then k = 0.15 habla = true end -- labios en el globo
			if habla then
				R.Boca.Tapa.Visible = k < 0.15
				R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
				R.Boca.Rotation = 0
				a._hablo = true
			elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "normal") end
			if n == "Leo" then
				local rub = (t >= 29.8 and t < 35.0) and 0.25 or ((t >= 48.4) and 0.5 or 1)
				for _, f in ipairs(R:GetChildren()) do if f.Name == "Rubor" then f.BackgroundTransparency = rub end end
			end
		end
	end
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if n == "Leo" and t >= 29.8 and t < 30.6 then on = false end -- ojos muy abiertos
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación =================
local L = game:GetService("Lighting")
local cc
local function setNeon(folder, on, colOn, colOff)
	for _, q in ipairs(folder:GetDescendants()) do
		if q:IsA("BasePart") and q.Name == "Bombillo" then
			if not q:GetAttribute("C") then q:SetAttribute("C", q.Color) end
			q.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
			q.Color = on and q:GetAttribute("C") or C3(56, 56, 60)
		end
	end
end
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Fiesta") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Fiesta" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	local fiesta = t >= 34.8
	L.ClockTime = 0.4 L.GeographicLatitude = 20
	if E._sun then E._sun.Enabled = false end
	if E._sky then pcall(function() E._sky.MoonAngularSize = 14 E._sky.StarCount = 3000 end) end
	if not fiesta then
		L.Brightness = 1.0 L.Ambient = C3(22, 26, 42) L.OutdoorAmbient = C3(40, 48, 78)
		L.ExposureCompensation = 0.6 L.EnvironmentDiffuseScale = 0.25 L.EnvironmentSpecularScale = 0.4
		cc.Saturation = -0.2 cc.Contrast = 0.22 cc.Brightness = 0 cc.TintColor = C3(200, 214, 255)
		if E._bloom then E._bloom.Intensity = 0.9 E._bloom.Threshold = 1.15 E._bloom.Size = 28 end
		if E._atm then E._atm.Density = 0.3 E._atm.Offset = 0 E._atm.Color = C3(60, 70, 104) E._atm.Decay = C3(36, 42, 66) E._atm.Glare = 0 E._atm.Haze = 1.1 end
	else
		L.Brightness = 1.1 L.Ambient = C3(52, 44, 52) L.OutdoorAmbient = C3(76, 68, 84)
		L.ExposureCompensation = -0.15 L.EnvironmentDiffuseScale = 0.3 L.EnvironmentSpecularScale = 0.5
		cc.Saturation = 0.14 cc.Contrast = 0.18 cc.Brightness = 0.02 cc.TintColor = C3(255, 236, 216)
		if E._bloom then E._bloom.Intensity = 0.75 E._bloom.Threshold = 1.15 E._bloom.Size = 28 end
		if E._atm then E._atm.Density = 0.26 E._atm.Color = C3(110, 84, 80) E._atm.Decay = C3(60, 46, 50) E._atm.Haze = 0.9 E._atm.Glare = 0 end
	end
	local LU = SET.Luces
	LU.LunaVentana.Luz.Enabled = t < 9.75 LU.LunaVentana.Luz.Brightness = 4.5 LU.LunaVentana.Luz.Range = 18
	-- reflector de la cancha (viejo: parpadea)
	local fl = 1
	if t >= 12.4 and t < 17.4 then local z = math.sin(t * 37) + math.sin(t * 13.7) if z > 1.55 then fl = 0.35 end end
	LU.Reflector.Luz.Brightness = 2.4 * fl
	LU.Reflector.Color = (fl < 1) and C3(90, 100, 130) or C3(200, 215, 255)
	-- rendija de la cochera
	LU.LuzRendija.Luz.Enabled = t < 30.1
	-- garaje por dentro
	local abierto = t >= 29.8
	local LG = SET.Garaje.LucesGaraje
	setNeon(LG, abierto)
	LG.FocoGaraje.Luz.Enabled = abierto LG.Relleno.Luz2.Enabled = abierto
	LG.FocoGaraje.Luz.Brightness = 1.3 LG.Relleno.Luz2.Brightness = 0.5
	LG.FocoGaraje.Material = abierto and Enum.Material.Neon or Enum.Material.SmoothPlastic
	-- fiesta
	setNeon(SET.Fiesta.Guirnaldas, fiesta)
	for _, q in ipairs(SET.Fiesta.LucesFiesta:GetChildren()) do
		local l = q:FindFirstChild("Luz")
		if l then l.Brightness = fiesta and ((q.Position.Y > O.Y + 8) and 1.0 or ((q.Position.Z < O.Z + 3) and 0.7 or 1.1)) or 0 end
		if q.Name == "FarolPuerta" then q.Color = fiesta and C3(255, 200, 120) or C3(90, 60, 30) end
	end
	for _, g in ipairs(SET.CasaLeo.VentanasFiesta:GetChildren()) do
		if g.Name == "VentanaFiesta" then g.Color = fiesta and C3(255, 196, 120) or C3(96, 58, 32) end
	end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Edificios, SET.CasaMax, SET.Garaje, SET.CasaLeo, SET.Cancha, SET.Callejon, SET.Calle, SET.Fiesta, SET.Globos}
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
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.SetFiesta.", ""), t) end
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

-- ================= miniatura (poses propias, no son cuadros del video) =================
-- 1: Max solo en la ventana, en azul.  2: la casa de la fiesta encendida con los vecinos celebrando.
function E.miniatura(n)
	if n == 2 then
		E.aplicar(36.2) E.luz(36.2)
		local Mx = A.Max Mx.poner(nil)
		return CFrame.lookAt(W(20.5, 4.6, -3.0), W(21.5, 6.2, 10.5))
	end
	E.aplicar(2.6) E.luz(2.6)
	local Mx = A.Max
	local root, c = plantar(Mx, MW, V(1, 0, -0.08), suma(cal.VENTANA, {Neck = vv(10, 0)}))
	ropa(c, 0, 0) Mx.poner(c)
	pcall(Caras.poner, Mx.m, "preocupado")
	local cab = c[Mx.m.Head].Position
	return CFrame.lookAt(cab + V(4.2, -0.5, 1.1), cab + V(0, -0.45, 0))
end
return E
]=====])
mk("ModuleScript", "Planos", [=====[-- Planos de "Everybody goes out partying… except me" (ModuleScript en ReplicatedStorage/ShortFiesta/Planos)
-- s = foco (Max, Leo, V1..V5, Balon, Manija, Globo, ManoMax) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición. mov: in / out / still / snap / grua / orbita
local V = Vector3.new
local O = V(-900, 400, 900)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 57.4
P.planos = {
	-- ACTO 1: SOLO EN CASA
	{t0 = 0.0, t1 = 1.8, s = "Max", d = V(1, 0.05, 0.12), dist = 5.0, ly = -0.45, fov = 40, mov = "in"},
	{t0 = 1.8, t1 = 3.5, p = W(-20, 3.2, -1.0), cam = W(-41.2, 6.6, -4.9), fov = 46, mov = "still"},
	{t0 = 3.5, t1 = 4.9, s = "Max", d = V(1, -0.05, -0.25), dist = 3.7, ly = -0.3, fov = 36, mov = "still"},
	{t0 = 4.9, t1 = 6.0, s = "V1", d = V(0.6, 0.7, -0.4), dist = 5.5, ly = -0.8, fov = 42, mov = "in"},
	{t0 = 6.0, t1 = 7.6, p = W(-8, 3.5, 0), cam = W(-40.4, 6.2, -1.4), fov = 44, mov = "out"},
	{t0 = 7.6, t1 = 9.7, s = "Max", d = V(-0.15, 0.0, 1), dist = 3.4, ly = -0.3, fov = 38, mov = "in"},
	{t0 = 9.7, t1 = 11.3, p = W(-36.0, 4.0, 3.0), cam = W(-29.5, 1.1, 0.6), fov = 50, mov = "in"},
	{t0 = 11.3, t1 = 12.6, s = "Max", d = V(0.85, -0.2, -0.5), dist = 5.5, ly = -0.6, fov = 42, mov = "still"},
	-- ACTO 2: SIGUIENDO EL SONIDO
	{t0 = 12.6, t1 = 13.6, p = W(-5.7, 1.5, -13.5), cam = W(-3.0, 1.1, -17.0), fov = 44, mov = "in"},
	{t0 = 13.6, t1 = 15.3, p = W(-4.8, 3.6, -8.0), cam = W(-7.8, 2.4, -14.2), fov = 46, mov = "in"},
	{t0 = 15.3, t1 = 17.4, s = "Max", d = V(0.05, -0.05, -1), dist = 5.0, ly = -0.5, fov = 40, mov = "in"},
	{t0 = 17.4, t1 = 19.0, p = W(1.8, 5.0, 14.0), cam = W(3.7, 0.8, 6.4), fov = 54, mov = "in"},
	{t0 = 19.0, t1 = 20.6, p = W(3.9, 5.2, 16.0), cam = W(3.4, 4.6, 8.8), fov = 50, mov = "in"},
	{t0 = 20.6, t1 = 22.2, s = "Max", d = V(1, 0, 0.35), dist = 2.3, ly = -0.3, fov = 46, mov = "still", dutch = 5},
	{t0 = 22.2, t1 = 24.0, s = "Max", d = V(0.15, 0.05, -1), dist = 6.5, ly = -0.8, fov = 44, mov = "still"},
	{t0 = 24.0, t1 = 25.4, p = W(8.5, 0.8, 9.1), cam = W(7.0, 0.6, 3.2), fov = 50, mov = "in"},
	{t0 = 25.4, t1 = 26.8, s = "Max", d = V(1, 0, -0.1), dist = 3.6, ly = -0.3, fov = 38, mov = "in"},
	{t0 = 26.8, t1 = 28.2, s = "Manija", d = V(1, 0.3, -0.1), dist = 2.4, fov = 40, mov = "in"},
	{t0 = 28.2, t1 = 29.8, s = "Max", d = V(1, -0.05, 0.55), dist = 3.0, ly = -0.3, fov = 36, mov = "in"},
	-- ACTO 3: LA REVELACIÓN
	{t0 = 29.8, t1 = 31.0, p = W(8.5, 4.4, 12.6), cam = W(6.4, 5.9, 3.8), fov = 46, mov = "in", shake = true},
	{t0 = 31.0, t1 = 32.4, p = W(9.0, 5.4, 14.5), cam = W(5.4, 6.2, 11.4), fov = 56, mov = "still"},
	{t0 = 32.4, t1 = 34.1, s = "Leo", d = V(0.6, 0.05, -1), dist = 3.6, ly = -0.4, fov = 42, mov = "in"},
	{t0 = 34.1, t1 = 35.4, p = W(15.5, 4.2, 9.0), cam = W(1.0, 4.6, -6.0), fov = 50, mov = "in"},
	{t0 = 35.4, t1 = 37.0, p = W(21.5, 6.4, 10.5), cam = W(20.0, 4.0, 0.5), fov = 54, mov = "in"},
	{t0 = 37.0, t1 = 39.4, s = "Max", d = V(1, 0.05, 0.12), dist = 3.8, ly = -0.35, fov = 36, mov = "in"},
	{t0 = 39.4, t1 = 41.2, p = W(8.8, 4.6, 4.9), cam = W(8.8, 4.8, -4.5), fov = 50, mov = "in"}, --, fov = 44, mov = "in"},
	{t0 = 41.2, t1 = 43.4, p = W(13.0, 3.6, 3.5), cam = W(13.0, 3.8, -8.4), fov = 48, mov = "in"},
	{t0 = 43.4, t1 = 44.3, s = "Max", d = V(-0.25, 0, -1), dist = 5.0, ly = -0.8, fov = 44, mov = "in"},
	{t0 = 44.3, t1 = 45.6, p = W(10.6, 4.5, 3.0), cam = W(2.8, 2.2, 0.6), fov = 52, mov = "still"},
	{t0 = 45.6, t1 = 47.2, p = W(13.0, 5.0, 6.0), cam = W(11.4, 3.2, -4.6), fov = 50, mov = "in"},
	{t0 = 47.2, t1 = 48.6, p = W(15.4, 3.4, 3.4), cam = W(17.0, 3.6, -3.6), fov = 50, mov = "still"},
	{t0 = 48.6, t1 = 51.2, p = W(15.4, 1.8, 4.0), cam = W(15.6, 1.4, -2.6), fov = 42, mov = "in"},
	{t0 = 51.2, t1 = 54.0, s = "Max", d = V(0.05, 0, -1), dist = 4.4, ly = -0.6, fov = 40, mov = "in"},
	{t0 = 54.0, t1 = 57.4, s = "Max", d = V(0.12, 0.05, -1), dist = 5.6, ly = -1.0, fov = 42, mov = "out"},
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
		if not base or base.Y < O.Y - 50 then base = ultimo[sp.n] or sp.p or W(0, 3, 0) end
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
mk("ModuleScript", "Instalar", [=====[-- Instalador del short "Everybody goes out partying… except me" (ModuleScript; se ejecuta con require desde el paquete).
-- Apaga los scripts de otros shorts, crea 5 vecinos con el cuerpo articulado de Leo (y los guarda en el Reparto),
-- arma ReplicatedStorage/ShortFiesta (Reparto, Escena, Planos) y el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V, C3 = Vector3.new, Color3.fromRGB
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Fiesta") then s.Enabled = false end end
end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax", "ActoresFiesta"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
workspace.StreamingEnabled = false
-- ===== vecinos =====
local VEC = {
	{"V1", C3(241, 194, 160), C3(226, 110, 150), C3(190, 80, 120), C3(60, 60, 90), C3(40, 28, 24), C3(240, 240, 240), false, 0.96},
	{"V2", C3(198, 140, 100), C3(70, 140, 90), C3(50, 110, 70), C3(90, 80, 60), C3(240, 200, 90), C3(80, 50, 40), false, 1.0},
	{"V3", C3(120, 80, 56), C3(60, 100, 190), C3(40, 70, 150), C3(40, 40, 46), C3(20, 18, 18), C3(220, 60, 50), false, 1.02},
	{"V4", C3(250, 218, 186), C3(230, 140, 50), C3(190, 110, 40), C3(118, 84, 60), C3(206, 96, 42), C3(150, 52, 48), true, 0.94},
	{"V5", C3(230, 180, 140), C3(150, 90, 200), C3(110, 60, 160), C3(230, 230, 235), C3(90, 60, 40), C3(60, 60, 70), false, 0.98},
}
for _, d in ipairs(VEC) do
	local viejo = SS.Reparto:FindFirstChild(d[1]) if viejo then viejo:Destroy() end
	local m = SS.Reparto.Leo:Clone() m.Name = d[1]
	local PIEL, TOP, TOP2, PANT, PELO, ZAP, GAFAS = d[2], d[3], d[4], d[5], d[6], d[7], d[8]
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			if p:IsA("UnionOperation") then p.UsePartColor = true end
			local n = p.Name
			if n == "V_Cabeza" or n == "V_Puno" then p.Color = PIEL
			elseif n == "V_Torso" or n == "V_BrazoSup" or n == "V_Antebrazo" then p.Color = TOP p.Material = Enum.Material.Fabric
			elseif n == "FranjaBaja" or n == "PunoRojo" then p.Color = TOP2 p.Material = Enum.Material.Fabric
			elseif n == "Camiseta" then p.Color = TOP2
			elseif n == "Parche" then p:Destroy()
			elseif n == "CuelloBlanco" then p.Color = C3(245, 245, 240)
			elseif n == "V_Cinturon" or n == "V_Muslo" or n == "V_Pierna" or n == "Doblez" then p.Color = PANT p.Material = Enum.Material.Fabric
			elseif n == "V_Pie" then p.Color = ZAP
			elseif n == "Suela" then p.Color = C3(240, 240, 235)
			elseif n == "Pelo" or n:find("^Punta") then p.Color = PELO
			elseif n == "GafasMarco" or n == "Puente" or n == "Lente" then if not GAFAS then p:Destroy() end
			end
		end
	end
	local hum = m:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayName = d[1] end
	m:ScaleTo(d[9])
	m.Parent = SS.Reparto
end
-- ===== carpeta del short =====
local x = RS:FindFirstChild("ShortFiesta") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortFiesta" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo", "V1", "V2", "V3", "V4", "V5"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_Fiesta") if y then y:Destroy() end
local r = PAQ.Rodaje_Fiesta:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO Fiesta: vecinos V1-V5 en el Reparto, ShortFiesta listo, rodaje en StarterPlayerScripts")
return true
]=====])
mk("ModuleScript", "Revisar", [=====[-- Revisión en modo edición: calibra, recorre los 57 s y lista choques de cuerpos y de cámara.
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortFiesta.Escena:Clone() m.Parent = RS.ShortFiesta m.Name = "EscenaTmp"
local m2 = RS.ShortFiesta.Planos:Clone() m2.Parent = RS.ShortFiesta m2.Name = "PlanosTmp"
local E = require(m) local P = require(m2)
m:Destroy() m2:Destroy()
local t0 = os.clock()
E.preparar(workspace)
print(string.format("PREPARAR %.2fs", os.clock() - t0))
local malos = E.revisar(_G.PASO or 0.1, P.total)
print("CHOQUES " .. #malos)
for i = 1, #malos do print(malos[i]) end
-- cámara: dentro del cuarto y sin atravesar nada
local SET = workspace.SetFiesta
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = {SET.Edificios, SET.CasaMax, SET.Garaje, SET.CasaLeo, SET.Cancha, SET.Callejon, SET.Calle, SET.Fiesta, SET.Globos, SET.Suelos, workspace.ActoresFiesta}
local cm = {}
for t = 0, P.total - 0.01, 0.1 do
	E.aplicar(t)
	local pos, obj, fov, sp = P.camara(t, E)
	local fuera = pos.Y < E.piso(pos.X, pos.Z) + 0.3
	local hits = workspace:GetPartBoundsInRadius(pos, 0.3, op)
	if fuera or #hits > 0 then
		local k = "plano " .. sp.n .. (fuera and " FUERA" or (" en " .. hits[1]:GetFullName():gsub("Workspace.SetFiesta.", "")))
		if not cm[k] then cm[k] = {t, t} else cm[k][2] = t end
	end
end
local n = 0
for k, r in pairs(cm) do n = n + 1 print(string.format("CAM %.1f-%.1f %s", r[1], r[2], k)) end
print("CAMARA problemas " .. n)
E.aplicar(0) E.luz(0)
_G.EFI = E _G.PFI = P
if not _G.FI_VER then workspace.ActoresFiesta:Destroy() end
return true
]=====])
mk("ModuleScript", "Vista", [=====[-- Vista previa en edición: deja la escena en el tiempo _G.TV y pone la cámara del plano (sin giro vertical).
local RS = game:GetService("ReplicatedStorage")
local T = _G.TV or 10
local E, P = _G.EFI, _G.PFI
if not E then
	local m = RS.ShortFiesta.Escena:Clone() m.Parent = RS.ShortFiesta local m2 = RS.ShortFiesta.Planos:Clone() m2.Parent = RS.ShortFiesta
	E = require(m) P = require(m2) m:Destroy() m2:Destroy()
	_G.EFI = E _G.PFI = P
end
if not workspace:FindFirstChild("ActoresFiesta") then E.preparar(workspace) end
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
mk("LocalScript", "Rodaje_Fiesta", [=====[-- Rodaje de "Everybody goes out partying" (LocalScript en StarterPlayerScripts/Rodaje_Fiesta)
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

local carpeta = RS:WaitForChild("ShortFiesta")
local E = require(carpeta:WaitForChild("Escena"))
local Planos = require(carpeta:WaitForChild("Planos"))
local vieja = workspace:FindFirstChild("ActoresFiesta") if vieja then vieja:Destroy() end
E.preparar(workspace)
E.aplicar(0) E.luz(0)
cam.CFrame = CFrame.lookAt(E.W(-33, 5, -2.5), E.W(-38, 5, -2.5)) * CFrame.Angles(0, 0, math.rad(90))
task.wait(3) -- deja cargar texturas y sombras
if workspace:GetAttribute("MiniaturaFiesta") then
	tapa.Visible = false
	local cf = E.miniatura(workspace:GetAttribute("MiniaturaFiesta"))
	RunService:BindToRenderStep("MiniFiesta", Enum.RenderPriority.Camera.Value + 1, function()
		cam.FieldOfView = (workspace:GetAttribute("MiniaturaFiesta") == 2) and 52 or 36
		cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	end)
	print("MINIATURA lista")
	return
end
local T0 = os.clock() + 1.5
print("READY T0 fijado")
local plano_n, hecho = 0, false
RunService:BindToRenderStep("RodajeFiesta", Enum.RenderPriority.Camera.Value + 1, function()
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
print("PAQUETE cargado")
