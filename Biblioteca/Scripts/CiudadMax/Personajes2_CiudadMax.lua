-- Personajes extra de CiudadMax: Profesora (escuela), GuardiaMetro y Heladero. Requiere el lugar con Workspace.Personajes.
-- Cuerpo articulado de la serie (referencia: Biblioteca\Modelos\referencia_cuerpo_articulado.png)
-- Rig R15 con piezas redondeadas (CSG): cabeza cúbica redondeada, codos, rodillas, cinturón, puños y pies con punta redonda.
-- Cada personaje puede variar el grosor (g = brazos/piernas, gz = profundidad del torso/panza).
-- Pegar en la barra de comandos y Ejecutar. Deja Max, Leo y Noob en ServerStorage.Reparto y una vitrina en el workspace.
local V = Vector3.new local C3 = Color3.fromRGB local CF = CFrame.new
local SS = game:GetService("ServerStorage") local Players = game:GetService("Players")
local SM = Enum.SurfaceType.Smooth local CY = Enum.PartType.Cylinder local FAB = Enum.Material.Fabric
local TMP = workspace:FindFirstChild("_tmpCSG") or Instance.new("Folder", workspace) TMP.Name = "_tmpCSG"
local CACHE = SS:FindFirstChild("CacheCSG") or Instance.new("Folder", SS) CACHE.Name = "CacheCSG"
local VERT = CFrame.Angles(0, 0, math.pi / 2)

local function prim(s, cf, shape)
	local p = Instance.new("Part") p.Size = s p.CFrame = cf p.Anchored = true p.TopSurface = SM p.BottomSurface = SM
	if shape then p.Shape = shape end p.Parent = TMP return p
end
-- caja con todas las aristas redondeadas (radio r), centrada en el origen
local function cajaR(s, r)
	local key = string.format("%.2f_%.2f_%.2f_%.2f", s.X, s.Y, s.Z, r)
	local c = CACHE:FindFirstChild(key) if c then return c:Clone() end
	r = math.min(r, s.X / 2 - 0.02, s.Y / 2 - 0.02, s.Z / 2 - 0.02)
	local a, b, cz = s.X / 2 - r, s.Y / 2 - r, s.Z / 2 - r
	local base = prim(V(s.X, math.max(0.05, s.Y - 2 * r), math.max(0.05, s.Z - 2 * r)), CF())
	local o = {prim(V(math.max(0.05, s.X - 2 * r), s.Y, math.max(0.05, s.Z - 2 * r)), CF()), prim(V(math.max(0.05, s.X - 2 * r), math.max(0.05, s.Y - 2 * r), s.Z), CF())}
	for _, i in ipairs({-1, 1}) do for _, j in ipairs({-1, 1}) do
		table.insert(o, prim(V(math.max(0.05, 2 * a), 2 * r, 2 * r), CF(0, i * b, j * cz), CY))
		table.insert(o, prim(V(math.max(0.05, 2 * b), 2 * r, 2 * r), CF(i * a, 0, j * cz) * VERT, CY))
		table.insert(o, prim(V(math.max(0.05, 2 * cz), 2 * r, 2 * r), CF(i * a, j * b, 0) * CFrame.Angles(0, math.pi / 2, 0), CY))
		for _, k in ipairs({-1, 1}) do table.insert(o, prim(V(2 * r, 2 * r, 2 * r), CF(i * a, j * b, k * cz), Enum.PartType.Ball)) end
	end end
	local ok, u = pcall(function() return base:UnionAsync(o) end)
	for _, p in ipairs(o) do p:Destroy() end base:Destroy()
	if not ok then warn("CSG falló " .. key .. ": " .. tostring(u)) local p = prim(s, CF()) p.Parent = nil return p end
	u.UsePartColor = true u.RenderFidelity = Enum.RenderFidelity.Precise u.CollisionFidelity = Enum.CollisionFidelity.Box
	u.Name = key u.Parent = CACHE
	return u:Clone()
end

local function pegar(m, parte, nombre, obj, off, col, mat)
	local b = m[parte]
	obj.Name = nombre obj.Anchored = true obj.CanCollide = false obj.CanQuery = false obj.CanTouch = false obj.Massless = true obj.CastShadow = true
	obj.Color = col obj.Material = mat or Enum.Material.SmoothPlastic
	obj.CFrame = b.CFrame * (off or CF()) obj.Parent = m
	local w = Instance.new("WeldConstraint") w.Part0 = b w.Part1 = obj w.Parent = obj
	return obj
end
local function R(m, parte, nombre, s, r, off, col, mat) return pegar(m, parte, nombre, cajaR(s, r), off, col, mat) end
local function P(m, parte, nombre, s, off, col, mat, shape)
	local p = Instance.new("Part") p.Size = s p.TopSurface = SM p.BottomSurface = SM if shape then p.Shape = shape end
	return pegar(m, parte, nombre, p, off, col, mat)
end

-- ===== cuerpo base =====
-- o = {g, gz, cabeza (escala), piel, torso, cinturon, brazoSup, brazoInf, puno, piernaSup, piernaInf, pie}
local function cuerpo(nombre, o)
	local m = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	m.Name = nombre
	m:PivotTo(CF(0, 300, 0))
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Transparency = 1 d.CanCollide = false d.Anchored = true d.CastShadow = false
		elseif d:IsA("Decal") or d:IsA("Accessory") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then d:Destroy() end
	end
	local g, gz = o.g or 1, o.gz or 1
	local UT, LT, H = m.UpperTorso, m.LowerTorso, m.Head
	-- cabeza: cúbica redondeada, un poco más alta que ancha (como la referencia)
	local HS = V(1.42, 1.5, 1.36) * (o.cabeza or 1)
	local cuello = 0.14
	-- el rig usa AnimationConstraint: la articulación del cuello la definen los attachments
	H.Size = HS H.Color = o.piel
	local a1, a0 = H.NeckRigAttachment, UT.NeckRigAttachment
	a1.Position = V(0, -(HS.Y / 2 + cuello), 0)
	H.CFrame = UT.CFrame * a0.CFrame * a1.CFrame:Inverse()
	local neck = H:FindFirstChild("Neck") if neck and neck:IsA("Motor6D") then neck.C1 = a1.CFrame end
	R(m, "Head", "V_Cabeza", HS, 0.3, CF(), o.piel)
	-- torso y cinturón
	local tx = 1.96 -- el grosor se nota en la profundidad (gz), la panza y las piernas; el ancho fijo evita huecos con los brazos
	local D = 1.04 * gz
	R(m, "UpperTorso", "V_Torso", V(tx, UT.Size.Y, D), 0.22, CF(), o.torso)
	if gz > 1.05 then R(m, "UpperTorso", "V_Panza", V(tx * 0.8, UT.Size.Y * 0.55, D + 0.12), 0.25, CF(0, -0.32, -0.05), o.torso) end
	R(m, "LowerTorso", "V_Cinturon", V(tx + 0.02, LT.Size.Y + 0.04, D + 0.04), 0.12, CF(), o.cinturon)
	-- brazos: superior, antebrazo (codo visible) y puño
	for _, l in ipairs({"Left", "Right"}) do
		local ua, la, hd = m[l .. "UpperArm"], m[l .. "LowerArm"], m[l .. "Hand"]
		local w = math.min(0.96, 0.92 * g)
		R(m, l .. "UpperArm", "V_BrazoSup", V(w, ua.Size.Y - 0.02, w), 0.24, CF(), o.brazoSup)
		R(m, l .. "LowerArm", "V_Antebrazo", V(w * 0.94, la.Size.Y - 0.04, w * 0.94), 0.24, CF(), o.brazoInf)
		R(m, l .. "Hand", "V_Puno", V(w * 0.96, 0.66, w * 0.96), 0.27, CF(0, -0.16, 0), o.puno or o.piel)
		local ul, ll, ft = m[l .. "UpperLeg"], m[l .. "LowerLeg"], m[l .. "Foot"]
		local wl = math.min(0.98, 0.98 * g)
		R(m, l .. "UpperLeg", "V_Muslo", V(wl, ul.Size.Y - 0.02, 1.0 * math.max(g, 0.9)), 0.14, CF(), o.piernaSup)
		R(m, l .. "LowerLeg", "V_Pierna", V(wl, ll.Size.Y - 0.04, 1.0 * math.max(g, 0.9)), 0.14, CF(), o.piernaInf)
		R(m, l .. "Foot", "V_Pie", V(wl + 0.02, 0.44, 1.28), 0.2, CF(0, ft.Size.Y / 2 * 0 + 0.07, -0.13), o.pie)
	end
	return m, HS, D, tx
end

local Caras = {}
do
	local OSC = Color3.fromRGB(35, 25, 25)
	local function f(parent, name, pos, size, color, round)
		local x = Instance.new("Frame") x.Name = name x.AnchorPoint = Vector2.new(0.5, 0.5) x.Position = pos x.Size = size
		x.BackgroundColor3 = color x.BorderSizePixel = 0 x.Parent = parent
		if round then local c = Instance.new("UICorner") c.CornerRadius = UDim.new(round, 0) c.Parent = x end
		return x
	end
	function Caras.crear(m)
		local head = m.Head
		local viejo = m:FindFirstChild("CaraPlano") if viejo then viejo:Destroy() end
		local w = head.Size.Y * 0.95
		local plano = Instance.new("Part") plano.Name = "CaraPlano" plano.Size = V(w, w, 0.05) plano.Transparency = 1
		plano.CanCollide = false plano.CanQuery = false plano.CanTouch = false plano.Massless = true plano.Anchored = true plano.CastShadow = false
		plano.CFrame = head.CFrame * CF(0, 0, -(head.Size.Z / 2 + 0.03)) plano.Parent = m
		local wc = Instance.new("WeldConstraint") wc.Part0 = head wc.Part1 = plano wc.Parent = plano
		local sg = Instance.new("SurfaceGui") sg.Name = "Cara" sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(200, 200) sg.LightInfluence = 1 sg.Parent = plano
		local R0 = Instance.new("Frame") R0.Name = "R" R0.Size = UDim2.fromScale(1, 1) R0.BackgroundTransparency = 1 R0.Parent = sg
		f(R0, "OjoI", UDim2.fromScale(0.33, 0.42), UDim2.fromScale(0.12, 0.2), OSC, 0.5)
		f(R0, "OjoD", UDim2.fromScale(0.67, 0.42), UDim2.fromScale(0.12, 0.2), OSC, 0.5)
		f(R0, "BrilloI", UDim2.fromScale(0.35, 0.36), UDim2.fromScale(0.04, 0.06), Color3.new(1, 1, 1), 0.5)
		f(R0, "BrilloD", UDim2.fromScale(0.69, 0.36), UDim2.fromScale(0.04, 0.06), Color3.new(1, 1, 1), 0.5)
		f(R0, "CejaI", UDim2.fromScale(0.33, 0.2), UDim2.fromScale(0.18, 0.05), OSC, 0.5)
		f(R0, "CejaD", UDim2.fromScale(0.67, 0.2), UDim2.fromScale(0.18, 0.05), OSC, 0.5)
		local boca = f(R0, "Boca", UDim2.fromScale(0.5, 0.72), UDim2.fromScale(0.36, 0.2), OSC, 0.5)
		f(boca, "Tapa", UDim2.fromScale(0.5, 0.18), UDim2.fromScale(1.2, 0.66), head.Color, nil)
		m:SetAttribute("Expr", "feliz")
	end
end

local function texto(parte, cara, t, col)
	local sg = Instance.new("SurfaceGui") sg.Face = cara sg.CanvasSize = Vector2.new(200, 60) sg.Parent = parte
	local tl = Instance.new("TextLabel") tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = 1 tl.Text = t
	tl.Font = Enum.Font.FredokaOne tl.TextScaled = true tl.TextColor3 = col tl.Parent = sg
end
local METAL = Enum.Material.Metal
local NEG, BLA = C3(25, 25, 28), C3(245, 245, 240)
local function ejes(m, HS, D) return HS.Y / 2, HS.Z / 2, -(D / 2), m.UpperTorso.Size.Y / 2 end
local function peloCorto(m, HS, col) local hy = HS.Y / 2 R(m, "Head", "Pelo", V(HS.X + 0.06, 0.38, HS.Z + 0.06), 0.15, CF(0, hy - 0.14, 0), col) end
local function peloLargo(m, HS, col)
	local hy, hz = HS.Y / 2, HS.Z / 2
	peloCorto(m, HS, col)
	R(m, "Head", "PeloNuca", V(HS.X + 0.08, 1.5, 0.3), 0.12, CF(0, -0.05, hz + 0.02), col)
	for _, x in ipairs({-1, 1}) do R(m, "Head", "PeloLado", V(0.18, 1.0, HS.Z * 0.7), 0.08, CF(x * (HS.X / 2 + 0.06), 0.15, 0.2), col) end
end
local function gorra(m, HS, col, col2)
	local hy, hz = HS.Y / 2, HS.Z / 2
	R(m, "Head", "Gorra", V(HS.X + 0.1, 0.5, HS.Z + 0.1), 0.2, CF(0, hy + 0.05, 0), col, FAB)
	P(m, "Head", "Visera", V(1.15, 0.08, 0.7), CF(0, hy - 0.12, -hz - 0.3) * CFrame.Angles(math.rad(6), 0, 0), col2 or col, FAB)
end
local function delantal(m, D, col, g)
	local fz, top = -(D / 2), m.UpperTorso.Size.Y / 2
	P(m, "UpperTorso", "Delantal", V(1.3, 1.15, 0.05), CF(0, -0.2, fz - 0.03), col, FAB)
	for _, x in ipairs({-0.48, 0.48}) do P(m, "UpperTorso", "Tira", V(0.12, 0.5, 0.05), CF(x, top - 0.25, fz - 0.03), col, FAB) end
	P(m, "LowerTorso", "DelantalFalda", V(1.6, m.LowerTorso.Size.Y + 0.04, 0.05), CF(0, 0, fz - 0.06), col, FAB)
	local mz = 0.5 * math.max(g or 1, 0.9)
	for _, l in ipairs({"Left", "Right"}) do
		local ul = m[l .. "UpperLeg"]
		P(m, l .. "UpperLeg", "DelantalPierna", V(1.0, ul.Size.Y * 0.8, 0.05), CF(0, ul.Size.Y * 0.1, -mz - 0.06), col, FAB)
	end
end
local function zapatos(m, col)
	for _, l in ipairs({"Left", "Right"}) do R(m, l .. "Foot", "Suela", V(0.98, 0.12, 1.32), 0.05, CF(0, -0.09, -0.13), col) end
end

local personajes = {}
local function fin(m, quien)
	local hum = m:FindFirstChildOfClass("Humanoid") hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.AutomaticScalingEnabled = false
	local cf = m.Head.CFrame m.Head.Size = m.V_Cabeza.Size m.Head.CFrame = cf
	m:SetAttribute("Cuerpo", "articulado") m:SetAttribute("Rol", quien)
	Caras.crear(m)
	table.insert(personajes, m)
	return m
end

-- ===== PROFESORA (escuela) =====
do
	local PIEL, CARD, BLUSA, FALDA, PELO = C3(236, 190, 150), C3(150, 60, 70), C3(245, 240, 225), C3(60, 70, 100), C3(90, 50, 30)
	local m, HS, D = cuerpo("Profesora", {g = 0.9, gz = 1, piel = PIEL, torso = CARD, cinturon = FALDA, brazoSup = CARD, brazoInf = CARD, puno = PIEL, piernaSup = FALDA, piernaInf = PIEL, pie = C3(70, 40, 30)})
	local hy, hz, fz, top = ejes(m, HS, D)
	peloLargo(m, HS, PELO)
	R(m, "Head", "Mono", V(0.7, 0.6, 0.7), 0.28, CF(0, hy - 0.05, hz + 0.25), PELO)
	P(m, "Head", "LentesMarco", V(1.2, 0.06, 0.05), CF(0, 0.3, -hz - 0.08), C3(120, 40, 40))
	for _, x in ipairs({-0.3, 0.3}) do local l = P(m, "Head", "Lente", V(0.42, 0.3, 0.03), CF(x, 0.14, -hz - 0.08), C3(200, 230, 255)) l.Transparency = 0.6 end
	P(m, "UpperTorso", "Blusa", V(0.55, 1.2, 0.04), CF(0, 0.1, fz - 0.015), BLUSA)
	R(m, "UpperTorso", "Cuello", V(1.3, 0.2, D + 0.06), 0.08, CF(0, top - 0.02, 0), BLUSA)
	for _, y in ipairs({0.35, 0.0, -0.35}) do P(m, "UpperTorso", "Boton", V(0.12, 0.12, 0.05), CF(0.38, y, fz - 0.03), C3(240, 220, 120), nil, Enum.PartType.Ball) end
	local gaf = P(m, "UpperTorso", "Gafete", V(0.5, 0.26, 0.04), CF(-0.55, 0.35, fz - 0.03), BLA)
	texto(gaf, Enum.NormalId.Front, "PROFE", C3(150, 60, 70))
	for _, l in ipairs({"Left", "Right"}) do
		local ul = m[l .. "UpperLeg"]
		R(m, l .. "UpperLeg", "Falda", V(1.06, ul.Size.Y * 0.9, 1.1), 0.1, CF(0, 0.05, 0), FALDA)
	end
	zapatos(m, C3(50, 30, 22))
	fin(m, "Profesora")
end

-- ===== GUARDIA DEL METRO =====
do
	local PIEL, GRIS, AMA, PANT = C3(170, 115, 82), C3(90, 95, 105), C3(240, 220, 40), C3(40, 44, 52)
	local m, HS, D = cuerpo("GuardiaMetro", {g = 1.02, gz = 1.1, piel = PIEL, torso = GRIS, cinturon = NEG, brazoSup = GRIS, brazoInf = GRIS, puno = PIEL, piernaSup = PANT, piernaInf = PANT, pie = NEG})
	local hy, hz, fz, top = ejes(m, HS, D)
	peloCorto(m, HS, C3(25, 20, 18))
	gorra(m, HS, C3(30, 50, 90), NEG)
	P(m, "Head", "Escudo", V(0.4, 0.24, 0.05), CF(0, hy + 0.12, -(HS.Z + 0.1) / 2 - 0.03), AMA)
	P(m, "UpperTorso", "Chaleco", V(1.7, 1.25, 0.05), CF(0, -0.1, fz - 0.03), AMA)
	for _, y in ipairs({-0.05, -0.45}) do P(m, "UpperTorso", "Reflectivo", V(1.72, 0.12, 0.05), CF(0, y, fz - 0.06), C3(225, 230, 235), METAL) end
	local esp = P(m, "UpperTorso", "Espalda", V(1.6, 0.5, 0.05), CF(0, 0.25, -fz + 0.03), AMA, FAB)
	texto(esp, Enum.NormalId.Back, "METRO", NEG)
	local gaf = P(m, "UpperTorso", "Placa", V(0.46, 0.24, 0.04), CF(-0.5, 0.42, fz - 0.07), C3(30, 50, 90))
	texto(gaf, Enum.NormalId.Front, "METRO", AMA)
	P(m, "UpperTorso", "Radio", V(0.26, 0.42, 0.18), CF(0.62, 0.5, fz - 0.18), NEG)
	zapatos(m, C3(10, 10, 12))
	fin(m, "GuardiaMetro")
end

-- ===== HELADERO (kiosco de la playa) =====
do
	local PIEL, ROSA, ROSA2, BLAN = C3(225, 165, 120), C3(240, 120, 160), C3(250, 200, 220), C3(250, 250, 248)
	local m, HS, D = cuerpo("Heladero", {g = 1, gz = 1.15, piel = PIEL, torso = BLAN, cinturon = ROSA, brazoSup = BLAN, brazoInf = PIEL, piernaSup = C3(70, 120, 170), piernaInf = C3(70, 120, 170), pie = BLAN})
	local hy, hz, fz, top = ejes(m, HS, D)
	peloCorto(m, HS, C3(60, 38, 24))
	R(m, "Head", "Bigote", V(0.6, 0.13, 0.1), 0.05, CF(0, -0.12, -hz - 0.08), C3(60, 38, 24))
	R(m, "Head", "Gorro", V(HS.X + 0.06, 0.55, HS.Z + 0.06), 0.12, CF(0, hy + 0.12, 0), BLAN, FAB)
	for k = -1, 1 do P(m, "Head", "Raya", V(0.16, 0.56, HS.Z + 0.08), CF(k * 0.45, hy + 0.12, 0), ROSA, FAB) end
	for _, l in ipairs({"Left", "Right"}) do
		local ua = m[l .. "UpperArm"]
		R(m, l .. "UpperArm", "Manga", V(0.98, 0.24, 0.98), 0.1, CF(0, -ua.Size.Y / 2 + 0.12, 0), ROSA2)
	end
	delantal(m, D, ROSA, 1)
	local logo = P(m, "UpperTorso", "Logo", V(0.8, 0.3, 0.04), CF(0, -0.05, fz - 0.07), BLAN)
	texto(logo, Enum.NormalId.Front, "HELADOS", ROSA)
	zapatos(m, C3(200, 200, 205))
	fin(m, "Heladero")
end

-- ===== colocar solo estos =====
TMP:Destroy()
local SSr = SS:FindFirstChild("Reparto") or Instance.new("Folder", SS) SSr.Name = "Reparto"
local carpeta = workspace:FindFirstChild("Personajes") or Instance.new("Folder", workspace) carpeta.Name = "Personajes"
local params = RaycastParams.new() params.FilterType = Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances = {carpeta}
local ROL = {Profesora = {-126.5, -77.2, 180}, GuardiaMetro = {56, -46, 180}, Heladero = {-23.7, -206.5, 0}}
local log = {}
for _, m in ipairs(personajes) do
	for _, f in ipairs({SSr, carpeta}) do local v = f:FindFirstChild(m.Name) if v then v:Destroy() end end
	m.Parent = SSr
	local p = ROL[m.Name]
	local cf, s = m:GetBoundingBox()
	local alt = m.HumanoidRootPart.Position.Y - (cf.Position.Y - s.Y / 2)
	local r = workspace:Raycast(V(p[1], 7, p[2]), V(0, -12, 0), params)
	local y = r and r.Position.Y or 0.3
	local c = m:Clone() c:PivotTo(CF(p[1], y + alt, p[2]) * CFrame.Angles(0, math.rad(p[3]), 0)) c.Parent = carpeta
	table.insert(log, m.Name .. "@" .. string.format("%.2f", y) .. (r and (":" .. r.Instance.Name) or ""))
end
print("NPC2 OK " .. table.concat(log, " "))
