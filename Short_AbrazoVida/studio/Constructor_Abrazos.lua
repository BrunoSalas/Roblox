-- Constructor del set "Cada abrazo te da una vida" (ModuleScript; se ejecuta con require desde el paquete).
-- Parque en el pueblo Bloquetón, al oeste del camino principal. Origen local O = (-22, 0, 48), suelo y = 0, norte = +Z.
-- Banca (mira +X), árboles de bloques, canteros, farol, arroyo con puente de tablas, pelota.
-- Retira (sin borrar) la decoración del pueblo que cae dentro del set: va a ServerStorage.RetiradoAbrazos.
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local M = Enum.Material
local SS = game:GetService("ServerStorage")
local old = workspace:FindFirstChild("SetAbrazos") if old then old:Destroy() end
local SET = Instance.new("Folder") SET.Name = "SetAbrazos" SET.Parent = workspace
local function carpeta(n, p) local f = Instance.new("Folder") f.Name = n f.Parent = p or SET return f end
local SU, BA, AR, FL, LU, PU, PR = carpeta("Suelos"), carpeta("Banco"), carpeta("Arboles"), carpeta("Flores"), carpeta("Farol"), carpeta("Puente"), carpeta("Props")
local rng = Random.new(11)
local function pz(par, nm, s, cf, col, mat, ex)
	local p = Instance.new("Part") p.Name = nm p.Size = s p.CFrame = cf p.Color = col p.Material = mat or M.SmoothPlastic
	p.Anchored = true p.CanCollide = true p.CanTouch = false p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if ex then for k, v in pairs(ex) do p[k] = v end end
	p:SetAttribute("CF0", cf)
	p.Parent = par return p
end

-- ===== retirar decoración del pueblo dentro del set (x -27..15, z -24..22 local) =====
local ret = SS:FindFirstChild("RetiradoAbrazos") or Instance.new("Folder") ret.Name = "RetiradoAbrazos" ret.Parent = SS
-- se retira todo lo que toque la caja del set (x -27..16, z -26..24), incluida la cerca larga del camino en x = 8
local function toca(cf, sz)
	local h = sz / 2
	local l = cf.Position - O
	local ex = math.max(h.X, h.Z)
	return l.X + ex > -27 and l.X - ex < 16 and l.Z + ex > -26 and l.Z - ex < 28
end
local dec = workspace:FindFirstChild("Pueblo") and workspace.Pueblo:FindFirstChild("Decorado")
local nret = 0
if dec then
	for _, x in ipairs(dec:GetChildren()) do
		local cf, sz
		if x:IsA("Model") then cf, sz = x:GetBoundingBox() elseif x:IsA("BasePart") then cf, sz = x.CFrame, x.Size end
		-- las cercas del lado este del camino (x > 30) se quedan
		if cf and toca(cf, sz) and (cf.Position - O).X < 30 then x:SetAttribute("PadreOriginal", x.Parent:GetFullName()) x.Parent = ret nret = nret + 1 end
	end
end
-- figuras sueltas de otros shorts (Elenco) fuera de cuadro: se guardan
for _, n in ipairs({"Elenco", "Maqueta"}) do local z = workspace:FindFirstChild(n) if z then z.Parent = ret end end

-- ===== suelo: el terreno ya está a y = 0. Arroyo tallado en el terreno (voxeles de 4 studs: z -20..-12, x -10..10) =====
local T = workspace.Terrain
T:FillBlock(CF(W(0, -2, -16)), V(20, 4, 8), M.Air)
T:FillBlock(CF(W(0, -6, -16)), V(20, 4, 8), M.Water)
T:FillBlock(CF(W(0, -10, -16)), V(20, 4, 8), M.Sand)
-- piedras en las orillas
for i = 1, 11 do
	local x = -10 + i * 1.8 + rng:NextNumber(-0.4, 0.4)
	local z = (i % 2 == 0) and -20.35 or -11.65
	local s = rng:NextNumber(0.6, 1.1)
	pz(SET, "Piedra", V(s, s * 0.6, s * 0.9), CF(W(x, s * 0.2, z)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), C3(128, 126, 120), M.Slate, {CanCollide = false})
end

-- ===== puente de tablas en arco (x = -4, cruza z -21..-11) =====
local PX = -4
local prof = {{-22.2, 0.03}, {-21.0, 0.2}, {-20.0, 0.36}, {-18.6, 0.52}, {-17.0, 0.64}, {-15.0, 0.64}, {-13.4, 0.52}, {-12.0, 0.36}, {-11.0, 0.2}, {-9.8, 0.03}}
for i = 1, #prof - 1 do
	local z0, y0, z1, y1 = prof[i][1], prof[i][2], prof[i + 1][1], prof[i + 1][2]
	local a, b = V(0, y0, z0), V(0, y1, z1)
	local mid = (a + b) / 2
	local L = (b - a).Magnitude
	local cf = CFrame.lookAt(W(PX, mid.Y - 0.12, mid.Z), W(PX, mid.Y - 0.12, mid.Z) + (b - a).Unit)
	pz(SU, "Tabla", V(2.2, 0.24, L + 0.04), cf, C3(142, 100, 62), M.WoodPlanks)
end
-- vigas debajo de las tablas (se ven desde el agua)
pz(PU, "Viga", V(0.3, 0.3, 8.4), CF(W(PX - 0.85, 0.05, -16)), C3(96, 66, 40), M.Wood, {CanCollide = false})
pz(PU, "Viga", V(0.3, 0.3, 8.4), CF(W(PX + 0.85, 0.05, -16)), C3(96, 66, 40), M.Wood, {CanCollide = false})
for _, z in ipairs({-20.6, -11.4}) do for _, s in ipairs({-1, 1}) do
	pz(PU, "Poste", V(0.3, 1.6, 0.3), CF(W(PX + s * 1.35, 0.4, z)), C3(110, 76, 46), M.Wood)
end end

-- ===== banca (centro x = 0, z = 0; asiento a lo largo de Z, mira +X) =====
local SEAT = 1.55
BA:SetAttribute("SEAT", SEAT)
local MAD, HIE = C3(170, 112, 62), C3(48, 52, 56)
for k = 0, 2 do pz(BA, "Liston", V(0.42, 0.16, 5.6), CF(W(-0.45 + k * 0.48, SEAT - 0.08, 0)), MAD, M.WoodPlanks, {CanCollide = false}) end
for k = 0, 2 do pz(BA, "Respaldo", V(0.12, 0.34, 5.6), CF(W(-0.95, SEAT + 0.55 + k * 0.42, 0)) * CFrame.Angles(0, 0, rad(-12)), MAD, M.WoodPlanks, {CanCollide = false}) end
for _, z in ipairs({-2.5, 2.5}) do
	pz(BA, "Pata", V(1.4, 0.14, 0.18), CF(W(0, SEAT - 0.24, z)), HIE, M.Metal, {CanCollide = false})
	pz(BA, "PataD", V(0.16, SEAT + 0.8, 0.18), CF(W(0.45, (SEAT - 0.3) / 2 - 0.4, z)), HIE, M.Metal, {CanCollide = false})
	pz(BA, "PataT", V(0.16, SEAT + 1.9, 0.18), CF(W(-0.95, (SEAT + 1.2) / 2 - 0.4, z)) * CFrame.Angles(0, 0, rad(-6)), HIE, M.Metal, {CanCollide = false})
	pz(BA, "Brazo", V(1.3, 0.12, 0.2), CF(W(-0.2, SEAT + 0.55, z)), HIE, M.Metal, {CanCollide = false})
end
-- sendero de grava frente a la banca
pz(SU, "Grava", V(3.2, 0.1, 9), CF(W(2.2, 0.03, 0)), C3(176, 164, 140), M.Pebble, {CanCollide = false, CastShadow = false})

-- ===== árboles de bloques =====
local VERDES = {C3(80, 150, 62), C3(96, 168, 70), C3(70, 136, 58)}
local function arbol(x, z, h, s)
	local f = carpeta("Arbol", AR)
	pz(f, "Tronco", V(1.3, h, 1.3), CF(W(x, h / 2 - 0.2, z)), C3(104, 70, 44), M.Wood)
	local c = VERDES[rng:NextInteger(1, #VERDES)]
	pz(f, "Copa", V(s, s * 0.8, s), CF(W(x, h + s * 0.25, z)) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0), c, M.Grass)
	pz(f, "Copa2", V(s * 0.7, s * 0.6, s * 0.7), CF(W(x + s * 0.28, h + s * 0.7, z - s * 0.15)) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0), c, M.Grass)
	pz(f, "Copa3", V(s * 0.6, s * 0.5, s * 0.6), CF(W(x - s * 0.3, h + s * 0.55, z + s * 0.2)) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0), c, M.Grass)
end
arbol(-3.2, 4.6, 8, 6.5)     -- detrás de la banca
arbol(4.0, 15.6, 7, 7)         -- árbol de la niña (ella queda adelante, en z = 10)
arbol(-12, 13, 7.5, 6)
arbol(14.5, 12.5, 7.8, 6)
arbol(-14, -22.5, 6, 6)
arbol(9, -23.5, 7, 6.5)
arbol(-15.5, 1.5, 5.5, 5.5)

-- ===== canteros de flores =====
local COL = {C3(240, 90, 120), C3(255, 210, 70), C3(250, 250, 250), C3(170, 110, 230), C3(255, 140, 60)}
local function cantero(x, z, w, d)
	local f = carpeta("Cantero", FL)
	pz(f, "Borde", V(w, 0.5, d), CF(W(x, 0.15, z)), C3(150, 140, 128), M.Concrete, {CanCollide = false})
	pz(f, "Tierra", V(w - 0.3, 0.1, d - 0.3), CF(W(x, 0.42, z)), C3(84, 58, 40), M.Ground, {CanCollide = false})
	for i = 1, math.floor(w * d * 1.4) do
		local px, pzz = rng:NextNumber(-w / 2 + 0.35, w / 2 - 0.35), rng:NextNumber(-d / 2 + 0.35, d / 2 - 0.35)
		pz(f, "Tallo", V(0.08, 0.45, 0.08), CF(W(x + px, 0.66, z + pzz)), C3(60, 130, 50), M.SmoothPlastic, {CanCollide = false, CastShadow = false})
		pz(f, "Flor", V(0.3, 0.22, 0.3), CF(W(x + px, 0.95, z + pzz)) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0), COL[rng:NextInteger(1, #COL)], M.SmoothPlastic, {CanCollide = false})
	end
end
cantero(-1.2, -5.2, 3, 1.6)
cantero(-1.2, 5.6, 3, 1.6)
cantero(-7, 20.5, 4, 1.6)
cantero(-11, 16.5, 1.6, 3.5)

-- ===== farol =====
pz(LU, "Poste", V(0.35, 7, 0.35), CF(W(1.2, 3.3, -4.2)), C3(40, 44, 48), M.Metal, {CanCollide = false})
pz(LU, "Base", V(0.8, 0.5, 0.8), CF(W(1.2, 0.05, -4.2)), C3(40, 44, 48), M.Metal, {CanCollide = false})
local lamp = pz(LU, "Lampara", V(0.9, 1.1, 0.9), CF(W(1.2, 7.2, -4.2)), C3(255, 236, 190), M.Neon, {CanCollide = false})
pz(LU, "Techo", V(1.2, 0.2, 1.2), CF(W(1.2, 7.85, -4.2)), C3(40, 44, 48), M.Metal, {CanCollide = false})

-- ===== pelota =====
local bola = pz(PR, "Pelota", V(1.1, 1.1, 1.1), CF(W(14, 0.55, -2)), C3(230, 60, 60), M.SmoothPlastic, {Shape = Enum.PartType.Ball, CanCollide = false})
pz(PR, "PelotaFranja", V(0.3, 1.12, 1.12), CF(W(14, 0.55, -2)), C3(250, 250, 250), M.SmoothPlastic, {Shape = Enum.PartType.Cylinder, CanCollide = false})

for _, p in ipairs(SET:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false p.CanTouch = false end end
print(string.format("SET Abrazos listo (retirados %d elementos del pueblo)", nret))
return true
