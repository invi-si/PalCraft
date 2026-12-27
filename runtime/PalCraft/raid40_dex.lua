-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local UE,V=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 if UE.raidDex40 then return UE.raidDex40 end
 local Catalog=dofile(ctx.base..'/raid40_catalog.lua');local J=dofile(ctx.base..'/json.lua')
 local H={nodes={}};UE.raidDex40=H
 local ids={pc31_jetdragon=1,pc31_icehorse=2,pc31_kingbahamut_dragon=3}
 function H:seed(id)return type(id)=='string'and ids[id:lower()]end
 function H:supplement(rows,meta)return Catalog.supplement(rows,meta)end
 function H:journal()
  local scope=UE.worldScope65;if not scope or not scope.id then return end
  local path=scope:path('raid-dex40')
  if self.journalPath~=path then
   self.journalPath=path;self.journalWarned=nil
   self.journal40=Catalog.journal(J,{
    read=function()
     local f,_,code=io.open(path,'rb');if not f then return nil,code==2 end
     local text=f:read('*a');f:close();return text,false
    end,
    write=function(text)
     local f=assert(io.open(path..'.tmp','wb'));assert(f:write(text));assert(f:close())
     f=assert(io.open(path,'wb'));assert(f:write(text));assert(f:close());return true
    end})
  end
  return self.journal40
 end
 function H:applyDiscovery(rows)
  local journal=self:journal();return Catalog.apply(rows,journal and journal:seen()or{})
 end
 function H:observe(id,row)
  local journal=self:journal();if not journal then return false,'not_ready'end
  local added,reason=journal:record(id,row,os.time())
  if added then ctx.log('MC40_DEX_SEEN id='..Catalog.canonical(id))
  elseif journal.locked and not self.journalWarned then self.journalWarned=true;ctx.log('MC40_DEX_JOURNAL_LOCKED')end
  return added,reason
 end
 function H:collection(rows)
  local caught,total=0,0
  for _,r in ipairs(rows or{})do if not self:seed(r.id)then total=total+1;if (r.capture55 or 0)>0 or(r.detail or 0)>=3 then caught=caught+1 end end end
  return caught,total
 end
 function H:apply(node,texture,id,detail)
  local seed=self:seed(id)
  if not seed or not V(node)or not V(texture)then return false end
  if not V(self.material)then
   local p='/Game/PalCraftRaid40/M_RaidPortrait'
   self.material=UE.Object(p..'.M_RaidPortrait')
   if not V(self.material)then self.material=UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(p),AssetName=UE.FindOrAddFName('M_RaidPortrait')})end
   if not V(self.material)then self.failed=true;if not self.warned then self.warned=true;ctx.log('MC40_RAID_PORTRAIT_UNAVAILABLE fallback=native')end;return false end
   if UE.texRuntime then UE.texRuntime:retain(self.material)end
  end
  local key=node:GetAddress();local name=node:GetFullName();local row=self.nodes[key]
  if not row or row.name~=name or not V(row.mid)then
   node:SetBrushFromMaterial(self.material);local mid=node:GetDynamicMaterial()
   if not V(mid)then return false end
   row={name=name,mid=mid};self.nodes[key]=row
   if UE.texRuntime then UE.texRuntime:retain(mid)end
  else node:SetBrushFromMaterial(row.mid)end
  local textureKey=texture:GetAddress()..':'..texture:GetFullName()
  if row.texture~=textureKey then row.mid:SetTextureParameterValue(UE.FindOrAddFName('Icon'),texture);row.texture=textureKey end
  if row.seed~=seed then row.mid:SetScalarParameterValue(UE.FindOrAddFName('Seed'),seed);row.seed=seed end
  local seen=(detail or 0)>=2 and 1 or 0
  if row.seen~=seen then row.mid:SetScalarParameterValue(UE.FindOrAddFName('Seen'),seen);row.seen=seen end
  local tint=seen==1 and 1 or 0;node:SetColorAndOpacity({R=tint,G=tint,B=tint,A=1})

  if ctx.uiKit and ctx.uiKit.forgetGraph then ctx.uiKit:forgetGraph({node})end
  return true
 end
 function H:paint(node,texture,id,detail)
  if self.failed or not self:seed(id)or not V(node)or not V(texture)then return false end
  local ok,result=pcall(self.apply,self,node,texture,id,detail)
  if ok and result then return true end
  if not ok or V(self.material)then

   self.failed=true;self.nodes={}
   pcall(function()if V(node)then node:SetBrushFromTexture(texture,false);local tint=(detail or 0)>=2 and 1 or 0;node:SetColorAndOpacity({R=tint,G=tint,B=tint,A=1});if ctx.uiKit and ctx.uiKit.forgetGraph then ctx.uiKit:forgetGraph({node})end end end)
   if not self.warned then self.warned=true;ctx.log('MC40_RAID_PORTRAIT_FALLBACK native_icon=true')end
  end
  return false
 end
 T.onEpoch('raid-dex40',function()H.nodes={};H.material=nil;H.warned=nil;H.failed=nil;H.journal40=nil;H.journalPath=nil;H.journalWarned=nil end)
 return H
end
