-- Planos de "La ciudad donde todos se derriten" (ModuleScript en ReplicatedStorage/ShortDER/Planos)
local V = Vector3.new
local P = {}
P.total = 65.0
local MXM = V(68.0, 0, -116.5)
P.planos = {
	-- 1. EN MI CIUDAD, SI PASAS 30 SEGUNDOS SECO... TE DERRITES
	{t0 = 0.0, t1 = 0.9, s = "ManoMax", d = V(0.3, 0.25, -1), dist = 3.4, ly = 0, fov = 45, mov = "in"},
	{t0 = 0.9, t1 = 2.0, s = "Max", d = V(0.15, 0.05, -1), dist = 4.4, ly = 0, fov = 48, mov = "in"},
	{t0 = 2.0, t1 = 3.5, s = "Max", d = V(-0.3, 0.12, -1), dist = 9.5, ly = -1.5, fov = 50, mov = "out"},
	-- 2. HAY QUE MOJARSE CADA 30 SEGUNDOS
	{t0 = 3.5, t1 = 4.6, s = "Vecino4", d = V(0.5, 0.5, -1), dist = 22, ly = -1, fov = 50, mov = "in"},
	{t0 = 4.6, t1 = 5.6, s = "Vecino4", d = V(0.6, 0.1, -1), dist = 5, ly = 0, fov = 48, mov = "in", dutch = 5},
	{t0 = 5.6, t1 = 6.4, s = "Vecino4", d = V(0.3, 0.6, -1), dist = 4.5, ly = -4.0, fov = 48, mov = "in"},
	{t0 = 6.4, t1 = 7.5, s = "Vecino4", d = V(0.3, 0.05, -1), dist = 4.6, ly = 0, fov = 48, mov = "snap", dutch = -4},
	-- 3. TODOS LLEVAN PISTOLA DE AGUA: PARA AYUDAR
	{t0 = 7.5, t1 = 8.8, p = V(-56.9, 5, 22.6), d = V(0, 0.2, -1), dist = 11, ly = 0, fov = 50, mov = "in"},
	{t0 = 8.8, t1 = 9.6, s = "Vecino4", d = V(0.7, 0.1, -1), dist = 5, ly = 0, fov = 48, mov = "in"},
	{t0 = 9.6, t1 = 10.4, s = "Vecino9", d = V(-0.6, 0.1, -1), dist = 5.5, ly = 0, fov = 48, mov = "in"},
	{t0 = 10.4, t1 = 11.4, p = V(-56.9, 5, 22.6), d = V(0.2, 0.25, -1), dist = 11.5, ly = 0, fov = 50, mov = "out"},
	-- 4. LA PROFE NO PASA LISTA: PASA CHORRO
	{t0 = 11.4, t1 = 12.25, s = "Profesora", cam = V(-121, 8.8, -57.5), ly = -0.5, fov = 52, mov = "in"},
	{t0 = 12.25, t1 = 13.0, s = "Profesora", d = V(0.25, 0.08, 1), dist = 5.5, ly = 0, fov = 48, mov = "in"},
	{t0 = 13.0, t1 = 13.85, s = "Vecino11", d = V(-0.2, 0.1, -1), dist = 5, ly = 0, fov = 48, mov = "snap"},
	-- 5. EL POLICIA NO PONE MULTAS... PONE CHORROS
	{t0 = 13.85, t1 = 14.7, s = "Vecino3", d = V(0.6, 0.1, 1), dist = 6.5, ly = -0.3, fov = 48, mov = "in"},
	{t0 = 14.7, t1 = 15.6, s = "Policia", d = V(0.4, 0.1, 1), dist = 6.5, ly = 0, fov = 48, mov = "in", dutch = -4},
	{t0 = 15.6, t1 = 16.4, s = "Vecino3", d = V(-0.3, 0.1, 1), dist = 5, ly = 0, fov = 48, mov = "in"},
	-- 6. LOS HELADOS DURAN TRES SEGUNDOS
	{t0 = 16.4, t1 = 17.3, s = "Heladero", d = V(-1, 0.1, -0.4), dist = 7.5, ly = -0.5, fov = 50, mov = "in"},
	{t0 = 17.3, t1 = 18.3, s = "Helado", d = V(-1, 0.3, -0.4), dist = 2.8, ly = 0, fov = 45, mov = "in"},
	{t0 = 18.3, t1 = 19.3, s = "Vecino12", d = V(0.9, 0.15, 0.8), dist = 4.6, ly = -0.2, fov = 48, mov = "in"},
	-- 7. YO SOY EL UNICO SIN PISTOLA
	{t0 = 19.3, t1 = 20.4, s = "Max", d = V(0.15, 0.1, -1), dist = 7.5, ly = -1.2, fov = 50, mov = "in"},
	{t0 = 20.4, t1 = 21.5, s = "Max", d = V(-0.3, 0.05, -1), dist = 5.2, ly = -0.6, fov = 48, mov = "snap"},
	{t0 = 21.5, t1 = 22.85, s = "Max", d = V(0.2, -0.25, -1), dist = 5.6, ly = -0.2, fov = 48, mov = "in", dutch = 4},
	-- 8. POR ESO TENGO A LEO
	{t0 = 22.85, t1 = 23.9, s = "Pareja", d = V(0.1, 0.15, -1), dist = 10.5, ly = -0.8, fov = 50, mov = "in"},
	{t0 = 23.9, t1 = 24.6, s = "Max", d = V(1, 0.05, -0.5), dist = 4.6, ly = 0, fov = 48, mov = "snap"},
	{t0 = 24.6, t1 = 25.95, s = "Max", d = V(0.1, 0.05, -1), dist = 5.8, ly = -0.5, fov = 48, mov = "in"},
	-- 9. LOS UNICOS QUE NO SE DERRITEN: LOS PATOS
	{t0 = 25.95, t1 = 27.6, s = "Patos", d = V(-0.6, 0.35, -1), dist = 6.5, ly = 0.6, fov = 46, mov = "in"},
	{t0 = 27.6, t1 = 29.3, s = "Pareja", d = V(1, 0.15, -0.1), dist = 10, ly = -0.5, fov = 50, mov = "in"},
	-- 10. NADA DE BOMBITAS
	{t0 = 29.3, t1 = 30.6, s = "Salvavidas", d = V(0.1, 0.05, 1), dist = 6, ly = 0, fov = 48, mov = "snap"},
	{t0 = 30.6, t1 = 31.7, s = "Cartel", d = V(0, 0.05, 1), dist = 5.8, ly = 0, fov = 48, mov = "in"},
	{t0 = 31.7, t1 = 33.1, s = "Salvavidas", d = V(0.5, 0.1, 1), dist = 9, ly = -0.8, fov = 50, mov = "out"},
	-- 11. RECORD: 50 GRADOS
	{t0 = 33.1, t1 = 34.5, s = "Fiesta", d = V(0.1, 0.3, -1), dist = 22, ly = 0, fov = 50, mov = "in"},
	{t0 = 34.5, t1 = 35.4, s = "Vecino2", d = V(0.2, 0.1, -1), dist = 6, ly = 0, fov = 48, mov = "in", dutch = 5},
	{t0 = 35.4, t1 = 36.2, s = "Vecino10", d = V(-0.3, 0.2, -1), dist = 7, ly = 0, fov = 48, mov = "snap"},
	-- 12. NADIE VIO A LEO
	{t0 = 36.2, t1 = 37.4, s = "Leo", d = V(0.45, 0.3, -1), dist = 14, ly = -1, fov = 50, mov = "whip"},
	{t0 = 37.4, t1 = 38.5, s = "Max", d = V(0.8, 0.1, -0.4), dist = 5, ly = 0, fov = 48, mov = "snap"},
	-- 13. PISTOLA VACIA, DIEZ SEGUNDOS
	{t0 = 38.5, t1 = 39.8, s = "Leo", d = V(0.45, 0.15, -1), dist = 5, ly = 0, fov = 48, mov = "in", dutch = -5},
	{t0 = 39.8, t1 = 40.7, s = "ManoLeo", d = V(0.6, 0.2, -1), dist = 3.2, ly = 0, fov = 45, mov = "in"},
	{t0 = 40.7, t1 = 41.8, s = "Leo", d = V(-0.2, 0.5, -1), dist = 8.5, ly = -1.5, fov = 50, mov = "in"},
	-- 14. PROBE CON EL SOMBRERO... ME DERRETI YO PRIMERO
	{t0 = 41.8, t1 = 43.0, s = "Max", d = V(0.8, 0.2, -0.6), dist = 9, ly = -0.5, fov = 50, mov = "in"},
	{t0 = 43.0, t1 = 44.2, s = "Max", d = V(1, 0.05, -0.3), dist = 5, ly = 0, fov = 48, mov = "in"},
	{t0 = 44.2, t1 = 45.9, p = MXM + V(0, 3, 0), d = V(1, 0.35, -0.5), dist = 9, ly = 0, fov = 50, mov = "in", dutch = 5},
	{t0 = 45.9, t1 = 46.8, p = MXM + V(0, 3.5, 0), d = V(1, 0.2, -0.3), dist = 8.5, ly = 0, fov = 50, mov = "snap"},
	-- 15. ME ACORDE DE LOS PATOS... Y DE LA REGLA PROHIBIDA
	{t0 = 46.8, t1 = 47.9, s = "Patos", d = V(-1, 0.3, 0.1), dist = 9, ly = 0.5, fov = 48, mov = "in"},
	{t0 = 47.9, t1 = 48.35, s = "Cartel", d = V(0, 0, 1), dist = 4, ly = 0, fov = 46, mov = "snap"},
	{t0 = 48.35, t1 = 49.4, s = "Max", d = V(1, 0.2, -0.45), dist = 8, ly = -0.3, fov = 50, mov = "in"},
	{t0 = 49.4, t1 = 50.2, s = "Leo", d = V(0.45, 0.1, -1), dist = 5, ly = 0, fov = 48, mov = "snap"},
	-- 16. BOMBITA
	{t0 = 50.2, t1 = 51.05, s = "Max", d = V(0.3, 0.1, -1), dist = 7, ly = 0, fov = 52, mov = "out", shake = true},
	{t0 = 51.05, t1 = 52.1, s = "Agua", d = V(-0.6, 0.35, -1), dist = 19, ly = 3, fov = 55, mov = "out", shake = true},
	{t0 = 52.1, t1 = 52.8, s = "Leo", d = V(0.45, 0.1, -1), dist = 5, ly = 0, fov = 48, mov = "in"},
	-- 17-18. ME SALVASTE SIN PISTOLA? / NO CARGO COSAS, CARGO EL LAGO
	{t0 = 52.8, t1 = 54.5, s = "Leo", d = V(1, 0.15, 0.25), dist = 5.5, ly = 0, fov = 48, mov = "in"},
	{t0 = 54.5, t1 = 56.5, s = "Max", d = V(-1, 0.3, -0.2), dist = 5.2, ly = 0, fov = 48, mov = "in"},
	-- 19-20. CASTIGO / PENA DE MUERTE
	{t0 = 56.5, t1 = 57.8, s = "Salvavidas", d = V(0.2, 0.1, 1), dist = 5.5, ly = 0, fov = 48, mov = "snap"},
	{t0 = 57.8, t1 = 59.2, s = "Max", cam = V(96.5, 7.5, -141.5), ly = 0, fov = 40, mov = "in"},
	{t0 = 59.2, t1 = 60.7, s = "Max", d = V(-1, 0.28, -0.35), dist = 4.6, ly = 0, fov = 48, mov = "in"},
	-- 21-22. PREGUNTA + SUSCRIBETE
	{t0 = 60.7, t1 = 62.7, s = "Max", d = V(-1, 0.35, -0.4), dist = 6.5, ly = 0, fov = 50, mov = "in"},
	{t0 = 62.7, t1 = 65.0, s = "Pareja", d = V(0.2, 0.45, -1), dist = 19, ly = -1, fov = 52, mov = "out"},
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
	ultimo[sp.n] = base
	local objetivo = base + V(0, sp.ly or 0, 0)
	local pos
	if sp.cam then pos = objetivo + (sp.cam - objetivo) * k
	else pos = objetivo + sp.d.Unit * sp.dist * k end
	return pos, objetivo, fov, sp, lt
end
return P
