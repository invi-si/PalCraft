-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local ignoredHitBufferJ={}
local function ignoredHitJ()
 
 for k in pairs(ignoredHitBufferJ)do ignoredHitBufferJ[k]=nil end
 return ignoredHitBufferJ
end

local function turn229(state,goal,now,limit)
 local last=state.at229
 local dt=last and now-last or 0
 state.at229=now
 if not last or dt<0 or dt>.6 then state.yaw229=goal;state.speed229=0;return goal end
 dt=math.min(dt,.08)
 local err=(goal-state.yaw229+180)%360-180
 local speed=state.speed229
 if math.abs(err)>165 and speed*err<0 and math.abs(speed)>15 then err=err+(speed>0 and 360 or -360)end
 local desired=math.max(-limit,math.min(limit,err*6))
 speed=speed+(desired-speed)*(1-math.exp(-14*dt))
 local step=speed*dt
 if step*err>=0 and math.abs(step)>=math.abs(err)then step=err;speed=0 end
 state.speed229=speed;state.yaw229=state.yaw229+step
 return state.yaw229
end
return function(ctx)
 local R={};local F;local UE,valid=ctx.UE,ctx.valid;local poseK=dofile(ctx.base..'/poseK.lua');UE.poseK=UE.poseK or{calls=0}
 local look=dofile(ctx.base..'/lookT.lua')
 local xyz={'X','Y','Z'};local angles={'Pitch','Yaw','Roll'}
 local function adapter()
  if not F then
   local at=os.clock();_G.MC_FIDELITY_J=_G.MC_FIDELITY_J or dofile(ctx.base..'/costume_fidelity_x4.lua');F=_G.MC_FIDELITY_J
   ctx.log(string.format('MCJ_POSE_LAZY_LOAD ms=%.3f',(os.clock()-at)*1000))
  end
  return F
 end
 local function changed(a,b,keys,epsilon)
  if _G.MC_J_UNCACHED or not a then return true end
  local abs=math.abs
  if keys==xyz then return abs(a.X-b.X)>epsilon or abs(a.Y-b.Y)>epsilon or abs(a.Z-b.Z)>epsilon end
  return abs(a.Pitch-b.Pitch)>epsilon or abs(a.Yaw-b.Yaw)>epsilon or abs(a.Roll-b.Roll)>epsilon
 end
 function R:bind(s)
  local f=adapter();s.x4=f.new(s.kind);s.x4.parts=s.parts;s.x4.materials={};s.x4.cache={};s.x4.materialCache={};s.x4.lastTick=nil
  if s.rebind251 then
   s.x4.materials=s.rebind251;s.rebind251=nil
   s.hitUntil=nil;s.flashUntil=nil;s.attackStart=nil;s.aggressive=false
   s.headYaw=0;s.headPitch=0;s.lookBodyT=nil;s.lookHeadT=nil
  else
  for i,m in ipairs(s.models)do if m.x4 and m.mesh then
   local c=s.parts[i];s.x4.materials[i]=c:CreateDynamicMaterialInstance(0,c.StaticMesh:GetMaterial(0),UE.FindOrAddFName('None'))
  end end
  end
  self:animate(s,os.clock(),0)
 end
 function R:input(s,now,dt)
  local x=s.x4;local ticks=math.max(0,(now-(s.bornAt or now))*20)
  local f=adapter().source.f32
  local target=f(math.min(1,math.max(0,(s.speed or 0)/100/20*4)))
  x.accumulator=(x.accumulator or 0)+math.max(0,math.min(.2,dt));local n=math.floor((x.accumulator+1e-9)*20);x.accumulator=x.accumulator-n*.05
  x.speed=x.speed or 0;x.walk=x.walk or 0
  for _=1,n do x.previousSpeed=x.speed;x.speed=f(x.speed+f(f(target-x.speed)*f(.4)));x.walk=f(x.walk+x.speed)end
  local partial=math.max(0,math.min(1,x.accumulator*20))
  local weight=f((x.previousSpeed or x.speed)+f(f(x.speed-(x.previousSpeed or x.speed))*partial))
  local position=f(x.walk-f(x.speed*f(1-partial)))
  
  if s.render then position=s.render.walk;weight=s.render.walkWeight end
  local elapsed=s.attackStart and now-s.attackStart or 99
  local input=x.input or{};x.input=input;input.ageInTicks=ticks;input.walkAnimationPos=position;input.walkAnimationSpeed=weight
  if s.render then
   input.headYaw=s.modelHeadYaw or 0;input.headPitch=s.modelHeadPitch or 0
  else

   x.lookYaw=s.lookBodyT and look.wrap(s.lookHeadT-s.lookBodyT)or look.approach(x.lookYaw or 0,math.max(-75,math.min(75,s.headYaw or 0)),200,dt)
   x.lookPitch=look.approach(x.lookPitch or 0,s.headPitch or 0,200,dt)
   input.headYaw=x.lookYaw;input.headPitch=x.lookPitch
  end
  input.attackProgress=elapsed<.5 and elapsed/.5 or 0;input.aggressive=s.aggressive or false;input.bowAiming=s.usingBow or false
  if s.kind=='irongolem'then input.attackTicksRemaining=math.max(0,10-elapsed*20)end
  if s.kind=='chicken'then input.flap=ticks;input.flapSpeed=(s.speed or 0)>0 and .3 or 0 end
  if s.kind=='creeper'then input.swell=s.fuseStart and math.min(1,(now-s.fuseStart)/1.5)or(s.fuse and math.min(1,(now-(s.fuse-1.5))/1.5)or 0)end
  if s.kind=='warden'then
   local pose=s.wardenPoseC;input.clips=input.clips or{};for k in pairs(input.clips)do input.clips[k]=false end;input.clips.attack=false;input.clips.sonicBoom=false;input.clips.roar=false;input.clips.sniff=false;input.clips.emerge=false;input.clips.dig=false
   if pose and pose.kind~='RUSH' then
    local age=math.max(0,now-pose.at)
    local sonic=pose.kind=='SONIC'
    local hit=sonic and 1.1 or .45
    local contact=sonic and 1.94 or .20
    local duration=sonic and 3 or .4
    local progress=age<hit and age/hit*contact or contact+(age-hit)*(duration-contact)/(sonic and .51 or .34)
    local start=math.floor((pose.at-(s.bornAt or now))*20)
    input.clips[sonic and'sonicBoom'or'attack']=start
    input.ageInTicks=start+math.min(progress,duration)*20
    if age>hit+(sonic and .51 or .34)then input.ageInTicks=ticks;input.clips[sonic and'sonicBoom'or'attack']=false end
   end
   x.heart=math.max(0,(x.heart or 0)-n);x.heartDelay=(x.heartDelay or 0)-n
   if x.heartDelay<=0 then x.heart=10;x.heartDelay=s.aggressive and 10 or 40 end
   input.heartAnimation=x.heart/10;input.tendrilAnimation=math.max(0,1-elapsed*2)
  elseif s.kind=='wither'then input.sideHeadYaw={input.headYaw,input.headYaw};input.sideHeadPitch={input.headPitch,input.headPitch};input.bodyYaw=0
  elseif s.kind=='enderdragon'then
   local p=s.lastMotionPosition or s.p or{Z=0};local yaw=s.yaw or 0
   if valid(s.host)then yaw=s.host:K2_GetActorRotation().Yaw end
   x.offset229=0
   if not (UE.raid31 and UE.raid31.active)then
    local raw=yaw
    if s.donor295 and(s.rideFA or s.cast291 or s.dive186)then
     x.at229=nil
    else yaw=turn229(x,raw,now,135)end
    x.offset229=(yaw-raw+180)%360-180
   end
   x.history=x.history or{};while #x.history<64 do x.history[#x.history+1]={heightBlocks=p.Z/100,yawDegrees=yaw}end
   for _=1,n do local row=table.remove(x.history,1);row.heightBlocks=p.Z/100;row.yawDegrees=yaw;x.history[#x.history+1]=row end
   input.flightHistory=x.history;input.flapTime=ticks*.05;input.partialTick=ticks%1
  end
  if s.fixtureInputJ then for k,v in pairs(s.fixtureInputJ)do input[k]=v end end
  return input
 end

local function ease186(t)
 t=math.max(0,math.min(1,t));return t*t*(3-2*t)
end
local function cast186(s,frames,now)
 if s.deadAt or s.capturing or s.recall108 then return end
 local k=s.kind
 local elapsed=now-math.max(s.cast186 or -100,s.attackStart or -100)
 local e=elapsed>=0 and elapsed<.85 and math.sin(math.pi*elapsed/.85)^2 or 0
 local r=frames[1]
 if not r then return end
 if k=='enderdragon'and s.dive186 then
  local d=s.dive186;local t=now-d.at
  if t<0 or t>=2.15 then return end
  local origin=s.host:K2_GetActorLocation()
  local a=math.rad(s.rootYawT or 0);local dx,dy=d.point.X-origin.X,d.point.Y-origin.Y
  
  local up=ease186((t-1.04)/.40)
  local pull=ease186((t-1.04)/.38)
  local back=ease186((t-1.12)/1.03)
  local turn=ease186((t-1.34)/.68)
  local brake=ease186((t-1.04)/.22)*(1-ease186((t-1.26)/.26))
  local settle=ease186((t-1.68)/.23)*(1-ease186((t-1.91)/.24))
  local fall=math.min(1,math.max(0,(t-.39)/.65))^1.7
  local strength=(t<.16 and 0 or 1-back)
  local size=t<.16 and 1-ease186(t/.16)or ease186((t-.26)/.1)
  local high=3000*(1-fall)+up*480
  local offset=s.footing108 and s.footing108.half*s.footing108.z or 220
  local x=r.location.X;local z=r.location.Z
  local pitch=(-89+120*pull)*strength+r.rotation.Pitch*(1-strength)-5*settle
  local roll=360*turn
  local y=r.location.Y

  local old=math.rad(-r.rotation.Pitch)
  local cx,cz=x-130,z-485
  local vx,vz=cx*math.cos(old)-cz*math.sin(old),cx*math.sin(old)+cz*math.cos(old)
  local b=math.rad(pitch);local h=math.rad(roll)
  local vy=y*math.cos(h)-vz*math.sin(h)
  vz=y*math.sin(h)+vz*math.cos(h)
  r.location.X=130+strength*(-130)+size*(vx*math.cos(b)-vz*math.sin(b))+strength*(dx*math.cos(a)+dy*math.sin(a))
  r.location.Y=size*vy+strength*(-dx*math.sin(a)+dy*math.cos(a))
  r.location.Z=485+size*(vx*math.sin(b)+vz*math.cos(b))+strength*(d.point.Z-origin.Z+offset-485+high)
  r.rotation.Pitch=pitch;r.rotation.Roll=roll
  
  local yaw=(s.x4 and s.x4.offset229 or 0)*back
  if yaw~=0 then
   local rad=math.rad(yaw);local rx,ry=r.location.X-130,r.location.Y
   r.location.X=130+rx*math.cos(rad)-ry*math.sin(rad)
   r.location.Y=ry*math.cos(rad)+rx*math.sin(rad)
   r.rotation.Yaw=yaw
  end
  for _,axis in ipairs({'X','Y','Z'})do r.scale[axis]=r.scale[axis]*math.max(.001,size)end
  for i,frame in ipairs(frames)do local m=s.models[i]
   if m.name=='left_wing'or m.name=='right_wing'then
    local f=frame.rotation;f.Roll=f.Roll+(m.name=='left_wing'and 58 or -58)*((1-up)*ease186(t/.16)-.30*brake+.12*settle)
   end
  end
  return
 end
 if k=='skeleton'and s.bow186 then
  local t=now-s.bow186
  if s.shot258 and s.shot258>=s.bow186 then t=.59+math.max(0,now-s.shot258)
  elseif s.draw258 and now<s.draw258 then t=math.min(.56,t)end
  local blend=ease186(t/.14)*(1-ease186((t-.79)/.26))
  local draw=ease186((t-.12)/.45)*(1-ease186((t-.59)/.09))
  local recoil=ease186((t-.58)/.05)*(1-ease186((t-.63)/.18))
  if t>=1.05 then s.bow186=nil
  elseif blend>0 then
   local yaw=math.max(-48,math.min(48,s.headYaw or 0))
   for i,frame in ipairs(frames)do local m=s.models[i]
    local p=frame.rotation
    if m.name=='body'then p.Yaw=p.Yaw+blend*(-22*draw+8*recoil)
    elseif m.name=='right_arm'or m.name=='left_arm'then
     local right=m.name=='right_arm'
     local aim=(s.headPitch or 0)+90+(right and 5*recoil or -4*draw)
     p.Pitch=p.Pitch+((aim-p.Pitch+180)%360-180)*blend
     p.Yaw=p.Yaw+(((yaw+(right and 7 or -28-18*draw))-p.Yaw+180)%360-180)*blend
     p.Roll=p.Roll*(1-blend)
    end
   end
   return
  end
 end
if k=='warden'and s.wardenPoseC then
  local t=now-s.wardenPoseC.at
  if s.wardenPoseC.kind=='RUSH' then
   local lean=ease186(t/.13)*(1-ease186((t-.59)/.25))
   for i,m in ipairs(s.models)do
    local f=frames[i].rotation
    if m.name=='body' then f.Pitch=f.Pitch-24*lean
    elseif m.name=='head' then f.Pitch=f.Pitch+14*lean
    elseif m.name=='right_arm' or m.name=='left_arm' then
     local side=m.name=='right_arm' and 1 or -1
     f.Pitch=f.Pitch+(23+side*12)*lean
     f.Roll=f.Roll+side*14*lean
    end
   end
   return
  end
  local sonic=s.wardenPoseC.kind=='SONIC'
  local hit=sonic and 1.1 or .45
  local load=ease186(t/(hit-.13))*(1-ease186((t-hit+.13)/.13))
  local snap=ease186((t-hit+.13)/.13)*(1-ease186((t-hit)/.36))
  for i,m in ipairs(s.models)do
   local f=frames[i].rotation
   if m.name=='body'then f.Pitch=f.Pitch+load*8-snap*(sonic and 12 or 17)
   elseif m.name=='head'then f.Pitch=f.Pitch-load*9+snap*9
   elseif m.name=='right_arm'or m.name=='left_arm'then
    local sign=m.name=='right_arm'and 1 or -1
    if sonic then f.Roll=f.Roll+sign*(8*load+17*snap)
    else f.Pitch=f.Pitch+14*load-10*snap end
   elseif sonic and (m.name=='left_ribcage'or m.name=='right_ribcage')then
    f.Yaw=f.Yaw+(m.name=='right_ribcage'and 1 or -1)*(load*9+snap*19)
   end
  end
  return
 end
 local g=s.bossD
 if k=='enderdragon'then
  local breath=g and (g.breath208 or (g.phase=='BREATH'and g.phaseAt))
  local age=breath and now-breath or 99
  local hold=ease186(age/.19)*(1-ease186((age-1.52)/.48))
  local fire=ease186(elapsed/.075)*(1-ease186((elapsed-.09)/.32))
  local open=math.max(hold,fire,e*.7)
  if open==0 then return end
  r.rotation.Pitch=r.rotation.Pitch-6*hold+5*fire
  for i,m in ipairs(s.models)do
   local f=frames[i].rotation
   if m.name=='jaw'then f.Pitch=f.Pitch-30*open
   elseif m.name=='head'then
    f.Pitch=f.Pitch-16*hold+8*fire
    f.Yaw=f.Yaw+hold*math.sin(age*3.7)*17
   elseif m.name=='left_wing'or m.name=='right_wing'then
    f.Roll=f.Roll+(m.name=='left_wing'and 1 or -1)*(9*open+7*fire)
   end
  end
  return
 elseif k=='wither'then
  local flash=ease186(elapsed/.06)*(1-ease186((elapsed-.06)/.28))
  local head=g and (g.head or 0)or 1
  local active=head==2 and'right_head'or head==3 and'left_head'or'center_head'
  local ahead=g and g.nextAttack and g.nextAttack-now or 99
  local load=ahead>0 and ease186(1-ahead/.4)or 0
  local nextHead=head==1 and'right_head'or head==2 and'left_head'or'center_head'
  
  local start=s.rideFA and s.rideFA.dash265
  if g and g.dashUntilFA then start=math.max(start or -100,g.dashUntilFA-1.5)end
  if g and g.phase=='CHARGE' and g.phaseAt then start=math.max(start or -100,g.phaseAt)end
  local t=start and now-start or 100
  local coil=ease186(t/.12)*(1-ease186((t-.12)/.13))
  local lunge=ease186((t-.12)/.16)*(1-ease186((t-.93)/.48))
  local bank=math.sin(math.pi*ease186((t-.15)/.92))
  local stop=ease186((t-1.04)/.22)*(1-ease186((t-1.26)/.24))
  r.rotation.Pitch=r.rotation.Pitch+17*coil-39*lunge+9*stop+6*flash
  r.rotation.Roll=r.rotation.Roll+13*bank
  r.location.X=r.location.X-19*coil+24*lunge-6*stop
  r.location.Z=r.location.Z+12*e+8*load+16*coil-13*lunge+8*stop
  for i,m in ipairs(s.models)do
   local f=frames[i]
   if m.name=='right_head' or m.name=='left_head' then
    local side=m.name=='right_head' and 1 or -1
    f.rotation.Yaw=f.rotation.Yaw+side*(20*coil-18*lunge)
    f.rotation.Pitch=f.rotation.Pitch+23*lunge-10*coil
    f.location.X=f.location.X-10*lunge
   elseif m.name=='center_head' then
    f.rotation.Pitch=f.rotation.Pitch+29*lunge-12*coil
    f.location.X=f.location.X+9*lunge
   elseif m.name=='ribcage' then
    f.rotation.Pitch=f.rotation.Pitch-9*coil+12*lunge
   end
   if m.name==active then
    f.location.X=f.location.X-14*flash;f.rotation.Pitch=f.rotation.Pitch+13*flash
   elseif m.name==nextHead and load>0 then
    f.location.X=f.location.X+8*load;f.rotation.Pitch=f.rotation.Pitch-6*load
   elseif m.name=='right_head'or m.name=='left_head'then
    f.rotation.Yaw=f.rotation.Yaw+(m.name=='right_head'and 1 or -1)*(13+7*math.sin(now*3))
   end
  end
  return
 end
 if e<=0 then return end
 if k=='warden'and not s.wardenPoseC then
  for i,frame in ipairs(frames)do local m=s.models[i]
   if m.name=='body'then frames[i].rotation.Pitch=frames[i].rotation.Pitch-16*e end
  end
 elseif s.signature186 and s.specialCast186~=false and (k=='spider'or k=='slime')then
  r.location.Z=r.location.Z+(k=='slime'and 48 or 32)*e
  r.rotation.Pitch=r.rotation.Pitch+math.sin(2*math.pi*elapsed/.85)*16*e
 elseif s.signature186 and s.specialCast186~=false and (k=='zombie'or k=='enderman')then
  r.location.X=r.location.X+17*e;r.rotation.Pitch=r.rotation.Pitch-9*e
 end
end
 function R:animate(s,now,dt)
  local x=s.x4;if not x then return end
  local frames,material=adapter().frame(x,self:input(s,now,dt))
  if s.kind=='enderdragon'and valid(s.host)then
   local velocity=s.host:GetVelocity();local horizontal=math.sqrt(velocity.X^2+velocity.Y^2)
   local target=math.max(-30,math.min(30,math.deg(math.atan(velocity.Z,math.max(300,horizontal)))))
   x.flightPitchT=look.approach(x.flightPitchT or 0,target,45,dt)
   local mounted=s.donor295 and s.rideFA and not s.dive186 and not(UE.raid31 and UE.raid31.active)
   local bank=0
   if mounted then
    local yaw=s.host:K2_GetActorRotation().Yaw
    local rate=((yaw-(x.bankYaw295 or yaw)+180)%360-180)/math.max(.008,dt)
    local goal=math.max(-14,math.min(14,-rate*.09))*math.min(1,horizontal/700)
    x.bankYaw295=yaw
    bank=(x.bank295 or 0)+(goal-(x.bank295 or 0))*(1-math.exp(-8*dt))
    x.bank295=bank
   else x.bankYaw295=nil;x.bank295=nil end
   for i,m in ipairs(s.models)do
    local pose=frames[i]
    if m.name=='__model_root'then
     pose.rotation.Pitch=x.flightPitchT;pose.rotation.Yaw=0;pose.rotation.Roll=bank
     
     local pitch=math.rad(x.flightPitchT);local dx,dz=130-pose.location.X,485-pose.location.Z
     pose.location.X=130-(dx*math.cos(pitch)-dz*math.sin(pitch))
     pose.location.Z=485-(dx*math.sin(pitch)+dz*math.cos(pitch))
     
     if x.offset229~=0 and not s.dive186 then
      local a=math.rad(x.offset229);local x0,y0=pose.location.X-130,pose.location.Y
      pose.rotation.Yaw=x.offset229
      pose.location.X=130+x0*math.cos(a)-y0*math.sin(a)
      pose.location.Y=x0*math.sin(a)+y0*math.cos(a)
     end
    elseif m.name=='body'then pose.rotation.Pitch=0;pose.rotation.Yaw=0;pose.rotation.Roll=0
    elseif m.name=='head'or m.name:find('neck',1,true)then
     pose.rotation.Pitch=math.max(-30,math.min(30,look.wrap(pose.rotation.Pitch)));pose.rotation.Roll=0
     local targetYaw=math.max(-75,math.min(75,look.wrap(pose.rotation.Yaw)))
     local previous=x.cache[i]
     pose.rotation.Yaw=look.approach(previous and previous.rotation.Yaw or 0,targetYaw,200,dt)
    end
   end
  end
  if not (UE.raid31 and UE.raid31.active)then cast186(s,frames,now)end
  material.Hurt=(now<(s.hitUntil or s.flashUntil or 0))and 1 or 0
  local writes=0
  if s.rig263 then
   writes=s.rig263.apply(s,frames,material)
  else
  for i,p in ipairs(frames)do
   local c=s.parts[i];local old=x.cache[i]
   if changed(old and old.location,p.location,xyz,.001)or changed(old and old.rotation,p.rotation,angles,.01)or changed(old and old.scale,p.scale,xyz,.0001)then
    poseK(c,p);UE.poseK.calls=UE.poseK.calls+1;writes=writes+1;x.poseCallsK=(x.poseCallsK or 0)+1
   end
   if not old or old.visible~=p.visible then c:SetVisibility(p.visible,false);writes=writes+1 end
   x.cache[i]=p
   local mid=x.materials[i];if mid then for k,value in pairs(material)do
    local cache=x.materialCache[i]or{};x.materialCache[i]=cache
    if _G.MC_J_UNCACHED or cache[k]~=value then mid:SetScalarParameterValue(UE.FindOrAddFName(k),value);cache[k]=value;writes=writes+1 end
   end end
  end
  end
  x.lastInput=self:inputReceipt(s,now);x.writes=(x.writes or 0)+writes;x.frames=(x.frames or 0)+1
 end
 function R:inputReceipt(s,now)local q=s.x4.lastInput or{};q.at=now;q.speed=s.speed;q.walk=s.x4.walk;q.weight=s.x4.speed;q.kind=s.kind;return q end
 return R
end
