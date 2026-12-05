-- Instala el rodaje de "Todos de fiesta... menos yo" (Edit). Trae Rodaje_FH.lua por el puente local.
local H = game:GetService("HttpService")
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local out = {}
local el = workspace:FindFirstChild("Elenco") if el then el.Parent = SS table.insert(out, "Elenco->ServerStorage") end
local r = RS:FindFirstChild("RepartoFH") if r then r:Destroy() end
local c = SS.Reparto:Clone() c.Name = "RepartoFH" c.Parent = RS
table.insert(out, "Caras=" .. tostring(RS:FindFirstChild("Ep01") and RS.Ep01:FindFirstChild("Caras") ~= nil))
local SPS = game.StarterPlayer.StarterPlayerScripts
local off = {}
for _, s in ipairs(game.ServerScriptService:GetDescendants()) do if s:IsA("Script") and not s.Disabled then s.Disabled = true table.insert(off, s.Name) end end
for _, s in ipairs(SPS:GetDescendants()) do if s:IsA("LocalScript") and s.Name ~= "Rodaje_FH" and not s.Disabled then s.Disabled = true table.insert(off, s.Name) end end
table.insert(out, "apagados=" .. table.concat(off, ","))
local o = SPS:FindFirstChild("Rodaje_FH") if o then o:Destroy() end
local s = Instance.new("LocalScript") s.Name = "Rodaje_FH"
s.Source = H:GetAsync("http://127.0.0.1:8765/f/Rodaje_FH.lua?" .. os.clock())
s.Parent = SPS
table.insert(out, "Rodaje_FH bytes=" .. #s.Source)
return table.concat(out, " | ")
