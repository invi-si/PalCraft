-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local left={0,.14625,.48,.83375,1,1,1,.92266,.73375,.49797,.28,.13078,.04625,.00859,0}
local right={0,.10125,.39,.78875,1,1,1,.92734,.74875,.52328,.31,.15609,.06125,.01328,0}
local tempo={fox=.93,pig=1.05,sheep=1.13,cow=1.24,mooshroom=1.22,wolf=.95,
 chicken=.78,cat=1.19,ocelot=1.02,horse=1.09,panda=1.32,parrot=.83}
local function sample(curve,f)
 local n=math.floor(f)
 if n<0 or n>=14 then return 0 end
 return curve[n+1]+(curve[n+2]-curve[n+1])*(f-n)
end
local function choose(a)
 a.seed=(a.seed*48271)%2147483647
 return a.seed/2147483647
end
local function reset(a,birth,now)
 a.birth=birth;a.seed=1+math.floor((a.index*.61803399+birth*.2831)%1*2147483645)
 a.start=now+.55+choose(a)*3.75;a.last=now;a.next=now;a.second=false;a.hurt=nil
end
local function write(a,r,g,b)
 if a.r==r and a.g==g and a.b==b then return 0 end
 a.mid:SetVectorParameterValue(a.name,{R=r,G=g,B=b,A=1})
 a.r=r;a.g=g;a.b=b
 return 1
end
local function step(a,s,now)
 local birth=s.bornAt or 0
 if a.birth~=birth or now<a.last then reset(a,birth,now)end
 a.last=now
 local distance=s.detailDistance
 if not distance or distance>=1450 or s.fixtureInputJ or s.deadAt or s.capturing then
  return write(a,0,0,0)
 end
 if now<a.next then return 0 end
 local hurt=s.hitUntil or 0
 if hurt>now and hurt~=a.hurt then
  a.hurt=hurt;a.start=now;a.second=false
 end
 local frame=(now-a.start)*60/a.tempo
 if frame>=14 then
  local double=not a.second and frame<25 and choose(a)<.14 and not s.aggressive
  a.second=double
  a.start=now+(double and .09 or 2.45+3.55*choose(a))*a.tempo
  frame=-1
 end
 local r,g=0,0
 if frame>=0 then r=sample(left,frame);g=sample(right,frame)
 elseif s.aggressive or s.panic then r=.17;g=.17 end
 
 local gaze=0
 if a.front and distance<800 then
  local yaw=(s.headYaw or 0)-(s.x4.input.headYaw or 0)
  gaze=math.max(-3,math.min(3,math.floor(yaw/10+.5)))*.08
 end
 local fade=math.max(0,math.min(1,(1450-distance)/350))
 local function quant(z)return math.floor(z*fade*16+.5)/16 end
 a.next=now+(frame>=0 and 1/60 or 1/24)-.00001
 return write(a,quant(r),quant(g),gaze)
end
return function(ctx)
 local UE=ctx.UE
 local F={serial=0,missing={}}
 function F:apply(s,i,m,owner)
  local k=s.kind
  if not owner or UE.disableFacialMotion or not tempo[k]or self.missing[k]then return end
  if m.name~=(k=='wolf'and'real_head'or'head')then return end
  local name='M_PC_Eye_'..k
  local ok,mat=pcall(owner.asset,owner,'/Game/PCFace/'..name..'.'..name)
  if not ok or not ctx.valid(mat)then self.missing[k]=true;ctx.log('PC_FACE original material '..k);return end
  local c=s.parts[i]
  local made,mid=pcall(function()return c:CreateDynamicMaterialInstance(0,mat,UE.FindOrAddFName('None'))end)
  if not made or not ctx.valid(mid)then self.missing[k]=true;return end
  self.serial=self.serial+1
  s.x4.face={index=self.serial,mid=mid,tempo=tempo[k],r=0,g=0,b=0,name=UE.FindOrAddFName('EyePose'),
   front=k~='horse'and k~='parrot'and k~='chicken'and k~='mooshroom'}
  return mid
 end
 function F:tick(s,now)
  local a=s.x4.face
  if not a then return 0 end
  local ok,n=pcall(step,a,s,now)
  if ok then return n end
  pcall(write,a,0,0,0)
  s.x4.face=nil;ctx.log('PC_FACE disabled '..s.kind..' '..tostring(n))
  return 0
 end
 return F
end
