-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B,E)
 local P={};local U,V=ctx.uiKit,ctx.valid;local View=dofile(ctx.base..'/ui67_view.lua')
 function P:hide()
  if self.ns then for k,n in pairs(self.ns)do if k:sub(1,4)=='S67_'and V(n)then U:visible(n,1)end end end
  self.open=false;self.rows=nil;self.bookSlot=nil
 end
 function P:show(env,entry,ns,unit)
  self.open=true;self.book=entry.id;self.bookSlot=entry.slot;self.page=0;self.selected=nil;self.message=nil;self.parent=ns;self.unit=math.min(unit,2.1)
  if self.nodeParent~=ns then self.ns={};self.nodeParent=ns end
  
  setmetatable(self.ns,{__index=ns});self:paint(env)
 end
 function P:paint(env)
  self.rows=E:list(env,self.book);local ns=self.ns;local v=View(ctx,U,ns,self.unit)
  v:fill('E29Shade',-190,-116,380,232,'201626');v:sprite('E29Panel',-188,-114,376,228,'T_MC_UI_panel')
  v:text('E29Title',-176,-103,350,E.names[E.books[self.book]])
  v:fill('E29Glint',-176,-108,352,1,'A873CF')
  v:text('E29Hint',-176,-87,350,'Choose one item. Its other passives are preserved.')
  for n=1,6 do local i=self.page*6+n;local row=self.rows[i];if row then
   local y=-67+(n-1)*23;v:button('E29Item'..n,-176,y,352,B:label(row.id)..(row.enchant and' [Enchanted]'or''),'item:'..i,not row.allowed,self.selected==row.uid,21)
  end end
  local chosen;for _,row in ipairs(self.rows)do if row.uid==self.selected then chosen=row end end
  v:button('E29Prev',-176,76,24,'<','prev',self.page==0);v:button('E29Next',-148,76,24,'>','next',(self.page+1)*6>=#self.rows)
  v:button('E29Apply',-112,76,207,'Enchant this item','apply',not chosen or not chosen.allowed)
  v:button('E29Back',103,76,73,'Back','back');v:text('E29Message',-176,99,352,self.message or'One enchantment per item; no rerolls.',true,nil,1)
  v:finish()
 end
 function P:click(env,x,y,right)
  if not self.open then return false end;if right then return true end
  x=x*(B.uiUnit/self.unit);y=y*(B.uiUnit/self.unit)
  for _,r in ipairs(self.ns.buttons67 or{})do if x>=r.x and x<r.x+r.w and y>=r.y and y<r.y+r.h and not r.disabled then
   local a=r.action
   if a=='back'then self:hide();B.dirty=true
   elseif a=='prev'then self.page=math.max(0,self.page-1);self:paint(env)
   elseif a=='next'then self.page=self.page+1;self:paint(env)
   elseif a:match('^item:')then local row=self.rows[tonumber(a:sub(6))];self.selected=row and row.uid;self:paint(env)
   elseif a=='apply'then
    local chosen;for _,row in ipairs(self.rows)do if row.uid==self.selected then chosen=row end end
    if chosen then local ok,msg=E:apply(env,self.book,self.bookSlot,chosen.kind,chosen.index,chosen.uid);self.message=msg;if ok then self.bookSlot=nil;self.selected=nil end;self:paint(env)end
   end;break
  end end;return true
 end
 return P
end
