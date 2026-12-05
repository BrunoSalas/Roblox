-- Escena del short "Detective Max: ¿Quién se comió la última pizza?" (ModuleScript ReplicatedStorage/ShortDetective/Escena)
-- Cuerpos movidos por cinemática propia (piezas ancladas, sin física). Las poses de contacto (manos en la mesa, lámpara,
-- lupa, porción, cara) se calculan con un buscador de ángulos sobre medidas reales: nadie atraviesa a nadie.
-- E.preparar(destino) crea actores y calibra; E.aplicar(t) deja la escena en el tiempo t; E.luz(t) pone la iluminación.
local E = {}
local RS = game:GetService("ReplicatedStorage")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
local O = V(600, 300, -500)
local function W(x, y, z) return O + V(x, y, z) end
E.O = O E.W = W
local SET = workspace:WaitForChild("SetDetective")
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function sal(k) k = math.clamp(k, 0, 1) return 1 - (1 - k) ^ 2 end
local function u(s, a, b) return suave((s - a) / (b - a)) end
local function ven(s, a, b, c, d) return math.min(u(s, a, b), 1 - u(s, c, d)) end
local function plano(d) return V(d.X, 0, d.Z) end
local function mira(p, d) d = plano(d) if d.Magnitude < 1e-3 then d = V(0, 0, 1) end return CFrame.lookAt(p, p + d.Unit) end
local function dlerp(a, b, k) return plano(a).Unit:Lerp(plano(b).Unit, k) end
local FUERA = CF(0, -300, 0)
E.FUERA = FUERA
local TOPE = 2.3
-- piso: el tapete (x ±5, z -2.5..6.1) está 0.065 sobre la madera
local function piso(x, z) if math.abs(x - O.X) <= 5 and (z - O.Z) >= -2.5 and (z - O.Z) <= 6.1 then return O.Y + 0.065 end return O.Y end
E.piso = piso
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end

-- ================= utilidades de medida =================
local function esquinas(cf, s)
	local h = s / 2 local t = {}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end
local function radio(p) if p.Name:find("Hand") then return 0.3 end return math.min(p.Size.X, p.Size.Y, p.Size.Z) / 2 end

-- ================= rig cinemático (igual que Ctrl+Z) =================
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
	function R.fk(rootCF, ang, roto)
		local cfs = {[root] = rootCF}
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
	-- piezas por nombre (las visibles con el mismo nombre en ambos lados se guardan en listas)
	R.por = {}
	for _, p in ipairs(R.partes) do R.por[p.Name] = R.por[p.Name] or {} table.insert(R.por[p.Name], p) end
	return R
end
local function minY(R, cfs, nombres)
	local mn = 1e9
	for _, n in ipairs(nombres) do for _, p in ipairs(R.por[n] or {}) do if cfs[p] and p.Transparency < 1 then for _, q in ipairs(esquinas(cfs[p], p.Size)) do mn = math.min(mn, q.Y) end end end end
	return mn
end

-- ================= poses =================
local function mezclar(a, b, k)
	local r = {}
	for n, x in pairs(a) do r[n] = x end
	for n, y in pairs(b) do r[n] = (r[n] or V()):Lerp(y, k) end
	for n, x in pairs(a) do if b[n] == nil then r[n] = x:Lerp(V(), k) end end
	return r
end
local function suma(a, b) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (r[n] or V()) + y end return r end
local function hacia(a, b, k) local r = {} for n, x in pairs(a) do r[n] = x end for n, y in pairs(b) do r[n] = (a[n] or V()):Lerp(y, k) end return r end
local function escala(a, k) local r = {} for n, x in pairs(a) do r[n] = x * k end return r end
local function caminar(fase, amp)
	amp = amp or 1
	local s = math.sin(fase)
	return {LeftHip = vv(28 * s * amp), RightHip = vv(-28 * s * amp),
		LeftKnee = vv(-math.max(0, -s) * 35 * amp), RightKnee = vv(-math.max(0, s) * 35 * amp),
		LeftShoulder = vv(-20 * s * amp), RightShoulder = vv(20 * s * amp), LeftElbow = vv(12 * amp), RightElbow = vv(12 * amp)}
end
local function respirar(t, k) return {Waist = vv(1.2 * math.sin(t * 2.1 + k)), Neck = vv(0.8 * math.sin(t * 2.1 + k + 1))} end

-- ================= estado =================
local A, P, cal = {}, {}, {}
E.A, E.P, E.cal = A, P, cal
E.focos = {}

-- marcas (local)
local D = W(-5, 0, -9.0)        -- puerta
local VW = W(-8.75, 0, 3.6)    -- junto a la ventana (mira -x)
local M0 = W(-0.5, 0, -2.35)   -- Max frente a la mesa (mira +z)
local K = W(5.4, 0, 5.1)      -- Max arrodillado junto a Leo (mira -x)
local PP = W(0.35, 0, -3.0)     -- Max al final de la deducción
local LS, NS = W(6.3, 0, 0.3), W(7.4, 0, 3.4) -- Leo y Nico de pie al inicio
local SIL = {Nico = W(-2.1, 0, 5.4), Leo = W(2.0, 0, 5.4)}
local LP = W(0.15, TOPE, -0.2)   -- donde cae la porción
local CUERPO = {"V_Torso", "V_Cinturon", "V_BrazoSup", "V_Antebrazo", "V_Puno", "V_Muslo", "V_Pierna", "V_Pie", "V_Cabeza"}

-- ================= buscador de brazos =================
-- devuelve ang (Shoulder/Elbow del lado) que lleva el puño a 'obj' desde la pose 'base'
local function alcanzar(R, rootCF, base, lado, obj, rango)
	local mano = R.m:FindFirstChild(lado .. "Hand")
	local sh, el = lado .. "Shoulder", lado .. "Elbow"
	rango = rango or {}
	local best, bp = 1e9, nil
	local function prueba(x, z, e)
		local a = {} for n, q in pairs(base) do a[n] = q end
		a[sh] = (a[sh] or V()) + vv(x, 0, z) a[el] = vv(e)
		local c = R.fk(rootCF, a)
		local h = c[mano].Position
		local d = (h - obj).Magnitude
		if rango.abajo and h.Y < obj.Y - 0.02 then d = d + 3 end
		if rango.mesa then
			for _, pn in ipairs({lado .. "UpperArm", lado .. "LowerArm"}) do
				local pp = R.m[pn]
				for _, q in ipairs(esquinas(c[pp], pp.Size * 0.85)) do
					local l = q - O
					if l.X > -3.25 and l.X < 3.25 and l.Z > -0.85 and l.Z < 2.85 and l.Y > TOPE - 0.5 and l.Y < TOPE + 0.05 then d = d + 1 end
				end
			end
		end
		if d < best then best = d bp = {x, z, e} end
	end
	for x = rango.x0 or -40, rango.x1 or 180, 15 do for z = -75, 75, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
	local b0 = bp
	for x = b0[1] - 12, b0[1] + 12, 3 do for z = b0[2] - 12, b0[2] + 12, 3 do for e = math.max(0, b0[3] - 12), math.min(160, b0[3] + 12), 3 do prueba(x, z, e) end end end
	local r = {} r[sh] = (base[sh] or V()) + vv(bp[1], 0, bp[2]) r[el] = vv(bp[3])
	return r, best
end

-- busca cadera y rodilla para que el muslo y la tibia apunten a las direcciones dadas (mundo)
local function solPierna(R, rootCF, base, lado, dM, dT)
	local UL, LL = R.m[lado .. "UpperLeg"], R.m[lado .. "LowerLeg"]
	local hip, knee = lado .. "Hip", lado .. "Knee"
	local a = {} for n, q in pairs(base) do a[n] = q end
	local bh, bz, bc = 0, 0, 1e9
	for h = -100, 160, 4 do for z = -24, 24, 8 do
		a[hip] = vv(h, 0, z) a[knee] = vv(0)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[UL].UpVector):Dot(dM.Unit)
		if cost < bc then bc = cost bh = h bz = z end
	end end
	for h = bh - 3, bh + 3, 1 do for z = bz - 6, bz + 6, 2 do
		a[hip] = vv(h, 0, z) a[knee] = vv(0)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[UL].UpVector):Dot(dM.Unit)
		if cost < bc then bc = cost bh = h bz = z end
	end end
	a[hip] = vv(bh, 0, bz)
	local bk, bkz, kc = 0, 0, 1e9
	for k = -160, 160, 4 do for kz = -90, 90, 15 do
		a[knee] = vv(k, 0, kz)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[LL].UpVector):Dot(dT.Unit)
		if cost < kc then kc = cost bk = k bkz = kz end
	end end
	local b0, b1 = bk, bkz
	for k = b0 - 4, b0 + 4, 1 do for kz = b1 - 15, b1 + 15, 3 do
		a[knee] = vv(k, 0, kz)
		local c = R.fk(rootCF, a)
		local cost = 1 - (-c[LL].UpVector):Dot(dT.Unit)
		if cost < kc then kc = cost bk = k bkz = kz end
	end end
	return vv(bh, 0, bz), vv(bk, 0, bkz), bc + kc
end

-- ================= lip sync (20 fps, 0-9) =================
local LIP = {
	{"Leo", 0.45, "29867778048698887956962035332"},
	{"Max", 2.7, "8999479655498888873877423710565232221"},
	{"Max", 9.5, "49767955088656533016754593249500676422322"},
	{"Nico", 11.85, "866997823873279834866750332"},
	{"Max", 13.9, "609888005957776219745930762664768966650074028550221"},
	{"Max", 18.65, "06986289406984276633200000000259969778711774553443"},
	{"Leo", 21.35, "4697976788355332"},
	{"Max", 22.35, "578898376634410000000068304978402964555554"},
	{"Nico", 25.35, "688332000000006972362298479438"},
	{"Max", 26.85, "46779853049666434576432"},
	{"Max", 28.9, "961079500985277730475777643666532310"},
	{"Max", 31.3, "968979984272044695548876404402476421"},
	{"Max", 33.6, "85203789876553100000002698696850494087525543"},
	{"Max", 41.0, "019844559421973377745542"},
	{"Max", 46.6, "387601877592770867559646754323"},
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
E.boca = boca

-- ================= preparación =================
function E.preparar(destino)
	local old = destino:FindFirstChild("ActoresDetective") if old then old:Destroy() end
	local F = Instance.new("Folder") F.Name = "ActoresDetective" F.Parent = destino
	E.carpeta = F
	local src = RS:WaitForChild("ShortDetective"):WaitForChild("Reparto")
	for _, n in ipairs({"Max", "Leo", "Nico"}) do
		local m = src[n]:Clone() m.Name = n
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.RequiresNeck = false
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end) end
		for _, s in ipairs(m:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
		pcall(Caras.crear, m)
		-- extras de Max: mancha de salsa en la bufanda y el borde de la porción asomando del bolsillo
		if n == "Max" then
			local buf = m:FindFirstChild("BufandaPunta")
			if buf then
				local function pieza(nm, s, cf, c, sh)
					local q = Instance.new("Part") q.Name = nm q.Size = s q.CFrame = cf q.Color = c q.Material = Enum.Material.SmoothPlastic
					q.CanCollide = false q.Massless = true q.CastShadow = false if sh then q.Shape = sh end q.Parent = m
					local w = Instance.new("WeldConstraint") w.Part0 = buf w.Part1 = q w.Parent = q
					return q
				end
				local fr = buf.CFrame * CF(0.04, -0.2, -buf.Size.Z / 2 - 0.006)
				pieza("Mancha", V(0.016, 0.21, 0.21), fr * CFrame.Angles(0, rad(90), 0), C3(196, 36, 26), Enum.PartType.Cylinder)
				pieza("ManchaGota", V(0.016, 0.09, 0.09), fr * CF(-0.07, -0.15, 0) * CFrame.Angles(0, rad(90), 0), C3(196, 36, 26), Enum.PartType.Cylinder)
				pieza("ManchaGota2", V(0.016, 0.06, 0.06), fr * CF(0.09, 0.12, 0) * CFrame.Angles(0, rad(90), 0), C3(196, 36, 26), Enum.PartType.Cylinder)
			end
			local ut = m:FindFirstChild("UpperTorso")
			local asomo = Instance.new("Part") asomo.Name = "Asomo" asomo.Shape = Enum.PartType.Cylinder
			asomo.Size = V(0.36, 0.13, 0.13) asomo.Color = C3(214, 150, 70) asomo.Material = Enum.Material.SmoothPlastic
			asomo.CanCollide = false asomo.Massless = true asomo.CFrame = ut.CFrame * CF(0.55, -0.37, -0.5) * CFrame.Angles(0, 0, rad(-12)) asomo.Parent = m
			local w = Instance.new("WeldConstraint") w.Part0 = ut w.Part1 = asomo w.Parent = asomo
		end
		-- pecas de Nico
		if n == "Nico" then
			local pl = m:FindFirstChild("CaraPlano")
			if pl then
				for k, d in ipairs({{0.26, 0.56}, {0.31, 0.6}, {0.21, 0.6}, {0.74, 0.56}, {0.69, 0.6}, {0.79, 0.6}}) do
					local f = Instance.new("Frame") f.Name = "Peca" f.AnchorPoint = Vector2.new(0.5, 0.5) f.Size = UDim2.fromScale(0.025, 0.025)
					f.Position = UDim2.fromScale(d[1], d[2]) f.BackgroundColor3 = C3(200, 120, 80) f.BorderSizePixel = 0 f.Parent = pl.Cara.R
					local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = f
				end
			end
		end
		m.Parent = F
		A[n] = rig(m)
		E.focos[n] = function() local h = m:FindFirstChild("Head") return h and h.Position end
	end
	E.focos.ManoD = function() return A.Max.m.RightHand.Position end
	E.focos.Mancha = function() local p = A.Max.m:FindFirstChild("Mancha") return p and p.Position end
	-- props del set
	local PR = SET.Props
	P.lampara = PR.Lampara
	P.cab, P.foco, P.art = P.lampara.Cabeza, P.lampara.Foco, P.lampara.Articulacion
	P.piv = P.art.Position
	P.luzLamp, P.resplandor = P.foco.Luz, P.foco.Resplandor
	E.focos.Lampara = function() return P.cab.Position end
	P.caja = PR.CajaPizza
	E.focos.Caja = function() return P.caja.Fondo.Position + V(0, 0.2, 0) end
	P.porcion = PR.Porcion
	P.porRel = {} for _, q in ipairs(P.porcion:GetDescendants()) do if q:IsA("BasePart") then P.porRel[q] = P.porcion.PrimaryPart.CFrame:ToObjectSpace(q.CFrame) end end
	-- centro geométrico de la porción (la Trasera está desplazada hacia el borde)
	P.porCentro = CF(0, 0, 0.2125)
	E.focos.Porcion = function() return P._porPos or LP end
	P.tablillas = {}
	for i = 1, 15 do P.tablillas[i] = SET.Ventana.Tablillas["Tablilla" .. i] P.tablillas[i]:SetAttribute("Y0", P.tablillas[i].Position.Y) end
	P.barra = SET.Ventana.BarraPersiana
	-- lupa (se crea aquí, en la mano derecha de Max)
	local lu = Instance.new("Model") lu.Name = "Lupa" lu.Parent = F
	P.lupa = {}
	local function lp(nm, s, off, c, mat, sh, tr)
		local q = Instance.new("Part") q.Name = nm q.Size = s q.Color = c q.Material = mat or Enum.Material.SmoothPlastic
		q.Anchored = true q.CanCollide = false q.CanQuery = false q.CastShadow = false q.Transparency = tr or 0 if sh then q.Shape = sh end q.Parent = lu
		table.insert(P.lupa, {q, off}) return q
	end
	lp("Mango", V(0.6, 0.14, 0.14), CF(0, 0, -0.25) * CFrame.Angles(0, rad(90), 0), C3(70, 40, 24), Enum.Material.Wood, Enum.PartType.Cylinder)
	for k = 0, 31 do
		local a = k / 32 * math.pi * 2
		lp("Aro", V(0.085, 0.07, 0.08), CF(0, 0, -0.95) * CF(math.cos(a) * 0.37, 0, math.sin(a) * 0.37) * CFrame.Angles(0, -a, 0), C3(205, 165, 75), Enum.Material.Metal)
	end
	lp("Vidrio", V(0.03, 0.72, 0.72), CF(0, 0, -0.95) * CFrame.Angles(0, 0, rad(90)), C3(200, 230, 255), Enum.Material.Glass, Enum.PartType.Cylinder, 0.55)
	E.focos.Lupa = function() return P._lupaPos or W(3, 1, 3) end
	-- gota de sudor de Nico
	P.gota = Instance.new("Part") P.gota.Name = "Gota" P.gota.Shape = Enum.PartType.Ball P.gota.Size = V(0.14, 0.14, 0.14)
	P.gota.Color = C3(150, 210, 255) P.gota.Material = Enum.Material.Glass P.gota.Transparency = 0.2 P.gota.Anchored = true P.gota.CanCollide = false P.gota.CanQuery = false P.gota.CastShadow = false P.gota.Parent = F
	-- luces de personaje (relleno suave frente a la cara, solo en la parte noir) y brillo de la lupa/porción
	P.caraLuz = {}
	for _, n in ipairs({"Max", "Leo", "Nico"}) do
		local q = Instance.new("Part") q.Name = "LuzCara" .. n q.Size = V(0.2, 0.2, 0.2) q.Transparency = 1 q.Anchored = true q.CanCollide = false q.CanQuery = false q.CastShadow = false q.Parent = F
		local l = Instance.new("PointLight") l.Name = "Luz" l.Range = 7 l.Brightness = 0 l.Shadows = false l.Color = C3(255, 214, 172) l.Parent = q
		P.caraLuz[n] = q
	end
	local lz = Instance.new("PointLight") lz.Name = "LuzLupa" lz.Range = 6 lz.Brightness = 1.8 lz.Color = C3(255, 226, 180) lz.Shadows = false
	lz.Parent = P.lupa[#P.lupa][1]
	local pl = Instance.new("PointLight") pl.Name = "LuzPorcion" pl.Range = 5 pl.Brightness = 0 pl.Color = C3(255, 200, 120) pl.Shadows = false
	pl.Parent = P.porcion.PrimaryPart P.luzPorcion = pl
	E.calibrar()
end

-- ================= calibraciones (todas por medida) =================
local function sentado(R, silla)
	local pie = mira(silla + V(0, 0, -0.42), V(0, 0, -1))
	local tope = O.Y + 0.75 + 0.02
	local fl = piso(silla.X, silla.Z)
	local root0 = pie * CF(0, R.alt, 0)
	local fwd = root0.LookVector
	local best
	for _, inc in ipairs({0, 0.15, 0.3, 0.45, 0.6, 0.8}) do
		local ang = {Waist = vv(-3)}
		for _, lado in ipairs({"Left", "Right"}) do
			local h, k = solPierna(R, root0, ang, lado, fwd + V(0, -0.08, 0), V(0, -1, 0) + fwd * inc)
			ang[lado .. "Hip"] = h ang[lado .. "Knee"] = k
		end
		local c = R.fk(root0, ang)
		local root = root0 + V(0, tope - minY(R, c, {"V_Muslo", "Faldon", "FaldonBorde"}), 0)
		c = R.fk(root, ang)
		local err = minY(R, c, {"V_Pie", "Suela"}) - (fl + 0.01)
		if err >= -0.005 then best = {err = err, k = inc, root = root, ang = ang} break end
		best = best or {err = err, k = inc, root = root, ang = ang}
	end
	-- manos sobre los muslos
	local c = R.fk(best.root, best.ang)
	for _, lado in ipairs({"Left", "Right"}) do
		local mus = c[R.m[lado .. "UpperLeg"]]
		local rod = c[R.m[lado .. "LowerLeg"]]
		local obj = mus.Position:Lerp(rod.Position, 0.35) + V(0, 0.78, 0)
		local r = alcanzar(R, best.root, best.ang, lado, obj, {x0 = -30, x1 = 120})
		for n, q in pairs(r) do best.ang[n] = q end
	end
	best.k = math.floor(best.k * 100)
	return best
end

function E.calibrar()
	local Mx, Lx, Nx = A.Max, A.Leo, A.Nico
	cal.Leo = sentado(Lx, SIL.Leo)
	cal.Nico = sentado(Nx, SIL.Nico)
	local function raiz(R, p, d) return mira(V(p.X, piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
	-- Max en M0: mano en la barbilla
	local rM = raiz(Mx, M0, V(0, 0, 1))
	local c0 = Mx.fk(rM, {})
	local cab = c0[Mx.m.Head]
	cal.BARBILLA = alcanzar(Mx, rM, {}, "Right", (cab * CF(0.42, -1.4, -0.5)).Position)
	-- se inclina sobre la mesa: ambas manos apoyadas (busca paso y cintura)
	do
		local mejor
		for _, dz in ipairs({0.3, 0.5, 0.7}) do for _, wa in ipairs({18, 26, 34}) do
			local r = raiz(Mx, M0 + V(0, 0, dz), V(0, 0, 1))
			local base = {Waist = vv(-wa), Neck = vv(wa * 0.6)}
			local izq, e1 = alcanzar(Mx, r, base, "Left", V(M0.X + 0.95, O.Y + TOPE + 0.52, O.Z - 0.35), {abajo = true, mesa = true})
			local der, e2 = alcanzar(Mx, r, base, "Right", V(M0.X - 0.85, O.Y + TOPE + 0.52, O.Z - 0.5), {abajo = true, mesa = true})
			local e = e1 + e2
			if not mejor or e < mejor.e then mejor = {e = e, dz = dz, ang = suma(suma(base, izq), der), base = base, r = r} end
		end end
		cal.APOYO = mejor
		-- pose intermedia: manos por encima de la mesa antes de apoyarlas
		local izq2 = alcanzar(Mx, mejor.r, mejor.base, "Left", V(M0.X + 0.95, O.Y + TOPE + 1.25, O.Z - 0.6), {mesa = true})
		local der2 = alcanzar(Mx, mejor.r, mejor.base, "Right", V(M0.X - 0.85, O.Y + TOPE + 1.25, O.Z - 0.7), {mesa = true})
		cal.APOYO_ARRIBA = suma(suma(mejor.base, izq2), der2)
		print(string.format("CAL apoyo dz=%.1f err=%.2f", mejor.dz, mejor.e))
	end
	-- interruptor y cabeza de la lámpara
	do
		local LPos = SET.Props.Lampara.Interruptor.Position
		local r = raiz(Mx, M0 + V(0, 0, 0.35), V(0, 0, 1))
		local base = {Waist = vv(-22)}
		local a, e = alcanzar(Mx, r, base, "Right", LPos + V(0, 0.42, -0.05), {abajo = true, mesa = true})
		cal.INTERRUPTOR = suma(base, a)
		cal.INTERRUPTOR_ARRIBA = suma(base, alcanzar(Mx, r, base, "Right", LPos + V(0.1, 1.15, -0.45), {mesa = true}))
		local b, e2 = alcanzar(Mx, r, base, "Right", P.piv + V(0.2, 0.0, -0.5), {mesa = true})
		cal.EMPUJA = suma(base, b)
		print(string.format("CAL interruptor %.2f cabeza %.2f", e, e2))
	end
	-- ventana: cordón con la mano izquierda (alto y bajo)
	do
		local r = raiz(Mx, VW, V(-1, 0, 0))
		local cord = SET.Ventana.Cordon
		local e1, e2
		cal.CORDON_ALTO, e1 = alcanzar(Mx, r, {}, "Left", V(cord.Position.X + 0.05, O.Y + 6.1, cord.Position.Z))
		cal.CORDON_BAJO, e2 = alcanzar(Mx, r, {}, "Left", V(cord.Position.X + 0.05, O.Y + 5.0, cord.Position.Z))
		print(string.format("CAL cordon %.2f %.2f", e1, e2))
	end
	-- sombrero (puerta): mano derecha al ala
	do
		local r = raiz(Mx, D, V(0, 0, 1))
		local c = Mx.fk(r, {Neck = vv(-8)})
		cal.SOMBRERO = alcanzar(Mx, r, {Neck = vv(-8)}, "Right", (c[Mx.m.Head] * CF(0.35, 0.75, -1.2)).Position)
		cal.CHASQUIDO = alcanzar(Mx, r, {}, "Right", (c[Mx.m.Head] * CF(0.9, -0.55, -1.3)).Position)
	end
	-- arrodillado junto a Leo (rodilla derecha al piso, pie izquierdo adelante)
	do
		local pieK = mira(V(K.X, piso(K.X, K.Z), K.Z), V(-1, 0, 0))
		local root = pieK * CF(0, Mx.alt, 0)
		local fwd = root.LookVector
		local fl = piso(K.X, K.Z)
		local ang = {Waist = vv(-6)}
		local h, k = solPierna(Mx, root, ang, "Right", V(0, -1, 0) + fwd * 0.08, -fwd + V(0, -0.05, 0))
		ang.RightHip = h ang.RightKnee = k
		local c = Mx.fk(root, ang)
		root = root + V(0, (fl + 0.03) - minY(Mx, c, {"V_Pierna", "BotaCana", "BotaBorde", "V_Muslo"}), 0)
		-- pierna izquierda: muslo adelante con la inclinación que deja el pie a ras
		local mejor
		for _, sl in ipairs({-0.5, -0.4, -0.3, -0.2, -0.1, 0, 0.1, 0.2, 0.3, 0.4}) do
			local a2 = {} for n, q in pairs(ang) do a2[n] = q end
			local h2, k2 = solPierna(Mx, root, a2, "Left", fwd + V(0, sl, 0), V(0, -1, 0) + fwd * 0.12)
			a2.LeftHip = h2 a2.LeftKnee = k2
			local c2 = Mx.fk(root, a2)
			local yl = 1e9
			for _, p in ipairs(Mx.por["Suela"]) do local cc = c2[p] if cc and (cc.Position - c2[Mx.m.LeftFoot].Position).Magnitude < 0.6 then for _, q in ipairs(esquinas(cc, p.Size)) do yl = math.min(yl, q.Y) end end end
			local e = yl - (fl + 0.01)
			if e >= -0.01 and (not mejor or e < mejor.e) then mejor = {e = e, h = h2, k = k2} end
		end
		if mejor then ang.LeftHip = mejor.h ang.LeftKnee = mejor.k else print("AVISO: pie izquierdo sin apoyo") end
		-- pie derecho (punta) que no atraviese el piso
		local bestA, bA = 0, 1e9
		for a = -80, 80, 5 do
			local a2 = {} for n, q in pairs(ang) do a2[n] = q end a2.RightAnkle = vv(a)
			local c2 = Mx.fk(root, a2)
			local yr = 1e9 for _, p in ipairs(Mx.por["Suela"]) do local cc = c2[p] if cc and (cc.Position - c2[Mx.m.RightFoot].Position).Magnitude < 0.6 then for _, q in ipairs(esquinas(cc, p.Size)) do yr = math.min(yr, q.Y) end end end
			local e = yr - fl
			if e >= 0 and e < bA then bA = e bestA = a end
		end
		ang.RightAnkle = vv(bestA)
		cal.KNEEL = {root = root, ang = ang}
		-- la lupa sobre el zapato derecho de Leo
		local cl = Lx.fk(cal.Leo.root, cal.Leo.ang)
		local zap = cl[Lx.m.RightFoot].Position
		cal.LENTE = zap + V(0.15, 0.85, -0.15)
		cal.MANO_LUPA = cal.LENTE + V(1.0, 0.05, 0)
		local neck = {Neck = vv(-28, -10)}
		cal.LUPA = suma(suma(ang, neck), alcanzar(Mx, root, suma(ang, neck), "Right", cal.MANO_LUPA, {mesa = true}))
		-- silencio: palma izquierda arriba
		cal.SILENCIO = alcanzar(Mx, root, ang, "Left", (root * CF(-1.45, 1.9, -0.35)).Position)
		print(string.format("CAL kneel rootY=%.2f lh=%d lk=%d rh=%d rk=%d ra=%d", root.Position.Y - O.Y, ang.LeftHip.X, ang.LeftKnee.X, ang.RightHip.X, ang.RightKnee.X, bestA))
	end
	-- deducción: señala a Leo desde PP
	do
		local r = raiz(Mx, PP, V(0, 0, 1))
		local c = Mx.fk(r, {})
		local hom = c[Mx.m.RightUpperArm].Position + V(0, 0.4, 0)
		local leoCab = Lx.fk(cal.Leo.root, cal.Leo.ang)[Lx.m.Head].Position
		cal.SENALA = alcanzar(Mx, r, {}, "Right", hom + (leoCab - hom).Unit * 2.4)
		-- agarrar la porción en la mesa (paso al frente + cintura)
		local mejor
		for _, dz in ipairs({0.4, 0.6, 0.8}) do for _, wa in ipairs({20, 30, 40}) do
			local r2 = raiz(Mx, PP + V(0, 0, dz), V(0, 0, 1))
			local base = {Waist = vv(-wa), Neck = vv(wa * 0.5)}
			local a, e = alcanzar(Mx, r2, base, "Right", LP + V(0, 0.6, -0.15), {abajo = true, mesa = true})
			if not mejor or e < mejor.e then mejor = {e = e, dz = dz, ang = suma(base, a), base = base, r = r2} end
		end end
		cal.AGARRA = mejor
		cal.AGARRA_ARRIBA = suma(mejor.base, alcanzar(Mx, mejor.r, mejor.base, "Right", LP + V(0, 1.3, -0.35), {mesa = true}))
		-- a la boca
		local r3 = raiz(Mx, PP, V(0, 0, 1))
		local c3 = Mx.fk(r3, {})
		cal.BOCA = alcanzar(Mx, r3, {}, "Right", (c3[Mx.m.Head] * CF(-0.15, -0.45, -1.35)).Position)
		print(string.format("CAL agarra dz=%.1f err=%.2f", mejor.dz, mejor.e))
	end
	-- Leo: palma a la cara; Nico: secarse la frente; Nico levanta el dedo
	do
		local cl = Lx.fk(cal.Leo.root, cal.Leo.ang)
		cal.FACEPALM = alcanzar(Lx, cal.Leo.root, cal.Leo.ang, "Right", (cl[Lx.m.Head] * CF(0, 0.05, -1.05)).Position)
		local cn = Nx.fk(cal.Nico.root, cal.Nico.ang)
		cal.FRENTE = alcanzar(Nx, cal.Nico.root, cal.Nico.ang, "Left", (cn[Nx.m.Head] * CF(0.1, 0.45, -1.0)).Position)
		cal.DEDO = alcanzar(Nx, cal.Nico.root, cal.Nico.ang, "Right", (cn[Nx.m.Head] * CF(0.9, 1.4, -0.6)).Position)
		cal.MANOS_ARRIBA_L = alcanzar(Lx, cal.Leo.root, cal.Leo.ang, "Left", (cl[Lx.m.Head] * CF(-0.85, 1.25, -0.45)).Position)
		cal.MANOS_ARRIBA_R = alcanzar(Lx, cal.Leo.root, cal.Leo.ang, "Right", (cl[Lx.m.Head] * CF(0.85, 1.25, -0.45)).Position)
		-- de pie al inicio
		local rl = raiz(Lx, LS, V(-1, 0, -0.15))
		local cl2 = Lx.fk(rl, {})
		cal.LEO_GRITA = suma(alcanzar(Lx, rl, {}, "Left", (cl2[Lx.m.Head] * CF(-1.15, 1.5, -0.35)).Position), alcanzar(Lx, rl, {}, "Right", (cl2[Lx.m.Head] * CF(1.15, 1.5, -0.35)).Position))
		local rn = raiz(Nx, NS, V(-0.8, 0, -0.6))
		local cn2 = Nx.fk(rn, {})
		cal.NICO_NERVIOS = suma(alcanzar(Nx, rn, {}, "Left", (cn2[Nx.m.Head] * CF(-0.3, -1.45, -0.85)).Position), alcanzar(Nx, rn, {}, "Right", (cn2[Nx.m.Head] * CF(0.3, -1.45, -0.85)).Position))
	end
	print(string.format("CAL sentado Leo inc=%d err=%.2f Nico inc=%d err=%.2f", cal.Leo.k, cal.Leo.err, cal.Nico.k, cal.Nico.err))
end

-- ================= MAX =================
local CAMINO_K = {W(6.6, 0, 6.1), W(5.4, 0, 5.1)}
local CAMINO_D = {W(5.4, 0, 5.1), W(6.2, 0, 5.7), W(6.3, 0, 4.0), W(6.3, 0, -3.0), W(0.35, 0, -3.0)}
local function recorrido(pts, k)
	local L, seg = 0, {}
	for i = 1, #pts - 1 do local d = (pts[i + 1] - pts[i]).Magnitude seg[i] = d L = L + d end
	local x = k * L
	for i = 1, #pts - 1 do
		if x <= seg[i] or i == #pts - 1 then local f = math.clamp(x / seg[i], 0, 1) return pts[i]:Lerp(pts[i + 1], f), (pts[i + 1] - pts[i]) end
		x = x - seg[i]
	end
end
local function raizDe(R, p, d) return mira(V(p.X, piso(p.X, p.Z), p.Z), d) * CF(0, R.alt, 0) end
-- giro de la acusación (cámara lenta 34.95..36.4)
local TS, TL = 34.95, 36.4
local function lenta(t) if t < TS then return t elseif t < TL then return TS + (t - TS) * 0.3 end return t - (TL - TS) * 0.7 end
E.lenta = lenta

local function fMax(t)
	local ang = respirar(t, 0)
	local root
	local extra = {}
	if t < 4.6 then
		-- puerta: se acomoda la fedora y habla
		root = raizDe(A.Max, D, V(0, 0, 1))
		local k = ven(t, 2.3, 2.6, 3.0, 3.4)
		ang = hacia(ang, cal.SOMBRERO, k)
		ang = suma(ang, {Neck = vv(-8 * k)})
		if t >= 4.2 then ang = hacia(ang, cal.CHASQUIDO, u(t, 4.2, 4.5)) end
	elseif t < 5.1 then
		root = raizDe(A.Max, D, V(0, 0, 1))
		ang = hacia(ang, cal.CHASQUIDO, 1)
		local s = t - 4.72 -- chasquido: la mano salta y vuelve
		if s > 0 and s < 0.2 then ang = suma(ang, {RightElbow = vv(-18 * math.sin(math.pi * s / 0.2)), RightWrist = vv(-25 * math.sin(math.pi * s / 0.2))}) end
	elseif t < 6.0 then
		-- ventana: tira del cordón
		root = raizDe(A.Max, VW, V(-1, 0, 0))
		local k = u(t, 5.2, 5.75)
		ang = hacia(ang, mezclar(cal.CORDON_ALTO, cal.CORDON_BAJO, k), 1)
		ang = suma(ang, {Neck = vv(10)})
	elseif t < 6.95 then
		-- enciende la lámpara y la gira hacia las sillas
		root = raizDe(A.Max, M0 + V(0, 0, 0.35 * ven(t, 6.0, 6.15, 6.75, 6.95)), V(0, 0, 1))
		ang = hacia(ang, cal.INTERRUPTOR_ARRIBA, ven(t, 6.0, 6.18, 6.45, 6.58))
		ang = hacia(ang, cal.INTERRUPTOR, ven(t, 6.16, 6.3, 6.38, 6.5))
		ang = hacia(ang, cal.EMPUJA, ven(t, 6.56, 6.7, 6.8, 6.95))
	elseif t < 13.3 then
		root = raizDe(A.Max, M0, V(0, 0, 1))
		-- empuja la lámpara hacia Nico (8.75-9.3)
		if t >= 8.6 and t < 9.45 then
			root = raizDe(A.Max, M0 + V(0, 0, 0.35 * ven(t, 8.6, 8.75, 9.25, 9.45)), V(0, 0, 1))
			ang = hacia(ang, cal.EMPUJA, ven(t, 8.6, 8.8, 9.2, 9.45))
		else
			-- mano en la barbilla mientras pregunta
			ang = hacia(ang, cal.BARBILLA, ven(t, 9.4, 9.7, 12.9, 13.3))
			ang = suma(ang, {Neck = vv(-4, -12 * u(t, 9.3, 9.6))})
		end
	elseif t < 16.55 then
		-- se inclina sobre la mesa
		local k = ven(t, 13.3, 13.75, 16.2, 16.55)
		local ap = cal.APOYO
		root = raizDe(A.Max, M0 + V(0, 0, ap.dz * k), V(0, 0, 1))
		ang = hacia(ang, cal.APOYO_ARRIBA, ven(t, 13.3, 13.55, 16.25, 16.55))
		ang = hacia(ang, ap.ang, ven(t, 13.5, 13.75, 16.15, 16.35))
		ang = suma(ang, {Neck = vv(0, -14 * k)})
	elseif t < 17.75 then
		-- fuera de cuadro (elipsis): aparece junto a Leo y da los últimos pasos
		local k = u(t, 17.3, 17.75)
		local p, d = recorrido(CAMINO_K, k)
		root = raizDe(A.Max, p, d) + V(0, 0.06 * math.abs(math.sin((t - 17.3) * 9)), 0)
		ang = suma(ang, caminar((t - 17.3) * 9, 0.8 * (1 - u(t, 17.55, 17.75))))
	elseif t < 28.4 then
		-- se arrodilla, lupa, silencio
		local kn = cal.KNEEL
		local k = u(t, 17.75, 18.35)
		local de = raizDe(A.Max, K, V(-1, 0, 0))
		if t >= 27.95 then k = 1 - u(t, 27.95, 28.5) end
		root = de:Lerp(kn.root, k)
		local pose = mezclar({}, kn.ang, k)
		-- lupa (sale de la gabardina 18.0-18.5)
		local kl = u(t, 18.2, 18.65) * (1 - u(t, 24.5, 24.9))
		pose = mezclar(pose, cal.LUPA, kl * k)
		if t >= 20.1 and t < 21.2 then pose = suma(pose, {Neck = vv(4 * math.sin((t - 20.1) * 9))}) end -- olfatea
		-- mira hacia arriba a Leo (22.3-24.6)
		if t >= 21.25 then pose = suma(pose, {Neck = vv(26 * ven(t, 21.25, 21.5, 24.4, 24.7), 12 * ven(t, 21.25, 21.5, 24.4, 24.7))}) end
		-- silencio en la sala (palma izquierda)
		pose = hacia(pose, cal.SILENCIO, ven(t, 26.8, 27.0, 27.9, 28.2))
		ang = suma(ang, pose)
		extra.lupa = t >= 18.2 and t < 28.0
	elseif t < 33.3 then
		-- se levanta y camina pensando (mano en la barbilla)
		local k = u(t, 28.5, 33.3)
		local p, d = recorrido(CAMINO_D, k)
		d = dlerp(V(-1, 0, 0), d, u(t, 28.5, 28.85))
		root = raizDe(A.Max, p, d) + V(0, 0.05 * math.abs(math.sin((t - 28.5) * 7)), 0)
		ang = suma(ang, caminar((t - 28.5) * 7, 0.6 * (1 - u(t, 33.0, 33.3))))
		ang = hacia(ang, cal.BARBILLA, u(t, 28.6, 29.0))
		ang = suma(ang, {Neck = vv(-6 + 4 * math.sin(t * 1.3), 10 * math.sin(t * 0.8))})
	else
		local s = lenta(t)
		-- 33.3-33.6 gira hacia la cámara (de espaldas a los sospechosos)
		local yaw
		if s < 34.45 then
			yaw = 90 - 90 * u(s, 33.3, 33.6) -- de -x a -z (de frente a la cámara)
			ang = hacia(ang, cal.BARBILLA, 1 - u(s, 34.3, 34.5))
			ang = suma(ang, {Neck = vv(-10 * u(s, 33.7, 34.3))})
		elseif s < 34.7 then -- anticipación: se encoge y gira un poco al lado contrario
			local k = u(s, 34.45, 34.7)
			yaw = -18 * k
			ang = suma(ang, {Waist = vv(-6 * k, 15 * k), Neck = vv(-10, -25 * k), LeftKnee = vv(-10 * k), RightKnee = vv(-10 * k), LeftHip = vv(6 * k), RightHip = vv(6 * k)})
		else -- giro de 198° con sobrepaso y asentado
			local k = sal((s - 34.7) / 0.2)
			local ov = 14 * math.sin(math.clamp((s - 34.9) / 0.45, 0, 1) * math.pi) * (1 - u(s, 34.9, 35.6))
			yaw = -18 + 198 * k + ov
			ang = hacia(ang, cal.SENALA, u(s, 34.72, 34.92) * (1 - u(t, 37.0, 37.7)))
			ang = suma(ang, {Neck = vv(-4)})
			-- después de la caída: mira la porción, ojo tiembla, la agarra, la muerde, mira a cámara
			if t >= 36.5 then ang = suma(ang, {Neck = vv(-22 * ven(t, 36.6, 36.9, 38.5, 38.8))}) end
			if t >= 38.7 then
				local ag = cal.AGARRA
				local k2 = ven(t, 38.7, 39.35, 39.6, 40.0)
				ang = hacia(ang, cal.AGARRA_ARRIBA, ven(t, 38.7, 39.1, 39.55, 39.9))
				ang = hacia(ang, ag.ang, ven(t, 39.05, 39.35, 39.5, 39.7))
				extra.dz = ag.dz * k2
				ang = hacia(ang, cal.BOCA, u(t, 39.6, 40.15) * (1 - u(t, 40.6, 41.0) * 0.6))
				if t >= 40.3 and t < 40.9 then ang = suma(ang, {Neck = vv(3 * math.sin((t - 40.3) * 30))}) end -- mastica
				if t >= 40.7 then ang = suma(ang, {Neck = vv(4, -28 * u(t, 40.7, 41.0))}) end -- a cámara
				if t >= 43.6 then ang = suma(ang, {Neck = vv(0, 28 * u(t, 43.6, 44.0))}) end
			end
		end
		local p = PP + V(0, 0, extra.dz or 0)
		local d = CFrame.Angles(0, rad(yaw), 0).LookVector
		root = raizDe(A.Max, p, d)
		extra.giro = s
	end
	return root, ang, extra
end

-- ================= LEO =================
local function fLeo(t)
	local ang = respirar(t, 1.3)
	local root
	if t < 4.8 then
		root = raizDe(A.Leo, LS, V(-1, 0, -0.15))
		local k = ven(t, 0.35, 0.55, 1.9, 2.3)
		ang = hacia(ang, cal.LEO_GRITA, k)
		ang = suma(ang, {Waist = vv(-6 * k), Neck = vv(10 * k + 3 * math.sin(t * 22) * k)})
		if t >= 2.3 then ang = suma(ang, {Neck = vv(0, -30 * u(t, 2.3, 2.6))}) end -- mira hacia la puerta
		return root, ang
	end
	local c = cal.Leo
	root = c.root
	ang = suma(ang, c.ang)
	-- se miran con Nico (7.2-8.3)
	ang = suma(ang, {Neck = vv(0, 28 * ven(t, 7.2, 7.45, 8.0, 8.3))})
	-- mira hacia abajo a Max con la lupa
	ang = suma(ang, {Neck = vv(-22 * ven(t, 18.2, 18.6, 21.1, 21.3), -24 * ven(t, 18.2, 18.6, 24.6, 25.0))})
	-- ¡Son nuevos! manos arriba
	local kb = ven(t, 21.3, 21.45, 22.0, 22.3)
	ang = hacia(ang, suma(cal.MANOS_ARRIBA_L, cal.MANOS_ARRIBA_R), kb)
	-- acusado: se echa atrás (en cámara lenta)
	local s = lenta(t)
	local kj = ven(s, 34.85, 35.05, 35.6, 36.2)
	ang = suma(ang, {Waist = vv(2 * kj), Neck = vv(14 * kj)})
	-- mira a Max con sospecha
	ang = suma(ang, {Neck = vv(0, 12 * ven(t, 36.6, 37.0, 42.2, 42.4))})
	-- palma a la cara
	local kf = u(t, 42.45, 42.75)
	ang = hacia(ang, cal.FACEPALM, kf)
	if t >= 42.45 then ang = suma(ang, {Neck = vv(-10 * kf), LeftShoulder = vv(0)}) end
	return root, ang
end

-- ================= NICO =================
local function fNico(t)
	local ang = respirar(t, 2.2)
	if t < 4.8 then
		local root = raizDe(A.Nico, NS, V(-0.8, 0, -0.6))
		ang = hacia(ang, cal.NICO_NERVIOS, 1)
		ang = suma(ang, {Neck = vv(0, 18 * ven(t, 0.4, 0.7, 2.0, 2.4))})
		if t >= 2.3 then ang = suma(ang, {Neck = vv(0, -35 * u(t, 2.3, 2.6))}) end
		ang = suma(ang, {Waist = vv(2 * math.sin(t * 17))}) -- tiembla
		return root, ang
	end
	local c = cal.Nico
	local root = c.root
	ang = suma(ang, c.ang)
	ang = suma(ang, {Neck = vv(0, -28 * ven(t, 7.2, 7.45, 8.0, 8.3))})
	-- se encoge ante la lámpara
	ang = suma(ang, {Neck = vv(-10 * ven(t, 9.0, 9.3, 13.2, 13.6), 6 * ven(t, 9.0, 9.3, 13.2, 13.6))})
	-- traga saliva
	if t >= 16.75 and t < 17.25 then ang = suma(ang, {Neck = vv(-7 * math.sin(math.pi * (t - 16.75) / 0.5))}) end
	-- mira la mancha y levanta el dedo
	ang = suma(ang, {Neck = vv(-14 * ven(t, 24.6, 24.9, 27.9, 28.3), -20 * ven(t, 24.6, 24.9, 27.9, 28.3))})
	ang = hacia(ang, cal.DEDO, ven(t, 25.3, 25.55, 27.75, 28.1))
	-- tiembla todo el interrogatorio
	if t > 8.6 and t < 36.4 then ang = suma(ang, {Waist = vv(0.8 * math.sin(t * 19))}) end
	-- sobresalto en la acusación
	local s = lenta(t)
	ang = suma(ang, {Neck = vv(8 * ven(s, 34.85, 35.0, 35.5, 36.0))})
	-- se seca la frente aliviado
	local kf = ven(t, 42.55, 42.85, 43.7, 44.0)
	ang = hacia(ang, suma(cal.FRENTE, {LeftShoulder = vv(0, 0, 8 * math.sin((t - 42.85) * 9))}), kf)
	return root, ang
end

-- ================= ropa con inercia (gabardina y bufanda) =================
local function aleteo(s)
	-- golpe al girar (34.7) y oscilación amortiguada
	if s < 34.72 then return 0 end
	local x = s - 34.72
	return math.exp(-x * 3.2) * math.sin(x * 13 + 0.3) * 1.0 + (x < 0.25 and x / 0.25 or 0) * 0.15 * math.exp(-x * 2)
end
local function ropa(cfs, s)
	local Mx = A.Max
	local a = aleteo(s)
	local abre = 0
	if s >= 34.72 then abre = math.clamp(math.sin(math.clamp((s - 34.72) / 0.35, 0, 1) * math.pi * 0.5), 0, 1) * math.exp(-math.max(0, s - 35.1) * 2.5) end
	for _, p in ipairs(Mx.por["Faldon"] or {}) do
		local c = cfs[p] if c then
			local lado = (c:ToObjectSpace(cfs[Mx.root]).Position.X > 0) and -1 or 1
			local th = rad(10 + 30 * math.abs(a)) * lado * math.min(1, math.abs(a) * 3)
			cfs[p] = c * CF(0, p.Size.Y / 2, 0) * CFrame.Angles(rad(-12 * a), 0, th) * CF(0, -p.Size.Y / 2, 0)
		end
	end
	for _, p in ipairs(Mx.por["FaldonBorde"] or {}) do
		local c = cfs[p] if c then
			local lado = (c:ToObjectSpace(cfs[Mx.root]).Position.X > 0) and -1 or 1
			local th = rad(10 + 30 * math.abs(a)) * lado * math.min(1, math.abs(a) * 3)
			local h = 0.9 / 2 + 0.47
			cfs[p] = c * CF(0, h, 0) * CFrame.Angles(rad(-12 * a), 0, th) * CF(0, -h, 0)
		end
	end
	-- solapa derecha se abre (deja salir la porción)
	for _, nm in ipairs({"SolapaD", "SolapaI"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] if c then
				local sg = (nm == "SolapaD") and 1 or -1
				local ang = rad(75 * abre * ((nm == "SolapaD") and 1 or 0.45))
				cfs[p] = c * CF(sg * p.Size.X / 2, 0, 0) * CFrame.Angles(0, -sg * ang, 0) * CF(-sg * p.Size.X / 2, 0, 0)
			end
		end
	end
	-- punta de la bufanda: sigue el movimiento con retraso
	for _, nm in ipairs({"BufandaPunta", "Mancha", "ManchaGota", "ManchaGota2", "Fleco0", "Fleco1", "Fleco2", "Fleco3"}) do
		for _, p in ipairs(Mx.por[nm] or {}) do
			local c = cfs[p] local b = Mx.por["BufandaPunta"][1]
			if c and cfs[b] and (c.Position - cfs[b].Position).Magnitude < 1.2 then
				local piv = cfs[b] * CF(0, b.Size.Y / 2, 0)
				local rot = CFrame.Angles(rad(-35 * math.abs(a)), 0, rad(25 * a))
				cfs[p] = piv * rot * piv:ToObjectSpace(c)
			end
		end
	end
end

-- ================= iluminación =================
local L = game:GetService("Lighting")
local cc
function E.luz(t)
	if not cc then
		cc = L:FindFirstChild("CC_Detective") or Instance.new("ColorCorrectionEffect")
		cc.Name = "CC_Detective" cc.Parent = L
		for _, x in ipairs(L:GetChildren()) do if x:IsA("ColorCorrectionEffect") and x ~= cc then x.Enabled = false end end
		E._bloom = L:FindFirstChildOfClass("BloomEffect")
		E._atm = L:FindFirstChildOfClass("Atmosphere")
		E._sun = L:FindFirstChildOfClass("SunRaysEffect")
	end
	local noir = (t >= 4.8 and t < TL)
	local LU = SET.Luces
	if noir then
		L.ClockTime = 0 L.Brightness = 0.3 L.Ambient = C3(20, 20, 30) L.OutdoorAmbient = C3(18, 20, 32)
		L.ExposureCompensation = 0.2 L.EnvironmentDiffuseScale = 0.05 L.EnvironmentSpecularScale = 0.2
		cc.Saturation = -0.5 cc.Contrast = 0.32 cc.Brightness = 0.02 cc.TintColor = C3(226, 232, 255)
		if E._bloom then E._bloom.Intensity = 0.8 E._bloom.Threshold = 1.4 E._bloom.Size = 30 end
		if E._atm then E._atm.Density = 0.05 E._atm.Haze = 0 E._atm.Glare = 0 end
		if E._sun then E._sun.Enabled = false end
		LU.FocoColgante.Luz.Enabled = false LU.FocoColgante.Color = C3(80, 76, 70)
		LU.LamparaPasillo.Luz.Enabled = false LU.LamparaPasillo.Color = C3(90, 86, 80)
		LU.LuzBajoGabinete.Luz.Enabled = false LU.LuzBajoGabinete.Color = C3(70, 70, 70)
		LU.Pantalla.Luz.Enabled = false
		local v = LU.LuzVentana.Luz v.Color = C3(170, 192, 255) v.Brightness = 14 * u(t, 5.15, 5.6) + 4 v.Angle = 34
		LU.LuzContra.Luz.Enabled = false
		SET.Exterior.FondoCielo.Color = C3(30, 40, 78) SET.Exterior.FondoCielo.Material = Enum.Material.Neon
		for _, b in ipairs(SET.Exterior:GetChildren()) do if b.Name == "EdificioLejano" then b.Color = C3(18, 20, 30) end end
		-- lámpara de escritorio (clic a las 6.35, zumbido: leve parpadeo inicial)
		local on = t >= 6.35
		local fl = (t >= 6.35 and t < 6.55) and (0.6 + 0.4 * math.sin(t * 90)) or 1
		P.luzLamp.Enabled = on P.resplandor.Enabled = on
		P.luzLamp.Brightness = 5 * fl P.resplandor.Brightness = 1.0 * fl P.luzLamp.Angle = 55 P.luzLamp.Range = 16
		P.foco.Color = on and C3(255, 236, 190) or C3(90, 86, 76)
		P.foco.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
	else
		L.ClockTime = 14.2 L.Brightness = 2.2 L.Ambient = C3(104, 96, 88) L.OutdoorAmbient = C3(128, 128, 136)
		L.ExposureCompensation = 0.15 L.EnvironmentDiffuseScale = 0.6 L.EnvironmentSpecularScale = 0.6
		cc.Saturation = 0.18 cc.Contrast = 0.12 cc.Brightness = 0.02 cc.TintColor = C3(255, 248, 238)
		if E._bloom then E._bloom.Intensity = 0.45 E._bloom.Threshold = 1.8 E._bloom.Size = 24 end
		if E._atm then E._atm.Density = 0.1 E._atm.Haze = 0.2 E._atm.Glare = 0 end
		LU.FocoColgante.Luz.Enabled = true LU.FocoColgante.Color = C3(255, 240, 210)
		LU.LamparaPasillo.Luz.Enabled = true LU.LamparaPasillo.Color = C3(255, 236, 200)
		LU.LamparaPasillo.Luz.Brightness = (t < 4.8) and 9 or 3
		LU.LuzContra.Luz.Enabled = (t >= 2.3 and t < 4.8)
		if t >= 2.3 and t < 4.8 then L.ExposureCompensation = -1.1 L.Ambient = C3(40, 36, 34) L.OutdoorAmbient = C3(60, 60, 66) LU.FocoColgante.Luz.Enabled = false LU.Pantalla.Luz.Enabled = false end
		LU.LuzBajoGabinete.Luz.Enabled = true LU.LuzBajoGabinete.Color = C3(255, 240, 210)
		LU.Pantalla.Luz.Enabled = true
		local v = LU.LuzVentana.Luz v.Color = C3(255, 236, 200) v.Brightness = 3 v.Angle = 30
		SET.Exterior.FondoCielo.Color = C3(150, 190, 230) SET.Exterior.FondoCielo.Material = Enum.Material.SmoothPlastic
		for _, b in ipairs(SET.Exterior:GetChildren()) do if b.Name == "EdificioLejano" then b.Color = C3(120, 130, 150) end end
		local on = t >= TL -- después del giro la lámpara sigue prendida, pero la sala está iluminada
		P.luzLamp.Enabled = on P.resplandor.Enabled = on P.luzLamp.Brightness = 2 P.resplandor.Brightness = 0.4
		P.foco.Color = on and C3(255, 236, 190) or C3(90, 86, 76)
		P.foco.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
	end
end

-- ================= apoyo de pies =================
local function apoyar(R, root, ang)
	local c = R.fk(root, ang)
	local sube = 0
	for _, n in ipairs({"Suela", "V_Pie", "LeftFoot", "RightFoot"}) do
		for _, p in ipairs(R.por[n] or {}) do
			local cc = c[p]
			if cc then
				local fl = piso(cc.Position.X, cc.Position.Z) + 0.005
				for _, q in ipairs(esquinas(cc, p.Size)) do if fl - q.Y > sube then sube = fl - q.Y end end
			end
		end
	end
	if sube > 0 then root = root + V(0, sube, 0) c = R.fk(root, ang) end
	return c
end

-- ================= aplicar =================
function E.aplicar(t)
	local Mx = A.Max
	-- MAX
	local rM, aM, ex = fMax(t)
	local cfsM = apoyar(Mx, rM, aM)
	ropa(cfsM, ex.giro or 0)
	Mx.poner(cfsM)
	local asomo = Mx.m:FindFirstChild("Asomo")
	if asomo then asomo.LocalTransparencyModifier = (t >= 34.93) and 1 or 0 end
	-- LEO y NICO
	local rL, aL = fLeo(t)
	local cfsL = (t < 4.8) and apoyar(A.Leo, rL, aL) or A.Leo.fk(rL, aL) A.Leo.poner(cfsL)
	local rN, aN = fNico(t)
	local cfsN = (t < 4.8) and apoyar(A.Nico, rN, aN) or A.Nico.fk(rN, aN) A.Nico.poner(cfsN)
	-- PERSIANA: arriba (día) -> baja e inclina (5.2-5.75) -> sube de golpe con la luz (36.4)
	local baja = u(t, 5.2, 5.75) * (t < TL and 1 or 0)
	local inc = rad(-38 * u(t, 5.55, 5.8)) * (t < TL and 1 or 0)
	for i, s in ipairs(P.tablillas) do
		local y0 = s:GetAttribute("Y0")
		local arriba = O.Y + 7.45 - (i - 1) * 0.028
		local y = arriba + (y0 - arriba) * baja
		s.CFrame = CF(s.Position.X, y, s.Position.Z) * CFrame.Angles(0, 0, inc)
	end
	local yb = O.Y + 7.42 + ((O.Y + 3.52) - (O.Y + 7.42)) * baja
	P.barra.CFrame = CF(P.barra.Position.X, yb, P.barra.Position.Z)
	-- LÁMPARA: apunta a la mesa, luego a las sillas (6.55-6.9), luego a Nico (8.8-9.3)
	local obj
	local sillas = W(0, 3.2, 5.4)
	local nico = W(-2.1, 3.7, 5.4)
	if t < 6.55 then obj = W(-0.4, TOPE, 1.4)
	elseif t < 8.8 then obj = W(-0.4, TOPE, 1.4):Lerp(sillas, u(t, 6.55, 6.9))
	elseif t < 17.6 then obj = sillas:Lerp(nico, u(t, 8.8, 9.3) * (1 - u(t, 17.2, 17.6)))
	else obj = sillas end
	local hcf = CFrame.lookAt(P.piv, obj) * CFrame.Angles(0, rad(90), 0)
	P.cab.CFrame = hcf * CF(0.12, 0, 0)
	P.foco.CFrame = hcf * CF(0.48, 0, 0)
	-- LUPA
	local lupaVis = ex.lupa
	if lupaVis then
		local h = cfsM[Mx.m.RightHand].Position
		local haciaLente = plano(cal.LENTE - h)
		if haciaLente.Magnitude < 0.2 then haciaLente = cfsM[Mx.root].LookVector end
		local base = CFrame.lookAt(h, h + haciaLente.Unit)
		for _, x in ipairs(P.lupa) do x[1].CFrame = base * x[2] end
		P._lupaPos = (base * CF(0, 0, -0.95)).Position
	else for _, x in ipairs(P.lupa) do x[1].CFrame = FUERA end end
	-- PORCIÓN: bolsillo -> vuelo en cámara lenta -> mesa -> mano -> mordida
	local pcf
	local porVis = t >= 34.93
	if porVis then
		local fin = CF(LP + V(0, 0.065, 0)) * CFrame.Angles(0, rad(25), 0)
		if t < TL then
			local k = math.clamp((t - 34.93) / (TL - 34.93), 0, 1)
			if not E._salida then E._salida = (cfsM[Mx.m.UpperTorso] * CF(0.55, -0.3, -0.75)).Position end
			local p0 = E._salida
			local pos = p0:Lerp(fin.Position, k) + V(0, 1.25 * math.sin(math.pi * k), 0)
			pcf = CF(pos) * CFrame.Angles(k * 7.5, k * 4.5, k * 2.1) * (fin - fin.Position):Lerp(CF(), 1 - k)
		elseif t < 39.45 then
			local rebote = (t < TL + 0.2) and 0.06 * math.sin(math.pi * (t - TL) / 0.2) or 0
			pcf = fin + V(0, rebote, 0)
		else
			local h = cfsM[Mx.m.RightHand].Position + V(0, 0.33, 0)
			local cab = cfsM[Mx.m.Head]
			local boca = (cab * CF(0, -0.35, -0.7)).Position
			local k = u(t, 39.45, 39.9)
			local mano = CFrame.lookAt(h, boca) * CF(0, 0, -0.25)
			pcf = fin:Lerp(mano, k)
		end
	else E._salida = nil end
	if pcf then
		P._porPos = pcf.Position
		local mordida = t >= 40.25
		for q, r in pairs(P.porRel) do
			if mordida and (q.Name == "Punta" or q.Name == "PepPunta") then q.CFrame = FUERA else q.CFrame = pcf * P.porCentro * r end
		end
	else for q in pairs(P.porRel) do q.CFrame = FUERA end P._porPos = nil end
	-- LUCES DE PERSONAJE
	local noir = (t >= 4.8 and t < TL)
	for n, q in pairs(P.caraLuz) do
		local cfs = (n == "Max") and cfsM or ((n == "Leo") and cfsL or cfsN)
		local cab = cfs[A[n].m.Head]
		q.CFrame = cab * CF(0.4, -0.35, -2.3)
		q.Luz.Range = 9 q.Luz.Brightness = noir and ((n == "Max") and ((t >= 33.4) and 1.3 or 1.5) or 0.35) or 0
	end
	if P.luzPorcion then P.luzPorcion.Brightness = (t >= 34.93 and t < TL) and 1.5 or 0 P.luzPorcion.Range = 5 end
	-- GOTA DE SUDOR de Nico (11.9-12.9 y 16.6-17.4)
	local gv = false
	for _, g in ipairs({{11.9, 12.9}, {16.55, 17.4}, {25.3, 26.2}}) do
		if t >= g[1] and t < g[2] then
			local k = (t - g[1]) / (g[2] - g[1])
			local cab = cfsN[A.Nico.m.Head]
			P.gota.CFrame = cab * CF(0.72, 0.45 - 0.6 * k * k, -0.25)
			P.gota.Size = V(0.12, 0.16 + 0.04 * k, 0.12)
			gv = true
		end
	end
	if not gv then P.gota.CFrame = FUERA end
	return cfsM, cfsL, cfsN
end

-- ================= caras por tiempo real =================
E.caras = {
	{0, "Leo", "decidido"}, {0, "Nico", "preocupado"}, {0, "Max", "decidido"}, {2.3, "Leo", "sorpresa"}, {2.3, "Nico", "sorpresa"},
	{2.75, "Max", "sospecha"}, {4.6, "Max", "decidido"}, {6.9, "Leo", "normal"}, {6.9, "Nico", "preocupado"},
	{9.4, "Max", "sospecha"}, {9.6, "Nico", "miedo"}, {13.3, "Max", "decidido"}, {16.5, "Max", "sospecha"},
	{18.5, "Leo", "sospecha"}, {21.3, "Leo", "decidido"}, {22.3, "Max", "sospecha"}, {22.4, "Leo", "preocupado"},
	{24.6, "Nico", "sorpresa"}, {25.3, "Nico", "preocupado"}, {26.85, "Max", "decidido"}, {28.4, "Max", "sospecha"},
	{33.6, "Max", "decidido"}, {34.95, "Leo", "sorpresa"}, {34.95, "Nico", "miedo"},
	{36.5, "Max", "sorpresa"}, {36.7, "Leo", "sospecha"}, {36.7, "Nico", "sorpresa"}, {37.6, "Max", "preocupado"},
	{38.7, "Max", "normal"}, {40.3, "Max", "feliz"}, {40.9, "Max", "decidido"}, {42.45, "Leo", "preocupado"}, {42.6, "Nico", "feliz"},
	{43.9, "Max", "feliz"},
}
local function R_(m) local p = m:FindFirstChild("CaraPlano") return p and p.Cara.R end
function E.ponerCaras(t)
	local ult = {}
	for _, c in ipairs(E.caras) do if t >= c[1] then ult[c[2]] = c[3] end end
	for n, e in pairs(ult) do if A[n] and A[n]._cara ~= e then A[n]._cara = e pcall(Caras.poner, A[n].m, e) end end
	-- boca con la voz (sincronía labial) + ojo que tiembla
	for n, a in pairs(A) do
		local R = R_(a.m)
		if R then
			local k, habla = boca(n, t)
			if n == "Max" and t >= 40.3 and t < 40.9 then k = 0.25 + 0.25 * math.sin((t - 40.3) * 30) habla = true end -- mastica
			if habla then
				R.Boca.Tapa.Visible = k < 0.15
				R.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k)
				R.Boca.Rotation = 0
				a._hablo = true
			elseif a._hablo then a._hablo = false pcall(Caras.poner, a.m, a._cara or "normal") end
			if n == "Max" and t >= 37.6 and t < 38.6 then
				local tw = (math.sin(t * 47) > 0.3) and 0.1 or 0.26
				R.OjoD.Size = UDim2.fromScale(0.12, tw) R.CejaD.Rotation = (tw < 0.2) and 18 or -6
			end
		end
	end
end
function E.parpadear(t)
	for n, a in pairs(A) do
		local off = (n == "Leo") and 0.9 or ((n == "Nico") and 1.7 or 0)
		local on = ((t + off) % 2.7) < 0.12
		if n == "Nico" and t > 8.6 and t < 36.4 then on = ((t + off) % 1.1) < 0.1 end -- parpadea nervioso
		if a._parp ~= on then a._parp = on pcall(Caras.parpadear, a.m, on) end
	end
end

-- ================= revisión de choques (modo edición) =================
local CUERPO_N = {Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 1, RightLowerArm = 1, LeftHand = 1, RightHand = 1, LeftUpperLeg = 1, RightUpperLeg = 1, LeftLowerLeg = 1, RightLowerLeg = 1, LeftFoot = 1, RightFoot = 1}
function E.revisar(paso, total)
	paso = paso or 0.1
	local env = {SET.Estructura, SET.Muebles, SET.Ventana, SET.Props.Lampara, SET.Props.CajaPizza}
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
	local malos = {}
	local lista2 = {}
	local function nota(k, t)
		local r = malos[k]
		if r and t - r[2] <= paso * 1.6 then r[2] = t else r = {t, t} malos[k] = r table.insert(lista2, {k, r}) end
	end
	for t = 0, total or 49, paso do
		E.aplicar(t)
		for _, x in ipairs(lista) do x.q.CFrame = x.p.CFrame end
		for _, x in ipairs(lista) do
			if x.p.Position.Y > O.Y - 50 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. q:GetFullName():gsub("Workspace.SetDetective.", ""), t) end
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
function E.miniatura()
	E.aplicar(35.25)
	E.luz(20)
	local Mx = A.Max
	local root = raizDe(Mx, PP + V(0, 0, 0.2), V(0.35, 0, 1))
	local ang = suma(cal.SENALA, {Neck = vv(4, -8), Waist = vv(0, 6)})
	local c = Mx.fk(root, ang)
	ropa(c, 34.9)
	Mx.poner(c)
	pcall(Caras.poner, Mx.m, "decidido") pcall(Caras.poner, A.Leo.m, "sorpresa") pcall(Caras.poner, A.Nico.m, "miedo")
	local cab = c[Mx.m.Head].Position
	-- la porción asomando grande del bolsillo
	local ut = c[Mx.m.UpperTorso]
	local pc = ut * CF(0.55, -0.15, -0.72) * CFrame.Angles(rad(-70), rad(20), 0)
	for q, r in pairs(P.porRel) do q.CFrame = pc * P.porCentro * r end
	return CFrame.lookAt(cab + V(-1.4, -0.35, 5.6), cab + V(0.25, -0.55, 0))
end
return E
