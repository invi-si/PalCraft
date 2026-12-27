-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local T=dofile(ctx.base..'/timers.lua')
 local H66=dofile(ctx.base..'/hand_motion66.lua')
 local M=dofile(ctx.base..'/steve_motion.lua');local N=dofile(ctx.base..'/steve_native_rest.lua');local P={limb=0,amount=0,age=0}
 M=dofile(ctx.base..'/steve_math_scratch.lua')(M)
 local unitScale={X=1,Y=1,Z=1}
 local names={'root','pelvis','spine_01','spine_02','spine_03','neck_01','head','upperarm_r','lowerarm_r','hand_r','upperarm_l','lowerarm_l','hand_l','thigh_r','foot_r','thigh_l','foot_l'}
 local function copy(t)return{Rotation={X=t.Rotation.X,Y=t.Rotation.Y,Z=t.Rotation.Z,W=t.Rotation.W},Translation={X=t.Translation.X,Y=t.Translation.Y,Z=t.Translation.Z},Scale3D={X=1,Y=1,Z=1}}end
 function P:bind(mesh)
  self.attackAt=nil;self.throwUntil=nil;self.qDown=nil;self.backwards=false;self.crouchDrop=nil;self.wasRiding=false
  self.poseTime135=nil;self.blocked135=nil;self.qDown=nil;self.throwUntil=nil;self.attackAt=nil
  self.waitL135=nil;self.waitR135=nil;self.waitQ135=nil;self.lastPearlThrow=ctx.UE.pearlThrowAt
  self.rest={};self.previous={};self.desired={};self.fnames={};self.inputKeys61={};for _,n in ipairs({'LeftMouseButton','RightMouseButton','Q'})do self.inputKeys61[n]={KeyName=ctx.UE.FindOrAddFName(n)}end
  for _,n in ipairs(names)do local f=ctx.UE.FindOrAddFName(n);self.fnames[n]=f;self.rest[n]=copy(mesh:GetBoneTransformByName(f,1))end
  self.armDown={};for _,s in ipairs({'r','l'})do self.armDown[s]=M.down(M.sub(self.rest['hand_'..s].Translation,self.rest['upperarm_'..s].Translation))end
  self.mesh=mesh;self.last=os.clock();self.mode=nil;self.limb=0;self.amount=0;self.snapshot=nil;self.bodyYaw=nil;self.lastRootYaw=nil;self.turnTime=0;self.turnNow=nil;self.turnOld=nil;self.swimAmount=0;self.lmb66=false;self.nextSwing66=0;self.hand66=nil
 end

 local function windup203(self,env,now,dt,allowed)
  local pending=self.punch203
  if not pending then return end
  if pending.epoch~=env.epoch then self.punch203=nil;return end
  local anim=env.player.Mesh:GetAnimInstance()
  local montage=ctx.valid(anim) and anim:GetCurrentActiveMontage()
  local function stop()
   self.punch203=nil
   if pending.rate and ctx.valid(anim) and anim:GetAddress()==pending.anim and ctx.valid(pending.clip)
    and math.abs(anim:Montage_GetPlayRate(pending.clip)-pending.rate)<.001 then
    anim:Montage_SetPlayRate(pending.clip,pending.original)
   end
  end
  if not allowed or now>pending.untilTime then return stop()end
  if not ctx.valid(montage)then if pending.rate then stop()end;return end
  if pending.rate then
   if anim:GetAddress()~=pending.anim or montage:GetAddress()~=pending.clip:GetAddress()then return stop()end
  elseif not montage:GetFullName():match('%.AM_Player_Female_Attack_None$')then return end
  local pos=anim:Montage_GetPosition(montage)
  if pos<0 or pos>=.42928 or pending.pos and pos<pending.pos then return stop()end
  local rate=anim:Montage_GetPlayRate(montage)
  if pending.rate and math.abs(rate-pending.rate)>.001 then self.punch203=nil;return end
  if not pending.rate then
   if pos>.15 or rate<=0 or rate>2 then self.punch203=nil;return end
   pending.original=rate;pending.anim=anim:GetAddress();pending.clip=montage
  end
  
  local step=math.min(.22,.47-pos)
  local fast=math.min(12,step/math.max(.008,dt))
  if fast<=pending.original then return stop()end
  pending.pos=pos
  if pending.rate~=fast then anim:Montage_SetPlayRate(montage,fast);pending.rate=fast end
 end

 local function facing203(self,camera,actor,vel,dt,free,riding)
  if riding then
   self.bodyYaw=actor;self.turnNow=actor;self.turnOld=actor;self.turnTime=0;self.backwards=false
  elseif free then
   local prev=self.bodyYaw or actor
   local target=prev
   if vel.X*vel.X+vel.Y*vel.Y>100 then target=math.deg(math.atan(vel.Y,vel.X))end
   local delta=M.wrap(target-prev)
   self.bodyYaw=M.wrap(prev+math.max(-1080*dt,math.min(1080*dt,delta)))
   self.turnNow=self.bodyYaw;self.turnOld=self.bodyYaw;self.turnTime=0;self.backwards=false
  else
   self.turnNow=self.turnNow or camera;self.turnOld=self.turnOld or self.turnNow;self.turnTime=self.turnTime+dt
   while self.turnTime>=.05 do
    self.turnTime=self.turnTime-.05;self.turnOld=self.turnNow
    self.turnNow,self.backwards=M.facingStep(self.turnNow,camera,vel.X,vel.Y,self.attackAt~=nil)
   end
   self.bodyYaw=self.turnOld+M.wrap(self.turnNow-self.turnOld)*(self.turnTime/.05)
   self.bodyYaw=camera-math.max(-75,math.min(75,M.wrap(camera-self.bodyYaw)))
  end
  local offset=M.wrap(camera-self.bodyYaw)
  if free then
   
   return offset*math.min(1,math.max(0,(110-math.abs(offset))/65))*.65
  end
  return math.max(-75,math.min(75,offset))
 end

 local function service203(env,now,dt,allowed)
  local ok,err=pcall(windup203,P,env,now,dt,allowed)
  if not ok then
   pcall(windup203,P,env,now,dt,false);P.punch203=nil
   if not P.warn203 then P.warn203=true;ctx.log('MC203_PUNCH_FALLBACK '..tostring(err))end
  end
 end
 
 T.frame('punch203',function()
  local p=P.punch203;if not p then return end
  local env=ctx.environment()
  if not env or env.epoch~=p.epoch then P.punch203=nil;return end
  local now=os.clock();local dt=now-p.time
  if dt<=0 then return end
  p.time=now
  service203(env,now,dt,not env.controller.bShowMouseCursor and env.status~='dead' and not env.controller:IsRiding())
 end)
function P:interrupt197(lmb,rmb,q)
  self.previous={};self.lastRootYaw=nil;self.hand66=nil;self.lmb66=false
  self.nextSwing66=0;self.attackAt=nil;self.throwUntil=nil;self.qDown=nil
  self.waitL135=lmb;self.waitR135=rmb;self.waitQ135=q
  self.lastPearlThrow=ctx.UE.pearlThrowAt;self.signal135=ctx.UE.accepted135
  self.turnTime=0;self.turnNow=nil;self.turnOld=nil;self.backwards=false
  ctx.UE.rightDown68=false
 end
 function P:tick(env,S,weapon)
  if T.test54 and T.test54.steve==false then return end
  local mesh=S.mesh;if self.mesh~=mesh or not self.rest then self:bind(mesh)end
  local now=os.clock();local dt=math.min(.1,math.max(0,now-self.last));self.last=now;self.age=self.age+dt*20

  M.beginFrame()
  local vel=env.player.CharacterMovement.Velocity;local speed=math.sqrt(vel.X*vel.X+vel.Y*vel.Y);self.amount=self.amount+(math.min(1,speed/500)-self.amount)*(1-.6^(dt*20));self.limb=self.limb+self.amount*dt*20
  local lmb,rmb,q=env.controller:IsInputKeyDown(self.inputKeys61.LeftMouseButton),env.controller:IsInputKeyDown(self.inputKeys61.RightMouseButton),env.controller:IsInputKeyDown(self.inputKeys61.Q);local mode=env.player.CharacterMovement.MovementMode;local custom=env.player.CharacterMovement.CustomMovementMode
  
  local gate=ctx.UE.menuOwner197
  local blocked=not not(env.controller.bShowMouseCursor or S.buildWork34 or env.status=='dead' or gate and gate:blocksPose197())
  local riding=env.controller:IsRiding()
  local id=ctx.valid(weapon)and weapon:GetItemId().StaticId:ToString()or''
  local bow=id:lower():find('bow',1,true)~=nil
  local leaving135=self.blocked135 and not blocked
  local stale=self.poseTime135 and (now-self.poseTime135>.5 or now<self.poseTime135)
  local reset197=stale or self.epoch197~=env.epoch or self.ride197~=riding or self.view135~=S.firstPerson or self.item135~=id or blocked~=self.blocked135

  local edge315=ctx.UE.sphereEdge315
  ctx.UE.sphereEdge315=nil
  local tap315=edge315 and edge315.epoch==env.epoch and now>=edge315.at and now-edge315.at<=.20
   and not (blocked or riding or stale or leaving135 or self.waitQ135 or ctx.UE.raid72PauseActive)
   and self.epoch197==env.epoch and self.ride197==riding and self.view135==S.firstPerson
  if reset197 then
   local swap315=not (blocked or stale or riding or leaving135)and self.epoch197==env.epoch
    and self.ride197==riding and self.view135==S.firstPerson and self.item135~=id
   local down,untilAt,wait=self.qDown,self.throwUntil,self.waitQ135
   self:interrupt197(lmb,rmb,q)
   if swap315 then self.qDown=down;self.throwUntil=untilAt;self.waitQ135=wait end
   self.epoch197=env.epoch;self.ride197=riding
   self.view135=S.firstPerson;self.item135=id;self.blocked135=blocked
  end
  self.poseTime135=now
  if blocked or stale or leaving135 then
   self.waitL135=lmb;self.waitR135=rmb;self.waitQ135=q
   self.lastPearlThrow=ctx.UE.pearlThrowAt
  end
  self.waitL135=self.waitL135 and lmb;self.waitR135=self.waitR135 and rmb;self.waitQ135=self.waitQ135 and q
  lmb=lmb and not self.waitL135;rmb=rmb and not self.waitR135;q=q and not self.waitQ135
  ctx.UE.rightDown68=rmb

  if lmb and not self.lmb66 and not bow and now>=(self.nextSwing66 or 0)then self.attackAt=now;self.nextSwing66=now+H66.cooldown(id);if id:sub(1,3)=='MC_'then ctx.UE.attack66={at=now,period=H66.cooldown(id)}end end
  local canPunch203=not (blocked or riding or stale or leaving135 or q or rmb or bow)
  if self.punch203 and (not canPunch203 or reset197)then service203(env,now,dt,false)
  elseif canPunch203 and lmb and not self.lmb66 and not self.punch203 and not reset197 then
   self.punch203={epoch=env.epoch,untilTime=now+.24,time=now}
   service203(env,now,math.max(.033,dt),true)
  end
  self.lmb66=lmb
  if ctx.UE.pearlThrowAt and ctx.UE.pearlThrowAt~=self.lastPearlThrow then self.lastPearlThrow=ctx.UE.pearlThrowAt;if not(ctx.UE.pearlNativeThrowUntil and now<ctx.UE.pearlNativeThrowUntil)then self.attackAt=ctx.UE.pearlThrowAt end end
  local signal=ctx.UE.accepted135
  if signal and signal~=self.signal135 then
   self.signal135=signal
   if not blocked and signal.epoch==env.epoch and now-signal.at<.2 and now>=signal.at
    and (not self.attackAt or math.abs(signal.at-self.attackAt)>.15)then self.attackAt=signal.at end
  end
  local swing=self.attackAt and(now-self.attackAt)/.3 or 0;if swing>=1 or swing<0 then swing=0;self.attackAt=nil end
  local rotation=env.controller:GetControlRotation();local actor=env.player:K2_GetActorRotation()
  if ctx.UE.mount76 then ctx.UE.mount76:observe(riding)end
  local climbing=env.player.CharacterMovement:IsClimbing()or (ctx.UE.islandClimbUntil or 0)>now
  local free203=not (S.firstPerson or riding or climbing or blocked or lmb or rmb or q or self.attackAt or
   (self.throwUntil and now<self.throwUntil) or (mode~=1 and mode~=2 and mode~=3))
  local yaw=facing203(self,rotation.Yaw,actor.Yaw,vel,dt,free203,riding)
  local backwards=self.backwards
  self.swimAmount=math.max(0,math.min(1,self.swimAmount+(mode==4 and 1 or-1)*dt*1.8))

  local rootYaw=M.wrap(self.bodyYaw-(mesh:K2_GetComponentRotation().Yaw+90))
  local selected=ctx.items:hotbar(env,ctx.phaseA.selected)
  local fp66=S.firstPerson and S.held66:supports(selected.id)
  if fp66 then rootYaw=0 end
  local rootTurn=M.axis(0,0,1,math.rad(rootYaw))
  local crouch=env.player.bIsCrouched;local sprint=env.player.CharacterMovement:IsSprint();local use=bow and(lmb or rmb)and'bow'or(rmb and'use'or nil)
  if S.foodId and rmb then use='eat'end
  if self.qDown and not q then self.throwUntil=now+.65
  elseif tap315 and not q then self.throwUntil=math.max(self.throwUntil or 0,edge315.at+.65)end
  self.qDown=q
  if self.throwUntil and now>=self.throwUntil then self.throwUntil=nil end
  local nativePearl=selected.id=='MC_EnderPearl'and ctx.UE.pearlNativeThrowUntil and now<ctx.UE.pearlNativeThrowUntil
  local throwing=q or(self.throwUntil and now<self.throwUntil)or nativePearl
  local fallback=not blocked and throwing
  local glider=env.player:GetPropertyValue('BP_GliderComponent');if ctx.valid(glider)and glider:IsGliding()then fallback=false;mode=7 end
  if riding then fallback=false end
  local falling=not fallback and not riding and mode==3 and vel.Z < -100
  local pose=M.pose({limb=self.limb,amount=self.amount*(backwards and-1 or 1),age=self.age,pitch=-math.rad(M.wrap(rotation.Pitch)),yaw=math.rad(yaw),swimAmount=self.swimAmount,swimPitch=math.atan(vel.Z,math.max(1,speed)),crouch=crouch,swing=swing,use=use,shield=ctx.UE.shield31 and ctx.UE.shield31.player.raised,held=id~=''or ctx.valid(ctx.phaseC:handVisual()),falling=falling,riding=riding,swimming=mode==4,climbing=climbing,gliding=mode==7,elytra=ctx.UE.elytra104 and ctx.UE.elytra104.equipped})
  if fp66 then pose.body={x=0,y=0,z=0};pose.head={x=0,y=0,z=0};pose.rarm={x=-math.pi/2,y=0,z=0};pose.larm={x=-math.pi/2,y=0,z=0};pose.wholeBody=false;pose.crouch=false;crouch=false end
  local label=riding and'ride'or(mode==4 and'swim'or(climbing and'climb'or(mode==7 and'glide'or(falling and'fall'or(fallback and'throw'or(use or(swing>0 and'swing'or(crouch and'sneak'or(mode==3 and'jump'or(sprint and'run'or(speed>10 and'walk'or'idle')))))))))))
  if label~=self.mode or now>=(self.repose135 or 0) then
   self.lastRootYaw=nil;self.repose135=now+.5
  end
  if label~=self.mode then self.mode=label;ctx.log('MC52_STEVE_MODE '..label..' rigid=true');end
  local nativeAngles
  if fallback then nativeAngles={};for _,n in ipairs({'spine_03','head','upperarm_r','upperarm_l','thigh_r','thigh_l'})do local t=env.player.Mesh:GetSocketTransform(self.fnames[n],1);local r=t.Rotation;nativeAngles[n]=M.mul({X=r.X,Y=r.Y,Z=r.Z,W=r.W},M.inv(N[n]))end end
  local desired=self.desired;local pelvis=self.rest.pelvis.Translation;local body=nativeAngles and nativeAngles.spine_03 or M.euler(pose.body.x,pose.body.y,0)

  local edge317=self.snapshot and self.snapshot.crouch~=crouch
  if edge317 then self.lastRootYaw=nil end
  local blend=(fp66 or edge317) and 1 or 1-.75^(dt*60)
  local function smooth(n,q)
   local old=self.previous[n]
   if not old or blend>=1 then return q end
   return M.blend(M.mul(old.Rotation,M.inv(self.rest[n].Rotation)),q,blend)
  end
  local drop=crouch and 12 or 0
  self.crouchDrop=self.crouchDrop and self.crouchDrop+(drop-self.crouchDrop)*blend or drop
  local trunk=smooth('pelvis',body)
  local function atTorso(n)
   local p=M.add(pelvis,M.rotate(trunk,M.sub(self.rest[n].Translation,pelvis)))
   p.Z=p.Z-self.crouchDrop;return p
  end
  local function put(n,q,p)local r=self.rest[n];local t=desired[n]or{};desired[n]=t;t.Rotation=M.mul(q,r.Rotation);t.Translation=p or r.Translation;t.Scale3D=unitScale end
  for _,n in ipairs({'root','pelvis','spine_01','spine_02','spine_03','neck_01'})do put(n,trunk,atTorso(n))end
  local hq=M.euler(pose.head.x,pose.head.y,0);if pose.wholeBody then hq=M.mul(trunk,hq)end;put('head',nativeAngles and nativeAngles.head or hq,atTorso('head'))
  for _,side in ipairs({'r','l'})do
   local arm=pose[side..'arm'];local leg=pose[side..'leg'];local shoulder=self.rest['upperarm_'..side].Translation
   local base=atTorso('upperarm_'..side)
   local aq=M.mul(M.euler(arm.x,arm.y,arm.z),self.armDown[side]);local lq=M.euler(leg.x,leg.y,leg.z)
   if pose.wholeBody then aq=M.mul(body,aq);lq=M.mul(body,lq)end
   if nativeAngles then aq=nativeAngles['upperarm_'..side];lq=nativeAngles['thigh_'..side]end
   aq=smooth('upperarm_'..side,aq);lq=smooth('thigh_'..side,lq)
   for _,n in ipairs({'upperarm_'..side,'lowerarm_'..side,'hand_'..side})do put(n,aq,M.add(base,M.rotate(aq,M.sub(self.rest[n].Translation,shoulder))))end
   local hip=self.rest['thigh_'..side].Translation;local baseHip=atTorso('thigh_'..side)
   for _,n in ipairs({'thigh_'..side,'foot_'..side})do put(n,lq,M.add(baseHip,M.rotate(lq,M.sub(self.rest[n].Translation,hip))))end
  end
  local seatOffset=riding and M.sub(env.player.Mesh:GetSocketTransform(self.fnames.pelvis,1).Translation,pelvis)or nil
  for _,n in ipairs(names)do local t=desired[n];local old=self.previous[n]
   local delta=not old and math.huge or math.abs(old.Rotation.X-t.Rotation.X)+math.abs(old.Rotation.Y-t.Rotation.Y)+math.abs(old.Rotation.Z-t.Rotation.Z)+math.abs(old.Rotation.W-t.Rotation.W)+.01*(math.abs(old.Translation.X-t.Translation.X)+math.abs(old.Translation.Y-t.Translation.Y)+math.abs(old.Translation.Z-t.Translation.Z))
   
   local rifleArm224=S.rifle223 and S.rifleState223 and (n:find('arm_',1,true)or n:find('hand_',1,true))
   if not rifleArm224 and (delta>.0002 or self.lastRootYaw~=rootYaw or riding or self.wasRiding)then
    local rendered={Rotation=M.mul(rootTurn,t.Rotation),Translation=M.add(pelvis,M.rotate(rootTurn,M.sub(t.Translation,pelvis))),Scale3D=t.Scale3D}
    if seatOffset then rendered.Translation=M.add(rendered.Translation,seatOffset)end
    mesh:SetBoneTransformByName(self.fnames[n],rendered,1)
    if n=='hand_r'then self.hand66=rendered end
    local previous=old or{Rotation={},Translation={}};local r,p=previous.Rotation,previous.Translation
    r.X=t.Rotation.X;r.Y=t.Rotation.Y;r.Z=t.Rotation.Z;r.W=t.Rotation.W
    p.X=t.Translation.X;p.Y=t.Translation.Y;p.Z=t.Translation.Z
    previous.Scale3D=unitScale;self.previous[n]=previous
   end
  end
  self.lastRootYaw=rootYaw;self.wasRiding=riding
  self.snapshot={seatOffset=seatOffset,mode=label,cameraYaw=rotation.Yaw,bodyYaw=self.bodyYaw,headYaw=M.wrap(self.bodyYaw+yaw),headRelativeYaw=yaw,componentCorrection=rootYaw,backwards=backwards,velocity={X=vel.X,Y=vel.Y,Z=vel.Z},speed=speed,verticalSpeed=vel.Z,limb=self.limb,amount=self.amount,swing=swing,crouch=crouch,use=use,native=fallback,climbing=climbing,riding=riding,falling=falling,gliding=mode==7,weapon=id,keys={attack=lmb,use=rmb,throw=q},bones=self.previous}
  M.endFrame()
 end
 return P
end
