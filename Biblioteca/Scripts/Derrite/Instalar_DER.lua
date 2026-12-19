-- Instalador del short "La ciudad donde todos se derriten" (ModuleScript; require desde ServerStorage.PaqueteDER.Instalar).
-- Apaga scripts de otros shorts y arma ReplicatedStorage/ShortDER (Escena, Planos, Caras) + el LocalScript de rodaje.
local PAQ = script.Parent
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and s.Name ~= "Rodaje_DER" then s.Enabled = false end end
end
for _, n in ipairs({"ActoresDER", "PropsDER"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
workspace.StreamingEnabled = false
local x = RS:FindFirstChild("ShortDER") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortDER" f.Parent = RS
for _, n in ipairs({"Escena", "Planos", "Caras"}) do PAQ[n]:Clone().Parent = f end
local y = SPS:FindFirstChild("Rodaje_DER") if y then y:Destroy() end
local r = PAQ.Rodaje_DER:Clone() r.Enabled = true r.Parent = SPS
game:GetService("ChangeHistoryService"):SetWaypoint("Instalar DER")
print("INSTALADO DER: ShortDER listo, rodaje en StarterPlayerScripts")
return true
