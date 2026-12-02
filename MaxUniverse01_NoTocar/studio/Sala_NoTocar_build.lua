local old=workspace:FindFirstChild('SalaNoTocar') if old then old:Destroy() end
local pt=workspace:FindFirstChild('PoseTest') if pt then pt:Destroy() end
local O=CFrame.new(2000,40,2000)
local R=Instance.new('Model') R.Name='SalaNoTocar' R.Parent=workspace
local M=Enum.Material
local function P(n,s,pos,col,mat,par)
	local p=Instance.new('Part') p.Name=n p.Size=s
	p.CFrame=O*(typeof(pos)=='CFrame' and pos or CFrame.new(pos))
	p.Color=col p.Material=mat or M.SmoothPlastic p.Anchored=true
	p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=par or R return p
end
local function CYL(n,h,d,pos,col,mat,par)
	local p=P(n,Vector3.new(h,d,d),CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2),col,mat,par)
	p.Shape=Enum.PartType.Cylinder return p
end
local function FOLDER(n) local f=Instance.new('Model') f.Name=n f.Parent=R return f end
local C3=Color3.fromRGB
local WALL,DARK,METAL,YEL=C3(206,206,200),C3(52,55,61),C3(150,155,162),C3(245,196,40)
-- floor tiles 2x2
local F=FOLDER('Piso')
for ix=-10,8,2 do for iz=-8,12,2 do
	local inTrap = ix>=-4 and ix<4 and iz>=0 and iz<6
	local inHatch = ix==4 and iz==-4
	if not inTrap and not inHatch then
		local c=((ix+iz)/2)%2==0 and C3(62,64,69) or C3(70,72,77)
		P('Baldosa',Vector3.new(2,1,2),Vector3.new(ix+1,-0.5,iz+1),c,M.SmoothPlastic,F)
	end
end end
P('Umbral',Vector3.new(5,1,1),Vector3.new(0,-0.5,14.5),METAL,M.DiamondPlate,F)
-- walls
local W=FOLDER('Paredes')
P('ParedFondo',Vector3.new(22,16,1),Vector3.new(0,7,-8.5),WALL,M.Concrete,W)
P('ParedPuertaIzq',Vector3.new(8.5,16,1),Vector3.new(-6.75,7,14.5),WALL,M.Concrete,W)
P('ParedPuertaDer',Vector3.new(8.5,16,1),Vector3.new(6.75,7,14.5),WALL,M.Concrete,W)
P('ParedPuertaSup',Vector3.new(5,7,1),Vector3.new(0,11.5,14.5),WALL,M.Concrete,W)
P('ParedIzq',Vector3.new(1,16,24),Vector3.new(-10.5,7,3),WALL,M.Concrete,W)
P('ParedDer',Vector3.new(1,16,24),Vector3.new(10.5,7,3),WALL,M.Concrete,W)
P('Techo',Vector3.new(22,1,24),Vector3.new(0,14.5,3),C3(180,182,180),M.Concrete,W)
-- dado panels + hazard band (in front of walls, not coplanar)
P('Zocalo',Vector3.new(19.9,3,0.3),Vector3.new(0,1.5,-7.83),DARK,M.Metal,W)
P('ZocaloI',Vector3.new(0.3,3,21.9),Vector3.new(-9.83,1.5,3),DARK,M.Metal,W)
P('ZocaloD',Vector3.new(0.3,3,21.9),Vector3.new(9.83,1.5,3),DARK,M.Metal,W)
P('ZocaloPI',Vector3.new(7.3,3,0.3),Vector3.new(-6.3,1.5,13.83),DARK,M.Metal,W)
P('ZocaloPD',Vector3.new(7.3,3,0.3),Vector3.new(6.3,1.5,13.83),DARK,M.Metal,W)
P('Franja',Vector3.new(19.9,0.3,0.36),Vector3.new(0,3.15,-7.8),YEL,M.SmoothPlastic,W)
P('FranjaI',Vector3.new(0.36,0.3,21.9),Vector3.new(-9.8,3.15,3),YEL,M.SmoothPlastic,W)
P('FranjaD',Vector3.new(0.36,0.3,21.9),Vector3.new(9.8,3.15,3),YEL,M.SmoothPlastic,W)
P('FranjaPI',Vector3.new(7.3,0.3,0.36),Vector3.new(-6.3,3.15,13.8),YEL,M.SmoothPlastic,W)
P('FranjaPD',Vector3.new(7.3,0.3,0.36),Vector3.new(6.3,3.15,13.8),YEL,M.SmoothPlastic,W)
-- ceiling lights
local L=FOLDER('Luces')
local n=0
for _,x in ipairs({-5,0,5}) do for _,z in ipairs({-2,8}) do n=n+1
	P('Carcasa'..n,Vector3.new(1,0.3,6),Vector3.new(x,13.85,z),DARK,M.Metal,L)
	local t=P('Tubo'..n,Vector3.new(0.45,0.16,5.6),Vector3.new(x,13.62,z),C3(225,238,255),M.Neon,L)
	t.CastShadow=false
	local s=Instance.new('SurfaceLight') s.Face=Enum.NormalId.Bottom s.Angle=110 s.Range=20 s.Brightness=1.6 s.Color=C3(218,232,255) s.Shadows=true s.Parent=t
end end
-- door frame, sliding door, vestibule
local D=FOLDER('Entrada')
P('MarcoI',Vector3.new(0.4,8.2,0.25),Vector3.new(-2.7,4.1,13.87),DARK,M.Metal,D)
P('MarcoD',Vector3.new(0.4,8.2,0.25),Vector3.new(2.7,4.1,13.87),DARK,M.Metal,D)
P('MarcoS',Vector3.new(5.8,0.4,0.25),Vector3.new(0,8.4,13.87),DARK,M.Metal,D)
local pu=FOLDER('PuertaCorrediza') pu.Parent=D
P('Hoja',Vector3.new(5,8,0.6),Vector3.new(0,4,14.5),METAL,M.Metal,pu)
P('HojaFranja',Vector3.new(5,0.5,0.08),Vector3.new(0,3.2,14.16),YEL,M.SmoothPlastic,pu)
local lp=P('LuzPuerta',Vector3.new(0.6,0.3,0.3),Vector3.new(0,9.2,13.82),C3(255,70,60),M.Neon,D) lp.CastShadow=false
P('VestPiso',Vector3.new(5,1,4),Vector3.new(0,-0.5,17),C3(58,60,64),M.SmoothPlastic,D)
P('VestI',Vector3.new(1,10,4.5),Vector3.new(-3,4,17.25),WALL,M.Concrete,D)
P('VestD',Vector3.new(1,10,4.5),Vector3.new(3,4,17.25),WALL,M.Concrete,D)
P('VestFondo',Vector3.new(7,10,1),Vector3.new(0,4,19.5),WALL,M.Concrete,D)
P('VestTecho',Vector3.new(7,1,5),Vector3.new(0,9.5,17.5),C3(180,182,180),M.Concrete,D)
local vl=P('VestLampara',Vector3.new(1.4,0.2,1.4),Vector3.new(0,8.9,17.5),C3(230,240,255),M.Neon,D)
local pl=Instance.new('PointLight') pl.Range=9 pl.Brightness=1.2 pl.Color=C3(200,220,255) pl.Parent=vl
local vapor=Instance.new('Attachment',P('Vapor',Vector3.new(0.4,0.4,0.4),Vector3.new(0,7.6,13.9),DARK,M.Metal,D)) vapor.Name='A'
-- pedestal builder
local function pedestal(name,cx,cz,s,par)
	local m=Instance.new('Model') m.Name=name m.Parent=par
	CYL('Base',0.3,2.4*s,Vector3.new(cx,0.15,cz),C3(40,42,46),M.Metal,m)
	CYL('Columna',2.6,1.6*s,Vector3.new(cx,1.6,cz),C3(232,232,228),M.SmoothPlastic,m)
	CYL('Aro',0.35,1.66*s,Vector3.new(cx,2.2,cz),YEL,M.SmoothPlastic,m)
	CYL('Plato',0.3,2.0*s,Vector3.new(cx,3.05,cz),C3(40,42,46),M.Metal,m)
	local ring=CYL('Brillo',0.06,1.3*s,Vector3.new(cx,3.23,cz),C3(255,40,40),M.Neon,m) ring.CastShadow=false
	local b=CYL('Boton',0.4,0.95*s,Vector3.new(cx,3.4,cz),C3(205,18,22),M.SmoothPlastic,m)
	b.Reflectance=0.08
	local l=Instance.new('PointLight') l.Name='Luz' l.Color=C3(255,50,40) l.Range=7 l.Brightness=1.2 l.Shadows=false l.Parent=b
	local a=Instance.new('Attachment') a.Name='Chispas' a.Position=Vector3.new(0.25,0,0) a.Parent=b
	return m
end
local B=FOLDER('Boton1')
pedestal('Pedestal',0,-1,0.75,B)
-- wall sign
local S=FOLDER('Cartel')
local panel=P('Panel',Vector3.new(9,3.6,0.3),Vector3.new(0,8.2,-7.84),C3(240,240,236),M.SmoothPlastic,S)
local function sgui(part,face,w,h,text,tcol,bg,border)
	local g=Instance.new('SurfaceGui') g.Face=face g.CanvasSize=Vector2.new(w,h) g.LightInfluence=0.35 g.Brightness=1.4 g.Parent=part
	local fr=Instance.new('Frame') fr.Size=UDim2.fromScale(1,1) fr.BackgroundColor3=border fr.BorderSizePixel=0 fr.Parent=g
	local inner=Instance.new('Frame') inner.Size=UDim2.new(1,-40,1,-40) inner.Position=UDim2.fromOffset(20,20) inner.BackgroundColor3=bg inner.BorderSizePixel=0 inner.Parent=fr
	local tl=Instance.new('TextLabel') tl.Size=UDim2.new(1,-30,1,-20) tl.Position=UDim2.fromOffset(15,10) tl.BackgroundTransparency=1 tl.Font=Enum.Font.GothamBlack tl.TextScaled=true tl.TextColor3=tcol tl.Text=text tl.Parent=inner
	return g
end
sgui(panel,Enum.NormalId.Back,900,360,'DO NOT TOUCH',C3(215,20,25),C3(245,245,240),C3(25,25,25))
local lam=P('Lampara',Vector3.new(4,0.35,1),Vector3.new(0,10.6,-7.5),DARK,M.Metal,S)
local sp=Instance.new('SpotLight') sp.Face=Enum.NormalId.Bottom sp.Angle=120 sp.Range=7 sp.Brightness=2 sp.Color=C3(255,244,225) sp.Parent=lam
-- CCTV camera in corner (attached to wall)
local cam=FOLDER('CamaraSeguridad')
P('Soporte',Vector3.new(0.3,0.3,1.0),Vector3.new(-8.6,12.4,-7.5),DARK,M.Metal,cam)
P('Cuerpo',Vector3.new(0.8,0.7,1.4),CFrame.new(-8.6,12.1,-6.6)*CFrame.Angles(-0.35,0.5,0),C3(225,225,222),M.SmoothPlastic,cam)
local led=P('LED',Vector3.new(0.15,0.15,0.15),CFrame.new(-8.6,12.1,-6.6)*CFrame.Angles(-0.35,0.5,0)*CFrame.new(0.25,0.2,-0.72),C3(255,30,30),M.Neon,cam) led.CastShadow=false
-- trapdoor (two halves, pivot at bottom outer edge)
local T=FOLDER('Trampilla')
local function half(name,x0,x1,hx)
	local m=Instance.new('Model') m.Name=name m.Parent=T
	P('Placa',Vector3.new(x1-x0,0.6,6),Vector3.new((x0+x1)/2,-0.3,3),C3(66,68,73),M.SmoothPlastic,m)
	P('Junta',Vector3.new(0.12,0.04,6),Vector3.new(hx>0 and x0+0.06 or x1-0.06,0.02,3),C3(28,28,30),M.SmoothPlastic,m)
	P('JuntaA',Vector3.new(x1-x0,0.04,0.12),Vector3.new((x0+x1)/2,0.02,0.06),C3(28,28,30),M.SmoothPlastic,m)
	P('JuntaB',Vector3.new(x1-x0,0.04,0.12),Vector3.new((x0+x1)/2,0.02,5.94),C3(28,28,30),M.SmoothPlastic,m)
	local ind=P('Indicador',Vector3.new(0.3,0.05,0.3),Vector3.new(hx>0 and x0+0.5 or x1-0.5,0.025,0.5),C3(90,20,20),M.Neon,m) ind.CastShadow=false
	m.WorldPivot=O*CFrame.new(hx,-0.6,3)
	for _,p in ipairs(m:GetChildren()) do local a=Instance.new('Attachment') a.Name='Polvo' a.Parent=p break end
	return m
end
half('PuertaA',-4,0,-4) half('PuertaB',0,4,4)
-- pit
local Z=FOLDER('Foso')
local PIT=C3(118,120,124)
P('ParedI',Vector3.new(1,9,14),Vector3.new(-4.5,-5.5,6),PIT,M.Concrete,Z)
P('ParedD',Vector3.new(1,9,14),Vector3.new(4.5,-5.5,6),PIT,M.Concrete,Z)
P('ParedFrente',Vector3.new(10,9,1),Vector3.new(0,-5.5,-0.5),PIT,M.Concrete,Z)
P('ParedFondo',Vector3.new(10,9,1),Vector3.new(0,-5.5,12.5),PIT,M.Concrete,Z)
P('PisoFoso',Vector3.new(10,1,14),Vector3.new(0,-9.5,6),C3(80,82,86),M.Concrete,Z)
local mat=P('Colchoneta',Vector3.new(7.2,1.4,8.4),Vector3.new(0,-8.3,4.4),C3(38,92,205),M.Fabric,Z)
P('Ribete',Vector3.new(7.3,0.12,8.5),Vector3.new(0,-7.9,4.4),C3(240,240,240),M.Fabric,Z)
local la=Instance.new('Attachment') la.Name='Polvo' la.Position=Vector3.new(0,0.7,-1) la.Parent=mat
local lamp2=P('LamparaFoso',Vector3.new(1,0.6,0.5),Vector3.new(0,-2.2,11.75),DARK,M.Metal,Z)
local pl2=Instance.new('PointLight') pl2.Range=14 pl2.Brightness=0.9 pl2.Color=C3(255,226,190) pl2.Shadows=true pl2.Parent=lamp2
local ps=P('CartelFoso',Vector3.new(2.8,1.9,0.25),Vector3.new(-1.6,-4.6,0.145),C3(240,240,236),M.SmoothPlastic,Z)
sgui(ps,Enum.NormalId.Back,560,380,"WE KNEW YOU'D TOUCH IT.",C3(25,25,25),C3(250,214,50),C3(25,25,25))
local tub=P('TuboFoso',Vector3.new(2.8,0.25,0.5),Vector3.new(-1.6,-3.35,0.25),DARK,M.Metal,Z)
local tn=P('TuboFosoNeon',Vector3.new(2.5,0.12,0.25),Vector3.new(-1.6,-3.53,0.3),C3(60,60,62),M.Neon,Z) tn.CastShadow=false
local sp2=Instance.new('SpotLight') sp2.Name='Luz' sp2.Face=Enum.NormalId.Bottom sp2.Angle=120 sp2.Range=6 sp2.Brightness=0 sp2.Color=C3(255,246,230) sp2.Parent=tn
-- ladder on pit front wall
local E=FOLDER('Escalera')
P('RielI',Vector3.new(0.2,10,0.2),Vector3.new(1.6,-4,0.35),METAL,M.Metal,E)
P('RielD',Vector3.new(0.2,10,0.2),Vector3.new(3.0,-4,0.35),METAL,M.Metal,E)
for y=-8.4,0.6,0.9 do P('Peldano',Vector3.new(1.4,0.15,0.15),Vector3.new(2.3,y,0.35),METAL,M.Metal,E) end
for _,y in ipairs({-8,-5,-2}) do P('Grapa',Vector3.new(0.2,0.2,0.35),Vector3.new(1.6,y,0.17),DARK,M.Metal,E) P('Grapa',Vector3.new(0.2,0.2,0.35),Vector3.new(3.0,y,0.17),DARK,M.Metal,E) end
-- hatch + hidden second pedestal
local H=FOLDER('Escotilla')
P('ShI',Vector3.new(0.3,3.6,2.6),Vector3.new(3.85,-2.8,-3),C3(45,46,50),M.Metal,H)
P('ShD',Vector3.new(0.3,3.6,2.6),Vector3.new(6.15,-2.8,-3),C3(45,46,50),M.Metal,H)
P('ShA',Vector3.new(2,3.6,0.3),Vector3.new(5,-2.8,-4.15),C3(45,46,50),M.Metal,H)
P('ShB',Vector3.new(2,3.6,0.3),Vector3.new(5,-2.8,-1.85),C3(45,46,50),M.Metal,H)
P('ShPiso',Vector3.new(2.6,0.3,2.6),Vector3.new(5,-4.45,-3),C3(45,46,50),M.Metal,H)
local glow=P('ShLuz',Vector3.new(0.3,0.1,0.3),Vector3.new(5,-4.25,-2.2),C3(255,150,40),M.Neon,H)
local gl=Instance.new('PointLight') gl.Name='Luz' gl.Range=10 gl.Brightness=0 gl.Color=C3(255,150,50) gl.Parent=glow
local va=Instance.new('Attachment') va.Name='Vapor' va.Position=Vector3.new(0,1.5,0) va.Parent=glow
local function hatchDoor(name,x0,x1,hx)
	local m=Instance.new('Model') m.Name=name m.Parent=H
	P('Placa',Vector3.new(x1-x0,0.25,2),Vector3.new((x0+x1)/2,-0.125,-3),C3(66,68,73),M.SmoothPlastic,m)
	P('Junta',Vector3.new(x1-x0,0.03,0.08),Vector3.new((x0+x1)/2,0.015,-3.96),C3(28,28,30),M.SmoothPlastic,m)
	m.WorldPivot=O*CFrame.new(hx,-0.25,-3)
end
hatchDoor('TapaA',4,5,4) hatchDoor('TapaB',5,6,6)
local P2=FOLDER('Boton2') P2.Parent=H
local plat=P('Plataforma',Vector3.new(1.96,0.3,1.96),Vector3.new(5,-0.15,-3),C3(40,42,46),M.DiamondPlate,P2)
local ped=pedestal('Pedestal',5,-3,0.6,P2)
local lab=P('Etiqueta',Vector3.new(1.1,0.62,0.12),Vector3.new(5,1.75,-3+0.48*1-0.02+0.06),YEL,M.SmoothPlastic,P2)
sgui(lab,Enum.NormalId.Back,440,250,'THIS ONE EITHER.',C3(20,20,20),C3(250,214,50),C3(20,20,20))
P2.WorldPivot=O*CFrame.new(5,0,-3)
P2:PivotTo(O*CFrame.new(5,-4,-3))
-- store copy of Max for client
local f=game.ReplicatedStorage:FindFirstChild('NoTocar') or Instance.new('Folder',game.ReplicatedStorage) f.Name='NoTocar'
if f:FindFirstChild('Max') then f.Max:Destroy() end
game.ServerStorage.Reparto.Max:Clone().Parent=f
-- disable old shoot scripts
for _,s in ipairs({game.ServerScriptService.Director_Ep01,game.ServerScriptService.Director_Boton,game.StarterPlayer.StarterPlayerScripts.Camara_Ep01,game.StarterPlayer.StarterPlayerScripts.Camara_Boton}) do s.Enabled=false end
local cnt=0 for _,d in ipairs(R:GetDescendants()) do if d:IsA('BasePart') then cnt=cnt+1 end end
print('SALA OK partes='..cnt)
local c=workspace.CurrentCamera c.CameraType=Enum.CameraType.Fixed c.FieldOfView=70
c.CFrame=CFrame.lookAt((O*CFrame.new(6,7,12)).Position,(O*CFrame.new(0,2,-2)).Position) c.Focus=O*CFrame.new(0,2,-2)
