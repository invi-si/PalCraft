-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,D,E,F,h)
 local U,UE,valid=ctx.uiKit,ctx.UE,ctx.valid
 local R=dofile(ctx.base..'/ui67_rules.lua');local View=dofile(ctx.base..'/ui67_view.lua');local J=dofile(ctx.base..'/json.lua')
 local S={states={},palCache={}};local ns,mode,env,V
 local kit=UE.partyEquipment and dofile(ctx.base..'/party_panel.lua')(ctx,UE.partyEquipment)
 local raidDex=dofile(ctx.base..'/raid40_dex.lua')(ctx)
 local titles={Pals='Pals',PC='Pal Box',Technology='Technology',Quests='Quests',Palpedia='Palpedia'}
 local function draw338(key,x,y,size,path,item,forceTexture)
  local n=V:node(key,'Image',x,y,size,size)
  n:SetColorAndOpacity({R=1,G=1,B=1,A=1})
  if not forceTexture then
   if item and U.catalogAtlasIcon and U:catalogAtlasIcon(n,item)then return n end
   if item and ctx.items.iconPath then path=ctx.items:iconPath(item)end
   if path and U:nativeAtlasIcon23(n,path)then return n end
  end
  local texture
  if item then texture=ctx.items:icon(item)elseif path then texture=h.asset(path)end
  U:visible(n,valid(texture)and 3 or 1)
  if valid(texture)then U:icon(n,texture,size>32 and 64 or 32,0)end
  return n,texture
 end
 -- Only the small set outside both atlases needs actual texture loads.
 local T338=dofile(ctx.base..'/timers.lua')
 local warm338
 T338.onEpoch('menu-cache338',function()warm338=nil end)
 local function prepare338(rows)
  if warm338 or not (UE.loadingCover51 and UE.loadingCover51.at)then return end
  if U.prepareCatalog338 then U:prepareCatalog338()end
  local q={head=1,loaded=0,epoch=ctx.epoch(),byPath={}}
  warm338=q
  local function add(p,row)
   if type(p)~='string'or not p:match('^/Game/.+%.')then return end
   local job=q.byPath[p]
   if not job and #q<75 then job={path=p};q[#q+1]=job;q.byPath[p]=job end
   if row and job then job[#job+1]=row end
  end
  if not UE.packFlags or UE.packFlags:has('islands_animals')then
   local paths={}
   for _,p in pairs(dofile(ctx.base..'/native_icons.lua'))do
    if p:match('^/Game/Minecraft')or p:match('^/Game/CustomPalsA1/')then paths[#paths+1]=p end
   end
   table.sort(paths);for _,p in ipairs(paths)do add(p)end
  end
  for _,r in ipairs(rows)do
   local ok,p=pcall(E.techIcon,E,env,r,true)
   if ok and p and not U:nativeAtlasHas338(p)then add(p,r)end
  end
 end
 T338.frame('menu-cache338',function()
  local q=warm338
  if not q or q.done then return end
  if q.epoch~=ctx.epoch()or ctx.quiesced()then warm338=nil;return end
  if UE.loadingCover51 and UE.loadingCover51.at and valid(U.iconCacheRoot)then
   for _=1,3 do
    local job=q[q.head];if not job then break end
    q.head=q.head+1
    local ok,tex=pcall(h.asset,job.path)
    if ok and valid(tex)then
     U:retainTexture(tex);q.loaded=q.loaded+1
     for _,r in ipairs(job)do r.icon67=tex end
    end
   end
   if q.head<=#q then return end
  end
  ctx.log('MC338_MENU_CACHE loaded='..q.loaded..' planned='..#q..' tried='..(q.head-1))
  warm338={done=true}
 end)
 local function str(v)
  local kind=type(v)
  if kind=='string'then return v end
  if v==nil then return'None'end
  if kind=='number'or kind=='boolean'then return tostring(v)end
  return v:ToString()
 end
 local function txt(v)return str(UE.GetKismetTextLibrary():Conv_TextToString(v))end
 local function unwrap(v)local ok,o=pcall(function()return v:get()end);return ok and o or v end
 local function arr(v)local a={};if type(v)=='table'then for _,x in ipairs(v)do a[#a+1]=unwrap(x)end else v:ForEach(function(_,x)a[#a+1]=unwrap(x)end)end;return a end
 local function native(method,id)return h.nativeText(env,method,id)end
 local function db()return UE.Object('/Script/Pal.Default__PalUtility'):GetDatabaseCharacterParameter(env.player)end
 local function t(s)return UE.language57:t(s)end
 local function num(n)return string.format('%g',n or 0)end
 local function hp(n)return string.format('%.0f',n or 0)end
 local function inside(r,x,y)return x>=r.x and x<r.x+r.w and y>=r.y and y<r.y+r.h end
 function S:supports(k)return titles[k]~=nil end
 function S:state(k)
  if not self.states[k]then self.states[k]={query='',page=0,sort='Manual',selected={},dexTab='Pals',dexFilter='All'}end;return self.states[k]
 end
 function S:loadPins()
  local path=UE.worldScope65:path('ui-pins');if self.pinPath==path then return end
  self.pinPath=path;self.pins={};local f=io.open(path,'rb');if f then local ok,d=pcall(J.decode,f:read('*a'));f:close();if ok and type(d)=='table'then for k,v in pairs(d)do if type(k)=='string'and v==true then self.pins[k]=true end end end end
 end
 function S:savePins()local f=assert(io.open(self.pinPath..'.tmp','wb'));f:write(J.encode(self.pins));f:close();os.remove(self.pinPath);assert(os.rename(self.pinPath..'.tmp',self.pinPath))end
 function S:pal(slot,index,inParty)
  local p=E:pal(slot);if not p then return end
  local d=p.d;local key=tostring(d:GetAddress());local cached=self.palCache[key]
  if not cached or cached.id~=p.id then
   cached={key=key,id=p.id,name=p.name,icon=p.icon,types={},passives={},passiveLabels={},works={},workLabels={},number=tostring(db():GetZukanIndex(UE.FindOrAddFName(p.id)))}
   local a,b={},{};db():GetElementType(UE.FindOrAddFName(p.id),a,b);for _,id in ipairs({a.Element1 or 0,b.Element2 or 0})do if id>0 then cached.types[id]=true end end
   for _,id in ipairs(arr(d.SaveParameter.PassiveSkillList))do local name=str(id);cached.passives[name]=true;cached.passiveLabels[#cached.passiveLabels+1]=native('GetPassiveSkillName',id)end
   for id=1,13 do local rank=d:GetWorkSuitabilityRank(id);if rank>0 then cached.works[id]=rank;cached.workLabels[#cached.workLabels+1]=native('GetWorkSuitabilityName',id)..' '..rank end end
   cached.partner=native('GetPartnerSkillName',UE.FindOrAddFName(p.id));self.palCache[key]=cached
  end
  cached.slot,cached.d,cached.index,cached.party=slot,d,index,inParty;cached.name=p.name;cached.level=d:GetLevel();cached.hp=d:GetHP().Value/1000;cached.max=d:GetMaxHP();cached.favourite=d:IsFavoritePal();cached.locked=slot:IsLocked()
  return cached
 end
 function S:palRows()
  self.party,self.box=E:containers(env)
  local parties,boxes={},{}
  for i=0,self.party:Num()-1 do parties[i+1]=self:pal(self.party:Get(i),i,true)or false end
  if mode=='PC'then
   local start=(self:state('PC').box or 0)*30
   for i=start,math.min(self.box:Num()-1,start+29)do
    local p=self:pal(self.box:Get(i),i,false);if p then boxes[#boxes+1]=p end
   end
  end
  self.partyRows,self.boxRows=parties,boxes
  
  local visible={}
  for _,group in ipairs({parties,boxes})do
   for _,row in ipairs(group)do if row then visible[row.key]=row end end
  end
  self.palCache=visible
 end
 function S:selectedPal()
  local st=self:state(mode);local box=mode=='PC'and self.boxRows or {}
  for _,r in ipairs(self.partyRows or{})do if r and r.key==st.pal then return r end end
  for _,r in ipairs(box)do if r.key==st.pal then return r end end
  for _,r in ipairs(self.partyRows or{})do if r then st.pal=r.key;return r end end
  st.pal=box[1]and box[1].key or nil
  return box[1]
 end
 local function occupant155(slot)
  if not valid(slot)or slot:IsEmpty()then return nil end
  local d=slot.ReplicateIndividualParameter
  return valid(d)and tostring(d:GetAddress())or nil
 end
 function S:sync155()
  self.syncPage155={page=self:state('PC').box or 0,start=os.clock(),step=1}
 end
 local checks155={.12,.42,1.1,2.5}
 function S:poll155()
  local p=self.syncPage155
  if not p then return end
  if mode~='PC'or p.page~=(self:state('PC').box or 0)then self.syncPage155=nil;return end
  if E.pending or os.clock()-p.start<checks155[p.step]then return end
  p.step=p.step+1;if not checks155[p.step]then self.syncPage155=nil end
  if not valid(self.box)then self.syncPage155=nil;return end
  local at=1;local start=p.page*30
  for i=start,math.min(self.box:Num()-1,start+29)do
   local id=occupant155(self.box:Get(i))
   local r=self.boxRows[at]
   if id and(not r or id~=r.key or i~=r.index)then self:palRows();self.dirty=true;return end
   if id then at=at+1 end
  end
  if self.boxRows[at]then self:palRows();self.dirty=true end
 end
 function S:release155()
  self.syncPage155,self.actionSummary,self.visibleRows=nil,nil,nil
  self.partyRows,self.boxRows,self.party,self.box=nil,nil,nil,nil
  self.palCache={}
 end
 function S:skill23(id)
  self.skills23=self.skills23 or{};if self.skills23[id]then return self.skills23[id]end
  local out={};local database=UE.Object('/Script/Pal.Default__PalUtility'):GetWazaDatabase(env.player)
  if not _G.MC_OUT_K('FindWazaForBP',database,id,out)then return end
  local row=out.OutData or out;local r={id=id,label=native('GetWazaName',id),element=native('GetPalElementTypeName',row.Element),power=row.Power}
  self.skills23[id]=r;return r
 end
 local identity186=dofile(ctx.base..'/hostile_scope.lua')
 UE.codec230=UE.codec230 or J
 function S:card186(p,id)
  local r=self:skill23(id)
  local label=identity186.label186(p.id,id,UE.language57 and UE.language57.lang=='ko')
  if not label or not r then return r end
  return {id=id,label=label,power=r.power,element=r.element}
 end
 local traits237={
  MC_Zombie={"Graveguard","무덤 파수꾼","DEF +10%  Melee +6%","방어 +10%  근접 +6%"},
  MC_Skeleton={"Deadeye","백발백중","ATK +15%","공격 +15%"},
  MC_IronGolem={"Iron Bastion","철벽 요새","DEF +15%  Melee +8%","방어 +15%  근접 +8%"},
  MC_Creeper={"Short Fuse","짧은 도화선","Speed +12%  ATK +7%","이속 +12%  공격 +7%"},
  MC_Enderman={"Rift Step","균열 걸음","Speed +15%  Dark +8%","이속 +15%  어둠 +8%"},
  MC_Spider={"Ambush","매복","Melee +10%  Speed +10%","근접 +10%  이속 +10%"},
  MC_Slime={"Gel Cushion","젤 쿠션","HP +12%  DEF +5%","체력 +12%  방어 +5%"},
  MC_Warden={"Deep Resonance","심연의 공명","Dark +12%  DEF +6%","어둠 +12%  방어 +6%"},
  MC_Wither={"Skull Barrage","해골 포격","Cooldown -12%  ATK +5%","재사용 시간 -12%  공격 +5%"},
  MC_EnderDragon={"End Sovereign","엔드의 지배자","Dragon +15%  Dark +10%","용 +15%  어둠 +10%"},
  MC_Camel={"Desert Caravan","사막의 대상","Fire resist +20%  HP +5%","화염 내성 +20%  체력 +5%"},
  MC_Cat={"Light Paws","가벼운 발걸음","Speed +14%  Cooldown -5%","이속 +14%  재사용 시간 -5%"},
  MC_Chicken={"Early Riser","아침형 일꾼","Work +18%","작업 속도 +18%"},
  MC_Cow={"Sturdy Frame","튼튼한 골격","HP +10%  DEF +6%","체력 +10%  방어 +6%"},
  MC_Fox={"Cunning Pounce","교활한 급습","Speed +12%  Melee +8%","이속 +12%  근접 +8%"},
  MC_Horse={"Gallop","질주","Speed +10%  HP +5%","이속 +10%  체력 +5%"},
  MC_Mooshroom={"Spore Coat","포자 외투","HP +8%  Fire resist +15%","체력 +8%  화염 내성 +15%"},
  MC_Ocelot={"Jungle Stalker","밀림의 추적자","Speed +16%  Melee +5%","이속 +16%  근접 +5%"},
  MC_Panda={"Bamboo Guard","대나무 수비","DEF +12%  HP +5%","방어 +12%  체력 +5%"},
  MC_Parrot={"Echo Call","메아리","Cooldown -12%","재사용 시간 -12%"},
  MC_Pig={"Forager","먹이 사냥꾼","Work +12%  HP +8%","작업 속도 +12%  체력 +8%"},
  MC_Rabbit={"Bounding Stride","껑충걸음","Speed +20%","이속 +20%"},
  MC_Sheep={"Wool Padding","양털 보호막","DEF +8%  Ice resist +20%","방어 +8%  얼음 내성 +20%"},
  MC_Wolf={"Pack Hunter","무리 사냥꾼","Melee +12%  ATK +8%","근접 +12%  공격 +8%"},
  CP_FungalHost={"Mycelium","균사체","Grass +12%  HP +8%","풀 +12%  체력 +8%"},
  CP_IvoryRattle={"Rattle Strike","방울 일격","Cooldown -9%  Dark +10%","재사용 시간 -9%  어둠 +10%"},
  CP_Mossback={"Living Bulwark","살아 있는 방벽","DEF +12%  Grass +8%","방어 +12%  풀 +8%"},
  CP_PatchworkBrute={"Stitched Muscle","꿰맨 근육","Melee +15%  HP +6%","근접 +15%  체력 +6%"},
  CP_PatchworkBruteAlpha={"Reinforced Stitching","강화 봉합","Melee +15%  DEF +10%","근접 +15%  방어 +10%"},
  CP_RedstoneRevenant={"Overclock","오버클록","Electric +12%  Cooldown -8%","번개 +12%  재사용 시간 -8%"},
 }
 function S:detail(p,x,y,w)
  if not p then V:text('NoPal',x,y,w,'Empty slot');return end
  V:text('SelectedName',x,y,w,p.name,true,nil,2);V:text('SelectedLevel',x,y+24,60,'Lv '..p.level)
  local labels={};for id in pairs(p.types)do labels[#labels+1]=native('GetPalElementTypeName',id)end
  V:text('Types',x+65,y+24,w-65,table.concat(labels,' / '))
  V:text('HP',x,y+40,w,'HP '..hp(p.hp)..' / '..hp(p.max));V:bar('HP',x,y+53,w,p.hp/math.max(1,p.max))
  V:text('Stats',x,y+64,w,'Attack '..p.d:GetShotAttack()..'   Defense '..p.d:GetDefense())
  V:text('PartnerTitle',x,y+80,w,'Partner skill');V:well('Partner',x,y+92,w,20);local trait=traits237[p.id]
  if trait then
   local i=UE.language57 and UE.language57.lang=='ko'and 2 or 1
   V:text('Partner',x+4,y+98,w-8,trait[i]..'  |  '..trait[i+2],false)
  else V:text('Partner',x+4,y+98,w-8,p.partner,false)end
  if kit and mode=='Pals'and p.party then kit:button(V,p,x,y,w)end
  local moves=identity186.boss230[p.id]
  local ko=UE.language57 and UE.language57.lang=='ko'
  local custom=moves and self.native230~=p.key
  if moves then
   V:button('Switch230',x+w-91,y+114,91,custom and (ko and '일반 기술'or 'Native')or(ko and '전용 기술'or 'Unique'),'switch230',false,false,16)
  end
  if custom then
   local good,mask=pcall(identity186.mask230,UE,p.d,p.id)
   if not good then mask=7 end
   V:text('ActiveTitle',x,y+118,w-94,ko and '전용 기술'or 'Unique skills')
   local enabled=p.id=='MC_IronGolem'
   for _,id in ipairs(arr(p.d:GetEquipWaza()))do if identity186.label186(p.id,id,false)then enabled=true end end
   for i,row in ipairs(moves)do
    local yy=y+132+(i-1)*25
    local on=mask&(1<<(i-1))~=0
    V:button('ActiveCard'..i,x,yy,w,'','boss230:'..i,not good or not p.party,false,23)
    V:text('ActiveName'..i,x+5,yy+2,w-12,row[ko and 2 or 1],false)
    local status=not enabled and (ko and '기본 기술 필요'or 'Equip native trigger')or on and (ko and '사용 중'or 'Enabled')or(ko and '사용 안 함'or 'Disabled')
    if p.id=='MC_IronGolem'then status=status..(ko and '  /  재사용 6초'or '  /  6s cooldown')end
    V:text('ActiveType'..i,x+5,yy+12,w-75,status,false,on and {R=.65,G=.85,B=1,A=1}or nil)
    V:text('ActivePower'..i,x+w-74,yy+12,69,'Power '..row[3],false,nil,1,2)
   end
  else
  V:text('ActiveTitle',x,y+118,w,'Active skills')
  local equipped=arr(p.d:GetEquipWaza());self.equipped23=equipped
  for i=1,3 do local r=equipped[i]and self:card186(p,equipped[i]);local yy=y+132+(i-1)*25
   V:button('ActiveCard'..i,x,yy,w,'','skill:'..i,not p.party,false,23)
   if r then V:text('ActiveName'..i,x+5,yy+2,w-10,r.label,false);V:text('ActiveType'..i,x+5,yy+12,w-66,r.element,false,{R=.65,G=.85,B=1,A=1});V:text('ActivePower'..i,x+w-65,yy+12,60,'Power '..num(r.power),false,nil,1,2)
   else V:text('ActiveEmpty'..i,x+5,yy+6,w-10,'Empty skill slot',false)end
  end
  end
  V:text('PassiveTitle',x,y+211,75,'Passive skills');V:text('Passives',x+78,y+211,w-128,#p.passiveLabels>0 and table.concat(p.passiveLabels,' / ')or'None',true,nil,2)
 end
 function S:paintSkills23()
  local choice=self.skillChoice23;if not choice then return end
  local p=self:selectedPal();if not p or p.key~=choice.key then self.skillChoice23=nil;return end
  local equipped=arr(p.d:GetEquipWaza());local used={};for _,id in ipairs(equipped)do used[id]=true end
  local rows={};for _,id in ipairs(arr(p.d:GetEquipableWaza()))do if p.d:HasMasteredWaza(id)then local r=self:card186(p,id);if r then rows[#rows+1]=r end end end
  table.sort(rows,function(a,b)return a.power==b.power and a.label<b.label or a.power>b.power end)
  choice.rows=rows;choice.page=R.page(choice.page,#rows,8)
  local under=V.buttons;V.buttons={}
  V:sprite('SkillPicker',-150,-119,446,250,'T_MC_UI_panel');V:text('SkillPickerTitle',-139,-108,420,'Choose a learned skill',true)
  V:text('SkillPickerPal',-139,-93,420,p.name..' / '..t('Active skills')..' '..choice.index,true)
  for i=1,8 do local r=rows[choice.page*8+i];if r then local yy=-76+(i-1)*22
   V:button('Learned'..i,-139,yy,422,'','choose-skill:'..i,used[r.id],false,21)
   V:text('LearnedName'..i,-133,yy+2,275,r.label,false);V:text('LearnedType'..i,-133,yy+12,275,r.element,false,{R=.65,G=.85,B=1,A=1});V:text('LearnedPower'..i,146,yy+7,130,used[r.id]and'Equipped'or'Power '..num(r.power),false,nil,1,2)
  end end
  V:button('SkillPrev',-139,108,26,'<','skill-prev');V:button('SkillNext',-109,108,26,'>','skill-next');V:text('SkillPage',-75,112,90,(choice.page+1)..' / '..math.max(1,math.ceil(#rows/8)))
  V:button('SkillClose',197,108,86,'Close','skill-close')
 end
 function S:replaceSkill23(e,index)
  local choice=self.skillChoice23;local p=self:selectedPal();if not choice or not p or not p.party or p.key~=choice.key then return end
  local r=choice.rows[choice.page*8+index];if not r or not p.d:HasMasteredWaza(r.id)then return end
  local slot=self.party:Get(p.index);if slot:IsEmpty()or slot.ReplicateIndividualParameter:GetAddress()~=p.d:GetAddress()then return end
  local equipped=arr(p.d:GetEquipWaza());for _,id in ipairs(equipped)do if id==r.id then return end end
  local old=equipped[choice.index];local individual=p.d.IndividualId
  local function guid(g)return{A=g.A,B=g.B,C=g.C,D=g.D}end
  local id={PlayerUId=guid(individual.PlayerUId),InstanceId=guid(individual.InstanceId),DebugName=individual.DebugName}
  if old then e.controller:ReplaceEquipWaza_ToServer(id,old,r.id)else e.controller:AddEquipWaza_ToServer(id,r.id)end
  ctx.log('MC_OWNER23_SKILL_REPLACE pal='..p.id..' slot='..choice.index..' old='..tostring(old)..' new='..r.id..' native_rpc=true')
  self.skillPending23=os.clock()+.35;self.skillChoice23=nil;self.dirty=true
 end
 function S:paintPals()
  local st=self:state(mode);local p=self:selectedPal();local count=0
  for i=1,5 do local r=self.partyRows[i];local y=-108+(i-1)*40
   V:button('Party'..i,-290,y,132,'','party:'..i,false,r and p and r.key==p.key,37)
   if r then count=count+1;draw338('PartyIcon'..i,-286,y+4,28,r.icon);V:text('PartyName'..i,-253,y+3,90,r.name,false,nil,2);V:text('PartyLevel'..i,-253,y+25,32,'Lv '..r.level,false);V:bar('PartyHP'..i,-215,y+28,53,r.hp/math.max(1,r.max))end
  end
  V:text('PartyTotal',-235,-129,132,'Party '..count..' / 5')
  V:well('Portrait',-150,-108,164,156);if p then draw338('Portrait',-144,-104,152,p.icon);V:text('Exp',-148,50,158,'EXP '..p.d:GetExp(),true)
   local xp=UE.Object('/Script/Pal.Default__PalUtility'):GetExpDatabase(env.player);local low,high=xp:GetTotalExp(p.level,false),xp:GetTotalExp(p.level+1,false)
   V:bar('XP',-148,64,158,(p.d:GetExp()-low)/math.max(1,high-low));V:text('XPProgress',-148,71,158,num(p.d:GetExp()-low)..' / '..num(high-low))
  end
  V:button('Summon',-149,102,78,'Summon','summon',not p);V:button('Compare',-66,102,78,'Compare','compare',not p,st.compare)
  if not st.compare then self:detail(p,27,-108,263)end
  if p then
   V:text('Work',-149,85,158,'Work '..p.d:GetCraftSpeed())
   if st.compare then local other;for _,r in pairs(self.partyRows)do if r and r~=p then other=r;break end end
    if other then V:well('Compare',27,-108,263,222);V:text('ComparisonTitle',34,-99,249,'Compare',false);V:text('ComparisonName',34,-80,249,p.name..' / '..other.name,false,nil,2);V:text('ComparisonHP',34,-48,249,'HP '..hp(p.max)..' / '..hp(other.max),false);V:text('ComparisonAttack',34,-28,249,'Attack '..p.d:GetShotAttack()..' / '..other.d:GetShotAttack(),false);V:text('ComparisonDefense',34,-8,249,'Defense '..p.d:GetDefense()..' / '..other.d:GetDefense(),false);V:text('ComparisonWork',34,12,249,'Work '..p.d:GetCraftSpeed()..' / '..other.d:GetCraftSpeed(),false)end
   end
  end
 end
 function S:paintPC()
  local st=self:state(mode);st.box=st.box or 0;local rows=R.pals(self.boxRows,st);self.visibleRows=rows
  V:field('Search',-290,-111,154,st.query,'Search name / number...')
  V:button('Type',-132,-111,84,'Type: '..(st.type and native('GetPalElementTypeName',st.type)or t('All')),'type')
  V:button('Passive',-44,-111,104,'Passive: '..(st.passive and native('GetPassiveSkillName',UE.FindOrAddFName(st.passive))or t('All')),'passive')
  V:button('Work',64,-111,100,'Work: '..(st.work and native('GetWorkSuitabilityName',st.work)or t('All')),'work')
  V:button('Sort',168,-111,122,'Sort: '..st.sort,'sort')
  V:text('PartyLabel',-290,-87,122,'Party');V:button('BoxPrev',-157,-88,18,'<','boxprev');V:text('BoxName',-134,-84,150,'Box '..(st.box+1));V:button('BoxNext',39,-88,18,'>','boxnext')
  V:text('BoxCount',67,-84,100,#rows..' / 30')
  for i=1,5 do local p=self.partyRows[i];local y=-68+(i-1)*32
   V:button('Party'..i,-290,y,124,'','party:'..i,false,p and st.pal==p.key,30)
   if p then draw338('PartyIcon'..i,-286,y+2,26,p.icon);V:text('PartyName'..i,-256,y+3,85,p.name,false);V:text('PartyLevel'..i,-256,y+16,85,'Lv '..p.level,false)end
  end
  for i=1,30 do local p=rows[i];local x,y=-156+(i-1)%6*32,-68+math.floor((i-1)/6)*32
   V:sprite('Slot'..i,x,y,32,32,'T_MC_UI_slot');if p then draw338('BoxIcon'..i,x+2,y+2,28,p.icon);V:text('BoxLevel'..i,x+1,y+21,29,p.level,false,nil,1,2)
    if p.favourite then V:text('Star'..i,x+1,y+1,10,'*',false,{R=1,G=1,B=.3,A=1})end
    if st.selected[p.key]then V:fill('Checked'..i,x+1,y+1,5,5,'55FFFF')end
    if st.pal==p.key then V:fill('Selected'..i,x,y,32,1,'FFFFFF')end
    V.buttons[#V.buttons+1]={x=x,y=y,w=32,h=32,action='box:'..i,pal=p}
   end
  end
  local p=self:selectedPal();V:well('Selected',47,-68,243,160)
  if p then draw338('SelectedPortrait',53,-62,58,p.icon);V:text('SelectedName',119,-61,163,p.name,false,nil,2);V:text('SelectedLv',119,-36,160,'Lv '..p.level,false)
   V:text('SelectedHP',55,1,227,'HP '..hp(p.hp)..' / '..hp(p.max),false);V:bar('SelectedHP',55,15,227,p.hp/math.max(1,p.max))
   V:text('SelectedWork',55,30,227,'Work '..p.d:GetCraftSpeed()..' / '..table.concat(p.workLabels,', '),false,nil,2)
   V:text('SelectedPassives',55,55,227,table.concat(p.passiveLabels,', '),false,nil,2)
  end
  V:button('Favourite',47,96,117,p and p.favourite and'Unmark favourite'or'Mark favourite','favourite',not p)
  V:button('Multi',169,96,121,'Multi-select','multi',false,st.multi)
  local all={};for _,r in pairs(self.partyRows)do if r then all[#all+1]=r end end;for _,r in ipairs(self.boxRows)do all[#all+1]=r end
  local summary=R.moveSelection(all,st,p);self.actionSummary=summary
  V:text('Summary',-290,120,276,summary.count..' selected / '..summary.protected..' favourites protected / '..summary.locked..' locked')
  local busy=E.pending or self.queue or self.swapChoice
  V:button('MoveParty',-290,96,124,'Move to party','moveparty',busy or #summary.toParty==0);V:button('MoveBox',-160,96,96,'Move to box','movebox',busy or #summary.toBox==0)
  if self.swapChoice then V:text('Summary',-290,120,576,'Party full: choose a party Pal to swap')end
  V:button('Clear',-59,96,100,'Clear','clear')
 end
 function S:techRows()
  local language=UE.language57.lang
  if not self.technologies or self.techLanguage67~=language then
   E:techRows(env);self.tech=E.tech;local rows={}
   for _,r in ipairs(E.rows67)do
   local name=txt(self.tech:GetTechnologyName(r.name));name=name:gsub('<itemName id=|([^|]+)|/>',function(id)return ctx.items:label(id)end):gsub('<mapObjectName id=|([^|]+)|/>',function(id)return native('GetMapObjectName',UE.FindOrAddFName(id))end)
   local unlock=self.tech:GetRecipeTechlonogy(r.name);r.builds=arr(unlock.UnlockBuildObjects);r.recipes=arr(unlock.UnlockItemRecipes)
   r.label=name;r.category=r.row.IsBossTechnology and'Ancient'or #r.builds>0 and'Buildings'or'Items'
    rows[#rows+1]=r
   end;self.technologies=rows;self.techLanguage67=language
  end

  E.tech=self.tech
  for _,r in ipairs(self.technologies)do
   r.unlocked=self.tech:IsUnlockRecipeTechnology(r.name);r.available=self.tech:IsUnlockableRecipeTechnology(r.name)
   r.materials67=nil
  end
 end
 function S:techIcon(r)
  if valid(r.icon67)then return r.icon67 end
  if not r.iconTriedOwner22 and not self.techIconSeenOwner22[r.id]then
   self.techIconSeenOwner22[r.id]=true;self.techIconQueueOwner22[#self.techIconQueueOwner22+1]=r
  end
 end
 function S:techReason(r)
  if r.unlocked then return'Unlocked'end;if r.available then return'Available now'end
  local lv=env.player.CharacterParameterComponent:GetIndividualParameter():GetLevel();if lv<r.row.LevelCap then return t('Requires Lv')..' '..r.row.LevelCap end
  local points=r.row.IsBossTechnology and self.tech:GetBossTechnologyPoints()or self.tech:GetTechnologyPoints();if points<r.row.Cost then return'Not enough points'end
  local requirement=str(r.row.RequireTechnology);if requirement~='None'and requirement~=''and not self.tech:IsUnlockRecipeTechnology(r.row.RequireTechnology)then return t('Requires technology')..': '..txt(self.tech:GetTechnologyName(r.row.RequireTechnology))end
  local boss=str(r.row.RequireDefeatTowerBoss);if boss~='None'and boss~=''and boss~='0'then return t('Requires boss')..': '..boss end
  local research=str(r.row.RequireResearchId);if research~='None'and research~=''then return t('Requires research')..': '..research end
  return'Native restriction'
 end
 function S:paintTechIcon23(key,x,y,size,r)
  local node=V:node(key,'Image',x,y,size,size)
  if r.atlasPath23==nil then r.atlasPath23=E:techIcon(env,r,true)or false end
  if r.atlasPath23 and U:nativeAtlasIcon23(node,r.atlasPath23)then return node end
  return V:icon(key,x,y,size,self:techIcon(r),true)
 end
 function S:paintTechnology()
  prepare338(self.technologies)
  self.techIconQueueOwner22={};self.techIconSeenOwner22={};self.techIconHeadOwner22=1;self.techIconSlotsOwner23={}
  self.techIconsAfter23=os.clock()+.10
  local st=self:state(mode);st.pins=self.pins;local rows=R.technology(self.technologies,st);self.visibleRows=rows;st.page=R.page(st.page,#rows,20)
  V:text('Points',71,-129,219,'Points '..self.tech:GetTechnologyPoints()..' / Ancient '..self.tech:GetBossTechnologyPoints(),true,nil,1,2)
  V:field('Search',-290,-111,177,st.query,'Search technology...');V:button('Category',-108,-111,123,'Category: '..(st.category or'All'),'category')
  V:button('Available',20,-111,131,'Available now','available',false,st.available);local n=0;for _ in pairs(self.pins)do n=n+1 end
  V:button('Pins',156,-111,134,'Pinned recipes: '..n,'pins',false,st.pinned)
  V:sprite('TechBG',-290,-85,360,180,'T_MC_UI20_tech_background')
  for i=1,20 do local r=rows[st.page*20+i];if r then local x,y=-263+(i-1)%5*65,-71+math.floor((i-1)/5)*41
   V:sprite('TechFrame'..i,x,y,26,26,r.unlocked and'T_MC_UI20_tech_obtained'or'T_MC_UI20_tech_unobtained');local icon=self:paintTechIcon23('TechIcon'..i,x+5,y+5,16,r);local light=(r.unlocked or r.available)and 1 or .4;icon:SetColorAndOpacity({R=light,G=light,B=light,A=1});self.techIconSlotsOwner23[r.id]={{node=icon,light=light}}
   V:text('TechLevel'..i,x-11,y+28,52,'Lv '..r.row.LevelCap,false)
   if self.pins[r.id]then V:text('TechPinned'..i,x+19,y-2,9,'*',false,{R=1,G=1,B=.3,A=1})end
   V.buttons[#V.buttons+1]={x=x,y=y,w=26,h=26,action='tech:'..i,tech=r}
  end end
  local selected=R.visibleTechOW(rows,st.page,st.tech)
  self.selectedTech=selected
  st.tech=selected and selected.id
  if selected then local r=selected;V:text('TechName',82,-83,208,r.label,true,nil,2);local selectedIcon=self:paintTechIcon23('TechSelectedIcon',256,-52,32,r);self.techIconSlotsOwner23[r.id]=self.techIconSlotsOwner23[r.id]or{};table.insert(self.techIconSlotsOwner23[r.id],{node=selectedIcon,light=1});V:text('TechTier',82,-55,166,'Level '..r.row.LevelCap..' / '..r.category)
   V:text('LockReason',82,-33,208,self:techReason(r),true,nil,3)
   local points=r.row.IsBossTechnology and self.tech:GetBossTechnologyPoints()or self.tech:GetTechnologyPoints()
   V:text('TechCost',82,5,208,'Unlock: '..r.row.Cost..' points');V:text('After',82,20,208,'After unlock: '..math.max(0,points-r.row.Cost))
   V:text('Requirements',82,42,208,'Crafting requirements');local mats=self:materials(r)
   for i,m in ipairs(mats)do if i>3 then break end;draw338('MaterialIcon'..i,83,55+(i-1)*16,14,nil,m.id);V:text('MaterialText'..i,102,57+(i-1)*16,183,ctx.items:label(m.id)..' '..m.have..' / '..m.need)end
   V:button('Unlock',82,101,119,'Unlock - '..r.row.Cost,'unlock',r.unlocked or not r.available);V:button('Pin',206,101,84,self.pins[r.id]and'Unpin recipe'or'Pin recipe','pin')
  end
  V:button('Prev',-290,100,24,'<','prev');V:button('Next',-260,100,24,'>','next');V:text('Page',-226,105,286,(st.page+1)..' / '..math.max(1,math.ceil(#rows/20)))
  V:text('Summary',-290,124,504,'Select to inspect; use Unlock to spend points')
 end
 function S:materials(r)
  if r.materials67 then return r.materials67 end;r.materials67={}

  local ok,err=pcall(function()
   local tables=UE.Object('/Script/Pal.Default__PalUtility'):GetMasterDataTables(env.player)
   local access=#r.recipes>0 and tables.Access_ItemRecipeDataTable or tables.Access_BuildObjectDataTable
   local recipe=r.recipes[1]or r.builds[1];if not recipe then return end
   local result={};local row=access:BP_FindRow(recipe,result);if result.bResult==false then return end
   for i=1,(#r.recipes>0 and 5 or 4)do local id=str(row['Material'..i..'_Id']);local need=row['Material'..i..'_Count'];if id~='None'and need>0 then r.materials67[#r.materials67+1]={id=id,need=need,have=ctx.items.native:count(env,id)}end end
  end)
  if not ok and not self.materialReported then self.materialReported=true;ctx.log('MC67_MATERIAL_API_UNAVAILABLE '..tostring(err))end
  return r.materials67
 end
 local scope=identity186
 local mobs={
  {id='zombie',label='Zombie',drops={'MC_RottenFlesh','MC_Bone'}},
  {id='skeleton',label='Skeleton',drops={'MC_Bone','MC_Arrow'}},
  {id='spider',label='Spider',drops={'MC_String'}},
  {id='creeper',label='Creeper',drops={'MC_Gunpowder'}},
  {id='enderman',label='Enderman',drops={'MC_EnderPearl'}},
  {id='slime',label='Slime',drops={'MC_SlimeBall'}},
 }
 function S:paintPalpedia()
  local st=self:state(mode);V:button('Pals',-290,-111,105,'Pals','dexpals',false,st.dexTab=='Pals');V:button('Bestiary',-180,-111,110,'Bestiary','dexmobs',false,st.dexTab=='Bestiary')
  V:field('Search',-65,-111,185,st.query,'Search name / number...')
  if st.dexTab=='Bestiary'then V:text('NightRoster',126,-107,164,t('Night hostiles')..'  '..#mobs)
  else V:button('Filter',126,-111,164,'Show: '..st.dexFilter,'dexfilter')end
  local rows={};for _,r in ipairs(st.dexTab=='Bestiary'and mobs or self.dexRows)do
   if R.contains(r.number,st.query)or((not r.detail or r.detail>=2)and(R.contains(r.label,st.query)or R.contains(r.id,st.query)or(st.dexTab=='Bestiary'and R.contains(t(r.label),st.query))))then
    if st.dexTab=='Bestiary'or st.dexFilter=='All'or(st.dexFilter=='Seen'and r.detail>=2)or(st.dexFilter=='Caught'and r.detail>=3)then rows[#rows+1]=r end
   end
  end;self.visibleRows=rows;st.page=R.page(st.page,#rows,12);V:well('Index',-290,-84,146,192)
  local first=st.page*12+1;local selected=rows[first]
  local selection=st.dexTab=='Bestiary'and'mob'or'dex'
  for i=first,math.min(first+11,#rows)do if rows[i].id==st[selection]then selected=rows[i];break end end
  if selected then st[selection]=selected.id else V:text('EmptyDex',-110,-20,380,'No matching entries')end
  for i=1,12 do local r=rows[st.page*12+i];if r then local y=-79+(i-1)*15
   if selected==r then V:fill('Selected'..i,-286,y,138,14,'555555')end
   V:text('DexRow'..i,-282,y+2,130,(r.number and'#'..r.number..' 'or'')..((not r.detail or r.detail>=2)and r.label or'???'),false)
   V.buttons[#V.buttons+1]={x=-286,y=y,w=138,h=15,action='dex:'..i,dex=r}
  end end
  self.selectedDex23=selected
  if selected then local r=selected;V:well('Portrait',-134,-84,160,150)
   if st.dexTab=='Bestiary'then
    local texture=self:mobIcon(r.id);if texture then V:icon('MobPortrait',-116,-63,120,texture)end
    V:text('DexName',38,-82,252,r.label);V:button('Habitat',38,-63,160,'Habitat map','habitat');V:text('Time',38,-39,252,'Night only');V:text('Catchable',38,-23,252,'Catchable')
    V:text('Drops',38,-4,252,'Drops')
    for i,id in ipairs(r.drops)do
     local y=13+(i-1)*25
     draw338('Drop'..i,38,y,18,nil,id);V:text('DropName'..i,63,y+3,226,ctx.items:label(id))
     V.buttons[#V.buttons+1]={x=38,y=y,w=246,h=18,item=id}
    end
    V:text('NoBonus',-132,78,156,'No capture bonus',true,nil,2)
   else
    local discovered=r.detail>=2;local raidOnly=raidDex:seed(r.id)
    local n,icon=draw338('Portrait',-124,-80,140,r.icon,nil,raidOnly)
    local tint=discovered and 1 or 0;n:SetColorAndOpacity({R=tint,G=tint,B=tint,A=1})
    if raidOnly then raidDex:paint(n,icon,r.id,r.detail)end
    V:text('DexName',38,-82,252,discovered and r.label or'???')
    if discovered then
     if raidOnly then V:text('RaidEncounter',38,-63,252,'Summoning Altar encounter');V:text('Time',38,-42,252,'Raid only / Uncapturable')
     else V:button('Habitat',38,-63,160,'Habitat map','habitat');V:text('Time',38,-42,252,'Time: '..(scope.species[r.id]and'Night only'or db():GetNocturnal(r.name)and'Night only'or'Day and night'))end
     local description=native('GetPalLongDescription',r.name);V:text('Description',38,-25,252,description,true,nil,4)
     local rank={};db():GetWorkSuitabilityRank(r.name,rank);local work={};local vals=rank.WorkSuitabilities or{}
     local function add(k,v)k,v=unwrap(k),unwrap(v);if v>0 then work[#work+1]=native('GetWorkSuitabilityName',k)..' '..v end end
     if type(vals)=='table'then for k,v in pairs(vals)do add(k,v)end else vals:ForEach(add)end
     V:text('Work',38,28,252,table.concat(work,' / '),true,nil,2);V:text('Partner',38,58,252,native('GetPartnerSkillName',r.name),true,nil,2)
     local o={};if _G.MC_OUT_K('GetDropItemData',db(),r.name,1,o)then local drop=o.OutData or o;for i=1,5 do local id=str(drop['ItemId'..i]);if id~='None'then draw338('Drop'..i,38+(i-1)*24,87,18,nil,id);V.buttons[#V.buttons+1]={x=38+(i-1)*24,y=87,w=18,h=18,item=id}end end end
    else V:text('NotSeen',38,-60,252,'Not encountered')end
    V:text('Capture',-132,75,162,raidOnly and'Raid only / Uncapturable'or'Caught: '..(r.capture55 or 0)..' / Capture bonus: '..(r.bonus55 or 0),true,nil,2)
   end
  end
  V:button('Prev',-290,114,24,'<','prev');V:button('Next',-260,114,24,'>','next');V:text('Page',-225,119,84,(st.page+1)..' / '..math.max(1,math.ceil(#rows/12)))
  local collected,total=raidDex:collection(self.dexRows);V:text('Collection',75,-129,215,t('Caught species')..' '..collected..' / '..total,true,nil,1,2)
 end
 function S:mobIcon(id)

  local path;for _,r in ipairs(self.dexRows or{})do if r.id:lower()=='mc_'..id then path=r.icon;break end end
  if not path then
   self.mobPaths=self.mobPaths or dofile(ctx.base..'/native_icons.lua')
   path=self.mobPaths['T_MC_'..id:sub(1,1):upper()..id:sub(2)..'_icon_normal']
  end
  return path and h.asset(path)or nil
 end
 function S:paintHabitat23()
  local st=self:state(mode);local r=st.habitat23;if not r then return end
  self.habitatData23=self.habitatData23 or dofile(ctx.base..'/farm_ground96_data.lua')
  local data=self.habitatData23;local id=r.id
  if not r.name then id='MC_'..id:sub(1,1):upper()..id:sub(2)end
  local allowed={};local spec=data.species[id]
  if scope.species[id]then for k in pairs(data.islands)do allowed[k]=true end
  elseif spec and data.islands[spec.island]then allowed[spec.island]=true;for _,a in ipairs(spec.alternates or{})do allowed[a.island]=true end
  elseif id=='CP_PatchworkBruteAlpha'then allowed.plains=true
  elseif UE.customPalsA and UE.customPalsA.data[id]then allowed[UE.customPalsA.data[id].island]=true end
  self.fieldData23=self.fieldData23 or dofile(ctx.base..'/fieldFA_data.lua')
  local boss=self.fieldData23[id];if boss and data.islands[boss.island]then allowed[boss.island]=true end
  V.buttons={};V:sprite('HabitatPanel',-145,-119,440,250,'T_MC_UI_panel');V:text('HabitatTitle',-133,-108,415,r.label..' / '..t('Habitat map'))
  V:well('IslandOcean',-133,-85,255,187);V:fill('Ocean',-131,-83,251,183,'203B4A')
  local colors={plains='75A949',desert='D9C17F',jungle='388B43',mushroom='A064A3'}
  local names={plains='Plains Island',desert='Desert Island',jungle='Jungle Island',mushroom='Mushroom Island'}
  local lowX,highX,lowY,highY=math.huge,-math.huge,math.huge,-math.huge
  for _,a in pairs(data.islands)do lowX=math.min(lowX,a.origin.X);highX=math.max(highX,a.origin.X);lowY=math.min(lowY,a.origin.Y);highY=math.max(highY,a.origin.Y)end
  local list={};for _,k in ipairs({'plains','desert','jungle','mushroom'})do local a=data.islands[k];local x=-119+(a.origin.Y-lowY)/math.max(1,highY-lowY)*202;local y=-66+(a.origin.X-lowX)/math.max(1,highX-lowX)*122
   V:well('Island'..k,x,y,25,22);V:fill('IslandFill'..k,x+2,y+2,21,18,allowed[k]and colors[k]or'53606A')
   if allowed[k]then V:text('IslandMark'..k,x+7,y+5,14,'+',false);list[#list+1]=names[k]end
   V:text('IslandLabel'..k,math.max(-129,math.min(35,x-12)),y+25,83,names[k],false,nil,1)
  end
  V:text('HabitatLegend',134,-82,145,'Island overview',true,nil,2)
  V:text('HabitatLocations',134,-53,145,#list>0 and table.concat(list,' / ')or boss and'Volcano field encounter'or'No known wild habitat',true,nil,5)
  V:text('HabitatTime',134,10,145,scope.species[id]and'Night only'or'Day and night',true,nil,2)
  V:text('HabitatRule',134,38,145,scope.species[id]and'Allowed island areas; wild hostiles despawn at day.'or boss and'Boss encounter'or'Wild habitat',true,nil,4)
  V:button('HabitatWorldMap',-133,108,160,'Open world map','habitat-world');V:button('HabitatClose',197,108,86,'Close','habitat-close')
 end
 
 local function qlabel(en,ko)return UE.language57 and UE.language57.lang=='ko' and ko or en end
 local function questOut(object,method)
  if not object[method]then return end
  local out={};_G.MC_OUT_K(method,object,out)
  if method=='GetSortedQuestBlocksForUI'or method=='GetQuestBlocks'then return arr(out.OutBlocks or out)end
  local value=out.OutText and txt(out.OutText)
  if value and value~='None'and value:find('%S')then return value end
 end
 local function qread(fn,...)
  local ok,value=pcall(fn,...)
  if ok then return value end
 end
 local function questManager()
  local manager=qread(function()return env.state:GetQuestManager()end)
  if not valid(manager)then manager=UE.Object('/Script/Pal.Default__PalUtility'):GetLocalQuestManager(env.player)end
  assert(valid(manager),'quest manager unavailable')
  return manager
 end
 local function questDetails(row,q)
  local label=qread(questOut,q,'GetQuestNameText');row.named=label~=nil;row.name=label or row.name
  row.desc=qread(questOut,q,'GetQuestDescriptionText')
  if row.done then return end
  local blocks=qread(questOut,q,'GetSortedQuestBlocksForUI')or qread(questOut,q,'GetQuestBlocks')or{}
  for _,block in ipairs(blocks)do
   if valid(block) and not block.bHideFromUI then
    local goal=qread(questOut,block,'GetDescriptionText')or''
    local progress=qread(questOut,block,'GetProgressText')or''
    if progress~=''then row.progress=true end
    if goal~=''or progress~=''then
     row.goals[#row.goals+1]=goal..(progress~=''and '  '..progress or '')
    end
   end
  end
 end
 local function questRows(j)
  local m=questManager()
  local tracked=qread(function()return str(m:GetTrackingQuestId())end)
  local list=j.done and arr(m:GetAllCompletedQuestId())or arr(m:GetAllOrderedQuest())
  local seen={}
  local function add(item)
   local id=j.done and item or item:GetQuestId()
   local key=str(id)
   if seen[key]or key=='None'or key==''then return end
   local kind=m:GetQuestType(id)
   if kind~=1 and kind~=2 then return end
   local row={id=key,name=key:gsub('_',' '),main=kind==1,tracked=not j.done and key==tracked,done=j.done,goals={}}
   local q=item
   if j.done then q=qread(function()return m:GetQuestData(id)end)end
   if valid(q)then qread(questDetails,row,q)end
   seen[key]=true
   if row.tracked then table.insert(j.rows,1,row)else j.rows[#j.rows+1]=row end
  end
  for _,entry in ipairs(list)do
   if not pcall(add,entry)then j.partial=true end
  end
 end
 function S:readQuests318(done,keep)
  local j={rows={},done=done,page=0,index=1,detail=0}
  self.journal318=j
  local ok,err=pcall(questRows,j)
  j.failed=not ok or j.partial
  for i,row in ipairs(j.rows)do if row.id==keep then j.index=i;j.page=math.floor((i-1)/9);break end end
  local names,descriptions,goals,progress,tracked=0,0,0,0,false
  for _,r in ipairs(j.rows)do
   if r.named then names=names+1 end
   if r.desc then descriptions=descriptions+1 end
   goals=goals+#r.goals
   if r.progress then progress=progress+1 end
   if r.tracked then tracked=true end
  end
  ctx.log('MC_QUEST319 names='..names..' descriptions='..descriptions..' goals='..goals..' rowsWithProgress='..progress..' tracked='..tostring(tracked))
  ctx.log('MC_QUEST318 done='..tostring(done)..' rows='..#j.rows..' partial='..tostring(j.partial or false)..(ok and ''or ' '..tostring(err)))
 end
 function S:questClick318(a)
  local j=self.journal318
  if a=='active'or a=='completed'then self:readQuests318(a=='completed');return end
  if a=='refresh'then local r=j.rows[j.index];self:readQuests318(j.done,r and r.id);return end
  if a=='prev'or a=='next'then
   j.page=math.max(0,math.min(math.floor((#j.rows-1)/9),j.page+(a=='prev'and -1 or 1)))
   j.index=j.page*9+1;j.detail=0
  elseif a=='earlier'or a=='later'then j.detail=math.max(0,j.detail+(a=='later'and 1 or -1))
  else local i=tonumber(a:match('^quest:(%d+)$'));if i and j.rows[i]then j.index=i;j.detail=0 end end
 end
 function S:paintQuests318()
  local j=self.journal318
  V:button('Journal_Ongoing',-290,-113,110,qlabel('In progress','진행 중'),'active',false,not j.done)
  V:button('Journal_Cleared',-178,-113,110,qlabel('Completed','완료'),'completed',false,j.done)
  for slot=1,9 do
   local i=9*j.page+slot;local row=j.rows[i]
   if row then
    local label=(row.tracked and '> 'or '')..row.name
    V:button('Journal_Quest'..slot,-290,-93+(slot-1)*22,222,U:trimLabel(label,214),'quest:'..i,false,i==j.index,20)
   end
  end
  local pages=math.max(1,math.ceil(#j.rows/9))
  if pages>1 then
   V:button('Journal_Prev',-290,113,36,'<','prev',j.page==0)
   V:text('Journal_Page',-252,117,146,(j.page+1)..' / '..pages,true,nil,nil,1)
   V:button('Journal_Next',-104,113,36,'>','next',j.page+1>=pages)
  end
  V:well('Journal_Details',-62,-113,352,218)
  V:button('Journal_Refresh',157,116,84,qlabel('Refresh','새로고침'),'refresh')
  if j.failed then V:text('Journal_Warning',-60,119,211,qlabel('Quest data unavailable','퀘스트 정보를 불러올 수 없습니다'))end
  local row=j.rows[j.index]
  if not row then
   local msg=j.failed and qlabel('Try refreshing the journal.','새로고침을 눌러 주세요.')or j.done and qlabel('No completed quests','완료한 퀘스트가 없습니다')or qlabel('No active quests','진행 중인 퀘스트가 없습니다')
   V:text('Journal_Empty',-54,-10,336,msg,false,nil,nil,1);return
  end
  local tag=row.main and qlabel('Main quest','메인 퀘스트')or qlabel('Side quest','서브 퀘스트')
  if row.tracked then tag=tag..qlabel('  /  Tracked','  /  추적 중')end
  local gold={R=1,G=.73,B=.18,A=1}
  V:text('Journal_Category',-52,-103,332,tag,false,gold)
  V:fill('Journal_Rule',-52,-89,332,1,'555555')
  local lines={}
  local function append(value,accent)
   if value then for _,line in ipairs(U:wrap46(value,330,256))do lines[#lines+1]={line,accent}end end
  end
  append(row.name,true)
  if #row.goals>0 then
   append(qlabel('Objectives','목표'),true)
   for _,goal in ipairs(row.goals)do append('- '..goal)end
  end
  if row.desc and row.desc~=row.name then append(qlabel('Description','설명'),true);append(row.desc)end
  local last=math.max(0,math.ceil(#lines/13)-1)
  j.detail=math.min(j.detail,last)
  for i=1,13 do local line=lines[j.detail*13+i]
   if line then V:text('Journal_Line'..i,-52,-82+(i-1)*12,332,line[1],false,line[2]and gold or {R=1,G=1,B=1,A=1})end
  end
  if last>0 then
   V:button('Journal_Earlier',-52,80,36,'<','earlier',j.detail==0)
   V:text('Journal_Section',-14,84,256,(j.detail+1)..' / '..(last+1),false,nil,nil,1)
   V:button('Journal_Later',244,80,36,'>','later',j.detail==last)
  end
 end

 function S:paint()
  local at=os.clock();V=View(ctx,U,ns,ns.unit67)
  V:sprite('Panel',-300,-137,600,274,'T_MC_UI_panel');V:text('Title',-290,-129,270,titles[mode])
  if mode=='Pals'and kit and kit.modal and kit:paint(V,self:selectedPal())then
   
  elseif mode=='Pals'and self.skillChoice23 then self:paintSkills23()
  elseif mode=='Palpedia'and self:state(mode).habitat23 then self:paintHabitat23()
  else
   V:button('Back',244,116,46,'Back','back')
   if mode=='Pals'then self:paintPals()elseif mode=='PC'then self:paintPC()elseif mode=='Technology'then self:paintTechnology()elseif mode=='Quests'then self:paintQuests318()else self:paintPalpedia()end
  end
  V:finish();self.dirty=false;ctx.log(string.format('MC67_PAINT mode=%s ms=%.3f',mode,(os.clock()-at)*1000))
 end
 function S:show(e,k,nodes,root)
  if kit then kit:close()end
  env,mode,ns=e,k,nodes;local _,u,dpi,size=U:metrics(e);local scale=math.max(1,math.min(math.floor(u*dpi+.5),math.floor(size.X/616),math.floor(size.Y/328)));ns.unit67=scale/dpi;D.uiFactor=ns.unit67/3;D.uiOffset46=0;ns.ui67=true;self:loadPins();U:hideTooltip(ns)
  local canvas=ns.CanvasPanel_0;local dim=ns.Dim
  for key,node in pairs(ns)do if key:sub(1,4)~='S67_'and valid(node)and node:GetAddress()~=canvas:GetAddress()and(not valid(dim)or node:GetAddress()~=dim:GetAddress())then pcall(function()node:SetRenderOpacity(0)end)end end
  canvas:SetRenderOpacity(1);if valid(dim)then dim:SetRenderOpacity(1)end
  U:navTabs(ns,e,k)
  if k=='Pals'or k=='PC'then E:prepare67(e,nodes);self:palRows();if k=='PC'then self:sync155()end
  elseif k=='Quests'then titles.Quests=qlabel('Quests','퀘스트');self:readQuests318(false)
  elseif k=='Technology'then E:prepare67(e,nodes,k);self:techRows()
  else F:prepare67(e,root);self.dexRows=F.catalog55 and F.catalog55.rows or{}end
  self:paint();self.open=true;self.nextData=os.clock()+1;self.ns67=ns;self.mode67=k
 end
 function S:close()self.journal318=nil;
  if kit then kit:close()end
  
  if self.states.Palpedia then self.states.Palpedia.habitat23=nil end
  self.selectedDex23=nil
  self:release155();self.skills23=nil;self.open=false;self.skillChoice23=nil;self.skillPending23=nil;self.drag=nil;self.queue=nil;self.swapChoice=nil;self.ns67=nil;self.mode67=nil;self.techIconQueueOwner22=nil;ns,mode,env,V=nil,nil,nil,nil
 end
 function S:move(e,source,target,expected)
  if expected and occupant155(source)~=expected then
   self.queue=nil;self.swapChoice=nil;self:palRows();self.dirty=true
   ctx.log('MC_PC_STALE_SELECTION');return
  end
  E:move(e,source,target)
  
  if not E.pending then self:palRows();self.dirty=true end
 end
 function S:cycle(st,key,choices)
  local current=st[key];local index=0;for i,v in ipairs(choices)do if v==current then index=i;break end end;st[key]=choices[index+1];st.page=0
 end
 function S:click(e,x,y,shift,right)
  if not self.open then return end;env=e;local hit
  for _,r in ipairs(ns.buttons67 or{})do if inside(r,x,y)then hit=r;break end end
  if hit and hit.field then U:focusField(env,hit.field);return end
  if U:editing()then U:clearField()end
  if not hit or hit.disabled or not hit.action then return end
  local st=self:state(mode);local a=hit.action;ctx.log('MC67_ACTION mode='..mode..' action='..a)
  if mode=='Palpedia'and self.dirty and(a=='habitat'or a:match('^dex:'))then self:paint();return end
  if a=='back'then D:close();return
  elseif mode=='Quests'then self:questClick318(a);self:paint();return
  elseif mode=='Pals'and kit and a:match('^kit%-')then kit:click(self:selectedPal(),a)
  elseif a=='type'then self:cycle(st,'type',{1,2,3,4,5,6,7,8,9})
  elseif a=='work'then self:cycle(st,'work',{1,2,3,4,5,6,7,8,9,10,11,12,13})
  elseif a=='passive'then local list,seen={},{};for _,r in ipairs(self.boxRows)do for id in pairs(r.passives)do if not seen[id]then seen[id]=true;list[#list+1]=id end end end;table.sort(list);self:cycle(st,'passive',list)
  elseif a=='sort'then self:cycle(st,'sort',{'Manual','Level','Name','Favourite'});st.sort=st.sort or'Manual'
  elseif a=='boxprev'or a=='boxnext'then local storage=env.controller:GetPalPlayerState():GetPalStorage();st.box=R.page((st.box or 0)+(a=='boxprev'and-1 or 1),storage:GetPageNum(),1);env.controller:GetPalPlayerState():RequestPalBoxSyncPage_ToServer(st.box);self:palRows();self:sync155()
  elseif a=='multi'then st.multi=not st.multi
  elseif a=='clear'then st.selected={};self.queue=nil;self.swapChoice=nil
  elseif a=='favourite'then local p=self:selectedPal();if p then UE.Object('/Script/Pal.Default__PalUIUtility'):ToggleFavoritePalBySlot(env.player,p.slot);self:palRows()end
  elseif a=='moveparty'or a=='movebox'then self.queue={};local target=a=='moveparty'and self.party or self.box
   for _,r in ipairs(a=='moveparty'and self.actionSummary.toParty or self.actionSummary.toBox)do self.queue[#self.queue+1]={source=r.slot,target=target,key=r.key,toParty=a=='moveparty'}end
  elseif a:match('^party:')then local i=tonumber(a:match('%d+'));local p=self.partyRows[i]
   if self.swapChoice then local job=self.swapChoice;local target=self.party:Get(i-1)
    if not target:IsLocked()then self.swapChoice=nil;st.selected[job.key]=nil;self:move(e,job.source,target,job.key)end
   elseif p then st.pal=p.key;if st.multi or shift then st.multi=true;st.selected[p.key]=not st.selected[p.key]else self.drag={pal=p,x=x,y=y,index=i}end end
  elseif a:match('^box:')then local p=hit.pal;st.pal=p.key;if st.multi or shift then st.multi=true;st.selected[p.key]=not st.selected[p.key]end
  elseif a=='summon'then local p=self:selectedPal();if p and p.party then
    
   local controller=e.controller;local holder=controller.BP_OtomoPalHolderComponent
   for _=1,5 do if holder:GetSelectedOtomoID()==p.index then break end;controller:OnOtomoChangeIncrement()end
    local timers=dofile(ctx.base..'/timers.lua');local epoch=ctx.epoch();local wanted=p.index
    D:close()

    timers.after(450,function()
     if ctx.epoch()~=epoch or D.open or ctx.items.open then return end
     local current=ctx.environment();if not current or current.status~='alive'then return end
     local pc=current.controller;if pc.BP_OtomoPalHolderComponent:GetSelectedOtomoID()~=wanted then return end
      local h=pc.BP_OtomoPalHolderComponent
      if not h:IsDeadSelectedOtomo()then h:ActivateCurrentOtomoNearThePlayer()end
    end,'pals-screen-summon-press');return
  end
  elseif a=='habitat'then local r=self.selectedDex23;if r then
   local id=r.id;local custom=id:sub(1,3)=='MC_'or id=='CP_PatchworkBruteAlpha'or st.dexTab=='Bestiary'or(UE.customPalsA and UE.customPalsA.data[id])
   if custom then st.habitat23=r else D:openNativeHabitat23(e,r);return end
  end
  elseif a=='habitat-close'then st.habitat23=nil
  elseif a=='habitat-world'then st.habitat23=nil;D:close();for _,w in ipairs(FindAllOf('WBP_PalHUD_InGame_InputListener_C')or{})do if valid(w)and w:GetOwningPlayer():GetAddress()==e.controller:GetAddress()then w:OnTriggerWorldMap();break end end;return
  elseif a=='compare'then st.compare=not st.compare
  elseif a=='switch230'then
   local p=self:selectedPal()
   if p and identity186.boss230[p.id]then
    if self.native230==p.key then self.native230=nil else self.native230=p.key end
    self.dirty=true
   end
  elseif a:match('^boss230:[123]$')then
   local p=self:selectedPal()
   if p and p.party and identity186.boss230[p.id]and self.native230~=p.key then
    local slot=self.party:Get(p.index)
    if not slot:IsEmpty()and slot.ReplicateIndividualParameter:GetAddress()==p.d:GetAddress()then
     local ok,err=pcall(identity186.mask230,UE,p.d,p.id,tonumber(a:sub(-1)))
     if not ok then ctx.log('MC230 selection failed '..tostring(err))end
     self.dirty=true
    end
   end
  elseif a:match('^skill:')then local p=self:selectedPal();if p and p.party then self.skillChoice23={key=p.key,index=tonumber(a:match('%d+')),page=0}end
  elseif a=='skill-close'then self.skillChoice23=nil
  elseif a=='skill-prev'or a=='skill-next'then local c=self.skillChoice23;if c then c.page=R.page(c.page+(a=='skill-prev'and-1 or 1),#c.rows,8)end
  elseif a:match('^choose%-skill:')then self:replaceSkill23(e,tonumber(a:match('%d+')))
  elseif a=='category'then self:cycle(st,'category',{'Buildings','Items','Ancient'})
  elseif a=='available'then st.available=not st.available;st.page=0
  elseif a=='pins'then st.pinned=not st.pinned;st.page=0
  elseif a=='pin'then local r=self.selectedTech;if r then self.pins[r.id]=not self.pins[r.id]or nil;self:savePins()end
  elseif a=='unlock'then local r=self.selectedTech;if r then E:unlock(env,r);self:techRows()end
  elseif a:match('^tech:')then st.tech=hit.tech.id
  elseif a=='prev'or a=='next'then local page=R.page(st.page+(a=='prev'and-1 or 1),#self.visibleRows,mode=='Technology'and 20 or 12);if page==st.page then return end;st.page=page
  elseif a=='dexpals'or a=='dexmobs'then st.dexTab=a=='dexpals'and'Pals'or'Bestiary';st.page=0
  elseif a=='dexfilter'then self:cycle(st,'dexFilter',{'All','Seen','Caught'});st.dexFilter=st.dexFilter or'All';st.page=0
  elseif a:match('^dex:')then st[st.dexTab=='Bestiary'and'mob'or'dex']=hit.dex.id
  end

  if a=='prev'or a=='next'then
   if mode=='Technology'then self.selectedTech=nil;self.techIconQueueOwner22=nil end
   self.dirty=true
  else ctx.phaseC:play('ui.button.click',env.player:K2_GetActorLocation(),.2);self:paint()end
 end
 function S:tick(e)
  if not self.open then return end;env=e;local st=self:state(mode);local field=ns.field67
  if self.syncPage155 then self:poll155()end
  if self.skillPending23 and os.clock()>=self.skillPending23 then self.skillPending23=nil;self:palRows();self.dirty=true end
  if valid(field)then local q=txt(field:GetText());if q~=st.query then st.query=q;st.page=0;self.dirty=true;ctx.log('MC67_SEARCH mode='..mode..' length='..#q)end end
  if mode=='Technology'and os.clock()>=(self.nextData or 0)then
   self.nextData=os.clock()+.5
   local d=e.player.CharacterParameterComponent:GetIndividualParameter()
   local signature=d:GetLevel()..':'..self.tech:GetTechnologyPoints()..':'..self.tech:GetBossTechnologyPoints()
   if signature~=self.techStateSignature then self.techStateSignature=signature;self:techRows();self.dirty=true end
  end
  if E.pending then E:checkMove(e);if not E.pending then self:palRows();self.dirty=true end end
  if self.queue and not E.pending and not self.swapChoice then
   local job=table.remove(self.queue,1)
   if job then
    local target;for i=0,job.target:Num()-1 do local slot=job.target:Get(i);if slot:IsEmpty()and not slot:IsLocked()then target=slot;break end end
    if target then st.selected[job.key]=nil;self:move(e,job.source,target,job.key)
    elseif job.toParty then self.swapChoice=job;ctx.log('MCA_PC_SWAP_CHOICE party_full=true')
    else ctx.log('MC_E_PC_QUICK_REJECT no_free_slot');self.queue=nil;U:notify('No free slots','')end
   else self.queue=nil end
   self.dirty=true
  end
  local x,y=ctx.items:mouse(e);x,y=x/3,y/3
  if self.drag and not e.controller:IsInputKeyDown({KeyName=UE.FindOrAddFName('LeftMouseButton')})then
   local drag=self.drag;self.drag=nil;if math.abs(x-drag.x)+math.abs(y-drag.y)>8 then for _,r in ipairs(ns.buttons67 or{})do if r.action and r.action:match('^party:')and inside(r,x,y)then local i=tonumber(r.action:match('%d+'));if i~=drag.index then self:move(e,drag.pal.slot,self.party:Get(i-1),drag.pal.key)end;break end end end
  end
  if self.dirty then self:paint()end
  local tip;for _,r in ipairs(ns.buttons67 or{})do if inside(r,x,y)then
   if r.tech then tip={title=r.tech.label,lines={self:techReason(r.tech),'Cost: '..r.tech.row.Cost..' points'},source='Palworld',exclude=r}
   elseif r.pal then tip={title=r.pal.name,lines={'Lv '..r.pal.level,'HP '..hp(r.pal.hp)..' / '..hp(r.pal.max)},source='Palworld',exclude=r}
   elseif r.item then U:tooltip(ns,{id=r.item,exclude=r},ctx.items:label(r.item),x,y,ns.unit67);return end;break end end
  U:richTooltip(ns,tip,x,y,ns.unit67);U:navHover(ns,e,x,y)
 end
 dofile(ctx.base..'/timers.lua').frame('owner22-technology-icons',function()
  if not S.open or mode~='Technology'or not S.techIconQueueOwner22 then return end
  if os.clock()<(S.techIconsAfter23 or 0)then return end
  local begun=os.clock();local loaded=0
  repeat
   local i=S.techIconHeadOwner22 or 1;local r=S.techIconQueueOwner22[i];if not r then break end
  S.techIconHeadOwner22=i+1;r.iconTriedOwner22=true
  local ok,icon=pcall(E.techIcon,E,env,r)
  if ok and valid(icon)then r.icon67=icon;U:retainTexture(icon)
   
   for _,slot in ipairs(S.techIconSlotsOwner23[r.id]or{})do U:rawIcon67(slot.node,icon);slot.node:SetColorAndOpacity({R=slot.light,G=slot.light,B=slot.light,A=1});U:visible(slot.node,3)end
  elseif not ok then ctx.log('MC_OWNER_TECH_ICON_REJECT id='..r.id..' '..tostring(icon))end
   loaded=loaded+1
  until loaded>=4 or os.clock()-begun>=.003
  S.lastIconSlice23=(os.clock()-begun)*1000

 end)
 dofile(ctx.base..'/timers.lua').onEpoch('screens67',function()S:close();S.palCache={};S.states={};S.mobIcons=nil;S.pinPath=nil;S.queue=nil;S.technologies=nil;S.tech=nil;S.techLanguage67=nil end)
 return S
end
