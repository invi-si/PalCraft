-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,costume)
 local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local C={events={}};local function vec(v)return{X=v.X,Y=v.Y,Z=v.Z}end
 function C:event(kind,s,extra)
  local row=extra or{};row.event=kind;row.at=os.clock();row.host=s.address
  self.events[#self.events+1]=row;if #self.events>80 then table.remove(self.events,1)end
  ctx.log('MC103_CREEPER_'..kind..' host='..s.address..' at='..row.at)
 end

 local function owner158(s,e)
  local a,p=s.host,s.parameter
  if not valid(a)or not valid(p)or s.recall108 or a.bHidden or not a:GetActiveActorFlag()
    or a:GetAddress()~=s.address or p:IsDead()or p:GetIsCapturedProcessing()then return end
  local world=a:GetWorld()
  if not valid(world)or not valid(e.world)or world:GetAddress()~=e.world:GetAddress()then return end
  local ip=p:GetIndividualParameter()
  local g=valid(ip)and ip.SaveParameter.OwnerPlayerUId
  if not g then return end
  if(g.A~=0 or g.B~=0 or g.C~=0 or g.D~=0)and p:IsInactiveOtomo()then return end
  return table.concat({g.A,g.B,g.C,g.D},':')
 end
 function C:begin(s,e,now,action)
  if s.fuseStart then return end
  local owner
  if not(UE.raid31 and UE.raid31.active)then
   if not valid(action)or not action:GetClass():GetFullName():find('BP_Action_Unique_PinkCat_CatPunch',1,true)then return end
   owner=owner158(s,e);if not owner then return end
  end
  local target=action:GetActionTarget();if not valid(target)then return end
  local cp=target.CharacterParameterComponent
  if not valid(cp)or cp:IsDead()then return end
  if owner and costume and costume.identity186 and not costume.identity186.canHit197(s,e,target,valid)then return end

  action:EndAction();action.bIsEndAction=true
  local controller=s.host:GetController();if valid(controller)then controller:WaitForSeconds(2)end
  s.fuseStart=now;s.fuse103={start=now,epoch=T.epoch,target=target,owner158=owner}
  self:event('FUSE',s,{nativeActionEnded=true,target=target:GetAddress(),targetHP=cp:GetHP().Value})
  return true
 end
 function C:clear(s)s.fuseStart=nil;s.fuse103=nil;s.nativeFuse317=nil end

 function C:native317(s,e,now)
  if s.fuse103 and not s.nativeFuse317 then return end
  if s.species~='MC_Creeper' or s.recall108 or s.deadAt or s.capturing
    or (UE.raid31 and UE.raid31.active) or not valid(s.action) or not valid(s.host)
    or not valid(s.parameter) or s.parameter:IsDead() or s.parameter:GetIsCapturedProcessing() then
   self:clear(s);return
  end
  local a=s.action:GetCurrentAction()
  if not valid(a) or a.bIsEndAction or not a:GetClass():GetFullName():find('/Game/Fleet291/PC291_Creeper_Explosion.',1,true) then
   if s.nativeFuse317 then self:clear(s)end
   return
  end
  local t=a.Elapsed291
  if type(t)~='number' or t<0 or t>=1.8 then self:clear(s);return end
  local cast=s.nativeFuse317
  if not cast or cast.obj~=a:GetAddress() or t<cast.age then
   self:clear(s)
   
   if t>=1.5 then return end
   local owner=owner158(s,e);if not owner then return end
   cast={obj=a:GetAddress(),age=t};s.nativeFuse317=cast
   s.fuseStart=now-t
   s.fuse103={start=now-t,epoch=T.epoch,target=a:GetActionTarget(),owner158=owner,native317=true}
   self:event('FUSE',s,{native317=true})
   if costume and costume.bossD and costume.bossD.prime219 then pcall(costume.bossD.prime219,costume.bossD)end
   ctx.sound:play('entity.creeper.primed',s.host:K2_GetActorLocation(),.8,e)
  end
  cast.age=t
  if not s.fuse103 then return end
  s.fuseStart=now-t
  self:tick(s,e,now,t)
 end
 function C:tick(s,e,now,elapsed317)
  local f=s.fuse103;if not f then return end
  if f.epoch~=T.epoch then if f.owner158 then self:clear(s)end;return end
  if s.sample and(s.sample.dead or s.sample.capturing)then self:clear(s);return end
  if not s.fuseStart or (elapsed317 or now-s.fuseStart)<1.5 then return end
  if f.owner158 then
   if (UE.raid31 and UE.raid31.active)or owner158(s,e)~=f.owner158 then self:clear(s);return end
   s.fuse103=nil
  end
  s.fuseStart=nil;f.burst=now
  local p=s.host:K2_GetActorLocation()
  local shown=false
  if f.native317 and costume and costume.bossD and costume.bossD.burst219 then
   local ok,result=pcall(costume.bossD.burst219,costume.bossD,e,p)
   shown=ok and result
  end
  if not shown and UE.effects66 then UE.effects66:emit(e,'explosion',p)end
  ctx.sound:play('entity.creeper.explode',p,.8,e);self:event('BURST',s,{elapsed=now-f.start})
  if f.native317 and not s.host:HasAuthority()then return end
  local target=f.target;f.target=nil
  if not valid(target)then return end
  if f.owner158 and costume and costume.identity186 and not costume.identity186.canHit197(s,e,target,valid)then return end
  local world=target:GetWorld();local cp=target.CharacterParameterComponent
  if not valid(world)or world:GetAddress()~=e.world:GetAddress()or not valid(cp)or cp:IsDead()or cp:GetIsCapturedProcessing()then return end
  local q=target:K2_GetActorLocation()
  if(p.X-q.X)^2+(p.Y-q.Y)^2>500^2 or math.abs(p.Z-q.Z)>250 then self:event('DODGED',s);return end
  local obstruction={};local color={R=0,G=0,B=0,A=0}
  if _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,p,q,0,false,{s.host,target},0,obstruction,true,color,color,0)then self:event('OCCLUDED',s);return end

  local info={Attacker=s.host,Defender=target,HitComponent=target.CapsuleComponent,Power=40,Category=0,Element=1,AttackType=0,WeaponType=0,
   HitLocation=vec(q),HitInfo={bBlockingHit=true,ImpactPoint=vec(q),Location=vec(q)},IsLeanBack=false,IsBlow=false,BlowVelocity={X=0,Y=0,Z=0},
   SneakAttackRate=1,DamageRatePerCollision=2/3,PvPBuildingDamageRate=1,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=1,WeaponDamageRatePvP=1,
   AttackStaticItemID=UE.FindOrAddFName('None'),bAttackableToFriend=false,IgnoreShield=false,CameraShake=1}
  local before=cp:GetHP().Value;f.delivered=true
  UE.Object('/Script/Pal.Default__PalUtility'):ProcessDamageAndPlayEffects(s.host,target,info)
  self:event('HIT',s,{elapsed=now-f.start,before=before,after=cp:GetHP().Value,power=info.Power})
 end
 T.onEpoch('creeper103',function()C.events={}end)
 return C
end
