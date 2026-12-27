-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local soundStarts,ambientUntil={},{}
return function(ctx,asset,tf,dark,hero,env,power)
 local UE,V=ctx.UE,ctx.valid;local A={shots={},effects={},env=env,hero=hero}
 local F=dofile(ctx.base..'/costume_fidelity_x4.lua');local k=UE.GetKismetSystemLibrary()
 local color={R=0,G=0,B=0,A=0};local zero={X=0,Y=0,Z=0}
 local sizes={spider={65,50},warden={90,180},wither={95,140},enderdragon={200,220}}
 local bowMesh='/Game/MinecraftMobs/Task45/SM_skeleton_bow.SM_skeleton_bow'
 local bowGrip
 local function size(kind)local r=sizes[kind];return r and r[1]or 35,r and r[2]or 95 end
 local function vec(p)return{X=p.X,Y=p.Y,Z=p.Z}end
 local function dist(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)end
 local function effect(kind,p)if UE.effects66 then UE.effects66:emit(A.env,kind,p)end end
 local function destroy(a)
  if V(a)then pcall(function()dark:unmarkActor(a)end);a:K2_DestroyActor()end
 end
 local function actor(pos,record)
  local g=UE.Object('/Script/Engine.Default__GameplayStatics');local t=tf(pos)
  local a=g:BeginDeferredActorSpawnFromClass(A.env.world,UE.Object('/Script/Engine.Actor'),t,1,nil);assert(V(a))
  record.actor=a 
  a=g:FinishSpawningActor(a,t);assert(V(a));record.actor=a;a:SetActorEnableCollision(false)
  local root=a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);assert(V(root));root:SetMobility(2)

  _G.MC_OUT_K('K2_SetActorLocation',a,pos,false,{},true)
  return a,root
 end
 function A:panelOpen(boss,first,spot)
  local r={};local ok,err=pcall(function()
   local h=self.hero.actor:K2_GetActorLocation();local p=self.env.player:K2_GetActorLocation()
   local dx,dy=p.X-h.X,p.Y-h.Y;local d=math.max(1,math.sqrt(dx*dx+dy*dy));local lead=math.min(100,d*.25);local q={X=h.X+dx/d*lead,Y=h.Y+dy/d*lead,Z=h.Z+260}
   local ground=spot and not self.inventory112 and self.hero.timeline and self.hero.timeline.anomaly86
   if ground then q={X=spot.X,Y=spot.Y,Z=not boss and spot.Z or self:floor(spot) or spot.Z};r.ground=true end
   local a,root=actor(q,r);local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false);assert(V(c))
   c:SetMobility(2);c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);assert(c:K2_AttachToComponent(root,UE.FindOrAddFName('None'),2,2,2,false))
   if ground then
    local mesh=asset('/Game/MinecraftBlocks/SM_MC_Blackstone.SM_MC_Blackstone')
    c:SetStaticMesh(mesh);c:SetMaterial(0,mesh:GetMaterial(0));c:SetRelativeScale3D({X=2.1,Y=2.1,Z=.06})
    _G.MC_OUT_K('K2_SetRelativeRotation',c,{Pitch=0,Yaw=0,Roll=0},false,{},true)
   else
    c:SetStaticMesh(asset('/Engine/BasicShapes/Plane.Plane'));c:SetMaterial(0,asset('/Game/PalCraftRaid75/M_RaidInventory75.M_RaidInventory75'))
    c:SetRelativeScale3D({X=4,Y=3.77,Z=1});_G.MC_OUT_K('K2_SetRelativeRotation',c,{Pitch=90,Yaw=0,Roll=0},false,{},true)
   end
   a:K2_SetActorRotation({Pitch=0,Yaw=math.deg(math.atan(dy,dx)),Roll=0},true);dark:mark(c);r.component=c
   local tile=boss=='warden' and 'Sculk' or first=='MC_Creeper' and 'Tnt' or first=='MC_Spider' and 'Blackstone' or 'BoneBlock'
   local meshPath='/Game/MinecraftBlocks/SM_MC_'..tile..'.SM_MC_'..tile
   local loaded,mesh=pcall(asset,meshPath)
   if loaded and V(mesh)then
    local token=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false)
    if V(token)then
     token:SetMobility(2);token:SetCollisionEnabled(0);token:SetGenerateOverlapEvents(false)
     token:K2_AttachToComponent(root,UE.FindOrAddFName('None'),2,2,2,false)
     token:SetStaticMesh(mesh);token:SetRelativeScale3D({X=.34,Y=.34,Z=.34})
     _G.MC_OUT_K('K2_SetRelativeLocation',token,{X=12,Y=-44,Z=12},false,{},true)
     dark:mark(token);r.token=token
    end
   end
  end)
  if not ok then pcall(destroy,r.actor);error(err)end
  return r
 end
 function A:pullSlot(panel,progress)
  if not V(panel.token)then return end
  local t=math.min(1,math.max(0,(progress-.25)/.75))
   local p=panel.ground and {X=0,Y=0,Z=15+110*t*t} or {X=12+80*t,Y=-44+84*t,Z=12-155*t*t}
   _G.MC_OUT_K('K2_SetRelativeLocation',panel.token,p,false,{},true)
 end
 function A:panelClose(r)if r then destroy(r.actor);r.actor=nil end end

 function A:preloadNext()
  if not self.preload then
   self.preload={bowMesh,'/Engine/BasicShapes/Plane.Plane','/Game/PalCraftRaid75/M_RaidInventory75.M_RaidInventory75'};local seen={}
   for _,tile in ipairs({'Blackstone','BoneBlock','Sculk','Tnt'})do
    self.preload[#self.preload+1]='/Game/MinecraftBlocks/SM_MC_'..tile..'.SM_MC_'..tile
   end
   for _,kind in ipairs({'enderdragon','wither','warden','zombie','skeleton','creeper','spider','slime','enderman'})do
    for _,m in ipairs(F.models[kind]or{})do if m.mesh and not seen[m.mesh]then seen[m.mesh]=true;self.preload[#self.preload+1]=m.mesh end end
   end
  end
  local path=table.remove(self.preload);if path then pcall(asset,path)end
  return path~=nil
 end
 function A:ignore(extra)
  local list={self.env.player,self.hero.actor};if V(extra)then list[#list+1]=extra end
  for _,row in ipairs(self.rows or{})do if V(row.actor)then list[#list+1]=row.actor end end
  return list
 end
 function A:floor(p)
  local hit={};local found=_G.MC_OUT_K('LineTraceSingle',k,self.env.player,{X=p.X,Y=p.Y,Z=p.Z+500},{X=p.X,Y=p.Y,Z=p.Z-900},0,false,self:ignore(),0,hit,true,color,color,0)
  if found and hit.ImpactNormal and hit.ImpactPoint and hit.ImpactNormal.Z>.7 and math.abs(hit.ImpactPoint.Z-p.Z)<350 then return hit.ImpactPoint.Z+3 end
 end
 function A:clearance(from,to,radius,half,extra)
  local hit={};local ignore=self:ignore(extra)
  return not _G.MC_OUT_K('CapsuleTraceSingle',k,self.env.player,from,to,radius,half,0,false,ignore,0,hit,true,color,color,0)
 end
 function A:tileClear(p,kind)
  local r,h=size(kind);local centre={X=p.X,Y=p.Y,Z=p.Z+h+20}
  return self:clearance(centre,centre,r,h)
 end
 function A:spawnAnchor()
  local p=vec(self.env.player:K2_GetActorLocation())
  p.Z=p.Z-self.env.player.CapsuleComponent:GetScaledCapsuleHalfHeight()
  return p
 end
 function A:spawnPosition(i,count,boss,mobKind,anchor)
  local p=anchor or self:spawnAnchor();local feet=p.Z
  if boss=='dragon'then
   local yaw=math.rad(self.env.controller.PlayerCameraManager:GetCameraRotation().Yaw)
   local q={X=p.X+1800*math.cos(yaw),Y=p.Y+1800*math.sin(yaw),Z=feet};local z=self:floor(q)
   if z then q.Z=z+800;local r,half=size('enderdragon');local centre={X=q.X,Y=q.Y,Z=q.Z+half+20};if self:clearance(centre,centre,r,half)then return q end end
   return nil
  end
  for attempt=0,3 do
   local angle=2*math.pi*(i-1)/count+attempt*.39;local radius=650+attempt*100
   local q={X=p.X+radius*math.cos(angle),Y=p.Y+radius*math.sin(angle),Z=feet};local z=self:floor(q)
   if z then q.Z=z;local radius,half=size(mobKind or boss)
    local start={X=q.X,Y=q.Y,Z=q.Z+half+20};local lift=boss=='wither'and 1000 or boss=='dragon'and 800 or 0
    local finish={X=q.X,Y=q.Y,Z=q.Z+half+lift+20}
    if self:clearance(start,finish,radius,half)then q.Z=q.Z+lift;return q end
   end
  end
 end

 local function applyPose(row,input)
  local pose=row.pose
  if not F.frame then return F.apply(pose,input)end
  local frames,material=F.frame(pose,input)
  local prev=row.lastFrames
  local saved=row.lastScalars or {};row.lastScalars=saved
  for i,p in ipairs(frames)do
   local old=prev and prev[i]
   local part=pose.parts[i]
   local l=p.location;local r=p.rotation;local scale=p.scale
   if not old or l.X~=old.location.X or l.Y~=old.location.Y or l.Z~=old.location.Z then
    _G.MC_OUT_K('K2_SetRelativeLocation',part,l,false,{},true)
   end
   if not old or r.Pitch~=old.rotation.Pitch or r.Yaw~=old.rotation.Yaw or r.Roll~=old.rotation.Roll then
    _G.MC_OUT_K('K2_SetRelativeRotation',part,r,false,{},true)
   end
   if not old or scale.X~=old.scale.X or scale.Y~=old.scale.Y or scale.Z~=old.scale.Z then part:SetRelativeScale3D(scale)end
   if not old or p.visible~=old.visible then part:SetVisibility(p.visible,false)end
  end
  row.lastFrames=frames
  for key,value in pairs(material)do
   if key~='WhiteOverlay' and saved[key]~=value then
    local name=UE.FindOrAddFName(key)
    for _,mid in pairs(pose.materials)do if V(mid)then mid:SetScalarParameterValue(name,value)end end
    saved[key]=value
   end
  end
 end
 local function finishModel(row)
  local a=row.actor
  for i,part in ipairs(row.pose.models or {})do
   if row.kind=='skeleton' and part.name=='right_arm' then
    bowGrip=bowGrip or dofile(ctx.base..'/item_display66.lua').skeleton_bow.right
    local bow=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false)
    assert(V(bow));bow:SetMobility(2);bow:SetCollisionEnabled(0);bow:SetGenerateOverlapEvents(false)
    assert(bow:K2_AttachToComponent(row.pose.parts[i],UE.FindOrAddFName('None'),2,2,2,false))
    assert(bow:SetStaticMesh(asset(bowMesh)))
    local grip=vec(bowGrip.Translation);grip.Z=grip.Z-75
    _G.MC_OUT_K('K2_SetRelativeTransform',bow,tf(grip,bowGrip.Rotation,bowGrip.Scale3D),false,{},true)
    row.bow=bow
   elseif row.kind=='enderdragon' and part.name=='head' then row.head=row.pose.parts[i] end
  end
  local input={ageInTicks=0,walkAnimationPos=0,walkAnimationSpeed=0}
  if row.kind=='enderdragon'then input.flightHistory={};for i=1,64 do input.flightHistory[i]={heightBlocks=row.p.Z/100,yawDegrees=0}end;input.flapTime=0;input.partialTick=0 end
  if row.kind=='warden'then input.clips={attack=false,sonicBoom=false,roar=false,sniff=false,emerge=false,dig=false}end
  applyPose(row,input)
 end
 function A:reveal(row)
  if row.boss then ctx.log('MC101_REVEAL '..row.kind..' parts='..#row.pose.parts)end
  if row.preparedHidden then row.actor:SetActorHiddenInGame(false);row.preparedHidden=nil end
  if row.bow then dark:mark(row.bow)end
  effect('death',row.p)
  for _,part in ipairs(row.pose.parts)do pcall(function()dark:mark(part)end)end
 end
 function A:create(row)
  local a,root=actor(row.p,row);row.pose=F.assemble({UE=UE,asset=asset},a,root,row.kind,tf())
  finishModel(row);self:reveal(row)
 end

 function A:prepareHordeMember(row)
  if not row.actor then
   local a,root=actor(row.p,row);a:SetActorHiddenInGame(true);row.preparedHidden=true
   row.assemblyRoot=root;row.assemblyTransform=tf();row.pose=F.beginAssembly({UE=UE,asset=asset},row.kind)
   return false
  end
  if row.assemblyRoot then
   if F.assembleParts(row.pose,row.actor,row.assemblyRoot,row.assemblyTransform,4,os.clock()+.002)then
    row.assemblyRoot=nil;row.assemblyTransform=nil
   end
   return false
  end
  finishModel(row);return true
 end
 function A:destroy(row,poof)
  if row.actor then if poof then pcall(effect,'death',row.p)end;destroy(row.actor);row.actor=nil end
 end
 function A:move(row,q)
  local old=row.p;local flying=row.kind=='wither'or row.kind=='enderdragon'
  if not flying then local z=self:floor(q);if not z or math.abs(z-old.Z)>120 then return nil end;q.Z=z end
  local radius,half=size(row.kind)
  
  local from={X=old.X,Y=old.Y,Z=old.Z+half+20};local to={X=q.X,Y=q.Y,Z=q.Z+half+20}
  if not self:clearance(from,to,radius,half,row.actor)then return nil end
  return vec(q)
 end

 function A:tint(row,red,white)
  if row.tintRed==red and row.tintWhite==white then return end
  row.tintRed,row.tintWhite=red,white
  for _,mid in pairs(row.pose and row.pose.materials or {})do
   if V(mid)then mid:SetScalarParameterValue(UE.FindOrAddFName('Hurt'),red and 1 or 0);mid:SetScalarParameterValue(UE.FindOrAddFName('WhiteOverlay'),white and 1 or 0)end
  end
 end
 function A:sound(row,event,now,ambient)
  if not ctx.sound then return false end
  local kept={};for _,t in ipairs(soundStarts)do if now-t<1 and now>=t then kept[#kept+1]=t end end;soundStarts=kept
  if #soundStarts>=4 or (ambient and now<(ambientUntil[row.kind]or 0))then return false end
  soundStarts[#soundStarts+1]=now

  if ambient then ambientUntil[row.kind]=now+12 end
  pcall(ctx.sound.play,ctx.sound,event,row.p,.55,self.env);return true
 end
 function A:soundTick(row,now,cmd)
  if row.kind~='creeper' and now>=(row.ambientAt or row.born+8+math.random()*6)then
   row.ambientAt=now+12+math.random()*8;self:sound(row,'entity.'..row.kind..'.ambient',now,true)
  end
  if row.fuseAt and not row.fuseSound then self:sound(row,'entity.creeper.primed',now);row.fuseSound=true
  elseif not row.fuseAt then row.fuseSound=false end
 end
 function A:hurt(row,now,lethal)
  row.hurtUntil=now+.3;self:tint(row,true,false)
  self:sound(row,'entity.'..row.kind..(lethal and '.death' or '.hurt'),now)
  if not lethal then
   local p=self.env.player:K2_GetActorLocation();local dx,dy=row.p.X-p.X,row.p.Y-p.Y;local d=math.sqrt(dx*dx+dy*dy)
   if d>1 then
    local q=self:move(row,{X=row.p.X+80*dx/d,Y=row.p.Y+80*dy/d,Z=row.p.Z})
    if q then row.previous=row.p;row.p=q;row.movedAt=now;row.moveDuration=.15;row.knockbackUntil=now+.15;row.arc=nil end
   end
   if row.kind=='enderman' and now>=(row.teleportAt or 0)then self:teleport(row,now,p);row.teleportAt=now+4 end
  end
 end
 function A:teleport(row,now,target)
  local old=row.p;local player=self.env.player:K2_GetActorLocation()
  local yaw=math.rad(self.env.controller.PlayerCameraManager:GetCameraRotation().Yaw)
  for attempt=1,6 do
   local a=attempt==1 and yaw+math.pi or math.random()*2*math.pi
   local origin=attempt==1 and player or old;local radius=attempt==1 and 350 or 300+math.random()*300
   local q={X=origin.X+radius*math.cos(a),Y=origin.Y+radius*math.sin(a),Z=old.Z}
   local z=self:floor(q)
   if z then q.Z=z end
   if z and dist(old,q)>=300 and dist(old,q)<=600 then
    local r,h=size(row.kind);local centre={X=q.X,Y=q.Y,Z=q.Z+h+20}
    if self:clearance(centre,centre,r,h,row.actor)then
     effect('death',old);effect('death',q);row.p=q;row.previous=q;row.movedAt=now;row.moveDuration=.1
     _G.MC_OUT_K('K2_SetActorLocation',row.actor,q,false,{},true);return true
    end
   end
  end
  return false
 end
 function A:arcMove(row,goal,kind,now)
  local q=self:move(row,goal);if not q then return nil end
  local radius,half=size(row.kind);local height=kind=='spider'and 100 or 65
  local a={X=row.p.X,Y=row.p.Y,Z=row.p.Z+half+20};local b={X=q.X,Y=q.Y,Z=q.Z+half+20}
  local apex={X=(a.X+b.X)/2,Y=(a.Y+b.Y)/2,Z=math.max(a.Z,b.Z)+height}
  if not self:clearance(a,apex,radius,half,row.actor)or not self:clearance(apex,b,radius,half,row.actor)then return nil end
  row.arc={untilAt=now+.5,height=height,kind=kind};row.moveDuration=.5;return q
 end
 function A:render(row,now)
  if not V(row.actor)then return end
  local start=row.previous or row.p;local f=math.max(0,math.min(1,(now-(row.movedAt or now))/(row.moveDuration or .1)))
  local p={X=start.X+(row.p.X-start.X)*f,Y=start.Y+(row.p.Y-start.Y)*f,Z=start.Z+(row.p.Z-start.Z)*f}
  if row.arc and f<1 then p.Z=p.Z+math.sin(math.pi*f)*row.arc.height end
    if row.emergeUntil and now<row.emergeUntil then
     local _,half=size(row.kind);p.Z=p.Z-half*1.6*math.min(1,(row.emergeUntil-now)/(row.emergeUntil-row.born))
    end
  if row.renderX~=p.X or row.renderY~=p.Y or row.renderZ~=p.Z then
   _G.MC_OUT_K('K2_SetActorLocation',row.actor,p,false,{},true)
   row.renderX,row.renderY,row.renderZ=p.X,p.Y,p.Z
  end
  if row.deadAt and not row.boss then row.actor:K2_SetActorRotation({Pitch=0,Yaw=row.yaw or 0,Roll=90*math.min(1,math.max(0,now-row.deadAt))},true)end
  if row.arc and row.arc.kind=='slime'then
   local squish=math.sin(math.pi*f);row.slimeScaled=true;row.actor:SetActorScale3D({X=1-.15*squish,Y=1-.15*squish,Z=1+.3*squish})
  end
 end
 function A:pose(row,now,cmd)
  if row.slimeScaled and not row.arc then row.actor:SetActorScale3D({X=1,Y=1,Z=1});row.slimeScaled=false end
  row.walk=(row.walk or 0)+(cmd.speed or 0)*.001;row.yaw=cmd.yaw
  row.actor:K2_SetActorRotation({Pitch=cmd.pitch or 0,Yaw=cmd.yaw,Roll=cmd.bank or 0},true)
  local input={ageInTicks=(now-row.born)*20,walkAnimationPos=row.walk,walkAnimationSpeed=(cmd.speed or 0)>0 and .8 or 0,headYaw=0,headPitch=0,aggressive=true,
   attackProgress=row.attackAt and now-row.attackAt<.6 and math.max(0,(now-row.attackAt)/.6)or 0,
   bowAiming=row.kind=='skeleton'and now>=row.nextAttack-1,
   swell=row.fuseAt and math.max(0,math.min(1,(now-row.fuseAt)/1.5))or 0}
  
  if row.kind=='creeper'and(input.swell>0 or row.swollen)then
   local f=input.swell;local w=1+math.sin(f*100)*f*.01;local xy=(1+f*f*f*f*.4)*w;local z=(1+f*f*f*f*.1)/w
   row.actor:SetActorScale3D({X=xy,Y=xy,Z=z});row.swollen=f>0
  end
  
  if row.kind=='wither'then input.sideHeadYaw={-20,20};input.sideHeadPitch={15,15}end
  if row.kind=='warden'then
   local sonic=row.sonicAt and now-row.sonicAt<2.3
   local punch=row.punchAt and now-row.punchAt<.85
   input.clips={attack=punch and(row.punchAt-row.born)*20 or false,sonicBoom=sonic and(row.sonicAt-row.born)*20 or false,roar=false,sniff=false,emerge=false,dig=false}
   input.heartAnimation=sonic and (.55+.45*math.sin((now-row.sonicAt)*10)) or .12
   input.tendrilAnimation=sonic and .85 or .12
  end
  if row.kind=='enderdragon'then
   local tick=math.floor((now-row.born)*20)
   local history=row.flightHistory or {}
   while #history<64 do history[#history+1]={heightBlocks=row.p.Z/100,yawDegrees=cmd.yaw}end
   for i=1,math.min(64,tick-(row.flightTick or tick)) do
    local sample=table.remove(history,1);sample.heightBlocks=row.p.Z/100;sample.yawDegrees=cmd.yaw
    history[#history+1]=sample
   end
   row.flightHistory=history;row.flightTick=tick
   input.flightHistory=history;input.flapTime=(now-row.born);input.partialTick=(now-row.born)*20-tick
  end
  applyPose(row,input)
  local red=now<(row.hurtUntil or 0);local white=row.fuseAt and math.floor((now-row.fuseAt)/.25)%2==0 or false
  
  self:tint(row,red,white)
 end
 function A:line(from,to,ignore)
  local hit={};return not _G.MC_OUT_K('LineTraceSingle',k,self.env.player,from,to,0,false,{self.env.player,self.hero.actor,ignore},0,hit,true,color,color,0)
 end
 function A:damage(from,amount)
  local target=self.env.player;if not V(target)or not V(target.CharacterParameterComponent)or target.CharacterParameterComponent:IsDead()or not V(target.CapsuleComponent)then return end
  local q=vec(target:K2_GetActorLocation());if not self:line(from,q,self.hero.actor)then return end
  local info={Attacker=self.hero.actor,Defender=target,HitComponent=target.CapsuleComponent,Power=amount,Category=0,Element=0,AttackType=0,WeaponType=0,
   HitLocation=q,HitInfo={bBlockingHit=true,ImpactPoint=q,Location=q},IsLeanBack=true,IsBlow=false,BlowVelocity=zero,SneakAttackRate=1,DamageRatePerCollision=1,
   PvPBuildingDamageRate=0,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=0,WeaponDamageRatePvP=1,AttackStaticItemID=UE.FindOrAddFName('None'),bAttackableToFriend=false,IgnoreShield=false,CameraShake=0}
  UE.Object('/Script/Pal.Default__PalUtility'):ProcessDamageAndPlayEffects(self.hero.actor,target,info)
 end
 function A:shot(row,kind,p,target,offset)
  if #self.shots>=16 then return end
  local shot={p=vec(p),untilAt=os.clock()+3};self.shots[#self.shots+1]=shot
  local a,root=actor(p,shot);local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false);assert(V(c))
  c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);assert(c:K2_AttachToComponent(root,UE.FindOrAddFName('None'),2,2,2,false))
  local path=kind=='skeleton'and'/Game/MinecraftMobs/Task45/SM_arrow_shaft.SM_arrow_shaft'or kind=='wither'and'/Game/MinecraftBossD/SM_WitherSkullD.SM_WitherSkullD'or kind=='enderdragon'and'/Game/MinecraftBossD/SM_BossDPurple.SM_BossDPurple'or'/Game/MinecraftHostiles107/SM_potion_body.SM_potion_body'
  c:SetStaticMesh(asset(path));dark:mark(c);shot.component=c;shot.power=power*.25;shot.kind=kind
  local aim={X=target.X,Y=target.Y+(offset or 0),Z=target.Z};local d=math.max(1,dist(p,aim))
  local speed=kind=='enderdragon' and 900 or 1400
  shot.velocity={X=(aim.X-p.X)/d*speed,Y=(aim.Y-p.Y)/d*speed,Z=(aim.Z-p.Z)/d*speed}
  if kind=='enderdragon' then
   c:SetRelativeScale3D({X=.75,Y=.75,Z=.75})
   shot.trailAt=os.clock();shot.trailBursts=0
   self:sound(row,'entity.enderdragon.shoot',os.clock())
  end
 end
 function A:beam(from,to,now)

  local r={expires=now+.62,start=now,rings={},shown=0};self.effects[#self.effects+1]=r
  local a,root=actor(from,r)
  for i=1,12 do
   local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false);assert(V(c));c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);c:SetCastShadow(false)
   assert(c:K2_AttachToComponent(root,UE.FindOrAddFName('None'),2,2,2,false));c:SetStaticMesh(asset('/Game/MinecraftBossC/SM_WardenSonicC.SM_WardenSonicC'))
   local f=i/12;_G.MC_OUT_K('K2_SetRelativeLocation',c,{X=(to.X-from.X)*f,Y=(to.Y-from.Y)*f,Z=(to.Z-from.Z)*f},false,{},true)
   local size=.15+.12*f;c:SetRelativeScale3D({X=size,Y=size,Z=size});dark:mark(c)
   c:SetVisibility(false,false);r.rings[i]=c
  end
 end
 function A:attack(row,kind,target)
  local p=vec(row.p);p.Z=p.Z+100;local now=os.clock();row.attackAt=now
  local events={skeleton='entity.skeleton.attack',wither='entity.wither.shoot',enderdragon='entity.enderdragon.growl',creeper='entity.creeper.explode'}
  if events[kind]then self:sound(row,events[kind],now)end
  if kind=='skeleton'then self:shot(row,kind,p,target,0)
  elseif kind=='wither'then for _,offset in ipairs({-100,0,100})do self:shot(row,kind,p,target,offset)end
  elseif kind=='creeper'then effect('explosion',p);if dist(p,target)<600 then self:damage(p,power*.4)end;row.hp=0
  elseif kind=='warden'and dist(p,target)<300 then
   row.sonicAt=nil;row.sonicFire=nil;row.punchAt=now;row.punchFire=now+.32
  elseif kind=='warden'then
   
   row.punchAt=nil;row.punchFire=nil;row.sonicAt=now;row.sonicFire=now+1.1;self:sound(row,'entity.warden.sonic_charge',now)
  elseif kind=='enderdragon'then
   if V(row.head) then p=vec(row.head:K2_GetComponentLocation())end
   self:shot(row,kind,p,target,0)
  elseif dist(p,target)<250 then self:damage(p,power*.18)end
 end
 function A:update(now)
  local kept={};local target=vec(self.env.player:K2_GetActorLocation())
  for _,row in ipairs(self.rows or{})do
   if row.punchFire and now>=row.punchFire then
    row.punchFire=nil
    local origin=vec(row.p);origin.Z=origin.Z+100
    if not row.deadAt and V(row.actor) and dist(origin,target)<300 then self:damage(origin,power*.45)end
   end
   if row.sonicFire and now>=row.sonicFire then row.sonicFire=nil
    if not row.deadAt and V(row.actor)then
     local p=vec(row.p);p.Z=p.Z+130;self:beam(p,target,now);self:sound(row,'entity.warden.sonic_boom',now)
     if dist(p,target)<1400 then row.wave={at=now+.23,from=p,to=vec(target)}end
    end
   end
   if row.wave and now>=row.wave.at then
    local wave=row.wave;row.wave=nil
    if not row.deadAt and V(row.actor) and dist(wave.to,target)<150 then self:damage(wave.from,power*.35)end
   end
  end
  for _,shot in ipairs(self.shots)do
   local old=shot.p;local dt=math.min(.1,math.max(0,now-(shot.lastAt or now-.1)));shot.lastAt=now
   local q={X=old.X+shot.velocity.X*dt,Y=old.Y+shot.velocity.Y*dt,Z=old.Z+shot.velocity.Z*dt}
   if now>=shot.untilAt or not self:line(old,q,shot.actor)then destroy(shot.actor)
   elseif dist(q,target)<130 then self:damage(old,shot.power);effect(shot.kind=='enderdragon' and 'raid_pearl' or 'death',q);destroy(shot.actor)
   else
    shot.p=q;_G.MC_OUT_K('K2_SetActorLocation',shot.actor,q,false,{},true)
    if shot.trailAt and shot.trailBursts<6 and now>=shot.trailAt then
     effect('raid_glitch_depart',old);shot.trailAt=now+.18;shot.trailBursts=shot.trailBursts+1
    end
    kept[#kept+1]=shot
   end
  end
  self.shots=kept
  local effects={}
  for _,r in ipairs(self.effects)do
   if now>=r.expires then destroy(r.actor)
   else
    local count=math.min(#r.rings,1+math.floor((now-r.start)*50))
    for i=r.shown+1,count do r.rings[i]:SetVisibility(true,false)end
    r.shown=count;effects[#effects+1]=r
   end
  end
  self.effects=effects
 end
 function A:clearShots()for _,r in ipairs(self.shots)do pcall(destroy,r.actor)end;self.shots={};for _,r in ipairs(self.effects)do pcall(destroy,r.actor)end;self.effects={}end

 function A:pickHit(rows)
  local p=self.env.player:K2_GetActorLocation();local camera=self.env.controller.PlayerCameraManager
  local eye=camera:GetCameraLocation();local rot=camera:GetCameraRotation()
  local pitch,yaw=math.rad(rot.Pitch),math.rad(rot.Yaw);local f={X=math.cos(pitch)*math.cos(yaw),Y=math.cos(pitch)*math.sin(yaw),Z=math.sin(pitch)}
  local head={X=p.X,Y=p.Y,Z=p.Z+60}
  local function aim(c,radius)
   local v={X=c.X-eye.X,Y=c.Y-eye.Y,Z=c.Z-eye.Z};local t=v.X*f.X+v.Y*f.Y+v.Z*f.Z;if t<=0 then return math.huge end
   local x,y,z=v.X-f.X*t,v.Y-f.Y*t,v.Z-f.Z*t;return math.sqrt(x*x+y*y+z*z)-radius
  end
  local best,bestD,near
  for _,r in ipairs(rows)do if r.hp>0 and not r.deadAt and V(r.actor)then
   local radius,half=size(r.kind);local c={X=r.p.X,Y=r.p.Y,Z=r.p.Z+half};local d=math.max(0,math.sqrt((c.X-p.X)^2+(c.Y-p.Y)^2)-radius)
   local off=aim(c,radius)
   if not near or d<near.d then near={kind=r.kind,d=d,off=off}end
   if d<=350 and off<=60 and(not bestD or d<bestD)then
    local clear=self:line(head,c,r.actor);near.los=clear
    if clear then best,bestD=r,d end
   end
  end end
  if best then
   local h=self.hero.actor:K2_GetActorLocation();local d=math.sqrt((h.X-p.X)^2+(h.Y-p.Y)^2)-40
   if d<bestD and aim({X=h.X,Y=h.Y,Z=h.Z},40)<=0 then near.hero=true;best=nil end
  end
  local now=os.clock()
  if best then ctx.log(string.format('MC72_PHANTOM_HIT kind=%s hp=%d',best.kind,best.hp-1))
  elseif near and now>=(self.missLogAt or 0)then self.missLogAt=now+1
   ctx.log(string.format('MC72_PHANTOM_MISS nearest=%s reach_cm=%.0f aim_off_cm=%.0f los=%s hero=%s',near.kind,near.d,near.off,tostring(near.los),tostring(near.hero==true)))
  end
  return best
 end
 return A
end

