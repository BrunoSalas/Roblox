-- Constructor del Ep. 1: pegar en la Barra de comandos de Roblox Studio (Ver > Barra de comandos) y pulsar Enter.
local ws = workspace
local viejo = ws:FindFirstChild("Ep01") if viejo then viejo:Destroy() end
local raiz = Instance.new("Folder") raiz.Name = "Ep01" raiz.Parent = ws
local function pieza(nombre, tam, cf, color, mat, padre)
	local p = Instance.new("Part")
	p.Name = nombre p.Size = tam p.CFrame = cf p.Anchored = true
	p.Color = color p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = padre or raiz
	return p
end
-- Suelo gris acotado para que exista el vacío del obby
local base = ws:FindFirstChild("Baseplate")
if base then base.Size = Vector3.new(100, 16, 100) base.CFrame = CFrame.new(0, -8, 0) base.Color = Color3.fromRGB(163, 162, 165) end
local spawn = ws:FindFirstChildWhichIsA("SpawnLocation", true)
if spawn then spawn.CFrame = CFrame.new(0, 0.5, 0) spawn.Size = Vector3.new(12, 1, 12) spawn.Transparency = 0 end
-- Ladrillo rojo de neón
pieza("LadrilloRojo", Vector3.new(4, 2, 4), CFrame.new(20, 1, 0), Color3.fromRGB(255, 30, 30), Enum.Material.Neon)
-- Obby sobre el vacío
for i, x in ipairs({58, 66, 74, 82, 90, 98}) do
	pieza("Plataforma" .. i, Vector3.new(6, 1, 6), CFrame.new(x, 2 * i - 0.5, 0), Color3.fromRGB(120, 120, 125))
end
-- Checkpoint con bandera sobre la plataforma 4
local bandera = Instance.new("Model") bandera.Name = "Bandera" bandera.Parent = raiz
pieza("Base", Vector3.new(4, 0.4, 4), CFrame.new(82, 8.2, 0), Color3.fromRGB(60, 60, 65), nil, bandera)
pieza("Mastil", Vector3.new(0.4, 6, 0.4), CFrame.new(83.5, 11, -2), Color3.fromRGB(240, 240, 240), nil, bandera)
pieza("Tela", Vector3.new(0.2, 1.8, 2.6), CFrame.new(83.5, 13, -0.7), Color3.fromRGB(235, 235, 235), nil, bandera)
-- Cima del obby
pieza("Cima", Vector3.new(14, 2, 14), CFrame.new(112, 13, 0), Color3.fromRGB(120, 120, 125))
-- Mundo enorme de juegos (a lo lejos)
local ciudad = Instance.new("Folder") ciudad.Name = "MundoEnorme" ciudad.Parent = raiz
local colores = {Color3.fromRGB(255,77,109), Color3.fromRGB(255,214,10), Color3.fromRGB(58,134,255), Color3.fromRGB(6,214,160), Color3.fromRGB(255,159,28), Color3.fromRGB(199,125,255)}
local r = Random.new(7)
for i = 1, 70 do
	local w, h = r:NextInteger(8, 22), r:NextInteger(14, 90)
	local x, z = r:NextInteger(150, 300), r:NextInteger(-120, 120)
	pieza("Edificio", Vector3.new(w, h, w), CFrame.new(x, h / 2 - 10, z), colores[(i % #colores) + 1], nil, ciudad)
end
for i = 1, 25 do
	local x, y, z = r:NextInteger(140, 280), r:NextInteger(20, 70), r:NextInteger(-100, 100)
	pieza("Flotante", Vector3.new(6, 1.5, 6), CFrame.new(x, y, z), colores[(i % #colores) + 1], Enum.Material.Neon, ciudad)
end
local esfera = pieza("Esfera", Vector3.new(30, 30, 30), CFrame.new(220, 60, -40), Color3.fromRGB(255, 214, 10), nil, ciudad)
esfera.Shape = Enum.PartType.Ball
pieza("SueloCiudad", Vector3.new(220, 2, 300), CFrame.new(230, -11, 0), Color3.fromRGB(90, 200, 110), Enum.Material.Grass, ciudad)
-- Luz
game:GetService("Lighting").ClockTime = 14
-- Scripts
local sss = game:GetService("ServerScriptService")
local sps = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
for _, n in ipairs({"DirectorEp01"}) do local o = sss:FindFirstChild(n) if o then o:Destroy() end end
for _, n in ipairs({"CamaraEp01"}) do local o = sps:FindFirstChild(n) if o then o:Destroy() end end
local d = Instance.new("Script") d.Name = "DirectorEp01" d.Source = [==[-- Director del Ep. 1 "Día 1 en Roblox" (Script en ServerScriptService)
-- Mueve al personaje toma por toma siguiendo guion.json. Tiempos en segundos desde T0.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ep = workspace:WaitForChild("Ep01")
Players.CharacterAutoLoads = false
Lighting.ClockTime = 14

local T0 = 0
local function ahora() return workspace:GetServerTimeNow() - T0 end
local function esperar(t) while ahora() < t do RunService.Heartbeat:Wait() end end

local plr = Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
local c, hrp, hum
local pistas = {}

local function alt()
	if hum.RigType == Enum.HumanoidRigType.R15 then return hum.HipHeight + hrp.Size.Y / 2 end
	return 3
end
local function suelo(x, y, z) return Vector3.new(x, y + alt(), z) end

local function cargar(x, ySuelo, z, mirar)
	pistas = {}
	plr:LoadCharacter()
	c = plr.Character
	hrp = c:WaitForChild("HumanoidRootPart")
	hum = c:WaitForChild("Humanoid")
	hum.RequiresNeck = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	hrp.Anchored = true
	local p = suelo(x, ySuelo, z)
	hrp.CFrame = CFrame.lookAt(p, p + mirar)
end

local function anim(nombre)
	for _, p in ipairs(pistas) do p:Stop(0.15) end
	pistas = {}
	if not nombre or not c then return end
	local a = c:FindFirstChild("Animate")
	local carpeta = a and a:FindFirstChild(nombre)
	local obj = carpeta and carpeta:FindFirstChildWhichIsA("Animation")
	if obj then
		local animador = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
		local pista = animador:LoadAnimation(obj)
		pista.Priority = Enum.AnimationPriority.Action
		pista.Looped = (nombre == "walk")
		pista:Play(0.15)
		table.insert(pistas, pista)
	end
end

local function mover(destino, dur)
	local tw = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = destino })
	tw:Play()
	return tw
end

local function arco(desde, hasta, altura, dur, mirar)
	local t0 = os.clock()
	while true do
		local k = math.min((os.clock() - t0) / dur, 1)
		local p = desde:Lerp(hasta, k) + Vector3.new(0, 4 * altura * k * (1 - k), 0)
		hrp.CFrame = CFrame.lookAt(p, p + mirar)
		if k >= 1 then break end
		RunService.Heartbeat:Wait()
	end
end

local function desarmar()
	anim(nil)
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("Motor6D") or d:IsA("Weld") or d:IsA("WeldConstraint") then d:Destroy() end
	end
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = true
			d.AssemblyLinearVelocity = Vector3.new(math.random(-14, 14), math.random(12, 24), math.random(-14, 14))
			d.AssemblyAngularVelocity = Vector3.new(math.random(-8, 8), math.random(-8, 8), math.random(-8, 8))
		end
	end
end

local X = Vector3.new(1, 0, 0)
local Z = Vector3.new(0, 0, 1)
local tela = ep.Bandera.Tela
tela.Color = Color3.fromRGB(235, 235, 235)
tela.Material = Enum.Material.SmoothPlastic

-- Arranque: 3 s de margen (la cámara muestra un cuadro verde de sincronía)
cargar(0, 45, 0, Z)
T0 = workspace:GetServerTimeNow() + 3
workspace:SetAttribute("T0", T0)
esperar(0)

-- Toma 1 (0-3): cae del cielo y aterriza tirado
anim("fall")
do
	local a, b, t0 = hrp.Position, Vector3.new(0, 1.2, 0), os.clock()
	while true do
		local k = math.min((os.clock() - t0) / 2.0, 1)
		hrp.CFrame = CFrame.new(a:Lerp(b, k * k)) * CFrame.Angles(0, k * 6 * math.pi, 0)
		if k >= 1 then break end
		RunService.Heartbeat:Wait()
	end
end
anim(nil)
hrp.CFrame = CFrame.new(0, 1.2, 0) * CFrame.Angles(math.rad(-90), 0, 0)

-- Toma 2 (3-5.5): se levanta
esperar(3.1)
mover(CFrame.lookAt(suelo(0, 1, 0), suelo(0, 1, 0) + Z), 0.45)

-- Toma 3 (5.5-8): mira alrededor
esperar(5.6)
do
	local p, t0 = suelo(0, 1, 0), os.clock()
	while true do
		local k = math.min((os.clock() - t0) / 2.2, 1)
		hrp.CFrame = CFrame.new(p) * CFrame.Angles(0, k * 2 * math.pi, 0)
		if k >= 1 then break end
		RunService.Heartbeat:Wait()
	end
end

-- Toma 4 (8-13): salto altísimo
esperar(8.8)
anim("jump")
arco(suelo(0, 1, 0), suelo(0, 1, 0), 22, 2.6, Z)
anim(nil)

-- Toma 5 (13-19): camina al ladrillo rojo y lo toca
esperar(13.3)
anim("walk")
mover(CFrame.lookAt(suelo(16.8, 0, 0), suelo(16.8, 0, 0) + X), 4.0).Completed:Wait()
anim(nil)
esperar(18.2)
mover(CFrame.lookAt(suelo(17.5, 0, 0), suelo(17.5, 0, 0) + X), 0.4)

-- Toma 6 (19-22.5): se desarma y reaparece
esperar(19.3)
desarmar()
esperar(20.0)
cargar(0, 1, 0, Z)
esperar(20.8)
anim("cheer")

-- Toma 7 (22.5-25.5): lo toca con la llave "por si acaso"
esperar(22.5)
cargar(14.6, 0, 0, X)
anim("walk")
mover(CFrame.lookAt(suelo(16.6, 0, 0), suelo(16.6, 0, 0) + X), 1.1).Completed:Wait()
anim(nil)
esperar(24.0)
mover(CFrame.lookAt(suelo(17.5, 0, 0), suelo(17.5, 0, 0) + X), 0.3)
esperar(24.4)
desarmar()

-- Toma 8 (25.5-32.5): plataformas y caída al vacío
esperar(25.5)
cargar(47, 0, 0, X)
for i, px in ipairs({ 58, 66, 74 }) do
	esperar(25.9 + (i - 1))
	anim("jump")
	arco(hrp.Position, suelo(px, 2 * i, 0), 4, 0.8, X)
	anim(nil)
end
esperar(29.0)
anim("fall")
arco(hrp.Position, Vector3.new(80, -50, 0), 4, 3.4, X)

-- Toma 9 (32.5-37.5): reaparece cansado y ve la bandera
esperar(32.5)
cargar(0, 1, 0, X)

-- Toma 10 (37.5-44.5): llega a la bandera, cae y reaparece en ella
esperar(37.5)
cargar(74, 6, 0, X)
esperar(38.0)
anim("jump")
arco(hrp.Position, suelo(81, 8, 0), 4, 0.9, X)
anim(nil)
esperar(39.0)
mover(CFrame.lookAt(suelo(82.6, 8, 0), suelo(82.6, 8, 0) + X), 0.5)
esperar(39.6)
tela.Color = Color3.fromRGB(40, 230, 90)
tela.Material = Enum.Material.Neon
esperar(40.3)
anim("fall")
arco(hrp.Position, Vector3.new(87, -40, 0), 3, 1.6, X)
esperar(42.0)
cargar(81.5, 8, 0, X)
esperar(42.5)
anim("cheer")

-- Toma 11 (44.5-50.5): la cima y el mundo enorme
esperar(44.5)
cargar(110, 14, 0, X)
TweenService:Create(Lighting, TweenInfo.new(4), { ClockTime = 17.3 }):Play()
esperar(47.0)
do
	local p = hrp.Position
	mover(CFrame.lookAt(p, p - X), 0.5)
end
esperar(47.6)
anim("cheer")
]==] d.Parent = sss
local cm = Instance.new("LocalScript") cm.Name = "CamaraEp01" cm.Source = [==[-- Cámara del Ep. 1 (LocalScript en StarterPlayerScripts)
-- Un plano por toma. Muestra un cuadro verde antes de empezar (marca de sincronía),
-- negro en el corte del respawn y magenta al terminar.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)

local gui = Instance.new("ScreenGui")
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame")
tapa.Size = UDim2.fromScale(1, 1)
tapa.BorderSizePixel = 0
tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
tapa.Parent = gui

local T0
repeat T0 = workspace:GetAttribute("T0") task.wait() until T0

cam.CameraType = Enum.CameraType.Scriptable
local ultimo = Vector3.new(0, 45, 0)
local function lerp(a, b, k) return a + (b - a) * k end
local function clamp(k) return math.max(0, math.min(1, k)) end
local LADRILLO = Vector3.new(20, 1, 0)
local BANDERA = Vector3.new(83.5, 11, -2)

RunService:BindToRenderStep("DirectorCamara", Enum.RenderPriority.Camera.Value + 1, function()
	local t = workspace:GetServerTimeNow() - T0
	local ch = plr.Character
	local h = ch and ch:FindFirstChild("HumanoidRootPart")
	if h and h.Parent and h:IsDescendantOf(workspace) then ultimo = h.Position end
	local p = ultimo
	local pos, mira, fov = Vector3.new(7, 2, 10), p, 60

	if t < 0 then
		tapa.Visible = true
		tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif t >= 20.0 and t < 20.5 then
		tapa.Visible = true
		tapa.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	elseif t >= 55 then
		tapa.Visible = true
		tapa.BackgroundColor3 = Color3.fromRGB(255, 0, 255)
	else
		tapa.Visible = false
	end

	if t < 3 then -- 1: desde abajo, mirando la caída
		pos, mira, fov = Vector3.new(7, 2, 10), p + Vector3.new(0, 1, 0), 60
	elseif t < 5.5 then -- 2: primer plano
		pos, mira, fov = p + Vector3.new(2.5, 0.3, 4), p + Vector3.new(0, -1.2, 0), 50
	elseif t < 8 then -- 3: general alto
		pos, mira, fov = p + Vector3.new(0, 26, 22), p, 55
	elseif t < 13 then -- 4: bajo, sigue el salto
		pos, mira, fov = Vector3.new(6, 1.5, 9), p + Vector3.new(0, 1, 0), 70
	elseif t < 19 then -- 5: general que se acerca al ladrillo
		local k = clamp((t - 13) / 6)
		pos = Vector3.new(lerp(4, 13, k), lerp(10, 5, k), lerp(28, 14, k))
		mira, fov = (p + LADRILLO) / 2, 55
	elseif t < 22.5 then -- 6: primer plano del desarme, luego el spawn
		if t < 20 then
			pos, mira, fov = Vector3.new(19, 4, 8), Vector3.new(19, 2, 0), 55
		else
			pos, mira, fov = p + Vector3.new(0, 1.5, 8), p + Vector3.new(0, 1, 0), 50
		end
	elseif t < 25.5 then -- 7: medio
		pos, mira, fov = Vector3.new(16, 4, 10), Vector3.new(17, 2.5, 0), 55
	elseif t < 32.5 then -- 8: lateral siguiendo los saltos
		pos, mira, fov = Vector3.new(p.X, math.max(p.Y, 2) + 4, 24), p, 60
	elseif t < 37.5 then -- 9: medio y giro hacia la bandera
		local k = clamp((t - 34.5) / 2)
		pos = p + Vector3.new(6, 2, 5)
		mira, fov = (p + Vector3.new(0, 1, 0)):Lerp(BANDERA, k), lerp(50, 35, k)
	elseif t < 44.5 then -- 10: seguimiento
		pos, mira, fov = Vector3.new(p.X - 4, math.max(p.Y, 4) + 4, 16), p, 60
	elseif t < 50.5 then -- 11: general abierto que sube
		local k = clamp((t - 44.5) / 6)
		pos = Vector3.new(lerp(97, 96, k), lerp(17, 25, k), lerp(9, 15, k))
		mira, fov = p + Vector3.new(0, 2, 0), lerp(55, 65, k)
	else -- 12: cielo (igual que el inicio, para el loop)
		pos, mira, fov = Vector3.new(7, 2, 10), Vector3.new(0, 45, 0), 60
	end
	cam.FieldOfView = fov
	cam.CFrame = CFrame.lookAt(pos, mira)
end)
]==] cm.Parent = sps
print("Ep01 listo: set construido y scripts instalados")
