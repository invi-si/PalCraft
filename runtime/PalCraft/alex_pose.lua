-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local M=dofile(ctx.base..'/steve_motion.lua');local P={}
 local names={'root','pelvis','spine_01','spine_02','spine_03','neck_01','head','upperarm_r','lowerarm_r','hand_r','upperarm_l','lowerarm_l','hand_l','thigh_r','foot_r','thigh_l','foot_l'}
 function P:bind(mesh)
  local address,name=mesh:GetAddress(),mesh:GetFullName()
  if self.address==address and self.name==name and self.rest then self.mesh=mesh;return end
  self.address,self.name=address,name
  self.mesh=mesh;self.sent256={};self.rest={};self.names={};self.down={};self.at=os.clock()
  for _,n in ipairs(names)do local f=ctx.UE.FindOrAddFName(n);self.names[n]=f;local t=mesh:GetBoneTransformByName(f,1);self.rest[n]={Rotation={X=t.Rotation.X,Y=t.Rotation.Y,Z=t.Rotation.Z,W=t.Rotation.W},Translation={X=t.Translation.X,Y=t.Translation.Y,Z=t.Translation.Z},Scale3D={X=1,Y=1,Z=1}}end
  for _,s in ipairs({'l','r'})do self.down[s]=M.down(M.sub(self.rest['hand_'..s].Translation,self.rest['upperarm_'..s].Translation))end
 end
 function P:track(player,p,facing,behavior)
  local dx,dy,dz=player.X-p.X,player.Y-p.Y,player.Z-p.Z-90
  local d2=dx*dx+dy*dy+dz*dz
  if d2>=15000^2 then self.gazeAt=nil;return end
  if d2>3000^2 and not (behavior and (behavior.work or behavior.offer or behavior.rest or (behavior.speed or 0)>0))then
   local nextIn=d2>6500^2 and .96 or .26
   if self.gazeAt and os.clock()-self.gazeAt<nextIn then return end
  end
  local now=os.clock();local dt=math.min(.12,math.max(0,now-(self.gazeAt or now-.1)))
  if not self.gazeAt then self.gazeYaw,self.gazePitch=0,0 end
  self.gazeAt=now
  local yaw,pitch=0,0
  if d2<800^2 then
   local angle=(math.deg(math.atan(dy,dx))-facing+180)%360-180
   local blend=math.max(0,math.min(1,(800-math.sqrt(d2))/250,(140-math.abs(angle))/50))
   yaw=math.max(-75,math.min(75,angle))*blend
   pitch=-math.max(-40,math.min(40,math.deg(math.atan(dz-18,math.sqrt(dx*dx+dy*dy)))))*blend
  end
  local gain=1-math.exp(-10*dt)
  self.gazeYaw=self.gazeYaw+math.max(-180*dt,math.min(180*dt,(yaw-self.gazeYaw)*gain))
  self.gazePitch=self.gazePitch+math.max(-120*dt,math.min(120*dt,(pitch-self.gazePitch)*gain))
  self:tick(self.gazeYaw,self.gazePitch,behavior)
 end
 function P:tick(yaw,pitch,behavior)
  if not ctx.valid(self.mesh)then return end
  local now=os.clock();local dt=math.min(.1,now-(self.last or now));self.last=now;behavior=behavior or{}
  local amount=math.min(1,(behavior.speed or 0)/500);self.limb=(self.limb or 0)+amount*dt*20
  local pose=M.pose({age=(now-self.at)*20,amount=amount,limb=self.limb,yaw=math.rad(yaw),pitch=math.rad(pitch),swing=behavior.swing or 0,use=behavior.use,shield=behavior.shield,held=behavior.held})
  local function put(n,q,p)local r=self.rest[n]
   p=p or r.Translation
   local a=self.sent256[n]
   if a and now-a.at<.75 and math.abs(q.X-a.x)+math.abs(q.Y-a.y)+math.abs(q.Z-a.z)+math.abs(q.W-a.w)<.0005
    and math.abs(p.X-a.px)+math.abs(p.Y-a.py)+math.abs(p.Z-a.pz)<.02 then return end
   self.sent256[n]={x=q.X,y=q.Y,z=q.Z,w=q.W,px=p.X,py=p.Y,pz=p.Z,at=now}
   self.mesh:SetBoneTransformByName(self.names[n],{Rotation=M.mul(q,r.Rotation),Translation=p or r.Translation,Scale3D={X=1,Y=1,Z=1}},1)end
  put('head',M.euler(pose.head.x,pose.head.y,0))
  for _,s in ipairs({'r','l'})do local a=pose[s..'arm'];local q=M.mul(M.euler(a.x,a.y,a.z),self.down[s]);local origin=self.rest['upperarm_'..s].Translation
   for _,n in ipairs({'upperarm_'..s,'lowerarm_'..s,'hand_'..s})do put(n,q,M.add(origin,M.rotate(q,M.sub(self.rest[n].Translation,origin))))end
  end
  for _,s in ipairs({'r','l'})do local a=pose[s..'leg'];local q=M.euler(a.x,a.y,a.z);local origin=self.rest['thigh_'..s].Translation
   for _,n in ipairs({'thigh_'..s,'foot_'..s})do put(n,q,M.add(origin,M.rotate(q,M.sub(self.rest[n].Translation,origin))))end
  end
  self.snapshot={age=(os.clock()-self.at)*20,yaw=yaw,pitch=pitch,pose=pose}
 end
 return P
end
