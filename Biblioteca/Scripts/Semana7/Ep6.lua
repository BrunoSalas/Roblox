-- Ep 6: Cada "cinco minutitos más" son diez años (sets aislados)
local M = require(script.Parent.Motor) local E = M.nuevo("Cinco") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad = math.sin, math.cos, math.rad
E.voces(6)
E.actor("Max", "Max")
local BIG = {{"BigoteA", V(0.75, 0.28, 0.25), CF(-0.32, -0.22, -0.78) * CFrame.Angles(0, 0, rad(12)), C3(25, 25, 28)}, {"BigoteB", V(0.75, 0.28, 0.25), CF(0.32, -0.22, -0.78) * CFrame.Angles(0, 0, rad(-12)), C3(25, 25, 28)}}
E.actor("Leo", "Leo", {color = {["^V_Torso$"] = C3(40, 44, 62), ["^V_Brazo"] = C3(40, 44, 62), ["^V_Antebrazo$"] = C3(40, 44, 62), ["^Camiseta$"] = C3(250, 250, 250), ["^V_Muslo$"] = C3(40, 44, 62), ["^V_Pierna$"] = C3(40, 44, 62)}, quitar = {"Parche", "FranjaBaja"}, extra = BIG})
local CAN = C3(225, 225, 232)
E.actor("Alcalde", "Leo", {color = {["^V_Torso$"] = C3(70, 74, 96), ["^V_Brazo"] = C3(70, 74, 96), ["^V_Antebrazo$"] = C3(70, 74, 96), ["^Pelo$"] = CAN, ["^Punta"] = CAN, ["^V_Muslo$"] = C3(70, 74, 96), ["^V_Pierna$"] = C3(70, 74, 96)}, quitar = {"Parche", "FranjaBaja"}, extra = {{"BigoteA", V(0.8, 0.32, 0.25), BIG[1][3], CAN}, {"BigoteB", V(0.8, 0.32, 0.25), BIG[2][3], CAN}, {"Banda", V(0.55, 3.1, 0.12), CF(0, 0, -0.72) * CFrame.Angles(0, 0, rad(40)), C3(230, 40, 50), nil, nil, "UpperTorso"}, {"Banda2", V(0.2, 3.1, 0.14), CF(0, 0, -0.73) * CFrame.Angles(0, 0, rad(40)), C3(255, 255, 255), nil, nil, "UpperTorso"}}})
for i = 1, 3 do E.actor("H" .. i, "Leo", {esc = 0.5 + i * 0.06, extra = BIG}) end
E.actor("Guia", "GuardiaMetro") E.actor("Mama", "Mama") E.actor("T1", "Vecino3") E.actor("T2", "Vecino8") E.actor("T3", "Vecino10")
local A, B = CF(620, 0, 0), CF(720, 0, 0)
local cuarto, museo, cama, camaB, barba, estatua, hojas, zzz, hojaT, manta, placa
local function camaDefs() return {{"Base", V(11, 1.4, 7), CF(0, 1.4, 0), C3(150, 95, 60)}, {"Colchon", V(10.6, 1, 6.6), CF(0, 2.5, 0), C3(255, 255, 255)}, {"Cabecera", V(0.8, 6.4, 7.4), CF(-5.6, 3.2, 0), C3(125, 78, 48)}, {"Almohada", V(2.6, 0.9, 4.6), CF(-4, 3.3, 0), C3(255, 250, 240)}, {"PataA", V(0.8, 1, 0.8), CF(4.8, 0.5, 2.8), C3(110, 68, 42)}, {"PataB", V(0.8, 1, 0.8), CF(4.8, 0.5, -2.8), C3(110, 68, 42)}, {"PataC", V(0.8, 1, 0.8), CF(-4.8, 0.5, 2.8), C3(110, 68, 42)}, {"PataD", V(0.8, 1, 0.8), CF(-4.8, 0.5, -2.8), C3(110, 68, 42)}} end
function E.construir(F)
	cama = E.grupo(camaDefs()) camaB = E.grupo(camaDefs())
	manta = E.grupo({{"Manta", V(6.2, 1.7, 7), CF(2.4, 3.55, 0), C3(90, 130, 230)}, {"Franja", V(1, 1.74, 7.04), CF(-0.2, 3.55, 0), C3(255, 255, 255)}})
	local PA = C3(150, 200, 235) local q = {{"Piso", V(34, 0.6, 26), CF(0, -0.31, 0), C3(205, 150, 100)}, {"Fondo", V(34, 17, 0.6), CF(0, 8.5, 12.6), PA}, {"LadoA", V(0.6, 17, 26), CF(-16.7, 8.5, 0), C3(135, 185, 225)}, {"LadoB", V(0.6, 17, 26), CF(16.7, 8.5, 0), C3(135, 185, 225)}, {"Techo", V(34, 0.6, 26), CF(0, 17, 0), C3(250, 250, 255)},
		{"Marco", V(7, 6, 0.3), CF(-4, 9.4, 12.2), C3(255, 255, 255)}, {"Cielo", V(6.2, 5.2, 0.2), CF(-4, 9.4, 12), C3(120, 190, 240)}, {"Cruz", V(0.3, 5.2, 0.25), CF(-4, 9.4, 11.9), C3(255, 255, 255)}, {"Cruz", V(6.2, 0.3, 0.25), CF(-4, 9.4, 11.9), C3(255, 255, 255)},
		{"MarcoP", V(6.4, 10.6, 0.4), CF(10.4, 5.3, 12.2), C3(255, 255, 255)}, {"Hueco", V(5.4, 9.8, 0.2), CF(10.4, 4.9, 11.95), C3(236, 190, 120)}, {"Zocalo", V(33, 0.8, 0.3), CF(0, 0.4, 12.2), C3(255, 255, 255)}, {"Alfombra", V(0.12, 9, 9), CF(6, 0.03, -2) * CFrame.Angles(0, 0, rad(90)), C3(250, 120, 130), nil, M.CIL},
		{"Mesita", V(2.6, 2.8, 2.6), CF(-12.4, 1.4, 7), C3(150, 95, 60)}, {"Reloj", V(1, 1.8, 1.8), CF(-12.4, 3.8, 6.6) * CFrame.Angles(0, rad(90), 0), C3(255, 80, 80), nil, M.CIL}, {"Esfera", V(0.1, 1.4, 1.4), CF(-12.4, 3.8, 6.06) * CFrame.Angles(0, rad(90), 0), C3(255, 255, 255), nil, M.CIL}, {"Aguja", V(0.12, 0.6, 0.1), CF(-12.4, 4.05, 6), C3(30, 30, 40)}}
	for _, e in ipairs({{-16, 16.4, 1}, {16, 16.4, -1}}) do for i = 1, 6 do table.insert(q, {"Tela", V(0.12, 5.4 - i * 0.1, 0.12), CF(e[1] + e[3] * 1.7, e[2] - 1.7, 11.6) * CFrame.Angles(0, 0, rad(e[3] * (20 + i * 10))), C3(245, 245, 250)}) end for i = 1, 4 do table.insert(q, {"Tela", V(0.12, i * 0.95, 0.12), CF(e[1] + e[3] * i * 0.62, e[2] - i * 0.62, 11.6) * CFrame.Angles(0, 0, rad(-45 * e[3])), C3(245, 245, 250)}) end end
	table.insert(q, {"Calend", V(4, 4.6, 0.3), CF(3.4, 9.6, 12.1), C3(230, 60, 70)}) cuarto = E.grupo(q)
	placa = E.parte("Placa", V(6.4, 1.5, 0.25), C3(120, 78, 40)) M.texto(placa, Enum.NormalId.Front, "MAX, DORMIDO", C3(255, 225, 120))
	hojas = {} hojaT = {} for i = 1, 9 do hojas[i] = E.parte("Hoja", V(3.4, 3.2, 0.06), C3(245, 245, 240)) hojaT[i] = M.texto(hojas[i], Enum.NormalId.Front, "", C3(40, 40, 60)) end
	-- museo
	local MB, MO = C3(240, 236, 226), C3(255, 205, 70)
	local m = {{"Piso", V(56, 0.6, 64), CF(0, -0.31, -12), C3(150, 140, 168)}, {"TechoM", V(56, 0.6, 64), CF(0, 24, -12), C3(110, 40, 60)}, {"Fondo", V(56, 24, 0.6), CF(0, 12, 14), C3(176, 60, 84)}, {"LadoA", V(0.6, 24, 64), CF(-27, 12, -12), C3(150, 48, 72)}, {"LadoB", V(0.6, 24, 64), CF(27, 12, -12), C3(150, 48, 72)}, {"Tarima", V(17, 1, 12), CF(0, 0.5, 5), MB}, {"Zocalo", V(56, 1.2, 0.4), CF(0, 0.6, 13.6), MO},
		{"Rotulo", V(17, 3.4, 0.4), CF(0, 16.6, 13.5), C3(35, 35, 46)}, {"Pedestal", V(6, 3, 5), CF(16, 1.5, 7), MB}, {"PlacaP", V(4.4, 1.2, 0.2), CF(16, 1.6, 4.4), MO}, {"MarcoP", V(6.8, 11, 0.4), CF(-17, 5.5, 13.6), MO}, {"Hueco", V(5.6, 10, 0.2), CF(-17, 5, 13.35), C3(236, 205, 150)}}
	for _, x in ipairs({-22.5, -11.4, 11, 22}) do table.insert(m, {"Columna", V(22, 2, 2), CF(x, 11, 12.4) * CFrame.Angles(0, 0, rad(90)), MB, nil, M.CIL}) end
	for i, x in ipairs({-9.6, -3.2, 3.2, 9.6}) do table.insert(m, {"Poste", V(3.6, 0.45, 0.45), CF(x, 1.8, -2.6) * CFrame.Angles(0, 0, rad(90)), MO, nil, M.CIL}) table.insert(m, {"Bola", V(0.8, 0.8, 0.8), CF(x, 3.8, -2.6), MO, nil, M.BOLA}) if i < 4 then table.insert(m, {"Soga", V(6.2, 0.35, 0.35), CF(x + 3.2, 3, -2.6), C3(210, 40, 60), nil, M.CIL}) end end
	museo = E.grupo(m) museo.n.TechoM.CastShadow = false cuarto.n.Techo.CastShadow = false M.texto(museo.n.Rotulo, Enum.NormalId.Front, "EL DURMIENTE", C3(255, 215, 90), nil, 30) M.texto(museo.n.PlacaP, Enum.NormalId.Front, "MAX, DORMIDO", C3(70, 45, 10))
	local O = C3(255, 200, 50) local function est(k, y) return {{"Cama", V(6 * k, 1.2 * k, 3.4 * k), CF(0, 0.6 * k + y, 0), O}, {"Cuerpo", V(3.4 * k, 1 * k, 2 * k), CF(0.8 * k, 1.7 * k + y, 0), O}, {"Cab", V(1.3 * k, 1.3 * k, 1.3 * k), CF(-1.8 * k, 1.9 * k + y, 0), O}, {"Ala", V(0.2 * k, 2 * k, 2 * k), CF(-2.4 * k, 1.9 * k + y, 0), O}, {"Copa", V(0.8 * k, 1.3 * k, 1.3 * k), CF(-2.9 * k, 1.9 * k + y, 0), O}} end
	local ed = est(1, 0) table.insert(ed, {"Ped", V(5.4, 1.4, 4), CF(0, -0.62, 0), C3(235, 230, 220)}) estatua = E.grupo(ed) for _, p in ipairs(estatua.p) do if p.Name ~= "Ped" then p.Material = Enum.Material.Metal p.Reflectance = 0.15 end end
	barba = {} for i = 1, 9 do barba[i] = {} for j = 1, 4 do barba[i][j] = E.parte("Barba", V(({1.3, 1.45, 1.4, 1.25, 1.1, 0.95, 0.75, 0.55, 0.35})[i] / 4 + 0.02, 1.0 + 0.12 * M.hash(i * 4 + j), 0.34 + 0.12 * (j % 2)), C3(126, 84, 52)) end end
	for i = 1, 9 do for j = 1, 4 do barba[i][j].Material = Enum.Material.Fabric end end
	function barba.poner(i, cf) local w = ({1.3, 1.45, 1.4, 1.25, 1.1, 0.95, 0.75, 0.55, 0.35})[i] / 4 for j = 1, 4 do barba[i][j].CFrame = cf and cf * CF((j - 2.5) * w, 0.1 * (M.hash(i * 9 + j) - 0.5), 0.05 * (j % 2)) or M.FUERA end end
	zzz = {} for i = 1, 3 do zzz[i] = E.parte("Z", V(1.4, 1.4, 0.05), C3(255, 255, 255), nil, nil, 1) M.texto(zzz[i], Enum.NormalId.Front, "Z", C3(255, 255, 255)) end
end
local FL = {7.45, 11.45}
E.fx(0, 7.55, function(t) cuarto.poner(A) cama.poner(A * CF(-5, 0, 6)) end) E.fx(7.55, 11.5, function() cuarto.poner(A) cama.poner(A * CF(-5, 0, 6)) end)
E.fx(11.5, 20, function() museo.poner(B) camaB.poner(B * CF(0, 1, 5)) end)
E.fx(7.55, 11.5, function(t) estatua.poner(A * CF(11, 1.5, 1), 1.25) placa.CFrame = A * CF(11, 0.76, -1.6) end, function() if placa then placa.CFrame = M.FUERA end end) E.fx(11.5, 20, function() estatua.poner(B * CF(16, 3, 7)) end)
E.fx(0, 11.5, function(t) local base0 = t < 7.5 and 1.4 or 7.6 local tope = math.min(9, math.max(1, math.floor((t - base0) / 0.28) + 2)) if t < base0 then tope = 1 end for i, h in ipairs(hojas) do local tx = i <= tope and tostring((t < 7.5 and 2025 or 2035) + (i == 9 and 11 or i)) or "" if hojaT[i].Text ~= tx then hojaT[i].Text = tx end local t0 = (t < 7.5 and 1.4 or 7.6) + (i - 1) * 0.28 local k = t - t0 if i == 9 or k < 0 then h.CFrame = A * CF(3.4, 9.3, 11.88 - (9 - i) * 0.012) else h.CFrame = A * CF(3.4 + sin(k * 3 + i) * 2.2, math.max(0.1 + i * 0.03, 9.3 - k * 4.2), 11.2 - math.min(k, 2) * 1.4) * (9.3 - k * 4.2 > 0.1 and CFrame.Angles(k * 2.3, k * 1.7, k) or CFrame.Angles(rad(90), 0, i)) end end end, function() for _, h in ipairs(hojas or {}) do h.CFrame = M.FUERA end end)
-- barba: cadena desde el mentón
local function largo(t) return t < 7.5 and 6 or t < 11.5 and 8 or 9 end
E.fx(0, 20, function(t) local h = E.cabeza("Max") if not h then for i = 1, 9 do barba.poner(i) end return end
	local p = (h * CF(0, -0.62, -0.6)).Position local acost = h.LookVector.Y > 0.6 local n = largo(t) local corre = t > 15.55 local tono = t < 7.5 and 1 or t < 11.5 and 2 or 3
	if barba.tono ~= tono then barba.tono = tono local c = ({C3(118, 72, 42), C3(158, 152, 148), C3(240, 240, 246)})[tono] for i = 1, 9 do for j = 1, 4 do barba[i][j].Color = c:Lerp(tono == 1 and C3(66, 38, 22) or C3(112, 110, 118), 0.32 * M.hash(i * 13 + j * 5)) end end end
	for i = 1, 9 do if i > n then barba.poner(i) else
		local dir if corre then dir = V(1, -0.32 + 0.3 * sin(t * 12 - i * 0.9), 0.1 * sin(t * 9 - i)).Unit elseif acost then dir = i <= 2 and V(0.35, -0.05, -1).Unit or V(0.08 * sin(i), -1, -0.1).Unit else dir = V(0.05 * sin(t * 2 + i), -1, -0.18 + (i < 3 and -0.25 or 0)).Unit end
		local nx = p + dir * 0.82 local piso = acost and i <= 2 and 0 or 0.4 if nx.Y < piso then nx = V(nx.X + 0.35, piso, nx.Z - 0.62) end
		local d = (nx - p).Unit local z = V(0, 0, -1) if math.abs(d.Z) > 0.8 then z = V(0, 1, 0) end local xx = d:Cross(z).Unit barba.poner(i, CFrame.fromMatrix((p + nx) / 2, xx, -d)) p = nx end end end)
E.fx(11.5, 14.3, function(t) for i, z in ipairs(zzz) do local k = ((t - 11.5) * 0.7 + i / 3) % 1 z.CFrame = B * CF(-3 + k * 2 + 0.5 * sin(k * 6), 6.5 + k * 4.5, 3) end end, function() for _, z in ipairs(zzz or {}) do z.CFrame = M.FUERA end end)
-- Max: sentado en la cama / acostado
local function acostado(o, t) return {root = o * CF(-0.9, 3.95, 0) * CFrame.Angles(0, rad(-90), 0) * CFrame.Angles(rad(90), 0, 0), a = {LeftShoulder = vv(18 + 2 * sin(t * 2), 0, 6), RightShoulder = vv(18, 0, -6), LeftElbow = vv(50), RightElbow = vv(50), Neck = vv(4, 0, 0)}} end
local function sentado(o, t, k) return {root = o * CF(-1.4, 5.1, -3.05) * CFrame.Angles(rad(2 * sin(t * 2)), 0, 0), a = suma(P.SIENTA, P.resp(t))} end
local OA, OB = A * CF(-5, 0, 6), B * CF(0, 1, 5)
E.seg("Max", 0, 7.55, function(t) if t < 6.95 then local o = sentado(OA, t) if t < 1.2 then o.a = suma(P.SIENTA, hacia({}, {LeftShoulder = vv(120, 0, 10), RightShoulder = vv(120, 0, -10), LeftElbow = vv(70), RightElbow = vv(70)}, 1), {Neck = vv(-10)}) elseif t > 5.7 then o.a = suma(o.a, hacia({}, {RightShoulder = vv(130, 0, 40), RightElbow = vv(20), Neck = vv(14), LeftShoulder = vv(120, 0, -50)}, ven(t, 5.75, 6, 6.7, 6.95))) end return o end return acostado(OA, t) end)
E.seg("Max", 7.55, 11.5, function(t) if t < 9.95 then return sentado(OA, t) end local o = sentado(OA, t) o.a = suma(o.a, {Neck = vv(12 * u(t, 10, 10.4))}) return o end)
E.seg("Max", 11.5, 14.3, function(t) return acostado(OB, t) end)
E.seg("Max", 14.3, 15.55, function(t) return {p = V(720 - 1, 0, -5.6), y = 0, d = V(0.05, 0, -1), a = suma(P.resp(t), {LeftShoulder = vv(0, 0, 4), RightShoulder = vv(t > 14.6 and 150 or 0, 0, -14), RightElbow = vv(t > 14.6 and 100 or 0)})} end)
E.seg("Max", 15.55, 20, function(t) local x = 729 - (t - 15.55) * 3.4 return {p = V(x, 0, -11.6), y = 0, d = V(-1, 0, -0.35), a = suma(P.piernas((t - 15.55) * 13), P.panico(t), {Waist = vv(-8)})} end)
E.fx(6.95, 7.55, function() manta.poner(OA) end) E.fx(11.5, 14.3, function() manta.poner(OB) end)
E.seg("Leo", 4.25, 7.55, function(t) return {p = V(626.5, 0, 4.4), y = 0, d = V(-0.6, 0, -1), a = suma(P.resp(t), hacia({}, P.DUDA, ven(t, 4.4, 4.6, 5.6, 5.9)))} end)
for i = 1, 3 do E.seg("H" .. i, 4.25, 7.55, function(t) return {p = V(628.4 + i * 1.7, 0, 3.4 - (i % 2) * 1.6), y = 0, d = V(-0.6, 0, -1), a = suma(P.resp(t, i), t > 4.6 and P.saludo(t + i) or {}), sube = 0.5 * math.abs(sin(t * 6 + i))} end) end
E.seg("Alcalde", 7.55, 11.5, function(t) local k = u(t, 10.8, 11.0) return {p = V(625.2 - 2.6 * k, 0, 1.6 - 1 * k), y = 0, d = V(-0.35, 0, -1), a = suma(P.resp(t), hacia({}, {LeftShoulder = vv(75, 0, -70), LeftElbow = vv(5)}, ven(t, 8.7, 8.9, 9.8, 10)), hacia({}, {LeftShoulder = vv(95, 0, 10), RightShoulder = vv(95, 0, -10)}, k), {Waist = vv(-14 * k)})} end)
E.seg("Guia", 11.5, 20, function(t) return {p = V(708.6, 0, -4.6), y = 0, d = V(0.45, 0, -1), a = suma(P.resp(t), t < 14.3 and hacia({}, {LeftShoulder = vv(70, 0, -70), LeftElbow = vv(8)}, 1) or P.panico(t))} end)
for i, n in ipairs({"T1", "T2", "T3"}) do E.seg(n, 11.5, 20, function(t) return {p = V(724 + i * 3.8, 0, -5.4 - (i % 2) * 1.2), y = 0, d = t < 14.3 and V(-0.9, 0, 0.35) or V(-0.5, 0, -1), a = t < 14.3 and suma(P.resp(t, i), {RightShoulder = vv(110, 0, -10), RightElbow = vv(50)}) or t < 15.6 and {RightShoulder = vv(150, 0, -14), RightElbow = vv(100)} or P.resp(t)} end) end
E.seg("Mama", 14.0, 15.55, function(t) return {p = V(712.8, 0, -7.4), y = 0, d = V(0.35, 0, -1), a = suma(P.resp(t), P.JARRA, {Waist = vv(-10 * ven(t, 14.35, 14.45, 15.2, 15.4))})} end)
E.seg("Mama", 15.55, 20, function(t) local x = 734.0 - (t - 15.55) * 3.4 return {p = V(x, 0, -11.2), y = 0, d = V(-1, 0, -0.35), a = suma(P.piernas((t - 15.55) * 11, 0.8), {RightShoulder = vv(150 + 20 * sin(t * 12), 0, 15), RightElbow = vv(25), LeftShoulder = vv(-20 + 30 * sin(t * 11)), LeftElbow = vv(70), Waist = vv(-6)})} end)
E.cerrados = function(a, t) return a == "Max" and ((t > 6.9 and t < 7.55) or (t > 11.45 and t < 14.3)) end
E.cara("Max", 0, "sorpresa", 1.2, "preocupado", 4.3, "sorpresa", 5.6, "normal", 7.6, "sospecha", 10, "normal", 11, "sorpresa", 14.3, "miedo", 15.5, "miedo") E.cara("Leo", 0, "decidido", 5.7, "sorpresa") E.cara("Alcalde", 0, "decidido", 8.7, "feliz", 10.2, "sorpresa", 10.85, "miedo") E.cara("Guia", 0, "normal", 14.3, "miedo") E.cara("Mama", 0, "decidido")
for i = 1, 3 do E.cara("H" .. i, 0, "feliz") E.cara("T" .. i, 0, "feliz", 14.3, "miedo") end
E.focos.CamaA = function() return V(613.8, 4.6, 3) end
E.plano{t0 = 0, t1 = 1.25, s = "CamaA", d = V(0.12, 0.02, -1), dist = 12.5, fov = 52, mov = "in", ly = -0.4, dutch = 4, shake = 0.8}
E.plano{t0 = 1.25, t1 = 2.8, p = V(622.6, 8.4, 11), d = V(0.05, -0.05, -1), dist = 12.5, fov = 54, mov = "in"}
E.plano{t0 = 2.8, t1 = 4.25, s = "CamaA", d = V(0.5, 0.1, -1), dist = 16, fov = 54, mov = "in", ly = 0.6}
E.plano{t0 = 4.25, t1 = 5.75, p = V(629, 4, 4), d = V(-0.2, 0.05, -1), dist = 13.5, fov = 52, mov = "in"}
E.plano{t0 = 5.75, t1 = 7.55, p = V(613.6, 4.8, 3), d = V(-0.12, 0.06, -1), dist = 10, fov = 50, mov = "in"}
E.plano{t0 = 7.55, t1 = 8.75, p = V(625, 4.7, 1.6), d = V(-0.1, 0.02, -1), dist = 7, fov = 48, mov = "snap", ly = 0.2}
E.plano{t0 = 8.75, t1 = 9.95, p = V(628.6, 3.6, 1.2), d = V(0.05, 0.16, -1), dist = 17, fov = 52, mov = "in"}
E.plano{t0 = 9.95, t1 = 10.85, p = V(613.6, 4.9, 3), d = V(0.05, 0.02, -1), dist = 7, fov = 48, mov = "in"}
E.plano{t0 = 10.85, t1 = 11.5, p = V(622.4, 5, 0.6), d = V(-0.2, 0.0, -1), dist = 5.4, fov = 50, mov = "snap", shake = 1.2}
E.plano{t0 = 11.5, t1 = 14.1, p = V(719, 7, 4), d = V(-0.05, 0.08, -1), dist = 23, lejos = true, fov = 56, mov = "in", fz = 0.22}
E.plano{t0 = 14.1, t1 = 15.55, p = V(715.6, 5, -6.5), d = V(0.05, 0.03, -1), dist = 11, fov = 54, mov = "snap", shake = 1.5}
E.plano{t0 = 15.55, t1 = 17.45, s = "Max", d = V(-0.65, 0.06, -1), dist = 9.6, fov = 54, mov = "in", ly = 0.3, lx = 1.6}
E.plano{t0 = 17.45, t1 = 19.8, s = "Mama", d = V(-0.75, 0.05, -1), dist = 12, fov = 56, mov = "in", ly = 0.3, lx = -2.2}
function E.ignora() return false end
function E.mini() return V(616.2, 5.6, -8.6), V(614.2, 4.8, 3), 54 end E.miniT = 0.8
return E
