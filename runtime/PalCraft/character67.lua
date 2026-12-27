-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local U,UE,valid=ctx.uiKit,ctx.UE,ctx.valid;local C={open=false};local View=dofile(ctx.base..'/ui67_view.lua')
 local function str(s)return type(s)=='string'and s or s:ToString()end
 local function text(n)return str(UE.GetKismetTextLibrary():Conv_TextToString(n:GetText()))end
 local function number(s)return tonumber(s:gsub('<[^>]+>',''):gsub(',',''):match('[%d%.]+'))end
 C.equipmentSlots={{2,'Acc 1'},{3,'Acc 2'},{6,'Acc 3'},{7,'Acc 4'},{4,'Shield'},{5,'Glider'},{8,'Capture'}}
 function C:releaseNative()

  local w=self.statHelper
  if valid(w)then
   if w:IsA(UE.Object('/Script/CommonUI.CommonActivatableWidget'))and w:IsActivated()then w:DeactivateWidget()end
   w.bIsFocusable=false;w:SetRenderOpacity(0);w:SetVisibility(3);w:RemoveFromParent()
   ctx.log('MC50_STAT_HELPER_RELEASE removed=true owned_only=true')
  end
  self.statHelper=nil;self.owner=nil;self.rows=nil;self.helperAttemptEpoch=nil
 end
 function C:createNative(env)
  if self.helperAttemptEpoch==ctx.epoch()then return end;self.helperAttemptEpoch=ctx.epoch()
  local path='/Game/Pal/Blueprint/UI/UserInterface/MainMenu/InventoryEquipment/WBP_InventoryEquipment.WBP_InventoryEquipment_C'
  local cls=StaticFindObject(path)
  if not valid(cls)then
   local lib=UE.GetKismetSystemLibrary()
   cls=UE.Native109(lib,'LoadClassAsset_Blocking',lib:Conv_SoftClassPathToSoftClassRef(lib:MakeSoftClassPath(path)))
  end
  if not valid(cls)then ctx.log('MC_OWNER_STAT_HELPER_UNAVAILABLE class');return end
  local w=UE.Object('/Script/UMG.Default__WidgetBlueprintLibrary'):Create(env.player,cls,env.controller)
  if not valid(w)then ctx.log('MC_OWNER_STAT_HELPER_UNAVAILABLE create');return end

  self.statHelper=w;w.bIsFocusable=false;w:SetRenderOpacity(0);w:SetVisibility(3);w:AddToViewport(-100)
  w:SetRenderOpacity(0);w:SetVisibility(3);self.createdEpoch52=ctx.epoch();ctx.log('MC_OWNER_STAT_HELPER_READY native_controls=true')
  return w
 end
 function C:native(env)
  if valid(self.owner)and self.epoch==ctx.epoch()and self.rows and#self.rows==5 then return self.owner end
  self.owner=nil;self.rows={}
  if valid(self.statHelper)then self.owner=self.statHelper end
  if not self.owner and self.createdEpoch52~=ctx.epoch()then for _,w in ipairs(FindAllOf('WBP_InventoryEquipment_C')or{})do
   if valid(w)then local pc=w:GetOwningPlayer();if valid(pc)and pc:GetAddress()==env.controller:GetAddress()then self.owner=w;break end end
  end end
  if not self.owner then self.owner=self:createNative(env)end
  if not self.owner then return end;self.epoch=ctx.epoch()
  local names={HP='HP',SP='Stamina',MaxHP='HP',MaxSP='Stamina',Power='Attack',Attack='Attack',WorkSpeed='Work speed',CraftSpeed='Work speed',MaxInventoryWeight='Weight',Weight='Weight'}
  names['最大HP']='HP';names['最大SP']='Stamina';names['攻撃力']='Attack';names['作業速度']='Work speed';names['所持重量']='Weight'
  for i=0,5 do local w=self.owner['WBP_InventoryEquipment_StatusPointButton'..(i==0 and''or'_'..i)];if valid(w)then
   local name=str(w.BindStatusPointName);local label=names[name];ctx.log('MC67_STAT_BIND name='..name..' label='..text(w.Text_Main))
   if label then self.rows[#self.rows+1]={name=name,label=label,widget=w}end
  end end
  table.sort(self.rows,function(a,b)local order={HP=1,Stamina=2,Attack=3,['Work speed']=4,Weight=5};return order[a.label]<order[b.label]end)
  if #self.rows~=5 and self.owner~=self.statHelper then
   self.owner=nil;local helper=self:createNative(env)
   if helper then self.owner=helper;return self:native(env)end
  end
  return self.owner
 end
 function C:snapshot(env,fresh)
  local d=env.player.CharacterParameterComponent:GetIndividualParameter();local out={points=d:GetUnusedStatusPoint(),level=d:GetLevel(),rows={}}

  if not self.open and not fresh then return out end
  local key=out.level..':'..out.points;local c=self.snap60
  if not fresh and c and c.key==key and c.epoch==ctx.epoch()and os.clock()<c.expires then return c.out end
  if not self:native(env)then return out end
  for _,r in ipairs(self.rows)do
   local w=r.widget;local base={};w['Get Base Parameter'](w,false,base)
   local add,enhance={},{};local allowed=d:IsStatusPointAddable(w.BindStatusPointName,add);w:CanEnhanceStat(enhance);allowed=allowed and enhance.bCanEnhance
   
   w:ResetSimulate();w['Update Binded Status Detail'](w,false);local before=number(text(w.Text_Param))or base.Parameter
   w:AddSimulatePoint(1);w['Update Binded Status Detail'](w,false);local after=number(text(w.Text_Param));w:ResetSimulate();w['Update Binded Status Detail'](w,false)
   out.rows[#out.rows+1]={name=r.name,label=r.label,current=before,next=after,gain=after and before and after-before,allowed=allowed and(add.AddablePoint or 0)>0,widget=w}
  end
  self.snap60={key=key,epoch=ctx.epoch(),out=out,expires=os.clock()+5}
  return out
 end
 function C:paint(ns,env,B)
  local snapshot=self:snapshot(env);self.last=snapshot;self.ns=ns;local u=B.uiUnit
  local V=View(ctx,U,ns,u);UE.drawer67Open=self.open or self.accessories
  if self.open then
   V:sprite('CharacterPanel',96,-83,188,166,'T_MC_UI_panel');V:text('CharacterTitle',104,-75,138,'Character');V:button('Collapse',265,-77,12,'<','collapse',false,false,12)
   V:text('CharacterLevel',104,-60,75,'Level '..snapshot.level);V:text('CharacterPoints',175,-60,100,snapshot.points..' points available',true,nil,1,2)
   V:text('Attribute',104,-44,79,'Attribute');V:text('CurrentNext',183,-44,90,'Current > next',true,nil,1,2)
   for i,r in ipairs(snapshot.rows)do local y=-29+(i-1)*19
    V:text('StatName'..i,104,y,61,r.label)
    V:text('StatValue'..i,168,y,82,r.current and r.next and(string.format('%g > %g',r.current,r.next))or'Stat preview unavailable',true,nil,1,2)
    V:text('StatGain'..i,165,y+8,85,r.gain and('+'..string.format('%g',r.gain)..' / 1 point')or'',true,nil,1,2)
    V:button('StatAdd'..i,257,y,19,'+','spend:'..i,snapshot.points<1 or not r.allowed or not r.gain or r.gain<=0,false,16)
   end
   V:text('Defense',104,69,169,'Defense '..env.player.CharacterParameterComponent:GetDefense())
  else V:button('Character',96,-80,116,'Character > '..snapshot.points..' points','expand')end
  local equipmentY=self.open and 87 or -56
  V:button('EquipmentToggle',96,equipmentY,self.open and 188 or 116,self.accessories and'Accessories <'or'Accessories >','equipment')
  self.equipmentRects={}
  if self.accessories then
   local container=B.native:container(env,4);local n=0
   V:sprite('EquipmentPanel',96,-35,188,118,'T_MC_UI_panel')
   for _,definition in ipairs(self.equipmentSlots)do local i=definition[1]
   if i<container:Num()then
    local slot=container:Get(i);local id=B.native:id(slot);local x=104+(n%4)*43;local y=-27+math.floor(n/4)*39
    local item=id and B.registry.items[id];local boots=i==2 and item and item.armor_part=='boots'
    if not boots then
    local count=id and slot:GetStackCount()or 0
    if B.carry and B.carry.kind==4 and B.carry.index==i then count=math.max(0,count-B.carry.count)end
    V:well('EquipSlot'..i,x,y,22,22);V:icon('EquipIcon'..i,x+3,y+3,16,count>0 and B:icon(id)or nil)
    V:text('EquipLabel'..i,x-2,y+24,41,definition[2],true,nil,1,1)
    self.equipmentRects[#self.equipmentRects+1]={x=x,y=y,w=22,h=22,index=i}
    n=n+1
    else V:text('BootsSlot',104,66,169,'Boots occupy native Acc 1',true,nil,1,1)end
   end
   end
  end
  V:finish();U:navTabs(ns,env,'Inventory')
 end
 function C:click(env,x,y,B)
  if not self.ns then return false end
  for _,r in ipairs(self.ns.buttons67 or{})do if x>=r.x and x<r.x+r.w and y>=r.y and y<r.y+r.h then
   if r.disabled then return true end
   if r.action=='expand'or r.action=='collapse'or r.action=='equipment'then
    if r.action=='equipment'then self.accessories=not self.accessories;if self.accessories then self.open=false end
    else self.open=r.action=='expand';if self.open then self.accessories=false end end
    UE.drawer67Open=self.open or self.accessories;B.dirty=true;B:refresh(env);return true
   end
   local i=tonumber(r.action:match('^spend:(%d+)$'));if i then
    if self.pendingUntil and os.clock()<self.pendingUntil then return true end
    local now=self:snapshot(env,true);local row=now.rows[i];if not row or now.points<1 or not row.allowed or not row.gain or row.gain<=0 then return true end
    self.pendingUntil=os.clock()+.5

    local fn=StaticFindObject('/Script/Pal.PalPlayerController:AddPlayerStatusPoint_ToServer')
    assert(valid(fn),'Native status-point request unavailable')
    env.controller:AddPlayerStatusPoint_ToServer({{StatusName=UE.FindOrAddFName(row.name),StatusPoint=1}})
    local after=env.player.CharacterParameterComponent:GetIndividualParameter():GetUnusedStatusPoint()
    ctx.log('MC67_STAT_SPEND stat='..row.name..' before='..now.points..' after='..after..' preview_gain='..row.gain..' native_rpc=true')
    B.dirty=true;B:refresh(env);return true
   end
  end end
  for _,r in ipairs(self.equipmentRects or{})do if x>=r.x and x<r.x+r.w and y>=r.y and y<r.y+r.h then
   local slot=B.native:container(env,4):Get(r.index);local id=B.native:id(slot)
   local count=id and slot:GetStackCount()or 0
   if B.carry and B.carry.kind==4 and B.carry.index==r.index then count=math.max(0,count-B.carry.count)end
   B:interactEntry(env,{kind='equipment',index=r.index},{id=count>0 and id or nil,count=count,slot=slot,kind=4,index=r.index},false,false);return true
  end end
  return false
 end
 dofile(ctx.base..'/timers.lua').onEpoch('character67',function()C.statHelper=nil;C.helperAttemptEpoch=nil;C.createdEpoch52=nil;C.owner=nil;C.rows=nil;C.ns=nil;C.last=nil;C.pendingUntil=nil;C.snap60=nil end)
 return C
end
