-- Instalador del short "When the police ask for Robux" (ModuleScript; se ejecuta con require desde el paquete).
-- Apaga los scripts de otros shorts, guarda el set de la fiesta en ServerStorage, crea a los suboficiales Chávez y Ramos
-- (cuerpo articulado de Leo con uniforme) y arma ReplicatedStorage/ShortCoima (Reparto, Escena, Planos) + el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Coima") then s.Enabled = false end end
end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax", "ActoresFiesta", "ActoresCoima"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
-- sets de otros shorts: se guardan (no se borran)
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder") guard.Name = "SetsGuardados" guard.Parent = SS
for _, n in ipairs({"SetFiesta", "SetQSH", "SetDetective"}) do local z = workspace:FindFirstChild(n) if z then z.Parent = guard end end
workspace.StreamingEnabled = false

-- ===== suboficiales (desde el cuerpo de Leo) =====
local POLI = {
	-- nombre, piel, pelo, gafas, escala
	{"Chavez", C3(198, 140, 100), C3(30, 24, 22), false, 1.0},
	{"Ramos", C3(176, 122, 86), C3(20, 18, 18), true, 0.97},
}
local AZUL, AZUL2, NEGRO, ORO = C3(32, 46, 92), C3(44, 62, 120), C3(22, 22, 26), C3(232, 186, 62)
local function pegar(m, parte, n, s, off, col, mat, shape)
	local b = m[parte]
	local p = Instance.new("Part") p.Name = n p.Size = s p.Color = col p.Material = mat or Enum.Material.SmoothPlastic
	p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.CFrame = b.CFrame * off p.Parent = m
	local w = Instance.new("WeldConstraint") w.Part0 = b w.Part1 = p w.Parent = p
	return p
end
for _, d in ipairs(POLI) do
	local viejo = SS.Reparto:FindFirstChild(d[1]) if viejo then viejo:Destroy() end
	local m = SS.Reparto.Leo:Clone() m.Name = d[1]
	local PIEL, PELO, GAFAS = d[2], d[3], d[4]
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			if p:IsA("UnionOperation") then p.UsePartColor = true end
			local n = p.Name
			if n == "V_Cabeza" or n == "V_Puno" then p.Color = PIEL
			elseif n == "V_Torso" or n == "V_BrazoSup" or n == "V_Antebrazo" then p.Color = AZUL2 p.Material = Enum.Material.Fabric
			elseif n == "FranjaBaja" or n == "PunoRojo" then p.Color = AZUL p.Material = Enum.Material.Fabric
			elseif n == "Camiseta" then p.Color = C3(235, 235, 240)
			elseif n == "Parche" then p:Destroy()
			elseif n == "CuelloBlanco" then p.Color = AZUL
			elseif n == "V_Cinturon" then p.Color = NEGRO
			elseif n == "V_Muslo" or n == "V_Pierna" or n == "Doblez" then p.Color = AZUL p.Material = Enum.Material.Fabric
			elseif n == "V_Pie" then p.Color = NEGRO
			elseif n == "Suela" then p.Color = C3(30, 30, 30)
			elseif n == "Pelo" then p.Color = PELO
			elseif n:find("^Punta") then p:Destroy()
			elseif n == "GafasMarco" or n == "Puente" or n == "Lente" then if not GAFAS then p:Destroy() end
			end
		end
	end
	local H = m.Head
	local hs = H.Size
	-- gorra policial: copa, banda, visera y placa
	pegar(m, "Head", "GorraCopa", V(hs.X + 0.22, 0.5, hs.Z + 0.3), CF(0, hs.Y / 2 + 0.2, 0.02), AZUL, Enum.Material.Fabric)
	pegar(m, "Head", "GorraBanda", V(hs.X + 0.12, 0.22, hs.Z + 0.12), CF(0, hs.Y / 2 - 0.02, 0), NEGRO)
	pegar(m, "Head", "Visera", V(hs.X * 0.8, 0.08, 0.55), CF(0, hs.Y / 2 - 0.08, -hs.Z / 2 - 0.22) * CFrame.Angles(math.rad(-10), 0, 0), NEGRO, Enum.Material.SmoothPlastic)
	pegar(m, "Head", "PlacaGorra", V(0.3, 0.26, 0.05), CF(0, hs.Y / 2 + 0.22, -hs.Z / 2 - 0.15), ORO, Enum.Material.Metal)
	-- placa en el pecho, radio al hombro, cinturón con funda
	local D = m.V_Torso.Size.Z
	pegar(m, "UpperTorso", "Placa", V(0.32, 0.38, 0.05), CF(-0.5, 0.25, -D / 2 - 0.04), ORO, Enum.Material.Metal)
	pegar(m, "UpperTorso", "Bolsillos", V(1.5, 0.08, 0.05), CF(0, 0.02, -D / 2 - 0.03), AZUL)
	pegar(m, "UpperTorso", "Radio", V(0.3, 0.45, 0.2), CF(0.62, 0.55, -D / 2 - 0.1), NEGRO)
	pegar(m, "LowerTorso", "Funda", V(0.35, 0.55, 0.4), CF(0.95, -0.1, 0), NEGRO)
	if d[1] == "Chavez" then
		-- bigote (delante del plano de la cara)
		pegar(m, "Head", "Bigote", V(0.62, 0.13, 0.06), CF(0, -0.2, -hs.Z / 2 - 0.08), PELO)
	end
	local hum = m:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayName = d[1] end
	m:ScaleTo(d[5])
	m.Parent = SS.Reparto
end
-- ===== carpeta del short =====
local x = RS:FindFirstChild("ShortCoima") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortCoima" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Chavez", "Ramos"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_Coima") if y then y:Destroy() end
local r = PAQ.Rodaje_Coima:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO Coima: Chavez y Ramos en el Reparto, ShortCoima listo, rodaje en StarterPlayerScripts")
return true
