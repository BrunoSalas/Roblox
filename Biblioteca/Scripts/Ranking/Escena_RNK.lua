-- Escena del short "El ranking de amigos" (ModuleScript ReplicatedStorage/ShortRNK/Escena)
-- Motor cinemático (piezas ancladas, sin física) en CiudadMax. Coordenadas absolutas de la ciudad.
-- E.preparar(destino), E.aplicar(t), E.ponerCaras(t), E.parpadear(t), E.revisar(paso, total), E.miniatura()
local E = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local function W(x, y, z) return V(x, y, z) end
E.TOTAL = 50.0
local Caras = require(script.Parent:WaitForChild("Caras"))

local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function ven(s, a, b, c, d) return math.min(u(s, a, b), 1 - u(s, c, d)) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, -1) end return CFrame.lookAt(p, p + d.Unit) end
local function dirA(a, b) return plano(b - a).Unit end
local FUERA = CF(0, -400, 0)
E.FUERA = FUERA
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end
local function hash(i) local x = math.sin(i * 12.9898 + 78.233) * 43758.5453 return x - math.floor(x) end
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end
local function en(t, a, b) return t >= a and t < b end

-- ================= quién habla (para la boca) =================
local HABLA = {
	Max = {{0.3, 3.33}, {3.55, 5.36}, {5.6, 8.41}, {8.65, 11.36}, {11.6, 12.9}, {15.35, 16.94}, {17.2, 20.33}, {20.6, 21.69}, {22.2, 23.72},
		{24.2, 25.79}, {26.8, 27.95}, {28.4, 32.05}, {32.4, 35.17}, {41.1, 43.61}, {45.6, 47.66}, {47.9, 49.41}},
	Leo = {{13.15, 15.11}, {43.9, 45.16}},
	Heladero = {{38.8, 40.83}},
}
-- Max narra en off fuera de cuadro: la boca solo se mueve cuando está en cámara hablando de frente (lo decide el plano)
local function habla(n, t) for _, r in ipairs(HABLA[n] or {}) do if t >= r[1] and t < r[2] then return true end end return false end

-- ================= rig cinemático =================
local function rig(m)
	local R = {m = m, partes = {}, rest = {}}
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then R.rest[p] = p.CFrame table.insert(R.partes, p) end end
	local root = m:FindFirstChild("HumanoidRootPart") R.root = root
	local edges = {}
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			table.insert(edges, {a = j.Attachment0.Parent, b = j.Attachment1.Parent, piv = j.Attachment0.CFrame, name = j.Name})
		elseif j:IsA("Motor6D") and j.Part0 and j.Part1 then
			table.insert(edges, {a = j.Part0, b = j.Part1, piv = j.C0, name = j.Name})
		elseif (j:IsA("JointInstance") or j:IsA("WeldConstraint")) and j.Part0 and j.Part1 then
			table.insert(edges, {a = j.Part0, b = j.Part1})
		elseif j:IsA("RigidConstraint") and j.Attachment0 and j.Attachment1 then
			table.insert(edges, {a = j.Attachment0.Parent, b = j.Attachment1.Parent})
		end
	end
	table.sort(edges, function(x, y) return (x.piv and 1 or 0) > (y.piv and 1 or 0) end)
	local adj = {}
	for _, e in ipairs(edges) do
		if e.a:IsA("BasePart") and e.b:IsA("BasePart") then
			adj[e.a] = adj[e.a] or {} table.insert(adj[e.a], {e = e, to = e.b, fwd = true})
			adj[e.b] = adj[e.b] or {} table.insert(adj[e.b], {e = e, to = e.a, fwd = false})
		end
	end
	R.orden = {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do
		local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do
			if not visto[x.to] then
				visto[x.to] = true
				local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
				if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name end
				table.insert(R.orden, o) table.insert(cola, x.to)
			end
		end
	end
	for _, p in ipairs(R.partes) do if not visto[p] then table.insert(R.orden, {p = root, c = p, rel = R.rest[root]:ToObjectSpace(R.rest[p])}) end end
	for _, p in ipairs(R.partes) do p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = true end
	local bajo = 1e9
	for _, p in ipairs(R.partes) do if p.Transparency < 1 and p ~= root then for _, q in ipairs(esquinas(R.rest[p], p.Size)) do bajo = math.min(bajo, q.Y) end end end
	R.alt = R.rest[root].Position.Y - bajo
	function R.fk(rootCF, ang)
		local cfs = {[root] = rootCF}
		for _, o in ipairs(R.orden) do
			local pc = cfs[o.p]
			local c
			local a = o.piv and ang and ang[o.name]
			if a then c = pc * o.piv * CFrame.Angles(rad(a.X), rad(a.Y), rad(a.Z)) * o.pivi * o.rel else c = pc * o.rel end
			cfs[o.c] = c
		end
		return cfs
	end
	R.lista, R.cfl = {}, {}
	function R.poner(cfs)
		local n = 0
		for _, p in ipairs(R.partes) do n = n + 1 R.lista[n] = p R.cfl[n] = cfs and cfs[p] or FUERA end
		workspace:BulkMoveTo(R.lista, R.cfl, Enum.BulkMoveMode.FireCFrameChanged)
		R.visible = cfs ~= nil
	end
	R.por = {}
	for _, p in ipairs(R.partes) do R.por[p.Name] = R.por[p.Name] or {} table.insert(R.por[p.Name], p) end
	R.restC, R.restR = {}, {}
	for _, p in ipairs(R.partes) do R.restC[p] = p.Color R.restR[p] = p.Reflectance end
	R._w = -1
	return R
end
local function minY(R, cfs, nombres)
	local mn = 1e9
	for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	return mn
end
local PIES = {"Suela", "V_Pie", "Sandalia", "LeftFoot", "RightFoot"}
local NALGAS = {"LowerTorso", "LeftUpperLeg", "RightUpperLeg", "V_Cinturon", "V_Muslo", "Faldon"}

-- ================= suelo (raycast bajo, ignora techos) =================
local rpS
local cacheS = {}
local function suelo(x, z)
	local k = math.floor(x * 2 + 0.5) .. ":" .. math.floor(z * 2 + 0.5)
	if cacheS[k] then return cacheS[k] end
	if not rpS then rpS = RaycastParams.new() rpS.FilterType = Enum.RaycastFilterType.Include rpS.FilterDescendantsInstances = {workspace:FindFirstChild("CiudadDeMax")} end
	local r = workspace:Raycast(V(x, 3.2, z), V(0, -10, 0), rpS)
	local y = r and r.Position.Y or 0
	cacheS[k] = y
	return y
end

-- ================= poses =================
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
local function correr(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(45 * s * amp), RightHip = vv(-45 * s * amp),
		LeftKnee = vv(-(0.3 + math.max(0, -s)) * 60 * amp), RightKnee = vv(-(0.3 + math.max(0, s)) * 60 * amp),
		LeftShoulder = vv(-45 * s * amp), RightShoulder = vv(45 * s * amp), LeftElbow = vv(70 * amp), RightElbow = vv(70 * amp), Waist = vv(-8 * amp)}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end
local function festejo(t, k) return {LeftShoulder = vv(150, 0, -10 + 8 * math.sin(t * 9 + k)), RightShoulder = vv(150, 0, 10 - 8 * math.sin(t * 9 + k)), LeftElbow = vv(10), RightElbow = vv(10)} end
local function saludo(t) return {RightShoulder = vv(150, 0, 25 + 18 * math.sin(t * 11)), RightElbow = vv(25 + 20 * math.sin(t * 11 + 1))} end
local function aplauso(t) local s = math.sin(t * 19) return {LeftShoulder = vv(70, 0, 8 - 14 * s), RightShoulder = vv(70, 0, -8 + 14 * s), LeftElbow = vv(45), RightElbow = vv(45)} end
local function chapoteo(t) return {LeftShoulder = vv(150 + 20 * math.sin(t * 8), 0, -25 + 20 * math.sin(t * 6)), RightShoulder = vv(150 + 20 * math.sin(t * 8 + 2), 0, 25 - 20 * math.sin(t * 6 + 1)), LeftElbow = vv(20 + 20 * math.sin(t * 7)), RightElbow = vv(20 + 20 * math.sin(t * 7 + 2))} end
local PULGAR = {RightShoulder = vv(75, 0, -18), RightElbow = vv(95)}
local MANOS_VACIAS = {LeftShoulder = vv(55, 0, -38), RightShoulder = vv(55, 0, 38), LeftElbow = vv(25), RightElbow = vv(25)}
local MIRA_MANO = {RightShoulder = vv(85, 0, 12), RightElbow = vv(70), Neck = vv(-14)}
local SOMBRERO = {RightShoulder = vv(165, 0, -10), RightElbow = vv(105), Neck = vv(4)}
local SOSTIENE = {RightShoulder = vv(60, 0, -10), RightElbow = vv(50)}
local ENTREGA = {RightShoulder = vv(80, 0, -5), RightElbow = vv(20)}
local CELULAR = {RightShoulder = vv(128, 0, -14), RightElbow = vv(28), Neck = vv(6)}
local CEL_BAJO = {RightShoulder = vv(40, 0, -10), RightElbow = vv(70), Neck = vv(-22)}
local ABRAZO = {LeftShoulder = vv(80, 0, 35), RightShoulder = vv(80, 0, -35), LeftElbow = vv(70), RightElbow = vv(70)}
local SIENTA = {LeftHip = vv(88), RightHip = vv(88), LeftKnee = vv(-88), RightKnee = vv(-88), LeftShoulder = vv(22, 0, 4), RightShoulder = vv(22, 0, -4), LeftElbow = vv(50), RightElbow = vv(50)}
local TIRA = {Waist = vv(-24), Neck = vv(-10), LeftShoulder = vv(105, 0, 6), RightShoulder = vv(105, 0, -6), LeftElbow = vv(8), RightElbow = vv(8), LeftHip = vv(22), RightHip = vv(22), LeftKnee = vv(-35), RightKnee = vv(-35)}
local PISA = {RightHip = vv(55), RightKnee = vv(-55), LeftShoulder = vv(20, 0, -20), RightShoulder = vv(20, 0, 20)}
local CAE = {Waist = vv(18), Neck = vv(15), LeftShoulder = vv(160, 0, -35), RightShoulder = vv(160, 0, 35), LeftElbow = vv(10), RightElbow = vv(10), LeftHip = vv(-25), RightHip = vv(30), LeftKnee = vv(-20), RightKnee = vv(-30)}
local ALZA_HOJA = {RightShoulder = vv(140, 0, 15), RightElbow = vv(30)}
local NADA = {LeftShoulder = vv(70, 0, -60), RightShoulder = vv(70, 0, 60), LeftElbow = vv(30), RightElbow = vv(30)}

-- ================= estado =================
local A = {}
E.A = A
E.focos = {}
local NOMBRES = {"Max", "Leo", "Profesora", "Policia", "Heladero"}
for i = 1, 12 do table.insert(NOMBRES, "Vecino" .. i) end
E.NOMBRES = NOMBRES

-- ================= marcas =================
-- S1 vereda norte de la avenida oeste (piso 0.6); la calle queda hacia -Z
local MX1, D_MX1 = W(-72, 0, 22.4), V(0.25, 0, -1).Unit
local LE1, D_LE1 = W(-66.6, 0, 23.2), V(-0.6, 0, -0.8).Unit
local AB1A, AB1B = W(-64.0, 0, 22.8), W(-59.4, 0, 22.8)      -- pareja que se abraza (antes)
local AB2A, AB2B = W(-62.95, 0, 22.8), W(-60.45, 0, 22.8)    -- abrazados
local V4P = W(-78.5, 0, 22.6)
local G = {W(-62.5, 0, 24.3), W(-58.5, 0, 24.3), W(-54.5, 0, 24.3), W(-50.6, 0, 24.3)}
local CRX = -56.0                                            -- cruce peatonal
-- kiosco de helados (arena 0.3)
local HEL, D_HEL = W(-19.0, 0, -212.3), V(0, 0, -1)
local CLI = {W(-24.0, 0, -214.8), W(-27.0, 0, -219.2), W(-21.0, 0, -218.0)}
-- aula (piso 0.3)
local PROF, D_PROF = W(-126.5, 0, -77.2), V(0.5, 0, 1).Unit
local AL = {W(-131.6, 0, -63.8), W(-126.4, 0, -63.8), W(-121.2, 0, -63.8)}
-- comisaría (vereda 0.6)
local POLI, D_POLI = W(120.5, 0, -20.3), V(-1, 0, 0.1).Unit
local MXC = W(115.4, 0, -20.6)
-- lago
local MXB, LEB = W(94.0, 0, -97.0), W(98.0, 0, -97.0)        -- sentados en la banca (mirando al lago, -Z)
local ROCA = W(110.7, 1.2, -102.1)
local HP0, HP1 = W(100.6, 0, -100.3), W(109.9, 0, -100.25)   -- recorrido del heladero
local CAIDA = W(110.5, 0, -105.3)
local YW = 0.35
local MXR, LER = W(107.2, 0, -99.5), W(113.8, 0, -99.1)      -- rescate
local MXF, HEF, LEF = W(106.5, 0, -99.4), W(110.5, 0, -98.9), W(114.5, 0, -99.0)
local CROWD = {
	Vecino1 = W(118.6, 0, -98.4), Vecino2 = W(122.6, 0, -98.7), Vecino3 = W(126.6, 0, -98.3), Vecino4 = W(130.4, 0, -97.4),
	Vecino5 = W(120.6, 0, -94.0), Vecino7 = W(124.8, 0, -93.8), Vecino8 = W(129.0, 0, -93.4), Vecino9 = W(133.2, 0, -93.2)}
E.marcas = {MX1 = MX1, HEL = HEL, PROF = PROF, POLI = POLI, CAIDA = CAIDA}

-- ================= números (placas) =================
local NUM = {Max = 1, Leo = 1, Heladero = 99, Profesora = 200, Policia = 80, Vecino1 = 12, Vecino2 = 40, Vecino3 = 150, Vecino4 = 7, Vecino5 = 33,
	Vecino6 = 5, Vecino7 = 64, Vecino8 = 21, Vecino9 = 18, Vecino10 = 9, Vecino11 = 56, Vecino12 = 27}
local function numero(n, t)
	if (n == "Vecino1" or n == "Vecino2") and t >= 4.55 then return NUM[n] + 1 end
	if n == "Heladero" then
		if t >= 40.45 then return 2 elseif t >= 39.85 then return 10 elseif t >= 39.2 then return 50 end
	end
	return NUM[n]
end
E.numero = numero

-- ================= buscadores =================
local function cabeza(R, rootCF, base, obj)
	local best, bx, by = 1e9, 0, 0
	local function prueba(x, y)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a.Neck = vv(x, y)
		local c = R.fk(rootCF, a)
		local h = c[R.m.Head]
		local d = 1 - h.LookVector:Dot((obj - h.Position).Unit)
		if d < best then best = d bx = x by = y end
	end
	for x = -40, 40, 8 do for y = -80, 80, 8 do prueba(x, y) end end
	local x0, y0 = bx, by
	for x = x0 - 6, x0 + 6, 2 do for y = y0 - 6, y0 + 6, 2 do prueba(x, y) end end
	return {Neck = vv(bx, by)}
end

-- ================= plantar / andar =================
local function plantar(R, p, d, ang, fy, nombres)
	local f = fy or suelo(p.X, p.Z)
	local root = mira(V(p.X, f, p.Z), d) * CF(0, R.alt, 0)
	local c = R.fk(root, ang)
	local mn = minY(R, c, nombres or PIES)
	root = root + V(0, f + 0.01 - mn, 0)
	return root, R.fk(root, ang)
end
local function recorrido(pts, k)
	local Lt, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d Lt = Lt + d end
	local x = k * Lt
	for i = 1, #pts - 1 do
		if x <= seg[i] or i == #pts - 1 then local f = math.clamp(x / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], f), (pts[i + 1] - pts[i]), x end
		x = x - seg[i]
	end
end
local function andar(pts, t0, t1, t, amp, run)
	local k = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local kk = k < 0.12 and (k * k / 0.24) or (k > 0.88 and (1 - (1 - k) ^ 2 / 0.24) or (0.06 + (k - 0.12) * (0.88 / 0.76)))
	if run then kk = k end
	kk = math.clamp(kk, 0, 1)
	local p, d, dist = recorrido(pts, kk)
	local fuerza = (amp or 1) * math.min(1, k / 0.1, (1 - k) / 0.1)
	if run then fuerza = amp or 1 end
	if k <= 0 or k >= 1 then fuerza = 0 end
	return p, d, (run and correr(dist * 0.9, fuerza) or caminar(dist * 1.55, fuerza)), fuerza
end

-- ================= mojado =================
local function mojado(R, w)
	w = math.floor(w * 20 + 0.5) / 20
	if R._w == w then return end
	R._w = w
	for _, p in ipairs(R.partes) do
		local c = R.restC[p]
		p.Color = c:Lerp(Color3.new(c.R * 0.78, c.G * 0.8, c.B * 0.88), w * 0.6)
		p.Reflectance = math.min(0.5, R.restR[p] + 0.25 * w)
	end
end

-- ================= utilería =================
local PROPS
local function parte(n, s, col, mat, tr, forma)
	local p = Instance.new("Part") p.Name = n p.Size = s p.Color = col p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = tr or 0 p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = false p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if forma then p.Shape = forma end
	p.CFrame = FUERA p.Parent = PROPS
	return p
end
local function etiqueta(p, cara, texto, col, fondo, fuente)
	local sg = Instance.new("SurfaceGui") sg.Face = cara sg.CanvasSize = Vector2.new(200, 200) sg.LightInfluence = 0.2 sg.Parent = p
	local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BackgroundColor3 = fondo or C3(255, 255, 255)
	t.BackgroundTransparency = fondo and 0 or 1 t.BorderSizePixel = 0 t.Text = texto t.TextScaled = true t.Font = fuente or Enum.Font.FredokaOne
	t.TextColor3 = col t.Parent = sg
	return t
end
local CEL = {}        -- celulares de la multitud
local CONOS = {}      -- helados del kiosco
local HOJA            -- la multa
local NOTA20          -- la hoja de la profe con el 20
local SPL = {col = {}, anillo = {}, gotas = {}}
local ONDAS = {}
local GOTEO = {}

local function crearGoteo(n, cant)
	local g = {}
	for i = 1, cant do g[i] = parte("Goteo", V(0.2, 0.3, 0.2), C3(170, 220, 255), Enum.Material.Glass, 0.15, Enum.PartType.Ball) end
	GOTEO[n] = g
end
local function goteo(n, cfs, partes, t, intens)
	local g = GOTEO[n] if not g then return end
	for i, p in ipairs(g) do
		if not cfs or intens <= 0 or i > math.ceil(#g * intens) then p.CFrame = FUERA else
			local ciclo = 0.55 + 0.25 * hash(i)
			local f = ((t + hash(i * 5) * ciclo) % ciclo) / ciclo
			local src = cfs[partes[(i % #partes) + 1]]
			if src then
				local off = V(hash(i * 11) - 0.5, hash(i * 13) - 0.6, hash(i * 17) - 0.5) * 1.1
				local o = (src * CF(off)).Position
				p.CFrame = CF(o + V(0, -7 * f * f, 0))
			else p.CFrame = FUERA end
		end
	end
end

local function crearProps(destino)
	local old = destino:FindFirstChild("PropsRNK") if old then old:Destroy() end
	PROPS = Instance.new("Folder") PROPS.Name = "PropsRNK" PROPS.Parent = destino
	-- cruce peatonal (franjas blancas sobre la avenida, apenas sobre el asfalto)
	local cruce = Instance.new("Folder") cruce.Name = "Cruce" cruce.Parent = PROPS
	for i = 0, 11 do
		local z = -16.5 + i * 3
		local p = Instance.new("Part") p.Name = "Franja" p.Size = V(6, 0.04, 1.6) p.CFrame = CF(CRX, 0.215, z) p.Color = C3(245, 245, 240)
		p.Material = Enum.Material.SmoothPlastic p.Anchored = true p.CanCollide = false p.CanQuery = false p.CastShadow = false p.Parent = cruce
	end
	-- celulares
	for i = 1, 8 do
		local c = parte("Celular", V(0.6, 1.1, 0.1), C3(30, 30, 35))
		local s = parte("Pantalla", V(0.52, 0.96, 0.12), C3(150, 210, 255), Enum.Material.Neon, 0)
		CEL[i] = {c = c, s = s}
	end
	-- helados
	for i = 1, 4 do
		CONOS[i] = {cono = parte("Cono", V(0.9, 0.38, 0.38), C3(220, 165, 95), nil, 0, Enum.PartType.Cylinder),
			bola = parte("Bola", V(0.75, 0.75, 0.75), ({C3(250, 170, 200), C3(250, 245, 225), C3(150, 220, 160), C3(250, 200, 120)})[i], nil, 0, Enum.PartType.Ball)}
	end
	-- multa
	HOJA = parte("Multa", V(0.9, 1.2, 0.04), C3(255, 252, 240))
	local t1 = etiqueta(HOJA, Enum.NormalId.Front, "MULTA", C3(200, 30, 30), nil) t1.Size = UDim2.fromScale(1, 0.35)
	local t2 = etiqueta(HOJA, Enum.NormalId.Back, "MULTA", C3(200, 30, 30), nil) t2.Size = UDim2.fromScale(1, 0.35)
	-- nota 20 de la profe
	NOTA20 = parte("Nota20", V(1.2, 1.5, 0.05), C3(255, 255, 250))
	etiqueta(NOTA20, Enum.NormalId.Front, "20", C3(30, 70, 220), nil)
	etiqueta(NOTA20, Enum.NormalId.Back, "20", C3(30, 70, 220), nil)
	-- salpicadura
	for k = 1, 4 do SPL.col[k] = parte("Columna", V(1, 1, 1), C3(200, 235, 255), Enum.Material.Glass, 0.25, Enum.PartType.Cylinder) end
	for k = 1, 16 do SPL.anillo[k] = parte("Anillo", V(1.1, 1.1, 1.1), C3(225, 245, 255), Enum.Material.Glass, 0.2, Enum.PartType.Ball) end
	for k = 1, 36 do SPL.gotas[k] = parte("Salpica", V(0.45, 0.45, 0.45), C3(200, 235, 255), Enum.Material.Glass, 0.15, Enum.PartType.Ball) end
	for k = 1, 12 do ONDAS[k] = parte("Onda", V(0.5, 0.5, 0.5), C3(225, 245, 255), Enum.Material.Glass, 0.25, Enum.PartType.Ball) end
	crearGoteo("Heladero", 10) crearGoteo("Max", 5) crearGoteo("Leo", 5)
end

-- ================= placas (BillboardGui sobre la cabeza) =================
local PLACA = {}
local function crearPlaca(n, m)
	local hd = m:FindFirstChild("Head")
	local b = Instance.new("BillboardGui") b.Name = "PlacaAmigos" b.Adornee = hd b.Size = UDim2.new(1.15, 0, 2.1, 0)
	b.StudsOffsetWorldSpace = V(0, n == "Max" and 2.75 or 2.35, 0) b.LightInfluence = 0 b.AlwaysOnTop = false b.MaxDistance = 140
	b.ClipsDescendants = false b.Parent = hd
	local f = Instance.new("Frame") f.AnchorPoint = Vector2.new(0.5, 0.5) f.Position = UDim2.fromScale(0.5, 0.5) f.Size = UDim2.fromScale(2.1 / 1.15, 1.15 / 2.1) f.Rotation = 90 f.BackgroundColor3 = C3(255, 255, 255) f.BorderSizePixel = 0 f.Parent = b
	local cr = Instance.new("UICorner") cr.CornerRadius = UDim.new(0.3, 0) cr.Parent = f
	local st = Instance.new("UIStroke") st.Thickness = 3 st.Color = C3(25, 25, 35) st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border st.Parent = f
	local caja = Instance.new("Frame") caja.Name = "Caja" caja.AnchorPoint = Vector2.new(0.5, 0.5) caja.Position = UDim2.fromScale(0.5, 0.5) caja.Size = UDim2.fromOffset(200, 110) caja.BackgroundTransparency = 1 caja.Parent = f
	local sc = Instance.new("UIScale") sc.Parent = caja
	local t = Instance.new("TextLabel") t.Name = "Num" t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne t.TextScaled = false t.TextSize = 92 t.TextColor3 = C3(25, 25, 35) t.Text = "" t.Parent = caja
	PLACA[n] = {b = b, f = f, t = t, st = st, sc = sc, last = nil}
end
local function ponerPlaca(n, t)
	local P = PLACA[n] if not P then return end
	local v = numero(n, t)
	if P.last ~= v then
		P.last = v P.t.Text = tostring(v)
		local col = v >= 90 and C3(255, 205, 40) or (v >= 10 and C3(120, 200, 255) or C3(150, 235, 140))
		P.f.BackgroundColor3 = col
	end
	-- pequeño "pop" cuando cambia
	local pop = 0
	if n == "Heladero" then for _, x in ipairs({39.2, 39.85, 40.45}) do pop = math.max(pop, 1 - math.clamp((t - x) / 0.25, 0, 1) * (t >= x and 1 or 0) - (t < x and 1 or 0)) end end
	if (n == "Vecino1" or n == "Vecino2") then local x = 4.55 if t >= x and t < x + 0.25 then pop = 1 - (t - x) / 0.25 end end
	local s = 1 + 0.35 * math.max(0, pop)
	P.b.Size = UDim2.new(1.15 * s, 0, 2.1 * s, 0)
	local ab = P.f.AbsoluteSize
	if ab.X > 1 then P.sc.Scale = ab.X / 200 P.st.Thickness = math.max(2, ab.X / 55) end
end

-- ================= sombrero de Max (se mueve con la cabeza en el rig; nada especial) =================

-- ================= preparar =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresRNK") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresRNK" F.Parent = destino
	E.carpeta = F
	local src = workspace:FindFirstChild("Personajes") or RS:FindFirstChild("PersonajesOcultos")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		if not m:FindFirstChild("CaraPlano") then pcall(Caras.crear, m) end
		m.Parent = F
		A[n] = rig(m)
		crearPlaca(n, m)
		local mm = m
		E.focos[n] = function() local h = mm:FindFirstChild("Head") return h and h.Position end
		E.focos["Placa_" .. n] = function() local h = mm:FindFirstChild("Head") return h and (h.Position + V(0, 1.6, 0)) end
	end
	if RunS:IsRunning() and workspace:FindFirstChild("Personajes") then workspace.Personajes.Name = "PersonajesOcultos" workspace.PersonajesOcultos.Parent = RS end
	crearProps(destino)
	local function mid(a, b) return function() return (A[a].m.Head.Position + A[b].m.Head.Position) / 2 end end
	E.focos.Pareja = mid("Max", "Leo")
	E.focos.Abrazo = mid("Vecino1", "Vecino2")
	E.focos.Cruce = mid("Max", "Vecino6")
	E.focos.MaxPoli = mid("Max", "Policia")
	E.focos.Kiosco = function() return V(-21.5, 4.2, -215.5) end
	E.focos.Aula = function() return V(-127, 3.4, -67.5) end
	E.focos.Calle = function() return V(-66, 4.5, 22.6) end
	E.focos.Pie = function() local f = A.Heladero.m:FindFirstChild("RightFoot") return f and f.Position + V(0, 0.6, 0) end
	E.focos.Caida = function() return CAIDA + V(0, 1.5, 0) end
	E.focos.Multitud = function() return V(124.5, 4.2, -96.5) end
	E.focos.Telefonos = function() return (CEL[1].c.Position.Y > -100) and (CEL[2].c.Position + CEL[3].c.Position) / 2 or V(121, 5.5, -97.6) end
	E.focos.Rescate = function() return V(110.5, 2.2, -102.2) end
	E.focos.Trio = function() return (A.Max.m.Head.Position + A.Leo.m.Head.Position) / 2 end
	E.focos.Lago = function() return V(112, 2.5, -108) end
	E.focos.Banca = mid("Max", "Leo")
	E.calibrar()
	print("PREPARAR listo")
end

-- ================= calibración: la mano de Max en el ala del sombrero =================
local CAL = {}
function E.calibrar()
	local Mx = A.Max
	local r0 = plantar(Mx, MX1, D_MX1, {})
	local hd = Mx.fk(r0, {})[Mx.m.Head]
	local obj = (hd * CF(0.35, 0.8, -0.8)).Position
	local mano = Mx.m:FindFirstChild("RightHand")
	local best, bp = 1e9, nil
	for x = 0, 180, 15 do for z = -90, 90, 15 do for e = 0, 140, 20 do
		local a = {RightShoulder = vv(x, 0, z), RightElbow = vv(e)}
		local d = (Mx.fk(r0, a)[mano].Position - obj).Magnitude
		if d < best then best = d bp = a end
	end end end
	CAL.som = bp CAL.somd = best
end

-- ================= MAX =================
local function fMax(t)
	local Mx = A.Max
	local ang = respirar(t, 0)
	local ex = {wet = 0, drip = 0}
	if t < 5.5 then
		-- en la vereda: mira la calle, a 2.2 mira a cámara
		local root, c = plantar(Mx, MX1, D_MX1, ang)
		return root, c, ex
	elseif t < 11.5 then
		return nil, nil, ex
	elseif t < 18.6 then
		-- con Leo: pulgar arriba (11.6-13.0), mira a Leo (13.1-15.2), a cámara (15.2), se acomoda el sombrero (17.2-18.4)
		ang = hacia(ang, suma(ang, PULGAR), ven(t, 11.7, 12.0, 12.9, 13.2))
		ang = hacia(ang, suma(ang, CAL.som or SOMBRERO), ven(t, 17.25, 17.6, 18.1, 18.5))
		local d = D_MX1
		if en(t, 13.1, 15.25) then d = dirA(MX1, LE1):Lerp(D_MX1, 0.35).Unit end
		local root, c = plantar(Mx, MX1, d, ang)
		return root, c, ex
	elseif t < 22.1 then
		-- camina por la vereda saludando a todos
		local p, d, cam = andar({MX1, W(-69.3, 0, 20.1), W(-52.5, 0, 20.1)}, 18.7, 22.1, t, 0.9)
		ang = suma(ang, cam)
		ang = hacia(ang, suma(ang, saludo(t)), ven(t, 20.3, 20.5, 21.9, 22.1))
		local look = d
		if t > 20.3 then look = V(0.6, 0, 1) end
		local root, c = plantar(Mx, p, look:Lerp(d, 0.4), ang)
		return root, c, ex
	elseif t < 24.1 then
		-- cruza la avenida con la vecina; ella se regresa
		local p, d, cam = andar({W(CRX + 4.6, 0, 7), W(CRX + 4.6, 0, -20.6)}, 22.0, 23.55, t, 1.0)
		ang = suma(ang, cam)
		ang = hacia(ang, suma(ang, MANOS_VACIAS), u(t, 23.6, 23.85))
		local dir = d
		if t > 23.55 then dir = V(-0.55, 0, 1) end
		local root, c = plantar(Mx, p, dir, ang)
		return root, c, ex
	elseif t < 26.7 then
		-- comisaría: aplaude al policía, recibe la multa y la mira
		ang = hacia(ang, suma(ang, aplauso(t)), ven(t, 24.15, 24.3, 25.0, 25.2))
		ang = hacia(ang, suma(ang, MIRA_MANO), u(t, 25.55, 25.85))
		local root, c = plantar(Mx, MXC, (dirA(MXC, POLI) + V(0, 0, 0.9)).Unit, ang)
		return root, c, ex
	elseif t < 35.2 then
		-- sentado en la banca
		ang = suma(ang, SIENTA)
		local look = V(0, 0, -1)
		local root, c = plantar(Mx, MXB, look, ang, 1.5, NALGAS)
		if t > 31.3 then
			local obj = (t < 33.0) and (CAIDA + V(0, 1.5, 0)) or V(124, 5, -96)
			local h = cabeza(Mx, root, ang, obj)
			ang = suma(ang, hacia({}, h, u(t, 31.3, 31.6)))
			c = Mx.fk(root, ang)
		end
		return root, c, ex
	elseif t < 38.7 then
		local k = (t - 35.2) / 0.3
		if t < 36.4 then
			local p, d, cam = andar({W(94.0, 0, -99.0), W(99.0, 0, -99.4), MXR}, 35.2, 36.4, t, 1.0, true)
			ang = suma(ang, cam)
			local root, c = plantar(Mx, p, d, ang)
			return root, c, ex
		end
		ang = hacia(ang, suma(ang, TIRA), u(t, 36.4, 36.7))
		ex.wet = 0.3 * u(t, 37.2, 37.6)
		local root, c = plantar(Mx, MXR, V(0.45, 0, -1), ang)
		return root, c, ex
	else
		ex.wet = 0.3
		local dir = dirA(MXF, HEF + V(0, 0, -2.5))
		if t > 40.9 then dir = V(0.2, 0, -1).Unit end
		if t > 45.3 then dir = V(-1, 0, -0.35).Unit end
		ang = hacia(ang, suma(ang, PULGAR), ven(t, 42.6, 42.9, 43.6, 43.9))
		local root, c = plantar(Mx, MXF, dir, ang)
		return root, c, ex
	end
end

-- ================= LEO =================
local function fLeo(t)
	local Le = A.Leo
	local ang = respirar(t, 1.3)
	local ex = {wet = 0, drip = 0}
	if en(t, 11.2, 18.6) then
		ang = hacia(ang, suma(ang, PULGAR), ven(t, 11.75, 12.05, 12.9, 13.2))
		local d = D_LE1
		if t > 13.1 and t < 15.2 then d = V(0.05, 0, -1).Unit end
		local root, c = plantar(Le, LE1, d, ang)
		return root, c, ex
	elseif en(t, 26.7, 35.2) then
		ang = suma(ang, SIENTA)
		local root, c = plantar(Le, LEB, V(0, 0, -1), ang, 1.5, NALGAS)
		if t > 31.35 then
			local obj = (t < 33.0) and (CAIDA + V(0, 1.5, 0)) or V(124, 5, -96)
			ang = suma(ang, hacia({}, cabeza(Le, root, ang, obj), u(t, 31.35, 31.65)))
			c = Le.fk(root, ang)
		end
		return root, c, ex
	elseif en(t, 35.2, 38.7) then
		local k = (t - 35.2) / 0.3
		if t < 36.4 then
			local p, d, cam = andar({W(98.0, 0, -98.9), W(101.0, 0, -98.6), LER}, 35.2, 36.4, t, 1.0, true)
			ang = suma(ang, cam)
			local root, c = plantar(Le, p, d, ang)
			return root, c, ex
		end
		ang = hacia(ang, suma(ang, TIRA), u(t, 36.4, 36.7))
		ex.wet = 0.3 * u(t, 37.2, 37.6)
		local root, c = plantar(Le, LER, V(-0.45, 0, -1), ang)
		return root, c, ex
	elseif t >= 38.7 then
		ex.wet = 0.3
		local dir = dirA(LEF, HEF + V(0, 0, -2.5))
		if t > 40.9 then dir = V(-0.2, 0, -1).Unit end
		if t > 43.6 and t < 45.4 then dir = V(-0.1, 0, -1).Unit end
		ang = hacia(ang, suma(ang, PULGAR), ven(t, 44.2, 44.5, 45.1, 45.4))
		local root, c = plantar(Le, LEF, dir, ang)
		return root, c, ex
	end
	return nil, nil, ex
end

-- ================= HELADERO =================
local function fHeladero(t)
	local R = A.Heladero
	local ang = respirar(t, 2.1)
	local ex = {wet = 0, drip = 0}
	if en(t, 5.5, 8.5) then
		ang = hacia(ang, suma(ang, ENTREGA), ven(t, 5.6, 5.9, 6.6, 6.9))
		local root, c = plantar(R, HEL, D_HEL, ang)
		ex.cono = t < 6.6
		return root, c, ex
	elseif en(t, 28.3, 30.0) then
		local p, d, cam = andar({HP0, HP1}, 28.3, 30.0, t, 1.0)
		ang = suma(ang, cam)
		ang = hacia(ang, suma(ang, saludo(t)), ven(t, 28.9, 29.1, 29.7, 29.9))
		local root, c = plantar(R, p, d, ang)
		return root, c, ex
	elseif en(t, 30.0, 31.2) then
		-- se gira hacia el lago y pone el pie en la roca
		local k = u(t, 30.0, 30.5)
		local dir = V(1, 0, 0):Lerp(V(0.08, 0, -1), k).Unit
		ang = hacia(ang, suma(ang, PISA), u(t, 30.3, 30.75))
		ang = hacia(ang, suma(ang, saludo(t)), ven(t, 30.6, 30.8, 31.0, 31.2) * 0.6)
		local root, c = plantar(R, HP1, dir, ang, nil, {"LeftFoot", "Sandalia", "Suela", "V_Pie"})
		return root, c, ex
	elseif en(t, 31.2, 32.4) then
		-- resbala y cae al agua de espaldas al cielo (arco)
		local k = math.clamp((t - 31.2) / 0.65, 0, 1)
		local r0 = plantar(R, HP1, V(0.08, 0, -1), PISA, nil, {"LeftFoot", "Sandalia", "Suela", "V_Pie"})
		local p0 = r0.Position
		local p1 = CAIDA + V(0, YW + R.alt * 0.35 - 0.4, 0)
		local pos = p0:Lerp(p1, k) + V(0, 2.2 * math.sin(math.pi * k), 0)
		if k >= 1 then pos = p1 + V(0, -0.35 * u(t, 31.85, 32.2), 0) end
		local giro = CFrame.Angles(rad(-75 * math.min(1, k * 1.2)), 0, 0) * CFrame.Angles(0, 0, rad(8 * math.sin(t * 9)))
		if k >= 1 then giro = CFrame.Angles(rad(-75 * (1 - u(t, 31.9, 32.4)) - 5), 0, 0) end
		ang = hacia(ang, suma(ang, CAE), u(t, 31.2, 31.4))
		if k >= 1 then ang = hacia(ang, suma(respirar(t, 2.1), chapoteo(t)), u(t, 31.9, 32.3)) end
		local root = mira(pos, V(0.08, 0, -1)) * giro
		ex.agua = k >= 1
		return root, R.fk(root, ang), ex
	elseif en(t, 32.4, 38.7) then
		-- en el agua: chapotea con el agua al pecho; a 36.4 lo jalan
		local p = CAIDA:Lerp(CAIDA + V(0, 0, 0.6), u(t, 32.4, 36.4)):Lerp(CAIDA + V(0, 0, 1.2), u(t, 36.4, 38.6))
		local alto = YW + R.alt * 0.35 - 0.75 + 0.25 * math.sin(t * 3.2) + 0.7 * u(t, 36.6, 38.6)
		local root = mira(V(p.X, 0, p.Z), V(0.45, 0, 1)) * CF(0, alto, 0) * CFrame.Angles(rad(-5), 0, 0)
		if t < 36.4 then ang = suma(ang, chapoteo(t))
		else ang = suma(ang, {LeftShoulder = vv(150, 0, 12), RightShoulder = vv(150, 0, -12), LeftElbow = vv(8), RightElbow = vv(8)}) end
		ex.agua = true ex.wet = 1
		return root, R.fk(root, ang), ex
	elseif t >= 38.7 then
		-- en la orilla, empapado, mira cómo baja su número
		ex.wet = 1 ex.drip = 1 - 0.6 * u(t, 41, 46)
		local dir = V(0, 0, -1)
		ang = hacia(ang, suma(ang, MANOS_VACIAS), ven(t, 38.8, 39.1, 40.3, 40.7) * 0.7)
		if t > 40.9 then ang = hacia(ang, suma(ang, {RightShoulder = vv(60, 0, -60), RightElbow = vv(40), LeftShoulder = vv(60, 0, 60), LeftElbow = vv(40)}), ven(t, 41.2, 41.5, 43.2, 43.5)) end
		local root, c = plantar(R, HEF, dir, ang)
		if t > 39.0 and t < 40.8 then
			-- mira para arriba a su placa
			ang = suma(ang, {Neck = vv(22)})
			c = R.fk(root, ang)
		end
		return root, c, ex
	end
	return nil, nil, ex
end

-- ================= reparto secundario =================
local GDIR = V(0, 0, -1)
local function fGente(n, t)
	local R = A[n]
	local ang = respirar(t, #n * 0.7 + (tonumber(n:match("%d+")) or 0))
	local ex = {}
	local idx = tonumber(n:match("%d+"))
	-- S1: 0-5.5
	if t < 5.5 then
		if n == "Vecino1" then
			local p = AB1A:Lerp(AB2A, u(t, 3.6, 4.15))
			ang = hacia(ang, suma(ang, ABRAZO), u(t, 3.9, 4.3))
			if t < 3.6 then ang = hacia(ang, suma(ang, saludo(t)), ven(t, 0.2, 0.4, 1.6, 1.8) * 0.0) end
			return plantar(R, p, V(1, 0, -0.05), ang)
		elseif n == "Vecino2" then
			local p = AB1B:Lerp(AB2B, u(t, 3.6, 4.15))
			ang = hacia(ang, suma(ang, ABRAZO), u(t, 3.95, 4.35))
			return plantar(R, p, V(-1, 0, 0.05), ang)
		elseif n == "Vecino3" then
			local p, d, cam = andar({W(-49.5, 0, 24.6), W(-55.0, 0, 24.6)}, -0.6, 4.6, t, 0.6)
			ang = suma(ang, cam)
			return plantar(R, p, d, ang)
		elseif n == "Vecino4" then
			ang = hacia(ang, suma(ang, CEL_BAJO), 1)
			ex.cel = 5
			local r_, c_ = plantar(R, V4P, V(0.3, 0, -1), ang) return r_, c_, ex
		end
	end
	-- kiosco 5.5-8.5
	if en(t, 5.5, 8.5) and (n == "Vecino10" or n == "Vecino11" or n == "Vecino12") then
		local i = idx - 9
		local p = CLI[i]
		ang = hacia(ang, suma(ang, SOSTIENE), u(t, 5.6 + i * 0.25, 5.9 + i * 0.25))
		ex.cono = i
		local r_, c_ = plantar(R, p, dirA(p, HEL):Lerp(V(0.6, 0, -1).Unit, 0.55 + 0.45 * u(t, 6.0 + i * 0.1, 6.4 + i * 0.1)).Unit, ang) return r_, c_, ex
	end
	-- aula 8.5-11.5
	if en(t, 8.5, 11.5) then
		if n == "Profesora" then
			ang = hacia(ang, suma(ang, ALZA_HOJA), u(t, 8.7, 9.1))
			ex.nota = true
			local r_, c_ = plantar(R, PROF, D_PROF, ang) return r_, c_, ex
		end
		local al = ({Vecino6 = 1, Vecino9 = 2, Vecino12 = 3})[n]
		if al then
			ang = hacia(ang, suma(ang, festejo(t, al)), ven(t, 9.1 + al * 0.12, 9.35 + al * 0.12, 11.2, 11.5))
			local r_, c_ = plantar(R, AL[al], V(0.4, 0, -1).Unit, ang) return r_, c_, ex
		end
	end
	-- vecinos en la vereda (5.5-22.1): miran la calle; cuando Max los saluda se dan vuelta
	if en(t, 5.5, 22.1) and idx and idx <= 4 then
		local pg = G[idx]
		local tg = 20.45 + (idx - 1) * 0.36
		local k = u(t, tg, tg + 0.3)
		local d = GDIR:Lerp(V(idx % 2 == 0 and 0.8 or -0.8, 0, 1), k)
		if d.Magnitude < 0.1 then d = V(0.01, 0, 1) end
		if k > 0 then ang = suma(ang, {Neck = vv(0, 0, 0)}) end
		if n == "Vecino4" then ang = hacia(ang, suma(ang, CEL_BAJO), 1) ex.cel = 5 end
		local r_, c_ = plantar(R, pg, d, ang) return r_, c_, ex
	end
	-- la vecina que cruza
	if n == "Vecino6" and en(t, 22.0, 24.2) then
		if t < 23.55 then
			local p, d, cam = andar({W(CRX - 0.2, 0, 7), W(CRX - 0.2, 0, -20.6)}, 22.0, 23.55, t, 1.0)
			ang = suma(ang, cam)
			return plantar(R, p, d, ang)
		end
		local giro = u(t, 23.55, 23.75)
		if t < 23.75 then return plantar(R, W(CRX - 0.2, 0, -20.6), V(0, 0, -1):Lerp(V(0.01, 0, 1), giro), ang) end
		local p, d, cam = andar({W(CRX - 0.2, 0, -20.6), W(CRX - 0.2, 0, -6)}, 23.75, 25.4, t, 1.0)
		ang = suma(ang, cam)
		return plantar(R, p, d, ang)
	end
	-- comisaría
	if n == "Policia" and en(t, 24.1, 26.7) then
		ang = hacia(ang, suma(ang, ENTREGA), ven(t, 25.05, 25.3, 25.75, 26.0))
		ex.hoja = t >= 24.9 and t < 25.6
		local r_, c_ = plantar(R, POLI, (dirA(POLI, MXC) + V(0, 0, 0.9)).Unit, ang) return r_, c_, ex
	end
	-- multitud del lago
	if CROWD[n] and t >= 26.7 then
		local p = CROWD[n]
		local hacia_h = dirA(p, CAIDA)
		local d = V(-0.6, 0, -0.4 + (idx % 3) * 0.4)
		if idx % 2 == 0 then d = V(0.3, 0, -1) end
		if t > 31.35 then d = d:Lerp(hacia_h, u(t, 31.35 + (idx % 4) * 0.08, 31.7 + (idx % 4) * 0.08)) end
		if t > 39.3 then d = d:Lerp(V(0.7 + (idx % 3) * 0.2, 0, 0.5), u(t, 39.3 + (idx % 4) * 0.12, 39.7 + (idx % 4) * 0.12)) end
		if t > 33.6 and t < 39.6 then
			ang = hacia(ang, suma(ang, CELULAR), ven(t, 33.6 + (idx % 5) * 0.12, 33.9 + (idx % 5) * 0.12, 39.2, 39.6))
			ex.cel = idx
		elseif t >= 39.6 then
			ang = hacia(ang, suma(ang, CEL_BAJO), u(t, 39.6, 40.0))
			ex.cel = idx
		end
		local r_, c_ = plantar(R, p, d.Unit, ang) return r_, c_, ex
	end
	return nil, nil, ex
end

-- ================= helados =================
local function ponerCono(i, cfsMano)
	local c = CONOS[i] if not c then return end
	if not cfsMano then c.cono.CFrame = FUERA c.bola.CFrame = FUERA return end
	local pos = (cfsMano * CF(0, -0.25, 0)).Position
	c.cono.CFrame = CF(pos + V(0, 0.25, 0)) * CFrame.Angles(0, 0, rad(90))
	c.bola.CFrame = CF(pos + V(0, 0.95, 0))
end
-- ================= salpicadura =================
local function ponerSplash(t)
	local k = t - 31.85
	local c = CAIDA + V(0, YW, 0)
	if k < 0 or k > 2.2 then
		for _, g in pairs(SPL) do for _, p in ipairs(g) do p.CFrame = FUERA end end
	else
		for i, p in ipairs(SPL.col) do
			local h = math.max(0.1, (6 - i * 1.0) * math.sin(math.min(math.pi, k / 1.1 * math.pi)))
			local r = 1.9 - i * 0.35 + 0.6 * math.min(1, k)
			if k < 1.1 then p.Size = V(h, r * 2, r * 2) p.CFrame = CF(c + V(0, h / 2, 0)) * CFrame.Angles(0, 0, rad(90)) else p.CFrame = FUERA end
		end
		for i, p in ipairs(SPL.anillo) do
			local a = i / #SPL.anillo * math.pi * 2
			local r = 1.2 + 4.5 * math.min(1, k / 1.4)
			local s = math.max(0.1, 1.2 * (1 - k / 2.0))
			p.Size = V(s, s, s)
			local q = c + V(math.cos(a) * r, 0.05, math.sin(a) * r)
			p.CFrame = (q.Z > -101.6) and FUERA or CF(q)
		end
		for i, p in ipairs(SPL.gotas) do
			local a = hash(i) * math.pi * 2
			local vh = 3 + 6 * hash(i * 3) local vy = 8 + 10 * hash(i * 7)
			local pos = c + V(math.cos(a) * vh * k, vy * k - 18 * k * k, math.sin(a) * vh * k)
			if pos.Y < YW then p.CFrame = FUERA else p.CFrame = CF(pos) end
		end
	end
	-- ondas mientras chapotea
	local hp = A.Heladero.m:FindFirstChild("UpperTorso")
	local on = t > 32.2 and t < 38.6 and hp
	for i, p in ipairs(ONDAS) do
		if not on then p.CFrame = FUERA else
			local ph = ((t * 0.9 + i / #ONDAS) % 1)
			local a = i / #ONDAS * math.pi * 2 + t * 0.3
			local r = 1.3 + 0.7 * math.sin(t * 2 + i)
			local s = 0.45 * (1 - ph * 0.3)
			local q = V(hp.Position.X, YW, hp.Position.Z) + V(math.cos(a) * r, 0.02, math.sin(a) * r)
			p.Size = V(s, s * 0.5, s)
			p.CFrame = (q.Z > -101.8) and FUERA or CF(q)
		end
	end
end

-- ================= aplicar =================
E._cfs = {}
function E.aplicar(t)
	E._t = t
	local cfs, exs = {}, {}
	local function uno(n, f)
		local r, c, ex = f(t)
		cfs[n] = c exs[n] = ex or {}
		A[n].poner(c)
		mojado(A[n], (c and (ex or {}).wet) or 0)
		ponerPlaca(n, t)
	end
	uno("Max", fMax)
	uno("Leo", fLeo)
	uno("Heladero", fHeladero)
	for _, n in ipairs(NOMBRES) do
		if n ~= "Max" and n ~= "Leo" and n ~= "Heladero" then
			uno(n, function(tt) return fGente(n, tt) end)
		end
	end
	E._cfs = cfs
	goteo("Heladero", cfs.Heladero, {A.Heladero.m.Head, A.Heladero.m.UpperTorso, A.Heladero.m.LeftHand, A.Heladero.m.RightHand}, t, exs.Heladero.drip or 0)
	goteo("Max", cfs.Max, {A.Max.m.RightHand, A.Max.m.LeftHand}, t, (t > 38.7 and t < 42) and 0.6 or 0)
	goteo("Leo", cfs.Leo, {A.Leo.m.RightHand, A.Leo.m.LeftHand}, t, (t > 38.7 and t < 42) and 0.6 or 0)
	-- celulares
	local usados = {}
	for _, n in ipairs(NOMBRES) do
		local ex = exs[n]
		if ex and ex.cel and cfs[n] then
			local slot = (n == "Vecino4" and t < 26.7) and 8 or ((tonumber(n:match("%d+")) % 8) + 1)
			if not usados[slot] then
				usados[slot] = true
				local mano = cfs[n][A[n].m.RightHand]
				local cf = mano * CF(0, -0.3, -0.05) * CFrame.Angles(rad(-90), 0, 0) * CFrame.Angles(0, rad(180), 0)
				if t > 33.6 and t < 39.6 and CROWD[n] then cf = mano * CF(0, -0.25, 0) * CFrame.Angles(rad(-90), 0, 0) * CFrame.Angles(rad(90), 0, 0) end
				CEL[slot].c.CFrame = cf
				CEL[slot].s.CFrame = cf
			end
		end
	end
	for i = 1, 8 do if not usados[i] then CEL[i].c.CFrame = FUERA CEL[i].s.CFrame = FUERA end end
	-- helados: el heladero da uno; los tres clientes tienen el suyo
	ponerCono(4, (exs.Heladero.cono and cfs.Heladero) and cfs.Heladero[A.Heladero.m.RightHand] or nil)
	for i = 1, 3 do
		local n = "Vecino" .. (i + 9)
		local tiene = exs[n] and exs[n].cono and cfs[n] and t > 5.75 + i * 0.25
		ponerCono(i, tiene and cfs[n][A[n].m.RightHand] or nil)
	end
	-- multa: en la mano del policía, luego en la de Max
	if exs.Policia and exs.Policia.hoja and cfs.Policia then
		HOJA.CFrame = cfs.Policia[A.Policia.m.RightHand] * CF(0, -0.6, -0.1) * CFrame.Angles(rad(-90), 0, 0)
	elseif t >= 25.6 and t < 26.7 and cfs.Max then
		HOJA.CFrame = cfs.Max[A.Max.m.RightHand] * CF(0, -0.6, -0.1) * CFrame.Angles(rad(-90), 0, 0) * CFrame.Angles(0, rad(180), 0)
	else HOJA.CFrame = FUERA end
	-- nota 20
	if exs.Profesora and exs.Profesora.nota and cfs.Profesora then
		NOTA20.CFrame = cfs.Profesora[A.Profesora.m.RightHand] * CF(0, -0.75, -0.15) * CFrame.Angles(rad(-90), 0, 0) * CFrame.Angles(0, rad(180), 0)
	else NOTA20.CFrame = FUERA end
	ponerSplash(t)
	-- cruce solo en S1
	local cr = PROPS and PROPS:FindFirstChild("Cruce")
	if cr then cr.Parent = PROPS end
	return cfs.Max
end

-- ================= caras =================
E.caras = {
	{0, "Max", "normal"}, {2.2, "Max", "feliz"}, {11.5, "Max", "feliz"}, {15.2, "Max", "sospecha"}, {17.1, "Max", "decidido"},
	{20.3, "Max", "feliz"}, {21.4, "Max", "preocupado"}, {22.1, "Max", "feliz"}, {23.6, "Max", "sorpresa"}, {24.1, "Max", "feliz"},
	{25.6, "Max", "sorpresa"}, {26.0, "Max", "preocupado"}, {26.7, "Max", "preocupado"}, {31.3, "Max", "sorpresa"}, {33.4, "Max", "sospecha"},
	{35.2, "Max", "decidido"}, {38.7, "Max", "normal"}, {41.0, "Max", "feliz"}, {45.3, "Max", "normal"}, {47.7, "Max", "feliz"},
	{0, "Leo", "feliz"}, {15.3, "Leo", "normal"}, {26.7, "Leo", "feliz"}, {31.35, "Leo", "sorpresa"}, {33.5, "Leo", "preocupado"}, {35.2, "Leo", "decidido"}, {38.7, "Leo", "feliz"},
	{0, "Heladero", "feliz"}, {31.2, "Heladero", "sorpresa"}, {31.7, "Heladero", "miedo"}, {36.5, "Heladero", "sorpresa"}, {38.7, "Heladero", "normal"},
	{39.2, "Heladero", "preocupado"}, {41.2, "Heladero", "sorpresa"}, {42.6, "Heladero", "feliz"},
	{0, "Profesora", "feliz"}, {0, "Policia", "decidido"}, {25.0, "Policia", "sospecha"},
	{0, "Vecino1", "feliz"}, {0, "Vecino2", "feliz"}, {0, "Vecino3", "normal"}, {0, "Vecino4", "normal"},
	{20.4, "Vecino1", "sospecha"}, {20.8, "Vecino2", "sospecha"}, {21.1, "Vecino3", "sospecha"}, {21.5, "Vecino4", "sospecha"},
	{26.7, "Vecino1", "feliz"}, {26.7, "Vecino2", "feliz"}, {26.7, "Vecino3", "feliz"}, {26.7, "Vecino4", "feliz"},
	{0, "Vecino5", "feliz"}, {0, "Vecino6", "normal"}, {23.6, "Vecino6", "sospecha"}, {26.7, "Vecino6", "normal"},
	{0, "Vecino7", "feliz"}, {0, "Vecino8", "feliz"}, {0, "Vecino9", "feliz"}, {0, "Vecino10", "feliz"}, {0, "Vecino11", "feliz"}, {0, "Vecino12", "feliz"},
}
for _, n in ipairs({"Vecino1", "Vecino2", "Vecino3", "Vecino4", "Vecino5", "Vecino7", "Vecino8", "Vecino9"}) do
	table.insert(E.caras, {31.4, n, "sorpresa"}) table.insert(E.caras, {33.7, n, "feliz"}) table.insert(E.caras, {39.4, n, "normal"})
end
table.sort(E.caras, function(a, b) return a[1] < b[1] end)
local function boca(n, on, t)
	local a = A[n] if not a then return end
	local p = a.m:FindFirstChild("CaraPlano") local Rr = p and p:FindFirstChild("Cara") and p.Cara.R
	if not Rr then return end
	if on then
		local k = math.abs(math.sin(t * 13 + #n)) * (0.6 + 0.4 * math.sin(t * 5.3))
		Rr.Boca.Tapa.Visible = k < 0.15
		Rr.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
		Rr.Boca.Rotation = 0
		a._hablo = true
	elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "feliz") end
end
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
	for _, n in ipairs({"Max", "Leo", "Heladero"}) do boca(n, habla(n, t) and (A[n].visible == true), t) end
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if n == "Leo" and t > 44.35 and t < 44.75 then on = true end   -- guiño
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end
function E.luz(t) end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {workspace.CiudadDeMax}
	local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = env
	local sondas = Instance.new("Folder") sondas.Name = "Sondas" sondas.Parent = workspace
	local lista = {}
	for n, a in pairs(A) do
		for _, p in ipairs(a.partes) do
			if CUERPO_N[p.Name] then
				local q = Instance.new("Part") q.Name = n .. "." .. p.Name q.Size = p.Size * 0.8 q.Anchored = true q.CanCollide = false q.Transparency = 1 q.Parent = sondas
				q:SetAttribute("Actor", n)
				table.insert(lista, {p = p, q = q, n = n})
			end
		end
	end
	local opA = OverlapParams.new() opA.FilterType = Enum.RaycastFilterType.Include opA.FilterDescendantsInstances = {sondas}
	local malos, lista2 = {}, {}
	local function nota(k, t)
		local r = malos[k]
		if r and t - r[2] <= paso * 1.6 then r[2] = t else r = {t, t} malos[k] = r table.insert(lista2, {k, r}) end
	end
	local function ignorar(q, x, t)
		local top = q.Position.Y + q.Size.Y / 2
		if q.Size.Y < 1.2 and top < 0.8 and math.max(q.Size.X, q.Size.Z) > 3 then return true end
		if q.Name == "Agua" or q.Name == "FondoLago" or q.Name == "Suelo" then return true end
		if x.n == "Heladero" and t > 30.0 and t < 38.7 and (q.Name == "Roca") then return true end
		if (x.n == "Max" or x.n == "Leo") and t > 26.6 and t < 35.5 and q:IsDescendantOf(workspace.CiudadDeMax.Parque.LagoDeLosPatos.lagoP_banca4) then return true end
		return false
	end
	local it = 0
	for t = 0, total or E.TOTAL, paso do
		it = it + 1 if it % 4 == 0 then task.wait() end
		E.aplicar(t)
		for _, x in ipairs(lista) do x.q.CFrame = x.p.CFrame end
		for _, x in ipairs(lista) do
			if x.p.Position.Y > -100 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do
					if q.Transparency < 1 and q.CanCollide and not ignorar(q, x, t) then nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.", ""), t) end
				end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					local par = (x.n == "Vecino1" and m == "Vecino2") or (x.n == "Vecino2" and m == "Vecino1")
					if m and m ~= x.n and x.n < m and not (par and t > 3.6 and t < 5.5) then nota(x.q.Name .. " x " .. q.Name, t) end
				end
			end
		end
	end
	sondas:Destroy()
	local out = {}
	for _, x in ipairs(lista2) do table.insert(out, string.format("%05.1f-%05.1f %s", x[2][1], x[2][2], x[1])) end
	table.sort(out)
	return out
end

-- ================= miniatura =================
function E.miniatura()
	E._mini = true
	E.aplicar(34.2)
	pcall(Caras.poner, A.Heladero.m, "miedo") pcall(Caras.poner, A.Max.m, "sorpresa")
	local h = A.Heladero.m.Head.Position
	return CFrame.lookAt(h + V(1.5, 2.2, -7.5), h + V(0.5, 0.6, 0))
end
return E
