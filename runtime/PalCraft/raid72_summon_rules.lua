-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local R={cap=12,bossLifetime=15}
R.themes={undead={'MC_Zombie','MC_Zombie','MC_Skeleton'},creeper={'MC_Creeper','MC_Creeper','MC_Creeper','MC_Creeper','MC_Creeper'},
 spider={'MC_Spider','MC_Spider','MC_Spider','MC_Skeleton','MC_Skeleton'},witch={'MC_Skeleton','MC_Skeleton','MC_Slime','MC_Slime'},
 enderman={'MC_Enderman','MC_Enderman','MC_Enderman'}}
R.themes.crossfire={'MC_Zombie','MC_Skeleton','MC_Spider','MC_Skeleton'}
R.themes.breach={'MC_Enderman','MC_Creeper','MC_Enderman'}
R.themes.coven={'MC_Skeleton','MC_Slime','MC_Zombie','MC_Zombie'}
R.bosses={warden='MC_Warden',wither='MC_Wither',dragon='MC_EnderDragon'}
function R.new(now)return{nextAt=now+25,horde={},boss=nil}end
function R.prune(s,alive)
 local keep={};for _,r in ipairs(s.horde)do if alive(r)then keep[#keep+1]=r end end;s.horde=keep
end
function R.plan(s,now,theme)
 local list=R.themes[theme];if not list then return nil,'unknown_theme'end
 if now<s.nextAt then return nil,'cooldown'end
 if #s.horde+(s.boss and 1 or 0)+#list>R.cap then return nil,'capacity'end
 local copy={};for i,id in ipairs(list)do copy[i]=id end;return copy
end
function R.commit(s,now,rows)
 assert(#s.horde+(s.boss and 1 or 0)+#rows<=R.cap,'phantom cap');for _,row in ipairs(rows)do s.horde[#s.horde+1]=row end;s.nextAt=now+25
end
function R.startBoss(s,now,kind,handle)
 if s.boss or #s.horde>=R.cap or not R.bosses[kind]or not handle then return false end
 s.boss={kind=kind,handle=handle,expires=now+R.bossLifetime};return true
end
function R.bossDue(s,now)return s.boss~=nil and now>=s.boss.expires end
function R.clear(s)s.horde={};s.boss=nil end
return R
