-- Escena del short "La ciudad donde todos se derriten" (ModuleScript ReplicatedStorage/ShortDER/Escena)
-- Motor cinemático (piezas ancladas, sin física) en CiudadMax. Coordenadas absolutas de la ciudad.
-- E.preparar(destino), E.aplicar(t), E.luz(t), E.ponerCaras(t), E.parpadear(t), E.revisar(paso, total), E.miniatura()
local E = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(0, 0, 0)
local function W(x, y, z) return V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 65.0
local Caras = require(script.Parent:WaitForChild("Caras"))

local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function lin(s, a, b) return math.clamp((s - a) / (b - a), 0, 1) end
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

-- ================= tiempos de las líneas =================
local L = {[1] = 0.30, [2] = 3.60, [3] = 7.45, [4] = 11.55, [5] = 13.95, [6] = 16.50, [7] = 19.45, [8] = 22.85, [9] = 26.05, [10] = 29.35,
	[11] = 33.15, [12] = 36.20, [13] = 38.50, [14] = 41.80, [15] = 46.70, [16] = 50.00, [17] = 52.80, [18] = 54.60, [19] = 56.70, [20] = 59.30, [21] = 60.95, [22] = 62.80}
E.L = L
local HABLA = {
	Max = {{50.0, 50.8}, {54.6, 56.46}, {59.3, 60.65}, {60.95, 62.56}, {62.8, 64.31}, {0.3, 3.35}},
	Leo = {{52.8, 54.42}},
	Salvavidas = {{56.7, 59.11}},
}
local function habla(n, t) for _, r in ipairs(HABLA[n] or {}) do if t >= r[1] and t < r[2] then return true end end return false end

-- escenas (bloques de tiempo)
local S1a, S1b = {0, 11.4}, {19.3, 25.95}
local S2, S3, S4, S5 = {11.4, 13.85}, {13.85, 16.4}, {16.4, 19.3}, {25.95, 65.1}
local function en(t, s) return t >= s[1] and t < s[2] end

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
	end
	R.por = {}
	for _, p in ipairs(R.partes) do R.por[p.Name] = R.por[p.Name] or {} table.insert(R.por[p.Name], p) end
	R.restC, R.restR = {}, {}
	for _, p in ipairs(R.partes) do R.restC[p] = p.Color R.restR[p] = p.Reflectance end
	R._k, R._w = -1, -1
	return R
end
local function minY(R, cfs, nombres)
	local mn = 1e9
	for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	return mn
end
local PIES = {"Suela", "V_Pie", "Sandalia"}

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
local GUN_IDLE = {RightShoulder = vv(30, 0, -6), RightElbow = vv(55)}
local PULGAR = {RightShoulder = vv(75, 0, -18), RightElbow = vv(95)}
local MANOS_VACIAS = {LeftShoulder = vv(55, 0, -38), RightShoulder = vv(55, 0, 38), LeftElbow = vv(25), RightElbow = vv(25)}
local CRUZA = {LeftShoulder = vv(50, 0, 22), RightShoulder = vv(50, 0, -22), LeftElbow = vv(105), RightElbow = vv(105)}
local MIRA_MANO = {RightShoulder = vv(85, 0, 12), RightElbow = vv(70), Neck = vv(-14)}
local BOMBA = {LeftHip = vv(95), RightHip = vv(95), LeftKnee = vv(-120), RightKnee = vv(-120), LeftShoulder = vv(60, 0, 20), RightShoulder = vv(60, 0, -20), LeftElbow = vv(110), RightElbow = vv(110), Neck = vv(10)}
local DERRITE = {Waist = vv(-22), Neck = vv(-18), LeftShoulder = vv(-5, 0, 6), RightShoulder = vv(-5, 0, -6), LeftKnee = vv(-25), RightKnee = vv(-25), LeftHip = vv(18), RightHip = vv(18)}
local SALTA = {LeftShoulder = vv(160, 0, -20), RightShoulder = vv(160, 0, 20), LeftElbow = vv(15), RightElbow = vv(15), LeftKnee = vv(-50), RightKnee = vv(-50), LeftHip = vv(30), RightHip = vv(30)}
local SILBA = {LeftShoulder = vv(95, 0, 50), LeftElbow = vv(130), RightShoulder = vv(90, 0, -35), RightElbow = vv(5)}
local NADA = {LeftShoulder = vv(70, 0, -60), RightShoulder = vv(70, 0, 60), LeftElbow = vv(30), RightElbow = vv(30)}
local SOSTIENE = {RightShoulder = vv(60, 0, -10), RightElbow = vv(50)}

-- ================= estado =================
local A, cal = {}, {}
E.A, E.cal = A, cal
E.focos = {}
local NOMBRES = {"Max", "Leo", "Profesora", "Policia", "Heladero", "Salvavidas"}
for i = 1, 12 do table.insert(NOMBRES, "Vecino" .. i) end
E.NOMBRES = NOMBRES
local CON_PISTOLA = {Leo = true, Profesora = true, Policia = true, Vecino4 = true, Vecino9 = true, Vecino1 = true, Vecino2 = true, Vecino3 = true,
	Vecino5 = true, Vecino10 = true, Vecino11 = true, Vecino6 = true}

-- ================= marcas =================
-- S1: vereda frente a las casas (piso 0.6), la calle queda hacia -Z
local Y1 = 0.6
local MX1, D_MX1 = W(-72, 0, 22.4), V(0.25, 0, -1).Unit
local LE1, D_LE1 = W(-66.6, 0, 22.2), V(-0.6, 0, -0.8).Unit
local VA, VB = W(-59.5, 0, 22.4), W(-54.2, 0, 22.9)
local D_VA, D_VB = V(0.65, 0, -1).Unit, V(-0.65, 0, -1).Unit
-- S2 aula (piso 0.3)
local PROF, D_PROF = W(-126.5, 0, -77.2), V(0, 0, 1)
local AL = {W(-137.6, 0, -63.7), W(-126.4, 0, -63.7), W(-115.3, 0, -63.7)}
-- S3 vereda frente a la comisaría (0.6)
local POLI, D_POLI = W(120.5, 0, -20.3), V(-0.7, 0, 0.75).Unit
local V3P = W(115.0, 0, -18.4)
-- S4 kiosco de helados (0.3)
local HEL, D_HEL = W(-23.7, 0, -206.5), V(0.15, 0, -1).Unit
local CLI = W(-23.4, 0, -212.0)
-- S5 parque del lago (pasto 0, senda 0.2, muelle 0.7)
local MXP0 = W(67.5, 0, -106)          -- Max en la senda
local LEP0 = W(67.6, 0, -111.0)        -- Leo en la senda
local MXM = W(68.0, 0, -116.5)         -- Max frente al muelle (se derrite aquí)
local LEM, D_LEM = W(88.6, 0, -119.0), V(0.45, 0, -1).Unit   -- Leo en la plataforma del muelle
local SALP, D_SALP = W(93.5, 0, -136.5), V(0.15, 0, 1).Unit
local AGUA = W(99.0, 0, -116.6)        -- donde cae Max
local YW = 0.35
local CROWD = {Vecino1 = W(116, 0, -97), Vecino2 = W(122, 0, -97.5), Vecino3 = W(128, 0, -97), Vecino5 = W(134, 0, -97.4), Vecino10 = W(119, 0, -92.4), Vecino11 = W(131, 0, -92.2), Vecino6 = W(125, 0, -92.0)}
E.marcas = {MX1 = MX1, LE1 = LE1, VA = VA, VB = VB, PROF = PROF, POLI = POLI, HEL = HEL, MXM = MXM, LEM = LEM, SALP = SALP, AGUA = AGUA}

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
-- apunta el brazo derecho (y la pistola) hacia obj: la mano mira con su -Y
local function apuntar(R, rootCF, base, obj)
	local mano = R.m:FindFirstChild("RightHand")
	local best, bp = 1e9, {90, 0}
	local function prueba(x, z)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a.RightShoulder = vv(x, 0, z) a.RightElbow = vv(0)
		local c = R.fk(rootCF, a)
		local h = c[mano]
		local d = 1 - (-h.UpVector):Dot((obj - h.Position).Unit)
		if d < best then best = d bp = {x, z} end
	end
	for x = 0, 180, 10 do for z = -80, 80, 10 do prueba(x, z) end end
	local b0 = bp
	for x = b0[1] - 9, b0[1] + 9, 3 do for z = b0[2] - 9, b0[2] + 9, 3 do prueba(x, z) end end
	return {RightShoulder = vv(bp[1], 0, bp[2]), RightElbow = vv(0)}
end

-- ================= plantar / andar =================
local function plantar(R, p, d, ang, fy, nombres)
	local f = fy or 0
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

-- ================= derretirse / mojado =================
local function aspecto(R, k, w)
	k = math.floor(k * 40 + 0.5) / 40 w = math.floor(w * 20 + 0.5) / 20
	if R._k == k and R._w == w then return end
	R._k, R._w = k, w
	for _, p in ipairs(R.partes) do
		local c = R.restC[p]
		local brillo = c:Lerp(Color3.new(math.min(1, c.R * 1.25 + 0.06), math.min(1, c.G * 1.2 + 0.05), math.min(1, c.B * 1.15 + 0.05)), k * 0.7)
		p.Color = brillo:Lerp(Color3.new(c.R * 0.8, c.G * 0.82, c.B * 0.9), w * 0.6)
		p.Reflectance = math.min(0.5, R.restR[p] + 0.18 * k + 0.25 * w)
	end
end

-- ================= utilería creada por código =================
local PROPS
local function parte(n, s, col, mat, tr, forma)
	local p = Instance.new("Part") p.Name = n p.Size = s p.Color = col p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = tr or 0 p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = false p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	if forma then p.Shape = forma end
	p.CFrame = FUERA p.Parent = PROPS
	return p
end
local AGUAC = C3(120, 200, 255)
local PIST = {}
local function crearPistola(n, col)
	local g = {}
	g.cuerpo = parte("PistolaCuerpo", V(0.42, 0.5, 1.35), col)
	g.tanque = parte("PistolaTanque", V(0.7, 0.55, 0.55), C3(110, 190, 255), Enum.Material.Glass, 0.35, Enum.PartType.Cylinder)
	g.boca = parte("PistolaBoca", V(0.5, 0.22, 0.22), C3(255, 150, 40), nil, 0, Enum.PartType.Cylinder)
	g.mango = parte("PistolaMango", V(0.34, 0.75, 0.42), C3(255, 210, 60))
	PIST[n] = g
end
local function ponerPistola(n, mano)
	local g = PIST[n] if not g then return end
	if not mano then for _, p in pairs(g) do p.CFrame = FUERA end return end
	local base = mano * CF(0, -0.32, 0) * CFrame.Angles(rad(-90), 0, 0)
	g.mango.CFrame = base * CF(0, -0.12, 0.25)
	g.cuerpo.CFrame = base * CF(0, 0.28, -0.25)
	g.tanque.CFrame = base * CF(0, 0.72, -0.15) * CFrame.Angles(0, rad(90), 0)
	g.boca.CFrame = base * CF(0, 0.28, -1.1) * CFrame.Angles(0, rad(90), 0)
	return (base * CF(0, 0.28, -1.32)).Position
end
-- chorros: segmentos de cilindro en arco
local NSEG = 9
local CHORROS = {}
local function crearChorro()
	local c = {seg = {}, gotas = {}}
	for i = 1, NSEG do c.seg[i] = parte("Chorro", V(1, 0.26, 0.26), AGUAC, Enum.Material.Neon, 0.35, Enum.PartType.Cylinder) end
	for i = 1, 6 do c.gotas[i] = parte("Gota", V(0.28, 0.28, 0.28), AGUAC, Enum.Material.Glass, 0.2, Enum.PartType.Ball) end
	return c
end
local function dibujarChorro(c, a, b, t, t0, t1, alto, gros)
	if not a or t < t0 or t > t1 + 0.35 then for _, p in ipairs(c.seg) do p.CFrame = FUERA end for _, p in ipairs(c.gotas) do p.CFrame = FUERA end return end
	local cab = math.clamp((t - t0) / 0.22, 0, 1)
	local col = math.clamp((t - t1) / 0.3, 0, 1)
	alto = alto or 0.6
	local function pt(s) return a:Lerp(b, s) + V(0, alto * 4 * s * (1 - s), 0) end
	local d = gros or 0.26
	for i = 1, NSEG do
		local s0 = (i - 1) / NSEG local s1 = i / NSEG
		local x0, x1 = math.max(s0, col), math.min(s1, cab)
		local p = c.seg[i]
		if x1 <= x0 + 1e-3 then p.CFrame = FUERA else
			local p0, p1 = pt(x0), pt(x1)
			local len = (p1 - p0).Magnitude
			p.Size = V(len + 0.06, d, d)
			p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1) * CFrame.Angles(0, rad(90), 0)
		end
	end
	for i, g in ipairs(c.gotas) do
		if cab >= 1 and t < t1 + 0.2 then
			local f = ((t * 3 + hash(i) ) % 1)
			local dir = V(hash(i * 3) - 0.5, 0, hash(i * 7) - 0.5) * 2.4
			g.CFrame = CF(b + dir * f + V(0, 1.6 * f - 3.5 * f * f, 0))
		else g.CFrame = FUERA end
	end
end
-- gotas que caen de un cuerpo (sudor / derretirse)
local GOTEO = {}
local function crearGoteo(n, cant)
	local g = {}
	for i = 1, cant do g[i] = parte("Goteo", V(0.22, 0.32, 0.22), C3(150, 215, 255), Enum.Material.Glass, 0.15, Enum.PartType.Ball) end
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
				p.CFrame = CF(o + V(0, -9 * f * f, 0))
			else p.CFrame = FUERA end
		end
	end
end
-- charco bajo un actor
local CHARCO = {}
local function crearCharco(n, col)
	CHARCO[n] = parte("Charco", V(0.06, 1, 1), col, Enum.Material.Glass, 0.15, Enum.PartType.Cylinder)
end
local function charco(n, pos, y, r)
	local p = CHARCO[n] if not p then return end
	if not pos or r <= 0.05 then p.CFrame = FUERA return end
	p.Size = V(0.06, r * 2, r * 2)
	p.CFrame = CF(pos.X, y + 0.04, pos.Z) * CFrame.Angles(0, 0, rad(90))
end
-- helado
local HELADO = {}
-- salpicadura de la bombita
local SPL = {col = {}, anillo = {}, gotas = {}, ola = {}}
-- reaparición
local RESP = {}
-- cartel
local CARTEL

local function crearProps(destino)
	local old = destino:FindFirstChild("PropsDER") if old then old:Destroy() end
	PROPS = Instance.new("Folder") PROPS.Name = "PropsDER" PROPS.Parent = destino
	local colores = {C3(240, 80, 120), C3(60, 170, 240), C3(120, 220, 90), C3(250, 170, 40), C3(170, 100, 240), C3(240, 220, 70)}
	local i = 0
	for _, n in ipairs(NOMBRES) do if CON_PISTOLA[n] then i = i + 1 crearPistola(n, colores[(i - 1) % #colores + 1]) end end
	for k = 1, 8 do CHORROS[k] = crearChorro() end
	for _, n in ipairs({"Max", "Leo", "Vecino4", "Vecino3", "Vecino12"}) do crearGoteo(n, 10) end
	crearCharco("Max", C3(130, 195, 235)) crearCharco("Leo", C3(130, 195, 235)) crearCharco("Vecino4", C3(130, 195, 235))
	-- helado: cono + 2 bolas
	HELADO.cono = parte("Cono", V(1.0, 0.42, 0.42), C3(220, 165, 95), Enum.Material.SmoothPlastic, 0, Enum.PartType.Cylinder)
	HELADO.b1 = parte("Bola1", V(0.85, 0.85, 0.85), C3(250, 170, 200), nil, 0, Enum.PartType.Ball)
	HELADO.b2 = parte("Bola2", V(0.75, 0.75, 0.75), C3(250, 245, 225), nil, 0, Enum.PartType.Ball)
	HELADO.gotas = {}
	for k = 1, 6 do HELADO.gotas[k] = parte("GotaHelado", V(0.2, 0.3, 0.2), C3(250, 190, 210), nil, 0, Enum.PartType.Ball) end
	HELADO.charco = parte("CharcoHelado", V(0.05, 1, 1), C3(250, 190, 210), nil, 0, Enum.PartType.Cylinder)
	-- salpicadura
	for k = 1, 4 do SPL.col[k] = parte("Columna", V(1, 1, 1), C3(200, 235, 255), Enum.Material.Glass, 0.25, Enum.PartType.Cylinder) end
	for k = 1, 18 do SPL.anillo[k] = parte("Anillo", V(1.2, 1.2, 1.2), C3(225, 245, 255), Enum.Material.Glass, 0.2, Enum.PartType.Ball) end
	for k = 1, 46 do SPL.gotas[k] = parte("Salpica", V(0.5, 0.5, 0.5), C3(200, 235, 255), Enum.Material.Glass, 0.15, Enum.PartType.Ball) end
	for k = 1, 30 do SPL.ola[k] = parte("Ola", V(1.6, 1.6, 1.6), C3(170, 220, 250), Enum.Material.Glass, 0.25, Enum.PartType.Ball) end
	-- reaparición
	for k = 1, 14 do RESP[k] = parte("Aro", V(0.5, 0.5, 0.5), C3(90, 255, 160), Enum.Material.Neon, 0, Enum.PartType.Ball) end
	RESP.haz = parte("Haz", V(14, 3.2, 3.2), C3(140, 255, 190), Enum.Material.Neon, 0.5, Enum.PartType.Cylinder)
	-- cartel PROHIBIDO HACER BOMBITA (en el pasto sur del lago)
	CARTEL = Instance.new("Folder") CARTEL.Name = "Cartel" CARTEL.Parent = PROPS
	local function pc(n, s, cf, col, mat)
		local p = Instance.new("Part") p.Name = n p.Size = s p.CFrame = cf p.Color = col p.Material = mat or Enum.Material.Wood
		p.Anchored = true p.CanCollide = false p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth p.Parent = CARTEL
		return p
	end
	for _, x in ipairs({87.0, 90.0}) do pc("Poste", V(0.3, 4.4, 0.3), CF(x, 2.2, -136.4), C3(110, 85, 60)) end
	local tabla = pc("Tabla", V(4.2, 2.0, 0.2), CF(88.5, 3.4, -136.2), C3(250, 245, 235), Enum.Material.SmoothPlastic)
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Back sg.CanvasSize = Vector2.new(420, 200) sg.LightInfluence = 0.4 sg.Parent = tabla
	local fr = Instance.new("Frame") fr.Size = UDim2.fromScale(1, 1) fr.BackgroundColor3 = C3(250, 245, 235) fr.BorderSizePixel = 0 fr.Parent = sg
	local t1 = Instance.new("TextLabel") t1.Size = UDim2.fromScale(1, 0.42) t1.BackgroundColor3 = C3(220, 40, 40) t1.BorderSizePixel = 0
	t1.Text = "PROHIBIDO" t1.Font = Enum.Font.FredokaOne t1.TextScaled = true t1.TextColor3 = C3(255, 255, 255) t1.Parent = fr
	local t2 = Instance.new("TextLabel") t2.Position = UDim2.fromScale(0, 0.45) t2.Size = UDim2.fromScale(1, 0.55) t2.BackgroundTransparency = 1
	t2.Text = "HACER BOMBITA" t2.Font = Enum.Font.FredokaOne t2.TextScaled = true t2.TextColor3 = C3(220, 40, 40) t2.Parent = fr
end

-- ================= sombrero de Max =================
local SOMB = {"AlaSombrero", "CopaSombrero", "Cinta", "Pliegue"}
local somRel = {}
local function prepSombrero()
	local Mx = A.Max
	local hd = Mx.m.Head
	local base = Mx.rest[hd] * CF(0, hd.Size.Y / 2, 0)
	for _, n in ipairs(SOMB) do for _, p in ipairs(Mx.por[n] or {}) do somRel[p] = base:ToObjectSpace(Mx.rest[p]) end end
end
local function sombreroEn(cfs, baseCF)
	for p, rel in pairs(somRel) do cfs[p] = baseCF and (baseCF * rel) or nil end
end

-- ================= patos del lago =================
local PATOS = {}
local function prepPatos()
	local lago = workspace:FindFirstChild("CiudadDeMax") and workspace.CiudadDeMax:FindFirstChild("Parque") and workspace.CiudadDeMax.Parque:FindFirstChild("LagoDeLosPatos")
	if not lago then return end
	local dest = {W(102.4, 0, -114.6), W(101.6, 0, -119.3), W(104.0, 0, -118.0)}
	for i = 1, 3 do
		local m = lago:FindFirstChild("lagoP_pato" .. i)
		if m then PATOS[i] = {m = m, cf0 = m:GetPivot(), dest = dest[i]} end
	end
end
local function moverPatos(t)
	if not RunS:IsRunning() then return end
	for i, p in ipairs(PATOS) do
		local base = p.cf0
		local k = u(t, 51.05 + i * 0.05, 52.0 + i * 0.05)
		local pos = base.Position
		local fin = V(p.dest.X, pos.Y, p.dest.Z)
		local cur = pos:Lerp(fin, k) + V(0, 7 * math.sin(math.pi * k) * (k > 0 and k < 1 and 1 or 0), 0)
		local giro = (k > 0 and k < 1) and CFrame.Angles(rad(360 * k), 0, 0) or CFrame.new()
		local bob = V(0, 0.08 * math.sin(t * 3 + i), 0)
		local rot = base.Rotation
		if t > 52.0 then rot = CFrame.lookAt(V(), plano(AGUA - fin)) * CFrame.Angles(0, rad(90), 0) end
		p.m:PivotTo(CF(cur + bob) * rot * giro)
	end
end

-- ================= preparar =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresDER") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresDER" F.Parent = destino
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
		local mm = m
		E.focos[n] = function() local h = mm:FindFirstChild("Head") return h and h.Position end
	end
	-- en el juego, el reparto fijo de la ciudad se esconde (solo en el cliente)
	if RunS:IsRunning() and workspace:FindFirstChild("Personajes") then workspace.Personajes.Name = "PersonajesOcultos" workspace.PersonajesOcultos.Parent = RS end
	crearProps(destino)
	prepSombrero()
	prepPatos()
	E.focos.ManoMax = function() local h = A.Max.m:FindFirstChild("RightHand") return h and h.Position end
	E.focos.ManoLeo = function() local h = A.Leo.m:FindFirstChild("RightHand") return h and h.Position end
	E.focos.Helado = function() return HELADO.b1.Position.Y > -100 and HELADO.b1.Position or HELADO.cono.Position end
	E.focos.Patos = function() return PATOS[1] and PATOS[1].m:GetPivot().Position or AGUA end
	E.focos.Agua = function() return AGUA + V(0, YW, 0) end
	E.focos.Cartel = function() return V(88.5, 3.4, -136.2) end
	E.focos.Pareja = function() return (A.Max.m.Head.Position + A.Leo.m.Head.Position) / 2 end
	E.focos.Fiesta = function() return V(124, 4, -95) end
	E.focos.Muelle = function() return V(80, 2, -116.5) end
	E.calibrar()
	print("PREPARAR listo")
end

-- ================= calibraciones =================
local function raiz(R, p, d, fy) return (plantar(R, p, d, {}, fy)) end
local function headPos(R, root, ang) return R.fk(root, ang or {})[R.m.Head].Position end
function E.calibrar()
	local Mx, Le = A.Max, A.Leo
	-- S1
	local rM = raiz(Mx, MX1, D_MX1, Y1) local rL = raiz(Le, LE1, D_LE1, Y1)
	local hM, hL = headPos(Mx, rM), headPos(Le, rL)
	cal.M1_L = cabeza(Mx, rM, {}, hL) cal.L1_M = cabeza(Le, rL, {}, hM)
	cal.M1_CAM = cabeza(Mx, rM, {}, hM + V(0, 0.2, -1) * 6)
	cal.M1_MANO = cabeza(Mx, rM, MIRA_MANO, (Mx.fk(rM, MIRA_MANO)[Mx.m.RightHand]).Position)
	cal.L1_AP = apuntar(Le, rL, {}, hM + V(0, -0.4, 0))
	local rA = raiz(A.Vecino4, VA, D_VA, Y1) local rB = raiz(A.Vecino9, VB, D_VB, Y1)
	local hA, hB = headPos(A.Vecino4, rA), headPos(A.Vecino9, rB)
	cal.B_AP = apuntar(A.Vecino9, rB, {}, hA + V(0, -0.5, 0)) cal.A_AP = apuntar(A.Vecino4, rA, {}, hB + V(0, -0.5, 0))
	-- S2
	local rP = raiz(A.Profesora, PROF, D_PROF, 0.3)
	cal.P_AP = {}
	for i, al in ipairs(AL) do cal.P_AP[i] = apuntar(A.Profesora, rP, {}, al + V(0, 5.2, 0)) end
	-- S3
	local rPo = raiz(A.Policia, POLI, D_POLI, Y1)
	cal.PO_AP = apuntar(A.Policia, rPo, {}, V3P + V(0, 5.0, 0))
	-- S5
	local rLm = raiz(Le, LEM, D_LEM, 0.7)
	cal.LM_AGUA = cabeza(Le, rLm, {}, AGUA + V(0, 1.2, 0))
	cal.LM_AP = apuntar(Le, rLm, {}, AGUA + V(0, 1.0, 0))
	local rMp = raiz(Mx, MXP0, V(1, 0, 0.2), 0.2)
	cal.MP_LEO = cabeza(Mx, rMp, {}, LEM + V(0, 5.5, 0))
	cal.MP_FIESTA = cabeza(Mx, rMp, {}, V(124, 5, -95))
	local rMm = raiz(Mx, MXM, V(1, 0, 0), 0.2)
	cal.MM_PATOS = cabeza(Mx, rMm, {}, V(108, 1, -113))
	cal.MM_CARTEL = cabeza(Mx, rMm, {}, V(88.5, 3.4, -136.2))
	local rS = raiz(A.Salvavidas, SALP, D_SALP, 0)
	cal.S_MAX = cabeza(A.Salvavidas, rS, SILBA, AGUA + V(0, 1, 0))
	print("CAL listo")
end

-- ================= helpers de escena =================
local CHO = {}   -- chorros activos este cuadro
local function chorro(i, quien, cfsMano, obj, t, t0, t1, alto)
	table.insert(CHO, {i = i, quien = quien, obj = obj, t0 = t0, t1 = t1, alto = alto})
end

-- ================= MAX =================
local MAXHAT = nil
local function fMax(t)
	local Mx = A.Max
	local ang = respirar(t, 0)
	local ex = {habla = habla("Max", t), melt = 0, drip = 0, puddle = 0, hat = nil, wet = 0}
	if en(t, S1a) or en(t, S1b) then
		-- línea 1: mira su mano que gotea
		ang = hacia(ang, suma(ang, MIRA_MANO), ven(t, 0.2, 0.6, 2.4, 2.9))
		ang = suma(ang, hacia({}, cal.M1_MANO, ven(t, 0.2, 0.6, 2.4, 2.9)))
		ang = suma(ang, hacia({}, cal.M1_CAM, ven(t, 2.4, 2.9, 3.6, 4.0)))
		if t < 3.6 then ex.drip = 0.5 + 0.5 * ven(t, 0.3, 0.8, 3.0, 3.4) end
		-- línea 7: manos vacías, orgulloso; luego brazos cruzados
		ang = hacia(ang, suma(ang, MANOS_VACIAS), ven(t, 19.6, 19.95, 21.0, 21.3))
		ang = hacia(ang, suma(ang, CRUZA), ven(t, 21.0, 21.3, 22.5, 22.9))
		ang = suma(ang, hacia({}, cal.M1_CAM, ven(t, 19.5, 19.9, 22.4, 22.8)))
		-- línea 8: mira a Leo, recibe el chorro y le da pulgar arriba
		ang = suma(ang, hacia({}, cal.M1_L, ven(t, 22.8, 23.1, 24.3, 24.6)))
		ang = hacia(ang, suma(ang, PULGAR), ven(t, 24.5, 24.8, 25.6, 25.9))
		ang = suma(ang, hacia({}, cal.M1_CAM, ven(t, 24.5, 24.8, 25.6, 25.9)))
		if t >= 23.4 and t < 24.6 then ex.wet = 0.6 end
		local root, c = plantar(Mx, MX1, D_MX1, ang, Y1)
		return root, c, ex
	elseif en(t, S5) then
		if t < 41.8 then
			-- en la senda: mira los patos/al salvavidas; en la fiesta mira a la gente; luego ve a Leo
			local p = MXP0
			ang = suma(ang, hacia({}, cal.MP_FIESTA, ven(t, 33.0, 33.4, 36.9, 37.3)))
			ang = suma(ang, hacia({}, cal.MP_LEO, u(t, 37.4, 37.8)))
			local root, c = plantar(Mx, p, V(1, 0, 0.2), ang, 0.2)
			return root, c, ex
		end
		if t < 46.0 then
			-- corre al muelle, se abanica con el sombrero y se derrite
			local p, d, cam, f = andar({MXP0, MXM}, 41.8, 42.9, t, 1.0, true)
			ang = suma(ang, cam)
			local dir = (t < 42.9) and d or V(1, 0, 0)
			local abanico = ven(t, 42.9, 43.2, 44.6, 45.0)
			ang = hacia(ang, suma(ang, {RightShoulder = vv(120 + 25 * math.sin(t * 22), 0, 15), RightElbow = vv(70)}), abanico)
			local melt = u(t, 44.0, 45.6)
			ex.melt = melt ex.puddle = u(t, 43.9, 45.2) * 2.6 ex.drip = 0.4 + 0.6 * ven(t, 42.0, 43.0, 45.3, 45.6)
			ang = hacia(ang, suma(ang, DERRITE), math.min(1, melt * 1.6))
			local root, c = plantar(Mx, p, dir, ang, 0.2)
			root = root * CF(0, -melt * 7.5, 0)
			c = Mx.fk(root, ang)
			-- sombrero: a la mano para abanicar; cae al charco
			if abanico > 0.01 and t < 44.8 then
				local mano = c[Mx.m.RightHand]
				ex.hat = mano * CF(0, -0.7, -0.2) * CFrame.Angles(rad(80), 0, 0) * CFrame.Angles(0, 0, rad(18 * math.sin(t * 22)))
			elseif t >= 44.8 then
				ex.hat = CF(MXM.X + 0.6, 0.2 + 0.1, MXM.Z + 0.3) * CFrame.Angles(0, rad(30), 0) * CF(0, -1.8 * 0, 0)
			end
			ex.pos = p
			return root, c, ex
		end
		if t < 50.2 then
			-- reaparece (46.0) y corre por el muelle (48.3-50.2)
			local apar = u(t, 46.0, 46.4)
			local mirar = suma(hacia({}, cal.MM_PATOS, ven(t, 46.9, 47.2, 47.9, 48.1)), hacia({}, cal.MM_CARTEL, ven(t, 47.9, 48.1, 48.2, 48.35)))
			ang = suma(ang, mirar)
			local pts = {MXM, W(71, 0, -116.5), W(85.5, 0, -116.5), W(90.4, 0, -116.3)}
			local p, d, cam = andar(pts, 48.35, 50.2, t, 1.0, true)
			ang = suma(ang, cam)
			local fy = (p.X > 70.6) and 0.7 or 0.2
			local root, c = plantar(Mx, p, (t < 48.35) and V(1, 0, 0) or d, ang, fy)
			if apar < 1 then root = root * CF(0, -(1 - apar) * 7.5, 0) c = Mx.fk(root, ang) end
			ex.pos = p ex.respawn = u(t, 45.85, 46.0) * (1 - u(t, 46.4, 46.9))
			return root, c, ex
		end
		if t < 51.3 then
			-- salto bomba por encima de la baranda
			local k = lin(t, 50.2, 51.05)
			local a, b = W(90.4, 0, -116.3), AGUA
			local p = a:Lerp(b, k)
			local y = 0.7 + 6.2 * 4 * k * (1 - k) - (k > 0.95 and 0 or 0)
			ang = hacia(ang, suma(ang, BOMBA), u(t, 50.2, 50.45))
			local root = mira(V(p.X, 0, p.Z), V(1, 0, -0.1)) * CF(0, Mx.alt + y - 0.6, 0) * CFrame.Angles(rad(-25 * k), 0, 0)
			if t > 51.05 then root = root * CF(0, -lin(t, 51.05, 51.25) * 7, 0) end
			return root, Mx.fk(root, ang), ex
		end
		-- en el agua: solo asoma la cabeza (sale a los 51.9)
		local sale = u(t, 51.8, 52.4)
		ang = hacia(ang, suma(ang, NADA), 1)
		ang = suma(ang, {LeftShoulder = vv(0, 0, 10 * math.sin(t * 3)), RightShoulder = vv(0, 0, -10 * math.sin(t * 3))})
		local yCab = YW - 7 + sale * 2.5 + 0.12 * math.sin(t * 2.4)
		local dirM = (t < 56.6) and dirA(AGUA, LEM) or ((t < 59.2) and dirA(AGUA, SALP) or V(-0.55, 0, 0.85).Unit)
		if t >= 59.2 then dirM = V(-1, 0, -0.35).Unit end
		local root = mira(V(AGUA.X, 0, AGUA.Z), dirM) * CF(0, Mx.alt + yCab, 0)
		return root, Mx.fk(root, ang), ex
	end
	return nil, nil, ex
end

-- ================= LEO =================
local function fLeo(t)
	local Le = A.Leo
	local ang = respirar(t, 1.3)
	local ex = {habla = habla("Leo", t), melt = 0, drip = 0, puddle = 0, gun = true, wet = 0}
	if en(t, S1a) or en(t, S1b) then
		ang = hacia(ang, suma(ang, GUN_IDLE), 1)
		ang = suma(ang, hacia({}, cal.L1_M, 0.6))
		ang = hacia(ang, suma(ang, cal.L1_AP), ven(t, 22.95, 23.2, 24.4, 24.7))
		ex.chorro = {t0 = 23.2, t1 = 24.4, obj = "MaxCabeza"}
		local root, c = plantar(Le, LE1, D_LE1, ang, Y1)
		return root, c, ex
	elseif en(t, S5) then
		if t < 33.0 then
			ang = hacia(ang, suma(ang, GUN_IDLE), 1)
			local root, c = plantar(Le, LEP0, V(1, 0, -0.1), ang, 0.2)
			return root, c, ex
		end
		local p, d, cam = andar({LEP0, W(70.2, 0, -116.5), W(86.0, 0, -116.5), LEM}, 33.0, 36.4, t, 1.0)
		ang = suma(ang, cam)
		local llegado = t >= 36.4
		local fy = (p.X > 70.6) and 0.7 or 0.2
		local dir = llegado and ((t > 51.6) and dirA(LEM, AGUA):Lerp(D_LEM, 1 - u(t, 51.6, 52.4)).Unit or D_LEM) or d
		-- se derrite: 36.6 -> 51.4 (llega a 0.42); se recupera con la ola
		local melt = 0.42 * u(t, 36.6, 51.3) * (1 - u(t, 51.45, 52.3))
		ex.melt = melt ex.drip = (t > 36.6 and t < 51.6) and (0.3 + 0.7 * melt / 0.42) or 0
		ex.puddle = melt * 4.2 * (1 - u(t, 51.45, 52.0)) + 0
		ang = hacia(ang, suma(ang, DERRITE), melt / 0.42 * 0.85)
		-- aprieta la pistola vacía (38.6-40.2): brazo al frente, sale una gotita
		if t < 51.3 then ang = hacia(ang, suma(ang, cal.LM_AP), ven(t, 38.6, 38.9, 40.3, 40.7) * 0.8 + (1 - ven(t, 38.6, 38.9, 40.3, 40.7)) * 0) end
		if t >= 51.3 then
			ang = suma(ang, hacia({}, cal.LM_AGUA, 0.35 * u(t, 51.5, 52.0)))
			ang = hacia(ang, suma(ang, cal.LM_AP), ven(t, 62.6, 62.9, 64.5, 64.9))
			ex.chorro = {t0 = 62.9, t1 = 64.4, obj = "MaxAgua"}
			ex.wet = u(t, 51.4, 51.6)
		end
		local root, c = plantar(Le, p, dir, ang, fy)
		root = root * CF(0, -melt * 2.6, 0)
		c = Le.fk(root, ang)
		ex.pos = p ex.fy = fy
		return root, c, ex
	end
	return nil, nil, ex
end

-- ================= reparto secundario =================
local function fGente(n, t)
	local R = A[n]
	local ang = respirar(t, #n * 0.7)
	local ex = {}
	if n == "Profesora" and en(t, S2) then
		ang = hacia(ang, suma(ang, GUN_IDLE), 1)
		local orden = {{11.6, 12.25}, {12.3, 12.95}, {13.0, 13.65}}
		for i, r in ipairs(orden) do
			local k = ven(t, r[1] - 0.12, r[1] + 0.08, r[2], r[2] + 0.15)
			if k > 0 then ang = hacia(ang, suma(ang, cal.P_AP[i]), k) end
			if t >= r[1] and t < r[2] + 0.1 then ex.chorro = {t0 = r[1], t1 = r[2], obj = AL[i] + V(0, 5.4, 0)} end
		end
		ex.gun = true
		local r_, c_ = plantar(R, PROF, D_PROF, ang, 0.3) return r_, c_, ex
	elseif n == "Policia" and en(t, S3) then
		ang = hacia(ang, suma(ang, GUN_IDLE), 1)
		ang = hacia(ang, suma(ang, cal.PO_AP), ven(t, 14.5, 14.75, 15.8, 16.1))
		ex.chorro = {t0 = 14.75, t1 = 15.8, obj = V3P + V(0, 5.0, 0)} ex.gun = true
		local r_, c_ = plantar(R, POLI, D_POLI, ang, Y1) return r_, c_, ex
	elseif n == "Heladero" and en(t, S4) then
		ang = hacia(ang, suma(ang, SOSTIENE), ven(t, 16.4, 16.6, 18.9, 19.3))
		local r_, c_ = plantar(R, HEL, D_HEL, ang, 0.3) return r_, c_, ex
	elseif n == "Salvavidas" and en(t, S5) and t >= 28.8 then
		local k = ven(t, 29.6, 29.9, 31.8, 32.2) + ven(t, 56.6, 56.9, 59.0, 59.4)
		ang = hacia(ang, suma(ang, SILBA), math.min(1, k))
		if t > 56 then ang = suma(ang, hacia({}, cal.S_MAX, 1)) end
		local r_, c_ = plantar(R, SALP, D_SALP, ang, 0) return r_, c_, ex
	end
	-- vecinos
	if n == "Vecino4" and (en(t, S1a) or en(t, S1b)) then
		ang = hacia(ang, suma(ang, GUN_IDLE), 1)
		local melt = 0.3 * u(t, 4.3, 7.4) * (1 - u(t, 8.0, 8.8))
		ang = hacia(ang, suma(ang, DERRITE), melt / 0.3 * 0.7)
		ang = hacia(ang, suma(ang, cal.A_AP), ven(t, 9.3, 9.5, 10.3, 10.6))
		ang = hacia(ang, suma(ang, PULGAR), ven(t, 10.5, 10.75, 11.2, 11.4) * 0 + 0)
		ang = hacia(ang, suma(ang, {LeftShoulder = vv(150, 0, -15 + 12 * math.sin(t * 10)), LeftElbow = vv(20)}), ven(t, 10.4, 10.6, 11.2, 11.4))
		ex.chorro = {t0 = 9.5, t1 = 10.3, obj = "VB"} ex.gun = true ex.melt = melt ex.drip = (t > 4.0 and t < 8.4) and 0.8 or 0 ex.puddle = melt * 5
		local root, c = plantar(R, VA, D_VA, ang, Y1)
		root = root * CF(0, -melt * 2.2, 0)
		return root, R.fk(root, ang), ex
	elseif n == "Vecino9" and (en(t, S1a) or en(t, S1b)) then
		ang = hacia(ang, suma(ang, GUN_IDLE), 1)
		ang = hacia(ang, suma(ang, cal.B_AP), ven(t, 7.5, 7.75, 9.0, 9.3))
		ang = hacia(ang, suma(ang, {LeftShoulder = vv(150, 0, -15 + 12 * math.sin(t * 10 + 1)), LeftElbow = vv(20)}), ven(t, 10.4, 10.6, 11.2, 11.4))
		ex.chorro = {t0 = 7.75, t1 = 9.0, obj = "VA"} ex.gun = true
		local r_, c_ = plantar(R, VB, D_VB, ang, Y1) return r_, c_, ex
	end
	-- alumnos (S2)
	local alumno = ({Vecino1 = 1, Vecino2 = 2, Vecino11 = 3})[n]
	if alumno and en(t, S2) then
		local r = ({{11.6, 12.25}, {12.3, 12.95}, {13.0, 13.65}})[alumno]
		ang = hacia(ang, suma(ang, {LeftShoulder = vv(150, 0, -10), LeftElbow = vv(10)}), ven(t, r[1] + 0.15, r[1] + 0.35, 13.7, 13.85))
		ex.gun = false
		local r_, c_ = plantar(R, AL[alumno], V(0, 0, -1), ang, 0.3) return r_, c_, ex
	end
	-- vecino que se seca frente a la comisaría (S3)
	if n == "Vecino3" and en(t, S3) then
		local p, d, cam = andar({W(108.5, 0, -18.4), V3P}, 13.85, 14.6, t, 1.0)
		ang = suma(ang, cam)
		local melt = 0.22 * (1 - u(t, 15.0, 15.8))
		ang = hacia(ang, suma(ang, DERRITE), melt / 0.22 * 0.6)
		ex.drip = (t < 15.4) and 0.9 or 0 ex.melt = melt ex.gun = false
		local root, c = plantar(R, p, (t < 14.6) and d or V(0.35, 0, 1), ang, Y1)
		root = root * CF(0, -melt * 1.6, 0)
		return root, R.fk(root, ang), ex
	end
	-- cliente del heladero (S4)
	if n == "Vecino12" and en(t, S4) then
		ang = hacia(ang, suma(ang, {LeftShoulder = vv(45, 0, 10), LeftElbow = vv(50)}), ven(t, 16.9, 17.2, 18.8, 19.3))
		ex.gun = false
		local r_, c_ = plantar(R, CLI, dirA(CLI, HEL), ang, 0.3) return r_, c_, ex
	end
	-- fiesta del récord (S5)
	if CROWD[n] and en(t, S5) and t >= 32.6 and t < 41.6 then
		local salto = math.max(0, math.sin(t * 7 + #n)) * 1.0 * ven(t, 33.2, 33.5, 39.0, 40.0)
		ang = suma(ang, festejo(t, #n))
		ang = hacia(ang, suma(ang, {RightShoulder = vv(165, 0, 8), RightElbow = vv(0)}), 1)
		ex.gun = true ex.chorro = {t0 = 33.3 + (#n % 3) * 0.15, t1 = 39.5, obj = "Arriba"}
		local root, c = plantar(R, CROWD[n], dirA(CROWD[n], V(120, 0, -110)), ang, 0)
		root = root + V(0, salto, 0)
		return root, R.fk(root, ang), ex
	end
	return nil, nil, ex
end

-- ================= helado (S4) =================
local function ponerHelado(t)
	if not en(t, S4) then
		for _, k in ipairs({"cono", "b1", "b2", "charco"}) do HELADO[k].CFrame = FUERA end
		for _, g in ipairs(HELADO.gotas) do g.CFrame = FUERA end
		return
	end
	local mano
	local Rh, Rc = A.Heladero, A.Vecino12
	local cH, cC = E._cfs.Heladero, E._cfs.Vecino12
	if t < 17.05 then mano = cH and cH[Rh.m.RightHand] else mano = cC and cC[Rc.m.LeftHand] end
	if not mano then return end
	local base = CF((mano * CF(0, -0.55, 0)).Position)
	HELADO.cono.CFrame = base * CF(0, 0.15, 0) * CFrame.Angles(0, 0, rad(90))
	local m = lin(t, 16.7, 19.0)
	local s1 = math.max(0.05, 0.85 * (1 - m)) local s2 = math.max(0.05, 0.75 * (1 - m * 1.2))
	HELADO.b1.Size = V(s1, s1, s1) HELADO.b2.Size = V(s2, s2, s2)
	HELADO.b1.CFrame = (m < 0.97) and (base * CF(0, 0.85 - m * 0.6, 0)) or FUERA
	HELADO.b2.CFrame = (m < 0.8) and (base * CF(0.05, 1.45 - m * 1.1, 0)) or FUERA
	for i, g in ipairs(HELADO.gotas) do
		local f = ((t * 1.6 + hash(i)) % 1)
		if m > 0.05 and m < 1 then g.CFrame = base * CF(0.25 * (hash(i * 3) - 0.5), 0.6 - 4 * f * f, 0.25 * (hash(i * 5) - 0.5)) else g.CFrame = FUERA end
	end
	local rr = 0.3 + 1.4 * m
	HELADO.charco.Size = V(0.05, rr * 2, rr * 2)
	HELADO.charco.CFrame = CF(CLI.X + 0.6, 0.3 + 0.03, CLI.Z + 0.7) * CFrame.Angles(0, 0, rad(90))
end

-- ================= salpicadura =================
local function ponerSplash(t)
	local t0 = 51.05
	local k = t - t0
	local c = AGUA + V(0, YW, 0)
	if k < 0 or k > 2.4 then
		for _, g in pairs(SPL) do for _, p in ipairs(g) do p.CFrame = FUERA end end
		return
	end
	-- columna
	for i, p in ipairs(SPL.col) do
		local h = math.max(0.1, (9 - i * 1.4) * math.sin(math.min(math.pi, k / 1.3 * math.pi)))
		local r = 2.6 - i * 0.45 + 0.8 * math.min(1, k)
		if k < 1.3 then p.Size = V(h, r * 2, r * 2) p.CFrame = CF(c + V(0, h / 2, 0)) * CFrame.Angles(0, 0, rad(90)) else p.CFrame = FUERA end
	end
	-- anillo que se abre
	for i, p in ipairs(SPL.anillo) do
		local a = i / #SPL.anillo * math.pi * 2
		local r = 1.5 + 9 * math.min(1, k / 1.6)
		local s = math.max(0.1, 1.4 * (1 - k / 2.2))
		p.Size = V(s, s, s)
		p.CFrame = CF(c + V(math.cos(a) * r, 0.1, math.sin(a) * r))
	end
	-- gotas balísticas
	for i, p in ipairs(SPL.gotas) do
		local a = hash(i) * math.pi * 2
		local vh = 4 + 9 * hash(i * 3) local vy = 10 + 14 * hash(i * 7)
		local tt = k
		local pos = c + V(math.cos(a) * vh * tt, vy * tt - 18 * tt * tt, math.sin(a) * vh * tt)
		if pos.Y < YW then p.CFrame = FUERA else p.CFrame = CF(pos) end
	end
	-- ola hacia Leo
	local Lp = LEM + V(0, 4, 0)
	for i, p in ipairs(SPL.ola) do
		local f = math.clamp((k - 0.05 - (i % 6) * 0.025) / 0.5, 0, 1)
		local off = V(hash(i * 19) - 0.5, hash(i * 23) - 0.5, hash(i * 29) - 0.5) * 3.2
		local pos = c:Lerp(Lp + off, f) + V(0, 6 * math.sin(math.pi * f), 0)
		if f <= 0 or k > 0.75 + hash(i) * 0.3 then p.CFrame = FUERA else p.CFrame = CF(pos) end
	end
end

-- ================= reaparición =================
local function ponerRespawn(k, pos)
	if not pos or k <= 0.01 then for i = 1, 14 do RESP[i].CFrame = FUERA end RESP.haz.CFrame = FUERA return end
	for i = 1, 14 do
		local a = i / 14 * math.pi * 2 + k * 3
		local r = 2.2 + 0.6 * k
		RESP[i].CFrame = CF(pos + V(math.cos(a) * r, 0.4 + 5.5 * (1 - k), math.sin(a) * r))
	end
	RESP.haz.Transparency = 1 - 0.55 * k
	RESP.haz.CFrame = CF(pos + V(0, 7, 0)) * CFrame.Angles(0, 0, rad(90))
end

-- ================= aplicar =================
E._cfs = {}
function E.aplicar(t)
	E._t = t
	CHO = {}
	local cfs = {}
	-- Max
	local rM, cM, exM = fMax(t)
	if cM then
		if exM.hat ~= nil then sombreroEn(cM, exM.hat) end
		local melt = exM.melt or 0
		aspecto(A.Max, melt, exM.wet or 0)
	end
	A.Max.poner(cM) E._exM = exM cfs.Max = cM
	goteo("Max", cM, {A.Max.m.RightHand, A.Max.m.Head, A.Max.m.UpperTorso}, t, exM.drip or 0)
	charco("Max", exM.pos or MXM, 0.2, (exM.puddle or 0))
	ponerRespawn(exM.respawn or 0, MXM + V(0, 0.2, 0))
	-- Leo
	local rL, cL, exL = fLeo(t)
	if cL then aspecto(A.Leo, exL.melt or 0, exL.wet or 0) end
	A.Leo.poner(cL) E._exL = exL cfs.Leo = cL
	goteo("Leo", cL, {A.Leo.m.Head, A.Leo.m.UpperTorso, A.Leo.m.LeftHand}, t, exL.drip or 0)
	charco("Leo", exL.pos, exL.fy or 0.7, exL.puddle or 0)
	-- el resto
	local exs = {Leo = exL}
	for _, n in ipairs(NOMBRES) do
		if n ~= "Max" and n ~= "Leo" then
			local r, c, ex = fGente(n, t)
			cfs[n] = c
			exs[n] = ex or {}
			A[n].poner(c)
			if c and ex and ex.melt then aspecto(A[n], ex.melt, 0) end
		end
	end
	E._cfs = cfs
	goteo("Vecino4", cfs.Vecino4, {A.Vecino4.m.Head, A.Vecino4.m.UpperTorso}, t, (exs.Vecino4 or {}).drip or 0)
	charco("Vecino4", VA, Y1, (exs.Vecino4 or {}).puddle or 0)
	goteo("Vecino3", cfs.Vecino3, {A.Vecino3.m.Head, A.Vecino3.m.UpperTorso}, t, (exs.Vecino3 or {}).drip or 0)
	-- pistolas y chorros
	local nch = 0
	for _, n in ipairs(NOMBRES) do
		if PIST[n] then
			local c = cfs[n]
			local ex = exs[n] or {}
			local tiene = c and (ex.gun ~= false)
			local punta = tiene and ponerPistola(n, c[A[n].m.RightHand]) or ponerPistola(n, nil)
			local ch = ex.chorro
			if punta and ch and t >= ch.t0 - 0.05 and t <= ch.t1 + 0.4 then
				local obj = ch.obj
				if obj == "MaxCabeza" then obj = cM and (cM[A.Max.m.Head].Position + V(0, -0.3, 0)) or punta
				elseif obj == "MaxAgua" then obj = AGUA + V(0, 1.1, 0)
				elseif obj == "VA" then obj = cfs.Vecino4 and cfs.Vecino4[A.Vecino4.m.Head].Position + V(0, -0.3, 0) or punta
				elseif obj == "VB" then obj = cfs.Vecino9 and cfs.Vecino9[A.Vecino9.m.Head].Position + V(0, -0.3, 0) or punta
				elseif obj == "Arriba" then obj = punta + V(2 * math.sin(t * 2 + #n), 9, 2 * math.cos(t * 2 + #n)) end
				nch = nch + 1
				if CHORROS[nch] then dibujarChorro(CHORROS[nch], punta, obj, t, ch.t0, ch.t1, (ch.obj == "Arriba") and 0.2 or 0.7) end
			end
		end
	end
	for i = nch + 1, #CHORROS do dibujarChorro(CHORROS[i], nil) end
	ponerHelado(t)
	ponerSplash(t)
	moverPatos(t)
	-- cartel solo en el parque
	if CARTEL then CARTEL.Parent = (en(t, S5)) and PROPS or nil end
	E._cM, E._cL = cM, cL
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "preocupado"}, {3.6, "Max", "normal"}, {19.4, "Max", "decidido"}, {22.8, "Max", "feliz"}, {26.0, "Max", "feliz"},
	{37.4, "Max", "sorpresa"}, {38.5, "Max", "miedo"}, {41.8, "Max", "decidido"}, {44.0, "Max", "miedo"}, {46.0, "Max", "sorpresa"},
	{47.0, "Max", "sospecha"}, {48.2, "Max", "decidido"}, {50.0, "Max", "feliz"}, {52.0, "Max", "feliz"}, {57.2, "Max", "sorpresa"},
	{59.3, "Max", "preocupado"}, {60.9, "Max", "feliz"},
	{0, "Leo", "feliz"}, {33.0, "Leo", "normal"}, {36.6, "Leo", "preocupado"}, {38.6, "Leo", "miedo"}, {51.5, "Leo", "sorpresa"}, {52.4, "Leo", "feliz"},
	{0, "Vecino4", "feliz"}, {4.3, "Vecino4", "preocupado"}, {6.0, "Vecino4", "miedo"}, {8.2, "Vecino4", "feliz"},
	{0, "Vecino9", "decidido"}, {9.4, "Vecino9", "feliz"},
	{0, "Profesora", "decidido"}, {0, "Policia", "decidido"}, {15.9, "Policia", "feliz"},
	{0, "Vecino3", "preocupado"}, {15.2, "Vecino3", "feliz"},
	{0, "Heladero", "feliz"}, {0, "Vecino12", "feliz"}, {17.8, "Vecino12", "sorpresa"}, {18.6, "Vecino12", "preocupado"},
	{0, "Salvavidas", "decidido"}, {56.6, "Salvavidas", "sospecha"},
	{0, "Vecino1", "feliz"}, {0, "Vecino2", "feliz"}, {0, "Vecino11", "feliz"}, {0, "Vecino5", "feliz"}, {0, "Vecino6", "feliz"}, {0, "Vecino10", "feliz"},
	{0, "Vecino7", "feliz"}, {0, "Vecino8", "feliz"},
}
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
	boca("Max", habla("Max", t), t)
	boca("Leo", habla("Leo", t), t)
	boca("Salvavidas", habla("Salvavidas", t), t)
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación: mediodía de calor; más naranja en el récord =================
local Lg = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = Lg:FindFirstChild("CC_DER") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_DER" cc.Parent = Lg
		for _, x in ipairs(Lg:GetChildren()) do if (x:IsA("ColorCorrectionEffect") or x:IsA("BlurEffect")) and x ~= cc then x.Enabled = false end end
		E._bloom = Lg:FindFirstChildOfClass("BloomEffect")
		E._atm = Lg:FindFirstChildOfClass("Atmosphere")
		E._sun = Lg:FindFirstChildOfClass("SunRaysEffect")
	end
	local record = ven(t, 33.1, 33.5, 40.5, 42.0)
	local alivio = ven(t, 51.1, 51.4, 52.2, 53.5)
	Lg.ClockTime = 13.4 Lg.GeographicLatitude = 28
	Lg.Brightness = 3.4 + 0.6 * record Lg.ExposureCompensation = 0.18 Lg.ShadowSoftness = 0.12
	Lg.Ambient = C3(92, 80, 70) Lg.OutdoorAmbient = C3(150, 132, 118) Lg.ColorShift_Top = C3(255, 220, 170)
	Lg.EnvironmentDiffuseScale = 0.6 Lg.EnvironmentSpecularScale = 0.8
	pcall(function() Lg.LightingStyle = Enum.LightingStyle.Realistic end)
	cc.Enabled = true cc.Saturation = 0.28 + 0.1 * record cc.Contrast = 0.16 cc.Brightness = 0.02 + 0.05 * record
	cc.TintColor = C3(255, 236, 214):Lerp(C3(255, 200, 160), record * 0.8):Lerp(C3(215, 240, 255), alivio * 0.7)
	if E._bloom then E._bloom.Intensity = 0.55 + 0.3 * record E._bloom.Threshold = 1.4 E._bloom.Size = 28 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.16 + 0.1 * record E._sun.Spread = 0.7 end
	if E._atm then E._atm.Density = 0.26 + 0.08 * record E._atm.Offset = 0.15 E._atm.Color = C3(240, 215, 185) E._atm.Decay = C3(200, 150, 110) E._atm.Glare = 0.35 E._atm.Haze = 1.4 + 1.2 * record end
end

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
	-- partes que se ignoran a propósito: pisos, agua del lago y el cuerpo que se hunde al derretirse
	local function ignorar(q, x, t)
		local top = q.Position.Y + q.Size.Y / 2
		if q.Size.Y < 1.2 and top < 0.8 and math.max(q.Size.X, q.Size.Z) > 3 then return true end
		if q.Name == "Agua" or q.Name == "FondoLago" or q.Name == "Suelo" then return true end
		if x.n == "Max" and ((t > 44.0 and t < 46.4) or t > 51.0) then return true end
		if x.n == "Leo" and t > 36.6 and t < 52.3 and (q.Name == "Tablero" or q.Name == "Plataforma") then return true end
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
					if m and m ~= x.n and x.n < m then nota(x.q.Name .. " x " .. q.Name, t) end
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

-- ================= miniatura: Leo derritiéndose en el muelle y Max en el aire haciendo la bombita =================
function E.miniatura()
	E._mini = true
	E.aplicar(50.6) E.luz(35)
	pcall(Caras.poner, A.Max.m, "feliz") pcall(Caras.poner, A.Leo.m, "miedo")
	local h = A.Max.m.Head.Position
	return CFrame.lookAt(h + V(8.5, -0.6, -2.2), h + V(-1.6, -1.0, -0.4))
end
return E
