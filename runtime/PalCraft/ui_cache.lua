-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local C={entries={},names={'WBP_MCInventory2','WBP_MCInventory3','WBP_MCChest','WBP_MCFurnace','WBP_MCProduction','WBP_MCOptions','WBP_MCDeath','WBP_MCGameMenu','WBP_MCPals','WBP_MCPC','WBP_MCTechnology','WBP_MCPalpedia'}}
 local allowed={};for _,n in ipairs(C.names)do allowed[n]=true end

 local warm={'WBP_MCGameMenu','WBP_MCDeath','WBP_MCPalpedia','WBP_MCTechnology'}
 local T=dofile(ctx.base..'/timers.lua')
 function C:hide(w)
  if not ctx.valid(w)then return end
  w.bIsFocusable=false;w:SetRenderOpacity(0);w:SetVisibility(3)
  if w:IsInViewport()then w:RemoveFromParent()end
 end
 local function same161(r)
  if not ctx.valid(r.widget)then return false,'root_invalid'end
  local ok,same=pcall(function()return(not r.address or r.widget:GetAddress()==r.address)and(not r.name or r.widget:GetFullName()==r.name)end)
  if not ok or not same then return false,'root_identity'end
  return true
 end
 function C:intact(r)
  local same,why=same161(r);if not same then return false,why end
  for k,n in pairs(r.nodes or{})do if type(n)=='userdata'and not ctx.valid(n)then return false,'node:'..tostring(k)end end
  return true
 end

 function C:root()
  local ok,err=pcall(function()
   local lib=self.library
   if not ctx.valid(lib)then
    local gi=ctx.UE.GetGameInstance();assert(ctx.valid(gi),'GameInstance unavailable')
    local cls=StaticFindObject('/Script/Engine.ObjectLibrary');assert(ctx.valid(cls),'ObjectLibrary class unavailable')
    lib=ctx.UE.Object('/Script/Engine.Default__GameplayStatics'):SpawnObject(cls,gi);assert(ctx.valid(lib),'library spawn failed')
    local refs={}
    gi.ReferencedObjects:ForEach(function(_,v)local got,x=pcall(function()return v:get()end);x=got and x or v;if ctx.valid(x)then refs[#refs+1]=x end end)
    refs[#refs+1]=lib;gi.ReferencedObjects=refs;self.library=lib
   end
   local list={};for _,r in pairs(self.entries)do if same161(r)then list[#list+1]=r.widget end end
   lib.Objects=list
  end)
  if not ok and not self.rootLogged then self.rootLogged=true;ctx.log('MC58_UI_CACHE_ROOT_UNAVAILABLE '..tostring(err))end
  return ok
 end
 function C:get(env,name,kind,prebuild)
  if not allowed[name]then return ctx.create(env,name,kind,prebuild)end
  local r=self.entries[name];local scale=ctx.scale and ctx.scale(env);local language=ctx.locale and ctx.locale()
  if r then
   local whole,why=self:intact(r)
   local resize=r.scale~=scale or r.language~=language
   local mismatch=r.identity and env.identity and r.identity~=env.identity
   if not whole or resize or mismatch or r.epoch~=ctx.epoch()then

    if same161(r)then
     if ctx.retire then pcall(ctx.retire,r)end
     pcall(self.hide,self,r.widget)
    end
    local cache=ctx.UE and ctx.UE.widgetNodes58
    if cache and r.address and cache[r.address]and cache[r.address].nodes==r.nodes then cache[r.address]=nil end
    self.entries[name]=nil;r=nil;self.rootDirty=true
    if resize then ctx.log('MC53_UI_SCALE_REBUILD name='..name..' scale='..tostring(scale))
    else ctx.log('MC58_UI_CACHE_REBUILD name='..name..' reason='..(why or 'owner'))end
   end
  end
  if not r or r.epoch~=ctx.epoch()or not ctx.valid(r.widget)then
   r=assert(ctx.create(env,name,kind,true));r.nodes=ctx.widgets(r.widget);r.scale=scale;r.language=language
   r.address=r.widget:GetAddress();r.name=r.widget:GetFullName();self.entries[name]=r;self.rootDirty=true
  end
  if self.rootDirty then
   if self:root()then self.rootDirty=nil end
  end
  r.reused=r.used==true
  if prebuild then self:hide(r.widget)else
   r.used=true;if not r.widget:IsInViewport()then r.widget:AddToViewport(200)end
   r.widget:SetVisibility(0);r.widget:SetRenderOpacity(1)
  end
  return r
 end
 function C:start(env)
  if self.started==ctx.epoch()then return end;self.started=ctx.epoch();local epoch=self.started;local i=1
  T.loop(1,function()
   if epoch~=ctx.epoch()or ctx.quiesced()then return true end

   local current=ctx.environment();if not current then return false end
   if ctx.primeReady and not ctx.primeReady(current)then return false end
   if i>#warm and i==#warm+1 then
    i=i+1
    local cover=ctx.UE and ctx.UE.loadingCover51
    if cover and cover.at and not self.entries.WBP_MCInventory2 then

     local ok,why=pcall(self.get,self,current,'WBP_MCInventory2','inventory',true)
     if not ok then ctx.log('MC161_SHELL_SKIPPED '..tostring(why):sub(1,100))end
     return false
    end
   end
   if i>#warm then
    self.ready=true;ctx.log('MC51_UI_PREBUILT count='..#warm..' epoch='..epoch..' closed_graphs_detached=true catalogs_on_first_open=true');return true
   end
   local name=warm[i]
   
   if self.entries[name]then i=i+1;return false end
   local r=self:get(current,name,'inventory',true)
   if self.prime then self.prime(current,r,name)end
   self:hide(r.widget)
   i=i+1
   return false
  end,'ui-prebuild')
 end
 function C:retire()
  for _,r in pairs(self.entries)do
   if same161(r)then
    if ctx.retire then pcall(ctx.retire,r)end
    pcall(self.hide,self,r.widget)
   end
  end
  self.entries={};self.ready=nil;self.started=nil
  if ctx.valid(self.library)then pcall(function()self.library.Objects={}end)end
 end

 T.onEpoch('ui-cache',function()C.entries={};C.ready=nil;C.started=nil;C.coverReleasedL=nil;C.rootDirty=true end)
 return C
end
