-- Cámara del Ep. 1 (LocalScript en StarterPlayerScripts)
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
