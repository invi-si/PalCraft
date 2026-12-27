-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(recipes)
 local best,score,hidden={}, {},{}
 local function nativeCount(r)
  local n=0
  for _,options in ipairs(r.cells or r.ingredients or{})do
   if options then local mc=false;for _,id in ipairs(options)do if id:sub(1,3)=='MC_'then mc=true end end;if not mc then n=n+1 end end
  end
  return n
 end
 for _,r in ipairs(recipes)do if r.result:sub(1,3)=='MC_'then local n=nativeCount(r);score[r]=n;best[r.result]=math.min(best[r.result]or math.huge,n)end end
 local book={}
 for _,r in ipairs(recipes)do
  if score[r]and score[r]>best[r.result] and not r.conversion and r.id~='bread'then hidden[#hidden+1]={id=r.id,result=r.result,native_ingredients=score[r]}
  else book[#book+1]=r end
 end
 
 local sorted={}
 for _,r in ipairs(book)do if score[r]then sorted[#sorted+1]=r end end
 table.sort(sorted,function(a,b)return a.result==b.result and a.id<b.id or a.result<b.result end)
 local function plan(r,size,stock,onlyAvailability)
  if (size~=2 and size~=3)or(r.width and(r.width>size or r.height>size))
   or(r.ingredients and #r.ingredients>size*size)then return nil,'grid' end

  local cells=r.cells or r.ingredients

  if onlyAvailability then
   for _,opts in ipairs(cells)do if opts then
    local found=false
    for _,id in ipairs(opts)do if (stock[id]or 0)>0 then found=true;break end end
    if not found then return nil,opts[1]end
   end end
  end
  local assigned,owners={},{}
  local function choose(i,seen)
   for _,id in ipairs(cells[i])do
    if not seen[id]and (stock[id]or 0)>0 then
     seen[id]=true
     local a=owners[id]or{};owners[id]=a
     if #a<stock[id]then a[#a+1]=i;assigned[i]=id;return true end
     for j,other in ipairs(a)do
      if choose(other,seen)then a[j]=i;assigned[i]=id;return true end
     end
    end
   end
   return false
  end
  for i,opts in ipairs(cells)do
   if opts and not choose(i,{})then return nil,opts[1]end
  end
  if onlyAvailability then return true end
  local picks={}
  for i,opts in ipairs(cells)do if opts then
   local idx=r.width and (math.floor((i-1)/r.width)*size+(i-1)%r.width+1)or i
   picks[#picks+1]={index=idx,id=assigned[i]}
  end end
  return picks
 end
 local function rank(size,stock)
  local ready,later,needs={},{},{}
  for _,r in ipairs(sorted)do
   if (r.kind=='crafting_shaped'and r.width<=size and r.height<=size)
    or (r.kind=='crafting_shapeless'and #r.ingredients<=size*size)then
    local picks,missing=plan(r,size,stock,true)
    if picks then ready[#ready+1]=r
    else later[#later+1]=r;needs[r]=missing end
   end
  end
  local n=#ready
  for _,r in ipairs(later)do ready[#ready+1]=r end
  return {rows=ready,needs=needs,available=n}
 end
 return book,hidden,{rank=rank,plan=plan}
end
