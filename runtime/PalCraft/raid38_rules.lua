-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local R={guardianIds={'PC31_JetDragon','PC31_IceHorse','PC31_KingBahamut_Dragon'}}
R.bands={reach=300,reachOut=340,bowIn=1000,bowOut=750,chargeMin=450}
local tempo={duel={blinkFar=2400,blink=5,bow=2.2,charge=1.4},rage={blinkFar=1300,blink=1.2,bow=1.6,charge=.8}}
local function roll(s)
 s.rng47=((s.rng47 or 1)*16807)%2147483647;return s.rng47/2147483647
end
R.random47=roll
function R.new(now,settings)
 settings=settings or{}
 return{phase='guardians',phaseAt=now,action='hover',actionAt=now,roster={},rageAt=settings.rageHealth or.4,descentSeconds=settings.descentSeconds or 2.4,ascentSeconds=settings.ascentSeconds or 2.4,darkSeconds=settings.darkSeconds or 3,step=0,shot=0,slash=0,cycle=0,cd={},rng47=(math.floor(settings.seed or now*10000)%2147483646)+1,nextPearl47=now+3.5}
end
function R.observe(s,ids)
 for id,alive in pairs(ids)do s.roster[id]=alive end
end
function R.guardians(s)
 local count,ready=0,true
 for _,id in ipairs(R.guardianIds)do if s.roster[id]==nil then ready=false elseif s.roster[id]then count=count+1 end end
 return count,ready
end
local function inReach(v,reach)return(v.distance or math.huge)<=reach and math.abs(v.dz or 0)<=200 and v.los~=false end
local function bowRange(v)return(v.distance or 0)>=650 or math.abs(v.dz or 0)>200 end
local function scheduled48(s,now,canBlink)

 local rage=s.phase=='rage';local start=s.phaseAt or now
 s.nextGlitch48=s.nextGlitch48 or start+(rage and 5 or 10)
 s.nextTnt48=s.nextTnt48 or start+(rage and 9 or 14)
 local due={}
 if canBlink and now>=((s.cd or{}).blink or 0)then
  if now>=(s.nextPearl47 or 0)then due[#due+1]={s.nextPearl47 or 0,'blink','periodic'}end
  if now>=s.nextGlitch48 then due[#due+1]={s.nextGlitch48,'glitch','unstable'}end
 end
 if now>=s.nextTnt48 then due[#due+1]={s.nextTnt48,'tnt','tnt'}end
 table.sort(due,function(a,b)return a[1]<b[1]end)
 if due[1]then return due[1][2],due[1][3]end
end
R.scheduled48=scheduled48
function R.choose(s,v,now)
 local c=tempo[s.phase]or tempo.duel;local k=R.bands;local d=v.distance or math.huge
 local melee=inReach(v,s.band=='melee'and k.reachOut or k.reach)
 local far=d>=(s.band=='bow'and k.bowOut or k.bowIn)
 s.band=melee and'melee'or far and'bow'or'mid'
 local function ready(key)return now>=((s.cd or{})[key]or 0)end
 local canBlink=s.phase=='rage'or not v.targetAir
 local forced=s.phase=='rage'and(s.lastBlink==nil or now-s.lastBlink>=3)
 if not s.chain47 then
  if v.cameraAvailable and s.phase=='rage' and not s.glanced and not v.summoning
   and now-s.phaseAt>=4 and v.los and d<=900 and math.abs(v.dz or 0)<=350
   and (not s.sequence or now-s.actionAt>=s.duration and s.step==#s.sequence) then
   return 'camera_glance'
  end
  if v.reverseSphere and s.phase=='rage' and not v.summoning and v.los
   and d>=220 and d<=1500 and now>=(s.nextSphere or s.phaseAt+12)
   and (not s.sequence or now-s.actionAt>=s.duration and s.step==#s.sequence) then
   return 'reverse_sphere'
  end
  if s.anomaly86 and not v.summoning then
   if not s.intro87 then return 'error87' end
   local nextIllusion=(s.illusionStep or 0)+1
   local threshold=({.76,.48,.22})[nextIllusion]
   if threshold and s.hpRatio47 and s.hpRatio47<=s.rageAt*.5*threshold
    and now>=(s.illusionReady or s.intro87+8) then return 'illusion' end
   if now>=(s.nextPattern87 or 0) then
    local index=(s.pattern87 or 0)%3+1
    local pattern=({'rush87','rift87','copy87'})[index]
    if pattern=='copy87' and not v.copyKind then index=1;pattern='rush87' end
    s.chosen87=index
    return pattern
   end
  end
  if s.anomaly86 and ready('greatsword') and not v.summoning and not v.greatswordUnavailable and v.los==true
   and d*d+(v.dz or 0)^2<=1650^2 then return 'greatsword' end
  local name,reason=scheduled48(s,now,canBlink)
  if name then s.selectedReason48=reason;return name end
 end
 if canBlink and(v.stuck or d>c.blinkFar or forced)and ready('blink')then s.selectedReason48='pursuit';return'blink'end
 if v.threat and v.guardReady~=false and ready('guard')then return'guard'end
 if melee then return'combo'end
 if bowRange(v)and(far or v.noGround or math.abs(v.dz or 0)>200 or(s.phase=='duel'and v.targetAir))and v.los~=false and ready('bow')then return'bow'end
 if d>=k.chargeMin and(s.phase=='rage'or not v.noGround and not v.targetAir)and ready('charge')then return'charge'end
 return'pursue'
end
local function enter(s,row,now,out)
 local changed=s.action~=row[1]
 s.action=row[1];s.duration=row[2];s.actionAt=now;s.shot=0;s.slash=0
 if changed or s.action~='approach'then out[#out+1]={kind='enter',action=s.action}end
 if s.action=='blink_mark'then s.chainIndex47=(s.chainIndex47 or 0)+1 end
 if s.action=='blink'then out[#out+1]={kind='blink',cycle=s.cycle};s.lastBlink=now end
end
local function begin(s,name,now,out)
 local rage=s.phase=='rage';local c=tempo[s.phase]or tempo.duel
 s.cd=s.cd or{};s.cycle=s.cycle+1;s.sequenceName=name;s.step=1
 if name=='camera_glance' then s.glanced=true;s.sequence={{'camera_glance',1.40}}
 elseif name=='reverse_sphere' then s.nextSphere=now+18;s.sequence={{'reverse_sphere',5.8}}
 elseif name=='combo'then s.sequence={{'combo',rage and.96 or 1.35},{'recover',rage and.08 or.12}}
 elseif name=='bow'then s.cd.bow=now+c.bow;s.sequence={{'draw',rage and.48 or.9},{'volley',rage and.36 or.42},{'recover',.12}}
 elseif name=='charge'then s.cd.charge=now+c.charge;s.sequence={{'windup',rage and.18 or.35},{'charge',rage and.45 or.85}}
 elseif name=='blink'or name=='glitch'then
  s.cd.blink=now+(rage and 1 or 3);s.sequence={};s.chain47=true;s.chainOpened47=false
  s.blinkMode48=name=='glitch'and'unstable'or(s.selectedReason48 or'pursuit');s.selectedReason48=nil
  local unstable=name=='glitch'
  if unstable then
   s.nextGlitch48=now+(rage and(5+roll(s)*2)or(10+roll(s)*3))
   s.glitchOrigin48=nil;s.glitchVisited48={};s.glitchStart48=math.floor(roll(s)*4)
  elseif s.blinkMode48=='periodic'then
   s.nextPearl47=now+(rage and(1+roll(s)*.5)or(3+roll(s)*1.5))
  end
  local burst=not unstable and now>=(s.burstAt47 or 0)and roll(s)<(rage and.30 or((s.hpRatio47 or 1)<=.7 and.15 or 0))
  local count=unstable and 5 or burst and(rage and(roll(s)<.6 and 2 or 3)or 2)or 1
  if burst then s.burstAt47=now+(rage and 5 or 10)end
  for i=1,count do
   s.sequence[#s.sequence+1]={'blink_mark',unstable and.16 or rage and(i<count and.24 or.28)or.36}
   s.sequence[#s.sequence+1]={'blink',unstable and.04 or.08}
   if i<count then s.sequence[#s.sequence+1]={'pearl_settle',unstable and.05 or.14}end
  end
  s.chainCount47=count;s.chainIndex47=0
 elseif name=='error87' then
  s.intro87=now;s.nextPattern87=now+3;s.screenKind='display'
  s.sequence={{'error87',3.25}}
 elseif name=='illusion' then
  s.illusionStep=(s.illusionStep or 0)+1
  s.screenKind=({'blue','unity','death'})[s.illusionStep]
  s.illusionReady=now+9
  if s.screenKind=='blue' then
   s.sequence={{'error87',2.60},{'rift_open',.44},{'rift_tip',.62},{'rift_cut',.38},{'special_rest',.55}}
  elseif s.screenKind=='unity' then
   s.sequence={{'error87',3.5},{'rush_mark',.85},{'rush_in',.54},{'rush_real',.38},{'special_rest',.55}}
  else
   s.sequence={{'error87',2.80},{'special_rest',.9}}
  end
 elseif name=='rift87' or name=='rush87' or name=='copy87' then
  s.pattern87=s.chosen87;s.nextPattern87=now+6+roll(s)*2
  if name=='rift87' then s.sequence={{'rift_open',.44},{'rift_tip',.62},{'rift_cut',.38},{'special_rest',.45}}
  elseif name=='rush87' then s.sequence={{'rush_mark',.85},{'rush_in',.54},{'rush_real',.38},{'special_rest',.48}}
  else
   local kind=s.copyKind87
   local use=kind=='bow' and 'copy_aim' or kind=='shield' and 'copy_guard' or 'copy_dash'
   local hit=kind=='bow' and 'copy_loose' or kind=='shield' and 'copy_bash' or 'copy_cut'
   s.sequence={{'copy_take',.94},{use,kind=='shield' and 1.35 or .62},{hit,.40},{'special_rest',.42}}
  end
 elseif name=='greatsword'then
  s.slashPlane86=roll(s)<.5 and 'horizontal' or 'vertical'
  s.cd.greatsword=now+10+roll(s)*3
  s.sequence={{'great_windup',1.12},{'great_sweep',.78},{'great_recover',.72}}
 elseif name=='tnt'then
  s.selectedReason48=nil;s.nextTnt48=now+(rage and(15+roll(s)*3)or(22+roll(s)*4))
  s.sequence={{'tnt_rise',.7},{'tnt_hold',.45},{'tnt_drop',.65},{'tnt_fuse',.9},{'tnt_recover',.6}}
 elseif name=='guard'then s.cd.guard=now+1.8;s.sequence={{'guard',.9},{'recover',.1}}
 else s.sequence={{'approach',.2}}end
 enter(s,s.sequence[1],now,out)
end
function R.blinkSpec47(s,velocity,bowReady)
 local speed=math.sqrt((velocity.X or 0)^2+(velocity.Y or 0)^2+(velocity.Z or 0)^2)
 local random=roll(s)<(s.blinkMode48=='periodic'and.60 or.25);local family,angles
 if random then family='random';angles={180,120,-120,60,-60,0,150,-150}
 elseif speed>400 then family='intercept';angles={45,-45,0,90,-90,155,-155,180}
 elseif roll(s)<.5 then family='rear';angles={180,155,-155,100,-100,80,-80,0}
 else family='flank';angles={100,-100,80,-80,180,155,-155,0}end
 if random then
  local shift=math.floor(roll(s)*#angles);local ordered={}
  for i=1,#angles do local a=angles[(i+shift-1)%#angles+1]
   if not s.lastAngle47 or math.abs((a-s.lastAngle47+180)%360-180)>45 then ordered[#ordered+1]=a end
  end
  if#ordered>0 then angles=ordered end
 end
 local far=random and bowReady and roll(s)<.5
 return{family=family,angles=angles,radius=far and(900+roll(s)*200)or(480+roll(s)*120),intent=far and'bow'or'sword'}
end
function R.cancelBlink47(s,now,v)
 s.chain47=nil;s.openUntil47=nil;s.blinkMode48=nil;s.glitchOrigin48=nil;s.glitchCenter48=nil;s.cd.blink=now+(s.phase=='rage'and 1 or 3)
 s.nextPearl47=s.cd.blink
 local out={};begin(s,inReach(v,R.bands.reachOut)and'combo'or bowRange(v)and v.los~=false and'bow'or'pursue',now,out)
 return out
end
function R.cancelTnt48(s,now,v)
 s.nextTnt48=now+8;local out={};begin(s,inReach(v,R.bands.reachOut)and'combo'or'pursue',now,out);return out
end
function R.recoverTnt48(s,now)
 s.nextTnt48=now+8;s.sequence={{'tnt_recover',.6}};s.step=1;local out={};enter(s,s.sequence[1],now,out);return out
end
local function phase(s,name,now,out)
 s.phase=name;s.phaseAt=now;s.step=0;s.sequence=nil;s.cd={};s.band=nil;s.shot=0;s.slash=0;s.actionAt=now
 s.chain47=nil;s.openUntil47=nil;s.blinkMode48=nil;s.glitchOrigin48=nil;s.glitchCenter48=nil;s.nextGlitch48=nil;s.nextTnt48=nil
 if name=='rage'then s.lastBlink=nil;s.nextPearl47=now end
 if name=='duel'then s.nextPearl47=now+3.5 end
 s.action=(name=='descent'or name=='ascent'or name=='return')and'descend'or(name=='guardians'or name=='dark')and'hover'or'idle'
 out[#out+1]={kind='phase',phase=name};out[#out+1]={kind='enter',action=s.action}
end
function R.step(s,now,v)
 v=v or{};local out={};R.observe(s,v.roster or{});s.hpRatio47=v.hpRatio or 1
 s.copyKind87=v.copyKind
 local alive,ready=R.guardians(s)
 if s.phase=='guardians'and ready and alive==0 then phase(s,'descent',now,out)
 elseif s.phase=='descent'and now-s.phaseAt>=s.descentSeconds then phase(s,'duel',now,out)
 
 elseif s.phase=='duel'and v.atFloor and not(s.action or''):find('^tnt_')then phase(s,'ascent',now,out)
 elseif s.phase=='ascent'and now-s.phaseAt>=s.ascentSeconds then phase(s,'dark',now,out)
 elseif s.phase=='dark'and now-s.phaseAt>=s.darkSeconds then phase(s,'return',now,out)
 elseif s.phase=='return'and now-s.phaseAt>=(s.landedDuringPause and .20 or s.descentSeconds) then phase(s,'rage',now,out)end
 if R.airPhase[s.phase]then return out end

 if s.phase=='rage' and now>s.phaseAt and v.hpRatio and v.hpRatio>0
  and v.hpRatio<=s.rageAt*.5 and not s.anomaly86 then
  s.anomaly86=true;out[#out+1]={kind='anomaly'}
 end
 if s.action=='blink'and v.blinkFailed then return R.cancelBlink47(s,now,v)end
 if s.openUntil47 and now<s.openUntil47 then return out end
 if s.openUntil47 then s.openUntil47=nil;s.step=0;s.sequence=nil end
 local d=v.distance or math.huge;local age=now-s.actionAt

 local cancel=s.action=='combo'and(d>420 or math.abs(v.dz or 0)>220 or v.los==false)
  or(s.action=='draw'or s.action=='volley')and(not bowRange(v)or v.los==false)
 local interruptible=not s.chain47 and(s.action=='approach'or s.action=='draw'or s.action=='windup'or s.action=='recover'or s.action=='charge'and v.stuck)
 local guard=v.threat and v.guardReady~=false and now>=((s.cd or{}).guard or 0)
 local blink=v.stuck and now>=((s.cd or{}).blink or 0)and(s.phase=='rage'or not v.targetAir)
 local scheduled=not s.chain47 and scheduled48(s,now,s.phase=='rage'or not v.targetAir)
 if cancel or interruptible and(guard or blink or scheduled)then
  local name=R.choose(s,v,now)
  if cancel and s.chain47 then name=bowRange(v)and v.los~=false and'bow'or'pursue'end
  begin(s,name,now,out)
 elseif s.step==0 then begin(s,R.choose(s,v,now),now,out)
 elseif age>=(s.duration or 0)then
  local row=s.sequence and s.sequence[s.step+1]
  if row then s.step=s.step+1;enter(s,row,now,out)
  else
   if s.chain47 and s.action~='blink'and s.action~='charge'and s.action~='windup'then
    s.chain47=nil;s.blinkMode48=nil;s.glitchOrigin48=nil;s.glitchCenter48=nil;s.openUntil47=now+(s.phase=='rage'and.30 or.45)
    s.step=0;s.sequence=nil;enter(s,{'recover',s.openUntil47-now},now,out)
   else
    local name=R.choose(s,v,now)
    if s.chain47 and s.action=='blink'then
     name=inReach(v,R.bands.reachOut)and'combo'or s.blinkIntent47=='bow'and bowRange(v)and v.los~=false and'bow'or'charge'
     begin(s,name,now,out)
     if name=='charge'then s.sequence[1][2]=.12;s.duration=.12 end
    elseif s.chain47 and s.action=='charge'then
     name=inReach(v,R.bands.reachOut)and'combo'or bowRange(v)and v.los~=false and'bow'or'pursue';begin(s,name,now,out)
    else begin(s,name,now,out)end
   end
  end
 end
 age=now-s.actionAt
 if s.action=='combo'then
  local gap=s.phase=='rage'and.32 or.45
  for hit=s.slash+1,3 do
   local contact=(hit-1+(hit==3 and.45 or.25))*gap
   if age<contact then break end
   s.slash=hit;if inReach(v,340)then out[#out+1]={kind='slash',index=hit}end
  end
 elseif s.action=='volley'then
  local gap=s.phase=='rage'and.1 or.14;local shot=math.min(3,math.floor(age/gap)+1)
  if shot>s.shot then s.shot=shot;if v.los~=false and bowRange(v)then out[#out+1]={kind='arrow',index=shot}end end
 end
 return out
end
R.airPhase={guardians=true,descent=true,ascent=true,dark=true,['return']=true}
function R.invulnerable(s)return R.airPhase[s.phase]==true end
function R.behavior(s,now,speed)
 local b={speed=speed or 0,held=not R.airPhase[s.phase],shield=s.action=='guard',hover=s.phase=='guardians'or s.phase=='dark',descending=s.phase=='descent'or s.phase=='ascent'or s.phase=='return'}
 if s.action=='combo'then local gap=s.phase=='rage'and.32 or.45;b.swing=math.max(.001,math.min(.999,((now-s.actionAt)%gap)/gap))
 elseif s.action=='draw'or s.action=='volley'then b.use='bow'
 elseif s.action=='windup'or s.action=='blink_mark'then b.windup=true end
 return b
end
function R.blinkOffset(cycle)
 local angles={120,-120,180,60,-60,0};local angle=math.rad(angles[(cycle-1)%#angles+1]);return math.cos(angle)*850,math.sin(angle)*850
end
return R
