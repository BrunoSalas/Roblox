-- Instalador del short "Detective Max" (ModuleScript; se ejecuta con require desde la barra de comandos en modo edición).
-- Apaga los scripts de otros episodios, crea a Nico (y lo guarda en el Reparto), arma ReplicatedStorage/ShortDetective
-- (Reparto, Escena, Planos) y el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V, C3 = Vector3.new, Color3.fromRGB
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Detective") then s.Enabled = false end end end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
workspace.StreamingEnabled = false
-- ===== Nico: vecino nervioso (nuevo) a partir del cuerpo articulado de Leo =====
local viejo = SS.Reparto:FindFirstChild("Nico") if viejo then viejo:Destroy() end
local nico = SS.Reparto.Leo:Clone() nico.Name = "Nico"
local PIEL, SUETER, SUETER2, PANTALON, PELO, ZAP = C3(250, 218, 186), C3(214, 168, 58), C3(176, 132, 40), C3(118, 84, 60), C3(206, 96, 42), C3(150, 52, 48)
for _, p in ipairs(nico:GetDescendants()) do
	if p:IsA("BasePart") then
		if p:IsA("UnionOperation") then p.UsePartColor = true end
		local n = p.Name
		if n == "V_Cabeza" or n == "V_Puno" then p.Color = PIEL
		elseif n == "V_Torso" or n == "V_BrazoSup" or n == "V_Antebrazo" then p.Color = SUETER p.Material = Enum.Material.Fabric
		elseif n == "FranjaBaja" or n == "PunoRojo" then p.Color = SUETER2 p.Material = Enum.Material.Fabric
		elseif n == "Camiseta" then p.Color = SUETER2 p.Size = V(0.3, 0.3, 0.04)
		elseif n == "Parche" then p:Destroy()
		elseif n == "CuelloBlanco" then p.Color = C3(245, 245, 240)
		elseif n == "V_Cinturon" or n == "V_Muslo" or n == "V_Pierna" or n == "Doblez" then p.Color = PANTALON p.Material = Enum.Material.Fabric
		elseif n == "V_Pie" then p.Color = ZAP
		elseif n == "Suela" then p.Color = C3(240, 240, 235)
		elseif n == "Pelo" or n:find("^Punta") then p.Color = PELO
		elseif n == "GafasMarco" or n == "Puente" then p.Color = C3(60, 40, 30)
		elseif n == "Lente" then p.Color = C3(210, 235, 255) p.Material = Enum.Material.Glass p.Transparency = 0.55
		end
	end
end
-- rizos: las puntas del pelo más redondas
for _, p in ipairs(nico:GetChildren()) do if p:IsA("BasePart") and p.Name:find("^Punta") then p.Size = p.Size * V(1.1, 0.8, 1.1) end end
local hum = nico:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayName = "Nico" end
nico:ScaleTo(0.94)
nico.Parent = SS.Reparto
-- ===== carpeta del short =====
local x = RS:FindFirstChild("ShortDetective") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortDetective" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo", "Nico"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_Detective") if y then y:Destroy() end
local r = PAQ.Rodaje_Detective:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO Detective: Nico en el Reparto, ShortDetective listo, rodaje en StarterPlayerScripts")
return true
