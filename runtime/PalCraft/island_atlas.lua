-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,asset)
 local UE,V=ctx.UE,ctx.valid
 local A={at=0}
 local span=1448800
 local function anchors()
  return {Minimum={X=(245000+724400)/span,Y=(349400+278000)/span},
   Maximum={X=(245000+1024*200+724400)/span,Y=(349400+278000+1280*200)/span}}
 end
 local function same(a,b)return V(a)and V(b)and a:GetAddress()==b:GetAddress()end
 local function existing(root)
  local cls=UE.Object('/Script/UMG.Image')
  for n=0,root:GetChildrenCount()-1 do
   local c=root:GetChildAt(n)
   if V(c)and c:IsA(cls)then
    local t=c.Brush.ResourceObject
    if V(t)and t:GetFullName():find('/Game/PCAtlas/T_PC_Atlas_',1,true)then return c end
   end
  end
 end
 function A:reset()
  self.at=0;self.address=nil;self.lang=nil;self.layer=nil;self.g=nil
 end
 function A:paint(map)
  local body=map.WBP_Map_Body_MW5
  if not V(body)then return end
  local root,background=body.Canvas_MapBody,body.Image_MapBody
  if not V(root)or not V(background)or not same(background:GetParent(),root)then return end
  local addr=root:GetAddress()
  local lang=UE.language57 and UE.language57.lang=='ko'and'KO'or'EN'
  if self.address==addr and self.lang==lang and V(self.layer)and same(self.layer:GetParent(),root)then return end
  local prior=background.Slot:GetZOrder()
  if prior~=0 and prior~=-2 then return end
  local name='T_PC_Atlas_'..lang
  local texture=asset('/Game/PCAtlas/'..name..'.'..name)
  assert(V(texture),'Missing island map layer')
  local pic=existing(root)
  local fresh=not pic
  if fresh then
   pic=UE.Object('/Script/Engine.Default__GameplayStatics'):SpawnObject(UE.Object('/Script/UMG.Image'),root:GetOuter())
   assert(V(pic),'Map image creation failed')
  end
  local ok,err=pcall(function()
   pic:SetVisibility(3)
   pic:SetBrushFromTexture(texture,false)
   local slot=fresh and root:AddChildToCanvas(pic)or pic.Slot
   assert(V(slot),'No map slot')
   slot:SetAutoSize(false)
   slot:SetAlignment({X=0,Y=0})
   slot:SetAnchors(anchors())
   slot:SetOffsets({Left=0,Top=0,Right=0,Bottom=0})
   slot:SetZOrder(-1)

   if prior==0 then background.Slot:SetZOrder(-2)end
  end)
  if not ok then
   if fresh and V(pic)then pic:RemoveFromParent()end
   error(err)
  end
  self.layer=pic;self.address=addr;self.lang=lang
  ctx.log('PC_ATLAS_READY MW5 '..lang)
  return true
 end
 function A:tick(e,now)
  if now<self.at then return end
  local ui=UE.nativeUI43
  local map
  if ui then
   
   local state=ui.stateCache43
   if not state or not state.mapRow52 then return end
   self.at=now+.35
   self.g=self.g or dofile(ctx.base..'/native_widgetG.lua')(UE,V)
   map=self.g:resolve(state.mapRow52)
  else

   if not UE.packFlags or UE.packFlags:has('hud_skins')or not e.controller.bShowMouseCursor then return end
   self.at=now+1
   for _,w in ipairs(FindAllOf('WBP_Map_Base_C')or{})do
    if V(w)and w:IsActivated()and same(w:GetOwningPlayer(),e.controller)then map=w;break end
   end
  end
  if V(map)and map:IsActivated()and map:IsVisible()and same(map:GetOwningPlayer(),e.controller)then self:paint(map)end
 end
 return A
end
