-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(UE,log,now)
 now=now or os.clock
 local P={waits={},failed={}}
 function P:ready(key,p,radius,probe)
  if self.failed[key]then return nil end
  local value

  if UE.restoreReady109 and not UE.restoreReady109(p,radius)then self.waits[key]=nil;return nil end
  value=probe()
  if value then
   if self.waits[key]then log('MC109C_PLACEMENT_RESUMED key='..key)end
   self.waits[key]=nil;return value
  end
  local at=now()
  if not self.waits[key]then self.waits[key]=at;log('MC109C_PLACEMENT_WAIT key='..key)end
  if at-self.waits[key]>=3 then
   self.failed[key]=true;log('MC109C_PLACEMENT_FAILED key='..key..' reason=support-timeout3s')
  end
 end

 function P:streamed(key,p,radius,probe)
  local jobs=self.pending
  if not jobs then jobs={};self.pending=jobs end
  local at=now()
  local job=jobs[key]
  if job and at<job.due then return end
  if not job then job={};jobs[key]=job end
  if UE.restoreReady109 and not UE.restoreReady109(p,radius)then
   job.due=at+.2;job.since=nil;return
  end
  local value=probe()
  if value then
   if job.slow then log('PC138_SUPPORT_RESUMED key='..key)end
   jobs[key]=nil;return value
  end
  job.since=job.since or at
  local age=at-job.since
  if not job.slow and age>=3 then
   job.slow=true;log('PC138_SUPPORT_DEFERRED key='..key)
  end
  job.due=at+(age>=3 and 1.5 or age>=.5 and .4 or .1)
 end
 function P:reset()self.waits={};self.failed={};self.pending=nil end
 return P
end
