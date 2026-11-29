-- Director del short "Max at every IQ level" (Script en ServerScriptService/Director_ShortIQ)
-- Sin caras dibujadas: Max usa la cara por defecto de Roblox (rbxasset://textures/face.png).
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local carpeta = RS:WaitForChild("ShortIQ")
local Planos = require(carpeta:WaitForChild("Planos"))
local Listo, Cue = carpeta:WaitForChild("Listo"), carpeta:WaitForChild("Cue")
Players.CharacterAutoLoads = false
local V = Vector3.new
local C3 = Color3.fromRGB
local T0 = math.huge
local function ahora() if T0 == math.huge then return -10 end return workspace:GetServerTimeNow() - T0 end
local rng = Random.new(7)
local O = V(0, 70, 0)
local OB = workspace:WaitForChild("ObbyIQ")
local ZM = V(0, 0, 1)
local function R(x, y, z) return O + V(x, y, z) end

-- ===== marcas =====
local S1, E1, L1 = R(0, 0, -8), R(0, 0, -0.6), R(0, -1, 6)
local S2 = R(-6, 0, -1)
local PK = {R(-6, 0, 5), R(-3, 0, 10), R(-6, 0, 15), R(-3, 0, 20), R(-4, 0, 26.5)}
local S3, F3 = R(6, 0, -1.5), R(6, 0, 27)
local S4, E4, H4 = R(0, 0, -4), R(0, 0, -0.6), R(0, -3, 6)

-- ===== preparación =====
for _, n in ipairs({"Actores", "PropsShort"}) do local x = workspace:FindFirstChild(n) if x then x:Destroy() end end
local A = Instance.new("Folder") A.Name = "Actores" A.Parent = workspace
local Pf = Instance.new("Folder") Pf.Name = "PropsShort" Pf.Parent = workspace
local ANIM = {idle = 180435571, cheer = 129423030, point = 128853357, wave = 128777973, laugh = 129423131, dance = 182435998, jump = 125750702, fall = 180436148, walk = 180426354}
local act = {}
local function caraRoblox(m)
	local h = m:FindFirstChild("Head") if not h then return end
	for _, d in ipairs(h:GetChildren()) do if d:IsA("SurfaceGui") then d:Destroy() end end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and string.find(string.lower(d.Name), "cara") then d:Destroy() end end
	if not h:FindFirstChildOfClass("Decal") then
		local dc = Instance.new("Decal") dc.Name = "face" dc.Face = Enum.NormalId.Front dc.Texture = "rbxasset://textures/face.png" dc.Parent = h
	end
end
local CUERPO = {Head = 1, Torso = 1, ["Left Arm"] = 1, ["Right Arm"] = 1, ["Left Leg"] = 1, ["Right Leg"] = 1, HumanoidRootPart = 1}
local function sacarLlave(m) -- separa la llave de la espalda para que no se meta en el cuerpo
	local torso = m:FindFirstChild("Torso") if not torso then return end
	local cand, zmin = {}, math.huge
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and string.find(string.lower(p.Name), "llave") then
			local lp = torso.CFrame:ToObjectSpace(p.CFrame)
			if lp.Position.Z > 0.2 then
				table.insert(cand, p)
				local s = p.Size / 2
				for _, sx in ipairs({-1, 1}) do for _, sy in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
					local c = (lp * CFrame.new(sx * s.X, sy * s.Y, sz * s.Z)).Position
					if c.Z < zmin then zmin = c.Z end
				end end end
			end
		end
	end
	if #cand == 0 then return end
	local dz = 0.58 - zmin
	local mango = m:FindFirstChild("LlaveMango", true) or cand[1]
	local ml = torso.CFrame:ToObjectSpace(mango.CFrame)
	local sz = mango.Size
	local ax = (sz.X >= sz.Y and sz.X >= sz.Z) and ml.RightVector or ((sz.Y >= sz.Z) and ml.UpVector or ml.LookVector)
	local phi = math.atan2(ax.Y, ax.X) % math.pi
	local rot = ((phi < math.pi / 2) and math.rad(72) or math.rad(108)) - phi
	local cen = ml.Position * Vector3.new(1, 1, 0)
	local T = CFrame.new(-cen.X, 0, dz) * CFrame.new(cen) * CFrame.Angles(0, 0, rot) * CFrame.new(-cen)
	for _, p in ipairs(cand) do
		for _, w in ipairs(m:GetDescendants()) do if (w:IsA("JointInstance") or w:IsA("WeldConstraint")) and (w.Part0 == p or w.Part1 == p) then w:Destroy() end end
		p.CFrame = torso.CFrame * T * torso.CFrame:ToObjectSpace(p.CFrame)
		local wc = Instance.new("WeldConstraint") wc.Part0 = torso wc.Part1 = p wc.Parent = p
	end
	if not workspace:GetAttribute("LlaveLog") then workspace:SetAttribute("LlaveLog", true) print("LLAVE movida", #cand, string.format("%.2f %.0f", dz, math.deg(rot))) end
end
local function preparar(nombre)
	local m = SS.Reparto[nombre]:Clone()
	caraRoblox(m)
	sacarLlave(m)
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
	local o = {m = m, hrp = hrp, alt = alt, tracks = tracks}
	act[nombre] = o
	return o
end
local function anim(n, nombre, loop)
	local o = act[n] if not o then return end
	if o.actual then o.actual:Stop(0.15) o.actual = nil end
	local tr = nombre and o.tracks[nombre]
	if tr then tr.Looped = (loop ~= false) tr.Priority = Enum.AnimationPriority.Action tr:Play(0.15) o.actual = tr end
end

-- ===== utilidades =====
local function suave(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function fijo(pos, mira) return CFrame.lookAt(pos, pos + (mira or ZM)) end
local function arcoAt(p0, p1, h, t0, dur, t)
	local k = math.clamp((t - t0) / dur, 0, 1)
	local p = p0:Lerp(p1, k) + V(0, 4 * h * k * (1 - k), 0)
	local m = (p1 - p0) * V(1, 0, 1)
	if m.Magnitude < 0.01 then m = ZM end
	return CFrame.lookAt(p, p + m.Unit), k
end
local function corre(a, b, t0, t1, t)
	local p = a:Lerp(b, math.clamp((t - t0) / (t1 - t0), 0, 1))
	return fijo(p + V(0, 0.15 * math.abs(math.sin(t * 12)), 0))
end
local function parte(par, n, s, cf, c, mat, shape)
	local x = Instance.new("Part") x.Name = n x.Size = s x.CFrame = cf x.Anchored = true x.CanCollide = false x.CanQuery = false x.Color = c
	x.Material = mat or Enum.Material.SmoothPlastic x.TopSurface = Enum.SurfaceType.Smooth x.BottomSurface = Enum.SurfaceType.Smooth
	if shape then x.Shape = shape end
	x.Parent = par return x
end
local function chispas(pos, n)
	local p = parte(Pf, "Chispas", V(1, 1, 1), CFrame.new(pos), C3(255, 255, 255)) p.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(C3(255, 230, 90), C3(255, 90, 20))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0.1)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
	e.Speed = NumberRange.new(14, 30) e.SpreadAngle = Vector2.new(40, 40) e.EmissionDirection = Enum.NormalId.Top
	e.Acceleration = V(0, -50, 0) e.Lifetime = NumberRange.new(0.6, 1.1) e.Rate = 0 e.LightEmission = 0.8
	e.Parent = p e:Emit(n)
	task.delay(3, function() p:Destroy() end)
end

-- ===== props =====
local lava = {}
for _, t in ipairs(OB.Lava:GetChildren()) do
	local zi = tonumber(string.match(t.Name, "L(%d+)_")) or 1
	local xi = tonumber(string.match(t.Name, "_(%d+)")) or 1
	table.insert(lava, {p = t, d = 26.8 + (zi - 1) * 0.24 + math.abs(xi - 3) * 0.06, fx = t:GetChildren(), fase = rng:NextNumber(0, 6)})
end
local tablas = {}
for k = 1, 6 do local b = OB.Puente:FindFirstChild("Tabla" .. k) if b then table.insert(tablas, {p = b, cf = b.CFrame, s = b.Size, t = 17.8 + (k - 1) * 0.27}) end end
local selBox = Instance.new("SelectionBox") selBox.Name = "SeleccionStudio" selBox.Adornee = OB.SelArea
selBox.Color3 = C3(13, 105, 172) selBox.LineThickness = 0.12 selBox.SurfaceColor3 = C3(13, 105, 172) selBox.SurfaceTransparency = 1 selBox.Visible = false selBox.Parent = Pf
local mov = Instance.new("Handles") mov.Name = "MoverStudio" mov.Adornee = OB.SelArea mov.Style = Enum.HandlesStyle.Movement mov.Color3 = C3(13, 105, 172) mov.Visible = false mov.Parent = Pf
local anillo = parte(Pf, "Anillo", V(0.3, 1, 1), CFrame.new(0, -50, 0), C3(120, 255, 160), Enum.Material.Neon, Enum.PartType.Cylinder)
anillo.Transparency = 1
local RESP = {7.6, 32.0}

local function props(t)
	-- lava: pulso y borrado del ∞ IQ
	for _, q in ipairs(lava) do
		local oculta = t >= q.d and t < 32.0
		local k = oculta and math.clamp((t - q.d) / 0.25, 0, 1) or 0
		q.p.Transparency = k
		q.p.CanCollide = not oculta
		local pul = 0.5 + 0.5 * math.sin(t * 3 + q.fase)
		q.p.Color = C3(255, 100 + 50 * pul, 25 + 20 * pul)
		for _, f in ipairs(q.fx) do if f:IsA("Fire") or f:IsA("PointLight") then f.Enabled = not oculta end end
	end
	-- puente del 1000 IQ
	for _, b in ipairs(tablas) do
		local vis = t >= b.t and t < 24.0
		local k = vis and suave((t - b.t) / 0.18) or 0
		b.p.Transparency = vis and 0 or 1
		b.p.Size = b.s * math.max(k, 0.05)
		b.p.CFrame = b.cf * CFrame.new(0, (1 - k) * 1.5, 0)
		local sp = b.p:FindFirstChildOfClass("Sparkles") if sp then sp.Enabled = vis and t < b.t + 0.5 end
	end
	-- selección estilo Studio
	local sel = t >= 24.8 and t < 32.0
	selBox.Visible = sel mov.Visible = sel and t < 26.8
	-- anillo de respawn
	local hay = false
	for _, r0 in ipairs(RESP) do
		local ka = (t - r0) / 0.7
		if ka >= 0 and ka <= 1 then
			hay = true anillo.Transparency = 0.15 + 0.85 * ka local s = 2 + ka * 9 anillo.Size = V(0.3, s, s)
			anillo.CFrame = CFrame.new(S1 + V(0, 0.2 + ka * 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end
	if not hay then anillo.Transparency = 1 end
end

-- ===== Max =====
local HOPS = {{9.3, 9.9, S2, PK[1]}, {10.3, 10.9, PK[1], PK[2]}, {11.3, 11.9, PK[2], PK[3]}, {12.2, 12.8, PK[3], PK[4]}, {13.0, 13.7, PK[4], PK[5]}}
local function FM(t)
	-- 1 IQ
	if t < 3.3 then return fijo(S1) end
	if t < 4.6 then return corre(S1, E1, 3.3, 4.6, t) end
	if t < 5.0 then return fijo(E1 + V(0.05 * math.sin(t * 50), 0, 0)) * CFrame.Angles(math.rad(-6), 0, 0) end
	if t < 5.9 then local cf, k = arcoAt(E1, L1, 3, 5.0, 0.9, t) return cf * CFrame.Angles(-k * math.pi * 0.8, 0, 0) end
	if t < 8.5 then return fijo(S1) end
	-- 100 IQ
	if t < 13.7 then
		for _, h in ipairs(HOPS) do
			if t < h[1] then return fijo(h[3]) end
			if t < h[2] then local cf, k = arcoAt(h[3], h[4], 1.6, h[1], h[2] - h[1], t) return cf * CFrame.Angles(math.rad(-8) * math.sin(k * math.pi), 0, 0) end
		end
	end
	if t < 15.0 then return fijo(PK[5]) end
	-- 1000 IQ
	if t < 19.4 then return fijo(S3) end
	if t < 22.3 then return corre(S3, F3, 19.4, 22.3, t) end
	if t < 24.0 then return fijo(F3) end
	-- ∞ IQ
	if t < 28.0 then return fijo(S4) end
	if t < 28.6 then return corre(S4, E4, 28.0, 28.6, t) end
	if t < 29.2 then return (arcoAt(E4, H4, 1.6, 28.6, 0.6, t)) end
	if t < 32.0 then return fijo(H4) end
	-- vuelve a empezar
	if t < 33.6 then return fijo(S1) end
	if t < 34.4 then return corre(S1, E1, 33.6, 34.4, t) end
	local cf, k = arcoAt(E1, L1, 3, 34.4, 0.7, t)
	return cf * CFrame.Angles(-k * math.pi * 0.8, 0, 0)
end
local function nuevoMax()
	if act.Max then act.Max.m:Destroy() act.Max = nil end
	local o = preparar("Max") o.f = FM
	anim("Max", "idle")
end
nuevoMax()

-- ===== eventos =====
local eventos = {}
local function ev(t, fn) table.insert(eventos, {t = t, fn = fn}) end
ev(3.3, function() anim("Max", "walk") end)
ev(4.6, function() anim("Max", "idle") end)
ev(5.0, function() anim("Max", "fall") end)
ev(5.9, function() -- cae a la lava y se desarma
	local o = act.Max o.f = nil
	local ex = Instance.new("Explosion") ex.Position = L1 + V(0, 1, 0) ex.BlastPressure = 0 ex.BlastRadius = 0
	ex.DestroyJointRadiusPercent = 0 ex.ExplosionType = Enum.ExplosionType.NoCraters ex.Parent = workspace
	chispas(L1 + V(0, 0.5, 0), 90)
	for _, d in ipairs(o.m:GetDescendants()) do if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end end
	for _, d in ipairs(o.m:GetDescendants()) do
		if d:IsA("BasePart") and d ~= o.hrp then
			d.Anchored = false d.CanCollide = d.Transparency < 1
			d.AssemblyLinearVelocity = V(rng:NextNumber(-10, 10), rng:NextNumber(14, 24), rng:NextNumber(-6, 10))
			d.AssemblyAngularVelocity = V(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9))
		end
	end
	o.hrp.Transparency = 1
end)
ev(7.6, function() nuevoMax() end)
ev(7.95, function() anim("Max", "cheer", false) end)
ev(8.5, function() anim("Max", "idle") end)
for _, h in ipairs(HOPS) do
	ev(h[1], function() anim("Max", "jump", false) end)
	ev(h[2], function() anim("Max", "idle") end)
end
ev(14.0, function() anim("Max", "point", false) end)
ev(15.0, function() anim("Max", "idle") end)
ev(16.7, function() anim("Max", "point", false) end)
ev(17.9, function() anim("Max", "idle") end)
ev(19.4, function() anim("Max", "walk") end)
ev(22.3, function() anim("Max", "cheer", false) end)
ev(24.0, function() anim("Max", "idle") end)
ev(25.9, function() anim("Max", "point", false) end)
ev(26.9, function() anim("Max", "laugh") end)
ev(28.0, function() anim("Max", "walk") end)
ev(28.6, function() anim("Max", "jump", false) end)
ev(29.2, function() anim("Max", "dance") end)
ev(32.0, function() nuevoMax() end)
ev(32.4, function() anim("Max", "laugh") end)
ev(33.6, function() anim("Max", "walk") end)
ev(34.4, function() anim("Max", "fall") end)
table.sort(eventos, function(a, b) return a.t < b.t end)

-- ===== reloj =====
local siguiente, plano = 1, 0
local hecho = false
RunService.Heartbeat:Connect(function()
	local t = ahora()
	while siguiente <= #eventos and t >= eventos[siguiente].t do
		local e = eventos[siguiente] siguiente = siguiente + 1
		local ok, err = pcall(e.fn) if not ok then warn("Evento " .. e.t .. ": " .. tostring(err)) end
	end
	local ok, err = pcall(props, math.max(t, 0))
	if not ok then warn("props: " .. tostring(err)) end
	for _, o in pairs(act) do
		if o.f and o.hrp.Parent and o.hrp.Anchored then o.hrp.CFrame = o.f(math.max(t, 0)) + V(0, o.alt, 0) end
	end
	if t >= 0 then
		local P = Planos.planos
		while plano < #P and t >= P[plano + 1].t0 do
			plano = plano + 1
			Cue:FireAllClients(plano)
			print(string.format("SHOT %d %.2f %.2f", plano, P[plano].t0, P[plano].t1))
		end
		if t >= Planos.total and not hecho then hecho = true print("DONE") end
	end
end)

Listo.OnServerEvent:Connect(function()
	if T0 == math.huge then
		T0 = workspace:GetServerTimeNow() + 1.0
		workspace:SetAttribute("T0Short", T0)
		print("READY T0 fijado")
	end
end)
