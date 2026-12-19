-- Vista previa en edición: deja la escena en el tiempo _G.TV y pone la cámara del plano (sin giro vertical). Borrar con _G.LIMPIAR.
local RS = game:GetService("ReplicatedStorage")
local T = _G.TV or 10
local E, P = _G.EDER, _G.PDER
if not E then
	local F = RS.ShortDER
	local m = F.Escena:Clone() m.Parent = F local m2 = F.Planos:Clone() m2.Parent = F
	E = require(m) P = require(m2) m:Destroy() m2:Destroy()
	_G.EDER = E _G.PDER = P
end
if not workspace:FindFirstChild("ActoresDER") then E.preparar(workspace) end
for _, t in ipairs({math.max(0, T - 0.5), T}) do E.aplicar(t) end
E.parpadear(T) E.ponerCaras(T)
local pos, obj, fov, sp = P.camara(T, E)
local c = workspace.CurrentCamera c.CameraType = Enum.CameraType.Scriptable
c.CFrame = CFrame.lookAt(pos, obj) * CFrame.Angles(0, 0, math.rad(sp.dutch or 0)) c.FieldOfView = fov
game:GetService("Selection"):Set({})
print("VISTA t=" .. T .. " plano " .. sp.n)
return true
