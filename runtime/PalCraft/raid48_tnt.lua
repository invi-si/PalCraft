-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local N={radius=2500,size=30};local V,M=ctx.valid,ctx.M

 N.reach=math.ceil(N.size*50*math.sqrt(3));N.lift=N.reach+100
 local corner=M.mul(M.axis(0,1,0,-math.atan(1/math.sqrt(2))),M.axis(1,0,0,math.pi/4))
 local function vec(p)return{X=p.X,Y=p.Y,Z=p.Z}end
 local function mix(a,b,t)return{X=a.X+(b.X-a.X)*t,Y=a.Y+(b.Y-a.Y)*t,Z=a.Z+(b.Z-a.Z)*t}end
 local function distance(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)end
 local function ease(t)t=math.max(0,math.min(1,t));return t*t*(3-2*t)end
 function N.power(base,d)
  if type(d)~='number'or d~=d or d<0 or d>N.radius then return 0 end
  return math.max(1,math.floor(base*1.6*(1-.65*d/N.radius)))
 end
 
 local function warning(s,centre)
  if not ctx.warning or (centre and s.tntWarningFailed)then return end
  local ok,err=pcall(ctx.warning,s,centre,N.radius)
  if not ok and not s.tntWarningFailed then
   s.tntWarningFailed=true;ctx.event('TNT_BOUNDARY_UNAVAILABLE',{error=tostring(err):sub(1,120)})
  end
 end
 function N:clear(s)
  local b=s.tnt48
  if b and b.saved and V(s.actor)and V(s.actor.CharacterMovement)then
   local move=s.actor.CharacterMovement
   move.GravityScale=b.saved.gravity;move:SetMovementMode(b.saved.mode,0)
  end
  if V(s.tntComponent48)then s.tntComponent48:SetVisibility(false,false)end
  if ctx.flash then ctx.flash(s,false)end
  if b and b.released then warning(s,nil)end
  s.tnt48=nil
 end
 function N:begin(s,e,target,now)
  self:clear(s)
  local function reject(reason,detail)
   self.why=self.why or{};local key=reason..':'..tostring(detail or'')
   if not self.why[key]then self.why[key]=true;ctx.event('TNT_NO_RISE_REASON',{id=reason,error=detail and tostring(detail):sub(1,120)or nil})end
   return false
  end
  local probe,snapshot,opt=ctx.probe(s,e,target);if not probe then return reject('probe')end
  local start=vec(s.actor:K2_GetActorLocation())

  local top,why
  for _,lift in ipairs({950,750,550,400})do
   local p={X=start.X,Y=start.Y,Z=math.max(start.Z,snapshot.pos.Z)+lift}
   
   why=not probe.capsuleClear(p)and'capsule'or probe.sweep(start,p)<.999 and'sweep'or nil
   if not why then top=p;break end
  end
  if not top then
   return reject(why)
  end
  local c=s.tntComponent48
  if not V(c)then
   local ok,value=pcall(ctx.make,s)
   if not ok or not V(value)then return reject('visual',not ok and value or'invalid component')end
   c=value;s.tntComponent48=c
  end
  local move=s.actor.CharacterMovement;if not V(move)then return reject('movement')end
  s.tnt48={at=now,start=start,top=top,probe=probe,opt=opt,saved={gravity=move.GravityScale,mode=move.MovementMode}}
  move:StopMovementImmediately();move.GravityScale=0;move:SetMovementMode(5,0)
  c:SetVisibility(true,false);if ctx.mark then ctx.mark(c)end;ctx.event('TNT_RISE',{position=start})
  return true
 end
 function N:drop(s,e,target,now)
  local b=s.tnt48;if not b or b.released then return false end
  local q=vec(target:K2_GetActorLocation());local floor=b.probe.floor(q)
  
  if not floor then return false end
  local landing={X=q.X,Y=q.Y,Z=floor+N.reach}
  if not b.probe.inBounds({X=landing.X,Y=landing.Y,Z=floor+3})then return false end
  b.released=now;b.from=vec(s.tntComponent48:K2_GetComponentLocation());b.landing=landing;b.last=vec(b.from)
  b.explodeAt=now+1.55
  warning(s,{X=q.X,Y=q.Y,Z=floor})
  ctx.sound('entity.tnt.primed',b.from,e)
  ctx.event('TNT_DROP',{position=b.from,landing=landing,fuse=1.55})
  return true
 end
 function N:cancelDrop(s)
  local b=s.tnt48;if not b then return end;b.cancelled=true;b.delivered=true
  if b.released then warning(s,nil)end
  if V(s.tntComponent48)then s.tntComponent48:SetVisibility(false,false)end
 end
 function N:explode(s,e,now)
  local b=s.tnt48;if not b or b.delivered or not b.released then return end
  
  b.delivered=true;s.tntComponent48:SetVisibility(false,false)
  warning(s,nil)
  local centre=vec(b.impact or b.landing);centre.Z=centre.Z-N.reach
  if ctx.phantoms then ctx.phantoms(s,centre,self.radius)end
  ctx.burst(e,centre);ctx.sound('entity.generic.explode',centre,e)
  local targets=ctx.targets(s,e,centre,self.radius);local count=0
  for i=1,math.min(32,#targets)do
   local target=targets[i]
   if V(target)and target~=s.actor and V(target.CharacterParameterComponent)and not target.CharacterParameterComponent:IsDead()then
    local p=vec(target:K2_GetActorLocation());local d=distance(centre,p)
    if d<=self.radius and ctx.line(s,e,centre,p,target)then
     local power=N.power(ctx.basePower(),d)
     if power>0 then ctx.damage(s,target,p,power);count=count+1 end
    end
   end
  end
  ctx.event('TNT_EXPLODE',{position=centre,attempted=count})
 end
 function N:tick(s,e,target,now,dt)
  local b=s.tnt48;if not b then return false end
  local action=s.timeline.action
  if not action:find('tnt_',1,true)then self:clear(s);return false end
  local actor=s.actor;local current=vec(actor:K2_GetActorLocation());local goal=b.top
  if action=='tnt_rise'then goal=mix(b.start,b.top,ease((now-b.at)/.7))
  elseif action=='tnt_recover'then
   b.returnAt=b.returnAt or now;goal=mix(b.top,b.start,ease((now-b.returnAt)/.6))
  end
  if not ctx.move(s,e,current,goal,b.probe)then self:clear(s);return false end
  actor.CharacterMovement:StopMovementImmediately()
  if b.cancelled then return true end
  local p
  if not b.released then
   local head=s.mesh:GetBoneTransformByName(ctx.fname('head'),0).Translation
   p={X=head.X,Y=head.Y,Z=head.Z+N.lift}
  elseif not b.delivered then
   local progress=math.max(0,math.min(1,(now-b.released)/.65));p=mix(b.from,b.landing,progress*progress)
   if b.impact then p=b.impact else
    
    local from={X=b.last.X,Y=b.last.Y,Z=b.last.Z-N.reach};local to={X=p.X,Y=p.Y,Z=p.Z-N.reach}
    local hit=ctx.bombSweep(s,e,from,to,50)
    if hit then
     b.impact=vec(hit);b.impact.Z=b.impact.Z+N.reach;p=b.impact
     warning(s,hit)
     ctx.event('TNT_IMPACT',{position=p})
    end
   end
   b.last=vec(p)
   if now>=b.explodeAt then self:explode(s,e,now);return true end
  else return true end
  local pulse=b.released and(1+.025*math.sin((now-b.released)*22))or 1
  if ctx.flash then
   local rate=b.released and b.explodeAt-now<.5 and 8 or 4
   local flashing=(b.released or action=='tnt_hold')and math.floor((now-(b.released or b.at))*rate)%2==1
   ctx.flash(s,flashing==true)
  end
  
  local spin=(now-b.at)*1.2+(b.released and(now-b.released)*2.4 or 0)
  _G.MC_OUT_K('K2_SetWorldTransform',s.tntComponent48,{Rotation=M.mul(M.axis(0,0,1,spin),corner),Translation=p,Scale3D={X=self.size*pulse,Y=self.size*pulse,Z=self.size*pulse}},false,{},true)
  s.tntComponent48:SetVisibility(true,false)
  return true
 end
 return N
end
