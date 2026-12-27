-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,B,asset,raid)
 local H={};local V=ctx.valid
 function H:forget()self.nodes=nil;self.token=nil;self.tick=nil;self.canvas=nil;self.release=nil;self.windHand=nil;self.gripEdge=nil;self.started=nil;self.artNode=nil;self.artName=nil;self.cue=nil;self.film=nil;self.palms=nil end
 function H:clear()
  for _,n in pairs(self.nodes or {})do if V(n)then n:SetVisibility(1)end end
  self:forget()
 end

 function H:bind(s,e,ns,U,unit,enabled,now)
  if not enabled or not s then
   if s then s.popupCanvas=nil;s.portraitUntil=nil end
   if self.nodes then self:clear()end
   return
  end
  local c=s.popupCanvas or {}
  c.ns,c.U,c.unit,c.identity,c.epoch,c.untilAt=ns,U,unit,e.identity,ctx.epoch(),now+.55
  s.popupCanvas=c
 end
 function H:frame(s,e,now)
  if s.timeline.action~='error87' and not s.copy87 and not s.gazeUntil and not self.nodes then return end
  local c=s.popupCanvas
  if not c or c.identity~=e.identity or c.epoch~=ctx.epoch() or now>c.untilAt
    or not ctx.phaseA.visible or not ctx.gameplayInput(e) then
   s.portraitUntil=nil
   if self.nodes then self:clear()end
   return
  end
  self:draw(e,s,c.ns,c.U,c.unit,now)
 end
 local function projector(cam,W)
  local eye=cam:GetCameraLocation();local r=cam:GetCameraRotation()
  local yaw,pitch,roll=math.rad(r.Yaw),math.rad(r.Pitch),math.rad(r.Roll or 0)
  local cy,sy,cp,sp,cr,sr=math.cos(yaw),math.sin(yaw),math.cos(pitch),math.sin(pitch),math.cos(roll),math.sin(roll)
  local focal=W/(2*math.tan(math.rad(cam:GetFOVAngle())/2))
  return function(v)
   local x,y,z=v.X-eye.X,v.Y-eye.Y,v.Z-eye.Z
   local forward=x*cy+y*sy;local depth=forward*cp+z*sp
   if depth<=10 then return nil end
   local right,down=y*cy-x*sy,forward*sp-z*cp
   return (right*cr+down*sr)*focal/depth,(down*cr-right*sr)*focal/depth
  end
 end
 
 function H:afterimage(s,e,ns,U,unit,nodes,now)
  local x,y,W,h
  if s.gazeUntil and now<s.gazeUntil and V(s.mesh) then
   local _,_,dpi,size=U:metrics(e)
   W=size.X/(dpi*unit);h=size.Y/(dpi*unit)
   x,y=projector(e.controller.PlayerCameraManager,W)(s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName('head')))
   if x and math.abs(x)<W*.46 and math.abs(y)<h*.44 then s.gazeUntil=nil end
  else s.gazeUntil=nil end
  if not s.gazeUntil then
   for i=1,2 do local n=nodes['Raid96Eye'..i];if V(n)then n:SetVisibility(1)end end
   return
  end
  x,y=x or 0,y or h*.22
  local scale=math.max(1,math.abs(x)/(W*.27),math.abs(y)/(h*.22))
  local w=math.max(4,h*.032)
  for i=1,2 do
   local key='Raid96Eye'..i;local n=nodes[key]
   if not V(n) then n=U:makeNode(ns,key,'Image');nodes[key]=n;U:fill(n,'E9F5FF',1);n.Slot:SetZOrder(90)end
   U:position(n,x/scale+(i-1.5)*w*1.9-w/2,y/scale-w*.25,w,w*.50,unit)
   n:SetRenderOpacity(math.min(1,(s.gazeUntil-now)/.24));n:SetVisibility(3)
  end
 end
 function H:draw(e,s,ns,U,unit,now)
  local action=s and s.timeline.action
  local dialog=action=='error87';local copy=s and s.copy87
  if s and s.gazeUntil and now>=s.gazeUntil then s.gazeUntil=nil end
  if not dialog and not copy and not (s and s.gazeUntil) then if self.nodes then self:clear()end;return end
  local token=dialog and (s.timeline.screenKind or 'display') or copy or 'gaze'
  if token~=self.token or self.canvas~=ns or dialog and self.started~=s.timeline.actionAt then self:clear();self.token=token;self.canvas=ns;self.nodes={};self.started=s.timeline.actionAt end
  local rate=30
  local tick=math.floor(now*rate)
  if tick==self.tick then return end;self.tick=tick
  if token=='gaze' then self:afterimage(s,e,ns,U,unit,self.nodes,now);return end
  local function node(name,kind)
   local k='Raid87'..name;local n=self.nodes[k]
   if not V(n)then n=U:makeNode(ns,k,kind);self.nodes[k]=n;n.Slot:SetZOrder(kind=='TextBlock' and 99 or 98)end
   n:SetVisibility(3);return n
  end
  local _,_,dpi,size=U:metrics(e);local W=size.X/(dpi*unit);local h=size.Y/(dpi*unit)
  local ko=U.language57 and U.language57.lang=='ko'
  local function rect(name,x,y,w,height,col,alpha)
   local n=node(name,'Image');U:fill(n,col,alpha or 1);U:position(n,x,y,w,height,unit);return n
  end
  local function label(name,x,y,w,text,scale,center)
   scale=scale or 1
   local n=node(name,'TextBlock');U:textStyle(n,unit*scale,false);U:putText(n,text)
   n:SetJustification(center and 1 or 0);U:position(n,x,y,w,13*scale,unit)
   return n
  end
  local function art(key,name,x,y,w,height)
   local n=node(key,'Image')
   local id='T_'..name..(ko and '_KO' or '_EN')
   if self.artName~=id or self.artNode~=n then
    n:SetBrushFromTexture(asset('/Game/PalCraftPopup89/'..id..'.'..id),false)
    self.artName=id;self.artNode=n
   end
   U:position(n,x,y,w,height,unit);return n
  end
  local age=now-s.timeline.actionAt
  local function clamp(v)return math.max(0,math.min(1,v))end
  local progress=clamp(age/(s.timeline.duration or 3.8))
  local function beat(a,b)local t=clamp((progress-a)/(b-a));return t*t*(3-2*t)end
  local function film(key,t,x,y,w,height,layer)
   local n=node(key,'Image');self.film=self.film or {}
   raid:film(self.film,n,key,t);n.Slot:SetZOrder(layer);U:position(n,x,y,w,height,unit)
  end
  local function palm(side,x,y,width)
   local key='Grip'..side;local n=node(key,'Image');self.palms=self.palms or {}
   if self.palms[side]~=n then raid:palm(n,side);self.palms[side]=n;n.Slot:SetZOrder(102)end
   U:position(n,x-width/2,y-width*.45,width,width*.90,unit)
  end
  local function hidePalms()
   for _,n in pairs(self.palms or {})do n:SetVisibility(1)end
  end
  local function cue(id,name)
   if self.cue==id then return end
   self.cue=id
   if ctx.sound then ctx.sound:play(name,e.player:K2_GetActorLocation(),.72,e)end
  end
  if token=='blue' then
   if age<.53 then
    rect('Crash',-W/2,-h/2,W,h,'0078D7')
    local width=math.min(W*.68,h*1.13);local height=width*575/1080
    local x,y=-W*.33,-height*.53
    art('StopSheet','Stop',x,y,width,height).Slot:SetZOrder(99)
    label('Count',x,y+height*.59,width,(age<.18 and '0' or '99')..(ko and '% 완료' or '% complete'))
   else
    if not self.film then for _,n in pairs(self.nodes)do n:SetVisibility(1)end end
    local motion=age-.53
    local hold=math.max(0,math.min(.50,motion-1.54*18/31))
    local t=clamp((motion-hold)/1.54)
    local width=math.max(W,h*16/9);local height=width*9/16
    film('Tear',t,-width/2,-height/2,width,height,100)
    if t>=9/31 and t<17/31 then cue('tear','block.glass.break')end
    if t<23.5/31 then s.portraitActionAt=s.timeline.actionAt;s.portraitUntil=math.min(now+.12,s.timeline.actionAt+.53+.50+1.54*23.5/31)
    else s.portraitUntil=nil end
   end
   return
  elseif token=='death' then
   local frame=age*30
   local peel=beat(66/84,81/84)
   rect('DeathTint',-W/2,-h/2+h*peel,W,h,'570C0B',.68)
   local titleY=-h*.31+h*peel
   label('Title',-115,titleY,230,ko and '죽었습니다!' or 'You Died!',2,true)
   label('Killer',-140,titleY+29,280,ko and '???에게 살해당했습니다' or 'Player was slain by ???',1,true)
   label('Score',-60,titleY+45,120,ko and '점수: 0' or 'Score: 0',1,true)
   local span=math.min(h*.64,W*.40);local x=math.min(W*.08,28);local y=h*.39-.935*span
   local upperEdge=x+.1671*span;local upperY=y+.7013*span-8
   local lowerEdge=x+.43*span;local lowerY=y+.8669*span
   local width=math.min(173,W*.38);local enter=beat(9/84,19/84)
   local function button(key,caption,left,top,w,angle)
    local n=node('DeathButton'..key,'Image');U:brush(n,'T_MC_UI_widget_button')
    U:position(n,left,top,w,16,unit);n:SetRenderTransformAngle(angle)
    label('DeathText'..key,left,top+2,w,caption,1,true):SetRenderTransformAngle(angle)
   end
   local punt=beat(35/84,47/84)
   button('1',ko and '리스폰' or 'Respawn',upperEdge-width-W*punt,upperY-h*.11*punt,width,-56*punt-3*beat(33/84,35/84))
   local stamp=beat(60/84,62/84);local split=beat(62/84,73/84)
   if frame<62 then
    button('2',ko and '타이틀 화면' or 'Title Screen',lowerEdge-width,lowerY+stamp*2,width,2*stamp)
   else
    for _,key in ipairs({'Raid87DeathButton2','Raid87DeathText2'})do if V(self.nodes[key])then self.nodes[key]:SetVisibility(1)end end
    local hinge=lowerEdge-.12*span;local leftWidth=width-.12*span
    button('Left',ko and '타이틀' or 'Title',hinge-leftWidth-split*span*.28,lowerY+split*h*.55,leftWidth,28*split)
    button('Right',ko and '화면' or 'Screen',hinge+split*span*.14,lowerY+split*h*.58,width-leftWidth,-55*split)
   end
   if frame>=33 and frame<39 then cue('punt','block.wood.break')
   elseif frame>=60 and frame<66 then cue('stamp','block.stone.break')end
   if frame>=9 and frame<81 then
    local f
    if frame<33 then f=8*beat(17/84,33/84)
    elseif frame<35 then f=8
    elseif frame<48 then f=8+6*beat(35/84,48/84)
    elseif frame<60 then f=14+9*beat(48/84,60/84)
    elseif frame<62 then f=23
    else f=23+8*beat(62/84,72/84)end
    local blend=beat(71/84,80/84)
    x=x+(1-enter)*W*.45
    if blend>0 then
     
     local project=projector(e.controller.PlayerCameraManager,W)
     local fx,fy=project(s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName('foot_r')))
     local hx,hy=project(s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName('head')))
     if fx and hx then
      local extent=math.min(h*2,math.max(3,math.sqrt((hx-fx)^2+(hy-fy)^2)/.73))
      x=x+(fx-extent*.50-x)*blend;y=y+(fy-extent*.935-y)*blend;span=span+(extent-span)*blend
     else x=x+blend*W end
    end
    film('Stomp',f/31,x,y,span,span,101)
    s.portraitActionAt=s.timeline.actionAt;s.portraitUntil=math.min(now+.12,s.timeline.actionAt+81/30)
   else
    local n=self.nodes.Raid87Stomp;if V(n)then n:SetVisibility(1)end
    s.portraitUntil=nil
   end
   return
  elseif token=='unity' then
   local project=projector(e.controller.PlayerCameraManager,W)
   local function hand(side)return project(s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName('hand_'..side)))end
   local rx,ry=hand('r');local lx,ly=hand('l')
   if not rx or not lx or progress>=.89 then
    for _,n in pairs(self.nodes)do n:SetVisibility(1)end
    return
   end
   local grip=beat(.14,.32);local drop=beat(75/105,.85)
   local dx,dy=lx-rx,ly-ry
   if dx<0 then rx,lx,ry,ly=lx,rx,ly,ry;dx,dy=-dx,-dy end
   local separation=math.sqrt(dx*dx+dy*dy)
   local width=(1-grip)*math.min(112,W*.32)+grip*math.max(math.min(75,W*.17),separation*1.25)
   local height=width*268/512;local angle=math.max(-.24,math.min(.24,math.atan(dy,math.max(.1,dx))))
   local co,si=math.cos(angle),math.sin(angle)
   
   local cx=(lx+rx)/2+(1-grip)*W*.18+si*height/2
   local cy=(ly+ry)/2-(1-grip)*h*.17-co*height/2
   if progress<75/105 then
    self.release={x=cx,y=cy,width=width,angle=angle}
   else
    local apex=self.release
    if apex then cx,cy,width,angle=apex.x,apex.y,apex.width,apex.angle end
    cx=cx*(1-drop);cy=cy*(1-drop)+h*.35*drop;width=width*(1+2.3*drop);height=width*268/512
    angle=angle*(1-drop);co,si=math.cos(angle),math.sin(angle)
   end
   local impact=beat(.85,.89);height=height*(1-.91*impact)
   art('UnitySheet','Unity',cx-width/2,cy-height/2,width,height):SetRenderTransformAngle(math.deg(angle))
   local filled=.10+.40*beat(.03,.33)+.50*beat(.33,72/105)
   local bw=width*428/512*filled;local bh=height*20/268
   local bx=-width/2+42*width/512+bw/2;local by=height*(204/268-.5)+bh/2
   local bar=rect('Loaded',cx+bx*co-by*si-bw/2,cy+bx*si+by*co-bh/2,bw,bh,'06B025')
   bar.Slot:SetZOrder(99);bar:SetRenderTransformAngle(math.deg(angle))
   if grip>.98 and progress<75/105 then
    local size=math.max(3,math.min(10,width*.16))
    palm('Left',rx,ry,size);palm('Right',lx,ly,size)
   else hidePalms()end
   return
  elseif dialog then
   local t=clamp(age/(s.timeline.duration or 2.15))
   if t<.05 or t>=.90 then
    for _,n in pairs(self.nodes)do n:SetVisibility(1)end
    if self.release and self.release.thrown and t>=.90 and t<.975 then
     local fade=1-(t-.90)/.075
     for i=1,5 do
      local angle=(i*67+(token=='unity' and 24 or 0))*math.pi/180
      local len=(.05+i%3*.021)*W
      local cx=W*.03+math.cos(angle)*(len*.5+6)
      local cy=math.sin(angle)*(len*.5+6)
      rect('Lens'..i,cx-len/2,cy,len,1,'BDCAD4',fade*.65):SetRenderTransformAngle(math.deg(angle))
     end
    end
    return
   end
   local ratio=246/600
   local width=math.min(W*.35,145);local height=width*ratio
   local x,y,angle=W*.22,-h*.17,0
   if t>=.27 then
    local grip=clamp((t-.27)/.20);grip=grip*grip*(3-2*grip)
    if not self.release or not self.release.thrown then
     local hand=s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName('hand_r'))
     local project=projector(e.controller.PlayerCameraManager,W)
     local gx,gy=project(hand)
     if gx and math.abs(gx)<=W*.5 and math.abs(gy)<=h*.5 then
      
      if not self.gripEdge then
       local right=project(s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName('upperarm_r')))
       local left=project(s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName('upperarm_l')))
       self.gripEdge=(right and left and right>left) and -.42 or .42
      end
      if t<=.61 then self.windHand={X=hand.X,Y=hand.Y,Z=hand.Z} end
      local windX=self.windHand and project(self.windHand)
      local delta=windX and gx-windX or 0
      self.release={x=gx,y=gy,dir=math.abs(delta)>1 and (delta<0 and -1 or 1) or -1}
     end
     if not self.release then
      for _,n in pairs(self.nodes)do n:SetVisibility(1)end
      return
     end
     self.release.thrown=t>=.69
    end
    width=width*(1-.50*grip);height=width*ratio
    angle=-15*clamp((t-.48)/.16)
    local r=math.rad(angle);local ax,ay=width*self.gripEdge,-height*.38
    x=x*(1-grip)+(self.release.x-(ax*math.cos(r)-ay*math.sin(r)))*grip
    y=y*(1-grip)+(self.release.y-(ax*math.sin(r)+ay*math.cos(r)))*grip
    if t>=.69 then
     local f=(t-.69)/.21
     local rush=f*f
     x=x*(1-rush)-W*.04*rush
     y=y*(1-rush)-h*.14*math.sin(math.pi*f)
     width=width*(1+13*rush);height=width*ratio
     angle=angle+42*self.release.dir*f
    end
   end
   art('Frame','Display',x-width/2,y-height/2,width,height):SetRenderTransformAngle(angle)
   if t>=.465 and t<.69 and self.release then
    palm('Right',self.release.x,self.release.y,math.min(12,width*.13))
   else hidePalms()end
   return
  end
  local x=(copy.slot-5)*20;local y=h/2-13
  local function corner(k,dx,dy,w,hh)rect('Corner'..k,x+dx,y+dy,w,hh,'CDB5FF')end
  corner(1,-9,-9,6,1);corner(2,-9,-9,1,5);corner(3,4,8,6,1);corner(4,9,4,1,5)
  local img=node('CopiedItem','Image')
  if action~='copy_take' then img:SetVisibility(1);return end
  local hand=s.mesh:GetSocketLocation(ctx.UE.FindOrAddFName(copy.kind=='shield' and 'hand_l' or 'hand_r'))
  local tx,ty=projector(e.controller.PlayerCameraManager,W)(hand)
  if not tx then img:SetVisibility(1);return end
  tx=math.max(-W/2,math.min(W/2,tx));ty=math.max(-h/2,math.min(h/2,ty))
  local t=math.min(1,math.max(0,age/.94));t=t*t*(3-2*t)
  if not copy.icon then copy.icon=B:icon(copy.id)end
  if V(copy.icon) then U:icon(img,copy.icon);U:position(img,x+(tx-x)*t-8,y+(ty-y)*t-8-16*math.sin(t*math.pi),16,16,unit)
  else img:SetVisibility(1)end
 end
 return H
end
