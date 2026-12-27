-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,D,G)
 local T=dofile(ctx.base..'/timers.lua');local C={stats52={calls=0,evaluations=0,scans=0,cacheHits=0}};ctx.UE.nativeUI43=C
 function C:install43()
  if self.installed43 then return end;self.installed43=true;self.dirty43=true
  
  for _,event in ipairs({'Push','Close','ShowCommonUI','CloseOverlayUIAll'})do
   local path='/Script/Pal.PalHUDService:'..event
   local opening=event=='Push'or event=='ShowCommonUI'
   if StaticFindObject and ctx.valid(StaticFindObject(path))then
    T.hook(path,function()
     self.dirty43=true;self.settle43=true
     if opening then
      self.activations48=(self.activations48 or 0)+1
      self.openUntilOW=os.clock()+.15
     end
    end)
   end
  end

  if NotifyOnNewObject and not self.registry60 then
   local reg={set={},seq={},next=0,n=0,added=0,trusted=false,reconcileAt=0};self.registry60=reg
   local ok=pcall(NotifyOnNewObject,'/Script/Pal.PalActivatableWidget',function(w)
    if reg.disabled then return end
    local got,a=pcall(function()return w:GetAddress()end)
    if got and a then if not reg.set[a]then reg.n=reg.n+1 end;reg.next=reg.next+1;reg.set[a]=w;reg.seq[a]=reg.next;reg.added=reg.added+1;reg.ordered=nil end
   end)
   if not ok then reg.disabled=true end
  end
 end
 function C:discover60()
  local reg=self.registry60;local now=os.clock();local t0=now
  local list,membership
  if reg and not reg.disabled and reg.trusted and now<reg.reconcileAt then
   
   local keys=reg.ordered
   if not keys then
    keys={};for a in pairs(reg.set)do keys[#keys+1]=a end
    table.sort(keys,function(x,y)return reg.seq[x]<reg.seq[y]end)
    reg.ordered=keys
   end
   list={};membership=reg.set
   for _,a in ipairs(keys)do
    local w=reg.set[a]
    if ctx.valid(w)and w:GetAddress()==a then list[#list+1]=w
    else reg.set[a]=nil;reg.seq[a]=nil;reg.ordered=nil;reg.n=reg.n-1 end
   end
   self.stats52.registryScans=(self.stats52.registryScans or 0)+1
  else
   list=FindAllOf('PalActivatableWidget')or{}
   self.stats52.fullScans=(self.stats52.fullScans or 0)+1
   if reg and not reg.disabled then
    local misses=0;local set={};local n=0
    local seq,keys={},{}
    for i,w in ipairs(list)do local a=w:GetAddress();if not reg.set[a]then misses=misses+1 end;set[a]=w;seq[a]=i;keys[i]=a;n=n+1 end
    membership=set
    if reg.seeded and misses>0 then
     reg.disabled=true;reg.set={};ctx.log('MC60_REGISTRY_DISABLED misses='..misses..' widgets='..n)
    else
     
     if reg.seeded and reg.added>0 then reg.trusted=true end
     reg.set=set;reg.seq=seq;reg.ordered=keys;reg.next=n;reg.n=n;reg.seeded=true;reg.reconcileAt=now+10
    end
   end
  end
  local ms=(os.clock()-t0)*1000;self.stats52.scanMs=(self.stats52.scanMs or 0)+ms
  self.stats52.widgets=#list;return list,membership
 end
 function C:state43(controller,fresh)
  if ctx.quiesced and ctx.quiesced()then return{}end
  local now=os.clock();local address=controller:GetAddress();local frame=T.frameCounter
  self.stats52.calls=self.stats52.calls+1
  local cursorChanged=self.cursor52~=controller.bShowMouseCursor

  if not fresh and not self.dirty43 and not cursorChanged and self.stateCache43 and self.state43pc==address
   and((frame~=nil and self.evalFrame52==frame)or(self.stateAt43 and now<self.stateAt43))then
   local state=self.stateCache43
   if not state.owner or(frame and self.checkedOwner151==frame)then
    self.stats52.cacheHits=self.stats52.cacheHits+1;return state
   end

   local types=G:types54()
   local row=self.owner151
   local w=G:resolveActive(row,types)
   if w and w:GetRenderOpacity()>0 and w:IsVisible()then
    local shown,escape=G:visible(w,controller,state.top,row.flags52,true,types)
    if shown and not escape then
     self.checkedOwner151=frame;self.stats52.cacheHits=self.stats52.cacheHits+1;return state
    end
   end
   fresh=true
  end
  self.stats52.evaluations=self.stats52.evaluations+1
  local UE=ctx.UE;local types54=G:types54()
  if self.stackAPI43==nil then
   self.stackAPI43=StaticFindObject~=nil
   for _,path in ipairs({'/Script/Pal.PalUtility:GetHUDService','/Script/Pal.PalHUDService:IsTopLayerUI','/Script/Pal.PalUserWidget:GetId'})do
    if not StaticFindObject or not ctx.valid(StaticFindObject(path))then self.stackAPI43=false end
   end
   ctx.log('MC43_NATIVE_STACK_READY available='..tostring(self.stackAPI43))
  end
  local service
  if self.stackAPI43 then
   local ok,result=pcall(function()return UE.Object('/Script/Pal.Default__PalUtility'):GetHUDService(controller)end)
   if ok and ctx.valid(result)then service=result end
  end
  local function isTop(w,flags)
   if not service or not(flags and flags.stackable or not flags and w:IsA(types54.stack))then return false end
   local ok,top=pcall(function()return service:IsTopLayerUI(w:GetId())end)
   return ok and top==true
  end

  local oldTop=G:resolve(self.topRow43,types54)
  local changedTop=oldTop and not isTop(oldTop)

  local ownOpen=(ctx.items and ctx.items.open)or(D and D.open)
  if ownOpen and not fresh and(self.dirty43 or cursorChanged)then self.deferred69=true;self.dirty43=nil;cursorChanged=false
   if(self.scanAt43 or 0)>now+.25 then self.scanAt43=now+.25 end   
  elseif not ownOpen and self.deferred69 then self.deferred69=nil;self.dirty43=true end
  local rescan=fresh or self.dirty43 or not self.menuNodes43 or self.state43pc~=address or cursorChanged or changedTop or now>=(self.scanAt43 or 0)
  if rescan then
   self.dirty43=nil
   self.stats52.scans=self.stats52.scans+1

   local nodes,membership=self:discover60();self.menuNodes43=nodes
   if membership then
    for a in pairs(self.rowCache60 or{})do if not membership[a]then self.rowCache60[a]=nil end end
   else
    local keep={};for _,w in ipairs(nodes)do local a=w:GetAddress();keep[a]=self.rowCache60 and self.rowCache60[a]or nil end
    self.rowCache60=keep
   end
   if now>=(self.statsLogAt60 or 0)then
    self.statsLogAt60=now+20;local s=self.stats52;local reg=self.registry60
    ctx.log(string.format('MC60_NATIVE_SCAN scans=%d full=%d registry=%d scanMs=%.0f selectionMs=%.0f widgets=%d rows=%d trusted=%s disabled=%s',
     s.scans,s.fullScans or 0,s.registryScans or 0,s.scanMs or 0,s.captureMs or 0,s.widgets or 0,#(self.menuRows43 or{}),tostring(reg and reg.trusted),tostring(reg and reg.disabled)))
   end
   self.scanAt43=os.clock()+(self.settle43 and .2 or 2);self.settle43=nil
  end

  local c0=os.clock();local rows={};local cache=self.rowCache60 or{};self.rowCache60=cache
  local full=rescan or fresh or not self.active60;local was=self.active60 or{};local now60={}
  self.sweep60=((self.sweep60 or 0)%4)+1
  local state={visible=false,foreign=false};local rank=-1;local ownerRow
  local function classify(row,w)
   if w and w:GetRenderOpacity()>0 and w:IsVisible()then
    local flags=row.flags52;local top=isTop(w,flags);local shown,escape,focused=G:visible(w,controller,top,flags,true,types54)
    if shown then
     state.visible=true
     if flags.mapBase then state.mapRow52=row end
     if flags.altar then state.altar52=true end
     if not escape then
      state.foreign=true
      local score=(top and 100 or 0)+(flags.overlay and 10 or 0)+(focused and 1 or 0)
      if score>rank then rank=score;state.owner=w;state.top=top;ownerRow=row end
     end
    end
   end
  end

  for idx,w in ipairs(self.menuNodes43 or{})do
   if full or was[idx]or idx%4==self.sweep60-1 then
    if G:activatable(w,types54)and w:IsActivated()==true then
     now60[idx]=true
     local a=w:GetAddress();local row=cache[a]
     local name=w:GetFullName();local class=w:GetClass():GetFullName()
     if not row or row.address~=a or row.name~=name or row.class~=class or not rawequal(row.node,w)then
      row={node=w,address=a,name=name,class=class,flags52=G:classify52(w,class,types54)};cache[a]=row
     end
     if not row.flags52.excluded then rows[#rows+1]=row;classify(row,w)end
    end
   end
  end
  self.active60=now60;self.stats52.fullSweeps=(self.stats52.fullSweeps or 0)+(full and 1 or 0)
  self.menuRows43=rows
  self.stats52.captureMs=(self.stats52.captureMs or 0)+(os.clock()-c0)*1000
  self.topRow43=state.top and ownerRow or nil
  self.owner151=ownerRow;self.checkedOwner151=frame
  if self.stateCache43 and self.stateCache43.owner and not state.owner then self.closedAt43=now end
  self.stateAt43=os.clock()+.1;self.evalFrame52=frame;self.cursor52=controller.bShowMouseCursor;self.state43pc=address;self.stateCache43=state
  return state
 end
 function C:blocksEscape43(controller)
  return self:state43(controller).owner~=nil or(self.closedAt43 and os.clock()-self.closedAt43<.35)
 end
 function C:stackEmpty44(controller)

  if not ctx.valid(controller)or(ctx.quiesced and ctx.quiesced())then return false end
  if not StaticFindObject or not ctx.valid(StaticFindObject('/Script/Pal.PalHUDService:IsAnyOverlayUIActive'))then return false end
  local ok,empty=pcall(function()
   local service=ctx.UE.Object('/Script/Pal.Default__PalUtility'):GetHUDService(controller)
   if not ctx.valid(service)or service:IsAnyOverlayUIActive()~=false then return false end
   if self:state43(controller,true).owner then return false end
   for _,row in ipairs(self.menuRows43 or{})do
    local w=G:resolve(row)
    if w and G:active(w,controller)and w:IsVisible()and w:GetRenderOpacity()>0
     and w:IsA(ctx.UE.Object('/Script/Pal.PalUserWidgetStackableUI'))and service:IsTopLayerUI(w:GetId())then return false end
   end
   return true
  end)
  return ok and empty==true
 end
 function C:reset()self.rows=nil;self.at=nil;self.emptyAt=nil;self.scans=0;self.scanAt=nil;self.inputRow42=nil;self.inputAt42=nil;D.nativeVisibleG=false;D.nativeEscapeG=false end

 function C:recoverMouseOW(e,w,now)
  local c=e.controller
  if c.bShowMouseCursor or D.open or ctx.items.open or (ctx.uiKit.input57 and ctx.uiKit.input57.owner)
   or (ctx.UE.nativeInputG4 and ctx.UE.nativeInputG4:blocksMenu())then self.missingOW=nil;return end
  local s=self.stateCache43
  if not s or not s.top or s.owner~=w then self.missingOW=nil;return end
  local address=w:GetAddress()
  local seen=self.missingOW
  if not seen or seen.address~=address or seen.activation~=self.activations48 then
   self.missingOW={address=address,activation=self.activations48,at=now};return
  end
  if seen.attempted or now-seen.at<.20 then return end
  seen.attempted=true
  local flags=G:classify52(w)
  if not (flags.map or flags.dialog or flags.nativeOwner or flags.workspace) or flags.radial then return end
  local UE=ctx.UE
  if not StaticFindObject or not ctx.valid(StaticFindObject('/Script/CommonInput.CommonInputSubsystem:GetCurrentInputType'))then return end
  local sub=UE.Object('/Script/Engine.Default__SubsystemBlueprintLibrary'):GetLocalPlayerSubsystem(c,UE.Object('/Script/CommonInput.CommonInputSubsystem'))
  if not ctx.valid(sub)or sub:GetCurrentInputType()~=0 then return end
  local fresh=self:state43(c,true)
  if not fresh.top or not fresh.owner or fresh.owner:GetAddress()~=address or c.bShowMouseCursor
   or not w:GetIsEnabled()or w:HasUserFocus(c)or w:HasUserFocusedDescendants(c)then return end
  UE.Object('/Script/UMG.Default__WidgetBlueprintLibrary'):SetInputMode_GameAndUIEx(c,w,0,false,false)
  c.bShowMouseCursor=true
  ctx.log('MC_OW_NATIVE_MOUSE_RECOVERY '..w:GetClass():GetFullName())
 end
 function C:handoff42(e,w)
  local prior=G:resolve(self.inputRow42)
  local changed=not prior or prior:GetAddress()~=w:GetAddress()
  local now=os.clock()
  if changed or e.controller.bShowMouseCursor then self.missingOW=nil end
  if not e.controller.bShowMouseCursor then
   local ok=pcall(self.recoverMouseOW,self,e,w,now)
   if not ok and self.missingOW then self.missingOW.attempted=true end
  end

  if not changed and(e.controller.bShowMouseCursor or now<(self.inputAt42 or 0))then return end
  self.inputRow42=G:capture(w);self.inputAt42=now+.25
  
  ctx.log('MC44_NATIVE_OBSERVED changed='..tostring(changed)..' top='..tostring(self.stateCache43 and self.stateCache43.top)..' visibility='..tostring(w:GetVisibility())..' enabled='..tostring(w:GetIsEnabled())..' widget='..w:GetClass():GetFullName())
 end
 function C:tick(e)
  local UE=ctx.UE;local input=ctx.uiKit.input57
  if(UE.waystones83 and UE.waystones83.busy)or(UE.loadingCover51 and UE.loadingCover51.at)or e.status~='alive'then
   self:reset();self.hadMenu=nil;return
  end
  local captured=e.controller:IsMoveInputIgnored()or e.controller:IsLookInputIgnored()
  local native={}
  local pending=(self.openUntilOW and os.clock()<self.openUntilOW)or(self.afterReleaseOW and os.clock()<self.afterReleaseOW)
  if e.controller.bShowMouseCursor or captured or self.hadMenu or self.dirty43 or pending or (self.stateCache43 and self.stateCache43.owner) or D.open or ctx.items.open or(input and input.owner)then native=self:state43(e.controller)end
  if native.owner then
   D.nativeVisibleG=true;D.nativeEscapeG=false;self.emptyAt=nil;self.hadMenu=true
   self:handoff42(e,native.owner);return
  end
  self.missingOW=nil
  if D.open or ctx.items.open or(input and input.owner)or(UE.alexTrade and UE.alexTrade.open)
   or(UE.waystones83 and UE.waystones83.open)then self:reset();self.hadMenu=true;return end
  if UE.nativeInputG4 and UE.nativeInputG4:blocksMenu()then
   D.nativeVisibleG=true;D.nativeEscapeG=false;self.hadMenu=true;self.emptyAt=nil;return
  end
  if G:building(e)then

   self:reset();D.nativeVisibleG=true;D.nativeEscapeG=false;self.hadMenu=true;return
  end

  if e.controller:IsRiding()and not e.controller.bShowMouseCursor then self:reset();self.hadMenu=nil;return end
  if not e.controller.bShowMouseCursor and not captured and not self.hadMenu then self:reset();D.nativeBypass=false;return end
  local now=os.clock();if now<(self.at or 0)then return end;self.at=now+.1
  local state=self:state43(e.controller)
  local visible,foreign,owner=state.visible,state.foreign,state.owner
  D.nativeVisibleG=visible
  D.nativeEscapeG=visible and not foreign
  if visible then
   self.emptyAt=nil;self.hadMenu=true
   if owner then self:handoff42(e,owner)end
   return
  end
  self.inputRow42=nil;self.inputAt42=nil

  self:reset();self.hadMenu=nil;D.nativeBypass=false
 end
 T.onEpoch('cursorG',function()C:reset();C.hadMenu=nil;C.owner151=nil;C.checkedOwner151=nil;C.menuRows43=nil;C.menuNodes43=nil;C.rowCache60=nil;C.active60=nil;C.stateCache43=nil;C.stateAt43=nil;C.evalFrame52=nil;C.cursor52=nil;C.topRow43=nil;C.closedAt43=nil;C.activations48=0;C.openUntilOW=nil;C.afterReleaseOW=nil;C.missingOW=nil;C.dirty43=true
  if C.registry60 then C.registry60.reconcileAt=0 end end)
 return C
end
