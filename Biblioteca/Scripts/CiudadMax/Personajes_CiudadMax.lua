-- Personajes de CiudadMax: Leo, Policía, Salvavidas, Barista, Cajera, Tendero y 12 vecinos de fondo.
-- Pegar en la barra de comandos con CiudadMax_Final_ConMax.rbxl abierto. Deja todo en Workspace.Personajes y copias en ServerStorage.Reparto.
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

-- ===== LEO (igual al del reparto) =====
-- ===== LEO (el confiado: chaqueta roja universitaria, gafas de sol, más delgado y alto) =====
local SK2, ROJO, BLANCO, JEAN, NEGRO = C3(176, 122, 86), C3(205, 38, 44), C3(245, 245, 240), C3(58, 88, 148), C3(25, 25, 28)
local leo, HS2, D2 = cuerpo("Leo", {g = 0.88, gz = 0.95, cabeza = 0.98, piel = SK2, torso = ROJO, cinturon = NEGRO, brazoSup = BLANCO, brazoInf = BLANCO, piernaSup = JEAN, piernaInf = JEAN, pie = ROJO})
local hy2, hz2, fz2 = HS2.Y / 2, HS2.Z / 2, -(D2 / 2)
R(leo, "Head", "Pelo", V(HS2.X + 0.06, 0.4, HS2.Z + 0.06), 0.15, CF(0, hy2 - 0.12, 0), NEGRO)
for k, q in ipairs({{-0.38, -12}, {0, 0}, {0.38, 12}}) do R(leo, "Head", "Punta" .. k, V(0.36, 0.42, 0.5), 0.1, CF(q[1], hy2 + 0.12, -0.15) * CFrame.Angles(math.rad(-20), 0, math.rad(q[2])), NEGRO) end
-- gafas de sol (a la altura de los ojos, sobre la cara)
P(leo, "Head", "GafasMarco", V(1.28, 0.08, 0.05), CF(0, 0.26, -hz2 - 0.04), NEGRO)
for _, x in ipairs({-0.3, 0.3}) do local l = R(leo, "Head", "Lente", V(0.46, 0.32, 0.06), 0.08, CF(x, 0.12, -hz2 - 0.045), C3(20, 22, 30)) l.Reflectance = 0.35 end
P(leo, "Head", "Puente", V(0.16, 0.06, 0.05), CF(0, 0.2, -hz2 - 0.045), NEGRO)
-- chaqueta: cuello blanco, franjas, parche "L"
local top2 = leo.UpperTorso.Size.Y / 2
R(leo, "UpperTorso", "CuelloBlanco", V(1.3, 0.2, D2 + 0.06), 0.08, CF(0, top2 - 0.02, 0), BLANCO)
P(leo, "UpperTorso", "Camiseta", V(0.5, 0.5, 0.04), CF(0, top2 - 0.33, fz2 - 0.015), BLANCO)
R(leo, "UpperTorso", "FranjaBaja", V(leo.V_Torso.Size.X + 0.03, 0.16, D2 + 0.04), 0.06, CF(0, -top2 + 0.1, 0), BLANCO)
local parche = P(leo, "UpperTorso", "Parche", V(0.5, 0.5, 0.05), CF(-0.5, 0.2, fz2 - 0.03), BLANCO)
local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(100, 100) sg.Parent = parche
local tl = Instance.new("TextLabel") tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = 1 tl.Text = "L" tl.Font = Enum.Font.FredokaOne tl.TextScaled = true tl.TextColor3 = ROJO tl.Parent = sg
for _, l in ipairs({"Left", "Right"}) do
	local la = leo[l .. "LowerArm"]
	R(leo, l .. "LowerArm", "PunoRojo", V(0.86, 0.2, 0.86), 0.08, CF(0, -la.Size.Y / 2 + 0.1, 0), ROJO)
	R(leo, l .. "Foot", "Suela", V(0.9, 0.14, 1.32), 0.05, CF(0, -0.08, -0.13), BLANCO)
	R(leo, l .. "LowerLeg", "Doblez", V(0.9, 0.16, 0.92), 0.05, CF(0, -leo[l .. "LowerLeg"].Size.Y / 2 + 0.12, 0), C3(80, 112, 170))
end

leo:ScaleTo(1.04)
fin(leo, "Leo")

-- ===== POLICÍA =====
do
	local PIEL, AZ, AZ2, CEL, DOR = C3(198, 140, 100), C3(28, 40, 78), C3(18, 26, 52), C3(150, 190, 230), C3(232, 182, 62)
	local m, HS, D = cuerpo("Policia", {g = 1, gz = 1.05, piel = PIEL, torso = AZ, cinturon = NEG, brazoSup = AZ, brazoInf = AZ, piernaSup = AZ2, piernaInf = AZ2, pie = NEG})
	local hy, hz, fz, top = ejes(m, HS, D)
	peloCorto(m, HS, C3(30, 24, 20))
	R(m, "Head", "GorraCopa", V(1.56, 0.5, 1.56), 0.18, CF(0, hy + 0.2, 0.04), AZ, FAB)
	R(m, "Head", "GorraBanda", V(1.58, 0.18, 1.58), 0.08, CF(0, hy + 0.02, 0.04), NEG)
	P(m, "Head", "GorraVisera", V(1.15, 0.08, 0.62), CF(0, hy - 0.04, -hz - 0.14) * CFrame.Angles(math.rad(10), 0, 0), NEG)
	P(m, "Head", "Escudo", V(0.34, 0.3, 0.05), CF(0, hy + 0.22, 0.04 - 0.78 - 0.02), DOR, METAL)
	R(m, "UpperTorso", "Cuello", V(1.3, 0.2, D + 0.06), 0.08, CF(0, top - 0.02, 0), CEL)
	P(m, "UpperTorso", "Corbata", V(0.18, 0.75, 0.05), CF(0, 0.02, fz - 0.03), NEG)
	for _, x in ipairs({-0.55, 0.55}) do P(m, "UpperTorso", "Bolsillo", V(0.5, 0.38, 0.05), CF(x, 0.05, fz - 0.03), AZ2) end
	P(m, "UpperTorso", "Placa", V(0.3, 0.36, 0.05), CF(-0.55, 0.42, fz - 0.06), DOR, METAL)
	P(m, "UpperTorso", "Radio", V(0.26, 0.42, 0.18), CF(0.66, 0.48, fz - 0.15), NEG)
	P(m, "UpperTorso", "Antena", V(0.05, 0.3, 0.05), CF(0.72, 0.84, fz - 0.15), NEG)
	local esp = P(m, "UpperTorso", "Espalda", V(1.5, 0.42, 0.05), CF(0, 0.3, -fz + 0.03), AZ)
	texto(esp, Enum.NormalId.Back, "POLICÍA", BLA)
	for _, x in ipairs({-0.78, 0.78}) do P(m, "LowerTorso", "Funda", V(0.3, 0.34, 0.26), CF(x, -0.05, fz - 0.1), NEG) end
	P(m, "LowerTorso", "Hebilla", V(0.34, 0.24, 0.05), CF(0, 0, fz - 0.05), C3(200, 200, 205), METAL)
	for _, l in ipairs({"Left", "Right"}) do
		local s = (l == "Left") and -1 or 1
		P(m, l .. "UpperArm", "ParcheHombro", V(0.05, 0.42, 0.42), CF(s * 0.5, 0.25, 0), CEL)
		local ll = m[l .. "LowerLeg"]
		R(m, l .. "LowerLeg", "BotaCana", V(1.04, 0.55, 1.04), 0.12, CF(0, -ll.Size.Y / 2 + 0.27, 0), NEG)
	end
	zapatos(m, C3(10, 10, 12))
	fin(m, "Policia")
end

-- ===== SALVAVIDAS =====
do
	local PIEL, RJ, AM, RUB = C3(214, 150, 104), C3(220, 40, 40), C3(250, 210, 50), C3(232, 198, 110)
	local m, HS, D = cuerpo("Salvavidas", {g = 1, gz = 0.98, piel = PIEL, torso = RJ, cinturon = RJ, brazoSup = PIEL, brazoInf = PIEL, piernaSup = RJ, piernaInf = PIEL, pie = PIEL})
	local hy, hz, fz, top = ejes(m, HS, D)
	peloCorto(m, HS, RUB)
	for k, x in ipairs({-0.35, 0.05, 0.4}) do R(m, "Head", "Mechon" .. k, V(0.4, 0.3, 0.5), 0.1, CF(x, hy + 0.08, -0.1) * CFrame.Angles(math.rad(-15), 0, math.rad(x * 25)), RUB) end
	R(m, "Head", "Visera", V(HS.X + 0.1, 0.16, HS.Z + 0.1), 0.06, CF(0, hy - 0.2, 0), BLA)
	P(m, "Head", "ViseraAla", V(1.2, 0.07, 0.62), CF(0, hy - 0.22, -hz - 0.3) * CFrame.Angles(math.rad(8), 0, 0), BLA)
	P(m, "UpperTorso", "CruzH", V(0.46, 0.15, 0.05), CF(-0.5, 0.3, fz - 0.03), BLA)
	P(m, "UpperTorso", "CruzV", V(0.15, 0.46, 0.05), CF(-0.5, 0.3, fz - 0.035), BLA)
	for _, s in ipairs({-1, 1}) do P(m, "UpperTorso", "Cordon", V(0.05, 0.75, 0.04), CF(s * 0.16, top - 0.4, fz - 0.03) * CFrame.Angles(0, 0, math.rad(-s * 18)), NEG) end
	P(m, "UpperTorso", "Silbato", V(0.24, 0.16, 0.3), CF(0.1, top - 0.86, fz - 0.12), AM)
	local esp = P(m, "UpperTorso", "Espalda", V(1.6, 0.4, 0.05), CF(0, 0.58, -fz + 0.03), RJ)
	texto(esp, Enum.NormalId.Back, "SALVAVIDAS", BLA)
	P(m, "UpperTorso", "Flotador", V(0.42, 2.3, 0.3), CF(0, -0.1, -fz + 0.25) * CFrame.Angles(0, 0, math.rad(35)), C3(255, 120, 30))
	for _, l in ipairs({"Left", "Right"}) do
		local s = (l == "Left") and -1 or 1
		local ul = m[l .. "UpperLeg"]
		P(m, l .. "UpperLeg", "FranjaShort", V(0.05, ul.Size.Y * 0.8, 0.22), CF(s * 0.51, 0, 0), BLA)
		R(m, l .. "Foot", "Sandalia", V(1.0, 0.12, 1.32), 0.05, CF(0, -0.09, -0.13), C3(30, 90, 170))
		P(m, l .. "Foot", "Tira", V(0.9, 0.1, 0.14), CF(0, 0.12, -0.45), C3(30, 90, 170))
	end
	fin(m, "Salvavidas")
end

-- ===== BARISTA (café) =====
do
	local PIEL, VD, CAFE = C3(240, 196, 160), C3(30, 90, 60), C3(110, 62, 34)
	local m, HS, D = cuerpo("Barista", {g = 0.9, gz = 0.95, piel = PIEL, torso = BLA, cinturon = NEG, brazoSup = BLA, brazoInf = PIEL, piernaSup = NEG, piernaInf = NEG, pie = NEG})
	local hy, hz, fz, top = ejes(m, HS, D)
	peloLargo(m, HS, CAFE)
	R(m, "Head", "Mono", V(0.62, 0.55, 0.62), 0.25, CF(0, hy + 0.12, hz - 0.2), CAFE)
	for _, l in ipairs({"Left", "Right"}) do
		local ua = m[l .. "UpperArm"]
		R(m, l .. "UpperArm", "MangaDoblada", V(0.92, 0.24, 0.92), 0.1, CF(0, -ua.Size.Y / 2 + 0.12, 0), BLA)
	end
	delantal(m, D, VD, 0.9)
	local logo = P(m, "UpperTorso", "Logo", V(0.6, 0.3, 0.04), CF(0, -0.05, fz - 0.07), C3(240, 225, 200))
	texto(logo, Enum.NormalId.Front, "CAFÉ", VD)
	zapatos(m, C3(10, 10, 12))
	fin(m, "Barista")
end

-- ===== CAJERA (supermercado) =====
do
	local PIEL, NAR, GR, JEAN = C3(160, 108, 76), C3(245, 130, 30), C3(200, 205, 210), C3(58, 88, 148)
	local m, HS, D = cuerpo("Cajera", {g = 0.92, gz = 1, piel = PIEL, torso = NAR, cinturon = NEG, brazoSup = GR, brazoInf = GR, puno = PIEL, piernaSup = JEAN, piernaInf = JEAN, pie = NEG})
	local hy, hz, fz, top = ejes(m, HS, D)
	peloLargo(m, HS, C3(28, 20, 16))
	gorra(m, HS, NAR)
	R(m, "Head", "Coleta", V(0.4, 0.9, 0.4), 0.18, CF(0, -0.2, hz + 0.3), C3(28, 20, 16))
	R(m, "UpperTorso", "Cuello", V(1.3, 0.2, D + 0.06), 0.08, CF(0, top - 0.02, 0), GR)
	P(m, "UpperTorso", "Camisa", V(0.45, 1.1, 0.04), CF(0, 0.15, fz - 0.015), GR)
	local gaf = P(m, "UpperTorso", "Gafete", V(0.5, 0.28, 0.04), CF(-0.55, 0.35, fz - 0.03), BLA)
	texto(gaf, Enum.NormalId.Front, "CAJA", NAR)
	local esp = P(m, "UpperTorso", "Espalda", V(1.4, 0.4, 0.05), CF(0, 0.3, -fz + 0.03), NAR)
	texto(esp, Enum.NormalId.Back, "SÚPER", BLA)
	zapatos(m, BLA)
	fin(m, "Cajera")
end

-- ===== TENDERO (tienda) =====
do
	local PIEL, CEL, CAFE, PANT, CANA = C3(222, 170, 130), C3(170, 205, 225), C3(120, 80, 50), C3(70, 55, 45), C3(205, 205, 205)
	local m, HS, D = cuerpo("Tendero", {g = 1.05, gz = 1.25, piel = PIEL, torso = CEL, cinturon = PANT, brazoSup = CEL, brazoInf = CEL, puno = PIEL, piernaSup = PANT, piernaInf = PANT, pie = C3(60, 40, 30)})
	local hy, hz, fz, top = ejes(m, HS, D)
	R(m, "Head", "PeloNuca", V(HS.X + 0.06, 0.6, 0.26), 0.1, CF(0, 0.05, hz + 0.02), CANA)
	for _, s in ipairs({-1, 1}) do R(m, "Head", "PeloLado", V(0.16, 0.55, HS.Z * 0.6), 0.06, CF(s * (HS.X / 2 + 0.05), 0.1, 0.25), CANA) end
	R(m, "Head", "Bigote", V(0.72, 0.15, 0.1), 0.05, CF(0, -0.12, -hz - 0.08), CANA)
	P(m, "Head", "LentesMarco", V(1.2, 0.06, 0.05), CF(0, 0.3, -hz - 0.08), NEG)
	for _, x in ipairs({-0.3, 0.3}) do local l = P(m, "Head", "Lente", V(0.42, 0.3, 0.03), CF(x, 0.14, -hz - 0.08), C3(200, 230, 255)) l.Transparency = 0.6 end
	delantal(m, D, CAFE, 1.05)
	local logo = P(m, "UpperTorso", "Logo", V(0.7, 0.3, 0.04), CF(0, -0.05, fz - 0.07), C3(240, 225, 200))
	texto(logo, Enum.NormalId.Front, "TIENDA", CAFE)
	zapatos(m, C3(40, 26, 18))
	fin(m, "Tendero")
end

-- ===== VECINOS DE FONDO (aleatorios, con semilla fija) =====
local rnd = Random.new(1712)
local function elige(t) return t[rnd:NextInteger(1, #t)] end
local PIELES = {C3(240, 200, 165), C3(222, 170, 130), C3(198, 140, 100), C3(160, 108, 76), C3(120, 80, 56), C3(90, 60, 44)}
local PELOS = {C3(25, 20, 18), C3(70, 44, 26), C3(120, 72, 38), C3(220, 186, 110), C3(160, 50, 30), C3(200, 200, 200)}
local ROPA = {C3(52, 120, 200), C3(220, 80, 80), C3(80, 170, 110), C3(245, 200, 70), C3(150, 90, 200), C3(240, 240, 235), C3(60, 60, 70), C3(240, 140, 170), C3(60, 180, 190)}
local PANTS = {C3(58, 88, 148), C3(40, 40, 46), C3(120, 100, 80), C3(90, 110, 70), C3(200, 190, 170)}
local vecinos = {}
for i = 1, 12 do
	local piel, top, pant = elige(PIELES), elige(ROPA), elige(PANTS)
	local manga = rnd:NextNumber() < 0.5
	local g = rnd:NextNumber(0.86, 1.08)
	local m, HS, D = cuerpo("Vecino" .. i, {g = g, gz = rnd:NextNumber(0.92, 1.2), cabeza = rnd:NextNumber(0.95, 1.03), piel = piel, torso = top, cinturon = NEG,
		brazoSup = top, brazoInf = manga and top or piel, piernaSup = pant, piernaInf = pant, pie = elige({NEG, BLA, C3(120, 80, 50), C3(200, 60, 60)})})
	local hy, hz, fz, ttop = ejes(m, HS, D)
	local pelo = elige(PELOS)
	local estilo = rnd:NextInteger(1, 5)
	if estilo == 1 then peloCorto(m, HS, pelo)
	elseif estilo == 2 then peloLargo(m, HS, pelo)
	elseif estilo == 3 then peloCorto(m, HS, pelo) gorra(m, HS, elige(ROPA), elige(ROPA))
	elseif estilo == 4 then peloLargo(m, HS, pelo) R(m, "Head", "Mono", V(0.6, 0.5, 0.6), 0.24, CF(0, hy + 0.12, hz - 0.2), pelo)
	else R(m, "Head", "PeloNuca", V(HS.X + 0.06, 0.6, 0.26), 0.1, CF(0, 0.05, hz + 0.02), pelo) end
	if rnd:NextNumber() < 0.5 then
		local d = elige(ROPA) if d == top then d = BLA end
		R(m, "UpperTorso", "Franja", V(m.V_Torso.Size.X + 0.03, 0.3, D + 0.04), 0.06, CF(0, 0.15, 0), d)
	end
	if rnd:NextNumber() < 0.35 then
		R(m, "UpperTorso", "Mochila", V(1.3, 1.3, 0.55), 0.2, CF(0, -0.05, -fz + 0.3), elige(ROPA), FAB)
	end
	if estilo ~= 3 and rnd:NextNumber() < 0.3 then
		P(m, "Head", "GafasMarco", V(1.24, 0.06, 0.05), CF(0, 0.26, -hz - 0.06), NEG)
		for _, x in ipairs({-0.3, 0.3}) do R(m, "Head", "Lente", V(0.44, 0.3, 0.06), 0.08, CF(x, 0.12, -hz - 0.07), C3(20, 22, 30)) end
	end
	zapatos(m, BLA)
	fin(m, "Vecino")
	table.insert(vecinos, m)
end

-- ===== colocar en la ciudad =====
TMP:Destroy()
local SSr = SS:FindFirstChild("Reparto") or Instance.new("Folder", SS) SSr.Name = "Reparto"
local carpeta = workspace:FindFirstChild("Personajes") or Instance.new("Folder", workspace) carpeta.Name = "Personajes"
for _, c in ipairs(carpeta:GetChildren()) do if c.Name ~= "Max" then c:Destroy() end end
local max = workspace:FindFirstChild("Max")
if max then max.Parent = carpeta end
max = carpeta:FindFirstChild("Max")
if max and not max:FindFirstChild("CaraPlano") then
	local cf = max.Head.CFrame if max:FindFirstChild("V_Cabeza") then max.Head.Size = max.V_Cabeza.Size end max.Head.CFrame = cf
	for _, d in ipairs(max:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
	Caras.crear(max)
end
local params = RaycastParams.new() params.FilterType = Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances = {carpeta}
local function colocar(m, x, z, gradosY)
	local cf, s = m:GetBoundingBox()
	local alt = m.HumanoidRootPart.Position.Y - (cf.Position.Y - s.Y / 2)
	local r = workspace:Raycast(V(x, 7, z), V(0, -12, 0), params)
	local y = r and r.Position.Y or 0.3
	local c = m:Clone()
	c:PivotTo(CF(x, y + alt, z) * CFrame.Angles(0, math.rad(gradosY), 0))
	c.Parent = carpeta
	return c, y
end
-- 0 = mira a -Z, 90 = mira a -X, 180 = mira a +Z, -90 = mira a +X
local ROL = {
	Leo = {-43.5, 31, 0},
	Policia = {121.5, -49.2, 180},
	Salvavidas = {66, -340, 0},
	Barista = {127.5, 61.8, 0},
	Cajera = {37.6, 99.4, 90},
	Tendero = {92, 60.3, 0},
}
local SPOTS = {{61, 153}, {19, -57}, {115, -18}, {22, 48}, {-20, -135}, {-17, -120}, {128, -142}, {114, -96.5}, {40, 51}, {-176, -312}, {-140, -312}, {-131, -234}}
local log = {}
for _, m in ipairs(personajes) do
	local viejo = SSr:FindFirstChild(m.Name) if viejo then viejo:Destroy() end
	m.Parent = SSr
	local p
	if m:GetAttribute("Rol") == "Vecino" then
		local k = tonumber(string.match(m.Name, "%d+")) local sp = SPOTS[k]
		p = {sp[1], sp[2], rnd:NextInteger(0, 7) * 45}
	else p = ROL[m.Name] end
	if p then local _, y = colocar(m, p[1], p[2], p[3]) table.insert(log, m.Name .. "@" .. string.format("%.2f", y)) end
end
print("NPC OK " .. #carpeta:GetChildren() .. " en Personajes | " .. table.concat(log, " "))
