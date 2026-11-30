-- Constructor del set "Café de la panadería" + reparto nuevo (Mia, Pancho, Rico, Kevin, Pixel, Leo).
-- Pegar en la barra de comandos de Studio (modo edición) y pulsar Ejecutar. Se puede repetir: borra y rehace.
local SS = game:GetService("ServerStorage")
local V, C3 = Vector3.new, Color3.fromRGB
-- guardar lo que no va en el short
local G = SS:FindFirstChild("Guardado_Short") or Instance.new("Folder", SS) G.Name = "Guardado_Short"
for _, n in ipairs({"Elenco", "Maqueta"}) do local x = workspace:FindFirstChild(n) if x then x.Parent = G end end

local old = workspace:FindFirstChild("SetCafe") if old then old:Destroy() end
local S = Instance.new("Model") S.Name = "SetCafe" S.Parent = workspace
local function P(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end x.Parent = par return x
end
local CYL = Enum.PartType.Cylinder
local function vert(p) return CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2) end -- cilindro de pie
-- piso de terraza (sube 0.2)
P(S, "Terraza", V(15, 0.2, 20), CFrame.new(33.5, 0.1, -5), C3(156, 112, 74), Enum.Material.WoodPlanks)
local Y0 = 0.2
local function mesa(n, x, z, sombrilla, colTela)
	local m = Instance.new("Model") m.Name = n m.Parent = S
	P(m, "Base", V(0.2, 1.8, 1.8), vert(V(x, Y0 + 0.1, z)), C3(35, 35, 38), Enum.Material.Metal, CYL)
	P(m, "Pata", V(3.0, 0.35, 0.35), vert(V(x, Y0 + 1.6, z)), C3(35, 35, 38), Enum.Material.Metal, CYL)
	P(m, "Tapa", V(0.22, 3.6, 3.6), vert(V(x, Y0 + 3.2, z)), C3(120, 82, 52), Enum.Material.Wood, CYL)
	P(m, "Borde", V(0.12, 3.75, 3.75), vert(V(x, Y0 + 3.08, z)), C3(70, 48, 30), Enum.Material.Wood, CYL)
	if sombrilla then
		P(m, "Palo", V(5.2, 0.18, 0.18), vert(V(x, Y0 + 5.7, z)), C3(230, 230, 225), Enum.Material.Metal, CYL)
		P(m, "Fleco", V(0.5, 7.0, 7.0), vert(V(x, Y0 + 7.35, z)), C3(245, 240, 228), Enum.Material.Fabric, CYL)
		for k = 0, 6 do -- cono escalonado
			local dd = 6.8 - k * 0.95
			P(m, "Tela", V(0.24, dd, dd), vert(V(x, Y0 + 7.7 + k * 0.17, z)), (k % 2 == 0) and colTela or C3(245, 240, 228), Enum.Material.Fabric, CYL)
		end
		P(m, "Punta", V(0.4, 0.4, 0.4), CFrame.new(x, Y0 + 8.45, z), colTela, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
	return m
end
mesa("Mesa1", 33, -6, false)
mesa("Mesa2", 28.5, -12.5, true, C3(46, 140, 90))
mesa("Mesa3", 28, 0.5, true, C3(200, 60, 60))
mesa("Mesa4", 37.5, 2.5, true, C3(46, 140, 90))
-- barril donde se esconde Kevin
local b = P(S, "Barril", V(3.0, 2.2, 2.2), vert(V(39.3, Y0 + 1.5, -8.9)), C3(128, 84, 46), Enum.Material.Wood, CYL)
for _, h in ipairs({0.55, 1.5, 2.45}) do P(S, "Aro", V(0.18, 2.3, 2.3), vert(V(39.3, Y0 + h, -8.9)), C3(60, 60, 62), Enum.Material.Metal, CYL) end
-- jardineras con flores
local function jardinera(x, z)
	P(S, "Jardinera", V(1.4, 1.2, 3.2), CFrame.new(x, Y0 + 0.6, z), C3(95, 62, 40), Enum.Material.Wood)
	local cols = {C3(255, 90, 120), C3(255, 210, 60), C3(170, 90, 230), C3(255, 140, 50)}
	for k = 0, 5 do
		P(S, "Hoja", V(0.6, 0.5, 0.6), CFrame.new(x + ((k % 2) - 0.5) * 0.5, Y0 + 1.35, z - 1.2 + k * 0.48), C3(60, 150, 60), Enum.Material.Grass, Enum.PartType.Ball)
		P(S, "Flor", V(0.38, 0.38, 0.38), CFrame.new(x + ((k % 2) - 0.5) * 0.45, Y0 + 1.7, z - 1.2 + k * 0.48), cols[k % 4 + 1], Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
end
jardinera(40.6, -0.4) jardinera(40.6, -12.2)
-- cartel colgante CAFÉ junto a la puerta
local c = P(S, "CartelCafe", V(0.25, 1.7, 4.2), CFrame.new(40.85, 7.5, -5.1), C3(40, 30, 25), Enum.Material.Wood)
local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Left sg.CanvasSize = Vector2.new(420, 170) sg.Parent = c
local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = 1 t.Text = "CAFÉ ☕" t.Font = Enum.Font.FredokaOne t.TextScaled = true t.TextColor3 = C3(255, 230, 170) t.Parent = sg
-- pizarra de menú
local pz = P(S, "Pizarra", V(0.2, 2.6, 1.7), CFrame.new(36.2, Y0 + 1.5, -13.0) * CFrame.Angles(0, math.rad(25), math.rad(-8)), C3(30, 35, 32), Enum.Material.Slate)
local sg2 = Instance.new("SurfaceGui") sg2.Face = Enum.NormalId.Left sg2.CanvasSize = Vector2.new(170, 260) sg2.Parent = pz
local t2 = Instance.new("TextLabel") t2.Size = UDim2.fromScale(1, 1) t2.BackgroundTransparency = 1 t2.Text = "MENÚ\n☕ Café R$5\n🥐 Pan R$1\n🍰 Torta R$8" t2.Font = Enum.Font.FredokaOne t2.TextScaled = true t2.TextColor3 = C3(240, 240, 235) t2.Parent = sg2
-- guirnalda de luces sobre la terraza
for k = 0, 11 do
	local z = -14 + k * 1.75
	local f = P(S, "Foco", V(0.35, 0.35, 0.35), CFrame.new(27.2 + (k % 2) * 0.1, 8.6 - math.sin(k / 11 * math.pi) * 0.9, z), (k % 3 == 0) and C3(255, 220, 140) or ((k % 3 == 1) and C3(255, 160, 120) or C3(200, 230, 255)), Enum.Material.Neon, Enum.PartType.Ball)
	f.CanCollide = false
end
for _, p in ipairs({V(27.2, 0, -14.6), V(27.2, 0, 5.2)}) do P(S, "Poste", V(9, 0.3, 0.3), vert(p + V(0, 4.5, 0)), C3(60, 45, 35), Enum.Material.Wood, CYL) end
for _, d in ipairs(S:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false d.CanQuery = false end end
S:FindFirstChild("Terraza").CanCollide = true

-- ===== REPARTO NUEVO =====
local R = SS.Reparto
local function quitar(m, clases) for _, x in ipairs(m:GetChildren()) do if table.find(clases, x.ClassName) then x:Destroy() end end end
local function pintar(m, nombres, col, mat)
	for _, n in ipairs(nombres) do local p = m:FindFirstChild(n) if p then p.Color = col if mat then p.Material = mat end end end
end
local TORSO = {"UpperTorso", "LowerTorso"}
local BRAZOS = {"LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm"}
local PIERNAS = {"LeftUpperLeg", "LeftLowerLeg", "RightUpperLeg", "RightLowerLeg"}
local function pieza(m, base, n, s, off, col, mat, shape)
	local bp = m:FindFirstChild(base)
	local x = Instance.new("Part") x.Name = n x.Size = s x.Color = col x.Material = mat or Enum.Material.SmoothPlastic
	x.CanCollide = false x.CanQuery = false x.CanTouch = false x.Massless = true x.Anchored = false x.CastShadow = true
	x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.CFrame = bp.CFrame * off x.Parent = m
	local w = Instance.new("WeldConstraint") w.Part0 = bp w.Part1 = x w.Parent = x
	return x
end
local function nuevo(base, nombre)
	local v = R:FindFirstChild(nombre) if v then v:Destroy() end
	local m = R[base]:Clone() m.Name = nombre
	local bc = m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
	m.Parent = R
	return m
end
local CF = CFrame.new
-- Mía: chaqueta morada, pelo Kate
local mia = nuevo("Vecino2", "Mia") quitar(mia, {"Shirt"})
pintar(mia, TORSO, C3(132, 64, 196)) pintar(mia, BRAZOS, C3(132, 64, 196))
pieza(mia, "UpperTorso", "Collar", V(0.9, 0.12, 0.12), CF(0, 0.55, -0.48), C3(255, 215, 90), Enum.Material.Neon)
-- Pancho: ropa gastada con parches
local pan = nuevo("Vecino4", "Pancho") quitar(pan, {"Shirt", "Pants"})
pintar(pan, TORSO, C3(150, 132, 92)) pintar(pan, BRAZOS, C3(150, 132, 92)) pintar(pan, PIERNAS, C3(92, 86, 78))
pieza(pan, "UpperTorso", "Parche", V(0.45, 0.45, 0.06), CF(0.35, -0.1, -0.5) * CFrame.Angles(0, 0, 0.3), C3(95, 70, 140), Enum.Material.Fabric)
pieza(pan, "LeftUpperLeg", "Parche2", V(0.4, 0.4, 0.06), CF(0, 0, -0.5), C3(170, 60, 60), Enum.Material.Fabric)
-- Rico: traje dorado, lentes y cadena
local rico = nuevo("Vecino3", "Rico") quitar(rico, {"Shirt", "Pants"})
pintar(rico, TORSO, C3(212, 172, 52), Enum.Material.Foil) pintar(rico, BRAZOS, C3(212, 172, 52), Enum.Material.Foil) pintar(rico, PIERNAS, C3(30, 30, 34))
for _, x in ipairs(rico:GetChildren()) do if x:IsA("Accessory") then x:Destroy() end end
local hs = rico.Head.Size
pieza(rico, "Head", "Pelo", V(hs.X * 1.06, hs.Y * 0.28, hs.Z * 1.06), CF(0, hs.Y * 0.5, 0.03), C3(45, 32, 24))
pieza(rico, "Head", "Copete", V(hs.X * 0.9, hs.Y * 0.22, hs.Z * 0.35), CF(0, hs.Y * 0.62, -hs.Z * 0.42) * CFrame.Angles(math.rad(20), 0, 0), C3(45, 32, 24))
pieza(rico, "Head", "Lentes", V(hs.X * 0.95, hs.Y * 0.2, 0.08), CF(0, hs.Y * 0.08, -hs.Z / 2 - 0.02), C3(15, 15, 18), Enum.Material.Glass)
pieza(rico, "UpperTorso", "Cadena", V(0.16, 0.9, 0.12), CF(-0.22, 0.12, -0.52) * CFrame.Angles(0, 0, 0.45), C3(255, 220, 80), Enum.Material.Neon)
pieza(rico, "UpperTorso", "Cadena2", V(0.16, 0.9, 0.12), CF(0.22, 0.12, -0.52) * CFrame.Angles(0, 0, -0.45), C3(255, 220, 80), Enum.Material.Neon)
pieza(rico, "UpperTorso", "Medalla", V(0.36, 0.36, 0.1), CF(0, -0.28, -0.55), C3(255, 230, 90), Enum.Material.Neon, CYL).CFrame = rico.UpperTorso.CFrame * CF(0, -0.28, -0.55) * CFrame.Angles(0, math.pi / 2, 0)
-- Kevin: gorra roja y chaqueta negra
local kev = nuevo("Vecino5", "Kevin") quitar(kev, {"Shirt"})
pintar(kev, TORSO, C3(38, 38, 44)) pintar(kev, BRAZOS, C3(38, 38, 44))
local kh = kev.Head.Size
pieza(kev, "Head", "Gorra", V(kh.X * 1.08, kh.Y * 0.32, kh.Z * 1.08), CF(0, kh.Y * 0.52, 0), C3(205, 35, 40))
pieza(kev, "Head", "Visera", V(kh.X * 0.95, 0.08, kh.Z * 0.6), CF(0, kh.Y * 0.4, -kh.Z * 0.72), C3(205, 35, 40))
-- Pixel: audífonos gigantes y hoodie con luces
local pix = nuevo("Vecino7", "Pixel") quitar(pix, {"Shirt"})
pintar(pix, TORSO, C3(36, 30, 52)) pintar(pix, BRAZOS, C3(36, 30, 52))
local ph = pix.Head.Size
for _, sx in ipairs({-1, 1}) do
	local o = pieza(pix, "Head", "Auricular", V(0.35, ph.Y * 0.72, ph.Y * 0.72), CF(sx * (ph.X / 2 + 0.17), 0, 0), C3(25, 25, 28), Enum.Material.SmoothPlastic, CYL)
	pieza(pix, "Head", "AroLuz", V(0.06, ph.Y * 0.76, ph.Y * 0.76), CF(sx * (ph.X / 2 + 0.36), 0, 0), C3(0, 255, 230), Enum.Material.Neon, CYL)
end
pieza(pix, "Head", "Diadema", V(ph.X * 1.25, 0.18, 0.3), CF(0, ph.Y * 0.56, 0), C3(25, 25, 28))
pieza(pix, "UpperTorso", "Franja", V(1.7, 0.1, 0.06), CF(0, 0.15, -0.5), C3(0, 255, 230), Enum.Material.Neon)
pieza(pix, "UpperTorso", "Franja2", V(1.7, 0.1, 0.06), CF(0, -0.15, -0.5), C3(255, 60, 200), Enum.Material.Neon)
-- Leo: camisa blanca sencilla
local leo = nuevo("Vecino1", "Leo") quitar(leo, {"Shirt"})
pintar(leo, TORSO, C3(246, 244, 238)) pintar(leo, BRAZOS, C3(246, 244, 238))
pieza(leo, "UpperTorso", "Bolsillo", V(0.4, 0.4, 0.05), CF(0.4, 0.25, -0.5), C3(215, 210, 200), Enum.Material.Fabric)

-- vista previa: fila frente a la cámara
local pv = workspace:FindFirstChild("PreviaReparto") if pv then pv:Destroy() end
pv = Instance.new("Folder") pv.Name = "PreviaReparto" pv.Parent = workspace
for i, n in ipairs({"Max", "Mia", "Pancho", "Rico", "Kevin", "Pixel", "Leo"}) do
	local m = R[n]:Clone() m.Parent = pv
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
	local cf, s = m:GetBoundingBox()
	m:PivotTo(CFrame.new(28 + i * 2.2, 0.2 + (m:GetPivot().Position.Y - (cf.Position.Y - s.Y / 2)), 8) * CFrame.Angles(0, math.pi, 0))
end
local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt(V(36.8, 3.6, 18.5), V(36.8, 2.6, 8)) cam.FieldOfView = 55
print("SETCAFE listo", #S:GetDescendants())
