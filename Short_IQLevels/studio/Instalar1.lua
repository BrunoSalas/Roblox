local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService") local SP=game:GetService("StarterPlayer").StarterPlayerScripts
local apag={} for _,c in ipairs({SSS,SP}) do for _,s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("ShortIQ") then s.Enabled=false table.insert(apag,s.Name) end end end
local f=RS:FindFirstChild("ShortIQ") if f then f:Destroy() end f=Instance.new("Folder") f.Name="ShortIQ" f.Parent=RS
for _,n in ipairs({"Listo","Cue"}) do local e=Instance.new("RemoteEvent") e.Name=n e.Parent=f end
local m=Instance.new("ModuleScript") m.Name="Planos" m.Source=[==[-- Planos del short "Max at every IQ level" (ModuleScript en ReplicatedStorage/ShortIQ/Planos)
local V = Vector3.new
local O = V(0, 70, 0)
local P = {}
P.total = 35.0
P.planos = {
	{n = 1, t0 = 0, t1 = 0.8, p = O + V(0, -1, 4), cam = O + V(0.5, 40, 4.5), fov = 60, mov = "whip"},
	{n = 2, t0 = 0.8, t1 = 1.7, s = "Max", d = V(1, 0.15, 0.6), dist = 8, ly = -1, fov = 45, mov = "in"},
	{n = 3, t0 = 1.7, t1 = 2.5, p = O + V(0, -2, 12), cam = O + V(-30, 12, -20), fov = 55, mov = "out"},
	{n = 4, t0 = 2.5, t1 = 3.3, s = "Max", d = V(0.2, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "snap"},
	{n = 5, t0 = 3.3, t1 = 4.3, s = "Max", cam = O + V(1.5, 2.5, 2), ly = -1, fov = 50, mov = "in", dutch = 5},
	{n = 6, t0 = 4.3, t1 = 5.0, p = O + V(0, 0.6, -0.6), cam = O + V(2.5, 1.2, 2.5), fov = 40, mov = "snap"},
	{n = 7, t0 = 5.0, t1 = 5.9, s = "Max", d = V(1, 0.1, 0), dist = 12, ly = -1, fov = 50, mov = "whip"},
	{n = 8, t0 = 5.9, t1 = 6.8, p = O + V(0, -1, 6), cam = O + V(6, 5, -2), fov = 50, mov = "snap", shake = true},
	{n = 9, t0 = 6.8, t1 = 7.6, p = O + V(0, -1, 6), cam = O + V(2.5, 2, 1.5), fov = 38, mov = "still"},
	{n = 10, t0 = 7.6, t1 = 8.5, s = "Max", d = V(0.4, 0.1, 1), dist = 7, ly = -1, fov = 45, mov = "in"},
	{n = 11, t0 = 8.5, t1 = 9.3, s = "Max", d = V(0.3, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "snap"},
	{n = 12, t0 = 9.3, t1 = 10.2, s = "Max", cam = O + V(-10, -0.3, 3), ly = -1, fov = 55, mov = "in"},
	{n = 13, t0 = 10.2, t1 = 11.0, s = "Max", d = V(1, 0.2, 0.3), dist = 8, ly = -1, fov = 45, mov = "snap"},
	{n = 14, t0 = 11.0, t1 = 12.1, p = O + V(-4.5, 0, 12), cam = O + V(-4, 32, 12.5), fov = 50, mov = "still"},
	{n = 15, t0 = 12.1, t1 = 13.0, s = "Max", d = V(-1, 0.1, 0), dist = 10, ly = -1, fov = 50, mov = "in", dutch = 6},
	{n = 16, t0 = 13.0, t1 = 14.0, s = "Max", d = V(0.3, 0.25, 1), dist = 10, ly = -1, fov = 50, mov = "out"},
	{n = 17, t0 = 14.0, t1 = 15.0, s = "Max", d = V(0, 0.05, 1), dist = 4.5, ly = -0.4, fov = 38, mov = "in"},
	{n = 18, t0 = 15.0, t1 = 15.8, s = "Max", d = V(-0.3, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "snap"},
	{n = 19, t0 = 15.8, t1 = 16.7, s = "Max", d = V(0.3, 0.15, -1), dist = 3.5, ly = -1.5, fov = 38, mov = "in"},
	{n = 20, t0 = 16.7, t1 = 17.8, s = "Max", d = V(1, 0.1, -0.4), dist = 7, ly = -1, fov = 45, mov = "still"},
	{n = 21, t0 = 17.8, t1 = 19.4, p = O + V(6, 0, 11), cam = O + V(20, 9, -6), fov = 50, mov = "out"},
	{n = 22, t0 = 19.4, t1 = 20.8, s = "Max", d = V(1, 0.1, 0), dist = 9, ly = -1, fov = 45, mov = "in"},
	{n = 23, t0 = 20.8, t1 = 22.3, p = O + V(3, -1, 12), cam = O + V(-22, 14, 30), fov = 55, mov = "out"},
	{n = 24, t0 = 22.3, t1 = 24.0, s = "Max", d = V(0.2, 0.05, 1), dist = 6, ly = -1, fov = 42, mov = "in"},
	{n = 25, t0 = 24.0, t1 = 24.8, s = "Max", d = V(0.2, 0, 1), dist = 3.5, ly = -0.3, fov = 35, mov = "snap", shake = true},
	{n = 26, t0 = 24.8, t1 = 25.9, p = O + V(0, -1, 12), cam = O + V(0, 16, -14), fov = 55, mov = "in"},
	{n = 27, t0 = 25.9, t1 = 26.8, s = "Max", d = V(-0.3, 0.05, 1), dist = 4, ly = -0.3, fov = 36, mov = "snap"},
	{n = 28, t0 = 26.8, t1 = 28.5, p = O + V(0, -2, 12), cam = O + V(16, 18, -6), fov = 55, mov = "out", dutch = 6},
	{n = 29, t0 = 28.5, t1 = 30.2, s = "Max", d = V(0.4, 0.3, 1), dist = 9, ly = -1, fov = 45, mov = "in"},
	{n = 30, t0 = 30.2, t1 = 32.0, p = O + V(0, -3, 12), cam = O + V(0.5, 38, 12.5), fov = 55, mov = "out"},
	{n = 31, t0 = 32.0, t1 = 33.0, s = "Max", d = V(0.3, 0.1, 1), dist = 7, ly = -1, fov = 45, mov = "snap"},
	{n = 32, t0 = 33.0, t1 = 34.2, s = "Max", d = V(0.2, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "in"},
	{n = 33, t0 = 34.2, t1 = 35.0, p = O + V(0, -1, 4), cam = O + V(0.5, 40, 4.5), fov = 60, mov = "whip"},
}
return P
]==] m.Parent=f
local x=SP:FindFirstChild("Camara_ShortIQ") if x then x:Destroy() end
local c=Instance.new("LocalScript") c.Name="Camara_ShortIQ" c.Source=[==[-- Cámara del short IQ (LocalScript en StarterPlayerScripts/Camara_ShortIQ). Solo cámara; vertical por giro de 90°.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt(Vector3.new(0, 110, 4), Vector3.new(0, 70, 6)) * CFrame.Angles(0, 0, math.rad(90))
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
UIS.MouseIconEnabled = false
if plr.Character then plr.Character:Destroy() end
plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui
local fin = Instance.new("TextLabel") fin.BackgroundTransparency = 1 fin.AnchorPoint = Vector2.new(0.5, 0.5) fin.Position = UDim2.fromScale(0.5, 0.5)
fin.Rotation = 90 fin.Text = "" fin.TextScaled = true fin.Font = Enum.Font.FredokaOne fin.TextColor3 = Color3.new(1, 1, 1)
fin.TextStrokeTransparency = 1 fin.Visible = false fin.Parent = tapa

local carpeta = RS:WaitForChild("ShortIQ")
local Planos = require(carpeta:WaitForChild("Planos"))
local S = Planos.planos
local actores = workspace:WaitForChild("Actores")
local props = workspace:WaitForChild("PropsShort")
repeat task.wait(0.1) until #actores:GetChildren() >= 1 and props:FindFirstChild("Anillo")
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
RunService:BindToRenderStep("CamShortIQ", Enum.RenderPriority.Camera.Value + 1, function()
	local t = workspace:GetServerTimeNow() - T0
	if t < 0 then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif t >= Planos.total then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 0, 0) fin.Visible = true local A = tapa.AbsoluteSize fin.Size = UDim2.fromOffset(A.Y * 0.85, A.X * 0.16)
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
	if sp.sky then objetivo = objetivo:Lerp(Vector3.new(0, 300, 600), e) end
	local roll = 90 + (sp.dutch or 0)
	if sp.mov == "whip" then roll = roll + 180 * (1 - (1 - u) ^ 3) end
	local cf = CFrame.lookAt(pos, objetivo)
	if sp.shake and lt > 0.15 then
		local a = math.max(0, 0.6 - lt)
		cf = cf * CFrame.new(math.sin(t * 70) * a * 0.5, math.sin(t * 53) * a * 0.5, 0)
	end
	cam.FieldOfView = sp.fov or 50
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
end)
]==] c.Parent=SP
local function ck(s) s=s:gsub("\r","") local h=0 for i=1,#s do h=(h+string.byte(s,i))%1000000007 end return #s.."/"..h end
print("INST1 apagados:"..table.concat(apag,",").." planos:"..ck(m.Source).." cam:"..ck(c.Source))
