-- Cámara del short "La piscina que escucha" (LocalScript en StarterPlayerScripts/Camara_ShortPiscina). Vertical por giro de 90°.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt(Vector3.new(40, 12, 100), Vector3.new(56, 2, 128)) * CFrame.Angles(0, 0, math.rad(90))
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
UIS.MouseIconEnabled = false
if plr.Character then plr.Character:Destroy() end
plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui

local carpeta = RS:WaitForChild("ShortPiscina")
local Planos = require(carpeta:WaitForChild("Planos"))
local S = Planos.planos
local actores = workspace:WaitForChild("Actores")
local props = workspace:WaitForChild("PropsShort")
repeat task.wait(0.1) until actores:FindFirstChild("Max") and props:FindFirstChild("Pato") and props:FindFirstChild("Pluma")
task.wait(5) -- deja que carguen las luces antes de empezar
carpeta.Listo:FireServer()
local T0
repeat T0 = workspace:GetAttribute("T0Short") task.wait() until T0

local function punto(sp)
	if sp.s then
		local a = actores:FindFirstChild(sp.s)
		if a then local h = a:FindFirstChild("Head") if h then return h.Position end end
		local pr = props:FindFirstChild(sp.s)
		if pr then if pr:IsA("Model") then return pr:GetPivot().Position end return pr.Position end
	end
	return sp.p or Vector3.zero
end
local ultimo = {}
RunService:BindToRenderStep("CamShort", Enum.RenderPriority.Camera.Value + 1, function()
	local t = workspace:GetServerTimeNow() - T0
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
	if base.X ~= base.X then base = ultimo[sp.n] or Vector3.zero end
	if sp.lock and ultimo[sp.n] then base = ultimo[sp.n] end
	if not ultimo[sp.n] then ultimo[sp.n] = base end
	if not sp.lock then ultimo[sp.n] = base end
	local objetivo = base + Vector3.new(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.15 * e
	elseif sp.mov == "snap" then
		if lt < 0.3 then k = 1.4 - 0.4 * (lt / 0.3) else k = 1 - 0.05 * (lt - 0.3) / math.max(du - 0.3, 0.1) end
	end
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k else pos = objetivo + sp.d.Unit * sp.dist * k end
	if sp.sky then pos = pos + Vector3.new(0, 9, -4) * e objetivo = objetivo:Lerp(Vector3.new(56, -0.2, 132), e) end
	-- dentro del salón: nunca bajo el agua, nunca en el techo ni fuera de las paredes
	if pos.X > 46 and pos.X < 66 and pos.Z > 106 and pos.Z < 150 and pos.Y < 0.5 then pos = Vector3.new(pos.X, 0.5, pos.Z) end
	pos = Vector3.new(math.clamp(pos.X, 33.6, 78.4), math.clamp(pos.Y, 1.0 - ((pos.X > 46 and pos.X < 66 and pos.Z > 106 and pos.Z < 150) and 0.5 or 0), 20.2), math.clamp(pos.Z, 97.6, 158.4))
	local roll = 90 + (sp.dutch or 0)
	if sp.mov == "whip" then roll = roll + 180 * (1 - (1 - u) ^ 3) end
	local cf = CFrame.lookAt(pos, objetivo)
	if sp.shake and lt > 0.05 then
		local a = math.max(0, 0.6 - lt)
		cf = cf * CFrame.new(math.sin(t * 70) * a * 0.5, math.sin(t * 53) * a * 0.5, 0)
	end
	cam.FieldOfView = sp.fov or 50
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
end)
