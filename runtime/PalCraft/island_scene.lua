-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,sites,asset,actor,tf)
 local UE,V=ctx.UE,ctx.valid
 local H=dofile(ctx.base..'/hostile_scope.lua')
 local E={}
 local function xyz(x,y,z)return{X=x,Y=y,Z=z}end
 local function cell(a,x,y,z)return xyz((a[1]+x)*100+50,(a[2]+y)*100+50,(a[3]+z)*100)end
 local function r2(a,b)return(a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2 end
 local function offset(a,x,y,z)return xyz(a.X+x,a.Y+y,a.Z+z)end
 local function hide(self)
  for _,l in ipairs(self.lamps or{})do if l.on and V(l.c)then l.c:SetVisibility(false,false);l.on=false end end
  self.turn=nil
 end
 function E:reset()
  self.lamps={};self.sounds={};self.turn=nil;self.rotor=nil;self.key=nil;self.at=0
  self.soundAt=0;self.effectsAt=0;self.detailAt=0;self.dayAt=0;self.disabled={};self.step=nil
  self.night=false;self.lastK=nil;self.breeze=0;self.strike=0;self.stepAt=0
 end
 E:reset()
 function E:once(id,fn,...)
  self:guard(id,self,fn,...)
 end
 function E:guard(id,target,fn,...)
  if self.disabled[id]then return end
  local ok,msg=pcall(fn,target,...)
  if not ok then self.disabled[id]=true;ctx.log('ISLAND_SCENE '..id..' suspended '..tostring(msg))end
  if ok then return msg end
 end
 function E:sound(e,id,q,gain)
  local obj=self.sounds[id]
  if not V(obj)then
   local n='S_PC_'..id;obj=asset('/Game/PCIslandLife/'..n..'.'..n);self.sounds[id]=obj
  end
  local c=ctx.sound or UE.islandTools and UE.islandTools.phase
  UE.Object('/Script/Engine.Default__GameplayStatics'):PlaySoundAtLocation(e.player,obj,q,{Pitch=0,Yaw=0,Roll=0},gain*(c and c.islandVolume or 1),1,0,nil,nil,nil,nil)
 end
 function E:mill(e,origin,p,now)
  local hub=offset(origin,-2550,2050,1850);local r=r2(p,hub)
  if r>13500^2 then self.turn=nil;return end
  if not V(self.rotor)then
   local mesh=asset('/Game/MinecraftIslandX6/plains/R2/SM_PCSails.SM_PCSails')
   local a,fresh=actor(e,'Sails',hub);local cls=UE.Object('/Script/Engine.StaticMeshComponent')
   local c=not fresh and a:GetComponentByClass(cls)or nil
   if not V(c)then c=a:AddComponentByClass(cls,false,tf(),false)end
   c:SetMobility(2);c:SetGenerateOverlapEvents(false);c:SetCollisionEnabled(0);c:SetStaticMesh(mesh)
   assert(V(c.StaticMesh));a:SetActorHiddenInGame(false);self.rotor=a
  end
  self.turn=r<2500^2 and .033 or r<6000^2 and .08 or r<12000^2 and .21 or nil
  if r<2100^2 and now>=(self.millAt or 0)then
   self.millAt=now+5.4;self:once('mill_audio',self.sound,e,'Mill',hub,.38*(1-math.sqrt(r)/2200))
  end
 end
 function E:frame()
  if not self.turn or os.clock()<(self.nextRotor or 0)then return end
  if not ctx.ready()or not V(self.rotor)then self.turn=nil;return end
  local now=os.clock();self.nextRotor=now+self.turn
  self.rotor:K2_SetActorRotation({Pitch=(now*16+6*math.sin(now*.54))%360,Yaw=0,Roll=0},true)
 end
 function E:light(e,j,a)
  local l=self.lamps[j]
  if not(l and V(l.c))then
   local host,fresh=actor(e,'VillageLight'..j,a.q);local cls=UE.Object('/Script/Engine.PointLightComponent')
   local c=not fresh and host:GetComponentByClass(cls)or nil
   if not V(c)then c=host:AddComponentByClass(cls,false,tf(),false)end
   c:SetMobility(2);c:SetCastShadows(false);c:SetUseInverseSquaredFalloff(false);c:SetLightFalloffExponent(2)
   c:SetAttenuationRadius(620);host:SetActorHiddenInGame(false)
   l={host=host,c=c};self.lamps[j]=l
  end
  if not l.q or r2(a.q,l.q)>1 or l.hue~=a.hue then
   _G.MC_OUT_K('K2_SetActorLocation',l.host,a.q,false,{},true)
   l.c:SetLightColor(a.hue=='violet'and{R=.62,G=.34,B=1,A=1}or{R=1,G=.57,B=.24,A=1},false)
   l.q=a.q;l.hue=a.hue
  end
  if not l.on then l.c:SetVisibility(true,false);l.on=true end
  l.c:SetIntensity(a.power)
 end
 function E:lights(e,k,o,p,now)
  local candidates={};local sitesK=sites[k]
  local function add(q,hue)
   local r=r2(p,q)
   if r<2400^2 then candidates[#candidates+1]={q=q,hue=hue,r=r,power=(2.2+.16*math.sin(now*7+q.X))*(1-r/2400^2)}end
  end
  if self.night then
   for _,id in ipairs({'torch','lantern'})do for _,q in ipairs(sitesK.anchors[id]or{})do
    add(offset(o,q[1],-q[2],q[3]+16),k=='mushroom'and'violet'or'gold')
   end end
   if sitesK.library then add(cell(sitesK.library,0,-1,2.25),'violet')end
   if sitesK.bazaar then add(cell(sitesK.bazaar,0,-1,2.25),'gold')end
   if k=='plains'then add(offset(o,-2550,2230,1420),'gold');add(offset(o,3340,-4400,913),'gold')end
  end
  table.sort(candidates,function(a,b)return a.r<b.r end)
  for j=1,4 do local a,l=candidates[j],self.lamps[j]
   if a then self:light(e,j,a);if not l then break end
   elseif l and l.on then l.c:SetVisibility(false,false);l.on=false end
  end
 end
 local voices={plains='Meadow',jungle='Canopy',mushroom='Veil',desert='Dunes'}
 function E:atmosphere(e,k,o,p,now)
  local fx=UE.effects66;local loc=sites[k];local gust=k=='desert'and now%83<11
  local function spark(q,name,size,x,y,z,age)
   if fx and ctx.types[name]then fx:emit(e,'island_air',q,ctx.types[name],{duration=age,size=size,drift=xyz(x,y,z)})end
  end
  local tools=UE.islandTools
  local function fixture(a,dx,dy,kind)
   if not tools or not a then return end
   local c=tools.cells()[tools.key(a[1]+dx,a[2]+dy,a[3])]
   if c and ctx.registry[c.type].kind==kind then return c end
  end
  local fire=cell(loc.lodge,2,1,.56)
  local river=k=='jungle'and offset(o,550,5000,1280)or nil
  local burning=fixture(loc.lodge,2,1,'campfire')
  local nearFire=burning and r2(fire,p)<900^2
  if now>=self.soundAt then
   self.soundAt=now+11.7+1.5*math.sin(now)
   local id=self.night and now%31>14 and'Night'or voices[k]
   self:once('music_'..id,self.sound,e,id,p,.27)
  end
  if now>=self.detailAt then
   self.detailAt=now+1
   local id,q
   if nearFire then id,q='Embers',fire
   elseif river and r2(p,river)<2600^2 then id,q='Water',river
   elseif k=='mushroom'and r2(p,cell(loc.library,0,0,1))<900^2 then id,q='Chime',cell(loc.library,0,0,2)
   elseif k=='desert'and r2(p,offset(o,-3650,4750,2800))<1400^2 then id,q='Stone',offset(o,-3650,4750,1950)end
   if id then self:once('detail_'..id,self.sound,e,id,q,.25);self.detailAt=now+(id=='Chime'and 12 or 8)end
  end
  if now>=self.stepAt then
   self.stepAt=now+.36
   if self.step and r2(p,self.step)>112^2 and r2(p,self.step)<390^2 and e.player.CharacterMovement.MovementMode==1 and not e.controller:IsRiding()then
    local c=ctx.sound or tools and tools.phase
    if c then pcall(c.play,c,k=='desert'and'block.sand.hit'or'block.grass.hit',p,.105,e)end
   end
   self.step=xyz(p.X,p.Y,p.Z)
  end
  if not fx or now<self.effectsAt then return end
  self.effectsAt=now+(gust and .32 or .71);self.breeze=self.breeze+1
  local j=self.breeze;local x,y=math.cos(j*2.4),math.sin(j*2.4)
  local oven=fixture(loc.forge,-1,0,'furnace')
  if self.night and now>self.strike and j%27==0 then
   self.strike=now+25;spark(offset(p,-1200,1150,2100),'sea_lantern',.19,1760,-430,-650,1.45)
  elseif nearFire and j%2==0 then spark(fire,'light_gray_wool',.057,15,8,102,1.95)
  elseif oven and oven.variant>=4 and r2(p,cell(loc.forge,2,0,2))<2400^2 then
   spark(cell(loc.forge,2,0,3.1),'gray_wool',.11,17,4,85,1.9)
  elseif k=='mushroom'then
   spark(offset(p,x*490,y*485,-62+48*x),self.night and'pearlescent_froglight'or'purple_wool',.031,14*x,16*y,48,1.95)
  elseif k=='desert'then
   spark(offset(p,-515,530*y,gust and 105*x or -62),'sand',gust and .067 or .034,gust and 685 or 375,18,12,1.65)
  elseif river and r2(p,river)<2100^2 then
   spark(offset(river,x*250,y*175,-190),'white_wool',.15,35*x,40*y,99,1.9)
  elseif j%3==0 and k=='plains'then
   spark(offset(p,x*300,y*300,4),'yellow_wool',.047,62*x,47*y,12,1.2)
  else spark(offset(p,x*465,y*465,168),'green_wool',.056,48*x,25,-125,1.84)end
 end
 function E:tick(e,k,i,p,now)
  if self.key~=k then
   hide(self);self.key=k;self.at=0;self.dayAt=0;self.step=nil
  end
  if not k then return end
  if now>=self.dayAt then
   self.dayAt=now+1
   local h,a,b=H.clock(UE,V,e.player);self.night=H.night(h,a,b)==true
  end
  if now<self.at then return end
  self.at=now+.24
  local o=i.data.origin
  if k=='plains'then self:once('windmill',self.mill,e,o,p,now)end
  self:once('lighting',self.lights,e,k,o,p,now)
  self:once('air',self.atmosphere,e,k,o,p,now)
 end
 return E
end
