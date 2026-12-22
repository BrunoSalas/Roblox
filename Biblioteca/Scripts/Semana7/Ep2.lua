-- Ep 2: Cuando mamá se enoja, la casa se encoge
local M = require(script.Parent.Motor) local E = M.nuevo("Casa") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad = math.sin, math.cos, math.rad
E.voces(2)
E.actor("Max", "Max", {}) E.actor("Leo", "Leo") E.actor("Mama", "Mama") E.actor("Abuela", "Abuela") E.actor("V1", "Vecino1") E.actor("V2", "Vecino11")
E.esconderZona(-104.5, -66.5, 34, 68, -1) E.esconderZona(-62.5, -24, 34, 68, -1) E.esconderZona(-147, -108, 34, 68, -1)
E.esconderZona(-146, -24, 25.5, 26.7) E.esconderZona(-94, -77, 9, 18) E.esconderZona(-82, -80, 21, 23) E.esconderZona(-104.6, -99.4, 23, 25) E.esconderZona(-49, -47, 21, 23) E.esconderZona(-115, -113, 21, 23)
local C = CF(-85.5, 0, 36) local S = CF(600, 0, 0) -- casa y cuarto aislado
local casa, leo, tercera, cuarto, luces, jarron, rabia
-- escala de la casa en el tiempo (golpes cortos)
local function golpe(t, t0, a, b) local k = lin(t, t0, t0 + 0.22) local r = k >= 1 and 0.05 * math.exp(-(t - t0 - 0.22) * 7) * sin((t - t0) * 40) or 0 return a + (b - a) * k + r end
local function eCuarto(t) if t < 1.7 then return golpe(t, 0.02, 0.86, 0.55) elseif t < 7.2 then return golpe(t, 6.7, 0.57, 0.46) else return 0.46 end end
local function eCasa(t) if t < 4.4 then return t < 3.3 and golpe(t, 2.5, 1, 0.76) or golpe(t, 3.5, 0.76, 0.55) elseif t < 15.95 then return golpe(t, 11.25, 0.5, 0.27) elseif t < 19.6 then return golpe(t, 15.95, 0.27, 1) else return golpe(t, 19.85, 1, 0.27) end end
function E.construir(F)
	local Z = workspace.CiudadDeMax.Residencial
	local fuera = function(p) return p.Name ~= "Vidrio" end
	casa = M.clonar(F, Z.CasaDeMax, C, fuera) leo = M.clonar(F, Z.CasaDeLeo, CF(-43.5, 0, 36), fuera) tercera = M.clonar(F, Z.ed_CASA_0_0, CF(-127.5, 0, 36), fuera)
	local col = {C3(255, 70, 70), C3(90, 220, 110), C3(255, 220, 70), C3(90, 160, 255)}
	local d = {} for i = 0, 17 do table.insert(d, {"Foquito", V(0.9, 0.9, 0.9), CF(-17 + i * 2, 27.4 - 0.5 * math.abs(sin(i * 0.9)), -0.9), col[i % 4 + 1], M.NEON, M.BOLA}) end
	for i = 0, 13 do local a = i / 14 * math.pi * 2 table.insert(d, {"Corona", V(1.1, 1.1, 1.1), CF(cos(a) * 1.9, 13.6 + sin(a) * 1.9, -1), C3(40, 150, 70), nil, M.BOLA}) end
	table.insert(d, {"Mono", V(1.6, 0.9, 0.5), CF(0, 11.9, -1.4), C3(230, 40, 50)})
	luces = E.grupo(d)
	-- cuarto: 30 x 13 x 20, abierto hacia la cámara
	local PA, PI = C3(238, 186, 118), C3(150, 98, 66)
	local q = {{"Piso", V(30, 0.6, 70), CF(0, -0.31, -24), PI}, {"Techo", V(31, 0.8, 70), CF(0, 11.4, -24), C3(236, 226, 210)}, {"Fondo", V(30, 11.4, 0.6), CF(0, 5.7, 10.4), PA}, {"LadoA", V(0.6, 11.4, 70), CF(-15, 5.7, -24), C3(226, 160, 100)}, {"LadoB", V(0.6, 11.4, 70), CF(15, 5.7, -24), C3(226, 160, 100)},
		{"Zocalo", V(29.5, 0.7, 0.3), CF(0, 0.35, 10), C3(255, 255, 255)}, {"Cuadro", V(4, 3, 0.2), CF(-5, 6.6, 10), C3(90, 60, 40)}, {"Lienzo", V(3.4, 2.4, 0.1), CF(-5, 6.6, 9.86), C3(130, 200, 250)}, {"Sol", V(0.05, 1, 1), CF(-4.2, 7, 9.78) * CFrame.Angles(0, rad(90), 0), C3(255, 225, 80), nil, M.CIL},
		{"Tronco", V(0.8, 1.4, 0.8), CF(10, 0.7, 7), C3(120, 78, 48)}}
	for i = 0, 3 do table.insert(q, {"Pino", V(5.4 - i * 1.25, 1.9, 5.4 - i * 1.25), CF(10, 2.2 + i * 1.7, 7) * CFrame.Angles(0, i * 0.5, 0), C3(38, 140 + i * 10, 70)}) end
	for i = 0, 11 do local a = i * 2.4 local r = 2.7 - math.floor(i / 3) * 0.6 table.insert(q, {"Esfera", V(0.7, 0.7, 0.7), CF(10 + cos(a) * r, 1.9 + math.floor(i / 3) * 1.7, 7 + sin(a) * r), col[i % 4 + 1], M.NEON, M.BOLA}) end
	table.insert(q, {"Estrella", V(1.2, 1.2, 1.2), CF(10, 9.3, 7) * CFrame.Angles(0, 0, rad(45)), C3(255, 220, 60), M.NEON})
	for i, x in ipairs({7.2, 12.6, 9}) do table.insert(q, {"Regalo", V(1.6, 1.4, 1.6), CF(x, 0.7, 3.8 + i * 0.2), col[i]}) table.insert(q, {"Cinta", V(1.65, 1.45, 0.35), CF(x, 0.71, 3.8 + i * 0.2), C3(255, 255, 255)}) end
	-- mesa con cena
	table.insert(q, {"Mesa", V(8, 0.4, 4.2), CF(0, 2.7, 6.5), C3(230, 50, 60)}) for _, x in ipairs({-3.5, 3.5}) do for _, z in ipairs({5, 8}) do table.insert(q, {"Pata", V(0.4, 2.6, 0.4), CF(x, 1.3, z), C3(120, 78, 48)}) end end
	table.insert(q, {"Fuente", V(0.2, 3, 3), CF(0, 3, 6.5) * CFrame.Angles(0, 0, rad(90)), C3(255, 255, 255), nil, M.CIL}) table.insert(q, {"Pavo", V(1.7, 1.4, 1.9), CF(0, 3.7, 6.5), C3(200, 120, 50), nil, M.BOLA})
	for _, x in ipairs({-0.9, 0.9}) do table.insert(q, {"Pierna", V(1.1, 0.5, 0.5), CF(x, 3.7, 5.9) * CFrame.Angles(0, 0, x > 0 and 0.5 or -0.5), C3(215, 140, 65), nil, M.CIL}) end
	for _, x in ipairs({-2.8, 2.8}) do table.insert(q, {"Plato", V(0.15, 1.4, 1.4), CF(x, 3, 6) * CFrame.Angles(0, 0, rad(90)), C3(255, 255, 255), nil, M.CIL}) table.insert(q, {"Vaso", V(0.9, 0.5, 0.5), CF(x + 1, 3.4, 6.6) * CFrame.Angles(0, 0, rad(90)), C3(120, 200, 255), nil, M.CIL, 0.2}) end
	cuarto = E.grupo(q) for _, n in ipairs({"Piso", "Techo", "LadoA", "LadoB", "Fondo"}) do cuarto.n[n].CastShadow = false end
	rabia = E.parte("Rabia", V(40, 40, 0.5), C3(205, 36, 46)) rabia.CFrame = CF(600, 5, 46)
	local j = {} for i = 0, 8 do local a = i * 2.1 table.insert(j, {"Pedazo", V(0.9 - i * 0.04, 0.25, 0.7), CF(cos(a) * (0.4 + i * 0.14), 0.2 + (i % 3) * 0.12, sin(a) * (0.4 + i * 0.14)) * CFrame.Angles(i, i * 2, i * 0.7), i % 2 == 0 and C3(70, 130, 230) or C3(250, 250, 255)}) end
	for i = 0, 3 do table.insert(j, {"Flor", V(0.6, 0.6, 0.6), CF(-1 + i * 0.6, 0.35, -0.7), col[i % 3 + 1], nil, M.BOLA}) end
	jarron = E.grupo(j)
	for _, x in ipairs({{2.5, 3.5, 11}, {3.5, 3, 11}, {11.25, 4, 9}, {15.95, 5, 9}, {19.85, 5, 9}}) do E.estallido(V(-85.5, 1, 33), x[1], 0.8, 20, {C3(255, 255, 255), C3(235, 225, 210)}, {tam = 1.7, vel = x[3], alto = 7, g = 8, tr = 0.35, desvanece = true}) end
end
E.fx(1.7, 4.4, function(t) casa.poner(C, eCasa(t)) luces.poner(C, eCasa(t)) leo.poner(CF(-43.5, 0, 36)) tercera.poner(CF(-127.5, 0, 36)) end)
E.fx(11.1, 24, function(t) local e = eCasa(t) casa.poner(C, e) luces.poner(C, e) local g = t < 19.85 and 1 or golpe(t, 19.95, 1, 0.27) leo.poner(CF(-43.5, 0, 36), g == 1 and 1 or g) tercera.poner(CF(-127.5, 0, 36), g) end)
local function cuello(on) for n, l in pairs({Max = {"BufandaRollo", "BufandaPunta", "BufandaAtras", "Fleco0"}, Leo = {"CuelloBlanco"}}) do for _, k in ipairs(l) do for _, p in ipairs(E.A[n].por[k] or {}) do p.Transparency = on and 0 or 1 end end end end
E.fx(11.5, 15.98, function() cuello(false) end, function() cuello(true) end) E.fx(20.1, 24, function() cuello(false) end, function() cuello(true) end)
E.fx(0, 1.7, function(t) cuarto.poner(S, V(eCuarto(t) * 1.2, eCuarto(t), eCuarto(t) * 1.2)) jarron.poner(S * CF(4.5, 0, -1)) end, function() if cuarto then cuarto.poner(nil) end end)
E.fx(4.4, 11.1, function(t) cuarto.poner(S, V(eCuarto(t) * 1.2, eCuarto(t), eCuarto(t) * 1.2)) jarron.poner(S * CF(3.9, 0, -0.2)) end, function() if cuarto then cuarto.poner(nil) jarron.poner(nil) end end)
-- actores en el cuarto
local function en(x, z) return V(600 + x, 0, z) end
E.seg("Max", 0, 1.7, function(t) local k = u(t, 0.05, 0.25) return {p = en(-1.6, -2), y = 0, d = V(0.1, 0, -1), a = suma(hacia(P.resp(t), P.TAPA, k), {Neck = vv(-8 * k), LeftKnee = vv(-22 * k), RightKnee = vv(-22 * k), LeftHip = vv(16 * k), RightHip = vv(16 * k), Waist = vv(0, 0, 4 * sin(t * 18))})} end)
E.seg("Leo", 0, 1.7, function(t) return {p = en(3.6, 1.2), y = 0, d = V(-0.6, 0, -1), a = suma(P.panico(t), {LeftKnee = vv(-20), RightKnee = vv(-20), LeftHip = vv(14), RightHip = vv(14)})} end)
E.seg("Leo", 4.4, 7.2, function(t) local x = 3.9 + 0.35 * sin(t * 3) return {p = en(x, -2.1), y = 0, d = V(-0.25, 0, -1), a = suma(P.resp(t), P.ABIERTOS, {Neck = vv(0, 18 * sin(t * 4)), LeftShoulder = vv(-40, 0, 20), RightShoulder = vv(-40, 0, -20)}, t > 6.7 and {Waist = vv(-14), LeftKnee = vv(-20), RightKnee = vv(-20), LeftHip = vv(16), RightHip = vv(16)} or {})} end)
E.seg("Max", 4.4, 7.2, function(t) return {p = en(-3.6, 0), y = 0, d = V(0.9, 0, -0.6), a = suma(P.resp(t), P.DUDA)} end)
E.seg("Mama", 4.4, 7.2, function(t) return {p = en(-0.2, 1.5), y = 0, d = t < 5.6 and V(0.5, 0, -0.9) or V(0.45, 0, -1), a = suma(P.resp(t), P.JARRA, t > 5.7 and {Waist = vv(-8), Neck = vv(4)} or {})} end)
E.seg("Max", 7.2, 11.1, function(t) return {p = en(-3.3, -1.6), y = 0, d = V(0.55, 0, -1), a = suma(P.AGACHADO, P.resp(t), {Neck = vv(0, t > 8.4 and 0 or -25), Waist = vv(0, 0, 2 * sin(t * 20) * u(t, 10.4, 10.6))})} end)
E.seg("Leo", 7.2, 11.1, function(t) return {p = en(3.0, -1.6), y = 0, d = V(-0.45, 0, -1), a = suma(P.AGACHADO, P.resp(t, 1), hacia({}, {RightShoulder = vv(50, 0, -20), RightElbow = vv(40)}, ven(t, 8.5, 8.8, 10.2, 10.4)))} end)
E.seg("Mama", 7.2, 11.1, function(t) return {p = en(0, 40), y = 0, d = V(0, 0, -1), a = suma(P.resp(t), P.JARRA, {Waist = vv(-12 * u(t, 10.35, 10.5)), Neck = vv(0, 0, 3 * sin(t * 34) * u(t, 10.35, 10.5))})} end)
-- cabezas por las ventanas de la casa encogida: ventanas altas a x=±9, y=21 (x escala)
local function ventana(x, t, k) local e = eCasa(t) local yo = 21 * e return {p = V(-85.5 + x * e, 0, 36.1 + 1.08), y = yo - 5.62, d = V(0, 0, -1), a = suma({Waist = vv(-24), Neck = vv(20 + 3 * sin(t * 6 + k), 8 * sin(t * 2.2 + k)), LeftShoulder = vv(-10), RightShoulder = vv(-10)}), sube = 0} end
E.seg("Max", 11.5, 16.0, function(t) return ventana(9, t, 0) end) E.seg("Leo", 11.5, 16.0, function(t) return ventana(-9, t, 2) end)
E.seg("Mama", 11.1, 16.0, function(t) return {p = V(-94.5, 0, 28.5), d = t < 12.2 and V(0.7, 0, 0.8) or V(0.3, 0, -1), a = suma(P.resp(t), P.JARRA)} end)
E.seg("Mama", 16.0, 24, function(t) local k = u(t, 18.7, 19.0) return {p = V(-84, 0, 27.6), d = t < 17.0 and V(-0.3, 0, -1) or V(1, 0, -0.35), a = suma(P.resp(t), hacia(P.JARRA, {LeftShoulder = vv(35, 0, 16), RightShoulder = vv(35, 0, -16), LeftElbow = vv(70), RightElbow = vv(70), Waist = vv(-12), Neck = vv(-10), LeftKnee = vv(-18), RightKnee = vv(-18), LeftHip = vv(14), RightHip = vv(14)}, k))} end)
E.seg("Abuela", 16.4, 24, function(t) local k = lin(t, 16.4, 17.0) local p = V(-68, 0, 27):Lerp(V(-78.4, 0, 27.2), k) if k < 1 then return {p = p, d = V(-1, 0, 0), a = P.caminar(k * 14, 1)} end return {p = p, d = V(-1, 0, -0.4), a = suma(P.resp(t), P.JARRA, {Waist = vv(-6)})} end)
E.seg("Max", 16.0, 19.7, function(t) return {p = V(-92, 0, 29.5), d = V(0.6, 0, -1), a = suma(P.resp(t), t < 17 and P.festejo(t) or P.DUDA)} end)
E.seg("Leo", 16.0, 19.7, function(t) return {p = V(-97.5, 0, 30), d = V(0.8, 0, -1), a = suma(P.resp(t, 1), t < 17 and P.festejo(t, 1) or {})} end)
E.seg("Max", 20.1, 24, function(t) return ventana(9, t, 0) end) E.seg("Leo", 20.1, 24, function(t) return ventana(-9, t, 2) end)
E.seg("V1", 20.2, 24, function(t) return {p = V(-43.5, 0, 38), y = 0.2, d = V(-0.4, 0, -1), a = P.panico(t)} end)
E.seg("V2", 20.2, 24, function(t) return {p = V(-125, 0, 37.1), y = 0.35, d = V(0.3, 0, -1), a = {Waist = vv(-24), Neck = vv(18, 20 * sin(t * 3))}} end)
E.seg("V1", 1.7, 4.4, function(t) return {p = V(-72, 0, 24), d = V(-0.7, 0, 0.5), a = t < 2.5 and P.resp(t) or suma(P.panico(t), {})} end)
E.cara("Max", 0, "miedo", 4.4, "sospecha", 7.2, "decidido", 8.4, "preocupado", 10.3, "miedo", 11.5, "miedo", 12.3, "preocupado", 16, "feliz", 17.4, "sorpresa", 20, "miedo")
E.cara("Leo", 0, "miedo", 4.4, "feliz", 6.6, "sorpresa", 7.2, "preocupado", 8.5, "feliz", 10.3, "miedo", 16, "feliz", 18, "sorpresa", 20.2, "miedo", 21.4, "feliz")
E.cara("Mama", 0, "decidido", 4.4, "sospecha", 5.7, "decidido", 10.3, "decidido", 13.8, "sospecha", 16, "normal", 17.1, "sorpresa", 18.8, "miedo") E.cara("Abuela", 0, "sospecha", 17.1, "decidido", 19.8, "decidido") E.cara("V1", 0, "normal", 2.5, "sorpresa", 20, "miedo") E.cara("V2", 20, "sorpresa")
E.focos.Cuarto = function() return V(600.5, 3.2, 0) end E.focos.Casita = function() return V(-85.5, 4.6, 34) end
E.plano{t0 = 0, t1 = 1.75, p = V(599.2, 4.0, 0), d = V(0.05, -0.02, -1), dist = 11, fov = 50, mov = "in", dutch = 4, shake = 1.4}
E.plano{t0 = 1.75, t1 = 4.4, p = V(-85.5, 13.5, 36), p2 = V(-85.5, 9.5, 36), d = V(0.35, 0.02, -1), dist = 46, lejos = true, fov = 48, mov = "in", shake = 0.5}
E.plano{t0 = 4.4, t1 = 5.65, s = "Leo", d = V(-0.25, 0.12, -1), dist = 8.4, fov = 50, mov = "in", ly = -0.4, fijo = true}
E.plano{t0 = 5.65, t1 = 6.65, s = "Mama", d = V(-0.45, 0, -1), dist = 5.6, fov = 46, mov = "snap", ly = 0.7, fijo = true}
E.plano{t0 = 6.65, t1 = 7.2, p = V(600.6, 3.2, 0), d = V(0, 0.0, -1), dist = 15, fov = 52, mov = "in", shake = 1.6}
E.plano{t0 = 7.2, t1 = 8.5, p = V(599.8, 3.0, 0), d = V(-0.06, 0.0, -1), dist = 15.5, fov = 50, mov = "in", dutch = 5}
E.plano{t0 = 8.5, t1 = 10.3, s = "Leo", d = V(-0.35, 0.02, -1), dist = 6.2, fov = 48, mov = "in", ly = 0.1, lx = 0.1, fijo = true}
E.plano{t0 = 10.3, t1 = 11.1, p = V(600, 5.0, 40), d = V(0.05, -0.06, -1), dist = 4.6, fov = 44, mov = "snap", shake = 1, temblor = true}
E.plano{t0 = 11.1, t1 = 12.3, p = V(-87.5, 5, 33), d = V(0.12, 0.12, -1), dist = 21, fov = 52, mov = "in", shake = 1.5}
E.plano{t0 = 12.3, t1 = 13.9, p = V(-85.2, 5.6, 34.6), d = V(-0.1, 0.05, -1), dist = 9.2, fov = 50, mov = "in"}
E.plano{t0 = 13.9, t1 = 15.0, s = "Mama", d = V(0.4, 0.05, -1), dist = 5.6, fov = 46, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 15.0, t1 = 15.95, p = V(-83.2, 5.6, 34.6), d = V(-0.25, 0.04, -1), dist = 6, fov = 46, mov = "in"}
E.plano{t0 = 15.95, t1 = 17.1, p = V(-86, 9, 32), d = V(-0.3, 0.05, -1), dist = 25, lejos = true, fov = 52, mov = "out", shake = 0.8}
E.plano{t0 = 17.1, t1 = 18.75, s = "Abuela", d = V(-0.75, 0.0, -1), dist = 6, fov = 46, mov = "in", ly = 0.6, fijo = true}
E.plano{t0 = 18.75, t1 = 19.7, s = "Mama", d = V(0.6, 0.18, -1), dist = 5.8, fov = 46, mov = "in", ly = 0.4, fijo = true}
E.plano{t0 = 19.7, t1 = 21.4, p = V(-86, 5.5, 34), d = V(0.12, 0.26, -1), dist = 40, lejos = true, fov = 54, mov = "in", shake = 1.8}
E.plano{t0 = 21.4, t1 = 23.6, p = V(-87.6, 5.7, 34.6), d = V(0.15, 0.06, -1), dist = 6.6, fov = 46, mov = "in"}
function E.ignora() return false end
function E.mini() return V(-84.0, 6.4, 22), V(-85.2, 6.6, 34.6), 50 end E.miniT = 12.6
return E
