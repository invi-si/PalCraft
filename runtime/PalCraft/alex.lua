-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local A={};local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local support=dofile(ctx.base..'/placement109.lua')(UE,ctx.log)
 
 local function tf(p)return{Rotation={X=0,Y=0,Z=0,W=1},Translation=p or{X=0,Y=0,Z=0},Scale3D={X=1,Y=1,Z=1}}end
 local function asset(path)
  local a=UE.Object(path);if not valid(a)then local package,name=path:match('^(.*)%.([^%.]+)$');a=UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(package),AssetName=UE.FindOrAddFName(name)})end
  assert(valid(a),'Alex asset unavailable '..path);ctx.retain(a);return a
 end
 function A:preloadOB(env)
  if self.preloadEpochOB==ctx.epoch()then return true end
  local index=self.preloadIndexOB or 1
  local paths={'/Game/MinecraftTask70/SK_MC70AlexBody.SK_MC70AlexBody',ctx.registry[ctx.types.oak_planks].mesh,ctx.registry[ctx.types.oak_log].mesh,ctx.registry[ctx.types.red_wool].mesh}
  if paths[index]then asset(paths[index])
  elseif index==#paths+1 then local tex=UE.texRuntime:load('textures/entity/player/wide/alex.png',nil);if valid(tex)then ctx.retain(tex)end

  else self.preloadEpochOB=ctx.epoch();return true end
  self.preloadIndexOB=index+1;return false
 end
 function A:preloadStaticOC(retain)
  for _,path in ipairs({'/Game/MinecraftTask70/SK_MC70AlexBody.SK_MC70AlexBody',ctx.registry[ctx.types.oak_planks].mesh,ctx.registry[ctx.types.oak_log].mesh,ctx.registry[ctx.types.red_wool].mesh})do retain(asset(path))end
  local tex=UE.texRuntime:load('textures/entity/player/wide/alex.png',nil);if valid(tex)then retain(tex)end
 end
 function A:start(env)
  if not UE.worldScope65:valid(UE.worldScope65.id)then return end
  if self.epoch==ctx.epoch()and valid(self.actor) then return end
local site=ctx.island and ctx.island.all.plains
  if not site or not site.admitted or not site.footingReady or site.epoch~=ctx.epoch()then return end
  local origin=site.data.arrival
  local player=env.player
  if not valid(player)then return end
  local here=player:K2_GetActorLocation()
  if (here.X-origin.X)^2+(here.Y-origin.Y)^2>12000^2 then return end
  local function clear(p)
   local color={R=0,G=0,B=0,A=0}
   
   for _,q in ipairs({{0,0},{-135,-120},{135,-120},{0,-200}})do
    local x,y=p.X+q[1],p.Y+q[2]
    local hit={}
    local ok=_G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),player,
     {X=x,Y=y,Z=p.Z+340},{X=x,Y=y,Z=p.Z-40},0,false,{player},0,hit,true,color,color,0)
    local c=ok and hit.Component and hit.Component:Get()
    if not c or not valid(c)or not site:owns(c:GetOwner())or hit.ImpactNormal.Z<.85 or math.abs(hit.ImpactPoint.Z-p.Z)>8 then return end
    if q[2]==0 then p.surface=hit.ImpactPoint.Z end
   end
   return p.surface
  end
  local anchor,floor
  for i,offset in ipairs({{400,1200},{800,1200},{1100,1400}})do
   local x,y=origin.X+offset[1],origin.Y+offset[2]
   local z=site:height(x,y)
   if z then
    local p={X=x,Y=y,Z=z}
    floor=support:streamed('alex-plains-'..i,p,300,function()return clear(p)end)
    if floor then anchor=p;break end
   end
  end
  if not anchor then return end
  self.epoch=ctx.epoch();local tag=UE.FindOrAddFName('MC62Alex');local found={}
  local g=UE.Object('/Script/Engine.Default__GameplayStatics');if not valid(self.actor)then _G.MC_OUT_K('GetAllActorsWithTag',g,env.player,tag,found)end
  for _,v in ipairs(found)do local a=v:get();if valid(a)then local w=a:GetWorld();if valid(w)and w:GetAddress()==env.world:GetAddress()then assert(not self.actor,'Duplicate Alex');self.actor=a end end end
  if not valid(self.actor)then
   local p={X=anchor.X,Y=anchor.Y,Z=floor+2};local transform=tf(p)
   local a=g:BeginDeferredActorSpawnFromClass(env.world,UE.Object('/Script/Engine.Actor'),transform,1,nil);assert(valid(a));a=g:FinishSpawningActor(a,transform);assert(valid(a));self.actor=a;a.Tags={tag};a:SetActorHiddenInGame(true);a:SetActorEnableCollision(false)
   local root=a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);assert(valid(root));root:SetMobility(2)
   local definitions={{x=0,y=120,z=48,sx=2.8,sy=.65,sz=.95,item='oak_planks'},{x=-135,y=120,z=170,sx=.16,sy=.16,sz=2.45,item='oak_log'},{x=135,y=120,z=170,sx=.16,sy=.16,sz=2.45,item='oak_log'},{x=0,y=120,z=292,sx=3.4,sy=1.8,sz=.15,item='red_wool'}}
   for _,d in ipairs(definitions)do local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf({X=d.y,Y=-d.x,Z=d.z}),false);assert(valid(c));c:SetMobility(2);c:SetCollisionEnabled(0);local mesh=asset(ctx.registry[ctx.types[d.item]].mesh);assert(c:SetStaticMesh(mesh));c:SetMaterial(0,mesh:GetMaterial(0));c:SetRelativeScale3D({X=d.sy,Y=d.sx,Z=d.sz})end

  end
  assert(_G.MC_OUT_K('K2_SetActorLocation',self.actor,{X=anchor.X,Y=anchor.Y,Z=floor+2},false,{},true))
  self.asleep263=nil;self.actor:SetActorHiddenInGame(false);local p=self.actor:K2_GetActorLocation();self.p={X=p.X,Y=p.Y,Z=p.Z};self.facing=-90
  self.actor:K2_SetActorRotation({Pitch=0,Yaw=self.facing,Roll=0},true)
  ctx.log('MC309 Alex stall ready')
 end
 function A:distance(env)if self.asleep263 then return math.huge end;local p=env.player:K2_GetActorLocation();return math.sqrt((p.X-self.p.X)^2+(p.Y-self.p.Y)^2+(p.Z-self.p.Z-90)^2)end
 function A:tick()
  if not UE.worldScope65:valid(UE.worldScope65.id)then return false end
  local env=ctx.environment();if not env or not ctx.ready()then return false end
  self:start(env);if self.epoch~=ctx.epoch()or not valid(self.actor)then return false end
  local w=self.actor:GetWorld();if not valid(w)or w:GetAddress()~=env.world:GetAddress()then return false end
  local player=env.player:K2_GetActorLocation()
  local site=ctx.island.all.plains
  local hide=not site or not site.admitted or not site.footingReady or site.epoch~=self.epoch
   or (player.X-self.p.X)^2+(player.Y-self.p.Y)^2>=(self.asleep263 and 14500 or 15500)^2
  if hide~=(self.asleep263==true)then
   self.actor:SetActorHiddenInGame(hide);self.asleep263=hide
  end
  return false
 end
 T.loop(100,function()return A:tick()end,'alex-owned-actor')
 T.onEpoch('alex',function()support:reset();A.actor=nil;A.mesh=nil;A.p=nil;A.epoch=nil;A.interact=nil;A.look=nil;A.preloadIndexOB=nil;A.preloadEpochOB=nil end)
 return A
end
