-- Instalador del short "Max no tiene freno" (ModuleScript; se ejecuta con require desde el paquete).
-- Apaga los scripts de otros shorts, guarda los sets de otros shorts en ServerStorage/SetsGuardados
-- y arma ReplicatedStorage/ShortSinFreno (Reparto Max y Leo, Ruta, Escena, Planos) + el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("SinFreno") then s.Enabled = false end end
end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax", "ActoresFiesta", "ActoresCoima", "ActoresSinFreno"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder") guard.Name = "SetsGuardados" guard.Parent = SS
for _, n in ipairs({"SetFiesta", "SetQSH", "SetDetective", "SetCoima"}) do local z = workspace:FindFirstChild(n) if z then z.Parent = guard end end
workspace.StreamingEnabled = false
local x = RS:FindFirstChild("ShortSinFreno") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortSinFreno" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Ruta:Clone().Parent = f
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_SinFreno") if y then y:Destroy() end
local r = PAQ.Rodaje_SinFreno:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO SinFreno: Max y Leo en el reparto, ShortSinFreno listo, rodaje en StarterPlayerScripts")
return true
