-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local D={}
D.defaults={radius=45,margin=35,lookahead=260,step=60,angles={0,20,-20,40,-40,60,-60,80,-80,100,-100,125,-125},clearToUnstick=2,eps=1e-6}
function D.opt(o)local r={};for k,v in pairs(D.defaults)do r[k]=v end;for k,v in pairs(o or{})do r[k]=v end;return r end
local function finite(x)return type(x)=='number'and x==x and x>-math.huge and x<math.huge end
local function ok2(p)return type(p)=='table'and finite(p.X)and finite(p.Y)end
local function dist(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2)end

local function toLocal(p,r)
 local c,s=math.cos(math.rad(-(r.Yaw or 0))),math.sin(math.rad(-(r.Yaw or 0)));local x,y=p.X-r.X,p.Y-r.Y
 return x*c-y*s,x*s+y*c
end
local function toWorld(x,y,r,z)
 local c,s=math.cos(math.rad(r.Yaw or 0)),math.sin(math.rad(r.Yaw or 0))
 return{X=r.X+x*c-y*s,Y=r.Y+x*s+y*c,Z=z}
end
function D.inside(p,r,inflate)
 local x,y=toLocal(p,r);return math.abs(x)<r.HX+inflate and math.abs(y)<r.HY+inflate
end

function D.segmentHits(a,b,r,inflate)
 local ax,ay=toLocal(a,r);local bx,by=toLocal(b,r);local dx,dy=bx-ax,by-ay
 local hx,hy=r.HX+inflate,r.HY+inflate;local t0,t1=0,1
 for _,pq in ipairs({{-dx,ax+hx},{dx,hx-ax},{-dy,ay+hy},{dy,hy-ay}})do
  local p,q=pq[1],pq[2]
  if math.abs(p)<1e-12 then if q<=0 then return false end
  else local t=q/p;if p<0 then if t>t1 then return false elseif t>t0 then t0=t end else if t<t0 then return false elseif t<t1 then t1=t end end end
 end
 return t1-t0>1e-9
end
local function clear(a,b,rects,inflate)for _,r in ipairs(rects)do if D.segmentHits(a,b,r,inflate)then return false end end;return true end

function D.plan(start,goal,rects,o)
 o=D.opt(o);if not(ok2(start)and ok2(goal))then return nil end
 local inflate=o.radius+o.margin;local z=start.Z
 for _,r in ipairs(rects)do if D.inside(goal,r,o.radius)then return nil,'goal inside obstacle'end end
 if clear(start,goal,rects,inflate-o.eps)then return{{X=goal.X,Y=goal.Y,Z=z}}end
 local nodes={start};local corner=inflate+1     
 for _,r in ipairs(rects)do for _,sx in ipairs({-1,1})do for _,sy in ipairs({-1,1})do
  local p=toWorld(sx*(r.HX+corner),sy*(r.HY+corner),r,z);local blocked=false
  for _,o2 in ipairs(rects)do if D.inside(p,o2,inflate)then blocked=true end end
  if not blocked then nodes[#nodes+1]=p end
 end end end
 nodes[#nodes+1]={X=goal.X,Y=goal.Y,Z=z};local n=#nodes
 local best,prev,done={},{},{};for i=1,n do best[i]=math.huge end;best[1]=0
 for _=1,n do local u,ud=nil,math.huge
  for i=1,n do if not done[i]and best[i]<ud then u,ud=i,best[i]end end
  if not u then break end;done[u]=true;if u==n then break end
  for v=1,n do if not done[v]and clear(nodes[u],nodes[v],rects,inflate-o.eps)then
   local d=ud+dist(nodes[u],nodes[v]);if d<best[v]then best[v]=d;prev[v]=u end
  end end
 end
 if best[n]==math.huge then return nil,'no route'end
 local path={};local k=n;while k and k~=1 do table.insert(path,1,nodes[k]);k=prev[k]end
 return path,best[n]
end

function D.newSteer()return{side=0,clearCount=0}end
function D.steer(st,pos,goal,probe,mode,o)
 o=D.opt(o);if not(ok2(pos)and ok2(goal))then return pos,'invalid'end
 if not finite(o.step)or o.step<0 then return pos,'invalid'end
 local d=dist(pos,goal);if d<=o.eps then return pos,'arrived'end
 local base=math.atan(goal.Y-pos.Y,goal.X-pos.X);local look=math.min(o.lookahead,d)
 local function probeAngle(deg)
  local a=base+math.rad(deg);local tip={X=pos.X+math.cos(a)*look,Y=pos.Y+math.sin(a)*look,Z=pos.Z}
  local f=probe.sweep(pos,tip);return finite(f)and f>=1-o.eps,a
 end
 local direct,da=probeAngle(0)
 if direct then st.clearCount=st.clearCount+1;if st.clearCount>=o.clearToUnstick then st.side=0 end
 else st.clearCount=0 end
 local chosen
 if direct and st.side==0 then chosen=da
 elseif mode=='charge'then return pos,'cover'
 else
  local order={}
  for _,deg in ipairs(o.angles)do if deg~=0 then order[#order+1]=deg end end
  if st.side~=0 then table.sort(order,function(x,y)                     
   local sx,sy=(x*st.side>0)and 0 or 1,(y*st.side>0)and 0 or 1;if sx~=sy then return sx<sy end;return math.abs(x)<math.abs(y)end)end
  for _,deg in ipairs(order)do local okA,a=probeAngle(deg);if okA then chosen=a;if st.side==0 then st.side=deg>0 and 1 or -1 end;break end end
  if not chosen and direct then chosen=da end
 end
 if not chosen then return pos,'stuck'end
 local s=math.min(o.step,d);local nxt={X=pos.X+math.cos(chosen)*s,Y=pos.Y+math.sin(chosen)*s,Z=pos.Z}
 local f=probe.sweep(pos,nxt);f=finite(f)and math.max(0,math.min(1,f))or 0
 local moved={X=pos.X+(nxt.X-pos.X)*f,Y=pos.Y+(nxt.Y-pos.Y)*f,Z=pos.Z}
 return moved,f<1-o.eps and'blocked'or'moving'
end
return D
