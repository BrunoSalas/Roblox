local o=game.StarterPlayer.StarterPlayerScripts:FindFirstChild('Rodaje_Ciervo') if o then o:Destroy() end local s=Instance.new('LocalScript') s.Name='Rodaje_Ciervo' s.Source=[==[-- Rodaje_Ciervo (LocalScript en StarterPlayerScripts): "Max y el ciervo que no se va"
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
local brasas=B.Campamento.Brasas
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
m:PivotTo(O*CF(3.5,0.72,1))
m.Parent=workspace
pcall(Caras.crear,m)
local mano=m:FindFirstChild('RightHand',true) or m:FindFirstChild('Right Arm',true)
local animator=hum:FindFirstChildOfClass('Animator') or Instance.new('Animator',hum)
local function track(id,pri,loop) local a=Instance.new('Animation') a.AnimationId='rbxassetid://'..id local ok,t=pcall(function() return animator:LoadAnimation(a) end) if ok then t.Priority=pri t.Looped=loop return t end end
local idle=track(507766388,Enum.AnimationPriority.Idle,true)
local run=track(507767714,Enum.AnimationPriority.Movement,true)
local J={}
for _,d in ipairs(m:GetDescendants()) do if d:IsA('AnimationConstraint') and d.Attachment0 then J[d.Name]={a=d.Attachment0,b=d.Attachment0.CFrame} end end
-- ===== Max: raíz
local P0=V(3.5,0.72,1.0)
local HIDE=V(-14,0,-22.2)
local yRun=yawTo(3.5,1.0,-14,-22.2)
local DEER2=V(-9.5,0,-23.5)
local DEER3=V(-11.5,0,-25.5)
local yDeer=yawTo(-14,-22.2,-9.5,-23.5)
local yDeer3=yawTo(-14,-22.2,-11.5,-25.5)
local SIT=V(2.6,0.95,-0.4)
local DEER5=V(-2.8,0,1.2)
local ySit=yawTo(2.6,-0.4,-2.8,1.2)
local function root(t)
	local x,y,z,yaw,pit=0,ALT,0,0,0
	if t<4.05 then x,y,z=P0.X,P0.Y,P0.Z pit=math.pi/2
		if t>3.2 then y=P0.Y+0.06*math.sin((t-3.2)*30)*(1-seg(t,3.2,4.05)) end
	elseif t<4.6 then local k=seg(t,4.05,4.55)
		x,z=P0.X,P0.Z pit=lerp(math.pi/2,0,k) y=lerp(P0.Y,ALT,k)+0.6*math.sin(k*math.pi) yaw=lerpAng(0,yRun,k)
	elseif t<7.4 then local k=cl((t-4.6)/2.8) k=k<0.85 and k/0.85*0.92 or 0.92+0.08*sm((k-0.85)/0.15)
		x=lerp(P0.X,HIDE.X,k) z=lerp(P0.Z,HIDE.Z,k) y=ALT+0.22*math.abs(math.sin((t-4.6)*11)) yaw=yRun
	elseif t<30.7 then x,z=HIDE.X,HIDE.Z
		if t<9.35 then yaw=lerpAng(yRun,0,seg(t,7.4,7.75))
		elseif t<21.0 then yaw=lerpAng(0,yDeer,seg(t,9.35,9.6))
		elseif t<23.1 then yaw=lerpAng(yDeer,0,seg(t,21.0,21.4))
		elseif t<28.2 then yaw=lerpAng(0,yDeer,seg(t,23.1,23.4))
		else yaw=lerpAng(yDeer,yDeer3,seg(t,28.2,28.5)) end
		if t>9.35 and t<9.6 then y=ALT+0.25*math.sin(seg(t,9.35,9.6)*math.pi) end
		if t>21.4 and t<23.1 then x=HIDE.X+0.04*math.sin(t*40) end
	else x,y,z=SIT.X,SIT.Y,SIT.Z yaw=ySit end
	return V(x,y,z),yaw,pit
end
local function maxCF(t) local p,yaw,pit=root(t) return O*CF(p)*CFrame.Angles(0,yaw,0)*CFrame.Angles(pit,0,0) end
local A=function(x,y,z) return {x or 0,y or 0,z or 0} end
local SITP={RightHip=A(1.5),LeftHip=A(1.5),Waist=A(-0.1)}
local function plus(a,b) local o={} for k,v in pairs(a) do o[k]=v end for k,v in pairs(b) do o[k]=v end return o end
local KEYS={
	{0,0.1,{RightShoulder=A(0,0,0.15),LeftShoulder=A(0,0,-0.15)}},
	{3.4,0.3,{Neck=A(0.25),RightShoulder=A(0.3,0,0.3),LeftShoulder=A(0.3,0,-0.3)}},
	{4.05,0.2,{}},
	{7.4,0.2,{Neck=A(0.1),RightShoulder=A(0,0,0.25),LeftShoulder=A(0,0,-0.25),Waist=A(-0.08)}},
	{7.9,0.3,{Neck=A(0.12),RightShoulder=A(0.2,0,0.1),RightElbow=A(1.6),LeftShoulder=A(0.2,0,-0.1),LeftElbow=A(1.6),Waist=A(-0.1)}}, -- manos en la cadera / relajado
	{9.35,0.15,{Neck=A(0.15),RightShoulder=A(0.6,0,0.5),LeftShoulder=A(0.6,0,-0.5),RightElbow=A(1.0),LeftElbow=A(1.0)}},
	{10.0,0.3,{Neck=A(0.35),RightShoulder=A(0.4,0,0.25),LeftShoulder=A(0.4,0,-0.25),RightElbow=A(0.9),LeftElbow=A(0.9)}},
	{11.3,0.35,{Neck=A(0.15),RightShoulder=A(1.25),RightElbow=A(1.0)}},
	{12.3,0.35,{Neck=A(0.2),RightShoulder=A(1.2),RightElbow=A(0.95),LeftShoulder=A(0.9,0,-0.6),LeftElbow=A(0.4)}},
	{13.9,0.35,{Neck=A(0.2,0.2),RightShoulder=A(1.2),RightElbow=A(0.95),LeftShoulder=A(0.4,0,-1.1),LeftElbow=A(0.2)}},
	{15.4,0.3,{Neck=A(0.25),RightShoulder=A(1.35),RightElbow=A(0.6),LeftShoulder=A(0.1,0,-0.2)}},
	{16.55,0.2,{Neck=A(0.3),RightShoulder=A(1.35),RightElbow=A(0.6)}},
	{17.05,0.15,{Neck=A(-0.05),RightShoulder=A(1.3),RightElbow=A(0.7),Waist=A(0.12)}},
	{17.9,0.4,{Neck=A(-0.15),RightShoulder=A(0.15,0,0.1),LeftShoulder=A(0.1,0,-0.1),Waist=A(0.05)}},
	{20.4,0.4,{Neck=A(0.1,0.3)}},
	{21.0,0.25,{Neck=A(0.05),RightShoulder=A(0.7,0,0.45),LeftShoulder=A(0.7,0,-0.45),RightElbow=A(1.3),LeftElbow=A(1.3),Waist=A(0.15)}},
	{23.3,0.3,{Neck=A(-0.1),RightShoulder=A(0.2,0,0.1),LeftShoulder=A(0.1,0,-0.1)}},
	{24.2,0.25,{Neck=A(0.05),RightShoulder=A(2.6,0,-0.2),RightElbow=A(0.4)}},
	{25.4,0.3,{Neck=A(0.1),RightShoulder=A(0.6,0,0.45),LeftShoulder=A(0.6,0,-0.45),RightElbow=A(1.3),LeftElbow=A(1.3),Waist=A(0.15)}},
	{27.0,0.3,{Neck=A(0.2,-0.2),RightShoulder=A(0.4,0,0.3),LeftShoulder=A(0.4,0,-0.3),RightElbow=A(0.8),LeftElbow=A(0.8)}},
	{28.5,0.4,{Neck=A(0.25),RightShoulder=A(0.2,0,0.15),LeftShoulder=A(0.2,0,-0.15)}},
	{30.7,0.05,plus(SITP,{Neck=A(0.15)})},
	{32.0,0.3,plus(SITP,{Neck=A(0.2),RightShoulder=A(1.6,0,-0.1),RightElbow=A(0.15)})},
	{33.5,0.4,plus(SITP,{Neck=A(0.15)})},
	{35.0,0.25,plus(SITP,{Neck=A(0.1,0.15),RightShoulder=A(0.7,0,0.4),LeftShoulder=A(0.7,0,-0.4),RightElbow=A(1.4),LeftElbow=A(1.4)})},
	{36.3,0.5,plus(SITP,{Neck=A(0.15)})},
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
local TALK={{2.3,4.05},{7.7,9.3},{10.0,11.3},{12.3,16.55},{17.9,19.4},{23.3,25.4},{28.6,30.7},{32.0,33.4},{35.0,36.2}}
local function talking(t) for _,r in ipairs(TALK) do if t>=r[1] and t<=r[2] then return true end end return false end
local function applyPose(t)
	local p=poseAt(t)
	if talking(t) and p.Neck then p.Neck[1]=p.Neck[1]+0.05*math.sin(t*17) p.Neck[2]=p.Neck[2]+0.03*math.sin(t*7) end
	if t>=24.2 and t<25.0 and p.RightElbow then p.RightElbow[3]=(p.RightElbow[3] or 0) p.RightShoulder[3]=-0.2+0.35*math.sin((t-24.2)*12) end -- adiós con la mano
	if t>=35.0 and t<36.2 and p.Neck then p.Neck[2]=p.Neck[2]+0.08*math.sin(t*9) end
	for n,j in pairs(J) do local v=p[n] if v then j.a.CFrame=j.b*CFrame.Angles(v[1],v[2],v[3]) end end
end
local EXPR={{0,'normal'},{2.1,'sospecha'},{3.4,'preocupado'},{4.05,'miedo'},{7.5,'decidido'},{8.3,'feliz'},{9.35,'sorpresa'},{9.9,'miedo'},{11.3,'decidido'},{13.5,'feliz'},{16.6,'sorpresa'},{17.9,'preocupado'},{20.4,'sospecha'},{21.0,'miedo'},{23.3,'preocupado'},{25.6,'miedo'},{26.9,'sorpresa'},{29.5,'feliz'},{30.7,'feliz'},{33.8,'sorpresa'},{34.6,'miedo'},{36.3,'preocupado'}}
local lastE
local function exprAt(t) local e='normal' for _,k in ipairs(EXPR) do if k[1]<=t then e=k[2] end end if e~=lastE then lastE=e pcall(Caras.poner,m,e) end end
local lastBlink
local function blinkAt(t)
	local closed=(t<2.1) or ((t%2.7)<0.12)
	if closed~=lastBlink then lastBlink=closed pcall(Caras.parpadear,m,closed) end
end
-- ===== CIERVO: rig manual por grupos
local deer=B.Ciervo
local R0=deer.WorldPivot
local function deerFrames(R,lean,armL,armR,legL,legR,headRot,headOverride)
	local F={}
	F.root=R
	local Hp=R*CF(0,5,0)
	F.legL=Hp*CF(-0.75,0,0)*CFrame.Angles(legL,0,0)
	F.legR=Hp*CF(0.75,0,0)*CFrame.Angles(legR,0,0)
	local U=Hp*CFrame.Angles(-lean,0,0)
	F.upper=U
	F.armL=U*CF(-1.45,3.4,0)*CFrame.Angles(armL[1],0,armL[2])
	F.armR=U*CF(1.45,3.4,0)*CFrame.Angles(armR[1],0,-armR[2])
	F.head=headOverride or (U*CF(0,4.6,-0.25)*headRot)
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
local ojos={} for _,p in ipairs(deer:GetDescendants()) do if p.Name=='Ojo' then table.insert(ojos,p) end end
local MAPA=B.Mapa
local function mapCF(mcf)
	if not mano then return mcf*CF(0.6,0.5,-1.2) end
	local _,yaw=root(lastT or 0)
	local rot=O.Rotation*CFrame.Angles(0,yaw,0)
	return CF(mano.Position+rot.LookVector*0.45+V(0,0.25,0))*rot*CFrame.Angles(-math.rad(58),0,0)
end
lastT=0
local function deerState(t,mcf)
	-- devuelve posición local, yaw, lean, brazos, piernas, rot de cabeza, override de cabeza
	local pos,yaw,lean=V(3.5,0,6.4),0,0.95
	local armL,armR={0.15,0.1},{0.15,0.1}
	local legL,legR=0,0
	local hp,hy,hr=0.45,0,0  -- pitch, yaw, roll de cabeza
	local over=nil
	if t<9.3 then
		lean=lerp(0.95,0.35,seg(t,4.0,5.0)) hp=lerp(0.45,0.1,seg(t,4.0,5.0))
		hr=0.12*math.sin(t*0.9)
		armL={0.5*lean,0.05} armR={0.5*lean,0.05}
	elseif t<25.4 then
		pos=DEER2 yaw=yawTo(-9.5,-23.5,-14,-22.2) lean=0.3 hp=0.15
		armL={0.2,0.08} armR={0.2,0.08}
		if t>12.8 and t<16.5 then hr=0.38*math.sin((t-12.8)*1.1) hy=0.1*math.sin((t-12.8)*0.7) end
		if t>=16.55 and t<17.55 then lean=lerp(0.3,0.95,seg(t,16.55,16.95)-seg(t,17.1,17.55)) end
		if t>=17.3 and t<18.7 then hp=0.15+0.12*math.abs(math.sin((t-17.3)*14)) end
		if t>20.4 and t<25.4 then hp=0.1 hy=0.35*math.sin((t-20.4)*0.6) end
	else
		local k=seg(t,25.4,26.0)
		pos=DEER2:Lerp(DEER3,k)
		local yw=yawTo(-11.5,-25.5,-14,-29)
		yaw=lerpAng(yawTo(-9.5,-23.5,-14,-22.2),yw,seg(t,25.4,25.7))
		if t>25.4 and t<26.0 then local s=math.sin((t-25.4)*16) legL=0.45*s legR=-0.45*s end
		lean=lerp(0.3,-0.12,seg(t,25.8,26.1))
		local rk=seg(t,25.9,26.15)-seg(t,27.0,27.5)
		armL={lerp(0.2,0.5,rk),lerp(0.08,1.5,rk)} armR={lerp(0.2,0.5,rk),lerp(0.08,1.5,rk)}
		hp=lerp(0.1,-0.55,rk) if t>26.0 and t<27.0 then hr=0.08*math.sin(t*45) end
		lean=lerp(lean,0.25,seg(t,27.2,27.8))
		if t>28.2 then yaw=lerpAng(yw,yawTo(-11.5,-25.5,-14,-22.2),seg(t,28.2,28.9)) hp=0.25 end
		if t>=30.7 then
			pos=DEER5 yaw=math.pi/2 lean=0.12 hp=0.05 armL={0.1,0.06} armR={0.1,0.06} legL,legR=0,0 hr=0
			hy=math.pi*seg(t,33.8,34.45) hp=0.05+0.25*seg(t,33.8,34.45)
			if t>34.45 then hr=0.25*seg(t,34.45,34.9) end
		end
	end
	local R=O*CF(pos)*CFrame.Angles(0,yaw,0)
	-- mordida del mapa
	if t>=16.55 and t<17.6 then
		local F0=deerFrames(R,lean,armL,armR,legL,legR,CFrame.Angles(-hp,hy,hr))
		local k=seg(t,16.6,16.98)-seg(t,17.12,17.55)
		local tgtPos=mapCF(mcf).Position
		local hpos=F0.head.Position
		local look=(tgtPos-hpos)
		local want=tgtPos-look.Unit*1.55+V(0,0.25,0)
		local bite=CFrame.lookAt(want,tgtPos+V(0,0.25,0))
		local hc=F0.head:Lerp(bite,k)
		over=hc
	end
	return R,lean,armL,armR,legL,legR,CFrame.Angles(-hp,hy,hr),over
end
local function moveDeer(t,mcf)
	local R,lean,aL,aR,lL,lR,hr,over=deerState(t,mcf)
	local F=deerFrames(R,lean,aL,aR,lL,lR,hr,over)
	for _,d in ipairs(DP) do d.p.CFrame=F[d.g]*d.off end
	local a=(F.upper*CF(0,3.8,0)).Position
	local b=(F.head*CF(0,-0.5,0.35)).Position
	local len=(b-a).Magnitude
	neckPart.Size=V(0.62,0.62,math.max(0.2,len+0.3))
	neckPart.CFrame=CFrame.lookAt((a+b)/2,b)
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
	table.insert(wolves,{m=w,S=w:GetAttribute('S'),T=w:GetAttribute('T'),parts=parts,ph=#wolves*0.7})
end
local MXL=V(-14,0,-22.2)
local function moveWolves(t)
	for i,w in ipairs(wolves) do
		local S,T=w.S,w.T
		local dir=(T-MXL).Unit
		local Fl=T+dir*30
		local pos,face,gait,growl=S,MXL,0,0
		local d0=20.3+0.25*i
		if t<d0 then pos=S
		elseif t<23.0 then local k=seg(t,d0,23.0) pos=S:Lerp(T,k) gait=(k<0.98) and 1 or 0
		elseif t<26.6+0.1*i then pos=T growl=1
		else
			local k=cl((t-26.6-0.1*i)/1.5)
			pos=T:Lerp(Fl,k*k) face=Fl+dir gait=2
		end
		if t>26.6+0.1*i then
			local tk=seg(t,26.6+0.1*i,26.85+0.1*i)
			local yA=yawTo(pos.X,pos.Z,MXL.X,MXL.Z) local yB=yawTo(pos.X,pos.Z,Fl.X,Fl.Z)
			w.yaw=lerpAng(yA,yB,tk)
		else w.yaw=yawTo(pos.X,pos.Z,face.X,face.Z) end
		local R=O*CF(pos)*CFrame.Angles(0,w.yaw,0)
		local B0=R*CF(0,2.0+(gait==2 and 0.15*math.abs(math.sin(t*16+w.ph)) or 0)-(growl*0.25),0)*CFrame.Angles(growl*0.12,0,0)
		local sw=gait==1 and 0.45*math.sin(t*7+w.ph) or (gait==2 and 0.9*math.sin(t*16+w.ph) or 0)
		local fr={body=B0,
			head=B0*CF(0,0.75-growl*0.25,-2.05)*CFrame.Angles(-growl*0.2+0.05*math.sin(t*3+w.ph)*growl,0.12*math.sin(t*1.3+w.ph),0),
			tail=B0*CF(0,0.35,1.6)*CFrame.Angles(gait==2 and -0.5 or 0,0.3*math.sin(t*5+w.ph),0)*CF(0,-0.35,-1.6),
			legFL=B0*CF(-0.5,-0.4,-1.15)*CFrame.Angles(sw,0,0),legFR=B0*CF(0.5,-0.4,-1.15)*CFrame.Angles(-sw,0,0),
			legBL=B0*CF(-0.5,-0.4,1.15)*CFrame.Angles(-sw,0,0),legBR=B0*CF(0.5,-0.4,1.15)*CFrame.Angles(sw,0,0)}
		for _,p in ipairs(w.parts) do p.p.CFrame=fr[p.g]*p.off end
		w.headPos=fr.head.Position
		local hide=(t<19.4) or (t>=30.7)
		if hide~=w.hidden then w.hidden=hide for _,p in ipairs(w.parts) do p.p.Transparency=hide and 1 or 0 end end
	end
end
-- ===== partículas
local function emitter(part,pos,props)
	local a=Instance.new('Attachment') a.WorldPosition=pos a.Parent=part
	local e=Instance.new('ParticleEmitter') e.Rate=0 e.Enabled=true
	for k,v in pairs(props) do e[k]=v end
	e.Parent=a return e
end
local NS=NumberSequence.new local NR=NumberRange.new
local SMOKE='rbxasset://textures/particles/smoke_main.dds'
local suelo=B.Suelo.Pasto
local polvoRugido=emitter(suelo,W(V(-11.5,0.3,-25.5)),{Texture=SMOKE,Color=ColorSequence.new(C3(120,110,100)),Transparency=NS({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(1,1)}),Size=NS({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,4)}),Speed=NR(10,18),SpreadAngle=Vector2.new(10,180),Lifetime=NR(0.6,1.2),Drag=3,EmissionDirection=Enum.NormalId.Right,Rotation=NR(0,360),LightInfluence=1})
local hojas=emitter(suelo,W(V(-11.5,6,-25.5)),{Color=ColorSequence.new(C3(60,90,40),C3(110,80,40)),Size=NS(0.25),Speed=NR(6,14),SpreadAngle=Vector2.new(180,180),Lifetime=NR(1,1.8),Acceleration=V(0,-8,0),Drag=1.5,Rotation=NR(0,360),RotSpeed=NR(-200,200),LightInfluence=1})
local papel=emitter(MAPA,MAPA.Position,{Color=ColorSequence.new(C3(236,222,186)),Size=NS(0.16),Speed=NR(3,7),SpreadAngle=Vector2.new(180,180),Lifetime=NR(0.5,0.9),Acceleration=V(0,-20,0),Drag=1,Rotation=NR(0,360),RotSpeed=NR(-300,300),LightInfluence=1})
local fired={}
local function once(name,t,at,fn) if t>=at and not fired[name] then fired[name]=true fn() end end
local function events(t)
	once('run',t,4.55,function() if idle then idle:Stop(0.1) end if run then run:Play(0.1) run:AdjustSpeed(1.5) end end)
	once('runS',t,7.35,function() if run then run:Stop(0.2) end if idle then idle:Play(0.2) end end)
	once('chomp',t,17.0,function() papel.Parent.WorldPosition=MAPA.Position papel:Emit(18) end)
	once('rugido',t,26.0,function() polvoRugido:Emit(40) hojas:Emit(50) end)
	once('idleSit',t,30.7,function() if idle then idle:Stop(0) end end)
end
local function props(t,mcf)
	-- fuego
	local f=0.85+0.15*math.sin(t*11)+0.08*math.sin(t*23.7)
	local fireOn=(t<4.6) or (t>=30.7)
	luzF.Brightness=(t>=30.7 and 1.6 or 3.2)*f luzF.Range=26
	brasas.Color=C3(255,math.floor(100+30*f),30)
	-- mapa
	if t>=11.75 and t<17.0 then MAPA.Transparency=0 MAPA.CFrame=mapCF(mcf) else MAPA.Transparency=1 MAPA.CFrame=O*CF(0,-20,0) end
	if MAPA.Transparency==1 then for _,d in ipairs(MAPA:GetDescendants()) do if d:IsA('SurfaceGui') then d.Enabled=false end end else for _,d in ipairs(MAPA:GetDescendants()) do if d:IsA('SurfaceGui') then d.Enabled=true end end end
	-- ojos
	local eb=1.5 if t>26.0 and t<27.0 then eb=5 elseif t>34.3 and t<36.3 then eb=4 end
	if ojoLuz then ojoLuz.Brightness=eb end
	-- luz
	if t<19.4 then applyL(NOCHE) elseif t<30.7 then applyL(mixL(NOCHE,OSCURA,seg(t,19.4,20.6))) else applyL(ALBA) end
end
-- ===== cámara {t0,t1,camA,camB,look,fov0,fov1,dutch}
-- look: Vector3 (local) | {'max',offset} | {'deer'} | {'map'} | {'wolf',i}
local HEAD=V(0,2.35,0)
local SH={
	{0.0,1.0,V(3.5,6.2,3.7),V(3.5,5.2,3.5),V(3.5,0.9,3.2),46,40,0},
	{1.0,2.2,V(10.5,1.4,1.5),V(10,1.5,1.9),V(4.2,4.4,3.4),56,52,0},
	{2.2,4.05,V(4.1,5.1,4.9),V(3.9,4.6,4.5),V(3.5,0.9,3.3),40,36,6},
	{4.05,4.6,V(10,3.2,-3.5),V(9.6,3.2,-3.4),V(3.6,2.4,1.4),56,56,0},
	{4.6,5.9,V(-7.5,3.2,-14.5),V(-7.5,3.2,-14.5),{'max',V(0,1.4,0)},42,38,0},
	{5.9,6.6,V(-10.2,0.7,-14.8),V(-10.2,0.7,-14.8),{'max',V(0,-0.6,0)},55,55,-6},
	{6.6,7.4,V(-4.5,11,-10.5),V(-5.0,11.2,-11.5),V(-14,2,-21.5),55,52,0},
	{7.4,9.3,V(-14,4.3,-27.4),V(-14,4.2,-26.6),{'max',V(0,1.8,0)},40,36,0},
	{9.3,10.0,V(-15.6,2.4,-26.2),V(-15.3,2.5,-25.9),{'deer'},56,50,6},
	{10.0,11.3,V(-10.0,4.4,-20.6),V(-10.3,4.4,-20.8),{'max',HEAD},40,36,0},
	{11.3,12.3,V(-10.6,5.0,-25.6),V(-10.9,4.9,-25.3),{'map'},46,42,0},
	{12.3,14.3,V(-11.8,4.8,-31.5),V(-11.8,4.8,-30.6),V(-11.8,5.0,-23.0),50,48,0},
	{14.3,15.4,V(-13.3,5.5,-23.7),V(-13.1,5.6,-23.6),{'deer'},46,42,-5},
	{15.4,16.55,V(-10.5,4.0,-20.0),V(-10.8,4.0,-20.2),{'max',HEAD},42,38,0},
	{16.55,17.3,V(-13.4,5.2,-28.6),V(-13.3,5.1,-28.0),V(-12.4,5.0,-22.8),50,46,0},
	{17.3,17.9,V(-13.5,4.0,-26.6),V(-13.4,4.1,-26.3),{'deer'},42,40,0},
	{17.9,19.4,V(-9.9,4.3,-20.9),V(-10.4,4.25,-21.1),{'max',HEAD},38,34,0},
	{19.4,20.4,V(-5,9,-12),V(-4.4,9.6,-11.2),V(-14,2,-27),52,55,0},
	{20.4,21.4,V(-14.2,2.2,-26.0),V(-14.2,2.1,-26.4),{'wolf',3},42,38,0},
	{21.4,22.3,V(-16.4,4.3,-25.6),V(-16.2,4.3,-25.3),{'max',HEAD},40,38,6},
	{22.3,23.3,V(-14,24,-24.3),V(-14,21,-24.4),V(-14,0,-25.2),55,55,0},
	{23.3,25.4,V(-9.6,4.6,-20.2),V(-9.9,4.6,-20.4),{'max',HEAD},46,42,0},
	{25.4,26.0,V(-12.8,0.8,-21.4),V(-12.8,0.8,-21.6),{'deer'},52,50,0},
	{26.0,27.0,V(-13.6,7.2,-31.0),V(-13.4,7.0,-30.4),{'deer'},46,40,-6},
	{27.0,28.2,V(-17.5,6.5,-21.0),V(-17.5,7.0,-20.6),V(-14,1,-32),58,60,0},
	{28.2,30.7,V(-9.8,4.3,-23.1),V(-10.2,4.3,-23.0),{'max',HEAD},42,38,0},
	{30.7,32.0,V(13,6.5,11),V(12,6,10),V(0,2,0),52,48,0},
	{32.0,33.5,V(0.3,3.3,-1.3),V(0.5,3.3,-1.1),V(2.6,3.0,-0.4),40,37,0},
	{33.5,34.6,V(4.9,3.7,0.6),V(4.7,3.7,0.6),{'deer'},40,36,0},
	{34.6,35.0,V(0.9,8.4,0.9),V(0.8,8.4,0.9),{'deer'},36,34,5},
	{35.0,36.3,V(0.6,3.2,-0.7),V(0.8,3.2,-0.6),V(2.6,3.05,-0.4),38,35,0},
	{36.3,40.0,V(6,3.8,6.5),V(9.5,11,10),V(-0.2,2.6,0.4),48,54,0},
}
local function shotAt(t) for i,s in ipairs(SH) do if t>=s[1] and t<s[2] then return i,s end end return #SH,SH[#SH] end
local lastShot=0
local rng=Random.new(7)
local function camera(t,mcf,F)
	local i,s=shotAt(t)
	if i~=lastShot then lastShot=i print('SHOT',i,s[1],s[2]) end
	local k=sm((t-s[1])/(s[2]-s[1]))
	local p=O*CF(s[3]:Lerp(s[4],k))
	local look
	local L=s[5]
	if typeof(L)=='Vector3' then look=W(L)
	elseif L[1]=='max' then look=mcf.Position+O.Rotation*L[2]
	elseif L[1]=='deer' then look=F.head.Position+V(0,-0.2,0)
	elseif L[1]=='map' then look=MAPA.Transparency<1 and MAPA.Position or (F.head.Position)
	elseif L[1]=='wolf' then look=wolves[L[2]] and wolves[L[2]].headPos or W(V(-14,2,-30)) end
	local fov=lerp(s[6],s[7],k)
	local amp=0
	if t>16.95 and t<17.2 then amp=0.06 end
	if t>26.0 and t<27.0 then amp=0.16*(1-(t-26.0)) end
	if t>4.05 and t<4.4 then amp=0.05 end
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
local DUR=39.5
local done=false
local function frame(tt)
	lastT=tt
	local mcf=maxCF(tt)
	m:PivotTo(mcf)
	applyPose(tt) exprAt(tt) blinkAt(tt)
	local F=moveDeer(tt,mcf)
	moveWolves(tt) props(tt,mcf) events(tt) camera(tt,mcf,F)
end
RunS.RenderStepped:Connect(function()
	local t=os.clock()-T0
	if t<0 then verde.BackgroundTransparency=0 negro.BackgroundTransparency=1 frame(0) return end
	verde.BackgroundTransparency=1
	local tt=math.min(t,DUR)
	frame(tt)
	local flash=(t>30.55 and t<30.75) and 1-math.abs(t-30.65)/0.1 or 0
	negro.BackgroundTransparency=1-math.max(seg(t,38.6,DUR),flash)
	if t>=DUR and not done then done=true print('DONE') end
end)
]==] s.Parent=game.StarterPlayer.StarterPlayerScripts print('RODAJE OK',#s.Source)
