-- Instalador del short "Everybody goes out partying… except me" (ModuleScript; se ejecuta con require desde el paquete).
-- Apaga los scripts de otros shorts, crea 5 vecinos con el cuerpo articulado de Leo (y los guarda en el Reparto),
-- arma ReplicatedStorage/ShortFiesta (Reparto, Escena, Planos) y el LocalScript de rodaje.
local PAQ = script.Parent
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V, C3 = Vector3.new, Color3.fromRGB
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do
	for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Fiesta") then s.Enabled = false end end
end
for _, n in ipairs({"ActoresCtrlZ", "ActoresDetective", "Actores", "PropsShort", "VitrinaReparto", "VitrinaMax", "ActoresFiesta"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
workspace.StreamingEnabled = false
-- ===== vecinos =====
local VEC = {
	{"V1", C3(241, 194, 160), C3(226, 110, 150), C3(190, 80, 120), C3(60, 60, 90), C3(40, 28, 24), C3(240, 240, 240), false, 0.96},
	{"V2", C3(198, 140, 100), C3(70, 140, 90), C3(50, 110, 70), C3(90, 80, 60), C3(240, 200, 90), C3(80, 50, 40), false, 1.0},
	{"V3", C3(120, 80, 56), C3(60, 100, 190), C3(40, 70, 150), C3(40, 40, 46), C3(20, 18, 18), C3(220, 60, 50), false, 1.02},
	{"V4", C3(250, 218, 186), C3(230, 140, 50), C3(190, 110, 40), C3(118, 84, 60), C3(206, 96, 42), C3(150, 52, 48), true, 0.94},
	{"V5", C3(230, 180, 140), C3(150, 90, 200), C3(110, 60, 160), C3(230, 230, 235), C3(90, 60, 40), C3(60, 60, 70), false, 0.98},
}
for _, d in ipairs(VEC) do
	local viejo = SS.Reparto:FindFirstChild(d[1]) if viejo then viejo:Destroy() end
	local m = SS.Reparto.Leo:Clone() m.Name = d[1]
	local PIEL, TOP, TOP2, PANT, PELO, ZAP, GAFAS = d[2], d[3], d[4], d[5], d[6], d[7], d[8]
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			if p:IsA("UnionOperation") then p.UsePartColor = true end
			local n = p.Name
			if n == "V_Cabeza" or n == "V_Puno" then p.Color = PIEL
			elseif n == "V_Torso" or n == "V_BrazoSup" or n == "V_Antebrazo" then p.Color = TOP p.Material = Enum.Material.Fabric
			elseif n == "FranjaBaja" or n == "PunoRojo" then p.Color = TOP2 p.Material = Enum.Material.Fabric
			elseif n == "Camiseta" then p.Color = TOP2
			elseif n == "Parche" then p:Destroy()
			elseif n == "CuelloBlanco" then p.Color = C3(245, 245, 240)
			elseif n == "V_Cinturon" or n == "V_Muslo" or n == "V_Pierna" or n == "Doblez" then p.Color = PANT p.Material = Enum.Material.Fabric
			elseif n == "V_Pie" then p.Color = ZAP
			elseif n == "Suela" then p.Color = C3(240, 240, 235)
			elseif n == "Pelo" or n:find("^Punta") then p.Color = PELO
			elseif n == "GafasMarco" or n == "Puente" or n == "Lente" then if not GAFAS then p:Destroy() end
			end
		end
	end
	local hum = m:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayName = d[1] end
	m:ScaleTo(d[9])
	m.Parent = SS.Reparto
end
-- ===== carpeta del short =====
local x = RS:FindFirstChild("ShortFiesta") if x then x:Destroy() end
local f = Instance.new("Folder") f.Name = "ShortFiesta" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo", "V1", "V2", "V3", "V4", "V5"}) do SS.Reparto[n]:Clone().Parent = rep end
PAQ.Escena:Clone().Parent = f
PAQ.Planos:Clone().Parent = f
local y = SPS:FindFirstChild("Rodaje_Fiesta") if y then y:Destroy() end
local r = PAQ.Rodaje_Fiesta:Clone() r.Enabled = true r.Parent = SPS
print("INSTALADO Fiesta: vecinos V1-V5 en el Reparto, ShortFiesta listo, rodaje en StarterPlayerScripts")
return true
