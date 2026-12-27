-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,tf,M,asset,component,dark,B,held)
 local V,UE=ctx.valid,ctx.UE
 local F={}
 local function pos(q)return {X=q.X,Y=q.Y,Z=q.Z}end
 local function mix(a,b,t)return a+(b-a)*t end
 local function blend(a,b,t)return {X=mix(a.X,b.X,t),Y=mix(a.Y,b.Y,t),Z=mix(a.Z,b.Z,t)}end
 local function clamp(t)return math.max(0,math.min(1,t))end
 function F.special(action)
  return action=='error87' or action=='special_rest' or action:match('^rush_') or action:match('^rift_') or action:match('^copy_')
 end
 function F:selected(e)
  local hud=ctx.phaseA
  if not hud or not hud.selected or not B.hotbar then return end
  local id=B:hotbar(e,hud.selected).id
  local shield=UE.shield31
  if id=='MC_Shield' or shield and shield.uid and shield.player and shield.player.raised then return 'shield','MC_Shield',hud.selected end
  if id=='MC_Bow' then return 'bow',id,hud.selected end
  if id and held[id] and held[id].category=='sword' then return 'sword',id,hud.selected end
 end
 local function place(c,p,q,scale)
  _G.MC_OUT_K('K2_SetWorldTransform',c,tf(p,q,scale),false,{},true)
 end
 local function pool(s)
  s.pool87=s.pool87 or {echoes={},props={}}
  return s.pool87
 end
 local function echo(s,i)
  local a=pool(s).echoes
  if V(a[i])then return a[i]end
  local c=component(s.actor,'SkeletalMeshComponent',s.actor.CapsuleComponent);a[i]=c
  c:SetVisibility(false,false);c:SetMobility(2);c:SetCastShadow(false);c.bUseAttachParentBound=false
  c:SetSkeletalMeshAsset(s.mesh.SkinnedAsset);c:SetLeaderPoseComponent(s.mesh,true,false)
  for k=0,s.mesh:GetNumMaterials()-1 do c:SetMaterial(k,s.mesh:GetMaterial(k))end
  if dark.state then dark:mark(c,true)end;return c
 end
 local function prop(s,name,mesh,material)
  local slots=pool(s).props
  if V(slots[name])then return slots[name]end
  local c=component(s.actor,'StaticMeshComponent',s.actor.CapsuleComponent);slots[name]=c
  c:SetVisibility(false,false);c:SetMobility(2);c:SetCastShadow(false)
  local m=asset(mesh);c:SetStaticMesh(m);c:SetMaterial(0,material and asset(material):GetMaterial(0) or m:GetMaterial(0))
  if dark.state then dark:mark(c,true)end;return c
 end
 local cube='/Engine/BasicShapes/Cube.Cube'
 local pale='/Game/MinecraftBlocks/SM_MC_WhiteWool.SM_MC_WhiteWool'
 local night='/Game/MinecraftBlocks/SM_MC_Blackstone.SM_MC_Blackstone'
 local seams={'origin','originEdge','exit','exitEdge','tip'}
 function F:warm(s,now)
  local a=pool(s)
  if a.ready or now<(a.nextAt or 0)then return end
  a.nextAt=now+.11
  if #a.echoes<10 then echo(s,#a.echoes+1);return end
  if not a.props.centre then prop(s,'centre',cube,pale);return end
  for i,key in ipairs(seams)do
   if not a.props[key]then
    if key=='tip' then prop(s,key,held.MC_DiamondSword.mesh)
    else prop(s,key,cube,i%2==1 and night or pale)end
    return
   end
  end
  a.ready=true
 end
 local function seam(s,key,p,yaw,t)
  local c=prop(s,key,cube,night);local r=M.mul(M.axis(0,0,1,yaw),M.axis(1,0,0,.46))
  place(c,p,r,{X=.12,Y=.20*clamp(t)+.01,Z=2.65*clamp(t)+.01});c:SetVisibility(true,false)
  local edge=prop(s,key..'Edge',cube,pale)
  local b={X=p.X+8*math.cos(yaw),Y=p.Y+8*math.sin(yaw),Z=p.Z}
  place(edge,b,r,{X=.04,Y=.045,Z=2.62*clamp(t)+.01});edge:SetVisibility(true,false)
 end
 function F:hide(s)
  local a=s.pool87;if not a or not a.visible then return end
  for _,list in ipairs({a.echoes,a.props})do for _,c in pairs(list)do if V(c)then c:SetVisibility(false,false)end end end
  a.visible=false
 end
 function F:clear(s)
  self:hide(s);s.mark87=nil;s.copy87=nil;s.dash87=nil
 end
 function F:retire(s)
  self:clear(s)
  local a=s.pool87;if not a then return end
  for _,list in ipairs({a.echoes,a.props})do
   for _,c in pairs(list)do if V(c)then pcall(function()c:K2_DestroyComponent(s.actor)end)end end
  end
  s.pool87=nil
 end
 function F:mark(s,e,target,raid,rush)
  self:hide(s)
  local probe,snapshot,opt=raid:motionProbe(e,s,target);if not probe then return end
  local here=pos(s.actor:K2_GetActorLocation());local centre=pos(snapshot.pos)
  local yaw=math.atan(centre.Y-here.Y,centre.X-here.X)
  for _,offset in ipairs({0,1.05,-1.05,2.1,-2.1,math.pi})do
   local a=yaw+offset;local q={X=centre.X+195*math.cos(a),Y=centre.Y+195*math.sin(a),Z=centre.Z}
   if not snapshot.floorZ or snapshot.feetZ-snapshot.floorZ>90 then q.Z=q.Z+10
   else local z=probe.floor(q);if z then q.Z=z+opt.halfHeight+4 end end
   if probe.inBounds(q) and probe.capsuleClear(q) and probe.lineOfSight(q,centre) then
    s.mark87={start=here,centre=centre,landing=q,yaw=a,air=not snapshot.floorZ or snapshot.feetZ-snapshot.floorZ>90,rush=rush}
    return true
   end
  end
 end
 function F:cross(s,e,target,raid)
  local m=s.mark87;if not m then return false end
  local probe,_,opt=raid:motionProbe(e,s,target);local q=m.landing
  if not probe or not probe.inBounds(q) or not probe.capsuleClear(q) or not probe.lineOfSight(q,m.centre) then return false end
  if not m.air then local z=probe.floor(q);if not z or math.abs(q.Z-z-opt.halfHeight-4)>20 then return false end end
  local p=pos(target:K2_GetActorLocation())
  if (q.X-p.X)^2+(q.Y-p.Y)^2+(q.Z-p.Z)^2<100^2 then return false end
  local yaw=math.deg(math.atan(m.centre.Y-q.Y,m.centre.X-q.X))
  if not s.actor:K2_TeleportTo(q,{Pitch=0,Yaw=yaw,Roll=0})then return false end
  s.teleported40=true;s.dash40=nil;s.yaw=yaw;s.senseAt45=0;m.crossed=true
  s.dash87={from=m.start,to=q,at=os.clock()};return true
 end
 function F:stageThrow(s,e,target,raid)
  local probe,snapshot,opt=raid:motionProbe(e,s,target)
  if not probe then return false end
  local camera=e.controller.PlayerCameraManager
  local eye=camera:GetCameraLocation();local yaw=math.rad(camera:GetCameraRotation().Yaw)
  local p=snapshot.pos;local here=s.actor:K2_GetActorLocation()
  local dx,dy=here.X-eye.X,here.Y-eye.Y
  local forward=dx*math.cos(yaw)+dy*math.sin(yaw)
  if forward>220 and forward<650 and math.abs(dy*math.cos(yaw)-dx*math.sin(yaw))<forward*.3
   and math.abs(here.Z-p.Z)<150 and probe.lineOfSight(eye,here) then return true end
  for _,angle in ipairs({-.16,.20,0})do
   local q={X=p.X+420*math.cos(yaw+angle),Y=p.Y+420*math.sin(yaw+angle),Z=p.Z}
   if snapshot.floorZ and snapshot.feetZ-snapshot.floorZ<90 then
    local floor=probe.floor(q);q.Z=floor and floor+opt.halfHeight+4 or nil
   end
   if q.Z and probe.inBounds(q) and probe.capsuleClear(q) and probe.lineOfSight(eye,q) then
    local facing=math.deg(math.atan(p.Y-q.Y,p.X-q.X))
    if s.actor:K2_TeleportTo(q,{Pitch=0,Yaw=facing,Roll=0}) then
     s.teleported40=true;s.dash40=nil;s.senseAt45=0;s.yaw=facing;return true
    end
   end
  end
  return false
 end
 function F:draw(s,action,t)
  local m=s.mark87
  if not m then return end
  local a=pool(s);a.visible=true
  if action=='rush_mark' or action=='rush_in' then
   local fresh=not m.inked or m.count~=#a.echoes

   if action=='rush_mark' then
    local root=s.actor:K2_GetActorLocation()
    if not fresh and root.X==m.x and root.Y==m.y and root.Z==m.z and m.facing==s.yaw then return end
    m.x,m.y,m.z,m.facing=root.X,root.Y,root.Z,s.yaw
   end
   local f=action=='rush_in' and clamp(t)^2 or 0
   local offset=s.mesh.RelativeLocation.Z
   for i,c in ipairs(a.echoes)do
    local angle=m.yaw+(i-1)*math.pi/5;local h=m.air and (i%2==0 and 300 or -230) or (i%2)*80
    local p=blend({X=m.centre.X+770*math.cos(angle),Y=m.centre.Y+770*math.sin(angle),Z=m.centre.Z+h},m.centre,f)
    p.Z=p.Z+offset
    place(c,p,M.axis(0,0,1,angle+math.pi/2),{X=1,Y=1,Z=1})
    if fresh or m.show~=(f<.97)then c:SetVisibility(f<.97,false)end
    if fresh and not a.ready then dark:mark(c)end
   end
   m.inked=true;m.count=#a.echoes;m.show=f<.97
   local marker=prop(s,'centre',cube,pale);local p=pos(m.centre);p.Z=p.Z-68
   place(marker,p,M.axis(0,0,1,math.pi/4),{X=.44,Y=.44,Z=.035});marker:SetVisibility(true,false)
  elseif action=='rift_open' or action=='rift_tip' then
   seam(s,'origin',m.start,m.yaw,action=='rift_open' and t or 1)
   seam(s,'exit',m.landing,m.yaw+math.pi,action=='rift_tip' and 1 or t*.65)
   if action=='rift_tip' then
    local tip=prop(s,'tip',held.MC_DiamondSword.mesh)
    local p=pos(m.landing);p.Z=p.Z+25
    place(tip,p,M.mul(M.axis(0,0,1,m.yaw+math.pi),M.axis(0,1,0,math.pi/4)),{X=.28+.52*t,Y=.8,Z=.28+.52*t})
    tip:SetVisibility(true,false)
   end
  end
 end

 local throwKeys={
  
  {0, -.12,0,0,0,-.12,0,0},
  {.25,-1.25,-.45,.12,-.24,-.68,-.32,.16},
  {.47,-1.58,-.70,.28,-.42,-1.05,-.18,.31},
  {.61-6/(3.25*30),-2.42,-1.08,-.58,-.88,-.55,-.48,.53},
  {.61,-2.42,-1.08,-.58,-.88,-.55,-.48,.53},
  {.69,-1.48,.96,.82,.91,-.25,.33,.58},
  {.79,-.81,1.21,.66,1.04,.40,.46,.49},
  {1,-.18,.08,.04,.08,-.12,.06,.06}}
 function F.pose(action,t,screen)
  t=clamp(t)
  if action=='error87' then
   local function beat(a,b)local u=clamp((t-a)/(b-a));return u*u*(3-2*u)end
   if screen=='blue' then
    local breach=beat(.50,.68)-beat(.80,.98)
    return {body={x=.50*breach},head={x=-.30*breach},rarm={x=-1.45*breach,z=1.05*breach},
     larm={x=-1.72*breach,z=-1.14*breach},rleg={x=-.65*breach},lleg={x=.72*breach}}
   end
   if screen=='death' then
    local land=beat(.58,.67)-beat(.82,1)
    return {body={x=.30*land,y=.16*land},head={x=.13*land,y=-.64*land},
     rarm={x=-.16-.24*land},larm={x=.16+.37*land},lleg={x=-.32*land},rleg={x=.06*land}}
   end
   if screen=='unity' then
    local grip=beat(.14,.32);local hoist=beat(.33,72/105);local slam=beat(75/105,81/105);local rise=beat(.86,1)
    local arms=(-.96*grip-1.94*hoist+2.24*slam)*(1-rise)
    local spread=(.24*grip-.94*hoist+.70*slam)*(1-rise);local lean=(.32*grip-.58*hoist+1.22*slam)*(1-rise)
    return {head={x=-.35*hoist+.63*slam-.28*rise},body={x=lean},
     rarm={x=arms,z=spread},larm={x=arms,z=-spread},rleg={x=-.44*lean},lleg={x=.61*lean}}
   end
   local i=2;while i<#throwKeys and t>throwKeys[i][1] do i=i+1 end
   local a,b=throwKeys[i-1],throwKeys[i];local f=(t-a[1])/(b[1]-a[1]);f=f*f*(3-2*f)
   local function v(j)return mix(a[j],b[j],f)end
   local snap=beat(.61,.69)-beat(.78,1)
   return {rarm={x=v(2)-.57*snap,y=v(3),z=v(4)},body={y=v(5),x=.36*v(8)+.37*snap},head={y=v(7)},
    larm={x=v(6),z=-.48*v(8)},rleg={x=.68*v(8)},lleg={x=-v(8)}}
  end
  if action=='copy_take' then return {rarm={x=-1.65*math.sin(t*math.pi),y=.48*t},larm={x=-.44*t},head={x=.32*(1-t)}} end
  if action=='rush_mark' then return {body={x=.62*t},rarm={x=-2.3*t},rleg={x=-.6*t},lleg={x=.56*t}} end
  if action=='rush_in' then return {body={x=.92},rarm={x=-1.75},larm={x=.7},lleg={x=-.8}} end
  if action=='rift_open' or action=='rift_tip' then return {body={y=-.8+.65*t},rarm={x=-1.65,y=-1.1+t*.6},larm={x=action=='rift_tip' and -1.6 or -.4,z=-.58*t}} end
  if action=='rift_cut' or action=='rush_real' or action=='copy_cut' then return {body={y=-.65+1.35*t},rarm={x=-1.5+.8*t,y=-.48+1.8*t},rleg={x=.55*t},lleg={x=-.58*t}} end
  if action=='copy_bash' then return {larm={x=-1.85+.8*t},body={x=.45*(1-t)}} end
 end
 return F
end
