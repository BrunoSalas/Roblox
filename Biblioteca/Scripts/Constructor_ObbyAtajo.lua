-- Obby del short "Cuando tu amigo conoce un atajo" (flota sobre Bloquetón, O = (0,150,0)) + camión rojo en el pueblo.
-- Pegar en la barra de comandos y Ejecutar. Todo queda en workspace.ObbyAtajo y workspace.CamionRojo.
local V = Vector3.new local C3 = Color3.fromRGB local CF = CFrame.new
local O = V(0, 150, 0)
local SM = Enum.SurfaceType.Smooth
local M = Enum.Material
workspace.StreamingEnabled = false
for _, n in ipairs({"ObbyAtajo", "CamionRojo", "VitrinaReparto"}) do local x = workspace:FindFirstChild(n) if x then x:Destroy() end end
local L = Instance.new("Model") L.Name = "ObbyAtajo" L.Parent = workspace
local function F(n, par) local f = Instance.new("Folder") f.Name = n f.Parent = par or L return f end
local PISO, DEC, ATA, CINTA = F("Piso"), F("Decorado"), F("Atajos"), F("Flechas")
local function P(par, n, s, cf, c, mat, sh)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = true x.Color = c
	x.Material = mat or M.SmoothPlastic x.TopSurface = SM x.BottomSurface = SM if sh then x.Shape = sh end x.Parent = par return x
end
local function R(x, y, z) return CF(O + V(x, y, z)) end
local VERT = CFrame.Angles(0, 0, math.pi / 2)
local function texto(p, face, txt, col, bg, font)
	local g = Instance.new("SurfaceGui") g.Face = face g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 50 g.LightInfluence = 0.3 g.Parent = p
	local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BorderSizePixel = 0 t.BackgroundColor3 = bg or C3(0, 0, 0) t.BackgroundTransparency = bg and 0 or 1
	t.Text = txt t.TextScaled = true t.Font = font or Enum.Font.FredokaOne t.TextColor3 = col t.Parent = g
	local pd = Instance.new("UIPadding") pd.PaddingLeft = UDim.new(0.06, 0) pd.PaddingRight = UDim.new(0.06, 0) pd.PaddingTop = UDim.new(0.1, 0) pd.PaddingBottom = UDim.new(0.1, 0) pd.Parent = t
end
-- isla flotante con base de roca escalonada (centro cx,cz; tamaño w x d)
local function isla(nombre, cx, cz, w, d, c1, c2)
	local f = F(nombre, PISO)
	local nx, nz = math.floor(w / 5), math.floor(d / 5)
	for i = 0, nx - 1 do for j = 0, nz - 1 do
		P(f, "Baldosa", V(5, 1, 5), R(cx - w / 2 + 2.5 + i * 5, -0.5, cz - d / 2 + 2.5 + j * 5), ((i + j) % 2 == 0) and c1 or c2)
	end end
	P(f, "Base", V(nx * 5 + 0.6, 3, nz * 5 + 0.6), R(cx, -2.5, cz), C3(110, 118, 140), M.Slate)
	local k = 0
	for _, q in ipairs({{0.85, 5, -6.5}, {0.62, 5, -11}, {0.38, 5, -15.5}, {0.16, 4, -19.5}}) do
		k = k + 1 P(f, "Roca" .. k, V(nx * 5 * q[1], q[2], nz * 5 * q[1]), R(cx, q[3], cz), C3(120 - k * 8, 98 - k * 6, 80 - k * 5), M.Rock)
	end
	for _, e in ipairs({{V(nx * 5 + 0.8, 0.3, 0.5), R(cx, 0.05, cz - nz * 2.5 - 0.15)}, {V(nx * 5 + 0.8, 0.3, 0.5), R(cx, 0.05, cz + nz * 2.5 + 0.15)},
		{V(0.5, 0.3, nz * 5 + 0.8), R(cx - nx * 2.5 - 0.15, 0.05, cz)}, {V(0.5, 0.3, nz * 5 + 0.8), R(cx + nx * 2.5 + 0.15, 0.05, cz)}}) do
		P(f, "Borde", e[1], e[2], C3(0, 200, 255), M.Neon).CanCollide = false
	end
	return f
end
-- ===== inicio (x -15..15, z -9..9) y meta (z 62..80) =====
isla("Inicio", 0, 0, 30, 18, C3(236, 240, 248), C3(190, 202, 226))
isla("Meta", 0, 71, 30, 18, C3(255, 236, 170), C3(250, 210, 110))
-- spawn con aro y bandera checkpoint
P(DEC, "Spawn", V(6, 0.3, 6), R(0, 0.15, -5), C3(160, 165, 175), M.DiamondPlate)
P(DEC, "SpawnAro", V(0.2, 6.4, 6.4), R(0, 0.32, -5) * VERT, C3(0, 255, 150), M.Neon, Enum.PartType.Cylinder).CanCollide = false
P(DEC, "Mastil", V(0.35, 7, 0.35), R(4.2, 3.5, -7.2), C3(230, 230, 230), M.Metal)
P(DEC, "Bandera", V(0.15, 2, 3), R(4.2, 6, -5.6), C3(40, 200, 70), M.Fabric)
P(DEC, "BaseMastil", V(1.4, 0.4, 1.4), R(4.2, 0.2, -7.2), C3(90, 90, 100), M.Metal)
-- letrero OBBY · 5 MIN (mira hacia -Z, hacia el spawn)
for _, x in ipairs({-9.2, -4.8}) do P(DEC, "Poste", V(0.4, 6, 0.4), R(x, 3, 7.6), C3(120, 80, 50), M.Wood) end
local cart = P(DEC, "Letrero", V(5.6, 2.6, 0.35), R(-7, 4.6, 7.4), C3(30, 25, 60))
texto(cart, Enum.NormalId.Front, "OBBY\n5 MIN", C3(255, 215, 40), C3(30, 25, 60))
-- ===== camino normal (piedras de colores, saltos cortos) =====
local cols = {C3(255, 90, 90), C3(255, 170, 60), C3(250, 220, 70), C3(90, 210, 110), C3(70, 180, 255), C3(150, 110, 255), C3(255, 110, 200), C3(255, 90, 90)}
local NORMAL = {{0, 0, 13}, {-3, 1, 19}, {1, 2, 25}, {4, 1.5, 31}, {0, 2.5, 37}, {-4, 2, 43}, {-1, 1, 49}, {2, 0.5, 56}}
for k, q in ipairs(NORMAL) do
	P(PISO, "Piedra" .. k, V(5, 1, 4.5), R(q[1], q[2] - 0.5, q[3]), cols[k], M.SmoothPlastic)
	P(PISO, "PiedraBajo" .. k, V(4, 1.6, 3.5), R(q[1], q[2] - 1.8, q[3]), C3(105, 85, 70), M.Rock)
end
-- ===== atajo 1: roca + tabla recta a la meta + muro invisible =====
local roca = F("Roca", ATA)
P(roca, "Roca1", V(5.5, 4.6, 4.5), R(6.4, 2.3, 5.4) * CFrame.Angles(0, math.rad(12), 0), C3(128, 118, 108), M.Rock)
P(roca, "Roca2", V(3.4, 3, 3.2), R(4.1, 1.5, 6.6) * CFrame.Angles(0, math.rad(-20), math.rad(6)), C3(116, 106, 98), M.Rock)
P(roca, "Roca3", V(2.6, 2.2, 2.6), R(8.6, 1.1, 4.2) * CFrame.Angles(0, math.rad(30), 0), C3(136, 126, 114), M.Rock)
P(ATA, "TablaAtajo", V(2.6, 0.5, 53), R(10.4, -0.25, 35.5), C3(150, 105, 60), M.WoodPlanks)
local muro = P(ATA, "MuroInvisible", V(3.4, 5.5, 0.3), R(10.4, 2.75, 9.4), C3(170, 230, 255), M.ForceField)
muro.Transparency = 1 muro.CanCollide = false
-- ===== atajo 2: puente "secreto" de neón rojo (kill brick) =====
local puente = P(ATA, "PuenteNeon", V(2.4, 0.5, 53), R(13.6, -0.25, 35.5), C3(255, 30, 40), M.Neon) puente.CanCollide = false
local pl = Instance.new("PointLight") pl.Range = 10 pl.Brightness = 1.2 pl.Color = C3(255, 40, 40) pl.Parent = puente
for _, x in ipairs({15.4}) do P(DEC, "PosteSecreto", V(0.3, 3, 0.3), R(x, 1.5, 8.2), C3(120, 80, 50), M.Wood) end
local ls = P(DEC, "CartelSecreto", V(2.4, 1, 0.2), R(15.4, 3.1, 8.1), C3(160, 110, 60), M.Wood)
texto(ls, Enum.NormalId.Front, "SECRET →", C3(40, 25, 15))
-- ===== atajo 3: cinta transportadora (empieza separada del inicio: hay un hueco de 4 studs) =====
local cinta = F("Cinta", ATA)
P(cinta, "Banda", V(4, 0.6, 49), R(-10.5, -0.3, 37.5), C3(40, 42, 48), M.Rubber)
for _, x in ipairs({-12.75, -8.25}) do P(cinta, "Riel", V(0.5, 0.9, 49), R(x, -0.15, 37.5), C3(150, 155, 165), M.DiamondPlate) end
for _, z in ipairs({13, 62}) do P(cinta, "Rodillo", V(4.4, 1.1, 1.1), R(-10.5, -0.45, z) * CFrame.Angles(0, math.pi / 2, 0) * VERT, C3(90, 90, 100), M.Metal, Enum.PartType.Cylinder) end
-- flechas amarillas sobre la banda (el Director las mueve hacia atrás)
for k = 0, 11 do
	local m = Instance.new("Model") m.Name = "Flecha" .. k m.Parent = CINTA
	local z = 15 + k * 4
	local a = P(m, "A", V(0.3, 0.06, 1.6), R(-11.05, 0.03, z) * CFrame.Angles(0, math.rad(-35), 0), C3(255, 210, 40), M.Neon)
	local b = P(m, "B", V(0.3, 0.06, 1.6), R(-9.95, 0.03, z) * CFrame.Angles(0, math.rad(35), 0), C3(255, 210, 40), M.Neon)
	a.CanCollide = false b.CanCollide = false m.PrimaryPart = a
end
-- ===== meta: arco FINISH, silla de playa, sombrilla, mesita con jugo =====
for _, x in ipairs({-5, 5}) do
	for k = 0, 3 do P(DEC, "ArcoPilar", V(1.2, 2, 1.2), R(x, 1 + k * 2, 64.5), (k % 2 == 0) and C3(25, 25, 30) or C3(245, 245, 245)) end
end
local arco = P(DEC, "ArcoViga", V(11.2, 1.8, 1.2), R(0, 8.9, 64.5), C3(30, 25, 60))
texto(arco, Enum.NormalId.Front, "FINISH", C3(255, 215, 40), C3(30, 25, 60))
local silla = F("Silla", DEC)
local SB = R(6.5, 0, 73) * CFrame.Angles(0, math.rad(200), 0)
for _, x in ipairs({-0.9, 0.9}) do
	P(silla, "Pata", V(0.18, 1.1, 0.18), SB * CF(x, 0.55, -0.9), C3(240, 240, 240), M.Metal)
	P(silla, "Pata", V(0.18, 1.1, 0.18), SB * CF(x, 0.55, 0.9), C3(240, 240, 240), M.Metal)
	P(silla, "Brazo", V(0.18, 0.15, 1.8), SB * CF(x, 1.6, -0.1), C3(240, 240, 240), M.Metal)
end
for k = 0, 4 do P(silla, "Lona", V(1.8, 0.1, 0.42), SB * CF(0, 1.1, -0.9 + k * 0.42), (k % 2 == 0) and C3(60, 170, 230) or C3(250, 250, 250), M.Fabric) end
for k = 0, 4 do P(silla, "Respaldo", V(1.8, 0.42, 0.1), SB * CF(0, 1.3 + k * 0.4, 1.15) * CFrame.Angles(math.rad(-20), 0, 0) * CF(0, 0, 0.15 * k), (k % 2 == 0) and C3(60, 170, 230) or C3(250, 250, 250), M.Fabric) end
P(DEC, "Sombrilla", V(0.2, 7, 0.2), R(9, 3.5, 74.5), C3(240, 240, 240), M.Metal)
for k = 0, 7 do P(DEC, "Gajo", V(0.15, 2.8, 1.6), R(9, 7, 74.5) * CFrame.Angles(0, k * math.pi / 4, 0) * CF(0, -0.4, -1.3) * CFrame.Angles(math.rad(60), 0, 0), (k % 2 == 0) and C3(255, 90, 90) or C3(255, 250, 240), M.Fabric) end
P(DEC, "Mesita", V(1.4, 0.2, 1.4), R(4.2, 1.2, 74.4), C3(250, 250, 250), M.SmoothPlastic, Enum.PartType.Cylinder).CFrame = R(4.2, 1.2, 74.4) * VERT
P(DEC, "MesitaPata", V(0.2, 1.2, 0.2), R(4.2, 0.6, 74.4), C3(200, 200, 205), M.Metal)
-- macetas y faroles para que no se vea vacío
for _, q in ipairs({{-12, -6}, {12, -6.5}, {-12, 76}, {12.5, 77}}) do
	P(DEC, "Maceta", V(3.4, 1.8, 3.4), R(q[1], 0.9, q[2]), C3(200, 120, 70), M.Brick)
	P(DEC, "Copa", V(3.6, 3.6, 3.6), R(q[1], 3.4, q[2]), C3(80, 170, 70), M.LeafyGrass, Enum.PartType.Ball)
end
for _, q in ipairs({{-13.5, 3}, {-13.5, 66}, {13.5, 66}}) do
	P(DEC, "Farol", V(0.4, 6, 0.4), R(q[1], 3, q[2]), C3(40, 40, 50), M.Metal)
	local f = P(DEC, "Luz", V(1.1, 1.1, 1.1), R(q[1], 6.3, q[2]), C3(255, 240, 200), M.Neon, Enum.PartType.Ball)
	local l = Instance.new("PointLight") l.Range = 12 l.Brightness = 1 l.Parent = f
end
-- globos flotantes de fondo (vida en el cielo)
for k, q in ipairs({{-22, 10, 30}, {24, 14, 46}, {-20, 16, 70}, {26, 9, 12}}) do
	P(DEC, "Globo", V(3, 3.6, 3), R(q[1], q[2], q[3]), ({C3(255, 80, 200), C3(80, 200, 255), C3(255, 220, 40), C3(120, 230, 120)})[k], M.SmoothPlastic, Enum.PartType.Ball).CanCollide = false
end

-- ===== camión rojo en el pueblo (flashback) =====
local CR = Instance.new("Model") CR.Name = "CamionRojo" CR.Parent = workspace
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {workspace.Terrain}
local hit = workspace:Raycast(V(8, 80, 100), V(0, -160, 0), rp)
local gy = hit and hit.Position.Y or 0
local T = CF(8, gy, 100) * CFrame.Angles(0, math.rad(90), 0)
local ROJO = C3(205, 35, 40)
P(CR, "Caja", V(7, 5, 4.6), T * CF(1.5, 3.4, 0), C3(235, 235, 235))
P(CR, "Chasis", V(11, 0.8, 4.4), T * CF(0, 1.3, 0), C3(40, 40, 45), M.Metal)
P(CR, "Cabina", V(3.4, 3.4, 4.4), T * CF(-4, 3.3, 0), ROJO)
P(CR, "Capo", V(1.8, 1.8, 4.2), T * CF(-6.4, 2.5, 0), ROJO)
local vid = P(CR, "Parabrisas", V(0.2, 1.6, 3.8), T * CF(-5.71, 4.1, 0), C3(150, 200, 230), M.Glass) vid.Transparency = 0.3
P(CR, "Franja", V(7.05, 0.5, 4.65), T * CF(1.5, 2.6, 0), ROJO)
for _, x in ipairs({-5.2, 1, 3.8}) do for _, z in ipairs({-2.2, 2.2}) do
	P(CR, "Rueda", V(0.9, 2, 2), T * CF(x, 1, z) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0), C3(30, 30, 30), M.Rubber, Enum.PartType.Cylinder).CFrame = T * CF(x, 1, z) * CFrame.Angles(0, math.pi / 2, 0)
end end
for _, z in ipairs({-1.6, 1.6}) do P(CR, "Faro", V(0.15, 0.5, 0.7), T * CF(-7.32, 2.6, z), C3(255, 245, 200), M.Neon) end
P(CR, "Escalon", V(1.2, 0.25, 0.8), T * CF(-4, 0.9, 2.55), C3(120, 120, 128), M.DiamondPlate)
for _, d in ipairs(CR:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false end end
for _, d in ipairs(L:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false end end
local cam = workspace.CurrentCamera cam.CFrame = CFrame.lookAt(O + V(32, 24, -22), O + V(0, 0, 32))
print("OBBY OK partes=" .. #L:GetDescendants() .. " camionY=" .. string.format("%.2f", gy))
