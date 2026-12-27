-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local R={raiseDelay=.25,axeDisable=5,arc=180}
function R.step(s,input,now)
 if s.uid~=input.uid then s.uid=input.uid;s.since=nil;s.disabledUntil=0 end
 local down=input.held and input.ready and input.durability>0 and now>=(s.disabledUntil or 0)
 if down then s.since=s.since or now else s.since=nil end
 s.raised=down==true;s.blocking=s.raised and now-s.since>=R.raiseDelay
 return s.blocking
end
function R.front(position,yaw,source)
 if not source then return false end
 local x,y=source.X-position.X,source.Y-position.Y
 if x*x+y*y<.0001 then return false end
 return x*math.cos(math.rad(yaw))+y*math.sin(math.rad(yaw))>0
end
function R.hit(s,hit,now)
 if not s.blocking or now<(s.disabledUntil or 0)or hit.bypass or not R.front(hit.position,hit.yaw,hit.source)then return false end
 local wear=math.max(1,math.min(32,1+math.floor(math.sqrt(math.max(0,hit.power or 0)))))
 if hit.axe then s.disabledUntil=now+R.axeDisable;s.blocking=false;s.raised=false;s.since=nil end
 return true,wear
end
return R
