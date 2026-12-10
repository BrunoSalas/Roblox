-- Vista previa en edición: deja la escena en el tiempo _G.TV y pone la cámara del plano (sin giro vertical).
local RS = game:GetService("ReplicatedStorage")
local T = _G.TV or 10
local E, P = _G.ESF, _G.PSF
if not E then
	local m = RS.ShortSinFreno.Escena:Clone() m.Parent = RS.ShortSinFreno local m2 = RS.ShortSinFreno.Planos:Clone() m2.Parent = RS.ShortSinFreno
	E = require(m) P = require(m2) m:Destroy() m2:Destroy()
	_G.ESF = E _G.PSF = P
end
if not workspace:FindFirstChild("ActoresSinFreno") then E.preparar(workspace) end
for _, t in ipairs({math.max(0, T - 0.5), T}) do E.aplicar(t) end
E.parpadear(T) E.ponerCaras(T)
if _G.LUZ then E.luz(T) end
local pos, obj, fov, sp = P.camara(T, E)
local c = workspace.CurrentCamera c.CameraType = Enum.CameraType.Scriptable
c.CFrame = CFrame.lookAt(pos, obj) * CFrame.Angles(0, 0, math.rad(90 + (sp.dutch or 0))) c.FieldOfView = fov
game:GetService("Selection"):Set({})
print("VISTA t=" .. T .. " plano " .. sp.n)
return true
