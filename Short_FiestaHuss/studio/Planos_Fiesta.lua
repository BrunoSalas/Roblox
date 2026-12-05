-- Planos de "Everybody goes out partying… except me" (ModuleScript en ReplicatedStorage/ShortFiesta/Planos)
-- s = foco (Max, Leo, V1..V5, Balon, Manija, Globo, ManoMax) + d (dirección hacia la cámara) + dist;
-- o p = punto + cam = posición. mov: in / out / still / snap / grua / orbita
local V = Vector3.new
local O = V(-900, 400, 900)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 57.4
P.planos = {
	-- ACTO 1: SOLO EN CASA
	{t0 = 0.0, t1 = 1.8, s = "Max", d = V(1, 0.05, 0.12), dist = 5.0, ly = -0.45, fov = 40, mov = "in"},
	{t0 = 1.8, t1 = 3.5, p = W(-20, 3.2, -1.0), cam = W(-41.2, 6.6, -4.9), fov = 46, mov = "still"},
	{t0 = 3.5, t1 = 4.9, s = "Max", d = V(1, -0.05, -0.25), dist = 3.7, ly = -0.3, fov = 36, mov = "still"},
	{t0 = 4.9, t1 = 6.0, s = "V1", d = V(0.6, 0.7, -0.4), dist = 5.5, ly = -0.8, fov = 42, mov = "in"},
	{t0 = 6.0, t1 = 7.6, p = W(-8, 3.5, 0), cam = W(-40.4, 6.2, -1.4), fov = 44, mov = "out"},
	{t0 = 7.6, t1 = 9.7, s = "Max", d = V(-0.15, 0.0, 1), dist = 3.4, ly = -0.3, fov = 38, mov = "in"},
	{t0 = 9.7, t1 = 11.3, p = W(-36.0, 4.0, 3.0), cam = W(-29.5, 1.1, 0.6), fov = 50, mov = "in"},
	{t0 = 11.3, t1 = 12.6, s = "Max", d = V(0.85, -0.2, -0.5), dist = 5.5, ly = -0.6, fov = 42, mov = "still"},
	-- ACTO 2: SIGUIENDO EL SONIDO
	{t0 = 12.6, t1 = 13.6, p = W(-5.7, 1.5, -13.5), cam = W(-3.0, 1.1, -17.0), fov = 44, mov = "in"},
	{t0 = 13.6, t1 = 15.3, p = W(-4.8, 3.6, -8.0), cam = W(-7.8, 2.4, -14.2), fov = 46, mov = "in"},
	{t0 = 15.3, t1 = 17.4, s = "Max", d = V(0.05, -0.05, -1), dist = 5.0, ly = -0.5, fov = 40, mov = "in"},
	{t0 = 17.4, t1 = 19.0, p = W(1.8, 5.0, 14.0), cam = W(3.7, 0.8, 6.4), fov = 54, mov = "in"},
	{t0 = 19.0, t1 = 20.6, p = W(3.9, 5.2, 16.0), cam = W(3.4, 4.6, 8.8), fov = 50, mov = "in"},
	{t0 = 20.6, t1 = 22.2, s = "Max", d = V(1, 0, 0.35), dist = 2.3, ly = -0.3, fov = 46, mov = "still", dutch = 5},
	{t0 = 22.2, t1 = 24.0, s = "Max", d = V(0.15, 0.05, -1), dist = 6.5, ly = -0.8, fov = 44, mov = "still"},
	{t0 = 24.0, t1 = 25.4, p = W(8.5, 0.8, 9.1), cam = W(7.0, 0.6, 3.2), fov = 50, mov = "in"},
	{t0 = 25.4, t1 = 26.8, s = "Max", d = V(1, 0, -0.1), dist = 3.6, ly = -0.3, fov = 38, mov = "in"},
	{t0 = 26.8, t1 = 28.2, s = "Manija", d = V(1, 0.3, -0.1), dist = 2.4, fov = 40, mov = "in"},
	{t0 = 28.2, t1 = 29.8, s = "Max", d = V(1, -0.05, 0.55), dist = 3.0, ly = -0.3, fov = 36, mov = "in"},
	-- ACTO 3: LA REVELACIÓN
	{t0 = 29.8, t1 = 31.0, p = W(8.5, 4.4, 12.6), cam = W(6.4, 5.9, 3.8), fov = 46, mov = "in", shake = true},
	{t0 = 31.0, t1 = 32.4, p = W(9.0, 5.4, 14.5), cam = W(5.4, 6.2, 11.4), fov = 56, mov = "still"},
	{t0 = 32.4, t1 = 34.1, s = "Leo", d = V(0.6, 0.05, -1), dist = 3.6, ly = -0.4, fov = 42, mov = "in"},
	{t0 = 34.1, t1 = 35.4, p = W(15.5, 4.2, 9.0), cam = W(1.0, 4.6, -6.0), fov = 50, mov = "in"},
	{t0 = 35.4, t1 = 37.0, p = W(21.5, 6.4, 10.5), cam = W(20.0, 4.0, 0.5), fov = 54, mov = "in"},
	{t0 = 37.0, t1 = 39.4, s = "Max", d = V(1, 0.05, 0.12), dist = 3.8, ly = -0.35, fov = 36, mov = "in"},
	{t0 = 39.4, t1 = 41.2, p = W(8.8, 4.6, 4.9), cam = W(8.8, 4.8, -4.5), fov = 50, mov = "in"}, --, fov = 44, mov = "in"},
	{t0 = 41.2, t1 = 43.4, p = W(13.0, 3.6, 3.5), cam = W(13.0, 3.8, -8.4), fov = 48, mov = "in"},
	{t0 = 43.4, t1 = 44.3, s = "Max", d = V(-0.25, 0, -1), dist = 5.0, ly = -0.8, fov = 44, mov = "in"},
	{t0 = 44.3, t1 = 45.6, p = W(10.6, 4.5, 3.0), cam = W(2.8, 2.2, 0.6), fov = 52, mov = "still"},
	{t0 = 45.6, t1 = 47.2, p = W(13.0, 5.0, 6.0), cam = W(11.4, 3.2, -4.6), fov = 50, mov = "in"},
	{t0 = 47.2, t1 = 48.6, p = W(15.4, 3.4, 3.4), cam = W(17.0, 3.6, -3.6), fov = 50, mov = "still"},
	{t0 = 48.6, t1 = 51.2, p = W(15.4, 1.8, 4.0), cam = W(15.6, 1.4, -2.6), fov = 42, mov = "in"},
	{t0 = 51.2, t1 = 54.0, s = "Max", d = V(0.05, 0, -1), dist = 4.4, ly = -0.6, fov = 40, mov = "in"},
	{t0 = 54.0, t1 = 57.4, s = "Max", d = V(0.12, 0.05, -1), dist = 5.6, ly = -1.0, fov = 42, mov = "out"},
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
		if not base or base.Y < O.Y - 50 then base = ultimo[sp.n] or sp.p or W(0, 3, 0) end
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
