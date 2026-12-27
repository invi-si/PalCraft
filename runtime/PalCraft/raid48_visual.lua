-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local L={}
local pi=math.pi
local INACTIVE=100
local function finite(v)return type(v)=='number'and v==v and v>-math.huge and v<math.huge end
local function num(v,d)if finite(v)then return v end;return d end
local function clamp(v,a,b)if not finite(v)then return a end;return math.max(a,math.min(b,v))end
local function ease(t)t=clamp(t,0,1);return t*t*(3-2*t)end
local function easeIn(t)t=clamp(t,0,1);return t*t end
local function easeOut(t)t=clamp(t,0,1);return 1-(1-t)*(1-t)end
local function lerp(a,b,t)return a+(b-a)*t end
local function e3(x,y,z)return{x=x,y=y,z=z}end
local function mix(p,q,t)return e3(lerp(p.x,q.x,t),lerp(p.y,q.y,t),lerp(p.z,q.z,t))end
local function copy(p)return e3(p.x,p.y,p.z)end

L.modes={tnt_rise=true,tnt_hold=true,tnt_drop=true,tnt_fuse=true,tnt_recover=true}
L.glitchModes={rage_mark=true,blink=true,idle=true} 

local K={
 carry={body=e3(-.10,0,0),rarm=e3(-2.95,0,-.18),larm=e3(-2.95,0,.18)},
 
 heave={body=e3(.35,0,0),rarm=e3(-.95,0,.12),larm=e3(-.95,0,-.12)},
 
 watch={body=e3(.22,0,0),rarm=e3(-.45,0,.55),larm=e3(-.45,0,-.55)},
 tuck={rleg=e3(.30,0,.05),lleg=e3(-.12,0,-.05)},
}
L.keys=K
L.heaveSplit=.28   
L.liftSplit=.40    

local function setUpper(parts,k)parts.body=copy(k.body);parts.rarm=copy(k.rarm);parts.larm=copy(k.larm)end
local function blendUpper(parts,a,b,t)
 parts.body=mix(a.body,b.body,t);parts.rarm=mix(a.rarm,b.rarm,t);parts.larm=mix(a.larm,b.larm,t)
end
local function upperOf(parts)return{body=copy(parts.body),rarm=copy(parts.rarm),larm=copy(parts.larm)}end
local function tuck(parts,b,w)
 if not b.airborne then return end
 parts.rleg=mix(parts.rleg,K.tuck.rleg,w);parts.lleg=mix(parts.lleg,K.tuck.lleg,w)
end
local function look(parts,b)
 parts.head.x=clamp(num(b.pitch,0),-.9,.9);parts.head.z=0
end

local function tnt(parts,b,mode)
 local p=clamp(num(b.progress,0),0,1)
 local base=upperOf(parts)
 if mode=='tnt_rise'then
  
  blendUpper(parts,base,K.carry,ease(p/L.liftSplit));tuck(parts,b,ease(p))
 elseif mode=='tnt_hold'then
  
  setUpper(parts,K.carry);local heft=.05*math.sin(2*pi*3*num(b.time,0))
  parts.rarm.x=parts.rarm.x+heft;parts.larm.x=parts.larm.x+heft;tuck(parts,b,1)
 elseif mode=='tnt_drop'then
  if p<L.heaveSplit then blendUpper(parts,K.carry,K.heave,easeIn(p/L.heaveSplit))
  else blendUpper(parts,K.heave,K.watch,easeOut((p-L.heaveSplit)/(1-L.heaveSplit)))end
  tuck(parts,b,1)
 elseif mode=='tnt_fuse'then
  setUpper(parts,K.watch);tuck(parts,b,1)
 else 
  blendUpper(parts,K.watch,base,ease(p))
  if b.airborne then local w=1-ease(p);parts.rleg=mix(parts.rleg,K.tuck.rleg,w);parts.lleg=mix(parts.lleg,K.tuck.lleg,w)end
 end
 if mode~='tnt_recover'then look(parts,b)end
 
 local age=num(b.hurtAge,INACTIVE);local hurt=0
 if age>=0 and age<.18 then hurt=age<.03 and age/.03 or 1-(age-.03)/.15 end
 if hurt>0 then parts.body.x=parts.body.x-.18*hurt;parts.rarm.x=parts.rarm.x+.15*hurt;parts.larm.x=parts.larm.x+.15*hurt end
end

L.twitchHz=15
L.twitchLimit={x=.15,y=.45,z=.22}
L.freeze={body=e3(.06,0,0),rarm=e3(-.35,.10,.12),larm=e3(-.15,-.05,-.12)}
local function hash(n,k)local v=math.sin(n*12.9898+k*78.233)*43758.5453;return v-math.floor(v)end
function L.twitch(time)
 local step=math.floor(num(time,0)*L.twitchHz+1e-9)
 if hash(step,0)<.4 then return e3(0,0,0)end
 local T=L.twitchLimit
 return e3((hash(step,1)*2-1)*T.x,(hash(step,2)*2-1)*T.y,(hash(step,3)*2-1)*T.z)
end
local function glitch(parts,b)
 setUpper(parts,L.freeze)
 local t=L.twitch(b.time)
 parts.head.x=clamp(num(b.pitch,0),-.9,.9)+t.x
 parts.head.y=clamp(num(b.yaw,0),-75*pi/180,75*pi/180)+t.y
 parts.head.z=t.z
end

local LIM={body={x={-.55,.65},y={-.70,.70},z={-.40,.40}},head={x={-.95,.95},y={-1.32,1.32},z={-.30,.30}},
 rarm={x={-3.10,1.00},y={-1.40,1.40},z={-.80,.80}},larm={x={-3.10,1.00},y={-1.40,1.40},z={-.80,.80}},
 rleg={x={-1.00,1.00},y={-.35,.35},z={-.35,.35}},lleg={x={-1.00,1.00},y={-.35,.35},z={-.35,.35}}}
L.limits=LIM

function L.active(b)
 if type(b)~='table'then return false end
 return L.modes[b.mode]==true or(b.glitch48==true and L.glitchModes[b.mode]==true)
end
function L.apply(M,b,parts)
 if not L.active(b)then return parts end   
 for _,n in ipairs({'body','head','rarm','larm','rleg','lleg'})do
  local p=parts[n]or e3(0,0,0);parts[n]=e3(num(p.x,0),num(p.y,0),num(p.z,0))
 end
 if L.modes[b.mode]then tnt(parts,b,b.mode)else glitch(parts,b)end
 for part,lim in pairs(LIM)do local p=parts[part]
  for axis,r in pairs(lim)do p[axis]=clamp(p[axis],r[1],r[2])end
 end
 return parts
end
return L
