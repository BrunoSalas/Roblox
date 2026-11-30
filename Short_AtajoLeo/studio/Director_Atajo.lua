-- Director del short "Cuando tu amigo conoce un atajo" (Script en ServerScriptService/Director_Atajo)
-- Actores con el cuerpo articulado (R15 + AnimationConstraint). Posiciones de pies por tiempo; raíz anclada.
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local carpeta = RS:WaitForChild("ShortAtajo")
local Planos = require(carpeta:WaitForChild("Planos"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
Players.CharacterAutoLoads = false
local V, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local T0 = math.huge
local function ahora() if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end
local O = V(0, 150, 0)
local function R(x, y, z) return O + V(x, y, z) end
local OB = workspace:WaitForChild("ObbyAtajo")
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(pos, dir) dir = plano(dir) if dir.Magnitude < 0.01 then dir = V(0, 0, 1) end return CFrame.lookAt(pos, pos + dir.Unit) end
local function gira(d0, d1, t, t0, dur) return plano(d0).Unit:Lerp(plano(d1).Unit, suave((t - t0) / dur)) end
local FUERA = CF(0, -200, 0) -- bajo el terreno (encima de FallenPartsDestroyHeight)
-- recorre una polilínea a velocidad constante entre t0 y t1; devuelve pie y dirección
local function ruta(pts, t, t0, t1)
	local L, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d L = L + d end
	local s = math.clamp((t - t0) / (t1 - t0), 0, 1) * L
	for i = 1, #pts - 1 do
		if s <= seg[i] or i == #pts - 1 then local k = math.clamp(s / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], k), pts[i + 1] - pts[i] end
		s = s - seg[i]
	end
end
local function anda(pts, t, t0, t1, bob)
	local p, d = ruta(pts, t, t0, t1)
	return mira(p + V(0, (bob or 0.08) * math.abs(math.sin(t * 9)), 0), d)
end

-- ===== marcas =====
local S = R(0, 0, -5)                                   -- spawn / checkpoint
local M0, L0, N0 = R(1.5, 0, 2.5), R(-1, 0, 6), R(-4.8, 0, 4.6)
local LB, LC = R(11.3, 0, 5.6), R(-6.0, 0, 4.2)         -- Leo junto al puente / junto a la cinta
local MB = R(13.6, 0, 7)                               -- Max frente al puente
local CHAIR = CF(R(6.5, 0, 73)) * CFrame.Angles(0, math.rad(20), 0)
local MF, LF = R(-1.8, 0, 68.2), R(1.8, 0, 68.6)        -- meta
local DNOOB = CHAIR.LookVector
local CAM_FIN = R(-2, 0, 61.5)
-- flashback en el pueblo (coordenadas del mundo, junto al camión)
local ESC = V(-27.45, 1.03, 94)

-- ===== preparación =====
for _, n in ipairs({"Actores", "PropsShort"}) do local x = workspace:FindFirstChild(n) if x then x:Destroy() end end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local PF = Instance.new("Folder") PF.Name = "PropsShort" PF.Parent = workspace
local ANIM = {idle = 507766388, walk = 507777826, run = 507767714, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, jump = 507765000, fall = 507767968}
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
	m:PivotTo(FUERA)
	m.Parent = A
	pcall(Caras.crear, m)
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local tracks = {}
	for k, id in pairs(ANIM) do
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
-- gira la pose de reposo de una articulación (AnimationConstraint o Motor6D)
local function rotar(m, junta, ang)
	local j = m:FindFirstChild(junta, true) if not j then return end
	if j:IsA("AnimationConstraint") then j.Attachment0.CFrame = j.Attachment0.CFrame * CFrame.Angles(ang, 0, 0)
	elseif j:IsA("Motor6D") then j.C0 = j.C0 * CFrame.Angles(ang, 0, 0) end
end

local REPARTO = {{"Max", "Max"}, {"Leo", "Leo"}, {"Noob", "Noob"}, {"Noob", "NoobSilla"}}
for _, r in ipairs(REPARTO) do preparar(r[1], r[2]) end
-- Noob sentado: muslos adelante, rodillas abajo, brazo derecho con el jugo cerca de la boca
local NS = act.NoobSilla.m
rotar(NS, "LeftHip", math.rad(88)) rotar(NS, "RightHip", math.rad(88))
rotar(NS, "LeftKnee", math.rad(-88)) rotar(NS, "RightKnee", math.rad(-88))
rotar(NS, "RightShoulder", math.rad(55)) rotar(NS, "RightElbow", math.rad(85))
do
	local h = NS.RightHand
	local jugo = Instance.new("Part") jugo.Name = "Jugo" jugo.Size = V(0.5, 0.75, 0.38) jugo.Color = C3(255, 150, 30) jugo.Massless = true jugo.CanCollide = false jugo.Anchored = false
	jugo.CFrame = h.CFrame * CF(0, -0.1, -0.45) jugo.Parent = NS
	local w = Instance.new("WeldConstraint") w.Part0 = h w.Part1 = jugo w.Parent = jugo
	local pa = Instance.new("Part") pa.Name = "Pajita" pa.Size = V(0.06, 0.6, 0.06) pa.Color = C3(255, 255, 255) pa.Massless = true pa.CanCollide = false
	pa.CFrame = jugo.CFrame * CF(0.1, 0.6, -0.05) * CFrame.Angles(math.rad(-25), 0, 0) pa.Parent = NS
	local w2 = Instance.new("WeldConstraint") w2.Part0 = jugo w2.Part1 = pa w2.Parent = pa
	local et = Instance.new("Part") et.Name = "Etiqueta" et.Size = V(0.52, 0.3, 0.39) et.Color = C3(80, 200, 80) et.Massless = true et.CanCollide = false
	et.CFrame = jugo.CFrame * CF(0, 0.05, 0) et.Parent = NS
	local w3 = Instance.new("WeldConstraint") w3.Part0 = jugo w3.Part1 = et w3.Parent = et
end
-- altura de la cadera sobre la raíz, para sentarlo justo sobre la lona (y = 1.2)
local hipOff do
	local m = act.NoobSilla.m
	local a = m.LowerTorso:FindFirstChild("LeftHipRigAttachment")
	hipOff = a and (m.HumanoidRootPart.CFrame:PointToObjectSpace((m.LowerTorso.CFrame * a.CFrame).Position)) or V(0, -1, 0)
end
for _, n in ipairs({"Max", "Leo", "Noob", "NoobSilla"}) do anim(n, "idle") end

-- ===== piezas de Max al romperse (cinemática propia, sin física) =====
local piezas = {}
local function romper(t)
	local src = act.Max.m
	local c = src:Clone() c.Name = "MaxPiezas"
	local h = c:FindFirstChildOfClass("Humanoid") if h then h:Destroy() end
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") or d:IsA("BallSocketConstraint") or d:IsA("HingeConstraint") then d:Destroy() end
	end
	c.Parent = A
	local rng = Random.new(5)
	local raiz = {"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"}
	local centro = c.UpperTorso.Position
	for _, n in ipairs(raiz) do
		local p = c:FindFirstChild(n)
		if p then
			p.Anchored = true
			local lado = (p.Position - centro) local lx = (lado.X >= 0) and 1 or -1
			if math.abs(lado.X) < 0.3 then lx = (rng:NextNumber() < 0.5) and -1 or 1 end
			table.insert(piezas, {p = p, cf0 = p.CFrame, t0 = t,
				v = V(lx * rng:NextNumber(7, 11), rng:NextNumber(14, 20), rng:NextNumber(-3, 4)),
				w = V(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9))})
		end
	end
	for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") and not d.Anchored then d.Anchored = false end end
	c.HumanoidRootPart:Destroy()
	return c
end
local function moverPiezas(t)
	for _, q in ipairs(piezas) do
		local tau = math.max(0, t - q.t0)
		local pos = q.cf0.Position + q.v * tau + V(0, -30 * tau * tau, 0)
		q.p.CFrame = CF(pos) * CFrame.Angles(q.w.X * tau, q.w.Y * tau, q.w.Z * tau) * (q.cf0 - q.cf0.Position)
	end
end
local rotos = {}

-- ===== actores =====
local F = {}
local CENTRO = 2.7 -- eje de giro para volteretas (pecho)
local function voltereta(pie, dir, ang, eje)
	return CF(pie + V(0, CENTRO, 0)) * mira(V(), dir) * (eje == "x" and CFrame.Angles(ang, 0, 0) or CFrame.Angles(0, 0, ang)) * CF(0, -CENTRO, 0)
end
local RUTA_A = {M0, R(12.3, 0, 0.5), R(12.3, 0, 6.3), R(10.4, 0, 8.6)}
local RUTA_B = {S, R(13.6, 0, -1), MB}
local RUTA_C = {S, R(-10.5, 0, -2), R(-10.5, 0, 8)}
F.Max = function(t)
	if t < 14.6 then
		local d = (t < 2.0) and (L0 - M0) or gira(L0 - M0, R(6.4, 0, 5.4) - M0, t, 2.0, 0.4)
		if t >= 9.0 then d = gira(R(6.4, 0, 5.4) - M0, N0 - M0, t, 9.0, 0.35) end
		if t >= 12.2 then d = gira(N0 - M0, L0 - M0, t, 12.2, 0.35) end
		return mira(M0, d)
	end
	if t < 16.3 then return anda(RUTA_A, t, 14.6, 16.3, 0.15) end
	local PA = R(10.4, 0, 8.6)
	if t < 16.45 then return mira(PA, V(0, 0, 1)) * CFrame.Angles(math.rad(-14) * suave((t - 16.3) / 0.1), 0, 0) end
	if t < 18.0 then
		local tau = t - 16.45
		local p = PA + V(10, 10, -4) * tau + V(0, -10 * tau * tau, 0)
		return voltereta(p, V(0, 0, 1), math.rad(-420) * tau, "x")
	end
	if t < 18.2 then return FUERA end
	if t < 19.6 then return mira(S, V(0, 0, 1)) end
	if t < 22.4 then return anda(RUTA_B, t, 19.6, 22.4, 0.1) end
	if t < 26.8 then
		local d = V(0, 0, 1)
		if t >= 23.6 then d = gira(V(0, 0, 1), LB - MB, t, 23.6, 0.35) end
		if t >= 26.0 then d = gira(LB - MB, V(0, 0, 1), t, 26.0, 0.3) end
		return mira(MB, d)
	end
	if t < 27.3 then return anda({MB, R(13.6, 0, 9.9)}, t, 26.8, 27.3, 0.06) end
	if t < 28.6 then return FUERA end
	if t < 31.0 then return mira(S, V(0, 0, 1)) end
	if t < 33.6 then return anda(RUTA_C, t, 31.0, 33.6, 0.1) end
	local B0 = R(-10.5, 0, 8)
	if t < 33.9 then return mira(B0 - V(0, 0.25 * math.sin(math.pi * (t - 33.6) / 0.3), 0), V(0, 0, 1)) end
	if t < 34.5 then
		local k = (t - 33.9) / 0.6
		return mira(B0:Lerp(R(-10.5, 0, 15.5), k) + V(0, 3.2 * math.sin(math.pi * k), 0), V(0, 0, 1))
	end
	if t < 36.6 then
		local z = 15.5 - (t - 34.5) * 1.2
		return mira(R(-10.5, 0.1 * math.abs(math.sin(t * 14)), z), V(0, 0, 1)) * CFrame.Angles(math.rad(-8), 0, 0)
	end
	if t < 37.6 then
		local tau = t - 36.6
		local z = 12.98 - 1.9 * suave(tau / 0.14)
		return voltereta(R(-10.5, -30 * tau * tau, z), V(0, 0, 1), math.rad(160) * tau, "x")
	end
	if t < 37.8 then return FUERA end
	if t < 43.6 then return mira(S, V(0, 0, 1)) * CFrame.Angles(math.rad(-7) * suave((t - 38.0) / 0.4), 0, 0) end
	if t < 45.6 then return FUERA end
	if t < 47.0 then return anda({R(-1.8, 0, 62.5), MF}, t, 45.6, 47.0, 0.06) end
	local d = gira(V(0, 0, 1), CHAIR.Position - MF, t, 47.0, 0.4)
	if t >= 52.3 then d = gira(CHAIR.Position - MF, LF - MF, t, 52.3, 0.8) end
	if t >= 54.6 then d = gira(LF - MF, CAM_FIN - MF, t, 54.6, 0.35) end
	return mira(MF, d)
end
local RUTA_LB = {L0, R(7, 0, 1.0), R(11.3, 0, 1.0), LB}
local RUTA_LC = {LB, R(11.3, 0, 1.0), R(-6.0, 0, 1.0), LC}
F.Leo = function(t)
	if t < 3.9 then return mira(L0, M0 - L0) end
	if t < 8.9 then -- flashback: baja del camión
		if t < 4.2 then return mira(ESC, V(1, 0, 0)) end
		if t < 4.9 then local k = (t - 4.2) / 0.7 return mira(ESC:Lerp(V(-25.4, 0, 94), k) + V(0, 1.2 * math.sin(math.pi * k), 0), V(1, 0, 0)) end
		if t < 6.3 then return anda({V(-25.4, 0, 94), V(-23.5, 0, 91.5)}, t, 4.9, 6.3, 0.08) end
		return mira(V(-23.5, 0, 91.5), gira(V(0.6, 0, -0.8), V(1, 0, 0.15), t, 6.3, 0.4))
	end
	if t < 14.4 then
		local d = gira(M0 - L0, N0 - L0, t, 8.9, 0.35)
		if t >= 13.9 then d = gira(N0 - L0, M0 - L0, t, 13.9, 0.3) end
		return mira(L0, d)
	end
	if t < 17.6 then return mira(L0, gira(M0 - L0, R(10.4, 0, 9) - L0, t, 14.4, 0.4)) end
	if t < 19.4 then return anda(RUTA_LB, t, 17.6, 19.4, 0.08) end
	if t < 27.6 then
		local d = gira(V(0, 0, 1), S - LB, t, 19.4, 0.4)
		if t >= 22.0 then d = gira(S - LB, MB - LB, t, 22.0, 0.4) end
		return mira(LB, d)
	end
	if t < 30.6 then return anda(RUTA_LC, t, 27.6, 30.6, 0.08) end
	if t < 43.6 then
		local d = gira(V(0, 0, 1), V(-0.3, 0, -1), t, 30.6, 0.3)
		if t >= 37.8 then d = gira(V(-0.3, 0, -1), S - LC, t, 37.8, 0.4) end
		return mira(LC, d)
	end
	if t < 45.6 then return FUERA end
	if t < 47.0 then return anda({R(1.8, 0, 62.5), LF}, t, 45.6, 47.0, 0.06) end
	local d = gira(V(0, 0, 1), CHAIR.Position - LF, t, 47.0, 0.4)
	if t >= 53.6 then d = gira(CHAIR.Position - LF, CAM_FIN - LF, t, 53.6, 0.5) end
	return mira(LF, d)
end
local RUTA_N = {N0, R(-4.8, 0, 9.5), R(0, 0, 12.0), R(0, 0, 14.6), R(-3, 1, 18.4), R(-3, 1, 19.5)}
F.Noob = function(t)
	if t < 12.6 then
		local d = gira(L0 - N0, R(0, 0, 13) - N0, t, 9.4, 0.3)
		if t >= 11.0 then d = gira(R(0, 0, 13) - N0, L0 - N0, t, 11.0, 0.3) end
		return mira(N0, d)
	end
	if t < 16.6 then
		local p, d = ruta(RUTA_N, t, 12.6, 16.6)
		return mira(p + V(0, 0.06 * math.abs(math.sin(t * 8)), 0), d)
	end
	return FUERA
end
F.NoobSilla = function(t)
	if t < 44.0 then return FUERA end
	local sorbo = (t > 45.9 and t < 46.6) and math.rad(4) * math.sin((t - 45.9) * 9) or 0
	-- cadera sobre la lona; el pie de referencia se calcula desde la raíz
	return CHAIR * CF(0, 1.68 - hipOff.Y, 0.1) * CFrame.Angles(sorbo, 0, 0) * CF(0, -act.NoobSilla.alt, 0)
end
act.NoobSilla.f = F.NoobSilla
for _, n in ipairs({"Max", "Leo", "Noob"}) do act[n].f = F[n] end

-- ===== props =====
local MURO = OB.Atajos.MuroInvisible
local ARO = OB.Decorado.SpawnAro local AROs = ARO.Size
local FLECHAS = OB.Flechas:GetChildren()
local fl0 = {} for _, f in ipairs(FLECHAS) do fl0[f] = f:GetPivot() end
local onda = Instance.new("Part") onda.Name = "OndaRespawn" onda.Shape = Enum.PartType.Cylinder onda.Material = Enum.Material.Neon onda.Color = C3(0, 255, 150)
onda.Anchored = true onda.CanCollide = false onda.Transparency = 1 onda.Size = V(0.15, 2, 2) onda.Parent = PF
local RESP = {18.2, 28.6, 37.8}
local function props(t)
	-- muro invisible: destello al chocar
	if t >= 16.3 and t < 17.0 then MURO.Transparency = 0.1 + 0.9 * suave((t - 16.3) / 0.7) else MURO.Transparency = 1 end
	-- flechas de la cinta hacia atrás (4 studs/s)
	for _, f in ipairs(FLECHAS) do
		local cf = fl0[f] local z0 = cf.Position.Z - O.Z
		local z = 14 + ((z0 - 14 - 4 * t) % 48)
		f:PivotTo(cf + V(0, 0, z - z0))
	end
	-- aro del spawn y onda de reaparición
	local k = 0
	for _, r in ipairs(RESP) do if t >= r - 0.1 and t < r + 0.7 then k = 1 - (t - r + 0.1) / 0.8 end end
	ARO.Size = AROs * (1 + 0.15 * k)
	local on = nil for _, r in ipairs(RESP) do if t >= r and t < r + 0.6 then on = (t - r) / 0.6 end end
	if on then onda.Transparency = on onda.Size = V(0.15, 2 + 8 * on, 2 + 8 * on) onda.CFrame = CF(S + V(0, 0.4 + 3 * on, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	else onda.Transparency = 1 end
end

-- ===== eventos =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
ev(0.0, function() cara("Max", "normal") cara("Leo", "decidido") cara("Noob", "feliz") cara("NoobSilla", "feliz") end)
ev(0.4, function() anim("Leo", "point", false) end)
ev(2.0, function() anim("Leo", "idle") cara("Max", "sospecha") end)
ev(4.2, function() anim("Leo", "jump", false) end)
ev(4.9, function() anim("Leo", "walk", true, 1.1) end)
ev(6.3, function() anim("Leo", "idle") end)
ev(6.6, function() anim("Leo", "point", false) cara("Leo", "feliz") end)
ev(8.0, function() anim("Leo", "idle") cara("Leo", "decidido") end)
ev(9.0, function() anim("Noob", "point", false) cara("Max", "normal") end)
ev(10.8, function() anim("Noob", "idle") end)
ev(12.2, function() cara("Leo", "sospecha") anim("Leo", "laugh", false, 1.2) end)
ev(12.6, function() anim("Noob", "walk", true, 0.9) cara("Noob", "normal") end)
ev(13.6, function() anim("Leo", "idle") cara("Leo", "decidido") end)
ev(14.4, function() anim("Leo", "point", false) cara("Max", "decidido") end)
ev(14.6, function() anim("Max", "run", true, 1.4) end)
ev(15.6, function() anim("Leo", "idle") end)
ev(16.3, function() anim("Max", "fall", true) cara("Max", "sorpresa") end)
ev(17.2, function() cara("Leo", "preocupado") end)
ev(18.0, function() cara("Leo", "decidido") end)
ev(18.2, function() anim("Max", "idle") cara("Max", "feliz") end)
ev(18.4, function() anim("Max", "cheer", false, 1.1) end)
ev(17.6, function() anim("Leo", "walk", true, 1.4) end)
ev(19.4, function() anim("Leo", "idle") end)
ev(19.6, function() anim("Max", "walk", true, 1.5) cara("Max", "normal") end)
ev(20.4, function() anim("Leo", "point", false) end)
ev(21.6, function() anim("Leo", "idle") end)
ev(22.4, function() anim("Max", "idle") cara("Max", "sospecha") end)
ev(23.6, function() cara("Max", "preocupado") end)
ev(25.0, function() anim("Leo", "point", false) cara("Leo", "feliz") end)
ev(26.2, function() anim("Leo", "idle") cara("Max", "decidido") end)
ev(26.8, function() anim("Max", "walk", true, 0.8) end)
ev(27.3, function() table.insert(rotos, romper(27.3)) end)
ev(27.35, function() cara("Leo", "sorpresa") end)
ev(28.2, function() cara("Leo", "decidido") end)
ev(28.6, function() anim("Max", "idle") cara("Max", "normal") for _, x in ipairs(rotos) do x:Destroy() end rotos = {} piezas = {} end)
ev(28.9, function() anim("Max", "wave", false, 0.55) end)
ev(27.6, function() anim("Leo", "walk", true, 1.7) end)
ev(30.6, function() anim("Leo", "idle") end)
ev(31.2, function() anim("Leo", "point", false) cara("Leo", "feliz") end)
ev(31.0, function() anim("Max", "walk", true, 1.4) cara("Max", "preocupado") end)
ev(32.6, function() anim("Leo", "idle") cara("Leo", "decidido") end)
ev(33.6, function() anim("Max", "idle") cara("Max", "decidido") end)
ev(33.9, function() anim("Max", "jump", false) end)
ev(34.5, function() anim("Max", "run", true, 2.2) cara("Max", "miedo") end)
ev(36.6, function() anim("Max", "fall", true) cara("Max", "sorpresa") end)
ev(37.8, function() anim("Max", "idle", true, 0.5) cara("Max", "preocupado") end)
ev(41.8, function() cara("Leo", "feliz") anim("Leo", "point", false) end)
ev(43.0, function() anim("Leo", "idle") end)
ev(45.6, function() anim("Max", "walk", true, 0.7) anim("Leo", "walk", true, 0.7) cara("Max", "preocupado") cara("Leo", "normal") end)
ev(47.0, function() anim("Max", "idle") anim("Leo", "idle") cara("Max", "sorpresa") cara("Leo", "sorpresa") end)
ev(48.6, function() cara("Max", "normal") end)
ev(49.9, function() cara("Max", "sospecha") end)
ev(50.9, function() cara("Leo", "decidido") anim("Leo", "point", false) end)
ev(52.3, function() anim("Leo", "idle") end)
ev(53.6, function() anim("Leo", "laugh", false) cara("Leo", "feliz") end)
ev(54.6, function() cara("Max", "feliz") end)
ev(55.0, function() anim("Max", "point", false) cara("Max", "decidido") end)
ev(56.4, function() anim("Max", "idle") cara("Max", "feliz") end)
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
	local ok, err = pcall(props, tp) if not ok then warn("props: " .. tostring(err)) end
	pcall(moverPiezas, tp)
	for _, o in pairs(act) do
		if o.f and o.hrp.Parent then
			local cf = o.f(tp)
			if cf == FUERA then o.hrp.CFrame = FUERA else o.hrp.CFrame = cf * CF(0, o.alt, 0) end
		end
	end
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
workspace:SetAttribute("T0Atajo", nil)
workspace:SetAttribute("AtajoListo", true)
Listo.OnServerEvent:Connect(function()
	if T0 == math.huge then
		T0 = workspace:GetServerTimeNow() + 1.0
		workspace:SetAttribute("T0Atajo", T0)
		print("READY T0 fijado")
	end
end)
