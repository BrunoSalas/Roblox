-- Escena del short "Everybody goes out partying… except me" (ModuleScript ReplicatedStorage/ShortFiesta/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas, sin física). Los pies se plantan en el suelo real (raycast),
-- las manos llegan a su objetivo con un buscador de ángulos y E.revisar lista cualquier choque entre cuerpos o con el set.
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminación.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-900, 400, 900)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 57.4
local SET = workspace:WaitForChild("SetFiesta")
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function lin(s, a, b) return math.clamp((s - a) / (b - a), 0, 1) end
local function ven(s, a, b, c, d) return math.min(u(s, a, b), 1 - u(s, c, d)) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, 1) end return CFrame.lookAt(p, p + d.Unit) end
local function dlerp(a, b, k) local r = plano(a).Unit:Lerp(plano(b).Unit, k) if r.Magnitude < 1e-3 then return plano(b).Unit end return r.Unit end
local FUERA = CF(0, -300, 0)
E.FUERA = FUERA
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end

-- ================= suelo por raycast (con caché) =================
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {SET.Suelos}
local cache = {}
local function piso(x, z)
	local k = math.floor(x * 10 + 0.5) * 100000 + math.floor(z * 10 + 0.5)
	local y = cache[k]
	if not y then
		local r = workspace:Raycast(V(x, O.Y + 30, z), V(0, -60, 0), rp)
		y = r and r.Position.Y or O.Y
		cache[k] = y
	end
	return y
end
E.piso = piso

-- ================= utilidades de medida =================
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end

-- ================= rig cinemático (igual que Detective / Ctrl+Z) =================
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
	R.orden, R.juntas = {}, {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do
		local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do
			if not visto[x.to] then
				visto[x.to] = true
				local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
				if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name R.juntas[x.e.name] = true end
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
	end
	R.por = {}
	for _, p in ipairs(R.partes) do R.por[p.Name] = R.por[p.Name] or {} table.insert(R.por[p.Name], p) end
	return R
end
local function minY(R, cfs, nombres)
	local mn = 1e9
	for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	return mn
end
local PIES = {"Suela", "V_Pie"}

-- ================= poses =================
local function mezclar(a, b, k)
	local r = {}
	for n, x in pairs(a) do r[n] = x end
	for n, y in pairs(b) do r[n] = (r[n] or V()):Lerp(y, k) end
	for n, x in pairs(a) do if b[n] == nil then r[n] = x:Lerp(V(), k) end end
	return r
end
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end
-- cuclillas / rebote (las rodillas se doblan; el plantado baja la cadera solo)
local function flexion(k) return {LeftHip = vv(55 * k), RightHip = vv(55 * k), LeftKnee = vv(-90 * k), RightKnee = vv(-90 * k), LeftAnkle = vv(35 * k), RightAnkle = vv(35 * k), Waist = vv(-14 * k)} end

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}
local NOMBRES = {"Max", "Leo", "V1", "V2", "V3", "V4", "V5"}
local VEC = {"V1", "V2", "V3", "V4", "V5"}

-- ================= marcas (local) =================
local MW = W(-38.6, 0, -2.5)          -- Max en la ventana (mira +X)
local MD0, MD1, MD2 = W(-38.4, 0, 3.0), W(-35.6, 0, 3.0), W(-33.6, 0, 2.4)
local GATE = W(-5.0, 0, -7.6)         -- Max frente al portón de la cancha (mira -Z)
local ALL = W(1.15, 0, 10.9)          -- Max en el callejón, espalda contra el muro oeste (mira +X)
local G = W(7.8, 0, 7.2)             -- Max frente al portón de la cochera (mira +Z)
local LGa = W(8.6, 0, 13.0)           -- Leo dentro de la cochera (mira -Z)
local LJ = W(11.6, 0, 4.2)
local G2 = W(6.0, 0, 5.6)            -- Max se hace a un lado (deja salir a Leo)            -- Leo junto a Max tras salir
local DM, DL = W(10.6, 0, 3.0), W(15.4, 0, 3.0)  -- baile
local SETO = {V1 = W(15.5, 0, 11.3), V2 = W(19.4, 0, 11.3), V3 = W(23.7, 0, 11.3), V4 = W(27.8, 0, 11.3)}
local CAMINO_V = {
	V1 = {W(-31.5, 0, -2.6), W(-26.0, 0, -2.4), W(-12.0, 0, -2.2)},
	V2 = {W(-32.0, 0, 1.6), W(-26.0, 0, 1.7), W(-14.0, 0, 1.8)},
	V3 = {W(-29.5, 0, -5.9), W(-24.0, 0, -5.8), W(-10.0, 0, -5.6)},
	V4 = {W(-32.6, 0, 5.4), W(-26.0, 0, 5.5), W(-16.0, 0, 5.6)},
}
local SALIDA_V = {V1 = 1.9, V2 = 1.6, V3 = 2.2, V4 = 2.6}
local VEL_V = {V1 = 3.0, V2 = 3.2, V3 = 3.4, V4 = 3.1}

-- ================= golpes de aire de Leo (inflando globos) =================
local HUSS = {}
for _, s in ipairs({{7.75, 9.6, 1.0}, {12.8, 17.2, 1.2}, {17.6, 22.0, 1.6}, {22.2, 26.8, 2.2}, {26.8, 28.6, 3.0}}) do
	local x = s[1] while x < s[2] - 0.02 do table.insert(HUSS, x) x = x + 1 / s[3] end
end
E.HUSS = HUSS
local function soplo(t)
	local b
	for _, h in ipairs(HUSS) do if h <= t then b = h else break end end
	if not b then return 0 end
	local p = (t - b) / 0.42
	if p < 1 then return math.sin(math.pi * p) end
	return 0
end
E.soplo = soplo

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Max", 0.25, "66854875085039983666431000000009948943465855878673117853204321000000003897768845414985321"},
	{"Max", 10.30, "169868894067978755775247451375332132"},
	{"Max", 15.60, "6952598616965147660653375321"},
	{"Max", 23.20, "894564963496302677652100000019756179734988418579946582376653321"},
	{"Leo", 31.00, "49975034311000000166876967168364398456641697216657511212"},
	{"VEC", 35.00, "28987699875787543321"},
	{"Max", 37.60, "596956589602978978777611486621321"},
	{"Leo", 39.60, "59986784585475854232"},
	{"Max", 51.30, "789540820299769810785863355765675411674321211000000016637279755986532"},
	{"Max", 55.10, "3876018775927718676596467543232"},
}
local function boca(nombre, t)
	for _, l in ipairs(LIP) do
		if (l[1] == nombre or (l[1] == "VEC" and nombre:sub(1, 1) == "V")) and t >= l[2] then
			local i = math.floor((t - l[2]) * 20) + 1
			if i <= #l[3] then
				local a = tonumber(l[3]:sub(i, i)) or 0
				local b = tonumber(l[3]:sub(i + 1, i + 1)) or a
				local f = (t - l[2]) * 20 - (i - 1)
				return (a + (b - a) * f) / 9, true
			end
		end
	end
	return 0, false
end
-- Leo jadeando al final (sin voz propia: la boca sigue el jadeo)
local JADEO = {48.8, 49.45, 50.1, 50.75}

-- ================= buscador de brazos =================
local function alcanzar(R, rootCF, base, lado, obj, rango)
	local mano = R.m:FindFirstChild(lado .. "Hand")
	local sh, el = lado .. "Shoulder", lado .. "Elbow"
	rango = rango or {}
	local best, bp = 1e9, nil
	local function prueba(x, z, e)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a[sh] = (a[sh] or V()) + vv(x, 0, z) a[el] = vv(e)
		local c = R.fk(rootCF, a)
		local h = c[mano].Position
		local d = (h - obj).Magnitude
		if d < best then best = d bp = {x, z, e} end
	end
	for x = rango.x0 or -40, rango.x1 or 180, 15 do for z = -75, 75, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
	local b0 = bp
	for x = b0[1] - 12, b0[1] + 12, 3 do for z = b0[2] - 12, b0[2] + 12, 3 do for e = math.max(0, b0[3] - 12), math.min(160, b0[3] + 12), 3 do prueba(x, z, e) end end end
	local r = {} r[sh] = (base[sh] or V()) + vv(bp[1], 0, bp[2]) r[el] = vv(bp[3])
	return r, best
end
-- cabeza que mira a un punto (busca Neck)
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

-- ================= plantar en el suelo =================
local function raizDe(R, p, d) return mira(V(p.X, piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
local function plantar(R, p, d, ang, nombres)
	local f = piso(p.X, p.Z)
	local root = mira(V(p.X, f, p.Z), d) * CF(0, R.alt, 0)
	local c = R.fk(root, ang)
	local mn = minY(R, c, nombres or PIES)
	root = root + V(0, f + 0.01 - mn, 0)
	return root, R.fk(root, ang)
end
E.plantar = plantar

-- sube la raíz si alguna pieza visible quedó bajo el piso (para raíces calculadas a mano)
local function sinHundir(R, root, ang)
	local c = R.fk(root, ang)
	local sube = 0
	for _, p in ipairs(R.partes) do
		if p.Transparency < 1 and p ~= R.root and c[p] then
			local f = piso(c[p].Position.X, c[p].Position.Z) + 0.01
			for _, q in ipairs(esquinas(c[p], p.Size)) do if f - q.Y > sube then sube = f - q.Y end end
		end
	end
	if sube > 0 then root = root + V(0, sube, 0) c = R.fk(root, ang) end
	return root, c
end

-- recorrido por puntos con velocidad constante
local function recorrido(pts, k)
	local L, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d L = L + d end
	local x = k * L
	for i = 1, #pts - 1 do
		if x <= seg[i] or i == #pts - 1 then local f = math.clamp(x / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], f), (pts[i + 1] - pts[i]), x end
		x = x - seg[i]
	end
end
local function largo(pts) local L = 0 for i = 1, #pts - 1 do L = L + (pts[i + 1] - pts[i]).Magnitude end return L end
-- camina por pts entre t0 y t1 (arranca y frena suave); devuelve pos, dir, ang de caminar
local function andar(pts, t0, t1, t, amp)
	local k = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local kk = k < 0.12 and (k * k / 0.24) or (k > 0.88 and (1 - (1 - k) ^ 2 / 0.24) or (0.06 + (k - 0.12) * (0.88 / 0.76)))
	kk = math.clamp(kk, 0, 1)
	local p, d, dist = recorrido(pts, kk)
	local fuerza = (amp or 1) * math.min(1, k / 0.1, (1 - k) / 0.1)
	if k <= 0 or k >= 1 then fuerza = 0 end
	return p, d, caminar(dist * 1.55, fuerza), fuerza
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresFiesta") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresFiesta" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortFiesta"):WaitForChild("Reparto")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		-- rubor de Leo (cachetes rojos de tanto soplar)
		if n == "Leo" then
			local pl = m:FindFirstChild("CaraPlano")
			if pl then
				for _, d in ipairs({{0.24, 0.6}, {0.76, 0.6}}) do
					local f = Instance.new("Frame") f.Name = "Rubor" f.AnchorPoint = Vector2.new(0.5, 0.5) f.Size = UDim2.fromScale(0.17, 0.1)
					f.Position = UDim2.fromScale(d[1], d[2]) f.BackgroundColor3 = C3(240, 70, 70) f.BackgroundTransparency = 1 f.BorderSizePixel = 0 f.Parent = pl.Cara.R
					local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = f
				end
			end
		end
		m.Parent = F
		A[n] = rig(m)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
	end
	E.focos.ManoMax = function() return A.Max.m.RightHand.Position end
	-- props del set
	local function cf0(p) return p:GetAttribute("CF0") or p.CFrame end
	P.puerta = SET.CasaMax.Puerta
	P.puertaCF = cf0(P.puerta)
	P.bisagra = W(-36.3, 0, 5.4)
	P.slats = {} for i = 1, 7 do P.slats[i] = SET.Garaje.Porton["Tablilla" .. i] P.slats[i]:SetAttribute("Y0", cf0(P.slats[i]).Position.Y) end
	P.manija = SET.Garaje.Porton.Manija P.manijaY0 = cf0(P.manija).Position.Y
	E.focos.Manija = function() return P.manija.Position end
	P.rendija = SET.Garaje.Rendija
	E.focos.Rendija = function() return W(8.5, 0.6, 9.0) end
	P.balon = SET.Cancha.Balon
	P.balonRel = {} for _, q in ipairs(SET.Cancha:GetChildren()) do if q.Name == "Costura" then P.balonRel[q] = cf0(P.balon):ToObjectSpace(cf0(q)) end end
	E.focos.Balon = function() return P.balon.Position end
	P.sombra = SET.Callejon.Sombra
	P.pancarta = SET.Fiesta.Pancarta
	P.globosFiesta = {} for _, q in ipairs(SET.Globos.Fiesta:GetChildren()) do
		-- los de los postes (y > 9) siempre están; los del suelo aparecen en la fiesta
		local c0 = cf0(q)
		if c0.Position.Y < O.Y + 4 then table.insert(P.globosFiesta, {q, c0}) end
	end
	-- globo de Leo (el que infla y se le escapa)
	local g = Instance.new("Part") g.Name = "GloboLeo" g.Size = V(2, 2.3, 2) g.Color = C3(232, 62, 70) g.Material = Enum.Material.SmoothPlastic g.Reflectance = 0.12
	g.Anchored = true g.CanCollide = false g.CanQuery = false g.CastShadow = true g.Parent = F
	local me = Instance.new("SpecialMesh") me.MeshType = Enum.MeshType.Sphere me.Parent = g
	P.globo = g
	E.focos.Globo = function() return P.globo.Position end
	-- regalo del vecino
	P.regalo = SET.Props.Regalo
	-- pulgar de Max
	local pu = Instance.new("Part") pu.Name = "Pulgar" pu.Size = V(0.26, 0.5, 0.26) pu.Material = Enum.Material.SmoothPlastic
	pu.Anchored = true pu.CanCollide = false pu.CanQuery = false pu.Parent = F
	for _, q in ipairs(A.Max.por["V_Puno"] or {}) do pu.Color = q.Color break end
	P.pulgar = pu
	-- luces de cara (relleno) por actor
	P.caraLuz = {}
	for _, n in ipairs(NOMBRES) do
		local q = Instance.new("Part") q.Name = "LuzCara" .. n q.Size = V(0.2, 0.2, 0.2) q.Transparency = 1 q.Anchored = true q.CanCollide = false q.CanQuery = false q.CastShadow = false q.Parent = F
		local l = Instance.new("PointLight") l.Name = "Luz" l.Range = 7 l.Brightness = 0 l.Shadows = false l.Parent = q
		P.caraLuz[n] = q
	end
	E.calibrar()
end

-- ================= calibraciones (todas por medida) =================
function E.calibrar()
	local Mx, Lx = A.Max, A.Leo
	-- ventana: mano izquierda en el marco, cabeza un poco gacha
	do
		local r = raizDe(Mx, MW, V(1, 0, 0))
		local base = {Waist = vv(-6), Neck = vv(-12)}
		cal.VENTANA = base
		cal.MIRA_PUERTA = cabeza(Mx, r, {Waist = vv(-4)}, W(-37.5, 5.4, 6.0))
	end
	-- fedora al salir
	do
		local r = raizDe(Mx, MD2, V(1, 0, -0.15))
		local c = Mx.fk(r, {Neck = vv(-6)})
		cal.SOMBRERO = alcanzar(Mx, r, {Neck = vv(-6)}, "Right", (c[Mx.m.Head] * CF(0.35, 0.75, -1.2)).Position)
	end
	-- cancha: mira alrededor y luego a la derecha (hacia la cochera)
	do
		local r = raizDe(Mx, GATE, V(0, 0, -1))
		cal.CANCHA_I = cabeza(Mx, r, {}, W(-13, 4.5, -16))
		cal.CANCHA_D = cabeza(Mx, r, {}, W(6, 4.5, -11))
		cal.CANCHA_CALLE = cabeza(Mx, r, {}, W(10, 4.5, -2))
	end
	-- callejón: espalda al muro, mira la sombra
	do
		local r = raizDe(Mx, ALL, V(1, 0, 0))
		cal.SOMBRA = cabeza(Mx, r, {}, W(3.9, 5.6, 16.2))
		cal.PALMAS_MURO = suma(alcanzar(Mx, r, {}, "Left", W(0.15, 2.9, ALL.Z - O.Z - 1.0)), alcanzar(Mx, r, {}, "Right", W(0.15, 2.9, ALL.Z - O.Z + 1.0)))
	end
	-- manija del portón
	do
		local r = raizDe(Mx, G, V(0, 0, 1))
		local base = {Waist = vv(-6)}
		local m0 = P.manija.Position
		cal.MANIJA = suma(base, alcanzar(Mx, r, base, "Right", m0 + V(0.15, 0.05, -0.38)))
		cal.MANIJA_ALTA = suma(base, alcanzar(Mx, r, base, "Right", m0 + V(0.15, 2.4, -0.38)))
	end
	-- Max y Leo: palmas arriba, brazos abiertos, saludo, pulgar
	for _, n in ipairs({"Max", "Leo"}) do
		local R = A[n]
		local r = raizDe(R, DM, V(0, 0, -1))
		local c = R.fk(r, {})
		local cab = c[R.m.Head]
		cal[n .. "_CLAP"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.16, 2.0, -0.25)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.16, 2.0, -0.25)).Position))
		cal[n .. "_ABRE"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-1.6, 1.3, -0.4)).Position), alcanzar(R, r, {}, "Right", (cab * CF(1.6, 1.3, -0.4)).Position))
		cal[n .. "_SALUDO"] = alcanzar(R, r, {}, "Right", (cab * CF(1.25, 0.9, -0.5)).Position)
		cal[n .. "_ATRAS"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-1.1, -2.6, 0.9)).Position, {x0 = -90, x1 = 60}), alcanzar(R, r, {}, "Right", (cab * CF(1.1, -2.6, 0.9)).Position, {x0 = -90, x1 = 60}))
	end
	do
		local r = raizDe(Mx, DM, V(0, 0, -1))
		local c = Mx.fk(r, {})
		cal.PULGAR = alcanzar(Mx, r, {}, "Right", (c[Mx.m.Head] * CF(0.95, -1.9, -1.35)).Position)
		cal.MIRA_LEO = cabeza(Mx, r, {}, W(16.4, 1.6, 3.6))
	end
	-- Leo: globo en la boca (ambas manos), gritar, mirar la casa
	do
		local r = raizDe(Lx, LGa, V(0, 0, -1))
		local c = Lx.fk(r, {})
		local cab = c[Lx.m.Head]
		cal.GLOBO_CENTRO = cab * CF(0, -0.35, -1.75)
		local gc = cal.GLOBO_CENTRO.Position
		cal.GLOBO = suma(alcanzar(Lx, r, {}, "Left", (cal.GLOBO_CENTRO * CF(-0.72, -0.15, 0.15)).Position), alcanzar(Lx, r, {}, "Right", (cal.GLOBO_CENTRO * CF(0.72, -0.15, 0.15)).Position))
		cal.GRITA = suma(alcanzar(Lx, r, {}, "Left", (cab * CF(-1.15, 1.5, -0.35)).Position), alcanzar(Lx, r, {}, "Right", (cab * CF(1.15, 1.5, -0.35)).Position))
		cal.LEO_CASA = cabeza(Lx, r, {}, W(20, 5, 10))
		local r2 = raizDe(Lx, LJ, V(-1, 0, 0.25))
		cal.LEO_MAX = cabeza(Lx, r2, {}, W(6.0, 5.6, 5.6))
	end
	-- Leo sentado en el suelo (piernas al frente, se apoya atrás en los globos)
	do
		local ang = {LeftHip = vv(84, 0, -8), RightHip = vv(84, 0, 8), LeftKnee = vv(-18), RightKnee = vv(-12), Waist = vv(14), Neck = vv(10)}
		local p = DL + V(0, 0, 0.7)
		local root, c = plantar(Lx, p, V(0, 0, -1), ang, {"V_Muslo", "V_Cinturon", "Suela", "V_Pie", "V_Pierna"})
		local r = root
		cal.SENTADO = {root = root, ang = suma(suma(ang, alcanzar(Lx, r, ang, "Left", (r * CF(-1.3, -1.0, 0.9)).Position, {x0 = -90, x1 = 90})), alcanzar(Lx, r, ang, "Right", (r * CF(1.3, -1.0, 0.9)).Position, {x0 = -90, x1 = 90}))}
	end
	-- vecinos: brazos arriba; V1 lleva el regalo y luego lo esconde
	for _, n in ipairs(VEC) do
		local R = A[n]
		local r = raizDe(R, SETO[n] or SETO.V1, V(0, 0, -1))
		local c = R.fk(r, {})
		local cab = c[R.m.Head]
		cal[n .. "_ABRE"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.7, 1.8, -0.35)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.7, 1.8, -0.35)).Position))
		cal[n .. "_CLAP"] = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.15, -0.1, -0.9)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.15, -0.1, -0.9)).Position))
	end
	do
		local R = A.V1
		local r = raizDe(R, W(-24, 0, -3), V(1, 0, 0))
		local c = R.fk(r, {})
		local cab = c[R.m.Head]
		cal.REGALO_POS = r:ToObjectSpace(cab * CF(0, -2.05, -1.05))
		cal.REGALO = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.6, -2.05, -1.05)).Position), alcanzar(R, r, {}, "Right", (cab * CF(0.6, -2.05, -1.05)).Position))
		cal.ESCONDE_POS = r:ToObjectSpace(cab * CF(0, -2.6, 1.05))
		cal.ESCONDE = suma(alcanzar(R, r, {}, "Left", (cab * CF(-0.62, -2.6, 1.05)).Position, {x0 = -100, x1 = 60}), alcanzar(R, r, {}, "Right", (cab * CF(0.62, -2.6, 1.05)).Position, {x0 = -100, x1 = 60}))
	end
	print("CAL listo")
end

-- ================= MAX =================
local CAMINO_SALIDA = {MD0, MD1, MD2, W(-28, 0, 2.2), W(-20, 0, 1.6)}
local CAMINO_CANCHA = {W(-13.5, 0, -6.6), W(-8.0, 0, -7.4), GATE}
local CAMINO_CALLE = {W(-1.2, 0, 6.0), W(1.7, 0, 8.0), W(1.7, 0, 10.4), ALL}
local CAMINO_COCHERA = {ALL, W(1.7, 0, 10.2), W(1.7, 0, 8.4), W(2.4, 0, 6.8), W(5.0, 0, 6.4), G}
local GIRO_CASA = V(1, 0, 0.28)
local function fMax(t)
	local ang = respirar(t, 0)
	local p, d = MW, V(1, 0, 0)
	local nombres
	local libre -- root calculado aparte (salto)
	local ex = {}
	if t < 9.7 then
		-- en la ventana: frente cerca del cristal; al decir "menos yo" levanta la mirada (3.55)
		local pose = hacia(ang, cal.VENTANA, 1)
		pose = suma(pose, {Neck = vv(12 * u(t, 3.5, 3.95))})
		if t >= 7.75 then
			-- oye el jadeo: ceja y giro de cabeza hacia la puerta
			pose = hacia(pose, suma(cal.MIRA_PUERTA, {Waist = vv(-4)}), u(t, 8.05, 8.5))
			pose = hacia(pose, {LeftElbow = vv(80)}, u(t, 8.25, 8.55))
			pose = hacia(pose, {LeftShoulder = vv(-10), LeftElbow = vv(20)}, u(t, 8.55, 9.0))
		end
		ang = pose
	elseif t < 12.6 then
		-- sale por la puerta (9.9-10.4 se abre), se baja el ala de la fedora (11.0-11.6) y se va
		if t < 10.25 then p, d = MD0, V(1, 0, 0)
		else
			local q, dd, cam = andar(CAMINO_SALIDA, 10.25, 13.9, t, 1)
			p, d = q, dd
			ang = suma(ang, cam)
		end
		local k = ven(t, 10.95, 11.2, 11.55, 11.85)
		ang = hacia(ang, cal.SOMBRERO, k)
		ang = suma(ang, {Neck = vv(-8 * k)})
	elseif t < 17.4 then
		-- cancha: llega al portón (13.4-14.7), mira alrededor y a la derecha
		if t < 12.9 then p, d = W(-30, 0, 0), V(1, 0, 0) ex.oculto = true
		else
			local q, dd, cam = andar(CAMINO_CANCHA, 12.9, 14.75, t, 0.9)
			p, d = q, dd
			ang = suma(ang, cam)
			if t > 14.6 then d = dlerp(dd, V(0, 0, -1), u(t, 14.6, 15.0)) end
		end
		ang = hacia(ang, cal.CANCHA_I, ven(t, 15.0, 15.35, 15.9, 16.2))
		ang = hacia(ang, cal.CANCHA_D, u(t, 16.35, 16.7))
	elseif t < 22.2 then
		-- callejón: entra, espalda al muro, mira la sombra
		local q, dd, cam = andar(CAMINO_CALLE, 17.35, 18.55, t, 0.85)
		p, d = q, dd
		ang = suma(ang, cam)
		if t > 17.95 then d = dlerp(dd, V(1, 0, 0), u(t, 17.95, 18.45)) end
		ang = hacia(ang, cal.PALMAS_MURO, u(t, 18.6, 19.0))
		ang = hacia(ang, cal.SOMBRA, u(t, 18.9, 19.3) * (1 - 0.6 * u(t, 21.65, 22.0)))
		ang = suma(ang, {Waist = vv(2 * math.sin(t * 3))})
	elseif t < 26.8 then
		-- hacia la cochera, sigiloso
		local q, dd, cam = andar(CAMINO_COCHERA, 22.2, 25.9, t, 0.7)
		p, d = q, dd
		ang = suma(ang, cam)
		ang = suma(ang, {Waist = vv(-6), Neck = vv(4)})
		if t < 22.85 then d = dlerp(V(1, 0, 0), dd, u(t, 22.45, 22.85)) end
		if t > 25.3 then d = dlerp(dd, V(0, 0, 1), u(t, 25.3, 25.8)) end
	elseif t < 34.15 then
		-- mano a la manija, tiembla, inhala; el portón sube (29.8-30.4) y la mano sube con él
		p, d = G, V(0, 0, 1)
		local k = u(t, 26.8, 27.25)
		ang = hacia(ang, cal.MANIJA, k)
		if t > 27.4 and t < 28.1 then ang = suma(ang, {RightElbow = vv(2.5 * math.sin(t * 60)), RightShoulder = vv(1.5 * math.sin(t * 47))}) end
		-- inhala (28.4-29.3): pecho arriba
		local inh = ven(t, 28.35, 28.9, 29.4, 29.7)
		ang = suma(ang, {Waist = vv(5 * inh), Neck = vv(3 * inh)})
		if t >= 29.8 then
			ang = hacia(ang, cal.MANIJA_ALTA, u(t, 29.8, 30.15) * (1 - u(t, 30.2, 30.6)))
			if t >= 30.2 then ang = hacia(ang, {RightShoulder = V(), RightElbow = V()}, u(t, 30.2, 30.6)) end
			-- se echa un poco atrás de la sorpresa
			ang = suma(ang, {Waist = vv(8 * ven(t, 29.9, 30.2, 31.2, 31.8)), Neck = vv(6 * ven(t, 29.9, 30.2, 31.2, 31.8))})
		end
	elseif t < 41.2 then
		-- gira hacia la casa (34.2-34.7); primer plano: levanta la cabeza (la sombra del ala se retira)
		local q, dd, cam = andar({G, G2}, 34.2, 35.1, t, 0.6)
		p = q d = dlerp(V(0, 0, 1), GIRO_CASA, u(t, 34.2, 34.8))
		ang = suma(ang, cam)
		ang = suma(ang, {Neck = vv(-10 + 14 * u(t, 37.05, 37.55))})
		if t >= 39.6 then ang = suma(ang, {Neck = vv(0, 8 * u(t, 39.6, 39.9))}) end -- mira a Leo
	elseif t < 47.2 then
		-- BAILE
		p, d = DM, V(0, 0, -1)
		ang = suma(ang, flexion(0.18 + 0.12 * math.abs(math.sin((t - 41.2) * math.pi * 2))))
		if t < 42.6 then
			local clap = ven(t, 41.5, 41.75, 42.4, 42.6)
			ang = hacia(ang, cal.Max_ABRE, u(t, 41.3, 41.55) * (1 - clap))
			ang = hacia(ang, cal.Max_CLAP, clap * (0.5 + 0.5 * math.abs(math.cos((t - 41.75) * math.pi * 2))))
		elseif t < 43.8 then
			-- giro de espaldas (42.6-43.05), sostiene, giro de vuelta (43.35-43.8)
			local yaw = 180 * u(t, 42.6, 43.05) + 180 * u(t, 43.35, 43.8)
			d = (CFrame.Angles(0, rad(yaw), 0) * V(0, 0, -1))
			ang = hacia(ang, cal.Max_ABRE, 0.35)
		elseif t < 45.6 then
			-- mortal hacia atrás: anticipación 43.8-44.05, vuelo 44.05-44.9, aterrizaje 44.9-45.2
			local ant = u(t, 43.8, 44.05) * (1 - lin(t, 44.05, 44.15))
			ang = suma(ang, flexion(0.75 * ant))
			ang = hacia(ang, cal.Max_ATRAS, ant)
			if t >= 44.05 and t < 44.9 then
				local s = (t - 44.05) / 0.85
				local tuck = math.sin(math.pi * math.clamp((s - 0.1) / 0.75, 0, 1))
				local pose = {LeftHip = vv(105 * tuck), RightHip = vv(105 * tuck), LeftKnee = vv(-115 * tuck), RightKnee = vv(-115 * tuck), Waist = vv(-12 * tuck)}
				ang = hacia(respirar(t, 0), pose, 1)
				ang = hacia(ang, cal.Max_ABRE, 1 - tuck)
				ex.salto = s
			end
			if t >= 44.9 then
				local la = ven(t, 44.9, 45.0, 45.15, 45.5)
				ang = suma(ang, flexion(0.7 * la))
				ang = hacia(ang, cal.Max_ABRE, u(t, 45.05, 45.4))
			end
		else
			-- pose "¡ta-dá!" y luego saluda corriendo en el lugar
			ang = hacia(ang, cal.Max_ABRE, 1 - u(t, 46.3, 46.5))
			if t >= 46.4 then
				ang = suma(ang, caminar((t - 46.4) * 16, 0.5))
				ang = hacia(ang, suma(cal.Max_SALUDO, {RightElbow = vv(0, 0, 18 * math.sin((t - 46.4) * 14))}), u(t, 46.4, 46.6))
			end
		end
	elseif t < 51.2 then
		-- mira a Leo intentarlo; se ríe
		p, d = DM, V(0, 0, -1)
		ang = hacia(ang, cal.MIRA_LEO, u(t, 47.25, 47.6))
		ang = suma(ang, {Waist = vv(3 * math.sin(t * 18) * ven(t, 48.5, 48.7, 50.4, 50.8))})
	else
		-- a cámara: "Hasta yo." + pulgar arriba (53.0)
		p, d = DM, V(0, 0, -1)
		ang = suma(ang, {Neck = vv(-2, 6 * (1 - u(t, 51.2, 51.7)))})
		local kp = u(t, 52.95, 53.35)
		ang = hacia(ang, cal.PULGAR, kp)
		ex.pulgar = kp > 0.6
	end
	local root, c
	if ex.salto then
		-- arco del mortal: el giro va alrededor del centro del cuerpo
		local s = ex.salto
		local base0 = plantar(A.Max, DM, V(0, 0, -1), {})
		local h = 4 * 3.3 * s * (1 - s)
		local giro = 360 * suave((s - 0.04) / 0.92)
		local centro = base0 * CF(0, -0.6, 0)
		root = (centro + V(0, h, 0)) * CFrame.Angles(rad(giro), 0, 0) * CF(0, 0.6, 0)
		root, c = sinHundir(A.Max, root, ang)
	else
		root, c = plantar(A.Max, p, d, ang, nombres)
	end
	return root, c, ex
end

-- ================= LEO =================
local CAMINO_LEO = {LGa, W(8.6, 0, 11.8), W(9.6, 0, 10.2), W(9.8, 0, 7.6), LJ}
local function fLeo(t)
	local ang = respirar(t, 1.3)
	local p, d = LGa, V(0, 0, -1)
	local root, c
	local ex = {}
	if t < 30.6 then
		-- infla el globo (cada "huss" se inclina un poco); al abrirse el portón se congela
		ang = hacia(ang, cal.GLOBO, 1)
		local s = (t < 29.8) and soplo(t) or 0
		ang = suma(ang, {Waist = vv(-5 * s), Neck = vv(-4 * s)})
		ex.globo = "mano"
	elseif t < 34.1 then
		-- suelta el globo y grita con los brazos arriba
		local k = u(t, 30.6, 30.85)
		ang = hacia(ang, cal.GLOBO, 1 - k)
		ang = hacia(ang, suma(cal.GRITA, {LeftShoulder = vv(0, 0, 6 * math.sin(t * 9)), RightShoulder = vv(0, 0, -6 * math.sin(t * 9))}), u(t, 31.0, 31.3) * (1 - u(t, 33.6, 34.0)))
		ex.globo = (t < 30.9) and "mano" or "vuela"
	elseif t < 41.2 then
		ang = hacia(ang, cal.LEO_CASA, ven(t, 34.15, 34.5, 35.0, 35.3))
		if t >= 35.2 then
			local q, dd, cam = andar(CAMINO_LEO, 35.2, 37.1, t, 1)
			p, d = q, dd
			ang = suma(ang, cam)
			if t > 36.8 then d = dlerp(dd, V(-1, 0, 0.25), u(t, 36.8, 37.2)) end
			ang = hacia(ang, cal.LEO_MAX, u(t, 37.1, 37.4))
			-- "No lo sabías": niega con la cabeza
			if t >= 39.6 then ang = suma(ang, {Neck = vv(0, 12 * math.sin((t - 39.6) * 13) * (1 - u(t, 40.3, 40.6)))}) end
		end
		ex.globo = "fuera"
	elseif t < 47.2 then
		p, d = DL, V(0, 0, -1)
		ang = suma(ang, flexion(0.18 + 0.12 * math.abs(math.sin((t - 41.2) * math.pi * 2 + 0.4))))
		if t < 42.6 then
			local clap = ven(t, 41.5, 41.75, 42.4, 42.6)
			ang = hacia(ang, cal.Leo_ABRE, u(t, 41.3, 41.55) * (1 - clap))
			ang = hacia(ang, cal.Leo_CLAP, clap * (0.5 + 0.5 * math.abs(math.cos((t - 41.75) * math.pi * 2))))
		elseif t < 43.8 then
			local yaw = 180 * u(t, 42.62, 43.07) + 180 * u(t, 43.37, 43.82)
			d = (CFrame.Angles(0, rad(yaw), 0) * V(0, 0, -1))
			ang = hacia(ang, cal.Leo_ABRE, 0.35)
		elseif t < 46.4 then
			-- mira el mortal de Max y aplaude
			ang = suma(ang, {Neck = vv(8 * ven(t, 44.0, 44.3, 45.0, 45.3), 40 * u(t, 43.85, 44.1) * (1 - u(t, 45.4, 45.7)))})
			local clap = ven(t, 45.2, 45.35, 46.1, 46.3)
			ang = hacia(ang, cal.Leo_CLAP, clap * (0.5 + 0.5 * math.abs(math.cos((t - 45.35) * math.pi * 2.5))))
		else
			ang = suma(ang, caminar((t - 46.4) * 16, 0.5))
			ang = hacia(ang, suma(cal.Leo_SALUDO, {RightElbow = vv(0, 0, 18 * math.sin((t - 46.4) * 14))}), u(t, 46.4, 46.6))
		end
		ex.globo = "fuera"
	else
		ex.globo = "fuera"
		-- intento de mortal: se agacha (47.2-47.5), saltito (47.5-47.9), tambalea y cae sentado (48.15-48.6)
		if t < 47.9 then
			p, d = DL, V(0, 0, -1)
			local ant = u(t, 47.2, 47.5) * (1 - lin(t, 47.5, 47.6))
			ang = suma(ang, flexion(0.7 * ant))
			ang = hacia(ang, cal.Leo_ATRAS, ant)
			if t >= 47.5 then
				local s = (t - 47.5) / 0.4
				local h = 4 * 0.9 * s * (1 - s)
				local base0 = plantar(A.Leo, DL, V(0, 0, -1), {})
				ang = hacia(ang, cal.Leo_ABRE, 1)
				root = (base0 * CF(0, -0.6, 0) + V(0, h, 0)) * CFrame.Angles(rad(38 * math.sin(math.pi * s)), 0, 0) * CF(0, 0.6, 0)
				root, c = sinHundir(A.Leo, root, ang)
			end
		elseif t < 48.6 then
			-- tambalea con los brazos como molino y cae hacia atrás
			local k = u(t, 48.15, 48.6)
			local brazos = {LeftShoulder = vv(110 + 50 * math.sin(t * 22), 0, -30), RightShoulder = vv(110 + 50 * math.sin(t * 22 + 2), 0, 30)}
			local de = plantar(A.Leo, DL, V(0, 0, -1), hacia(respirar(t, 1), brazos, 1))
			root = de:Lerp(cal.SENTADO.root, k) * CFrame.Angles(rad(-12 * math.sin(math.pi * k)), 0, 0)
			ang = hacia(hacia(respirar(t, 1), brazos, 1), cal.SENTADO.ang, k)
			root, c = sinHundir(A.Leo, root, ang)
		else
			-- sentado entre los globos, jadeando
			local j = 0
			for _, h in ipairs(JADEO) do if t >= h and t < h + 0.5 then j = math.sin(math.pi * (t - h) / 0.5) end end
			ang = suma(cal.SENTADO.ang, {Waist = vv(-5 * j), Neck = vv(-7 * j)})
			root = cal.SENTADO.root
			c = A.Leo.fk(root, ang)
		end
	end
	if not root then root, c = plantar(A.Leo, p, d, ang) end
	return root, c, ex
end

-- ================= VECINOS =================
local function fVec(n, t)
	local ang = respirar(t, #n * 0.7)
	local ex = {}
	if t < 34.8 then
		local pts = CAMINO_V[n]
		if not pts or t < SALIDA_V[n] or t > 7.7 then return nil end
		local L = largo(pts)
		local t1 = SALIDA_V[n] + L / VEL_V[n]
		local q, dd, cam = andar(pts, SALIDA_V[n], t1, t, 1)
		ang = suma(ang, cam)
		if n == "V1" then
			-- regalo al frente; al pasar frente a la ventana de Max lo esconde detrás y mira
			local k = ven(t, 4.6, 5.0, 6.6, 7.0)
			ang = hacia(ang, hacia(cal.REGALO, cal.ESCONDE, k), 1)
			ang = suma(ang, {Neck = vv(4 * k, 50 * ven(t, 4.7, 5.0, 6.0, 6.4))})
			ex.regalo = k
		end
		local root, c = plantar(A[n], q, dd, ang)
		return root, c, ex
	end
	-- fiesta: escondidos detrás del seto (agachados) y saltan con "¡SORPRESA!"
	if not SETO[n] then return nil end
	local p, d = SETO[n], V(0, 0, -1)
	local sal = u(t, 34.85 + (#n % 3) * 0.04, 35.15 + (#n % 3) * 0.04)
	ang = suma(ang, flexion(0.95 * (1 - sal)))
	ang = suma(ang, {Waist = vv(13 * (1 - sal))})
	local idx = tonumber(n:sub(2)) or 1
	if t < 41.2 then
		ang = hacia(ang, {LeftElbow = vv(120), RightElbow = vv(120)}, math.min(1, sal * 2) * (1 - sal))
		ang = hacia(ang, cal[n .. "_ABRE"], sal)
		ang = suma(ang, {LeftShoulder = vv(0, 0, 8 * math.sin(t * 11 + idx)), RightShoulder = vv(0, 0, -8 * math.sin(t * 11 + idx))})
	else
		-- aplauden el baile; se ríen del intento de Leo
		local cl = 0.8 + 0.2 * math.abs(math.cos((t - 41.2) * math.pi * 2 + idx))
		ang = hacia(ang, cal[n .. "_CLAP"], cl)
		if t >= 47.9 then ang = suma(ang, {Waist = vv(4 * math.sin(t * 17 + idx))}) end
	end
	local root, c = plantar(A[n], p, d, ang)
	-- saltito de alegría
	local brinco = 0.55 * math.max(0, math.sin(math.pi * math.clamp((t - 35.0 - idx * 0.05) / 0.45, 0, 1)))
	if t > 35.0 and brinco > 0 then root = root + V(0, brinco, 0) c = A[n].fk(root, ang) end
	return root, c, ex
end

-- ================= ropa de Max (gabardina y bufanda con inercia) =================
local IMPULSOS = {{11.2, 0.4}, {34.25, 0.35}, {42.6, 0.8}, {43.35, 0.8}, {44.05, 1.2}, {44.92, 1.0}}
local function aleteo(t)
	local a = 0
	for _, im in ipairs(IMPULSOS) do
		local x = t - im[1]
		if x > 0 and x < 2.5 then a = a + im[2] * math.exp(-x * 3.2) * math.sin(x * 13 + 0.3) end
	end
	if t >= 44.05 and t < 44.9 then a = a + 0.9 end
	return math.clamp(a, -1.2, 1.2)
end
local function ropa(cfs, t, extra)
	local Mx = A.Max
	local a = aleteo(t) + (extra or 0)
	for _, nm in ipairs({"Faldon", "FaldonBorde"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] if c then
				local lado = (c:ToObjectSpace(cfs[Mx.root]).Position.X > 0) and -1 or 1
				local th = rad(10 + 30 * math.abs(a)) * lado * math.min(1, math.abs(a) * 3)
				local h = (nm == "Faldon") and p.Size.Y / 2 or (0.9 / 2 + 0.47)
				cfs[p] = c * CF(0, h, 0) * CFrame.Angles(rad(-14 * a), 0, th) * CF(0, -h, 0)
			end
		end
	end
	for _, nm in ipairs({"BufandaPunta", "Fleco0", "Fleco1", "Fleco2", "Fleco3"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] local b = Mx.por["BufandaPunta"] and Mx.por["BufandaPunta"][1]
			if c and b and cfs[b] and (c.Position - cfs[b].Position).Magnitude < 1.2 then
				local piv = cfs[b] * CF(0, b.Size.Y / 2, 0)
				local rot = CFrame.Angles(rad(-35 * math.abs(a)), 0, rad(25 * a))
				cfs[p] = piv * rot * piv:ToObjectSpace(c)
			end
		end
	end
end

-- ================= props =================
local ESCAPE = {V(10.8, 7.0, 14.2), V(6.2, 7.15, 16.4), V(10.0, 6.8, 18.6), V(7.2, 6.4, 15.6), V(8.2, 4.1, 18.4)}
local function catmull(pts, k)
	local n = #pts - 1
	local x = math.clamp(k, 0, 0.9999) * n
	local i = math.floor(x) + 1 local f = x - (i - 1)
	local p0, p1, p2, p3 = pts[math.max(1, i - 1)], pts[i], pts[i + 1], pts[math.min(#pts, i + 2)]
	return 0.5 * ((2 * p1) + (-p0 + p2) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (-p0 + 3 * p1 - 3 * p2 + p3) * f * f * f)
end
local function radioGlobo(t)
	local r = 0.3 + 0.6 * math.clamp((t - 7.75) / 22.0, 0, 1)
	if t < 29.8 then r = r + 0.05 * soplo(t) end
	return r
end
-- balón: botes que decaen desde 12.0
local BOTES = {}
do
	local tt, h = 12.0, 3.4
	while h > 0.05 and tt < 20 do local d = 2 * math.sqrt(2 * h / 30) table.insert(BOTES, {tt, d, h}) tt = tt + d h = h * 0.62 end
end
local function balon(t)
	local y, x = 0, -6 + 0.25 * math.max(0, t - 12)
	for _, b in ipairs(BOTES) do if t >= b[1] and t < b[1] + b[2] then local s = (t - b[1]) / b[2] y = 4 * b[3] * s * (1 - s) end end
	return W(x, 0.56 + y, -13.5)
end

-- ================= aplicar =================
function E.aplicar(t)
	-- MAX
	local rM, cM, exM = fMax(t)
	local Mx = A.Max
	ropa(cM, t, 0)
	if exM.oculto then Mx.poner(nil) else Mx.poner(cM) end
	-- LEO
	local rL, cL, exL = fLeo(t)
	A.Leo.poner(cL)
	-- VECINOS
	local cV = {}
	for _, n in ipairs(VEC) do
		local r, c, ex = fVec(n, t)
		cV[n] = c
		A[n].poner(c)
		if n == "V1" then
			if c and ex and ex.regalo then
				local rcf = cal.REGALO_POS:Lerp(cal.ESCONDE_POS, ex.regalo)
				P.regalo:PivotTo(r * rcf)
			else P.regalo:PivotTo(FUERA) end
		end
	end
	-- PUERTA de Max (bisagra en z = 5.4, abre hacia afuera)
	local ap = rad(-100 * u(t, 9.9, 10.4))
	local piv = CF(P.bisagra.X, P.puertaCF.Position.Y, P.bisagra.Z)
	P.puerta.CFrame = piv * CFrame.Angles(0, ap, 0) * piv:ToObjectSpace(P.puertaCF)
	local pomo = SET.CasaMax:FindFirstChild("Pomo")
	if pomo then pomo.CFrame = P.puerta.CFrame * CF(0.18, -0.2, -1.8) end
	-- PORTÓN de la cochera (enrollable)
	local g = 6.9 * (1 - (1 - u(t, 29.8, 30.4)) ^ 2) * ((t >= 29.8) and 1 or 0)
	for i, s in ipairs(P.slats) do
		local y = s:GetAttribute("Y0") + g
		if y + 0.49 > O.Y + 7.25 then s.CFrame = FUERA else s.CFrame = CF(W(8.5, 0, 9.3).X, y, W(8.5, 0, 9.3).Z) end
	end
	local ym = P.manijaY0 + g
	P.manija.CFrame = (ym + 0.11 > O.Y + 7.25) and FUERA or CF(W(8.5, 0, 9.12).X, ym, W(8.5, 0, 9.12).Z)
	P.rendija.Transparency = (g > 0.25) and 1 or 0
	-- BALÓN
	if t >= 11.0 and t < 17.6 then
		local bp = balon(t)
		local rot = CFrame.Angles(0, 0, -(bp.X - W(-6, 0, 0).X) / 0.5)
		P.balon.CFrame = CF(bp) * rot
	else P.balon.CFrame = CF(W(-6, 0.56, -13.5)) end
	for q, r in pairs(P.balonRel) do q.CFrame = P.balon.CFrame * r end
	-- SOMBRA del callejón (17.4-21.65): sube y baja con cada soplido; se va
	local vis = t >= 17.3 and t < 21.65
	local s = soplo(t)
	local base = CF(W(3.975, 0, 15.6))
	local rg = radioGlobo(t)
	for _, q in ipairs(P.sombra:GetChildren()) do
		if vis then
			local y, z = q:GetAttribute("Y"), q:GetAttribute("Z")
			local dy = -0.45 * s
			if q.Name == "Globo" then q.Size = V(0.02, rg * 3.0, rg * 3.0) z = -1.0 - rg * 1.4 y = 7.3 end
			if q.Name:find("Brazo") then dy = dy + 0 end
			q.CFrame = base * CF(0, (y + dy) * 1.0, z)
		else q.CFrame = FUERA end
	end
	-- GLOBO de Leo
	if exL.globo == "mano" then
		local cab = cL[A.Leo.m.Head]
		local r = rg
		P.globo.Size = V(r * 2, r * 2.3, r * 2)
		P.globo.CFrame = cab * CF(0, -0.35, -0.75 - r * 1.05) * CFrame.Angles(rad(90), 0, 0)
		P._globoSale = P.globo.Position
	elseif exL.globo == "vuela" then
		local k = lin(t, 30.9, 32.6)
		local pts = {P._globoSale or W(8.5, 5.4, 11.5)}
		for _, q in ipairs(ESCAPE) do table.insert(pts, W(q.X, q.Y, q.Z)) end
		local pos = catmull(pts, k)
		local r = 0.9 * (1 - 0.55 * k)
		P.globo.Size = V(r * 2, r * 2.3, r * 2)
		P.globo.CFrame = CF(pos) * CFrame.Angles(math.sin(t * 23) * 0.8, t * 9, math.cos(t * 19) * 0.8)
	else
		P.globo.CFrame = CF(W(8.2, 3.9, 18.4)) P.globo.Size = V(0.8, 0.92, 0.8)
	end
	-- PANCARTA: cae desenrollándose (35.25-35.6) con rebote
	local k = u(t, 35.25, 35.6)
	if t > 35.6 then k = 1 + 0.07 * math.exp(-(t - 35.6) * 5) * math.sin((t - 35.6) * 22) end
	local hpan = 1.9 * math.max(k, 0.02)
	P.pancarta.Size = V(15.4, hpan, 0.1)
	P.pancarta.CFrame = CF(W(21.5, 8.72 - hpan / 2, 9.45))
	P.pancarta.Transparency = (t < 35.25) and 1 or 0
	local tx = P.pancarta:FindFirstChild("Texto") if tx then tx.Enabled = t >= 35.25 end
	-- GLOBOS del suelo (fiesta): aparecen desde el baile
	for _, x in ipairs(P.globosFiesta) do x[1].CFrame = (t >= 41.2) and x[2] or FUERA end
	-- PULGAR
	if exM.pulgar then
		local h = cM[Mx.m.RightHand]
		P.pulgar.CFrame = CF(h.Position + V(0, 0.38, 0)) * (h - h.Position):Lerp(CF(), 0.6)
	else P.pulgar.CFrame = FUERA end
	-- LUCES de cara
	local calido = t >= 34.8
	for n, q in pairs(P.caraLuz) do
		local c = (n == "Max") and cM or ((n == "Leo") and cL or cV[n])
		if c and c[A[n].m.Head] and not (n == "Max" and exM.oculto) then
			local cab = c[A[n].m.Head]
			q.CFrame = cab * CF(0.4, -0.3, -2.4)
			local l = q.Luz
			if calido or (n == "Leo" and t >= 29.8) then l.Color = C3(255, 200, 150) l.Brightness = (n == "Max" or n == "Leo") and 0.45 or 0.25
			else l.Color = C3(160, 182, 255) l.Brightness = (n == "Max") and ((t < 9.7) and 1.8 or 0.75) or 0.4 end
			l.Range = 7.5
		else q.CFrame = FUERA end
	end
	E._cM, E._cL = cM, cL
	return cM, cL, cV
end

-- ================= caras =================
E.caras = {
	{0, "Max", "preocupado"}, {3.5, "Max", "normal"}, {7.95, "Max", "sospecha"}, {10.4, "Max", "decidido"}, {15.2, "Max", "sospecha"},
	{24.7, "Max", "feliz"}, {26.6, "Max", "decidido"}, {28.3, "Max", "preocupado"}, {29.9, "Max", "sorpresa"}, {37.6, "Max", "decidido"},
	{39.7, "Max", "feliz"}, {47.3, "Max", "sorpresa"}, {48.5, "Max", "feliz"},
	{0, "Leo", "decidido"}, {29.95, "Leo", "sorpresa"}, {31.0, "Leo", "preocupado"}, {34.2, "Leo", "feliz"}, {39.55, "Leo", "sospecha"},
	{41.2, "Leo", "feliz"}, {47.6, "Leo", "sorpresa"}, {48.6, "Leo", "preocupado"},
	{0, "V1", "feliz"}, {4.8, "V1", "sospecha"}, {6.6, "V1", "feliz"}, {0, "V2", "feliz"}, {0, "V3", "normal"}, {0, "V4", "feliz"}, {0, "V5", "feliz"},
	{34.8, "V1", "sorpresa"}, {34.8, "V2", "sorpresa"}, {34.8, "V3", "sorpresa"}, {34.8, "V4", "sorpresa"}, {34.8, "V5", "sorpresa"},
	{36.0, "V1", "feliz"}, {36.0, "V2", "feliz"}, {36.0, "V3", "feliz"}, {36.0, "V4", "feliz"}, {36.0, "V5", "feliz"},
	{47.9, "V2", "sorpresa"}, {47.9, "V4", "sorpresa"}, {48.6, "V2", "feliz"}, {48.6, "V4", "feliz"},
}
local function R_(m) local p = m:FindFirstChild("CaraPlano") return p and p.Cara.R end
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
	for n, a in pairs(A) do
		local R = R_(a.m)
		if R then
			local k, habla = boca(n, t)
			if n == "Leo" and t >= 48.6 then
				for _, h in ipairs(JADEO) do if t >= h and t < h + 0.5 then k = 0.5 + 0.4 * math.sin(math.pi * (t - h) / 0.5) habla = true end end
			end
			if n == "Leo" and t < 30.6 then k = 0.15 habla = true end -- labios en el globo
			if habla then
				R.Boca.Tapa.Visible = k < 0.15
				R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
				R.Boca.Rotation = 0
				a._hablo = true
			elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "normal") end
			if n == "Leo" then
				local rub = (t >= 29.8 and t < 35.0) and 0.25 or ((t >= 48.4) and 0.5 or 1)
				for _, f in ipairs(R:GetChildren()) do if f.Name == "Rubor" then f.BackgroundTransparency = rub end end
			end
		end
	end
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if n == "Leo" and t >= 29.8 and t < 30.6 then on = false end -- ojos muy abiertos
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación =================
local L = game:GetService("Lighting")
local cc
local function setNeon(folder, on, colOn, colOff)
	for _, q in ipairs(folder:GetDescendants()) do
		if q:IsA("BasePart") and q.Name == "Bombillo" then
			if not q:GetAttribute("C") then q:SetAttribute("C", q.Color) end
			q.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
			q.Color = on and q:GetAttribute("C") or C3(56, 56, 60)
		end
	end
end
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Fiesta") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Fiesta" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	local fiesta = t >= 34.8
	L.ClockTime = 0.4 L.GeographicLatitude = 20
	if E._sun then E._sun.Enabled = false end
	if E._sky then pcall(function() E._sky.MoonAngularSize = 14 E._sky.StarCount = 3000 end) end
	if not fiesta then
		L.Brightness = 1.0 L.Ambient = C3(22, 26, 42) L.OutdoorAmbient = C3(40, 48, 78)
		L.ExposureCompensation = 0.6 L.EnvironmentDiffuseScale = 0.25 L.EnvironmentSpecularScale = 0.4
		cc.Saturation = -0.2 cc.Contrast = 0.22 cc.Brightness = 0 cc.TintColor = C3(200, 214, 255)
		if E._bloom then E._bloom.Intensity = 0.9 E._bloom.Threshold = 1.15 E._bloom.Size = 28 end
		if E._atm then E._atm.Density = 0.3 E._atm.Offset = 0 E._atm.Color = C3(60, 70, 104) E._atm.Decay = C3(36, 42, 66) E._atm.Glare = 0 E._atm.Haze = 1.1 end
	else
		L.Brightness = 1.1 L.Ambient = C3(52, 44, 52) L.OutdoorAmbient = C3(76, 68, 84)
		L.ExposureCompensation = -0.15 L.EnvironmentDiffuseScale = 0.3 L.EnvironmentSpecularScale = 0.5
		cc.Saturation = 0.14 cc.Contrast = 0.18 cc.Brightness = 0.02 cc.TintColor = C3(255, 236, 216)
		if E._bloom then E._bloom.Intensity = 0.75 E._bloom.Threshold = 1.15 E._bloom.Size = 28 end
		if E._atm then E._atm.Density = 0.26 E._atm.Color = C3(110, 84, 80) E._atm.Decay = C3(60, 46, 50) E._atm.Haze = 0.9 E._atm.Glare = 0 end
	end
	local LU = SET.Luces
	LU.LunaVentana.Luz.Enabled = t < 9.75 LU.LunaVentana.Luz.Brightness = 4.5 LU.LunaVentana.Luz.Range = 18
	-- reflector de la cancha (viejo: parpadea)
	local fl = 1
	if t >= 12.4 and t < 17.4 then local z = math.sin(t * 37) + math.sin(t * 13.7) if z > 1.55 then fl = 0.35 end end
	LU.Reflector.Luz.Brightness = 2.4 * fl
	LU.Reflector.Color = (fl < 1) and C3(90, 100, 130) or C3(200, 215, 255)
	-- rendija de la cochera
	LU.LuzRendija.Luz.Enabled = t < 30.1
	-- garaje por dentro
	local abierto = t >= 29.8
	local LG = SET.Garaje.LucesGaraje
	setNeon(LG, abierto)
	LG.FocoGaraje.Luz.Enabled = abierto LG.Relleno.Luz2.Enabled = abierto
	LG.FocoGaraje.Luz.Brightness = 1.3 LG.Relleno.Luz2.Brightness = 0.5
	LG.FocoGaraje.Material = abierto and Enum.Material.Neon or Enum.Material.SmoothPlastic
	-- fiesta
	setNeon(SET.Fiesta.Guirnaldas, fiesta)
	for _, q in ipairs(SET.Fiesta.LucesFiesta:GetChildren()) do
		local l = q:FindFirstChild("Luz")
		if l then l.Brightness = fiesta and ((q.Position.Y > O.Y + 8) and 1.0 or ((q.Position.Z < O.Z + 3) and 0.7 or 1.1)) or 0 end
		if q.Name == "FarolPuerta" then q.Color = fiesta and C3(255, 200, 120) or C3(90, 60, 30) end
	end
	for _, g in ipairs(SET.CasaLeo.VentanasFiesta:GetChildren()) do
		if g.Name == "VentanaFiesta" then g.Color = fiesta and C3(255, 196, 120) or C3(96, 58, 32) end
	end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Edificios, SET.CasaMax, SET.Garaje, SET.CasaLeo, SET.Cancha, SET.Callejon, SET.Calle, SET.Fiesta, SET.Globos}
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
	for t = 0, total or E.TOTAL, paso do
		E.aplicar(t)
		for _, x in ipairs(lista) do x.q.CFrame = x.p.CFrame end
		for _, x in ipairs(lista) do
			if x.p.Position.Y > O.Y - 50 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.SetFiesta.", ""), t) end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					if m and m ~= x.n and x.n < m then nota(x.q.Name .. " x " .. q.Name, t) end
				end
				local bajo = 1e9 for _, c in ipairs(esquinas(x.p.CFrame, x.p.Size)) do bajo = math.min(bajo, c.Y) end
				if bajo < piso(x.p.Position.X, x.p.Position.Z) - 0.12 then nota(x.q.Name .. " bajo el piso", t) end
			end
		end
	end
	sondas:Destroy()
	local out = {}
	for _, x in ipairs(lista2) do table.insert(out, string.format("%04.1f-%04.1f %s", x[2][1], x[2][2], x[1])) end
	table.sort(out)
	return out
end

-- ================= miniatura (poses propias, no son cuadros del video) =================
-- 1: Max solo en la ventana, en azul.  2: la casa de la fiesta encendida con los vecinos celebrando.
function E.miniatura(n)
	if n == 2 then
		E.aplicar(36.2) E.luz(36.2)
		local Mx = A.Max Mx.poner(nil)
		return CFrame.lookAt(W(20.5, 4.6, -3.0), W(21.5, 6.2, 10.5))
	end
	E.aplicar(2.6) E.luz(2.6)
	local Mx = A.Max
	local root, c = plantar(Mx, MW, V(1, 0, -0.08), suma(cal.VENTANA, {Neck = vv(10, 0)}))
	ropa(c, 0, 0) Mx.poner(c)
	pcall(Caras.poner, Mx.m, "preocupado")
	local cab = c[Mx.m.Head].Position
	return CFrame.lookAt(cab + V(4.2, -0.5, 1.1), cab + V(0, -0.45, 0))
end
return E
