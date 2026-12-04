local SPS=game.StarterPlayer.StarterPlayerScripts for _,n in ipairs({'Rodaje_Ciervo','Rodaje_Noche2'}) do local o=SPS:FindFirstChild(n) if o then o:Destroy() end end local s=Instance.new('LocalScript') s.Name='Rodaje_Noche2' s.Source=[==[-- Rodaje_Noche2 (LocalScript en StarterPlayerScripts): "Night 2 of 99: Keep the fire alive"
-- Reutiliza el set BosquePancho de Short_CiervoPancho (fogata en el origen, claro del escondite, 4 lobos, Pancho).
local RS=game:GetService('ReplicatedStorage')
local RunS=game:GetService('RunService')
local Players=game:GetService('Players')
local SG=game:GetService('StarterGui')
local Lighting=game:GetService('Lighting')
local plr=Players.LocalPlayer
local O=CFrame.new(4000,40,4000)
local function W(v) return (O*CFrame.new(v)).Position end
local C3=Color3.fromRGB
local V=Vector3.new
local CF=CFrame.new
pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
local function killChar(c) task.defer(function() c:Destroy() end) end
if plr.Character then killChar(plr.Character) end
plr.CharacterAdded:Connect(killChar)
local cam=workspace.CurrentCamera
cam.CameraType=Enum.CameraType.Scriptable
local gui=Instance.new('ScreenGui') gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=50 gui.Parent=plr:WaitForChild('PlayerGui')
local verde=Instance.new('Frame') verde.Size=UDim2.fromScale(1,1) verde.BackgroundColor3=C3(0,255,0) verde.BorderSizePixel=0 verde.Parent=gui
local negro=Instance.new('Frame') negro.Size=UDim2.fromScale(1,1) negro.BackgroundColor3=C3(0,0,0) negro.BackgroundTransparency=1 negro.BorderSizePixel=0 negro.Parent=gui
pcall(function() game:GetService('UserInputService').MouseIconEnabled=false end)
local B=workspace:WaitForChild('BosquePancho')
local Caras=require(RS:WaitForChild('Ep01'):WaitForChild('Caras'))
-- ===== helpers
local function cl(x) return math.clamp(x,0,1) end
local function sm(x) x=cl(x) return x*x*(3-2*x) end
local function lerp(a,b,k) return a+(b-a)*k end
local function seg(t,t0,t1) return sm((t-t0)/(t1-t0)) end
local function yawTo(fx,fz,tx,tz) return math.atan2(-(tx-fx),-(tz-fz)) end
local function lerpAng(a,b,k) local d=(b-a+math.pi)%(2*math.pi)-math.pi return a+d*k end
local function inR(t,a,b) return t>=a and t<b end
-- ===== luz
local cc=Lighting:FindFirstChildOfClass('ColorCorrectionEffect') or Instance.new('ColorCorrectionEffect',Lighting)
local bloom=Lighting:FindFirstChildOfClass('BloomEffect') or Instance.new('BloomEffect',Lighting)
local atm=Lighting:FindFirstChildOfClass('Atmosphere') or Instance.new('Atmosphere',Lighting)
for _,e in ipairs(Lighting:GetChildren()) do if e:IsA('SunRaysEffect') or e:IsA('DepthOfFieldEffect') then e.Enabled=false end end
pcall(function() Lighting.LightingStyle=Enum.LightingStyle.Realistic end)
Lighting.GlobalShadows=true Lighting.ShadowSoftness=0.15
local NOCHE={clock=0.5,bright=1.6,exp=0.35,amb=C3(30,36,58),oamb=C3(52,64,98),dens=0.42,acol=C3(36,48,78),adec=C3(16,22,40),haze=1.6,glare=0,sat=0.05,con=0.18,tint=C3(205,220,255),fog=C3(20,28,48)}
local OSCURA={clock=0.5,bright=1.4,exp=0.3,amb=C3(26,30,52),oamb=C3(46,56,90),dens=0.44,acol=C3(30,40,68),adec=C3(12,18,34),haze=1.8,glare=0,sat=-0.05,con=0.25,tint=C3(185,205,255),fog=C3(12,18,34)}
local ALBA={clock=6.35,bright=2.6,exp=0.25,amb=C3(90,80,90),oamb=C3(130,118,130),dens=0.33,acol=C3(255,200,170),adec=C3(255,150,110),haze=1.6,glare=0.4,sat=0.22,con=0.15,tint=C3(255,236,215),fog=C3(255,190,150)}
local function mixL(a,b,k)
	local o={} for kk,v in pairs(a) do local w=b[kk] if typeof(v)=='Color3' then o[kk]=v:Lerp(w,k) else o[kk]=lerp(v,w,k) end end return o
end
local function applyL(L)
	Lighting.ClockTime=L.clock Lighting.Brightness=L.bright Lighting.ExposureCompensation=L.exp
	Lighting.Ambient=L.amb Lighting.OutdoorAmbient=L.oamb
	atm.Density=L.dens atm.Offset=0.05 atm.Color=L.acol atm.Decay=L.adec atm.Haze=L.haze atm.Glare=L.glare
	cc.Saturation=L.sat cc.Contrast=L.con cc.TintColor=L.tint cc.Enabled=true
	bloom.Intensity=0.6 bloom.Size=24 bloom.Threshold=1.4 bloom.Enabled=true
end
Lighting.GeographicLatitude=30
-- ===== fuego
local fuego=B.Campamento.Fuego local luzF=fuego.Luz
local fireObj=fuego:FindFirstChildOfClass('Fire')
local humo=fuego:FindFirstChildOfClass('Smoke')
local brasas=B.Campamento.Brasas
local linterna=B.Campamento.Linterna local linVidrio=B.Campamento.LinternaVidrio
local LIN0,LINV0=linterna.CFrame,linVidrio.CFrame
-- ===== posiciones clave (locales)
local SIT=V(2.6,0.95,-0.4)
local HIDE=V(-12.5,0,-25.0)
local DEER2=V(-7.8,0,-22.6)
local DEER5=V(-2.8,0,1.2)
local TP=V(-4.5,0,-9.6)
local RP=V(6.5,0,1.5)
local BK=V(7.6,0,2.2)
local FE=V(-2.4,0,-1.9)
local DEXIT=V(-3,0,-8)
local DIN=V(-10.4,0,-6)
local FAR=V(80,-30,80)
local ySit=yawTo(SIT.X,SIT.Z,0,0)
local yRun1=yawTo(SIT.X,SIT.Z,HIDE.X,HIDE.Z)
local yDeer=yawTo(HIDE.X,HIDE.Z,DEER2.X,DEER2.Z)
local yRun2=yawTo(HIDE.X,HIDE.Z,TP.X,TP.Z)
local yRP=yawTo(RP.X,RP.Z,3.2,3.5)
local yFire=yawTo(BK.X,BK.Z,0,0)
local yToDeer=yawTo(BK.X,BK.Z,FE.X,FE.Z)
local RUNDIR=(TP-HIDE).Unit
-- ===== Max
local m=RS:WaitForChild('NoTocar'):WaitForChild('Max'):Clone() m.Name='MaxActor'
local hum=m:FindFirstChildOfClass('Humanoid')
hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
hum.RequiresNeck=false pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false) end)
local an=m:FindFirstChild('Animate') if an then an:Destroy() end
local hrp=m.HumanoidRootPart
local MP={}
for _,p in ipairs(m:GetDescendants()) do
	if p:IsA('BasePart') then p.Anchored=(p==hrp) p.CanCollide=false p.CanQuery=false p.CanTouch=false table.insert(MP,{p=p,tr=p.Transparency}) end
	if p:IsA('Decal') then table.insert(MP,{p=p,tr=p.Transparency}) end
end
local bcf,bsz=m:GetBoundingBox()
local ALT=hrp.Position.Y-(bcf.Position.Y-bsz.Y/2)
local MH=bsz.Y
print('MAXSIZE',MH,ALT)
m:PivotTo(O*CF(SIT))
m.Parent=workspace
pcall(Caras.crear,m)
for _,d in ipairs(m:GetDescendants()) do if (d:IsA('BasePart') or d:IsA('Decal')) and not table.find(MP,d) then local found=false for _,q in ipairs(MP) do if q.p==d then found=true break end end if not found then table.insert(MP,{p=d,tr=d.Transparency}) end end end
local maxHidden=false
local function setMaxHidden(h)
	if h==maxHidden then return end maxHidden=h
	for _,q in ipairs(MP) do if q.p.Parent then q.p.Transparency=h and 1 or q.tr end end
	for _,d in ipairs(m:GetDescendants()) do if d:IsA('SurfaceGui') or d:IsA('BillboardGui') then d.Enabled=not h end end
end
local animator=hum:FindFirstChildOfClass('Animator') or Instance.new('Animator',hum)
local function track(id,pri,loop) local a=Instance.new('Animation') a.AnimationId='rbxassetid://'..id local ok,t=pcall(function() return animator:LoadAnimation(a) end) if ok then t.Priority=pri t.Looped=loop return t end end
local idle=track(507766388,Enum.AnimationPriority.Idle,true)
local run=track(507767714,Enum.AnimationPriority.Movement,true)
local J={}
for _,d in ipairs(m:GetDescendants()) do if d:IsA('AnimationConstraint') and d.Attachment0 then J[d.Name]={a=d.Attachment0,b=d.Attachment0.CFrame} end end
-- ===== Max: raÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â­z
local function root(t)
	local x,y,z,yaw,pit=SIT.X,SIT.Y,SIT.Z,ySit,0
	if t<6.0 then
	elseif t<6.6 then y=lerp(SIT.Y,ALT,seg(t,6.0,6.45)) yaw=lerpAng(ySit,yRun1,seg(t,6.2,6.6))
	elseif t<9.0 then local k=cl((t-6.6)/2.4) k=k<0.85 and k/0.85*0.92 or 0.92+0.08*sm((k-0.85)/0.15)
		x=lerp(SIT.X,HIDE.X,k) z=lerp(SIT.Z,HIDE.Z,k) y=ALT+0.22*math.abs(math.sin((t-6.6)*11)) yaw=yRun1
	elseif t<19.2 then x,z,y=HIDE.X,HIDE.Z,ALT
		yaw=lerpAng(yRun1,yDeer,seg(t,9.0,9.3))
		if t>15.5 and t<16.9 then yaw=yDeer+0.6*math.sin((t-15.5)*2.4)*seg(t,15.5,15.8) end
		if t>16.9 and t<18.8 then x=HIDE.X+0.04*math.sin(t*40) end
		if t>=18.8 then yaw=lerpAng(yDeer,yRun2,seg(t,18.8,19.15)) end
	elseif t<20.5 then local k=cl((t-19.2)/1.3)
		x=lerp(HIDE.X,TP.X,k) z=lerp(HIDE.Z,TP.Z,k) y=ALT+0.22*math.abs(math.sin((t-19.2)*12)) yaw=yRun2
	elseif t<21.7 then local k=seg(t,20.5,20.85)
		x=TP.X+RUNDIR.X*1.4*k z=TP.Z+RUNDIR.Z*1.4*k y=lerp(ALT,0.72,k)+0.5*math.sin(k*math.pi) pit=-math.pi/2*k yaw=yRun2
	elseif t<23.3 then x,y,z,yaw=RP.X,ALT,RP.Z,yRP
	elseif t<28.5 then local k=seg(t,23.4,27.5)
		x=lerp(RP.X,BK.X,k) z=lerp(RP.Z,BK.Z,k) y=ALT yaw=lerpAng(yRP,yFire,seg(t,23.3,23.7))
	elseif t<33.8 then x,y,z=BK.X,ALT,BK.Z yaw=lerpAng(yFire,yToDeer,seg(t,30.6,31.0))
	end
	return V(x,y,z),yaw,pit
end
local function maxCF(t) local p,yaw,pit=root(t) return O*CF(p)*CFrame.Angles(0,yaw,0)*CFrame.Angles(pit,0,0) end
local A=function(x,y,z) return {x or 0,y or 0,z or 0} end
local SITP={RightHip=A(1.5),LeftHip=A(1.5),Waist=A(-0.1)}
local function plus(a,b) local o={} for k,v in pairs(a) do o[k]=v end for k,v in pairs(b) do o[k]=v end return o end
local WARM={RightShoulder=A(0.5,0,0.2),LeftShoulder=A(0.5,0,-0.2),RightElbow=A(1.2),LeftElbow=A(1.2)}
local HUG={RightShoulder=A(0.6,0,0.3),RightElbow=A(1.3),LeftShoulder=A(0.6,0,-0.3),LeftElbow=A(1.3)}
local KEYS={
	{0,0.1,plus(SITP,plus(WARM,{Neck=A(0.1)}))},
	{2.6,0.3,plus(SITP,plus(WARM,{Neck=A(0.2)}))},
	{4.6,0.35,plus(SITP,{Neck=A(-0.05,0.35),RightShoulder=A(0.3,0,0.2),LeftShoulder=A(0.3,0,-0.2),RightElbow=A(0.9),LeftElbow=A(0.9)})},
	{6.0,0.4,{Neck=A(0.1)}},
	{6.6,0.2,{}},
	{9.0,0.2,{Neck=A(0.1)}},
	{9.3,0.35,{Waist=A(0.7),Neck=A(0.2),RightShoulder=A(1.3,0,0.2),LeftShoulder=A(1.3,0,-0.2)}},
	{10.0,0.3,{Waist=A(0.7),Neck=A(0.2),RightShoulder=A(1.0,0,0.2),LeftShoulder=A(1.0,0,-0.2)}},
	{10.4,0.35,plus(HUG,{Neck=A(0.1)})},
	{11.5,0.3,{Neck=A(0.25),RightShoulder=A(1.4,0,0.5),RightElbow=A(0.1),LeftShoulder=A(0.6,0,-0.3),LeftElbow=A(1.3)}},
	{12.9,0.3,{Neck=A(0.3,0.1),RightShoulder=A(0.4,0,0.3),RightElbow=A(0.9),LeftShoulder=A(0.6,0,-0.3),LeftElbow=A(1.3)}},
	{14.0,0.4,plus(HUG,{Neck=A(0.15)})},
	{16.8,0.25,{Neck=A(0.05),RightShoulder=A(0.9,0,0.4),RightElbow=A(1.5),LeftShoulder=A(0.9,0,-0.4),LeftElbow=A(1.5),Waist=A(0.12)}},
	{18.9,0.2,plus(HUG,{})},
	{20.5,0.15,{RightShoulder=A(2.6,0,0.3),LeftShoulder=A(2.6,0,-0.3)}},
	{21.0,0.2,{RightShoulder=A(2.8),LeftShoulder=A(2.8)}},
	{21.7,0.15,{Neck=A(0.1)}},
	{21.9,0.25,{Neck=A(0.1),RightShoulder=A(2.7,0,-0.2),RightElbow=A(1.0)}},
	{22.6,0.25,{Neck=A(0.05),RightShoulder=A(1.5,0,0.1),RightElbow=A(1.5)}},
	{23.4,0.3,{Neck=A(0.1),RightShoulder=A(0.7,0,0.45),LeftShoulder=A(0.7,0,-0.45),RightElbow=A(1.3),LeftElbow=A(1.3),Waist=A(-0.1)}},
	{28.5,0.4,{Neck=A(0.2),RightShoulder=A(0.2,0,0.15),LeftShoulder=A(0.2,0,-0.15)}},
	{29.9,0.15,{Neck=A(-0.15),RightShoulder=A(1.2,0,0.5),LeftShoulder=A(1.2,0,-0.5),RightElbow=A(1.6),LeftElbow=A(1.6),Waist=A(-0.15)}},
	{31.0,0.35,{Neck=A(0.12),RightShoulder=A(0.2,0,0.1),RightElbow=A(1.6),LeftShoulder=A(0.2,0,-0.1),LeftElbow=A(1.6),Waist=A(-0.1)}},
	{33.8,0.05,plus(SITP,plus(WARM,{Neck=A(0.15)}))},
	{35.6,0.3,plus(SITP,{Neck=A(0.1,-0.55),RightShoulder=A(0.3,0,0.2),LeftShoulder=A(0.3,0,-0.2)})},
	{37.5,0.3,plus(SITP,{Neck=A(0.1),RightShoulder=A(2.6,0,-0.2),RightElbow=A(0.4)})},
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
local TALK={{2.6,5.6},{6.2,7.8},{11.5,13.8},{16.9,18.7},{21.8,23.0},{31.3,33.2},{37.6,39.4}}
local function talking(t) for _,r in ipairs(TALK) do if t>=r[1] and t<=r[2] then return true end end return false end
local function applyPose(t)
	local p=poseAt(t)
	if talking(t) and p.Neck then p.Neck[1]=p.Neck[1]+0.05*math.sin(t*17) p.Neck[2]=p.Neck[2]+0.03*math.sin(t*7) end
	if t>=21.9 and t<22.55 and p.RightShoulder then p.RightShoulder[3]=-0.2+0.3*math.sin((t-21.9)*14) end -- se sacude el sombrero
	if t>=37.7 and t<39.5 and p.RightShoulder then p.RightShoulder[3]=-0.2+0.35*math.sin((t-37.7)*12) end -- saluda
	for n,j in pairs(J) do local v=p[n] if v then j.a.CFrame=j.b*CFrame.Angles(v[1],v[2],v[3]) end end
end
local EXPR={{0,'feliz'},{2.6,'sospecha'},{4.6,'preocupado'},{6.2,'decidido'},{7.4,'feliz'},{11.5,'decidido'},{13.3,'feliz'},{15.4,'sospecha'},{16.6,'miedo'},{20.6,'sorpresa'},{21.7,'decidido'},{22.6,'feliz'},{23.4,'preocupado'},{25.5,'miedo'},{29.9,'sorpresa'},{31.2,'feliz'},{33.8,'feliz'},{35.6,'sorpresa'},{37.5,'feliz'}}
local lastE
local function exprAt(t) local e='normal' for _,k in ipairs(EXPR) do if k[1]<=t then e=k[2] end end if e~=lastE then lastE=e pcall(Caras.poner,m,e) end end
local lastBlink
local function blinkAt(t)
	local closed=((t%2.7)<0.12)
	if closed~=lastBlink then lastBlink=closed pcall(Caras.parpadear,m,closed) end
end
-- ===== props nuevos: ramas, tronco de las astas, anillos de respawn
local PROPS=Instance.new('Folder') PROPS.Name='Noche2Props' PROPS.Parent=workspace
local function part(n,s,col,mat,shape)
	local p=Instance.new('Part') p.Name=n p.Size=s p.Color=col p.Material=mat p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
	p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth if shape then p.Shape=shape end p.Parent=PROPS return p
end
local RAMAS={}
for i=1,5 do RAMAS[i]=part('Rama',V(2.6,0.22,0.22),C3(92+i*4,66,44),Enum.Material.Wood,Enum.PartType.Cylinder) end
local G0=O*CF(HIDE)*CFrame.Angles(0,yDeer,0)*CF(0,0.12,-1.6)
local rngS=Random.new(3)
local SCAT={}
for i=1,5 do
	local lat=V(-RUNDIR.Z,0,RUNDIR.X)
	local p=TP+RUNDIR*(2.2+i*0.45)+lat*((i-3)*0.7)
	SCAT[i]=O*CF(p.X,0.12,p.Z)*CFrame.Angles(0,rngS:NextNumber(0,6.28),0)
end
local function ramas(t,mcf)
	for i,r in ipairs(RAMAS) do
		if t<10.2 then r.CFrame=G0*CF(0,(i%2)*0.2,(i-3)*0.35)*CFrame.Angles(0,(i-3)*0.3,0)
		elseif t<20.55 then r.CFrame=mcf*CF(0,0.7,-0.95)*CF(0,(i%2)*0.22,(i-3)*0.2)*CFrame.Angles(0,(i-3)*0.08,0)
		elseif t<33.8 then r.CFrame=SCAT[i]
		else r.CFrame=O*CF(FAR) end
	end
end
local TRONCO=part('TroncoAstas',V(3.6,0.8,0.8),C3(80,58,40),Enum.Material.Wood,Enum.PartType.Cylinder)
local TRONCO_FUEGO=O*CF(0,0.55,0)*CFrame.Angles(0,0.6,0)
local ANILLO=part('Anillo',V(0.12,1,1),C3(80,255,200),Enum.Material.Neon,Enum.PartType.Cylinder) ANILLO.Transparency=1
local function anillo(t)
	local function ring(t0,pos)
		local k=cl((t-t0)/0.5)
		ANILLO.Size=V(0.12,1+7*k,1+7*k) ANILLO.CFrame=O*CF(pos.X,0.15+1.5*k,pos.Z)*CFrame.Angles(0,0,math.pi/2) ANILLO.Transparency=k
	end
	if inR(t,21.3,21.8) then ring(21.3,V(TP.X+RUNDIR.X*1.4,0,TP.Z+RUNDIR.Z*1.4))
	elseif inR(t,21.7,22.2) then ring(21.7,RP)
	else ANILLO.Transparency=1 ANILLO.CFrame=O*CF(FAR) end
end
-- ===== CIERVO: rig manual por grupos (igual que Night 1)
local deer=B.Ciervo
local R0=deer.WorldPivot
local function deerFrames(R,lean,armL,armR,legL,legR,headRot)
	local F={}
	F.root=R
	local Hp=R*CF(0,5,0)
	F.legL=Hp*CF(-0.75,0,0)*CFrame.Angles(legL,0,0)
	F.legR=Hp*CF(0.75,0,0)*CFrame.Angles(legR,0,0)
	local U=Hp*CFrame.Angles(-lean,0,0)
	F.upper=U
	F.armL=U*CF(-1.45,3.4,0)*CFrame.Angles(armL[1],0,armL[2])
	F.armR=U*CF(1.45,3.4,0)*CFrame.Angles(armR[1],0,-armR[2])
	F.head=U*CF(0,4.6,-0.25)*headRot
	return F
end
local base=deerFrames(R0,0,{0,0},{0,0},0,0,CFrame.identity)
local DP={} local neckPart
for _,p in ipairs(deer:GetDescendants()) do
	if p:IsA('BasePart') then
		local g=p:GetAttribute('G')
		if g=='neck' then neckPart=p elseif g and base[g] then table.insert(DP,{p=p,g=g,off=base[g]:ToObjectSpace(p.CFrame)}) end
	end
end
local ojoLuz=deer:FindFirstChild('LuzOjos',true)
local function deerState(t)
	local pos,yaw,lean=DEER5,yawTo(DEER5.X,DEER5.Z,0,0),0.12
	local armL,armR={0.1,0.06},{0.1,0.06}
	local legL,legR=0,0
	local hp,hy,hr=0.05,0,0
	local walking=false
	local yH=yawTo(DEER2.X,DEER2.Z,HIDE.X,HIDE.Z)
	if t<6.0 then hr=0.1*math.sin(t*0.8)
	elseif t<8.2 then pos=FAR
	elseif t<13.9 then pos=DEER2 yaw=yH lean=0.3 hp=0.15 armL={0.2,0.08} armR={0.2,0.08}
		if t>12.9 then hr=0.4*seg(t,12.9,13.3) end
	elseif t<15.3 then local k=cl((t-13.9)/1.4) pos=DEER2:Lerp(DEXIT,k)
		yaw=lerpAng(yH,yawTo(DEER2.X,DEER2.Z,DEXIT.X,DEXIT.Z),seg(t,13.9,14.2)) walking=true lean=0.25
	elseif t<28.0 then pos=FAR
	elseif t<29.2 then local k=cl((t-28.0)/1.2) pos=DIN:Lerp(FE,k) yaw=yawTo(DIN.X,DIN.Z,FE.X,FE.Z) walking=(k<1) lean=0.3
	elseif t<30.1 then pos=FE yaw=yawTo(FE.X,FE.Z,0,0)
		local k=seg(t,29.2,29.55)-seg(t,29.8,30.1) lean=lerp(0.3,1.0,k) hp=lerp(0.15,0.9,k)
	elseif t<33.8 then pos=FE yaw=lerpAng(yawTo(FE.X,FE.Z,0,0),yawTo(FE.X,FE.Z,BK.X,BK.Z),seg(t,30.6,31.1)) lean=0.3 hp=0.1
		armL={0.2,0.08} armR={0.2,0.08}
		if t>32.4 then hr=-0.3*seg(t,32.4,32.8) end
	end
	if walking then local s=math.sin(t*9) legL=0.45*s legR=-0.45*s armL={0.25+0.2*s,0.08} armR={0.25-0.2*s,0.08} end
	return O*CF(pos)*CFrame.Angles(0,yaw,0),lean,armL,armR,legL,legR,CFrame.Angles(-hp,hy,hr)
end
local function moveDeer(t)
	local R,lean,aL,aR,lL,lR,hr=deerState(t)
	local F=deerFrames(R,lean,aL,aR,lL,lR,hr)
	for _,d in ipairs(DP) do d.p.CFrame=F[d.g]*d.off end
	local a=(F.upper*CF(0,3.8,0)).Position
	local b=(F.head*CF(0,-0.5,0.35)).Position
	local len=(b-a).Magnitude
	neckPart.Size=V(0.62,0.62,math.max(0.2,len+0.3))
	neckPart.CFrame=CFrame.lookAt((a+b)/2,b)
	-- tronco: en las astas -> cae al fuego
	local enAstas=F.head*CF(0,1.9,0.1)
	if t<29.55 then TRONCO.CFrame=enAstas
	elseif t<29.85 then local k=cl((t-29.55)/0.3) local p=enAstas.Position:Lerp(TRONCO_FUEGO.Position,k*k)
		TRONCO.CFrame=CF(p)*enAstas.Rotation:Lerp(TRONCO_FUEGO.Rotation,k)
	else TRONCO.CFrame=TRONCO_FUEGO end
	if t>=33.8 then TRONCO.Color=C3(46,34,28) else TRONCO.Color=C3(80,58,40) end
	return F
end
-- ===== LOBOS
local wolves={}
for _,w in ipairs(B.Lobos:GetChildren()) do
	local piv=w.WorldPivot
	local B0=piv*CF(0,2.0,0)
	local fr={body=B0,head=B0*CF(0,0.75,-2.05),tail=B0,
		legFL=B0*CF(-0.5,-0.4,-1.15),legFR=B0*CF(0.5,-0.4,-1.15),legBL=B0*CF(-0.5,-0.4,1.15),legBR=B0*CF(0.5,-0.4,1.15)}
	local parts={}
	for _,p in ipairs(w:GetDescendants()) do if p:IsA('BasePart') then local g=p:GetAttribute('G') table.insert(parts,{p=p,g=g,off=fr[g]:ToObjectSpace(p.CFrame)}) end end
	table.insert(wolves,{m=w,S=w:GetAttribute('S'),T=w:GetAttribute('T'),parts=parts,ph=#wolves*0.7,isC=(w.Name=='LoboC')})
end
local ANG={150,190,230,270}
for i,w in ipairs(wolves) do
	local a=math.rad(ANG[i] or 200)
	w.TB=V(math.cos(a)*7.5,0,math.sin(a)*7.5) w.SB=w.TB*2.4 w.FL=w.TB*5.5
end
local MXL=HIDE
local WC=V(-3.4,0,-3.4)
local yWC=yawTo(WC.X,WC.Z,SIT.X,SIT.Z)
local function wolfState(i,w,t)
	if w.isC and t>=33.8 then return WC,yWC,0,0,true,true end
	local vis=inR(t,3.5,4.7) or inR(t,15.4,19.4) or inR(t,23.3,31.8)
	local pos,yaw,gait,growl=w.T,yawTo(w.T.X,w.T.Z,MXL.X,MXL.Z),0,0
	if t<15.4 then
	elseif t<23.3 then
		local d0=15.4+0.25*i
		if t<d0 then pos=w.S elseif t<18.2 then pos=w.S:Lerp(w.T,seg(t,d0,18.2)) gait=1 else pos=w.T growl=1 end
		yaw=yawTo(pos.X,pos.Z,MXL.X,MXL.Z)
	elseif t<29.9+0.1*i then
		local k=cl((t-23.3-0.3*i)/3.7)
		pos=w.SB:Lerp(w.TB,sm(k)) gait=(k<1) and 1 or 0 growl=(k>=1) and 1 or 0
		yaw=yawTo(pos.X,pos.Z,0,0)
	else
		local k=cl((t-29.9-0.1*i)/1.5)
		pos=w.TB:Lerp(w.FL,k*k) gait=2
		yaw=lerpAng(yawTo(w.TB.X,w.TB.Z,0,0),yawTo(w.TB.X,w.TB.Z,w.FL.X,w.FL.Z),seg(t,29.9+0.1*i,30.15+0.1*i))
	end
	return pos,yaw,gait,growl,false,vis
end
local function moveWolves(t)
	for i,w in ipairs(wolves) do
		local pos,yaw,gait,growl,lying,vis=wolfState(i,w,t)
		local R=O*CF(pos)*CFrame.Angles(0,yaw,0)
		local fr
		if lying then
			local B0=R*CF(0,1.05,0)
			local lf=1.35
			fr={body=B0,head=B0*CF(0,0.85,-2.05)*CFrame.Angles(0.15,0.1*math.sin(t*0.7),0),
				tail=B0*CF(0,0.35,1.6)*CFrame.Angles(0,0.5*math.sin(t*4),0)*CF(0,-0.35,-1.6),
				legFL=B0*CF(-0.5,-0.4,-1.15)*CFrame.Angles(lf,0,0),legFR=B0*CF(0.5,-0.4,-1.15)*CFrame.Angles(lf,0,0),
				legBL=B0*CF(-0.5,-0.4,1.15)*CFrame.Angles(lf,0,0),legBR=B0*CF(0.5,-0.4,1.15)*CFrame.Angles(lf,0,0)}
		else
			local B0=R*CF(0,2.0+(gait==2 and 0.15*math.abs(math.sin(t*16+w.ph)) or 0)-(growl*0.25),0)*CFrame.Angles(growl*0.12,0,0)
			local sw=gait==1 and 0.45*math.sin(t*7+w.ph) or (gait==2 and 0.9*math.sin(t*16+w.ph) or 0)
			fr={body=B0,
				head=B0*CF(0,0.75-growl*0.25,-2.05)*CFrame.Angles(-growl*0.2+0.05*math.sin(t*3+w.ph)*growl,0.12*math.sin(t*1.3+w.ph),0),
				tail=B0*CF(0,0.35,1.6)*CFrame.Angles(gait==2 and -0.5 or 0,0.3*math.sin(t*5+w.ph),0)*CF(0,-0.35,-1.6),
				legFL=B0*CF(-0.5,-0.4,-1.15)*CFrame.Angles(sw,0,0),legFR=B0*CF(0.5,-0.4,-1.15)*CFrame.Angles(-sw,0,0),
				legBL=B0*CF(-0.5,-0.4,1.15)*CFrame.Angles(-sw,0,0),legBR=B0*CF(0.5,-0.4,1.15)*CFrame.Angles(sw,0,0)}
		end
		for _,p in ipairs(w.parts) do p.p.CFrame=fr[p.g]*p.off end
		w.headCF=fr.head w.headPos=fr.head.Position
		local hide=not vis
		if hide~=w.hidden then w.hidden=hide for _,p in ipairs(w.parts) do p.p.Transparency=hide and 1 or 0 end end
		if w.isC then
			if lying then linterna.CFrame=fr.head*CF(0,-0.45,-1.45) linVidrio.CFrame=fr.head*CF(0,-0.4,-1.45)
			else linterna.CFrame=LIN0 linVidrio.CFrame=LINV0 end
		end
	end
end
-- ===== partÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â­culas
local function emitter(partA,pos,props)
	local a=Instance.new('Attachment') a.WorldPosition=pos a.Parent=partA
	local e=Instance.new('ParticleEmitter') e.Rate=0 e.Enabled=true
	for k,v in pairs(props) do e[k]=v end
	e.Parent=a return e
end
local NS=NumberSequence.new local NR=NumberRange.new
local SMOKE='rbxasset://textures/particles/smoke_main.dds'
local suelo=B.Suelo.Pasto
local hojasClaro=emitter(suelo,W(V(-14,7,-22)),{Color=ColorSequence.new(C3(60,90,40),C3(110,80,40)),Size=NS(0.25),Speed=NR(6,12),SpreadAngle=Vector2.new(60,60),Lifetime=NR(1.2,2),Acceleration=V(10,-4,0),Drag=1,Rotation=NR(0,360),RotSpeed=NR(-200,200),LightInfluence=1,EmissionDirection=Enum.NormalId.Right})
local hojasCamp=emitter(suelo,W(V(-4,5,0)),{Color=ColorSequence.new(C3(60,90,40),C3(110,80,40)),Size=NS(0.25),Speed=NR(6,12),SpreadAngle=Vector2.new(60,60),Lifetime=NR(1.2,2),Acceleration=V(10,-4,0),Drag=1,Rotation=NR(0,360),RotSpeed=NR(-200,200),LightInfluence=1,EmissionDirection=Enum.NormalId.Right})
local polvo=emitter(suelo,W(V(TP.X+RUNDIR.X*1.4,0.3,TP.Z+RUNDIR.Z*1.4)),{Texture=SMOKE,Color=ColorSequence.new(C3(120,110,100)),Transparency=NS({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(1,1)}),Size=NS({NumberSequenceKeypoint.new(0,0.8),NumberSequenceKeypoint.new(1,3)}),Speed=NR(4,9),SpreadAngle=Vector2.new(10,180),Lifetime=NR(0.5,1.0),Drag=3,EmissionDirection=Enum.NormalId.Top,Rotation=NR(0,360),LightInfluence=1})
local astillas=emitter(suelo,W(V(TP.X+RUNDIR.X*1.4,1.0,TP.Z+RUNDIR.Z*1.4)),{Color=ColorSequence.new(C3(110,80,52)),Size=NS(0.3),Speed=NR(8,14),SpreadAngle=Vector2.new(60,60),Lifetime=NR(0.6,1.1),Acceleration=V(0,-30,0),Rotation=NR(0,360),RotSpeed=NR(-300,300),LightInfluence=1,EmissionDirection=Enum.NormalId.Top})
local chispas=emitter(suelo,W(V(0,0.8,0)),{Color=ColorSequence.new(C3(255,200,90),C3(255,90,20)),LightEmission=1,Size=NS({NumberSequenceKeypoint.new(0,0.35),NumberSequenceKeypoint.new(1,0)}),Speed=NR(10,24),SpreadAngle=Vector2.new(40,40),Lifetime=NR(0.6,1.4),Acceleration=V(0,-6,0),Drag=1.5,EmissionDirection=Enum.NormalId.Top,LightInfluence=0})
local fired={}
local function once(name,t,at,fn) if t>=at and not fired[name] then fired[name]=true fn() end end
local function events(t)
	once('stand',t,6.0,function() if idle then idle:Play(0.2) end end)
	once('run',t,6.55,function() if idle then idle:Stop(0.1) end if run then run:Play(0.1) run:AdjustSpeed(1.4) end end)
	once('runS',t,8.95,function() if run then run:Stop(0.2) end if idle then idle:Play(0.2) end end)
	once('viento1',t,14.8,function() hojasClaro:Emit(45) end)
	once('viento2',t,15.05,function() hojasCamp:Emit(40) end)
	once('run2',t,19.15,function() if idle then idle:Stop(0.1) end if run then run:Play(0.1) run:AdjustSpeed(1.5) end end)
	once('trip',t,20.5,function() if run then run:Stop(0.05) end end)
	once('golpe',t,20.8,function() polvo:Emit(30) astillas:Emit(25) end)
	once('respawn',t,21.7,function() if idle then idle:Play(0) end end)
	once('flare',t,29.85,function() chispas:Emit(90) end)
	once('sit',t,33.8,function() if idle then idle:Stop(0) end end)
end
local function fireLevel(t)
	if t<14.8 then return 1
	elseif t<16.0 then return lerp(1,0.25,seg(t,14.8,16.0))
	elseif t<29.85 then return 0.15
	elseif t<30.4 then return lerp(0.15,2.3,seg(t,29.85,30.0))
	elseif t<33.8 then return lerp(2.3,1.3,seg(t,30.4,31.5))
	else return 1 end
end
local function props(t)
	local lv=fireLevel(t)
	local f=0.85+0.15*math.sin(t*11)+0.08*math.sin(t*23.7)
	if fireObj then
		if lv<0.3 then fireObj.Enabled=false else fireObj.Enabled=true fireObj.Size=math.clamp(4.5*lv,2,12) fireObj.Heat=10+6*math.max(0,lv-1) end
	end
	if humo then humo.Opacity=lv<0.3 and 0.12 or 0.06 end
	local dawnK=t>=33.8 and 0.5 or 1
	luzF.Brightness=3.2*math.max(lv,0.18)*f*dawnK luzF.Range=26*(0.45+0.55*math.min(lv,1.6))
	brasas.Color=C3(255,math.floor(lerp(60,100+30*f,math.min(lv,1))),30)
	-- ojos del ciervo
	local eb=1.5 if t>29.85 and t<31 then eb=5 end
	if ojoLuz then ojoLuz.Brightness=eb end
	-- luz
	if t<14.8 then applyL(NOCHE)
	elseif t<16.0 then applyL(mixL(NOCHE,OSCURA,seg(t,14.8,16.0)))
	elseif t<29.85 then applyL(OSCURA)
	elseif t<33.8 then applyL(mixL(OSCURA,NOCHE,seg(t,29.85,30.3)))
	else applyL(ALBA) end
end
-- ===== cÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¡mara {t0,t1,camA,camB,look,fov0,fov1,dutch}
local HEAD=V(0,2.35,0)
local SH={
	{0.0,1.2,{'rel',35,1.8,0.7},{'rel',30,1.45,0.75},{'mh',0.65},50,44,0},
	{1.2,2.6,{'rel',-40,1.1,0.85},{'rel',-35,0.95,0.85},{'mh',0.8},44,40,0},
	{2.6,3.7,V(-1.2,1.6,-2.4),V(-0.9,1.4,-2.0),V(0,0.6,0),48,44,0},
	{3.7,4.7,V(1.5,3.4,1.0),V(0.9,3.4,0.2),V(-16,3,-26),34,30,0},
	{4.7,6.0,{'rel',25,1.4,0.85},{'rel',30,1.25,0.85},{'mh',0.85},40,36,0},
	{6.0,7.0,{'rel',40,2.2,0.8},{'rel',45,2.0,0.8},{'mh',0.6},50,46,0},
	{7.0,8.2,V(1.8,1.2,-1.5),V(1.4,1.25,-2.0),{'mh',0.6},46,40,0},
	{8.2,9.3,V(-4,12,-8),V(-4.6,12.2,-9),V(-13,1,-21),55,52,0},
	{9.3,10.5,{'rel',-40,1.8,0.75},{'rel',-45,1.6,0.75},{'mh',0.45},46,42,0},
	{10.5,11.5,{'rel',170,1.0,0.45},{'rel',175,0.9,0.5},{'deer'},56,50,6},
	{11.5,13.0,{'rel',-30,1.4,0.9},{'rel',-25,1.25,0.9},{'mh',0.85},40,36,0},
	{13.0,14.0,{'rel',150,0.8,1.05},{'rel',155,0.75,1.05},{'deer'},46,42,-5},
	{14.0,15.0,V(-11.8,4.8,-31.5),V(-11.8,4.8,-30.6),V(-11.8,4.0,-21.0),50,48,0},
	{15.0,16.0,V(1.8,1.4,1.8),V(1.3,1.2,1.3),V(0,0.5,0),44,40,0},
	{16.0,16.9,{'ots',3,0.9,0.95},{'ots',3,0.8,0.95},{'wolf',3},42,38,0},
	{16.9,18.8,{'rel',-20,1.3,0.9},{'rel',-15,1.15,0.9},{'mh',0.85},38,34,5},
	{18.8,19.4,V(-7.5,2.2,-15),V(-7.8,2.1,-15.6),{'mh',0.6},44,40,0},
	{19.4,20.5,{'rel',10,2.6,0.7},{'rel',5,2.3,0.7},{'mh',0.6},42,38,0},
	{20.5,21.6,V(-1.5,6.5,-4.5),V(-2.0,5.0,-5.4),V(-3.9,0.8,-8.4),48,44,-6},
	{21.6,23.4,{'rel',0,1.9,0.8},{'rel',0,1.6,0.8},{'mh',0.7},42,38,0},
	{23.4,24.6,V(1.6,1.3,1.6),V(1.6,1.0,1.6),V(0,0.3,0),44,42,0},
	{24.6,25.8,V(-2.5,1.2,-1.5),V(-2.7,1.1,-1.8),{'wolf',2},40,36,0},
	{25.8,27.0,{'rel',20,1.5,0.9},{'rel',20,1.35,0.9},{'mh',0.85},40,36,0},
	{27.0,28.2,V(0,22,2),V(0,19,1.5),V(0,0,0),55,55,0},
	{28.2,29.3,V(-3.5,4.5,5.5),V(-3.6,4.6,5.0),{'deer'},48,44,0},
	{29.3,29.9,V(-0.6,3.0,2.6),V(-0.5,2.6,2.3),V(-0.6,1.2,-0.6),44,40,0},
	{29.9,31.2,V(8.5,6.5,9.5),V(9.2,7.2,10.3),V(-2,2,-1.5),52,56,0},
	{31.2,33.8,{'rel',-25,1.4,0.9},{'rel',-25,1.25,0.9},{'mh',0.85},38,35,0},
	{33.8,35.2,V(13,6.5,11),V(12,6,10),V(-0.5,2,-0.5),52,48,0},
	{35.2,36.4,V(1.9,2.7,-4.0),V(1.6,2.6,-3.8),{'wolfN','LoboC'},40,36,0},
	{36.4,37.6,{'rel',30,1.4,1.0},{'rel',30,1.25,1.0},{'mh',0.85},40,36,0},
	{37.6,40.0,V(6,3.8,6.5),V(9.5,13,10),V(-0.2,2.2,0),48,56,0},
}
local function shotAt(t) for i,s in ipairs(SH) do if t>=s[1] and t<s[2] then return i,s end end return #SH,SH[#SH] end
local lastShot=0
local rng=Random.new(7)
local function wolfByName(n) for _,w in ipairs(wolves) do if w.m.Name==n then return w end end end
local function camera(t,mcf,F)
	local i,s=shotAt(t)
	if i~=lastShot then lastShot=i print('SHOT',i,s[1],s[2]) end
	local k=sm((t-s[1])/(s[2]-s[1]))
	local p
	if typeof(s[3])=='table' and s[3][1]=='ots' then
		local w=wolves[s[3][2]] local tgt=(w and w.headPos) or hrp.Position+V(0,0,-1)
		local dir=hrp.Position-tgt dir=V(dir.X,0,dir.Z).Unit
		p=CF(hrp.Position+dir*lerp(s[3][3],s[4][3],k)*MH+V(0,lerp(s[3][4],s[4][4],k)*MH-ALT,0))
	elseif typeof(s[3])=='table' then
		local _,yaw=root(t)
		local a=math.rad(lerp(s[3][2],s[4][2],k)) local d=lerp(s[3][3],s[4][3],k)*MH local h=lerp(s[3][4],s[4][4],k)*MH-ALT
		local f=V(-math.sin(yaw+a),0,-math.cos(yaw+a))
		p=CF(hrp.Position+(O.Rotation*f)*d+V(0,h,0))
	else p=O*CF(s[3]:Lerp(s[4],k)) end
	local look
	local L=s[5]
	if typeof(L)=='Vector3' then look=W(L)
	elseif L[1]=='mh' then look=hrp.Position+V(0,L[2]*MH-ALT,0)
	elseif L[1]=='max' then look=mcf.Position+O.Rotation*L[2]
	elseif L[1]=='deer' then look=F.head.Position+V(0,-0.2,0)
	elseif L[1]=='wolf' then look=wolves[L[2]] and wolves[L[2]].headPos or W(V(-14,2,-30))
	elseif L[1]=='wolfN' then local w=wolfByName(L[2]) look=w and w.headPos or W(WC) end
	local fov=lerp(s[6],s[7],k)
	local amp=0
	if t>20.75 and t<21.0 then amp=0.07 end
	if t>29.8 and t<30.8 then amp=0.15*(1-(t-29.8)) end
	local shake=amp>0 and V(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*amp or V()
	cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.Focus=CFrame.new(look)
	cam.FieldOfView=fov
	cam.CFrame=CFrame.lookAt(p.Position+shake,look)*CFrame.Angles(0,0,math.rad(90+s[8]))
end
-- ===== run
if idle then idle:Play(0) end
task.wait(2)
local T0=os.clock()+1.5
print('READY T0 fijado')
local DUR=40.0
local done=false
MINIT=script:GetAttribute('MINIT') PREV=script:GetAttribute('PREVIEW') lastPrev=0 PLIST={} for n in string.gmatch(script:GetAttribute('PREVLIST') or '','%d+') do table.insert(PLIST,tonumber(n)) end if #PLIST==0 then for i=1,#SH do PLIST[i]=i end end
lastT=0
local function frame(tt)
	lastT=tt
	local mcf=maxCF(tt)
	m:PivotTo(mcf)
	setMaxHidden(tt>=21.5 and tt<21.7)
	applyPose(tt) exprAt(tt) blinkAt(tt)
	local F=moveDeer(tt)
	moveWolves(tt) ramas(tt,mcf) anillo(tt) props(tt) events(tt) camera(tt,mcf,F)
end
RunS.RenderStepped:Connect(function()
	local t=os.clock()-T0
	if t<0 then verde.BackgroundTransparency=0 negro.BackgroundTransparency=1 frame(0) return end
	verde.BackgroundTransparency=1
	local tt=math.min(t,DUR)
	if MINIT then frame(MINIT) return end
	if PREV then
		local idx=PLIST[math.min(#PLIST,math.floor(t/3.0)+1)] local s=SH[idx]
		tt=s[1]+(s[2]-s[1])*0.6
		if idx~=lastPrev then lastPrev=idx print('PREV',idx,tt) end
		frame(tt) return
	end
	frame(tt)
	local flash=(t>33.65 and t<33.95) and 1-math.abs(t-33.8)/0.15 or 0
	negro.BackgroundTransparency=1-math.max(seg(t,39.3,DUR),flash)
	if t>=DUR and not done then done=true print('DONE') end
end)
]==] s.Parent=SPS s:SetAttribute('MINIT',17.7) print('MINI OK',#s.Source)