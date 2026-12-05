-- ajustes del set (idempotentes)
local SET = workspace.SetHG
if not SET:GetAttribute('ZonaMovida') then SET:SetAttribute('ZonaMovida', true) for _, p in ipairs(SET.Entorno.ZonaNido:GetChildren()) do p.CFrame = p.CFrame + Vector3.new(0, 0, -2.5) end end
for _, p in ipairs(SET.Entorno:GetChildren()) do
	if p.Name == "Roca" and p:IsA("BasePart") and p.Position.X > 2 and p.Position.Z > 800 and p.Position.Z < 840 and p.Position.X < 30 then p:Destroy() end
end
for _, p in ipairs(SET.Entorno:GetChildren()) do
	if p.Name == "Roca" and p:IsA("BasePart") and p.Position.X < -2 and p.Position.X > -20 and p.Position.Z > 805 and p.Position.Z < 825 then p:Destroy() end
end
workspace.Terrain.Decoration = false
do -- el pueblo queda guardado: desde la isla del huevo sólo se ve mar
	local oc = game.ServerStorage:FindFirstChild("PuebloOculto") or Instance.new("Folder", game.ServerStorage) oc.Name = "PuebloOculto"
	for _, n in ipairs({"Maqueta", "Pueblo", "SetFH", "Horizonte", "Baseplate"}) do local x = workspace:FindFirstChild(n) if x then x.Parent = oc end end
end
local gor = SET.Props.Mascota:FindFirstChild('Gorrito') if gor then gor.Transparency = 1 end
local fe = SET.FocoEpico.SpotLight fe.Brightness = 4
for _, p in ipairs(SET.Entorno.Nido:GetChildren()) do if p.Name == "Ramita" and p.Position.Z < 816.5 then p:Destroy() end end
local cartel = SET.Entorno.BaseMax:FindFirstChild("Cartel")
if cartel then cartel.Size = Vector3.new(7.5, 2, 0.4) cartel.CFrame = CFrame.new(10.5, 4.4, 645.7) end
if not SET.Entorno.BaseMax:FindFirstChild("PosteCartel") then
	for _, x in ipairs({7.4, 13.6}) do local p = Instance.new("Part") p.Name = "PosteCartel" p.Size = Vector3.new(0.4, 4.2, 0.4) p.CFrame = CFrame.new(x, 2.1, 646.15) p.Color = Color3.fromRGB(235, 235, 240) p.Material = Enum.Material.Wood p.Anchored = true p.Parent = SET.Entorno.BaseMax end
end
for _, p in ipairs(SET.Suelo:GetChildren()) do if p.Name == "Camino" then p.Position = Vector3.new(p.Position.X, 0.05, p.Position.Z) end end
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local SPS = game.StarterPlayer.StarterPlayerScripts
local out = {}
local el = workspace:FindFirstChild("Elenco") if el then el.Parent = SS table.insert(out, "Elenco->SS") end
local r = RS:FindFirstChild("RepartoHG") if r then r:Destroy() end
local c = SS.Reparto:Clone() c.Name = "RepartoHG" c.Parent = RS
local m = RS:FindFirstChild("EscenaHG") if m then m:Destroy() end
m = Instance.new("ModuleScript") m.Name = "EscenaHG"
m.Source = [===[-- EscenaHG (ModuleScript en ReplicatedStorage): "When you steal the BIGGEST egg in the server".
-- Todo es determinista por tiempo t: E.preparar(), E.aplicar(t), E.luz(t), E.camara(t), E.revisar(paso), E.revisarCam().
-- Sirve igual en Play (cliente) y en Edit (barra de comandos, para revisar choques).
local E = {}
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local rad = math.rad
E.DUR = 47.6
local SET = workspace:WaitForChild("SetHG")
local PROPS = SET.Props
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
local FAR = CF(0, -400, 0)
local Y0 = 0.05 -- altura de los pies (cara de arriba del camino y de los pisos)
-- ===== helpers
local function cl(x) return math.clamp(x, 0, 1) end
local function sm(x) x = cl(x) return x * x * (3 - 2 * x) end
local function k01(t, a, b) return cl((t - a) / (b - a)) end
local function inR(t, a, b) return t >= a and t < b end
local function fijo(p, look) look = look * V(1, 0, 1) if look.Magnitude < 0.01 then look = V(0, 0, 1) end return CFrame.lookAt(p, p + look.Unit) end
local function arco(a, b, k, alto) return a:Lerp(b, k) + V(0, alto * 4 * k * (1 - k), 0) end
E.sm = sm
-- ===== rig articulado de Max (mismo sistema que el short de Huss)
local FUERA = FAR
local function vv(x, y, z) return V(x or 0, y or 0, z or 0) end
local function esquinas(cf, s)
	local h = s / 2 local t = {cf.Position}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end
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
	R.orden, R.juntas = {}, {}
	local visto, cola = {[root] = true}, {root}
	while #cola > 0 do
		local p = table.remove(cola, 1)
		for _, x in ipairs(adj[p] or {}) do
			if not visto[x.to] then
				visto[x.to] = true
				local o = {p = p, c = x.to, rel = R.rest[p]:ToObjectSpace(R.rest[x.to])}
				if x.e.piv and x.fwd then o.piv = x.e.piv o.pivi = x.e.piv:Inverse() o.name = x.e.name R.juntas[x.e.name] = true end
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

local function mezclar(a, b, k)
	local r = {}
	for n, x in pairs(a) do r[n] = x end
	for n, y in pairs(b) do r[n] = (r[n] or V()):Lerp(y, k) end
	for n, x in pairs(a) do if b[n] == nil then r[n] = x:Lerp(V(), k) end end
	return r
end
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
-- cuclillas / rebote (las rodillas se doblan; el plantado baja la cadera solo)
local function flexion(k) return {LeftHip = vv(55 * k), RightHip = vv(55 * k), LeftKnee = vv(-90 * k), RightKnee = vv(-90 * k), LeftAnkle = vv(35 * k), RightAnkle = vv(35 * k), Waist = vv(-14 * k)} end

-- ================= buscador de brazos =================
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
		if d < best then best = d bp = {x, z, e} end
	end
	for x = rango.x0 or -40, rango.x1 or 180, 15 do for z = -75, 75, 15 do for e = 0, 150, 15 do prueba(x, z, e) end end end
	local b0 = bp
	for x = b0[1] - 12, b0[1] + 12, 3 do for z = b0[2] - 12, b0[2] + 12, 3 do for e = math.max(0, b0[3] - 12), math.min(160, b0[3] + 12), 3 do prueba(x, z, e) end end end
	local r = {} r[sh] = (base[sh] or V()) + vv(bp[1], 0, bp[2]) r[el] = vv(bp[3])
	return r, best
end
-- cabeza que mira a un punto (busca Neck)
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


local function minVis(R, cfs)
	local mn = 1e9
	for _, p in ipairs(R.vis) do local c = cfs[p] if c then for _, q in ipairs(esquinas(c, p.Size)) do if q.Y < mn then mn = q.Y end end end end
	return mn
end
-- planta la raíz: la pieza visible más baja queda justo sobre el piso
local function plantar(R, root, ang)
	local c = R.fk(root, ang)
	local d = Y0 + 0.02 - minVis(R, c)
	root = root + V(0, d, 0)
	return root, R.fk(root, ang)
end
-- ===== actores
local ANIM = {
	R15 = {idle = 507766388, walk = 507777826, run = 507767714, cheer = 507770677, point = 507770453, wave = 507770239, laugh = 507770818},
	R6 = {idle = 180435571, walk = 180426354, run = 180426354, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131},
}
local act = {}
E.act = act
local cal = {}
E.cal = cal
local function preparar(n, desde, carpeta)
	local m = RS.RepartoHG[desde or n]:Clone()
	m.Name = n
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end end
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false
	pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = (p == hrp) p.CanCollide = false p.CanQuery = false p.CanTouch = false end end
	local cf, size = m:GetBoundingBox()
	local alt = hrp.Position.Y - (cf.Position.Y - size.Y / 2)
	local top = (cf.Position.Y + size.Y / 2) - hrp.Position.Y
	local r6 = hum.RigType == Enum.HumanoidRigType.R6
	local o = {n = n, m = m, hrp = hrp, alt = alt, top = top, hum = hum, r6 = r6}
	m.Parent = carpeta
	o.tracks = {}
	if game:GetService("RunService"):IsRunning() then
		local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
		for k, id in pairs(r6 and ANIM.R6 or ANIM.R15) do
			local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
			local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
			if ok and tr then o.tracks[k] = tr end
		end
	end
	pcall(Caras.crear, m)
	local function j(parte, nombre) local p = m:FindFirstChild(parte) return p and p:FindFirstChild(nombre) end
	if r6 then o.hom = {j("Torso", "Right Shoulder"), j("Torso", "Left Shoulder")} o.cad = {j("Torso", "Right Hip"), j("Torso", "Left Hip")}
	else o.hom = {j("RightUpperArm", "RightShoulder"), j("LeftUpperArm", "LeftShoulder")} o.cad = {j("RightUpperLeg", "RightHip"), j("LeftUpperLeg", "LeftHip")} end
	-- uniones para cinemática directa (sólo para revisar en Edit, donde Transform no mueve las piezas)
	o.uniones = {}
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("Motor6D") or j:IsA("Weld") then if j.Part0 and j.Part1 then table.insert(o.uniones, {a = j.Part0, b = j.Part1, j = j}) end
		elseif j:IsA("WeldConstraint") then if j.Part0 and j.Part1 then table.insert(o.uniones, {a = j.Part0, b = j.Part1, off = j.Part0.CFrame:ToObjectSpace(j.Part1.CFrame)}) end end
	end
	o.cuerpo = {}
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p ~= hrp and p.Name ~= "CaraPlano" and p.Transparency < 0.95 then table.insert(o.cuerpo, p) end
	end
	act[n] = o
	return o
end
-- ===== props
local HUEVO = PROPS.HuevoG
local CASC = HUEVO.Cascaron
local H_SIZE = CASC.Size
local H_PARTES = {}
for _, p in ipairs(HUEVO:GetDescendants()) do if p:IsA("BasePart") then H_PARTES[p] = CASC:GetAttribute("CF0"):ToObjectSpace(p:GetAttribute("CF0")) end end
local H_CF0 = CASC:GetAttribute("CF0")
local G = PROPS.Guardian
local G_PIV0 = G.Pivote:GetAttribute("CF0")
local G_OFF = {}
for _, p in ipairs(G:GetDescendants()) do if p:IsA("BasePart") then G_OFF[p] = G_PIV0:ToObjectSpace(p:GetAttribute("CF0")) end end
local MASC = PROPS.Mascota
local M_PIV0 = MASC.Pivote:GetAttribute("CF0")
local M_OFF = {}
for _, p in ipairs(MASC:GetDescendants()) do if p:IsA("BasePart") then M_OFF[p] = M_PIV0:ToObjectSpace(p:GetAttribute("CF0")) end end
local TROZOS = PROPS.Cascaras:GetChildren()
local HRUN = PROPS.HuevoRunner
local N = V(0, 0, 820)
local PAD = V(0, 0, 628)
local ZL = 637.5 -- donde Max deja el huevo (pies)
local TH_ACOST, TH_SENT = rad(82), rad(28) -- ángulo del cuerpo acostado y sentado (hacia atrás)
E.preparar = function()
	local f = workspace:FindFirstChild("ActoresHG") if f then f:Destroy() end
	f = Instance.new("Folder") f.Name = "ActoresHG" f.Parent = workspace
	do -- Max articulado
		local m = RS.RepartoHG.Max:Clone() m.Name = "Max"
		for _, d in ipairs(m:GetDescendants()) do if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end end
		local hum = m:FindFirstChildOfClass("Humanoid") if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
		pcall(Caras.crear, m)
		m.Parent = f
		local Rg = rig(m)
		Rg.vis = {}
		for _, p in ipairs(Rg.partes) do if p.Transparency < 0.95 and p ~= Rg.root and p.Name ~= "CaraPlano" then table.insert(Rg.vis, p) end end
		local r0 = CF(0, 100, 0)
		local c0 = Rg.fk(r0, {})
		local top = -1e9 for _, p in ipairs(Rg.vis) do for _, q in ipairs(esquinas(c0[p], p.Size)) do top = math.max(top, q.Y) end end
		top = top - 100
		local o = {n = "Max", m = m, hrp = Rg.root, alt = Rg.alt, top = top, rig = Rg, cuerpo = Rg.vis, tracks = {}, hom = {}, cad = {}}
		act.Max = o
		local cab = c0[m.Head]
		local function dos(dx, dy, dz, rango) return suma(alcanzar(Rg, r0, {}, "Left", (r0 * CF(-dx, dy, dz)).Position, rango), alcanzar(Rg, r0, {}, "Right", (r0 * CF(dx, dy, dz)).Position, rango)) end
		cal.LEVANTA = dos(1.45, top + 0.05, 0.1)
		cal.ALCANZA = dos(1.45, 0.4, -2.3)
		cal.EMPUJA = dos(1.45, top - 0.6, -1.8)
		cal.FROTA = dos(0.22, -0.35, -1.15)
		cal.JARRA = dos(1.3, -0.95, 0.05)
		cal.SALUDO = alcanzar(Rg, r0, {}, "Right", (cab * CF(1.5, 1.0, -0.4)).Position)
		cal.SENALA = alcanzar(Rg, r0, {}, "Right", (r0 * CF(0.45, 1.3, -2.6)).Position)
		cal.RODILLAS = dos(0.75, -0.6, -1.7)
		cal.MIRA_HUEVO = cabeza(Rg, fijo(V(0, Y0 + Rg.alt, 808), V(0, 0, 1)), {}, V(0, 9, 820))
	end
	preparar("Runner", "Vecino1", f)
	E.preparado = true
end
-- ===== Max (rig articulado: devuelve la raíz plantada, cara y ángulos)
local MZ = 812.9
local TH_ACOST = rad(80)
local SENTADO = {LeftHip = vv(84), RightHip = vv(84), LeftKnee = vv(-22), RightKnee = vv(-22), Waist = vv(-6)}
local function cargar(t, flex) -- pose base con el huevo encima
	local f = flexion(flex) f.Waist = nil
	return suma(f, cal.LEVANTA)
end
local function andarAng(dist, amp, flex)
	return suma(suma(caminar(dist * 1.55, amp), cargar(0, flex)), {LeftShoulder = vv(0), RightShoulder = vv(0)})
end
local function maxPose(t)
	-- devuelve raíz (sin plantar), cara, ángulos
	local function raiz(x, z, look) return fijo(V(x, 0, z), look) end
	local tiembla = 0.05 * math.sin(t * 47) + 0.03 * math.sin(t * 31)
	local mira = cal.MIRA_HUEVO or {}
	if t < 3.4 then
		local ang = suma(respirar(t, 0), mira)
		if t >= 2.5 then ang = hacia(ang, suma(cal.FROTA, {LeftElbow = vv(10 * math.sin(t * 30)), RightElbow = vv(-10 * math.sin(t * 30))}), sm(k01(t, 2.5, 2.75))) end
		return raiz(0, 808, V(0, 0, 1)), t < 1.4 and "decidido" or "feliz", ang
	end
	if t < 4.0 then local k = sm(k01(t, 3.4, 4.0)) local z = 808 + (MZ - 808) * k return raiz(0, z, V(0, 0, 1)), "decidido", suma(caminar((z - 808) * 1.55, math.sin(k * math.pi)), mira) end
	if t < 4.6 then local k = sm(k01(t, 4.0, 4.6)) return raiz(0, MZ, V(0, 0, 1)), "decidido", suma(flexion(0.6 * k), hacia({}, cal.ALCANZA, k)) end
	if t < 5.3 then local k = sm(k01(t, 4.6, 5.3)) local f = flexion(0.6 * (1 - k)) f.Waist = nil return raiz(0, MZ, V(0, 0, 1)), "decidido", suma(f, hacia(cal.ALCANZA, cal.LEVANTA, k)) end
	if t < 5.6 then local k = k01(t, 5.3, 5.6) return raiz(0, MZ, V(0, 0, 1)), "sorpresa", cargar(t, 0.5 * math.sin(k * math.pi * 0.5)) end
	if t < 6.0 then local k = sm(k01(t, 5.6, 6.0)) return raiz(tiembla * k, MZ, V(0, 0, 1)), "preocupado", cargar(t, 0.5 - 0.22 * k) end
	if t < 11.0 then
		local cara = t < 7.6 and "preocupado" or (t < 8.6 and "decidido" or (t < 9.8 and "normal" or "miedo"))
		return raiz(tiembla, MZ, V(0, 0, 1)), cara, cargar(t, 0.28 + 0.03 * math.sin(t * 40))
	end
	if t < 11.4 then local k = sm(k01(t, 11.0, 11.4)) local a = math.pi * k return raiz(tiembla, MZ, V(-math.sin(a), 0, math.cos(a))), "miedo", cargar(t, 0.28) end
	local function anda(z0, z1, t0, t1, amp, cara)
		local z = z0 + (z1 - z0) * k01(t, t0, t1)
		return raiz(tiembla, z, V(0, 0, -1)), cara, andarAng(math.abs(z - z0), amp, 0.28)
	end
	if t < 15.8 then return anda(MZ, 793, 11.4, 15.8, 0.55, "miedo") end
	if t < 16.6 then return anda(793, 791.5, 15.8, 16.6, 0.4, "sorpresa") end
	if t < 21.0 then return anda(772, 760, 16.6, 21.0, 0.45, t < 17.5 and "preocupado" or (t < 18.3 and "sorpresa" or "sospecha")) end
	if t < 25.6 then
		local r, c, ang = anda(712, 700, 21.0, 25.6, 0.42, inR(t, 22.9, 23.9) and "preocupado" or "decidido")
		if inR(t, 22.9, 23.8) then ang = suma(ang, {Waist = vv(-10 * math.sin(k01(t, 22.9, 23.8) * math.pi)), Neck = vv(-12 * math.sin(k01(t, 22.9, 23.8) * math.pi))}) end
		return r, c, ang
	end
	if t < 26.8 then return anda(645.5, ZL, 25.6, 26.8, 0.9, "decidido") end
	local FR = fijo(V(0, 0, 0), V(0, 0, -1))
	if t < 27.3 then local k = sm(k01(t, 26.8, 27.3)) return raiz(0, ZL, V(0, 0, -1)), "decidido", hacia(cargar(t, 0.28 * (1 - k)), cal.EMPUJA, k) end
	local alt = act.Max.alt
	if t < 30.6 then
		local k = t < 27.8 and sm(k01(t, 27.3, 27.8)) or 1
		local r = CF(0, 0, ZL) * FR * CFrame.Angles(TH_ACOST * k, 0, 0) * CF(0, alt, 0)
		local cara = t < 27.8 and "sorpresa" or (t < 28.2 and "normal" or "feliz")
		local ang = hacia(cal.EMPUJA, cal.LEVANTA, k)
		if t >= 27.8 then ang = suma(ang, {Waist = vv(2 * math.sin(t * 3))}) end
		return r, cara, ang
	end
	local L = CF(0, 0, ZL) * FR * CFrame.Angles(TH_ACOST, 0, 0) * CF(0, alt, 0)
	local SZ = ZL + alt - 0.6
	local SC = CF(0, alt, SZ) * FR * CFrame.Angles(rad(8), 0, 0)
	if t < 37.4 then
		local k = t < 31.3 and sm(k01(t, 30.6, 31.3)) or 1
		local r = L:Lerp(SC, k)
		local cara = t < 31.6 and "normal" or (t < 35.8 and "sorpresa" or "normal")
		local ang = hacia(cal.LEVANTA, suma(SENTADO, cal.RODILLAS), k)
		if t >= 31.3 then ang = suma(ang, respirar(t, 0)) end
		return r, cara, ang
	end
	local PIE = fijo(V(0, alt, SZ - 0.4), V(0, 0, -1))
	if t < 38.0 then local k = sm(k01(t, 37.4, 38.0)) return SC:Lerp(PIE, k), "normal", hacia(suma(SENTADO, cal.RODILLAS), {}, k) end
	if t < 38.4 then return PIE, "normal", {LeftShoulder = vv(20 * math.abs(math.sin(t * 18))), RightShoulder = vv(20 * math.abs(math.sin(t * 18 + 1)))} end
	local ang = suma(cal.JARRA, respirar(t, 0))
	local cara = "decidido"
	if inR(t, 43.3, 44.3) then ang = hacia(ang, cal.SENALA, sm(k01(t, 43.3, 43.5)) * (1 - sm(k01(t, 44.1, 44.3)))) end
	if t >= 45.3 then ang = hacia(ang, suma(cal.SALUDO, {RightElbow = vv(0, 0, 18 * math.sin((t - 45.3) * 14))}), sm(k01(t, 45.3, 45.5))) cara = "feliz" end
	return PIE, cara, ang
end
local cacheT, cacheR, cacheC, cacheF, cacheA
local function maxCF(t)
	if t == cacheT then return cacheR, cacheC, cacheF, cacheA end
	local r, f, ang = maxPose(t)
	local root, cfs = plantar(act.Max.rig, r, ang)
	cacheT, cacheR, cacheC, cacheF, cacheA = t, root, cfs, f, ang
	return root, cfs, f, ang
end
local function maxHRP(t) local r, c, f = maxCF(t) return r, nil, f, nil end
E.maxHRP = maxHRP
-- ===== huevo gigante
local function huevoSobre(cfMax) return cfMax * CF(0, act.Max.top + 0.12 + H_SIZE.Y / 2, 0) end
local function huevo(t, cfMax)
	-- devuelve CFrame del centro, escala {x, y}, visible, brillo
	local rest = CF(N + V(0, 0.1 + H_SIZE.Y / 2, 0))
	if t < 4.6 then return rest, 1, 1, 1 end
	if t < 5.3 then
		local k = k01(t, 4.6, 5.3)
		local dst = huevoSobre(cfMax)
		local p = rest.Position:Lerp(dst.Position, sm(k))
		p = V(p.X, rest.Y + (dst.Y - rest.Y) * sm(math.min(1, k * 1.35)) + 1.2 * math.sin(math.pi * k), p.Z)
		return CF(p), 1, 1, 1
	end
	if t < 26.8 then
		local sx, sy = 1, 1
		if t < 5.75 then local k = k01(t, 5.3, 5.75) local s = math.sin(k * math.pi) * (1 - k * 0.3) sx, sy = 1 + 0.12 * s, 1 - 0.14 * s end
		local w = 0.035 * math.sin(t * 9)
		return huevoSobre(cfMax) * CFrame.Angles(w, 0, w * 0.6), sx, sy, 1
	end
	local suelo = CF(PAD + V(0, 0.1 + H_SIZE.Y / 2, 0))
	if t < 27.3 then
		local k = sm(k01(t, 26.8, 27.3))
		local a = huevoSobre((maxCF(26.8))).Position
		return CF(arco(a, suelo.Position, k, 2.5)), 1, 1, 1
	end
	if t < 28.2 then
		local k = k01(t, 27.3, 28.2)
		local rebote = math.abs(math.sin(k * math.pi * 2)) * 1.4 * (1 - k)
		local s = k < 0.18 and math.sin(k / 0.18 * math.pi) or 0
		return suelo + V(0, rebote, 0), 1 + 0.13 * s, 1 - 0.15 * s, 1
	end
	if t < 31.0 then return suelo, 1, 1, 1 end
	if t < 34.2 then
		local br = 1 + 3 * k01(t, 31.0, 34.2)
		local ang = 0
		for i, p in ipairs({31.0, 32.0, 32.8}) do if inR(t, p, p + 0.5) then ang = math.sin(k01(t, p, p + 0.5) * math.pi * 3) * rad(5 + i * 3) end end
		local sc = 1
		if t >= 33.6 then local k = k01(t, 33.6, 34.2) ang = math.sin(t * 60) * rad(6 + 8 * k) sc = 1 + 0.07 * k end
		return suelo * CF(0, -H_SIZE.Y / 2, 0) * CFrame.Angles(0, 0, ang) * CFrame.Angles(ang * 0.5, 0, 0) * CF(0, H_SIZE.Y / 2, 0), sc, sc, br
	end
	return nil
end
local function ponerHuevo(cf, sx, sy, br)
	if not cf then
		for p in pairs(H_PARTES) do p.CFrame = FAR end
		return
	end
	CASC.Size = V(H_SIZE.X * sx, H_SIZE.Y * sy, H_SIZE.Z * sx)
	for p, off in pairs(H_PARTES) do
		if p == CASC then p.CFrame = cf
		else local q = off.Position p.CFrame = cf * CF(q.X * sx, q.Y * sy, q.Z * sx) * off.Rotation end
	end
	local l = CASC:FindFirstChild("Brillo") if l then l.Brightness = br l.Range = 16 + 6 * (br - 1) end
end
E.huevo = function(t) local cfm = maxHRP(t) return huevo(t, cfm) end
-- ===== cáscaras
local function trozos(t)
	for i, p in ipairs(TROZOS) do
		if t < 34.2 or t >= 37.4 then p.CFrame = FAR p.Transparency = 0
		else
			local a = rad(100 + (i - 1) * (160 / 7))
			local dir = V(math.sin(a), 0, math.cos(a))
			local r = 7 + (i % 3) * 1.3
			local c0 = PAD + V(0, 6.5 + (i % 4) * 1.2, 0) + dir * 3
			local c1 = PAD + dir * r + V(0, 0.35, 0)
			local k = k01(t, 34.2, 35.0 + (i % 3) * 0.12)
			local pos = arco(c0, c1, sm(k * 0.9 + 0.1 * k), 3 + (i % 2) * 2)
			local giro = (1 - (1 - k) ^ 2) * (4 + i)
			p.CFrame = k < 1 and (CF(pos) * CFrame.Angles(giro, giro * 0.7, 0)) or (CF(c1) * CFrame.Angles(rad(90), (i * 1.3), 0))
			p.Transparency = t > 36.4 and k01(t, 36.4, 37.3) or 0
		end
	end
end
-- ===== guardián
local G_YAW0 = G_PIV0 - G_PIV0.Position
local function guardian(t)
	-- devuelve pivote, estado {dorm, patas, ojos, pico, ceja}
	local P0 = V(16, 0, 826)
	local haciaMax = function(p, tq) local cfm = maxHRP(tq) local d = (cfm.Position - p) * V(1, 0, 1) return d.Magnitude > 0.1 and d.Unit or V(-1, 0, -1).Unit end
	local respira = 0.15 * math.sin(t * 2.2)
	if t < 8.6 then return CF(P0 + V(0, -3 + respira, 0)) * G_YAW0, {dorm = true, ojos = 0} end
	if t < 9.0 then return CF(P0 + V(0, -3, 0)) * G_YAW0, {dorm = true, ojos = 1, ceja = 0} end
	if t < 9.8 then
		local k = sm(k01(t, 9.0, 9.6))
		local look = G_YAW0.LookVector:Lerp(haciaMax(P0, 9.8), sm(k01(t, 9.0, 9.8)))
		local cf = fijo(P0 + V(0, -3 * (1 - k), 0), look)
		if t >= 9.6 then cf = cf * CF(0, 7.5, 0) * CFrame.Angles(rad(12) * sm(k01(t, 9.6, 9.8)), 0, 0) * CF(0, -7.5, 0) end -- inhala: echa la cabeza atrás
		return cf, {ojos = 1, ceja = 0.5, patas = k > 0.97}
	end
	if t < 11.4 then
		local look = haciaMax(P0, 10)
		local cf = fijo(P0, look)
		local pico = 0
		if t < 10.6 then local k = k01(t, 9.8, 10.6) cf = cf * CF(0, 7.5, 0) * CFrame.Angles(rad(12) - rad(20) * sm(math.min(1, k * 3)), 0, 0) * CF(0, -7.5, 0) pico = math.sin(math.min(1, k * 1.2) * math.pi) end
		if t < 10.6 then cf = cf + V(0, 0.45, 0) end
		return cf, {ojos = 1, ceja = 1, patas = true, pico = pico, grito = t < 10.6}
	end
	-- persecución: (16,826) -> (17,810) a los 14.0 -> (0,810.5) a los 15.8 (lejos del anillo de troncos)
	local A1, A2, A3 = P0, V(17, 0, 810), V(0, 0, 809.5)
	local p
	if t < 14.0 then p = A1:Lerp(A2, k01(t, 11.4, 14.0)) elseif t < 15.8 then p = A2:Lerp(A3, k01(t, 14.0, 15.8)) else p = A3 end
	local look = haciaMax(p, math.min(t, 15.8))
	if t < 15.8 then
		local bob = math.abs(math.sin(t * 7)) * 0.5
		return fijo(p + V(0, bob, 0), look) * CFrame.Angles(0, 0, math.sin(t * 7) * rad(6)), {ojos = 1, ceja = 1, patas = true, pico = 0.25}
	end
	-- choca con la frontera invisible de la zona del nido y patalea
	local k = k01(t, 15.8, 16.3)
	local atras = math.sin(k * math.pi) * 1.1
	local cf = fijo(p - look * atras, look) * CF(0, 7.5, 0) * CFrame.Angles(rad(14) * math.sin(k * math.pi), 0, 0) * CF(0, -7.5, 0)
	if t >= 16.3 then cf = fijo(p + V(0, math.abs(math.sin(t * 11)) * 0.35, 0), look) end
	return cf, {ojos = 1, ceja = 1, patas = true, pico = (t >= 16.3 and t < 17.2) and 0.7 or 0, mareo = t < 16.6}
end
local function ponerGuardian(piv, st)
	for p, off in pairs(G_OFF) do
		local n = p.Name
		local cf = piv * off
		if n:match("^Pata") or n:match("^Dedo") then p.Transparency = st.patas and 0 or 1 end
		if n:match("^Parpado") then
			local abierto = (st.ojos or 0) > 0.5
			cf = piv * off * CF(0, abierto and 0.62 or 0, abierto and 0 or -0.05)
			p.Size = abierto and V(1.45, 0.35, 0.7) or V(1.45, 1.6, 0.75)
		end
		if n:match("^Ceja") then cf = cf * CF(0, -0.25 * (st.ceja or 0), 0) end
		if n == "PicoInf" then cf = cf * CF(0, -0.9 * (st.pico or 0), 0.2 * (st.pico or 0)) * CFrame.Angles(rad(-25) * (st.pico or 0), 0, 0) end
		p.CFrame = cf
	end
end
E.guardian = guardian
-- ===== mascota
local function mascota(t, cfMax)
	if t < 34.2 then return nil end
	local fin = CF(PAD + V(0, Y0, 3.5)) * CFrame.Angles(0, math.pi, 0) -- mira hacia Max (+z)
	if t < 34.8 then
		local k = k01(t, 34.2, 34.8)
		return CF(arco(PAD + V(0, 3, 0), fin.Position, k, 2.5)) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0, 0, k * 6.28)
	end
	if t < 40.6 then
		local s = (inR(t, 35.0, 35.35) or inR(t, 41.6, 41.9)) and math.sin(k01(t, 35.0, 35.35) * math.pi) * 0.35 or 0
		local mira = inR(t, 39.9, 40.6) and CFrame.Angles(rad(-25), 0, 0) or CF()
		return fin * CF(0, s, 0) * mira
	end
	local cab = cfMax * CF(0, act.Max.top + 0.02, 0.1)
	if t < 41.4 then
		local k = sm(k01(t, 40.6, 41.4))
		return CF(arco(fin.Position, cab.Position, k, 3.2)) * (cab - cab.Position)
	end
	local s = inR(t, 41.6, 41.95) and math.sin(k01(t, 41.6, 41.95) * math.pi) * 0.3 or 0
	return cab * CF(0, s, 0)
end
local function ponerMascota(cf)
	for p, off in pairs(M_OFF) do p.CFrame = cf and (cf * off) or FAR end
end
-- ===== runner (jugador random con un huevito)
local function runner(t)
	if t < 16.6 or t >= 21.0 then return nil end
	local z = 790 - 17.1 * (t - 16.6)
	if z < 700 then return nil end
	local o = act.Runner
	local anim = inR(t, 17.5, 18.3) and "wave" or "run"
	return fijo(V(4.0, Y0 + o.alt, z), V(0, 0, -1)), anim, inR(t, 17.5, 18.4) and "feliz" or "decidido"
end
-- ===== poses y animaciones
local function setAnim(o, spec)
	if spec == o.spec then return end
	o.spec = spec
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	if not spec then return end
	local nombre, vel = spec:match("^(%w+)@?([%d%.]*)$")
	local tr = o.tracks[nombre]
	if tr then tr.Looped = true tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) if vel ~= "" then tr:AdjustSpeed(tonumber(vel)) end o.actual = tr end
end
local ABRE_SIGNO = 1
E.setAbre = function(s) ABRE_SIGNO = s end
local function pose(o, ps)
	local hd, hi = o.hom[1], o.hom[2]
	local cd, ci = o.cad[1], o.cad[2]
	if ps and ps.b then
		local cr = ps.cruz or 0
		if hd then hd.Transform = CFrame.Angles(0, -0.55 * cr, 0) * CFrame.Angles(0, 0, ps.b) end
		if hi then hi.Transform = CFrame.Angles(0, 0.55 * cr, 0) * CFrame.Angles(0, 0, -ps.b) end
		o.posB = true
	elseif o.posB then o.posB = false if hd then hd.Transform = CF() end if hi then hi.Transform = CF() end end
	if ps and ps.p then
		if cd then cd.Transform = CFrame.Angles(0, 0, ps.p) end
		if ci then ci.Transform = CFrame.Angles(0, 0, -ps.p) end
		o.posP = true
	elseif ps and ps.abre then
		local pa = ps.paso or 0
		if cd then cd.Transform = CFrame.Angles(ABRE_SIGNO * ps.abre, 0, 0) * CFrame.Angles(0, 0, pa) end
		if ci then ci.Transform = CFrame.Angles(-ABRE_SIGNO * ps.abre, 0, 0) * CFrame.Angles(0, 0, pa) end
		o.posP = true
	elseif o.posP then o.posP = false if cd then cd.Transform = CF() end if ci then ci.Transform = CF() end end
end
-- ===== aplicar el tiempo t
local HABLA = {{0.5, 0.96}, {5.7, 8.27}, {10.5, 11.58}, {18.4, 19.84}, {28.3, 29.18}, {38.7, 39.79}, {43.4, 44.38}, {45.5, 46.8}}
function E.aplicar(t)
	local mx = act.Max
	local cfm, cfs, face = maxCF(t)
	mx.rig.poner(cfs)
	-- boca de Max mientras habla
	local plano = mx.m:FindFirstChild("CaraPlano")
	local Rb = plano and plano:FindFirstChild("Cara") and plano.Cara:FindFirstChild("R")
	if Rb and Rb:FindFirstChild("Boca") then
		local k, habla = 0, false
		for _, h in ipairs(HABLA) do if t >= h[1] and t < h[2] then habla = true k = 0.5 + 0.5 * math.sin((t - h[1]) * 23) end end
		if habla then Rb.Boca.Tapa.Visible = k < 0.15 Rb.Boca.Size = UDim2.fromScale(0.2 + 0.1 * (1 - k), 0.06 + 0.2 * k) mx.hablaba = true
		elseif mx.hablaba then mx.hablaba = false mx.face = nil end
	end
	if face ~= mx.face then mx.face = face pcall(Caras.poner, mx.m, face) end
	ponerHuevo(huevo(t, cfm))
	trozos(t)
	ponerGuardian(guardian(t))
	ponerMascota(mascota(t, cfm))
	local ru = act.Runner
	local cfr, anr, fr = runner(t)
	if cfr then
		ru.hrp.CFrame = cfr setAnim(ru, anr)
		if fr ~= ru.face then ru.face = fr pcall(Caras.poner, ru.m, fr) end
		local torso = ru.m:FindFirstChild("UpperTorso") or ru.m:FindFirstChild("Torso")
		HRUN.CFrame = (torso and torso.CFrame or cfr) * CF(-0.2, -0.3, -1.25)
	else ru.hrp.CFrame = FAR setAnim(ru, nil) HRUN.CFrame = FAR end
end
-- ===== luz
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)
local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect", Lighting)
local rays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect", Lighting)
local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect") or Instance.new("DepthOfFieldEffect", Lighting)
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local BASE = {clock = Lighting.ClockTime, bright = Lighting.Brightness, exp = Lighting.ExposureCompensation, amb = Lighting.Ambient, oamb = Lighting.OutdoorAmbient,
	tint = cc.TintColor, sat = cc.Saturation, con = cc.Contrast, bl = bloom.Intensity, ry = rays.Intensity, dofOn = dof.Enabled}
E.BASE = BASE
local DORADO = {clock = 17.3, bright = 2.8, exp = 0.25, amb = C3(105, 85, 80), oamb = C3(165, 130, 115), tint = C3(255, 228, 196), sat = 0.28, con = 0.18, bl = 0.6, ry = 0.3, dof = false}
local PELIGRO = {clock = 17.3, bright = 2.6, exp = 0.15, amb = C3(110, 70, 70), oamb = C3(160, 105, 100), tint = C3(255, 200, 190), sat = 0.32, con = 0.26, bl = 0.45, ry = 0.15, dof = true}
local NEUTRO = {clock = 13.2, bright = 3.2, exp = 0.15, amb = C3(85, 90, 105), oamb = C3(125, 135, 155), tint = C3(255, 250, 244), sat = 0.18, con = 0.15, bl = 0.35, ry = 0.1, dof = false}
local EPICO = {clock = 19.0, bright = 1.1, exp = 0.0, amb = C3(85, 75, 105), oamb = C3(110, 95, 140), tint = C3(255, 236, 220), sat = 0.15, con = 0.2, bl = 0.45, ry = 0.0, dof = false, foco = true}
local PLANO = {clock = 13.2, bright = 3.0, exp = 0.1, amb = C3(90, 95, 105), oamb = C3(130, 135, 145), tint = C3(250, 250, 250), sat = -0.05, con = 0.05, bl = 0.15, ry = 0.0, dof = false}
local function preset(t)
	if t < 8.6 then return DORADO end
	if t < 25.6 then return PELIGRO end
	if t < 31.0 then return NEUTRO end
	if t < 34.4 then return EPICO end
	return PLANO
end
local luzAct
local FOCO = SET.FocoEpico.SpotLight
function E.luz(t)
	local L = preset(t)
	if L == luzAct then return end
	luzAct = L
	Lighting.ClockTime = L.clock Lighting.Brightness = L.bright Lighting.ExposureCompensation = L.exp Lighting.Ambient = L.amb Lighting.OutdoorAmbient = L.oamb
	cc.TintColor = L.tint cc.Saturation = L.sat cc.Contrast = L.con
	bloom.Intensity = L.bl rays.Intensity = L.ry
	dof.Enabled = L.dof dof.FarIntensity = 0.45 dof.FocusDistance = 12 dof.InFocusRadius = 14 dof.NearIntensity = 0
	FOCO.Enabled = L.foco or false
	FOCO.Brightness = 1.2
	if atm then atm.Density = 0.42 atm.Haze = 1.6 end
end
function E.luzBase()
	luzAct = nil
	Lighting.ClockTime = BASE.clock Lighting.Brightness = BASE.bright Lighting.ExposureCompensation = BASE.exp Lighting.Ambient = BASE.amb Lighting.OutdoorAmbient = BASE.oamb
	cc.TintColor = BASE.tint cc.Saturation = BASE.sat cc.Contrast = BASE.con bloom.Intensity = BASE.bl rays.Intensity = BASE.ry dof.Enabled = BASE.dofOn FOCO.Enabled = false
end
-- ===== planos de cámara
local function A(s, d, dist, ly, fov, mov, extra) local x = {s = s, d = d, dist = dist, ly = ly, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local function Pp(p, c, fov, mov, extra) local x = {p = p, cam = c, fov = fov, mov = mov} if extra then for k, v in pairs(extra) do x[k] = v end end return x end
local SH = {
	-- 1. el huevo
	{0.0, 0.9, Pp(V(0, 9, 819), V(1.6, 1.4, 802), 52, "in")},
	{0.9, 1.8, A("Max", V(0.3, 0.08, 1), 4.6, 0.5, 38, "in")},
	{1.8, 2.6, Pp(V(0, 8.5, 820), V(-7, 5.5, 809.5), 42, "in")},
	{2.6, 3.4, A("Max", V(0.55, 0.15, 1), 6, -0.9, 42, "still")},
	-- 2. el levantamiento
	{3.4, 4.3, Pp(V(0, 4.5, 816), V(-21, 6, 809), 50, "in")},
	{4.3, 5.0, A("Max", V(1, 0.05, 0.25), 8.5, 0.5, 45, "in")},
	{5.0, 5.7, Pp(V(0, 10, 813), V(5, 1.6, 803), 55, "in", {shake = 5.3})},
	{5.7, 6.8, A("Max", V(0.25, 0.05, 1), 5, 0.4, 40, "in", {dutch = 5})},
	{6.8, 7.7, A("Max", V(-0.6, -0.25, 1), 6.5, -1.8, 40, "still")},
	{7.7, 8.6, A("Max", V(0.2, 0.3, 1), 19, 4.5, 50, "out")},
	-- 3. el guardián despierta
	{8.6, 9.3, A("OjoD", V(0, 0, 1), 3.2, 0, 34, "still", {prop = true})},
	{9.3, 9.8, Pp(V(15, 8, 825), V(6, 2.5, 806), 52, "in")},
	{9.8, 10.5, Pp(V(12, 12.5, 822), V(8, 7, 808), 50, "snap", {shake = 9.85})},
	{10.5, 11.4, A("Max", V(-0.75, 0.1, 0.65), 6, 0.3, 42, "still", {dutch = 6})},
	-- 4. la persecución más lenta del mundo
	{11.4, 12.5, Pp(V(0, 5, 806), V(-24, 4.5, 807), 50, "in")},
	{12.5, 13.3, A("Max", V(0.3, 0.1, 1), 7, 0.6, 45, "in")},
	{13.3, 14.1, A("Cabeza", V(-0.5, -0.3, -1), 14, -1.5, 48, "in", {prop = true, w = true, dutch = -6})},
	{14.1, 15.0, A("Max", V(1, 0, 0.2), 5.5, -2.4, 40, "still")},
	{15.0, 15.8, Pp(V(0, 5, 801), V(19, 9, 788), 50, "in")},
	{15.8, 16.6, A("Cabeza", V(0.6, 0.15, 1), 14, -3.5, 48, "snap", {prop = true, shake = 15.85})},
	{16.6, 17.5, Pp(V(0, 4, 768), V(-13, 4, 752), 50, "in")},
	{17.5, 18.3, A("Runner", V(0.55, 0.1, 1), 7.5, 0.3, 42, "in")},
	{18.3, 19.3, A("Max", V(0.25, 0.05, 1), 4.6, 0.4, 38, "still")},
	{19.3, 20.1, Pp(V(2, 3, 752), V(-11, 3.5, 738), 50, "out")},
	{20.1, 21.0, A("Max", V(-0.4, 0.1, 1), 6, 0.5, 42, "in", {dutch = 5})},
	{21.0, 21.9, Pp(V(0, 4, 630), V(0.5, 4.4, 706), 18, "in")},
	{21.9, 22.9, Pp(V(0, 3, 672), V(9, 7, 722), 55, "out")},
	{22.9, 23.8, A("Max", V(0.2, 0.05, 1), 4.6, 0.4, 38, "still")},
	{23.8, 24.7, A("Max", V(0.35, 0.05, 1), 16, 2.5, 50, "in")},
	{24.7, 25.6, A("Max", V(0.9, 0, 0.4), 6, -2.2, 42, "in")},
	-- 5. llegada a la base
	{25.6, 26.6, Pp(V(0, 5, 641), V(3.5, 4, 624), 50, "in")},
	{26.6, 27.4, A("Max", V(1, 0.25, 0.3), 13, 3, 48, "snap", {shake = 27.3})},
	{27.4, 28.2, Pp(V(0, 6, 628), V(-10, 3, 641), 45, "in", {shake = 27.42})},
	{28.2, 29.4, A("Max", V(0.25, 0.85, -0.75), 6, 0, 40, "in", {w = true})},
	{29.4, 30.6, Pp(V(0, 2, 633), V(11, 24, 650), 50, "out")},
	-- 6. la eclosión
	{30.6, 31.6, A("Max", V(0.4, 0.1, 1), 6, 0.2, 42, "in")},
	{31.6, 32.6, Pp(V(0, 7, 628), V(-3, 2, 640), 50, "in")},
	{32.6, 33.4, A("Max", V(0.2, 0.05, 1), 4.6, 0.3, 36, "in")},
	{33.4, 34.2, Pp(V(0, 7, 628), V(3, 6.5, 643.5), 45, "in", {shake = 33.6})},
	{34.2, 35.0, Pp(V(0, 3, 633), V(-12, 6, 646), 50, "snap", {shake = 34.22})},
	{35.0, 35.8, A("Mascota", V(0.15, 0.1, 1), 2.4, 0.2, 35, "still", {prop = true})},
	{35.8, 36.6, A("Max", V(0.1, 0.05, 1), 4.4, 0.3, 36, "still")},
	{36.6, 37.4, Pp(V(0, 1.2, 634), V(7, 2.6, 630.5), 45, "in")},
	-- 7. remate
	{37.4, 38.4, A("Max", V(0.4, 0.1, 1), 9, 0, 45, "out")},
	{38.4, 39.9, A("Max", V(0.25, 0.05, 1), 5, 0.4, 38, "in")},
	{39.9, 40.6, A("Mascota", V(0.5, 0.35, 1), 4, 0.6, 40, "in", {prop = true})},
	{40.6, 41.5, A("Max", V(0.3, 0.1, 1), 9, 0.8, 45, "still")},
	{41.5, 43.2, A("Max", V(0.15, 0.05, 1), 6.2, 1.1, 40, "in")},
	-- pregunta y suscribirse
	{43.2, 44.3, A("Max", V(0.1, 0.05, 1), 5.2, 0.8, 38, "in")},
	{44.3, 45.3, A("Max", V(0.4, 0.1, 1), 6.2, 0.6, 40, "still", {dutch = -5})},
	{45.3, 46.4, A("Max", V(0.15, 0.05, 1), 6.2, 0.6, 40, "in")},
	{46.4, 47.6, A("Max", V(0.2, 0.3, 1), 9, -1, 50, "out", {sky = true})},
}
E.SH = SH
local ultimo = {}
local function objetivo(sp)
	if sp.s then
		local o = act[sp.s]
		if o then
			local h = o.m:FindFirstChild("Head")
			local hp = h and h.Position or o.hrp.Position
			if hp.Y < -100 then hp = ultimo[sp.s] or hp end
			ultimo[sp.s] = hp
			local lk = o.hrp.CFrame.LookVector * V(1, 0, 1)
			if lk.Magnitude < 0.01 then lk = V(0, 0, 1) end
			return hp, lk.Unit
		end
		local pr = G:FindFirstChild(sp.s) or PROPS:FindFirstChild(sp.s, true)
		if pr then
			local cf = pr:IsA("Model") and pr:GetPivot() or pr.CFrame
			if sp.s == "Mascota" then cf = cf * CF(0, 0.75, 0) end
			if cf.Position.Y < -100 then return ultimo[sp.s] or cf.Position, V(0, 0, 1) end
			ultimo[sp.s] = cf.Position
			local lk = (cf.LookVector * V(1, 0, 1))
			if sp.s == "OjoD" or sp.s == "Cabeza" then lk = (G.Pivote.CFrame.LookVector * V(1, 0, 1)) end
			if lk.Magnitude < 0.01 then lk = V(0, 0, 1) end
			return cf.Position, lk.Unit
		end
	end
	return sp.p, V(0, 0, 1)
end
function E.camara(t)
	local tt = math.clamp(t, 0, E.DUR - 0.001)
	local idx = 1
	for i, s in ipairs(SH) do if tt >= s[1] then idx = i end end
	local s = E.MINI or SH[idx]
	local sp = s[3]
	local lt, du = tt - s[1], s[2] - s[1]
	local u = cl(lt / du)
	local e = u * u * (3 - 2 * u)
	local base, front = objetivo(sp)
	local tgt = base + V(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then if lt < 0.3 then k = 1.4 - 0.4 * (lt / 0.3) else k = 1 - 0.05 * (lt - 0.3) / math.max(du - 0.3, 0.1) end end
	local pos
	if sp.cam then pos = tgt + (sp.cam - tgt) * k
	else
		local d = sp.d
		local dirW
		if sp.w then dirW = d
		else local right = front:Cross(V(0, 1, 0)) dirW = right * d.X + V(0, d.Y, 0) + front * d.Z end
		pos = tgt + dirW.Unit * sp.dist * k
	end
	local look = tgt
	if sp.sky then look = tgt:Lerp(pos + V(0, 300, 600), e * e) end
	local roll = 90 + (sp.dutch or 0)
	local vert = math.abs((look - pos).Unit.Y) > 0.9
	local cf = CFrame.lookAt(pos, look, vert and V(0, 0, -1) or V(0, 1, 0))
	if sp.shake and t >= sp.shake then local a = math.max(0, 0.5 - (t - sp.shake)) cf = cf * CF(math.sin(t * 70) * a * 0.6, math.sin(t * 53) * a * 0.6, 0) end
	return cf * CFrame.Angles(0, 0, rad(roll)), sp.fov or 50, idx, pos, tgt
end
function E.fk(o, cfs)
	cfs = cfs or {}
	cfs[o.hrp] = o.hrp.CFrame
	local hecho = {[o.hrp] = true}
	local cambio = true
	while cambio do
		cambio = false
		for _, u in ipairs(o.uniones) do
			local off = u.off or (u.j.C0 * (u.j:IsA("Motor6D") and u.j.Transform or CF()) * u.j.C1:Inverse())
			if hecho[u.a] and not hecho[u.b] then cfs[u.b] = cfs[u.a] * off hecho[u.b] = true cambio = true
			elseif hecho[u.b] and not hecho[u.a] then cfs[u.a] = cfs[u.b] * off:Inverse() hecho[u.a] = true cambio = true end
		end
	end
	return cfs
end
-- ===== revisión de choques (Edit o Play): devuelve lista de problemas
local function esquinas(cf, s)
	local h = s / 2 local t = {cf.Position}
	for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do table.insert(t, (cf * CF(h.X * x, h.Y * y, h.Z * z)).Position) end end end
	return t
end
local function dentroElip(p, cf, size, f)
	local q = cf:PointToObjectSpace(p)
	local r = size / 2 * (f or 0.96)
	return (q.X / r.X) ^ 2 + (q.Y / r.Y) ^ 2 + (q.Z / r.Z) ^ 2 < 1
end
local function esEsfera(p) local m = p:FindFirstChildOfClass("SpecialMesh") return m and m.MeshType == Enum.MeshType.Sphere end
function E.revisar(paso, t0, t1)
	paso = paso or 0.05
	local env = {SET.Entorno}
	local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = env
	local sondas = Instance.new("Folder") sondas.Name = "Sondas" sondas.Parent = workspace
	local lista = {}
	for n, a in pairs(act) do
		for _, p in ipairs(a.cuerpo) do
			local q = Instance.new("Part") q.Name = n .. "." .. p.Name q.Size = p.Size * 0.8 q.Anchored = true q.CanCollide = false q.Transparency = 1 q.Parent = sondas
			q:SetAttribute("Actor", n)
			table.insert(lista, {p = p, q = q, n = n})
		end
	end
	local glista = {}
	for p in pairs(G_OFF) do
		if p.Name ~= "Pivote" then
			local q = Instance.new("Part") q.Name = "G." .. p.Name q.Size = p.Size * (esEsfera(p) and 0.68 or 0.85) q.Anchored = true q.CanCollide = false q.Transparency = 1 q.Parent = sondas
			if esEsfera(p) then q.Shape = Enum.PartType.Block end
			table.insert(glista, {p = p, q = q})
		end
	end
	local hq = Instance.new("Part") hq.Name = "Huevo" hq.Shape = Enum.PartType.Ball hq.Size = V(8.2, 8.2, 8.2) hq.Anchored = true hq.CanCollide = false hq.Transparency = 1 hq.Parent = sondas
	local opA = OverlapParams.new() opA.FilterType = Enum.RaycastFilterType.Include opA.FilterDescendantsInstances = {sondas}
	local malos, lista2 = {}, {}
	local function nota(k, t)
		local r = malos[k]
		if r and t - r[2] <= paso * 1.6 then r[2] = t else r = {t, t} malos[k] = r table.insert(lista2, {k, r}) end
	end
	local function nombre(q) return (q:GetFullName():gsub("Workspace.SetHG.Entorno.", "")) end
	for t = t0 or 0, t1 or E.DUR, paso do
		E.aplicar(t)
		local CFS = {}
		for _, a in pairs(act) do if a.uniones then E.fk(a, CFS) end end
		for _, x in ipairs(lista) do x.q.CFrame = CFS[x.p] or x.p.CFrame end
		for _, x in ipairs(glista) do x.q.CFrame = x.p.CFrame end
		local hcf = CASC.CFrame
		local hvis = hcf.Position.Y > -100
		hq.CFrame = hvis and hcf or FAR
		local gcf = {}
		for _, x in ipairs(glista) do if x.p.Transparency < 0.5 then table.insert(gcf, x.p) end end
		for _, x in ipairs(lista) do
			local pcf = CFS[x.p] or x.p.CFrame
			if pcf.Y > -100 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. nombre(q), t) end
				for _, q in ipairs(workspace:GetPartsInPart(x.q, opA)) do
					local m = q:GetAttribute("Actor")
					if m and m ~= x.n and x.n < m then nota(x.q.Name .. " x " .. q.Name, t) end
				end
				local pts = esquinas(pcf, x.p.Size * 0.8)
				local bajo = 1e9 for _, c in ipairs(pts) do bajo = math.min(bajo, c.Y) end
				if bajo < -0.12 then nota(x.q.Name .. " bajo el piso", t) end
				-- contra el huevo (los brazos de Max lo sostienen: se permiten)
				local nm = x.p.Name
				local brazo = x.n == "Max" and (nm:match("Arm") or nm:match("Hand") or nm:match("Brazo") or nm:match("Puno") or nm:match("Mano") or nm:match("Antebrazo")) ~= nil
				if hvis and not brazo then for _, c in ipairs(pts) do if dentroElip(c, hcf, CASC.Size, 0.97) then nota(x.q.Name .. " x HUEVO", t) break end end end
				-- contra el guardián
				for _, gp in ipairs(gcf) do
					local hit = false
					for _, c in ipairs(pts) do
						if esEsfera(gp) then hit = dentroElip(c, gp.CFrame, gp.Size, 0.95) else local l = gp.CFrame:PointToObjectSpace(c) hit = math.abs(l.X) < gp.Size.X / 2 and math.abs(l.Y) < gp.Size.Y / 2 and math.abs(l.Z) < gp.Size.Z / 2 end
						if hit then break end
					end
					if hit then nota(x.q.Name .. " x GUARDIAN." .. gp.Name, t) break end
				end
			end
		end
		-- guardián contra el entorno y contra el huevo
		for _, x in ipairs(glista) do
			if x.p.Transparency < 0.5 and x.p.Position.Y > -100 then
				for _, q in ipairs(workspace:GetPartsInPart(x.q, op)) do nota(x.q.Name .. " x " .. nombre(q), t) end
				if hvis then for _, c in ipairs(esquinas(x.q.CFrame, x.q.Size)) do if dentroElip(c, hcf, CASC.Size, 0.97) then nota(x.q.Name .. " x HUEVO", t) break end end end
				local b = 1e9 for _, c in ipairs(esquinas(x.q.CFrame, x.q.Size)) do b = math.min(b, c.Y) end
				if b < -0.15 then nota(x.q.Name .. " bajo el piso", t) end
			end
		end
		-- huevo contra el entorno (cuando se mueve)
		if hvis and (t >= 4.6 and t < 28.3) then for _, q in ipairs(workspace:GetPartsInPart(hq, op)) do nota("HUEVO x " .. nombre(q), t) end end
	end
	sondas:Destroy()
	local out = {}
	for _, x in ipairs(lista2) do table.insert(out, string.format("%04.1f-%04.1f %s", x[2][1], x[2][2], x[1])) end
	table.sort(out)
	return out
end
-- cámara: dentro de algo, bajo el piso o tapada
function E.revisarCam()
	local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {SET.Entorno, G, workspace.Terrain}
	local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = {SET.Entorno, G, HUEVO}
	local out = {}
	for i, s in ipairs(SH) do
		for _, u in ipairs({0.05, 0.5, 0.95}) do
			local t = s[1] + (s[2] - s[1]) * u
			E.aplicar(t)
			local cf, fov, idx, pos, tgt = E.camara(t)
			local problema
			if pos.Y < 0.45 then problema = "bajo el piso" end
			local dentro = workspace:GetPartBoundsInRadius(pos, 0.5, op)
			if #dentro > 0 then problema = "dentro de " .. dentro[1]:GetFullName():gsub("Workspace.SetHG.", "") end
			local r = workspace:Raycast(pos, (tgt - pos) * 0.92, rp)
			if r then
				local esSujeto = r.Instance:IsDescendantOf(G) and (r.Position - tgt).Magnitude < 7
				if not esSujeto then problema = (problema and problema .. "; " or "") .. "tapada por " .. r.Instance:GetFullName():gsub("Workspace.SetHG.", "") end
			end
			if problema then table.insert(out, string.format("plano %d t=%.2f %s", i, t, problema)) break end
		end
	end
	return out
end
function E.restaurar()
	for _, d in ipairs(PROPS:GetDescendants()) do if d:IsA("BasePart") and d:GetAttribute("CF0") then d.CFrame = d:GetAttribute("CF0") end end
	CASC.Size = H_SIZE
	local l = CASC:FindFirstChild("Brillo") if l then l.Brightness = 1 l.Range = 16 end
	for p in pairs(G_OFF) do if p.Name:match("^Parpado") then p.Size = V(1.45, 0.35, 0.7) end if p.Name:match("^Pata") or p.Name:match("^Dedo") then p.Transparency = 0 end end
	for _, p in ipairs(TROZOS) do p.Transparency = 0 end
	local f = workspace:FindFirstChild("ActoresHG") if f then f:Destroy() end
end
return E
]===]
m.Parent = RS
local off = {}
for _, s in ipairs(game.ServerScriptService:GetDescendants()) do if s:IsA("Script") and not s.Disabled then s.Disabled = true table.insert(off, s.Name) end end
for _, s in ipairs(SPS:GetDescendants()) do if s:IsA("LocalScript") and s.Name ~= "Rodaje_HG" and not s.Disabled then s.Disabled = true table.insert(off, s.Name) end end
local o = SPS:FindFirstChild("Rodaje_HG") if o then o:Destroy() end
local s = Instance.new("LocalScript") s.Name = "Rodaje_HG"
s.Source = [===[-- Rodaje_HG (LocalScript en StarterPlayerScripts): corre EscenaHG en el cliente y graba con marcas verde/negro.
-- Atributos de prueba: PREVIEW (bool), PREVLIST ("1,5,9"), PREVSEG (s por plano), PREVT (tiempo fijo), MINI (pose de miniatura).
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local Players = game:GetService("Players")
local SG = game:GetService("StarterGui")
local plr = Players.LocalPlayer
local C3 = Color3.fromRGB
pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local function killChar(c) task.defer(function() c:Destroy() end) end
if plr.Character then killChar(plr.Character) end
plr.CharacterAdded:Connect(killChar)
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
pcall(function() game:GetService("UserInputService").MouseIconEnabled = false end)
local gui = Instance.new("ScreenGui") gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 50 gui.Parent = plr:WaitForChild("PlayerGui")
local verde = Instance.new("Frame") verde.Size = UDim2.fromScale(1, 1) verde.BackgroundColor3 = C3(0, 255, 0) verde.BorderSizePixel = 0 verde.Parent = gui
local negro = Instance.new("Frame") negro.Size = UDim2.fromScale(1, 1) negro.BackgroundColor3 = C3(0, 0, 0) negro.BackgroundTransparency = 1 negro.BorderSizePixel = 0 negro.Parent = gui
local E = require(RS:WaitForChild("EscenaHG"))
local Caras = require(RS:WaitForChild("Ep01"):WaitForChild("Caras"))
E.preparar()
local EST = workspace.SetHG.Props.HuevoG.Cascaron.Estallido
local function frame(t)
	E.aplicar(t)
	E.luz(t)
	local cf, fov, idx = E.camara(t)
	local pc = script:GetAttribute("PREVCAM")
	if pc then local v = {} for x in string.gmatch(pc, "[-%d%.]+") do table.insert(v, tonumber(x)) end cf = CFrame.lookAt(Vector3.new(v[1], v[2], v[3]), Vector3.new(v[4], v[5], v[6])) * CFrame.Angles(0, 0, math.rad(90)) fov = 50 end
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = fov
	cam.CFrame = cf
	cam.Focus = cf * CFrame.new(0, 0, -10)
	return idx
end
local parp = 0
task.wait(2)
local T0 = os.clock() + 1.5
print("READY T0 fijado")
local PREV = script:GetAttribute("PREVIEW")
local PLIST = {}
for x in string.gmatch(script:GetAttribute("PREVLIST") or "", "%d+") do table.insert(PLIST, tonumber(x)) end
if #PLIST == 0 then for i = 1, #E.SH do PLIST[i] = i end end
local PSEG = script:GetAttribute("PREVSEG") or 2.5
local etq
if PREV then etq = Instance.new("TextLabel") etq.Size = UDim2.fromOffset(170, 50) etq.Position = UDim2.fromOffset(60, 8) etq.BackgroundColor3 = C3(0, 0, 0) etq.TextColor3 = C3(255, 255, 0) etq.TextScaled = true etq.Font = Enum.Font.GothamBlack etq.ZIndex = 9 etq.Parent = gui end
local lastPrev, lastShot, done, estallo = 0, 0, false, false
RunS.RenderStepped:Connect(function()
	local t = os.clock() - T0
	if t < 0 then verde.BackgroundTransparency = 0 negro.BackgroundTransparency = 1 frame(0) return end
	verde.BackgroundTransparency = 1
	if os.clock() - parp > 2.7 then
		parp = os.clock()
		for _, o in pairs(E.act) do pcall(Caras.parpadear, o.m, true) task.delay(0.12, function() if o.m.Parent then pcall(Caras.parpadear, o.m, false) end end) end
	end
	if PREV then
		local i = PLIST[math.min(#PLIST, math.floor(t / PSEG) + 1)]
		local s = E.SH[i]
		local tt = script:GetAttribute("PREVT") or (s[1] + (s[2] - s[1]) * (script:GetAttribute("PREVU") or 0.6))
		if i ~= lastPrev then lastPrev = i print("PREV", i, tt) end
		if etq then etq.Text = string.format("%d  %.1f", i, tt) end
		frame(tt)
		return
	end
	local tt = math.min(t, E.DUR)
	if tt >= 34.2 and not estallo then estallo = true EST:Emit(70) end
	local idx = frame(tt)
	if idx ~= lastShot then lastShot = idx print(string.format("SHOT %d %.2f %.2f", idx, E.SH[idx][1], E.SH[idx][2])) end
	negro.BackgroundTransparency = t >= E.DUR and 0 or 1
	if t >= E.DUR and not done then done = true print("DONE") end
end)
]===]
s.Parent = SPS
print("INSTALADO mod=" .. #m.Source .. " loc=" .. #s.Source .. " apagados=" .. table.concat(off, ","))
