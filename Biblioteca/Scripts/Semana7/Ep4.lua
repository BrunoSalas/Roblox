-- Ep 4: Si este semáforo se pone en verde, desaparecemos todos
local M = require(script.Parent.Motor) local E = M.nuevo("Semaforo") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad = math.sin, math.cos, math.rad
E.voces(4)
E.actor("Max", "Max") E.actor("Leo", "Leo") E.actor("Senor", "Tendero") E.actor("Vecina", "Vecino11", {color = {["^V_Torso$"] = C3(120, 220, 130), ["^V_Panza$"] = C3(120, 220, 130), ["^V_BrazoSup$"] = C3(120, 220, 130)}}) E.actor("Senora", "Vendedora")
E.actor("P1", "Vecino1") E.actor("P2", "Vecino7") E.actor("P3", "Vecino5") E.actor("P4", "Ella") E.actor("C1", "Salvavidas") E.actor("C2", "GuardiaMetro")
E.esconderZona(-94, -77, 9, 18) E.esconderZona(-82, -80, 21, 23) E.esconderZona(-49, -47, 21, 23) E.esconderZona(-49, -47, -23, -21) E.esconderZona(-82, -80, -23, -21) E.esconderZona(-63, -60, -25, -22) E.esconderZona(-36, -33, -21, -18)
local X, Z = -66, 15.6 -- poste
local TV = 13.8 -- verde
local autos, sem, luzR, luzA, luzV, cont, contT, boton, carrito, letrero, pincel = {}, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
local COL = {C3(255, 90, 90), C3(255, 205, 60), C3(90, 200, 120), C3(90, 160, 255), C3(190, 120, 240), C3(255, 150, 60), C3(245, 245, 250), C3(255, 120, 180)}
function E.construir(F)
	for i = 1, 8 do autos[i] = M.auto(F, COL[i]) end
	local D = C3(48, 50, 62)
	sem = E.grupo({{"Base", V(3, 0.8, 3), CF(0, 0.4, 0), C3(255, 205, 60)}, {"Poste", V(8.4, 0.9, 0.9), CF(0, 4.4, 0) * CFrame.Angles(0, 0, rad(90)), D, nil, M.CIL}, {"Caja", V(3.4, 8.4, 2), CF(0, 12.2, 0), D}, {"Marco", V(4.4, 2.8, 1.6), CF(0, 17.8, 0), D},
		{"Panel", V(2.2, 2.2, 0.7), CF(0, 4.3, -0.7), C3(255, 205, 60)}, {"Vis1", V(2.8, 0.25, 1.4), CF(0, 16.1, -1.4), D}, {"Vis2", V(2.8, 0.25, 1.4), CF(0, 13.5, -1.4), D}, {"Vis3", V(2.8, 0.25, 1.4), CF(0, 10.9, -1.4), D}})
	luzR = E.parte("Rojo", V(0.4, 2.2, 2.2), C3(255, 40, 40), M.NEON, M.CIL) luzA = E.parte("Ambar", V(0.4, 2.2, 2.2), C3(110, 85, 30), nil, M.CIL) luzV = E.parte("Verde", V(0.4, 2.2, 2.2), C3(30, 80, 45), nil, M.CIL)
	cont = E.parte("Contador", V(4, 2.4, 0.2), C3(20, 20, 26)) contT = M.texto(cont, Enum.NormalId.Front, "∞", C3(255, 70, 70), C3(20, 20, 26))
	boton = E.parte("Boton", V(0.6, 1.4, 1.4), C3(240, 40, 50), nil, M.CIL)
	local d = {{"Caja", V(6, 3, 3), CF(0, 2.6, 0), C3(230, 60, 60)}, {"Tapa", V(6.4, 0.3, 3.4), CF(0, 4.2, 0), C3(255, 245, 225)}, {"Palo", V(0.3, 6, 0.3), CF(0, 7, 0.6), C3(200, 200, 205)}, {"Rot", V(5, 1.4, 0.1), CF(0, 2.8, -1.56), C3(255, 245, 225)}}
	for _, x in ipairs({-2, 2}) do for _, z in ipairs({-1.5, 1.5}) do table.insert(d, {"Rueda", V(0.4, 1.8, 1.8), CF(x, 0.9, z) * CFrame.Angles(0, rad(90), 0), C3(45, 45, 52), nil, M.CIL}) end end
	for i = 0, 7 do local a = i * math.pi / 4 table.insert(d, {"Sombrilla", V(3.6, 0.2, 2.9), CF(0, 10, 0.6) * CFrame.Angles(0, a, 0) * CF(1.7, -0.45, 0) * CFrame.Angles(0, 0, rad(-20)), i % 2 == 0 and C3(255, 90, 90) or C3(255, 255, 255)}) end
	for i = 0, 4 do table.insert(d, {"Empanada", V(1, 0.6, 0.8), CF(-2 + i, 4.6, -0.6), C3(225, 160, 80), nil, M.BOLA}) end
	carrito = E.grupo(d) M.texto(carrito.n.Rot, Enum.NormalId.Front, "EMPANADAS", C3(200, 40, 50))
	letrero = E.grupo({{"Pata", V(0.4, 4, 0.4), CF(-2.4, 2, 0), C3(150, 100, 60)}, {"Pata", V(0.4, 4, 0.4), CF(2.4, 2, 0), C3(150, 100, 60)}, {"Tabla", V(7.4, 4.4, 0.3), CF(0, 5.6, 0), C3(255, 250, 235)}, {"Gota", V(0.3, 1.1, 0.12), CF(-1.6, 3.1, -0.14), C3(220, 40, 50)}, {"Gota", V(0.3, 0.7, 0.12), CF(1.9, 3.2, -0.14), C3(220, 40, 50)}})
	M.texto(letrero.n.Tabla, Enum.NormalId.Front, "SI CAMBIA A VERDE\nDESAPARECEMOS\nTODOS", C3(220, 40, 50))
	pincel = E.grupo({{"Mango", V(1.8, 0.25, 0.25), CF(0, 0, 0) * CFrame.Angles(0, 0, rad(90)), C3(200, 150, 90), nil, M.CIL}, {"Punta", V(0.5, 0.6, 0.3), CF(0, 1.1, 0), C3(220, 40, 50)}})
	for i = 1, 5 do E.estallido(V(-56 + i * 14, 0.6, i % 2 == 0 and 9 or -3), 16.0 + i * 0.08, 1.3, 12, {C3(225, 225, 230)}, {tam = 2.2, vel = 9, alto = 6, g = 6, tr = 0.35, desvanece = true}) end
end
local cuenta = {{5.85, "10"}, {6.55, "9"}, {7.3, "8"}, {8.1, "7"}, {9.0, "6"}, {9.8, "5"}, {10.6, "4"}, {11.5, "3"}, {12.4, "2"}, {13.2, "1"}, {TV, "0"}}
E.fx(0, 25, function(t)
	local c = CF(X, 0.6, Z + 3) sem.poner(c) local r90 = CFrame.Angles(0, rad(90), 0)
	luzR.CFrame = c * CF(0, 14.8, -1.05) * r90 luzA.CFrame = c * CF(0, 12.2, -1.05) * r90 luzV.CFrame = c * CF(0, 9.6, -1.05) * r90
	local v = t >= TV if luzR.Material ~= (v and Enum.Material.SmoothPlastic or M.NEON) then luzR.Material = v and Enum.Material.SmoothPlastic or M.NEON luzR.Color = v and C3(90, 30, 30) or C3(255, 40, 40) luzV.Material = v and M.NEON or Enum.Material.SmoothPlastic luzV.Color = v and C3(60, 255, 110) or C3(30, 80, 45) end
	cont.CFrame = c * CF(0, 17.8, -0.95) local tx = "∞" for _, x in ipairs(cuenta) do if t >= x[1] then tx = x[2] end end if contT.Text ~= tx then contT.Text = tx contT.TextColor3 = v and C3(90, 255, 130) or C3(255, 70, 70) end
	boton.CFrame = c * CF(0, 4.3, -1.25 + (t > 5.78 and t < 6.05 and 0.25 or 0)) * r90
	for i, a in ipairs(autos) do local carril = i % 2 local x0 = -50 + math.floor((i - 1) / 2) * 19 + carril * 3 local z = carril == 1 and 9 or -4 local x = x0 if t > 16.0 then local q = t - 16.0 - i * 0.04 if q > 0 then x = x0 - 80 * q * q end end
		local tem = (t > 6 and t < TV and 0.05 or 0.02) * sin(t * 40 + i) a.poner(x > -230 and CF(x, 0.2 + tem, z) or nil) end
end)
E.fx(17.4, 25, function() carrito.poner(CF(-60, 0.2, 5) * CFrame.Angles(0, rad(12), 0)) letrero.poner(CF(-49.5, 0.2, 7.5) * CFrame.Angles(0, rad(-14), 0)) local m = E.mano("Senora") if m then pincel.poner(CF((m * CF(0, -0.3, -0.1)).Position) * CFrame.Angles(0, 0, rad(-20)) * CF(0, 0.5, 0)) end end)
-- conductores sentados (se van con su auto)
local function chofer(i) return function(t) local carril = i % 2 local x = -50 + math.floor((i - 1) / 2) * 19 + carril * 3 if t > 16.0 then local q = t - 16.0 - i * 0.04 if q > 0 then x = x - 80 * q * q end end if x < -225 then return nil end
	return {root = CF(x + 1.1, 5.2, carril == 1 and 7.7 or -5.3) * CFrame.Angles(0, rad(90), 0), a = suma(P.SIENTA, P.resp(t), t > 6 and t < TV and {Neck = vv(6 * sin(t * 12))} or {})} end end
E.seg("C1", 0, 25, chofer(1)) E.seg("C2", 0, 25, chofer(2))
-- Max protege el botón
E.seg("Max", 0, 12.6, function(t) local a = suma(P.resp(t), P.ABIERTOS, {Waist = vv(0, 3 * sin(t * 5))}) if t > 5.8 then a = suma(P.resp(t), hacia(P.ABIERTOS, P.panico(t), u(t, 5.9, 6.2))) end
	if t > 6.9 then a = suma(P.resp(t), P.panico(t)) end return {p = V(X + (t > 4.7 and -0 or 0), 0, 14.2 - (t > 4.9 and 0 or 0)), y = 0.2, d = (t > 4.9 and t < 6.9) and V(0.9, 0, -0.75) or V(0, 0, -1), a = a} end)
-- trepa y tapa la luz
E.seg("Max", 12.6, 15.9, function(t) local k = u(t, 12.6, 13.1) local y = 4 + 10.4 * k return {root = CF(X, y, Z + 0.4) * CFrame.Angles(0, t < 13.2 and math.pi or math.pi * (1 - u(t, 13.2, 13.4)), 0), a = t < 13.2 and suma(P.TAPA, P.piernas(t * 20, 0.7)) or suma({LeftShoulder = vv(168, 0, -14 + (t > 14.9 and 0 or 3 * sin(t * 30))), RightShoulder = vv(168, 0, 14), LeftHip = vv(35, 0, -10), RightHip = vv(35, 0, 10), LeftKnee = vv(-60), RightKnee = vv(-60)}, {Neck = vv(t > 14.9 and -14 or 6, t > 14.9 and 12 * sin((t - 14.9) * 5) or 0)})} end)
E.seg("Leo", 4.7, 13.3, function(t) if t < 5.0 then local x = -58 - 5 * lin(t, 4.7, 5.0) return {p = V(x, 0, 14.2), y = 0.2, d = V(-1, 0, 0), a = P.caminar(x * 1.6)} end
	if t < 10.4 then return {p = V(-61.6, 0, 15.6), y = 0.2, d = V(-0.15, 0, -1), a = t < 6 and suma(P.resp(t), {RightShoulder = vv(20, 0, 78), RightElbow = vv(6), Waist = vv(0, 0, -10), LeftShoulder = vv(-8, 0, -30), LeftElbow = vv(60)}) or suma(P.panico(t))} end
	return {p = V(-61.4, 0, 12.4), y = 0.2, d = V(-0.25, 0, -1), a = suma({LeftHip = vv(0), RightHip = vv(0), LeftKnee = vv(-90), RightKnee = vv(-90)}, P.resp(t), hacia(P.DUDA, P.ABRAZO, u(t, 11.7, 12))), pies = {"V_Pierna"}} end)
-- confesiones
E.seg("Senor", 5.5, 16.6, function(t) return {p = V(-77, 0, 10.5), d = t < 15 and V(0.55, 0, -1) or V(0.9, 0, -0.4), a = suma(P.resp(t), hacia({}, P.DUDA, ven(t, 6.9, 7.1, 13, 13.4)), {LeftKnee = vv(-6 * math.abs(sin(t * 16))), RightKnee = vv(-6 * math.abs(cos(t * 16)))})} end)
E.seg("Vecina", 5.5, 16.6, function(t) return {p = V(-82.4, 0, 9.6), d = t < 8.5 and V(1, 0, -0.5) or V(0.7, 0, -1), a = suma(P.resp(t, 2), hacia({}, P.SENALA, ven(t, 8.5, 8.7, 10.1, 10.4)))} end)
for i, n in ipairs({"P1", "P2", "P3", "P4"}) do E.seg(n, 0, 16.6, function(t) return {p = V(-94 + i * 5.2 - (i > 2 and 13 or 0) + 0, 0, 21.6 - (i % 2) * 2.2), d = V(1, 0, -0.75), a = t < 6 and P.resp(t, i) or t < TV and suma(P.resp(t), P.panico(t + i)) or suma(P.resp(t, i), {LeftShoulder = vv(110, 0, 20), RightShoulder = vv(110, 0, -20), LeftElbow = vv(70), RightElbow = vv(70), Neck = vv(-12)})} end) end
-- después: calle vacía, vendedora y letrero
E.seg("Senora", 17.4, 25, function(t) return {p = V(-55.2, 0, 4.2), d = t < 20 and V(-0.2, 0, -1) or V(-0.55, 0, -1), a = suma(P.resp(t), hacia(P.ABIERTOS, P.JARRA, u(t, 19.8, 20.1)), hacia({}, {LeftShoulder = vv(80, 0, 40), LeftElbow = vv(60, 0, -60)}, ven(t, 22.4, 22.6, 24.2, 25)))} end)
E.seg("Max", 19.9, 25, function(t) return {p = V(-64.6, 0, 1.6), d = t < 20.7 and V(1, 0, 0.1) or V(1, 0, -0.4), a = suma(P.resp(t), hacia({}, P.SENALA, ven(t, 20.7, 20.9, 22.1, 22.4)), hacia({}, P.CRUZADOS, u(t, 22.5, 22.8)))} end)
E.seg("Leo", 19.9, 25, function(t) return {p = V(-69.4, 0, 9), d = V(1, 0, -0.3), a = suma(P.resp(t, 1), P.DUDA)} end)
E.cerrados = function(a, t) return t > TV + 0.1 and t < 14.85 and a ~= "C2" end
E.cara("Max", 0, "miedo", 1.4, "decidido", 5.0, "sospecha", 5.85, "sorpresa", 6.9, "miedo", 13.8, "miedo", 14.9, "preocupado", 19.9, "sospecha", 22.5, "sospecha") E.cara("Leo", 0, "feliz", 5.9, "sorpresa", 7, "miedo", 11.4, "miedo", 12, "feliz", 19.9, "sorpresa")
E.cara("Senor", 0, "miedo", 14.9, "sorpresa") E.cara("Vecina", 0, "sorpresa", 8.5, "decidido", 10.3, "miedo") E.cara("Senora", 0, "decidido", 20.2, "sospecha", 22.3, "feliz") for _, n in ipairs({"P1", "P2", "P3", "P4", "C1", "C2"}) do E.cara(n, 0, "preocupado", 5.9, "miedo", 14.9, "sorpresa") end
E.plano{t0 = 0, t1 = 1.4, p = V(X, 5.2, 14), d = V(0.12, -0.08, -1), dist = 13, fov = 56, mov = "in", ly = 2.6, dutch = 4}
E.plano{t0 = 1.4, t1 = 3.3, p = V(-40, 2, 3), p2 = V(-30, 2, 3), d = V(-0.75, 0.55, -1), dist = 52, lejos = true, fov = 54, mov = "in"}
E.plano{t0 = 3.3, t1 = 4.75, p = V(X, 12.5, 18), d = V(0.35, -0.3, -1), dist = 24, lejos = true, fov = 50, mov = "in"}
E.plano{t0 = 4.75, t1 = 5.85, p = V(-63.2, 4.4, 15), d = V(0.12, 0.02, -1), dist = 11.5, fov = 50, mov = "in"}
E.plano{t0 = 5.85, t1 = 6.15, p = V(X, 18.4, 18), d = V(0.05, -0.05, -1), dist = 7, fov = 46, mov = "snap"}
E.plano{t0 = 6.15, t1 = 6.95, s = "Max", d = V(0.3, 0.02, -1), dist = 5.4, fov = 48, mov = "snap", ly = 0.7, shake = 1, fijo = true}
E.plano{t0 = 6.95, t1 = 8.5, s = "Senor", d = V(0.4, 0.03, -1), dist = 6, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 8.5, t1 = 10.4, s = "Vecina", d = V(0.75, 0.05, -1), dist = 6.6, fov = 48, mov = "in", ly = 0.6, fijo = true}
E.plano{t0 = 10.4, t1 = 12.6, s = "Leo", d = V(-0.1, 0.06, -1), dist = 6.6, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 12.6, t1 = 13.8, p = V(X, 13.6, 17), d = V(0.3, -0.12, -1), dist = 19, fov = 52, mov = "in", shake = 0.5, temblor = true}
E.plano{t0 = 13.8, t1 = 14.9, p = V(-72, 8.4, 15), d = V(0.12, 0.0, -1), dist = 27, fov = 54, mov = "in"}
E.plano{t0 = 14.9, t1 = 15.95, p = V(X, 15.6, 16.5), d = V(-0.12, 0.02, -1), dist = 8.4, fov = 48, mov = "in"}
E.plano{t0 = 15.95, t1 = 17.4, p = V(-52, 3, 3), d = V(-0.9, 0.34, -1), dist = 34, lejos = true, fov = 58, mov = "out", shake = 1.8, temblor = false}
E.plano{t0 = 17.4, t1 = 19.9, p = V(-57.4, 5.2, 5), d = V(0.1, 0.06, -1), dist = 15, fov = 54, mov = "in", ly = 0.4}
E.plano{t0 = 19.9, t1 = 20.7, p = V(-49.8, 5.7, 7), d = V(-0.1, 0.03, -1), dist = 11, fov = 50, mov = "snap"}
E.plano{t0 = 20.7, t1 = 22.35, s = "Max", d = V(0.6, 0.04, -1), dist = 6, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 22.35, t1 = 24.4, s = "Senora", d = V(-0.35, 0.03, -1), dist = 6.6, fov = 48, mov = "in", ly = 0.7, lx = -0.4, fijo = true}
function E.ignora(a, b, t) return a == "C1" or a == "C2" end
function E.mini() return V(X + 1.2, 6, 1.6), V(X, 8.6, 17), 62 end E.miniT = 12.45
return E
