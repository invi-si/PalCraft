-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B)
 local E={books={MC_PowerBook='PC_PowerI',MC_ProtectionBook='PC_ProtectionI',MC_UnbreakingBook='PC_UnbreakingI'},names={PC_PowerI='Power I (+10% weapon damage)',PC_ProtectionI='Protection I (+10% defense)',PC_UnbreakingI='Unbreaking I (25% less wear)'},wear={}}
 local N,UE,V=B.native,ctx.UE,ctx.valid
 E.armor=dofile(ctx.base..'/armor30.lua')(ctx,B)
 local function str(v)return type(v)=='string'and v or v:ToString()end
 local function values(a)
  local list={};local function add(v)local ok,x=pcall(function()return v:get()end);list[#list+1]=ok and x or v end
  if type(a)=='table'then for _,v in ipairs(a)do add(v)end else a:ForEach(function(_,v)add(v)end)end;return list
 end
 local function guid(g)return string.format('%08X%08X%08X%08X',g.A&0xffffffff,g.B&0xffffffff,g.C&0xffffffff,g.D&0xffffffff)end
 function E:item(slot)
  if not V(slot)or slot:IsEmpty()then return end
  if B.data then local static=B:data(N:id(slot));if not V(static)or static.Durability<=0 then return end end
  local out={};if not _G.MC_OUT_K('TryGetDynamicItemData',slot,out)or not V(out.OutDynamicItemData)then return end
  local d=out.OutDynamicItemData;local class=d:GetClass():GetFullName()
  local weapon=class:find('DynamicWeaponItemData',1,true)~=nil;local armor=class:find('DynamicArmorItemData',1,true)~=nil
  if not weapon and not armor then return end
  local max=d:GetMaxDurability();if max<=0 then return end
  local native=slot:GetItemId();local uid=guid(native.DynamicId.CreatedWorldId)..':'..guid(native.DynamicId.LocalIdInCreatedWorld)
  local list={};local enchant
  for _,v in ipairs(values(d:GetPassiveSkillList()))do local id=str(v);list[#list+1]=id;if self.names[id]then enchant=id end end
  if armor then enchant=E.armor:lookup(uid,N:id(slot)) end
  return{slot=slot,data=d,id=N:id(slot),uid=uid,weapon=weapon,armor=armor,passives=list,enchant=enchant,durability=d:GetDurability(),max=max}
 end
 function E:eligible(row,book)
  if not row then return false,'Choose a durable weapon or armor' end
  if row.enchant then return false,'This item already has an enchantment' end
  local p=self.books[book];if not p then return false,'Unknown book'end
  if p=='PC_PowerI'and not row.weapon then return false,'Power requires a weapon'end
  if p=='PC_ProtectionI'and not row.armor then return false,'Protection requires armor'end
  return true
 end
 function E:list(env,book)
  self.armor:available(env)
  local rows={};for _,kind in ipairs({0,3,4})do local c=N:container(env,kind)
   for i=0,c:Num()-1 do local row=self:item(c:Get(i));if row then row.kind=kind;row.index=i;row.allowed,row.reason=self:eligible(row,book);rows[#rows+1]=row end end
  end
  table.sort(rows,function(a,b)if a.allowed~=b.allowed then return a.allowed end;if a.kind~=b.kind then return a.kind<b.kind end;return a.index<b.index end)
  return rows
 end
 function E:apply(env,book,bookSlot,targetKind,targetIndex,uid)
  if not self.books[book]or not V(bookSlot)or N:id(bookSlot)~=book or bookSlot:GetStackCount()<1 then return false,'Book moved; reopen the panel'end
  if targetKind~=0 and targetKind~=3 and targetKind~=4 then return false,'Invalid equipment slot'end
  local row=self:item(N:container(env,targetKind):Get(targetIndex));if not row or row.uid~=uid then return false,'Equipment moved; select it again'end
  local allowed,why=self:eligible(row,book);if not allowed then return false,why end
  if row.armor then
   local ok,msg=self.armor:apply(env,row,bookSlot,self.books[book]);if ok and self.books[book]=='PC_UnbreakingI'then self.wear[uid]=row.durability end
   return ok,msg
  end

  N:dispose(env,bookSlot,1)
  local ok,added=pcall(row.data.AddPassiveSkill,row.data,UE.FindOrAddFName(self.books[book]))
  local after=self:item(row.slot);local present=after and after.enchant==self.books[book]
  if not present then N:add(env,book,1);ctx.log('MC29_ENCHANT_REJECT id='..row.id..' native='..tostring(ok and added));return false,'Native passive rejected; book returned'end
  B.dirty=true;ctx.phaseA.inventoryDirty=true
  if after.enchant=='PC_UnbreakingI'then self.wear[uid]=after.durability end
  ctx.log('MC29_ENCHANT_APPLIED uid='..uid..' id='..row.id..' passive='..after.enchant)
  return true,'Enchanted! Re-equip to refresh native stats.'
 end
 function E:tick(env)

  local nextWear={}
  for _,kind in ipairs({3,4})do local c=N:container(env,kind)
   for i=0,c:Num()-1 do local row=self:item(c:Get(i))
    if row and row.enchant=='PC_UnbreakingI'then
     local now=row.durability;local before=self.wear[row.uid]
     if before and now>0 and now<before then now=math.min(row.max,now+(before-now)*.25);row.data:SetDurabilityInternal(now)end
     nextWear[row.uid]=now
    end
   end
  end;self.wear=nextWear
  self.armor:tick(env,self)
  if UE.enchantRewards29 then UE.enchantRewards29:flush(env)end
 end
 local T=dofile(ctx.base..'/timers.lua');local at=0
 T.frame('enchant29-wear',function()
  if os.clock()<at then return end;at=os.clock()+.5
  if ctx.quiesced()or ctx.busy()then return end;local env=ctx.environment();if env then E:tick(env)end
 end)
 T.onEpoch('enchant29',function()E.wear={};E.armor:forget();at=0 end)
 return E
end
