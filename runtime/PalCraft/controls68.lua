-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local C={};local harvest=dofile(ctx.base..'/native_harvestR.lua')(ctx);local H=dofile(ctx.base..'/hand_motion66.lua')
 function C:bowVisual23(weapon,selected,riding)
  local r=self.nativeBow23
  local own=selected=='MC_Bow'and not riding and ctx.valid(weapon)and weapon:GetItemId().StaticId:ToString()=='MC_Bow'
  local same=r and ctx.valid(r.actor)and r.actor:GetFullName()==r.name and r.actor:GetAddress()==r.address
  if r and(not own or not same or weapon:GetAddress()~=r.address)then
   if same then r.actor:SetActorHiddenInGame(r.hidden)end;self.nativeBow23=nil
  end
  if not own then return end
  if not self.nativeBow23 then self.nativeBow23={actor=weapon,name=weapon:GetFullName(),address=weapon:GetAddress(),hidden=weapon.bHidden};ctx.log('MC_OWNER23_NATIVE_BOW_HIDDEN native_shooting=true')end

  if not weapon.bHidden then weapon:SetActorHiddenInGame(true)end
 end
 
 local heldTypes141={BP_RightHandChildArrow_C=true,BP_RightHandChildArrow_Reinforced_C=true,BP_RightHandChildArrow_SF_C=true}
 local function sameProp141(r)
  return ctx.valid(r.actor)and r.actor:GetAddress()==r.address and r.actor:GetFullName()==r.name
 end
 local function restore141(r)
  if sameProp141(r)and r.actor.bHidden~=r.hidden then r.actor:SetActorHiddenInGame(r.hidden)end
 end
 function C:bowArrows36(e,weapon,selected,riding)
  local own=selected=='MC_Bow'and not riding and ctx.valid(weapon)and weapon:GetItemId().StaticId:ToString()=='MC_Bow'
  if not own and not self.arrowWeapon36 then return end
  local token=own and weapon:GetFullName()or nil
  if self.arrowWeapon36~=token or (own and self.arrowAddress141~=weapon:GetAddress())then
   if self.arrowProps36 then for _,r in pairs(self.arrowProps36)do pcall(restore141,r)end end
   self.arrowProps36=own and{}or nil;self.arrowWeapon36=token;self.arrowScan36=nil
   self.arrowAddress141=own and weapon:GetAddress()or nil
   self.arrowFailed36=nil;self.arrowDrawing141=nil;self.arrowBurst141=nil
  end
  if not own then return end
  local now=os.clock()
  if self.arrowFailed36 and now<self.arrowFailed36 then return end
  local ok,err=pcall(function()
   local drawing=not not self.bowHeldZ1
   if self.arrowDrawing141~=drawing then
    self.arrowDrawing141=drawing;self.arrowBurst141=drawing and now+.18 or nil;self.arrowScan36=nil
   end
   local raid=ctx.UE.raid31 and ctx.UE.raid31.active
   if (drawing and raid)or not self.arrowScan36 or now>=self.arrowScan36 then
    local children={};e.player.RootComponent:GetChildrenComponents(true,children)
    local seen,types={},{}
    local playerAddress,weaponAddress=e.player:GetAddress(),weapon:GetAddress()
    for _,v in ipairs(children)do
     local unwrapped,c=pcall(function()return v:get()end);c=unwrapped and c or v
     if ctx.valid(c)then
      local a=c:GetOwner()
      if ctx.valid(a)then
       local address=a:GetAddress()
       if address~=playerAddress and address~=weaponAddress and not seen[address]then
        local kind=types[address]
        if kind==nil then kind=a:GetClass():GetFName():ToString();types[address]=kind end
        if heldTypes141[kind]then
         local parent=c:GetAttachParent()
         for _=1,16 do
          if not ctx.valid(parent)then break end
          local host=parent:GetOwner()
          if ctx.valid(host)then
           local h=host:GetAddress()
           if h==playerAddress or h==weaponAddress then
            seen[address]=true
            local old=self.arrowProps36[address]
            if not old or not sameProp141(old)then
             self.arrowProps36[address]={actor=a,address=address,name=a:GetFullName(),hidden=a.bHidden}
             if ctx.config.debug then ctx.log('MC36_HELD_ARROW_HIDDEN class='..kind..' projectile_unchanged=true')end
            end
            break
           end
           if h~=address then break end
          end
          parent=parent:GetAttachParent()
         end
        end
       end
      end
     end
    end
    for address,r in pairs(self.arrowProps36)do
     if not seen[address]then pcall(restore141,r);self.arrowProps36[address]=nil end
    end
    local waiting=drawing and not next(seen)
    local burst=waiting and self.arrowBurst141 and now<self.arrowBurst141
    self.arrowScan36=now+(burst and 0 or waiting and .05 or drawing and .12 or .25)
   end
   for address,r in pairs(self.arrowProps36)do
    if sameProp141(r)then
     if not r.actor.bHidden then r.actor:SetActorHiddenInGame(true)end
    else self.arrowProps36[address]=nil;self.arrowScan36=nil end
   end
  end)
  if ok then self.arrowFailed36=nil
  else
   if not self.arrowFailed36 then ctx.log('MC36_HELD_ARROW_MASK_REJECT '..tostring(err))end
   self.arrowFailed36=now+.5;self.arrowScan36=nil
  end
 end
 function C:owns(id)return type(id)=='string'and id:sub(1,3)=='MC_'and(id:find('Sword',1,true)or id:find('Axe',1,true)or id:find('Pickaxe',1,true)or id:find('Shovel',1,true)or id:find('Hoe',1,true))~=nil end
 function C:compatible140(shooter,id)
  if ctx.UE.raid31 and ctx.UE.raid31.active then return true end
  local held=shooter:GetHasWeapon()
  return ctx.valid(held)and held:GetItemId().StaticId:ToString()==id
 end
 function C:sync(env)
  local id=ctx.items:hotbar(env,ctx.phaseA.selected).id;local own=self:owns(id)and not env.controller:IsRiding()
  local shooter=env.player.ShooterComponent
  if not ctx.valid(shooter)then return end
  local addr=shooter:GetAddress()
  if own then own=self:compatible140(shooter,id)end
  if self.address==addr and self.own==own then return end

  shooter:SetDisableShootFlag(ctx.UE.FindOrAddFName('MinecraftMelee68'),own)
  if own then shooter:ReleaseTrigger()end
  self.address=addr;self.own=own;ctx.log('MC68_ATTACK_OWNER own='..tostring(own)..' item='..tostring(id)..' movement_untouched=true')
 end
 function C:hit(env,pressedAt,swing)
  if ctx.UE.shield31 and ctx.UE.shield31.player.raised then return true end
  local id=ctx.items:hotbar(env,ctx.phaseA.selected).id
  if env.controller:IsRiding()then return true end
  if self:owns(id)and not (ctx.UE.raid31 and ctx.UE.raid31.active) then
   local shooter=env.player.ShooterComponent
   if not ctx.valid(shooter)then return true end
   if not self:compatible140(shooter,id)then
    if self.own then self:sync(env)end
    return true
   end
   if self.address~=shooter:GetAddress()or not self.own then
    
    self:sync(env);return true
   end
  end
  local owns=self:owns(id)
  local now135=os.clock()
  self.wait135=pressedAt and now135-pressedAt or 0
  if owns and self.wait135>.2 then return true end
  
  if not owns and id and id~='' and id:sub(1,3)~='MC_' and ctx.valid(env.player.ShooterComponent:GetHasWeapon())then return nil end
  if not (owns and swing and id:find('Sword',1,true))then
   local resource=harvest:press(env,id,owns);if resource then return true end
  end
  if not self:owns(id)then return nil end
  if not ctx.gameplayInput(env)then return true end
  local now=os.clock();if now<(self.nextHit or 0)then return true end
  ctx.UE.accepted135={at=now,epoch=env.epoch};self.nextHit=now+H.cooldown(id);ctx.UE.attack66={at=now,period=H.cooldown(id)}
  if ctx.UE.raid31 and type(ctx.UE.raid31.hitClone)=='function'and ctx.UE.raid31:hitClone(env,now)then return true end
  if self.mobs:hit(env,pressedAt,swing)then return true end

  local camera=env.controller.PlayerCameraManager;local start=camera:GetCameraLocation();local rot=camera:GetCameraRotation()
  local pitch,yaw=math.rad(rot.Pitch),math.rad(rot.Yaw);local finish={X=start.X+900*math.cos(pitch)*math.cos(yaw),Y=start.Y+900*math.cos(pitch)*math.sin(yaw),Z=start.Z+900*math.sin(pitch)}
  local hit={};local color={R=0,G=0,B=0,A=0};local system=ctx.UE.GetKismetSystemLibrary()
  self.trace73={result='miss',start={X=start.X,Y=start.Y,Z=start.Z},finish=finish}
  if not _G.MC_OUT_K('SphereTraceSingleForObjects',system,env.player,start,finish,28,{2},false,{env.player},0,hit,true,color,color,0)then return false end
  local comp=hit.Component:Get();local target=ctx.valid(comp)and comp:GetOwner()
  self.trace73.result='object';self.trace73.target=ctx.valid(target)and target:GetFullName()or'none'
  if not ctx.valid(target)or target==env.player or not target:IsA(ctx.UE.Object('/Script/Pal.PalCharacter'))then return false end
  local p=env.player:K2_GetActorLocation();local h=hit.ImpactPoint
  self.trace73.result='range';self.trace73.point={X=h.X,Y=h.Y,Z=h.Z};self.trace73.distance=math.sqrt((p.X-h.X)^2+(p.Y-h.Y)^2+(p.Z-h.Z)^2)
  if(p.X-h.X)^2+(p.Y-h.Y)^2+(p.Z-h.Z)^2>350^2 then return false end
  local obstruction={};local eye={X=p.X,Y=p.Y,Z=p.Z+40}
  self.trace73.result='occlusion'
  if _G.MC_OUT_K('LineTraceSingle',system,env.player,eye,h,0,false,{env.player,target},0,obstruction,true,color,color,0)then return false end
  local weapon=env.player.ShooterComponent:GetHasWeapon();if not ctx.valid(weapon)then return false end

  local multiplier=ctx.config and ctx.config.mc_melee_damage_multiplier or 1
  local power=math.floor(weapon:GetWeaponDamage()*(id:find('Sword',1,true)and .8 or 1)*multiplier)
  if owns and ctx.UE.power219 then power=ctx.UE.power219(env.player,target,id,power)end
  if id=='MC_CreativeSword'then power=math.max(1,math.min(10000,power))end
  local info={Attacker=env.player,Defender=target,HitComponent=comp,Power=power,Category=0,Element=0,AttackType=1,WeaponType=weapon.WeaponType,
   HitLocation={X=h.X,Y=h.Y,Z=h.Z},HitInfo={bBlockingHit=true,ImpactPoint={X=h.X,Y=h.Y,Z=h.Z},Location={X=h.X,Y=h.Y,Z=h.Z}},IsLeanBack=true,IsBlow=false,BlowVelocity={X=0,Y=0,Z=0},SneakAttackRate=1,DamageRatePerCollision=2/3,
   PvPBuildingDamageRate=1,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=1,WeaponDamageRatePvP=1,AttackStaticItemID=ctx.UE.FindOrAddFName(id),bAttackableToFriend=false}
  self.trace73.result='damage'
  local parameter=target.CharacterParameterComponent
  if not ctx.valid(parameter)or parameter:IsDead()then return false end
  local before=parameter:GetHP().Value

  ctx.UE.Object('/Script/Pal.Default__PalUtility'):ProcessDamageAndPlayEffects(env.player,target,info)
  self:creativeFinish43(id,target,before)
  local after=ctx.valid(target.CharacterParameterComponent)and target.CharacterParameterComponent:GetHP().Value or 0
  if ctx.UE.effects66 then ctx.UE.effects66:emit(env,env.player.CharacterMovement:IsFalling()and'crit'or'hit',h)end
  self.hits73=self.hits73 or{};self.hits73[#self.hits73+1]={target=target:GetFullName(),item=id,before=before,after=after,power=info.Power};if #self.hits73>32 then table.remove(self.hits73,1)end
  ctx.log('MC68_NATIVE_HIT wait_ms='..math.floor(self.wait135*1000)..' item='..id..' before='..before..' after='..after..' power='..info.Power)
  return true
 end
 function C:creativeFinish43(id,target,before)
  if id~='MC_CreativeSword'or not ctx.valid(target)then return end
  local cp,reaction=target.CharacterParameterComponent,target.DamageReactionComponent
  if not ctx.valid(cp)or not ctx.valid(reaction)or cp:IsDead()then return end
  local hp=cp:GetHP().Value

  if type(hp)~='number'or hp~=hp or hp<=0 or hp>=before or hp==math.huge then return end
  for _=1,8 do
   if not ctx.valid(cp)or cp:IsDead()then break end
   local current=cp:GetHP().Value
   if type(current)~='number'or current~=current or current<=0 or current==math.huge then break end
   local amount=current>=2147483647 and 2147483647 or math.floor(current)+1
   if not ctx.UE.damage118.apply(reaction,amount) then return end
   if not ctx.valid(cp)or cp:IsDead()or cp:GetHP().Value>=current then break end
  end
  ctx.log('MC43_CREATIVE_SWORD_FINISH native_health=true dead='..tostring(not ctx.valid(cp) or cp:IsDead()))
 end
 
 function C:reset()self.address=nil;self.own=nil;self.nextHit=nil;self.uiShooterOA=nil;self.uiBlockedOA=nil end
 local T=dofile(ctx.base..'/timers.lua')
 T.onEpoch('controls68',function()C:reset();C.bowHeldZ1=nil;C.bowDrawAt22=nil;C.nativeBow23=nil;C.arrowProps36=nil;C.arrowWeapon36=nil;C.arrowScan36=nil;C.arrowFailed36=nil end)

 T.frame('bow-input-Z1',function()
  local e=ctx.environment();if not e then C.bowHeldZ1=nil;C.bowDrawAt22=nil;return end
  local shooter=e.player.ShooterComponent
  if not ctx.valid(shooter)then C.bowHeldZ1=nil;C.bowDrawAt22=nil;return end

  local uiBlocked=not ctx.gameplayInput(e);local address=shooter:GetAddress()
  if C.uiShooterOA~=address or C.uiBlockedOA~=uiBlocked then
   shooter:SetDisableShootFlag(ctx.UE.FindOrAddFName('MinecraftModalOA'),uiBlocked)
   if uiBlocked then shooter:ReleaseTrigger();C.bowHeldZ1=nil;C.bowDrawAt22=nil end
   C.uiShooterOA=address;C.uiBlockedOA=uiBlocked
  end
  local selected=ctx.items:hotbar(e,ctx.phaseA.selected).id
  local weapon=shooter:GetHasWeapon()
  local riding=e.controller:IsRiding()
  if not(ctx.UE.raid31 and ctx.UE.raid31.active)then
   local melee=C:owns(selected)and not riding and ctx.valid(weapon)and weapon:GetItemId().StaticId:ToString()==selected
   if (not not C.own)~=(not not melee)or (C.own and C.address~=address)then C:sync(e)end
  end
  C:bowVisual23(weapon,selected,riding)
  local available=selected=='MC_Bow'and ctx.valid(weapon)and weapon:GetItemId().StaticId:ToString()=='MC_Bow'and not riding and not uiBlocked

  local now=os.clock()
  if available and now>=(C.ammoCheckVA or 0)then
   C.ammoCheckVA=now+.25
   local n=ctx.items.native;local slot=n:find(e,'MC_Arrow')
   if slot then
    local count=slot:GetStackCount();local before=n:count(e,'Arrow')
    n:dispose(e,slot,count)
    local ok,err=pcall(n.add,n,e,'Arrow',count)
    if not ok then
     local added=n:count(e,'Arrow')-before
     if added==0 then n:add(e,'MC_Arrow',count)end
     C.ammoCheckVA=now+30;ctx.log('MCVA_AMMO_CONVERSION_REJECT '..tostring(err))
    else ctx.log('MCVA_AMMO_CONVERT MC_Arrow='..count..' Arrow_before='..before..' Arrow_after='..n:count(e,'Arrow'))end
   end
   if weapon:GetRemainBulletCount()==0 and weapon:GetInventoryBulletCount()>0 and not shooter:IsReloading()and shooter:CanReload()then shooter:ReloadWeapon()end
  end
  C.bowKeysZ1=C.bowKeysZ1 or{{KeyName=ctx.UE.FindOrAddFName('LeftMouseButton')},{KeyName=ctx.UE.FindOrAddFName('RightMouseButton')}}
  local down=available and(e.controller:IsInputKeyDown(C.bowKeysZ1[1])or e.controller:IsInputKeyDown(C.bowKeysZ1[2]))
  if down and not C.bowHeldZ1 and shooter:CanShoot()then
   shooter:PullTrigger();C.bowHeldZ1=true;C.bowDrawAt22=now;ctx.log('MCZ1_BOW_DRAW native_trigger=true')
  elseif not down and C.bowHeldZ1 then
   local cancel=not available;local tag=ctx.UE.FindOrAddFName('MinecraftBowZ1Cancel')
   if cancel then shooter:SetDisableShootFlag(tag,true)end
   shooter:ReleaseTrigger()
   if cancel then shooter:SetDisableShootFlag(tag,false)end
   C.bowHeldZ1=nil;C.bowDrawAt22=nil;ctx.log(cancel and'MCZ1_BOW_CANCEL ui_or_selection=true'or'MCZ1_BOW_RELEASE native_projectile=true')
  end

  C:bowArrows36(e,weapon,selected,riding)
 end)
 return C
end
