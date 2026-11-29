-- C1: lobby flotante del botón + nuevo outfit de Max (pegar en la barra de comandos y Ejecutar)
local V=Vector3.new local C3=Color3.fromRGB local O=V(0,70,0)
local SSS=game:GetService("ServerScriptService") local SP=game:GetService("StarterPlayer").StarterPlayerScripts
local apag={} for _,c in ipairs({SSS,SP}) do for _,s in ipairs(c:GetDescendants()) do if (s:IsA("Script") or s:IsA("LocalScript")) and not s.Name:find("Boton") then s.Enabled=false table.insert(apag,s.Name) end end end
workspace.StreamingEnabled=false
local old=workspace:FindFirstChild("LobbyBoton") if old then old:Destroy() end
local L=Instance.new("Model") L.Name="LobbyBoton" L.Parent=workspace
local function F(n,par) local f=Instance.new("Folder") f.Name=n f.Parent=par or L return f end
local PISO,DEC,FLO=F("Piso"),F("Decorado"),F("Flotan")
local SM=Enum.SurfaceType.Smooth
local function P(par,n,s,cf,c,mat,sh) local x=Instance.new("Part") x.Name=n x.Size=s x.CFrame=cf x.Anchored=true x.CanCollide=true x.Color=c x.Material=mat or Enum.Material.SmoothPlastic x.TopSurface=SM x.BottomSurface=SM if sh then x.Shape=sh end x.Parent=par return x end
local function R(x,y,z) return CFrame.new(O+V(x,y,z)) end
local VERT=CFrame.Angles(0,0,math.pi/2)
local function texto(p,face,txt,col,bg,ppu,font)
	local g=Instance.new("SurfaceGui") g.Face=face g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=ppu or 50 g.LightInfluence=0.2 g.Parent=p
	local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BorderSizePixel=0 t.BackgroundColor3=bg or C3(0,0,0) t.BackgroundTransparency=bg and 0 or 1
	t.Text=txt t.TextScaled=true t.Font=font or Enum.Font.FredokaOne t.TextColor3=col t.Parent=g
	local pd=Instance.new("UIPadding") pd.PaddingLeft=UDim.new(0.05,0) pd.PaddingRight=UDim.new(0.05,0) pd.PaddingTop=UDim.new(0.1,0) pd.PaddingBottom=UDim.new(0.1,0) pd.Parent=t
	return g,t
end
-- ===== isla flotante =====
for i=-3,3 do for j=-3,3 do P(PISO,"Baldosa",V(8,1,8),R(i*8,-0.5,j*8),((i+j)%2==0) and C3(236,240,248) or C3(190,202,226)) end end
P(PISO,"Base1",V(57,4,57),R(0,-3,0),C3(110,118,140),Enum.Material.Slate)
P(PISO,"Roca1",V(48,5,48),R(0,-7,0),C3(120,98,80),Enum.Material.Rock)
P(PISO,"Roca2",V(34,5,34),R(0,-11.5,0),C3(105,85,70),Enum.Material.Rock)
P(PISO,"Roca3",V(18,5,18),R(0,-16,0),C3(95,78,64),Enum.Material.Rock)
P(PISO,"Roca4",V(8,4,8),R(0,-20,0),C3(90,74,60),Enum.Material.Rock)
for _,e in ipairs({{V(57.2,0.4,0.6),R(0,0.05,28.3)},{V(57.2,0.4,0.6),R(0,0.05,-28.3)},{V(0.6,0.4,57.2),R(28.3,0.05,0)},{V(0.6,0.4,57.2),R(-28.3,0.05,0)}}) do P(DEC,"Borde",e[1],e[2],C3(0,200,255),Enum.Material.Neon) end
-- pared del fondo con portales
P(DEC,"ParedFondo",V(57,16,1.5),R(0,8,28.9),C3(58,52,98),Enum.Material.SmoothPlastic)
P(DEC,"ParedTrim",V(57,0.5,1.7),R(0,16.1,28.9),C3(255,80,200),Enum.Material.Neon)
local cartel=P(DEC,"LetreroLobby",V(22,4.6,0.4),R(0,11.8,28),C3(30,20,60)) texto(cartel,Enum.NormalId.Front,"LOBBY",C3(255,215,40),C3(30,20,60),40)
for _,q in ipairs({{-17,"OBBY",C3(0,220,120)},{17,"PARKOUR",C3(255,140,0)}}) do
	local x,nom,col=q[1],q[2],q[3]
	P(DEC,"PortalL",V(1,9,1),R(x-3.5,4.5,27.9),col,Enum.Material.Neon) P(DEC,"PortalR",V(1,9,1),R(x+3.5,4.5,27.9),col,Enum.Material.Neon) P(DEC,"PortalT",V(8,1,1),R(x,9.5,27.9),col,Enum.Material.Neon)
	local g=P(DEC,"PortalVidrio",V(6,8.5,0.2),R(x,4.25,28.1),col,Enum.Material.ForceField) g.Transparency=0.2
	local lb=P(DEC,"PortalTexto",V(7,1.8,0.3),R(x,11,27.9),C3(20,20,30)) texto(lb,Enum.NormalId.Front,nom,col,C3(20,20,30),40)
end
-- barandas de vidrio
for _,b in ipairs({{V(0.4,2.6,50),R(-27.8,1.3,2)},{V(0.4,2.6,50),R(27.8,1.3,2)},{V(20,2.6,0.4),R(-17.5,1.3,-27.8)},{V(20,2.6,0.4),R(17.5,1.3,-27.8)}}) do
	local g=P(DEC,"Vidrio",b[1],b[2],C3(170,230,255),Enum.Material.Glass) g.Transparency=0.55
	P(DEC,"Pasamanos",V(b[1].X+0.2,0.3,b[1].Z+0.2),b[2]*CFrame.new(0,1.4,0),C3(220,225,235),Enum.Material.Metal)
end
-- spawn y banderas checkpoint
P(DEC,"Spawn",V(7,0.4,7),R(0,0.2,-19),C3(160,165,175),Enum.Material.DiamondPlate)
P(DEC,"SpawnAro",V(0.2,7.4,7.4),R(0,0.25,-19)*VERT,C3(0,255,150),Enum.Material.Neon,Enum.PartType.Cylinder)
for _,q in ipairs({{-24,-22},{24,-22},{-24,22},{24,22}}) do
	P(DEC,"Mastil",V(0.35,7,0.35),R(q[1],3.5,q[2]),C3(230,230,230),Enum.Material.Metal)
	P(DEC,"Bandera",V(0.15,2,3),R(q[1],6,q[2]+1.6*(q[2]>0 and -1 or 1)),C3(40,200,70),Enum.Material.Fabric)
	P(DEC,"BaseMastil",V(1.4,0.4,1.4),R(q[1],0.2,q[2]),C3(90,90,100),Enum.Material.Metal)
end
-- macetas con árboles en las esquinas del fondo
for _,x in ipairs({-23,23}) do
	P(DEC,"Maceta",V(5,2.4,5),R(x,1.2,22),C3(200,120,70),Enum.Material.Brick)
	P(DEC,"Tronco",V(1.2,6,1.2),R(x,5,22),C3(110,75,45),Enum.Material.Wood)
	P(DEC,"Copa",V(6.5,6.5,6.5),R(x,9.5,22),C3(70,160,60),Enum.Material.LeafyGrass,Enum.PartType.Ball)
	P(DEC,"Copa2",V(4.5,4.5,4.5),R(x+1.8,8,21),C3(80,175,70),Enum.Material.LeafyGrass,Enum.PartType.Ball)
end
-- faroles
for _,q in ipairs({{-14,-12},{14,-12},{-14,14},{14,14}}) do
	P(DEC,"Farol",V(0.5,8,0.5),R(q[1],4,q[2]),C3(40,40,50),Enum.Material.Metal)
	local f=P(DEC,"Luz",V(1.4,1.4,1.4),R(q[1],8.4,q[2]),C3(255,240,200),Enum.Material.Neon,Enum.PartType.Ball)
	local l=Instance.new("PointLight") l.Range=14 l.Brightness=1.2 l.Color=C3(255,230,190) l.Parent=f
end
-- pared del "Top Players" (Wall Guy se agarra de aquí)
local pared=P(DEC,"ParedTop",V(1,9,6),R(11,4.5,8),C3(70,60,120))
local tp=P(DEC,"TablaTop",V(0.2,6.6,5),R(10.4,5.2,8),C3(20,20,40)) texto(tp,Enum.NormalId.Left,"TOP PLAYERS\n1. ???\n2. ???\n3. ???",C3(255,220,60),C3(20,20,40),40)
P(DEC,"TopTrim",V(1.2,0.4,6.2),R(11,9.1,8),C3(255,215,40),Enum.Material.Neon)
-- ===== el botón =====
P(DEC,"PeligroAro",V(0.1,7.2,7.2),R(0,0.06,0)*VERT,C3(255,205,0),Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
P(DEC,"PeligroNegro",V(0.12,6,6),R(0,0.07,0)*VERT,C3(25,25,25),Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
P(DEC,"Pedestal",V(1.6,4,4),R(0,0.8,0)*VERT,C3(60,62,72),Enum.Material.Metal,Enum.PartType.Cylinder)
P(DEC,"PedestalAro",V(0.2,4.2,4.2),R(0,1.55,0)*VERT,C3(255,205,0),Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
local bt=P(L,"Boton",V(0.6,2.7,2.7),R(0,1.95,0)*VERT,C3(235,25,25),Enum.Material.SmoothPlastic,Enum.PartType.Cylinder) bt.Reflectance=0.15
local bl=Instance.new("PointLight") bl.Name="Luz" bl.Range=8 bl.Brightness=1.5 bl.Color=C3(255,40,40) bl.Parent=bt
for _,x in ipairs({-2.4,2.4}) do P(DEC,"PosteCartel",V(0.3,5.6,0.3),R(x,2.8,2.6),C3(200,200,210),Enum.Material.Metal) end
local cb=P(DEC,"CartelBorde",V(5.6,2,0.2),R(0,4.75,2.62),C3(220,20,20))
local c=P(L,"Cartel",V(5.3,1.7,0.25),R(0,4.75,2.5),C3(255,255,255)) texto(c,Enum.NormalId.Front,"DO NOT PRESS",C3(220,20,20),C3(255,255,255),60,Enum.Font.LuckiestGuy)
local lt=P(L,"Letrita",V(3.4,0.62,0.12),R(0,3.45,2.5),C3(15,15,15)) lt.CanCollide=false texto(lt,Enum.NormalId.Front,"RESET ALL PLAYERS",C3(255,220,40),C3(15,15,15),80,Enum.Font.GothamBlack)
lt.Transparency=1 for _,g in ipairs(lt:GetChildren()) do if g:IsA("SurfaceGui") then g.Enabled=false end end
-- ===== cosas que flotan =====
local function banca(n,cf)
	local m=Instance.new("Model") m.Name=n m.Parent=FLO
	P(m,"Asiento",V(5,0.4,1.6),cf*CFrame.new(0,1.6,0),C3(150,95,55),Enum.Material.WoodPlanks)
	P(m,"Respaldo",V(5,1.6,0.3),cf*CFrame.new(0,2.6,0.75),C3(150,95,55),Enum.Material.WoodPlanks)
	for _,x in ipairs({-2,2}) do P(m,"Pata",V(0.3,1.4,1.4),cf*CFrame.new(x,0.7,0),C3(50,50,55),Enum.Material.Metal) end
	m.PrimaryPart=m.Asiento
end
banca("Banca1",R(-15,0,4)*CFrame.Angles(0,math.rad(90),0)) banca("Banca2",R(16,0,-6)*CFrame.Angles(0,math.rad(-90),0)) banca("Banca3",R(-8,0,16)*CFrame.Angles(0,math.rad(180),0))
for k,q in ipairs({{-10,-7},{9,-11},{-18,-15}}) do
	local m=Instance.new("Model") m.Name="Cono"..k m.Parent=FLO
	P(m,"Base",V(1.6,0.2,1.6),R(q[1],0.1,q[2]),C3(255,120,0))
	P(m,"Cuerpo",V(1.8,0.9,0.9),R(q[1],0.9,q[2])*VERT,C3(255,120,0),nil,Enum.PartType.Cylinder)
	P(m,"Punta",V(0.9,0.55,0.55),R(q[1],1.7,q[2])*VERT,C3(255,255,255),nil,Enum.PartType.Cylinder) m.PrimaryPart=m.Base
end
local m=Instance.new("Model") m.Name="Basurero" m.Parent=FLO
P(m,"Tacho",V(2.4,1.8,1.8),R(19,1.2,9)*VERT,C3(40,150,80),Enum.Material.Metal,Enum.PartType.Cylinder) P(m,"Tapa",V(0.2,2,2),R(19,2.45,9)*VERT,C3(30,110,60),Enum.Material.Metal,Enum.PartType.Cylinder) m.PrimaryPart=m.Tacho
local pel=P(FLO,"Pelota",V(2.2,2.2,2.2),R(-11,1.1,-2),C3(255,70,70),nil,Enum.PartType.Ball)
local m2=Instance.new("Model") m2.Name="Globos" m2.Parent=FLO
for k,q in ipairs({{0,6.2,0,C3(255,80,200)},{0.9,5.8,0.3,C3(80,200,255)},{-0.8,5.7,-0.3,C3(255,220,40)}}) do P(m2,"Globo"..k,V(1.5,1.8,1.5),R(-20+q[1],q[2],-4+q[3]),q[4],nil,Enum.PartType.Ball) end
P(m2,"Pesa",V(0.8,0.6,0.8),R(-20,0.3,-4),C3(60,60,70),Enum.Material.Metal) P(m2,"Hilo",V(0.06,5,0.06),R(-20,3,-4),C3(240,240,240)) m2.PrimaryPart=m2.Pesa
for _,d in ipairs(L:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide=false end end

-- ===== nuevo outfit de Max (detective: fedora, bufanda morada, gabardina) =====
local M=game:GetService("ServerStorage").Reparto.Max
local quitar={} for _,d in ipairs(M:GetDescendants()) do if d:IsA("BasePart") then local n=d.Name if n=="Capucha" or n:find("Llave") or n:find("Casco") or n=="Stud" or n=="Pelo" or n=="StudPecho" or n=="Zapatilla" or n:find("^Ropa_") then table.insert(quitar,d) end end end
for _,d in ipairs(quitar) do d:Destroy() end
local COAT,COAT2,HAT,PANTS,BOOT=C3(84,57,42),C3(56,37,28),C3(98,64,44),C3(38,32,34),C3(78,50,32)
local SCARF,SCARF2,SHIRT,GOLD=C3(118,48,176),C3(150,80,210),C3(52,28,74),C3(232,182,62)
local skin=M.Head.Color
for _,n in ipairs({"Torso","Left Arm","Right Arm"}) do M[n].Color=COAT end
for _,n in ipairs({"Left Leg","Right Leg"}) do M[n].Color=PANTS end
local bc=M:FindFirstChildOfClass("BodyColors") if bc then bc.TorsoColor3=COAT bc.LeftArmColor3=COAT bc.RightArmColor3=COAT bc.LeftLegColor3=PANTS bc.RightLegColor3=PANTS bc.HeadColor3=skin end
for _,d in ipairs(M:GetChildren()) do if d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then d:Destroy() end end
local function W(parte,n,s,off,col,mat,sh)
	local b=M[parte] local x=Instance.new("Part") x.Name="Ropa_"..n x.Size=s x.Color=col x.Material=mat or Enum.Material.SmoothPlastic x.TopSurface=SM x.BottomSurface=SM
	x.CanCollide=false x.CanQuery=false x.CanTouch=false x.Massless=true x.Anchored=false x.CastShadow=true if sh then x.Shape=sh end
	x.CFrame=b.CFrame*off x.Parent=M local w=Instance.new("WeldConstraint") w.Part0=b w.Part1=x w.Parent=x return x
end
local CY=Enum.PartType.Cylinder local FAB=Enum.Material.Fabric
-- pelo castaño
W("Head","Pelo",V(1.32,0.32,1.32),CFrame.new(0,0.5,0.02),C3(92,58,36))
W("Head","PeloLadoI",V(0.14,0.6,1.05),CFrame.new(-0.66,0.22,0.08),C3(92,58,36)) W("Head","PeloLadoD",V(0.14,0.6,1.05),CFrame.new(0.66,0.22,0.08),C3(92,58,36))
W("Head","PeloNuca",V(1.3,0.85,0.16),CFrame.new(0,0.15,0.64),C3(92,58,36))
for k,x in ipairs({-0.38,0,0.38}) do W("Head","Fleco"..k,V(0.42,0.26,0.14),CFrame.new(x,0.5,-0.6)*CFrame.Angles(0,0,math.rad(x*25)),C3(92,58,36)) end
-- fedora con cinta morada
local H=CFrame.new(0,0.04,0.02)*CFrame.Angles(math.rad(-5),0,0)
W("Head","AlaSombrero",V(0.13,2.35,2.35),H*CFrame.new(0,0.66,0)*VERT,HAT,FAB,CY)
W("Head","CopaSombrero",V(0.8,1.42,1.42),H*CFrame.new(0,1.1,0)*VERT,HAT,FAB,CY)
W("Head","Cinta",V(0.24,1.47,1.47),H*CFrame.new(0,0.82,0)*VERT,SCARF,FAB,CY)
W("Head","Pliegue",V(1.0,0.1,0.22),H*CFrame.new(0,1.5,0),C3(70,45,30),FAB)
-- bufanda morada
W("Torso","Bufanda",V(2.06,0.5,1.16),CFrame.new(0,0.92,0),SCARF,FAB)
W("Torso","BufandaRollo",V(1.6,0.36,1.24),CFrame.new(0,1.12,0),SCARF2,FAB)
W("Torso","BufandaPunta",V(0.55,1.25,0.18),CFrame.new(0.45,0.2,-0.6)*CFrame.Angles(0,0,math.rad(6)),SCARF,FAB)
W("Torso","BufandaFleco",V(0.57,0.16,0.2),CFrame.new(0.52,-0.45,-0.6)*CFrame.Angles(0,0,math.rad(6)),SCARF2,FAB)
-- gabardina: camisa, solapas, botones, broche stud, cinturón
W("Torso","Camisa",V(0.6,1.45,0.05),CFrame.new(0,0.02,-0.515),SHIRT)
W("Torso","SolapaI",V(0.34,1.35,0.06),CFrame.new(-0.42,0.2,-0.53)*CFrame.Angles(0,0,math.rad(-13)),COAT2)
W("Torso","SolapaD",V(0.34,1.35,0.06),CFrame.new(0.42,0.2,-0.53)*CFrame.Angles(0,0,math.rad(13)),COAT2)
for k,y in ipairs({-0.15,-0.5}) do W("Torso","BotonOro"..k,V(0.06,0.17,0.17),CFrame.new(0.42,y,-0.54)*CFrame.Angles(0,math.pi/2,0),GOLD,Enum.Material.Metal,CY) end
W("Torso","BrocheStud",V(0.08,0.28,0.28),CFrame.new(-0.55,0.45,-0.57)*CFrame.Angles(0,math.pi/2,0),C3(248,248,248),nil,CY)
W("Torso","Cinturon",V(2.04,0.2,1.04),CFrame.new(0,-0.74,0),C3(45,30,24))
W("Torso","Hebilla",V(0.32,0.24,0.06),CFrame.new(0,-0.74,-0.53),GOLD,Enum.Material.Metal)
W("Torso","CuelloAtras",V(1.9,0.5,0.18),CFrame.new(0,1.0,0.52),COAT2)
-- mangas con puño y manos
for _,a in ipairs({"Left Arm","Right Arm"}) do
	W(a,"Puno",V(1.06,0.24,1.06),CFrame.new(0,-0.38,0),COAT2)
	W(a,"Mano",V(1.02,0.5,1.02),CFrame.new(0,-0.75,0),skin)
end
-- faldón de la gabardina sobre las piernas, pantalón oscuro y botas
for _,g in ipairs({"Left Leg","Right Leg"}) do
	W(g,"Faldon",V(1.1,1.15,1.1),CFrame.new(0,0.44,0),COAT)
	W(g,"FaldonBorde",V(1.12,0.12,1.12),CFrame.new(0,-0.12,0),COAT2)
	W(g,"Bota",V(1.08,0.55,1.18),CFrame.new(0,-0.74,-0.07),BOOT)
	W(g,"BotaCana",V(1.1,0.12,1.1),CFrame.new(0,-0.44,0),C3(60,38,25))
end
-- vitrina para revisar el look en el editor
local vit=workspace:FindFirstChild("VitrinaMax") if vit then vit:Destroy() end
vit=M:Clone() vit.Name="VitrinaMax"
for _,p in ipairs(vit:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true end end
vit:PivotTo(CFrame.new(O+V(0,3.0,-8))) vit.Parent=workspace
local cam=workspace.CurrentCamera cam.CFrame=CFrame.lookAt(O+V(3.5,4.6,-15.5),O+V(0,3.6,-8))
print("C1 OK lobby="..#L:GetDescendants().." maxRopa="..#M:GetChildren().." apagados:"..table.concat(apag,","))
