-- Rodaje de "Cuando tienes Ctrl+Z en la vida real" (LocalScript en StarterPlayerScripts/Rodaje_CtrlZ)
-- Toda la escena se anima en el cliente con el mismo reloj que la cámara (sin tirones de red). Vertical por giro de 90°.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
UIS.MouseIconEnabled = false
if plr.Character then plr.Character:Destroy() end
plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui

local carpeta = RS:WaitForChild("ShortCtrlZ")
local E = require(carpeta:WaitForChild("Escena"))
local Planos = require(carpeta:WaitForChild("Planos"))
local S = Planos.planos
E.preparar(workspace)
E.aplicar(0)
cam.CFrame = CFrame.lookAt(E.W(14, 4, -4), E.W(10, 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
task.wait(2.5) -- deja cargar texturas
if workspace:GetAttribute("MiniaturaCtrlZ") then
	tapa.Visible = false
	local cf = E.miniatura()
	RunService:BindToRenderStep("MiniCtrlZ", Enum.RenderPriority.Camera.Value + 1, function()
		cam.FieldOfView = 50
		cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	end)
	print("MINIATURA lista")
	return
end
local T0 = os.clock() + 1.5
print("READY T0 fijado")

local ultimo = {}
local plano_n, hecho = 0, false
local function punto(sp)
	if sp.s then
		local f = E.focos[sp.s]
		local p = f and f()
		if p and p.Y > E.O.Y - 50 then return p end
		return ultimo[sp.n] or (sp.p or E.W(10, 3, 1.5))
	end
	return sp.p
end
RunService:BindToRenderStep("RodajeCtrlZ", Enum.RenderPriority.Camera.Value + 1, function()
	local t = os.clock() - T0
	if t < 0 then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif t >= Planos.total then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	else tapa.Visible = false end
	local tt = math.clamp(t, 0, Planos.total - 0.001)
	local ok, err = pcall(E.aplicar, tt)
	if not ok then warn("aplicar: " .. tostring(err)) end
	E.ponerCaras(tt) E.parpadear(tt)
	local sp = S[1]
	for _, x in ipairs(S) do if tt >= x.t0 then sp = x end end
	if sp.n ~= plano_n and t >= 0 then plano_n = sp.n print(string.format("SHOT %d %.2f %.2f", sp.n, sp.t0, sp.t1)) end
	if t >= Planos.total and not hecho then hecho = true print("DONE") end
	local lt = tt - sp.t0
	local du = sp.t1 - sp.t0
	local u = math.clamp(lt / du, 0, 1)
	local e = u * u * (3 - 2 * u)
	local base = punto(sp)
	ultimo[sp.n] = base
	local objetivo = base + Vector3.new(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then
		if lt < 0.3 then k = 1.4 - 0.4 * (lt / 0.3) else k = 1 - 0.05 * (lt - 0.3) / math.max(du - 0.3, 0.1) end
	end
	local pos
	local fov = sp.fov or 50
	if sp.mov == "grua" then
		local g = e
		objetivo = sp.p:Lerp(sp.p2, g) pos = sp.cam:Lerp(sp.cam2, g)
		fov = fov + ((sp.fov2 or fov) - fov) * g
	elseif sp.mov == "orbita" then
		local o = sp.orb local a = math.rad(o[3] + (o[4] - o[3]) * e)
		pos = objetivo + Vector3.new(math.cos(a) * o[1], o[2], math.sin(a) * o[1])
	elseif sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	local roll = 90 + (sp.dutch or 0)
	if sp.mov == "whip" then roll = roll - 360 * (1 - u) ^ 3 end
	local cf = CFrame.lookAt(pos, objetivo)
	if sp.shake and lt > 0.05 then
		local a = math.max(0, 0.6 - (lt - 0.05))
		cf = cf * CFrame.new(math.sin(t * 70) * a * 0.35, math.sin(t * 53) * a * 0.35, 0)
	end
	cam.FieldOfView = fov
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
end)
