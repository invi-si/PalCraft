-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local D={order={'PC31_JetDragon','PC31_IceHorse','PC31_KingBahamut_Dragon'}}
local ids={};for i,id in ipairs(D.order)do ids[id:lower()]={id=id,index=1119+i}end
function D.canonical(id)local r=type(id)=='string'and ids[id:lower()];return r and r.id end
function D.supplement(native,meta)
 local rows,have={},{};for i,r in ipairs(native or{})do rows[i]=r;have[r.id:lower()]=true end
 local added=0
 for _,id in ipairs(D.order)do if not have[id:lower()]then
  local m=meta(id);local index=ids[id:lower()].index
  rows[#rows+1]={id=id,name=m.name or id,index=index,suffix='',number=tostring(index),detail=0,
   label=type(m.label)=='string'and m.label~=''and m.label or id,icon=m.icon,supplement40=true,capture55=0,bonus55=0};added=added+1
 end end
 return rows,added
end
function D.apply(rows,seen)
 local changed=false
 for _,r in ipairs(rows or{})do local id=D.canonical(r.id);if id then
  local detail=math.max(math.min(tonumber(r.detail)or 0,2),seen[id]and 2 or 0)
  if r.detail~=detail then r.detail=detail;changed=true end
 end end
 return changed
end
function D.evidence(id,row)
 return D.canonical(id)~=nil and type(row)=='table'and row.seenAlive==true and row.observedDead~=true
  and type(row.name)=='string'and row.name~=''
end
function D.journal(J,storage)
 local M={locked=false}
 function M:load()
  if self.locked then return end;if self.state then return self.state end
  local ok,text,missing=pcall(storage.read)
  if not ok or(not text and not missing)then self.locked=true;return end
  if not text then self.state={version=1,seen={}};return self.state end
  local decoded,s=pcall(J.decode,text)
  if not decoded or type(s)~='table'or s.version~=1 or type(s.seen)~='table'then self.locked=true;return end
  for id,row in pairs(s.seen)do
   if D.canonical(id)~=id or type(row)~='table'or row.source~='observed_live_encounter'
    or type(row.at)~='number'or row.at~=row.at or row.at<0 or row.at==math.huge then self.locked=true;return end
  end
  self.state=s;return s
 end
 function M:seen()
  local s=self:load();local out={};if s then for id in pairs(s.seen)do out[id]=true end end;return out
 end
 function M:record(id,row,stamp)
  if not D.evidence(id,row)then return false,'not_evidence'end
  id=D.canonical(id);local s=self:load();if not s then return false,'journal_locked'end
  if s.seen[id]then return false,'already_seen'end
  if type(stamp)~='number'or stamp~=stamp or stamp<0 or stamp==math.huge then return false,'invalid_stamp'end
  local copy={version=1,seen={}};for k,v in pairs(s.seen)do copy.seen[k]=v end
  copy.seen[id]={source='observed_live_encounter',at=stamp}
  local encoded,text=pcall(J.encode,copy);if not encoded then self.locked=true;return false,'encode_failed'end
  local ok,written=pcall(storage.write,text)
  if not ok or not written then self.locked=true;self.state=nil;return false,'write_failed'end
  local read,back=pcall(storage.read)
  if not read or back~=text then self.locked=true;self.state=nil;return false,'verify_failed'end
  self.state=copy;return true
 end
 return M
end
return D
