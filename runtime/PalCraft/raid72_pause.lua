-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,T,R,chat)
 local UE,V=ctx.UE,ctx.valid
 local P={};local recovery
 local function same(snapshot)
  return T.epoch==snapshot.epoch and V(snapshot.world)and V(snapshot.actor)
   and snapshot.actor:GetAddress()==snapshot.actorAddress
 end
 local adapter={log=ctx.log}
 local function reveal(s)
  for _,part in ipairs(s.hiddenParts or {}) do
   if V(part.node) then part.node:SetVisibility(part.visible,false) end
  end
  s.hiddenParts=nil
 end
 function adapter.schedule(ms,fn)
  if type(ExecuteInGameThreadWithDelay)=='function'then return ExecuteInGameThreadWithDelay(ms,fn)end
  if type(LoopInGameThreadWithDelay)~='function'then return nil end
  return LoopInGameThreadWithDelay(ms,function()fn();return true end)
 end
 function adapter.enter(s)
  local r=ctx.createUI(s.env,'WBP_MCBase');s.widget=r.widget
  assert(V(s.widget),'pause overlay unavailable')
  local U=ctx.uiKit;local ns=r.nodes or ctx.uiWidgets(s.widget);local _,unit=U:metrics(s.env)

  s.originalNodes={};local seen={};local root=ns.CanvasPanel_0;local rootId=V(root)and root:GetAddress()or nil
  for _,node in pairs(ns)do
   if V(node)and node:GetAddress()~=rootId then
    local id=node:GetAddress()
    if not seen[id]then seen[id]=true;s.originalNodes[#s.originalNodes+1]={node=node,visibility=node:GetVisibility()};node:SetVisibility(1)end
   end
  end
  local view=dofile(ctx.base..'/ui67_view.lua')(ctx,U,ns,unit)
  local shade=view:fill('RaidPauseShade',-2000,-2000,4000,4000,'000000');U:fill(shade,'000000',.5);shade:SetVisibility(0)
  local _,_,dpi,size=U:metrics(s.env)
  local screenHeight=size and size.Y/(unit*dpi) or 240
  local ko=U.language57 and U.language57.lang=='ko'
  local labels=ko and {'게임으로','발전 과제','통계','피드백 보내기','버그 제보하기','설정...','LAN 서버 열기','저장하고 나가기'}
   or {'Back to Game','Advancements','Statistics','Give Feedback','Report Bugs','Options...','Open to LAN','Save and Quit to Title'}
  local y=8-screenHeight/4
  local buttons={{-100,y,200},{-100,y+24,98},{2,y+24,98},{-100,y+48,98},{2,y+48,98},
   {-100,y+72,98},{2,y+72,98},{-100,y+96,200}}
  s.title=view:text('RaidPauseTitle',-100,40-screenHeight/2,200,ko and '게임 메뉴' or 'Game Menu',false,nil,1,1)
  s.shardLabel=view:text('RaidPauseFlyingLabel',0,0,100,ko and '게임으' or 'Back to',false,nil,1,1)
  s.shardLabel.Slot:SetZOrder(97);s.shardLabel:SetVisibility(1)
  s.shade=shade;s.unit=unit;s.illusionButtons={}
  s.film={};s.nodes=ns;s.screenHeight=screenHeight;s.screenWidth=size and size.X/(unit*dpi) or screenHeight*16/9
  for i,label in ipairs(labels)do
   local b=buttons[i];local name='RaidPauseButton'..i
   view:button(name,b[1],b[2],b[3],label,nil,false,false,20)
   local row={box=b,node=ns['S67_'..name],text=ns['S67_'..name..'Text'],label=label,pieces={}}
   for j=1,2 do
    local piece=view:sprite(name..'Shard'..j,b[1],b[2],b[3]/2,20,'T_MC_UI_widget_button')
    piece:SetVisibility(1);row.pieces[j]=piece
   end
   s.illusionButtons[i]=row
  end
  view:finish()
  assert(not U.input57.owner,'another screen owns input')
  UE.raid85Dismiss=nil;UE.raid72PauseActive=true;U:ownInput(s.env,s.widget,{})
  assert(U.input57.owner==s.widget,'pause input lease unavailable')
  UE.Object('/Script/UMG.Default__WidgetBlueprintLibrary'):SetInputMode_UIOnlyEx(s.controller,s.widget,0,false)
  s.widget:SetUserFocus(s.controller);s.widget:SetKeyboardFocus()
  s.hiddenParts={}
  for _,part in pairs(s.presentation)do
   if V(part) then
    s.hiddenParts[#s.hiddenParts+1]={node=part,visible=part:IsVisible()}
    part:SetVisibility(false,false)
   end
  end
  s.actor.CustomTimeDilation=s.actorDilation*10000
  UE.Object('/Script/Engine.Default__GameplayStatics'):SetGlobalTimeDilation(s.world,.0001)
  ctx.log('MC72_PAUSE start independent_timeout_ms=6000')
 end
 function adapter.restore(part,s,why)
  if part=='time'then
   if T.epoch~=s.epoch then P.pendingTime=s.worldDilation;return end
   if V(s.world)then
    local g=UE.Object('/Script/Engine.Default__GameplayStatics')
    if math.abs(g:GetGlobalTimeDilation(s.world)-.0001)<.00001 then g:SetGlobalTimeDilation(s.world,s.worldDilation)end
   end
  elseif part=='actor'then
   if same(s)then s.actor.CustomTimeDilation=s.actorDilation;reveal(s) end
  elseif part=='input'then
   UE.raid85Dismiss=nil;UE.raid72PauseActive=nil
   if T.epoch==s.epoch and ctx.uiKit.input57.owner==s.widget then
    local U=ctx.uiKit;U:releaseInput(s.widget)

    local I=U.input57;local pending=I.released44
    if pending and not I.owner and V(s.controller)and pending.controller==s.controller
      and not UE.nativeMap23 and not(UE.nativeInputG4 and UE.nativeInputG4:blocksMenu())
      and not(U.nativeInputOwner and U.nativeInputOwner(s.controller,true))then
     s.controller:ResetIgnoreMoveInput();s.controller:ResetIgnoreLookInput();s.controller.bShowMouseCursor=false
     UE.Object('/Script/UMG.Default__WidgetBlueprintLibrary'):SetInputMode_GameOnly(s.controller,true);I.released44=nil
    end
   end
  elseif part=='overlay'then
   if why~='normal' then s.raid.gazeUntil=nil end
   if T.epoch==s.epoch and V(s.widget)then
    if V(s.bust)then s.bust:SetVisibility(1)end
    if V(s.shardLabel)then s.shardLabel:SetVisibility(1)end
    for _,button in ipairs(s.illusionButtons or {})do
     for _,piece in ipairs(button.pieces)do if V(piece)then piece:SetVisibility(1)end end
     if V(button.node) then button.node:SetVisibility(1);button.text:SetVisibility(1) end
    end
    for _,row in ipairs(s.originalNodes or{})do if V(row.node)then row.node:SetVisibility(row.visibility)end end
    s.widget:SetRenderOpacity(0);s.widget:RemoveFromParent()
   end
  end
 end
 recovery=dofile(ctx.base..'/raid72_pause_recovery.lua')(adapter)
 function P:start(e,s,now,target)
  if s.pause72Done or recovery.active or not ctx.uiKit or not ctx.createUI then return false end
  local input=ctx.uiKit.input57
  if not input or input.owner or input.released44 then return false end
  if UE.nativeMap23 or(UE.nativeInputG4 and UE.nativeInputG4:blocksMenu())
    or(ctx.uiKit.nativeInputOwner and ctx.uiKit.nativeInputOwner(e.controller,true))then return false end
  local probe=R:motionProbe(e,s,target);if not probe then return false end
  local p=e.player:K2_GetActorLocation();local yaw=math.rad(e.controller.PlayerCameraManager:GetCameraRotation().Yaw)
  local point
  for _,offset in ipairs({0,.28,-.28}) do
   local q={X=p.X+550*math.cos(yaw+offset),Y=p.Y+550*math.sin(yaw+offset),Z=p.Z}
   local floor=probe.floor(q)
   if floor then
    q.Z=floor+s.actor.CapsuleComponent:GetScaledCapsuleHalfHeight()+4
    if probe.inBounds(q) and probe.capsuleClear(q) and (not probe.lineOfSight or probe.lineOfSight(q,p)) then point=q;break end
   end
  end
  if not point then return false end
  local g=UE.Object('/Script/Engine.Default__GameplayStatics')
  local original=g:GetGlobalTimeDilation(e.world);local actorOriginal=s.actor.CustomTimeDilation
  if type(original)~='number'or original<=.001 or type(actorOriginal)~='number'or actorOriginal<=0 then return false end
  local snapshot={raid=s,epoch=T.epoch,world=e.world,env=e,actor=s.actor,actorAddress=s.actor:GetAddress(),controller=e.controller,
   worldDilation=original,actorDilation=actorOriginal,point=point,started=now,presentation={s.mesh,s.weapon,s.shield}}
  local ok,reason=recovery:start(snapshot)
  if not ok then ctx.log('MC72_PAUSE rejected '..tostring(reason));return false end
  s.pause72Done=true;self.snapshot=snapshot;chat:push('pause',now);return true
 end
 function P:tick(s,e,now)
  local snap=self.snapshot;if not snap or not recovery.active then self.snapshot=nil;return false end
  if not same(snap)or e.status~='alive'or s.actor.CharacterParameterComponent:IsDead()then recovery:finish('invalid');self.snapshot=nil;return false end
  local elapsed=now-snap.started
  local wallFrame=math.floor(elapsed*30+.00001)
  
  local frame=wallFrame-math.min(15,math.max(0,wallFrame-19))
  if frame~=snap.menuTick then
   snap.menuTick=frame
   local U=ctx.uiKit
   
   if frame>=12 then
    snap.title:SetRenderOpacity(0)
    snap.shade:SetRenderOpacity(math.max(0,1-(frame-12)/20))
    if not snap.cracked then
     snap.cracked=true
     if frame<22 and ctx.sound then ctx.sound:play('block.wood.break',snap.point,.85,e)end
    end
    for i,row in ipairs(snap.illusionButtons)do
     if not row.split then
      row.node:SetVisibility(1);row.text:SetVisibility(1);row.split=true
     end
     if not row.finished then
      local x,y,width=table.unpack(row.box)
      local flight=math.min(1,(frame-12)/27)
      for j,piece in ipairs(row.pieces)do
       local sign=j==1 and -1 or 1
       if i==1 and j==1 and frame>=22 and frame<=35 then
        
        local u=(frame-22)/13
        local span=snap.screenWidth*(.25+1.18*math.sin(math.pi*u))
        U:position(piece,snap.screenWidth*(u-.5)*2.5-span/2,-span*.18,span,span*.36,snap.unit)
        piece.Slot:SetZOrder(96);piece:SetRenderTransformAngle(-18+24*u);piece:SetRenderOpacity(1);piece:SetVisibility(3)
        local label=snap.shardLabel
        U:textStyle(label,snap.unit*math.max(1,span/95),false)
        U:position(label,snap.screenWidth*(u-.5)*2.5-span/2,-span*.065,span,span*.21,snap.unit)
        label:SetRenderTransformAngle(-18+24*u);label:SetVisibility(3)
       elseif flight<1 then
        local dx=sign*(16+snap.screenWidth*.52*flight)+(i%3-1)*8
        local dy=-(22+(i%3)*15)*flight+86*flight*flight
        U:position(piece,x+(j-1)*width/2+dx,y+dy,width/2,20,snap.unit)
        piece:SetRenderTransformAngle(sign*(12+(30+i*5)*flight));piece:SetRenderOpacity(1-flight);piece:SetVisibility(3)
       else piece:SetVisibility(1)end
      end
      row.finished=flight>=1
     end
    end
    if frame>35 then snap.shardLabel:SetVisibility(1)end
    if frame<29 then
     if not V(snap.bust)then snap.bust=U:makeNode(snap.nodes,'Raid95Bust','Image');snap.bust.Slot:SetZOrder(88)end
     local span=snap.screenHeight*(1.11+.13*math.min(1,(frame-12)/2))
     U:position(snap.bust,-span*.5,-span*.61,span,span,snap.unit)
     R:film(snap.film,snap.bust,'Bust',(frame-12)/16);snap.bust:SetVisibility(3)
    elseif V(snap.bust)then snap.bust:SetVisibility(1)end
   end
  end
  if frame<12 and ctx.UE.FindOrAddFName then
   local lib=UE.Object('/Script/UMG.Default__WidgetLayoutLibrary')
   local mouse=lib:GetMousePositionOnViewport(e.player);local dims=lib:GetViewportSize(e.player)
   local dpi=lib:GetViewportScale(e.player);local back=snap.illusionButtons[1].box
   local x=(mouse.X-dims.X/(2*dpi))/snap.unit;local y=(mouse.Y-dims.Y/(2*dpi))/snap.unit
   local down=e.controller:IsInputKeyDown({KeyName=UE.FindOrAddFName('LeftMouseButton')})
   if down and snap.mouseDown==false and x>=back[1] and x<back[1]+back[3] and y>=back[2] and y<back[2]+20 then UE.raid85Dismiss=true end
   snap.mouseDown=down
  end
  if frame>=12 and not snap.moved then
   snap.moved=true;local p=e.player:K2_GetActorLocation();local q=snap.point
   local yaw=math.deg(math.atan(p.Y-q.Y,p.X-q.X))
   local sky={X=q.X,Y=q.Y,Z=q.Z};local probe=R:motionProbe(e,s,e.player)
   if probe and probe.inBounds(sky) and probe.capsuleClear(sky) and (not probe.lineOfSight or probe.lineOfSight(sky,p)) and s.actor:K2_TeleportTo(sky,{Pitch=0,Yaw=yaw,Roll=0})then
    s.ground={X=q.X,Y=q.Y,Z=q.Z};s.sky=sky;s.ascentFrom={X=q.X,Y=q.Y,Z=q.Z};snap.revealed=true;ctx.log('MC72_PAUSE reveal')
   else ctx.log('MC72_PAUSE teleport_rejected')end
  end
  if frame>=54 or UE.raid85Dismiss then
   s.timeline.landedDuringPause=snap.revealed or nil
   recovery:finish('normal');s.timeline.phaseAt=snap.revealed and now-(s.timeline.darkSeconds or 3) or s.timeline.phaseAt+elapsed;self.snapshot=nil;return false
  end
  if frame>=29 then
   if snap.hiddenParts then reveal(snap) end
   if snap.revealed and not snap.eyeNodes then snap.eyeNodes={};s.gazeUntil=now+2.1 end
   if s.gazeUntil and snap.eyeTick~=frame then
    snap.eyeTick=frame
    R:pauseEyes(s,e,snap.nodes,ctx.uiKit,snap.unit,snap.eyeNodes,now)
   end
   if snap.revealed and s.pose and snap.poseTick~=frame then
    snap.poseTick=frame
    local t=math.max(0,math.min(1,(frame-34)/17));t=t*t*(3-2*t)
    local cam=e.controller.PlayerCameraManager:GetCameraLocation();local q=s.sky
    local yaw=math.atan(cam.Y-q.Y,cam.X-q.X)-math.rad(s.actor:K2_GetActorRotation().Yaw)
    yaw=math.atan(math.sin(yaw),math.cos(yaw))
    local coil=1-t
    s.pose:tick({mode='idle',held=false,dt=0,yaw=t*yaw,overrides={
     head={x=.38*coil-.08*t,z=.20*coil},body={x=.88*coil,y=-.28*coil},
     rarm={x=-.32*coil-.10,z=.16*coil},larm={x=-.94*coil-.10,z=-.78*coil},rleg={x=-.63*coil},lleg={x=.30*coil}}})
   end
  end
  return true
 end
 function P:finish(why)recovery:finish(why);self.snapshot=nil end
 function P:forget()
  local snap=self.snapshot;if snap then self.pendingTime=snap.worldDilation end
  UE.raid72PauseActive=nil;self.snapshot=nil
 end
 function P:recover(e)
  if self.pendingTime==nil then return end
  local g=UE.Object('/Script/Engine.Default__GameplayStatics')
  if math.abs(g:GetGlobalTimeDilation(e.world)-.0001)<.00001 then g:SetGlobalTimeDilation(e.world,self.pendingTime)end
  self.pendingTime=nil
 end
 return P
end
