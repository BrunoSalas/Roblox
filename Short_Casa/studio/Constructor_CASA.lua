-- Constructor del set "Si nadie te espera, no puedes volver a casa" (ModuleScript; require desde el paquete).
-- Arma workspace.SetCASA: una isla de noche flotando en y=300 (lejos del pueblo) con la casa de Max en el centro,
-- dos casas vecinas con luz, banca, farol, arboles y cerco. Guarda los sets de otros shorts en ServerStorage.SetsGuardados.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local M = Enum.Material
assert(workspace:FindFirstChild("SetAbrazos"), "falta SetAbrazos")
local SS = game:GetService("ServerStorage")
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder", SS)
guard.Name = "SetsGuardados"
for _, n in ipairs({"SetAFK", "SetSpawn", "SetNOM", "SetCOR"}) do
	local x = workspace:FindFirstChild(n)
	if x then local y = guard:FindFirstChild(n) if y then y:Destroy() end x.Parent = guard end
end
local old = workspace:FindFirstChild("SetCASA") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetCASA" SET.Parent = workspace
local O = V(-22, 0, 48)
local RO = O + V(60, 300, 0)
local function L(x, y, z) return CF(RO + V(x, y, z)) end
local function pz(par, nm, s, cf, col, mat, ex)
	local p = Instance.new("Part") p.Name = nm p.Size = s p.CFrame = cf p.Color = col p.Material = mat or M.SmoothPlastic
	p.Anchored = true p.CanCollide = true p.CanTouch = false p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if ex then for k, v in pairs(ex) do p[k] = v end end
	p.Parent = par return p
end
local function luz(p, col, rango, brillo, clase)
	local l = Instance.new(clase or "PointLight") l.Color = col l.Range = rango l.Brightness = brillo l.Shadows = true l.Parent = p return l
end
-- suelo (no cuenta en la revision de choques)
local suelo = Instance.new("Folder") suelo.Name = "Suelo" suelo.Parent = SET
pz(suelo, "Pasto", V(130, 1, 130), L(0, -0.5, 0), C3(62, 112, 52), M.Grass)
pz(suelo, "Camino", V(3.6, 0.1, 12), L(0, 0.04, 5), C3(150, 140, 125), M.Slate)
pz(suelo, "PisoCasa", V(15, 0.1, 9.4), L(0, 0.06, -6), C3(150, 105, 70), M.WoodPlanks)

local CREMA, TECHO, MADERA, BLANCO = C3(236, 222, 196), C3(170, 62, 52), C3(110, 72, 44), C3(245, 245, 240)
local function casa(nm, cx, cz, conLuz)
	local f = Instance.new("Model") f.Name = nm f.Parent = SET
	local function P(n, s, x, y, z, col, mat, ex) return pz(f, n, s, L(cx + x, y, cz + z), col, mat, ex) end
	-- paredes: frente con hueco de puerta (x -1.8..1.8, alto 6.6), costados, fondo y techo interior
	P("FrenteIzq", V(6.2, 10, 0.6), -4.9, 5, 4.7, CREMA, M.Plaster)
	P("FrenteDer", V(6.2, 10, 0.6), 4.9, 5, 4.7, CREMA, M.Plaster)
	P("FrenteSup", V(3.6, 3.4, 0.6), 0, 8.3, 4.7, CREMA, M.Plaster)
	P("LadoIzq", V(0.6, 10, 10), -7.7, 5, 0, CREMA, M.Plaster)
	P("LadoDer", V(0.6, 10, 10), 7.7, 5, 0, CREMA, M.Plaster)
	P("Fondo", V(16, 10, 0.6), 0, 5, -4.7, CREMA, M.Plaster)
	P("Cielo", V(16, 0.6, 10), 0, 10.3, 0, C3(220, 205, 180), M.Plaster)
	-- fachada escalonada y techo a dos aguas
	for i, w in ipairs({16, 12.4, 8.8, 5.2}) do P("Gablete" .. i, V(w, 1.5, 0.6), 0, 10.6 + 1.5 * (i - 1) + 0.15, 4.7, CREMA, M.Plaster) end
	local a = rad(36)
	P("TechoIzq", V(10.6, 0.7, 11.6), -4.2, 13.2, 0, TECHO, M.ClayRoofTiles, {CFrame = L(cx - 4.2, 13.2, cz) * CFrame.Angles(0, 0, a)})
	P("TechoDer", V(10.6, 0.7, 11.6), 4.2, 13.2, 0, TECHO, M.ClayRoofTiles, {CFrame = L(cx + 4.2, 13.2, cz) * CFrame.Angles(0, 0, -a)})
	P("Chimenea", V(1.6, 4, 1.6), 4.5, 15.5, -2, C3(140, 80, 70), M.Brick)
	-- marco de puerta, puerta (bisagra a la izquierda), escalon, ventanas con jardinera
	P("MarcoIzq", V(0.35, 6.9, 0.8), -1.98, 3.45, 4.9, BLANCO, M.Wood)
	P("MarcoDer", V(0.35, 6.9, 0.8), 1.98, 3.45, 4.9, BLANCO, M.Wood)
	P("MarcoSup", V(4.3, 0.35, 0.8), 0, 6.78, 4.9, BLANCO, M.Wood)
	P("Escalon", V(4.6, 0.3, 1.4), 0, 0.15, 5.7, C3(160, 150, 140), M.Concrete)
	local puerta = P("Puerta", V(3.6, 6.6, 0.25), 0, 3.3, 4.62, MADERA, M.Wood)
	puerta:SetAttribute("CF0", puerta.CFrame)
	P("Pomo", V(0.25, 0.25, 0.25), 1.35, 3.2, 4.85, C3(230, 190, 80), M.Metal, {Shape = Enum.PartType.Ball})
	for _, sx in ipairs({-1, 1}) do
		local vid = P("Ventana" .. (sx < 0 and "Izq" or "Der"), V(2.6, 3, 0.12), 4.9 * sx, 5, 5.04, conLuz and C3(255, 205, 120) or C3(40, 50, 75), conLuz and M.Neon or M.SmoothPlastic)
		P("VMarco" .. sx, V(3.0, 0.25, 0.3), 4.9 * sx, 3.4, 5.1, BLANCO, M.Wood)
		P("VCruz" .. sx, V(0.15, 3, 0.2), 4.9 * sx, 5, 5.12, BLANCO, M.Wood)
		P("Jardinera" .. sx, V(3.0, 0.6, 0.8), 4.9 * sx, 3.0, 5.4, C3(120, 80, 50), M.Wood)
		for k = -1, 1 do P("Flor" .. sx .. k, V(0.6, 0.6, 0.6), 4.9 * sx + k * 0.9, 3.55, 5.4, ({C3(240, 80, 120), C3(250, 210, 70), C3(170, 110, 230)})[k + 2], M.SmoothPlastic, {Shape = Enum.PartType.Ball, CanCollide = false}) end
	end
	-- luz de porche (siempre) y luz interior (en la casa de Max se enciende cuando Leo espera)
	local farolito = P("LuzPorche", V(0.6, 0.6, 0.6), 0, 7.4, 5.25, C3(255, 230, 170), M.Neon, {Shape = Enum.PartType.Ball})
	luz(farolito, C3(255, 210, 150), 16, 2.0)
	local ai = P("LuzAdentro", V(0.5, 0.5, 0.5), 0, 9.6, 0, C3(255, 220, 160), M.Neon, {Shape = Enum.PartType.Ball})
	local li = luz(ai, C3(255, 190, 120), 16, conLuz and 1.1 or 0)
	li.Name = "Interior"
	return f
end
local mia = casa("CasaMax", 0, -6, false)
casa("CasaVecinoIzq", -22, -6, true)
casa("CasaVecinoDer", 22, -6, true)
-- adentro de la casa de Max: mesa y alfombra (lo que se ve por la puerta)
pz(mia, "Alfombra", V(5, 0.06, 3.4), L(0, 0.13, -5.5), C3(170, 60, 70), M.Fabric, {CanCollide = false})
pz(mia, "Mesa", V(3, 0.3, 2), L(-3.2, 2.6, -8.5), MADERA, M.Wood)
pz(mia, "PataMesa", V(0.4, 2.45, 0.4), L(-3.2, 1.22, -8.5), MADERA, M.Wood)
pz(mia, "Cuadro", V(2.4, 1.8, 0.1), L(3.5, 5.5, -10.35), C3(90, 140, 200), M.SmoothPlastic)
-- barrera invisible (solo se ve cuando Max empuja)
local bar = pz(SET, "Barrera", V(3.6, 6.6, 0.15), L(0, 3.3, -1.0), C3(110, 220, 255), M.Neon, {Transparency = 1, CanCollide = false, CastShadow = false})
-- banca, farol, arboles y cerco
local B = Instance.new("Model") B.Name = "Banca" B.Parent = SET
pz(B, "Asiento", V(5, 0.35, 1.6), L(-7.5, 1.45, 4.5), MADERA, M.WoodPlanks)
pz(B, "Respaldo", V(5, 1.4, 0.3), L(-7.5, 2.55, 3.8), MADERA, M.WoodPlanks)
for _, sx in ipairs({-2.1, 2.1}) do pz(B, "Pata", V(0.35, 1.3, 1.4), L(-7.5 + sx, 0.65, 4.5), C3(50, 50, 55), M.Metal) end
local F = Instance.new("Model") F.Name = "Farol" F.Parent = SET
pz(F, "Poste", V(0.4, 7, 0.4), L(5.5, 3.5, 6), C3(40, 40, 45), M.Metal)
local cab = pz(F, "Lampara", V(1, 1, 1), L(5.5, 7.4, 6), C3(255, 235, 180), M.Neon)
luz(cab, C3(255, 220, 160), 20, 1.6)
local A = Instance.new("Model") A.Name = "Arboles" A.Parent = SET
local function arbol(x, z, h)
	pz(A, "Tronco", V(1.2, h, 1.2), L(x, h / 2, z), C3(95, 65, 40), M.Wood)
	pz(A, "Copa", V(6, 5, 6), L(x, h + 2, z), C3(55, 120, 50), M.Grass)
	pz(A, "Copa2", V(4, 3.5, 4), L(x + 0.6, h + 5.6, z - 0.4), C3(65, 135, 55), M.Grass)
end
for _, t in ipairs({{-12, -14, 6}, {12, -15, 7}, {-33, -15, 6}, {33, -14, 6}, {0, -20, 8}, {-21, 17, 6}, {33, 19, 7}, {-33, 21, 6}, {28, 8, 6}, {-29, 9, 7}}) do arbol(t[1], t[2], t[3]) end
local C = Instance.new("Model") C.Name = "Cerco" C.Parent = SET
for x = -40, 40, 4 do
	if math.abs(x) > 3 then pz(C, "Tabla", V(0.3, 2, 0.3), L(x, 1, 11), BLANCO, M.Wood) end
end
pz(C, "TravesanoIzq", V(36.5, 0.25, 0.2), L(-21.8, 1.5, 11), BLANCO, M.Wood)
pz(C, "TravesanoDer", V(36.5, 0.25, 0.2), L(21.8, 1.5, 11), BLANCO, M.Wood)
-- vasos que trae Leo
local PR = Instance.new("Folder") PR.Name = "Props" PR.Parent = SET
for i = 1, 2 do
	pz(PR, "Vaso" .. i, V(0.75, 0.55, 0.55), CF(0, -300, 0), C3(250, 250, 250), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder, CanCollide = false})
	pz(PR, "Jugo" .. i, V(0.06, 0.5, 0.5), CF(0, -300, 0), C3(230, 60, 60), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder, CanCollide = false})
end
local rel = pz(PR, "Relleno", V(0.2, 0.2, 0.2), CF(0, -300, 0), C3(0, 0, 0), M.SmoothPlastic, {Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false})
local lr = luz(rel, C3(200, 215, 255), 11, 1.3) lr.Shadows = false
print("SET CASA listo")
return true
