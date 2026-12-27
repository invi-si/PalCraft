-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(hud,log)
 local H={}
 function H:clear()
  if self.active then
   self.active=nil;hud.raid72Permutation=nil;hud.inventoryDirty=true
   log('MC72_HOTBAR restore visual_only=true')
  end
 end
 function H:start(now)
  if self.active then return false end
  self.active={untilAt=now+4,nextAt=now,step=0};return true
 end
 function H:tick(now)
  local a=self.active;if not a then return end
  if now>=a.untilAt then self:clear();return end
  if now>=a.nextAt then
   a.step=a.step+1;a.nextAt=now+.5;local shift=(a.step%8)+1;local p={}
   for i=1,9 do p[i]=((i-1+shift)%9)+1 end
   hud.raid72Permutation=p;hud.inventoryDirty=true
   if a.step==1 then log('MC72_HOTBAR start visual_only=true')end
  end
 end
 return H
end
