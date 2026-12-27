-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,sites)
 local UE=ctx.UE
 local A={}
 local function info(en,ko)
  local kr=UE.language57 and UE.language57.lang=='ko'
  ctx.ui:notify(kr and '섬' or 'Island',kr and ko or en)
 end
 local function point(o,q)return{X=o.X+q[1],Y=o.Y-q[2],Z=o.Z+q[3]}end
 local function at(p,q)return(p.X-q.X)^2+(p.Y-q.Y)^2+(p.Z-q.Z)^2 end
 local function cue(e,event,q)
  local c=ctx.sound or UE.islandTools and UE.islandTools.phase
  if c then pcall(c.play,c,event,q,.5,e)end
 end
 function A:reset()
  self.action=nil;self.prompt=nil;self.code=0;self.clearUntil=0;self.cool=0;self.inside=false;self.hint=nil;self.pull=nil;self.key=nil
  UE.islandClimbUntil=nil
 end
 A:reset()
 function A:lever(e,index,q,now)
  if now<(self.pull or 0)then return end;self.pull=now+.28
  if now<self.clearUntil then info('Tripwires disabled','함정 해제됨');return end
  if now>(self.deadline or 0)then self.code=0 end
  self.deadline=now+14
  local order={1,3,2}
  if order[self.code+1]==index then self.code=self.code+1 else self.code=index==1 and 1 or 0 end
  if self.code==3 then
   self.code=0;self.clearUntil=now+180
   info('Temple safe for 3 minutes','3분 동안 함정 해제');cue(e,'block.iron_trapdoor.open',q)
  else
   cue(e,'ui.button.click',q)
   info('I → III → II    '..self.code..'/3','I → III → II    '..self.code..'/3')
  end
 end
 function A:tick(e,k,i,p,reserved,now)
  if self.key~=k then self.prompt=nil;self.action=nil;self.inside=false;self.code=0;self.key=k end
  local anchors=sites[k].anchors;local o=i.data.origin
  local tools=UE.islandTools;local d=tools and tools.state and tools.state()
  self.action=nil
  if not ctx.gameplayInput(e)then self.prompt=nil;return end
  local best=math.huge;local climb=false;local triggered=false
  local function candidate(kind,id,q,limit)
   local r=at(p,q)
   if r<=limit^2 and r<best then best=r;self.action={kind=kind,id=id,q=q,k=k,epoch=ctx.epoch()}end
  end
  if k=='jungle'then
   for j,a in ipairs(anchors.lever)do candidate('lever',j,point(o,a),170)end
   if d and UE.drops66 then
    for j,a in ipairs(anchors.cocoa_stage2)do
     local id=string.format('pod%02d',j)
     if not d.pods or (d.pods[id]or 0)<=d.clock then candidate('pod',id,point(o,a),215)end
    end
   end
   for _,q in ipairs(anchors.tripwire)do
    if now>=self.clearUntil and math.abs(p.Z-o.Z-q[3]-80)<48 and (p.X-o.X-q[1])^2+(p.Y-o.Y+q[2])^2<60^2 then triggered=true end
   end
  elseif k=='desert'then
   triggered=math.abs(p.Z-o.Z-1696)<45 and (p.X-o.X+3650)^2+(p.Y-o.Y-4750)^2<44^2
  end
  if triggered and not self.inside and now>self.cool and tools and not e.controller:IsRiding()then
   self.cool=now+4
   tools.mechanics:damage(e,.12,'island_trap')
   cue(e,'block.iron_trapdoor.close',p)
   info(k=='desert'and'Pressure plate!'or'Tripwire!  I → III → II',k=='desert'and'압력판!'or'함정!  I → III → II')
  end
  self.inside=triggered
  if tools then
   local x,y,z=math.floor(p.X/100),math.floor(p.Y/100),math.floor(p.Z/100)
   local cells=tools.cells()
   for dx=-1,1 do for dy=-1,1 do for dz=-1,1 do
    local c=cells[tools.key(x+dx,y+dy,z+dz)]
    if c then
     local name=ctx.registry[c.type].name
     local q={X=c.x*100+50,Y=c.y*100+50,Z=c.z*100+50}
     if (name=='ladder'or name=='vine')and at(p,q)<122^2 then climb=true end
     if name=='bookshelf'and k=='mushroom'and UE.sliceX8 and UE.sliceX8.npcs.Iris then candidate('books',1,q,155)end
    end
   end end end
  end
  for _,kind in ipairs({'ladder','vine_tint'})do
   for _,q in ipairs(anchors[kind]or{})do if at(p,point(o,q))<107^2 then climb=true end end
  end
  if climb and not e.controller:IsRiding()and not(UE.creativeMode and UE.creativeMode.fly)then
   self.space=self.space or {KeyName=UE.FindOrAddFName('SpaceBar')}
   local m=e.player.CharacterMovement
   if (m.MovementMode==1 or m.MovementMode==3)and e.controller:IsInputKeyDown(self.space)then
    if m.Velocity.Z<185 then e.player:LaunchCharacter({X=0,Y=0,Z=220},false,true)end
    UE.islandClimbUntil=now+.17
   end
  end
  if reserved or (UE.loot88 and UE.loot88:near(e))or(UE.waystones83 and UE.waystones83:near(e))then self.action=nil end
  local a=self.action;local key=a and a.kind..a.id or climb and'climb'or nil
  if self.prompt~=key then
   self.prompt=key
   if key=='climb'then info('[Space] Climb','[Space] 올라가기')
   elseif a and a.kind=='pod'then info('[F] Harvest cocoa','[F] 코코아 열매 수확')
   elseif a and a.kind=='books'then info('[F] Enchanted books','[F] 마법이 부여된 책')
   elseif a then local n=({'I','II','III'})[a.id];info('[F] Lever '..n,'[F] 레버 '..n)end
  end
 end
 function A:interact(e)
  local a=self.action
  if not a or a.epoch~=ctx.epoch()or not ctx.gameplayInput(e)then return false end
  local p=e.player:K2_GetActorLocation()
  if ctx.island:at(p)~=ctx.island.all[a.k] or at(p,a.q)>(a.kind=='lever'and 170 or 215)^2 then return false end
  if a.kind=='lever'then self:lever(e,a.id,a.q,os.clock())
  elseif a.kind=='books'then
   local npc=UE.sliceX8.npcs.Iris
   if npc and ctx.valid(npc.actor)and at(p,npc.p)<300^2 then UE.alexTrade:showVendorX8(e,'Iris')
   else info('Speak with Iris for enchanted books','아이리스에게서 마법이 부여된 책을 구매하세요')end
  else
   local t=UE.islandTools;local d=t.state()
   if not d then return true end
   d.pods=d.pods or{}
   if (d.pods[a.id]or 0)>d.clock then return true end
   if not ctx.valid(t.items:data('MC_CocoaBeans'))then return true end
   if not t.phase:capacity(e,'MC_CocoaBeans',2)then info('Inventory full','인벤토리가 가득 찼습니다');return true end
   
   d.pods[a.id]=d.clock+600;t.mechanics.resources:dirty()
   if UE.drops66:give(e,'MC_CocoaBeans',2,false)then
    self.action=nil;t.save();cue(e,'block.grass.break',a.q);info('Cocoa Beans ×2','코코아 콩 ×2')
   else d.pods[a.id]=nil end
  end
  return true
 end
 return A
end
