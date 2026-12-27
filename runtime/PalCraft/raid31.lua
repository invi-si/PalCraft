-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B)
 local UE,V=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua');local M=dofile(ctx.base..'/steve_motion.lua')
 local rules=dofile(ctx.base..'/shield31_rules.lua');local skin=dofile(ctx.base..'/steve_skin.lua')(ctx)
 local display=dofile(ctx.base..'/item_display66.lua');local held=dofile(ctx.base..'/held_items.lua')
 local R={actors={},members={},attempted={},scanAt=0};local names={boss='PC31_Unknown'}
 local companions={PC31_JetDragon=1,PC31_IceHorse=2,PC31_KingBahamut_Dragon=3}
 local function str(v)return type(v)=='string'and v or v:ToString()end
 local function tf(p,q,scale)return{Rotation=q or{X=0,Y=0,Z=0,W=1},Translation=p or{X=0,Y=0,Z=0},Scale3D=scale or{X=1,Y=1,Z=1}}end
 local assets={}
 local function asset(path)
  if V(assets[path])then return assets[path]end
  local pkg,name=path:match('^(.*)%.([^%.]+)$');local a=UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(pkg),AssetName=UE.FindOrAddFName(name)})
  assert(V(a),'Raid asset unavailable '..path);assets[path]=a;return a
 end
 local function static(a,mesh,parent,bone,transform,material)
  local c=a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),true,tf(),false);c:SetStaticMesh(mesh);c:SetMaterial(0,material or mesh:GetMaterial(0));c:SetCollisionEnabled(0)
  assert(c:K2_AttachToComponent(parent,UE.FindOrAddFName(bone),2,2,2,false));_G.MC_OUT_K('K2_SetRelativeTransform',c,transform,false,{},true);return c
 end
 function R:bind(a,e)
  local address=a:GetAddress();if self.actors[address]then return end
  local mesh=a:AddComponentByClass(UE.Object('/Script/Engine.PoseableMeshComponent'),false,tf(),false);mesh:SetCollisionEnabled(0);mesh:SetSkinnedAssetAndUpdate(asset('/Game/MinecraftSteve/Task27/SK_MC27WideBody.SK_MC27WideBody'),true)
  local half=a.CapsuleComponent:GetUnscaledCapsuleHalfHeight();_G.MC_OUT_K('K2_SetRelativeTransform',mesh,tf({X=0,Y=0,Z=-half},M.axis(0,0,1,-math.pi/2)),false,{},true)
  local texture=UE.texRuntime:load('textures/entity/player/wide/steve.png',nil);skin.apply(mesh,texture,asset,nil)
  local pose=dofile(ctx.base..'/alex_pose.lua')(ctx);pose:bind(mesh)
  local white=UE.Object('/Script/Engine.Default__KismetMaterialLibrary'):CreateDynamicMaterialInstance(a,asset('/Game/MinecraftSteve/Task27/M_MC27SkinBase.M_MC27SkinBase'),UE.FindOrAddFName('None'),0)
  white:SetTextureParameterValue(UE.FindOrAddFName('SkinTexture'),asset('/Engine/EngineResources/WhiteSquareTexture.WhiteSquareTexture'))
  local eyeMesh=asset('/Engine/BasicShapes/Cube.Cube');local inv=M.inv(pose.rest.head.Rotation)
  for _,x in ipairs({-11.25,11.25})do static(a,eyeMesh,mesh,'head',tf(M.rotate(inv,{X=x,Y=22.6,Z=16.9}),inv,{X=.1125,Y=.002,Z=.05625}),white)end
  local shield=static(a,asset('/Game/PalCraftRaid31/SM_Shield.SM_Shield'),mesh,'hand_l',tf({X=0,Y=0,Z=0}))
  local sword=static(a,asset('/Game/MinecraftBlocks/SM_MC_HeldDiamondSword.SM_MC_HeldDiamondSword'),mesh,'hand_r',tf())
  local state={uid='raid31:'..address,actor=a,position=a:K2_GetActorLocation(),yaw=a:K2_GetActorRotation().Yaw,durability=336}
  local s={actor=a,mesh=mesh,pose=pose,shield=shield,weapon=sword,state=state,at=0,mode='bow',wear=0,walk=a.CharacterMovement.MaxWalkSpeed}
  self.actors[address]=s;UE.shield31.actors[address]=state

  local ai=a:GetController();if V(ai)then ai:ForceBattleStartToTarget(e.player)end
  a.Mesh:SetVisibility(false,true);ctx.log('MC31_TRAINER_BOUND native_actor=true name=???')
 end
 function R:scan(e)
  local active=false
  for _,c in ipairs(FindAllOf('PalRaidBossComponent')or{})do
   if V(c)and str(c:GetStartItemName())=='MC_UnknownSummon'then active=true;break end
  end
  if not active then self.members={};return end
  for _,a in ipairs(FindAllOf('PalCharacter')or{})do if V(a)and V(a.CharacterParameterComponent)then local ip=a.CharacterParameterComponent:GetIndividualParameter()
   local id=V(ip)and str(ip:GetCharacterID());local address=a:GetAddress()
   if id and(id==names.boss or companions[id])and not a.CharacterParameterComponent:IsDead()then
    if not self.members[address]then
     ip:SetUncapturable(true);self.members[address]={id=id,actor=a};ctx.log('MC37_RAID_MEMBER id='..id..' uncapturable='..tostring(ip:IsUncapturable()))
     if companions[id]then

      local good,why=pcall(function()
       local mesh=a.Mesh;local lib=UE.Object('/Script/Engine.Default__KismetMaterialLibrary');local base=asset('/Game/MinecraftSteve/Task27/M_MC27SkinBase.M_MC27SkinBase')
       local black=asset('/Engine/Functions/Engine_MaterialFunctions02/PivotPainter2/Black_1x1_EXR_Texture.Black_1x1_EXR_Texture');local white=asset('/Engine/EngineResources/WhiteSquareTexture.WhiteSquareTexture')
       for i=0,mesh:GetNumMaterials()-1 do
        local light=(i+companions[id])%3==0;local mat=lib:CreateDynamicMaterialInstance(a,base,UE.FindOrAddFName('None'),0)
        mat:SetTextureParameterValue(UE.FindOrAddFName('SkinTexture'),light and white or black);mesh:SetMaterial(i,mat)
       end;ctx.log('MC37_MONOCHROME id='..id..' slots='..mesh:GetNumMaterials())
      end);if not good then ctx.log('MC37_MONOCHROME_PARKED '..tostring(why))end
     end
    end
   end
   if id==names.boss and not a.CharacterParameterComponent:IsDead()and not self.attempted[address]then
    self.attempted[a:GetAddress()]=true;local ok,why=pcall(self.bind,self,a,e)
    if not ok then self:retire(a:GetAddress());ctx.log('MC31_TRAINER_PARKED bind '..tostring(why))end
   end
  end end
 end
 function R:melee(s,e,target)
  local p=target:K2_GetActorLocation();local data=B:data('MC_DiamondSword');assert(V(data))
  local info={Attacker=s.actor,Defender=target,Power=math.floor(data.AttackValue*.8),Category=0,Element=0,AttackType=1,WeaponType=7,HitLocation={X=p.X,Y=p.Y,Z=p.Z},HitInfo={bBlockingHit=true,ImpactPoint={X=p.X,Y=p.Y,Z=p.Z}},IsLeanBack=true,IsBlow=false,BlowVelocity={X=0,Y=0,Z=0},SneakAttackRate=1,DamageRatePerCollision=1,PvPBuildingDamageRate=1,PvPPlayerToGuildPalDamageRate=1,CollectionObjectDamageRate=1,WeaponDamageRatePvP=1,AttackStaticItemID=UE.FindOrAddFName('MC_DiamondSword'),bAttackableToFriend=false}
  UE.Object('/Script/Pal.Default__PalUtility'):ProcessDamageAndPlayEffects(s.actor,target,info);s.attackAt=os.clock();ctx.log('MC31_TRAINER_SWORD native_damage=true')
 end
 function R:tick(s,e,now)
  local a=s.actor;if not V(a)then return false end
  local cp=a.CharacterParameterComponent;if not V(cp)or cp:IsDead()then s.shield:SetVisibility(false,false);s.mesh:SetVisibility(false,false);return false end
  local p,q=a:K2_GetActorLocation(),e.player:K2_GetActorLocation();local dx,dy=q.X-p.X,q.Y-p.Y;local distance=math.sqrt(dx*dx+dy*dy);local yaw=math.deg(math.atan(dy,dx))
  local ai=a:GetController();local generator=a.WeaponGenerator;local movement=a.CharacterMovement
  if now>=s.at and V(ai)then
   s.at=now+.25
   if now<(s.guardUntil or 0)then s.mode='guard';ai:StopMovement()
   elseif now<(s.chargeUntil or 0)then s.mode='sword';movement.MaxWalkSpeed=1200;ai:PalMoveToLocation({X=q.X,Y=q.Y,Z=q.Z},80,false,true,true,false,nil,true)
   elseif distance>350 and distance<1800 and now>=(s.nextCharge or 0)then
    s.guardUntil=now+.65;s.chargeUntil=now+1.8;s.nextCharge=now+7;s.mode='guard';ai:StopMovement()
   elseif distance<330 and now>=(s.nextHit or 0)then s.mode='sword';self:melee(s,e,e.player);s.nextHit=now+.8
   else s.mode='bow';movement.MaxWalkSpeed=s.walk end
   if V(generator)and s.equipped~=s.mode and s.mode~='guard'then generator:GenerateWeapn(s.mode=='bow'and 9 or 7,true);s.equipped=s.mode end
   ai:SetControlRotation({Pitch=0,Yaw=yaw,Roll=0});a:K2_SetActorRotation({Pitch=0,Yaw=yaw,Roll=0},true)
  end
  
  local w=V(generator)and generator.WeaponActorBP;if V(w)then w:SetActorHiddenInGame(true)end
  s.state.position=p;s.state.yaw=yaw
  rules.step(s.state,{uid=s.state.uid,held=s.mode=='guard',ready=true,durability=s.state.durability},now)
  local vel=movement.Velocity;local speed=math.sqrt(vel.X^2+vel.Y^2);local swing=s.attackAt and math.max(0,1-(now-s.attackAt)/.3)or 0
  s.pose:tick(0,0,{speed=speed,swing=swing,use=s.mode=='bow'and'bow'or nil,shield=s.state.raised,held=true})
  local id=s.mode=='bow'and'MC_Bow'or'MC_DiamondSword'
  if s.display~=id then local m=asset(held[id].mesh);s.weapon:SetStaticMesh(m);s.weapon:SetMaterial(0,m:GetMaterial(0));s.display=id end
  local d=display[id].third_right;local inv=M.inv(M.mul(s.pose.down.r,s.pose.rest.hand_r.Rotation));_G.MC_OUT_K('K2_SetRelativeTransform',s.weapon,{Rotation=M.mul(inv,d.Rotation),Translation=M.rotate(inv,d.Translation),Scale3D=d.Scale3D},false,{},true)
  local left=M.inv(M.mul(s.pose.down.l,s.pose.rest.hand_l.Rotation));_G.MC_OUT_K('K2_SetRelativeTransform',s.shield,tf(M.rotate(left,{X=0,Y=5,Z=-8}),left),false,{},true)
  return true
 end
 function R:retire(address)
  local s=self.actors[address]
  if s then
   if V(s.actor)then s.actor.Mesh:SetVisibility(true,true);s.actor.CharacterMovement.MaxWalkSpeed=s.walk end
   for _,c in ipairs({s.mesh,s.weapon,s.shield})do if V(c)then c:SetVisibility(false,true)end end
  end
  self.actors[address]=nil;UE.shield31.actors[address]=nil
 end
 T.frame('raid31',function()
  if ctx.quiesced()or ctx.busy()then return end;local e=ctx.environment();if not e or e.status~='alive'then return end;local now=os.clock()
  if now>=R.scanAt then R.scanAt=now+.25;R:scan(e)end
  for address,s in pairs(R.actors)do local ok,alive=pcall(R.tick,R,s,e,now)
   if not ok or not alive then R:retire(address);if not ok then ctx.log('MC31_TRAINER_PARKED tick '..tostring(alive))end end
  end
 end)
 T.onEpoch('raid31',function()R.actors={};R.members={};R.attempted={};R.scanAt=0;assets={}end)
 return R
end
