-- Constructor del set "Aquí, si mientes, tu nombre cambia" (ModuleScript; require desde el paquete).
-- Usa el parque de SetAbrazos. Guarda SetAFK y SetSpawn en ServerStorage.SetsGuardados.
-- Arma workspace.SetNOM.Props: el sombrero horrible de Leo y la crema en la cara de la vecina (todo sigue a la cabeza por script).
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local M = Enum.Material
assert(workspace:FindFirstChild("SetAbrazos"), "falta SetAbrazos (abrir la copia de AFK.rbxl)")
local SS = game:GetService("ServerStorage")
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder", SS)
guard.Name = "SetsGuardados"
for _, n in ipairs({"SetAFK", "SetSpawn"}) do local x = workspace:FindFirstChild(n) if x then x.Parent = guard end end
local old = workspace:FindFirstChild("SetNOM") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetNOM" SET.Parent = workspace
local PR = Instance.new("Folder") PR.Name = "Props" PR.Parent = SET
local FUERA = CF(0, -300, 0)
local function pz(nm, s, col, mat, ex)
	local p = Instance.new("Part") p.Name = nm p.Size = s p.CFrame = FUERA p.Color = col p.Material = mat or M.SmoothPlastic
	p.Anchored = true p.CanCollide = false p.CanTouch = false p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if ex then for k, v in pairs(ex) do p[k] = v end end
	p.Parent = PR return p
end
-- sombrero horrible: ala verde lima, copa alta rosada con lunares, banda naranja, pluma amarilla gigante y pompón
pz("SomAla", V(0.15, 2.4, 2.4), C3(150, 230, 60), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
pz("SomCopa", V(1.7, 1.45, 1.45), C3(255, 105, 200), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
pz("SomBanda", V(0.3, 1.5, 1.5), C3(255, 140, 20), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
pz("SomPluma", V(0.2, 2.0, 0.55), C3(255, 230, 40), M.SmoothPlastic)
pz("SomPompon", V(0.65, 0.65, 0.65), C3(80, 220, 255), M.SmoothPlastic, {Shape = Enum.PartType.Ball})
for i = 1, 4 do pz("SomLunar" .. i, V(0.06, 0.3, 0.3), C3(255, 255, 255), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder, CastShadow = false}) end
-- crema de torta en la cara de la vecina
pz("Crema1", V(0.6, 0.6, 0.6), C3(255, 250, 240), M.SmoothPlastic, {Shape = Enum.PartType.Ball, CastShadow = false})
pz("Crema2", V(0.38, 0.38, 0.38), C3(255, 250, 240), M.SmoothPlastic, {Shape = Enum.PartType.Ball, CastShadow = false})
pz("Fresa", V(0.18, 0.18, 0.18), C3(230, 30, 50), M.SmoothPlastic, {Shape = Enum.PartType.Ball, CastShadow = false})
local pa = workspace.SetAbrazos:FindFirstChild("Props")
if pa then for _, p in ipairs(pa:GetChildren()) do if p:IsA("BasePart") then p.CFrame = FUERA end end end
print("SET NOM listo")
return true
