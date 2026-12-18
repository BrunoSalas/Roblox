-- Constructor de "Aquí tu nombre dice lo que de verdad piensas" (ModuleScript; require desde el paquete).
-- Reutiliza el set del short de los nombres (SetNOM: el sombrero horrible). Guarda los demás sets en ServerStorage.SetsGuardados.
local SS = game:GetService("ServerStorage")
local guard = SS:FindFirstChild("SetsGuardados") or Instance.new("Folder", SS)
guard.Name = "SetsGuardados"
for _, n in ipairs({"SetAFK", "SetSpawn", "SetCOR", "SetCASA"}) do
	local x = workspace:FindFirstChild(n)
	if x then local y = guard:FindFirstChild(n) if y then y:Destroy() end x.Parent = guard end
end
if not workspace:FindFirstChild("SetNOM") then
	local s = guard:FindFirstChild("SetNOM")
	assert(s, "falta SetNOM en ServerStorage.SetsGuardados")
	s.Parent = workspace
end
local FUERA = CFrame.new(0, -300, 0)
for _, p in ipairs(workspace.SetNOM.Props:GetChildren()) do if p:IsA("BasePart") then p.CFrame = FUERA end end
print("SET PIE listo")
return true
