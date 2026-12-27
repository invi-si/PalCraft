-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(valid)
 local C={}
 local names={en='Herobrine',ko='헤로브린'}
 local lines={joined={en='joined the game',ko='이 게임에 참가했습니다'},pause={en='...',ko='...'},
  summon={en='Join me.',ko='함께하자.'},clones={en='Find me.',ko='나를 찾아봐.'}}
 local alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
 function C.encode(s)
  local out={}
  for i=1,#s,3 do
   local a,b,c=s:byte(i,i+2);local v=a*65536+(b or 0)*256+(c or 0)
   out[#out+1]=alphabet:sub(math.floor(v/262144)%64+1,math.floor(v/262144)%64+1)
   out[#out+1]=alphabet:sub(math.floor(v/4096)%64+1,math.floor(v/4096)%64+1)
   out[#out+1]=b and alphabet:sub(math.floor(v/64)%64+1,math.floor(v/64)%64+1)or'='
   out[#out+1]=c and alphabet:sub(v%64+1,v%64+1)or'='
  end
  return table.concat(out)
 end
 local encoded={ko={},en={}}
 function C.display(key,language)
  if not lines[key]then return nil end
  language=language=='ko'and'ko'or'en'
  local cache=encoded[language]
  if not cache[key]then cache[key]='<'..C.encode(names[language])..'> '..C.encode(lines[key][language])end
  return cache[key]
 end
 function C:push(key,now)if not lines[key]then return false end;self.key=key;self.started=now;return true end
 function C:clear()self.key=nil;self.started=nil;self.text=nil end
 function C:ui(e,ns,U,unit,enabled,now)
  local age=self.started and math.max(0,now-self.started)or 6
  local show=enabled and self.key and age<6
  if self.background~=ns.Raid72Chat then
   self.background=ns.Raid72Chat
   if valid(self.background)then self.background:SetRenderOpacity(0)end
  end
  if not show then for i=1,self.drawn or 0 do local n=ns['Raid72ChatChar'..i];if valid(n)then n:SetRenderOpacity(0)end end;self.drawn=0;self.text=nil;return end
  local language=U.language57 and U.language57.lang=='ko'and'ko'or'en'
  local text=C.display(self.key,language)
  
  local frame=math.floor(now*12);if text==self.text and frame==self.frame and self.canvas==ns then return end
  local _,_,dpi,size=U:metrics(e)
  local x=-size.X/(unit*dpi)*.5+8;local y=size.Y/(unit*dpi)*.5-75
  local fresh=text~=self.text or self.canvas~=ns or self.unit~=unit
  self.text=text;self.frame=frame;self.canvas=ns;self.unit=unit

  local blocks=math.ceil(#text/4)
  for i=1,math.max(blocks,self.drawn or 0)do
   local key='Raid72ChatChar'..i;local n=ns[key]
   if i<=blocks then
    if fresh or not valid(n)then
     n=U:makeNode(ns,key,'TextBlock');n:SetVisibility(3);n.Slot:SetZOrder(95)
     U:textStyle(n,unit,false);n:SetJustification(0);U:putText(n,text:sub(i*4-3,i*4))
    end
    
    local noise=math.sin(frame*9.51+i*35.17)
    U:position(n,x+(i-1)*25+noise,y+1.5*math.cos(frame*4.2+i),29,12,unit)
    n:SetRenderOpacity(math.min(1,6-age)*(noise<-.985 and .35 or 1))
   elseif valid(n)then n:SetRenderOpacity(0)end
  end
  self.drawn=blocks
 end
 return C
end
