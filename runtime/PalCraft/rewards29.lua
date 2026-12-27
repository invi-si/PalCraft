-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B)
 local R={};local UE,N=ctx.UE,B.native;local J=dofile(ctx.base..'/json.lua')
 local bosses={MC_Warden=true,MC_Wither=true,MC_EnderDragon=true}
 local function guid(g)return string.format('%08X%08X%08X%08X',g.A&0xffffffff,g.B&0xffffffff,g.C&0xffffffff,g.D&0xffffffff)end
 function R:load()
  local scope=UE.worldScope65;if not scope or not scope.id then return end
  local path=scope:path('ender-star-rewards29');if self.path==path then return self.state end
  self.path=path;self.state=nil;self.locked=false
  local ok,s=pcall(scope.readRecord,scope,J,path)
  if ok and s==nil then self.state={version=1,paid={},captures={},queue={}};return self.state end
  if not ok or type(s)~='table'or s.version~=1 or type(s.paid)~='table'or type(s.captures)~='table'then self.locked=true;ctx.log('MC29_STAR_JOURNAL_INVALID');return end
  if s.queue~=nil and type(s.queue)~='table'then self.locked=true;return end
  for id,count in pairs(s.captures)do
   if type(id)~='string'or type(count)~='number'or count%1~=0 or count<0 then self.locked=true;return end
  end
  self.state=s;s.queue=s.queue or{};for _,status in pairs(s.paid)do if status~='paid'then self.locked=true end end
  return s
 end
 function R:save()
  if self.locked then return false end
  local scope=UE.worldScope65
  local ok,err=pcall(scope.writeRecord,scope,J,self.path,self.state)
  if not ok then self.locked=true;ctx.log('PC143_REWARD_LOCK '..tostring(err));return false end
  return true
 end
 function R:award(env,key)
  local s=self:load();if not s or self.locked or s.paid[key]then return false end
  local c=N:container(env,0);local space=false
  for i=0,c:Num()-1 do local slot=c:Get(i);local id=N:id(slot);if not id or(id=='MC_EnderStar'and slot:GetStackCount()<64)then space=true;break end end
  if not space then if not self.fullLogged then ctx.log('MC29_STAR_NO_SPACE key='..key);self.fullLogged=true end;return false end
  self.fullLogged=nil
  
  s.paid[key]='pending';if not self:save()then return false end;local before=N:count(env,'MC_EnderStar')
  local ok,err=pcall(N.add,N,env,'MC_EnderStar',1)
  if not ok or N:count(env,'MC_EnderStar')~=before+1 then self.locked=true;ctx.log('MC29_STAR_GRANT_AMBIGUOUS '..tostring(err));return false end
  s.paid[key]='paid';s.queue[key]=nil;B.dirty=true;if not self:save()then return false end
  if ctx.uiKit then ctx.uiKit:notify('Ender Star +1','Exchange with Bram for enchantment books')end
  ctx.log('MC29_STAR_AWARDED key='..key);return true
 end
 function R:enqueue(key)
  local s=self:load();if not s or self.locked or s.paid[key]or s.queue[key]then return false end
  s.queue[key]=true;return self:save()
 end
 function R:flush(env)
  local s=self:load();if not s or self.locked then return end
  for key in pairs(s.queue)do return self:award(env,key)end
 end
 function R:death(env,row)
  if not bosses[row.species]or row.owned108 then return false end
  local cp=row.parameter;if cp:GetIsCapturedProcessing()then return false end
  local p=cp:GetIndividualParameter();local owner=p.SaveParameter.OwnerPlayerUId
  if owner.A~=0 or owner.B~=0 or owner.C~=0 or owner.D~=0 then return false end
  local a,b=row.host:K2_GetActorLocation(),env.player:K2_GetActorLocation()
  if(a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2>10000^2 then return false end
  local key='defeat:'..row.species..':'..guid(p:GetPalId().InstanceId)
  self:enqueue(key);return self:flush(env)
 end
 function R:captures(env,counts)
  local s=self:load();if not s or self.locked then return end;local changed=false
  for id in pairs(bosses)do local count=counts[id]or 0;local previous=s.captures[id]
   if previous==nil then s.captures[id]=count;changed=true
   elseif count>previous then
    for n=previous+1,count do self:enqueue('capture:'..id..':'..n);s.captures[id]=n;changed=true end
   end
  end;if changed then self:save()end;self:flush(env)
 end
 return R
end
