local function rep(src, a, b) local i, j = string.find(src, a, 1, true) assert(i, 'no encontrado: ' .. a) return src:sub(1, i - 1) .. b .. src:sub(j + 1) end
local pm = game.ReplicatedStorage.ShortAtajo.Planos local q = pm.Source
q = rep(q, '{n = 11, t0 = 12.0, t1 = 13.2, s = "Leo", d = V(0.2, 0.1, -1), dist = 4.8', '{n = 11, t0 = 12.0, t1 = 13.2, s = "Leo", d = V(-0.6, 0.15, -0.8), dist = 3.6')
q = rep(q, '{n = 26, t0 = 28.0, t1 = 28.6, s = "Leo", d = V(0.1, 0.1, -1)', '{n = 26, t0 = 28.0, t1 = 28.6, s = "Leo", d = V(-0.6, 0.1, -0.8)')
q = rep(q, '{n = 33, t0 = 35.6, t1 = 36.6, p = R(-10.5, 2, 14), cam = R(-5.5, 3, 15), fov = 46, mov = "still"}', '{n = 33, t0 = 35.6, t1 = 36.6, s = "Max", d = V(0.35, 0.15, 1), dist = 6.5, ly = -0.6, fov = 46, mov = "still"}')
q = rep(q, '{n = 45, t0 = 52.3, t1 = 53.6, s = "Max", d = V(0.35, 0.1, 1), dist = 4.5', '{n = 45, t0 = 52.3, t1 = 53.6, s = "Max", d = V(0.7, 0.12, -0.7), dist = 4')
pm.Source = q local mu = workspace.ObbyAtajo.Atajos.MuroInvisible mu.Material = Enum.Material.Glass mu.Color = Color3.fromRGB(150, 225, 255) print('PARCHE3 OK', #pm.Source)
