-- Escena del short "En este pueblo, cada abrazo te da una vida" (ModuleScript ReplicatedStorage/ShortAbrazos/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas, sin física), igual que en Coima y Fiesta.
-- E.preparar(destino) crea actores, barras de corazones y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la luz.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
E.TOTAL = 100.0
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
local NOMBRES = {"Max", "Nina", "Leo", "V1", "V2", "V3", "V4", "V5", "K1", "K2"}
E.NOMBRES = NOMBRES

-- ================= marcas (local) =================
local SEAT = SET.Banco:GetAttribute("SEAT") or 1.55
local SM, SN = W(-0.3, 0, -1.85), W(-0.3, 0, 1.85)      -- asientos de Max y Nina (miran +X)
local MW = W(5, 0, -3)                                    -- Max mira a los niños (mira +X)
local NINA0 = W(5, 0, 9.95)                               -- la niña (mira -Z)
local MH = W(5, 0, 8.25)                                  -- Max abrazándola (mira +Z)
local MS, NS = W(5, 0, 7.45), W(5, 0, 10.75)              -- se separan y se miran
local CN = W(5, 0, 9.1)
E.CN = CN
-- parejas que se abrazan (montaje)
local A1, A2 = W(-9.78, 0, 8.5), W(-8.22, 0, 8.5)         -- V1 (mira +X) y V2 (mira -X)
local B1, B2 = W(22, 0, -0.78), W(22, 0, 0.78)            -- V3 (mira +Z) y V4 (mira -Z), en el camino
local C1, C2 = W(-6, 0, -7.28), W(-6, 0, -5.72)       -- Leo (mira +Z) y V5 (mira -Z), junto a la casa
local T_A, T_B, T_C = 13.2, 15.2, 16.9                    -- instante del abrazo (pop +1)
-- niños con la pelota
local K1P, K2P = W(14.5, 0, -9), W(14.5, 0, 3)
-- multitud: ángulos y llegadas
local RING = {{"V1", 0, 81.0}, {"V2", 55, 82.0}, {"V3", 125, 83.0}, {"V4", 180, 84.0}, {"V5", 305, 85.0}}
local function anillo(ang, r) return CN + V(math.cos(rad(ang)) * r, 0, math.sin(rad(ang)) * r) end
local FANS = {Leo = W(3.0, 0, 3.4), K1 = W(6.3, 0, -0.4), K2 = W(6.3, 0, -3.2)}

-- ================= corazones: cuentas y pops =================
local BASE = {Max = 1, Nina = 0, Leo = 27, V1 = 12, V2 = 20, V3 = 35, V4 = 50, V5 = 18, K1 = 9, K2 = 14}
local EVENTOS = {
	{T_A, "V1", 1}, {T_A, "V2", 1}, {T_B, "V3", 1}, {T_B, "V4", 1}, {T_C, "Leo", 1}, {T_C, "V5", 1},
	{57.0, "Max", -1}, {58.35, "Nina", 1},
	{69.9, "Max", 1}, {70.35, "Max", 1},
}
for i, r in ipairs(RING) do
	table.insert(EVENTOS, {r[3] + 0.3, "Max", 9})
	table.insert(EVENTOS, {r[3] + 0.45, "Nina", 6})
	table.insert(EVENTOS, {r[3] + 0.3, r[1], 1})
end
E.EVENTOS = EVENTOS
local function cuenta(n, t)
	local c, ult, d = BASE[n] or 0, nil, 0
	for _, e in ipairs(EVENTOS) do if e[2] == n and t >= e[1] then c = c + e[3] if not ult or e[1] > ult then ult = e[1] d = e[3] end end end
	return c, ult, d
end
E.cuenta = cuenta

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

-- ================= barras de corazones (BillboardGui, contenido girado 90° para el vertical) =================
local ROJO, GRIS = "#ff3b5c", "#9aa0a8"
local CORA = utf8.char(9829) -- corazón (sin caracteres no ASCII en la fuente: Studio la lee como Latin-1)
local function crearBarra(R, nombre)
	local head = R.m:FindFirstChild("Head")
	local bb = Instance.new("BillboardGui") bb.Name = "Barra" bb.Adornee = head bb.Size = UDim2.new(2.3, 0, 2.3, 0)
	bb.StudsOffsetWorldSpace = V(0, (nombre == "Max") and 2.85 or 2.35, 0) bb.LightInfluence = 0 bb.AlwaysOnTop = false bb.ResetOnSpawn = false
	bb.MaxDistance = 140 bb.Parent = head
	local t = Instance.new("TextLabel") t.Name = "T" t.AnchorPoint = Vector2.new(0.5, 0.5) t.Position = UDim2.fromScale(0.5, 0.5)
	t.Size = UDim2.fromScale(1, 0.42) t.Rotation = 90 t.BackgroundTransparency = 1 t.Font = Enum.Font.FredokaOne t.TextScaled = true
	t.RichText = true t.TextColor3 = Color3.new(1, 1, 1) t.TextStrokeTransparency = 0.15 t.TextStrokeColor3 = Color3.fromRGB(40, 20, 30) t.Text = ""
	t.Parent = bb
	local p = Instance.new("TextLabel") p.Name = "Pop" p.AnchorPoint = Vector2.new(0.5, 0.5) p.Position = UDim2.fromScale(0.85, 0.5)
	p.Size = UDim2.fromScale(0.62, 0.3) p.Rotation = 90 p.BackgroundTransparency = 1 p.Font = Enum.Font.FredokaOne p.TextScaled = true
	p.TextColor3 = Color3.fromRGB(120, 255, 140) p.TextStrokeTransparency = 0.1 p.Text = "+1" p.Visible = false p.Parent = bb
	R.barra = bb
end
local function ponerBarra(n, t)
	local R = A[n] if not R or not R.barra then return end
	local c, ult, d = cuenta(n, t)
	local bb = R.barra
	local txt
	if c <= 0 then txt = string.format('<font color="%s">%s</font> 0', GRIS, CORA)
	elseif c == 1 and (n == "Max" or n == "Nina") then txt = string.format('<font color="%s">%s</font>', ROJO, CORA)
	else txt = string.format('<font color="%s">%s</font> %d', ROJO, CORA, c) end
	if R._txt ~= txt then R._txt = txt bb.T.Text = txt end
	-- latido del corazón de Max cuando tiene uno solo
	local esc = 1
	if n == "Max" and c == 1 then esc = 1 + 0.12 * math.max(0, math.sin(t * 7.5)) ^ 6 end
	if n == "Max" and t >= 44.3 and t < 47.0 then esc = 1 + 0.22 * math.max(0, math.sin(t * 9)) ^ 4 end
	if n == "Max" and t >= 2.5 and t < 6.9 then esc = 1 + 0.18 * math.max(0, math.sin(t * 6.5)) ^ 4 end
	-- pop al ganar corazones
	local pop = ult and d > 0 and (t - ult) < 0.75
	if pop then local k = (t - ult) / 0.75 esc = esc + 0.35 * (1 - k) * (1 - k) end
	bb.T.Size = UDim2.fromScale(esc, 0.42 * esc)
	bb.Pop.Visible = pop and true or false
	if pop then
		local k = (t - ult) / 0.75
		bb.Pop.Text = "+" .. d
		bb.Pop.Position = UDim2.fromScale(0.78 + 0.2 * k, 0.5)
		bb.Pop.TextTransparency = math.max(0, k * 1.3 - 0.3) bb.Pop.TextStrokeTransparency = math.max(0.1, k * 1.3 - 0.3)
	end
	-- la barra se corre un poco hacia la espalda (en los abrazos no se tapan entre sí)
	local root = R.m:FindFirstChild("HumanoidRootPart")
	if root then
		local lv = root.CFrame.LookVector
		bb.StudsOffsetWorldSpace = V(0, (n == "Max") and 2.85 or 2.35, 0) - V(lv.X, 0, lv.Z) * 1.4
	end
	-- con la multitud solo cuentan las barras de Max y la niña
	local vis = true
	if n ~= "Max" and n ~= "Nina" and t >= 76.8 then vis = false end
	bb.Enabled = vis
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

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresAbrazos") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresAbrazos" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortAbrazos"):WaitForChild("Reparto")
	for _, n in ipairs(NOMBRES) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		m.Parent = F
		A[n] = rig(m)
		crearBarra(A[n], n)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
		E.focos["Barra" .. n] = function()
			local h, r = m:FindFirstChild("Head"), m:FindFirstChild("HumanoidRootPart")
			if not h or not r then return nil end
			local lv = r.CFrame.LookVector
			return h.Position + V(0, (n == "Max") and 2.85 or 2.35, 0) - V(lv.X, 0, lv.Z) * 1.4
		end
		E.focos["Pies" .. n] = function() local r = m:FindFirstChild("HumanoidRootPart") return r and (r.Position - V(0, A[n].alt - 0.9, 0)) end
		E.focos["Mano" .. n] = function() local h = m:FindFirstChild("RightHand") return h and h.Position end
	end
	-- corazón que vuela de Max a la niña
	local cz = Instance.new("Part") cz.Name = "CorazonVuela" cz.Size = V(0.2, 0.2, 0.2) cz.Transparency = 1 cz.Anchored = true cz.CanCollide = false cz.CanQuery = false cz.CanTouch = false cz.CFrame = FUERA cz.Parent = F
	local bb = Instance.new("BillboardGui") bb.Size = UDim2.new(3.6, 0, 3.6, 0) bb.LightInfluence = 0 bb.Parent = cz
	local tl = Instance.new("TextLabel") tl.Name = "T" tl.AnchorPoint = Vector2.new(0.5, 0.5) tl.Position = UDim2.fromScale(0.5, 0.5) tl.Size = UDim2.fromScale(1, 1)
	tl.Rotation = 90 tl.BackgroundTransparency = 1 tl.Font = Enum.Font.FredokaOne tl.TextScaled = true tl.Text = CORA
	tl.TextColor3 = Color3.fromRGB(255, 59, 92) tl.TextStrokeTransparency = 0.2 tl.Parent = bb
	local brillo = Instance.new("PointLight") brillo.Color = Color3.fromRGB(255, 90, 120) brillo.Range = 8 brillo.Brightness = 2 brillo.Parent = cz
	P.corazon = cz
	E.focos.Corazon = function() return cz.Position end
	E.focos.Pareja = function() return (A.Max.m.Head.Position + A.Nina.m.Head.Position) / 2 end
	-- pelota
	P.bola, P.franja = SET.Props.Pelota, SET.Props.PelotaFranja
	E.focos.Pelota = function() return P.bola.Position end
	-- banca: se ajusta a la altura del asiento calculada para Max (pies apoyados)
	E.calibrar()
	print("PREPARAR listo")
end

-- ================= calibraciones =================
function E.calibrar()
	local Mx, Ni = A.Max, A.Nina
	-- sentado en la banca (mira +X): muslos horizontales sobre el asiento
	local SENT = {LeftHip = vv(84, 0, -3), RightHip = vv(84, 0, 3), LeftKnee = vv(-80), RightKnee = vv(-80), LeftAnkle = vv(-4), RightAnkle = vv(-4), Waist = vv(3)}
	cal.SENT = SENT
	for _, x in ipairs({{"Max", SM}, {"Nina", SN}}) do
		local R, p = A[x[1]], x[2]
		local root = mira(V(p.X, O.Y + SEAT, p.Z), V(1, 0, 0)) * CF(0, R.alt, 0)
		local c = R.fk(root, SENT)
		local mn = minY(R, c, {"V_Muslo", "Falda", "Faldon"})
		root = root + V(0, O.Y + SEAT + 0.02 - mn, 0)
		-- si los pies quedan bajo el suelo, sube (la banca no se mueve)
		local c2 = R.fk(root, SENT)
		local pies = minY(R, c2, PIES)
		if pies < O.Y + 0.02 then root = root + V(0, O.Y + 0.02 - pies, 0) end
		cal["SENT_ROOT_" .. x[1]] = root
		local base = suma(SENT, {LeftShoulder = vv(16, 0, 12), RightShoulder = vv(16, 0, -12), LeftElbow = vv(48), RightElbow = vv(48)})
		cal["SENT_ANG_" .. x[1]] = base
	end
	-- Max sentado mira a la niña (al final) y a la cámara
	cal.SENT_MIRA_N = cabeza(Mx, cal.SENT_ROOT_Max, cal.SENT_ANG_Max, (cal.SENT_ROOT_Nina * CF(0, 1.4, 0)).Position)
	cal.SENT_MIRA_M = cabeza(Ni, cal.SENT_ROOT_Nina, cal.SENT_ANG_Nina, (cal.SENT_ROOT_Max * CF(0, 1.8, 0)).Position)
	cal.SENT_MIRA_PAREJAS = cabeza(Mx, cal.SENT_ROOT_Max, cal.SENT_ANG_Max, A1:Lerp(A2, 0.5) + V(0, 4, 0))
	-- abrazos de parejas: A (más alto) rodea por los hombros, B por la cintura
	local function calAbrazo(nA, pA, dA, nB, pB, dB)
		local RA, RB = A[nA], A[nB]
		local ra = raizDe(RA, pA, dA) local rb = raizDe(RB, pB, dB)
		local ca, cb = RA.fk(ra, {}), RB.fk(rb, {})
		local utA, utB = ca[RA.m.UpperTorso], cb[RB.m.UpperTorso]
		local ltA = ca[RA.m.LowerTorso]
		local DA = (RA.m:FindFirstChild("V_Torso") and RA.m.V_Torso.Size.Z) or 1
		local DB = (RB.m:FindFirstChild("V_Torso") and RB.m.V_Torso.Size.Z) or 1
		local baseA = {Waist = vv(-5), Neck = vv(-4, 24)}
		local baseB = {Waist = vv(-5), Neck = vv(-4, -24)}
		local aA = suma(suma(baseA, alcanzar(RA, ra, baseA, "Left", (utB * CF(0.55, 0.55, DB / 2 + 0.15)).Position)), alcanzar(RA, ra, baseA, "Right", (utB * CF(-0.55, 0.55, DB / 2 + 0.15)).Position))
		local aB = suma(suma(baseB, alcanzar(RB, rb, baseB, "Left", (ltA * CF(0.5, 0.35, DA / 2 + 0.15)).Position)), alcanzar(RB, rb, baseB, "Right", (ltA * CF(-0.5, 0.35, DA / 2 + 0.15)).Position))
		cal["HUG_" .. nA] = aA cal["HUG_" .. nB] = aB
	end
	calAbrazo("V1", A1, V(1, 0, 0), "V2", A2, V(-1, 0, 0))
	calAbrazo("V3", B1, V(0, 0, 1), "V4", B2, V(0, 0, -1))
	calAbrazo("Leo", C1, V(0, 0, 1), "V5", C2, V(0, 0, -1))
	calAbrazo("Max", MH, V(0, 0, 1), "Nina", NINA0, V(0, 0, -1))
	-- Max abre los brazos antes de abrazar
	do
		local r = raizDe(Mx, MH, V(0, 0, 1))
		local c = Mx.fk(r, {})
		local ut = c[Mx.m.UpperTorso]
		cal.ABRE = suma(alcanzar(Mx, r, {}, "Left", (ut * CF(-1.9, 0.2, -1.3)).Position), alcanzar(Mx, r, {}, "Right", (ut * CF(1.9, 0.2, -1.3)).Position))
		cal.MIRA_ABAJO_N = cabeza(Mx, r, {}, NINA0 + V(0, 3.2, 0))
		cal.MIRA_N_SEP = cabeza(Mx, raizDe(Mx, MS, V(0, 0, 1)), {}, NS + V(0, 3.6, 0))
		local rw = raizDe(Mx, MW, V(1, 0, 0))
		cal.MIRA_NINOS = cabeza(Mx, rw, {}, W(14.5, 3, -3))
		cal.MIRA_N_LEJOS = cabeza(Mx, raizDe(Mx, MW, V(0, 0, 1)), {}, NINA0 + V(0, 3, 0))
		cal.MANOS_MIRA = suma(alcanzar(Mx, r, {}, "Left", (c[Mx.m.Head] * CF(-0.35, -1.0, -1.2)).Position), alcanzar(Mx, r, {}, "Right", (c[Mx.m.Head] * CF(0.35, -1.0, -1.2)).Position))
	end
	do
		local r = raizDe(Ni, NS, V(0, 0, -1))
		cal.N_MIRA_M_SEP = cabeza(Ni, r, {}, MS + V(0, 4.6, 0))
		local r0 = raizDe(Ni, NINA0, V(0, 0, -1))
		cal.N_MIRA_MAX = cabeza(Ni, r0, {}, MH + V(0, 4.6, 0))
	end
	-- multitud: brazos hacia la pareja
	for _, x in ipairs(RING) do
		local n, ang = x[1], x[2]
		local R = A[n]
		local p = anillo(ang, 4.2)
		local d = dirA(p, CN)
		local r = raizDe(R, p, d)
		local c = R.fk(r, {})
		local ut = c[R.m.UpperTorso]
		local obj = CN + V(0, 3.4, 0)
		local frente = (obj - ut.Position)
		local fl = plano(frente).Unit
		local lado = V(-fl.Z, 0, fl.X)
		local mano = ut.Position + fl * 1.9 + V(0, 0.4, 0)
		cal["REACH_" .. n] = suma({Waist = vv(-8)}, suma(alcanzar(R, r, {}, "Left", mano - lado * 0.55), alcanzar(R, r, {}, "Right", mano + lado * 0.55)))
	end
	-- niños con la pelota: brazos al frente
	for _, x in ipairs({{"K1", K1P, V(0, 0, 1)}, {"K2", K2P, V(0, 0, -1)}}) do
		local R = A[x[1]]
		local r = raizDe(R, x[2], x[3])
		local c = R.fk(r, {})
		local ut = c[R.m.UpperTorso]
		cal["ATRAPA_" .. x[1]] = suma(alcanzar(R, r, {}, "Left", (ut * CF(-0.45, 0.1, -1.3)).Position), alcanzar(R, r, {}, "Right", (ut * CF(0.45, 0.1, -1.3)).Position))
	end
	print("CAL listo")
end

-- ================= MAX =================
local function enBanca(R, n, t, extra)
	local root = cal["SENT_ROOT_" .. n]
	local ang = suma(cal["SENT_ANG_" .. n], respirar(t, n == "Max" and 0 or 1.3))
	if extra then ang = suma(ang, extra) end
	return root, R.fk(root, ang)
end
local function fMax(t)
	local Mx = A.Max
	local ex = {fade = 0, gris = 0}
	-- 0 - 23: sentado solo en la banca
	if t < 23.0 then
		local x = triste()
		x = suma(x, {Neck = vv(10 * u(t, 1.0, 1.6) * (1 - u(t, 3.8, 4.4)))})
		local root, c = enBanca(Mx, "Max", t, x)
		return root, c, ex
	end
	-- 23 - 27.3: cruza el puente con cuidado (brazos abiertos para equilibrar), resbala en 25.2
	if t < 27.3 then
		local p, d, cam
		local bal = {LeftShoulder = vv(0, 0, -62), RightShoulder = vv(0, 0, 62), LeftElbow = vv(8), RightElbow = vv(8)}
		local ang
		if t < 25.2 then
			p, d, cam = andar({W(-4, 0, -24.6), W(-4, 0, -16.4)}, 23.0, 25.2, t, 0.45)
			ang = suma(suma(respirar(t, 0), cam), bal)
		elseif t < 26.1 then
			p, d = W(-4, 0, -16.4), V(0, 0, 1)
			local k = ven(t, 25.2, 25.35, 25.75, 26.05)
			local s = math.sin((t - 25.2) * 22) * k
			ang = suma(bal, {Waist = vv(-6 * k, 0, 16 * s), LeftShoulder = vv(0, 0, -30 * s), RightShoulder = vv(0, 0, -30 * s),
				LeftHip = vv(-14 * k, 0, -10 * k), LeftKnee = vv(-20 * k), Neck = vv(-18 * k)})
			ex.susto = true
		else
			p, d, cam = andar({W(-4, 0, -16.4), W(-4, 0, -9.9)}, 26.1, 27.3, t, 0.45)
			ang = suma(suma(respirar(t, 0), cam), bal)
		end
		ang = suma(ang, {Neck = vv(-20)})
		local root, c = plantar(Mx, p, d, ang)
		return root, c, ex
	end
	-- 27.3 - 49.4: de pie mirando a los niños; desde 31.9 gira hacia la niña
	if t < 49.4 then
		local d = dlerp(V(1, 0, 0), V(0, 0, 1), u(t, 32.0, 32.9))
		local ang = respirar(t, 0)
		ang = suma(ang, hacia(cal.MIRA_NINOS, {Neck = V()}, u(t, 31.4, 31.9)))
		ang = suma(ang, {Neck = vv(0, 55 * ven(t, 31.5, 31.9, 32.2, 32.8))})
		if t >= 32.6 then ang = hacia(ang, suma(respirar(t, 0), cal.MIRA_N_LEJOS), u(t, 32.6, 33.0)) end
		-- duda (44.3-48.6): mano al pecho
		local kd = ven(t, 44.4, 44.9, 48.3, 48.9)
		if kd > 0 then ang = suma(ang, {RightShoulder = vv(55 * kd, 0, -20 * kd), RightElbow = vv(95 * kd), Waist = vv(-3 * kd)}) end
		local root, c = plantar(Mx, MW, d, ang)
		return root, c, ex
	end
	-- 49.4 - 53.4: camina hacia la niña
	if t < 53.4 then
		local p, d, cam = andar({MW, MH}, 49.4, 53.4, t, 0.7)
		local ang = suma(respirar(t, 0), cam)
		ang = suma(ang, cal.MIRA_N_LEJOS)
		local root, c = plantar(Mx, p, V(0, 0, 1), ang)
		return root, c, ex
	end
	-- 53.4 - 71.4: abre los brazos y la abraza; se desvanece 59-64.3; vuelve en 69.9
	if t < 71.4 then
		local ang = respirar(t, 0)
		ang = hacia(ang, cal.ABRE, u(t, 53.4, 53.9) * (1 - u(t, 54.0, 54.55)))
		ang = hacia(ang, cal.HUG_Max, u(t, 54.0, 54.6))
		ang = suma(ang, {Neck = vv(-6 * u(t, 54.3, 55)), Waist = vv(-3)})
		-- se le cierran los ojos de a poco (63-66): cabeza más baja
		local root, c = plantar(Mx, MH, V(0, 0, 1), ang)
		ex.fade = 0.55 * u(t, 59.0, 64.3) * (1 - u(t, 69.9, 70.7))
		ex.gris = 0.65 * u(t, 58.6, 62.0) * (1 - u(t, 69.9, 70.6))
		return root, c, ex
	end
	-- 71.4 - 88.0: se separa un paso y la mira; la multitud llega
	if t < 88.0 then
		local k = u(t, 71.4, 72.2)
		local p = MH:Lerp(MS, k)
		local ang = respirar(t, 0)
		ang = hacia(ang, cal.HUG_Max, 1 - u(t, 71.4, 71.9))
		ang = suma(ang, cal.MIRA_N_SEP)
		if t > 71.4 and t < 72.2 then ang = suma(ang, caminar((t - 71.4) * 9, 0.3)) end
		-- con cada llegada mira alrededor y se ríe
		ang = suma(ang, {Neck = vv(0, 35 * math.sin((t - 80) * 1.3) * ven(t, 80.5, 81.2, 86.5, 87.2))})
		-- festejo al final
		ang = hacia(ang, festejo(t, 0), ven(t, 85.6, 86.0, 87.4, 87.9) * 0.6)
		local root, c = plantar(Mx, p, V(0, 0, 1), ang)
		return root, c, ex
	end
	-- 88 - 100: sentados en la banca; mira a la niña y, al final, a la cámara
	local ang = {}
	ang = hacia(ang, cal.SENT_MIRA_N, ven(t, 89.3, 89.8, 93.0, 93.6))
	-- mira a la cámara (la cámara está hacia +X): cabeza al frente
	local root, c = enBanca(Mx, "Max", t, ang)
	ex.habla = (t >= 93.6 and t < 97.3) or (t >= 97.6 and t < 99.6)
	return root, c, ex
end

-- ================= NINA =================
local function fNina(t)
	local Ni = A.Nina
	local ex = {fade = 0, gris = 0}
	if t < 32.0 then return nil, nil, ex end
	if t < 71.4 then
		local ang = respirar(t, 1.3)
		ang = suma(ang, hacia(suma(triste(), {Neck = vv(16)}), {Neck = V()}, u(t, 58.4, 59.0)))
		-- se abraza a sí misma, sola (32-52)
		local ks = 1 - u(t, 52.6, 53.4)
		ang = suma(ang, {LeftShoulder = vv(30 * ks, 0, 20 * ks), RightShoulder = vv(30 * ks, 0, -20 * ks), LeftElbow = vv(70 * ks), RightElbow = vv(70 * ks)})
		-- mira a Max cuando llega (52.8)
		ang = hacia(ang, suma(ang, cal.N_MIRA_MAX), u(t, 52.6, 53.2) * (1 - u(t, 54.0, 54.5)))
		-- lo abraza de vuelta (65.8)
		ang = hacia(ang, cal.HUG_Nina, u(t, 65.8, 66.5))
		local root, c = plantar(Ni, NINA0, V(0, 0, -1), ang)
		ex.fade = (0.08 + 0.14 * u(t, 36.4, 39.5) + 0.14 * u(t, 49.0, 52.2)) * (1 - u(t, 58.3, 59.3))
		ex.gris = 0.38 * (1 - u(t, 58.3, 59.3))
		return root, c, ex
	end
	if t < 88.0 then
		local k = u(t, 71.4, 72.2)
		local p = NINA0:Lerp(NS, k)
		local ang = respirar(t, 1.3)
		ang = hacia(ang, cal.HUG_Nina, 1 - u(t, 71.4, 71.9))
		ang = suma(ang, cal.N_MIRA_M_SEP)
		if t > 71.4 and t < 72.2 then ang = suma(ang, caminar((t - 71.4) * 9, 0.3)) end
		ang = suma(ang, {Neck = vv(0, -30 * math.sin((t - 80) * 1.1) * ven(t, 80.8, 81.4, 86.5, 87.2))})
		ang = hacia(ang, festejo(t, 1), ven(t, 85.6, 86.0, 87.4, 87.9) * 0.6)
		local root, c = plantar(Ni, p, V(0, 0, -1), ang)
		return root, c, ex
	end
	local ang = {}
	ang = hacia(ang, cal.SENT_MIRA_M, ven(t, 89.0, 89.6, 92.6, 93.2))
	local root, c = enBanca(Ni, "Nina", t, ang)
	return root, c, ex
end

-- ================= parejas, transeúntes y multitud =================
-- datos por actor: tramo de pareja (camino, llegada, hug), paso junto a la niña, anillo
local PAREJA = {
	V1 = {pts = {W(-24, 0, 8.5), A1}, t0 = 6.6, t1 = 12.9, d = V(1, 0, 0), hug = T_A},
	V2 = {pts = {W(6.5, 0, 8.5), A2}, t0 = 6.6, t1 = 12.9, d = V(-1, 0, 0), hug = T_A},
	V3 = {pts = {W(22, 0, -13.5), B1}, t0 = 8.6, t1 = 14.9, d = V(0, 0, 1), hug = T_B},
	V4 = {pts = {W(22, 0, 17), B2}, t0 = 6.6, t1 = 14.9, d = V(0, 0, -1), hug = T_B},
	Leo = {pts = {W(-6, 0, -10.6), C1}, t0 = 13.6, t1 = 16.6, d = V(0, 0, 1), hug = T_C},
	V5 = {pts = {W(-6, 0, 1.2), C2}, t0 = 13.6, t1 = 16.6, d = V(0, 0, -1), hug = T_C},
}
local PASO = {V1 = {pts = {W(10, 0, -8), W(10, 0, 26)}, t0 = 38.8, t1 = 45.0}, V2 = {pts = {W(10, 0, -10.6), W(10, 0, 22)}, t0 = 39.8, t1 = 46.0}}
local function fGente(n, t)
	local R = A[n]
	local ang = respirar(t, #n * 0.7)
	-- montaje de parejas (6.6 - 19.4)
	local pa = PAREJA[n]
	if pa and t >= 6.4 and t < 19.4 then
		if t < pa.t0 then
			-- esperan de pie al inicio de su camino, conversando
			ang = suma(ang, {Neck = vv(0, 18 * math.sin(t * 1.2 + #n))})
			local root, c = plantar(R, pa.pts[1], dirA(pa.pts[1], pa.pts[2]), ang)
			return root, c
		end
		if t < pa.t1 then
			local p, d, cam = andar(pa.pts, pa.t0, pa.t1, t, 1)
			ang = suma(ang, cam)
			local root, c = plantar(R, p, d, ang)
			return root, c
		end
		ang = hacia(ang, cal["HUG_" .. n], u(t, pa.t1, pa.hug))
		ang = suma(ang, {Waist = vv(0, 4 * math.sin((t - pa.hug) * 3) * u(t, pa.hug, pa.hug + 0.4))})
		local root, c = plantar(R, pa.pts[#pa.pts], pa.d, ang)
		return root, c
	end
	-- pasan junto a la niña sin mirarla (38.8 - 46)
	local ps = PASO[n]
	if ps and t >= ps.t0 and t < ps.t1 then
		local p, d, cam = andar(ps.pts, ps.t0, ps.t1, t, 1)
		ang = suma(ang, cam)
		ang = suma(ang, {Neck = vv(0, -25)}) -- miran hacia el otro lado
		local root, c = plantar(R, p, d, ang)
		return root, c
	end
	-- multitud (73.5 - 88)
	for i, r in ipairs(RING) do
		if r[1] == n and t >= 73.5 and t < 88.0 then
			local ang0 = r[2]
			local lejos = anillo(ang0, 12.5)
			local cerca = anillo(ang0, 4.2)
			local tIn0, tIn1 = r[3] - 2.6, r[3]
			local p, d
			if t < tIn0 then
				-- conversan de pie; en 77.3 se dan vuelta hacia la pareja
				p = lejos
				local fuera = dirA(CN, lejos)
				local lado = V(-fuera.Z, 0, fuera.X)
				d = dlerp(lado, -fuera, u(t, 77.3 + i * 0.12, 77.9 + i * 0.12))
				ang = suma(ang, {Neck = vv(0, 20 * math.sin(t * 1.4 + i))})
			elseif t < tIn1 then
				local q, dd, cam = andar({lejos, cerca}, tIn0, tIn1, t, 1)
				p, d = q, dirA(lejos, cerca)
				ang = suma(ang, cam)
			else
				p, d = cerca, dirA(cerca, CN)
				ang = hacia(ang, cal["REACH_" .. n], u(t, tIn1 - 0.1, tIn1 + 0.35))
				ang = hacia(ang, festejo(t, i), ven(t, 85.6, 86.0, 87.4, 87.9) * 0.7)
			end
			local root, c = plantar(R, p, d, ang)
			return root, c
		end
	end
	-- fans que festejan (Leo y los niños) 75 - 88
	local fp = FANS[n]
	if fp and t >= 75.0 and t < 88.0 then
		local d = dirA(fp, CN)
		local k = ven(t, 79.0, 79.6, 87.4, 87.9)
		ang = hacia(ang, festejo(t, #n), k)
		ang = suma(ang, {Waist = vv(0, 0, 4 * math.sin(t * 6) * k)})
		local root, c = plantar(R, fp, d, ang)
		return root, c
	end
	-- niños con la pelota (27.0 - 32.2)
	if (n == "K1" or n == "K2") and t >= 27.0 and t < 32.2 then
		local p = (n == "K1") and K1P or K2P
		local d = (n == "K1") and V(0, 0, 1) or V(0, 0, -1)
		ang = hacia(ang, cal["ATRAPA_" .. n], 0.85)
		ang = suma(ang, {Waist = vv(-6 + 4 * math.sin(t * 4)), LeftKnee = vv(-12), RightKnee = vv(-12), LeftHip = vv(8), RightHip = vv(8)})
		local root, c = plantar(R, p, d, ang)
		return root, c
	end
	return nil, nil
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

-- ================= pelota =================
local function pelotaCF(t)
	if t < 27.0 or t >= 32.2 then return nil end
	local per = 1.45
	local s = (t - 27.0) / per
	local i = math.floor(s)
	local f = s - i
	local a = K1P + V(0, 2.6, 1.3)
	local b = K2P + V(0, 2.4, -1.3)
	if i % 2 == 1 then a, b = b, a end
	local p = a:Lerp(b, f) + V(0, 3.2 * 4 * f * (1 - f), 0)
	return CF(p) * CFrame.Angles(f * 6, f * 3, 0)
end

-- ================= corazón que vuela (57.0 - 58.35) =================
local function corazonCF(t)
	if t < 57.0 or t >= 58.35 then return nil end
	local k = suave((t - 57.0) / 1.35)
	local a = E.focos.BarraMax() local b = E.focos.BarraNina()
	local p = a:Lerp(b, k) + V(0, 1.6 * math.sin(math.pi * k), 0)
	return CF(p)
end

-- ================= aplicar =================
function E.aplicar(t)
	E._t = t
	local rM, cM, exM = fMax(t)
	ropa(cM, t, 0)
	A.Max.poner(cM)
	desvanecer(A.Max, exM.fade or 0, exM.gris or 0)
	E._exM = exM
	local rN, cN, exN = fNina(t)
	A.Nina.poner(cN)
	desvanecer(A.Nina, exN.fade or 0, exN.gris or 0)
	for _, n in ipairs({"Leo", "V1", "V2", "V3", "V4", "V5", "K1", "K2"}) do
		local r, c = fGente(n, t)
		A[n].poner(c)
	end
	for _, n in ipairs(NOMBRES) do ponerBarra(n, t) end
	-- pelota
	local bc = pelotaCF(t)
	P.bola.CFrame = bc or FUERA
	P.franja.CFrame = bc and (bc * CFrame.Angles(0, 0, 0)) or FUERA
	-- corazón volando
	local cc = corazonCF(t)
	P.corazon.CFrame = cc or FUERA
	E._cM, E._cN = cM, cN
	return cM
end

-- ================= caras =================
E.caras = {
	{0, "Max", "preocupado"}, {6.9, "Max", "normal"}, {13.0, "Max", "preocupado"}, {18.6, "Max", "preocupado"}, {23.0, "Max", "preocupado"},
	{25.2, "Max", "miedo"}, {26.1, "Max", "preocupado"}, {27.3, "Max", "normal"}, {29.8, "Max", "preocupado"}, {32.6, "Max", "sorpresa"},
	{34.0, "Max", "preocupado"}, {44.3, "Max", "miedo"}, {48.6, "Max", "decidido"}, {54.0, "Max", "normal"}, {56.0, "Max", "feliz"},
	{59.6, "Max", "normal"}, {62.6, "Max", "feliz"}, {66.0, "Max", "sorpresa"}, {70.0, "Max", "sorpresa"}, {72.9, "Max", "feliz"},
	{81.0, "Max", "sorpresa"}, {82.0, "Max", "feliz"}, {88.0, "Max", "feliz"}, {94.0, "Max", "feliz"}, {97.6, "Max", "feliz"},
	{0, "Nina", "preocupado"}, {41.6, "Nina", "miedo"}, {48.6, "Nina", "preocupado"}, {53.0, "Nina", "sorpresa"}, {58.4, "Nina", "sorpresa"},
	{59.6, "Nina", "feliz"}, {61.0, "Nina", "preocupado"}, {65.8, "Nina", "decidido"}, {67.2, "Nina", "feliz"}, {88.0, "Nina", "feliz"},
	{0, "V1", "feliz"}, {0, "V2", "feliz"}, {0, "V3", "feliz"}, {0, "V4", "feliz"}, {0, "V5", "feliz"}, {0, "Leo", "feliz"}, {0, "K1", "feliz"}, {0, "K2", "feliz"},
	{38.0, "V1", "normal"}, {38.0, "V2", "normal"}, {73.0, "V1", "feliz"}, {73.0, "V2", "feliz"}, {77.3, "V3", "sorpresa"}, {79.0, "V3", "feliz"},
}
local function R_(m) local p = m:FindFirstChild("CaraPlano") return p and p.Cara.R end
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
	-- Max habla a cámara al final (boca procedural)
	local R = R_(A.Max.m)
	if R then
		local ex = E._exM or {}
		if ex.habla then
			local k = math.abs(math.sin(t * 13)) * (0.6 + 0.4 * math.sin(t * 5.3))
			R.Boca.Tapa.Visible = k < 0.15
			R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
			R.Boca.Rotation = 0
			A.Max._hablo = true
		elseif A.Max._hablo then A.Max._hablo = false pcall(Caras.poner, A.Max.m, A.Max._cara or "feliz") end
	end
	-- ojos cerrados de Max mientras se desvanece en paz (63.5-66)
	if t >= 63.4 and t < 65.9 then pcall(Caras.parpadear, A.Max.m, true) A.Max._parp = true end
end
function E.parpadear(t)
	local i = 0
	for n, a in pairs(A) do
		i = i + 1
		local on = ((t + i * 0.37) % 2.7) < 0.12
		if n == "Max" and t >= 63.4 and t < 65.9 then on = true end
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= iluminación (tarde soleada; dorada al final) =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Abrazos") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Abrazos" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
		E._sky = L:FindFirstChildOfClass("Sky")
	end
	-- la tarde avanza: 15.8 al inicio, 17.2 en la banca del final
	local dorado = u(t, 86.0, 89.0)
	L.ClockTime = 15.9 + 0.6 * lin(t, 0, 86) + 0.7 * dorado
	L.GeographicLatitude = 35
	L.Brightness = 3.2 - 0.4 * dorado L.ExposureCompensation = 0.12 L.ShadowSoftness = 0.1
	L.Ambient = C3(72, 76, 96) L.OutdoorAmbient = C3(120, 126, 146) L.ColorShift_Top = C3(255, 232 - 14 * dorado, 200 - 30 * dorado)
	L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	-- los minutos "grises" (sola / desvaneciéndose) bajan la saturación
	local frio = ven(t, 32.0, 34.0, 57.5, 58.6) * 0.5 + ven(t, 58.6, 60.0, 69.6, 70.6) * 0.7
	cc.Enabled = true cc.Saturation = 0.22 - 0.3 * frio + 0.06 * dorado cc.Contrast = 0.15 cc.Brightness = 0
	cc.TintColor = C3(255, 247 - 6 * dorado, 236 - 16 * dorado):Lerp(C3(236, 242, 255), frio * 0.6)
	if E._bloom then E._bloom.Intensity = 0.4 E._bloom.Threshold = 1.6 E._bloom.Size = 24 end
	if E._sun then E._sun.Enabled = true E._sun.Intensity = 0.12 + 0.08 * dorado E._sun.Spread = 0.6 end
	if E._atm then E._atm.Density = 0.24 E._atm.Offset = 0.2 E._atm.Color = C3(200, 212, 230) E._atm.Decay = C3(110, 130, 160) E._atm.Glare = 0.2 E._atm.Haze = 0.6 end
	if E._sky then pcall(function() E._sky.StarCount = 0 E._sky.CelestialBodiesShown = true end) end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
-- contactos permitidos (abrazos y banca)
local function permitido(a, b, t)
	local par = a < b and (a .. "|" .. b) or (b .. "|" .. a)
	if par == "V1|V2" and t >= 12.2 and t < 19.5 then return true end
	if par == "V3|V4" and t >= 14.2 and t < 19.5 then return true end
	if par == "Leo|V5" and t >= 15.9 and t < 19.5 then return true end
	if par == "Max|Nina" and t >= 53.6 and t < 72.2 then return true end
	if (a == "Max" or a == "Nina" or b == "Max" or b == "Nina") and t >= 80.5 and t < 88 then return true end
	-- abrazo grupal: la gente del anillo se toca las manos una vez que llegó
	local enAnillo = {V1 = 81.0, V2 = 82.0, V3 = 83.0, V4 = 84.0, V5 = 85.0}
	if enAnillo[a] and enAnillo[b] and t >= math.max(enAnillo[a], enAnillo[b]) - 0.3 and t < 88 then return true end
	return false
end
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Banco, SET.Arboles, SET.Flores, SET.Farol, SET.Puente}
	if pueblo then
		for _, x in ipairs(pueblo:GetChildren()) do table.insert(env, x) end
	end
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
				local sentado = (x.n == "Max" and (t < 23.0 or t >= 88.0)) or (x.n == "Nina" and t >= 88.0)
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do
					if not esP[q] and q.Transparency < 1 and not (sentado and q:IsDescendantOf(SET.Banco)) then
						nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.", ""), t)
					end
				end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					if m and m ~= x.n and x.n < m and not permitido(x.n, m, t) then nota(x.q.Name .. " x " .. q.Name, t) end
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

-- ================= miniatura (pose propia, no es un cuadro del video) =================
-- Max abraza a la niña, ella vuelve a tener color y un corazón grande flota entre los dos. Cámara baja.
function E.miniatura()
	-- Max solo en la banca, de frente, con su único corazón encima
	E.aplicar(3.0) E.luz(3.0)
	pcall(Caras.poner, A.Max.m, "preocupado")
	local h = A.Max.m.Head.Position
	return CFrame.lookAt(h + V(4.6, 0.2, 0.5), h + V(0, 1.25, 0))
end
return E
