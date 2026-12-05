local H=game:GetService("HttpService") local SPS=game.StarterPlayer.StarterPlayerScripts
local old=SPS:FindFirstChild("Rodaje_FH") if old then old:Destroy() end
local s=Instance.new("LocalScript") s.Name="Rodaje_FH" s.Source=H:GetAsync("http://127.0.0.1:8765/f/Rodaje_FH.lua?"..os.clock())
local A=H:GetAsync("http://127.0.0.1:8765/f/prev.txt?"..os.clock())
if A:match("MINI") then s:SetAttribute("PREVIEW",true) s:SetAttribute("MINI",true) s:SetAttribute("PREVSHOT",1) s:SetAttribute("PREVT",tonumber(A:match("MINI;([%d%.]+)")))
elseif not A:match("OFF") then local lst,seg=A:match("([^;]*);?([%d%.]*)") s:SetAttribute("PREVIEW",true) s:SetAttribute("PREVLIST",lst) s:SetAttribute("PREVSEG",tonumber(seg) or 2.5) end
s.Parent=SPS
return "reinstalado bytes="..#s.Source.." prev="..A
