-- Planos del short "La piscina que escucha" (ModuleScript en ReplicatedStorage/ShortPiscina/Planos)
-- s = actor o prop (cabeza / pivote), d = dirección sujeto→cámara, dist, ly = ajuste de altura del objetivo
-- p = punto fijo, cam = posición fija de cámara. mov: snap | in | out | still | whip. sky = sube al final.
local V = Vector3.new
local P = {}
P.total = 56.0
P.planos = {
	-- 1 llegada y el cartel
	{n = 1, t0 = 0.0, t1 = 0.6, s = "Max", d = V(0.3, -0.15, 1), dist = 12, ly = -1, fov = 60, mov = "snap"},
	{n = 2, t0 = 0.6, t1 = 1.5, s = "Max", d = V(0.7, 0.15, 1), dist = 7, ly = -1, fov = 48, mov = "in"},
	{n = 3, t0 = 1.5, t1 = 2.2, p = V(51.5, 6.2, 104.4), cam = V(53.5, 6.3, 100.6), fov = 45, mov = "in"},
	{n = 4, t0 = 2.2, t1 = 2.9, s = "Max", d = V(0.15, 0.05, 1), dist = 3.4, ly = -0.2, fov = 40, mov = "still"},
	-- 2 la piscina y la regla
	{n = 5, t0 = 2.9, t1 = 4.0, p = V(57, 0, 130), cam = V(40, 14, 100), fov = 58, mov = "out"},
	{n = 6, t0 = 4.0, t1 = 5.0, s = "Max", d = V(-0.8, 0.25, 0.6), dist = 6, ly = -0.8, fov = 45, mov = "in"},
	{n = 7, t0 = 5.0, t1 = 6.0, p = V(56, -0.2, 129), cam = V(60, 3.5, 121), fov = 45, mov = "in"},
	{n = 8, t0 = 6.0, t1 = 7.0, s = "Max", d = V(0.15, 0, 1), dist = 3.5, ly = -0.2, fov = 40, mov = "still"},
	{n = 9, t0 = 7.0, t1 = 7.8, s = "Max", d = V(0.8, 0.1, 0.55), dist = 5, ly = -3.2, fov = 42, mov = "snap"},
	{n = 10, t0 = 7.8, t1 = 8.7, p = V(56, -0.2, 110), cam = V(57, 13, 102), fov = 50, mov = "still", dutch = 5},
	{n = 11, t0 = 8.7, t1 = 10.0, s = "Max", d = V(0.15, 0.05, 1), dist = 3.6, ly = -0.2, fov = 38, mov = "still"},
	-- 3 de puntillas
	{n = 12, t0 = 10.0, t1 = 10.8, s = "Max", d = V(-0.9, 0.3, 0.3), dist = 7, ly = -1, fov = 45, mov = "in"},
	{n = 13, t0 = 10.8, t1 = 11.8, p = V(55, 0.8, 108.5), cam = V(60, 3.2, 112.5), fov = 45, mov = "snap"},
	{n = 14, t0 = 11.8, t1 = 12.8, s = "Max", d = V(0.2, 0.1, 1), dist = 4, ly = -0.5, fov = 40, mov = "in"},
	{n = 15, t0 = 12.8, t1 = 13.8, s = "Max", d = V(0.05, 1, 0.08), dist = 15, ly = -2, fov = 50, mov = "still"},
	{n = 16, t0 = 13.8, t1 = 14.8, s = "Max", d = V(0.9, 0.05, -0.3), dist = 6, ly = -1, fov = 45, mov = "in"},
	{n = 17, t0 = 14.8, t1 = 16.2, s = "Max", d = V(-0.4, 0.2, -0.9), dist = 9, ly = -1, fov = 50, mov = "out"},
	{n = 18, t0 = 16.2, t1 = 17.0, p = V(57.5, 0.6, 122), cam = V(60.5, 2.6, 118.5), fov = 45, mov = "snap"},
	{n = 19, t0 = 17.0, t1 = 17.8, s = "Max", d = V(0.1, 0.05, 1), dist = 3.6, ly = -0.2, fov = 38, mov = "snap", shake = true},
	{n = 20, t0 = 17.8, t1 = 18.8, p = V(57, -0.2, 122), cam = V(64, 11, 113), fov = 50, mov = "still", dutch = -6},
	{n = 21, t0 = 18.8, t1 = 20.0, s = "Max", d = V(0.85, 0.1, 0.5), dist = 6, ly = -0.8, fov = 45, mov = "in"},
	-- 4 la pluma y el estornudo
	{n = 22, t0 = 20.0, t1 = 21.2, s = "Pluma", d = V(0.6, 0.2, 0.8), dist = 4, fov = 42, mov = "still"},
	{n = 23, t0 = 21.2, t1 = 22.4, s = "Max", d = V(0.6, 0.05, 0.8), dist = 3.8, ly = -0.2, fov = 40, mov = "in"},
	{n = 24, t0 = 22.4, t1 = 23.4, s = "Max", d = V(0.25, 0, 1), dist = 3.0, ly = 0, fov = 38, mov = "still"},
	{n = 25, t0 = 23.4, t1 = 24.6, s = "Max", d = V(-0.2, 0.05, 1), dist = 3.2, ly = -0.2, fov = 40, mov = "in"},
	{n = 26, t0 = 24.6, t1 = 25.6, s = "Max", d = V(0.7, -0.25, 0.7), dist = 4, ly = -0.3, fov = 40, mov = "in", dutch = 6},
	{n = 27, t0 = 25.6, t1 = 26.6, s = "Max", d = V(0.1, 0, 1), dist = 3.2, ly = 0, fov = 38, mov = "in", dutch = -7},
	{n = 28, t0 = 26.6, t1 = 27.4, s = "Max", d = V(0.05, 0, 1), dist = 2.8, ly = 0, fov = 36, mov = "still"},
	{n = 29, t0 = 27.4, t1 = 28.1, s = "Max", d = V(-0.9, 0.2, 0.4), dist = 9, ly = -1, fov = 50, mov = "snap", shake = true},
	{n = 30, t0 = 28.1, t1 = 29.0, p = V(55.5, 0, 129), cam = V(65, 8, 119), fov = 50, mov = "still", shake = true},
	-- 5 los ojos
	{n = 31, t0 = 29.0, t1 = 30.2, s = "Max", d = V(0.1, 0.15, -1), dist = 4.5, ly = -0.3, fov = 42, mov = "in"},
	{n = 32, t0 = 30.2, t1 = 31.4, p = V(56, -0.2, 129), cam = V(56.5, 19, 124), fov = 50, mov = "still"},
	{n = 33, t0 = 31.4, t1 = 32.6, s = "Pato", d = V(0.35, 0.7, -1), dist = 16, ly = 6, fov = 50, mov = "in"},
	{n = 34, t0 = 32.6, t1 = 33.4, s = "Max", d = V(-0.45, 0.12, -1), dist = 6, ly = 0.3, fov = 45, mov = "still"},
	{n = 35, t0 = 33.4, t1 = 34.2, s = "Max", d = V(0.7, 0.1, -0.7), dist = 4, ly = -0.2, fov = 42, mov = "in"},
	{n = 36, t0 = 34.2, t1 = 35.4, p = V(54, 0.3, 132.4), cam = V(56.8, 2.4, 126.2), fov = 45, mov = "in"},
	{n = 37, t0 = 35.4, t1 = 36.2, p = V(54, 0.4, 132.4), cam = V(50.5, 1.4, 127.8), fov = 42, mov = "still"},
	{n = 38, t0 = 36.2, t1 = 37.2, s = "Max", d = V(0.2, 0.05, 1), dist = 3.2, ly = 0, fov = 38, mov = "snap"},
	{n = 39, t0 = 37.2, t1 = 38.0, p = V(54, 0.4, 132.4), cam = V(58.5, 2, 128), fov = 42, mov = "in", dutch = 8},
	-- 6 el patito
	{n = 40, t0 = 38.0, t1 = 39.3, s = "Pato", d = V(0.35, -0.1, -1), dist = 22, ly = 4, fov = 55, mov = "out", shake = true},
	{n = 41, t0 = 39.3, t1 = 40.0, s = "Pato", d = V(0.2, 0.05, -1), dist = 12, ly = 6.5, fov = 45, mov = "snap"},
	{n = 42, t0 = 40.0, t1 = 40.9, s = "Max", d = V(0.3, 0.1, 1), dist = 3.6, ly = -0.2, fov = 40, mov = "in"},
	{n = 43, t0 = 40.9, t1 = 41.4, s = "Pato", d = V(0.6, 0.1, -0.8), dist = 16, ly = 4, fov = 50, mov = "snap", shake = true},
	{n = 44, t0 = 41.4, t1 = 42.6, s = "Max", d = V(0.9, 0.2, -0.4), dist = 11, ly = 0, fov = 50, mov = "still"},
	{n = 45, t0 = 42.6, t1 = 43.6, s = "Max", d = V(0.3, -0.8, 0.5), dist = 12, ly = 0, fov = 55, mov = "out"},
	-- 7 aterrizaje y respawn
	{n = 46, t0 = 43.6, t1 = 44.4, p = V(56, 0.6, 153), cam = V(63, 5.5, 145), fov = 50, mov = "snap"},
	{n = 47, t0 = 44.4, t1 = 45.6, p = V(56, 1.5, 153.5), cam = V(60.5, 4.5, 146.5), fov = 50, mov = "still", shake = true},
	{n = 48, t0 = 45.6, t1 = 46.4, s = "Max", d = V(0.3, 0.15, -1), dist = 6, ly = -0.8, fov = 45, mov = "in"},
	{n = 49, t0 = 46.4, t1 = 47.0, s = "Max", d = V(0.1, 0.05, -1), dist = 3.2, ly = 0, fov = 38, mov = "still"},
	{n = 50, t0 = 47.0, t1 = 48.5, s = "Max", d = V(-0.25, 0.08, -1), dist = 4, ly = -0.6, fov = 40, mov = "in"},
	{n = 51, t0 = 48.5, t1 = 49.6, s = "Pato", d = V(0.5, 0.25, -1), dist = 18, ly = 5, fov = 50, mov = "in"},
	{n = 52, t0 = 49.6, t1 = 50.6, s = "Max", d = V(0.6, 0.1, -0.8), dist = 4.5, ly = -0.4, fov = 42, mov = "in"},
	{n = 53, t0 = 50.6, t1 = 52.2, p = V(55, 4, 145), cam = V(64, 8, 158.5), fov = 55, mov = "in"},
	-- 8 la pregunta
	{n = 54, t0 = 52.2, t1 = 54.0, s = "Max", d = V(0.05, 0.05, -1), dist = 3.6, ly = -0.3, fov = 40, mov = "in"},
	{n = 55, t0 = 54.0, t1 = 56.0, s = "Max", d = V(0.1, 0.35, -1), dist = 8, ly = -1, fov = 50, mov = "out", sky = true},
}
return P
