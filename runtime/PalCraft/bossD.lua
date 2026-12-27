-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local ignoredHitBufferJ={}
local function ignoredHitJ()
 
 for k in pairs(ignoredHitBufferJ)do ignoredHitBufferJ[k]=nil end
 return ignoredHitBufferJ
end

local function turn229(state,goal,now,limit)
 local last=state.at229
 local dt=last and now-last or 0
 state.at229=now
 if not last or dt<0 or dt>.6 then state.yaw229=goal;state.speed229=0;return goal end
 dt=math.min(dt,.08)
 local err=(goal-state.yaw229+180)%360-180
 local speed=state.speed229
 if math.abs(err)>165 and speed*err<0 and math.abs(speed)>15 then err=err+(speed>0 and 360 or -360)end
 local desired=math.max(-limit,math.min(limit,err*6))
 speed=speed+(desired-speed)*(1-math.exp(-14*dt))
 local step=speed*dt
 if step*err>=0 and math.abs(step)>=math.abs(err)then step=err;speed=0 end
 state.speed229=speed;state.yaw229=state.yaw229+step
 return state.yaw229
end
return function(ctx,Z)
 local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local data=dofile(ctx.base..'/bossD_data.lua');local motion=dofile(ctx.base..'/boss_motionD.lua')
 local B={events={},engagedF={},data=data,writeStats={frames=0,total=0,max=0}};local D='/Game/MinecraftBossD/'
 local posesE=dofile(ctx.base..'/boss_poseE.lua')
 local barsF=dofile(ctx.base..'/boss_barF.lua')(valid)
 local perchE=dofile(ctx.base..'/boss_perchE.lua')
 local function vec(x,y,z)return{X=x,Y=y,Z=z}end
 local function v(p)return vec(p.X,p.Y,p.Z)end
 local function dist(p,q)return math.sqrt((p.X-q.X)^2+(p.Y-q.Y)^2+(p.Z-q.Z)^2)end
 local function angle(x)return(x+180)%360-180 end
 function B:event(kind,s,row)
  row=row or{};row.kind=kind;row.at=os.clock();row.host=s.address;row.species=s.species
  self.events[#self.events+1]=row;if #self.events>160 then table.remove(self.events,1)end
  local detail=''
  if s.species=='MC_Wither' then
   if kind=='CAST291' then detail=' skill='..tostring(({'Barrage','BlueSkull'})[row.slot]) end
   if row.visible~=nil then detail=' visible='..tostring(row.visible) end
  end
  ctx.log('MCD_'..kind..' species='..s.species..detail)
 end
 function B:alive(a,e)
  if not valid(a)or not valid(a.CharacterParameterComponent)then return false end
  local w=a:GetWorld();local c=a.CharacterParameterComponent
  return valid(w)and w:GetAddress()==e.world:GetAddress()and not c:IsDead()and not c:GetIsCapturedProcessing()
 end
 function B:clear(s)
  s.dive186=nil
  local g=s.bossD;if not g then return end
  if g.epoch==T.epoch then
   if not s.main291 and valid(g.controller)then g.controller:WaitForSeconds(0);g.controller:StopMovement()end
   if not s.main291 and valid(s.host)and valid(s.parameter)and not s.parameter:GetIsCapturedProcessing()then s.host.CharacterMovement:SetMovementMode(g.mode or 1,0)end
   for _,p in ipairs(g.projectiles)do if valid(p.actor)then p.actor:SetActorHiddenInGame(true)end end
   self:stop210(s)
  end
  s.bossPoolD={epoch=g.epoch,projectiles=g.projectiles,head=s.owned108 and s.kind=='wither' and g.head or nil}
  s.bossD=nil;s.bossHistoryD=nil;s.bossDesiredE=nil
  self.engagedF[s.address]=nil
  if self.active==s then self.active=nil end
 end
 function B:state(s,now)
  if s.bossD then return s.bossD end
  local g={epoch=T.epoch,born=now,nextAttack=now+2,steerAt=0,projectiles={},mode=s.host.CharacterMovement.MovementMode,home=v(s.host:K2_GetActorLocation()),phase='CIRCLE',phaseAt=now,nextBreath=now+7}
  local pool=s.bossPoolD;if pool and pool.epoch==T.epoch then if s.owned108 and s.kind=='wither' then g.head=pool.head end;g.projectiles=pool.projectiles;for _,p in ipairs(g.projectiles)do p.active=false end end
  s.bossD=g;return g
 end
 function B:engage(s,target,now)
  if s.main291 and not (UE.raid31 and UE.raid31.active)then return end
  if not s.definition.bossD or not valid(target)or not valid(target.CharacterParameterComponent)then return end
  local e=ctx.environment();if e and Z.identity186.riding186(s,e,UE,valid) then return end
  if e and s.party267 and s.owned108 and not (UE.raid31 and UE.raid31.active) then
   local prev=s.wardenC or s.bossD
   if s.peace267 or s.dive186 or not Z:hold267(s,e,target,now) then return end
   if prev and prev.epoch==T.epoch and Z:hold267(s,e,prev.target,now)then return end
  end
  local g=self:state(s,now)
  if valid(g.target)and g.target:GetAddress()==target:GetAddress()then return end
  g.target=target;if s.owned108 then g.until186=now+(s.kind=='enderdragon'and 7.45 or 3.5)end;self.active=s;self.engagedF[s.address]=s;g.phaseAt=now;g.nextAttack=now+1.5;g.nextBreath=now+5;self:event('ENGAGE',s,{target=target:GetAddress()})
 end
 function B:actor(e,p,mesh)
  local tf={Rotation={X=0,Y=0,Z=0,W=1},Translation=v(p),Scale3D=vec(1,1,1)};local u=UE.Object('/Script/Engine.Default__GameplayStatics')
  local a=u:BeginDeferredActorSpawnFromClass(e.world,UE.Object('/Script/Engine.Actor'),tf,1,nil);a=u:FinishSpawningActor(a,tf)
  a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,{Rotation=tf.Rotation,Translation=vec(0,0,0),Scale3D=vec(1,1,1)},false);a:SetActorEnableCollision(false)
  if mesh then
   local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,{Rotation=tf.Rotation,Translation=vec(0,0,0),Scale3D=vec(1,1,1)},false)
   c:SetMobility(2);c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);c:SetCastShadow(false);c:SetStaticMesh(Z:asset(D..mesh..'.'..mesh))
  end
  return a
 end

 local sequences={};local pending={};local loaded={};local pool={};local playing=0
 local function request(group)
  if sequences[group]then return sequences[group]end
  local seq={};sequences[group]=seq
  local function add(path,tint)
   local key=tint..path
   seq[#seq+1]=key
   if loaded[key]==nil then loaded[key]=false;pending[#pending+1]={key,path,tint}end
  end
  if group=='dragon'then add('textures/entity/enderdragon/dragon_fireball.png','normal')
  elseif group=='blue'or group=='skull'then add('textures/entity/wither/'..(group=='blue'and'wither_invulnerable'or'wither')..'.png','normal')
  else
   local file=io.open(ctx.base..'/assets/minecraft/particles/'..group..'.json','rb')
   if file then
    local data=file:read(16384);file:close()
    if data then for name in data:gmatch('"minecraft:([a-z0-9_]+)"')do
     if #seq<32 then add('textures/particle/'..name..'.png',group)end
    end end
   end
  end
  if #seq==0 then ctx.log('PC210 missing sequence '..group)end
  return seq
 end
 local function texture(key,path,tint)
  if loaded[key]==false and UE.texRuntime then
   loaded[key]=UE.texRuntime:load(path,nil,{boss210=tint})or 'missing'
  end
  return loaded[key]
 end
 function B:warm210(kind)
  if kind=='warden'then request('sonic_boom')
  elseif kind=='enderdragon'then request('dragon');request('dragon_breath');request('explosion')
  elseif kind=='wither'then request('skull');request('blue');request('smoke');request('explosion')end
 end
 local function bind(c)
  return c:CreateDynamicMaterialInstance(0,Z:asset('/Game/MinecraftSteve/Task27/M_MC27SkinOverlay.M_MC27SkinOverlay'),UE.FindOrAddFName('None'))
 end
 local function paint(obj,seq,index)
  local key=seq[index];if not key then return false end
  local tex=loaded[key]
  if tex==false then
   for _,r in ipairs(pending)do if r[1]==key then tex=texture(r[1],r[2],r[3]);break end end
  end
  if not tex or tex=='missing'or not valid(tex)or not valid(obj.mid210)then return false end
  if obj.frame210~=key then
   obj.mid210:SetTextureParameterValue(UE.FindOrAddFName('SkinTexture'),tex);obj.frame210=key
  end
  return true
 end
 local function sprite(e,p,obj)
  if valid(obj.actor)and valid(obj.mid210)then return end
  obj.actor=B:actor(e,p);obj.actor:SetActorHiddenInGame(true)
  local tf={Rotation={X=0,Y=0,Z=0,W=1},Translation=vec(0,0,0),Scale3D=vec(1,1,1)}
  local c=obj.actor:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf,false)
  c:SetMobility(2);c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);c:SetCastShadow(false)
  c:SetStaticMesh(Z:asset('/Engine/BasicShapes/Cube.Cube'))
  obj.mid210=bind(c);obj.frame210=nil
 end
 local function retire(o)
  if o.live then
   if valid(o.actor)then o.actor:SetActorHiddenInGame(true)end
   o.live=false;o.owner=nil;playing=playing-1
  end
 end
 function B:stop210(s)
  for _,o in ipairs(pool)do if o.owner==s then retire(o)end end
 end
 local function emit(s,e,key,p,now,duration,size,rise,delay)
  local o
  for _,slot in ipairs(pool)do if not slot.live then o=slot;break end end
  if not o then if #pool>=48 then return end;o={};pool[#pool+1]=o end
  sprite(e,p,o)
  o.seq=request(key);o.owner=s;o.p=v(p);o.start=now+(delay or 0);o.duration=duration;o.rise=rise
  o.live=true;o.visible=false;playing=playing+1
  _G.MC_OUT_K('K2_SetActorLocation',o.actor,o.p,false,ignoredHitJ(),true)
  o.actor:SetActorScale3D(vec(.0001,size,size))
 end
 function B:prime219()
  request('explosion')
 end
 function B:burst219(e,p)
  local seq=request('explosion')
  if #seq==0 or not UE.texRuntime or playing>=48 then return false end
  local owner={host=e.player}
  local now=os.clock()

  for i=0,12 do
   local angle=i*2.39996323
   local r=math.sqrt(i/12)*245
   local pos=vec(p.X+math.cos(angle)*r,p.Y+math.sin(angle)*r,p.Z+35+(i%4)*43)
   emit(owner,e,'explosion',pos,now,.42+(i%4)*.05,i==0 and 4.2 or 2.9,48,i*.024)
  end
  return true
 end
 function B:sonic210(s,e,p,q,now)
  local count=math.min(24,math.max(1,math.floor(dist(p,q)/100)))
  for i=1,count do
   local t=i/count
   emit(s,e,'sonic_boom',vec(p.X+(q.X-p.X)*t,p.Y+(q.Y-p.Y)*t,p.Z+(q.Z-p.Z)*t),now,.8,1.5,0)
  end
 end
 function B:fx(s,e,p,purple,now,duration)
  if purple then
   s.bossD.breathCloud210={p=v(p),stop=now+duration,due=now}
  else emit(s,e,'explosion',p,now,.65,1.6,0)end
 end
 function B:draw210(e,now)
  if #pending>0 then local r=table.remove(pending,1);texture(r[1],r[2],r[3])end
  if playing==0 then return end
  local rot=e.controller.PlayerCameraManager:GetCameraRotation()
  for _,o in ipairs(pool)do if o.live then
   local t=(now-o.start)/o.duration
   if t>=1 or t<-.31/o.duration or not valid(o.actor)or o.owner.deadAt or o.owner.capturing or o.owner.recall108 or not valid(o.owner.host)then retire(o)
   elseif t>=0 then
    local i=1+math.floor(t*#o.seq)
    if paint(o,o.seq,i)then
     o.actor:K2_SetActorRotation(rot,false)
     if o.rise~=0 then _G.MC_OUT_K('K2_SetActorLocation',o.actor,vec(o.p.X,o.p.Y,o.p.Z+t*o.rise),false,ignoredHitJ(),true)end
     if not o.visible then o.actor:SetActorHiddenInGame(false);o.visible=true end
    elseif o.visible then o.actor:SetActorHiddenInGame(true);o.visible=false end
   end
  end end
 end
 
 function B:flight210(s,e,now)
  local g=s.bossD
  if g.epoch~=T.epoch or s.deadAt or s.capturing or s.recall108 then return end
  for _,shot in ipairs(g.projectiles)do
   if shot.active and valid(shot.actor)then
    local dt=math.min(.085,math.max(0,now-shot.at))
    local step=dt*(shot.blueFA and 600 or shot.dragonFA and 900 or 1100)
    local p,u=shot.p,shot.dir
    _G.MC_OUT_K('K2_SetActorLocation',shot.actor,vec(p.X+step*u.X,p.Y+step*u.Y,p.Z+step*u.Z),false,ignoredHitJ(),true)
    if shot.dragonFA then shot.actor:K2_SetActorRotation(e.controller.PlayerCameraManager:GetCameraRotation(),false)end
   end
  end
 end
 
 function B:floor213(s,e,p,target)
  local hit,color={}, {R=0,G=0,B=0,A=0}
  local skip={s.host,e.player}
  if valid(target)then skip[#skip+1]=target end
  if _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),s.host,
   vec(p.X,p.Y,p.Z+70),vec(p.X,p.Y,p.Z-6000),0,false,skip,0,hit,true,color,color,0)
   and hit.ImpactNormal.Z>.55 then
   return vec(p.X,p.Y,hit.ImpactPoint.Z+22)
  end
 end
 function B:sweep213(s,e,q,target,now,duration)
  local g=s.bossD
  local p=s.host:K2_GetActorLocation()
  local dx,dy=q.X-p.X,q.Y-p.Y
  local n=math.sqrt(dx*dx+dy*dy)
  if n<1 then dx,dy,n=1,0,1 end
  local path={}
  local jaw
  local function socket263()
   if s.rig263 and valid(s.body251)then return s.body251:GetSocketLocation(UE.FindOrAddFName('jaw'))end
  end
  for i,m in ipairs(s.models)do if m.name=='jaw'then jaw=s.parts[i];break end end
  local start=socket263() or valid(jaw)and jaw:K2_GetComponentLocation()or p
  for i=-3,3 do
   local f=self:floor213(s,e,vec(q.X-dy/n*i*100,q.Y+dx/n*i*100,q.Z),target)
   if f and not self:blocked(s,e,start,f,target)then path[i+4]=f end
  end
  if not path[4]then return false end
  local c={path=path,jaw=jaw,socket263=socket263,start=now,stop=now+duration,due=now,
   target=target,nextHit=now+.3,position=path[4],untilAt=now+duration}
  g.breath208=now;g.cloud=c;g.breathCloud210=c
  return true
 end
 local function front213(c,now)
  local age=now-c.start
  if age>=1.7 then return 4 end
  return 4+math.floor(3*math.sin(age*3.7)+.5)
 end
 function B:plume213(s,e,c,now)
  local k=front213(c,now)
  local to=c.path[k]
  if to and now-c.start<1.7 then
   local p=c.socket263 and c.socket263() or valid(c.jaw)and c.jaw:K2_GetComponentLocation()or s.host:K2_GetActorLocation()
   for j=1,7 do
    local t=(j-.5)/7
    emit(s,e,'dragon_breath',vec(p.X+(to.X-p.X)*t,p.Y+(to.Y-p.Y)*t,p.Z+(to.Z-p.Z)*t),now,.21,.44,8)
   end
  end
  c.active=c.active or {}
  if to then c.active[k]=true end
  for j=1,4 do
   local i=j==1 and k or 1+((c.cursor or 0)+j-2)%7
   local f=c.path[i]
   if f and c.active[i]then
    emit(s,e,'dragon_breath',vec(f.X+math.random(-75,75),f.Y+math.random(-75,75),f.Z),now,.53,.45,85)
   end
  end
  c.cursor=((c.cursor or 0)+3)%7
 end

 local function unwrap231(x)return x:get()end
 function B:area231(s,e,center,radius,kind,primary,sweep)
  if not center or not valid(s.host)or not self:alive(s.host,e)then return false end
  local seen={[s.host:GetAddress()]=true}
  local hit=false
  local holder=e.controller.BP_OtomoPalHolderComponent
  local companion=valid(holder)and holder:TryGetSpawnedOtomo()or nil
  local partner=valid(companion)and companion:GetAddress()
  local player=e.player:GetAddress()
  local function admit(a)
   if type(a)=='userdata'then local ok,v=pcall(unwrap231,a);if ok then a=v end end
   if not valid(a)then return end
   local id=a:GetAddress()
   if seen[id]then return end
   seen[id]=true
   if not Z.identity186.canHit197(s,e,a,valid)or a.bHidden or not a:GetActiveActorFlag()then return end
   if s.owned108 then
    if id==player or id==partner or a:IsA(UE.Object('/Script/Pal.PalPlayerCharacter'))then return end
   elseif id~=player and id~=partner and (not valid(primary)or id~=primary:GetAddress())then
    local ip=a.CharacterParameterComponent:GetIndividualParameter()
    local owner=valid(ip)and ip.SaveParameter.OwnerPlayerUId
    local uid=e.controller:GetPalPlayerState().PlayerUId
    if not owner or not uid or (uid.A|uid.B|uid.C|uid.D)==0 or owner.A~=uid.A or owner.B~=uid.B or owner.C~=uid.C or owner.D~=uid.D then return end
   end
   local q=a:K2_GetActorLocation()
   local half=valid(a.CapsuleComponent)and a.CapsuleComponent:GetScaledCapsuleHalfHeight()or 0
   local best,src=radius*radius,nil
   for i=1,sweep and 7 or 1 do
    local f=center
    if sweep then f=sweep.active[i]and sweep.path[i]end
    if f then
     local dz=math.max(0,math.abs(q.Z-f.Z)-half)
     local d=(q.X-f.X)^2+(q.Y-f.Y)^2+dz*dz
     if d<=best then best=d;src=f end
    end
   end
   if not src then return end
   local from=vec(src.X,src.Y,src.Z+35)
   if self:damage(s,e,a,from,q,0,kind)then hit=true end
  end
  local function visit(a)
   local ok,err=pcall(admit,a)
   if not ok and not s.areaError231 then s.areaError231=true;ctx.log('MC231_AREA_SKIP '..tostring(err):sub(1,160))end
  end
  visit(primary);visit(e.player);visit(companion)
  local out={}
  _G.MC_OUT_K('SphereOverlapActors',UE.GetKismetSystemLibrary(),e.player,center,radius+(sweep and 400 or 0),{2},UE.Object('/Script/Pal.PalCharacter'),{s.host},out)
  for _,a in ipairs(out)do visit(a)end
  return hit
 end
 function B:cloudTick231(s,e,cloud,now)
  if cloud.path then self:tickSweep213(s,e,cloud,now)
  elseif now>=cloud.untilAt then s.bossD.cloud=nil
  elseif now>=cloud.nextHit then
   cloud.nextHit=now+.5
   self:area231(s,e,cloud.position,385,'BREATH',cloud.target)
  end
 end

 function B:tickSweep213(s,e,c,now)
  if now>=c.stop then s.bossD.cloud=nil;return end
  if not c.active or now<c.nextHit then return end
  if not (UE.raid31 and UE.raid31.active)then
   c.nextHit=now+.5
   self:area231(s,e,c.position,165,'BREATH',c.target,c)
   return
  end
  if not valid(c.target)then return end
  c.nextHit=now+.5
  if not Z.identity186.enemy186(s,e,c.target,valid)then return end
  local q=c.target:K2_GetActorLocation()
  local z=q.Z-c.target.CapsuleComponent:GetScaledCapsuleHalfHeight()
  for i=1,7 do
   local f=c.path[i]
   if c.active[i] and math.abs(z-f.Z)<170 and (q.X-f.X)^2+(q.Y-f.Y)^2<165^2 then
    self:damage(s,e,c.target,f,q,10,'BREATH')
    return
   end
  end
 end

 function B:cloud210(s,e,now)
  local c=s.bossD and s.bossD.breathCloud210
  if not c or now<c.due then return end
  if now>=c.stop then s.bossD.breathCloud210=nil;return end
  c.due=now+.1
  if c.path then self:plume213(s,e,c,now);return end
  for i=1,4 do
   local a=math.random()*math.pi*2;local r=math.sqrt(math.random())*385
   emit(s,e,'dragon_breath',vec(c.p.X+r*math.cos(a),c.p.Y+r*math.sin(a),c.p.Z+10),now,.65,.29,55)
  end
 end
 function B:reset210()pool={};playing=0;pending={};sequences={};loaded={}end
 function B:blocked(s,e,p,q,target)
  local hit={};local c={R=0,G=0,B=0,A=0}
  local function trace()return _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),s.host,p,q,0,false,{s.host,target,e.player},0,hit,true,c,c,0)end
  local blocked=T.measure('boss:los',trace)
  if blocked and valid(target)then local comp=hit.Component and hit.Component:Get();local actor=valid(comp)and comp:GetOwner();if valid(actor)and actor:GetAddress()==target:GetAddress()then blocked=false end end
  return blocked,hit
 end
 
 function B:knock(target,p,q)
  local dx,dy=q.X-p.X,q.Y-p.Y;local n=math.max(1,math.sqrt(dx*dx+dy*dy))
  pcall(function()target:LaunchCharacter(vec(dx/n*900,dy/n*900,450),true,true)end)
 end
 function B:damage(s,e,target,p,q,power,kind)
  if not self:alive(target,e)or not self:alive(s.host,e)then return false end
  if self:blocked(s,e,p,q,target)then self:event('OCCLUDED',s,{attack=kind});return false end
  return Z.bossFA:hit(s,e,target,q,kind)
 end
 function B:skull(s,e,q,now,blue)
  s.cast186=now
  local g=s.bossD;local p
  g.head=(g.head or 0)%3+1;local names={'center_head','right_head','left_head'}
  if s.rig263 and valid(s.body251)then
   local bone=s.kind=='enderdragon' and 'jaw' or names[g.head]
   if bone then p=v(s.body251:GetSocketLocation(UE.FindOrAddFName(bone)))end
  end
  for i,d in ipairs(s.models)do if d.name==(s.kind=='enderdragon'and'jaw'or names[g.head])and valid(s.parts[i])then
   p=v(s.parts[i]:K2_GetComponentLocation());break
  end end
  p=p or v(s.host:K2_GetActorLocation());local n=math.max(1,dist(p,q));local dir=vec((q.X-p.X)/n,(q.Y-p.Y)/n,(q.Z-p.Z)/n)
  local shot
  for _,x in ipairs(g.projectiles)do if not x.active then shot=x;break end end
  if not shot then if #g.projectiles>=3 then return end;shot={};g.projectiles[#g.projectiles+1]=shot end
  local dragon=s.kind=='enderdragon'
  if dragon then sprite(e,p,shot)
  elseif not valid(shot.actor)then
   shot.head230=nil;shot.size230=nil
   shot.actor=self:actor(e,p,'SM_WitherSkullD')
   shot.mid210=bind(shot.actor:GetComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent')))
   shot.frame210=nil
  end
  local shown
  if dragon then shown=paint(shot,request('dragon'),1)
  else

   local c=shot.actor:GetComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'))
   if not valid(shot.head230)then
    for i,m in ipairs(s.models)do
     if m.name=='center_head'and (s.rig263 or valid(s.parts[i]))then
      local mesh=s.rig263 and Z:asset(m.mesh) or s.parts[i].StaticMesh
      if valid(mesh)and valid(mesh:GetMaterial(0))then
       c:SetStaticMesh(mesh);shot.head230=mesh:GetMaterial(0)
       shot.size230=.45/(m.scaleMC or 1.6)
      end
      break
     end
    end
   end
   if valid(shot.head230)and not blue then
    c:SetMaterial(0,shot.head230);shown=true
   else
    if not valid(shot.mid210)then shot.mid210=bind(c);shot.frame210=nil end
    c:SetMaterial(0,shot.mid210)
    shown=paint(shot,request(blue and 'blue'or 'skull'),1)
    if not shown and valid(shot.head230)then c:SetMaterial(0,shot.head230);shown=true end
   end
  end
  _G.MC_OUT_K('K2_SetActorLocation',shot.actor,p,false,ignoredHitJ(),true)
  local rot=dragon and e.controller.PlayerCameraManager:GetCameraRotation()or{Pitch=math.deg(math.atan(dir.Z,math.sqrt(dir.X^2+dir.Y^2))),Yaw=math.deg(math.atan(dir.Y,dir.X)),Roll=0}
  shot.actor:K2_SetActorRotation(rot,false);shot.actor:SetActorHiddenInGame(not shown)
  if blue and s.owned108 and not s.solo186 and s.kind=='wither' and g.until186 and not g.riddenFA then
   g.until186=math.max(g.until186,now+2.65);g.nextAttack=g.until186+1
  end
  shot.active=true;shot.p=p;shot.dir=dir;shot.at=now;shot.born=now;shot.target=g.target;shot.blueFA=blue==true;shot.dragonFA=dragon
  shot.large297=s.kind=='wither' and not (UE.raid31 and UE.raid31.active)
  local size=(shot.size230 or 1)*(shot.large297 and 2 or 1)
  shot.actor:SetActorScale3D(dragon and vec(.0001,1,1)or vec(size,size,size))
  self:event(dragon and'FIREBALL_LAUNCH'or blue and'BLUE_SKULL_LAUNCH'or'SKULL_LAUNCH',s,{head=g.head,from=p,aim=v(q),visible=shown==true});ctx.sound:play(dragon and'entity.enderdragon.shoot'or'entity.wither.shoot',p,1,e)
 end
 function B:projectiles(s,e,now)
  local g=s.bossD
  local volley=g.volley230
  if volley and now>=volley.at then
   if not Z.identity186.on230(s,1)or (volley.target and not Z.identity186.enemy186(s,e,volley.target,valid))then g.volley230=nil
   else
    local prior=g.target;g.target=volley.target
    self:skull(s,e,volley.target and volley.target:K2_GetActorLocation()or volley.aim,now,false)
    g.target=prior;volley.at=now+.22;volley.left=volley.left-1
    if volley.left<=0 then g.volley230=nil end
   end
  end
  for _,shot in ipairs(g.projectiles)do if shot.active then
   if(shot.target and not self:alive(shot.target,e))or now-shot.born>6 then shot.active=false;shot.actor:SetActorHiddenInGame(true)
   else
    local dt=math.min(.2,math.max(0,now-shot.at));shot.at=now;local p=shot.p;local speed=(shot.blueFA and 600 or shot.dragonFA and 900 or 1100)*(shot.large297 and 2 or 1);local q=vec(p.X+shot.dir.X*speed*dt,p.Y+shot.dir.Y*speed*dt,p.Z+shot.dir.Z*speed*dt)
    local blocked,hit=self:blocked(s,e,p,q,shot.target);local t=shot.target and shot.target:K2_GetActorLocation()or q;local dx,dy,dz=q.X-p.X,q.Y-p.Y,q.Z-p.Z;local n=dx*dx+dy*dy+dz*dz
    local f=math.max(0,math.min(1,((t.X-p.X)*dx+(t.Y-p.Y)*dy+(t.Z-p.Z)*dz)/math.max(1,n)));local near=vec(p.X+f*dx,p.Y+f*dy,p.Z+f*dz)
    local touch=shot.target and dist(near,t)<(shot.large297 and 170 or 85)
    if blocked or touch then
     local impact=blocked and v(hit.ImpactPoint)or near;shot.active=false;shot.actor:SetActorHiddenInGame(true);if not shot.dragonFA then self:fx(s,e,impact,false,now,.5)end
     if shot.dragonFA then
      local cloud=self:floor213(s,e,impact,shot.target) or v(impact)
      if not (UE.raid31 and UE.raid31.active)then self:area231(s,e,impact,385,'FIREBALL',shot.target)end
      g.cloud={position=cloud,untilAt=now+10,nextHit=now+.5,target=shot.target};self:fx(s,e,cloud,true,now,10);self:event('ACID_CLOUD',s,{position=cloud,seconds=10})
     elseif shot.target and dist(impact,t)<(shot.blueFA and 300 or 180)then self:damage(s,e,shot.target,impact,t,30,shot.blueFA and'BLUE_SKULL'or'SKULL')end
     self:event('SKULL_IMPACT',s,{blocked=blocked,position=impact})
    else shot.p=q;_G.MC_OUT_K('K2_SetActorLocation',shot.actor,q,false,ignoredHitJ(),true)
     if shot.dragonFA then shot.actor:K2_SetActorRotation(e.controller.PlayerCameraManager:GetCameraRotation(),false)end
     emit(s,e,shot.dragonFA and'dragon_breath'or'smoke',p,now,.42,.24,20)
    end
   end
  end end
 end

function B:drop186(s,e,target,now,ridden)
 if now<(s.diveReady231 or 0)or s.kind~='enderdragon'or s.dive186 or not Z.identity186.enemy186(s,e,target,valid)then return false end
 local q=v(target:K2_GetActorLocation())
 local p=s.host:K2_GetActorLocation()
 if dist(q,p)>3900 or self:blocked(s,e,p,q,target)then return false end
 local high=vec(q.X,q.Y,q.Z+3000)
 if self:blocked(s,e,q,high,target)then return false end
 if not (UE.raid31 and UE.raid31.active)then s.diveReady231=now+24 end
 s.dive186={at=now,heading231=s.x4 and s.x4.yaw229 or s.rootYawT,point=q,high=high,target=target,address=target:GetAddress(),epoch=T.epoch,ride=ridden==true}
 self:event('DIVE_START',s,{ridden=ridden==true})
 return true
end
function B:update186(s,e,now)
 local d=s.dive186
 if not d then return end
 local a=d.target
 if d.epoch~=T.epoch or not valid(s.host)or s.deadAt or s.capturing or s.recall108 or s.signature186==false
  or not self:alive(s.host,e)or (not (d.done and s.party267) and (not Z.identity186.enemy186(s,e,a,valid)or a:GetAddress()~=d.address))
  or d.ride~=Z.identity186.riding186(s,e,UE,valid)then s.dive186=nil;return end
 local age=now-d.at
 if age>=2.15 or age<0 then s.dive186=nil;return end
 if age>=1.04 and not d.done then
  d.done=true
  local q=a:K2_GetActorLocation()
  if not (UE.raid31 and UE.raid31.active)then
   if age<1.65 and dist(s.host:K2_GetActorLocation(),d.point)<4500 and not self:blocked(s,e,d.high,d.point,a)then
    d.hit=self:area231(s,e,d.point,550,'DIVE',a)
    ctx.sound:play('entity.enderdragon.growl',d.point,.85,e)
   end
  elseif age<1.39 and dist(q,d.point)<=400 and dist(s.host:K2_GetActorLocation(),q)<4500 and not self:blocked(s,e,d.high,d.point,a)then
   d.hit=self:damage(s,e,a,d.high,q,35,'CHARGE')~=false
   ctx.sound:play('entity.enderdragon.growl',q,.85,e)
  end
  self:event('DIVE_IMPACT',s,{connected=d.hit==true})
 end
end
 function B:armor291(s,ratio)
   local armored=ratio<=.5
   if s.armorE~=armored then

    if armored and not s.armorMaterialsRetainedOA then
     for _,mid in pairs(s.x4 and s.x4.materials or{})do ctx.retain(mid)end
     s.armorMaterialsRetainedOA=true
    end
    s.armorE=armored;s.normalMaterial105=armored and Z:asset('/Game/MinecraftBossE/M_WitherArmorE.M_WitherArmorE')or nil
    if s.rig263 then s.body251:SetMaterial(0,s.normalMaterial105 or s.rig263.mids[1])else
    for i,m in ipairs(s.models)do if m.mesh then local c=s.parts[i];c:SetMaterial(0,s.normalMaterial105 or(s.x4 and s.x4.materials[i])or(s.seatPartI==i and s.seatMaterialI)or c.StaticMesh:GetMaterial(0))end end
    end
    self:event('ARMOR',s,{enabled=armored,ratio=ratio})
   end
 end
function B:cast291(s,e,target,now,i)
 if s.kind=='wither' and i~=1 and i~=2 then return end
 local g=self:state(s,now)
 if g.epoch~=T.epoch or g.riddenFA then return end
 local q=v(target:K2_GetActorLocation())
 g.target=target;g.phaseAt=now;g.phase='CIRCLE';g.until186=nil
 self.active=s;self.engagedF[s.address]=s
 if s.kind=='enderdragon' then
  if i==1 then self:skull(s,e,q,now)
  elseif i==2 then
   if self:drop186(s,e,target,now,false)then
    g.phase='CHARGE';ctx.sound:play('entity.enderdragon.growl',s.host:K2_GetActorLocation(),1,e)
   end
  elseif self:sweep213(s,e,q,target,now,4)then g.breath208=now;g.phase='BREATH' end
 else
  self:skull(s,e,q,now,i==2)
  if i==1 then g.volley230={at=now+.22,left=2,target=target,aim=q}end
 end
 g.shot326=nil
 if s.species=='MC_Wither' and s.main291 and not s.owned108 and (i==1 or i==2) and not (UE.raid31 and UE.raid31.active)then
  local a=valid(s.action) and s.action:GetCurrentAction()
  g.shot326={at=now,target=target:GetAddress(),tries=0,obj=valid(a) and a:GetAddress(),
   name=valid(a) and a:GetClass():GetFullName(),release=valid(a) and a.Elapsed291 or 0}
 end
 self:event('CAST291',s,{slot=i,target=target:GetAddress()})
end
function B:native291(s,e,now)
 if s.recall108 or s.deadAt or s.capturing or s.peace267 or not self:alive(s.host,e) or s.host.bHidden then
  if s.bossD then self:clear(s)end
  return
 end
 local g=s.bossD
 if g and (g.riddenFA or g.epoch~=T.epoch)then self:clear(s);s.rideFA=nil;return end
 if s.dive186 then self:update186(s,e,now)end
 self:cloud210(s,e,now)
 if s.kind=='wither' then
  local ratio=s.parameter:GetHP().Value/math.max(1,s.parameter:GetMaxHP().Value)
  self:armor291(s,ratio)
 end
 if not g then return end
 Z.bossFA:dot(s,e,now)
 self:projectiles(s,e,now)
 if g.cloud then self:cloudTick231(s,e,g.cloud,now)end
 if g.phase=='CHARGE' and not s.dive186 or g.phase=='BREATH' and not g.cloud then g.phase='CIRCLE' end
end

 function B:tick(s,e,now)
  if not s.definition.bossD then return end

  if s.main291 and not (UE.raid31 and UE.raid31.active)and not Z.identity186.riding186(s,e,UE,valid)then
   self:native291(s,e,now);return
  end
  if s.owned108 and s.signature186~=true then s.rideFA=nil;s.dive186=nil;self:clear(s);return end
  local seq=s.wardenC or s.bossD
  if s.owned108 and seq and seq.until186 and now>=seq.until186 and not s.dive186 then
   if (s.solo186 or Z:hold267(s,e,seq.target,now) or (s.party267 and seq.cloud)) and not s.recall108 and not seq.riddenFA and not (UE.raid31 and UE.raid31.active)
    and ((s.party267 and seq.cloud) or Z.identity186.enemy186(s,e,seq.target,valid))then seq.until186=now+3.5
   else self:clear(s);return end
  end
  if s.dive186 then self:update186(s,e,now)end
  self:cloud210(s,e,now)
  if Z.identity186.riding186(s,e,UE,valid) then
   if s.bossD and not s.bossD.riddenFA then s.bossD.mode=s.host.CharacterMovement.MovementMode;self:clear(s)end
   Z.bossFA:ride(s,e,now)
   local g=s.bossD;if g then
    self:projectiles(s,e,now);Z.bossFA:dot(s,e,now)
    local cloud=g.cloud
    if cloud then
     if not (UE.raid31 and UE.raid31.active)then self:cloudTick231(s,e,cloud,now)
     elseif cloud.path then self:tickSweep213(s,e,cloud,now) elseif now>=cloud.untilAt then g.cloud=nil
     elseif valid(cloud.target)and now>=cloud.nextHit then
      cloud.nextHit=now+.5;local q=cloud.target:K2_GetActorLocation()
      if dist(q,cloud.position)<400 then self:damage(s,e,cloud.target,cloud.position,q,10,'BREATH')end
     end
    end
   end
   return
  end
  if not self:alive(s.host,e)or not s.host:GetActiveActorFlag()or s.host.bHidden or s.recall108 or s.fixtureD then self:clear(s);return end
  if s.bossD and s.bossD.riddenFA then self:clear(s);s.rideFA=nil end
  s.rideFA=nil;if s.owned108 and not s.bossD then return end
  local g=self:state(s,now);if g.epoch~=T.epoch then self:clear(s);return end
  Z.bossFA:dot(s,e,now)
  local p=s.host:K2_GetActorLocation();local owned=s.owned108
  if valid(g.target)and(not Z.identity186.enemy186(s,e,g.target,valid)or dist(p,g.target:K2_GetActorLocation())>4800)then g.target=nil;if not s.party267 then g.cloud=nil end end
  if not valid(g.target)and not owned and self:alive(e.player,e)and dist(p,e.player:K2_GetActorLocation())<3000 then self:engage(s,e.player,now)end
  if owned and not valid(g.target)then
   if s.party267 and (g.cloud or s.dive186) then
    self:projectiles(s,e,now)
    if g.cloud then self:cloudTick231(s,e,g.cloud,now) end
    return
   end
   self:clear(s);return
  end
  self:projectiles(s,e,now)
  local target=g.target;local q=valid(target)and target:K2_GetActorLocation()or nil
  local ac=s.host:GetActionComponent();local action=valid(ac)and ac:GetCurrentActionType(false)or 0
  if action==3 or action==7 or action==8 or action==9 then return end
  local dragon=s.kind=='enderdragon';local destination
  local ratio=s.parameter:GetHP().Value/math.max(1,s.parameter:GetMaxHP().Value)
  if not dragon then
   local armored=ratio<=.5
   if s.armorE~=armored then

    if armored and not s.armorMaterialsRetainedOA then
     for _,mid in pairs(s.x4 and s.x4.materials or{})do ctx.retain(mid)end
     s.armorMaterialsRetainedOA=true
    end
    s.armorE=armored;s.normalMaterial105=armored and Z:asset('/Game/MinecraftBossE/M_WitherArmorE.M_WitherArmorE')or nil
    if s.rig263 then s.body251:SetMaterial(0,s.normalMaterial105 or s.rig263.mids[1])else
    for i,m in ipairs(s.models)do if m.mesh then local c=s.parts[i];c:SetMaterial(0,s.normalMaterial105 or(s.x4 and s.x4.materials[i])or(s.seatPartI==i and s.seatMaterialI)or c.StaticMesh:GetMaterial(0))end end
    end
    self:event('ARMOR',s,{enabled=armored,ratio=ratio})
   end
  end
  if dragon and not owned and ratio<=.3 and not s.dive186 then
   if g.phase~='PERCH'then
    g.phase='PERCH';g.phaseAt=now;g.cloud=nil;g.perchIndex=1;g.perchProbe=1;g.perchStage=nil;g.perchFloor=nil;g.landedFA=nil
    self:stop210(s)
    self:event('WEAKENED_DESCENT',s,{ratio=ratio,home=g.home})
   end
   if not g.perch and now>=(g.perchProbeAt or 0)then
    g.perchProbeAt=now+.1;local center=g.home;local offset=perchE.offsets[g.perchProbe]
    local x,y=center.X+offset[1],center.Y+offset[2]
    local hit={};local c={R=0,G=0,B=0,A=0}
    if _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,vec(x,y,center.Z+2400),vec(x,y,center.Z-6000),0,false,{s.host,e.player},0,hit,true,c,c,0)and hit.ImpactNormal.Z>.75 then
     g.perchFloor=math.max(g.perchFloor or hit.ImpactPoint.Z,hit.ImpactPoint.Z);g.perchProbe=g.perchProbe+1
     if g.perchProbe>#perchE.offsets then
      g.perch=vec(center.X,center.Y,g.perchFloor+s.capsule:GetScaledCapsuleHalfHeight()+55)
      self:event('PERCH_READY',s,{position=g.perch,floor=vec(center.X,center.Y,g.perchFloor),footprintProbes=#perchE.offsets})
     end
    else
     g.perchIndex=g.perchIndex%#perchE.candidates+1;g.perchProbe=1;g.perchFloor=nil;g.perchProbeAt=now+1
    end
   end
   destination=perchE.destination(g,p)
   if g.cloud then self:tickSweep213(s,e,g.cloud,now)end
   if g.perch and dist(p,g.perch)<180 and q and now>=(g.perchBreathFA or 0)then
    g.perchBreathFA=now+1.8
    if dist(p,q)<950 then self:sweep213(s,e,q,target,now,1.8)end
    self:event('PERCH_BREATH',s,{position=v(q)})
   end
  elseif dragon then
   if g.phase=='PERCH'then g.phase='CIRCLE';g.phaseAt=now;g.perch=nil;g.perchStage=nil end

   local age=now-g.phaseAt
   local on=Z.identity186.on230
   local ready231=on(s,2)and now>=(s.diveReady231 or 0)
   if q and g.phase=='CIRCLE'and age>=3 and ready231 then g.phase='CHARGE';g.phaseAt=now;age=0;g.chargeAim=vec(q.X,q.Y,q.Z+70);g.chargeHit=false;g.cross273=nil;g.diving186=self:drop186(s,e,target,now,false);self:event('CHARGE',s,{aim=g.chargeAim});ctx.sound:play('entity.enderdragon.growl',p,1,e)
   elseif (g.phase=='CHARGE'and not (s.party267 and s.dive186) and(age>=2.6 or g.chargeHit and age>=.8))or (q and g.phase=='CIRCLE'and age>=3 and not ready231)then
    if not on(s,3)then g.phase='CIRCLE';g.phaseAt=now;g.strafeShot=nil
    else
    g.phase='BREATH';g.phaseAt=now;g.breath208=now
    if q then
     if self:sweep213(s,e,q,target,now,4)then
      if owned then g.until186=now+4 end
     elseif on(s,1)then self:skull(s,e,q,now)end
     self:event('BREATH',s,{position=v(q)})
    end
    end
   elseif g.phase=='BREATH'and age>=(owned and 4 or 2.4) then g.phase='CIRCLE';g.phaseAt=now;g.strafeShot=nil end
   if q and on(s,1)and g.phase=='CIRCLE'and now-g.phaseAt>=1.5 and not g.strafeShot then g.strafeShot=true;self:skull(s,e,q,now);self:event('STRAFE_FIREBALL',s,{position=v(q)})end
   
   if g.phase=='CHARGE'and q and age<1.8 then g.chargeAim=vec(q.X,q.Y,q.Z+70)end
   if g.phase=='CHARGE'and g.diving186 then destination=v(p)
   elseif g.phase=='CHARGE'and g.chargeAim then destination=g.chargeAim
    if q and not g.chargeHit then
     local contact=dist(p,q)<650
     if s.owned108 and not (UE.raid31 and UE.raid31.active)then
      if not g.cross273 or g.cross273.target~=target:GetAddress()then g.cross273={target=target:GetAddress()}end
      contact=Z.bossFA:cross273(g.cross273,p,q,now,650,650)
     end
     if contact then g.chargeHit=true;if self:damage(s,e,target,p,q,35,'CHARGE')~=false then self:knock(target,p,q)end end
    end
   elseif g.phase=='BREATH'and q and UE.raid31 and UE.raid31.active then destination=vec(q.X-500,q.Y,q.Z+650)
   else local center=q or g.home;local a=(now-g.born)*.36
    if not (UE.raid31 and UE.raid31.active)then
     local dx,dy=p.X-center.X,p.Y-center.Y
     if dx*dx+dy*dy>22500 then g.radial229=math.atan(dy,dx)end
     a=(g.radial229 or math.rad(s.host:K2_GetActorRotation().Yaw))+.57
    end
    destination=vec(center.X+math.cos(a)*1600,center.Y+math.sin(a)*1600,center.Z+850)end
   local cloud=g.cloud
   if cloud then
    if not (UE.raid31 and UE.raid31.active)then self:cloudTick231(s,e,cloud,now)
    elseif cloud.path then self:tickSweep213(s,e,cloud,now) elseif now>=cloud.untilAt then g.cloud=nil
    elseif q and now>=cloud.nextHit then cloud.nextHit=now+.5;if dist(q,cloud.position)<380 then self:damage(s,e,target,vec(cloud.position.X,cloud.position.Y,cloud.position.Z+30),q,10,'BREATH')end end
   end
   if not s.dive186 and q and dist(p,q)<650 and now>=(g.wingAtFA or 0)then g.wingAtFA=now+2;self:damage(s,e,target,p,q,10,'WING')end
  else
   if q then
    local a=math.atan(p.Y-q.Y,p.X-q.X);destination=vec(q.X+math.cos(a)*1150,q.Y+math.sin(a)*1150,q.Z+430)
    local on=Z.identity186.on230
    if now>=g.nextAttack then
     if UE.raid31 and UE.raid31.active then g.nextAttack=now+2.8;self:skull(s,e,q,now,(g.head or 0)%3==2)
     else
      local blue=on(s,2)and (not on(s,1)or g.blueNext230)
      g.nextAttack=now+(blue and 1.3 or 1.55)
      if blue then self:skull(s,e,q,now,true);g.blueNext230=false
      elseif on(s,1)then
       self:skull(s,e,q,now,false);g.blueNext230=true
       g.volley230={at=now+.22,left=2,target=target,aim=v(q)}
      end
     end
    end
   else local a=(now-g.born)*.24;destination=vec(g.home.X+math.cos(a)*350,g.home.Y+math.sin(a)*350,g.home.Z+120)end
  end
  local glide229=dragon and not (UE.raid31 and UE.raid31.active)
  if glide229 and not s.dive186 then
   local face=g.phase=='PERCH'and q or destination
   local dx,dy=face.X-p.X,face.Y-p.Y
   if not g.at229 or now-g.at229>.6 then turn229(g,s.host:K2_GetActorRotation().Yaw,now,90)end
   if dx*dx+dy*dy>6400 then
    local yaw=turn229(g,math.deg(math.atan(dy,dx)),now,g.phase=='CHARGE'and 115 or 76)
    local rot={Pitch=0,Yaw=(yaw+180)%360-180,Roll=0}
    if valid(g.controller)then g.controller:SetControlRotation(rot)end
    s.host:K2_SetActorRotation(rot,false)
   end
  end
  if now>=g.steerAt then
   g.steerAt=now+.45;local ai=s.host:GetController()
   if valid(ai)then
    g.controller=ai;ai:WaitForSeconds(2)
    if dragon and g.phase=='PERCH'and g.perchStage=='DESCEND'and g.perch then
     local error=p.Z-g.perch.Z;local horizontal=(p.X-g.perch.X)^2+(p.Y-g.perch.Y)^2
     if not g.landedFA and math.abs(error)<450 and horizontal<180^2 then g.landedFA=true;self:event('PERCH_LAND',s,{position=v(p),nativeWalking=true})end
     local impulse=not g.landedFA and perchE.descentImpulse(error)or 0
     if impulse<0 then s.host.CharacterMovement:AddImpulse({X=0,Y=0,Z=impulse},true)end
    end
    s.host.CharacterMovement:SetMovementMode(dragon and g.phase=='PERCH'and g.landedFA and 1 or 5,0)
    
    s.host.CharacterMovement.MaxFlySpeed=dragon and(g.phase=='CHARGE'and 1600 or g.phase=='PERCH'and(g.perchStage=='DESCEND'and 250 or 700)or 750)or(g.dashUntilFA and now<g.dashUntilFA and 1400 or 400)
    local face=q or destination;local yaw=math.deg(math.atan(face.Y-p.Y,face.X-p.X));if dragon and not s.dive186 and g.phase~='BREATH'and g.phase~='PERCH'then yaw=math.deg(math.atan(destination.Y-p.Y,destination.X-p.X))end
    if not glide229 then ai:SetControlRotation({Pitch=0,Yaw=yaw,Roll=0});s.host:K2_SetActorRotation({Pitch=0,Yaw=yaw,Roll=0},true)end
    if s.dive186 or g.phase=='PERCH'and dist(p,destination)<65 then s.host.CharacterMovement:StopMovementImmediately();ai:StopMovement()
    else ai:PalMoveToLocation(destination,g.phase=='PERCH'and 25 or 80,false,false,false,false,nil,false)end
   end
  end
  if now>=(g.sampleAt or 0)then
   g.sampleAt=now+.5;g.rows=g.rows or{};g.rows[#g.rows+1]={at=now,position=v(p),mode=s.host.CharacterMovement.MovementMode,phase=g.phase,target=q and v(q),hp=s.parameter:GetHP().Value}
   if #g.rows>120 then table.remove(g.rows,1)end
  end
 end
 function B:animate(s,now)
  if s.deadAt or s.capturing then return end
  local g=s.bossD;local yaw=s.host:K2_GetActorRotation().Yaw;local target=g and g.target;local ty,tp
  if valid(target)then local p,q=s.host:K2_GetActorLocation(),target:K2_GetActorLocation();ty=math.deg(math.atan(q.Y-p.Y,q.X-p.X));tp=math.deg(math.atan(q.Z-p.Z,math.sqrt((q.X-p.X)^2+(q.Y-p.Y)^2)))end
  s.bossHistoryD=s.bossHistoryD or{};local h=s.bossHistoryD;h[#h+1]=yaw;if #h>32 then table.remove(h,1)end
  local poses,bob=motion.frame(s.kind,s.models,now,s.bornAt,yaw,ty,tp,h)
  posesE.queue(s,poses,-s.capsule:GetUnscaledCapsuleHalfHeight()+bob)
 end
 function B:flush()
  local used=0;local n=#Z.slots;if n==0 then return end
  self.flushCursor=(self.flushCursor or 0)%n+1
  for j=0,n-1 do local s=Z.slots[(self.flushCursor+j-1)%n+1]
   if s.host and s.definition and s.definition.bossD and not s.deadAt and not s.capturing and not s.recall108 then
    used=used+posesE.flush(s,posesE.limit-used);if used>=posesE.limit then break end
   end
  end
  self.writeStats.frames=self.writeStats.frames+1;self.writeStats.total=self.writeStats.total+used;self.writeStats.max=math.max(self.writeStats.max,used)
 end
 function B:ui(e,ns,U,unit,enabled)
  barsF.render(self.engagedF,e,ns,U,unit,enabled)
 end
 T.onEpoch('bossD',function()B:reset210();B.events={};B.active=nil;B.engagedF={};B.writeStats={frames=0,total=0,max=0}end)
 return B
end
