-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local S={reach=1680}
local radians=math.rad
local function clamp(x)return math.max(0,math.min(1,x))end
local function ease(t)t=clamp(t);return t*t*(3-2*t)end

function S.lock(origin,target,plane,facing)
 local dx,dy,dz=target.X-origin.X,target.Y-origin.Y,target.Z-origin.Z
 local flat=math.sqrt(dx*dx+dy*dy)
 return {plane=plane,yaw=flat>1 and math.atan(dy,dx) or radians(facing),
  pitch=math.atan(dz,math.max(1,flat)),lastProgress=0,baseZ=origin.Z}
end

function S.root(plane,action,t)
 t=clamp(t)
 if plane=='horizontal' then
  if action=='great_windup' then return -62*ease(t),0 end
  if action=='great_sweep' then return -62+360*ease(t),0 end
  return 298+62*ease(t),0
 end
 if action=='great_windup' then return 0,ease((t-.25)/.65) end
 if action=='great_sweep' then return 0,1-ease((t-.08)/.78) end
 return 0,0
end

function S.frame(action,progress)
 local t=ease(progress)
 if action=='great_windup' then return 0,.15+.85*ease(progress/.67),t end
 if action=='great_sweep' then return t,1,1 end
 return 1,1-.85*t,1-t
end

function S.arms(plane,sweep,weight)
 local turn=2*sweep-1
 if plane=='vertical' then
  return {body={x=(-.46+1.24*sweep)*weight},rarm={x=(-3.02+2.62*sweep)*weight,z=.24*weight},
   larm={x=(-2.68+2.18*sweep)*weight,z=-.36*weight},rleg={x=(-.97+1.44*sweep)*weight},lleg={x=(.63-1.17*sweep)*weight}}
 end
 return {body={y=turn*.84*weight,x=.18*weight},rarm={x=-1.48*weight,y=turn*1.13*weight},
  larm={x=-.76*weight,y=turn*.61*weight},rleg={x=-turn*.29*weight},lleg={x=turn*.34*weight}}
end

function S.angle(s,t)
 return s.plane=='horizontal' and radians(-83+360*t) or radians(105-205*t)
end

function S.direction(s,t)
 local a=S.angle(s,t)
 local f=math.cos(a)
 local bank=radians(15)
 local side=s.plane=='horizontal' and math.sin(a) or -math.sin(a)*math.sin(bank)
 local up=s.plane=='vertical' and math.sin(a)*math.cos(bank) or 0
 local x=f*math.cos(s.pitch)-up*math.sin(s.pitch)
 return {X=x*math.cos(s.yaw)-side*math.sin(s.yaw),Y=x*math.sin(s.yaw)+side*math.cos(s.yaw),
  Z=f*math.sin(s.pitch)+up*math.cos(s.pitch)}
end

function S.transform(M,s,hand,progress,size)

 local yaw=function(a)return M.axis(0,0,1,a)end
 local pitch=function(a)return M.axis(0,1,0,-a)end
 local aim=M.mul(yaw(s.yaw),pitch(s.pitch))
 local horizontal=s.plane=='horizontal'
 if not horizontal then aim=M.mul(aim,M.axis(1,0,0,radians(15)))end
 local swing=horizontal and yaw(S.angle(s,progress)) or pitch(S.angle(s,progress))

 local roll=M.axis(1,0,0,radians(horizontal and 48 or 68-42*progress))
 local q=M.mul(aim,M.mul(swing,M.mul(roll,pitch(radians(-45)))))
 local k=S.reach*size/(44.6875*math.sqrt(2))
 return {Translation=hand,Rotation=q,Scale3D={X=k,Y=k,Z=k}}
end

local function intersects(hand,d,target,radius,half)
 local x,y,z=target.X-hand.X,target.Y-hand.Y,target.Z-hand.Z
 local stem=math.max(0,half-radius)
 local function near(along)
  along=math.max(0,math.min(S.reach,along))
  local dz=math.max(0,math.abs(z-d.Z*along)-stem)
  return (x-d.X*along)^2+(y-d.Y*along)^2+dz^2<=(radius+54)^2
 end
 local xy=x*d.X+y*d.Y
 return near(0) or near(S.reach) or near(xy/math.max(.000001,d.X*d.X+d.Y*d.Y))
  or near(xy+(z-stem)*d.Z) or near(xy+(z+stem)*d.Z)
end

function S.contact(s,from,to,previousHand,hand,target,radius,half)
 local steps=math.max(1,math.ceil(math.abs(S.angle(s,to)-S.angle(s,from))/radians(3)))
 for i=0,steps do
  local t=i/steps
  local p={X=previousHand.X+(hand.X-previousHand.X)*t,Y=previousHand.Y+(hand.Y-previousHand.Y)*t,
   Z=previousHand.Z+(hand.Z-previousHand.Z)*t}
  if intersects(p,S.direction(s,from+(to-from)*t),target,radius,half)then return true end
 end
 return false
end
return S
