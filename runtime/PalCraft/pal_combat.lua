-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,mobs)
 local UE,V=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local C={targets={},byAddress={},mobByAddress={},contacts={},skills={},nextSearch=0,searches=0}
 local function copy(p)return{X=p.X,Y=p.Y,Z=p.Z}end
 local function dist(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2)end
 local function live(e)return e and e.epoch==ctx.epoch()and mobs:guard(e)and V(e.world)end
 local function unwrap(v)if type(v)~='userdata'then return v end;local ok,r=pcall(function()return v:get()end);return ok and r or v end
 local function each(a,f)
  if type(a)=='table'then for _,v in ipairs(a)do f(unwrap(v))end else a:ForEach(function(_,v)f(v:get())end)end
 end
 function C:releaseMove()
  if self.controlled and V(self.controller)then self.controller:WaitForSeconds(0);self.controller:StopMovement()end
  self.controlled=false;self.controller=nil;self.best=nil;self.targetSerial=nil
 end
 function C:reset()
  
  self.pal=nil;self.address=nil;self.position=nil;self.feet=nil;self.speciesP=nil;self.refreshAt=nil
  self.targets={};self.byAddress={};self.mobByAddress={};self.contacts={};self.skills={};self.nextSearch=0;self.nextScan=0
  self.best=nil;self.targetSerial=nil;self.controlled=false;self.controller=nil;self.nextAttack=0;self.identity=nil
 end
 function C:admit(a,e)
  if not V(a)or not a:IsA(UE.Object('/Script/Pal.PalCharacter'))or a:GetAddress()==e.playerAddress or not a:GetActiveActorFlag()then return end
  local w=a:GetWorld();local cp=a.CharacterParameterComponent;local cap=a.CapsuleComponent
  if not V(w)or w:GetAddress()~=e.world:GetAddress()or not V(cp)or not V(cap)or cp:IsDead()or cp:GetHP().Value<=0 or cp:IsInactiveOtomo()then return end
  local p=copy(a:K2_GetActorLocation());local feet=copy(p);feet.Z=feet.Z-cap:GetScaledCapsuleHalfHeight()
  local row={actor=a,address=a:GetAddress(),position=p,feet=feet,radius=cap:GetScaledCapsuleRadius(),height=cap:GetScaledCapsuleHalfHeight()*2,parameter=cp}
  self.targets[#self.targets+1]=row;self.byAddress[row.address]=row;return row
 end
 function C:refresh(e)
  if not live(e)then self:reset();self.playerPosition=nil;return false end
  local now=os.clock();if self.refreshAt and now<self.refreshAt then return true end;self.refreshAt=now+.075;self.epoch=ctx.epoch()
  self.playerPosition=copy(e.player:K2_GetActorLocation());self.playerFeet=copy(self.playerPosition)
  self.playerFeet.Z=self.playerFeet.Z-e.player.CapsuleComponent:GetScaledCapsuleHalfHeight()
  local holder=e.controller.BP_OtomoPalHolderComponent;local summoned=V(holder)and holder:TryGetSpawnedOtomo()or nil
  local address=V(summoned)and summoned:GetAddress()or nil
  if self.address~=address then self:releaseMove();self.skills={};self.nextAttack=0 end
  self.pal=nil;self.address=nil;self.position=nil;self.feet=nil;self.targets={};self.byAddress={}
  if ctx.config.pal_combat==false then return true end
  local row=self:admit(summoned,e)
  if row and not e.controller:IsRiding()then
   self.pal=summoned;self.address=row.address;self.position=row.position;self.feet=row.feet
   self.speciesP=row.parameter:GetIndividualParameter():GetCharacterID():ToString();self.identity=tostring(self.epoch)..':'..row.address
  end
  
  if now>=(self.nextScan or 0)then
   self.nextScan=now+.5;self.nearby={};local out={}
   _G.MC_OUT_K('SphereOverlapActors',UE.GetKismetSystemLibrary(),e.player,self.playerPosition,3200,{2},UE.Object('/Script/Pal.PalCharacter'),{e.player},out)
   local owner=e.controller:GetPalPlayerState().PlayerUId
   for _,v in ipairs(out)do local a=unwrap(v)
    if V(a)and V(a.CharacterParameterComponent)then
     local ip=a.CharacterParameterComponent:GetIndividualParameter();local g=V(ip)and ip.SaveParameter.OwnerPlayerUId
     if g and g.A==owner.A and g.B==owner.B and g.C==owner.C and g.D==owner.D and #self.nearby<8 then self.nearby[#self.nearby+1]=a end
    end
   end
  end
  for _,a in ipairs(self.nearby or{})do if V(a)and not self.byAddress[a:GetAddress()]then self:admit(a,e)end end
  return true
 end
 function C:target(s,e)
  if not self:refresh(e)then return end
  local a,p,feet,kind=e.player,self.playerPosition,self.playerFeet,'player';local nearest=dist(s.p,feet)
  for _,r in ipairs(self.targets)do local d=dist(s.p,r.feet)
   if d<nearest and d<=3200 and math.abs(s.p.Z-r.feet.Z)<400 then a,p,feet,kind,nearest=r.actor,r.position,r.feet,'pal',d end
  end
  local address=a:GetAddress()
  if s.targetAddress~=address then s.targetAddress=address;s.targetKind=kind;mobs:event('retarget',s,{target=kind,address=address,distance=nearest})end
  return a,p,feet,kind
 end
 function C:damage(a,s,e,fraction)
  if not live(e)or not V(a)then return false end
  local row=self.byAddress[a:GetAddress()];if not row then return false end
  local cp=row.parameter;local before=cp:GetHP().Value;if before<=0 then return false end
  local amount=math.max(1,math.floor(cp:GetMaxHP().Value/1000*fraction+.5));if not UE.damage118.apply(a.DamageReactionComponent,amount) then return false end
  mobs:event('pal_damage',s,{pal=row.address,hp_before=before,hp_after=cp:GetHP().Value,damage=amount,nativePath='PalDamageReactionComponent:SlipDamage'})
  return cp:GetHP().Value<before
 end
 function C:status()return{pal=self.address or false,identity=self.identity,epoch=self.epoch,target=self.targetSerial,controlled=self.controlled,searches=self.searches,targets=#self.targets,queued=#self.contacts,skills=self.skills}end
 T.onEpoch('pal-combat',function()C:reset();C.epoch=nil;C.nearby=nil;C.playerPosition=nil end)
 return C
end
