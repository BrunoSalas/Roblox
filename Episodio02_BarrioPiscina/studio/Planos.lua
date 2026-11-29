-- Planos del Ep. 2 "Max y el Barrio Piscina" (ModuleScript en ReplicatedStorage/Ep02/Planos)
local V = Vector3.new
local P = {}
P.total = 55.5
P.planos = {
	-- 1 la tormenta
	{n = 1, t0 = 0, t1 = 0.8, s = "Max", d = V(-0.95, 0.35, 0.1), dist = 13, ly = -1, fov = 55, mov = "snap"},
	{n = 2, t0 = 0.8, t1 = 2.2, s = "Max", d = V(-0.8, 0.08, 0.6), dist = 5.5, ly = -0.4, fov = 45, mov = "in"},
	{n = 3, t0 = 2.2, t1 = 3.0, s = "Max", d = V(-0.7, -0.1, -0.7), dist = 8, ly = -3.0, fov = 45, mov = "still", dutch = 5},
	{n = 4, t0 = 3.0, t1 = 3.7, s = "Max", d = V(-0.91, 0.12, 0.41), dist = 6, ly = -1.5, fov = 45, mov = "in"},
	{n = 5, t0 = 3.7, t1 = 4.4, s = "Max", d = V(-0.95, 0.05, 0.25), dist = 3.6, ly = 0.2, fov = 40, mov = "snap"},
	{n = 6, t0 = 4.4, t1 = 5.3, s = "Paraguas", d = V(-0.5, 0.35, 0.8), dist = 6, ly = 0, fov = 45, mov = "still"},
	{n = 7, t0 = 5.3, t1 = 6.2, s = "Max", d = V(-0.9, 0.04, 0.42), dist = 3.0, ly = 0.3, fov = 38, mov = "in", dutch = 6},
	-- 2 la sala con piscina
	{n = 8, t0 = 6.2, t1 = 7.4, p = V(-20, 6.5, 145), cam = V(-17, 8.5, 158.5), fov = 60, mov = "in", rain = false},
	{n = 9, t0 = 7.4, t1 = 8.6, s = "Vecino1", d = V(0.25, 0.08, 1), dist = 6, ly = -1, fov = 45, mov = "in", rain = false},
	{n = 10, t0 = 8.6, t1 = 10.0, s = "Vecino1", d = V(-0.15, 0.02, 1), dist = 3.4, ly = -0.2, fov = 38, mov = "still", rain = false},
	{n = 11, t0 = 10.0, t1 = 11.0, s = "Pez", cam = V(-17, 7.2, 143.4), ly = 0.5, fov = 45, mov = "still", rain = false},
	{n = 12, t0 = 11.0, t1 = 12.0, s = "Vecino1", d = V(0.4, 0.1, 1), dist = 4.5, ly = -0.4, fov = 42, mov = "in", rain = false},
	-- 3 el kayak
	{n = 13, t0 = 12.0, t1 = 13.0, s = "Max", d = V(-0.75, -0.25, 0.6), dist = 13, ly = -3, fov = 50, mov = "out"},
	{n = 14, t0 = 13.0, t1 = 14.2, s = "Panadera", d = V(-0.3, 0.2, 1), dist = 8, ly = -1, fov = 45, mov = "in"},
	{n = 15, t0 = 14.2, t1 = 15.4, s = "Panadera", d = V(0.6, 0.1, 0.8), dist = 4, ly = -0.3, fov = 40, mov = "in"},
	{n = 16, t0 = 15.4, t1 = 16.0, s = "Panadera", d = V(0.85, 0.05, 0.5), dist = 2.8, ly = -0.1, fov = 35, mov = "snap", shake = true},
	{n = 17, t0 = 16.0, t1 = 17.0, p = V(56.5, 4, -34.5), d = V(-0.7, 0.45, 0.6), dist = 12, fov = 50, mov = "still", shake = true},
	{n = 18, t0 = 17.0, t1 = 18.8, s = "Max", d = V(-0.9, 0.12, 0.42), dist = 3.6, ly = -0.2, fov = 40, mov = "in"},
	-- 4 los clavadistas
	{n = 19, t0 = 18.8, t1 = 19.8, s = "NinoTecho", d = V(0.25, -0.55, 1), dist = 14, ly = -2, fov = 50, mov = "in"},
	{n = 20, t0 = 19.8, t1 = 20.6, p = V(-7, 6, -41), d = V(0.35, 0.3, 1), dist = 14, fov = 55, mov = "still", lock = true},
	{n = 21, t0 = 20.6, t1 = 21.6, s = "Max", d = V(0.6, 0.1, 1), dist = 3.6, ly = 0, fov = 40, mov = "snap", shake = true},
	{n = 22, t0 = 21.6, t1 = 22.6, s = "Max", d = V(0.2, 0.05, 1), dist = 4, ly = -0.5, fov = 40, mov = "in"},
	{n = 23, t0 = 22.6, t1 = 23.6, s = "Max", d = V(-0.35, -0.6, 1), dist = 15, ly = -2, fov = 50, mov = "in", dutch = -5},
	{n = 24, t0 = 23.6, t1 = 24.6, p = V(-2, 13, -45), cam = V(16, 9, -30), fov = 55, mov = "out"},
	{n = 25, t0 = 24.6, t1 = 25.4, p = V(-2, 5, -40), cam = V(-1.6, 22, -37), fov = 50, mov = "still", dutch = 8, shake = true},
	{n = 26, t0 = 25.4, t1 = 26.2, p = V(-2, 5.3, -40), d = V(0.35, 0.55, 1), dist = 9, fov = 45, mov = "in"},
	{n = 27, t0 = 26.2, t1 = 27.8, s = "Max", d = V(0.15, 0.12, 1), dist = 4.2, ly = -0.3, fov = 40, mov = "in"},
	{n = 28, t0 = 27.8, t1 = 28.8, p = V(-17, 8.5, -33), d = V(0.85, 0.25, 0.5), dist = 13, fov = 50, mov = "in"},
	{n = 29, t0 = 28.8, t1 = 29.6, s = "Pato", d = V(0.6, 0.45, 0.6), dist = 4.2, ly = 0.3, fov = 38, mov = "snap"},
	-- 5 el taxi acuático
	{n = 30, t0 = 29.6, t1 = 30.6, s = "Moto", d = V(-0.2, 0.25, 1), dist = 14, ly = 1.5, fov = 50, mov = "in"},
	{n = 31, t0 = 30.6, t1 = 32.0, s = "Cartero", d = V(-0.9, 0.12, 0.45), dist = 5.5, ly = -0.5, fov = 42, mov = "in"},
	{n = 32, t0 = 32.0, t1 = 33.0, s = "Max", d = V(0.2, 0.1, 1), dist = 3.8, ly = -0.2, fov = 40, mov = "in"},
	{n = 33, t0 = 33.0, t1 = 34.2, s = "Dona", d = V(0.6, 0.6, -0.6), dist = 17, ly = 1, fov = 55, mov = "out"},
	{n = 34, t0 = 34.2, t1 = 35.3, s = "Max", d = V(0.5, 0.2, 0.9), dist = 6, ly = -0.8, fov = 45, mov = "in", dutch = 6},
	{n = 35, t0 = 35.3, t1 = 36.6, s = "Max", d = V(0.9, 0.25, 0.4), dist = 9, ly = 2.5, fov = 50, mov = "still"},
	{n = 36, t0 = 36.6, t1 = 37.4, s = "Panadera", d = V(0.2, 0.12, -1), dist = 6, ly = -0.8, fov = 45, mov = "in"},
	{n = 37, t0 = 37.4, t1 = 38.4, s = "Vecino2", d = V(0.9, 0.2, 0.4), dist = 7, ly = -1, fov = 45, mov = "in"},
	{n = 38, t0 = 38.4, t1 = 39.6, s = "Perro", d = V(0.9, 0.25, -0.3), dist = 6, ly = 1.5, fov = 42, mov = "in"},
	{n = 39, t0 = 39.6, t1 = 40.8, s = "Cartero", d = V(0.55, 0.1, -0.85), dist = 4.5, ly = -0.3, fov = 40, mov = "in"},
	{n = 40, t0 = 40.8, t1 = 42.0, s = "Max", d = V(0.5, 0.12, 0.9), dist = 4.5, ly = -0.5, fov = 40, mov = "in"},
	{n = 41, t0 = 42.0, t1 = 43.0, s = "Cartero", d = V(0.45, 0.05, -0.9), dist = 3.6, ly = -0.4, fov = 38, mov = "still"},
	-- 6 sale el sol
	{n = 42, t0 = 43.0, t1 = 44.4, p = V(2, 1, 58), cam = V(30, 30, 36), fov = 55, mov = "out", shake = true},
	{n = 43, t0 = 44.4, t1 = 45.3, s = "SofaFuera", d = V(0.7, 0.35, 0.65), dist = 13, ly = 2.5, fov = 50, mov = "snap"},
	{n = 44, t0 = 45.3, t1 = 46.2, s = "Max", d = V(0.6, 0.2, 0.8), dist = 6, ly = -0.8, fov = 45, mov = "in"},
	{n = 45, t0 = 46.2, t1 = 47.2, s = "Max", d = V(0.15, 0.05, -1), dist = 3.4, ly = 0.2, fov = 38, mov = "still"},
	{n = 46, t0 = 47.2, t1 = 48.2, s = "Max", d = V(-0.35, 0.1, -1), dist = 5, ly = -0.8, fov = 42, mov = "snap"},
	{n = 47, t0 = 48.2, t1 = 49.6, s = "Max", d = V(0.1, 0.05, -1), dist = 4, ly = -0.3, fov = 38, mov = "in"},
	{n = 48, t0 = 49.6, t1 = 50.9, s = "Dona", d = V(0.7, 0.5, -0.6), dist = 11, ly = 1.5, fov = 45, mov = "in"},
	{n = 49, t0 = 50.9, t1 = 52.2, s = "Max", d = V(-0.25, 0.05, -1), dist = 3.4, ly = -0.2, fov = 36, mov = "still", dutch = 5},
	{n = 50, t0 = 52.2, t1 = 53.5, s = "Max", d = V(0.2, 0.1, -1), dist = 5.5, ly = -0.8, fov = 42, mov = "in"},
	{n = 51, t0 = 53.5, t1 = 55.5, s = "Max", d = V(0.1, 0.35, -1), dist = 9, ly = -1, fov = 50, mov = "out", sky = true},
}
return P
