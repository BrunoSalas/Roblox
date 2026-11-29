-- Constructor del set "Piscina que escucha" (barra de comandos). Crea workspace.PiscinaSet (estático).
-- Centro de la piscina (56, 0, 128). Cubierta: x 33..79, z 97..159, tope y = 0.6. Vaso: x 46..66, z 106..150, fondo y = -12.
local V, C3 = Vector3.new, Color3.fromRGB
local M = Enum.Material
local old = workspace:FindFirstChild("PiscinaSet") if old then old:Destroy() end
local S = Instance.new("Folder") S.Name = "PiscinaSet" S.Parent = workspace
local function parte(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.Color = c
	x.Material = mat or M.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local function grupo(n) local f = Instance.new("Model") f.Name = n f.Parent = S return f end
local function texto(p, txt, color, cara, fuente)
	local g = Instance.new("SurfaceGui") g.Face = cara or Enum.NormalId.Front g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 60 g.LightInfluence = 1 g.Parent = p
	local l = Instance.new("TextLabel") l.Size = UDim2.fromScale(1, 1) l.BackgroundTransparency = 1 l.Text = txt l.TextScaled = true l.RichText = true
	l.Font = fuente or Enum.Font.FredokaOne l.TextColor3 = color l.Parent = g
end

-- 1. Mover árboles y quitar pasto dentro del área
local caja = workspace:GetPartBoundsInBox(CFrame.new(56, 6, 128), V(52, 14, 70))
local movidos, quitados, vistos = 0, 0, {}
local nuevos = {V(26, 0, 104), V(24, 0, 128), V(27, 0, 152), V(88, 0, 120), V(87, 0, 144), V(90, 0, 100), V(25, 0, 116)}
for _, p in ipairs(caja) do
	if not p:IsDescendantOf(S) and p.Name ~= "Baseplate" and not p:IsDescendantOf(workspace.Terrain) then
		local top = p
		while top.Parent and top.Parent ~= workspace and top.Parent.Name ~= "Pueblo" and top.Parent.Name ~= "Decorado" and not top.Parent:IsA("Folder") do top = top.Parent end
		if not vistos[top] then
			vistos[top] = true
			if top.Name == "Arbol" and top:IsA("Model") then
				movidos = movidos + 1
				local dst = nuevos[(movidos - 1) % #nuevos + 1]
				local cf, sz = top:GetBoundingBox()
				local piv = top:GetPivot()
				local baseY = cf.Position.Y - sz.Y / 2
				top:PivotTo(piv + V(dst.X - piv.X, -baseY, dst.Z - piv.Z))
			elseif top.Name == "Pasto" or top.Name == "Flor" then
				top:PivotTo(top:GetPivot() + V(0, -40, 0)) quitados = quitados + 1
			end
		end
	end
end

-- 2. Cavar el vaso en el terreno
workspace.Terrain:FillBlock(CFrame.new(56, -6.5, 128), V(22, 13.5, 46), M.Air)

-- 3. Cubierta (azulejos crema) con borde azul
local crema, azul, celeste = C3(246, 240, 226), C3(40, 120, 200), C3(150, 215, 240)
local cub = grupo("Cubierta")
parte(cub, "Norte", V(46, 1.2, 9), CFrame.new(56, 0, 101.5), crema, M.CeramicTiles)
parte(cub, "Sur", V(46, 1.2, 9), CFrame.new(56, 0, 154.5), crema, M.CeramicTiles)
parte(cub, "Oeste", V(13, 1.2, 44), CFrame.new(39.5, 0, 128), crema, M.CeramicTiles)
parte(cub, "Este", V(13, 1.2, 44), CFrame.new(72.5, 0, 128), crema, M.CeramicTiles)
parte(cub, "BordeN", V(21.6, 0.3, 0.8), CFrame.new(56, 0.7, 106.4), azul, M.SmoothPlastic)
parte(cub, "BordeS", V(21.6, 0.3, 0.8), CFrame.new(56, 0.7, 149.6), azul, M.SmoothPlastic)
parte(cub, "BordeO", V(0.8, 0.3, 44), CFrame.new(46.4, 0.7, 128), azul, M.SmoothPlastic)
parte(cub, "BordeE", V(0.8, 0.3, 44), CFrame.new(65.6, 0.7, 128), azul, M.SmoothPlastic)
-- franja exterior de la cubierta
parte(cub, "ZocaloN", V(46.4, 0.9, 0.4), CFrame.new(56, 0.15, 96.8), azul)
parte(cub, "ZocaloS", V(46.4, 0.9, 0.4), CFrame.new(56, 0.15, 159.2), azul)
parte(cub, "ZocaloO", V(0.4, 0.9, 62.4), CFrame.new(32.8, 0.15, 128), azul)
parte(cub, "ZocaloE", V(0.4, 0.9, 62.4), CFrame.new(79.2, 0.15, 128), azul)

-- 4. Vaso
local vaso = grupo("Vaso")
parte(vaso, "Fondo", V(20, 0.5, 44), CFrame.new(56, -12.25, 128), C3(80, 165, 215), M.CeramicTiles)
for i = -1, 1 do parte(vaso, "Carril", V(0.6, 0.1, 38), CFrame.new(56 + i * 5, -11.95, 128), C3(30, 70, 140)) end
parte(vaso, "ParedO", V(0.5, 12.6, 44), CFrame.new(45.75, -5.9, 128), celeste, M.CeramicTiles)
parte(vaso, "ParedE", V(0.5, 12.6, 44), CFrame.new(66.25, -5.9, 128), celeste, M.CeramicTiles)
parte(vaso, "ParedN", V(21, 12.6, 0.5), CFrame.new(56, -5.9, 105.75), celeste, M.CeramicTiles)
parte(vaso, "ParedS", V(21, 12.6, 0.5), CFrame.new(56, -5.9, 150.25), celeste, M.CeramicTiles)
for _, z in ipairs({114, 128, 142}) do
	for _, x in ipairs({46.05, 65.95}) do
		local l = parte(vaso, "Luz", V(0.15, 0.8, 1.6), CFrame.new(x, -3, z), C3(170, 245, 255), M.Neon)
		local pl = Instance.new("PointLight") pl.Color = C3(120, 220, 255) pl.Range = 10 pl.Brightness = 0.8 pl.Parent = l
	end
end
local agua = parte(vaso, "Agua", V(20, 11.6, 44), CFrame.new(56, -6, 128), C3(40, 160, 215), M.Glass)
agua.Transparency = 0.35 agua.Reflectance = 0.08 agua.CanCollide = false agua.CastShadow = false

-- 5. Baldosas para cruzar (pilares que asoman 0.45 sobre el agua)
local bal = grupo("Baldosas")
local B = {{55, 108.5}, {57.5, 113}, {55, 117.5}, {57.5, 122}, {56, 126.5}, {63.5, 131}, {63.5, 136}, {63.5, 141}, {63.5, 146}}
for i, q in ipairs(B) do
	local p = parte(bal, "B" .. i, V(3.4, 1.4, 3.4), CFrame.new(q[1], -0.45, q[2]), i % 2 == 0 and C3(255, 255, 255) or C3(235, 248, 255), M.CeramicTiles)
	parte(bal, "Borde" .. i, V(3.6, 0.2, 3.6), CFrame.new(q[1], -0.15, q[2]), azul)
end

-- 6. Cartel NO SALPICAR
local car = grupo("Cartel")
parte(car, "Poste", V(0.5, 6, 0.5), CFrame.new(51.5, 3.6, 104.6), C3(110, 80, 50), M.WoodPlanks)
local tab = parte(car, "Tabla", V(5.6, 3.4, 0.35), CFrame.new(51.5, 6.2, 104.35), C3(255, 255, 255))
parte(car, "Marco", V(6, 3.8, 0.3), CFrame.new(51.5, 6.2, 104.55), C3(220, 40, 40))
texto(tab, '<b>NO SALPICAR</b>\n<font color="#3a6fd0">NO SPLASHING</font>', C3(220, 40, 40), Enum.NormalId.Front)
car.PrimaryPart = tab

-- 7. Checkpoint al fondo
local chk = grupo("Checkpoint")
local pad = parte(chk, "Pad", V(6, 0.3, 6), CFrame.new(56, 0.75, 155.2), C3(70, 210, 90), M.SmoothPlastic)
parte(chk, "PadLuz", V(5, 0.05, 5), CFrame.new(56, 0.92, 155.2), C3(150, 255, 160), M.Neon)
parte(chk, "Mastil", V(0.4, 10, 0.4), CFrame.new(60, 5.6, 156.5), C3(235, 235, 240), M.Metal)
parte(chk, "Bola", V(0.8, 0.8, 0.8), CFrame.new(60, 10.8, 156.5), C3(255, 210, 40), M.SmoothPlastic, Enum.PartType.Ball)
local band = parte(chk, "Bandera", V(0.15, 2.6, 4), CFrame.new(60, 9.2, 158.6), C3(60, 200, 80))
texto(band, "✓", C3(255, 255, 255), Enum.NormalId.Right) texto(band, "✓", C3(255, 255, 255), Enum.NormalId.Left)
chk.PrimaryPart = pad

-- 8. Silla de salvavidas
local sal = grupo("SillaSalvavidas")
local blanco = C3(250, 250, 250)
for _, x in ipairs({74.2, 77}) do for _, z in ipairs({120.6, 123.4}) do parte(sal, "Pata", V(0.4, 7, 0.4), CFrame.new(x, 4.1, z), blanco, M.WoodPlanks) end end
parte(sal, "Asiento", V(3.4, 0.4, 3.4), CFrame.new(75.6, 7.6, 122), C3(220, 50, 50), M.WoodPlanks)
parte(sal, "Respaldo", V(0.4, 2.6, 3.4), CFrame.new(77.2, 9.1, 122), C3(220, 50, 50), M.WoodPlanks)
for y = 2, 6, 2 do parte(sal, "Peldano", V(0.4, 0.3, 2.8), CFrame.new(74.2, y + 0.6, 122), blanco, M.WoodPlanks) end
local som = parte(sal, "Sombrilla", V(6, 1, 6), CFrame.new(75.6, 12.6, 122), C3(255, 120, 40), M.Fabric, Enum.PartType.Ball)
parte(sal, "PaloSombrilla", V(0.2, 4.6, 0.2), CFrame.new(75.6, 10.2, 122), C3(80, 60, 40))

-- 9. Reposeras con sombrilla
local function reposera(x, z, color)
	local m = grupo("Reposera")
	parte(m, "Base", V(2.4, 0.4, 6), CFrame.new(x, 1.5, z), color, M.Fabric)
	parte(m, "Respaldo", V(2.4, 0.4, 2.6), CFrame.new(x + 0.9, 2.5, z) * CFrame.Angles(0, 0, math.rad(55)) * CFrame.new(0, 0, 0), color, M.Fabric)
	for _, dz in ipairs({-2.6, 2.6}) do for _, dx in ipairs({-1, 1}) do parte(m, "Pata", V(0.25, 0.9, 0.25), CFrame.new(x + dx, 1.05, z + dz), blanco, M.Metal) end end
end
reposera(72.8, 108, C3(80, 180, 230)) reposera(72.8, 140, C3(255, 200, 60)) reposera(39.5, 140, C3(255, 120, 160))
local function sombrilla(x, z, c1, c2)
	local m = grupo("Sombrilla")
	parte(m, "Palo", V(0.25, 7, 0.25), CFrame.new(x, 4.1, z), C3(240, 240, 240), M.Metal)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		local p = parte(m, "Gajo", V(2.6, 0.2, 2.2), CFrame.new(x, 7.3, z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -1.6) * CFrame.Angles(math.rad(-16), 0, 0), i % 2 == 0 and c1 or c2, M.Fabric)
	end
	parte(m, "Punta", V(0.5, 0.5, 0.5), CFrame.new(x, 7.8, z), c1, M.SmoothPlastic, Enum.PartType.Ball)
end
sombrilla(75.5, 104, C3(240, 70, 70), blanco) sombrilla(75.5, 146, C3(60, 140, 230), blanco) sombrilla(37, 146, C3(250, 190, 40), blanco)

-- 10. Salvavidas en poste
local sv = grupo("Salvavidas")
parte(sv, "Poste", V(0.4, 5, 0.4), CFrame.new(36.5, 3.1, 116), C3(110, 80, 50), M.WoodPlanks)
for i = 0, 11 do
	local a = i / 12 * math.pi * 2
	parte(sv, "Aro", V(0.9, 0.9, 0.9), CFrame.new(36.95, 4.6 + math.sin(a) * 1.1, 116 + math.cos(a) * 1.1), i % 3 == 0 and C3(230, 40, 40) or blanco, M.SmoothPlastic, Enum.PartType.Ball)
end

-- 11. Escaleritas del vaso
local function escalera(x, z, dir)
	local m = grupo("Escalera")
	for _, dx in ipairs({-0.9, 0.9}) do
		parte(m, "Riel", V(0.22, 3.2, 0.22), CFrame.new(x + dx, 2.0, z - dir * 0.6), C3(210, 215, 220), M.Metal)
		parte(m, "Curva", V(0.22, 0.22, 1.4), CFrame.new(x + dx, 3.5, z), C3(210, 215, 220), M.Metal)
		parte(m, "Baja", V(0.22, 4.5, 0.22), CFrame.new(x + dx, 1.2, z + dir * 0.6), C3(210, 215, 220), M.Metal)
	end
end
escalera(49, 106.1, -1) escalera(50, 149.9, 1)

-- 12. Patitos de goma chiquitos flotando (pista)
local function patito(x, z, rot)
	local m = grupo("Patito")
	local cf = CFrame.new(x, -0.05, z) * CFrame.Angles(0, rot, 0)
	parte(m, "Cuerpo", V(1.3, 0.9, 1.1), cf, C3(255, 215, 30), M.SmoothPlastic, Enum.PartType.Ball)
	parte(m, "Cabeza", V(0.75, 0.75, 0.75), cf * CFrame.new(0, 0.6, -0.35), C3(255, 215, 30), M.SmoothPlastic, Enum.PartType.Ball)
	parte(m, "Pico", V(0.4, 0.15, 0.3), cf * CFrame.new(0, 0.55, -0.78), C3(255, 130, 20))
end
patito(48.5, 146.5, 0.6) patito(63.8, 109.5, -2.2)

-- 13. Cerca baja blanca alrededor (con entrada al norte)
local cerca = grupo("Cerca")
local function tramo(a, b)
	local d = b - a local n = math.floor(d.Magnitude / 2)
	for i = 0, n do local p = a + d * (i / math.max(n, 1)) parte(cerca, "Estaca", V(0.35, 2.6, 0.35), CFrame.new(p.X, 1.9, p.Z), blanco, M.WoodPlanks) end
	for _, y in ipairs({1.4, 2.6}) do parte(cerca, "Riel", V(0.2, 0.25, d.Magnitude), CFrame.lookAt((a + b) / 2 + V(0, y, 0), b + V(0, y, 0)), blanco, M.WoodPlanks) end
end
tramo(V(33.4, 0, 97.4), V(52, 0, 97.4)) tramo(V(60, 0, 97.4), V(78.6, 0, 97.4))
tramo(V(33.4, 0, 97.4), V(33.4, 0, 158.6)) tramo(V(78.6, 0, 97.4), V(78.6, 0, 158.6))
tramo(V(33.4, 0, 158.6), V(78.6, 0, 158.6))

-- 14. Macetas con plantas en las esquinas
local function maceta(x, z)
	local m = grupo("Maceta")
	parte(m, "Maceta", V(2.2, 1.6, 2.2), CFrame.new(x, 1.4, z), C3(200, 110, 70), M.Brick)
	parte(m, "Hojas", V(3.2, 3.2, 3.2), CFrame.new(x, 3.6, z), C3(70, 170, 80), M.LeafyGrass, Enum.PartType.Ball)
	parte(m, "Flor", V(0.8, 0.8, 0.8), CFrame.new(x + 0.8, 4.9, z - 0.6), C3(255, 120, 170), M.SmoothPlastic, Enum.PartType.Ball)
end
maceta(35.5, 99.5) maceta(76.5, 99.5) maceta(35.5, 156.5) maceta(76.5, 156.5) maceta(48, 99.5) maceta(64, 99.5)

print("PISCINA lista. arboles movidos", movidos, "pasto quitado", quitados)
