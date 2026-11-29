-- Director del Ep. 1 "Día 1 en Roblox" (Script en ServerScriptService)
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
