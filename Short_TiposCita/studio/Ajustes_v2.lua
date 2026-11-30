-- Ajustes v2: mesas más bajas, nuevo look de Max (fedora, bufanda morada, gabardina) y vista previa de Max y Pixel con consola.
local SS = game:GetService("ServerStorage")
local V, C3 = Vector3.new, Color3.fromRGB
local S = workspace.SetCafe
local Y0 = 0.2
local function P(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.Color = c x.CanCollide = false x.CanQuery = false
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end x.Parent = par return x
end
local CYL = Enum.PartType.Cylinder
local function vert(p) return CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2) end
-- ===== mesas a 2.7 (antes 3.2) =====
local function mesa(n, x, z, sombrilla, colTela)
	local old = S:FindFirstChild(n) if old then old.Name = n .. "_viejo" old.Parent = nil end
	local m = Instance.new("Model") m.Name = n m.Parent = S
	P(m, "Base", V(0.2, 1.8, 1.8), vert(V(x, Y0 + 0.1, z)), C3(35, 35, 38), Enum.Material.Metal, CYL)
	P(m, "Pata", V(2.5, 0.35, 0.35), vert(V(x, Y0 + 1.35, z)), C3(35, 35, 38), Enum.Material.Metal, CYL)
	P(m, "Tapa", V(0.22, 3.6, 3.6), vert(V(x, Y0 + 2.7, z)), C3(120, 82, 52), Enum.Material.Wood, CYL)
	P(m, "Borde", V(0.12, 3.75, 3.75), vert(V(x, Y0 + 2.58, z)), C3(70, 48, 30), Enum.Material.Wood, CYL)
	if sombrilla then
		P(m, "Palo", V(5.6, 0.18, 0.18), vert(V(x, Y0 + 5.5, z)), C3(230, 230, 225), Enum.Material.Metal, CYL)
		P(m, "Fleco", V(0.5, 7.0, 7.0), vert(V(x, Y0 + 7.35, z)), C3(245, 240, 228), Enum.Material.Fabric, CYL)
		for k = 0, 6 do
			local dd = 6.8 - k * 0.95
			P(m, "Tela", V(0.24, dd, dd), vert(V(x, Y0 + 7.7 + k * 0.17, z)), (k % 2 == 0) and colTela or C3(245, 240, 228), Enum.Material.Fabric, CYL)
		end
		P(m, "Punta", V(0.4, 0.4, 0.4), CFrame.new(x, Y0 + 8.45, z), colTela, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
end
mesa("Mesa1", 33, -6, false)
mesa("Mesa2", 28.5, -12.5, true, C3(46, 140, 90))
mesa("Mesa3", 28, 0.5, true, C3(200, 60, 60))
mesa("Mesa4", 37.5, 2.5, true, C3(46, 140, 90))

-- ===== nuevo look de Max =====
local R = SS.Reparto
if not R:FindFirstChild("Max_casco") then local o = R.Max:Clone() o.Name = "Max_casco" o.Parent = R end
local max = R.Max_casco:Clone() R.Max.Parent = nil max.Name = "Max" max.Parent = R
for _, x in ipairs(max:GetChildren()) do
	local n = x.Name
	if n:find("Casco") or n == "Stud" or n:find("Llave") or n == "StudPecho" or n == "Capucha" or x:IsA("BodyColors") or x:IsA("Accessory") then x:Destroy() end
end
local GAB, GABO, PANT, MOR, FED = C3(122, 84, 50), C3(92, 60, 36), C3(46, 40, 36), C3(118, 52, 170), C3(84, 56, 34)
for _, n in ipairs({"Torso", "Left Arm", "Right Arm"}) do max[n].Color = GAB end
for _, n in ipairs({"Left Leg", "Right Leg"}) do max[n].Color = PANT end
for _, x in ipairs(max:GetChildren()) do
	if x.Name == "Pelo" then x.Color = C3(96, 62, 36) end
	if x.Name == "Zapatilla" then x.Color = C3(38, 28, 22) end
end
local function pieza(base, n, s, off, col, mat, shape)
	local bp = max[base]
	local x = Instance.new("Part") x.Name = n x.Size = s x.Color = col x.Material = mat or Enum.Material.SmoothPlastic
	x.CanCollide = false x.CanQuery = false x.CanTouch = false x.Massless = true x.Anchored = false
	x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.CFrame = bp.CFrame * off x.Parent = max
	local w = Instance.new("WeldConstraint") w.Part0 = bp w.Part1 = x w.Parent = x
	return x
end
local CF = CFrame.new
-- gabardina: solapas, cinturón y faldón
pieza("Torso", "Solapa", V(0.35, 1.3, 0.06), CF(-0.32, 0.25, -0.52) * CFrame.Angles(0, 0, -0.25), GABO, Enum.Material.Fabric)
pieza("Torso", "Solapa", V(0.35, 1.3, 0.06), CF(0.32, 0.25, -0.52) * CFrame.Angles(0, 0, 0.25), GABO, Enum.Material.Fabric)
pieza("Torso", "Cinturon", V(2.06, 0.22, 1.06), CF(0, -0.55, 0), GABO, Enum.Material.Leather)
pieza("Torso", "Hebilla", V(0.3, 0.22, 0.06), CF(0, -0.55, -0.55), C3(200, 170, 90), Enum.Material.Metal)
for _, b in ipairs({{"Left Leg", -1}, {"Right Leg", 1}}) do
	pieza(b[1], "Faldon", V(1.04, 1.3, 1.08), CF(0, 0.32, 0), GAB, Enum.Material.Fabric)
end
for k = 0, 3 do pieza("Torso", "Boton", V(0.14, 0.14, 0.05), CF(0.12, 0.55 - k * 0.35, -0.53), GABO) end
-- bufanda morada
pieza("Torso", "Bufanda", V(1.35, 0.4, 1.15), CF(0, 1.08, 0), MOR, Enum.Material.Fabric)
pieza("Torso", "BufandaPunta", V(0.42, 1.15, 0.14), CF(0.45, 0.38, -0.6) * CFrame.Angles(0, 0, 0.08), MOR, Enum.Material.Fabric)
-- fedora café con cinta morada
local hs = max.Head.Size
pieza("Head", "FedoraAla", V(0.12, 2.15, 2.15), CF(0, hs.Y * 0.62, 0) * CFrame.Angles(0, 0, math.pi / 2), FED, Enum.Material.Fabric, CYL)
pieza("Head", "FedoraCopa", V(1.35, 0.62, 1.25), CF(0, hs.Y * 0.62 + 0.36, 0), FED, Enum.Material.Fabric)
pieza("Head", "FedoraCinta", V(1.38, 0.16, 1.28), CF(0, hs.Y * 0.62 + 0.13, 0), MOR, Enum.Material.Fabric)
pieza("Head", "FedoraHundido", V(0.5, 0.08, 1.0), CF(0, hs.Y * 0.62 + 0.68, 0), C3(70, 46, 28), Enum.Material.Fabric)

-- ===== vista previa: Max nuevo =====
local pv = workspace:FindFirstChild("PreviaV2") if pv then pv.Parent = nil end
pv = Instance.new("Folder") pv.Name = "PreviaV2" pv.Parent = workspace
local m = R.Max:Clone() m.Parent = pv
for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
local cf, sz = m:GetBoundingBox()
m:PivotTo(CFrame.new(V(31, m:GetPivot().Position.Y - (cf.Position.Y - sz.Y / 2), 9)) * CFrame.Angles(0, math.pi * 0.85, 0))
local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.lookAt(V(31, 3.6, 15.5), V(31, 3, 9)) cam.FieldOfView = 45
print("AJUSTES v2 listo")
