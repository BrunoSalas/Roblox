-- Ep 3: Si debes dinero, lo cargas en la espalda
local M = require(script.Parent.Motor) local E = M.nuevo("Deuda") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad = math.sin, math.cos, math.rad
E.voces(3)
E.actor("Max", "Max") E.actor("Leo", "Leo")
E.actor("Panadero", "Heladero", {esc = 0.85}) E.actor("Nina", "Vecino8", {esc = 0.62, color = {["^V_Torso$"] = C3(255, 120, 180), ["^V_Brazo"] = C3(255, 120, 180)}}) E.actor("Senor", "Tendero", {esc = 0.85}) E.actor("R4", "Vecino3", {esc = 0.8}) E.actor("R5", "Vecino7", {esc = 0.8}) E.actor("Doña", "Abuela", {esc = 0.8})
E.actor("Nino", "Vecino1", {esc = 0.6, color = {["^V_Torso$"] = C3(255, 160, 40), ["^V_Brazo"] = C3(255, 160, 40), ["^V_Antebrazo$"] = C3(120, 80, 56)}}) E.actor("Gerente", "Policia", {quitar = {"GorraCopa", "GorraBanda", "GorraVisera", "Escudo", "Placa", "Radio", "Antena", "Funda", "ParcheHombro"}, color = {["^V_Torso$"] = C3(60, 62, 78), ["^V_Brazo"] = C3(60, 62, 78), ["^V_Antebrazo$"] = C3(60, 62, 78), ["^Corbata$"] = C3(220, 40, 50)}, extra = {{"Copa", V(1.3, 1.1, 1.1), CF(0, 1.35, 0) * CFrame.Angles(0, 0, rad(90)), C3(35, 35, 42), nil, M.CIL}, {"Ala", V(0.15, 1.7, 1.7), CF(0, 0.82, 0) * CFrame.Angles(0, 0, rad(90)), C3(35, 35, 42), nil, M.CIL}}})
E.esconderZona(-94, -77, 9, 18)
local PILA = {"Panadero", "Nina", "Senor", "R4", "R5", "Doña"} local ALT = {4.2, 7.9, 10.6, 13.9, 17.0, 20.3}
local Z = 4
local function xLeo(t) if t < 8.2 then return -96 + t * 2.0 elseif t < 10.6 then return -78 + (t - 8.2) * 3 end return 0 end
local banco, pierna, helado, globo
function E.construir(F)
	local B, G, D = C3(250, 244, 226), C3(70, 170, 110), C3(255, 205, 70)
	local d = {{"Cuerpo", V(18, 11, 12), CF(0, 5.5, 0), B}, {"Base", V(20, 1, 14), CF(0, 0.5, 0), C3(205, 200, 190)}, {"Friso", V(20, 2, 14), CF(0, 12, 0), G}, {"Techo", V(16, 1.6, 11), CF(0, 13.8, 0), C3(205, 200, 190)}, {"Puerta", V(4, 6.4, 0.4), CF(0, 4.2, -6.1), C3(110, 70, 45)}}
	for i = 0, 3 do table.insert(d, {"Columna", V(10, 1.5, 1.5), CF(-7.8 + i * 5.2, 6, -6.4) * CFrame.Angles(0, 0, rad(90)), C3(255, 255, 255), nil, M.CIL}) end
	for _, x in ipairs({-5.2, 5.2}) do table.insert(d, {"Ventana", V(3, 3, 0.3), CF(x, 6.6, -6.05), C3(120, 200, 255)}) end
	table.insert(d, {"Moneda", V(0.6, 4, 4), CF(0, 16.4, -3) * CFrame.Angles(0, rad(90), 0), D, nil, M.CIL}) table.insert(d, {"Letrero", V(12, 1.7, 0.3), CF(0, 12, -7.1), G})
	banco = E.grupo(d) M.texto(banco.n.Letrero, Enum.NormalId.Front, "BANCO", C3(255, 255, 255)) local t = M.texto(banco.n.Moneda, Enum.NormalId.Left, "$", C3(150, 95, 10)) t.Rotation = 0 M.texto(banco.n.Moneda, Enum.NormalId.Right, "$", C3(150, 95, 10))
	pierna = {} for i = 1, 2 do pierna[i] = E.grupo({{"Pierna", V(2.2, 5, 2.2), CF(0, 3.2, 0), C3(70, 120, 235)}, {"Zapato", V(2.8, 1.3, 4.4), CF(0, 0.65, -0.8), C3(235, 60, 60)}}) end
	helado = E.grupo({{"Cono", V(0.9, 0.35, 0.35), CF(0, 0, 0) * CFrame.Angles(0, 0, rad(90)), C3(220, 165, 95), nil, M.CIL}, {"Bola", V(0.75, 0.75, 0.75), CF(0, 0.65, 0), C3(255, 150, 200), nil, M.BOLA}})
	for _, x in ipairs({14.75, 15.35, 15.95}) do E.estallido(function(t) return V(0, 0.4, 2) end, x, 0.7, 14, {C3(225, 225, 230)}, {tam = 1.6, vel = 11, alto = 5, g = 7, tr = 0.35, desvanece = true}) end
	E.estallido(V(-22, 0.6, Z), 19.95, 1.1, 40, {C3(235, 235, 235), C3(255, 220, 90)}, {tam = 1.9, vel = 17, alto = 12, g = 20, tr = 0.2, desvanece = true})
end
-- pila sobre Leo
local function pila(t, i) local x = xLeo(t) local h = ALT[i] local s = sin(t * 3.2) * 0.012 * h * h * 0.35 return CF(x - 0.6 + s, h, Z + 0.25 * sin(t * 2.3 + i) * h * 0.05) * CFrame.Angles(0, rad(-90 + 0), 0) end
for i, n in ipairs(PILA) do
	E.seg(n, 0, 10.6, function(t) local mirarCam = (n == "Panadero" and t > 4.5 and t < 5.6) or (n == "Nina" and t > 5.5 and t < 6.5) or (n == "Senor" and t > 6.4 and t < 8.3) or n == "Doña"
		local yaw = mirarCam and rad(70) or 0 local a = suma(i == 1 and P.HORCAJ or P.INDIO, P.resp(t, i), {Waist = vv(0, 0, 3 * sin(t * 3.2 + i * 0.5))}) if n == "Doña" then a = suma(a, P.saludo(t)) end if n == "Nina" then a = hacia(a, suma(a, P.SOSTIENE), 1) end if n == "R4" then a = suma(a, P.CRUZADOS) end
		local cf = pila(t, i) * CFrame.Angles(0, yaw, 0) return {root = cf + V(0, 0.9, 0), a = a} end)
end
E.fx(0, 10.6, function() local m = E.mano("Nina") if m then helado.poner(CF((m * CF(0, -0.35, -0.2)).Position + V(0, 0.35, 0)) ) end end, function() if helado then helado.poner(nil) end end)
E.seg("Leo", 0, 10.6, function(t) local x = xLeo(t) return {p = V(x, 0, Z), d = V(1, 0, t < 1.7 and -0.35 or -0.1), a = suma(P.CARGA, P.caminar(x * 1.7, 0.8), {Waist = vv(0, 0, 3 * sin(t * 6))})} end)
E.seg("Max", 0, 1.65, function(t) return {p = V(-89.2 + math.max(0, t - 1.6) * 3, 0, 0.2), d = V(-1, 0, -0.1), a = suma(P.resp(t), P.DUDA)} end)
-- Max livianito
E.seg("Max", 8.2, 10.55, function(t) return {p = V(-70 + (t - 8.2) * 0.5, 0, -4), d = V(0.15, 0, -1), a = P.baile(t)} end)
-- el niño y el chicle (avenida, x = -24)
local XM = -22
E.seg("Max", 10.55, 14.6, function(t) local k = u(t, 10.72, 10.84) * (1 - u(t, 14.25, 14.4)) return {p = V(XM, 0, Z), d = V(0.2, 0, -1), a = suma(P.resp(t), hacia(t < 10.72 and P.baile(t) or {}, P.CARGA, k * 0.75), hacia({}, {RightShoulder = vv(120, 0, 20), RightElbow = vv(60)}, ven(t, 13.4, 13.6, 14.1, 14.3)))} end)
E.seg("Nino", 10.55, 14.95, function(t)
	if t < 10.75 then local k = lin(t, 10.55, 10.75) return {root = CF(XM - 0.2, 12 - 4.4 * k, Z + 1.0) * CFrame.Angles(0, rad(-10), 0), a = P.VUELO} end
	if t < 14.3 then return {root = CF(XM - 0.2, 7.5 + 0.08 * sin(t * 6), Z + 1.35) * CFrame.Angles(rad(-8), rad(-10), 0), a = suma(P.HORCAJ, P.resp(t), hacia({}, P.SENALA, ven(t, 11, 11.2, 12.9, 13.2)))} end
	local k = lin(t, 14.3, 14.75) return {root = CF(XM - 0.2 - 5 * k, 7.5 + 3 * sin(k * math.pi) - 5.4 * k, Z + 1.3 + k) * CFrame.Angles(0, rad(60 * k), 0), a = P.festejo(t)} end)
-- el banco camina (de +x a -x)
local function xBanco(t) return 42 - 40 * lin(t, 14.2, 16.2) end
local function salto(t) return lin(t, 19.4, 19.95) end
E.fx(14.45, 24, function(t)
	local x, y, r = xBanco(t), 5.4 + 0.5 * math.abs(sin((t - 14.45) * 5.2)), rad(3) * sin((t - 14.45) * 5.2)
	if t > 16.2 then y = 5.4 r = rad(1) * sin(t * 3) end
	if t >= 19.4 then local k = salto(t) x = 2 + (XM - 2) * k y = 5.4 + 16 * sin(k * math.pi) * 0.9 + (7.0 - 5.4) * k r = 0 if k >= 1 then y = 7.05 + 0.12 * sin(t * 22) * 1 r = rad(1.6) * sin(t * 9) end end
	banco.poner(CF(x, y, Z + (t >= 19.4 and 1.5 * salto(t) or 0)) * CFrame.Angles(0, t < 19.4 and rad(35) or rad(35) * (1 - salto(t)), r))
	for i = 1, 2 do local f = (t - 14.45) * 5.2 + i * math.pi local l = t < 16.2 and math.max(0, sin(f)) or 0 if t < 19.4 then pierna[i].poner(CF(x, 0.2, Z) * CFrame.Angles(0, rad(35), 0) * CF(i == 1 and -5 or 5, l * 2.2, -1.5 - (t < 16.2 and cos(f) * 1.8 or 0))) elseif t < 19.95 then pierna[i].poner(CF(x, y - 5.2, Z) * CF(i == 1 and -5 or 5, 0, -1)) else pierna[i].poner(CF(XM, y - 0.4, Z + 1.5) * CF(i == 1 and -11 or 11, 0, 0) * CFrame.Angles(0, 0, rad(i == 1 and -70 or 70)) ) end end
end)
E.seg("Gerente", 14.45, 23, function(t) local x = xBanco(t) if t < 16.2 then return nil end if t < 19.4 then return {root = CF(2, 5.4 + 14.9 + 2.55, Z) * CFrame.Angles(0, rad(35), 0) * CF(0, 0, -3.6), a = suma(P.resp(t), hacia(P.JARRA, P.SENALA, ven(t, 17, 17.3, 18.3, 18.6)))} end
	return {root = CF(xBanco(t) + (XM - 2) * salto(t), 25.1 + 14 * sin(salto(t) * math.pi), Z + 1.5 * salto(t) - 3.4), a = t < 20 and P.festejo(t) or suma(P.resp(t), P.JARRA)} end)
E.seg("Max", 14.6, 24, function(t)
	if t < 19.95 then return {p = V(XM, 0, Z), d = V(1, 0, -0.8), a = suma(P.resp(t), t > 15 and {LeftKnee = vv(-8 * math.abs(sin(t * 18))), RightKnee = vv(-8 * math.abs(cos(t * 18)))} or {}, t > 18.5 and P.panico(t) or P.DUDA)} end
	return {p = V(XM, 0, Z - 4.4), d = V(0.12, 0, -1), a = suma(P.TAPA, {Waist = vv(-8, 0, 1.5 * sin(t * 22)), LeftKnee = vv(-38), RightKnee = vv(-38), LeftHip = vv(28), RightHip = vv(28), Neck = vv(6)})} end)
E.seg("Leo", 20.4, 24, function(t) local x = -36 + lin(t, 20.4, 21.2) * 7.2 if t < 21.2 then return {p = V(x, 0, -4.2), d = V(1, 0, -0.1), a = P.caminar(x * 1.7)} end return {p = V(x, 0, -4.2), d = V(0.75, 0, -1), a = suma(P.resp(t), P.PULGAR)} end)
E.seg("Nina", 20.4, 24, function(t) local x = -36 + lin(t, 20.4, 21.2) * 7.2 return {root = CF(x + 0.05, 6.75 + 0.06 * sin(t * 12), -4.2 + 0.7) * CFrame.Angles(0, rad(t < 21.2 and -85 or -35), 0), a = suma(P.HORCAJ, P.SOSTIENE, P.resp(t))} end)
E.cerrados = function(a, t) return a == "Leo" and t > 21.95 and t < 22.4 end
E.cara("Leo", 0, "preocupado", 2, "miedo", 8.2, "preocupado", 20.4, "feliz", 21.2, "sospecha", 22, "feliz") E.cara("Max", 0, "sospecha", 8.2, "feliz", 10.7, "sorpresa", 11.4, "sospecha", 13.1, "preocupado", 14.4, "feliz", 14.9, "miedo", 16.4, "preocupado", 18.5, "miedo")
E.cara("Panadero", 0, "sospecha") E.cara("Nina", 0, "decidido", 20.4, "feliz") E.cara("Senor", 0, "decidido") E.cara("R4", 0, "normal") E.cara("R5", 0, "sospecha") E.cara("Doña", 0, "feliz") E.cara("Nino", 0, "sorpresa", 10.8, "decidido", 14.2, "feliz") E.cara("Gerente", 0, "decidido", 17, "sospecha", 19.9, "feliz")
E.focos.Torre = function(t) return V(xLeo(t), 10, Z) end E.focos.CaraPila = E.focos.Panadero
E.plano{t0 = 0, t1 = 1.65, s = "Torre", d = V(0.55, -0.16, -1), dist = 15.5, lejos = true, fov = 58, mov = "in", ly = -0.4, lx = 1.6, dutch = 4}
E.plano{t0 = 1.65, t1 = 3.1, s = "Leo", d = V(0.8, 0.05, -1), dist = 9, fov = 50, mov = "in", ly = 1.4}
E.plano{t0 = 3.1, t1 = 4.5, s = "Doña", d = V(0.35, 0.12, -1), dist = 6.4, fov = 50, mov = "in", ly = 0.1}
E.plano{t0 = 4.5, t1 = 5.5, s = "Cara_Panadero", d = V(0.2, 0.04, -1), dist = 5, fov = 46, mov = "snap", ly = -0.1}
E.plano{t0 = 5.5, t1 = 6.42, s = "Cara_Nina", d = V(0.2, 0.04, -1), dist = 4.2, fov = 46, mov = "snap", ly = -0.1}
E.plano{t0 = 6.42, t1 = 8.2, s = "Cara_Senor", d = V(0.2, 0.04, -1), dist = 5, fov = 46, mov = "in", ly = -0.1, dutch = 4}
E.plano{t0 = 8.2, t1 = 10.55, s = "Max", d = V(-0.1, 0.02, -1), dist = 11, fov = 54, mov = "in", ly = 1.2, fijo = true}
E.plano{t0 = 10.55, t1 = 11.9, p = V(XM, 5.4, Z), d = V(0.3, 0.1, -1), dist = 11.5, fov = 50, mov = "in", ly = 0.4, shake = 1.2}
E.plano{t0 = 11.9, t1 = 13.1, s = "Cara_Nino", d = V(0.3, 0.16, -1), dist = 5.4, fov = 48, mov = "in", ly = -0.5, fijo = true}
E.plano{t0 = 13.1, t1 = 14.6, p = V(XM, 4.6, Z), d = V(-0.25, 0.06, -1), dist = 10, fov = 50, mov = "in"}
E.plano{t0 = 14.6, t1 = 16.3, p = V(16, 8.5, Z), p2 = V(3, 9.5, Z), d = V(-0.75, -0.05, -1), dist = 34, lejos = true, fov = 58, mov = "in", shake = 1.6, temblor = true, dutch = 3}
E.plano{t0 = 16.3, t1 = 18.5, s = "Gerente", d = V(-0.42, -0.08, -1), dist = 7.4, fov = 50, mov = "in", ly = 0.1}
E.plano{t0 = 18.5, t1 = 19.4, s = "Max", d = V(0.8, 0.08, -1), dist = 5.6, fov = 48, mov = "snap", ly = 0.7, fijo = true}
E.plano{t0 = 19.4, t1 = 20.6, p = V(XM, 9.5, Z), d = V(0.35, 0.03, -1), dist = 36, lejos = true, fov = 58, mov = "in", shake = 0.6, temblor = true}
E.plano{t0 = 20.6, t1 = 21.15, s = "Max", d = V(0.1, -0.02, -1), dist = 7.4, fov = 50, mov = "in", ly = 0.4, fijo = true}
E.plano{t0 = 21.15, t1 = 23, p = V(-26.6, 5.2, -2), d = V(0.02, 0.0, -1), dist = 17, fov = 52, mov = "in"}
function E.ignora(a, b, t) if typeof(b) ~= "string" then return false end return (t < 10.7 and a ~= "Max" and b ~= "Max") or ((a == "Nino" or b == "Nino") and (a == "Max" or b == "Max")) or (a == "Leo" and b == "Nina") end
function E.mini() return V(-80.4, 5.6, -9.5), V(-86.6, 8.2, 4), 66 end E.miniT = 4.6
return E
