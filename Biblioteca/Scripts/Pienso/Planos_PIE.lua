-- Planos de "Aqui tu nombre dice lo que de verdad piensas" (ModuleScript en ReplicatedStorage/ShortPIE/Planos)
local V = Vector3.new
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 23.5
P.planos = {
	-- ME ENCANTA! -> "Leo (lo odia)"
	{t0 = 0.0, t1 = 2.1, s = "Leo", d = V(1, 0.12, 0.15), dist = 7.0, ly = 1.0, fov = 50, mov = "in"},
	-- LO TEJI YO MISMA! -> "Lula (lo compro)"
	{t0 = 2.1, t1 = 4.4, s = "V2", d = V(-0.6, 0.1, 0.8), dist = 7.0, ly = 1.0, fov = 50, mov = "in"},
	-- BUEN SOMBRERO, MAX -> "Beto (lo quiere robar)"
	{t0 = 4.4, t1 = 6.0, s = "V3", d = V(-0.6, 0.1, 0.8), dist = 7.0, ly = 1.0, fov = 50, mov = "in"},
	{t0 = 6.0, t1 = 7.8, s = "Max", d = V(0.15, 0.05, 1), dist = 5.6, ly = 0.7, fov = 50, mov = "in"},
	-- MAX... SOMOS MEJORES AMIGOS?
	{t0 = 7.8, t1 = 10.2, s = "Leo", d = V(1, 0.12, 0.15), dist = 5.4, ly = 0.6, fov = 48, mov = "in"},
	-- OBVIO! -> "Max (si, obvio)" en verde
	{t0 = 10.2, t1 = 12.8, s = "Max", d = V(0.15, 0.18, 1), dist = 7.4, ly = 1.2, fov = 50, mov = "in"},
	-- Y TE VAS A PONER MI SOMBRERO?
	{t0 = 12.8, t1 = 15.0, s = "V2", d = V(-0.6, 0.1, 0.8), dist = 6.0, ly = 0.7, fov = 48, mov = "in"},
	-- CLARO! ME ENCANTA! -> "Leo (lo odia MUCHO)"
	{t0 = 15.0, t1 = 18.0, s = "Leo", d = V(1, 0.12, 0.15), dist = 7.6, ly = 1.3, fov = 50, mov = "in"},
	-- PREGUNTA + SUSCRIBETE
	{t0 = 18.0, t1 = 20.6, s = "Max", d = V(0.2, 0.1, 1), dist = 6.4, ly = 0.8, fov = 50, mov = "in"},
	{t0 = 20.6, t1 = 23.5, s = "Pareja", d = V(0.45, 0.4, 1), dist = 10.5, ly = 1.2, fov = 52, mov = "out"},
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
