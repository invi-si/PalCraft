-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(adapter)
 local P={serial=0}
 local function restore(p,why)
  if p.finished then return end
  p.released=p.released or{}

  for _,name in ipairs({'time','actor','input','overlay'})do
   if not p.released[name]then
    local ok,err=pcall(adapter.restore,name,p.snapshot,why)
    if ok then p.released[name]=true else adapter.log('MC72_PAUSE_RECOVER_ERROR part='..name..' '..tostring(err))end
   end
  end
  p.finished=p.released.time and p.released.actor and p.released.input and p.released.overlay
  if p.finished and P.active==p then P.active=nil end
  adapter.log('MC72_PAUSE_RECOVER reason='..why)
 end
 function P:start(snapshot)
  if self.active then return false,'already_active'end
  self.serial=self.serial+1
  local p={serial=self.serial,snapshot=snapshot};self.active=p

  local ok,handle=pcall(adapter.schedule,6000,function()if p.armed then restore(p,'independent_timeout')end;return true end)
  if not ok or not handle then self.active=nil;return false,'scheduler: '..tostring(handle)end
  p.armed=true
  local entered,why=pcall(adapter.enter,snapshot)
  if not entered then restore(p,'entry_error');return false,tostring(why)end
  return true
 end
 function P:finish(why)
  if self.active then restore(self.active,why or 'normal')end
 end
 return P
end
