-- Director del Ep. 2 "Max y el Barrio Piscina" (Script en ServerScriptService/Director_Ep02)
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local carpeta = RS:WaitForChild("Ep02")
local Planos = require(carpeta:WaitForChild("Planos"))
local Caras = require(carpeta:WaitForChild("Caras"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
Players.CharacterAutoLoads = false
local V = Vector3.new
local C3 = Color3.fromRGB
local T0 = math.huge
local function ahora() if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end
local rng = Random.new(7)

-- ===== constantes del barrio =====
local W = 5.0 -- nivel de la inundación
local F1 = V(-0.91, 0, 0.41).Unit -- frente de la casa 4 (mira al centro)
local R1 = V(0.41, 0, 0.91).Unit
local M0 = V(60.7, 0, -37.9) -- puerta de Max (Casa4)
local B = M0 + F1 * 7 -- buzón
local ROOM = V(-20, 0, 150) -- sala del vecino (set interior)
local TECHO_N = V(-10, 19.35, -50.6) -- techo de la escuela (niño)
local TECHO_M = V(-2, 19.35, -50.6) -- techo de la escuela (Max)
local AGUA_N = V(-7, 0, -41)
local AGUA_M = V(-2, 0, -40)
local MIRON = V(3, 0, -36.5) -- Max mirando el clavado
local BALSA = V(-17, 0, -33)
local KAYAK2 = V(9, 0, 0)
local SOFA2 = V(-13, 0, 26)
local TINA = V(12, 0, 46)
local FINAL = V(4, 0, 62)

-- ===== preparación =====
for _, n in ipairs({"Elenco", "Actores", "PropsEp01", "PropsEp02"}) do local x = workspace:FindFirstChild(n) if x then x:Destroy() end end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local Pf = Instance.new("Folder") Pf.Name = "PropsEp02" Pf.Parent = workspace
local ANIM = {
	R15 = {idle = 507766388, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818, dance = 507771019, jump = 507765000, fall = 507767968, sit = 2506281703, swim = 507784897},
	R6 = {idle = 180435571, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, jump = 125750702, fall = 180436148, sit = 178130996, swim = 180426354},
}
local act = {}
local function preparar(nombre)
	local m = SS.Reparto[nombre]:Clone()
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = (p == hrp) p.CanCollide = false end end
	local cf, size = m:GetBoundingBox()
	local alt = hrp.Position.Y - (cf.Position.Y - size.Y / 2)
	if nombre == "Panadera" then local lf = m:FindFirstChild("LeftFoot") alt = hrp.Position.Y - (lf and lf.Position.Y - lf.Size.Y / 2 or hrp.Position.Y - 3) end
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
	local o = {m = m, hrp = hrp, alt = alt, tracks = tracks, r6 = r6}
	act[nombre] = o
	return o
end
local nombres = {"Max", "Panadera", "Cartero", "NinoTecho", "Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5"}
for _, n in ipairs(nombres) do preparar(n) end
local function anim(n, nombre, loop)
	local o = act[n] if not o then return end
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	local tr = nombre and o.tracks[nombre]
	if tr then tr.Looped = (loop ~= false) tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) o.actual = tr end
end
local function cara(n, e) local o = act[n] if o then Caras.poner(o.m, e) end end

-- ===== utilidades =====
local function arcoAt(p0, p1, h, t0, dur, mira, t)
	local k = math.clamp((t - t0) / dur, 0, 1)
	local p = p0:Lerp(p1, k) + V(0, 4 * h * k * (1 - k), 0)
	local m = mira or (p1 - p0) * V(1, 0, 1)
	if m.Magnitude < 0.01 then m = V(0, 0, 1) end
	return CFrame.lookAt(p, p + m.Unit), k
end
local function fijo(pos, mira) return CFrame.lookAt(pos, pos + mira) end
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function parte(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = false x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local function modelo(n) local m = Instance.new("Model") m.Name = n m.Parent = Pf return m end
local function cartel(p, txt, color, cara0)
	local g = Instance.new("SurfaceGui") g.Face = cara0 or Enum.NormalId.Front g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 60 g.Parent = p
	local l = Instance.new("TextLabel") l.Size = UDim2.fromScale(1, 1) l.BackgroundTransparency = 1 l.Text = txt l.TextScaled = true l.Font = Enum.Font.FredokaOne
	l.TextColor3 = color or C3(20, 20, 30) l.Parent = g
end
-- nivel del agua
local function nivel(t)
	if t < 2.2 then return -1.2 end
	if t < 4.4 then
		local k = (t - 2.2) / 2.2
		local e = k < 0.33 and suave(k / 0.33) * 0.3 or (k < 0.66 and 0.3 + suave((k - 0.33) / 0.33) * 0.3 or 0.6 + suave((k - 0.66) / 0.34) * 0.4)
		return -1.2 + e * (W + 1.2)
	end
	if t < 43.0 then return W + 0.06 * math.sin(t * 1.7) end
	if t < 44.2 then local k = (t - 43.0) / 1.2 return W - (W + 1.2) * k * k end
	return -1.2
end
-- flotador: y de algo que flota (o que se apoya en el suelo cuando no hay agua)
local function flota(t, base, fase, amp)
	local l = nivel(t)
	local y = math.max(l, base or 0) + (amp or 0.12) * math.sin(t * 2.2 + (fase or 0))
	if l <= (base or 0) then y = base or 0 end
	return y
end

-- ===== props =====
local agua = parte(Pf, "Agua", V(700, 40, 700), CFrame.new(0, -21.2, 0), C3(40, 125, 190), Enum.Material.Glass)
agua.Transparency = 0.32 agua.CastShadow = false agua.Reflectance = 0.05

-- sala del vecino (set interior)
local sala = modelo("Sala")
local madera, yeso = Enum.Material.WoodPlanks, Enum.Material.Plaster
parte(sala, "Piso", V(26, 0.5, 22), CFrame.new(ROOM + V(0, -0.2, 0)), C3(150, 105, 70), madera)
parte(sala, "Techo", V(26, 0.5, 22), CFrame.new(ROOM + V(0, 12.25, 0)), C3(245, 240, 230), yeso)
local cPared = C3(250, 215, 150)
parte(sala, "ParedIzq", V(0.5, 12, 22), CFrame.new(ROOM + V(-12.75, 6, 0)), cPared, yeso)
parte(sala, "ParedDer", V(0.5, 12, 22), CFrame.new(ROOM + V(12.75, 6, 0)), cPared, yeso)
parte(sala, "ParedFrente", V(26, 12, 0.5), CFrame.new(ROOM + V(0, 6, 10.75)), cPared, yeso)
-- pared de la ventana (z = ROOM.Z - 10.75), hueco x[-4.5,4.5] y[3,10]
local zv = ROOM.Z - 10.75
parte(sala, "PV1", V(8.5, 12, 0.5), CFrame.new(ROOM.X - 8.75, 6, zv), cPared, yeso)
parte(sala, "PV2", V(8.5, 12, 0.5), CFrame.new(ROOM.X + 8.75, 6, zv), cPared, yeso)
parte(sala, "PV3", V(9, 3, 0.5), CFrame.new(ROOM.X, 1.5, zv), cPared, yeso)
parte(sala, "PV4", V(9, 2, 0.5), CFrame.new(ROOM.X, 11, zv), cPared, yeso)
for _, x in ipairs({-4.6, 4.6}) do parte(sala, "MarcoV", V(0.4, 7.4, 0.8), CFrame.new(ROOM.X + x, 6.5, zv), C3(255, 255, 255)) end
parte(sala, "MarcoV", V(9.6, 0.4, 0.8), CFrame.new(ROOM.X, 10.1, zv), C3(255, 255, 255))
parte(sala, "MarcoV", V(9.6, 0.4, 0.8), CFrame.new(ROOM.X, 2.9, zv), C3(255, 255, 255))
parte(sala, "Cruz", V(0.25, 7, 0.3), CFrame.new(ROOM.X, 6.5, zv), C3(255, 255, 255))
parte(sala, "Zocalo", V(25, 0.6, 0.3), CFrame.new(ROOM + V(0, 0.3, 10.4)), C3(255, 255, 255))
local cuadro = parte(sala, "Cuadro", V(4, 3, 0.2), CFrame.new(ROOM + V(-8.5, 7.8, -10.4)), C3(90, 160, 220))
parte(sala, "MarcoCuadro", V(4.5, 3.5, 0.15), CFrame.new(ROOM + V(-8.5, 7.8, -10.45)), C3(120, 80, 40), madera)
parte(sala, "Planta", V(1.6, 3, 1.6), CFrame.new(ROOM + V(9.5, 6.5, -8.5)), C3(70, 160, 70), Enum.Material.Grass, Enum.PartType.Ball)
local lamp = parte(sala, "Lampara", V(2.4, 0.6, 2.4), CFrame.new(ROOM + V(0, 11.7, 2)), C3(255, 245, 200), Enum.Material.Neon, Enum.PartType.Cylinder)
lamp.CFrame = CFrame.new(ROOM + V(0, 11.7, 2)) * CFrame.Angles(0, 0, math.pi / 2)
local luz = Instance.new("PointLight") luz.Range = 28 luz.Brightness = 1.6 luz.Color = C3(255, 230, 190) luz.Shadows = true luz.Parent = lamp
-- sillón (sala) + tele + palomitas
local function sofa(n, color)
	local m = modelo(n)
	local base = parte(m, "Base", V(8, 1.6, 3.6), CFrame.new(0, 0.8, 0), color, Enum.Material.Fabric)
	parte(m, "Respaldo", V(8, 3, 1), CFrame.new(0, 2.6, -1.3), color, Enum.Material.Fabric)
	parte(m, "BrazoI", V(1, 2.4, 3.6), CFrame.new(-3.7, 1.9, 0), color, Enum.Material.Fabric)
	parte(m, "BrazoD", V(1, 2.4, 3.6), CFrame.new(3.7, 1.9, 0), color, Enum.Material.Fabric)
	parte(m, "Cojin", V(3.1, 0.5, 2.6), CFrame.new(-1.6, 1.85, 0.3), color:Lerp(C3(255, 255, 255), 0.15), Enum.Material.Fabric)
	parte(m, "Cojin", V(3.1, 0.5, 2.6), CFrame.new(1.6, 1.85, 0.3), color:Lerp(C3(255, 255, 255), 0.15), Enum.Material.Fabric)
	m.PrimaryPart = base m.WorldPivot = CFrame.new(0, 0, 0)
	return m
end
local function tele(n)
	local m = modelo(n)
	local caja = parte(m, "Caja", V(4, 2.8, 0.6), CFrame.new(0, 1.6, 0), C3(30, 30, 35), Enum.Material.SmoothPlastic)
	local pant = parte(m, "Pantalla", V(3.5, 2.3, 0.1), CFrame.new(0, 1.6, 0.31), C3(90, 200, 255), Enum.Material.Neon)
	parte(m, "Base", V(3, 0.2, 1.4), CFrame.new(0, 0.1, 0), C3(30, 30, 35))
	m.PrimaryPart = caja m.WorldPivot = CFrame.new(0, 0, 0)
	return m, pant
end
local sofa1 = sofa("Sofa", C3(200, 70, 70))
local tele1, pant1 = tele("TV")
local sofa2 = sofa("SofaFuera", C3(200, 70, 70))
local tele2, pant2 = tele("TVFuera")
local palomitas = modelo("Palomitas")
local bal = parte(palomitas, "Balde", V(1, 1.1, 1), CFrame.new(0, 0, 0), C3(220, 40, 40), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
palomitas.PrimaryPart = bal
for i = 1, 6 do parte(palomitas, "Pop", V(0.4, 0.4, 0.4), CFrame.new(rng:NextNumber(-0.3, 0.3), 0.6, rng:NextNumber(-0.3, 0.3)), C3(255, 245, 200), Enum.Material.SmoothPlastic, Enum.PartType.Ball) end
local pez = modelo("Pez")
local pezC = parte(pez, "Cuerpo", V(1.8, 1, 0.5), CFrame.new(0, 0, 0), C3(255, 140, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
parte(pez, "Cola", V(0.3, 0.9, 0.9), CFrame.new(-1.1, 0, 0) * CFrame.Angles(math.rad(45), 0, 0), C3(255, 110, 20))
parte(pez, "Ojo", V(0.2, 0.2, 0.55), CFrame.new(0.55, 0.15, 0), C3(20, 20, 20), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
pez.PrimaryPart = pezC
-- paraguas
local paraguas = modelo("Paraguas")
local tela = parte(paraguas, "Tela", V(2.8, 0.7, 2.8), CFrame.new(0, 0, 0), C3(230, 60, 90), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
parte(paraguas, "Mango", V(0.15, 1.6, 0.15), CFrame.new(0, -0.8, 0), C3(60, 40, 30))
parte(paraguas, "Punta", V(0.2, 0.3, 0.2), CFrame.new(0, 0.4, 0), C3(60, 40, 30))
paraguas.PrimaryPart = tela
-- buzón
local buzon = modelo("Buzon")
parte(buzon, "Poste", V(0.6, 5.2, 0.6), CFrame.new(B + V(0, 2.6, 0)), C3(120, 85, 50), madera)
local caja = parte(buzon, "Caja", V(1.8, 1.3, 2.6), CFrame.new(B + V(0, 5.85, 0)) * CFrame.lookAt(V(), F1), C3(40, 90, 200), Enum.Material.Metal)
parte(buzon, "Bandera", V(0.15, 1, 0.6), CFrame.new(B + V(0, 6.6, 0) + R1 * 0.95), C3(230, 40, 40))
buzon.PrimaryPart = caja
local BUZ_TOP = B + V(0, 6.5, 0)
-- kayak
local kayak = modelo("Kayak")
local kc = parte(kayak, "Casco", V(2.2, 1, 10), CFrame.new(0, 0.3, 0), C3(250, 200, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
parte(kayak, "Cabina", V(1.8, 0.3, 2.8), CFrame.new(0, 0.75, 0), C3(30, 30, 35))
local remo = parte(kayak, "Remo", V(0.2, 0.2, 7), CFrame.new(0, 2.6, 0.8) * CFrame.Angles(0, math.pi / 2, 0), C3(60, 60, 70))
local remo1 = parte(kayak, "Pala1", V(0.15, 0.9, 1.2), CFrame.new(-3.5, 2.6, 0.8), C3(230, 60, 60))
local remo2 = parte(kayak, "Pala2", V(0.15, 0.9, 1.2), CFrame.new(3.5, 2.6, 0.8), C3(230, 60, 60))
kayak.PrimaryPart = kc kayak.WorldPivot = CFrame.new(0, 0, 0)
-- lentes de sol de la Panadera
do
	local h = act.Panadera.m:FindFirstChild("Head")
	if h then
		local g = Instance.new("Part") g.Name = "Lentes" g.Size = V(1.15, 0.32, 0.12) g.Color = C3(15, 15, 20) g.Material = Enum.Material.Glass g.CanCollide = false g.Anchored = false g.Massless = true
		g.CFrame = h.CFrame * CFrame.new(0, 0.12, -h.Size.Z / 2 - 0.05) g.Parent = act.Panadera.m
		local w = Instance.new("WeldConstraint") w.Part0 = h w.Part1 = g w.Parent = g
	end
end
-- balsa de jueces
local balsa = modelo("Balsa")
local bb = parte(balsa, "Tablas", V(10, 0.6, 5), CFrame.new(0, 0.3, 0), C3(160, 110, 60), madera)
for _, z in ipairs({-2.6, 2.6}) do parte(balsa, "Tronco", V(10, 0.9, 0.9), CFrame.new(0, 0.1, z) * CFrame.Angles(0, 0, math.pi / 2), C3(120, 80, 45), Enum.Material.Wood, Enum.PartType.Cylinder) end
balsa.PrimaryPart = bb balsa.WorldPivot = CFrame.new(0, 0, 0)
local function carton(n, txt)
	local m = modelo(n)
	local p = parte(m, "Carton", V(2.2, 1.6, 0.12), CFrame.new(0, 0, 0), C3(255, 255, 255))
	parte(m, "Palo", V(0.15, 1.6, 0.15), CFrame.new(0, -1.5, -0.08), C3(120, 85, 50))
	cartel(p, txt, C3(220, 30, 30)) cartel(p, txt, C3(220, 30, 30), Enum.NormalId.Back)
	m.PrimaryPart = p
	return m
end
local carton1, carton2 = carton("Carton1", "10"), carton("Carton2", "10")
local pato = modelo("Pato")
local pc = parte(pato, "Cuerpo", V(1.6, 1.2, 1.3), CFrame.new(0, 0, 0), C3(255, 215, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
parte(pato, "Cabeza", V(0.9, 0.9, 0.9), CFrame.new(0.5, 0.75, 0), C3(255, 215, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
parte(pato, "Pico", V(0.5, 0.2, 0.4), CFrame.new(1.0, 0.7, 0), C3(255, 130, 20))
parte(pato, "Ojo", V(0.15, 0.15, 0.95), CFrame.new(0.75, 0.95, 0), C3(20, 20, 20), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
pato.PrimaryPart = pc
-- moto de agua (taxi) + dona + cuerda
local moto = modelo("Moto")
local mc = parte(moto, "Casco", V(2.6, 1.2, 6.4), CFrame.new(0, 0.5, 0), C3(250, 250, 250), Enum.Material.SmoothPlastic)
parte(moto, "Proa", V(2.6, 1.2, 1.6), CFrame.new(0, 0.5, 3.6), C3(250, 250, 250), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
parte(moto, "Franja", V(2.65, 0.4, 6.4), CFrame.new(0, 0.4, 0), C3(230, 40, 40))
parte(moto, "Asiento", V(1.4, 0.5, 2.6), CFrame.new(0, 1.35, -0.8), C3(25, 25, 30), Enum.Material.Fabric)
parte(moto, "Manubrio", V(2, 0.2, 0.2), CFrame.new(0, 2.2, 1.4), C3(40, 40, 45), Enum.Material.Metal)
parte(moto, "Columna", V(0.3, 1.2, 0.3), CFrame.new(0, 1.6, 1.5), C3(40, 40, 45), Enum.Material.Metal)
parte(moto, "Poste", V(0.2, 2.6, 0.2), CFrame.new(0, 2.4, -2.9), C3(40, 40, 45), Enum.Material.Metal)
local letrero = parte(moto, "Taxi", V(2.4, 0.9, 0.15), CFrame.new(0, 3.9, -2.9), C3(255, 210, 0))
cartel(letrero, "TAXI", C3(20, 20, 20), Enum.NormalId.Back) cartel(letrero, "TAXI", C3(20, 20, 20), Enum.NormalId.Front)
moto.PrimaryPart = mc moto.WorldPivot = CFrame.new(0, 0, 0)
local dona = modelo("Dona")
local dc = parte(dona, "Centro", V(0.5, 0.5, 0.5), CFrame.new(0, 0.9, 0), C3(255, 255, 255)) dc.Transparency = 1
for i = 0, 11 do
	local a = i / 12 * math.pi * 2
	parte(dona, "Aro", V(1.9, 1.9, 1.9), CFrame.new(math.cos(a) * 2.2, 0.9, math.sin(a) * 2.2), i % 2 == 0 and C3(255, 120, 190) or C3(255, 255, 255), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
end
dona.PrimaryPart = dc dona.WorldPivot = CFrame.new(0, 0, 0)
local cuerda = parte(Pf, "Cuerda", V(0.15, 0.15, 1), CFrame.new(0, -50, 0), C3(240, 230, 200), Enum.Material.Fabric)
-- tina con perrito
local tina = modelo("Tina")
local tb = parte(tina, "Tina", V(4, 1.4, 2.6), CFrame.new(0, 0.7, 0), C3(245, 245, 250), Enum.Material.SmoothPlastic)
parte(tina, "Borde", V(4.3, 0.3, 2.9), CFrame.new(0, 1.45, 0), C3(255, 255, 255))
for _, x in ipairs({-1.7, 1.7}) do for _, z in ipairs({-1, 1}) do parte(tina, "Pata", V(0.4, 0.5, 0.4), CFrame.new(x, -0.1, z), C3(200, 170, 60), Enum.Material.Metal, Enum.PartType.Ball) end end
local perro = modelo("Perro")
local cafe = C3(170, 110, 60)
local pcpo = parte(perro, "Cuerpo", V(2, 1.1, 1.1), CFrame.new(0, 2.0, 0), cafe)
parte(perro, "Cabeza", V(1.1, 1, 1), CFrame.new(1.2, 2.8, 0), cafe)
parte(perro, "Hocico", V(0.5, 0.45, 0.6), CFrame.new(1.9, 2.65, 0), C3(230, 200, 160))
parte(perro, "Nariz", V(0.2, 0.2, 0.25), CFrame.new(2.17, 2.8, 0), C3(20, 20, 20))
parte(perro, "OrejaI", V(0.25, 0.7, 0.35), CFrame.new(1.1, 3.1, -0.6), C3(110, 70, 40))
parte(perro, "OrejaD", V(0.25, 0.7, 0.35), CFrame.new(1.1, 3.1, 0.6), C3(110, 70, 40))
parte(perro, "OjoI", V(0.15, 0.18, 0.15), CFrame.new(1.66, 3.0, -0.25), C3(20, 20, 20))
parte(perro, "OjoD", V(0.15, 0.18, 0.15), CFrame.new(1.66, 3.0, 0.25), C3(20, 20, 20))
local cola = parte(perro, "Cola", V(0.25, 0.8, 0.25), CFrame.new(-1.1, 2.7, 0), cafe)
perro.PrimaryPart = pcpo
tina.PrimaryPart = tb tina.WorldPivot = CFrame.new(0, 0, 0) perro.WorldPivot = CFrame.new(0, 0, 0)
-- galleta
local galleta = modelo("Galleta")
local gc = parte(galleta, "Galleta", V(0.25, 1.3, 1.3), CFrame.new(0, 0, 0), C3(200, 140, 70), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
for i = 1, 5 do parte(galleta, "Chip", V(0.12, 0.22, 0.22), CFrame.new(0.13, rng:NextNumber(-0.4, 0.4), rng:NextNumber(-0.4, 0.4)), C3(70, 40, 20)) end
galleta.PrimaryPart = gc
-- anillo de reaparición
local anillo = parte(Pf, "Anillo", V(0.3, 1, 1), CFrame.new(0, -50, 0), C3(120, 220, 255), Enum.Material.Neon, Enum.PartType.Cylinder)
anillo.Transparency = 1
-- salpicaduras
local function splash(pos, n, f)
	local p = parte(Pf, "Splash", V(1, 1, 1), CFrame.new(pos), C3(255, 255, 255)) p.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(C3(255, 255, 255), C3(150, 210, 255))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9 * (f or 1)), NumberSequenceKeypoint.new(1, 0.2)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 1)})
	e.Speed = NumberRange.new(14 * (f or 1), 30 * (f or 1)) e.SpreadAngle = Vector2.new(35, 35) e.EmissionDirection = Enum.NormalId.Top
	e.Acceleration = V(0, -70, 0) e.Lifetime = NumberRange.new(0.7, 1.2) e.Rate = 0 e.LightEmission = 0.2 e.Drag = 0.5
	e.Parent = p e:Emit(n)
	task.delay(3, function() p:Destroy() end)
end

-- ===== luz de tormenta =====
local CC = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local ATM = Lighting:FindFirstChildOfClass("Atmosphere")
local NUB = workspace.Terrain:FindFirstChildOfClass("Clouds")
local L0 = {B = Lighting.Brightness, E = Lighting.ExposureCompensation, OA = Lighting.OutdoorAmbient,
	ccS = CC and CC.Saturation, ccB = CC and CC.Brightness, ccT = CC and CC.TintColor,
	aD = ATM and ATM.Density, aH = ATM and ATM.Haze, aC = ATM and ATM.Color,
	nC = NUB and NUB.Cover, nD = NUB and NUB.Density, nCol = NUB and NUB.Color}
local ultimaTorm = -1
local function tormenta(k, flash)
	local key = math.floor(k * 100) + (flash and 1000 or 0)
	if key == ultimaTorm then return end
	ultimaTorm = key
	Lighting.Brightness = L0.B + (1.1 - L0.B) * k
	Lighting.ExposureCompensation = L0.E + (-0.25 - L0.E) * k
	Lighting.OutdoorAmbient = L0.OA:Lerp(C3(95, 105, 125), k)
	if CC then CC.Saturation = L0.ccS + (-0.25 - L0.ccS) * k CC.TintColor = L0.ccT:Lerp(C3(205, 215, 235), k) CC.Brightness = L0.ccB + (flash and 0.55 or 0) end
	if ATM then ATM.Density = L0.aD + (0.5 - L0.aD) * k ATM.Haze = L0.aH + (2.2 - L0.aH) * k ATM.Color = L0.aC:Lerp(C3(150, 160, 175), k) end
	if NUB then NUB.Cover = L0.nC + (0.95 - L0.nC) * k NUB.Density = L0.nD + (0.85 - L0.nD) * k NUB.Color = L0.nCol:Lerp(C3(120, 125, 140), k) end
end
local function relampago(t) for _, x in ipairs({0.35, 1.55, 18.9}) do if t >= x and t < x + 0.09 then return true end end return false end
local function kTorm(t) if t < 43.0 then return 1 end return 1 - suave((t - 43.0) / 1.0) end

-- ===== recorrido de la moto (Catmull-Rom con largo de arco) =====
local PTS = {V(44, 0, -35), V(22, 0, -35), V(-5, 0, -35), V(-9, 0, -23), V(-5, 0, -7), V(4, 0, 9), V(-2, 0, 27), V(3, 0, 46), V(1, 0, 70), V(0, 0, 80)}
local muestras, largo = {}, {}
do
	local function cr(p0, p1, p2, p3, u) return 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u * u * u) end
	local acc, prev = 0, nil
	for i = 1, #PTS - 1 do
		local p0, p1, p2, p3 = PTS[math.max(i - 1, 1)], PTS[i], PTS[i + 1], PTS[math.min(i + 2, #PTS)]
		for j = 0, 39 do
			local p = cr(p0, p1, p2, p3, j / 40)
			if prev then acc = acc + (p - prev).Magnitude end
			table.insert(muestras, p) table.insert(largo, acc) prev = p
		end
	end
end
local function enCamino(s)
	s = math.clamp(s, 0, largo[#largo])
	local lo, hi = 1, #largo
	while hi - lo > 1 do local mid = (lo + hi) // 2 if largo[mid] <= s then lo = mid else hi = mid end end
	local k = (s - largo[lo]) / math.max(largo[hi] - largo[lo], 0.001)
	local p = muestras[lo]:Lerp(muestras[hi], k)
	local d = (muestras[hi] - muestras[lo]) * V(1, 0, 1)
	if d.Magnitude < 0.01 then d = V(0, 0, 1) end
	return p, d.Unit
end
local S_STOP = 0
do local best = 1e9 for i, p in ipairs(muestras) do local dd = (p - PTS[3]).Magnitude if dd < best then best = dd S_STOP = largo[i] end end end
local S_END = 0
do local best = 1e9 for i, p in ipairs(muestras) do local dd = (p - PTS[9]).Magnitude if dd < best then best = dd S_END = largo[i] end end end
local TOW = 7.5
local function sMoto(t)
	if t < 29.6 then return 0 end
	if t < 31.2 then local k = (t - 29.6) / 1.6 return S_STOP * (1 - (1 - k) ^ 2) end
	if t < 33.6 then return S_STOP end
	if t < 39.6 then local k = (t - 33.6) / 6.0 return S_STOP + (S_END - S_STOP) * (k < 0.85 and (k / 0.85) * 0.93 or 0.93 + 0.07 * (1 - (1 - (k - 0.85) / 0.15) ^ 2)) end
	return S_END
end
local function cfMoto(t)
	if t < 29.0 then return CFrame.new(44, -80, -35) end
	local p, d = enCamino(sMoto(t))
	local y = flota(t, 0, 0, 0.1)
	local ride = t >= 33.6 and t < 39.6
	local tilt = ride and math.rad(6) * math.sin(t * 3) or 0
	return CFrame.lookAt(V(p.X, y, p.Z), V(p.X, y, p.Z) + d) * CFrame.Angles(ride and math.rad(-4) or 0, 0, tilt)
end
local function cfDona(t)
	if t < 29.0 then return CFrame.new(52, -80, -35) end
	local s = sMoto(t) - TOW
	local p, d = enCamino(s)
	if s < 0 then p = PTS[1] + V(-s, 0, 0) d = V(-1, 0, 0) end
	local y = flota(t, 0, 1, 0.12)
	if t >= 33.6 and t < 39.4 then y = y + math.abs(math.sin((t - 33.6) * 6)) * 1.3 end
	return CFrame.lookAt(V(p.X, y, p.Z), V(p.X, y, p.Z) + d)
end

-- ===== funciones de posición (pies) =====
local F = {}
local function nadar(base, mira, t, fase) return fijo(V(base.X, nivel(t) - 3.6 + 0.1 * math.sin(t * 2.4 + (fase or 0)), base.Z), mira) end
local roto = false
F.Max = function(t)
	if t < 4.4 then
		-- en la puerta; al final el agua le llega al casco (se queda de pie)
		return fijo(M0, F1)
	elseif t < 6.2 then return fijo(M0 + V(0, 0.35 + 0.1 * math.sin(t * 3), 0), F1)
	elseif t < 15.6 then return fijo(BUZ_TOP, F1)
	elseif t < 16.4 then
		local cf = arcoAt(BUZ_TOP, B - F1 * 3.2 + V(0, W - 3.6, 0), 1.2, 15.6, 0.8, F1, t)
		return cf * CFrame.Angles(math.rad(-80) * math.clamp((t - 15.6) / 0.6, 0, 1), 0, 0)
	elseif t < 18.8 then return nadar(B - F1 * 3.2, F1, t)
	elseif t < 21.6 then return nadar(MIRON, (AGUA_N - MIRON) * V(1, 0, 1), t)
	elseif t < 23.6 then return fijo(TECHO_M, V(0, 0, 1))
	else
		local cf, k = arcoAt(TECHO_M, AGUA_M + V(0, W - 2, 0), 3, 23.6, 1.0, V(0, 0, 1), t)
		return cf * CFrame.Angles(-k * math.pi * 2.2, 0, 0)
	end
end
local function fMax2(t)
	if t < 32.9 then return nadar(AGUA_M, V(0, 0, 1), t) end
	local dcf = cfDona(t)
	if t < 33.5 then
		local k = (t - 32.9) / 0.6
		local p0 = V(AGUA_M.X, W - 3.6, AGUA_M.Z)
		local p1 = dcf.Position + V(0, 0.2, 0)
		local p = p0:Lerp(p1, k) + V(0, 4 * 5 * k * (1 - k), 0)
		return CFrame.lookAt(p, p + dcf.LookVector)
	end
	if t < 46.2 then return CFrame.lookAt(dcf.Position + V(0, 0.2, 0), dcf.Position + V(0, 0.2, 0) + dcf.LookVector) end
	if t < 46.7 then local k = (t - 46.2) / 0.5 local p0 = dcf.Position + V(0, 0.2, 0) local p1 = FINAL + V(1.5, 0, -3.5) local p = p0:Lerp(p1, k) + V(0, 4 * 1.5 * k * (1 - k), 0) return CFrame.lookAt(p, p + V(0, 0, -1)) end
	return fijo(FINAL + V(1.5, 0, -3.5), V(0, 0, -1))
end
local function sentado(base, mira, o) return fijo(base - V(0, o.r6 and 1.9 or 1.75, 0), mira) end
F.Vecino1 = function(t)
	local cf = sofa1:GetPivot()
	return sentado(cf.Position + V(0, 2.1, 0.2), V(0, 0, 1), act.Vecino1)
end
F.Vecino2 = function(t)
	local cf = sofa2:GetPivot()
	return sentado(cf.Position + V(0, 2.1, 0.2), -cf.LookVector, act.Vecino2)
end
F.Panadera = function(t)
	local cf = kayak:GetPivot()
	return sentado(cf.Position + V(0, 1.1, 0.4), cf.LookVector, act.Panadera)
end
F.Cartero = function(t)
	local cf = moto:GetPivot()
	local mira = cf.LookVector
	if t >= 39.9 and t < 43.0 then mira = (cf * CFrame.Angles(0, math.rad(150), 0)).LookVector end
	return CFrame.lookAt(cf.Position + V(0, 1.5 - (act.Cartero.r6 and 1.9 or 1.75), 0) + cf.LookVector * -0.8, cf.Position + V(0, 1.5 - (act.Cartero.r6 and 1.9 or 1.75), 0) + cf.LookVector * -0.8 + mira)
end
F.NinoTecho = function(t)
	if t < 19.0 then return fijo(TECHO_N, V(0, 0, 1)) end
	if t < 20.0 then
		local cf, k = arcoAt(TECHO_N, AGUA_N + V(0, W - 2.5, 0), 4, 19.0, 1.0, V(0, 0, 1), t)
		return cf * CFrame.Angles(-k * math.pi * 1.5, 0, 0)
	end
	return nadar(AGUA_N, (MIRON - AGUA_N) * V(1, 0, 1), t, 1.3)
end
local function juez(i)
	return function(t)
		local cf = balsa:GetPivot()
		local p = (cf * CFrame.new((i - 2) * 3, 0.6, 0)).Position
		return fijo(p, (AGUA_M - BALSA) * V(1, 0, 1))
	end
end
F.Vecino3 = juez(1) F.Vecino4 = juez(2) F.Vecino5 = juez(3)
for n, o in pairs(act) do o.f = F[n] end

-- ===== props por cuadro =====
local piezas = nil
local casco = nil
local salaVis = true
local function props(t)
	local l = nivel(t)
	local vis = t >= 5.6 and t < 12.6
	if vis ~= salaVis then salaVis = vis sala:PivotTo(sala:GetPivot() + V(0, vis and 400 or -400, 0)) end
	local ROOM = ROOM + (vis and V() or V(0, -400, 0))
	agua.CFrame = CFrame.new(0, l - 20, 0)
	agua.Transparency = l < -1 and 1 or 0.32
	-- sala
	local ys = flota(t, 0, 0.5, 0.15)
	sofa1:PivotTo(CFrame.new(ROOM + V(0, ys - 0.9, -4)) * CFrame.Angles(math.rad(2) * math.sin(t * 1.3), 0, math.rad(3) * math.sin(t * 1.7)))
	tele1:PivotTo(CFrame.new(ROOM + V(6.5, flota(t, 0, 2, 0.2) - 0.6, -1)) * CFrame.Angles(0, math.rad(-125), math.rad(6) * math.sin(t * 1.1)))
	local vh = act.Vecino1 and act.Vecino1.m:FindFirstChild("RightHand") or (act.Vecino1 and act.Vecino1.m:FindFirstChild("Right Arm"))
	if vh then palomitas:PivotTo(CFrame.new(vh.Position + V(0.3, 0.2, 0.4))) end
	local kp = math.clamp((t - 9.8) / 2.4, 0, 1)
	pez:PivotTo(CFrame.new(ROOM.X - 9 + kp * 18, ROOM.Y + 4.0 + 0.25 * math.sin(t * 5), ROOM.Z - 12.2) * CFrame.Angles(0, math.rad(8) * math.sin(t * 9), 0))
	-- paraguas
	local mh = act.Max and act.Max.m:FindFirstChild("Head")
	if t < 4.4 then
		if mh then paraguas:PivotTo(CFrame.new(mh.Position + V(0, 2.2, 0) + F1 * 0.4)) end
	else
		local u = t - 4.4
		paraguas:PivotTo(CFrame.new(M0 + F1 * (1 + u * 1.6) + R1 * (u * 1.2) + V(0, l + 0.2 + 0.1 * math.sin(t * 3), 0)) * CFrame.Angles(math.rad(160), u * 0.8, math.rad(10)))
	end
	-- kayak
	local kcf
	if t < 30 then
		local s = (t - 15.4) * 7.5
		local p = B + F1 * 5.5 + R1 * s
		kcf = CFrame.lookAt(V(p.X, flota(t, 0, 0.3, 0.1), p.Z), V(p.X, flota(t, 0, 0.3, 0.1), p.Z) + R1)
	else
		kcf = CFrame.lookAt(V(KAYAK2.X, flota(t, 0, 0.3, 0.1), KAYAK2.Z), V(KAYAK2.X, flota(t, 0, 0.3, 0.1), KAYAK2.Z) + V(0, 0, -1))
	end
	kayak:PivotTo(kcf)
	local ang = math.sin(t * 4) * 0.5
	local rcf = kcf * CFrame.new(0, 2.4, 0.8) * CFrame.Angles(0, 0, ang)
	remo.CFrame = rcf * CFrame.Angles(0, math.pi / 2, 0)
	remo1.CFrame = rcf * CFrame.new(-3.5, 0, 0)
	remo2.CFrame = rcf * CFrame.new(3.5, 0, 0)
	-- balsa, cartones y pato
	balsa:PivotTo(CFrame.new(BALSA.X, flota(t, 0, 0.8, 0.1), BALSA.Z) * CFrame.lookAt(V(), (AGUA_M - BALSA) * V(1, 0, 1)) * CFrame.Angles(math.rad(2) * math.sin(t * 1.5), 0, 0))
	for i, m in ipairs({carton1, carton2, pato}) do
		local j = act["Vecino" .. (i + 2)]
		local h = j and j.m:FindFirstChild("Head")
		local arriba = t >= 27.9 + (i - 1) * 0.25 and t < 30
		if h and arriba then
			local mira = (AGUA_M - BALSA) * V(1, 0, 1)
			m:PivotTo(CFrame.lookAt(h.Position + V(0, 2.4, 0) + mira.Unit * 0.6, h.Position + V(0, 2.4, 0) + mira.Unit * 2))
		else m:PivotTo(CFrame.new(0, -60, 0)) end
	end
	-- moto, dona y cuerda
	local mcf = cfMoto(t)
	moto:PivotTo(mcf)
	local dcf = cfDona(t)
	dona:PivotTo(dcf)
	local a = (mcf * CFrame.new(0, 0.6, -3.3)).Position
	local b = dcf.Position + (a - dcf.Position).Unit * 2.4
	local dist = (a - b).Magnitude
	cuerda.Size = V(0.15, 0.15, math.max(dist, 0.1))
	cuerda.CFrame = CFrame.lookAt((a + b) / 2, b)
	-- sofá de afuera, tele, tina y perro
	sofa2:PivotTo(CFrame.new(SOFA2.X, flota(t, 0, 2.3, 0.15) - 0.9, SOFA2.Z) * CFrame.Angles(0, math.rad(70), math.rad(3) * math.sin(t * 1.4)))
	tele2:PivotTo(CFrame.new(SOFA2.X + 4.5, flota(t, 0, 3.1, 0.2) - 0.6, SOFA2.Z + 4) * CFrame.Angles(0, math.rad(200), math.rad(5) * math.sin(t)))
	pant2.Color = (t > 44.2) and C3(120, 230, 255) or C3(90, 200, 255)
	local tcf = CFrame.new(TINA.X, flota(t, 0, 4, 0.15) - 0.3, TINA.Z) * CFrame.Angles(0, math.rad(-100 + 8 * math.sin(t * 0.7)), math.rad(3) * math.sin(t * 1.9))
	tina:PivotTo(tcf)
	perro:PivotTo(tcf * CFrame.new(0, 0.3 + 0.12 * math.abs(math.sin(t * 6)), 0))
	cola.CFrame = tcf * CFrame.new(-1.1, 3.0, 0) * CFrame.Angles(math.rad(35) * math.sin(t * 14), 0, 0)
	-- galleta
	local mano = act.Max and (act.Max.m:FindFirstChild("Right Arm"))
	local ch = act.Cartero and act.Cartero.m:FindFirstChild("RightHand")
	if t >= 40.9 and t < 41.9 and mano then galleta:PivotTo(mano.CFrame * CFrame.new(0, -1.3, -0.4))
	elseif t >= 41.9 and t < 42.5 and mano and ch then local k = (t - 41.9) / 0.6 galleta:PivotTo(CFrame.new(mano.Position:Lerp(ch.Position, k) + V(0, 3 * k * (1 - k) * 4, 0)) * CFrame.Angles(0, t * 8, 0))
	elseif t >= 42.5 and t < 44 and ch then galleta:PivotTo(ch.CFrame * CFrame.new(0, -0.3, -0.3))
	else galleta:PivotTo(CFrame.new(0, -60, 0)) end
	-- anillo
	local ka = (t - 26.2) / 0.7
	if ka >= 0 and ka <= 1 then anillo.Transparency = 0.2 + 0.8 * ka local s = 2 + ka * 9 anillo.Size = V(0.3, s, s) anillo.CFrame = CFrame.new(V(AGUA_M.X, W + 0.3, AGUA_M.Z)) * CFrame.Angles(0, 0, math.pi / 2)
	else anillo.Transparency = 1 end
	-- piezas de Max flotando
	if piezas then
		local u1 = math.clamp((t - 24.6) / 0.8, 0, 1) u1 = 1 - (1 - u1) ^ 2
		local u2 = suave((t - 25.4) / 0.75)
		for i, q in ipairs(piezas) do
			if q.p.Parent then
				local r = q.r * u1 * (1 - u2)
				local pos = V(AGUA_M.X, W + 0.25 + 0.15 * math.sin(t * 5 + i), AGUA_M.Z) + q.d * r + V(0, (1 - u1) * q.y0, 0)
				q.p.CFrame = CFrame.new(pos) * q.rot * CFrame.Angles(0, t * q.w, 0)
			end
		end
	end
	-- casco volando en el paseo
	if casco and act.Max then
		local hd = act.Max.m:FindFirstChild("Head")
		if hd then
			local u = math.clamp((t - 35.3) / 1.2, 0, 1)
			local lift = 4 * 5 * u * (1 - u)
			local wig = (t >= 46.3 and t < 47.0) and math.rad(18) * math.sin((t - 46.3) * 40) or 0
			for _, q in ipairs(casco) do q.p.CFrame = (hd.CFrame + V(0, lift, 0)) * CFrame.Angles(0, u * math.pi * 4, wig) * q.rel end
		end
	end
end

-- ===== eventos =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
local function soltarCasco()
	local m = act.Max.m local hd = m:FindFirstChild("Head")
	casco = {}
	for _, n in ipairs({"CascoCupula", "CascoAla", "CascoVisera", "Stud"}) do
		local p = m:FindFirstChild(n)
		if p and hd then
			for _, w in ipairs(p:GetChildren()) do if w:IsA("JointInstance") or w:IsA("WeldConstraint") then w:Destroy() end end
			for _, w in ipairs(m:GetDescendants()) do if (w:IsA("WeldConstraint") or w:IsA("JointInstance")) and (w.Part0 == p or w.Part1 == p) then w:Destroy() end end
			p.Anchored = true
			table.insert(casco, {p = p, rel = hd.CFrame:Inverse() * p.CFrame})
		end
	end
end
ev(-99, function()
	anim("Max", "idle") cara("Max", "feliz")
	anim("Vecino1", "sit") cara("Vecino1", "feliz") anim("Vecino2", "sit") cara("Vecino2", "feliz")
	anim("Panadera", "sit") cara("Panadera", "decidido") anim("Cartero", "sit") cara("Cartero", "feliz")
	anim("NinoTecho", "idle") cara("NinoTecho", "feliz")
	for i = 3, 5 do anim("Vecino" .. i, "idle") cara("Vecino" .. i, "normal") end
end)
ev(0.9, function() anim("Max", "point", false) end)
ev(2.2, function() anim("Max", "idle") cara("Max", "sorpresa") end)
ev(3.7, function() cara("Max", "preocupado") end)
ev(4.6, function() cara("Max", "sospecha") end)
ev(6.2, function() anim("Vecino1", "sit") cara("Vecino1", "feliz") end)
ev(8.4, function() cara("Vecino1", "feliz") end)
ev(10.5, function() anim("Vecino1", "wave") cara("Vecino1", "sorpresa") end)
ev(11.0, function() cara("Vecino1", "feliz") end)
ev(12.0, function() anim("Max", "idle") cara("Max", "feliz") anim("Panadera", "sit") end)
ev(13.6, function() anim("Panadera", "point") end)
ev(15.0, function() anim("Panadera", "sit") end)
ev(15.4, function() cara("Max", "sorpresa") end)
ev(15.6, function() anim("Max", "fall") cara("Max", "miedo") end)
ev(16.35, function() splash(B - F1 * 3.2 + V(0, W, 0), 60, 1.1) end)
ev(16.6, function() anim("Max", "swim") cara("Max", "sorpresa") end)
ev(17.3, function() cara("Max", "feliz") anim("Max", "cheer", false) local h = act.Max.m.Head splash(h.Position + F1 * 0.8 + V(0, 0.2, 0), 18, 0.45) end)
ev(18.8, function() anim("Max", "swim") cara("Max", "feliz") anim("NinoTecho", "cheer", false) end)
ev(19.0, function() anim("NinoTecho", "jump") cara("NinoTecho", "decidido") end)
ev(19.95, function() splash(AGUA_N + V(0, W, 0), 110, 1.6) anim("NinoTecho", "swim") cara("NinoTecho", "feliz") end)
ev(20.6, function() splash(act.Max.m.Head.Position + V(0, 1.5, 0), 40, 0.7) cara("Max", "sorpresa") end)
ev(21.3, function() cara("Max", "sospecha") end)
ev(21.6, function() anim("Max", "point", false) cara("Max", "decidido") anim("NinoTecho", "laugh") end)
ev(22.8, function() anim("Max", "cheer", false) end)
ev(23.6, function() anim("Max", "jump") cara("Max", "feliz") end)
ev(24.55, function()
	local o = act.Max o.f = nil
	splash(AGUA_M + V(0, W, 0), 80, 1.3)
	for _, d in ipairs(o.m:GetDescendants()) do if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end end
	piezas = {}
	for _, d in ipairs(o.m:GetDescendants()) do if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 1 then
		d.Anchored = true
		local a = rng:NextNumber(0, math.pi * 2)
		table.insert(piezas, {p = d, d = V(math.cos(a), 0, math.sin(a)), r = rng:NextNumber(2.5, 5.5), y0 = rng:NextNumber(2, 5), w = rng:NextNumber(-2, 2), rot = CFrame.Angles(rng:NextNumber(-1, 1), rng:NextNumber(0, 6), rng:NextNumber(-1, 1))})
	end end
end)
ev(26.15, function()
	piezas = nil
	act.Max.m:Destroy() act.Max = nil
	local o = preparar("Max") o.f = fMax2
	anim("Max", "swim") cara("Max", "feliz")
end)
ev(26.5, function() anim("Max", "cheer", false) end)
ev(27.8, function() anim("Max", "swim") cara("Max", "sospecha") for i = 3, 5 do anim("Vecino" .. i, "cheer") cara("Vecino" .. i, "feliz") end end)
ev(28.8, function() cara("Max", "sorpresa") anim("Vecino5", "laugh") end)
ev(29.6, function() cara("Max", "feliz") anim("Cartero", "sit") end)
ev(30.6, function() anim("Cartero", "wave", false) cara("Cartero", "feliz") end)
ev(31.8, function() anim("Cartero", "sit") end)
ev(32.0, function() anim("Max", "point", false) cara("Max", "decidido") end)
ev(32.9, function() anim("Max", "jump") end)
ev(33.5, function() anim("Max", "sit") cara("Max", "feliz") end)
ev(35.25, function() soltarCasco() cara("Max", "sorpresa") end)
ev(36.5, function() cara("Max", "feliz") end)
ev(36.6, function() anim("Panadera", "wave") cara("Panadera", "feliz") end)
ev(37.4, function() anim("Vecino2", "wave") end)
ev(39.6, function() anim("Cartero", "sit") cara("Cartero", "feliz") end)
ev(39.9, function() anim("Cartero", "point", false) end)
ev(40.9, function() anim("Max", "point", false) cara("Max", "decidido") end)
ev(42.0, function() anim("Max", "sit") cara("Max", "feliz") anim("Cartero", "laugh") end)
ev(43.0, function() cara("Max", "sorpresa") anim("Cartero", "sit") end)
ev(44.3, function() cara("Max", "feliz") cara("Vecino2", "sorpresa") end)
ev(46.2, function() anim("Max", "jump", false) end)
ev(46.7, function() anim("Max", "idle") cara("Max", "feliz") end)
ev(47.2, function() anim("Max", "cheer", false) end)
ev(48.2, function() anim("Max", "point", false) cara("Max", "feliz") end)
ev(50.9, function() anim("Max", "idle") cara("Max", "sospecha") end)
ev(52.0, function() anim("Max", "wave") cara("Max", "feliz") end)
table.sort(eventos, function(a, b) return a.t < b.t end)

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
	local ok, err = pcall(props, t)
	if not ok then warn("props: " .. tostring(err)) end
	for n, o in pairs(act) do
		if o.f and o.hrp.Parent and o.hrp.Anchored then o.hrp.CFrame = o.f(t) + V(0, o.alt, 0) end
	end
	tormenta(kTorm(t), relampago(t))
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
		workspace:SetAttribute("T0Ep02", T0)
		print("READY T0 fijado")
	end
end)
