-- Ep 8 (largo): Si nadie te dice "salud", sales volando
local M = require(script.Parent.Motor) local E = M.nuevo("Salud") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local A = CFrame.Angles
E.voces(8)
E.actor("Max", "Max", {extra = {{"Moco", V(0.27, 0.25, 0.22), CF(0, -0.02, -0.67), C3(238, 104, 92), nil, M.BOLA}}}) E.actor("Leo", "Leo")
E.actor("Senora", "Profesora", {quitar = {"LentesMarco", "Lente"}}) 
local bl = C3(244, 244, 250)
E.actor("Senor", "Tendero", {extra = {{"Barba", V(1.15, 0.6, 0.35), CF(0, -0.62, -0.55), bl, Enum.Material.Fabric}, {"Barba", V(1.0, 0.7, 0.35), CF(0, -1.15, -0.72), bl, Enum.Material.Fabric}, {"Barba", V(0.75, 0.7, 0.32), CF(0, -1.75, -0.86), bl, Enum.Material.Fabric}, {"Barba", V(0.42, 0.55, 0.3), CF(0, -2.25, -0.95), bl, Enum.Material.Fabric}}})
E.actor("V1", "Vecino1") E.actor("V2", "Vecino11") E.actor("V3", "Abuela") E.actor("V4", "Vecino9")
E.esconderZona(50, 55, 38, 40) E.esconderZona(35, 45, 30, 42, 0.45) E.esconderZona(22, 82, 25.8, 26.6)
local NALG = {"V_Muslo", "Falda"}
local PIERNAS = {LeftHip = vv(88), RightHip = vv(88), LeftKnee = vv(-88), RightKnee = vv(-88)}
local suelta, banca, maceta, bici, luna, silla, taza, helado, nubes, casco = nil, nil, nil, nil, nil, nil, nil, nil, {}, nil
local BX, POT, BIC = V(52.6, 0.3, 39), V(46.6, 0.3, 40.2), V(44.7, 0.3, 36.2)
local MB = V(48.7, 0, 37.0) -- Max junto a la banca
-- momentos de despegue
local D1, D2, D3, D4, D5, DA = 0.55, 24.45, 35.42, 68.35, 75.95, 58.25
-- ================= trayectorias =================
local function f1(t) if t < 7.2 then local k = 1 - (1 - lin(t, D1, 3.0)) ^ 2.6 return V(49 + k, 3.2 + 34 * k + 0.7 * sin(t * 2.2) * k, 36 + 2 * k) end local k = lin(t, 7.2, 8.02) return V(50, 37, 38):Lerp(V(52.5, 4.2, 50.3), k) + V(0, 3 * sin(k * pi), 0) end
local function f2(t) if t < 25.3 then local k = lin(t, D2, 25.3) return MB + V(0, 3.2 + 60 * k * k + 10 * k, 0) end if t < 28.35 then local k = 1 - (1 - lin(t, 25.3, 26.3)) ^ 3 return V(108, 74 + 16 * k + 0.5 * sin(t * 2.4), 75.5) end local k = lin(t, 28.35, 28.75) return V(108, 90 - 30 * k * k, 75.5) end
local function f3(t) if t < 36.4 then local k = lin(t, D3, 36.4) return V(48.8, 3.2 + 74 * k * k + 14 * k, 35.6) end return V(50, 150, 36) end
local function fB(t) local k = lin(t, 28.75, 29.3) return V(POT.X, 46 - 43.0 * k * k - 0 * k, POT.Z) end
local function fC(t) local k = lin(t, 46.4, 47.1) return V(58 - 9 * k, 46 - 44.6 * k, 37 - 1 * k) end
local function fA(t) local k = lin(t, DA, DA + 1.6) return V(56.3, 3.2 + 46 * k, 40.6) end
local function fL(t) if t < 79.9 then local k = lin(t, D5, D5 + 2.2) return V(53.2, 3.2 + 70 * k ^ 1.2, 37.6) end local k = lin(t, 79.9, 80.75) return V(53.2, 40 - 36 * k * k, 50.3) end
local function vuela(c, ry, rz, rx, t) return {root = CF(c) * A(rx or 0, ry or 0, rz or 0), foco = c, a = suma(P.VUELO, {LeftShoulder = vv(25 * sin(t * 15), 0, 0), RightShoulder = vv(-25 * sin(t * 13), 0, 0), LeftHip = vv(18 * sin(t * 12)), RightHip = vv(-18 * sin(t * 12))})} end
local ATRAS = {Waist = vv(17), Neck = vv(17), LeftShoulder = vv(35, 0, -40), RightShoulder = vv(35, 0, 40), LeftElbow = vv(40), RightElbow = vv(40)}
local GOLPE = {Waist = vv(-44), Neck = vv(-10), LeftShoulder = vv(-42, 0, -20), RightShoulder = vv(-42, 0, 20), LeftKnee = vv(-14), RightKnee = vv(-14), LeftHip = vv(10), RightHip = vv(10)}
local function achu(t, ta, tb) if t < tb then return hacia({}, ATRAS, u(t, ta, tb - 0.12)) end return hacia({}, GOLPE, 1 - u(t, tb + 0.4, tb + 0.9)) end
local TIRITA = function(t) return {Waist = vv(-8, 0, 1.6 * sin(t * 38)), Neck = vv(-6, 2 * sin(t * 33), 0), LeftShoulder = vv(35, 0, 34), RightShoulder = vv(35, 0, -34), LeftElbow = vv(95), RightElbow = vv(95)} end
local LIMPIA = function(t) return {RightShoulder = vv(72, 0, -30), RightElbow = vv(118 + 8 * sin(t * 16)), Neck = vv(-4)} end

function E.construir(F)
	local mad, met = C3(176, 112, 62), C3(70, 74, 86)
	local b = {} for i = 0, 2 do table.insert(b, {"Tabla", V(5, 0.25, 0.5), CF(0, 1.75, -0.6 + i * 0.58), mad}) end for i = 0, 1 do table.insert(b, {"Resp", V(5, 0.5, 0.22), CF(0, 2.7 + i * 0.7, 1.05), mad}) end
	for _, x in ipairs({-2.1, 2.1}) do table.insert(b, {"Pata", V(0.3, 1.65, 1.5), CF(x, 0.82, 0), met}) table.insert(b, {"Lado", V(0.3, 2.2, 0.25), CF(x, 2.6, 1.22), met}) end
	banca = E.grupo(b)
	local m = {{"Pot", V(2.6, 1.7, 2.6), CF(0, 0.85, 0), C3(214, 112, 70)}, {"Borde", V(3, 0.45, 3), CF(0, 1.75, 0), C3(230, 130, 84)}, {"Tierra", V(2.4, 0.12, 2.4), CF(0, 1.99, 0), C3(92, 62, 44)}}
	for i = 0, 7 do local a = i / 8 * pi * 2 local col = ({C3(255, 90, 120), C3(255, 215, 70), C3(180, 110, 255)})[i % 3 + 1] table.insert(m, {"Tallo", V(0.12, 0.6, 0.12), CF(cos(a) * 1.05, 2.3, sin(a) * 1.05), C3(70, 165, 80)}) table.insert(m, {"Flor", V(0.55, 0.55, 0.55), CF(cos(a) * 1.05, 2.7, sin(a) * 1.05), col, nil, M.BOLA}) end
	maceta = E.grupo(m)
	-- bicicleta doblada
	local d = {} local function rueda(cf, col) for i = 0, 13 do local a = i / 14 * pi * 2 table.insert(d, {"Llanta", V(0.22, 0.62, 0.24), cf * A(a, 0, 0) * CF(0, 0, 1.2), C3(36, 36, 42)}) end for i = 0, 3 do table.insert(d, {"Rayo", V(0.06, 2.3, 0.06), cf * A(i * pi / 4, 0, 0), C3(215, 220, 230)}) end table.insert(d, {"Eje", V(0.4, 0.35, 0.35), cf, C3(200, 200, 210)}) end
	rueda(CF(0, 1.32, 1.55)) 
	local az = C3(40, 130, 240) for _, x in ipairs({{V(0, 1.3, 1.5), V(0, 2.7, 0.7)}, {V(0, 1.3, 1.5), V(0, 1.15, 0.1)}, {V(0, 1.15, 0.1), V(0, 2.7, 0.7)}, {V(0, 1.15, 0.1), V(0.35, 2.2, -0.7)}, {V(0, 2.6, 0.7), V(0.35, 2.2, -0.7)}, {V(0.35, 3.1, -0.6), V(0.5, 1.2, -1.45)}}) do local p, q = x[1], x[2] table.insert(d, {"Tubo", V(0.24, 0.24, (q - p).Magnitude + 0.15), CFrame.lookAt((p + q) / 2, q), az}) end
	table.insert(d, {"Asiento", V(0.55, 0.22, 1.05), CF(0, 2.95, 0.8) * A(rad(24), 0, 0), C3(40, 40, 46)}) table.insert(d, {"Manubrio", V(1.9, 0.2, 0.2), CF(0.35, 3.2, -0.6) * A(0, rad(20), rad(-28)), C3(40, 40, 46)})
	bici = E.grupo(d) d = {} rueda(CF(0, 0, 0) * A(0, 0, rad(90)), 1) suelta = E.grupo(d)
	-- luna y espacio
	local gris, osc = C3(206, 208, 218), C3(168, 170, 184) local L = {{"Luna", V(120, 120, 120), CF(0, -60, 0), gris, nil, M.BOLA}, {"Espacio", V(320, 260, 1), CF(0, 20, 110), C3(7, 7, 22)}, {"EspacioA", V(1, 260, 240), CF(-150, 20, 0), C3(7, 7, 22)}, {"EspacioB", V(1, 260, 240), CF(150, 20, 0), C3(7, 7, 22)}, {"EspacioC", V(320, 1, 260), CF(0, 120, 0), C3(7, 7, 22)}}
	for i, c in ipairs({{-7, 5, 2.4}, {8, 9, 3.4}, {-13, 15, 4.5}, {3, 18, 3}, {15, 22, 5}, {-3, -4.5, 1.6}, {8, -5, 2}}) do local n = V(c[1], math.sqrt(3600 - c[1] ^ 2 - c[2] ^ 2), c[2]).Unit local ej = CFrame.lookAt(V(), n) * A(0, rad(90), 0) table.insert(L, {"Crater", V(0.3, c[3] * 2, c[3] * 2), CF(V(0, -60, 0) + n * 59.98) * ej, osc, nil, M.CIL}) end
	for i = 1, 90 do local x, y = (M.hash(i) - 0.5) * 230, -30 + M.hash(i * 3) * 125 local s = 0.5 + M.hash(i * 7) * 0.9 table.insert(L, {"Estrella", V(s, s, s), CF(x, y, 108), i % 6 == 0 and C3(255, 230, 150) or C3(255, 255, 255), M.NEON, M.BOLA}) end
	table.insert(L, {"Tierra", V(26, 26, 26), CF(-26, 34, 96), C3(60, 140, 235), nil, M.BOLA}) for i, q in ipairs({{-4, 5, 9}, {5, -2, 11}, {-6, -6, 10}, {6, 7, 7}}) do table.insert(L, {"Verde", V(q[3], q[3] * 0.8, 6), CF(-26 + q[1], 34 + q[2], 85.6), C3(90, 200, 100), nil, M.BOLA}) end
	luna = E.grupo(L) for _, p in ipairs(luna.p) do p.CastShadow = false end
	local s = {{"Asiento", V(2.2, 0.2, 2), CF(0, 1.35, 0), C3(255, 110, 90)}, {"Espaldar", V(2.2, 2.6, 0.2), CF(0, 2.7, 1.2) * A(rad(14), 0, 0), C3(255, 225, 200)}} for _, x in ipairs({-1, 1}) do table.insert(s, {"Pata", V(0.18, 1.4, 0.18), CF(x, 0.7, -0.8), C3(250, 250, 250)}) table.insert(s, {"Pata", V(0.18, 1.4, 0.18), CF(x, 0.7, 0.9), C3(250, 250, 250)}) table.insert(s, {"Brazo", V(0.22, 0.18, 2), CF(x * 1.15, 2.3, 0.1), C3(250, 250, 250)}) end
	table.insert(s, {"Palo", V(0.2, 8.4, 0.2), CF(2.6, 4.2, 1.6), C3(250, 250, 250)}) for i = 0, 7 do local a = i / 8 * pi * 2 table.insert(s, {"Sombrilla", V(1.95, 0.16, 2.6), CF(2.6, 8.1, 1.6) * A(0, a, 0) * CF(0, 0, -1.25) * A(rad(-16), 0, 0), i % 2 == 0 and C3(255, 90, 90) or C3(255, 255, 255)}) end
	table.insert(s, {"Mesita", V(0.16, 1.7, 1.7), CF(2.6, 1.6, -0.2) * A(0, 0, rad(90)), C3(255, 255, 255), nil, M.CIL}) table.insert(s, {"PataM", V(0.2, 1.6, 0.2), CF(2.6, 0.8, -0.2), C3(250, 250, 250)}) for i = 0, 5 do table.insert(s, {"Vasito", V(0.42, 0.42, 0.42), CF(2.35 + (i % 3) * 0.3, 1.9 + math.floor(i / 3) * 0.42, -0.4 + (i % 2) * 0.3), i % 2 == 0 and C3(120, 200, 255) or C3(255, 200, 90)}) end
	silla = E.grupo(s)
	taza = E.grupo({{"Taza", V(0.6, 0.55, 0.55), CF(0, 0, 0) * A(0, 0, rad(90)), C3(255, 255, 255), nil, M.CIL}, {"Cafe", V(0.06, 0.45, 0.45), CF(0, 0.29, 0) * A(0, 0, rad(90)), C3(90, 56, 36), nil, M.CIL}})
	helado = E.grupo({{"Cono", V(0.42, 0.9, 0.42), CF(0, 0, 0), C3(222, 160, 90)}, {"Bola", V(0.85, 0.85, 0.85), CF(0, 0.75, 0), C3(255, 150, 190), nil, M.BOLA}, {"Bola2", V(0.7, 0.7, 0.7), CF(0, 1.3, 0), C3(150, 235, 200), nil, M.BOLA}})
	for i = 1, 9 do nubes[i] = E.grupo({{"N", V(6, 6, 6), CF(0, 0, 0), C3(255, 255, 255), nil, M.BOLA}, {"N", V(4.6, 4.6, 4.6), CF(4, -0.6, 0.4), C3(250, 252, 255), nil, M.BOLA}, {"N", V(4.2, 4.2, 4.2), CF(-4, -0.8, 0), C3(250, 252, 255), nil, M.BOLA}, {"N", V(3, 3, 3), CF(6.6, -1.2, 0), C3(245, 249, 255), nil, M.BOLA}}) for _, p in ipairs(nubes[i].p) do p.CastShadow = false end end
	local BL, AG = {C3(255, 255, 255), C3(235, 240, 245), C3(210, 235, 215)}, {C3(190, 230, 255), C3(235, 250, 255)}
	for _, x in ipairs({{D1, V(49, 1, 36), 26, 12}, {D2, V(49.2, 1, 37.2), 30, 15}, {D3, V(48.8, 1, 35.6), 40, 20}, {D5, V(53.2, 1, 37.6), 30, 14}, {DA, V(56.3, 1, 40.6), 18, 9}}) do E.estallido(x[2], x[1], 1.1, x[3], BL, {tam = 1.9, vel = x[4], alto = 7, g = 7, tr = 0.2, desvanece = true}) end
	for i = 0, 7 do local t = D1 + 0.15 + i * 0.22 E.estallido(function() return f1(t) - V(0, 3, 0) end, t, 0.7, 5, BL, {tam = 1.7, vel = 2, alto = 1, g = 6, tr = 0.25, desvanece = true}) end
	for i = 0, 5 do local t = D3 + 0.1 + i * 0.14 E.estallido(function() return f3(t) - V(0, 3, 0) end, t, 0.7, 6, BL, {tam = 2.2, vel = 3, alto = 1, g = 6, tr = 0.2, desvanece = true}) end
	for i = 0, 3 do local t = D2 + 0.12 + i * 0.16 E.estallido(function() return f2(t) - V(0, 3, 0) end, t, 0.7, 6, BL, {tam = 2, vel = 3, alto = 1, g = 6, tr = 0.2, desvanece = true}) end
	for _, x in ipairs({{8.02, 52.5}, {80.75, 53.2}}) do E.estallido(V(x[2], 2.8, 50.2), x[1], 1.4, 46, AG, {tam = 1.0, vel = 9, alto = 24, g = 34}) end
	E.estallido(V(POT.X, 2.2, POT.Z), 29.3, 0.9, 26, {C3(92, 62, 44), C3(120, 84, 60), C3(255, 120, 150)}, {tam = 0.8, vel = 9, alto = 13, g = 30, piso = 0.4})
	E.estallido(V(49, 0.6, 36), 47.1, 1.3, 46, {C3(255, 200, 90), C3(230, 225, 215), C3(200, 195, 190)}, {tam = 2.1, vel = 18, alto = 11, g = 15, tr = 0.15, desvanece = true})
	for i = 0, 5 do local t = 46.45 + i * 0.1 E.estallido(function() return fC(t) end, t, 0.45, 7, {C3(255, 140, 40), C3(255, 215, 80), C3(255, 90, 40)}, {tam = 2, vel = 3, alto = 4, g = 0, mat = M.NEON}) end
	for i = 0, 5 do E.estallido(V(49 + sin(i * 2), 3.6, 36.6), 47.7 + i * 0.32, 0.9, 4, {C3(150, 150, 155), C3(190, 190, 195)}, {tam = 1.0, vel = 1, alto = 5, g = -1, tr = 0.35, desvanece = true}) end
	E.estallido(V(597, 0.2, -1), 38.95, 0.9, 16, {gris, osc}, {tam = 1, vel = 6, alto = 4, g = 5, tr = 0.2, desvanece = true})
	E.estallido(V(49.2, 0.6, 36.8), D4, 0.9, 18, BL, {tam = 1.4, vel = 8, alto = 5, g = 7, tr = 0.3, desvanece = true})
end
-- ================= utilería por tiempo =================
E.fx(0, 38.1, function() banca.poner(CF(BX)) maceta.poner(CF(POT)) end) E.fx(46.4, 57.4, function() banca.poner(CF(BX)) maceta.poner(CF(POT)) end) E.fx(57.4, 61.1, function() banca.poner(CF(V(66, 0.3, 40))) end) E.fx(61.1, 82, function() banca.poner(CF(BX)) maceta.poner(CF(POT)) end)
E.fx(33.7, 37, function(t) suelta.poner(CF(46.4, 0.42, 33.0) * A(0, t * 0.4, 0.05 * sin(t * 9))) bici.poner(CF(BIC) * A(0, rad(82), 0) * CF(0, 0, 1.55) * A(rad(-17), 0, 0) * CF(0, 0, -1.55)) end) E.fx(46.4, 49.6, function() bici.poner(CF(BIC) * A(0, rad(82), 0) * CF(0, 0, 1.55) * A(rad(-17), 0, 0) * CF(0, 0, -1.55)) end)
E.fx(38.1, 46.4, function(t) luna.poner(CF(600, 0, 0)) silla.poner(CF(602.2, -0.05, 0.6) * A(0, rad(14), 0)) local h = E.mano("Senor") if h then taza.poner(CF((h * CF(0, -0.45, -0.1)).Position)) end end)
E.fx(57.4, 61.1, function() local h = E.mano("Max") if h then helado.poner(CF((h * CF(0, -0.5, -0.1)).Position + V(0, 0.35, 0))) end end)
E.fx(1.3, 7.3, function(t) for i, G in ipairs(nubes) do local a = i * 1.7 G.poner(CF(50 + 26 * sin(a) + t, 27 + 5 * cos(i * 2.1) + (i % 3) * 5, 60 + (i % 4) * 9), 0.8 + (i % 3) * 0.25) end end)
E.fx(25.3, 28.8, function(t) for i, G in ipairs(nubes) do G.poner(CF(108 + 24 * sin(i * 1.7) + t * 0.6, 88 + (i % 4) * 7, 140 + (i % 3) * 12), 1.3) end end)
E.fx(36.4, 38.1, function(t) for i, G in ipairs(nubes) do local y = 150 + 34 - ((t * 75 + i * 11.3) % 78) local s = i % 2 == 0 and 1 or -1 G.poner(CF(50 + s * (7 + (i % 3) * 5), y, 46 + (i % 4) * 7), 0.9) end end)
-- ================= MAX =================
E.seg("Max", 0, D1, function(t) return {p = V(49, 0, 36), d = V(0.06, 0, -1), a = achu(t + 0.4, 0, 0.66)} end)
E.seg("Max", D1, 8.02, function(t) local c = f1(t) if t < 2.7 then local g = (1 - (1 - lin(t, D1, 2.7)) ^ 2) * 4 * pi return vuela(c, 0, g, 0, t) elseif t < 7.2 then local r = vuela(c, 0, 0.12 * sin(t * 2.4), 0, t) if t > 4.7 then r.a = suma(P.panico(t), {LeftHip = vv(20 * sin(t * 11)), RightHip = vv(-20 * sin(t * 11)), LeftKnee = vv(-25), RightKnee = vv(-25), Neck = vv(-14)}) end return r end return vuela(c, 0, 0, -lin(t, 7.2, 8.02) * 0.6, t) end)
E.seg("Max", 8.02, 10.5, function(t) return {p = V(52.5, 0, 50.3), y = 2.45, pies = NALG, d = V(0.08, 0, -1), a = suma(PIERNAS, TIRITA(t)), sube = 0} end)
E.seg("Max", 10.5, 12.1, function(t) return {p = V(57, 0, 35.5), d = V(0.05, 0, -1), a = suma(P.resp(t), t < 11.3 and TIRITA(t) or LIMPIA(t))} end)
E.seg("Max", 12.1, 16.2, function(t) return {p = V(57, 0, 35.5), d = V(1, 0, -0.62), a = suma(P.resp(t), hacia({}, P.DUDA, ven(t, 12.4, 12.7, 13.9, 14.2)), hacia({}, {Neck = vv(-14), LeftShoulder = vv(-4), RightShoulder = vv(-4)}, u(t, 15.6, 16)))} end)
E.seg("Max", 16.2, 18.1, function(t) local p, d, f = E.camino(V(45, 0, 35.6), MB, 16.2, 17.6, t, 2.0) if t < 17.6 then return {p = p, d = d, a = P.caminar(f, 0.8)} end return {p = MB, d = V(1, 0, -0.35), a = P.resp(t)} end)
E.seg("Max", 18.1, D2, function(t) local a = P.resp(t) if t < 20 then a = suma(a, {Waist = vv(-14 * u(t, 18.2, 18.5)), Neck = vv(8)}) elseif t < 23.45 then a = suma(a, hacia({}, P.DUDA, ven(t, 21, 21.2, 22.3, 22.6)), {Neck = vv(0, 0, 8 * u(t, 21, 21.2))}) else a = suma(a, hacia({}, LIMPIA(t), ven(t, 23.45, 23.6, 23.85, 24)), t > 23.95 and achu(t, 23.95, 24.38) or {}) end return {p = MB, d = V(1, 0, t > 23.4 and -0.8 or -0.55), a = a} end)
E.seg("Max", D2, 28.75, function(t) local c = f2(t) if t < 25.3 then return vuela(c, 0, lin(t, D2, 25.3) * 2 * pi, 0, t) end if t < 26.4 then return vuela(c, 0, 0.2 * sin(t * 3), 0, t) end
	return {root = CF(c) * A(0, rad(-28 * u(t, 26.7, 27)), 0.06 * sin(t * 3)), foco = c, a = suma(P.resp(t), {LeftHip = vv(12 * sin(t * 5)), RightHip = vv(-12 * sin(t * 5)), LeftKnee = vv(-20), RightKnee = vv(-20)}, t < 28.3 and {RightShoulder = vv(170, 0, -24), RightElbow = vv(62), LeftShoulder = vv(-8, 0, -34), LeftElbow = vv(0, 0, 60)} or P.panico(t))} end)
E.seg("Max", 28.75, 33.75, function(t) if t < 29.3 then return vuela(fB(t), 0, pi, 0, t) end local s = math.exp(-(t - 29.3) * 5) * sin((t - 29.3) * 38) * 0.16 local kk = t > 30.2 and 1 or 0.4 return {root = CF(POT.X, 4.35, POT.Z) * A(0, 0, pi + s), foco = V(POT.X, 3.2, POT.Z), a = {LeftShoulder = vv(20, 0, -95), RightShoulder = vv(20, 0, 95), LeftElbow = vv(30), RightElbow = vv(30), LeftHip = vv(28 * sin(t * 7) * kk, 0, -10), RightHip = vv(-28 * sin(t * 7) * kk, 0, 10), LeftKnee = vv(-30 - 20 * sin(t * 7) * kk), RightKnee = vv(-30 + 20 * sin(t * 7) * kk)}} end)
E.seg("Max", 33.75, D3, function(t) return {p = V(48.8, 0, 35.6), d = V(0.3, 0, -1), a = suma(P.resp(t), hacia({}, {RightShoulder = vv(62, 0, 62), RightElbow = vv(10), Neck = vv(0, 0, 6)}, ven(t, 33.8, 33.95, 34.7, 34.85)), t > 34.85 and achu(t, 34.85, 35.35) or {})} end)
E.seg("Max", D3, 38.1, function(t) local c = f3(t) if t < 36.4 then return vuela(c, 0, lin(t, D3, 36.4) * 4 * pi, 0, t) end return vuela(c, 0, 0.5 * sin(t * 4), 0.15, t) end)
E.seg("Max", 38.1, 46.4, function(t) if t < 38.95 then local k = lin(t, 38.1, 38.95) return vuela(V(597, 16 - 12.8 * k * k, -1), 0, (1 - k) * 2, 0, t) end local b = t < 39.5 and 0.9 * sin(lin(t, 38.95, 39.5) * pi) or 0 return {p = V(597, 0, -1), y = -0.1, d = V(1, 0, -0.6), sube = b, a = suma(P.resp(t), hacia({}, P.DUDA, ven(t, 42, 42.2, 43.5, 43.8)), t > 45.3 and {Neck = vv(-4, 34 * u(t, 45.5, 45.8))} or {})} end)
E.seg("Max", 46.4, 51.3, function(t) if t < 47.1 then return vuela(fC(t), 0, 0, -1.1, t) end if t < 47.8 then return {root = CF(49, 1.35, 36) * A(rad(-88), 0, 0), foco = V(49, 1.4, 36), a = {LeftShoulder = vv(150, 0, -30), RightShoulder = vv(150, 0, 30), LeftHip = vv(0, 0, -12), RightHip = vv(0, 0, 12), RightKnee = vv(-20 * math.exp(-(t - 47.1) * 5))}} end
	local k = u(t, 47.8, 48.5) return {p = V(49, 0, 36), d = V(0.04, 0, -1), a = suma(P.resp(t), hacia(P.AGACHADO, {}, k), hacia({}, LIMPIA(t), u(t, 48.8, 49.1)), t > 48.6 and {Waist = vv(0, 0, 1.2 * sin(t * 30))} or {})} end)
E.seg("Max", 51.3, 57.4, function(t) return {p = MB, d = V(1, 0, -0.55), a = suma(P.resp(t), hacia({}, {LeftShoulder = vv(58, 0, 22), RightShoulder = vv(58, 0, -22), LeftElbow = vv(82), RightElbow = vv(82), Waist = vv(-12), Neck = vv(4)}, u(t, 51.5, 51.8)))} end)
E.seg("Max", 57.4, 61.1, function(t) local giro = t > 59.55 and 1 or 0 return {p = V(60, 0, 35.4), d = V(0.12, 0, -1), a = suma(P.resp(t), {RightShoulder = vv(66 + 10 * sin(t * 6) * (1 - giro), 0, -14), RightElbow = vv(96), Neck = vv(-4, 34 * ven(t, 59.5, 59.7, 60.9, 61.1))}, t < 59.4 and P.caminar(0, 0) or {})} end)
E.seg("Max", 61.1, 64.2, function(t) return {p = MB, d = V(0.75, 0, -1), a = suma(P.resp(t), {Neck = vv(-16 * u(t, 61.2, 61.6)), Waist = vv(-6)})} end)
local MC = V(49.2, 0, 36.8)
E.seg("Max", 64.2, D4, function(t) return {p = MC, d = V(1, 0, -0.62), a = suma(P.resp(t), hacia({}, {RightShoulder = vv(58, 0, -40), RightElbow = vv(100), Waist = vv(-10)}, ven(t, 64.4, 64.7, 66.4, 66.7)), t > 66.6 and achu(t, 66.7, 68.2) or {}, t > 67 and {Waist = vv(0, 0, 1.5 * sin(t * 40))} or {})} end)
E.seg("Max", D4, 70.35, function(t) local y = 3.4 * (1 - (1 - lin(t, D4, 69.0)) ^ 2) + 0.9 * lin(t, 69, 70.05) if t > 70.05 then y = y * (1 - lin(t, 70.05, 70.3) ^ 2) end return {p = MC, d = V(1, 0, -0.62), sube = y, a = suma(P.panico(t), {LeftHip = vv(30 * sin(t * 12)), RightHip = vv(-30 * sin(t * 12)), LeftKnee = vv(-30), RightKnee = vv(-30)})} end)
E.seg("Max", 70.35, 73, function(t) local x = 49.2 + 0.7 * u(t, 71.4, 71.8) return {p = V(x, 0, 36.8), d = V(1, 0, -0.4 + 0.3 * u(t, 71.3, 71.7)), a = suma(P.resp(t), hacia({}, {LeftKnee = vv(-28), RightKnee = vv(-28), LeftHip = vv(24), RightHip = vv(24), Waist = vv(-16)}, 1 - u(t, 70.35, 70.75)), hacia({}, P.ABRAZO, u(t, 71.4, 71.8)))} end)
E.seg("Max", 73, 82, function(t) local g = ven(t, 77.2, 77.5, 78.4, 78.6) return {p = V(48.9, 0, 33.2), d = V(0.06, 0, -1), a = suma(P.resp(t), hacia({}, P.SENALA, ven(t, 73.3, 73.5, 74.6, 74.9)), {Neck = vv(14 * g, 26 * g)}, hacia({}, P.PULGAR, ven(t, 78.8, 79.0, 81, 81.4)), t > 75.95 and t < 76.5 and {Waist = vv(-10), LeftShoulder = vv(0, 0, -22), RightShoulder = vv(0, 0, 22)} or {})} end)
-- ================= LEO =================
local function sentado(t, extra) return {p = V(BX.X, 0, BX.Z - 0.2), y = 2.18, pies = NALG, d = V(0, 0, -1), a = suma(PIERNAS, P.CRUZADOS, P.resp(t, 1), extra or {})} end
E.seg("Leo", 0, 8.7, function(t) return sentado(t, t < 6.2 and {Neck = vv(0, 26, 0)} or {Neck = vv(-4)}) end)
E.seg("Leo", 8.7, 31.9, function(t) local y = 0 if t > 17.4 and t < 23.4 then y = 38 * u(t, 17.45, 17.75) end if t > 22.35 then y = y * (1 - u(t, 22.35, 22.55)) - 34 * u(t, 22.35, 22.55) end if t > 25.3 then y = 0 end return sentado(t, {Neck = vv(t > 29.4 and -6 or 0, y)}) end)
E.seg("Leo", 31.9, 38.1, function(t) return {p = V(52.4, 0, 36.6), d = V(-0.55, 0, -1), a = suma(P.resp(t), hacia({}, P.TAPA, u(t, 32, 32.2)), {Neck = vv(8 * u(t, 32, 32.2))})} end)
E.seg("Leo", 46.4, 57.4, function(t) return sentado(t, {Neck = vv(t > 54.2 and -10 or 0, t > 54.2 and -20 * u(t, 54.4, 54.8) or 22)}) end)
E.seg("Leo", 57.4, 61.1, function(t) if t < DA then return {p = V(56.3, 0, 40.6), d = V(0.15, 0, -1), a = achu(t, 57.4, 58.15)} end if t < DA + 1.6 then return vuela(fA(t), 0, 0, 0, t) end end)
E.seg("Leo", 61.1, 62.9, function(t) return sentado(t, {Neck = vv(0, -20)}) end)
E.seg("Leo", 62.9, 64.2, function(t) return {p = V(75.4, 0, 30.6), y = 13.2, pies = NALG, d = V(0.1, 0, -1), a = suma(PIERNAS, {LeftShoulder = vv(60, 0, 34), RightShoulder = vv(60, 0, -34), LeftElbow = vv(70), RightElbow = vv(70), Waist = vv(-10, 0, 1.5 * sin(t * 26)), Neck = vv(-18, 14 * sin(t * 3))})} end)
E.seg("Leo", 64.2, 73, function(t) if t < 66.5 then return sentado(t, {Neck = vv(0, -22)}) end local x = 53.2 - 0.95 * u(t, 71.4, 71.8) return {p = V(x, 0, 36.8), d = V(-1, 0, -0.5 + 0.4 * u(t, 71.3, 71.7)), a = suma(P.resp(t, 1), {Neck = vv(16 * ven(t, 68.4, 68.7, 70.1, 70.3))}, hacia({}, P.DUDA, ven(t, 69.25, 69.4, 70, 70.4)), hacia({}, P.ABRAZO, u(t, 71.45, 71.85)))} end)
E.seg("Leo", 73, 82, function(t) if t < D5 then return {p = V(53.2, 0, 37.6), d = V(-0.12, 0, -1), a = suma(P.resp(t), t > 74.9 and achu(t, 74.9, 75.85) or {})} end if t < 78.2 or t > 79.9 and t < 80.75 then return vuela(fL(t), 0, t < 78.2 and lin(t, D5, 78.2) * 4 * pi or 0, 0, t) end if t >= 80.75 then return {p = V(53.2, 0, 50.3), y = 2.45, pies = NALG, d = V(-0.1, 0, -1), a = suma(PIERNAS, P.CRUZADOS)} end end)
-- ================= otros =================
E.seg("Senora", 12.1, 16.2, function(t) if t < 12.9 then local p, d, f = E.camino(V(66, 0, 35.8), V(61.3, 0, 35.8), 12.1, 12.9, t, 2.0) return {p = p, d = d, a = P.caminar(f, 0.8)} end return {p = V(61.3, 0, 35.8), d = V(-1, 0, -0.62), a = suma(P.resp(t), hacia({}, {RightShoulder = vv(120, 0, 12), RightElbow = vv(70), Neck = vv(0, 10 * sin(t * 7))}, ven(t, 14, 14.2, 15.7, 16)))} end)
E.seg("Senor", 38.1, 46.4, function(t) return {p = V(602.2, 0, 0.35), y = 1.42, pies = NALG, d = V(-0.35, 0, -1), a = suma(PIERNAS, P.resp(t), {RightShoulder = vv(58 + 26 * ven(t, 43.5, 43.8, 44, 44.2), 0, -12), RightElbow = vv(76), LeftShoulder = vv(26, 0, -10), LeftElbow = vv(58), Neck = vv(0, 16 * u(t, 39.2, 39.5))})} end)
E.seg("V1", 0, 38, function(t) return {p = V(40.5, 0, 43), d = V(-0.5, 0, -1), a = t < 7 and t > 0.7 and suma(P.resp(t), {Neck = vv(26)}) or P.resp(t)} end) E.seg("V4", 0, 38, function(t) return {p = V(62.5, 0, 43.4), d = V(0.4, 0, -1), a = t < 7 and t > 0.7 and suma(P.resp(t), {Neck = vv(26)}) or P.resp(t, 2)} end)
E.seg("V1", 49.6, 51.3, function(t) return {p = V(31.6, 0, 21.8), y = 0.6, d = V(-1, 0, -0.12), a = suma(P.ABRAZO, {Neck = vv(0, -45 + 8 * sin(t * 9)), Waist = vv(0, 0, 1.6 * sin(t * 34))})} end)
E.seg("V2", 49.6, 51.3, function(t) return {p = V(31.2, 0, 32.2), d = V(-1, 0, -0.2), a = suma(P.ABRAZO, {Neck = vv(0, -45), Waist = vv(0, 0, 1.6 * sin(t * 31))})} end)
E.seg("V3", 49.6, 51.3, function(t) local x = 40 - (t - 49.6) * 9 return {p = V(x, 0, 16.6), d = V(-1, 0, -0.1), a = suma(P.piernas(x * 1.3), P.panico(t), {Neck = vv(0, 25)})} end)
E.seg("V1", 57.4, 61.1, function(t) return {p = V(64.2, 0, 35.8), d = V(-0.35, 0, -1), a = suma(P.resp(t), {Neck = vv(0, -24 * ven(t, 59.6, 59.8, 61, 61.1))}, t > 60.3 and P.DUDA or {})} end)
E.seg("V1", 70, 73, function(t) return {p = V(45, 0, 43.4), d = V(0.3, 0, -1), a = P.festejo(t), sube = 0.9 * math.abs(sin(t * 7))} end) E.seg("V4", 70, 73, function(t) return {p = V(59.2, 0, 43.4), d = V(-0.3, 0, -1), a = P.festejo(t, 2), sube = 0.9 * math.abs(sin(t * 7 + 1))} end) E.seg("Senora", 70, 73, function(t) return {p = V(41, 0, 41), d = V(0.4, 0, -1), a = P.festejo(t, 1), sube = 0.8 * math.abs(sin(t * 7 + 2))} end)
E.seg("V4", 26, 28.75, function(t) return {p = V(113, 0, 84.6), y = 84.05, pies = NALG, d = V(0.35, 0, -1), a = suma(PIERNAS, P.resp(t), {Neck = vv(0, 28 * u(t, 26.6, 27))})} end)
table.insert(E.segs.V4, 1, {25.3, 28.75, E.segs.V4[#E.segs.V4][3]})
-- ================= caras =================
E.cara("Max", 0, "sorpresa", 1.0, "miedo", 2.7, "sorpresa", 4.7, "miedo", 8.0, "preocupado", 10.5, "preocupado", 12.3, "feliz", 14.6, "preocupado", 18.1, "preocupado", 21, "sospecha", 22.4, "sorpresa", 23.4, "sospecha", 23.95, "miedo", 25.3, "sorpresa", 26.6, "feliz", 28.3, "miedo", 33.75, "feliz", 34.85, "miedo", 36.4, "miedo", 39.2, "sorpresa", 41.9, "sospecha", 44.6, "preocupado", 45.4, "miedo", 47.8, "preocupado", 51.3, "preocupado", 57.4, "feliz", 59.5, "sospecha", 61.1, "sorpresa", 61.6, "preocupado", 66.7, "miedo", 70.3, "sorpresa", 70.9, "feliz", 73, "sospecha", 75.9, "sorpresa", 77.6, "preocupado", 78.6, "feliz")
E.cara("Leo", 0, "sospecha", 6.2, "decidido", 20, "decidido", 22.35, "sospecha", 31.9, "sorpresa", 46.4, "decidido", 54.2, "preocupado", 57.4, "miedo", 61.1, "decidido", 62.9, "miedo", 64.2, "sospecha", 66.4, "preocupado", 69.2, "normal", 70.3, "feliz", 74.9, "miedo", 80.75, "decidido")
E.cara("Senora", 0, "feliz", 14, "normal", 70, "feliz") E.cara("Senor", 0, "normal", 43.5, "sospecha") for _, v in ipairs({"V1", "V2", "V3", "V4"}) do E.cara(v, 0, "normal", 0.7, "sorpresa", 8, "normal", 26.5, "sorpresa", 35.4, "sorpresa", 49.6, "miedo", 57.4, "normal", 70, "feliz") end
function E.cerrados(a, t) return a == "Max" and (t > 0.25 and t < 0.7 or t > 24.2 and t < 24.7 or t > 35.15 and t < 35.6 or t > 66.9 and t < 68.45) or a == "Leo" and (t > 75.5 and t < 76.1 or t > 57.8 and t < 58.4) end
-- ================= planos =================
E.plano{t0 = 0, t1 = 1.3, p = V(50.2, 4.9, 36.4), d = V(0.1, 0.02, -1), dist = 11.5, fov = 54, mov = "in", shake = 1.8, dutch = 4}
E.plano{t0 = 1.3, t1 = 2.7, s = "Max", d = V(0.1, -0.55, -1), dist = 12, fov = 56, mov = "out"}
E.plano{t0 = 2.7, t1 = 4.7, p = V(50, 34.5, 40), d = V(0.12, 0.55, -1), dist = 21, lejos = true, fov = 56, mov = "in"}
E.plano{t0 = 4.7, t1 = 6.1, s = "Max", d = V(0.05, 0.28, -1), dist = 6.4, fov = 50, mov = "snap", ly = 0.2, fijo = true, dutch = -4}
E.plano{t0 = 6.1, t1 = 7.2, s = "Leo", d = V(-0.08, 0.02, -1), dist = 5.4, fov = 48, mov = "in", ly = 0.5, fijo = true}
E.plano{t0 = 7.2, t1 = 8.7, p = V(52.5, 6.5, 48), d = V(0.06, 0.05, -1), dist = 20, lejos = true, fov = 54, mov = "in"}
E.plano{t0 = 8.7, t1 = 10.5, p = V(52.4, 4.9, 50), d = V(0.2, 0.06, -1), dist = 7, fov = 52, mov = "in"}
E.plano{t0 = 10.5, t1 = 12.1, p = V(57, 5.2, 35.5), d = V(0.06, 0.02, -1), dist = 6, fov = 48, mov = "in"}
E.plano{t0 = 12.1, t1 = 13.95, p = V(59.1, 4.7, 35.6), d = V(-0.05, 0.03, -1), dist = 10, fov = 54, mov = "in"}
E.plano{t0 = 13.95, t1 = 16.2, s = "Senora", d = V(-0.4, 0.02, -1), dist = 6, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 16.2, t1 = 18.1, p = V(50.2, 4.6, 38), d = V(-0.06, 0.05, -1), dist = 14, fov = 54, mov = "in"}
E.plano{t0 = 18.1, t1 = 19.95, p = V(50.9, 4.7, 38), d = V(-0.05, 0.02, -1), dist = 8.2, fov = 52, mov = "in"}
E.plano{t0 = 19.95, t1 = 21.0, s = "Leo", d = V(0.1, 0.02, -1), dist = 5.2, fov = 46, mov = "in", ly = 0.5, fijo = true}
E.plano{t0 = 21.0, t1 = 22.3, s = "Max", d = V(0.6, 0.02, -1), dist = 5.4, fov = 46, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 22.3, t1 = 23.4, s = "Leo", d = V(-0.35, 0.02, -1), dist = 5.2, fov = 46, mov = "snap", ly = 0.5, fijo = true}
E.plano{t0 = 23.4, t1 = 25.3, p = V(50.4, 5.2, 38), d = V(0.12, 0.0, -1), dist = 11, fov = 54, mov = "in", dutch = 4}
E.plano{t0 = 25.3, t1 = 28.7, p = V(109.1, 90.0, 78), d = V(0.1, 0.1, -1), dist = 15.5, fov = 52, mov = "in"}
E.plano{t0 = 28.7, t1 = 29.75, p = V(49.4, 5.2, 39), d = V(0.05, 0.04, -1), dist = 13.5, fov = 54, mov = "in"}
E.plano{t0 = 29.75, t1 = 31.9, p = V(49.3, 3.9, 39.4), d = V(-0.12, 0.06, -1), dist = 9.6, fov = 52, mov = "in"}
E.plano{t0 = 31.9, t1 = 33.75, s = "Leo", d = V(-0.3, 0.02, -1), dist = 5.8, fov = 50, mov = "snap", ly = 0.9, fijo = true}
E.plano{t0 = 33.75, t1 = 35.4, p = V(46.7, 3.7, 35.8), d = V(0.04, 0.12, -1), dist = 10.5, fov = 52, mov = "in"}
E.plano{t0 = 35.4, t1 = 36.4, p = V(49, 9.5, 37), d = V(0.1, -0.12, -1), dist = 19, lejos = true, fov = 58, mov = "out", shake = 2.6}
E.plano{t0 = 36.4, t1 = 38.1, p = V(50, 151, 36), d = V(0.1, -0.22, -1), dist = 11, fov = 58, mov = "in", shake = 1, temblor = true}
E.plano{t0 = 38.1, t1 = 39.4, p = V(599.6, 5.5, 0), d = V(0.1, 0.05, -1), dist = 19, lejos = true, fov = 54, mov = "in"}
E.plano{t0 = 39.4, t1 = 41.8, s = "Senor", d = V(-0.3, 0.04, -1), dist = 7, fov = 50, mov = "in", ly = 0.8, fijo = true}
E.plano{t0 = 41.8, t1 = 43.6, s = "Max", d = V(0.5, 0.02, -1), dist = 5.8, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 43.6, t1 = 45.0, s = "Senor", d = V(-0.3, 0.02, -1), dist = 5.6, fov = 46, mov = "in", ly = 0.9, fijo = true}
E.plano{t0 = 45.0, t1 = 46.4, p = V(599.8, 4.4, 0), d = V(0.02, 0.03, -1), dist = 11.5, fov = 52, mov = "in", fz = 0.08}
E.plano{t0 = 46.4, t1 = 47.8, p = V(50.5, 7, 37), d = V(0.04, 0.12, -1), dist = 20, lejos = true, fov = 54, mov = "in", shake = 0.5}
E.plano{t0 = 47.8, t1 = 49.6, p = V(49, 5.0, 36), d = V(0.1, 0.02, -1), dist = 6, fov = 48, mov = "in"}
E.plano{t0 = 49.6, t1 = 51.3, p = V(31.6, 5.0, 24), d = V(0.05, 0.03, -1), dist = 17, lejos = true, fov = 54, mov = "in"}
E.plano{t0 = 51.3, t1 = 54.1, p = V(50.9, 4.7, 38), d = V(0.05, 0.03, -1), dist = 8.6, fov = 52, mov = "in"}
E.plano{t0 = 54.1, t1 = 57.4, s = "Leo", d = V(-0.2, 0.0, -1), dist = 5.6, fov = 46, mov = "in", ly = 0.5, fijo = true}
E.plano{t0 = 57.4, t1 = 61.1, p = V(60.2, 5.2, 37), d = V(0.0, 0.03, -1), dist = 11, fov = 56, mov = "in", fz = 0.1}
E.plano{t0 = 61.1, t1 = 62.0, s = "Max", d = V(0.35, 0.02, -1), dist = 5, fov = 46, mov = "snap", ly = 0.8, fijo = true}
E.plano{t0 = 62.0, t1 = 62.9, s = "Leo", d = V(-0.2, 0.0, -1), dist = 5.2, fov = 46, mov = "in", ly = 0.5, fijo = true}
E.plano{t0 = 62.9, t1 = 64.2, p = V(75.6, 13.6, 31), d = V(0.12, -0.05, -1), dist = 12, fov = 52, mov = "in"}
E.plano{t0 = 64.2, t1 = 66.6, s = "Max", d = V(0.45, 0.0, -1), dist = 5.4, fov = 46, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 66.6, t1 = 67.35, s = "Leo", d = V(-0.45, 0.0, -1), dist = 4.6, fov = 44, mov = "in", ly = 0.9, fijo = true}
E.plano{t0 = 67.35, t1 = 69.15, p = V(50.8, 6.2, 37), d = V(0.04, -0.02, -1), dist = 12, fov = 54, mov = "in", dutch = 5}
E.plano{t0 = 69.15, t1 = 70.0, s = "Leo", d = V(-0.4, -0.04, -1), dist = 5, fov = 46, mov = "in", ly = 0.8, fijo = true}
E.plano{t0 = 70.0, t1 = 73.0, p = V(51.0, 5.0, 37.4), d = V(0.02, 0.03, -1), dist = 11, fov = 54, mov = "in", shake = 0.6}
E.plano{t0 = 73.0, t1 = 75.35, p = V(50.0, 5.1, 33.4), d = V(0.03, 0.02, -1), dist = 7, fov = 54, mov = "in", fz = 0.08}
E.plano{t0 = 75.35, t1 = 77.6, p = V(50.4, 6.1, 34), d = V(0.03, -0.02, -1), dist = 10.5, fov = 56, mov = "in", fz = 0.06}
E.plano{t0 = 77.6, t1 = 78.6, p = V(48.9, 5.2, 33.2), d = V(0.06, 0.0, -1), dist = 5, fov = 46, mov = "snap"}
E.plano{t0 = 78.6, t1 = 81.6, p = V(50.2, 5.2, 33.6), d = V(0.03, 0.06, -1), dist = 8, fov = 54, mov = "in", fz = 0.06}
function E.ignora(a, b, t) if typeof(b) == "string" then return t > 71 and t < 73 end return b.Name == "Tronco" or b.Name == "Copa" or b.Name == "Poste" or b.Name == "Pileta" or b.Name == "Agua" or b.Name == "Torre" or b.Name == "Cornisa" end
function E.mini() return V(51.4, 33.6, 27), V(49.6, 36.8, 38), 56 end E.miniT = 5.2
return E
