-- Planos de "When the police ask for Robux" (ModuleScript en ReplicatedStorage/ShortCoima/Planos)
-- s = foco (Max, Chavez, Ramos, Scooter, Rueda, POS, Telefono, Libreta, Auto) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición; o auto = {camL, objL} (cámara pegada al patrullero). mov: in / out / still / snap / whip
local V = Vector3.new
local O = V(-1500, 400, 1500)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 61.8
P.planos = {
	-- LLEGADA (stream)
	{t0 = 0.0, t1 = 1.4, s = "Max", d = V(1, 0.12, -0.45), dist = 6.5, ly = -0.7, fov = 59, mov = "in"},
	{t0 = 1.4, t1 = 2.6, s = "Max", d = V(0.12, 0.12, 1), dist = 12.0, ly = -1.8, fov = 65, mov = "still"},
	{t0 = 2.6, t1 = 3.7, s = "Rueda", d = V(0.55, 0.3, 0.8), dist = 7.5, ly = 0.8, fov = 57, mov = "in"},
	{t0 = 3.7, t1 = 4.9, s = "Max", d = V(1, 0.02, 0.15), dist = 4.3, ly = -0.3, fov = 51, mov = "in"},
	{t0 = 4.9, t1 = 6.2, s = "Chavez", d = V(-1, 0.05, 0.35), dist = 5.2, ly = -0.8, fov = 57, mov = "snap"},
	{t0 = 6.2, t1 = 7.3, p = W(0.6, 2.8, -0.2), cam = W(1.2, 4.0, 13.5), fov = 65, mov = "still"},
	-- EL CONTROL
	{t0 = 7.3, t1 = 8.7, s = "Chavez", d = V(0.75, 0.05, 0.45), dist = 4.2, ly = -0.4, fov = 54, mov = "in"},
	{t0 = 8.7, t1 = 9.6, s = "Max", d = V(0.15, 0, -1), dist = 3.9, ly = -0.2, fov = 51, mov = "still", dutch = 5},
	{t0 = 9.6, t1 = 11.4, s = "Ramos", d = V(-0.95, 0.05, 0.35), dist = 4.6, ly = -0.6, fov = 57, mov = "in"},
	{t0 = 11.4, t1 = 13.3, p = W(0.6, 2.9, -0.6), cam = W(-3.8, 6.2, 9.8), fov = 68, mov = "in"},
	{t0 = 13.3, t1 = 14.6, s = "Max", d = V(0.15, 0.12, -1), dist = 5.0, ly = -1.3, fov = 59, mov = "in"},
	{t0 = 14.6, t1 = 16.2, s = "Chavez", d = V(0.75, 0.12, 0.45), dist = 3.8, ly = -0.9, fov = 54, mov = "in"},
	{t0 = 16.2, t1 = 17.8, p = W(-1.3, 1.9, -1.1), cam = W(-2.7, 2.6, 3.3), fov = 65, mov = "still"},
	{t0 = 17.8, t1 = 19.4, s = "Chavez", d = V(0.75, 0, 0.45), dist = 3.7, ly = -0.3, fov = 49, mov = "in", dutch = 5},
	{t0 = 19.4, t1 = 20.4, s = "Max", d = V(0.15, 0, -1), dist = 3.7, ly = -0.2, fov = 49, mov = "snap"},
	{t0 = 20.4, t1 = 22.0, s = "Scooter", d = V(0.55, 0.3, 1), dist = 5.4, fov = 59, mov = "in"},
	-- LA COIMA
	{t0 = 22.0, t1 = 23.0, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.9, ly = -0.3, fov = 51, mov = "still"},
	{t0 = 23.0, t1 = 24.4, p = W(2.6, 4.3, -1.9), cam = W(-0.4, 4.9, 3.9), fov = 59, mov = "in"},
	{t0 = 24.4, t1 = 25.6, p = W(1.7, 3.0, -1.2), cam = W(2.6, 5.2, 3.0), fov = 57, mov = "snap"},
	{t0 = 25.6, t1 = 26.8, s = "Ramos", d = V(-0.95, 0.05, 0.35), dist = 4.0, ly = -0.6, fov = 54, mov = "in"},
	{t0 = 26.8, t1 = 28.6, p = W(0.2, 4.4, 1.1), cam = W(5.2, 5.6, -1.0), fov = 54, mov = "in"},
	{t0 = 28.6, t1 = 30.5, s = "Max", d = V(0.15, 0, -1), dist = 4.1, ly = -0.3, fov = 51, mov = "in"},
	{t0 = 30.5, t1 = 31.9, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.7, ly = -0.2, fov = 49, mov = "in"},
	{t0 = 31.9, t1 = 33.4, s = "Max", d = V(0.35, 0.05, -1), dist = 4.0, ly = -0.6, fov = 54, mov = "in"},
	{t0 = 33.4, t1 = 34.8, s = "Ramos", d = V(-0.95, 0.05, 0.35), dist = 4.6, ly = -0.6, fov = 57, mov = "in"},
	{t0 = 34.8, t1 = 36.5, s = "Max", d = V(0.3, 0.05, -1), dist = 4.0, ly = -0.1, fov = 51, mov = "in"},
	-- LA CÁMARA
	{t0 = 36.5, t1 = 37.6, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.7, ly = -0.2, fov = 49, mov = "snap"},
	{t0 = 37.6, t1 = 38.9, p = W(1.8, 3.6, -0.9), cam = W(5.4, 4.4, 5.0), fov = 62, mov = "still"},
	{t0 = 38.9, t1 = 40.4, s = "Max", d = V(0.15, 0, -1), dist = 4.2, ly = -0.3, fov = 51, mov = "in"},
	{t0 = 40.4, t1 = 41.9, p = W(0.5, 3.0, -0.4), cam = W(-6.2, 5.0, 8.4), fov = 62, mov = "in"},
	{t0 = 41.9, t1 = 44.2, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 4.3, ly = -0.3, fov = 51, mov = "in"},
	-- LA DONACIÓN
	{t0 = 44.2, t1 = 45.7, s = "Max", d = V(0.15, -0.05, -1), dist = 3.7, ly = -0.2, fov = 51, mov = "snap"},
	{t0 = 45.7, t1 = 47.3, s = "Chavez", d = V(0.75, 0, 0.45), dist = 3.7, ly = -0.2, fov = 49, mov = "in"},
	{t0 = 47.3, t1 = 48.3, s = "Ramos", d = V(-0.95, 0, 0.35), dist = 3.7, ly = -0.2, fov = 49, mov = "snap"},
	{t0 = 48.3, t1 = 49.6, p = W(0.5, 3.9, -3.1), cam = W(4.5, 4.6, 1.8), fov = 62, mov = "in", dutch = 6},
	{t0 = 49.6, t1 = 50.0, p = W(0.5, 0.5, -2.6), cam = W(4.6, 1.5, 1.0), fov = 70, mov = "still", shake = true},
	{t0 = 50.0, t1 = 51.0, s = "Max", d = V(0.3, 0, -1), dist = 3.7, ly = -0.2, fov = 51, mov = "still"},
	{t0 = 51.0, t1 = 52.7, p = W(6, 2.6, 3.4), cam = W(-5.5, 4.2, 9.5), fov = 70, mov = "still"},
	{t0 = 52.7, t1 = 55.3, s = "Max", d = V(0.15, 0.05, -1), dist = 4.1, ly = -0.3, fov = 51, mov = "in"},
	-- EL PATRULLERO
	{t0 = 55.3, t1 = 57.8, s = "Auto", d = V(1, 0.22, 0.6), dist = 13.0, fov = 57, mov = "in"},
	{t0 = 57.8, t1 = 61.8, auto = {V(1.35, 4.25, 1.05), V(-0.5, 4.15, -1.2)}, fov = 70, mov = "in"},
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
	if sp.auto then
		local car = E.autoCF(t)
		local objetivo = car * sp.auto[2]
		local cam = car * sp.auto[1]
		return objetivo + (cam - objetivo) * k, objetivo, fov, sp, lt
	end
	local base
	if sp.s then
		local f = E.focos[sp.s]
		base = f and f()
		if not base or base.Y < O.Y - 50 then base = ultimo[sp.n] or sp.p or W(0, 3, 0) end
	else base = sp.p end
	ultimo[sp.n] = base
	local objetivo = base + V(0, sp.ly or 0, 0)
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	return pos, objetivo, fov, sp, lt
end
return P
