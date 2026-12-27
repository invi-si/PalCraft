-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B)
 local UE,V,N=ctx.UE,ctx.valid,B.native
 local R=dofile(ctx.base..'/shield31_rules.lua');local T=dofile(ctx.base..'/timers.lua')
 local S={player={},actors={},pending={}};local key={KeyName=UE.FindOrAddFName('RightMouseButton')}
 local function guid(g)return string.format('%08X%08X%08X%08X',g.A&0xffffffff,g.B&0xffffffff,g.C&0xffffffff,g.D&0xffffffff)end
 function S:equipment(e)
  local slot=N:container(e,4):Get(4);if N:id(slot)~='MC_Shield'then return end
  local out={};if not _G.MC_OUT_K('TryGetDynamicItemData',slot,out)or not V(out.OutDynamicItemData)then return end
  local data=out.OutDynamicItemData;local id=slot:GetItemId().DynamicId
  return data,guid(id.CreatedWorldId)..':'..guid(id.LocalIdInCreatedWorld)
 end
 function S:allowed(id)
  if not id or id==''or id=='empty'then return true end
  return id:find('Sword',1,true)~=nil or id:find('Pickaxe',1,true)~=nil or id:find('Axe',1,true)~=nil or id:find('Shovel',1,true)~=nil or id:find('Hoe',1,true)~=nil
 end
 function S:tick(e)
  local data,uid=self:equipment(e);self.data=data;self.uid=uid
  local selected=B:hotbar(e,ctx.phaseA.selected).id
  local ready=e.status=='alive'and not e.controller:IsRiding()and ctx.gameplayInput(e)and self:allowed(selected)
  local state=self.player;state.actor=e.player;state.position=e.player:K2_GetActorLocation();state.yaw=e.controller:GetControlRotation().Yaw
  state.durability=data and data:GetDurability()or 0
  local pending=self.pending;self.pending={}
  for _,event in ipairs(pending)do
   if event.player and data and uid==event.uid then data:SetDurabilityInternal(math.max(0,data:GetDurability()-event.wear));B.dirty=true;ctx.phaseA.inventoryDirty=true end
   local boss=not event.player and self.actors[event.address];if boss then boss.durability=math.max(0,(boss.durability or 0)-event.wear);boss.lastBlockAt=os.clock()end
   local sound=ctx.phaseC and ctx.phaseC();if sound then sound:play(event.axe and'item.shield.break'or'item.shield.block',event.position,.7,e)end
   ctx.log('MC31_SHIELD_BLOCK target='..(event.player and'player'or'???')..' wear='..event.wear..' axe='..tostring(event.axe))
  end
  state.queuedWear=0;state.durability=data and data:GetDurability()or 0
  for _,boss in pairs(self.actors)do boss.queuedWear=0 end
  R.step(state,{uid=uid,held=e.controller:IsInputKeyDown(key),ready=ready and uid~=nil,durability=state.durability},os.clock())
 end
 function S:target(actor)
  if not V(actor)then return end
  if V(self.player.actor)and actor:GetAddress()==self.player.actor:GetAddress()then return self.player,true end
  return self.actors[actor:GetAddress()],false
 end
 function S:intercept(actor,source,power,axe,bypass)
  local state,player=self:target(actor);if not state then return false end
  local remaining=(state.durability or 0)-(state.queuedWear or 0);if remaining<=0 then return false end
  local hit={position=state.position,yaw=state.yaw,source=source,power=power,axe=axe,bypass=bypass}
  local blocked,wear=R.hit(state,hit,os.clock());if not blocked then return false end
  state.queuedWear=(state.queuedWear or 0)+wear
  if state.queuedWear>=state.durability then state.blocking=false;state.raised=false;state.since=nil end
  self.pending[#self.pending+1]={player=player,address=actor:GetAddress(),uid=player and self.uid or state.uid,wear=wear,axe=axe,position=state.position}
  return true
 end
 function S:damage(target,info,native)
  local raid=UE.raid31;local members=raid and raid.members
  if raid and raid.protected and raid:protected(target)then info.NoDamage=true;info.IsLeanBack=false;return true end
  local defender=members and V(target)and members[target:GetAddress()]
  if defender and defender.name==target:GetFullName()then
   local attacker=info.Attacker
   local member=V(attacker)and members[attacker:GetAddress()]
   if member and member.name==attacker:GetFullName()then info.NoDamage=true;info.IsLeanBack=false;return true end
  end
  local state=self:target(target);if not state or not state.blocking then return false end
  if info.NoDamage then return false end
  local attacker=info.Attacker;if not V(attacker)then return false end
  local id=info.AttackStaticItemID:ToString()
  if self:intercept(target,attacker:K2_GetActorLocation(),native and info.BasePower or info.Power,id:find('Axe',1,true)~=nil,info.IgnoreShield)then
   info.NoDamage=true;info.IsLeanBack=false;return true
  end
  return false
 end
 function S:projectile(target,bullet)
  if not V(bullet)then return false end
  if UE.raid31 and UE.raid31.protected and UE.raid31:protected(target)then return true end
  return self:intercept(target,bullet:K2_GetActorLocation(),50,false,false)
 end
 function S:reset()self.player={};self.actors={};self.pending={};self.data=nil;self.uid=nil end
 T.frame('shield31-input',function()
  if ctx.quiesced()or ctx.busy()then return end
  local e=ctx.environment();if e then S:tick(e)end
 end)
 T.onEpoch('shield31',function()S:reset()end)
 return S
end
