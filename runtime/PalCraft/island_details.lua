-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,sites,asset,ownedActor,tf)
 local UE,V=ctx.UE,ctx.valid
 local function v(x,y,z)return{X=x,Y=y,Z=z}end
 local function rot(p,y,r)return{Pitch=p,Yaw=y,Roll=r}end
 local function loc(c,p)_G.MC_OUT_K('K2_SetRelativeLocation',c,p,false,{},true)end
 local function turn(c,p)_G.MC_OUT_K('K2_SetRelativeRotation',c,p,false,{},true)end
 local function block(id,x,y,z,w,d,h,angle)
  return{id=id,pos=v(x,y,z),scale=v(w/100,d/100,h/100),angle=angle or rot(0,0,0)}
 end
 local book={block('purple_wool',0,0,-3,4,38,6)}
 for _,s in ipairs({-1,1})do
  book[#book+1]=block('purple_wool',s*14,0,0,28,36,2,rot(14*s,0,0))
  book[#book+1]=block('white_wool',s*14,0,2,25,33,3,rot(14*s,0,0))
 end
 book[6]=block('white_wool',0,0,5,24,31,.6)
 for i=1,6 do book[6+i]=block(i%3==0 and'sea_lantern'or'gold_block',0,0,0,1.4,1.4,i%2==0 and 5 or 2.8)end
 local wing={block('black_wool',0,0,0,2,11,2),block('yellow_wool',-4,0,0,8,12,1),block('yellow_wool',4,0,0,8,12,1)}
 local fern={block('green_wool',0,0,12,2,2,24)}
 for j=1,4 do fern[j+1]=block(j%2==0 and'lime_wool'or'green_wool',0,0,0,25,6,2)end
 local P={};local models={plains=wing,mushroom=book,jungle=fern}
 function P:reset()self.all={};self.active=nil;self.at=0 end
 P:reset()
 function P:tick(e,k,p,now)
  if self.active and self.active.key~=k then
   if V(self.active.a)then self.active.a:SetActorHiddenInGame(true)end
   self.active=nil
  end
  if not models[k]then return end
  local root=sites[k].library or sites[k].farm or sites[k].grove
  local q=v(root[1]*100+50,root[2]*100+50,root[3]*100)
  if k=='mushroom'then
   local tools=UE.islandTools
   if tools then
    local x,y,z=root[1],root[2]-2,root[3]+1
    local cells=tools.cells()
    local pedestal=cells[tools.key(x,y,z)]
    if not pedestal or pedestal.type~=ctx.types.sea_lantern or cells[tools.key(x,y,z+1)]then
     if self.active then self.active.a:SetActorHiddenInGame(true);self.active=nil end
     return
    end
   end
   q.Y=q.Y-200;q.Z=q.Z+220
  end
  if k=='plains'then q.Z=q.Z+258 end
  if k=='jungle'then q.Y=q.Y+100 end
  if (q.X-p.X)^2+(q.Y-p.Y)^2+(q.Z-p.Z)^2>2550^2 then
   if self.active then self.active.a:SetActorHiddenInGame(true);self.active=nil end
   return
  end
  local t=self.all[k]
  if not t or not V(t.a)then
   local a,fresh=ownedActor(e,'Detail_'..k,q)
   t={key=k,q=q,a=a,parts={},reclaim={}};self.all[k]=t
   if not fresh then
    a:SetActorHiddenInGame(true)
    for _,ref in ipairs(a:K2_GetComponentsByClass(UE.Object('/Script/Engine.StaticMeshComponent')))do
     local c=ref:get()
     if V(c)then t.reclaim[#t.reclaim+1]=c end
    end
   end
  end
  if #t.parts<#models[k]then
   local n=#t.parts+1;local m=models[k][n]
   local def=ctx.registry[ctx.types[m.id]]
   local c=t.reclaim[n]or t.a:AddComponentByClass(UE.Object('/Script/Engine.StaticMeshComponent'),false,tf(),false)
   assert(V(c));c:SetMobility(2);c:SetGenerateOverlapEvents(false);c:SetCollisionEnabled(0)
   local mesh=asset(def.mesh);c:SetStaticMesh(mesh);c:SetMaterial(0,mesh:GetMaterial(0));c:SetCastShadow(false)
   c:SetRelativeScale3D(m.scale);loc(c,m.pos);turn(c,m.angle);t.parts[n]=c
   if n<#models[k]then return end
  end
  if self.active~=t then t.a:SetActorHiddenInGame(false);self.active=t end
 end
 function P:frame(now)
  local t=self.active;if not t or now<self.at or not ctx.ready()then return end
  self.at=now+.049
  if not V(t.a)then self.active=nil;return end
  local x=t.q;local p=t.parts
  if t.key=='mushroom'then
   _G.MC_OUT_K('K2_SetActorLocation',t.a,v(x.X,x.Y,x.Z+4*math.sin(now*2)),false,{},true)
   t.a:K2_SetActorRotation(rot(0,12*math.sin(now),-17),true)
   local flip=math.min(1,now%3.5/.92);local a=.29+2.56*flip*flip*(3-2*flip)
   loc(p[6],v(math.cos(a)*12,0,2+math.sin(a)*12));turn(p[6],rot(math.deg(a),0,0))
   for i=1,6 do
    local s=(now*.37+i/6)%1;local b=i*2.4+now*1.3;local r=58-37*s
    loc(p[i+6],v(math.cos(b)*r,math.sin(b)*r,49-43*s))
   end
  elseif t.key=='plains'then
   local a=.75*math.sin(now*24)+.8
   _G.MC_OUT_K('K2_SetActorLocation',t.a,v(x.X+134*math.sin(now*.84),x.Y+82*math.sin(now*1.68),x.Z+21*math.sin(now*4.8)),false,{},true)
   t.a:K2_SetActorRotation(rot(0,math.deg(math.atan(138*math.cos(now*1.68),112*math.cos(now*.84)))-90,0),true)
   for j=2,3 do local s=j==2 and -1 or 1;loc(p[j],v(s*4*math.cos(a),0,4*math.sin(a)));turn(p[j],rot(s*math.deg(a),0,0))end
  else
   for j=1,4 do
    local a=j*math.pi*.5;local b=.46+.26*math.sin(now*2.1+j)
    loc(p[j+1],v(math.cos(a)*12*math.cos(b),math.sin(a)*12*math.cos(b),15+j*2+12*math.sin(b)))
    turn(p[j+1],rot(math.deg(b),j*90,0))
   end
  end
 end
 return P
end
