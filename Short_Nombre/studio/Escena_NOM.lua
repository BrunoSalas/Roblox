-- Escena del short "Aquí, si mientes, tu nombre cambia" (ModuleScript ReplicatedStorage/ShortNOM/Escena)
-- Mismo motor cinemático que Mejor Amigo (piezas ancladas, sin física). Parque de SetAbrazos + props de SetNOM.
-- E.preparar(destino), E.aplicar(t), E.luz(t), E.ponerCaras(t), E.parpadear(t), E.revisar(paso, total), E.miniatura()
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)

local function W(x, y, z) return O + V(x, y, z) end

E.O = O E.W = W
E.TOTAL = 29.0
local SET = workspace:WaitForChild("SetAbrazos")
local SNM = workspace:WaitForChild("SetNOM")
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
local MX = W(6.0, 0, -1.6)                   -- Max
local LP = W(2.6, 0, 0.9)                    -- Leo, frente a Max
local D_ML = V(-0.45, 0, 1).Unit      -- abiertos a cámara (cheat)
local D_LM = V(0.45, 0, -1).Unit
local V2P, V4P = W(11.4, 0, 3.6), W(16.0, 0, 3.6)    -- la vecina de la torta y el dueño de la torta
local FONDO = {V1 = {W(9.0, 0, 7.6), V(0.3, 0, -1)}, V3 = {W(3.6, 0, -8.2), V(1, 0, 0.4)}, V5 = {W(18.5, 0, 8.4), V(-1, 0, -0.3)}, K1 = {W(20.0, 0, -2.2), V(-1, 0, 0.2)}}
E.MX, E.LP, E.V2P, E.V4P = MX, LP, V2P, V4P

-- ================= nombres sobre la cabeza =================
local o_ = utf8.char(243)
local BASE = {Max = "Max", Leo = "Leo", V1 = "Tito", V2 = "Lula", V3 = "Beto", V4 = "Coco", V5 = "Rafa", K1 = "Mini"}
-- cambios: {instante, texto nuevo}
local CAMBIOS = {
	V2 = {{5.1, ""}},
	Leo = {{9.2, "Leo_SeCaeSiempre"}},
	Max = {{18.0, "Max (le minti" .. utf8.char(243) .. " a Leo)"}, {22.1, "Max (le minti" .. utf8.char(243) .. " a Leo DOS veces)"}},
}
CAMBIOS.V2[1][2] = "SeCom" .. utf8.char(237) .. "LaTorta"
local GLITCH = 0.5
local CHARS = "#@%&$!?*0123456789ABCDEFXYZ"
local function nombre(n, t)
	local txt, col, gl, tc = BASE[n], "blanco", false, nil
	for _, c in ipairs(CAMBIOS[n] or {}) do
		if t >= c[1] then
			if t < c[1] + GLITCH then
				gl = true
				local L = #txt + math.floor((#c[2] - #txt) * (t - c[1]) / GLITCH)
				local s = {}
				for i = 1, math.max(3, L) do local k = (math.floor(t * 40) * 7 + i * 13) % #CHARS + 1 s[i] = CHARS:sub(k, k) end
				return table.concat(s), "glitch", true, c[1]
			end
			txt, col, tc = c[2], "rojo", c[1]
		end
	end
	-- Max dice la verdad: brillo verde corto
	if n == "Max" and t >= 12.6 and t < 13.4 then col = "verde" end
	return txt, col, gl, tc
end
E.nombre = nombre
local HABLA = {
	Max = {{11.3, 12.5}, {16.2, 17.9}, {21.0, 22.0}, {24.6, 26.1}},
	Leo = {{7.4, 9.1}, {14.0, 15.7}, {20.0, 20.8}},
	V2 = {{3.6, 5.0}},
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
local ATRAS = {LeftShoulder = vv(-22, 0, 6), RightShoulder = vv(-22, 0, -6), LeftElbow = vv(20), RightElbow = vv(20)}
local DEFENSA = {LeftShoulder = vv(62, 0, 22), RightShoulder = vv(62, 0, -22), LeftElbow = vv(70), RightElbow = vv(70)}
local PULGAR = {RightShoulder = vv(78, 0, -10), RightElbow = vv(55)}
local SOMBRERO = {LeftShoulder = vv(150, 0, -26), RightShoulder = vv(150, 0, 26), LeftElbow = vv(70), RightElbow = vv(70)}
local BOCA = {RightShoulder = vv(115, 0, -18), RightElbow = vv(115)}
local function risa(t) return {Waist = vv(7 * math.sin(t * 15)), Neck = vv(6 + 5 * math.sin(t * 15 + 1)), LeftShoulder = vv(18, 0, 8), RightShoulder = vv(18, 0, -8)} end

-- ================= props =================
local PRP = SNM.Props
local SOM = {PRP.SomAla, PRP.SomCopa, PRP.SomBanda, PRP.SomPluma, PRP.SomPompon, PRP.SomLunar1, PRP.SomLunar2, PRP.SomLunar3, PRP.SomLunar4}
local CREMA = {PRP.Crema1, PRP.Crema2, PRP.Fresa}
local VERT = CFrame.Angles(0, 0, rad(90))
local function ponerSombrero(hcf)
	if not hcf then for _, p in ipairs(SOM) do p.CFrame = FUERA2 end return end
	local hy = A.Leo.m.Head.Size.Y / 2
	local b = hcf * CF(0, hy + 0.32, 0)
	PRP.SomAla.CFrame = b * VERT
	PRP.SomCopa.CFrame = b * CF(0, 0.88, 0) * VERT
	PRP.SomBanda.CFrame = b * CF(0, 0.28, 0) * VERT
	PRP.SomPluma.CFrame = b * CF(0.68, 1.28, 0.16) * CFrame.Angles(0, 0, rad(-22))
	PRP.SomPompon.CFrame = b * CF(0, 1.9, 0)
	for i = 1, 4 do
		local a = rad(-90 + (i - 1) * 40 - 60)
		PRP["SomLunar" .. i].CFrame = b * CF(0.74 * math.cos(a), 0.6 + 0.36 * (i % 2), 0.74 * math.sin(a)) * CFrame.lookAt(V(), V(math.cos(a), 0, math.sin(a))) * CFrame.Angles(0, rad(90), 0)
	end
end
local function ponerCrema(head)
	if not head then for _, p in ipairs(CREMA) do p.CFrame = FUERA2 end return end
	local z = -head.Size.Z / 2
	PRP.Crema1.CFrame = head.CFrame * CF(0.42, -0.42, z - 0.1)
	PRP.Crema2.CFrame = head.CFrame * CF(-0.3, -0.55, z - 0.06)
	PRP.Fresa.CFrame = head.CFrame * CF(0.5, -0.2, z - 0.36)
end

-- ================= nombres (BillboardGui alto y angosto; texto girado 90° para el vertical) =================
local COL = {blanco = C3(255, 255, 255), rojo = C3(255, 70, 80), verde = C3(110, 255, 140), glitch = C3(120, 255, 240)}
local function crearNombre(R, n)
	local head = R.m:FindFirstChild("Head")
	local bb = Instance.new("BillboardGui") bb.Name = "Nombre" bb.Adornee = head bb.Size = UDim2.new(1.3, 0, 6, 0)
	bb.StudsOffsetWorldSpace = V(0, (n == "Max") and 2.75 or 2.3, 0) bb.LightInfluence = 0 bb.AlwaysOnTop = false bb.ResetOnSpawn = false
	bb.MaxDistance = 140 bb.Parent = head
	local t = Instance.new("TextLabel") t.Name = "T" t.AnchorPoint = Vector2.new(0.5, 0.5) t.Position = UDim2.fromScale(0.5, 0.5)
	t.Size = UDim2.fromScale(6 / 1.3, 1.3 / 6) t.Rotation = 90 t.BackgroundTransparency = 1 t.Font = Enum.Font.FredokaOne t.TextScaled = true
	t.TextColor3 = COL.blanco t.TextStrokeTransparency = 0.05 t.TextStrokeColor3 = C3(20, 20, 30) t.Text = BASE[n] t.Parent = bb
	local c = Instance.new("UITextSizeConstraint") c.MaxTextSize = 64 c.Parent = t
	R.nom = bb
end
local function ponerNombre(n, t)
	local R = A[n] if not R or not R.nom then return end
	local txt, col, gl, tc = nombre(n, t)
	local L = R.nom.T
	R.nom.Enabled = (n == "Max") or (n == "Leo" and t < 11.0 and not E._mini) or ((n == "V2" or n == "V4") and t < 7.4) or t < 3.4
	if R._nt ~= txt then R._nt = txt L.Text = txt end
	L.TextColor3 = COL[col] or COL.blanco
	local esc = 1
	if tc and not gl and t - tc - GLITCH < 0.4 then local k = (t - tc - GLITCH) / 0.4 esc = 1 + 0.4 * (1 - k) * (1 - k) end
	if gl then esc = 1 + 0.08 * math.sin(t * 80) end
	if n == "Max" and col == "verde" then esc = 1.15 end
	L.Size = UDim2.fromScale(6 / 1.3 * esc, 1.3 / 6 * esc)
	L.Position = UDim2.fromScale(0.5 + (gl and 0.06 * math.sin(t * 97) or 0), 0.5)
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresNOM") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresNOM" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortNOM"):WaitForChild("Reparto")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		m.Parent = F
		A[n] = rig(m)
		crearNombre(A[n], n)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
		E.focos["Nom" .. n] = function() local h = m:FindFirstChild("Head") return h and (h.Position + V(0, (n == "Max") and 2.75 or 2.3, 0)) end
	end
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
	cal.M_L = cabeza(Mx, rM, {}, hL)
	cal.L_M = cabeza(Le, rL, {}, hM)
	cal.L_NOMM = cabeza(Le, rL, {}, hM + V(0, 3.0, 0))
	cal.M_NOM = cabeza(Mx, rM, {}, hM + V(D_ML.X * 2, 4.0, D_ML.Z * 2))
	cal.L_NOM = cabeza(Le, rL, {}, hL + V(D_LM.X * 2, 3.6, D_LM.Z * 2))
	cal.M_CAM = cabeza(Mx, rM, {}, hM + V(0.2, 0.05, 1).Unit * 6)
	-- el dueño de la torta señala el nombre de la vecina
	local r4 = raizDe(A.V4, V4P, V(-0.5, 0, -1))
	local r2 = raizDe(A.V2, V2P, V(0.5, 0, -1))
	local h2 = A.V2.fk(r2, {})[A.V2.m.Head].Position
	cal.APUNTA = alcanzar(A.V4, r4, {}, "Right", h2 + V(1.9, 1.2, 0))
	cal.V2_V4 = cabeza(A.V2, r2, {}, A.V4.fk(r4, {})[A.V4.m.Head].Position)
	cal.V4_V2 = cabeza(A.V4, r4, {}, h2)
	print("CAL listo")
end

-- ================= MAX =================
local function fMax(t)
	local Mx = A.Max
	local ang = respirar(t, 0)
	ang = suma(ang, hacia({}, cal.M_L, 0.4 * u(t, 6.8, 7.3)))
	ang = suma(ang, hacia({}, risa(t), ven(t, 9.7, 9.9, 10.9, 11.1)))
	ang = hacia(ang, suma(ang, CRUZA), ven(t, 11.2, 11.6, 13.5, 13.9))
	ang = suma(ang, {Neck = vv(8 * ven(t, 11.2, 11.6, 13.5, 13.9)), Waist = vv(-4 * ven(t, 11.2, 11.6, 13.5, 13.9))})
	ang = hacia(ang, suma(ang, ATRAS), ven(t, 15.8, 16.2, 17.8, 18.1))
	ang = suma(ang, hacia({}, suma(cal.M_NOM, {Neck = vv(0)}), ven(t, 18.5, 18.8, 19.5, 19.8)))
	ang = hacia(ang, suma(ang, PULGAR), ven(t, 21.0, 21.3, 21.9, 22.2))
	ang = hacia(ang, suma(ang, DEFENSA), u(t, 22.6, 23.0))
	ang = suma(ang, hacia({}, cal.M_CAM, ven(t, 24.4, 24.8, 28.5, 29.0)))
	local root, c = plantar(Mx, MX, D_ML, ang)
	return root, c, {habla = habla("Max", t)}
end

-- ================= LEO =================
local function fLeo(t)
	local Le = A.Leo
	local ang = suma(respirar(t, 1.3), hacia({}, cal.L_M, 0.4))
	ang = hacia(ang, suma(ang, CRUZA), ven(t, 7.3, 7.6, 9.0, 9.3))
	ang = suma(ang, {Waist = vv(-5 * ven(t, 7.3, 7.6, 9.0, 9.3))})
	ang = suma(ang, hacia({}, cal.L_NOM, ven(t, 9.6, 9.9, 10.4, 10.7)))
	ang = suma(ang, hacia({}, triste(), ven(t, 10.6, 10.9, 13.2, 13.6)))
	ang = hacia(ang, suma(ang, SOMBRERO), ven(t, 13.9, 14.2, 15.5, 15.8))
	ang = suma(ang, hacia({}, cal.L_NOMM, ven(t, 18.5, 18.8, 19.6, 19.9)))
	ang = hacia(ang, suma(ang, CRUZA), u(t, 22.5, 22.9))
	local root, c = plantar(Le, LP, D_LM, ang)
	return root, c, {habla = habla("Leo", t)}
end

-- ================= vecinos =================
local function fGente(n, t)
	local R = A[n]
	local ang = respirar(t, #n * 0.7)
	if n == "V2" then
		ang = suma(ang, hacia({}, cal.V2_V4, 0.4))
		ang = hacia(ang, suma(ang, ATRAS), ven(t, 3.4, 3.7, 5.0, 5.3))
		ang = hacia(ang, suma(ang, BOCA), u(t, 5.7, 6.0))
		local root, c = plantar(R, V2P, V(0.5, 0, -1), ang)
		return root, c
	elseif n == "V4" then
		ang = suma(ang, hacia({}, cal.V4_V2, 0.5))
		ang = hacia(ang, suma(ang, CRUZA), 1 - u(t, 5.5, 5.8))
		ang = hacia(ang, cal.APUNTA, u(t, 5.6, 5.9))
		ang = suma(ang, hacia({}, risa(t), u(t, 5.8, 6.0)))
		local root, c = plantar(R, V4P, V(-0.5, 0, -1), ang)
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
	ponerSombrero(t >= 13.7 and cL and cL[A.Leo.m.Head] or nil)
	ponerCrema(A.V2.m:FindFirstChild("Head"))
	for _, n in ipairs(NOMBRES) do ponerNombre(n, t) end
	E._cM, E._cL = cM, cL
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "feliz"}, {7.2, "Max", "normal"}, {9.7, "Max", "feliz"}, {11.2, "Max", "decidido"}, {13.9, "Max", "sorpresa"}, {14.8, "Max", "preocupado"},
	{16.6, "Max", "feliz"}, {18.3, "Max", "sorpresa"}, {20.0, "Max", "preocupado"}, {21.0, "Max", "feliz"}, {22.4, "Max", "miedo"}, {24.4, "Max", "preocupado"},
	{0, "Leo", "feliz"}, {7.3, "Leo", "decidido"}, {9.6, "Leo", "sorpresa"}, {10.6, "Leo", "preocupado"}, {13.8, "Leo", "feliz"}, {18.4, "Leo", "sorpresa"}, {19.9, "Leo", "sospecha"},
	{0, "V2", "feliz"}, {5.4, "V2", "miedo"}, {0, "V4", "sospecha"}, {5.7, "V4", "feliz"},
	{0, "V1", "feliz"}, {0, "V3", "feliz"}, {0, "V5", "feliz"}, {0, "K1", "feliz"},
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
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
				if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación: tarde; un destello rojo en cada mentira =================
local L = game:GetService("Lighting")
local cc
local MENTIRAS = {5.1, 9.2, 18.0, 22.1}
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_NOM") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_NOM" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	local rojo = 0
	for _, m in ipairs(MENTIRAS) do rojo = math.max(rojo, ven(t, m, m + 0.08, m + 0.35, m + 0.6)) end
	L.ClockTime = 15.6 L.GeographicLatitude = 35
	L.Brightness = 3.2 L.ExposureCompensation = 0.12 L.ShadowSoftness = 0.1
	L.Ambient = C3(72, 76, 96) L.OutdoorAmbient = C3(120, 126, 146)
	L.ColorShift_Top = C3(255, 236, 205)
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	cc.Enabled = true cc.Saturation = 0.25 cc.Contrast = 0.15 cc.Brightness = 0.04 * rojo
	cc.TintColor = C3(255, 248, 238):Lerp(C3(255, 190, 190), rojo * 0.7)
	if E._bloom then E._bloom.Intensity = 0.4 E._bloom.Threshold = 1.6 E._bloom.Size = 24 end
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

-- ================= miniatura (pose propia): Max asustado con su nombre larguísimo en rojo; Leo con el sombrero, sospechando =================
function E.miniatura()
	E._mini = true
	E.aplicar(23.6) E.luz(23.0) for _, n in ipairs({"V1", "V2", "V3", "V4", "V5", "K1"}) do A[n].poner(nil) end ponerCrema(nil)
	local Mx, Le = A.Max, A.Leo
	local pM, pL = W(5.3, 0, -0.9), W(2.0, 0, -0.9)
	local _, cM = plantar(Mx, pM, V(0.1, 0, -1), suma(DEFENSA, {Neck = vv(4)}))
	ropa(cM, 0, 0) Mx.poner(cM)
	local rL = raizDe(Le, pL, V(0.45, 0, -1))
	local _, cL = plantar(Le, pL, V(0.45, 0, -1), suma(CRUZA, cabeza(Le, rL, CRUZA, Mx.m.Head.Position)))
	Le.poner(cL)
	ponerSombrero(cL[Le.m.Head])
	pcall(Caras.poner, Mx.m, "miedo") pcall(Caras.poner, Le.m, "sospecha")
	ponerNombre("Max", 23.6) ponerNombre("Leo", 23.6)
	local mid = (Mx.m.Head.Position + Le.m.Head.Position) / 2
	return CFrame.lookAt(mid + V(0.4, -0.2, -9.5), mid + V(0, 1.3, 0))
end
return E
