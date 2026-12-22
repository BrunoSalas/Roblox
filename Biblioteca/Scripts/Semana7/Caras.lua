-- Caras animadas dibujadas con código (ModuleScript en ReplicatedStorage/Ep01/Caras)
-- Caras.crear(modelo) dibuja ojos, cejas y boca sobre la cabeza; Caras.poner(modelo, "feliz") cambia la expresión.
local Caras = {}
local OSC = Color3.fromRGB(35, 25, 25)
local E = {
	feliz = {ojo = {0.12, 0.2}, brillo = true, ceja = {0.2, 0}, boca = {0.36, 0.2, true, 0}},
	normal = {ojo = {0.11, 0.24}, brillo = true, ceja = {0.2, 0}, boca = {0.26, 0.14, true, 0}},
	sorpresa = {ojo = {0.15, 0.32}, brillo = true, ceja = {0.11, 0}, boca = {0.16, 0.2, false, 0}},
	sospecha = {ojo = {0.13, 0.2}, brillo = false, ceja = {0.24, 12}, boca = {0.2, 0.05, false, 8}},
	preocupado = {ojo = {0.12, 0.24}, brillo = true, ceja = {0.17, -16}, boca = {0.2, 0.06, false, -6}},
	miedo = {ojo = {0.15, 0.3}, brillo = true, ceja = {0.12, -18}, boca = {0.24, 0.16, false, 0}},
	decidido = {ojo = {0.12, 0.2}, brillo = true, ceja = {0.24, 14}, boca = {0.28, 0.1, true, 0}},
}

local function f(parent, name, pos, size, color, round)
	local x = Instance.new("Frame")
	x.Name = name x.AnchorPoint = Vector2.new(0.5, 0.5) x.Position = pos x.Size = size
	x.BackgroundColor3 = color x.BorderSizePixel = 0 x.Parent = parent
	if round then local c = Instance.new("UICorner") c.CornerRadius = UDim.new(round, 0) c.Parent = x end
	return x
end

function Caras.crear(m)
	local head = m:FindFirstChild("Head") if not head then return end
	for _, d in ipairs(head:GetChildren()) do if d:IsA("Decal") then d.Transparency = 1 end end
	local viejo = m:FindFirstChild("CaraPlano") if viejo then viejo:Destroy() end
	local r6 = m:FindFirstChild("Torso") ~= nil
	local w = r6 and 1.15 or head.Size.Y * 0.95
	local off = r6 and 0.64 or (head.Size.Z / 2 + 0.03)
	local plano = Instance.new("Part")
	plano.Name = "CaraPlano" plano.Size = Vector3.new(w, w, 0.05) plano.Transparency = 1
	plano.CanCollide = false plano.CanQuery = false plano.CanTouch = false plano.Massless = true plano.Anchored = false plano.CastShadow = false
	plano.CFrame = head.CFrame * CFrame.new(0, 0, -off)
	plano.Parent = m
	local wc = Instance.new("WeldConstraint") wc.Part0 = head wc.Part1 = plano wc.Parent = plano
	local sg = Instance.new("SurfaceGui") sg.Name = "Cara" sg.Face = Enum.NormalId.Front sg.CanvasSize = Vector2.new(200, 200) sg.LightInfluence = 1 sg.Parent = plano
	local R = Instance.new("Frame") R.Name = "R" R.Size = UDim2.fromScale(1, 1) R.BackgroundTransparency = 1 R.Parent = sg
	f(R, "OjoI", UDim2.fromScale(0.33, 0.42), UDim2.fromScale(0.12, 0.26), OSC, 0.5)
	f(R, "OjoD", UDim2.fromScale(0.67, 0.42), UDim2.fromScale(0.12, 0.26), OSC, 0.5)
	f(R, "BrilloI", UDim2.fromScale(0.35, 0.36), UDim2.fromScale(0.04, 0.06), Color3.new(1, 1, 1), 0.5)
	f(R, "BrilloD", UDim2.fromScale(0.69, 0.36), UDim2.fromScale(0.04, 0.06), Color3.new(1, 1, 1), 0.5)
	f(R, "CejaI", UDim2.fromScale(0.33, 0.2), UDim2.fromScale(0.18, 0.05), OSC, 0.5)
	f(R, "CejaD", UDim2.fromScale(0.67, 0.2), UDim2.fromScale(0.18, 0.05), OSC, 0.5)
	local boca = f(R, "Boca", UDim2.fromScale(0.5, 0.72), UDim2.fromScale(0.34, 0.16), OSC, 0.5)
	f(boca, "Tapa", UDim2.fromScale(0.5, 0.18), UDim2.fromScale(1.2, 0.66), head.Color, nil)
	Caras.poner(m, "feliz")
	return sg
end

function Caras.poner(m, expr)
	local plano = m:FindFirstChild("CaraPlano") if not plano then return end
	local R = plano.Cara.R
	local e = E[expr] or E.feliz
	m:SetAttribute("Expr", expr)
	local ow, oh = e.ojo[1], e.ojo[2]
	local ohI = (expr == "sospecha") and 0.07 or oh
	R.OjoI.Size = UDim2.fromScale(ow, ohI) R.OjoD.Size = UDim2.fromScale(ow, oh)
	R.BrilloI.Visible = e.brillo and ohI > 0.12 R.BrilloD.Visible = e.brillo and oh > 0.12
	local cy, cr = e.ceja[1], e.ceja[2]
	R.CejaI.Position = UDim2.fromScale(0.33, cy)
	R.CejaD.Position = UDim2.fromScale(0.67, (expr == "sospecha") and cy - 0.1 or cy)
	R.CejaI.Rotation = cr R.CejaD.Rotation = (expr == "sospecha") and -6 or -cr
	local b = e.boca
	R.Boca.Size = UDim2.fromScale(b[1], b[2]) R.Boca.Rotation = b[4] R.Boca.Tapa.Visible = b[3]
end

function Caras.parpadear(m, cerrado)
	local plano = m:FindFirstChild("CaraPlano") if not plano then return end
	local R = plano.Cara.R
	if cerrado then
		R.OjoI.Size = UDim2.fromScale(R.OjoI.Size.X.Scale, 0.03) R.OjoD.Size = UDim2.fromScale(R.OjoD.Size.X.Scale, 0.03)
		R.BrilloI.Visible = false R.BrilloD.Visible = false
	else
		Caras.poner(m, m:GetAttribute("Expr") or "feliz")
	end
end

return Caras
