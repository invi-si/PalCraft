-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,U)
 local UE,valid=ctx.UE,ctx.valid
 local L=dofile(ctx.base..'/creative_layout.lua')
 local T=dofile(ctx.base..'/timers.lua')
 local atlas=dofile(ctx.base..'/catalog_atlas22_data.lua');local atlasNodes={};local atlasMaterial
 function U:catalogAtlasHas(id)return self.catalogAtlasEnabled~=false and atlas.icons[id]~=nil end
 function U:prepareCatalog338()
  if self.catalogAtlasEnabled==false then return false end
  if not valid(atlasMaterial)then
   local package='/Game/PalCraftCatalog22/M_CatalogAtlas';local path=package..'.M_CatalogAtlas'
   atlasMaterial=StaticFindObject(path)
   if not valid(atlasMaterial)then atlasMaterial=UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(package),AssetName=UE.FindOrAddFName('M_CatalogAtlas')})end
   if not valid(atlasMaterial)then self.catalogAtlasEnabled=false;ctx.log('MC_OWNER_CATALOG_ATLAS_UNAVAILABLE fallback=individual-icons');return false end
   if UE.texRuntime then UE.texRuntime:retain(atlasMaterial)end
   ctx.log('MC_OWNER_CATALOG_ATLAS_READY columns='..atlas.columns..' rows='..atlas.rows)
  end
  return true
 end
 function U:catalogAtlasIcon(n,id)
  local cell=atlas.icons[id];if not cell or not self:prepareCatalog338()then return false end
  local address=n:GetAddress();local r=atlasNodes[address];local name=n:GetFName():ToString()

  self:forgetGraph({n})
  if not r or r.name~=name or not valid(r.mid)then
   n:SetBrushFromMaterial(atlasMaterial);local mid=n:GetDynamicMaterial();assert(valid(mid),'Catalog atlas material instance absent')
   mid:SetVectorParameterValue(UE.FindOrAddFName('UVScale'),{R=1/atlas.columns,G=1/atlas.rows,B=0,A=0})
   if UE.texRuntime then UE.texRuntime:retain(mid)end
   r={name=name,mid=mid};atlasNodes[address]=r
  else n:SetBrushFromMaterial(r.mid)end
  if r.id~=id then r.mid:SetVectorParameterValue(UE.FindOrAddFName('UVOffset'),{R=cell[1]/atlas.columns,G=cell[2]/atlas.rows,B=0,A=0});r.id=id end
  n:SetColorAndOpacity({R=1,G=1,B=1,A=1});n:SetVisibility(3);return true
 end
 local function inside(x,y,b)return x>=b[1]and x<b[1]+b[3]and y>=b[2]and y<b[2]+b[4]end
 local function image(ns,key,sprite,x,y,w,h,z,unit)
  local n=U:makeNode(ns,key,'Image');U:brush(n,sprite);U:position(n,x,y,w,h,unit)
  n.Slot:SetZOrder(z);n:SetVisibility(3);return n
 end
 local function label(ns,key,value,x,y,w,h,dark,z,unit)
  local n=U:makeNode(ns,key,'TextBlock');U:putText(n,value);U:textStyle(n,unit,dark)
  U:position(n,x,y,w,h,unit);n:SetClipping(1);n.Slot:SetZOrder(z);n:SetVisibility(3);return n
 end
 function U:stackCount(n,x,y,unit)
  if not valid(n)then return end
  if x then self:position(n,x,y,16,8,unit)else n.Slot:SetSize({X=16*unit,Y=8*unit})end;self:textStyle(n,unit,false)
  
  local raw=UE.GetKismetTextLibrary():Conv_TextToString(n:GetText());local value=type(raw)=='string'and raw or raw:ToString()
  local width=self:textWidth53(value)*.75
  local points=4.5*math.min(1,15/math.max(1,width));local f=n.Font;local size=self:fontSize(points,unit)
  if f.Size~=size then f.Size=size;n:SetFont(f)end
  n:SetJustification(2);n:SetClipping(1);n.Slot:SetZOrder(12)
 end
 function U:creativeTabs(ns,B,unit)
  B.tabBoxes={}
  for i,t in ipairs(L.tabs)do
   local selected=(B.category or'search')==t.category;local x,y=t.x-97.5,t.y-68
   image(ns,'GuiTab'..i,L.tabSprite(t,selected),x,y,26,32,selected and 7 or 0,unit)
   local icon=self:makeNode(ns,'GuiTabIcon'..i,'Image');local tex
   if t.category=='search'then tex=self:asset('T_MC_UI_creative_search_icon')
   elseif t.category=='materials'then tex=self:asset('T_MC_UI_creative_ingredients_icon')
   elseif not self:catalogAtlasIcon(icon,t.icon)then tex=B:icon(t.icon)
   else tex=false end
   if tex~=false then
    if not valid(tex)then tex=B:icon(t.category=='search'and'MC_IronPickaxe'or'MC_Stone')end
    icon:SetVisibility(valid(tex)and 3 or 1)
    if valid(tex)then self:icon(icon,tex,16,0)end
   end
   self:position(icon,x+5,y+(t.y<0 and 9 or 6),16,16,unit);icon.Slot:SetZOrder(9)
   B.tabBoxes[i]={x,y,26,28,t.category,t.label}
  end
 end
 function U:catalogPaint(ns,B,env)
  for _,s in ipairs(B:layout().slots)do
   if not B.creative or s.kind~='main' then self:stackCount(ns[s.name..'Count'],s.x,s.y+10,B.uiUnit)end
  end
  self:stackCount(ns.LiftCount,nil,nil,B.uiUnit)
  ns.creativeCatalog=B.creative==true
  ns.creativeSearchBounds=nil
  if not B.creative then
   self.catalogOwner=nil
   for _,key in ipairs({'VBCatalogTitle','VBDelete','VBEmpty','VBWheelScroll','VBDragSlider'})do if valid(ns[key])then ns[key]:SetVisibility(1)end end
   return
  end
  local unit=B.uiUnit;self.env=env;self.catalogOwner={nodes=ns,inventory=B,env=env}
  B:layout().creative=nil
  B.catalogRow=L.clampRow(B.catalogRow,#B.filtered)
  
  for _,key in ipairs({'CreativeButton','CreativeLabel','Prev','Next','Page','GuiExtra1','GuiExtra2','CatalogHeader','GuiList','GuiTabLabel1','GuiTabLabel2','GuiTabLabel3','GuiInventoryLabel','GuiOffhand'})do
   if valid(ns[key])then ns[key]:SetVisibility(1)end
  end
  for key,n in pairs(ns)do
   if type(key)=='string'and(key:match('^Slot57')or key:match('^Panel57')or key:match('^Arrow57'))and valid(n)then n:SetVisibility(1)end
  end
  local search=(B.category or'search')=='search'
  self:brush(ns.GuiBackground,search and'T_MC_UI_creative_search'or'T_MC_UI_creative_items')
  self:position(ns.GuiBackground,-97.5,-68,195,136,unit)
  self:creativeTabs(ns,B,unit)
  local title='Search Items'
  for _,t in ipairs(L.tabs)do if t.category==B.category then title=t.label end end
  local heading=label(ns,'VBCatalogTitle',title,-89.5,-62,174,10,true,12,unit);heading:SetVisibility(search and 1 or 3)
  local field=ns.CreativeSearch
  if search then
   ns.creativeSearchBounds={x=L.search[1],y=L.search[2],w=L.search[3],h=L.search[4]}
   self:position(field,L.search[1]+2,L.search[2]+1,L.search[3]-4,L.search[4]-1,unit);field.Slot:SetZOrder(20)

   local style=field.WidgetStyle;local font=style.TextStyle.Font
   font.FontObject=self:pixelFont53();font.TypefaceFontName=UE.FindOrAddFName('Regular');font.Size=self:fontSize(6,unit)
   style.TextStyle.Font=font;style.Padding={Left=0,Top=0,Right=0,Bottom=0}
   for _,key in ipairs({'BackgroundImageNormal','BackgroundImageHovered','BackgroundImageFocused','BackgroundImageReadOnly'})do style[key].DrawAs=0 end
   style.ForegroundColor={SpecifiedColor={R=1,G=1,B=1,A=1},ColorUseRule=0};style.FocusedForegroundColor=style.ForegroundColor
   field.WidgetStyle=style
   local hint=UE.language57 and UE.language57:t('Search Items')or'Search Items'
   field:SetHintText(UE.GetKismetTextLibrary():Conv_StringToText(hint))
   field:SetForegroundColor({R=1,G=1,B=1,A=1});field:SetClipping(1);field:SetVisibility(0)
  else field:SetVisibility(1)end
  local max=L.maxRow(#B.filtered)
  image(ns,'GuiScroller',max>0 and'T_MC_UI_container_creative_inventory_scroller'or'T_MC_UI_container_creative_inventory_scroller_disabled',L.track[1],L.thumbY(B.catalogRow,#B.filtered),12,15,8,unit)
  self:catalogNativeInput(ns,B,unit)
  
  image(ns,'VBDelete','T_MC_UI_creative_delete',L.delete[1],L.delete[2],18,18,8,unit)
  local empty=label(ns,'VBEmpty','No results',-88.5,-16,160,10,true,12,unit);empty:SetJustification(1);empty:SetVisibility(#B.filtered==0 and 3 or 1)
  
  for i=1,45 do if valid(ns['Main'..i..'Count'])then ns['Main'..i..'Count']:SetVisibility(1)end end
  B.mouseX=nil
 end
 function U:catalogNativeInput(ns,B,unit)
  if not valid(ns.VBWheelScroll)then
   local scroll=self:makeNode(ns,'VBWheelScroll','ScrollBox')
   scroll:SetClipping(1);scroll:SetAllowOverscroll(false);scroll:SetAnimateWheelScrolling(false)
   scroll:SetConsumeMouseWheel(1);scroll:SetScrollBarVisibility(2)
   local size=UE.Object('/Script/Engine.Default__GameplayStatics'):SpawnObject(UE.Object('/Script/UMG.SizeBox'),scroll:GetOuter())
   scroll:AddChild(size);ns.VBWheelSize=size
   
   local root=ns.CanvasPanel_0 or ns.GuiBackground:GetParent()
   local slider=UE.Object('/Script/Engine.Default__GameplayStatics'):SpawnObject(UE.Object('/Script/UMG.Slider'),root:GetOuter())
   slider.Orientation=1;slider.IsFocusable=false;slider.MouseUsesStep=false
   local style=slider.WidgetStyle
   for _,key in ipairs({'NormalThumbImage','HoveredThumbImage','DisabledThumbImage'})do style[key].ImageSize={X=15*unit,Y=12*unit}end
   slider.WidgetStyle=style;root:AddChildToCanvas(slider);ns.VBDragSlider=slider
  end
  local scroll,slider=ns.VBWheelScroll,ns.VBDragSlider
  self:position(scroll,-88.5,-50,162,90,unit);scroll.Slot:SetZOrder(24)
  scroll:SetRenderOpacity(0);scroll:SetVisibility(0);scroll:SetWheelScrollMultiplier(18*unit/32)
  ns.VBWheelSize:SetWidthOverride(162*unit);ns.VBWheelSize:SetHeightOverride((L.maxRow(#B.filtered)+5)*18*unit)
  self:position(slider,L.track[1],L.track[2],L.track[3],L.track[4],unit);slider.Slot:SetZOrder(25)
  slider:SetRenderOpacity(0);slider:SetVisibility(0);slider:SetLocked(L.maxRow(#B.filtered)==0)
  slider:SetStepSize(1/math.max(1,L.maxRow(#B.filtered)))
  B.catalogThumbFraction=nil;self:catalogScroll(ns,B)
 end
 function U:catalogScroll(ns,B)
  local max=L.maxRow(#B.filtered);local fraction=B.catalogThumbFraction or(max>0 and(B.catalogRow or 0)/max or 0)
  if valid(ns.GuiScroller)then self:position(ns.GuiScroller,L.track[1],L.track[2]+75*fraction,12,15,B.uiUnit)end
  if valid(ns.VBDragSlider)then ns.catalogSliderValue=1-fraction;ns.VBDragSlider:SetValue(ns.catalogSliderValue)end
  if valid(ns.VBWheelScroll)then ns.catalogWheelOffset=(B.catalogRow or 0)*18*B.uiUnit;ns.VBWheelScroll:SetScrollOffset(ns.catalogWheelOffset)end
 end
 function U:catalogClick(ns,B,env,x,y,right,shift)
  if not B.creative then return false end
  if (B.category or'search')=='search'and inside(x,y,L.search)then if not right then self:focusField(env,ns.CreativeSearch)end;return true end
  if self:editing()then self:clearField()end
  if inside(x,y,L.track)then
   if not right and not valid(ns.VBDragSlider)then B.catalogRow=L.dragRow(y,#B.filtered);B.catalogDrag=true;if B.queueCatalogRows then B:queueCatalogRows()else B:refresh(env)end end
   return true
  end
  if inside(x,y,L.delete)then
   if not right and B:creativeAllowed()then B:deleteCatalogCarry(env);B:refresh(env)end
   return true
  end
  for _,b in ipairs(B.tabBoxes or{})do if inside(x,y,b)then
   if not right then
    if self:editing()then self:clearField()end
    if b[5]=='inventory'then B:toggleCatalog(env)
    else
     B.catalogWheel=0;B.catalogDrag=nil;B.catalogThumbFraction=nil
     B.category=b[5];B.catalogRow=0;B.page=0;B.search='';ns.CreativeSearch:SetText(UE.GetKismetTextLibrary():Conv_StringToText(''));B.filtered=B:catalog('');B:refresh(env)
    end
    ctx.log('MCVB_CREATIVE_TAB '..b[5])
   end
   return true
  end end
  return false
 end
 function U:catalogHover(ns,B,x,y)
  if not B.creative then return false end
  local title,box
  for _,b in ipairs(B.tabBoxes or{})do if inside(x,y,b)then title,box=b[6],b;break end end
  if inside(x,y,L.delete)then title,box='Destroy Item',L.delete end
  if title then
   if valid(ns.GuiHover)then ns.GuiHover:SetVisibility(1)end
   
   self:position(ns.LiftIcon,x-8,y-8,16,16,B.uiUnit);self:position(ns.LiftCount,x-8,y+2,16,8,B.uiUnit)
   self:richTooltip(ns,{title=title,lines={},source='Minecraft',exclude={x=box[1],y=box[2],w=box[3],h=box[4]}},x,y,B.uiUnit)
   return true
  end
  return false
 end
 local wheel={KeyName=UE.FindOrAddFName('MouseWheelAxis')};local left={KeyName=UE.FindOrAddFName('LeftMouseButton')}
 T.frame('creative-catalog-input',function()
  local owner=U.catalogOwner
  if not owner then return end
  local B,ns,env=owner.inventory,owner.nodes,owner.env
  if not B.open or not B.creative or not valid(env.controller)or(UE.creativeUI and UE.creativeUI.pending)or(U.input57 and U.input57.suspended43)then B.catalogDrag=nil;return end
  local x,y=B:mouse(env);local down=env.controller:IsInputKeyDown(left)
  local row=B.catalogRow or 0
  if B.catalogDrag and down then B.catalogRow=L.dragRow(y,#B.filtered)elseif not down then B.catalogDrag=nil end
  local nativeChanged=false
  if valid(ns.VBDragSlider)and valid(ns.VBWheelScroll)then
   local value=ns.VBDragSlider:GetValue();local offset=ns.VBWheelScroll:GetScrollOffset()
   if math.abs(value-(ns.catalogSliderValue or value))>.00001 then
    B.catalogThumbFraction=math.max(0,math.min(1,1-value));B.catalogRow=L.clampRow(math.floor(B.catalogThumbFraction*L.maxRow(#B.filtered)+.5),#B.filtered)
    nativeChanged=true
   elseif math.abs(offset-(ns.catalogWheelOffset or offset))>.5 then
    B.catalogThumbFraction=nil;B.catalogRow=L.clampRow(math.floor(offset/(18*B.uiUnit)+.5),#B.filtered);nativeChanged=true
   end
  end
  local delta=not valid(ns.VBWheelScroll)and env.controller:GetInputAnalogKeyState(wheel)or 0
  if delta~=0 and x>=-97.5 and x<97.5 and y>=-68 and y<68 then
   B.catalogWheel=(B.catalogWheel or 0)+delta
   local n=math.floor(math.abs(B.catalogWheel)+.00001)
   if n>0 then local direction=B.catalogWheel>0 and-1 or 1;B.catalogWheel=B.catalogWheel+direction*n;B.catalogRow=L.clampRow((B.catalogRow or 0)+direction*n,#B.filtered)end
  end
  if row~=B.catalogRow then
   if B.queueCatalogRows then B:queueCatalogRows()else B:refresh(env)end
   B:hover(env,true)
  elseif nativeChanged then U:catalogScroll(ns,B)
  end
  if B.paintCatalogRows then B:paintCatalogRows(env)end
 end)
 T.onEpoch('creative-catalog-input',function()U.catalogOwner=nil;atlasNodes={};atlasMaterial=nil end)
end
