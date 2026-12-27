-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local I={};local T=dofile(ctx.base..'/timers.lua')

 function I:yield197(reason)
  local b,d=ctx.items,ctx.menu
  self.owner197=reason;self.phase197='native'
  if self.fallback or b.openRequest or d.escapeDue then self.serial=(self.serial or 0)+1 end
  self.fallback=nil;b.openRequest=nil;b.nativeInventoryDirty=nil;b.nativeConstructDirty65=nil
  if not b.open and type(b.intent)=='number'then b.intent=nil end
  d.escapeDue=nil;d.escapeDirty=nil
 end
 function I:admit197(env,now,trigger)
  local b,d=ctx.items,ctx.menu
  if b.open or d.open then
   self.phase197='open';self.owner197=b.open and'inventory'or'menu'
   return true
  end
  local pending=b.openRequest or b.nativeInventoryDirty or b.nativeConstructDirty65 or d.escapeDue or d.escapeDirty or self.fallback
  local native=ctx.UE.nativeUI43
  if native and (trigger or pending)then
   local state=native:state43(env.controller,trigger==true or b.nativeConstructDirty65==true)
   if state.owner then self:yield197('native');return false end
  end
  if d.nativeVisibleG and(not d.nativeEscapeG or d.nativeBypass)then self:yield197('native');return false end
  self.owner197=nil
  self.phase197=(b.escapeUntil and now<b.escapeUntil)and'closing'or (pending or trigger)and'opening'or'idle'
  return true
 end
 function I:blocksPose197()
  return ctx.items.open or ctx.menu.open or self.phase197=='opening' or self.phase197=='native' or self.modalDismiss~=nil
 end
 ctx.UE.menuOwner197=I
 function I:install()
  T.key(Key.TAB,function()if self.alive then self.tab=true;self.tabAt=os.clock()end end)
  T.key(Key.ESCAPE,function()if self.alive then self.escape=true;self.escapeAt=os.clock()end end)
  T.frame('menu-input',function()self:tick()end)
  T.onEpoch('menu-input',function()self.keys313=nil;self.reopen313=nil;self.phase197='idle';self.owner197=nil;self.alive=false;ctx.items.inputAlive=false;ctx.menu.inputAlive=false;self.tab=nil;self.escape=nil;self.fallback=nil;self.modalDismiss=nil;self.serial=(self.serial or 0)+1 end)
  ctx.log('MC50_MENU_KEYS_READY initial_state=true callbacks=flags_only master_tick=true')
 end

 function I:edges313(c,tab,escape)
  if not (tab or escape or self.keys313)then return end
  if not c.IsInputKeyDown or not ctx.UE.FindOrAddFName then return tab,escape end
  local held=self.keys313 or {}
  local now=os.clock()
  local function edge(name,pressed)
   if not pressed and not held[name]then return end
   local prior=held[name]

   if prior and now-prior.at>=1.5 then prior=nil end
   local latch=prior or {key={KeyName=ctx.UE.FindOrAddFName(name)},at=now}
   local down=(pressed or prior)and c:IsInputKeyDown(latch.key)
   local repeatDown=prior and down
   if pressed then latch.at=now end
   held[name]=down and latch or nil
   if pressed and not repeatDown then return true end
  end
  tab,escape=edge('Tab',tab),edge('Escape',escape)
  self.keys313=next(held)and held or nil
  return tab,escape
 end

 function I:tick()
  if T.test54 and T.test54.menu==false then return end
  local tab,escape=self.tab,self.escape;self.tab=nil;self.escape=nil
  local env=not ctx.quiesced()and ctx.environment()or nil
  self.alive=env~=nil;ctx.items.inputAlive=self.alive;ctx.menu.inputAlive=self.alive
  if not env then self.keys313=nil;self.reopen313=nil;self.phase197="idle";self.owner197=nil;self.modalDismiss=nil;self.fallback=nil;ctx.items.nativeInventoryDirty=nil;ctx.items.openRequest=nil;ctx.items.intent=nil;ctx.menu.escapeDirty=nil;ctx.menu.escapeDue=nil;ctx.menu.pendingNav46=nil;ctx.menu.intent=nil;return end
  local b,d,now=ctx.items,ctx.menu,os.clock()
  tab,escape=self:edges313(env.controller,tab,escape)
  if self.keys313 then
   if self.keys313.Tab then b.nativeInventoryDirty=nil end
   if self.keys313.Escape then d.escapeDirty=nil;d.escapeDue=nil end
  end
  if ctx.UE.raid72PauseActive then
   if escape then ctx.UE.raid85Dismiss=true end

   if escape or d.escapeDirty or now>=(self.pauseScan72 or 0)then
    self.pauseScan72=now+.1;self.nativeG72=self.nativeG72 or dofile(ctx.base..'/native_widgetG.lua')(ctx.UE,function(o)return o~=nil and o:IsValid()end)
    local closed=self.nativeG72:releaseMain(env.controller)
    if #closed>0 then ctx.log('MC72_PAUSE native_menu_closed '..#closed)end
   end
   if escape then self.modalDismiss={key={KeyName=ctx.UE.FindOrAddFName('Escape')},untilAt=now+.35}end
   b.nativeInventoryDirty=nil;b.openRequest=nil;d.escapeDirty=nil;d.escapeDue=nil;self.fallback=nil;return
  end

  if self.modalDismiss then
   local held=env.controller:IsInputKeyDown(self.modalDismiss.key)
   b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil;self.fallback=nil
   if not held and now>=self.modalDismiss.untilAt then self.modalDismiss=nil end
   return
  end
  if escape and d.open and d.screens67 and d.screens67.backKit and d.screens67:backKit()then
   self.modalDismiss={key={KeyName=ctx.UE.FindOrAddFName('Escape')},untilAt=now+.25}
   b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil;self.fallback=nil;return
  end
  if(escape or tab)and ctx.UE.creativeUI and ctx.UE.creativeUI.pending then
   self.modalDismiss={key={KeyName=ctx.UE.FindOrAddFName(escape and'Escape'or'Tab')},untilAt=now+.25}
   ctx.UE.creativeUI:cancel();b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil
   if b.open then b:refresh(env)elseif d.open and d.refreshCreativeMode then d:refreshCreativeMode(env)end
   return
  end
  local native=ctx.UE.nativeInputG4
  if native then
   native:tick(env)
   if native:blocksMenu(escape and self.escapeAt or tab and self.tabAt)then
    self:yield197('radial');return
   end
  end
  local trade=ctx.trade and ctx.trade()
  if trade and trade.open then
   self:yield197('trade')
   b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil
   if escape or tab then trade:close(env)end
   return
  end
  if (tab or escape)and (b.open or d.open)and
   (ctx.UE.nativeMap23 or d.nativeBypass or (ctx.uiKit.input57 and ctx.uiKit.input57.suspended43)
    or (ctx.uiKit.nativeInputOwner and ctx.uiKit.nativeInputOwner(env.controller,true)))then
   self:yield197('native');return
  end
  if ctx.uiKit:editing()then
   if escape then
    local regular=ctx.uiKit.input57 and ctx.uiKit.input57.menu313
    b.escapeUntil=now+.35
    if b.open then b:close()elseif d.open then d:close()else ctx.uiKit:clearField()end
    self.reopen313=regular and b.escapeUntil or nil
    self.phase197='closing';self.owner197=nil
   end
   b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil;return
  end

  if escape and not b.open and not d.open and ctx.UE.nativeUI43 and ctx.UE.nativeUI43:blocksEscape43(env.controller)then
   
   self:yield197('native')
   b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil;self.fallback=nil;return
  end

  if not self:admit197(env,now,tab or escape)then return end

  if tab or escape then
   b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil
   if tab or b.open or d.open then b.openRequest=nil end
  end
  b:pollNativeInventory()
  if d.nativeVisibleG and(not d.nativeEscapeG or d.nativeBypass)and not b.open and not d.open then b.nativeInventoryDirty=nil;d.escapeDirty=nil;d.escapeDue=nil;return end
  if tab or escape then
   self.serial=(self.serial or 0)+1;self.fallback=nil
   if escape and b.openRequest and not b.open and not d.open then
    b.openRequest=nil;b.intent=nil;b.nativeInventoryDirty=nil;b.escapeUntil=now+.35;d.escapeDirty=nil;d.escapeDue=nil
   elseif b.open or d.open then
    b.escapeUntil=now+.35;d.escapeDirty=nil;d.escapeDue=nil
    self.phase197='closing';self.owner197=nil
    local regular=b.open and not b.mode or d.open and ctx.uiKit.input57 and ctx.uiKit.input57.menu313
    if b.open then b:close()else d:close()end
    self.reopen313=regular and b.escapeUntil or nil
   elseif not(b.escapeUntil and now<b.escapeUntil)or (self.reopen313 and self.reopen313==b.escapeUntil)then
    self.reopen313=nil
    local at=escape and self.escapeAt or self.tabAt
    ctx.log(string.format('MC51_INPUT key=%s at=%.6f consume=%.6f frame=%d',escape and'Esc'or'Tab',at or now,now,T.frameCounter))
    if escape then d:show(env,'Game',nil)else b.intent=2;b:attach(nil)end
    ctx.log(string.format('MC51_INPUT_VISIBLE key=%s latency_ms=%.3f frame=%d',escape and'Esc'or'Tab',(os.clock()-(at or now))*1000,T.frameCounter))
   end
  end
  d:pollEscape(env)
  local f=self.fallback
  if f and now>=f.due then
   self.fallback=nil
   if f.epoch~=ctx.epoch()or f.serial~=self.serial or b.open or d.open or b.openRequest or(b.escapeUntil and now<b.escapeUntil)then return end
   if f.key=='tab'then
    if now-(b.nativeInputAt or 0)>.15 then b:requestOpen(2)end
   elseif not d.escapeDue and not d.escapeDirty then d:request('Game')end
  end
 end
 return I
end
