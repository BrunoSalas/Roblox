-- Planos del short "Cuando tu amigo conoce un atajo" (ModuleScript en ReplicatedStorage/ShortAtajo/Planos)
-- s = actor (cabeza) + d (dirección hacia la cámara) + dist; o p = punto + cam = posición. mov: in/out/still/snap/whip/sube
local V = Vector3.new
local O = V(0, 150, 0)
local function R(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 60.0
P.tarjeta = {43.6, 45.6} -- tarjeta "40 minutos después" (color morado oscuro; el texto se pone en la edición)
P.planos = {
	-- HOOK
	{n = 1, t0 = 0.0, t1 = 0.9, s = "Leo", d = V(-0.55, 0.1, -1), dist = 5.2, ly = -0.3, fov = 44, mov = "in"},
	{n = 2, t0 = 0.9, t1 = 2.0, p = R(1, 2.6, 9), cam = R(5.5, 5.2, -5.5), fov = 55, mov = "out"},
	{n = 3, t0 = 2.0, t1 = 2.8, s = "Max", d = V(0.3, 0.1, 1), dist = 4.4, ly = -0.3, fov = 42, mov = "still"},
	{n = 4, t0 = 2.8, t1 = 3.9, s = "Leo", d = V(0.85, 0.15, -0.55), dist = 7, ly = -0.8, fov = 45, mov = "in", dutch = 5},
	-- FLASHBACK: el camión rojo
	{n = 5, t0 = 3.9, t1 = 5.0, p = V(-29, 3, 91), cam = V(-14, 5, 104), fov = 50, mov = "whip"},
	{n = 6, t0 = 5.0, t1 = 6.2, p = V(-25.2, 2.8, 93.4), cam = V(-18, 4, 98.5), fov = 45, mov = "in"},
	{n = 7, t0 = 6.2, t1 = 7.6, s = "Leo", d = V(1, 0.12, 0.25), dist = 5, ly = -0.3, fov = 42, mov = "in"},
	{n = 8, t0 = 7.6, t1 = 8.9, s = "Leo", d = V(1, -0.25, 0.35), dist = 6.5, ly = -0.9, fov = 50, mov = "still", dutch = -6},
	-- NOOB Y EL CAMINO NORMAL
	{n = 9, t0 = 8.9, t1 = 10.2, s = "Noob", d = V(0.75, 0.1, -0.3), dist = 5, ly = -0.3, fov = 45, mov = "in"},
	{n = 10, t0 = 10.2, t1 = 12.0, p = R(-1, 1.5, 16), cam = R(-9, 4.5, 1), fov = 55, mov = "in"},
	{n = 11, t0 = 12.0, t1 = 13.2, s = "Leo", d = V(-0.6, 0.15, -0.8), dist = 3.6, ly = -0.3, fov = 42, mov = "still"},
	{n = 12, t0 = 13.2, t1 = 14.4, s = "Noob", d = V(-0.7, 0.35, -0.7), dist = 9, ly = -1, fov = 50, mov = "still"},
	-- ATAJO 1: LA ROCA Y EL MURO INVISIBLE
	{n = 13, t0 = 14.4, t1 = 15.2, s = "Leo", d = V(0.75, 0.1, -0.7), dist = 6, ly = -0.5, fov = 45, mov = "snap", shake = true},
	{n = 14, t0 = 15.2, t1 = 16.3, s = "Max", d = V(0.4, 0.45, -1), dist = 11, ly = -1, fov = 55, mov = "still"},
	{n = 15, t0 = 16.3, t1 = 16.9, p = R(10.4, 2.4, 9.0), cam = R(7.0, 3.2, 12.5), fov = 46, mov = "snap", shake = true},
	{n = 16, t0 = 16.9, t1 = 18.0, p = R(15, -1, 5), cam = R(25, 9, -8), fov = 55, mov = "still"},
	{n = 17, t0 = 18.0, t1 = 18.9, p = R(0, 2.7, -5), cam = R(1.5, 3.5, 1.2), fov = 48, mov = "in"},
	{n = 18, t0 = 18.9, t1 = 19.6, s = "Max", d = V(0.3, 0.1, 1), dist = 4.2, ly = -0.3, fov = 40, mov = "still"},
	-- ATAJO 2: EL PUENTE "SECRETO"
	{n = 19, t0 = 19.6, t1 = 20.6, s = "Leo", d = V(0.25, 0.1, -1), dist = 5.5, ly = -0.4, fov = 45, mov = "in"},
	{n = 20, t0 = 20.6, t1 = 22.4, p = R(13.6, 0.8, 20), cam = R(19, 5, 3), fov = 50, mov = "in"},
	{n = 21, t0 = 22.4, t1 = 23.6, s = "Max", d = V(0.15, 0.1, 1), dist = 4.3, ly = -0.3, fov = 40, mov = "in"},
	{n = 22, t0 = 23.6, t1 = 25.0, p = R(12.5, 3, 6.3), cam = R(17.5, 4.2, 0.2), fov = 48, mov = "still"},
	{n = 23, t0 = 25.0, t1 = 26.6, s = "Leo", d = V(0.94, 0.1, -0.34), dist = 4.6, ly = -0.3, fov = 40, mov = "still", dutch = 4},
	{n = 24, t0 = 26.6, t1 = 27.3, p = R(13.6, 0.6, 9.2), cam = R(17, 1.5, 9.0), fov = 50, mov = "in"},
	{n = 25, t0 = 27.3, t1 = 28.0, p = R(13.6, 2.5, 10), cam = R(20, 6, 1.5), fov = 55, mov = "snap", shake = true},
	{n = 26, t0 = 28.0, t1 = 28.6, s = "Leo", d = V(-0.6, 0.1, -0.8), dist = 4.0, ly = -0.3, fov = 38, mov = "still"},
	{n = 27, t0 = 28.6, t1 = 29.4, p = R(0, 2.7, -5), cam = R(1.2, 3.4, 1.4), fov = 48, mov = "in"},
	{n = 28, t0 = 29.4, t1 = 31.0, s = "Max", d = V(-0.2, 0.05, 1), dist = 4, ly = -0.3, fov = 40, mov = "still"},
	-- ATAJO 3: LA CINTA
	{n = 29, t0 = 31.0, t1 = 32.2, s = "Leo", d = V(-0.3, 0.12, -1), dist = 5.5, ly = -0.4, fov = 45, mov = "in"},
	{n = 30, t0 = 32.2, t1 = 33.9, p = R(-10.5, 0, 24), cam = R(-2.5, 6.5, 9.5), fov = 50, mov = "in"},
	{n = 31, t0 = 33.9, t1 = 34.6, s = "Max", d = V(1, 0.3, 0.35), dist = 8, ly = -0.8, fov = 50, mov = "still"},
	{n = 32, t0 = 34.6, t1 = 35.6, s = "Max", d = V(0, 0.1, 1), dist = 6, ly = -0.4, fov = 45, mov = "in", shake = true},
	{n = 33, t0 = 35.6, t1 = 36.6, s = "Max", d = V(0.35, 0.15, 1), dist = 6.5, ly = -0.6, fov = 46, mov = "still"},
	{n = 34, t0 = 36.6, t1 = 37.6, p = R(-10.5, -0.5, 11), cam = R(-4, 4, 14.5), fov = 55, mov = "still"},
	{n = 35, t0 = 37.6, t1 = 38.6, p = R(0, 2.5, -5), cam = R(1, 3.0, 0.8), fov = 48, mov = "in"},
	{n = 36, t0 = 38.6, t1 = 40.4, s = "Max", d = V(0.15, 0, 1), dist = 3.8, ly = -0.3, fov = 38, mov = "still", dutch = 6},
	{n = 37, t0 = 40.4, t1 = 41.8, s = "Leo", d = V(0.6, 0.1, -0.8), dist = 5, ly = -0.3, fov = 42, mov = "in"},
	{n = 38, t0 = 41.8, t1 = 43.6, s = "Leo", d = V(0.45, 0.05, -0.9), dist = 3.9, ly = -0.3, fov = 38, mov = "still"},
	-- TARJETA + META
	{n = 39, t0 = 43.6, t1 = 45.6, p = R(0, 3, 70), cam = R(-6, 6, 52), fov = 50, mov = "still"},
	{n = 40, t0 = 45.6, t1 = 47.0, p = R(0, 3, 64.5), cam = R(-3, 4.5, 78), fov = 50, mov = "in"},
	{n = 41, t0 = 47.0, t1 = 48.0, s = "NoobSilla", d = V(-0.4, 0.12, -0.9), dist = 4.5, ly = -0.2, fov = 40, mov = "in"},
	{n = 42, t0 = 48.0, t1 = 49.8, p = R(0, 3, 68.4), cam = R(3.2, 3.4, 74.5), fov = 45, mov = "still"},
	{n = 43, t0 = 49.8, t1 = 50.9, s = "Max", d = V(0.86, 0.1, 0.5), dist = 3.8, ly = -0.3, fov = 38, mov = "still"},
	{n = 44, t0 = 50.9, t1 = 52.3, s = "Leo", d = V(0.75, 0.1, 0.65), dist = 4, ly = -0.3, fov = 40, mov = "in"},
	{n = 45, t0 = 52.3, t1 = 53.6, s = "Max", d = V(0.7, 0.12, -0.7), dist = 4, ly = -0.3, fov = 42, mov = "still", dutch = 7},
	{n = 46, t0 = 53.6, t1 = 54.6, p = R(2.5, 2.6, 70.5), cam = R(-6.5, 4.5, 76), fov = 50, mov = "out"},
	{n = 47, t0 = 54.6, t1 = 57.0, s = "Max", d = V(-0.2, 0.15, -1), dist = 5, ly = -0.4, fov = 45, mov = "in"},
	{n = 48, t0 = 57.0, t1 = 60.0, p = R(0, 6, 70), cam = R(0, 5, 52), fov = 55, mov = "sube"},
}
return P
