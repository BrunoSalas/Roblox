-- Planos del short "Max at every IQ level" (ModuleScript en ReplicatedStorage/ShortIQ/Planos)
local V = Vector3.new
local O = V(0, 70, 0)
local P = {}
P.total = 35.0
P.planos = {
	{n = 1, t0 = 0, t1 = 0.8, p = O + V(0, -1, 4), cam = O + V(0.5, 40, 4.5), fov = 60, mov = "whip"},
	{n = 2, t0 = 0.8, t1 = 1.7, s = "Max", d = V(1, 0.15, 0.6), dist = 8, ly = -1, fov = 45, mov = "in"},
	{n = 3, t0 = 1.7, t1 = 2.5, p = O + V(0, -2, 12), cam = O + V(-30, 12, -20), fov = 55, mov = "out"},
	{n = 4, t0 = 2.5, t1 = 3.3, s = "Max", d = V(0.2, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "snap"},
	{n = 5, t0 = 3.3, t1 = 4.3, s = "Max", cam = O + V(1.5, 2.5, 2), ly = -1, fov = 50, mov = "in", dutch = 5},
	{n = 6, t0 = 4.3, t1 = 5.0, p = O + V(0, 0.6, -0.6), cam = O + V(2.5, 1.2, 2.5), fov = 40, mov = "snap"},
	{n = 7, t0 = 5.0, t1 = 5.9, s = "Max", d = V(1, 0.1, 0), dist = 12, ly = -1, fov = 50, mov = "whip"},
	{n = 8, t0 = 5.9, t1 = 6.8, p = O + V(0, -1, 6), cam = O + V(6, 5, -2), fov = 50, mov = "snap", shake = true},
	{n = 9, t0 = 6.8, t1 = 7.6, p = O + V(0, -1, 6), cam = O + V(2.5, 2, 1.5), fov = 38, mov = "still"},
	{n = 10, t0 = 7.6, t1 = 8.5, s = "Max", d = V(0.4, 0.1, 1), dist = 7, ly = -1, fov = 45, mov = "in"},
	{n = 11, t0 = 8.5, t1 = 9.3, s = "Max", d = V(0.3, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "snap"},
	{n = 12, t0 = 9.3, t1 = 10.2, s = "Max", cam = O + V(-10, -0.3, 3), ly = -1, fov = 55, mov = "in"},
	{n = 13, t0 = 10.2, t1 = 11.0, s = "Max", d = V(1, 0.2, 0.3), dist = 8, ly = -1, fov = 45, mov = "snap"},
	{n = 14, t0 = 11.0, t1 = 12.1, p = O + V(-4.5, 0, 12), cam = O + V(-4, 32, 12.5), fov = 50, mov = "still"},
	{n = 15, t0 = 12.1, t1 = 13.0, s = "Max", d = V(-1, 0.1, 0), dist = 10, ly = -1, fov = 50, mov = "in", dutch = 6},
	{n = 16, t0 = 13.0, t1 = 14.0, s = "Max", d = V(0.3, 0.25, 1), dist = 10, ly = -1, fov = 50, mov = "out"},
	{n = 17, t0 = 14.0, t1 = 15.0, s = "Max", d = V(0, 0.05, 1), dist = 4.5, ly = -0.4, fov = 38, mov = "in"},
	{n = 18, t0 = 15.0, t1 = 15.8, s = "Max", d = V(-0.3, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "snap"},
	{n = 19, t0 = 15.8, t1 = 16.7, s = "Max", d = V(0.6, 0.3, -1), dist = 6.5, ly = -1.6, fov = 40, mov = "in"},
	{n = 20, t0 = 16.7, t1 = 17.8, s = "Max", d = V(1, 0.1, -0.4), dist = 7, ly = -1, fov = 45, mov = "still"},
	{n = 21, t0 = 17.8, t1 = 19.4, p = O + V(6, 0, 11), cam = O + V(20, 9, -6), fov = 50, mov = "out"},
	{n = 22, t0 = 19.4, t1 = 20.8, s = "Max", d = V(1, 0.1, 0), dist = 9, ly = -1, fov = 45, mov = "in"},
	{n = 23, t0 = 20.8, t1 = 22.3, p = O + V(3, -1, 12), cam = O + V(-22, 14, 30), fov = 55, mov = "out"},
	{n = 24, t0 = 22.3, t1 = 24.0, s = "Max", d = V(0.2, 0.05, 1), dist = 6, ly = -1, fov = 42, mov = "in"},
	{n = 25, t0 = 24.0, t1 = 24.8, s = "Max", d = V(0.2, 0, 1), dist = 3.5, ly = -0.3, fov = 35, mov = "snap", shake = true},
	{n = 26, t0 = 24.8, t1 = 25.9, p = O + V(0, -1, 12), cam = O + V(0, 16, -14), fov = 55, mov = "in"},
	{n = 27, t0 = 25.9, t1 = 26.8, s = "Max", d = V(-0.3, 0.05, 1), dist = 4, ly = -0.3, fov = 36, mov = "snap"},
	{n = 28, t0 = 26.8, t1 = 28.5, p = O + V(0, -2, 12), cam = O + V(16, 18, -6), fov = 55, mov = "out", dutch = 6},
	{n = 29, t0 = 28.5, t1 = 30.2, s = "Max", d = V(0.4, 0.3, 1), dist = 9, ly = -1, fov = 45, mov = "in"},
	{n = 30, t0 = 30.2, t1 = 32.0, p = O + V(0, -3, 12), cam = O + V(0.5, 38, 12.5), fov = 55, mov = "out"},
	{n = 31, t0 = 32.0, t1 = 33.0, s = "Max", d = V(0.3, 0.1, 1), dist = 7, ly = -1, fov = 45, mov = "snap"},
	{n = 32, t0 = 33.0, t1 = 34.2, s = "Max", d = V(0.2, 0.05, 1), dist = 5, ly = -0.5, fov = 40, mov = "in"},
	{n = 33, t0 = 34.2, t1 = 35.0, p = O + V(0, -1, 4), cam = O + V(0.5, 40, 4.5), fov = 60, mov = "whip"},
}
return P
