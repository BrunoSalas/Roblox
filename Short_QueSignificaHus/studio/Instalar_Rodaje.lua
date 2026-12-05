-- Instala el rodaje de "¿Qué significa hus hus hus?" (Edit). Trae Rodaje_QSH.lua y prev.txt por el puente local.
-- prev.txt: "OFF" = toma completa | "<lista de planos>;<seg>" = vista previa | "MINI;<t>" = pose de miniatura
local H = game:GetService("HttpService") H.HttpEnabled = true
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local out = {}
local el = workspace:FindFirstChild("Elenco") if el then el.Parent = SS end
local r = RS:FindFirstChild("RepartoQSH") if r then r:Destroy() end
local c = SS.Reparto:Clone() c.Name = "RepartoQSH" c.Parent = RS
local SPS = game.StarterPlayer.StarterPlayerScripts
for _, s in ipairs(game.ServerScriptService:GetDescendants()) do if s:IsA("Script") then s.Disabled = true end end
for _, s in ipairs(SPS:GetDescendants()) do if s:IsA("LocalScript") and s.Name ~= "Rodaje_QSH" then s.Disabled = true end end
local o = SPS:FindFirstChild("Rodaje_QSH") if o then o:Destroy() end
local s = Instance.new("LocalScript") s.Name = "Rodaje_QSH"
s.Source = H:GetAsync("http://127.0.0.1:8765/f/Rodaje_QSH.lua?" .. os.clock())
local A = H:GetAsync("http://127.0.0.1:8765/f/prev.txt?" .. os.clock())
if A:match("MINI") then s:SetAttribute("PREVIEW", true) s:SetAttribute("MINI", true) s:SetAttribute("PREVSHOT", 1) s:SetAttribute("PREVT", tonumber(A:match("MINI;([%d%.]+)")))
elseif not A:match("OFF") then local lst, seg = A:match("([^;]*);?([%d%.]*)") s:SetAttribute("PREVIEW", true) s:SetAttribute("PREVLIST", lst) s:SetAttribute("PREVSEG", tonumber(seg) or 2.5) end
s.Parent = SPS
table.insert(out, "Rodaje_QSH bytes=" .. #s.Source .. " prev=" .. A)
return table.concat(out, " | ")
