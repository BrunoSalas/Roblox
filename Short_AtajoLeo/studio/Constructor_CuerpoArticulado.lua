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

-- ===== MAX (detective, vestuario mejorado) =====
local SKIN, COAT, COAT2, HAT, BAND = C3(234, 182, 140), C3(116, 78, 52), C3(74, 48, 33), C3(98, 64, 44), C3(118, 48, 176)
local SCARF, SCARF2, SHIRT, PANTS, BOOT, SOLE, GOLD, HAIR = C3(128, 56, 190), C3(166, 104, 222), C3(40, 30, 58), C3(48, 42, 48), C3(78, 50, 32), C3(38, 26, 20), C3(232, 182, 62), C3(92, 58, 36)
local max, HS, D = cuerpo("Max", {g = 1, gz = 1, piel = SKIN, torso = COAT, cinturon = C3(52, 34, 24), brazoSup = COAT, brazoInf = COAT, piernaSup = PANTS, piernaInf = PANTS, pie = BOOT})
local hy, hz, fz = HS.Y / 2, HS.Z / 2, -(D / 2)
-- pelo castaño (bajo el sombrero) y flequillo sobre las cejas
R(max, "Head", "Pelo", V(HS.X + 0.06, 0.42, HS.Z + 0.06), 0.16, CF(0, hy - 0.16, 0), HAIR)
R(max, "Head", "PeloNuca", V(HS.X + 0.05, 0.95, 0.22), 0.1, CF(0, 0.12, hz - 0.06), HAIR)
for k, x in ipairs({-0.4, 0, 0.4}) do R(max, "Head", "Fleco" .. k, V(0.44, 0.26, 0.16), 0.08, CF(x, hy - 0.16, -hz - 0.02) * CFrame.Angles(0, 0, math.rad(-x * 30)), HAIR) end
-- fedora con cinta morada (un poco inclinada)
local HC = CF(0, hy + 0.02, 0) * CFrame.Angles(math.rad(-6), 0, math.rad(3))
P(max, "Head", "AlaSombrero", V(0.12, 2.5, 2.5), HC * VERT, HAT, FAB, CY)
R(max, "Head", "CopaSombrero", V(1.3, 0.78, 1.3), 0.22, HC * CF(0, 0.42, 0), HAT, FAB)
R(max, "Head", "Cinta", V(1.34, 0.2, 1.34), 0.12, HC * CF(0, 0.15, 0), BAND, FAB)
P(max, "Head", "Pliegue", V(0.9, 0.08, 0.2), HC * CF(0, 0.82, 0), C3(72, 46, 30), FAB)
-- bufanda morada: rollo al cuello (sin tocar la cabeza), punta adelante con flecos y punta atrás
local top = max.UpperTorso.Size.Y / 2
R(max, "UpperTorso", "BufandaRollo", V(1.6, 0.32, D + 0.14), 0.14, CF(0, top - 0.04, 0), SCARF, FAB)
R(max, "UpperTorso", "BufandaPunta", V(0.44, 1.12, 0.14), 0.06, CF(0.42, top - 0.66, fz - 0.1) * CFrame.Angles(0, 0, math.rad(5)), SCARF, FAB)
for k = 0, 3 do P(max, "UpperTorso", "Fleco" .. k, V(0.07, 0.2, 0.1), CF(0.27 + k * 0.1, top - 1.31, fz - 0.1), SCARF2, FAB) end
R(max, "UpperTorso", "BufandaAtras", V(0.42, 0.9, 0.14), 0.06, CF(-0.4, top - 0.5, -fz + 0.1) * CFrame.Angles(0, 0, math.rad(-7)), SCARF, FAB)
-- gabardina: camisa, corbata, solapas, doble botonadura, bolsillos, broche stud
P(max, "UpperTorso", "Camisa", V(0.56, 1.05, 0.04), CF(-0.05, 0.12, fz - 0.015), SHIRT)
P(max, "UpperTorso", "Corbata", V(0.2, 0.7, 0.05), CF(-0.05, 0.05, fz - 0.04), BAND)
P(max, "UpperTorso", "SolapaI", V(0.3, 1.15, 0.05), CF(-0.38, 0.2, fz - 0.03) * CFrame.Angles(0, 0, math.rad(-14)), COAT2)
P(max, "UpperTorso", "SolapaD", V(0.3, 1.15, 0.05), CF(0.26, 0.2, fz - 0.03) * CFrame.Angles(0, 0, math.rad(14)), COAT2)
for _, x in ipairs({-0.62, 0.62}) do for k, y in ipairs({-0.18, -0.48}) do
	P(max, "UpperTorso", "Boton" .. k, V(0.05, 0.15, 0.15), CF(x, y, fz - 0.03) * CFrame.Angles(0, math.pi / 2, 0), GOLD, Enum.Material.Metal, CY)
end end
for _, x in ipairs({-0.55, 0.55}) do P(max, "UpperTorso", "Bolsillo", V(0.5, 0.12, 0.05), CF(x, -0.66, fz - 0.03), COAT2) end
P(max, "UpperTorso", "BrocheStud", V(0.06, 0.24, 0.24), CF(-0.5, 0.42, fz - 0.06) * CFrame.Angles(0, math.pi / 2, 0), C3(248, 248, 248), nil, CY)
P(max, "LowerTorso", "Hebilla", V(0.36, 0.26, 0.05), CF(0, 0, fz - 0.05), GOLD, Enum.Material.Metal)
-- mangas con puño doblado; faldón de la gabardina sobre los muslos; botas con caña y suela
for _, l in ipairs({"Left", "Right"}) do
	local la = max[l .. "LowerArm"]
	R(max, l .. "LowerArm", "PunoManga", V(0.98, 0.22, 0.98), 0.1, CF(0, -la.Size.Y / 2 + 0.11, 0), COAT2)
	local ul = max[l .. "UpperLeg"]
	R(max, l .. "UpperLeg", "Faldon", V(1.04, 0.9, 1.1), 0.12, CF(0, ul.Size.Y / 2 - 0.45, 0), COAT)
	R(max, l .. "UpperLeg", "FaldonBorde", V(1.06, 0.12, 1.12), 0.05, CF(0, ul.Size.Y / 2 - 0.92, 0), COAT2)
	local ll = max[l .. "LowerLeg"]
	R(max, l .. "LowerLeg", "BotaCana", V(1.02, 0.55, 1.04), 0.12, CF(0, -ll.Size.Y / 2 + 0.27, 0), BOOT)
	R(max, l .. "LowerLeg", "BotaBorde", V(1.05, 0.1, 1.07), 0.04, CF(0, -ll.Size.Y / 2 + 0.55, 0), C3(60, 38, 25))
	R(max, l .. "Foot", "Suela", V(1.02, 0.12, 1.32), 0.05, CF(0, -0.09, -0.13), SOLE)
end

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

-- ===== NOOB (el inocente: colores clásicos, más gordito) =====
local AM, AZ, VE = C3(245, 205, 48), C3(13, 105, 172), C3(75, 151, 75)
local noob = cuerpo("Noob", {g = 1.1, gz = 1.25, piel = AM, torso = AZ, cinturon = AZ, brazoSup = AM, brazoInf = AM, piernaSup = VE, piernaInf = VE, pie = VE})

-- ===== guardar en el reparto =====
local rep = SS.Reparto
local viejo = rep:FindFirstChild("Max") if viejo then if viejo:GetAttribute("Cuerpo") == "articulado" then viejo:Destroy() else viejo.Name = "MaxR6_anterior" end end
for _, n in ipairs({"Leo", "Noob"}) do local x = rep:FindFirstChild(n) if x then x:Destroy() end end
leo:ScaleTo(1.04)
for _, m in ipairs({max, leo, noob}) do
	local hum = m:FindFirstChildOfClass("Humanoid") hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	-- sin escalado automático: si no, el Humanoid devuelve la cabeza a su tamaño original y la cara (Caras.lua) queda escondida dentro
	hum.AutomaticScalingEnabled = false
	local cf = m.Head.CFrame m.Head.Size = m.V_Cabeza.Size m.Head.CFrame = cf
	m:SetAttribute("Cuerpo", "articulado")
	m.Parent = rep
end
TMP:Destroy()
-- vitrina para revisar el look
local vit = workspace:FindFirstChild("VitrinaReparto") if vit then vit:Destroy() end
vit = Instance.new("Folder") vit.Name = "VitrinaReparto" vit.Parent = workspace
for k, m in ipairs({leo, max, noob}) do
	local c = m:Clone() c.Parent = vit
	local cf, s = c:GetBoundingBox() local hrp = c.HumanoidRootPart
	local alt = hrp.Position.Y - (cf.Position.Y - s.Y / 2)
	c:PivotTo(CF(-4 + (k - 1) * 4, 400 + alt, 0) * CFrame.Angles(0, math.pi, 0))
end
local piso = Instance.new("Part") piso.Name = "PisoVitrina" piso.Anchored = true piso.Size = V(16, 1, 10) piso.CFrame = CF(0, 399.5, 0) piso.Color = C3(220, 225, 235) piso.Parent = vit
local cam = workspace.CurrentCamera cam.CFrame = CFrame.lookAt(V(2.5, 403.2, 11), V(0, 402.6, 0))
local n = 0 for _, m in ipairs({max, leo, noob}) do n = n + #m:GetChildren() end
print("CUERPO OK piezas=" .. n .. " cache=" .. #CACHE:GetChildren())
