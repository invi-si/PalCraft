-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local Pose={}
Pose.names={'root','pelvis','spine_01','spine_02','spine_03','neck_01','head','upperarm_r','lowerarm_r','hand_r','upperarm_l','lowerarm_l','hand_l','thigh_r','foot_r','thigh_l','foot_l'}
local pi=math.pi
local function clamp(v,a,b)if v~=v then return a end;return math.max(a,math.min(b,v))end
local function num(v,d)if type(v)=='number'and v==v and v~=math.huge and v~=-math.huge then return v end;return d end
local function ease(t)t=clamp(t,0,1);return t*t*(3-2*t)end
local function lerp(a,b,t)return a+(b-a)*t end

function Pose.cameraGlance(head,camera,bodyYaw,yaw,pitch,age)
 local x,y,z=camera.X-head.X,camera.Y-head.Y,camera.Z-head.Z
 local flat=math.sqrt(x*x+y*y)
 if flat*flat+z*z<1 then return {x=pitch,y=yaw} end
 local relative=math.atan(y,x)-bodyYaw
 local aimYaw=clamp(math.atan(math.sin(relative),math.cos(relative)),-75*pi/180,75*pi/180)
 local aimPitch=clamp(-math.atan(z,flat),-.9,.9)
 local weight=ease(age/.16)*ease((1.40-age)/.24)
 return {x=lerp(pitch,aimPitch,weight),y=lerp(yaw,aimYaw,weight)}
end
local IDENT={X=0,Y=0,Z=0,W=1}
local MODES={idle=1,hover=1,descend=1,charge_tell=1,combo=1,draw=1,volley=1,guard=1,rage_mark=1,blink=1,tnt_rise=1,tnt_hold=1,tnt_drop=1,tnt_fuse=1,tnt_recover=1}
local PARTS={body=1,head=1,rarm=1,larm=1,rleg=1,lleg=1}

function Pose.sanitize(b)
 b=type(b)=='table'and b or{}
 local o={time=num(b.time,0),dt=clamp(num(b.dt,0),0,.1),speed=clamp(num(b.speed,0),0,2000),
  yaw=clamp(num(b.yaw,0),-75*pi/180,75*pi/180),pitch=clamp(num(b.pitch,0),-.9,.9),
  mode=MODES[b.mode]and b.mode or'idle',progress=clamp(num(b.progress,0),0,1),
  hit=math.floor(clamp(num(b.hit,1),1,3)),attack=clamp(num(b.attack,0),0,1),held=b.held==true,airborne=b.airborne==true,wholeBody=b.wholeBody,overrides={}}
 if type(b.overrides)=='table'then for part,v in pairs(b.overrides)do if PARTS[part]and type(v)=='table'then
  o.overrides[part]={x=num(v.x,nil),y=num(v.y,nil),z=num(v.z,nil)}end end end
 for _,key in ipairs({'actionAge','preCockAge','finishAge','hurtAge','blockAge','arrivalAge','shotAge','swapAge'})do o[key]=clamp(num(b[key],100),0,100)end
 o.preCock=b.preCock==true;o.dash=b.dash==true;o.glitch48=b.glitch48==true
 if b.deathProgress~=nil then o.deathProgress=clamp(num(b.deathProgress,0),0,1)end
 return o
end

function Pose.parts(M,b,limb)
 local amount=b.airborne and 0 or math.min(1,b.speed/500)
 local v={age=b.time*20,amount=amount,limb=limb or 0,yaw=b.yaw,pitch=b.pitch,held=b.held}
 if b.mode=='combo'then v.swing=b.attack>0 and b.attack or nil end
 if b.mode=='draw'or b.mode=='volley'then v.use='bow'end
 if b.mode=='guard'then v.shield=true end
 local p=M.pose(v)
 local out={body={x=p.body.x,y=p.body.y,z=p.body.z},head={x=p.head.x,y=p.head.y,z=p.head.z},
  rarm={x=p.rarm.x,y=p.rarm.y,z=p.rarm.z},larm={x=p.larm.x,y=p.larm.y,z=p.larm.z},
  rleg={x=p.rleg.x,y=p.rleg.y,z=p.rleg.z},lleg={x=p.lleg.x,y=p.lleg.y,z=p.lleg.z}}
 local whole=false
 local t=b.progress;local s=b.time
 if b.mode=='hover'then
  
  local sway=.05*math.sin(2*pi*.5*s)
  out.body={x=.10,y=0,z=.03*math.sin(2*pi*.25*s)}
  out.rarm={x=-.25+sway,y=0,z=.35};out.larm={x=-.25-sway,y=0,z=-.35}
  out.rleg={x=.18,y=0,z=.05};out.lleg={x=.10,y=0,z=-.05};whole=true
 elseif b.mode=='descend'then
  if t<.9 then local e=ease(t/.9);out.body={x=lerp(.10,.25,e),y=0,z=0};out.rarm={x=-.6,y=0,z=.4};out.larm={x=-.6,y=0,z=-.4}
   out.rleg={x=-.2,y=0,z=.04};out.lleg={x=-.2,y=0,z=-.04};whole=true
  else local e=math.sin((t-.9)/.1*pi) 
   out.body={x=.5*e,y=0,z=0};out.rarm.x=out.rarm.x+.4*e;out.larm.x=out.larm.x+.4*e end
 elseif b.mode=='charge_tell'then
  
  local e=ease(t)
  out.body={x=0,y=-.35*e,z=0};out.rarm={x=lerp(out.rarm.x,-2.4,e),y=-.35*e,z=.15*e};out.larm={x=lerp(out.larm.x,-.6,e),y=0,z=-.2*e}
  out.rleg={x=.25*e,y=0,z=.05};out.lleg={x=-.25*e,y=0,z=-.05}
 elseif b.mode=='combo'then
  local a=b.attack
  if b.hit==2 then 
   local w=math.sin(a*pi);out.body.y=-out.body.y;out.rarm.y=-(out.rarm.y)+.9*w-.45;out.rarm.z=out.rarm.z+.3*w
  elseif b.hit==3 then 
   local e=ease(a);out.rarm={x=lerp(-2.7,-.2,e),y=-.1,z=.1};out.body={x=.25*math.sin(a*pi),y=0,z=0}
   out.larm={x=lerp(-.4,-.1,e),y=0,z=-.15}
  end
 elseif b.mode=='draw'then
  
  out.rarm.y=out.rarm.y-.25*ease(t);out.body.y=-.15
 elseif b.mode=='volley'then out.body.y=-.15
 elseif b.mode=='guard'then out.body.y=.15;out.rleg={x=.1,y=0,z=.04};out.lleg={x=-.1,y=0,z=-.04}
 elseif b.mode=='rage_mark'then
  local e=ease(t);local shake=.04*math.sin(2*pi*20*s)
  out.body={x=-.1*e,y=0,z=shake};out.head.x=lerp(out.head.x,-.35,e)
  out.rarm={x=lerp(out.rarm.x,-2.8,e),y=0,z=.2};out.larm={x=lerp(out.larm.x,-2.8,e),y=0,z=-.2}
 elseif b.mode=='blink'then
  out.body={x=.35,y=0,z=0};out.rarm.x=out.rarm.x+.3;out.larm.x=out.larm.x+.3
 end

 if b.airborne then out.rleg={x=.08,y=0,z=.04};out.lleg={x=-.08,y=0,z=-.04}end
 for part,v in pairs(b.overrides)do local d=out[part]
  if v.x then d.x=v.x end;if v.y then d.y=v.y end;if v.z then d.z=v.z end
 end
 if b.wholeBody~=nil then whole=b.wholeBody==true end
 return out,whole
end

function Pose.solve(M,rest,down,parts,whole)
 local P0=rest.pelvis.Translation
 local B=M.euler(parts.body.x,parts.body.y,parts.body.z);local W=whole and B or IDENT
 local res={}
 local function put(n,q,t)res[n]={Rotation=M.mul(q,rest[n].Rotation),Translation=t,Scale3D={X=1,Y=1,Z=1}}end
 local function around(q,pivot,n)return M.add(pivot,M.rotate(q,M.sub(rest[n].Translation,pivot)))end
 local function moved(pivot)return M.add(P0,M.rotate(B,M.sub(pivot,P0)))end
 put('root',IDENT,rest.root.Translation)
 put('pelvis',whole and B or IDENT,rest.pelvis.Translation)
 for _,n in ipairs({'spine_01','spine_02','spine_03','neck_01'})do put(n,B,around(B,P0,n))end
 
 local H=M.mul(W,M.euler(parts.head.x,parts.head.y,parts.head.z))
 put('head',H,moved(rest.head.Translation))
 for _,s in ipairs({'r','l'})do local a=parts[s..'arm'];local S=rest['upperarm_'..s].Translation
  local qa=M.mul(W,M.mul(M.euler(a.x,a.y,a.z),down[s]));local Sp=moved(S)
  for _,n in ipairs({'upperarm_'..s,'lowerarm_'..s,'hand_'..s})do put(n,qa,M.add(Sp,M.rotate(qa,M.sub(rest[n].Translation,S))))end
 end
 for _,s in ipairs({'r','l'})do local g=parts[s..'leg'];local Hh=rest['thigh_'..s].Translation
  local ql=M.euler(g.x,g.y,g.z);local Hp=Hh;if whole then ql=M.mul(B,ql);Hp=moved(Hh)end
  for _,n in ipairs({'thigh_'..s,'foot_'..s})do put(n,ql,M.add(Hp,M.rotate(ql,M.sub(rest[n].Translation,Hh))))end
 end
 return res
end

function Pose.new(ctx,M)
 local P={limb=0};local Layer=ctx.base and dofile(ctx.base..'/raid47_visual.lua')or ctx.visual47
 local Layer48=ctx.base and dofile(ctx.base..'/raid48_visual.lua')or ctx.visual48
 function P:bind(mesh)
  local address,name=mesh:GetAddress(),mesh:GetFullName()
  if self.address==address and self.name==name and self.rest then self.mesh=mesh;return end
  self.address,self.name,self.mesh=address,name,mesh;self.rest={};self.fn={};self.down={};self.limb=0;self.prevParts=nil;self.key=nil;self.from=nil
  for _,n in ipairs(Pose.names)do local f=ctx.UE.FindOrAddFName(n);self.fn[n]=f;local t=mesh:GetBoneTransformByName(f,1)
   self.rest[n]={Rotation={X=t.Rotation.X,Y=t.Rotation.Y,Z=t.Rotation.Z,W=t.Rotation.W},Translation={X=t.Translation.X,Y=t.Translation.Y,Z=t.Translation.Z}}end
  for _,s in ipairs({'l','r'})do self.down[s]=M.down(M.sub(self.rest['hand_'..s].Translation,self.rest['upperarm_'..s].Translation))end
 end
 function P:tick(raw)
  if not ctx.valid(self.mesh)or not self.rest then return nil end
  local b=Pose.sanitize(raw)
  local cadence=math.min(2.2,math.max(1,b.speed/500))
  self.limb=self.limb+(b.airborne and 0 or math.min(1,b.speed/500))*b.dt*20*cadence
  local parts,whole=Pose.parts(M,b,self.limb)
  if Layer then local changed;parts,changed=Layer.apply(M,b,parts);if changed~=nil then whole=changed end end
  if Layer48 then parts=Layer48.apply(M,b,parts)end
  
  for part,v in pairs(b.overrides)do for _,axis in ipairs({'x','y','z'})do if v[axis]~=nil then parts[part][axis]=v[axis]end end end
  local key=b.mode..(b.mode=='combo'and b.hit or'')
  if self.key~=key then self.key=key;self.from=self.prevParts;self.fade=0;self.fadeTime=b.mode=='combo'and b.hit==3 and .05 or .1 end
  
  local contactMode=Layer and(b.mode=='combo'or b.mode=='guard'or b.mode=='rage_mark')or Layer48 and Layer48.active(b)
  if self.from and b.dt>0 and b.mode~='blink'and not contactMode and not(raw and raw.snap)then
   self.fade=self.fade+b.dt;local w=ease(self.fade/self.fadeTime)
   for part,target in pairs(parts)do local old=self.from[part]
    for _,axis in ipairs({'x','y','z'})do target[axis]=old[axis]+(target[axis]-old[axis])*w end
   end
   if w>=1 then self.from=nil end
  else self.from=nil end
  local copy={};for part,v in pairs(parts)do copy[part]={x=v.x,y=v.y,z=v.z}end;self.prevParts=copy
  local res=Pose.solve(M,self.rest,self.down,parts,whole)
  for _,n in ipairs(Pose.names)do self.mesh:SetBoneTransformByName(self.fn[n],res[n],1)end
  self.snapshot={mode=b.mode,parts=parts,whole=whole};return res
 end
 
 function P:handBasis(side)return M.inv(M.mul(self.down[side],self.rest['hand_'..side].Rotation))end
 return P
end

function Pose.fromRules(s,b,now,extra)
 extra=extra or{}
 local age=now-(s.actionAt or now);local dur=s.duration or 1
 local out={time=extra.time or now,dt=extra.dt,speed=b.speed,yaw=extra.yaw,pitch=extra.pitch,held=b.held,airborne=b.airborne,overrides=extra.overrides,actionAge=age,dash=s.action=='charge'}
 for _,key in ipairs({'glitch48','preCock','preCockAge','finishAge','hurtAge','blockAge','arrivalAge','shotAge','swapAge'})do out[key]=extra[key]end
 if s.phase=='guardians'then out.mode='hover'
 elseif s.phase=='descent'then out.mode='descend';out.progress=(now-s.phaseAt)/(s.descentSeconds or 2.4)
 elseif s.action=='windup'then out.mode='charge_tell';out.progress=age/dur
 elseif s.action=='blink_mark'then out.mode='rage_mark';out.progress=age/dur
 elseif s.action=='blink'then out.mode='blink'
 elseif s.action=='combo'then
  local gap=s.phase=='rage'and .32 or .45
  out.mode='combo';out.hit=math.min(3,math.floor(age/gap)+1);out.attack=math.min(1,(age-(out.hit-1)*gap)/gap)
 elseif s.action=='draw' or s.action=='copy_aim' then out.mode='draw';out.progress=age/dur
 elseif s.action=='volley' or s.action=='copy_loose' then out.mode='volley'
 elseif s.action=='guard' or s.action=='copy_guard' then out.mode='guard'
 elseif s.action and s.action:find('tnt_',1,true)then out.mode=s.action;out.progress=age/dur
 else out.mode='idle'end
 return out
end

return Pose
