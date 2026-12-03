-- Rodaje_Biblioteca (LocalScript en StarterPlayerScripts): "No te rías en la biblioteca | Max rompe las reglas #1"
-- Una sola línea de tiempo: actores (Max, Leo, Bibliotecaria), utilería, VFX y cámara vertical (roll 90°).
-- Depuración: workspace:SetAttribute('BIB_FIX', t) congela la escena en el tiempo t (para capturas).
-- Convenciones de estos rigs: Neck/Waist x>0 = mira arriba / se echa atrás; Max y Leo con yaw pi: Neck y>0 gira hacia +x.
local RS = game:GetService('ReplicatedStorage')
local RunS = game:GetService('RunService')
local Players = game:GetService('Players')
local SG = game:GetService('StarterGui')
local Lighting = game:GetService('Lighting')
local plr = Players.LocalPlayer
local O = CFrame.new(6000, 40, 6000)
local function W(v) return (O * CFrame.new(v)).Position end
local C3, V, CF = Color3.fromRGB, Vector3.new, CFrame.new
pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local function killChar(c) task.defer(function() c:Destroy() end) end
if plr.Character then killChar(plr.Character) end
plr.CharacterAdded:Connect(killChar)
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
local gui = Instance.new('ScreenGui') gui.IgnoreGuiInset = true gui.ResetOnSpawn = false gui.DisplayOrder = 50 gui.Parent = plr:WaitForChild('PlayerGui')
local verde = Instance.new('Frame') verde.Size = UDim2.fromScale(1, 1) verde.BackgroundColor3 = C3(0, 255, 0) verde.BorderSizePixel = 0 verde.Parent = gui
local negro = Instance.new('Frame') negro.Size = UDim2.fromScale(1, 1) negro.BackgroundColor3 = C3(0, 0, 0) negro.BackgroundTransparency = 1 negro.BorderSizePixel = 0 negro.Parent = gui
pcall(function() game:GetService('UserInputService').MouseIconEnabled = false end)
local B = workspace:WaitForChild('Biblioteca')
local Caras = require(RS:WaitForChild('Ep01'):WaitForChild('Caras'))
local function cl(x) return math.clamp(x, 0, 1) end
local function sm(x) x = cl(x) return x * x * (3 - 2 * x) end
local function lerp(a, b, k) return a + (b - a) * k end
local function seg(t, t0, t1) return sm((t - t0) / (t1 - t0)) end
local function yawTo(fx, fz, tx, tz) return math.atan2(-(tx - fx), -(tz - fz)) end
local function lerpAng(a, b, k) local d = (b - a + math.pi) % (2 * math.pi) - math.pi return a + d * k end
local A = function(x, y, z) return {x or 0, y or 0, z or 0} end
local function plus(a, b) local o = {} for k, v in pairs(a) do o[k] = v end for k, v in pairs(b) do o[k] = v end return o end
-- ===== luz interior
pcall(function() Lighting.LightingStyle = Enum.LightingStyle.Realistic end)
Lighting.ClockTime = 15 Lighting.Brightness = 1.2 Lighting.ExposureCompensation = -0.15
Lighting.Ambient = C3(95, 82, 72) Lighting.OutdoorAmbient = C3(100, 92, 84)
Lighting.EnvironmentDiffuseScale = 0.4 Lighting.EnvironmentSpecularScale = 0.3 Lighting.ShadowSoftness = 0.2 Lighting.GlobalShadows = true
for _, e in ipairs(Lighting:GetChildren()) do
	if e:IsA('ColorCorrectionEffect') then e.Saturation = 0 e.Contrast = 0.12 e.TintColor = C3(255, 250, 244) e.Brightness = 0 e.Enabled = true
	elseif e:IsA('Atmosphere') then e.Density = 0 e.Haze = 0 e.Glare = 0
	elseif e:IsA('BloomEffect') then e.Intensity = 0.4 e.Size = 24 e.Threshold = 1.6
	elseif e:IsA('SunRaysEffect') or e:IsA('DepthOfFieldEffect') then e.Enabled = false end
end
-- ===== actores
local function prep(src, name)
	local m = src:Clone() m.Name = name
	local hum = m:FindFirstChildOfClass('Humanoid')
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.RequiresNeck = false pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
	local an = m:FindFirstChild('Animate') if an then an:Destroy() end
	local hrp = m.HumanoidRootPart
	for _, p in ipairs(m:GetDescendants()) do if p:IsA('BasePart') then p.Anchored = (p == hrp) p.CanCollide = false p.CanQuery = false p.CanTouch = false end end
	local bcf, bsz = m:GetBoundingBox()
	local act = {m = m, hrp = hrp, hum = hum, J = {}, ALT = hrp.Position.Y - (bcf.Position.Y - bsz.Y / 2)}
	for _, d in ipairs(m:GetDescendants()) do if d:IsA('AnimationConstraint') and d.Attachment0 then act.J[d.Name] = {a = d.Attachment0, b = d.Attachment0.CFrame} end end
	m:PivotTo(O * CF(0, -50, 0)) m.Parent = workspace
	pcall(Caras.crear, m)
	return act
end
local function setPose(act, p) for n, j in pairs(act.J) do local v = p[n] or {0, 0, 0} j.a.CFrame = j.b * CFrame.Angles(v[1], v[2], v[3]) end end
local function poseAt(KEYS, t)
	local i = 1 for k = 1, #KEYS do if KEYS[k][1] <= t then i = k end end
	local cur, prev = KEYS[i], KEYS[math.max(1, i - 1)]
	local k = sm((t - cur[1]) / cur[2])
	local out = {}
	local names = {} for n in pairs(prev[3]) do names[n] = true end for n in pairs(cur[3]) do names[n] = true end
	for n in pairs(names) do local a = prev[3][n] or {0, 0, 0} local b = cur[3][n] or {0, 0, 0} out[n] = {lerp(a[1], b[1], k), lerp(a[2], b[2], k), lerp(a[3], b[3], k)} end
	return out
end
local function exprFn(act, EXPR)
	local last
	return function(t) local e = EXPR[1][2] for _, k in ipairs(EXPR) do if k[1] <= t then e = k[2] end end if e ~= last then last = e pcall(Caras.poner, act.m, e) end end
end
local function blinkFn(act, ph)
	local last
	return function(t, force) local c = force or (((t + ph) % 2.7) < 0.12) if c ~= last then last = c pcall(Caras.parpadear, act.m, c) end end
end
local function bocaVisible(act, vis)
	local cp = act.m:FindFirstChild('CaraPlano', true) if not cp then return end
	for _, d in ipairs(cp:GetDescendants()) do if d:IsA('GuiObject') and d.Name:lower():find('boca') then d.Visible = vis end end
end
local SIT = {RightHip = A(1.5), LeftHip = A(1.5), RightKnee = A(-1.5), LeftKnee = A(-1.5)}
local SEAT_Y = 3.2
-- ===== MAX
local MAXSRC = RS:WaitForChild('NoTocar'):WaitForChild('Max')
local max, maxExpr, maxBlink, cheeks, skinParts, skinBase
local function makeMax()
	if max then max.m:Destroy() end
	max = prep(MAXSRC, 'MaxActor')
	maxExpr = exprFn(max, {{0, 'feliz'}})
	maxBlink = blinkFn(max, 0.3)
	local head = max.m:FindFirstChild('Head')
	cheeks = {}
	for _, s in ipairs({-1, 1}) do
		local c = Instance.new('Part') c.Name = 'Cachete' c.Shape = Enum.PartType.Ball c.Size = V(0.5, 0.5, 0.5)
		c.Color = C3(242, 150, 140) c.Material = Enum.Material.SmoothPlastic c.CanCollide = false c.CanQuery = false c.CanTouch = false c.Massless = true c.CastShadow = false
		c.CFrame = head.CFrame * CF(s * 0.48, -0.36, -head.Size.Z / 2 - 0.08) c.Parent = max.m
		local w = Instance.new('WeldConstraint') w.Part0 = head w.Part1 = c w.Parent = c
		table.insert(cheeks, c)
	end
	skinParts, skinBase = {}, {}
	for _, d in ipairs(max.m:GetDescendants()) do if d:IsA('BasePart') and (d.Name == 'V_Cabeza' or d.Name == 'Head' or d.Name == 'Cachete') then table.insert(skinParts, d) skinBase[d] = d.Color end end
end
makeMax()
local function maxRed(k) for _, p in ipairs(skinParts) do p.Color = skinBase[p]:Lerp(C3(235, 70, 60), k) end end
local function puff(on, k) for _, c in ipairs(cheeks) do c.Transparency = 1 c.Size = V(0.5, 0.5, 0.5) * (on and (0.8 + 0.3 * (k or 1)) or 1) end bocaVisible(max, not on) end
local MAX_SEAT = V(-1.9, SEAT_Y, -3.0)
local HANDS = {RightShoulder = A(0.9, 0, 0.3), LeftShoulder = A(0.9, 0, -0.3), RightElbow = A(1.6), LeftElbow = A(1.6)}
local MKEYS = {
	{0, 0.1, plus(SIT, {Neck = A(-0.05), RightShoulder = A(0.5, 0, 0.1), LeftShoulder = A(0.5, 0, -0.1), RightElbow = A(0.9), LeftElbow = A(0.9)})},
	{3.1, 0.2, plus(SIT, {Neck = A(-0.05, 0.35), RightShoulder = A(0.5, 0, 0.1), LeftShoulder = A(0.5, 0, -0.1), RightElbow = A(0.9), LeftElbow = A(0.9)})}, -- mira a Leo
	{4.8, 0.3, plus(SIT, plus(HANDS, {Neck = A(0.05), Waist = A(-0.1)}))}, -- manos a la boca
	{7.0, 0.3, plus(SIT, plus(HANDS, {Neck = A(-0.05, 0.4), Waist = A(-0.12)}))},
	{12.0, 0.3, plus(SIT, plus(HANDS, {Neck = A(0.05, -0.45), Waist = A(-0.15)}))}, -- mira a la bibliotecaria
	{15.8, 0.3, plus(SIT, plus(HANDS, {Neck = A(0, -0.6), Waist = A(-0.05)}))},
	{18.0, 0.4, plus(SIT, {Neck = A(0, -0.9), RightShoulder = A(0.3, 0, 0.15), LeftShoulder = A(0.3, 0, -0.15), RightElbow = A(0.8), LeftElbow = A(0.8)})},
	{20.75, 0.12, plus(SIT, {Neck = A(0.25, -0.7), RightShoulder = A(0.2, 0, 0.3), LeftShoulder = A(0.2, 0, -0.3), RightElbow = A(0.3), LeftElbow = A(0.3), Waist = A(0.2)})}, -- lo salpican
	{21.6, 0.3, plus(SIT, {Neck = A(0.1, -0.4), RightShoulder = A(0.3, 0, 0.2), LeftShoulder = A(0.3, 0, -0.2), Waist = A(0.1)})},
	{22.0, 0.12, plus(SIT, {Neck = A(0.5), RightShoulder = A(2.6, 0, 0.6), LeftShoulder = A(2.6, 0, -0.6), RightElbow = A(0.3), LeftElbow = A(0.3), Waist = A(0.35)})}, -- carcajada
}
local SEATED_PUFF = plus(SIT, plus(HANDS, {Neck = A(0.05), Waist = A(-0.1)}))
local RESP = V(-1.9, 0, 3.6) -- respawn delante de la mesa
-- ===== LEO
local leo = prep(RS.Biblio.Leo, 'LeoActor')
local leoExpr = exprFn(leo, {{0, 'feliz'}, {2.65, 'sorpresa'}, {3.6, 'normal'}, {6.9, 'decidido'}, {12.6, 'miedo'}, {20.7, 'sorpresa'}, {22.1, 'miedo'}, {25.6, 'preocupado'}, {28.6, 'feliz'}})
local leoBlink = blinkFn(leo, 1.4)
local LEO_SEAT = V(1.9, SEAT_Y - 0.2, -3.0)
local LKEYS = {
	{0, 0.1, plus(SIT, {RightShoulder = A(0.5, 0, -0.1), LeftShoulder = A(0.5, 0, 0.1), RightElbow = A(0.7), LeftElbow = A(0.7)})},
	{1.8, 0.35, plus(SIT, {Neck = A(0.35), RightShoulder = A(2.7, 0, -0.2), LeftShoulder = A(2.7, 0, 0.2), RightElbow = A(0.4), LeftElbow = A(0.4), Waist = A(0.1)})}, -- libro sobre la cabeza
	{2.65, 0.08, plus(SIT, {Neck = A(-0.35), RightShoulder = A(1.8, 0, -0.5), LeftShoulder = A(1.8, 0, 0.5), RightElbow = A(0.2), LeftElbow = A(0.2), Waist = A(-0.15)})}, -- BONK
	{3.1, 0.3, plus(SIT, {Neck = A(-0.1, 0, 0.25), RightShoulder = A(0.5, 0, -0.1), LeftShoulder = A(0.5, 0, 0.1), RightElbow = A(0.7), LeftElbow = A(0.7)})},
	{6.0, 0.4, plus(SIT, {Neck = A(0.1), RightShoulder = A(2.9, 0, -0.35), LeftShoulder = A(2.9, 0, 0.35), RightElbow = A(0.9), LeftElbow = A(0.9)})}, -- se pone el libro
	{7.0, 0.3, plus(SIT, {Neck = A(0.12), RightShoulder = A(0.3, 0, -0.05), LeftShoulder = A(0.3, 0, 0.05), RightElbow = A(0.5), LeftElbow = A(0.5), Waist = A(0.05)})}, -- pose seria
	{9.2, 0.25, plus(SIT, {Neck = A(0.12, 0, 0.12), RightShoulder = A(0.3, 0, -0.05), LeftShoulder = A(1.4, 0, 0.9), LeftElbow = A(1.2), Waist = A(0.05)})}, -- saludo
	{11.0, 0.25, plus(SIT, {Neck = A(0.12), RightShoulder = A(0.3, 0, -0.05), LeftShoulder = A(0.3, 0, 0.05), RightElbow = A(0.5), LeftElbow = A(0.5)})},
	{12.6, 0.12, plus(SIT, {Neck = A(0.12, -0.25), RightShoulder = A(0.3, 0, -0.05), LeftShoulder = A(0.3, 0, 0.05), RightElbow = A(0.5), LeftElbow = A(0.5)})}, -- congelado
	{22.1, 0.15, plus(SIT, {Neck = A(0.4), RightShoulder = A(2.2, 0, -0.9), LeftShoulder = A(2.2, 0, 0.9), RightElbow = A(0.6), LeftElbow = A(0.6), Waist = A(0.45)})}, -- la onda
	{25.2, 0.3, plus(SIT, {Neck = A(-0.15), RightShoulder = A(1.0, 0, -0.6), LeftShoulder = A(1.0, 0, 0.6), RightElbow = A(1.8), LeftElbow = A(1.8), Waist = A(-0.3)})}, -- se cubre
}
-- ===== BIBLIOTECARIA
local tuca = prep(RS.Biblio.Bibliotecaria, 'BibliotecariaActor')
local tucaExpr = exprFn(tuca, {{0, 'normal'}, {3.8, 'sospecha'}, {6.0, 'normal'}, {11.6, 'sospecha'}, {19.0, 'preocupado'}, {20.6, 'sorpresa'}, {21.3, 'normal'}, {22.1, 'miedo'}, {26.0, 'sospecha'}})
local tucaBlink = blinkFn(tuca, 0.8)
local T_SEAT = V(-13, SEAT_Y - 0.2, 4)
local T_W0, T_W1, T_W2 = V(-12.9, 0, -0.6), V(-7.0, 0, -0.6), V(-4.9, 0, -3.0)
local yT0 = yawTo(-13, 4, -12.9, -0.6)
local yT1 = yawTo(-12.9, -0.6, -7.0, -0.6)
local yT2 = yawTo(-7.0, -0.6, -4.9, -3.0)
local yTmax = yawTo(-4.9, -3.0, -1.9, -3.0)
local TKEYS = {
	{0, 0.1, plus(SIT, {RightShoulder = A(0.6, 0, -0.1), LeftShoulder = A(0.6, 0, 0.1), RightElbow = A(0.8), LeftElbow = A(0.8)})},
	{3.9, 0.25, plus(SIT, {Neck = A(-0.05, 0.3), RightShoulder = A(0.6, 0, -0.1), LeftShoulder = A(0.6, 0, 0.1), RightElbow = A(0.8), LeftElbow = A(0.8)})}, -- de reojo
	{6.0, 0.3, plus(SIT, {RightShoulder = A(0.6, 0, -0.1), LeftShoulder = A(0.6, 0, 0.1), RightElbow = A(0.8), LeftElbow = A(0.8)})},
	{11.6, 0.3, plus(SIT, {Neck = A(-0.05, 0.25), RightShoulder = A(0.6, 0, -0.1), LeftShoulder = A(0.6, 0, 0.1), RightElbow = A(0.8), LeftElbow = A(0.8)})},
	{12.0, 0.6, {Neck = A(-0.05), RightShoulder = A(0.1, 0, -0.1), LeftShoulder = A(0.1, 0, 0.1)}}, -- de pie
	{17.4, 0.3, {Neck = A(-0.1), RightShoulder = A(0.2, 0, -0.15), LeftShoulder = A(0.2, 0, 0.15), RightElbow = A(1.6), LeftElbow = A(1.6)}},
	{18.0, 0.8, {Waist = A(-0.3), Neck = A(0.2), RightShoulder = A(0.2, 0, -0.15), LeftShoulder = A(0.2, 0, 0.15), RightElbow = A(1.6), LeftElbow = A(1.6)}}, -- se inclina
	{19.4, 0.5, {Waist = A(-0.3), Neck = A(0.35), RightShoulder = A(0.2, 0, -0.15), LeftShoulder = A(0.2, 0, 0.15), RightElbow = A(1.6), LeftElbow = A(1.6)}}, -- toma aire
	{20.6, 0.1, {Waist = A(-0.45), Neck = A(-0.2), RightShoulder = A(0.8, 0, -0.2), LeftShoulder = A(0.8, 0, 0.2), RightElbow = A(0.6), LeftElbow = A(0.6)}}, -- ACHÚ
	{21.3, 0.4, {Waist = A(-0.25), Neck = A(0), RightShoulder = A(0.2, 0, -0.15), LeftShoulder = A(0.2, 0, 0.15)}},
	{22.1, 0.15, {Waist = A(0.35), Neck = A(0.3), RightShoulder = A(1.8, 0, -0.9), LeftShoulder = A(1.8, 0, 0.9)}}, -- la onda
	{23.5, 0.5, {Waist = A(0), Neck = A(0), RightShoulder = A(0.2, 0, -0.1), LeftShoulder = A(0.2, 0, 0.1)}},
	{26.6, 0.3, {Neck = A(0.35), RightShoulder = A(2.9, 0, -0.1), RightElbow = A(0.1), LeftShoulder = A(0.4, 0, 0.6), LeftElbow = A(1.8)}}, -- señala el cartel
}
local function tucaRoot(t)
	local ALT = tuca.ALT
	local function at(v) return V(v.X, ALT, v.Z) end
	if t < 12.0 then return T_SEAT, math.rad(-90), 0 end
	if t < 12.6 then local k = seg(t, 12.0, 12.6) return V(-13, lerp(T_SEAT.Y, ALT, k), 4), lerpAng(math.rad(-90), yT0, k), 0 end
	if t < 14.0 then local k = cl((t - 12.6) / 1.4) return V(-13, ALT, 4):Lerp(at(T_W0), k), yT0, 1 end
	if t < 16.0 then local k = cl((t - 14.0) / 2.0) return at(T_W0):Lerp(at(T_W1), k), lerpAng(yT0, yT1, seg(t, 14.0, 14.3)), 1 end
	if t < 17.4 then local k = cl((t - 16.0) / 1.4) return at(T_W1):Lerp(at(T_W2), k), lerpAng(yT1, yT2, seg(t, 16.0, 16.3)), 1 end
	local p = at(T_W2)
	local y = lerpAng(yT2, yTmax, seg(t, 17.2, 17.6))
	if t >= 22.1 and t < 23.0 then p = p + V(-0.9 * seg(t, 22.1, 22.35), 0, 0) elseif t >= 23.0 then p = p + V(-0.9, 0, 0) end
	if t >= 26.3 then y = lerpAng(yTmax, 0, seg(t, 26.3, 26.6)) end
	return p, y, 0
end
-- ===== utilería
local libro, pags = B.LibroLeo, B.LibroLeoPaginas
local libroBase = libro.CFrame
local pagOff = libro.CFrame:ToObjectSpace(pags.CFrame)
local function leoHead() return leo.m.Head.CFrame end
local function libroCF(t)
	local rest = libroBase
	if t < 1.8 then return rest end
	if t < 2.55 then local k = seg(t, 1.8, 2.2) local h = leoHead() * CF(0, 1.7, -0.2) * CFrame.Angles(math.rad(70), 0, 0) return rest:Lerp(h, k) end
	if t < 2.68 then local k = (t - 2.55) / 0.13 local a = leoHead() * CF(0, 1.7, -0.2) * CFrame.Angles(math.rad(70), 0, 0) local b = leoHead() * CF(0, 0.95, 0) return a:Lerp(b, k * k) end
	if t < 3.2 then local k = seg(t, 2.75, 3.15) return (leoHead() * CF(0, 0.95, 0)):Lerp(rest * CF(0.3, 0, 0.2) * CFrame.Angles(0, 0.4, 0), k) end
	if t < 6.0 then return rest * CF(0.3, 0, 0.2) * CFrame.Angles(0, 0.4, 0) end
	if t < 6.9 then local k = seg(t, 6.0, 6.8) return (rest * CF(0.3, 0, 0.2) * CFrame.Angles(0, 0.4, 0)):Lerp(leoHead() * CF(0, 0.98, 0.05) * CFrame.Angles(0, 0, math.rad(8)), k) end
	if t < 22.1 then return leoHead() * CF(0, 0.98, 0.05) * CFrame.Angles(0, 0, math.rad(8)) end
	local k = (t - 22.1)
	local p0 = leoHead() * CF(0, 0.98, 0.05)
	return CF(p0.Position + O.Rotation * V(3.5 * k, 9 * k - 20 * k * k, -1.5 * k)) * CFrame.Angles(k * 9, k * 5, 0)
end
-- partículas
local NS, NR = NumberSequence.new, NumberRange.new
local SMOKE = 'rbxasset://textures/particles/smoke_main.dds'
local SPARK = 'rbxasset://textures/particles/sparkles_main.dds'
local function emitter(part, pos, props)
	local a = Instance.new('Attachment') a.WorldPosition = pos a.Parent = part
	local e = Instance.new('ParticleEmitter') e.Rate = 0 e.Enabled = true
	for k, v in pairs(props) do e[k] = v end
	e.Parent = a return e
end
local piso = B.Sala.Piso
local estornudo = emitter(piso, W(V(-3.6, 5.2, -3.0)), {Color = ColorSequence.new(C3(220, 240, 255)), Transparency = NS({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1)}), Size = NS({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0.04)}), Speed = NR(10, 18), SpreadAngle = Vector2.new(25, 25), Lifetime = NR(0.25, 0.5), Acceleration = V(0, -12, 0), Drag = 3, EmissionDirection = Enum.NormalId.Right, LightEmission = 0.3, LightInfluence = 1})
local nube = emitter(piso, W(V(-3.6, 5.2, -3.0)), {Texture = SMOKE, Color = ColorSequence.new(C3(235, 245, 255)), Transparency = NS({NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1)}), Size = NS({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1.6)}), Speed = NR(3, 6), SpreadAngle = Vector2.new(30, 30), Lifetime = NR(0.4, 0.8), Drag = 4, EmissionDirection = Enum.NormalId.Right, LightInfluence = 1})
local polvo = emitter(piso, W(V(14, 0.5, -5)), {Texture = SMOKE, Color = ColorSequence.new(C3(205, 190, 170)), Transparency = NS({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1)}), Size = NS({NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 5)}), Speed = NR(4, 10), SpreadAngle = Vector2.new(80, 80), Lifetime = NR(0.8, 1.6), Drag = 2.5, Rotation = NR(0, 360), EmissionDirection = Enum.NormalId.Top, LightInfluence = 1})
local chispas = emitter(piso, W(V(-1.9, 5, -3)), {Texture = SPARK, Color = ColorSequence.new(C3(120, 230, 255), C3(255, 255, 255)), LightEmission = 1, Size = NS({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)}), Speed = NR(6, 14), SpreadAngle = Vector2.new(180, 180), Lifetime = NR(0.3, 0.6), Drag = 2})
local function makeRing(name, col, n)
	local segs = {}
	for i = 1, n do local p = Instance.new('Part') p.Name = name p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
		p.Material = Enum.Material.Neon p.Color = col p.Transparency = 1 p.Parent = workspace table.insert(segs, p) end
	return segs
end
local function setRing(segs, center, r, thick, h, tr)
	local n = #segs local len = 2 * math.pi * r / n * 1.08
	for i, p in ipairs(segs) do local a = (i / n) * 2 * math.pi
		p.Size = V(len, h, thick) p.CFrame = O * CF(center + V(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, -a - math.pi / 2, 0) p.Transparency = tr end
end
local anillo = makeRing('OndaRisa', C3(255, 225, 110), 40)
local anilloR = makeRing('AnilloRespawn', C3(80, 220, 255), 20)
-- ===== DOMINÓ (5 estantes, giran sobre su arista inferior derecha hacia +x)
local dom = {}
for i = 1, 5 do
	local m = B.Domino:FindFirstChild('D' .. i)
	if m then
		local piv = m:GetAttribute('Pivote')
		local P = O * CF(piv)
		local parts = {}
		for _, p in ipairs(m:GetDescendants()) do if p:IsA('BasePart') then table.insert(parts, {p = p, off = P:ToObjectSpace(p.CFrame)}) end end
		table.insert(dom, {m = m, P = P, px = piv.X, parts = parts})
	end
end
local final = {math.rad(58), math.rad(62), math.rad(66), math.rad(72), math.rad(90)}
local T_HIT = 22.85
local function domAngle(i, t)
	local ts = T_HIT + (i - 1) * 0.28
	if t < ts then return 0 end
	local k = cl((t - ts) / 0.5)
	local a = final[i] * k * k
	if k >= 1 then a = final[i] - 0.04 * math.abs(math.sin((t - ts - 0.5) * 16)) * math.exp(-(t - ts - 0.5) * 5) end
	return a
end
local function moveDomino(t)
	for i, d in ipairs(dom) do
		local a = domAngle(i, t)
		if a ~= d.lastA then d.lastA = a
			local R = d.P * CFrame.Angles(0, 0, -a)
			for _, q in ipairs(d.parts) do q.p.CFrame = R * q.off end
		end
	end
end
-- libros voladores (se crean una vez y se animan por tiempo)
local voladores = {}
local vr = Random.new(5)
local BOOKC = {C3(170, 40, 40), C3(40, 90, 160), C3(46, 120, 70), C3(200, 150, 40), C3(120, 60, 140), C3(30, 30, 35), C3(210, 200, 180)}
local function nuevoLibro(t0, p0, vel, restY, spin)
	local p = Instance.new('Part') p.Name = 'LibroVolador' p.Size = V(vr:NextNumber(0.9, 1.4), vr:NextNumber(0.25, 0.4), vr:NextNumber(0.7, 1.0))
	p.Color = BOOKC[vr:NextInteger(1, #BOOKC)] p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Transparency = 1 p.Parent = workspace
	table.insert(voladores, {p = p, t0 = t0, p0 = p0, v = vel, rest = restY, spin = spin or V(vr:NextNumber(-8, 8), vr:NextNumber(-8, 8), vr:NextNumber(-8, 8))})
end
for i = 1, #dom do
	for k = 1, 7 do
		local ts = T_HIT + (i - 1) * 0.28 + vr:NextNumber(0.05, 0.4)
		nuevoLibro(ts, V(dom[i].px - 1.5 + vr:NextNumber(-1, 1), vr:NextNumber(3, 8.5), -5 + vr:NextNumber(-1.2, 1.2)), V(vr:NextNumber(-2, 9), vr:NextNumber(4, 12), vr:NextNumber(-2, 6)), 0.18)
	end
end
for k = 1, 14 do -- lluvia sobre Leo
	local ts = 24.7 + k * 0.07
	local restY = (k <= 5) and (5.5 + (k - 1) * 0.32) or (2.85 + vr:NextNumber(0, 0.6))
	local x = (k <= 5) and (1.9 + vr:NextNumber(-0.3, 0.3)) or (1.9 + vr:NextNumber(-2.6, 2.6))
	local z = (k <= 5) and (-3.0 + vr:NextNumber(-0.2, 0.2)) or (vr:NextNumber(-1.6, 1.0))
	nuevoLibro(ts, V(x, 15, z), V(0, -4, 0), restY, V(vr:NextNumber(-5, 5), vr:NextNumber(-3, 3), 0))
end
local function moveVoladores(t)
	for _, b in ipairs(voladores) do
		if t < b.t0 or t >= 28.6 then b.p.Transparency = 1
		else
			local k = t - b.t0
			local y = b.p0.Y + b.v.Y * k - 30 * k * k
			local landed = y <= b.rest and k > 0.05
			if landed then
				local kk = math.max(0.05, (b.v.Y + math.sqrt(math.max(0, b.v.Y * b.v.Y + 120 * (b.p0.Y - b.rest)))) / 60)
				local pos = V(b.p0.X + b.v.X * kk, b.rest, b.p0.Z + b.v.Z * kk)
				b.p.CFrame = O * CF(pos) * CFrame.Angles(0, b.spin.Y * kk, 0)
			else
				b.p.CFrame = O * CF(b.p0.X + b.v.X * k, y, b.p0.Z + b.v.Z * k) * CFrame.Angles(b.spin.X * k, b.spin.Y * k, b.spin.Z * k)
			end
			b.p.Transparency = 0
		end
	end
end
-- ===== desarme de Max
local desarmado = false
local function desarmar()
	desarmado = true
	local m = max.m
	local center = max.hrp.Position
	for _, d in ipairs(m:GetDescendants()) do if d:IsA('AnimationConstraint') or d:IsA('BallSocketConstraint') then d:Destroy() end end
	for _, p in ipairs(m:GetDescendants()) do if p:IsA('BasePart') then p.Anchored = false if p:IsA('MeshPart') and p.Name ~= 'HumanoidRootPart' then p.CanCollide = true end end end
	max.hrp.Anchored = true max.hrp.Transparency = 1
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA('MeshPart') and p.Name ~= 'HumanoidRootPart' then
			local dir = (p.Position - center)
			dir = V(dir.X, 0, dir.Z).Magnitude > 0.05 and V(dir.X, 0, dir.Z).Unit or V(vr:NextNumber(-1, 1), 0, vr:NextNumber(-1, 1)).Unit
			p.AssemblyLinearVelocity = dir * vr:NextNumber(10, 18) + V(0, vr:NextNumber(18, 30), 0)
			p.AssemblyAngularVelocity = V(vr:NextNumber(-12, 12), vr:NextNumber(-12, 12), vr:NextNumber(-12, 12))
		end
	end
end
-- ===== escena por tiempo
local fired = {}
local function once(name, t, at, fn) if t >= at and not fired[name] then fired[name] = true fn() end end
local function actors(t)
	if t < 22.0 then
		local trem = 0
		if t > 4.8 then trem = (t < 8 and 0.02) or (t < 12 and 0.035) or (t < 18 and 0.05) or 0.06 end
		local sh = V(math.sin(t * 47) * trem, math.abs(math.sin(t * 31)) * trem, 0)
		max.m:PivotTo(O * CF(MAX_SEAT + sh) * CFrame.Angles(0, math.pi, 0))
		setPose(max, poseAt(MKEYS, t))
		maxExpr(t) maxBlink(t, t > 12.8 and t < 18 and ((t % 1.3) < 0.5))
		local pf = (t < 21.95) and not (t > 20.6 and t < 21.4)
		puff(pf, 0.4 + 0.6 * seg(t, 6, 18))
		maxRed(seg(t, 10.8, 16.8) * 0.85)
	elseif t < 27.8 then
		once('desarme', t, 22.25, desarmar)
		if not desarmado then
			max.m:PivotTo(O * CF(MAX_SEAT + V(0, 0.15 * math.sin(t * 60), 0)) * CFrame.Angles(0, math.pi, 0))
			setPose(max, poseAt(MKEYS, t)) maxExpr(t) puff(false) maxRed(0.6)
		end
	elseif t < 28.6 then
		once('respawn', t, 27.8, function() desarmado = false makeMax() puff(false) maxRed(0) end)
		local k = t - 27.8
		max.m:PivotTo(O * CF(RESP + V(0, max.ALT + 1.2 * (1 - seg(t, 27.8, 28.0)), 0)) * CFrame.Angles(0, math.pi, 0))
		local pose
		if k < 0.35 then pose = {RightShoulder = A(2.8, 0, 0.3), RightElbow = A(1.3), Neck = A(-0.2)} -- se sacude el sombrero
		else pose = {RightShoulder = A(1.5, 0, 0.2), RightElbow = A(0.5), Neck = A(0.05)} end -- pulgar
		if k < 0.35 then pose.RightShoulder[3] = 0.3 + 0.25 * math.sin(k * 40) end
		setPose(max, pose) pcall(Caras.poner, max.m, 'feliz') maxBlink(t)
	else
		once('loopMax', t, 28.6, function() makeMax() end)
		local k = t - 28.6
		max.m:PivotTo(O * CF(MAX_SEAT + V(math.sin(t * 47) * 0.02, 0, 0)) * CFrame.Angles(0, math.pi, 0))
		setPose(max, SEATED_PUFF) pcall(Caras.poner, max.m, 'feliz') maxBlink(t)
		puff(true, 0.3 + 0.7 * seg(k, 0, 0.6)) maxRed(0)
	end
	-- LEO
	local lt = t >= 28.6 and 0 or t
	local lp = LEO_SEAT
	if lt >= 22.1 then lp = LEO_SEAT + V(0.6 * seg(lt, 22.1, 22.4), 0, -0.3 * seg(lt, 22.1, 22.4)) end
	leo.m:PivotTo(O * CF(lp) * CFrame.Angles(0, math.pi, 0))
	setPose(leo, poseAt(LKEYS, lt)) leoExpr(lt) leoBlink(lt)
	-- BIBLIOTECARIA
	local tt = t >= 28.6 and 0 or t
	local tp, ty, walk = tucaRoot(tt)
	local pose = poseAt(TKEYS, tt)
	if walk == 1 then
		local s = math.sin(tt * 4.2)
		pose.RightHip = A(0.45 * s) pose.LeftHip = A(-0.45 * s) pose.RightKnee = A(-0.3 * math.max(0, -s)) pose.LeftKnee = A(-0.3 * math.max(0, s))
		pose.RightShoulder = A(-0.3 * s, 0, -0.1) pose.LeftShoulder = A(0.3 * s, 0, 0.1)
		tp = tp + V(0, 0.08 * math.abs(s), 0)
	end
	tuca.m:PivotTo(O * CF(tp) * CFrame.Angles(0, ty, 0))
	setPose(tuca, pose) tucaExpr(tt) tucaBlink(tt, tt > 19.4 and tt < 20.6)
end
local function props(t)
	local lt = t >= 28.6 and 0 or t
	local c = libroCF(lt)
	libro.CFrame = c pags.CFrame = c * pagOff
	moveDomino(lt)
	moveVoladores(t)
	if t >= 22.2 and t < 23.4 then
		local k = (t - 22.2) / 1.2
		setRing(anillo, V(-1.9, 4.2, -3.0), 1.5 + 30 * k, 0.5, 0.6, 0.1 + 0.9 * k)
	else setRing(anillo, V(0, -30, 0), 1, 0.1, 0.1, 1) end
	if t >= 27.8 and t < 28.35 then
		local k = (t - 27.8) / 0.55
		setRing(anilloR, RESP + V(0, 0.3 + 3.5 * k, 0), 1.6 + 0.6 * k, 0.25, 0.25, 0.1 + 0.9 * k)
	else setRing(anilloR, V(0, -30, 0), 1, 0.1, 0.1, 1) end
end
local function events(t)
	once('achu', t, 20.62, function() estornudo:Emit(60) nube:Emit(14) end)
	once('chispas', t, 22.2, function() chispas:Emit(50) end)
	for i = 1, #dom do once('polvo' .. i, t, T_HIT + (i - 1) * 0.28 + 0.45, function() polvo.Parent.WorldPosition = W(V(dom[i].px + 4, 0.5, -5)) polvo:Emit(18) end) end
end
-- ===== cámara {t0,t1,camA,camB,look,fov0,fov1,dutch,shake}
-- look: Vector3 local | {'max'|'leo'|'tuca', off} (off desde el centro de la cabeza) | {'tucaPie', off} (desde la raíz)
local SH = {
	{0.0, 0.9, V(-1.7, 5.4, 1.6), V(-1.75, 5.45, 0.9), {'max', V(0, 0.6, 0)}, 48, 44, 0},           -- 1 CU Max + cartel
	{0.9, 1.8, V(3.0, 7.5, 11.0), V(3.8, 8.2, 12.5), V(-1.0, 4.0, -3.0), 52, 56, 0},                -- 2 general
	{1.8, 2.6, V(4.2, 6.2, 2.6), V(3.8, 6.0, 1.6), {'leo', V(0, 0.8, 0)}, 48, 44, 0},               -- 3 Leo levanta el libro
	{2.6, 3.1, V(2.5, 6.0, 0.9), V(2.5, 6.0, 0.9), {'leo', V(0, 0.5, 0)}, 42, 42, 0, 0.12},         -- 4 BONK
	{3.1, 3.9, V(2.15, 5.0, 0.6), V(2.1, 5.0, 0.2), {'leo', V(0, -0.4, 0)}, 40, 40, 0},                -- 5 Leo aturdido
	{3.9, 4.8, V(-9.4, 5.4, 5.0), V(-9.8, 5.3, 4.8), {'tuca', V(0, -0.35, 0)}, 44, 40, 5},              -- 6 de reojo
	{4.8, 6.0, V(-1.85, 5.4, 0.6), V(-1.85, 5.4, -0.1), {'max', V(0, -0.5, 0)}, 46, 42, 0},         -- 7 Max tiembla
	{6.0, 7.0, V(3.8, 6.4, 2.6), V(3.4, 6.3, 1.6), {'leo', V(0, 0.6, 0)}, 48, 44, 0},               -- 8 libro-sombrero
	{7.0, 8.0, V(2.0, 5.0, 0.4), V(2.0, 5.0, 0.4), {'leo', V(0, -0.3, 0)}, 44, 44, 0},               -- 9 pose seria
	{8.0, 8.8, V(-1.85, 5.4, 0.3), V(-1.85, 5.4, -0.3), {'max', V(0, -0.5, 0)}, 44, 40, 0, 0.03},   -- 10 Max tiembla más
	{8.8, 9.8, V(0.1, 6.0, 4.8), V(0.1, 5.8, 3.8), V(0, 4.9, -3), 50, 46, 0},                       -- 11 dos personajes (40%)
	{9.8, 10.8, V(0.0, 16.0, -1.2), V(0.0, 15.2, -1.2), V(0, 3, -1.8), 52, 50, 0},                  -- 12 cenital
	{10.8, 12.0, V(-1.85, 5.4, 0.4), V(-1.85, 5.4, -0.4), {'max', V(0, -0.5, 0)}, 44, 38, 0},       -- 13 Max rojo
	{12.0, 12.9, V(-9.0, 6.2, 1.0), V(-8.8, 6.6, 0.4), {'tuca', V(0, -0.3, 0)}, 48, 52, 0},         -- 14 se levanta
	{12.9, 13.8, V(-13.0, 0.9, -3.6), V(-13.0, 0.9, -3.0), {'tucaPie', V(0, -2.3, 0)}, 50, 46, 0}, -- 15 zapatos
	{13.8, 14.8, V(2.05, 5.2, 0.5), V(2.05, 5.2, 0.5), {'leo', V(0, -0.4, 0)}, 44, 44, 0},           -- 16 Leo congelado
	{14.8, 15.8, V(-1.2, 5.7, -4.2), V(-1.4, 5.6, -3.9), {'tuca', V(0, 0, 0)}, 52, 44, -6},          -- 17 POV Max
	{15.8, 16.8, V(-1.85, 5.35, 0.2), V(-1.85, 5.35, -0.6), {'max', V(0, -0.45, 0)}, 42, 36, 0},    -- 18 Max rojo (90%)
	{16.8, 18.0, V(-8.5, 7.5, 8.5), V(-9.5, 8.2, 10.0), V(-3.5, 4.2, -2.6), 48, 52, 0},             -- 19 llega a la mesa
	{18.0, 19.0, V(-2.8, 5.5, 3.2), V(-2.8, 5.5, 2.3), V(-3.0, 5.0, -3.0), 44, 40, 0},             -- 20 perfil cara a cara
	{19.0, 19.8, V(-3.6, 5.2, 0.2), V(-3.5, 5.2, -0.4), {'tuca', V(0, 0, 0)}, 40, 36, 0},          -- 21 nariz
	{19.8, 20.6, V(-1.9, 5.3, -0.6), V(-1.9, 5.3, -1.0), {'max', V(0, -0.3, 0)}, 36, 34, 0},        -- 22 ojos de Max
	{20.6, 21.4, V(-2.8, 5.7, 2.2), V(-2.8, 5.7, 2.2), V(-3.0, 5.0, -3.0), 46, 46, 0, 0.15},       -- 23 ¡ACHÚ!
	{21.4, 22.0, V(-1.85, 5.3, -0.4), V(-1.85, 5.3, -0.4), {'max', V(0, -0.45, 0)}, 40, 40, 0},         -- 24 Max congelado
	{22.0, 22.8, V(-1.2, 5.8, 2.6), V(-1.0, 6.2, 4.2), V(-1.9, 4.6, -3), 46, 58, 4, 0.25},          -- 25 explota
	{22.8, 23.8, V(2.5, 6.0, 5.0), V(3.0, 6.3, 5.8), V(6.0, 5.0, -5.0), 52, 56, 0, 0.12},           -- 26 la onda al estante
	{23.8, 25.0, V(6.0, 6.5, 9.0), V(5.0, 7.0, 10.5), V(16, 4.0, -5), 54, 58, 0, 0.06},         -- 27 dominó
	{25.0, 26.0, V(3.4, 7.4, 2.6), V(3.1, 7.2, 1.8), V(1.9, 5.4, -3), 48, 44, 0},                   -- 28 lluvia sobre Leo (100%)
	{26.0, 27.0, V(-2.0, 8.5, 14.0), V(-2.0, 8.5, 14.0), V(5, 4.5, -4), 58, 58, 0},                 -- 29 silencio
	{27.0, 27.8, V(-6.5, 6.0, 4.0), V(-6.6, 6.6, 3.2), V(-3.5, 8.5, -7.0), 54, 50, 0},              -- 30 señala el cartel
	{27.8, 28.6, V(-1.9, 5.0, 9.5), V(-1.9, 5.1, 8.4), V(-1.9, 4.4, 3.6), 46, 42, 0},               -- 31 respawn + pulgar
	{28.6, 32.6, V(-1.7, 5.4, 1.6), V(-1.75, 5.45, 0.9), {'max', V(0, 0.6, 0)}, 48, 44, 0},         -- 32 loop (= plano 1)
}
local function shotAt(t) for i, s in ipairs(SH) do if t >= s[1] and t < s[2] then return i, s end end return #SH, SH[#SH] end
local lastShot = 0
local rng = Random.new(7)
local function headOf(act) local h = act.m:FindFirstChild('Head') return h and h.Position or act.hrp.Position end
local function camera(t)
	local i, s = shotAt(t)
	if i ~= lastShot then lastShot = i print('SHOT', i, s[1], s[2]) end
	local k = sm((t - s[1]) / (s[2] - s[1]))
	if i == #SH then k = sm((t - s[1]) / 0.9) end
	local p = W(s[3]:Lerp(s[4], k))
	local L, look = s[5]
	if typeof(L) == 'Vector3' then look = W(L)
	elseif L[1] == 'max' then look = (i == #SH or t < 22 or t >= 27.8) and (headOf(max) + O.Rotation * L[2]) or W(V(-1.9, 5, -3))
	elseif L[1] == 'leo' then look = headOf(leo) + O.Rotation * L[2]
	elseif L[1] == 'tuca' then look = headOf(tuca) + O.Rotation * L[2]
	elseif L[1] == 'tucaPie' then look = tuca.hrp.Position + O.Rotation * L[2] end
	local fov = lerp(s[6], s[7], k)
	local amp = s[9] or 0
	if s[9] and (i == 4 or i == 23) then amp = s[9] * (1 - cl((t - s[1]) / 0.4)) end
	if i == 25 then amp = 0.25 * (1 - cl((t - s[1]) / 0.8)) end
	local shake = amp > 0 and V(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)) * amp or V()
	cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable cam.Focus = CFrame.new(look)
	cam.FieldOfView = fov
	cam.CFrame = CFrame.lookAt(p + shake, look) * CFrame.Angles(0, 0, math.rad(90 + (s[8] or 0)))
end
-- ===== run
local DUR = 32.5
local function frame(tt) actors(tt) props(tt) events(tt) camera(tt) end
frame(0)
task.wait(2)
local T0 = os.clock() + 6
print('READY T0 fijado')
local done = false
RunS.RenderStepped:Connect(function()
	local fix = workspace:GetAttribute('BIB_FIX')
	if fix then verde.BackgroundTransparency = 1 negro.BackgroundTransparency = 1 frame(fix) return end
	local t = os.clock() - T0
	if t < 0 then verde.BackgroundTransparency = 0 negro.BackgroundTransparency = 1 frame(0) return end
	verde.BackgroundTransparency = 1
	local tt = math.min(t, DUR)
	frame(tt)
	negro.BackgroundTransparency = (t >= DUR) and 0 or 1
	if t >= DUR and not done then done = true print('DONE') end
end)
