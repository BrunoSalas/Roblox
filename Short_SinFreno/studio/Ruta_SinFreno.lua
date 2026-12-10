-- Recorrido de Max en "Max no tiene freno" (ModuleScript). Lo usan el Constructor (para poner obstáculos y banderas)
-- y la Escena (para mover a Max). Pista en forma de gota: sale del lobby por la puerta, da la vuelta y vuelve a entrar.
local V = Vector3.new
local R = {}
R.O = V(1500, 400, -1500)
function R.W(x, y, z) return R.O + V(x, y, z) end
local CTRL = {{-1.5, 2.5}, {-1.5, 12}, {-2.5, 22}, {-10, 34}, {-24, 46}, {-27, 64}, {-14, 79}, {6, 81}, {23, 68}, {25, 48}, {12, 33}, {3, 22}, {1.5, 12}, {1.5, 2}, {1.5, -6.9}}
R.CTRL = CTRL
-- Catmull-Rom muestreado
local P = {CTRL[1]}
for _, c in ipairs(CTRL) do table.insert(P, c) end
table.insert(P, CTRL[#CTRL])
local pts = {}
for i = 2, #P - 2 do
	local p0, p1, p2, p3 = V(P[i - 1][1], 0, P[i - 1][2]), V(P[i][1], 0, P[i][2]), V(P[i + 1][1], 0, P[i + 1][2]), V(P[i + 2][1], 0, P[i + 2][2])
	for k = 0, 19 do
		local u = k / 20
		table.insert(pts, 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u * u * u))
	end
end
table.insert(pts, V(CTRL[#CTRL][1], 0, CTRL[#CTRL][2]))
local cum = {0}
for i = 2, #pts do cum[i] = cum[i - 1] + (pts[i] - pts[i - 1]).Magnitude end
R.L = cum[#cum]
R.pts, R.cum = pts, cum
-- posición (local, y=0) y dirección a una distancia s del inicio
function R.pos(s)
	s = math.clamp(s, 0, R.L)
	local lo, hi = 1, #cum
	while hi - lo > 1 do local m = (lo + hi) // 2 if cum[m] <= s then lo = m else hi = m end end
	local f = (s - cum[lo]) / math.max(1e-6, cum[hi] - cum[lo])
	local d = pts[hi] - pts[lo]
	return pts[lo]:Lerp(pts[hi], f), (d.Magnitude > 1e-6 and d.Unit or V(0, 0, 1))
end
-- perfil de velocidad: arranca en 4.0, a tope desde 4.5, frena desde 14.2 y choca en 17.6
R.T_SALE, R.T_FRENO, R.T_CHOQUE = 4.0, 14.2, 17.6
local function prof(t)
	if t < 4.0 then return 0 end
	if t < 4.5 then local k = (t - 4) / 0.5 return k * k * (3 - 2 * k) end
	if t < 14.2 then return 1 end
	return 1 - 0.45 * (t - 14.2) / 3.4
end
local DT = 0.01
local tabla, S = {}, 0
local n = math.floor((R.T_CHOQUE - R.T_SALE) / DT + 0.5)
for i = 0, n do tabla[i] = S S = S + prof(R.T_SALE + i * DT) * DT end
local escala = R.L / tabla[n]
R.VMAX = escala
function R.sAt(t)
	if t <= R.T_SALE then return 0 end
	if t >= R.T_CHOQUE then return R.L end
	local x = (t - R.T_SALE) / DT
	local i = math.floor(x)
	local a, b = tabla[i], tabla[math.min(n, i + 1)]
	return (a + (b - a) * (x - i)) * escala
end
function R.vel(t) return prof(t) * escala end
-- saltos (centro, duración, altura)
R.SALTOS = {{7.0, 0.5, 2.6}, {8.4, 0.5, 2.6}, {12.2, 0.55, 3.4}}
function R.altura(t)
	for _, j in ipairs(R.SALTOS) do
		local k = (t - (j[1] - j[2] / 2)) / j[2]
		if k > 0 and k < 1 then return j[3] * 4 * k * (1 - k), k end
	end
	return 0, nil
end
R.CHECKS = {9.8, 10.5, 11.2}  -- banderas que pasa (se ponen verdes)
R.T_AGARRA = 15.4             -- arranca la última bandera
return R
