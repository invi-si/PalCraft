-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local H={species={MC_Zombie=true,MC_Skeleton=true,MC_Spider=true,MC_Creeper=true,MC_Slime=true,MC_Enderman=true}}
function H.night(hour,startHour,endHour)
 if type(hour)~='number'or type(startHour)~='number'or type(endHour)~='number'then return end
 if hour<0 or hour>=24 or startHour<0 or startHour>=24 or endHour<0 or endHour>=24 or startHour==endHour then return end
 if startHour>endHour then return hour>=startHour or hour<endHour end
 return hour>=startHour and hour<endHour
end
function H.clock(UE,valid,player)
 local utility=UE.Object('/Script/Pal.Default__PalUtility')
 local tm=utility:GetTimeManager(player);local settings=utility:GetGameSetting(player)
 if valid(tm)and valid(settings)then return tm:GetCurrentPalWorldTime_Hour(),settings.NightStartHour,settings.NightEndHour end
end
function H.inside(islands,p)
 if not islands or not p then return false end
 local island=islands:at(p)
 return island~=nil and island:height(p.X,p.Y)~=nil
end
function H.reason(id,owned,capturing,hour,inside,startHour,endHour)
 if not H.species[id]or owned or capturing then return end
 local night=H.night(hour,startHour,endHour);if night==nil then return end
 if not night then return'daylight'end
 if not inside then return'outside-islands'end
end

local cat186='Unique_PinkCat_CatPunch'
H.signatures={
 MC_Zombie={cat186,'Zombie Charge','좀비 돌진'},
 MC_Skeleton={'Unique_RobinHood_BowSnipe','Skeleton Archery','스켈레톤 궁술'},
 MC_Spider={'Unique_Garm_Bite','Spider Pounce','거미 급습'},
 MC_Creeper={cat186,'Creeper Explosion','크리퍼 폭발'},
 MC_Slime={cat186,'Slime Bounce','슬라임 점프'},
 MC_Enderman={cat186,'Ender Ambush','엔더 기습'},
 MC_Warden={'Unique_MC_Warden_GroundSlam','Ground Slam','지면 강타'},
 MC_Wither={'AirCanon','Wither Skulls','위더 해골'},
 MC_EnderDragon={'AirCanon','Dragon Breath','드래곤 브레스'}
}

H.boss230={
 MC_IronGolem={{'Iron Uppercut','강철 올려치기',120}},
 MC_Warden={{'Ground Slam','지면 강타',750},{'Sonic Boom','음파 공격',250},{'Charge','돌진',250}},
 MC_Wither={{'Skull Barrage','해골 연사',200},{'Blue Skull','푸른 해골',300}},
 MC_EnderDragon={{'Fireball','화염구',150},{'Dragon Dive','수직 강하',1000},{'Dragon Breath','드래곤 브레스',150}}
}
function H.on230(s,i)
 if s.species=='MC_Wither' and i>2 then return false end
 return not s.owned108 or ((s.mask230 or 7)&(1<<(i-1)))~=0
end
function H.uppercut239(s,now,raid)
 if raid or s.kind~='irongolem' or s.species~='MC_IronGolem' or not H.on230(s,1)then return false end
 if s.uppercutOwner239~=s.host then s.uppercutOwner239=s.host;s.uppercutAt239=nil end
 if now<(s.uppercutAt239 or 0)then return false end
 s.uppercutAt239=now+6
 return true
end
function H.read230(UE,s)
 if s.species=='MC_IronGolem'then s.check186=os.clock()+.5 end
 if not H.boss230[s.species]then return end
 s.mask230=nil
 if s.owned108 and (s.main291 or s.species=='MC_Warden')then s.mask230=s.equipped283 end
end

local ids186
function H.resolve186(name)
 if not ids186 then
  local found={}
  local ok=pcall(function()
   local enum=StaticFindObject('/Script/Pal.EPalWazaID')
   enum:ForEachName(function(n,v)
    local id=type(n)=='string'and n or n:ToString()
    found[id:match('([^:]+)$')]=v
   end)
  end)
  if not ok or not next(found)then return end
  ids186=found
 end
 return ids186[name]
end
H.fleet291={}
H.actions291={}
H.actions291.PC291_Wither_Barrage={'MC_Wither',1,0.34,true}
H.actions291.PC291_Wither_BlueSkull={'MC_Wither',2,0.58,true}
H.fleet291.MC_Wither={old='AirCanon',{"Unique_MC_Wither_Barrage","Skull Barrage","해골 연사"},{"Unique_MC_Wither_BlueSkull","Blue Skull","푸른 해골"}}
H.actions291.PC291_EnderDragon_Fireball={'MC_EnderDragon',1,0.42,true}
H.actions291.PC291_EnderDragon_Dive={'MC_EnderDragon',2,0.35,true}
H.actions291.PC291_EnderDragon_Breath={'MC_EnderDragon',3,0.53,true}
H.fleet291.MC_EnderDragon={old='AirCanon',{"Unique_MC_EnderDragon_Fireball","Fireball","화염구"},{"Unique_MC_EnderDragon_Dive","Dragon Dive","수직 강하"},{"Unique_MC_EnderDragon_Breath","Dragon Breath","드래곤 브레스"}}
H.actions291.PC291_IronGolem_Uppercut={'MC_IronGolem',1,0.45,false}
H.fleet291.MC_IronGolem={old='Unique_PinkCat_CatPunch',{"Unique_MC_IronGolem_Uppercut","Iron Uppercut","강철 올려치기"}}
H.actions291.PC291_Zombie_Charge={'MC_Zombie',1,0.3,false}
H.fleet291.MC_Zombie={old='Unique_PinkCat_CatPunch',{"Unique_MC_Zombie_Charge","Zombie Charge","좀비 돌진"}}
H.actions291.PC291_Skeleton_Archery={'MC_Skeleton',1,0.56,true}
H.fleet291.MC_Skeleton={old='Unique_RobinHood_BowSnipe',{"Unique_MC_Skeleton_Archery","Skeleton Archery","스켈레톤 궁술"}}
H.actions291.PC291_Spider_Pounce={'MC_Spider',1,0.32,false}
H.fleet291.MC_Spider={old='Unique_Garm_Bite',{"Unique_MC_Spider_Pounce","Spider Pounce","거미 급습"}}
H.actions291.PC291_Enderman_Ambush={'MC_Enderman',1,0.38,false}
H.fleet291.MC_Enderman={old='Unique_PinkCat_CatPunch',{"Unique_MC_Enderman_Ambush","Ender Ambush","엔더 기습"}}
H.actions291.PC291_Slime_Bounce={'MC_Slime',1,0.32,false}
H.fleet291.MC_Slime={old='Unique_PinkCat_CatPunch',{"Unique_MC_Slime_Bounce","Slime Bounce","슬라임 점프"}}
H.actions291.PC291_Creeper_Explosion={'MC_Creeper',1,0.23,true}
H.fleet291.MC_Creeper={old='Unique_PinkCat_CatPunch',{"Unique_MC_Creeper_Explosion","Creeper Explosion","크리퍼 폭발"}}
H.actions291.PC291_Chicken_Peck={'MC_Chicken',1,0.31,false}
H.fleet291.MC_Chicken={old='AirCanon',{"Unique_MC_Chicken_Peck","Peck","쪼기"}}
H.actions291.PC291_Cat_Scratch={'MC_Cat',1,0.31,false}
H.fleet291.MC_Cat={old='Unique_Garm_Bite',{"Unique_MC_Cat_Scratch","Scratch","할퀴기"}}
H.actions291.PC291_Camel_Kick={'MC_Camel',1,0.31,false}
H.fleet291.MC_Camel={old='Unique_Garm_Bite',{"Unique_MC_Camel_Kick","Kick","발차기"}}
H.actions291.PC291_Cow_Headbutt={'MC_Cow',1,0.31,false}
H.fleet291.MC_Cow={old='AirCanon',{"Unique_MC_Cow_Headbutt","Headbutt","박치기"}}
H.actions291.PC291_Mooshroom_Headbutt={'MC_Mooshroom',1,0.31,false}
H.fleet291.MC_Mooshroom={old='AirCanon',{"Unique_MC_Mooshroom_Headbutt","Headbutt","박치기"}}
H.actions291.PC291_Sheep_Ram={'MC_Sheep',1,0.31,false}
H.fleet291.MC_Sheep={old='AirCanon',{"Unique_MC_Sheep_Ram","Ram","들이받기"}}
H.actions291.PC291_Fox_Bite={'MC_Fox',1,0.31,false}
H.fleet291.MC_Fox={old='Unique_Garm_Bite',{"Unique_MC_Fox_Bite","Bite","물기"}}
H.actions291.PC291_Horse_Kick={'MC_Horse',1,0.31,false}
H.fleet291.MC_Horse={old='Unique_Garm_Bite',{"Unique_MC_Horse_Kick","Kick","발차기"}}
H.actions291.PC291_Ocelot_Pounce={'MC_Ocelot',1,0.31,false}
H.fleet291.MC_Ocelot={old='Unique_Garm_Bite',{"Unique_MC_Ocelot_Pounce","Pounce","덮치기"}}
H.actions291.PC291_Panda_Swipe={'MC_Panda',1,0.31,false}
H.fleet291.MC_Panda={old='AirCanon',{"Unique_MC_Panda_Swipe","Swipe","앞발 휘두르기"}}
H.actions291.PC291_Parrot_Peck={'MC_Parrot',1,0.31,false}
H.fleet291.MC_Parrot={old='AirCanon',{"Unique_MC_Parrot_Peck","Peck","쪼기"}}
H.actions291.PC291_Pig_Tackle={'MC_Pig',1,0.31,false}
H.fleet291.MC_Pig={old='AirCanon',{"Unique_MC_Pig_Tackle","Tackle","몸통박치기"}}
H.actions291.PC291_Rabbit_Kick={'MC_Rabbit',1,0.31,false}
H.fleet291.MC_Rabbit={old='Unique_Garm_Bite',{"Unique_MC_Rabbit_Kick","Kick","발차기"}}
H.actions291.PC291_Wolf_Bite={'MC_Wolf',1,0.31,false}
H.fleet291.MC_Wolf={old='Unique_Garm_Bite',{"Unique_MC_Wolf_Bite","Bite","물기"}}

H.fleet291.CP_IvoryRattle={old='Unique_PinkCat_CatPunch',{"Unique_CP_IvoryRattle_Pounce","Ivory Pounce","상아 덮치기"}}
H.fleet291.CP_FungalHost={old='Unique_PinkCat_CatPunch',{"Unique_CP_FungalHost_SporePuff","Spore Puff","포자 분출"}}
H.fleet291.CP_Mossback={old='Unique_PinkCat_CatPunch',{"Unique_CP_Mossback_Bash","Mossback Bash","이끼 강타"}}
H.fleet291.CP_PatchworkBrute={old='Unique_PinkCat_CatPunch',{"Unique_CP_PatchworkBrute_GloveSlam","Glove Slam","장갑 강타"}}
H.fleet291.CP_PatchworkBruteAlpha={old='Unique_PinkCat_CatPunch',{"Unique_CP_PatchworkBruteAlpha_GloveSlam","Alpha Slam","우두머리 강타"}}
H.fleet291.CP_RedstoneRevenant={old='Unique_PinkCat_CatPunch',{"Unique_CP_RedstoneRevenant_ChargePunch","Charged Punch","충전 펀치"}}
function H.deck291(s,valid)
 if not s.main291 or not s.owned108 or s.checked291 or not s.host:HasAuthority()then return end
 local d=H.fleet291[s.species]
 if not d then return end
 local ip=s.parameter:GetIndividualParameter()
 if not valid(ip)or ip:GetCharacterID():ToString()~=s.species then return end
 local legacy=H.resolve186(d.old)
 local ids={}
 for i,a in ipairs(d)do
  ids[i]=H.resolve186(a[1])
  if not ids[i] or ids[i]<=0 then return end
 end
 local function deck()
  local out={}
  local arr=ip:GetEquipWaza()
  if type(arr)=='table'then for _,v in ipairs(arr)do out[#out+1]=v end
  else arr:ForEach(function(_,v)out[#out+1]=v:get()end)end
  return out
 end
 local x=deck()
 if #x==0 then return end
 s.checked291=true
 if #x~=1 or x[1]~=legacy then return end
 
 ip:AddEquipWaza(ids[1])
 x=deck()
 if #x~=2 or not ((x[1]==legacy and x[2]==ids[1]) or (x[2]==legacy and x[1]==ids[1])) then return end
 ip:RemoveEquipWaza(legacy)
 x=deck()
 if #x~=1 or x[1]~=ids[1]then return end
 for i=2,#ids do
  ip:AddEquipWaza(ids[i])
  x=deck();if #x~=i or x[i]~=ids[i]then return end
 end
 s.check186=nil
end
function H.slot291(species,id)
 local d=H.fleet291[species]
 if d and id then
  for i,entry in ipairs(d)do if id==H.resolve186(entry[1])then return i,entry end end
 end
end

local function signature275(species,id,want)
 if H.slot291(species,id)then return true end
 return id~=nil and (id==want or (species=='MC_Warden' and (id==H.resolve186('Unique_Gorilla_GroundPunch') or id==H.resolve186(cat186) or id==H.resolve186('Unique_MC_Warden_SonicBoom') or id==H.resolve186('Unique_MC_Warden_Charge'))))
end
function H.default283(id)
 return id~=nil and (id==H.resolve186('Unique_MC_Warden_GroundSlam')or id==H.resolve186(cat186)or id==H.resolve186('Unique_Gorilla_GroundPunch'))
end
function H.label186(species,id,ko)
 local _,entry=H.slot291(species,id);if entry then return entry[ko and 3 or 2]end
 if species=='MC_IronGolem' and id and id==H.resolve186(cat186)then return ko and '강철 올려치기'or'Iron Uppercut'end
 local d=H.signatures[species]
 if id~=nil and id==H.resolve186('Unique_MC_Warden_GroundSlam')and species~='MC_Warden'then return end
 if species=='MC_Warden' and id then
  if id==H.resolve186('Unique_MC_Warden_SonicBoom')then return ko and '음파 공격'or'Sonic Boom'end
  if id==H.resolve186('Unique_MC_Warden_Charge')then return ko and '돌진'or'Charge'end
 end
 if d and signature275(species,id,H.resolve186(d[1]))then return d[ko and 3 or 2]end
end
local function unwrap186(x)
 if type(x)=='number'then return x end
 return x:get()
end

local bossSpecies213={warden='MC_Warden',wither='MC_Wither',enderdragon='MC_EnderDragon'}
function H.equipped186(s)
 local d=H.signatures[s.species]
 if not d then return false end
 local want=H.resolve186(d[1])
 if not want then return nil end
 local found=false;local count=0;local matched=0
 local ip=s.parameter:GetIndividualParameter()
 local required=bossSpecies213[s.kind]
 if required and (s.species~=required or ip:GetCharacterID():ToString()~=required)then return false end
 local values=ip:GetEquipWaza()
 local bits=0
 local function visit(v)
  local id=unwrap186(v)
  count=count+1
  if signature275(s.species,id,want)then
   matched=matched+1;found=true
   local index=H.slot291(s.species,id);if index then bits=bits | (1<<(index-1))elseif H.fleet291[s.species]then bits=bits | 1 end
   if s.species=='MC_Warden'then
    bits=bits | (H.default283(id)and 1 or id==H.resolve186('Unique_MC_Warden_SonicBoom')and 2 or 4)
   end
  end
 end
 if type(values)=='table'then for _,id in ipairs(values)do visit(id)end
 else values:ForEach(function(_,v)visit(v)end)end
 if H.fleet291[s.species]then s.equipped283=bits;return found,found and count==matched end
 if s.species=='MC_Warden'then s.equipped283=(count==1 and bits==1)and 7 or bits end
 return found,found and (count==1 or (s.species=='MC_Warden' and count==matched))
end
function H.refresh186(s,now)
 if bossSpecies213[s.kind] and s.species~=bossSpecies213[s.kind] then
  s.signature186=false;s.solo186=false;s.check186=nil;return
 end
 if not H.signatures[s.species]then return end
 if not s.owned108 then s.signature186=true;s.solo186=false;s.check186=nil;return end
 if s.check186 and now<s.check186 then return end
 s.check186=now+.55
 local ok,enabled,only=pcall(H.equipped186,s)
 s.solo186=ok and only or false
 if ok then s.signature186=enabled else s.signature186=nil end
end
function H.boss186(s)return s.kind=='warden'or s.kind=='enderdragon'or s.kind=='wither'end
function H.riding186(s,e,UE,valid)
 local mount=UE.mount76
 if mount and mount.riding and mount.mountAddress==s.address and valid(mount.mount)then return true end
 return valid(e.controller.Pawn)and e.controller.Pawn:GetAddress()==s.address
end

function H.enemy186(s,e,a,valid)
 if not valid(a)or not valid(s.host)or a:GetAddress()==s.address then return false end
 local cp=a.CharacterParameterComponent
 if not valid(cp)or cp:IsDead()or cp:GetIsCapturedProcessing()then return false end
 local w=a:GetWorld()
 if not valid(w)or w:GetAddress()~=e.world:GetAddress()then return false end
 if not s.owned108 then return true end
 if a:GetAddress()==e.player:GetAddress()then return false end
 local p=cp:GetIndividualParameter()
 if not valid(p)then return false end
 local own=s.parameter:GetIndividualParameter():GetGroupId()
 local other=p:GetGroupId()
 if own and other and (own.A~=0 or own.B~=0 or own.C~=0 or own.D~=0)
  and own.A==other.A and own.B==other.B and own.C==other.C and own.D==other.D then return false end
 local uid=p.SaveParameter.OwnerPlayerUId
 return uid and uid.A==0 and uid.B==0 and uid.C==0 and uid.D==0 or false
end
function H.attack186(Z,s,e,current,now,name,valid)
 if s.species and bossSpecies213[s.kind]~=s.species then return end
 if not H.boss186(s) or not valid(current)or not s.owned108 or s.capturing or s.deadAt or s.recall108 then return end
 if s.signature186~=true or H.riding186(s,e,Z.ue186,valid)then return end
 if s.kind=='warden'then
  if not(s.solo186 or name:find('GroundPunch',1,true)or name:find('Ac_Golem',1,true)or name:find('Gorilla',1,true))then return end
 elseif not(name:find('AirCanon',1,true)or name:find('AirCannon',1,true)or name:find('Ac_Golem',1,true))then return end
 local ok,target=pcall(function()return current:GetActionTarget()end)
 if not ok or not H.enemy186(s,e,target,valid)then return end
 
 if s.kind=='warden'then Z.wardenC:engage(s,target,now)else Z.bossD:engage(s,target,now)end
 local state=s.bossD or s.wardenC
 if state and not state.until186 then state.until186=now+(s.kind=='enderdragon'and 7.45 or 3.5)end
end

function H.cadence186(s,now,valid)
 if not s.owned108 or (s.kind~='zombie'and s.kind~='skeleton')or s.signature186~=true or s.cadence186 and now<s.cadence186 then return end
 s.cadence186=now+2
 local ai=s.host:GetController()
 if not valid(ai)or not valid(ai.SkillSlot)then return end
 local id=H.resolve186(H.signatures[s.species][1])
 local limit=s.kind=='zombie'and 1.25 or 2.15
 ai.SkillSlot.SkillMap:ForEach(function(_,ref)
  local skill=ref:get()
  if valid(skill)and skill.WazaType==id and skill.CoolDownTimeMax>limit then
   if skill.DatabaseCoolTime and skill.DatabaseCoolTime>limit then skill.DatabaseCoolTime=limit end
   skill.CoolDownTimeMax=limit
  end
 end)
end

function H.ordinary197(s)
 local k=s.kind
 return k=='zombie'or k=='skeleton'or k=='spider'or k=='slime'or k=='enderman'
end
function H.cancel197(s)
 s.aim186=nil;s.cast186=nil;s.specialCast186=nil;s.bow186=nil
 s.windup108b=nil;s.attackObject108b=nil;s.attackStart=nil;s.usingBow=false;s.aggressive=false
end
function H.dispatch197(s,object,now)
 local wind=s.windup108b
 if not wind or wind.object~=object or now<wind.observedAt or now-wind.observedAt>.4 then
  s.attackObject108b=nil;s.windup108b=nil
  return true
 end
 return false
end
function H.canHit197(s,e,target,valid)
 if not valid(s.host) or s.deadAt or s.capturing or s.recall108 or not valid(e.world)then return false end
 if not valid(s.parameter)or s.parameter:IsDead()or s.parameter:GetIsCapturedProcessing()then return false end
 local w=s.host:GetWorld()
 if not valid(w)or w:GetAddress()~=e.world:GetAddress()then return false end
 return H.enemy186(s,e,target,valid)
end
function H.interval197(s,d,now)
 if not d or d<=1800 or s.owned108 or s.capturing or s.deadAt or s.recall108 or s.aggressive
  or s.usingBow or s.fuseStart or s.fuse or s.panic or s.teleport107 or s.aim186 or s.split107
  or now<(s.hitUntil or 0) or now<(s.flashUntil or 0) or s.attackStart and now-s.attackStart<=.8
  or s.cast186 and now-s.cast186<=1.65 then return end
 
 if s.definition and s.definition.farm and not s.definition.bossD and s.kind~='irongolem' then
  if s.flee101 or s.rider or s.mounted or s.render and (s.render.dead or s.render.capturing)then return end
  if d>7000 then return 1/10 end
  if d>3500 then return 1/15 end
  return 1/20
 end
 if s.kind~='creeper'and not H.ordinary197(s)then return end
 if d>7000 then return 1/12 elseif d>3500 then return 1/20 else return 1/30 end
end
return H
