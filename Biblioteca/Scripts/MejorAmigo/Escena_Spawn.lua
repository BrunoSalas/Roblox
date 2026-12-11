-- Escena del short "Todos aparecen con su mejor amigo... el mío nunca apareció" (ModuleScript ReplicatedStorage/ShortSpawn/Escena)
-- Mismo motor cinemático que Abrazos (piezas ancladas, sin física). Parque de SetAbrazos + SetSpawn.
-- E.preparar(destino), E.aplicar(t), E.luz(t), E.ponerCaras(t), E.parpadear(t), E.revisar(paso, total), E.miniatura()
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 53.0
local SET = workspace:WaitForChild("SetAbrazos")
local SSP = workspace:WaitForChild("SetSpawn")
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


-- ================= suelo por raycast (terreno + plataforma del spawn + tablas del puente + pisos del pueblo) =================
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.IgnoreWater = true
local PISOS = {}
local function esPiso(p) return p:IsA("BasePart") and p.Size.Y < 1.2 and (p.Position.Y + p.Size.Y / 2) < 0.8 and (p.Position.Y + p.Size.Y / 2) > -0.6 and p.Transparency < 1 and math.max(p.Size.X, p.Size.Z) > 3 end
local pueblo = workspace:FindFirstChild("Pueblo")
if pueblo then for _, p in ipairs(pueblo:GetDescendants()) do if esPiso(p) then table.insert(PISOS, p) end end end
local filtro = {SET.Suelos, SSP.Suelos, workspace.Terrain}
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

-- ================= marcas (local) =================
local SP = W(9, 0, 0)                     -- centro del spawn
local PA, PB = W(9, 0, -1.6), W(9, 0, 1.6)
local MSP = W(9, 0, -6)                   -- donde Max espera (mira +Z, al spawn)
local MFAR = W(9, 0, -11.0)               -- de donde llega con los vasos (antes del arroyo)
local MAWAY = W(9, 0, -8.6)               -- casi se va
local MCLOSE = W(9, 0, -3.8)              -- frente a Leo
local LEOP = W(9, 0, 1.0)                 -- Leo boca abajo (cadera)
local LEOS = W(9, 0, 0.4)                 -- Leo de pie (mira -Z)
local HANDOFF = W(9.75, 3.0, -1.7)        -- entrega del vaso (izq. de Max = der. de Leo, lado +X)
local TOAST = W(9.0, 3.9, -1.7)           -- brindis
E.SP, E.MSP, E.MCLOSE, E.LEOS = SP, MSP, MCLOSE, LEOS
-- apariciones: nombre, lugar, mirada, instante
local SPAWNS = {
	{"V1", PA, V(1, 0, 0), 0.5}, {"V2", PB, V(1, 0, 0), 0.5},
	{"V3", PA, V(1, 0, 0), 2.6}, {"V4", PB, V(1, 0, 0), 2.6},
	{"Max", SP, V(1, 0, 0), 4.5},
	{"V5", PA, V(0, 0, 1), 7.9}, {"K1", PB, V(0, 0, -1), 7.9},
	{"Leo", SP, V(0, 0, -1), 28.5},
}
E.SPAWNS = SPAWNS
local TSP = {} for _, s in ipairs(SPAWNS) do TSP[s[1]] = s[4] end
-- salidas de las parejas (caminan hacia el camino, +X)
local SALIDA = {
	V1 = {pts = {PA, W(13, 0, -2.8), W(27, 0, -2.8)}, t0 = 1.6, t1 = 4.6},
	V2 = {pts = {PB, W(13, 0, 2.8), W(27, 0, 2.8)}, t0 = 1.6, t1 = 4.6},
	V3 = {pts = {PA, W(13, 0, -2.8), W(27, 0, -2.8)}, t0 = 3.4, t1 = 6.4},
	V4 = {pts = {PB, W(13, 0, 2.8), W(27, 0, 2.8)}, t0 = 3.4, t1 = 6.4},
	V5 = {pts = {PA, W(13, 0, -2.8), W(27, 0, -2.8)}, t0 = 9.0, t1 = 12.0},
	K1 = {pts = {PB, W(13, 0, 2.8), W(27, 0, 2.8)}, t0 = 9.0, t1 = 12.0},
}
-- los vecinos que pasan y lo miran con lástima (21.8 - 26.0)
local PASAN = {
	V1 = {a = W(25, 0, 7.6), b = W(10.0, 0, 7.6), c = W(3.5, 0, 7.6)},
	V2 = {a = W(28, 0, 9.4), b = W(13.0, 0, 9.4), c = W(6.5, 0, 9.4)},
}
local PT0, PT1, PT2, PT3 = 21.8, 23.4, 24.3, 26.0
-- diálogo: quién mueve la boca
local HABLA = {
	Leo = {{28.8, 31.2}, {33.5, 34.4}, {37.4, 39.0}, {42.4, 43.0}},
	Max = {{31.8, 33.0}, {35.0, 36.4}, {39.8, 41.9}, {43.6, 45.6}, {46.6, 50.0}, {50.4, 52.4}},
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


-- ================= utilidades propias =================
local function dirDeg(a) return V(math.sin(rad(a)), 0, math.cos(rad(a))) end -- 0 = +Z, 90 = +X, 180 = -Z
local function giro(a0, a1, k) return dirDeg(a0 + (a1 - a0) * suave(k)) end
local function piernas(cam) local r = {} for n, x in pairs(cam) do if n:find("Hip") or n:find("Knee") then r[n] = x end end return r end
local CUERPO = {"Head", "UpperTorso", "LowerTorso", "V_Torso", "V_Cabeza", "V_Muslo", "V_Pierna", "V_Pie", "Suela", "V_BrazoSup", "V_Antebrazo", "V_Puno", "LeftHand", "RightHand"}
local function plantarRot(R, p, d, ang, pitch)
	local f = piso(p.X, p.Z)
	local root = mira(V(p.X, f, p.Z), d) * CF(0, R.alt, 0) * CFrame.Angles(rad(pitch), 0, 0)
	local c = R.fk(root, ang)
	local mn = minY(R, c, CUERPO)
	root = root + V(0, f + 0.03 - mn, 0)
	return root
end
local HOLD = {LeftShoulder = vv(38, 0, 8), RightShoulder = vv(38, 0, -8), LeftElbow = vv(62), RightElbow = vv(62)}
local HOLD_BAJO = {LeftShoulder = vv(8, 0, 6), RightShoulder = vv(8, 0, -6), LeftElbow = vv(22), RightElbow = vv(22)}
local CRUZA = {LeftShoulder = vv(50, 0, 22), RightShoulder = vv(50, 0, -22), LeftElbow = vv(105), RightElbow = vv(105)}
local L_HOLD = {RightShoulder = vv(38, 0, -8), RightElbow = vv(62)}
local L_PRONO = {LeftShoulder = vv(55, 0, -18), RightShoulder = vv(55, 0, 18), LeftElbow = vv(20), RightElbow = vv(20)}

-- ================= rayos, vasos, cartel =================
local RAYOS = {} for i = 1, 4 do RAYOS[i] = SSP.Props["Rayo" .. i] end
local VASOS = {}
for i = 1, 2 do VASOS[i] = {SSP.Props["Vaso" .. i], SSP.Props["Franja" .. i], SSP.Props["Jugo" .. i]} end
local ARO = SSP.Props.SpawnAro
local CARTEL = {} for _, p in ipairs(SSP.Cartel:GetDescendants()) do if p:IsA("BasePart") then table.insert(CARTEL, p) end end
local TXT2 = SSP.Cartel.Tablero.Texto.T2
local SLOT = {V1 = 1, V2 = 2, V3 = 3, V4 = 4, Max = 1, V5 = 2, K1 = 3, Leo = 4}
local function ponerVaso(i, mano)
	local v = VASOS[i]
	if not mano then for _, p in ipairs(v) do p.CFrame = FUERA end return end
	local base = CF(mano.Position + V(0, 0.18, 0)) * CFrame.Angles(0, 0, rad(90))
	v[1].CFrame = base
	v[2].CFrame = base * CF(-0.12, 0, 0)
	v[3].CFrame = base * CF(0.46, 0, 0)
end

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresSpawn") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresSpawn" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortSpawn"):WaitForChild("Reparto")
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
		E.focos["Pies" .. n] = function() local r = m:FindFirstChild("HumanoidRootPart") return r and (r.Position - V(0, A[n].alt - 0.9, 0)) end
		E.focos["Mano" .. n] = function() local h = m:FindFirstChild("RightHand") return h and h.Position end
	end
	E.focos.Pad = function() return SP + V(0, 2.4, 0) end
	E.focos.Cartel = function() return W(9, 4.4, 4.8) end
	E.focos.Pareja = function() return (A.Max.m.Head.Position + A.Leo.m.Head.Position) / 2 - V(0, 0.6, 0) end
	E.focos.Vasos = function()
		local a, b = VASOS[1][1].Position, VASOS[2][1].Position
		if a.Y < O.Y - 50 then return nil end
		if b.Y < O.Y - 50 then return a end
		return (a + b) / 2
	end
	E.calibrar()
	print("PREPARAR listo")
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Le = A.Max, A.Leo
	local rM = raizDe(Mx, MCLOSE, V(0, 0, 1))
	local rL = raizDe(Le, LEOS, V(0, 0, -1))
	local cM, cL = Mx.fk(rM, HOLD), Le.fk(rL, {})
	local hM, hL = cM[Mx.m.Head].Position, cL[Le.m.Head].Position
	cal.M_L = cabeza(Mx, rM, HOLD, hL)
	cal.L_M = cabeza(Le, rL, {}, hM)
	cal.CAMPOS = hM + V(1, 0.05, 0.2).Unit * 3.4
	cal.M_CAM = cabeza(Mx, rM, HOLD, cal.CAMPOS)
	cal.GIVE_Max = alcanzar(Mx, rM, HOLD, "Left", HANDOFF)
	cal.TOAST_Max = alcanzar(Mx, rM, HOLD, "Right", TOAST + V(0, 0, -0.34))
	cal.FIST_Leo = alcanzar(Le, rL, {}, "Right", W(9.35, 3.1, -1.4))
	cal.TAKE_Leo = alcanzar(Le, rL, {}, "Right", HANDOFF + V(0, 0.05, 0.25))
	cal.TOAST_Leo = alcanzar(Le, rL, {}, "Right", TOAST + V(0, 0, 0.34))
	-- Max en su lugar de espera mira a los vecinos que pasan
	local rW = raizDe(Mx, MSP, V(0, 0, 1))
	cal.M_V = cabeza(Mx, rW, HOLD, W(13, 4.6, 9))
	-- vecinos que pasan: miran a Max
	for n, x in pairs(PASAN) do
		local R = A[n]
		local r = raizDe(R, x.b, V(-1, 0, 0))
		cal["PV_" .. n] = cabeza(R, r, {}, MSP + V(0, 4.4, 0))
	end
	-- choque de manos de V5 (izquierda) y K1 (derecha), lado +X
	local hf = W(9.35, 3.9, 0)
	cal.HF_V5 = alcanzar(A.V5, raizDe(A.V5, PA, V(0, 0, 1)), {}, "Left", hf + V(0, 0, -0.2))
	cal.HF_K1 = alcanzar(A.K1, raizDe(A.K1, PB, V(0, 0, -1)), {}, "Right", hf + V(0, 0, 0.2))
	-- Leo boca abajo
	cal.PRONO = plantarRot(Le, LEOP, V(0, 0, -1), L_PRONO, -90)
	cal.CAIDA0 = mira(SP + V(0, 7.5, 0), V(0, 0, -1)) * CF(0, Le.alt, 0) * CFrame.Angles(rad(-25), 0, 0)
	print("CAL listo")
end

-- ================= MAX =================
local function fMax(t)
	local Mx = A.Max
	local ex = {fade = 0, gris = 0, vasos = false}
	local ts = TSP.Max
	if t < ts - 0.05 then return nil, nil, ex end
	if t < 6.3 then
		local ang = respirar(t, 0)
		ang = suma(ang, {Neck = vv(0, 50 * math.sin((t - 4.9) * 2.4) * ven(t, 4.9, 5.2, 5.9, 6.2))})
		local root, c = plantar(Mx, SP, V(1, 0, 0), ang)
		ex.fade = 1 - u(t, ts, ts + 0.4)
		return root, c, ex
	end
	if t < 7.6 then
		local p, d, cam = andar({SP, MSP}, 6.3, 7.6, t, 0.8)
		local ang = suma(respirar(t, 0), cam)
		local root, c = plantar(Mx, p, giro(90, 180, u(t, 6.2, 6.6)), ang)
		return root, c, ex
	end
	if t < 14.2 then
		local d = giro(180, 0, u(t, 7.6, 8.3))
		local ang = respirar(t, 0)
		ang = suma(ang, hacia({}, triste(), u(t, 10.8, 11.4)))
		ang = hacia(ang, suma(ang, CRUZA), u(t, 12.4, 12.9))
		local root, c = plantar(Mx, MSP, d, ang)
		return root, c, ex
	end
	ex.vasos = true
	if t < 16.2 then
		local p, d, cam = andar({MFAR, MSP}, 14.2, 16.2, t, 0.6)
		local ang = suma(suma(respirar(t, 0), HOLD), piernas(cam))
		local root, c = plantar(Mx, p, V(0, 0, 1), ang)
		return root, c, ex
	end
	if t < 26.6 then
		local bajo = 0
		if t >= 19.6 then bajo = 0.35 end
		if t >= 20.8 then bajo = 0.6 end
		bajo = math.max(bajo, u(t, 25.4, 26.1))
		if t >= 21.6 and t < 25.4 then bajo = 0.45 end
		local ang = hacia(HOLD, HOLD_BAJO, bajo)
		ang = suma(ang, respirar(t, 0))
		ang = suma(ang, {Neck = vv(-20 * bajo)})
		ang = suma(ang, hacia({}, cal.M_V, ven(t, 22.6, 23.0, 24.4, 24.8)))
		local d = (t < 26.2) and V(0, 0, 1) or giro(0, 180, u(t, 26.2, 26.6))
		local root, c = plantar(Mx, MSP, d, ang)
		return root, c, ex
	end
	if t < 27.6 then
		local p, d, cam = andar({MSP, MAWAY}, 26.6, 27.6, t, 0.6)
		local ang = suma(suma(HOLD_BAJO, triste()), piernas(cam))
		local root, c = plantar(Mx, p, V(0, 0, -1), ang)
		return root, c, ex
	end
	if t < 28.4 then
		local ang = hacia(HOLD_BAJO, HOLD, u(t, 28.0, 28.4))
		ang = suma(ang, hacia(triste(), {}, u(t, 27.7, 27.9)))
		local root, c = plantar(Mx, MAWAY, giro(180, 0, u(t, 27.9, 28.4)), ang)
		return root, c, ex
	end
	if t < 30.4 then
		local p, d, cam = andar({MAWAY, MCLOSE}, 28.4, 30.4, t, 0.7)
		local ang = suma(suma(respirar(t, 0), HOLD), piernas(cam))
		local root, c = plantar(Mx, p, V(0, 0, 1), ang)
		return root, c, ex
	end
	-- 30.4 - 53: frente a Leo
	local ang = suma(respirar(t, 0), HOLD)
	local mir = hacia(cal.M_L, cal.M_CAM, u(t, 46.5, 46.9))
	ang = suma(ang, hacia({}, mir, u(t, 30.6, 31.2)))
	ang = suma(ang, {RightShoulder = vv(28 * ven(t, 40.0, 40.4, 41.6, 42.0))})
	ang = hacia(ang, cal.GIVE_Max, ven(t, 43.8, 44.4, 44.9, 45.4))
	if t >= 44.9 then ang = hacia(ang, {LeftShoulder = vv(0, 0, 4), LeftElbow = vv(10)}, u(t, 44.9, 45.4)) end
	ang = hacia(ang, cal.TOAST_Max, ven(t, 45.5, 45.95, 46.25, 46.6))
	ang = hacia(ang, {RightShoulder = vv(150, 0, -10), RightElbow = vv(15)}, u(t, 50.4, 50.8))
	local root, c = plantar(Mx, MCLOSE, V(0, 0, 1), ang)
	ex.habla = habla("Max", t)
	return root, c, ex
end

-- ================= LEO =================
local function fLeo(t)
	local Le = A.Leo
	local ex = {fade = 0, gris = 0}
	if t < 28.5 then return nil, nil, ex end
	if t < 28.95 then
		local k = (t - 28.5) / 0.45
		local ang = festejo(t, 2)
		local root = cal.CAIDA0:Lerp(cal.PRONO, k * k)
		ex.fade = 1 - u(t, 28.5, 28.62)
		return root, Le.fk(root, ang), ex
	end
	local standRoot = select(1, plantar(Le, LEOS, V(0, 0, -1), {}))
	if t < 30.2 then
		local ang = suma(L_PRONO, {Neck = vv(30 * ven(t, 29.1, 29.4, 30.0, 30.2))})
		ex.habla = habla("Leo", t)
		return cal.PRONO, Le.fk(cal.PRONO, ang), ex
	end
	if t < 31.0 then
		local k = u(t, 30.2, 31.0)
		local b = ven(t, 30.2, 30.5, 30.7, 31.0)
		local root = cal.PRONO:Lerp(standRoot, k)
		local ang = hacia(L_PRONO, {}, k)
		ang = suma(ang, {LeftHip = vv(50 * b), RightHip = vv(50 * b), LeftKnee = vv(-70 * b), RightKnee = vv(-70 * b)})
		ex.habla = habla("Leo", t)
		return root, Le.fk(root, ang), ex
	end
	local ang = respirar(t, 1.7)
	ang = suma(ang, hacia({}, cal.L_M, u(t, 31.0, 31.4)))
	ang = hacia(ang, suma(ang, {RightShoulder = vv(160, 0, -30), RightElbow = vv(120)}), ven(t, 33.4, 33.7, 34.3, 34.7))
	ang = suma(ang, {Neck = vv(-14 * ven(t, 36.4, 36.7, 37.2, 37.5))})
	ang = hacia(ang, cal.FIST_Leo, ven(t, 37.6, 38.1, 42.4, 42.9))
	ang = suma(ang, {Neck = vv(0, 25 * math.sin((t - 42.4) * 18) * ven(t, 42.4, 42.5, 42.9, 43.0))})
	ang = hacia(ang, cal.TAKE_Leo, ven(t, 44.1, 44.6, 44.95, 45.4))
	if t >= 44.95 then ang = hacia(ang, L_HOLD, u(t, 44.95, 45.4)) end
	ang = hacia(ang, cal.TOAST_Leo, ven(t, 45.5, 45.95, 46.25, 46.6))
	ang = hacia(ang, {RightShoulder = vv(150, 0, 10), RightElbow = vv(15), LeftShoulder = vv(150, 0, -10), LeftElbow = vv(15)}, u(t, 50.5, 50.9))
	local root, c = plantar(Le, LEOS, V(0, 0, -1), ang)
	ex.habla = habla("Leo", t)
	return root, c, ex
end

-- ================= parejas y vecinos =================
local SPD = {} for _, s in ipairs(SPAWNS) do SPD[s[1]] = s end
local function fGente(n, t)
	local R = A[n]
	local ang = respirar(t, #n * 0.7)
	local s = SPD[n]
	local sa = SALIDA[n]
	-- aparecen en el spawn, festejan y se van caminando juntos
	if s and sa and t >= s[4] - 0.05 and t < sa.t1 then
		local fade = 1 - u(t, s[4], s[4] + 0.35)
		if t < sa.t0 then
			local d = s[3]
			if n == "V5" or n == "K1" then
				ang = hacia(ang, cal["HF_" .. n], ven(t, 8.0, 8.35, 8.75, 9.0))
				local a0 = (n == "V5") and 0 or 180
				d = giro(a0, 90, u(t, sa.t0 - 0.3, sa.t0))
			else
				ang = hacia(ang, festejo(t, #n), ven(t, s[4] + 0.2, s[4] + 0.45, sa.t0 - 0.35, sa.t0))
			end
			local root, c = plantar(R, s[2], d, ang)
			return root, c, fade
		end
		local p, d, cam = andar(sa.pts, sa.t0, sa.t1, t, 1)
		ang = suma(ang, cam)
		local root, c = plantar(R, p, d, ang)
		return root, c, fade
	end
	-- vecinos que pasan y miran a Max con lástima
	local pa = PASAN[n]
	if pa and t >= PT0 and t < PT3 then
		local p, d
		if t < PT1 then
			local q, dd, cam = andar({pa.a, pa.b}, PT0, PT1, t, 1) p = q d = V(-1, 0, 0) ang = suma(ang, cam)
		elseif t < PT2 then
			p, d = pa.b, V(-1, 0, 0)
			ang = suma(ang, hacia({}, cal["PV_" .. n], ven(t, PT1, PT1 + 0.3, PT2 - 0.2, PT2)))
			ang = suma(ang, {Neck = vv(0, 7 * math.sin(t * 9) * ven(t, PT1 + 0.3, PT1 + 0.4, PT2 - 0.3, PT2 - 0.2))})
		else
			local q, dd, cam = andar({pa.b, pa.c}, PT2, PT3, t, 1) p = q d = V(-1, 0, 0) ang = suma(ang, cam)
		end
		local root, c = plantar(R, p, d, ang)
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
	desvanecer(A.Max, exM.fade or 0, 0)
	E._exM = exM
	local rL, cL, exL = fLeo(t)
	A.Leo.poner(cL)
	desvanecer(A.Leo, exL.fade or 0, 0)
	E._exL = exL
	for _, n in ipairs({"V1", "V2", "V3", "V4", "V5", "K1"}) do
		local r, c, fade = fGente(n, t)
		A[n].poner(c)
		desvanecer(A[n], fade or 0, 0)
	end
	-- vasos: Max lleva los dos desde 14.2; el segundo pasa a Leo en 44.85
	if exM.vasos and cM then
		ponerVaso(1, cM[A.Max.m.RightHand])
		if t < 44.85 then ponerVaso(2, cM[A.Max.m.LeftHand]) else ponerVaso(2, cL and cL[A.Leo.m.RightHand]) end
	else ponerVaso(1, nil) ponerVaso(2, nil) end
	-- rayos de aparición
	for _, r in ipairs(RAYOS) do r.CFrame = FUERA end
	for _, s in ipairs(SPAWNS) do
		local a = s[4] - 0.15
		if t >= a and t < a + 0.5 then
			local k = (t - a) / 0.5
			local r = RAYOS[SLOT[s[1]]]
			local dia = 2.6 * (1 - 0.55 * k)
			local alto = (s[1] == "Leo") and 14 or 9
			r.Size = V(alto, dia, dia)
			r.Transparency = 0.15 + 0.85 * k
			if s[1] == "Leo" and t < s[4] then r.Transparency = (math.floor(t * 30) % 2 == 0) and 0.2 or 1 end
			r.CFrame = CF(s[2] + V(0, alto / 2, 0)) * CFrame.Angles(0, 0, rad(90))
			local luz = r:FindFirstChildOfClass("PointLight") if luz then luz.Brightness = 2 * (1 - k) * (1 - k) end
		end
	end
	-- aro del spawn: titila con el lag (27.6 - 28.5)
	if t >= 27.6 and t < 28.5 then
		local on = (math.floor(t * 17) % 3) ~= 0
		ARO.Color = on and C3(255, 60, 200) or C3(90, 220, 255)
		ARO.Transparency = on and 0 or 0.8
	else ARO.Color = C3(90, 220, 255) ARO.Transparency = 0 end
	-- cartel del Spawn Day
	local verC = t >= 14.2
	if E._verC ~= verC then
		E._verC = verC
		for _, p in ipairs(CARTEL) do p.CFrame = verC and p:GetAttribute("CF0") or FUERA end
	end
	local ano = (t < 19.6) and 1 or ((t < 20.8) and 2 or 3)
	if E._ano ~= ano then E._ano = ano TXT2.Text = "A" .. utf8.char(209) .. "O " .. ano end
	E._cM, E._cL = cM, cL
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "sorpresa"}, {5.2, "Max", "preocupado"}, {7.6, "Max", "normal"}, {9.0, "Max", "preocupado"}, {14.2, "Max", "feliz"},
	{17.8, "Max", "normal"}, {19.6, "Max", "preocupado"}, {22.6, "Max", "preocupado"}, {25.2, "Max", "preocupado"},
	{27.7, "Max", "sorpresa"}, {29.2, "Max", "sorpresa"}, {31.4, "Max", "sospecha"}, {37.4, "Max", "normal"},
	{39.8, "Max", "sospecha"}, {43.0, "Max", "feliz"}, {46.6, "Max", "feliz"},
	{0, "Leo", "sorpresa"}, {29.0, "Leo", "miedo"}, {31.0, "Leo", "preocupado"}, {33.4, "Leo", "sospecha"}, {34.4, "Leo", "preocupado"},
	{37.4, "Leo", "preocupado"}, {42.3, "Leo", "preocupado"}, {43.6, "Leo", "sorpresa"}, {44.8, "Leo", "feliz"},
	{0, "V1", "feliz"}, {0, "V2", "feliz"}, {0, "V3", "feliz"}, {0, "V4", "feliz"}, {0, "V5", "feliz"}, {0, "K1", "feliz"},
	{21.8, "V1", "preocupado"}, {21.8, "V2", "preocupado"},
}
local function R_(m) local p = m:FindFirstChild("CaraPlano") return p and p.Cara.R end
local function boca(n, on, t)
	local a = A[n] if not a then return end
	local R = R_(a.m) if not R then return end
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

-- ================= iluminación: tarde; el tiempo pasa (10.8 - 14.2) y los años (18.4 - 21.6) =================
local L = game:GetService("Lighting")
local cc
local function reloj(t)
	if t < 10.8 then return 15.9 end
	if t < 14.2 then return (15.9 + 24 * (t - 10.8) / 3.4) % 24 end
	if t < 18.4 then return 16.4 end
	if t < 19.6 then return 17.7 end
	if t < 20.8 then return 12.6 end
	if t < 21.6 then return 8.2 end
	if t < 27.6 then return 17.0 end
	return 17.3
end
E.reloj = reloj
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Spawn") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Spawn" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	local ck = reloj(t)
	-- noche: 0 de día, 1 de noche (con transición en el amanecer y el atardecer)
	local noche = 0
	if ck < 6.2 or ck > 18.6 then noche = 1
	elseif ck < 7.0 then noche = 1 - (ck - 6.2) / 0.8
	elseif ck > 17.8 then noche = (ck - 17.8) / 0.8 end
	local dorado = (t >= 27.6) and u(t, 27.6, 30.0) * 0.6 or 0
	L.ClockTime = ck
	L.GeographicLatitude = 35
	L.Brightness = 3.2 - 1.5 * noche L.ExposureCompensation = 0.12 + 0.05 * noche L.ShadowSoftness = 0.1
	L.Ambient = C3(72, 76, 96):Lerp(C3(70, 82, 130), noche) L.OutdoorAmbient = C3(120, 126, 146):Lerp(C3(100, 118, 175), noche)
	L.ColorShift_Top = C3(255, 232 - 14 * dorado, 200 - 30 * dorado)
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	-- la espera se ve más fría; los años cambian de tono
	local frio = ven(t, 10.8, 11.4, 21.0, 21.6) * 0.35
	if t >= 19.6 and t < 20.8 then frio = 0.5 end
	cc.Enabled = true cc.Saturation = 0.2 - 0.3 * frio + 0.06 * dorado cc.Contrast = 0.15 cc.Brightness = 0
	cc.TintColor = C3(255, 247 - 6 * dorado, 236 - 16 * dorado):Lerp(C3(232, 240, 255), frio)
	if E._bloom then E._bloom.Intensity = 0.4 E._bloom.Threshold = 1.6 E._bloom.Size = 24 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 + 0.08 * dorado E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
	if E._sky then pcall(function() E._sky.StarCount = (noche > 0.3) and 3000 or 0 E._sky.CelestialBodiesShown = true end) end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
local function permitido(a, b, t)
	local par = a < b and (a .. "|" .. b) or (b .. "|" .. a)
	if par == "K1|V5" and t >= 7.95 and t < 9.3 then return true end
	if par == "V1|V2" and t >= 0.4 and t < 2.1 then return true end
	if par == "V3|V4" and t >= 2.5 and t < 3.9 then return true end
	if par == "Leo|Max" and t >= 43.9 and t < 46.7 then return true end
	return false
end
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Banco, SET.Arboles, SET.Flores, SET.Farol, SET.Puente, SSP.Cartel}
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
					if m and m ~= x.n and x.n < m and not permitido(x.n, m, t) then nota(x.q.Name .. " x " .. q.Name, t) end
				end
				local leoSuelo = (x.n == "Leo" and t >= 28.5 and t < 31.1)
				if not leoSuelo then
					local bajo = 1e9 for _, c in ipairs(esquinas(x.p.CFrame, x.p.Size)) do bajo = math.min(bajo, c.Y) end
					if bajo < piso(x.p.Position.X, x.p.Position.Z) - 0.15 then nota(x.q.Name .. " bajo el piso", t) end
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

-- ================= miniatura (pose propia): Max solo en el spawn con dos vasos; atrás, el cartel del AÑO 3 =================
function E.miniatura()
	E.aplicar(21.0) E.luz(16.6)
	for _, r in ipairs(RAYOS) do r.CFrame = FUERA end
	local Mx = A.Max
	local p = W(9, 0, -0.6)
	local ang = suma(HOLD, {Neck = vv(-6)})
	local r2, c = plantar(Mx, p, V(0.35, 0, -1), ang)
	ropa(c, 0, 0)
	Mx.poner(c)
	ponerVaso(1, c[Mx.m.RightHand]) ponerVaso(2, c[Mx.m.LeftHand])
	pcall(Caras.poner, Mx.m, "preocupado")
	local h = Mx.m.Head.Position
	local obj = h + V(0, -0.2, 0) + (W(9, 4.4, 4.8) - h) * 0.25
	return CFrame.lookAt(h + V(2.8, -1.5, -7.0), obj)
end
return E
