local C3=Color3.fromRGB local V=Vector3.new local M=game:GetService("ServerStorage").Reparto.Max
local COAT,COAT2,HAT,SKIN,HAIR=C3(124,84,58),C3(84,56,40),C3(132,90,60),C3(240,196,156),C3(110,70,42)
for _,n in ipairs({"Torso","Left Arm","Right Arm"}) do M[n].Color=COAT end
M.Head.Color=SKIN
local bc=M:FindFirstChildOfClass("BodyColors") if bc then bc.TorsoColor3=COAT bc.LeftArmColor3=COAT bc.RightArmColor3=COAT bc.HeadColor3=SKIN end
local function sz(n,s,off) local p=M:FindFirstChild("Ropa_"..n) if not p then return end local w=p:FindFirstChildOfClass("WeldConstraint") local b=w.Part0 w:Destroy() p.Size=s if off then p.CFrame=b.CFrame*off end local nw=Instance.new("WeldConstraint") nw.Part0=b nw.Part1=p nw.Parent=p end
local VERT=CFrame.Angles(0,0,math.pi/2) local H=CFrame.new(0,0.04,0.02)*CFrame.Angles(math.rad(-6),0,0)
sz("CopaSombrero",V(0.55,1.38,1.38),H*CFrame.new(0,0.97,0)*VERT)
sz("Cinta",V(0.2,1.43,1.43),H*CFrame.new(0,0.8,0)*VERT)
sz("Pliegue",V(0.9,0.12,0.2),H*CFrame.new(0,1.22,0))
sz("AlaSombrero",V(0.12,2.4,2.4),H*CFrame.new(0,0.68,0)*VERT)
sz("PeloLadoI",V(0.2,0.75,1.1),CFrame.new(-0.68,0.18,0.06)) sz("PeloLadoD",V(0.2,0.75,1.1),CFrame.new(0.68,0.18,0.06))
for _,d in ipairs(M:GetChildren()) do if d:IsA("BasePart") then
	if d.Name=="Ropa_Mano" then d.Color=SKIN end
	if d.Name:find("^Ropa_Pelo") or d.Name:find("^Ropa_Fleco") then d.Color=HAIR end
	if d.Name=="Ropa_Faldon" then d.Color=COAT end
	if d.Name=="Ropa_SolapaI" or d.Name=="Ropa_SolapaD" or d.Name=="Ropa_Puno" or d.Name=="Ropa_FaldonBorde" or d.Name=="Ropa_CuelloAtras" then d.Color=COAT2 end
	if d.Name=="Ropa_AlaSombrero" or d.Name=="Ropa_CopaSombrero" then d.Color=HAT end
end end
local O=V(0,70,0) local vit=workspace:FindFirstChild("VitrinaMax") if vit then vit:Destroy() end
vit=M:Clone() vit.Name="VitrinaMax" for _,p in ipairs(vit:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true end end
vit:PivotTo(CFrame.new(O+V(0,3.0,-8))) vit.Parent=workspace
workspace.CurrentCamera.CFrame=CFrame.lookAt(O+V(2,4.8,-13.2),O+V(0,3.9,-8))
print("C1b OK")
