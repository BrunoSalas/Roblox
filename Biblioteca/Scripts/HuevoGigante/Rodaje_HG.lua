-- Rodaje_HG (LocalScript en StarterPlayerScripts): corre EscenaHG en el cliente y graba con marcas verde/negro.
-- Atributos de prueba: PREVIEW (bool), PREVLIST ("1,5,9"), PREVSEG (s por plano), PREVT (tiempo fijo), MINI (pose de miniatura).
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local Players = game:GetService("Players")
local SG = game:GetService("StarterGui")
local plr = Players.LocalPlayer
local C3 = Color3.fromRGB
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
local E = require(RS:WaitForChild("EscenaHG"))
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
E.preparar()
local EST = workspace.SetHG.Props.HuevoG.Cascaron.Estallido
local function frame(t)
	E.aplicar(t)
	E.luz(t)
	local cf, fov, idx = E.camara(t)
	local pc = script:GetAttribute("PREVCAM")
	if pc then local v = {} for x in string.gmatch(pc, "[-%d%.]+") do table.insert(v, tonumber(x)) end cf = CFrame.lookAt(Vector3.new(v[1], v[2], v[3]), Vector3.new(v[4], v[5], v[6])) * CFrame.Angles(0, 0, math.rad(90)) fov = 50 end
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = fov
	cam.CFrame = cf
	cam.Focus = cf * CFrame.new(0, 0, -10)
	return idx
end
local parp = 0
task.wait(2)
local T0 = os.clock() + 1.5
print("READY T0 fijado")
local PREV = script:GetAttribute("PREVIEW")
local PLIST = {}
for x in string.gmatch(script:GetAttribute("PREVLIST") or "", "%d+") do table.insert(PLIST, tonumber(x)) end
if #PLIST == 0 then for i = 1, #E.SH do PLIST[i] = i end end
local PSEG = script:GetAttribute("PREVSEG") or 2.5
local etq
if PREV then etq = Instance.new("TextLabel") etq.Size = UDim2.fromOffset(170, 50) etq.Position = UDim2.fromOffset(60, 8) etq.BackgroundColor3 = C3(0, 0, 0) etq.TextColor3 = C3(255, 255, 0) etq.TextScaled = true etq.Font = Enum.Font.GothamBlack etq.ZIndex = 9 etq.Parent = gui end
local lastPrev, lastShot, done, estallo = 0, 0, false, false
RunS.RenderStepped:Connect(function()
	local t = os.clock() - T0
	if t < 0 then verde.BackgroundTransparency = 0 negro.BackgroundTransparency = 1 frame(0) return end
	verde.BackgroundTransparency = 1
	if os.clock() - parp > 2.7 then
		parp = os.clock()
		for _, o in pairs(E.act) do pcall(Caras.parpadear, o.m, true) task.delay(0.12, function() if o.m.Parent then pcall(Caras.parpadear, o.m, false) end end) end
	end
	if PREV then
		local i = PLIST[math.min(#PLIST, math.floor(t / PSEG) + 1)]
		local s = E.SH[i]
		local tt = script:GetAttribute("PREVT") or (s[1] + (s[2] - s[1]) * (script:GetAttribute("PREVU") or 0.6))
		if i ~= lastPrev then lastPrev = i print("PREV", i, tt) end
		if etq then etq.Text = string.format("%d  %.1f", i, tt) end
		frame(tt)
		return
	end
	local tt = math.min(t, E.DUR)
	if tt >= 34.2 and not estallo then estallo = true EST:Emit(70) end
	local idx = frame(tt)
	if idx ~= lastShot then lastShot = idx print(string.format("SHOT %d %.2f %.2f", idx, E.SH[idx][1], E.SH[idx][2])) end
	negro.BackgroundTransparency = t >= E.DUR and 0 or 1
	if t >= E.DUR and not done then done = true print("DONE") end
end)
