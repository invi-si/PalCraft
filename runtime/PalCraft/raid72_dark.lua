-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,asset,tf)
 local UE,V=ctx.UE,ctx.valid;local D={value=173,rows={}}
 local function unwrap(x)local ok,r=pcall(function()return x:get()end);return ok and r or x end
 function D:forget()
  local d=self.state;if d and d.changed then self.pendingRestore=d.original end
  self.state=nil;self.rows={};self.failed=nil
 end
 function D:recover(e)
  if self.pendingRestore==nil then return end
  local k=UE.GetKismetSystemLibrary();local original=self.pendingRestore
  if k:GetConsoleVariableIntValue('r.CustomDepth')==3 then k:ExecuteConsoleCommand(e.world,'r.CustomDepth '..original,e.controller)end
  self.pendingRestore=nil;ctx.log('MC72_DARK cvar_recovered')
 end
 function D:clear()
  local d=self.state;self.state=nil
  if d and V(d.volume)then pcall(function()d.volume:K2_DestroyActor()end)end
  for _,r in pairs(self.rows)do pcall(function()
   local c=r.component
   if V(c)and c:GetFullName()==r.name and c.CustomDepthStencilValue==self.value then
    if c.bRenderCustomDepth then c:SetRenderCustomDepth(r.enabled)end
    c:SetCustomDepthStencilValue(r.stencil)
   end
  end)end
  self.rows={}
  if d and d.changed and V(d.world)then pcall(function()
   local k=UE.GetKismetSystemLibrary()
   if k:GetConsoleVariableIntValue('r.CustomDepth')==3 then k:ExecuteConsoleCommand(d.world,'r.CustomDepth '..d.original,d.controller)end
  end)end
  if d then ctx.log('MC72_DARK off')end
 end
 local function foreignStencil(self,c)
  if not V(c) or not c.bRenderCustomDepth or c.CustomDepthStencilValue~=self.value then return false end
  local r=self.rows[c:GetAddress()]
  return not r or r.name~=c:GetFullName()
 end
 function D:checkCollision(components,first,last)
  components=components or FindAllOf('PrimitiveComponent')or{}
  for i=first or 1,last or #components do
   local c=components[i];local ok,clash=pcall(foreignStencil,self,c)
   if ok and clash then ctx.log('MC72_DARK_COLLISION '..tostring(c:GetFullName()):sub(1,180));return false end
  end
  return true
 end
 function D:audit(d,now)
  if not d.auditList then
   if now<d.collisionAt then return end
   d.auditList=FindAllOf('PrimitiveComponent')or{};d.auditIndex=1;d.collisionAt=now+2
  end

  local list=d.auditList;local deadline=os.clock()+.0015
  repeat
   local last=math.min(#list,d.auditIndex+31)
   assert(self:checkCollision(list,d.auditIndex,last),'stencil collision')
   d.auditIndex=last+1
  until d.auditIndex>#list or os.clock()>=deadline
  if d.auditIndex>#list then d.auditList=nil end
 end
 function D:chooseStencil()
  local used={}
  for _,c in ipairs(FindAllOf('PrimitiveComponent')or{})do if V(c)then pcall(function()
   if c.bRenderCustomDepth then used[c.CustomDepthStencilValue]=true end
  end)end end
  for i=0,254 do local v=((172+i)%255)+1;if not used[v]then self.value=v;return v end end
  return nil
 end
 function D:mark(c,prepared)
  if not V(c)or (not prepared and not c:IsVisible())or c.bRenderInMainPass==false then return end
  local id=c:GetAddress();local name=c:GetFullName();local old=self.rows[id]
  if old and old.name==name then return end
  local row={component=c,name=name,enabled=c.bRenderCustomDepth,stencil=c.CustomDepthStencilValue};self.rows[id]=row
  c:SetCustomDepthStencilValue(self.value);c:SetRenderCustomDepth(true)
 end

 function D:unmarkActor(a)
  if not V(a)then return end
  for _,raw in ipairs(a:K2_GetComponentsByClass(UE.Object('/Script/Engine.PrimitiveComponent')))do
   local c=unwrap(raw)
   if V(c)then local id=c:GetAddress();local r=self.rows[id]
    if r and r.name==c:GetFullName()then
     if c.CustomDepthStencilValue==self.value then
      c:SetRenderCustomDepth(r.enabled);c:SetCustomDepthStencilValue(r.stencil)
     end
     self.rows[id]=nil
    end
   end
  end
 end
 function D:scan(e,s,discover)
  local seen={};local function actor(a)
   if not V(a)then return end;local id=a:GetAddress();if seen[id]then return end;seen[id]=true
   for _,raw in ipairs(a:K2_GetComponentsByClass(UE.Object('/Script/Engine.PrimitiveComponent')))do self:mark(unwrap(raw))end
   local children={};_G.MC_OUT_K('GetAttachedActors',a,children,true,false)
   for _,raw in ipairs(children)do actor(unwrap(raw))end
  end
  actor(e.player);actor(s.actor)
  for _,row in ipairs(s.clones72 or{})do actor(row.actor)end
  local h=e.controller.BP_OtomoPalHolderComponent;if V(h)then actor(h:TryGetSpawnedOtomo())end
  
  if discover~=false then for _,a in ipairs(FindAllOf('PalMonsterCharacter')or{})do if V(a)then pcall(function()
   if a:GetWorld():GetAddress()~=e.world:GetAddress()then return end
   local cp=a.CharacterParameterComponent;local p=V(cp)and cp:GetIndividualParameter();local owner=V(p)and p.SaveParameter.OwnerPlayerUId
   if owner and(owner.A~=0 or owner.B~=0 or owner.C~=0 or owner.D~=0)then actor(a)end
  end)end end end
  local z=UE.zombie77;if z then for _,row in ipairs(z.slots or{})do if row.host then actor(row.host);actor(row.actor)end end end
  local mobs=UE.mobs66;if mobs then for _,list in ipairs({mobs.slots or{},mobs.arrows or{}})do for _,row in ipairs(list)do if row.active then actor(row.actor)end end end end
 end
 function D:start(e,s,now)
  local k=UE.GetKismetSystemLibrary();local original=k:GetConsoleVariableIntValue('r.CustomDepth')
  assert(original>=0 and original<=3,'unknown r.CustomDepth')
  assert(self:chooseStencil(),'no free stencil value')
  
  local d={world=e.world,controller=e.controller,original=original,scanAt=now+.5,collisionAt=now+2};self.state=d
  if original~=3 then d.changed=true;k:ExecuteConsoleCommand(e.world,'r.CustomDepth 3',e.controller);assert(k:GetConsoleVariableIntValue('r.CustomDepth')==3,'custom stencil unavailable')end
  self:scan(e,s)
  local gs=UE.Object('/Script/Engine.Default__GameplayStatics');local p=e.player:K2_GetActorLocation();local t=tf(p)
  local a=gs:BeginDeferredActorSpawnFromClass(e.world,UE.Object('/Script/Engine.PostProcessVolume'),t,1,nil);assert(V(a));d.volume=a
  a=gs:FinishSpawningActor(a,t);assert(V(a));d.volume=a;a.bUnbound=true;a.bEnabled=true;a.Priority=1000;a.BlendWeight=1
  local mid=UE.Object('/Script/Engine.Default__KismetMaterialLibrary'):CreateDynamicMaterialInstance(a,asset('/Game/PalCraftCinema92/M_RaidAnomaly.M_RaidAnomaly'),UE.FindOrAddFName('None'),0);assert(V(mid));d.material=mid
  mid:SetScalarParameterValue(UE.FindOrAddFName('StencilValue'),self.value)
  mid:SetScalarParameterValue(UE.FindOrAddFName('Darkness'),0);mid:SetScalarParameterValue(UE.FindOrAddFName('RaidSeed'),math.floor(os.clock())%997);a:AddOrUpdateBlendable(mid,1)
  ctx.log('MC72_DARK on stencil='..self.value)
 end

 function D.band(t)
  local r=math.max(0,math.min(1,(t.hpRatio47 or 1)/math.max(.001,(t.rageAt or .4)*.5)))
  return r>.75 and 1 or r>.5 and 2 or r>.25 and 3 or r>=.10 and 4 or 5,r
 end
 function D:update(e,s,level,now)
  if level<=0 then if self.state or next(self.rows)then self:clear()end;self.failed=nil;return true end
  if self.failed then return false end
  local ok,err=pcall(function()
   if not self.state then self:start(e,s,now)end
   local d=self.state
   if now>=(d.scanAt or 0)then
    local discover=now>=(d.discoverAt or 0)
    if discover then d.discoverAt=now+1.45 end
    d.scanAt=now+.5;self:scan(e,s,discover)
   end
   self:audit(d,now)
   local timeline=s.timeline
   local rageAge=timeline and timeline.phase=='rage' and math.max(0,now-timeline.phaseAt) or 0
   if not (timeline and timeline.intro87)then d.material:SetScalarParameterValue(UE.FindOrAddFName('RageAge'),rageAge)end
   if timeline and timeline.intro87 then
    local broken=0
    if (timeline.illusionStep or 0)>=1 then
     broken=1
     if timeline.action=='error87' and timeline.screenKind=='blue' then
      local t=(now-timeline.actionAt)/timeline.duration
      broken=math.max(0,math.min(1,(t-.69)/.20))
     end
    end
    if d.brokenFilm~=broken then d.material:SetScalarParameterValue(UE.FindOrAddFName('BrokenFilm'),broken);d.brokenFilm=broken end
    local band,remaining=D.band(timeline)
    local elapsed=math.max(.001,now-timeline.intro87)

    local marks=s.captureMarks or 0
    if e and V(e.player) and (d.band~=band or d.marks~=marks or now>=(d.rewriteAt or 0))then
     local p=e.player:K2_GetActorLocation()
     d.material:SetVectorParameterValue(UE.FindOrAddFName('Witness'),{R=p.X,G=p.Y,B=elapsed,A=band})
     local slot=ctx.phaseA and tonumber(ctx.phaseA.selected)
     s.witness101={at=now,band=band,slot=slot and slot>=1 and slot<=9 and slot or nil,
      caught=d.marks and marks>d.marks,cycle=(s.witness101 and s.witness101.cycle or 0)+1}
     d.rewriteAt=now+8.6-band*.88;d.marks=marks;d.band=band
    end
    local level=math.floor(64*math.max(0,math.min(1,1-remaining)))/64
    if d.infection~=level then
     d.material:SetScalarParameterValue(UE.FindOrAddFName('Corruption'),level);d.infection=level
    end
    d.material:SetScalarParameterValue(UE.FindOrAddFName('AnomalyAge'),elapsed)
    local path=s.dash87
    if path and (d.path~=path or d.toAt~=path.at) then
     for name,p in pairs({DashStart=path.from,DashEnd=path.to})do
      d.material:SetVectorParameterValue(UE.FindOrAddFName(name),{R=p.X,G=p.Y,B=p.Z,A=1})
     end
     d.path=path;d.toAt=path.at
    end
    local age=path and now-(path.started or path.at) or 99
    if age>1 then age=99 end
    if age~=d.dashAge then d.material:SetScalarParameterValue(UE.FindOrAddFName('DashAge'),age);d.dashAge=age end
   end
   local darkness=math.max(0,math.min(1,level))
   if d.darkness~=darkness then d.material:SetScalarParameterValue(UE.FindOrAddFName('Darkness'),darkness);d.darkness=darkness end
  end)
  if not ok then self:clear();self.failed=true;ctx.log('MC72_DARK_ERROR '..tostring(err):sub(1,180));return false end
  return true
 end
 return D
end
