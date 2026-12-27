-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local profiles={
 cow={.77,.93,1.15},mooshroom={.71,.92,1.15},pig={1.15,1.04,.72},sheep={.96,.94,.93},
 chicken={1.61,.68,.62},wolf={.98,.82,.53},fox={1.17,.88,.58},
 cat={1.28,.73,.58},ocelot={1.16,.74,.61},horse={.62,.61,1.32},
 panda={.68,.81,1.18},parrot={1.54,.69,.40},
 rabbit={1.6,.57,.39},camel={.55,.54,1.41},irongolem={.43,.46,1.6},
 zombie={.61,1,.97},husk={.52,.88,1.2},skeleton={.89,.47,.48},
 creeper={.64,.66,.74},spider={1.3,.56,.37},witch={.79,.69,.93},
 enderman={.41,.31,.38},slime={1.17,.55,.58}}
local extra={rabbit=true,camel=true,irongolem=true,zombie=true,husk=true,skeleton=true,
 creeper=true,spider=true,witch=true,enderman=true,slime=true}
local serial=0
local function clamp(x)return math.max(0,math.min(1,x))end
local function quant(x,scale)return math.floor(x*scale+.5)/scale end
local function ease(t)t=clamp(t);return t*t*(3-2*t)end
local function pulse(t,mid,width)
 local v=math.abs(t-mid)/width
 if v<1 then return ease(1-v)end
 return 0
end
local function prepare(x,birth,tag)
 serial=serial+1
 local seed=((tag or serial)*.6180339887+birth*.137)%1
 local a={birth=birth,phase=seed*6.283185,rate=.92+seed*.16,period=6.2+seed*3.3,
  speed=0,lag=0,turn=0,at=-1,byName={}}
 for i,m in ipairs(x.models)do a.byName[m.name]=i end
 x.extraMotion=a
 return a
end
local function rotate(frames,idx,pitch,yaw,roll)
 if not idx then return end
 local v=frames[idx]
 if not v or not v.visible then return end
 local r=v.rotation;r.Pitch=r.Pitch+pitch;r.Yaw=r.Yaw+yaw;r.Roll=r.Roll+roll
end
local function update(s,frames,now)
 local profile=profiles[s.kind]
 if not profile then return end
 local k=s.kind
 if s.fixtureInputJ or s.deadAt or s.deathAt or s.usingBow or s.riding or s.mounted or s.capturing
    or s.fuse or s.poof or s.teleport107 or (extra[k] and
     (s.aggressive or s.attackPose or (s.attackStart and now-s.attackStart<.65)
       or (s.hitUntil or 0)>now or (s.flashUntil or 0)>now)) then
  if s.x4.extraMotion then s.x4.extraMotion.distant=true end
  return
 end
 local dist=s.detailDistance
 if not dist or dist>=2400 then
  local a=s.x4.extraMotion
  if a then a.distant=true end
  return
 end
 local x=s.x4;local born=s.bornAt or 0;local a=x.extraMotion
 if not a or a.birth~=born or (a.last and now<a.last)then a=prepare(x,born,s.motionSeed)end
 local input=x.input
 if a.distant then
  a.distant=nil;a.nearAt=now;a.at=-1;a.last=now;a.turn=input.headYaw or 0;a.calm=nil
  a.speed=input.walkAnimationSpeed or 0;a.lag=a.speed
 end
 local age=math.max(0,now-born)
 local walk=clamp(input.walkAnimationSpeed or 0)
 local gain=ease((2400-dist)/1400)*ease((now-(a.nearAt or born))/.35)
 local hurt=math.max(s.hitUntil or 0,s.flashUntil or 0)-now
 local active=s.panic or s.aggressive or s.flee101 or hurt>0 or (s.attackStart and now-s.attackStart<.6)
 local dt=math.max(0,math.min(.15,now-(a.last or now)));a.last=now
 local target=active and 0 or 1
 a.calm=(a.calm or target)+(target-(a.calm or target))*(1-math.exp(-15*dt))
 local yaw=input.headYaw or 0
 a.turn=a.turn+(yaw-a.turn)*(1-math.exp(-7*dt))
 a.speed=a.speed+(walk-a.speed)*(1-math.exp(-10*dt))
 a.lag=a.lag+(a.speed-a.lag)*(1-math.exp(-5*dt))
 
 if now>=a.at or now<a.at-.16 then
  local period=dist>1400 and .125 or 1/24
  a.at=now+period-.00001
  local t=age*a.rate;local p=a.phase
  local idle=1-ease(a.speed*2)
  local phase=(t+p)%a.period
  local calm=gain*a.calm;local free=calm*idle*ease((dist-600)/160)*clamp(1-math.abs(yaw)/35)
  local dip=pulse(phase,2.1,profile[3])
  
  local breath=pulse((t*profile[1]+p)%3.8,1.3,1.26)*idle
  local settle=(a.speed-a.lag)
  local gait=math.sin((input.walkAnimationPos or 0)*1.32)*a.speed
  a.tilt=calm*(.78*breath+settle*2.4)*profile[2]
  a.nod=calm*(breath*.65-gait*.85+settle*4)-free*dip*(s.kind=='chicken'and 13 or 6)
  a.peek=free*(pulse(phase,4.2,.74)*7-pulse(phase,4.97,.49)*3)
  a.follow=calm*math.max(-4,math.min(4,(yaw-a.turn)*.11))
  local swish=pulse(phase,2.95,1.26)*idle
  a.tail=calm*math.sin(t*3.2+p)*swish*6-a.follow
  if s.kind=='cat'or s.kind=='ocelot'then
   a.tip=quant(calm*math.sin(t*3.2+p-.8)*pulse(phase,3.18,1.26)*idle*8-a.follow,3)
  end
  a.ear=calm*(pulse(phase,3.44,.13)*12-pulse(phase,3.67,.10)*5)
  a.wing=calm*idle*6*pulse(phase,3.91,.44)
  if extra[k] then

   local rest=calm*idle
   local function beat(t0,width)return rest*pulse(phase,t0,width)end
   a.lean,a.accent,a.echo=0,0,0
   if k=='rabbit'then
    a.ear=12*beat(1.33,.36)-3*beat(1.77,.27)
    a.echo=9*beat(1.59,.4)
    a.accent=4*(beat(3.05,.14)+beat(3.37,.14))
   elseif k=='camel'then
    a.nod=a.nod*.68;a.lean=3*beat(3.4,1.1)
    a.tail=a.tail*1.4;a.ear=8*beat(4.83,.32)
   elseif k=='irongolem'then
    a.nod=a.nod*.55;a.peek=a.peek*.55;a.lean=2*beat(2.42,1.4)
    a.accent=2.5*beat(2.73,1.3)
   elseif k=='zombie'or k=='husk'then
    local sign=k=='husk'and -1 or 1
    a.lean=sign*(7*beat(2.56,.95)-2*beat(3.52,.46))
    a.accent=sign*3.2*beat(2.27,1.22)
   elseif k=='skeleton'then
    a.lean=4*beat(1.71,.31)-2*beat(2.08,.27);a.tilt=0
   elseif k=='spider'then
    a.peek=free*(8*pulse(phase,1.61,.31)-6*pulse(phase,2.23,.34))
    a.accent=2.4*beat(2.82,.77)
   elseif k=='creeper'then
    a.lean=6*beat(3.2,.73)-3*beat(4.14,.51);a.tilt=0
   elseif k=='witch'then
    a.accent=5*beat(1.34,.23)-3*beat(1.68,.21)
    a.echo=-3*beat(2.34,.74)+1.8*beat(3.05,.51)
   elseif k=='enderman'then
    a.tilt=0;a.nod=a.nod*.33
    a.lean=free*9*(ease((phase-1.5)/.36)-ease((phase-3.1)/.69))
   elseif k=='slime'then
    a.accent=rest*2.4*pulse(phase,2.25,1.15)
   end
   a.lean=quant(a.lean,3);a.accent=quant(a.accent,3);a.echo=quant(a.echo,3)
  end
  
  local precision=dist>1400 and 1.5 or 3
  a.tilt=quant(a.tilt,precision);a.nod=quant(a.nod,precision)
  a.peek=quant(a.peek,precision);a.follow=quant(a.follow,precision)
  a.tail=quant(a.tail,precision);a.ear=quant(a.ear,precision);a.wing=quant(a.wing,precision)
 end
 local m=a.byName
 rotate(frames,m.head,a.nod,a.peek,(a.lean or 0)-a.follow)
 rotate(frames,m.body,a.tilt,0,0)
 if k=='rabbit'then
  rotate(frames,m.left_ear,-a.ear,0,a.ear*.5)
  rotate(frames,m.right_ear,-a.echo,0,-a.echo*.5)
  rotate(frames,m.nose,a.accent,0,0)
 elseif k=='camel'then
  rotate(frames,m.tail,0,a.tail,0)
  rotate(frames,m.left_ear,0,0,a.ear);rotate(frames,m.right_ear,0,0,-a.ear*.5)
 elseif k=='witch'then
  rotate(frames,m.nose,a.accent,0,0);rotate(frames,m.hat3,a.echo,0,a.echo*.5)
 elseif k=='irongolem'or k=='zombie'or k=='husk'then
  rotate(frames,m.right_arm,a.accent,0,0);rotate(frames,m.left_arm,-a.accent*.55,0,0)
 elseif k=='spider'then
  rotate(frames,m.body1,a.accent,0,0)
 elseif k=='slime'then
  
  rotate(frames,m.cube,0,0,a.accent);rotate(frames,m.shell_cube,0,0,a.accent)
  rotate(frames,m.left_eye,0,0,a.accent);rotate(frames,m.right_eye,0,0,a.accent)
  rotate(frames,m.mouth,0,0,a.accent)
 elseif s.kind=='sheep'then
  rotate(frames,m.fur_head,a.nod,a.peek,-a.follow);rotate(frames,m.fur_body,a.tilt,0,0)
 elseif s.kind=='cat'or s.kind=='ocelot'then
  rotate(frames,m.tail1,0,a.tail,0);rotate(frames,m.tail2,0,a.tip,0)
 elseif s.kind=='fox'or s.kind=='wolf'or s.kind=='horse'then
  rotate(frames,m.tail,0,a.tail,0)
  rotate(frames,m.left_ear,0,0,a.ear);rotate(frames,m.right_ear,0,0,-.65*a.ear)
 elseif s.kind=='parrot'then
  rotate(frames,m.feather,a.ear*.55,0,0);rotate(frames,m.tail,a.tilt*2,0,0)
 elseif s.kind=='chicken'then
  rotate(frames,m.right_wing,0,0,a.wing);rotate(frames,m.left_wing,0,0,-a.wing)
  
  for i=1,#x.models do
   local part=x.models[i]
   if (part.name=='beak'or part.name=='red_thing')and part.parent==x.models[m.head].parent then
    rotate(frames,i,a.nod,a.peek,-a.follow)
   end
  end
 end
end
return update
