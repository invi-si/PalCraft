-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local ignoredHitBufferJ={}
local function ignoredHitJ()
 
 for k in pairs(ignoredHitBufferJ)do ignoredHitBufferJ[k]=nil end
 return ignoredHitBufferJ
end

return function(ctx,M,asset)
 local D=dofile(ctx.base..'/item_display66.lua');local H=dofile(ctx.base..'/hand_motion66.lua')
 D.MC_EnderPearl=D.MC_Carrot
 local worldPose=dofile(ctx.base..'/world_poseL.lua')(ctx)
 local V={};local function vec(x,y,z)return{X=x,Y=y,Z=z}end
 function V:supports(id)return id==nil or id==''or D[id]~=nil end

 local function fist221(v,swing,fov)
  local t=math.max(0,math.min(1,swing))
  local reach=math.sin(math.sqrt(t)*math.pi)
  local lift=math.sin(math.sqrt(t)*2*math.pi)
  local walk=-v.walk*math.pi
  local bob=v.bob
  local focal=math.tan(math.rad(math.max(55,math.min(120,fov)))*.5)
  local depth=.68/focal+.18*reach
  local x=.515-.405*reach+math.sin(walk)*bob*.32
  local y=-.24+.11*lift+.08*reach-math.abs(math.cos(walk))*bob*.28-(1-v.height)*.68
  local q=M.mul(M.axis(0,0,1,math.rad(17+24*reach)),M.axis(1,0,0,math.rad(22+9*lift)))
  q=M.mul(q,M.axis(0,1,0,math.rad(-8-16*reach)))
  return vec(x*depth*focal,y*depth*focal,-depth),q
 end
 local function cameraBasis(q)return{X=q.X,Y=q.Z,Z=-q.Y,W=q.W}end
 local function inCamera(v)return vec(-v.X*100,-v.Z*100,v.Y*100)end
 function V:clearShield(touch)
  if touch and ctx.valid(self.shield31)then self.shield31:SetVisibility(false,false)end
  self.shield31=nil;self.shieldParent31=nil
 end
 function V:shield(S,env,rigid)
  local state=ctx.UE.shield31;local show=state and state.uid and state.data and state.data:GetDurability()>0
  local c=self.shield31
  if not show then if ctx.valid(c)then c:SetVisibility(false,false)end;return end
  if not ctx.valid(c)or self.shieldParent31~=S.mesh:GetAddress()then
   c=env.player:AddComponentByClass(ctx.UE.Object('/Script/Engine.StaticMeshComponent'),true,{Rotation={X=0,Y=0,Z=0,W=1},Translation=vec(0,0,0),Scale3D=vec(1,1,1)},false)
   self.shield31=c;self.shieldParent31=S.mesh:GetAddress()
   local m=asset('/Game/PalCraftRaid31/SM_Shield.SM_Shield');c:SetStaticMesh(m);c:SetMaterial(0,m:GetMaterial(0));c:SetCollisionEnabled(0)
   assert(c:K2_AttachToComponent(S.mesh,ctx.UE.FindOrAddFName('hand_l'),2,2,2,false))
  end
  local inv=M.inv(M.mul(rigid.armDown.l,rigid.rest.hand_l.Rotation));local fp=S.firstPerson;local scale=fp and 1.6 or 1
  local offset=state.player.raised and vec(0,15,10)or vec(0,3,-12)
  local q=state.player.raised and M.euler(-.2,-.6,0)or M.euler(0,0,0)
  if fp then

   local camera=env.controller.PlayerCameraManager;local eye=camera:GetCameraLocation();local r=camera:GetCameraRotation()
   local basis=M.mul(M.axis(0,0,1,math.rad(r.Yaw)),M.axis(0,1,0,-math.rad(r.Pitch)))
   local p=state.player.raised and vec(48,-14,-14)or vec(48,-34,-29)
   local facing=M.mul(basis,M.axis(0,0,1,math.pi/2));local k=state.player.raised and .8 or .65
   worldPose(c,{Rotation=facing,Translation=M.add(eye,M.rotate(basis,p)),Scale3D=vec(k,k,k)})
  else
   _G.MC_OUT_K('K2_SetRelativeTransform',c,{Rotation=M.mul(inv,q),Translation=M.rotate(inv,offset),Scale3D=vec(scale,scale,scale)},false,ignoredHitJ(),true)
  end
  c:SetVisibility(true,false);c:SetOnlyOwnerSee(fp);c:SetCastShadow(not fp)
 end
 function V:bowStage(S,held,id,now)
  if id~='MC_Bow'or not ctx.valid(S.mcViewStatic)then self.bowStage22=nil;return end
  local input=ctx.UE.controls68;local age=input and input.bowHeldZ1 and input.bowDrawAt22 and now-input.bowDrawAt22
  local stage=age and(age>=.9 and 2 or age>=.65 and 1 or 0)or -1
  if stage==self.bowStage22 then return end
  local mesh=held.StaticMesh
  if stage>=0 then
   local path='/Game/PalCraftBow22/SM_BowPull'..stage..'.SM_BowPull'..stage
   local ok,m=pcall(asset,path)
   if ok and ctx.valid(m)then mesh=m
   elseif not self.bowMissing22 then self.bowMissing22=true;ctx.log('MC_OWNER_BOW_PULL_UNAVAILABLE rest_mesh_fallback=true')end
  end
  local c=S.mcViewStatic;c:SetStaticMesh(mesh)
  c:SetMaterial(0,mesh:GetMaterial(0))
  self.bowStage22=stage;ctx.log('MC_OWNER_BOW_STAGE value='..stage..' native_shooting=true')
 end
 function V:update(S,env,held,hand,rigid,rotation,eye)
  local empty=not ctx.valid(held);local id=empty and''or hand.id
  local display=D[id];S.itemOnly66=false;if not display and not(empty and S.firstPerson)then self.token=nil;return false end
  local fp=S.firstPerson;S.itemOnly66=false;local armScale=fp and .68 or 1;local itemScale=fp and .8 or 1
  local token=tostring(empty and 0 or held:GetAddress())..':'..id..':'..tostring(fp)..':'..tostring(hand.revision)
  local now=os.clock();local pose=rigid.snapshot or{};local dt=math.min(.1,math.max(0,now-(self.at or now)));self.at=now
  self.view=self.view or{};H.step(self.view,id,now,M.wrap(rotation.Pitch),rotation.Yaw,pose.speed or 0,dt)
  
  local ready=not fp or not self.token or self.perspective~=fp or self.view.visible==id
  if token~=self.token and ready then
   S:clearViewWeapons(env,true);self.token=token
   self.perspective=fp
   if not empty then
   if not ctx.valid(S.mcViewStatic)then
    S.mcViewStatic=env.player:AddComponentByClass(ctx.UE.Object('/Script/Engine.StaticMeshComponent'),true,{Rotation={X=0,Y=0,Z=0,W=1},Translation=vec(0,0,0),Scale3D=vec(1,1,1)},false)
   end
   local c=S.mcViewStatic;S.mcViewAddress66=c:GetAddress();c:SetStaticMesh(held.StaticMesh)
   for i=0,held:GetNumMaterials()-1 do c:SetMaterial(i,held:GetMaterial(i))end
   c:SetCollisionEnabled(0);c:SetCastShadow(not fp);c:SetOnlyOwnerSee(fp);c:SetOwnerNoSee(false)
   assert(c:K2_AttachToComponent(S.mesh,ctx.UE.FindOrAddFName('hand_r'),2,2,2,false))
   
   local r=rigid.rest.hand_r.Rotation
   local q=fp and M.mul(M.euler(-math.pi/2,0,0),rigid.armDown.r)or rigid.armDown.r
   local inverse=M.inv(M.mul(q,r));local d=display[fp and'first_right'or'third_right']
   local k=itemScale/armScale

   local slimOffset=S.choice and S.choice.format=='slim'and 2.8125 or 0
   local transform={Rotation=M.mul(inverse,d.Rotation),Translation=M.rotate(inverse,vec(d.Translation.X*k+slimOffset,d.Translation.Y*k,d.Translation.Z*k)),Scale3D=vec(d.Scale3D.X*k,d.Scale3D.Y*k,d.Scale3D.Z*k)}

   if display.kind=='food'then transform.Scale3D.X=.000001*k end
   _G.MC_OUT_K('K2_SetRelativeTransform',c,transform,false,ignoredHitJ(),true);c:SetVisibility(true,false)
   S.viewWeapons={{source=held,component=c,ownerNoSee=held.bOwnerNoSee,visible=held:IsVisible(),attached66=true}}
   self.bowStage22=nil
   held:SetOwnerNoSee(true);held:SetVisibility(false,false)
   ctx.log('MC66_HAND_ATTACHED id='..hand.id..' first_person='..tostring(fp)..' socket=hand_r display=jar')
   end
  end
  S.handDraw226=fp and not empty and display~=nil and display.kind~='food'
  if not empty then self:bowStage(S,held,id,now)end
  if fp then
   local v=self.view
   local use=pose.use=='bow'and'bow'or pose.use=='eat'and'eat'or nil
   if use~=v.use then v.use=use;v.useAt=now end
   local p,q
   local bare=empty and not use and not (ctx.UE.shield31 and ctx.UE.shield31.uid)
   if bare then
    armScale=.80
    p,q=fist221(v,pose.swing or 0,env.controller.PlayerCameraManager:GetFOVAngle())
   else
   p,q=H.view(M,v,{pitch=M.wrap(rotation.Pitch),yaw=rotation.Yaw,swing=pose.swing or 0,use=use,useAge=now-(v.useAt or now)})

   p.X=p.X-.11;p.Y=p.Y+.20;p.Z=p.Z-.18

   end
   local yawPitch=M.mul(M.axis(0,0,1,math.rad(rotation.Yaw-90)),M.axis(1,0,0,math.rad(rotation.Pitch)))
   local grip=M.add(eye,M.rotate(yawPitch,inCamera(p)))
   local throw=id=='MC_EnderPearl'and ctx.UE.pearlNativeThrowUntil and now<ctx.UE.pearlNativeThrowUntil
   if throw then
    local native=env.player.Mesh:GetSocketLocation(ctx.UE.FindOrAddFName('hand_r'))
    grip=vec(native.X,native.Y,native.Z)
   end
   local relative=S.camera228 and not throw
   local basis=relative and M.axis(0,0,1,-math.pi/2)or yawPitch
   local orient=M.mul(basis,bare and q or cameraBasis(q))
   local wrist=relative and M.rotate(basis,inCamera(p))or grip
   local h=rigid.previous.hand_r.Translation
   local location=M.sub(wrist,M.rotate(orient,vec(h.X*armScale,h.Y*armScale,h.Z*armScale)))
   local pose228={Rotation=orient,Translation=location,Scale3D=vec(armScale,armScale,armScale)}
   if relative then
    _G.MC_OUT_K('K2_SetRelativeTransform',S.mesh,pose228,false,ignoredHitJ(),true)
   elseif S.absolute228 then
    _G.MC_OUT_K('K2_SetWorldTransform',S.mesh,pose228,false,ignoredHitJ(),true)
   else worldPose(S.mesh,pose228)end
   S.viewGrip=grip;S.viewSwing=pose.swing or 0
  end
  return true
 end
 return V
end
