-- Planos de "Cada vez que alguien te olvida, pierdes un color" (ModuleScript en ReplicatedStorage/ShortCOL/Planos)
local V = Vector3.new
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 34.5
P.planos = {
	-- CADA VEZ QUE ALGUIEN TE OLVIDA... PIERDES UN COLOR (gancho: Max casi gris)
	{t0 = 0.0, t1 = 1.7, s = "Max", d = V(0.15, 0.05, 1), dist = 4.8, ly = 0.3, fov = 48, mov = "in"},
	{t0 = 1.7, t1 = 3.4, s = "Max", d = V(0.3, 0.25, 1), dist = 8.5, ly = 0.6, fov = 52, mov = "out"},
	-- HOLA, BETO!  PERDON... TE CONOZCO?
	{t0 = 3.4, t1 = 5.0, s = "Max", d = V(0.45, 0.05, 1), dist = 5.6, ly = 0.6, fov = 50, mov = "in"},
	{t0 = 5.0, t1 = 6.6, s = "V3", d = V(-0.6, 0.1, 0.8), dist = 5.0, ly = 0.4, fov = 48, mov = "in"},
	{t0 = 6.6, t1 = 7.4, s = "Max", d = V(0.15, 0.05, 1), dist = 4.8, ly = 0.4, fov = 48, mov = "still"},
	-- MAX? NO ME SUENA
	{t0 = 7.4, t1 = 8.7, s = "V2", d = V(-1, 0.1, 0.2), dist = 5.0, ly = 0.4, fov = 48, mov = "in"},
	{t0 = 8.7, t1 = 9.4, s = "Max", d = V(0.15, 0.05, 1), dist = 4.6, ly = 0.4, fov = 48, mov = "still"},
	-- UNO POR UNO... TODOS ME FUERON OLVIDANDO
	{t0 = 9.4, t1 = 11.6, s = "Max", d = V(0.4, 0.7, 1), dist = 11, ly = 0.5, fov = 52, mov = "out"},
	-- MAX! POR QUE ESTAS TAN GRIS?
	{t0 = 11.6, t1 = 12.4, s = "Pareja", d = V(0.45, 0.3, 1), dist = 9.0, ly = 1.0, fov = 52, mov = "still"},
	{t0 = 12.4, t1 = 14.4, s = "Leo", d = V(1, 0.12, 0.15), dist = 5.0, ly = 0.5, fov = 48, mov = "in"},
	-- LEO ERA EL UNICO QUE TODAVIA DECIA MI NOMBRE
	{t0 = 14.4, t1 = 17.6, s = "Pareja", d = V(0.45, 0.25, 1), dist = 8.0, ly = 1.0, fov = 52, mov = "in"},
	-- EH... COMO TE LLAMABAS?
	{t0 = 17.6, t1 = 19.8, s = "Leo", d = V(1, 0.12, 0.15), dist = 4.8, ly = 0.5, fov = 48, mov = "in"},
	{t0 = 19.8, t1 = 21.0, s = "Max", d = V(0.15, 0.05, 1), dist = 4.6, ly = 0.3, fov = 46, mov = "in", dutch = 5},
	-- TU ME REGALASTE ESTA BUFANDA
	{t0 = 21.0, t1 = 23.6, s = "Max", d = V(0.15, 0.05, 1), dist = 4.4, ly = -0.2, fov = 46, mov = "in"},
	-- ...LA BUFANDA MORADA. MAX!
	{t0 = 23.6, t1 = 25.6, s = "Leo", d = V(1, 0.12, 0.15), dist = 4.8, ly = 0.5, fov = 48, mov = "in"},
	{t0 = 25.6, t1 = 26.6, s = "Max", d = V(0.15, 0.05, 1), dist = 6.0, ly = 0.6, fov = 50, mov = "out", shake = true},
	-- GRACIAS POR ACORDARTE
	{t0 = 26.6, t1 = 28.6, s = "Max", d = V(0.15, 0.05, 1), dist = 4.8, ly = 0.4, fov = 48, mov = "in"},
	-- PREGUNTA + SUSCRIBETE
	{t0 = 28.6, t1 = 31.6, s = "Max", d = V(0.2, 0.1, 1), dist = 6.2, ly = 0.6, fov = 50, mov = "in"},
	{t0 = 31.6, t1 = 34.5, s = "Pareja", d = V(0.25, 0.45, 1), dist = 10.5, ly = 1.0, fov = 52, mov = "out"},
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
