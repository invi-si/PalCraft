-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local UE,valid=ctx.UE,ctx.valid
 local T=dofile(ctx.base..'/timers.lua');local D=dofile(ctx.base..'/slice_x8_data.lua')
 local S={npcs={},input=false};local support=dofile(ctx.base..'/placement109.lua')(UE,ctx.log)
 local function tf(p)return{Rotation={X=0,Y=0,Z=0,W=1},Translation=p or{X=0,Y=0,Z=0},Scale3D={X=1,Y=1,Z=1}}end
 local function asset(path)
  local a=UE.Object(path);if not valid(a)then local package,name=path:match('^(.*)%.([^%.]+)$');a=UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(package),AssetName=UE.FindOrAddFName(name)})end
  assert(valid(a),'X8 asset missing '..path);ctx.retain(a);return a
 end
 local function from(a,p)return math.sqrt((a.X-p.X)^2+(a.Y-p.Y)^2+(a.Z-p.Z-90)^2)end
 local function distance(e,p)return from(e.player:K2_GetActorLocation(),p)end
 local function ownedActor(e,key,p)
  local tag=UE.FindOrAddFName('MCX8_'..key);local found={};local g=UE.Object('/Script/Engine.Default__GameplayStatics')
  _G.MC_OUT_K('GetAllActorsWithTag',g,e.player,tag,found)
  local result
  for _,v in ipairs(found)do local a=v:get();if valid(a)then local w=a:GetWorld();if valid(w)and w:GetAddress()==e.world:GetAddress()then assert(not result,'Duplicate X8 actor '..key);result=a end end end
  if result then return result,false end
  local transform=tf(p);local a=g:BeginDeferredActorSpawnFromClass(e.world,UE.Object('/Script/Engine.Actor'),transform,1,nil)
  assert(valid(a));a=g:FinishSpawningActor(a,transform);assert(valid(a));a.Tags={tag};a:SetActorHiddenInGame(true);a:SetActorEnableCollision(false)
  local root=a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);assert(valid(root));root:SetMobility(2)
  assert(_G.MC_OUT_K('K2_SetActorLocation',a,p,false,{},true));return a,true
 end
 local function floor(e,key,p)
  return support:streamed(key,p,200,function()
   local hit={};local color={R=0,G=0,B=0,A=0}
   local ok=_G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,{X=p.X,Y=p.Y,Z=p.Z+40},{X=p.X,Y=p.Y,Z=p.Z-40},0,false,{e.player},0,hit,true,color,color,0)
   local c=ok and hit.Component:Get()or nil
   if valid(c)and ctx.island:owned(c:GetOwner())and hit.ImpactNormal.Z>.65 and math.abs(hit.ImpactPoint.Z-p.Z)<8 then return hit.ImpactPoint.Z end
  end)
 end

 local specs={{name="Alex",bp="/Game/Merchant309/BP_TradeAlex.BP_TradeAlex_C",mesh="/Game/MinecraftTask70/SK_MC70AlexBody.SK_MC70AlexBody",id="MC_Alex_IslandVendor",skin="textures/entity/player/wide/alex.png",island="plains",yaw=-90,position={arrivalOffsets={{400,1200},{800,1200},{1100,1400}}},stock="MC_Alex_Stock"},{name="Bram",bp="/Game/Merchant309/BP_TradeBram.BP_TradeBram_C",mesh="/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody",id="MC_Bram_IslandVendor",skin="bram.png",island="plains",yaw=90,position={X=-338700.0,Z=-1500,Y=309500.0},stock="MC_Bram_Stock"},{name="Rina",bp="/Game/Merchant309/BP_TradeRina.BP_TradeRina_C",mesh="/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody",id="MC_Rina_IslandVendor",skin="rina.png",island="plains",yaw=90,position={X=-341000.0,Z=-1500,Y=304200.0},stock="MC_Rina_Stock"},{name="Nara",bp="/Game/Merchant309/BP_TradeNara.BP_TradeNara_C",mesh="/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody",id="MC_Nara_IslandVendor",skin="bram.png",island="desert",yaw=-90,position={X=-477750,Z=-1500,Y=387050},stock="MC_Nara_Stock"},{name="Koa",bp="/Game/Merchant309/BP_TradeKoa.BP_TradeKoa_C",mesh="/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody",id="MC_Koa_JungleVendor",skin="bram.png",island="jungle",yaw=-90,position={X=-408950,Z=-1300,Y=390150},stock="MC_Koa_Stock"},{name="Iris",bp="/Game/Merchant309/BP_TradeIris.BP_TradeIris_C",mesh="/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody",id="MC_Iris_IslandVendor",skin="rina.png",island="mushroom",yaw=-90,position={X=-409650,Z=-1200,Y=307150},stock="MC_Iris_Stock"}}
 function S:inRange()return false end
 
 local proof311='Alex/311/graph/23f3a49d6f704c37927b265a'
 local proofFile311=ctx.base..'/merchant311.verified'
 local function read311()
  local f=io.open(proofFile311,'rb')
  if not f then return false end
  local ok=f:read(120)==proof311;f:close();return ok
 end
 local loaded311,approved311=pcall(read311)
 approved311=loaded311 and approved311
 local function approve311()
  if approved311 then return end
  approved311=true
  local ok,done=pcall(function()
   local f=io.open(proofFile311,'wb');if not f then return false end
   local written=f:write(proof311);return f:close() and written~=nil
  end)
  ctx.log('MC311 Alex validated, enabled fleet persisted='..tostring(ok and done or false))
 end
 local assets311={}
 local function load311(path)
  if valid(assets311[path])then return assets311[path]end
  local ok,a=pcall(asset,path)
  if not ok or not valid(a)then
   local k=UE.GetKismetSystemLibrary()
   a=UE.Native109(k,'LoadAsset_Blocking',k:Conv_SoftObjectPathToSoftObjectReference(k:MakeSoftObjectPath(path)))
   assert(valid(a),'Missing merchant motion '..path);ctx.retain(a)
  end
  assets311[path]=a;return a
 end

 local function createMerchant(spec)
  local K={}
  local function log(msg)ctx.log('MC309 '..spec.name..' '..msg)end
  local function owned302(a)
   if not valid(a) or K.epoch~=ctx.epoch() then return false end
   local w=a:GetWorld()
   if not valid(w) or w:GetAddress()~=K.worldAddress or a:GetClass():GetAddress()~=K.class:GetAddress()then return false end
   local c=a.CharacterParameterComponent
   if not valid(c)then return false end
   local param=c:GetIndividualParameter()
   return valid(param) and param:GetCharacterID():ToString()==spec.id
  end
   local function unwrap302(value)
  local ok,a=pcall(function()return value:get()end)
  if ok then return a end
  return value
 end
 local function locate302(e)
  if valid(K.actor) and owned302(K.actor)then return K.actor end
  local list={}
  _G.MC_OUT_K('GetAllActorsOfClass',UE.Object('/Script/Engine.Default__GameplayStatics'),e.player,K.class,list)
  for _,value in ipairs(list)do
   local a=unwrap302(value)
   if owned302(a)then K.actor=a;return a end
  end
 end
 local function spawn302(e,n)
  K.class=asset(spec.bp)
  if locate302(e)then return end
  local tag=UE.FindOrAddFName('PC309_'..spec.name)
  local gs=UE.Object('/Script/Engine.Default__GameplayStatics')
  local found={}
  _G.MC_OUT_K('GetAllActorsWithTag',gs,e.player,tag,found)
  for _,value in ipairs(found)do
   local a=unwrap302(value)
   if valid(a) and a.CharaName:ToString()==spec.id then K.spawner=a;return end
  end
  local class=asset('/Game/Pal/Blueprint/Spawner/BP_MonoNPCSpawner.BP_MonoNPCSpawner_C')
  local t=tf({X=n.p.X,Y=n.p.Y,Z=n.p.Z+94})
  t.Rotation={X=0,Y=0,Z=math.sin(math.rad(n.facing)*.5),W=math.cos(math.rad(n.facing)*.5)}
  local a=gs:BeginDeferredActorSpawnFromClass(e.world,class,t,1,nil)
  assert(valid(a),'no spawner')
  K.spawner=a
  local ok,reason=pcall(function()
   local id=UE.FindOrAddFName(spec.id)
   local name=a.HumanName
   local structured=pcall(function()return name.Key:ToString()end)
   if structured then name.Key=id else a.HumanName=id end
   a.CharaName=id;a.Level=20;a.Tags={tag}
   assert(a.CharaName:ToString()==spec.id)
   assert((structured and a.HumanName.Key or a.HumanName):ToString()==spec.id)
   K.spawner=gs:FinishSpawningActor(a,t)
   assert(valid(K.spawner) and K.spawner.CharaName:ToString()==spec.id)
  end)
  if not ok then if valid(a)then a:K2_DestroyActor()end;error(reason)end
  log('native spawner ready')
 end

   local function restart308(body)
  local ok,why=pcall(function()
   body:SetAnimClass(asset('/Game/Koa307/AG_Koa.AG_Koa_C'))
  end)
  if not ok then log('restart unavailable '..tostring(why))end
 end
 local function wake307(body)
  body.bPauseAnims=false
  body.VisibilityBasedAnimTickOption=0
  if body.bNoSkeletonUpdate then body.bNoSkeletonUpdate=false end
  if body.bForceRefpose then body.bForceRefpose=false end
  body:SetComponentTickEnabled(true)
 end
 local function bindRecovery311(a,body,half)

  local c=a:AddComponentByClass(UE.Object('/Script/Engine.PoseableMeshComponent'),false,tf(),false)
  assert(valid(c))
  c:SetHiddenInGame(true,false);c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false)
  c:SetSkinnedAssetAndUpdate(asset(spec.mesh),true)
  _G.MC_OUT_K('K2_SetRelativeLocation',c,{X=0,Y=0,Z=-half},false,{},true)
  _G.MC_OUT_K('K2_SetRelativeRotation',c,{Pitch=0,Yaw=-90,Roll=0},false,{},true)
  assert(valid(K.tex305))
  dofile(ctx.base..'/steve_skin.lua')(ctx).apply(c,K.tex305,asset)
  local pose=dofile(ctx.base..'/alex_pose.lua')(ctx)
  pose:bind(c);pose:tick(0,0)
  K.pose307=pose
  body:SetHiddenInGame(true,false);c:SetHiddenInGame(false,false)
  log('same-actor pose recovery')
  return true
 end

 local function inspect307(a,body,half)
  local id=a:GetAddress()
  if K.poseOwner307~=id then
   K.poseOwner307=id;K.pose307=nil;K.bad307=0;K.good307=nil
   wake307(body)
   return
  end
  if K.pose307 and valid(K.pose307.mesh)then
   body:SetHiddenInGame(true,false)
   return true
  end
  local function down(side)
   local s=body:GetSocketLocation(UE.FindOrAddFName('upperarm_'..side))
   local h=body:GetSocketLocation(UE.FindOrAddFName('hand_'..side))
   local dz=s.Z-h.Z
   return dz>3 and dz*dz>((s.X-h.X)^2+(s.Y-h.Y)^2)
  end
  if down('r') and down('l')then
   if not K.good307 then log('arms down native')end
   K.bad307=0;K.good307=true;return
  end
  K.good307=false;K.bad307=K.bad307+1
  wake307(body)
  if K.bad307==1 then
   log('reference pose, restarting graph')
   restart308(body)
   return
  end
  return bindRecovery311(a,body,half)
 end
 local function sample311(body,side)
  local p=body:GetSocketLocation(UE.FindOrAddFName('upperarm_'..side))
  local x,y,z=p.X,p.Y,p.Z
  local h=body:GetSocketLocation(UE.FindOrAddFName('hand_'..side))
  local dx,dy,dz=h.X-x,h.Y-y,z-h.Z
  return dz,math.sqrt(dx*dx+dy*dy)
 end
 local function mode311(body)
  local a=body:GetAnimInstance()
  return valid(a) and a:GetFullName():match('^[^ ]+') or 'none'
 end
 local function start311(body,mode)
  local p={mode=mode,n=0,minL=math.huge,minR=math.huge,maxL=0,maxR=0}
  K.motion311=p
  local ok,reason=pcall(function()
   wake307(body)

   local flags,why=pcall(function()
    body.bOnlyAllowAutonomousTickPose=false
    body.bEnableUpdateRateOptimizations=false
    body.GlobalAnimRateScale=1
    local leader=body.LeaderPoseComponent
    if leader and valid(leader:Get())then body:SetLeaderPoseComponent(nil,true,false)end
   end)
   if not flags then log('MC311 optional tick setup '..tostring(why))end
   body:SetAnimClass(load311('/Game/Merchant311/AG_Island311.AG_Island311_C'))
   wake307(body)
   log('MC311 '..mode..' active='..mode311(body))
  end)
  if not ok then p.failed=true;log('MC311 '..mode..' unavailable '..tostring(reason))end
 end
 local function recover311(a,body,half)
  if not (K.pose307 and valid(K.pose307.mesh))then
   bindRecovery311(a,body,half)
  else
   K.pose307.mesh:SetHiddenInGame(false,false);body:SetHiddenInGame(true,false)
  end
 end
 local function inspect311(a,body,half)
  local id=a:GetAddress()
  if K.poseOwner307~=id then
   K.poseOwner307=id;K.motion311=nil;K.pose307=nil;K.good307=nil
  end
  local p=K.motion311
  if not p then start311(body,'graph');return end
  if p.mode=='backup'then return end
  if p.passed and p.next and os.clock()<p.next then return end
  local dz,l=sample311(body,'l')
  local rz,r=sample311(body,'r')
  local current=mode311(body)
  local expected=current=='AG_Island311_C'
  local down=dz>40 and rz>40 and l<16 and r<16 and dz<60 and rz<60
  if p.passed and expected and down then p.next=os.clock()+8;return end
  p.n=p.n+1
  local instance=body:GetAnimInstance()
  local clock=expected and valid(instance) and tonumber(instance.Elapsed311) or nil
  log(string.format('MC311 sample=%d class=%s time=%.3f drop=%.1f/%.1f offset=%.2f/%.2f',p.n,current,clock or -1,dz,rz,l,r))
  if down and expected and not p.failed then
   p.minL=math.min(p.minL,l);p.maxL=math.max(p.maxL,l)
   p.minR=math.min(p.minR,r);p.maxR=math.max(p.maxR,r)
   local travel=math.min(p.maxL-p.minL,p.maxR-p.minR)
   if p.n>=3 and travel>.35 then
    p.passed=true;p.next=os.clock()+8;K.good307=true
    if K.pose307 and valid(K.pose307.mesh)then K.pose307.mesh:SetHiddenInGame(true,false)end
    body:SetHiddenInGame(false,false)
    log(string.format('MC311 verified %s motion=%.2fcm',p.mode,travel))
    if spec.name=='Alex' and p.mode=='graph'then approve311()end
    return
   end
   if p.n<6 then return end
  end
  K.good307=nil
  K.motion311={mode='backup'}
  recover311(a,body,half)
  log('MC311 retained same-actor backup')
 end

  local function secure305(a,n)
     local m=a.CharacterMovement
  if valid(m) and (K.bound~=a:GetAddress() or m.MovementMode~=0) then
   m:StopMovementImmediately()
   m:DisableMovement()
  end
  a.bCanBeDamaged=false
  local param=a.CharacterParameterComponent:GetIndividualParameter()
  if not param:IsUncapturable()then param:SetUncapturable(true)end
  local p=a:K2_GetActorLocation()
  local half=a.CapsuleComponent:GetScaledCapsuleHalfHeight()
  local home={X=n.p.X,Y=n.p.Y,Z=n.p.Z+half}
  if (p.X-home.X)^2+(p.Y-home.Y)^2+(p.Z-home.Z)^2>5^2 then
   _G.MC_OUT_K('K2_SetActorLocation',a,home,false,{},true)
  end

   local body=a.MerchantBody309
   if not valid(body)then log('missing MerchantBody309');return end
   local id=a:GetAddress()
   if K.bound~=id then
    local tex=K.tex305
    if not valid(tex)then
     if spec.name=='Alex'then tex=UE.texRuntime:load(spec.skin,nil)
     else tex=UE.texRuntime:load(spec.skin,nil,{original=true,shop233=spec.name})end
     assert(valid(tex),'missing merchant texture '..spec.skin)
     ctx.retain(tex);K.tex305=tex
    end
    dofile(ctx.base..'/steve_skin.lua')(ctx).apply(body,tex,asset)
    _G.MC_OUT_K('K2_SetRelativeLocation',body,{X=0,Y=0,Z=-half},false,{},true)
    a.Mesh:SetHiddenInGame(true,true)
    body:SetHiddenInGame(false,false)
    K.bound=id;K.body=body;K.motion311=nil;K.poseError307=nil
    log('actor='..id..' uncapturable='..tostring(param:IsUncapturable()))
   end
   if not K.poseError307 then
    local pilot=approved311 or spec.name=='Alex'
    local ok,reason=pcall(pilot and inspect311 or inspect307,a,body,half)
    if not ok and pilot then
     log('MC311 measurement failed '..tostring(reason))
     K.motion311={mode='backup'};K.good307=nil
     ok,reason=pcall(recover311,a,body,half)
    end
    if not ok then K.poseError307=true;log('pose check '..tostring(reason))end
   end
   local anim=body:GetAnimInstance()
   local graphName=valid(anim) and anim:GetFullName() or ''
   K.anim305=(graphName:find('AG_Koa_C',1,true) or graphName:find('AG_Island311_C',1,true)) and anim:GetAddress() or nil
  end
   local function gaze305(player,n)
  local a=K.actor
  if not valid(a) or K.bound~=a:GetAddress()then return end
  if K.poseOwner307==K.bound and K.pose307 and valid(K.pose307.mesh) and not (K.motion311 and K.motion311.passed)then
   K.pose307:track(player,n.p,a:K2_GetActorRotation().Yaw);return
  end
  local dx,dy=player.X-n.p.X,player.Y-n.p.Y
  local d=math.sqrt(dx*dx+dy*dy)
  if d>850 and not K.gaze305 then return end
  local anim=K.body:GetAnimInstance()
  if not valid(anim) or anim:GetAddress()~=K.anim305 then return end
  local angle=(math.deg(math.atan(dy,dx))-a:K2_GetActorRotation().Yaw+180)%360-180
  local blend=math.max(0,math.min(1,(800-d)/250,(140-math.abs(angle))/50))
  local yaw=math.max(-75,math.min(75,angle))*blend
  local pitch=-math.max(-40,math.min(40,math.deg(math.atan(player.Z-n.p.Z-108,d))))*blend
  local function smooth(v,t,limit)return v+math.max(-limit,math.min(limit,(t-v)*.63))end
  K.yaw305=smooth(K.yaw305 or 0,yaw,18);K.pitch305=smooth(K.pitch305 or 0,pitch,12)
  K.gaze305=d<=850 or math.abs(K.yaw305)+math.abs(K.pitch305)>.1
  anim.Facing={Pitch=0,Yaw=K.yaw305,Roll=K.pitch305}
 end

  local function update(e,n)
   local now=os.clock()
   if K.next and now<K.next then return end
   K.next=now+1
   if not K.point then
    K.point=n.p;K.epoch=ctx.epoch();K.worldAddress=e.world:GetAddress();K.start=now
    spawn302(e,n)
   end
   local a=locate302(e)
   if not a then
    if K.bound then
     K.start=now;K.triggered=nil
     K.bound=nil;K.actor=nil;K.body=nil;K.vendor=nil;K.status=nil
     K.anim305=nil;K.pose307=nil;K.poseOwner307=nil;K.poseError307=nil
    end
    if not valid(K.spawner) and now-K.start>3 then
     K.start=now;K.triggered=nil;spawn302(e,n)
    elseif valid(K.spawner) and now-K.start>=2 and distance(e,n.p)<2500
     and (not K.triggered or now-K.triggered>12) and K.spawner.Spawned==false and K.spawner.CharaName:ToString()==spec.id then
     K.triggered=now;K.spawner:Spawn()
    end
    if now-K.start>15 then K.next=now+4 end
    return
   end
   K.triggered=nil
   local v=K.vendor
   if not valid(v) or v:GetOwner():GetAddress()~=a:GetAddress()then
    v=a:GetComponentByClass(UE.Object('/Script/Pal.PalVenderDataComponent'));K.vendor=v
   end
   if valid(v) then
    local shop=v.MyItemShop
    local status=valid(shop) and shop:GetShopName():ToString() or 'waiting'
    if K.status~=status then
     log('native stock='..status);K.status=status
     if status~='waiting' and status~=spec.stock then
      a:SetActorEnableCollision(false);a:SetActorHiddenInGame(true)
      K.failed=true;log('unexpected stock, blocked');return
     end
    end
   end
   secure305(a,n)
  end
  local function step(e,player)
   if K.failed then return end
   local site=ctx.island.all[spec.island]
   if not site or not site.admitted or not site.footingReady or (site.epoch and site.epoch~=ctx.epoch())then return end
   local pos=spec.position
   if spec.name=='Alex'then
    local stall=UE.alex
    if not stall or stall.epoch~=ctx.epoch() or not stall.p then return end
    pos=stall.p
   end
   if from(player,pos)>(K.home and 15000 or 4500)then return end
   if not K.home then
    local z
    if spec.name=='Alex'then z=pos.Z else
     local h=floor(e,spec.name,pos);if not h then return end;z=h+2
    end
    K.home={p={X=pos.X,Y=pos.Y,Z=z},facing=spec.yaw}
   end
   update(e,K.home)
   if not K.failed and K.bound then gaze305(player,K.home)end
  end
  return {step=function(e,player)
   if K.retry and os.clock()<K.retry then return end
   local ok,reason=pcall(step,e,player)
   if not ok then K.retry=os.clock()+5;if K.err~=tostring(reason)then K.err=tostring(reason);log(K.err)end end
  end,state=function()return K end,reset=function()K={}end}
 end
 local merchants={}
 for _,spec in ipairs(specs)do merchants[spec.name]=createMerchant(spec)end
 function S:tick()
  if not UE.worldScope65:valid(UE.worldScope65.id) or not ctx.ready()then return end
  local e=ctx.environment();if not e then return end
  self.input=false
  local player=e.player:K2_GetActorLocation()
  for _,spec in ipairs(specs)do
   local entry=merchants[spec.name]
   entry.step(e,player)
   self.npcs[spec.name]=entry.state()
  end
    if ctx.island.all.plains and ctx.island.all.plains.admitted and ctx.island.all.plains.footingReady and not valid(self.chest)and from(player,D.reward.position)<10000 then
   local p=D.reward.position;local z=floor(e,'reward',p)
   if z then local a,fresh=ownedActor(e,'reward',p)
    if fresh then local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false);assert(valid(c));c:SetMobility(2);c:SetCollisionEnabled(0)
     local m=asset(ctx.registry[ctx.types.chest].mesh);assert(c:SetStaticMesh(m));c:SetMaterial(0,m:GetMaterial(0))
     
     _G.MC_OUT_K('K2_SetRelativeLocation',c,{X=0,Y=0,Z=50},false,{},true)
    end
    a:SetActorHiddenInGame(false);self.chest=a;ctx.log('MCX8_CHEST_READY id='..D.reward.id)
   end
  end

 end
 T.loop(100,function()S:tick();return false end,'slice-x8-npcs')
 T.onEpoch('slice-x8',function()
  for _,entry in pairs(merchants)do entry.reset()end
  S.npcs={};S.chest=nil;S.input=false;support:reset()
 end)
 return S
end
