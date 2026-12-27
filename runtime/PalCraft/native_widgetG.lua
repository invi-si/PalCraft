-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(UE,valid)
 local G={classFlags52={},classCount52=0}

 function G:types54()

  return{activatable=UE.Object('/Script/CommonUI.CommonActivatableWidget'),widget=UE.Object('/Script/UMG.Widget'),user=UE.Object('/Script/UMG.UserWidget'),tree=UE.Object('/Script/UMG.WidgetTree'),stack=UE.Object('/Script/Pal.PalUserWidgetStackableUI'),overlay=UE.Object('/Script/Pal.PalUserWidgetOverlayUI')}
 end
 function G:classify52(w,class,types54)
  class=class or w:GetClass():GetFullName()
  local cached=self.classFlags52[class];if cached then return cached end
  local name=class:lower();local f={name=name}
  f.excluded=not name:find('/game/pal/blueprint/',1,true)or name:find('/minecraft',1,true)~=nil or name:find('palhud_ingame_inputlistener',1,true)~=nil
  f.stackable=w:IsA((types54 and types54.stack or UE.Object('/Script/Pal.PalUserWidgetStackableUI')))
  f.overlay=w:IsA((types54 and types54.overlay or UE.Object('/Script/Pal.PalUserWidgetOverlayUI')))
  f.radial=name:find('wbp_playerradialmenu.wbp_playerradialmenu_c',1,true)~=nil
  f.workspace=name:find('wbp_ingamemenu_workspace.wbp_ingamemenu_workspace_c',1,true)~=nil
  f.mapBase=name:find('wbp_map_base.wbp_map_base_c',1,true)~=nil
  f.map=f.mapBase or name:find('worldmap',1,true)~=nil or name:find('map_for',1,true)~=nil
  f.dialog=name:find('dialog',1,true)~=nil
  f.paldex=name:find('wbp_paldex_fordisplay.',1,true)~=nil
  f.main=name:find('ingamemainmenu',1,true)~=nil
  f.escapeRoot=name:find('wbp_ingamemainmenu.wbp_ingamemainmenu_c',1,true)~=nil or name:find('wbp_menuesc.wbp_menuesc_c',1,true)~=nil
  f.altar=name:find('/ingamemenu/altar/wbp_altar_selectitem.',1,true)~=nil
   or name:find('/ingamemenu/altar/wbp_altar_selectstage.',1,true)~=nil
   or name:find('/ingamemenu/altar/wbp_altar_info.',1,true)~=nil
   or name:find('/raidboss/wbp_raidbossmenuselectitem.',1,true)~=nil
   or name:find('/raidboss/wbp_raidbossmenuselectbattletype.',1,true)~=nil
  f.nativeOwner=f.altar or name:find('/buildmenu/wbp_palbuildobjectlist_fordisplay.',1,true)~=nil
   or name:find('/construction/wbp_ingamemenu_construction_menu.',1,true)~=nil
   or name:find('/palstorage/wbp_palstoragemenu.',1,true)~=nil
  if self.classCount52<512 then self.classCount52=self.classCount52+1;self.classFlags52[class]=f end
  return f
 end

 function G:building(e)
  if not e or not valid(e.player)then return false end
  if UE.Object('/Script/Pal.Default__PalUIUtility'):IsToggleBuildMode(e.player)then return true end
  local b=e.builder
  if not valid(b)then b=e.player:GetComponentByClass(UE.Object('/Script/Pal.PalBuilderComponent'));e.builder=b end
  return valid(b)and b:IsInBuildingMode()==true
 end

 function G:preserveUI(w)
  if not valid(w)then return false end
  local name=w:GetClass():GetFName():ToString():lower()
  return name=='wbp_playerui_c'or name=='wbp_ingame_playergauge_separated_c'or name=='wbp_ingame_compass_c'
   or name:find('interact',1,true)~=nil or name:find('fasttravel',1,true)~=nil
   or name:find('wbp_map_',1,true)~=nil or name:find('worldmap',1,true)~=nil
   or name:find('keyguide',1,true)~=nil or name:find('inputguide',1,true)~=nil
   or name:find('dropped',1,true)~=nil or name:find('deathchestinfo',1,true)~=nil
   or name:find('workspace',1,true)~=nil or name:find('dialog',1,true)~=nil
 end
 function G:replacedHUD(w)
  if not valid(w)or self:preserveUI(w)then return false end
  local names={WBP_Ingame_PlayerStamina_Circle_C=true,WBP_PLLvExp_C=true,
   WBP_Ingame_WeaponChange_C=true,WBP_Ingame_WeaponChangeList_C=true,WBP_Ingame_PalHPGauge_C=true,
   WBP_Ingame_Thermometer_C=true,WBP_Ingame_TimeZone_C=true,WBP_IngameStatusPoint_C=true,WBP_WeightNotice_C=true}
  return names[w:GetClass():GetFName():ToString()]==true
 end
 function G:visitReplacedHUD(w,hide,isGauge,isPlayer)
  local fields={Canvas_HP=true,Canvas_Shield=true,Canvas_WeaponInfo=true,Canvas_Weapon_Disabled=true,WBP_IngameHungerGauge=true}
  local seen={}
  local hints={WBP_Ingame_PlayerGauge_KeyGuide_PalInstruct=true,WBP_Ingame_PlayerGauge_KeyGuide_SummonPal=true,WBP_Ingame_PlayerGauge_KeyGuide_ThrowSphere=true}
  local function visit(n,depth,gauge,player)
   if depth>24 or not valid(n)or not n:IsA(UE.Object('/Script/UMG.Widget'))then return end
   local id=n:GetAddress();if seen[id]then return end;seen[id]=true
   local class=n:GetClass():GetFName():ToString()
   local name=n:GetFName():ToString()

   if(gauge and class=='WBP_Ingame_PlayerGauge_KeyGuide_C'and hints[name])
    or(player and class=='CanvasPanel'and name=='CanvasPanelConstructionMenu')then hide(n);return end
   local shell=class=='WBP_PlayerUI_C'or class=='WBP_Ingame_PlayerGauge_Separated_C'
   if not shell and self:preserveUI(n)then return end
   if self:replacedHUD(n)or(gauge and fields[n:GetFName():ToString()])then hide(n);return end
   if n:IsA(UE.Object('/Script/UMG.UserWidget'))then
    local tree=n.WidgetTree;if valid(tree)then visit(tree.RootWidget,depth+1,class=='WBP_Ingame_PlayerGauge_Separated_C',class=='WBP_PlayerUI_C')end
   elseif n:IsA(UE.Object('/Script/UMG.PanelWidget'))then
    for i=0,math.min(n:GetChildrenCount()-1,255)do visit(n:GetChildAt(i),depth+1,gauge,player)end
   end
  end
  visit(w,0,isGauge==true,isPlayer==true)
 end
 function G:widget(w)
  return valid(w)and w:IsA(UE.Object('/Script/UMG.UserWidget'))
 end
 function G:activatable(w,types54)
  return valid(w)and w:IsA((types54 and types54.activatable or UE.Object('/Script/CommonUI.CommonActivatableWidget')))
 end
 function G:active(w,controller,types54)
  if not self:activatable(w,types54)then return false end
  if controller then local pc=w:GetOwningPlayer();if not valid(pc)or pc:GetAddress()~=controller:GetAddress()then return false end end
  return w:IsActivated()==true
 end
 function G:capture(w,types54)
  if not self:activatable(w,types54)then return end
  local class=w:GetClass():GetFullName()
  return{node=w,address=w:GetAddress(),name=w:GetFullName(),class=class,flags52=self:classify52(w,class,types54)}
 end
 function G:resolveActive(row,types54)

  if not row or not self:activatable(row.node,types54)then return end
  local w=row.node
  if row.address and w:GetAddress()~=row.address then return end
  if w:IsActivated()~=true then return end
  if w:GetFullName()==row.name and w:GetClass():GetFullName()==row.class then return w end
 end
 function G:resolve(row,types54)
  if not row or not self:activatable(row.node,types54)then return end
  local w=row.node
  if(not row.address or w:GetAddress()==row.address)and w:GetFullName()==row.name and w:GetClass():GetFullName()==row.class then return w end
 end
 function G:radialOpen(w)
  if not self:activatable(w)then return false end
  local name=w:GetClass():GetFullName():lower()
  if not name:find('wbp_playerradialmenu.wbp_playerradialmenu_c',1,true)then return false end
  local out={};_G.MC_OUT_K('IsAnyMenuOpened',w,out)
  return out.IsOpened==true
 end
 function G:mainRoot(w,controller)
  if not self:activatable(w)or not w:GetClass():GetFullName():find('WBP_InGameMainMenu.WBP_InGameMainMenu_C',1,true)then return false end
  local pc=w:GetOwningPlayer();return valid(pc)and pc:GetAddress()==controller:GetAddress()
 end
 function G:closeOwned(w,controller)
  if not self:active(w,controller)then return false end

  if w:IsA(UE.Object('/Script/Pal.PalUserWidgetStackableUI'))then
   if self:mainRoot(w,controller)then w:SetRenderOpacity(0)end
   w:Close()
  else w:DeactivateWidget()end
  return true
 end
 function G:releaseMain(controller)
  local closed={}
  for _,w in ipairs(FindAllOf('WBP_InGameMainMenu_C')or{})do
   if self:mainRoot(w,controller)and self:active(w,controller)then
    closed[#closed+1]=w:GetFullName();self:closeOwned(w,controller)
   end
  end
  return closed
 end
 function G:visible(w,controller,topLayer,flags52,rootChecked52,types54)
  if not rootChecked52 and(not self:active(w,controller,types54)or w:GetRenderOpacity()<=0 or not w:IsVisible())then return false end
  local f=flags52 or self:classify52(w,nil,types54)

  if f.excluded then return false end

  local focused
  local function hasFocus()
   if focused==nil then focused=controller and(w:HasUserFocus(controller)or w:HasUserFocusedDescendants(controller))or false end
   return focused
  end
  local radial=false
  if f.radial then local out={};_G.MC_OUT_K('IsAnyMenuOpened',w,out);radial=out.IsOpened==true end
  local candidate=topLayer==true or f.overlay or radial or f.workspace or f.nativeOwner or f.map or f.dialog or f.main or f.paldex
   or w.InputConfig==3 or(w.InputConfig==1 and hasFocus())
  if not candidate then return false end
  if rootChecked52 and controller then
   local pc=w:GetOwningPlayer();if not valid(pc)or pc:GetAddress()~=controller:GetAddress()then return false end
  end

  local node=w;local seen={};local escapeMenu=false
  for depth=1,32 do

   if depth>1 and(not valid(node)or not node:IsA((types54 and types54.widget or UE.Object('/Script/UMG.Widget'))))then break end
   local address=node:GetAddress();if seen[address]then return false end;seen[address]=true
   if depth>1 and(not node:IsVisible()or node:GetRenderOpacity()<=0)then return false end
   if depth==1 then escapeMenu=f.escapeRoot==true
   elseif node:IsA((types54 and types54.user or UE.Object('/Script/UMG.UserWidget')))then
    if self:classify52(node,nil,types54).escapeRoot then escapeMenu=true end
   end
   local parent=node:GetParent()
   if not valid(parent)then
    local outer=node:GetOuter()
    if valid(outer)and outer:IsA((types54 and types54.tree or UE.Object('/Script/UMG.WidgetTree')))then parent=outer:GetOuter()end
   end
   node=parent
  end

  return true,escapeMenu and not(f.nativeOwner or f.workspace or((topLayer or f.overlay)and not f.escapeRoot)or f.map or f.paldex or f.dialog),hasFocus()
 end

 function G:inputOwner(controller,fresh)
  if UE.nativeUI43 then return UE.nativeUI43:state43(controller,fresh).owner end
  for _,w in ipairs(FindAllOf('PalActivatableWidget')or{})do
   local visible,escape=self:visible(w,controller)
   if visible and not escape then return w end
  end
 end
 return G
end
