-- Planos de "Si te quedas AFK, alguien más te juega" (ModuleScript en ReplicatedStorage/ShortAFK/Planos)
-- s = foco (actor, "Cont<actor>" = su contador, "Mano<actor>", Pareja) + d (hacia la cámara) + dist; o p + cam.
local V = Vector3.new
local O = V(-22, 0, 48)
local RO = O + V(0, 300, 0)
local function W(x, y, z) return O + V(x, y, z) end
local function R_(x, y, z) return RO + V(x, y, z) end
local P = {}
P.total = 42.5
P.planos = {
	-- 0 · EN ESTE PUEBLO, SI TE QUEDAS QUIETO 60 SEGUNDOS...
	{t0 = 0.0, t1 = 1.3, p = W(10, 3.0, 0), cam = W(21, 7.5, -11), fov = 55, mov = "in"},
	{t0 = 1.3, t1 = 2.5, s = "V1", d = V(-1, 0.05, -0.5), dist = 7.5, ly = -0.8, fov = 50, mov = "in"},
	{t0 = 2.5, t1 = 3.7, s = "ContV4", d = V(-1, 0.0, -0.4), dist = 4.6, fov = 50, mov = "in"},
	{t0 = 3.7, t1 = 5.4, s = "V3", d = V(1, 0.05, 0.25), dist = 6.2, ly = -0.6, fov = 50, mov = "in"},
	-- 5.4 · POR ESO AQUÍ NADIE DESCANSA
	{t0 = 5.4, t1 = 6.4, s = "V2", d = V(0.2, 0.15, 1), dist = 8.0, ly = -0.6, fov = 52, mov = "still"},
	{t0 = 6.4, t1 = 7.6, s = "K1", d = V(1, 0.15, 0.3), dist = 7.0, ly = -0.4, fov = 52, mov = "out"},
	-- 7.6 · YO NUNCA ME HE QUEDADO AFK
	{t0 = 7.6, t1 = 9.2, s = "Max", d = V(0.25, 0.05, 1), dist = 7.5, ly = -0.8, fov = 50, mov = "in"},
	{t0 = 9.2, t1 = 11.1, s = "ContMax", d = V(-0.6, 0.0, 1), dist = 5.0, ly = -0.9, fov = 50, mov = "in"},
	-- 11.1 · PERO UN DÍA, LEO SE DISTRAJO
	{t0 = 11.1, t1 = 13.0, s = "Leo", d = V(1, 0.15, 0.25), dist = 6.0, ly = -0.6, fov = 50, mov = "in"},
	{t0 = 13.0, t1 = 14.9, s = "ContLeo", d = V(1, 0.0, 0.3), dist = 4.0, fov = 48, mov = "snap"},
	-- 15 · Y YA NO ERA LEO
	{t0 = 14.9, t1 = 16.3, s = "Leo", d = V(1, 0.05, 0.05), dist = 4.6, ly = -0.3, fov = 46, mov = "still"},
	{t0 = 16.3, t1 = 17.7, p = W(3.0, 2.6, 0.4), cam = W(-3.5, 4.4, -8.5), fov = 50, mov = "still"},
	-- 17.7 · HOLA, MAX. QUÉ LINDO DÍA.
	{t0 = 17.7, t1 = 20.4, s = "Leo", d = V(0.35, 0.05, -1), dist = 5.4, ly = -0.6, fov = 48, mov = "in", dutch = 5},
	{t0 = 20.4, t1 = 22.6, s = "Max", d = V(-1, 0.05, -0.15), dist = 5.0, ly = -0.6, fov = 48, mov = "in"},
	-- 22.8 · SOLO HABÍA UNA FORMA
	{t0 = 22.6, t1 = 25.3, s = "Max", d = V(-1, 0.05, -0.4), dist = 4.4, ly = -0.4, fov = 46, mov = "in"},
	{t0 = 25.3, t1 = 27.2, s = "ContMax", d = V(-1, 0.0, -0.1), dist = 6.0, ly = -1.6, fov = 48, mov = "in", shake = true},
	-- 27.2 · SALA AFK
	{t0 = 27.2, t1 = 28.4, p = R_(-3, 3.0, 0), cam = R_(-19, 7, -11), fov = 60, mov = "in"},
	{t0 = 28.4, t1 = 29.8, s = "Max", d = V(1, 0.1, 0.45), dist = 7.0, ly = -0.6, fov = 52, mov = "still"},
	{t0 = 29.8, t1 = 31.3, p = R_(0.9, 2.9, 0.2), cam = R_(1.2, 4.0, -8.5), fov = 50, mov = "in"},
	{t0 = 31.3, t1 = 33.0, p = R_(-6, 3.0, 1.8), cam = R_(-20.0, 4.0, -4.0), fov = 50, mov = "out"},
	-- 33 · DE VUELTA: GRACIAS, MAX
	{t0 = 33.0, t1 = 34.6, s = "Leo", d = V(0.35, 0.05, -1), dist = 5.0, ly = -0.6, fov = 48, mov = "in"},
	{t0 = 34.6, t1 = 36.8, s = "ContMax", d = V(1, 0.1, -0.2), dist = 5.2, ly = -0.8, fov = 48, mov = "in"},
	-- 36.8 · ¿Y QUIÉN ME ESTÁ JUGANDO A MÍ?
	{t0 = 36.8, t1 = 39.8, s = "Max", d = V(1, 0.05, -0.45), dist = 6.2, ly = 0.3, fov = 48, mov = "in", dutch = 6},
	{t0 = 39.8, t1 = 42.5, s = "Max", d = V(-0.3, 0.5, -1), dist = 9.0, ly = 0.4, fov = 52, mov = "out"},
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
