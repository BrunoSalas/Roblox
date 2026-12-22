-- Motor común de shorts (ModuleScript ReplicatedStorage/Semana7/Motor). Piezas ancladas, sin física, animación por reloj.
local M = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local Caras = require(script.Parent:WaitForChild("Caras"))
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad, sin, cos = math.rad, math.sin, math.cos
M.V, M.CF, M.C3, M.Caras = V, CF, C3, Caras
local FUERA = CF(0, -400, 0) M.FUERA = FUERA
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function lin(s, a, b) return math.clamp((s - a) / (b - a), 0, 1) end
local function ven(s, a, b, c, d) return math.min(u(s, a, b), 1 - u(s, c, d)) end
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end
local function hash(i) local x = sin(i * 12.9898 + 78.233) * 43758.5453 return x - math.floor(x) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, -1) end return CFrame.lookAt(p, p + d.Unit) end
local function suma(...) local r = {} for _, a in ipairs({...}) do for n, y in pairs(a) do r[n] = (r[n] or V()) + y end end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end for n, x in pairs(a) do if not b[n] then r[n] = x:Lerp(V(), k) end end return r end
M.suave, M.u, M.lin, M.ven, M.vv, M.hash, M.mira, M.suma, M.hacia = suave, u, lin, ven, vv, hash, mira, suma, hacia
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end

-- ================= poses =================
local P = {} M.P = P
function P.caminar(f, amp) amp = amp or 1 local s = sin(f)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp), LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)} end
function P.piernas(f, amp) amp = amp or 1 local s = sin(f)
	return {LeftHip = vv(55 * s * amp), RightHip = vv(-55 * s * amp), LeftKnee = vv(-(0.3 + math.max(0, -s)) * 65 * amp), RightKnee = vv(-(0.3 + math.max(0, s)) * 65 * amp)} end
function P.correr(f, amp) amp = amp or 1 local s = sin(f)
	return suma(P.piernas(f, amp), {LeftShoulder = vv(-45 * s * amp), RightShoulder = vv(45 * s * amp), LeftElbow = vv(70 * amp), RightElbow = vv(70 * amp), Waist = vv(-8 * amp)}) end
function P.arrastre(f, t) -- los pies jalan, el cuerpo se resiste
	return suma(P.piernas(f), {Waist = vv(22), Neck = vv(-6), LeftShoulder = vv(120 + 35 * sin(t * 13), 0, -35), RightShoulder = vv(120 + 35 * sin(t * 11 + 2), 0, 35), LeftElbow = vv(25), RightElbow = vv(25)}) end
function P.resp(t, k) k = k or 0 return {Waist = vv(1.3 * sin(t * 2.1 + k)), Neck = vv(sin(t * 2.1 + k + 1))} end
function P.festejo(t, k) k = k or 0 return {LeftShoulder = vv(150, 0, -10 + 8 * sin(t * 9 + k)), RightShoulder = vv(150, 0, 10 - 8 * sin(t * 9 + k)), LeftElbow = vv(10), RightElbow = vv(10)} end
function P.saludo(t) return {RightShoulder = vv(150, 0, 25 + 18 * sin(t * 11)), RightElbow = vv(25 + 20 * sin(t * 11 + 1))} end
function P.panico(t) return {LeftShoulder = vv(165, 0, -20 + 15 * sin(t * 17)), RightShoulder = vv(165, 0, 20 - 15 * sin(t * 15)), LeftElbow = vv(30), RightElbow = vv(30), Neck = vv(8 * sin(t * 13))} end
function P.risa(t) local s = math.abs(sin(t * 9)) return {Waist = vv(-12 - 10 * s), Neck = vv(10 * s), LeftShoulder = vv(40, 0, 38), RightShoulder = vv(40, 0, -38), LeftElbow = vv(85), RightElbow = vv(85)} end
function P.baile(t) local s = sin(t * 8) return {Waist = vv(-4, 14 * s, 6 * s), LeftHip = vv(18 * math.max(0, s)), RightHip = vv(18 * math.max(0, -s)), LeftKnee = vv(-30 * math.max(0, s)), RightKnee = vv(-30 * math.max(0, -s)),
	LeftShoulder = vv(90 + 45 * s, 0, -25), RightShoulder = vv(90 - 45 * s, 0, 25), LeftElbow = vv(60), RightElbow = vv(60)} end
P.PULGAR = {RightShoulder = vv(75, 0, -18), RightElbow = vv(95)}
P.CRUZADOS = {LeftShoulder = vv(48, 0, 42), RightShoulder = vv(52, 0, -42), LeftElbow = vv(82), RightElbow = vv(82)}
P.JARRA = {LeftShoulder = vv(-12, 0, -42), RightShoulder = vv(-12, 0, 42), LeftElbow = vv(0, 0, 80), RightElbow = vv(0, 0, -80)}
P.DUDA = {LeftShoulder = vv(55, 0, -38), RightShoulder = vv(55, 0, 38), LeftElbow = vv(25), RightElbow = vv(25)}
P.SENALA = {RightShoulder = vv(88, 0, 4), RightElbow = vv(4)}
P.ABIERTOS = {LeftShoulder = vv(80, 0, -62), RightShoulder = vv(80, 0, 62), LeftElbow = vv(8), RightElbow = vv(8)}
P.ABRAZO = {LeftShoulder = vv(80, 0, 30), RightShoulder = vv(80, 0, -30), LeftElbow = vv(60), RightElbow = vv(60)}
P.SIENTA = {LeftHip = vv(88), RightHip = vv(88), LeftKnee = vv(-88), RightKnee = vv(-88), LeftShoulder = vv(22, 0, 4), RightShoulder = vv(22, 0, -4), LeftElbow = vv(50), RightElbow = vv(50)}
P.CARGA = {Waist = vv(-38), Neck = vv(30), LeftShoulder = vv(-28, 0, -14), RightShoulder = vv(-28, 0, 14), LeftElbow = vv(75), RightElbow = vv(75), LeftHip = vv(20), RightHip = vv(20), LeftKnee = vv(-34), RightKnee = vv(-34)}
P.AGACHADO = {Waist = vv(-46), Neck = vv(34), LeftHip = vv(52), RightHip = vv(52), LeftKnee = vv(-82), RightKnee = vv(-82), LeftShoulder = vv(60, 0, -16), RightShoulder = vv(60, 0, 16), LeftElbow = vv(40), RightElbow = vv(40)}
P.HORCAJ = {LeftHip = vv(72, 0, -34), RightHip = vv(72, 0, 34), LeftKnee = vv(-86), RightKnee = vv(-86), LeftShoulder = vv(26, 0, -6), RightShoulder = vv(26, 0, 6), LeftElbow = vv(45), RightElbow = vv(45)}
P.INDIO = {LeftHip = vv(95, 0, -48), RightHip = vv(95, 0, 48), LeftKnee = vv(-115), RightKnee = vv(-115), LeftShoulder = vv(24, 0, -8), RightShoulder = vv(24, 0, 8), LeftElbow = vv(50), RightElbow = vv(50)}
P.SOSTIENE = {RightShoulder = vv(60, 0, -10), RightElbow = vv(50)}
P.VUELO = {LeftShoulder = vv(150, 0, -40), RightShoulder = vv(150, 0, 40), LeftHip = vv(35), RightHip = vv(12), LeftKnee = vv(-40), RightKnee = vv(-15), Waist = vv(14)}
P.TAPA = {LeftShoulder = vv(172, 0, 8), RightShoulder = vv(172, 0, -8), LeftElbow = vv(10), RightElbow = vv(10)}

-- ================= rig =================
local PIES = {"Suela", "V_Pie", "Sandalia", "LeftFoot", "RightFoot"}
local NALGAS = {"LowerTorso", "LeftUpperLeg", "RightUpperLeg"}
M.PIES, M.NALGAS = PIES, NALGAS
local function rig(m)
	local R = {m = m, partes = {}, rest = {}}
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then R.rest[p] = p.CFrame table.insert(R.partes, p) end end
	local root = m:FindFirstChild("HumanoidRootPart") R.root = root
	local edges = {}
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then table.insert(edges, {a = j.Attachment0.Parent, b = j.Attachment1.Parent, piv = j.Attachment0.CFrame, name = j.Name})
		elseif j:IsA("Motor6D") and j.Part0 and j.Part1 then table.insert(edges, {a = j.Part0, b = j.Part1, piv = j.C0, name = j.Name})
		elseif (j:IsA("JointInstance") or j:IsA("WeldConstraint")) and j.Part0 and j.Part1 then table.insert(edges, {a = j.Part0, b = j.Part1})
		elseif j:IsA("RigidConstraint") and j.Attachment0 and j.Attachment1 then table.insert(edges, {a = j.Attachment0.Parent, b = j.Attachment1.Parent}) end
	end
	table.sort(edges, function(x, y) return (x.piv and 1 or 0) > (y.piv and 1 or 0) end)
	local adj = {}
	for _, e in ipairs(edges) do if e.a:IsA("BasePart") and e.b:IsA("BasePart") then
		adj[e.a] = adj[e.a] or {} table.insert(adj[e.a], {e = e, to = e.b, fwd = true})
		adj[e.b] = adj[e.b] or {} table.insert(adj[e.b], {e = e, to = e.a, fwd = false}) end end
	R.orden = {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do if not visto[x.to] then visto[x.to] = true
			local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
			if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name end
			table.insert(R.orden, o) table.insert(cola, x.to) end end end
	for _, p in ipairs(R.partes) do if not visto[p] then table.insert(R.orden, {p = root, c = p, rel = R.rest[root]:ToObjectSpace(R.rest[p])}) end end
	for _, p in ipairs(R.partes) do p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = false end
	local bajo = 1e9
	for _, p in ipairs(R.partes) do if p.Transparency < 1 and p ~= root then for _, q in ipairs(esquinas(R.rest[p], p.Size)) do bajo = math.min(bajo, q.Y) end end end
	R.alt = R.rest[root].Position.Y - bajo
	function R.fk(rootCF, ang)
		local cfs = {[root] = rootCF}
		for _, o in ipairs(R.orden) do local pc = cfs[o.p] local a = o.piv and ang and ang[o.name]
			if a then cfs[o.c] = pc * o.piv * CFrame.Angles(rad(a.X), rad(a.Y), rad(a.Z)) * o.pivi * o.rel else cfs[o.c] = pc * o.rel end end
		return cfs
	end
	R.lista, R.cfl = {}, {}
	function R.poner(cfs)
		if not cfs and R.visible == false then return end
		local n = 0
		for _, p in ipairs(R.partes) do n = n + 1 R.lista[n] = p R.cfl[n] = cfs and cfs[p] or FUERA end
		workspace:BulkMoveTo(R.lista, R.cfl, Enum.BulkMoveMode.FireCFrameChanged)
		R.visible = cfs ~= nil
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
local rpS local cacheS = {}
local function suelo(x, z)
	if x > 400 then return 0 end -- sets aislados: piso en y=0
	local k = math.floor(x * 2 + 0.5) .. ":" .. math.floor(z * 2 + 0.5)
	if cacheS[k] then return cacheS[k] end
	if not rpS then rpS = RaycastParams.new() rpS.FilterType = Enum.RaycastFilterType.Include rpS.FilterDescendantsInstances = {workspace:FindFirstChild("CiudadDeMax")} end
	local r = workspace:Raycast(V(x, 0.95, z), V(0, -4, 0), rpS)
	local y = r and r.Position.Y or 0.2 cacheS[k] = y return y
end
M.suelo = suelo

-- ================= utilería =================
local function parte(padre, n, s, col, mat, forma, tr)
	local p = Instance.new("Part") p.Name = n p.Size = s p.Color = col p.Material = mat or Enum.Material.SmoothPlastic p.Transparency = tr or 0
	p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = false p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth if forma then p.Shape = forma end
	p.CFrame = FUERA p.Parent = padre return p
end
M.BOLA, M.CIL, M.CUNA = Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.PartType.Wedge
M.NEON = Enum.Material.Neon
function M.texto(p, cara, tx, col, fondo, px)
	local sg = Instance.new("SurfaceGui") sg.Face = cara sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud sg.PixelsPerStud = px or 60 sg.LightInfluence = 0.2 sg.Parent = p
	local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BackgroundColor3 = fondo or C3(255, 255, 255) t.BackgroundTransparency = fondo and 0 or 1 t.BorderSizePixel = 0
	t.Text = tx t.TextScaled = true t.Font = Enum.Font.FredokaOne t.TextColor3 = col t.Parent = sg
	return t
end
-- grupo de piezas que se mueve/escala junto. defs: {nombre, tamaño, CFrame relativo, color, material, forma, transparencia}
M._reg = {} M._fr = 0
local function cerrar(G)
	table.insert(M._reg, G)
	G.l, G.c = {}, {} G.vis = nil G.s0 = V(1, 1, 1)
	for i, x in ipairs(G.p) do G.l[i] = x end
	function G.poner(cf, e)
		if not cf then if G.vis == false then return end G.vis = false for i = 1, #G.p do G.c[i] = FUERA end workspace:BulkMoveTo(G.l, G.c, Enum.BulkMoveMode.FireCFrameChanged) return end
		G.vis = true G.fr = M._fr e = e or V(1, 1, 1) if typeof(e) == "number" then e = V(e, e, e) end
		if (e - G.s0).Magnitude > 0.002 then G.s0 = e
			for i, p in ipairs(G.p) do local r = G.rel[i] local ax = function(v) return math.abs(v.X) * e.X + math.abs(v.Y) * e.Y + math.abs(v.Z) * e.Z end
				local s = G.sz[i] p.Size = V(math.max(0.05, s.X * ax(r.XVector)), math.max(0.05, s.Y * ax(r.YVector)), math.max(0.05, s.Z * ax(r.ZVector))) end end
		for i = 1, #G.p do local r = G.rel[i] G.c[i] = cf * (CF(r.Position * e) * r.Rotation) end
		workspace:BulkMoveTo(G.l, G.c, Enum.BulkMoveMode.FireCFrameChanged)
	end
	G.poner(nil) return G
end
function M.grupo(padre, defs)
	local G = {p = {}, rel = {}, sz = {}, n = {}}
	for i, d in ipairs(defs) do local p = parte(padre, d[1], d[2], d[4], d[5], d[6], d[7]) G.p[i] = p G.rel[i] = d[3] G.sz[i] = d[2] G.n[d[1]] = p end
	return cerrar(G)
end
function M.clonar(padre, src, centro, filtro)
	local G = {p = {}, rel = {}, sz = {}, n = {}} local inv = centro:Inverse()
	for _, q in ipairs(src:IsA("BasePart") and {src} or src:GetDescendants()) do if q:IsA("BasePart") and (not filtro or filtro(q)) then
		local p = q:Clone() for _, c in ipairs(p:GetDescendants()) do if c:IsA("Light") then c:Destroy() end end
		p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Parent = padre
		table.insert(G.p, p) table.insert(G.rel, inv * q.CFrame) table.insert(G.sz, q.Size) G.n[q.Name] = p end end
	return cerrar(G)
end
function M.auto(padre, col)
	local src = workspace.CiudadDeMax.Residencial:FindFirstChild("autoMax")
	local G = M.clonar(padre, src, CF(-85.5, 0.2, 13.5))
	for _, p in ipairs(G.p) do if p.Name == "Capo" or p.Name == "Baul" or p.Name == "Puerta" or p.Name == "Techo" or p.Name == "Parante" or p.Name == "Piso" then p.Color = p.Name == "Piso" and C3(40, 40, 46) or col end end
	return G
end

-- ================= escena =================
function M.nuevo(nombre)
	local E = {nombre = nombre, A = {}, defs = {}, segs = {}, fxs = {}, planos = {}, caras = {}, lineas = {}, focos = {}, base = {}, TOTAL = 20, escondidos = {}, luces = {}}
	function E.actor(a, src, o) if M.LOOK[src] then local l = M.LOOK[src] src = l[1] local q = {} for k, x in pairs(l[2]) do q[k] = x end for k, x in pairs(o or {}) do q[k] = x end o = q end table.insert(E.defs, {a, src, o or {}}) E.segs[a] = {} end
	function E.seg(a, t0, t1, fn) table.insert(E.segs[a], {t0, t1, fn}) end
	function E.fx(t0, t1, fn, ...) table.insert(E.fxs, {t0, t1, fn, {...}, on = true}) end
	function E.plano(x) x.n = #E.planos + 1 table.insert(E.planos, x) end
	function E.cara(a, ...) local l = {...} for i = 1, #l, 2 do table.insert(E.caras, {l[i], a, l[i + 1]}) end end
	function E.habla(quien, t0, t1) table.insert(E.lineas, {quien, t0, t1}) end
	function E.esconder(...) for _, x in ipairs({...}) do table.insert(E.escondidos, x) end end
	function E.pos(a, h) return function() local b = E.base[a] return b and (b + V(0, h or 0, 0)) end end
	function E.mano(a, izq) local c = E.cfs[a] return c and c[E.A[a].m[izq and "LeftHand" or "RightHand"]] end
	function E.cabeza(a) local c = E.cfs[a] return c and c[E.A[a].m.Head] end
	function E.espalda(a) local c = E.cfs[a] return c and c[E.A[a].m.UpperTorso] end
	function E.mirar(o, a, obj) -- agrega giro de cabeza hacia un punto
		local p = V(o.p.X, (o.y or suelo(o.p.X, o.p.Z)) + 4.5, o.p.Z)
		local l = mira(p, o.d):PointToObjectSpace(obj)
		local yaw = math.clamp(math.deg(math.atan2(-l.X, -l.Z)), -75, 75) local pit = math.clamp(math.deg(math.atan2(l.Y, V(l.X, 0, l.Z).Magnitude)), -35, 35)
		o.a = suma(o.a, {Neck = vv(pit, yaw)}) return o
	end
	function E.camino(p0, p1, t0, t1, t, paso) -- posición, dirección, fase de zancada
		local k = lin(t, t0, t1) local d = (p1 - p0) return p0 + d * k, d, d.Magnitude * k * (paso or 0.75)
	end
	-- partículas balísticas
	function E.estallido(pos, t0, dur, n, cols, o)
		o = o or {} local L = {}
		for i = 1, n do local s = (o.tam or 0.6) * (0.5 + hash(i * 3 + t0 * 7)) L[i] = parte(E.dir, "Polvo", V(s, s, s), cols[(i % #cols) + 1], o.mat, o.forma or M.BOLA, o.tr or 0) L[i].CastShadow = false end
		E.fx(t0, t0 + dur, function(t, lt)
			local q = typeof(pos) == "function" and pos(t0) or pos
			for i, p in ipairs(L) do local a = hash(i + t0) * math.pi * 2 local vh = (o.vel or 8) * (0.3 + 0.9 * hash(i * 5 + t0)) local vy = (o.alto or 10) * (0.3 + hash(i * 7 + t0))
				local y = q.Y + vy * lt - (o.g or 22) * lt * lt * 0.5 if o.piso and y < o.piso then y = o.piso end
				p.CFrame = CF(q.X + cos(a) * vh * lt, y, q.Z + sin(a) * vh * lt) * CFrame.Angles(lt * 6 * hash(i), lt * 5, 0)
				if o.desvanece then p.Transparency = math.min(1, (o.tr or 0) + lt / dur) end end
		end, function() for _, p in ipairs(L) do p.CFrame = FUERA end end)
	end
	function E.parte(...) return parte(E.dir, ...) end
	function E.grupo(defs) return M.grupo(E.dir, defs) end

	function E.preparar(destino)
		M._reg = {} local F = Instance.new("Folder") F.Name = "Set_" .. nombre F.Parent = destino E.dir = F
		if E.construir then E.construir(F) end
		local src = workspace:FindFirstChild("Personajes") or RS:FindFirstChild("PersonajesOcultos")
		for _, d in ipairs(E.defs) do
			local a, s, o = d[1], d[2], d[3]
			local m = src[s]:Clone() m.Name = a
			local hum = m:FindFirstChildOfClass("Humanoid")
			if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false hum.EvaluateStateMachine = false pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
			for _, x in ipairs(m:GetDescendants()) do if x:IsA("Script") or x:IsA("LocalScript") then x:Destroy() end end
			for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.Anchored = true end end
			if not m:FindFirstChild("CaraPlano") then pcall(Caras.crear, m) end
			if o.quitar then for _, n in ipairs(o.quitar) do for _, x in ipairs(m:GetDescendants()) do if x.Name == n and x:IsA("BasePart") then x.Transparency = 1 for _, g in ipairs(x:GetChildren()) do if g:IsA("SurfaceGui") then g.Enabled = false end end end end end end
			if o.color then for n, c in pairs(o.color) do for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") and x.Name:match(n) then x.Color = c pcall(function() x.UsePartColor = true end) end end end end
			if o.extra then local hd = m:FindFirstChild("Head") for _, d in ipairs(o.extra) do local q = Instance.new("Part") q.Name = d[1] q.Size = d[2] q.Color = d[4] q.Material = d[5] or Enum.Material.SmoothPlastic if d[6] then q.Shape = d[6] end
				q.TopSurface = Enum.SurfaceType.Smooth q.BottomSurface = Enum.SurfaceType.Smooth q.Anchored = true q.CanCollide = false q.CFrame = (m:FindFirstChild(d[7] or "Head") or hd).CFrame * d[3] q.Parent = m
				local w = Instance.new("WeldConstraint") w.Part0 = m:FindFirstChild(d[7] or "Head") or hd w.Part1 = q w.Parent = q end end
			if o.esc then m:ScaleTo(o.esc) end
			m.Parent = F E.A[a] = rig(m) E.A[a].esc = o.esc or 1
			local h = 1.4 * (o.esc or 1)
			E.focos[a] = E.pos(a, h)
			E.focos["Cara_" .. a] = function() local c = E.cabeza(a) return c and c.Position end
		end
		if RunS:IsRunning() and workspace:FindFirstChild("Personajes") then workspace.Personajes.Name = "PersonajesOcultos" workspace.PersonajesOcultos.Parent = RS end
		if E.despues then E.despues(F) end
	end
	E.zonas = {}
	function E.esconderZona(x0, x1, z0, z1, y0) table.insert(E.zonas, {x0, x1, z0, z1, y0 or 0.75}) end
	function E.voces(n) local T = require(script.Parent.Tiempos) E.TOTAL = T.total[n] E.T = T[n] for _, l in ipairs(T[n]) do E.habla(l[1], l[2], l[3]) end end
	function E.mostrarSet(on) -- esconder piezas de la ciudad que este episodio reemplaza
		if #E.zonas > 0 and not E._zl then E._zl = {} for _, p in ipairs(workspace.CiudadDeMax:GetDescendants()) do if p:IsA("BasePart") then local q = p.Position
			for _, z in ipairs(E.zonas) do if q.X > z[1] and q.X < z[2] and q.Z > z[3] and q.Z < z[4] and q.Y > z[5] and p.Size.X < 60 then table.insert(E.escondidos, p) for _, g in ipairs(p:GetChildren()) do if g:IsA("SurfaceGui") then table.insert(E.escondidos, g) end end break end end end end end
		for _, x in ipairs(E.escondidos) do local o = typeof(x) == "function" and x() or x
			if o then for _, p in ipairs((o:IsA("BasePart") or o:IsA("SurfaceGui")) and {o} or o:GetDescendants()) do
				if p:IsA("BasePart") then if on then p:SetAttribute("T0", p:GetAttribute("T0") or p.Transparency) p.Transparency = 1 elseif p:GetAttribute("T0") then p.Transparency = p:GetAttribute("T0") end
				elseif p:IsA("SurfaceGui") or p:IsA("Light") then p.Enabled = not on end end end end
	end
	E.cfs = {}
	function E.aplicar(t)
		E.t = t E.cfs = {} M._fr = M._fr + 1
		for _, d in ipairs(E.defs) do local a = d[1] local R = E.A[a] local o
			for _, s in ipairs(E.segs[a]) do if t >= s[1] and t < s[2] then o = s[3](t, t - s[1], (t - s[1]) / (s[2] - s[1])) if o then break end end end
			if o then
				local root
				if o.root then root = o.root
				else local f = o.y or suelo(o.p.X, o.p.Z)
					root = mira(V(o.p.X, f, o.p.Z), o.d or V(0, 0, -1)) * CF(0, R.alt, 0) * (o.inc or CF())
					local mn = minY(R, R.fk(root, o.a), o.pies or PIES)
					root = root + V(0, f + 0.01 - mn + (o.sube or 0), 0) end
				E.cfs[a] = R.fk(root, o.a) E.base[a] = o.foco or root.Position
				R.poner(E.cfs[a])
			else R.poner(nil) end
		end
		for _, f in ipairs(E.fxs) do
			if t >= f[1] and t < f[2] then f.on = true f[3](t, t - f[1], (t - f[1]) / (f[2] - f[1]))
			elseif f.on then f.on = false for _, g in ipairs(f[4]) do if typeof(g) == "function" then g() elseif g.poner then g.poner(nil) else g.CFrame = FUERA end end end
		end
		for _, G in ipairs(M._reg) do if G.vis and G.fr ~= M._fr then G.poner(nil) end end
	end
	function E.ponerCaras(t)
		local ult = {}
		for _, c in ipairs(E.caras) do if t >= c[1] and (not ult[c[2]] or c[1] >= ult[c[2]][1]) then ult[c[2]] = c end end
		for a, c in pairs(ult) do local R = E.A[a] if R and R._cara ~= c[3] then R._cara = c[3] pcall(Caras.poner, R.m, c[3]) end end
		local i = 0
		for a, R in pairs(E.A) do i = i + 1 if R.visible then
			local cierra = (E.cerrados and E.cerrados(a, t)) or ((t + i * 0.37) % 2.7) < 0.12
			if R._parp ~= cierra then R._parp = cierra pcall(Caras.parpadear, R.m, cierra) end
			local on = false for _, l in ipairs(E.lineas) do if l[1] == a and t >= l[2] and t < l[3] then on = true end end
			local p = R.m:FindFirstChild("CaraPlano") local B = p and p:FindFirstChild("Cara") and p.Cara.R.Boca
			if B then if on then local k = math.abs(sin(t * 13 + #a)) * (0.6 + 0.4 * sin(t * 5.3)) B.Tapa.Visible = false B.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.22 * k) B.Rotation = 0 R._h = true
				elseif R._h then R._h = false pcall(Caras.poner, R.m, R._cara or "feliz") end end end end
	end
	-- cámara
	local ult = {}
	function E.camara(t)
		local sp = E.planos[1] for _, x in ipairs(E.planos) do if t >= x.t0 then sp = x end end
		local lt = t - sp.t0 local du = sp.t1 - sp.t0 local e = suave(lt / du) local k = 1
		if sp.mov == "in" then k = 1 - (sp.fz or 0.14) * e elseif sp.mov == "out" then k = 1 + (sp.fz or 0.16) * e
		elseif sp.mov == "snap" then if lt < 0.22 then k = 1.5 - 0.5 * (lt / 0.22) else k = 1 - 0.05 * lin(lt, 0.22, du) end end
		local b = sp.p if sp.s then local f = E.focos[sp.s] b = f and f(t) if not b or b.Y < -50 then b = ult[sp.n] or V(0, 5, 0) end end
		if sp.p2 then b = sp.p:Lerp(sp.p2, e) end
		if sp.fijo then ult[sp.n] = ult[sp.n] or b b = ult[sp.n] else ult[sp.n] = b end
		local obj = b + V(sp.lx or 0, sp.ly or 0, sp.lz or 0)
		local dist = sp.dist or 1 if dist > 7 and not sp.lejos then dist = 7 + (dist - 7) * 0.68 end
		local d = sp.d and sp.d.Unit if d and sp.d2 then d = sp.d:Lerp(sp.d2, e).Unit end
		if sp.df then d = sp.df(t).Unit end
		local pos = sp.cam and (obj + (sp.cam - obj) * k) or (obj + d * dist * k)
		return pos, obj, sp.fov or 50, sp, lt
	end
	-- revisión de choques: cuerpos contra ciudad y entre sí
	local CUERPO = {} for _, n in ipairs({"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"}) do CUERPO[n] = true end
	function E.revisar(paso)
		local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = {workspace.CiudadDeMax}
		local S = Instance.new("Folder") S.Name = "Sondas" S.Parent = workspace local L = {}
		for a, R in pairs(E.A) do for _, p in ipairs(R.partes) do if CUERPO[p.Name] then local q = Instance.new("Part") q.Name = a .. "." .. p.Name q.Size = p.Size * 0.75 q.Anchored = true q.CanCollide = false q.Transparency = 1 q.CFrame = FUERA q.Parent = S q:SetAttribute("A", a) table.insert(L, {p, q, a}) end end end
		local oa = OverlapParams.new() oa.FilterType = Enum.RaycastFilterType.Include oa.FilterDescendantsInstances = {S}
		local malos, orden = {}, {}
		local function nota(k, t) if not malos[k] then malos[k] = {t, t} table.insert(orden, k) else malos[k][2] = t end end
		local it = 0
		for t = 0, E.TOTAL - 0.05, paso or 0.2 do it = it + 1 if it % 3 == 0 then task.wait() end
			E.aplicar(t) for _, x in ipairs(L) do x[2].CFrame = x[1].CFrame end
			for _, x in ipairs(L) do if x[1].Position.Y > -50 then
				for _, q in ipairs(workspace:GetPartsInPart(x[2], op)) do if q.Transparency < 1 and q.CanCollide and q.Size.Y > 0.7 and not (E.ignora and E.ignora(x[3], q, t)) then nota(x[3] .. " x " .. q.Parent.Name .. "." .. q.Name, t) end end
				for _, q in ipairs(workspace:GetPartsInPart(x[2], oa)) do local b = q:GetAttribute("A") if b > x[3] and not (E.ignora and E.ignora(x[3], b, t)) then nota(x[3] .. " x " .. b, t) end end end end
			local pos, obj, _, sp = E.camara(t)
			for _, q in ipairs(workspace:GetPartBoundsInRadius(pos, 0.5, op)) do if q.Transparency < 1 then nota("CAMARA plano " .. sp.n .. " en " .. q.Parent.Name .. "." .. q.Name, t) end end
			local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {workspace.CiudadDeMax}
			local r = workspace:Raycast(pos, (obj - pos) * 0.85, rp) if r and r.Instance.Transparency < 0.5 then nota("TAPA plano " .. sp.n .. " " .. r.Instance.Parent.Name .. "." .. r.Instance.Name, t) end
		end
		S:Destroy() local out = {} for _, k in ipairs(orden) do table.insert(out, string.format("%.1f-%.1f %s", malos[k][1], malos[k][2], k)) end
		return out
	end
	return E
end

-- ================= luz =================
local L = game:GetService("Lighting")
function M.luz(modo)
	if M._luz == modo then return end M._luz = modo
	local cc, bl = L:FindFirstChildOfClass("ColorCorrectionEffect"), L:FindFirstChildOfClass("BloomEffect")
	L.EnvironmentDiffuseScale = 0.3 L.EnvironmentSpecularScale = 0.2 L.ShadowSoftness = 0.15 L.ExposureCompensation = 0
	if cc then cc.Saturation = 0.22 cc.Contrast = 0.1 cc.TintColor = C3(255, 251, 244) end
	if modo == "noche" then L.ClockTime = 18.45 L.GeographicLatitude = 20 L.Brightness = 1.6 L.Ambient = C3(118, 112, 160) L.OutdoorAmbient = C3(128, 122, 175) if bl then bl.Intensity = 0.6 end
	else L.Brightness = 2.7 L.Ambient = C3(128, 126, 138) L.OutdoorAmbient = C3(140, 142, 156) if bl then bl.Intensity = 0.25 end
		if modo == "sur" then L.ClockTime = 13.2 L.GeographicLatitude = 62 elseif modo == "este" then L.ClockTime = 9.5 L.GeographicLatitude = 10 elseif modo == "oeste" then L.ClockTime = 15.5 L.GeographicLatitude = 10 else L.ClockTime = 14 L.GeographicLatitude = -20 end end
end
-- reparto con looks propios de la semana
local B, C_ = M.BOLA, M.CIL
M.LOOK = {
	Ella = {"Vecino9", {color = {["^V_Torso$"] = C3(255, 105, 170), ["^V_Panza$"] = C3(255, 105, 170), ["^V_BrazoSup$"] = C3(255, 105, 170), ["^Franja$"] = C3(255, 255, 255), ["^V_Cabeza$"] = C3(246, 204, 168), ["^Head$"] = C3(246, 204, 168), ["^V_Antebrazo$"] = C3(246, 204, 168), ["^V_Puno$"] = C3(246, 204, 168), ["^Pelo"] = C3(120, 62, 30), ["^V_Muslo$"] = C3(240, 240, 250), ["^V_Pierna$"] = C3(240, 240, 250), ["^V_Pie$"] = C3(255, 105, 170)},
		extra = {{"Lazo", V(0.55, 0.55, 0.3), CF(-0.5, 0.85, -0.45) * CFrame.Angles(0, 0, 0.6), C3(255, 225, 60)}, {"Lazo", V(0.55, 0.55, 0.3), CF(-0.95, 0.95, -0.45) * CFrame.Angles(0, 0, -0.6), C3(255, 225, 60)}}}},
	Mama = {"Profesora", {quitar = {"LentesMarco", "Lente", "Gafete"}, color = {["^V_Torso$"] = C3(60, 175, 165), ["^V_BrazoSup$"] = C3(60, 175, 165), ["^V_Antebrazo$"] = C3(60, 175, 165), ["^Falda$"] = C3(250, 200, 90), ["^V_Muslo$"] = C3(250, 200, 90), ["^V_Cinturon$"] = C3(250, 200, 90), ["^Pelo"] = C3(62, 36, 24), ["^Mono$"] = C3(62, 36, 24)}}},
	Abuela = {"Barista", {quitar = {"Delantal", "Tira", "DelantalFalda", "DelantalPierna", "Logo"}, color = {["^Pelo"] = C3(222, 222, 230), ["^Mono$"] = C3(222, 222, 230), ["^V_Torso$"] = C3(170, 120, 210), ["^V_BrazoSup$"] = C3(170, 120, 210), ["^MangaDoblada$"] = C3(255, 255, 255), ["^V_Muslo$"] = C3(110, 80, 150), ["^V_Pierna$"] = C3(110, 80, 150), ["^V_Cinturon$"] = C3(255, 255, 255)}}},
	Vendedora = {"Cajera", {quitar = {"Gafete"}, color = {["^V_Torso$"] = C3(220, 60, 60), ["^Espalda$"] = C3(220, 60, 60), ["^Gorra$"] = C3(250, 250, 250), ["^Visera$"] = C3(250, 250, 250), ["^V_BrazoSup$"] = C3(255, 235, 200), ["^V_Antebrazo$"] = C3(255, 235, 200)}}},
}
-- vestir la ciudad (solo en la copia que corre): calle más clara, casas de color, faroles apagados de día
function M.ciudad(noche)
	local C = workspace:FindFirstChild("CiudadDeMax") if not C then return end
	for _, x in ipairs(C:GetDescendants()) do if x:IsA("PointLight") then x.Enabled = noche or false end end
	if C:GetAttribute("Vestida") then return end C:SetAttribute("Vestida", true)
	for _, x in ipairs(C.Calles:GetDescendants()) do if x:IsA("BasePart") and x.Color.R < 0.4 and x.Color.G < 0.4 and x.Color.B < 0.4 then x.Color = C3(104, 108, 124) end end
	local pal = {C3(150, 205, 245), C3(255, 214, 120), C3(255, 170, 160), C3(170, 225, 170), C3(205, 180, 240), C3(255, 200, 150)}
	local i = 0
	local hs = C.Residencial:GetChildren() table.sort(hs, function(u, v) return u.Name < v.Name end) for _, g in ipairs(hs) do local muros = 0 for _, p in ipairs(g:GetChildren()) do if p.Name == "Muro" then muros = muros + 1 end end
		if muros > 4 then i = i + 1 for _, p in ipairs(g:GetChildren()) do if p.Name == "Muro" and p.Size.Y > 1 then p.Color = pal[({CasaDeMax = 5, CasaDeLeo = 1, ed_CASA_0_0 = 3, ed_CASA_1_0 = 2, ed_CASA_1_1 = 6, ed_CASA_1_2 = 4})[g.Name] or (i - 1) % #pal + 1] end end end end
end
return M
