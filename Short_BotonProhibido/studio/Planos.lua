-- Planos del short "The Button You Should Never Press" (ModuleScript en ReplicatedStorage/ShortBoton/Planos)
local V = Vector3.new
local O = V(0, 70, 0)
local P = {}
P.total = 29.2
P.planos = {
	-- 1. THE WARNING
	{n = 1, t0 = 0.0, t1 = 0.8, p = O + V(0, 3.2, 1.2), cam = O + V(0.9, 2.9, -5.4), fov = 48, mov = "in"},
	{n = 2, t0 = 0.8, t1 = 2.6, p = O + V(0, 2.6, 0.5), cam = O + V(2.5, 5.5, -11.5), fov = 58, mov = "out"},
	{n = 3, t0 = 2.6, t1 = 3.4, s = "P2", d = V(-1, 0.08, -0.3), dist = 4.6, ly = -0.4, fov = 40, mov = "still"},
	{n = 4, t0 = 3.4, t1 = 4.0, s = "Max", d = V(0.8, 0.15, 0.35), dist = 6, ly = -1, fov = 50, mov = "in"},
	-- 2. THE TEMPTATION
	{n = 5, t0 = 4.0, t1 = 4.8, s = "Max", d = V(0.6, 0.3, 0.75), dist = 7, ly = -1, fov = 45, mov = "in"},
	{n = 6, t0 = 4.8, t1 = 5.6, s = "P1", d = V(0.9, 0.15, -0.1), dist = 4.6, ly = -0.3, fov = 40, mov = "snap", shake = true},
	{n = 7, t0 = 5.6, t1 = 6.3, s = "Max", d = V(0.75, 0.3, 0.6), dist = 4.8, ly = -0.6, fov = 45, mov = "still"},
	{n = 8, t0 = 6.3, t1 = 7.0, p = O + V(-5.6, 4.3, 0.2), cam = O + V(-1.2, 4.8, -6.4), fov = 46, mov = "in"},
	{n = 9, t0 = 7.0, t1 = 8.8, s = "Max", d = V(0.22, 0.12, 1), dist = 4.4, ly = -0.35, fov = 40, mov = "in", dutch = 5},
	{n = 10, t0 = 8.8, t1 = 9.4, p = O + V(0, 2.3, -0.8), cam = O + V(-3.0, 3.0, -0.2), fov = 42, mov = "in"},
	{n = 11, t0 = 9.4, t1 = 10.0, p = O + V(0, 2, -1.4), cam = O + V(0.4, 15, -1.9), fov = 50, mov = "snap", shake = true},
	-- 3. NOTHING HAPPENS
	{n = 12, t0 = 10.0, t1 = 11.2, p = O + V(0, 3.2, -0.5), cam = O + V(-3, 5.5, -14), fov = 52, mov = "still"},
	{n = 13, t0 = 11.2, t1 = 12.0, s = "P2", d = V(-0.3, 0.1, -1), dist = 5, ly = -0.6, fov = 45, mov = "still"},
	{n = 14, t0 = 12.0, t1 = 13.0, s = "Max", d = V(0.3, 0.55, 1), dist = 5.2, ly = -1.3, fov = 45, mov = "in"},
	{n = 15, t0 = 13.0, t1 = 14.2, s = "Max", d = V(-0.25, 0.06, 1), dist = 4, ly = -0.3, fov = 38, mov = "still"},
	{n = 16, t0 = 14.2, t1 = 15.5, s = "Max", d = V(0.25, 0.25, -1), dist = 9, ly = -1, fov = 45, mov = "out"},
	-- 4. THE REVEAL
	{n = 17, t0 = 15.5, t1 = 17.0, p = O + V(-4.6, 1.3, -1.2), cam = O + V(-1.4, 1.0, -5.6), fov = 46, mov = "in"},
	{n = 18, t0 = 17.0, t1 = 18.0, s = "WallGuy", d = V(-1, 0.3, -0.6), dist = 9, ly = -1, fov = 45, mov = "still", dutch = 8},
	{n = 19, t0 = 18.0, t1 = 19.0, s = "Spinner", d = V(-0.35, 0.1, -1), dist = 8, ly = -1, fov = 45, mov = "whip"},
	{n = 20, t0 = 19.0, t1 = 20.8, s = "P2", d = V(-0.7, -0.3, -0.7), dist = 5.5, ly = -0.4, fov = 42, mov = "in", shake = true},
	{n = 21, t0 = 20.8, t1 = 21.6, s = "Dancer", d = V(0.15, 0.1, -1), dist = 7, ly = -1, fov = 45, mov = "still"},
	{n = 22, t0 = 21.6, t1 = 23.0, p = O + V(2, 6, -2), cam = O + V(9, 2.5, -24), fov = 55, mov = "out"},
	-- 5. THE FINAL TWIST
	{n = 23, t0 = 23.0, t1 = 24.0, p = O + V(1, 7, -3), cam = O + V(11, 3, -26), fov = 55, mov = "still"},
	{n = 24, t0 = 24.0, t1 = 25.8, s = "Max", d = V(-0.36, 0.06, 0.94), dist = 4.2, ly = -0.3, fov = 40, mov = "still"},
	{n = 25, t0 = 25.8, t1 = 26.4, s = "Max", d = V(0.9, 0.08, -0.45), dist = 3.9, ly = -0.3, fov = 36, mov = "in"},
	{n = 26, t0 = 26.4, t1 = 27.2, p = O + V(0, 3.5, 2.4), cam = O + V(0.5, 3.4, -2.8), fov = 44, mov = "snap"},
	{n = 27, t0 = 27.2, t1 = 28.4, s = "Max", d = V(0.9, 0.08, -0.45), dist = 3.6, ly = -0.3, fov = 36, mov = "in", dutch = 7},
	{n = 28, t0 = 28.4, t1 = 29.2, p = O + V(0.3, 2.8, 0.2), cam = O + V(-3.6, 3.6, -5.2), fov = 52, mov = "in", shake = true},
}
return P
