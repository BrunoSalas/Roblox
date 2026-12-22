-- Ep 1: Si dices "no me gusta", tus pies te delatan
local M = require(script.Parent.Motor) local E = M.nuevo("Pies") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad = math.sin, math.cos, math.rad
E.voces(1)
E.actor("Max", "Max") E.actor("Leo", "Leo") E.actor("Ella", "Ella") E.actor("Frutera", "Barista")
E.esconderZona(-116, -112, 20, 24) E.esconderZona(-94, -77, 9, 18)
local POSTE = V(-114, 0, 14)
local AUTO = V(46, 0.2, 2) local ELLA = V(112, 0, 3) local MAXF = V(108.9, 0, 3) local LEOF = V(97, 0, 7.5) local FRUTA2 = V(84, 0, 8)
local poste, puesto, cuerda, auto, tazon, frutas = nil, nil, {}, nil, nil, nil
function E.construir(F)
	poste = {} for i = 1, 8 do poste[i] = E.parte("Poste", V(0.7, 1.5, 0.7), C3(255, 190, 40)) end
	poste.luz = E.parte("Farol", V(2.2, 0.7, 2.2), C3(255, 250, 220), M.NEON) poste.base = E.parte("Base", V(2, 0.6, 2), C3(60, 60, 70))
	local W, O, R_ = C3(200, 140, 80), C3(255, 255, 255), C3(235, 60, 60)
	local d = {{"Mesa", V(7, 0.4, 3.4), CF(0, 2.6, 0), W}, {"Frente", V(7, 2.4, 0.3), CF(0, 1.3, -1.6), C3(90, 200, 120)}}
	for i, x in ipairs({-3.2, 3.2}) do table.insert(d, {"Palo", V(0.35, 7, 0.35), CF(x, 3.5, 1.3), W}) end
	for i = 0, 6 do table.insert(d, {"Toldo", V(1, 0.25, 4.6), CF(-3 + i, 7.1, -0.3) * CFrame.Angles(rad(-12), 0, 0), i % 2 == 0 and R_ or O}) end
	local col = {C3(255, 60, 60), C3(255, 160, 30), C3(255, 225, 60), C3(120, 210, 70)}
	for i = 0, 11 do table.insert(d, {"Fruta", V(0.95, 0.95, 0.95), CF(-2.9 + (i % 6) * 1.15, 3.25, -0.8 + math.floor(i / 6) * 1.2), col[i % 4 + 1], nil, M.BOLA}) end
	puesto = E.grupo(d)
	for i = 1, 2 do cuerda[i] = E.parte("Cuerda", V(0.25, 0.25, 1), C3(235, 200, 130)) end
	auto = M.auto(F, C3(80, 160, 255))
	tazon = E.grupo({{"Tazon", V(1.1, 2.4, 2.4), CF(0, 0.2, 0) * CFrame.Angles(0, 0, rad(90)), C3(150, 95, 60), nil, M.CIL}, {"F1", V(1, 1, 1), CF(-0.5, 1.0, 0.1), col[1], nil, M.BOLA}, {"F2", V(1, 1, 1), CF(0.5, 1.0, -0.3), col[2], nil, M.BOLA}, {"F3", V(0.9, 0.9, 0.9), CF(0, 1.1, 0.6), col[4], nil, M.BOLA}})
	E.estallido(V(-44, 3, 6), 8.45, 1.6, 46, col, {tam = 1, vel = 15, alto = 22, g = 34, piso = 0.6})
	E.estallido(V(-44, 3, 6), 8.45, 1.6, 20, {W, O, R_}, {tam = 1.1, vel = 13, alto = 18, g = 34, piso = 0.4, forma = Enum.PartType.Block})
	E.estallido(function() return V(106.5, 0.4, 3) end, 15.9, 0.9, 14, {C3(225, 225, 230)}, {tam = 1.4, vel = 6, alto = 5, g = 6, tr = 0.35, desvanece = true})
end
-- el poste se dobla
E.fx(0, 5.3, function(t)
	local k = 0.12 + 0.55 * u(t, 1.2, 2.2) - 0.5 * u(t, 2.25, 2.45) + 0.12 * sin(t * 26) * (t > 2.3 and math.max(0, 1 - (t - 2.3)) or 0.15)
	local q = CF(POSTE + V(0, 0.2, 0)) poste.base.CFrame = q * CF(0, 0.3, 0)
	for i = 1, 8 do local a = -k * 0.24 * math.max(0, i - 2) q = q * CFrame.Angles(0, 0, a) * CF(0, 1.35, 0) poste[i].CFrame = q * CF(0, -0.65, 0) end
	poste.luz.CFrame = q
end, function() for i = 1, 8 do poste[i].CFrame = M.FUERA end poste.luz.CFrame = M.FUERA poste.base.CFrame = M.FUERA end)
-- Max bandera: manos en el poste, cuerpo jalado hacia +x
local function bandera(t)
	local k = u(t, 1.2, 2.2) local c = POSTE + V(4.55 + 0.9 * k + 0.12 * sin(t * 31), 5.0 - 0.7 * k + 0.12 * sin(t * 23), -0.7)
	local up, back = V(-1, 0.05, 0).Unit, V(0, 0, 1) local right = up:Cross(back).Unit
	return {root = CFrame.fromMatrix(c, right, up, right:Cross(up)), foco = c, a = suma(P.piernas(t * 24), {LeftShoulder = vv(168, 0, 6), RightShoulder = vv(168, 0, -6), Neck = vv(-12, 0, 0), Waist = vv(5 * sin(t * 24))})}
end
E.seg("Max", 0, 2.3, bandera)
local X0, X1 = -108, -30
local function xMax(t) if t < 7.0 then return X0 + (t - 2.3) * 11.5 else local a = X0 + 4.7 * 11.5 return a + (t - 7) * 22 end end
E.seg("Max", 2.3, 9.1, function(t) local x = xMax(t) local z = 14 + (6 - 14) * u(t, 2.3, 3.4)
	return {p = V(x, 0, z), d = V(1, 0, -0.12), a = P.arrastre(x * 1.25, t), inc = CFrame.Angles(rad(12), 0, 0)} end)
E.seg("Leo", 5.0, 9.1, function(t) local x = xMax(t) + 0.5 - 6 * u(t, 7.2, 8.6) local o = {p = V(x, 0, 12.2), d = V(1, 0, -0.05), a = P.correr(x * 0.8, 0.75)}
	return E.mirar(o, "Leo", V(x, 4.6, 5)) end)
E.fx(5.2, 8.45, function() puesto.poner(CF(-44, 0.2, 6)) end, puesto and puesto or function() if puesto then puesto.poner(nil) end end)
E.seg("Frutera", 6.8, 9.1, function(t) return {p = V(-37.5, 0, 13), d = V(-0.9, 0, -0.5), a = t < 8.4 and suma(P.resp(t), P.DUDA) or P.panico(t)} end)
-- amarrado al auto
local function arr(t) return t < 13.15 and 0 or (0.5 * 13 * (t - 13.15) ^ 2) end
E.fx(9.1, 15.85, function(t) local x = AUTO.X + math.min(arr(t), 200) auto.poner(CF(x, 0.2, AUTO.Z) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0, 0, t > 13.15 and rad(2.5 * sin(t * 30)) or 0))
	local e = E.espalda("Max") if e then for i, s in ipairs({-0.55, 0.55}) do local a, b = V(x + 7.9, 2.6, AUTO.Z + s * 2.2), e * V(s * 1.7, -0.7, 0.4) cuerda[i].Size = V(0.28, 0.28, (a - b).Magnitude) cuerda[i].CFrame = CFrame.lookAt((a + b) / 2, b) end end
end, function() if auto then auto.poner(nil) cuerda[1].CFrame = M.FUERA cuerda[2].CFrame = M.FUERA end end)
local faja E.fx(9.1, 15.85, function() local e = E.espalda("Max") faja = faja or E.parte("Faja", V(2.35, 0.35, 1.5), C3(235, 200, 130)) if e then faja.CFrame = e * CF(0, -0.55, 0) end end, function() if faja then faja.CFrame = M.FUERA end end)
E.seg("Max", 9.1, 15.85, function(t) local x = AUTO.X + 13.2 + arr(t)
	if t < 13.05 then local tw = ven(t, 11.0, 11.1, 11.9, 12.0) return {p = V(x, 0, AUTO.Z), d = V(0.35, 0, -1), a = suma(P.resp(t), P.CRUZADOS, {LeftKnee = vv(-10 * math.abs(sin(t * 20)) * tw), RightKnee = vv(-10 * math.abs(sin(t * 20 + 1)) * tw), Neck = vv(4, 0, 0)})} end
	return {p = V(x, 0, AUTO.Z), d = V(1, 0, -0.15), a = P.arrastre(x * 1.1, t), inc = CFrame.Angles(rad(14), 0, 0)} end)
E.seg("Leo", 9.1, 13.6, function(t) local o = {p = V(AUTO.X + 19.5, 0, 5.4), d = V(-0.75, 0, -0.9), a = suma(P.resp(t, 1), hacia({}, P.DUDA, ven(t, 10.9, 11.15, 12, 12.4)))} return o end)
-- frente a ella
E.seg("Max", 15.85, 28.3, function(t)
	local x = 97 + (MAXF.X - 97) * (1 - (1 - lin(t, 15.85, 16.55)) ^ 2)
	if t < 16.55 then return {p = V(x, 0, MAXF.Z), d = V(1, 0, 0), a = hacia(P.arrastre(x * 1.2, t), P.VUELO, u(t, 16.2, 16.5)), inc = CFrame.Angles(rad(22 * (1 - u(t, 16.3, 16.6))), 0, 0)} end
	local tw = 1 - u(t, 18.95, 19.1) local d = V(1, 0, 0) local a = P.resp(t)
	a = suma(a, {LeftHip = vv(12 * tw * math.max(0, sin(t * 26))), RightHip = vv(12 * tw * math.max(0, -sin(t * 26))), LeftKnee = vv(-24 * tw * math.max(0, sin(t * 26))), RightKnee = vv(-24 * tw * math.max(0, -sin(t * 26)))})
	if t < 19.1 then a = suma(a, {LeftShoulder = vv(18, 0, 10), RightShoulder = vv(18, 0, -10), LeftElbow = vv(60), RightElbow = vv(60)}) end
	if t > 21.9 then d = d:Lerp(V(-0.9, 0, -0.5), u(t, 21.9, 22.2)) end
	if t > 25.7 then d = V(-0.25, 0, -1) a = suma(a, hacia({}, P.SENALA, ven(t, 26.4, 26.7, 29, 30))) end
	return {p = MAXF, d = d, a = a} end)
E.seg("Ella", 15.85, 28.3, function(t)
	if t < 21.75 then local a = suma(P.resp(t, 2), hacia({}, {LeftShoulder = vv(30, 0, 14), RightShoulder = vv(30, 0, -14), LeftElbow = vv(75), RightElbow = vv(75)}, u(t, 16.9, 17.2))) return {p = ELLA, d = V(-1, 0, t > 19.6 and -0.25 or 0), a = a} end
	local k = lin(t, 21.75, 22.9) local pts = {ELLA, V(107.5, 0, -3.2), LEOF + V(3.1, 0, 0)} -- rodea a Max
	local q = k < 0.45 and pts[1]:Lerp(pts[2], k / 0.45) or pts[2]:Lerp(pts[3], (k - 0.45) / 0.55) local d = k < 0.45 and (pts[2] - pts[1]) or (pts[3] - pts[2])
	if t > 22.9 then return {p = pts[3], d = V(-1, 0, 0), a = suma(P.resp(t), P.DUDA)} end
	return {p = q, d = d, a = P.arrastre(t * 26, t), inc = CFrame.Angles(rad(12), 0, 0)} end)
E.seg("Leo", 15.85, 28.3, function(t)
	if t < 24.45 then local a = suma(P.resp(t, 1), hacia({}, P.PULGAR, ven(t, 17, 17.3, 20, 20.4)), hacia({}, P.DUDA, ven(t, 22.95, 23.2, 24.3, 24.5))) return {p = LEOF, d = t < 21.8 and V(1, 0, -0.5) or V(1, 0, 0), a = a} end
	local k = lin(t, 24.45, 25.35) local a, b = LEOF, FRUTA2 + V(3.0, 0, 0) if k >= 1 then return {p = b, d = V(-1, 0, 0), a = suma(P.resp(t), P.DUDA)} end
	return {p = a:Lerp(b, k), d = V(-1, 0, 0), a = P.arrastre(t * 26, t), inc = CFrame.Angles(rad(12), 0, 0)} end)
E.seg("Frutera", 21, 28.3, function(t) return {p = FRUTA2, d = V(1, 0, t < 25.3 and -0.5 or 0), a = suma(P.resp(t), P.JARRA)} end)
E.fx(21, 28.3, function() local h = E.cabeza("Frutera") if h then tazon.poner(h * CF(0, 0.85, 0)) end end, function() if tazon then tazon.poner(nil) end end)
-- caras
E.cara("Max", 0, "miedo", 5.2, "miedo", 6.8, "preocupado", 8.4, "sorpresa", 9.1, "decidido", 10.9, "sospecha", 12.0, "decidido", 13.05, "sorpresa", 13.3, "miedo", 16.5, "sorpresa", 17.6, "preocupado", 19.0, "feliz", 21.8, "sorpresa", 25.7, "sospecha", 26.0, "feliz")
E.cara("Leo", 0, "feliz", 5.2, "sospecha", 8.4, "sorpresa", 9.1, "sospecha", 13.1, "sorpresa", 15.8, "feliz", 21.8, "sorpresa", 23.4, "preocupado", 24.4, "miedo")
E.cara("Ella", 0, "normal", 17, "feliz", 19.7, "feliz", 21.7, "miedo", 22.9, "sorpresa", 24.5, "sospecha") E.cara("Frutera", 0, "feliz", 8.4, "sorpresa", 21, "sospecha")
-- planos
local N = "norte"
E.focos.Bandera = function() return V(-109.6, 5.2, 13.5) end
E.focos.PiesMax = function() local b = E.base.Max return b and V(b.X, 1.0, b.Z) end
E.focos.Dos = function() return V(110.4, 4.3, 3) end
E.plano{t0 = 0, t1 = 1.3, s = "Bandera", d = V(0.25, 0.08, -1), dist = 11.5, lx = -1.2, fov = 52, mov = "in", dutch = 4}
E.plano{t0 = 1.3, t1 = 2.6, s = "Bandera", d = V(0.75, 0.25, -1), dist = 15, fov = 52, mov = "in", dutch = -5}
E.plano{t0 = 2.6, t1 = 4.0, s = "Max", d = V(0.8, 0.12, -1), dist = 11, fov = 52, mov = "in", ly = 0.2}
E.plano{t0 = 4.0, t1 = 5.2, s = "PiesMax", d = V(0.5, 0.18, -1), dist = 6.5, fov = 52, mov = "snap"}
E.plano{t0 = 5.2, t1 = 6.8, s = "Max", d = V(1, 0.14, -0.75), dist = 13, fov = 52, mov = "in", ly = 0.2, lz = 2.5, dutch = 3}
E.plano{t0 = 6.8, t1 = 7.9, s = "Max", d = V(0.9, 0.05, -0.8), dist = 6.8, fov = 50, mov = "in", ly = 0.9}
E.plano{t0 = 7.9, t1 = 9.1, p = V(-43, 3.5, 7), d = V(0.35, 0.22, -1), dist = 17, fov = 55, mov = "in", shake = 1.2, temblor = false}
E.plano{t0 = 9.1, t1 = 10.9, s = "Max", d = V(0.35, 0.08, -1), dist = 10.5, fov = 52, mov = "in", lx = -1, ly = 0.2}
E.plano{t0 = 10.9, t1 = 11.95, s = "Leo", d = V(-0.75, 0.05, -1), dist = 6, fov = 48, mov = "snap", ly = 0.7}
E.plano{t0 = 11.95, t1 = 13.1, s = "Max", d = V(0.3, 0.02, -1), dist = 6, fov = 48, mov = "in", ly = 0.7, dutch = 5}
E.plano{t0 = 13.1, t1 = 14.5, s = "Max", d = V(0.8, 0.25, -1), dist = 18, fov = 55, mov = "out", lx = -5, shake = 1.3}
E.plano{t0 = 14.5, t1 = 15.85, s = "Max", d = V(1, 0.1, -0.7), dist = 8.5, fov = 52, mov = "in", ly = 0.4, shake = 0.5, temblor = true}
E.plano{t0 = 15.85, t1 = 17.7, s = "Dos", d = V(0.02, 0.05, -1), dist = 9.5, fov = 48, mov = "in", ly = 0.2}
E.plano{t0 = 17.7, t1 = 18.75, p = V(109, 1.0, 3), d = V(0.25, 0.25, -1), dist = 5.2, fov = 50, mov = "in"}
E.plano{t0 = 18.75, t1 = 19.7, s = "Max", d = V(0.75, 0.05, -1), dist = 5.6, fov = 46, mov = "in", ly = 0.8}
E.plano{t0 = 19.7, t1 = 21.7, s = "Ella", d = V(-0.65, 0.05, -1), dist = 5.8, fov = 46, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 21.7, t1 = 23.3, p = V(104, 3.4, 4), d = V(0.1, 0.3, -1), dist = 19, fov = 55, mov = "in"}
E.plano{t0 = 23.3, t1 = 24.45, s = "Leo", d = V(0.45, 0.05, -1), dist = 6.5, fov = 48, mov = "snap", ly = 0.7, lx = 1, fijo = true}
E.plano{t0 = 24.45, t1 = 25.75, p = V(89.2, 3.8, 7.5), d = V(-0.05, 0.14, -1), dist = 18, fov = 52, mov = "in"}
E.plano{t0 = 25.75, t1 = 28.2, s = "Max", d = V(-0.25, 0.05, -1), dist = 5.8, fov = 46, mov = "in", ly = 0.7, fijo = true}
function E.ignora(a, b, t) return (typeof(b) ~= "string" and b.Name == "Poste" and t < 2.5) or (t > 13 and t < 16.6 and false) end
function E.mini() return V(-107.5, 5.4, 3.2), V(-110.4, 5.4, 13.4), 46 end E.miniT = 1.0
return E
