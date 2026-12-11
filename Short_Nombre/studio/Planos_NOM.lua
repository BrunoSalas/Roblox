-- Planos de "Aquí, si mientes, tu nombre cambia" (ModuleScript en ReplicatedStorage/ShortNOM/Planos)
-- s = foco (actor, "Nom<actor>" = su nombre, Pareja) + d (hacia la cámara) + dist; o p + cam.
local V = Vector3.new
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 29.0
P.planos = {
	-- 0 · AQUÍ, SI MIENTES, TU NOMBRE CAMBIA
	{t0 = 0.0, t1 = 1.0, p = W(9, 3.6, 1), cam = W(1, 8, -12), fov = 58, mov = "in"},
	{t0 = 1.0, t1 = 2.0, s = "NomV3", d = V(1, 0.05, 0.6), dist = 7.0, ly = -1.0, fov = 52, mov = "in"},
	{t0 = 2.0, t1 = 3.4, s = "Max", d = V(0.15, 0.05, 1), dist = 7.5, ly = 0.6, fov = 52, mov = "in"},
	-- 3.6 · YO NO ME COMÍ TU TORTA
	{t0 = 3.4, t1 = 5.1, s = "V2", d = V(0.6, 0.1, -1), dist = 5.0, ly = -0.2, fov = 50, mov = "in"},
	{t0 = 5.1, t1 = 6.8, s = "NomV2", d = V(0.6, 0.0, -1), dist = 9.0, ly = -1.6, fov = 52, mov = "snap", shake = true},
	{t0 = 6.8, t1 = 7.4, s = "V4", d = V(-0.4, 0.1, -1), dist = 6.0, ly = -0.4, fov = 52, mov = "still"},
	-- 7.4 · YO NUNCA ME CAIGO EN LOS OBBYS
	{t0 = 7.4, t1 = 9.2, s = "Leo", d = V(-0.05, 0.1, -1), dist = 5.5, ly = -0.2, fov = 50, mov = "in"},
	{t0 = 9.2, t1 = 11.0, s = "NomLeo", d = V(0.25, 0.0, -1), dist = 8.0, ly = -1.6, fov = 52, mov = "snap", shake = true},
	-- 11.3 · YO NUNCA MIENTO
	{t0 = 11.0, t1 = 12.4, s = "Max", d = V(0.15, 0.05, 1), dist = 5.0, ly = -0.2, fov = 50, mov = "in"},
	{t0 = 12.4, t1 = 13.8, s = "NomMax", d = V(0.15, 0.0, 1), dist = 6.5, ly = -1.2, fov = 50, mov = "still"},
	-- 14 · ¿TE GUSTA MI SOMBRERO NUEVO?
	{t0 = 13.8, t1 = 16.0, s = "Leo", d = V(-0.05, 0.15, -1), dist = 7.0, ly = 0.6, fov = 52, mov = "in"},
	-- 16.2 · ...SÍ. ME ENCANTA.
	{t0 = 16.0, t1 = 18.0, s = "Max", d = V(0.15, 0.05, 1), dist = 4.8, ly = -0.2, fov = 48, mov = "in", dutch = 4},
	{t0 = 18.0, t1 = 20.0, s = "NomMax", d = V(0.15, 0.0, 1), dist = 7.5, ly = -1.3, fov = 52, mov = "snap", shake = true},
	-- 20 · ...¿EN SERIO?  ¡ES PRECIOSO!
	{t0 = 20.0, t1 = 21.0, s = "Leo", d = V(-0.05, 0.1, -1), dist = 4.6, ly = 0.1, fov = 48, mov = "still"},
	{t0 = 21.0, t1 = 22.1, s = "Max", d = V(0.15, 0.05, 1), dist = 5.0, ly = -0.2, fov = 48, mov = "in", dutch = -5},
	{t0 = 22.1, t1 = 24.4, s = "NomMax", d = V(0.15, 0.0, 1), dist = 7.8, ly = -1.3, fov = 52, mov = "snap", shake = true},
	-- 24.6 · ¿TÚ LE DIRÍAS LA VERDAD?  ¡SUSCRÍBETE!
	{t0 = 24.4, t1 = 26.4, s = "Max", d = V(0.2, 0.1, 1), dist = 6.5, ly = 0.3, fov = 50, mov = "in"},
	{t0 = 26.4, t1 = 29.0, s = "Pareja", d = V(0.25, 0.45, 1), dist = 10.5, ly = 0.8, fov = 52, mov = "out"},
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
