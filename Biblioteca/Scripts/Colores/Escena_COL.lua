-- Escena del short "Cada vez que alguien te olvida, pierdes un color" (ModuleScript ReplicatedStorage/ShortCOL/Escena)
-- Mismo motor cinemático que Mejor Amigo (piezas ancladas, sin física). Parque de SetAbrazos.
-- E.preparar(destino), E.aplicar(t), E.luz(t), E.ponerCaras(t), E.parpadear(t), E.revisar(paso, total), E.miniatura()
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)

local function W(x, y, z) return O + V(x, y, z) end

E.O = O E.W = W
E.TOTAL = 34.5
local SET = workspace:WaitForChild("SetAbrazos")

local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function lin(s, a, b) return math.clamp((s - a) / (b - a), 0, 1) end
local function ven(s, a, b, c, d) return math.min(u(s, a, b), 1 - u(s, c, d)) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, 1) end return CFrame.lookAt(p, p + d.Unit) end
local function dlerp(a, b, k) local r = plano(a).Unit:Lerp(plano(b).Unit, k) if r.Magnitude < 1e-3 then return plano(b).Unit end return r.Unit end
local function dirA(a, b) return plano(b - a).Unit end
local FUERA = CF(0, -300, 0)
E.FUERA = FUERA
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end


-- ================= suelo por raycast (terreno + tablas del puente + pisos del pueblo) =================
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.IgnoreWater = true
local PISOS = {}
local function esPiso(p) return p:IsA("BasePart") and p.Size.Y < 1.2 and (p.Position.Y + p.Size.Y / 2) < 0.8 and (p.Position.Y + p.Size.Y / 2) > -0.6 and p.Transparency < 1 and math.max(p.Size.X, p.Size.Z) > 3 end
local pueblo = workspace:FindFirstChild("Pueblo")
if pueblo then for _, p in ipairs(pueblo:GetDescendants()) do if esPiso(p) then table.insert(PISOS, p) end end end
local filtro = {SET.Suelos, workspace.Terrain}
for _, p in ipairs(PISOS) do table.insert(filtro, p) end
rp.FilterDescendantsInstances = filtro
E.PISOS = PISOS
local cache = {}
local function piso(x, z)
	local k = math.floor(x * 10 + 0.5) * 100000 + math.floor(z * 10 + 0.5)
	local y = cache[k]
	if not y then
		local r = workspace:Raycast(V(x, O.Y + 4, z), V(0, -12, 0), rp)
		y = r and r.Position.Y or O.Y
		cache[k] = y
	end
	return y
end
E.piso = piso
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end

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
	-- la cabeza (y todo lo que cuelga de ella) no se vuelve transparente: el vidrio taparía la cara dibujada
	R.cabeza = {}
	local hd = m:FindFirstChild("Head")
	if hd then R.cabeza[hd] = true end
	for _, o in ipairs(R.orden) do if R.cabeza[o.p] then R.cabeza[o.c] = true end end
	for _, p in ipairs(R.partes) do
		if hd and not R.cabeza[p] and p.Name ~= "HumanoidRootPart" and (R.rest[p].Position - R.rest[hd].Position).Magnitude < 1.4 and R.rest[p].Position.Y > R.rest[hd].Position.Y - 0.7 then R.cabeza[p] = true end
	end
	-- transparencia y gris (para desvanecerse)
	R.restT, R.restC = {}, {}
	for _, p in ipairs(R.partes) do R.restT[p] = p.Transparency R.restC[p] = p.Color end
	R._k, R._g = 0, 0
	return R
end
local function minY(R, cfs, nombres)
	local mn = 1e9
	for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	return mn
end
local PIES = {"Suela", "V_Pie"}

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
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end
local function triste() return {Neck = vv(-16), Waist = vv(-4), LeftShoulder = vv(0, 0, 4), RightShoulder = vv(0, 0, -4)} end
local function festejo(t, k) return {LeftShoulder = vv(150, 0, -10 + 8 * math.sin(t * 9 + k)), RightShoulder = vv(150, 0, 10 - 8 * math.sin(t * 9 + k)), LeftElbow = vv(10), RightElbow = vv(10)} end


-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}
local NOMBRES = {"Max", "Leo", "V1", "V2", "V3", "V4", "V5", "K1"}
E.NOMBRES = NOMBRES

-- ================= marcas de la plaza (local) =================
local MX = W(6.0, 0, -1.6)
local LP = W(2.6, 0, 0.9)
local D_ML = V(-0.45, 0, 1).Unit
local D_LM = V(1, 0, 0.3).Unit
local V3P = W(10.4, 0, 0.4)                  -- Beto, al lado de Max
local V2P = W(11.4, 0, 3.6)                  -- Lula
local LEO_CAMINO = {W(2.0, 0, 6.4), W(2.4, 0, 3.2), LP}
local FONDO = {V1 = {W(9.0, 0, 7.6), V(0.3, 0, -1)}, V4 = {W(16.0, 0, 3.6), V(-0.5, 0, -1)}, V5 = {W(18.5, 0, 8.4), V(-1, 0, -0.3)}, K1 = {W(20.0, 0, -2.2), V(-1, 0, 0.2)}}
E.MX, E.LP = MX, LP

-- ================= tiempos =================
local HOOK1 = 3.4                            -- el gancho (Max casi gris) y luego "una semana antes"
local LLEGA0, LLEGA1 = 10.9, 12.4            -- Leo llega caminando
local VUELVE = 25.7                          -- Leo se acuerda: vuelven todos los colores
-- gris de Max (0 = a color, 1 = gris) y de su bufanda, por tiempo
local GRIS = {{0, 0.85, 0}, {HOOK1, 0, 0}, {6.6, 0.3, 0}, {8.7, 0.55, 0}, {10.4, 0.75, 0}, {19.6, 0.93, 0.55}, {VUELVE, 0, 0}}
local function gris(t)
	local g, gb = 0, 0
	for i, x in ipairs(GRIS) do
		if t >= x[1] then
			local prev = GRIS[i - 1]
			local k = (i == 1 or x[1] == HOOK1) and 1 or u(t, x[1], x[1] + ((x[1] == VUELVE) and 0.6 or 0.5))
			g = prev and (prev[2] + (x[2] - prev[2]) * k) or x[2]
			gb = prev and (prev[3] + (x[3] - prev[3]) * k) or x[3]
		end
	end
	return g, gb
end
E.gris = gris

local HABLA = {
	Max = {{3.8, 4.7}, {21.0, 23.5}, {26.6, 28.1}},
	Leo = {{12.4, 14.1}, {18.2, 19.5}, {24.0, 25.6}},
	V2 = {{7.4, 8.5}},
	V3 = {{5.1, 6.4}},
}
local function habla(n, t) for _, r in ipairs(HABLA[n] or {}) do if t >= r[1] and t < r[2] then return true end end return false end
-- ================= buscadores (brazo y cabeza) =================
local function alcanzar(R, rootCF, base, lado, obj, rango)
	local mano = R.m:FindFirstChild(lado .. "Hand")
	local sh, el = lado .. "Shoulder", lado .. "Elbow"
	rango = rango or {}
	local best, bp = 1e9, nil
	local function prueba(x, z, e)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a[sh] = (a[sh] or V()) + vv(x, 0, z) a[el] = vv(e)
		local c = R.fk(rootCF, a)
		local d = (c[mano].Position - obj).Magnitude
		if d < best then best = d bp = {x, z, e} end
	end
	for x = rango.x0 or -40, rango.x1 or 180, 15 do for z = -75, 75, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
	local b0 = bp
	for x = b0[1] - 12, b0[1] + 12, 3 do for z = b0[2] - 12, b0[2] + 12, 3 do for e = math.max(0, b0[3] - 12), math.min(160, b0[3] + 12), 3 do prueba(x, z, e) end end end
	local r = {} r[sh] = (base[sh] or V()) + vv(bp[1], 0, bp[2]) r[el] = vv(bp[3])
	return r, best
end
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
local function raizDe(R, p, d, fy) return mira(V(p.X, fy or piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
local function plantar(R, p, d, ang, nombres, fy)
	local f = fy or piso(p.X, p.Z)
	local root = mira(V(p.X, f, p.Z), d) * CF(0, R.alt, 0)
	local c = R.fk(root, ang)
	local mn = minY(R, c, nombres or PIES)
	root = root + V(0, f + 0.01 - mn, 0)
	return root, R.fk(root, ang)
end
local function recorrido(pts, k)
	local L, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d L = L + d end
	local x = k * L
	for i = 1, #pts - 1 do
		if x <= seg[i] or i == #pts - 1 then local f = math.clamp(x / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], f), (pts[i + 1] - pts[i]), x end
		x = x - seg[i]
	end
end
local function andar(pts, t0, t1, t, amp)
	local k = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local kk = k < 0.12 and (k * k / 0.24) or (k > 0.88 and (1 - (1 - k) ^ 2 / 0.24) or (0.06 + (k - 0.12) * (0.88 / 0.76)))
	kk = math.clamp(kk, 0, 1)
	local p, d, dist = recorrido(pts, kk)
	local fuerza = (amp or 1) * math.min(1, k / 0.1, (1 - k) / 0.1)
	if k <= 0 or k >= 1 then fuerza = 0 end
	return p, d, caminar(dist * 1.55, fuerza), fuerza
end

-- ================= desvanecer / gris =================
local function cara(R) local p = R.m:FindFirstChild("CaraPlano") return p and p:FindFirstChild("Cara") and p.Cara.R end
local function desvanecer(R, k, g)
	k = math.floor(k * 50 + 0.5) / 50 g = math.floor(g * 50 + 0.5) / 50
	if R._k == k and R._g == g then return end
	R._k, R._g = k, g
	for _, p in ipairs(R.partes) do
		local t0 = R.restT[p]
		if t0 < 1 and not R.cabeza[p] then p.Transparency = t0 + (1 - t0) * k end
		local c = R.restC[p]
		local l = (c.R * 0.3 + c.G * 0.59 + c.B * 0.11) * 0.85 + 0.08
		p.Color = c:Lerp(Color3.new(l, l, l * 1.03), g)
	end
	local fr = cara(R)
	if fr then for _, x in ipairs(fr:GetDescendants()) do if x:IsA("Frame") then x.BackgroundTransparency = k * 0.2 end end end
end

-- ================= ropa de Max (gabardina y bufanda) =================
local function ropa(cfs, t, a)
	local Mx = A.Max
	if not cfs then return end
	a = math.clamp(a + 0.25 * math.sin(t * 9) * math.min(1, math.abs(a)), -1.2, 1.2)
	for _, nm in ipairs({"Faldon", "FaldonBorde"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] if c then
				local h = (nm == "Faldon") and p.Size.Y / 2 or (0.9 / 2 + 0.47)
				cfs[p] = c * CF(0, h, 0) * CFrame.Angles(rad(22 * a), 0, 0) * CF(0, -h, 0)
			end
		end
	end
end


-- ================= poses =================
local FUERA2 = CF(0, -300, 0)
local SALUDA = function(t) return {RightShoulder = vv(150, 0, 18 + 14 * math.sin(t * 12)), RightElbow = vv(25)} end
local BUFANDA = {LeftShoulder = vv(55, 0, 34), RightShoulder = vv(55, 0, -34), LeftElbow = vv(100), RightElbow = vv(100)}
local PANICO = {LeftShoulder = vv(30, 0, 30), RightShoulder = vv(30, 0, -30), LeftElbow = vv(70), RightElbow = vv(70), Neck = vv(-12)}
local BRAZOS = {LeftShoulder = vv(150, 0, -20), RightShoulder = vv(150, 0, 20), LeftElbow = vv(15), RightElbow = vv(15)}
local function duda(t) return {Neck = vv(0, 0, 10), RightShoulder = vv(110, 0, -10), RightElbow = vv(120)} end

-- ================= color de Max (la bufanda es lo ultimo que pierde) =================
local esBufanda = {}
local EST = {}
local function colorear(R, g, gb)
	g = math.floor(g * 40 + 0.5) / 40 gb = math.floor(gb * 40 + 0.5) / 40
	if EST.g == g and EST.gb == gb then return end
	EST.g, EST.gb = g, gb
	for _, p in ipairs(R.partes) do
		local c = R.restC[p]
		local l = (c.R * 0.3 + c.G * 0.59 + c.B * 0.11) * 0.85 + 0.08
		p.Color = c:Lerp(Color3.new(l, l, l * 1.03), esBufanda[p] and gb or g)
	end
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresCOL") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresCOL" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortCOL"):WaitForChild("Reparto")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		m.Parent = F
		A[n] = rig(m)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
	end
	-- la bufanda: piezas moradas de Max
	for _, p in ipairs(A.Max.partes) do
		local c = A.Max.restC[p]
		if c.B > 0.45 and c.R > 0.25 and c.G < 0.35 and c.B > c.G * 1.6 then esBufanda[p] = true end
	end
	EST.g = nil
	E.focos.Pareja = function() return (A.Max.m.Head.Position + A.Leo.m.Head.Position) / 2 end
	E.calibrar()
	print("PREPARAR listo")
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Le = A.Max, A.Leo
	local rM = raizDe(Mx, MX, D_ML)
	local rL = raizDe(Le, LP, D_LM)
	local hM, hL = Mx.fk(rM, {})[Mx.m.Head].Position, Le.fk(rL, {})[Le.m.Head].Position
	local d3 = (MX - V3P) d3 = V(d3.X, 0, d3.Z).Unit
	local d2 = (MX - V2P) d2 = V(d2.X, 0, d2.Z).Unit
	E.D3, E.D2 = V(-0.7, 0, 0.7).Unit, d2
	local r3 = raizDe(A.V3, V3P, E.D3)
	local r2 = raizDe(A.V2, V2P, d2)
	local h3 = A.V3.fk(r3, {})[A.V3.m.Head].Position
	local h2 = A.V2.fk(r2, {})[A.V2.m.Head].Position
	cal.M_L = cabeza(Mx, rM, {}, hL)
	cal.L_M = cabeza(Le, rL, {}, hM)
	cal.M_V3 = cabeza(Mx, rM, {}, h3)
	cal.M_V2 = cabeza(Mx, rM, {}, h2)
	cal.V3_M = cabeza(A.V3, r3, {}, hM)
	cal.V2_M = cabeza(A.V2, r2, {}, hM)
	cal.M_ABAJO = cabeza(Mx, rM, {}, hM + D_ML * 3 + V(0, -2.5, 0))
	cal.M_CAM = cabeza(Mx, rM, {}, hM + V(0.2, 0.05, 1).Unit * 6)
	print("CAL listo")
end

-- ================= MAX =================
local function fMax(t)
	local Mx = A.Max
	local ang = respirar(t, 0)
	if t < HOOK1 then
		ang = suma(ang, hacia({}, triste(), 0.8))
		local root, c = plantar(Mx, MX, D_ML, ang)
		return root, c, {habla = false}
	end
	ang = suma(ang, hacia({}, cal.M_V3, ven(t, 3.5, 3.8, 6.8, 7.2)))
	ang = hacia(ang, suma(ang, SALUDA(t)), ven(t, 3.6, 3.9, 4.8, 5.1))
	ang = suma(ang, hacia({}, cal.M_V2, ven(t, 7.0, 7.3, 8.9, 9.2)))
	ang = suma(ang, hacia({}, triste(), ven(t, 9.2, 9.7, 11.8, 12.3)))
	ang = suma(ang, hacia({}, cal.M_L, ven(t, 12.0, 12.5, 30.6, 31.2) * 0.7))
	ang = hacia(ang, suma(ang, PANICO), ven(t, 19.6, 20.0, 20.8, 21.1))
	ang = hacia(ang, suma(ang, BUFANDA), ven(t, 20.9, 21.3, 25.4, 25.9))
	ang = hacia(ang, suma(ang, {LeftShoulder = vv(150, 0, -12), LeftElbow = vv(20)}), ven(t, 25.7, 26.0, 26.5, 26.9))
	ang = suma(ang, hacia({}, cal.M_CAM, ven(t, 28.6, 29.1, 33.5, 34.5)))
	local root, c = plantar(Mx, MX, D_ML, ang)
	return root, c, {habla = habla("Max", t)}
end

-- ================= LEO =================
local function fLeo(t)
	local Le = A.Leo
	if t < LLEGA0 then return nil, nil, {habla = false} end
	local ang = respirar(t, 1.3)
	if t < LLEGA1 then
		local p, d, aw = andar(LEO_CAMINO, LLEGA0, LLEGA1, t, 1)
		local dd = dlerp(d, D_LM, u(t, LLEGA1 - 0.4, LLEGA1))
		local root, c = plantar(Le, p, dd, suma(ang, aw))
		return root, c, {habla = false}
	end
	ang = suma(ang, hacia({}, cal.L_M, 0.6))
	ang = suma(ang, hacia({}, duda(t), ven(t, 18.0, 18.4, 23.8, 24.2)))
	local root, c = plantar(Le, LP, D_LM, ang)
	return root, c, {habla = habla("Leo", t)}
end

-- ================= vecinos =================
local function fGente(n, t)
	local R = A[n]
	local ang = respirar(t, #n * 0.7)
	if n == "V3" then
		ang = suma(ang, hacia({}, cal.V3_M, 0.3 * ven(t, 3.6, 4.0, 6.6, 7.0)))
		local root, c = plantar(R, V3P, E.D3 or V(-1, 0, 0), ang)
		return root, c
	elseif n == "V2" then
		ang = suma(ang, hacia({}, cal.V2_M, ven(t, 7.0, 7.3, 8.7, 9.0)))
		local root, c = plantar(R, V2P, E.D2 or V(-1, 0, -1), ang)
		return root, c
	end
	local f = FONDO[n]
	local root, c = plantar(R, f[1], f[2], ang)
	return root, c
end

-- ================= aplicar =================
function E.aplicar(t)
	E._t = t
	local rM, cM, exM = fMax(t)
	ropa(cM, t, 0)
	A.Max.poner(cM)
	E._exM = exM
	local rL, cL, exL = fLeo(t)
	A.Leo.poner(cL)
	E._exL = exL
	for _, n in ipairs({"V1", "V2", "V3", "V4", "V5", "K1"}) do
		local r, c = fGente(n, t)
		A[n].poner(c)
	end
	local g, gb = gris(t)
	colorear(A.Max, g, gb)
	E._cM, E._cL = cM, cL
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "preocupado"}, {HOOK1, "Max", "feliz"}, {5.4, "Max", "sorpresa"}, {6.8, "Max", "preocupado"}, {12.4, "Max", "sorpresa"}, {14.4, "Max", "feliz"},
	{18.4, "Max", "miedo"}, {21.0, "Max", "decidido"}, {VUELVE, "Max", "feliz"},
	{0, "Leo", "feliz"}, {12.4, "Leo", "sorpresa"}, {14.2, "Leo", "feliz"}, {18.0, "Leo", "sospecha"}, {23.6, "Leo", "preocupado"}, {24.8, "Leo", "sorpresa"}, {VUELVE, "Leo", "feliz"},
	{0, "V3", "normal"}, {5.0, "V3", "sospecha"}, {0, "V2", "normal"}, {7.2, "V2", "sospecha"},
	{0, "V1", "feliz"}, {0, "V4", "feliz"}, {0, "V5", "feliz"}, {0, "K1", "feliz"},
}
local function boca(n, on, t)
	local a = A[n] if not a then return end
	local p = a.m:FindFirstChild("CaraPlano") local R = p and p.Cara.R
	if not R then return end
	if on then
		local k = math.abs(math.sin(t * 13 + #n)) * (0.6 + 0.4 * math.sin(t * 5.3))
		R.Boca.Tapa.Visible = k < 0.15
		R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
		R.Boca.Rotation = 0
		a._hablo = true
	elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "feliz") end
end
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
	boca("Max", (E._exM or {}).habla, t)
	boca("Leo", (E._exL or {}).habla, t)
	boca("V2", habla("V2", t), t)
	boca("V3", habla("V3", t), t)
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación: tarde; el gancho mas frio; destello cuando vuelve el color =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_COL") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_COL" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if (x:IsA("ColorCorrectionEffect") or x:IsA("BlurEffect")) and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	local g = gris(t)
	local flash = ven(t, VUELVE - 0.05, VUELVE + 0.1, VUELVE + 0.3, VUELVE + 0.8)
	L.ClockTime = 15.6 L.GeographicLatitude = 35
	L.Brightness = 3.0 L.ExposureCompensation = 0.1 L.ShadowSoftness = 0.15
	L.Ambient = C3(72, 76, 96) L.OutdoorAmbient = C3(120, 126, 146) L.ColorShift_Top = C3(255, 236, 205)
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	cc.Enabled = true cc.Saturation = 0.18 - 0.3 * g cc.Contrast = 0.12 cc.Brightness = 0.35 * flash
	cc.TintColor = C3(255, 248, 240):Lerp(C3(225, 232, 248), g)
	if E._bloom then E._bloom.Intensity = 0.45 + 0.6 * flash E._bloom.Threshold = 1.4 E._bloom.Size = 26 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
	if E._sky then pcall(function() E._sky.StarCount = 0 E._sky.CelestialBodiesShown = true end) end
end
-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Banco, SET.Arboles, SET.Flores, SET.Farol, SET.Puente}
	if pueblo then for _, x in ipairs(pueblo:GetChildren()) do table.insert(env, x) end end
	local esP = {} for _, p in ipairs(PISOS) do esP[p] = true end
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
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do
					if not esP[q] and q.Transparency < 1 then nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.", ""), t) end
				end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					if m and m ~= x.n and x.n < m then nota(x.q.Name .. " x " .. q.Name, t) end
				end
				local bajo = 1e9 for _, c in ipairs(esquinas(x.p.CFrame, x.p.Size)) do bajo = math.min(bajo, c.Y) end
				if bajo < piso(x.p.Position.X, x.p.Position.Z) - 0.15 then nota(x.q.Name .. " bajo el piso", t) end
			end
		end
	end
	sondas:Destroy()
	local out = {}
	for _, x in ipairs(lista2) do table.insert(out, string.format("%05.1f-%05.1f %s", x[2][1], x[2][2], x[1])) end
	table.sort(out)
	return out
end

-- ================= miniatura (pose propia): Max casi gris abrazando su bufanda morada, Leo dudando a su lado =================
function E.miniatura()
	E._mini = true
	E.aplicar(22.0) E.luz(4.0)
	for _, n in ipairs({"V1", "V2", "V3", "V4", "V5", "K1"}) do A[n].poner(nil) end
	local Mx, Le = A.Max, A.Leo
	local pM, pL = W(5.3, 0, -0.9), W(2.1, 0, -0.9)
	local _, cM = plantar(Mx, pM, V(-0.1, 0, -1), suma(BUFANDA, {Neck = vv(-4)}))
	ropa(cM, 0, 0) Mx.poner(cM)
	local rL = raizDe(Le, pL, V(0.35, 0, -1))
	local _, cL = plantar(Le, pL, V(0.35, 0, -1), suma(duda(0), cabeza(Le, rL, duda(0), Mx.m.Head.Position)))
	Le.poner(cL)
	EST.g = nil colorear(Mx, 0.92, 0)
	pcall(Caras.poner, Mx.m, "preocupado") pcall(Caras.poner, Le.m, "sospecha")
	local mid = (Mx.m.Head.Position + Le.m.Head.Position) / 2
	return CFrame.lookAt(mid + V(0.4, -0.3, -9.2), mid + V(0.2, 1.2, 0))
end
return E
