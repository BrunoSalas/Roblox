-- Planos de "Cuando tienes Ctrl+Z en la vida real" (ModuleScript en ReplicatedStorage/ShortCtrlZ/Planos)
-- s = foco (Max, Leo, Noob, Tecla, Gafas) + d (dirección hacia la cámara) + dist; o p = punto + cam = posición.
-- mov: in / out / still / snap / whip / grua (cam -> cam2, p -> p2) / orbita (orb = {radio, alto, ang0, ang1})
local V = Vector3.new
local O = V(0, 220, -500)
local function W(x, y, z) return O + V(x, y, z) end
local P = {}
P.total = 60.0
local PAR = W(9.9, 2.7, 1.1) -- centro de la pareja Max-Leo
P.planos = {
	-- GANCHO: cae la tecla
	{t0 = 0.0, t1 = 0.8, s = "Tecla", d = V(0.35, -0.75, -0.55), dist = 4.5, fov = 50, mov = "still"},
	{t0 = 0.8, t1 = 1.4, s = "Tecla", d = V(0.75, 0.3, 0.6), dist = 4.2, ly = 0.2, fov = 48, mov = "snap", shake = true},
	{t0 = 1.4, t1 = 2.6, s = "Max", d = V(0.95, 0.12, -0.35), dist = 4.6, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 2.6, t1 = 3.9, p = W(10.9, 1.6, -0.9), cam = W(14.2, 3.6, -3.6), fov = 48, mov = "in"},
	-- LLEGA EL CAMIÓN
	{t0 = 3.9, t1 = 5.2, p = W(5, 2.4, -14), cam = W(12.5, 3.4, 7.5), fov = 46, mov = "in"},
	{t0 = 5.2, t1 = 6.9, s = "Max", d = V(-1, 0.1, 0.25), dist = 4.4, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 6.9, t1 = 8.0, s = "Max", d = V(-0.6, 0.22, -0.7), dist = 3.6, ly = -0.2, fov = 40, mov = "still", dutch = 5},
	{t0 = 8.0, t1 = 8.8, s = "Leo", d = V(1, 0.12, 0.55), dist = 6.5, ly = -0.8, fov = 48, mov = "out"},
	{t0 = 8.8, t1 = 9.6, s = "Max", d = V(0.3, 0.06, 1), dist = 4.0, ly = -0.3, fov = 40, mov = "still"},
	-- INTENTO 1
	{t0 = 9.6, t1 = 10.4, p = PAR, cam = W(17.5, 3.6, 1.0), fov = 48, mov = "in"},
	{t0 = 10.4, t1 = 10.9, p = W(9.9, 3.9, 1.7), cam = W(15.6, 4.4, 1.2), fov = 44, mov = "in"},
	{t0 = 10.9, t1 = 11.6, s = "Leo", d = V(0.9, 0.1, -0.45), dist = 4.5, ly = -0.2, fov = 44, mov = "snap", shake = true},
	{t0 = 11.6, t1 = 12.2, s = "Gafas", d = V(-0.85, 0.15, -0.5), dist = 5.5, fov = 44, mov = "in"},
	{t0 = 12.2, t1 = 12.6, s = "Max", d = V(0.5, 0.1, 1), dist = 3.8, ly = -0.3, fov = 40, mov = "still", dutch = 5},
	{t0 = 12.6, t1 = 13.0, s = "Tecla", d = V(0.35, 0.9, 0.55), dist = 2.8, fov = 46, mov = "snap"},
	{t0 = 13.0, t1 = 13.7, p = W(9.6, 2.5, 0.9), cam = W(17.2, 3.8, -3.0), fov = 50, mov = "still", shake = true},
	-- INTENTO 2
	{t0 = 13.7, t1 = 14.7, p = W(9.4, 2.6, -0.5), cam = W(16.5, 4.0, -6.5), fov = 48, mov = "in"},
	{t0 = 14.7, t1 = 16.0, s = "Max", d = V(0.8, 0.1, 0.6), dist = 5.2, ly = -0.4, fov = 44, mov = "in"},
	{t0 = 16.0, t1 = 16.7, p = W(7.0, 1.6, -2.6), cam = W(15.5, 4.5, -10.5), fov = 50, mov = "still"},
	{t0 = 16.7, t1 = 17.2, p = W(5.2, 0.6, -2.6), cam = W(5.8, 8.5, -0.8), fov = 50, mov = "snap", shake = true},
	{t0 = 17.2, t1 = 17.6, s = "Tecla", d = V(0.25, 1, 0.35), dist = 2.8, fov = 46, mov = "snap"},
	{t0 = 17.6, t1 = 18.3, p = W(7.5, 2.0, -1.5), cam = W(16, 4.2, -8.5), fov = 50, mov = "still", shake = true},
	-- INTENTO 3
	{t0 = 18.3, t1 = 19.0, p = W(10.4, 2.7, 1.1), cam = W(4.6, 3.5, 11.5), fov = 48, mov = "in"},
	{t0 = 19.0, t1 = 20.4, p = PAR, cam = W(17.6, 3.2, 1.55), fov = 46, mov = "still"},
	{t0 = 20.4, t1 = 21.6, s = "Leo", d = V(-0.3, 0.06, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "still"},
	{t0 = 21.6, t1 = 23.3, s = "Leo", d = V(-0.4, 0.1, -1), dist = 3.8, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 23.3, t1 = 24.0, s = "Max", d = V(0.4, 0.05, 1), dist = 3.6, ly = -0.3, fov = 40, mov = "still", dutch = -6},
	{t0 = 24.0, t1 = 24.4, s = "Tecla", d = V(-0.3, 1, 0.5), dist = 2.6, fov = 46, mov = "snap", shake = true},
	{t0 = 24.4, t1 = 25.1, p = W(9.8, 2.5, 1.0), cam = W(16.8, 3.6, 6.5), fov = 50, mov = "still", shake = true},
	-- MONTAJE
	{t0 = 25.1, t1 = 27.3, p = W(9.9, 2.8, 1.1), cam = W(16.2, 3.7, -1.8), fov = 52, mov = "in"},
	{t0 = 27.3, t1 = 29.5, p = W(9.9, 2.3, 1.1), cam = W(16.6, 3.3, 4.2), fov = 50, mov = "still"},
	{t0 = 29.5, t1 = 30.6, s = "Max", d = V(0.7, 0.1, 0.9), dist = 4.4, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 30.6, t1 = 31.7, s = "Noob", d = V(1, 0.12, -0.35), dist = 6, ly = -0.4, fov = 44, mov = "in"},
	{t0 = 31.7, t1 = 34.0, p = W(9.9, 2.7, 1.3), cam = W(16.5, 3.5, -2.0), fov = 50, mov = "in"},
	-- UNDO #27
	{t0 = 34.0, t1 = 35.2, p = PAR, mov = "orbita", orb = {6.8, 0.6, 20, 60}, fov = 46},
	{t0 = 35.2, t1 = 37.0, s = "Max", d = V(0.5, 0.08, 1), dist = 4.2, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 37.0, t1 = 38.6, p = W(8.7, 3.4, 1.6), cam = W(14.5, 3.7, 1.6), fov = 40, mov = "in"},
	{t0 = 38.6, t1 = 41.2, s = "Leo", d = V(-0.4, 0.08, -1), dist = 4.2, ly = -0.3, fov = 40, mov = "in"},
	-- REVELACIÓN
	{t0 = 41.2, t1 = 44.8, p = PAR, cam = W(14.5, 4.0, -1.0), p2 = W(3.5, 0, 5), cam2 = W(17, 30, 4.5), fov = 46, fov2 = 52, mov = "grua"},
	{t0 = 44.8, t1 = 47.2, s = "Leo", d = V(-0.5, 0.15, 1), dist = 4.5, ly = -0.3, fov = 42, mov = "in"},
	{t0 = 47.2, t1 = 47.8, s = "Max", d = V(0.5, 0.05, 1), dist = 3.4, ly = -0.3, fov = 40, mov = "snap", dutch = 8},
	{t0 = 47.8, t1 = 49.4, p = W(10.9, 2.4, 0.8), cam = W(14.0, 5.0, -1.8), fov = 48, mov = "still", shake = true},
	{t0 = 49.4, t1 = 50.5, p = PAR, cam = W(17.2, 3.3, 1.55), fov = 46, mov = "still"},
	{t0 = 50.5, t1 = 52.4, s = "Max", d = V(0.35, 0.05, 1), dist = 3.8, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 52.4, t1 = 54.0, s = "Leo", d = V(-0.35, 0.08, -1), dist = 4.0, ly = -0.3, fov = 40, mov = "in"},
	{t0 = 54.0, t1 = 56.2, p = PAR, cam = W(17.5, 3.6, 1.0), fov = 46, mov = "in"},
	{t0 = 56.2, t1 = 60.0, p = PAR, cam = W(19, 5, -4), p2 = W(8, 2, 6), cam2 = W(26, 15, -14), fov = 48, mov = "grua"},
}
for i, x in ipairs(P.planos) do x.n = i end
return P
