-- Instalador del short "Aqui tu nombre dice lo que de verdad piensas" (ModuleScript; require desde el paquete).
-- Apaga los scripts de otros shorts, quita actores viejos y arma ReplicatedStorage/ShortPIE (Reparto, Escena, Planos)
-- + el LocalScript de rodaje. El reparto sale de ServerStorage.Reparto (Max, Leo, V1-V5, K1).
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and s.Name ~= "Rodaje_PIE" then s.Enabled = false end end
end
for _, n in ipairs({"ActoresAbrazos", "ActoresPIE", "ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "ActoresFiesta", "ActoresCoima", "ActoresNOM", "ActoresCOR", "ActoresCASA", "ActoresCOL"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
workspace.StreamingEnabled = false
local x = RS:FindFirstChild("ShortPIE") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortPIE" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo", "V1", "V2", "V3", "V4", "V5", "K1"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_PIE") if y then y:Destroy() end
local r = PAQ.Rodaje_PIE:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO PIE: ShortPIE listo, rodaje en StarterPlayerScripts")
return true
