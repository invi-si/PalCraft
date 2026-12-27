-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B)
 local A={};local UE,N,V=ctx.UE,B.native,ctx.valid;local J=dofile(ctx.base..'/json.lua')
 function A:load()
  local scope=UE.worldScope65;if not scope or not scope.id then return end
  local path=scope:path('armor-enchants30');if path==self.path then return self.state end
  self.path=path;self.state=nil;self.locked=false
  local ok,s=pcall(scope.readRecord,scope,J,path)
  if ok and s==nil then self.state={version=1,items={}};return self.state end
  if not ok or type(s)~='table'or s.version~=1 or type(s.items)~='table'then self.locked=true;ctx.log('MC30_ARMOR_JOURNAL_INVALID');return end
  for uid,row in pairs(s.items)do
   if type(uid)~='string'or not uid:match('^%x+:%x+$')or type(row)~='table'or type(row.id)~='string'or(row.passive~='PC_ProtectionI'and row.passive~='PC_UnbreakingI')then self.locked=true;return end
  end
  self.state=s;return s
 end
 function A:save()
  assert(not self.locked)
  return UE.worldScope65:writeRecord(J,self.path,self.state)
 end
 function A:lookup(uid,id)
  local s=self:load();local row=s and not self.locked and s.items[uid]
  return row and row.id==id and row.passive or nil
 end
 function A:available(env)
  if not self:load()or self.locked then return false,'Armor enchant records unavailable'end
  if not env then return false,'Player not ready'end
  local cp=env.player.CharacterParameterComponent;local address=cp:GetAddress()
  if self.checked~=address then
   self.checked=address;self.supported=false
   
   cp:GetClass():ForEachProperty(function(p)if p:GetFullName():match('IntProperty .-:DefenseUp$')then self.supported=true end end)
  end
  return self.supported,self.supported and nil or'Native temporary defense modifier unavailable'
 end
 function A:modifier(env,desired)
  local cp=env.player.CharacterParameterComponent;local address=cp:GetAddress()
  local state=self.binding
  if state and state.address~=address then self.binding=nil;state=nil end
  if desired==0 and not state then return true end
  local current=cp.DefenseUp;assert(type(current)=='number'and math.abs(current)<=10000,'Invalid temporary defense modifier')
  if not state then state={address=address,base=current,own=0};self.binding=state
  elseif current~=state.last then

   state.base=current
  end
  local target=state.base+desired
  if current~=target then cp.DefenseUp=target end;state.own=desired;state.last=target
  if desired==0 then self.binding=nil end
  return true
 end
 function A:release(env)
  if not self.binding then return end
  local cp=env.player.CharacterParameterComponent
  if cp:GetAddress()==self.binding.address and cp.DefenseUp==self.binding.last then cp.DefenseUp=self.binding.base;ctx.log('MC30_ARMOR_RELEASE defense_channel='..self.binding.base)end
  self.binding=nil
 end
 function A:apply(env,row,bookSlot,passive)
  local ready,why=self:available(env);if not ready then return false,why end
  local s=self:load();if s.items[row.uid]then return false,'This armor already has an enchantment'end
  N:dispose(env,bookSlot,1)
  s.items[row.uid]={id=row.id,passive=passive}
  local ok,err=pcall(self.save,self)
  if not ok then s.items[row.uid]=nil;self.locked=true;N:add(env,passive=='PC_ProtectionI'and'MC_ProtectionBook'or'MC_UnbreakingBook',1);ctx.log('MC30_ARMOR_SAVE_ERROR '..tostring(err));return false,'Record failed; book returned'end
  B.dirty=true;ctx.phaseA.inventoryDirty=true
  ctx.log('MC30_ARMOR_ENCHANT uid='..row.uid..' id='..row.id..' passive='..passive)
  return true,'Enchanted! Bonus follows this armor item.'
 end
 function A:tick(env,E)
  local s=self:load();if not s or self.locked then return end
  local desired,total,boots=0,0,0;local seen={};local c=N:container(env,4)
  for i=0,c:Num()-1 do
   local slot=c:Get(i)
   local row=E:item(slot)
   if row and row.armor and row.durability>0 and not seen[row.uid]then
    seen[row.uid]=true
    if row.enchant=='PC_ProtectionI'then desired=math.min(20,desired+10)end
    if UE.armor219 then
     if row.id and row.id:match('Boots$')then boots=math.max(boots,UE.armor219(row.id))
     else total=total+UE.armor219(row.id)end
    end
   elseif not row and UE.armor219 and N.id then
    local id=N:id(slot)
    if id and id:match('^MC_%a+Boots$')then
     local out={}
     if not _G.MC_OUT_K('TryGetDynamicItemData',slot,out)or not V(out.OutDynamicItemData)
       or out.OutDynamicItemData:GetDurability()>0 then boots=math.max(boots,UE.armor219(id))end
    end
   end
  end
  if UE.defense219 then desired=desired+UE.defense219(env.player,total+boots)end
  if desired>0 then local ready=self:available(env);if not ready then return end end
  self:modifier(env,desired);self.bonus=desired
 end
 function A:forget()self.binding=nil;self.checked=nil;self.bonus=0 end
 return A
end
