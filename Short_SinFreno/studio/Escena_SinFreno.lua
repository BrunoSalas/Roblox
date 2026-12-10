-- Escena del short "Max no tiene freno" (ModuleScript ReplicatedStorage/ShortSinFreno/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas), mismo sistema que "When the police ask for Robux".
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminación.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local CARP = RS:WaitForChild("ShortSinFreno")
local Ruta = require(CARP:WaitForChild("Ruta"))
local O = Ruta.O
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 31.0
local SET = workspace:WaitForChild("SetSinFreno")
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
	if nombres then
		for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	else
		for _, p in ipairs(R.partes) do if p ~= R.root and cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end
	end
	return mn
end
local PIES = {"Suela", "V_Pie"}

-- ================= poses =================
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end return r end
local function sobre(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = y end return r end
local function escalar(a, k) local r = {} for n, x in pairs(a) do r[n] = x * k end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
-- correr: piernas largas, rodillas muy dobladas (sin brazos: los pone la pose "naruto")
local function correr(fase, amp)
	local s, c = math.sin(fase), math.cos(fase)
	return {LeftHip = vv(48 * s * amp), RightHip = vv(-48 * s * amp),
		LeftKnee = vv(-(0.5 + 0.5 * c) * 75 * amp), RightKnee = vv(-(0.5 - 0.5 * c) * 75 * amp),
		LeftAnkle = vv(10 * s * amp), RightAnkle = vv(-10 * s * amp)}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end
local function flexion(k) return {LeftHip = vv(55 * k), RightHip = vv(55 * k), LeftKnee = vv(-90 * k), RightKnee = vv(-90 * k), LeftAnkle = vv(35 * k), RightAnkle = vv(35 * k), Waist = vv(-14 * k)} end
-- signos (se verifican en la vista previa): inclinarse adelante = Waist negativo (como flexion)
local ADELANTE = -1

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}
local NOMBRES = {"Max", "Leo"}

-- ================= marcas (local) =================
local MAX_INI = W(-1.5, 0, -0.4)                  -- Max mira el botón
local BOTON = W(-1.5, 0, 2.5)
local BOTON_Y = O.Y + 0.73
local MURO_Z = -8.0
local CHOQUE = W(1.5, 0, -6.9)                   -- pies de Max pegado al muro
local MAX_FIN = W(2.0, 0, -5.8)                   -- de pie después de levantarse
local LEO0 = W(5.8, 0, -2.2)
local LEO1 = W(5.8, 0, -3.6)
local PUERTA = W(0, 0, 14)
local function dirA(a, b) return plano(b - a).Unit end
E.marcas = {MAX_INI = MAX_INI, BOTON = BOTON, CHOQUE = CHOQUE, MAX_FIN = MAX_FIN, LEO0 = LEO0, LEO1 = LEO1}

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Max", 0.30, "5969545949641067425775223200000019810796377797666657625765421"},
	{"Leo", 4.80, "4997114321000000499820431100000388763775706985311596532"},
	{"Max", 7.70, "9515996567724757863542"},
	{"Max", 10.00, "52199656772476784452"},
	{"Max", 12.60, "9560696595549841684478754421"},
	{"Max", 14.60, "6987948864100000079989458864100000499768850696543"},
	{"Max", 22.40, "3994079520954757776643"},
	{"Leo", 23.90, "89755650159889338658843067475459821121"},
	{"Max", 26.30, "87149766978835889550568597487526403531"},
	{"Max", 28.70, "5973198859369178868964875334"},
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
	for x = rango.x0 or -60, rango.x1 or 180, 15 do for z = -90, 90, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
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
-- giro hacia atrás alrededor de los pies (ang en grados; positivo = de espaldas)
local function volcar(R, pies, d, ang, k, fy)
	local piv = mira(pies, d)
	local root0 = piv * CF(0, R.alt, 0)
	local root = piv * CFrame.Angles(rad(k), 0, 0) * piv:ToObjectSpace(root0)
	local c = R.fk(root, ang)
	local mn = minY(R, c)
	local f = fy or piso(pies.X, pies.Z)
	if mn < f + 0.01 then root = root + V(0, f + 0.01 - mn, 0) c = R.fk(root, ang) end
	return root, c
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresSinFreno") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresSinFreno" F.Parent = destino
	E.carpeta = F
	local src = CARP:WaitForChild("Reparto")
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
	local PR = SET.Props
	P.vaso, P.pajita, P.chispas, P.estela = PR.Vaso, PR.Pajita, PR.Chispas, PR.Estela
	P.grieta = {} for _, q in ipairs(SET.Lobby.Grieta:GetChildren()) do table.insert(P.grieta, q) end
	P.plato = SET.Lobby.Boton.Plato
	P.barra = SET.Obstaculos.Barra
	P.checks = {}
	for i = 1, #Ruta.CHECKS do P.checks[i] = SET.Banderas["Check" .. i] end
	P.final = SET.Banderas.CheckFinal
	P.finalPartes = {}
	for _, q in ipairs(P.final:GetChildren()) do if q:IsA("BasePart") then P.finalPartes[q.Name] = {q, q:GetAttribute("CF0")} end end
	E.focos.MaxPies = function() local r = E._rootM return r and (r * CF(0, -A.Max.alt + 0.6, 0)).Position end
	E.focos.Boton = function() return BOTON + V(0, 0.8, 0) end
	E.focos.Muro = function() return W(1.5, 3.3, MURO_Z) end
	E.focos.Bandera = function() return P.final.Mastil.Position end
	for i = 1, #Ruta.CHECKS do E.focos["Check" .. i] = function() return P.checks[i].Tela.Position end end
	E.calibrar()
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Le = A.Max, A.Leo
	do
		local r = raizDe(Mx, MAX_INI, V(0, 0, 1))
		local c = Mx.fk(r, {})
		local cab = c[Mx.m.Head]
		cal.MIRA_BOTON = cabeza(Mx, r, {}, BOTON + V(0, 0.7, 0))
		cal.MIRA_LEO_INI = cabeza(Mx, r, {}, LEO0 + V(0, 4.5, 0))
		cal.SENALA_BOTON = alcanzar(Mx, r, {}, "Right", BOTON + V(0.3, 2.2, -0.6))
		cal.MANOS_CADERA = suma(alcanzar(Mx, r, {}, "Left", (c[Mx.m.LowerTorso] * CF(-1.05, 0.2, 0)).Position, {x0 = -60, x1 = 60}),
			alcanzar(Mx, r, {}, "Right", (c[Mx.m.LowerTorso] * CF(1.05, 0.2, 0)).Position, {x0 = -60, x1 = 60}))
		-- correr "naruto": brazos rectos hacia atrás
		local lean = {Waist = vv(ADELANTE * 22)}
		local cl = Mx.fk(r, lean)
		local ut = cl[Mx.m.UpperTorso]
		cal.NARUTO = suma(lean, suma(alcanzar(Mx, r, lean, "Left", (ut * CF(-1.0, -1.2, 2.6)).Position, {x0 = -120, x1 = 60}),
			alcanzar(Mx, r, lean, "Right", (ut * CF(1.0, -1.2, 2.6)).Position, {x0 = -120, x1 = 60})))
		-- frenar: echado atrás, brazos arriba agitándose
		local atras = {Waist = vv(-ADELANTE * 16)}
		local ca = Mx.fk(r, atras)
		local cab2 = ca[Mx.m.Head]
		cal.FRENO = suma(atras, suma(alcanzar(Mx, r, atras, "Left", (cab2 * CF(-1.6, 1.4, 0.2)).Position), alcanzar(Mx, r, atras, "Right", (cab2 * CF(1.6, 1.4, 0.2)).Position)))
		-- arrancar la bandera: mano derecha a la derecha, a la altura del pecho
		cal.AGARRA = alcanzar(Mx, r, atras, "Right", (ca[Mx.m.UpperTorso] * CF(3.2, 0.2, -0.3)).Position)
		cal.LLEVA = alcanzar(Mx, r, atras, "Right", (ca[Mx.m.UpperTorso] * CF(1.6, 1.6, 0.6)).Position)
		-- estrella contra el muro (mira -Z): manos arriba a los lados, en el plano del muro
		local rc = raizDe(Mx, CHOQUE, V(0, 0, -1))
		local cc = Mx.fk(rc, {})
		local cabc = cc[Mx.m.Head]
		cal.ESTRELLA = suma(alcanzar(Mx, rc, {}, "Left", (cabc * CF(-1.9, 0.0, 0.4)).Position), alcanzar(Mx, rc, {}, "Right", (cabc * CF(1.9, 0.0, 0.4)).Position))
		-- de pie al final (mira +Z): sombrero, pulgar, mirar a Leo, mirar a cámara
		local rf = raizDe(Mx, MAX_FIN, V(0, 0, 1))
		local cf_ = Mx.fk(rf, {})
		local cabf = cf_[Mx.m.Head]
		cal.FEDORA = alcanzar(Mx, rf, {}, "Right", (cabf * CF(0.7, 0.85, -0.55)).Position)
		cal.PULGAR = alcanzar(Mx, rf, {}, "Right", (cabf * CF(0.55, -0.5, -1.9)).Position)
		cal.SENALA_CAM = alcanzar(Mx, rf, {}, "Right", (cabf * CF(0.3, -0.3, -2.4)).Position)
		cal.FIN_MIRA_LEO = cabeza(Mx, rf, {}, LEO1 + V(0, 4.6, 0))
		cal.FIN_MIRA_ATRAS = cabeza(Mx, rf, {}, W(1.5, 5.6, -8))
	end
	do
		local r = raizDe(Le, LEO0, dirA(LEO0, MAX_INI))
		local c = Le.fk(r, {})
		local cab = c[Le.m.Head]
		cal.VASO = alcanzar(Le, r, {}, "Right", (c[Le.m.UpperTorso] * CF(0.55, -0.8, -0.9)).Position)
		cal.SORBO = alcanzar(Le, r, {}, "Right", (cab * CF(0.15, -0.55, -0.75)).Position)
		cal.LEO_MIRA_MAX = cabeza(Le, r, {}, MAX_INI + V(0, 4.4, 0))
		cal.LEO_MIRA_PUERTA = cabeza(Le, r, {}, PUERTA + V(0, 3.5, 0))
		cal.LEO_GRITA = alcanzar(Le, r, {}, "Left", (cab * CF(-0.4, -0.1, -0.7)).Position)
		cal.LEO_MIRA_MURO = cabeza(Le, r, {}, W(1.5, 3.5, MURO_Z))
		local r1 = raizDe(Le, LEO1, dirA(LEO1, MAX_FIN))
		local c1 = Le.fk(r1, {})
		local cab1 = c1[Le.m.Head]
		cal.VASO1 = alcanzar(Le, r1, {}, "Right", (c1[Le.m.UpperTorso] * CF(0.55, -0.8, -0.9)).Position)
		cal.OFRECE = alcanzar(Le, r1, {}, "Right", (MAX_FIN + V(0, 3.0, 0)):Lerp(c1[Le.m.UpperTorso].Position, 0.45))
		cal.SORBO1 = alcanzar(Le, r1, {}, "Right", (cab1 * CF(0.15, -0.55, -0.75)).Position)
		cal.ABRE1 = alcanzar(Le, r1, {}, "Left", (cab1 * CF(-1.2, -1.4, -1.0)).Position)
		cal.LEO1_MIRA_MAX = cabeza(Le, r1, {}, MAX_FIN + V(0, 4.4, 0))
		cal.LEO1_MIRA_SUELO = cabeza(Le, r1, {}, W(1.5, 0.8, -4.5))
	end
	print("CAL listo")
end

-- ================= MAX =================
local T_SALE, T_FRENO, T_CHOQUE = Ruta.T_SALE, Ruta.T_FRENO, Ruta.T_CHOQUE
local T_DESPEGA, T_SUELO, T_TUMBADO, T_ARRIBA, T_GIRA = 18.6, 19.15, 19.55, 21.5, 22.1
local function fMax(t)
	local ang = respirar(t, 0)
	local ex = {viento = 0}
	local root, c
	if t < 3.4 then
		-- mira el botón, después a Leo, se frota las manos (manos a la cadera)
		ang = suma(ang, cal.MIRA_BOTON)
		ang = hacia(ang, sobre(ang, cal.MIRA_LEO_INI), ven(t, 1.6, 1.9, 2.6, 2.9))
		ang = hacia(ang, suma(ang, cal.MANOS_CADERA), ven(t, 0.2, 0.6, 2.6, 3.1))
		root, c = plantar(A.Max, MAX_INI, V(0, 0, 1), ang)
	elseif t < T_SALE then
		-- dos pasos al botón (sube al plato)
		local q, dd, cam = andar({MAX_INI, BOTON}, 3.4, T_SALE, t, 0.9)
		ang = suma(ang, cam)
		ang = suma(ang, cal.MIRA_BOTON)
		local fy = (q - BOTON).Magnitude < 2.6 and BOTON_Y or nil
		root, c = plantar(A.Max, q, V(0, 0, 1), ang, nil, fy)
	elseif t < T_CHOQUE then
		local s = Ruta.sAt(t)
		local p, d = Ruta.pos(s)
		local wp = W(p.X, 0, p.Z)
		local k0 = u(t, T_SALE, T_SALE + 0.45)
		-- carrera
		local run = suma(correr(s * 0.62, 1), cal.NARUTO)
		ang = hacia(ang, suma(ang, run), k0)
		local salto, ks = Ruta.altura(t)
		if ks then ang = hacia(ang, suma(ang, flexion(0.55)), math.sin(math.pi * ks)) end
		-- "...esto es un problema": mira adelante, sin naruto
		-- freno: echado atrás, pies fijos, brazos agitándose
		local kf = u(t, T_FRENO, T_FRENO + 0.35)
		if kf > 0 then
			local fr = suma(cal.FRENO, {LeftHip = vv(-38), RightHip = vv(12), LeftKnee = vv(-8), RightKnee = vv(-45),
				LeftShoulder = vv(0, 0, 18 * math.sin(t * 17)), RightShoulder = vv(0, 0, -18 * math.sin(t * 19))})
			ang = hacia(ang, suma(respirar(t, 0), fr), kf)
			-- agarra la bandera
			local ka = ven(t, Ruta.T_AGARRA - 0.35, Ruta.T_AGARRA - 0.05, Ruta.T_AGARRA + 0.25, Ruta.T_AGARRA + 0.6)
			ang = hacia(ang, sobre(ang, cal.AGARRA), ka)
			if t > Ruta.T_AGARRA + 0.25 then ang = hacia(ang, sobre(ang, cal.LLEVA), u(t, Ruta.T_AGARRA + 0.25, Ruta.T_AGARRA + 0.6)) end
		end
		local fy = ((wp - BOTON).Magnitude < 2.6) and BOTON_Y or nil
		root, c = plantar(A.Max, wp, d, ang, nil, fy)
		if salto > 0 then root = root + V(0, salto, 0) c = A.Max.fk(root, ang) end
		ex.viento = 1
		ex.corre = true
		ex.chispas = kf > 0.5
		ex.dir = d
	elseif t < T_SUELO then
		-- pegado al muro en estrella; resbala hacia abajo
		ang = suma(cal.ESTRELLA, {LeftHip = vv(0, 0, -12), RightHip = vv(0, 0, 12)})
		local alto = 0.5 * (1 - u(t, T_DESPEGA, T_SUELO))
		local temblor = (t < T_CHOQUE + 0.35) and 0.08 * math.sin(t * 90) * (1 - lin(t, T_CHOQUE, T_CHOQUE + 0.35)) or 0
		root, c = plantar(A.Max, CHOQUE + V(temblor, 0, 0), V(0, 0, -1), ang, nil, nil)
		root = root + V(0, alto, 0) c = A.Max.fk(root, ang)
		ex.pegado = true
	elseif t < T_ARRIBA then
		-- cae de espaldas, queda tumbado y se levanta
		ang = hacia(suma(cal.ESTRELLA, {LeftHip = vv(0, 0, -12), RightHip = vv(0, 0, 12)}), {}, u(t, 20.6, 21.3))
		local k = 88 * u(t, T_SUELO, T_TUMBADO) * (1 - u(t, 20.5, T_ARRIBA))
		if t > T_TUMBADO and t < 20.5 then k = 88 + 2 * math.sin((t - T_TUMBADO) * 18) * (1 - lin(t, T_TUMBADO, 20.0)) end
		root, c = volcar(A.Max, CHOQUE, V(0, 0, -1), ang, k)
		ex.tumbado = k > 45
	else
		-- de pie: gira hacia la cámara, se acomoda el sombrero, pulgar arriba, mira a Leo, pregunta
		local d = dlerp(V(0, 0, -1), V(0.25, 0, 1), u(t, T_ARRIBA + 0.25, T_GIRA))
		local p = CHOQUE:Lerp(MAX_FIN, u(t, T_ARRIBA - 0.1, T_ARRIBA + 0.45))
		if t < T_GIRA + 0.1 then ang = suma(ang, caminar((t - T_ARRIBA) * 9, 0.5 * ven(t, T_ARRIBA, T_ARRIBA + 0.1, T_GIRA - 0.1, T_GIRA))) end
		ang = hacia(ang, suma(ang, cal.FEDORA), ven(t, 22.0, 22.2, 22.4, 22.6))
		ang = hacia(ang, suma(ang, cal.PULGAR), ven(t, 22.5, 22.75, 23.6, 23.9))
		ang = hacia(ang, suma(ang, cal.FIN_MIRA_LEO), ven(t, 23.8, 24.1, 25.8, 26.1))
		ang = hacia(ang, suma(ang, cal.FIN_MIRA_ATRAS), ven(t, 25.0, 25.3, 25.7, 26.0))
		ang = hacia(ang, suma(ang, cal.SENALA_CAM), ven(t, 27.3, 27.6, 28.2, 28.5))
		ang = hacia(ang, suma(ang, cal.SENALA_CAM), ven(t, 29.2, 29.5, 30.6, 31.0))
		root, c = plantar(A.Max, p, d, ang)
	end
	E._rootM = root
	return root, c, ex
end

-- ================= LEO =================
local function fLeo(t)
	local ang = respirar(t, 1.3)
	local ex = {vaso = true}
	local p, d = LEO0, dirA(LEO0, MAX_INI)
	if t < 20.0 then
		ang = suma(ang, cal.VASO)
		ang = hacia(ang, suma(respirar(t, 1.3), cal.SORBO), ven(t, 2.4, 2.7, 3.2, 3.5))
		ex.sorbe = ven(t, 2.4, 2.7, 3.2, 3.5) > 0.5
		-- mira a Max; cuando sale disparado gira todo el cuerpo hacia la puerta; al volver, hacia el muro
		d = dlerp(dlerp(dirA(LEO0, MAX_INI), dirA(LEO0, PUERTA), u(t, 4.1, 4.55)), dirA(LEO0, CHOQUE), u(t, 17.0, 17.4))
		ang = suma(ang, escalar(cal.LEO_MIRA_MAX, 1 - u(t, 4.1, 4.45)))
		if t > 4.1 and t < 4.6 then ang = suma(ang, caminar((t - 4.1) * 12, 0.35 * ven(t, 4.1, 4.2, 4.45, 4.6))) end
		-- grita a la puerta con la mano en la boca
		ang = hacia(ang, suma(ang, cal.LEO_GRITA), ven(t, 4.7, 5.0, 7.4, 7.8))
		ang = suma(ang, {Waist = vv(ADELANTE * 6 * ven(t, 4.7, 5.0, 7.4, 7.8))})
		-- se encoge con el golpe
		ang = suma(ang, {Waist = vv(-ADELANTE * 8 * ven(t, 17.6, 17.7, 18.2, 18.8))})
	elseif t < 21.4 then
		local q, dd, cam = andar({LEO0, LEO1}, 20.0, 21.4, t, 0.8)
		p = q d = dlerp(dirA(LEO0, CHOQUE), dirA(LEO1, MAX_FIN), u(t, 20.0, 21.2))
		ang = suma(suma(ang, cam), cal.VASO1)
		ang = suma(ang, cal.LEO1_MIRA_SUELO)
	else
		p, d = LEO1, dirA(LEO1, MAX_FIN)
		ang = suma(ang, cal.VASO1)
		ang = hacia(ang, suma(respirar(t, 1.3), cal.OFRECE), ven(t, 21.4, 21.7, 22.3, 22.6))
		local mira = hacia(cal.LEO1_MIRA_SUELO, cal.LEO1_MIRA_MAX, u(t, 21.2, 21.7))
		ang = suma(ang, mira)
		-- "Ni siquiera saliste del lobby": mano abierta señalando alrededor
		ang = hacia(ang, suma(ang, cal.ABRE1), ven(t, 24.0, 24.3, 25.5, 25.9))
		ang = suma(ang, {LeftElbow = vv(10 * math.sin(t * 6) * ven(t, 24.0, 24.3, 25.5, 25.9))})
		ang = hacia(ang, suma(respirar(t, 1.3), suma(cal.SORBO1, mira)), ven(t, 26.6, 26.9, 27.5, 27.8))
		ex.sorbe = ven(t, 26.6, 26.9, 27.5, 27.8) > 0.5
	end
	local root, c = plantar(A.Leo, p, d, ang)
	return root, c, ex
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
	local rM, cM, exM = fMax(t)
	ropa(cM, t, exM.viento or 0)
	A.Max.poner(cM)
	local rL, cL, exL = fLeo(t)
	A.Leo.poner(cL)
	-- VASO de Leo
	if exL.vaso then
		local mano = cL[A.Leo.m.RightHand]
		local cf = mano * CF(0, -0.45, 0)
		cf = CF(cf.Position) * CFrame.Angles(0, select(2, cf:ToEulerAnglesYXZ()), 0)
		if exL.sorbe then cf = cf * CFrame.Angles(rad(-25), 0, 0) end
		P.vaso.CFrame = cf
		P.pajita.CFrame = cf * CF(0.1, 0.55, 0) * CFrame.Angles(0, 0, rad(-12))
	else P.vaso.CFrame = FUERA P.pajita.CFrame = FUERA end
	-- botón: brilla más al pisarlo
	local kb = ven(t, 3.85, 4.0, 4.4, 5.2)
	P.plato.Color = C3(255, 200 + 55 * kb, 30 + 200 * kb)
	P.plato.Luz.Brightness = 1.2 + 4 * kb
	-- estela y chispas
	if exM.corre then
		local tor = cM[A.Max.m.UpperTorso]
		P.estela.CFrame = tor * CF(0, -0.3, 0.6)
		P.estela.Trail.Enabled = t > T_SALE + 0.25
	else P.estela.Trail.Enabled = false P.estela.CFrame = FUERA end
	if exM.chispas then
		P.chispas.CFrame = (rM * CF(0, -A.Max.alt + 0.1, -0.5)) * CFrame.Angles(rad(-160), 0, 0)
		P.chispas.PE.Enabled = true
	else P.chispas.PE.Enabled = false P.chispas.CFrame = FUERA end
	-- barra giratoria: cruza la pista justo cuando salta Max
	do
		local piv = P.barra:GetAttribute("PIV") local dc = P.barra:GetAttribute("DIRCRUCE")
		local th = math.atan2(-dc.Z, dc.X) + 5.0 * (t - Ruta.SALTOS[3][1])
		P.barra.CFrame = CF(piv) * CFrame.Angles(0, th, 0) * CF(5.5, 0, 0)
	end
	-- banderas checkpoint: se ponen verdes al pasar
	for i, m in ipairs(P.checks) do
		local on = t >= Ruta.CHECKS[i]
		m.Tela.Color = on and C3(40, 210, 80) or C3(150, 150, 160)
		local k = ven(t, Ruta.CHECKS[i], Ruta.CHECKS[i] + 0.1, Ruta.CHECKS[i] + 0.2, Ruta.CHECKS[i] + 0.5)
		m.Tela.Size = V(0.12, 1.8 * (1 + 0.25 * k), 2.6 * (1 + 0.25 * k))
	end
	-- bandera final: la arranca y la lleva; con el choque cae al piso
	do
		local lst, cfl = {}, {}
		local base
		if t >= Ruta.T_AGARRA and t < T_CHOQUE then
			local mano = cM[A.Max.m.RightHand]
			-- el mástil cuelga de la mano inclinado hacia atrás
			local d = exM.dir or V(0, 0, -1)
			base = CFrame.lookAt(mano.Position, mano.Position + d) * CFrame.Angles(rad(-55), 0, 0) * CF(0, -3.6, 0)
			P._banderaCF = base
		elseif t >= T_CHOQUE then
			local b0 = P._banderaCF or CF(W(3.2, 2, -6.5))
			local s = math.max(0, t - T_CHOQUE)
			local k = u(t, T_CHOQUE, T_CHOQUE + 0.55)
			-- queda apoyada contra el muro, a la derecha de Max
			local B, T = W(6.8, 0.3, -6.6), W(6.0, 6.6, -7.85)
			local up = (T - B).Unit
			local fin = CFrame.fromMatrix(B, V(0, 0, 1):Cross(up).Unit, up)
			base = b0:Lerp(fin, k)
		end
		for n, x in pairs(P.finalPartes) do
			table.insert(lst, x[1])
			if base then
				local rel = (CF(P.final:GetAttribute("BASE"))):ToObjectSpace(x[2])
				table.insert(cfl, base * rel)
			else table.insert(cfl, x[2]) end
		end
		workspace:BulkMoveTo(lst, cfl, Enum.BulkMoveMode.FireCFrameChanged)
		local verde = t >= Ruta.T_AGARRA
		P.finalPartes.Tela[1].Color = verde and C3(40, 210, 80) or C3(150, 150, 160)
	end
	-- grieta del muro
	local vg = t >= T_CHOQUE
	for _, q in ipairs(P.grieta) do q.Transparency = vg and 0 or 1 end
	E._cM, E._cL, E._exM = cM, cL, exM
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "decidido"}, {1.9, "Max", "feliz"}, {3.4, "Max", "decidido"}, {4.0, "Max", "sorpresa"}, {5.0, "Max", "feliz"},
	{12.3, "Max", "preocupado"}, {14.0, "Max", "miedo"}, {17.6, "Max", "sorpresa"}, {19.5, "Max", "normal"}, {21.6, "Max", "decidido"},
	{22.4, "Max", "feliz"}, {24.2, "Max", "sospecha"}, {25.2, "Max", "preocupado"}, {26.3, "Max", "feliz"},
	{0, "Leo", "normal"}, {3.4, "Leo", "sospecha"}, {4.0, "Leo", "sorpresa"}, {4.8, "Leo", "preocupado"}, {8.5, "Leo", "normal"},
	{17.1, "Leo", "sorpresa"}, {17.6, "Leo", "miedo"}, {19.6, "Leo", "preocupado"}, {21.2, "Leo", "normal"}, {23.9, "Leo", "sospecha"}, {26.3, "Leo", "feliz"},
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
		if n == "Max" and t >= 19.55 and t < 20.4 then on = true end -- mareado en el piso
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación (tarde soleada) =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_SinFreno") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_SinFreno" cc.Parent = L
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
	cc.Enabled = true cc.Saturation = 0.25 cc.Contrast = 0.16 cc.Brightness = 0 cc.TintColor = C3(255, 247, 236)
	if E._bloom then E._bloom.Intensity = 0.4 E._bloom.Threshold = 1.6 E._bloom.Size = 24 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
	if E._sky then pcall(function() E._sky.StarCount = 0 E._sky.CelestialBodiesShown = true end) end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Lobby, SET.Obstaculos, SET.Relleno, SET.Banderas}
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
					local nombre = q:GetFullName():gsub("Workspace.SetSinFreno.", "")
					local llevada = q:IsDescendantOf(P.final) and t >= Ruta.T_AGARRA - 0.35
					if not llevada and not nombre:find("Grieta") then nota(x.q.Name .. " x " .. nombre, t) end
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
-- Max a toda velocidad con cara de miedo, la bandera en la mano y el muro LOBBY delante; cámara baja frente a él.
function E.miniatura()
	E.aplicar(16.6) E.luz(16.6)
	pcall(Caras.poner, A.Max.m, "miedo")
	local cab = E._cM[A.Max.m.Head].Position
	return CFrame.lookAt(cab + V(0.8, -0.6, -6.5), cab + V(0.3, -0.6, 0))
end
return E
