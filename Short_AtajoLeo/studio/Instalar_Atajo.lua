-- Instalador del short del atajo: apaga scripts de otros episodios, crea ShortAtajo (Planos, Listo, Cue), Director y Cámara.
local RS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local apag = {}
for _, c in ipairs({SSS, SPS}) do for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Atajo") then s.Enabled = false table.insert(apag, s.Name) end end end
for _, x in ipairs({RS:FindFirstChild("ShortAtajo"), SSS:FindFirstChild("Director_Atajo"), SPS:FindFirstChild("Camara_Atajo")}) do if x then x:Destroy() end end
local f = Instance.new("Folder") f.Name = "ShortAtajo" f.Parent = RS
local pl = Instance.new("ModuleScript") pl.Name = "Planos" pl.Source = [==[-- Planos del short "Cuando tu amigo conoce un atajo" (ModuleScript en ReplicatedStorage/ShortAtajo/Planos)
-- s = actor (cabeza) + d (dirección hacia la cámara) + dist; o p = punto + cam = posición. mov: in/out/still/snap/whip/sube
local V = Vector3.new
local O = V(0, 150, 0)
local function R(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 60.0
P.tarjeta = {43.6, 45.6} -- tarjeta "40 minutos después" (color morado oscuro; el texto se pone en la edición)
P.planos = {
	-- HOOK
	{n = 1, t0 = 0.0, t1 = 0.9, s = "Leo", d = V(0.35, 0.08, -1), dist = 5.2, ly = -0.3, fov = 44, mov = "in"},
	{n = 2, t0 = 0.9, t1 = 2.0, p = R(1, 2.6, 9), cam = R(5.5, 5.2, -5.5), fov = 55, mov = "out"},
	{n = 3, t0 = 2.0, t1 = 2.8, s = "Max", d = V(-0.45, 0.1, 1), dist = 4.4, ly = -0.3, fov = 42, mov = "still"},
	{n = 4, t0 = 2.8, t1 = 3.9, s = "Leo", d = V(0.85, 0.15, -0.55), dist = 7, ly = -0.8, fov = 45, mov = "in", dutch = 5},
	-- FLASHBACK: el camión rojo
	{n = 5, t0 = 3.9, t1 = 5.0, p = V(9, 3, 101), cam = V(24, 5, 114), fov = 50, mov = "whip"},
	{n = 6, t0 = 5.0, t1 = 6.2, p = V(12.8, 2.8, 103.4), cam = V(20, 4, 108.5), fov = 45, mov = "in"},
	{n = 7, t0 = 6.2, t1 = 7.6, s = "Leo", d = V(1, 0.12, 0.25), dist = 5, ly = -0.3, fov = 42, mov = "in"},
	{n = 8, t0 = 7.6, t1 = 8.9, s = "Leo", d = V(1, -0.25, 0.35), dist = 6.5, ly = -0.9, fov = 50, mov = "still", dutch = -6},
	-- NOOB Y EL CAMINO NORMAL
	{n = 9, t0 = 8.9, t1 = 10.2, s = "Noob", d = V(0.75, 0.1, -0.3), dist = 5, ly = -0.3, fov = 45, mov = "in"},
	{n = 10, t0 = 10.2, t1 = 12.0, p = R(-3, 1.5, 20), cam = R(-5, 6, -2), fov = 55, mov = "in"},
	{n = 11, t0 = 12.0, t1 = 13.2, s = "Leo", d = V(-0.9, 0.1, -0.5), dist = 4.8, ly = -0.3, fov = 42, mov = "still"},
	{n = 12, t0 = 13.2, t1 = 14.4, s = "Noob", d = V(-0.7, 0.35, -0.7), dist = 9, ly = -1, fov = 50, mov = "still"},
	-- ATAJO 1: LA ROCA Y EL MURO INVISIBLE
	{n = 13, t0 = 14.4, t1 = 15.2, s = "Leo", d = V(0.75, 0.1, -0.7), dist = 6, ly = -0.5, fov = 45, mov = "snap", shake = true},
	{n = 14, t0 = 15.2, t1 = 16.3, s = "Max", d = V(0.4, 0.45, -1), dist = 11, ly = -1, fov = 55, mov = "still"},
	{n = 15, t0 = 16.3, t1 = 16.9, p = R(10.4, 2.6, 9.0), cam = R(13.2, 3.4, 4.6), fov = 46, mov = "snap", shake = true},
	{n = 16, t0 = 16.9, t1 = 18.0, p = R(15, -1, 5), cam = R(25, 9, -8), fov = 55, mov = "still"},
	{n = 17, t0 = 18.0, t1 = 18.9, p = R(0, 2.7, -5), cam = R(1.5, 3.5, 1.2), fov = 48, mov = "in"},
	{n = 18, t0 = 18.9, t1 = 19.6, s = "Max", d = V(0.3, 0.1, 1), dist = 4.2, ly = -0.3, fov = 40, mov = "still"},
	-- ATAJO 2: EL PUENTE "SECRETO"
	{n = 19, t0 = 19.6, t1 = 20.6, s = "Leo", d = V(0.25, 0.1, -1), dist = 5.5, ly = -0.4, fov = 45, mov = "in"},
	{n = 20, t0 = 20.6, t1 = 22.4, p = R(13.6, 0.8, 20), cam = R(19, 5, 3), fov = 50, mov = "in"},
	{n = 21, t0 = 22.4, t1 = 23.6, s = "Max", d = V(0.15, 0.1, 1), dist = 4.3, ly = -0.3, fov = 40, mov = "in"},
	{n = 22, t0 = 23.6, t1 = 25.0, p = R(12.5, 3, 6.3), cam = R(17.5, 4.2, 0.2), fov = 48, mov = "still"},
	{n = 23, t0 = 25.0, t1 = 26.6, s = "Leo", d = V(0.85, 0.1, 0.5), dist = 4.6, ly = -0.3, fov = 40, mov = "still", dutch = 4},
	{n = 24, t0 = 26.6, t1 = 27.3, p = R(13.6, 0.7, 9.4), cam = R(15.4, 1.2, 12.6), fov = 46, mov = "in"},
	{n = 25, t0 = 27.3, t1 = 28.0, p = R(13.6, 2.5, 10), cam = R(20, 6, 1.5), fov = 55, mov = "snap", shake = true},
	{n = 26, t0 = 28.0, t1 = 28.6, s = "Leo", d = V(0.85, 0.1, 0.5), dist = 4.0, ly = -0.3, fov = 38, mov = "still"},
	{n = 27, t0 = 28.6, t1 = 29.4, p = R(0, 2.7, -5), cam = R(1.2, 3.4, 1.4), fov = 48, mov = "in"},
	{n = 28, t0 = 29.4, t1 = 31.0, s = "Max", d = V(-0.2, 0.05, 1), dist = 4, ly = -0.3, fov = 40, mov = "still"},
	-- ATAJO 3: LA CINTA
	{n = 29, t0 = 31.0, t1 = 32.2, s = "Leo", d = V(-0.3, 0.12, -1), dist = 5.5, ly = -0.4, fov = 45, mov = "in"},
	{n = 30, t0 = 32.2, t1 = 33.9, p = R(-10.5, 0, 24), cam = R(-2.5, 6.5, 9.5), fov = 50, mov = "in"},
	{n = 31, t0 = 33.9, t1 = 34.6, s = "Max", d = V(1, 0.3, 0.35), dist = 8, ly = -0.8, fov = 50, mov = "still"},
	{n = 32, t0 = 34.6, t1 = 35.6, s = "Max", d = V(0, 0.1, 1), dist = 6, ly = -0.4, fov = 45, mov = "in", shake = true},
	{n = 33, t0 = 35.6, t1 = 36.6, p = R(-10.5, 0.8, 14), cam = R(-7.2, 1.3, 14.4), fov = 46, mov = "still"},
	{n = 34, t0 = 36.6, t1 = 37.6, p = R(-10.5, -0.5, 11), cam = R(-4, 4, 14.5), fov = 55, mov = "still"},
	{n = 35, t0 = 37.6, t1 = 38.6, p = R(0, 2.5, -5), cam = R(1, 3.0, 0.8), fov = 48, mov = "in"},
	{n = 36, t0 = 38.6, t1 = 40.4, s = "Max", d = V(0.15, 0, 1), dist = 3.8, ly = -0.3, fov = 38, mov = "still", dutch = 6},
	{n = 37, t0 = 40.4, t1 = 41.8, s = "Leo", d = V(0.6, 0.1, -0.8), dist = 5, ly = -0.3, fov = 42, mov = "in"},
	{n = 38, t0 = 41.8, t1 = 43.6, s = "Leo", d = V(0.45, 0.05, -0.9), dist = 3.9, ly = -0.3, fov = 38, mov = "still"},
	-- TARJETA + META
	{n = 39, t0 = 43.6, t1 = 45.6, p = R(0, 3, 70), cam = R(-6, 6, 52), fov = 50, mov = "still"},
	{n = 40, t0 = 45.6, t1 = 47.0, p = R(0, 3, 64.5), cam = R(-3, 4.5, 78), fov = 50, mov = "in"},
	{n = 41, t0 = 47.0, t1 = 48.0, s = "NoobSilla", d = V(-0.4, 0.12, -0.9), dist = 4.5, ly = -0.2, fov = 40, mov = "in"},
	{n = 42, t0 = 48.0, t1 = 49.8, p = R(0, 3, 68.4), cam = R(4.0, 3.6, 71.0), fov = 45, mov = "still"},
	{n = 43, t0 = 49.8, t1 = 50.9, s = "Max", d = V(0.86, 0.1, 0.5), dist = 3.8, ly = -0.3, fov = 38, mov = "still"},
	{n = 44, t0 = 50.9, t1 = 52.3, s = "Leo", d = V(0.75, 0.1, 0.65), dist = 4, ly = -0.3, fov = 40, mov = "in"},
	{n = 45, t0 = 52.3, t1 = 53.6, s = "Max", d = V(0.35, 0.1, 1), dist = 4.5, ly = -0.3, fov = 42, mov = "still", dutch = 7},
	{n = 46, t0 = 53.6, t1 = 54.6, p = R(2.5, 2.6, 70.5), cam = R(-6.5, 4.5, 76), fov = 50, mov = "out"},
	{n = 47, t0 = 54.6, t1 = 57.0, s = "Max", d = V(-0.2, 0.15, -1), dist = 5, ly = -0.4, fov = 45, mov = "in"},
	{n = 48, t0 = 57.0, t1 = 60.0, p = R(0, 6, 70), cam = R(0, 5, 52), fov = 55, mov = "sube"},
}
return P
]==] pl.Parent = f
Instance.new("RemoteEvent", f).Name = "Listo" Instance.new("RemoteEvent", f).Name = "Cue"
local d = Instance.new("Script") d.Name = "Director_Atajo" d.Source = [==[-- Director del short "Cuando tu amigo conoce un atajo" (Script en ServerScriptService/Director_Atajo)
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
local CHAIR = R(6.5, 0, 73) * CFrame.Angles(0, math.rad(20), 0)
local MF, LF = R(-1.8, 0, 68.2), R(1.8, 0, 68.6)        -- meta
local DNOOB = CHAIR.LookVector
local CAM_FIN = R(-2, 0, 61.5)
-- flashback en el pueblo (coordenadas del mundo, junto al camión)
local ESC = V(10.55, 1.03, 104)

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
		if t < 4.9 then local k = (t - 4.2) / 0.7 return mira(ESC:Lerp(V(12.6, 0, 104), k) + V(0, 1.2 * math.sin(math.pi * k), 0), V(1, 0, 0)) end
		if t < 6.3 then return anda({V(12.6, 0, 104), V(14.5, 0, 101.5)}, t, 4.9, 6.3, 0.08) end
		return mira(V(14.5, 0, 101.5), gira(V(0.6, 0, -0.8), V(1, 0, 0.15), t, 6.3, 0.4))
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
	if t < 31.2 then return anda(RUTA_LC, t, 27.6, 31.2, 0.08) end
	if t < 43.6 then
		local d = gira(V(0, 0, 1), V(-0.3, 0, -1), t, 31.2, 0.3)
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
	if t >= 16.3 and t < 17.0 then MURO.Transparency = 0.3 + 0.7 * suave((t - 16.3) / 0.7) else MURO.Transparency = 1 end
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
ev(27.6, function() anim("Leo", "walk", true, 1.4) end)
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
]==] d.Parent = SSS
local c = Instance.new("LocalScript") c.Name = "Camara_Atajo" c.Source = [==[-- Cámara del short del atajo (LocalScript en StarterPlayerScripts/Camara_Atajo). Vertical por giro de 90 grados.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt(Vector3.new(0, 156, -12), Vector3.new(0, 152, 0)) * CFrame.Angles(0, 0, math.rad(90))
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
UIS.MouseIconEnabled = false
if plr.Character then plr.Character:Destroy() end
plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui

local carpeta = RS:WaitForChild("ShortAtajo")
local Planos = require(carpeta:WaitForChild("Planos"))
local S = Planos.planos
local actores = workspace:WaitForChild("Actores")
repeat task.wait(0.1) until workspace:GetAttribute("AtajoListo")
carpeta.Listo:FireServer()
local T0
repeat T0 = workspace:GetAttribute("T0Atajo") task.wait() until T0

local function punto(sp)
	if sp.s then
		local a = actores:FindFirstChild(sp.s)
		if a then local h = a:FindFirstChild("Head") if h then return h.Position end end
	end
	return sp.p or Vector3.zero
end
local ultimo = {}
RunService:BindToRenderStep("CamAtajo", Enum.RenderPriority.Camera.Value + 1, function()
	local t = workspace:GetServerTimeNow() - T0
	local tj = Planos.tarjeta
	if t < 0 then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif t >= Planos.total then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	elseif tj and t >= tj[1] and t < tj[2] then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(38, 16, 64)
	else tapa.Visible = false end
	local tt = math.clamp(t, 0, Planos.total - 0.001)
	local sp = S[1]
	for _, x in ipairs(S) do if tt >= x.t0 then sp = x end end
	local lt = tt - sp.t0
	local du = sp.t1 - sp.t0
	local u = math.clamp(lt / du, 0, 1)
	local e = u * u * (3 - 2 * u)
	local base = punto(sp)
	if base.Y < -100 then base = ultimo[sp.n] or base end -- actor fuera de cuadro: se queda en la última posición
	ultimo[sp.n] = base
	local objetivo = base + Vector3.new(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then
		if lt < 0.3 then k = 1.4 - 0.4 * (lt / 0.3) else k = 1 - 0.05 * (lt - 0.3) / math.max(du - 0.3, 0.1) end
	end
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k else pos = objetivo + sp.d.Unit * sp.dist * k end
	if sp.mov == "sube" then pos = pos + Vector3.new(0, 22 * e, 0) objetivo = objetivo + Vector3.new(0, 40 * e, 0) end
	local roll = 90 + (sp.dutch or 0)
	if sp.mov == "whip" then roll = roll - 360 * (1 - u) ^ 3 end
	local cf = CFrame.lookAt(pos, objetivo)
	if sp.shake and lt > 0.05 then
		local a = math.max(0, 0.6 - (lt - 0.05))
		cf = cf * CFrame.new(math.sin(t * 70) * a * 0.4, math.sin(t * 53) * a * 0.4, 0)
	end
	cam.FieldOfView = sp.fov or 50
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
end)
]==] c.Parent = SPS
local function ck(s) s = s:gsub("\r", "") local h = 0 for i = 1, #s do h = (h + string.byte(s, i)) % 1000000007 end return #s .. "/" .. h end
local V, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local O = V(0, 150, 0) local function R(x, y, z) return CF(O + V(x, y, z)) end
local OB = workspace.ObbyAtajo local DEC = OB.Decorado
local giro = R(-13.5, 0, 8) * CFrame.Angles(0, math.rad(-30), 0)
local postes = {} for _, p in ipairs(DEC:GetChildren()) do if p.Name == "Poste" then table.insert(postes, p) end end
postes[1].CFrame = giro * CF(-1.6, 3, 0.2) postes[2].CFrame = giro * CF(1.6, 3, 0.2)
DEC.Letrero.Size = V(4.4, 2.6, 0.35) DEC.Letrero.CFrame = giro * CF(0, 4.6, 0)
DEC.PosteSecreto.CFrame = R(16.2, 1.5, 8.2) DEC.CartelSecreto.CFrame = R(16.2, 3.1, 8.1)
DEC.Silla:Destroy()
local silla = Instance.new("Folder") silla.Name = "Silla" silla.Parent = DEC
local M = Enum.Material
local function P(n, s, cf, c, mat) local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = false x.Color = c x.Material = mat or M.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth x.Parent = silla return x end
local SB = R(6.5, 0, 73) * CFrame.Angles(0, math.rad(20), 0)
for _, x in ipairs({-1.3, 1.3}) do
	P("Pata", V(0.18, 1.1, 0.18), SB * CF(x, 0.55, -0.9), C3(240, 240, 240), M.Metal)
	P("Pata", V(0.18, 1.1, 0.18), SB * CF(x, 0.55, 0.9), C3(240, 240, 240), M.Metal)
end
for k = 0, 4 do P("Lona", V(2.5, 0.1, 0.42), SB * CF(0, 1.1, -0.9 + k * 0.42), (k % 2 == 0) and C3(60, 170, 230) or C3(250, 250, 250), M.Fabric) end
for k = 0, 4 do P("Respaldo", V(2.5, 0.42, 0.1), SB * CF(0, 1.3 + k * 0.4, 1.15 + 0.15 * k) * CFrame.Angles(math.rad(-20), 0, 0), (k % 2 == 0) and C3(60, 170, 230) or C3(250, 250, 250), M.Fabric) end
print("PARCHE1 OK")
print("INSTALADO dir=" .. ck(d.Source) .. " pla=" .. ck(pl.Source) .. " cam=" .. ck(c.Source) .. " apagados:" .. table.concat(apag, ","))
