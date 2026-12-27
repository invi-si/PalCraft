-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local ignoredHitBufferJ={}
local function ignoredHitJ()
 
 for k in pairs(ignoredHitBufferJ)do ignoredHitBufferJ[k]=nil end
 return ignoredHitBufferJ
end

return function(ctx)
 local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local modelTable=assert(loadfile(ctx.base..'/model_registryJ.lua'))(ctx.base)
 local species={MC_Zombie={kind='zombie',host='PinkCat',attack='CatPunch'},MC_Skeleton={kind='skeleton',host='RobinHood',attack='RobinHood_Snipe'},MC_Spider={kind='spider',host='Garm',attack='Garm_Bite',radius=40,half=45},MC_Creeper={kind='creeper',host='PinkCat',attack='CatPunch',radius=30,half=85}}
 species.MC_Mooshroom={["kind"]="mooshroom",["host"]="CowPal",["attack"]="AirCanon",["radius"]=45.0,["half"]=78.0,["farm"]=true}; species.MC_Cow={["kind"]="cow",["host"]="CowPal",["attack"]="AirCanon",["radius"]=45.0,["half"]=78.0,["farm"]=true}; species.MC_Sheep={["kind"]="sheep",["host"]="CowPal",["attack"]="AirCanon",["radius"]=38.0,["half"]=75.0,["farm"]=true}; species.MC_Pig={["kind"]="pig",["host"]="CowPal",["attack"]="AirCanon",["radius"]=38.0,["half"]=50.0,["farm"]=true}; species.MC_Chicken={["kind"]="chicken",["host"]="ChickenPal",["attack"]="AirCanon",["radius"]=25.0,["half"]=48.0,["farm"]=true};
 species.MC_Ocelot={kind='ocelot',host='Garm',attack='Garm_Bite',radius=25,half=40,farm=true,material='/Game/MinecraftCreatures100/MI_MC_ocelot_hit.MI_MC_ocelot_hit'}
 species.MC_Parrot={kind='parrot',host='Eagle',attack='AirCanon',radius=22,half=48,ground=true,material='/Game/MinecraftParrot103/MI_MC_parrot_hit.MI_MC_parrot_hit'}
 species.MC_Wolf={["kind"]="wolf",["host"]="Garm",["attack"]="Garm_Bite",["radius"]=28.0,["half"]=49.0,["farm"]=true,["material"]="/Game/MinecraftCreatures105/MI_MC_wolf_hit.MI_MC_wolf_hit"}
 species.MC_Fox={["kind"]="fox",["host"]="Garm",["attack"]="Garm_Bite",["radius"]=25.0,["half"]=38.0,["farm"]=true,["material"]="/Game/MinecraftCreatures105/MI_MC_fox_hit.MI_MC_fox_hit"}
 species.MC_Rabbit={["kind"]="rabbit",["host"]="Garm",["attack"]="Garm_Bite",["radius"]=16.0,["half"]=30.0,["farm"]=true,["material"]="/Game/MinecraftCreatures105/MI_MC_rabbit_hit.MI_MC_rabbit_hit"}
 species.MC_Cat={["kind"]="cat",["host"]="Garm",["attack"]="Garm_Bite",["radius"]=20.0,["half"]=32.0,["farm"]=true,["material"]="/Game/MinecraftCreatures105/MI_MC_cat_hit.MI_MC_cat_hit"}
 species.MC_Panda={["kind"]="panda",["host"]="CowPal",["attack"]="AirCanon",["radius"]=60.0,["half"]=68.0,["farm"]=true,["material"]="/Game/MinecraftCreatures105/MI_MC_panda_hit.MI_MC_panda_hit"}
 species.MC_IronGolem={["kind"]="irongolem",["host"]="PinkCat",["attack"]="CatPunch",["radius"]=60.0,["half"]=134.5,["farm"]=true,["material"]="/Game/MinecraftCreatures105/MI_MC_irongolem_hit.MI_MC_irongolem_hit"}
 species.MC_Horse={["kind"]="horse",["host"]="Garm",["attack"]="Garm_Bite",["radius"]=44.0,["half"]=94.0,["farm"]=true,["material"]="/Game/MinecraftRideables106/MI_MC_horse_hit.MI_MC_horse_hit"}
 species.MC_Camel={["kind"]="camel",["host"]="Garm",["attack"]="Garm_Bite",["radius"]=50.0,["half"]=141.0,["farm"]=true,["material"]="/Game/MinecraftRideables106/MI_MC_camel_hit.MI_MC_camel_hit"}
 species.MC_Enderman={["kind"]="enderman",["host"]="PinkCat",["attack"]="CatPunch",["radius"]=30.0,["half"]=144.0,["ground"]=true,["material"]="/Game/MinecraftHostiles107/MI_MC_enderman_hit.MI_MC_enderman_hit"}
 species.MC_Slime={["kind"]="slime",["host"]="PinkCat",["attack"]="CatPunch",["radius"]=90.0,["half"]=100.0,["ground"]=false,["material"]="/Game/MinecraftHostiles107/MI_MC_slime_hit.MI_MC_slime_hit"}
 species.MC_Warden={kind='warden',host='PinkCat',attack='Ac_Golem',radius=65,half=140,ground=true,material='/Game/MinecraftBossC/MI_MC_warden_hit.MI_MC_warden_hit'}
 species.MC_Wither={kind='wither',host='HawkBird',attack='Ac_Golem',radius=95,half=140,bossD=true,material='/Game/MinecraftBossD/MI_MC_wither_hit.MI_MC_wither_hit'}
 species.MC_EnderDragon={kind='enderdragon',host='HawkBird',attack='Ac_Golem',radius=200,half=220,bossD=true,material='/Game/MinecraftBossD/MI_MC_enderdragon_hit.MI_MC_enderdragon_hit'}
 local rootPoseOA=dofile(ctx.base..'/poseK.lua')
 local function rotateRootOA(root,rotation)

  local p,s=root.RelativeLocation,root.RelativeScale3D
  rootPoseOA(root,{location={X=p.X,Y=p.Y,Z=p.Z},rotation=rotation,scale={X=s.X,Y=s.Y,Z=s.Z}})
 end
 local lifecycle108=dofile(ctx.base..'/costume108.lua')(ctx)
 local ride106=dofile(ctx.base..'/ride106.lua')(ctx)
 local farmGround=dofile(ctx.base..'/farm_ground96.lua')(ctx);local farmCapture=dofile(ctx.base..'/farm_capture96.lua')(ctx)
 local passiveFlee=dofile(ctx.base..'/passive_flee101.lua')(ctx)
 local models=modelTable.zombie
 local motion=dofile(ctx.base..'/mob_motion.lua');local lookT=dofile(ctx.base..'/lookT.lua');local fidelity=dofile(ctx.base..'/costume_runtimeJ.lua')(ctx)
 local Z={slots={},hosts={},dirty=true,due=0,hostDue=0,candidates={},pending={},knownNames={},priority148={},names148={},assets={},events={},serial=0}
 local function vec(x,y,z)return{X=x,Y=y,Z=z}end
 local function tf(x,y,z)return{Rotation={X=0,Y=0,Z=0,W=1},Translation=vec(x or 0,y or 0,z or 0),Scale3D=vec(1,1,1)}end
 local function record(kind,s)
  Z.serial=Z.serial+1;Z.events[#Z.events+1]={event=kind,serial=Z.serial,at=os.clock(),host=s and s.address,species=s and s.species}
  if #Z.events>80 then table.remove(Z.events,1)end
  ctx.log('MC77_COSTUME_'..kind..' host='..tostring(s and s.address)..' species='..tostring(s and s.species))
 end
 function Z:asset(path)
  local a=self.assets[path]or(self.titleAssetsVF and self.titleAssetsVF[path]);if valid(a)then self.assets[path]=a;return a end
  local begun=os.clock()
  local p,n=path:match('^(.*)%.([^%.]+)$')
  a=UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(p),AssetName=UE.FindOrAddFName(n)})
  if not valid(a)then a=UE.Object(path)end
  if not valid(a)then
   local k=UE.GetKismetSystemLibrary()
   a=UE.Native109(k,'LoadAsset_Blocking',k:Conv_SoftObjectPathToSoftObjectReference(k:MakeSoftObjectPath(path)))
  end
  assert(valid(a),'MC77 owned asset missing '..path);ctx.retain(a);self.assets[path]=a
  ctx.log(string.format('MC109_COSTUME_ASSET ms=%.3f path=%s',(os.clock()-begun)*1000,path));return a
 end

 function Z:preloadAssetsVF(add,retain)
  self.titleAssetsVF=self.titleAssetsVF or{}
  local paths,seen={},{}
  local function include(path)if path and not seen[path]then seen[path]=true;paths[#paths+1]=path end end
  for _,spec in pairs(species)do

   for _,part in ipairs(modelTable[spec.kind])do
    if part.heldK or (spec.kind=='wither' and part.name=='center_head')then include(part.mesh)end
   end
  end
  include('/Game/MinecraftCreatures105/MI_MC_rabbitdesert.MI_MC_rabbitdesert')
  include('/Game/MinecraftCreatures105/MI_MC_rabbitdesert_hit.MI_MC_rabbitdesert_hit')
  table.sort(paths)
  for _,path in ipairs(paths)do add(function()local a=self:asset(path);retain(a);self.titleAssetsVF[path]=a end)end
 end

local fleet256={camel=true,cat=true,chicken=true,cow=true,creeper=true,enderdragon=true,enderman=true,fox=true,horse=true,irongolem=true,mooshroom=true,ocelot=true,panda=true,parrot=true,pig=true,rabbit=true,sheep=true,skeleton=true,slime=true,spider=true,warden=true,wither=true,wolf=true}
local disabled256={}
local function exit256(s)
 if not s.active256 then return end
 s.active256=nil
 if valid(s.native256)then
  s.native256:SetVisibility(false,false)
  s.native256:SetComponentTickEnabled(false)
 end
 if s.x4 then s.x4.cache={} end
 if s.bow256 then
  local i=s.bow256;s.bow256=nil
  local c=s.parts[i]
  if valid(c) and valid(s.parts[s.models[i].parent])then
   c:K2_AttachToComponent(s.parts[s.models[i].parent],UE.FindOrAddFName('None'),0,0,0,false)
  end
 end
end
local function ordinary256(s,now)
 local k=s.kind
 if not fleet256[k] or disabled256[k] or not s.x4 or not valid(s.host)
 or s.fixtureJ or s.fixtureInputJ or s.render or (UE.raid31 and UE.raid31.active)
 or s.deadAt or s.capturing or s.recall108 or s.materialVariant or (s.normalMaterial105 and k~='rabbit' and k~='horse')
 or s.rideFA or s.dive186 or s.armorE or s.wardenPoseC or s.fuseStart or s.fuse or s.split107
 or s.aggressive or s.usingBow or (s.shot258 and now-s.shot258<.3) or s.aim186 or s.panic
 or now<math.max(s.hitUntil or 0,s.flashUntil or 0)
 or now-math.max(s.attackStart or -100,s.cast186 or -100)<1.1 then return false end
 if k=='enderman' and (now<(s.panicUntil or 0) or s.teleport107 and now<s.teleport107.untilAt)then return false end
 local g=s.bossD
 if k=='wither' and g and g.dashUntilFA and now<g.dashUntilFA then return false end
 if g and (g.riddenFA or g.phase=='BREATH' or g.phase=='CHARGE' or g.phase=='PERCH' or g.diving186 or g.cloud) then return false end
 if k=='enderdragon' and (s.speed or 0)>10 then return false end
 return true
end
local function enter256(s)
 local body=s.native256
 local none=UE.FindOrAddFName('None')
 s.active256={}
 if not valid(body)then
  body=s.actor:AddComponentByClass(UE.Object('/Script/Engine.SkeletalMeshComponent'),false,tf(),false)
  assert(valid(body));s.native256=body;s.skin256=nil;s.dye256=nil
  body:SetVisibility(false,false);body:SetCollisionEnabled(0);body:SetGenerateOverlapEvents(false)
  body.VisibilityBasedAnimTickOption=2
  assert(body:K2_AttachToComponent(s.root,none,2,2,2,false))
 end
 if s.skin256~=s.kind then
  if s.dye256 then body:SetMaterial(0,nil);s.dye256=nil end
  s.skin256=nil
  local base='/Game/PC256/'..s.kind..'/'
  body:SetSkinnedAssetAndUpdate(Z:asset(base..'Body.Body'),true)
  body:SetAnimClass(Z:asset(base..'DriverLegs.DriverLegs_C'))
  s.skin256=s.kind
 end
 if s.kind=='warden' then
  if not valid(s.dye256) then s.dye256=body:CreateDynamicMaterialInstance(0,body:GetMaterial(0),none) end
  s.dye256:SetScalarParameterValue(UE.FindOrAddFName('Bioluminescent'),1)
 elseif s.kind=='horse' or s.kind=='rabbit' then
  local tex
  if s.coat106 then
   local name='T_J_'..({'Horse','HorseWhite','HorseBlack','HorseChestnut','HorseCreamy'})[s.coat106]
   tex='/Game/MinecraftFidelityX4/'..name..'.'..name
  elseif s.normalMaterial105 then tex='/Game/MinecraftCreatures105/T_MC_RabbitDesert.T_MC_RabbitDesert' end
  if tex then
   if not valid(s.dye256) then s.dye256=body:CreateDynamicMaterialInstance(0,body:GetMaterial(0),none) end
   s.dye256:SetTextureParameterValue(UE.FindOrAddFName('Tex'),Z:asset(tex))
  elseif s.dye256 then body:SetMaterial(0,nil);s.dye256=nil end
 end
 body:SetComponentTickEnabled(true)
 local a=body:GetAnimInstance()
 assert(valid(a) and a.Stride~=nil,'missing anim instance')
 s.active256.a=a
 for i,c in ipairs(s.parts)do
  local m=s.models[i]
  if m and m.heldK=='MC_Bow' then
   s.bow256=i
   assert(c:K2_AttachToComponent(body,UE.FindOrAddFName('right_arm'),0,0,0,false))
   c:SetVisibility(true,false)
  else c:SetVisibility(false,false) end
 end
end
local function draw256(s,now,dt)
 local entering=not s.active256
 if entering then enter256(s)end
 local x=s.active256;local a=x.a
 assert(valid(a))
 local f=fidelity:input(s,now,dt)
 if s.kind=='warden' and now>=(x.lightAt or 0) then
  x.lightAt=now+.05
  local F=_G.MC_FIDELITY_J
  local state=F.state(s.x4,f)
  for i,key in ipairs({'Heart','Tendrils','Spots1','Spots2'}) do
   local v=F.source.effect(({'hzs.a(Lift;F)F','hzs.b(Lift;F)F','hzs.d(Lift;F)F','hzs.c(Lift;F)F'})[i],state,state['idf.L'])
   if x[key]~=v then s.dye256:SetScalarParameterValue(UE.FindOrAddFName(key),v);x[key]=v end
  end
 end
 local cycle=f.walkAnimationPos*(.6662/(2*math.pi))%1
 if x.t~=cycle then a.Cycle=cycle;x.t=cycle end
 if x.w~=f.walkAnimationSpeed then a.Stride=f.walkAnimationSpeed;x.w=f.walkAnimationSpeed end
 a.RestTime=6-math.abs(6-(now-s.bornAt)%12)
 if s.kind~='slime' and (x.y~=f.headYaw or x.p~=f.headPitch)then
  a.Facing={Pitch=-f.headPitch,Yaw=f.headYaw,Roll=0};x.y=f.headYaw;x.p=f.headPitch
 end
 if entering then s.native256:SetVisibility(true,false)end
end
local function try256(s,now,dt)
 if ordinary256(s,now)then
  draw256(s,now,dt)
  return true
 end
 exit256(s)
end

 local function warmLoadG(path)
  if path:find('/Motion263.',1,true) or path:find('/Archer261.',1,true) or path:find('/PalCraftBow22/',1,true) then
   local ok,err=pcall(Z.asset,Z,path);if not ok then ctx.log('MC263 warm '..tostring(err))end
   return
  end
  local k=path:match('^/Game/PC256/(%w+)/')
  if k then
   if not disabled256[k] then
    local ok,err=pcall(Z.asset,Z,path)
    if not ok then disabled256[k]=true;ctx.log('PC256 missing '..k..' '..tostring(err))end
   end
   return
  end
  if path:sub(1,14)=='/Game/Body251/' then
   local ok,err=pcall(Z.asset,Z,path)
   if not ok then Z.fallback251=true;ctx.log('BODY251 using original parts '..tostring(err))end
  else Z:asset(path)end
 end
 local warmG=dofile(ctx.base..'/asset_queueG.lua')(warmLoadG,valid)
 function Z:prepareG(id)
  local spec=species[id];if not spec then return true end
  if warmG.ready[id]==nil then
   if ctx.sound and ctx.sound.queue263 then ctx.sound:queue263(spec.kind)end
   local paths={}
   local legacy=UE.raid31 and UE.raid31.active or disabled256[spec.kind]
   for _,part in ipairs(modelTable[spec.kind])do
    if part.mesh and (legacy or part.heldK or spec.kind=='wither' and part.name=='center_head')then paths[#paths+1]=part.mesh end
   end
   if legacy and spec.material then paths[#paths+1]=spec.material end
   
   if spec.kind=='rabbit'then paths[#paths+1]='/Game/MinecraftCreatures105/MI_MC_rabbitdesert.MI_MC_rabbitdesert';paths[#paths+1]='/Game/MinecraftCreatures105/MI_MC_rabbitdesert_hit.MI_MC_rabbitdesert_hit'end
   if id=='MC_Zombie' and not self.fallback251 and not (UE.raid31 and UE.raid31.active)then
    paths[#paths+1]='/Game/Body251/Body.Body'
    if legacy then paths[#paths+1]='/Game/Body251/DriverLegs.DriverLegs_C'end
   end
   if not (UE.raid31 and UE.raid31.active)then
    if spec.kind=='skeleton'then
     paths[#paths+1]='/Game/PC256/skeleton/Archer261.Archer261_C'
     for stage=0,2 do paths[#paths+1]='/Game/PalCraftBow22/SM_BowPull'..stage..'.SM_BowPull'..stage end
    elseif spec.kind=='zombie'then
     paths[#paths+1]='/Game/Body251/Driver259.Driver259_C'
     paths[#paths+1]='/Game/Body251/Strike.Strike'
    end
   end
   if fleet256[spec.kind] and not (UE.raid31 and UE.raid31.active)then
    local dir='/Game/PC256/'..spec.kind..'/'
    paths[#paths+1]=dir..'Body.Body'
    if legacy then paths[#paths+1]=dir..'DriverLegs.DriverLegs_C'end
    if spec.kind~='skeleton'then paths[#paths+1]=dir..'Motion263.Motion263_C'end
   end
   warmG:add(id,paths)
  end
  return warmG.ready[id]==true
 end
 function Z:prepareIslandG(key)
  local ready=true
  for id,spec in pairs(farmGround.data.species)do
   local matches=spec.island==key
   for _,alt in ipairs(spec.alternates or{})do matches=matches or alt.island==key end
   if matches and not self:prepareG(id)then ready=false end
  end
  return ready
 end
 function Z:arrivalReadyG(target)
  if target and not _G.MC_J_BASELINE then return self:prepareIslandG(target)and os.clock()-(self.lastBindG or 0)>.7 end
  return not warmG:pending()and os.clock()-(self.lastBindG or 0)>.7
 end
 function Z:pool(e)
  if self.poolReady then return end;self.poolReady=true
  local old={};_G.MC_OUT_K('GetAllActorsWithTag',UE.Object('/Script/Engine.Default__GameplayStatics'),e.player,UE.FindOrAddFName('MC77Costume'),old)
  for _,v in ipairs(old)do local ok,a=pcall(function()return v:get()end);a=ok and a or v
   if valid(a)then
    a:SetActorHiddenInGame(true);a:K2_DetachFromActor(1,1,1)
    local parts,splitParts={},{};for _,q in ipairs(a:K2_GetComponentsByClass(UE.Object('/Script/Engine.StaticMeshComponent')))do
     local ok,c=pcall(function()return q:get()end);c=ok and c or q;if c:ComponentHasTag(UE.FindOrAddFName('MC107Split'))then c:SetVisibility(false,false);splitParts[#splitParts+1]=c end;for i=1,48 do if c:ComponentHasTag(UE.FindOrAddFName('MC77Part:'..i))then parts[i]=c end end
    end
    if #parts>=1 and #self.slots<12 then self.slots[#self.slots+1]={actor=a,parts=parts,splitParts107=splitParts,root=a.RootComponent}end
   end
  end
 end

local function clear251(s)
 if valid(s.blade251)then s.blade251:SetVisibility(false,false)end
 if valid(s.body251) then
  s.body251:SetVisibility(false,false)
  s.body251:SetComponentTickEnabled(false)
 end
 s.rig251=nil
end
local function attach251(z,s)
 local arm=UE.FindOrAddFName('right_arm')
 local body=s.body251
 if s.main291 then body=s.root;s.body251=body end
 if not valid(body)then
  body=(s.direct259 or s.actor):AddComponentByClass(UE.Object('/Script/Engine.SkeletalMeshComponent'),false,tf(),false)
  if s.direct259 then s.body251=body end
  assert(valid(body));s.body251=body
  body:SetCollisionEnabled(0);body:SetGenerateOverlapEvents(false)
  body:SetSkinnedAssetAndUpdate(z:asset('/Game/Body251/Body.Body'),true)
  body:SetAnimClass(z:asset(s.direct259 and '/Game/Body251/Driver259.Driver259_C' or '/Game/Body251/DriverLegs.DriverLegs_C'))
  body.VisibilityBasedAnimTickOption=2
 end
 if not s.main291 then assert(body:K2_AttachToComponent(s.root,UE.FindOrAddFName('None'),2,2,2,false))end
 body:SetComponentTickEnabled(true)
 local instance=body:GetAnimInstance();assert(valid(instance)and instance.Stride~=nil)
 local mid=s.tint251
 if not valid(mid)then
  mid=body:CreateDynamicMaterialInstance(0,body:GetMaterial(0),UE.FindOrAddFName('None'))
  assert(valid(mid));s.tint251=mid
 end
 for _,c in ipairs(s.parts)do c:SetVisibility(false,false)end
 local i=#s.models
 assert(s.models[i].heldK=='MC_IronSword')
 local sword=s.blade251
 if not valid(sword)then
  sword=(s.direct259 or s.actor):AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false)
  if s.direct259 then s.blade251=sword end
  sword:SetMobility(2);sword:SetCollisionEnabled(0);sword:SetGenerateOverlapEvents(false)
  s.blade251=sword
 end
 assert(sword:K2_AttachToComponent(body,arm,2,2,2,false))
 sword:SetStaticMesh(z:asset(s.models[i].mesh))
 sword:SetMaterial(0,sword.StaticMesh:GetMaterial(0))
 sword:SetHiddenInGame(false,false);sword:SetVisibility(true,false)
 local item={models={s.models[i]},parts={sword}}
 dofile(ctx.base..'/equipmentK.lua').apply(item,UE)
 s.heldItemK=item.heldItemK
 s.rig251={instance=instance,mid=mid}
 s.x4={};s.bornAt=os.clock();s.speed=0
 s.headPitch=0;s.headYaw=0;s.hitUntil=nil;s.flashUntil=nil
 if not s.main291 then
 _G.MC_OUT_K('K2_SetRelativeLocation',body,vec(0,0,0),false,ignoredHitJ(),true)
 _G.MC_OUT_K('K2_SetRelativeRotation',body,{Pitch=0,Yaw=0,Roll=0},false,ignoredHitJ(),true)
 end
 mid:SetScalarParameterValue(UE.FindOrAddFName('Hurt'),0)
 body:SetVisibility(true,false)
end

local function charge255(action,now)
 if valid(action) and action:GetClass():GetFullName():find('CatPunch',1,true) then
  return {start=now,id=action:GetAddress(),due=now}
 end
end
local function approach255(s,c,now)
 if not valid(s.host) or not valid(s.action) then return 'stop' end
 local action=s.action:GetCurrentAction()
 if not valid(action) or action:GetAddress()~=c.id then
  
  if c.target or now-c.start>.10 then return 'stop' end
  return
 end
 local target=action:GetActionTarget()
 if not valid(target) then
  if c.target then return 'stop' end
  return
 end
 local id=target:GetAddress()
 if id==s.address or (c.target and c.target~=id) then return 'stop' end
 if not c.target then
  c.target=id
  local cap=target.CapsuleComponent
  c.radius=valid(cap) and math.min(320,cap:GetScaledCapsuleRadius()) or 35
  c.half=valid(cap) and cap:GetScaledCapsuleHalfHeight() or 90
 end
 local a,b=s.host:K2_GetActorLocation(),target:K2_GetActorLocation()
 local x,y=a.X-b.X,a.Y-b.Y
 
 local gap=math.sqrt(x*x+y*y)-c.radius-112
 local elapsed=c.at and now-c.at or 0
 local approach=elapsed>0 and math.max(0,(c.gap-gap)/elapsed) or 0
 c.at,c.gap=now,gap
 if math.abs(a.Z-b.Z)>c.half+115 then return end
 if gap<=0 then return .065 end
 if gap<=165 and approach>0 and gap<=approach*.19 then
  return math.max(.065,gap/approach)
 end
end
local function swing255(s,x,now)
 if s.deadAt or s.capturing or s.recall108 or not s.attackStart then
  x.charge=nil
  return 0,0,0
 end
 local t=now-s.attackStart
 local c=x.charge
 if not c or c.start~=s.attackStart then
  local age=now-math.max(s.cast186 or -100,s.attackStart)
  local lunge=s.signature186 and s.specialCast186~=false and age>=0 and age<.85 and math.sin(math.pi*age/.85)^2 or 0
  return t,t>=0 and t<.85 and 1 or 0,lunge
 end
 if c.done then return 0,0,0 end
 if not c.contact then
  if t>3.5 then c.done=true;return 0,0,0 end
  if now>=c.due then
   c.due=now+.045
   local ok,lead=pcall(approach255,s,c,now)
   if ok and lead=='stop' then c.done=true;return 0,0,0 end
   if ok and lead then
    c.release=now;c.contact=now+lead
   elseif not ok or (not c.target and t>=.4) then
    
    c.release=now;c.contact=now+.18
   end
  end
  if not c.contact then return .04,math.min(1,math.max(0,t/.09)),0 end
 end

 local delta=now-c.contact
 if delta>=.47 then c.done=true;return 0,0,0 end
 local peak=17/60
 local phase=delta<0 and .04+(peak-.04)*(now-c.release)/(c.contact-c.release) or peak+delta
 local lean=delta<0 and (now-c.release)/(c.contact-c.release) or math.max(0,1-delta/.27)
 return phase,math.min(1,(.47-delta)/.16),lean*lean*(3-2*lean)
end

local schema263={camel={0,1,1,1,1,1,1,1,1,1,1},cat={0,1,1,1,1,1,1,1,1},chicken={0,1,1,1,1,1,1,1,1},cow={0,1,1,1,1,1,1},creeper={0,1,1,1,1,1,1},enderdragon={0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},enderman={0,1,1,1,1,1,1,1},fox={0,1,1,1,1,1,1,1,1,1,1},horse={0,1,1,1,1,1,1,1,1,1,1,1,1},irongolem={0,1,1,1,1,1,1},mooshroom={0,1,1,1,1,1,1,2,2,2},ocelot={0,1,1,1,1,1,1,1,1},panda={0,1,1,1,1,1,1},parrot={0,1,1,1,1,1,1,1,1,1,1,1},pig={0,1,1,1,1,1,1},rabbit={0,1,1,1,1,1,1,1,1,1,1,1,1},sheep={0,1,1,1,1,1,1,2,2,2,2,2,2},slime={0,1,1,1,1,2},spider={0,1,1,1,1,1,1,1,1,1,1,1},warden={0,0,1,1,1,1,1,1,1,1,1,1},wither={0,1,1,1,1,1,1},wolf={0,0,1,1,1,1,1,1,1,0,1}}
local failed263,logged263={},{}
local function apply263(s,frames,mat)
 local x=s.rig263
 local a=x.a
 local cache=s.x4.cache
 local writes=0
 for i=1,x.count do
  local p=frames[i];local q=cache[i]
  local r,v,h=p.rotation,p.location,p.scale
  local t=q and q.rotation
  if not t or t.Pitch~=r.Pitch or t.Yaw~=r.Yaw or t.Roll~=r.Roll then
   a[x.rot[i]]=r;writes=writes+1
  end
  t=q and q.location
  if not t or t.X~=v.X or t.Y~=v.Y or t.Z~=v.Z then
   a[x.loc[i]]=v;writes=writes+1
  end
  t=q and q.scale
  if not t or q.visible~=p.visible or t.X~=h.X or t.Y~=h.Y or t.Z~=h.Z then
   a[x.size[i]]=p.visible and h or {X=0,Y=0,Z=0};writes=writes+1
  end
  cache[i]=p
 end
 for key,value in pairs(mat)do
  if x.params[key]~=value then
   local n=UE.FindOrAddFName(key)
   for _,mid in ipairs(x.mids)do mid:SetScalarParameterValue(n,value)end
   x.params[key]=value
  end
 end
 if not x.special then a.ActionWeight=1;x.special=true end
 return writes
end
local function attach263(s)
 local k=s.kind;local spec=schema263[k]
 local b=s.primary275 and s.root or s.direct259:AddComponentByClass(UE.Object('/Script/Engine.SkeletalMeshComponent'),false,tf(),false)
 s.body251=b
 assert(valid(b));if not s.primary275 then b:SetCollisionEnabled(0);b:SetGenerateOverlapEvents(false)end
 b:SetVisibility(false,false)
 local path='/Game/PC256/'..k..'/'
 if s.primary275 then
  local graph=s.main291 and Z:asset((s.donor295 and k=='enderdragon' and '/Game/Fleet295/AG_'or '/Game/Fleet291/AG_')..s.name291..'.AG_'..s.name291..'_C') or Z:asset('/Game/PC_Warden290/Motion290.Motion290_C')
  assert(valid(graph),'Warden montage graph')
  if not valid(b:GetAnimInstance())then b:SetAnimClass(graph)end
 else b:SetSkinnedAssetAndUpdate(Z:asset(path..'Body.Body'),true)
 b:SetAnimClass(Z:asset(path..'Motion263.Motion263_C'))
 b.VisibilityBasedAnimTickOption=2
 assert(b:K2_AttachToComponent(s.root,UE.FindOrAddFName('None'),2,2,2,false))end
 b:SetComponentTickEnabled(true)
 local a=b:GetAnimInstance()
 assert(valid(a) and a.ActionWeight~=nil and a.Stride~=nil and a['Aim'..#spec] and a.Loc1 and a.Size1,'missing graph bindings')
 local x={a=a,rot={},loc={},size={},mids={},params={},count=#spec,apply=apply263}
 s.rig263=x
 _G.MC_FIDELITY_J=_G.MC_FIDELITY_J or dofile(ctx.base..'/costume_fidelity_x4.lua')
 local j=_G.MC_FIDELITY_J.new(k)
 j.cache={};j.materials={};j.materialCache={};j.parts=s.parts
 s.x4=j;s.bornAt=os.clock();s.headPitch=0;s.headYaw=0;s.speed=0
 for i,slot in ipairs(spec)do
  x.rot[i]='Aim'..i;x.loc[i]='Loc'..i;x.size[i]='Size'..i
  if slot>0 then
   local m=x.mids[slot]
   if not m then
    m=b:CreateDynamicMaterialInstance(slot-1,b:GetMaterial(slot-1),UE.FindOrAddFName('None'))
    assert(valid(m),'surface');x.mids[slot]=m
   end
   j.materials[i]=m
  end
 end
 s.dye256=x.mids[1];s.native256=b;s.active256=x;s.skin256=k
 if k=='warden'then s.dye256:SetScalarParameterValue(UE.FindOrAddFName('Bioluminescent'),1)end
 b:SetVisibility(true,false)
end
local function drive263(s,now,dt)
 local x=s.rig263
 assert(valid(s.body251) and valid(x.a),'retired rig')
 if s.kind=='slime' and x.split~=(s.split107~=nil)then
  x.split=s.split107~=nil;s.body251:SetVisibility(not x.split,false)
 end
 if ordinary256(s,now)then
  if x.special then
   x.a.ActionWeight=0;x.special=nil
   if x.params.WhiteOverlay and x.params.WhiteOverlay~=0 then
    for _,mid in ipairs(x.mids)do mid:SetScalarParameterValue(UE.FindOrAddFName('WhiteOverlay'),0)end
   end
   if x.params.Hurt and x.params.Hurt~=0 then
    for _,mid in ipairs(x.mids)do mid:SetScalarParameterValue(UE.FindOrAddFName('Hurt'),0)end
   end
   x.params={};x.lightAt=nil;x.Heart=nil;x.Tendrils=nil;x.Spots1=nil;x.Spots2=nil
  end
  draw256(s,now,dt)
 else
  fidelity:animate(s,now,dt)
 end
end

local function dispose259(s)
 if not s.direct259 then return end
 if s.rig263 then
  for _,part in ipairs(s.splitParts107 or {})do
   if valid(part)then pcall(function()part:K2_DestroyComponent(part)end)end
  end
  s.rig263=nil;s.native256=nil;s.active256=nil;s.dye256=nil
 end
 for _,key in ipairs({'seatHelperJ','blade251','body251','root'})do
  local part=s[key]
  if s.primary275 and (key=='body251'or key=='root')then
   if key=='root' and valid(part)then pcall(function()
    part:SetAbsolute(false,false,false);part:SetComponentTickEnabled(true)
    part:SetHiddenInGame(false,false);part:SetVisibility(true,false)
   end)end
  elseif valid(part)then
   pcall(function()part:SetVisibility(false,false)end)
   pcall(function()part:K2_DestroyComponent(part)end)
  end
  s[key]=nil
 end
 s.rig261=nil;s.rig251=nil;s.tint251=nil;s.direct259=nil;s.expired259=true
end
local function prune259(z)
 for i=#z.slots,1,-1 do if z.slots[i].expired259 then table.remove(z.slots,i)end end
end
local function visible259(s,hidden)
 if s.direct259 then
  if valid(s.root) and s.hidden259~=hidden then
   
   s.root:SetHiddenInGame(hidden,not s.primary275)
   if s.primary275 and valid(s.blade251)then s.blade251:SetHiddenInGame(hidden,false)end
   s.hidden259=hidden
  end
 elseif valid(s.actor)then s.actor:SetActorHiddenInGame(hidden)end
end

local function arm261(s,x,now,f)
 local shot=s.shot258
 local begin=s.bow186
 local released=shot and (not begin or shot>=begin)
 local active=not released and (s.usingBow or (s.draw258 and now<s.draw258))
 if s.deadAt or s.capturing or s.recall108 then active=false;x.start=nil;x.finish=nil;s.bow186=nil;s.shot258=nil;s.draw258=nil end
 if active then
  x.start=x.start or begin or now
  x.finish=nil
 elseif x.start and not x.finish then
  x.finish=released and shot or now
 end
 local age=x.start and math.max(0,now-x.start)or 0
 local w=math.min(1,age/.12)
 if x.finish then
  w=w*math.max(0,1-(now-x.finish)/.16)
  if w<=0 then x.start=nil;x.finish=nil end
 end
 if w>0 and (not x.sampleAt or now-x.sampleAt>=.032 or x.weight==0) then
  local F=_G.MC_FIDELITY_J
  f.bowAiming=true;f.attackProgress=0;f.aggressive=false
  local pose=F.frame(s.x4,f)
  local r,l=pose[x.right].rotation,pose[x.left].rotation
  x.a.RightAim={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll}
  x.a.LeftAim={Pitch=l.Pitch,Yaw=l.Yaw,Roll=l.Roll}
  x.sampleAt=now
 end
 if x.weight~=w then x.a.ActionWeight=w;x.weight=w end
 local stage=active and (age>=.9 and 2 or age>=.65 and 1 or 0)or -1
 if x.stage~=stage then
  local mesh=x.meshes[stage]or x.meshes[-1]
  s.blade251:SetStaticMesh(mesh);s.blade251:SetMaterial(0,mesh:GetMaterial(0))
  x.stage=stage
  if stage>=0 and not Z.draw261 then Z.draw261=true;ctx.log('MC261 JAVA DRAW')end
  if released and not Z.shot261 then Z.shot261=true;ctx.log('MC261 ARROW RELEASE')end
 end
end
local function attach261(s)
 local host=s.direct259
 local name=UE.FindOrAddFName
 local body=s.main291 and s.root or host:AddComponentByClass(UE.Object('/Script/Engine.SkeletalMeshComponent'),false,tf(),false)
 s.body251=body
 assert(valid(body));if not s.main291 then body:SetCollisionEnabled(0);body:SetGenerateOverlapEvents(false)
 body:SetSkinnedAssetAndUpdate(Z:asset('/Game/PC256/skeleton/Body.Body'),true)
 body:SetAnimClass(Z:asset('/Game/PC256/skeleton/Archer261.Archer261_C'))
 body.VisibilityBasedAnimTickOption=2 end
 if not s.main291 then assert(body:K2_AttachToComponent(s.root,name('None'),2,2,2,false))end
 body:SetComponentTickEnabled(true)
 local a=body:GetAnimInstance()
 assert(valid(a) and a.Stride~=nil and a.ActionWeight~=nil and a.RightAim and a.LeftAim,'archer graph')
 local x={a=a,meshes={}}
 x.mid=body:CreateDynamicMaterialInstance(0,body:GetMaterial(0),name('None'))
 for i,m in ipairs(s.models)do
  if m.name=='right_arm'then x.right=i elseif m.name=='left_arm'then x.left=i end
  if m.heldK=='MC_Bow'then x.model=m end
 end
 assert(x.right and x.left and x.model)
 local bow=host:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false)
 s.blade251=bow
 assert(valid(bow));bow:SetMobility(2);bow:SetCollisionEnabled(0);bow:SetGenerateOverlapEvents(false)
 assert(bow:K2_AttachToComponent(body,name('right_arm'),2,2,2,false))
 x.meshes[-1]=Z:asset(x.model.mesh)
 for i=0,2 do
  local ok,m=pcall(Z.asset,Z,'/Game/PalCraftBow22/SM_BowPull'..i..'.SM_BowPull'..i)
  if ok and valid(m)then x.meshes[i]=m else ctx.log('MC261 missing stage '..i)end
 end
 bow:SetStaticMesh(x.meshes[-1]);bow:SetMaterial(0,x.meshes[-1]:GetMaterial(0));x.stage=-1
 dofile(ctx.base..'/equipmentK.lua').apply({models={x.model},parts={bow}},UE)
 s.heldItemK='MC_Bow'
 s.rig261=x
 _G.MC_FIDELITY_J=_G.MC_FIDELITY_J or dofile(ctx.base..'/costume_fidelity_x4.lua')
 s.x4=_G.MC_FIDELITY_J.new('skeleton')
 s.headPitch=0;s.headYaw=0;s.speed=0;s.bornAt=os.clock()
 bow:SetHiddenInGame(false,false);bow:SetVisibility(true,false);body:SetVisibility(true,false)
end
local function drive261(s,now,dt)
 local x=s.rig261
 assert(valid(x.a)and valid(s.blade251) and valid(s.body251),'component retired')
 local f=fidelity:input(s,now,dt)
 local hurt=now<math.max(s.hitUntil or 0,s.flashUntil or 0) and 1 or 0
 if x.hurt~=hurt and valid(x.mid)then x.mid:SetScalarParameterValue(UE.FindOrAddFName('Hurt'),hurt);x.hurt=hurt end
 local a=x.a
 local cycle=f.walkAnimationPos*(.6662/(2*math.pi))%1
 if x.cycle~=cycle then a.Cycle=cycle;x.cycle=cycle end
 if x.stride~=f.walkAnimationSpeed then a.Stride=f.walkAnimationSpeed;x.stride=f.walkAnimationSpeed end
 a.RestTime=6-math.abs(6-(now-s.bornAt)%12)
 if x.yaw~=f.headYaw or x.pitch~=f.headPitch then
  a.Facing={Pitch=-f.headPitch,Yaw=f.headYaw,Roll=0};x.yaw=f.headYaw;x.pitch=f.headPitch
 end
 arm261(s,x,now,f)
end

function Z:body259(host,id)
 local bow=id=='MC_Skeleton'
 local kind=species[id] and species[id].kind
 local more=kind and schema263[kind]
 local world=UE.worldScope65 and UE.worldScope65.id
 if (not more and not bow and id~='MC_Zombie') or type(world)~='string' or #world~=32 or not world:match('^%x+$')
  or (more and (failed263[kind] or disabled256[kind])) or (bow and self.disabled261) or (id=='MC_Zombie' and (self.disabled259 or self.fallback251)) or (UE.raid31 and UE.raid31.active)
  or not valid(host) or not valid(host.RootComponent) or #self.slots>=56 then return end
 local k=more and kind or bow and 'skeleton' or 'zombie'
 local s={direct259=host,kind=k,models=modelTable[k],parts={}}
 local ok,why=pcall(function()
  if k=='warden'and host:GetClass():GetFullName():find('BP_PC_Warden290_C',1,true)then
   s.primary275=true;s.root=host.Mesh
  elseif host:GetClass():GetFullName():find('/Game/Fleet29[15]/BP_'..id:sub(4)..'%.')then
   s.donor295=host:GetClass():GetFullName():find('/Game/Fleet295/',1,true)~=nil
   s.primary275=true;s.main291=true;s.name291=id:sub(4);s.root=host.Mesh
  else s.root=host:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false)end
  assert(valid(s.root));s.root:SetMobility(2)
  if more then attach263(s)
  else
   if bow then attach261(s)else attach251(self,s)end
   assert((s.rig251 or s.rig261) and valid(s.blade251))
  end
  for _,c in ipairs({s.root,s.body251,s.blade251})do
   assert(c:GetOwner():GetAddress()==host:GetAddress(),'component owner')
  end
  visible259(s,true)
 end)
 if not ok then
  dispose259(s);if more then failed263[k]=true;ctx.log("MC263 FALLBACK "..k.." "..tostring(why));return elseif bow then self.disabled261=true else self.disabled259=true end
  ctx.log((bow and 'MC261 FALLBACK ' or 'MC259 FALLBACK ')..tostring(why));return
 end
 self.slots[#self.slots+1]=s
 if more then
  if not logged263[k]then logged263[k]=true;ctx.log("MC263 DIRECT "..k)end
 elseif bow then
  if not self.logged261 then self.logged261=true;ctx.log('MC261 DIRECT skeleton')end
 elseif not self.logged259 then self.logged259=true;ctx.log('MC259 DIRECT zombie')end
 return s
end
local function montage259(s,x,a,t,weight)
 local c=x.charge
 if x.play259 and (x.play259~=c or weight<=0 or not c or c.done)then
  local m=x.m259;x.play259=nil;x.m259=nil
  if valid(m)then a:Montage_Stop(.04,m)end
 end
 if not c or not c.contact or c.done or weight<=0 then return false end
 if x.play259==c then
  if not valid(x.m259) or not a:Montage_IsPlaying(x.m259)then return false end
  if t>=17/60 and not c.normal259 then
   a:Montage_SetPlayRate(x.m259,1);c.normal259=true
  end
  return true
 end
 if c.tried259 or t>=17/60 then return false end
 c.tried259=true
 local rate=(17/60-.04)/math.max(.001,c.contact-c.release)
 local m=a:PlaySlotAnimationAsDynamicMontage(Z:asset('/Game/Body251/Strike.Strike'),UE.FindOrAddFName('DefaultSlot'),.025,.10,rate,1,-1,t)
 if not valid(m)then return false end
 x.m259=m;x.play259=c
 if not Z.loggedSwing259 then Z.loggedSwing259=true;ctx.log('MC259 MONTAGE zombie')end
 return true
end

local function drive251(s,now,dt)
 local x=s.rig251
 local a=x.instance
 if not valid(a)then return false end
 local f=fidelity:input(s,now,dt)
 local t,weight,e=swing255(s,x,now)
 if s.direct259 and not x.no259 and (x.charge or x.play259) then
  local ok,playing=pcall(montage259,s,x,a,t,weight)
  if ok and playing then weight=0
  elseif not ok then x.no259=true;ctx.log('MC259 SLOT FALLBACK '..tostring(playing))end
 end
 local cycle=(f.walkAnimationPos*(.6662/(2*math.pi)))%1
 if x.cycle~=cycle then a.Cycle=cycle;x.cycle=cycle end
 if x.gait~=f.walkAnimationSpeed then a.Stride=f.walkAnimationSpeed;x.gait=f.walkAnimationSpeed end
 
 a.RestTime=10-math.abs(10-(now-s.bornAt)%20)
 if x.weight~=weight then a.ActionWeight=weight;x.weight=weight end
 if weight>0 and x.swing~=t then a.Swing=t;x.swing=t end
 if x.yaw~=f.headYaw or x.pitch~=f.headPitch then
  a.Facing={Pitch=-f.headPitch,Yaw=f.headYaw,Roll=0};x.yaw=f.headYaw;x.pitch=f.headPitch
 end
 local hurt=now<(s.hitUntil or s.flashUntil or 0)and 1 or 0
 if x.hurt~=hurt then x.mid:SetScalarParameterValue(UE.FindOrAddFName('Hurt'),hurt);x.hurt=hurt end
 if not s.main291 and x.lunge~=e then
  
  local p=math.rad(-9*e)
  _G.MC_OUT_K('K2_SetRelativeLocation',s.body251,vec(17*e+150*math.sin(p),0,150*(1-math.cos(p))),false,ignoredHitJ(),true)
  _G.MC_OUT_K('K2_SetRelativeRotation',s.body251,{Pitch=-9*e,Yaw=0,Roll=0},false,ignoredHitJ(),true)
  x.lunge=e
 end
 return true
end

 function Z:rehearse258(s,now,dt,native)
  if not now then exit256(s);clear251(s);return end
  if s.rig251 then assert(drive251(s,now,dt));return 'skeletal' end
  if native then draw256(s,now,dt);return 'skeletal' end
  exit256(s)
  fidelity:animate(s,now,dt)
  return 'action'
 end
 function Z:visual(e,definition,host)
  self:pool(e)
  local selected
  
  local want251=definition and definition.kind
  for _,slot in ipairs(self.slots)do
   if not slot.host and not slot.fixtureJ and valid(slot.actor)then
    if slot.kind==want251 then selected=slot;break end
    selected=selected or slot
   end
  end
  if not selected then
   for _,s in ipairs(self.slots)do
    if not s.direct259 and s.recall108 and s.recall108.finished and valid(s.host)and s.host.bHidden and not s.host:GetActiveActorFlag()then
     self:release(s,'inactive-pool',false);selected=s;break
    end
   end
  end
  if not selected then
   local kind=definition and definition.kind
   local extra=kind=='zombie'or kind=='creeper'or kind=='spider'or kind=='skeleton'
   local pooled263=0
   for _,row in ipairs(self.slots)do if not row.direct259 and not row.expired259 then pooled263=pooled263+1 end end
   if pooled263>=(extra and 12 or 8)then

    local player=e.player:K2_GetActorLocation();local at=host:K2_GetActorLocation()
    local distance=function(p)return math.sqrt((p.X-player.X)^2+(p.Y-player.Y)^2+(p.Z-player.Z)^2)end
    local threshold=distance(at)+600;local farthest
    for _,candidate in ipairs(self.slots)do
     if not candidate.direct259 and valid(candidate.host)and valid(candidate.parameter)and not candidate.capturing then
      local p=candidate.parameter:GetIndividualParameter()
      local owner=valid(p)and p.SaveParameter.OwnerPlayerUId
      if owner and owner.A==0 and owner.B==0 and owner.C==0 and owner.D==0 then
       local d=distance(candidate.host:K2_GetActorLocation())
       if d>threshold then threshold=d;farthest=candidate end
      end
     end
    end
    if not farthest then return end
    self:release(farthest,'nearer-host',true);selected=farthest
   end
  end
  if not selected then
   local g=UE.Object('/Script/Engine.Default__GameplayStatics');local p=e.player:K2_GetActorLocation();local t=tf(p.X,p.Y,p.Z)
   local a=g:BeginDeferredActorSpawnFromClass(e.world,UE.Object('/Script/Engine.Actor'),t,1,nil);assert(valid(a));a=g:FinishSpawningActor(a,t)
   a.Tags={UE.FindOrAddFName('MC77Costume')};a:SetActorEnableCollision(false);a:SetActorHiddenInGame(true)
   local root=a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);root:SetMobility(2)
   selected={actor=a,root=root,parts={}};self.slots[#self.slots+1]=selected
  end
  local old251=selected.warm251
  selected.warm251=nil
  local s=selected;s.kind=(definition or species.MC_Zombie).kind;s.models=modelTable[s.kind]
  s.root:SetAbsolute(false,false,false);s.root:SetRelativeScale3D(vec(1,1,1))
  if s.kind=='zombie' and host and not (UE.raid31 and UE.raid31.active) and not self.fallback251 then
   local ok,err=pcall(attach251,self,s)
   if ok then
    if not self.loaded251 then self.loaded251=true;record('SKELETAL251',s)end
    return s
   end
   self.fallback251=true;ctx.log('BODY251 fallback '..tostring(err))
   old251=nil
  end
  clear251(s)

  local reuse251=old251 and old251.models==s.models and host and not (UE.raid31 and UE.raid31.active)
  if reuse251 then
   for i,d in ipairs(s.models)do
    local c=s.parts[i]
    if not valid(c) or (d.mesh and not valid(c.StaticMesh)) or
       (d.x4 and d.mesh and not valid(old251.materials[i])) then reuse251=false;break end
   end
  end
  if reuse251 then
   s.rebind251=old251.materials
  else
  
  for i,d in ipairs(s.models)do
   local c=s.parts[i]
   if not valid(c)then
    c=s.actor:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false)
    s.parts[i]=c;c.ComponentTags={UE.FindOrAddFName('MC77Part:'..i)};c:SetMobility(2);c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false)
    assert(c:K2_AttachToComponent(s.root,UE.FindOrAddFName('None'),2,2,2,false))
   end
   c:SetAbsolute(false,false,false);assert(c:K2_AttachToComponent(s.root,UE.FindOrAddFName('None'),2,2,2,false))
   c:SetRelativeScale3D(vec(1,1,1));c:SetHiddenInGame(false,false)
   if d.mesh then
    local asset=self:asset(d.mesh);c:SetStaticMesh(asset)
    assert(valid(c.StaticMesh)and c.StaticMesh:GetAddress()==asset:GetAddress(),'MCJ mesh assignment mismatch')
    c:SetMaterial(0,c.StaticMesh:GetMaterial(0))
   else c:SetStaticMesh(nil)end
   c:SetVisibility(true,false)
   if d.parent then assert(c:K2_AttachToComponent(s.parts[d.parent],UE.FindOrAddFName('None'),2,2,2,false))end
   _G.MC_OUT_K('K2_SetRelativeLocation',c,d.location,false,ignoredHitJ(),true);_G.MC_OUT_K('K2_SetRelativeRotation',c,d.rotation,false,ignoredHitJ(),true)
   if d.equipmentJ and not d.heldK then local h=dofile(ctx.base..'/item_display66.lua').skeleton_bow.right;local p=h.Translation;_G.MC_OUT_K('K2_SetRelativeTransform',c,{Rotation=h.Rotation,Translation=vec(p.X,p.Y,p.Z-75),Scale3D=h.Scale3D},false,ignoredHitJ(),true)end
  end
  end
  dofile(ctx.base..'/equipmentK.lua').apply(s,UE)
  for i=#s.models+1,#s.parts do s.parts[i]:SetVisibility(false,false)end
  s.bornAt=os.clock();s.speed=0;fidelity:bind(s);record('POOL',s);return s
 end
 function Z:release(s,reason,restore)
  if s.link275 then self.wardenC:drop275(s)end
  if self.events108b then self.events108b.golem:clear(s)end
  if self.creeper103 then self.creeper103:clear(s)end
  if self.bossD then self.bossD:clear(s)end
  if self.wardenC then self.wardenC:clear(s)end
  if self.hostiles107 then self.hostiles107:clear(s)end
  passiveFlee:release(s)
  ride106:release(s)
  farmCapture:release(s)
  if valid(s.actor)then s.actor:SetActorHiddenInGame(true);s.actor:K2_DetachFromActor(1,1,1)end
  if restore and valid(s.host)and valid(s.mesh)then
   lifecycle108:mask(s) 
   if valid(s.capsule)and s.oldRadius then s.capsule:SetCapsuleSize(s.oldRadius,s.oldHalf,true)end
   if valid(s.sound)then s.sound:SetOutputBusVolume(UE.FindOrAddFName('MinecraftZombie77'),1)end
   if valid(s.ak)and s.oldAttenuation then s.ak:SetAttenuationScalingFactor(s.oldAttenuation)end
  end
  if s.address then self.hosts[s.address]=nil end
  s.warm251=nil
  if not s.direct259 and not s.rig251 and reason=='distance' and (s.kind=='zombie' or fleet256[s.kind]) and not s.normalMaterial105 and not s.materialVariant and not s.armorE and not (UE.raid31 and UE.raid31.active)
    and not s.fixtureJ and not s.capturing and not s.recall108 and not s.deadAt
    and s.x4 and s.x4.materials then
   s.warm251={models=s.models,materials=s.x4.materials}
  end
  exit256(s)
  clear251(s)
  dispose259(s)
  record('RELEASE_'..reason,s)
  s.foe258=nil;s.last258=nil;s.shot258=nil;s.draw258=nil
  s.field320=nil;s.hit320=nil;s.observer320=nil;s.warn320=nil
  s.host=nil;s.address=nil;s.mesh=nil;s.parameter=nil;s.action=nil;s.capsule=nil;s.sound=nil;s.sample=nil;s.pose=nil;s.red=nil;s.lastAction=nil;s.deadAt=nil;s.lastHP=nil;s.capturing=nil
  s.recall108=nil;s.footing108=nil;s.owned108=nil;s.x4=nil;s.specialCast186=nil;s.solo186=nil;s.aim186=nil;s.dive186=nil;s.cast186=nil;s.bow186=nil;s.rideFA=nil;s.signature186=nil;s.check186=nil;s.cadence186=nil;s.archerVA=nil
  s.ak=nil;s.oldAttenuation=nil;s.fuseStart=nil;s.fuseScale=nil;s.materialVariant=nil
 end
 function Z:mute(s)
  if valid(s.sound)then return end

  if valid(s.ak)then return end
  local ak=s.host:GetComponentByClass(UE.Object('/Script/Pal.PalAkComponent'))
  if valid(ak)then
   s.oldAttenuation=ak.AttenuationScalingFactor;ak:SetAttenuationScalingFactor(.001);s.ak=ak;record('VOICE_RADIUS_REDUCED',s);return
  end
  local c=s.host:GetComponentByClass(UE.Object('/Script/Pal.PalSoundPlayerComponent'))
  if not valid(c)then return end
  local slot=c.PalSoundSlotCache
  if valid(slot)then local sound=slot:GetSoundPlayer();if valid(sound)then sound:SetOutputBusVolume(UE.FindOrAddFName('MinecraftZombie77'),0);s.sound=sound;record('VOICE_MUTED',s)end end
 end
 function Z:bind(a,e,id)
  if self.bindFrameG==T.frameCounter or not self:prepareG(id)then return end
  self.bindFrameG=T.frameCounter;self.lastBindG=os.clock()
  local s=self:body259(a,id) or self:visual(e,species[id],a);if not s then return end
  if self.bossD then self.bossD:clear(s)end
  if self.wardenC then self.wardenC:clear(s)end
  if self.hostiles107 then self.hostiles107:clear(s)end
  s.specialCast186=nil;s.solo186=nil;s.aim186=nil;s.dive186=nil;s.cast186=nil;s.bow186=nil;s.rideFA=nil;s.signature186=nil;s.check186=nil;s.cadence186=nil;s.archerVA=nil;s.species=id;s.definition=species[id];s.bowEquipped=s.kind=='skeleton';s.usingBow=false;s.bowDraw=nil
  s.host=a;s.address=a:GetAddress();s.mesh=a.Mesh;s.parameter=a.CharacterParameterComponent;s.action=a:GetActionComponent();s.capsule=a.CapsuleComponent
  s.nativeVisible=s.mesh:IsVisible();s.bornAt=os.clock();s.walk=0;s.walkWeight=0;s.pose={};s.sampleDue=0;s.soundDue=0;s.hp=nil;s.lastHP=nil;s.deadAt=nil;s.lastAction=nil;s.scale=nil
  if s.kind=='sheep'or s.kind=='cat'or s.kind=='wolf'or s.kind=='horse'then
   self.variantsJ=self.variantsJ or dofile(ctx.base..'/variantsJ.lua');local g=s.parameter:GetIndividualParameter():GetPalId().InstanceId
   local index=s.kind=='sheep'and self.variantsJ.naturalSheep(g)or(s.kind=='wolf'and self.variantsJ.seed(g,9)*3+1 or self.variantsJ.seed(g,#self.variantsJ.setsK[s.kind])+1)
   self.variantsJ.apply(s,index,UE,function(p)return self:asset(p)end)
  end
  if self.identity186 then self.identity186.cancel197(s)end
  s.lastAction=nil;s.bow186=nil;s.poseRange144=nil;s.lastActionObject=nil;s.attackStart=nil;s.aggressive=false;s.actionHistory={};s.attackCount103=0;s.fuseStart=nil;s.fuseScale=nil;s.materialVariant=nil
  s.lastMotionPosition=nil;s.lastMotionAt=nil;s.panicUntil=nil;s.motionHistory={};s.flee101=nil;s.lastFlee101=nil;s.passive101=nil;s.fleeRotation101=nil
  s.bossPoseD=nil;s.bossHistoryD=nil;s.fixtureD=nil;s.headLocal286=nil;s.lookBodyT=nil;s.lookHeadT=nil;s.rootYawT=nil;s.lookTargetT=nil;s.lookAbsoluteT=not s.primary275
  s.bossAppliedE=nil;s.bossDesiredE=nil;s.bossRootAppliedE=nil;s.bossWriteCursorE=nil;s.armorE=nil;s.armorMaterialsRetainedOA=nil
  s.normalMaterial105=nil;s.hitMaterial105=nil;s.coat106=nil;s.seatPartI=nil;s.seatMaterialI=nil
  if s.kind=='rabbit'and a:K2_GetActorLocation().X < -450000 then
   s.normalMaterial105=self:asset('/Game/MinecraftCreatures105/MI_MC_rabbitdesert.MI_MC_rabbitdesert')
   s.hitMaterial105='/Game/MinecraftCreatures105/MI_MC_rabbitdesert_hit.MI_MC_rabbitdesert_hit'
   for i,m in ipairs(s.models)do if m.mesh then s.x4.materials[i]:SetTextureParameterValue(UE.FindOrAddFName('Tex'),self:asset('/Game/MinecraftCreatures105/T_MC_RabbitDesert.T_MC_RabbitDesert'))end end
  end
  s.oldRadius=s.capsule:GetUnscaledCapsuleRadius();s.oldHalf=s.capsule:GetUnscaledCapsuleHalfHeight()
  s.recall108=nil;s.footing108=nil;s.owned108=lifecycle108.owned(s)
  s.fieldScaleFA=nil;s.party267=nil;s.scan267=nil;s.press267=nil;s.consumed267=nil;s.peace267=nil;s.warn267=nil;s.callAt267=nil;s.mountWarn267=nil;s.nextCharge269=nil;s.reserved272=nil;s.scaleNote272=nil;s.responses274=nil;s.responseCount274=nil;s.logs274=nil;s.logs268=nil;s.probe268=nil;s.source268=nil;s.until268=nil;s.error268=nil

  local before=a:K2_GetActorLocation();local oldHalf=s.capsule:GetScaledCapsuleHalfHeight()
  local scale=a:GetActorScale3D()
  if not s.owned108 then
   s.capsule:SetCapsuleSize((s.definition.radius or 30)/math.max(.01,math.abs(scale.X)),(s.definition.half or 97.5)/math.max(.01,math.abs(scale.Z)),true)
   before.Z=before.Z-oldHalf+s.capsule:GetScaledCapsuleHalfHeight();_G.MC_OUT_K('K2_SetActorLocation',a,before,false,ignoredHitJ(),true)
  end
  s.baseMeshScale=math.max(.01,math.abs(s.mesh.DefaultScale3D.Z))
  if not s.primary275 then assert(s.root:K2_AttachToComponent(a.RootComponent,UE.FindOrAddFName('None'),2,2,2,false))end

  s.root:SetAbsolute(false,s.lookAbsoluteT,false)
  lifecycle108:footing(s)
  _G.MC_OUT_K('K2_SetRelativeRotation',s.root,{Pitch=0,Yaw=s.primary275 and (s.donor295 and s.kind=='enderdragon' and 0 or -90) or a:K2_GetActorRotation().Yaw,Roll=0},false,ignoredHitJ(),true)
  s.mesh.VisibilityBasedAnimTickOption=0;s.mesh:SetComponentTickEnabled(true);s.mesh.bPauseAnims=false;s.mesh:SetVisibility(s.primary275==true,false)
  lifecycle108:mask(s)
  farmCapture:bind(s);ride106:bind(s,self);farmGround:check(a,e,id)
  self.hosts[s.address]=s;self.events108b:bind(s);self:mute(s);record('BOUND',s)
 end

 function Z:removeWildHostile(a,e,id,now)
  local policy=self.hostileScopeOwner22
  if not policy then policy=dofile(ctx.base..'/hostile_scope.lua');self.hostileScopeOwner22=policy end
  if not policy.species[id]or not a:GetActiveActorFlag()then return false end
  local c=a.CharacterParameterComponent;local p=c:GetIndividualParameter()
  if not valid(p)or c:IsDead()or c:GetIsCapturedProcessing()then return false end
  local owner=p.SaveParameter.OwnerPlayerUId
  if not owner or owner.A~=0 or owner.B~=0 or owner.C~=0 or owner.D~=0 then return false end
  if now>=(self.hostileHourAtOwner22 or 0)then
   self.hostileHourOwner22,self.hostileStartOwner22,self.hostileEndOwner22=policy.clock(UE,valid,e.player)
   self.hostileHourAtOwner22=now+.5
  end
  local position182=a:K2_GetActorLocation()
  local reason=policy.reason(id,false,false,self.hostileHourOwner22,policy.inside(ctx.island,position182),self.hostileStartOwner22,self.hostileEndOwner22)
  if not reason then

   if not (UE.raid31 and UE.raid31.active)and(id=='MC_Zombie'or id=='MC_Skeleton'or id=='MC_Creeper'or id=='MC_Spider')then
    return false,position182
   end
   return false
  end

  owner=c:GetIndividualParameter().SaveParameter.OwnerPlayerUId
  if not owner or owner.A~=0 or owner.B~=0 or owner.C~=0 or owner.D~=0 or c:GetIsCapturedProcessing()then return false end
  local address=a:GetAddress();local lease=self.hosts[address]
  if lease then self:release(lease,'HOSTILE_'..reason,true)end
  self:forget148(address)
  a:K2_DestroyActor()
  ctx.log('MC_OWNER_WILD_HOSTILE_REMOVE species='..id..' reason='..reason..' visual='..tostring(lease~=nil))
  return true
 end
 
 function Z:consider(a,e)
  if not valid(a)then return end
  local class=UE.Object('/Script/Pal.PalMonsterCharacter')
  if not a:IsA(class)then return end
  local world=a:GetWorld()
  if not valid(world)or world:GetAddress()~=e.world:GetAddress()then return 'gone' end
  if not valid(a.Mesh)or not valid(a.CharacterParameterComponent)then return 'retry' end
  local p=a.CharacterParameterComponent:GetIndividualParameter()
  if not valid(p)then return 'retry' end
  local id=p:GetCharacterID():ToString();if not species[id]then return 'gone' end
  local address=a:GetAddress()
  if not rawequal(self.candidates[address],a)or not self.names148[address]then
   local old=self.names148[address]
   if old then self.knownNames[old]=nil end
   local name=a:GetFullName()
   self.candidates[address]=a;self.names148[address]=name;self.knownNames[name]=true
  end
  local removed182,sampled182=self:removeWildHostile(a,e,id,os.clock())
  if removed182 then return end

  local at,player=sampled182 or a:K2_GetActorLocation(),self.playerPoint148 or e.player:K2_GetActorLocation()
  self.playerPoint148=player

  local keep251=self.hosts[address] and self.hosts[address].species==id and not (UE.raid31 and UE.raid31.active)
  if (at.X-player.X)^2+(at.Y-player.Y)^2+(at.Z-player.Z)^2>(keep251 and 6600^2 or 6000^2) then
   if self.hosts[address]then self:release(self.hosts[address],'distance',true)end
   return
  end
  if species[id].farm or species[id].ground then farmGround:check(a,e,id,at)end
  if not self.hosts[address]and a:GetActiveActorFlag()and not a.bHidden then self:bind(a,e,id)end
 end

 function Z:enqueue148(object,custom)
  local q=custom and self.priority148 or self.pending
  if #q<128 then q[#q+1]={object=object,epoch=T.epoch}
  else self.overflow148=(self.overflow148 or 0)+1 end
 end
 function Z:forget148(address)
  local name=self.names148[address]
  if name then self.knownNames[name]=nil;self.names148[address]=nil end
  self.candidates[address]=nil
  self.candidateCursorG=nil
 end
 function Z:drain148(queue,e,limit,deadline)
  for i=1,math.min(limit,#queue)do
   if i>1 and os.clock()>deadline then break end
   local row=table.remove(queue,1)
   if row and row.epoch==T.epoch and self:consider(row.object,e)=='retry'and(row.attempts or 0)<10 then
    row.attempts=(row.attempts or 0)+1;queue[#queue+1]=row
   end
  end
 end
 function Z:resolveHosts(e)
  self.playerPoint148=nil
  if self.reacquire then
   self.reacquire=nil;self.reacquireG={}
   for name in pairs(self.knownNames)do self.reacquireG[#self.reacquireG+1]=name end
   self.knownNames={}
  end
  local holder=e.controller.BP_OtomoPalHolderComponent
  if valid(holder)then self:consider(holder:TryGetSpawnedOtomo(),e)end
  local deadline=os.clock()+.00065
  self:drain148(self.priority148,e,#self.pending>0 and 3 or 4,deadline)
  self:drain148(self.pending,e,#self.priority148>0 and 1 or 3,deadline)
  if self.overflow148 then
   ctx.log('PC148_HOST_BACKLOG skipped='..self.overflow148)
   self.overflow148=nil
  end
  if self.reacquireG and #self.reacquireG>0 then
   local a=StaticFindObject(table.remove(self.reacquireG))
   if self:consider(a,e)=='retry'then self:enqueue148(a,true)end
  end
  for _=1,3 do
   local address,a=next(self.candidates,self.candidateCursorG)
   if not address then self.candidateCursorG=nil;break end
   self.candidateCursorG=address
   if not valid(a)or self:consider(a,e)=='gone'then self:forget148(address)end
  end
  self.playerPoint148=nil
 end

local function distance267(p,q)
 return (p.X-q.X)^2+(p.Y-q.Y)^2+(p.Z-q.Z)^2
end
local boss267={MC_Warden='warden',MC_EnderDragon='enderdragon',MC_Wither='wither'}
local function target267(s,e,a,keep)
 if not Z.identity186.canHit197(s,e,a,valid) or a.bHidden or not a:GetActiveActorFlag() then return end
 if a:IsA(UE.Object('/Script/Pal.PalPlayerCharacter')) then return end
 local q=a:K2_GetActorLocation()
 local p=s.host:K2_GetActorLocation()
 local w=s.kind=='warden'
 local range=w and (keep and 2300 or 2100) or (keep and 4700 or 3000)
 local dist=distance267(p,q)
 if dist>range*range or (w and math.abs(p.Z-q.Z)>600)then return end
 if distance267(e.player:K2_GetActorLocation(),q)>(keep and 4000 or 2600)^2 then return end
 return dist
end
function Z:hold267(s,e,a,now)
 if (UE.raid31 and UE.raid31.active) or not s.owned108 or not s.party267 or s.peace267 or not valid(a)then return false end
 local ok,d=pcall(target267,s,e,a,true)
 return ok and d~=nil
end
local function mount267(s,e,now)
 local pc=e.controller
 if not Z.key267 then Z.key267={KeyName=UE.FindOrAddFName('F')}end
 local down=pc:IsInputKeyDown(Z.key267)
 if not down then s.press267=nil;s.consumed267=nil;return end
 if s.consumed267 then return end
 if pc.bShowMouseCursor or not ctx.canInteract(e)then s.consumed267=true;return end
 local riding=pc:IsRiding()
 if not s.press267 then s.press267={at=now,riding=riding};return end
 if riding~=s.press267.riding then s.consumed267=true;return end
 if now-s.press267.at<.55 or s.dive186 then return end
 local rider=e.player:GetComponentByClass(UE.Object('/Script/Pal.PalRiderComponent'))
 if not valid(rider) then return end
 if riding then
  local a=rider:GetRindingActor()
  if valid(a)and a:GetAddress()==s.address and not rider:IsDisableGetOff()then
   s.consumed267=true
   local ok=rider:GetOff(false,false)
   ctx.log('MC267 GETOFF '..s.species..' accepted='..tostring(ok))
  end
  return
 end
 local marker=s.host:GetComponentByClass(UE.Object('/Script/Pal.PalRideMarkerComponent'))
 if not valid(marker) or marker:IsDisableRideByMarker() or rider:IsDisableRide() or valid(marker:GetRiderCharacter())then return end
 local p,q=s.host:K2_GetActorLocation(),e.player:K2_GetActorLocation()
 if distance267(p,q)>750^2 then
  if distance267(p,q)>=3500^2 then return end
  if now>=(s.callAt267 or 0)then
   local ai=s.host:GetController()
   if valid(ai)then
    ai:WaitForSeconds(0);ai:PalMoveToLocation(q,230,false,false,false,false,nil,false)
    s.callAt267=now+.45
   end
  end
  return true
 end
 if Z.bossD:blocked(s,e,p,q,e.player)then return end
 s.consumed267=true
 local ok=rider:Ride(marker,false)
 ctx.log('MC267 RIDE '..s.species..' accepted='..tostring(ok))
 return ok
end
local function unwrap267(a)return a:get()end
local function select267(s,e,order)
 local p=s.host:K2_GetActorLocation()
 local out={}
 _G.MC_OUT_K('SphereOverlapActors',UE.GetKismetSystemLibrary(),e.player,p,s.kind=='warden'and 2100 or 3000,{2},UE.Object('/Script/Pal.PalCharacter'),{s.host,e.player},out)
 local enemy=UE.Object('/Script/Pal.Default__PalUtility')
 local monster=UE.Object('/Script/Pal.PalMonsterCharacter')
 local best,chosen
 for _,a in ipairs(out)do
  local ok,v=pcall(unwrap267,a);if ok then a=v end
  local safe,d=pcall(target267,s,e,a,false)
  if safe and d and (not best or d<best) and
    ((order==1 and a:IsA(monster)) or enemy:IsEnemy(e.player,a) or enemy:IsEnemy(s.host,a)) and
    not Z.bossD:blocked(s,e,p,a:K2_GetActorLocation(),a)then
   best=d;chosen=a
  end
 end
 return chosen
end

local function combat268(action)
 if not valid(action) or not action:IsA(UE.Object('/Script/Pal.PalAIActionCombatBase')) then return end
 local m=action.CombatModule
 if valid(m) then
  if not m:IsBattleMode() then return nil,'idle' end
  local a=m:GetTargetActor()
  if valid(a)then return a,'combat' end
 end
 if valid(action.TargetActor) then return action.TargetActor,'action' end
 return nil,'idle'
end
local function direct268(h)return h:GetDirectOrderTarget()end
local function brain268(s)
 local ai=s.host:GetController()
 if not valid(ai)then return end
 local ac=ai:GetAIActionComponent()
 if not valid(ac)then return end
 local a,k=combat268(ac:GetCurrentTopParentAction_BP())
 if k then return a,k end
 return combat268(ac:GetCurrentAction_BP())
end
local function pick268(s,e,h,now)
 local ok,a=pcall(direct268,h)
 local stale=ok and valid(a)
 if stale and Z:hold267(s,e,a,now)then return a,'direct' end
 local got,t,k=pcall(brain268,s)
 if got and k and Z:hold267(s,e,t,now)then return t,k end
 if stale then return nil,'stale' end
 if got and k then return nil,'idle' end
 if not got and not s.error268 then s.error268=true;ctx.log('MC268 AI unavailable '..tostring(t))end
end

local function reserve272(s)
 local id=Z.identity186.resolve186('Unique_Gorilla_GroundPunch')
 local ai=s.host:GetController()
 local slots=valid(ai)and ai.SkillSlot
 if not id or not valid(slots)then return false end
 local n=slots:FindSlotIndexByWazaID(id)
 if not n or n<0 or not slots:IsValidSkill(n)or slots:GetWazaType(n)~=id then return false end
 return slots:RestartCoolTime_ByWazaID(id)~=false
end
local function warden268(s,e,h,now)
 if now<(s.probe268 or 0)then return true end
 s.probe268=now+.25
 if s.solo186 then
  local ok,result=pcall(reserve272,s)
  local reserved=ok and result==true
  if s.reserved272~=reserved then ctx.log('MC272 signature cooldown '..tostring(reserved))end
  s.reserved272=reserved
 else s.reserved272=nil end
 local a,k=pick268(s,e,h,now)
 local g=s.wardenC
 local casting=g and (g.hitAt or g.rush230 or g.nativeSwing268)
 if k=='stale' then
  if s.source268~='stale' then ctx.log('MC269 ignoring unusable target')end
  s.source268='stale';s.until268=nil
  if g and not Z:hold267(s,e,g.target,now)then Z.wardenC:clear(s);g=nil end
  if g then g.native268=nil end
  return false
 end
 if k then
  s.until268=now+.75
  if s.source268~=k then
   s.source268=k
   if (s.logs268 or 0)<8 then s.logs268=(s.logs268 or 0)+1;ctx.log('MC268 target '..k)end
  end
  if not valid(a)or not Z:hold267(s,e,a,now)then
   if g and not casting then Z.wardenC:clear(s) end
   return true
  end
  if g and (not valid(g.target) or g.target:GetAddress()~=a:GetAddress()) then
   if casting and Z:hold267(s,e,g.target,now)then return true end
   Z.wardenC:clear(s);g=nil
  end
  if not g then Z.wardenC:engage(s,a,now);g=s.wardenC end
  if g then
   if valid(g.controller)then g.controller:WaitForSeconds(0);g.controller=nil end
   g.native268=true
  end
  return true
 end
 if s.until268 then
  if now<s.until268 or casting then return true end
  if g and g.native268 then Z.wardenC:clear(s)end
  s.until268=nil;s.source268=nil
 end
 
 return false
end

local function order267(holder)return holder:GetOtomoOrder()end
local function party267(s,e,now)
 local holder=e.controller.BP_OtomoPalHolderComponent
 local a=valid(holder)and holder:TryGetSpawnedOtomo()or nil
 if (not valid(a)or a:GetAddress()~=s.address) and not Z.identity186.riding186(s,e,UE,valid)then if s.link275 then Z.wardenC:drop275(s)end;s.party267=nil;s.press267=nil;s.peace267=nil;return end
 s.party267=true
 local ok,stop=pcall(mount267,s,e,now)
 if not ok and not s.mountWarn267 then s.mountWarn267=true;ctx.log('MC267 INPUT '..tostring(stop))end
 if ok and stop then if s.link275 then Z.wardenC:drop275(s)end;return true end
 if e.controller:IsRiding()or Z.identity186.riding186(s,e,UE,valid)then if s.link275 then Z.wardenC:drop275(s)end;s.peace267=nil;return end
 local got,order=pcall(order267,holder)
 if not got then order=holder.OtomoOrder end
 s.peace267=order==2
 if s.peace267 then
  if s.link275 then Z.wardenC:drop275(s)end
  if s.wardenC then Z.wardenC:clear(s)end
  if s.bossD then Z.bossD:clear(s)end
  return true
 end
 if s.main291 then return false end
 if s.primary275 then
  
  if not s.check186 or now>=s.check186 then
   Z.identity186.refresh186(s,now);Z.identity186.read230(UE,s)
  end
  if Z.wardenC:native275(s,e,now)then s.foe258=nil;s.last258=nil;return true end
 end
 if not s.signature186 or s.dive186 then return end
 if s.kind=='warden' and warden268(s,e,holder,now)then return end
 local g=s.wardenC or s.bossD
 if now<(s.scan267 or 0)then return end
 s.scan267=now+.5
 if g and (g.riddenFA or Z:hold267(s,e,g.target,now))then return end
 local target=select267(s,e,order)
 if target then
  if s.kind=='warden'then Z.wardenC:engage(s,target,now)else Z.bossD:engage(s,target,now)end
 end
end
function Z:party267(s,e,now)
 if not s.owned108 or boss267[s.species]~=s.kind or (UE.raid31 and UE.raid31.active)
  or s.recall108 or s.deadAt or s.capturing or not valid(e.player)or not valid(e.controller)then
  if s.link275 then Z.wardenC:drop275(s)end
  s.party267=nil;s.press267=nil;s.peace267=nil;return false
 end
 local ok,skip=pcall(party267,s,e,now)
 if not ok then
  if not s.warn267 then ctx.log('MC267 PARTY '..tostring(skip));s.warn267=true end
  return false
 end
 return skip
end

local watched258={MC_Warden=true,MC_Skeleton=true}
local function available258(s)
 return s and s.owned108 and watched258[s.species] and not s.capturing and not s.deadAt and not s.recall108 and valid(s.host)
end
function UE.hit258(target,d,native)
 if (UE.raid31 and UE.raid31.active) or not valid(target) or d.NoDamage then return end
 local attacker=d.Attacker
 if not valid(attacker)then return end
 local now=os.clock()
 local from=Z.hosts[attacker:GetAddress()]
 local to=Z.hosts[target:GetAddress()]
 if to and not to.owned108 and to.primary275 and boss267[to.species]==to.kind and not to.capturing and not to.deadAt then
  to.hit320={actor=attacker,at=now}
 end
 if available258(to) and to.kind=='warden'then
  to.foe258={actor=attacker,at=now}
 end
 if not available258(from) or not valid(target.CharacterParameterComponent)then return end
 if from.kind=='warden' then from.foe258={actor=target,at=now} end
 if not target:IsA(UE.Object('/Script/Pal.PalMonsterCharacter')) then return end
 local cp=target.CharacterParameterComponent
 if cp:IsDead() or cp:GetIsCapturedProcessing() then return end
 local hp=cp:GetHP().Value
 if hp~=1000 then return end
 
 local power=native and math.max(d.BasePower or 0,d.NativeDamageValue or 0) or d.Power
 if not power or power<=0 then return end
 from.last258={actor=target,at=now,address=target:GetAddress()}
end
local function follow258(s,e,now)
 if not available258(s) or (UE.raid31 and UE.raid31.active)then
  s.foe258=nil;s.last258=nil;return
 end
 local H=Z.identity186
 local f=s.foe258
 if f and now-f.at>1.5 then s.foe258=nil;f=nil end
 if f and s.signature186 and not s.wardenC and H.canHit197(s,e,f.actor,valid)then
  s.foe258=nil
  Z.wardenC:engage(s,f.actor,now)
 end
 local r=s.last258
 if not r or now-r.at<.025 then return end
 s.last258=nil
 local target=r.actor
 if now-r.at>.35 or not valid(target) or target:GetAddress()~=r.address or not H.canHit197(s,e,target,valid)then return end
 local cp=target.CharacterParameterComponent
 if cp:GetHP().Value~=1000 or not valid(target.DamageReactionComponent)then return end
 local ip=cp:GetIndividualParameter()
 if not valid(ip) or ip:GetShieldHP().Value>0 then return end
 local id=ip:GetCharacterID():ToString():upper()
 if id:find('BOSS',1,true)or id:find('RAID',1,true)or id:find('TOWER',1,true)or H.boss230[ip:GetCharacterID():ToString()]then return end
 local util=UE.Object('/Script/Pal.Default__PalUtility')
 local last=util:GetIndividualCharacterParameterByIstanceID(s.host,target.DamageReactionComponent:GetLastAttackerInstanceID())
 local source=valid(last) and last:GetIndividualActor()
 if not valid(source) or source:GetAddress()~=s.address then return end
 if UE.damage118.apply(target.DamageReactionComponent,1)then
  ctx.log('MC258_LAST_HP '..s.species..' target='..id..' after='..tostring(valid(cp)and cp:GetHP().Value or 'gone'))
 end
end

 function Z:beginAttack(s,e,now,current,point182)
  s.attackCount103=(s.attackCount103 or 0)+1
  if s.rig251 and s.kind=='zombie' then
   local ok,c=pcall(charge255,current,now)
   s.rig251.charge=ok and c or nil
  end
  s.attackStart=now;record('ATTACK',s);ctx.sound:play('entity.'..(s.kind or'zombie')..'.attack',point182 or s.host:K2_GetActorLocation(),.8,e)
  if s.kind=='creeper'and not s.main291 and current and not s.fuseStart and self.creeper103:begin(s,e,now,current)then record('FUSE',s)end
 end

function Z:action291(s,e,now)
 local H=self.identity186
 if not s.main291 or s.recall108 or s.deadAt or s.capturing or s.peace267 or
  (UE.raid31 and UE.raid31.active) or not valid(s.action) or s.parameter:IsDead() or s.parameter:GetIsCapturedProcessing()
  or H.riding186(s,e,UE,valid) then s.cast291=nil;return end
 local a=s.action:GetCurrentAction()
 local key=valid(a) and a:GetClass():GetFullName():match('/Game/Fleet291/(PC291_%w+_%w+)%.')
 local spec=key and H.actions291[key]
 if not spec or spec[1]~=s.species or a.bIsEndAction then s.cast291=nil;return end
 local t=a.Elapsed291
 local cast=s.cast291
 if not cast or cast.obj~=a:GetAddress() or cast.key~=key or t<cast.age then
  cast={key=key,obj=a:GetAddress(),age=t};s.cast291=cast
  s.cast186=now-t;s.specialCast186=true
  if s.kind=='skeleton'then
   s.bow186=now-t;s.shot258=nil;s.draw258=now-t+spec[3];s.usingBow=true
   if s.rig261 then s.rig261.start=nil;s.rig261.finish=nil end
  end
  if s.kind=='irongolem'then s.attackStart=now-t;s.uppercut239=now-t end
 end
 cast.age=t
 if cast.sent or not spec[4]then return end
 local target=a:GetActionTarget()
 if not H.canHit197(s,e,target,valid)then return end
 s.aim186=target
 if t<spec[3]then return end
 cast.sent=true
 if not s.host:HasAuthority()then return end
 if s.kind=='skeleton'then
  local mobs=UE.mobs66
  if mobs and mobs.arrowsVA and valid(s.blade251)then
   local p=s.blade251:K2_GetComponentLocation()
   if mobs.arrowsVA:fire(e,s,target,p)then s.shot258=now end
  end
  s.usingBow=false;s.draw258=nil
 elseif s.definition.bossD then
  self.bossD:cast291(s,e,target,now,spec[2])
 end
end

 function Z:sample(s,e,now)
  if not valid(s.host)or not valid(s.mesh)or not valid(s.parameter)then self:release(s,'despawn',false);return end
  if not lifecycle108:sample(s,now,function(row)farmCapture:release(row);farmCapture:bind(row);ride106:release(row);ride106:bind(row,self)end)then
   local r=s.recall108
   if s.direct259 and r and r.finished and now-r.at>=15 and #self.slots>=40 and not s.host:GetActiveActorFlag() then
    self:release(s,'inactive-direct',true)
   end
   return
  end
  local hp=s.parameter:GetHP().Value;local dead=s.parameter:IsDead()

  local capturing=s.parameter:GetIsCapturedProcessing()
  if dead and not s.deadAt and UE.enchantRewards29 then UE.enchantRewards29:death(e,s)end
  local removed182,sampled182=self:removeWildHostile(s.host,e,s.species,now)
  if removed182 then return end
  if capturing~=s.capturing then s.capturing=capturing;record(capturing and'CAPTURE_HIDE'or'CAPTURE_CLEAR',s)end
  local action=valid(s.action)and s.action:GetCurrentActionType(false)or 0

  local current=valid(s.action)and s.action:GetCurrentAction()or nil
  local actionObject=valid(current)and current:GetAddress()or 0
  local actionName=valid(current)and current:GetClass():GetFullName()or ''
  local attacking=(s.main291 and actionName:find('/Game/Fleet291/PC291_',1,true)~=nil)or action==10 or action==11 or action==12 or actionName:find((s.definition or species.MC_Zombie).attack,1,true)~=nil

  s.aim186=nil
  local normal197=self.identity186 and not(UE.raid31 and UE.raid31.active)
  if normal197 and (dead or capturing or s.recall108)then
   self.identity186.cancel197(s);attacking=false
  end
  if self.identity186 and not dead and not capturing and not (UE.raid31 and UE.raid31.active)then
   local H=self.identity186
   local refresh230=not s.check186 or now>=s.check186
   if s.main291 and refresh230 and s.owned108 and not s.checked291 then
    local ok,err=pcall(H.deck291,s,valid)
    if not ok then s.checked291=true;ctx.log('MC291 legacy '..tostring(err))end
   end

   if s.species=='MC_Wither' and s.main291 and now>=(s.scan327 or 0) and s.host:HasAuthority() then
    s.scan327=now+1
    local ok,err=pcall(function()
     local ai=s.host:GetController()
     local slots=valid(ai) and ai.SkillSlot
     local dash=H.resolve186('Unique_MC_Wither_Dash')
     if valid(slots) and dash and dash>0 then
      for i=3,0,-1 do
       if slots:IsValidSkill(i) and slots:GetWazaType(i)==dash then
        slots:RemoveSkill(i)
        ctx.log('MC327 retired Wither dash slot='..i)
       end
      end
     end
    end)
    if not ok and not s.warn327 then s.warn327=true;ctx.log('MC327 legacy '..tostring(err)) end
   end
   H.refresh186(s,now)
   if refresh230 and H.boss230[s.species]then H.read230(UE,s)end
   
   if not s.link275 and s.species=='MC_Warden' and s.owned108 and s.solo186 and not s.recall108 and
    (action==10 or action==11 or action==12)and valid(current)and not current.bIsEndAction and
    not actionName:find('PC290_',1,true)and not actionName:find('PinkCat_CatPunch',1,true)and
    not actionName:find('Ac_Golem',1,true)and not actionName:find('GroundPunch',1,true)and
    valid(e.controller)and not e.controller:IsRiding()and not H.riding186(s,e,UE,valid)then
    local holder=e.controller.BP_OtomoPalHolderComponent
    local active=valid(holder)and holder:TryGetSpawnedOtomo()
    if valid(active)and active:GetAddress()==s.address then
     local ok,_,only=pcall(H.equipped186,s)
     if ok and only then
      current.bIsEndAction=true;attacking=false
      if s.blocked271~=actionName then s.blocked271=actionName;ctx.log('MC271 Warden stopped '..actionName)end
      current=nil
     end
    end
   end

   if not s.main291 and s.owned108 and (s.kind=='zombie'or s.kind=='skeleton')then pcall(H.cadence186,s,now,valid)end
   if s.wardenPoseC and now-s.wardenPoseC.at>1.65 then s.wardenPoseC=nil end
   if action~=s.lastAction or actionObject~=s.lastActionObject then
    if attacking then
     s.cast186=now
     s.specialCast186=not s.owned108 or s.solo186 or actionName:find(s.definition.attack,1,true)~=nil
    end
    if s.kind=='skeleton' and actionName:find('RobinHood',1,true)and actionName:find('Snipe',1,true)then s.bow186=now;if s.rig261 then s.shot258=nil;s.rig261.start=nil;s.rig261.finish=nil end end
   end
   if s.kind=='skeleton'and s.bow186 and (now-s.bow186<1.05 or (s.rig261 and not s.shot258)) and valid(current)and actionName:find('RobinHood',1,true)then
    local ok,target=pcall(function()return current:GetActionTarget()end)
    if ok and valid(target)then s.aim186=target end
   end
   if not s.link275 and not actionName:find('PC290_',1,true)and not s.main291 and s.owned108 and H.boss186(s)then H.attack186(self,s,e,current,now,actionName,valid)end
  end
  local snipe149=s.kind=='skeleton'and valid(current)
   and actionName:find('RobinHood',1,true)and actionName:find('Snipe',1,true)~=nil
  if snipe149 and not self.projectiles:native149() and UE.mobs66 and UE.mobs66.arrowsVA then
   self.projectiles:engage(s,current:GetActionTarget(),now)
   current.bIsEndAction=true
  end
  local p=sampled182 or s.host:K2_GetActorLocation()
  if not s.owned108 and(s.kind=='warden'or s.definition.bossD)and now-s.bornAt>1 then
   local scale=s.host:GetActorScale3D();local half=s.capsule:GetScaledCapsuleHalfHeight()
   if not s.fieldScaleFA or math.abs(half-s.definition.half)>1 or math.abs(scale.Z-1)>.01 then
    p.Z=p.Z-half;s.host:SetActorScale3D({X=1,Y=1,Z=1});s.capsule:SetCapsuleSize(s.definition.radius,s.definition.half,true)
    p.Z=p.Z+s.capsule:GetScaledCapsuleHalfHeight();_G.MC_OUT_K('K2_SetActorLocation',s.host,p,false,ignoredHitJ(),true)
    s.fieldScaleFA=true;farmGround.seen[s.address]=nil;record('FIELD_BODY_NORMALIZED_FA',s)
   end
  end
  if s.definition and(s.definition.farm or s.definition.ground or s.definition.bossD)then farmGround:check(s.host,e,s.species,p)end
  if action~=s.lastAction or actionObject~=s.lastActionObject then
   s.actionHistory=s.actionHistory or {};s.actionHistory[#s.actionHistory+1]={at=now,type=action,name=actionName,object=actionObject}
   if #s.actionHistory>24 then table.remove(s.actionHistory,1)end
    if not s.link275 and attacking and not dead and not capturing and (normal197 and self.identity186.dispatch197(s,actionObject,now)or not normal197 and s.attackObject108b~=actionObject) and s.kind~='irongolem' then
    self:beginAttack(s,e,now,current,sampled182)
   end
   s.lastAction=action;s.lastActionObject=actionObject
  end
  self.hostiles107:sample(s,e,now,hp,dead,capturing,p,attacking)
  if not s.main291 and not dead and not capturing then self.events108b:golemAI(s)end
  passiveFlee:sample(s,e,now,hp,dead,capturing,p)
  if UE.customPalsA and UE.customPalsA.motion then UE.customPalsA.motion:sample(s.host,e,s.species,s)end
  s.aggressive=attacking;s.usingBow=s.bowEquipped and attacking
  if s.kind=='skeleton'and self.projectiles then self.projectiles:archer(s,e,now,(snipe149 or s.draw258 and now<s.draw258) and not (s.shot258 and now-s.shot258<.3) and not dead and not capturing and not s.recall108)end
  local night324=s.main291 and self.bossFA.sight327[s.species]
  if (boss267[s.species]==s.kind or night324) and s.primary275 and not s.owned108 then
   local casting=action==10 or action==11 or action==12 or actionName:find('PC290_',1,true)or actionName:find('PC291_',1,true)
   local ok,why=pcall(self.bossFA.field320,self.bossFA,s,e,now,s.lastHP and hp<s.lastHP,casting,current,actionName)
   if not ok and not s.warn320 then s.warn320=true;ctx.log('MC320 field '..s.species..' '..tostring(why))end
  elseif s.field320 or s.hit320 then s.field320=nil;s.hit320=nil end
  if s.lastHP and hp<s.lastHP then s.hitUntil=now+.5;s.panicUntil=now+(s.flee101 and 5 or 3);ctx.sound:play('entity.'..(s.kind or 'zombie')..'.hurt',p,1,e);record('HURT',s)end
  if dead and not s.deadAt then s.deadAt=now;ctx.sound:play('entity.'..(s.kind or 'zombie')..'.death',p,1,e);record('FAINT',s)
  elseif not dead and s.deadAt then s.deadAt=nil;record('RECOVER',s)end
  s.lastHP=hp
  local v=s.host:GetVelocity();local velocity=math.sqrt(v.X*v.X+v.Y*v.Y)
  local measured=0;local previous=s.lastMotionPosition;local elapsed=now-(s.lastMotionAt or now)
  if previous and elapsed>0 and elapsed<.75 then
   local distance=math.sqrt((p.X-previous.X)^2+(p.Y-previous.Y)^2)
   if distance<500 then measured=distance/elapsed end 
  end
  s.lastMotionPosition=vec(p.X,p.Y,p.Z);s.lastMotionAt=now
  s.speed=dead and 0 or math.max(velocity,measured)
  local reaction=actionName:lower()
  s.panic=s.definition and s.definition.farm and(now<(s.panicUntil or 0)or reaction:find('escape',1,true)~=nil or reaction:find('flee',1,true)~=nil or reaction:find('damage',1,true)~=nil)
  s.sample={hp=hp,dead=dead,action=action,actionName=actionName,speed=s.speed,velocity=velocity,measured=measured,panic=s.panic,capturing=capturing}
  if ctx.config and ctx.config.debug or UE.raid31 and UE.raid31.active then
  s.motionHistory=s.motionHistory or{};s.motionHistory[#s.motionHistory+1]={at=now,speed=s.speed,walk=s.walk,hp=hp,panic=s.panic}
  if #s.motionHistory>30 then table.remove(s.motionHistory,1)end
  end
  s.poseRange144=nil
  if s.definition and valid(e.player)then

   local archer=s.aim186 or s.kind=='skeleton'and s.archerVA and s.archerVA.target

   if s.primary275 then
    archer=nil
    if attacking and valid(current)and (s.main291 or actionName:find('PC290_',1,true))then
     local ok,target=pcall(function()return current:GetActionTarget()end)
     if ok and valid(target)then archer=target end
    end
   end
   local aiming=valid(archer)and (s.aggressive or s.aim186~=nil or (s.donor295 and attacking))
   local q
   if aiming then q=archer:K2_GetActorLocation()
   elseif self.sampling197 then
    q=self.player197
    if not q then q=e.player:K2_GetActorLocation();self.player197=q end
   else q=e.player:K2_GetActorLocation()end
   local dx,dy=q.X-p.X,q.Y-p.Y;local distance=math.sqrt(dx*dx+dy*dy)
   if not aiming then s.poseRange144=distance end
   local looking=aiming or (not s.primary275 and distance<600)
   local yaw=(math.deg(math.atan(dy,dx))-s.host:K2_GetActorRotation().Yaw+180)%360-180
   s.headYaw=looking and math.max(-75,math.min(75,yaw))or 0
   s.lookTargetT=looking and math.deg(math.atan(dy,dx))or nil
   s.headPitch=looking and math.max(-25,math.min(25,math.deg(math.atan(q.Z-p.Z,math.max(1,distance)))))or 0
  end
  local ratio=s.primary275 and 1 or math.max(0,math.min(1,math.abs(s.mesh.RelativeScale3D.Z)/s.baseMeshScale))
  local rootScale=s.host:GetActorScale3D()
  if s.kind=='warden' and s.owned108 and rootScale.Z>1.05 and not s.scaleNote272 then
   s.scaleNote272=true
   ctx.log('MC272 growth action='..tostring(s.lastAction)..' reserved='..tostring(s.reserved272))
   for _,r in ipairs(s.actionHistory or {})do ctx.log('MC272 prior '..tostring(r.type)..' '..tostring(r.name))end
  end
  local scale=vec(ratio/math.max(.01,math.abs(rootScale.X)),ratio/math.max(.01,math.abs(rootScale.Y)),ratio/math.max(.01,math.abs(rootScale.Z)))
  if not s.scale or math.abs(s.scale.X-scale.X)+math.abs(s.scale.Z-scale.Z)>.005 then s.root:SetRelativeScale3D(scale);s.scale=scale;record('SCALE',s)end
  if not s.primary275 and s.mesh:IsVisible()then s.mesh:SetVisibility(false,false)end
  s.mesh.VisibilityBasedAnimTickOption=0
  visible259(s,capturing or ratio<.01 or(s.teleport107 and now<s.teleport107.untilAt)or false)
  if now>=s.soundDue then s.soundDue=now+2;self:mute(s)end
  if not dead and s.kind~='creeper'and now>=(s.ambientAt or 0)then s.ambientAt=now+8+math.random()*6;ctx.sound:play('entity.'..(s.kind or 'zombie')..'.ambient',p,.5,e)end
  if dead or capturing then self.creeper103:clear(s)end
 end

local function bearing296(s,now,heading)
 local m=UE.mount76
 if not m or not m.riding or m.mountAddress~=s.address or s.deadAt or s.capturing or s.recall108 or s.dive186 or (UE.raid31 and UE.raid31.active)then
  s.bearing296=nil;return
 end
 local q=s.bearing296
 if not q then q={at=0,count=0,bone=UE.FindOrAddFName('root')};s.bearing296=q end
 if now<q.at then return end
 q.at=now+.1
 local expected=s.kind=='enderdragon' and 0 or -90
 local rel=s.root.RelativeRotation
 local old=rel.Yaw
 local err=(old-expected+180)%360-180
 local correct=math.abs(err)>1
 if correct then
  _G.MC_OUT_K('K2_SetRelativeRotation',s.root,{Pitch=rel.Pitch,Yaw=expected,Roll=rel.Roll},false,ignoredHitJ(),true)
 end
 if q.count>=10 or now<(q.next or 0)then return end
 local v=s.host:GetVelocity()
 local speed=math.sqrt(v.X*v.X+v.Y*v.Y)
 if speed<30 and q.count>=2 and not correct then return end
 q.next=now+.55;q.count=q.count+1
 local root=s.root:GetSocketRotation(q.bone).Yaw
 local travel=speed>30 and math.deg(math.atan(v.Y,v.X))or -999
 ctx.log(string.format('MC296 %s pawn=%.1f relBefore=%.1f relAfter=%.1f visual=%.1f travel=%.1f speed=%.1f',s.kind,heading,old,s.root.RelativeRotation.Yaw,root,travel,speed))
end

 function Z:animate(s,now,dt)
  local target=math.min((s.speed or 0)/(s.panic and 180 or 350),1);s.walkWeight=s.walkWeight+.4*(target-s.walkWeight);s.walk=s.walk+s.walkWeight*dt*(s.panic and 32 or 20)
  local death=s.deadAt and not s.split107 and motion.death(now-s.deadAt)or 0
  local hostYaw=s.host:K2_GetActorRotation().Yaw
  if s.primary275 then
   if s.donor295 and (s.kind=='enderdragon' or s.kind=='wither')and not s.skip296 then
    local ok,why=pcall(bearing296,s,now,hostYaw)
    if not ok then s.skip296=true;ctx.log('MC296 skipped '..tostring(why))end
   end
   
   s.lookBodyT=hostYaw;if s.main291 then s.rootYawT=hostYaw end
   local goal=math.max(-42,math.min(42,s.headYaw or 0))
   s.headLocal286=lookT.approach(s.headLocal286 or 0,goal,260,dt)
   s.lookHeadT=hostYaw+s.headLocal286
   if death~=(s.deathAngle or 0)then
    rotateRootOA(s.root,{Pitch=0,Yaw=s.donor295 and s.kind=='enderdragon' and 0 or -90,Roll=death})
    s.deathAngle=death
   end
  else
  local bodyTarget=s.flee101 and s.flee101.yaw or hostYaw
  local headTarget=s.lookTargetT or(hostYaw+(s.headYaw or 0))
  if not s.flee101 and(s.speed or 0)<5 and math.abs(lookT.wrap(headTarget-bodyTarget))>75 then bodyTarget=headTarget end
  s.lookBodyT,s.lookHeadT=lookT.couple(s.lookBodyT or bodyTarget,s.lookHeadT or bodyTarget,bodyTarget,headTarget,dt,75)

  local rootYaw=s.lookBodyT
  if s.kind=='enderdragon'and s.x4 and not (UE.raid31 and UE.raid31.active)then
   rootYaw=hostYaw
   if s.dive186 then
    local d=s.dive186
    local heading=d.heading231 or hostYaw
    
    local returnYaw=d.returnYaw265 or heading
    returnYaw=returnYaw+lookT.wrap(hostYaw-returnYaw)
    d.returnYaw265=returnYaw
    local t=math.min(1,math.max(0,(now-d.at-1.16)/.99))
    rootYaw=heading+(returnYaw-heading)*t*t*(3-2*t)
   end
  end
  if s.deathAngle~=death or not s.rootYawT or math.abs(lookT.wrap(rootYaw-s.rootYawT))>.01 then
   rotateRootOA(s.root,{Pitch=0,Yaw=rootYaw,Roll=death});s.deathAngle=death;s.rootYawT=rootYaw
  end
  end

  local x=s.x4
  if x then
   local interval
   if not (UE.raid31 and UE.raid31.active)and not _G.MC_J_UNCACHED and self.identity186 then
    interval=self.identity186.interval197(s,s.poseRange144,now)
   end
   local last=x.drawnAt144
   if interval and last and now>=last and now-last+1e-6<interval and x.defer144 then
    fidelity:input(s,now,dt)
    return
   end
   x.defer144=interval~=nil;x.drawnAt144=now
  end
  if s.rig263 then
   local ok,why=pcall(drive263,s,now,dt)
   if not ok then failed263[s.kind]=true;ctx.log("MC263 FALLBACK "..s.kind.." "..tostring(why));self:release(s,'lost-rig',true)end
   return
  end
  if s.rig261 then
   local ok,why=pcall(drive261,s,now,dt)
   if not ok then self.disabled261=true;ctx.log('MC261 FALLBACK '..tostring(why));self:release(s,'lost-archer',true)end
   return
  end
  if s.rig251 then
   local ok,yes=pcall(drive251,s,now,dt)
   if not ok or not yes then
    self.fallback251=true;ctx.log('BODY251 reverting to parts '..tostring(yes));self:release(s,'lost-rig',true)
   end
   return
  end
  if fleet256[s.kind] then
   local ok,used=pcall(try256,s,now,dt)
   if ok and used then return end
   if not ok then
    disabled256[s.kind]=true
    pcall(exit256,s)
    ctx.log('PC256 fallback '..s.kind..' '..tostring(used))
   end
  end
  fidelity:animate(s,now,dt)
 end
 function Z:hideAll()
  for _,s in ipairs(self.slots)do visible259(s,true)end
 end

 for id in pairs(species)do
  if id~='MC_Warden' then
   local cls='BP_'..id:sub(4)
   local group=({MC_EnderDragon=true,MC_Wither=true,MC_IronGolem=true,MC_Enderman=true,MC_Zombie=true,MC_Creeper=true,MC_Slime=true,MC_Spider=true,MC_Horse=true,MC_Camel=true,MC_Rabbit=true,MC_Fox=true,MC_Sheep=true,MC_Pig=true,MC_Panda=true})[id]and '/Game/Fleet295/'or'/Game/Fleet291/'
   NotifyOnNewObject(group..cls..'.'..cls..'_C',function(a)Z:enqueue148(a,true)end)
  end
 end
 NotifyOnNewObject('/Game/PC_Warden290/BP_PC_Warden290.BP_PC_Warden290_C',function(actor)Z:enqueue148(actor,true)end)
 local registered={}
 for _,definition in pairs(species)do if not registered[definition.host]then
 registered[definition.host]=true
 NotifyOnNewObject('/Game/Pal/Blueprint/Character/Monster/PalActorBP/'..definition.host..'/BP_'..definition.host..'.BP_'..definition.host..'_C',function(object)
  Z:enqueue148(object,false)
 end)
 NotifyOnNewObject((definition.bossD and'/Game/MinecraftBossD/'or definition.host=='Gorilla'and'/Game/MinecraftCreatures105/'or definition.host=='Eagle'and'/Game/MinecraftParrot103/'or'/Game/MinecraftHosts99/')..'BP_MC_Hidden_'..definition.host..'.BP_MC_Hidden_'..definition.host..'_C',function(object)
  Z:enqueue148(object,true)
 end)
 end end
 T.onEpoch('zombie77',function()
  for _,slot in ipairs(Z.slots)do if slot.direct259 then
   if slot.ride106 then pcall(ride106.release,ride106,slot)end
   pcall(dispose259,slot)
  end end
  failed263={};logged263={};Z.disabled261=nil;Z.logged261=nil;Z.draw261=nil;Z.shot261=nil;Z.disabled259=nil;Z.logged259=nil;Z.loggedSwing259=nil
  farmGround:reset()
  warmG=dofile(ctx.base..'/asset_queueG.lua')(warmLoadG,valid);Z.lastBindG=nil;Z.bindFrameG=nil;Z.candidateCursorG=nil;Z.reacquireG=nil
  Z.slots={};Z.hosts={};Z.assets={};Z.poolReady=nil;Z.pending={};Z.candidates={};Z.reacquire=true
  Z.names148={};Z.priority148={};Z.overflow148=nil;Z.playerPoint148=nil;Z.hostileHourAtOwner22=nil
  Z.hostDue=0;Z.due=0;Z.readyAt=nil;Z.at=nil;Z.visualAtT=nil
 end)
 
 T.onEpoch('first-input-vf',function()UE.firstInputVF=nil;UE.inputKeysVF=nil end)
 T.frame('first-input-vf',function()
  if UE.firstInputVF or not ctx.ready()then return end
  local cover=UE.loadingCover51;if cover and(cover.at or cover.armed)then return end
  local e=ctx.environment();if not e then return end
  if not UE.inputKeysVF then UE.inputKeysVF={};for _,name in ipairs({'W','A','S','D','SpaceBar','LeftMouseButton','RightMouseButton','Tab','Escape','E','F'})do UE.inputKeysVF[#UE.inputKeysVF+1]={KeyName=UE.FindOrAddFName(name)}end end
  for _,key in ipairs(UE.inputKeysVF)do if e.controller:IsInputKeyDown(key)then UE.firstInputVF=true;ctx.log('MCVF_FIRST_INPUT');break end end
 end)
 T.frame('zombie77',function()
  local now=os.clock()
  if not ctx.ready()then Z.readyAt=nil;return end
  local loading=UE.loadingCover51 and(UE.loadingCover51.at or UE.loadingCover51.armed)
  local warmed=warmG:tick(loading and 20 or 4,loading and 24 or 6)
  if loading and not warmed and ctx.sound and ctx.sound.warm263 then ctx.sound:warm263()end

  if not Z.readyAt then Z.readyAt=now;return end
  if now-Z.readyAt<10 then return end
  if #Z.events108b.pending>0 then local e=ctx.environment();if e then Z.events108b:drain(e,now)end end
  T.measure('boss:part-writes',Z.bossD.flush,Z.bossD)

  local coarse=now>=Z.due
  if coarse then Z.at=now;Z.due=now+.1 end
  local dt=math.min(.1,math.max(0,now-(Z.visualAtT or now)));Z.visualAtT=now
  local e=ctx.environment();if not e then return end
  if not Z.gateEpoch or Z.gateEpoch~=T.epoch then Z.gateEpoch=T.epoch;record('GATE_10S')
   local ok,reason=pcall(Z.wardenC.party285,Z.wardenC,e)
   if not ok then ctx.log('MC285 party error '..tostring(reason))end
  end
  Z.player197=nil;Z.sampling197=coarse and not (UE.raid31 and UE.raid31.active)
  Z.bossD:draw210(e,now)
  if coarse then Z:pool(e)end
  if Z.projectiles and (coarse or #Z.projectiles.pending>0 or Z.projectiles.visible258)then Z.projectiles:tick(e)end
  for _,s in ipairs(Z.slots)do if s.host then
   if coarse and (s.kind=='warden'or s.definition.bossD)then Z.bossD:warm210(s.kind)end
   if s.bossD and not coarse then Z.bossD:flight210(s,e,now)end
   if coarse and now>=s.sampleDue then s.sampleDue=now+.2;Z:sample(s,e,now)end
   if coarse and s.host and s.kind=='creeper' and not (UE.raid31 and UE.raid31.active) then
    local ok,why=pcall(Z.creeper103.native317,Z.creeper103,s,e,now)
    if not ok then
     Z.creeper103:clear(s)
     if not s.warn317 then s.warn317=true;ctx.log('MC317_FUSE_ERROR '..tostring(why))end
    end
   elseif s.nativeFuse317 and (UE.raid31 and UE.raid31.active) then Z.creeper103:clear(s)end
   if not coarse and s.host and s.rideFA and s.signature186==true and not s.deadAt and not s.capturing and not s.recall108
    and Z.identity186.riding186(s,e,UE,valid)then Z.bossFA:ride(s,e,now)end
   if coarse and s.host and s.responses274 then Z.bossFA:responses274(s,e)end
   local pause267=coarse and s.host and (s.kind=='warden'or s.definition.bossD) and Z:party267(s,e,now)
   if coarse and not pause267 and s.host and s.main291 and (s.definition.bossD or s.kind=='skeleton' or s.kind=='irongolem') then
    local ok,why=pcall(Z.action291,Z,s,e,now)
    if not ok and not s.warn291 then s.warn291=true;ctx.log('MC291 cast '..tostring(why))end
   end
   if coarse and not pause267 and s.host and s.definition.bossD then T.measure('boss:combat',Z.bossD.tick,Z.bossD,s,e,now)end
   if not s.link275 and s.host and not s.peace267 and (s.foe258 or s.last258)then
    local ok,reason=pcall(follow258,s,e,now)
    if not ok then
     s.foe258=nil;s.last258=nil
     if not Z.warn258 then Z.warn258=true;ctx.log('MC258_TARGET '..tostring(reason)) end
    end
   end
   if coarse and not pause267 and s.host and s.kind=='warden'then Z.wardenC:tick(s,e,now)end
   if s.host and s.rig261 and s.recall108 and not s.recall108.reset261 then
    s.recall108.reset261=true;s.usingBow=false;s.aim186=nil
    pcall(arm261,s,s.rig261,now,{})
   end
   if s.host and not lifecycle108:animate(s,now)then
    if coarse and not s.main291 and s.kind=='irongolem'then Z.events108b.golem:tick(s,e,now)end
    Z:animate(s,now,dt)
    if coarse and s.host then Z.hostiles107:animate(s,e,now);if s.kind=='creeper'and s.fuse103 and not s.nativeFuse317 then Z.creeper103:tick(s,e,now)end end
   end
  end end
  prune259(Z)
  Z.player197=nil;Z.sampling197=false
  if now>=Z.hostDue then Z.hostDue=now+.1;T.measure('costume:discovery',Z.resolveHosts,Z,e)end
 end)
 Z.fidelityJ=fidelity;Z.modelsJ=modelTable;Z.speciesJ=species
 Z.identity186=dofile(ctx.base..'/hostile_scope.lua')
 UE.codec230=UE.codec230 or dofile(ctx.base..'/json.lua')
 Z.ue186=UE;Z.hostileScopeOwner22=Z.identity186
 Z.bossFA=dofile(ctx.base..'/bossFA.lua')(ctx,Z)
 Z.bossD=dofile(ctx.base..'/bossD.lua')(ctx,Z)
 Z.wardenC=dofile(ctx.base..'/wardenC.lua')(ctx,Z)
 Z.events108b=dofile(ctx.base..'/costume_events108b.lua')(ctx,Z)
 Z.hostiles107=dofile(ctx.base..'/hostiles107.lua')(ctx,Z)
 Z.farmGround=farmGround
 Z.creeper103=dofile(ctx.base..'/creeper103.lua')(ctx,Z)
 Z.projectiles=dofile(ctx.base..'/pal_projectiles91.lua')(ctx,Z)
 return Z
end
