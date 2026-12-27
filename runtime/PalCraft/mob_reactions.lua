-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local supported={zombie=true,husk=true,irongolem=true,spider=true,skeleton=true,
 creeper=true,enderman=true,witch=true,slime=true}
local function smooth(t)
 if t<=0 then return 0 elseif t>=1 then return 1 end
 return t*t*(3-2*t)
end
local function beat(t,start,peak,finish)
 if t<=start or t>=finish then return 0 end
 if t<peak then return smooth((t-start)/(peak-start))end
 return smooth((finish-t)/(finish-peak))
end
local function turn(a,frames,key,p,y,r)
 local i=a.index[key];local v=i and frames[i]
 if not v or not v.visible then return end
 local q=v.rotation
 q.Pitch=q.Pitch+p*a.gain;q.Yaw=q.Yaw+y*a.gain;q.Roll=q.Roll+r*a.gain
end
local function update(s,frames,now)
 local k=s.kind
 if not supported[k]then return end
 local x=s.x4;local a=x.react;local born=s.bornAt or 0
 if s.fixtureInputJ or s.deadAt or s.deathAt or s.poof or s.split107 or s.riding
  or s.mounted or s.capturing or not s.detailDistance or s.detailDistance>=2400 then
  if a then x.react=nil end
  return
 end
 if not a or a.born~=born or a.kind~=k or a.serial~=s.generation or now<a.last or now-a.last>.25 then
  a={born=born,kind=k,serial=s.generation,index={},since=now}
  for i,m in ipairs(x.models)do a.index[m.name]=i end
  x.react=a
 end
 a.last=now
 
 if s.teleport107 then
  a.exit=s.teleport107.untilAt
  if not a.exit or now<a.exit then return end
 end
 if k=='skeleton'and (s.usingBow or s.shootAt)then
  a.drawing=true;a.release=nil;return
 elseif a.drawing then a.drawing=nil;a.release=now end
 local from=s.attackStart
 local age=from and from>=a.since-.00001 and now-from or 10
 local struck=math.max(s.hitUntil or 0,s.flashUntil or 0)-.5
 local hurt=struck>=a.since-.00001 and now-struck or 10
 local release=a.release and now-a.release or 10
 local exit=a.exit and now-a.exit or 10
 local fuse=s.fuseStart or (s.fuse and s.fuse-1.5)
 if not fuse and not a.coil and age>.85 and hurt>.49 and release>.5 and exit>.56 then return end
 a.gain=smooth((2400-s.detailDistance)/1100)*smooth((now-a.since)/.14)
 
 local kick=beat(hurt,0,.09,.29)-.24*beat(hurt,.22,.32,.48)
 local lead=beat(age,0,.13,.36)
 local trail=beat(age,.13,.28,.58)
 local rest=beat(age,.32,.49,.73)
 if k=='zombie'or k=='husk'then
  
  local sign=k=='husk'and -1 or 1
  local twist=k=='husk'and beat(age,0,.2,.54)or lead
  turn(a,frames,'body',-5*twist+2*rest,sign*8*twist,sign*3*trail)
  turn(a,frames,'head',8*kick-3*trail,-sign*4*trail,sign*(5*kick-3*rest))
  turn(a,frames,sign==1 and 'right_arm'or'left_arm',-9*trail+3*rest,0,sign*3*twist)
  turn(a,frames,sign==1 and 'left_arm'or'right_arm',5*twist-2*trail,0,0)
 elseif k=='irongolem'then
  
  local settle=beat(age,.18,.39,.76)
  turn(a,frames,'body',4*lead-7*settle,0,0)
  turn(a,frames,'head',-4*lead+5*kick+3*beat(age,.25,.5,.83),0,0)
 elseif k=='spider'then
  turn(a,frames,'head',-10*lead+4*trail+8*kick,0,4*kick)
  turn(a,frames,'body0',-3*lead+2*trail,0,0)
  turn(a,frames,'body1',6*trail-2*rest-4*kick,0,0)
 elseif k=='witch'then
  turn(a,frames,'head',4*lead-6*trail+5*kick,0,-4*trail)
  turn(a,frames,'nose',-8*trail+6*rest+4*kick,0,0)
  turn(a,frames,'hat3',8*beat(age,.2,.38,.66)-4*beat(age,.48,.6,.8),0,-6*kick)
 elseif k=='skeleton'then
  
  local relax=beat(release,0,.12,.39)
  turn(a,frames,'body',2*relax,-4*relax,0)
  turn(a,frames,'head',5*kick-3*beat(release,.04,.18,.46),0,4*kick)
 elseif k=='creeper'then
  
  local t=fuse and now-fuse or 10
  if fuse then
   local coil=beat(t,0,.38,1.45)
   a.coil=coil;a.twist=3*coil*math.sin(t*10);a.lastFuse=now
  end
  local fade=fuse and 1 or 1-smooth((now-(a.lastFuse or -1))/.2)
  turn(a,frames,'head',-6*(a.coil or 0)*fade+5*kick,0,(a.twist or 0)*fade)
  if fade==0 then a.coil=nil end
 elseif k=='enderman'then
  local catch=beat(exit,0,.14,.5)
  turn(a,frames,'head',-4*lead+7*kick,0,8*catch-3*beat(exit,.29,.4,.55))
  turn(a,frames,'left_arm',5*trail+4*catch,0,0)
  turn(a,frames,'right_arm',-5*trail-4*catch,0,0)
 elseif k=='slime'then

  local lean=math.floor((4*kick-3*lead+1.5*trail)*4+.5)*.25
  turn(a,frames,'cube',0,0,lean);turn(a,frames,'shell_cube',0,0,lean)
  turn(a,frames,'left_eye',0,0,lean);turn(a,frames,'right_eye',0,0,lean)
  turn(a,frames,'mouth',0,0,lean)
 end
end
return update
