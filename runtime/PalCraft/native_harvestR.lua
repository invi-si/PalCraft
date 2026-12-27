-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local R={};local UE,valid=ctx.UE,ctx.valid
 
 local tiers219={Wooden=1,Stone=2,Golden=3,Iron=4,Diamond=5,Netherite=6}
 local armor219={Leather=1,Golden=2,Chainmail=3,Iron=4,Diamond=5,Netherite=6}
 local weight219={Helmet=.28,Chestplate=.60,Leggings=.60,Boots=.12}
 
 local swords219={20,40,40,288,624,1600}
 local start220={18,25,29,40,48,55}
 local peak220={80,120,155,320,624,1450}
 
 local swordPeak221={140,360,900,3500,18000,36000}
 local tool220={20,30,30,60,75,120}
 local hoe220={80,100,0,120,140}
 local share220={Axe=.72,Pickaxe=.50,Shovel=.38,Hoe=.30}
 local function level219(player)
  local lv=player.CharacterParameterComponent:GetIndividualParameter():GetLevel()
  return math.min(1,math.max(0,(lv-1)/64))
 end
 function UE.armor219(id)
  if type(id)~='string'then return 0 end
  local material,part=id:match('^MC_(%u%l+)(%u%l+)$')
  return (weight219[part]or 0)*(armor219[material]or 0)
 end
 function UE.defense219(player,total)
  if total<=0 or UE.raid31 and UE.raid31.active then return 0 end
  return math.floor(total*(.25+1.75*level219(player))+.5)
 end
 function UE.power219(player,target,id,base)
  if base<=0 or UE.raid31 and UE.raid31.active then return base end
  local material,part=id:match('^MC_(%u%l+)(%u%l+)$')
  local tier=tiers219[material]
  if id=='MC_Bow'then tier=4;part='Bow' end
  if not tier or not (part=='Sword'or part=='Axe'or part=='Shovel'or part=='Hoe'or part=='Pickaxe'or part=='Bow')then return base end
  local cp=target.CharacterParameterComponent
  if not valid(cp)then return base end
  local t=level219(player)
  local ref,share=swords219[tier],1
  local lo,hi=start220[tier],peak220[tier]
  if part=='Bow'then ref,lo,hi=65,45,210
  elseif part~='Sword'then
   ref=part=='Hoe'and hoe220[tier]or part=='Axe'and tier==6 and 75 or tool220[tier]
   if not ref or ref<=0 then return base end
   share=share220[part]
   hi=math.min(hi,300+40*tier)
  end
  
  local curve=t*(.55+.45*t)
  local power=(lo+(hi-lo)*curve)*share
  if part=='Sword'then power=power+(swordPeak221[tier]-hi)*t^4 end
  local hp=math.max(0,cp:GetMaxHP().Value/1000)
  local extra=math.min(power*.10,hp*(.0005+.00025*tier)*(1+t)*share)
  return math.max(1,math.floor((power+extra)*base/ref+.5))
 end

 function UE.bow219(target,d,native)
  if UE.hit258 then pcall(UE.hit258,target,d,native)end
  if not valid(target)or d.NoDamage or not d.AttackStaticItemID or d.AttackStaticItemID:ToString()~='MC_Bow'then return end
  local a=d.Attacker
  if not valid(a)or not target:IsA(UE.Object('/Script/Pal.PalCharacter'))then return end
  local env=ctx.environment()
  if not env or not valid(env.player)or env.player:GetAddress()~=a:GetAddress()then return end
  if native then
   local old=d.BasePower
   if old>0 then
    local power=UE.power219(a,target,'MC_Bow',old)
    if d.NativeDamageValue>0 then d.NativeDamageValue=math.floor(d.NativeDamageValue*power/old+.5)end
    d.BasePower=power
   end
  else d.Power=UE.power219(a,target,'MC_Bow',d.Power)end
  return true
 end

 local T=dofile(ctx.base..'/timers.lua')

 T.hook('/Script/Pal.PalUtility:ProcessDamageAndPlayEffects',function(_,_,defender,value)
  UE.makeDepth219=(UE.makeDepth219 or 0)+1
  local pending=R.pendingArraysS
  local armor=UE.bossFAArmor
  local shield=UE.shield31

  local d=value:get()
  local ok,err=pcall(UE.bow219,defender:get(),d,false)
  if not ok and not R.warn219 then R.warn219=true;ctx.log('MC219_BOW '..tostring(err))end
  
  if armor then armor(defender:get(),d)end
  if shield then shield:damage(defender:get(),d,false)end
  if pending then
   if pending.foliage then d.HitFoliageIndex={pending.index}end
   if #pending.rates>0 then d.SpecialAttackRateInfos=pending.rates end
  end
  if R.probeS then R.probeS.make(d,defender:get())end
 end,function()UE.makeDepth219=math.max(0,(UE.makeDepth219 or 1)-1)end)
 local function diagnostics166()
  return R.probeS or (ctx.config and ctx.config.debug) or (UE.raid31 and UE.raid31.active)
 end
 local function counts(e)
  local n=ctx.items.native
  return 'Stone='..n:count(e,'Stone')..' Paldium='..n:count(e,'Pal_crystal_S')..' Wood='..n:count(e,'Wood')
 end
 local tiers={['MC_WoodenPickaxe']='Pickaxe_Tier_00',['MC_WoodenAxe']='Axe_Tier_00',['MC_StonePickaxe']='Pickaxe_Tier_01',['MC_StoneAxe']='Axe_Tier_01',['MC_IronPickaxe']='Pickaxe_Tier_02',['MC_IronAxe']='Axe_Tier_02',['MC_GoldenPickaxe']='Pickaxe_Tier_01',['MC_GoldenAxe']='Axe_Tier_01',['MC_DiamondPickaxe']='Pickaxe_Tier_03',['MC_DiamondAxe']='Axe_Tier_03',['MC_NetheritePickaxe']='Pickaxe_Tier_03',['MC_NetheriteAxe']='Axe_Tier_03'}
 function R:tier(id)return tiers[id]end
 function R:hit(e,id,owned,receipt)
  if self.suppressS then return false end
  if not ctx.gameplayInput(e)or e.controller:IsRiding()then return false end
  local diagnostics=diagnostics166()
  local raid=UE.raid31 and UE.raid31.active
  local shooter=e.player.ShooterComponent
  if not raid and not valid(shooter)then return false end
  local w=shooter:GetHasWeapon()
  local wid=valid(w)and w:GetItemId().StaticId:ToString()or'None'
  if not raid and owned and wid~=id then return false end
  local hit=ctx.trace(e,true);local comp=hit and hit.Component:Get()
  local actor=valid(comp)and comp:GetOwner()
  if diagnostics and receipt then ctx.log('MCR_LMB_ROUTE selected='..tostring(id)..' native_weapon='..wid..' native_disabled='..tostring(owned)..' component='..(valid(comp)and comp:GetFullName()or'miss')..' actor='..(valid(actor)and actor:GetFullName()or'none')..' instance='..tostring(hit and hit.Item)..' mc_block_handler=target_only')end
  if not valid(comp)or not valid(actor)then return false end
  local foliage=comp:IsA(UE.Object('/Script/Pal.PalFoliageISMComponent'))
  local model
  if actor:IsA(UE.Object('/Script/Pal.PalMapObject'))then
   local m=actor:GetModel();local concrete=valid(m)and m:GetConcreteModel(false)
   if valid(concrete)and concrete:IsA(UE.Object('/Script/Pal.PalMapObjectItemDropOnDamagModel'))then model=m end
  end
  if not foliage and not model then return false end

  if not owned and id~=nil and id~=''and wid~='None'then return false end
  local p,h=e.player:K2_GetActorLocation(),hit.ImpactPoint
  if(p.X-h.X)^2+(p.Y-h.Y)^2+(p.Z-h.Z)^2>350^2 or(foliage and(type(hit.Item)~='number'or hit.Item<0))then return false end
  local now=os.clock();if now<(self.nextHit or 0)then return true end
  self.nextHit=now+.6
  local tier=self:tier(id);local power=valid(w)and w:GetWeaponDamage()or 10
  if not owned then power=10 end

  local rates={};local rateText=diagnostics and{}
  if valid(w)then w.SpecialAttackRateInfos:ForEach(function(_,v)
   local r=v:get();rates[#rates+1]={Type=r.Type,Rate=r.Rate};if diagnostics then rateText[#rateText+1]=tostring(r.Type)..':'..r.Rate end
  end)end
  local nativeData=tier and ctx.items:data(tier)
  if valid(nativeData)then power=nativeData.AttackValue end

  local info={Attacker=e.player,Defender=actor,HitComponent=comp,Power=power,Category=0,Element=0,AttackType=1,WeaponType=valid(w)and w.WeaponType or 7,
   HitLocation={X=h.X,Y=h.Y,Z=h.Z},HitInfo={bBlockingHit=true,Item=hit.Item,ImpactPoint={X=h.X,Y=h.Y,Z=h.Z},Location={X=h.X,Y=h.Y,Z=h.Z}},
   IsLeanBack=false,IsBlow=false,BlowVelocity={X=0,Y=0,Z=0},SneakAttackRate=1,DamageRatePerCollision=1,PvPBuildingDamageRate=1,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=1,WeaponDamageRatePvP=1,
   AttackStaticItemID=UE.FindOrAddFName(tier or wid),bAttackableToFriend=false}
  local hp=diagnostics and(valid(model)and model:GetHP().CurrentValue or'foliage')
  if diagnostics then ctx.log('MCR_NATIVE_RESOURCE_HIT before '..counts(e)..' item='..tostring(id)..' tier='..tostring(tier or'fist')..' power='..power..' special='..table.concat(rateText,',')..' instance='..tostring(hit.Item)..' hp='..tostring(hp)) end
  self.pendingArraysS={foliage=foliage,index=hit.Item,rates=rates}
  local ok,err=pcall(function()UE.Object('/Script/Pal.Default__PalUtility'):ProcessDamageAndPlayEffects(e.player,actor,info)end)
  self.pendingArraysS=nil;if not ok then error(err)end
  if diagnostics then ctx.log('MCR_NATIVE_RESOURCE_DAMAGE hp_before='..tostring(hp)..' hp_after='..tostring(valid(model)and model:GetHP().CurrentValue or'destroyed')) end
  self.pendingReceipt=diagnostics and true or nil
  return true
 end
 function R:press(e,id,owned)
  local handled=self:hit(e,id,owned,true)
  if not handled then return false end
  if self.handle then T.cancel(self.handle)end
  local epoch=T.epoch
  local ticket={};self.ticket166=ticket
  local owner=e.identity
  self.handle=T.loop(100,function()
   if self.ticket166~=ticket then return true end
   if epoch~=T.epoch then self.handle=nil;return true end
   local current=ctx.environment()
   if not current or(owner and current.identity~=owner and not(UE.raid31 and UE.raid31.active))then
    self.handle=nil;self.pendingReceipt=nil;return true
   end
   if self.pendingReceipt then self.pendingReceipt=nil;ctx.log('MCR_NATIVE_RESOURCE_COUNTS '..counts(current))end
   if not current.controller:IsInputKeyDown({KeyName=UE.FindOrAddFName('LeftMouseButton')})or ctx.items:hotbar(current,ctx.phaseA.selected).id~=id then self.handle=nil;return true end
   if not self:hit(current,id,owned,false)then self.handle=nil;return true end
   return false
  end,'native-resource-R')
  return true
 end
 T.hook('/Script/Pal.PalFoliageISMComponentBase:OnReceiveDamageInClient',function(_,value)
  if not diagnostics166()then return end
  local d=value:get();ctx.log('MCR_NATIVE_NODE_DAMAGE value='..d.NativeDamageValue..' base='..d.BasePower..' item='..d.AttackStaticItemID:ToString())
 end)
 T.onEpoch('native-resource-R',function()R.nextHit=nil;R.handle=nil;R.ticket166=nil;R.pendingReceipt=nil;R.pendingArraysS=nil end)

 return R
end
