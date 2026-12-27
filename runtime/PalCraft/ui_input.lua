-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,U)
 local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local I={serial=0,opens=0,repairs=0};U.input57=I
 local function library()return UE.Object('/Script/UMG.Default__WidgetBlueprintLibrary')end
 function I:resume43()
  local s=self.suspended43;self.suspended43=nil
  if s and valid(s.widget)and s.widget:GetAddress()==s.address and s.widget:GetFullName()==s.name then
   s.widget:SetVisibility(s.visibility);s.widget:SetRenderOpacity(s.opacity)
  end
 end
 function I:release44()
  local p=self.released44
  if not p or self.owner or p.serial~=self.serial then return end

  if p.retry314 and os.clock()<p.retry314 then return end
  local ok,err=pcall(self.commit314,self,p)
  if not ok and self.released44==p and self.serial==p.serial and not self.owner then
   if not p.retry314 then ctx.log('MC314_RELEASE_RECOVERY serial='..p.serial..' '..tostring(err):sub(1,180))end
   p.direct313=false;p.nextAt48=nil;p.retry314=os.clock()+.05
  end
 end
 function I:commit314(p)
  if not valid(p.controller)or p.controller:GetAddress()~=p.address then self.released44=nil;return end
  local now=os.clock();if now<(p.nextAt48 or 0)then return end;p.nextAt48=now+.1
  if(ctx.quiesced and ctx.quiesced())or(UE.loadingCover51 and UE.loadingCover51.at)or(UE.waystones83 and UE.waystones83.busy)then return end
  local c=p.controller

  if p.direct313 then

   local e=ctx.environment()
   if not e or not valid(e.controller)or e.controller:GetAddress()~=p.address or e.status~='alive'
    or UE.nativeMap23 or UE.raid72PauseActive or (UE.nativeInputG4 and UE.nativeInputG4:blocksMenu())
    or (UE.waystones83 and UE.waystones83.open)or (UE.alexTrade and UE.alexTrade.open)
    or (U.nativeInputOwner and U.nativeInputOwner(c,true)) or (U.returnMenu313 and not U.returnMenu313(e,p))then
    if self.released44==p then self.released44=nil end
    ctx.log('MC313_NATIVE_HANDOFF serial='..p.serial)
    return
   end
   if self.owner or self.released44~=p or self.serial~=p.serial then return end
  else
   local pending=UE.nativeUI43 and UE.nativeUI43.openUntilOW
   if pending and now<pending then
    p.nextAt48=math.min(p.nextAt48,pending)
    return
   end
   if c.IsInputKeyDown and UE.FindOrAddFName then

    local held=false
    for _,key in ipairs({'Escape','Tab'})do if c:IsInputKeyDown({KeyName=UE.FindOrAddFName(key)})then held=key;break end end
    if held then
     p.heldSince66=p.heldSince66 or now
     if now-p.heldSince66<1.5 then

      p.nextAt48=now;return
     end
     if not p.heldLogged66 then p.heldLogged66=true;ctx.log('MC66_RELEASE_KEY_STALE key='..held..' serial='..p.serial)end
    else p.heldSince66=nil end
   end

   local radial=UE.nativeInputG4 and UE.nativeInputG4:blocksMenu()
   local native=U.nativeInputOwner and U.nativeInputOwner(c)

   if not native and not UE.nativeMap23 and not radial and U.nativeInputOwner then native=U.nativeInputOwner(c,true)end
   local serial=UE.nativeUI43 and UE.nativeUI43.activations48 or 0
   if serial~=(p.nativeSerial48 or 0)then p.nativeSerial48=serial;p.settle48=now+.15;p.absentSince48=nil end
   if native or UE.nativeMap23 or radial then
    p.absentSince48=nil
    if not p.handedOff48 then p.handedOff48=true;ctx.log('MC48_INPUT_HANDOFF serial='..p.serial)end
    return
   end
   if now<(p.settle48 or 0)then return end
   if p.handedOff48 then
    p.absentSince48=p.absentSince48 or now
    if now-p.absentSince48<.35 then return end
   end

  end
  if UE.nativeUI43 then UE.nativeUI43.afterReleaseOW=now+.55 end
  if not p.scoped313 then c:ResetIgnoreMoveInput();c:ResetIgnoreLookInput()end
  c.bShowMouseCursor=false
  ctx.log('MC44_INPUT_WRITE mode=GameOnly source=owned-release serial='..p.serial..' at='..os.clock())
  library():SetInputMode_GameOnly(c,not p.scoped313)
  if self.released44==p then self.released44=nil end
 end
 function I:reset(reason,direct)
  if not self.owner then return end
  local c,w=self.controller,self.owner

  local text=valid(self.field)
  if not text then for _,field in ipairs(self.fields or{})do if valid(field)and field:HasKeyboardFocus()then text=true;break end end end
  if text and not direct then self:apply(false)end
  self:resume43()

  if valid(w)then
   if w:IsA(UE.Object('/Script/CommonUI.CommonActivatableWidget'))and w:IsActivated()then w:DeactivateWidget()end
   w.bIsFocusable=false;w:SetRenderOpacity(0);w:SetVisibility(3)
   if w:IsInViewport()then w:RemoveFromParent()end
  end
  local scoped=self.menu313
  if self.lock313 and valid(c)then c:SetIgnoreMoveInput(false);c:SetIgnoreLookInput(false)end
  self.lock313=nil;self.menu313=nil
  self.owner=nil;self.controller=nil;self.fields=nil;self.field=nil;self.lostAt52=nil;self.repairAt52=nil;self.serial=self.serial+1
  self.released44=valid(c)and{controller=c,address=c:GetAddress(),serial=self.serial,scoped313=scoped,direct313=direct==true and scoped,nativeSerial48=UE.nativeUI43 and UE.nativeUI43.activations48 or 0}or nil
  if direct~='transfer' then self:release44()end
  ctx.log('MCZ1_INPUT_RELEASE reason='..tostring(reason)..' serial='..self.serial)
 end
 function I:editing()
  if not self.owner then return false end
  if valid(self.field)then return true end
  for _,n in ipairs(self.fields or{})do if valid(n)and(n:HasKeyboardFocus()or n:HasUserFocus(self.controller))then return true end end
  return false
 end
 function I:apply(centre)
  local w,c=self.owner,self.controller;if not valid(w)or not valid(c)then return end
  if(ctx.quiesced and ctx.quiesced())or(UE.loadingCover51 and UE.loadingCover51.at)or(UE.waystones83 and UE.waystones83.busy)then return end
  if UE.nativeMap23 or(UE.nativeInputG4 and UE.nativeInputG4:blocksMenu())then return false end

  if U.nativeInputOwner and U.nativeInputOwner(c,not centre)then return false end
  c.bShowMouseCursor=true
  if self.menu313 then
   
   if not self.lock313 then
    c:SetIgnoreMoveInput(true);c:SetIgnoreLookInput(true);self.lock313=true
   end
  else
   c:ResetIgnoreMoveInput();c:ResetIgnoreLookInput();c:SetIgnoreMoveInput(true);c:SetIgnoreLookInput(true)
  end
  w.bIsFocusable=true
  ctx.log('MC44_INPUT_WRITE mode=GameAndUI source=owned-open serial='..self.serial..' at='..os.clock())
  library():SetInputMode_GameAndUIEx(c,w,0,false,false)
  w:SetUserFocus(c);w:SetKeyboardFocus()
  if centre then local size=UE.Object('/Script/UMG.Default__WidgetLayoutLibrary'):GetViewportSize(c);c:SetMouseLocation(math.floor(size.X/2),math.floor(size.Y/2))end
  return true
 end
 function U:ownInput(env,w,fields,menu313)
  if not valid(w)or not valid(env.controller)then return end
  if I.owner and I.owner~=w then I:reset('replaced-owner')end
  I:resume43();I.released44=nil;I.menu313=menu313

  if not w:IsInViewport()then w:AddToViewport(200);w:SetVisibility(0);w:SetRenderOpacity(1)end
  if w:IsA(UE.Object('/Script/CommonUI.CommonActivatableWidget'))and not w:IsActivated()then w:ActivateWidget()end
  I.serial=I.serial+1;I.owner=w;I.controller=env.controller;I.field=nil;I.fields={};for _,n in pairs(fields or{})do if valid(n)then I.fields[#I.fields+1]=n end end;I.opens=I.opens+1;I.untilAt=os.clock()+.4;I.nextAt=0;I.lostAt52=nil;I.repairAt52=nil
  I:apply(true);ctx.log('MC57_INPUT_OPEN serial='..I.serial..' cursor=true focus=true centred=true')
 end
 function U:releaseInput(w,direct)
  if not w or I.owner==w then I:reset('screen-close',direct)end
 end
 function U:focusField(env,n)
  if not valid(I.owner)or not valid(I.controller)or I.controller:GetAddress()~=env.controller:GetAddress()or not valid(n)then return end
  if(ctx.quiesced and ctx.quiesced())or(UE.loadingCover51 and UE.loadingCover51.at)or(UE.waystones83 and UE.waystones83.busy)then return end
  if UE.nativeMap23 or(UE.nativeInputG4 and UE.nativeInputG4:blocksMenu())then return end

  if not I:apply(false)then return end
  library():SetInputMode_UIOnlyEx(env.controller,n,0,false)
  ctx.log('MC48_INPUT_WRITE mode=UIOnly source=text-open serial='..I.serial)
  n:SetUserFocus(env.controller);n:SetKeyboardFocus();I.field=n
  ctx.log('MC57_TEXT_FOCUS gameplay_blocked=true')
 end
 function U:clearField()
  I.field=nil;I:apply(false)
 end
 function U:editing()return I:editing()end
 T.frame('ui-input-owner',function()
  local w,c=I.owner,I.controller;if not w then I:release44();return end

  if valid(w)and valid(c)and(UE.nativeMap23 or(UE.nativeInputG4 and UE.nativeInputG4:blocksMenu())or(U.nativeInputOwner and U.nativeInputOwner(c)))then
   if not I.suspended43 then
    I.suspended43={widget=w,address=w:GetAddress(),name=w:GetFullName(),opacity=w:GetRenderOpacity(),visibility=w:GetVisibility()}
    w:SetRenderOpacity(0);w:SetVisibility(3)
   end
   return
  end
  if I.suspended43 then I:resume43();I:apply(false)end
  if not valid(w)or not valid(c)or not w:IsInViewport()or w:GetRenderOpacity()==0 or w:GetVisibility()==1 or w:GetVisibility()==2 then
   I:reset('watchdog-closed-owner');I.repairs=I.repairs+1
   if U.recoverInputZ1 then U.recoverInputZ1('closed-owner')end
   return
  end
  if I:editing()then
   if valid(I.field)and(not I.field:HasKeyboardFocus()or not c.bShowMouseCursor or not c:IsLookInputIgnored())then
    if I:apply(false)then library():SetInputMode_UIOnlyEx(c,I.field,0,false);I.field:SetUserFocus(c);I.field:SetKeyboardFocus()end
   end
   return
  end
  local now=os.clock();if now<(I.nextAt or 0)then return end;I.nextAt=now+.1

  local focused=w:HasUserFocus(c)or w:HasUserFocusedDescendants(c)
  if focused and c.bShowMouseCursor then I.lostAt52=nil;I.repairAt52=nil;return end
  if now<(I.repairAt52 or 0)then return end
  local first=I.lostAt52==nil;I.lostAt52=I.lostAt52 or now
  I.repairAt52=now+(first and.25 or 1)
  if I:apply(false)then I.repairs=I.repairs+1 end
 end)
 T.onEpoch('ui-input-owner',function()I.lock313=nil;I.menu313=nil;I.owner=nil;I.controller=nil;I.fields=nil;I.field=nil;I.suspended43=nil;I.released44=nil;I.lostAt52=nil;I.repairAt52=nil;I.serial=I.serial+1 end)
end
