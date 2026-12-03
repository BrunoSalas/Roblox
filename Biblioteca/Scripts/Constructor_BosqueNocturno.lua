-- Bosque_build (barra de comandos): bosque nocturno, campamento, ciervo "Pancho" y 4 lobos
local old=workspace:FindFirstChild('BosquePancho') if old then old:Destroy() end
local O=CFrame.new(4000,40,4000)
local R=Instance.new('Model') R.Name='BosquePancho' R.Parent=workspace
local M=Enum.Material
local V=Vector3.new
local C3=Color3.fromRGB
local CF=CFrame.new
local rng=Random.new(11)
local function P(n,s,cf,col,mat,par,shape)
	local p=Instance.new('Part') p.Name=n p.Size=s
	p.CFrame=cf p.Color=col p.Material=mat or M.SmoothPlastic p.Anchored=true
	p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
	p.CastShadow=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
	if shape then p.Shape=shape end
	p.Parent=par or R return p
end
local function L(x,y,z) return O*CF(x,y,z) end
local function FOLDER(n,par) local f=Instance.new('Model') f.Name=n f.Parent=par or R return f end
-- ===== suelo
local S=FOLDER('Suelo')
P('Pasto',V(420,2,420),L(0,-1,0),C3(38,58,34),M.Grass,S)
P('Tierra',V(0.2,11,11),L(0,0.03,0)*CFrame.Angles(0,0,math.pi/2),C3(74,58,44),M.Ground,S,Enum.PartType.Cylinder)
P('TierraEscondite',V(0.2,14,14),L(-13,0.02,-24)*CFrame.Angles(0,0,math.pi/2),C3(60,52,40),M.Ground,S,Enum.PartType.Cylinder)
for i=1,70 do -- hojas secas / parches
	local a=rng:NextNumber(0,math.pi*2) local r=rng:NextNumber(4,60)
	local x,z=math.cos(a)*r,math.sin(a)*r
	P('Parche',V(0.1,rng:NextNumber(2,5),rng:NextNumber(2,5)),L(x,0.04+rng:NextNumber(0,0.03),z)*CFrame.Angles(0,rng:NextNumber(0,6),math.pi/2),
		C3(55+rng:NextInteger(0,30),48+rng:NextInteger(0,20),32),M.Ground,S,Enum.PartType.Cylinder)
end
-- ===== zonas libres (campamento, carrera, escondite)
local function libre(x,z)
	if (x*x+z*z)<9*9 then return false end
	local dx,dz=x+13,z+24 if dx*dx+dz*dz<11*11 then return false end
	-- corredor de la carrera (3.5,1)->(-14,-22.2)
	local ax,az,bx,bz=3.5,1,-14,-22.2
	local vx,vz=bx-ax,bz-az local k=math.clamp(((x-ax)*vx+(z-az)*vz)/(vx*vx+vz*vz),0,1)
	local px,pz=ax+vx*k-x,az+vz*k-z
	if px*px+pz*pz<4.5*4.5 then return false end
	-- ventana de la cámara final (amanecer, mira hacia +x+z)
	if x>4 and z>4 and x<20 and z<20 then return false end
	return true
end
-- ===== árboles
local T=FOLDER('Arboles')
local function pino(x,z,s)
	local m=FOLDER('Pino',T)
	local h=rng:NextNumber(14,22)*s
	local tc=C3(58+rng:NextInteger(-8,8),42,30)
	P('Tronco',V(h,1.1*s,1.1*s),L(x,h/2,z)*CFrame.Angles(0,0,math.pi/2),tc,M.Wood,m,Enum.PartType.Cylinder)
	local gc=C3(22+rng:NextInteger(0,10),48+rng:NextInteger(0,16),34+rng:NextInteger(0,10))
	local n=4
	for i=1,n do
		local k=(i-1)/(n-1)
		local w=(7.5-5.2*k)*s local y=h*0.32+(h*0.62)*k
		P('Copa',V(w,2.6*s,w),L(x,y,z)*CFrame.Angles(0,rng:NextNumber(0,1.5)+i*0.4,0),gc,M.LeafyGrass,m)
		P('Copa2',V(w*0.8,2.2*s,w*0.8),L(x,y+1.0*s,z)*CFrame.Angles(0,math.pi/4+i*0.4,0),gc,M.LeafyGrass,m)
	end
end
local function seco(x,z,s)
	local m=FOLDER('ArbolSeco',T)
	local h=rng:NextNumber(12,18)*s
	local tc=C3(70,60,52)
	P('Tronco',V(h,1.2*s,1.2*s),L(x,h/2,z)*CFrame.Angles(0,0,math.pi/2),tc,M.Wood,m,Enum.PartType.Cylinder)
	for i=1,4 do
		local y=h*(0.45+0.12*i) local a=rng:NextNumber(0,6.28) local len=rng:NextNumber(3,6)*s
		local base=L(x,y,z)*CFrame.Angles(0,a,0)*CFrame.Angles(0,0,math.rad(rng:NextNumber(35,60)))
		P('Rama',V(0.45*s,len,0.45*s),base*CF(0,len/2,0),tc,M.Wood,m)
	end
end
local placed={}
local function lejos(x,z,d) for _,q in ipairs(placed) do local dx,dz=q[1]-x,q[2]-z if dx*dx+dz*dz<d*d then return false end end return true end
local tries=0
while #placed<120 and tries<3000 do
	tries+=1
	local a=rng:NextNumber(0,math.pi*2) local r=rng:NextNumber(8,95)
	local x,z=math.cos(a)*r-6,math.sin(a)*r-10
	if libre(x,z) and lejos(x,z,5.5) then
		table.insert(placed,{x,z})
		local s=rng:NextNumber(0.85,1.35)
		if rng:NextNumber()<0.82 then pino(x,z,s) else seco(x,z,s) end
	end
end
-- árbol grande del escondite
local G=FOLDER('TroncoGrande',T)
P('Tronco',V(26,3.6,3.6),L(-14,13,-20)*CFrame.Angles(0,0,math.pi/2),C3(62,46,34),M.Wood,G,Enum.PartType.Cylinder)
for i=1,5 do local a=i*1.25+0.3
	P('Raiz',V(0.9,3.2,1.0),L(-14+math.cos(a)*2.0,0.6,-20+math.sin(a)*2.0)*CFrame.Angles(0,-a,0)*CFrame.Angles(0,0,math.rad(55)),C3(58,44,32),M.Wood,G)
end
for i=1,4 do local y=16+i*2.4 local a=i*1.7
	P('Copa',V(10-1.6*i,3,10-1.6*i),L(-14,y,-20)*CFrame.Angles(0,a,0),C3(26,52,36),M.LeafyGrass,G)
end
P('Musgo',V(0.2,2.2,1.6),L(-14+1.79,3,-20.6)*CFrame.Angles(0,0,0),C3(70,100,50),M.Grass,G)
-- ===== arbustos, rocas, troncos caídos
local D=FOLDER('Detalles')
for i=1,70 do
	local a=rng:NextNumber(0,6.28) local r=rng:NextNumber(7,70)
	local x,z=math.cos(a)*r-6,math.sin(a)*r-10
	if libre(x,z) then
		local s=rng:NextNumber(1.4,3.2)
		P('Arbusto',V(s*1.3,s,s*1.2),L(x,s*0.35,z)*CFrame.Angles(0,rng:NextNumber(0,6),0),C3(30,58+rng:NextInteger(0,20),34),M.LeafyGrass,D,Enum.PartType.Ball)
	end
end
for i=1,30 do
	local a=rng:NextNumber(0,6.28) local r=rng:NextNumber(6,60)
	local x,z=math.cos(a)*r-6,math.sin(a)*r-10
	if libre(x,z) then
		local s=rng:NextNumber(0.8,2.4)
		P('Roca',V(s*1.4,s,s*1.1),L(x,s*0.3,z)*CFrame.Angles(rng:NextNumber(-.3,.3),rng:NextNumber(0,6),rng:NextNumber(-.3,.3)),C3(92,94,98),M.Slate,D)
	end
end
P('TroncoCaido',V(9,1.6,1.6),L(-21,0.75,-17)*CFrame.Angles(0,0.7,math.pi/2*0)*CFrame.Angles(0,0,0),C3(66,50,38),M.Wood,D,Enum.PartType.Cylinder)
P('TroncoCaido2',V(7,1.3,1.3),L(-5,0.62,-31)*CFrame.Angles(0,-0.4,0),C3(70,54,40),M.Wood,D,Enum.PartType.Cylinder)
-- ===== campamento
local C=FOLDER('Campamento')
for i=1,10 do local a=i/10*math.pi*2
	P('Piedra',V(0.7,0.45,0.6),L(math.cos(a)*1.45,0.2,math.sin(a)*1.45)*CFrame.Angles(0,-a+rng:NextNumber(-.3,.3),0),C3(110,108,104),M.Slate,C)
end
for i=1,3 do local a=i/3*math.pi*2
	P('Lena',V(2.4,0.32,0.32),L(0,0.35,0)*CFrame.Angles(0,a,0)*CFrame.Angles(0,0,math.rad(22))*CF(0.45,0,0),C3(80,58,40),M.Wood,C,Enum.PartType.Cylinder)
end
P('Brasas',V(1.6,0.12,1.6),L(0,0.1,0),C3(255,110,30),M.Neon,C,Enum.PartType.Ball)
local fuego=P('Fuego',V(0.6,0.6,0.6),L(0,0.7,0),C3(255,140,40),M.SmoothPlastic,C) fuego.Transparency=1
local fi=Instance.new('Fire') fi.Size=4.5 fi.Heat=10 fi.Color=C3(255,130,40) fi.SecondaryColor=C3(255,60,20) fi.Parent=fuego
local pl=Instance.new('PointLight') pl.Name='Luz' pl.Color=C3(255,150,70) pl.Range=26 pl.Brightness=3 pl.Shadows=true pl.Parent=fuego
local sm=Instance.new('Smoke') sm.Size=3 sm.RiseVelocity=4 sm.Opacity=0.06 sm.Color=C3(90,90,95) sm.Parent=fuego
-- saco de dormir + almohada
P('SacoDormir',V(2.4,0.24,5.4),L(3.5,0.12,1.1),C3(40,90,150),M.Fabric,C)
P('Almohada',V(1.6,0.4,0.9),L(3.5,0.3,3.6),C3(225,215,190),M.Fabric,C)
-- carpa
local K=FOLDER('Carpa',C)
P('LonaA',V(0.15,5.0,6),L(8.2,2.0,-3)*CFrame.Angles(0,0,math.rad(35))*CF(0,0,0),C3(190,120,50),M.Fabric,K)
P('LonaB',V(0.15,5.0,6),L(10.9,2.0,-3)*CFrame.Angles(0,0,math.rad(-35)),C3(175,108,45),M.Fabric,K)
P('Palo',V(0.2,4.4,0.2),L(9.55,2.1,0.05),C3(90,70,50),M.Wood,K)
-- mochila y linterna
P('Mochila',V(1.2,1.5,0.8),L(5.6,0.75,3.4)*CFrame.Angles(0,0.4,0.15),C3(200,70,50),M.Fabric,C)
local lin=P('Linterna',V(0.5,0.8,0.5),L(5.4,0.4,-1.2),C3(60,60,64),M.Metal,C)
local lv=P('LinternaVidrio',V(0.38,0.5,0.38),L(5.4,0.45,-1.2),C3(255,210,120),M.Neon,C)
local ll=Instance.new('PointLight') ll.Color=C3(255,200,120) ll.Range=8 ll.Brightness=1.2 ll.Parent=lv
P('TroncoAsiento',V(4.2,1.1,1.1),L(-1.0,0.55,4.0)*CFrame.Angles(0,0.15,0),C3(80,60,42),M.Wood,C,Enum.PartType.Cylinder)
-- ===== CIERVO (Pancho): partes con atributo G (grupo) en pose de construcción
local DEER=Instance.new('Model') DEER.Name='Ciervo' DEER.Parent=R
local R0=L(3.5,0,6.4)  -- frente = -Z
local FUR,FUR2,BONE,DARK=C3(86,68,56),C3(108,86,68),C3(232,224,202),C3(20,16,16)
local function DP(g,n,s,cf,col,mat,shape) local p=P(n,s,cf,col,mat,DEER,shape) p:SetAttribute('G',g) return p end
local Hp=R0*CF(0,5,0)
for _,sx in ipairs({-1,1}) do
	local g=sx<0 and 'legL' or 'legR'
	local piv=Hp*CF(0.75*sx,0,0)
	DP(g,'Muslo',V(0.7,2.6,0.75),piv*CF(0,-1.2,0.05),FUR,M.Fabric)
	DP(g,'Pierna',V(0.45,2.6,0.45),piv*CF(0,-3.6,0.15),FUR2,M.Fabric)
	DP(g,'Pezuna',V(0.6,0.45,0.85),piv*CF(0,-4.78,0.0),DARK,M.SmoothPlastic)
end
local U=Hp
DP('upper','Pelvis',V(1.9,1.1,1.2),U*CF(0,0.5,0),FUR,M.Fabric)
DP('upper','Pecho',V(2.3,2.7,1.35),U*CF(0,2.3,0),FUR,M.Fabric)
DP('upper','Manto',V(2.9,0.9,1.7),U*CF(0,3.55,0.05),FUR2,M.Fabric)
for i=0,3 do DP('upper','Costilla',V(1.7-i*0.12,0.16,0.12),U*CF(0,1.5+i*0.5,-0.7),BONE,M.SmoothPlastic) end
for _,sx in ipairs({-1,1}) do
	local g=sx<0 and 'armL' or 'armR'
	local piv=U*CF(1.45*sx,3.4,0)
	DP(g,'Brazo',V(0.5,2.6,0.5),piv*CF(0,-1.3,0),FUR,M.Fabric)
	DP(g,'Antebrazo',V(0.4,2.4,0.4),piv*CF(0,-3.7,0),FUR2,M.Fabric)
	for f=-1,1 do DP(g,'Garra',V(0.13,1.0,0.13),piv*CF(0.13*f,-5.35,-0.05)*CFrame.Angles(0.15,0,0.12*f),BONE,M.SmoothPlastic) end
end
local Hd=U*CF(0,4.6,-0.25)
DP('head','Craneo',V(1.25,1.3,1.15),Hd,BONE,M.SmoothPlastic)
DP('head','Hocico',V(0.78,0.66,1.35),Hd*CF(0,-0.28,-1.0),BONE,M.SmoothPlastic)
DP('head','Nariz',V(0.42,0.26,0.2),Hd*CF(0,-0.12,-1.68),DARK,M.SmoothPlastic)
for _,sx in ipairs({-1,1}) do
	DP('head','Cuenca',V(0.38,0.34,0.08),Hd*CF(0.33*sx,0.15,-0.56),DARK,M.SmoothPlastic)
	local ojo=DP('head','Ojo',V(0.17,0.17,0.17),Hd*CF(0.33*sx,0.15,-0.6),C3(255,30,30),M.Neon,Enum.PartType.Ball)
	DP('head','Oreja',V(0.22,0.7,0.36),Hd*CF(0.78*sx,0.35,0.15)*CFrame.Angles(0,0,-0.9*sx),FUR2,M.Fabric)
	-- astas
	local b=Hd*CF(0.38*sx,0.6,0.05)*CFrame.Angles(0.15,0,-0.45*sx)
	DP('head','Asta',V(0.2,2.6,0.2),b*CF(0,1.3,0),C3(200,190,170),M.Wood)
	local b2=b*CF(0,2.5,0)*CFrame.Angles(0,0,0.55*sx)
	DP('head','Asta',V(0.17,1.9,0.17),b2*CF(0,0.95,0),C3(200,190,170),M.Wood)
	DP('head','Punta',V(0.14,1.1,0.14),b*CF(0,1.4,0)*CFrame.Angles(-0.7,0,-0.5*sx)*CF(0,0.55,0),C3(200,190,170),M.Wood)
	DP('head','Punta',V(0.14,1.0,0.14),b*CF(0,2.1,0)*CFrame.Angles(0.6,0,0.6*sx)*CF(0,0.5,0),C3(200,190,170),M.Wood)
	DP('head','Punta',V(0.13,0.9,0.13),b2*CF(0,1.6,0)*CFrame.Angles(0,0,-0.7*sx)*CF(0,0.45,0),C3(200,190,170),M.Wood)
end
local ojoL=Instance.new('PointLight') ojoL.Name='LuzOjos' ojoL.Color=C3(255,40,40) ojoL.Range=6 ojoL.Brightness=1.5 ojoL.Parent=DEER:FindFirstChild('Craneo')
local neck=P('Cuello',V(0.6,0.6,1),Hd*CF(0,-0.8,0.3),FUR,M.Fabric,DEER) neck:SetAttribute('G','neck')
local rootPart=P('Raiz',V(1,0.2,1),R0*CF(0,0.1,0),FUR,M.SmoothPlastic,DEER) rootPart.Transparency=1 rootPart:SetAttribute('G','root')
DEER.PrimaryPart=rootPart
DEER.WorldPivot=R0
-- ===== LOBOS
local WOLVES=FOLDER('Lobos')
local function lobo(name,pos,look,col)
	local m=Instance.new('Model') m.Name=name m.Parent=WOLVES
	local r=CFrame.lookAt(pos,V(look.X,pos.Y,look.Z))
	local function WP(g,n,s,cf,c,mat,shape) local p=P(n,s,cf,c,mat,m,shape) p:SetAttribute('G',g) return p end
	local B=r*CF(0,2.0,0)
	WP('body','Cuerpo',V(1.5,1.35,3.2),B,col,M.Fabric)
	WP('body','Pecho',V(1.7,1.5,1.3),B*CF(0,0.15,-1.25),col,M.Fabric)
	WP('body','Lomo',V(1.1,0.35,2.6),B*CF(0,0.75,0.1),C3(col.R*255*0.7,col.G*255*0.7,col.B*255*0.7),M.Fabric)
	for _,q in ipairs({{'legFL',-0.5,-1.15},{'legFR',0.5,-1.15},{'legBL',-0.5,1.15},{'legBR',0.5,1.15}}) do
		local piv=B*CF(q[2],-0.4,q[3])
		WP(q[1],'Pata',V(0.42,1.75,0.42),piv*CF(0,-0.75,0),col,M.Fabric)
		WP(q[1],'Pie',V(0.5,0.25,0.6),piv*CF(0,-1.5,-0.08),C3(40,38,38),M.Fabric)
	end
	local H=B*CF(0,0.75,-2.05)
	WP('head','Cabeza',V(1.2,1.1,1.15),H,col,M.Fabric)
	WP('head','Hocico',V(0.62,0.5,0.9),H*CF(0,-0.22,-0.9),col,M.Fabric)
	WP('head','Nariz',V(0.3,0.2,0.15),H*CF(0,-0.12,-1.36),C3(20,20,20),M.SmoothPlastic)
	WP('head','Dientes',V(0.5,0.1,0.6),H*CF(0,-0.5,-0.95),C3(240,235,220),M.SmoothPlastic)
	for _,sx in ipairs({-1,1}) do
		WP('head','Oreja',V(0.3,0.55,0.18),H*CF(0.35*sx,0.75,0.1)*CFrame.Angles(0,0,-0.2*sx),col,M.Fabric)
		WP('head','Ojo',V(0.16,0.12,0.1),H*CF(0.3*sx,0.15,-0.58),C3(255,220,40),M.Neon)
	end
	WP('tail','Cola',V(0.35,0.35,1.7),B*CF(0,0.35,1.6)*CFrame.Angles(0.6,0,0)*CF(0,0,0.85),col,M.Fabric)
	m.WorldPivot=r
	return m
end
local MX=V(-14,0,-22.2)
local WD={
	{'LoboA',V(-21,0,-22.5),C3(96,96,100)},
	{'LoboB',V(-19.5,0,-28.5),C3(78,76,80)},
	{'LoboC',V(-14,0,-30),C3(110,108,112)},
	{'LoboD',V(-8.5,0,-29.5),C3(86,84,90)},
}
for _,w in ipairs(WD) do
	local tgt=w[2] local dir=(tgt-MX).Unit
	local start=tgt+dir*16
	local m=lobo(w[1],(O*CF(start)).Position,(O*CF(MX)).Position,w[3])
	m:SetAttribute('T',tgt) m:SetAttribute('S',start)
end
-- ===== mapa (se sostiene en la mano de Max)
local mapa=P('Mapa',V(1.5,0.04,1.05),L(0,-20,0),C3(236,222,186),M.SmoothPlastic,R)
local sg=Instance.new('SurfaceGui') sg.Face=Enum.NormalId.Top sg.CanvasSize=Vector2.new(300,210) sg.LightInfluence=1 sg.Parent=mapa
local function lin(x,y,w,h,col,rot) local f=Instance.new('Frame') f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=col f.Rotation=rot or 0 f.Parent=sg return f end
lin(150,0,8,210,C3(200,40,40),4)          -- frontera roja
lin(20,40,90,14,C3(40,110,40),-8) lin(30,120,80,14,C3(40,110,40),10)
lin(190,60,70,14,C3(40,60,160),6)
local t=Instance.new('TextLabel') t.BackgroundTransparency=1 t.Size=UDim2.fromOffset(120,60) t.Position=UDim2.fromOffset(30,150) t.Text='YO' t.Font=Enum.Font.FredokaOne t.TextSize=44 t.TextColor3=C3(30,60,160) t.Parent=sg
local t2=t:Clone() t2.Position=UDim2.fromOffset(170,150) t2.Text='TÚ' t2.TextColor3=C3(160,30,30) t2.Parent=sg
-- luz de luna de relleno (zonas de acción)
local function luna(n,pos,rg,br,col)
	local p=P(n,V(0.5,0.5,0.5),L(pos.X,pos.Y,pos.Z),C3(255,255,255),M.SmoothPlastic,R) p.Transparency=1 p.CastShadow=false
	local l=Instance.new('PointLight') l.Name='Luz' l.Range=rg l.Brightness=br l.Color=col l.Shadows=false l.Parent=p
	return p
end
luna('LunaEscondite',V(-12,16,-25),55,1.6,C3(150,175,255))
luna('LunaEscondite2',V(-6,6,-22),30,0.35,C3(170,190,255))
luna('LunaCampo',V(4,16,3),50,0.7,C3(150,175,255))
workspace.StreamingEnabled=false
print('BOSQUE OK partes='..#R:GetDescendants()..' arboles='..#placed)
