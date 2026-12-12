-- Planos de "Si nadie te espera, no puedes volver a casa" (ModuleScript en ReplicatedStorage/ShortCASA/Planos)
local V = Vector3.new
local O = V(-22, 0, 48)
local function W(x, y, z) return O + V(x, y, z) end
local function PL(x, y, z) return O + V(60 + x, 300 + y, z) end
local P = {}
P.total = 36.5
P.planos = {
	-- AQUI SOLO PUEDES ENTRAR A TU CASA... SI ALGUIEN TE ESPERA ADENTRO
	{t0 = 0.0, t1 = 1.3, s = "Max", d = V(0.1, 0.05, -1), dist = 5.2, ly = 0.1, fov = 50, mov = "in"},
	{t0 = 1.3, t1 = 2.6, p = PL(0, 3.0, -1.0), cam = PL(3.6, 3.8, 3.8), fov = 52, mov = "in"},
	{t0 = 2.6, t1 = 4.0, p = PL(0, 4.0, 0.6), cam = PL(2, 5.5, 15), fov = 55, mov = "still"},
	-- TODOS TIENEN A ALGUIEN
	{t0 = 4.0, t1 = 6.2, p = PL(0, 5, -2), cam = PL(0, 13, 36), fov = 66, mov = "out"},
	-- YO VIVO SOLO... DUERMO EN ESTA BANCA
	{t0 = 6.2, t1 = 8.4, s = "Max", d = V(0.35, 0.1, 1), dist = 5.2, ly = 0.4, fov = 50, mov = "in"},
	{t0 = 8.4, t1 = 10.6, p = PL(-6, 2.6, 4.6), cam = PL(-0.5, 4.2, 13.5), fov = 52, mov = "still"},
	-- DIA: MAX, Y TU DONDE VIVES?  EH... POR AHI. CERCA.  NADIE LO SABE.
	{t0 = 10.6, t1 = 12.7, s = "Leo", d = V(1, 0.12, 0.15), dist = 5.0, ly = 0.6, fov = 48, mov = "in"},
	{t0 = 12.7, t1 = 14.4, s = "Max", d = V(0.15, 0.05, 1), dist = 5.0, ly = 0.4, fov = 48, mov = "in"},
	{t0 = 14.4, t1 = 16.6, s = "Pareja", d = V(0.45, 0.3, 1), dist = 8.5, ly = 1.0, fov = 52, mov = "out"},
	-- OTRA NOCHE MAS (la puerta se abre)
	{t0 = 16.6, t1 = 18.4, s = "Max", d = V(0.25, 0.05, -1), dist = 5.0, ly = 0.1, fov = 50, mov = "in"},
	{t0 = 18.4, t1 = 20.6, p = PL(0, 3.6, -1.5), cam = PL(1.6, 4.6, 8.0), fov = 50, mov = "in"},
	-- TE ESTABA ESPERANDO
	{t0 = 20.6, t1 = 22.4, s = "Leo", d = V(0.35, 0.1, 1), dist = 4.8, ly = 0.3, fov = 50, mov = "in"},
	-- COMO SABIAS? (desde adentro)
	{t0 = 22.4, t1 = 24.2, s = "Max", d = V(0.45, 0.1, -1), dist = 5.6, ly = 0.4, fov = 50, mov = "in"},
	-- TE VI EN ESA BANCA TRES NOCHES SEGUIDAS
	{t0 = 24.2, t1 = 26.9, s = "Leo", d = V(0.35, 0.1, 1), dist = 4.6, ly = 0.3, fov = 48, mov = "in"},
	-- GRACIAS, LEO
	{t0 = 26.9, t1 = 28.8, s = "Max", d = V(0.45, 0.1, -1), dist = 5.3, ly = 0.4, fov = 48, mov = "in"},
	{t0 = 28.8, t1 = 31.2, p = PL(0, 3.6, -1.5), cam = PL(2.6, 5.2, 10.5), fov = 52, mov = "in"},
	-- QUIEN TE ESPERA A TI EN CASA?
	{t0 = 31.2, t1 = 33.6, s = "Max", d = V(0.3, 0.1, 1), dist = 5.5, ly = 0.5, fov = 50, mov = "in"},
	{t0 = 33.6, t1 = 36.5, p = PL(0, 5, -4), cam = PL(0, 11.5, 25), fov = 58, mov = "out"},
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
