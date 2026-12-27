-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,Z)
 local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local F={events={},calibration={}};local levels={MC_Wither=35,MC_Warden=40,MC_EnderDragon=50}
 local damage={DIVE=40,FIREBALL=6,SKULL=8,BLUE_SKULL=12,SLAM=30,SONIC=10,CHARGE=10,BREATH=6,PERCH_BREATH=6,WING=5,WITHER_DOT=1}
 function F:event(kind,s,d)
  d=d or{};d.kind=kind;d.species=s.species;d.host=s.address;d.at=os.clock()
  self.events[#self.events+1]=d;if #self.events>160 then table.remove(self.events,1)end
  ctx.log('MCFA_BOSS_'..kind..' species='..s.species..(kind=='RIDE_ABILITY' and (' slot='..tostring(d.slot)..' key='..tostring(d.key))or '')..(d.actual and (' delta='..d.actual..' target='..d.target229)or ''))
 end

local function eligible274(s,e,target)
 if not s.owned108 or s.peace267 or s.recall108 or (UE.raid31 and UE.raid31.active) or
  not valid(s.host) or not valid(target) or not valid(e.player) or not valid(e.controller) or
  target:GetAddress()==e.player:GetAddress() or target:IsA(UE.Object('/Script/Pal.PalPlayerCharacter')) or
  not Z.identity186.canHit197(s,e,target,valid)then return false end
 local holder=e.controller.BP_OtomoPalHolderComponent
 local a=valid(holder)and holder:TryGetSpawnedOtomo()
 return (valid(a)and a:GetAddress()==s.host:GetAddress())or Z.identity186.riding186(s,e,UE,valid)
end
local function combat274(ai)
 local ac=ai:GetAIActionComponent()
 if not valid(ac)then return end
 local a=ac:GetCurrentTopParentAction_BP()
 local class=UE.Object('/Script/Pal.PalAIActionCombatBase')
 if not valid(a)or not a:IsA(class)then a=ac:GetCurrentAction_BP()end
 if not valid(a)or not a:IsA(class)then return end
 local m=a.CombatModule
 if valid(m)and m:IsBattleMode()then return a,m:GetTargetActor()end
 return a
end

local function slots320(s,ai)
 local slots=ai.SkillSlot
 if not valid(slots)then return end
 local H=Z.identity186
 local list=H.fleet291[s.species]
 local names=Z.wardenC.names320
 if list then names={};for i,row in ipairs(list)do names[i]=row[1]end end
 local ids,seen={},{}
 for i,name in ipairs(names)do
  local id=H.resolve186(name)
  if not id or id<=0 or seen[id]~=nil then return end
  ids[i]=id;seen[id]=false
 end

 if s.species=='MC_Wither' and s.main291 then
  local count=0
  for i=0,3 do
   if slots:IsValidSkill(i)then
    local id=slots:GetWazaType(i)
    if seen[id]==false then seen[id]=true;count=count+1 end
   end
  end
  return count
 end
 
 if (s.species=='MC_Warden' or s.species=='MC_EnderDragon') and
  not slots:IsValidSkill(0) and not slots:IsValidSkill(1) and
  not slots:IsValidSkill(2) and not slots:IsValidSkill(3) then return 0 end
 local first=not slots:IsValidSkill(3) and slots:IsValidSkill(0)and 0 or 1
 local free={}
 for i=first,first+#names-1 do
  if slots:IsValidSkill(i)then
   local id=slots:GetWazaType(i)
   if seen[id]==false then seen[id]=true
   elseif seen[id]or (list and id==H.resolve186(list.old))or (not list and H.default283(id))then
    free[#free+1]=i
   end
  else free[#free+1]=i end
 end
 local count=0
 for _,id in ipairs(ids)do
  if not seen[id]and #free>0 then
   local i=table.remove(free,1)
   slots:SetSkill(i,id)
   seen[id]=slots:IsValidSkill(i)and slots:GetWazaType(i)==id
  end
  if seen[id]then count=count+1 end
 end
 return count
end
local function validFoe320(s,e,a)
 if not valid(a)or not a:IsA(UE.Object('/Script/Pal.PalCharacter'))or
    not Z.identity186.canHit197(s,e,a,valid)then return false end
 if a:IsA(UE.Object('/Script/Pal.PalPlayerCharacter'))then return true end
 local p=a.CharacterParameterComponent:GetIndividualParameter()
 if not valid(p)then return false end
 local id=p.SaveParameter.OwnerPlayerUId
 return id and (id.A~=0 or id.B~=0 or id.C~=0 or id.D~=0)
end

local sight327={
 MC_Zombie=18,MC_Skeleton=18,MC_Spider=18,MC_Slime=18,MC_Creeper=18,
 MC_Enderman=18,MC_IronGolem=18,MC_Warden=25,MC_Wither=25,MC_EnderDragon=25
}
local function acquire327(s,e,now,d)
 local radius=sight327[s.species]
 if not radius or now<(d.sight327 or 0) or s.owned108 or s.party267 or s.rideFA or s.peace267 then return end
 d.sight327=now+.6
 local player=e.player
 if not valid(player) or not valid(e.world) or not valid(e.controller) or not e.controller:IsLocalPlayerController()
  or not player:HasAuthority() or player.bHidden or not valid(s.host:GetWorld())
  or s.host:GetWorld():GetAddress()~=e.world:GetAddress() then return end
 local a=s.host:K2_GetActorLocation()
 local b=player:K2_GetActorLocation()
 if (a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2>(radius*100)^2 then return end
 if not validFoe320(s,e,player)then return end
 local ip=s.parameter:GetIndividualParameter()
 if not valid(ip) or ip:GetCharacterID():ToString()~=s.species then return end
 local uid=ip.SaveParameter.OwnerPlayerUId
 if not uid or uid.A~=0 or uid.B~=0 or uid.C~=0 or uid.D~=0 then return end
 local ai=s.host:GetController()
 if not valid(ai)then return end
 local _,target=combat274(ai)
 if valid(target)then return end
 local hate=ai:GetHateSystem()
 if not valid(hate) or valid(hate:FindMostHateTarget())then return end
 if not ai:LineOfSightTo(player,{X=0,Y=0,Z=0},false)then return end
 d.sight327=now+4
 ai:AddTargetPlayer_ForEnemy(player)
 if valid(hate) and not valid(hate:FindMostHateTarget())then hate:ChangeHate(player,100)end
 if not d.found327 then
  d.found327=true
  ctx.log('MC327 first sight '..s.species..' host='..s.address)
 end
end

local function inspect325(s,ai,phase)
 if s.species~='MC_Wither' then return end
 local ok,result=pcall(function()
  local slots=ai.SkillSlot
  if not valid(slots) then return 'pending' end
  local labels={}
  for _,entry in ipairs(Z.identity186.fleet291.MC_Wither)do
   local id=Z.identity186.resolve186(entry[1])
   if id then labels[id]=entry[1] end
  end
  local line={}
  local target
  if phase=='combat' then
   local hate=ai:GetHateSystem()
   target=valid(hate) and hate:FindMostHateTarget()
   if not valid(target)then local _,a=combat274(ai);target=a end
  end
  for i=0,3 do
   local id=slots:IsValidSkill(i) and slots:GetWazaType(i)
   line[#line+1]=i..'='..(id and (labels[id] or tostring(id)) or '-')
   if id and valid(target)then
    line[#line]=line[#line]..'/ready:'..tostring(slots:IsCoolTimeFinish(i))..'/usable:'..tostring(slots:CanUse(i,target))
   end
  end
  return table.concat(line,',')
 end)
 ctx.log('MC325 Wither '..phase..' host='..s.address..' '..tostring(result))
end
local function watch326(s,e,now,current,name,casting)
 local g=s.bossD
 local r=g and g.shot326
 if not r or g.riddenFA or g.volley230 or g.contact291 or s.party267 or s.rideFA or s.peace267 then return end
 if now<r.at+8.5 or now<(r.next or 0) or r.tries>=2 then return end
 r.next=now+.5
 local ai=s.host:GetController()
 if not valid(ai) or not valid(ai.SkillSlot)then return end
 local action,target=combat274(ai)
 local active=valid(current) and not current.bIsEndAction
 if not r.report then
  r.report=true
  inspect325(s,ai,'combat')
  ctx.log('MC326 Wither post-shot host='..s.address..' action='..tostring(name)..' active='..tostring(active)..' combat='..tostring(valid(action))..' target='..tostring(valid(target)))
 end
 if not valid(action) or not validFoe320(s,e,target) or target:GetAddress()~=r.target then
  r.pos=nil;return
 end
 if valid(action.TargetActor) and action.TargetActor:GetAddress()~=r.target then r.pos=nil;return end
 if active then
  
  if not r.discard and current:GetAddress()==r.obj and name==r.name and r.name and
    (name:match('%.PC291_Wither_Barrage_C$') or name:match('%.PC291_Wither_BlueSkull_C$')) and
    current.Elapsed291>=r.release then
   local age=current.Elapsed291
   if age~=r.age or now-(r.check or 0)>1 then r.age=age;r.since=now end
   r.check=now
   if age>2 or now-r.since>=2 then
    current.bIsEndAction=true;r.discard=true
    ctx.log('MC326 completed overdue skull action host='..s.address)
   end
  else r.discard=true end
  r.pos=nil;return
 end
 r.discard=true
 if casting and not valid(current) then r.pos=nil;return end
 local p=s.host:K2_GetActorLocation()
 if not r.pos or now-r.sample>1 or (r.pos.X-p.X)^2+(r.pos.Y-p.Y)^2+(r.pos.Z-p.Z)^2>45^2 then
  r.pos={X=p.X,Y=p.Y,Z=p.Z};r.still=now
 end
 r.sample=now
 if now-r.still<2 then return end
 local slots=ai.SkillSlot
 for i=0,3 do
  if slots:IsValidSkill(i) and Z.identity186.slot291('MC_Wither',slots:GetWazaType(i))
   and slots:IsCoolTimeFinish(i) and slots:CanUse(i,target)then
   r.tries=r.tries+1;r.next=now+9;r.pos=nil
   if r.tries==1 then action:ChangeNextAction()
   else action:SetTargetAndNextAction(target)end
   ctx.log('MC326 Wither idle reselect host='..s.address..' try='..r.tries)
   return
  end
 end
end
F.sight327=sight327
function F:field320(s,e,now,hurt,casting,current,actionName)
 local night=s.main291 and sight327[s.species] and not levels[s.species]
 if s.owned108 or s.deadAt or s.capturing or s.recall108 or not s.primary275 or not (levels[s.species] or night)
  or (UE.raid31 and UE.raid31.active) or not valid(s.host) or not s.host:HasAuthority()
  or s.parameter:IsDead()or s.parameter:GetIsCapturedProcessing()or s.host.bHidden or not s.host:GetActiveActorFlag()then
  s.field320=nil;s.hit320=nil;return
 end
 local d=s.field320
 if not d or d.host~=s.address then d={host=s.address,next=0,attempts=0};s.field320=d end
 if not casting and not hurt and not d.fail327 then
  local ok,why=pcall(acquire327,s,e,now,d)
  if not ok then d.fail327=true;ctx.log('MC327 sight '..s.species..' '..tostring(why))end
 end
 if night then
  if not valid(e.world) or not valid(s.host:GetWorld()) or s.host:GetWorld():GetAddress()~=e.world:GetAddress() then s.field320=nil;return end
  local id=valid(current) and current:GetAddress() or 0
  if d.obj324~=id or d.name324~=actionName then
   d.obj324=id;d.name324=actionName
   if casting or (d.events324 or 0)<8 then
    d.events324=(d.events324 or 0)+1
    ctx.log('MC324 '..s.species..' host='..s.address..' action='..((actionName or ''):match('[^.]+$') or 'idle'))
   end
  end
  if hurt and not d.hurt324 then
   d.hurt324=true
   ctx.log('MC324 '..s.species..' host='..s.address..' hurtDuring='..tostring(actionName))
  end
 end

 if valid(current) and actionName and
  (actionName:match('%.BP_ActionEncount_C$') or actionName:match('%.BP_ActionProvocation_C$'))then
  local id=current:GetAddress()
  if night and (current.bIsEndAction or (d.last324 and now-d.last324>.9)) then d.intro322=nil end
  d.last324=now
  if d.intro322~=id or d.name322~=actionName then
   d.intro322=id;d.name322=actionName;d.due322=now+2
   if not d.seen323 then d.seen323=true;ctx.log('MC323 '..s.species..' tracking '..actionName)end
  elseif now>=d.due322 then
   d.due322=now+.5
   local controller=s.host:GetController()
   if valid(controller)then
    local hate=controller:GetHateSystem()
    local enemy=valid(hate) and hate:FindMostHateTarget()
    if not valid(enemy)then local _,target=combat274(controller);enemy=target end
    local allowed=validFoe320(s,e,enemy)
    if night and not allowed and not d.noTarget324 then
     d.noTarget324=true
     ctx.log('MC324 '..s.species..' waiting for native target host='..s.address)
    end
    if allowed and not current.bIsEndAction then
     current.bIsEndAction=true
     d.due322=now+2
     ctx.log('MC322 '..s.species..' completed '..actionName:match('[^.]+$'))
    end
   end
  end
 else d.intro322=nil end

 if night then return end
 if s.species=='MC_Wither' and s.main291 then
  if casting and not d.live326 then
   local ai=s.host:GetController()
   if valid(ai)then d.live326=true;inspect325(s,ai,'native')end
  end
  if not d.error326 then
   local ok,err=pcall(watch326,s,e,now,current,actionName,casting)
   if not ok then d.error326=true;ctx.log('MC326 observation failed '..tostring(err))end
  end
 end
 if s.species=='MC_Wither' and (hurt or casting) and now>=(d.trace325 or 0) and (d.n325 or 0)<10 then
  d.trace325=now+3;d.n325=(d.n325 or 0)+1
  inspect325(s,s.host:GetController(),'combat')
 end
 if hurt then
  if not d.pending and not d.sent then d.next=now end
  d.pending=now+1.5
  local hit=s.hit320;s.hit320=nil
  if hit and now-hit.at<=1.25 and validFoe320(s,e,hit.actor)then d.foe=hit.actor
  else
   d.foe=nil
   local reaction=s.host.DamageReactionComponent
   if valid(reaction)then
    local util=UE.Object('/Script/Pal.Default__PalUtility')
    local p=util:GetIndividualCharacterParameterByIstanceID(s.host,reaction:GetLastAttackerInstanceID())
    if valid(p)then d.foe=p:GetIndividualActor()end
   end
  end
 end
 if casting or now<d.next or ((d.ready or d.attempts>=4)and not d.pending)then return end
 d.next=now+.8
 local ai=s.host:GetController()
 if not valid(ai)then return end
 if not d.ready or d.controller~=ai:GetAddress() or not d.checkedHit and d.pending then
  d.controller=ai:GetAddress()
  d.attempts=d.attempts+1
  inspect325(s,ai,'before')
  local count=slots320(s,ai)
  inspect325(s,ai,'after')
  if count~=d.slots then ctx.log('MC320 '..s.species..' nativeSlots='..tostring(count));d.slots=count end
  d.ready=count==(s.species=='MC_Wither' and 2 or 3)
  if d.pending then d.checkedHit=d.ready end
 end
 if not d.pending then return end
 local untilAt=d.pending
 if now>untilAt then d.pending=nil;d.foe=nil;return end
 local action,current=combat274(ai)
 if valid(current)then d.pending=nil;d.foe=nil;return end
 local hate=ai:GetHateSystem()
 local a=valid(hate)and hate:FindMostHateTarget()
 if not validFoe320(s,e,a)then a=d.foe end
 if not validFoe320(s,e,a)then return end
 if not d.sent or d.sent~=a:GetAddress() or now>=d.retry then
  d.sent=a:GetAddress();d.retry=now+2;d.pending=now+1.5;d.next=now+.4
  ai:AddTargetPlayer_ForEnemy(a)
  if valid(hate)and not valid(hate:FindMostHateTarget())then hate:ChangeHate(a,100)end
  if not d.logged then ctx.log('MC320 '..s.species..' threat registered');d.logged=true end
  return
 end
 
 if valid(action)and valid(action.CombatModule)and not valid(action.CombatModule:GetTargetActor())and not valid(action.TargetActor)then
  action:SetTargetAndNextAction(a)
 end
 d.pending=nil;d.foe=nil
end

local function label274(s,e,a)
 if not valid(a)then return 'none' end
 if a:GetAddress()==s.host:GetAddress()then return 'companion' end
 if a:GetAddress()==e.player:GetAddress()then return 'owner' end
 return 'other'
end
local function report274(s,target,text)
 if (s.logs274 or 0)>=36 then return end
 s.logs274=(s.logs274 or 0)+1
 ctx.log('MC274 '..s.species..' victim='..target:GetAddress()..' '..text)
end
local function threat273(s,e,target,cp)
 if cp:IsDead() or cp:GetIsCapturedProcessing() or not eligible274(s,e,target)then return end
 local id=target:GetAddress()
 local now=os.clock()
 local rows=s.responses274
 if not rows then rows={};s.responses274=rows end
 if rows[id] or (s.responseCount274 or 0)>=12 then return end
 local ai=target:GetController()
 if not valid(ai)then return end
 local _,current=combat274(ai)
 if valid(current)then report274(s,target,'existing='..label274(s,e,current));return end
 local hate=ai:GetHateSystem()
 local added=pcall(function()ai:AddTargetPlayer_ForEnemy(s.host)end)
 local forced=valid(hate)and pcall(function()hate:ForceHateUp_ForActiveAndAttackOtomoPal(s.host)end)
 if valid(hate)and not forced then hate:ChangeHate(s.host,100)end
 rows[id]={victim=target,at=now,epoch=T.epoch,host=s.host:GetAddress()}
 s.responseCount274=(s.responseCount274 or 0)+1
 report274(s,target,'registered='..tostring(added)..' otomo='..tostring(forced))
end
local function check274(s,e,row,age)
 local a=row.victim
 if age>2 or row.epoch~=T.epoch or not eligible274(s,e,a)or row.host~=s.host:GetAddress()then return end
 local ai=a:GetController()
 if not valid(ai)then return end
 local action,current=combat274(ai)
 local hate=ai:GetHateSystem()
 local ok,most=pcall(function()return hate:FindMostHateTarget()end)
 report274(s,a,'battleTarget='..label274(s,e,current)..' hate='..(ok and label274(s,e,most)or 'unknown')..' combatAction='..tostring(valid(action)))
 if valid(current) or row.second then return end
 row.second=true
 
 if valid(action)then
  local m=action.CombatModule
  if valid(m) and not valid(m:GetTargetActor()) and not valid(action.TargetActor)then
   action:SetTargetAndNextAction(s.host)
  end
 end
 return true
end
function F:responses274(s,e)
 local now=os.clock()
 for id,row in pairs(s.responses274)do
  local age=now-row.at
  if age>=(row.second and 1.15 or .4)then
   local ok,again=pcall(check274,s,e,row,age)
   if not ok then ctx.log('MC274 check '..tostring(again))end
   if not ok or not again then
    s.responses274[id]=nil;s.responseCount274=s.responseCount274-1
   end
  end
 end
 if s.responseCount274==0 then s.responses274=nil end
end

function F:cross273(r,p,q,now,radius,zlimit)
 local x,y,z=p.X-q.X,p.Y-q.Y,p.Z-q.Z
 local last=r.sample273
 r.sample273={x=x,y=y,z=z,t=now}
 local t=0
 if last and now>last.t and now-last.t<=.32 then
  local dx,dy,dz=last.x-x,last.y-y,last.z-z
  local d=dx*dx+dy*dy+dz*dz
  if d>0 and d<=(4000*(now-last.t)+150)^2 then
   t=math.min(1,math.max(0,-(x*dx+y*dy+z*dz)/d))
   x,y,z=x+dx*t,y+dy*t,z+dz*t
  end
 end
 return math.abs(z)<=zlimit and x*x+y*y+z*z<=radius*radius
end

 function F:hit(s,e,target,q,kind)
  if not valid(target)or not valid(target.CharacterParameterComponent)then return false end
  if not (UE.raid31 and UE.raid31.active)then
   if not Z.identity186.canHit197(s,e,target,valid)then return false end
  elseif s.owned108 and not Z.identity186.enemy186(s,e,target,valid)then return false end
  local cp=target.CharacterParameterComponent;if cp:IsDead()or cp:GetIsCapturedProcessing()then return false end
  local w=target:GetWorld();if not valid(w)or w:GetAddress()~=e.world:GetAddress()then return false end
  local level=levels[s.species]or s.parameter:GetIndividualParameter():GetLevel()

  local hpBasis=500;local mc=assert(damage[kind],kind);local desired=mc/20*hpBasis
  local before=cp:GetHP().Value;local ip=cp:GetIndividualParameter();local shieldBefore=valid(ip)and ip:GetShieldHP().Value or 0;local power
  local dragonPal231=s.kind=='enderdragon'and not (UE.raid31 and UE.raid31.active)
   and target:GetAddress()~=e.player:GetAddress()and not target:IsA(UE.Object('/Script/Pal.PalPlayerCharacter'))
  local companion273=s.owned108 and not (UE.raid31 and UE.raid31.active)

  if kind=='WITHER_DOT'or (not companion273 and (dragonPal231 or kind=='SONIC'))then
   if not UE.damage118.apply(target.DamageReactionComponent,math.max(1,math.floor(desired+.5)),companion273 and s.host or nil) then return false end
  else
   local stat=s.parameter:GetMeleeAttack();local key=s.species..':'..level..':'..stat
   local unit=self.calibration[key]
   local u=UE.Object('/Script/Pal.Default__PalUtility')
   local direct229=not (UE.raid31 and UE.raid31.active)
   if not direct229 and not unit then
    local info={Attacker=s.host,AttackerLevel=level,BasePower=100,NativeDamageValue=10000,bApplyNativeDamageValue=false,Category=0,AttackType=0,AttackElementType=1,WeaponType=0,BodyPartsType=1,
     DamageRatePerCollision=1,SneakAttackRate=1,PvPBuildingDamageRate=1,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=1,WeaponDamageRatePvP=1}
    local out={}
    local ok,result=pcall(_G.MC_OUT_K,'CalcDamageCharacter',u,info,target,{OtomoRate=1,DefenderLevel=level,DefenderDefence=100,DefenderElementType1=0,DefenderElementType2=0,ElementStatusMultiplay=1},out)
    if not ok or type(result)~='number'or result<=1 then self:event('CALIBRATION_FAILED',s,{reason=tostring(result)});return false end
    unit=result
    self.calibration[key]=unit;self:event('CALIBRATION',s,{level=level,hpBasis=hpBasis,referenceDefence=100,raw10000=unit,attack=stat})
   end
   power=math.max(1,math.floor((direct229 and desired or 10000*desired/unit)+.5))
   local v={X=q.X,Y=q.Y,Z=q.Z};local dx,dy=q.X-s.host:K2_GetActorLocation().X,q.Y-s.host:K2_GetActorLocation().Y
   local n=math.max(1,math.sqrt(dx*dx+dy*dy))
   local group=s.parameter:GetIndividualParameter():GetGroupId()
   local info={Attacker=s.host,AttackerGroupID={A=group.A,B=group.B,C=group.C,D=group.D},AttackerLevel=level,BasePower=direct229 and power or 100,NativeDamageValue=power,bApplyNativeDamageValue=direct229,Category=0,AttackElementType=1,AttackType=0,WeaponType=0,BodyPartsType=1,
    HitLocation=v,IsLeanBack=false,IsBlowAttack=kind=='WING',BlowVelocity={X=dx/n*400,Y=dy/n*400,Z=kind=='WING'and 150 or 0},
    SneakAttackRate=1,DamageRatePerCollision=1,PvPBuildingDamageRate=1,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=1,WeaponDamageRatePvP=1,
    AttackStaticItemID=UE.FindOrAddFName('None'),bAttackableToFriend=false,IgnoreShield=companion273 and (dragonPal231 or kind=='SONIC')or false,CameraShake=0,bIsExplosionDamage=kind=='SKULL'or kind=='BLUE_SKULL'}
   u:ProcessDamageAndPlayEffectsByDamageInfo(s.host,target,info,true,0)
  end
  local after=cp:GetHP().Value;local shieldAfter=valid(ip)and ip:GetShieldHP().Value or 0;local actual=(before-after+shieldBefore-shieldAfter)/1000
  self:event(kind..'_HIT',s,{before=before,after=after,shieldBefore=shieldBefore,shieldAfter=shieldAfter,actual=actual,target229=target:GetAddress(),mcDamage=mc,fraction=mc/20,hpBasis=hpBasis,nominal=desired,power=power,defence=cp:GetDefense(),ignoreDefence=kind=='SONIC'or kind=='WITHER_DOT'})
  if actual>0 and companion273 and kind~='WITHER_DOT' and valid(target)and valid(cp)and valid(s.host)then
   local ok,why=pcall(threat273,s,e,target,cp)
   if not ok and not self.warn273 then self.warn273=true;ctx.log('MC274 threat unavailable '..tostring(why))end
  end
  if actual>0 and(kind=='SKULL'or kind=='BLUE_SKULL')then
   s.witherDotFA={target=target,epoch=T.epoch,next=os.clock()+2,untilAt=os.clock()+10};self:event('WITHER',s,{seconds=10,interval=2})
  end
  return actual>0
 end
 function F:dot(s,e,now)
  local d=s.witherDotFA;if not d then return end
  if d.epoch~=T.epoch or now>=d.untilAt or not valid(d.target)or not valid(s.host)or s.parameter:IsDead()then s.witherDotFA=nil;return end
  if now>=d.next then d.next=now+2;self:hit(s,e,d.target,d.target:K2_GetActorLocation(),'WITHER_DOT')end
 end
 function F:darkness(s,e,target,now)
  if not valid(target)or target:GetAddress()~=e.player:GetAddress()then return end
  if now<(s.darknessAtFA or 0)or not valid(target.StatusComponent)then return end
  s.darknessAtFA=now+10;local st=target.StatusComponent
  if not valid(st:GetExecutionStatus(25))then st:AddStatus(25)end
  local status=st:GetExecutionStatus(25);if valid(status)then status.Duration=5;self:event('DARKNESS',s,{seconds=5,target=target:GetAddress()})end
 end
 function F:charge230(s,e,state,now,target,point,aim)
  local dx,dy=aim.X-point.X,aim.Y-point.Y
  local length=math.sqrt(dx*dx+dy*dy)
  if length<1 then return end
  local c={R=0,G=0,B=0,A=0}
  local ignore={s.host,e.player};if target then ignore[#ignore+1]=target end
  local reach=math.min(950,length)
  local stop={X=point.X+dx/length*reach,Y=point.Y+dy/length*reach,Z=point.Z}
  if _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),s.host,point,stop,0,false,ignore,0,{},true,c,c,0)then return end
  s.host.CharacterMovement:AddImpulse({X=dx/length*1400,Y=dy/length*1400,Z=0},true)
  state.rush230={target=target,untilAt=now+.75}
  if target and s.owned108 and not (UE.raid31 and UE.raid31.active)then
   self:cross273(state.rush230,point,aim,now,365,240)
  end
  self:event('WARDEN_CHARGE',s,{})
 end
 function F:contact230(s,e,state,now)
  local r=state.rush230;if not r then return end
  if now>r.untilAt or not Z.identity186.enemy186(s,e,r.target,valid)then state.rush230=nil;return end
  local p,q=s.host:K2_GetActorLocation(),r.target:K2_GetActorLocation()
  local hit
  if r.sample273 then hit=self:cross273(r,p,q,now,365,240)
  else hit=(p.X-q.X)^2+(p.Y-q.Y)^2+(p.Z-q.Z)^2<=365^2 end
  if hit then
   state.rush230=nil
   Z.wardenC:damage(s,e,r.target,p,q,10,'CHARGE')
  end
 end
 function F:ride(s,e,now,trial266)
  if e.controller.bShowMouseCursor or s.deadAt or s.capturing or s.recall108 then
   if s.rideFA then s.rideFA.sonicAt=nil;s.rideFA.target=nil end
   return
  end
  local r=s.rideFA
  if not r or r.epoch~=T.epoch then
   r={epoch=T.epoch,next={},down={},keys={},moves={},all230=Z.identity186.boss230[s.species]};s.rideFA=r
   for i,default in ipairs({'LeftMouseButton','E','C'})do
    if not r.all230 or not r.all230[i]then break end
    local ok,name=pcall(function()
     local config=e.controller.PlayerInput:GetActionConfigKeys(UE.FindOrAddFName('RidingSkill'..i),0)
     return config.MainKey.KeyName:ToString()
    end)
    if not ok or not name or name==''or name=='None'then name=default end
    r.keys[i]={KeyName=UE.FindOrAddFName(name)}
   end
  end
  for i,row in ipairs(r.all230 or {})do r.moves[i]=Z.identity186.on230(s,i)and row or nil end
  if s.kind=='warden'then self:contact230(s,e,r,now)end
  if r.sonicAt and now>=r.sonicAt then
   r.sonicAt=nil
   if r.freeAim210 then Z.wardenC:beamFX(s,e,s.host:K2_GetActorLocation(),r.freeAim210,now);r.freeAim210=nil end
   if Z.identity186.enemy186(s,e,r.target,valid)then local q=r.target:K2_GetActorLocation();Z.wardenC:beamFX(s,e,s.host:K2_GetActorLocation(),q,now);self:hit(s,e,r.target,q,'SONIC');self:darkness(s,e,r.target,now)end
  end
  if s.kind=='enderdragon'and s.diveReady231 then r.next[2]=math.max(r.next[2]or 0,s.diveReady231)end
  for i,k in ipairs(r.keys)do
   local down=(trial266 and trial266.slot==i)or(not trial266 and e.controller:IsInputKeyDown(k))
   if down and r.moves[i] and not s.dive186 and not (s.kind=="warden" and r.sonicAt) and now>=(r.next[i]or 0)then
    r.next[i]=now+(s.kind=="warden" and 1 or i==1 and 3 or 8)
    local cam=e.controller.PlayerCameraManager;local p=cam:GetCameraLocation();local rot=cam:GetCameraRotation()
    local y,t=math.rad(rot.Yaw),math.rad(rot.Pitch);local d={X=math.cos(y)*math.cos(t),Y=math.sin(y)*math.cos(t),Z=math.sin(t)}
    local q={X=p.X+d.X*8000,Y=p.Y+d.Y*8000,Z=p.Z+d.Z*8000};local hit={};local c={R=0,G=0,B=0,A=0}
    local target
    if trial266 then
     target=trial266.target
     local pos=target:K2_GetActorLocation()
     local origin=s.host:K2_GetActorLocation()
     local x,y,z=pos.X-origin.X,pos.Y-origin.Y,pos.Z-origin.Z
     local norm=math.max(.001,math.sqrt(x*x+y*y+z*z))
     d={X=x/norm,Y=y/norm,Z=z/norm}
     trial266.sent=true
    else
     local found=_G.MC_OUT_K('SphereTraceSingleForObjects',UE.GetKismetSystemLibrary(),s.host,p,q,(s.kind=='wither'and i<=2 and not (UE.raid31 and UE.raid31.active))and 200 or 100,{2},false,{s.host,e.player},0,hit,true,c,c,0)
     local comp=found and hit.Component:Get();target=valid(comp)and comp:GetOwner()or nil
    end
    if Z.identity186.enemy186(s,e,target,valid)then q=target:K2_GetActorLocation()else target=nil end
    self:event('RIDE_ABILITY',s,{slot=i,key=k.KeyName:ToString(),target=target and target:GetAddress()or false})
    if s.kind=='warden'then
     local point=s.host:K2_GetActorLocation()
     if i==1 then
      Z:beginAttack(s,e,now,nil);s.wardenPoseC={kind='SLAM',at=now}
      if target and(point.X-q.X)^2+(point.Y-q.Y)^2<=550^2 then self:hit(s,e,target,q,'SLAM')end
     elseif i==3 then
      self:charge230(s,e,r,now,target,point,q)
     else
      r.sonicAt=now+1.1;r.target=target;s.wardenPoseC={kind='SONIC',at=now};self:event('SONIC_CHARGE',s,{ridden=true});ctx.sound:play('entity.warden.sonic_charge',point,1,e)
      r.freeAim210=not target and {X=q.X,Y=q.Y,Z=q.Z}or nil
     end
    else
     local g=Z.bossD:state(s,now);g.riddenFA=true;g.target=target
     if i==2 and s.kind=='enderdragon'then
      if Z.bossD:drop186(s,e,target,now,true)then r.next[i]=s.diveReady231 else r.next[i]=now+.35 end
     elseif i<3 then
      Z.bossD:skull(s,e,q,now,s.kind=='wither'and i==2)
      if s.kind=='wither'and i==1 then g.volley230={at=now+.22,left=2,target=target,aim={X=q.X,Y=q.Y,Z=q.Z}}end
     else
      local point=s.host:K2_GetActorLocation()
      local aim={X=point.X+d.X*700,Y=point.Y+d.Y*700,Z=point.Z}
      if target and (q.X-point.X)^2+(q.Y-point.Y)^2<=1800^2 then aim=q end
      if not Z.bossD:sweep213(s,e,aim,target,now,5)then r.next[i]=now+.35 end
      self:event('PERCH_BREATH',s,{ridden=true})
     end
    end
   end
   if not trial266 then r.down[i]=down end
  end
 end
 
 local function armor(target,info)
  if not ctx.ready()or not valid(target)then return end
  local s=Z.hosts[target:GetAddress()]
  if not s or s.species~='MC_Wither'or not valid(s.parameter)or s.parameter:GetHP().Value>s.parameter:GetMaxHP().Value*.5 then return end
  if info.WeaponType==8 or info.WeaponType==9 then info.NoDamage=true;F:event('ARROW_IMMUNE',s,{weapon=info.WeaponType})end
 end

 UE.bossFAArmor=armor
 
 if not T.hooks['/Script/Pal.PalUtility:ProcessDamageAndPlayEffects']then
  T.hook('/Script/Pal.PalUtility:ProcessDamageAndPlayEffects',function(_,_,defender,remote)
   local target,info=defender:get(),remote:get()
   if UE.shield31 then UE.shield31:damage(target,info,false)end
   
   if valid(target)then local s=Z.hosts[target:GetAddress()];if s and s.species=='MC_Wither'and valid(s.parameter)and s.parameter:GetHP().Value<=s.parameter:GetMaxHP().Value*.5 and(info.WeaponType==8 or info.WeaponType==9)then info.NoDamage=true end end
  end)
 end
 T.hook('/Script/Pal.PalUtility:ProcessDamageAndPlayEffectsByDamageInfo',function(_,_,defender,remote)
  local target,info=defender:get(),remote:get()
  if UE.bow219 and (UE.makeDepth219 or 0)==0 then
   local ok,err=pcall(UE.bow219,target,info,true)
   if not ok and not F.warn219 then F.warn219=true;ctx.log('MC219_BOW_NATIVE '..tostring(err))end
  end
  if UE.shield31 then UE.shield31:damage(target,info,true)end
  armor(target,info)
 end)

 local bulletGuards={}
 local function bulletHook(path)
  local stack={};bulletGuards[#bulletGuards+1]=stack
  local function bulletPre(remote,_,other)
  stack[#stack+1]=false
  if not ctx.ready()then return end
  local target=other:get();if not valid(target)then return end
  local bullet=remote:get();if not valid(bullet)then return end
  if UE.shield31 and UE.shield31:projectile(target,bullet)then
   local previous=bullet.isDamageable;if type(previous)=='boolean'then stack[#stack]={bullet=bullet,previous=previous};bullet:SetDamageable(false)end
   return
  end
  local s=Z.hosts[target:GetAddress()]
  if not s or s.species~='MC_Wither'or not valid(s.parameter)or s.parameter:GetHP().Value>s.parameter:GetMaxHP().Value*.5 then return end
  local id=bullet:GetOwnerStaticItemId():ToString();local cls=bullet:GetClass():GetFullName():lower()
  if not id:lower():find('bow',1,true)and not cls:find('arrow',1,true)then return end
  local previous=bullet.isDamageable;if type(previous)~='boolean'then return end
  stack[#stack]={bullet=bullet,previous=previous};bullet:SetDamageable(false)
  F:event('ARROW_IMMUNE',s,{item=id,path='native-projectile-collision'})
 end
  local function bulletPost()
   local guard=table.remove(stack)
   if guard and valid(guard.bullet)then guard.bullet:SetDamageable(guard.previous)end
  end
  T.hook(path,bulletPre,bulletPost)
 end
 bulletHook('/Script/Pal.PalBullet:OnBeginOverlap')
 bulletHook('/Script/Pal.PalBullet:OnBlock')
 T.onEpoch('bossFA',function()F.events={};F.calibration={};for _,stack in ipairs(bulletGuards)do for i=#stack,1,-1 do stack[i]=nil end end end)
 return F
end
