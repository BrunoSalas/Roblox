-- Constructor del set "Leo me dio su unico corazon" (ModuleScript; require desde el paquete).
-- Usa el parque de SetAbrazos. Guarda SetAFK, SetSpawn y SetNOM en ServerStorage.SetsGuardados.
-- Arma workspace.SetCOR.Props: un corazon 3D (dos esferas + un bloque a 45 grados) por personaje; la escena los mueve.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
assert(workspace:FindFirstChild("SetAbrazos"), "falta SetAbrazos")
local SS = game:GetService("ServerStorage")
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder", SS)
guard.Name = "SetsGuardados"
for _, n in ipairs({"SetAFK", "SetSpawn", "SetNOM"}) do
	local x = workspace:FindFirstChild(n)
	if x then local y = guard:FindFirstChild(n) if y then y:Destroy() end x.Parent = guard end
end
local old = workspace:FindFirstChild("SetCOR") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetCOR" SET.Parent = workspace
local PR = Instance.new("Folder") PR.Name = "Props" PR.Parent = SET
local FUERA = CF(0, -300, 0)
local function pz(nm, s, shape, parent)
	local p = Instance.new("Part") p.Name = nm p.Size = s p.CFrame = FUERA p.Color = C3(255, 40, 70) p.Material = M.Neon
	p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = false p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent return p
end
for _, n in ipairs({"Max", "Leo", "V1", "V2", "V3", "V4", "V5", "K1"}) do
	local f = Instance.new("Folder") f.Name = "Cor" .. n f.Parent = PR
	pz("B1", V(0.62, 0.62, 0.62), Enum.PartType.Ball, f)
	pz("B2", V(0.62, 0.62, 0.62), Enum.PartType.Ball, f)
	pz("W", V(0.62, 0.62, 0.46), nil, f)
end
print("SET COR listo")
return true
