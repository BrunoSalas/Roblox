-- Rodaje_FH (LocalScript en StarterPlayerScripts): "En este pueblo, todos salen de fiesta... menos yo"
-- Todo en el cliente y determinista por tiempo t (PREVIEW con atributos PREVIEW / PREVLIST / PREVSHOT / PREVT).
-- Necesita: ReplicatedStorage.RepartoFH (copia de ServerStorage.Reparto), ReplicatedStorage.Ep01.Caras, workspace.SetFH.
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
local REP = RS:WaitForChild("RepartoFH")
local SET = workspace:WaitForChild("SetFH")
-- ===== helpers
local function cl(x) return math.clamp(x, 0, 1) end
local function sm(x) x = cl(x) return x * x * (3 - 2 * x) end
local function inR(t, a, b) return t >= a and t < b end
local function fijo(p, look) look = look * V(1, 0, 1) if look.Magnitude < 0.01 then look = V(0, 0, 1) end return CFrame.lookAt(p, p + look.Unit) end
local FAR = CF(0, -400, 0)
local FC = V(0, 0, 132)
local GOL_E, GOL_O = 26, -26
-- ===== actores
local ANIM = {
	R15 = {idle = 507766388, walk = 507777826, run = 507767714, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, dance2 = 507776043, dance3 = 507777268, jump = 507765000, fall = 507767968},
	R6 = {idle = 180435571, walk = 180426354, run = 180426354, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, dance2 = 182435998, dance3 = 182435998, jump = 125750702, fall = 180436148},
}
local ACT = workspace:FindFirstChild("ActoresFH") if ACT then ACT:Destroy() end
ACT = Instance.new("Folder") ACT.Name = "ActoresFH" ACT.Parent = workspace
local act = {}
local function soldar(m, base, n, size, cf, color, mesh, mat)
	local p = Instance.new("Part") p.Name = n p.Size = size p.CFrame = base.CFrame * cf p.Color = color p.Material = mat or Enum.Material.SmoothPlastic
	p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Massless = true p.Anchored = false p.CastShadow = false
	if mesh then local sm2 = Instance.new("SpecialMesh") sm2.MeshType = mesh sm2.Parent = p end
	p.Parent = m
	local w = Instance.new("WeldConstraint") w.Part0 = base w.Part1 = p w.Parent = p
	return p
end
local GLOBO = {Vecino1 = C3(255, 70, 120), Panadera = C3(255, 215, 50), Vecino6 = C3(150, 90, 255), Vecino7 = C3(255, 140, 40)}
local CAMISETA = {Vecino1 = "azul", Vecino2 = "azul", Vecino3 = "azul", Vecino4 = "azul", R1 = "roja", R2 = "roja", R3 = "roja", R4 = "roja", R5 = "roja"}
local function preparar(n, desde)
	local m = REP[desde or n]:Clone()
	m.Name = n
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
	local o = {n = n, m = m, hrp = hrp, alt = alt, hum = hum, r6 = r6, extras = {}}
	-- camiseta del partido
	local torso = m:FindFirstChild("Torso") or m:FindFirstChild("UpperTorso")
	if CAMISETA[n] and torso then
		local col = CAMISETA[n] == "azul" and C3(40, 110, 230) or C3(220, 40, 40)
		local c = soldar(m, torso, "Camiseta", torso.Size + V(0.12, 0.05, 0.12), CF(), col, nil, Enum.Material.Fabric)
		local num = soldar(m, torso, "Numero", V(0.8, 0.8, 0.05), CF(0, 0.1, torso.Size.Z / 2 + 0.07), C3(255, 255, 255))
		num.Transparency = 1
		local sg2 = Instance.new("SurfaceGui") sg2.Face = Enum.NormalId.Front sg2.LightInfluence = 0.5 sg2.Parent = c
		local tl = Instance.new("TextLabel") tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = 1 tl.Text = tostring(#n % 9 + 1) tl.TextScaled = true tl.Font = Enum.Font.GothamBlack tl.TextColor3 = C3(255, 255, 255) tl.Parent = sg2
		o.camiseta = {c, sg2}
		if m:FindFirstChild("LowerTorso") then table.insert(o.camiseta, soldar(m, m.LowerTorso, "Camiseta2", m.LowerTorso.Size + V(0.12, 0.05, 0.12), CF(), col, nil, Enum.Material.Fabric)) end
	end
	-- globo de la fiesta en la mano derecha
	if GLOBO[n] then
		local mano = m:FindFirstChild("Right Arm") or m:FindFirstChild("RightHand")
		if mano then
			local hilo = soldar(m, mano, "Hilo", V(0.06, 4.2, 0.06), CF(0, -mano.Size.Y / 2 + 2.3, -0.3) * CFrame.Angles(0.15, 0, 0), C3(240, 240, 240))
			local g = soldar(m, mano, "Globo", V(2.0, 2.4, 2.0), CF(0, -mano.Size.Y / 2 + 4.9, -0.65), GLOBO[n], Enum.MeshType.Sphere, Enum.Material.SmoothPlastic)
			g.Reflectance = 0.15
			o.globo = {hilo, g}
		end
	end
	m.Parent = ACT
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	o.tracks = {}
	for k, id in pairs(r6 and ANIM.R6 or ANIM.R15) do
		local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
		local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
		if ok and tr then o.tracks[k] = tr end
	end
	Caras.crear(m)
	local function j(parte, nombre) local p = m:FindFirstChild(parte) return p and p:FindFirstChild(nombre) end
	if r6 then o.hom = {j("Torso", "Right Shoulder"), j("Torso", "Left Shoulder")} o.cad = {j("Torso", "Right Hip"), j("Torso", "Left Hip")}
	else o.hom = {j("RightUpperArm", "RightShoulder"), j("LeftUpperArm", "LeftShoulder")} o.cad = {j("RightUpperLeg", "RightHip"), j("LeftUpperLeg", "LeftHip")} end
	act[n] = o
	return o
end
local NOMBRES = {"Max", "AbuelaTuca", "Panadera", "Cartero", "Alcalde", "NinoTecho", "Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino6", "Vecino7", "Vecino8"}
for _, n in ipairs(NOMBRES) do preparar(n) end
-- rivales de la Ciudad: clones con camiseta roja
local RIVALES = {R1 = "Vecino5", R2 = "Vecino6", R3 = "Vecino7", R4 = "Vecino8", R5 = "Cartero"}
for n, d in pairs(RIVALES) do preparar(n, d) end
-- ===== fotogramas clave: {t, x, z, anim, cara, mirar(Vector3 punto | nil), y}
-- Entre dos claves la posición se interpola; si la clave tiene oculto=true el actor no está.
local K = {}
local function key(n, t, x, z, a, f, look, y, extra)
	K[n] = K[n] or {}
	local k = {t = t, p = V(x, y or 0, z), a = a, f = f, look = look}
	if extra then for kk, vv in pairs(extra) do k[kk] = vv end end
	table.insert(K[n], k)
end
local function fuera(n, t) K[n] = K[n] or {} table.insert(K[n], {t = t, oculto = true}) end
local PL = V(0, 0, 0) -- plaza (pista de baile)
local DJ = V(26, 2.4, -30.5)
-- --- fiesta inicial (noche, 0 - 2.4) y fiesta en la reja (12.6 - 16.4)
local BAILE = {
	Vecino1 = {V(-3, 0, -2), "dance"}, Vecino2 = {V(2.5, 0, -3), "dance2"}, Vecino3 = {V(-1, 0, 2.5), "dance3"}, Vecino4 = {V(4, 0, 1.5), "dance"},
	Vecino5 = {V(-5, 0, 3), "dance2"}, Vecino6 = {V(0.5, 0, -6), "dance3"}, Vecino7 = {V(5.5, 0, -4.5), "cheer"}, Vecino8 = {V(-5.5, 0, -4), "dance3"},
	Panadera = {V(1, 0, 0), "dance"}, Cartero = {V(-2, 0, 5.5), "cheer"}, NinoTecho = {V(3, 0, 5), "dance2"}, AbuelaTuca = {V(6.5, 0, 2), "dance"},
}
local function bailar(n, t0, empuje)
	local b = BAILE[n] if not b then return end
	local p = b[1]
	if empuje then local u = p.Magnitude > 0.1 and p.Unit or V(1, 0, 0) p = p + u * empuje end
	key(n, t0, p.X, p.Z, b[2], "feliz", V(p.X * 0.3, 0, 12))
end
local REJA = {Vecino1 = V(-4.5, 0, 118.2), Panadera = V(-2, 0, 118.4), NinoTecho = V(0.8, 0, 118.0), Vecino6 = V(-7.2, 0, 118.3), Vecino7 = V(-9.8, 0, 118.5)}
local CARTEL = {Vecino1 = V(-4.5, 0, 105), Vecino2 = V(-1.5, 0, 104), Vecino3 = V(1.5, 0, 104.6), Vecino4 = V(4.2, 0, 105.4), Panadera = V(-3, 0, 101.5), NinoTecho = V(0.2, 0, 101), AbuelaTuca = V(3, 0, 101.6), Cartero = V(-6.5, 0, 102.3)}
local GRADA = {AbuelaTuca = V(-6, 0, 151.5), Panadera = V(-3, 0, 151.8), Cartero = V(3, 0, 151.6), NinoTecho = V(6, 0, 151.5), Alcalde = V(9.5, 0, 151.2), Vecino5 = V(-9, 0, 151.4), Vecino6 = V(12.5, 0, 151.7), Vecino7 = V(-12, 0, 151.6), Vecino8 = V(15.5, 0, 151.4)}
for _, n in ipairs(NOMBRES) do
	if n ~= "Max" and n ~= "Alcalde" then
		bailar(n, 0)
		local r = REJA[n]
		if r then key(n, 12.6, r.X, r.Z, "laugh", "feliz", V(r.X, 0, 130)) else fuera(n, 12.6) end
		local c = CARTEL[n]
		if c then key(n, 20.0, c.X, c.Z, "idle", "normal", V(c.X * 0.4, 0, 112)) key(n, 22.9, c.X, c.Z, "idle", "sorpresa", V(c.X * 0.4, 0, 112)) else fuera(n, 20.0) end
	end
end
-- Alcalde: DJ en el escenario, luego anuncia el partido con el megáfono
key("Alcalde", 0, DJ.X, DJ.Z, "dance", "feliz", V(26, 0, 0), DJ.Y)
fuera("Alcalde", 12.6)
key("Alcalde", 20.0, 6.5, 108.5, "point", "feliz", V(0, 0, 112))
key("Alcalde", 21.8, 6.5, 108.5, "idle", "decidido", V(0, 0, 103))
-- --- partido (24 - 41): pueblo en azul (con resaca), ciudad en rojo
local function partido()
	-- pueblo
	key("Vecino1", 24.0, -9, 129, "idle@0.4", "preocupado", V(10, 0, 129))
	key("Vecino2", 24.0, -13, 137, "idle@0.4", "preocupado", V(10, 0, 137))
	key("Vecino3", 24.0, -6, 135, "idle@0.4", "normal", V(10, 0, 135))
	key("Vecino4", 24.0, -24.6, 132, "idle@0.3", "preocupado", V(0, 0, 132))
	for _, n in ipairs({"Vecino1", "Vecino2", "Vecino3", "Vecino4"}) do
		local k = K[n][#K[n]]
		key(n, 31.8, k.p.X, k.p.Z, "idle", "sorpresa", V(20, 0, k.p.Z))
	end
	-- grada
	for n, g in pairs(GRADA) do
		if n ~= "Vecino5" and n ~= "Vecino6" and n ~= "Vecino7" and n ~= "Vecino8" then
			key(n, 24.0, g.X, g.Z, "idle", "preocupado", V(g.X * 0.5, 0, 132))
			key(n, 33.55, g.X, g.Z, "cheer", "feliz", V(g.X * 0.5, 0, 132))
		end
	end
	-- ciudad: tres goles al arco del pueblo (oeste) a los 25.4, 27.6 y 29.8
	local G = {{"R1", 25.4, 130}, {"R2", 27.6, 135}, {"R3", 29.8, 128.5}}
	key("R1", 24.0, -2, 130, "run", "decidido") key("R1", 25.15, -17, 130, "run", "decidido") key("R1", 25.4, -17.6, 130, "cheer", "feliz", V(0, 0, 130))
	key("R2", 24.0, 6, 136, "idle", "feliz", V(-10, 0, 136)) key("R2", 26.0, 3, 135, "run", "decidido") key("R2", 27.35, -17, 135, "run", "decidido") key("R2", 27.6, -17.6, 135, "cheer", "feliz", V(0, 0, 135))
	key("R3", 24.0, 9, 127, "idle", "feliz", V(-10, 0, 127)) key("R3", 28.2, 0, 128.5, "run", "decidido") key("R3", 29.55, -17, 128.5, "run", "decidido") key("R3", 29.8, -17.6, 128.5, "cheer", "feliz", V(0, 0, 128.5))
	key("R4", 24.0, 12, 132, "idle", "feliz", V(-10, 0, 132))
	key("R5", 24.0, 24.6, 132, "idle", "feliz", V(0, 0, 132))
	-- defensas de la ciudad en el camino de Max (antes de sus goles)
	key("R1", 31.8, 8, 131, "idle", "decidido", V(-10, 0, 131))
	key("R2", 31.8, 13, 134, "idle", "decidido", V(-10, 0, 134))
	key("R3", 31.8, 17, 129.5, "idle", "decidido", V(-10, 0, 129.5))
	key("R4", 31.8, 11, 128, "idle", "decidido", V(-10, 0, 128))
	for _, n in ipairs({"R1", "R2", "R3", "R4"}) do local k = K[n][#K[n]] key(n, 39.25, k.p.X, k.p.Z, "idle", "sorpresa", V(0, 0, 132)) end
	return G
end
local GOLES_CIUDAD = partido()
-- --- celebración y fiesta final
local HOMBROS = V(0, 0, 132)
key("Vecino1", 40.6, -1.0, 132, "cheer", "feliz", V(0, 0, 150))
key("Vecino2", 40.6, 1.0, 132, "cheer", "feliz", V(0, 0, 150))
key("Vecino3", 40.6, -3.2, 133, "cheer", "feliz", V(0, 0, 150))
key("Vecino4", 40.6, 3.2, 133, "cheer", "feliz", V(0, 0, 150))
for _, n in ipairs({"AbuelaTuca", "Panadera", "Cartero", "NinoTecho", "Alcalde"}) do local g = GRADA[n] key(n, 40.6, g.X * 0.7, 136.5, "cheer", "feliz", V(0, 0, 132)) end
for _, n in ipairs({"R1", "R2", "R3", "R4", "R5"}) do fuera(n, 41.0) end
for _, n in ipairs({"Vecino5", "Vecino6", "Vecino7", "Vecino8"}) do fuera(n, 24.0) end
for _, n in ipairs(NOMBRES) do
	if n ~= "Max" and n ~= "Alcalde" then bailar(n, 43.4, 4) end
end
key("Alcalde", 43.4, DJ.X, DJ.Z, "dance", "feliz", V(26, 0, 0), DJ.Y)
-- ===== Max (horario a mano: entrenamiento por ciclos, partido, hombros, fiesta)
local CICLO = 2.0
local ENTRENOS = {3.9, 5.9, 7.9, 9.9, 16.4, 18.4, 46.0} -- inicio de cada ciclo de entrenamiento
local GOLES_MAX = {31.8, 33.7, 35.6, 37.5} -- inicio de cada jugada de gol de Max (dura 1.9)
local function ciclo(t, lista, dur)
	for _, s in ipairs(lista) do if t >= s and t < s + dur then return s, t - s end end
end
local XA, XB = -4, 13 -- recorrido de Max en el entrenamiento (z = 132)
local function pasoMax(u)
	-- u en [0, 2): 0-1.6 conduce el balón, 1.6 patea, luego mira el gol
	local k = cl(u / 1.6)
	local x = XA + (XB - XA) * k
	return V(x, 0, 132)
end
local function sMax(t)
	if t < 2.4 then return nil end
	if t < 3.9 then
		local look = t < 3.1 and V(0, 0, -1) or V(1, 0, 0.15)
		return fijo(V(XA, 0, 132), look), "idle", t < 3.1 and "normal" or "decidido"
	end
	local s, u = ciclo(t, ENTRENOS, CICLO)
	if s and not (s == 46.0 and t >= 47.7) then
		local p = pasoMax(u)
		return fijo(p, V(1, 0, 0)), u < 1.6 and "run" or "idle", "decidido", {patada = u >= 1.45 and u < 1.75 and (u - 1.45) / 0.3}
	end
	if t < 12.6 then return fijo(V(XB, 0, 132), V(1, 0, 0)), "idle", "decidido" end
	if t < 16.4 then
		local look = t < 15.3 and V(-0.3, 0, -1) or V(1, 0, 0.1)
		return fijo(V(4, 0, 123.5), look), "idle", t < 14.3 and "sospecha" or "decidido"
	end
	if t < 20.4 then return fijo(V(XB, 0, 132), V(1, 0, 0)), "idle", "decidido" end
	if t < 24.0 then return fijo(V(-7.5, 0, 106.5), V(0.3, 0, 1)), "idle", t < 22.9 and "sospecha" or "decidido" end
	if t < 31.0 then return fijo(V(-2, 0, 148.6), V(0, 0, -1)), "idle", t < 29.8 and "preocupado" or "decidido" end
	if t < 31.8 then local k = (t - 31.0) / 0.8 local a, b = V(-2, 0, 148.6), V(0, 0, 132) return fijo(a:Lerp(b, k), b - a), "run", "decidido" end
	local g, ug = ciclo(t, GOLES_MAX, 1.9)
	if g then
		local k = cl(ug / 1.5)
		local p = V(0 + 17 * k, 0, 132)
		local cf = fijo(p, V(1, 0, 0))
		local an = ug < 1.5 and "run" or "idle"
		if g == 37.5 and ug >= 1.3 and ug < 1.75 then -- último gol: salta y remata
			local kk = (ug - 1.3) / 0.45
			cf = cf * CF(0, 3.2 * 4 * kk * (1 - kk), 0) an = "jump"
		end
		return cf, an, ug < 1.5 and "decidido" or "feliz", {patada = ug >= 1.35 and ug < 1.65 and (ug - 1.35) / 0.3}
	end
	if t < 40.6 then local k = sm((t - 39.4) / 1.2) local a, b = V(17, 0, 132), V(12, 0, 126) return fijo(a:Lerp(b, k), V(-1, 0, -0.6)), "cheer", "feliz" end
	if t < 43.4 then return fijo(HOMBROS + V(0, 4.3, 0), V(0, 0, 1)), "cheer", "feliz" end
	if t < 45.0 then return fijo(PL, V(0, 0, 1)), "cheer", "feliz" end
	if t < 46.0 then local k = (t - 45.0) / 1.0 return fijo(V(0, 0, 1):Lerp(V(0, 0, 9), k), V(0, 0, 1)), "walk", t < 45.4 and "sospecha" or "feliz" end
	if t < 47.7 then return fijo(V(XB, 0, 132), V(1, 0, 0)), "idle", "decidido" end
	local face = t < 49.0 and "feliz" or (t < 50.0 and "decidido" or "feliz")
	local a = inR(t, 47.9, 49.0) and "point" or (inR(t, 50.0, 51.3) and "wave" or "idle")
	return fijo(V(6, 0, 128), V(0, 0, -1)), a, face
end
-- ===== evaluar claves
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
	if nx and not nx.oculto and (nx.p - k.p).Magnitude > 0.05 then
		local u = cl((t - k.t) / (nx.t - k.t))
		if k.a == "run" or k.a == "walk" or (k.a or ""):match("^run") then
			p = k.p:Lerp(nx.p, u)
			look = look or (nx.p - k.p)
		end
	end
	look = look or V(0, 0, 1)
	return fijo(p, look), k.a, k.f, k.p.Y
end
-- ===== balón
local BALON = SET.Balon
local function bolaEntreno(t)
	if t >= 47.7 then return V(6, 0.7, 126.6) end
	local s, u = ciclo(t, ENTRENOS, CICLO)
	if not s then
		if t >= 2.4 and t < 3.9 then return V(XA + 1.3, 0.7, 132) end
		if t >= 12.6 and t < 16.4 then return V(5.2, 0.7, 124.5) end
		if t >= 47.7 then return V(6, 0.7, 126.6) end
		return nil
	end
	if u < 1.6 then
		local p = pasoMax(u)
		return p + V(1.4 + 0.35 * math.sin(u * 14), 0.7, 0), u * 9
	end
	local k = cl((u - 1.6) / 0.28)
	local a = V(XB + 1.5, 0.7, 132)
	local b = V(GOL_E + 1.9, 2.2, 132 + ((s * 7) % 3 - 1.5))
	if k < 1 then return a:Lerp(b, k) + V(0, 2.2 * 4 * k * (1 - k), 0), u * 20 end
	return b - V(0, math.min((u - 1.88) * 6, 1.5), 0), 0
end
local function bolaPartido(t)
	-- goles de la ciudad
	for _, g in ipairs(GOLES_CIUDAD) do
		local n, tg, z = g[1], g[2], g[3]
		local L = K[n]
		local t0 = tg - 1.4
		if t >= t0 - 0.2 and t < tg + 0.5 then
			if t < tg - 0.25 then
				local cf = evalK(n, t)
				if cf then return cf.Position + cf.LookVector * 1.4 + V(0, 0.7, 0), t * 9 end
			else
				local k = cl((t - (tg - 0.25)) / 0.25)
				local a = V(-18.9, 0.7, z) local b = V(GOL_O - 1.9, 1.6, 132 + (z - 132) * 0.4)
				if k < 1 then return a:Lerp(b, k) + V(0, 1.2 * 4 * k * (1 - k), 0), t * 20 end
				return b - V(0, math.min((t - tg) * 5, 0.9), 0), 0
			end
		end
	end
	if t >= 24.0 and t < 31.6 then return V(GOL_O - 1.6, 0.7, 132), 0 end
	-- goles de Max
	local g, ug = ciclo(t, GOLES_MAX, 1.9)
	if g then
		if ug < 1.5 then local p = V(17 * cl(ug / 1.5), 0, 132) return p + V(1.4 + 0.3 * math.sin(ug * 14), 0.7, 0), ug * 9 end
		local k = cl((ug - 1.5) / 0.25)
		local a = V(18.4, 0.7, 132)
		local alto = (g == 37.5) and 3.6 or 2.2
		if g == 37.5 then a = V(18.4, 3.6, 132) end
		local b = V(GOL_E + 1.9, alto, 132 + ((g * 3) % 4 - 2))
		if k < 1 then return a:Lerp(b, k) + V(0, (g == 37.5 and 0.3 or 1.2) * 4 * k * (1 - k), 0), ug * 20 end
		return b - V(0, math.min((ug - 1.75) * 6, alto - 0.7), 0), 0
	end
	if t >= 31.6 and t < 31.8 then return V(0.6, 0.7, 132), 0 end
	return nil
end
local function bola(t)
	local p, giro
	if t >= 24.0 and t < 39.5 then p, giro = bolaPartido(t) else p, giro = bolaEntreno(t) end
	BALON.CFrame = p and (CF(p) * CFrame.Angles(0, 0, -(giro or 0))) or FAR
end
-- ===== marcador
local MK = SET.Marcador.Tablero.Gui.Goles
local function marcador(t)
	local c = 0 for _, g in ipairs(GOLES_CIUDAD) do if t >= g[2] then c = c + 1 end end
	local p = 0 for _, g in ipairs(GOLES_MAX) do if t >= g + 1.75 then p = p + 1 end end
	MK.Text = p .. " - " .. c
end
-- ===== animación, caras, poses especiales
local function setAnim(o, spec)
	if spec == o.spec then return end
	o.spec = spec
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	if not spec then return end
	local nombre, vel = spec:match("^(%w+)@?([%d%.]*)$")
	local tr = o.tracks[nombre]
	if tr then tr.Looped = true tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) if vel ~= "" then tr:AdjustSpeed(tonumber(vel)) end o.actual = tr end
end
local function patada(o, k)
	local j = o.cad and o.cad[1]
	if not j then return end
	if not k then if o.pat then o.pat = false j.Transform = CF() end return end
	o.pat = true
	local a = -0.7 + 2.0 * math.sin(k * math.pi * 0.5)
	j.Transform = o.r6 and CFrame.Angles(0, 0, a) or CFrame.Angles(-a, 0, 0)
end
local function visible(lista, on) if lista then for _, p in ipairs(lista) do if p:IsA("BasePart") then p.Transparency = on and 0 or 1 elseif p:IsA("SurfaceGui") then p.Enabled = on end end end end
-- ===== luz
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local DIA = {clock = Lighting.ClockTime, bright = Lighting.Brightness, exp = Lighting.ExposureCompensation, amb = Lighting.Ambient, oamb = Lighting.OutdoorAmbient, tint = cc.TintColor, sat = cc.Saturation, con = cc.Contrast,
	acol = atm and atm.Color, adec = atm and atm.Decay, haze = atm and atm.Haze, dens = atm and atm.Density}
local NOCHE = {clock = 20.2, bright = 0.7, exp = 0.25, amb = C3(40, 40, 75), oamb = C3(55, 60, 105), tint = C3(210, 212, 255), sat = 0.25, con = 0.22, acol = C3(80, 75, 130), adec = C3(50, 40, 90), haze = 1.0, dens = 0.3, fiesta = true, focos = true}
local LLUVIA = {clock = 18.6, bright = 0.9, exp = 0.4, amb = C3(70, 75, 90), oamb = C3(95, 100, 115), tint = C3(200, 210, 230), sat = -0.1, con = 0.15, acol = C3(150, 155, 170), adec = C3(110, 115, 130), haze = 2.5, dens = 0.45, focos = true, lluvia = true}
local AMANECER = {clock = 6.6, bright = 2.4, exp = 0.3, amb = C3(100, 85, 95), oamb = C3(150, 125, 130), tint = C3(255, 225, 200), sat = 0.25, con = 0.18, acol = C3(255, 200, 170), adec = C3(255, 150, 110), haze = 1.6, dens = 0.3}
local TARDE = {clock = 17.6, bright = 2.6, exp = 0.3, amb = C3(110, 85, 85), oamb = C3(160, 125, 120), tint = C3(255, 220, 190), sat = 0.3, con = 0.2, acol = C3(255, 190, 150), adec = C3(255, 130, 90), haze = 1.2, dens = 0.28, fiesta = true}
local focos, fiestaL, baldosas = {}, {}, {}
for _, d in ipairs(SET:GetDescendants()) do
	if d:IsA("SpotLight") then table.insert(focos, d) end
	if d:IsA("PointLight") and d.Parent.Name == "LuzFiesta" then table.insert(fiestaL, d) end
	if d:IsA("BasePart") and d.Name == "Baldosa" then table.insert(baldosas, d) end
end
local gotas = SET.Lluvia.Gotas
local luzAct
local function preset(t)
	if t < 16.4 then return NOCHE end
	if t < 17.6 then return LLUVIA end
	if t < 18.8 then return NOCHE end
	if t < 20.0 then return AMANECER end
	if t < 43.4 then return DIA end
	if t < 45.0 then return TARDE end
	return NOCHE
end
local function luz(t)
	local L = preset(t)
	if L ~= luzAct then
		luzAct = L
		Lighting.ClockTime = L.clock Lighting.Brightness = L.bright Lighting.ExposureCompensation = L.exp Lighting.Ambient = L.amb Lighting.OutdoorAmbient = L.oamb
		cc.TintColor = L.tint cc.Saturation = L.sat cc.Contrast = L.con
		if atm and L.acol then atm.Color = L.acol atm.Decay = L.adec atm.Haze = L.haze atm.Density = L.dens end
		for _, f in ipairs(focos) do f.Enabled = L.focos or false end
		for _, f in ipairs(fiestaL) do f.Enabled = L.fiesta or false end
		gotas.Enabled = L.lluvia or false
	end
	-- baldosas que cambian de color al ritmo (~2 por segundo)
	local paso = math.floor(t * 2.2)
	local cols = {C3(255, 60, 160), C3(60, 200, 255), C3(255, 220, 60), C3(120, 255, 120), C3(200, 90, 255), C3(255, 120, 40)}
	for i, b in ipairs(baldosas) do b.Color = cols[(i * 7 + paso * 3) % #cols + 1] end
end
-- ===== planos de cámara
local function A(s, d, dist, ly, fov, mov, extra) local x = {s = s, d = d, dist = dist, ly = ly, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local function Pp(p, c, fov, mov, extra) local x = {p = p, cam = c, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local SH = {
	-- fiesta (noche)
	{0.0, 0.9, Pp(V(0, 2, 0), V(0, 20, 18), 55, "in")},
	{0.9, 1.7, A("Panadera", V(0.3, 0.1, 1), 5, 0.6, 40, "in")},
	{1.7, 2.4, A("Vecino3", V(-0.4, 0.2, 1), 7, -0.5, 45, "out", {dutch = 5})},
	-- menos yo
	{2.4, 3.1, Pp(V(XA, 2.2, 132), V(XA - 9, 5.5, 141), 50, "in")},
	{3.1, 3.9, A("Max", V(0.2, 0.05, 1), 4.6, 0.6, 38, "still")},
	-- entrenamiento (ciclos de 2 s: patea a los 1.6, gol a los 1.88)
	{3.9, 4.7, A("Max", V(1, 0.25, 0.3), 8, -0.8, 45, "in")},
	{4.7, 5.4, A("Balon", V(0.3, 0.35, 1), 4.5, 0, 42, "still", {w = true})},
	{5.4, 5.9, Pp(V(GOL_E, 2, 132), V(GOL_E - 8, 3, 126), 45, "snap", {shake = true})},
	{5.9, 6.8, Pp(V(4, 1.5, 132), V(4, 22, 140), 50, "in")},
	{6.8, 7.5, A("Max", V(-0.3, 0.1, 1), 4.4, 0.6, 38, "in", {dutch = 5})},
	{7.5, 7.9, Pp(V(GOL_E, 2.2, 132), V(GOL_E + 6, 3.5, 137), 45, "snap", {shake = true})},
	{7.9, 8.8, A("Max", V(-1, 0.2, 0.3), 8, -0.8, 45, "in")},
	{8.8, 9.5, A("Balon", V(-0.4, 0.4, 1), 4.5, 0, 42, "in", {w = true})},
	{9.5, 9.9, A("Max", V(0.4, 0.05, 1), 4.4, 0.5, 38, "snap")},
	{9.9, 10.8, Pp(V(4, 2, 132), V(-6, 3, 124), 50, "out")},
	{10.8, 11.5, A("Max", V(0.2, 0.1, 1), 4.2, 0.6, 36, "in", {dutch = -5})},
	{11.5, 12.0, Pp(V(GOL_E, 2, 132), V(GOL_E - 7, 2.5, 137), 45, "snap", {shake = true})},
	{12.0, 12.6, A("Max", V(0.3, 0.1, 1), 5, 0.4, 40, "still")},
	-- se burlan desde la reja
	{12.6, 13.5, Pp(V(-4.5, 3.2, 118.2), V(-2.5, 4.4, 128), 45, "in")},
	{13.5, 14.3, A("Vecino1", V(-0.55, 0.1, 1), 4.6, 0.8, 38, "in")},
	{14.3, 15.2, A("NinoTecho", V(-0.3, 0.1, 1), 4.4, 0.6, 38, "snap", {dutch = 6})},
	{15.2, 16.4, A("Max", V(0.15, 0.05, 1), 4.4, 0.6, 38, "in")},
	-- lluvia, noche, amanecer
	{16.4, 17.6, A("Max", V(0.8, 0.2, 0.6), 7, -0.5, 45, "in")},
	{17.6, 18.8, A("Max", V(-1, 0.3, 0.2), 8, -0.8, 45, "out")},
	{18.8, 20.0, Pp(V(4, 3, 132), V(-14, 2, 118), 55, "in")},
	-- el cartel
	{20.0, 20.9, A("Cartel", V(0, 0.35, 1), 19, 0, 48, "snap")},
	{20.9, 21.8, A("Alcalde", V(0.4, 0.1, 1), 5, 0.5, 40, "in")},
	{21.8, 22.9, A("Cartel", V(0.25, -0.1, 1), 10, -1.5, 40, "in")},
	{22.9, 24.0, Pp(V(0, 3.5, 103.5), V(2, 5, 111), 45, "in")},
	-- el partido: la ciudad mete tres
	{24.0, 25.0, Pp(V(-8, 1, 132), V(8, 15, 150), 55, "in")},
	{25.0, 25.6, Pp(V(-22, 1.5, 132), V(-15, 4, 140), 45, "snap", {shake = true})},
	{25.6, 26.4, A("Vecino4", V(0.2, 0.1, 1), 4.6, 0.5, 38, "still")},
	{26.4, 27.2, A("Vecino1", V(0.3, 0.1, 1), 5, 0.5, 40, "in", {dutch = 6})},
	{27.2, 27.9, Pp(V(GOL_O, 1.5, 132), V(GOL_O - 7, 4, 126), 45, "snap", {shake = true})},
	{27.9, 28.8, A("AbuelaTuca", V(0.2, 0.1, 1), 4.6, 0.6, 38, "in")},
	{28.8, 29.9, Pp(V(-16, 1, 130), V(-6, 6, 142), 50, "in")},
	{29.9, 30.9, A("Marcador", V(0, 0, 1), 15, 0, 40, "snap")},
	{30.9, 31.8, A("Max", V(0.2, 0.05, 1), 4.4, 0.6, 38, "in")},
	-- Max: cuatro goles
	{31.8, 32.6, A("Max", V(1, 0.2, 0.3), 8, -0.8, 45, "in")},
	{32.6, 33.25, A("Balon", V(0.4, 0.4, 1), 5, 0, 42, "still", {w = true})},
	{33.25, 33.7, Pp(V(GOL_E, 2, 132), V(GOL_E - 7, 3, 127), 45, "snap", {shake = true})},
	{33.7, 34.6, A("Max", V(0.3, 0.1, 1), 4.6, 0.5, 38, "in")},
	{34.6, 35.15, Pp(V(12, 1.5, 132), V(12, 4, 123), 45, "snap", {dutch = 8})},
	{35.15, 35.6, Pp(V(GOL_E, 2, 132), V(GOL_E + 6, 5, 138), 45, "in")},
	{35.6, 36.5, Pp(V(8, 1, 132), V(8, 22, 138), 50, "in")},
	{36.5, 37.0, A("Max", V(-0.3, 0.1, 1), 4.2, 0.5, 36, "snap", {dutch = -6})},
	{37.0, 37.5, A("R5", V(0.3, 0.2, 1), 6, -0.3, 42, "in")},
	{37.5, 38.4, A("Max", V(1, 0.2, 0.2), 8, -0.5, 45, "in")},
	{38.4, 39.0, A("Max", V(0.6, -0.3, 1), 7, 0, 45, "whip")},
	{39.0, 39.6, Pp(V(GOL_E, 2.5, 132), V(GOL_E - 8, 3, 129), 45, "snap", {shake = true})},
	{39.6, 40.4, A("Marcador", V(0, 0, 1), 15, 0, 40, "snap")},
	{40.4, 41.0, A("Max", V(0.2, 0.05, 1), 4.6, 0.6, 38, "in")},
	-- en hombros, fiesta por Max
	{41.0, 42.2, Pp(V(0, 5, 132), V(2.5, 5.5, 145), 50, "out")},
	{42.2, 43.4, A("Max", V(0.2, -0.4, 1), 5.5, 0.4, 40, "in")},
	{43.4, 44.3, Pp(V(0, 3, 0), V(3, 5.5, 15), 50, "in")},
	{44.3, 45.0, A("Max", V(0.1, 0.05, 1), 4.6, 0.6, 38, "still")},
	-- se escapa de su fiesta a entrenar
	{45.0, 46.0, A("Max", V(0.4, 0.9, 1), 9, 0, 45, "in")},
	{46.0, 47.0, A("Max", V(1, 0.2, 0.2), 7, -0.8, 45, "in")},
	{47.0, 47.7, A("Balon", V(-0.4, 0.5, -1), 4.5, 0, 42, "still", {w = true})},
	-- pregunta y suscribirse
	{47.7, 49.0, A("Max", V(0.1, 0.05, 1), 5, 0.5, 40, "in")},
	{49.0, 50.0, A("Max", V(0.3, 0.1, 1), 4.4, 0.6, 38, "still")},
	{50.0, 51.3, A("Max", V(0.15, 0.05, 1), 5, 0.3, 40, "in")},
	{51.3, 52.5, A("Max", V(0.2, 0.3, 1), 8, -1, 50, "out", {sky = true})},
}
local DUR = 52.5
local MINI = script:GetAttribute("MINI") and {0, 1, A("Max", V(0.45, -0.25, 1), 7.5, 0.6, 34, "still", {dutch = -8})} or nil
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
local CARTEL0 = SET.Cartel:GetPivot()
local function frame(t)
	SET.Cartel:PivotTo(t >= 20.0 and CARTEL0 or (CARTEL0 + V(0, -400, 0)))
	luz(t)
	bola(t)
	marcador(t)
	for n, o in pairs(act) do
		local cf, an, face, extra, y
		if n == "Max" then cf, an, face, extra = sMax(t)
		else cf, an, face, y = evalK(n, t) end
		-- arquero rival se tira en los goles de Max
		if n == "R5" and cf then
			local g, ug = ciclo(t, GOLES_MAX, 1.9)
			if g and ug >= 1.5 then
				local k = sm((ug - 1.5) / 0.3)
				local lado = ((g * 3) % 4 - 2) >= 0 and -1 or 1
				cf = cf * CF(lado * 1.6 * k, 1.2 * k, 0) * CFrame.Angles(0, 0, lado * math.rad(75) * k)
				an = "jump"
			end
		end
		if cf then
			o.hrp.CFrame = cf * CF(0, o.alt, 0)
			setAnim(o, an)
		else o.hrp.CFrame = FAR setAnim(o, nil) end
		patada(o, extra and extra.patada)
		if face and face ~= o.face then o.face = face Caras.poner(o.m, face) end
		-- camisetas y globos
		if o.camiseta then visible(o.camiseta, (t >= 20.0 and t < 43.4) or n:sub(1, 1) == "R") end
		if o.globo then visible(o.globo, t < 20.0 or t >= 43.4) end
	end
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
