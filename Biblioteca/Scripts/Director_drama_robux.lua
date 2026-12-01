-- Director del short "Me dejó por uno con Robux" (Script en ServerScriptService/Director_Robux)
-- Casa2 = casa de Luna (marco local L(a, b): a = hacia la calle, b = costado). Banca de la plaza = lluvia.
-- Kiosco "Pizza & Café" de Sofi junto a la Casa2 (workspace.SetRobux). Reparto: Max, Luna (Mia), Brad (Rico dorado), Sofi (Panadera).
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local carpeta = RS:WaitForChild("ShortRobux")
local Planos = require(carpeta:WaitForChild("Planos"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
Players.CharacterAutoLoads = false
local V, C3 = Vector3.new, Color3.fromRGB
local T0 = math.huge
local function ahora() local c = workspace:GetAttribute("Congelar") if c then return c end if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end
local rng = Random.new(7)
local SET = workspace:WaitForChild("SetRobux")

-- ===== marco de la Casa2 =====
local n2 = V(-0.74, 0, -0.67).Unit
local p2 = V(0.67, 0, -0.74).Unit
local E2 = V(36.3, 0, 36.8) + n2 * 1.7
local function L(a, b, y) return E2 + n2 * a + p2 * b + V(0, y or 0, 0) end
local UP = V(0, 1, 0)
local PARK = V(0, -300, 0)
-- banca de la plaza
local BS = V(10.5, 2.0, 18.2)                 -- encima del asiento
local FB = V(-0.5, 0, -0.87).Unit            -- hacia dónde mira quien se sienta
local SB = V(-FB.Z, 0, FB.X)                 -- costado de la banca
local BMAX = BS + SB * (-1.0) + FB * 0.15    -- Max sentado (y = asiento)
local BPIE = V(BMAX.X, 0, BMAX.Z) + FB * 1.35 -- Max de pie frente a la banca
-- Casa8 (reparto de pizza)
local puerta8 = workspace.Pueblo.Casa8.Puerta
local n8 = (puerta8.CFrame.LookVector * V(1, 0, 1)).Unit
local s8 = V(-n8.Z, 0, n8.X)
local E8 = V(puerta8.Position.X, 0, puerta8.Position.Z) + n8 * 1.1
local PAT1 = E8 + n8 * 6.5                    -- patinete se detiene
local PAT0 = PAT1 + s8 * 18                   -- patinete arranca
local MPUERTA = E8 + n8 * 1.6                 -- Max toca la puerta
-- marcas Casa2
local M1 = L(5.5, 0)                          -- Max con el ramo
local MIN = L(10.0, 1.2)                      -- Max entra caminando
local LU0, LUP, LU1 = L(-1.0, 0.6), L(-0.4, 0.8), L(1.6, 1.6)  -- Luna sale de la casa
local BR0, BRP, BR1 = L(-2.3, -0.6), L(-0.6, -0.8), L(1.6, -1.6) -- Brad sale de la casa (detrás de Luna)
local KSOFI = L(0.75, 12.5, 0.22)                 -- Sofi detrás del mostrador
local KMAX = L(0.75, 15.6, 0.22)                  -- Max detrás del mostrador (lado del horno)
local KCLI = L(3.55, 12.5)                    -- frente al mostrador (cliente)
local AUTO1 = L(8.8, 2.0)                     -- auto de Max estacionado
local AUTO0 = L(8.8, 30.0)
local MBAJA = L(5.0, 3.0)                     -- Max después de bajar del auto
local MPASO = L(5.25, 8.3)                    -- Max pasa junto a Luna
local LBRAD = L(4.4, -3.0)                    -- Luna junto a Brad (acto 3)
local LVIA = L(2.4, 0.6)
local LFIN = L(3.0, 6.6)                      -- Luna frente a Max
local BRLAMBO = L(6.6, -4.85)                 -- Brad limpiando el Lambo
local LAMBO = L(9.5, -8.5)

-- ===== preparación =====
for _, nm in ipairs({"Actores", "PropsRobux"}) do local x = workspace:FindFirstChild(nm) if x then x:Destroy() end end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local Pf = Instance.new("Folder") Pf.Name = "PropsRobux" Pf.Parent = workspace
local ANIM6 = {idle = 180435571, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, jump = 125750702, fall = 180436148, walk = 180426354, sit = 178130996}
local ANIM15 = {idle = 507766388, walk = 507777826, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, jump = 507765000, fall = 507767968, sit = 2506281703}
local act = {}
local function caraRoblox(m)
	local h = m:FindFirstChild("Head") if not h then return end
	for _, d in ipairs(h:GetChildren()) do if d:IsA("SurfaceGui") then d:Destroy() end end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and string.find(string.lower(d.Name), "cara") then d:Destroy() end end
	local hay = false
	for _, d in ipairs(h:GetChildren()) do
		if d:IsA("Decal") then d.Transparency = 0 if d.Texture == "" then d.Texture = "rbxasset://textures/face.png" end hay = true end
	end
	if not hay then
		local dc = Instance.new("Decal") dc.Name = "face" dc.Face = Enum.NormalId.Front dc.Texture = "rbxasset://textures/face.png" dc.Parent = h
	end
end
local function preparar(nombre, desde, ajuste)
	local m = SS.Reparto[desde or nombre]:Clone()
	m.Name = nombre
	caraRoblox(m)
	local pelo, cab = m:FindFirstChild("Pelo"), m:FindFirstChild("Head")
	if pelo and cab and nombre:find("Max") then -- el flequillo no tapa los ojos
		pelo.Size = V(1.1, 0.2, pelo.Size.Z) pelo.CFrame = cab.CFrame * CFrame.new(0, 0.45, 0.2)
	end
	if ajuste then ajuste(m) end
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = (p == hrp) p.CanCollide = false p.CanQuery = false end end
	local cf, size = m:GetBoundingBox()
	local alt = hrp.Position.Y - (cf.Position.Y - size.Y / 2)
	m.Parent = A
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local tracks = {}
	local ids = m:FindFirstChild("UpperTorso") and ANIM15 or ANIM6
	for k, id in pairs(ids) do
		local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
		local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
		if ok and tr then tracks[k] = tr end
	end
	local o = {m = m, hrp = hrp, alt = alt, tracks = tracks, r15 = (ids == ANIM15)}
	act[nombre] = o
	return o
end
local function anim(nm, nombre, loop)
	local o = act[nm] if not o then return end
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	local tr = nombre and o.tracks[nombre]
	if tr then tr.Looped = (loop ~= false) tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) o.actual = tr end
end

-- ===== utilidades =====
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function plano(v) v = v * V(1, 0, 1) if v.Magnitude < 0.01 then return n2 end return v.Unit end
local function fijo(pos, mira) return CFrame.lookAt(pos, pos + plano(mira or n2)) end
local function camina(a, b, t0, t1, t, mira)
	local k = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local p = a:Lerp(b, k)
	return CFrame.lookAt(p, p + plano(mira or (b - a)))
end
local function ruta(pts, t0, t1, t, mira) -- camina por varios puntos a velocidad pareja
	local tot = 0 for i = 1, #pts - 1 do tot = tot + (pts[i + 1] - pts[i]).Magnitude end
	local d = math.clamp((t - t0) / (t1 - t0), 0, 1) * tot
	for i = 1, #pts - 1 do
		local s = (pts[i + 1] - pts[i]).Magnitude
		if d <= s or i == #pts - 1 then local p = pts[i]:Lerp(pts[i + 1], math.clamp(d / s, 0, 1)) return CFrame.lookAt(p, p + plano(mira or (pts[i + 1] - pts[i]))) end
		d = d - s
	end
end
local function arco(p0, p1, h, t0, dur, t, mira)
	local k = math.clamp((t - t0) / dur, 0, 1)
	local p = p0:Lerp(p1, k) + V(0, 4 * h * k * (1 - k), 0)
	return CFrame.lookAt(p, p + plano(mira or (p1 - p0)))
end
-- sentado: la cadera queda sobre "asiento" (posición de la superficie del asiento)
local SIT6, SIT15 = 1.05, 1.7
local function sentado(nm, asiento, mira)
	local o = act[nm]
	local h = (o.r15 and SIT15 or SIT6) - o.alt
	return CFrame.lookAt(asiento + V(0, h, 0), asiento + V(0, h, 0) + plano(mira))
end
local function parte(par, nm, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = nm x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = false x.CanQuery = false x.CanTouch = false x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local function vert(p) return CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2) end
local function nueva(nm, s, c, mat, shape)
	local x = Instance.new("Part") x.Name = nm x.Size = s x.Color = c x.Material = mat or Enum.Material.SmoothPlastic
	x.CanCollide = false x.CanQuery = false x.CanTouch = false
	x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth if shape then x.Shape = shape end return x
end
local function soldar(bp, x, cf, par)
	x.Anchored = false x.Massless = true x.CanCollide = false x.CanQuery = false
	x.CFrame = cf x.Parent = par or bp.Parent
	local w = Instance.new("WeldConstraint") w.Name = "Union" w.Part0 = bp w.Part1 = x w.Parent = x
	return x
end
local function hand(nm, lado) local o = act[nm] if o.r15 then return lado .. "Hand" end return lado .. " Arm" end
local visibles = {}
local function ver(x, ...) local g = {} for _, d in ipairs(x:GetDescendants()) do if d:IsA("SurfaceGui") or d:IsA("PointLight") then table.insert(g, d) end end table.insert(visibles, {p = x, r = {...}, tr = x.Transparency, g = g}) return x end
local function verTodo(lista, ...) for _, x in ipairs(lista) do ver(x, ...) end end
-- burbujas de emoji (texto girado 90° porque la cámara va girada)
local burbujas = {}
local function burbuja(adornee, texto, t0, t1, alto)
	local b = Instance.new("BillboardGui") b.Adornee = adornee b.AlwaysOnTop = true b.LightInfluence = 0
	local r = math.max(1, utf8.len(texto) * 0.42)
	b.Size = UDim2.fromScale(2.2, 2.2 * r) b.StudsOffsetWorldSpace = V(0, alto or 2.4, 0) b.Enabled = false
	local l = Instance.new("TextLabel") l.AnchorPoint = Vector2.new(0.5, 0.5) l.Position = UDim2.fromScale(0.5, 0.5)
	l.Size = UDim2.fromScale(r, 1 / r) l.Rotation = 90 l.BackgroundTransparency = 1 l.Text = texto l.TextScaled = true
	l.Font = Enum.Font.FredokaOne l.TextColor3 = C3(255, 255, 255) l.TextStrokeTransparency = 0 l.TextStrokeColor3 = C3(20, 20, 20) l.Parent = b
	b.Parent = Pf
	table.insert(burbujas, {g = b, t0 = t0, t1 = t1})
end

-- ===== reparto =====
local DORADO = C3(232, 186, 60)
preparar("Max")
preparar("MaxTraje", "Max", function(m)
	for _, x in ipairs(m:GetChildren()) do
		if x:IsA("BasePart") then
			if x.Name == "Torso" or x.Name == "Left Arm" or x.Name == "Right Arm" or x.Name == "Faldon" then x.Color = C3(38, 38, 46) x.Material = Enum.Material.Fabric end
			if x.Name == "Solapa" then x.Color = C3(18, 18, 22) end
			if x.Name == "Boton" or x.Name == "Hebilla" then x.Color = DORADO x.Material = Enum.Material.Metal end
			if x.Name == "Cinturon" then x.Color = C3(15, 15, 18) end
			if x.Name == "Left Leg" or x.Name == "Right Leg" then x.Color = C3(30, 30, 36) end
		end
	end
	local t = m.Torso
	local camisa = nueva("Camisa", V(0.5, 0.9, 0.05), C3(250, 250, 250))
	soldar(t, camisa, t.CFrame * CFrame.new(0, 0.45, -0.52), m)
	local corbata = nueva("Corbata", V(0.22, 0.8, 0.06), C3(150, 40, 60))
	soldar(t, corbata, t.CFrame * CFrame.new(0, 0.4, -0.55), m)
	local reloj = nueva("Reloj", V(1.04, 0.25, 1.04), DORADO, Enum.Material.Metal)
	soldar(m["Left Arm"], reloj, m["Left Arm"].CFrame * CFrame.new(0, -0.7, 0), m)
end)
preparar("Luna", "Mia")
preparar("Sofi", "Panadera", function(m)
	local t = m:FindFirstChild("UpperTorso")
	local tag = nueva("Gafete", V(0.7, 0.32, 0.05), C3(250, 250, 250))
	soldar(t, tag, t.CFrame * CFrame.new(0.42, 0.35, -t.Size.Z / 2 - 0.03), m)
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(200, 90) sg.Parent = tag
	local l = Instance.new("TextLabel") l.Size = UDim2.fromScale(1, 1) l.BackgroundTransparency = 1 l.Text = "SOFI" l.Font = Enum.Font.FredokaOne l.TextScaled = true l.TextColor3 = C3(205, 45, 45) l.Parent = sg
end)
preparar("Brad", "Rico", function(m)
	for _, x in ipairs(m:GetChildren()) do
		if x:IsA("Shirt") or x:IsA("Pants") or x:IsA("ShirtGraphic") then x:Destroy() end
	end
	local piel = m.Head.Color
	for _, x in ipairs(m:GetChildren()) do
		if x:IsA("BasePart") and x.Name ~= "Head" and x.Name ~= "HumanoidRootPart" then
			if x.Name:find("Hand") then x.Color = piel else x.Color = DORADO x.Material = Enum.Material.Foil end
		end
		if x:IsA("Accessory") then
			local h = x:FindFirstChild("Handle")
			if h and (x.Name:lower():find("hat") or x.Name:lower():find("cap") or x.Name:lower():find("visor")) then
				h.Color = DORADO h.Material = Enum.Material.Foil
				if h:IsA("MeshPart") then pcall(function() h.TextureID = "" end) end
				local sm = h:FindFirstChildOfClass("SpecialMesh") if sm then sm.TextureId = "" sm.VertexColor = V(1, 0.8, 0.3) end
			end
		end
	end
	local ut, hd = m.UpperTorso, m.Head
	-- cadenas de oro
	for k = 0, 13 do
		local ang = k / 14 * math.pi * 2
		local r = 0.62
		local p = ut.CFrame * CFrame.new(math.cos(ang) * r * 1.25, ut.Size.Y / 2 - 0.05 - math.max(0, math.sin(-ang)) * 0.55, math.sin(ang) * r * 0.85)
		soldar(ut, nueva("Cadena", V(0.2, 0.2, 0.2), C3(255, 215, 80), Enum.Material.Neon, BALL), p, m)
	end
	local dij = nueva("Dije", V(0.45, 0.45, 0.12), C3(255, 215, 80), Enum.Material.Neon)
	soldar(ut, dij, ut.CFrame * CFrame.new(0, ut.Size.Y / 2 - 0.62, -ut.Size.Z / 2 - 0.12), m)
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(100, 100) sg.Parent = dij
	local l = Instance.new("TextLabel") l.Size = UDim2.fromScale(1, 1) l.BackgroundTransparency = 1 l.Text = "$" l.Font = Enum.Font.FredokaOne l.TextScaled = true l.TextColor3 = C3(120, 80, 10) l.Parent = sg
	-- lentes oscuros
	local z = -hd.Size.Z / 2 - 0.04
	soldar(hd, nueva("Lente", V(0.42, 0.26, 0.06), C3(15, 15, 18), Enum.Material.Glass), hd.CFrame * CFrame.new(-0.24, 0.12, z), m)
	soldar(hd, nueva("Lente", V(0.42, 0.26, 0.06), C3(15, 15, 18), Enum.Material.Glass), hd.CFrame * CFrame.new(0.24, 0.12, z), m)
	soldar(hd, nueva("Puente", V(0.95, 0.07, 0.06), DORADO, Enum.Material.Metal), hd.CFrame * CFrame.new(0, 0.2, z), m)
	-- reloj y anillos
	local lh = m.LeftLowerArm
	soldar(lh, nueva("Reloj", V(lh.Size.X + 0.12, 0.25, lh.Size.Z + 0.12), C3(255, 215, 80), Enum.Material.Neon), lh.CFrame * CFrame.new(0, -lh.Size.Y / 2 + 0.15, 0), m)
	local rh = m.RightHand
	soldar(rh, nueva("Anillo", V(0.18, 0.18, 0.18), C3(120, 220, 255), Enum.Material.Neon, BALL), rh.CFrame * CFrame.new(0, -0.1, -rh.Size.Z / 2 - 0.05), m)
end)

-- ===== utilería =====
local function ramo(nm, nombre, marchito)
	local h = act[nm].m[hand(nm, "Right")]
	local bcf = h.CFrame * CFrame.new(0, -h.Size.Y / 2 + 0.05, -0.5) * CFrame.Angles(math.rad(-70), 0, 0)
	local base = soldar(h, nueva(nombre, V(0.3, 1.1, 0.3), marchito and C3(110, 100, 60) or C3(70, 150, 70), Enum.Material.Grass), bcf, Pf)
	local partes = {base}
	local function pg(x, cf) x.Anchored = false x.Massless = true x.CanCollide = false x.CFrame = cf x.Parent = Pf
		local w = Instance.new("WeldConstraint") w.Part0 = base w.Part1 = x w.Parent = x table.insert(partes, x) end
	pg(nueva("Papel", V(0.8, 0.62, 0.8), C3(255, 235, 245), nil, BALL), bcf * CFrame.new(0, 0.45, 0))
	local cols = marchito and {C3(120, 80, 70), C3(110, 90, 80), C3(130, 110, 70), C3(100, 75, 70), C3(115, 85, 75)}
		or {C3(255, 60, 90), C3(255, 120, 170), C3(255, 210, 60), C3(220, 60, 120), C3(255, 90, 60)}
	for i = 1, 5 do
		local ang = i / 5 * math.pi * 2
		local caida = marchito and CFrame.new(0, -0.25, 0) or CFrame.new()
		pg(nueva("Flor", V(0.36, 0.36, 0.36), cols[i], nil, BALL), bcf * CFrame.new(math.cos(ang) * 0.24, 0.76, math.sin(ang) * 0.24) * caida)
	end
	pg(nueva("Flor", V(0.38, 0.38, 0.38), marchito and C3(105, 70, 65) or C3(255, 40, 70), nil, BALL), bcf * CFrame.new(0, 0.88, 0))
	return base, partes
end
local function soltar(base, par, parte2, off) -- cambia el ramo de mano (o lo deja caer si parte2 es nil)
	for _, w in ipairs(base:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end
	if parte2 then
		base.CFrame = parte2.CFrame * off
		local w = Instance.new("WeldConstraint") w.Part0 = parte2 w.Part1 = base w.Parent = base
	else
		base.CanCollide = true base.Massless = false
		base.AssemblyLinearVelocity = V(rng:NextNumber(-1, 1), 2, rng:NextNumber(-1, 1)) + n2 * -1.5
		base.AssemblyAngularVelocity = V(rng:NextNumber(-6, 6), 0, rng:NextNumber(-6, 6))
	end
end
-- ramo del acto 1 (cae al suelo en 12.8)
local ramo1, ramo1p = ramo("Max", "RamoMax")
verTodo(ramo1p, 0, 14.0)
-- ramo marchito sobre la banca
local mar = parte(Pf, "Marchitas", V(0.3, 1.1, 0.3), CFrame.new(BS + SB * 1.4 + V(0, 0.18, 0)) * CFrame.Angles(0, 0.4, math.rad(84)), C3(110, 100, 60), Enum.Material.Grass)
local marP = {mar}
local mcf = mar.CFrame
table.insert(marP, parte(Pf, "PapelM", V(0.8, 0.62, 0.8), mcf * CFrame.new(0, 0.45, 0), C3(225, 210, 205), nil, BALL))
for i = 1, 5 do
	local ang = i / 5 * math.pi * 2
	table.insert(marP, parte(Pf, "FlorM", V(0.34, 0.34, 0.34), mcf * CFrame.new(math.cos(ang) * 0.24, 0.72, math.sin(ang) * 0.24), C3(115 + i * 4, 85, 70), nil, BALL))
end
for i = 1, 4 do table.insert(marP, parte(Pf, "Petalo", V(0.3, 0.05, 0.22), CFrame.new(BS + SB * (1.0 + i * 0.25) + FB * (0.6 + i * 0.15) - V(0, 1.95, 0)) * CFrame.Angles(0, i, 0), C3(140, 90, 80))) end
verTodo(marP, 13.9, 20.05)
-- charcos junto a la banca
for i = 1, 4 do
	local c = parte(Pf, "Charco", V(0.05, 1.6 + i * 0.4, 1.3 + i * 0.3), vert(V(BS.X, 0.06, BS.Z) + FB * (2.2 + i * 0.6) + SB * (i * 1.1 - 2.4)), C3(70, 90, 120), Enum.Material.Glass, CYL)
	c.Transparency = 0.25 ver(c, 13.9, 20.05)
end
-- llaves del Lambo (Brad)
local bh = act.Brad.m.LeftHand
local llaves = soldar(bh, nueva("Llaves", V(0.14, 0.55, 0.3), C3(240, 200, 70), Enum.Material.Metal), bh.CFrame * CFrame.new(0, -bh.Size.Y / 2 - 0.35, -0.1), Pf)
local llaveroP = {llaves}
local fob = nueva("Fob", V(0.35, 0.5, 0.18), C3(25, 25, 25), Enum.Material.SmoothPlastic)
fob.Anchored = false fob.Massless = true fob.CFrame = llaves.CFrame * CFrame.new(0, -0.45, 0) fob.Parent = Pf
local wf = Instance.new("WeldConstraint") wf.Part0 = llaves wf.Part1 = fob wf.Parent = fob table.insert(llaveroP, fob)
verTodo(llaveroP, 10.6, 14.0, 50.0, 52.4)
-- masa de pizza (acto montaje)
local masa = parte(Pf, "Masa", V(0.12, 2.2, 2.2), vert(KMAX + V(0, 6, 0)), C3(245, 225, 180), Enum.Material.SmoothPlastic, CYL)
ver(masa, 20.0, 22.6)
local salsa = parte(Pf, "Salsa", V(0.13, 1.7, 1.7), vert(KMAX + V(0, 6, 0)), C3(200, 50, 40), Enum.Material.SmoothPlastic, CYL)
ver(salsa, 20.0, 22.6)
-- caja de reparto en la espalda de Max y caja en la mano
local mt = act.Max.m.Torso
local mochila = soldar(mt, nueva("Mochila", V(1.9, 1.9, 1.3), C3(210, 45, 45)), mt.CFrame * CFrame.new(0, 0.3, 1.2), Pf)
local sgm = Instance.new("SurfaceGui") sgm.Face = Enum.NormalId.Back sgm.CanvasSize = Vector2.new(200, 200) sgm.Parent = mochila
local lm = Instance.new("TextLabel") lm.Size = UDim2.fromScale(1, 1) lm.BackgroundTransparency = 1 lm.Text = "🍕\nPIZZA" lm.Font = Enum.Font.FredokaOne lm.TextScaled = true lm.TextColor3 = C3(255, 255, 255) lm.Parent = sgm
ver(mochila, 22.6, 25.4)
local cajaM = soldar(act.Max.m["Right Arm"], nueva("CajaMano", V(1.7, 0.3, 1.7), C3(225, 190, 140), Enum.Material.Cardboard), act.Max.m["Right Arm"].CFrame * CFrame.new(-0.5, -1.15, -0.6), Pf)
ver(cajaM, 24.3, 25.4)
-- café que Sofi le pasa a Max
local KF = SET.Kiosco
local TOPK = 3.32
local function enMostrador(b) return L(2.1, b, TOPK) end
local cafe = parte(Pf, "Cafe", V(0.55, 0.42, 0.42), vert(enMostrador(13.3) + V(0, 0.27, 0)), C3(250, 250, 250), Enum.Material.SmoothPlastic, CYL)
local cafeTapa = parte(Pf, "CafeTapa", V(0.08, 0.44, 0.44), vert(enMostrador(13.3) + V(0, 0.56, 0)), C3(120, 70, 40), Enum.Material.SmoothPlastic, CYL)
ver(cafe, 25.4, 30.0) ver(cafeTapa, 25.4, 30.0)
-- pila de Robux en el mostrador
local pila = {}
for i = 1, 14 do
	local c = parte(Pf, (i == 1) and "Pila" or "Moneda", V(0.16, 0.62, 0.62), vert(L(2.75, 13.55 + ((i - 1) % 2) * 0.7, TOPK + 0.1 + math.floor((i - 1) / 2) * 0.17)), C3(255, 200, 50), Enum.Material.Metal, CYL)
	table.insert(pila, c)
end
-- humo del Lambo
local escapes = {}
for _, x in ipairs(SET.Lambo:GetChildren()) do if x.Name == "Escape" then
	local pe = Instance.new("ParticleEmitter") pe.Color = ColorSequence.new(C3(60, 60, 64)) pe.Size = NumberSequence.new(0.6, 2.6)
	pe.Transparency = NumberSequence.new(0.2, 1) pe.Speed = NumberRange.new(2, 4) pe.SpreadAngle = Vector2.new(25, 25) pe.Lifetime = NumberRange.new(1.0, 1.8)
	pe.EmissionDirection = Enum.NormalId.Right pe.Rate = 0 pe.Parent = x table.insert(escapes, pe)
end end
-- la puerta de la Casa2
local puerta2 = workspace.Pueblo.Casa2.Puerta
local P2CF = puerta2.CFrame
local BISAGRA = P2CF * CFrame.new(-puerta2.Size.X / 2, 0, 0)
parte(Pf, "InteriorOscuro", V(puerta2.Size.X - 0.2, puerta2.Size.Y - 0.2, 0.06), P2CF * CFrame.new(0, 0, 0.16), C3(20, 16, 14))
-- el barril frente a la Casa2 estorba el paso de Max: se mueve junto a la pared
local barril = workspace.Pueblo.Decorado:FindFirstChild("Barril")
for _, x in ipairs(workspace.Pueblo.Decorado:GetChildren()) do
	if x.Name == "Barril" then local p = x:IsA("Model") and x:GetPivot().Position or x.Position if (p - V(35, p.Y, 30)).Magnitude < 3 then barril = x end end
end
if barril then
	local y = barril:IsA("Model") and barril:GetPivot().Y or barril.Position.Y
	local dest = L(-1.3, 7.6) + V(0, y, 0)
	if barril:IsA("Model") then barril:PivotTo(CFrame.new(dest)) else barril.CFrame = CFrame.new(dest) end
end
-- autos y patinete
local lambo, amax, pat = SET.Lambo, SET.AutoMax, SET.Patinete
local LAMBOCF = CFrame.lookAt(LAMBO, LAMBO + n2)
local AMAXCF = CFrame.lookAt(AUTO1, AUTO1 - p2)
local function asientoAuto(cf) return (cf * CFrame.new(-0.95, 2.12, 0.75)).Position end

-- ===== lluvia: luz gris solo en la escena de la banca =====
local CC = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local ATM = Lighting:FindFirstChildOfClass("Atmosphere")
local luzOrig = {B = Lighting.Brightness, E = Lighting.ExposureCompensation}
if CC then luzOrig.Sat, luzOrig.Tint, luzOrig.Br = CC.Saturation, CC.TintColor, CC.Brightness end
if ATM then luzOrig.Haze, luzOrig.Den, luzOrig.Col = ATM.Haze, ATM.Density, ATM.Color end
local function lluvia(on)
	if on then
		Lighting.Brightness = 1.4 Lighting.ExposureCompensation = -0.25
		if CC then CC.Saturation = -0.35 CC.TintColor = C3(190, 205, 235) CC.Brightness = -0.04 end
		if ATM then ATM.Haze = 2.4 ATM.Density = 0.42 ATM.Color = C3(170, 180, 195) end
	else
		Lighting.Brightness = luzOrig.B Lighting.ExposureCompensation = luzOrig.E
		if CC then CC.Saturation = luzOrig.Sat CC.TintColor = luzOrig.Tint CC.Brightness = luzOrig.Br end
		if ATM then ATM.Haze = luzOrig.Haze ATM.Density = luzOrig.Den ATM.Color = luzOrig.Col end
	end
end

-- ===== burbujas =====
burbuja(act.Max.m.Head, "💐", 0.9, 3.1)
burbuja(act.Max.m.Head, "😳", 4.6, 5.6)
burbuja(act.Max.m.Head, "💔", 9.6, 14.0)
burbuja(act.Brad.m.Head, "😎", 11.0, 13.6)
burbuja(act.Max.m.Head, "👍", 18.4, 20.0)
burbuja(act.Sofi.m.Head, "😉", 28.8, 30.0)
burbuja(act.MaxTraje.m.Head, "😎", 32.8, 33.8)
burbuja(act.Luna.m.Head, "😍", 33.6, 37.4)
burbuja(act.Sofi.m.Head, "😳", 42.8, 44.4)
burbuja(act.Sofi.m.Head, "❤️", 46.8, 50.0)
burbuja(act.Luna.m.Head, "😱", 47.6, 50.0)
burbuja(act.Brad.m.Head, "😰", 51.8, 55.0)

-- ===== props por cuadro =====
local function props(t)
	for _, e in ipairs(visibles) do
		local on = false
		for i = 1, #e.r, 2 do if t >= e.r[i] and t < e.r[i + 1] then on = true end end
		if e.p.Parent then e.p.Transparency = on and e.tr or 1 for _, g in ipairs(e.g) do g.Enabled = on end end
	end
	for _, b in ipairs(burbujas) do b.g.Enabled = t >= b.t0 and t < b.t1 end
	-- puerta de la casa de Luna
	local ang = 0
	if t >= 3.25 and t < 14 then ang = -1.65 * suave((t - 3.25) / 0.6) end
	puerta2.CFrame = BISAGRA * CFrame.Angles(0, ang, 0) * CFrame.new(puerta2.Size.X / 2, 0, 0)
	-- masa girando sobre la cabeza de Max
	if t >= 20 and t < 22.6 then
		local h = 6.2 + math.abs(math.sin((t - 20) * 3.4)) * 1.8
		local cf = CFrame.new(KMAX + V(0, h, 0)) * CFrame.Angles(0, t * 9, 0) * CFrame.Angles(0, 0, math.pi / 2)
		masa.CFrame = cf salsa.CFrame = cf * CFrame.new(0.02, 0, 0)
	end
	-- café se desliza de Sofi a Max
	local kc = suave((t - 26.2) / 0.6)
	local pc = enMostrador(13.3 + 2.0 * kc)
	cafe.CFrame = vert(pc + V(0, 0.27, 0)) cafeTapa.CFrame = vert(pc + V(0, 0.56, 0))
	-- pila de Robux crece
	local nmon = (t < 25.4) and 0 or math.clamp(math.floor((t - 25.4) * 2.2) + 2, 0, #pila)
	if t >= 29.4 and t < 30 then nmon = #pila end
	for i, c in ipairs(pila) do c.Transparency = (i <= nmon) and 0 or 1 end
	-- patinete
	if t >= 22.6 and t < 25.4 then
		local k = 1 - (1 - math.clamp((t - 22.6) / 1.5, 0, 1)) ^ 2
		local p = PAT0:Lerp(PAT1, k)
		pat:PivotTo(CFrame.lookAt(p, p - s8))
	else pat:PivotTo(CFrame.new(PARK)) end
	-- auto de Max llega
	if t < 29.9 then amax:PivotTo(CFrame.new(PARK))
	elseif t < 32.2 then
		local k = 1 - (1 - math.clamp((t - 29.9) / 2.3, 0, 1)) ^ 2.2
		local p = AUTO0:Lerp(AUTO1, k)
		local cab = (t > 31.6 and t < 32.2) and CFrame.Angles(math.rad(-1.5) * math.sin((t - 31.6) * 10), 0, 0) or CFrame.new()
		amax:PivotTo(CFrame.lookAt(p, p - p2) * cab)
	else amax:PivotTo(AMAXCF) end
	-- Lambo: visible en actos 1 y 3; tiembla al no prender
	if (t >= 14 and t < 29.9) then lambo:PivotTo(CFrame.new(PARK))
	else
		local cf = LAMBOCF
		if t >= 50.9 and t < 54.6 then
			local a = (t < 52.2) and 1 or 0.55
			cf = cf * CFrame.new(math.sin(t * 61) * 0.06 * a, math.abs(math.sin(t * 37)) * 0.1 * a, 0) * CFrame.Angles(math.sin(t * 47) * 0.015 * a, 0, math.sin(t * 53) * 0.02 * a)
		end
		lambo:PivotTo(cf)
	end
	local humo = (t >= 51.0 and t < 54.8)
	for _, pe in ipairs(escapes) do pe.Rate = humo and ((math.floor(t * 3) % 2 == 0) and 30 or 6) or 0 end
	-- llaves se balancean
end

-- ===== funciones de posición =====
local F = {}
F.Max = function(t)
	if t < 1.0 then return camina(MIN, M1, 0, 1.0, t, -n2) end
	if t < 14 then
		local cf = fijo(M1, -n2)
		if t >= 12.6 and t < 14 then cf = cf * CFrame.new(0, -0.05, 0) end
		return cf
	end
	if t < 17.2 then return sentado("Max", BMAX, FB) end
	if t < 17.45 then return camina(V(BMAX.X, 0, BMAX.Z), BPIE, 17.2, 17.45, t, FB) end
	if t < 20 then return fijo(BPIE, FB) end
	if t < 22.6 then return fijo(KMAX, n2) end
	if t < 24.2 then
		local k = 1 - (1 - math.clamp((t - 22.6) / 1.5, 0, 1)) ^ 2
		local p = PAT0:Lerp(PAT1, k)
		return CFrame.lookAt(p + V(0, 0.58, 0), p + V(0, 0.58, 0) - s8)
	end
	if t < 24.3 then return fijo(MPUERTA, -n8) end
	if t < 25.4 then return fijo(MPUERTA, -n8) end
	if t < 30 then return fijo(KMAX, n2) end
	return CFrame.new(PARK)
end
F.MaxTraje = function(t)
	if t < 29.9 then return CFrame.new(PARK) end
	if t < 32.6 then
		local k = 1 - (1 - math.clamp((t - 29.9) / 2.3, 0, 1)) ^ 2.2
		local p = AUTO0:Lerp(AUTO1, k)
		local cf = CFrame.lookAt(p, p - p2)
		return sentado("MaxTraje", asientoAuto(cf), -p2)
	end
	if t < 33.2 then
		local s = asientoAuto(AMAXCF)
		return arco(V(s.X, 1.2, s.Z), MBAJA, 1.2, 32.6, 0.6, t, p2)
	end
	if t < 40.4 then
		if t < 34.4 then return fijo(MBAJA, p2) end
		local cf = fijo(MBAJA, p2 + n2 * 0.25)
		return cf
	end
	if t < 42.8 then return ruta({MBAJA, MPASO, KCLI}, 40.4, 42.8, t) end
	return fijo(KCLI, -n2)
end
F.Luna = function(t)
	if t < 3.9 then return CFrame.new(PARK) end
	if t < 4.8 then return ruta({LU0, LUP, LU1}, 3.9, 4.8, t) end
	if t < 14 then
		local cf = fijo(LU1, n2)
		if t >= 8.2 and t < 11.8 then cf = fijo(LU1, n2 - p2 * 0.25) end
		return cf
	end
	if t < 29.9 then return CFrame.new(PARK) end
	if t < 31.4 then return fijo(LBRAD, -p2 + n2 * 0.3) end
	if t < 33.6 then return fijo(LBRAD, p2 + n2 * 0.4) end
	if t < 35.4 then return ruta({LBRAD, LVIA, LFIN}, 33.6, 35.4, t) end
	if t < 40.4 then return fijo(LFIN, MBAJA - LFIN) end
	if t < 55 then return fijo(LFIN, p2 - n2 * 0.3) end
	return CFrame.new(PARK)
end
F.Brad = function(t)
	if t < 3.9 then return CFrame.new(PARK) end
	if t < 5.0 then return ruta({BR0, BRP, BR1}, 3.9, 5.0, t) end
	if t < 14 then
		if t >= 10.6 and t < 13.8 then return fijo(BR1, n2 + p2 * 0.2) end
		return fijo(BR1, n2)
	end
	if t < 29.9 then return CFrame.new(PARK) end
	if t < 31.4 then return fijo(BRLAMBO, -p2) end
	if t < 49.6 then
		if t < 40.4 then return fijo(BRLAMBO, p2 + n2 * 0.3) end
		return fijo(BRLAMBO, -p2)
	end
	return sentado("Brad", asientoAuto(lambo:GetPivot()), n2)
end
F.Sofi = function(t)
	if t < 20 or t >= 55 then return CFrame.new(PARK) end
	if t >= 42.8 then return fijo(KSOFI, n2 + p2 * 0.05) end
	return fijo(KSOFI, n2)
end
for nm, f in pairs(F) do act[nm].f = f end

-- ===== eventos =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
local function a(t, nm, cual, loop) ev(t, function() anim(nm, cual, loop) end) end
for _, nm in ipairs({"Max", "MaxTraje", "Luna", "Brad", "Sofi"}) do a(0, nm, "idle") end
-- acto 1
a(0, "Max", "walk") a(1.0, "Max", "idle") a(4.4, "Max", "point", false) a(5.2, "Max", "idle")
a(3.9, "Luna", "walk") a(4.8, "Luna", "idle") a(3.9, "Brad", "walk") a(5.0, "Brad", "idle")
a(5.7, "Brad", "point", false) a(6.6, "Brad", "idle") a(8.3, "Luna", "wave", false) a(9.4, "Luna", "idle")
a(10.6, "Brad", "wave") a(12.3, "Brad", "laugh") a(13.8, "Brad", "idle")
ev(12.8, function() soltar(ramo1) end)
ev(13.9, function() lluvia(true) end)
-- banca
a(13.9, "Max", "sit") a(17.2, "Max", "idle") a(17.45, "Max", "wave", false) a(18.3, "Max", "point", false) a(19.4, "Max", "idle")
ev(20.0, function() lluvia(false) end)
-- montaje
a(20.0, "Max", "cheer") a(20.0, "Sofi", "idle") a(22.6, "Max", "idle") a(24.4, "Max", "point") a(25.4, "Max", "idle")
a(26.2, "Sofi", "point", false) a(27.0, "Sofi", "idle") a(28.6, "Max", "wave", false) a(29.4, "Max", "idle") 
-- acto 3
a(29.9, "MaxTraje", "sit") a(32.6, "MaxTraje", "jump", false) a(33.2, "MaxTraje", "idle")
a(29.9, "Brad", "wave") a(31.4, "Brad", "idle") a(29.9, "Luna", "idle")
a(33.6, "Luna", "walk") a(35.4, "Luna", "idle") a(35.9, "Luna", "wave", false) a(37.0, "Luna", "idle")
a(40.4, "MaxTraje", "walk") a(42.8, "MaxTraje", "idle") a(43.4, "MaxTraje", "point", false) a(44.3, "MaxTraje", "idle")
a(42.8, "Sofi", "idle") a(47.0, "Sofi", "cheer", false) a(48.2, "Sofi", "laugh") a(48.2, "MaxTraje", "laugh")
a(47.6, "Luna", "point", false) a(48.6, "Luna", "idle")
a(40.4, "Brad", "wave")
a(49.6, "Brad", "sit")
ev(32.7, function() -- Max saca un ramo nuevo del auto
	local r, rp = ramo("MaxTraje", "RamoNuevo")
	act.ramo2, act.ramo2p = r, rp
end)
ev(46.8, function()
	local r = act.ramo2 if not r then return end
	local sh = act.Sofi.m.RightHand
	soltar(r, nil, sh, CFrame.new(0, -sh.Size.Y / 2, -0.5) * CFrame.Angles(math.rad(-70), 0, 0))
end)
ev(55.0, function() if act.ramo2p then for _, x in ipairs(act.ramo2p) do x.Transparency = 1 end end end)
table.sort(eventos, function(x, y) return x.t < y.t end)

-- ===== reloj =====
local siguiente, nplano = 1, 0
local hecho = false
RunService.Heartbeat:Connect(function()
	local t = ahora()
	while siguiente <= #eventos and t >= eventos[siguiente].t do
		local e = eventos[siguiente] siguiente = siguiente + 1
		local ok, err = pcall(e.fn) if not ok then warn("Evento " .. e.t .. ": " .. tostring(err)) end
	end
	local ok, err = pcall(props, math.max(t, 0))
	if not ok then warn("props: " .. tostring(err)) end
	for nm, o in pairs(act) do
		if type(o) == "table" and o.f and o.hrp and o.hrp.Parent and o.hrp.Anchored then
			local ok2, cf = pcall(o.f, math.max(t, 0))
			if ok2 then o.hrp.CFrame = cf + V(0, o.alt, 0) else warn(nm .. ": " .. tostring(cf)) o.f = nil end
		end
	end
	if t >= 0 then
		local P = Planos.planos
		while nplano < #P and t >= P[nplano + 1].t0 do
			nplano = nplano + 1
			Cue:FireAllClients(nplano)
			print(string.format("SHOT %d %.2f %.2f", nplano, P[nplano].t0, P[nplano].t1))
		end
		if t >= Planos.total and not hecho then hecho = true print("DONE") end
	end
end)

Listo.OnServerEvent:Connect(function()
	if T0 == math.huge then
		T0 = workspace:GetServerTimeNow() + 1.0
		workspace:SetAttribute("T0Robux", T0)
		print("READY T0 fijado")
	end
end)
print("DIRECTOR listo")
