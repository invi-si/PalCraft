-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(Rules,AI,A)
 local C={}
 local kinds={MC_Zombie='zombie',MC_Skeleton='skeleton',MC_Creeper='creeper',
  MC_Spider='spider',MC_Slime='slime',MC_Enderman='enderman',
  MC_Warden='warden',MC_Wither='wither',MC_EnderDragon='enderdragon'}
 function C:new(now)return{schedule=Rules.new(now),rows={},nextTick=now}end
 local function discardPrepared(job)
  if not job or not job.prepared then return end
  for _,member in pairs(job.prepared)do pcall(A.destroy,A,member,false)end
  job.prepared=nil
 end
 function C:clear(s,poof)
  if not s then return end
  if s.panel then pcall(A.panelClose,A,s.panel);s.panel=nil end
  discardPrepared(s.pending)
  for _,row in ipairs(s.rows)do pcall(A.destroy,A,row,poof)end
  s.rows={};Rules.clear(s.schedule);s.pending=nil;if A.clearShots then pcall(A.clearShots,A)end
 end
 
 local function liveRows(s)local n=0;for _,r in ipairs(s.rows)do if r.actor then n=n+1 end end;return n end
 function C:begin(s,now,theme,boss)
  if s.pending then return false,'pending'end
  local roster
  if boss then
   if not Rules.bosses[boss]or s.schedule.boss then return false,'boss_busy'end
   if #s.schedule.horde>=Rules.cap then return false,'capacity'end
   roster={Rules.bosses[boss]}
  else roster=Rules.plan(s.schedule,now,theme);if not roster then return false,'unavailable'end end
  if liveRows(s)+#roster>AI.cap then return false,'capacity'end

  local positions={}
  local anchor=not boss and A.prepareHordeMember and A.spawnAnchor and A:spawnAnchor()
  for i=1,anchor and 1 or #roster do
   positions[i]=A:spawnPosition(i,#roster,boss,kinds[roster[i]],anchor)
   if not positions[i]then return false,'no_safe_tile'end
  end
  local panel=A:panelOpen(boss,roster[1],positions[1]);if not panel then return false,'panel_unavailable'end
  local windup=boss=='warden' and 1.65 or AI.windup
  s.panel=panel;s.pending={roster=roster,boss=boss,positions=positions,windup=windup,untilAt=now+windup}

  if A.prepareHordeMember then s.pending.prepared={};s.pending.nextMember=1 end
  if anchor and #roster>1 then s.pending.anchor=anchor;s.pending.nextTile=2;s.pending.firstTick=true end
  return true
 end
 function C:spawnPending(s,now)
  local job=s.pending;if not job or now<job.untilAt then return end
  local crowded=liveRows(s)+#job.roster>AI.cap
  if not crowded and job.prepared and job.nextMember<=#job.roster then return end
  A.panelClose(A,s.panel);s.panel=nil
  local created={}
  
  if crowded then discardPrepared(job);s.pending=nil;return end
  if A.tileClear then for i,id in ipairs(job.roster)do
   if not A:tileClear(job.positions[i],kinds[id])then discardPrepared(job);s.pending=nil;return end
  end end
  A.rows=s.rows
  for i,id in ipairs(job.roster)do
   if liveRows(s)>=AI.cap then break end
   local position=job.positions[i]
   local row=AI.new(assert(kinds[id]),now,position,job.boss~=nil)

   if not job.boss then row.expires=now+48+i*.46 end
   if job.prepared then
    local member=job.prepared[i]
    for k,v in pairs(row)do member[k]=v end
    row=member;job.prepared[i]=nil
   end
   s.rows[#s.rows+1]=row;created[#created+1]=row
   if job.prepared then A:reveal(row)else A.create(A,row)end
   row.emergeUntil=now+(job.boss=='warden' and .72 or .38)
   if A.render then A:render(row,now)end
  end
  discardPrepared(job);s.pending=nil
  if job.boss then assert(Rules.startBoss(s.schedule,now,job.boss,created[1]))
  else Rules.commit(s.schedule,now,created)end
 end
 function C:tick(s,now,target)
  A.rows=s.rows
  local job=s.pending
  if job and job.nextTile then
   if job.firstTick then job.firstTick=nil
   else
    local i=job.nextTile
    local p=A:spawnPosition(i,#job.roster,nil,kinds[job.roster[i]],job.anchor)
    if p then
     job.positions[i]=p
     job.nextTile=i<#job.roster and i+1 or nil
    else
     A:panelClose(s.panel);s.panel=nil;discardPrepared(job);s.pending=nil
    end
   end
  elseif job and job.prepared and job.nextMember<=#job.roster and liveRows(s)+#job.roster<=AI.cap then
   local i=job.nextMember;local member=job.prepared[i]
   if not member then member={kind=kinds[job.roster[i]],p=job.positions[i],boss=job.boss~=nil};job.prepared[i]=member end
   if A:prepareHordeMember(member)then job.nextMember=i+1 end
  end
  if A.render then for _,row in ipairs(s.rows)do A:render(row,now) end end
  if now<s.nextTick then return end;s.nextTick=now+AI.step
  if A.update then A:update(now)end
  if s.pending and A.pullSlot then A:pullSlot(s.panel,math.min(1,1-(s.pending.untilAt-now)/s.pending.windup))end
  self:spawnPending(s,now)
  local kept={}
  for _,row in ipairs(s.rows)do
   
   if row.hp<=0 and not row.deadAt then row.deadAt=now;if A.hurt then A:hurt(row,now,true,target)end end
   local cmd
   if row.deadAt then cmd={remove=now>=row.deadAt+(row.boss and .3 or 1)}
   elseif (row.emergeUntil and now<row.emergeUntil) or (row.arc and now<row.arc.untilAt) then cmd={yaw=row.yaw or 0,speed=0}
   elseif row.knockbackUntil and now<row.knockbackUntil then cmd={yaw=row.yaw or 0,speed=0}
   else
    local landed=row.arc;row.arc=nil;cmd=AI.decide(row,now,target)
    if landed and landed.kind=='spider' then cmd.goal=nil;cmd.arc=nil;cmd.attack='spider' end
   end
   if cmd.remove then row.retired104=true;A.destroy(A,row,true);if s.schedule.boss and s.schedule.boss.handle==row then s.schedule.boss=nil end
   else
    if not row.deadAt then
     if cmd.teleport and A.teleport and A:teleport(row,now,target)then cmd.goal=nil;cmd.arc=nil end
     if cmd.goal then
      local p=cmd.arc and A.arcMove and A:arcMove(row,cmd.goal,cmd.arc,now) or (not cmd.arc and A.move(A,row,cmd.goal))
      if p then row.previous=row.p;row.p=p;row.movedAt=now;if not cmd.arc then row.moveDuration=.1 end else cmd.speed=0 end
     end
     A.pose(A,row,now,cmd)
     if A.soundTick then A:soundTick(row,now,cmd)end
     if cmd.attack then A.attack(A,row,cmd.attack,target)end
    end
    kept[#kept+1]=row
   end
  end
  s.rows=kept;A.rows=s.rows;Rules.prune(s.schedule,function(row)return row.hp>0 and not row.retired104 end)
 end
 function C:hit(s,target)
  local row=A.pickHit(A,s.rows,target);if not row then return false end
  local now=os.clock();local lethal=AI.hit(row)
  if lethal then row.deadAt=now;row.dead=true end
  if A.hurt then A:hurt(row,now,lethal,target)end
  return true
 end
 return C
end

