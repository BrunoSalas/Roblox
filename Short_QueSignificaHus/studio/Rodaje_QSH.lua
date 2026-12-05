-- Rodaje_QSH (LocalScript en StarterPlayerScripts): "¿Qué significa hus hus hus?"
-- Todo en el cliente y determinista por tiempo t (PREVIEW con atributos PREVIEW / PREVLIST / PREVSEG / PREVSHOT / PREVT).
-- Necesita: ReplicatedStorage.RepartoQSH (copia de ServerStorage.Reparto), ReplicatedStorage.Ep01.Caras, workspace.SetQSH.
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local Players = game:GetService("Players")
local SG = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local plr = Players.LocalPlayer
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local function killChar(c) task.defer(function() c:Destroy() end) end
if plr.Character then killChar(plr.Character) end
plr.CharacterAdded:Connect(killChar)
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
pcall(function() game:GetService("UserInputService").MouseIconEnabled = false end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 50 gui.Parent = plr:WaitForChild("PlayerGui")
local verde = Instance.new("Frame") verde.Size = UDim2.fromScale(1, 1) verde.BackgroundColor3 = C3(0, 255, 0) verde.BorderSizePixel = 0 verde.Parent = gui
local negro = Instance.new("Frame") negro.Size = UDim2.fromScale(1, 1) negro.BackgroundColor3 = C3(0, 0, 0) negro.BackgroundTransparency = 1 negro.BorderSizePixel = 0 negro.Parent = gui
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local REP = RS:WaitForChild("RepartoQSH")
local SET = workspace:WaitForChild("SetQSH")
-- ===== helpers
local function cl(x) return math.clamp(x, 0, 1) end
local function sm(x) x = cl(x) return x * x * (3 - 2 * x) end
local function inR(t, a, b) return t >= a and t < b end
local function fijo(p, look) look = look * V(1, 0, 1) if look.Magnitude < 0.01 then look = V(0, 0, 1) end return CFrame.lookAt(p, p + look.Unit) end
local FAR = CF(0, -400, 0)
local DUR = 49.5
-- ===== actores
local ANIM = {
	R15 = {idle = 507766388, walk = 507777826, run = 507767714, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, jump = 507765000, fall = 507767968},
	R6 = {idle = 180435571, walk = 180426354, run = 180426354, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, jump = 125750702, fall = 180436148},
}
local ACT = workspace:FindFirstChild("ActoresQSH") if ACT then ACT:Destroy() end
ACT = Instance.new("Folder") ACT.Name = "ActoresQSH" ACT.Parent = workspace
local act = {}
local function preparar(n)
	local m = REP[n]:Clone()
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end end
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = (p == hrp) p.CanCollide = false p.CanQuery = false p.CanTouch = false end end
	local cf, size = m:GetBoundingBox()
	local alt = hrp.Position.Y - (cf.Position.Y - size.Y / 2)
	local r6 = hum.RigType == Enum.HumanoidRigType.R6
	local o = {n = n, m = m, hrp = hrp, alt = alt, hum = hum, r6 = r6}
	m.Parent = ACT
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	o.tracks = {}
	for k, id in pairs(r6 and ANIM.R6 or ANIM.R15) do
		local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
		local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
		if ok and tr then o.tracks[k] = tr end
	end
	Caras.crear(m)
	o.mano = m:FindFirstChild("Right Arm") or m:FindFirstChild("RightHand")
	o.cabeza = m:FindFirstChild("Head")
	act[n] = o
	return o
end
local NOMBRES = {"Max", "AbuelaTuca", "Panadera", "Cartero", "Alcalde", "NinoTecho", "Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino6", "Vecino7", "Vecino8"}
for _, n in ipairs(NOMBRES) do preparar(n) end
-- piezas de Max para el desarme (copia sin uniones, todas ancladas)
local PIEZAS = {}
do
	local mx = act.Max
	local c = mx.m:Clone() c.Name = "MaxPiezas"
	for _, d in ipairs(c:GetDescendants()) do if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Humanoid") then d:Destroy() end end
	local h0 = c.HumanoidRootPart.CFrame
	local r = Random.new(11)
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored = true p.CanCollide = false
			if p.Name == "HumanoidRootPart" then p.Transparency = 1 end
			local rel = h0:ToObjectSpace(p.CFrame)
			local dir = (rel.Position * V(1, 0, 1)) local u = dir.Magnitude > 0.05 and dir.Unit or V(r:NextNumber(-1, 1), 0, r:NextNumber(-1, 1)).Unit
			table.insert(PIEZAS, {p = p, rel = rel, v = u * r:NextNumber(6, 13) + V(0, r:NextNumber(10, 18), 0) + V(r:NextNumber(-3, 3), 0, r:NextNumber(-3, 3)),
				w = V(r:NextNumber(-9, 9), r:NextNumber(-9, 9), r:NextNumber(-9, 9)), hy = p.Size.Magnitude * 0.3})
		end
	end
	c:PivotTo(FAR) c.Parent = ACT
end
-- ===== fotogramas clave: key(n, t, x, z, anim, cara, mirar, y)
local K = {}
local function key(n, t, x, z, a, f, look, y)
	K[n] = K[n] or {}
	table.insert(K[n], {t = t, p = V(x, y or 0, z), a = a, f = f, look = look})
end
local function fuera(n, t) K[n] = K[n] or {} table.insert(K[n], {t = t, oculto = true}) end
local GENTE = {"AbuelaTuca", "Panadera", "Cartero", "Alcalde", "NinoTecho", "Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino6", "Vecino7", "Vecino8"}
-- plaza: arco frente a la fuente mirando a la calle (+z)
local ARCO = {}
for i, n in ipairs(GENTE) do
	local x = -15 + 30 * (i - 1) / (#GENTE - 1)
	ARCO[n] = V(x, 0, 9.3 + 0.025 * x * x)
end
-- plaza: rueda frente al Alcalde (mirando -z, hacia la fuente)
local RUEDA = {}
do local lista = {"AbuelaTuca", "Cartero", "NinoTecho", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino6", "Vecino7", "Vecino8", "Panadera", "Vecino1"}
	for i, n in ipairs(lista) do local x = -11 + 22 * (i - 1) / (#lista - 1) RUEDA[n] = V(x, 0, 13.2 + 0.03 * x * x) end end
-- escenario: público mirando a la tarima (-z)
local PUBLICO = {}
do local lista = {"AbuelaTuca", "Panadera", "Cartero", "NinoTecho", "Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino6", "Vecino7", "Vecino8"}
	for i, n in ipairs(lista) do
		local fila = (i - 1) % 2 local x = 17.5 + 17 * (math.floor((i - 1) / 2)) / 5 + fila * 1.4
		PUBLICO[n] = V(x, 0, -18.6 + fila * 2.6)
	end end
local MAXP = V(23.6, 0, -21.6)   -- Max en primera fila
local SALIDA = {} do local r = Random.new(5) for _, n in ipairs(GENTE) do local p = PUBLICO[n] or V(26, 0, -18) SALIDA[n] = p + V((p.X - 26) * 1.4 + r:NextNumber(-3, 3), 0, 14 + r:NextNumber(0, 6)) end end
for _, n in ipairs(GENTE) do
	local a = ARCO[n]
	local anim0 = ({"idle", "wave", "idle", "laugh"})[(#n % 4) + 1]
	key(n, 0, a.X, a.Z, anim0, "feliz", V(a.X * 0.6, 0, 30))
	key(n, 2.45, a.X, a.Z, "cheer", "feliz", V(a.X * 0.5, 0, 30))
	key(n, 3.9, a.X, a.Z, "idle", "feliz", V(a.X * 0.5, 0, 30))
	if n ~= "Alcalde" then
		local r = RUEDA[n]
		if r then key(n, 4.4, r.X, r.Z, "idle", "normal", V(0, 0, 7)) key(n, 9.1, r.X, r.Z, "cheer", "feliz", V(0, 0, 7)) key(n, 10.5, r.X, r.Z, "idle", "normal", V(0, 0, 7)) end
	end
end
-- panadería
key("Panadera", 4.4, 41.0, -4.4, "idle", "feliz", V(37.2, 0, -1.2))
key("Panadera", 4.5, 41.0, -4.4, "point", "feliz", V(37.2, 0, -1.2))
key("Panadera", 5.5, 41.0, -4.4, "idle", "feliz", V(37.2, 0, -1.2))
local r1 = RUEDA.Panadera key("Panadera", 7.3, r1.X, r1.Z, "idle", "normal", V(0, 0, 7))
key("Vecino1", 4.4, 37.2, -1.2, "idle", "normal", V(41, 0, -4.4))
key("Vecino1", 5.8, 37.2, -1.2, "cheer", "feliz", V(41, 0, -4.4))
key("Vecino1", 6.6, 37.2, -1.2, "idle", "feliz", V(30, 0, 4))
local r2 = RUEDA.Vecino1 key("Vecino1", 7.3, r2.X, r2.Z, "idle", "normal", V(0, 0, 7)) key("Vecino1", 9.1, r2.X, r2.Z, "cheer", "feliz", V(0, 0, 7)) key("Vecino1", 10.5, r2.X, r2.Z, "idle", "normal", V(0, 0, 7))
-- alcalde en la fuente
key("Alcalde", 4.4, 0, 7.2, "point", "feliz", V(0, 0, 20))
key("Alcalde", 7.3, 0, 7.2, "point", "decidido", V(0, 0, 20))
key("Alcalde", 8.6, 0, 7.2, "idle", "feliz", V(0, 0, 20))
-- cartero
key("Cartero", 14.0, 3.2, 22, "idle", "feliz", V(-5, 0, 22))
key("Cartero", 15.4, 3.2, 22, "wave", "feliz", V(-5, 0, 22))
key("Cartero", 16.3, 3.2, 22, "run", "feliz")
key("Cartero", 18.0, 3.6, 50, "run", "feliz")
fuera("Cartero", 18.05)
-- abuela en el porche (piso del porche y = 1.5)
for _, n in ipairs(GENTE) do if n ~= "Cartero" then fuera(n, 13.9) end end
key("AbuelaTuca", 20.6, -39.3, -6.4, "idle", "feliz", V(-30, 0, -6.4), 1.5)
key("AbuelaTuca", 23.0, -39.3, -6.4, "laugh", "feliz", V(-30, 0, -6.4), 1.5)
key("AbuelaTuca", 25.2, -39.3, -6.4, "idle", "sorpresa", V(-30, 0, -6.4), 1.5)
key("AbuelaTuca", 27.0, -39.3, -6.4, "laugh", "feliz", V(-30, 0, -6.4), 1.5)
-- escenario (tarde)
for _, n in ipairs(GENTE) do
	local p = PUBLICO[n]
	if p then
		key(n, 28.6, p.X, p.Z, "idle", "normal", V(p.X * 0.3 + 18, 0, -32))
		key(n, 33.55, p.X, p.Z, "point", "feliz", MAXP)
		key(n, 34.75, p.X, p.Z, "walk", "feliz")
		local s = SALIDA[n] key(n, 36.2, s.X, s.Z, "walk", "feliz") fuera(n, 36.25)
	end
end
key("Alcalde", 28.6, 23.2, -30.6, "idle", "feliz", V(26, 0, -14), 2.4)
key("Alcalde", 29.4, 23.2, -30.6, "point", "decidido", V(26, 0, -14), 2.4)
key("Alcalde", 31.2, 23.2, -30.6, "idle", "normal", V(24, 0, -20), 2.4)
key("Alcalde", 33.55, 23.2, -30.6, "point", "feliz", MAXP, 2.4)
key("Alcalde", 34.75, 23.2, -30.6, "walk", "feliz", nil, 2.4)
key("Alcalde", 35.6, 30.5, -31.5, "walk", "feliz", nil, 2.4) fuera("Alcalde", 35.65)
-- ===== Max
key("Max", 0, -9, 23, "walk", "normal")
key("Max", 1.5, -6.2, 15.8, "idle", "sorpresa", V(0, 0, 9))
key("Max", 2.45, -6.2, 15.8, "idle", "sospecha", V(-2, 0, 9))
fuera("Max", 4.4)
key("Max", 7.3, -9.5, 15.5, "idle", "sospecha", V(0, 0, 8))
key("Max", 10.4, -7, 18.5, "idle", "preocupado", V(-7, 0, 30))
key("Max", 14.0, -1.2, 22, "point", "normal", V(5, 0, 22))
key("Max", 15.4, -1.2, 22, "point", "sorpresa", V(5, 0, 22))
key("Max", 16.3, -1.2, 22, "idle", "sorpresa", V(3, 0, 40))
key("Max", 18.0, -1.2, 22, "idle", "preocupado", V(-1.2, 0, 34))
key("Max", 20.6, -35.4, -6.3, "idle", "feliz", V(-45, 0, -6.3))
key("Max", 22.8, -35.4, -6.3, "cheer", "decidido", V(-45, 0, -6.3))
key("Max", 23.6, -35.4, -6.3, "idle", "feliz", V(-45, 0, -6.3))
key("Max", 24.2, -35.4, -6.3, "idle", "sorpresa", V(-45, 0, -6.3))
key("Max", 24.7, -35.4, -6.3, "idle", "miedo", V(-45, 0, -6.3))
fuera("Max", 25.2)
key("Max", 26.5, -34.2, -6.3, "idle", "sorpresa", V(-45, 0, -6.3))
key("Max", 27.0, -34.2, -6.3, "cheer", "feliz", V(-45, 0, -6.3))
key("Max", 28.6, MAXP.X, MAXP.Z, "idle", "normal", V(24.5, 0, -32))
key("Max", 32.0, MAXP.X, MAXP.Z, "cheer", "decidido", V(24.5, 0, -32))
key("Max", 33.2, MAXP.X, MAXP.Z, "idle", "feliz", V(24.5, 0, -32))
key("Max", 34.8, MAXP.X, MAXP.Z, "idle", "sorpresa", V(30, 0, -12))
key("Max", 36.0, MAXP.X, MAXP.Z, "walk", "preocupado")
key("Max", 38.6, 25.4, -23.6, "idle", "preocupado", V(25.4, 0, -10))
key("Max", 40.4, 25.4, -23.6, "idle", "sospecha", V(25.4, 0, -10))
key("Max", 41.8, 25.4, -23.6, "idle", "preocupado", V(25.4, 0, -10))
key("Max", 44.2, 25.4, -23.6, "point", "feliz", V(25.4, 0, -10))
key("Max", 45.6, 25.4, -23.6, "idle", "feliz", V(25.4, 0, -10))
key("Max", 46.8, 25.4, -23.6, "wave", "feliz", V(25.4, 0, -10))
-- ===== evaluar claves (ordenadas por tiempo; a igual tiempo gana la última escrita)
for _, L in pairs(K) do
	for i, k in ipairs(L) do k.ord = i end
	table.sort(L, function(a, b) if a.t ~= b.t then return a.t < b.t end return a.ord < b.ord end)
end
local function evalK(n, t)
	local L = K[n] if not L then return nil end
	local i = 0
	for j, k in ipairs(L) do if t >= k.t then i = j end end
	if i == 0 then return nil end
	local k = L[i]
	if k.oculto then return nil end
	local nx = L[i + 1]
	local p = k.p
	local look = k.look and (k.look - k.p) or nil
	if nx and not nx.oculto and (nx.p - k.p).Magnitude > 0.05 and (k.a == "run" or k.a == "walk") then
		local u = cl((t - k.t) / (nx.t - k.t))
		p = k.p:Lerp(nx.p, u)
		look = look or (nx.p - k.p) * V(1, 0, 1)
	end
	look = look or V(0, 0, 1)
	return fijo(p, look), k.a, k.f
end
-- ===== utilería
local PAN, CARTA, SELLO, PLATO, CHILE, RABO = SET.Pan, SET.Carta, SET.Sello, SET.Plato, SET.Chile, SET.Rabo
local FAROL, MARCO, ANILLO, HUMO = SET.Farol, SET.FarolMarco, SET.Anillo, SET.Humo
local function enMano(n, off) local o = act[n] if not o or not o.mano or o.hrp.Position.Y < -100 then return nil end return o.mano.CFrame * off end
local function poner(p, cf) p.CFrame = cf or FAR end
local function utileria(t)
	-- pan: Panadera -> Vecino1
	local cfPan = nil
	if inR(t, 4.4, 5.95) then cfPan = enMano("Panadera", CF(0, -1.15, -0.3))
	elseif inR(t, 5.95, 7.3) then cfPan = enMano("Vecino1", CF(0, -1.15, -0.3)) end
	poner(PAN, cfPan)
	-- carta del cartero
	local cfC = inR(t, 14.0, 18.05) and enMano("Cartero", CF(0, -1.1, -0.35) * CFrame.Angles(0, math.rad(90), 0)) or nil
	poner(CARTA, cfC) poner(SELLO, cfC and cfC * CF(0.35, 0.2, -0.05))
	-- plato con chile de la abuela; el chile va a la boca de Max
	local cfP = inR(t, 20.6, 28.6) and enMano("AbuelaTuca", CF(0, -1.1, -0.6) * CFrame.Angles(0, 0, math.rad(90))) or nil
	poner(PLATO, cfP)
	local cfCh = nil
	if cfP and t < 23.4 then cfCh = cfP * CF(0.15, 0, 0) * CFrame.Angles(0, math.rad(20), math.rad(-90))
	elseif inR(t, 23.4, 24.15) and cfP and act.Max.cabeza then
		local k = sm((t - 23.4) / 0.75)
		local a = (cfP * CF(0.15, 0, 0)).Position
		local b = act.Max.cabeza.CFrame * V(0, -0.3, -0.7)
		cfCh = CF(a:Lerp(b, k) + V(0, 1.5 * 4 * k * (1 - k), 0)) * CFrame.Angles(0, t * 3, 0)
	end
	poner(CHILE, cfCh) poner(RABO, cfCh and cfCh * CF(0.6, 0, 0))
	-- vapor por las orejas
	local hum = inR(t, 24.15, 25.2) and act.Max.cabeza
	poner(HUMO, hum and act.Max.cabeza.CFrame * CF(0, 0.6, 0) or nil) HUMO.Vapor.Enabled = hum and true or false
	-- farol de noche
	local cfF = t >= 35.6 and enMano("Max", CF(0, -1.5, -0.25)) or nil
	poner(FAROL, cfF) poner(MARCO, cfF and cfF * CF(0, 0.5, 0)) FAROL.Luz.Enabled = cfF ~= nil
	-- anillo de respawn
	if inR(t, 26.45, 27.3) then
		local k = (t - 26.45) / 0.85
		ANILLO.Size = V(0.2, 2 + 8 * k, 2 + 8 * k) ANILLO.Transparency = 0.15 + 0.85 * k
		ANILLO.CFrame = CF(-34.2, 0.15 + 3 * k, -6.3) * CFrame.Angles(0, 0, math.rad(90))
	else poner(ANILLO, nil) end
end
-- ===== desarme de Max (25.2 - 26.5)
local T_DES, BASE_DES = 25.2, CF(-35.4, 0, -6.3)
local function desarme(t)
	if not inR(t, T_DES - 0.01, 26.5) then
		if PIEZAS.vis then PIEZAS.vis = false for _, q in ipairs(PIEZAS) do q.p.CFrame = FAR end end
		return
	end
	PIEZAS.vis = true
	local dt = math.max(0, t - T_DES)
	local base = fijo(BASE_DES.Position, V(-1, 0, 0)) * CF(0, act.Max.alt, 0)
	for _, q in ipairs(PIEZAS) do
		local p0 = base * q.rel
		local pos = p0.Position + q.v * dt + V(0, -40, 0) * 0.5 * dt * dt
		if pos.Y < q.hy then pos = V(pos.X, q.hy, pos.Z) end
		local giro = math.min(dt, 0.9)
		q.p.CFrame = CF(pos) * (p0 - p0.Position) * CFrame.Angles(q.w.X * giro, q.w.Y * giro, q.w.Z * giro)
	end
end
-- ===== animación
local function setAnim(o, spec)
	if spec == o.spec then return end
	o.spec = spec
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	if not spec then return end
	local tr = o.tracks[spec]
	if tr then tr.Looped = true tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) o.actual = tr end
end
-- ===== luz
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local DIA = {clock = Lighting.ClockTime, bright = Lighting.Brightness, exp = Lighting.ExposureCompensation, amb = Lighting.Ambient, oamb = Lighting.OutdoorAmbient, tint = cc.TintColor, sat = cc.Saturation, con = cc.Contrast,
	acol = atm and atm.Color, adec = atm and atm.Decay, haze = atm and atm.Haze, dens = atm and atm.Density}
local TARDE = {clock = 17.6, bright = 2.6, exp = 0.3, amb = C3(110, 85, 85), oamb = C3(160, 125, 120), tint = C3(255, 220, 190), sat = 0.3, con = 0.2, acol = C3(255, 190, 150), adec = C3(255, 130, 90), haze = 1.2, dens = 0.28}
local NOCHE = {clock = 20.4, bright = 0.8, exp = 0.35, amb = C3(45, 45, 80), oamb = C3(60, 65, 110), tint = C3(210, 212, 255), sat = 0.2, con = 0.2, acol = C3(80, 75, 130), adec = C3(50, 40, 90), haze = 1.0, dens = 0.3}
local luzAct
local function luz(t)
	local L = t < 28.6 and DIA or (t < 35.6 and TARDE or NOCHE)
	if L == luzAct then return end
	luzAct = L
	Lighting.ClockTime = L.clock Lighting.Brightness = L.bright Lighting.ExposureCompensation = L.exp Lighting.Ambient = L.amb Lighting.OutdoorAmbient = L.oamb
	cc.TintColor = L.tint cc.Saturation = L.sat cc.Contrast = L.con
	if atm and L.acol then atm.Color = L.acol atm.Decay = L.adec atm.Haze = L.haze atm.Density = L.dens end
end
-- ===== planos de cámara
local function A(s, d, dist, ly, fov, mov, extra) local x = {s = s, d = d, dist = dist, ly = ly, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local function Pp(p, c, fov, mov, extra) local x = {p = p, cam = c, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local SH = {
	-- plaza: nadie dice sí
	{0.0, 0.9, Pp(V(0, 3, 9), V(-1, 9, 30), 55, "in")},
	{0.9, 1.7, A("Vecino8", V(0.5, 0.1, 1), 5, 0.4, 40, "in")},
	{1.7, 2.5, A("Max", V(0.2, 0.05, 1), 5, 0.5, 40, "in")},
	{2.5, 3.4, Pp(V(0, 3.2, 10), V(0, 3.6, 17.8), 55, "snap", {shake = true})},
	{3.4, 4.4, A("Vecino7", V(-0.3, 0.2, 1), 5, 0.4, 38, "in", {dutch = 6})},
	-- panadería
	{4.4, 5.85, A("Panadera", V(-0.5, 0.08, 1), 3.6, 0.4, 40, "in")},
	{5.85, 7.3, A("Vecino1", V(0.3, 0.1, 1), 5, 0.4, 40, "in")},
	-- fuente
	{7.3, 8.4, A("Alcalde", V(0.3, 0.1, 1), 5.5, 0.5, 40, "in")},
	{8.4, 9.1, Pp(V(0, 1.2, 0), V(5, 4.5, -7.5), 45, "in")},
	{9.1, 10.4, Pp(V(0, 3, 13), V(5, 7.5, 3), 50, "out")},
	-- Max no entiende
	{10.4, 11.8, A("Max", V(0.2, 0.05, 1), 5, 0.5, 40, "in")},
	{11.8, 13.0, Pp(V(-7, 2, 18.5), V(-7, 26, 21), 50, "in")},
	{13.0, 14.0, A("Max", V(-0.4, 0.1, 1), 4.5, 0.6, 38, "still", {dutch = -5})},
	-- cartero
	{14.0, 15.4, Pp(V(1, 3, 22), V(1, 4.5, 32), 45, "in")},
	{15.4, 16.4, A("Cartero", V(0.3, 0.1, 1), 5, 0.5, 40, "in")},
	{16.4, 18.0, Pp(V(0, 3, 28), V(5, 5, 54), 45, "in")},
	{18.0, 19.3, A("Max", V(0.2, 0.05, 1), 4.8, 0.5, 40, "in")},
	{19.3, 20.6, A("Max", V(-0.3, 0.1, 1), 4.2, 0.6, 36, "snap", {dutch = 6})},
	-- el chile de la abuela
	{20.6, 22.0, Pp(V(-37.4, 3.2, -6.3), V(-37.4, 4.2, 2.8), 50, "in")},
	{22.0, 22.8, A("AbuelaTuca", V(0.3, 0.1, 1), 5, 0.5, 40, "in")},
	{22.8, 23.6, A("Max", V(0.9, 0.05, 0.6), 4.6, 0.5, 38, "snap")},
	{23.6, 24.3, A("Max", V(0.1, 0, 1), 3.8, 0.4, 34, "in")},
	{24.3, 25.2, A("Max", V(-0.9, 0.05, 0.6), 4.5, 0.6, 40, "still", {shake = true, dutch = 8})},
	{25.2, 26.5, Pp(V(-35.4, 2, -6.3), V(-27, 6.5, 2), 55, "out")},
	{26.5, 27.0, Pp(V(-34.2, 2.5, -6.3), V(-37.2, 3.8, -1.5), 50, "in")},
	{27.0, 28.6, A("Max", V(-0.8, 0.1, 0.6), 5, 0.4, 40, "in")},
	-- escenario (tarde)
	{28.6, 29.4, Pp(V(26, 4, -26), V(27, 9, -8), 55, "in")},
	{29.4, 30.6, A("Alcalde", V(0.2, 0.1, 1), 5.5, 0.5, 40, "in")},
	{30.6, 32.0, Pp(V(25, 3, -20), V(28.5, 7.5, -32), 50, "in")},
	{32.0, 33.2, A("Max", V(0.3, 0.1, 1), 5, 0.5, 40, "snap")},
	{33.2, 34.8, Pp(V(25, 3, -19.5), V(30, 5.5, -29), 45, "in", {shake = true})},
	{34.8, 36.0, Pp(V(25, 2, -21), V(21, 12, -8), 55, "out")},
	-- noche: solo Max
	{36.0, 37.4, Pp(V(25, 2.5, -22.5), V(25, 30, -20), 50, "out")},
	{37.4, 39.0, A("Max", V(0.6, 0.15, 1), 7, 0, 45, "in")},
	{39.0, 40.4, A("Max", V(0.2, 0.05, 1), 4.8, 0.5, 38, "in")},
	{40.4, 41.8, A("Max", V(-0.5, 0.1, 1), 5.5, 0.3, 40, "in")},
	{41.8, 44.2, A("Max", V(0.1, 0.05, 1), 4.2, 0.6, 36, "still")},
	{44.2, 46.8, A("Max", V(0.1, 0.05, 1), 5.5, 0.4, 40, "in")},
	{46.8, 48.6, A("Max", V(0.2, 0.1, 1), 5.5, 0.3, 40, "still")},
	{48.6, 49.5, A("Max", V(-0.6, 0.3, 1), 7, -1, 50, "out", {sky = true})},
}
local MINI = script:GetAttribute("MINI") and {0, 1, A("Max", V(-0.85, -0.05, 0.6), 5.2, 0.2, 40, "still", {dutch = -6})} or nil
local ultimo = {}
local function objetivo(sp)
	if sp.s then
		local o = act[sp.s]
		if o then
			local hp = o.cabeza and o.cabeza.Position or o.hrp.Position
			if hp.Y < -100 then hp = ultimo[sp.s] or hp end
			ultimo[sp.s] = hp
			local lk = o.hrp.CFrame.LookVector * V(1, 0, 1)
			if lk.Magnitude < 0.01 then lk = V(0, 0, 1) end
			return hp, lk.Unit
		end
		local pr = SET:FindFirstChild(sp.s, true)
		if pr then
			local cf = pr:IsA("Model") and pr:GetPivot() or pr.CFrame
			if cf.Position.Y < -100 then return ultimo[sp.s] or cf.Position, V(0, 0, 1) end
			ultimo[sp.s] = cf.Position
			return cf.Position, (cf.LookVector * V(1, 0, 1)).Unit
		end
	end
	return sp.p, V(0, 0, 1)
end
local function camara(t)
	local tt = math.clamp(t, 0, DUR - 0.001)
	local idx = 1
	for i, s in ipairs(SH) do if tt >= s[1] then idx = i end end
	local s = MINI or SH[idx]
	local sp = s[3]
	local lt, du = tt - s[1], s[2] - s[1]
	local u = cl(lt / du)
	local e = u * u * (3 - 2 * u)
	local base, front = objetivo(sp)
	local tgt = base + V(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then if lt < 0.3 then k = 1.4 - 0.4 * (lt / 0.3) else k = 1 - 0.05 * (lt - 0.3) / math.max(du - 0.3, 0.1) end end
	local pos
	if sp.cam then pos = tgt + (sp.cam - tgt) * k
	else
		local d = sp.d
		local dirW
		if sp.w then dirW = d
		else local right = front:Cross(V(0, 1, 0)) dirW = right * d.X + V(0, d.Y, 0) + front * d.Z end
		pos = tgt + dirW.Unit * sp.dist * k
	end
	local look = tgt
	if sp.sky then look = tgt:Lerp(pos + V(0, 300, 600), e * e) end
	local roll = 90 + (sp.dutch or 0)
	local cf = CFrame.lookAt(pos, look)
	if sp.shake and lt > 0.08 then local a = math.max(0.12, 0.6 - lt) cf = cf * CF(math.sin(t * 70) * a * 0.4, math.sin(t * 53) * a * 0.4, 0) end
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = sp.fov or 50
	cam.Focus = CF(look)
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
	return idx
end
-- ===== cuadro
local parp = 0
local function frame(t)
	luz(t)
	for n, o in pairs(act) do
		local cf, an, face = evalK(n, t)
		if cf then
			-- temblor de Max con el chile
			if n == "Max" and inR(t, 24.2, 25.2) then cf = cf * CF(math.sin(t * 60) * 0.12, 0, math.sin(t * 47) * 0.08) end
			o.hrp.CFrame = cf * CF(0, o.alt, 0)
			setAnim(o, an)
		else o.hrp.CFrame = FAR setAnim(o, nil) end
		if face and face ~= o.face then o.face = face Caras.poner(o.m, face) end
	end
	utileria(t)
	desarme(t)
	if os.clock() - parp > 2.7 then
		parp = os.clock()
		for _, o in pairs(act) do Caras.parpadear(o.m, true) task.delay(0.12, function() if o.m.Parent then Caras.parpadear(o.m, false) end end) end
	end
	return camara(t)
end
-- ===== correr
task.wait(2)
local T0 = os.clock() + 1.5
print("READY T0 fijado")
local PREV = script:GetAttribute("PREVIEW")
local PLIST = {}
for x in string.gmatch(script:GetAttribute("PREVLIST") or "", "%d+") do table.insert(PLIST, tonumber(x)) end
if #PLIST == 0 then for i = 1, #SH do PLIST[i] = i end end
local PSEG = script:GetAttribute("PREVSEG") or 2.5
local etq
if PREV and not MINI then etq = Instance.new("TextLabel") etq.Size = UDim2.fromOffset(160, 50) etq.Position = UDim2.fromOffset(60, 8) etq.BackgroundColor3 = C3(0, 0, 0) etq.TextColor3 = C3(255, 255, 0) etq.TextScaled = true etq.Font = Enum.Font.GothamBlack etq.ZIndex = 9 etq.Parent = gui end
local lastPrev, lastShot, done = 0, 0, false
RunS.RenderStepped:Connect(function()
	local t = os.clock() - T0
	if t < 0 then verde.BackgroundTransparency = 0 negro.BackgroundTransparency = 1 frame(0) return end
	verde.BackgroundTransparency = 1
	if PREV then
		local i = script:GetAttribute("PREVSHOT") or PLIST[math.min(#PLIST, math.floor(t / PSEG) + 1)]
		local s = SH[i]
		local tt = script:GetAttribute("PREVT") or (s[1] + (s[2] - s[1]) * (script:GetAttribute("PREVU") or 0.6))
		if i ~= lastPrev then lastPrev = i print("PREV", i, tt) end
		if etq then etq.Text = string.format("%d  %.1f", i, tt) end
		frame(tt)
		return
	end
	local tt = math.min(t, DUR)
	local idx = frame(tt)
	if idx ~= lastShot then lastShot = idx print(string.format("SHOT %d %.2f %.2f", idx, SH[idx][1], SH[idx][2])) end
	negro.BackgroundTransparency = t >= DUR and 0 or 1
	if t >= DUR and not done then done = true print("DONE") end
end)
