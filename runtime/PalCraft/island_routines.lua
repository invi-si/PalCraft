-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local paths=dofile(ctx.base..'/island_paths.lua')
 local H=dofile(ctx.base..'/hostile_scope.lua')
 local UE=ctx.UE
 local function danger(n)
  local pool=UE.zombie77 and UE.zombie77.slots
  if pool then for _,s in pairs(pool)do
   if H.species[s.species]and not s.owned108 and ctx.valid(s.host)then
    local p=s.host:K2_GetActorLocation()
    if (n.p.X-p.X)^2+(n.p.Y-p.Y)^2+(n.p.Z-p.Z)^2<950^2 then return true end
   end
  end end
  return false
 end
 return function(e,n,spec,p,night,now)
  local dx,dy=p.X-n.p.X,p.Y-n.p.Y
  local distance=dx*dx+dy*dy
  if distance>6000^2 then n.nextPose=nil;return end
  if n.nextPose and now<n.nextPose then return end
  n.nextPose=now+(distance>2500^2 and .32 or .08)
  local dt=math.min(.4,math.max(0,now-(n.lastWalk or now)));n.lastWalk=now
  local near=distance<340^2
  local trade=UE.alexTrade and UE.alexTrade.open and UE.alexTrade.vendorX8==spec.id
  local path=paths[spec.id]
  if now>=(n.checkAt or 0)then n.checkAt=now+.85;n.alert=danger(n)end
  local time=(now+(spec.id=='Bram'and 7 or 0))%43
  local speed=0;local face=spec.yaw
  if path and not trade and not near then
   n.index=n.index or 1
   local goal=(night or n.alert or time>30)and #path or 1
   local move=n.alert and 270 or 122
   local v=n.index+math.max(-move*dt/25,math.min(move*dt/25,goal-n.index))
   if v~=n.index then
    local j=math.floor(v);local a,b=path[j],path[math.min(#path,j+1)]
    local function interp(i)return a[i]+(b[i]-a[i])*(v-j)end
    local o=ctx.island.all.plains.data.origin
    local q={X=o.X+interp(1),Y=o.Y-interp(2),Z=o.Z+interp(3)+2}
    
    local t=UE.islandTools;local clear=true
    if t then
     local x,y=math.floor(q.X/100),math.floor(q.Y/100)
     for z=math.floor((q.Z+10)/100),math.floor((q.Z+173)/100)do
      local c=t.cells()[t.key(x,y,z)]
      if c and ctx.registry[c.type].collision~=false then clear=false end
     end
    end
    if clear and _G.MC_OUT_K('K2_SetActorLocation',n.actor,q,false,{},true)then
     face=math.deg(math.atan(q.Y-n.p.Y,q.X-n.p.X))
     n.p=q;n.index=v;speed=move
    end
   end
  end
  if near then face=math.deg(math.atan(dy,dx))end
  local turn=math.max(-240*dt,math.min(240*dt,(face-n.facing+180)%360-180))
  if math.abs(turn)>.5 then
   n.facing=n.facing+turn;n.actor:K2_SetActorRotation({Pitch=0,Yaw=n.facing,Roll=0},true)
  end
  local resting=not near and speed==0 and (night or time>36)
  local work=not resting and speed==0 and not near and time%9<4
  n.pose:track(p,n.p,n.facing,{speed=speed*2,work=work,offer=trade,rest=resting})
 end
end
