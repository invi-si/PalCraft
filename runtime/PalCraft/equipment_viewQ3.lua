-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(view,bindings,displayed,state)
 local bar,main,claims,used={},{},{},{}
 local common=view.slots[0]
 local n=view.sizes[0]
 local grid=state.grid204 or {}
 state.grid204=grid
 local pins=state.pin204 or {};state.pin204=pins
 for i=1,9 do
  local r=grid[i]
  if r then
   local e=common[r.index]
   if i>displayed or not e or not e.id or e.id~=r.id or claims[r.index] then grid[i]=nil
   else claims[r.index]=i;used[e]=true end
  end
 end
 view.claims204=claims
 local function find(id)
  if not id or id=='empty'then return end
  for _,kind in ipairs({0,3,5})do
   for j=0,(view.sizes[kind]or 0)-1 do
    local e=view.slots[kind][j]
    if e.id==id and not used[e]then return e end
   end
  end
 end
 
 for pass=1,2 do for i=1,9 do
  local id=bindings[i];local native=id and tonumber(id:match('^native_(%d)$'))
  if (pass==1 and not native)or(pass==2 and native)then
  local pin=pins[i]
  local e=pin and view.slots[pin.kind] and view.slots[pin.kind][pin.index]
  if native then e=view.slots[3][native-1]
  elseif not e or not e.id or e.id~=id or used[e] then e=find(id)end
  if e and e.id and not used[e]then
   bar[i]=e;used[e]=true
   if not pin or pin.kind~=e.kind or pin.index~=e.index then pins[i]={kind=e.kind,index=e.index}end
  else bar[i]={count=0};pins[i]=nil end
  end
 end end
 
 local order=state.order204
 if not order or state.capacity204~=n then
  order={};state.order204=order;state.capacity204=n
  for i=1,n do order[i]=i-1 end
  if state.readOrder204 then state:readOrder204(n);order=state.order204 end

  local tail={}
  for j in pairs(order)do if j>n then tail[#tail+1]=j end end
  table.sort(tail)
  local at=1
  for _,j in ipairs(tail)do
   while order[at]~=nil do at=at+1 end
   order[at]=order[j];order[j]=nil
  end
 end

 local reserved=0
 for i=0,n-1 do if used[common[i]]then reserved=reserved+1 end end
 local last=n-reserved
 local gap=1
 for i=1,last do
  local e=common[order[i]]
  if not used[e]then main[i]=e end
 end
 for pass=1,2 do
  for j=n,last+1,-1 do
   local e=common[order[j]]
   if not used[e]and ((pass==1)==(not e.id))then
    while main[gap]do gap=gap+1 end
    order[j],order[gap]=order[gap],order[j]
    main[gap]=e;gap=gap+1
   end
  end
 end
 
 for _,kind in ipairs({3,5})do
  for i=0,(view.sizes[kind]or 0)-1 do
   local e=view.slots[kind][i]
   if e.id and not used[e]then main[#main+1]=e end
  end
 end
 view.barQ3,view.mainQ3=bar,main
end
