-- Vista previa en edición (autónoma): prepara la escena, la deja en el tiempo T y pone la cámara del plano (sin giro vertical).
local T = 10.75
local RS = game:GetService("ReplicatedStorage")
local m = RS.ShortCtrlZ.Escena:Clone() m.Parent = RS.ShortCtrlZ local E = require(m) m:Destroy()
local m2 = RS.ShortCtrlZ.Planos:Clone() m2.Parent = RS.ShortCtrlZ local P = require(m2) m2:Destroy()
E.preparar(workspace)
for _, t in ipairs({T - 0.6, T}) do E.aplicar(t) end
E.ponerCaras(T)
local sp = P.planos[1] for _, x in ipairs(P.planos) do if T >= x.t0 then sp = x end end
local base
if sp.s then local f = E.focos[sp.s] base = f and f() end
base = base or sp.p
local obj = base + Vector3.new(0, sp.ly or 0, 0)
local pos
if sp.mov == "grua" then local g = math.clamp((T - sp.t0) / (sp.t1 - sp.t0), 0, 1) g = g * g * (3 - 2 * g) obj = sp.p:Lerp(sp.p2, g) pos = sp.cam:Lerp(sp.cam2, g)
elseif sp.mov == "orbita" then local a = math.rad(sp.orb[3]) pos = obj + Vector3.new(math.cos(a) * sp.orb[1], sp.orb[2], math.sin(a) * sp.orb[1])
elseif sp.cam then pos = sp.cam else pos = obj + sp.d.Unit * sp.dist end
local c = workspace.CurrentCamera c.CameraType = Enum.CameraType.Scriptable
c.CFrame = CFrame.lookAt(pos, obj) c.FieldOfView = sp.fov or 50
game:GetService("Selection"):Set({})
print("VISTA t=" .. T .. " plano " .. sp.n)
