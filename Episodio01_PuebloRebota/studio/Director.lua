-- Director del Ep. 1 "El pueblo que rebota" (Script en ServerScriptService/Director_Ep01)
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local carpeta = RS:WaitForChild("Ep01")
local Planos = require(carpeta:WaitForChild("Planos"))
local Caras = require(carpeta:WaitForChild("Caras"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
Players.CharacterAutoLoads = false
local V = Vector3.new
local Z, mZ = V(0, 0, 1), V(0, 0, -1)
local T0 = math.huge
local function ahora() if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end

-- ===== preparación lenta =====
local el = workspace:FindFirstChild("Elenco") if el then el:Destroy() end
local old = workspace:FindFirstChild("Actores") if old then old:Destroy() end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local ANIM = {
	R15 = {idle = 507766388, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, dance2 = 507776043, dance3 = 507777268, jump = 507765000, fall = 507767968},
	R6 = {idle = 180435571, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, dance2 = 182435998, dance3 = 182435998, jump = 125750702, fall = 180436148},
}
local act = {}
local function preparar(nombre)
	local m = SS.Reparto[nombre]:Clone()
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = (p == hrp) end end
	local cf, size = m:GetBoundingBox()
	local alt = hrp.Position.Y - (cf.Position.Y - size.Y / 2)
	m.Parent = A
	local r6 = hum.RigType == Enum.HumanoidRigType.R6
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local tracks = {}
	for k, id in pairs(r6 and ANIM.R6 or ANIM.R15) do
		local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
		local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
		if ok and tr then tracks[k] = tr end
	end
	Caras.crear(m)
	local o = {m = m, hrp = hrp, alt = alt, tracks = tracks}
	act[nombre] = o
	return o
end
local nombres = {"Max", "AbuelaTuca", "Panadera", "Cartero", "Alcalde", "NinoTecho", "Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino6", "Vecino7", "Vecino8"}
for _, n in ipairs(nombres) do preparar(n) end

local function anim(n, nombre, loop)
	local o = act[n] if not o then return end
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	local tr = nombre and o.tracks[nombre]
	if tr then tr.Looped = (loop ~= false) tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) o.actual = tr end
end
local function cara(n, e) local o = act[n] if o then Caras.poner(o.m, e) end end

-- ===== utilidades de movimiento =====
local function arcoAt(p0, p1, h, t0, dur, mira, t)
	local k = math.clamp((t - t0) / dur, 0, 1)
	local p = p0:Lerp(p1, k) + V(0, 4 * h * k * (1 - k), 0)
	local m = mira or (p1 - p0) * V(1, 0, 1)
	if m.Magnitude < 0.01 then m = Z end
	return CFrame.lookAt(p, p + m.Unit)
end
local function rebAt(pos, h, per, fase, mira, t)
	local k = ((t + fase) % per) / per
	local p = pos + V(0, 4 * h * k * (1 - k), 0)
	return CFrame.lookAt(p, p + mira)
end
local function fijo(pos, mira) return CFrame.lookAt(pos, pos + mira) end
local function py(t) return t >= 31.6 and 0.4 or 0 end

-- ===== props =====
local Pf = workspace:FindFirstChild("PropsEp01") if Pf then Pf:Destroy() end
Pf = Instance.new("Folder") Pf.Name = "PropsEp01" Pf.Parent = workspace
local function parte(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local function camion(nombre, color, carga)
	local m = Instance.new("Model") m.Name = nombre m.Parent = Pf
	local base = parte(m, "Chasis", V(10, 1.2, 26), CFrame.new(0, 2.2, 0), Color3.fromRGB(50, 50, 55), Enum.Material.Metal)
	parte(m, "Caja", V(10, 8, 17), CFrame.new(0, 6.9, 3.5), color, Enum.Material.Metal)
	parte(m, "Cabina", V(10, 7, 7), CFrame.new(0, 6.3, -8.5), color, Enum.Material.Metal)
	parte(m, "Parabrisas", V(8.6, 3, 0.3), CFrame.new(0, 7.8, -12.05), Color3.fromRGB(150, 200, 230), Enum.Material.Glass)
	for _, x in ipairs({-5.3, 5.3}) do for _, z in ipairs({-8, 8}) do parte(m, "Rueda", V(1.6, 4, 4), CFrame.new(x, 2, z), Color3.fromRGB(25, 25, 28), Enum.Material.Rubber, Enum.PartType.Cylinder) end end
	if carga then for i = 0, 5 do parte(m, "BloqueGris", V(3.6, 1.2, 3.6), CFrame.new(-3.6 + (i % 3) * 3.6, 11.5 + math.floor(i / 3) * 1.2, 0 + math.floor(i / 3) * 3.6), Color3.fromRGB(120, 120, 125), Enum.Material.Concrete) end end
	m.PrimaryPart = base
	return m
end
local camGris = camion("Camion", Color3.fromRGB(130, 130, 138), true)
local camRojo = camion("CamionRojo", Color3.fromRGB(210, 40, 40), false)
local barcaza = parte(camRojo, "Barcaza", V(18, 3, 34), CFrame.new(0, -0.3, 0), Color3.fromRGB(120, 80, 45), Enum.Material.WoodPlanks)
local function ponerCamion(m, x, y, z) m:PivotTo(CFrame.new(x, y + 2.2, z)) end
ponerCamion(camGris, 0, 0, 125)
local pan = parte(Pf, "Pan", V(1.6, 1.6, 1.6), CFrame.new(39, 4, -7), Color3.fromRGB(215, 160, 90), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
parte(Pf, "Piedra", V(2.6, 2.6, 2.6), CFrame.new(10, 0.9, -0.5), Color3.fromRGB(120, 120, 125), Enum.Material.Slate, Enum.PartType.Ball)
local anillo = parte(Pf, "Anillo", V(0.3, 1, 1), CFrame.new(6, 0.6, 14) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(120, 255, 160), Enum.Material.Neon, Enum.PartType.Cylinder)
anillo.Transparency = 1 anillo.CanCollide = false

local losas = {}
for x = -22, 22, 4 do for z = -22, 22, 4 do if x * x + z * z <= 24 * 24 then
	local m = Instance.new("Model") m.Name = "Losa" m.Parent = Pf
	local g = parte(m, "Gris", V(3.9, 0.3, 3.9), CFrame.new(x, 0.25, z), Color3.fromRGB(120, 120, 125), Enum.Material.Concrete)
	local v = parte(m, "Verde", V(3.9, 0.08, 3.9), CFrame.new(x, 0.06, z), Color3.fromRGB(110, 180, 70), Enum.Material.Grass)
	m.WorldPivot = CFrame.new(x, 0.2, z)
	g.Transparency = 1 v.Transparency = 1 g.CanCollide = false v.CanCollide = false
	local dRoad = (V(x, 0, z) - V(0, 0, 26)).Magnitude
	local dMax = (V(x, 0, z) - V(6, 0, 10)).Magnitude
	local ap = 30.8 + dRoad / 50 * 1.6
	if x >= 18 then ap = 21.2 + (z + 22) / 44 * 0.6 end
	if x == 22 and z == -2 then ap = 23.25 end
	local vo = 45.1 + dMax / 45 * 1.6
	if x == 6 and z == 10 then vo = 41.6 end
	table.insert(losas, {m = m, g = g, v = v, x = x, z = z, ap = ap, vo = vo, est = ""})
end end end

-- ===== posiciones fijas del pueblo =====
local W = workspace:WaitForChild("Pueblo")
local porche = W.CasaAbuelaTuca.Porche
local abuPos = (porche.CFrame * CFrame.new(-3, 0.3, -0.5)).Position
local abuMira = porche.CFrame.LookVector * V(1, 0, 1)
local techo2 = W.Casa2.Cumbrera.Position + V(0, 0.3, 0)
local techo8 = W.Casa8.Cumbrera.Position + V(0, 0.3, 0)
local NINO0, NINO1 = V(-10, 19.35, -50.6), V(-10, 0, -40)
local ALC = V(26, 2.4, -31.6)
local PANA = V(40, 0, -8)
local panMira = (V(0, 0, 0) - PANA) * V(1, 0, 1)
local function hogar(i) local a = (i - 1) / 8 * math.pi * 2 + 0.4 if i == 2 then a = a + 0.6 end return V(math.cos(a) * 13, 0, math.sin(a) * 13) end
local rng = Random.new(4)
local vparam = {}
for i = 1, 8 do vparam[i] = {h = rng:NextNumber(3, 6), per = rng:NextNumber(1.0, 1.4), fase = rng:NextNumber(0, 1)} end

-- ===== funciones de posición (pies) por actor =====
local F = {}
F.Max = function(t)
	if t < 1.0 then
		local k = math.clamp(t / 1.0, 0, 1)
		local p = V(0, 60 * (1 - k * k), 6)
		return CFrame.lookAt(p, p + Z) * CFrame.Angles(0, k * 4 * math.pi, 0)
	elseif t < 2.2 then return arcoAt(V(0, 0, 6), V(0, 0, 6), 9, 1.0, 1.2, Z, t)
	elseif t < 3.2 then return arcoAt(V(0, 0, 6), V(0, 0, 6), 5, 2.2, 1.0, Z, t)
	elseif t < 33.0 then return fijo(V(0, py(t), 6), Z)
	else return arcoAt(V(0, 0.4, 6), V(0, 0.4, 6), 12, 33.0, 1.05, Z, math.min(t, 34.04)) end
end
local function fMax2(t)
	local p = V(6, 0.4, 14)
	if t >= 46.9 and t < 50.3 then return rebAt(p, 4, 1.0, 0, mZ, t - 46.9) end
	return fijo(p, t >= 52.9 and Z or mZ)
end
F.AbuelaTuca = function(t)
	return fijo(abuPos, abuMira) * CFrame.Angles(math.rad(4) * math.sin(t * 2.4), 0, 0)
end
F.Panadera = function(t)
	if t >= 46.9 then return rebAt(PANA, 5, 1.1, 0.3, panMira, t) end
	return fijo(PANA, panMira)
end
F.Cartero = function(t)
	if t >= 11.0 and t < 12.4 then return arcoAt(techo2, techo8, 12, 11.0, 1.4, nil, t) end
	if t >= 12.4 and t < 13.8 then return arcoAt(techo8, techo2, 10, 12.4, 1.4, nil, t) end
	return fijo(techo2, Z)
end
F.NinoTecho = function(t)
	if t < 6.6 then return fijo(NINO0, Z) end
	if t < 7.2 then return arcoAt(NINO0, NINO1, 2, 6.6, 0.6, Z, t) end
	if t < 8.6 then return arcoAt(NINO1, NINO1, 12, 7.2, 1.4, Z, t) end
	if t >= 46.9 then return rebAt(NINO1, 6, 1.0, 0.5, Z, t) end
	return fijo(NINO1, Z)
end
F.Alcalde = function(t)
	if t >= 48.0 then return rebAt(ALC, 8, 1.1, 0, Z, t - 48.0) end
	return fijo(ALC, Z)
end
for i = 1, 8 do
	F["Vecino" .. i] = function(t)
		local h = hogar(i) + V(0, py(t), 0)
		local mira = (V(0, 0, 40) - h) * V(1, 0, 1)
		local q = vparam[i]
		if i == 1 and t >= 19.9 and t < 21.1 then return arcoAt(V(5, 0, -0.5), V(15, 0, -0.5), 5, 19.95, 0.9, nil, t) end
		if i == 2 and t >= 19.9 and t < 21.1 then return arcoAt(V(15, 0, 2.5), V(5, 0, 2.5), 4, 20.35, 0.8, nil, t) end
		if i == 3 and t >= 4.2 and t < 5.6 then return arcoAt(h, h, 10, 4.25, 1.3, mira, t) end
		if t < 24.1 then return rebAt(h, q.h, q.per, q.fase, mira, t) end
		if t >= 46.9 then return rebAt(h, q.h + 2, q.per, q.fase, mira, t) end
		return fijo(h, mira)
	end
end
for n, o in pairs(act) do o.f = F[n] end

-- ===== eventos (animaciones, caras, efectos) =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
local function todos(fn) for i = 1, 8 do fn("Vecino" .. i, i) end end
ev(-99, function()
	anim("Max", "fall") cara("Max", "sorpresa")
	todos(function(n) anim(n, "jump") cara(n, "feliz") end)
	anim("AbuelaTuca", "idle") anim("Panadera", "idle") anim("Cartero", "idle") anim("Alcalde", "idle") anim("NinoTecho", "idle")
end)
ev(1.0, function() anim("Max", "jump", false) cara("Max", "feliz") end)
ev(3.2, function() anim("Max", "idle") end)
ev(6.6, function() anim("NinoTecho", "jump") cara("NinoTecho", "sorpresa") end)
ev(7.3, function() cara("NinoTecho", "feliz") end)
ev(8.6, function() anim("NinoTecho", "cheer") end)
ev(8.1, function() anim("Panadera", "wave", false) end)
ev(10.0, function() anim("Panadera", "laugh") end)
ev(11.0, function() anim("Cartero", "jump") end)
ev(13.8, function() anim("Cartero", "wave") end)
ev(16.3, function() anim("AbuelaTuca", "point") cara("AbuelaTuca", "normal") end)
ev(17.5, function() anim("AbuelaTuca", "idle") cara("AbuelaTuca", "feliz") end)
ev(18.8, function() anim("Max", "point", false) cara("Max", "decidido") end)
ev(21.1, function() anim("Max", "idle") cara("Max", "normal") end)
ev(22.1, function() cara("Max", "sospecha") end)
ev(23.1, function() cara("Max", "normal") end)
ev(24.1, function() todos(function(n, i) anim(n, ({"dance", "dance2", "dance3"})[(i % 3) + 1]) end) end)
ev(25.7, function() todos(function(n) anim(n, "idle") cara(n, "sorpresa") end) cara("Max", "sorpresa") end)
ev(28.5, function() anim("Alcalde", "cheer") cara("Max", "preocupado") end)
ev(29.6, function() todos(function(n) anim(n, "cheer") cara(n, "feliz") end) end)
ev(30.8, function() anim("Alcalde", "idle") end)
ev(32.9, function() todos(function(n) anim(n, "idle") end) anim("Max", "jump", false) cara("Max", "decidido") end)
ev(33.7, function() cara("Max", "miedo") end)
ev(34.05, function()
	local o = act.Max o.f = nil
	for _, d in ipairs(o.m:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("Weld") or d:IsA("WeldConstraint") then d:Destroy() end end
	for _, d in ipairs(o.m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false d.CanCollide = true
		d.AssemblyLinearVelocity = V(rng:NextNumber(-14, 14), rng:NextNumber(10, 22), rng:NextNumber(-14, 14))
		d.AssemblyAngularVelocity = V(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8)) end end
end)
ev(35.75, function()
	act.Max.m:Destroy() act.Max = nil
	local o = preparar("Max") o.f = fMax2
	anim("Max", "idle") cara("Max", "feliz")
end)
ev(36.1, function() anim("Max", "cheer", false) end)
ev(37.3, function() anim("Max", "point") cara("Max", "preocupado") todos(function(n, i) anim(n, ({"dance", "dance2", "dance3"})[(i % 3) + 1]) cara(n, "feliz") end) end)
ev(39.4, function() anim("Max", "idle") cara("Max", "decidido") end)
ev(39.8, function()
	local m = act.Max.m local brazo = m:FindFirstChild("Right Arm")
	for _, n in ipairs({"LlaveMango", "LlaveCabeza"}) do local p = m:FindFirstChild(n) if p then for _, w in ipairs(p:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end end end
	if brazo then
		local mango, cab = m:FindFirstChild("LlaveMango"), m:FindFirstChild("LlaveCabeza")
		if mango then mango.CFrame = brazo.CFrame * CFrame.new(0, -1.2, -1.2) * CFrame.Angles(math.rad(90), 0, 0) local w = Instance.new("WeldConstraint") w.Part0 = brazo w.Part1 = mango w.Parent = mango end
		if cab then cab.CFrame = brazo.CFrame * CFrame.new(0, -1.2, -2.6) * CFrame.Angles(math.rad(90), 0, 0) local w = Instance.new("WeldConstraint") w.Part0 = brazo w.Part1 = cab w.Parent = cab end
	end
end)
ev(41.0, function() anim("Max", "point", false) end)
ev(42.6, function() cara("Max", "sorpresa") end)
ev(43.8, function() anim("Max", "cheer") cara("Max", "feliz") end)
ev(45.1, function() todos(function(n) anim(n, "point") end) end)
ev(46.9, function() todos(function(n) anim(n, "jump") cara(n, "feliz") end) anim("Max", "jump") anim("Panadera", "jump") anim("NinoTecho", "jump") end)
ev(48.0, function() anim("Alcalde", "jump") end)
ev(48.3, function()
	local m = act.Alcalde.m
	for _, n in ipairs({"Chistera", "Ala"}) do local p = m:FindFirstChild(n) if p then for _, w in ipairs(p:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end p.Anchored = true p.Name = n .. "Volando" end end
end)
ev(49.2, function() anim("AbuelaTuca", "laugh") end)
ev(50.3, function() anim("Max", "cheer") end)
ev(52.9, function() anim("Max", "idle") cara("Max", "preocupado") end)
table.sort(eventos, function(a, b) return a.t < b.t end)

-- ===== props por cuadro =====
local function props(t)
	-- camión gris
	local k = math.clamp((t - 25.7) / 2.2, 0, 1)
	k = 1 - (1 - k) * (1 - k)
	ponerCamion(camGris, 0, 0, 125 - k * 87)
	-- camión rojo en la barcaza
	local kr = math.clamp((t - 51.5) / 4.4, 0, 1)
	camRojo:PivotTo(CFrame.new(28 - kr * 10, -0.6, 345 - kr * 70) * CFrame.Angles(0, math.rad(15), 0))
	-- pan
	local pp
	if t < 8.2 then pp = V(39, 4, -7)
	elseif t < 9.35 then local u = (t - 8.2) / 1.15 pp = V(39, 4, -7):Lerp(V(35, 0.8, -1), u) + V(0, 4 * 8 * u * (1 - u), 0)
	elseif t < 9.85 then local u = (t - 9.35) / 0.5 pp = V(35, 0.8, -1) + V(0, 4 * 1.5 * u * (1 - u), 0)
	elseif t < 10.2 then local u = (t - 9.85) / 0.35 pp = V(35, 0.8, -1) + V(0, 4 * 0.6 * u * (1 - u), 0)
	else pp = V(35, 0.8, -1) end
	pan.CFrame = CFrame.new(pp)
	-- anillo de reaparición
	local ka = (t - 35.75) / 0.7
	if ka >= 0 and ka <= 1 then anillo.Transparency = 0.2 + 0.8 * ka local s = 2 + ka * 8 anillo.Size = V(0.3, s, s)
	else anillo.Transparency = 1 end
	-- sombrero del alcalde
	local m = act.Alcalde and act.Alcalde.m
	if m and t >= 48.3 then
		local u = t - 48.3
		for _, n in ipairs({"ChisteraVolando", "AlaVolando"}) do local p = m:FindFirstChild(n) if p then
			p.CFrame = CFrame.new(ALC + V(0, 7 + u * 14 - 4.9 * u * u * 0.5, u * 3)) * CFrame.Angles(u * 6, u * 4, 0) * (n == "ChisteraVolando" and CFrame.Angles(0, 0, math.pi / 2) or CFrame.new()) end end
	end
	-- losas grises
	for _, L in ipairs(losas) do
		local vis = t >= L.ap
		local pop = vis and math.clamp((t - L.ap) / 0.15, 0, 1) or 0
		local kv = math.clamp((t - L.vo) / 0.5, 0, 1)
		local est = (vis and "v" or "h") .. string.format("%.2f|%.2f", pop, kv)
		if est ~= L.est then
			L.est = est
			L.g.Transparency = vis and 0 or 1 L.v.Transparency = vis and 0 or 1
			L.g.CanCollide = vis L.v.CanCollide = vis
			local lift = math.sin(math.pi * kv) * 2
			L.m:PivotTo(CFrame.new(L.x, 0.2 + lift - (1 - pop) * 0.5, L.z) * CFrame.Angles(kv * math.pi, 0, 0))
		end
	end
end

-- ===== reloj =====
local siguiente, plano = 1, 0
local hecho = false
local ultimoParpadeo = 0
RunService.Heartbeat:Connect(function()
	local t = ahora()
	while siguiente <= #eventos and t >= eventos[siguiente].t do
		local e = eventos[siguiente] siguiente = siguiente + 1
		local ok, err = pcall(e.fn) if not ok then warn("Evento " .. e.t .. ": " .. tostring(err)) end
	end
	for n, o in pairs(act) do
		if o.f and o.hrp.Parent and o.hrp.Anchored then o.hrp.CFrame = o.f(t) + V(0, o.alt, 0) end
	end
	props(t)
	if t >= 0 then
		local P = Planos.planos
		while plano < #P and t >= P[plano + 1].t0 do
			plano = plano + 1
			Cue:FireAllClients(plano)
			print(string.format("SHOT %d %.2f %.2f", plano, P[plano].t0, P[plano].t1))
		end
		if t >= Planos.total and not hecho then hecho = true print("DONE") end
		if t - ultimoParpadeo > 2.7 then
			ultimoParpadeo = t
			for _, o in pairs(act) do if o.m.Parent and (o.m:GetAttribute("Expr") ~= "sospecha") then Caras.parpadear(o.m, true) task.delay(0.12, function() if o.m.Parent then Caras.parpadear(o.m, false) end end) end end
		end
	end
end)

Listo.OnServerEvent:Connect(function()
	if T0 == math.huge then
		T0 = workspace:GetServerTimeNow() + 1.0
		workspace:SetAttribute("T0Ep01", T0)
		print("READY T0 fijado")
	end
end)
