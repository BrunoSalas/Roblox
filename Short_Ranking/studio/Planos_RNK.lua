-- Planos de "El ranking de amigos" (ModuleScript en ReplicatedStorage/ShortRNK/Planos)
local V = Vector3.new
local P = {}
P.total = 50.0
P.planos = {
	-- 1-4 LA REGLA: EL NÚMERO SOBRE LA CABEZA
	{t0 = 0.0, t1 = 1.0, p = V(-67.5, 4.6, 22.6), d = V(0.35, 0.14, -1), dist = 15, ly = 0, fov = 52, mov = "in"},
	{t0 = 1.0, t1 = 2.2, s = "Placa_Vecino3", d = V(-1, 0.1, -0.55), dist = 5.2, ly = -0.6, fov = 46, mov = "in"},
	{t0 = 2.2, t1 = 3.5, s = "Max", d = V(0.2, 0.05, -1), dist = 5.6, ly = 0.9, fov = 48, mov = "in"},
	{t0 = 3.5, t1 = 5.5, s = "Abrazo", d = V(0.1, 0.12, -1), dist = 7.6, ly = 0.7, fov = 50, mov = "in"},
	-- 5-6 EL HELADERO
	{t0 = 5.5, t1 = 6.8, s = "Kiosco", d = V(0.75, 0.3, -1), dist = 14, ly = 0, fov = 50, mov = "in"},
	{t0 = 6.8, t1 = 8.5, s = "Heladero", d = V(0.6, 0.08, -1), dist = 5.6, ly = 0.9, fov = 48, mov = "in"},
	-- 7-8 LA PROFE
	{t0 = 8.5, t1 = 10.0, s = "Aula", cam = V(-123.5, 9.3, -79.0), ly = 0, fov = 54, mov = "in"},
	{t0 = 10.0, t1 = 11.5, s = "Profesora", d = V(0.25, 0.08, 1), dist = 5.6, ly = 0.9, fov = 48, mov = "in", dutch = 4},
	-- 9-12 MAX Y LEO
	{t0 = 11.5, t1 = 13.1, s = "Pareja", d = V(0.08, 0.1, -1), dist = 10.5, ly = 0.4, fov = 50, mov = "in"},
	{t0 = 13.1, t1 = 15.2, s = "Leo", d = V(-0.2, 0.05, -1), dist = 5.0, ly = 0.7, fov = 48, mov = "in"},
	{t0 = 15.2, t1 = 17.1, s = "Max", d = V(0.15, 0.05, -1), dist = 4.6, ly = 0.7, fov = 48, mov = "snap"},
	{t0 = 17.1, t1 = 18.6, s = "Max", d = V(-0.35, 0.15, -1), dist = 4.4, ly = 0.9, fov = 48, mov = "in", dutch = 5},
	-- 13-19 TREINTA SEGUNDOS PARA SUBIR
	{t0 = 18.6, t1 = 20.4, s = "Calle", d = V(0.05, 0.42, -1), dist = 23, ly = -1, fov = 52, mov = "out"},
	{t0 = 20.4, t1 = 21.25, s = "Max", d = V(1, 0.15, -0.3), dist = 7.5, ly = 0, fov = 50, mov = "in"},
	{t0 = 21.25, t1 = 22.1, s = "Vecino1", d = V(-0.2, 0.12, -1), dist = 6.8, ly = 0, fov = 50, mov = "snap"},
	{t0 = 22.1, t1 = 23.1, s = "Cruce", d = V(0.15, 0.22, -1), dist = 9.5, ly = -0.5, fov = 50, mov = "in"},
	{t0 = 23.1, t1 = 24.1, s = "Vecino6", d = V(-0.45, 0.12, -1), dist = 7.5, ly = 0, fov = 50, mov = "whip"},
	{t0 = 24.1, t1 = 25.4, s = "MaxPoli", d = V(0.0, 0.18, 1), dist = 9.0, ly = 0.3, fov = 50, mov = "in"},
	{t0 = 25.4, t1 = 26.7, s = "Max", d = V(-0.35, 0.12, 1), dist = 4.4, ly = 0.6, fov = 48, mov = "in", dutch = -4},
	-- 20-25 EL LAGO
	{t0 = 26.7, t1 = 28.3, s = "Banca", d = V(0.25, 0.12, -1), dist = 8.0, ly = 0, fov = 50, mov = "in"},
	{t0 = 28.3, t1 = 30.0, s = "Heladero", d = V(1, 0.08, -0.55), dist = 7.0, ly = 0.6, fov = 50, mov = "in"},
	{t0 = 30.0, t1 = 31.2, s = "Heladero", d = V(0.9, 0.25, -0.5), dist = 7.0, ly = -2.2, fov = 48, mov = "in"},
	{t0 = 31.2, t1 = 32.4, s = "Caida", d = V(0.3, 0.45, -1), dist = 10.5, ly = 0, fov = 52, mov = "snap", shake = true},
	{t0 = 32.4, t1 = 33.6, s = "Multitud", d = V(-0.55, 0.18, -1), dist = 13.5, ly = 0, fov = 52, mov = "in"},
	{t0 = 33.6, t1 = 35.2, s = "Multitud", cam = V(112.0, 2.4, -105.5), ly = 1.2, fov = 48, mov = "in", dutch = 5},
	-- 26-28 EL RESCATE
	{t0 = 35.2, t1 = 36.4, s = "Pareja", d = V(0.6, 0.2, -1), dist = 10, ly = 0, fov = 52, mov = "whip"},
	{t0 = 36.4, t1 = 38.7, s = "Rescate", d = V(1, 0.4, -0.6), dist = 9.0, ly = 0, fov = 52, mov = "in"},
	{t0 = 38.7, t1 = 40.9, s = "Placa_Heladero", d = V(0.15, 0.02, -1), dist = 5.4, ly = -0.9, fov = 48, mov = "in"},
	-- 29-32 EL CIERRE
	{t0 = 40.9, t1 = 43.7, s = "Trio", d = V(0.1, 0.12, -1), dist = 12.5, ly = 0, fov = 50, mov = "in"},
	{t0 = 43.7, t1 = 45.4, s = "Leo", d = V(-0.2, 0.05, -1), dist = 4.6, ly = 0.7, fov = 48, mov = "snap"},
	{t0 = 45.4, t1 = 47.8, s = "Max", d = V(-1, 0.12, -0.35), dist = 5.8, ly = 0.6, fov = 48, mov = "in"},
	{t0 = 47.8, t1 = 50.0, s = "Lago", d = V(0.05, 0.6, -1), dist = 26, ly = 0, fov = 52, mov = "out"},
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
		if not base or base.Y < -50 then base = ultimo[sp.n] or sp.p or V(0, 5, 0) end
	else base = sp.p end
	-- planos que siguen a alguien que camina: el objetivo se fija al inicio (sin temblor)
	ultimo[sp.n] = base
	local objetivo = base + V(0, sp.ly or 0, 0)
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	return pos, objetivo, fov, sp, lt
end
return P
