-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(valid,log)
 local D={state='pending',attempts=0,applied=0}
 local function reject(err)
  D.state='blocked'
  D.reason=tostring(err):gsub('[\r\n].*',''):sub(1,220)
  log('MC118_DAMAGE_BLOCKED '..D.reason)
  return false
 end
 local args
 local function resolve()
  local fn=StaticFindObject('/Script/Pal.PalDamageReactionComponent:SlipDamage')
  assert(valid(fn),'SlipDamage metadata unavailable')
  local fields={}
  fn:ForEachProperty(function(p)
   local full=p:GetFullName()
   local kind,name=full:match('^(%w+).*[.:](%w[%w_]*)$')
   assert(name,'Unknown property '..full)
   if name~='ReturnValue' then fields[#fields+1]={kind=kind,name=name} end
  end)
  local names={}
  for i,p in ipairs(fields) do names[i]=p.kind..'/'..p.name end
  D.signature=table.concat(names,',')
  log('MC118_DAMAGE_API '..D.signature)
  assert(#fields==4 or #fields==5,'Unexpected argument count '..#fields)
  local found={}
  args={n=#fields}
  for i,p in ipairs(fields) do
   local k=p.kind
   local name=p.name:lower():gsub('_',''):gsub('^b','')
   local role
   if name=='damage' and (k=='IntProperty' or k=='Int64Property') then
    role='damage';D.amountIndex=i
   elseif (name=='shieldignore' or name=='ignoreshield') and k=='BoolProperty' then
    role='ignore';args[i]=true
   elseif name=='deadtype' and (k=='EnumProperty' or k=='ByteProperty') then
    role='dead';args[i]=1
   elseif name=='clearshield' and k=='BoolProperty' then
    role='clear';args[i]=false
   else
    role='extra'
    if k=='BoolProperty' then args[i]=false
    elseif k=='IntProperty' or k=='FloatProperty' or k=='ByteProperty' or k=='EnumProperty' then args[i]=0
    elseif k=='ObjectProperty' then args[i]=nil;if name=='causer'then D.causerIndex=i end
    elseif k=='NameProperty' then args[i]=FName('None')
    else error('Unsupported argument '..k..'/'..p.name) end
   end
   assert(not found[role],'Ambiguous argument '..p.name)
   found[role]=true
  end
  assert(found.damage and found.ignore and found.dead and found.clear,'Unknown SlipDamage layout')
  D.state='ready'
 end
 function D.inspect()
  if D.state=='pending' then
   local ok,err=pcall(resolve)
   if not ok then reject(err) end
  end
  return D.state=='ready'
 end
 local function apply(component,amount,causer)
  args[D.amountIndex]=amount
  if D.causerIndex and valid(causer)then
   
   local call={table.unpack(args,1,args.n)}
   call[D.causerIndex]=causer
   component:SlipDamage(table.unpack(call,1,args.n))
  else component:SlipDamage(table.unpack(args,1,args.n))end
 end
 function D.apply(component,amount,causer)
  if not valid(component) or not D.inspect() then return false end
  D.attempts=D.attempts+1
  local ok,err=pcall(apply,component,amount,causer)
  if not ok then return reject(err) end
  D.applied=D.applied+1
  return true
 end
 function D.status()
  return {state=D.state,reason=D.reason,signature=D.signature,attempts=D.attempts,completed=D.applied,
   hitFault=D.hitFault,hitErrors=D.hitErrors}
 end
 
 function D.hit(controls,...)
  local ok,result=pcall(controls.hit,controls,...)
  if ok then return result end
  local reason=tostring(result):gsub('[\r\n].*',''):sub(1,220)
  if D.hitFault~=reason then log('MC118_HIT_REJECT '..reason) end
  D.hitFault=reason;D.hitErrors=(D.hitErrors or 0)+1
  return true
 end
 return D
end
