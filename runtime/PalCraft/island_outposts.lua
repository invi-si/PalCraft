-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local L={}
local veins={
 plains={'iron','coal','iron','coal','iron','redstone','coal','gold','iron'},
 desert={'gold','iron','redstone','gold','coal','iron','gold','redstone','diamond'},
 jungle={'coal','iron','diamond','redstone','coal','iron','gold','diamond','lapis'},
 mushroom={'lapis','coal','lapis','iron','redstone','lapis','iron','lapis','coal','gold','redstone','lapis'}}
function L.ore(k,index,p,raw)
 local v=veins[k]and veins[k][index]
 if not v or raw.id:sub(1,3)=='x8_' then return p.block end
 
 if v=='diamond' and p~=raw.cells[1] then return 'stone' end
 if (v=='gold' or v=='lapis' or v=='redstone') and (p==raw.cells[3] or p==raw.cells[4])then return 'stone' end
 return v..'_ore'
end
function L.build(ctx,R)
 local sites=dofile(ctx.base..'/island_sites.lua')
 local groups,seen={},{}
 local function group(k,id,a)
  local g={key=k,id=k..'_'..id,root=a,parts={}}
  groups[#groups+1]=g
  local function put(x,y,z,name,variant,state,link)
   local c={x=a[1]+x,y=a[2]+y,z=a[3]+z,type=assert(ctx.types[name],name),variant=variant or 0,debug=false,state=state}
   local key=ctx.key(c.x,c.y,c.z);assert(not seen[key],key);seen[key]=true
   if link then c.support=ctx.key(c.x,c.y,c.z-1)end
   g.parts[#g.parts+1]={cell=c,key=key}
  end
  if id=='shelter'then
   for _,x in ipairs({-1,1})do for z=0,2 do put(x,-1,z,'oak_log')end end
   for x=-1,1 do for y=-1,1 do put(x,y,3,x==0 and 'white_wool'or'green_wool')end end
  elseif id=='forge'then
   put(-2,0,0,'stone_bricks');put(-2,0,1,'torch',0,nil,true)
   put(-1,0,0,'furnace');put(0,0,0,'crafting_table');put(1,0,0,'chest')
   put(2,0,0,'stone_bricks');put(2,0,1,'stone_bricks');put(2,0,2,'stone_bricks')
  elseif id=='lodge'then
   put(-2,-1,0,'bed',0,{half=0,facing=0});put(-1,-1,0,'bed',4,{half=1,facing=0})
   put(0,-1,0,'chest');put(1,-1,0,'crafting_table');put(2,-1,0,'furnace')
   put(2,1,0,'campfire',0,{lit=true})
  elseif id=='garden'or id=='farm'then
   for x=-2,2 do
    put(x,0,0,'water')
    for _,y in ipairs({-1,1})do
     put(x,y,0,'farmland',1,{moist=7,dry=0})
     local crop=x==0 and'potato_crop'or y==1 and'wheat_crop'or'carrot_crop'
     local age=ctx.registry[ctx.types[crop]].stages-1-(x+y)%3
     put(x,y,1,crop,age,{age=age})
    end
   end
  elseif id=='bazaar'or id=='library'then
   local book=id=='library'
   for x=-2,2 do
    put(x,-2,0,book and'bookshelf'or'cut_sandstone')
    if book and x~=0 then put(x,-2,1,'bookshelf')end
    put(x,-2,3,book and 'purple_wool'or x%2==0 and'orange_wool'or'white_wool')
    put(x,0,3,book and'spruce_planks'or x%2==0 and'white_wool'or'orange_wool')
    put(x,-1,3,book and'spruce_planks'or'white_wool')
   end
   for _,x in ipairs({-2,2})do
    for z=0,2 do put(x,0,z,book and'spruce_log'or'acacia_log') end
    if not book then put(x,-2,1,'acacia_log')end
    put(x,-2,2,book and'spruce_log'or'acacia_log')
   end
   put(0,-2,1,book and'sea_lantern'or'lantern')
   put(-1,0,0,book and'bookshelf'or'crafting_table');put(1,0,0,'chest')
  elseif id=='lookout'then
   local function variant(name,fields)
    for i,s in ipairs(ctx.registry[ctx.types[name]].states)do
     local ok=true;for n,v in pairs(fields)do if s[n]~=v then ok=false end end
     if ok then return i-1 end
    end
    error('Missing orientation '..name)
   end
   for z=0,3 do
    put(-1,-1,z,'jungle_log');put(1,-1,z,'jungle_log')
    put(-1,0,z,'ladder',variant('ladder',{facing='south'}))
    put(1,0,z,'vine')
   end
   for x=-1,1 do for y=-1,1 do
    if x==-1 and y==0 then put(x,y,4,'jungle_trapdoor',variant('jungle_trapdoor',{facing='north',open='false',half='top'}))
    elseif x~=1 or y~=0 then put(x,y,4,'jungle_planks')end
   end end
   put(0,-1,5,'torch',0,nil,true)
  end
 end
 local number=80
 local function renewable(k,id,a)
  number=number+1
  local node={id='island_tree_'..number,kind=id,delay=id=='copse'and 720 or 540,
    root={x=a[1],y=a[2],z=a[3]},islandKey=k,cells={}}
  local function piece(x,y,z,n)
   local c={x=a[1]+x,y=a[2]+y,z=a[3]+z,type=assert(ctx.types[n],n)}
   local key=ctx.key(c.x,c.y,c.z);assert(not seen[key],key);seen[key]=true
   node.cells[#node.cells+1]=c
  end
  if id=='copse'then
   local wood=k=='jungle'and'jungle'or'oak'
   for z=0,3 do piece(0,0,z,wood..'_log')end
   for z=3,4 do for x=-1,1 do for y=-1,1 do
    if z==3 and (x~=0 or y~=0) or z==4 and math.abs(x)+math.abs(y)<=1 then piece(x,y,z,wood..'_leaves')end
   end end end
  elseif id=='grove'or id=='cactus'then
   for x=-1,1,2 do
    piece(x,0,0,id=='grove'and'dirt'or'sand')
    for z=1,(x<0 and 2 or 3)do piece(x,0,z,id=='grove'and'bamboo'or'cactus')end
   end
  else
   for x=-1,1 do for y=-1,1 do
    local n=id=='sandbank'and'sand'or y==-1 and'stone'or x==0 and'dirt'or k=='desert'and'sandstone'or'grass_block'
    piece(x,y,0,n)
   end end
   if id=='quarry'then piece(0,-1,1,'stone');piece(-1,-1,1,'stone')end
  end
  assert(not R.byId[node.id]);R.plans[#R.plans+1]=node;R.byId[node.id]=node
 end
 for _,k in ipairs({'plains','desert','jungle','mushroom'})do
  local loc=sites[k]
  if k=='plains'then group(k,'shelter',{-3406,3042,-15})end
  for _,name in ipairs({'forge','lodge','farm','garden','bazaar','library','lookout'})do if loc[name]then group(k,name,loc[name])end end
  for _,name in ipairs({'copse','quarry','grove','cactus','sandbank'})do if loc[name]then renewable(k,name,loc[name])end end
 end
 for _,n in ipairs(R.plans)do if n.kind=='ore'then for _,c in ipairs(n.cells)do assert(not seen[ctx.key(c.x,c.y,c.z)])end end end
 return groups
end
function L.seed(ctx,R,d,e)
 if not R.sites then return end
 local p=e.player:K2_GetActorLocation();local island=ctx.island:at(p)
 if not island or not island.admitted or not island.footingReady or island.epoch~=ctx.epoch()then return end
 d.village=d.village or{}
 local best,dist=nil,7500^2
 for _,g in ipairs(R.sites)do
  if ctx.island.all[g.key]==island and (d.village[g.id]or 0)<#g.parts and (g.retry or 0)<=d.clock then
   local a=g.root;local r=(a[1]*100+50-p.X)^2+(a[2]*100+50-p.Y)^2+(a[3]*100-p.Z)^2
   if r<dist then best,dist=g,r end
  end
 end
 if not best then return end
 local n=(d.village[best.id]or 0)+1
 local first=best.parts[n].cell
 local last=ctx.registry[first.type].kind=='bed'and first.state.half==0 and n+1 or n
 if ctx.UE.restoreReady109 and not ctx.UE.restoreReady109({X=first.x*100+50,Y=first.y*100+50,Z=first.z*100+50},300)then return end
 
 for j=n,last do
  local item=best.parts[j];local c=item.cell
  if ctx.cells()[item.key] or c.support and not ctx.cells()[c.support]then
   d.village[best.id]=last;R:dirty();return true
  end
  if ctx.intersects(c,e)or not ctx.emptyNative(c,e)then best.retry=d.clock+4;return end
 end
 for j=n,last do
  local item=best.parts[j];local c={}
  for k,v in pairs(item.cell)do
   if type(v)=='table'then c[k]={};for a,b in pairs(v)do c[k][a]=b end else c[k]=v end
  end
  assert(ctx.mutate(item.key,c,e),'Village cell rejected')
 end
 d.village[best.id]=last;R:dirty();return true
end
return L
