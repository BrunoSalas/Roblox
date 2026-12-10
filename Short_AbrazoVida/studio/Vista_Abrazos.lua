-- Vista previa en edición: deja la escena en el tiempo _G.TV y pone la cámara del plano (sin giro vertical).
local RS = game:GetService("ReplicatedStorage")
local T = _G.TV or 10
local E, P = _G.EAB, _G.PAB
if not E then
	local m = RS.ShortAbrazos.Escena:Clone() m.Parent = RS.ShortAbrazos local m2 = RS.ShortAbrazos.Planos:Clone() m2.Parent = RS.ShortAbrazos
	E = require(m) P = require(m2) m:Destroy() m2:Destroy()
	_G.EAB = E _G.PAB = P
end
if not workspace:FindFirstChild("ActoresAbrazos") then E.preparar(workspace) end
for _, t in ipairs({math.max(0, T - 0.5), T}) do E.aplicar(t) end
E.parpadear(T) E.ponerCaras(T)
if _G.LUZ then E.luz(T) end
local pos, obj, fov, sp = P.camara(T, E)
local c = workspace.CurrentCamera c.CameraType = Enum.CameraType.Scriptable
c.CFrame = CFrame.lookAt(pos, obj) * CFrame.Angles(0, 0, math.rad(sp.dutch or 0)) c.FieldOfView = fov
game:GetService("Selection"):Set({})
print("VISTA t=" .. T .. " plano " .. sp.n)
return true
