-- Constructor del set "Si te quedas AFK, alguien más te juega" (ModuleScript; require desde el paquete).
-- Usa el parque de SetAbrazos (O = (-22, 0, 48)). Guarda SetSpawn en ServerStorage.SetsGuardados.
-- Arma workspace.SetAFK: la sala AFK (cuarto gris cerrado, lejos y arriba, sin sombras para no oscurecer el parque),
-- la puerta de luz, el celular de Leo y la taza del vecino del café.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)
local RO = O + V(0, 300, 0)
local M = Enum.Material
assert(workspace:FindFirstChild("SetAbrazos"), "falta SetAbrazos (abrir la copia de MejorAmigo.rbxl)")
local SS = game:GetService("ServerStorage")
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder", SS)
guard.Name = "SetsGuardados"
local sp = workspace:FindFirstChild("SetSpawn") if sp then sp.Parent = guard end
local old = workspace:FindFirstChild("SetAFK") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetAFK" SET.Parent = workspace
local function carpeta(n, p) local f = Instance.new("Folder") f.Name = n f.Parent = p or SET return f end
local SA, PR = carpeta("Sala"), carpeta("Props")
local function pz(par, nm, s, cf, col, mat, ex)
	local p = Instance.new("Part") p.Name = nm p.Size = s p.CFrame = cf p.Color = col p.Material = mat or M.SmoothPlastic
	p.Anchored = true p.CanCollide = false p.CanTouch = false p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if ex then for k, v in pairs(ex) do p[k] = v end end
	p:SetAttribute("CF0", cf)
	p.Parent = par return p
end
-- ===== sala AFK: x en [-22, 22], z en [-15, 15], 14 de alto. Cerrada por los 6 lados =====
local GRIS, GRIS2 = C3(150, 152, 158), C3(120, 122, 130)
pz(SA, "Piso", V(46, 1, 32), CF(RO + V(0, -0.5, 0)), GRIS, M.Concrete)
pz(SA, "Techo", V(46, 1, 32), CF(RO + V(0, 14.5, 0)), GRIS2, M.Concrete)
pz(SA, "ParedN", V(46, 15, 1), CF(RO + V(0, 7, -15.5)), GRIS, M.Concrete)
pz(SA, "ParedS", V(46, 15, 1), CF(RO + V(0, 7, 15.5)), GRIS, M.Concrete)
pz(SA, "ParedE", V(1, 15, 32), CF(RO + V(22.5, 7, 0)), GRIS, M.Concrete)
pz(SA, "ParedO", V(1, 15, 32), CF(RO + V(-22.5, 7, 0)), GRIS, M.Concrete)
-- franjas de luz fría en el techo (un poco abajo del techo, sin tocarlo)
for i = -2, 2 do
	local f = pz(SA, "Luz", V(36, 0.2, 0.6), CF(RO + V(0, 13.85, i * 5.5)), C3(225, 235, 255), M.Neon)
	local l = Instance.new("SurfaceLight") l.Face = Enum.NormalId.Bottom l.Range = 18 l.Brightness = 1.2 l.Color = C3(225, 235, 255) l.Parent = f
end
-- la puerta de luz en la pared oeste (por donde entra Max y por donde salen)
local pt = pz(SA, "Puerta", V(0.3, 9, 6), CF(RO + V(-21.85, 4.5, 0)), C3(255, 255, 255), M.Neon)
local l = Instance.new("SurfaceLight") l.Face = Enum.NormalId.Right l.Range = 30 l.Brightness = 3 l.Color = C3(255, 250, 235) l.Parent = pt
pz(SA, "Marco", V(0.24, 9.8, 6.8), CF(RO + V(-21.92, 4.9, 0)), C3(200, 205, 215), M.SmoothPlastic)
-- ===== props =====
pz(PR, "Celular", V(0.55, 0.9, 0.08), CF(0, -300, 0), C3(25, 25, 30), M.SmoothPlastic)
pz(PR, "Pantalla", V(0.45, 0.78, 0.02), CF(0, -300, 0), C3(120, 200, 255), M.Neon)
pz(PR, "Taza", V(0.6, 0.62, 0.62), CF(0, -300, 0), C3(245, 245, 245), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
pz(PR, "Cafe", V(0.04, 0.54, 0.54), CF(0, -300, 0), C3(90, 55, 30), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
-- la pelota de Abrazos no aparece
local pa = workspace.SetAbrazos:FindFirstChild("Props")
if pa then for _, p in ipairs(pa:GetChildren()) do if p:IsA("BasePart") then p.CFrame = CF(0, -300, 0) end end end
print("SET AFK listo")
return true
