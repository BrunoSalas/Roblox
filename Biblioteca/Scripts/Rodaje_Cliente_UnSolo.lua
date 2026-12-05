-- Rodaje_UnSolo (LocalScript en StarterPlayerScripts): "En este pueblo, todos tienen un solo respawn"
-- Todo en el cliente y determinista por tiempo t (sirve para PREVIEW con atributos PREVIEW / PREVLIST).
-- Necesita: ReplicatedStorage.RepartoUSR (copia de ServerStorage.Reparto), ReplicatedStorage.Ep01.Caras, workspace.SetUSR.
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
local REP = RS:WaitForChild("RepartoUSR")
local SET = workspace:WaitForChild("SetUSR")
local Pueblo = workspace:WaitForChild("Pueblo")
-- ===== helpers
local function cl(x) return math.clamp(x, 0, 1) end
local function sm(x) x = cl(x) return x * x * (3 - 2 * x) end
local function inR(t, a, b) return t >= a and t < b end
local function fijo(p, look) look = look * V(1, 0, 1) if look.Magnitude < 0.01 then look = V(0, 0, 1) end return CFrame.lookAt(p, p + look.Unit) end
local function mira(p, q) return fijo(p, q - p) end
local function arcoAt(p0, p1, h, t0, dur, look, t)
	local k = cl((t - t0) / dur)
	local p = p0:Lerp(p1, k) + V(0, 4 * h * k * (1 - k), 0)
	return fijo(p, look or (p1 - p0))
end
local function rebAt(p, h, per, fase, look, t) local k = ((t + fase) % per) / per return fijo(p + V(0, 4 * h * k * (1 - k), 0), look) end
local rpT = RaycastParams.new() rpT.FilterType = Enum.RaycastFilterType.Include rpT.FilterDescendantsInstances = {workspace.Terrain} rpT.IgnoreWater = true
local gyC = {}
local function gy(x, z)
	local k = math.floor(x * 2 + 0.5) .. "," .. math.floor(z * 2 + 0.5)
	local v = gyC[k]
	if v == nil then local r = workspace:Raycast(V(x, 80, z), V(0, -120, 0), rpT) v = r and r.Position.Y or 0 gyC[k] = v end
	return v
end
local function G(x, z) return V(x, gy(x, z), z) end
local FAR = CF(0, -400, 0)
-- ===== lugares
local M0 = V(0, 0, 6)
local G2 = V(28, 0, 28)
local R3 = V(50.5, 0, 104.5)
local YD = 16.4
local porche = Pueblo.CasaAbuelaTuca:FindFirstChild("Porche")
local abuPos = porche and (porche.CFrame * CF(-3, 0.3, -0.5)).Position or V(-40, 0, -6)
local abuMira = porche and porche.CFrame.LookVector * V(1, 0, 1) or V(1, 0, 0)
local techo2 = Pueblo.Casa2.Cumbrera.Position + V(0, 0.3, 0)
local ALC = V(26, 2.4, -31.6)
local MAT = V(100, 2.7, 116.5)
-- ===== set
local P = SET.PuenteViejo
local MN, MS = P.MitadN, P.MitadS
local TR = SET.Trampolin
local CE = TR:FindFirstChild("Cerrado") if CE then CE.Parent = SET else CE = SET.Cerrado end
local TR0 = TR:GetPivot()
local CE0 = CE:GetPivot()
local sueltas = {}
for i = 1, 3 do local p = P:FindFirstChild("TablaSuelta" .. i) if p then sueltas[i] = {p = p, cf = p.CFrame} end end
local grieta = MN:FindFirstChild("Grieta")
local grietaS = grieta and grieta.Size
local luces = {}
for _, l in ipairs(P.Guirnaldas:GetChildren()) do if l.Name == "Luz" then local pl = Instance.new("PointLight") pl.Range = 9 pl.Brightness = 1.6 pl.Color = C3(255, 210, 140) pl.Enabled = false pl.Parent = l table.insert(luces, pl) end end
local farol = Instance.new("Part") farol.Name = "FarolNoche" farol.Size = V(0.5, 0.5, 0.5) farol.Transparency = 1 farol.Anchored = true farol.CanCollide = false farol.CFrame = CF(96, 9, 116) farol.Parent = SET
local farolL = Instance.new("PointLight") farolL.Range = 26 farolL.Brightness = 2.2 farolL.Color = C3(255, 205, 150) farolL.Shadows = false farolL.Enabled = false farolL.Parent = farol
table.insert(luces, farolL)
local anillo = Instance.new("Part") anillo.Name = "Anillo" anillo.Shape = Enum.PartType.Cylinder anillo.Material = Enum.Material.Neon anillo.Color = C3(120, 255, 160)
anillo.Anchored = true anillo.CanCollide = false anillo.CastShadow = false anillo.Size = V(0.3, 2, 2) anillo.Transparency = 1 anillo.Parent = SET
local ang = {N = 0, S = 0}
local function halfCF(h) if h == "N" then return CF(100, YD, 108) * CFrame.Angles(math.rad(ang.N), 0, 0) end return CF(100, YD, 128) * CFrame.Angles(-math.rad(ang.S), 0, 0) end
local function trPos(t)
	local k = sm((t - 42.15) / 2.0)
	return V(56 + 44 * k, 0, 118 - 1.5 * k)
end
-- ===== actores
local ANIM = {
	R15 = {idle = 507766388, walk = 507777826, run = 507767714, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, dance2 = 507776043, dance3 = 507777268, jump = 507765000, fall = 507767968},
	R6 = {idle = 180435571, walk = 180426354, run = 180426354, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, dance2 = 182435998, dance3 = 182435998, jump = 125750702, fall = 180436148},
}
local ACT = workspace:FindFirstChild("ActoresUSR") if ACT then ACT:Destroy() end
ACT = Instance.new("Folder") ACT.Name = "ActoresUSR" ACT.Parent = workspace
local act = {}
local function soldar(m, base, n, size, cf, color, mesh)
	local p = Instance.new("Part") p.Name = n p.Size = size p.CFrame = base.CFrame * cf p.Color = color p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Massless = true p.Anchored = false
	if mesh then local sm2 = Instance.new("SpecialMesh") sm2.MeshType = mesh sm2.Parent = p end
	p.Parent = m
	local w = Instance.new("WeldConstraint") w.Part0 = base w.Part1 = p w.Parent = p
	return p
end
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
	if n == "AbuelaTuca" then
		local cols = {C3(220, 50, 50), C3(60, 120, 220), C3(245, 245, 245)}
		for i = 1, 3 do soldar(m, m.Head, "CascoAbu" .. i, V(1.55 - i * 0.08, 0.85, 1.55 - i * 0.08), CF(0, 0.45 + i * 0.36, 0), cols[i], Enum.MeshType.Sphere) end
	elseif n == "Alcalde" then
		local mg = soldar(m, m.Head, "Megafono", V(1.5, 0.9, 0.9), CF(1.05, -0.35, -0.75) * CFrame.Angles(0, math.rad(55), 0), C3(240, 140, 40), Enum.MeshType.Cylinder)
		soldar(m, m.Head, "MegafonoBoca", V(0.25, 1.25, 1.25), CF(1.7, -0.35, -1.25) * CFrame.Angles(0, math.rad(55), 0), C3(250, 250, 250), Enum.MeshType.Cylinder)
	end
	m.Parent = ACT
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local tracks = {}
	for k, id in pairs(r6 and ANIM.R6 or ANIM.R15) do
		local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
		local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
		if ok and tr then tracks[k] = tr end
	end
	Caras.crear(m)
	local bb = Instance.new("BillboardGui") bb.Name = "Numero" bb.Size = UDim2.fromScale(1.7, 1.7)
	bb.StudsOffsetWorldSpace = V(0, n == "AbuelaTuca" and 3.4 or (r6 and 2.9 or 2.5), 0) bb.LightInfluence = 0 bb.MaxDistance = 140 bb.Adornee = m.Head bb.Parent = m.Head
	local tl = Instance.new("TextLabel") tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = 1 tl.Text = (n == "Max") and "∞" or "1"
	tl.TextScaled = true tl.Font = Enum.Font.GothamBlack tl.TextColor3 = C3(255, 255, 255) tl.TextStrokeTransparency = 0 tl.TextStrokeColor3 = C3(0, 0, 0) tl.Rotation = 90 tl.Parent = bb
	local o = {n = n, m = m, hrp = hrp, alt = alt, tracks = tracks, hum = hum, r6 = r6, num = tl, bb = bb}
	local function j(parte, nombre) local p = m:FindFirstChild(parte) return p and p:FindFirstChild(nombre) end
	if r6 then o.hom = {j("Torso", "Right Shoulder"), j("Torso", "Left Shoulder")}
	else o.hom = {j("RightUpperArm", "RightShoulder"), j("LeftUpperArm", "LeftShoulder")} o.cad = {j("RightUpperLeg", "RightHip"), j("LeftUpperLeg", "LeftHip")} end
	act[n] = o
	return o
end
local NOMBRES = {"Max", "AbuelaTuca", "Panadera", "Cartero", "Alcalde", "NinoTecho", "Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino6", "Vecino7", "Vecino8"}
for _, n in ipairs(NOMBRES) do preparar(n) end
-- ===== piezas de Max (desarme determinista)
local PZ = Instance.new("Folder") PZ.Name = "PiezasMax" PZ.Parent = workspace
local grupos = {}
do
	local mx = act.Max.m
	local hrp = act.Max.hrp
	local limbs = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
	local copia = {}
	for _, ln in ipairs(limbs) do grupos[ln] = {rel = hrp.CFrame:ToObjectSpace(mx[ln].CFrame), partes = {}} end
	for _, p in ipairs(mx:GetDescendants()) do
		if p:IsA("BasePart") and p ~= hrp then
			local g
			if grupos[p.Name] then g = p.Name
			elseif p.Name == "CaraPlano" then g = "Head"
			elseif p.Name:match("^Llave") or p.Name == "StudPecho" or p.Name == "Capucha" then g = "Torso"
			else
				local best, bd = "Torso", 1e9
				for _, ln in ipairs(limbs) do local d = (mx[ln].Position - p.Position).Magnitude if d < bd then bd = d best = ln end end
				g = best
			end
			local c = p:Clone()
			for _, d in ipairs(c:GetChildren()) do if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end end
			c.Anchored = true c.CanCollide = false c.CFrame = FAR c.Parent = PZ
			table.insert(grupos[g].partes, {p = c, rel = mx[g].CFrame:ToObjectSpace(p.CFrame)})
		end
	end
end
local DESARMES = {
	{t = 1.0, fin = 3.1, cf = fijo(M0, V(0, 0, 1)), seed = 1},
	{t = 18.75, fin = 19.5, cf = mira(G2, V(20, 0, 20)), seed = 2},
	{t = 39.75, fin = 40.7, cf = fijo(V(54.2, 0, 110.2), V(0.3, 0, 0.95)), seed = 3},
}
for _, d in ipairs(DESARMES) do
	local r = Random.new(d.seed * 17)
	d.v = {} d.w = {}
	for ln in pairs(grupos) do
		d.v[ln] = V(r:NextNumber(-13, 13), ln == "Head" and r:NextNumber(20, 26) or r:NextNumber(9, 18), r:NextNumber(-13, 13))
		d.w[ln] = V(r:NextNumber(-9, 9), r:NextNumber(-9, 9), r:NextNumber(-9, 9))
	end
end
local GRAV = 75
local function piezas(t)
	local d
	for _, x in ipairs(DESARMES) do if t >= x.t and t < x.fin then d = x end end
	for ln, g in pairs(grupos) do
		local cfL
		if d then
			local base = d.cf * CF(0, act.Max.alt, 0) * g.rel
			local p0, v = base.Position, d.v[ln]
			local yg = d.cf.Position.Y + 0.55
			local dt = t - d.t
			local a, b, c = -0.5 * GRAV, v.Y, p0.Y - yg
			local tl = (-b - math.sqrt(math.max(b * b - 4 * a * c, 0))) / (2 * a)
			local te = math.min(dt, tl)
			local pos = p0 + V(v.X, 0, v.Z) * te + V(0, v.Y * te - 0.5 * GRAV * te * te, 0)
			if dt > tl then pos = pos + V(v.X, 0, v.Z) * 0.12 * math.min(dt - tl, 0.4) pos = V(pos.X, yg, pos.Z) end
			local w = d.w[ln] * te
			cfL = CF(pos) * (base - base.Position) * CFrame.Angles(w.X, w.Y, w.Z)
		end
		for _, pp in ipairs(g.partes) do pp.p.CFrame = cfL and (cfL * pp.rel) or FAR end
	end
end
-- ===== horario de cada actor: devuelve cf (pies), anim, cara, extra
local F = {}
local function sMax(t)
	if t < 1.0 then
		local k = cl(t / 1.0)
		return CF(M0 + V(0, 60 * (1 - k * k), 0)) * CFrame.Angles(0, k * 4 * math.pi, 0), "fall", "sorpresa"
	elseif t < 3.1 then return nil
	elseif t < 8.4 then
		local a = inR(t, 3.8, 4.75) and "point" or "idle"
		return fijo(M0, V(0, 0, 1)), a, "feliz"
	elseif t < 17.6 then return fijo(M0, V(0, 0, 1)), "idle", "feliz"
	elseif t < 17.9 then return mira(techo2, G2), "idle", "normal"
	elseif t < 18.75 then return arcoAt(techo2, G2, 3, 17.9, 0.85, G2 - techo2, t), "fall", "sorpresa"
	elseif t < 19.5 then return nil
	elseif t < 25.2 then
		local look = V(20, 0, 20) - G2
		local cf = fijo(G2, look)
		if inR(t, 19.6, 20.4) then cf = cf * CFrame.Angles(0, math.sin((t - 19.6) * 28) * 0.25, 0) end
		if inR(t, 22.3, 24.3) then return cf, "point", "feliz" end
		return cf, "idle", t >= 24.3 and "preocupado" or "normal"
	elseif t < 37.9 then
		local face = t < 31.0 and "feliz" or (t < 32.9 and "preocupado" or "miedo")
		return fijo(V(100, YD, 104.5), V(0, 0, 1)), "idle", face
	elseif t < 39.3 then
		local a, b = V(49.5, 0, 96), V(53.2, 0, 107.6)
		local k = (t - 37.9) / 1.4
		return fijo(a:Lerp(b, k), b - a), "run", "decidido"
	elseif t < 39.75 then
		local dir = V(0.3, 0, 0.95).Unit
		local k = cl((t - 39.3) / 0.45)
		return fijo(V(53.2, 0, 107.6) + dir * 1.6 * k, dir) * CFrame.Angles(-math.rad(80) * k * k, 0, 0), "fall", "sorpresa"
	elseif t < 40.7 then return nil
	elseif t < 42.0 then
		return fijo(R3, V(-5, 0, 6)), "idle", t >= 41.3 and "decidido" or "feliz"
	elseif t < 44.4 then
		local tp = trPos(t)
		local moving = t > 42.1 and t < 44.15
		return fijo(tp - V(7.4, 0, 0), V(1, 0, 0)), moving and "run" or "idle", "decidido"
	elseif t < 45.7 then
		local tp = trPos(t)
		return fijo(tp - V(7.6, 0, 1.5), V(1, 0, 0.15)), t >= 44.9 and "cheer" or "idle", t >= 44.6 and "feliz" or "decidido"
	elseif t < 49.8 then
		return fijo(V(86, 0, 113), V(1, 0, 0.25)), "idle", "feliz"
	else
		local base = fijo(M0, V(0, 0, 1))
		local k = sm((t - 50.15) / 0.6)
		local cf = base * CF(0, 1.0 * (1 - k), 0) * CFrame.Angles(math.rad(90) * (1 - k), 0, 0)
		local face = t < 50.3 and "normal" or (t < 51.95 and "feliz" or (t < 54.9 and "sorpresa" or "feliz"))
		local a = inR(t, 54.9, 56.2) and "point" or "idle"
		return cf, a, face
	end
end
F.Max = sMax
-- posiciones de las escenas
local RING = {Vecino1 = V(-9, 0, -1), Panadera = V(9, 0, -1), Cartero = V(-4.5, 0, -5), Vecino3 = V(4.5, 0, -5), Vecino4 = V(-12.5, 0, 7), Vecino5 = V(12.5, 0, 7),
	Vecino6 = V(0, 0, -8), Vecino2 = V(-14, 0, -3), Vecino7 = V(14, 0, -3), Vecino8 = V(-7.5, 0, -9.5), NinoTecho = V(7.5, 0, -9.5)}
local GRUPO = {Vecino1 = V(19, 0, 17), Vecino3 = V(23.5, 0, 15.5), Vecino4 = V(16, 0, 22.5), Panadera = V(28.5, 0, 15), Vecino5 = V(14.5, 0, 27.5), Vecino6 = V(20.5, 0, 12)}
local PUENTE = { -- mitad, x local, distancia a la bisagra, orden de caída
	AbuelaTuca = {"N", -2, 6.5, 44.0}, Vecino1 = {"N", -3, 3.5, 44.75}, Vecino3 = {"N", 2.5, 4.5, 44.95}, Cartero = {"N", 3, 8, 45.15}, Vecino4 = {"N", -3.2, 8.6, 44.6},
	Panadera = {"S", -2.5, 5, 44.85}, Vecino5 = {"S", -3, 8.4, 45.05}, Vecino6 = {"S", 3, 3, 45.3}, Alcalde = {"S", 2.5, 6.8, 45.45}, Vecino2 = {"S", -3, 2, 45.55}}
local SOBRE = {}
do local i = 0 for n, b in pairs(PUENTE) do i = i + 1 end end
local ORDEN = {"AbuelaTuca", "Vecino4", "Vecino1", "Panadera", "Vecino3", "Vecino5", "Cartero", "Vecino6", "Alcalde", "Vecino2"}
for i, n in ipairs(ORDEN) do
	local a = (i - 2) / 9 * math.pi * 2
	SOBRE[n] = (i == 1) and MAT or (MAT + V(math.cos(a) * 3.4, 0, math.sin(a) * 3.4))
end
local CAMINO = {Vecino1 = V(97, 0, 88), Vecino3 = V(100.5, 0, 87), Vecino4 = V(103.5, 0, 88.5), Panadera = V(98.5, 0, 84.5), Cartero = V(102, 0, 84), AbuelaTuca = V(100, 0, 80.5),
	Vecino5 = V(96.5, 0, 81), Vecino6 = V(104, 0, 81.5), Alcalde = V(99, 0, 77.5), Vecino2 = V(102.5, 0, 77)}
local MIRON = {NinoTecho = V(92, 0, 100.5), Vecino7 = V(95, 0, 99.5), Vecino8 = V(106, 0, 100)}
local MIRON2 = {NinoTecho = V(90, 0, 110.5), Vecino7 = V(110, 0, 111), Vecino8 = V(109, 0, 121.5)}
local function hang(n, t)
	local b = PUENTE[n]
	local hc = halfCF(b[1])
	local sg = b[1] == "N" and 1 or -1
	local side = b[2] < 0 and -1 or 1
	local H = (hc * CF(side * 5.0, -0.2, sg * b[3])).Position
	local sw = math.sin(t * 2.3 + b[3]) * 0.12
	local p = H + V(side * 0.6, -3.9, 0)
	return CFrame.lookAt(p, p + V(side, 0, 0)) * CFrame.Angles(0, 0, sw)
end
local function vecino(n)
	return function(t)
		local b = PUENTE[n]
		-- escena 1: plaza
		if t < 8.4 then
			local p = RING[n] or V(0, 0, -30)
			local face = t < 1.0 and "normal" or (t < 4.75 and "sorpresa" or (n == "Cartero" and "sospecha" or "normal"))
			return mira(p, M0), "idle", face
		end
		if n == "Vecino2" and t < 13.6 then return fijo(V(-3, 0, 30 + (t - 8.4) * 0.35), V(0, 0, 1)), "walk@0.3", "normal" end
		if n == "NinoTecho" and t < 13.6 then return mira(V(44, 0, 101), V(46, 0, 104)), "idle", "preocupado" end
		if n == "Vecino8" and t < 13.6 then return mira(V(48.5, 0, 101.5), V(46, 0, 104)), "idle", "preocupado" end
		if n == "Cartero" and t >= 13.6 and t < 17.6 then return fijo(V(5, 0, 27 + (t - 13.6) * 0.4), V(0, 0, 1)), "walk@0.25", "normal" end
		if n == "AbuelaTuca" and t < 28.3 then
			return fijo(abuPos, abuMira) * CFrame.Angles(math.rad(4) * math.sin(t * 2.4), 0, 0), "idle", t >= 14.6 and t < 15.5 and "feliz" or "normal"
		end
		if n == "Alcalde" and t < 28.3 then
			return mira(ALC, V(0, 0, 0)), inR(t, 25.2, 26.4) and "wave" or "idle", "feliz"
		end
		if GRUPO[n] and t >= 17.6 and t < 25.2 then
			local face = t < 19.5 and "sorpresa" or (t < 20.3 and "normal" or "sospecha")
			return mira(GRUPO[n], G2), "idle", face
		end
		if t < 28.3 then return mira(RING[n] or V(0, 0, -30), M0), "idle", "normal" end
		-- puente
		if b then
			if t < 29.7 then
				local c = CAMINO[n] local p = c + V(0, 0, (t - 28.3) * 2.0)
				return fijo(G(p.X, p.Z), V(0, 0, 1)), "walk@0.6", "feliz"
			elseif t < 33.0 then
				local hc = halfCF(b[1]) local sg = b[1] == "N" and 1 or -1
				local cfp = hc * CF(b[2], 0, sg * b[3])
				local look = (V(100, YD, 118) - cfp.Position) * V(1, 0, 1)
				local dances = {"dance", "dance2", "dance3", "cheer"}
				local an = t < 30.0 and "cheer" or dances[(#n + b[3] * 2) % 4 + 1]
				if t >= 31.8 then an = "idle" end
				return CFrame.lookAt(cfp.Position, cfp.Position + look), an, t >= 32.9 and "sorpresa" or "feliz"
			elseif t < 33.5 then
				local hc = halfCF(b[1]) local sg = b[1] == "N" and 1 or -1
				return hc * CF(b[2], 0, sg * b[3]), "fall", "miedo"
			elseif t < b[4] then
				return nil, nil, (n == "AbuelaTuca" and "miedo" or (t > 43.0 and "sorpresa" or "miedo")), {hang = hang(n, t)}
			else
				local hp = hang(n, b[4])
				local f0 = hp.Position - V(0, act[n].alt, 0)
				local tl = b[4] + 0.45
				local dest = SOBRE[n]
				local look = (V(80, 0, 118) - dest) * V(1, 0, 1)
				if t < tl then return arcoAt(f0, dest, 0.6, b[4], 0.45, look, t), "fall", "sorpresa" end
				local h = 4 + (#n % 3)
				local an = (t >= 45.7) and (((#n % 2) == 0) and "cheer" or "jump") or "jump"
				return rebAt(dest, h, 1.05 + (#n % 3) * 0.08, -tl, look, t), an, "feliz"
			end
		else
			local p = MIRON[n]
			if t >= 45.7 then
				local q = MIRON2[n]
				return mira(q, MAT), (#n % 2 == 0) and "cheer" or "dance", "feliz"
			end
			local pp = G(p.X, p.Z)
			local face = t < 32.9 and "feliz" or (t < 44.6 and "miedo" or "feliz")
			return mira(pp, V(100, YD, 118)), t < 32.9 and "cheer" or "idle", face
		end
	end
end
for _, n in ipairs(NOMBRES) do if n ~= "Max" then F[n] = vecino(n) end end
-- ===== animación, caras, poses
local function setAnim(o, spec)
	if spec == o.spec then return end
	o.spec = spec
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	if not spec then return end
	local nombre, vel = spec:match("^(%w+)@?([%d%.]*)$")
	local tr = o.tracks[nombre]
	if tr then tr.Looped = true tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) if vel ~= "" then tr:AdjustSpeed(tonumber(vel)) end o.actual = tr end
end
local function brazosArriba(o, on, t)
	for i, j in ipairs(o.hom or {}) do if j then j.Transform = on and (CFrame.Angles(math.pi, 0, 0) * CFrame.Angles(0, 0, (i == 1 and -0.18 or 0.18))) or CFrame.new() end end
	for i, j in ipairs(o.cad or {}) do if j then j.Transform = on and CFrame.Angles(math.sin(t * 3 + i * 2) * 0.25, 0, 0) or CFrame.new() end end
end
-- ===== luz
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local DIA = {clock = Lighting.ClockTime, bright = Lighting.Brightness, exp = Lighting.ExposureCompensation, amb = Lighting.Ambient, oamb = Lighting.OutdoorAmbient, tint = cc.TintColor, sat = cc.Saturation, con = cc.Contrast,
	acol = atm and atm.Color, adec = atm and atm.Decay, haze = atm and atm.Haze, dens = atm and atm.Density}
local NOCHE = {clock = 19.35, bright = 1.4, exp = 0.45, amb = C3(55, 55, 90), oamb = C3(80, 85, 135), tint = C3(215, 215, 255), sat = 0.2, con = 0.22, acol = C3(90, 80, 130), adec = C3(60, 40, 90), haze = 1.2, dens = 0.3}
local MANANA = {clock = 7.4, bright = 2.6, exp = 0.25, amb = C3(95, 85, 95), oamb = C3(140, 130, 135), tint = C3(255, 236, 214), sat = 0.22, con = 0.16, acol = C3(255, 215, 180), adec = C3(255, 170, 130), haze = 1.4, dens = 0.28}
local luzAct
local function luz(t)
	local L = (t >= 45.7 and t < 49.8) and NOCHE or (t >= 49.8 and MANANA or DIA)
	if L == luzAct then return end
	luzAct = L
	Lighting.ClockTime = L.clock Lighting.Brightness = L.bright Lighting.ExposureCompensation = L.exp Lighting.Ambient = L.amb Lighting.OutdoorAmbient = L.oamb
	cc.TintColor = L.tint cc.Saturation = L.sat cc.Contrast = L.con
	if atm and L.acol then atm.Color = L.acol atm.Decay = L.adec atm.Haze = L.haze atm.Density = L.dens end
	for _, pl in ipairs(luces) do pl.Enabled = (L == NOCHE) end
end
-- ===== props por tiempo
local function props(t)
	-- puente
	local a = 0
	if t >= 33.0 then
		local k = cl((t - 33.0) / 0.45)
		local back = 1 + 2.2 * (k - 1) ^ 3 + 1.2 * (k - 1) ^ 2
		a = 34 * back
		if t > 33.45 then a = 34 + 2.2 * math.sin((t - 33.45) * 6) * math.exp(-(t - 33.45) * 1.2) end
	end
	ang.N = a ang.S = a * 0.96
	MN:PivotTo(halfCF("N")) MS:PivotTo(halfCF("S"))
	for i, s in ipairs(sueltas) do
		local k = cl((t - 33.0 - i * 0.06) / 0.75)
		if k <= 0 then s.p.CFrame = s.cf
		else
			local p0 = s.cf.Position
			local p1 = V(p0.X + (i - 2) * 2.5, 0.9, p0.Z + (i - 2) * 2 + 3)
			local p = p0:Lerp(p1, k) + V(0, 2 * k * (1 - k), 0)
			s.p.CFrame = CF(p) * CFrame.Angles(k * (1.2 + i * 0.4), k * (i - 2) * 0.8, k * 0.3 * i)
		end
	end
	if grieta then local k = sm((t - 30.6) / 0.9) grieta.Size = V(grietaS.X * (0.35 + 0.65 * k), grietaS.Y, grietaS.Z) end
	-- trampolín y cinta
	TR:PivotTo(CF(trPos(t)) * (TR0 - TR0.Position))
	CE:PivotTo(t < 42.0 and CE0 or FAR)
	-- anillo de reaparición
	local ra
	for _, d in ipairs(DESARMES) do if t >= d.fin and t < d.fin + 0.7 then ra = d end end
	if ra then
		local k = (t - ra.fin) / 0.7
		local pos = (ra == DESARMES[3]) and R3 or ra.cf.Position
		anillo.Transparency = 0.15 + 0.85 * k local s = 2 + k * 9 anillo.Size = V(0.3, s, s)
		anillo.CFrame = CF(pos + V(0, 0.3 + k * 2.5, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	else anillo.Transparency = 1 anillo.CFrame = FAR end
	piezas(t)
end
-- ===== números sobre la cabeza
local function numeros(t)
	for n, o in pairs(act) do
		local txt = "1"
		local col = C3(255, 255, 255)
		if n == "Max" then
			txt = t < 51.95 and "∞" or "1"
			if t >= 51.95 then col = C3(255, 70, 70) end
		elseif t >= 35.4 and t < 37.9 then
			col = (math.floor((t - 35.4) * 6) % 2 == 0) and C3(255, 50, 50) or C3(255, 255, 255)
		end
		o.num.Text = txt o.num.TextColor3 = col
		local pop = 1
		if n == "Max" and t >= 51.95 and t < 52.25 then pop = 1 + 0.6 * (1 - (t - 51.95) / 0.3) end
		o.bb.Size = UDim2.fromScale(1.7 * pop, 1.7 * pop)
	end
end
-- ===== planos de cámara
local function A(s, d, dist, ly, fov, mov, extra) local x = {s = s, d = d, dist = dist, ly = ly, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local function Pp(p, c, fov, mov, extra) local x = {p = p, cam = c, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local SH = {
	{0.0, 0.9, A("Max", V(0.2, 1, 0.35), 14, 0, 60, "in", {w = true})},
	{0.9, 1.8, Pp(M0 + V(0, 1.5, 0), M0 + V(4, 2.5, 13), 50, "snap", {shake = true})},
	{1.8, 3.0, Pp(V(0, 3, -2), V(3, 7, 24), 50, "out")},
	{3.0, 3.8, Pp(M0 + V(0, 2.5, 0), M0 + V(3, 3.2, 9), 45, "in")},
	{3.8, 4.75, A("Max", V(0.25, 0.1, 1), 5.2, 0.8, 38, "still")},
	{4.75, 5.6, A("Vecino1", V(0.3, 0.1, 1), 4.4, 0.9, 38, "in")},
	{5.6, 6.4, A("Panadera", V(-0.3, 0.1, 1), 4.4, 0.9, 38, "in")},
	{6.4, 7.3, A("Cartero", V(0.2, 0.15, 1), 4.4, 0.9, 38, "in", {dutch = 6})},
	{7.3, 8.4, Pp(V(0, 3, -4), V(2.5, 5, 15), 50, "out")},
	{8.4, 9.3, A("Vecino2", V(0.4, 0.15, 1), 7.5, -0.8, 45, "in")},
	{9.3, 10.2, Pp(V(46, 1.6, 102.5), V(49, 4, 111), 45, "still")},
	{10.2, 11.0, Pp(V(56, 2.5, 118), V(45, 9, 128), 45, "in")},
	{11.0, 11.9, Pp(V(48.6, 3.6, 116), V(42.5, 4.2, 112.5), 40, "snap")},
	{11.9, 13.6, Pp(V(56, 2, 118), V(72, 7, 126), 50, "out")},
	{13.6, 14.6, A("AbuelaTuca", V(0.3, 0.2, 1), 7, -0.5, 45, "in")},
	{14.6, 15.5, A("AbuelaTuca", V(0.15, 0.05, 1), 4.6, 1.0, 38, "still")},
	{15.5, 16.6, A("Cartero", V(-0.5, 0.1, 1), 8, -0.8, 45, "in")},
	{16.6, 17.6, A("Cartero", V(0.3, 0.1, 1), 4.5, -3.6, 40, "whip")},
	{17.6, 18.6, Pp(V(36, 9, 36), V(15, 5, 15), 55, "in")},
	{18.6, 19.4, Pp(G2 + V(0, 1, 0), G2 + V(10, 5, -6), 50, "snap", {shake = true})},
	{19.4, 20.3, A("Max", V(0.2, 0.1, 1), 6, -0.5, 42, "in")},
	{20.3, 21.2, Pp(V(20.5, 3.2, 18), G2 + V(5, 7.5, 1), 45, "in", {dutch = 6})},
	{21.2, 22.2, A("Panadera", V(0, 0.05, 1), 4.2, 0.9, 38, "still")},
	{22.2, 23.2, A("Max", V(0.1, 0.05, 1), 4.6, 0.6, 38, "in")},
	{23.2, 24.2, Pp(V(22, 2.5, 22), V(2, 9, 38), 50, "out")},
	{24.2, 25.2, A("Max", V(-0.5, 0.1, 1), 6.5, -0.3, 42, "still")},
	{25.2, 26.2, A("Alcalde", V(-0.55, -0.05, 1), 6.5, -0.3, 45, "in")},
	{26.2, 27.2, A("Pancarta", V(0, -0.1, 1), 19, -1, 45, "snap")},
	{27.2, 28.3, Pp(V(100, 17, 118), V(72, 24, 140), 45, "in")},
	{28.3, 29.7, Pp(V(100, 13, 88.5), V(112, 21, 96), 50, "out")},
	{29.7, 30.6, Pp(V(100, 18.5, 118), V(84, 21, 112), 45, "in")},
	{30.6, 31.5, Pp(V(100.4, 16.6, 115.4), V(99.6, 23.5, 116.6), 45, "in")},
	{31.5, 32.8, A("Max", V(0.2, 0.05, 1), 4.4, 0.6, 38, "still")},
	{32.8, 33.4, Pp(V(100, 15, 118), V(80, 15, 123), 55, "whip", {shake = true})},
	{33.4, 34.4, Pp(V(100, 2, 120), V(100.5, 32, 123), 55, "out")},
	{34.4, 35.4, Pp(V(97, 10.5, 117), V(84, 9, 119), 50, "in", {dutch = 7})},
	{35.4, 36.4, A("Vecino1", V(-1, 0.1, 0.25), 6, 1, 42, "snap", {w = true})},
	{36.4, 37.9, A("AbuelaTuca", V(-1, 0, 0.3), 4.6, 0.5, 38, "in", {w = true})},
	{37.9, 38.8, A("Max", V(0.3, 0.1, 1), 8, -0.8, 45, "in")},
	{38.8, 39.7, A("Max", V(1, 0.1, 0.35), 7, -1.2, 45, "snap")},
	{39.7, 40.6, Pp(V(54.5, 1, 110), V(46, 3.5, 104), 50, "out")},
	{40.6, 41.3, Pp(R3 + V(0, 2.5, 0), R3 + V(-5, 3.2, 6), 45, "in")},
	{41.3, 42.0, A("Max", V(0.1, 0.05, 1), 4.4, 0.6, 38, "still")},
	{42.0, 42.9, A("Max", V(1, 0.3, 0.3), 9, -1, 45, "in")},
	{42.9, 43.8, Pp(V(94, 4, 116.5), V(76, 6.5, 121), 50, "out")},
	{43.8, 44.6, Pp(V(98, 10, 113), V(106, 1.8, 109.5), 50, "in")},
	{44.6, 45.7, A("AbuelaTuca", V(-1, 0.15, 0.4), 6.5, 0, 42, "snap", {w = true})},
	{45.7, 46.8, Pp(V(100, 6, 116.5), V(83, 8, 121), 50, "in")},
	{46.8, 47.8, Pp(V(100, 7, 116.5), V(78, 15, 126), 55, "out")},
	{47.8, 48.8, Pp(V(100, 6, 116.5), V(91, 2.5, 124), 45, "in")},
	{48.8, 49.8, A("Max", V(0.3, 0.05, 1), 4.4, 0.6, 38, "still")},
	{49.8, 50.8, A("Max", V(0.4, 0.6, 1), 7, -1.5, 45, "in", {w = true})},
	{50.8, 51.6, A("Max", V(0.1, 0.05, 1), 5.2, 1.8, 38, "in", {w = true})},
	{51.6, 52.6, A("Max", V(0.1, 0.05, 1), 4.4, 1.9, 38, "snap", {w = true})},
	{52.6, 54.9, A("Max", V(0.15, 0.05, 1), 4.2, 0.5, 38, "out")},
	{54.9, 56.2, A("Max", V(0.1, 0.05, 1), 5.2, 0, 40, "in")},
	{56.2, 57.5, A("Max", V(0.2, 0.3, 1), 8, -1, 50, "out", {sky = true})},
}
local DUR = 57.5
local ultimo = {}
local function objetivo(sp)
	if sp.s then
		local o = act[sp.s]
		if o then
			local h = o.m:FindFirstChild("Head")
			local hp = h and h.Position or o.hrp.Position
			if hp.Y < -100 then hp = ultimo[sp.s] or hp end
			ultimo[sp.s] = hp
			local lk = o.hrp.CFrame.LookVector * V(1, 0, 1)
			if lk.Magnitude < 0.01 then lk = V(0, 0, 1) end
			return hp, lk.Unit
		end
		local pr = SET:FindFirstChild(sp.s, true)
		if pr then local cf = pr:IsA("Model") and pr:GetPivot() or pr.CFrame return cf.Position, (cf.LookVector * V(1, 0, 1)).Unit end
	end
	return sp.p, V(0, 0, 1)
end
local function camara(t)
	local tt = math.clamp(t, 0, DUR - 0.001)
	local idx = 1
	for i, s in ipairs(SH) do if tt >= s[1] then idx = i end end
	local s = SH[idx]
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
	if sp.mov == "whip" then roll = roll + 180 * (1 - (1 - u) ^ 3) end
	local cf = CFrame.lookAt(pos, look)
	if sp.shake and lt > 0.12 then local a = math.max(0, 0.55 - lt) cf = cf * CF(math.sin(t * 70) * a * 0.5, math.sin(t * 53) * a * 0.5, 0) end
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
	props(t)
	for n, o in pairs(act) do
		local cf, an, face, extra = F[n](t)
		if extra and extra.hang then
			o.hrp.CFrame = extra.hang setAnim(o, nil) brazosArriba(o, true, t) o.colg = true
		elseif cf then
			if o.colg then brazosArriba(o, false, t) o.colg = false end
			o.hrp.CFrame = cf * CF(0, o.alt, 0) setAnim(o, an)
		else o.hrp.CFrame = FAR end
		if face and face ~= o.face then o.face = face Caras.poner(o.m, face) end
	end
	numeros(t)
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
		frame(tt)
		return
	end
	local tt = math.min(t, DUR)
	local idx = frame(tt)
	if idx ~= lastShot then lastShot = idx print(string.format("SHOT %d %.2f %.2f", idx, SH[idx][1], SH[idx][2])) end
	negro.BackgroundTransparency = t >= DUR and 0 or 1
	if t >= DUR and not done then done = true print("DONE") end
end)
