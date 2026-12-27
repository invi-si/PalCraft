-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(D)
 local settings=dofile(debug.getinfo(1,'S').source:sub(2):gsub('trades29.lua$','raid31_settings.lua'))
 for _,r in ipairs({{'power','MC_PowerBook',3},{'protection','MC_ProtectionBook',3},{'unbreaking','MC_UnbreakingBook',2}})do
  D.trades.Bram[#D.trades.Bram+1]={key='bram_enchant_'..r[1],id=r[2],cost={MC_EnderStar=r[3]},give={[r[2]]=1},tier='gear',tab='Buy',maxBatches=1}
 end
 D.trades[settings.vendor][#D.trades[settings.vendor]+1]={key='pc31_unknown_summon',id=settings.summonItem,cost={Money=settings.gold,Eemerald=settings.emeralds},give={[settings.summonItem]=1},tier='gear',tab='Buy',maxBatches=1}
 return D
end
