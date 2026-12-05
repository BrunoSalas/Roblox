-- Planos de "Detective Max" (ModuleScript en ReplicatedStorage/ShortDetective/Planos)
-- s = foco (Max, Leo, Nico, Caja, Lampara, ManoD, Lupa, Mancha, Porcion) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición. mov: in / out / still / snap / grua (cam -> cam2, p -> p2) / orbita (orb = {radio, alto, ang0, ang1})
local V = Vector3.new
local O = V(600, 300, -500)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 49.0
P.planos = {
	-- EL CRIMEN
	{t0 = 0.0, t1 = 1.1, s = "Caja", d = V(-0.45, 0.85, -0.6), dist = 3.0, fov = 44, mov = "snap", shake = true},
	{t0 = 1.1, t1 = 2.3, p = W(6.4, 3.6, 1.3), cam = W(0.0, 4.4, -4.8), fov = 46, mov = "in"},
	{t0 = 2.3, t1 = 4.6, p = W(-5, 4.3, -9.0), cam = W(-3.7, 1.7, -3.4), fov = 42, mov = "in"},
	{t0 = 4.6, t1 = 5.1, s = "ManoD", d = V(0.2, 0.15, 1), dist = 2.6, fov = 40, mov = "still"},
	-- MONTAJE NOIR
	{t0 = 5.1, t1 = 6.0, p = W(-10.3, 4.6, 2.6), cam = W(-6.5, 4.6, 6.8), fov = 50, mov = "in"},
	{t0 = 6.0, t1 = 6.9, s = "Lampara", d = V(0.45, 0.1, 0.9), dist = 2.2, fov = 46, mov = "in"},
	{t0 = 6.9, t1 = 8.6, p = W(0, 3.4, 5.4), cam = W(0.9, 4.0, -0.6), fov = 46, mov = "in"},
	-- INTERROGATORIO A NICO
	{t0 = 8.6, t1 = 9.4, p = W(-2.1, 3.4, 5.2), cam = W(2.6, 4.4, -3.6), fov = 40, mov = "still"},
	{t0 = 9.4, t1 = 11.6, s = "Max", d = V(0.3, -0.08, 1), dist = 4.8, ly = -0.45, fov = 40, mov = "in"},
	{t0 = 11.6, t1 = 13.3, s = "Nico", d = V(0.22, 0.04, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "still"},
	{t0 = 13.3, t1 = 14.6, p = W(-0.6, 3.6, 0.2), cam = W(-6.0, 3.1, -3.4), fov = 46, mov = "in", dutch = 6},
	{t0 = 14.6, t1 = 16.4, s = "Max", d = V(-0.25, -0.12, 1), dist = 4.2, ly = -0.35, fov = 40, mov = "in", dutch = 5},
	{t0 = 16.4, t1 = 17.5, s = "Nico", d = V(0.3, 0.0, -1), dist = 3.2, ly = -0.15, fov = 38, mov = "still"},
	-- LOS ZAPATOS DE LEO
	{t0 = 17.5, t1 = 18.6, p = W(3.7, 2.6, 4.9), cam = W(7.9, 3.9, 1.0), fov = 46, mov = "in"},
	{t0 = 18.6, t1 = 21.2, s = "Lupa", d = V(0.25, 1, -0.55), dist = 2.2, fov = 40, mov = "in"},
	{t0 = 21.2, t1 = 22.2, s = "Leo", d = V(0.12, 0.08, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "in", shake = true},
	{t0 = 22.2, t1 = 24.6, s = "Max", d = V(-1, -0.1, -0.8), dist = 4.2, ly = -0.25, fov = 40, mov = "in"},
	-- LA PISTA
	{t0 = 24.6, t1 = 25.3, s = "Mancha", d = V(-0.6, 0.75, -0.3), dist = 1.7, fov = 34, mov = "in"},
	{t0 = 25.3, t1 = 26.8, s = "Nico", d = V(0.4, 0.05, -1), dist = 4.3, ly = 0.1, fov = 42, mov = "still"},
	{t0 = 26.8, t1 = 28.4, p = W(4.8, 3.1, 5.0), cam = W(2.4, 3.7, 2.4), fov = 44, mov = "in"},
	-- LA DEDUCCIÓN
	{t0 = 28.4, t1 = 31.0, s = "Max", mov = "orbita", orb = {5.0, 0.4, -70, -125}, ly = -0.6, fov = 44},
	{t0 = 31.0, t1 = 33.4, s = "Max", d = V(-1, 0.02, -0.55), dist = 5.0, ly = -0.35, fov = 40, mov = "in"},
	{t0 = 33.4, t1 = 34.5, s = "Max", d = V(0.12, -0.02, -1), dist = 4.6, ly = -0.35, fov = 38, mov = "in"},
	{t0 = 34.5, t1 = 34.95, p = W(0.4, 3.6, -2.6), cam = W(-2.6, 3.4, -6.0), fov = 46, mov = "snap", shake = true},
	-- EL GIRO
	{t0 = 34.95, t1 = 36.6, p = W(0.35, 3.3, -2.8), cam = W(0.7, 2.8, 0.7), fov = 52, mov = "in"},
	{t0 = 36.6, t1 = 37.6, p = W(0.3, 3.4, 1.4), cam = W(-6.4, 6.4, -4.3), fov = 50, mov = "still"},
	{t0 = 37.6, t1 = 38.6, s = "Max", d = V(0.15, -0.45, 1), dist = 2.4, ly = -0.4, fov = 34, mov = "still"},
	{t0 = 38.6, t1 = 40.8, s = "Max", d = V(0.55, 0.08, 1), dist = 4.2, ly = -0.7, fov = 42, mov = "in"},
	{t0 = 40.8, t1 = 42.4, s = "Max", d = V(-0.55, 0.0, 1), dist = 3.8, ly = -0.2, fov = 38, mov = "still"},
	{t0 = 42.4, t1 = 44.0, p = W(0, 2.8, 5.4), cam = W(0, 3.5, -0.4), fov = 52, mov = "in"},
	-- CIERRE
	{t0 = 44.0, t1 = 46.5, p = W(0.3, 3.4, 0.0), cam = W(-5.5, 6.0, 7.4), p2 = W(0.3, 3.0, 0.4), cam2 = W(-7.6, 8.4, 9.2), fov = 46, fov2 = 52, mov = "grua"},
	{t0 = 46.5, t1 = 49.0, p = W(0.3, 3.0, 0.4), cam = W(-7.6, 8.4, 9.2), fov = 52, mov = "still"},
}
for i, x in ipairs(P.planos) do x.n = i end

-- cámara del plano en el tiempo t (la usan el rodaje y la revisión)
local ultimo = {}
function P.camara(t, E, sp)
	if not sp then sp = P.planos[1] for _, x in ipairs(P.planos) do if t >= x.t0 then sp = x end end end
	local base
	if sp.s then
		local f = E.focos[sp.s]
		base = f and f()
		if not base or base.Y < O.Y - 50 then base = ultimo[sp.n] or sp.p or W(0, 3, 1) end
	else base = sp.p end
	ultimo[sp.n] = base
	local lt = t - sp.t0
	local du = sp.t1 - sp.t0
	local u = math.clamp(lt / du, 0, 1)
	local e = u * u * (3 - 2 * u)
	local objetivo = base + V(0, sp.ly or 0, 0)
	local k = 1
	if sp.mov == "in" then k = 1 - 0.12 * e
	elseif sp.mov == "out" then k = 1 + 0.12 * e
	elseif sp.mov == "snap" then if lt < 0.25 then k = 1.45 - 0.45 * (lt / 0.25) else k = 1 - 0.05 * (lt - 0.25) / math.max(du - 0.25, 0.1) end end
	local pos
	local fov = sp.fov or 50
	if sp.mov == "grua" then
		objetivo = sp.p:Lerp(sp.p2, e) pos = sp.cam:Lerp(sp.cam2, e)
		fov = fov + ((sp.fov2 or fov) - fov) * e
	elseif sp.mov == "orbita" then
		local o = sp.orb local a = math.rad(o[3] + (o[4] - o[3]) * e)
		pos = objetivo + V(math.cos(a) * o[1], o[2], math.sin(a) * o[1])
	elseif sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	return pos, objetivo, fov, sp, lt
end
return P
