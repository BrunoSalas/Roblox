-- Escena del short "When the police ask for Robux" (ModuleScript ReplicatedStorage/ShortCoima/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas, sin física), igual que en "Everybody goes out partying".
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminación.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-1500, 400, 1500)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 61.8
local SET = workspace:WaitForChild("SetCoima")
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
local function flexion(k) return {LeftHip = vv(55 * k), RightHip = vv(55 * k), LeftKnee = vv(-90 * k), RightKnee = vv(-90 * k), LeftAnkle = vv(35 * k), RightAnkle = vv(35 * k), Waist = vv(-14 * k)} end

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}
local NOMBRES = {"Max", "Chavez", "Ramos"}

-- ================= marcas (local) =================
local M0 = W(0.2, 0, 1.25)         -- Max de pie frente a los policías (mira -Z)
local DM = V(-0.08, 0, -1)
local C0 = W(3.4, 0, -1.4)        -- Chávez da la señal de alto (mira -X, hacia Max que llega)
local C1 = W(-1.9, 0, -2.0)       -- Chávez frente a Max
local R0 = W(12.6, 0, -10.1)      -- Ramos en la puerta de la caseta
local R1 = W(2.9, 0, -1.8)        -- Ramos frente a Max
local R2 = W(2.25, 0, -1.0)       -- Ramos se acerca (la coima)
local function dirA(a, b) return plano(b - a).Unit end
local SCOOT0 = W(-0.5, 0, 3.6)    -- scooter parado
-- recorrido del scooter con Max: velocidad 11 hasta 4.9 y frena hasta 6.2
local function xScooter(t)
	if t < 4.9 then return -7.65 - 11 * (4.9 - t) end
	if t < 6.2 then local s = t - 4.9 return -7.65 + 11 * s - 0.5 * (11 / 1.3) * s * s end
	if t < 50.9 then return -0.5 end
	local s = t - 50.9 return -0.5 + 0.5 * 7 * s * s
end
E.xScooter = xScooter
-- patrullero: arranca en 55.6 y se incorpora al carril norte
local AUTO_T = 55.6
local function autoCF(t)
	local s = math.max(0, t - AUTO_T)
	local d = 0.5 * 3.2 * s * s
	local x = -12 + d
	local k = math.clamp((d - 4) / 20, 0, 1)
	local z = -10.5 + 7 * suave(k)
	local dk = (k > 0 and k < 1) and (7 * 6 * k * (1 - k) / 20) or 0
	local yaw = math.atan2(-dk, 1)
	return CF(W(x, 0, z)) * CFrame.Angles(0, yaw, 0)
end
E.autoCF = autoCF

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Max", 0.30, "98797687216985184487455310000000697147876427418469797765735648732122000000795961495699764363"},
	{"Chavez", 6.30, "16977945069743774511973532100000022644787887221"},
	{"Max", 8.80, "799302898653"},
	{"Ramos", 9.60, "7737999965857505957961038623625611431100000496781487861498418748763330663121"},
	{"Chavez", 14.00, "89934899884236761666341053200000058856089606741029869688863539946532055211"},
	{"Chavez", 17.90, "5998615655200000069874594624866168413744840120000007797651985087644864615964430221"},
	{"Ramos", 22.20, "8777787664100000077796878089947676411000000855895385478319965077402892148895283557554211"},
	{"Ramos", 26.75, "779119678459489216218610168531175232"},
	{"Max", 28.70, "49979850889988896782675204986432242"},
	{"Ramos", 30.55, "89782855845599753218735322"},
	{"Max", 32.20, "469897109787762237654321"},
	{"Ramos", 33.50, "589965795498678477303532"},
	{"Max", 34.85, "9418659789556896658663573333321"},
	{"Ramos", 36.60, "9972783148872243330000006049747765621976743431"},
	{"Max", 39.00, "6966127779962239621453200000158979569735977774172354553211"},
	{"Ramos", 42.00, "5797511000001799198356987756789845376622221"},
	{"Max", 51.00, "46976439302854535125322"},
	{"Max", 55.60, "3869821787733310000000169696147647876543253"},
	{"Max", 57.95, "779983685995917628758640188654211"},
	{"Max", 59.75, "38660177759519449673994477542332"},
}
local function boca(nombre, t)
	for _, l in ipairs(LIP) do
		if l[1] == nombre and t >= l[2] then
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

-- ================= plantar =================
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

-- ================= props =================
local function scooterCF(t)
	local x = xScooter(t)
	local cf = CF(W(x, 0, SCOOT0.Z - O.Z))
	-- parado con la pata: se inclina un poco hacia +Z
	local inc = (t >= 7.0 and t < 50.9) and u(t, 7.0, 7.4) * (1 - u(t, 50.5, 50.9)) or 0
	return cf * CFrame.Angles(rad(6 * inc), 0, 0)
end
E.scooterCF = scooterCF
local DECK_Y = 0.78 -- altura de la lija sobre el suelo

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresCoima") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresCoima" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortCoima"):WaitForChild("Reparto")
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
	local function cf0(p) return p:GetAttribute("CF0") or p.CFrame end
	-- modelos del set que se mueven
	P.scooter = {} for _, q in ipairs(SET.Scooter:GetDescendants()) do if q:IsA("BasePart") then table.insert(P.scooter, {q, q:GetAttribute("REL")}) end end
	P.auto = {} for _, q in ipairs(SET.Patrullero:GetDescendants()) do if q:IsA("BasePart") then table.insert(P.auto, {q, q:GetAttribute("REL")}) end end
	P.luzR, P.luzA = SET.Patrullero.LuzRoja, SET.Patrullero.LuzAzul
	P.baliza = SET.Caseta.Baliza
	local PR = SET.Props
	P.tel, P.lente = PR.Telefono, PR.Lente
	P.libreta, P.hoja, P.rollo, P.lapiz = PR.Libreta, PR.Hoja, PR.Rollo, PR.Lapiz
	P.pos, P.posPant, P.teclas, P.ticket = PR.POS, PR.PantallaPOS, PR.Teclas, PR.Ticket
	E.focos.Scooter = function() return scooterCF(E._t or 0).Position + V(0.6, 1.4, 0) end
	E.focos.Rueda = function() return scooterCF(E._t or 0) * V(-0.6, 0.6, 0) end
	E.focos.POS = function() return P.pos.Position end
	E.focos.Telefono = function() return P.tel.Position end
	E.focos.Libreta = function() return P.libreta.Position end
	E.focos.Auto = function() return (autoCF(E._t or 0) * CF(0, 3.2, 0)).Position end
	E.calibrar()
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Ch, Ra = A.Max, A.Chavez, A.Ramos
	-- Max en el scooter (mira +X): mano derecha en el puño, izquierda con el teléfono (selfie)
	do
		local sc = CF(SCOOT0)
		local r = raizDe(Mx, SCOOT0 + V(-0.45, 0, 0), V(1, 0, 0), O.Y + DECK_Y)
		local base = {Waist = vv(-4), LeftHip = vv(-6), RightHip = vv(8), LeftKnee = vv(-10), RightKnee = vv(-14)}
		cal.RIDE_BASE = base
		local puno = (sc * CF(1.22, 3.8, 1.05)).Position
		local c = Mx.fk(r, base)
		local cab = c[Mx.m.Head]
		cal.RIDE = suma(suma(base, alcanzar(Mx, r, base, "Right", puno + V(-0.05, 0.12, 0))), alcanzar(Mx, r, base, "Left", (cab * CF(-0.75, -0.05, -1.75)).Position))
		cal.RIDE_MIRA_C = cabeza(Mx, r, cal.RIDE, C0 + V(0, 4.5, 0))
	end
	-- Max de pie frente a los policías
	do
		local r = raizDe(Mx, M0, DM)
		local c = Mx.fk(r, {})
		local cab = c[Mx.m.Head]
		cal.TEL = alcanzar(Mx, r, {}, "Left", (cab * CF(-0.75, -1.55, -1.25)).Position)           -- teléfono filmando
		cal.TEL_MIRA = alcanzar(Mx, r, {}, "Left", (cab * CF(-0.35, -0.9, -1.35)).Position)       -- teléfono para mirarlo
		cal.MIRA_TEL = cabeza(Mx, r, cal.TEL_MIRA, (cab * CF(-0.35, -0.9, -1.35)).Position)
		local D = Mx.m.V_Torso.Size.Z
		local ut = c[Mx.m.UpperTorso]
		cal.BOLSI = suma(alcanzar(Mx, r, {}, "Left", (ut * CF(-0.6, -0.7, -D / 2 - 0.2)).Position, {x0 = -60, x1 = 90}), alcanzar(Mx, r, {}, "Right", (ut * CF(0.6, -0.7, -D / 2 - 0.2)).Position, {x0 = -60, x1 = 90}))
		cal.FEDORA = alcanzar(Mx, r, {}, "Right", (cab * CF(0.7, 0.85, -0.55)).Position)
		cal.CALMA = alcanzar(Mx, r, {}, "Right", (cab * CF(0.7, -1.2, -1.6)).Position)
		cal.SENALA_POS = alcanzar(Mx, r, {}, "Right", M0:Lerp(R2, 0.3) + V(0, 3.1, 0))
		cal.MIRA_C = cabeza(Mx, r, {}, C1 + V(0, 4.6, 0))
		cal.MIRA_R = cabeza(Mx, r, {}, R1 + V(0, 4.5, 0))
		cal.MIRA_R2 = cabeza(Mx, r, {}, R2 + V(0, 4.4, 0))
		cal.MIRA_ATRAS = {Neck = vv(-4, -70), Waist = vv(0, -25)}
		cal.MANO_ARRIBA = alcanzar(Mx, r, {}, "Right", (cab * CF(1.0, 0.1, -1.0)).Position)
	end
	-- Chávez: alto, libreta, escribir, señalar
	do
		local r = raizDe(Ch, C0, V(-1, 0, 0.1))
		local c = Ch.fk(r, {})
		local cab = c[Ch.m.Head]
		cal.ALTO = alcanzar(Ch, r, {}, "Right", (cab * CF(0.55, 0.85, -1.25)).Position)
		local r1 = raizDe(Ch, C1, dirA(C1, M0))
		local c1 = Ch.fk(r1, {})
		local cab1 = c1[Ch.m.Head]
		cal.LIB_POS = r1:ToObjectSpace(cab1 * CF(-0.25, -2.0, -1.05))
		cal.LIBRETA = alcanzar(Ch, r1, {}, "Left", (cab1 * CF(-0.3, -2.05, -1.0)).Position)
		cal.ESCRIBE = alcanzar(Ch, r1, {}, "Right", (cab1 * CF(-0.05, -1.95, -1.1)).Position)
		cal.SENALA_SC = alcanzar(Ch, r1, {}, "Right", SCOOT0 + V(0, 1.5, 0))
		cal.CH_MIRA_M = cabeza(Ch, r1, {}, M0 + V(0, 4.6, 0))
		cal.CH_MIRA_LIB = {Neck = vv(-22, 0)}
	end
	-- Ramos: hablar, POS, señalar la fedora, taparse la cara
	do
		local r = raizDe(Ra, R1, dirA(R1, M0))
		local c = Ra.fk(r, {})
		local cab = c[Ra.m.Head]
		cal.RA_ABRE = alcanzar(Ra, r, {}, "Left", (cab * CF(-1.1, -1.4, -1.0)).Position)
		cal.RA_SENALA_SOMB = alcanzar(Ra, r, {}, "Left", R1 + V(0, 4.4, 0) + ((M0 + V(0, 5.6, 0)) - (R1 + V(0, 4.4, 0))).Unit * 2.3)
		cal.RA_TAPA = alcanzar(Ra, r, {}, "Left", (cab * CF(0.05, 0.05, -0.75)).Position)
		cal.RA_SENALA_TEL = alcanzar(Ra, r, {}, "Left", R1 + V(0, 3.2, 0) + ((M0 + V(-0.5, 2.6, -1.0)) - (R1 + V(0, 3.2, 0))).Unit * 2.0)
		local r2 = raizDe(Ra, R2, dirA(R2, M0))
		local base2 = {Waist = vv(-12), Neck = vv(8)}
		local c2 = Ra.fk(r2, base2)
		local cab2 = c2[Ra.m.Head]
		cal.RA_INCLINA = base2
		cal.POS_MANO = suma(base2, alcanzar(Ra, r2, base2, "Right", (cab2 * CF(0.2, -1.6, -1.45)).Position))
		cal.POS_REL = r2:ToObjectSpace(cab2 * CF(0.2, -1.6, -1.45))
		cal.RA_MIRA_M = cabeza(Ra, r, {}, M0 + V(0, 4.6, 0))
	end
	-- en el scooter huyendo: Chávez adelante (puños), Ramos atrás (manos en los hombros de Chávez)
	do
		local sc = CF(SCOOT0)
		local rc = raizDe(Ch, SCOOT0 + V(0.45, 0, 0), V(1, 0, 0), O.Y + DECK_Y)
		local basec = {Waist = vv(-8), LeftKnee = vv(-12), RightKnee = vv(-12), LeftHip = vv(6), RightHip = vv(6)}
		cal.HUYE_C = suma(suma(basec, alcanzar(Ch, rc, basec, "Right", (sc * CF(1.22, 3.92, 1.05)).Position)), alcanzar(Ch, rc, basec, "Left", (sc * CF(1.22, 3.92, -1.05)).Position))
		cal.HUYE_C_ROOT = sc:ToObjectSpace((plantar(Ch, SCOOT0 + V(0.45, 0, 0), V(1, 0, 0), cal.HUYE_C, nil, O.Y + DECK_Y)))
		local cc = Ch.fk(sc * cal.HUYE_C_ROOT, cal.HUYE_C)
		local ut = cc[Ch.m.UpperTorso]
		local rr = raizDe(Ra, SCOOT0 + V(-1.45, 0, 0), V(1, 0, 0), O.Y + DECK_Y)
		local baser = {Waist = vv(-6), LeftKnee = vv(-8), RightKnee = vv(-8)}
		cal.HUYE_R = suma(suma(baser, alcanzar(Ra, rr, baser, "Right", (ut * CF(0.8, 0.6, 0.85)).Position)), alcanzar(Ra, rr, baser, "Left", (ut * CF(-0.8, 0.6, 0.85)).Position))
		cal.HUYE_R_ROOT = sc:ToObjectSpace((plantar(Ra, SCOOT0 + V(-1.45, 0, 0), V(1, 0, 0), cal.HUYE_R, nil, O.Y + DECK_Y)))
	end
	-- Max sentado al volante del patrullero (pose relativa al auto)
	do
		local car = autoCF(0)
		local seat = car * CF(-0.6, 1.65, -1.2)
		local ang = {LeftHip = vv(84, 0, -4), RightHip = vv(84, 0, 4), LeftKnee = vv(-78), RightKnee = vv(-78), LeftAnkle = vv(-6), RightAnkle = vv(-6), Waist = vv(4)}
		local root = mira(seat.Position, V(1, 0, 0)) * CF(0, Mx.alt, 0)
		local c = Mx.fk(root, ang)
		local mn = minY(Mx, c, {"V_Muslo", "Faldon", "FaldonBorde"})
		-- el muslo se apoya en el asiento; la cadera se corre hacia atrás hasta el respaldo
		root = root + V(0, seat.Position.Y + 0.02 - mn, 0) + V(0.15, 0, 0)
		local vol = car * CF(1.0, 3.4, -1.2) * CFrame.Angles(0, 0, rad(-25))
		local ang2 = suma(suma(ang, alcanzar(Mx, root, ang, "Left", (vol * CF(0, 0.15, -0.55)).Position)), alcanzar(Mx, root, ang, "Right", (vol * CF(0, 0.15, 0.55)).Position))
		cal.SENTADO = ang2
		cal.SENTADO_REL = car:ToObjectSpace(root)
		cal.SENT_MIRA_CAM = cabeza(Mx, root, ang2, (car * CF(1.3, 4.3, 1.0)).Position)
		cal.SENT_MIRA_FRENTE = {Neck = vv(-4, 0)}
	end
	print("CAL listo")
end

-- ================= MAX =================
local function fMax(t)
	local ang = respirar(t, 0)
	local ex = {}
	local root, c
	if t < 6.5 then
		-- en el scooter
		local sc = scooterCF(t)
		local p = sc * V(-0.45, 0, 0)
		ang = suma(ang, cal.RIDE)
		-- frena: se echa atrás; después mira a Chávez
		ang = suma(ang, {Waist = vv(-8 * ven(t, 4.9, 5.3, 5.9, 6.3))})
		ang = hacia(ang, suma(cal.RIDE, cal.RIDE_MIRA_C), u(t, 5.0, 5.5))
		root, c = plantar(A.Max, V(p.X, 0, p.Z), V(1, 0, 0), ang, nil, O.Y + DECK_Y)
		ex.tel = "selfie"
		ex.viento = (t < 5.2) and 1 or 0.3
	elseif t < 55.3 then
		-- se baja (6.5-7.3) y queda frente a los policías
		local p, d = M0, DM
		local fy
		if t < 6.85 then
			-- saltito hacia -Z para bajarse del scooter
			local k = u(t, 6.5, 6.85)
			p = (SCOOT0 + V(-0.45, 0, 0)):Lerp(W(-1.2, 0, 1.9), k)
			fy = O.Y + DECK_Y * (1 - k) + 0.9 * math.sin(math.pi * k) + 0.06 * k
			d = dlerp(V(1, 0, 0), V(-0.3, 0, -1), u(k, 0.6, 1))
			ang = suma(ang, flexion(0.35 * math.sin(math.pi * k)))
		elseif t < 7.45 then
			local q, dd, cam = andar({W(-1.2, 0, 1.9), M0}, 6.85, 7.45, t, 0.6)
			p = q d = dlerp(V(-0.3, 0, -1), DM, u(t, 6.85, 7.4))
			ang = suma(ang, cam)
		end
		local base = hacia(ang, cal.TEL, u(t, 6.6, 7.2))
		ang = base
		-- mira a quien habla
		local mira = cal.MIRA_C
		if t >= 9.4 and t < 14.0 then mira = cal.MIRA_R end
		if t >= 22.2 and t < 33.4 then mira = cal.MIRA_R2 end
		if t >= 33.4 and t < 44.1 then mira = cal.MIRA_R end
		if t >= 44.1 and t < 50.0 then mira = cal.MIRA_C end
		ang = suma(ang, mira)
		-- "¿Mi qué?": cabeza ladeada
		ang = suma(ang, {Neck = vv(0, 0, 10 * ven(t, 8.8, 9.0, 9.4, 9.7))})
		-- busca en los bolsillos (13.3-14.5)
		local kb = ven(t, 13.3, 13.6, 14.3, 14.6)
		if kb > 0 then
			ang = hacia(ang, cal.BOLSI, kb)
			ang = suma(ang, {LeftElbow = vv(8 * math.sin(t * 20) * kb), RightElbow = vv(8 * math.sin(t * 20 + 1) * kb), Neck = vv(-18 * kb)})
		end
		-- "multa": se echa atrás
		ang = suma(ang, {Waist = vv(-5 * ven(t, 18.5, 18.8, 20.0, 20.5))})
		-- "¿Tienen POS para coimas?": señala el POS
		ang = suma(ang, {Neck = vv(-4, 0, -8 * ven(t, 28.6, 28.9, 30.1, 30.4))})
		-- mira el teléfono (inventario 31.9-33.3)
		local kt = ven(t, 31.7, 32.0, 33.2, 33.5)
		ang = hacia(ang, suma(cal.TEL_MIRA, cal.MIRA_TEL), kt)
		-- "La fedora no se negocia": se agarra el ala
		local kf = ven(t, 34.7, 35.0, 36.2, 36.6)
		ang = hacia(ang, cal.FEDORA, kf)
		ang = suma(ang, {Waist = vv(-6 * kf)})
		-- "Tranquilo, jefe": mano en calma, sube y baja
		local kc = ven(t, 38.9, 39.2, 40.6, 41.0)
		ang = hacia(ang, cal.CALMA, kc)
		ang = suma(ang, {RightElbow = vv(8 * math.sin(t * 7) * kc)})
		-- alerta de donación (44.4): mira el teléfono, sorprendido
		local ka = ven(t, 44.4, 44.7, 46.4, 46.8)
		ang = hacia(ang, suma(cal.TEL_MIRA, cal.MIRA_TEL), ka)
		-- se van corriendo: mira atrás (50.0-52.4)
		if t >= 50.0 then
			local km = u(t, 50.0, 50.35) * (1 - u(t, 52.3, 52.7))
			ang = hacia(ang, suma(ang, cal.MIRA_ATRAS), km)
			ang = hacia(ang, cal.MANO_ARRIBA, ven(t, 51.0, 51.25, 51.9, 52.2))
		end
		-- segunda alerta (52.5-55.2)
		ang = hacia(ang, suma(cal.TEL_MIRA, cal.MIRA_TEL), ven(t, 52.5, 52.8, 55.0, 55.3))
		root, c = plantar(A.Max, p, d, ang, nil, fy)
		ex.tel = "mano"
		ex.inventario = kt > 0.3
	else
		-- al volante
		local car = autoCF(t)
		root = car * cal.SENTADO_REL
		ang = suma(cal.SENTADO, respirar(t, 0))
		ang = hacia(ang, suma(cal.SENTADO, cal.SENT_MIRA_CAM), u(t, 57.75, 58.1))
		c = A.Max.fk(root, ang)
		ex.sentado = true
		ex.viento = 0
	end
	return root, c, ex
end

-- ================= CHÁVEZ =================
local function fChavez(t)
	local ang = respirar(t, 1.1)
	local ex = {}
	local p, d = C1, dirA(C1, M0)
	if t < 50.0 then
		if t < 5.6 then
			p, d = C0, V(-1, 0, 0.1)
			ang = hacia(ang, cal.ALTO, u(t, 4.3, 4.6) * (1 - u(t, 5.4, 5.7)))
		elseif t < 6.9 then
			local q, dd, cam = andar({C0, C0 + V(-2.6, 0, -0.4), C1}, 5.6, 6.9, t, 0.9)
			p = q d = dlerp(dd, dirA(C1, M0), u(t, 6.4, 6.9))
			ang = suma(ang, cam)
		end
		ang = hacia(ang, cal.LIBRETA, u(t, 5.7, 6.4))
		ang = suma(ang, cal.CH_MIRA_M)
		-- "Su SOAR": asiente
		ang = suma(ang, {Neck = vv(-7 * ven(t, 8.0, 8.15, 8.3, 8.5))})
		-- escribe la multa (14.9-17.7): mira la libreta
		local ke = ven(t, 14.8, 15.1, 17.5, 17.8)
		ang = hacia(ang, cal.ESCRIBE, ke)
		ang = suma(ang, {RightElbow = vv(6 * math.sin(t * 24) * ke), RightShoulder = vv(0, 0, 3 * math.sin(t * 17) * ke)})
		ang = hacia(ang, suma(ang, cal.CH_MIRA_LIB), ke)
		-- "al depósito": señala el scooter
		ang = hacia(ang, cal.SENALA_SC, ven(t, 20.5, 20.8, 21.7, 22.1))
		-- asiente con Ramos
		ang = suma(ang, {Neck = vv(-6 * (ven(t, 25.8, 25.95, 26.1, 26.3) + ven(t, 31.0, 31.15, 31.3, 31.5)))})
		-- "Chávez." (46.6): se pone firme; "Ahora." (49.6): suelta la libreta
		local kf = u(t, 46.6, 46.8)
		ang = suma(ang, {Waist = vv(5 * kf), Neck = vv(6 * kf)})
		ang = hacia(ang, {LeftShoulder = V(), LeftElbow = vv(10)}, u(t, 49.6, 49.8))
		ex.lib = (t < 6.0) and "nada" or ((t < 49.62) and "mano" or "cae")
		if t >= 48.3 then ang = suma(ang, {LeftShoulder = vv(0, 0, 1.5 * math.sin(t * 50)), RightShoulder = vv(0, 0, 1.5 * math.sin(t * 47))}) end -- tiembla
		local root, c = plantar(A.Chavez, p, d, ang)
		return root, c, ex
	end
	if t < 50.9 then return nil, nil, {lib = "cae"} end
	-- huyen en el scooter
	local root = scooterCF(t) * cal.HUYE_C_ROOT
	ang = suma(cal.HUYE_C, respirar(t, 1.1))
	ex.lib = "cae"
	return root, A.Chavez.fk(root, ang), ex
end

-- ================= RAMOS =================
local function fRamos(t)
	local ang = respirar(t, 2.3)
	local ex = {}
	local p, d = R1, dirA(R1, M0)
	if t < 50.0 then
		if t < 6.4 then p, d = R0, V(-0.3, 0, 1)
			ang = suma(ang, {Neck = vv(0, -20 * u(t, 4.3, 4.8))})
		elseif t < 9.4 then
			local q, dd, cam = andar({R0, W(8.6, 0, -5.0), R1}, 6.4, 9.4, t, 1)
			p = q d = dlerp(dd, dirA(R1, M0), u(t, 9.0, 9.4))
			ang = suma(ang, cam)
		end
		if t >= 9.0 then ang = suma(ang, cal.RA_MIRA_M) end
		-- explica (9.6-13.4): mano abierta
		ang = hacia(ang, cal.RA_ABRE, ven(t, 9.7, 10.0, 12.9, 13.3))
		ang = suma(ang, {LeftElbow = vv(10 * math.sin(t * 6) * ven(t, 9.7, 10.0, 12.9, 13.3))})
		-- mira a ambos lados (21.9-22.7)
		ang = suma(ang, {Neck = vv(0, 38 * math.sin((t - 21.9) * math.pi * 2.5) * ven(t, 21.9, 22.05, 22.6, 22.75))})
		-- se acerca e inclina (22.7-23.3) y vuelve (35.4-35.9)
		local kc = u(t, 22.7, 23.3) * (1 - u(t, 32.9, 33.4))
		if kc > 0 then
			p = R1:Lerp(R2, kc) d = dirA(p, M0)
			ang = suma(ang, {Waist = vv(-12 * kc), Neck = vv(8 * kc)})
			if (t > 22.7 and t < 23.3) or (t > 32.9 and t < 33.4) then ang = suma(ang, caminar((t - 22.7) * 10, 0.4)) end
		end
		-- POS (24.9-31.9)
		local kp = u(t, 24.8, 25.3) * (1 - u(t, 33.2, 33.6))
		ang = hacia(ang, cal.POS_MANO, kp)
		ex.pos = (t >= 24.95 and t < 33.4) and "mano" or ((t >= 33.4 and t < 49.62) and "funda" or "nada")
		if t >= 49.62 then ex.pos = "cae" end
		-- señala la fedora (33.5-34.8)
		ang = hacia(ang, cal.RA_SENALA_SOMB, ven(t, 33.5, 33.8, 34.6, 34.9))
		-- ve la cámara y se tapa la cara (36.6-38.9)
		ang = hacia(ang, cal.RA_SENALA_TEL, ven(t, 36.6, 36.8, 37.2, 37.4))
		ang = hacia(ang, cal.RA_TAPA, ven(t, 37.3, 37.6, 38.8, 39.2))
		-- "Ah. Una persona no es nadie": se relaja, hombros
		ang = suma(ang, {LeftShoulder = vv(0, 0, -8 * ven(t, 42.0, 42.2, 42.5, 42.8)), RightShoulder = vv(0, 0, 8 * ven(t, 42.0, 42.2, 42.5, 42.8))})
		-- "Ramos." (47.46): se pone firme
		local kf = u(t, 47.46, 47.66)
		ang = suma(ang, {Waist = vv(6 * kf), Neck = vv(5 * kf)})
		if t >= 48.3 then ang = suma(ang, {LeftShoulder = vv(0, 0, 1.5 * math.sin(t * 46)), RightShoulder = vv(0, 0, 1.5 * math.sin(t * 52))}) end
		local root, c = plantar(A.Ramos, p, d, ang)
		return root, c, ex
	end
	if t < 50.9 then return nil, nil, {pos = "cae"} end
	local root = scooterCF(t) * cal.HUYE_R_ROOT
	ang = suma(cal.HUYE_R, respirar(t, 2.3))
	return root, A.Ramos.fk(root, ang), {pos = "cae"}
end

-- ================= ropa de Max (gabardina y bufanda con viento) =================
local function ropa(cfs, t, a)
	local Mx = A.Max
	a = math.clamp(a + 0.25 * math.sin(t * 9) * math.min(1, math.abs(a)), -1.2, 1.2)
	for _, nm in ipairs({"Faldon", "FaldonBorde"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] if c then
				local h = (nm == "Faldon") and p.Size.Y / 2 or (0.9 / 2 + 0.47)
				cfs[p] = c * CF(0, h, 0) * CFrame.Angles(rad(22 * a), 0, 0) * CF(0, -h, 0)
			end
		end
	end
	for _, nm in ipairs({"BufandaPunta", "BufandaAtras", "Fleco0", "Fleco1", "Fleco2", "Fleco3"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] local b = Mx.por["BufandaPunta"] and Mx.por["BufandaPunta"][1]
			if nm == "BufandaAtras" then b = p end
			if c and b and cfs[b] and (c.Position - cfs[b].Position).Magnitude < 1.2 then
				local piv = cfs[b] * CF(0, b.Size.Y / 2, 0)
				local rot = CFrame.Angles(rad(55 * a), 0, rad(10 * math.sin(t * 13) * a))
				cfs[p] = piv * rot * piv:ToObjectSpace(c)
			end
		end
	end
end

-- ================= aplicar =================
local function caer(cf0, t, t0, yfin)
	local s = math.max(0, t - t0)
	local y = cf0.Position.Y - 0.5 * 40 * s * s
	if y <= yfin then
		return CF(V(cf0.Position.X, yfin, cf0.Position.Z)) * CFrame.Angles(0, rad(30), 0) * CFrame.Angles(rad(90), 0, 0), true
	end
	return CF(V(cf0.Position.X, y, cf0.Position.Z)) * (cf0 - cf0.Position) * CFrame.Angles(rad(s * 300), 0, rad(s * 120)), false
end
function E.aplicar(t)
	E._t = t
	-- MAX
	local rM, cM, exM = fMax(t)
	ropa(cM, t, exM.viento or 0)
	A.Max.poner(cM)
	-- POLICÍAS
	local rC, cC, exC = fChavez(t)
	A.Chavez.poner(cC)
	local rR, cR, exR = fRamos(t)
	A.Ramos.poner(cR)
	-- SCOOTER
	local sc = scooterCF(t)
	local giro = CFrame.Angles(0, 0, 0)
	local lst, cfl = {}, {}
	for i, x in ipairs(P.scooter) do lst[i] = x[1] cfl[i] = sc * CF(0, 0.62, 0) * CF(0, -0.62, 0) * (CF(-0.1, 0.62, 0) * x[2]) end
	workspace:BulkMoveTo(lst, cfl, Enum.BulkMoveMode.FireCFrameChanged)
	-- PATRULLERO
	local car = autoCF(t)
	local lst2, cfl2 = {}, {}
	for i, x in ipairs(P.auto) do lst2[i] = x[1] cfl2[i] = car * CF(0, 1, 0) * x[2] end
	workspace:BulkMoveTo(lst2, cfl2, Enum.BulkMoveMode.FireCFrameChanged)
	-- luces que destellan (rojo/azul alternado)
	local fase = (t * 3.2) % 1
	local rojo = fase < 0.5
	P.luzR.Color = rojo and C3(255, 40, 40) or C3(90, 20, 20) P.luzR.Luz.Brightness = rojo and 3 or 0
	P.luzA.Color = rojo and C3(20, 30, 90) or C3(40, 90, 255) P.luzA.Luz.Brightness = rojo and 0 or 3
	P.baliza.Color = (((t * 1.6) % 1) < 0.5) and C3(40, 90, 255) or C3(20, 30, 70)
	-- TELÉFONO de Max (pantalla hacia su cara)
	if exM.tel then
		local mano = cM[A.Max.m.LeftHand]
		local cab = cM[A.Max.m.Head].Position
		local pos = (mano * CF(0, -0.35, 0)).Position
		local cf = CFrame.lookAt(pos, cab)
		P.tel.CFrame = cf
		P.lente.CFrame = cf * CF(0.12, 0.3, 0.06)
	else P.tel.CFrame = FUERA P.lente.CFrame = FUERA end
	local pan = P.tel.Pantalla.Frame
	pan.Inventario.Visible = exM.inventario and true or false
	-- LIBRETA, HOJA, ROLLO, LÁPIZ (Chávez)
	local suelo = O.Y + 0.08
	if exC.lib == "mano" and cC then
		local rootC = cC[A.Chavez.root]
		local lib = rootC * cal.LIB_POS * CFrame.Angles(rad(-55), 0, 0)
		P.libreta.CFrame = lib P.hoja.CFrame = lib * CF(0, 0, -0.08)
		P._libCF = lib
		local mano = cC[A.Chavez.m.RightHand]
		P.lapiz.CFrame = mano * CF(0, -0.45, 0) * CFrame.Angles(rad(-30), 0, 0)
		-- el rollo de la multa se desenrolla hasta el piso (16.3-17.4) y se rompe (21.9)
		local k = lin(t, 16.3, 17.4)
		if k > 0 and t < 21.9 then
			local top = (lib * CF(0, -0.47, -0.08)).Position
			local L = math.max(0.05, (top.Y - suelo) * k)
			P.rollo.Size = V(0.62, L, 0.02)
			P.rollo.CFrame = CF(top - V(0, L / 2, 0)) * (lib - lib.Position):Lerp(CF(), 0.85)
		else P.rollo.CFrame = FUERA end
	elseif exC.lib == "cae" then
		local base = P._libCF or CF(C1 + V(0, 3, 0))
		local cf = caer(base, t, 49.62, suelo + 0.07)
		P.libreta.CFrame = cf P.hoja.CFrame = cf * CF(0, 0, -0.08)
		local lp = caer(base * CF(0.6, 0.2, 0), t, 49.66, suelo + 0.05)
		P.lapiz.CFrame = lp
		P.rollo.CFrame = FUERA
	else P.libreta.CFrame = FUERA P.hoja.CFrame = FUERA P.lapiz.CFrame = FUERA P.rollo.CFrame = FUERA end
	-- POS (Ramos)
	local function ponerPOS(cf)
		P.pos.CFrame = cf
		P.posPant.CFrame = cf * CF(0, 0.22, -0.16)
		P.teclas.CFrame = cf * CF(0, -0.22, -0.16)
		local kt = lin(t, 26.9, 27.6)
		if t >= 26.9 and t < 33.4 then P.ticket.Size = V(0.36, 0.05 + 0.5 * kt, 0.02) P.ticket.CFrame = cf * CF(0, 0.53 + 0.25 * kt, 0.05) else P.ticket.CFrame = FUERA end
	end
	if exR.pos == "mano" and cR then
		local mano = cR[A.Ramos.m.RightHand]
		local cab = cM[A.Max.m.Head].Position
		local pos = (mano * CF(0, -0.45, 0)).Position
		local cf = CFrame.lookAt(pos, cab) * CFrame.Angles(rad(-15), 0, 0)
		ponerPOS(cf) P._posCF = cf
	elseif exR.pos == "funda" and cR then
		local lt = cR[A.Ramos.m.LowerTorso]
		ponerPOS(lt * CF(1.15, -0.2, 0) * CFrame.Angles(0, rad(90), 0))
		P._posCF = P.pos.CFrame
	elseif exR.pos == "cae" then
		local base = P._posCF or CF(R1 + V(0, 2.5, 0))
		ponerPOS((caer(base, t, 49.66, suelo + 0.15)))
		P.ticket.CFrame = FUERA
	else ponerPOS(FUERA) P.ticket.CFrame = FUERA end
	E._cM, E._cC, E._cR = cM, cC, cR
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "feliz"}, {4.6, "Max", "sorpresa"}, {6.2, "Max", "normal"}, {8.8, "Max", "sospecha"}, {13.3, "Max", "preocupado"},
	{18.6, "Max", "sorpresa"}, {20.4, "Max", "preocupado"}, {28.6, "Max", "sospecha"}, {31.8, "Max", "preocupado"}, {34.7, "Max", "decidido"},
	{38.9, "Max", "feliz"}, {42.2, "Max", "normal"}, {44.4, "Max", "sorpresa"}, {47.0, "Max", "feliz"}, {50.0, "Max", "sorpresa"},
	{51.0, "Max", "preocupado"}, {52.6, "Max", "sorpresa"}, {54.3, "Max", "preocupado"}, {55.3, "Max", "decidido"}, {57.9, "Max", "feliz"},
	{0, "Chavez", "sospecha"}, {6.3, "Chavez", "normal"}, {14.6, "Chavez", "decidido"}, {22.2, "Chavez", "sospecha"}, {36.6, "Chavez", "preocupado"},
	{42.0, "Chavez", "normal"}, {45.0, "Chavez", "sorpresa"}, {46.6, "Chavez", "miedo"},
	{0, "Ramos", "feliz"}, {21.9, "Ramos", "sospecha"}, {24.9, "Ramos", "feliz"}, {33.4, "Ramos", "sospecha"}, {36.6, "Ramos", "sorpresa"},
	{37.4, "Ramos", "preocupado"}, {42.0, "Ramos", "feliz"}, {45.0, "Ramos", "sorpresa"}, {47.46, "Ramos", "miedo"},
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
			if habla then
				R.Boca.Tapa.Visible = k < 0.15
				R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
				R.Boca.Rotation = 0
				a._hablo = true
			elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "normal") end
		end
	end
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación (tarde soleada) =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Coima") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Coima" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	L.ClockTime = 16.3 L.GeographicLatitude = 35
	L.Brightness = 3.2 L.ExposureCompensation = 0.1 L.ShadowSoftness = 0.08
	L.Ambient = C3(70, 75, 95) L.OutdoorAmbient = C3(118, 124, 145) L.ColorShift_Top = C3(255, 236, 205)
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	cc.Enabled = true cc.Saturation = 0.22 cc.Contrast = 0.16 cc.Brightness = 0 cc.TintColor = C3(255, 247, 236)
	if E._bloom then E._bloom.Intensity = 0.4 E._bloom.Threshold = 1.6 E._bloom.Size = 24 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
	if E._sky then pcall(function() E._sky.StarCount = 0 E._sky.CelestialBodiesShown = true end) end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Caseta, SET.Conos, SET.Relleno, SET.Patrullero}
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
	local opS = OverlapParams.new() opS.FilterType = Enum.RaycastFilterType.Include opS.FilterDescendantsInstances = {SET.Scooter}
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
				local sentado = (x.n == "Max" and t >= 55.3)
				if not sentado then
					for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.SetCoima.", ""), t) end
					-- el scooter solo cuenta para quien no va montado
					local montado = (x.n == "Max" and t < 6.6) or (x.n ~= "Max" and t >= 50.9)
					if not montado then for _, q in ipairs(workspace:GetPartsInPart(x.q, opS)) do nota(x.q.Name .. " x Scooter." .. q.Name, t) end end
				end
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

-- ================= miniatura (pose propia, no es un cuadro del video) =================
-- Max con el teléfono, sorprendido; Ramos le muestra el POS; Chávez con la libreta. Cámara baja.
function E.miniatura()
	E.aplicar(26.0) E.luz(26.0)
	pcall(Caras.poner, A.Max.m, "sorpresa") pcall(Caras.poner, A.Ramos.m, "feliz") pcall(Caras.poner, A.Chavez.m, "sospecha")
	local cab = E._cM[A.Max.m.Head].Position
	return CFrame.lookAt(cab + V(2.6, -1.2, 4.6), cab + V(1.4, -1.0, -1.5))
end
return E
