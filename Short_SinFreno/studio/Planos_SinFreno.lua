-- Planos de "Max no tiene freno" (ModuleScript en ReplicatedStorage/ShortSinFreno/Planos)
-- s = foco + d (dirección hacia la cámara) + dist; rel = d en el marco de Max (adelante = -Z local);
-- o p = punto + cam = posición; pov = cámara en la cabeza de Max mirando a p. mov: in / out / still / snap / whip
local V = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local Ruta = require(RS:WaitForChild("ShortSinFreno"):WaitForChild("Ruta"))
local O = Ruta.O
local function W(x, y, z) return O + V(x, y, z) end
-- punto de la pista en el tiempo t (lado = studs a la derecha del sentido de marcha, alto = studs sobre el piso)
local function pista(t, lado, alto)
	local p, d = Ruta.pos(Ruta.sAt(t))
	local der = V(-d.Z, 0, d.X)
	return W(p.X, 0.3 + (alto or 0), p.Z) + der * (lado or 0)
end
local P = {}
P.total = 31.0
P.planos = {
	-- EL BOTÓN
	{t0 = 0.0, t1 = 1.0, s = "Max", d = V(0.5, 0.12, 1), dist = 6.5, ly = -0.8, fov = 55, mov = "in"},
	{t0 = 1.0, t1 = 1.9, p = W(-1.5, 0.8, 2.5), cam = W(-0.6, 4.6, 6.4), fov = 50, mov = "in"},
	{t0 = 1.9, t1 = 2.6, s = "Max", d = V(0.2, 0.05, 1), dist = 3.6, ly = -0.2, fov = 50, mov = "still", dutch = 5},
	{t0 = 2.6, t1 = 3.4, s = "Leo", d = V(-1, 0.1, 0.35), dist = 4.5, ly = -0.6, fov = 54, mov = "in"},
	{t0 = 3.4, t1 = 4.0, p = W(-1.5, 0.9, 2.0), cam = W(1.4, 1.4, 6.5), fov = 55, mov = "still"},
	{t0 = 4.0, t1 = 4.5, p = W(-1.5, 2.5, 7), cam = W(4.0, 4.4, -6.6), fov = 66, mov = "still", shake = true},
	-- ¿DÓNDE ESTÁ EL FRENO?
	{t0 = 4.5, t1 = 5.6, s = "Leo", d = V(-0.25, 0.1, 1), dist = 4.2, ly = -0.4, fov = 52, mov = "in"},
	{t0 = 5.6, t1 = 6.4, p = W(-6, 2.5, 32), cam = W(2.8, 4.6, -5.6), fov = 40, mov = "in"},
	-- LA CARRERA
	{t0 = 6.4, t1 = 7.6, s = "Max", rel = true, d = V(0.25, 0.1, -1), dist = 6.0, ly = -0.6, fov = 60, mov = "in"},
	{t0 = 7.6, t1 = 8.7, s = "Max", rel = true, d = V(1, 0.05, -0.15), dist = 6.5, ly = -1.0, fov = 62, mov = "still"},
	{t0 = 8.7, t1 = 9.6, s = "Max", rel = true, d = V(0.1, 1, -0.25), dist = 11, fov = 60, mov = "still"},
	{t0 = 9.6, t1 = 10.2, s = "Max", rel = true, d = V(-1, 0.12, 0.6), dist = 7.0, ly = -0.6, fov = 60, mov = "in"},
	{t0 = 10.2, t1 = 11.1, s = "Max", rel = true, d = V(0.15, 0.05, -1), dist = 3.6, ly = -0.2, fov = 50, mov = "in", dutch = -6},
	{t0 = 11.1, t1 = 11.9, p = pista(11.25, 0, 2.4), cam = pista(11.95, 7.5, 1.6), fov = 62, mov = "whip"},
	{t0 = 11.9, t1 = 12.6, p = pista(12.2, 0, 1.6), cam = pista(12.2, 9.5, 0.9), fov = 60, mov = "still"},
	{t0 = 12.6, t1 = 13.4, pov = true, p = W(0, 3, -2), fov = 55, mov = "in"},
	{t0 = 13.4, t1 = 14.2, s = "Max", rel = true, d = V(0.2, 0.05, -1), dist = 3.8, ly = -0.2, fov = 50, mov = "in"},
	-- EL FRENO
	{t0 = 14.2, t1 = 15.0, s = "MaxPies", rel = true, d = V(1, 0.15, -0.4), dist = 4.5, fov = 58, mov = "still"},
	{t0 = 15.0, t1 = 15.9, s = "Max", cam = W(-4.0, 4.0, 12.5), ly = -0.8, fov = 58, mov = "still"},
	{t0 = 15.9, t1 = 16.7, s = "Max", rel = true, d = V(0.15, 0.05, -1), dist = 3.7, ly = -0.2, fov = 50, mov = "still", dutch = 8, shake = true},
	{t0 = 16.7, t1 = 17.6, p = W(1.5, 3.0, 6), cam = W(-2.5, 3.6, -6.8), fov = 62, mov = "in"},
	-- EL CHOQUE
	{t0 = 17.6, t1 = 18.2, p = W(1.5, 3.2, -7.4), cam = W(5.6, 3.6, -5.0), fov = 58, mov = "snap", shake = true},
	{t0 = 18.2, t1 = 19.0, p = W(1.5, 3.0, -7.4), cam = W(-3.5, 4.0, -5.2), fov = 56, mov = "still"},
	{t0 = 19.0, t1 = 19.9, p = W(1.5, 1.2, -6.0), cam = W(-4.6, 3.0, -1.5), fov = 60, mov = "out"},
	{t0 = 19.9, t1 = 20.9, p = W(1.6, 0.5, -4.8), cam = W(1.7, 13, -4.4), fov = 55, mov = "still"},
	{t0 = 20.9, t1 = 22.3, p = W(3.3, 3.2, -5.0), cam = W(1.0, 4.2, 3.5), fov = 54, mov = "in"},
	-- RÉCORD PERSONAL
	{t0 = 22.3, t1 = 23.8, s = "Max", d = V(0.2, 0.05, 1), dist = 3.9, ly = -0.3, fov = 50, mov = "in"},
	{t0 = 23.8, t1 = 25.6, s = "Leo", d = V(-0.6, 0.1, 0.25), dist = 4.2, ly = -0.3, fov = 52, mov = "in"},
	{t0 = 25.6, t1 = 26.3, p = W(0.5, 3.5, -4), cam = W(-3.5, 6.0, 5.5), fov = 62, mov = "out"},
	{t0 = 26.3, t1 = 28.6, s = "Max", d = V(0.12, 0.05, 1), dist = 4.0, ly = -0.2, fov = 50, mov = "in"},
	{t0 = 28.6, t1 = 31.0, p = W(1.5, 3.0, -5.0), cam = W(0.0, 5.0, 12.0), fov = 52, mov = "out"},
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
	if sp.pov then
		local r = E._rootM
		local cab = E.focos.Max()
		local fwd = r and r.LookVector or V(0, 0, -1)
		local pos = cab + V(fwd.X, 0, fwd.Z).Unit * 2.6 + V(0, 0.3, 0)
		return pos, sp.p, fov * (2 - k), sp, lt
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
	else
		local d = sp.d
		if sp.rel and E._rootM then
			local lv = E._rootM.LookVector
			local f = V(lv.X, 0, lv.Z).Unit
			local der = V(-f.Z, 0, f.X)
			-- d local: X = derecha, Y = arriba, Z = atrás (adelante es -Z)
			d = der * d.X + V(0, d.Y, 0) - f * d.Z
		end
		pos = objetivo + d.Unit * sp.dist * k
	end
	return pos, objetivo, fov, sp, lt
end
return P
