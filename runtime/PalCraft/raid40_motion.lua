-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local P={}
P.defaults={
 blinkRadius=600,minRadius=420,          
 stopRadius=170,                          
 dashSpeed=2400,dashMax=.6,               
 airborneHeight=250,                      
 halfHeight=90,                           
 angles={180,120,-120,60,-60,0,150,-150}, 
 eps=1e-6,
}
local function v(x,y,z)return{X=x,Y=y,Z=z}end
local function sub(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
local function add(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
local function scale(a,k)return v(a.X*k,a.Y*k,a.Z*k)end
local function len(a)return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end
local function finite(x)return type(x)=='number'and x==x and x~=math.huge and x~=-math.huge end
local function ok3(p)return type(p)=='table'and finite(p.X)and finite(p.Y)and finite(p.Z)end
P.len,P.sub=len,sub
function P.opt(o)local r={};for k,x in pairs(P.defaults)do r[k]=x end;for k,x in pairs(o or{})do r[k]=x end;return r end

function P.bounds(centre,radius,below,above)
 return function(p)
  if not ok3(p)then return false end
  local dx,dy=p.X-centre.X,p.Y-centre.Y
  return dx*dx+dy*dy<=radius*radius and p.Z>=centre.Z-below and p.Z<=centre.Z+above
 end
end

function P.isAirborne(target,o)
 return target.floorZ==nil or(target.feetZ-target.floorZ)>o.airborneHeight
end

function P.candidates(target,cycle,o)
 local out={};local n=#o.angles;local airborne=P.isAirborne(target,o)
 for k=0,n-1 do local a=o.angles[((cycle-1+k)%n)+1];local yaw=math.rad((target.yaw or 0)+a)
  for _,r in ipairs({o.blinkRadius,(o.blinkRadius+o.minRadius)/2})do
   out[#out+1]={X=target.pos.X+r*math.cos(yaw),Y=target.pos.Y+r*math.sin(yaw),Z=nil,angle=a,radius=r,airborne=airborne}
  end
 end
 return out
end

function P.chooseBlink(target,cycle,probe,o)
 o=P.opt(o);local tally={bounds=0,floor=0,clear=0,sight=0,close=0}
 if not(ok3(target.pos))then return nil,tally end
 for _,c in ipairs(P.candidates(target,cycle,o))do
  local z
  if c.airborne then z=target.pos.Z
  else local f=probe.floor({X=c.X,Y=c.Y,Z=target.pos.Z});if f and math.abs(f-(target.floorZ or f))<=300 then z=f+o.halfHeight+4 end end
  if not z then tally.floor=tally.floor+1
  else local p={X=c.X,Y=c.Y,Z=z,angle=c.angle,airborne=c.airborne}
   if len(sub(p,target.pos))<o.minRadius-o.eps then tally.close=tally.close+1
   elseif not probe.inBounds(p)then tally.bounds=tally.bounds+1
   elseif not probe.capsuleClear(p)then tally.clear=tally.clear+1
   elseif not probe.lineOfSight(p,target.pos)then tally.sight=tally.sight+1
   else return p,tally end
  end
 end
 return nil,tally
end

function P.newDash(o)o=P.opt(o);return{elapsed=0,o=o,status='moving',travelled=0}end
function P.stepDash(d,pos,target,dt,probe)
 local o=d.o
 if d.status~='moving'then return pos,d.status end
 if not(ok3(pos)and ok3(target)and finite(dt))or dt<0 then d.status='blocked';return pos,d.status end
 dt=math.min(dt,math.max(0,o.dashMax-d.elapsed))
 d.elapsed=d.elapsed+dt
 local to=sub(target,pos);local dist=len(to)
 if dist<=o.stopRadius+o.eps then d.status='arrived';return pos,d.status end
 local desired=sub(target,scale(to,o.stopRadius/dist))          
 local step=sub(desired,pos);local sl=len(step);local maxStep=o.dashSpeed*dt
 if sl>maxStep then step=scale(step,maxStep/sl)end
 local next=add(pos,step)
 if not probe.inBounds(next)then d.status='bounds';return pos,d.status end
 local f=probe.sweep(pos,next);f=finite(f)and math.max(0,math.min(1,f))or 0
 local moved=add(pos,scale(step,f));d.travelled=d.travelled+len(step)*f
 if f<1-o.eps then d.status='blocked'
 elseif len(sub(target,moved))<=o.stopRadius+1 then d.status='arrived'
 elseif d.elapsed>=o.dashMax-o.eps then d.status='timeout'end
 return moved,d.status
end

function P.holdZ(self,target,o)
 o=P.opt(o)
 if P.isAirborne(target,o)then return target.pos.Z end
 return(target.floorZ or self.Z-o.halfHeight)+o.halfHeight+4
end

function P.newOwner()return{owned=false,saved=nil,restored=false}end
function P.acquire(own,currentMode)
 if own.owned then return nil end
 own.owned=true;own.saved=currentMode;own.restored=false
 return{kind='mode',mode=5}                        
end

function P.release(own,reason,self,floorZ,o)
 if not own.owned or own.restored then return{}end
 o=P.opt(o);own.owned=false;own.restored=true;local out={}
 if(reason=='phase'or reason=='target')and floorZ and self and(self.Z-(floorZ+o.halfHeight))>40 then
  out[#out+1]={kind='land',to={X=self.X,Y=self.Y,Z=floorZ+o.halfHeight+4}}   
 end
 out[#out+1]={kind='mode',mode=(reason=='death'or reason=='retire'or reason=='travel')and own.saved or 1}
 return out
end
return P
