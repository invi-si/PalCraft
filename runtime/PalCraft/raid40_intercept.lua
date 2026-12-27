-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local I={}
I.defaults={
 maxTargetSpeed=6000,   
 jumpSpeed=9000,        
 smoothing=.35,         
 baseSpeed=2600,        
 speedRatio=1.3,        
 speedMargin=400,
 speedCap=7000,         
 turnRate=math.rad(60), 
 stopRadius=190,dashMax=.45,leadMax=.6,eps=1e-6,
}
function I.opt(o)local r={};for k,v in pairs(I.defaults)do r[k]=v end;for k,v in pairs(o or{})do r[k]=v end;return r end
local function V(x,y,z)return{X=x,Y=y,Z=z}end
local function sub(a,b)return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
local function add(a,b)return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
local function mul(a,k)return V(a.X*k,a.Y*k,a.Z*k)end
local function dot(a,b)return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
local function len(a)return math.sqrt(dot(a,a))end
local function finite(x)return type(x)=='number'and x==x and x>-math.huge and x<math.huge end
local function ok3(p)return type(p)=='table'and finite(p.X)and finite(p.Y)and finite(p.Z)end
I.len,I.sub,I.add,I.mul=len,sub,add,mul

function I.newTracker()return{v=V(0,0,0),last=nil,samples=0}end
function I.observe(tr,pos,dt,o)
 o=o or I.defaults
 if not ok3(pos)then return tr.v end
 if tr.last and finite(dt)and dt>1e-4 then
  local raw=mul(sub(pos,tr.last),1/dt);local s=len(raw)
  if s>o.jumpSpeed then tr.v=V(0,0,0);tr.samples=0                       
  else
   if s>o.maxTargetSpeed then raw=mul(raw,o.maxTargetSpeed/s)end
   local w=tr.samples==0 and 1 or o.smoothing
   tr.v=add(mul(tr.v,1-w),mul(raw,w));tr.samples=tr.samples+1
  end
 end
 tr.last=V(pos.X,pos.Y,pos.Z);return tr.v
end

function I.dashSpeed(v,o)o=o or I.defaults
 return math.max(o.baseSpeed,math.min(o.speedCap,o.speedRatio*len(v)+o.speedMargin))end

function I.interceptTime(hunter,target,v,s)
 local r=sub(target,hunter);local a=dot(v,v)-s*s;local b=2*dot(r,v);local c=dot(r,r)
 if math.abs(a)<1e-9 then if b<0 then return -c/b end;return nil end
 local disc=b*b-4*a*c;if disc<0 then return nil end
 local q=math.sqrt(disc);local t1,t2=(-b-q)/(2*a),(-b+q)/(2*a)
 local t;for _,x in ipairs({t1,t2})do if x>0 and(not t or x<t)then t=x end end
 return t
end

function I.aim(hunter,target,v,s,o)o=o or I.defaults
 local t=I.interceptTime(hunter,target,v,s)
 if not t or t>o.leadMax then t=math.min(o.leadMax,len(sub(target,hunter))/s)end
 return add(target,mul(v,t)),t
end

function I.blinkAnchor(target,v,markSeconds,o)o=o or I.defaults
 local sp=len(v);local yaw
 if sp>800 then yaw=math.deg(math.atan(v.Y,v.X))end
 return add(target,mul(v,markSeconds)),yaw,sp
end
I.fastAngles={45,-45,90,-90,0,135,-135,180}   

function I.newDash(hunter,target,v,o)
 o=I.opt(o);local s=I.dashSpeed(v,o);local aim=I.aim(hunter,target,v,s,o)
 local d=sub(aim,hunter);local l=len(d)
 return{o=o,speed=s,dir=l>o.eps and mul(d,1/l)or V(1,0,0),elapsed=0,travelled=0,status='moving'}
end
local function turn(dir,want,maxAngle)
 local c=math.max(-1,math.min(1,dot(dir,want)));local ang=math.acos(c)
 if ang<=maxAngle then return want end
 if ang>math.pi-1e-6 then local side=math.abs(dir.Z)<.9 and V(0,0,1)or V(1,0,0)
  local perp=sub(side,mul(dir,dot(side,dir)));want=mul(perp,1/len(perp));ang=math.pi/2 end
 local s=math.sin(ang);local k1,k2=math.sin(ang-maxAngle)/s,math.sin(maxAngle)/s
 local r=add(mul(dir,k1),mul(want,k2));return mul(r,1/len(r))
end
function I.stepDash(d,pos,target,v,dt,probe)
 local o=d.o
 if d.status~='moving'then return pos,d.status end
 if not(ok3(pos)and ok3(target)and ok3(v)and finite(dt))or dt<0 then d.status='blocked';return pos,d.status end
 dt=math.min(dt,math.max(0,o.dashMax-d.elapsed));d.elapsed=d.elapsed+dt
 if len(sub(target,pos))<=o.stopRadius+o.eps then d.status='arrived';return pos,d.status end
 local aim=I.aim(pos,target,v,d.speed,o);local want=sub(aim,pos);local wl=len(want)
 if wl>o.eps then d.dir=turn(d.dir,mul(want,1/wl),o.turnRate*dt)end
 local step=mul(d.dir,d.speed*dt)
 
 local rem=len(sub(target,pos))-o.stopRadius;if len(step)>rem then step=mul(d.dir,math.max(0,rem))end
 local nxt=add(pos,step)
 if not probe.inBounds(nxt)then d.status='bounds';return pos,d.status end
 local f=probe.sweep(pos,nxt);f=finite(f)and math.max(0,math.min(1,f))or 0
 local moved=add(pos,mul(step,f));d.travelled=d.travelled+len(step)*f
 if f<1-o.eps then d.status='blocked'
 elseif len(sub(target,moved))<=o.stopRadius+1 then d.status='arrived'
 elseif d.elapsed>=o.dashMax-o.eps then d.status='timeout'end
 return moved,d.status
end

function I.validateBox(box,mustContain,limits)
 limits=limits or{minSize=1000,maxSize=60000,maxHeight=40000}
 if type(box)~='table'or not ok3(box.Min)or not ok3(box.Max)then return nil,'unreadable'end
 if box.IsValid~=nil and box.IsValid~=1 and box.IsValid~=true then return nil,'flagged invalid'end
 local s=sub(box.Max,box.Min)
 if s.X<limits.minSize or s.Y<limits.minSize or s.Z<200 then return nil,'degenerate'end
 if s.X>limits.maxSize or s.Y>limits.maxSize or s.Z>limits.maxHeight then return nil,'implausibly large'end
 for _,p in ipairs(mustContain or{})do
  if not(ok3(p)and p.X>=box.Min.X and p.X<=box.Max.X and p.Y>=box.Min.Y and p.Y<=box.Max.Y and p.Z>=box.Min.Z and p.Z<=box.Max.Z)then
   return nil,'does not contain known arena point'end
 end
 return box
end

function I.boundsFn(box,margin,cylinder)
 return function(p)
  if not ok3(p)then return false end
  if box and not(p.X>=box.Min.X+margin and p.X<=box.Max.X-margin and p.Y>=box.Min.Y+margin and p.Y<=box.Max.Y-margin
   and p.Z>=box.Min.Z and p.Z<=box.Max.Z-margin)then return false end
  return cylinder==nil or cylinder(p)
 end
end
return I
