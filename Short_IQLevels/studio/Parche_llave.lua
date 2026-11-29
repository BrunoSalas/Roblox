local function rep(src,a,b) local i,j=string.find(src,a,1,true) assert(i,"no encontrado: "..a) return src:sub(1,i-1)..b..src:sub(j+1) end
local function ck(s) s=s:gsub("\r","") local h=0 for i=1,#s do h=(h+string.byte(s,i))%1000000007 end return #s.."/"..h end
local d=game:GetService("ServerScriptService").Director_ShortIQ
local FN=[==[local CUERPO = {Head = 1, Torso = 1, ["Left Arm"] = 1, ["Right Arm"] = 1, ["Left Leg"] = 1, ["Right Leg"] = 1, HumanoidRootPart = 1}
local function sacarLlave(m) -- separa la llave de la espalda para que no se meta en el cuerpo
	local torso = m:FindFirstChild("Torso") if not torso then return end
	local cand, zmin = {}, math.huge
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and not CUERPO[p.Name] and not p.Parent:IsA("Accessory") then
			local lp = torso.CFrame:ToObjectSpace(p.CFrame)
			if lp.Position.Z > 0.2 then
				table.insert(cand, p)
				local s = p.Size / 2
				for _, sx in ipairs({-1, 1}) do for _, sy in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
					local c = (lp * CFrame.new(sx * s.X, sy * s.Y, sz * s.Z)).Position
					if c.Z < zmin then zmin = c.Z end
				end end end
			end
		end
	end
	local dz = 0.62 - zmin
	if #cand == 0 or dz <= 0 then return end
	for _, p in ipairs(cand) do
		for _, w in ipairs(p:GetJoints()) do w:Destroy() end
		p.CFrame = torso.CFrame * CFrame.new(0, 0, dz) * torso.CFrame:ToObjectSpace(p.CFrame)
		local wc = Instance.new("WeldConstraint") wc.Part0 = torso wc.Part1 = p wc.Parent = p
	end
	if not workspace:GetAttribute("LlaveLog") then workspace:SetAttribute("LlaveLog", true) print("LLAVE movida", #cand, string.format("%.2f", dz)) end
end
]==]
local s=d.Source
s=rep(s,"local function preparar(nombre)\n",FN.."local function preparar(nombre)\n")
s=rep(s,"\tcaraRoblox(m)\n","\tcaraRoblox(m)\n\tsacarLlave(m)\n")
d.Source=s
local pm=game:GetService("ReplicatedStorage").ShortIQ.Planos
pm.Source=rep(pm.Source,[==[{n = 19, t0 = 15.8, t1 = 16.7, s = "Max", d = V(0.3, 0.15, -1), dist = 3.5, ly = -1.5, fov = 38, mov = "in"}]==],[==[{n = 19, t0 = 15.8, t1 = 16.7, s = "Max", d = V(0.6, 0.3, -1), dist = 6.5, ly = -1.6, fov = 40, mov = "in"}]==])
workspace:SetAttribute("LlaveLog",nil)
print("PATCH dir:"..ck(d.Source).." pla:"..ck(pm.Source))
