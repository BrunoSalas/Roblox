-- Instalador del short "Cada abrazo te da una vida" (ModuleScript; se ejecuta con require desde el paquete).
-- Apaga los scripts de otros shorts, guarda los sets ajenos, crea a la niña (Nina) y a dos niños (K1, K2) con el cuerpo
-- articulado de Leo, y arma ReplicatedStorage/ShortAbrazos (Reparto, Escena, Planos) + el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Abrazos") then s.Enabled = false end end
end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax", "ActoresFiesta", "ActoresCoima", "ActoresAbrazos"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder") guard.Name = "SetsGuardados" guard.Parent = SS
for _, n in ipairs({"SetFiesta", "SetQSH", "SetDetective", "SetCoima", "SetCtrlZ", "ObbyAtajo"}) do local z = workspace:FindFirstChild(n) if z then z.Parent = guard end end
workspace.StreamingEnabled = false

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
-- nombre, piel, top, top2, cuello, muslo, pierna, zapato, pelo, escala
local NUEVOS = {
	{"Nina", C3(240, 196, 166), C3(246, 128, 172), C3(255, 176, 204), C3(255, 255, 255), C3(140, 92, 200), C3(250, 246, 240), C3(255, 206, 70), C3(112, 66, 40), 0.86},
	{"K1", C3(198, 140, 100), C3(70, 170, 90), C3(50, 130, 70), C3(240, 240, 240), C3(60, 90, 170), C3(60, 90, 170), C3(230, 60, 60), C3(24, 20, 20), 0.78},
	{"K2", C3(250, 214, 180), C3(255, 204, 60), C3(230, 170, 40), C3(255, 255, 255), C3(210, 70, 70), C3(210, 70, 70), C3(250, 250, 250), C3(214, 104, 46), 0.76},
}
for _, d in ipairs(NUEVOS) do
	local viejo = SS.Reparto:FindFirstChild(d[1]) if viejo then viejo:Destroy() end
	local m = SS.Reparto.Leo:Clone() m.Name = d[1]
	local PIEL, TOP, TOP2, CUELLO, MUSLO, PIERNA, ZAP, PELO = d[2], d[3], d[4], d[5], d[6], d[7], d[8], d[9]
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			if p:IsA("UnionOperation") then p.UsePartColor = true end
			local n = p.Name
			if n == "V_Cabeza" or n == "V_Puno" then p.Color = PIEL
			elseif n == "V_Torso" or n == "V_BrazoSup" or n == "V_Antebrazo" then p.Color = TOP p.Material = Enum.Material.Fabric
			elseif n == "FranjaBaja" or n == "PunoRojo" then p.Color = TOP2 p.Material = Enum.Material.Fabric
			elseif n == "Camiseta" then p.Color = TOP2
			elseif n == "Parche" then p:Destroy()
			elseif n == "CuelloBlanco" then p.Color = CUELLO
			elseif n == "V_Cinturon" or n == "V_Muslo" then p.Color = MUSLO p.Material = Enum.Material.Fabric
			elseif n == "V_Pierna" or n == "Doblez" then p.Color = PIERNA p.Material = Enum.Material.Fabric
			elseif n == "V_Pie" then p.Color = ZAP
			elseif n == "Suela" then p.Color = C3(240, 240, 235)
			elseif n == "Pelo" or n:find("^Punta") then p.Color = PELO
			elseif n == "GafasMarco" or n == "Puente" or n == "Lente" then p:Destroy()
			end
		end
	end
	local H = m.Head local hs = H.Size
	if d[1] == "Nina" then
		-- dos coletas con moño
		for _, s in ipairs({-1, 1}) do
			pegar(m, "Head", "Coleta", V(0.62, 0.62, 0.62), CF(s * (hs.X / 2 + 0.18), 0.15, 0.25), PELO, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
			pegar(m, "Head", "Coleta2", V(0.46, 0.5, 0.46), CF(s * (hs.X / 2 + 0.3), -0.3, 0.3), PELO, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
			pegar(m, "Head", "Mono", V(0.3, 0.26, 0.3), CF(s * (hs.X / 2 + 0.05), 0.42, 0.22), C3(255, 90, 140), Enum.Material.SmoothPlastic)
		end
		-- falda (aro alrededor de la cadera)
		local D = m.V_Torso.Size.Z
		pegar(m, "LowerTorso", "Falda", V(m.V_Torso.Size.X + 0.3, 0.75, D + 0.35), CF(0, -0.35, 0), MUSLO, Enum.Material.Fabric)
	elseif d[1] == "K1" then
		pegar(m, "Head", "Gorra", V(hs.X + 0.12, 0.34, hs.Z + 0.1), CF(0, hs.Y / 2 + 0.05, 0), C3(230, 60, 60), Enum.Material.Fabric)
		pegar(m, "Head", "Visera", V(hs.X * 0.8, 0.08, 0.6), CF(0, hs.Y / 2 - 0.05, -hs.Z / 2 - 0.25), C3(230, 60, 60), Enum.Material.Fabric)
	end
	local hum = m:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayName = d[1] end
	m:ScaleTo(d[10])
	m.Parent = SS.Reparto
end
-- ===== carpeta del short =====
local x = RS:FindFirstChild("ShortAbrazos") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortAbrazos" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Nina", "Leo", "V1", "V2", "V3", "V4", "V5", "K1", "K2"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_Abrazos") if y then y:Destroy() end
local r = PAQ.Rodaje_Abrazos:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO Abrazos: Nina, K1 y K2 en el Reparto, ShortAbrazos listo, rodaje en StarterPlayerScripts")
return true
