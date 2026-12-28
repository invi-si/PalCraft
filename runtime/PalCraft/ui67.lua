-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,U)
 U.inventoryFit67=dofile(ctx.base..'/ui67_rules.lua').inventoryFit
 local rawIcons={}
 function U:rawIcon67(node,texture)
  if not ctx.valid(node)or not ctx.valid(texture)then return end
  local key=texture:GetAddress()..':'..texture:GetFullName();local a=node:GetAddress()
  if rawIcons[a]~=key then node:SetBrushFromTexture(texture,false);rawIcons[a]=key end
 end
 dofile(ctx.base..'/timers.lua').onEpoch('raw-icons67',function()rawIcons={}end)
 local nativeAtlasCells23={};local nativeAtlasNodes23={};local nativeAtlasMaterial23;local nativeAtlasUnavailable23=false
 do local names={};for name,path in pairs(dofile(ctx.base..'/native_icons.lua'))do if path:match('^/Game/Others/')or path:match('^/Game/Pal/')then names[#names+1]=name end end;table.sort(names)
  for i,name in ipairs(names)do nativeAtlasCells23[name:lower()]={((i-1)%32)/32,math.floor((i-1)/32)/64}end
 end
 function U:nativeAtlasHas338(path)
  if nativeAtlasUnavailable23 or type(path)~='string'then return false end
  local name=path:match('%.([^%.]+)$')or path:match('([^/]+)$')or path
  return nativeAtlasCells23[name:lower()]~=nil
 end
 function U:nativeAtlasIcon23(node,name)
  name=name:match('%.([^%.]+)$')or name:match('([^/]+)$')or name
  local cell=nativeAtlasCells23[name:lower()];if not cell or nativeAtlasUnavailable23 then return false end
  if not ctx.valid(nativeAtlasMaterial23)then
   local p='/Game/PalCraftNative23/M_NativeAtlas';nativeAtlasMaterial23=ctx.UE.Object(p..'.M_NativeAtlas')
   if not ctx.valid(nativeAtlasMaterial23)then nativeAtlasMaterial23=ctx.UE.GetAsset109(ctx.UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=ctx.UE.FindOrAddFName(p),AssetName=ctx.UE.FindOrAddFName('M_NativeAtlas')})end
   if not ctx.valid(nativeAtlasMaterial23)then nativeAtlasUnavailable23=true;ctx.log('MC_OWNER23_NATIVE_ATLAS_UNAVAILABLE fallback=individual');return false end
   if ctx.UE.texRuntime then ctx.UE.texRuntime:retain(nativeAtlasMaterial23)end;ctx.log('MC_OWNER23_NATIVE_ATLAS_READY icons=1825')
  end
  local address=node:GetAddress();local r=nativeAtlasNodes23[address];local full=node:GetFullName()
  if not r or r.name~=full or not ctx.valid(r.mid)then
   node:SetBrushFromMaterial(nativeAtlasMaterial23);local mid=node:GetDynamicMaterial();assert(ctx.valid(mid))
   mid:SetVectorParameterValue(ctx.UE.FindOrAddFName('UVScale'),{R=1/32,G=1/64,B=0,A=0})
   if ctx.UE.texRuntime then ctx.UE.texRuntime:retain(mid)end;r={name=full,mid=mid};nativeAtlasNodes23[address]=r
  else node:SetBrushFromMaterial(r.mid)end
  if r.icon~=name then r.mid:SetVectorParameterValue(ctx.UE.FindOrAddFName('UVOffset'),{R=cell[1],G=cell[2],B=0,A=0});r.icon=name end
  rawIcons[address]=nil;self:forgetGraph({node});node:SetVisibility(3);return true
 end
 dofile(ctx.base..'/timers.lua').onEpoch('native-atlas23',function()nativeAtlasNodes23={}end)
 function U:asset67(name)
  local p='/Game/MinecraftUI/T67/'..name;local a=ctx.UE.Object(p..'.'..name)
  if not ctx.valid(a)then a=ctx.UE.GetAsset109(ctx.UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=ctx.UE.FindOrAddFName(p),AssetName=ctx.UE.FindOrAddFName(name)})end
  if ctx.valid(a)then self:retainTexture(a);return a end
 end
 local tabs={{'Inventory','MC_CraftingTable','Inventory',96},{'Pals','PalSphere','Pals',74},{'PC','MC_Chest','Pal Box',92},{'Technology','MC_IronPickaxe','Technology',108},{'Quests','MC_PowerBook','Quests',108},{'Palpedia','MC_Bookshelf','Palpedia',100}}
 function U:navTabs(ns,env,kind)
  if not({Inventory=true,Pals=true,PC=true,Technology=true,Quests=true,Palpedia=true})[kind]then return end
  local _,unit=self:metrics(env);unit=kind=='Inventory'and ns.inventoryUnit67 or ns.unit67 or unit;ns.navKind=kind;ns.navRects={};self.env=env
  local inventory=kind=='Inventory';local x=inventory and-196 or-294;local y=inventory and-109 or-162
  local ko=ctx.UE.language57 and ctx.UE.language57.lang=='ko'
  local widths=ko and {76,46,78,55,62,65}or {74,45,61,80,57,65}
  local size=inventory and 12 or 16;local inset=inventory and 18 or 23
  if inventory then x=x-(ctx.UE.drawer67Shift or 0)end
  for i,t in ipairs(tabs)do
   local title=ko and t[1]=='Quests'and '퀘스트'or t[3]
   local w=inventory and widths[i]or t[4];local n=self:makeNode(ns,'Nav46_'..i,'Image');local icon=self:makeNode(ns,'Nav46Icon_'..i,'Image');local label=self:makeNode(ns,'Nav67Label'..i,'TextBlock')
   self:brush(n,t[1]==kind and'T_MC_UI_widget_button_disabled'or'T_MC_UI_widget_button');self:position(n,x,y,w,25,unit);n.Slot:SetZOrder(85);n:SetRenderOpacity(1)
   local tex=t[1]=='Palpedia' and self:asset('T_MC_Bookshelf')or self.items:icon(t[2]);self:icon(icon,tex,16,1);self:position(icon,x+3,y+(24-size)/2,size,size,unit);icon.Slot:SetZOrder(86);icon:SetRenderOpacity(1)
   self:position(label,x+inset,y+8,w-inset-2,12,unit);self:putText(label,self:trimLabel(title,w-inset-2));self:textStyle(label,unit,false);label.Slot:SetZOrder(86);label:SetRenderOpacity(1)
   ns.navRects[i]={x=x,y=y,w=w,h=25,kind=t[1],label=title,node=n};x=x+w+2
  end
 end
 local book=U.recipeBook
 function U:recipeBook(ns,env,B)
  book(self,ns,env,B)
  if not B.mode and B.size==2 and not B.creative and self.character67 then self.character67:paint(ns,env,B)end
 end
end
