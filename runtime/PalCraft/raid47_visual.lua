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

local function pulse(age,rise,fall)
 age=num(age,INACTIVE);if age<0 or age>=rise+fall then return 0 end
 if age<rise then return age/rise end;return 1-(age-rise)/fall
end
L.pulse=pulse

function L.release(age)
 age=num(age,INACTIVE)
 if age<0 or age>=.10 then return 0 end
 if age<.02 then return age/.02 end
 if age<.07 then return 1 end
 return 1-(age-.07)/.03
end

local function K(body,rarm,larm)return{body=body,rarm=rarm,larm=larm}end
local SW={
 
 {cock=K(e3(.05,.45,0),e3(-1.35,1.15,.20),e3(-.90,.25,-.10)),
  contact=K(e3(.15,0,0),e3(-1.50,.05,-.05),e3(-.40,-.20,-.20)),
  through=K(e3(.12,-.40,0),e3(-1.25,-1.00,-.15),e3(-.25,-.35,-.25)),c=.25},
 
 {cock=K(e3(.10,-.42,0),e3(-1.40,-1.05,-.20),e3(-.30,-.35,-.25)),
  contact=K(e3(.15,0,0),e3(-1.55,0,.05),e3(-.60,.10,-.15)),
  through=K(e3(.10,.40,0),e3(-1.25,1.00,.25),e3(-.80,.30,-.10)),c=.25},
 
 {cock=K(e3(-.12,.10,0),e3(-2.85,.15,.05),e3(-1.20,.20,-.20)),
  contact=K(e3(.30,0,0),e3(-1.35,0,0),e3(-.50,.05,-.15)),
  through=K(e3(.25,0,0),e3(-.35,-.10,0),e3(-.30,-.10,-.20)),c=.45},
}

local SETTLE=K(e3(.08,0,0),e3(-.55,.10,.10),e3(-.30,0,-.15))
L.keys=SW
function L.contact(hit)return SW[hit].c end
local function blendKey(a,b,t)return K(mix(a.body,b.body,t),mix(a.rarm,b.rarm,t),mix(a.larm,b.larm,t))end

function L.swordKey(hit,attack)
 hit=math.floor(clamp(num(hit,1),1,3));attack=clamp(num(attack,0),0,1)
 local h=SW[hit];local c=h.c
 if hit==3 then
  if attack<.25 then return blendKey(h.cock,h.cock,0)end
  if attack<c then return blendKey(h.cock,h.contact,easeIn((attack-.25)/(c-.25)))end
  if attack<.75 then return blendKey(h.contact,h.through,easeOut((attack-c)/(.75-c)))end
  return blendKey(h.through,SETTLE,ease((attack-.75)/.25))
 end
 if attack<c then return blendKey(h.cock,h.contact,easeIn(attack/c))end
 if attack<.6 then return blendKey(h.contact,h.through,easeOut((attack-c)/(.6-c)))end
 if attack<.7 then return blendKey(h.through,h.through,0)end
 return blendKey(h.through,SW[hit+1].cock,ease((attack-.7)/.3))
end

local function stance(parts,b,front,back)
 if b.airborne then return end
 local w=1-math.min(1,num(b.speed,0)/500)
 parts.lleg.x=parts.lleg.x+front*w;parts.rleg.x=parts.rleg.x+back*w
end
local function setKey(parts,k)
 parts.body.x,parts.body.y=k.body.x,k.body.y
 parts.rarm=copy(k.rarm);parts.larm=copy(k.larm)
end

local LOWERED_SHIELD=e3(-.15,.10,-.10)
local PEARL={release=.35,cock=e3(-2.85,.35,-.25),throw=e3(-1.25,-.10,-.10),follow=e3(-.95,-.05,-.12)}
L.pearlRelease=PEARL.release
local SWORD_LOW=e3(-.35,.10,.12)                                   
local function combo(parts,b)
 setKey(parts,L.swordKey(b.hit,b.attack))
 if b.hit==3 then stance(parts,b,-.40,.30)else stance(parts,b,-.30,.25)end
end
local function preCock(parts,b)
 
 local w=ease(num(b.preCockAge,.12)/.12)
 local k=SW[1].cock
 parts.body.y=lerp(parts.body.y,k.body.y,w)
 parts.rarm=mix(parts.rarm,k.rarm,w);parts.larm=mix(parts.larm,k.larm,w*.6)
end
local function dash(parts)
 
 parts.rarm=e3(.45,.30,.18)
end
local function chargeTell(parts,b)
 
 local e=ease(b.progress)
 parts.body=mix(parts.body,e3(.22,.30,0),e)
 parts.larm=mix(parts.larm,e3(-1.45,.10,0),e)
 parts.rarm=mix(parts.rarm,e3(.55,.45,.15),e)
 if not b.airborne then parts.rleg.x=lerp(parts.rleg.x,.30,e);parts.lleg.x=lerp(parts.lleg.x,-.25,e)end
end
local function guard(parts,b)
 
 local w=ease(num(b.actionAge,0)/.25)
 parts.larm=mix(LOWERED_SHIELD,parts.larm,w)     
 parts.body.x=parts.body.x+.12*w
 parts.rarm=mix(parts.rarm,e3(-.55,.15,.10),w)
end
local function pearlMark(parts,b)
 
 local p=clamp(num(b.progress,0),0,1);local R=PEARL.release
 parts.rarm=copy(SWORD_LOW)
 if p<R then
  local e=easeOut(p/R)
  parts.larm=mix(parts.larm,PEARL.cock,e)
  parts.body.y=lerp(0,.30,e);parts.body.x=lerp(0,-.06,e)
 elseif p<R+.15 then
  local e=easeIn((p-R)/.15)
  parts.larm=mix(PEARL.cock,PEARL.throw,e)
  parts.body.y=lerp(.30,-.20,e);parts.body.x=lerp(-.06,.10,e)
 else
  local e=ease((p-R-.15)/(1-R-.15))
  parts.larm=mix(PEARL.throw,PEARL.follow,e)
  parts.body.y=lerp(-.20,-.10,e);parts.body.x=.10
 end

 parts.body.z=0;parts.head.x=clamp(num(b.pitch,0),-.9,.9)
 parts.head.z=.03*math.sin(2*pi*20*num(b.time,0))
end
local function blink(parts)
 parts.body.x=.30;parts.larm=copy(PEARL.follow);parts.rarm=copy(SWORD_LOW)
end
local function bow(parts,b)

 if b.mode=='volley'then parts.rarm.y=parts.rarm.y-.25 end;parts.body.y=-.15
 if b.mode=='volley'then

  local k=L.release(b.shotAge)
  parts.rarm.y=parts.rarm.y+.30*k;parts.rarm.x=parts.rarm.x-.08*k;parts.body.y=parts.body.y+.06*k
 end
end

local LIM={body={x={-.55,.65},y={-.70,.70},z={-.40,.40}},head={x={-.95,.95},y={-1.32,1.32},z={-.30,.30}},
 rarm={x={-3.10,1.00},y={-1.40,1.40},z={-.80,.80}},larm={x={-3.10,1.00},y={-1.40,1.40},z={-.80,.80}},
 rleg={x={-1.00,1.00},y={-.35,.35},z={-.35,.35}},lleg={x={-1.00,1.00},y={-.35,.35},z={-.35,.35}}}
L.limits=LIM
local function bound(parts)
 for part,lim in pairs(LIM)do local p=parts[part]
  for axis,r in pairs(lim)do p[axis]=clamp(p[axis],r[1],r[2])end
 end
end

function L.apply(M,b,parts)
 b=type(b)=='table'and b or{}
 for _,n in ipairs({'body','head','rarm','larm','rleg','lleg'})do
  local p=parts[n]or e3(0,0,0);parts[n]=e3(num(p.x,0),num(p.y,0),num(p.z,0))
 end
 local mode=b.mode
 if mode=='combo'then combo(parts,b)
 elseif mode=='guard'then guard(parts,b)
 elseif mode=='rage_mark'then pearlMark(parts,b)
 elseif mode=='blink'then blink(parts)
 elseif mode=='charge_tell'then chargeTell(parts,b)
 elseif mode=='draw'or mode=='volley'then bow(parts,b)
 elseif mode=='idle'then
  if b.dash then dash(parts)end
  if b.preCock then preCock(parts,b)end
 end
 
 local block=pulse(b.blockAge,.025,.125)
 if block>0 then parts.larm.x=parts.larm.x+.35*block;parts.body.x=parts.body.x-.12*block;parts.head.x=parts.head.x-.10*block end
 local hurt=pulse(b.hurtAge,.03,.15)
 if hurt>0 then
  parts.body.x=parts.body.x-.18*hurt;parts.head.x=parts.head.x-.20*hurt
  parts.rarm.x=parts.rarm.x+.15*hurt;parts.larm.x=parts.larm.x+.15*hurt
 end
 local land=pulse(b.arrivalAge,.04,.12)
 if land>0 then
  parts.body.x=parts.body.x+.40*land;parts.rarm.x=parts.rarm.x+.25*land;parts.larm.x=parts.larm.x+.25*land
  if not b.airborne then parts.rleg.x=parts.rleg.x+.20*land;parts.lleg.x=parts.lleg.x-.15*land end
 end
 local skid=pulse(b.finishAge,.03,.12)
 if skid>0 and not b.airborne then parts.body.x=parts.body.x-.15*skid;parts.lleg.x=parts.lleg.x-.35*skid;parts.rleg.x=parts.rleg.x+.25*skid end
 
 local age=num(b.swapAge,INACTIVE)
 if age>=0 and age<.12 then parts.rarm.x=parts.rarm.x+.60*math.sin(pi*age/.12)end
 if b.deathProgress~=nil then

  local d=clamp(num(b.deathProgress,0),0,1)
  parts.rarm=mix(parts.rarm,e3(-.20,.10,.30),d);parts.larm=mix(parts.larm,e3(-.20,-.10,-.30),d)
  parts.head.x=lerp(parts.head.x,.15,d)
 end
 bound(parts)
 return parts,nil
end

function L.deathRoll(progress)
 local p=clamp(num(progress,0),0,1)
 return(pi/2)*easeIn(math.min(1,p/.6))
end
return L
