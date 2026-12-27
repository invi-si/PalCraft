-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local ignoredHitBufferJ={}
local function ignoredHitJ()
 
 for k in pairs(ignoredHitBufferJ)do ignoredHitBufferJ[k]=nil end
 return ignoredHitBufferJ
end

return function(ctx)
 local timers=dofile(ctx.base..'/timers.lua');local models=assert(loadfile(ctx.base..'/model_registryJ.lua'))(ctx.base);local motion=dofile(ctx.base..'/mob_motion.lua')
 local ownedPose=dofile(ctx.base..'/poseK.lua')
 local M={slots={},arrows={},assets={},events={},activation=0,maxMs=0,defs={},motion=motion}
 local function vec(x,y,z)return{X=x,Y=y,Z=z}end
 local function tf(p)return{Rotation={X=0,Y=0,Z=0,W=1},Translation=p,Scale3D=vec(1,1,1)}end
 local function copy(p)return vec(p.X,p.Y,p.Z)end
 local function dist(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)end
 local function typed(o,path)return ctx.valid(o)and o:IsA(ctx.UE.Object(path))end
 local function unwrap(o)if type(o)=='userdata'and o.get then return o:get()end;return o end
 function M:event(action,s,extra)
  local d={action=action,slot=s and s.index,kind=s and s.kind,time=os.clock(),serial=s and s.serial,generation=s and s.generation,position=s and s.p and copy(s.p)}
  for k,v in pairs(extra or{})do d[k]=v end;self.events[#self.events+1]=d;if #self.events>256 then table.remove(self.events,1)end
  if ctx.config.debug then ctx.log('MC41_'..action:upper()..' kind='..tostring(d.kind)..' slot='..tostring(d.slot)..' serial='..tostring(d.serial))end
 end
 function M:guard(env)return env and env.status=='alive'and env.epoch==ctx.epoch()and self.epoch==ctx.epoch()and ctx.ready()and not ctx.quiesced()end
 function M:asset(path,class)
  class=class or'/Script/Engine.StaticMesh'
  local a=self.assets[path];if typed(a,class)then return a end
  local pkg,name=path:match('^(.*)%.([^%.]+)$')
  a=ctx.UE.GetAsset109(ctx.UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=ctx.UE.FindOrAddFName(pkg),AssetName=ctx.UE.FindOrAddFName(name)})
  if not typed(a,class)then a=ctx.UE.Object(path)end
  assert(typed(a,class)and ctx.UE.AssetMatchesRA(a,path),'Mob asset missing '..path)
  ctx.retain(a);self.assets[path]=a;return a
 end
 function M:validate(s,env)
  assert(self:guard(env));if s.validatedAt and os.clock()-s.validatedAt<1 and s.validatedEpoch==self.epoch then return end
  assert(typed(s.actor,'/Script/Engine.Actor')and s.actor:GetWorld():GetAddress()==env.world:GetAddress(),'Invalid mob pool world')
  assert(s.actor:ActorHasTag(ctx.UE.FindOrAddFName(s.tag)),'Invalid mob tag')
  assert(typed(s.actor:GetOuter(),'/Script/Engine.Level'),'Mob actor not level-owned')
  for _,c in ipairs(s.parts)do assert(typed(c,'/Script/Engine.StaticMeshComponent')and c:GetOwner():GetAddress()==s.actor:GetAddress()and c:GetOuter():GetAddress()==s.actor:GetAddress(),'Invalid mob part owner')end
  s.validatedAt=os.clock();s.validatedEpoch=self.epoch
 end
 function M:create(env,index,arrow,retained)
  assert(arrow,"Native creatures only")
  local tag=('MC41Arrow:')..index;local a=retained;local parts={}
  if a then
   local result=a:K2_GetComponentsByClass(ctx.UE.Object('/Script/Engine.StaticMeshComponent'))
    local function keep(comp)for i=1,1 do if comp:ComponentHasTag(ctx.UE.FindOrAddFName('MC41Part:'..i))then assert(not parts[i],'Duplicate pooled part tag');parts[i]=comp;break end end end
    if type(result)=='table'then for _,v in ipairs(result)do local ok,c=pcall(function()return v:get()end);keep(ok and c or v)end
    else result:ForEach(function(_,v)keep(v:get())end)end
   assert(#parts==(1),'Retained mob component count')
  else
   local g=ctx.UE.Object('/Script/Engine.Default__GameplayStatics');local transform=tf(env.player:K2_GetActorLocation())
   a=g:BeginDeferredActorSpawnFromClass(env.world,ctx.UE.Object('/Script/Engine.Actor'),transform,1,nil);assert(typed(a,'/Script/Engine.Actor'));a=g:FinishSpawningActor(a,transform)
   a.Tags={ctx.UE.FindOrAddFName('MC41Arrow'),ctx.UE.FindOrAddFName(tag)}
   local s={index=index,actor=a,tag=tag,parts=parts};self.arrows[index]=s
   local root=a:AddComponentByClass(ctx.UE.Object('/Script/Engine.SceneComponent'),false,tf(vec(0,0,0)),false);assert(typed(root,'/Script/Engine.SceneComponent'));root:SetMobility(2)
   for i=1,1 do local c=a:AddComponentByClass(ctx.UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(vec(0,0,0)),false);assert(typed(c,'/Script/Engine.StaticMeshComponent'));c.ComponentTags={ctx.UE.FindOrAddFName('MC41Part:'..i)};c:SetMobility(2);c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);parts[i]=c end
  end
  local s={index=index,actor=a,tag=tag,parts=parts};self.arrows[index]=s
  self:validate(s,env);a:SetActorEnableCollision(false);a:SetActorHiddenInGame(true)

  self:event('pool_created',s,{arrow=arrow,retained=retained~=nil,actor=a:GetAddress()});return s
 end
 function M:paint(s,kind,env,first,last)
  self:validate(s,env)
  assert(kind=='arrow');if s.paintedKind61==kind then return end
  for i=first or 1,last or #s.parts do local c=s.parts[i];local d=models[kind][i]
   c:SetVisibility(d~=nil,false)
   if d then
     if d.mesh then
      local mesh=self:asset(d.mesh);c:SetStaticMesh(mesh);c:SetMaterial(0,mesh:GetMaterial(0))
     else c:SetStaticMesh(nil)end
    c:K2_AttachToComponent(s.actor.RootComponent,ctx.UE.FindOrAddFName('None'),2,2,2,false)
    ownedPose(c,{location=d.location,rotation=d.rotation,scale=vec(1,1,1)})
   end
  end
  s.paintedKind61=kind
 end
 function M:hide(s,env,why)
  self:validate(s,env);s.actor:SetActorHiddenInGame(true);s.active=false;s.pickupZ3=nil;s.fuse=nil;s.poof=nil;s.flashUntil=nil;self:event('despawn',s,{reason=why})

 end
 function M:damageTarget(target,s,env,fraction)
  if target:GetAddress()==env.player:GetAddress()then self:damage(env,fraction,s.kind)else self.combat:damage(target,s,env,fraction)end
 end
 function M:damage(env,fraction,why)
  if ctx.UE.creativeMode and ctx.UE.creativeMode:protects(env)then return end
  local c=env.player.CharacterParameterComponent;local hp,max=c:GetHP().Value,c:GetMaxHP().Value
  if hp<=0 or max<=0 then return end
  if hp/max>fraction then ctx.mechanics:damage(env,fraction,why)
  else
   
   env.status='dead';if ctx.UE.noteDeath78 then ctx.UE.noteDeath78()end;local u=ctx.UE.Object('/Script/Pal.Default__PalUtility');u:SetHPByRateToCharacter(env.player,0);u:ProcessDeadAction(env.player);c:ZeroDyingHP_ToServer();ctx.log('MC41_LETHAL_NATIVE_DEATH cause='..why..' before='..hp)
  end
 end
 function M:projectiles(env,now)self.arrowsVA:tick(env,now)end

 function M:captureSwing()return nil end
 function M:hit(e)
  if not self:guard(e)then return false end
  local shooter=e.player.ShooterComponent
  if not ctx.valid(shooter)then return false end
  return ctx.valid(shooter:GetHasWeapon())and not shooter:IsCurrentWeaponMelee()
 end
 local nativeSpecies={MC_Zombie=true,MC_Skeleton=true,MC_Creeper=true,MC_Spider=true}
 function M:status(env)
  local active=0;local rows={}
  for _,s in ipairs(ctx.UE.zombie77 and ctx.UE.zombie77.slots or{})do
   if nativeSpecies[s.species]and ctx.valid(s.host)then
    active=active+1;rows[active]={kind=s.kind,actor=s.address,owned=s.owned108==true,active=true,native=true}
   end
  end
  return{combat=self.combat:status(),enabled=ctx.config.mobs,epoch=self.epoch,pool=0,active=active,arrows=#self.arrows,rows=rows,events=self.events,max_update_ms=self.maxMs,nativeCharacters=active}
 end
 function M:needsTargets136()
  if ctx.UE.raid31 and ctx.UE.raid31.active then return true end
  local pickup=false
  for _,a in ipairs(self.arrows)do
   if a.active then
    if a.pickupZ3 then pickup=true
    elseif not a.stuckVA then return true end
   end
  end
  return false,pickup
 end

 function M:consumeShot(env)
  local shot
  if not self:guard(env)then self.localAmmo65=nil;return end
  local shooter=env.player.ShooterComponent
  if not ctx.valid(shooter)or shooter:IsCurrentWeaponMelee()then self.localAmmo65=nil;return end
  local weapon=shooter:GetHasWeapon();if not ctx.valid(weapon)then self.localAmmo65=nil;return end
  local id=weapon:GetItemId().StaticId:ToString();if id~='MC_Bow'then self.localAmmo65=nil;return end
  local address=weapon:GetAddress()
  local loaded=weapon:GetRemainBulletCount();local ammo=loaded+weapon:GetInventoryBulletCount();local previous=self.localAmmo65
  self.localAmmo65={id=id,address=address,ammo=ammo,loaded=loaded,epoch=self.epoch}

  if id=='MC_Bow'and previous and previous.epoch==self.epoch and previous.address==address and previous.id==id and previous.loaded==loaded+1 and loaded==0 and(ctx.combatInput or ctx.gameplayInput)(env)then
   shot={at=os.clock(),epoch=self.epoch,activation=self.activation,localBowZ3=true}
   ctx.log('MCZ3_LOCAL_BOW_RELEASE loaded_before='..previous.loaded..' loaded_after='..loaded)
  end
  if not shot or shot.epoch~=self.epoch or os.clock()-shot.at>.2 or not(ctx.combatInput or ctx.gameplayInput)(env)then return end
  
  if not previous or previous.epoch~=self.epoch or previous.address~=address or previous.id~=id or ammo>=previous.ammo then return end
  local cam=env.controller.PlayerCameraManager;local r=cam:GetCameraRotation();local pitch,yaw=math.rad(r.Pitch),math.rad(r.Yaw)
  shot.weapon=id;shot.bow=id:lower():find('bow',1,true)~=nil;shot.origin=copy(cam:GetCameraLocation());shot.player=copy(env.player:K2_GetActorLocation());shot.direction=vec(math.cos(pitch)*math.cos(yaw),math.cos(pitch)*math.sin(yaw),math.sin(pitch))
  self:recoverArrowZ3(env,shot)
 end
 function M:recoverArrowZ3(env,shot)
  local finish=vec(shot.origin.X+shot.direction.X*4000,shot.origin.Y+shot.direction.Y*4000,shot.origin.Z+shot.direction.Z*4000)
  local hit={};local color={R=0,G=0,B=0,A=0}
  if not _G.MC_OUT_K('LineTraceSingle',ctx.UE.GetKismetSystemLibrary(),env.player,shot.origin,finish,0,false,{env.player},0,hit,true,color,color,0)then return end
  local component=hit.Component:Get();local owner=ctx.valid(component)and component:GetOwner()
  if typed(owner,'/Script/Pal.PalCharacter')then return end
  local arrow;for _,a in ipairs(self.arrows)do if not a.active then arrow=a;break end end;if not arrow then return end
  self:paint(arrow,'arrow',env);local point=hit.ImpactPoint
  arrow.p=vec(point.X-shot.direction.X*16,point.Y-shot.direction.Y*16,point.Z-shot.direction.Z*16)
  local now=os.clock();arrow.pickupZ3={ready=now+math.max(.3,dist(shot.origin,arrow.p)/3000),shown=false};arrow.untilAt=now+60;arrow.active=true;arrow.kind='arrow'
  ownedPose(arrow.actor.RootComponent,{location=arrow.p,rotation={Pitch=math.deg(math.asin(shot.direction.Z)),Yaw=math.deg(math.atan(shot.direction.Y,shot.direction.X)),Roll=0},scale=vec(1,1,1)})
  arrow.actor:SetActorHiddenInGame(true);self:event('arrow_recoverable',arrow,{nativeAmmoSpent=true,playerBow=true,position=copy(arrow.p)});ctx.log('MCZ3_ARROW_RECOVERABLE world_impact=true')
 end
 function M:pickupArrowZ3(env,a,now,p)
  local pickup=a.pickupZ3;if now<pickup.ready then return end
  if not pickup.shown then a.actor:SetActorHiddenInGame(false);pickup.shown=true end
  if now>a.untilAt then self:hide(a,env,'player_arrow_expired');return end
  if dist(p,a.p)<180 then
   local n=ctx.items.native;local before=n:count(env,'Arrow')
   if ctx.UE.drops66 and ctx.UE.drops66:give(env,'Arrow',1,false)then
    local after=n:count(env,'Arrow');assert(after==before+1,'Arrow recovery must conserve ammo')
    self:event('arrow_pickup',a,{before=before,after=after,playerBow=true});ctx.log('MCZ3_ARROW_PICKUP before='..before..' after='..after);self:hide(a,env,'player_arrow_pickup')
   end
  end
 end
 function M:start(env)
  if ctx.config.mobs~=true and not self.fixtureEnabled then ctx.log('MC41_MOBS_DISABLED');return end
  if self.handle and not self.handle.finished and not self.handle.cancelled and self.epoch==ctx.epoch()then return end

  self.combat:reset();self.slots={};self.arrows={};self.poolReady=nil;self.paintJobE=nil;self.epoch=ctx.epoch();assert(self:guard(env))
  
  for _,entry in ipairs({{tag='MC41Arrow',dest=self.arrows,arrow=true}})do
   local found={};_G.MC_OUT_K('GetAllActorsWithTag',ctx.UE.Object('/Script/Engine.Default__GameplayStatics'),env.player,ctx.UE.FindOrAddFName(entry.tag),found)
   for _,v in ipairs(found)do local a=v:get();if typed(a,'/Script/Engine.Actor')and a:GetWorld():GetAddress()==env.world:GetAddress()then
    for i=1,8 do if a:ActorHasTag(ctx.UE.FindOrAddFName(entry.tag..':'..i))then assert(not entry.dest[i]);self:create(env,i,entry.arrow,a);break end end
   end end
  end
  local epoch=self.epoch;
  self.handle=timers.loop(1,function()
   if epoch~=ctx.epoch()or ctx.quiesced()then return true end;local alive=ctx.environment();if not self:guard(alive)then return false end
   local begin=os.clock();local now=begin;self:consumeShot(alive)
   if #self.arrows<8 then
    for i=1,8 do if not self.arrows[i]then self:create(alive,i,true);break end end
   else
    self.poolReady=true
    local tracking,pickup=self:needsTargets136()
    if tracking then self.combat:refresh(alive)
    elseif pickup then self.combat.playerPosition=copy(alive.player:K2_GetActorLocation())end
    self:projectiles(alive,now)
   end
   self.maxMs=math.max(self.maxMs,(os.clock()-begin)*1000);return false
  end,'lua-mobs')
  ctx.log('PC136_NATIVE_HOSTS epoch='..epoch..' simulated=0')
 end
 timers.onEpoch('mobs-wrappers',function()
  M.slots={};M.arrows={};M.assets={};M.handle=nil;M.epoch=nil;M.poolReady=nil
  M.events={};M.pauseSpawn=nil;M.maxMs=0;M.localAmmo65=nil
 end)
 timers.frame('pal-readiness',function()
  if not ctx.quiesced()and M:needsTargets136()then
   local env=ctx.environment();if M:guard(env)then M.combat:refresh(env)end
  end
 end)
 ctx.UE.mobs66=M
 M.combat=dofile(ctx.base..'/pal_combat.lua')(ctx,M)
 M.arrowsVA=dofile(ctx.base..'/arrowsVA.lua')(ctx,M)
 return M
end
