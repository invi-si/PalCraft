-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local P={}
local function finite(x)return type(x)=='number'and x==x and x>-math.huge and x<math.huge end
local function valid(p)return type(p)=='table'and finite(p.X)and finite(p.Y)and finite(p.Z)end
local function copy(p)return{X=p.X,Y=p.Y,Z=p.Z}end
local function distance(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)end
local function clear(probe,a,b)return probe.sweep(a,b)>=.999 end

function P.groundPlan(from,goal,probe,o)
 o=o or{};local half=o.halfHeight or 90;local step=o.stepUp or 45;local drop=o.maxDrop or 120
 if not valid(from)or not valid(goal)then return nil,'invalid'end
 local floor=probe.floor(goal);if not finite(floor)then return nil,'no_floor'end
 local landing={X=goal.X,Y=goal.Y,Z=floor+half+4};local rise=landing.Z-from.Z
 if rise>step+.001 then return nil,'step_too_high'end
 if rise< -drop then return nil,'ledge'end
 if not probe.inBounds(landing)then return nil,'bounds'end
 if not probe.capsuleClear(landing)then return nil,'occupied'end
 if clear(probe,from,landing)then return{landing},'direct'end
 local up={X=from.X,Y=from.Y,Z=from.Z+step};local across={X=landing.X,Y=landing.Y,Z=up.Z}
 if not probe.inBounds(up)or not probe.inBounds(across)then return nil,'bounds'end
 if not clear(probe,from,up)or not clear(probe,up,across)or not clear(probe,across,landing)then return nil,'blocked'end
 return{up,across,landing},'step'
end
function P.execute(plan,from,move)
 local actual=copy(from)
 for _,point in ipairs(plan or{})do
  actual=move(point)
  if not valid(actual)then return from,'invalid'end
  if distance(actual,point)>2 then return actual,'engine_blocked'end
 end
 return actual,'moved'
end
function P.newReceipt()return{rows={},requested=0,actual=0,stuck=false}end
function P.receipt(s,now,requested,actual)
 requested=finite(requested)and math.max(0,requested)or 0
 actual=finite(actual)and math.min(requested,math.max(0,actual))or 0
 if requested>0 then s.rows[#s.rows+1]={at=now,requested=requested,actual=actual}end
 local req,act=0,0;local keep={}
 for _,row in ipairs(s.rows)do if now-row.at<=.5 then keep[#keep+1]=row;req=req+row.requested;act=act+row.actual end end
 s.rows=keep;s.requested=req;s.actual=act;s.stuck=req>=150 and act<req*.35
 return s
end
return P
