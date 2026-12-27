-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,asset,ownedActor,tf)
 local rows=dofile(ctx.base..'/island_hinges.lua')
 local UE,valid=ctx.UE,ctx.valid
 local D={}
 function D:reset()
  self.live={};self.disabled={};self.prompt=nil;self.active=nil
 end
 D:reset()
 local function island(p)
  if not ctx.island.at then return end
  local i=ctx.island:at(p)
  if i and i.admitted and i.footingReady and i.epoch==ctx.epoch() and valid(i.actor) then
   local k=i.data.key or 'plains'
   if rows[k] then return k,i.data.origin end
  end
 end
 local function spawn(e,key,row,id,x,y,z)
  local name=row[1]
  local mesh=asset('/Game/MinecraftIslandX6/'..key..'/R2/'..name..'.'..name)
  local a,new=ownedActor(e,'Door_'..id,{X=x,Y=y,Z=z})
  local cls=UE.Object('/Script/Engine.StaticMeshComponent')
  local c=not new and a:GetComponentByClass(cls) or nil
  if not valid(c) then c=a:AddComponentByClass(cls,false,tf(),false) end
  assert(valid(c));c:SetMobility(2);c:SetGenerateOverlapEvents(false);c:SetCollisionEnabled(0)
  c:SetStaticMesh(mesh)
  assert(valid(c.StaticMesh))
  c:SetCollisionResponseToAllChannels(2)
  a:K2_SetActorRotation({Pitch=0,Yaw=0,Roll=0},true)
  c:SetCollisionEnabled(3);a:SetActorEnableCollision(true);a:SetActorHiddenInGame(false)
  return {a=a,c=c,x=x,y=y,z=z,axis=row[5],epoch=ctx.epoch(),yaw=0}
 end
 local function alive(d)
  return d and d.epoch==ctx.epoch() and valid(d.a) and valid(d.c)
 end
 local function reserved(e)
  return (UE.loot88 and UE.loot88:near(e)) or (UE.waystones83 and UE.waystones83:near(e))
 end
 local function notice(d,blocked)
  local ko=UE.language57 and UE.language57.lang=='ko'
  local msg=blocked and (ko and '문에서 조금 떨어지세요' or 'Step clear of the doorway')
     or d.open and (ko and '[F] 문 닫기' or '[F] Close door')
     or (ko and '[F] 문 열기' or '[F] Open door')
  ctx.ui:notify(ko and '문' or 'Door',msg)
 end
 function D:nearest(key,p)
  local choice,best=nil,220*220
  for _,row in ipairs(rows[key]) do
   local d=self.live[row]
   if d and math.abs(p.Z-d.z-95)<100 then
    local dx=p.X-d.x-(d.axis==0 and 50 or 0)
    local dy=p.Y-d.y+(d.axis==1 and 50 or 0)
    local r=dx*dx+dy*dy
    if r<best and alive(d) then choice,best=d,r end
   end
  end
  return choice
 end
 function D:tick(e,p,npc)
  local k,o=island(p)
  if not k then self.prompt=nil;return end
  local nextRow,dist=nil,5000^2
  for _,row in ipairs(rows[k]) do
   local dx,dy,dz=p.X-o.X-row[2],p.Y-o.Y-row[3],p.Z-o.Z-row[4]
   local r=dx*dx+dy*dy+dz*dz
   if r<dist and not self.disabled[row] and not alive(self.live[row]) then nextRow,dist=row,r end
  end
  if nextRow then
   local r=nextRow
   local ok,d=pcall(spawn,e,k,r,k..'_'..r[1],o.X+r[2],o.Y+r[3],o.Z+r[4])
   if ok then self.live[r]=d
   else self.disabled[r]=true;ctx.log('Door skipped '..k..' '..r[1]..' '..tostring(d)) end
  end
  local d=not npc and self:nearest(k,p)
  if not d then self.prompt=nil
  elseif d~=self.prompt and not self.active and ctx.gameplayInput(e) and not reserved(e) then
   notice(d);self.prompt=d
  end
 end
 local function obstructed(d,p)
  
  local along,depth=p.X-d.x,p.Y-d.y
  if d.axis==1 then along,depth=-depth,along end
  return math.abs(p.Z-d.z-100)<198 and math.abs(depth)<62 and along>-52 and along<152
 end
 function D:interact(e)
  if self.active or not ctx.gameplayInput(e) then return end
  local p=e.player:K2_GetActorLocation();local k=island(p)
  if not k then return end
  local d=self:nearest(k,p)
  if not d or reserved(e) then return end
  if d.open and obstructed(d,p) then notice(d,true);return end
  local side=d.axis==1 and p.X-d.x or p.Y-d.y
  d.from=d.yaw;d.to=d.open and 0 or (side>=0 and -90 or 90)
  d.at=os.clock();d.c:SetCollisionEnabled(0);self.active=d
  local sound=ctx.sound or UE.islandTools and UE.islandTools.phase
  if sound then pcall(sound.play,sound,d.open and 'block.wooden_door.close'or 'block.wooden_door.open',{X=d.x,Y=d.y,Z=d.z+85},.53,e)end
 end
 function D:frame()
  local d=self.active
  if not alive(d) then self.active=nil;return end
  if not ctx.ready() then return end
  local t=math.min(1,math.max(0,(os.clock()-d.at)/0.32))
  if d.to==0 then
   local e=ctx.environment()
   if not e or obstructed(d,e.player:K2_GetActorLocation()) then
    d.to=d.from;d.from=d.yaw;d.at=os.clock();t=0
   end
  end
  d.yaw=d.from+(d.to-d.from)*t*t*(3-2*t)
  d.a:K2_SetActorRotation({Pitch=0,Yaw=d.yaw,Roll=0},true)
  if t>=1 then
   d.open=d.to~=0
   if not d.open then d.c:SetCollisionEnabled(3) end
   self.active=nil;self.prompt=nil
  end
 end
 return D
end
