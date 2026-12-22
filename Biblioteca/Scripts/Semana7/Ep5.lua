-- Ep 5: Hoy, si te crees la broma, se vuelve real
local M = require(script.Parent.Motor) local E = M.nuevo("Broma") local P, V, CF, C3, vv = M.P, M.V, M.CF, M.C3, M.vv
local u, lin, ven, suma, hacia = M.u, M.lin, M.ven, M.suma, M.hacia local sin, cos, rad = math.sin, math.cos, math.rad
E.voces(5)
E.actor("Max", "Max") E.actor("Leo", "Leo") E.actor("Ex", "Ella", {color = {["^V_Torso$"] = C3(130, 80, 210), ["^V_Panza$"] = C3(130, 80, 210), ["^V_BrazoSup$"] = C3(130, 80, 210), ["^V_Cabeza$"] = C3(246, 204, 168), ["^Head$"] = C3(246, 204, 168), ["^V_Antebrazo$"] = C3(246, 204, 168), ["^V_Puno$"] = C3(246, 204, 168), ["^Pelo"] = C3(190, 50, 40), ["^V_Muslo$"] = C3(45, 45, 60), ["^V_Pierna$"] = C3(45, 45, 60)}})
E.actor("MamaLeo", "Mama", {color = {["^V_Torso$"] = C3(255, 150, 60), ["^V_BrazoSup$"] = C3(255, 150, 60), ["^V_Antebrazo$"] = C3(255, 150, 60), ["^Falda$"] = C3(90, 60, 130), ["^V_Muslo$"] = C3(90, 60, 130), ["^V_Cinturon$"] = C3(90, 60, 130), ["^Pelo"] = C3(25, 25, 28), ["^Mono$"] = C3(25, 25, 28), ["^V_Cabeza$"] = C3(176, 122, 86), ["^Head$"] = C3(176, 122, 86), ["^V_Puno$"] = C3(176, 122, 86), ["^V_Pierna$"] = C3(176, 122, 86)}})
E.esconderZona(-104.5, -66.5, 34, 68, -1) E.esconderZona(-94, -77, 9, 18) E.esconderZona(-104.6, -66, 25.5, 26.7) E.esconderZona(-82, -80, 21, 23) E.esconderZona(50, 55, 38, 40) E.esconderZona(35, 45, 30, 42, 0.45)
local vaca, tiburon, cartel, casa
local MX, LE = V(56, 0, 37.5), V(62.5, 0, 38.5) local VAC = V(48.2, 0.35, 42)
function E.construir(F)
	local W, N, R_ = C3(252, 252, 252), C3(40, 40, 46), C3(255, 170, 180)
	vaca = E.grupo({{"Cuerpo", V(3.4, 3.2, 5.6), CF(0, 3.6, 0), W}, {"Mancha", V(3.46, 1.6, 1.8), CF(0, 4.2, 1), N}, {"Mancha", V(3.46, 1.2, 1.2), CF(0, 3.2, -1.5), N}, {"Mancha", V(1.6, 0.1, 1.8), CF(0.5, 5.2, -0.6), N},
		{"Pata", V(1, 2.1, 1), CF(-1.1, 1.05, -2), W}, {"Pata", V(1, 2.1, 1), CF(1.1, 1.05, -2), N}, {"Pata", V(1, 2.1, 1), CF(-1.1, 1.05, 2), N}, {"Pata", V(1, 2.1, 1), CF(1.1, 1.05, 2), W}, {"Ubre", V(1.3, 0.8, 1.3), CF(0, 1.8, 1.2), R_},
		{"Cabeza", V(2.5, 2.4, 2.2), CF(0, 5.4, -3.6), W}, {"ManchaOjo", V(1.1, 1.3, 0.1), CF(0.68, 5.8, -4.72), N}, {"Hocico", V(2.6, 1.2, 0.8), CF(0, 4.7, -4.9), R_}, {"Nariz", V(0.3, 0.35, 0.1), CF(-0.6, 4.8, -5.33), C3(170, 90, 100)}, {"Nariz", V(0.3, 0.35, 0.1), CF(0.6, 4.8, -5.33), C3(170, 90, 100)},
		{"Ojo", V(0.6, 0.75, 0.1), CF(-0.68, 5.85, -4.78), C3(255, 255, 255)}, {"Ojo", V(0.6, 0.75, 0.1), CF(0.68, 5.85, -4.79), C3(255, 255, 255)}, {"Pup", V(0.28, 0.38, 0.1), CF(-0.6, 5.8, -4.84), N}, {"Pup", V(0.28, 0.38, 0.1), CF(0.6, 5.8, -4.85), N},
		{"Cuerno", V(0.4, 0.9, 0.4), CF(-0.9, 6.9, -3.6), C3(235, 220, 190)}, {"Cuerno", V(0.4, 0.9, 0.4), CF(0.9, 6.9, -3.6), C3(235, 220, 190)}, {"Oreja", V(1, 0.6, 0.3), CF(-1.7, 6, -3.4), N}, {"Oreja", V(1, 0.6, 0.3), CF(1.7, 6, -3.4), N}, {"Cola", V(0.3, 2.4, 0.3), CF(0, 3.8, 3) * CFrame.Angles(rad(-18), 0, 0), W}})
	local G, B = C3(95, 125, 160), C3(245, 248, 252)
	local d = {{"Cuerpo", V(3.2, 3, 6.4), CF(0, 0, 0), G}, {"Panza", V(3.0, 0.9, 6.2), CF(0, -1.35, -0.05), B}, {"Morro", V(2.8, 1.7, 2.6), CF(0, 0.65, -4.2), G}, {"Mandibula", V(2.5, 0.7, 2.2), CF(0, -1.0, -4.1) * CFrame.Angles(rad(-14), 0, 0), B}, {"Boca", V(2.3, 0.8, 1.6), CF(0, -0.35, -3.6), C3(200, 50, 70)},
		{"Aleta", V(0.4, 2.4, 1.8), CF(0, 2.3, 0.4) * CFrame.Angles(rad(28), 0, 0), G}, {"AletaL", V(2.4, 0.35, 1.5), CF(-2.4, -0.5, -0.6) * CFrame.Angles(0, rad(-25), rad(18)), G}, {"AletaL", V(2.4, 0.35, 1.5), CF(2.4, -0.5, -0.6) * CFrame.Angles(0, rad(25), rad(-18)), G}, {"Cola", V(1.2, 1.4, 2.2), CF(0, 0.2, 4), G}, {"ColaA", V(0.35, 3.6, 1.3), CF(0, 0.6, 5.4) * CFrame.Angles(rad(12), 0, 0), G}}
	for i = 0, 4 do table.insert(d, {"Diente", V(0.32, 0.45, 0.2), CF(-1 + i * 0.5, -0.32, -5.42), C3(255, 255, 255)}) end
	for _, s in ipairs({-1, 1}) do table.insert(d, {"Ojo", V(0.12, 0.7, 0.7), CF(1.43 * s, 0.85, -4.1), C3(255, 255, 255), nil, M.CIL}) table.insert(d, {"Pup", V(0.12, 0.36, 0.36), CF(1.5 * s, 0.85, -4.2), N, nil, M.CIL}) end
	tiburon = E.grupo(d)
	cartel = E.grupo({{"Pata", V(0.4, 4, 0.4), CF(-1.8, 2, 0), C3(150, 100, 60)}, {"Pata", V(0.4, 4, 0.4), CF(1.8, 2, 0), C3(150, 100, 60)}, {"Tabla", V(6, 4, 0.3), CF(0, 5.6, 0), C3(255, 225, 80)}})
	M.texto(cartel.n.Tabla, Enum.NormalId.Front, "28 DIC\nDÍA DE\nLAS BROMAS", C3(210, 40, 60))
	casa = M.clonar(F, workspace.CiudadDeMax.Residencial.CasaDeMax, CF(-85.5, 0, 36), function(p) return p.Position.Z < 52 or p.Name == "Muro" or p:IsA("WedgePart") or p.Name:match("Techo") end)
	E.estallido(VAC + V(0, 0.3, 0), 0.22, 0.9, 26, {C3(225, 205, 175), C3(240, 230, 210)}, {tam = 1.7, vel = 13, alto = 9, g = 14, tr = 0.25, desvanece = true})
	E.estallido(V(52.5, 3, 53), 7.55, 1.3, 40, {C3(190, 230, 255), C3(235, 250, 255)}, {tam = 0.9, vel = 9, alto = 24, g = 34})
	E.estallido(V(63, 3, 42.6), 19.45, 0.8, 26, {C3(255, 255, 255), C3(200, 150, 255)}, {tam = 1.8, vel = 9, alto = 9, g = 8, tr = 0.2, desvanece = true})
	E.estallido(function() return V(62.5, 0.6, 38) end, 21.25, 0.8, 18, {C3(225, 225, 230)}, {tam = 1.6, vel = 8, alto = 6, g = 7, tr = 0.35, desvanece = true})
end
E.fx(0, 9.3, function(t) local k = lin(t, 0, 0.22) local y = 26 * (1 - k * k) local s = t > 0.22 and 0.28 * math.exp(-(t - 0.22) * 6) * cos((t - 0.22) * 28) or 0 vaca.poner(CF(VAC + V(0, y, 0)) * CFrame.Angles(0, rad(-28), t < 0.22 and 0.2 or 0.02 * sin(t * 5)), V(1 + s * 0.5, 1 - s, 1 + s * 0.5)) end)
E.fx(14.2, 25, function(t) vaca.poner(CF(VAC) * CFrame.Angles(0, rad(-28), 0.02 * sin(t * 5))) end)
E.fx(1.5, 9.3, function() cartel.poner(CF(67.6, 0.3, 40.5) * CFrame.Angles(0, rad(-6), 0)) end) E.fx(14.2, 25, function() cartel.poner(CF(68.6, 0.3, 40.5) * CFrame.Angles(0, rad(-6), 0)) end)
local function xM(t) return 56 - 15 * lin(t, 7.95, 9.3) end
E.fx(7.55, 9.3, function(t) if t < 8.1 then local k = lin(t, 7.55, 8.1) local a, b = V(52.5, 1.5, 53), V(57.5, 3.3, 39.5) local p = a:Lerp(b, k) + V(0, 9 * sin(k * math.pi), 0) tiburon.poner(CFrame.lookAt(p, p + V(0.35, 0.6 - 1.3 * k, -1))) else local x = xM(t) + 6.8 - 1.6 * lin(t, 8.1, 9.3) local y = 3.3 + 1.7 * math.abs(sin((t - 8.1) * 11)) tiburon.poner(CFrame.lookAt(V(x, y, 38), V(x - 1, y + 0.25 * cos((t - 8.1) * 11), 37.95))) end end)
E.seg("Max", 0, 9.3, function(t)
	if t < 7.95 then local a = P.resp(t) if t < 1.5 then a = suma(P.resp(t), hacia(P.VUELO, P.DUDA, u(t, 0.4, 0.7))) end local d = t < 1.5 and V(-0.5, 0, -1) or V(0.75, 0, -1) if t > 7.0 then a = suma(a, {Neck = vv(0, -40 * u(t, 7.1, 7.4))}) end if t > 7.62 then a = P.panico(t) end return {p = MX, d = d, a = a, sube = t > 0.2 and t < 0.6 and 1.6 * sin((t - 0.2) / 0.4 * math.pi) or 0} end
	local x = xM(t) return {p = V(x, 0, 36.8), d = V(-1, 0, -0.08), a = suma(P.piernas(x * 1.1), P.panico(t), {Waist = vv(-8)})} end)
E.seg("Leo", 0, 9.3, function(t) return {p = LE, d = t < 5.1 and V(-0.25, 0, -1) or t < 7.0 and V(-0.7, 0, -1) or V(-1, 0, -0.4), a = (t > 1.5 and t < 5.1 or t > 7.7) and suma(P.risa(t)) or suma(P.resp(t), hacia({}, P.SENALA, ven(t, 5.3, 5.5, 6.7, 6.9)))} end)
-- casa de gelatina
E.fx(9.3, 14.2, function(t) local q = t > 12.45 and 1 - 0.35 * u(t, 13.6, 14.2) or 0 local s = 0.13 * q * sin((t - 12.45) * 13) casa.poner(CF(-85.5, 0, 36) * CFrame.Angles(0, 0, 0.05 * q * sin((t - 12.45) * 9)), V(1 - s * 0.7, 1 + s, 1 - s * 0.4))
	local on = t > 12.45 if casa.gel ~= on then casa.gel = on for i, p in ipairs(casa.p) do if p.Name == "Muro" or p.Name:match("Techo") then p.Material = on and Enum.Material.Glass or Enum.Material.SmoothPlastic p.Transparency = on and 0.22 or 0 p:SetAttribute("C0", p:GetAttribute("C0") or p.Color) p.Color = on and (p.Name == "Muro" and C3(255, 110, 170) or C3(120, 230, 120)) or p:GetAttribute("C0") end end end end)
E.seg("Max", 9.3, 14.2, function(t) local salto = t > 12.6 and math.abs(sin((t - 12.6) * 6)) or 0 return {p = V(-80, 0, 25), d = t < 12.45 and V(-0.55, 0, -1) or V(-0.3, 0, -1), a = t < 12.45 and suma(P.resp(t), hacia(P.CRUZADOS, P.DUDA, u(t, 11.8, 12.1))) or suma(P.panico(t)), sube = salto * 2.2} end)
E.seg("Leo", 9.3, 14.2, function(t) return {p = V(-88.2, 0, 24.4), d = t < 11.1 and V(0.45, 0, -1) or V(1, 0, -0.55), a = t < 11.1 and suma(P.resp(t), hacia({}, {RightShoulder = vv(150, 0, 30), RightElbow = vv(10)}, ven(t, 9.5, 9.7, 10.8, 11))) or P.risa(t)} end)
-- venganza en la plaza
E.seg("Max", 14.2, 25, function(t) if t < 21.7 then return {p = MX, d = V(0.7, 0, -1), a = suma(P.resp(t), hacia({}, {RightShoulder = vv(155, 0, -8), RightElbow = vv(100)}, ven(t, 14.2, 14.3, 14.7, 15)), hacia({}, P.CRUZADOS, u(t, 15.9, 16.2) * (1 - u(t, 17.1, 17.3))), hacia({}, P.PULGAR, ven(t, 17.4, 17.6, 18.4, 18.7)))} end
	local k = u(t, 21.7, 22.0) return {p = MX:Lerp(V(56, 0, 35.2), k), d = V(0.02, 0, -1), a = suma(P.resp(t), hacia({}, P.SENALA, ven(t, 22.3, 22.5, 23.6, 24)), {Waist = vv(-10 * u(t, 22, 22.4)), Neck = vv(6)})} end)
E.seg("Leo", 14.2, 25, function(t) if t < 20.95 then local d = V(-0.6, 0, -1) local k = u(t, 18.6, 19.7) d = CFrame.Angles(0, rad(-150 * k), 0) * d return {p = LE, d = d, a = t < 16 and P.risa(t) or suma(P.resp(t), hacia({}, P.CRUZADOS, ven(t, 16, 16.2, 17.2, 17.4)), k > 0.1 and {LeftKnee = vv(-8 * math.abs(sin(t * 20))), RightKnee = vv(-8 * math.abs(cos(t * 20)))} or {})} end
	local x = 62.5 - 26 * lin(t, 21.1, 22.3) if t < 21.1 then return {p = LE, d = V(0.5, 0, 1), a = P.panico(t), sube = 1.4 * sin(lin(t, 20.95, 21.1) * math.pi)} end return {p = V(x, 0, 33.2), d = V(-1, 0, 0), a = suma(P.piernas(x * 1.1), P.panico(t))} end)
E.seg("Ex", 19.5, 25, function(t) local r = t > 21.1 and 24 * lin(t, 21.25, 22.6) or 0 return {p = V(60.4 - r, 0, r > 0 and 40.8 or 43.2), d = r > 0 and V(-1, 0, 0) or V(0.1, 0, -1), a = r > 0 and P.correr(r * 0.9) or suma(P.resp(t), P.CRUZADOS)} end)
E.seg("MamaLeo", 19.5, 25, function(t) return {p = V(65.6, 0, 43.4), d = V(-0.25, 0, -1), a = t > 21.1 and suma(P.resp(t), {RightShoulder = vv(150 + 15 * sin(t * 14), 0, 20), RightElbow = vv(30)}) or suma(P.resp(t), P.CRUZADOS)} end)
E.cara("Max", 0, "sorpresa", 1.5, "sospecha", 6.8, "sospecha", 7.0, "preocupado", 7.62, "miedo", 9.3, "sospecha", 11.9, "preocupado", 12.45, "miedo", 14.2, "decidido", 15.9, "feliz", 17.2, "sospecha", 18.5, "feliz", 22, "sospecha")
E.cara("Leo", 0, "sorpresa", 1.0, "feliz", 5.2, "sospecha", 7.6, "feliz", 14.2, "feliz", 16, "sospecha", 17.3, "sospecha", 18.6, "miedo") E.cara("Ex", 0, "decidido") E.cara("MamaLeo", 0, "decidido")
E.plano{t0 = 0, t1 = 1.55, p = V(53.4, 4.6, 39), d = V(0.12, 0.02, -1), dist = 17, fov = 56, mov = "in", shake = 2.4, dutch = 4}
E.plano{t0 = 1.55, t1 = 3.4, p = V(64.6, 4.6, 39), d = V(-0.1, 0.05, -1), dist = 14, fov = 54, mov = "in"}
E.plano{t0 = 3.4, t1 = 5.2, p = V(51.4, 5.0, 39), d = V(-0.05, 0.02, -1), dist = 14, fov = 52, mov = "in", dutch = -4}
E.plano{t0 = 5.2, t1 = 6.85, s = "Leo", d = V(-0.45, 0.04, -1), dist = 6, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 6.85, t1 = 7.95, p = V(55.4, 5.6, 40), d = V(0.1, 0.02, -1), dist = 14, fov = 56, mov = "in", ly = 0.6}
E.plano{t0 = 7.95, t1 = 9.3, s = "Max", d = V(-0.75, 0.1, -1), dist = 13, fov = 56, mov = "in", lx = 2.6, shake = 0.8, temblor = true}
E.plano{t0 = 9.3, t1 = 11.05, p = V(-86, 7, 27), d = V(-0.22, 0.0, -1), dist = 21, fov = 56, mov = "in"}
E.plano{t0 = 11.05, t1 = 12.45, s = "Max", d = V(-0.3, 0.04, -1), dist = 6, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 12.45, t1 = 14.2, p = V(-85, 12, 32), d = V(0.18, 0.04, -1), dist = 31, lejos = true, fov = 56, mov = "in"}
E.plano{t0 = 14.2, t1 = 15.95, s = "Max", d = V(0.4, 0.03, -1), dist = 5.8, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 15.95, t1 = 17.1, s = "Leo", d = V(-0.35, 0.03, -1), dist = 6.4, fov = 48, mov = "in", ly = 0.7, fijo = true}
E.plano{t0 = 17.1, t1 = 18.55, s = "Max", d = V(0.35, 0.02, -1), dist = 5, fov = 46, mov = "snap", ly = 0.8, fijo = true, dutch = 5}
E.plano{t0 = 18.55, t1 = 19.75, p = V(62.5, 5.2, 38.5), d = V(-0.2, 0.0, -1), dist = 6.4, fov = 48, mov = "in", fijo = true}
E.plano{t0 = 19.75, t1 = 20.95, p = V(62.9, 4.9, 42), d = V(-0.05, 0.03, -1), dist = 11.5, fov = 52, mov = "in", shake = 1}
E.plano{t0 = 20.95, t1 = 22.0, p = V(59, 4.2, 38), p2 = V(50, 4.2, 37), d = V(-0.35, 0.12, -1), dist = 17, fov = 56, mov = "in"}
E.plano{t0 = 22.0, t1 = 24.4, p = V(56, 5.4, 35.2), d = V(0.02, 0.02, -1), dist = 6, fov = 48, mov = "in"}
function E.ignora(a, b, t) return typeof(b) ~= "string" and b.Name == "Tronco" end
function E.mini() return V(43.6, 4.6, 27.6), V(50.6, 4.6, 37.6), 50 end E.miniT = 8.55
return E
