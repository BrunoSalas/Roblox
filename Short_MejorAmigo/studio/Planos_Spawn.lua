-- Planos de "Todos aparecen con su mejor amigo" (ModuleScript en ReplicatedStorage/ShortSpawn/Planos)
-- s = foco (actor, "Pies<actor>", "Mano<actor>", Pad, Cartel, Pareja, Vasos) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición. mov: in / out / still / snap / whip
local V = Vector3.new
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 53.0
P.planos = {
	-- 0 · TODOS APARECEN DE A DOS
	{t0 = 0.0, t1 = 0.9, p = W(9, 2.6, 0), cam = W(16.5, 4.6, -5.5), fov = 52, mov = "in"},
	{t0 = 0.9, t1 = 1.8, s = "V1", d = V(1, 0.05, -0.35), dist = 7.4, ly = -1.00, fov = 50, mov = "in"},
	{t0 = 1.8, t1 = 2.5, s = "V2", d = V(1, 0.05, 0.3), dist = 7.0, ly = -0.90, fov = 50, mov = "snap"},
	{t0 = 2.5, t1 = 3.5, p = W(9, 2.4, 0), cam = W(18.5, 8.5, 6.5), fov = 55, mov = "out"},
	{t0 = 3.5, t1 = 4.3, s = "V4", d = V(1, 0.05, 0.4), dist = 8.0, ly = -0.90, fov = 50, mov = "in"},
	-- 4.3 · YO APARECÍ SOLO
	{t0 = 4.3, t1 = 5.2, p = W(9, 2.7, 0), cam = W(15.0, 3.4, 0), fov = 50, mov = "in"},
	{t0 = 5.2, t1 = 6.3, s = "Max", d = V(1, 0.04, 0), dist = 5.8, ly = -0.70, fov = 48, mov = "in"},
	{t0 = 6.3, t1 = 7.6, p = W(9, 0.5, -3), cam = W(13, 17, -1.5), fov = 55, mov = "still"},
	-- 7.6 · TU AMIGO YA ESTÁ A TU LADO
	{t0 = 7.6, t1 = 8.8, p = W(9, 2.6, 0), cam = W(16, 4.2, 2.6), fov = 52, mov = "in"},
	{t0 = 8.8, t1 = 9.7, s = "Max", d = V(1, 0.05, 0.5), dist = 5.4, ly = -0.70, fov = 48, mov = "in"},
	{t0 = 9.7, t1 = 10.8, p = W(9, 2.8, -3), cam = W(20, 4.2, -4), fov = 55, mov = "out"},
	-- 10.8 · YO ESPERÉ (el tiempo pasa)
	{t0 = 10.8, t1 = 12.4, p = W(9, 2.4, -4), cam = W(17, 7.2, -14), fov = 55, mov = "still"},
	{t0 = 12.4, t1 = 14.2, s = "Max", d = V(0.6, 0.05, 1), dist = 6.4, ly = -0.80, fov = 48, mov = "in", dutch = 4},
	-- 14.2 · SPAWN DAY CON DOS VASOS
	{t0 = 14.2, t1 = 15.4, s = "Vasos", d = V(1, 0.15, 0.2), dist = 5.1, fov = 50, mov = "still"},
	{t0 = 15.4, t1 = 16.6, p = W(9, 4.2, 4.8), cam = W(10.2, 3.2, -2.6), fov = 52, mov = "in"},
	{t0 = 16.6, t1 = 17.8, s = "Max", d = V(0.3, 0.05, 1), dist = 9.0, ly = -1.20, fov = 52, mov = "in"},
	{t0 = 17.8, t1 = 18.4, s = "Vasos", d = V(0.25, 0.25, 1), dist = 3.8, fov = 50, mov = "still"},
	-- 18.4 · UNO, DOS, TRES AÑOS
	{t0 = 18.4, t1 = 19.6, p = W(9, 3.2, -0.8), cam = W(19.5, 4.6, -2.8), fov = 55, mov = "in"},
	{t0 = 19.6, t1 = 20.8, s = "Max", d = V(0.35, 0.05, 1), dist = 5.8, ly = -0.80, fov = 48, mov = "in"},
	{t0 = 20.8, t1 = 21.6, s = "Cartel", d = V(0.1, -0.05, -1), dist = 6.0, fov = 45, mov = "snap"},
	{t0 = 21.6, t1 = 22.2, s = "Max", d = V(0.6, 0.1, 1), dist = 5.1, ly = -0.70, fov = 48, mov = "in"},
	-- 22.2 · LA GENTE ME MIRA CON LÁSTIMA
	{t0 = 22.2, t1 = 23.4, s = "V1", d = V(-1, 0.08, 0.35), dist = 10.4, ly = -1.10, fov = 52, mov = "still"},
	{t0 = 23.4, t1 = 24.6, p = W(13, 3.4, 8.5), cam = W(14.5, 4.4, -12), fov = 45, mov = "in"},
	{t0 = 24.6, t1 = 25.2, s = "Max", d = V(0.4, 0.05, 1), dist = 5.4, ly = -0.70, fov = 48, mov = "in"},
	-- 25.2 · ESTE AÑO CASI NO VENGO
	{t0 = 25.2, t1 = 26.4, s = "Vasos", d = V(0.5, 0.15, 1), dist = 4.5, fov = 50, mov = "out"},
	{t0 = 26.4, t1 = 27.6, s = "Max", d = V(0.3, 0.06, -1), dist = 8.0, ly = -0.90, fov = 50, mov = "still"},
	-- 27.6 · LAG
	{t0 = 27.6, t1 = 28.4, p = W(9, 1.2, 0), cam = W(13.5, 3.2, -4.5), fov = 55, mov = "snap", dutch = 8, shake = true},
	{t0 = 28.4, t1 = 29.0, s = "Max", d = V(1, 0.05, 0.3), dist = 6.4, ly = -0.70, fov = 50, mov = "snap"},
	{t0 = 29.0, t1 = 29.8, p = W(9, 1.4, 0.4), cam = W(14, 2.4, -3.4), fov = 55, mov = "whip"},
	{t0 = 29.8, t1 = 31.0, p = W(9, 1.2, -1.6), cam = W(16.5, 7.5, -4.0), fov = 52, mov = "in"},
	{t0 = 31.0, t1 = 32.0, p = W(9, 2.6, -1.7), cam = W(17.5, 4.0, -1.7), fov = 52, mov = "in"},
	-- 32 · DIÁLOGO
	{t0 = 32.0, t1 = 33.2, s = "Max", d = V(0.85, 0.05, 1), dist = 5.3, ly = -0.70, fov = 48, mov = "in"},
	{t0 = 33.2, t1 = 34.6, s = "Leo", d = V(0.85, 0.08, -1), dist = 4.8, ly = -0.70, fov = 48, mov = "snap"},
	{t0 = 34.6, t1 = 36.6, s = "Max", d = V(0.8, 0.02, 1), dist = 4.6, ly = -0.60, fov = 45, mov = "still"},
	{t0 = 36.6, t1 = 37.4, p = W(9, 3.0, -1.7), cam = W(17.0, 4.2, -1.7), fov = 52, mov = "still"},
	{t0 = 37.4, t1 = 39.2, s = "Leo", d = V(-0.9, 0.08, -1), dist = 4.8, ly = -0.70, fov = 48, mov = "in"},
	{t0 = 39.2, t1 = 39.9, p = W(9.3, 3.0, -1.4), cam = W(14.5, 3.6, -0.2), fov = 48, mov = "in"},
	{t0 = 39.9, t1 = 42.1, s = "Max", d = V(-0.85, 0.05, 1), dist = 5.4, ly = -0.70, fov = 48, mov = "in"},
	{t0 = 42.1, t1 = 43.2, s = "Leo", d = V(0.9, 0.08, -1), dist = 4.6, ly = -0.70, fov = 48, mov = "snap"},
	{t0 = 43.2, t1 = 44.4, s = "Max", d = V(0.85, 0.05, 1), dist = 5.8, ly = -0.80, fov = 48, mov = "in"},
	-- 44.4 · EL VASO Y EL BRINDIS
	{t0 = 44.4, t1 = 45.4, p = W(9.3, 2.9, -1.7), cam = W(18.5, 4.0, -1.9), fov = 46, mov = "in"},
	{t0 = 45.4, t1 = 46.6, p = W(9.0, 3.4, -1.7), cam = W(17.5, 4.6, -2.3), fov = 44, mov = "still"},
	-- 46.6 · PREGUNTA Y SUSCRÍBETE
	{t0 = 46.6, t1 = 48.6, s = "Max", d = V(1, 0.05, 0.2), dist = 5.4, ly = -0.65, fov = 48, mov = "in"},
	{t0 = 48.6, t1 = 50.4, s = "Max", d = V(1, 0.05, 0.2), dist = 4.6, ly = -0.60, fov = 45, mov = "still"},
	{t0 = 50.4, t1 = 53.0, p = W(9, 3.0, -1.7), cam = W(18.0, 5.0, -1.7), fov = 55, mov = "out"},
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
