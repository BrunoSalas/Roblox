-- Parche 1 del obby: letrero a la esquina, poste del cartel secreto más afuera, silla de playa mirando al arco (más ancha, sin apoyabrazos para que el brazo no la atraviese)
local V, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local O = V(0, 150, 0) local function R(x, y, z) return CF(O + V(x, y, z)) end
local OB = workspace.ObbyAtajo local DEC = OB.Decorado
local giro = R(-13.5, 0, 8) * CFrame.Angles(0, math.rad(-30), 0)
local postes = {} for _, p in ipairs(DEC:GetChildren()) do if p.Name == "Poste" then table.insert(postes, p) end end
postes[1].CFrame = giro * CF(-1.6, 3, 0.2) postes[2].CFrame = giro * CF(1.6, 3, 0.2)
DEC.Letrero.Size = V(4.4, 2.6, 0.35) DEC.Letrero.CFrame = giro * CF(0, 4.6, 0)
DEC.PosteSecreto.CFrame = R(16.2, 1.5, 8.2) DEC.CartelSecreto.CFrame = R(16.2, 3.1, 8.1)
DEC.Silla:Destroy()
local silla = Instance.new("Folder") silla.Name = "Silla" silla.Parent = DEC
local M = Enum.Material
local function P(n, s, cf, c, mat) local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = false x.Color = c x.Material = mat or M.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth x.Parent = silla return x end
local SB = R(6.5, 0, 73) * CFrame.Angles(0, math.rad(20), 0)
for _, x in ipairs({-1.3, 1.3}) do
	P("Pata", V(0.18, 1.1, 0.18), SB * CF(x, 0.55, -0.9), C3(240, 240, 240), M.Metal)
	P("Pata", V(0.18, 1.1, 0.18), SB * CF(x, 0.55, 0.9), C3(240, 240, 240), M.Metal)
end
for k = 0, 4 do P("Lona", V(2.5, 0.1, 0.42), SB * CF(0, 1.1, -0.9 + k * 0.42), (k % 2 == 0) and C3(60, 170, 230) or C3(250, 250, 250), M.Fabric) end
for k = 0, 4 do P("Respaldo", V(2.5, 0.42, 0.1), SB * CF(0, 1.3 + k * 0.4, 1.15 + 0.15 * k) * CFrame.Angles(math.rad(-20), 0, 0), (k % 2 == 0) and C3(60, 170, 230) or C3(250, 250, 250), M.Fabric) end
print("PARCHE1 OK")
