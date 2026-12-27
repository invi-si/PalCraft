-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local T=dofile(ctx.base..'/timers.lua');local UE,valid=ctx.UE,ctx.valid;local P={}
 local function v(x,y,z)return{X=x,Y=y,Z=z}end
 local function trace(e,a,b,ignore)
  local hit={};local color={R=0,G=0,B=0,A=0}
  local ok=_G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,a,b,0,false,ignore,0,hit,true,color,color,0)
  return ok and hit or nil
 end
 local function asset(path)
  local a=UE.Object(path);if valid(a)then return a end
  local p,n=path:match('^(.*)%.([^%.]+)$')
  return UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(p),AssetName=UE.FindOrAddFName(n)})
 end
 function P:animate(e,now)
  self.lastAnimation='minecraft';UE.pearlNativeThrowUntil=nil
  if not ctx.config or ctx.config.ender_pearl_animation~='palworld'then return false end
  local ok,duration=pcall(function()
   local anim=e.player.Mesh:GetAnimInstance();if not valid(anim)then return end
   local montage=UE.pearlThrowMontage22;local current=anim:GetCurrentActiveMontage()
   if valid(current)and(not valid(montage)or current:GetAddress()~=montage:GetAddress())then return end
   if valid(montage)then return anim:Montage_Play(montage,1,0,0,false)end

   local sequence=asset('/Game/Pal/Animation/Character/Player/Female/Throw/AS_Player_Female_Throw.AS_Player_Female_Throw')
   assert(valid(sequence),'Native throw sequence unavailable')
   local count=0;sequence.Notifies:ForEach(function()count=count+1 end)
   assert(count==0,'Native throw sequence now has gameplay notifies')
   assert(UE.texRuntime,'Native throw cache unavailable')
   montage=anim:PlaySlotAnimationAsDynamicMontage(sequence,UE.FindOrAddFName('AimingUpperSlot'),.08,.12,1,1,-1,0)
   assert(valid(montage),'Native throw animation rejected')
   UE.texRuntime:retain(montage);UE.pearlThrowMontage22=montage
   return montage.SequenceLength
  end)
  if ok and type(duration)=='number'and duration>0 and duration<=3 then
   self.lastAnimation='palworld';UE.pearlNativeThrowUntil=now+duration
   ctx.log(string.format('MC_OWNER_PEARL_ANIMATION style=palworld duration=%.3f gameplay_notifies=0',duration))
   return true
  end
  if not ok and not self.animationWarning then self.animationWarning=true;ctx.log('MC_OWNER_PEARL_ANIMATION_FALLBACK '..tostring(duration))end
  return false
 end
 function P:pool(e)
  if valid(self.actor)then return end
  local tf={Rotation={X=0,Y=0,Z=0,W=1},Translation=e.player:K2_GetActorLocation(),Scale3D=v(1,1,1)}
  local g=UE.Object('/Script/Engine.Default__GameplayStatics')
  local a=g:BeginDeferredActorSpawnFromClass(e.world or e.player,UE.Object('/Script/Engine.Actor'),tf,1,nil)
  assert(valid(a));a=g:FinishSpawningActor(a,tf);self.actor=a
  a.Tags={UE.FindOrAddFName('PalCraftEnderPearl')};a:SetActorEnableCollision(false)
  local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf,false)
  assert(valid(c));self.mesh=c;c:SetMobility(2);c:SetCollisionEnabled(0);c:SetCastShadow(false)
  assert(c:SetStaticMesh(asset('/Engine/BasicShapes/Cube.Cube')))
  local mid=c:CreateDynamicMaterialInstance(0,asset('/Game/MinecraftSteve/Task27/M_MC27SkinOverlay.M_MC27SkinOverlay'),UE.FindOrAddFName('None'))
  assert(valid(mid));mid:SetTextureParameterValue(UE.FindOrAddFName('SkinTexture'),ctx.items:icon('MC_EnderPearl'))
  a:SetActorScale3D(v(.00001,.12,.12));a:SetActorHiddenInGame(true)
 end
 function P:throw(e,entry)
  if entry.id~='MC_EnderPearl'then return false end
  if not ctx.gameplayInput(e)or e.controller:IsRiding()or self.active or os.clock()<(self.nextThrow or 0)then return true end
  local n=ctx.items.native;local slot=entry.slot
  if not valid(slot)or n:id(slot)~='MC_EnderPearl'or slot:GetStackCount()<1 then return true end
  self:pool(e)
  local cm=e.controller.PlayerCameraManager;local r=cm:GetCameraRotation();local p=cm:GetCameraLocation()
  local yaw,pitch=math.rad(r.Yaw),math.rad(r.Pitch)
  local f=v(math.cos(pitch)*math.cos(yaw),math.cos(pitch)*math.sin(yaw),math.sin(pitch))
  if not(UE.creativeMode and UE.creativeMode:enabled())then n:dispose(e,slot,1)end
  local now=os.clock();self.p=v(p.X+f.X*24,p.Y+f.Y*24,p.Z+f.Z*24);self.velocity=v(f.X*3000,f.Y*3000,f.Z*3000)
  self.epoch=ctx.epoch();self.player=e.player:GetAddress();self.active=true;self.lastResult='flying';self.at=now;self.expires=now+6;self.nextThrow=now+.65
  local native=self:animate(e,now)
  UE.pearlThrowAt=now;if not native then UE.attack66={at=now,period=.3}end
  _G.MC_OUT_K('K2_SetActorLocation',self.actor,self.p,false,{},true);self.actor:SetActorHiddenInGame(false)
  self.actor:SetLifeSpan(7)
  ctx.log('MC_OWNER_PEARL_THROW count=1 native_capsule_teleport=true');return true
 end
 function P:finish(e,hit,reason)
  self.active=false;if valid(self.actor)then self.actor:SetActorHiddenInGame(true)end
  self.lastResult=reason or'miss'
  if reason then ctx.log('MC_OWNER_PEARL_END reason='..reason)end
  if not hit or e.player.CharacterParameterComponent:GetIndividualParameter():IsDead()then return end
  local cap=e.player.CapsuleComponent;local radius=cap:GetScaledCapsuleRadius();local half=cap:GetScaledCapsuleHalfHeight()
  local p,n=hit.ImpactPoint,hit.ImpactNormal
  local x,y=p.X+n.X*(radius+5),p.Y+n.Y*(radius+5)
  local floor=trace(e,v(x,y,p.Z+150),v(x,y,p.Z-350),{e.player,self.actor})
  if not floor or floor.ImpactNormal.Z<.65 then self.lastResult='no_safe_floor';ctx.log('MC_OWNER_PEARL_REJECT no_safe_floor');return end
  local q=v(x,y,floor.ImpactPoint.Z+half+3)
  if e.player:K2_TeleportTo(q,e.player:K2_GetActorRotation())then
   self.lastResult='teleported'
   e.player.CharacterMovement:StopMovementImmediately()
   ctx.log(string.format('MC_OWNER_PEARL_TELEPORT x=%.1f y=%.1f z=%.1f',q.X,q.Y,q.Z))
  else self.lastResult='native_encroachment';ctx.log('MC_OWNER_PEARL_REJECT native_encroachment')end
 end
 function P:tick(e)
  if not self.active then return end
  if not valid(self.actor)then self.active=false;return end
  if not e or self.epoch~=ctx.epoch()or e.player:GetAddress()~=self.player then self.active=false;return end
  local now=os.clock();if now>self.expires then self:finish(e,nil,'expired');return end
  if e.controller:IsRiding()then self:finish(e,nil,'riding');return end
  local dt=math.min(.1,math.max(0,now-self.at));self.at=now
  local p=self.p;local w=self.velocity;local q=v(p.X+w.X*dt,p.Y+w.Y*dt,p.Z+w.Z*dt-600*dt*dt);w.Z=w.Z-1200*dt
  local hit=trace(e,p,q,{e.player,self.actor})
  if hit then self:finish(e,hit);return end
  self.p=q;_G.MC_OUT_K('K2_SetActorLocation',self.actor,q,false,{},true)
  self.actor:K2_SetActorRotation(e.controller.PlayerCameraManager:GetCameraRotation(),false)
 end
 T.frame('owner22-ender-pearl',function()P:tick(ctx.environment())end)
 T.onEpoch('owner22-ender-pearl',function()P.actor=nil;P.mesh=nil;P.active=false;P.epoch=nil;P.player=nil;P.lastResult=nil;UE.pearlThrowAt=nil;UE.pearlNativeThrowUntil=nil end)
 return P
end
