-- Director del short "Tipos de jugadores en una cita" (Script en ServerScriptService/Director_ShortCita)
-- Café frente a la panadería (SetCafe) + entrada de la Casa2. Max es el mesero; Mía es la cita.
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local carpeta = RS:WaitForChild("ShortCita")
local Planos = require(carpeta:WaitForChild("Planos"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
Players.CharacterAutoLoads = false
local V = Vector3.new
local C3 = Color3.fromRGB
local T0 = math.huge
local function ahora() if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end
local rng = Random.new(11)

-- ===== marcas =====
local Y0 = 0.2
local M, D, W, K = V(33, Y0, -9.1), V(33, Y0, -2.9), V(36.4, Y0, -7.4), V(41.0, Y0, -5.0)
local MI = V(26.5, Y0, -9.1)            -- entrada/salida de Mía
local MAXE = V(35.4, Y0, -4.2)          -- Max junto a Pancho
local RS0 = V(31.5, 0, 10.6)            -- Rico baja del helicóptero
local KW1, KH, KX, KP = V(36.6, Y0, -4.4), V(37.2, Y0, -10.8), V(37.3, Y0, -7.4), V(39.5, Y0, -6.9)
local LI = V(26.5, Y0, -2.9)            -- entrada de Leo
local PARK = V(0, -300, 0)
-- final: los 4 rechazados alrededor de la Mesa1
local RE, KE, PE, XE = D, M, V(29.9, Y0, -6), V(36.1, Y0, -6)
local MW, MB = V(37.4, Y0, -10.6), V(35.7, Y0, -8.6)
local MFD = V(0.35, 0, -1).Unit             -- Max mira a cámara
local MLIE = MB + MFD * 1.9
local XP, XM, ZP, ZM = V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1)
local WF = V(-1, 0, -0.3)
-- Casa2: escalón (36.3, 0.3, 36.8); n = hacia la calle, u = hacia la puerta, p = costado
local n2 = V(-0.74, 0, -0.67).Unit
local u2, p2 = -n2, V(0.67, 0, -0.74).Unit
local E2 = V(36.3, 0, 36.8) + n2 * 1.7
local LS = E2 + n2 * 6.5
local MS, ME = LS + p2 * 1.8, E2 + p2 * 1.8
local LIE = E2 + u2 * 1.5

-- ===== preparación =====
for _, nm in ipairs({"Actores", "PropsShort"}) do local x = workspace:FindFirstChild(nm) if x then x:Destroy() end end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local Pf = Instance.new("Folder") Pf.Name = "PropsShort" Pf.Parent = workspace
local ANIM6 = {idle = 180435571, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, jump = 125750702, fall = 180436148, walk = 180426354}
local ANIM15 = {idle = 507766388, walk = 507777826, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, jump = 507765000, fall = 507767968}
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
local function preparar(nombre)
	local m = SS.Reparto[nombre]:Clone()
	caraRoblox(m)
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
local function congelar(nm) local o = act[nm] if o and o.actual then o.actual:AdjustSpeed(0) end end

-- ===== utilidades =====
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function fijo(pos, mira) return CFrame.lookAt(pos, pos + (mira or ZM)) end
local function camina(a, b, t0, t1, t, mira)
	local k = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local p = a:Lerp(b, k)
	local dir = mira or ((b - a) * V(1, 0, 1))
	if dir.Magnitude < 0.01 then dir = ZM end
	return CFrame.lookAt(p, p + dir.Unit)
end
local function arco(p0, p1, h, t0, dur, t, mira)
	local k = math.clamp((t - t0) / dur, 0, 1)
	local p = p0:Lerp(p1, k) + V(0, 4 * h * k * (1 - k), 0)
	return CFrame.lookAt(p, p + (mira or ZM)), k
end
local function parte(par, nm, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = nm x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = false x.CanQuery = false x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local function vert(p) return CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2) end
local function pegar(nm, base, x, off) -- suelda un prop a una parte del actor
	local m = act[nm].m local bp = m:FindFirstChild(base)
	x.Anchored = false x.Massless = true x.CanCollide = false
	x.CFrame = bp.CFrame * off x.Parent = m
	local w = Instance.new("WeldConstraint") w.Part0 = bp w.Part1 = x w.Parent = x
	return x
end
-- burbujas de emoji (texto girado 90° porque la cámara va girada)
local burbujas = {}
local scP, luzP
local function burbuja(adornee, texto, t0, t1, alto)
	local b = Instance.new("BillboardGui") b.Adornee = adornee b.AlwaysOnTop = true b.LightInfluence = 0
	b.Size = UDim2.fromScale(2.2, 2.2 * math.max(1, utf8.len(texto) * 0.42)) b.StudsOffsetWorldSpace = V(0, alto or 2.4, 0) b.Enabled = false
	local l = Instance.new("TextLabel") l.AnchorPoint = Vector2.new(0.5, 0.5) l.Position = UDim2.fromScale(0.5, 0.5)
	local r = math.max(1, utf8.len(texto) * 0.42)
	l.Size = UDim2.fromScale(r, 1 / r) l.Rotation = 90 l.BackgroundTransparency = 1 l.Text = texto l.TextScaled = true
	l.Font = Enum.Font.FredokaOne l.TextColor3 = C3(255, 255, 255) l.TextStrokeTransparency = 0 l.TextStrokeColor3 = C3(20, 20, 20) l.Parent = b
	b.Parent = Pf
	table.insert(burbujas, {g = b, t0 = t0, t1 = t1})
end
local visibles = {}
local function ver(x, ...) table.insert(visibles, {p = x, r = {...}}) return x end

-- ===== actores =====
for _, nm in ipairs({"Max", "Mia", "Pancho", "Rico", "Kevin", "Pixel", "Leo"}) do preparar(nm) end

-- ===== props del set =====
local TOP = Y0 + 2.81
parte(Pf, "MesaMarca", V(0.2, 0.2, 0.2), CFrame.new(33, 2.9, -6), C3(255, 255, 255)).Transparency = 1
local cuenta = parte(Pf, "Cuenta", V(0.62, 0.08, 0.92), CFrame.new(33, TOP + 0.04, -5.0), C3(35, 25, 20), Enum.Material.Leather)
parte(cuenta, "Papel", V(0.5, 0.02, 0.7), CFrame.new(33, TOP + 0.09, -5.0), C3(250, 250, 245))
ver(cuenta, 4.8, 10, 35.95, 37.1, 45.2, 46.0, 57.5, 99) ver(cuenta.Papel, 4.8, 10, 35.95, 37.1, 45.2, 46.0, 57.5, 99)
local monedas = {}
for i = 1, 3 do table.insert(monedas, ver(parte(Pf, "Moneda" .. i, V(0.1, 0.42, 0.42), vert(V(33.25 + i * 0.12, TOP + 0.05 + i * 0.1, -6.9)), C3(255, 205, 40), Enum.Material.Neon, CYL), 8.7, 10)) end
local servis = {}
for i, z in ipairs({-6.8, -5.3}) do
	local s = parte(Pf, "Servilleta", V(0.6, 0.04, 0.6), CFrame.new(32.3 + i * 0.4, TOP + 0.03, z) * CFrame.Angles(0, 0.3 * i, 0), C3(250, 250, 250))
	table.insert(servis, ver(s, 0, 13.5))
end
local plato = ver(parte(Pf, "Plato", V(0.08, 1.2, 1.2), vert(V(33, TOP + 0.05, -4.7)), C3(250, 250, 250), Enum.Material.SmoothPlastic, CYL), 16.0, 18.0)
local pan = ver(parte(Pf, "Pan", V(0.45, 0.25, 0.3), CFrame.new(33, TOP + 0.2, -4.7), C3(205, 140, 70), Enum.Material.SmoothPlastic, BALL), 16.0, 18.0)
local tarjeta = ver(parte(Pf, "Precio", V(0.06, 0.45, 0.7), CFrame.new(32.55, TOP + 0.3, -4.75), C3(255, 250, 235)), 16.0, 18.0)
local sgp = Instance.new("SurfaceGui") sgp.Face = Enum.NormalId.Left sgp.CanvasSize = Vector2.new(140, 90) sgp.Parent = tarjeta
local tp = Instance.new("TextLabel") tp.Size = UDim2.fromScale(1, 1) tp.BackgroundTransparency = 1 tp.Text = "R$1" tp.Font = Enum.Font.FredokaOne tp.TextScaled = true tp.TextColor3 = C3(200, 40, 40) tp.Parent = sgp
local vaso = ver(parte(Pf, "Bebida", V(0.75, 0.42, 0.42), vert(V(33.5, TOP + 0.38, -7.2)), C3(255, 140, 180), Enum.Material.Glass, CYL), 18.3, 31.6)
ver(parte(vaso, "Pajita", V(0.07, 0.7, 0.07), CFrame.new(33.55, TOP + 0.9, -7.2) * CFrame.Angles(0, 0, 0.2), C3(255, 255, 255)), 18.3, 31.6)
local monL = ver(parte(Pf, "MonedaLeo", V(0.1, 0.45, 0.45), vert(V(33.3, TOP + 0.05, -4.6)), C3(255, 205, 40), Enum.Material.Neon, CYL), 45.2, 46.0)
-- desorden final en las 4 mesas
local function desorden(x, z, sem)
	local r = Random.new(sem)
	local tops = TOP
	local v = parte(Pf, "VasoTirado", V(0.75, 0.42, 0.42), CFrame.new(x + r:NextNumber(-0.8, 0.8), tops + 0.21, z + r:NextNumber(-0.8, 0.8)) * CFrame.Angles(0, r:NextNumber(0, 6), 0), C3(255, 140, 180), Enum.Material.Glass, CYL)
	local hasta = (x == 33) and 55.4 or 99
	ver(v, 54, hasta)
	local ch = parte(Pf, "Charco", V(0.04, 1.1, 0.8), vert(v.Position + V(0.5, -0.19, 0)), C3(255, 150, 190), Enum.Material.Glass, CYL) ch.Transparency = 0.3 ver(ch, 54, hasta)
	for i = 1, 5 do ver(parte(Pf, "Miga", V(0.12, 0.08, 0.12), CFrame.new(x + r:NextNumber(-1.2, 1.2), tops + 0.04, z + r:NextNumber(-1.2, 1.2)), C3(190, 130, 70)), 54, hasta) end
	for i = 1, 2 do ver(parte(Pf, "ServiSucia", V(0.6, 0.04, 0.6), CFrame.new(x + r:NextNumber(-1, 1), tops + 0.03, z + r:NextNumber(-1, 1)) * CFrame.Angles(0, r:NextNumber(0, 6), r:NextNumber(-0.1, 0.1)), C3(235, 230, 215)), 54, hasta) end
	ver(parte(Pf, "PlatoSucio", V(0.08, 1.2, 1.2), vert(V(x + r:NextNumber(-0.6, 0.6), tops + 0.05, z + r:NextNumber(-0.6, 0.6))), C3(240, 240, 240), Enum.Material.SmoothPlastic, CYL), 54, hasta)
end
desorden(33, -6, 1) desorden(28.5, -12.5, 2) desorden(28, 0.5, 3) desorden(37.5, 2.5, 4)

-- props en manos
local function hand(nm, lado) local o = act[nm] if o.r15 then return lado .. "Hand" end return lado .. " Arm" end
local function soldar(bp, x, cf, par)
	x.Anchored = false x.Massless = true x.CanCollide = false x.CanQuery = false
	x.CFrame = cf x.Parent = par or bp.Parent
	local w = Instance.new("WeldConstraint") w.Part0 = bp w.Part1 = x w.Parent = x
	return x
end
local function nueva(nm, s, c, mat, shape)
	local x = Instance.new("Part") x.Name = nm x.Size = s x.Color = c x.Material = mat or Enum.Material.SmoothPlastic
	x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth if shape then x.Shape = shape end return x
end
local function bandeja()
	local m = act.Max.m
	for _, x in ipairs(m:GetChildren()) do if x.Name == "Bandeja" or x.Name == "VasoBandeja" then x:Destroy() end end
	local arm = m:FindFirstChild("Left Arm")
	local pos = (arm.CFrame * CFrame.new(0, -1.05, -0.65)).Position
	local b = soldar(arm, nueva("Bandeja", V(0.1, 1.7, 1.7), C3(190, 192, 198), Enum.Material.Metal, CYL), CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2))
	local vb = soldar(b, nueva("VasoBandeja", V(0.75, 0.42, 0.42), C3(255, 140, 180), Enum.Material.Glass, CYL), CFrame.new(pos + V(0.2, 0.43, 0)) * CFrame.Angles(0, 0, math.pi / 2))
	return b, vb
end
local bandejaP, vasoB = bandeja()
ver(vasoB, 0, 18.3)
local telR = Instance.new("Part") telR.Name = "TelRico" telR.Size = V(0.12, 0.85, 0.48) telR.Color = C3(20, 20, 24)
pegar("Rico", hand("Rico", "Right"), telR, CFrame.new(0, -0.35, -0.35))
local scr = Instance.new("Part") scr.Name = "Pantalla" scr.Size = V(0.02, 0.75, 0.4) scr.Color = C3(120, 220, 255) scr.Material = Enum.Material.Neon
pegar("Rico", hand("Rico", "Right"), scr, CFrame.new(-0.07, -0.35, -0.35))
ver(telR, 16.7, 18.1, 55.4, 99) ver(scr, 16.7, 18.1, 55.4, 99)
-- consola portátil de Pixel: brazos fijos (los reales se ocultan) sosteniendo la consola con la pantalla hacia arriba
local consola = {}
do
	local m = act.Pixel.m
	local hrp, ut = m.HumanoidRootPart, m.UpperTorso
	local L, U = hrp.CFrame.LookVector, hrp.CFrame.UpVector
	local Rt = hrp.CFrame.RightVector
	local manga, piel = m.RightUpperArm.Color, m.RightHand.Color
	for _, n in ipairs({"LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand"}) do
		local p = m:FindFirstChild(n) if p then p.Transparency = 1 for _, d in ipairs(p:GetChildren()) do if d:IsA("Decal") then d.Transparency = 1 end end end
	end
	local centro = ut.Position + L * 1.05 - U * 0.45
	base = CFrame.lookAt(centro, centro + U, -L) -- frente (-Z) mira arriba; Y apunta hacia Pixel
	local function c(nm, sz, off, col, mat)
		local x = soldar(ut, nueva(nm, sz, col, mat), base * off, m) table.insert(consola, x) return x
	end
	c("Consola", V(1.3, 0.64, 0.14), CFrame.new(), C3(45, 45, 52))
	local pantalla = c("PantallaP", V(0.92, 0.52, 0.02), CFrame.new(0, 0, -0.08), C3(90, 230, 255), Enum.Material.Neon)
	c("MandoIzq", V(0.32, 0.64, 0.18), CFrame.new(-0.8, 0, 0), C3(0, 160, 255))
	c("MandoDer", V(0.32, 0.64, 0.18), CFrame.new(0.8, 0, 0), C3(255, 70, 70))
	c("Stick", V(0.13, 0.13, 0.13), CFrame.new(-0.8, 0.12, -0.12), C3(30, 30, 30))
	c("Boton", V(0.11, 0.11, 0.11), CFrame.new(0.8, 0.12, -0.12), C3(255, 230, 80), Enum.Material.Neon)
	luzP = Instance.new("PointLight") luzP.Color = C3(90, 230, 255) luzP.Range = 7 luzP.Brightness = 2 luzP.Parent = pantalla
	scP = pantalla
	local function tramo(nm, a, b, w, col)
		local mid = (a + b) / 2
		local cf = CFrame.lookAt(mid, b) * CFrame.Angles(-math.pi / 2, 0, 0)
		return soldar(ut, nueva(nm, V(w, (b - a).Magnitude + w * 0.6, w), col), cf, m)
	end
	for _, lado in ipairs({-1, 1}) do
		local hombro = ut.Position + Rt * lado * 1.5 + U * 0.55
		local codo = hombro + L * 0.55 - U * 1.05 + Rt * lado * 0.05
		local mano = centro + Rt * lado * 0.95 + U * 0.05
		tramo("BrazoFalso", hombro, codo, 0.95, manga)
		tramo("AntebrazoFalso", codo, mano, 0.85, manga)
		soldar(ut, nueva("ManoFalsa", V(0.6, 0.6, 0.6), piel), CFrame.new(mano), m)
	end
end
local function ramo(nm)
	local h = act[nm].m[hand(nm, "Right")]
	local bcf = h.CFrame * CFrame.new(0, -0.4, -0.45) * CFrame.Angles(math.rad(-70), 0, 0)
	local base = soldar(h, nueva((nm == "Leo") and "Ramo" or "RamoMia", V(0.3, 1.1, 0.3), C3(70, 150, 70), Enum.Material.Grass), bcf)
	local fl = {base, soldar(h, nueva("Papel", V(0.75, 0.6, 0.75), C3(255, 235, 245), nil, BALL), bcf * CFrame.new(0, 0.45, 0))}
	local cols = {C3(255, 60, 90), C3(255, 120, 170), C3(255, 210, 60), C3(220, 60, 120), C3(255, 90, 60)}
	for i = 1, 5 do
		local ang = i / 5 * math.pi * 2
		table.insert(fl, soldar(h, nueva("Flor", V(0.34, 0.34, 0.34), cols[i], nil, BALL), bcf * CFrame.new(math.cos(ang) * 0.22, 0.74, math.sin(ang) * 0.22)))
	end
	table.insert(fl, soldar(h, nueva("Flor", V(0.36, 0.36, 0.36), C3(255, 40, 70), nil, BALL), bcf * CFrame.new(0, 0.86, 0)))
	return fl
end
for _, x in ipairs(ramo("Leo")) do ver(x, 37, 39.8) end
for _, x in ipairs(ramo("Mia")) do ver(x, 39.8, 54) end
local monM = Instance.new("Part") monM.Name = "MonedaMax" monM.Shape = CYL monM.Size = V(0.1, 0.5, 0.5) monM.Color = C3(255, 205, 40) monM.Material = Enum.Material.Neon
pegar("Max", "Right Arm", monM, CFrame.new(0, -1.1, -0.15) * CFrame.Angles(0, math.pi / 2, 0)) ver(monM, 46.0, 48.0)
local trapo = Instance.new("Part") trapo.Name = "Trapo" trapo.Size = V(0.5, 0.1, 0.6) trapo.Color = C3(240, 200, 90) trapo.Material = Enum.Material.Fabric
pegar("Max", "Right Arm", trapo, CFrame.new(0, -1.1, -0.1)) ver(trapo, 54, 99)

-- burbujas
burbuja(act.Pancho.m.Head, "📶❌", 6.2, 10.0)
burbuja(act.Mia.m.Head, "🙄", 8.6, 10.0)
burbuja(act.Rico.m.Head, "😎", 14.8, 15.9)
burbuja(act.Kevin.m.Head, "💢", 19.3, 21.0)
burbuja(act.Kevin.m.Head, "💢", 24.9, 27.0)
burbuja(act.Max.m.Head, "😱", 24.3, 25.6)
burbuja(act.Mia.m.Head, "💬", 28.0, 30.6)
burbuja(act.Pixel.m.Head, "GG! 🏆", 33.8, 35.6)
burbuja(act.Pixel.m.Head, "❓", 36.2, 37.0)
burbuja(act.Mia.m.Head, "❤️", 39.9, 41.2)
burbuja(act.Max.m.Head, "👍", 46.2, 48.0)
burbuja(act.Leo.m.Head, "💫", 51.4, 52.6)
burbuja(act.Mia.m.Head, "😂", 52.6, 54.0)
burbuja(act.Leo.m.Head, "😂", 53.0, 54.0)
burbuja(act.Kevin.m.Head, "💢", 55.7, 57.6)
for _, nm in ipairs({"Pancho", "Rico", "Kevin", "Pixel"}) do burbuja(act[nm].m.Head, "📶❌", 57.8, 99) end
burbuja(act.Max.m.Head, "😑", 58.9, 59.7)
burbuja(act.Max.m.Head, "💫", 60.3, 99)

-- helicóptero
local heli = Instance.new("Model") heli.Name = "Heli" heli.Parent = Pf
local hp = {}
local function hpart(nm, s, rel, c, mat, shape, rotor)
	local x = parte(heli, nm, s, rel, c, mat, shape)
	table.insert(hp, {p = x, rel = rel, rotor = rotor}) return x
end
local cab = hpart("Cabina", V(6, 3.4, 3.6), CFrame.new(0, 2.5, 0), C3(25, 25, 30))
hpart("Vidrio", V(3.2, 3.0, 3.4), CFrame.new(-3.0, 2.6, 0), C3(120, 190, 255), Enum.Material.Glass, BALL).Transparency = 0.25
hpart("Franja", V(6.05, 0.4, 3.65), CFrame.new(0, 2.2, 0), C3(230, 185, 50), Enum.Material.Foil)
hpart("Cola", V(6, 0.9, 0.9), CFrame.new(5.8, 3.0, 0), C3(25, 25, 30))
hpart("Aleta", V(1.2, 2.0, 0.25), CFrame.new(8.5, 3.9, 0), C3(230, 185, 50), Enum.Material.Foil)
hpart("Mastil", V(1.0, 0.35, 0.35), CFrame.new(0, 4.7, 0) * CFrame.Angles(0, 0, math.pi / 2), C3(60, 60, 65), Enum.Material.Metal, CYL)
hpart("Aspa1", V(12, 0.12, 0.6), CFrame.new(0, 5.2, 0), C3(40, 40, 44), Enum.Material.Metal, nil, "y")
hpart("Aspa2", V(0.6, 0.12, 12), CFrame.new(0, 5.2, 0), C3(40, 40, 44), Enum.Material.Metal, nil, "y")
hpart("RotorCola", V(0.15, 2.2, 0.3), CFrame.new(8.6, 3.7, 0.35), C3(40, 40, 44), Enum.Material.Metal, nil, "z")
for _, sz in ipairs({-1.6, 1.6}) do
	hpart("Patin", V(7, 0.25, 0.25), CFrame.new(0, 0.15, sz), C3(50, 50, 55), Enum.Material.Metal)
	for _, sx in ipairs({-1.8, 1.8}) do hpart("Soporte", V(0.25, 1.3, 0.25), CFrame.new(sx, 0.85, sz), C3(50, 50, 55), Enum.Material.Metal) end
end
local sgH = Instance.new("SurfaceGui") sgH.Face = Enum.NormalId.Front sgH.CanvasSize = Vector2.new(600, 340) sgH.Parent = cab
local tH = Instance.new("TextLabel") tH.Size = UDim2.fromScale(1, 0.5) tH.Position = UDim2.fromScale(0, 0.05) tH.BackgroundTransparency = 1 tH.Text = "RICO $" tH.Font = Enum.Font.FredokaOne tH.TextScaled = true tH.TextColor3 = C3(255, 215, 70) tH.Parent = sgH
local polvo = parte(Pf, "Polvo", V(1, 1, 1), CFrame.new(31, 0.3, 13.5), C3(255, 255, 255)) polvo.Transparency = 1
local pe = Instance.new("ParticleEmitter") pe.Color = ColorSequence.new(C3(220, 210, 190)) pe.Size = NumberSequence.new(1.2, 3.5)
pe.Transparency = NumberSequence.new(0.4, 1) pe.Speed = NumberRange.new(10, 16) pe.SpreadAngle = Vector2.new(180, 10) pe.Lifetime = NumberRange.new(0.8, 1.4)
pe.Rate = 0 pe.Parent = polvo
local HB = V(31, 0, 13.5)
local function heliCF(t)
	if t < 9.8 or t > 18.2 then return CFrame.new(PARK) end
	local k = suave((t - 10.0) / 2.3)
	local y = 26 * (1 - k)
	local tilt = (1 - k) * 0.12 * math.sin(t * 2.5)
	return CFrame.new(HB + V(0, y, 0)) * CFrame.Angles(tilt, 0, tilt * 0.5)
end

-- ===== props por cuadro =====
local volaron = false
local function props(t)
	for _, e in ipairs(visibles) do
		local on = false
		for i = 1, #e.r, 2 do if t >= e.r[i] and t < e.r[i + 1] then on = true end end
		if e.p.Parent then e.p.Transparency = on and (e.p.Name == "Charco" and 0.3 or (e.p.Name == "Bebida" and 0.1 or 0)) or 1 end
	end
	for _, b in ipairs(burbujas) do b.g.Enabled = t >= b.t0 and t < b.t1 end
	sgp.Enabled = t >= 16.0 and t < 18.0
	luzP.Brightness = 1.5 + 0.8 * math.sin(t * 9)
	-- helicóptero
	local base = heliCF(t)
	local ang = t * 26
	for _, h in ipairs(hp) do
		local cf = base * h.rel
		if h.rotor == "y" then cf = base * CFrame.new(h.rel.Position) * CFrame.Angles(0, ang, 0) * h.rel.Rotation
		elseif h.rotor == "z" then cf = base * CFrame.new(h.rel.Position) * CFrame.Angles(0, 0, ang * 1.6) end
		h.p.CFrame = cf
	end
	pe.Rate = (t > 10.6 and t < 14) and 60 or 0
	-- servilletas vuelan con el viento
	if t >= 11.2 and not volaron then
		volaron = true
		for _, s in ipairs(servis) do
			s.Anchored = false s.CanCollide = true
			s.AssemblyLinearVelocity = V(rng:NextNumber(-4, 4), rng:NextNumber(14, 20), rng:NextNumber(-18, -12))
			s.AssemblyAngularVelocity = V(rng:NextNumber(-12, 12), rng:NextNumber(-12, 12), rng:NextNumber(-12, 12))
		end
	end
end

-- ===== funciones de posición =====
local F = {}
local function lag(pos, mira, t, t0)
	local paso = math.floor((t - t0) / 0.22)
	local off = (paso % 3 == 1) and V(0.45, 0, 0) or ((paso % 5 == 3) and V(-0.3, 0, 0.2) or V(0, 0, 0))
	return fijo(pos + off, mira)
end
F.Mia = function(t)
	if t < 2.4 then local cf = camina(MI, M, 0, 2.4, t) if t > 2.1 then return fijo(M, ZP) end return cf end
	if t < 31.6 then return fijo(M, ZP) end
	if t < 33.8 then return camina(M, MI + V(-1.5, 0, -1), 31.6, 33.8, t) end
	if t < 37 then return CFrame.new(PARK) end
	if t < 48 then return fijo(M, ZP) end
	if t < 50.9 then return camina(MS, ME, 48, 50.9, t, u2) end
	if t < 51.2 then return fijo(ME, u2) end
	if t < 54 then return fijo(ME, (LIE - ME) * V(1, 0, 1) + (-p2)) end
	return CFrame.new(PARK)
end
F.Max = function(t)
	if t < 0.6 then return fijo(K, XM) end
	if t < 2.6 then return camina(K, W, 0.6, 2.6, t) end
	if t < 6.8 then return fijo(W, WF) end
	if t < 7.2 then return camina(W, MAXE, 6.8, 7.2, t) end
	if t < 10 then return fijo(MAXE, V(-2.2, 0, 0.9)) end
	if t < 20.6 then
		local cf = fijo(W, WF)
		if t > 11.0 and t < 12.6 then cf = cf * CFrame.Angles(0, 0, math.sin(t * 22) * 0.12) * CFrame.new(0, 0, math.sin(t * 9) * 0.25) end
		return cf
	end
	if t < 22.4 then return camina(W, K, 20.6, 22.4, t) end
	if t < 24.2 then return fijo(K, XP) end
	if t < 24.3 then return fijo(K, XM) end
	if t < 24.8 then return (arco(K, K, 1.2, 24.3, 0.5, t, XM)) end
	if t < 27 then return fijo(K, XM) end
	if t < 37 then return fijo(W, WF) end
	if t < 43.6 then return fijo(K, XM) end
	if t < 45.2 then return camina(K, W, 43.6, 45.2, t) end
	if t < 48 then return fijo(W, WF) end
	if t < 54 then return CFrame.new(PARK) end
	if t < 55.4 then return fijo(W, V(-3.4, 0, 1.4)) end
	if t < 57.0 then return fijo(MW, V(-1, 0, 0.5)) end
	if t < 57.5 then return camina(MW, MB, 57.0, 57.5, t) end
	if t < 58.8 then return fijo(MB, V(-1, 0, 0.6)) end
	if t < 59.7 then return fijo(MB, MFD) end
	local yl = 1.05 - act.Max.alt
	if t < 60.2 then
		local k = suave((t - 59.7) / 0.5)
		local pos = MB:Lerp(MLIE, k)
		return CFrame.lookAt(pos, pos + MFD) * CFrame.new(0, yl * k, 0) * CFrame.Angles(-k * math.pi / 2, 0, 0)
	end
	return CFrame.lookAt(MLIE, MLIE + MFD) * CFrame.new(0, yl, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
end
F.Pancho = function(t)
	if t >= 55.4 then if t >= 57.8 then return lag(PE, XP, t, 57.8) end return fijo(PE, XP) end
	if t < 3 or t >= 10 then return CFrame.new(PARK) end
	if t >= 6.2 then
		local paso = math.floor((t - 6.2) / 0.22)
		local off = (paso % 3 == 1) and V(0.45, 0, 0) or ((paso % 5 == 3) and V(-0.3, 0, 0.2) or V(0, 0, 0))
		return fijo(D + off, ZM)
	end
	return fijo(D, ZM)
end
F.Rico = function(t)
	if t >= 55.4 then if t >= 57.8 then return lag(RE, ZM, t, 57.9) end return fijo(RE, ZM) end
	if t < 12.4 or t >= 18.2 then return CFrame.new(PARK) end
	if t < 12.6 then return fijo(RS0, ZM) end
	if t < 14.8 then return camina(RS0, D, 12.6, 14.8, t) end
	return fijo(D, ZM)
end
F.Kevin = function(t)
	if t >= 55.4 then if t >= 57.8 then return lag(KE, ZP, t, 58.0) end return fijo(KE, V(0, 0, 1)) end
	if t < 18 or t >= 27 then return CFrame.new(PARK) end
	if t < 21.0 then return fijo(D, ZM) end
	if t < 22.0 then return camina(D, KW1, 21.0, 22.0, t) end
	if t < 23.2 then return camina(KW1, KH, 22.0, 23.2, t) end
	if t < 23.8 then return fijo(KH, (K - KH) * V(1, 0, 1)) end
	if t < 24.0 then return camina(KH, KX, 23.8, 24.0, t) end
	if t < 24.25 then return camina(KX, KP, 24.0, 24.25, t) end
	return fijo(KP, (K - KP) * V(1, 0, 1))
end
F.Pixel = function(t)
	if t >= 55.4 then if t >= 57.8 then return lag(XE, XM, t, 57.85) * CFrame.Angles(math.rad(-7), 0, 0) end return fijo(XE, XM) * CFrame.Angles(math.rad(-7), 0, 0) end
	if t < 27 or t >= 37.2 then return CFrame.new(PARK) end
	if t >= 33.8 and t < 34.4 then return (arco(D, D, 1.4, 33.8, 0.6, t, ZM)) end
	local cf = fijo(D, ZM)
	if t >= 36.2 then cf = cf * CFrame.Angles(0, math.sin((t - 36.2) * 7) * 0.7, 0) end
	if t < 33.8 then cf = cf * CFrame.Angles(math.rad(-7), 0, 0) end
	return cf
end
F.Leo = function(t)
	if t < 37 or t >= 54 then return CFrame.new(PARK) end
	if t < 39 then local cf = camina(LI, D, 37, 39, t) if t > 38.7 then return fijo(D, ZM) end return cf end
	if t < 48 then return fijo(D, ZM) end
	if t < 50.9 then return camina(LS, E2, 48, 50.9, t) end
	local yl = 1.05 - act.Leo.alt
	if t < 51.4 then
		local k = suave((t - 50.9) / 0.5)
		local pos = E2:Lerp(LIE, k)
		return CFrame.lookAt(pos, pos + u2) * CFrame.new(0, yl * k, 0) * CFrame.Angles(-k * math.pi / 2, 0, 0)
	end
	if t < 52.6 then return CFrame.lookAt(LIE, LIE + u2) * CFrame.new(0, yl, 0) * CFrame.Angles(-math.pi / 2, 0, 0) end
	local pie = E2 + u2 * 0.6
	return fijo(pie, ME - pie)
end
for nm, f in pairs(F) do act[nm].f = f end

-- ===== eventos de animación =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
local function a(t, nm, cual, loop) ev(t, function() anim(nm, cual, loop) end) end
for _, nm in ipairs({"Max", "Mia", "Pancho", "Rico", "Kevin", "Pixel", "Leo"}) do a(0, nm, "idle") end
-- Mía
a(0, "Mia", "walk") a(2.2, "Mia", "idle") a(8.4, "Mia", "point", false) a(9.2, "Mia", "idle")
a(18.7, "Mia", "wave", false) a(19.7, "Mia", "idle") a(28.0, "Mia", "wave", false) a(29.2, "Mia", "idle")
a(29.6, "Mia", "point", false) a(30.6, "Mia", "idle") a(31.6, "Mia", "walk") a(33.8, "Mia", "idle") a(37, "Mia", "idle")
a(39.8, "Mia", "cheer", false) a(41.0, "Mia", "laugh") a(45.0, "Mia", "idle") a(48, "Mia", "walk") a(50.9, "Mia", "idle") a(51.4, "Mia", "laugh")
-- Max
a(0.6, "Max", "walk") a(2.6, "Max", "idle") a(4.4, "Max", "point", false) a(5.2, "Max", "idle") a(6.8, "Max", "walk")
a(7.2, "Max", "wave") a(8.4, "Max", "idle") a(15.9, "Max", "point", false) a(16.6, "Max", "idle")
a(18.0, "Max", "point", false) a(18.6, "Max", "idle") a(18.9, "Max", "wave", false) a(19.7, "Max", "idle")
a(20.6, "Max", "walk") a(22.4, "Max", "idle") a(24.3, "Max", "jump", false) a(24.8, "Max", "cheer") a(27, "Max", "idle")
a(35.6, "Max", "point", false) a(36.4, "Max", "idle") a(43.6, "Max", "walk") a(45.2, "Max", "idle") a(46.1, "Max", "cheer", false) a(48, "Max", "idle")
a(54, "Max", "wave") a(55.4, "Max", "idle") a(57.0, "Max", "walk") a(57.5, "Max", "point", false) a(58.2, "Max", "idle") a(59.7, "Max", "fall", false)
a(55.4, "Pancho", "laugh") a(55.4, "Rico", "point") a(55.4, "Kevin", "idle") a(55.7, "Kevin", "point") a(55.4, "Pixel", "idle")
ev(57.8, function() for _, nm in ipairs({"Pancho", "Rico", "Kevin", "Pixel"}) do congelar(nm) end end)
-- Pancho
a(3.2, "Pancho", "laugh") a(4.4, "Pancho", "idle") ev(6.25, function() congelar("Pancho") end)
-- Rico
a(12.6, "Rico", "walk") a(14.8, "Rico", "idle") a(15.0, "Rico", "point", false) a(15.9, "Rico", "idle") a(16.7, "Rico", "point")
-- Kevin
a(21.0, "Kevin", "walk") a(23.2, "Kevin", "idle") a(23.8, "Kevin", "walk") a(24.25, "Kevin", "idle") a(24.9, "Kevin", "point")
-- Pixel
a(33.8, "Pixel", "cheer", false) a(35.6, "Pixel", "idle")
-- Leo
a(37, "Leo", "walk") a(38.7, "Leo", "idle") a(39.2, "Leo", "point", false) a(39.9, "Leo", "idle") a(41.0, "Leo", "laugh") a(45.0, "Leo", "idle")
a(45.5, "Leo", "point", false) a(46.1, "Leo", "idle") a(48, "Leo", "walk") a(50.9, "Leo", "fall", false) a(52.6, "Leo", "idle") a(53.0, "Leo", "laugh")
-- la bandeja de Max se cae
ev(24.35, function()
	for _, x in ipairs({bandejaP, vasoB}) do
		if x.Parent then
			for _, w in ipairs(x:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end
			x.Parent = Pf x.Anchored = false x.CanCollide = true x.Transparency = 0
			x.AssemblyLinearVelocity = V(rng:NextNumber(-2, 2), rng:NextNumber(12, 16), rng:NextNumber(-10, -6))
			x.AssemblyAngularVelocity = V(rng:NextNumber(-15, 15), rng:NextNumber(-15, 15), rng:NextNumber(-15, 15))
		end
	end
end)
ev(27.0, function()
	for _, x in ipairs({bandejaP, vasoB}) do if x.Parent == Pf then x:Destroy() end end
	bandejaP, vasoB = bandeja() vasoB.Transparency = 1
end)
table.sort(eventos, function(x, y) return x.t < y.t end)

-- ===== reloj =====
local siguiente, plano = 1, 0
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
		if o.f and o.hrp.Parent and o.hrp.Anchored then
			local ok2, cf = pcall(o.f, math.max(t, 0))
			if ok2 then o.hrp.CFrame = cf + V(0, o.alt, 0) else warn(nm .. ": " .. tostring(cf)) o.f = nil end
		end
	end
	if t >= 0 then
		local P = Planos.planos
		while plano < #P and t >= P[plano + 1].t0 do
			plano = plano + 1
			Cue:FireAllClients(plano)
			print(string.format("SHOT %d %.2f %.2f", plano, P[plano].t0, P[plano].t1))
		end
		if t >= Planos.total and not hecho then hecho = true print("DONE") end
	end
end)

Listo.OnServerEvent:Connect(function()
	if T0 == math.huge then
		T0 = workspace:GetServerTimeNow() + 1.0
		workspace:SetAttribute("T0Cita", T0)
		print("READY T0 fijado")
	end
end)
print("DIRECTOR listo")
