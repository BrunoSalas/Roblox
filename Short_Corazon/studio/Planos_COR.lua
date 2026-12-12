-- Planos de "Leo me dio su unico corazon" (ModuleScript en ReplicatedStorage/ShortCOR/Planos)
local V = Vector3.new
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 44.5
P.planos = {
	-- LEO SE ESTA APAGANDO... Y NADIE ME DICE POR QUE
	{t0 = 0.0, t1 = 1.6, s = "Leo", d = V(1, 0.12, 0.15), dist = 5.5, ly = 0.7, fov = 50, mov = "in"},
	{t0 = 1.6, t1 = 3.2, s = "Max", d = V(0.15, 0.05, 1), dist = 5.2, ly = 0.6, fov = 50, mov = "in"},
	-- AQUI TODOS NACEN CON UN SOLO CORAZON...
	{t0 = 3.2, t1 = 5.0, p = W(9, 3.6, 1), cam = W(1, 8, -12), fov = 58, mov = "in"},
	{t0 = 5.0, t1 = 6.4, s = "V3", d = V(1, 0.05, 0.6), dist = 6.5, ly = 0.8, fov = 52, mov = "in"},
	{t0 = 6.4, t1 = 8.0, s = "Pareja", d = V(0.25, 0.4, 1), dist = 9.5, ly = 0.8, fov = 52, mov = "out"},
	-- POR QUE LEO NO TIENE CORAZON?  ...PREGUNTALE A EL
	{t0 = 8.0, t1 = 10.4, s = "Max", d = V(0.15, 0.05, 1), dist = 5.0, ly = 0.4, fov = 50, mov = "in"},
	{t0 = 10.4, t1 = 12.0, s = "V2", d = V(0.4, 0.1, -1), dist = 5.2, ly = 0.6, fov = 50, mov = "in"},
	-- ESTOY BIEN, MAX. SOLO ESTOY CANSADO
	{t0 = 12.0, t1 = 14.8, s = "Leo", d = V(1, 0.12, 0.15), dist = 5.0, ly = 0.6, fov = 48, mov = "in"},
	-- ENTONCES LO RECORDE
	{t0 = 14.8, t1 = 17.0, s = "Max", d = V(0.15, 0.05, 1), dist = 4.6, ly = 0.3, fov = 46, mov = "in", dutch = 4},
	-- RECUERDO: TOMA EL MIO
	{t0 = 17.0, t1 = 19.0, s = "Max", d = V(0.3, 0.15, 1), dist = 6.0, ly = 0.8, fov = 50, mov = "still", dutch = -5},
	{t0 = 19.0, t1 = 21.0, s = "Leo", d = V(1, 0.12, 0.15), dist = 5.0, ly = 0.6, fov = 48, mov = "in"},
	{t0 = 21.0, t1 = 22.4, s = "Pareja", d = V(0.45, 0.3, 1), dist = 8.5, ly = 1.0, fov = 52, mov = "still"},
	{t0 = 22.4, t1 = 23.6, s = "Max", d = V(0.15, 0.05, 1), dist = 5.0, ly = 0.7, fov = 50, mov = "in"},
	-- ME LO DISTE A MI...  PORQUE ME LO HABRIAS DEVUELTO
	{t0 = 23.6, t1 = 26.8, s = "Max", d = V(0.15, 0.05, 1), dist = 4.8, ly = 0.4, fov = 48, mov = "in"},
	{t0 = 26.8, t1 = 29.0, s = "Leo", d = V(1, 0.12, 0.15), dist = 4.8, ly = 0.6, fov = 48, mov = "still"},
	-- TOMALO! (rebota)
	{t0 = 29.0, t1 = 31.4, s = "Pareja", d = V(0.45, 0.3, 1), dist = 8.5, ly = 1.0, fov = 52, mov = "still"},
	-- PERO UN CORAZON SOLO SE REGALA UNA VEZ
	{t0 = 31.4, t1 = 34.4, s = "Max", d = V(0.15, 0.05, 1), dist = 5.5, ly = 0.4, fov = 50, mov = "out"},
	-- ENTONCES LO COMPARTIMOS
	{t0 = 34.4, t1 = 36.0, s = "Max", d = V(0.15, 0.05, 1), dist = 4.8, ly = 0.4, fov = 48, mov = "in"},
	{t0 = 36.0, t1 = 38.4, s = "Pareja", d = V(0.45, 0.25, 1), dist = 8.0, ly = 1.2, fov = 52, mov = "in"},
	-- PREGUNTA + SUSCRIBETE
	{t0 = 38.4, t1 = 41.8, s = "Max", d = V(0.2, 0.1, 1), dist = 6.5, ly = 0.6, fov = 50, mov = "in"},
	{t0 = 41.8, t1 = 44.5, s = "Pareja", d = V(0.25, 0.45, 1), dist = 10.5, ly = 1.0, fov = 52, mov = "out"},
}
for i, x in ipairs(P.planos) do x.n = i end

local ultimo = {}
function P.camara(t, E, sp)
	if not sp then sp = P.planos[1] for _, x in ipairs(P.planos) do if t >= x.t0 then sp = x end end end
	local lt = t - sp.t0
	local du = sp.t1 - sp.t0
	local uu = math.clamp(lt / du, 0, 1)
	local e = uu * uu * (3 - 2 * uu)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then if lt < 0.25 then k = 1.45 - 0.45 * (lt / 0.25) else k = 1 - 0.05 * (lt - 0.25) / math.max(du - 0.25, 0.1) end end
	local fov = sp.fov or 50
	local base
	if sp.s then
		local f = E.focos[sp.s]
		base = f and f()
		if not base or base.Y < O.Y - 50 then base = ultimo[sp.n] or sp.p or W(9, 3, 0) end
	else base = sp.p end
	ultimo[sp.n] = base
	local objetivo = base + V(0, sp.ly or 0, 0)
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	return pos, objetivo, fov, sp, lt
end
return P
