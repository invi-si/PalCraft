-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,asset,component,tf,M)
 local UE,V=ctx.UE,ctx.valid
 local C={}
 local ball='/Game/Pal/Model/Weapon/PalSphere/PalSphere_001/SK_Weapon_PalSphere_001'
 local widget='/Game/Pal/Blueprint/UI/UserInterface/InGame/GetReticle/WBP_PalGetReticle.WBP_PalGetReticle_C'
 local function copy(p)return {X=p.X,Y=p.Y,Z=p.Z}end
 local function distance(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)end
 local function mix(a,b,t)return {X=a.X+(b.X-a.X)*t,Y=a.Y+(b.Y-a.Y)*t,Z=a.Z+(b.Z-a.Z)*t}end
 local function same(a,b)return V(a) and V(b) and a:GetAddress()==b:GetAddress()end
 local function identity(a)return tostring(a:GetAddress())..':'..a:GetFullName()end
 local function summoned(e)
  local h=e.controller.BP_OtomoPalHolderComponent
  return V(h) and h:TryGetSpawnedOtomo() or nil
 end
 local function visibleLine(e,s,target,a,b)
  local hit={};local c={R=0,G=0,B=0,A=0}
  return not _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,a,b,0,false,{s.actor,target},0,hit,true,c,c,0)
 end
 local function effect(e,path,point)
  local lib=UE.Object('/Script/Niagara.Default__NiagaraFunctionLibrary')
  return lib:SpawnSystemAtLocation(e.player,asset(path..'.'..path:match('[^/]+$')),point,{Pitch=0,Yaw=0,Roll=0},{X=1,Y=1,Z=1},true,true,0,false)
 end
 local function sound(e,key,point)
  local path='/Game/Pal/Sound/Events/SE/Weapon/Sphere/AKE_Player_'..key
  UE.Object('/Script/AkAudio.Default__AkGameplayStatics'):PostEventAtLocation(asset(path..'.AKE_Player_'..key),point,{Pitch=0,Yaw=0,Roll=0},e.player)
 end
 local function optional(s,tag,fn,...)
  local ok,err=pcall(fn,...)
  if not ok and not s[tag] then s[tag]=true;ctx.log('MC98 '..tag..' '..tostring(err))end
 end
 local function place(s,p,angle,scale)
  _G.MC_OUT_K('K2_SetWorldTransform',s.sphereMesh,tf(p,M.axis(1,0,0,angle or 0),{X=scale,Y=scale,Z=scale}),false,{},true)
 end
 function C:finish(s)
  local j=s.capture98;s.capture98=nil
  if j then
   
   if j.locked and V(j.controller)then pcall(j.controller.SetIgnoreMoveInput,j.controller,false);j.locked=nil end
   if j.mode and V(j.move) and j.move.MovementMode==0 then pcall(j.move.SetMovementMode,j.move,j.mode,j.customMode)end
   for _,a in ipairs(j.hidden or {})do if V(a)then pcall(a.SetActorHiddenInGame,a,false)end end
   if V(j.widget)then pcall(j.widget.RemoveFromParent,j.widget)end
  end
  if V(s.sphereMesh)then s.sphereMesh:SetVisibility(false,false)end
 end

 function C:forget(s)
  local j=s.capture98
  if j and j.restore then self.pending=j.restore end
  s.capture98=nil
 end
 function C:recover(e)
  local r=self.pending;self.pending=nil
  if r.locked and identity(e.controller)==r.controller and e.controller:IsMoveInputIgnored() then e.controller:SetIgnoreMoveInput(false)end
  if identity(e.player)~=r.player then return end
  local move=e.player.CharacterMovement
  if V(move) and r.mode and move.MovementMode==0 then move:SetMovementMode(r.mode,r.customMode)end
  local function show(a)if V(a) and r.hidden[identity(a)] and a.bHidden then a:SetActorHiddenInGame(false)end end
  show(e.player)
  local children={};_G.MC_OUT_K('GetAttachedActors',e.player,children,true,true)
  for _,raw in ipairs(children)do local ok,a=pcall(function()return raw:get()end);show(ok and a or raw)end
 end
 function C:begin(s,e,now)
  if not ctx.gameplayInput(e)then return end
  local hand=copy(s.mesh:GetSocketLocation(s.pose.fn.hand_r))
  local target=e.player;local pal=summoned(e)
  local riding=e.controller:IsRiding()
  if (riding or not s.lastPalThrow) and V(pal) and not pal.bHidden and not pal.CharacterParameterComponent:IsDead() then
   local p=pal:K2_GetActorLocation()
   if distance(hand,p)<=1500 and visibleLine(e,s,pal,hand,p) then target=pal end
  end
  local toPal=not same(target,e.player)
  if riding and not toPal then return end
  local j={target=target,toPal=toPal,player=e.player,controller=e.controller,epoch=ctx.epoch(),stage='windup',start=now}
  s.capture98=j;s.lastPalThrow=toPal
  if not V(s.sphereMesh)then
   local mesh=component(s.actor,'SkeletalMeshComponent',s.actor.CapsuleComponent)
   s.sphereMesh=mesh;mesh:SetVisibility(false,false)
   mesh:SetSkinnedAssetAndUpdate(asset(ball..'.SK_Weapon_PalSphere_001'),true)
  end
  place(s,hand,0,2.5);s.sphereMesh:SetVisibility(true,false)
 end
 function C.pose(age)
  local coil=math.min(1,age/.48);local release=math.max(0,math.min(1,(age-.48)/.22))
  local rest=math.max(0,1-math.max(0,age-.70)/.45)
  return {rarm={x=(-2.55*coil+1.55*release)*rest,y=(-.40*coil+.75*release)*rest,z=.35*coil*rest},
          body={y=(-.32*coil+.60*release)*rest},larm={x=-.55*coil*rest}}
 end
 local function validate(j,e)
  if not same(j.player,e.player) or j.epoch~=ctx.epoch() or not V(j.target) or j.target.CharacterParameterComponent:IsDead() then return false end
  return not j.toPal or same(summoned(e),j.target) and not j.target.bHidden
 end
 local function transferPal(e,pal)
  local party,box=ctx.phaseD().extra:containers(e)
  local source
  for i=0,party:Num()-1 do
   local slot=party:Get(i);local h=slot:GetHandle()
   if V(h) and same(h:TryGetIndividualActor(),pal) then source=slot;break end
  end
  if not source or source:IsLocked() then return false end
  local dest=box:FindEmptySlot()
  if V(dest) and dest:IsEmpty() and not dest:IsLocked() then
    local function id(slot)
     local src=slot:GetSlotId();local g=src.ContainerId.ID
     return {ContainerId={ID={A=g.A,B=g.B,C=g.C,D=g.D}},SlotIndex=src.SlotIndex}
    end
    local net=UE.Object('/Script/Pal.Default__PalUtility'):GetNetworkTransmitterByPlayerCharacter(e.player):GetCharacterContainer()
    
    local handle=source:GetHandle()
    local destination=id(dest)
    net:RequestMoveToPalBox_ToServer_Rep(id(source),destination.ContainerId,math.floor(destination.SlotIndex/30))
    return {handle=handle,source=source,box=box,slot=destination.SlotIndex}
  end
  return false
 end
 local function ring(s,j,e,p)
  local class=UE.Object(widget)
  if not V(class)then
   local lib=UE.GetKismetSystemLibrary()
   class=UE.Native109(lib,'LoadClassAsset_Blocking',lib:Conv_SoftClassPathToSoftClassRef(lib:MakeSoftClassPath(widget)))
  end
  assert(V(class),'native capture ring unavailable')
  local lib=UE.Object('/Script/UMG.Default__WidgetBlueprintLibrary')
  local w=lib:Create(e.player,class,e.controller);assert(V(w),'create native capture ring');j.widget=w

  local canvas=s.popupCanvas and s.popupCanvas.ns.CanvasPanel_0
  if not V(canvas) then
   local host=ctx.phaseD().features.nativeCapture
   canvas=V(host) and host.Canvas_Root
  end
  assert(V(canvas),'capture ring canvas unavailable')
  local slot=canvas:AddChildToCanvas(w)
  slot:SetAnchors({Minimum={X=0,Y=0},Maximum={X=0,Y=0}});slot:SetAlignment({X=0,Y=0});slot:SetZOrder(96)
  w:SetVisibility(3);w:SetWorldLocation(p);w:AnmEvent_OpenSecondStep()
  w['Update Position'](w)
 end
 local function holdPlayer(s,j,e,p,now)
  ring(s,j,e,p)
  local function timeout()
   if s.capture98==j and ctx.epoch()==j.epoch then C:finish(s)end
   return true
  end
  if type(ExecuteInGameThreadWithDelay)=='function'then ExecuteInGameThreadWithDelay(6000,timeout)
  elseif type(LoopInGameThreadWithDelay)=='function'then LoopInGameThreadWithDelay(6000,timeout)
  else error('independent capture cleanup unavailable')end
  j.hidden={};j.restore={player=identity(e.player),controller=identity(e.controller),hidden={}}
  local function hide(a)
   if V(a) and not a.bHidden then j.hidden[#j.hidden+1]=a;j.restore.hidden[identity(a)]=true;a:SetActorHiddenInGame(true)end
  end
  local children={};_G.MC_OUT_K('GetAttachedActors',e.player,children,true,true)
  for _,raw in ipairs(children) do
   local ok,a=pcall(function()return raw:get()end);a=ok and a or raw
   if V(a) and not a:IsA(UE.Object('/Script/Pal.PalCharacter')) then hide(a)end
  end
  hide(e.player)
  j.locked=true;e.controller:SetIgnoreMoveInput(true)
  j.restore.locked=true
  j.move=e.player.CharacterMovement;j.mode=j.move.MovementMode;j.customMode=j.move.CustomMovementMode
  j.restore.mode=j.mode;j.restore.customMode=j.customMode
  j.move:StopMovementImmediately();j.move:SetMovementMode(0,0)
  
  s.captureMarks=math.min(6,(s.captureMarks or 0)+1)
  j.rng=1+math.floor(now*1000)%2147483646;j.nextDigit=now;j.rate=0
  j.stage='judge';j.hitAt=now;j.anchor=copy(p);j.shakes=0
 end
 function C:tick(s,e,now)
  local j=s.capture98
  if not j or not validate(j,e) or e.controller.bShowMouseCursor then return true end
  
  if not j.locked and not ctx.gameplayInput(e) then return true end
  if j.stage=='windup' then
   local hand=copy(s.mesh:GetSocketLocation(s.pose.fn.hand_r));place(s,hand,0,2.5)
   if now-j.start<.62 then return end
   j.from=hand;j.to=copy(j.target:K2_GetActorLocation());j.travel=math.max(.36,math.min(.85,distance(hand,j.to)/1500))
   j.last=hand;j.sent=now;j.stage='flight';optional(s,'throwAudio',sound,e,'ThrowSphere',hand)
  end
  if j.stage=='flight' then
   local u=math.min(1,(now-j.sent)/j.travel);local p=mix(j.from,j.to,u);p.Z=p.Z+4*u*(1-u)*60
   if u>0 and not visibleLine(e,s,j.target,j.last,p)then return true end
   place(s,p,u*4,2.5);j.last=p
   if u<1 then return end
   local q=j.target:K2_GetActorLocation();local cap=j.target.CapsuleComponent
   if math.sqrt((q.X-p.X)^2+(q.Y-p.Y)^2)>cap:GetScaledCapsuleRadius()+15 or math.abs(q.Z-p.Z)>cap:GetScaledCapsuleHalfHeight()+12 then return true end
   if j.toPal then
    local request=transferPal(e,j.target)
    if request then
     request.untilAt=now+4;request.nextAt=now+.18;s.palbox98=request
     optional(s,'returnAudio',sound,e,'Sphere_ReturnPal',p);ctx.log('MC98 palbox request')
    end
    return true
   end
   holdPlayer(s,j,e,p,now)
   optional(s,'absorbFx',effect,e,'/Game/Pal/Effect/Weapon/Prism/NS_CaptureAbsorbToBallCenter',p)
   optional(s,'absorbAudio',sound,e,'Sphere_CaptureAbsorb',p)
  end
  if j.stage=='judge' then
   local age=now-j.hitAt;local p=copy(j.anchor);local t=math.min(1,age/.6)
   local towards=s.actor:K2_GetActorLocation();local dx,dy=towards.X-p.X,towards.Y-p.Y;local len=math.max(1,math.sqrt(dx*dx+dy*dy))
   p.X=p.X+dx/len*160*t;p.Y=p.Y+dy/len*160*t;p.Z=p.Z+95*t
   local count=age>=2.4 and 2 or age>=.6 and 1 or 0
   if count>j.shakes then
    j.shakes=count;j.widget:AnmEvent_RandomShake()
    optional(s,'judgeFx',effect,e,'/Game/Pal/Effect/Common/PalCatch/NS_PalCatch',p)
    optional(s,'shakeAudio',sound,e,'Sphere_CaptureJudge_Shake',p)
   end
   local shake=age-(count==2 and 2.4 or .6)
   local angle=shake>=0 and shake<.7 and .42*math.sin(shake/.7*math.pi*4)*(1-shake/.7) or 0
   place(s,p,angle,4);j.widget:SetWorldLocation(p)
   j.widget['Update Position'](j.widget)
   if now>=j.nextDigit then
    j.rng=(j.rng*16807)%2147483647
    j.rate=1+(j.rate+13+j.rng%73)%99
    j.nextDigit=now+.10+(j.rng%7)*.01
    j.widget:SetCaptureRateForce(j.rate/100)
    j.widget['Set Display Capture Rate Force'](j.widget,j.rate/100)
   end
   if age<3.15 then return end
   local result=s.captureMarks>=6 and 'fatal' or 'escape';self:finish(s)
   optional(s,'openFx',effect,e,'/Game/Pal/Effect/Common/PalCatch/NS_PalCatch_Open',p)
   optional(s,'resultAudio',sound,e,result=='escape' and 'Sphere_CaptureFail' or 'Sphere_CaptureSuccess',p)
   ctx.log('MC98 '..result..' marks='..(s.captureMarks or 0))
   if result=='fatal' then e.controller:SelfKillPlayer()
   else ctx.uiKit:notify('???',tostring(s.captureMarks)..' / 6')end
   return true
  end
 end
 function C:checkPalbox(s,now)
  local r=s.palbox98
  if not r or now<r.nextAt then return end
  if not V(r.box) or not V(r.source) or not V(r.handle) or now>r.untilAt then
   s.palbox98=nil;ctx.log('MC98 palbox move unconfirmed');return
  end
  r.nextAt=now+.20
  if same(r.source:GetHandle(),r.handle) then return end
  local function arrived(i)return same(r.box:Get(i):GetHandle(),r.handle)end
  local found=arrived(r.slot)
  
  local start=r.scan or 0
  if not found then
   for i=start,math.min(start+29,r.box:Num()-1)do if arrived(i)then found=true;break end end
   r.scan=(start+30)%math.max(1,r.box:Num())
  end
  if found then
   s.palbox98=nil;ctx.log('MC98 palbox confirmed')
   local ko=ctx.uiKit.language57 and ctx.uiKit.language57.lang=='ko'
   ctx.uiKit:notify('???',ko and '팰 상자로 전송되었습니다' or 'Pal returned to Palbox')
  end
 end
 return C
end
