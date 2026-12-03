local MINI = false
-- Instalador del short "Ctrl+Z": apaga scripts de otros episodios, crea ReplicatedStorage/ShortCtrlZ (Reparto, Escena, Planos)
-- y el LocalScript de rodaje. Se ejecuta en modo edición (Ventana > Script > Ejecutar script).
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
for _, c in ipairs({SSS, SPS, game:GetService("StarterGui")}) do for _, s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("CtrlZ") then s.Enabled = false end end end
local x = RS:FindFirstChild("ShortCtrlZ") if x then x:Destroy() end
local y = SPS:FindFirstChild("Rodaje_CtrlZ") if y then y:Destroy() end
local w = workspace:FindFirstChild("ActoresCtrlZ") if w then w:Destroy() end
for _, n in ipairs({"Actores", "PropsShort"}) do local z = workspace:FindFirstChild(n) if z then z:Destroy() end end
local f = Instance.new("Folder") f.Name = "ShortCtrlZ" f.Parent = RS
local rep = Instance.new("Folder") rep.Name = "Reparto" rep.Parent = f
for _, n in ipairs({"Max", "Leo", "Noob"}) do SS.Reparto[n]:Clone().Parent = rep end
local e = Instance.new("ModuleScript") e.Name = "Escena" e.Source = [==[-- Escena del short "Cuando tienes Ctrl+Z en la vida real" (ModuleScript en ReplicatedStorage/ShortCtrlZ/Escena)
-- Cuerpos movidos por cinemática propia (todas las piezas ancladas, sin física): las poses y los contactos se calculan
-- con medidas reales, así nadie atraviesa a nadie. E.preparar() crea actores; E.aplicar(t) deja la escena en el tiempo t.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(0, 220, -500)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
local SET = workspace:WaitForChild("SetCtrlZ")
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function sal(k) k = math.clamp(k, 0, 1) return 1 - (1 - k) ^ 2 end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, 1) end return CFrame.lookAt(p, p + d.Unit) end
local function dlerp(a, b, k) return plano(a).Unit:Lerp(plano(b).Unit, k) end
local FUERA = CF(0, -300, 0)
E.FUERA = FUERA
local SUELO_VEREDA, SUELO_CALLE = O.Y + 0.4, O.Y + 0.15
local function sueloEn(x) if math.abs(x - O.X) >= 8.0 and math.abs(x - O.X) <= 13 then return SUELO_VEREDA end return SUELO_CALLE end

-- utilidades de medida
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end
-- ================= rig cinemático =================
local function rig(m)
	local R = {m = m, partes = {}, rest = {}}
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then R.rest[p] = p.CFrame table.insert(R.partes, p) end
	end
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
	R.orden, R.cuerpo, R.juntas = {}, {[root] = true}, {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do
		local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do
			if not visto[x.to] then
				visto[x.to] = true
				local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
				if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name R.cuerpo[x.to] = true R.juntas[x.e.name] = true end
				table.insert(R.orden, o) table.insert(cola, x.to)
			end
		end
	end
	for _, p in ipairs(R.partes) do if not visto[p] then table.insert(R.orden, {p = root, c = p, rel = R.rest[root]:ToObjectSpace(R.rest[p])}) end end
	for _, p in ipairs(R.partes) do p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = true end
	local bajo = 1e9
	for _, p in ipairs(R.partes) do if p.Transparency < 1 and p ~= root then for _, q in ipairs(esquinas(R.rest[p], p.Size)) do bajo = math.min(bajo, q.Y) end end end
	R.alt = R.rest[root].Position.Y - bajo
	-- cinemática directa: ang[nombreJunta] = Vector3 en grados; roto[parte] = CFrame forzado (piezas sueltas)
	function R.fk(rootCF, ang, roto)
		local cfs = {[root] = (roto and roto[root]) or rootCF}
		for _, o in ipairs(R.orden) do
			local pc = cfs[o.p]
			local c
			if roto and roto[o.c] then c = roto[o.c]
			else
				local a = o.piv and ang and ang[o.name]
				if a then c = pc * o.piv * CFrame.Angles(rad(a.X), rad(a.Y), rad(a.Z)) * o.pivi * o.rel else c = pc * o.rel end
			end
			cfs[o.c] = c
		end
		return cfs
	end
	R.lista, R.cfl = {}, {}
	function R.poner(cfs)
		local n = 0
		for _, p in ipairs(R.partes) do n = n + 1 R.lista[n] = p R.cfl[n] = cfs[p] or FUERA end
		workspace:BulkMoveTo(R.lista, R.cfl, Enum.BulkMoveMode.FireCFrameChanged)
	end
	return R
end
local function extremos(R, cfs, soloCuerpo)
	local mn, mx = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
	for _, p in ipairs(R.partes) do
		if (not soloCuerpo or R.cuerpo[p]) and p.Name ~= "HumanoidRootPart" and p.Transparency < 1 and cfs[p] then
			for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = mn:Min(q) mx = mx:Max(q) end
		end
	end
	return mn, mx
end
local function radio(p) if p.Name:find("Hand") then return 0.3 end return math.min(p.Size.X, p.Size.Y, p.Size.Z) / 2 end

-- ================= estado =================
local A = {}          -- actores: Max, Leo, Noob
local P = {}          -- props
E.A, E.P = A, P
E.focos = {}
local tiempoMap -- se define abajo

-- reloj de la historia: rebobinados (Ctrl+Z) devuelven el tiempo de los actores hacia atrás
local REW = {{13.0, 13.7, 12.9, 9.4}, {17.6, 18.3, 17.5, 13.7}, {24.4, 25.1, 24.3, 18.3}}
E.REW = REW
local function G(t)
	for _, r in ipairs(REW) do
		if t >= r[1] and t < r[2] then return r[3] - suave((t - r[1]) / (r[2] - r[1])) * (r[3] - r[4]) end
	end
	return t
end
E.G = G

-- ================= marcas =================
local M = W(9.9, 0.4, -0.2)
local L = W(9.9, 0.4, 3.4)
local K = W(11.6, 0.4, -1.4)
local NB = W(-10.4, 0.4, 16)
local ARBOL = SET.Deco:FindFirstChild("ArbolGafas")
local CAM = SET.Camiones
local base = {}
local camA, camB, camC = CAM.CamionA, CAM.CamionB, CAM.CamionC
local cal = {} -- calibraciones
E.cal = cal

-- ================= poses (grados) =================
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end
local function mezclar(a, b, k)
	local r = {}
	for n, x in pairs(a) do r[n] = x end
	for n, y in pairs(b) do r[n] = (r[n] or V()):Lerp(y, k) end
	for n, x in pairs(a) do if b[n] == nil then r[n] = x:Lerp(V(), k) end end
	return r
end
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
local function hablar(t, ints)
	for _, i in ipairs(ints) do
		if t >= i[1] and t < i[2] then return {Neck = vv(4 * math.sin((t - i[1]) * 11) + 2, 3 * math.sin((t - i[1]) * 5))} end
	end
	return {}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end
local HABLA_MAX = {{1.3, 3.9}, {5.0, 9.2}, {15.0, 16.6}, {19.0, 20.3}, {23.6, 24.1}, {35.2, 37.0}, {50.6, 51.9}}
local HABLA_LEO = {{9.6, 10.2}, {11.6, 12.5}, {19.0, 20.4}, {21.7, 23.1}, {38.6, 40.9}, {45.6, 47.1}, {53.0, 53.9}}

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresCtrlZ") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresCtrlZ" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortCtrlZ"):WaitForChild("Reparto")
	for _, n in ipairs({"Max", "Leo", "Noob"}) do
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
	-- posiciones base de camiones y props
	for _, c in ipairs({camA, camB, camC}) do base[c] = c:GetPivot() end
	camB:PivotTo(FUERA) camC:PivotTo(FUERA)
	local escal = camA:FindFirstChild("Escalon", true)
	cal.paso = escal and V(escal.Position.X, escal.Position.Y + escal.Size.Y / 2, escal.Position.Z) or W(7.0, 1.0, 3.1)
	local caja = camA:FindFirstChild("Caja", true)
	local derecha = -1e9
	for _, p in ipairs(camA:GetDescendants()) do if p:IsA("BasePart") and p.Transparency < 1 and p.Position.Y > O.Y + 1.2 then for _, q in ipairs(esquinas(p.CFrame, p.Size)) do derecha = math.max(derecha, q.X) end end end
	cal.ladoCamion = derecha
	-- tecla
	P.tecla = SET.Props.TeclaCtrlZ
	P.tapa = P.tecla.Tapa P.tapa0 = P.tecla.Base.CFrame:ToObjectSpace(P.tapa.CFrame)
	P.teclaPartes = {} for _, p in ipairs(P.tecla:GetDescendants()) do if p:IsA("BasePart") then P.teclaPartes[p] = P.tecla.Base.CFrame:ToObjectSpace(p.CFrame) end end
	P.grietas = {} for i = 1, 6 do P.grietas[i] = P.tapa.GuiTop:FindFirstChild("Grieta" .. i) end
	E.focos.Tecla = function() return P.tecla.Base.Position end
	-- ramo y charco
	P.ramo = SET.Props.Ramo
	P.charco = SET.Props.Charco
	-- gafas de Leo
	local L0 = A.Leo
	P.gafasLeo = {}
	local head = L0.m.Head
	local gm = Instance.new("Model") gm.Name = "GafasVuelo" gm.Parent = F
	P.gafasRel = {}
	for _, p in ipairs(L0.partes) do
		if p.Name == "GafasMarco" or p.Name == "Lente" or p.Name == "Puente" then
			table.insert(P.gafasLeo, p)
			local c = p:Clone() c:ClearAllChildren() c.Anchored = true c.CanCollide = false c.Parent = gm
			P.gafasRel[c] = L0.rest[head]:ToObjectSpace(L0.rest[p])
		end
	end
	P.gafas = gm
	-- centro de las gafas respecto a la cabeza
	local cen = V() local n = 0 for _, r in pairs(P.gafasRel) do cen = cen + r.Position n = n + 1 end
	P.gafasCentro = n > 0 and cen / n or V(0, 0.1, -0.6)
	E.focos.Gafas = function() for c in pairs(P.gafasRel) do return c.Position end end
	-- punto de aterrizaje en la copa del árbol (raycast desde la calle)
	do
		local cf, size = ARBOL:GetBoundingBox()
		local centro = cf.Position + V(0, size.Y * 0.18, 0)
		local origen = centro + V(-14, 1.5, -3)
		local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {ARBOL}
		local hit = workspace:Raycast(origen, (centro - origen) * 1.2, rp)
		if hit then cal.gafasPos = hit.Position + hit.Normal * 0.22 cal.gafasNormal = hit.Normal
		else cal.gafasPos = centro + V(-3, 0, 0) cal.gafasNormal = V(-1, 0, 0) print("AVISO: raycast al árbol falló") end
	end
	-- residuos
	P.confeti = Instance.new("Folder") P.confeti.Name = "Confeti" P.confeti.Parent = F
	P.trozos = Instance.new("Folder") P.trozos.Name = "Trozos" P.trozos.Parent = F
	P.silueta = Instance.new("Folder") P.silueta.Name = "Silueta" P.silueta.Parent = F
	P.brillo = Instance.new("Part") P.brillo.Name = "Brillo" P.brillo.Shape = Enum.PartType.Ball P.brillo.Material = Enum.Material.Neon
	P.brillo.Color = C3(255, 240, 150) P.brillo.Anchored = true P.brillo.CanCollide = false P.brillo.CanQuery = false P.brillo.Transparency = 1 P.brillo.Parent = F
	E._cabezaGolpe, E._baseRotura, E._teclaFin = nil, nil, nil
	E.calibrar()
	E.crearResiduos()
end

-- ================= calibraciones (todas por medida) =================
local function poseMax(extra) return extra end
function E.calibrar()
	local Mx, Lx = A.Max, A.Leo
	local pieM = mira(M, V(0, 0, 1))
	local pieL = mira(L, V(0, 0, -1))
	local rootM = pieM * CF(0, Mx.alt, 0)
	local rootL = pieL * CF(0, Lx.alt, 0)
	local cfsL0 = Lx.fk(rootL, {})
	-- 1) tecla en la mano izquierda: pose fija, la tecla se apoya sobre la mano
	cal.SOSTENER = {LeftShoulder = vv(30), LeftElbow = vv(62)}
	cal.LADO = {LeftShoulder = vv(-38, 0, 0), LeftElbow = vv(28)}
	local c = Mx.fk(rootM, cal.SOSTENER)
	local mano = c[Mx.m.LeftHand]
	cal.teclaRel = rootM:ToObjectSpace(CF(mano.Position + V(0, radio(Mx.m.LeftHand) + 0.25, 0)) * (rootM - rootM.Position))
	-- 2) presionar: mano derecha justo encima de la tapa
	local teclaW = rootM * cal.teclaRel
	local tapaTop = (teclaW * P.tapa0 * CF(0, P.tapa.Size.Y / 2, 0)).Position
	local mejor, mp = 1e9, nil
	for sh = 0, 110, 5 do for el = 0, 120, 10 do for z = -40, 40, 10 do
		local pose = {RightShoulder = vv(sh, 0, z), RightElbow = vv(el)}
		local cc = Mx.fk(rootM, suma(cal.SOSTENER, pose))
		local h = cc[Mx.m.RightHand]
		local abajo = h.Position.Y - radio(Mx.m.RightHand)
		local dh = (plano(h.Position) - plano(tapaTop)).Magnitude
		local dv = abajo - tapaTop.Y
		local costo = dh * 2 + math.abs(dv - 0.02) + (dv < 0 and 5 or 0)
		if costo < mejor then mejor = costo mp = pose end
	end end end
	cal.PRESION = mp
	cal.LISTO = {RightShoulder = mp.RightShoulder + vv(18), RightElbow = mp.RightElbow + vv(10)}
	-- 3) cachetada: Max baja el brazo derecho desde arriba hasta tocar la cara de Leo
	local cabeza = cfsL0[Lx.m.Head]
	local rCab = math.max(Lx.m.Head.Size.X, Lx.m.Head.Size.Z) / 2
	cal.cachetada, cal.cachetadaZ, cal.dzCach = nil, 0, 0
	for dz = 0, 1.8, 0.1 do
		local rm = rootM + V(0, 0, dz)
		for _, z in ipairs({0, 10, -10, 20, -20, 30, -30, 40, -40, 50, -50}) do
			for sh = 170, 60, -2 do
				local cc = Mx.fk(rm, suma(cal.SOSTENER, {RightShoulder = vv(sh, 0, z), RightElbow = vv(5)}))
				local h = cc[Mx.m.RightHand]
				local d = (h.Position - cabeza.Position).Magnitude
				if d <= rCab + radio(Mx.m.RightHand) + 0.4 then
					if sh >= 105 and (not cal.cachetada or sh > cal.cachetada) then cal.cachetada = sh cal.cachetadaZ = z end
					break
				end
			end
		end
		if cal.cachetada then cal.dzCach = dz break end
	end
	if not cal.cachetada then cal.cachetada = 100 print("AVISO: la mano no alcanza la cara") end
	-- 4) puño de Leo (izquierdo) a la altura del pecho
	cal.PUNO_LEO = {LeftShoulder = vv(70), LeftElbow = vv(20)}
	local cl = Lx.fk(rootL, cal.PUNO_LEO)
	local puno = cl[Lx.m.LeftHand]
	-- 5) palmada final: la palma de Max baja sobre el puño de Leo
	cal.palma = nil
	cal.palmaZ, cal.dzPalma = 0, 0
	for dz = 0, 1.8, 0.1 do
	local rm = rootM + V(0, 0, dz)
	for _, z in ipairs({0, 10, -10, 20, -20, 30, -30, 40, -40}) do for el = 10, 10, 10 do
		for sh = 165, 30, -2 do
			local cc = Mx.fk(rm, {RightShoulder = vv(sh, 0, z), RightElbow = vv(el)})
			local h = cc[Mx.m.RightHand]
			local d = (h.Position - puno.Position).Magnitude
			if d <= radio(Mx.m.RightHand) + radio(Lx.m.LeftHand) + 0.45 then
				if sh >= 80 and (not cal.palma or sh > cal.palma.X) then cal.palma = vv(sh, 0, z) cal.palmaEl = el cal.palmaZ = z end
				break
			end
		end
	end end
	if cal.palma then cal.dzPalma = dz break end
	end
	if not cal.palma then cal.palma = vv(90) cal.palmaEl = 0 print("AVISO: la palma no alcanza el puño") end
	-- 6) choque de puños (#27): Max derecho y Leo izquierdo, mismo ángulo; se busca el contacto exacto
	cal.choque, cal.choqueSh = nil, 75
	for sh = 60, 95, 5 do
		for el = 120, 0, -2 do
			local pm = {RightShoulder = vv(sh), RightElbow = vv(el)}
			local pl = {LeftShoulder = vv(sh), LeftElbow = vv(el)}
			local a = Mx.fk(rootM, pm)[Mx.m.RightHand] local b = Lx.fk(rootL, pl)[Lx.m.LeftHand]
			if (a.Position - b.Position).Magnitude <= radio(Mx.m.RightHand) + radio(Lx.m.LeftHand) + 0.2 then cal.choque = el break end
		end
		if cal.choque then cal.choqueSh = sh break end
	end
	if not cal.choque then cal.choque = 20 print("AVISO: los puños no se tocan con codo") end
	-- 7) apoyarse en el camión: posición y ángulo para que el hombro toque el costado
	local pie0 = mira(W(10, 0.4, -2.6), V(0, 0, 1))
	local mn = extremos(Mx, Mx.fk(pie0 * CF(0, Mx.alt, 0), cal.SOSTENER), false)
	local ancho = (pie0.Position.X - mn.X)
	local x = cal.ladoCamion + ancho + 0.45
	cal.ML = V(x, O.Y + 0.4, O.Z - 2.6)
	cal.inclina = 0
	for th = 0, 25, 0.5 do
		local pie = mira(cal.ML, V(0, 0, 1)) * CF(0.9, 0, 0) * CFrame.Angles(0, 0, rad(-th)) * CF(-0.9, 0, 0)
		local m2 = extremos(Mx, Mx.fk(pie * CF(0, Mx.alt, 0), cal.SOSTENER), false)
		if m2.X <= cal.ladoCamion + 0.1 then cal.inclina = th break end
	end
	-- 8) tirado en el charco
	do
		local pie = mira(cal.ML, V(0, 0, 1)) * CF(0.9, 0, 0) * CFrame.Angles(0, 0, rad(-88)) * CF(-0.9, 0, 0)
		local cc = Mx.fk(pie * CF(0, Mx.alt, 0), cal.SOSTENER)
		local mn2, mx2 = extremos(Mx, cc, false)
		local techo = P.charco.Position.Y + P.charco.Size.X / 2
		cal.caidaD = V(math.min(0, (O.X + 7.9) - mx2.X), (techo + 0.01) - mn2.Y, 0)
		cal.charcoTop = techo
	end
	print(string.format("CAL2 dzCach=%.1f dzPalma=%.1f palmaZ=%d choqueSh=%d lado=%.2f", cal.dzCach, cal.dzPalma, cal.palmaZ, cal.choqueSh, cal.ladoCamion - O.X))
	print(string.format("CAL presion sh=%d el=%d z=%d | cachetada=%d z="..tostring(cal.cachetadaZ).." | palma=%d el=%d | choque el=%d | ML x=%.2f incl=%.1f | caida dx=%.2f dy=%.2f",
		cal.PRESION.RightShoulder.X, cal.PRESION.RightElbow.X, cal.PRESION.RightShoulder.Z, cal.cachetada, cal.palma.X, cal.palmaEl, cal.choque,
		cal.ML.X - O.X, cal.inclina, cal.caidaD.X, cal.caidaD.Y))
end

-- ================= residuos (se crean una vez, se muestran por tiempo) =================
function E.crearResiduos()
	local rng = Random.new(7)
	-- confeti: sale de las manos de Max y cae sobre la vereda (sin pisar a nadie)
	P.conf = {}
	local cols = {C3(255, 80, 80), C3(255, 210, 60), C3(80, 200, 255), C3(120, 230, 120), C3(230, 120, 255)}
	for i = 1, 46 do
		local p = Instance.new("Part") p.Name = "C" p.Size = V(0.32, 0.03, 0.2) p.Color = cols[i % 5 + 1] p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true p.CanCollide = false p.CanQuery = false p.Parent = P.confeti p.CFrame = FUERA
		local dest
		repeat
			dest = W(rng:NextNumber(8.7, 12.8), 0, rng:NextNumber(-2.5, 5.5))
		until (plano(dest - M)).Magnitude > 1.1 and (plano(dest - L)).Magnitude > 1.3
		local y = sueloEn(dest.X) + 0.02 + rng:NextNumber(0, 0.01)
		table.insert(P.conf, {p = p, dest = V(dest.X, y, dest.Z), yaw = rng:NextNumber(0, 6.28), t = rng:NextNumber(0.55, 0.85), alto = rng:NextNumber(3, 6)})
	end
	-- trozos de la tecla al romperse
	P.trz = {}
	for i = 1, 12 do
		local p = Instance.new("Part") p.Name = "T" p.Size = V(rng:NextNumber(0.2, 0.45), 0.14, rng:NextNumber(0.2, 0.4))
		p.Color = (i % 3 == 0) and C3(44, 44, 52) or C3(244, 244, 248) p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true p.CanCollide = false p.CanQuery = false p.Parent = P.trozos p.CFrame = FUERA
		local ang = (i / 12) * math.pi * 2
		table.insert(P.trz, {p = p, v = V(math.cos(ang) * rng:NextNumber(3, 6), rng:NextNumber(5, 9), math.sin(ang) * rng:NextNumber(3, 6)), w = V(rng:NextNumber(-12, 12), rng:NextNumber(-12, 12), rng:NextNumber(-12, 12))})
	end
	-- silueta de Max en el lodo
	local techo = cal.charcoTop
	local pie = mira(cal.ML, V(0, 0, 1)) * CF(0.9, 0, 0) * CFrame.Angles(0, 0, rad(-88)) * CF(-0.9, 0, 0) + cal.caidaD
	local cc = A.Max.fk(pie * CF(0, A.Max.alt, 0), cal.SOSTENER)
	for _, n in ipairs({"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"}) do
		local q = A.Max.m:FindFirstChild(n)
		if q and cc[q] then
			local pos = cc[q].Position
			local look = cc[q].UpVector
			local s = Instance.new("Part") s.Name = "S" s.Material = Enum.Material.Mud s.Color = C3(62, 42, 26)
			s.Size = V(math.min(q.Size.X, q.Size.Z) * 0.95, 0.02, q.Size.Y * 0.95)
			s.Anchored = true s.CanCollide = false s.CanQuery = false
			s.CFrame = CFrame.lookAt(V(pos.X, techo + 0.012, pos.Z), V(pos.X, techo + 0.012, pos.Z) + plano(look).Unit)
			s.Parent = P.silueta s:SetAttribute("Pos", s.CFrame) s.CFrame = FUERA
		end
	end
end

-- ================= MAX =================
local function teclaPress(s, t0, dur) -- 0..1..0
	if s < t0 or s > t0 + dur then return 0 end
	return math.sin(math.pi * (s - t0) / dur)
end
local PRESS_MAX = {12.55, 17.15, 23.95}
-- tecla a un costado (brazo izquierdo abajo) cuando Max usa la otra mano cerca de Leo
function E.ladoTecla(t, s)
	local function v(a, b, c, d, x) return math.min(u(x, a, b), 1 - u(x, c, d)) end
	if s >= 9.9 and s < 11.9 then return v(9.9, 10.15, 11.5, 11.9, s) end
	if s >= 13.75 and s < 17.05 then return v(13.75, 14.0, 16.75, 17.05, s) end
	if t >= 35.0 and t < 39.3 then return v(35.0, 35.5, 38.8, 39.3, t) end
	if t >= 53.6 and t < 57.5 then return v(53.6, 54.0, 57.0, 57.5, t) end
	return 0
end
local function fMax(t)
	local s = G(t)
	local ang = respirar(t, 0)
	local pie
	local oculto = false
	local conTecla = s >= 3.9
	if t >= 28.2 and t < 29.5 then return nil end -- desarmado (#9)
	-- ---------- intro ----------
	if s < 3.9 then
		pie = mira(M, dlerp(V(0, 0, 1), K - M, u(s, 0.6, 1.2)))
		if s >= 1.0 then ang = suma(ang, {Neck = vv(-22 * u(s, 1.0, 1.4))}) end
	elseif s < 9.4 then
		local d = V(-1, 0, -0.35)
		if s >= 7.5 then d = dlerp(d, V(0, 0, 1), u(s, 7.5, 7.95)) end
		pie = mira(M, d)
		-- se acomoda la fedora
		if s >= 6.9 and s < 8.2 then
			local k = math.min(u(s, 6.9, 7.2), 1 - u(s, 7.9, 8.2))
			ang = suma(ang, {RightShoulder = vv(150 * k, 0, -25 * k), RightElbow = vv(95 * k)})
		end
	-- ---------- intento 1 ----------
	elseif s < 13.7 then
		local paso = math.min(u(s, 10.15, 10.45), 1 - u(s, 11.0, 11.4))
		pie = mira(M + V(0, 0, cal.dzCach * paso), V(0, 0, 1))
		local sh = 0
		if s >= 10.3 and s < 10.55 then sh = 165 * u(s, 10.3, 10.55)
		elseif s >= 10.55 and s < 10.8 then sh = 165 + (cal.cachetada - 165) * u(s, 10.55, 10.8)
		elseif s >= 10.8 and s < 11.7 then sh = cal.cachetada * (1 - u(s, 11.2, 11.7)) end
		if sh > 0 then ang = suma(ang, {RightShoulder = vv(sh, 0, cal.cachetadaZ * math.min(1, sh / 100) * (1 - u(s, 10.85, 11.05))), RightElbow = vv(5)}) end
		if s >= 12.2 then ang = suma(ang, {Neck = vv(-25 * u(s, 12.2, 12.4))}) end
	-- ---------- intento 2 ----------
	elseif s < 18.3 then
		local ML = cal.ML
		if s < 13.8 then pie = mira(M, V(0, 0, 1))
		elseif s < 14.5 then
			local k = u(s, 13.8, 14.5)
			pie = mira(M:Lerp(ML, k), ML - M)
			ang = suma(ang, caminar((s - 13.8) * 11, 0.8))
		else
			local th = cal.inclina * u(s, 14.6, 14.9)
			pie = mira(ML, V(0, 0, 1))
			if s < 16.45 then
				if s >= 16.05 then th = th - 2.5 * math.abs(math.sin((s - 16.05) * 22)) ang = suma(ang, {Neck = vv(-10, -20)}) end
				pie = pie * CF(0.9, 0, 0) * CFrame.Angles(0, 0, rad(-th)) * CF(-0.9, 0, 0)
				ang = suma(ang, {Neck = vv(-4, 15)})
			else
				local k = math.clamp((s - 16.45) / 0.45, 0, 1) k = k * k
				pie = pie * CF(0.9, 0, 0) * CFrame.Angles(0, 0, rad(-(cal.inclina + (88 - cal.inclina) * k))) * CF(-0.9, 0, 0) + cal.caidaD * k
				if s > 16.9 then ang = suma(ang, {Neck = vv(-10)}) end
			end
		end
	-- ---------- intento 3 ----------
	elseif s < 25.1 then
		pie = mira(M, V(0, 0, 1))
		if s >= 23.6 then ang = suma(ang, {Neck = vv(-20 * u(s, 23.6, 23.8))}) end
	-- ---------- montaje ----------
	elseif t < 27.3 then -- #4 confeti
		pie = mira(M, V(0, 0, 1))
		local k = math.min(u(t, 25.4, 25.6), 1 - u(t, 26.0, 26.5))
		ang = suma(ang, {RightShoulder = vv(165 * k, 0, -20 * k), RightElbow = vv(10 * k)})
	elseif t < 29.5 then -- #9 reverencia (antes de desarmarse)
		pie = mira(M, V(0, 0, 1))
		local k = u(t, 27.5, 28.0)
		ang = suma(ang, {Waist = vv(-38 * k), Neck = vv(-15 * k), RightShoulder = vv(-10 * k), LeftShoulder = vv(-10 * k)})
	elseif t < 31.7 then -- #17 saludo militar
		pie = mira(M, V(0, 0, 1))
		local k = u(t, 29.7, 30.0)
		ang = suma(ang, {RightShoulder = vv(95 * k, 0, -55 * k), RightElbow = vv(125 * k)})
	elseif t < 34.0 then -- #26 ramo
		pie = mira(M, V(0, 0, 1))
		ang = suma(ang, {RightShoulder = vv(70), RightElbow = vv(25)})
	-- ---------- #27 ----------
	else
		pie = mira(M, V(0, 0, 1))
		if t < 41.2 then
			local k = math.min(u(t, 35.8, 37.0), 1 - u(t, 38.2, 38.8))
			ang = suma(ang, {RightShoulder = vv(cal.choqueSh * k), RightElbow = vv(cal.choque * k)})
		end
		if t >= 41.2 and t < 44.6 then ang = suma(ang, {Neck = vv(8 * u(t, 41.2, 41.6))}) end
		-- presiona desesperado (47.3-47.8) y queda con las manos vacías
		if t >= 47.2 and t < 48.0 then
			local k = 0.5 + 0.5 * math.sin((t - 47.2) * 30)
			ang = suma(ang, mezclar(cal.LISTO, cal.PRESION, k))
		end
		if t >= 47.8 then conTecla = false end
		-- palmadas finales (Max da un paso hacia el puño de Leo)
		if t >= 54.0 then pie = mira(M + V(0, 0, cal.dzPalma * math.min(u(t, 54.0, 54.3), 1 - u(t, 56.4, 56.8))), V(0, 0, 1)) end
		local sh, el = 0, 0
		for _, g in ipairs({{54.3, 54.55, 54.7}, {55.35, 55.6, 55.75}}) do
			if t >= g[1] and t < g[2] then sh = 165 * u(t, g[1], g[2]) el = cal.palmaEl * u(t, g[1], g[2])
			elseif t >= g[2] and t < g[3] then sh = 165 + (cal.palma.X - 165) * u(t, g[2], g[3]) el = cal.palmaEl
			elseif t >= g[3] and t < g[3] + 0.6 then sh = cal.palma.X el = cal.palmaEl
				if g[1] > 55 then sh = cal.palma.X * (1 - u(t, g[3] + 0.3, g[3] + 0.6)) end
			end
		end
		if t >= 54.7 + 0.6 and t < 55.35 then sh = cal.palma.X * (1 - u(t, 55.3, 55.35)) el = cal.palmaEl end
		if sh > 0 then ang = suma(ang, {RightShoulder = vv(sh, 0, cal.palmaZ * math.min(1, sh / 90)), RightElbow = vv(el)}) end
		if t >= 56.0 then local k = u(t, 56.0, 56.3) ang = suma(ang, {RightShoulder = vv(150 * k, 0, -30 * k), RightElbow = vv(20 * k), LeftShoulder = vv(0, 0, 0)}) end
	end
	-- mano izquierda con la tecla
	local bl = E.ladoTecla(t, s)
	if conTecla then ang = suma(mezclar(cal.SOSTENER, cal.LADO, bl), ang)
		-- mano derecha presionando (insertos)
		for _, p0 in ipairs(PRESS_MAX) do
			if s >= p0 - 0.25 and s < p0 + 0.45 then
				local k = teclaPress(s, p0 - 0.05, 0.35)
				local lista = math.min(u(s, p0 - 0.25, p0 - 0.1), 1 - u(s, p0 + 0.3, p0 + 0.45))
				ang = suma(ang, mezclar({}, mezclar(cal.LISTO, cal.PRESION, k), lista))
			end
		end
	elseif t >= 47.8 then ang = suma(ang, {LeftShoulder = vv(30 * (1 - u(t, 48.0, 48.5))), LeftElbow = vv(62 * (1 - u(t, 48.0, 48.5)))}) end
	ang = suma(ang, hablar(t, HABLA_MAX))
	return pie, ang, conTecla, bl
end

-- ================= LEO =================
local function fLeo(t)
	local s = G(t)
	local ang = respirar(t, 1.3)
	local pie
	if s < 6.9 then return nil end
	local P0 = V(math.max(cal.ladoCamion + 1.15, O.X + 8.7), O.Y + 0.4, O.Z + 4.6)
	if s < 8.0 then
		pie = mira(P0, V(1, 0, 0.2))
	elseif s < 9.3 then
		local k = u(s, 8.0, 9.0)
		pie = mira(P0:Lerp(L, k), dlerp(V(1, 0, 0.2), V(0, 0, -1), u(s, 8.2, 9.1)))
		if s < 9.0 then ang = suma(ang, caminar((s - 8.0) * 10, 0.6 * (1 - u(s, 8.7, 9.0)))) end
	elseif s < 13.7 then
		local d = V(0, 0, -1)
		if s >= 11.3 then d = dlerp(d, (ARBOL:GetPivot().Position - L), u(s, 11.3, 11.8)) end
		pie = mira(L, d)
		-- saludo
		if s >= 9.55 and s < 10.25 then local k = math.min(u(s, 9.55, 9.75), 1 - u(s, 10.05, 10.25)) ang = suma(ang, {RightShoulder = vv(150 * k, 0, 25 * k), RightElbow = vv(20 * k + 15 * math.sin(s * 18) * k)}) end
		-- ofrece el puño
		if s >= 10.3 and s < 11.2 then local k = math.min(u(s, 10.3, 10.55), 1 - u(s, 10.9, 11.2)) ang = suma(ang, {RightShoulder = vv(45 * k), RightElbow = vv(70 * k)}) end
		-- golpe: cabeza y cuerpo hacia atrás
		if s >= 10.8 and s < 11.4 then local k = math.sin(math.pi * math.clamp((s - 10.8) / 0.6, 0, 1)) pie = pie * CFrame.Angles(rad(11 * k), 0, 0) ang = suma(ang, {Neck = vv(14 * k)}) end
		-- señala las gafas
		if s >= 11.7 and s < 12.6 then local k = math.min(u(s, 11.7, 11.9), 1 - u(s, 12.4, 12.6)) ang = suma(ang, {RightShoulder = vv(100 * k), Neck = vv(14 * k)}) end
	elseif s < 18.3 then
		local mx = cal.ML
		pie = mira(L, dlerp(V(0, 0, -1), mx - L, u(s, 13.8, 14.4)))
		if s > 16.1 then ang = suma(ang, {Neck = vv(-18 * u(s, 16.1, 16.4))}) end
	elseif s < 25.1 then
		pie = mira(L, V(0, 0, -1))
		if s > 20.4 and s < 23.2 then ang = suma(ang, {Neck = vv(0, 0, 12 * u(s, 20.4, 20.8))}) end
	elseif t < 27.3 then
		pie = mira(L, V(0, 0, -1))
		local k = math.sin(math.pi * math.clamp((t - 25.65) / 0.7, 0, 1))
		pie = pie * CFrame.Angles(rad(9 * k), 0, 0)
		ang = suma(ang, {LeftShoulder = vv(60 * k), RightShoulder = vv(60 * k), LeftElbow = vv(90 * k), RightElbow = vv(90 * k)})
	elseif t < 29.5 then
		pie = mira(L, V(0, 0, -1))
		if t > 28.2 then local k = u(t, 28.2, 28.4) ang = suma(ang, {LeftShoulder = vv(40 * k, 0, 20 * k), RightShoulder = vv(40 * k, 0, -20 * k), LeftElbow = vv(110 * k), RightElbow = vv(110 * k)}) end
	elseif t < 31.7 then
		pie = mira(L, V(0, 0, -1))
		ang = suma(ang, {Neck = vv(0, 0, 10)})
	elseif t < 34.0 then
		pie = mira(L + V(0, 0, 0.8 * u(t, 32.3, 32.8)), V(0, 0, -1))
		if t > 32.3 and t < 32.8 then ang = suma(ang, caminar((t - 32.3) * 12, 0.4)) end
	else
		local d = V(0, 0, -1)
		if t >= 44.8 and t < 49.3 then d = dlerp(d, V(-1, 0, 0.35), math.min(u(t, 44.8, 45.5), 1 - u(t, 48.6, 49.3))) end
		pie = mira(L, d)
		if t < 41.2 then local k = math.min(u(t, 35.8, 37.0), 1 - u(t, 38.2, 38.8)) ang = suma(ang, {LeftShoulder = vv(cal.choqueSh * k), LeftElbow = vv(cal.choque * k)}) end
		if t >= 45.6 and t < 47.2 then local k = math.min(u(t, 45.6, 45.8), 1 - u(t, 47.0, 47.2)) ang = suma(ang, {RightShoulder = vv(95 * k)}) end
		if t >= 52.6 and t < 54.0 then ang = suma(ang, {Waist = vv(6 * math.sin((t - 52.6) * 22)), Neck = vv(-10)}) end
		if t >= 54.1 and t < 56.0 then local k = math.min(u(t, 54.1, 54.3), 1 - u(t, 55.85, 56.0)) ang = suma(ang, mezclar({}, cal.PUNO_LEO, k)) end
		if t >= 56.0 then ang = suma(ang, {Waist = vv(5 * math.sin((t - 56) * 20)), LeftShoulder = vv(130 * u(t, 56.0, 56.3), 0, 25)}) end
	end
	ang = suma(ang, hablar(t, HABLA_LEO))
	return pie, ang
end

-- ================= NOOB =================
local function fNoob(t)
	if t < 29.5 then return nil end
	local ang = respirar(t, 2.2)
	local k = u(t, 30.8, 31.1)
	ang = suma(ang, {RightShoulder = vv(95 * k, 0, -55 * k), RightElbow = vv(125 * k)})
	return mira(NB, (M - NB)), ang
end

-- ================= desarme de Max (#9) =================
local roto = nil
local function piezasMax(t, cfsBase)
	local rng = Random.new(3)
	local res = {}
	local c0 = M
	for p in pairs(A.Max.cuerpo) do
		local cf0 = cfsBase[p]
		if cf0 then
			local lado = plano(cf0.Position - (c0 + V(0, 3, 0)))
			local v = V(math.abs(lado.X) * rng:NextNumber(1.5, 3) + rng:NextNumber(0.3, 1.2), rng:NextNumber(7, 11), rng:NextNumber(-2.2, -0.2))
			local w = V(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8))
			local tau = math.max(0, t - 28.2)
			local hy = p.Size.Y / 2 + 0.06
			-- tiempo de aterrizaje
			local y0 = cf0.Position.Y
			local piso = sueloEn(cf0.Position.X + v.X * 0.8) + hy
			local a, b, c = -15, v.Y, y0 - piso
			local tl = (-b - math.sqrt(math.max(0, b * b - 4 * a * c))) / (2 * a)
			local tt = math.min(tau, tl)
			local pos = cf0.Position + V(v.X, 0, v.Z) * tt + V(0, v.Y * tt - 15 * tt * tt, 0)
			pos = V(pos.X, math.max(pos.Y, sueloEn(pos.X) + hy), pos.Z)
			local rot = CFrame.Angles(w.X * tt, w.Y * tt, w.Z * tt)
			if tau >= tl then rot = CFrame.Angles(0, w.Y * tl, 0) end
			res[p] = (tau >= tl) and (CF(pos) * rot) or (CF(pos) * rot * (cf0 - cf0.Position))
		end
	end
	return res
end

-- ================= aplicar =================
local ultimaMax = nil
function E.aplicar(t)
	local s = G(t)
	-- MAX
	local Mx = A.Max
	local pie, ang, conTecla, bl = fMax(t)
	local cfsM
	if pie then
		cfsM = Mx.fk(pie * CF(0, Mx.alt, 0), ang)
		ultimaMax = cfsM
		Mx.poner(cfsM)
	elseif t >= 28.2 and t < 29.5 then
		local b = E._baseRotura or Mx.fk(mira(M, V(0, 0, 1)) * CFrame.Angles(0, 0, 0) * CF(0, Mx.alt, 0), {Waist = vv(-38), Neck = vv(-15)})
		E._baseRotura = b
		local r = piezasMax(t, b)
		Mx.poner(Mx.fk(b[Mx.root], {}, r))
	else Mx.poner({}) end
	-- LEO
	local pl, al = fLeo(t)
	local cfsL
	if pl then cfsL = A.Leo.fk(pl * CF(0, A.Leo.alt, 0), al) A.Leo.poner(cfsL) else A.Leo.poner({}) end
	-- gafas de Leo (en la cara salvo cuando salieron volando en el intento 1)
	local sinGafas = (s >= 10.8 and s < 12.95)
	for _, p in ipairs(P.gafasLeo) do p.LocalTransparencyModifier = sinGafas and 1 or 0 end
	-- gafas volando -> copa del árbol (residuo permanente desde 10.8)
	if t < 10.8 then E._cabezaGolpe = nil end
	if t >= 10.8 then
		local head0 = E._cabezaGolpe
		if not head0 and cfsL then head0 = cfsL[A.Leo.m.Head] E._cabezaGolpe = head0 end
		if head0 then
			local fin = CFrame.lookAt(cal.gafasPos, cal.gafasPos + cal.gafasNormal) * CF(-P.gafasCentro)
			local k = math.clamp((t - 10.8) / 1.1, 0, 1)
			local ref
			if k < 1 then
				local p0, p1 = head0.Position, fin.Position
				local pos = p0:Lerp(p1, k) + V(0, 3.0 * math.sin(math.pi * k), 0)
				ref = CF(pos) * (head0 - head0.Position):Lerp(fin - fin.Position, k) * CFrame.Angles(0, (1 - k) * 14, 0)
			else ref = fin end
			for c, r in pairs(P.gafasRel) do c.CFrame = ref * r end
		end
	else for c in pairs(P.gafasRel) do c.CFrame = FUERA end end
	-- NOOB
	local pn, an = fNoob(t)
	if pn then A.Noob.poner(A.Noob.fk(pn * CF(0, A.Noob.alt, 0), an)) else A.Noob.poner({}) end
	-- CAMIONES
	local zA
	if s < 3.6 then zA = -64 elseif s < 6.2 then zA = -64 + 64 * sal((s - 3.6) / 2.6) else zA = 0 end
	local ocultoA = (s >= 16.0 and s < 17.6)
	if ocultoA then camA:PivotTo(FUERA) else camA:PivotTo(base[camA] + V(0, 0, zA)) end
	if t >= 16.0 then camB:PivotTo(base[camA] + V(0, 0, 28 * suave((t - 16.0) / 1.8) ^ 1.15)) else camB:PivotTo(FUERA) end
	if t >= 34.0 then camC:PivotTo(base[camC]) else camC:PivotTo(FUERA) end
	-- TECLA
	local teclaCF
	if t < 3.9 then
		local k = math.clamp(t / 0.8, 0, 1)
		local y = 30 * (1 - k * k)
		if t > 0.8 and t < 1.05 then y = 0.35 * math.sin(math.pi * (t - 0.8) / 0.25) end
		teclaCF = CF(K + V(0, y, 0)) * CFrame.Angles(0, (1 - k) * 9 + 0.5, 0)
	elseif conTecla and cfsM then
		local raiz = cfsM[Mx.root]
		local frente = raiz * cal.teclaRel
		if bl and bl > 0 then
			local h = cfsM[Mx.m.LeftHand].Position
			local atras = -raiz.LookVector
			-- escondida detrás de la espalda, de canto (la cara superior mira hacia atrás)
			local lado = CFrame.fromMatrix(h + atras * 0.55 + raiz.RightVector * 0.35, raiz.RightVector, atras)
			teclaCF = frente:Lerp(lado, bl)
		else teclaCF = frente end
	end
	if teclaCF and t < 47.8 then E._teclaUlt = teclaCF.Position end
	if t >= 47.8 then teclaCF = nil end
	local press = 0
	for _, p0 in ipairs(PRESS_MAX) do press = math.max(press, teclaPress(s, p0 - 0.05, 0.35)) end
	if t >= 47.2 and t < 47.8 then press = 0.5 + 0.5 * math.sin((t - 47.2) * 30) end
	if teclaCF then
		for p, r in pairs(P.teclaPartes) do
			local c = teclaCF * r
			if p == P.tapa then c = teclaCF * P.tapa0 * CF(0, -0.16 * press, 0) end
			p.CFrame = c
		end
	else for p in pairs(P.teclaPartes) do p.CFrame = FUERA end end
	local grietas = 0
	for _, g in ipairs({13.0, 17.6, 24.4, 27.3, 29.5, 31.7}) do if t >= g then grietas = grietas + 1 end end
	for i, g in ipairs(P.grietas) do g.Visible = i <= grietas end
	-- trozos de la tecla
	for _, q in ipairs(P.trz) do
		if t >= 47.8 then
			local o = E._teclaUlt or M + V(0, 3, 0)
			local tau = t - 47.8
			local piso = sueloEn(o.X + q.v.X * 0.5) + 0.07
			local a, b, c = -20, q.v.Y, o.Y - piso
			local tl = (-b - math.sqrt(math.max(0, b * b - 4 * a * c))) / (2 * a)
			local tt = math.min(tau, tl)
			local pos = o + V(q.v.X, 0, q.v.Z) * tt + V(0, q.v.Y * tt - 20 * tt * tt, 0)
			local rot = tau < tl and CFrame.Angles(q.w.X * tt, q.w.Y * tt, q.w.Z * tt) or CFrame.Angles(0, q.w.Y * tl, 0)
			q.p.CFrame = CF(pos) * rot
		else q.p.CFrame = FUERA end
	end
	-- CONFETI (#4, desde 25.6, residuo)
	for _, c in ipairs(P.conf) do
		if t >= 25.6 then
			local k = math.clamp((t - 25.6) / c.t, 0, 1)
			local o = M + V(-0.4, 6.2, 0.6)
			local pos = o:Lerp(c.dest, k) + V(0, c.alto * math.sin(math.pi * math.min(k, 0.999)) * (1 - k * 0.3), 0)
			if k >= 1 then pos = c.dest end
			local rot = k < 1 and CFrame.Angles(t * 7 + c.yaw, c.yaw, t * 5) or CFrame.Angles(0, c.yaw, 0)
			c.p.CFrame = CF(pos) * rot
		else c.p.CFrame = FUERA end
	end
	-- RAMO
	if t >= 31.7 and t < 34.0 and cfsM then
		local h = cfsM[Mx.m.RightHand]
		P.ramo:PivotTo(h * CF(0, -0.15, -0.35) * CFrame.Angles(rad(-90), 0, 0))
	elseif t >= 34.0 then
		P.ramo:PivotTo(CF(W(11.9, 0, 1.4) + V(0, SUELO_VEREDA - O.Y + 0.28, 0)) * CFrame.Angles(0, rad(35), 0))
	else P.ramo:PivotTo(FUERA) end
	-- SILUETA en el lodo
	for _, s2 in ipairs(P.silueta:GetChildren()) do s2.CFrame = (t >= 17.6) and s2:GetAttribute("Pos") or FUERA end
	-- brillo del choque de puños (#27)
	if t >= 37.0 and t < 37.5 and cfsM then
		local k = (t - 37.0) / 0.5
		local h = cfsM[Mx.m.RightHand].Position
		P.brillo.CFrame = CF(h + V(0, 0, 0.3)) P.brillo.Size = V(1, 1, 1) * (0.3 + 1.6 * k) P.brillo.Transparency = 0.2 + 0.8 * k
	else P.brillo.Transparency = 1 end
	return cfsM, cfsL
end

-- ================= miniatura (pose propia, no es un cuadro del video) =================
function E.miniatura()
	E.aplicar(46.2)
	for _, g in ipairs(P.grietas) do g.Visible = true end
	local Mx = A.Max
	local pie = mira(M, V(1, 0, -0.15))
	local ang = {LeftShoulder = vv(78), LeftElbow = vv(35), RightShoulder = vv(165, 0, -35), RightElbow = vv(95), Neck = vv(6, 0, 4)}
	local root = pie * CF(0, Mx.alt, 0)
	local c = Mx.fk(root, ang)
	Mx.poner(c)
	local h = c[Mx.m.LeftHand].Position
	local tecla = CFrame.lookAt(h + V(0, 0.55, 0), h + V(0, 0.55, 0) + V(1, 0, 0)) * CFrame.Angles(math.rad(-40), 0, 0)
	for q, r in pairs(P.teclaPartes) do q.CFrame = tecla * r end
	pcall(Caras.poner, Mx.m, "miedo") pcall(Caras.poner, A.Leo.m, "sorpresa") pcall(Caras.poner, A.Noob.m, "decidido")
	local cab = c[Mx.m.Head].Position
	return CFrame.lookAt(cab + V(6.4, -0.6, 2.2), cab + V(0, -1.3, -0.9))
end

-- caras por tiempo real
E.caras = {
	{0, "Max", "sorpresa"}, {1.3, "Max", "sospecha"}, {3.9, "Max", "decidido"}, {6.9, "Max", "feliz"}, {7.0, "Leo", "feliz"},
	{10.8, "Leo", "sorpresa"}, {10.8, "Max", "sorpresa"}, {11.6, "Leo", "preocupado"}, {12.2, "Max", "preocupado"},
	{13.7, "Max", "decidido"}, {13.7, "Leo", "feliz"}, {16.05, "Max", "sorpresa"}, {16.45, "Leo", "sorpresa"}, {17.0, "Max", "preocupado"},
	{18.3, "Max", "decidido"}, {18.3, "Leo", "feliz"}, {20.4, "Leo", "sospecha"}, {20.4, "Max", "sospecha"}, {23.3, "Max", "preocupado"},
	{25.1, "Max", "feliz"}, {25.7, "Leo", "sorpresa"}, {27.3, "Max", "decidido"}, {27.3, "Leo", "normal"}, {28.2, "Leo", "miedo"},
	{29.5, "Max", "decidido"}, {29.5, "Leo", "sospecha"}, {29.5, "Noob", "feliz"}, {30.8, "Noob", "decidido"}, {31.7, "Max", "feliz"}, {31.7, "Leo", "sospecha"},
	{34.0, "Max", "decidido"}, {34.0, "Leo", "normal"}, {37.0, "Max", "feliz"}, {37.0, "Leo", "feliz"}, {44.8, "Leo", "sospecha"},
	{45.6, "Leo", "sorpresa"}, {46.4, "Max", "preocupado"}, {47.3, "Max", "miedo"}, {49.4, "Max", "preocupado"}, {49.4, "Leo", "normal"},
	{51.0, "Max", "normal"}, {52.4, "Leo", "feliz"}, {54.75, "Max", "sorpresa"}, {55.2, "Max", "feliz"},
}
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
end
function E.parpadear(t)
	local on = (t % 2.7) < 0.12
	for _, a in pairs(A) do if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end end
end

-- ================= revisión de choques (se usa en modo edición) =================
function E.revisar(paso)
	paso = paso or 0.1
	local env = {}
	for _, n in ipairs({"Casas", "Deco", "Camiones"}) do table.insert(env, SET[n]) end
	local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = env
	local cuerpoNombres = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
	local sondas = Instance.new("Folder") sondas.Name = "Sondas" sondas.Parent = workspace
	local lista = {}
	for n, a in pairs(A) do
		for _, p in ipairs(a.partes) do
			if cuerpoNombres[p.Name] then
				local q = Instance.new("Part") q.Name = n .. "." .. p.Name q.Size = p.Size * 0.8 q.Anchored = true q.CanCollide = false q.Transparency = 1 q.Parent = sondas
				q:SetAttribute("Actor", n)
				table.insert(lista, {p = p, q = q, n = n})
			end
		end
	end
	local opA = OverlapParams.new() opA.FilterType = Enum.RaycastFilterType.Include opA.FilterDescendantsInstances = {sondas}
	local malos = {}
	local function nota(k, t) if not malos[k] then malos[k] = {t, t} else malos[k][2] = t end end
	for t = 0, 60, paso do
		E.aplicar(t)
		for _, x in ipairs(lista) do x.q.CFrame = x.p.CFrame end
		for _, x in ipairs(lista) do
			if x.p.Position.Y > O.Y - 50 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.SetCtrlZ.", ""), t) end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					if m and m ~= x.n and x.n < m then nota(x.q.Name .. " x " .. q.Name, t) end
				end
				local bajo = 1e9 for _, c in ipairs(esquinas(x.p.CFrame, x.p.Size)) do bajo = math.min(bajo, c.Y) end
				if bajo < sueloEn(x.p.Position.X) - 0.15 and bajo > O.Y - 5 then nota(x.q.Name .. " bajo el suelo", t) end
			end
		end
	end
	sondas:Destroy()
	local out = {}
	for k, r in pairs(malos) do table.insert(out, string.format("%.1f-%.1f %s", r[1], r[2], k)) end
	table.sort(out)
	return out
end
return E
]==] e.Parent = f
local p = Instance.new("ModuleScript") p.Name = "Planos" p.Source = [==[-- Planos de "Cuando tienes Ctrl+Z en la vida real" (ModuleScript en ReplicatedStorage/ShortCtrlZ/Planos)
-- s = foco (Max, Leo, Noob, Tecla, Gafas) + d (dirección hacia la cámara) + dist; o p = punto + cam = posición.
-- mov: in / out / still / snap / whip / grua (cam -> cam2, p -> p2) / orbita (orb = {radio, alto, ang0, ang1})
local V = Vector3.new
local O = V(0, 220, -500)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 60.0
local PAR = W(9.9, 2.7, 1.1) -- centro de la pareja Max-Leo
P.planos = {
	-- GANCHO: cae la tecla
	{t0 = 0.0, t1 = 0.8, s = "Tecla", d = V(0.35, -0.75, -0.55), dist = 4.5, fov = 50, mov = "still"},
	{t0 = 0.8, t1 = 1.4, s = "Tecla", d = V(0.75, 0.3, 0.6), dist = 4.2, ly = 0.2, fov = 48, mov = "snap", shake = true},
	{t0 = 1.4, t1 = 2.6, s = "Max", d = V(0.95, 0.12, -0.35), dist = 4.6, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 2.6, t1 = 3.9, p = W(10.9, 1.6, -0.9), cam = W(14.2, 3.6, -3.6), fov = 48, mov = "in"},
	-- LLEGA EL CAMIÓN
	{t0 = 3.9, t1 = 5.2, p = W(5, 2.4, -14), cam = W(12.5, 3.4, 7.5), fov = 46, mov = "in"},
	{t0 = 5.2, t1 = 6.9, s = "Max", d = V(-1, 0.1, 0.25), dist = 4.4, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 6.9, t1 = 8.0, s = "Max", d = V(-0.6, 0.22, -0.7), dist = 3.6, ly = -0.2, fov = 40, mov = "still", dutch = 5},
	{t0 = 8.0, t1 = 8.8, s = "Leo", d = V(1, 0.12, 0.55), dist = 6.5, ly = -0.8, fov = 48, mov = "out"},
	{t0 = 8.8, t1 = 9.6, s = "Max", d = V(0.3, 0.06, 1), dist = 4.0, ly = -0.3, fov = 40, mov = "still"},
	-- INTENTO 1
	{t0 = 9.6, t1 = 10.4, p = PAR, cam = W(17.5, 3.6, 1.0), fov = 48, mov = "in"},
	{t0 = 10.4, t1 = 10.9, p = W(9.9, 3.9, 1.7), cam = W(15.6, 4.4, 1.2), fov = 44, mov = "in"},
	{t0 = 10.9, t1 = 11.6, s = "Leo", d = V(0.9, 0.1, -0.45), dist = 4.5, ly = -0.2, fov = 44, mov = "snap", shake = true},
	{t0 = 11.6, t1 = 12.2, s = "Gafas", d = V(-0.85, 0.15, -0.5), dist = 5.5, fov = 44, mov = "in"},
	{t0 = 12.2, t1 = 12.6, s = "Max", d = V(0.5, 0.1, 1), dist = 3.8, ly = -0.3, fov = 40, mov = "still", dutch = 5},
	{t0 = 12.6, t1 = 13.0, s = "Tecla", d = V(0.35, 0.9, 0.55), dist = 2.8, fov = 46, mov = "snap"},
	{t0 = 13.0, t1 = 13.7, p = W(9.6, 2.5, 0.9), cam = W(17.2, 3.8, -3.0), fov = 50, mov = "still", shake = true},
	-- INTENTO 2
	{t0 = 13.7, t1 = 14.7, p = W(9.4, 2.6, -0.5), cam = W(16.5, 4.0, -6.5), fov = 48, mov = "in"},
	{t0 = 14.7, t1 = 16.0, s = "Max", d = V(0.8, 0.1, 0.6), dist = 5.2, ly = -0.4, fov = 44, mov = "in"},
	{t0 = 16.0, t1 = 16.7, p = W(7.0, 1.6, -2.6), cam = W(15.5, 4.5, -10.5), fov = 50, mov = "still"},
	{t0 = 16.7, t1 = 17.2, p = W(5.2, 0.6, -2.6), cam = W(5.8, 8.5, -0.8), fov = 50, mov = "snap", shake = true},
	{t0 = 17.2, t1 = 17.6, s = "Tecla", d = V(0.25, 1, 0.35), dist = 2.8, fov = 46, mov = "snap"},
	{t0 = 17.6, t1 = 18.3, p = W(7.5, 2.0, -1.5), cam = W(16, 4.2, -8.5), fov = 50, mov = "still", shake = true},
	-- INTENTO 3
	{t0 = 18.3, t1 = 19.0, p = W(10.4, 2.7, 1.1), cam = W(4.6, 3.5, 11.5), fov = 48, mov = "in"},
	{t0 = 19.0, t1 = 20.4, p = PAR, cam = W(17.6, 3.2, 1.55), fov = 46, mov = "still"},
	{t0 = 20.4, t1 = 21.6, s = "Leo", d = V(-0.3, 0.06, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "still"},
	{t0 = 21.6, t1 = 23.3, s = "Leo", d = V(-0.4, 0.1, -1), dist = 3.8, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 23.3, t1 = 24.0, s = "Max", d = V(0.4, 0.05, 1), dist = 3.6, ly = -0.3, fov = 40, mov = "still", dutch = -6},
	{t0 = 24.0, t1 = 24.4, s = "Tecla", d = V(-0.3, 1, 0.5), dist = 2.6, fov = 46, mov = "snap", shake = true},
	{t0 = 24.4, t1 = 25.1, p = W(9.8, 2.5, 1.0), cam = W(16.8, 3.6, 6.5), fov = 50, mov = "still", shake = true},
	-- MONTAJE
	{t0 = 25.1, t1 = 27.3, p = W(9.9, 2.8, 1.1), cam = W(16.2, 3.7, -1.8), fov = 52, mov = "in"},
	{t0 = 27.3, t1 = 29.5, p = W(9.9, 2.3, 1.1), cam = W(16.6, 3.3, 4.2), fov = 50, mov = "still"},
	{t0 = 29.5, t1 = 30.6, s = "Max", d = V(0.7, 0.1, 0.9), dist = 4.4, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 30.6, t1 = 31.7, s = "Noob", d = V(1, 0.12, -0.35), dist = 6, ly = -0.4, fov = 44, mov = "in"},
	{t0 = 31.7, t1 = 34.0, p = W(9.9, 2.7, 1.3), cam = W(16.5, 3.5, -2.0), fov = 50, mov = "in"},
	-- UNDO #27
	{t0 = 34.0, t1 = 35.2, p = PAR, mov = "orbita", orb = {6.8, 0.6, 20, 60}, fov = 46},
	{t0 = 35.2, t1 = 37.0, s = "Max", d = V(0.5, 0.08, 1), dist = 4.2, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 37.0, t1 = 38.6, p = W(8.7, 3.4, 1.6), cam = W(14.5, 3.7, 1.6), fov = 40, mov = "in"},
	{t0 = 38.6, t1 = 41.2, s = "Leo", d = V(-0.4, 0.08, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "in"},
	-- REVELACIÓN
	{t0 = 41.2, t1 = 44.8, p = PAR, cam = W(14.5, 4.0, -1.0), p2 = W(3.5, 0, 5), cam2 = W(17, 30, 4.5), fov = 46, fov2 = 52, mov = "grua"},
	{t0 = 44.8, t1 = 47.2, s = "Leo", d = V(-0.5, 0.15, 1), dist = 4.5, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 47.2, t1 = 47.8, s = "Max", d = V(0.5, 0.05, 1), dist = 3.4, ly = -0.3, fov = 40, mov = "snap", dutch = 8},
	{t0 = 47.8, t1 = 49.4, p = W(10.9, 2.4, 0.8), cam = W(14.0, 5.0, -1.8), fov = 48, mov = "still", shake = true},
	{t0 = 49.4, t1 = 50.5, p = PAR, cam = W(17.2, 3.3, 1.55), fov = 46, mov = "still"},
	{t0 = 50.5, t1 = 52.4, s = "Max", d = V(0.35, 0.05, 1), dist = 3.8, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 52.4, t1 = 54.0, s = "Leo", d = V(-0.35, 0.08, -1), dist = 4.0, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 54.0, t1 = 56.2, p = PAR, cam = W(17.5, 3.6, 1.0), fov = 46, mov = "in"},
	{t0 = 56.2, t1 = 60.0, p = PAR, cam = W(19, 5, -4), p2 = W(8, 2, 6), cam2 = W(26, 15, -14), fov = 48, mov = "grua"},
}
for i, x in ipairs(P.planos) do x.n = i end
return P
]==] p.Parent = f
local r = Instance.new("LocalScript") r.Name = "Rodaje_CtrlZ" r.Source = [==[-- Rodaje de "Cuando tienes Ctrl+Z en la vida real" (LocalScript en StarterPlayerScripts/Rodaje_CtrlZ)
-- Toda la escena se anima en el cliente con el mismo reloj que la cámara (sin tirones de red). Vertical por giro de 90°.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
UIS.MouseIconEnabled = false
if plr.Character then plr.Character:Destroy() end
plr.CharacterAdded:Connect(function(c) task.wait() c:Destroy() end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 100 gui.Parent = plr:WaitForChild("PlayerGui")
local tapa = Instance.new("Frame") tapa.Size = UDim2.fromScale(1, 1) tapa.BorderSizePixel = 0 tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0) tapa.Parent = gui

local carpeta = RS:WaitForChild("ShortCtrlZ")
local E = require(carpeta:WaitForChild("Escena"))
local Planos = require(carpeta:WaitForChild("Planos"))
local S = Planos.planos
E.preparar(workspace)
E.aplicar(0)
cam.CFrame = CFrame.lookAt(E.W(14, 4, -4), E.W(10, 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
task.wait(2.5) -- deja cargar texturas
if workspace:GetAttribute("MiniaturaCtrlZ") then
	tapa.Visible = false
	local cf = E.miniatura()
	RunService:BindToRenderStep("MiniCtrlZ", Enum.RenderPriority.Camera.Value + 1, function()
		cam.FieldOfView = 50
		cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	end)
	print("MINIATURA lista")
	return
end
local T0 = os.clock() + 1.5
print("READY T0 fijado")

local ultimo = {}
local plano_n, hecho = 0, false
local function punto(sp)
	if sp.s then
		local f = E.focos[sp.s]
		local p = f and f()
		if p and p.Y > E.O.Y - 50 then return p end
		return ultimo[sp.n] or (sp.p or E.W(10, 3, 1.5))
	end
	return sp.p
end
RunService:BindToRenderStep("RodajeCtrlZ", Enum.RenderPriority.Camera.Value + 1, function()
	local t = os.clock() - T0
	if t < 0 then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif t >= Planos.total then tapa.Visible = true tapa.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	else tapa.Visible = false end
	local tt = math.clamp(t, 0, Planos.total - 0.001)
	local ok, err = pcall(E.aplicar, tt)
	if not ok then warn("aplicar: " .. tostring(err)) end
	E.ponerCaras(tt) E.parpadear(tt)
	local sp = S[1]
	for _, x in ipairs(S) do if tt >= x.t0 then sp = x end end
	if sp.n ~= plano_n and t >= 0 then plano_n = sp.n print(string.format("SHOT %d %.2f %.2f", sp.n, sp.t0, sp.t1)) end
	if t >= Planos.total and not hecho then hecho = true print("DONE") end
	local lt = tt - sp.t0
	local du = sp.t1 - sp.t0
	local u = math.clamp(lt / du, 0, 1)
	local e = u * u * (3 - 2 * u)
	local base = punto(sp)
	ultimo[sp.n] = base
	local objetivo = base + Vector3.new(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then
		if lt < 0.3 then k = 1.4 - 0.4 * (lt / 0.3) else k = 1 - 0.05 * (lt - 0.3) / math.max(du - 0.3, 0.1) end
	end
	local pos
	local fov = sp.fov or 50
	if sp.mov == "grua" then
		local g = e
		objetivo = sp.p:Lerp(sp.p2, g) pos = sp.cam:Lerp(sp.cam2, g)
		fov = fov + ((sp.fov2 or fov) - fov) * g
	elseif sp.mov == "orbita" then
		local o = sp.orb local a = math.rad(o[3] + (o[4] - o[3]) * e)
		pos = objetivo + Vector3.new(math.cos(a) * o[1], o[2], math.sin(a) * o[1])
	elseif sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	local roll = 90 + (sp.dutch or 0)
	if sp.mov == "whip" then roll = roll - 360 * (1 - u) ^ 3 end
	local cf = CFrame.lookAt(pos, objetivo)
	if sp.shake and lt > 0.05 then
		local a = math.max(0, 0.6 - (lt - 0.05))
		cf = cf * CFrame.new(math.sin(t * 70) * a * 0.35, math.sin(t * 53) * a * 0.35, 0)
	end
	cam.FieldOfView = fov
	cam.CFrame = cf * CFrame.Angles(0, 0, math.rad(roll))
end)
]==] r.Parent = SPS

-- Luz: sin destellos que tapen las caras (sin rayos de sol, bloom suave, sin glare) y el sol detrás de las cámaras del jardín (+X)
local Lg = game:GetService("Lighting")
for _, e in ipairs(Lg:GetChildren()) do
	if e:IsA("SunRaysEffect") then e.Intensity = 0 e.Enabled = false end
	if e:IsA("BloomEffect") then e.Intensity = 0.15 e.Threshold = 2.2 e.Size = 18 end
	if e:IsA("Atmosphere") then e.Glare = 0 e.Haze = math.min(e.Haze, 0.4) end
end
local mejor, mt, ml = -1e9, Lg.ClockTime, Lg.GeographicLatitude
for _, lat in ipairs({-40, -20, 0, 20, 41, 60}) do
	for ct = 8.5, 16.5, 0.25 do
		Lg.GeographicLatitude = lat Lg.ClockTime = ct
		local d = Lg:GetSunDirection()
		if d.Y > 0.42 and d.Y < 0.75 then local sc = d.X - math.abs(d.Z) * 0.3 if sc > mejor then mejor, mt, ml = sc, ct, lat end end
	end
end
Lg.GeographicLatitude = ml Lg.ClockTime = mt
print("LUZ sol", tostring(Lg:GetSunDirection()), "hora", mt, "lat", ml)
game:GetService("Players").CharacterAutoLoads = false
workspace:SetAttribute("MiniaturaCtrlZ", MINI == true)
print("INSTALADO CtrlZ", MINI == true)
