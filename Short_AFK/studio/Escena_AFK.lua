-- Escena del short "Si te quedas AFK, alguien más te juega" (ModuleScript ReplicatedStorage/ShortAFK/Escena)
-- Mismo motor cinemático que Mejor Amigo (piezas ancladas, sin física). Parque de SetAbrazos + sala de SetAFK.
-- E.preparar(destino), E.aplicar(t), E.luz(t), E.ponerCaras(t), E.parpadear(t), E.revisar(paso, total), E.miniatura()
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)
local RO = O + V(0, 300, 0)
local function W(x, y, z) return O + V(x, y, z) end
local function R_(x, y, z) return RO + V(x, y, z) end
E.O = O E.W = W E.RO = RO
E.TOTAL = 42.5
local SET = workspace:WaitForChild("SetAbrazos")
local SAF = workspace:WaitForChild("SetAFK")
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
local SEAT = SET.Banco:GetAttribute("SEAT") or 1.55

-- ================= tiempos clave =================
local T_SALA0, T_SALA1 = 27.2, 33.0          -- dentro de la sala AFK
local T_LEO0 = 14.8                          -- el contador de Leo llega a 0
local T_MAXB0, T_MAXB1 = 25.3, 27.1          -- el contador de Max baja a 0
E.T_SALA0, E.T_SALA1 = T_SALA0, T_SALA1
local function enSala(t) return t >= T_SALA0 and t < T_SALA1 end
E.enSala = enSala

-- ================= marcas de la plaza (local) =================
local SL = W(-0.3, 0, 1.85)                  -- Leo sentado en la banca (mira +X)
local LPIE = W(1.3, 0, 1.85)                 -- Leo de pie junto a la banca
local LP = W(2.6, 0, 0.9)                    -- Leo poseído, frente a Max
local MX0 = W(7.5, 0, -9.0)                  -- Max entra caminando
local MX = W(6.0, 0, -1.6)                   -- Max frente a Leo
local MX2 = W(9.4, 0, -3.6)                  -- Max camina al final (contador congelado)
local D_ML = (LP - MX).Unit                  -- Max mira a Leo
local D_LM = (MX - LP).Unit                  -- Leo mira a Max
E.SL, E.LP, E.MX = SL, LP, MX
-- vecinos haciendo cosas para no quedarse AFK
local V1P = W(9.0, 0, 7.6)                   -- salta sin parar
local V2C, V2R = W(14.0, 0, -8.0), 2.0       -- camina en círculo
local V3P = W(3.6, 0, -8.2)                  -- toma café sin parar
local V4P = W(15.5, 0, 3.6)                  -- baila
local V5A, V5B = W(22, 0, 8.4), W(13.5, 0, 8.4)   -- camina ida y vuelta
local K1C, K1R = W(20.0, 0, -2.2), 1.6       -- corre en círculo
-- ================= marcas de la sala AFK =================
local ESTATUAS = {V1 = {R_(-4, 0, -6), V(1, 0, 0.3)}, V2 = {R_(-2, 0, -11), V(1, 0, 0.6)}, V3 = {R_(7, 0, -4), V(-1, 0, 0)},
	V4 = {R_(-6, 0, 8), V(1, 0, -0.5)}, V5 = {R_(7, 0, 6), V(-1, 0, -0.3)}, K1 = {R_(11, 0, 1), V(-1, 0, 0)}}
local LR = R_(3, 0, 0)                       -- Leo estatua (mira -X)
local MR0, MR1 = R_(-17, 0, 0), R_(-1.2, 0, 0)   -- Max entra por la luz y llega a Leo
local MRF = R_(-17, 0, 0)                    -- Max corre de vuelta a la luz
local LRA, LRF = R_(-0.5, 0, 3.6), R_(-15, 0, 3.6)   -- Leo corre al lado
local MANO = R_(0.9, 3.0, 0.35)              -- se agarran de la mano
E.LR, E.MR1 = LR, MR1

-- ================= contadores =================
local function contador(n, t)
	if enSala(t) then return 0, "gris" end
	if n == "Max" then
		if t < T_MAXB0 then return 60, "blanco" end
		if t < T_MAXB1 then
			local k = (t - T_MAXB0) / (T_MAXB1 - T_MAXB0)
			local v = math.max(0, math.ceil(60 * (1 - k) ^ 1.3))
			return v, v <= 10 and "rojo" or "amarillo"
		end
		return 0, "rojo"
	elseif n == "Leo" then
		if t >= T_SALA1 then return 60, "blanco" end
		if t < 11.1 then return 60, "blanco" end
		if t < 13.0 then
			local k = (t - 11.1) / 1.9
			return math.max(4, math.ceil(60 - 56 * k ^ 1.6)), "amarillo"
		end
		if t < T_LEO0 then return math.max(1, 3 - math.floor((t - 13.0) / 0.6)), "rojo" end
		return 0, "rojo"
	end
	return 60, "blanco"
end
E.contador = contador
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


-- ================= utilidades propias =================
local function piernas(cam) local r = {} for n, x in pairs(cam) do if n:find("Hip") or n:find("Knee") then r[n] = x end end return r end
local FUERA2 = CF(0, -300, 0)
local SENT = {LeftHip = vv(84, 0, -3), RightHip = vv(84, 0, 3), LeftKnee = vv(-80), RightKnee = vv(-80), LeftAnkle = vv(-4), RightAnkle = vv(-4), Waist = vv(3)}
local CELU = {LeftShoulder = vv(38, 0, 14), RightShoulder = vv(38, 0, -14), LeftElbow = vv(72), RightElbow = vv(72), Neck = vv(-24)}
local QUIETO = {LeftShoulder = vv(0, 0, 3), RightShoulder = vv(0, 0, -3)}
local MANOS = {LeftShoulder = vv(55, 0, 12), RightShoulder = vv(55, 0, -12), LeftElbow = vv(85), RightElbow = vv(85), Neck = vv(-26)}
local CORRER = 1.5

-- ================= props =================
local PRP = SAF.Props
local CEL, PAN, TAZA, CAFE = PRP.Celular, PRP.Pantalla, PRP.Taza, PRP.Cafe
local function ponerCel(mano, cuerpo)
	if not mano then CEL.CFrame = FUERA2 PAN.CFrame = FUERA2 return end
	-- el celular mira hacia la cara (orientado con el torso), apoyado en la mano
	local base = CF(mano.Position + V(0, 0.25, 0)) * (cuerpo - cuerpo.Position) * CFrame.Angles(rad(-30), 0, 0)
	CEL.CFrame = base PAN.CFrame = base * CF(0, 0, -0.05)
end
local function ponerTaza(mano)
	if not mano then TAZA.CFrame = FUERA2 CAFE.CFrame = FUERA2 return end
	local base = CF(mano.Position + V(0, 0.2, 0)) * CFrame.Angles(0, 0, rad(90))
	TAZA.CFrame = base CAFE.CFrame = base * CF(0.3, 0, 0)
end

-- ================= contadores (BillboardGui, texto girado 90° para el vertical) =================
local COL = {blanco = C3(255, 255, 255), amarillo = C3(255, 214, 60), rojo = C3(255, 60, 70), gris = C3(170, 172, 180)}
local function crearContador(R, nombre)
	local head = R.m:FindFirstChild("Head")
	local bb = Instance.new("BillboardGui") bb.Name = "Contador" bb.Adornee = head bb.Size = UDim2.new(2.0, 0, 2.0, 0)
	bb.StudsOffsetWorldSpace = V(0, (nombre == "Max") and 2.9 or 2.45, 0) bb.LightInfluence = 0 bb.AlwaysOnTop = false bb.ResetOnSpawn = false
	bb.MaxDistance = 140 bb.Parent = head
	local f = Instance.new("Frame") f.Name = "F" f.AnchorPoint = Vector2.new(0.5, 0.5) f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromScale(0.62, 0.62) f.BackgroundColor3 = C3(20, 22, 30) f.BackgroundTransparency = 0.25 f.Parent = bb
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = f
	local s = Instance.new("UIStroke") s.Name = "S" s.Thickness = 3 s.Color = COL.blanco s.Parent = f
	local t = Instance.new("TextLabel") t.Name = "T" t.AnchorPoint = Vector2.new(0.5, 0.5) t.Position = UDim2.fromScale(0.5, 0.5)
	t.Size = UDim2.fromScale(0.82, 0.82) t.Rotation = 90 t.BackgroundTransparency = 1 t.Font = Enum.Font.FredokaOne t.TextScaled = true
	t.TextColor3 = COL.blanco t.Text = "60" t.Parent = f
	R.cont = bb
end
local function ponerContador(n, t)
	local R = A[n] if not R or not R.cont then return end
	local v, col = contador(n, t)
	local key = v .. col
	local f = R.cont.F
	if R._ck ~= key then
		R._ck = key
		f.T.Text = tostring(v) f.T.TextColor3 = COL[col] f.S.Color = COL[col]
	end
	-- pulso cuando cuenta hacia atrás o se queda en 0
	local esc = 1
	if col == "rojo" then esc = 1 + 0.12 * math.max(0, math.sin(t * 8)) ^ 4 end
	if n == "Leo" and t >= 13.0 and t < T_LEO0 + 0.4 then esc = 1 + 0.25 * (1 - ((t - 13.0) % 0.6) / 0.6) end
	if n == "Max" and t >= 34.6 and t < 36.8 then esc = 1.15 + 0.15 * math.max(0, math.sin(t * 6)) ^ 4 end
	f.Size = UDim2.fromScale(0.62 * esc, 0.62 * esc)
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresAFK") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresAFK" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortAFK"):WaitForChild("Reparto")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		m.Parent = F
		A[n] = rig(m)
		crearContador(A[n], n)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
		E.focos["Cont" .. n] = function() local h = m:FindFirstChild("Head") return h and (h.Position + V(0, (n == "Max") and 2.9 or 2.45, 0)) end
		E.focos["Mano" .. n] = function() local h = m:FindFirstChild("RightHand") return h and h.Position end
	end
	E.focos.Pareja = function() return (A.Max.m.Head.Position + A.Leo.m.Head.Position) / 2 - V(0, 0.5, 0) end
	E.calibrar()
	print("PREPARAR listo")
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Le = A.Max, A.Leo
	-- Leo sentado en la banca con el celular
	local root = mira(V(SL.X, O.Y + SEAT, SL.Z), V(1, 0, 0)) * CF(0, Le.alt, 0)
	local c = Le.fk(root, SENT)
	local mn = minY(Le, c, {"V_Muslo", "Falda", "Faldon"})
	root = root + V(0, O.Y + SEAT + 0.02 - mn, 0)
	local c2 = Le.fk(root, SENT)
	local pies = minY(Le, c2, PIES)
	if pies < O.Y + 0.02 then root = root + V(0, O.Y + 0.02 - pies, 0) end
	cal.SENT_ROOT = root
	cal.SENT_ANG = suma(SENT, CELU)
	-- Leo poseído saluda; Max y Leo se miran
	local rM = raizDe(Mx, MX, D_ML)
	local rL = raizDe(Le, LP, D_LM)
	local hM, hL = Mx.fk(rM, {})[Mx.m.Head].Position, Le.fk(rL, {})[Le.m.Head].Position
	cal.M_L = cabeza(Mx, rM, {}, hL)
	cal.L_M = cabeza(Le, rL, {}, hM)
	-- en la sala: se agarran de la mano (Max derecha, Leo izquierda)
	local rMR = raizDe(Mx, MR1, V(1, 0, 0), RO.Y)
	local rLR = raizDe(Le, LR, V(-1, 0, 0), RO.Y)
	cal.AGARRA_M = alcanzar(Mx, rMR, {}, "Right", MANO)
	cal.AGARRA_L = alcanzar(Le, rLR, {}, "Left", MANO + V(0, 0, 0.15))
	-- el vecino del café se lleva la taza a la boca
	local r3 = raizDe(A.V3, V3P, V(1, 0, 0))
	local h3 = A.V3.fk(r3, {})[A.V3.m.Head].Position
	cal.CAFE = alcanzar(A.V3, r3, {}, "Right", h3 + V(0.75, -0.55, 0.1))
	cal.CAFE0 = alcanzar(A.V3, r3, {}, "Right", h3 + V(0.9, -2.1, 0.35))
	print("CAL listo")
end

-- ================= MAX =================
local function fMax(t)
	local Mx = A.Max
	local ex = {fade = 0, gris = 0}
	if enSala(t) then
		ex.gris = 0
		if t < 29.6 then
			local p, d, cam = andar({MR0, MR1}, 27.6, 29.6, t, 1)
			local root, c = plantar(Mx, p, V(1, 0, 0), suma(respirar(t, 0), cam), nil, RO.Y)
			return root, c, ex
		end
		if t < 31.3 then
			local ang = respirar(t, 0)
			ang = hacia(ang, cal.AGARRA_M, ven(t, 29.8, 30.3, 31.0, 31.4))
			local d = (t < 31.0) and V(1, 0, 0) or dlerp(V(1, 0, 0.001), V(-1, 0, 0.3), u(t, 31.0, 31.4))
			local root, c = plantar(Mx, MR1, d, ang, nil, RO.Y)
			ex.habla = t >= 29.8 and t < 31.3
			return root, c, ex
		end
		local p, d, cam = andar({MR1, MRF}, 31.3, 32.95, t, CORRER)
		local root, c = plantar(Mx, p, V(-1, 0, 0), suma(respirar(t, 0), cam), nil, RO.Y)
		return root, c, ex
	end
	if t < 7.6 then
		-- de pie mirando a la gente (al fondo de la plaza)
		local ang = respirar(t, 0)
		local root, c = plantar(Mx, MX0, V(0.3, 0, 1), ang)
		return root, c, ex
	end
	if t < 10.6 then
		local p, d, cam = andar({MX0, MX}, 7.6, 10.6, t, 0.9)
		local ang = suma(respirar(t, 0), cam)
		ang = suma(ang, {Waist = vv(-4), Neck = vv(6)})   -- orgulloso: pecho afuera
		local root, c = plantar(Mx, p, d, ang)
		return root, c, ex
	end
	if t < T_SALA0 then
		local d = dlerp(V(-0.2, 0, 1), D_ML, u(t, 10.6, 11.2))
		local ang = respirar(t, 0)
		ang = suma(ang, hacia({}, cal.M_L, u(t, 15.6, 16.2)))
		ang = suma(ang, {Waist = vv(-3 * u(t, 20.6, 21.0))})
		-- se queda quieto a propósito: brazos pegados, sin respirar
		if t >= T_MAXB0 then ang = hacia(ang, QUIETO, u(t, T_MAXB0, T_MAXB0 + 0.3)) end
		local root, c = plantar(Mx, MX, d, ang)
		ex.habla = false
		return root, c, ex
	end
	-- de vuelta en la plaza
	if t < 34.6 then
		local ang = suma(respirar(t, 0), hacia({}, cal.M_L, 1))
		local root, c = plantar(Mx, MX, D_ML, ang)
		return root, c, ex
	end
	if t < 36.6 then
		local p, d, cam = andar({MX, MX2}, 34.6, 36.6, t, 0.8)
		local root, c = plantar(Mx, p, d, suma(respirar(t, 0), cam))
		return root, c, ex
	end
	local ang = hacia(respirar(t, 0), MANOS, u(t, 36.8, 37.4))
	local root, c = plantar(Mx, MX2, (MX2 - MX).Unit, ang)
	ex.habla = (t >= 36.8 and t < 39.7) or (t >= 40.1 and t < 41.8)
	return root, c, ex
end

-- ================= LEO =================
local function fLeo(t)
	local Le = A.Leo
	local ex = {fade = 0, gris = 0, cel = false}
	if enSala(t) then
		ex.gris = 1 - u(t, 30.2, 30.8)
		if t < 31.3 then
			local ang = hacia({}, cal.AGARRA_L, ven(t, 30.0, 30.4, 31.0, 31.4))
			local root, c = plantar(Le, LR, V(-1, 0, 0), ang, nil, RO.Y)
			return root, c, ex
		end
		local p, d, cam = andar({LR, LRA, LRF}, 31.3, 32.95, t, CORRER)
		local root, c = plantar(Le, p, V(-1, 0, 0), suma(respirar(t, 1), cam), nil, RO.Y)
		return root, c, ex
	end
	if t < 16.3 then
		-- sentado con el celular; al llegar a 0 levanta la cabeza muy despacio
		local ang = suma(cal.SENT_ANG, respirar(t, 1.3))
		ang = suma(ang, {Neck = vv(26 * u(t, 15.0, 16.2))})
		ex.cel = t < 15.2
		return cal.SENT_ROOT, Le.fk(cal.SENT_ROOT, ang), ex
	end
	if t < 16.9 then
		-- se para rígido (sin respirar)
		local k = u(t, 16.3, 16.9)
		local stand = select(1, plantar(Le, LPIE, V(1, 0, 0), {}))
		local root = cal.SENT_ROOT:Lerp(stand, k)
		local ang = hacia(suma(SENT, {Neck = vv(2)}), {}, k)
		return root, Le.fk(root, ang), ex
	end
	if t < T_SALA0 then
		local p, d = LP, D_LM
		local ang = {}
		if t < 17.6 then
			local q, dd, cam = andar({LPIE, LP}, 16.9, 17.6, t, 0.5)
			p = q d = dlerp(V(1, 0, 0), D_LM, u(t, 16.9, 17.5))
			ang = piernas(cam)
		end
		ang = suma(ang, hacia({}, cal.L_M, u(t, 17.3, 17.7)))
		-- saludo robótico: el brazo sube de golpe y se mueve a saltos
		local w = ven(t, 17.7, 17.85, 20.0, 20.3)
		local paso = math.floor((t - 17.7) * 4) % 2 == 0 and 1 or -1
		ang = hacia(ang, {RightShoulder = vv(160, 0, -20), RightElbow = vv(25) }, w)
		ang = suma(ang, {RightShoulder = vv(0, 0, 12 * paso * w)})
		local root, c = plantar(Le, p, d, ang)
		ex.habla = t >= 17.7 and t < 20.3
		return root, c, ex
	end
	-- de vuelta, ya es Leo
	local ang = suma(respirar(t, 1.3), hacia({}, cal.L_M, 1))
	local root, c = plantar(Le, LP, D_LM, ang)
	ex.habla = t >= 33.4 and t < 34.4
	return root, c, ex
end

-- ================= vecinos =================
local function fGente(n, t)
	local R = A[n]
	if enSala(t) then
		local e = ESTATUAS[n]
		local root, c = plantar(R, e[1], e[2], {LeftShoulder = vv(10, 0, 4), RightShoulder = vv(14, 0, -4)}, nil, RO.Y)
		return root, c, 1
	end
	local ang = respirar(t, #n * 0.7)
	if n == "V1" then
		local ph = (t * 1.6) % 1
		local h = 4 * ph * (1 - ph) * 2.2
		ang = suma(ang, festejo(t, 1))
		local root, c = plantar(R, V1P, V(-1, 0, -0.3), ang)
		return root + V(0, h, 0), R.fk(root + V(0, h, 0), ang), 0
	elseif n == "V2" then
		local a = t * 1.1
		local p = V2C + V(math.cos(a), 0, math.sin(a)) * V2R
		local d = V(-math.sin(a), 0, math.cos(a))
		local ang2 = suma(ang, caminar(a * V2R * 1.55, 1))
		local root = select(1, plantar(R, p, d, ang2)) + V(0, 0.14, 0)   -- el terreno ahí tiene pendiente
		return root, R.fk(root, ang2), 0
	elseif n == "V3" then
		local s = (math.sin(t * 2.6) + 1) / 2
		ang = hacia(ang, cal.CAFE0, 1)
		ang = hacia(ang, cal.CAFE, s ^ 2)
		local root, c = plantar(R, V3P, V(1, 0, 0), ang)
		return root, c, 0
	elseif n == "V4" then
		ang = suma(ang, {Waist = vv(0, 18 * math.sin(t * 5)), LeftShoulder = vv(70 + 50 * math.sin(t * 5), 0, -20), RightShoulder = vv(70 - 50 * math.sin(t * 5), 0, 20),
			LeftElbow = vv(60), RightElbow = vv(60), LeftHip = vv(12 * math.max(0, math.sin(t * 5))), RightHip = vv(12 * math.max(0, -math.sin(t * 5)))})
		local root, c = plantar(R, V4P, V(-1, 0, -0.4), ang)
		return root, c, 0
	elseif n == "V5" then
		local per = 7.0
		local k = (t % per) / per
		local ida = k < 0.5
		local f = ida and (k / 0.5) or ((k - 0.5) / 0.5)
		local a, b = V5A, V5B
		if not ida then a, b = V5B, V5A end
		local p = a:Lerp(b, f)
		local d = (b - a).Unit
		if f < 0.08 then d = dlerp((a - b).Unit, d, f / 0.08) end
		local root, c = plantar(R, p, d, suma(ang, caminar(f * 8.5 * 1.55, math.min(1, f / 0.1, (1 - f) / 0.1))))
		return root, c, 0
	elseif n == "K1" then
		local a = -t * 1.9
		local p = K1C + V(math.cos(a), 0, math.sin(a)) * K1R
		local d = V(math.sin(a), 0, -math.cos(a))
		local root, c = plantar(R, p, d, suma(ang, caminar(-a * K1R * 1.55, 1.3)))
		return root, c, 0
	end
	return nil, nil, 0
end

-- ================= aplicar =================
function E.aplicar(t)
	E._t = t
	local rM, cM, exM = fMax(t)
	ropa(cM, t, 0)
	A.Max.poner(cM)
	desvanecer(A.Max, exM.fade or 0, exM.gris or 0)
	E._exM = exM
	local rL, cL, exL = fLeo(t)
	A.Leo.poner(cL)
	desvanecer(A.Leo, exL.fade or 0, exL.gris or 0)
	E._exL = exL
	for _, n in ipairs({"V1", "V2", "V3", "V4", "V5", "K1"}) do
		local r, c, gris = fGente(n, t)
		A[n].poner(c)
		desvanecer(A[n], 0, gris or 0)
		if n == "V3" then ponerTaza((not enSala(t)) and c and c[A.V3.m.RightHand] or nil) end
	end
	if exL.cel and cL then
		local rh = cL[A.Leo.m.RightHand]
		ponerCel(rh, cL[A.Leo.m.UpperTorso] or rh)
	else ponerCel(nil) end
	for _, n in ipairs(NOMBRES) do ponerContador(n, t) end
	E._cM, E._cL = cM, cL
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "feliz"}, {11.1, "Max", "normal"}, {14.6, "Max", "sorpresa"}, {16.5, "Max", "preocupado"}, {20.6, "Max", "sospecha"},
	{22.8, "Max", "decidido"}, {T_SALA0, "Max", "decidido"}, {29.8, "Max", "preocupado"}, {33.2, "Max", "feliz"}, {35.6, "Max", "sorpresa"}, {36.8, "Max", "miedo"},
	{0, "Leo", "feliz"}, {11.1, "Leo", "normal"}, {15.0, "Leo", "normal"}, {16.9, "Leo", "feliz"}, {T_SALA0, "Leo", "normal"}, {30.4, "Leo", "sorpresa"}, {33.2, "Leo", "feliz"},
	{0, "V1", "feliz"}, {0, "V2", "feliz"}, {0, "V3", "feliz"}, {0, "V4", "feliz"}, {0, "V5", "feliz"}, {0, "K1", "feliz"},
	{T_SALA0, "V1", "normal"}, {T_SALA0, "V2", "normal"}, {T_SALA0, "V3", "normal"}, {T_SALA0, "V4", "normal"}, {T_SALA0, "V5", "normal"}, {T_SALA0, "K1", "normal"},
	{T_SALA1, "V1", "feliz"}, {T_SALA1, "V2", "feliz"}, {T_SALA1, "V3", "feliz"}, {T_SALA1, "V4", "feliz"}, {T_SALA1, "V5", "feliz"}, {T_SALA1, "K1", "feliz"},
}
local function boca(n, on, t)
	local a = A[n] if not a then return end
	local p = a.m:FindFirstChild("CaraPlano") local R = p and p.Cara.R
	if not R then return end
	if on then
		local k = math.abs(math.sin(t * 13 + #n)) * (0.6 + 0.4 * math.sin(t * 5.3))
		if n == "Leo" and t >= 17.7 and t < 20.3 then k = (math.floor(t * 6) % 2 == 0) and 0.9 or 0.0 end   -- boca de robot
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
		if n == "Leo" and t >= 15.0 and t < T_SALA1 then on = false end            -- Leo poseído no parpadea
		if n == "Max" and t >= T_MAXB0 + 0.3 and t < T_SALA0 then on = true end      -- Max cierra los ojos para quedarse AFK
		if enSala(t) and n ~= "Max" and n ~= "Leo" then on = false end
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación: tarde en la plaza; la sala AFK es gris; dos destellos blancos =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_AFK") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_AFK" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	local sala = enSala(t) and 1 or 0
	local flash = math.max(ven(t, 26.9, 27.15, 27.25, 27.6), ven(t, 32.75, 32.95, 33.05, 33.4))
	local alerta = ven(t, 14.7, 14.8, 15.0, 15.4)
	L.ClockTime = 16.2 + 0.6 * u(t, 33, 42)
	L.GeographicLatitude = 35
	L.Brightness = 3.2 - 1.2 * sala L.ExposureCompensation = 0.12 - 0.55 * sala L.ShadowSoftness = 0.1
	L.Ambient = C3(72, 76, 96):Lerp(C3(95, 98, 108), sala) L.OutdoorAmbient = C3(120, 126, 146):Lerp(C3(110, 112, 122), sala)
	L.ColorShift_Top = C3(255, 232, 200)
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	cc.Enabled = true
	cc.Saturation = 0.2 - 0.75 * sala - 0.3 * alerta
	cc.Contrast = 0.15 + 0.1 * sala
	cc.Brightness = 0.85 * flash
	cc.TintColor = C3(255, 247, 236):Lerp(C3(225, 232, 245), sala):Lerp(C3(255, 200, 200), alerta * 0.6)
	if E._bloom then E._bloom.Intensity = 0.4 + 1.2 * flash E._bloom.Threshold = 1.6 - 0.8 * flash E._bloom.Size = 24 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 * (1 - sala) E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 + 0.2 * sala E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230):Lerp(C3(210, 212, 220), sala) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 + 0.3 * sala end
	if E._sky then pcall(function() E._sky.StarCount = 0 E._sky.CelestialBodiesShown = true end) end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
local function permitido(a, b, t)
	local par = a < b and (a .. "|" .. b) or (b .. "|" .. a)
	if par == "Leo|Max" and t >= 29.9 and t < 31.5 then return true end
	return false
end
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Banco, SET.Arboles, SET.Flores, SET.Farol, SET.Puente, SAF.Sala}
	if pueblo then for _, x in ipairs(pueblo:GetChildren()) do table.insert(env, x) end end
	local esP = {} for _, p in ipairs(PISOS) do esP[p] = true end
	esP[SAF.Sala.Piso] = true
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
					if not esP[q] and q.Transparency < 1 and not (x.n == "Leo" and t < 16.9 and q:IsDescendantOf(SET.Banco)) then nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.", ""), t) end
				end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					if m and m ~= x.n and x.n < m and not permitido(x.n, m, t) then nota(x.q.Name .. " x " .. q.Name, t) end
				end
				local fy = enSala(t) and RO.Y or piso(x.p.Position.X, x.p.Position.Z)
				local bajo = 1e9 for _, c in ipairs(esquinas(x.p.CFrame, x.p.Size)) do bajo = math.min(bajo, c.Y) end
				if bajo < fy - 0.15 then nota(x.q.Name .. " bajo el piso", t) end
			end
		end
	end
	sondas:Destroy()
	local out = {}
	for _, x in ipairs(lista2) do table.insert(out, string.format("%05.1f-%05.1f %s", x[2][1], x[2][2], x[1])) end
	table.sort(out)
	return out
end

-- ================= miniatura (pose propia): Leo poseído con el contador en 0 y Max detrás, asustado =================
function E.miniatura()
	E.aplicar(19.0) E.luz(19.0)
	local Le, Mx = A.Leo, A.Max
	local ang = suma(hacia({}, cal.L_M, 1), {Neck = vv(-6)})
	local _, c = plantar(Le, LP, V(0.12, 0, -1), ang)
	Le.poner(c)
	pcall(Caras.poner, Le.m, "feliz") pcall(Caras.parpadear, Le.m, false)
	pcall(Caras.poner, Mx.m, "miedo")
	ponerContador("Leo", 19.0)
	local h = Le.m.Head.Position
	local obj = h + V(0, 0.9, 0)
	return CFrame.lookAt(h + V(1.0, -0.8, -7.2), obj)
end
return E
