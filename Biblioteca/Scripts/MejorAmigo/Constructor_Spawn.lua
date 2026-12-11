-- Constructor del set "Todos aparecen con su mejor amigo" (ModuleScript; require desde el paquete).
-- Usa el parque de SetAbrazos (mismo origen O = (-22, 0, 48)). Agrega el SPAWN del pueblo, el cartel del Spawn Day,
-- los rayos de aparición y los dos vasos. Todo en workspace.SetSpawn. Nada flota: el cartel tiene postes al suelo.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local M = Enum.Material
assert(workspace:FindFirstChild("SetAbrazos"), "falta SetAbrazos (abrir la copia de AbrazoVida.rbxl)")
local old = workspace:FindFirstChild("SetSpawn") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetSpawn" SET.Parent = workspace
local function carpeta(n, p) local f = Instance.new("Folder") f.Name = n f.Parent = p or SET return f end
local SU, CA, PR = carpeta("Suelos"), carpeta("Cartel"), carpeta("Props")
local function pz(par, nm, s, cf, col, mat, ex)
	local p = Instance.new("Part") p.Name = nm p.Size = s p.CFrame = cf p.Color = col p.Material = mat or M.SmoothPlastic
	p.Anchored = true p.CanCollide = false p.CanTouch = false p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if ex then for k, v in pairs(ex) do p[k] = v end end
	p:SetAttribute("CF0", cf)
	p.Parent = par return p
end
local SP = W(9, 0, 0)
-- ===== plataforma del spawn (cilindro bajo, borde de neón, estrella) =====
local base = pz(SU, "SpawnBase", V(0.3, 6.4, 6.4), CF(SP + V(0, -0.05, 0)) * CFrame.Angles(0, 0, rad(90)), C3(150, 156, 168), M.Concrete, {Shape = Enum.PartType.Cylinder})
local aro = pz(PR, "SpawnAro", V(0.06, 6.0, 6.0), CF(SP + V(0, 0.10, 0)) * CFrame.Angles(0, 0, rad(90)), C3(90, 220, 255), M.Neon, {Shape = Enum.PartType.Cylinder, CastShadow = false})
pz(SU, "SpawnCentro", V(0.06, 5.2, 5.2), CF(SP + V(0, 0.11, 0)) * CFrame.Angles(0, 0, rad(90)), C3(120, 126, 140), M.Concrete, {Shape = Enum.PartType.Cylinder, CastShadow = false})
-- estrella del spawn (decal plano con texto, sobre la plataforma, sin ser coplanar)
local est = pz(PR, "SpawnMarca", V(3.2, 0.02, 3.2), CF(SP + V(0, 0.16, 0)), C3(120, 126, 140), M.SmoothPlastic, {Transparency = 1, CastShadow = false})
local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Top sg.CanvasSize = Vector2.new(400, 400) sg.LightInfluence = 0.4 sg.Parent = est
local tl = Instance.new("TextLabel") tl.Size = UDim2.fromScale(1, 1) tl.BackgroundTransparency = 1 tl.Text = utf8.char(9733) tl.TextScaled = true
tl.Font = Enum.Font.FredokaOne tl.TextColor3 = C3(210, 245, 255) tl.TextTransparency = 0.15 tl.Parent = sg
-- ===== rayos de aparición (pool, empiezan fuera) =====
for i = 1, 4 do
	local r = pz(PR, "Rayo" .. i, V(9, 2.2, 2.2), CF(0, -300, 0), C3(140, 235, 255), M.Neon, {Shape = Enum.PartType.Cylinder, Transparency = 0.3, CastShadow = false})
	local l = Instance.new("PointLight") l.Color = C3(140, 235, 255) l.Range = 12 l.Brightness = 3 l.Parent = r
end
-- ===== cartel del Spawn Day: dos postes al suelo + tablero que mira a -Z =====
local CZ = 4.8
for _, s in ipairs({-1, 1}) do pz(CA, "Poste", V(0.4, 5.6, 0.4), CF(W(9 + s * 3.4, 2.8, CZ)), C3(110, 76, 46), M.Wood) end
local tab = pz(CA, "Tablero", V(7.6, 2.4, 0.3), CF(W(9, 4.6, CZ)), C3(255, 236, 200), M.SmoothPlastic)
pz(CA, "Marco", V(7.9, 2.7, 0.24), CF(W(9, 4.6, CZ + 0.05)), C3(230, 70, 110), M.SmoothPlastic)
local g = Instance.new("SurfaceGui") g.Name = "Texto" g.Face = Enum.NormalId.Front g.CanvasSize = Vector2.new(760, 240) g.LightInfluence = 0.3 g.Parent = tab
local t1 = Instance.new("TextLabel") t1.Name = "T1" t1.Size = UDim2.fromScale(1, 0.62) t1.BackgroundTransparency = 1 t1.Font = Enum.Font.FredokaOne
t1.TextScaled = true t1.Text = "\u{00A1}FELIZ SPAWN DAY!" t1.TextColor3 = C3(230, 60, 100) t1.TextStrokeTransparency = 0.6 t1.Parent = g
local t2 = Instance.new("TextLabel") t2.Name = "T2" t2.Position = UDim2.fromScale(0.25, 0.6) t2.Size = UDim2.fromScale(0.5, 0.36) t2.BackgroundTransparency = 1
t2.Font = Enum.Font.FredokaOne t2.TextScaled = true t2.Text = "A\u{00D1}O 1" t2.TextColor3 = C3(60, 60, 80) t2.Parent = g
-- banderines entre los postes (triángulos de colores colgando bajo el tablero)
local COL = {C3(240, 90, 120), C3(255, 210, 70), C3(90, 200, 255), C3(140, 220, 110)}
for i = 0, 9 do
	local x = 9 - 3.2 + i * 0.71
	pz(CA, "Banderin", V(0.5, 0.6, 0.06), CF(W(x, 3.05, CZ - 0.05)) * CFrame.Angles(0, 0, rad(45)), COL[i % 4 + 1], M.SmoothPlastic, {CastShadow = false})
end
-- ===== vasos (Max trae dos: uno para él y uno para su amigo) =====
for i = 1, 2 do
	local v = pz(PR, "Vaso" .. i, V(0.95, 0.62, 0.62), CF(0, -300, 0), C3(250, 250, 250), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
	local f = pz(PR, "Franja" .. i, V(0.32, 0.64, 0.64), CF(0, -300, 0), C3(230, 70, 110), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
	local j = pz(PR, "Jugo" .. i, V(0.04, 0.56, 0.56), CF(0, -300, 0), C3(255, 150, 40), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
end
-- la pelota de Abrazos no aparece en este short
local pa = workspace.SetAbrazos:FindFirstChild("Props")
if pa then for _, p in ipairs(pa:GetChildren()) do if p:IsA("BasePart") then p.CFrame = CF(0, -300, 0) end end end
print("SET Spawn listo")
return true
