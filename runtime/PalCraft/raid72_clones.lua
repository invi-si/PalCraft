-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,Pose,tf,releaseStencil)
 local UE,V=ctx.UE,ctx.valid;local C={}
 local function place(a,p,yaw)
  _G.MC_OUT_K('K2_SetActorLocation',a,p,false,{},true);a:K2_SetActorRotation({Pitch=0,Yaw=yaw,Roll=0},true)
 end
 function C:clear(s,e,poof)
  for _,r in ipairs(s.clones72 or{})do pcall(function()
   if V(r.actor)then
    if poof and e and UE.effects66 then UE.effects66:emit(e,'death',r.actor:K2_GetActorLocation())end
    if releaseStencil then pcall(releaseStencil,r.actor)end
    r.actor:K2_DestroyActor()
   end
  end)end;s.clones72=nil
 end
 function C:start(s,e,now)
  self:clear(s,e,false);s.clones72={};local player=e.player:K2_GetActorLocation()
  local gs=UE.Object('/Script/Engine.Default__GameplayStatics')
  do
   local h=s.actor:K2_GetActorLocation()
   local angle=math.atan(player.Y-h.Y,player.X-h.X);local p={X=player.X+500*math.cos(angle),Y=player.Y+500*math.sin(angle),Z=player.Z};local t=tf(p)
   local a=gs:BeginDeferredActorSpawnFromClass(e.world,UE.Object('/Script/Engine.Actor'),t,1,nil);assert(V(a));s.clones72[#s.clones72+1]={actor=a,angle=angle}
   a=gs:FinishSpawningActor(a,t);assert(V(a));local r=s.clones72[#s.clones72];r.actor=a;a:SetActorEnableCollision(false)
   local root=a:AddComponentByClass(UE.Object('/Script/Engine.SceneComponent'),false,tf(),false);assert(V(root));root:SetMobility(2)
   local mesh=a:AddComponentByClass(UE.Object('/Script/Engine.PoseableMeshComponent'),false,tf(),false);assert(V(mesh));r.mesh=mesh
   mesh:SetCollisionEnabled(0);mesh:SetGenerateOverlapEvents(false);mesh:SetSkinnedAssetAndUpdate(s.mesh.SkinnedAsset,true)
   for j=0,mesh:GetNumMaterials()-1 do local mat=s.mesh:GetMaterial(j);if V(mat)then mesh:SetMaterial(j,mat)end end
   _G.MC_OUT_K('K2_SetRelativeLocation',mesh,s.mesh.RelativeLocation,false,{},true)
   _G.MC_OUT_K('K2_SetRelativeRotation',mesh,s.mesh.RelativeRotation,false,{},true)
   local weapon=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false);assert(V(weapon));r.weapon=weapon
   weapon:SetCollisionEnabled(0);weapon:SetGenerateOverlapEvents(false);assert(weapon:K2_AttachToComponent(mesh,UE.FindOrAddFName('hand_r'),2,2,2,false))
   weapon:SetStaticMesh(s.weapon.StaticMesh);local mat=s.weapon:GetMaterial(0);if V(mat)then weapon:SetMaterial(0,mat)end
   _G.MC_OUT_K('K2_SetRelativeLocation',weapon,s.weapon.RelativeLocation,false,{},true)
   _G.MC_OUT_K('K2_SetRelativeRotation',weapon,s.weapon.RelativeRotation,false,{},true);weapon:SetRelativeScale3D(s.weapon.RelativeScale3D)
   if V(s.shield)then
    local shield=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false);assert(V(shield));r.shield=shield
    shield:SetCollisionEnabled(0);shield:SetGenerateOverlapEvents(false);assert(shield:K2_AttachToComponent(mesh,UE.FindOrAddFName('hand_l'),2,2,2,false))
    shield:SetStaticMesh(s.shield.StaticMesh);local sm=s.shield:GetMaterial(0);if V(sm)then shield:SetMaterial(0,sm)end
    _G.MC_OUT_K('K2_SetRelativeLocation',shield,s.shield.RelativeLocation,false,{},true)
    _G.MC_OUT_K('K2_SetRelativeRotation',shield,s.shield.RelativeRotation,false,{},true);shield:SetRelativeScale3D(s.shield.RelativeScale3D)
   end
  end
  s.clones72Until=now+1.8;s.clonePoseAt72=0;ctx.log('MC72_CLONES start count=1')
 end
 function C:tick(s,e,now)
  local list=s.clones72;if not list then return end
  if now>=s.clones72Until then self:clear(s,e,true);ctx.log('MC72_CLONES expire');return end
  local p=e.player:K2_GetActorLocation();local age=1.8-(s.clones72Until-now)
  for _,r in ipairs(list)do if V(r.actor)then
   local angle=r.angle+age*.22;local radius=math.max(275,330-age*30)
   local q={X=p.X+radius*math.cos(angle),Y=p.Y+radius*math.sin(angle),Z=p.Z};place(r.actor,q,math.deg(math.atan(p.Y-q.Y,p.X-q.X)))
   if now>=(s.clonePoseAt72 or 0)and V(r.mesh)then
    r.previousPose=r.previousPose or {}
    for _,bone in ipairs(Pose.names)do
     local name=UE.FindOrAddFName(bone)
     local sample=s.mesh:GetBoneTransformByName(name,1)
     local pos,rot,scale=sample.Translation,sample.Rotation,sample.Scale3D
     local frame={Translation={X=pos.X,Y=pos.Y,Z=pos.Z},Rotation={X=rot.X,Y=rot.Y,Z=rot.Z,W=rot.W},Scale3D={X=scale.X,Y=scale.Y,Z=scale.Z}}
     r.mesh:SetBoneTransformByName(name,r.previousPose[bone] or frame,1)
     r.previousPose[bone]=frame
    end
    if V(r.weapon)and V(s.weapon)then
     if r.weapon.StaticMesh~=s.weapon.StaticMesh then r.weapon:SetStaticMesh(s.weapon.StaticMesh);local mat=s.weapon:GetMaterial(0);if V(mat)then r.weapon:SetMaterial(0,mat)end end
     _G.MC_OUT_K('K2_SetRelativeLocation',r.weapon,s.weapon.RelativeLocation,false,{},true)
     _G.MC_OUT_K('K2_SetRelativeRotation',r.weapon,s.weapon.RelativeRotation,false,{},true);r.weapon:SetRelativeScale3D(s.weapon.RelativeScale3D)
     r.weapon:SetVisibility(s.weapon:IsVisible(),false)
    end
    if V(r.shield)and V(s.shield)then
     _G.MC_OUT_K('K2_SetRelativeLocation',r.shield,s.shield.RelativeLocation,false,{},true)
     _G.MC_OUT_K('K2_SetRelativeRotation',r.shield,s.shield.RelativeRotation,false,{},true);r.shield:SetRelativeScale3D(s.shield.RelativeScale3D)
     r.shield:SetVisibility(s.shield:IsVisible(),false)
    end
   end
  end end
  if now>=(s.clonePoseAt72 or 0)then s.clonePoseAt72=now+.1 end
 end
 function C:hit(s,e,now)
  if not s.clones72 then return false end
  local p=e.player:K2_GetActorLocation();local yaw=math.rad(e.controller.PlayerCameraManager:GetCameraRotation().Yaw);local fx,fy=math.cos(yaw),math.sin(yaw)
  local best,bestDistance
  for i,r in ipairs(s.clones72)do if V(r.actor)then local q=r.actor:K2_GetActorLocation();local dx,dy=q.X-p.X,q.Y-p.Y;local dist=math.sqrt(dx*dx+dy*dy)
   if dist<=320 and math.abs(q.Z-p.Z)<180 and(dist<1 or(dx*fx+dy*fy)/dist>=.94)and(not bestDistance or dist<bestDistance)then best,bestDistance=i,dist end
  end end
  if not best then return false end
  local real=s.actor:K2_GetActorLocation();local rx,ry=real.X-p.X,real.Y-p.Y;local rd=math.sqrt(rx*rx+ry*ry)
  if rd<bestDistance and(rd<1 or(rx*fx+ry*fy)/rd>=.94)then return false end
  local r=s.clones72[best];local target=r.actor:K2_GetActorLocation();local start={X=p.X,Y=p.Y,Z=p.Z+40};local hit={};local color={R=0,G=0,B=0,A=0}
  if _G.MC_OUT_K('LineTraceSingle',UE.GetKismetSystemLibrary(),e.player,start,target,0,false,{e.player,r.actor},0,hit,true,color,color,0)then return false end
  table.remove(s.clones72,best);if UE.effects66 then UE.effects66:emit(e,'death',target)end
  if releaseStencil then pcall(releaseStencil,r.actor)end;r.actor:K2_DestroyActor()
  ctx.log('MC72_CLONES hit');return true
 end
 return C
end
