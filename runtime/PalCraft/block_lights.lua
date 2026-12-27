-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local cap=24
local function closer(a,b)
 if a.distance==b.distance then return a.key<b.key end
 return a.distance<b.distance
end
return function(cells,registry,entities,p)
 local list,count={},0
 for key,c in pairs(cells)do
  local d=registry[c.type];local e=d.kind=='furnace'and entities[key]
  local level=e and(e.burn or 0)>0 and 13 or d.light or 0
  if level>0 then
   local x,y,z=c.x*100+50,c.y*100+50,c.z*100+(d.kind=='torch'and 70 or 50)
   local distance=(x-p.X)^2+(y-p.Y)^2+(z-p.Z)^2
   if distance<(level*100+2500)^2 then
    count=count+1
    local far=list[1]
    if count<=cap or distance<far.distance or (distance==far.distance and key<far.key)then
     local row=count<=cap and {point={}} or far
     row.key,row.cell,row.level,row.distance,row.name=key,c,level,distance,d.name
     row.point.X,row.point.Y,row.point.Z=x,y,z
     local i
     if count<=cap then
      i=count
      while i>1 do
       local parent=math.floor(i/2)
       if not closer(list[parent],row)then break end
       list[i]=list[parent];i=parent
      end
     else
      i=1
      while i*2<=cap do
       local child=i*2
       if child<cap and closer(list[child],list[child+1])then child=child+1 end
       if not closer(row,list[child])then break end
       list[i]=list[child];i=child
      end
     end
     list[i]=row
    end
   end
  end
 end
 table.sort(list,closer)
 return list,count
end
