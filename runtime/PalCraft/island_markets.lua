-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(D,base)
 if D.trades.Nara then return D end
 local sites=dofile(base..'/island_sites.lua')
 local function seller(id,key,site,skin,role)
  local a=sites[key][site]
  D.npcs[#D.npcs+1]={id=id,island=key,role=role,skin=skin,yaw=90,
   position={X=a[1]*100+50,Y=a[2]*100-50,Z=a[3]*100}}
  D.roles[id]=role;D.trades[id]={}
  return function(suffix,id2,qty,cost,gear)
   local rows=D.trades[id]
   rows[#rows+1]={key='island_'..id:lower()..'_'..suffix,id=id2,give={[id2]=qty},cost=cost,tab='Buy',tier=gear and'gear'or'blocks',maxBatches=gear and 1 or 16}
  end
 end
 local desert=seller('Nara','desert','bazaar','bram.png','Desert outfitter')
 desert('pick','MC_DiamondPickaxe',1,{Money=18000,MC_GoldIngot=8},true)
 desert('armor','MC_DiamondChestplate',1,{Money=34000,MC_GoldIngot=12,MC_Diamond=3},true)
 desert('apple','MC_GoldenApple',2,{Money=1200,MC_GoldIngot=3})
 desert('torch','MC_Torch',16,{Money=400})
 desert('arrows','MC_Arrow',32,{Money=950})
 desert('pearls','MC_EnderPearl',2,{Money=6000,MC_GoldIngot=2})
 local books=seller('Iris','mushroom','library','rina.png','Enchanting')
 books('power','MC_PowerBook',1,{MC_EnderStar=3},true)
 books('protection','MC_ProtectionBook',1,{MC_EnderStar=3},true)
 books('unbreaking','MC_UnbreakingBook',1,{MC_EnderStar=2},true)
 books('shelf','MC_Bookshelf',4,{MC_LapisOre=1,Money=250})
 books('light','MC_SeaLantern',2,{MC_LapisOre=2,Money=300})
 books('cookie','MC_Cookie',8,{MC_CocoaBeans=1,MC_Wheat=2})
 return D
end
