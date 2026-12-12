-- Escena del short "Si nadie te espera, no puedes volver a casa" (ModuleScript ReplicatedStorage/ShortCASA/Escena)
-- Mismo motor cinemático que Mejor Amigo (piezas ancladas, sin física). Parque de SetAbrazos + la isla de noche de SetCASA.
-- E.preparar(destino), E.aplicar(t), E.luz(t), E.ponerCaras(t), E.parpadear(t), E.revisar(paso, total), E.miniatura()
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)

local function W(x, y, z) return O + V(x, y, z) end

E.O = O E.W = W
E.TOTAL = 36.5
local SET = workspace:WaitForChild("SetAbrazos")
local SCA = workspace:WaitForChild("SetCASA")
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

-- ================= isla de noche (y = 300) =================
local RO = O + V(60, 300, 0)
local FY = RO.Y
local FYI = RO.Y + 0.17                      -- piso de adentro (alfombra)
local function PL(x, z) return RO + V(x, 0, z) end
local MD = PL(0.2, 1.5)                      -- Max frente a su puerta
local MD2 = PL(-0.9, 1.6)                    -- Max en la segunda noche (deja libre el lado derecho)
local MB = PL(-4.4, 6.0)                     -- Max junto a la banca
local LD = PL(0, -4.0)                       -- Leo esperando adentro
E.RO, E.PL = RO, PL

-- ================= plaza de dia =================
local MX = W(6.0, 0, -1.6)
local LP = W(2.6, 0, 0.9)
local D_ML = V(-0.45, 0, 1).Unit
local D_LM = V(1, 0, 0.3).Unit
local FONDO = {V1 = {W(9.0, 0, 7.6), V(0.3, 0, -1)}, V2 = {W(11.4, 0, 3.6), V(-0.6, 0, -1)}, V3 = {W(3.6, 0, -8.2), V(1, 0, 0.4)}, V4 = {W(16.0, 0, 3.6), V(-0.5, 0, -1)}, V5 = {W(18.5, 0, 8.4), V(-1, 0, -0.3)}, K1 = {W(20.0, 0, -2.2), V(-1, 0, 0.2)}}

-- ================= tiempos =================
local DIA0, DIA1 = 10.6, 16.6                -- la escena de dia en la plaza
local ABRE0, ABRE1 = 18.6, 19.9              -- la puerta se abre sola
local VASO = 28.4                            -- Leo le pasa un vaso a Max
local GIRO0, GIRO1 = 31.0, 31.7              -- Max se voltea a la camara
local function deDia(t) return t >= DIA0 and t < DIA1 end
E.deDia = deDia

local HABLA = {
	Max = {{13.0, 14.1}, {22.6, 23.9}, {27.4, 28.5}},
	Leo = {{11.0, 12.5}, {20.8, 22.1}, {24.4, 26.8}},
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
local CRUZA = {LeftShoulder = vv(50, 0, 22), RightShoulder = vv(50, 0, -22), LeftElbow = vv(105), RightElbow = vv(105)}
local EMPUJA = {LeftShoulder = vv(88, 0, 10), RightShoulder = vv(88, 0, -10), LeftElbow = vv(25), RightElbow = vv(25)}
local MANO = {RightShoulder = vv(82, 0, -6), RightElbow = vv(20)}
local DOSVASOS = {LeftShoulder = vv(38, 0, 8), RightShoulder = vv(38, 0, -8), LeftElbow = vv(62), RightElbow = vv(62)}
local DAVASO = {RightShoulder = vv(70, 0, -4), RightElbow = vv(14)}
local function frio(t) return {LeftShoulder = vv(46, 0, 26), RightShoulder = vv(46, 0, -26), LeftElbow = vv(112 + 3 * math.sin(t * 40)), RightElbow = vv(112 + 3 * math.sin(t * 40 + 1)), Waist = vv(-4, 0, 1.2 * math.sin(t * 38)), Neck = vv(-8)} end

-- ================= props =================
local PRP = SCA.Props
local PUERTA = SCA.CasaMax.Puerta
local POMO = SCA.CasaMax.Pomo
local PUERTA0 = PUERTA:GetAttribute("CF0") or PUERTA.CFrame
local POMO0 = POMO:GetAttribute("CF0") or POMO.CFrame
if not POMO:GetAttribute("CF0") then POMO:SetAttribute("CF0", POMO.CFrame) end
local BAR = SCA.Barrera
local LUZIN = SCA.CasaMax.LuzAdentro.Interior
local VENT = {SCA.CasaMax.VentanaIzq, SCA.CasaMax.VentanaDer}
-- la casa de Max no tiene puerta: se ve el hueco oscuro, pero la barrera no deja pasar
PUERTA.CFrame = FUERA2 POMO.CFrame = FUERA2
pcall(function() SCA.CasaMax.Alfombra.CanQuery = false end)
local function abrirPuerta(k) end
local VERT = CFrame.Angles(0, 0, rad(90))
local function vaso(i, mano)
	local v, j = PRP["Vaso" .. i], PRP["Jugo" .. i]
	if not mano then v.CFrame = FUERA2 j.CFrame = FUERA2 return end
	local p = mano.Position - V(0, 0.15, 0)
	v.CFrame = CF(p) * VERT
	j.CFrame = CF(p + V(0, 0.26, 0)) * VERT
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresCASA") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresCASA" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortCASA"):WaitForChild("Reparto")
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
	E.focos.Pareja = function() return (A.Max.m.Head.Position + A.Leo.m.Head.Position) / 2 end
	E.calibrar()
	print("PREPARAR listo")
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Le = A.Max, A.Leo
	-- noche: Max frente a la puerta mira a Leo adentro
	local rMD = raizDe(Mx, MD, V(0, 0, -1), FY)
	local rLD = raizDe(Le, LD, V(0, 0, 1), FYI)
	local rMD2 = raizDe(Mx, MD2, V(0.25, 0, -1), FY)
	local hMD, hLD = Mx.fk(rMD, {})[Mx.m.Head].Position, Le.fk(rLD, {})[Le.m.Head].Position
	local hMD2 = Mx.fk(rMD2, {})[Mx.m.Head].Position
	cal.MD_L = cabeza(Mx, rMD2, {}, hLD)
	cal.LD_M = cabeza(Le, rLD, {}, hMD2)
	cal.MD_PUERTA = cabeza(Mx, rMD, {}, hMD + V(0, -0.6, -3))
	cal.MD2_PUERTA = cabeza(Mx, rMD2, {}, hMD2 + V(0.7, -0.6, -3))
	local rMB = raizDe(Mx, MB, V(0.35, 0, 1), FY)
	local hMB = Mx.fk(rMB, {})[Mx.m.Head].Position
	cal.MB_CASAS = cabeza(Mx, rMB, {}, PL(22, -1) + V(0, 5, 0))
	-- dia: Max esquiva la mirada de Leo
	local rM = raizDe(Mx, MX, D_ML)
	local rL = raizDe(Le, LP, D_LM)
	local hM, hL = Mx.fk(rM, {})[Mx.m.Head].Position, Le.fk(rL, {})[Le.m.Head].Position
	cal.M_L = cabeza(Mx, rM, {}, hL)
	cal.L_M = cabeza(Le, rL, {}, hM)
	cal.M_NO = cabeza(Mx, rM, {}, hM + V(4, -0.2, 2.5))
	print("CAL listo")
end

-- ================= MAX =================
local function fMax(t)
	local Mx = A.Max
	local ang = respirar(t, 0)
	if deDia(t) then
		ang = suma(ang, hacia({}, cal.M_L, 0.45 * (1 - ven(t, 12.7, 13.0, 16.0, 16.5))))
		ang = suma(ang, hacia({}, cal.M_NO, ven(t, 12.8, 13.2, 16.2, 16.6)))
		ang = hacia(ang, suma(ang, CRUZA), ven(t, 14.2, 14.6, 16.2, 16.6))
		local root, c = plantar(Mx, MX, D_ML, ang)
		return root, c, {habla = habla("Max", t)}
	end
	if t >= 6.2 and t < DIA0 then
		ang = suma(ang, frio(t))
		ang = suma(ang, hacia({}, cal.MB_CASAS, ven(t, 8.4, 8.9, 10.6, 11)))
		local root, c = plantar(Mx, MB, V(0.35, 0, 1), ang, nil, FY)
		return root, c, {habla = false}
	end
	-- frente a la puerta (gancho y despues de la escena de dia)
	if t < 6.2 then
		local k = 0.75 + 0.25 * math.sin(t * 5)
		ang = hacia(ang, suma(ang, EMPUJA), u(t, 0.1, 0.5) * k)
		ang = suma(ang, hacia({}, cal.MD_PUERTA, 0.8))
		ang = suma(ang, {Waist = vv(8 * u(t, 0.1, 0.5))})
	else
		ang = suma(ang, hacia({}, cal.MD2_PUERTA, 0.8 * (1 - u(t, 19.4, 20.4))))
		ang = hacia(ang, suma(ang, MANO), ven(t, 17.6, 18.1, 19.0, 19.5))
		ang = suma(ang, hacia({}, cal.MD_L, u(t, 19.6, 20.4) * (1 - u(t, GIRO0, GIRO1))))
		ang = hacia(ang, suma(ang, DAVASO), ven(t, 28.0, 28.4, 29.6, 30.1))
	end
	local d = (t < 6.2) and V(0, 0, -1) or V(0.25, 0, -1)
	if t >= GIRO0 then d = dlerp(V(0.25, 0, -1), V(0.3, 0, 1), u(t, GIRO0, GIRO1)) end
	local root, c = plantar(Mx, (t < 6.2) and MD or MD2, d, ang, nil, FY)
	return root, c, {habla = habla("Max", t)}
end

-- ================= LEO =================
local function fLeo(t)
	local Le = A.Leo
	if deDia(t) then
		local ang = suma(respirar(t, 1.3), hacia({}, cal.L_M, 0.5))
		local root, c = plantar(Le, LP, D_LM, ang)
		return root, c, {habla = habla("Leo", t)}
	end
	if t < ABRE0 then return nil, nil, {habla = false} end
	local ang = suma(respirar(t, 1.3), hacia({}, cal.LD_M, 0.6))
	ang = hacia(ang, suma(ang, DOSVASOS), 1 - ven(t, 27.6, 28.0, 30.0, 30.4) * 0.5)
	ang = hacia(ang, suma(ang, DAVASO), ven(t, 27.6, 28.0, 29.6, 30.1))
	local root, c = plantar(Le, LD, V(0, 0, 1), ang, nil, FYI)
	return root, c, {habla = habla("Leo", t)}
end

-- ================= vecinos (solo de dia en la plaza) =================
local function fGente(n, t)
	if not deDia(t) then return nil, nil end
	local R = A[n]
	local f = FONDO[n]
	local root, c = plantar(R, f[1], f[2], respirar(t, #n * 0.7))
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
	-- la barrera brilla cuando Max empuja (gancho); despues ya no esta
	local brillo = 0
	if t < 6.2 then brillo = math.max(0, math.sin(t * 5)) * u(t, 0.2, 0.5) end
	-- segunda noche: Max toca, la barrera brilla fuerte y se deshace
	if t >= 17.9 and t < ABRE1 then brillo = ven(t, 17.9, 18.3, ABRE0, ABRE1) end
	BAR.Transparency = 1 - 0.6 * brillo
	-- puerta, luz de adentro y ventanas
	local k = u(t, ABRE0, ABRE1)
	if deDia(t) then k = 0 end
	abrirPuerta(t >= ABRE0 and k or 0)
	LUZIN.Brightness = (t >= ABRE0) and 1.1 * u(t, ABRE0, ABRE0 + 0.8) or 0
	local enc = t >= ABRE0 + 0.4
	for _, w in ipairs(VENT) do
		if w:GetAttribute("on") ~= enc then
			w:SetAttribute("on", enc)
			w.Color = enc and C3(255, 205, 120) or C3(40, 50, 75) w.Material = enc and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
	end
	-- vasos: Leo trae dos; le pasa uno a Max
	if cL and t >= ABRE0 then
		local lh, rh = A.Leo.m:FindFirstChild("LeftHand"), A.Leo.m:FindFirstChild("RightHand")
		vaso(1, lh and cL[lh] or nil)
		if t < VASO then vaso(2, rh and cL[rh] or nil)
		else local mh = A.Max.m:FindFirstChild("RightHand") vaso(2, mh and cM[mh] or nil) end
	else vaso(1, nil) vaso(2, nil) end
	-- luz de relleno sobre Max de noche (para que su cara se lea)
	local rel = PRP.Relleno
	local h = A.Max.m:FindFirstChild("Head")
	if h and not deDia(t) then
		local cam = workspace.CurrentCamera
		local dir = cam and (cam.CFrame.Position - h.Position) or V(1, 0, 1)
		dir = V(dir.X, 0, dir.Z) if dir.Magnitude < 0.01 then dir = V(1, 0, 1) end
		rel.CFrame = CF(h.Position + dir.Unit * 4 + V(0, 1.5, 0))
		local pl = rel:FindFirstChildOfClass("PointLight") if pl then pl.Brightness = 0.7 end
	else rel.CFrame = FUERA2 end
	E._cM, E._cL = cM, cL
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "decidido"}, {2.6, "Max", "preocupado"}, {6.2, "Max", "preocupado"},
	{DIA0, "Max", "feliz"}, {12.8, "Max", "sospecha"}, {14.4, "Max", "preocupado"},
	{DIA1, "Max", "preocupado"}, {ABRE0 + 0.2, "Max", "sorpresa"}, {22.4, "Max", "sorpresa"}, {24.4, "Max", "preocupado"}, {27.2, "Max", "feliz"},
	{0, "Leo", "feliz"}, {12.6, "Leo", "sospecha"}, {ABRE0, "Leo", "feliz"},
	{0, "V1", "feliz"}, {0, "V2", "feliz"}, {0, "V3", "feliz"}, {0, "V4", "feliz"}, {0, "V5", "feliz"}, {0, "K1", "feliz"},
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
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación: noche azul con luces calidas; de dia la tarde de la plaza =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_CASA") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_CASA" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if (x:IsA("ColorCorrectionEffect") or x:IsA("BlurEffect")) and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	local dia = deDia(t)
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	L.GeographicLatitude = 35 L.ShadowSoftness = 0.2
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	if dia then
		L.ClockTime = 15.6 L.Brightness = 3.0 L.ExposureCompensation = 0.1
		L.Ambient = C3(72, 76, 96) L.OutdoorAmbient = C3(120, 126, 146) L.ColorShift_Top = C3(255, 236, 205)
		cc.Saturation = 0.15 cc.Contrast = 0.12 cc.Brightness = 0 cc.TintColor = C3(255, 248, 240)
		if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
		if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 end
		if E._sky then pcall(function() E._sky.StarCount = 0 end) end
	else
		L.ClockTime = 0.2 L.Brightness = 1.0 L.ExposureCompensation = 0.15
		L.Ambient = C3(70, 76, 110) L.OutdoorAmbient = C3(88, 98, 145) L.ColorShift_Top = C3(120, 140, 220)
		cc.Saturation = 0 cc.Contrast = 0.2 cc.Brightness = 0 cc.TintColor = C3(210, 222, 255)
		if E._atm then E._atm.Density = 0.35 E._atm.Offset = 0.1 E._atm.Color = C3(40, 50, 85) E._atm.Decay = C3(25, 32, 60) E._atm.Glare = 0 E._atm.Haze = 1.0 end
		if E._sun then E._sun.Enabled = false end
		if E._sky then pcall(function() E._sky.StarCount = 3000 E._sky.CelestialBodiesShown = true end) end
	end
	cc.Enabled = true
	if E._bloom then E._bloom.Intensity = 0.6 E._bloom.Threshold = 1.2 E._bloom.Size = 28 end
end
-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Banco, SET.Arboles, SET.Flores, SET.Farol, SET.Puente}
	for _, x in ipairs(SCA:GetChildren()) do if x.Name ~= "Suelo" and x.Name ~= "Barrera" and x.Name ~= "Props" then table.insert(env, x) end end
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
				local pz_ = x.p.Position.Y > 250 and FY or piso(x.p.Position.X, x.p.Position.Z)
				if bajo < pz_ - 0.15 then nota(x.q.Name .. " bajo el piso", t) end
			end
		end
	end
	sondas:Destroy()
	local out = {}
	for _, x in ipairs(lista2) do table.insert(out, string.format("%05.1f-%05.1f %s", x[2][1], x[2][2], x[1])) end
	table.sort(out)
	return out
end

-- ================= miniatura (pose propia): Max empujando la puerta de noche, mirando a camara, con la barrera brillando =================
function E.miniatura()
	E._mini = true
	E.aplicar(0.95) E.luz(0.95)
	BAR.Transparency = 0.4
	local Mx = A.Max
	local ang = suma(EMPUJA, {Waist = vv(6)})
	local rM = raizDe(Mx, MD, V(0, 0, -1), FY)
	ang = suma(ang, cabeza(Mx, rM, ang, Mx.fk(rM, ang)[Mx.m.Head].Position + V(0.4, 0.3, -5)))
	local _, cM = plantar(Mx, MD, V(0, 0, -1), ang, nil, FY)
	ropa(cM, 0, 0) Mx.poner(cM)
	pcall(Caras.poner, Mx.m, "preocupado")
	local h = Mx.m.Head.Position
	PRP.Relleno.CFrame = CF(h + V(1.5, 2.5, 3))
	return CFrame.lookAt(h + V(0.9, 0.5, -6.2), h + V(0, -0.3, 0))
end
return E
