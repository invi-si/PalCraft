-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx,C)
 local P={};local A=C.adapter
 local function tr(en,ko)return ctx.UE.language57 and ctx.UE.language57.lang=='ko'and ko or en end
 local function identify(p)
  if not(p and p.party and p.hp>0 and not p.locked and C.profile[p.id])or C.fault then return end
  local uid=A:identity(p.d)
  if type(uid)~='string'or uid==''then return end
  local q=A:party(uid)
  if q and q.uid==uid and q.party and q.species==p.id and q.alive then return uid end
 end
 function P:button(V,p,x,y,w)
  local uid=identify(p);self.offered=uid
  if not uid then

   if p and p.party and C.profile[p.id] and not C.fault and (p.hp<=0 or p.locked)
      and A:identity(p.d)then
    local label=p.hp<=0 and tr('Revive in Palbox','팰 보관함에서 회복')or tr('Locked','잠김')
    V:text('KitUnavailable',x+w-124,y+80,124,label,true,nil,1,2)
   end
   return
  end
  local s=C:state(uid)
  local label=s.native and tr('Equip','장비')or tr('Gear ','장비 ')..s.remaining..(s.partner==99 and' / 99'or'')
  V:button('KitOpen',x+w-115,y+77,115,label,'kit-open',false,false,14)
 end
 function P:close()self.modal=nil;self.offered=nil end
 local function supply(o)
  return o and type(o.available)=='number'and math.min(99999,math.max(0,math.floor(o.available)))or 0
 end
 function P:click(p,a)
  if a=='kit-close'then self:close();return end
  local uid=identify(p)
  if not uid or uid~=self.offered then self:close();return end
  local c=self.modal
  if a=='kit-open'and not c then
   local s=C:state(uid)
   if A.observe then A:observe(uid)end
   self.modal={uid=uid,token=s.token,rows=s.native and A:options(uid)or{},i=1,n=1}
   return
  end
  if not c or c.uid~=uid or c.token~=C:state(uid).token then self:close();return end
  local o=c.rows[c.i];local max=supply(o)
  local ok,reason
  if a=='kit-return'and c.token then ok,reason=C:remove(uid,c.token)
  elseif a=='kit-preview'and c.token and A.preview then ok=A:preview(uid)
  elseif not c.token and o then
   if (a=='kit-confirm'or(a=='kit-try'and A.preview))and max>=c.n then
    ok,reason=C:equip{screen='Pals',uid=uid,selected=c.uid,weapon=o.weapon,ammo=o.ammo,count=c.n,pilotMode=a=='kit-try'and'preview'or'combat'}
   elseif a=='kit-next'or a=='kit-prev'then c.i=(c.i-1+(a=='kit-next'and 1 or -1))%#c.rows+1;c.n=1
   elseif a=='kit-max'then c.n=math.max(1,max)
   elseif a=='kit-less'or a=='kit-more'then c.n=math.max(1,math.min(max,c.n+(a=='kit-more'and 1 or -1)))end
  end
  if ok and reason~='return pending'then self:close()
  elseif ok then c.notice=tr('Return queued until bag has room','인벤토리 공간 확보 후 반환됩니다')
  elseif ok==false then c.notice=tr('Unavailable. Close and check your supplies.','사용 불가. 닫고 소지품을 확인하세요.')end
 end
 function P:paint(V,p)
  local c=self.modal
  if not c then return false end
  if identify(p)~=c.uid then self:close();return false end
  local s=C:state(c.uid)
  if not c.notice and s.token~=c.token then self:close();return false end
  V:sprite('KitPanel',-150,-119,446,250,'T_MC_UI_panel')
  V:text('KitTitle',-136,-104,414,p.name..' / '..tr('Party equipment','파티 장비'),true)
  V:button('KitClose',197,102,86,tr('Close','닫기'),'kit-close')
  if c.notice then V:text('KitNotice',-136,-57,410,c.notice,true);return true end
  local passive=(not s.native and s.partner==0)or(s.native and p.id=='PinkCat')
  local hint=passive and tr('Passive partner bonus retained','패시브 파트너 효과 유지')or tr('Active partner skills pause while equipped (99)','장착 중 액티브 파트너 스킬 일시 정지 (99)')
  V:text('KitHint',-136,-78,414,hint,true)
  local display=c.token and A.loan or c.rows[c.i]
  if display and p.id=='PinkCat'then
   local id=display.item or display.id
   if id and ctx.items and ctx.items.icon and V.icon then
    local ok,tex=pcall(ctx.items.icon,ctx.items,id)
    if ok and ctx.valid(tex)then V:icon('KitIcon',-109,-56,22,tex)end
   end
   local skill=display.spec and display.spec.action or display.action
   V:text('KitMove',43,12,229,skill=='long'and tr('Temporary / Power Shot','임시 기술 / 파워 샷')or tr('Temporary / Air Cannon','임시 기술 / 공기 대포'),true)
  end
  if c.token then
   local loan=A.loan
   if loan then V:text('KitAssigned',-80,-50,328,loan.label,true)end
   V:text('KitLeft',-136,-24,398,(loan and loan.ammoLabel or s.ammo)..'  × '..s.remaining,true)
   if loan then V:text('KitTip',-136,33,398,loan.mode=='preview'and tr('Preview only. Unequip before enabling combat.','미리보기 중. 전투 장착 전 해제하세요.')or tr('Moving this item ends the loan','아이템을 옮기면 장비가 해제됩니다'),true)end
   if loan and A.preview then V:button('KitPreview',48,54,219,tr('Replay after closing (free)','메뉴 닫고 모션 보기 (무료)'),'kit-preview')end
   V:button('KitReturn',-136,54,175,tr('Unequip','장비 해제'),'kit-return')
  else
   local o=c.rows[c.i];local max=supply(o)
   if not o then
    V:text('KitEmpty',-136,-30,410,A.loan and tr('Another Pal has the loan','다른 팰이 장비를 사용 중입니다')or tr('No compatible equipment','호환 장비 없음'),true)
    if p.id=='PinkCat' and not A.loan then V:text('KitHelp',-136,0,410,tr('Keep a standard Handgun or Assault Rifle in your bag','일반 권총 또는 돌격 소총을 가방에 넣으세요'),true)end
    return true
   end
   V:button('KitPrev',-136,-54,24,'<','kit-prev',#c.rows<2)
   V:text('KitLabel',-80,-48,326,o.label,true)
   V:button('KitNext',250,-54,24,'>','kit-next',#c.rows<2)
   V:text('KitAmmo',-136,-14,402,(o.ammoLabel or o.ammo)..'   '..math.min(c.n,max)..' / '..max,true)
   V:button('KitLess',-136,8,35,'-','kit-less',c.n<=1)
   V:button('KitMore',-94,8,35,'+','kit-more',c.n>=max)
   V:button('KitMax',-52,8,80,tr('All','전부'),'kit-max',c.n>=max)
   if p.id=='PinkCat' then V:text('KitTip',-136,33,402,tr('Stays in bag. Each accepted action spends one.','가방에 보관되며 기술 발동 시 탄약 1개를 사용합니다'),true)end
   V:button('KitConfirm',-136,54,175,A.preview and tr('Equip for combat','전투 장착')or tr('Equip','장착'),'kit-confirm',max<c.n)
   if A.preview then V:button('KitTry',48,54,219,tr('Preview only (free)','미리보기 전용 (무료)'),'kit-try',max<c.n)end
  end
  return true
 end
 return P
end
