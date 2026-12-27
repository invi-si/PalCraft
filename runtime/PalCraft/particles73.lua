-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local ignoredHitBufferJ={}
local function ignoredHitJ()
 
 for k in pairs(ignoredHitBufferJ)do ignoredHitBufferJ[k]=nil end
 return ignoredHitBufferJ
end

return function(ctx)
 local T=dofile(ctx.base..'/timers.lua');local P={pool={},active={},assets={},events={},serial=0}
 local function v(x,y,z)return{X=x,Y=y,Z=z}end
 local function tf(p,s)return{Rotation={X=0,Y=0,Z=0,W=1},Translation=p or v(0,0,0),Scale3D=v(s or 1,s or 1,s or 1)}end
 function P:mesh(index)
  local d=ctx.registry[index];local a=self.assets[index]
  if not a then
   a=ctx.UE.Object(d.mesh)
   if not ctx.valid(a)then local pkg,name=d.mesh:match('^(.*)%.([^%.]+)$');a=ctx.UE.GetAsset109(ctx.UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=ctx.UE.FindOrAddFName(pkg),AssetName=ctx.UE.FindOrAddFName(name)})end
   assert(ctx.valid(a),'Particle block mesh absent '..d.name);ctx.retain(a);self.assets[index]=a
  end;return a
 end
 function P:prepare(env)
  if self.epoch==ctx.epoch()and ctx.valid(self.actor)then return end
  self.epoch=ctx.epoch();self.pool={};self.active={};self.assets={}
  local g=ctx.UE.Object('/Script/Engine.Default__GameplayStatics');local tag=ctx.UE.FindOrAddFName('MC73Particles');local found={}
  _G.MC_OUT_K('GetAllActorsWithTag',g,env.player,tag,found)
  for _,a in ipairs(found)do local ok,o=pcall(function()return a:get()end);o=ok and o or a;if ctx.valid(o)and o:GetWorld():GetAddress()==env.world:GetAddress()then self.actor=o;break end end
  if not ctx.valid(self.actor)then
   local a=g:BeginDeferredActorSpawnFromClass(env.world,ctx.UE.Object('/Script/Engine.Actor'),tf(),1,nil);a=g:FinishSpawningActor(a,tf());assert(ctx.valid(a));self.actor=a;a.Tags={tag};a:SetActorEnableCollision(false)
   local root=a:AddComponentByClass(ctx.UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);root:SetMobility(2)
  end
  local old=self.actor:K2_GetComponentsByClass(ctx.UE.Object('/Script/Engine.StaticMeshComponent'))
  for _,a in ipairs(old)do local ok,o=pcall(function()return a:get()end);o=ok and o or a;self.pool[#self.pool+1]=o end
  for i=1,16 do
   local c=self.pool[i]or self.actor:AddComponentByClass(ctx.UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false)
   c:SetMobility(2);c:SetCollisionEnabled(0);c:SetGenerateOverlapEvents(false);c:SetCastShadow(false);c:SetVisibility(false,false);self.pool[i]=c
  end
 end
 local raidKinds={raid_glitch_mark={2,.21,'purple_wool',.05},raid_glitch_depart={2,.20,'purple_wool',.05},raid_glitch_arrive={3,.20,'purple_wool',.06},raid_tnt_mark={12,1.55,'red_wool',.28},raid_pearl_mark={3,.36,'purple_wool',.045},raid_pearl_depart={4,.30,'purple_wool',.065},raid_pearl_arrive={6,.30,'purple_wool',.085},raid_pearl_shatter={3,.25,'purple_wool',.04},raid_block={4,.25,'light_gray_wool',.035},raid_skid={3,.25,'stone',.035}}
 function P:clear(serial)
  for i,b in pairs(self.active)do if b.serial==serial then if ctx.valid(self.pool[i])then self.pool[i]:SetVisibility(false,false)end;self.active[i]=nil end end
 end
 function P:emit(env,kind,p,block,options)
  if not env or not ctx.ready()then return false end
  self:prepare(env)
  local spec=raidKinds[kind];local now=os.clock();local n=spec and spec[1]or kind=='explosion'and 16 or kind=='death'and 12 or kind=='break'and 8 or kind=='crit'and 8 or kind=='raid_pearl'and 6 or 4
  self.serial=self.serial+1;local free={}
  for i=1,16 do if not self.active[i]then free[#free+1]=i end end
  
  if kind=='island_air'then
   if #free<14 then return false end
   n=1
  end
  n=math.min(n,#free);if n==0 then return false end
  local duration=spec and spec[2]or kind=='raid_pearl'and .42 or kind=='explosion'and .40 or kind=='death'and .4 or .32
  if options and type(options.duration)=='number'then duration=math.max(.05,math.min(2,options.duration))end
  for k=1,n do
   local i=free[k];local index=block or ctx.types[spec and spec[3]or(kind=='pearl'or kind=='raid_pearl')and'purple_wool'or(kind=='crit'or kind=='hit')and'yellow_wool'or(kind=='explosion'and k%2==0)and'light_gray_wool'or'white_wool']
   index=index or ctx.types.stone;local source=self:mesh(index);local cube=ctx.registry[index].kind=='cube'and source or self:mesh(ctx.types.stone)
   local c=self.pool[i];c:SetStaticMesh(cube);c:SetMaterial(0,source:GetMaterial(0))
   local angle=k*2.3999632297287;local speed=kind=='explosion'and 160 or 75
   local size=spec and spec[4]or kind=='raid_pearl'and .13 or kind=='explosion'and(.17+k%3*.035)or kind=='death'and .12 or kind=='break'and .09 or .045
   local q=v(p.X+math.cos(angle)*8,p.Y+math.sin(angle)*8,p.Z+(k%3-1)*9)
   if kind=='raid_pearl_mark'or kind=='raid_glitch_mark'then q=v(p.X+math.cos(k*math.pi*2/(spec and spec[1]or 3))*18,p.Y+math.sin(k*math.pi*2/(spec and spec[1]or 3))*18,p.Z)end
   if kind=='raid_tnt_mark'then
    local radius=math.max(1,math.min(1000,options and options.radius or 950))
    if k<=10 then q=v(p.X+math.cos(k*math.pi/5)*radius,p.Y+math.sin(k*math.pi/5)*radius,p.Z-140)
    else q=v(p.X+(k==11 and-16 or 16),p.Y,p.Z-140);size=.35 end
   end
   local static=kind=='raid_pearl_mark'or kind=='raid_glitch_mark'or kind=='raid_tnt_mark'
   self.active[i]={at=now,duration=duration,p=q,v=static and v(0,0,0)or v(math.cos(angle)*speed,math.sin(angle)*speed,45+(k%4)*17),size=size,kind=kind,serial=self.serial,static=static}
   if kind=='island_air'then
    size=options.size;self.active[i].size=size;self.active[i].v=options.drift
   end
   _G.MC_OUT_K('K2_SetWorldTransform',c,tf(q,size),false,ignoredHitJ(),true);c:SetVisibility(true,false)
  end
  if kind=='island_air'then return true,self.serial end
  self.nextAt=now+.075;self.events[#self.events+1]={kind=kind,count=n,duration=duration,block=block,serial=self.serial};if #self.events>64 then table.remove(self.events,1)end
  ctx.log('MC73_PARTICLES kind='..kind..' count='..n..' seconds='..duration);return true,self.serial
 end
 function P:tick(now)
  if not next(self.active)then return end 
  if now<(self.nextAt or 0)then return end;self.nextAt=now+.075
  if not ctx.ready()then return end
  for i,b in pairs(self.active)do
   local age=now-b.at
   if age>=b.duration then self.pool[i]:SetVisibility(false,false);self.active[i]=nil
   else
    local life=age/b.duration;local gravity=b.kind=='break'and 240 or 0
    local p=v(b.p.X+b.v.X*age,b.p.Y+b.v.Y*age,b.p.Z+b.v.Z*age-gravity*age*age)
    local scale=b.static and b.size or b.size*(b.kind=='explosion'and(1+life*1.8)*(1-life*.5)or(1-life*.85))
    _G.MC_OUT_K('K2_SetWorldTransform',self.pool[i],tf(p,scale),false,ignoredHitJ(),true)
   end
  end
 end
 T.frame('particles73',function()P:tick(os.clock())end)
 T.onEpoch('particles73',function()P.actor=nil;P.pool={};P.active={};P.assets={};P.epoch=nil end)
 return P
end
