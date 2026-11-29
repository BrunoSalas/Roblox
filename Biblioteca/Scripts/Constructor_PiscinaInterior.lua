-- Convierte el set de la piscina en interior con luces tenues (barra de comandos). Crea PiscinaSet.Interior.
local V, C3 = Vector3.new, Color3.fromRGB
local M = Enum.Material
local L = game:GetService("Lighting")
local S = workspace.PiscinaSet
for _, n in ipairs({"Cerca", "Sombrilla", "Interior"}) do
	for _, x in ipairs(S:GetChildren()) do if x.Name == n then x:Destroy() end end
end
local silla = S:FindFirstChild("SillaSalvavidas")
if silla then for _, n in ipairs({"Sombrilla", "PaloSombrilla"}) do local x = silla:FindFirstChild(n) if x then x:Destroy() end end end
local I = Instance.new("Model") I.Name = "Interior" I.Parent = S
local function parte(n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.Color = c
	x.Material = mat or M.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = I return x
end
local function luz(p, cls, color, rango, brillo, sombras)
	local l = Instance.new(cls) l.Color = color l.Range = rango l.Brightness = brillo l.Shadows = sombras or false l.Parent = p return l
end
local X0, X1, Z0, Z1, Y0, Y1 = 32.6, 79.4, 96.6, 159.4, 0.6, 22
local pared, zocalo, marco = C3(184, 208, 214), C3(60, 120, 160), C3(240, 240, 235)
local vidrio = C3(40, 60, 110)

-- paredes largas (oeste y este) con ventanales
local function paredLarga(x)
	parte("ZocaloL", V(0.6, 4.4, Z1 - Z0), CFrame.new(x, Y0 + 2.2, (Z0 + Z1) / 2), zocalo, M.CeramicTiles)
	parte("AltaL", V(0.6, 6, Z1 - Z0), CFrame.new(x, Y1 - 3, (Z0 + Z1) / 2), pared, M.Plaster)
	local z = Z0 local i = 0
	while z < Z1 - 0.1 do
		local ancho = (i % 2 == 0) and 4 or 6
		if z + ancho > Z1 then ancho = Z1 - z end
		local zc = z + ancho / 2
		if i % 2 == 0 then
			parte("Pilar", V(0.6, 11.6, ancho), CFrame.new(x, Y0 + 4.4 + 5.8, zc), pared, M.Plaster)
		else
			local g = parte("Ventana", V(0.2, 11.6, ancho), CFrame.new(x, Y0 + 4.4 + 5.8, zc), vidrio, M.Glass)
			g.Transparency = 0.55 g.CastShadow = false
			parte("Parteluz", V(0.3, 11.6, 0.25), CFrame.new(x, Y0 + 4.4 + 5.8, zc), marco)
			parte("Travesano", V(0.3, 0.25, ancho), CFrame.new(x, Y0 + 9.6, zc), marco)
		end
		z = z + ancho i = i + 1
	end
end
paredLarga(X0) paredLarga(X1)

-- pared norte con puerta doble
local zn = Z0
parte("ZocaloN1", V(21.4, 4.4, 0.6), CFrame.new(X0 + 10.7, Y0 + 2.2, zn), zocalo, M.CeramicTiles)
parte("ZocaloN2", V(21.4, 4.4, 0.6), CFrame.new(X1 - 10.7, Y0 + 2.2, zn), zocalo, M.CeramicTiles)
parte("ParedN1", V(21.4, 17, 0.6), CFrame.new(X0 + 10.7, Y0 + 4.4 + 8.5, zn), pared, M.Plaster)
parte("ParedN2", V(21.4, 17, 0.6), CFrame.new(X1 - 10.7, Y0 + 4.4 + 8.5, zn), pared, M.Plaster)
parte("SobrePuerta", V(4, 12.4, 0.6), CFrame.new(56, Y0 + 9 + 6.2, zn), pared, M.Plaster)
for _, x in ipairs({54.95, 57.05}) do local h = parte("Hoja", V(2.1, 9, 0.3), CFrame.new(x, Y0 + 4.5, zn + 0.1), C3(150, 105, 70), M.WoodPlanks) end
parte("MarcoPuerta", V(4.6, 0.5, 0.8), CFrame.new(56, Y0 + 9.2, zn), marco)
local salida = parte("Salida", V(2.4, 0.9, 0.2), CFrame.new(56, Y0 + 10.4, zn + 0.45), C3(40, 200, 90), M.Neon)
luz(salida, "PointLight", C3(90, 255, 140), 6, 0.6)

-- pared sur con cartel ¡SHHH!
parte("ZocaloS", V(X1 - X0, 4.4, 0.6), CFrame.new(56, Y0 + 2.2, Z1), zocalo, M.CeramicTiles)
local ps = parte("ParedS", V(X1 - X0, 17, 0.6), CFrame.new(56, Y0 + 4.4 + 8.5, Z1), pared, M.Plaster)
local cart = parte("CartelShh", V(16, 5, 0.2), CFrame.new(56, 15.5, Z1 - 0.45), C3(30, 40, 70))
local g = Instance.new("SurfaceGui") g.Face = Enum.NormalId.Back g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 50 g.LightInfluence = 0.3 g.Parent = cart
local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = 1 t.TextScaled = true t.Font = Enum.Font.FredokaOne
t.Text = "🤫 SHHH…" t.TextColor3 = C3(255, 230, 120) t.Parent = g
luz(cart, "SurfaceLight", C3(255, 220, 140), 8, 0.8).Face = Enum.NormalId.Back

-- techo con vigas y lámparas colgantes
local techo = parte("Techo", V(X1 - X0 + 1.2, 0.8, Z1 - Z0 + 1.2), CFrame.new(56, Y1 + 0.4, (Z0 + Z1) / 2), C3(215, 205, 190), M.WoodPlanks)
for z = Z0 + 5, Z1 - 4, 7 do parte("Viga", V(X1 - X0, 1.2, 0.9), CFrame.new(56, Y1 - 0.6, z), C3(120, 85, 55), M.Wood) end
parte("VigaLarga", V(1, 1.4, Z1 - Z0), CFrame.new(56, Y1 - 1.3, (Z0 + Z1) / 2), C3(110, 78, 50), M.Wood)
for _, z in ipairs({103, 117, 131, 145, 156}) do
	for _, x in ipairs({44, 68}) do
		parte("Cable", V(0.1, 5, 0.1), CFrame.new(x, Y1 - 2.5, z), C3(30, 30, 30))
		local pantalla = parte("Pantalla", V(2.2, 1.1, 2.2), CFrame.new(x, Y1 - 5.4, z), C3(40, 45, 50), M.Metal, Enum.PartType.Ball)
		local foco = parte("Foco", V(0.9, 0.9, 0.9), CFrame.new(x, Y1 - 6.0, z), C3(255, 205, 140), M.Neon, Enum.PartType.Ball)
		luz(foco, "PointLight", C3(255, 190, 120), 20, 0.55, true)
	end
end
-- apliques de pared (luz cálida hacia arriba)
for _, z in ipairs({108, 128, 148}) do
	for _, q in ipairs({{X0 + 0.45, 1}, {X1 - 0.45, -1}}) do
		local a = parte("Aplique", V(0.4, 0.7, 1.4), CFrame.new(q[1], 7.5, z), C3(255, 215, 160), M.Neon)
		luz(a, "PointLight", C3(255, 180, 110), 10, 0.45)
	end
end

-- luces del vaso más fuertes (la piscina brilla en la penumbra)
for _, x in ipairs(S.Vaso:GetChildren()) do
	if x.Name == "Luz" then local pl = x:FindFirstChildOfClass("PointLight") if pl then pl.Range = 18 pl.Brightness = 2.2 pl.Shadows = false end x.Size = V(0.15, 1.2, 2.4) end
end
local fondo = S.Vaso:FindFirstChild("Fondo")
if fondo and not fondo:FindFirstChild("BrilloFondo") then
	local sl = luz(fondo, "SurfaceLight", C3(90, 200, 255), 14, 1.2) sl.Name = "BrilloFondo" sl.Face = Enum.NormalId.Top sl.Angle = 120
end
local agua = S.Vaso:FindFirstChild("Agua") if agua then agua.Color = C3(30, 150, 210) agua.Transparency = 0.3 end

-- luz de atardecer tenue (solo en este lugar del short)
L.ClockTime = 18.4
L.Brightness = 1.2
L.ExposureCompensation = -0.15
L.Ambient = C3(38, 42, 58)
L.OutdoorAmbient = C3(70, 72, 95)
L.ColorShift_Top = C3(255, 170, 120)
local atm = L:FindFirstChildOfClass("Atmosphere") if atm then atm.Haze = 1.2 atm.Color = C3(230, 160, 140) atm.Decay = C3(120, 90, 130) end
local bloom = L:FindFirstChildOfClass("BloomEffect") if bloom then bloom.Intensity = 0.7 bloom.Size = 30 bloom.Threshold = 1.4 end
print("INTERIOR listo", #I:GetChildren())
