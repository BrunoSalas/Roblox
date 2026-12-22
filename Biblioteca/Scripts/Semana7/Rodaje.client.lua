-- Rodaje por órdenes: workspace:SetAttribute("PREP", n) arma el episodio (verde); SetAttribute("GO", "segundo inicial") lo corre. Negro = fin.
local Players, RunService, StarterGui, UIS, RS = game:GetService("Players"), game:GetService("RunService"), game:GetService("StarterGui"), game:GetService("UserInputService"), game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end) UIS.MouseIconEnabled = false
pcall(function() local c = game:GetService("TextChatService") c.ChatWindowConfiguration.Enabled = false c.ChatInputBarConfiguration.Enabled = false end)
task.delay(2.5, function() pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true) task.wait(0.2) StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end) end)
if plr.Character then plr.Character:Destroy() end plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui
local F = RS:WaitForChild("Semana7") local M = require(F:WaitForChild("Motor"))
local E, T0, mini
local visto = {}
local function cuadro()
	if not E then return end
	local t = mini and (E.miniT or 1) or (T0 and os.clock() - T0 or -1)
	if t < 0 or (T0 and not mini and os.clock() < E.desde) then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) elseif t >= E.TOTAL and not mini then tapa.Visible = true tapa.BackgroundColor3 = Color3.new() if not E.hecho then E.hecho = true workspace:SetAttribute("ESTADO", "fin") print("DONE " .. E.nombre) end else tapa.Visible = false end
	local tt = math.clamp(t, 0, E.TOTAL - 0.001)
	if t < 0 or t > E.TOTAL + 0.5 then return end
	local a, err = pcall(E.aplicar, tt) if not a and not visto[err] then visto[err] = true warn(E.nombre .. " t=" .. tt .. " " .. tostring(err)) end
	pcall(E.ponerCaras, tt)
	local pos, obj, fov, sp, lt if mini and E.mini then pos, obj, fov = E.mini() sp = {luz = E.miniLuz} lt = 0 else pos, obj, fov, sp, lt = E.camara(tt) end
	M.luz(sp.luz or E.luz or "norte")
	local roll = 90 + (sp.dutch or 0) if sp.mov == "whip" then roll = roll - 360 * (1 - math.clamp(lt / 0.45, 0, 1)) ^ 3 end
	local cf = CFrame.lookAt(pos, obj)
	if sp.shake then local g = typeof(sp.shake) == "number" and sp.shake or 1 local q = math.max(0, 0.55 - lt) * g if sp.temblor then q = 0.35 * g end cf = cf * CFrame.new(math.sin(t * 70) * q * 0.4, math.sin(t * 53) * q * 0.4, 0) end
	cam.FieldOfView = fov cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
end
RunService:BindToRenderStep("Rodaje", Enum.RenderPriority.Camera.Value + 1, cuadro)
local function prep(n)
	workspace:SetAttribute("ESTADO", "armando") T0 = nil mini = nil tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	if E then local v = E E = nil v.mostrarSet(false) if v.dir then v.dir:Destroy() end end
	local ok, N = pcall(require, F:WaitForChild("Ep" .. n)) if not ok then warn("EP" .. n .. " no carga: " .. tostring(N)) workspace:SetAttribute("ESTADO", "error") return end
	local ok2, er = pcall(function() M.ciudad(N.noche) N.preparar(workspace) N.mostrarSet(true) N.aplicar(0) end)
	if not ok2 then warn("EP" .. n .. " preparar: " .. tostring(er)) workspace:SetAttribute("ESTADO", "error") return end
	M._luz = nil M.luz(N.planos[1].luz or N.luz or "norte")
	for _, sp in ipairs(N.planos) do N.aplicar(sp.t0 + 0.05) local p, o, f = N.camara(sp.t0 + 0.05) cam.FieldOfView = f cam.CFrame = CFrame.lookAt(p, o) * CFrame.Angles(0, 0, math.rad(90)) RunService.RenderStepped:Wait() RunService.RenderStepped:Wait() end
	N.aplicar(0) N.hecho = false N.desde = 0 E = N workspace:SetAttribute("ESTADO", "listo") print("LISTO " .. n .. " " .. N.TOTAL)
end
workspace:GetAttributeChangedSignal("PREP"):Connect(function() local n = workspace:GetAttribute("PREP") if n then prep(n) end end)
workspace:GetAttributeChangedSignal("GO"):Connect(function() local g = workspace:GetAttribute("GO") if g == nil or not E then return end E.hecho = false workspace:SetAttribute("ESTADO", "corre") E.desde = os.clock() + 0.35 T0 = os.clock() + 0.35 - tonumber(g) end)
workspace:GetAttributeChangedSignal("MINI"):Connect(function() mini = workspace:GetAttribute("MINI") if mini == false then mini = nil end end)
print("RODAJE listo")
