-- Constructor del set de "¿Qué significa hus hus hus?" (ejecutar en Edit sobre una copia de SerieMax_Base).
-- Fuente seca en la plaza (0,0,0) y utilería: pan, carta, plato con chile, farol, anillo de respawn.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local old = workspace:FindFirstChild("SetQSH") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "SetQSH"
local function P(par, n, size, cf, color, mat, props)
	local p = Instance.new("Part") p.Name = n p.Size = size p.CFrame = cf p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic p.Anchored = true p.CanCollide = false p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if props then for k, v in pairs(props) do p[k] = v end end
	p.Parent = par return p
end
local function M(n, par) local m = Instance.new("Model") m.Name = n m.Parent = par or S return m end
-- 1) fuente de piedra, seca y con una grieta
do
	local F = M("Fuente")
	local piedra, piedra2 = C3(170, 165, 155), C3(140, 135, 128)
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		P(F, "Borde", V(2.0, 1.6, 1.0), CFrame.Angles(0, -a, 0) + V(math.cos(a) * 5, 0.8, math.sin(a) * 5), i % 2 == 0 and piedra or piedra2, Enum.Material.Cobblestone)
	end
	P(F, "Fondo", V(0.3, 9.6, 9.6), CF(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)), C3(120, 115, 108), Enum.Material.Slate, {Shape = Enum.PartType.Cylinder})
	P(F, "Columna", V(1.6, 4.2, 1.6), CF(0, 2.1, 0), piedra, Enum.Material.Cobblestone)
	P(F, "Plato", V(0.5, 4.2, 4.2), CF(0, 4.3, 0) * CFrame.Angles(0, 0, math.rad(90)), piedra2, Enum.Material.Cobblestone, {Shape = Enum.PartType.Cylinder})
	P(F, "Remate", V(1.2, 1.2, 1.2), CF(0, 5.1, 0), piedra, Enum.Material.Cobblestone, {Shape = Enum.PartType.Ball})
	P(F, "Grieta", V(0.12, 0.05, 3.2), CF(1.2, 0.32, 1.0) * CFrame.Angles(0, math.rad(35), 0), C3(60, 55, 50))
	P(F, "Charco", V(0.06, 1.6, 2.4), CF(-1.8, 0.31, -1.4) * CFrame.Angles(0, 0, math.rad(90)), C3(90, 140, 190), Enum.Material.Glass, {Shape = Enum.PartType.Cylinder, Transparency = 0.3})
	F.WorldPivot = CF(0, 0, 0)
end
-- 2) utilería
local FAR = CF(0, -400, 0)
do
	local pan = P(S, "Pan", V(1.4, 0.7, 0.7), FAR, C3(200, 140, 70), Enum.Material.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
	local carta = P(S, "Carta", V(1.3, 0.9, 0.08), FAR, C3(250, 245, 230))
	local sello = P(S, "Sello", V(0.25, 0.3, 0.04), FAR, C3(220, 50, 50))
	local plato = P(S, "Plato", V(0.15, 1.5, 1.5), FAR, C3(245, 245, 245), nil, {Shape = Enum.PartType.Cylinder})
	local chile = P(S, "Chile", V(1.0, 0.32, 0.32), FAR, C3(220, 30, 20), Enum.Material.SmoothPlastic, {Shape = Enum.PartType.Cylinder})
	local rabo = P(S, "Rabo", V(0.3, 0.12, 0.12), FAR, C3(60, 140, 50))
	local farol = P(S, "Farol", V(0.7, 0.9, 0.7), FAR, C3(255, 210, 120), Enum.Material.Neon)
	local pl = Instance.new("PointLight") pl.Name = "Luz" pl.Range = 16 pl.Brightness = 2.2 pl.Color = C3(255, 200, 120) pl.Shadows = false pl.Enabled = false pl.Parent = farol
	P(S, "FarolMarco", V(0.85, 0.12, 0.85), FAR, C3(40, 40, 45), Enum.Material.Metal)
	local anillo = P(S, "Anillo", V(0.2, 5, 5), FAR, C3(80, 255, 140), Enum.Material.Neon, {Shape = Enum.PartType.Cylinder, Transparency = 0.2, CastShadow = false})
	local humo = P(S, "Humo", V(1, 1, 1), FAR, C3(255, 255, 255), nil, {Transparency = 1})
	local pe = Instance.new("ParticleEmitter") pe.Name = "Vapor" pe.Enabled = false pe.Rate = 60 pe.Lifetime = NumberRange.new(0.6, 1.0)
	pe.Speed = NumberRange.new(4, 7) pe.SpreadAngle = Vector2.new(25, 25) pe.EmissionDirection = Enum.NormalId.Top
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1.8)})
	pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
	pe.Color = ColorSequence.new(C3(255, 120, 80), C3(230, 230, 230)) pe.Parent = humo
end
S.Parent = workspace
return "SetQSH ok"
