-- Rodaje_NoTocar (LocalScript): Max, VFX y cámara en una sola línea de tiempo
local RS=game:GetService('ReplicatedStorage')
local RunS=game:GetService('RunService')
local Players=game:GetService('Players')
local SG=game:GetService('StarterGui')
local plr=Players.LocalPlayer
local O=CFrame.new(2000,40,2000)
local function W(v) return (O*CFrame.new(v)).Position end
local C3=Color3.fromRGB
local V=Vector3.new
pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
local function killChar(c) task.defer(function() c:Destroy() end) end
if plr.Character then killChar(plr.Character) end
plr.CharacterAdded:Connect(killChar)
local cam=workspace.CurrentCamera
cam.CameraType=Enum.CameraType.Scriptable
-- GUI marks
local gui=Instance.new('ScreenGui') gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=50 gui.Parent=plr:WaitForChild('PlayerGui')
local verde=Instance.new('Frame') verde.Size=UDim2.fromScale(1,1) verde.BackgroundColor3=C3(0,255,0) verde.BorderSizePixel=0 verde.Parent=gui
local negro=Instance.new('Frame') negro.Size=UDim2.fromScale(1,1) negro.BackgroundColor3=C3(0,0,0) negro.BackgroundTransparency=1 negro.BorderSizePixel=0 negro.Parent=gui
pcall(function() game:GetService('UserInputService').MouseIconEnabled=false end)
local sala=workspace:WaitForChild('SalaNoTocar')
local Caras=require(RS:WaitForChild('Ep01'):WaitForChild('Caras'))
-- ===== props
local ped1=sala.Boton1.Pedestal
local btn1,ring1=ped1.Boton,ped1.Brillo
local btn1Base=btn1.CFrame
local luz1=btn1.Luz
local tubes={} for _,p in ipairs(sala.Luces:GetChildren()) do if p.Name:match('^Tubo') then table.insert(tubes,p) end end
local puerta=sala.Entrada.PuertaCorrediza
local puertaBase=puerta:GetPivot()
local luzPuerta=sala.Entrada.LuzPuerta
local trapA,trapB=sala.Trampilla.PuertaA,sala.Trampilla.PuertaB
local pivA,pivB=trapA:GetPivot(),trapB:GetPivot()
local mat=sala.Foso.Colchoneta local ribete=sala.Foso.Ribete
local matCF,matSize,ribCF=mat.CFrame,mat.Size,ribete.CFrame
local tuboF=sala.Foso.TuboFosoNeon local luzF=tuboF.Luz
local H=sala.Escotilla
local tapaA,tapaB=H.TapaA,H.TapaB
tapaA.WorldPivot=O*CFrame.new(4,0,-3) tapaB.WorldPivot=O*CFrame.new(6,0,-3)
local pivTA,pivTB=tapaA:GetPivot(),tapaB:GetPivot()
local P2=H.Boton2 local p2Down=P2:GetPivot()
local btn2,ring2=P2.Pedestal.Boton,P2.Pedestal.Brillo local luz2=btn2.Luz
local shLuz=H.ShLuz.Luz
local led=sala.CamaraSeguridad.LED
local indA,indB=trapA.Indicador,trapB.Indicador
-- particle helper
local function emitter(parentPart,pos,props)
	local a=Instance.new('Attachment') a.WorldPosition=pos a.Parent=parentPart
	local e=Instance.new('ParticleEmitter') e.Rate=0 e.Enabled=true
	for k,v in pairs(props) do e[k]=v end
	e.Parent=a return e
end
local NS=NumberSequence.new
local NR=NumberRange.new
local SMOKE='rbxasset://textures/particles/smoke_main.dds'
local SPARK='rbxasset://textures/particles/sparkles_main.dds'
local chispas=emitter(btn1,W(V(0,3.62,-1)),{Texture=SPARK,Color=ColorSequence.new(C3(255,230,120),C3(255,120,30)),LightEmission=1,Size=NS({NumberSequenceKeypoint.new(0,0.18),NumberSequenceKeypoint.new(1,0)}),Speed=NR(6,12),SpreadAngle=Vector2.new(70,70),Lifetime=NR(0.2,0.45),Acceleration=V(0,-35,0),Drag=2,EmissionDirection=Enum.NormalId.Top})
local function polvo(part,pos,dir)
	return emitter(part,pos,{Texture=SMOKE,Color=ColorSequence.new(C3(200,195,185)),Transparency=NS({NumberSequenceKeypoint.new(0,0.55),NumberSequenceKeypoint.new(1,1)}),Size=NS({NumberSequenceKeypoint.new(0,0.6),NumberSequenceKeypoint.new(1,2.2)}),Speed=NR(1.5,4),SpreadAngle=Vector2.new(60,60),Lifetime=NR(0.6,1.1),Drag=3,Rotation=NR(0,360),RotSpeed=NR(-40,40),EmissionDirection=dir or Enum.NormalId.Top,LightInfluence=1})
end
local polvoTrapA=polvo(sala.Piso:GetChildren()[1],W(V(-3.6,0.2,3)))
local polvoTrapB=polvo(sala.Piso:GetChildren()[1],W(V(3.6,0.2,3)))
local polvoTrapC=polvo(sala.Piso:GetChildren()[1],W(V(0,0.2,0.3)))
local polvoMat=polvo(mat,W(V(0,-7.5,3.6)))
local vaporPuerta=emitter(luzPuerta,W(V(0,7.6,13.6)),{Texture=SMOKE,Color=ColorSequence.new(C3(235,240,245)),Transparency=NS({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(1,1)}),Size=NS({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(1,2.5)}),Speed=NR(3,6),SpreadAngle=Vector2.new(35,35),Lifetime=NR(0.7,1.2),Drag=2.5,Acceleration=V(0,-2,0),EmissionDirection=Enum.NormalId.Bottom,Rotation=NR(0,360)})
local vaporEsc=emitter(H.ShLuz,W(V(5,-0.5,-3)),{Texture=SMOKE,Color=ColorSequence.new(C3(240,235,230)),Transparency=NS({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(1,1)}),Size=NS({NumberSequenceKeypoint.new(0,0.7),NumberSequenceKeypoint.new(1,3)}),Speed=NR(4,8),SpreadAngle=Vector2.new(25,25),Lifetime=NR(0.8,1.4),Drag=2.5,EmissionDirection=Enum.NormalId.Top,Rotation=NR(0,360),LightInfluence=1})
-- ===== Max
local m=RS:WaitForChild('NoTocar'):WaitForChild('Max'):Clone() m.Name='MaxActor'
local hum=m:FindFirstChildOfClass('Humanoid')
hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
hum.RequiresNeck=false pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false) end)
local an=m:FindFirstChild('Animate') if an then an:Destroy() end
local hrp=m.HumanoidRootPart
for _,p in ipairs(m:GetDescendants()) do if p:IsA('BasePart') then p.Anchored=(p==hrp) p.CanCollide=false p.CanQuery=false p.CanTouch=false end end
local bcf,bsz=m:GetBoundingBox()
local ALT=hrp.Position.Y-(bcf.Position.Y-bsz.Y/2)
m:PivotTo(O*CFrame.new(0,ALT,17))
m.Parent=workspace
pcall(Caras.crear,m)
local animator=hum:FindFirstChildOfClass('Animator') or Instance.new('Animator',hum)
local function track(id,pri,loop) local a=Instance.new('Animation') a.AnimationId='rbxassetid://'..id local ok,t=pcall(function() return animator:LoadAnimation(a) end) if ok then t.Priority=pri t.Looped=loop return t end end
local idle=track(507766388,Enum.AnimationPriority.Idle,true)
local walk=track(507777826,Enum.AnimationPriority.Movement,true)
local J={}
for _,d in ipairs(m:GetDescendants()) do if d:IsA('AnimationConstraint') and d.Attachment0 then J[d.Name]={a=d.Attachment0,b=d.Attachment0.CFrame} end end
-- ===== helpers
local function cl(x) return math.clamp(x,0,1) end
local function sm(x) x=cl(x) return x*x*(3-2*x) end
local function lerp(a,b,k) return a+(b-a)*k end
local function seg(t,t0,t1) return sm((t-t0)/(t1-t0)) end
local function yawTo(fx,fz,tx,tz) return math.atan2(-(tx-fx),-(tz-fz)) end
-- root path: returns pos(local), yaw, pitch
local MAT=-7.6
local function root(t)
	local x,y,z,yaw,pit=0,ALT,17,0,0
	if t<2.5 then z=17
	elseif t<4.2 then z=lerp(17,3.6,seg(t,2.5,4.2))
	elseif t<5.0 then z=3.6
	elseif t<7.1 then z=3.6 yaw=lerp(0,math.pi/2,seg(t,5.0,5.4))
	elseif t<8.9 then z=lerp(3.6,7.4,seg(t,7.35,8.9)) yaw=lerp(math.pi/2,math.pi,seg(t,7.1,7.4))
	elseif t<9.9 then z=7.4 yaw=math.pi
	elseif t<11.1 then z=lerp(7.4,1.4,seg(t,10.15,11.1)) yaw=lerp(math.pi,0,seg(t,9.9,10.2))
	elseif t<16.1 then z=1.4 if t>15.65 and t<15.75 then y=ALT-0.05 end
	elseif t<16.75 then local k=cl((t-16.1)/0.65) y=lerp(ALT,MAT+0.62,k*k) z=lerp(1.4,3.6,sm(k)) pit=lerp(0,math.pi/2,sm(k*1.2))
	elseif t<18.5 then z=3.6 pit=math.pi/2 y=MAT+0.62+0.55*math.max(0,math.sin(cl((t-16.75)/0.5)*math.pi))*(t<17.25 and 1 or 0)
	elseif t<20.9 then local k=seg(t,18.5,19.1) pit=lerp(math.pi/2,0,k) y=lerp(MAT+0.62,MAT+0.95,k) z=lerp(3.6,4.4,k)
	elseif t<22.6 then x=2.3 z=1.35 y=lerp(MAT+ALT,ALT-0.4,seg(t,21.2,22.6))
	elseif t<23.1 then local k=seg(t,22.6,23.1) x=2.3 z=lerp(1.35,-0.7,k) y=lerp(ALT-0.4,ALT,k)+0.35*math.sin(k*math.pi)
	else x=2.3 z=-0.7
		local yp=5.418
		if t<24.8 then yaw=lerp(0,math.pi,seg(t,23.1,23.45))
		elseif t<26.55 then yaw=lerp(math.pi,yp,seg(t,24.8,25.2))
		else yaw=lerp(yp,math.pi,seg(t,26.55,26.9)) end
	end
	return V(x,y,z),yaw,pit
end
local function maxCF(t) local p,yaw,pit=root(t) return O*CFrame.new(p)*CFrame.Angles(0,yaw,0)*CFrame.Angles(pit,0,0) end
-- pose keys: {t, blend, {joint={x,y,z}}}
local A=function(x,y,z) return {x or 0,y or 0,z or 0} end
local KEYS={
	{0,0.1,{}},
	{4.2,0.3,{Neck=A(0.38)}},
	{5.0,0.3,{Neck=A(0.1),RightShoulder=A(0.95),RightElbow=A(1.2),Waist=A(0.05)}},
	{6.5,0.4,{Neck=A(0.08)}},
	{7.1,0.2,{}},
	{8.9,0.25,{Neck=A(0,-1.15),Waist=A(0,-0.45),RightShoulder=A(0.1,0,0.15),LeftShoulder=A(0.1,0,-0.15)}},
	{9.9,0.25,{}},
	{11.1,0.5,{Waist=A(-0.22),Neck=A(-0.35),RightShoulder=A(0.7,0,-0.3),RightElbow=A(0.9)}},
	{12.4,0.75,{Waist=A(-0.3),Neck=A(-0.4),RightShoulder=A(1.08,0,-0.38),RightElbow=A(0.2)}},
	{13.2,0.12,{Waist=A(-0.36),Neck=A(-0.42),RightShoulder=A(0.98,0,-0.38),RightElbow=A(0.1)}},
	{13.45,0.5,{Neck=A(-0.1),RightShoulder=A(0.2),RightElbow=A(0.3)}},
	{14.6,0.3,{Neck=A(0.12),RightShoulder=A(0.45,0,0.55),LeftShoulder=A(0.45,0,-0.55),RightElbow=A(0.9),LeftElbow=A(0.9)}},
	{15.65,0.1,{Neck=A(-0.65),RightShoulder=A(0.3,0,0.35),LeftShoulder=A(0.3,0,-0.35),RightElbow=A(0.4),LeftElbow=A(0.4)}},
	{16.1,0.15,{Neck=A(0.3),RightShoulder=A(2.7,0,0.4),LeftShoulder=A(2.7,0,-0.4),RightElbow=A(0.3),LeftElbow=A(0.3),RightHip=A(0.5),LeftHip=A(-0.2),RightKnee=A(-0.4)}},
	{16.75,0.25,{RightShoulder=A(0.4,0,1.2),LeftShoulder=A(0.4,0,-1.2),RightHip=A(0,0,0.15),LeftHip=A(0,0,-0.15)}},
	{18.5,0.55,{RightHip=A(1.5),LeftHip=A(1.5),RightShoulder=A(0.25,0,0.15),LeftShoulder=A(0.25,0,-0.15),Waist=A(-0.1)}},
	{20.9,0.05,{}},
	{22.6,0.2,{RightHip=A(0.9),RightKnee=A(-0.8),LeftHip=A(0.2),RightShoulder=A(0.9),LeftShoulder=A(0.9),Waist=A(-0.25)}},
	{23.1,0.3,{}},
	{23.45,0.3,{RightShoulder=A(2.55,0,-0.25),RightElbow=A(1.55),Neck=A(-0.18,0.15)}},
	{24.35,0.35,{Neck=A(0.05)}},
	{24.8,0.15,{Neck=A(0.1),RightShoulder=A(0.25,0,0.3),LeftShoulder=A(0.25,0,-0.3)}},
	{25.6,0.4,{Neck=A(-0.05)}},
	{26.9,0.4,{Neck=A(-0.08)}},
}
local function poseAt(t)
	local i=1 for k=1,#KEYS do if KEYS[k][1]<=t then i=k end end
	local cur,prev=KEYS[i],KEYS[math.max(1,i-1)]
	local k=sm((t-cur[1])/cur[2])
	local out={}
	for n,_ in pairs(J) do
		local a=prev[3][n] or {0,0,0} local b=cur[3][n] or {0,0,0}
		out[n]={lerp(a[1],b[1],k),lerp(a[2],b[2],k),lerp(a[3],b[3],k)}
	end
	return out
end
local TALK={{5.15,7.05},{11.2,13.1},{14.7,15.62},{23.5,24.45}}
local function talking(t) for _,r in ipairs(TALK) do if t>=r[1] and t<=r[2] then return true end end return false end
local function applyPose(t)
	local p=poseAt(t)
	if talking(t) then p.Neck[1]=p.Neck[1]+0.05*math.sin(t*17) p.Neck[2]=p.Neck[2]+0.03*math.sin(t*7) end
	if t>=21.2 and t<22.6 then
		local s=math.sin((t-21.2)*9)
		p.RightShoulder={2.5+0.35*s,0,-0.1} p.LeftShoulder={2.5-0.35*s,0,0.1}
		p.RightElbow={0.6-0.3*s,0,0} p.LeftElbow={0.6+0.3*s,0,0}
		p.RightHip={0.45+0.4*s,0,0} p.LeftHip={0.45-0.4*s,0,0}
		p.RightKnee={-0.6-0.4*s,0,0} p.LeftKnee={-0.6+0.4*s,0,0}
		p.Neck={0.25,0,0}
	elseif t>=20.9 and t<21.2 then
		p.RightShoulder={2.4,0,-0.1} p.LeftShoulder={2.4,0,0.1} p.RightElbow={0.5,0,0} p.LeftElbow={0.5,0,0} p.Neck={0.3,0,0}
	end
	if t>=16.1 and t<16.75 then local s=math.sin(t*28) p.RightShoulder[1]=p.RightShoulder[1]+0.3*s p.LeftShoulder[1]=p.LeftShoulder[1]-0.3*s end
	if t>=13.5 and t<14.6 then p.Neck[2]=0.55*math.sin((t-13.5)/1.1*math.pi*2) end
	for n,j in pairs(J) do local v=p[n] if v then j.a.CFrame=j.b*CFrame.Angles(v[1],v[2],v[3]) end end
end
local EXPR={{0,'normal'},{4.4,'sospecha'},{5.0,'decidido'},{6.8,'feliz'},{8.9,'sospecha'},{10.0,'decidido'},{11.1,'sospecha'},{13.25,'sorpresa'},{13.65,'normal'},{14.6,'feliz'},{15.65,'sorpresa'},{16.1,'miedo'},{16.8,'preocupado'},{19.3,'sospecha'},{20.9,'decidido'},{23.45,'decidido'},{24.8,'sorpresa'},{25.9,'sospecha'},{26.9,'decidido'}}
local lastE
local function exprAt(t) local e='normal' for _,k in ipairs(EXPR) do if k[1]<=t then e=k[2] end end if e~=lastE then lastE=e pcall(Caras.poner,m,e) end end
local lastBlink
local function blinkAt(t)
	local closed=(t%2.7)<0.12 or (t>17.5 and t<18.3)
	if closed~=lastBlink then lastBlink=closed pcall(Caras.parpadear,m,closed) end
end
-- ===== props over time
local trapDropT=16.1
local function props(t)
	-- button 1 hum
	if t<13.3 then
		local f=(t>8.3 and t<9.0) and 14 or 5.5
		local amp=(t>8.3 and t<9.0) and 2.6 or 0.8
		local s=0.5+0.5*math.sin(t*f)
		luz1.Brightness=0.7+amp*s luz1.Color=C3(255,50,40) ring1.Color=C3(150+105*s,20+30*s,20+20*s)
		btn1.CFrame=btn1Base
	elseif t<13.38 then luz1.Brightness=7 luz1.Color=C3(255,245,230) btn1.CFrame=btn1Base*CFrame.new(-0.12,0,0)
	else luz1.Brightness=0 ring1.Color=C3(45,10,10) btn1.Color=C3(130,14,16) btn1.CFrame=btn1Base*CFrame.new(-0.12*(1-seg(t,13.6,14.0)),0,0) end
	-- tubes
	for i,tb in ipairs(tubes) do
		local on=1
		if i==3 and t>8.45 and t<8.8 then on=((t*30)%3<1.4) and 0.15 or 1 end
		if t>15.65 and t<15.95 then on=0.55 end
		if t>16.75 and t<16.85 then on=0.7 end
		tb.SurfaceLight.Brightness=0.95*on tb.Color=on<0.5 and C3(90,95,105) or C3(225,238,255)
	end
	-- door
	local dk=seg(t,2.0,2.65)-seg(t,4.4,5.1)
	puerta:PivotTo(puertaBase*CFrame.new(5.3*dk,0,0))
	luzPuerta.Color=(t>2.0 and t<5.1) and C3(60,255,110) or C3(255,70,60)
	-- trapdoor
	local ang=0
	if t>=15.65 and t<trapDropT then ang=0.03
	elseif t>=trapDropT then local k=cl((t-trapDropT)/0.32) ang=math.rad(88)*k*k
		if t>trapDropT+0.32 then ang=math.rad(88)+math.rad(5)*math.sin((t-trapDropT-0.32)*25)*math.exp(-(t-trapDropT-0.32)*7) end
		ang=ang*(1-seg(t,23.0,23.6))
	end
	trapA:PivotTo(pivA*CFrame.Angles(0,0,-ang)) trapB:PivotTo(pivB*CFrame.Angles(0,0,ang))
	local indC=C3(90,20,20)
	if t>=15.65 and t<16.4 then indC=((t*12)%2<1) and C3(255,25,25) or C3(90,20,20) end
	if t>=23.6 and t<24.4 then indC=C3(40,255,90) end
	indA.Color=indC indB.Color=indC
	-- mat squash
	local sq=1
	if t>16.75 and t<17.3 then local k=(t-16.75)/0.55 sq=1-0.3*math.sin(k*math.pi)*math.exp(-k*2)+0.08*math.sin(k*math.pi*3)*(1-k) end
	mat.Size=V(matSize.X,matSize.Y*sq,matSize.Z) mat.CFrame=matCF*CFrame.new(0,(matSize.Y*sq-matSize.Y)/2,0)
	ribete.CFrame=ribCF*CFrame.new(0,matSize.Y*sq-matSize.Y,0)
	-- pit sign light
	local fl=0
	if t>19.3 then fl=1 if t<19.95 then local s=(t-19.3)*20 fl=((s%3)<1.3 or (s>9)) and 1 or 0.05 end end
	luzF.Brightness=3*fl tuboF.Color=fl>0.5 and C3(240,248,255) or C3(60,60,62)
	-- hatch + pedestal 2
	shLuz.Brightness=3*seg(t,24.65,24.95)*(1-seg(t,26.2,26.8))
	local hk=seg(t,24.85,25.15)
	tapaA:PivotTo(pivTA*CFrame.Angles(0,0,math.pi*hk)) tapaB:PivotTo(pivTB*CFrame.Angles(0,0,-math.pi*hk))
	local rk=cl((t-25.1)/0.9) local e=1-(1-rk)^3 local over=(t>26.0 and t<26.4) and 0.06*math.sin((t-26.0)/0.4*math.pi) or 0
	P2:PivotTo(p2Down*CFrame.new(0,4*e+over,0))
	if t>26.0 then local s=0.5+0.5*math.sin(t*6) luz2.Brightness=0.9+1.4*s ring2.Color=C3(150+105*s,25,25) else luz2.Brightness=0 ring2.Color=C3(45,10,10) end
	led.Color=((t%1)<0.5) and C3(255,30,30) or C3(70,10,10)
end
local fired={}
local function once(name,t,at,fn) if t>=at and not fired[name] then fired[name]=true fn() end end
local function events(t)
	once('vapor',t,2.0,function() vaporPuerta:Emit(28) end)
	once('chispas',t,13.3,function() chispas:Emit(26) end)
	once('pestillo',t,15.65,function() polvoTrapC:Emit(5) end)
	once('trampa',t,16.15,function() polvoTrapA:Emit(16) polvoTrapB:Emit(16) polvoTrapC:Emit(10) end)
	once('impacto',t,16.75,function() polvoMat:Emit(26) end)
	once('cierre',t,23.55,function() polvoTrapC:Emit(6) end)
	once('vaporEsc',t,24.9,function() vaporEsc:Emit(34) end)
	once('vaporEsc2',t,25.5,function() vaporEsc:Emit(14) end)
	once('walk1',t,2.5,function() if walk then walk:Play(0.2) walk:AdjustSpeed(1.25) end end)
	once('walk1s',t,4.15,function() if walk then walk:Stop(0.25) end end)
	once('walk2',t,7.35,function() if walk then walk:Play(0.2) walk:AdjustSpeed(0.95) end end)
	once('walk2s',t,8.85,function() if walk then walk:Stop(0.15) end end)
	once('walk3',t,10.15,function() if walk then walk:Play(0.15) walk:AdjustSpeed(1.2) end end)
	once('walk3s',t,11.05,function() if walk then walk:Stop(0.25) end end)
	once('idleOff',t,16.0,function() if idle then idle:Stop(0.1) end end)
	once('idleOn',t,23.1,function() if idle then idle:Play(0.3) end end)
end
-- ===== camera shots {t0,t1,camA,camB,look,fov0,fov1,dutch}
-- look: Vector3 (local) or {'max',offset}
local HEAD=V(0,2.45,0)
local SH={
	{0.0,1.0,V(0.7,4.35,1.4),V(0.35,4.05,0.7),V(0,3.45,-1),42,38,0},
	{1.0,2.05,V(1.6,2.4,4.2),V(1.2,2.9,3.2),V(0,7.2,-7.8),48,44,0},
	{2.05,3.0,V(-3.2,4.6,7.6),V(-3.0,4.6,7.9),V(0,4.2,14),50,48,0},
	{3.0,4.2,V(3.5,4.6,-1.0),V(3.3,4.7,-0.6),{'max',V(0,1.6,0)},46,40,0},
	{4.2,5.0,V(1.8,7.2,8.6),V(1.5,7.3,7.8),V(0,8.0,-8),46,42,0},
	{5.0,7.1,V(-5.3,5.9,3.3),V(-4.7,5.8,3.45),{'max',HEAD},38,36,0},
	{7.1,8.3,V(-8.6,6,4.6),V(-8.6,6,6.0),{'max',V(0,1.4,0)},50,50,0},
	{8.3,9.0,V(1.0,3.95,0.4),V(0.7,3.85,0),V(0,3.45,-1),40,36,6},
	{9.0,9.9,V(-2.6,5.8,1.6),V(-2.3,5.8,2.2),{'max',HEAD},38,36,-5},
	{9.9,11.1,V(6.6,5,4.2),V(6.0,5,2.6),{'max',V(0,1.3,0)},48,46,0},
	{11.1,12.3,V(-4.3,5.9,-4.7),V(-3.9,5.8,-4.3),{'max',HEAD},40,38,0},
	{12.3,13.2,V(2.2,4.1,-0.2),V(1.9,4.0,-0.4),V(0.2,3.6,-0.5),38,36,0},
	{13.2,13.5,V(0.95,4.4,-2.3),V(0.9,4.3,-2.15),V(0,3.45,-1),32,28,0},
	{13.5,14.6,V(-7.6,9.2,9.2),V(-7.6,9.2,9.2),V(0,2.4,0.4),55,55,0},
	{14.6,15.65,V(-1.3,5.6,-4.4),V(-1.2,5.6,-4.0),{'max',HEAD},38,35,0},
	{15.65,16.1,V(1.7,1.0,-0.4),V(1.6,0.95,-0.3),V(0,0.3,1.6),45,45,8},
	{16.1,16.8,V(0.3,12.5,6.8),V(0.3,12.5,6.8),V(0,-2.5,1.9),58,58,0},
	{16.8,17.5,V(2.8,-3.0,10.6),V(2.8,-3.0,10.6),V(0,-7.3,3.8),55,55,0},
	{17.5,18.5,V(0.45,-1.0,4.6),V(0.4,-1.6,4.6),{'max',V(0,0.6,0)},46,44,0},
	{18.5,19.3,V(1.8,-5.6,9.6),V(1.6,-5.6,9.2),{'max',HEAD},46,44,0},
	{19.3,20.2,V(-3.2,-3.8,6.0),V(-3.0,-3.9,5.2),V(-1.6,-4.6,0),40,38,0},
	{20.2,20.9,V(-2.6,-4.9,1.2),V(-2.5,-4.9,1.4),{'max',HEAD},42,40,0},
	{20.9,22.6,V(3.0,-7.0,4.8),V(3.0,-6.4,4.8),{'max',V(0,1.0,0)},52,52,0},
	{22.6,23.4,V(7.5,3.5,4.5),V(7.2,3.5,4.2),V(2.3,1.6,-0.2),44,42,0},
	{23.4,24.7,V(2.6,5.8,5.0),V(2.55,5.8,4.4),{'max',HEAD},38,35,0},
	{24.7,25.4,V(1.6,4.5,2.2),V(1.8,4.3,1.8),V(5,0,-3),46,44,0},
	{25.4,26.2,V(4.1,1.0,0.0),V(4.2,1.1,-0.2),V(5,2.6,-3),40,38,0},
	{26.2,26.9,V(5.05,2.3,-1.1),V(5.05,2.2,-1.4),V(5,1.8,-2.5),34,32,0},
	{26.9,30.0,V(2.5,5.7,4.6),V(2.45,5.7,4.0),{'max',HEAD},38,35,0},
}
local function shotAt(t) for i,s in ipairs(SH) do if t>=s[1] and t<s[2] then return i,s end end return #SH,SH[#SH] end
local lastShot=0
local rng=Random.new(7)
local function camera(t,mcf)
	local i,s=shotAt(t)
	if i~=lastShot then lastShot=i print('SHOT',i,s[1],s[2]) end
	local k=sm((t-s[1])/(s[2]-s[1]))
	local p=O*CFrame.new(s[3]:Lerp(s[4],k))
	local look
	if typeof(s[5])=='Vector3' then look=W(s[5]) else look=(mcf*CFrame.new(0,0,0)).Position+O.Rotation*s[5][2] end
	local fov=lerp(s[6],s[7],k)
	local shake=V(0,0,0)
	local amp=0
	if t>16.75 and t<17.2 then amp=0.18*(1-(t-16.75)/0.45) end
	if t>24.65 and t<25.3 then amp=0.08 end
	if t>13.28 and t<13.4 then amp=0.06 end
	if amp>0 then shake=V(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*amp end
	cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.Focus=CFrame.new(look)
	cam.FieldOfView=fov
	cam.CFrame=CFrame.lookAt(p.Position+shake,look)*CFrame.Angles(0,0,math.rad(90+s[8]))
end
-- ===== run
if idle then idle:Play(0) end
task.wait(2)
local T0=os.clock()+1.5
print('READY T0 fijado')
local DUR=28.0
local done=false
RunS.RenderStepped:Connect(function()
	local t=os.clock()-T0
	if t<0 then
		verde.BackgroundTransparency=0 negro.BackgroundTransparency=1
		local mcf=maxCF(0) m:PivotTo(mcf) applyPose(0) props(0) camera(0,mcf) return
	end
	verde.BackgroundTransparency=1
	local tt=math.min(t,DUR)
	local mcf=maxCF(tt)
	m:PivotTo(mcf)
	applyPose(tt) exprAt(tt) blinkAt(tt) props(tt) events(tt) camera(tt,mcf)
	negro.BackgroundTransparency=1-seg(t,27.3,DUR)
	if t>=DUR and not done then done=true print('DONE') end
end)
