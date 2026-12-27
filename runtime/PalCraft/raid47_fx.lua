-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local F={};local V,UE,M=ctx.valid,ctx.UE,ctx.M
 local function vec(p)return{X=p.X,Y=p.Y,Z=p.Z}end
 function F:burst(s,e,kind,p,options)
  if UE.effects66 then return UE.effects66:emit(e,kind,vec(p),nil,options)end
 end
 function F:clear(s)
  if V(s.pearl47)then s.pearl47:SetVisibility(false,false)end
  if s.marker47 and UE.effects66 and UE.effects66.clear then UE.effects66:clear(s.marker47)end
  s.marker47=nil;s.fxPlan47=nil;s.pearlStart47=nil;s.fxGlitch48=nil
 end
 function F:mark(s,e,plan,now,duration)
  self:clear(s)
  local glitch=plan.family=='cardinal'or plan.family=='cardinal_return';s.fxGlitch48=glitch
  if not glitch and not V(s.pearl47)and not s.pearlUnavailable47 then
   local ok,c,scale=pcall(ctx.makePearl,s)
   if ok and V(c)then s.pearl47,s.pearlScale47=c,scale else s.pearlUnavailable47=true end
  end
  s.fxPlan47=plan;s.fxAt47=now;s.fxDuration47=duration
  local p=vec(plan.point)
  if not plan.point.airborne then p.Z=p.Z-plan.halfHeight+8 end
  local _,serial=self:burst(s,e,glitch and'raid_glitch_mark'or'raid_pearl_mark',p,{duration=duration+(glitch and.05 or.08)});s.marker47=serial
 end
 function F.arc(from,to,t)
  t=math.max(0,math.min(1,t))
  return{X=from.X+(to.X-from.X)*t,Y=from.Y+(to.Y-from.Y)*t,Z=from.Z+(to.Z-from.Z)*t+480*t*(1-t)}
 end
 function F:tick(s,e,now)
  local plan=s.fxPlan47;if not plan then return end
  if s.timeline.action~='blink_mark'then self:clear(s);return end
  if s.fxGlitch48 or not V(s.pearl47)then return end
  local progress=math.max(0,math.min(1,(now-s.fxAt47)/s.fxDuration47))
  local hand=s.mesh:GetBoneTransformByName(UE.FindOrAddFName('hand_l'),0).Translation
  local p=vec(hand)
  if progress>=.35 then
   s.pearlStart47=s.pearlStart47 or vec(hand)
   p=F.arc(s.pearlStart47,plan.point,(progress-.35)/.65)
  end
  local yaw=0;if V(e.controller)then yaw=e.controller:GetControlRotation().Yaw end
  local q=M.mul(M.axis(0,0,1,math.rad(yaw)),M.axis(1,0,0,(now-s.fxAt47)*math.pi*4))
  _G.MC_OUT_K('K2_SetWorldTransform',s.pearl47,{Rotation=q,Translation=p,Scale3D=s.pearlScale47},false,{},true)
  s.pearl47:SetVisibility(true,false)
 end
 function F:arrive(s,e,before,point)
  local glitch=s.fxGlitch48
  self:clear(s);self:burst(s,e,glitch and'raid_glitch_depart'or'raid_pearl_depart',before);self:burst(s,e,glitch and'raid_glitch_arrive'or'raid_pearl_arrive',point)
 end
 function F:cancel(s,e)
  local plan=s.fxPlan47;self:clear(s)
  if plan then self:burst(s,e,'raid_pearl_shatter',plan.point)end
 end
 function F:death(s,e)
  self:clear(s)
  local p=vec(s.state.position);p.Z=p.Z+80;self:burst(s,e,'death',p)
 end
 return F
end
