-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
 local UE,valid=ctx.UE,ctx.valid;local T=dofile(ctx.base..'/timers.lua')
 local data=dofile(ctx.base..'/custom_palsA_data.lua')
 local x8=dofile(ctx.base..'/slice_x8_data.lua').alpha
 data[x8.id]={name='PatchworkBrute',island='plains',attack=true,position=x8.position,ground=x8.ground}
 local C={data=data,classes={},events={},ready=false,scans=0,actors={},pending={},known={},cursor=0}
 C.motion=dofile(ctx.base..'/custom_motionAc.lua')(ctx)
 C.size=dofile(ctx.base..'/custom_sizeB.lua')(ctx)
 C.alphaX8=dofile(ctx.base..'/slice_alpha_x8.lua')(ctx)
 C.fx=dofile(ctx.base..'/custom_fxI.lua')(ctx)
 local function record(kind,id,extra)
  local v=extra or{};v.kind=kind;v.id=id;v.at=os.clock();C.events[#C.events+1]=v
  if #C.events>80 then table.remove(C.events,1)end
  ctx.log('MCA_CUSTOM_'..kind..' id='..tostring(id))
 end

 local function guard271(actor,cp,original,name)
  if UE.raid31 and UE.raid31.active then return false end
  local e=ctx.environment()
  if not e or not valid(e.controller) or e.controller:IsRiding()then return false end
  local holder=e.controller.BP_OtomoPalHolderComponent
  local active=valid(holder)and holder:TryGetSpawnedOtomo()
  if not valid(active)or active:GetAddress()~=actor:GetAddress()then return false end
  local H=UE.zombie77.identity186
  local _,only=H.equipped186({species='MC_Warden',kind='warden',parameter=cp})
  if not only then return false end
  
  if name:find('/Action/Waza/',1,true)then return true end
  local c=original
  for i=1,12 do
   if not valid(c)then break end
   if c:GetFullName():find('/Script/Pal.PalActionWazaBase',1,true)then return true end
   c=c:GetSuperStruct()
  end
  return false
 end
 local function replace(context,_,actionClass)
  if UE.cattivaPilot and ctx.ready()then UE.cattivaPilot:before(context,actionClass)end
  if not C.ready or not ctx.ready()then return end
  local component=context:get();if not valid(component)then return end
  local actor=component:GetOwner();if not valid(actor)then return end
  
  local cp=actor.CharacterParameterComponent;if not valid(cp)then return end
  local ip=cp:GetIndividualParameter();if not valid(ip)then return end
  local id=ip:GetCharacterID():ToString();local replacement=C.classes[id]
  if data[id]and actor:GetClass():GetFullName():find('/Game/Fleet292/',1,true)then
   if id=='CP_FungalHost' and not (UE.raid31 and UE.raid31.active)then
    local cl=actionClass:get()
    if valid(cl)and cl:GetFullName():find('PC292_FungalHost_SporePuff',1,true)then
     local at=os.clock();local address=actor:GetAddress()
     if C.last292~=address or at-(C.at292 or 0)>.3 then
      C.last292=address;C.at292=at;C.fx:queue(actor,at,false)
     end
    end
   end
   return
  end
  if not valid(replacement)then return end
  local e=ctx.environment()
  if e and e.controller:IsRiding()and valid(e.controller.Pawn)and e.controller.Pawn:GetAddress()==actor:GetAddress()
   and id~='MC_Warden'and id~='MC_Wither'and id~='MC_EnderDragon'then return end
  local original=actionClass:get();if not valid(original)then return end
  local needle=(id=='MC_Wither'or id=='MC_EnderDragon')and'BP_ActionAirCanon_C'or id=='MC_Warden'and'BP_Action_Unique_Gorilla_GroundPunch_C'or'BP_Action_Unique_PinkCat_CatPunch_C'
  local originalName=original:GetFullName()
  if originalName:find('/Game/Fleet291/',1,true)then return end
  if id=='MC_Warden'then
   if originalName:find('/Game/PC_Warden290/PC290_',1,true)then return end
   local s=UE.zombie77.hosts[actor:GetAddress()]
   if s and s.primary275 and e and valid(e.controller)and not e.controller:IsRiding()
    and not (UE.raid31 and UE.raid31.active)and not s.recall108 and not s.capturing and not s.deadAt then
    local holder=e.controller.BP_OtomoPalHolderComponent
    local active=valid(holder)and holder:TryGetSpawnedOtomo()
    if valid(active)and active:GetAddress()==actor:GetAddress() then
     local H=UE.zombie77.identity186
     if H.riding186(s,e,UE,valid)then return end
     local ok,_,only=pcall(H.equipped186,s)
     if ok and only and ((s.mask230 or 7)&1)==1 then
      if (originalName:find('PinkCat_CatPunch',1,true)or originalName:find('Gorilla_GroundPunch',1,true)
       or originalName:find('BP_DebugMissWaza_C',1,true))and valid(C.classes.WardenSlam278)then
       actionClass:set(C.classes.WardenSlam278);record('ATTACK_SELECTED',id,{actor=actor:GetAddress()})
      end
      return
     end
    end
   end
  end
  local modern=needle:gsub('BP_Action_Unique_','BP_UniqueAction_')
   if id=='MC_Skeleton'then
    
    if not UE.mobs66 or not UE.mobs66.arrowsVA then return end
    if not(originalName:find('RobinHood',1,true)and originalName:find('Snipe',1,true))then return end
   elseif not originalName:find(needle,1,true)and not originalName:find(modern,1,true)and not originalName:find('BP_DebugMissWaza_C',1,true)then
    if id~='MC_Warden'or originalName:find('BP_Action_Ac_Golem',1,true)then return end
    local ok,redirect=pcall(guard271,actor,cp,original,originalName)
    if not ok or not redirect then return end
    if C.redirect271~=originalName then C.redirect271=originalName;ctx.log('MC271 Warden redirected '..originalName)end
   end
  actionClass:set(replacement);record('ATTACK_SELECTED',id,{actor=actor:GetAddress()})
 end
 T.hook('/Script/Pal.PalActionComponent:PlayAction',replace)
 T.hook('/Script/Pal.PalActionComponent:PlayActionParameter',replace)
 
 for id in pairs(data)do
  local key='BP_'..id:sub(4)
  NotifyOnNewObject('/Game/Fleet292/'..key..'.'..key..'_C',function(actor)
   if #C.pending<64 then C.pending[#C.pending+1]={actor=actor,id=id,epoch=T.epoch}end
  end)
 end
 local notifiedX8={}
 for id,spec in pairs(data)do
  if not notifiedX8[spec.name]then notifiedX8[spec.name]=true
  NotifyOnNewObject('/Game/CustomPalsA1/BP_'..spec.name..'.BP_'..spec.name..'_C',function(a)
   if #C.pending<64 then C.pending[#C.pending+1]={actor=a,id=id,epoch=T.epoch}end
  end)
  end
 end
 T.loop(100,function()
  if not ctx.ready()then return end
  local e=ctx.environment();if not e then return end
  if not C.ready then

   if UE.loadingCover51 and(UE.loadingCover51.at or UE.loadingCover51.armed)then return end
   if not C.startupJobsX7 then
    C.startupJobsX7={};C.startupIndexX7=1
    for id,spec in pairs(data)do
     UE.zombie77.farmGround.data.species[id]=spec
     
     if spec.attack and id~='CP_FungalHost'then
      local name='BP_Action_A_'..spec.name
      C.startupJobsX7[#C.startupJobsX7+1]={id=id,path='/Game/CustomPalsA1/'..name..'.'..name..'_C'}
     end
    end
    C.startupJobsX7[#C.startupJobsX7+1]={id='WardenSlam278',path='/Game/PC_Warden290/PC290_Slam.PC290_Slam_C'}
   C.startupJobsX7[#C.startupJobsX7+1]={id='MC_IronGolem',path='/Game/CustomPalsA1/BP_Action_Ac_Golem.BP_Action_Ac_Golem_C'}
   end
   local job=C.startupJobsX7[C.startupIndexX7]
   if job then
    
    C.classes[job.id]=UE.zombie77:asset(job.path);C.startupIndexX7=C.startupIndexX7+1
    return false
   end
   C.startupJobsX7=nil;C.startupIndexX7=nil
   C.classes.MC_Wither=C.classes.MC_IronGolem;C.classes.MC_EnderDragon=C.classes.MC_IronGolem
   C.classes.MC_Warden=C.classes.MC_IronGolem;C.classes.MC_Skeleton=C.classes.MC_IronGolem
   C.ready=true;C.fx:install();record('READY','all')
  end
  C.fx:tick(e,os.clock())
  C.alphaX8:tick(e,os.clock())
  local row=table.remove(C.pending,1)
  if row and row.epoch==T.epoch and valid(row.actor)then
   local a=row.actor;local cp=a.CharacterParameterComponent
   if not valid(cp)then
    row.tries=(row.tries or 0)+1;if row.tries<20 then C.pending[#C.pending+1]=row end
   else
    local w=a:GetWorld()
    if valid(w)and w:GetAddress()==e.world:GetAddress()then
     local ip=cp:GetIndividualParameter();if not valid(ip)then
      row.tries=(row.tries or 0)+1
      if row.tries<64 then C.pending[#C.pending+1]=row end
      return false
     end
     local actual=ip:GetCharacterID():ToString();if not data[actual]then return false end;row.id=actual
     if not (UE.raid31 and UE.raid31.active) and a:GetClass():GetFullName():find('/Game/Fleet292/',1,true)then
      local ok,why=pcall(function()
       local uid=ip.SaveParameter.OwnerPlayerUId
       if uid and (uid.A~=0 or uid.B~=0 or uid.C~=0 or uid.D~=0)then
        UE.zombie77.identity186.deck291({host=a,parameter=cp,species=actual,main291=true,owned108=true},valid)
       end
      end)
      if not ok then ctx.log('MC292 legacy '..tostring(why))end
     end
     local name=a:GetFullName();C.known[name]=row.id
     local found=false;local key=a:GetAddress()
     for _,v in ipairs(C.actors)do
      if v.name==name then
       if v.key~=key or v.id~=row.id or not valid(v.actor)then
        if v.key then C.motion.rows[v.key]=nil end
        v.actor=a;v.id=row.id;v.key=key;v.due=nil
       end
       found=true;break
      end
     end
     if not found then C.actors[#C.actors+1]={actor=a,id=row.id,name=name,key=key}end
    end
   end
  end
  if #C.actors==0 then return end
  C.cursor=C.cursor%#C.actors+1;row=C.actors[C.cursor]
  local a,id=row.actor,row.id
  if not valid(a)then C.known[row.name]=nil;if row.key then C.motion.rows[row.key]=nil end;table.remove(C.actors,C.cursor);C.cursor=C.cursor-1;return end
  local now=os.clock();if now<(row.due or 0)then return end;row.due=now+1
  if valid(a.CharacterParameterComponent)then
   T.measure('custom:size',C.size.sample,C.size,a,e,id)
   if id==x8.id then C.alphaX8:check(a,e,id)else T.measure('custom:ground',UE.zombie77.farmGround.check,UE.zombie77.farmGround,a,e,id)end 
   if id~=x8.id then T.measure('custom:motion',C.motion.sample,C.motion,a,e,id)end 
  end
 end,'custom-palsA')
 T.onEpoch('custom-palsA',function()
  C.events={};C.scans=0;C.actors={};C.pending={};C.cursor=0;C.motion:reset();C.size:reset();C.alphaX8:reset()
  
  T.after(1000,function()for name,id in pairs(C.known)do local a=StaticFindObject(name);if valid(a)then C.pending[#C.pending+1]={actor=a,id=id,epoch=T.epoch}end end end,'custom-reacquire')
 end)
 return C
end
