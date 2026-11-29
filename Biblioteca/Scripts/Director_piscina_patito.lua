-- Director del short "La piscina que escucha" (Script en ServerScriptService/Director_ShortPiscina)
-- Regla: el agua escucha. Max cruza en puntillas, estornuda, cae al agua, despierta a un patito gigante y sale volando al checkpoint.
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local carpeta = RS:WaitForChild("ShortPiscina")
local Planos = require(carpeta:WaitForChild("Planos"))
local Caras = require(carpeta:WaitForChild("Caras"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
Players.CharacterAutoLoads = false
local V = Vector3.new
local C3 = Color3.fromRGB
local T0 = math.huge
local function ahora() if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end
local rng = Random.new(11)
local SET = workspace:WaitForChild("PiscinaSet")

-- ===== marcas =====
local AGUA_Y = -0.2
local DECK = 0.6
local TILE = 0.25
local ZM = V(0, 0, 1) -- Max mira hacia la piscina (+z)
local CIELO = V(56, 19, 99.5)
local LAND = V(56, DECK, 100.5)
local EDGE = V(56, DECK, 104.1)
local T = {V(55, TILE, 108.5), V(57.5, TILE, 113), V(55, TILE, 117.5), V(57.5, TILE, 122), V(56, TILE, 126.5)}
local W1 = V(55.5, AGUA_Y - 3.6, 129.0) -- flotando
local W2 = V(55.5, AGUA_Y - 3.6, 127.6) -- empujado por la ola
local CAIDA = V(56, DECK, 152.0)
local PAD = V(56, 0.9, 155.2)
local DX, DZ = 54, 141 -- centro del cuerpo del patito
local CARTEL = V(51.5, 6.2, 104.4)

-- ===== preparación =====
for _, n in ipairs({"Actores", "PropsShort"}) do local x = workspace:FindFirstChild(n) if x then x:Destroy() end end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local Pf = Instance.new("Folder") Pf.Name = "PropsShort" Pf.Parent = workspace
local ANIM = {idle = 180435571, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, jump = 125750702, fall = 180436148, swim = 180426354}
local act = {}
local function preparar(nombre)
	local m = SS.Reparto[nombre]:Clone()
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = (p == hrp) p.CanCollide = false end end
	local cf, size = m:GetBoundingBox()
	local alt = hrp.Position.Y - (cf.Position.Y - size.Y / 2)
	m.Parent = A
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local tracks = {}
	for k, id in pairs(ANIM) do
		local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id
		local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
		if ok and tr then tracks[k] = tr end
	end
	Caras.crear(m)
	local o = {m = m, hrp = hrp, alt = alt, tracks = tracks}
	act[nombre] = o
	return o
end
preparar("Max")
local function anim(n, nombre, loop)
	local o = act[n] if not o then return end
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	local tr = nombre and o.tracks[nombre]
	if tr then tr.Looped = (loop ~= false) tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) o.actual = tr end
end
local function cara(n, e) local o = act[n] if o then Caras.poner(o.m, e) end end

-- ===== utilidades =====
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function arcoAt(p0, p1, h, t0, dur, mira, t)
	local k = math.clamp((t - t0) / dur, 0, 1)
	local p = p0:Lerp(p1, k) + V(0, 4 * h * k * (1 - k), 0)
	local m = mira or (p1 - p0) * V(1, 0, 1)
	if m.Magnitude < 0.01 then m = V(0, 0, 1) end
	return CFrame.lookAt(p, p + m.Unit), k
end
local function fijo(pos, mira) return CFrame.lookAt(pos, pos + mira) end
local function parte(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = false x.CanQuery = false x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local function splash(pos, n, f)
	local p = parte(Pf, "Splash", V(1, 1, 1), CFrame.new(pos), C3(255, 255, 255)) p.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(C3(255, 255, 255), C3(150, 220, 255))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9 * (f or 1)), NumberSequenceKeypoint.new(1, 0.2)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 1)})
	e.Speed = NumberRange.new(14 * (f or 1), 30 * (f or 1)) e.SpreadAngle = Vector2.new(35, 35) e.EmissionDirection = Enum.NormalId.Top
	e.Acceleration = V(0, -70, 0) e.Lifetime = NumberRange.new(0.7, 1.2) e.Rate = 0 e.LightEmission = 0.35 e.Drag = 0.5
	e.Parent = p e:Emit(n)
	task.delay(3, function() p:Destroy() end)
end
-- burbujas (emisor que se prende y apaga)
local function burbujero(pos, tam)
	local p = parte(Pf, "Burbujas", V(tam, 0.2, tam), CFrame.new(pos), C3(255, 255, 255)) p.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(C3(230, 250, 255)) e.LightEmission = 0.5
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.5)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
	e.Speed = NumberRange.new(1, 3) e.EmissionDirection = Enum.NormalId.Top e.SpreadAngle = Vector2.new(25, 25)
	e.Lifetime = NumberRange.new(0.4, 0.8) e.Rate = 0 e.Parent = p
	return e
end
local burb1 = burbujero(V(56, AGUA_Y - 0.1, 129), 3)
local burb2 = burbujero(V(DX, AGUA_Y - 0.1, 134), 7)
-- ondas en el agua: anillos que crecen y se desvanecen
local ondas = {}
local function onda(pos, t0, dur, maxD)
	local p = parte(Pf, "Onda", V(0.08, 1, 1), CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), C3(220, 250, 255), Enum.Material.Neon, Enum.PartType.Cylinder)
	p.Transparency = 1 p.CastShadow = false
	table.insert(ondas, {p = p, pos = pos, t0 = t0, dur = dur, d = maxD})
end
local function ondaRing(pos, t0, dur, maxD) -- anillo hueco = dos cilindros (uno tapa al otro con el color del agua)
	onda(pos, t0, dur, maxD)
end
for _, q in ipairs({
	{V(56, AGUA_Y + 0.04, 108.5), 7.05, 1.2, 9}, {V(56, AGUA_Y + 0.04, 109), 8.35, 1.5, 15},
	{V(57.5, AGUA_Y + 0.04, 122), 17.0, 1.3, 12}, {V(57.5, AGUA_Y + 0.04, 122), 17.35, 1.4, 16},
	{V(55.5, AGUA_Y + 0.04, 129), 28.2, 1.4, 20}, {V(55.5, AGUA_Y + 0.04, 129), 28.55, 1.5, 26}, {V(55.5, AGUA_Y + 0.04, 129), 28.9, 1.6, 32},
	{V(DX, AGUA_Y + 0.04, 136), 38.0, 1.4, 26}, {V(DX, AGUA_Y + 0.04, 136), 38.4, 1.6, 34}, {V(DX, AGUA_Y + 0.04, 138), 41.0, 1.3, 24},
}) do ondaRing(q[1], q[2], q[3], q[4]) end

-- ===== el patito gigante =====
local AM, NA, BL = C3(255, 214, 40), C3(255, 140, 30), C3(255, 255, 255)
local pato = Instance.new("Model") pato.Name = "Pato" pato.Parent = Pf
local piezasPato = {}
local function pp(n, s, rel, c, mat, shape)
	local x = parte(pato, n, s, rel, c, mat, shape)
	table.insert(piezasPato, {p = x, rel = rel, s = s})
	return x
end
local Hd = CFrame.new(0, 6.5, -5) -- cabeza relativa al cuerpo
local cuerpo = pp("Cuerpo", V(14, 10, 12), CFrame.new(), AM, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
pp("Cola", V(6, 4, 4.5), CFrame.new(0, 3, 6.2) * CFrame.Angles(math.rad(35), 0, 0), AM, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
local alaI = pp("AlaI", V(2.4, 6, 8), CFrame.new(-6.6, 0.8, 1) * CFrame.Angles(0, 0, math.rad(-12)), C3(250, 200, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
local alaD = pp("AlaD", V(2.4, 6, 8), CFrame.new(6.6, 0.8, 1) * CFrame.Angles(0, 0, math.rad(12)), C3(250, 200, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
pp("Cabeza", V(9, 9, 9), Hd, AM, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
for i, x in ipairs({-0.9, 0, 0.9}) do pp("Copete" .. i, V(1.3, 1.6, 1.3), Hd * CFrame.new(x, 4.6, 0.5) * CFrame.Angles(0, 0, math.rad(x * -25)), AM, Enum.Material.SmoothPlastic, Enum.PartType.Ball) end
pp("Pico", V(5, 1.7, 4), Hd * CFrame.new(0, -0.6, -4.4), NA, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
pp("PicoBajo", V(4.2, 1.1, 3.2), Hd * CFrame.new(0, -1.4, -4.0), C3(235, 110, 25), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
local ojos = {}
for i, x in ipairs({-1.7, 1.7}) do
	local o = pp("Ojo" .. i, V(2.2, 2.4, 1.4), Hd * CFrame.new(x, 1.6, -3.7), C3(20, 20, 28), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	local b = pp("Brillo" .. i, V(0.75, 0.75, 0.4), Hd * CFrame.new(x + 0.35, 2.15, -4.3), BL, Enum.Material.Neon, Enum.PartType.Ball)
	table.insert(ojos, {o, b})
end
for _, x in ipairs({-2.9, 2.9}) do pp("Cachete", V(1.8, 1.1, 0.6), Hd * CFrame.new(x, -0.4, -3.6), C3(255, 150, 170), Enum.Material.SmoothPlastic, Enum.PartType.Ball) end
pato.PrimaryPart = cuerpo
local function patoY(t)
	if t < 30.4 then return -60 end
	if t < 32.6 then return -22 + 14 * suave((t - 30.4) / 2.2) end
	if t < 38.0 then return -8 + 0.12 * math.sin(t * 2) end
	if t < 39.3 then local k = (t - 38.0) / 1.3 return -8 + 9.5 * (1 - (1 - k) ^ 3) end
	return 1.5 + 0.25 * math.sin(t * 2.2)
end
local function patoCF(t)
	local y = patoY(t)
	local inclina = 0
	if t >= 36.0 and t < 37.6 then inclina = math.rad(14) * math.sin((t - 36.0) / 1.6 * math.pi) end -- ladea la cabeza, curioso
	local balanceo = (t >= 39.3) and math.rad(3) * math.sin(t * 1.6) or 0
	return CFrame.new(DX, y, DZ) * CFrame.Angles(0, 0, inclina + balanceo)
end
-- pluma amarilla (pista: es del patito)
local pluma = Instance.new("Model") pluma.Name = "Pluma" pluma.Parent = Pf
local plC = parte(pluma, "Pluma", V(0.22, 1.1, 0.45), CFrame.new(0, -60, 0), C3(255, 220, 60), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
local plT = parte(pluma, "Tallo", V(0.06, 0.6, 0.06), CFrame.new(0, -60.7, 0), C3(240, 240, 220))
pluma.PrimaryPart = plC
-- anillo de reaparición
local anillo = parte(Pf, "Anillo", V(0.3, 1, 1), CFrame.new(0, -50, 0), C3(120, 255, 160), Enum.Material.Neon, Enum.PartType.Cylinder)
anillo.Transparency = 1
-- baldosa 4 (cruje)
local B4 = SET.Baldosas:FindFirstChild("B4") local Bo4 = SET.Baldosas:FindFirstChild("Borde4")
local B4cf, Bo4cf = B4 and B4.CFrame, Bo4 and Bo4.CFrame
local agua = SET.Vaso.Agua local aguaCF = agua.CFrame

-- ===== Max =====
local F = {}
local HOPS = {{10.6, 11.4, EDGE, T[1]}, {12.2, 13.0, T[1], T[2]}, {13.8, 14.6, T[2], T[3]}, {15.4, 16.2, T[3], T[4]}, {18.8, 19.6, T[4], T[5]}}
local function nadar(base, mira, t) return fijo(V(base.X, AGUA_Y - 3.6 + 0.12 * math.sin(t * 2.4), base.Z), mira) end
local function lerpMira(a, b, k) local m = a:Lerp(b, suave(k)) if m.Magnitude < 0.01 then return b end return m.Unit end
F.Max = function(t)
	if t < 0.5 then
		local k = math.clamp(t / 0.5, 0, 1)
		return fijo(CIELO:Lerp(LAND, k * k), ZM)
	elseif t < 2.9 then
		local aCartel = ((CARTEL - LAND) * V(1, 0, 1)).Unit
		local m = ZM
		if t >= 0.9 and t < 1.3 then m = lerpMira(ZM, aCartel, (t - 0.9) / 0.4)
		elseif t >= 1.3 and t < 2.3 then m = aCartel
		elseif t >= 2.3 and t < 2.7 then m = lerpMira(aCartel, ZM, (t - 2.3) / 0.4) end
		return fijo(LAND, m)
	elseif t < 4.4 then
		local k = suave((t - 2.9) / 1.5)
		return fijo(LAND:Lerp(EDGE, k) + V(0, 0.12 * math.abs(math.sin(t * 9)), 0), ZM)
	elseif t < 10.6 then
		local y = 0
		for _, tap in ipairs({7.0, 8.3}) do if t >= tap - 0.15 and t < tap then y = 0.3 * (t - tap + 0.15) / 0.15 end end
		local cf = fijo(EDGE + V(0, y, 0), ZM)
		if t >= 4.6 and t < 7.0 then cf = cf * CFrame.Angles(math.rad(-10) * suave((t - 4.6) / 0.5), 0, 0) end
		return cf
	end
	for i, h in ipairs(HOPS) do
		if t < h[1] then return fijo(h[3], ZM) end
		if t < h[2] then
			local cf, k = arcoAt(h[3], h[4], 0.9, h[1], h[2] - h[1], ZM, t)
			return cf * CFrame.Angles(math.rad(-8) * math.sin(k * math.pi), 0, 0)
		end
		if i == 4 and t < 18.8 then -- en la baldosa que cruje: tiembla
			local j = (t >= 17.0 and t < 17.9) and 0.06 * math.sin(t * 60) or 0
			return fijo(h[4] + V(j, 0, 0), ZM)
		end
	end
	if t < 24.4 then return fijo(T[5], ZM) end
	if t < 27.3 then -- inhala: se echa para atrás de a poco ("ah... ah...")
		local k = (t - 24.4) / 2.9
		local ang = math.rad(22) * suave(k) + math.rad(3) * math.sin(k * 14)
		return fijo(T[5], ZM) * CFrame.Angles(ang, 0, 0)
	end
	if t < 27.5 then return fijo(T[5], ZM) * CFrame.Angles(math.rad(22 - 50 * (t - 27.3) / 0.2), 0, 0) end
	if t < 28.2 then
		local cf, k = arcoAt(T[5], W1 + V(0, -1.5, 0), 1.6, 27.5, 0.7, ZM, t)
		return cf * CFrame.Angles(-k * math.pi * 1.4, 0, 0)
	end
	if t < 28.9 then -- sale a la superficie mirando hacia la entrada
		local k = suave((t - 28.2) / 0.7)
		return fijo(V(W1.X, AGUA_Y - 7 + 3.4 * k, W1.Z), -ZM)
	end
	if t < 33.0 then return nadar(W1, -ZM, t) end
	if t < 33.8 then -- se da vuelta despacito
		local a = math.pi * suave((t - 33.0) / 0.8)
		return nadar(W1, V(-math.sin(a), 0, -math.cos(a)), t)
	end
	if t < 38.0 then
		local cf = nadar(W1, ZM, t)
		if t >= 36.8 and t < 37.2 then cf = cf + V(0, -0.35 * math.sin((t - 36.8) / 0.4 * math.pi), 0) end -- traga saliva
		return cf
	end
	if t < 39.3 then -- la ola del patito lo empuja
		local k = suave((t - 38.0) / 1.3)
		return nadar(W1:Lerp(W2, k), ZM, t) + V(0, 0.6 * math.sin(k * math.pi), 0)
	end
	if t < 41.2 then return nadar(W2, ZM, t) end
	if t < 44.3 then -- ¡SQUEAK! sale volando por encima del patito
		local cf, k = arcoAt(V(W2.X, AGUA_Y - 3.6, W2.Z), CAIDA, 18, 41.2, 3.1, ZM, t)
		return cf * CFrame.Angles(-k * math.pi * 4, 0, 0)
	end
	return fijo(CAIDA, ZM)
end
local function fMax2(t) -- el Max que reaparece en el checkpoint
	local m = -ZM
	if t >= 48.6 then m = ((V(DX, 0, DZ) - PAD) * V(1, 0, 1)).Unit end
	if t >= 52.0 then m = -ZM end
	local cf = fijo(PAD, m)
	if t >= 46.0 and t < 46.6 then cf = cf * CFrame.Angles(0, math.rad(14) * math.sin((t - 46.0) / 0.6 * math.pi * 4), 0) end -- se sacude el casco
	return cf
end
act.Max.f = F.Max

-- ===== props por cuadro =====
local caidaPiezas = false
local function props(t)
	-- patito
	local pcf = patoCF(t)
	local squash = (t >= 40.9 and t < 41.5) and math.sin((t - 40.9) / 0.6 * math.pi) or 0
	local parpadeo = (t >= 35.2 and t < 35.35) or (t >= 37.0 and t < 37.15) or (t >= 44.0 and t < 44.15) or (t >= 49.8 and t < 49.95)
	for _, q in ipairs(piezasPato) do
		local rel = q.rel
		if q.p == alaD and t >= 48.6 and t < 50.8 then -- saluda con el ala
			rel = rel * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, 0, math.rad(45 + 25 * math.sin((t - 48.6) * 9))) * CFrame.new(0, -2.5, 0)
		end
		if squash > 0 then
			rel = CFrame.new(rel.Position * V(1 + 0.12 * squash, 1 - 0.22 * squash, 1 + 0.1 * squash)) * (rel - rel.Position)
			if q.p == cuerpo then q.p.Size = q.s * V(1 + 0.15 * squash, 1 - 0.2 * squash, 1 + 0.12 * squash) end
		elseif q.p == cuerpo then q.p.Size = q.s end
		q.p.CFrame = pcf * rel
	end
	for _, oj in ipairs(ojos) do
		oj[1].Size = parpadeo and V(2.2, 0.25, 1.4) or V(2.2, 2.4, 1.4)
		oj[2].Transparency = parpadeo and 1 or 0
	end
	-- pluma
	local mh = act.Max and act.Max.m:FindFirstChild("Head")
	if t >= 19.8 and t < 25.5 and mh then
		local nariz = mh.Position + mh.CFrame.LookVector * 0.75 + V(0, -0.15, 0)
		local inicio = V(60.5, 4.2, 131.5)
		local p
		if t < 22.0 then
			local k = suave((t - 19.8) / 2.2)
			p = inicio:Lerp(nariz, k) + V(math.sin(t * 3) * 0.6 * (1 - k), math.sin(t * 2.3) * 0.4 * (1 - k), 0)
		elseif t < 23.8 then
			p = nariz + V(math.sin(t * 22) * 0.12, math.sin(t * 17) * 0.08, 0)
		else
			local k = suave((t - 23.8) / 1.7)
			p = nariz:Lerp(V(52, 8, 124), k)
		end
		local cf = CFrame.new(p) * CFrame.Angles(math.sin(t * 5) * 0.6, t * 2, math.rad(70))
		plC.CFrame = cf plT.CFrame = cf * CFrame.new(0, -0.7, 0)
	else
		plC.CFrame = CFrame.new(60.5, 4.2, 131.5) plT.CFrame = CFrame.new(60.5, 3.5, 131.5)
		if t >= 25.5 then plC.CFrame = CFrame.new(0, -60, 0) plT.CFrame = CFrame.new(0, -61, 0) end
	end
	-- baldosa que cruje
	if B4 then
		local r = (t >= 17.0 and t < 17.9) and math.rad(4) * math.sin((t - 17.0) * 40) * (1 - (t - 17.0) / 0.9) or 0
		B4.CFrame = B4cf * CFrame.Angles(r, 0, r * 0.6) Bo4.CFrame = Bo4cf * CFrame.Angles(r, 0, r * 0.6)
	end
	-- el agua "escucha": tiembla un poquito
	local tiembla = 0
	if t >= 7.0 and t < 10.0 then tiembla = 0.05 * math.sin(t * 30) * (1 - (t - 7.0) / 3) end
	if t >= 30.4 and t < 33.0 then tiembla = 0.06 * math.sin(t * 25) end
	agua.CFrame = aguaCF + V(0, tiembla, 0)
	-- burbujas
	burb1.Rate = (t >= 4.8 and t < 6.8) and 25 or 0
	burb2.Rate = (t >= 30.0 and t < 32.8) and 90 or ((t >= 37.6 and t < 38.4) and 160 or 0)
	-- ondas
	for _, o in ipairs(ondas) do
		local k = (t - o.t0) / o.dur
		if k >= 0 and k <= 1 then
			local d = 1 + o.d * (1 - (1 - k) ^ 2)
			o.p.Size = V(0.08, d, d) o.p.CFrame = CFrame.new(o.pos) * CFrame.Angles(0, 0, math.pi / 2)
			o.p.Transparency = 0.55 + 0.45 * k
		else o.p.Transparency = 1 end
	end
	-- anillo del respawn
	local ka = (t - 45.6) / 0.7
	if ka >= 0 and ka <= 1 then anillo.Transparency = 0.15 + 0.85 * ka local s = 2 + ka * 9 anillo.Size = V(0.3, s, s) anillo.CFrame = CFrame.new(PAD + V(0, 0.2 + ka * 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	else anillo.Transparency = 1 end
end

-- ===== eventos =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
ev(-99, function() anim("Max", "fall") cara("Max", "sorpresa") end)
ev(0.5, function() anim("Max", "idle") cara("Max", "sorpresa") end)
ev(0.95, function() cara("Max", "sospecha") end)
ev(1.6, function() anim("Max", "point", false) cara("Max", "decidido") end)
ev(2.3, function() anim("Max", "idle") cara("Max", "feliz") end)
ev(4.6, function() cara("Max", "normal") end)
ev(5.4, function() cara("Max", "sospecha") end)
ev(7.05, function() cara("Max", "sorpresa") end)
ev(7.7, function() cara("Max", "sospecha") end)
ev(8.35, function() cara("Max", "sorpresa") end)
ev(9.4, function() cara("Max", "decidido") end)
ev(10.6, function() cara("Max", "decidido") end)
ev(12.0, function() cara("Max", "normal") end)
ev(17.0, function() cara("Max", "miedo") end)
ev(18.4, function() cara("Max", "preocupado") end)
ev(19.6, function() cara("Max", "feliz") end)
ev(20.6, function() cara("Max", "sospecha") end)
ev(22.0, function() cara("Max", "sorpresa") end)
ev(23.0, function() cara("Max", "preocupado") end)
ev(24.4, function() cara("Max", "sorpresa") end)
ev(25.8, function() cara("Max", "preocupado") end)
ev(26.7, function() cara("Max", "sorpresa") end)
ev(27.35, function() cara("Max", "miedo") splash(T[5] + V(0, 4.6, 1.2), 25, 0.35) end)
ev(27.5, function() anim("Max", "fall") end)
ev(28.2, function() splash(W1 + V(0, 3.6, 0), 120, 1.5) end)
ev(28.9, function() anim("Max", "swim") cara("Max", "sorpresa") end)
ev(29.3, function() local h = act.Max.m.Head splash(h.Position - ZM * 0.8 + V(0, 0.1, 0), 20, 0.45) cara("Max", "feliz") end)
ev(30.6, function() cara("Max", "normal") end)
ev(32.7, function() cara("Max", "sospecha") end)
ev(33.9, function() cara("Max", "miedo") end)
ev(36.0, function() cara("Max", "preocupado") end)
ev(38.0, function() splash(V(DX, AGUA_Y + 0.5, 134), 160, 1.8) cara("Max", "miedo") end)
ev(39.4, function() cara("Max", "sorpresa") end)
ev(39.9, function() cara("Max", "feliz") anim("Max", "laugh") end)
ev(40.9, function() cara("Max", "sorpresa") end)
ev(41.1, function() splash(V(DX, AGUA_Y + 1, 132), 140, 1.6) splash(V(W2.X, AGUA_Y + 0.5, W2.Z), 60, 1.1) anim("Max", "fall") end)
ev(42.0, function() cara("Max", "feliz") end)
ev(44.3, function() -- aterriza y se desarma en piezas
	local o = act.Max o.f = nil
	splash(CAIDA + V(0, 0.4, 0), 40, 0.6)
	for _, d in ipairs(o.m:GetDescendants()) do if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end end
	for _, d in ipairs(o.m:GetDescendants()) do
		if d:IsA("BasePart") and d ~= o.hrp then
			d.Anchored = false d.CanCollide = d.Transparency < 1
			d.AssemblyLinearVelocity = V(rng:NextNumber(-9, 9), rng:NextNumber(12, 22), rng:NextNumber(-6, 9))
			d.AssemblyAngularVelocity = V(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8))
		end
	end
	o.hrp.Transparency = 1
end)
ev(45.6, function()
	if act.Max then act.Max.m:Destroy() act.Max = nil end
	local o = preparar("Max") o.f = fMax2
	anim("Max", "idle") cara("Max", "sorpresa")
end)
ev(46.0, function() cara("Max", "decidido") end)
ev(46.7, function() anim("Max", "cheer", false) cara("Max", "feliz") end)
ev(48.6, function() anim("Max", "idle") cara("Max", "feliz") end)
ev(49.2, function() anim("Max", "wave") end)
ev(50.3, function() anim("Max", "laugh") end)
ev(52.0, function() anim("Max", "point", false) cara("Max", "feliz") end)
ev(53.6, function() anim("Max", "idle") cara("Max", "sospecha") end)
ev(54.6, function() anim("Max", "wave") cara("Max", "feliz") end)
table.sort(eventos, function(a, b) return a.t < b.t end)

-- ===== reloj =====
local siguiente, plano = 1, 0
local hecho = false
local ultimoParpadeo = 0
RunService.Heartbeat:Connect(function()
	local t = ahora()
	while siguiente <= #eventos and t >= eventos[siguiente].t do
		local e = eventos[siguiente] siguiente = siguiente + 1
		local ok, err = pcall(e.fn) if not ok then warn("Evento " .. e.t .. ": " .. tostring(err)) end
	end
	local ok, err = pcall(props, t)
	if not ok then warn("props: " .. tostring(err)) end
	for n, o in pairs(act) do
		if o.f and o.hrp.Parent and o.hrp.Anchored then o.hrp.CFrame = o.f(t) + V(0, o.alt, 0) end
	end
	if t >= 0 then
		local P = Planos.planos
		while plano < #P and t >= P[plano + 1].t0 do
			plano = plano + 1
			Cue:FireAllClients(plano)
			print(string.format("SHOT %d %.2f %.2f", plano, P[plano].t0, P[plano].t1))
		end
		if t >= Planos.total and not hecho then hecho = true print("DONE") end
		if t - ultimoParpadeo > 2.7 then
			ultimoParpadeo = t
			for _, o in pairs(act) do if o.m.Parent and o.f and (o.m:GetAttribute("Expr") ~= "sospecha") then Caras.parpadear(o.m, true) task.delay(0.12, function() if o.m.Parent then Caras.parpadear(o.m, false) end end) end end
		end
	end
end)

Listo.OnServerEvent:Connect(function()
	if T0 == math.huge then
		T0 = workspace:GetServerTimeNow() + 1.0
		workspace:SetAttribute("T0Short", T0)
		print("READY T0 fijado")
	end
end)
