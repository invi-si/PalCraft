-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B)
 local UE,V=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua');local M=dofile(ctx.base..'/steve_motion.lua')
 local skin=dofile(ctx.base..'/steve_skin.lua')(ctx)
 local E={state='idle'};local assets={}

 local KEYS=package.loaded['MinecraftBlocks.ending71.keys']
 if not KEYS then KEYS={at=-1};package.loaded['MinecraftBlocks.ending71.keys']=KEYS
  if RegisterKeyBindAsync and Key then for _,k in ipairs({Key.LEFT_MOUSE_BUTTON,Key.RETURN,Key.SPACE})do pcall(RegisterKeyBindAsync,k,function()KEYS.at=os.clock()end)end end
 end
 local SIZE=100;local GRID=72;local LIFT=80000
 local MUSIC='/Game/MinecraftBlocks/S_MC71_mice_on_venus.S_MC71_mice_on_venus'   
 local function log(m)ctx.log('MC71_'..m)end
 local function tf(p,q,s)return{Rotation=q or{X=0,Y=0,Z=0,W=1},Translation=p or{X=0,Y=0,Z=0},Scale3D=s or{X=1,Y=1,Z=1}}end
 local function asset(path,optional)
  if V(assets[path])then return assets[path]end
  local a=UE.Object(path)
  if not V(a)then local pkg,name=path:match('^(.*)%.([^%.]+)$');local ok,got=pcall(function()return UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(pkg),AssetName=UE.FindOrAddFName(name)})end);a=ok and got or nil end
  if not V(a)then if optional then return nil end;error('Ending asset unavailable '..path)end
  assets[path]=a;if ctx.retain then ctx.retain(a)end;return a
 end
 local function gs()return UE.Object('/Script/Engine.Default__GameplayStatics')end
 local function blockMesh(name)
  for _,d in ipairs(ctx.registry)do if d.name==name then return asset(d.variants and d.variants[1]or d.mesh)end end
  error('Ending block missing '..name)
 end
 local function spawn(env,class,p)
  local t=tf(p);local a=gs():BeginDeferredActorSpawnFromClass(env.world,UE.Object(class),t,1,nil);assert(V(a),'spawn '..class)
  a=gs():FinishSpawningActor(a,t);assert(V(a));return a
 end
 local function place(a,p,r)
  assert(_G.MC_OUT_K('K2_SetActorLocation',a,p,false,{},true),'place failed')
  if r then a:K2_SetActorRotation(r,true)end
 end
 local function lookAt(from,to)
  local dx,dy,dz=to.X-from.X,to.Y-from.Y,to.Z-from.Z
  return{Pitch=math.deg(math.atan(dz,math.sqrt(dx*dx+dy*dy))),Yaw=math.deg(math.atan(dy,dx)),Roll=0}
 end

 local PX,PY=12,36   
 local function height(x,y)
  local dx,dy=x-PX,y-PY;local h=3
  if dy<=-2 then h=h+math.max(0,math.min(4,math.floor((-1-dy)/3+.9*math.sin(x/4)+.6*math.cos(x/2.3+y/3))))end   
  if dy>=10 then h=h+math.floor((dy-10)/4)end                                          
  local edge=math.min(x,y,GRID-1-x,GRID-1-y);if edge<10 then h=h+math.floor((10-edge)/2)end   
  return h
 end
 
 local TREES={{6,4,7},{22,1,5},{26,6,5},{34,-2,5},{22,12,6},{14,14,5},{-8,10,5},{28,-16,5},{14,-12,5},{40,10,6},{-6,-6,5}}
 
 local ROUTE={{44,-14},{30,-10},{18,-6},{8,-1}}
 function E:build(env,origin)
  local a=spawn(env,'/Script/Engine.Actor',origin);a.Tags={UE.FindOrAddFName('MC71Ending')}
  local root=a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);root:SetMobility(2)
  local function ism(name)
   local c=a:AddComponentByClass(UE.Object('/Script/Engine.InstancedStaticMeshComponent'),false,tf(),false);assert(V(c))
   c:SetMobility(2);c:SetStaticMesh(blockMesh(name));pcall(function()c:SetCastShadow(false)end)   
   c:SetCollisionProfileName(UE.FindOrAddFName('BlockAll'),true);c:SetCollisionEnabled(3);return c
  end
  local grass,dirt,log_,leaves=ism('grass_block'),ism('dirt'),ism('oak_log'),ism('oak_leaves')
  local function put(c,list)if #list>0 then UE.Native109(c,'AddInstances',list,false,true)end end
  local g,d,l,f={},{},{},{}
  local function cell(x,y,z)return tf({X=x*SIZE+50,Y=y*SIZE+50,Z=z*SIZE+50})end
  for x=0,GRID-1 do for y=0,GRID-1 do
   local h=height(x,y);g[#g+1]=cell(x,y,h)
   
   local low=math.min(height(x-1,y),height(x+1,y),height(x,y-1),height(x,y+1))
   for z=math.max(0,low),h-1 do d[#d+1]=cell(x,y,z)end
  end end
  for _,t in ipairs(TREES)do local x,y,n=PX+t[1],PY+t[2],t[3];local h=height(x,y)
   for z=h+1,h+n do l[#l+1]=cell(x,y,z)end
   for dx=-2,2 do for dy=-2,2 do for dz=n-2,n-1 do if not(dx==0 and dy==0)and(math.abs(dx)<2 or math.abs(dy)<2 or dz==3)then f[#f+1]=cell(x+dx,y+dy,h+dz)end end end end
   for dx=-1,1 do for dy=-1,1 do for dz=n,n+1 do if dz==n and dx==0 and dy==0 then else if dz==n or math.abs(dx)+math.abs(dy)<2 then f[#f+1]=cell(x+dx,y+dy,h+dz)end end end end end
  end
  put(grass,g);put(dirt,d);put(log_,l);put(leaves,f)
  place(a,origin);self.scene=a
  log(string.format('SCENE_BUILT grass=%d dirt=%d logs=%d leaves=%d',#g,#d,#l,#f))
 end
 local function worldOf(origin,x,y,z)return{X=origin.X+x*SIZE+50,Y=origin.Y+y*SIZE+50,Z=origin.Z+z*SIZE}end

 function E:fog(on)
  if on then
   local o=self.origin;local env=self.env
   local ok,err=pcall(function()
    local a=spawn(env,'/Script/Engine.ExponentialHeightFog',{X=o.X+GRID*SIZE/2,Y=o.Y+GRID*SIZE/2,Z=o.Z});self.fogActor=a
    local c=a.Component;assert(V(c),'fog component')
    
    c:SetFogDensity(.6);c:SetFogHeightFalloff(.0006);c:SetStartDistance(600);c:SetFogMaxOpacity(1)
    c:SetFogInscatteringColor({R=.7,G=.88,B=1.4,A=1});pcall(function()c:SetDirectionalInscatteringColor({R=0,G=0,B=0,A=1})end)
    pcall(function()c:SetVolumetricFog(false)end)
   end)
   local cv='?';pcall(function()cv=tostring(UE.Object('/Script/Engine.Default__KismetSystemLibrary'):GetConsoleVariableIntValue('r.Fog'))end)
   log(string.format('FOG own=%s r.Fog=%s %s',tostring(ok),cv,ok and''or tostring(err):sub(1,120)))
  else
   pcall(function()if V(self.fogActor)then self.fogActor:K2_DestroyActor()end end);self.fogActor=nil
  end
 end
 
 function E:hud(on)
  if not on then
   self.hidden={}
   
   for _,w in ipairs(FindAllOf('UserWidget')or{})do
    local ok,inView=pcall(function()return V(w)and w:IsInViewport()and w:GetRenderOpacity()>0 end)
    if ok and inView and(not self.layer71 or w:GetAddress()~=self.layer71:GetAddress())then self.hidden[#self.hidden+1]={w=w,o=w:GetRenderOpacity()};w:SetRenderOpacity(0)end
   end
   log('HUD_HIDDEN count='..#self.hidden)
  else for _,h in ipairs(self.hidden or{})do if V(h.w)then h.w:SetRenderOpacity(h.o)end end;self.hidden=nil end
 end
 function E:lock(env,on)
  local c,p=env.controller,env.player
  if on then
   self.mode=p.CharacterMovement.MovementMode;c:SetIgnoreMoveInput(true);c:SetIgnoreLookInput(true)
   pcall(function()p.CharacterMovement:DisableMovement()end)
  else
   pcall(function()p.CharacterMovement:SetMovementMode(1,0)end);c:ResetIgnoreMoveInput();c:ResetIgnoreLookInput()
  end
 end
 function E:camera(env,p,r,fov)
  if not V(self.cam)then self.cam=spawn(env,'/Script/Engine.CameraActor',p);local cc=self.cam.CameraComponent;if V(cc)then cc.bConstrainAspectRatio=false end
   env.controller:SetViewTargetWithBlend(self.cam,0,0,0,false)end
  place(self.cam,p,r);if fov and V(self.cam.CameraComponent)then self.cam.CameraComponent:SetFieldOfView(fov)end
 end
 
 function E:playerLook(env)
  local body,tex
  for _,c in ipairs(FindAllOf('PoseableMeshComponent')or{})do
   local ok=pcall(function()
    if V(c)and c:GetOwner():GetAddress()==env.player:GetAddress()then
     local a=c.SkinnedAsset;if not V(a)then a=c.SkeletalMesh end
     if V(a)and a:GetFullName():find('SK_MC27',1,true)and a:GetFullName():find('Body',1,true)then
      body=a;local m=c:GetMaterial(0);if V(m)then tex=m:K2_GetTextureParameterValue(UE.FindOrAddFName('SkinTexture'))end
     end
    end end)
   if body then break end
  end
  return body,tex
 end
 function E:avatar(env,p,yaw,body,tex)
  local a=spawn(env,'/Script/Engine.Actor',p);a.Tags={UE.FindOrAddFName('MC71Steve')}
  local root=a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);root:SetMobility(2)
  local mesh=a:AddComponentByClass(UE.Object('/Script/Engine.PoseableMeshComponent'),false,tf(),false);mesh:SetCollisionEnabled(0)
  pcall(function()mesh:SetCastShadow(false)end)   
  mesh:SetSkinnedAssetAndUpdate(V(body)and body or asset('/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody'),true)
  _G.MC_OUT_K('K2_SetRelativeRotation',mesh,{Pitch=0,Yaw=-90,Roll=0},false,{},true)
  if not V(tex)then tex=UE.texRuntime:load('textures/entity/player/wide/steve.png',nil)end;skin.apply(mesh,tex,asset,nil)
  local pose=dofile(ctx.base..'/alex_pose.lua')(ctx);pose:bind(mesh);pose:tick(0,0)
  place(a,p,{Pitch=0,Yaw=yaw,Roll=0});return{actor=a,pose=pose,p={X=p.X,Y=p.Y,Z=p.Z},yaw=yaw}
 end
 function E:steve(env,p,yaw)self.npc=self:avatar(env,p,yaw)end
 
 function E:walk(dt,target,speed,lookYaw)
  local n=self.npc;local dx,dy=target.X-n.p.X,target.Y-n.p.Y;local dist=math.sqrt(dx*dx+dy*dy)
  local step=math.min(dist,speed*dt);local want=math.deg(math.atan(dy,dx))
  local turn=((want-n.yaw+180)%360)-180;n.yaw=n.yaw+math.max(-120*dt,math.min(120*dt,turn))
  if dist>1 then n.p.X=n.p.X+dx/dist*step;n.p.Y=n.p.Y+dy/dist*step end
  local o=self.origin;local gz=o.Z+(height(math.floor((n.p.X-o.X)/SIZE),math.floor((n.p.Y-o.Y)/SIZE))+1)*SIZE
  n.p.Z=n.p.Z+math.max(-500*dt,math.min(500*dt,gz-n.p.Z))   
  place(n.actor,n.p,{Pitch=0,Yaw=n.yaw,Roll=0});n.pose:tick(lookYaw or 0,0,{speed=dist>1 and speed or 0})
  return dist<=8
 end
 
 function E:pickSide()
  local n,o=self.npc,self.origin;local ax,ay=n.p.X-self.eye.X,n.p.Y-self.eye.Y;local al=math.sqrt(ax*ax+ay*ay);ax,ay=ax/al,ay/al
  local mid={X=(self.eye.X+n.p.X)/2,Y=(self.eye.Y+n.p.Y)/2,Z=self.eye.Z-40}
  local best,score=1,-1e9
  for _,sg in ipairs({1,-1})do local worst=1e9
   for k=0,10 do local e=k/10;local d,up=self:dolly(e);local px,py,pz=mid.X-ay*sg*d,mid.Y+ax*sg*d,mid.Z+up
    for _,t in ipairs(TREES)do local tp=worldOf(o,PX+t[1],PY+t[2],0);worst=math.min(worst,math.sqrt((tp.X-px)^2+(tp.Y-py)^2))end
    local cx,cy=math.floor((px-o.X)/SIZE),math.floor((py-o.Y)/SIZE)
    if cx>=0 and cy>=0 and cx<GRID and cy<GRID then worst=math.min(worst,pz-(o.Z+(height(cx,cy)+1)*SIZE))end
   end
   if worst>score then score,best=worst,sg end
  end
  self.side=best;log(string.format('SIDE sign=%d clearance_cm=%.0f',best,score))
 end
 
 function E:dolly(e)return 300+e*1300,20+e*600 end
 local VIEW={Pitch=-3,Yaw=0,Roll=0}
 function E:start(env,reason)
  if self.state~='idle'then return false end
  local ok,err=pcall(function()
   self.env=env;self.reason=reason;self.landing=env.player:K2_GetActorLocation();self.landingRot=env.controller:GetControlRotation()
   local o={X=self.landing.X-GRID*SIZE/2,Y=self.landing.Y-GRID*SIZE/2,Z=self.landing.Z+LIFT};self.origin=o
   self:black(env,true);self:build(env,o);self:fog(true);self:hud(false);self:lock(env,true);env.controller.bShowMouseCursor=false
   pcall(function()UE.Object('/Script/UMG.Default__WidgetBlueprintLibrary'):SetInputMode_GameOnly(env.controller,true)end)
   
   local px,py=PX,PY;local pz=height(px,py)+1
   self.eye={X=o.X+px*SIZE+50,Y=o.Y+py*SIZE+50,Z=o.Z+pz*SIZE+165}

   local body,tex=self:playerLook(env);log('AVATAR skin='..tostring(V(tex))..' body='..tostring(V(body)and body:GetFName():ToString()))
   self.me=self:avatar(env,{X=self.eye.X,Y=self.eye.Y,Z=o.Z+pz*SIZE},0,body,tex);self.me.actor:SetActorHiddenInGame(true)
   
   self:camera(env,self.eye,VIEW,80)
   self.state='landing';self.t0=os.clock();self.last=os.clock()
  end)
  if not ok then log('START_FAILED '..tostring(err):sub(1,200));self:finish(true);return false end
  log('START reason='..tostring(reason))
  if not self.loop then self.loop=true;T.loop(33,function()return E:tick()end,'ending71')end
  return true
 end
 function E:tick()
  if self.state=='idle'then self.loop=nil;return true end
  local env=self.env;local now=os.clock();local dt=math.min(.1,now-(self.last or now));self.last=now;local t=now-self.t0
  local ok,err=pcall(function()
   local o=self.origin

   local D=ctx.phaseD and ctx.phaseD();if D and D.open then self.menuAt=now;pcall(function()D:close()end)end
   if self.state=='landing'then
    if t>1.5 and not self.revealed then self.revealed=true;self:black(env,false)end
    if t>3 then 
     local r=ROUTE[1];local p=worldOf(o,PX+r[1],PY+r[2],height(PX+r[1],PY+r[2])+1)
     local q=ROUTE[2];self:steve(env,p,math.deg(math.atan(q[2]-r[2],q[1]-r[1])));self.leg=2;self.state='approach';self.t1=now
    end
   elseif self.state=='approach'then
    
    local n=self.npc;local target,last
    if self.leg<=#ROUTE then local r=ROUTE[self.leg];target=worldOf(o,PX+r[1],PY+r[2],0)
    else local dx,dy=self.eye.X-n.p.X,self.eye.Y-n.p.Y;local d=math.sqrt(dx*dx+dy*dy);last=true
     target={X=self.eye.X-dx/d*160,Y=self.eye.Y-dy/d*160}end
    if self:walk(dt,target,190)then
     if last then self.state='notice';self.t1=now else self.leg=self.leg+1 end
    end
   elseif self.state=='notice'then
    
    local n=self.npc;local want=math.deg(math.atan(self.eye.Y-n.p.Y,self.eye.X-n.p.X))
    n.yaw=n.yaw+math.max(-90*dt,math.min(90*dt,((want-n.yaw+180)%360)-180));place(n.actor,n.p,{Pitch=0,Yaw=n.yaw,Roll=0});n.pose:tick(0,0,{speed=0})
    if now-self.t1>1.5 then self.state='side';self.t1=now
     local m=self.me;m.actor:SetActorHiddenInGame(false);m.yaw=math.deg(math.atan(n.p.Y-m.p.Y,n.p.X-m.p.X));place(m.actor,m.p,{Pitch=0,Yaw=m.yaw,Roll=0});m.pose:tick(0,0,{speed=0})
     self:pickSide()
     local music=asset(MUSIC,true);if music then self.music=gs():SpawnSound2D(env.world,music,1,1,0,nil,false,true);log('MUSIC_START')else log('MUSIC_MISSING')end
    end
   elseif self.state=='side'then
    
    local n=self.npc;local mid={X=(self.eye.X+n.p.X)/2,Y=(self.eye.Y+n.p.Y)/2,Z=self.eye.Z-40}
    local ax,ay=n.p.X-self.eye.X,n.p.Y-self.eye.Y;local al=math.sqrt(ax*ax+ay*ay);ax,ay=ax/al,ay/al
    local c,s_=1,0;local sx,sy=(-ay*c-ax*s_)*self.side,(ax*c-ay*s_)*self.side
    local k=math.min(1,(now-self.t1)/45);local e=k*k*(3-2*k)
    local dist,up=self:dolly(e)
    local cp={X=mid.X+sx*dist,Y=mid.Y+sy*dist,Z=mid.Z+up}
    self:camera(env,cp,lookAt(cp,mid),45+e*20);n.pose:tick(0,0,{speed=0})
    if k>=1 then self.state='black';self.t1=now;self:black(env,true)end
   elseif self.state=='black'then
    if now-self.t1>2.5 then self:screen(env);self.state='screen';self.t1=now end
   elseif self.state=='screen'then

    local c=env.controller;local function down(k)return c:IsInputKeyDown({KeyName=UE.FindOrAddFName(k)})end
    if now-self.t1>1.5 and(KEYS.at>math.max(self.t1+1.5,(self.menuAt or -1)+.3)or down('LeftMouseButton')or down('Enter')or down('SpaceBar'))then self.state='returning';self:finish(false)end
   end
  end)
  if not ok then log('TICK_FAILED state='..tostring(self.state)..' '..tostring(err):sub(1,200));self:finish(true)end
  if self.state=='idle'then self.loop=nil;return true end
  return false
 end
 function E:overlay(env)
  if V(self.layer71)then return self.view end
  local r=ctx.createUI(env,'WBP_MCBase');self.layer71=r.widget;self.ns=r.nodes or ctx.uiWidgets(r.widget)
  if not self.layer71:IsInViewport()then self.layer71:AddToViewport(300)end
  local _,unit=ctx.uiKit:metrics(env);local View=dofile(ctx.base..'/ui67_view.lua');self.view=View(ctx,ctx.uiKit,self.ns,unit)
  self.view:fill('Black',-2000,-2000,4000,4000,'000000');self.view:finish();return self.view
 end
 function E:black(env,on)
  self:overlay(env);self.layer71:SetRenderOpacity(on and 1 or 0);self.layer71:SetVisibility(on and 0 or 1)
 end
 
 function E:screen(env)
  self:black(env,true);local v=self.view
  v:fill('Black',-2000,-2000,4000,4000,'000000')
  v:fill('Frame',-150,-105,300,170,'2A2A2A');v:fill('Inner',-148,-103,296,166,'101010')
  v:text('Title',-140,-98,280,'Thank you for playing!',false,{R=.99,G=.86,B=.30,A=1},1,1)
  for i,id in ipairs({'MC_GrassBlock','MC_OakLog','MC_Dirt','MC_Stone','MC_Sand','MC_GrassBlock','MC_Cobblestone','MC_OakPlanks'})do
   local tex=B and B.icon and B:icon(id);v:icon('Banner'..i,-118+(i-1)*30,-74,24,tex)
  end
  v:text('Body1',-140,-40,280,'Congratulations! You defeated ???.',false,nil,1,1)
  v:text('Body2',-140,-24,280,'Steve has been waiting for you here all along.',false,nil,1,1)
  v:text('Body3',-140,-8,280,'Your world is still out there - go build something.',false,nil,1,1)
  v:text('Hint',-140,16,280,'Click to continue',false,{R=.6,G=.6,B=.6,A=1},1,1)
  v:button('Ok',-30,34,60,'OK','ok');v:finish()
  log('SCREEN_SHOWN')
 end
 function E:finish(aborted)
  local env=self.env
  pcall(function()if V(self.layer71)then self.layer71:SetRenderOpacity(0);self.layer71:SetVisibility(1);if self.layer71:IsInViewport()then self.layer71:RemoveFromParent()end end end);self.layer71=nil;self.view=nil;self.ns=nil;self.revealed=nil
  pcall(function()if env and V(env.controller)then env.controller:SetViewTargetWithBlend(env.player,0,0,0,false);env.controller.bShowMouseCursor=false end end)
  pcall(function()if env and self.landingRot then env.controller:SetControlRotation(self.landingRot)end end)
  pcall(function()if self.me and V(self.me.actor)then self.me.actor:K2_DestroyActor()end end);self.me=nil
  pcall(function()if env then self:lock(env,false)end end);pcall(function()self:hud(true)end);pcall(function()self:fog(false)end)
  pcall(function()if V(self.music)then self.music:FadeOut(2,0,0)end end);self.music=nil
  for _,k in ipairs({'cam','scene'})do pcall(function()if V(self[k])then self[k]:K2_DestroyActor()end end);self[k]=nil end
  pcall(function()if self.npc and V(self.npc.actor)then self.npc.actor:K2_DestroyActor()end end);self.npc=nil;self.view71=nil
  if not aborted and self.reason~='test'and self.onComplete then pcall(self.onComplete)end
  log('FINISH aborted='..tostring(aborted==true)..' reason='..tostring(self.reason))
  self.state='idle';self.env=nil;self.held=nil
 end

 local function str(v)return type(v)=='string'and v or(v and v.ToString and v:ToString())end
 pcall(T.hook,'/Script/Pal.PalRaidBossComponent:CallOnEnd_ToAll',function(self_,finish)
  local ok,item=pcall(function()return str(self_:get():GetStartItemName())end)
  local okF,f=pcall(function()return finish:get()end);f=okF and f or finish
  log('RAID_END item='..tostring(ok and item)..' finish='..tostring(f))
  if ok and item=='MC_UnknownSummon'and(f==0 or f=='Success')then
   local armed=os.clock();E.pending=armed;log('ARMED')

   T.after(40000,function()if E.pending==armed then log('NO_MOVE_OUT start');E:launch()end end,'ending71-fallback')
  end
 end)
 
 function E:unhold()
  if self.state~='idle'then return end;self.held=nil
  pcall(function()if V(self.layer71)then self.layer71:SetRenderOpacity(0);self.layer71:SetVisibility(1);if self.layer71:IsInViewport()then self.layer71:RemoveFromParent()end end end)
  self.layer71=nil;self.view=nil;self.ns=nil
 end
 
 function E:launch()
  self.pending=nil
  T.after(0,function()local env=ctx.environment();if env and E.state=='idle'and pcall(E.black,E,env,true)then E.held=os.clock()end end,'ending71-hold')
  T.after(3000,function()local env=ctx.environment();if env and E.state=='idle'and E:start(env,'victory')then return end;E:unhold()end,'ending71-start')
 end
 pcall(T.hook,'/Script/Pal.PalRaidBossAreaWorldSubsystem:OnNotifiedMovedOutOfStageInClient',function()
  log('MOVED_OUT_SEEN pending='..tostring(E.pending~=nil))
  if not E.pending or os.clock()-E.pending>600 then return end
  log('MOVED_OUT start_in=3s');E:launch()
 end)
 T.onEpoch('ending71',function()if E.state~='idle'then pcall(E.finish,E,true)end end)
 return E
end
