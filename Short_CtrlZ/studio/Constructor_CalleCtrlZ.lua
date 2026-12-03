-- Constructor del set "Calle Ctrl+Z": calle de barrio cerrada (aislada), con casas, árboles y faroles clonados del Pueblo,
-- tres camiones (clones del CamionRojo), la tecla Ctrl+Z y el ramo. Todo en workspace.SetCtrlZ. Suelo local y = 0.
local V, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local O = V(0, 220, -500)
local function W(x, y, z) return O + V(x, y, z) end
local old = workspace:FindFirstChild("SetCtrlZ") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetCtrlZ" SET.Parent = workspace
local function part(nombre, size, cf, color, mat, padre, shape)
	local p = Instance.new("Part") p.Name = nombre p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.CanCollide = true
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = padre or SET return p
end
-- coloca un modelo para que su punto más bajo quede en y (local) y mirando hacia dir
local function asentar(m, pos, dir, y, conservar)
	if conservar then local r = m:GetPivot() m:PivotTo(CF(pos) * CFrame.Angles(0, math.atan2(dir.X, dir.Z), 0) * (r - r.Position))
	else m:PivotTo(CFrame.lookAt(pos, pos + dir)) end
	local bajo
	if m:IsA("BasePart") then bajo = m.Position.Y - m.Size.Y / 2 m.Anchored = true
	else local cf, sz = m:GetBoundingBox() bajo = cf.Position.Y - sz.Y / 2 end
	m:PivotTo(m:GetPivot() + V(0, (O.Y + y) - bajo, 0))
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end end
	return m
end
-- ===== suelo, calle, veredas =====
part("Suelo", V(320, 6, 320), CF(W(0, -3, 0)), C3(92, 148, 60), Enum.Material.Grass)
part("Calle", V(16, 0.3, 150), CF(W(0, 0, 5)), C3(68, 68, 74), Enum.Material.Asphalt)
for z = -66, 76, 8 do part("Raya", V(0.35, 0.04, 3.2), CF(W(0, 0.17, z)), C3(240, 220, 120), Enum.Material.SmoothPlastic) end
for _, sx in ipairs({1, -1}) do
	part("Vereda", V(5, 0.5, 150), CF(W(10.5 * sx, 0.15, 5)), C3(196, 192, 184), Enum.Material.Pavement)
	part("Bordillo", V(0.4, 0.56, 150), CF(W(8.2 * sx, 0.14, 5)), C3(160, 156, 150), Enum.Material.Concrete)
	for z = -67.5, 77.5, 5 do part("Junta", V(4.9, 0.02, 0.12), CF(W(10.5 * sx, 0.405, z)), C3(150, 146, 140), Enum.Material.SmoothPlastic) end
end
-- cierre de la calle (fondos): plaza de pasto + cerca
-- ===== casas =====
local P = workspace.Pueblo
local CASAS = {
	{"Casa3", 33, -38, -1}, {"Casa5", 33, -12, -1}, {"Casa7", 34, 14, -1}, {"Casa9", 33, 40, -1},
	{"Casa1", -33, -38, 1}, {"Casa2", -33, -12, 1}, {"Casa11", -34, 14, 1}, {"Casa13", -33, 40, 1},
}
local casas = Instance.new("Folder", SET) casas.Name = "Casas"
for _, c in ipairs(CASAS) do
	local src = P:FindFirstChild(c[1])
	if src then local m = src:Clone() m.Parent = casas asentar(m, W(c[2], 0, c[3]), V(c[4], 0, 0), 0) end
end
-- casas que cierran los dos extremos de la calle
for _, c in ipairs({{"Casa4", 0, -84, 1}, {"Casa6", 0, 94, -1}, {"Casa8", -24, -82, 1}, {"Casa10", 24, -82, 1}, {"Casa12", -24, 92, -1}, {"Casa14", 24, 92, -1}}) do
	local src = P:FindFirstChild(c[1])
	if src then local m = src:Clone() m.Parent = casas asentar(m, W(c[2], 0, c[3]), V(0, 0, c[4]), 0) end
end
-- ===== árboles, faroles, flores =====
local D = P.Decorado
local function clonar(nombre, i)
	local lista = {} for _, x in ipairs(D:GetChildren()) do if x.Name == nombre then table.insert(lista, x) end end
	return lista[(i - 1) % #lista + 1]:Clone()
end
local deco = Instance.new("Folder", SET) deco.Name = "Deco"
local ARBOLES = {{18.5, 7}, {19, -26}, {18, 28}, {-19, -26}, {-18.5, 2}, {-19, 27}, {19, 54}, {-19, 54}, {19, -56}, {-19, -56},
	{46, -24}, {47, 2}, {46, 28}, {-46, -24}, {-47, 2}, {-46, 28}, {12, -72}, {-12, -72}, {12, 80}, {-12, 80}, {50, -60}, {-50, 66}}
for i, a in ipairs(ARBOLES) do
	local m = clonar("Arbol", i) m.Name = (i == 1) and "ArbolGafas" or "Arbol" m.Parent = deco
	asentar(m, W(a[1], 0, a[2]), V(math.cos(i * 1.7), 0, math.sin(i * 1.7)), 0, true)
end
for i, z in ipairs({-52, -28, 30, 52, 70}) do
	for _, sx in ipairs({1, -1}) do
		local m = clonar("Farol", i) m.Parent = deco asentar(m, W(12.4 * sx, 0, z + (sx < 0 and 6 or 0)), V(-sx, 0, 0), 0.4, true)
	end
end
local rng = Random.new(11)
for i = 1, 36 do
	local sx = (i % 2 == 0) and 1 or -1
	local z = rng:NextNumber(-60, 70)
	if math.abs(z - 7) > 7 or sx < 0 then
		local m = clonar("Flor", i) m.Parent = deco asentar(m, W(sx * rng:NextNumber(14, 23), 0, z), V(rng:NextNumber(-1, 1), 0, 1), 0, true)
	end
end
-- ===== camiones =====
local cam = Instance.new("Folder", SET) cam.Name = "Camiones"
local function camion(nombre, pos, adelante)
	local m = workspace.CamionRojo:Clone() m.Name = nombre m.Parent = cam
	-- el frente del modelo es su -X local y el escalón está en su +Z local
	m:PivotTo(CFrame.fromMatrix(pos, -adelante, V(0, 1, 0)))
	local cf, sz = m:GetBoundingBox() local bajo = cf.Position.Y - sz.Y / 2
	m:PivotTo(m:GetPivot() + V(0, (O.Y + 0.15) - bajo, 0))
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false end end
	return m
end
camion("CamionA", W(4.6, 0, 0), V(0, 0, 1))      -- el de Leo (parado junto a la vereda)
camion("CamionB", W(4.6, 0, 30), V(0, 0, 1))     -- se va en el intento 2 y se queda ahí
camion("CamionC", W(-4.6, 0, -20), V(0, 0, -1))  -- aparece después del montaje
-- ===== tecla Ctrl+Z =====
local function tecla(nombre)
	local m = Instance.new("Model") m.Name = nombre
	local base = part("Base", V(1.8, 0.45, 1.8), CF(0, 0.225, 0), C3(44, 44, 52), Enum.Material.SmoothPlastic, m)
	local aro = part("Aro", V(1.86, 0.1, 1.86), CF(0, 0.08, 0), C3(0, 230, 255), Enum.Material.Neon, m)
	local tapa = part("Tapa", V(1.5, 0.5, 1.5), CF(0, 0.7, 0), C3(244, 244, 248), Enum.Material.SmoothPlastic, m)
	for _, p in ipairs({base, aro, tapa}) do p.CanCollide = false end
	local luz = Instance.new("PointLight", tapa) luz.Color = C3(0, 220, 255) luz.Range = 7 luz.Brightness = 1.6
	for _, cara in ipairs({Enum.NormalId.Top, Enum.NormalId.Front}) do
		local g = Instance.new("SurfaceGui") g.Name = "Gui" .. cara.Name g.Face = cara g.PixelsPerStud = 120 g.LightInfluence = 0.2 g.Parent = tapa
		local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, cara == Enum.NormalId.Top and 0.6 or 1) t.Position = UDim2.fromScale(0, cara == Enum.NormalId.Top and 0.2 or 0)
		t.BackgroundTransparency = 1 t.Font = Enum.Font.FredokaOne t.TextScaled = true t.Text = "Ctrl+Z" t.TextColor3 = C3(30, 30, 40) t.Parent = g
		if cara == Enum.NormalId.Top then
			local s = Instance.new("TextLabel") s.Size = UDim2.fromScale(0.6, 0.22) s.Position = UDim2.fromScale(0.2, 0.74) s.BackgroundTransparency = 1
			s.Font = Enum.Font.GothamBold s.TextScaled = true s.Text = "↶ UNDO" s.TextColor3 = C3(0, 160, 200) s.Parent = g
			-- grietas (se muestran poco a poco)
			local G = {{0.15, 0.1, 0.55, 30}, {0.5, 0.35, 0.5, -55}, {0.25, 0.6, 0.6, 15}, {0.6, 0.05, 0.45, 80}, {0.05, 0.4, 0.7, -20}, {0.4, 0.75, 0.55, 60}}
			for i, gr in ipairs(G) do
				local f = Instance.new("Frame") f.Name = "Grieta" .. i f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = UDim2.fromScale(gr[1] + gr[3] / 2 * math.cos(math.rad(gr[4])), gr[2] + 0.1) f.Size = UDim2.fromScale(gr[3], 0.022)
				f.Rotation = gr[4] f.BackgroundColor3 = C3(40, 40, 50) f.BorderSizePixel = 0 f.Visible = false f.Parent = g
			end
		end
	end
	m.PrimaryPart = base
	return m
end
local props = Instance.new("Folder", SET) props.Name = "Props"
local k = tecla("TeclaCtrlZ") k.Parent = props k:PivotTo(CF(W(11.6, 0.4, -1.4)))
-- ===== ramo de flores =====
local r = Instance.new("Model") r.Name = "Ramo" r.Parent = props
local papel = part("Papel", V(1.3, 0.55, 0.55), CF(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), C3(255, 170, 200), Enum.Material.SmoothPlastic, r, Enum.PartType.Cylinder)
for i, c in ipairs({C3(230, 40, 60), C3(255, 210, 40), C3(255, 255, 255), C3(230, 40, 60), C3(200, 90, 255)}) do
	local a = (i / 5) * math.pi * 2
	part("Flor" .. i, V(0.42, 0.42, 0.42), CF(0.22 * math.cos(a), 0.78 + 0.08 * (i % 2), 0.22 * math.sin(a)), c, Enum.Material.SmoothPlastic, r, Enum.PartType.Ball)
end
for _, p in ipairs(r:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
r.PrimaryPart = papel r:PivotTo(CF(W(0, -40, 0)))
-- ===== charco =====
local ch = part("Charco", V(0.05, 6.5, 6.5), CF(W(5.0, 0.165, -1.0)) * CFrame.Angles(0, 0, math.rad(90)), C3(92, 66, 40), Enum.Material.Mud, props, Enum.PartType.Cylinder)
ch.CanCollide = false
print("SET OK", #casas:GetChildren(), "casas", #deco:GetChildren(), "deco")
