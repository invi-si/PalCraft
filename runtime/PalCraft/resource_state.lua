-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local islandNodes215={
 ["guard207_FungalHost_0"]=true,
 ["guard207_FungalHost_1"]=true,
 ["guard207_FungalHost_2"]=true,
 ["guard207_FungalHost_3"]=true,
 ["guard207_IvoryRattle_0"]=true,
 ["guard207_IvoryRattle_1"]=true,
 ["guard207_IvoryRattle_2"]=true,
 ["guard207_IvoryRattle_3"]=true,
 ["guard207_IvoryRattle_4"]=true,
 ["guard207_IvoryRattle_5"]=true,
 ["guard207_Mossback_0"]=true,
 ["guard207_Mossback_1"]=true,
 ["guard207_Mossback_2"]=true,
 ["guard207_Mossback_3"]=true,
 ["guard207_RedstoneRevenant_0"]=true,
 ["guard207_RedstoneRevenant_1"]=true,
 ["guard207_RedstoneRevenant_2"]=true,
 ["guard207_RedstoneRevenant_3"]=true,
 ["guard207_RedstoneRevenant_4"]=true,
 ["guard207_RedstoneRevenant_5"]=true,
 ["x8_plains_ledge_69_11"]=true,
 ["x8_plains_ledge_72_20"]=true,
 ["x8_plains_ledge_75_11"]=true,
 ["x8_plains_ledge_77_20"]=true,
 ["x8_plains_ledge_81_11"]=true,
 ["x8_plains_ledge_83_20"]=true,
 ["x8_plains_ledge_87_11"]=true,
 ["x8_plains_ledge_91_11"]=true,
 ["x8_plains_ledge_94_20"]=true,
 ["x8_plains_ledge_98_11"]=true,
}
local S={}
function S.empty()return{version=1,clock=0,nodes={}}end
function S.validate(d)
 if d==nil then return S.empty()end
 if type(d)~='table'or d.version~=1 or type(d.clock)~='number'or d.clock~=d.clock or d.clock<0 or d.clock>1e12 or type(d.nodes)~='table'then return nil end
 
 if d.pods~=nil then
  if type(d.pods)~='table'then return nil end
  for id,due in pairs(d.pods)do
   if type(id)~='string'or not id:match('^pod%d%d$')or type(due)~='number'or due~=due or due<0 or due>1e13 then return nil end
  end
 end
 if d.village~=nil then
  if type(d.village)~='table'then return nil end
  local n=0
  for id,i in pairs(d.village)do
   n=n+1
   if n>32 or type(id)~='string'or #id>40 or not id:match('^%a+_%a+$')or type(i)~='number'or i%1~=0 or i<0 or i>128 then return nil end
  end
 end
 local n=0
 for id,r in pairs(d.nodes)do
  local ore=type(id)=='string'and id:match('^island_ore_(%d%d%d)$');ore=ore and tonumber(ore)
  local plains=id=='x8_plains_coal'or id=='x8_plains_copper'or id=='x8_plains_iron'
  n=n+1;if n>97 or type(id)~='string'or not(id:match('^island_tree_%d%d$')or id:match('^island_ore_%d%d$')or(ore and ore>=101 and ore<=139)or plains or islandNodes215[id])then return nil end
  if type(r)~='table'or not({new=true,growing=true,active=true,waiting=true})[r.phase]or type(r.cycle)~='number'or r.cycle%1~=0 or r.cycle<0 or r.cycle>1e8 then return nil end
  if r.due~=nil and(type(r.due)~='number'or r.due~=r.due or r.due<0 or r.due>1e12)then return nil end
  if r.phase=='waiting'and r.due==nil then return nil end
 end
 return d
end
return S
