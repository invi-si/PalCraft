-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(base,testWorld)
 local W={id=nil,testWorld=testWorld}
 function W:valid(id)return type(id)=='string'and #id==32 and id:match('^%x+$')~=nil end
 function W:path(stem,extension)
  assert(self:valid(self.id),'World identity not admitted')
  return base..'/'..stem..'-'..self.id..(extension or '.json')
 end
 function W:select(id,canChange,reset)
  if not self:valid(id)then return false end;id=id:upper()
  if id==self.id then return true end
  if not canChange then return false end
  local previous=self.id;self.id=id
  local ok,err=pcall(reset,id,previous)
  if not ok then self.id=nil;error(err)end
  self.keep142=nil;return true
 end

 local function present142(path)
  local f,err,code=io.open(path,'rb')
  if not f then assert(code==2,err or 'Cannot check mod state');return false end
  assert(f:close());return true
 end
 function W:publish142(path,temp)
  assert(self:valid(self.id)and path:sub(1,#base+1)==base..'/','Invalid state root')
  local leaf=path:sub(#base+2)
  assert(leaf:match('^[%w_%-]+%-'..self.id..'%.json$'),'Foreign state target')
  assert(temp==path..'.next142'or temp==path..'.slice142','Unexpected staging path')
  assert(present142(temp),'Missing checked state')
  local swap=path..'.swap142'
  local exists=present142(path)
  if exists then
   if present142(swap)then
    assert(not(self.keep142 and self.keep142[path]),'Preserve unresolved backup')
    assert(os.remove(swap))
   end
   assert(os.rename(path,swap))
  end
  local ok,reason=os.rename(temp,path)
  if not ok then
   if exists then os.rename(swap,path)end
   error(reason or 'State promotion failed')
  end
  if self.keep142 then self.keep142[path]=nil end
  
  if exists then os.remove(swap)end
 end
 function W:protect142(path)
  self.keep142=self.keep142 or{}
  self.keep142[path]=true
 end

 local function recordPath(self,path)
  if self:valid(self.id)then
   for _,stem in ipairs({'armor-enchants30','ender-star-rewards29','island-loot88','plains-trades-x8','bed-spawn','boss-skills230'})do
    if path==self:path(stem)then return end
   end
  end
  error('Foreign record path')
 end
 local function bytes(path)
  local f,err,code=io.open(path,'rb')
  if not f then assert(code==2,err or 'Record access denied');return nil end
  local text,reason=f:read('*a')
  assert(f:close());return assert(text,reason)
 end
 function W:readRecord(J,path)
  recordPath(self,path)
  local raw=bytes(path)
  if not raw then
   raw=bytes(path..'.swap142')
   if not raw then
    assert(not present142(path..'.tmp')and not present142(path..'.previous'),'Unresolved earlier receipt')
    return nil
   end
  end
  local row=J.decode(raw)
  assert(type(row)=='table'and row.version==1 and (not row.world or row.world==self.id),'Invalid mod record')
  return row
 end
 function W:writeRecord(J,path,state)
  recordPath(self,path)
  assert(state.version==1 and (not state.world or state.world==self.id),'Unexpected record identity')
  local b=J.encode(state)
  local q=path..'.next142'
  local f=assert(io.open(q,'wb'))
  local ok,err=f:write(b)
  if ok then ok,err=f:flush()end
  local closed,why=f:close()
  assert(ok,err);assert(closed,why)
  assert(bytes(q)==b and J.decode(b).version==1,'Record did not settle')
  self:publish142(path,q)
  return true
 end
 function W:testsAllowed()return self.id==self.testWorld end
 return W
end
