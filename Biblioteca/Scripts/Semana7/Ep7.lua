-- Ep 7: A las 12, tus promesas se cumplen a la fuerza (noche, plaza)
local M = require(script.Parent.Motor) local E = M.nuevo("Promesa") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad = math.sin, math.cos, math.rad
E.voces(7) E.noche = true E.luz = "noche" E.miniLuz = "noche"
E.actor("Leo", "Leo") E.actor("Max", "Max") E.actor("Ella", "Ella") E.actor("Senor", "Tendero") E.actor("Senora", "Profesora", {quitar = {"LentesMarco", "Lente"}}) E.actor("F1", "Vecino1") E.actor("F2", "Vecino9") E.actor("F3", "Heladero") E.actor("F4", "Vecino12")
E.esconderZona(35, 70, 38, 40) E.esconderZona(35, 37, 52, 59) E.esconderZona(68, 70, 52, 59) E.esconderZona(35, 45, 30, 42, 0.45) E.esconderZona(26, 34, 28, 37) E.esconderZona(72, 80, 28, 37) E.esconderZona(22, 82, 25.8, 26.6)
local FU = V(52.5, 0, 55.5) local R = 14.2
local reloj, lechuga, torta, libro, gorros, fuegos, foquitos, resorte = nil, nil, nil, nil, {}, {}, nil, nil
function E.construir(F)
	local d = {{"Torre", V(4.6, 20, 4.6), CF(0, 10, 0), C3(255, 235, 200)}, {"Cap", V(6, 1, 6), CF(0, 20.4, 0), C3(210, 60, 70)}, {"Techo", V(4, 2.4, 4), CF(0, 22, 0), C3(210, 60, 70)}, {"Punta", V(1.4, 1.4, 1.4), CF(0, 24, 0), C3(255, 220, 70), M.NEON, M.BOLA}, {"Aro", V(0.3, 5.2, 5.2), CF(0, 16.4, -2.4) * CFrame.Angles(0, rad(90), 0), C3(210, 60, 70), nil, M.CIL}, {"Cara", V(0.3, 4.6, 4.6), CF(0, 16.4, -2.5) * CFrame.Angles(0, rad(90), 0), C3(255, 246, 214), nil, M.CIL}, {"Aguja1", V(0.3, 1.9, 0.15), CF(0, 17.2, -2.75), C3(30, 30, 45)}, {"Aguja2", V(0.4, 1.3, 0.15), CF(0, 16.95, -2.76), C3(30, 30, 45)}, {"Base", V(6, 1, 6), CF(0, 0.5, 0), C3(210, 60, 70)}}
	for i = 0, 11 do local a = i * math.pi / 6 table.insert(d, {"Hora", V(0.3, 0.3, 0.1), CF(cos(a) * 1.95, 16.4 + sin(a) * 1.95, -2.7), C3(30, 30, 45)}) end
	reloj = E.grupo(d)
	lechuga = E.grupo({{"L", V(1.5, 0.35, 1.3), CF(0, 0, 0), C3(130, 215, 80)}, {"L", V(1.2, 0.3, 1.5), CF(0.1, 0.25, 0.1) * CFrame.Angles(0.3, 0.5, 0), C3(95, 185, 60)}, {"L", V(1, 0.3, 1), CF(-0.1, 0.45, 0) * CFrame.Angles(0, 1, 0.3), C3(165, 235, 110)}})
	torta = E.grupo({{"T", V(0.9, 1.7, 1.7), CF(0, 0, 0) * CFrame.Angles(0, 0, rad(90)), C3(255, 170, 200), nil, M.CIL}, {"C", V(0.3, 1.75, 1.75), CF(0, 0.45, 0) * CFrame.Angles(0, 0, rad(90)), C3(255, 255, 255), nil, M.CIL}, {"G", V(0.5, 0.5, 0.5), CF(0, 0.85, 0), C3(230, 40, 50), nil, M.BOLA}})
	libro = E.grupo({{"Tapa", V(2.6, 2.1, 0.25), CF(0, 0, -0.35), C3(60, 110, 220)}, {"Hojas", V(2.4, 1.9, 0.4), CF(0, 0, 0), C3(255, 252, 240)}, {"Titulo", V(1.9, 1, 0.05), CF(0, 0.2, -0.5), C3(255, 220, 90)}}) M.texto(libro.n.Titulo, Enum.NormalId.Front, "LEER MÁS", C3(40, 50, 110))
	local col = {C3(255, 80, 90), C3(255, 215, 70), C3(100, 225, 120), C3(110, 170, 255), C3(255, 130, 220)}
	local f = {} for i = 0, 27 do local a = i / 28 * math.pi * 2 table.insert(f, {"Foco", V(0.6, 0.6, 0.6), CF(cos(a) * 20, 8.6 - 0.9 * math.abs(sin(a * 7)), sin(a) * 20), col[i % 5 + 1], M.NEON, M.BOLA}) end foquitos = E.grupo(f)
	-- fuegos artificiales en bucle
	for k = 1, 7 do local L = {} for i = 1, 26 do L[i] = E.parte("Chispa", V(0.9, 0.9, 0.9), col[(k + i % 2) % 5 + 1], M.NEON, M.BOLA) L[i].CastShadow = false end fuegos[k] = L end
	for _, a in ipairs({{12.62, 47.5}, {13.75, 57}, {14.75, 47}}) do E.estallido(function() return V(a[2], 4.5, 35) end, a[1], 0.6, 16, {C3(255, 240, 120), C3(255, 255, 255), C3(255, 130, 200)}, {tam = 0.8, vel = 14, alto = 9, g = 12, mat = M.NEON}) end
end
E.fx(0, 21, function(t) reloj.poner(CF(52.5, 0.3, 80)) 
	for k, L in ipairs(fuegos) do local per = 1.9 local tt = (t + k * 0.27) % per local n = math.floor((t + k * 0.27) / per) local cx, cy = 52.5 + (M.hash(k * 7 + n) - 0.5) * 74, 34 + M.hash(k * 3 + n) * 20 local cz = 98 + M.hash(k + n * 5) * 20
		for i, p in ipairs(L) do if tt < 0.35 then p.CFrame = i <= 3 and CF(cx, cy * (tt / 0.35) - i * 0.9, cz) or M.FUERA p.Transparency = 0 else local q = tt - 0.35 local a, b = i * 2.399, math.acos(1 - 2 * (i - 0.5) / #L) local r = 15 * (1 - math.exp(-q * 3)) p.CFrame = CF(cx + sin(b) * cos(a) * r, cy + cos(b) * r - q * q * 2.5, cz + sin(b) * sin(a) * r) p.Transparency = math.clamp((q - 0.7) / 0.8, 0, 1) end end end end)
-- pista circular
local function pista(ang, r) return V(FU.X + cos(ang) * (r or R), 0, FU.Z + sin(ang) * (r or R)), V(-sin(ang), 0, cos(ang)) end
local function leoCorre(t, a0, vel) local a = a0 + vel * t local p, d = pista(a) return {p = p, d = d * (vel > 0 and 1 or -1), a = suma(P.piernas(a * 13), P.panico(t), {Waist = vv(-6)})} end
E.seg("Leo", 0, 4.6, function(t) if t < 1.35 then local z = 41 - t * 5 return {p = V(52.5 - 2.6 + t, 0, z), d = V(0.12, 0, -1), a = suma(P.piernas(t * 17), P.panico(t), {Waist = vv(-8)})} end return leoCorre(t - 1.35, -2.4, 1.15) end)
E.seg("Leo", 7.7, 9.25, function(t) local x = 44 + (t - 7.7) * 8.6 return {p = V(x, 0, 38.4), d = V(1, 0, -0.12), a = suma(P.piernas(x * 1.05), P.panico(t), {Neck = vv(0, t > 8.4 and 30 or -20), Waist = vv(-6)})} end)
E.seg("Leo", 9.25, 17.5, function(t) return leoCorre(t, 1.2, 1.15) end)
local MX = V(52.5, 0, 34.6)
-- lechuga y libro
E.seg("Senor", 4.6, 6.1, function(t) local k = (t - 4.6) % 0.75 / 0.75 return {p = V(39.5, 0, 36), d = V(0.1, 0, -1), a = suma(P.resp(t), {RightShoulder = vv(50 + 45 * sin(k * math.pi), 0, -16), RightElbow = vv(70), Neck = vv(6 * sin(k * math.pi)), LeftShoulder = vv(60, 0, -30), LeftElbow = vv(40)})} end)
E.fx(4.6, 6.1, function(t) local h, m = E.cabeza("Senor"), E.mano("Senor") if h and m then torta.poner(CF((m * CF(0, -0.8, -0.2)).Position), 0.72) local k = math.clamp(((t - 4.6) % 0.75) / 0.4, 0, 1) local a, b = (h * CF(4.5, 3.4, -2.5)).Position, (h * CF(0, -0.35, -1.0)).Position lechuga.poner(CF(a:Lerp(b, k) + V(0, 1.4 * sin(k * math.pi), 0)) * CFrame.Angles((1 - k) * 6, (1 - k) * 4, 0)) end end, function() if torta then torta.poner(nil) lechuga.poner(nil) end end)
E.seg("Senora", 6.1, 7.7, function(t) local x = 63 + (t - 6.1) * 1.8 return {p = V(x, 0, 36.2), d = V(0.35, 0, -1), a = suma(P.caminar((t - 6.1) * 9, 0.7), {LeftShoulder = vv(95 + 10 * sin(t * 6), 0, -26), RightShoulder = vv(95 - 10 * sin(t * 6), 0, 26), LeftElbow = vv(10), RightElbow = vv(10)})} end)
E.fx(6.1, 7.7, function() local h = E.cabeza("Senora") if h then libro.poner(h * CF(0, -0.05, -1.05)) end end, function() if libro then libro.poner(nil) end end)
-- Max y ella: rebotes
local REB = {{12.6, -1, 47.8}, {13.72, 1, 57.2}, {14.72, -1, 47.4}}
E.seg("Max", 7.7, 15.6, function(t)
	if t < 12.6 then return {p = MX, d = t < 9.25 and V(-0.2, 0, -1) or V(0, 0, -1), a = suma(P.resp(t), hacia({}, P.CRUZADOS, u(t, 9.2, 9.5) * (1 - u(t, 11.3, 11.6))), hacia({}, P.saludo(t), u(t, 11.6, 11.8)))} end
	local x0 = MX.X for i, r in ipairs(REB) do local fin = REB[i + 1] and REB[i + 1][1] or 15.6 if t < fin then local k = lin(t, r[1], r[1] + 0.62) local x = x0 + (r[3] - x0) * k local g = r[2] * 360 * k if k < 1 then return {root = CF(x, 3.4 + 6.4 * sin(k * math.pi), 34.6) * CFrame.Angles(0, 0, rad(-g)), foco = V(x, 3.4 + 6.4 * sin(k * math.pi), 34.6), a = P.VUELO} end return {p = V(r[3], 0, 34.6), d = V(-r[2] * 0.6, 0, -1), a = suma(P.resp(t), P.DUDA, {Waist = vv(0, 0, 8 * sin(t * 16) * (1 - lin(t, r[1] + 0.62, r[1] + 1)))})} end x0 = r[3] end end)
E.seg("Ella", 11.2, 15.6, function(t) if t < 12.55 then local x = 63 - 6.6 * lin(t, 11.2, 12.5) return {p = V(x, 0, 34.8), d = V(-1, 0, -0.3), a = suma(P.caminar(x * 1.7, 0.7), P.saludo(t))} end
	if t < 13.1 then return {p = V(56.4, 0, 34.8), d = V(-1, 0, -0.3), a = suma(P.resp(t), P.DUDA)} end
	if t < 13.7 then local x = 56.4 - 3.9 * lin(t, 13.1, 13.7) return {p = V(x, 0, 34.9), d = V(-1, 0, -0.2), a = P.caminar(x * 1.8)} end if t < 14.2 then return {p = V(52.5, 0, 34.9), d = V(1, 0, -0.4), a = suma(P.resp(t), P.DUDA)} end
	local x = 52.5 + 0.7 * lin(t, 14.2, 14.7) return {p = V(x, 0, 34.9), d = V(t < 14.9 and 1 or -0.6, 0, -0.6), a = suma(P.resp(t), t < 14.7 and P.caminar(x * 1.8) or P.DUDA)} end)
E.seg("Ella", 15.6, 17.5, function(t) local x = 53.2 - 9 * u(t, 16.9, 17.5) return {p = V(x, 0, 34.9), d = t < 16.8 and V(-0.35, 0, -1) or V(-1, 0, -0.2), a = suma(hacia(P.resp(t), P.ABIERTOS, u(t, 15.6, 16.0)), t > 16.8 and P.piernas(x * 1.2) or {LeftHip = vv(10 * math.max(0, sin(t * 24))), RightHip = vv(10 * math.max(0, -sin(t * 24)))})} end)
E.seg("Max", 15.6, 17.5, function(t) return {p = V(45 - 9 * lin(t, 16.7, 17.5), 0, 34.6), d = t < 16.7 and V(1, 0, -0.6) or V(-1, 0, -0.1), a = t < 16.7 and suma(P.resp(t), P.DUDA) or suma(P.piernas(t * 18), P.panico(t))} end)
-- persecución final alrededor de la fuente
local function fin(a0) return function(t) local a = a0 - (t - 17.5) * 0.92 local p, d = pista(a, 14.4) return p, d * -1, a end end
local fL, fM, fE = fin(-1.95), fin(-1.32), fin(-0.86)
E.seg("Leo", 17.5, 21, function(t) local p, d, a = fL(t) return {p = p, d = d, a = suma(P.piernas(a * 14), P.panico(t), {Waist = vv(-6)})} end)
E.seg("Max", 17.5, 21, function(t) local p, d, a = fM(t) return {p = p, d = d, a = suma(P.correr(a * 14), {Neck = vv(2, -14)})} end)
E.seg("Ella", 17.5, 21, function(t) local p, d, a = fE(t) return {p = p, d = d, a = suma(P.piernas(a * 14), P.ABIERTOS, {Waist = vv(-6)})} end)
-- fiesta de fondo
for i, n in ipairs({"F1", "F2", "F3", "F4"}) do local x = ({31.5, 74.5, 34, 71.5})[i] local z = ({47, 48, 62, 63})[i] E.seg(n, 0, 21, function(t) return {p = V((i == 3 or i == 1) and t > 18.4 and -400 or x, 0, z), d = V(i % 2 == 0 and -0.3 or 0.3, 0, -1), a = i % 2 == 0 and P.festejo(t, i) or P.baile(t + i)} end) end
E.cara("Leo", 0, "miedo", 7.7, "sorpresa", 17.5, "miedo") E.cara("Max", 0, "normal", 9.2, "sospecha", 11.4, "feliz", 12.55, "sorpresa", 13.2, "feliz", 13.7, "sorpresa", 14.5, "preocupado", 15.6, "preocupado", 16.4, "miedo", 18.4, "preocupado") E.cara("Ella", 0, "feliz", 12.6, "sorpresa", 13.2, "feliz", 13.75, "sorpresa", 15.6, "feliz") E.cara("Senor", 0, "preocupado", 5.2, "miedo") E.cara("Senora", 0, "feliz") for i = 1, 4 do E.cara("F" .. i, 0, "feliz") end
E.plano{t0 = 0, t1 = 1.35, s = "Leo", d = V(0.12, 0.04, -1), dist = 9.6, fov = 56, mov = "in", ly = 1, shake = 0.6, temblor = true, dutch = 4}
E.plano{t0 = 1.35, t1 = 3.1, p = V(52.5, 17.5, 77), d = V(0.18, -0.22, -1), dist = 19, lejos = true, fov = 60, mov = "in"}
E.plano{t0 = 3.1, t1 = 4.6, p = V(52.5, 6, 52), d = V(-0.2, 0.16, -1), dist = 27, lejos = true, fov = 56, mov = "in"}
E.plano{t0 = 4.6, t1 = 6.1, s = "Senor", d = V(0.2, 0.03, -1), dist = 6.6, fov = 48, mov = "in", ly = 0.8, fijo = true}
E.plano{t0 = 6.1, t1 = 7.7, p = V(64.4, 4.7, 36), d = V(-0.05, 0.04, -1), dist = 8, fov = 50, mov = "in"}
E.plano{t0 = 7.7, t1 = 9.25, p = V(51.6, 4.6, 36), d = V(-0.05, 0.05, -1), dist = 14, fov = 56, mov = "in"}
E.plano{t0 = 9.25, t1 = 11.15, s = "Max", d = V(0.08, 0.02, -1), dist = 5.8, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 11.15, t1 = 12.55, p = V(55.4, 4.7, 34.8), d = V(0.0, 0.04, -1), dist = 12, fov = 54, mov = "in"}
E.plano{t0 = 12.55, t1 = 13.65, p = V(52, 6.2, 34.8), d = V(0.1, 0.0, -1), dist = 17, fov = 58, mov = "snap", shake = 1.2}
E.plano{t0 = 13.65, t1 = 15.6, p = V(52, 6.2, 34.8), d = V(-0.15, 0.0, -1), dist = 17, fov = 58, mov = "in", shake = 1}
E.plano{t0 = 15.6, t1 = 16.75, p = V(53.2, 4.9, 34.9), d = V(-0.2, 0.02, -1), dist = 8, fov = 52, mov = "in"}
E.plano{t0 = 16.75, t1 = 17.5, p = V(45, 4.4, 35), d = V(-0.35, 0.05, -1), dist = 15, fov = 56, mov = "in"}
E.plano{t0 = 17.5, t1 = 18.45, p = V(52.5, 3, 50), d = V(0.05, 0.42, -1), dist = 33, lejos = true, fov = 58, mov = "in"}
E.plano{t0 = 18.45, t1 = 20.8, s = "Max", df = function(t) local a = -1.32 - (t - 17.5) * 0.92 return V(sin(a), 0.1, -cos(a)) + V(cos(a), 0, sin(a)) * 1.25 end, dist = 8.6, fov = 54, mov = "in", ly = 0.5}
function E.ignora() return false end
function E.mini() return V(52.0, 4.0, 24.6), V(50.9, 6.3, 34.8), 58 end E.miniT = 13.25
return E
