-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local P={step=.1,cap=12,bossLifetime=15,windup=1.2}

local stats={zombie={speed=230,range=180,period=1},
 skeleton={speed=250,range=1100,period=2},creeper={speed=250,range=200,period=1.5},
 spider={speed=300,range=200,period=1},
 slime={speed=160,range=180,period=1},enderman={speed=320,range=200,period=1},
 warden={speed=220,range=1400,period=3},wither={speed=160,range=1800,period=2.2},enderdragon={speed=0,range=1400,period=20}}
function P.definition(kind)return stats[kind]end
function P.new(kind,now,p,boss)
 assert(stats[kind] and type(now)=='number' and p,'invalid phantom')
 return {kind=kind,born=now,expires=boss and now+P.bossLifetime or nil,hp=boss and 4 or 3,
  p={X=p.X,Y=p.Y,Z=p.Z},nextAttack=now+1,volley=0,boss=boss==true}
end
function P.hit(row)
 if not row or row.hp<=0 then return false end
 row.hp=row.hp-1;return row.hp==0
end
function P.decide(row,now,target)
 if row.hp<=0 or (row.expires and now>=row.expires)then return {remove=true}end
 local def=stats[row.kind]
 if row.kind=='enderdragon' then
  local age=now-row.born
  if age>=8 then return {remove=true}end
  if not row.swoop then
   local dx,dy=target.X-row.p.X,target.Y-row.p.Y;local d=math.max(1,math.sqrt(dx*dx+dy*dy))
   row.swoop={start={X=row.p.X,Y=row.p.Y,Z=row.p.Z},target={X=target.X,Y=target.Y,Z=target.Z},dx=dx/d,dy=dy/d}
  end
  local f=math.min(1,math.max(0,age/8));local v=row.swoop
  local side=400*math.sin(f*2*math.pi)
  local goal={X=v.start.X+(v.target.X+v.dx*2100-v.start.X)*f-v.dy*side,
   Y=v.start.Y+(v.target.Y+v.dy*2100-v.start.Y)*f+v.dx*side,
   Z=v.start.Z+(v.target.Z+180-v.start.Z)*math.sin(math.pi*f)+350*f*f}
  local dx,dy=goal.X-row.p.X,goal.Y-row.p.Y
  local out={goal=goal,speed=600,yaw=math.deg(math.atan(dy,dx)),
   pitch=math.max(-24,math.min(24,math.deg(math.atan(goal.Z-row.p.Z,math.max(1,math.sqrt(dx*dx+dy*dy)))))),
   bank=-18*math.sin(f*2*math.pi)}
  if age>=2 and age<4 and not row.breathed then row.breathed=true;out.attack='enderdragon'end
  return out
 end
 local dx,dy=target.X-row.p.X,target.Y-row.p.Y
 local d=math.sqrt(dx*dx+dy*dy);local out={yaw=math.deg(math.atan(dy,dx)),speed=0}
 
 if row.kind=='enderman' and d>250 and now>=(row.teleportAt or row.born+4) then
  out.teleport=true;row.teleportAt=now+4+math.random()*2
 end
 if row.kind=='spider' and d>=250 and d<=400 and now>=(row.leapAt or row.born+2) then
  out.arc='spider';out.goal={X=target.X-dx/d*100,Y=target.Y-dy/d*100,Z=row.p.Z};out.speed=0;row.leapAt=now+4
 elseif row.kind=='slime' then
  if d>def.range*.7 and now>=(row.hopAt or row.born+.5) and d>1 then
   local travel=math.min(110,d-def.range*.7);out.arc='slime';out.goal={X=row.p.X+dx/d*travel,Y=row.p.Y+dy/d*travel,Z=row.p.Z};row.hopAt=now+.8
  end
 elseif row.kind=='wither'then
  local a=(now-row.born)*.35;local desired={X=target.X+900*math.cos(a),Y=target.Y+900*math.sin(a),Z=target.Z+950}
  local x,y,z=desired.X-row.p.X,desired.Y-row.p.Y,desired.Z-row.p.Z;local len=math.max(1,math.sqrt(x*x+y*y+z*z));local step=math.min(def.speed*P.step,len)
  out.goal={X=row.p.X+x/len*step,Y=row.p.Y+y/len*step,Z=row.p.Z+z/len*step};out.speed=def.speed
 elseif def.speed>0 and d>def.range*.7 and d>1 then
  local travel=math.min(def.speed*P.step,d-def.range*.7);out.goal={X=row.p.X+dx/d*travel,Y=row.p.Y+dy/d*travel,Z=row.p.Z};out.speed=def.speed
 end
 if row.kind=='creeper'then
  if d<=def.range and not row.fuseAt then row.fuseAt=now end
  if row.fuseAt and d>def.range*1.5 then row.fuseAt=nil end
  if row.fuseAt then out.goal=nil;out.speed=0;if now-row.fuseAt>=1.5 then out.attack='creeper' end end
  return out
 end
 if d<=def.range and now>=row.nextAttack then
  if row.kind~='wither' or row.volley<4 then
   out.attack=row.kind;row.nextAttack=now+def.period;row.volley=row.volley+1
  end
 end
 return out
end
return P

