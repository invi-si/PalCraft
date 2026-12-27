-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B)
 local UE,V=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua');local M=dofile(ctx.base..'/steve_motion.lua')
 local Rules=dofile(ctx.base..'/raid38_rules.lua');local shieldRules=dofile(ctx.base..'/shield31_rules.lua')
 local Greatsword=dofile(ctx.base..'/raid_greatsword.lua')
 local display=dofile(ctx.base..'/item_display66.lua');local held=dofile(ctx.base..'/held_items.lua')
 local cfg=dofile(ctx.base..'/raid31_settings.lua');local skin=dofile(ctx.base..'/steve_skin.lua')(ctx);local Pose=dofile(ctx.base..'/raid38_pose.lua')
 local Pursuit=dofile(ctx.base..'/raid40_motion.lua')
 local Intercept=dofile(ctx.base..'/raid40_intercept.lua')
 local Ground=dofile(ctx.base..'/raid40_ground.lua')
 local Motion45=dofile(ctx.base..'/raid45_motion.lua')
 local Chat72=dofile(ctx.base..'/raid72_chat.lua')(V)
 local Hotbar72=dofile(ctx.base..'/raid72_hotbar.lua')(ctx.phaseA,ctx.log)
 local R={actors={},members={},companions={},attempted={},scanAt=0,events={}};local assets={};local Fx47,Tnt48
 local ids={PC31_JetDragon=1,PC31_IceHorse=2,PC31_KingBahamut_Dragon=3}
 local function str(v)return type(v)=='string'and v or v:ToString()end
 local function vec(v)return{X=v.X,Y=v.Y,Z=v.Z}end
 local function tf(p,q,scale)return{Rotation=q or{X=0,Y=0,Z=0,W=1},Translation=p or{X=0,Y=0,Z=0},Scale3D=scale or{X=1,Y=1,Z=1}}end

 local blade101='/Game/PalCraftRaid91/SM_RaidNetherite.SM_RaidNetherite'
 local sword101=held.MC_NetheriteSword.mesh
 local function cooked101(path)
  local pkg,name=path:match('^(.*)%.([^%.]+)$')
  return UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(pkg),AssetName=UE.FindOrAddFName(name)})
 end
 local function asset(path)
  if V(assets[path])then return assets[path]end

  local pin=path==blade101 or path==sword101
  local direct=pin or path:find('^/Game/MinecraftBlocks/') or path:find('^/Game/PalCraftContact94/')
   or path:find('^/Game/PalCraftCinema92/') or path:find('^/Game/MinecraftSteve/Task27/M_MC27SkinOverlay%.')
  local a
  if direct then
   local ok,o=pcall(cooked101,path)
   if ok and V(o)then a=o else a=UE.Object(path)end
  else
   a=UE.Object(path)
   if not V(a)then a=cooked101(path)end
  end
  assert(V(a),'Raid asset unavailable '..path);assets[path]=a
  if ctx.retain then ctx.retain(a)
  elseif pin then
   local entry=ctx.phaseA and ctx.phaseA.uiEntry
   if entry and entry.retain then pcall(entry.retain,entry,a)end
  end
  return a
 end
 function R:warmBlade101(s,now)

  if s.bladeReady101 or s.timeline.phase~='guardians' or now<(s.bladeAt101 or s.timeline.phaseAt+4)then return end
  local second=s.bladeAt101~=nil
  s.bladeAt101=now+.55;s.bladeReady101=second
  pcall(asset,second and sword101 or blade101)
 end
 function R:palm(node,side)
  local name='T_Palm'..side
  node:SetBrushFromTexture(asset('/Game/PalCraftDirection93/'..name..'.'..name),false)
 end
 function R:film(state,node,name,t)
  if state.node~=node or not V(state.mid) or state.name~=name then
   local folder=name=='Tear' and '/Game/PalCraftHold96/' or '/Game/PalCraftBreach95/'
   node:SetBrushFromMaterial(asset(folder..'M_'..name..'.M_'..name))
   state.mid=node:GetDynamicMaterial();assert(V(state.mid),'Missing raid film material '..name)
   state.node,state.name,state.frame=node,name,nil
  end
  local frame=math.floor(math.min(1,math.max(0,t))*31+.5)
  if frame~=state.frame then state.mid:SetScalarParameterValue(UE.FindOrAddFName('Frame'),frame);state.frame=frame end
 end
 local Dark72=dofile(ctx.base..'/raid72_dark.lua')(ctx,asset,tf)
  local Gauge72=dofile(ctx.base..'/raid72_gauge.lua')(ctx)
 local Clones72=dofile(ctx.base..'/raid72_clones.lua')(ctx,Pose,tf,function(a)Dark72:unmarkActor(a)end)
 local Pause72=dofile(ctx.base..'/raid72_pause.lua')(ctx,T,R,Chat72)
 local PhantomRules72=dofile(ctx.base..'/raid72_summon_rules.lua')
 local PhantomAI72=dofile(ctx.base..'/raid72_phantom_rules.lua')
 local PhantomController72=dofile(ctx.base..'/raid72_phantom_controller.lua')
 local PhantomAdapter72=dofile(ctx.base..'/raid72_phantom_adapter.lua')
 function R:preflight()
  local out={}
  for _,path in ipairs({'/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody',
   '/Game/MinecraftSteve/Task27/M_MC27SkinBase.M_MC27SkinBase','/Game/MinecraftSteve/Task27/M_MC27SkinOverlay.M_MC27SkinOverlay',
   '/Game/PalCraftRaid38/M_UnknownSkin.M_UnknownSkin','/Game/PalCraftRaid38/M_ErrorSkin.M_ErrorSkin',
   '/Game/PalCraftRaid38/M_ErrorSkin_Masked.M_ErrorSkin_Masked',held.MC_DiamondSword.mesh,held.MC_Bow.mesh,
   '/Game/PalCraftRaid31/SM_Shield.SM_Shield'})do out[#out+1]=asset(path):GetFullName()end
  local texture=UE.texRuntime:load('textures/entity/player/wide/steve.png',nil);assert(V(texture),'Cooked Steve skin missing')
  out[#out+1]=texture:GetFullName();local arrows=UE.mobs66
  return{assets=out,arrowPoolReady=arrows and arrows.poolReady==true,arrowSlots=arrows and#arrows.arrows or 0}
 end
 function R:event(kind,extra)
  local row=extra or{};row.kind=kind;row.at=os.clock();self.events[#self.events+1]=row
  if#self.events>96 then table.remove(self.events,1)end
  local detail=tostring(row.action or row.phase or row.id or'')
  if row.error then detail=detail..' error='..tostring(row.error)end
  ctx.log('MC38_RAID_'..kind..' '..detail)
 end
 function R:effect(s,kind,fn,...)
  local ok,value=pcall(fn,...)
  if not ok then
   s.effectErrors=s.effectErrors or{};local now=os.clock()
   if now>=(s.effectErrors[kind]or 0)then s.effectErrors[kind]=now+1;self:event(kind,{error=tostring(value)})end
   return false
  end
  return true,value
 end
 local function component(a,kind,parent,bone)
  local c=a:AddComponentByClass(UE.Object('/Script/Engine.'..kind),true,tf(),false);assert(V(c))
  c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);c:SetOnlyOwnerSee(false);c:SetOwnerNoSee(false)
  assert(c:K2_AttachToComponent(parent,UE.FindOrAddFName(bone or'None'),2,2,2,false));return c
 end
 local function static(a,path,parent,bone)
  local c=component(a,'StaticMeshComponent',parent,bone);c:SetVisibility(false,false);local mesh=asset(path);c:SetStaticMesh(mesh);c:SetMaterial(0,mesh:GetMaterial(0));return c
 end
 local Anomaly=dofile(ctx.base..'/raid_anomaly.lua')(ctx,tf,M,asset,component,Dark72,B,held)
 local AnomalyHUD=dofile(ctx.base..'/raid_anomaly_hud.lua')(ctx,B,asset,R)
 local Capture=dofile(ctx.base..'/raid_capture.lua')(ctx,asset,component,tf,M)
 function R:endGlance(s)
  local shot=s.glanceShot;if not shot then return end
  s.glanceShot=nil
  if not V(shot.camera)then return end
  if V(shot.controller)then
   local current=shot.controller:GetViewTarget()
   if V(current) and current:GetAddress()==shot.camera:GetAddress() then
    local back=V(shot.previous) and shot.previous or shot.player
    if V(back)then shot.controller:SetViewTargetWithBlend(back,0,0,0,false)end
   end
  end
  shot.camera:K2_DestroyActor()
 end
 function R:startGlance(s,e)
  if not ctx.gameplayInput(e)then return end
  local c=e.controller;local previous=c:GetViewTarget()
  if not V(previous) or previous:IsA(UE.Object('/Script/Engine.CameraActor'))then return end
  local eye=vec(s.mesh:GetSocketLocation(s.pose.fn.head));eye.Z=eye.Z+17
  local target=e.player:K2_GetActorLocation();local bearing=math.atan(target.Y-eye.Y,target.X-eye.X)
  local probe=self:motionProbe(e,s,e.player);if not probe then return end
  local p
  for _,offset in ipairs({.60,-.60,0})do
   local angle=bearing+offset
   local pos={X=eye.X+135*math.cos(angle),Y=eye.Y+135*math.sin(angle),Z=eye.Z+9}
   if probe.lineOfSight(eye,pos)then p=pos;break end
  end
  if not p then return end
  local g=UE.Object('/Script/Engine.Default__GameplayStatics');local transform=tf(p)
  local camera=g:BeginDeferredActorSpawnFromClass(e.world,UE.Object('/Script/Engine.CameraActor'),transform,1,nil)
  if not V(camera)then return end
  local shot={camera=camera,previous=previous,controller=c,player=e.player};s.glanceShot=shot
  camera=g:FinishSpawningActor(camera,transform);shot.camera=camera
  camera:K2_SetActorRotation({Pitch=math.deg(math.atan(-9,135)),Yaw=math.deg(math.atan(eye.Y-p.Y,eye.X-p.X)),Roll=0},true)
  camera.CameraComponent.bConstrainAspectRatio=false;camera.CameraComponent:SetFieldOfView(50)
  local epoch=ctx.epoch()
  local function release()
   if s.glanceShot==shot and ctx.epoch()==epoch then self:endGlance(s)end
   return true
  end
  if type(ExecuteInGameThreadWithDelay)=='function'then ExecuteInGameThreadWithDelay(1600,release)
  elseif type(LoopInGameThreadWithDelay)=='function'then LoopInGameThreadWithDelay(1600,release)
  else self:endGlance(s);return end
  c:SetViewTargetWithBlend(camera,0,0,0,false)
 end
 function R:pauseEyes(...)return AnomalyHUD:afterimage(...)end
 local function hideSlashTrail(s)
  if not s.trailVisible86 then return end
  for _,c in ipairs(s.trail86 or {})do if V(c)then c:SetVisibility(false,false)end end
  s.trailVisible86=false
 end
 local function drawSlashTrail(s,hand,sweep,fade)
  if fade<=0 or sweep<.015 then hideSlashTrail(s);return end
  if not s.trail86 then
   s.trail86={}
   local cube=asset('/Engine/BasicShapes/Cube.Cube')
   local pale=asset('/Game/MinecraftBlocks/SM_MC_WhiteWool.SM_MC_WhiteWool'):GetMaterial(0)
   for i=1,3 do
    local c=component(s.actor,'StaticMeshComponent',s.actor.CapsuleComponent)
    s.trail86[i]=c;c:SetVisibility(false,false);c:SetCastShadow(false);c:SetMobility(2)
    c:SetStaticMesh(cube);c:SetMaterial(0,pale)
    if Dark72.state then Dark72:mark(c)end
   end
  end
  s.trailVisible86=true
  local start=math.max(0,sweep-.18*fade)
  local previous=Greatsword.direction(s.great86,start)
  for i,c in ipairs(s.trail86)do
   local nextDir=Greatsword.direction(s.great86,start+(sweep-start)*i/3)
   local radius=Greatsword.reach*.95
   local delta=M.sub(nextDir,previous)
   local midpoint={X=hand.X+(previous.X+nextDir.X)*radius/2,Y=hand.Y+(previous.Y+nextDir.Y)*radius/2,
    Z=hand.Z+(previous.Z+nextDir.Z)*radius/2}
   local flat=math.sqrt(delta.X^2+delta.Y^2)
   local rot=M.mul(M.axis(0,0,1,math.atan(delta.Y,delta.X)),M.axis(0,1,0,-math.atan(delta.Z,flat)))
   local width=(.025+i*.025)*fade
   _G.MC_OUT_K('K2_SetWorldTransform',c,tf(midpoint,rot,{X=Pursuit.len(delta)*radius/100,Y=width,Z=width}),false,{},true)
   c:SetVisibility(true,false);previous=nextDir
  end
 end
 Fx47=dofile(ctx.base..'/raid47_fx.lua')({UE=UE,valid=V,M=M,makePearl=function(s)
  local c=component(s.actor,'StaticMeshComponent',s.actor.CapsuleComponent);c:SetVisibility(false,false);c:SetCastShadow(false);c:SetMobility(2)
  c:SetStaticMesh(asset('/Engine/BasicShapes/Cube.Cube'))
  local scale={X=.07,Y=.07,Z=.07}
  local ok=pcall(function()
   local icon=B:icon('MC_EnderPearl');assert(V(icon))
   local mid=c:CreateDynamicMaterialInstance(0,asset('/Game/MinecraftSteve/Task27/M_MC27SkinOverlay.M_MC27SkinOverlay'),UE.FindOrAddFName('None'))
   assert(V(mid));mid:SetTextureParameterValue(UE.FindOrAddFName('SkinTexture'),icon)
   scale={X=.00001,Y=.12,Z=.12}
  end)
  if not ok then
   
   local p=UE.effects66
   if p and p.mesh and ctx.types and ctx.types.purple_wool then local mesh=p:mesh(ctx.types.purple_wool);c:SetStaticMesh(mesh);c:SetMaterial(0,mesh:GetMaterial(0))end
  end
  return c,scale
 end})
 function R:visual47(s,name,...)
  if s.fxDisabled47 and name~='clear'then return end
  local ok,result=pcall(Fx47[name],Fx47,s,...)
  if not ok then s.fxDisabled47=true;s.fxError47=tostring(result);pcall(Fx47.clear,Fx47,s);ctx.log('MC47_COSMETIC_DISABLED operation='..name)end
  return ok,result
 end
 Tnt48=dofile(ctx.base..'/raid48_tnt.lua')({valid=V,M=M,fname=UE.FindOrAddFName,
  event=function(kind,data)R:event(kind,data)end,
  probe=function(s,e,target)return R:motionProbe(e,s,target)end,
  make=function(s)

   local mesh=asset('/Game/MinecraftBlocks/SM_MC_Tnt.SM_MC_Tnt')
   local c=component(s.actor,'StaticMeshComponent',s.actor.CapsuleComponent)
   c:SetStaticMesh(mesh);c:SetMaterial(0,mesh:GetMaterial(0));c:SetCastShadow(false);c:SetMobility(2);c:SetVisibility(false,false)
   s.tntBaseMaterial48=mesh:GetMaterial(0)
   local ok,white=pcall(function()return asset('/Game/MinecraftBlocks/SM_MC_WhiteWool.SM_MC_WhiteWool'):GetMaterial(0)end)
   if ok and V(white)then s.tntFlashMaterial48=white end

   pcall(function()
    local K,master=UE.Object('/Script/Engine.Default__KismetMaterialLibrary'),asset('/Game/MinecraftBlocks/M_MC_Master_masked_light.M_MC_Master_masked_light')
    local function glow(atlas)
     local mid=K:CreateDynamicMaterialInstance(s.actor,master,UE.FindOrAddFName('None'),0);assert(V(mid))
     mid:SetTextureParameterValue(UE.FindOrAddFName('Atlas'),asset('/Game/MinecraftBlocks/'..atlas..'.'..atlas));return mid
    end
    local base,flash=glow('T_MC_Atlas_Tnt'),glow('T_MC_Atlas_WhiteWool')
    s.tntBaseMaterial48=base;s.tntFlashMaterial48=flash;c:SetMaterial(0,base)
   end)
   return c
  end,

  mark=function(c)if Dark72.state then pcall(Dark72.mark,Dark72,c)end end,
  flash=function(s,white)
   if not V(s.tntComponent48)or s.tntWhite48==white or not V(s.tntBaseMaterial48)then return end
   s.tntComponent48:SetMaterial(0,white and(V(s.tntFlashMaterial48)and s.tntFlashMaterial48 or s.tntBaseMaterial48)or s.tntBaseMaterial48);s.tntWhite48=white
  end,
  move=function(s,e,from,to,probe)
   if Pursuit.len(Pursuit.sub(from,to))<.01 then return true end

   if math.abs(from.X-to.X)>.01 or math.abs(from.Y-to.Y)>.01 or not probe.capsuleClear(to)or probe.sweep(from,to)<.999 then return false end
   _G.MC_OUT_K('K2_SetActorLocation',s.actor,to,true,{},false)
   return Pursuit.len(Pursuit.sub(vec(s.actor:K2_GetActorLocation()),to))<5
  end,
  bombSweep=function(s,e,from,to,radius)
   local hit={};local color={R=0,G=0,B=0,A=0}
   if _G.MC_OUT_K('CapsuleTraceSingle',UE.GetKismetSystemLibrary(),e.player,from,to,radius,radius,0,false,{s.actor,e.player},0,hit,true,color,color,0)then
    
    if hit.Location then return vec(hit.Location)end
    return vec(from) 
   end
  end,
  warning=function(s,p,radius)
   local c=s.tntBoundary
   if not p then if V(c)then c.bEnabled=false end;return end
   if not V(c)then
    local material=asset('/Game/PalCraftContact94/M_TntBoundary.M_TntBoundary')
    c=s.actor:AddComponentByClass(UE.Object('/Script/Engine.PostProcessComponent'),true,tf(),false)
    assert(V(c),'TNT boundary component');s.tntBoundary=c;c.bEnabled=false;c.bUnbound=true;c.Priority=1100;c.BlendWeight=1
    local mid=UE.Object('/Script/Engine.Default__KismetMaterialLibrary'):CreateDynamicMaterialInstance(s.actor,material,UE.FindOrAddFName('None'),0)
    assert(V(mid),'TNT boundary material');s.tntBoundaryMaterial=mid;c:AddOrUpdateBlendable(mid,1)
   end
   local mid=s.tntBoundaryMaterial
   mid:SetVectorParameterValue(UE.FindOrAddFName('Blast'),{R=p.X,G=p.Y,B=p.Z,A=1})
   mid:SetScalarParameterValue(UE.FindOrAddFName('Radius'),radius);c.bEnabled=true
  end,
  phantoms=function(s,p,radius)
   local ph=s.phantom72;if not ph then return end
   for _,row in ipairs(ph.state.rows)do
    if row.hp>0 and Pursuit.len(Pursuit.sub(row.p,p))<=radius then row.hp=0 end
   end
  end,
  burst=function(e,p)if UE.effects66 then UE.effects66:emit(e,'explosion',p)end end,
  sound=function(name,p,e)if ctx.sound then ctx.sound:play(name,p,.85,e)end end,
  basePower=function()return B:data('MC_DiamondSword').AttackValue end,
  targets=function(s,e,p,radius)
   local targets,seen={},{}
   local function add(a)
    if not V(a)or a==s.actor or not V(a.CharacterParameterComponent)or not V(a.CapsuleComponent)then return end
    local id=a:GetAddress();if seen[id]or R.companions[id]then return end
    local cp=a.CharacterParameterComponent
    if cp:IsDead()or cp:GetIsCapturedProcessing()then return end
    if V(e.world)and a:GetWorld():GetAddress()~=e.world:GetAddress()then return end
    for _,row in pairs(R.companions)do if row.actor==a then return end end
    if Pursuit.len(Pursuit.sub(vec(a:K2_GetActorLocation()),p))>radius then return end
    seen[id]=true;targets[#targets+1]=a
   end
   add(e.player)
   local holder=V(e.controller)and e.controller.BP_OtomoPalHolderComponent
   if V(holder)then add(holder:TryGetSpawnedOtomo())end
   return targets
  end,
  line=function(s,e,from,to,target)
   local hit={};local color={R=0,G=0,B=0,A=0}
   return not _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,from,to,0,false,{s.actor,target},0,hit,true,color,color,0)
  end,
  damage=function(s,target,p,power)
   local info={Attacker=s.actor,Defender=target,HitComponent=target.CapsuleComponent,Power=power,Category=0,Element=0,AttackType=0,WeaponType=0,
    HitLocation=vec(p),HitInfo={bBlockingHit=true,ImpactPoint=vec(p),Location=vec(p)},IsLeanBack=true,IsBlow=false,BlowVelocity={X=0,Y=0,Z=0},
    SneakAttackRate=1,DamageRatePerCollision=1,PvPBuildingDamageRate=0,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=0,WeaponDamageRatePvP=1,
    AttackStaticItemID=UE.FindOrAddFName('None'),bAttackableToFriend=false,IgnoreShield=false,CameraShake=0}
   UE.Object('/Script/Pal.Default__PalUtility'):ProcessDamageAndPlayEffects(s.actor,target,info)
  end})
 function R:tnt48(s,name,...)
  local ok,result=self:effect(s,'TNT_'..name..'_ERROR',Tnt48[name],Tnt48,s,...)
  if not ok then pcall(Tnt48.clear,Tnt48,s)end
  return ok and result
 end
 function R:skinPal(a,id)
  local mesh=a.Mesh;local original,painted={},{};local count=mesh:GetNumMaterials();local chosen=0
  local miClass=UE.Object('/Script/Engine.MaterialInstance');local matClass=UE.Object('/Script/Engine.Material')
  for i=0,count-1 do
   local source=mesh:GetMaterial(i);original[i]=source;local node=source;local best,score,masked,blend=nil,-999,false,0
   local overrideBlend,eye
   for _=1,5 do
    if not V(node)then break end
    if node:GetFullName():lower():find('eye',1,true)then eye=true end
    if node:IsA(matClass)then blend=overrideBlend or node.BlendMode;masked=blend==1;break end
    if not node:IsA(miClass)then break end
    local props=node.BasePropertyOverrides
    if overrideBlend==nil and props.bOverride_BlendMode then overrideBlend=props.BlendMode end
    node.TextureParameterValues:ForEach(function(_,v)
     local p=v:get();local value=p.ParameterValue;if not V(value)then return end
     local name=str(p.ParameterInfo.Name):lower();local rank=0
     if name:find('base',1,true)or name:find('albedo',1,true)or name:find('diff',1,true)then rank=100
     elseif name:find('color',1,true)then rank=60 end
     if name:find('normal',1,true)or name:find('mask',1,true)or name:find('noise',1,true)or name:find('emiss',1,true)then rank=-1000 end
     if rank>score then best,score=value,rank end
    end)
    node=node.Parent
   end

   local body=V(best)and score>=60 and best:GetFullName():lower():find('body',1,true)
   if not eye and(blend==0 or(masked and body))then
   local path=masked and'/Game/PalCraftRaid38/M_ErrorSkin_Masked.M_ErrorSkin_Masked'or'/Game/PalCraftRaid38/M_ErrorSkin.M_ErrorSkin'
   local parent=asset(path);local mid=UE.Object('/Script/Engine.Default__KismetMaterialLibrary'):CreateDynamicMaterialInstance(a,parent,UE.FindOrAddFName('None'),0);assert(V(mid))
   if V(best)and score>=60 then mid:SetTextureParameterValue(UE.FindOrAddFName('BaseTexture'),best);chosen=chosen+1 end
   mid:SetScalarParameterValue(UE.FindOrAddFName('Seed'),ids[id]);mid:SetScalarParameterValue(UE.FindOrAddFName('Light'),.12)
   mesh:SetMaterial(i,mid);painted[i]=mid
   end
  end
  self.members[a:GetAddress()].painted=painted
  self:event('PAL_SKIN',{id=id,slots=count,nativeTextures=chosen});return original
 end
 function R:bind(a,e)
  local address=a:GetAddress();if self.actors[address]then return end
  local root=a.CapsuleComponent;local movement=a.CharacterMovement;local cp=a.CharacterParameterComponent;local ai=a:GetController();assert(V(ai),'Raid human controller not ready')

  local brain=ai.BrainComponent;local actions=ai:GetAIActionComponent();assert(V(actions),'Native NPC action component missing')
  
  asset('/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody');asset('/Game/PalCraftRaid38/M_UnknownSkin.M_UnknownSkin')
  asset(held.MC_DiamondSword.mesh);asset(held.MC_Bow.mesh)
  local texture=UE.texRuntime:load('textures/entity/player/wide/steve.png',nil);assert(V(texture),'Cooked Steve skin missing')
  local optionalShield=pcall(asset,'/Game/PalCraftRaid31/SM_Shield.SM_Shield')
  if not optionalShield then self:event('SHIELD_COSMETIC_MISSING')end
  local mesh=component(a,'PoseableMeshComponent',root);mesh:SetVisibility(false,false)
  mesh:SetSkinnedAssetAndUpdate(asset('/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody'),true)
  mesh:SetBoundsScale(3);mesh:SetCullDistance(0);mesh.bUseAttachParentBound=false;mesh.VisibilityBasedAnimTickOption=0
  local half=root:GetUnscaledCapsuleHalfHeight();_G.MC_OUT_K('K2_SetRelativeTransform',mesh,tf({X=0,Y=0,Z=-half},M.axis(0,0,1,-math.pi/2)),false,{},true)
  skin.apply(mesh,texture,asset,nil)
  
  local white=UE.Object('/Script/Engine.Default__KismetMaterialLibrary'):CreateDynamicMaterialInstance(a,asset('/Game/PalCraftRaid38/M_UnknownSkin.M_UnknownSkin'),UE.FindOrAddFName('None'),0)
  white:SetTextureParameterValue(UE.FindOrAddFName('SkinTexture'),texture);mesh:SetMaterial(0,white)
  local pose=Pose.new(ctx,M);pose:bind(mesh);pose:tick({mode='hover',pitch=.25})
  local p=vec(a:K2_GetActorLocation());local state={uid='raid38:'..address,actor=a,position=p,yaw=a:K2_GetActorRotation().Yaw,durability=336}
  local s={actor=a,mesh=mesh,pose=pose,state=state,host=a,generation=address,index=address,bowStages={},
   timeline=Rules.new(os.clock(),cfg),ground=p,sky={X=p.X,Y=p.Y,Z=p.Z+(cfg.skyHeight or 1000)},yaw=state.yaw,lastAt=os.clock(),at=0,
   saved={walk=movement.MaxWalkSpeed,mode=movement.MovementMode,gravity=movement.GravityScale,tick=a.Mesh.VisibilityBasedAnimTickOption,pauseAnim=a.Mesh.bPauseAnims,controllerTick=ai:IsActorTickEnabled(),collision=root:GetCollisionEnabled(),visible=a.Mesh:IsVisible(),orient=movement.bOrientRotationToMovement,desired=movement.bUseControllerDesiredRotation,controlYaw=a.bUseControllerRotationYaw}}
  for stage=0,2 do local ok,m=pcall(asset,'/Game/PalCraftBow22/SM_BowPull'..stage..'.SM_BowPull'..stage);if ok then s.bowStages[stage]=m end end
  s.weapon=static(a,held.MC_DiamondSword.mesh,mesh,'hand_r')
  if optionalShield then s.shield=static(a,'/Game/PalCraftRaid31/SM_Shield.SM_Shield',mesh,'hand_l')end
  s.brain=brain;s.actions=actions;s.saved.actionsTick=actions:IsComponentTickEnabled()
  local committed,why=pcall(function()
   if V(brain)then brain:StopLogic('PalCraft ??? phase ownership')end
   actions:SetComponentTickEnabled(false)
   ai:SetActorTickEnabled(false);a.Mesh.bPauseAnims=true
   a.Mesh.VisibilityBasedAnimTickOption=0;a.Mesh:SetVisibility(false,true)
   movement.bOrientRotationToMovement=false;movement.bUseControllerDesiredRotation=false;a.bUseControllerRotationYaw=false
   movement:StopMovementImmediately();movement:SetMovementMode(0,0);cp:SetMuteki(UE.FindOrAddFName('PalCraftRaid38Sky'),true);s.invulnerable=true
   root:SetCollisionEnabled(0);ai:StopMovement();mesh:SetHiddenInGame(false,false);mesh:SetVisibility(true,false)
   _G.MC_OUT_K('K2_SetActorLocation',a,s.sky,false,{},true)
  end)
  if not committed then
   self.actors[address]=s;self:retire(address,true)
   for _,c in ipairs({s.mesh,s.weapon,s.shield})do if V(c)then c:K2_DestroyComponent(a)end end
   error(why)
  end
  self.actors[address]=s;UE.shield31.actors[address]=state
  self:event('VISIBLE_BOUND',{id='PC31_Unknown',brainPresent=V(brain),actionsPaused=not actions:IsComponentTickEnabled(),texture=texture:GetFullName()})
 end
 function R:observeGuardian(a,id)
  local name=a:GetFullName();local dead=a.CharacterParameterComponent:IsDead();local row=self.companions[id]
  
  if not row and dead then return end
  local current=row and V(row.actor)and row.actor:GetFullName()==row.name and V(row.actor.CharacterParameterComponent)and not row.actor.CharacterParameterComponent:IsDead()
  if not row or(not dead and not current)then row={actor=a,name=name,seenAt=os.clock()};self.companions[id]=row end
  if row.name==name then if dead then row.observedDead=true else row.seenAlive=true end end
  if V(self.active)and row.name==name and not dead and not row.discovery40 then
   local ok,_,reason=pcall(function()return dofile(ctx.base..'/raid40_dex.lua')(ctx):observe(id,row)end)
   row.discovery40=not ok or reason~='not_ready'
   if not ok and not self.dexWarned40 then self.dexWarned40=true;ctx.log('MC40_DEX_OBSERVE_FAILED')end
  end
  return row
 end
 function R:recordGuardianDeath(id)
  local row=self.companions[id]
  if row and V(row.actor)and row.actor:GetFullName()==row.name and V(row.actor.CharacterParameterComponent)and not row.actor.CharacterParameterComponent:IsDead()then return false end
  row=row or{};self.companions[id]=row;row.observedDead=true;row.nativeDeath=true;return true
 end
 function R:placeGuardians(e)

  local now=os.clock();local center;for _,s in pairs(self.actors)do if s.timeline.phase=='guardians'then center=s.ground;break end end
  if not center then return end
  for id,row in pairs(self.companions)do local a=row.actor
   if not row.observedDead and V(a)and a:GetFullName()==row.name and V(a.CharacterParameterComponent)and not a.CharacterParameterComponent:IsDead()then
   if not row.placementTried and now-(row.seenAt or now)>=.6 and V(a:GetController())and a:GetController():GetClass():GetFullName():find('RaidBoss',1,true)then
    row.placementTried=true;local baseAngle=(ids[id]-1)*math.pi*2/3
    local ok,centerFloor=self:effect(row,'GUARDIAN_FLOOR_ERROR',self.floor,self,e,center,{actor=a})
    local moved=false
    if ok and centerFloor then for _,choice in ipairs({{1600,0},{1200,0},{1200,math.pi/9}})do
     local angle=baseAngle+choice[2];local point={X=center.X+choice[1]*math.cos(angle),Y=center.Y+choice[1]*math.sin(angle),Z=center.Z}
     local floorOk,floor=self:effect(row,'GUARDIAN_FLOOR_ERROR',self.floor,self,e,point,{actor=a})
     if floorOk and floor and math.abs(floor.Z-centerFloor.Z)<=300 then
      local half=a.CapsuleComponent:GetScaledCapsuleHalfHeight();local low={X=center.X,Y=center.Y,Z=centerFloor.Z-half+160};local high={X=floor.X,Y=floor.Y,Z=floor.Z-half+160}
      local clearOk,clear=self:effect(row,'GUARDIAN_PATH_ERROR',self.clearGuardianPath,self,e,a,low,high)
      if clearOk and clear then moved=a:K2_TeleportTo(floor,{Pitch=0,Yaw=math.deg(angle)+180,Roll=0})
       if moved then row.placementAt=now;self:event('GUARDIAN_PLACED',{id=id,moved=true,position=floor});break end
      end
     end
    end end
    if not moved then self:event('GUARDIAN_NATIVE_POSITION',{id=id})end
   elseif row.placementAt and not row.placementLogged and now-row.placementAt>=5 then
    row.placementLogged=true;self:event('GUARDIAN_POSITION_5S',{id=id,position=vec(a:K2_GetActorLocation())})
   end
   end
  end
 end
 function R:clearGuardianPath(e,a,from,to)
  local hit={};local color={R=0,G=0,B=0,A=0};local ignore={e.player,a}
  for _,row in pairs(self.companions)do if V(row.actor)then ignore[#ignore+1]=row.actor end end
  return not _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,from,to,0,false,ignore,0,hit,true,color,color,0)
 end
 function R:hideDefeatedGuardians()
  for id,row in pairs(self.companions)do local a=row.actor
   if row.observedDead and V(a)and a:GetFullName()==row.name and V(a.Mesh)then

    if a.Mesh:IsVisible()then a.Mesh:SetVisibility(false,true)end
    if a.Mesh:GetCollisionEnabled()~=0 then a.Mesh:SetCollisionEnabled(0)end
    if not row.corpseHidden then row.corpseHidden=true
     self:event('GUARDIAN_CORPSE_HIDDEN',{id=id,capsuleCollision=V(a.CapsuleComponent)and a.CapsuleComponent:GetCollisionEnabled()or'removed'})
    end
   end
  end
 end
 function R:raidCharacters(now,cachedRaid)

  if cachedRaid and now<(self.reconcileMembersAt or 0) then
   local known={}
   for address,s in pairs(self.actors)do
    local member=self.members[address]
    if V(s.actor) and member and s.actor:GetFullName()==member.name then known[#known+1]=s.actor end
   end
   if #known==1 then
    local complete=true
    for id in pairs(ids)do
     local row=self.companions[id]
     if not row then complete=false;break end
     if not row.observedDead then
      if not V(row.actor) or row.actor:GetFullName()~=row.name or not V(row.actor.CharacterParameterComponent)then complete=false;break end
      known[#known+1]=row.actor
     end
    end
    if complete then return known end
   end
  end
  self.reconcileMembersAt=now+2
  return FindAllOf('PalCharacter')or{}
 end
 function R:findComponent(now)
  if self.componentWatch==nil then
   self.componentWatch=type(NotifyOnNewObject)=='function' and pcall(NotifyOnNewObject,'/Script/Pal.PalRaidBossComponent',function()
    self.componentRefreshAt=nil;self.scanAt=0
   end)
   ctx.log('MC38_RAID_DISCOVERY mode='..(self.componentWatch and 'construction' or 'poll'))
  end

  if not self.componentWatch or now>=(self.componentRefreshAt or 0) then
   self.componentList=FindAllOf('PalRaidBossComponent')or{}
   self.componentRefreshAt=now+2
  end
  for _,c in ipairs(self.componentList or{})do
   if V(c) and c:IsA(UE.Object('/Script/Pal.PalRaidBossComponent')) and str(c:GetStartItemName())=='MC_UnknownSummon'then return c end
  end
 end
 function R:scan(e)
  local active
  local old,row=self.active,self.activeIdentity52;local cached52=false

  if row and V(old)and old:GetAddress()==row.address
   and old:GetFullName()==row.name and old:GetClass():GetFullName()==row.class and str(old:GetStartItemName())=='MC_UnknownSummon'then active=old;cached52=true end
  if not active then
   active=self:findComponent(os.clock())
  end
  if not V(active)then
   if self.active then for address in pairs(self.actors)do self:retire(address,true)end;for address in pairs(self.failed or{})do self:retire(address,true)end;self.members={};self.companions={};self.attempted={}end
   if self.active then self.armedUntil52=math.max(self.armedUntil52 or 0,os.clock()+10)end
   self.active=nil;self.activeIdentity52=nil;return
  end
  if not cached52 then self.activeIdentity52={address=active:GetAddress(),name=active:GetFullName(),class=active:GetClass():GetFullName()}end
  self.active=active
  for _,a in ipairs(self:raidCharacters(os.clock(),cached52))do if V(a)and V(a.CharacterParameterComponent)then
   local cp=a.CharacterParameterComponent;local ip=cp:GetIndividualParameter();local id=V(ip)and str(ip:GetCharacterID());local address=a:GetAddress()
   if id and(id=='PC31_Unknown'or ids[id])then
    if ids[id]then self:observeGuardian(a,id)end
    if not cp:IsDead()and not self.members[address]then
     ip:SetUncapturable(true);local row={id=id,actor=a,name=a:GetFullName()};self.members[address]=row
     if ids[id]then local ok,result=pcall(self.skinPal,self,a,id);if ok then row.materials=result else self:event('PAL_SKIN_ERROR',{id=id,error=tostring(result)})end end
     self:event('MEMBER',{id=id,uncapturable=ip:IsUncapturable()})
    end
    local member=self.members[address]
    if member and member.painted and V(a.Mesh)and not cp:IsDead()then for index,mat in pairs(member.painted)do
     local current=a.Mesh:GetMaterial(index)
     if V(mat)and(not V(current)or current:GetAddress()~=mat:GetAddress())then a.Mesh:SetMaterial(index,mat)end
    end end
    if id=='PC31_Unknown'and not cp:IsDead()and not self.actors[address]and os.clock()>=(self.attempted[address]or 0)then
     self.attempted[address]=math.huge;local ok,why=pcall(self.bind,self,a,e)
     if not ok then self:event('BIND_ERROR',{id=id,error=tostring(why)});ctx.log('MC38_BIND_ERROR '..tostring(why))end
    end
   end
  end end
  self:effect(self,'GUARDIAN_PLACEMENT_ERROR',self.placeGuardians,self,e)
  for _,s in pairs(self.actors)do if s.timeline.phase~='guardians'then
   self:effect(s,'CORPSE_HIDE_ERROR',self.hideDefeatedGuardians,self);break
  end end

  local ok,why=pcall(function()
   active.DeadRaidBossPalList:ForEach(function(_,entry)
    local handle=entry:get();if not V(handle)then return end
    local ip=handle:TryGetIndividualParameter();if not V(ip)then return end
    local id=str(ip:GetCharacterID());if ids[id]then self:recordGuardianDeath(id)end
   end)
  end)
  if not ok and not self.deathHandleWarned then self.deathHandleWarned=true;ctx.log('MC38_NATIVE_DEATH_HANDLES_UNAVAILABLE '..tostring(why))end
 end
 function R:protected(target)
  if not V(target)then return false end;local address=target:GetAddress();local s=self.actors[address]or(self.failed and self.failed[address]);return s and s.invulnerable==true or false
 end
 function R:target(e,p)

  return e.player
 end
 function R:floor(e,p,s)
  local hit={};local c={R=0,G=0,B=0,A=0};local ignore={e.player,s.actor}
  for _,row in pairs(self.companions)do if V(row.actor)then ignore[#ignore+1]=row.actor end end
  local ok=_G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,{X=p.X,Y=p.Y,Z=p.Z+800},{X=p.X,Y=p.Y,Z=p.Z-1800},0,false,ignore,0,hit,true,c,c,0)
  if ok and hit.ImpactNormal and hit.ImpactPoint and hit.ImpactNormal.Z>.7 then return{X=p.X,Y=p.Y,Z=hit.ImpactPoint.Z+s.actor.CapsuleComponent:GetScaledCapsuleHalfHeight()+4}end
 end
 local function swordDamage(s,target,q,id,multiplier)
  local data=B:data(id);local info={Attacker=s.actor,Defender=target,Power=math.floor(data.AttackValue*multiplier),Category=0,Element=0,AttackType=1,WeaponType=7,HitLocation=vec(q),HitInfo={bBlockingHit=true,ImpactPoint=vec(q)},IsLeanBack=true,IsBlow=false,BlowVelocity={X=0,Y=0,Z=0},SneakAttackRate=1,DamageRatePerCollision=1,PvPBuildingDamageRate=1,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=1,WeaponDamageRatePvP=1,AttackStaticItemID=UE.FindOrAddFName(id),bAttackableToFriend=false}
  info.HitComponent=target.CapsuleComponent
  UE.Object('/Script/Pal.Default__PalUtility'):ProcessDamageAndPlayEffects(s.actor,target,info)
 end
 function R:melee(s,target)
  if not V(target)or not V(target.CharacterParameterComponent)or target.CharacterParameterComponent:IsDead()then return end
  local comp=target.CapsuleComponent;if not V(comp)or not V(s.actor)then return end
  local p,q=s.actor:K2_GetActorLocation(),target:K2_GetActorLocation();if(p.X-q.X)^2+(p.Y-q.Y)^2>340^2 or math.abs(p.Z-q.Z)>220 then return end
  swordDamage(s,target,q,'MC_DiamondSword',.8)
 end
 function R:greatswordContact(s,e,target,hand,progress)
  local strike=s.great86
  if strike.hit or progress<=strike.lastProgress then return end
  local from,previous=strike.lastProgress,strike.lastHand or hand
  strike.lastProgress=progress
  local q=vec(target:K2_GetActorLocation());local cap=target.CapsuleComponent
  if not V(cap) or not Greatsword.contact(strike,from,progress,previous,hand,q,cap:GetScaledCapsuleRadius(),cap:GetScaledCapsuleHalfHeight())then return end
  local black={R=0,G=0,B=0,A=0}
  if _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,hand,q,0,false,{s.actor,target},0,{},true,black,black,0)then return end
  strike.hit=true
  swordDamage(s,target,q,'MC_NetheriteSword',1.25)
  self:event('GREATSWORD_HIT',{action=strike.plane})
 end
 function R:readBounds40(e,s)
  local boxes,details={},{};local readable=0
  for _,model in ipairs(FindAllOf('PalRaidBossAreaInstanceModel')or{})do if V(model)then
   local row
   local ok,box=pcall(function()
    if str(model.StaticItemId)~='MC_UnknownSummon'then return end
    if readable>=4 then return end
    readable=readable+1;local b=model.StageAreaBounds
    row={status='reading'};details[#details+1]=row
    local copy={Min=vec(b.Min),Max=vec(b.Max),IsValid=b.IsValid}
    local known={s.ground,vec(e.player:K2_GetActorLocation())}

    local validation={Min=copy.Min,Max=copy.Max,IsValid=copy.IsValid}
    if type(validation.IsValid)=='function'then validation.IsValid=nil end

    local valid,reason=Intercept.validateBox(validation,{known[1],known[2]})
    row.raw=copy;row.known=known;row.status=valid and'accepted'or reason;row.flagType=type(b.IsValid)
    row.size={X=copy.Max.X-copy.Min.X,Y=copy.Max.Y-copy.Min.Y,Z=copy.Max.Z-copy.Min.Z};row.containment={}
    for i,p in ipairs(known)do row.containment[i]=p.X>=copy.Min.X and p.X<=copy.Max.X and p.Y>=copy.Min.Y and p.Y<=copy.Max.Y and p.Z>=copy.Min.Z and p.Z<=copy.Max.Z end
    
    local startOk,start=pcall(function()return vec(model.StartPointTransform.Translation)end)
    row.startPointRead=startOk
    if startOk then
     row.startPoint=start;known[3]=start
     row.containment[3]=start.X>=copy.Min.X and start.X<=copy.Max.X and start.Y>=copy.Min.Y and start.Y<=copy.Max.Y and start.Z>=copy.Min.Z and start.Z<=copy.Max.Z
    end
    return valid
   end)
   if not ok and row then row.status='native read failed'end
   if ok and box then boxes[#boxes+1]=box end
  end end
  local box=#boxes==1 and boxes[1]or nil
  return{source=box and'native'or'fallback',readable=readable,matches=#boxes,box=box,details=details},box
 end
 function R:bounds40(e,s,radius)
  if s.motionBounds then return s.motionBounds end
  local cylinder=Pursuit.bounds(s.ground,cfg.rageRadius40 or 5000,300,cfg.rageHeight40 or 20000)
  local info,box=self:readBounds40(e,s)
  s.bounds40=info
  local leash=not box and cylinder or nil
  info.constraint=box and'native_box'or'fallback_50m'
  if box and math.max(box.Max.X-box.Min.X,box.Max.Y-box.Min.Y)>20000 then

   leash=Pursuit.bounds(s.ground,8000,300,cfg.rageHeight40 or 20000);info.constraint='native_box_and_80m'
  end
  s.motionBounds=Intercept.boundsFn(box,radius+100,leash)
  self:event('BOUNDS',{source=s.bounds40.source,box=box,matches=info.matches})
  return s.motionBounds
 end
 function R:motionProbe(e,s,target)
  local capsule=s.actor.CapsuleComponent;local targetCapsule=target.CapsuleComponent
  if not V(capsule)or not V(targetCapsule)then return end
  local radius,half=capsule:GetScaledCapsuleRadius(),capsule:GetScaledCapsuleHalfHeight()
  local ignore={s.actor,e.player,target};local color={R=0,G=0,B=0,A=0};local system=UE.GetKismetSystemLibrary()

  local function line(a,b)local hit={};local blocked=_G.MC_OUT_K('LineTraceSingle',system,e.player,a,b,0,false,ignore,0,hit,true,color,color,0);return blocked,hit end
  local function floor(p)
   local hit,info=line({X=p.X,Y=p.Y,Z=p.Z+200},{X=p.X,Y=p.Y,Z=p.Z-3000})
   if hit and info.ImpactNormal and info.ImpactNormal.Z>.7 and info.ImpactPoint then return info.ImpactPoint.Z end
  end
  local probe={floor=floor,inBounds=self:bounds40(e,s,radius)}
  function probe.capsuleClear(p)
   local hit={};return not _G.MC_OUT_K('CapsuleTraceSingle',system,e.player,p,{X=p.X,Y=p.Y,Z=p.Z+1},math.max(1,radius-1),math.max(radius,half-1),0,false,ignore,0,hit,true,color,color,0)
  end
  function probe.lineOfSight(a,b)return not line(a,b)end
  function probe.sweep(a,b)
   local hit={};local blocked=_G.MC_OUT_K('CapsuleTraceSingle',system,e.player,a,b,math.max(1,radius-1),math.max(radius,half-1),0,false,ignore,0,hit,true,color,color,0)
   if not blocked then return 1 end
   return type(hit.Time)=='number'and math.max(0,hit.Time-.02)or 0
  end
  local q=vec(target:K2_GetActorLocation());local floorZ=floor(q)
  return probe,{pos=q,feetZ=q.Z-targetCapsule:GetScaledCapsuleHalfHeight(),floorZ=floorZ,yaw=target:K2_GetActorRotation().Yaw},{halfHeight=half}
 end
 function R:sense45(s,e,target,now,hp,distance)
  if now>=(s.senseAt45 or 0)then
   s.senseAt45=now+.2
   local p=vec(s.actor:K2_GetActorLocation());local probe,snapshot,opt=self:motionProbe(e,s,target)
   local v={los=false,noGround=true,targetAir=true,selfAir=true,dz=0}
   if probe then
    local selfFloor=probe.floor(p);local feet=p.Z-opt.halfHeight
    v.dz=snapshot.feetZ-feet;v.targetAir=Pursuit.isAirborne(snapshot,Pursuit.opt(opt))
    v.noGround=snapshot.floorZ==nil or v.targetAir
    v.selfAir=selfFloor==nil or feet-selfFloor>60
    local origin=V(s.weapon)and s.weapon:K2_GetComponentLocation()or p
    v.los=probe.lineOfSight({X=origin.X,Y=origin.Y,Z=origin.Z+20},{X=snapshot.pos.X,Y=snapshot.pos.Y,Z=snapshot.pos.Z+20})
   end
   if s.hp45 and hp<s.hp45 then s.threatUntil45=now+.45;s.hurtAt47=now end;s.hp45=hp
   local c=e.controller
   if V(c)and not c.bShowMouseCursor and distance<=700 and c:IsInputKeyDown({KeyName=UE.FindOrAddFName('LeftMouseButton')})then
    local q=target:K2_GetActorLocation();local yaw=math.rad(c:GetControlRotation().Yaw)
    if(p.X-q.X)*math.cos(yaw)+(p.Y-q.Y)*math.sin(yaw)>distance*.7 then s.threatUntil45=now+.35 end
   end
   s.sense45=v
  end
  local v={};for key,value in pairs(s.sense45 or{})do v[key]=value end
  s.receipt45=s.receipt45 or Motion45.newReceipt();Motion45.receipt(s.receipt45,now,0,0)
  v.distance=distance;v.stuck=s.receipt45.stuck;v.threat=now<(s.threatUntil45 or 0)
  v.guardReady=V(s.shield)and(s.state.durability or 0)>0 and now>=(s.state.disabledUntil or 0)
  v.blinkFailed=s.blinkFailed45==true
  return v
 end
 function R:prepareBlink47(s,e,target,now)
  s.blinkPlan47=false;self:visual47(s,'clear')
  local probe,snapshot,opt=self:motionProbe(e,s,target);if not probe then return false end
  if s.timeline.phase~='rage'and Pursuit.isAirborne(snapshot,Pursuit.opt(opt))then return false end
  s.blinkSerial40=(s.blinkSerial40 or 0)+1
  local velocity=s.targetVelocity40 or{X=0,Y=0,Z=0}
  local unstable=s.timeline.blinkMode48=='unstable'
  local spec=unstable and{family='cardinal',angles={0},radius=560,intent='sword'}or Rules.blinkSpec47(s.timeline,velocity,now>=((s.timeline.cd or{}).bow or 0))
  local anchor,yaw=Intercept.blinkAnchor(snapshot.pos,velocity,(s.markSeconds40 or.28)+.1)
  if unstable then
   local timeline=s.timeline
   if not timeline.glitchOrigin48 then
    local origin=vec(s.actor:K2_GetActorLocation());local floor=probe.floor(origin)
    origin.airborne=floor==nil or origin.Z-opt.halfHeight-(floor or 0)>60
    timeline.glitchOrigin48=origin
   end
   anchor=vec(snapshot.pos);yaw=0
   local order={0,180,90,270};local index=timeline.chainIndex47 or 1
   if index<=4 then
    spec.angles={};for _,angle in ipairs(order)do
     local a=((timeline.glitchStart48 or 0)*90+angle)%360
     if not(timeline.glitchVisited48 or{})[a]then spec.angles[#spec.angles+1]=a end
    end
   else spec.family='cardinal_return'end
  end
  local anticipated={pos=anchor,feetZ=snapshot.feetZ,floorZ=snapshot.floorZ,yaw=yaw or snapshot.yaw}
  opt.angles=spec.angles;opt.blinkRadius=spec.radius
  local clear,sight=probe.capsuleClear,probe.lineOfSight
  probe.capsuleClear=function(p)return Pursuit.len(Pursuit.sub(p,snapshot.pos))>=420 and clear(p)end
  probe.lineOfSight=function(p)return sight(p,snapshot.pos)end
  local point,rejected
  if unstable and(s.timeline.chainIndex47 or 1)==5 then
   local origin=s.timeline.glitchOrigin48;point={X=origin.X,Y=origin.Y,Z=origin.Z,airborne=origin.airborne,angle=0}
   local dx,dy=origin.X-snapshot.pos.X,origin.Y-snapshot.pos.Y;local d=math.sqrt(dx*dx+dy*dy)
   if d<480 then
    if d<.01 then local a=math.rad((s.timeline.lastAngle47 or 0)+180);dx,dy,d=math.cos(a),math.sin(a),1 end
    point.X=point.X+dx/d*520;point.Y=point.Y+dy/d*520
   end
   local floor=not point.airborne and probe.floor(point)
   if not(probe.inBounds(point)and probe.capsuleClear(point)and probe.lineOfSight(point,snapshot.pos))
    or(not point.airborne and(not floor or math.abs(point.Z-floor-opt.halfHeight-4)>15))then point=nil end
  else point,rejected=Pursuit.chooseBlink(anticipated,1,probe,opt)end
  if not point and unstable and(s.timeline.chainIndex47 or 1)<5 and next(s.timeline.glitchVisited48 or{})then

   s.timeline.chainIndex47=5;s.timeline.step=math.max(1,#s.timeline.sequence-1)
   return self:prepareBlink47(s,e,target,now)
  end
  if not point then self:event('BLINK_REJECTED',{rejected=rejected});return false end
  s.blinkPlan47={point=point,halfHeight=opt.halfHeight,family=spec.family,intent=spec.intent}
  s.timeline.blinkIntent47=spec.intent
  self:visual47(s,'mark',e,s.blinkPlan47,now,s.markSeconds40 or.28)
  ctx.log('MC47_PEARL_MARK family='..spec.family..' intent='..spec.intent..' chain='..tostring(s.timeline.chainIndex47 or 1)..'/'..tostring(s.timeline.chainCount47 or 1))
  return true
 end
 function R:blink40(s,e,target,strict)

  if s.blinkPlan47==nil and not strict then if not self:prepareBlink47(s,e,target,os.clock())then return false end end
  local plan=s.blinkPlan47;if not plan then return false end
  local probe,snapshot=self:motionProbe(e,s,target);if not probe then return false end
  local point=plan.point
  local valid=probe.inBounds(point)and probe.capsuleClear(point)and probe.lineOfSight(point,snapshot.pos)
   and Pursuit.len(Pursuit.sub(point,snapshot.pos))>=420
  if not point.airborne then
   local floor=probe.floor(point)
   valid=valid and floor~=nil and math.abs(point.Z-((floor or 0)+plan.halfHeight+4))<=15
    and not Pursuit.isAirborne(snapshot,Pursuit.opt({halfHeight=plan.halfHeight}))
  end
  if not valid then self:event('BLINK_MARK_INVALID');self:visual47(s,'cancel',e);s.blinkPlan47=false;return false end
  local before=vec(s.actor:K2_GetActorLocation());local move=s.actor.CharacterMovement;local ai=s.actor:GetController()
  if not V(move)or not V(ai)then return false end
  ai:StopMovement();move:StopMovementImmediately()
  local yaw=math.deg(math.atan(snapshot.pos.Y-point.Y,snapshot.pos.X-point.X))
  if s.actor:K2_TeleportTo(vec(point),{Pitch=0,Yaw=yaw,Roll=0})then
   s.teleported40=true;s.dash40=nil
   s.receipt45=Motion45.newReceipt();s.senseAt45=0;s.yaw=yaw;s.arrivalAt47=os.clock();s.timeline.lastAngle47=point.angle
   if plan.family=='cardinal'then s.timeline.glitchVisited48=s.timeline.glitchVisited48 or{};s.timeline.glitchVisited48[point.angle]=true end
   self:event('BLINK',{from=before,to=vec(point),airborne=point.airborne,angle=point.angle})
   self:visual47(s,'arrive',e,before,vec(point));s.blinkPlan47=nil
   return true
  else self:event('BLINK_ENCROACHED');self:visual47(s,'cancel',e);s.blinkPlan47=false;return false end
 end
 function R:move40(s,e,target,dt)
  local a=s.actor;local move=a.CharacterMovement;local ai=a:GetController()
  if not V(move)or not V(ai)then return end
  local rage=s.timeline.phase=='rage';local action=s.timeline.action
  if action=='copy_dash' then action='charge' end
  ai:StopMovement()
  if rage then
   if not s.flight40 then s.flight40={gravity=move.GravityScale,mode=move.MovementMode};self:event('FLIGHT_ON')end
   move.GravityScale=0;if move.MovementMode~=5 then move:SetMovementMode(5,0)end
   move:StopMovementImmediately()
  end
  local p=vec(a:K2_GetActorLocation());local q=vec(target:K2_GetActorLocation());local distance=Pursuit.len(Pursuit.sub(q,p))
  local moving=action=='charge'or action=='approach'or(action=='combo'and distance>250)
  if not moving then s.dash40=nil;return end
  local speed=action=='charge'and(rage and 2600 or 1400)or(rage and 1000 or 700)
  local wanted=math.min(math.max(0,distance-190),speed*dt)
  if wanted<=.001 then return end
  local now=os.clock();local probe,snapshot,opt=self:motionProbe(e,s,target)
  local status='no_probe';local airborne=false
  if probe then
   local selfFloor=probe.floor(p)
   airborne=rage and(Pursuit.isAirborne(snapshot,Pursuit.opt(opt))or selfFloor==nil or p.Z-opt.halfHeight-selfFloor>60)
  end
  if not probe then s.dash40=nil
  elseif not rage and Pursuit.isAirborne(snapshot,Pursuit.opt(opt))then status='target_air';s.dash40=nil
  elseif not airborne then

   s.groundSteer40=s.groundSteer40 or Ground.newSteer();s.dash40=nil
   local parts=math.max(1,math.min(8,math.ceil(wanted/35)));local budget=wanted/parts
   status='moving'
   for _=1,parts do
    local current=vec(a:K2_GetActorLocation());local goal={X=q.X,Y=q.Y,Z=current.Z}
    local remaining=math.max(0,math.sqrt((goal.X-current.X)^2+(goal.Y-current.Y)^2)-190)
    if remaining<=.01 then status='arrived';break end
    local safe={sweep=function(from,to)return Motion45.groundPlan(from,to,probe,opt)and 1 or 0 end}
    local next,steer=Ground.steer(s.groundSteer40,current,goal,safe,action=='charge'and'charge'or'approach',{step=math.min(budget,remaining),lookahead=40})
    if Pursuit.len(Pursuit.sub(next,current))<.01 then status=steer;break end
    local plan,reason=Motion45.groundPlan(current,next,probe,opt)
    if not plan then status=reason;break end
    local _,result=Motion45.execute(plan,current,function(point)
     _G.MC_OUT_K('K2_SetActorLocation',a,point,true,{},false)
     return vec(a:K2_GetActorLocation())
    end)
    if result~='moved'then status=result;break end
   end
  else
   if not s.dash40 or s.dashAction40~=action or(action~='charge'and s.dash40.status~='moving')then
    opt.dashMax=action=='charge'and(s.timeline.duration or .45)or .6;opt.stopRadius=190
    opt.baseSpeed=action=='charge'and 2600 or 1000
    s.dash40=Intercept.newDash(p,q,s.targetVelocity40 or{X=0,Y=0,Z=0},opt);s.dashAction40=action
   end
   local next;next,status=Intercept.stepDash(s.dash40,p,q,s.targetVelocity40 or{X=0,Y=0,Z=0},dt,probe)
   wanted=math.min(math.max(0,distance-190),s.dash40.speed*dt)
   if Pursuit.len(Pursuit.sub(next,p))>.01 then _G.MC_OUT_K('K2_SetActorLocation',a,next,true,{},false)end
  end
  local after=vec(a:K2_GetActorLocation());local delta=Pursuit.sub(after,p)
  if action=='charge' and s.timeline.intro87 and Pursuit.len(delta)>1 then
   local trail=s.dash87
   if not trail or now-trail.at>.19 then s.dash87={from=p,to=after,at=now,started=now}
   else trail.to=after;trail.at=now end
  end
  local actual=airborne and Pursuit.len(delta)or math.sqrt(delta.X*delta.X+delta.Y*delta.Y)
  if airborne and status=='moving'and actual<wanted*.35 then status='engine_blocked'end
  s.receipt45=s.receipt45 or Motion45.newReceipt();Motion45.receipt(s.receipt45,now,wanted,actual)
  s.motion40={status=status,requested=wanted,actual=actual,airborne=airborne,action=action,speed=speed,velocity=s.targetVelocity40,bounds=s.bounds40}
  if now>=(s.motionLogAt45 or 0)then
   s.motionLogAt45=now+1
   ctx.log(string.format('MC45_MOTION req=%.1f act=%.1f band=%s action=%s d=%.1f air=%s status=%s stuck=%s',s.receipt45.requested,s.receipt45.actual,tostring(s.timeline.band),action,distance,tostring(airborne),status,tostring(s.receipt45.stuck)))
  end
 end
 function R:clearPhantoms72(s,poof)
  local p=s.phantom72;if p then pcall(p.controller.clear,p.controller,p.state,poof);s.phantom72=nil end
 end
 function R:updatePhantoms72(s,e,now,phase)
  if phase~='rage'then self:clearPhantoms72(s,false);return false end
  local p=s.phantom72
  if not p then
   local adapter=PhantomAdapter72(ctx,asset,tf,Dark72,s,e,B:data('MC_DiamondSword').AttackValue)
   local controller=PhantomController72(PhantomRules72,PhantomAI72,adapter)
   p={adapter=adapter,controller=controller,state=controller:new(now),nextAt=now+25,serial=0};s.phantom72=p
  end
  p.adapter.env=e
  if not p.preloaded and not p.adapter:preloadNext()then p.preloaded=true;ctx.log('MC72_PHANTOM preloaded')end
  local action=s.timeline and s.timeline.action or ''
  local special=action=='camera_glance' or action=='reverse_sphere' or Anomaly.special(action) or action:find('^great_') or action:find('^tnt_') or s.timeline and s.timeline.chain47
  if now>=p.nextAt and not p.state.pending and not s.great86 and not special then
   local nextSerial=p.serial+1;local themes={'undead','creeper','spider','witch','enderman'};local bosses={'warden','wither','dragon'}
   local boss=nextSerial%3==0 and bosses[(p.bossIndex or 0)%3+1]or nil
   local ok=p.controller:begin(p.state,now,boss and nil or themes[math.random(#themes)],boss)
   p.nextAt=now+(ok and 25 or 5)
   if ok then p.serial=nextSerial;if boss then p.bossIndex=(p.bossIndex or 0)+1 end;Chat72:push('summon',now);ctx.log('MC72_PHANTOM begin kind='..tostring(boss or'horde'))end
  end
  if action~='error87' then p.controller:tick(p.state,now,vec(e.player:K2_GetActorLocation())) end
  return p.state.pending~=nil
 end
 function R:tick(s,e,now)
  local a=s.actor;if not V(a)or not V(s.mesh)then return false end
  if s.palbox98 then
   local ok=self:effect(s,'SPHERE_BOX_CHECK_ERROR',Capture.checkPalbox,Capture,s,now)
   if not ok then s.palbox98=nil end
  end
  local cp=a.CharacterParameterComponent;if not V(cp)then return false end
  if cp:IsDead()then Pause72:finish('boss_death');self:music(e,nil);self.darkHold72=not s.timeline.intro87 and os.clock()+90 or nil;self:tnt48(s,'clear');self:visual47(s,'death',e);s.mesh:SetVisibility(false,false);if V(s.weapon)then s.weapon:SetVisibility(false,false)end;if V(s.shield)then s.shield:SetVisibility(false,false)end;return false end
  if Pause72.snapshot then
   local ok,active=pcall(Pause72.tick,Pause72,s,e,now)
   if not ok then Pause72:finish('tick_error');ctx.log('MC72_PAUSE_ERROR '..tostring(active):sub(1,160))
   elseif active then return true end
  end
  local dt=math.min(.1,math.max(0,now-s.lastAt));s.lastAt=now
  local ai=a:GetController();if not V(ai)then return true end
  
  if V(s.actions)and s.actions:IsComponentTickEnabled()then
   s.actions:SetComponentTickEnabled(false);s.actionRestarts=(s.actionRestarts or 0)+1
   if now>=(s.actionLogAt or 0)then s.actionLogAt=now+1;self:event('ACTIONS_RESTARTED',{count=s.actionRestarts})end
  end
  if now>=(s.brainAt or 0)then s.brainAt=now+1
   if V(s.brain)and s.brain:IsRunning()then s.brain:StopLogic('PalCraft ??? phase ownership');self:event('BRAIN_RESTARTED')end
  end
  local p=a:K2_GetActorLocation();local target=self:target(e,p)
  if not V(target)or not V(target.CharacterParameterComponent)or target.CharacterParameterComponent:IsDead()then self:tnt48(s,'clear');self:clearPhantoms72(s,false);return true end
  local q=target:K2_GetActorLocation();local dx,dy=q.X-p.X,q.Y-p.Y;local distance=math.sqrt(dx*dx+dy*dy)
  if not s.tracker40 or s.trackerTarget40~=target:GetAddress()then s.tracker40=Intercept.newTracker();s.trackerTarget40=target:GetAddress()end
  s.targetVelocity40=Intercept.observe(s.tracker40,vec(q),dt)
  local roster={};for id,row in pairs(self.companions)do if row.observedDead then roster[id]=false elseif V(row.actor)and row.actor:GetFullName()==row.name and V(row.actor.CharacterParameterComponent)then roster[id]=not row.actor.CharacterParameterComponent:IsDead()end end
  local hp,maxHp=self:hpGuard(s,cp,s.timeline.phase,s.invulnerable);local decision=self:sense45(s,e,target,now,hp,distance)
  decision.summoning=s.phantom72 and s.phantom72.state.pending~=nil
  decision.greatswordUnavailable=s.greatswordUnavailable
  decision.cameraAvailable=s.timeline.phase=='rage' and not s.timeline.glanced and V(e.controller.PlayerCameraManager)
  decision.reverseSphere=not s.sphereFault and s.timeline.phase=='rage' and not e.controller.bShowMouseCursor
  decision.roster=roster;decision.hpRatio=hp/math.max(1,maxHp);decision.atFloor=hp<=1000
  if s.timeline.anomaly86 and now>=(s.readItemAt87 or 0)then
   s.readItemAt87=now+.20
   local ok,kind,id,slot=pcall(Anomaly.selected,Anomaly,e)
   if ok then s.selected87=kind and {kind=kind,id=id,slot=slot} end
  end
  decision.copyKind=s.selected87 and s.selected87.kind
  local commands={}
  if decision.summoning then s.timeline.actionAt=s.timeline.actionAt+dt
  else commands=Rules.step(s.timeline,now,decision)end
  local phase,action=s.timeline.phase,s.timeline.action;s.mode=action
  if phase=='guardians' and not s.bladeReady101 then self:warmBlade101(s,now)end
  if s.glanceShot and (action~='camera_glance' or not ctx.gameplayInput(e))then self:endGlance(s)end
   local gaugeOk,gaugeError=pcall(Gauge72.update,Gauge72,true,now)
   if not gaugeOk then pcall(Gauge72.clear,Gauge72);if not s.gaugeWarned72 then s.gaugeWarned72=true;ctx.log('MC72_NATIVE_GAUGE_ERROR '..tostring(gaugeError):sub(1,160))end end
  local move=a.CharacterMovement
  local protect=Rules.invulnerable(s.timeline)
  if protect~=s.invulnerable then cp:SetMuteki(UE.FindOrAddFName('PalCraftRaid38Sky'),protect);s.invulnerable=protect;a.CapsuleComponent:SetCollisionEnabled(protect and 0 or s.saved.collision);move:SetMovementMode(protect and 0 or 1,0)end
  self:dark(e,phase=='ascent'and math.min(1,(now-s.timeline.phaseAt)/s.timeline.ascentSeconds)or(phase=='dark'or phase=='return'or phase=='rage')and 1 or 0)
  self:music(e,(phase=='guardians')and'guardians'or'boss')
  if not s.phantomDisabled72 then
   local ok,pending=self:effect(s,'PHANTOM_ERROR',self.updatePhantoms72,self,s,e,now,phase)
   if not ok then self:clearPhantoms72(s,false);s.phantomDisabled72=true
   elseif pending then
    a.CharacterMovement:StopMovementImmediately()
    local job=s.phantom72.state.pending
    local t=math.min(1,math.max(0,1-(job.untilAt-now)/(job.windup or 1.2)))
    local reach=math.min(1,t*3)
    local pull=math.min(1,math.max(0,(t-.45)/.55))
    local heavy=job.boss=='warden'
    local scatter=job.roster[1]=='MC_Creeper'
    local swing=math.sin(pull*math.pi*.5)
    local arms={
     head={x=-.36*reach+.62*pull,y=.35*reach-.6*pull},
     body={x=(heavy and -.38 or -.13)*reach+(heavy and .66 or .22)*pull,y=.32*reach-.64*pull},
     larm={x=-1.65*reach+(heavy and 1.3 or .32)*pull,z=-.26*reach},
     rarm={x=-2.05*reach+(scatter and 1.78 or heavy and 1.5 or .67)*pull,
           z=.38*reach-(heavy and .26 or scatter and .35 or 1.34)*swing}}
    if s.timeline.intro87 then
     local lift=pull*pull*(3-2*pull)
     arms.body={x=.58*reach-(heavy and 1.1 or .75)*lift,y=heavy and 0 or -.33*lift}
     arms.rarm={x=-.43*reach-1.9*lift,z=.16*reach};arms.larm=heavy and {x=-.43*reach-1.9*lift,z=-.16*reach} or {x=.45*lift,z=-.35*reach}
     arms.rleg={x=.38*reach-.25*lift};arms.lleg={x=-.37*reach+.16*lift}
     local tile=job.positions and job.positions[1]
     if tile then s.yaw=math.deg(math.atan(tile.Y-p.Y,tile.X-p.X));a:K2_SetActorRotation({Pitch=0,Yaw=s.yaw,Roll=0},true)end
    end
    s.pose:tick({mode='idle',held=true,dt=dt,overrides=arms})
    return true
   end
  end
  if phase=='rage' and not s.hotbar72Done and now-s.timeline.phaseAt>=10 then s.hotbar72Done=true;Hotbar72:start(now)end
  Hotbar72:tick(now)
  if phase=='rage' and (s.timeline.intro87 or now-s.timeline.phaseAt>=6) and not s.warmFailed87 and not (s.pool87 and s.pool87.ready) then
   local ok=self:effect(s,'ECHO_POOL_ERROR',Anomaly.warm,Anomaly,s,now);if not ok then s.warmFailed87=true end
  end
  if phase=='rage' and action~='camera_glance' and action~='reverse_sphere' and not Anomaly.special(action) and not action:find('^great_') then
   s.cloneNext72=s.cloneNext72 or now+18
   if not s.clones72 and now>=s.cloneNext72 then
    s.cloneNext72=now+25;local ok=self:effect(s,'CLONES_ERROR',Clones72.start,Clones72,s,e,now)
    if ok then Chat72:push('clones',now)else pcall(Clones72.clear,Clones72,s,e,false)end
   end
   local ok=self:effect(s,'CLONES_TICK_ERROR',Clones72.tick,Clones72,s,e,now)
   if not ok then pcall(Clones72.clear,Clones72,s,e,false)end
  elseif s.clones72 then Clones72:clear(s,e,false)end
  for _,cmd in ipairs(commands)do
   if cmd.kind=='anomaly'then self:event('PHASE',{phase='anomaly'})
   elseif cmd.kind=='phase'then self:tnt48(s,'clear');self:event('PHASE',{phase=cmd.phase});s.guardUntil=nil;s.senseAt45=0;s.receipt45=Motion45.newReceipt()
    if cmd.phase=='descent'then
     self:effect(s,'CORPSE_HIDE_ERROR',self.hideDefeatedGuardians,self)
     local ok,floor=self:effect(s,'LANDING_TRACE_ERROR',self.floor,self,e,s.ground,s);s.ground=ok and floor or s.ground
    elseif cmd.phase=='duel'then _G.MC_OUT_K('K2_SetActorLocation',a,s.ground,false,{},true);s.teleported40=true
    elseif cmd.phase=='ascent'then
     s.ascentFrom=vec(a:K2_GetActorLocation());s.ground=vec(s.ascentFrom)
     s.sky={X=s.ascentFrom.X,Y=s.ascentFrom.Y,Z=s.ascentFrom.Z+(cfg.skyHeight or 1000)}
     s.flight40=nil;s.dash40=nil
    elseif cmd.phase=='dark'then Chat72:push('joined',now)
    elseif cmd.phase=='rage'then
     
     local max=cp:GetMaxHP().Value;cp:SetHP({Value=math.floor(max*s.timeline.rageAt)});s.capHp=nil
     _G.MC_OUT_K('K2_SetActorLocation',a,s.ground,false,{},true);s.teleported40=true
     ctx.log(string.format('MC72_RAGE_POOL hp=%d max=%d',cp:GetHP().Value,max))
    end
   elseif cmd.kind=='enter'then
    self:event('ACTION',{action=cmd.action})
    local entered=cmd.action
    if entered=='camera_glance' then
     local ok=self:effect(s,'GLANCE_CAMERA_ERROR',self.startGlance,self,s,e)
     if not ok then self:endGlance(s)end
    elseif entered=='reverse_sphere' then
     local ok=self:effect(s,'SPHERE_BEGIN_ERROR',Capture.begin,Capture,s,e,now)
     if not ok then Capture:finish(s);s.sphereFault=true;s.timeline.duration=0 end
    elseif entered=='error87' then
     self:effect(s,'THROW_STAGE_ERROR',Anomaly.stageThrow,Anomaly,s,e,e.player,self)
    elseif entered=='rush_mark' or entered=='rift_open' then
     s.mark87=nil;self:effect(s,'ANOMALY_MARK_ERROR',Anomaly.mark,Anomaly,s,e,target,self,entered=='rush_mark')
    elseif entered=='rush_real' or entered=='rift_cut' then
     Anomaly:hide(s);self:effect(s,'ANOMALY_CROSS_ERROR',Anomaly.cross,Anomaly,s,e,target,self)
    elseif entered=='copy_take' then
     local item=s.selected87
     s.copy87=item and {kind=item.kind,id=item.id,slot=item.slot,at=now}
    elseif entered=='copy_loose' and s.copy87 then
     local mobs=UE.mobs66
     if mobs and mobs.arrowsVA and mobs.poolReady then self:effect(s,'ARROW_ERROR',function()return mobs.arrowsVA:fire(e,s,target,vec(s.weapon:K2_GetComponentLocation()))end);s.shotAt47=now end
    elseif entered=='special_rest' then Anomaly:hide(s);s.mark87=nil;s.copy87=nil end
    if cmd.action=='great_windup' then
     local ok,ready=self:effect(s,'GREATSWORD_ASSET_ERROR',function()
      s.raidBlade=asset(blade101)
      return V(s.raidBlade) and V(asset(sword101):GetMaterial(0))
     end)
     if ok and ready then
      s.great86=Greatsword.lock(vec(p),vec(q),s.timeline.slashPlane86,s.yaw)
      if s.great86.plane=='vertical' then
       local probe=self:motionProbe(e,s,target)
       if probe then
        local from=vec(p);local top={X=p.X,Y=p.Y,Z=p.Z+420}
        local height=420*probe.sweep(from,top);top.Z=p.Z+height
        s.great86.jumpHeight=probe.inBounds(top) and height or 0
       end
      end
      self:event('GREATSWORD_WINDUP',{action=s.great86.plane})
     else s.greatswordUnavailable=true end
    elseif not cmd.action:find('^great_') then hideSlashTrail(s);s.great86=nil end
    if cmd.action=='blink_mark'then
     s.markSeconds40=s.timeline.duration;s.blinkFailed45=nil
     if not self:prepareBlink47(s,e,target,now)then Rules.cancelBlink47(s.timeline,now,decision);self:event('PEARL_NO_SAFE_MARK')end
    end
    if cmd.action=='charge'then s.dash40=nil end
    if cmd.action=='tnt_rise'and not self:tnt48(s,'begin',e,target,now)then Rules.cancelTnt48(s.timeline,now,decision);self:event('TNT_NO_SAFE_RISE')end
    if cmd.action=='tnt_drop'and not self:tnt48(s,'drop',e,target,now)then
     if s.tnt48 then self:tnt48(s,'cancelDrop');Rules.recoverTnt48(s.timeline,now)else Rules.cancelTnt48(s.timeline,now,decision)end
     self:event('TNT_DROP_CANCELLED')
    end
   elseif cmd.kind=='blink'then
    local ok,moved=self:effect(s,'BLINK_TRACE_ERROR',self.blink40,self,s,e,target,true);s.blinkFailed45=not ok or moved~=true
    if s.blinkFailed45 then self:visual47(s,'cancel',e);Rules.cancelBlink47(s.timeline,now,decision)end
   elseif cmd.kind=='slash'then
    self:effect(s,'MELEE_ERROR',self.melee,self,s,target)
    if cmd.index==3 then self:visual47(s,'burst',e,'crit',vec(target:K2_GetActorLocation()))end
   elseif cmd.kind=='arrow'then local mobs=UE.mobs66
    if mobs and mobs.arrowsVA and mobs.poolReady then local ok,fired=self:effect(s,'ARROW_ERROR',function()local from=s.weapon:K2_GetComponentLocation();return mobs.arrowsVA:fire(e,s,target,vec(from))end);if ok and fired then s.shotAt47=now end
    elseif not s.arrowPoolWarned then s.arrowPoolWarned=true;self:event('ARROW_POOL_UNAVAILABLE')end
   end
  end
  
  if phase=='dark'and not s.pause72Attempt then
   s.pause72Attempt=true;local ok,started=self:effect(s,'PAUSE_ERROR',Pause72.start,Pause72,e,s,now,target)
   if ok and started then return true end
  end
  phase,action=s.timeline.phase,s.timeline.action;s.mode=action
  if phase=='guardians'then
   ai:StopMovement();move:StopMovementImmediately();local pos={X=s.sky.X,Y=s.sky.Y,Z=s.sky.Z+14*math.sin((now-s.timeline.phaseAt)*2.2)};_G.MC_OUT_K('K2_SetActorLocation',a,pos,false,{},true)
  elseif phase=='descent'or phase=='return'then
   local t=math.min(1,(now-s.timeline.phaseAt)/s.timeline.descentSeconds);t=t*t*(3-2*t)
   _G.MC_OUT_K('K2_SetActorLocation',a,{X=s.ground.X,Y=s.ground.Y,Z=s.sky.Z+(s.ground.Z-s.sky.Z)*t},false,{},true)
  elseif phase=='ascent'or phase=='dark'then
   
   ai:StopMovement();move:StopMovementImmediately();local from=s.ascentFrom or s.ground
   local t=phase=='dark'and 1 or math.min(1,(now-s.timeline.phaseAt)/s.timeline.ascentSeconds);t=t*t*(3-2*t)
   local x,y=from.X,from.Y;local z=from.Z+(s.sky.Z-from.Z)*t
   if phase=='dark'then z=z+14*math.sin((now-s.timeline.phaseAt)*2.2)end
   _G.MC_OUT_K('K2_SetActorLocation',a,{X=x,Y=y,Z=z},false,{},true)
  elseif action:find('tnt_',1,true)then
   if not self:tnt48(s,'tick',e,target,now,dt)then Rules.cancelTnt48(s.timeline,now,decision);action=s.timeline.action;self:event('TNT_MOTION_CANCELLED')end
  else
   if s.tnt48 then self:tnt48(s,'clear')end
   self:move40(s,e,target,dt)
  end
  p=a:K2_GetActorLocation()
  local aim=q
  if action=='reverse_sphere' and s.capture98 and V(s.capture98.target) then aim=s.capture98.target:K2_GetActorLocation()end
  local desired=math.deg(math.atan(aim.Y-p.Y,aim.X-p.X));local turn=(phase=='guardians'and 35 or 360)*dt
  if s.great86 then
   local strike=s.great86
   local spin,lift=Greatsword.root(strike.plane,action,(now-s.timeline.actionAt)/s.timeline.duration)
   s.yaw=M.wrap(math.deg(strike.yaw)+spin)
   if (strike.jumpHeight or 0)>0 then
    local z=strike.baseZ+lift*strike.jumpHeight
    if math.abs(z-p.Z)>.1 then
     _G.MC_OUT_K('K2_SetActorLocation',a,{X=p.X,Y=p.Y,Z=z},true,{},false)
     p=a:K2_GetActorLocation()
    end
   end
  else s.yaw=M.wrap(s.yaw+math.max(-turn,math.min(turn,M.wrap(desired-s.yaw))))end
  a:K2_SetActorRotation({Pitch=0,Yaw=s.yaw,Roll=0},true)
  local pitch=-math.deg(math.atan(q.Z-p.Z,math.max(1,distance)));pitch=math.max(-35,math.min(35,pitch))
  local speed=0
  if not protect and not s.teleported40 and s.motionPosition40 and dt>0 then speed=Pursuit.len(Pursuit.sub(vec(p),s.motionPosition40))/dt end
  s.motionPosition40=vec(p);s.teleported40=nil
  local behavior=Rules.behavior(s.timeline,now,speed);behavior.rage=phase=='rage';behavior.airborne=(phase=='rage'and decision.selfAir==true)or s.tnt48~=nil
  local lean=action=='charge'and speed>900 and{body={x=behavior.airborne and.2 or.35}}or nil
  local preCock=(action=='charge'or action=='approach')and((q.X-p.X)^2+(q.Y-p.Y)^2)<450^2 and not behavior.airborne
  if preCock then s.preCockAt47=s.preCockAt47 or now else s.preCockAt47=nil end
  local motion=s.motion40 and s.motion40.status
  if action=='charge'and motion=='arrived'and s.lastMotion47~='arrived'then s.finishAt47=now;local foot=vec(p);foot.Z=foot.Z-a.CapsuleComponent:GetScaledCapsuleHalfHeight()+4;self:visual47(s,'burst',e,'raid_skid',foot)end
  s.lastMotion47=motion
  if s.state.lastBlockAt and s.blockFxAt47~=s.state.lastBlockAt then s.blockFxAt47=s.state.lastBlockAt;if V(s.shield)then self:visual47(s,'burst',e,'raid_block',s.shield:K2_GetComponentLocation())end end
  local frac=math.min(1,math.max(0,(now-s.timeline.actionAt)/math.max(.01,s.timeline.duration or 1)))
  if Anomaly.special(action) then
   lean=Anomaly.pose(action,frac,s.timeline.screenKind)
   if s.mark87 then self:effect(s,'ANOMALY_DRAW_ERROR',Anomaly.draw,Anomaly,s,action,frac)end
   local crossed=s.mark87 and s.mark87.crossed and (action=='rift_cut' or action=='rush_real')
   local copied=s.copy87 and (action=='copy_cut' or action=='copy_bash')
   local attack=crossed and s.mark87 or copied and s.copy87
   if attack and not attack.spent and frac>=.30 then
    attack.spent=true
    local probe=self:motionProbe(e,s,target)
    if probe and distance<=300 and math.abs(q.Z-p.Z)<210 and probe.lineOfSight(vec(p),vec(q)) then
     local id=copied and s.copy87.kind=='sword' and s.copy87.id or 'MC_DiamondSword'
     if id=='MC_CreativeSword' then id='MC_NetheriteSword' end
     self:effect(s,'ANOMALY_MELEE_ERROR',swordDamage,s,target,vec(q),id,.9)
    end
   end
  end
  local strike=s.great86
  local sweep,size,weight
  if strike then
   sweep,size,weight=Greatsword.frame(action,(now-s.timeline.actionAt)/s.timeline.duration)
   lean=Greatsword.arms(strike.plane,sweep,weight)
  end
  local wanted=strike and 'MC_NetheriteSword' or (action=='draw'or action=='volley')and'MC_Bow'or'MC_DiamondSword'
  if s.copy87 and action~='copy_take' then
   if s.copy87.kind=='sword' or s.copy87.kind=='bow' then wanted=s.copy87.id end
  end
  s.weaponId47=s.weaponId47 or'MC_DiamondSword'
  if s.wantedId47~=wanted then if s.weaponId47~=wanted then s.swapAt47=now end;s.wantedId47=wanted end
  if strike or s.weaponId47=='MC_NetheriteSword' or not s.swapAt47 or now-s.swapAt47>=.06 then s.weaponId47=wanted end
  local function age(t)return t and math.max(0,now-t)or 100 end
  local headYaw,headPitch=math.rad(M.wrap(desired-s.yaw)),math.rad(pitch)
  if action=='reverse_sphere' then lean=Capture.pose(now-s.timeline.actionAt)
  elseif action=='camera_glance' and V(e.controller.PlayerCameraManager) then
   local head=s.mesh:GetSocketLocation(s.pose.fn.head)
   local lens=e.controller.PlayerCameraManager:GetCameraLocation()
   lean={head=Pose.cameraGlance(head,lens,math.rad(s.yaw),headYaw,headPitch,now-s.timeline.actionAt)}
  end
  s.pose:tick(Pose.fromRules(s.timeline,behavior,now,{dt=dt,time=now-s.timeline.phaseAt,yaw=headYaw,pitch=headPitch,overrides=lean,
   glitch48=s.timeline.blinkMode48=='unstable',preCock=preCock,preCockAge=age(s.preCockAt47),finishAge=age(s.finishAt47),hurtAge=age(s.hurtAt47),blockAge=age(s.state.lastBlockAt),arrivalAge=age(s.arrivalAt47),shotAge=age(s.shotAt47),swapAge=age(s.swapAt47)}))
  s.state.position=vec(p);s.state.yaw=s.yaw;shieldRules.step(s.state,{uid=s.state.uid,held=(action=='guard' or action=='copy_guard'),ready=not protect and V(s.shield),durability=s.state.durability},now)
  local id=s.weaponId47;local bow=id=='MC_Bow'
  local stage=bow and math.min(2,math.floor(math.min(.999,(now-s.timeline.actionAt)/math.max(.01,s.timeline.duration or 1))*3))or-1
  if action=='volley' or action=='copy_loose' then stage=age(s.shotAt47)<.07 and 0 or 2 end
  local token=id..':'..stage..(strike and ':raid' or '')
  if s.display~=token then local mesh=bow and s.bowStages[stage]or asset(held[id].mesh);if not V(mesh)then mesh=asset(held[id].mesh)end
   local ok,mat=pcall(function()return mesh:GetMaterial(0)end)
   if not ok or not V(mat)then
    local found,fallback=pcall(asset,held[id].mesh)
    if found then mesh=fallback;ok,mat=pcall(function()return mesh:GetMaterial(0)end)end
   end
   if ok and V(mat)then s.weapon:SetStaticMesh(strike and s.raidBlade or mesh);s.weapon:SetMaterial(0,mat)else self:event('WEAPON_MESH_UNAVAILABLE',{id=id,stage=stage})end
   s.display=token
  end
  local d=display[id].third_right;local inverse=M.inv(M.mul(s.pose.down.r,s.pose.rest.hand_r.Rotation))
  if strike then
   local hand=vec(s.mesh:GetSocketLocation(UE.FindOrAddFName('hand_r')))
   _G.MC_OUT_K('K2_SetWorldTransform',s.weapon,Greatsword.transform(M,strike,hand,sweep,size),false,{},true)
   if action~='great_windup' and not s.trailDisabled86 then
    local fade=action=='great_sweep' and 1 or math.max(0,1-(now-s.timeline.actionAt)/.12)
    local ok=self:effect(s,'GREATSWORD_TRAIL_ERROR',drawSlashTrail,s,hand,sweep,fade)
    if not ok then s.trailVisible86=true;hideSlashTrail(s);s.trailDisabled86=true end
   end
   if action~='great_windup' then self:effect(s,'GREATSWORD_ERROR',self.greatswordContact,self,s,e,target,hand,sweep)end
   strike.lastHand=hand
  else
   _G.MC_OUT_K('K2_SetRelativeTransform',s.weapon,{Rotation=M.mul(inverse,d.Rotation),Translation=M.rotate(inverse,d.Translation),Scale3D=d.Scale3D},false,{},true)
  end
  if V(s.shield)then
   local left=M.inv(M.mul(s.pose.down.l,s.pose.rest.hand_l.Rotation));_G.MC_OUT_K('K2_SetRelativeTransform',s.shield,tf(M.rotate(left,{X=0,Y=5,Z=-8}),left),false,{},true)
   s.shield:SetVisibility(action~='error87' and not strike and not protect and not bow and action~='blink_mark'and action~='blink'and not s.tnt48 and s.state.durability>0,false)
  end
  s.weapon:SetVisibility(action~='reverse_sphere' and action~='error87' and not protect and not s.tnt48 and not (s.copy87 and s.copy87.kind=='shield'),false)
  if action=='reverse_sphere' then
   local ok,done=self:effect(s,'SPHERE_UPDATE_ERROR',Capture.tick,Capture,s,e,now)
   if not ok or done then Capture:finish(s);s.timeline.duration=0;if not ok then s.sphereFault=true end end
  elseif s.capture98 then Capture:finish(s)end
  self:visual47(s,'tick',e,now)
  a:SetActorHiddenInGame(false)
  if a.Mesh:IsVisible()then a.Mesh:SetVisibility(false,true)end
  s.mesh:SetHiddenInGame(false,false)
  local ownsPortrait=action=='error87' and s.timeline.actionAt==s.portraitActionAt and now<(s.portraitUntil or 0)
  if s.mesh:IsVisible()~=(not ownsPortrait)then s.mesh:SetVisibility(not ownsPortrait,false)end
  local generator=a.WeaponGenerator;local w=V(generator)and generator.WeaponActorBP;if V(w)then w:SetActorHiddenInGame(true)end
  return true
 end

 local TRACKS={guardians='/Game/MinecraftBlocks/S_MC72_raid_rip.S_MC72_raid_rip',boss='/Game/MinecraftBlocks/S_MC72_raid_identity.S_MC72_raid_identity'}

 local musicGain103={guardians=10^(-9.9/20),boss=10^(-12.4/20)}
 local function slider103(v)
  return math.max(0,math.min(1,tonumber(v) or 1))
 end
 local function nativeGain103(m)
  if not V(m.settings)then
   for _,o in ipairs(FindAllOf('GameUserSettings')or{})do
    if V(o)and not o:GetFullName():find('Default__',1,true)then m.settings=o;break end
   end
  end
  if V(m.settings)then
   local audio=m.settings.AudioSettings
   local master,bgm=tonumber(audio.Master),tonumber(audio.BGM)
   if master and bgm then return slider103(master)*slider103(bgm)end
  end
 end
 function R:music(e,want)
  local m=self.music72 or{};self.music72=m
  if m.track~=want then
   if V(m.comp)then pcall(function()m.comp:FadeOut(1.5,0,0)end)end;m.comp=nil;m.track=want
   m.poll=nil;m.retry=nil;m.gain=nil
   pcall(function()for _,o in ipairs(FindAllOf('PalAudioWorldSubsystem')or{})do if V(o)and not o:GetFullName():find('Default__',1,true)then o:SetDsiableBattleBGM(want~=nil)end end end)
   ctx.log('MC72_MUSIC track='..tostring(want))
  end
  if not want or m.missing==want or not(e and V(e.world))then return end
  local now=os.clock()
  if m.poll and now<m.poll then return end
  m.poll=now+.25
  if not m.retry or now>=m.retry then
   local ok,value=pcall(nativeGain103,m)
   if ok and value~=nil then m.native=value;m.retry=nil
   else
    
    m.settings=nil;m.retry=now+5
    if not m.warned then m.warned=true;ctx.log('MC103_MUSIC native sliders unavailable')end
   end
  end
  local gain=musicGain103[want]*slider103((ctx.config or{}).mc_sound_volume)*(m.native or 1)
  if V(m.comp) and m.comp:IsPlaying()then
   if m.gain~=gain then
    m.comp:SetVolumeMultiplier(gain)
    m.gain=gain
   end
   return
  end
  if gain<=0 then return end
  local ok,snd=pcall(asset,TRACKS[want])
  if not ok or not V(snd)then m.missing=want;ctx.log('MC72_MUSIC_MISSING track='..want);return end
  m.comp=UE.Object('/Script/Engine.Default__GameplayStatics'):SpawnSound2D(e.world,snd,gain,1,0,nil,false,true)
  m.gain=gain
  m.loops=(m.loops or 0)+1;ctx.log('MC72_MUSIC_PLAY track='..want..' n='..m.loops)
 end

 function R:hpGuard(s,cp,phase,protect)
  local cap=(ctx.config or{}).raid_hit_cap;local max=cp:GetMaxHP().Value;local hp=cp:GetHP().Value
  if s.immortalOriginal72==nil then s.immortalOriginal72=cp.IsImmortality==true end
  if cap and not protect then
   local step=cap*max
   if s.capHp and hp<s.capHp-step then
    local keep=math.max(1000,math.floor(s.capHp-step));cp:SetHP({Value=keep})
    ctx.log(string.format('MC38_HIT_CAP before=%d raw=%d kept=%d',s.capHp,hp,keep));hp=keep
   end
   s.capHp=hp
  else s.capHp=nil end
  local immortal=s.immortalOriginal72 or protect or phase~='rage'or(cap~=nil and hp>cap*max)
  if immortal~=(s.capImmortal or false)then cp.IsImmortality=immortal;s.capImmortal=immortal or nil end
  return hp,max
 end
 
 function R:dark(e,level)

  if level<=0 and self.darkHold72 then
   local E=UE.ending71
   if os.clock()<self.darkHold72 and not(E and(E.held or E.state~='idle'))then return end
   self.darkHold72=nil;ctx.log('MC72_DARK_HOLD released ending='..tostring(E and(E.held~=nil or E.state~='idle')))
  end
  if level<=0 then return Dark72:update(nil,nil,0,os.clock())end
  local s;for _,row in pairs(self.actors)do s=row;break end
  if not e or not s then Dark72:clear();return false end
  return Dark72:update(e,s,level,os.clock())
 end
 function R:hitClone(e,now)
  for _,s in pairs(self.actors)do if s.phantom72 then
   local p=s.phantom72;local ok,hit=pcall(p.controller.hit,p.controller,p.state,e.player)
   if not ok then self:clearPhantoms72(s,false);s.phantomDisabled72=true;self:event('PHANTOM_HIT_ERROR',{error=tostring(hit)})
   elseif hit then return true end
  end end
  for _,s in pairs(self.actors)do if s.clones72 then
   local ok,hit=pcall(Clones72.hit,Clones72,s,e,now)
   if not ok then pcall(Clones72.clear,Clones72,s,e,false);self:event('CLONES_HIT_ERROR',{error=tostring(hit)})
   elseif hit then return true end
  end end;return false
 end
 function R:releaseProtection(s)
  local a=s.actor;if not V(a)then return end
  local cp=a.CharacterParameterComponent;local capsule=a.CapsuleComponent;local movement=a.CharacterMovement
  if V(cp)then cp:SetMuteki(UE.FindOrAddFName('PalCraftRaid38Sky'),false);if s.immortalOriginal72~=nil then cp.IsImmortality=s.immortalOriginal72;s.capImmortal=nil end end
  if V(capsule)then capsule:SetCollisionEnabled(s.saved.collision)end
  if V(movement)then movement.GravityScale=s.saved.gravity;movement:SetMovementMode(1,0)end
  s.flight40=nil;s.dash40=nil
  _G.MC_OUT_K('K2_SetActorLocation',a,s.ground,false,{},true);s.invulnerable=false
 end
 function R:retire(address,aborted)
  local s=self.actors[address]or(self.failed and self.failed[address]);if not s then return end
  self:endGlance(s)
  Capture:finish(s)
  if V(s.sphereMesh)then s.sphereMesh:K2_DestroyComponent(s.actor);s.sphereMesh=nil end
  hideSlashTrail(s);Anomaly:retire(s);AnomalyHUD:clear()
  if s.timeline and s.timeline.intro87 then self.darkHold72=nil end

  local cp=V(s.actor)and s.actor.CharacterParameterComponent
  if not (s.timeline and s.timeline.intro87) and not self.darkHold72 and((UE.ending71 and UE.ending71.pending)or(V(cp)and cp:IsDead()))then self.darkHold72=os.clock()+90 end
   Pause72:finish('raid_end');self:clearPhantoms72(s,false);pcall(Clones72.clear,Clones72,s,nil,false);pcall(Gauge72.clear,Gauge72);self:tnt48(s,'clear');self:visual47(s,'clear');self:music(nil,nil);self:dark(nil,0);Chat72:clear();Hotbar72:clear()
  if V(s.actor)then local a=s.actor;local cp=a.CharacterParameterComponent
   if V(cp)then cp:SetMuteki(UE.FindOrAddFName('PalCraftRaid38Sky'),false);if s.immortalOriginal72~=nil then cp.IsImmortality=s.immortalOriginal72;s.capImmortal=nil end end
   local movement,capsule,mesh=a.CharacterMovement,a.CapsuleComponent,a.Mesh
   if V(movement)then
    movement.MaxWalkSpeed=s.saved.walk;movement.GravityScale=s.saved.gravity;movement:SetMovementMode(s.saved.mode,0)
    movement.bOrientRotationToMovement=s.saved.orient;movement.bUseControllerDesiredRotation=s.saved.desired
   end
   a.bUseControllerRotationYaw=s.saved.controlYaw
   if V(capsule)then capsule:SetCollisionEnabled(s.saved.collision)end
   if V(mesh)then mesh.VisibilityBasedAnimTickOption=s.saved.tick;mesh.bPauseAnims=s.saved.pauseAnim end
   local ai=a:GetController();if V(ai)then ai:SetActorTickEnabled(s.saved.controllerTick)end
   
   if V(s.actions)then s.actions:SetComponentTickEnabled(true)end
   if aborted and V(cp)and not cp:IsDead()then if V(mesh)then mesh:SetVisibility(s.saved.visible,true)end;if V(s.brain)then s.brain:RestartLogic()end end
  end
  for _,c in ipairs({s.mesh,s.weapon,s.shield})do if V(c)then c:SetVisibility(false,false)end end
  self.actors[address]=nil;if self.failed then self.failed[address]=nil end;UE.shield31.actors[address]=nil
 end
 function R:ui(e,ns,U,unit,enabled)
  Chat72:ui(e,ns,U,unit,enabled,os.clock())
  local s;for _,row in pairs(self.actors)do s=row;break end
  local cp=s and V(s.actor)and s.actor.CharacterParameterComponent
  local show=s and enabled and e.status=='alive'and V(cp)and not cp:IsDead()
  AnomalyHUD:bind(s,e,ns,U,unit,show,os.clock())
  if not show and (not ns.Raid38Name or ns.hiddenRaid101)then return end
  for _,pair in ipairs({{'Raid38Back','Image'},{'Raid38Fill','Image'},{'Raid38Name','TextBlock'},{'Raid72Hp','TextBlock'}})do
   local n=U:makeNode(ns,pair[1],pair[2]);n:SetRenderOpacity(show and 1 or 0);n.Slot:SetZOrder(94)
  end
  ns.hiddenRaid101=not show
  if not show then return end
  local hp=cp:GetHP().Value;local max=cp:GetMaxHP().Value
  
  local _,_,dpi,size=U:metrics(e);local y=-size.Y/(unit*dpi)*.40
  U:brush(ns.Raid38Back,'T_MC_UI20_boss_background');U:position(ns.Raid38Back,-91,y,182,5,unit)
  local phase=s.timeline.phase;local ratio=math.max(0,math.min(1,hp/math.max(1,max)));local shown=math.ceil(hp/1000)
  if phase=='guardians'then
   
   local sum,total=0,0
   for _,row in pairs(self.companions)do
    local gcp=V(row.actor)and row.actor:GetFullName()==row.name and row.actor.CharacterParameterComponent
    if V(gcp)then row.max72=gcp:GetMaxHP().Value;if not row.observedDead and not gcp:IsDead()then sum=sum+gcp:GetHP().Value end end
    total=total+(row.max72 or 0)
   end
   ratio=total>0 and math.max(0,math.min(1,sum/total))or 1;shown=math.ceil(sum/1000)
  end
  
  if phase=='dark'or phase=='return'or phase=='rage'then
   local now=os.clock();self.noise72=self.noise72 or{at=0}
   if now>=self.noise72.at then self.noise72.at=now+.07;self.noise72.ratio=math.random();self.noise72.value=math.random(10000,99999)end
   ratio,shown=self.noise72.ratio,self.noise72.value
  end

  local w=s.witness101
  if w and s.timeline.anomaly86 and s.timeline.action~='error87' then
   local age=os.clock()-w.at
   if age>=.52 and age<2.38 then
    local ko=U.language57 and U.language57.lang=='ko'
    if w.caught then shown=ko and '이번엔 네 차례야.' or 'YOUR TURN.'
    elseif w.band==5 then shown=ko and '아직도 네 게임 같아?' or 'STILL YOUR GAME?'
    elseif w.slot and w.cycle%3==2 then shown=(ko and '네가 고른 칸  ' or 'YOU CHOSE SLOT  ')..w.slot
    elseif w.cycle%3==0 then shown=ko and '화면 너머의 너.' or 'YOU. BEHIND THE SCREEN.'
    else shown=ko and '보고 있어.' or 'I SEE YOU.' end
   end
  end
  U:brush(ns.Raid38Fill,'T_MC_UI20_boss_progress');U:position(ns.Raid38Fill,-91,y,182*ratio,5,unit)
  U:position(ns.Raid72Hp,-91,y+6,182,11,unit);U:textStyle(ns.Raid72Hp,unit,false);ns.Raid72Hp:SetJustification(1);U:putText(ns.Raid72Hp,tostring(shown))
local color=(phase=='rage'or phase=='return'or phase=='dark')and{R=1,G=.25,B=.35,A=1}or phase=='duel'and{R=.8,G=.8,B=.95,A=1}or{R=.5,G=.5,B=.55,A=1}
  ns.Raid38Fill:SetColorAndOpacity(color);U:position(ns.Raid38Name,-160,y-12,320,11,unit);U:textStyle(ns.Raid38Name,unit,false);ns.Raid38Name:SetJustification(1)
  local ko=U.language57 and U.language57.lang=='ko';local n=Rules.guardians(s.timeline)
  local text=phase=='guardians'and(ko and'1단계: 수호자 'or'Phase 1: Guardians ')..n..'/3'
   or phase=='descent'and(ko and'강림'or'Descending')or phase=='ascent'and(ko and'승천'or'Ascending')or phase=='dark'and(ko and'어둠'or'Darkness')
   or s.timeline.anomaly86 and(ko and'4단계: 이상 현상'or'Phase 4: Anomaly')
   or(phase=='rage'or phase=='return')and(ko and'3단계: 폭주'or'Phase 3: Rage')or(ko and'2단계'or'Phase 2')
  if (ctx.config or{}).raid_hit_cap then text=text..(ko and' [테스트]'or' [Test]')end
  if (s.captureMarks or 0)>0 then text=text..(ko and ' · 포획 ' or ' · Capture ')..s.captureMarks..'/6' end
  U:putText(ns.Raid38Name,'??? — '..text)
 end
 T.frame('raid38',function()
  if ctx.quiesced()or ctx.busy()then return end;local e=ctx.environment()
  if not e or e.status~='alive'then
   Pause72:finish('player_death_or_unavailable')
   for _,s in pairs(R.actors)do
    R:endGlance(s)
    if s.capture98 then Capture:finish(s)end
    hideSlashTrail(s);Anomaly:clear(s);AnomalyHUD:clear()
    if s.great86 then s.great86=nil;if V(s.weapon)then s.weapon:SetVisibility(false,false)end end
    R:clearPhantoms72(s,false);pcall(Clones72.clear,Clones72,s,e,false)
   end
    Chat72:clear();Hotbar72:clear();pcall(Gauge72.clear,Gauge72);pcall(R.music,R,nil,nil);pcall(R.dark,R,nil,0)
   return
  end
  if Capture.pending then pcall(Capture.recover,Capture,e)end
  if Pause72.pendingTime~=nil then pcall(Pause72.recover,Pause72,e)end
  if R.darkHold72 then pcall(R.dark,R,e,0)end 
  if Dark72.pendingRestore~=nil then
   local ok,err=pcall(Dark72.recover,Dark72,e);if not ok and not R.darkRecoverWarned then R.darkRecoverWarned=true;ctx.log('MC72_DARK_RECOVER_ERROR '..tostring(err):sub(1,120))end
  end
  local now=os.clock()
  if not R.discoveryStarted52 then R.discoveryStarted52=true;R.armedUntil52=now+10;R.scanAt=0 end
  local ui=UE.nativeUI43 and UE.nativeUI43.stateCache43
  local altar=ui and ui.altar52
  if altar then
   if not R.altarChain52 then R.scanAt=0;R.componentRefreshAt=nil;ctx.log('MC52_RAID_DISCOVERY_ARMED source=native-altar')end
   R.altarChain52=true;R.altarAbsent52=nil
  end
  if R.altarChain52 then
   if altar or(ui and ui.foreign)then R.altarAbsent52=nil;R.armedUntil52=math.max(R.armedUntil52 or 0,now+360)
   else R.altarAbsent52=R.altarAbsent52 or now;if now-R.altarAbsent52>.35 then R.altarChain52=nil;R.altarAbsent52=nil end end
  end
  if now>=R.scanAt then
   R:scan(e)
   local interval=R.active and.25 or(now<(R.armedUntil52 or 0)and.25 or 2)
   R.scanAt=now+interval
  end
  for address,s in pairs(R.actors)do
   local ok,alive=pcall(R.tick,R,s,e,now)
   if ok then
    s.errors=0
    if not alive then R:retire(address,false)
    elseif s.hudFailedAt87==nil or s.hudFailedAt87~=s.timeline.actionAt then
     local drawn,err=pcall(AnomalyHUD.frame,AnomalyHUD,s,e,now)
     if not drawn then
      s.hudFailedAt87=s.timeline.actionAt
      pcall(AnomalyHUD.clear,AnomalyHUD)
      if not s.hudWarn87 then s.hudWarn87=true;ctx.log('MC87_HUD_ERROR '..tostring(err))end
     end
    end
   else s.errors=(s.errors or 0)+1;if s.errors==1 then ctx.log('MC38_TICK_ERROR '..tostring(alive));R:event('TICK_ERROR',{error=tostring(alive)})end

     R:endGlance(s);Capture:finish(s);Pause72:finish('raid_tick_error');R:clearPhantoms72(s,false);pcall(Clones72.clear,Clones72,s,e,false);Chat72:clear();Hotbar72:clear();pcall(Gauge72.clear,Gauge72);pcall(R.music,R,nil,nil);pcall(R.dark,R,nil,0)
    local releaseOk,releaseError=pcall(R.releaseProtection,R,s)
    if not releaseOk then ctx.log('MC38_SAFETY_RELEASE_ERROR '..tostring(releaseError))end
    hideSlashTrail(s);Anomaly:clear(s);AnomalyHUD:clear();if s.great86 and V(s.weapon)then s.weapon:SetVisibility(false,false)end
    s.failed=true;R.actors[address]=nil;UE.shield31.actors[address]=nil;R.failed=R.failed or{};R.failed[address]=s
   end
  end
 end)
  T.onEpoch('raid38',function()
   R.componentList=nil;R.componentRefreshAt=nil;R.reconcileMembersAt=nil
   for _,s in pairs(R.actors)do Capture:forget(s)end
   AnomalyHUD:forget();Pause72:forget();Chat72:clear();Hotbar72:clear();Dark72:forget();Gauge72:forget();R.music72=nil;R.dark72=nil;R.darkHold72=nil;R.actors={};R.members={};R.companions={};R.attempted={};R.failed={};R.active=nil;R.activeIdentity52=nil;R.discoveryStarted52=nil;R.armedUntil52=nil;R.altarChain52=nil;R.altarAbsent52=nil;R.scanAt=0;assets={}
  end)
 return R
end
