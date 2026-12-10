-- Planos de "En este pueblo, cada abrazo te da una vida" (ModuleScript en ReplicatedStorage/ShortAbrazos/Planos)
-- s = foco (actor, "Barra<actor>", "Pies<actor>", "Mano<actor>", Corazon, Pareja, Pelota) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición. mov: in / out / still / snap / whip
local V = Vector3.new
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 100.0
P.planos = {
	-- 0 · EL PUEBLO Y SU REGLA
	{t0 = 0.0, t1 = 1.3, s = "Max", d = V(1, 0.08, 0.28), dist = 4.4, ly = -0.35, fov = 50, mov = "in"},
	{t0 = 1.3, t1 = 2.5, p = W(-0.4, 2.8, 0), cam = W(12, 6.5, -5.5), fov = 58, mov = "out"},
	{t0 = 2.5, t1 = 3.9, s = "BarraMax", d = V(1, 0.15, 0.3), dist = 6.0, fov = 44, mov = "in"},
	{t0 = 3.9, t1 = 5.4, s = "Max", d = V(0.9, 0.0, -0.42), dist = 3.5, ly = -0.2, fov = 48, mov = "still"},
	{t0 = 5.4, t1 = 6.9, s = "BarraMax", d = V(1, 0.1, 0.15), dist = 3.4, fov = 40, mov = "in", dutch = 4},
	-- 6.9 · TODOS TIENEN MUCHOS
	{t0 = 6.9, t1 = 8.2, s = "V3", d = V(0.35, 0.08, 1), dist = 7.0, ly = 0.3, fov = 55, mov = "still"},
	{t0 = 8.2, t1 = 9.4, s = "V1", d = V(1, 0.02, -0.5), dist = 6.0, ly = 0.3, fov = 55, mov = "in"},
	{t0 = 9.4, t1 = 10.7, s = "V4", d = V(0.4, 0.08, -1), dist = 6.4, ly = 0.3, fov = 55, mov = "in"},
	{t0 = 10.7, t1 = 11.9, p = W(-9, 3, 8.5), cam = W(-4, 5, 19), fov = 60, mov = "out"},
	{t0 = 11.9, t1 = 13.0, s = "V2", d = V(-1, 0.05, 0.25), dist = 4.2, ly = -0.4, fov = 52, mov = "in"},
	-- 13 · SE ABRAZAN TODO EL TIEMPO
	{t0 = 13.0, t1 = 14.4, p = W(-9, 3.6, 8.5), cam = W(-8.6, 4.3, 14.2), fov = 55, mov = "in"},
	{t0 = 14.4, t1 = 15.6, p = W(22, 3.6, 0), cam = W(27.4, 4.2, 1.6), fov = 55, mov = "snap"},
	{t0 = 15.6, t1 = 16.8, s = "V4", d = V(1, 0.08, -0.25), dist = 4.0, ly = -0.1, fov = 48, mov = "in"},
	{t0 = 16.8, t1 = 18.7, p = W(-6, 3.6, -6.5), cam = W(-0.2, 4.4, -9.6), fov = 55, mov = "in"},
	-- 18.7 · MAX SOLO
	{t0 = 18.7, t1 = 20.0, s = "Max", d = V(1, 0.05, -0.3), dist = 3.7, ly = -0.2, fov = 48, mov = "in"},
	{t0 = 20.0, t1 = 21.4, p = W(-0.3, 2.4, 0), cam = W(10, 3.8, 3.2), fov = 55, mov = "out"},
	{t0 = 21.4, t1 = 22.9, p = W(-0.3, 1.5, 0), cam = W(4, 16, 7.5), fov = 58, mov = "still"},
	-- 22.9 · EL PUENTE
	{t0 = 22.9, t1 = 24.2, p = W(-4, 2.5, -21), cam = W(3, 4.2, -14.5), fov = 55, mov = "in"},
	{t0 = 24.2, t1 = 25.2, s = "PiesMax", d = V(1, 0.15, 0.25), dist = 3.4, fov = 55, mov = "still"},
	{t0 = 25.2, t1 = 26.1, s = "Max", d = V(1, 0.05, 0.3), dist = 4.4, ly = -0.3, fov = 50, mov = "snap", dutch = 8, shake = true},
	{t0 = 26.1, t1 = 27.3, p = W(-4, 1.6, -13), cam = W(1.5, 1.4, -17.5), fov = 58, mov = "out"},
	-- 27.3 · NO CORRO, NO SALTO, NO JUEGO
	{t0 = 27.3, t1 = 28.6, p = W(14.5, 2.4, -3), cam = W(2.6, 4.2, -1.6), fov = 62, mov = "in"},
	{t0 = 28.6, t1 = 29.8, s = "K2", d = V(0.6, 0.12, -1), dist = 4.2, ly = -0.2, fov = 50, mov = "still"},
	{t0 = 29.8, t1 = 31.4, s = "Max", d = V(1, 0.02, 0.3), dist = 4.0, ly = -0.2, fov = 48, mov = "in"},
	{t0 = 31.4, t1 = 32.6, s = "Max", d = V(1, 0.05, -0.55), dist = 4.0, ly = -0.2, fov = 48, mov = "snap"},
	-- 32.6 · LA NIÑA
	{t0 = 32.6, t1 = 34.0, p = W(5, 2.6, 9.95), cam = W(5.6, 3.0, 3.0), fov = 42, mov = "in"},
	{t0 = 34.0, t1 = 35.8, s = "BarraNina", d = V(0.3, 0.1, -1), dist = 4.6, fov = 45, mov = "in"},
	{t0 = 35.8, t1 = 37.2, s = "Nina", d = V(0.25, -0.05, -1), dist = 3.0, ly = -0.25, fov = 48, mov = "in"},
	{t0 = 37.2, t1 = 38.6, s = "Nina", d = V(-0.6, 0.15, -1), dist = 6.2, ly = -1.0, fov = 55, mov = "still"},
	{t0 = 38.6, t1 = 40.0, s = "Nina", d = V(-0.5, 0.0, -1), dist = 3.6, ly = -0.3, fov = 50, mov = "in"},
	{t0 = 40.0, t1 = 41.6, p = W(8, 3, 11), cam = W(-1, 4, 2.5), fov = 55, mov = "still"},
	{t0 = 41.6, t1 = 43.0, s = "Nina", d = V(0.5, -0.05, -1), dist = 3.4, ly = -0.25, fov = 48, mov = "in", dutch = 5},
	{t0 = 43.0, t1 = 44.3, s = "V2", d = V(-0.6, 0.05, 1), dist = 5.0, ly = 0, fov = 55, mov = "still"},
	-- 44.3 · LA DUDA
	{t0 = 44.3, t1 = 45.8, s = "Max", d = V(0.35, 0.04, 1), dist = 3.7, ly = -0.2, fov = 48, mov = "in"},
	{t0 = 45.8, t1 = 47.0, s = "BarraMax", d = V(0.3, 0.1, 1), dist = 3.2, fov = 40, mov = "in"},
	{t0 = 47.0, t1 = 48.6, p = W(5, 3, 9.95), cam = W(6.8, 4.7, -5.6), fov = 30, mov = "in"},
	{t0 = 48.6, t1 = 49.9, s = "Nina", d = V(0.3, -0.05, -1), dist = 3.2, ly = -0.25, fov = 48, mov = "still"},
	{t0 = 49.9, t1 = 51.3, s = "PiesMax", d = V(1, 0.15, 0.25), dist = 3.6, fov = 55, mov = "still"},
	{t0 = 51.3, t1 = 52.7, s = "Max", d = V(0.6, 0.12, 1), dist = 6.5, ly = -0.5, fov = 55, mov = "out"},
	{t0 = 52.7, t1 = 54.0, p = W(5, 3.1, 9.1), cam = W(14.2, 4.1, 10.3), fov = 50, mov = "in"},
	-- 54 · EL ABRAZO
	{t0 = 54.0, t1 = 55.6, p = W(5, 3.5, 9.1), cam = W(9.2, 4.4, 10.6), fov = 45, mov = "still"},
	{t0 = 55.6, t1 = 57.0, s = "Max", d = V(0.85, 0.04, 0.5), dist = 3.5, ly = -0.15, fov = 46, mov = "in"},
	{t0 = 57.0, t1 = 58.4, s = "Corazon", d = V(-1, -0.2, -0.4), dist = 3.2, fov = 50, mov = "still"},
	{t0 = 58.4, t1 = 59.6, p = W(5, 6.0, 9.1), cam = W(11.4, 6.6, 9.6), fov = 45, mov = "in"},
	{t0 = 59.6, t1 = 61.0, s = "Max", d = V(0.85, 0.04, 0.5), dist = 3.5, ly = -0.15, fov = 48, mov = "in"},
	{t0 = 61.0, t1 = 62.6, p = W(5, 2.8, 9.1), cam = W(11, 6.5, 6), fov = 52, mov = "in"},
	{t0 = 62.6, t1 = 64.4, p = W(5, 3.1, 9.1), cam = W(10.5, 4.6, 4.5), fov = 50, mov = "out"},
	{t0 = 64.4, t1 = 65.8, s = "Max", d = V(0.85, 0.04, 0.5), dist = 2.9, ly = -0.1, fov = 45, mov = "in"},
	-- 65.8 · ELLA LO ABRAZA DE VUELTA
	{t0 = 65.8, t1 = 67.2, s = "Nina", d = V(0.85, 0.04, -0.4), dist = 3.4, ly = -0.1, fov = 48, mov = "in"},
	{t0 = 67.2, t1 = 68.9, p = W(5, 3.2, 9.1), cam = W(10.6, 4.0, 12.2), fov = 50, mov = "still"},
	{t0 = 68.9, t1 = 70.0, s = "BarraMax", d = V(0.85, 0.1, 0.5), dist = 4.2, fov = 45, mov = "snap"},
	{t0 = 70.0, t1 = 71.4, s = "Max", d = V(0.85, 0.04, 0.5), dist = 3.3, ly = -0.15, fov = 48, mov = "in"},
	{t0 = 71.4, t1 = 72.9, p = W(5, 3.2, 9.1), cam = W(11.2, 3.8, 9.1), fov = 50, mov = "in"},
	{t0 = 72.9, t1 = 74.4, s = "Nina", d = V(0.5, 0.06, -0.85), dist = 2.6, ly = -0.1, fov = 48, mov = "still"},
	{t0 = 74.4, t1 = 76.0, s = "Max", d = V(0.45, 0.04, 1), dist = 3.4, ly = -0.15, fov = 48, mov = "still"},
	-- 76 · LA GENTE
	{t0 = 76.0, t1 = 77.3, p = W(5, 1, 9.1), cam = W(5.6, 22, -5.5), fov = 58, mov = "in"},
	{t0 = 77.3, t1 = 78.6, s = "V3", d = V(0.57, 0.06, -0.82), dist = 4.6, ly = -0.1, fov = 50, mov = "snap"},
	{t0 = 78.6, t1 = 80.0, s = "V1", d = V(-1, 0.06, 0.35), dist = 5.2, ly = -0.1, fov = 52, mov = "in"},
	{t0 = 80.0, t1 = 81.6, p = W(5, 3, 9.1), cam = W(5, 7.2, -8.5), fov = 62, mov = "in"},
	{t0 = 81.6, t1 = 83.0, p = W(5, 3.4, 10.2), cam = W(5.6, 5.6, -0.5), fov = 52, mov = "still"},
	{t0 = 83.0, t1 = 84.4, s = "BarraMax", d = V(-0.45, 0.12, -1), dist = 5.0, fov = 45, mov = "in"},
	{t0 = 84.4, t1 = 86.0, s = "BarraMax", d = V(-0.6, 0.15, -1), dist = 3.9, fov = 40, mov = "in"},
	{t0 = 86.0, t1 = 87.8, p = W(5, 2.2, 9.1), cam = W(9.5, 14, 0.5), fov = 55, mov = "out"},
	-- 87.8 · LA BANCA
	{t0 = 87.8, t1 = 89.4, p = W(-0.2, 2.5, 0), cam = W(8.4, 3.9, 1.6), fov = 52, mov = "in"},
	{t0 = 89.4, t1 = 91.0, p = W(-0.2, 3.5, 0), cam = W(4.6, 3.8, 0.8), fov = 48, mov = "still"},
	{t0 = 91.0, t1 = 92.8, s = "Max", d = V(0.6, -0.05, 0.8), dist = 3.0, ly = -0.4, fov = 48, mov = "in"},
	{t0 = 92.8, t1 = 94.2, p = W(-0.2, 2, 0), cam = W(3.2, 14, 6.2), fov = 55, mov = "out"},
	{t0 = 94.2, t1 = 96.0, s = "Max", d = V(1, 0.02, 0.05), dist = 3.7, ly = -0.15, fov = 48, mov = "in"},
	{t0 = 96.0, t1 = 97.6, s = "Max", d = V(1, 0.02, 0.05), dist = 2.6, ly = -0.1, fov = 45, mov = "still"},
	{t0 = 97.6, t1 = 100.0, p = W(-0.2, 2.7, 0), cam = W(9.2, 4.3, 0), fov = 55, mov = "out"},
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
