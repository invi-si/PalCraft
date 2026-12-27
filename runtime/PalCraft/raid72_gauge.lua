-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local V=ctx.valid;local G={rows={},hooks={}}
 local classes={'WBP_BossEnemyHPGauge_C','WBP_RaidBossAreaStatusWorldHUD_C'}
 function G:clear()
  local any=false
  for _,row in pairs(self.rows)do any=true;pcall(function()
   if V(row.widget)and row.widget:GetFullName()==row.name and row.widget:GetRenderOpacity()==0 then row.widget:SetRenderOpacity(row.opacity)end
  end)end
  self.rows={};self.nextAt=nil;self.pending=nil
  if any then ctx.log('MC72_NATIVE_GAUGE restored')end
 end
 
 function G:forget()self.rows={};self.nextAt=nil;self.pending=nil end
 function G:observe(w)
  if not V(w)then return end
  local name=w:GetFullName()
  if name:find('Default__',1,true) or self.rows[name]then return end
  self.rows[name]={widget=w,name=name,opacity=w:GetRenderOpacity()}
  ctx.log('MC72_NATIVE_GAUGE hidden '..name:match('[^%.]*$'))
 end
 function G:watch(class,w)
  if self.hooks[class]~=nil or type(NotifyOnNewObject)~='function'then return end
  local ok=pcall(function()
   local path=assert(w:GetClass():GetFullName():match('^%S+ (/[^ ]+)$'))
   assert(path:sub(-#class)==class)
   NotifyOnNewObject(path,function(created)
    
    if self.pending then self.pending[#self.pending+1]=created end
   end)
  end)
  self.hooks[class]=ok
  ctx.log('MC72_NATIVE_GAUGE discovery '..class..' '..(ok and 'on_create' or 'poll'))
 end
 function G:update(active,now)
  if not active then self:clear();return end
  self.pending=self.pending or{}
  for i,w in ipairs(self.pending)do self:observe(w);self.pending[i]=nil end
  if now>=(self.nextAt or 0)then
   for _,class in ipairs(classes)do
    for _,w in ipairs(FindAllOf(class)or{})do
     if V(w)then self:watch(class,w);self:observe(w)end
    end
   end

   self.nextAt=now+(self.hooks[classes[1]] and self.hooks[classes[2]] and 2 or .15)
  end
  for name,row in pairs(self.rows)do
   if V(row.widget)and row.widget:GetFullName()==name then
    if row.widget:GetRenderOpacity()~=0 then row.widget:SetRenderOpacity(0)end
   else self.rows[name]=nil end
  end
 end
 return G
end
