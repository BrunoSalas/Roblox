-- Director del short "The Button You Should Never Press" (Script en ServerScriptService/Director_Boton)
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local carpeta = RS:WaitForChild("ShortBoton")
local Planos = require(carpeta:WaitForChild("Planos"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
Players.CharacterAutoLoads = false
local V = Vector3.new
local C3 = Color3.fromRGB
local T0 = math.huge
local function ahora() if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end
local O = V(0, 70, 0)
local function R(x, y, z) return O + V(x, y, z) end
local LB = workspace:WaitForChild("LobbyBoton")
local vit = workspace:FindFirstChild("VitrinaMax") if vit then vit:Destroy() end
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(pos, dir) dir = plano(dir) if dir.Magnitude < 0.01 then dir = V(0, 0, 1) end return CFrame.lookAt(pos, pos + dir.Unit) end
local function gira(d0, d1, t, t0, dur) return plano(d0).Unit:Lerp(plano(d1).Unit, suave((t - t0) / dur)) end

-- ===== preparacion =====
for _, n in ipairs({"Actores"}) do local x = workspace:FindFirstChild(n) if x then x:Destroy() end end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local ANIM6 = {idle = 180435571, walk = 180426354, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, jump = 125750702, fall = 180436148}
local ANIM15 = {idle = 507766388, walk = 507777826, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, jump = 507765000, fall = 507767968}
local act = {}
local function preparar(origen, rol)
	local m = SS.Reparto[origen]:Clone() m.Name = rol
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = (p == hrp) p.CanCollide = false end end
	local cf, size = m:GetBoundingBox()
	local alt = hrp.Position.Y - (cf.Position.Y - size.Y / 2)
	m.Parent = A
	pcall(Caras.crear, m)
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local tabla = m:FindFirstChild("Torso") and ANIM6 or ANIM15
	local tracks = {}
	for k, id in pairs(tabla) do
		local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
		local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
		if ok and tr then tracks[k] = tr end
	end
	local o = {m = m, hrp = hrp, alt = alt, tracks = tracks}
	act[rol] = o
	return o
end
local function anim(n, nombre, loop, vel)
	local o = act[n] if not o then return end
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	local tr = nombre and o.tracks[nombre]
	if tr then tr.Looped = (loop ~= false) tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) tr:AdjustSpeed(vel or 1) o.actual = tr end
end
local function cara(n, e) local o = act[n] if o then pcall(Caras.poner, o.m, e) end end

-- ===== marcas =====
local BC = R(0, 0, -0.6)                 -- centro del grupo
local MS, ME, MA = R(-12, 0, -10), R(0, 0, -3.4), R(6, 0, -19.5)
local DIRCAM = V(0.9, 0, -0.45)
local M_P1, M_P2 = R(-4.6, 0, -1.2), R(4.6, 0, -1.2)
local M_SP, M_DA, M_WG = R(-4.3, 0, 3.4), R(0.6, 0, 5.4), R(6.2, 0, 4.2)
local M_X1, M_X2, M_X3 = R(-7.6, 0, 1.8), R(7.8, 0, -3.6), R(-2.4, 0, 6.8)
local CENTRO = 2.6 -- altura del eje de giro (cadera/pecho)

-- flotar: posicion de pies + giro alrededor del pecho
local function flota(pos, dir, t, t0, h, dur, ph, giro)
	local k = suave((t - t0) / dur)
	local b = 0.35 * math.sin(t * 1.7 + ph) * suave((t - t0) / 1.2)
	local p = pos + V(0, h * k + b, 0)
	local base = mira(V(), dir)
	local rot = giro and giro(k, t) or CFrame.new()
	return CFrame.new(p + V(0, CENTRO, 0)) * base * rot * CFrame.new(0, -CENTRO, 0)
end
local function mirada(t, marca, d0)
	-- antes de 4.4 mira a d0; luego a Max; de 10 a 15.5 mira alrededor (lo pone el llamador)
	if t < 4.4 then return d0 end
	return gira(d0, ME - marca, t, 4.4, 0.35)
end
local function buscar(t, ph) -- giro de cabeza "que paso?"
	if t < 10.0 or t > 15.8 then return CFrame.new() end
	return CFrame.Angles(0, math.rad(24) * math.sin((t - 10) * 2.3 + ph) * suave((t - 10) / 0.4) * (1 - suave((t - 15.2) / 0.6)), 0)
end

-- ===== actores =====
local F = {}
F.Max = function(t)
	if t < 0.8 then return mira(MS, ME - MS) end
	if t < 4.6 then
		local k = (t - 0.8) / 3.8
		return mira(MS:Lerp(ME, k) + V(0, 0.1 * math.abs(math.sin(t * 9)), 0), ME - MS)
	end
	if t < 6.3 then return mira(ME, gira(ME - MS, V(0, 0, 1), t, 4.4, 0.5)) end
	if t < 7.0 then return mira(ME, gira(V(0, 0, 1), M_P1 - ME, t, 6.3, 0.25)) end
	if t < 8.9 then return mira(ME, gira(M_P1 - ME, V(0, 0, 1), t, 7.0, 0.3)) end
	if t < 10.1 then
		local k = (t < 9.8) and suave((t - 8.9) / 0.4) or (1 - suave((t - 9.8) / 0.3))
		return mira(ME, V(0, 0, 1)) * CFrame.Angles(math.rad(-30) * k, 0, 0)
	end
	if t < 12.0 then return mira(ME, V(0, 0, 1)) end
	if t < 13.0 then return mira(ME, V(0, 0, 1)) * CFrame.Angles(math.rad(-6) * suave((t - 12) / 0.25), 0, 0) end
	if t < 14.2 then return mira(ME, V(0, 0, 1)) end
	if t < 14.6 then return mira(ME, gira(V(0, 0, 1), MA - ME, t, 14.2, 0.4)) end
	if t < 22.6 then
		local k = (t - 14.6) / 8.0
		return mira(ME:Lerp(MA, k) + V(0, 0.08 * math.abs(math.sin(t * 6)), 0), MA - ME)
	end
	if t < 25.8 then
		local d = gira(MA - ME, R(0, 0, 0) - MA, t, 22.6, 0.4)
		return mira(MA, d) * CFrame.Angles(math.rad(13) * suave((t - 23.0) / 0.5), 0, 0)
	end
	local d = gira(R(0, 0, 0) - MA, DIRCAM, t, 25.8, 0.18)
	local pitch = 13 * (1 - suave((t - 25.8) / 0.3)) + ((t > 27.2) and 6 * suave((t - 27.2) / 0.2) or 0)
	return mira(MA, d) * CFrame.Angles(math.rad(pitch), 0, 0)
end
F.P1 = function(t)
	local d = mirada(t, M_P1, V(1, 0, 0.15))
	if t < 15.6 then return mira(M_P1, d) * buscar(t, 0) end
	return flota(M_P1 + V(-1, 0, 1.2) * suave((t - 15.6) / 6), d, t, 15.6, 6.5, 4.5, 0, function(k, tt) return CFrame.Angles(math.rad(20) * k, 0, math.rad(15) * math.sin(tt * 1.3)) end)
end
F.P2 = function(t)
	local d = mirada(t, M_P2, V(-1, 0, 0.15))
	if t < 15.9 then return mira(M_P2, d) * buscar(t, 1.5) end
	d = gira(d, V(-0.7, 0, -0.7), t, 16.0, 2.5)
	return flota(M_P2, d, t, 15.9, 7, 3.5, 1, function(k, tt) return CFrame.Angles(math.rad(-10) * k, 0, math.rad(8) * math.sin(tt * 1.9)) end)
end
F.Spinner = function(t)
	local d = BC - M_SP
	if t < 15.7 then return mira(M_SP, d) * buscar(t, 2.2) end
	local w = 2 * math.pi * 1.4
	local th = w * (t - 28.8) * suave((t - 16.0) / 1.0)
	local pos
	local a0 = math.atan2(M_SP.Z - O.Z, M_SP.X - O.X)
	local function orb(tt)
		local a = a0 - 0.35 * math.max(0, tt - 17.5)
		return O + V(4.6 * math.cos(a), 4.2 + 0.5 * math.sin(tt * 1.4), 4.6 * math.sin(a))
	end
	if t < 17.5 then pos = M_SP:Lerp(orb(17.5), suave((t - 15.7) / 1.8))
	elseif t < 27.6 then pos = orb(t)
	elseif t < 28.8 then pos = orb(27.6):Lerp(R(0.4, 2.3, 0.2), suave((t - 27.6) / 1.2))
	else pos = R(0.4, 2.3, 0.2) + V(0, 3.2 * suave((t - 28.8) / 0.4), 0) end
	return CFrame.new(pos + V(0, CENTRO, 0)) * mira(V(), V(0, 0, -1)) * CFrame.Angles(th, 0, 0) * CFrame.new(0, -CENTRO, 0)
end
F.Dancer = function(t)
	local d = V(-0.1, 0, -1)
	if t < 16.0 then return mira(M_DA, d) end
	return flota(M_DA, d, t, 16.0, 6, 4, 2, function(k, tt) return CFrame.Angles(0, 0.5 * math.sin((tt - 16) * 1.2) * k, 0) end)
end
local GRAPA = R(9.0, 3.6, 4.6)
F.WallGuy = function(t)
	local d = BC - M_WG
	if t < 15.8 then return mira(M_WG, d) * buscar(t, 3.1) end
	local a = mira(M_WG, d)
	local lucha = math.rad(9) * math.sin(t * 9)
	local b = CFrame.new(GRAPA) * mira(V(), V(0, 0, -1)) * CFrame.Angles(0, 0, math.rad(-82) + lucha) * CFrame.new(0, -CENTRO, 0)
	return a:Lerp(b, suave((t - 15.8) / 1.2))
end
F.X1 = function(t)
	local d = BC - M_X1
	if t < 16.1 then return mira(M_X1, d) * buscar(t, 4) end
	return flota(M_X1, d, t, 16.1, 9, 4.5, 3, function(k, tt) return CFrame.Angles(0, 0, math.rad(55) * k) end)
end
F.X2 = function(t)
	local d = BC - M_X2
	if t < 16.3 then return mira(M_X2, d) * buscar(t, 5) end
	return flota(M_X2 + V(1.5, 0, 1) * suave((t - 16.3) / 5), d, t, 16.3, 8, 4, 4, function(k, tt) return CFrame.Angles(math.rad(-35) * k, 0, 0) end)
end
F.X3 = function(t)
	local d = BC - M_X3
	if t < 16.4 then return mira(M_X3, d) * buscar(t, 6) end
	return flota(M_X3, d, t, 16.4, 10, 5, 5, function(k, tt) return CFrame.Angles(0, 0.9 * (tt - 16.4) * k, math.rad(20) * k) end)
end

local REPARTO = {{"Max", "Max"}, {"Vecino1", "P1"}, {"Vecino2", "P2"}, {"Vecino3", "WallGuy"}, {"Vecino4", "Spinner"}, {"Vecino5", "Dancer"}, {"Vecino6", "X1"}, {"Vecino7", "X2"}, {"Vecino8", "X3"}}
for _, r in ipairs(REPARTO) do
	local o = preparar(r[1], r[2]) o.f = F[r[2]]
	anim(r[2], (r[2] == "Dancer") and "dance" or "idle")
end
-- brazos de Max para "mirarse las manos"
local MX = act.Max.m
local RSh, LSh = MX.Torso:FindFirstChild("Right Shoulder"), MX.Torso:FindFirstChild("Left Shoulder")
local RC0, LC0 = RSh and RSh.C0, LSh and LSh.C0
local function manos(k)
	if RSh then RSh.C0 = RC0 * CFrame.Angles(0, 0, math.rad(78) * k) end
	if LSh then LSh.C0 = LC0 * CFrame.Angles(0, 0, math.rad(-78) * k) end
end

-- ===== props =====
local BT = LB.Boton local BTcf = BT.CFrame
local LT = LB.Letrita local LTsize = LT.Size local LTcf = LT.CFrame
local LTgui = LT:FindFirstChildOfClass("SurfaceGui")
local flotan = {}
local rng = Random.new(11)
for _, x in ipairs(LB.Flotan:GetChildren()) do
	table.insert(flotan, {o = x, cf = x:IsA("Model") and x:GetPivot() or x.CFrame, t0 = 15.8 + rng:NextNumber(0, 1.2), h = rng:NextNumber(4, 11),
		r = V(rng:NextNumber(-0.8, 0.8), rng:NextNumber(-0.6, 0.6), rng:NextNumber(-0.8, 0.8)), ph = rng:NextNumber(0, 6)})
end
local function props(t)
	local hund = 0
	if t >= 9.4 and t < 9.9 then hund = 1 - suave((t - 9.65) / 0.25) end
	if t >= 28.8 then hund = 1 end
	BT.CFrame = BTcf * CFrame.new(-0.28 * hund, 0, 0) -- eje X del cilindro apunta hacia arriba
	BT.Luz.Brightness = 1.5 + 4 * hund
	-- letrita "RESET ALL PLAYERS"
	if t < 26.4 then LT.Transparency = 1 if LTgui then LTgui.Enabled = false end
	else
		local k = math.clamp((t - 26.4) / 0.25, 0, 1)
		local s = (k < 1) and (0.2 + 1.0 * suave(k) + 0.15 * math.sin(k * math.pi)) or 1
		LT.Transparency = 0 if LTgui then LTgui.Enabled = true end
		LT.Size = LTsize * s LT.CFrame = LTcf
	end
	for _, q in ipairs(flotan) do
		local k = suave((t - q.t0) / 4)
		local cf = q.cf
		if t > q.t0 then
			local tt = t - q.t0
			cf = CFrame.new(q.cf.Position + V(0, q.h * k + 0.3 * math.sin(t * 1.5 + q.ph) * k, 0)) * CFrame.Angles(q.r.X * tt * k, q.r.Y * tt * k, q.r.Z * tt * k) * (q.cf - q.cf.Position)
		end
		if q.o:IsA("Model") then q.o:PivotTo(cf) else q.o.CFrame = cf end
	end
end

-- ===== eventos =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
ev(0.0, function() for _, n in ipairs({"Max", "P1", "P2", "WallGuy", "Spinner", "X1", "X2", "X3"}) do cara(n, "normal") end cara("Dancer", "feliz") end)
ev(0.8, function() anim("Max", "walk", true, 0.85) anim("P1", "point", false) cara("P1", "sospecha") end)
ev(2.6, function() anim("P1", "idle") cara("P2", "sospecha") end)
ev(4.6, function() anim("Max", "idle") end)
ev(4.8, function() anim("P1", "point", false) cara("P1", "miedo") cara("P2", "preocupado") cara("X1", "preocupado") end)
ev(5.6, function() cara("Max", "sospecha") end)
ev(5.9, function() anim("P1", "idle") end)
ev(7.0, function() cara("Max", "feliz") end)
ev(8.85, function() anim("Max", "point") cara("Max", "decidido") end)
ev(9.4, function() for _, n in ipairs({"P1", "P2", "WallGuy", "Spinner", "X1", "X2", "X3"}) do cara(n, "miedo") end anim("X2", "jump", false) end)
ev(10.0, function() anim("Max", "idle") cara("Max", "normal") for _, n in ipairs({"P1", "P2", "WallGuy", "Spinner", "X1", "X2", "X3"}) do cara(n, "sospecha") end end)
ev(10.4, function() anim("X2", "idle") end)
ev(11.0, function() cara("Max", "sorpresa") end)
ev(12.0, function() anim("Max", nil) cara("Max", "normal") end)
ev(13.0, function() anim("Max", "idle") cara("Max", "feliz") end)
ev(14.2, function() anim("Max", "walk", true, 0.45) end)
ev(15.6, function() anim("P1", "fall") cara("P1", "miedo") end)
ev(15.7, function() anim("Spinner", "fall") cara("Spinner", "sorpresa") end)
ev(15.8, function() anim("WallGuy", "cheer") cara("WallGuy", "miedo") end)
ev(15.9, function() anim("P2", "fall") cara("P2", "sorpresa") end)
ev(16.1, function() anim("X1", "fall") cara("X1", "miedo") end)
ev(16.3, function() anim("X2", "fall") cara("X2", "preocupado") end)
ev(16.4, function() anim("X3", "laugh") cara("X3", "feliz") end)
ev(19.0, function() cara("P2", "miedo") end)
ev(22.6, function() anim("Max", "idle") cara("Max", "sorpresa") end)
ev(24.0, function() cara("Max", "normal") end)
ev(25.8, function() cara("Max", "feliz") end)
ev(26.6, function() cara("Max", "sorpresa") end)
ev(27.2, function() cara("Max", "miedo") end)
table.sort(eventos, function(a, b) return a.t < b.t end)

-- ===== reloj =====
local siguiente, plano_n = 1, 0
local hecho = false
local parp = 0
RunService.Heartbeat:Connect(function()
	local t = ahora()
	while siguiente <= #eventos and t >= eventos[siguiente].t do
		local e = eventos[siguiente] siguiente = siguiente + 1
		local ok, err = pcall(e.fn) if not ok then warn("Evento " .. e.t .. ": " .. tostring(err)) end
	end
	local tp = math.max(t, 0)
	local ok, err = pcall(props, tp)
	if not ok then warn("props: " .. tostring(err)) end
	-- manos de Max (12.0 - 13.0)
	local km = 0
	if tp >= 12.0 and tp < 13.0 then km = suave((tp - 12.0) / 0.2) * (1 - suave((tp - 12.8) / 0.2)) end
	pcall(manos, km)
	for _, o in pairs(act) do
		if o.f and o.hrp.Parent and o.hrp.Anchored then o.hrp.CFrame = o.f(tp) * CFrame.new(0, o.alt, 0) end
	end
	-- parpadeo cada 2.7 s
	local pb = math.floor(tp / 2.7)
	if pb ~= parp then parp = pb
		for _, o in pairs(act) do pcall(Caras.parpadear, o.m, true) end
		task.delay(0.12, function() for _, o in pairs(act) do pcall(Caras.parpadear, o.m, false) end end)
	end
	if t >= 0 then
		local P = Planos.planos
		while plano_n < #P and t >= P[plano_n + 1].t0 do
			plano_n = plano_n + 1
			Cue:FireAllClients(plano_n)
			print(string.format("SHOT %d %.2f %.2f", plano_n, P[plano_n].t0, P[plano_n].t1))
		end
		if t >= Planos.total and not hecho then hecho = true print("DONE") end
	end
end)
workspace:SetAttribute("T0Boton", nil)
workspace:SetAttribute("BotonListo", true)
Listo.OnServerEvent:Connect(function()
	if T0 == math.huge then
		T0 = workspace:GetServerTimeNow() + 1.0
		workspace:SetAttribute("T0Boton", T0)
		print("READY T0 fijado")
	end
end)
