-- Utilidades de Studio para la serie de Max. Pega UN bloque a la vez en la barra de comandos y pulsa Ejecutar.
-- (Biblioteca\Scripts\utilidades_studio.lua)

-- ===== 1. PARCHE SEGURO A UN SCRIPT (cambia un texto exacto y muestra el checksum) =====
local function rep(src, a, b) local i, j = string.find(src, a, 1, true) assert(i, "no encontrado: " .. a) return src:sub(1, i - 1) .. b .. src:sub(j + 1) end
local function ck(s) s = s:gsub("\r", "") local h = 0 for i = 1, #s do h = (h + string.byte(s, i)) % 1000000007 end return #s, h end
local d = game:GetService("ServerScriptService").Director_Ep01
-- d.Source = rep(d.Source, 'texto viejo', 'texto nuevo')
print("CHECK", ck(d.Source))   -- comparar con Python: len(bytes), sum(bytes) % 1000000007

-- ===== 2. ALTURA REAL DEL SUELO (debe dar 0.00 en todo el pueblo) =====
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {workspace.Terrain}
local function g(x, z) local r = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -120, 0), rp) return r and string.format("%.2f", r.Position.Y) or "-" end
print("SUELO", g(0, 0), g(20, 20), g(-40, 10), g(0, 60))

-- ===== 3. BAJAR EL CÉSPED A y=0 (un vóxel lleno bajo aire deja la superficie en +2) =====
-- Pone ocupación 0.5 en la capa [-4,0] donde arriba hay aire, dentro del radio R.
local T, R = workspace.Terrain, 172
local reg = Region3.new(Vector3.new(-R - 4, -8, -R - 4), Vector3.new(R + 4, 4, R + 4)):ExpandToGrid(4)
local mat, occ = T:ReadVoxels(reg, 4)
local n = 0
for x = 1, #mat do for z = 1, #mat[1][1] do
	local wx, wz = reg.CFrame.Position.X - reg.Size.X / 2 + (x - 0.5) * 4, reg.CFrame.Position.Z - reg.Size.Z / 2 + (z - 0.5) * 4
	if wx * wx + wz * wz <= R * R and mat[x][2][z] ~= Enum.Material.Air and occ[x][2][z] > 0.99 and occ[x][3][z] < 0.01 then occ[x][2][z] = 0.5 n = n + 1 end
end end
T:WriteVoxels(reg, 4, mat, occ) print("SUELO bajado", n)

-- ===== 4. DETECTAR SOLAPES DE OBJETOS EN EL SUELO (ignora árboles, cercas y huerto) =====
local W = workspace.Pueblo local objs = {}
local function caja(o) if o:IsA("Model") then local cf, s = o:GetBoundingBox() return cf.Position, s else return o.Position, o.Size end end
for _, o in ipairs(W:GetChildren()) do if o:IsA("Model") then table.insert(objs, o) end end
for _, o in ipairs(W.Decorado:GetDescendants()) do if (o:IsA("Model") or o:IsA("BasePart")) and (o.Parent == W.Decorado or (o.Parent:IsA("Folder") and o.Parent.Parent == W.Decorado)) then table.insert(objs, o) end end
local ok = {Arbol = 1, PosteCerca = 1, Riel = 1, Surco = 1, Verdura = 1, Banderin = 1, Cuerda = 1, Pasto = 1, Flor = 1}
local out = {}
for i = 1, #objs do for j = i + 1, #objs do local a, b = objs[i], objs[j]
	if not (ok[a.Name] and ok[b.Name]) then
		local pa, sa = caja(a) local pb, sb = caja(b)
		local ox = math.min(pa.X + sa.X / 2, pb.X + sb.X / 2) - math.max(pa.X - sa.X / 2, pb.X - sb.X / 2)
		local oz = math.min(pa.Z + sa.Z / 2, pb.Z + sb.Z / 2) - math.max(pa.Z - sa.Z / 2, pb.Z - sb.Z / 2)
		if ox > 0.3 and oz > 0.3 and pa.Y - sa.Y / 2 < 3 and pb.Y - sb.Y / 2 < 3 then table.insert(out, string.format("%s@%d,%d x %s@%d,%d", a.Name, pa.X, pa.Z, b.Name, pb.X, pb.Z)) end
	end
end end
print("SOLAPES", #out, table.concat(out, " | "))
-- Para arreglar: mueve el objeto chico (barril, caja, banca) 0.5 studs a la vez alejándolo del grande hasta que deje de solapar.

-- ===== 5. CÁMARA DE EDICIÓN A UN PUNTO (si pide confirmación, "Continuar") =====
local c = workspace.CurrentCamera c.CameraType = Enum.CameraType.Fixed
c.Focus = CFrame.new(0, 0, 20) c.CFrame = CFrame.lookAt(Vector3.new(0, 75, 45), Vector3.new(0, 0, 10))
task.wait(0.3) c.CameraType = Enum.CameraType.Custom

-- ===== 6. ¿ALGÚN ACTOR TAPA AL SUJETO? (distancias entre marcas de actores) =====
-- Revisa en el Director que ningún extra quede a menos de 4 studs de una marca del protagonista
-- ni sobre la línea cámara→sujeto de sus planos.
