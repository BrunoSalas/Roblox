-- Cámara del short "Me dejó por uno con Robux" (LocalScript en StarterPlayerScripts/Camara_Robux).
-- Vertical por giro de 90°. Lluvia local en los planos con rain = true. Verde antes de T0, negro al final (marcas para la edición).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt(Vector3.new(20, 10, 20), Vector3.new(35, 3, 35)) * CFrame.Angles(0, 0, math.rad(90))
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
UIS.MouseIconEnabled = false
if plr.Character then plr.Character:Destroy() end
plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui

-- lluvia
local lluvia = Instance.new("Part") lluvia.Name = "LluviaCam" lluvia.Anchored = true lluvia.CanCollide = false lluvia.CanQuery = false lluvia.Transparency = 1
lluvia.Size = Vector3.new(60, 1, 60) lluvia.Parent = workspace
local pe = Instance.new("ParticleEmitter")
pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
pe.Color = ColorSequence.new(Color3.fromRGB(210, 225, 255)) pe.LightEmission = 0.3
pe.Size = NumberSequence.new(0.2) pe.Squash = NumberSequence.new(3.5)
pe.Transparency = NumberSequence.new(0.35)
pe.Speed = NumberRange.new(80, 95) pe.EmissionDirection = Enum.NormalId.Bottom pe.SpreadAngle = Vector2.new(4, 4)
pe.Lifetime = NumberRange.new(0.5, 0.6) pe.Rate = 2400 pe.Orientation = Enum.ParticleOrientation.VelocityParallel
pe.Enabled = false pe.Parent = lluvia

local carpeta = RS:WaitForChild("ShortRobux")
local Planos = require(carpeta:WaitForChild("Planos"))
local S = Planos.planos
local actores = workspace:WaitForChild("Actores")
local props = workspace:WaitForChild("PropsRobux")
local set = workspace:WaitForChild("SetRobux")
repeat task.wait(0.1) until #actores:GetChildren() >= 5 and props:FindFirstChild("Pila")
task.wait(0.5)
carpeta.Listo:FireServer()
local T0
repeat T0 = workspace:GetAttribute("T0Robux") task.wait() until T0

local function punto(sp)
	if sp.s then
		local a = actores:FindFirstChild(sp.s)
		if a then local h = a:FindFirstChild("Head") if h then return h.Position end end
		local pr = props:FindFirstChild(sp.s, true) or set:FindFirstChild(sp.s) or actores:FindFirstChild(sp.s, true)
		if pr then if pr:IsA("Model") then return pr:GetPivot().Position end return pr.Position end
	end
	return sp.p or Vector3.zero
end
local ultimo = {}
RunService:BindToRenderStep("CamRobux", Enum.RenderPriority.Camera.Value + 1, function()
	local t = workspace:GetAttribute("Congelar") or (workspace:GetServerTimeNow() - T0)
	if t < 0 then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif t >= Planos.total then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	else tapa.Visible = false end
	local tt = math.clamp(t, 0, Planos.total - 0.001)
	local sp = S[1]
	for _, x in ipairs(S) do if tt >= x.t0 then sp = x end end
	local lt = tt - sp.t0
	local du = sp.t1 - sp.t0
	local u = math.clamp(lt / du, 0, 1)
	local e = u * u * (3 - 2 * u)
	local base = punto(sp)
	if base.X ~= base.X or base.Y < -100 then base = ultimo[sp.n] or base end
	if sp.lock and ultimo[sp.n] then base = ultimo[sp.n] end
	ultimo[sp.n] = base
	local objetivo = base + Vector3.new(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.14 * e
	elseif sp.mov == "snap" then
		if lt < 0.3 then k = 1.4 - 0.4 * (lt / 0.3) else k = 1 - 0.05 * (lt - 0.3) / math.max(du - 0.3, 0.1) end
	end
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k else pos = objetivo + sp.d.Unit * sp.dist * k end
	if sp.sky then local ee = math.clamp(lt / 3.2, 0, 1) ee = ee * ee * (3 - 2 * ee) pos = pos + Vector3.new(0, 18 * ee, 0) objetivo = objetivo:Lerp(objetivo + Vector3.new(0, 160, 0) + (objetivo - pos) * Vector3.new(1, 0, 1) * 4, ee) end
	local roll = 90 + (sp.dutch or 0)
	if sp.mov == "whip" then roll = roll - 180 * (1 - u) ^ 3 end
	local cf = CFrame.lookAt(pos, objetivo)
	if sp.shake and lt > 0.05 then
		local a = math.max(0, 0.6 - lt)
		cf = cf * CFrame.new(math.sin(t * 70) * a * 0.4, math.sin(t * 53) * a * 0.4, 0)
	end
	cam.FieldOfView = sp.fov or 50
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
	pe.Enabled = sp.rain == true
	lluvia.CFrame = CFrame.new(pos + cf.LookVector * 14 + Vector3.new(0, 30, 0))
end)
