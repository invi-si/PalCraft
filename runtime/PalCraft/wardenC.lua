-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,Z)
 local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua');local W={events={}}
 local function v(p)return{X=p.X,Y=p.Y,Z=p.Z}end
 local function vec(x,y,z)return{X=x,Y=y,Z=z}end
 function W:event(kind,s,row)
  row=row or{};row.kind=kind;row.at=os.clock();row.host=s.address;self.events[#self.events+1]=row
  if #self.events>80 then table.remove(self.events,1)end;ctx.log('MCC_WARDEN_'..kind..' host='..s.address)
 end

local names282={'Unique_MC_Warden_GroundSlam','Unique_MC_Warden_SonicBoom','Unique_MC_Warden_Charge'}

-- Preserve the optional callback without the private test-world repair.
function W:party285(e) end

local function restore284(s,d,now)
 if d.checked284 then return end
 local ip=s.parameter:GetIndividualParameter()
 if not valid(ip)or ip:GetCharacterID():ToString()~='MC_Warden' then return end
 local H=Z.identity186
 local boom,charge=H.resolve186(names282[2]),H.resolve186(names282[3])
 if not boom or not charge or boom<=0 or charge<=0 or boom==charge then return end
 if not s.host.HasAuthority or not s.host:HasAuthority()then return end
 local function deck()
  local seen,count={},0
  local function add(v)
   local id=type(v)=='number'and v or v:get()
   count=count+1
   seen[id]=true
   if H.default283(id)then seen.slam=true end
  end
  local values=ip:GetEquipWaza()
  if type(values)=='table'then for _,v in ipairs(values)do add(v)end
  else values:ForEach(function(_,v)add(v)end)end
  return seen,count
 end
 local seen,n=deck()
 if n==0 then return end
 d.checked284=true
 if not seen.slam or n>=3 or n~=1+(seen[boom]and 1 or 0)+(seen[charge]and 1 or 0)then return end
 for _,id in ipairs({boom,charge})do
  if not seen[id] and n<3 then
   ip:AddEquipWaza(id)
   s.check186=nil
   d.next=now+.4
   local after,num=deck()
   if not after[id] or num~=n+1 or not after.slam then
    ctx.log('MC284 native equip unconfirmed '..id)
    return
   end
   seen,n=after,num
   ctx.log('MC284 equipped '..id..' count='..n)
  end
 end
end

W.names320=names282
local function legacy282(s,d,now)
 if not d.checked284 then restore284(s,d,now)end
 if d.done or now<(d.next or 0)or (s.mask230 or 7)~=7 then return end
 d.next=now+.4
 local resolve=Z.identity186.resolve186
 local ai=s.host:GetController()
 local slots=valid(ai)and ai.SkillSlot
 if not valid(slots)then return end
 local ids={}
 for j,name in ipairs(names282)do
  ids[j]=resolve(name)
  if not ids[j]or ids[j]<=0 then return end
 end
 local function find(k)
  local i=k and slots:FindSlotIndexByWazaID(k)
  if i and i>=0 and i<=3 and slots:IsValidSkill(i)and slots:GetWazaType(i)==k then return i end
 end
 local base=find(ids[1])or find(resolve('Unique_PinkCat_CatPunch'))or find(resolve('Unique_Gorilla_GroundPunch'))
 if not base or base>1 then return end
 if base==1 and slots:IsValidSkill(0)then return end
 for i=base+1,base+2 do
  if slots:IsValidSkill(i)then
   local k=slots:GetWazaType(i)
   if k~=ids[2]and k~=ids[3]then d.done=true;return end
  end
 end
 d.done=true
 for j,id in ipairs(ids)do
  if not find(id) and ((s.mask230 or 7)&(1<<(j-1)))~=0 then
   local i=base+j-1
   if j>1 and slots:IsValidSkill(i)then
    i=base+(j==2 and 2 or 1)
   end
   if j==1 or not slots:IsValidSkill(i)then
    slots:SetSkill(i,id)
    if find(id)~=i then ctx.log('MC282 refused '..names282[j]);return end
   end
  end
 end
 ctx.log('MC282 Warden slots '..tostring(find(ids[1])or "-")..'/'..tostring(find(ids[2])or "-")..'/'..tostring(find(ids[3])or "-"))
end

function W:drop275(s)
 if s.link275 then s.link275=nil;s.wardenPoseC=nil end
end
local function observe278(s,e,now,d)
 local a=valid(s.action)and s.action:GetCurrentAction()
 local code=valid(a)and a:GetClass():GetFullName():match('PC290_(%a+)_C')
 if not code then
  d.last=nil;return
 end
 local t=a.Elapsed290
 if not d.reported282 then
  d.reported282=true
  ctx.log('MC282 actual action='..a:GetClass():GetFullName())
 end
 if d.last~=a:GetAddress()or t<(d.age or 0)then
  d.last=a:GetAddress();d.seen=d.seen+1;d.checked=false;d.angle288=false
  s.attackStart=now-t;s.cast186=s.attackStart
  d.fx=false;s.wardenPoseC={kind=code=='Boom'and'SONIC'or code=='Charge'and'RUSH'or'SLAM',at=s.attackStart}
  ctx.sound:play(code=='Boom'and'entity.warden.sonic_charge'or'entity.warden.attack',s.host:K2_GetActorLocation(),1,e)
  if d.seen<=16 then
   local target=a:GetActionTarget()
   d.target=valid(target)and target:GetAddress()
   d.hp=valid(target)and valid(target.CharacterParameterComponent)and target.CharacterParameterComponent:GetHP().Value or nil
   ctx.log('MC282 '..code..' start '..d.seen)
  end
 end
 d.age=t
 if d.seen<=16 and not d.angle288 and t>=(code=='Boom'and 1.04 or code=='Charge'and .04 or .40)then
  d.angle288=true
  pcall(function()
   local enemy=a:GetActionTarget()
   if not valid(enemy)then return end
   local src,dst=s.host:K2_GetActorLocation(),enemy:K2_GetActorLocation()
   local dx,dy=dst.X-src.X,dst.Y-src.Y
   if dx*dx+dy*dy<25 then return end
   local bearing=math.deg(math.atan(dy,dx))
   local function err(yaw)return (yaw-bearing+180)%360-180 end
   local yaw=s.host:K2_GetActorRotation().Yaw
   local ok,mesh=pcall(function()return err(s.root:K2_GetComponentRotation().Yaw)end)
   pcall(function()
    local left=s.root:GetSocketLocation(UE.FindOrAddFName('left_arm'))
    local right=s.root:GetSocketLocation(UE.FindOrAddFName('right_arm'))
    local x,y=right.X-left.X,right.Y-left.Y
    if x*x+y*y>25 then
     ctx.log(('MC290 %s shoulderErr=%.1f'):format(code,err(math.deg(math.atan(y,x))-90)))
    end
   end)
   ctx.log(('MC288 %s t=%.2f actorErr=%.1f meshErr=%s sameTarget=%s'):format(code,t,err(yaw),ok and ('%.1f'):format(mesh) or '?',tostring(enemy:GetAddress()==d.target)))
  end)
 end
 if code=='Boom' and not d.fx and t>=1.1 then
  d.fx=true
  local target=a:GetActionTarget()
  if valid(target)then
   local p=s.host:K2_GetActorLocation()
   W:beamFX(s,e,vec(p.X,p.Y,p.Z+30),target:K2_GetActorLocation(),now)
   ctx.sound:play('entity.warden.sonic_boom',p,1,e)
  end
 end
 if d.seen<=16 and t>=(code=='Boom'and 1.3 or code=='Charge'and .85 or .65) and not d.checked then
  d.checked=true
  local target=a:GetActionTarget()
  if d.hp and valid(target)and target:GetAddress()==d.target and valid(target.CharacterParameterComponent)then
   local loss=(d.hp-target.CharacterParameterComponent:GetHP().Value)/1000
   local ok,hate=pcall(function()
    local h=target:GetController():GetHateSystem():FindMostHateTarget()
    return valid(h)and h:GetAddress()==s.host:GetAddress()
   end)
   ctx.log('MC282 observed delta='..loss..' hate='..(ok and tostring(hate)or'?'))
  end
 end
end
local function fieldWarden320(s)
 return s.species=='MC_Warden'and s.primary275 and not s.owned108 and not (UE.raid31 and UE.raid31.active)
end
function W:native275(s,e,now)
 if not s.primary275 or s.species~='MC_Warden' or not s.owned108 or not s.solo186 or not s.signature186
  or not s.party267 or s.peace267 or s.deadAt or s.capturing or s.recall108
  or (s.mask230 or 7)==0 or (UE.raid31 and UE.raid31.active)then
  self:drop275(s);return false
 end
 if not s.link275 then
  s.link275={seen=0};s.wardenC=nil;s.wardenPoseC=nil
  ctx.log('MC282 observing Warden')
 end
 local good,reason=pcall(legacy282,s,s.link275,now)
 if not good and not s.warning282 then s.warning282=true;ctx.log('MC282 migration '..tostring(reason))end
 local ok,why=pcall(observe278,s,e,now,s.link275)
 if not ok and not s.warn278 then s.warn278=true;ctx.log('MC282 observe '..tostring(why))end
 return true
end

 function W:engage(s,target,now)
  if fieldWarden320(s)then return end
  if s.link275 then return end
  if s.kind~='warden'or not valid(target)or not valid(target.CharacterParameterComponent)then return end
  local e=ctx.environment();if e and Z.identity186.riding186(s,e,UE,valid) then return end
  if e and s.party267 and s.owned108 and not (UE.raid31 and UE.raid31.active) then
   local prev=s.wardenC or s.bossD
   if s.peace267 or s.dive186 or not Z:hold267(s,e,target,now) then return end
   if prev and prev.epoch==T.epoch and Z:hold267(s,e,prev.target,now)then return end
  end
  if s.wardenC and s.wardenC.epoch==T.epoch and valid(s.wardenC.target)and s.wardenC.target:GetAddress()==target:GetAddress()then return end
  s.wardenC={target=target,until186=s.owned108 and now+3.5 or nil,epoch=T.epoch,nextSlam=now+(s.owned108 and 1.35 or 0),nextSonic=now+(s.owned108 and .32 or 2)};self:event('ENGAGE',s,{target=target:GetAddress()})
  ctx.sound:play('entity.warden.roar',s.host:K2_GetActorLocation(),1,ctx.environment())
 end
 function W:clear(s)
  local state=s.wardenC
  if state and state.epoch==T.epoch and valid(state.controller)then state.controller:WaitForSeconds(0);state.controller:StopMovement()end
  s.wardenC=nil;s.wardenPoseC=nil
  if Z.bossD then Z.bossD:stop210(s)end
 end
 function W:beamFX(s,e,p,q,now)
  Z.bossD:sonic210(s,e,p,q,now)
 end
 function W:damage(s,e,target,p,q,power,kind)
  if kind=='SONIC'then return Z.bossFA:hit(s,e,target,q,kind)end
  local color={R=0,G=0,B=0,A=0};local hit={}
  if _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,p,q,0,false,{s.host,target},0,hit,true,color,color,0)then self:event('OCCLUDED',s,{attack=kind});return end
  return Z.bossFA:hit(s,e,target,q,kind)
 end
 function W:tick(s,e,now)
  if fieldWarden320(s)then
   if s.capturing or s.deadAt or s.recall108 or not valid(s.parameter)or s.parameter:IsDead()or s.parameter:GetIsCapturedProcessing()then
    s.observer320=nil;return
   end
   local d=s.observer320 or {seen=0};s.observer320=d
   local ok,why=pcall(observe278,s,e,now,d)
   if not ok and not d.warn then d.warn=true;ctx.log('MC320 Warden observer '..tostring(why))end
   return
  end
  s.observer320=nil
  if s.link275 then return end

  if s.owned108 and s.signature186~=true then s.rideFA=nil;s.dive186=nil;self:clear(s);return end
  local seq=s.wardenC or s.bossD
  if s.owned108 and seq and seq.until186 and now>=seq.until186 and not s.dive186 then
   if (s.solo186 or seq.hitAt or seq.rush230 or Z:hold267(s,e,seq.target,now)) and not s.recall108 and not seq.riddenFA and not (UE.raid31 and UE.raid31.active)
    and Z.identity186.enemy186(s,e,seq.target,valid)then seq.until186=now+3.5
   else self:clear(s);return end
  end
  if Z.identity186.riding186(s,e,UE,valid) then if s.wardenC then self:clear(s)end;Z.bossFA:ride(s,e,now);return end
  s.rideFA=nil
  local g=s.wardenC;if not g then return end
  if g.epoch~=T.epoch or not valid(s.host)or not valid(s.parameter)or s.parameter:IsDead()or s.parameter:GetIsCapturedProcessing()or not s.host:GetActiveActorFlag()or s.host.bHidden then self:clear(s);return end
  local target=g.target;if not Z.identity186.enemy186(s,e,target,valid)then self:clear(s);return end
  local cp=target.CharacterParameterComponent;local world=target:GetWorld()
  if not valid(world)or world:GetAddress()~=e.world:GetAddress()or not valid(cp)or cp:IsDead()or cp:GetIsCapturedProcessing()then self:clear(s);return end
  local p,q=s.host:K2_GetActorLocation(),target:K2_GetActorLocation();local distance=math.sqrt((q.X-p.X)^2+(q.Y-p.Y)^2)
  Z.bossFA:darkness(s,e,target,now)
  if distance>2300 or math.abs(q.Z-p.Z)>600 then self:clear(s);return end
  local action=s.host:GetActionComponent();local kind=valid(action)and action:GetCurrentActionType(false)or 0
  if kind==3 or kind==7 or kind==8 or kind==9 then g.hitAt=nil;s.wardenPoseC=nil;return end
  
  local skill268=g.native268 and (kind==10 or kind==11 or kind==12)
  if not skill268 then g.nativeSwing268=nil end
  if skill268 and not g.nativeSwing268 then
   local current=action:GetCurrentAction()
   if valid(current)then
    local name=current:GetClass():GetFullName()
    if name:find('GroundPunch',1,true) or name:find('Ac_Golem',1,true)then
     g.nativeSwing268=true
     if g.attack=='SLAM' then g.hitAt=nil end
     if not g.hitAt and not g.rush230 and Z.identity186.on230(s,1)then
      g.attack='SLAM';s.wardenPoseC={kind='SLAM',at=now}
      ctx.sound:play('entity.warden.attack',p,1,e)
     end
    end
   end
  end
  if g.rush230 then
   Z.bossFA:contact230(s,e,g,now)
   if g.rush230 then return end
  end

  local hybrid273=g.native268 and s.solo186 and s.party267 and s.reserved272 and s.owned108
    and not (UE.raid31 and UE.raid31.active)
  if hybrid273 and not skill268 and not g.hitAt and distance>340 and now>=(g.approach273 or 0)
     and s.source268~='idle' and now<(s.until268 or 0) and Z.identity186.on230(s,1)then
   g.approach273=now+.8
   local ai=s.host:GetController()
   if valid(ai)then ai:PalMoveToLocation(v(q),240,false,false,false,false,nil,false)end
  end
  if not g.native268 and now>=(g.steerAt or 0)then
   g.steerAt=now+.5;local ai=s.host:GetController()
   if valid(ai)then
    g.controller=ai;ai:WaitForSeconds(2);local yaw=math.deg(math.atan(q.Y-p.Y,q.X-p.X));ai:SetControlRotation({Pitch=0,Yaw=yaw,Roll=0});s.host:K2_SetActorRotation({Pitch=0,Yaw=yaw,Roll=0},true)
    if distance>300 and not g.hitAt then
     local blocked={};local color={R=0,G=0,B=0,A=0}
     if not _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,p,q,0,false,{s.host,target},0,blocked,true,color,color,0)then
      local ac=ai:GetAIActionComponent();if valid(ac)then ac:SetWalkSpeed_ForAIAction(2)end;ai:PalMoveToLocation(v(q),270,false,false,false,false,nil,false)
     else ai:StopMovement()end
    else ai:StopMovement();s.host.CharacterMovement:StopMovementImmediately()end
   end
  end
  if g.hitAt and now>=g.hitAt then
   local attack=g.attack;g.hitAt=nil
   if hybrid273 and attack=='SLAM'then g.recover273=now+.28 end
   if attack=='SLAM'and distance<=(hybrid273 and 420 or 370) and math.abs(q.Z-p.Z)<240 then self:damage(s,e,target,p,q,45,'SLAM');ctx.sound:play('entity.warden.attack',p,1,e)
   elseif attack=='SONIC'and distance<=2100 then
    local from=vec(p.X,p.Y,p.Z+30);self:beamFX(s,e,from,q,now);self:damage(s,e,target,from,q,55,'SONIC');ctx.sound:play('entity.warden.sonic_boom',p,1,e)
   else self:event('DODGED',s,{attack=attack,distance=distance})end
  end
  if hybrid273 and now<(g.recover273 or 0)then return end
  if g.native268 and (skill268 or s.source268=='idle' or now>=(s.until268 or 0))then return end
  if not g.hitAt then
   local on=Z.identity186.on230
   local companion=s.owned108 and not (UE.raid31 and UE.raid31.active)
   if not (UE.raid31 and UE.raid31.active)and on(s,3)and distance<=1200 and math.abs(q.Z-p.Z)<240
    and (distance>370 or not on(s,1)) and not (companion and on(s,2) and now>=g.nextSonic) and now>=(g.chargeAt230 or 0) and (not s.party267 or now>=(s.nextCharge269 or 0))then
    g.chargeAt230=now+1;g.steerAt=now+.75
    if s.party267 then s.nextCharge269=g.chargeAt230 end
    Z.bossFA:charge230(s,e,g,now,target,p,q)
    if g.rush230 then s.attackStart=now;s.cast186=now end
   elseif on(s,2)and (distance>370 or math.abs(q.Z-p.Z)>=240 or not on(s,1) or companion and (g.attack=='SLAM' or (g.native268 and not hybrid273 and now>=g.nextSlam))) and distance<=2100 and now>=g.nextSonic then
    g.attack='SONIC';g.hitAt=now+1.1;g.nextSonic=now+((UE.raid31 and UE.raid31.active)and 8 or 1);s.wardenPoseC={kind='SONIC',at=now};self:event('SONIC_CHARGE',s,{distance=distance});ctx.sound:play('entity.warden.sonic_charge',p,1,e)
   elseif (not g.native268 or hybrid273) and on(s,1)and distance<=370 and math.abs(q.Z-p.Z)<240 and (now>=g.nextSlam or (hybrid273 and not g.first273 and now>= (s.meleeAt273 or 0))) then
    if hybrid273 then g.first273=true;s.meleeAt273=now+1 end
    g.attack='SLAM';g.hitAt=now+.45;g.nextSlam=now+((UE.raid31 and UE.raid31.active)and 2.4 or 1);s.wardenPoseC={kind='SLAM',at=now};self:event('SLAM',s,{distance=distance})
   end
  end
 end
 function W:ui(e,ns,U,unit,enabled)
  local engaged
  for _,s in ipairs(Z.slots)do if s.kind=='warden'and s.wardenC and valid(s.parameter)and not s.parameter:IsDead()and not s.parameter:GetIsCapturedProcessing()then engaged=s;break end end
  if not engaged and not ns.WardenNameC then return end
  local show=engaged and enabled;local names={'WardenBackC','WardenFillC','WardenNameC'}
  for _,key in ipairs(names)do local n=U:makeNode(ns,key,key=='WardenNameC'and'TextBlock'or'Image');n:SetRenderOpacity(show and 1 or 0);n.Slot:SetZOrder(92)end
  if not show then return end
  local hp=engaged.parameter:GetHP().Value;local max=engaged.parameter:GetMaxHP().Value;local ratio=math.max(0,math.min(1,hp/math.max(1,max)))
  local _,_,dpi,size=U:metrics(e);local y=20-size.Y/(unit*dpi)*.5
  U:brush(ns.WardenBackC,'T_MC_UI20_boss_background');U:position(ns.WardenBackC,-91,y,182,5,unit)
  U:brush(ns.WardenFillC,'T_MC_UI20_boss_progress');U:position(ns.WardenFillC,-91,y,182*ratio,5,unit)
  U:position(ns.WardenNameC,-140,y-12,280,11,unit);U:textStyle(ns.WardenNameC,unit,false);ns.WardenNameC:SetJustification(1)
  U:putText(ns.WardenNameC,(U.language57 and U.language57.lang=='ko'and'워든'or'Warden')..'  '..math.ceil(hp/1000)..' / '..math.ceil(max/1000))
 end
 T.onEpoch('wardenC',function()W.events={} end)
 return W
end
