-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(ctx)
    local Timers=dofile(ctx.base..'/timers.lua')
    local UE,valid,log=ctx.UE,ctx.valid,ctx.log
    local nativeG=dofile(ctx.base..'/native_widgetG.lua')(UE,valid)
    local R=dofile(ctx.base..'/item_registry.lua')
    local layouts=dofile(ctx.base..'/inventory_layout.lua')
    for k,v in pairs(dofile(ctx.base..'/native_chest_layout.lua'))do layouts[k]=v end
    local recipes=dofile(ctx.base..'/recipes.lua')
    local _,bookHidden,bookPlanner=dofile(ctx.base..'/recipe_book.lua')(recipes)
    for _,r in ipairs(bookHidden)do log('MC24_BOOK_HIDE_LEGACY id='..r.id..' result='..r.result)end
    local match=dofile(ctx.base..'/crafting.lua')(recipes)
    local N=dofile(ctx.base..'/native_inventory.lua')(ctx)
    local B={open=false,page=0,size=2,dirty=true,bindings={'native_1','native_2','native_3','native_4','MC_Dirt','MC_GrassBlock','MC_Stone','MC_Cobblestone','MC_OakLog'},hooks={}}
    B.pearl=dofile(ctx.base..'/ender_pearl.lua')({base=ctx.base,config=ctx.config,UE=UE,valid=valid,log=log,items=B,epoch=ctx.epoch,environment=ctx.environment,gameplayInput=ctx.gameplayInput})
    local widget,nodes,model,nativeRoot,handle,stamp;local uiSerial=0
    local function C()return ctx.phaseC()end
    local uiLayouts=ctx.uiKit and dofile(ctx.base..'/container_layouts.lua')
    if uiLayouts then uiLayouts.Creative=dofile(ctx.base..'/creative_layout.lua').container end

    if uiLayouts then
        local slots=uiLayouts.Furnace.slots
        for i=4,5 do
            slots[#slots+1]={kind='entity',index=i,name='Entity'..i,x=-50-(i-4)*18,y=-66}
        end
    end
    local function oreNodes312(kit,ns,unit)
        for i=4,5 do
            local name='Entity'..i
            local frame=kit:makeNode(ns,name..'Bed','Image')
            kit:brush(frame,'T_MC_UI_slot')
            kit:position(frame,-51-(i-4)*18,-67,18,18,unit)
            frame.Slot:SetZOrder(4);frame:SetVisibility(3)
            kit:makeNode(ns,name..'Icon','Image')
            kit:makeNode(ns,name..'Count','TextBlock')
        end
    end

    function B:creativeAllowed()return ctx.config.creative~=false and UE.creativeMode and UE.creativeMode:enabled()or false end
    function B:toggleCatalog(env)
        if not self.open or self.mode or not self:creativeAllowed()then return false end
        self.creative=not self.creative;self.recipeBook=false;self.page=0;self.catalogRow=0;self.catalogWheel=0;self.catalogDrag=nil;self.search='';self.category='search';self.filtered=self:catalog('')
        if self.carry and self.carry.kind=='creative'then self.carry=nil end
        nodes.CreativeSearch:SetText(UE.GetKismetTextLibrary():Conv_StringToText(''))
        self.dirty=true;self:refresh(env);log('MCCM_CATALOG enabled='..tostring(self.creative));return true
    end
    function B:pickBlock(env)
        if not self:creativeAllowed()or self.open or not ctx.gameplayInput(env)then return false end
        local hit=ctx.trace(env,true);local chunk=hit and ctx.hitChunk(hit);local c=chunk and ctx.cells()[chunk.keys[hit.Item]]
        if not c then return false end
        local p=env.player:K2_GetActorLocation();local h=hit.ImpactPoint
        if(p.X-h.X)^2+(p.Y-h.Y)^2+(p.Z-h.Z)^2>600^2 then return false end
        local id=ctx.registry[c.type].item
        if N:count(env,id)<1 and not C():grantInto(env,id,1)then return false end
        self:assign(ctx.phaseA.selected,id);ctx.phaseA:select(ctx.phaseA.selected)
        log('MCCM_PICK_BLOCK id='..id);return true
    end
    function B:catalogChrome()
        if not self.creative then return end

        nodes.navRects={};nodes.buttons67={};nodes.field67=nil
        for name,n in pairs(nodes)do
            if type(name)=='string'and(name:match('^Nav46_')or name:match('^Nav46Icon_')or name:match('^Nav67Label')or name:match('^S67_'))and valid(n)then n:SetRenderOpacity(0)end
        end
        if valid(nodes.CreativeSearch)then nodes.CreativeSearch:SetVisibility((self.category or'search')=='search'and 0 or 1)end
    end
    function B:layout()return uiLayouts and uiLayouts[self.creative and'Creative'or self.mode or tostring(self.size)]or layouts[self.mode or tostring(self.size)]end
    function B:pageSize()return uiLayouts and self.creative and 45 or 27 end
    function B:catalog(query)
        local list=C():catalog(query);if not self.category or self.category=='search'then return list end
        local filtered={};for _,e in ipairs(list)do if e.group==self.category then filtered[#filtered+1]=e end end;return filtered
    end
    local assets,dataCache,iconCache={},{},{}
    local readyIcons={}
    local nativeNames={}
    local texts,images={},{}
    N.changed=function()B.dirty=true;B.visualDirty=true;ctx.phaseA.inventoryDirty=true end
    function B:installStartupHooks()
        if self.startupHooks then return end;self.startupHooks=true

    if valid(StaticFindObject('/Script/Pal.PalItemContainer:OnUpdateSlotContent'))then
        Timers.hook('/Script/Pal.PalItemContainer:OnUpdateSlotContent',function()end,function()
            B.dirty=true;B.visualDirty=true;ctx.phaseA.inventoryDirty=true
        end)
    end
    end
    local equipmentViewQ3=dofile(ctx.base..'/equipment_viewQ3.lua')
    local indexed=false
    local bindingFile
    function B:setWorld(world)
        self.order204=nil;self.grid204=nil;self.pin204=nil;ctx.world=world;bindingFile=ctx.base..'/hotbar-'..world..'.txt'
        self:cancel();self.page=0;self.size=2;self.output=nil;self.query=nil;self.category=nil
        self.bindings={'native_1','native_2','native_3','native_4','MC_Dirt','MC_GrassBlock','MC_Stone','MC_Cobblestone','MC_OakLog'}
        local f=io.open(bindingFile,'rb')
        if f then local saved={};for id in f:lines()do if id:match('^[%w_]+$')then saved[#saved+1]=id end end;f:close()
            local offset=#saved<=5 and 4 or 0;for i,id in ipairs(saved)do if i+offset<=9 then self.bindings[i+offset]=id end end
        end
    end
    local function text(node,value)
        if not valid(node)then return end
        local key=node:GetAddress();value=tostring(value)
        if texts[key]~=value then node:SetText(UE.GetKismetTextLibrary():Conv_StringToText(value));texts[key]=value end
    end
    local function asset(path)
        if valid(assets[path])and assets[path]:IsA(UE.Object('/Script/Engine.Texture'))and UE.AssetMatchesRA(assets[path],path) then return assets[path]end
        if valid(assets[path])then log('MC_STALE_CACHE phase-b MC_20_ITEM_ASSET_CACHE_REPAIRED '..path..' previous='..assets[path]:GetFullName())end
        local o=StaticFindObject(path)
        if not valid(o)then local package,name=path:match('^(.*)%.([^%.]+)$')
            o=UE.GetAsset109(UE.Object('/Script/AssetRegistry.Default__AssetRegistryHelpers'),{PackageName=UE.FindOrAddFName(package),AssetName=UE.FindOrAddFName(name)})
        end
        assert(valid(o)and o:IsA(UE.Object('/Script/Engine.Texture'))and UE.AssetMatchesRA(o,path),'Inventory texture missing '..path)
        
        if UE.texRuntime then UE.texRuntime:retain(o)end
        assets[path]=o;return o
    end
    function B:data(id)
        if not id then return nil end
        if valid(dataCache[id])then
            if dataCache[id]:IsA(UE.Object('/Script/Pal.PalStaticItemDataBase'))and dataCache[id].ID:ToString()==id then return dataCache[id]end
            log('MC_STALE_CACHE item-data '..id);dataCache[id]=nil;indexed=false
        end
        if not indexed then
            for _,d in ipairs(FindAllOf('PalStaticItemDataBase')or{})do
                if valid(d)then dataCache[d.ID:ToString()]=d end
            end
            indexed=true
        end
        return dataCache[id]
    end
    function B:cachedIcon(id)return id and valid(readyIcons[id])and readyIcons[id]or nil end
    function B:iconPath(id)
        if not id then return nil end
        local def=R.items[id]
        if def then return def.icon end
        if iconCache[id]~=nil then return iconCache[id]or nil end
        for _,block in ipairs(ctx.registry)do if block.item==id then local p='/Game/MinecraftBlocks/T_MC_'..id:sub(4)..'.T_MC_'..id:sub(4);iconCache[id]=p;return p end end
        local d=self:data(id)
        if valid(d)then
            local path=UE.GetKismetSystemLibrary():Conv_SoftObjectReferenceToString(d.IconTexture)
            path=type(path)=='string'and path or path:ToString()
            if path and path~=''and path~='None'then iconCache[id]=path;return path end
        end
        iconCache[id]=false
    end
    function B:icon(id)
        if not id then return nil end
        local cached=self:cachedIcon(id);if cached then return cached end
        local path=self:iconPath(id);if not path then return nil end
        local t=asset(path);readyIcons[id]=t;return t
    end
    local function image(node,id)
        local key=node:GetAddress();local token=(B.creative and 'catalog:'or'inventory:')..(id or '')
        if images[key]==token then return end
        if B.creative and id and ctx.uiKit.catalogAtlasIcon and ctx.uiKit:catalogAtlasIcon(node,id)then images[key]=token;return end
        local t=B:icon(id)
        node:SetVisibility(valid(t)and 3 or 1)
        if valid(t)then if ctx.config.task20_ui then ctx.uiKit:icon(node,t)else node:SetBrushFromTexture(t,false)end end
        images[key]=token
    end
    function B:label(id)
        if not id then return ''end
        if UE.language57 then local localized=UE.language57:item(id);if localized then return localized end;if self.nameLanguage57~=UE.language57.generation then nativeNames={};self.nameLanguage57=UE.language57.generation end end
        if R.items[id]then return R.items[id].label end
        for _,block in ipairs(ctx.registry)do if block.item==id then return block.label end end
        if nativeNames[id]then return nativeNames[id]end
        local name=id;local out={}
        _G.MC_OUT_K('GetItemName',UE.Object('/Script/Pal.Default__PalUIUtility'),(self.prebuildEnv or ctx.active()).player,UE.FindOrAddFName(id),out)
        local value=out.outName and UE.GetKismetTextLibrary():Conv_TextToString(out.outName)
        if type(value)~='string'then local ok,s=pcall(function()return value:ToString()end);value=ok and s or nil end
        if type(value)=='string'and value~=''then name=value end
        nativeNames[id]=name;log('MC_NATIVE_ITEM_NAME id='..id..' label='..name);return name
    end
    function B:prepareView(env)
        local displayed=self.mode and 0 or(self.size==3 and 9 or 4)
        if not self.dirty and self.view and self.view.displayed139==displayed then return self.view end
        local view={slots={},totals={},first={},sizes={}}
        for _,kind in ipairs({0,3,4,5})do
            local container=N:container(env,kind);view.slots[kind]={};view.sizes[kind]=container:Num()
            for i=0,view.sizes[kind]-1 do
                local slot=container:Get(i);local id=N:id(slot);local count=id and slot:GetStackCount()or 0
                local e={id=id,count=count,slot=slot,kind=kind,index=i};view.slots[kind][i]=e
                if id then view.totals[id]=(view.totals[id]or 0)+count;view.first[id]=view.first[id]or e end
            end
        end
        if valid(N.containers.external)then local c=N.containers.external;view.slots.external={};view.sizes.external=c:Num()
            for i=0,c:Num()-1 do local s=c:Get(i);local id=N:id(s);view.slots.external[i]={id=id,count=id and s:GetStackCount()or 0,slot=s,kind='external',index=i}end
        end
        view.displayed139=displayed
        equipmentViewQ3(view,self.bindings,displayed,self)
        if not self.creative and self.page then self.page=math.max(0,math.min(self.page,math.ceil(#view.mainQ3/27)-1))end
        self.view=view;self.dirty=false;return view
    end
    function B:hotbar(env,i)
        local view=self:prepareView(env);return view.barQ3[i]or{count=0}
    end
    
    function B:saveOrder204()
        if not bindingFile then return end
        local rows={tostring(self.capacity204)}
        for at,id in pairs(self.order204)do rows[#rows+1]=at..' '..id end
        local f=io.open(bindingFile..'.layout','wb')
        if f then f:write(table.concat(rows,'\n'));f:close()end
    end
    function B:readOrder204(n)
        if not bindingFile then return end
        local f=io.open(bindingFile..'.layout','rb');if not f then return end
        local data=f:read(65536);f:close()
        if not data or tonumber(data:match('^(%d+)'))~=n then return end
        local order,seen,count={},{},0
        for a,b in data:gmatch('\n(%d+) (%d+)')do
            local at,id=tonumber(a),tonumber(b)
            if at<1 or at>math.ceil((n+64)/27)*27 or id>=n or seen[id]or order[at]then return end
            order[at]=id;seen[id]=true;count=count+1
        end
        if count==n then self.order204=order end
    end
    function B:saveBindings()
        local file=assert(io.open(bindingFile,'wb'));for _,id in ipairs(self.bindings)do file:write(id,'\n')end;file:close()
    end
    function B:assign(i,id)
        assert(i>=1 and i<=9 and id,'Hotbar assignment invalid')
        for j=1,9 do if j~=i and self.bindings[j]==id then self.bindings[j]='empty'end end
        self.bindings[i]=id;self.dirty=true;self:saveBindings();ctx.phaseA:updateHotbar(ctx.active())
        log('MC_ANY_HOTBAR_ASSIGN slot='..i..' id='..id)
    end

    function B:select(env,i)
        local entry=self:hotbar(env,i)
        local d=entry.id and self:data(entry.id)
        if valid(d)and d.TypeA==1 then
            local function rejected(reason)
                self.dirty=true;self.view=nil
                log('MC_WEAPON_SELECT_REJECT '..reason..' id='..tostring(entry.id))
                return false,nil,false
            end
            local weapons=N:container(env,3)
            local index,empty
            local count=math.min(4,weapons:Num())
            for j=0,count-1 do
                local slot=weapons:Get(j)
                if N:id(slot)==entry.id then index=j;break end
                if valid(slot)and slot:IsEmpty()then empty=j end
            end
            if not index then
                if not valid(entry.slot)or N:id(entry.slot)~=entry.id or entry.kind==3 then return rejected('stale')end
                if count<1 then return rejected('loadout_unavailable')end
                index=empty or count-1
                local dest=weapons:Get(index)
                local displaced,previous
                if not valid(dest)then return rejected('invalid_target')end
                if not dest:IsEmpty()then
                    local common=N:container(env,0)
                    for j=0,common:Num()-1 do
                        local spare=common:Get(j)
                        if valid(spare)and spare:IsEmpty()then displaced=spare;break end
                    end
                    if not displaced then return rejected('inventory_full')end
                    previous=N:id(dest)
                    if not N:move(env,dest,displaced,1)or not dest:IsEmpty()or N:id(displaced)~=previous then
                        return rejected('displacement')
                    end
                end
                if N:id(entry.slot)~=entry.id or not N:move(env,entry.slot,dest,1)then
                    if displaced and dest:IsEmpty()and N:id(displaced)==previous and N:id(entry.slot)==entry.id then
                        N:move(env,displaced,dest,1)
                    end
                    return rejected('native_move')
                end
                if N:id(dest)~=entry.id then return rejected('unconfirmed')end
            end
            env.player.LoadoutSelectorComponent:SetWeaponLoadoutIndex(index)
            env.player.LoadoutSelectorComponent:TryEquipNowSelectedWeapon()
            log('MC_ANY_WEAPON_EQUIPPED slot='..i..' id='..entry.id..' native_index='..index)
            return false,nil
        end
        env.player.LoadoutSelectorComponent:SetWeaponLoadoutIndex(4)
        env.player.LoadoutSelectorComponent:TryEquipNowSelectedWeapon()
        for i,block in ipairs(ctx.registry)do if block.item==entry.id then return true,i end end
        return false,nil
    end
    function B:keepAlias(id)
        local selected=ctx.phaseA.selected
        local env=ctx.environment();return env and self:hotbar(env,selected).id==id
    end
    function B:cycle(env,slot)
        local id=self.bindings[slot]
        for i,d in ipairs(ctx.registry)do if d.item==id then self:assign(slot,ctx.registry[i%#ctx.registry+1].item);ctx.phaseA:select(slot);return end end
    end
    function B:rightClick(env)
        if self.open then self:click(true);return true end
        if self.pearl:throw(env,self:hotbar(env,ctx.phaseA.selected))then return true end
        if UE.elytra104 and ctx.gameplayInput(env)and UE.elytra104:rocket(env)then ctx.phaseA:updateHotbar(env);return true end
        if self.beds and ctx.gameplayInput(env)then local hit=ctx.trace(env,true);local ch=hit and ctx.hitChunk(hit);if ch and self.beds:interact(env,ch.keys[hit.Item])then return true end end
        if self.mechanics and ctx.gameplayInput(env)then
            local entry=self:hotbar(env,ctx.phaseA.selected)
            if self.mechanics:interact(env,entry,ctx.trace(env,true))then ctx.phaseA:updateHotbar(env);return true end
        end
        if ctx.gameplayInput(env)then local hit=ctx.trace(env,true);local ch=hit and ctx.hitChunk(hit)
            if ch and C().connected:interact(env,ch.keys[hit.Item])then return true end end
        local entry=self:hotbar(env,ctx.phaseA.selected)
        if entry and valid(entry.slot)then
            local d=self:data(entry.id)
            if valid(d)and(d.TypeA==8 or d.TypeA==6)then N:use(env,entry.slot);ctx.phaseA:updateHotbar(env);return true end
        end
        if not valid(env.player.ShooterComponent:GetHasWeapon())then
            local hit=ctx.trace(env,true);local chunk=hit and ctx.hitChunk(hit)
            local cell=chunk and ctx.cells()[chunk.keys[hit.Item]]
            if cell and(ctx.registry[cell.type].name=='crafting_table'or ctx.registry[cell.type].kind=='chest'or ctx.registry[cell.type].kind=='furnace')then
                local p=env.player:K2_GetActorLocation();local h=hit.ImpactPoint
                if(p.X-h.X)^2+(p.Y-h.Y)^2+(p.Z-h.Z)^2<=600^2 then
                    local kind=ctx.registry[cell.type].kind
                    if kind=='chest'or kind=='furnace'then self.entityKey=chunk.keys[hit.Item];C():entity(self.entityKey);C():poll146(self.entityKey,env,false);self:requestOpen(kind=='chest'and'Chest'or'Furnace');C():play('block.chest.open',env.player:K2_GetActorLocation(),.5)
                    else self:requestOpen(3)end
                    return true end
            end
        end
        return false
    end
    local function sameSlot(a,b)
        return a.SlotIndex==b.SlotIndex and a.ContainerId.ID.A==b.ContainerId.ID.A and a.ContainerId.ID.B==b.ContainerId.ID.B
            and a.ContainerId.ID.C==b.ContainerId.ID.C and a.ContainerId.ID.D==b.ContainerId.ID.D
    end
    function B:entry(env,spec)
        if spec.kind=='external'then local v=self:prepareView(env);local e=v.slots.external[self.storagePage*self.storageSize+spec.index-1];if not e then return{blocked216=true,count=0}end
            local n=e.count;if self.carry and self.carry.kind=='external'and self.carry.index==e.index then n=math.max(0,n-self.carry.count)end
            return{id=n>0 and e.id or nil,count=n,slot=e.slot,kind=e.kind,index=e.index}
        end
        if spec.kind=='entity'then return C():entityEntry(self.entityKey,spec.index,self.carry)end
        if spec.kind=='main'and self.creative then local e=self.filtered[(self.catalogRow or 0)*9+spec.index];return e and{id=e.id,count=C():stack(e.id),kind='catalog',index=spec.index}or{}end
        if spec.kind=='result'then return self.output and{id=self.output.result,count=self.output.count}or{}end
        if spec.kind=='bar'then
            local e=self:hotbar(env,spec.index);local count=e.count or 0;local hand=self.carry
            if hand and hand.kind==e.kind and hand.index==e.index then count=math.max(0,count-hand.count)end
            return{id=count>0 and e.id or nil,count=count,slot=e.slot,kind=e.kind,index=e.index}
        end
        local view=self:prepareView(env);local kind,index
        if spec.kind=='main'then local e=view.mainQ3[self.page*27+spec.index];if not e then return {blocked216=true,count=0}end
            kind,index=e.kind,e.index
        elseif spec.kind=='bar'then kind=3;index=spec.index-1
        elseif spec.kind=='craft'then
            local r=self.grid204[spec.index]
            if not r then return {hole204=true,count=0}end
            kind,index=0,r.index
        elseif spec.kind=='armor'then kind=4;index=({0,1,1,2})[spec.index]
        end
        local raw=view.slots[kind][index];local slot,id,count=raw.slot,raw.id,raw.count
        if spec.kind=='armor'and(spec.index==2 or spec.index==3)and id then
            local def=R.items[id];local leg=def and def.armor_part=='leggings'
            if(spec.index==2 and leg)or(spec.index==3 and not leg)then id=nil;count=0 end
        end
        if spec.kind=='armor'and spec.index==4 and id then

            local def=R.items[id];if not(def and def.armor_part=='boots')then id=nil;count=0 end
        end
        local hand=self.carry
        if hand and hand.kind==kind and hand.index==index then count=math.max(0,count-hand.count)end
        return {id=count>0 and id or nil,count=count,slot=slot,kind=kind,index=index}
    end
    function B:grid(env)
        local result={};for i=1,self.size*self.size do result[i]=self:entry(env,{kind='craft',index=i})end;return result
    end
    function B:auditInventory(stage)
        local env=ctx.active();local counts,grid={},{};local common=N:container(env,0)
        for _,kind in ipairs({0,3,4,5})do local c=N:container(env,kind);for i=0,c:Num()-1 do local slot=c:Get(i);local id=N:id(slot);if id then counts[id]=(counts[id]or 0)+slot:GetStackCount()end end end
        for i,r in pairs(self.grid204 or {})do grid[i]={index=r.index,id=r.id}end
        log('MC204_AUDIT '..stage);return counts
    end
    function B:finishGrid(env)
        self.grid204={};self.dirty=true;self.view=nil;self.gridSignature=nil
        return true
    end
    function B:bookRows()
        local v=self.view
        if not v then return {}end
        local b=v.recipeRank
        if not b or b.size~=self.size then
            local stock={}
            
            for i=0,v.sizes[0]-1 do local e=v.slots[0][i]
                if e.id and not v.claims204[i] then stock[e.id]=(stock[e.id]or 0)+e.count end
            end
            b=bookPlanner.rank(self.size,stock);b.size=self.size;b.stock=stock;v.recipeRank=b
        end
        local q=(self.bookSearch or''):lower()
        if q==''then return b.rows end
        if b.query==q then return b.filtered end
        local list={}
        for _,r in ipairs(b.rows)do
            if r.result:lower():find(q,1,true)or self:label(r.result):lower():find(q,1,true)then list[#list+1]=r end
        end
        b.query=q;b.filtered=list
        return list
    end
    function B:fillRecipe(env,recipe)
        if self.creative or self.mode or not self.recipeBook then return end
        if self.carry then log('MC21_BOOK_FILL_SKIPPED carried_stack');return end
        local grid=self:grid(env);for _,e in ipairs(grid)do if e.id then log('MC21_BOOK_FILL_SKIPPED occupied_grid');return end end
        local common=N:container(env,0);local stock,sources={},{}
        if not valid(common) or not self.view or self.view.sizes[0]~=common:Num()then
            self.dirty=true;return
        end
        for i=0,common:Num()-1 do
            local slot=common:Get(i);local id=N:id(slot)
            if id then
                local n=slot:GetStackCount()
                stock[id]=(stock[id]or 0)+n
                sources[id]=sources[id]or{}
                sources[id][#sources[id]+1]={slot=slot,index=i,n=n}
            end
        end
        local requirements,missing=bookPlanner.plan(recipe,self.size,stock)
        if not requirements then
            self.dirty=true;self:refresh(env);log('MC21_BOOK_FILL_SKIPPED missing_ingredient recipe='..recipe.id..' need='..tostring(missing));return
        end
        local used,plan={},{}
        local free={}
        for i=0,common:Num()-1 do if not N:id(common:Get(i))then free[#free+1]=i end end
        for _,r in ipairs(requirements)do local source
            for _,s in ipairs(sources[r.id])do if s.n>(used[s.index]or 0)then source=s;break end end
            if not source then log('MC21_BOOK_FILL_SKIPPED missing_ingredient recipe='..recipe.id);return end
            local dest=table.remove(free)
            if not dest then log('MC204_BOOK_NEEDS_FREE_STACK');return end
            used[source.index]=(used[source.index]or 0)+1
            plan[#plan+1]={id=r.id,source=source.index,dest=dest,to=common:Get(dest),cell=r.index}
        end
        for _,p in ipairs(plan)do if not valid(p.to)or N:id(p.to)then self.dirty=true;self:refresh(env);return end end
        local before=ctx.config.recipeAudit and self:auditInventory('before_autofill')
        self.bookSelection=nil
        for _,p in ipairs(plan)do
            
            if not valid(common)or common:Num()~=self.view.sizes[0]then self.dirty=true;return end
            local from,to=common:Get(p.source),common:Get(p.dest)
            if not valid(to)or N:id(from)~=p.id or from:GetStackCount()<1 or N:id(to)
                or not N:move(env,from,to,1)or N:id(to)~=p.id or to:GetStackCount()~=1 then
                self.dirty=true;self:refresh(env);log('MC21_BOOK_FILL_SKIPPED native_move_rejected');return
            end
            self.grid204[p.cell]={index=p.dest,id=p.id}
        end
        self.bookSelection=recipe
        if before then local after=self:auditInventory('after_autofill');for id,count in pairs(before)do assert(after[id]==count,'Autofill lost '..id)end end
        self.dirty=true;self:refresh(env);log('MC21_BOOK_FILLED recipe='..recipe.id..' result='..recipe.result)
    end
    function B:paintFurnace146()
        local e=C():entity(self.entityKey);if not e then return end
            nodes.BurnStatus:SetVisibility(1)
            local flame=math.max(.001,math.min(1,e.burn/math.max(1,e.fuelTime)));local arrow=math.max(.001,math.min(1,e.cook/10))
            local u=self.uiUnit or 3;nodes.FlameClip.Slot:SetSize({X=14*u,Y=14*u*flame});if self.uiUnit then nodes.FlameClip.Slot:SetPosition({X=(56-88)*u,Y=(50-83-14*flame)*u})end;nodes.FlameFill:SetRenderTransformPivot({X=0,Y=1});nodes.FlameFill:SetRenderScale({X=1,Y=1/flame})
            nodes.CookArrowClip.Slot:SetSize({X=24*u*arrow,Y=16*u});nodes.CookArrowFill:SetRenderTransformPivot({X=0,Y=0});nodes.CookArrowFill:SetRenderScale({X=1/arrow,Y=1})end
    function B:pollFurnace146(env)
        local progress,commit=C():poll146(self.entityKey,env,false)
        if commit then self.dirty=true
        elseif progress and not self.dirty and not self.visualDirty then self:paintFurnace146()end
    end
    local function capacity216(spec,entry)
        if not ctx.uiKit or not B.uiUnit then return end
        local key='Capacity216_'..spec.name
        local cover=nodes[key]
        local reserved=spec.kind=='main'
        if entry and entry.blocked216 then
            if not valid(cover)then
                cover=ctx.uiKit:makeNode(nodes,key,'Image')
                cover.Slot:SetZOrder(21)
            end
            ctx.uiKit:position(cover,spec.x-1,spec.y-1,18,18,B.uiUnit)
            ctx.uiKit:fill(cover,reserved and '555555' or 'C6C6C6')
            cover:SetVisibility(3)
        elseif valid(cover)then cover:SetVisibility(1)end
    end

    local function oreHints312(self)
        local kit,u=ctx.uiKit,self.uiUnit
        local rows=C():oreHints312(self.entityKey)
        local prev=nodes.oreRows312 or 0
        nodes.oreRows312=#rows
        local box=nodes.OreHintBox312
        if #rows>0 then
            box=kit:makeNode(nodes,'OreHintBox312','Image')
            kit:fill(box,'202020',.93);kit:position(box,-158,-68,67,#rows*17+3,u)
            box.Slot:SetZOrder(4);box:SetVisibility(3)
        elseif valid(box)then box:SetVisibility(1)end
        for j=1,math.max(prev,#rows)do
            local r=rows[j];local key='OreHint312_'..j
            local y=-66+(j-1)*17
            local arrow=nodes[key..'Arrow']
            if r then
                arrow=kit:makeNode(nodes,key..'Arrow','TextBlock')
                kit:position(arrow,-113,y+2,8,11,u);kit:textStyle(arrow,u,false)
                text(arrow,'>');arrow.Slot:SetZOrder(6);arrow:SetVisibility(3)
            elseif valid(arrow)then arrow:SetVisibility(1)end
            for i=1,4 do
                local id,num
                if r and i==4 then id,num=r.result,r.count
                elseif r then id,num=r.parts[i*2-1],r.parts[i*2]end
                local a,b=key..'Item'..i,key..'N'..i
                if id then
                    local x=i==4 and -106 or -156+(i-1)*14
                    local icon=kit:makeNode(nodes,a,'Image')
                    kit:position(icon,x,y,13,13,u);icon.Slot:SetZOrder(5);image(icon,id)
                    local label=kit:makeNode(nodes,b,'TextBlock')
                    kit:position(label,x,y+6,13,9,u);kit:textStyle(label,u,false)
                    label:SetJustification(2);label.Slot:SetZOrder(6)
                    text(label,num>1 and num or '');label:SetVisibility(3)
                else
                    if valid(nodes[a])then image(nodes[a],nil)end
                    if valid(nodes[b])then nodes[b]:SetVisibility(1)end
                end
            end
        end
    end

    function B:refresh(env)
        self.catalogPaintNext=nil
        if not self.open then return end
        if self.creative and not self:creativeAllowed()then self.creative=false;if self.carry and self.carry.kind=='creative'then self.carry=nil end end
        local guiScale,unit312,dpi,viewport=ctx.uiKit:metrics(env)
        local layoutSignature=tostring(self.mode)..':'..self.size..':'..tostring(self.creative)..':'..tostring(self.storageSize)..':'..tostring(ctx.config.gui_scale)..':'..viewport.X..':'..viewport.Y..':'..dpi
        if ctx.uiKit and nodes.layoutSignature61~=layoutSignature then
            if self.mode=='Furnace'then oreNodes312(ctx.uiKit,nodes,unit312)end
            ctx.uiKit:container(nodes,self,env);nodes.layoutSignature61=layoutSignature
        end
        
        self.uiUnit=nodes.containerUnit61 or self.uiUnit
        self.layoutSignature=layoutSignature
        self.drawerShift67=0
        if not self.mode and self.size==2 and not self.creative then local fitted;fitted,self.drawerShift67=ctx.uiKit.inventoryFit67(viewport.X,viewport.Y,guiScale,ctx.UE.drawer67Open);nodes.inventoryUnit67=self.uiUnit end
        ctx.UE.drawer67Shift=self.drawerShift67
        widget:SetRenderTranslation({X=self.drawerShift67*(self.uiUnit or 1),Y=0})
        local dim=nodes.Dim or nodes.Background
        if valid(dim)then dim:SetRenderTranslation({X=-self.drawerShift67*(self.uiUnit or 1),Y=0})end
        local started=os.clock();self:prepareView(env);local s60={view=os.clock()}
        local grid=self.mode and{}or self:grid(env);local signature={tostring(self.size),self.bookSelection and self.bookSelection.id or''}
        for _,e in ipairs(grid)do signature[#signature+1]=(e.id or '')..':'..(e.count or 0)end
        signature=table.concat(signature,'|')
        if signature~=self.gridSignature then
            if self.mode then self.output,self.used,self.maximum=nil,nil,0 else self.output,self.used,self.maximum=match(grid,self.size,self.bookSelection)end
            self.gridSignature=signature end
        s60.grid=os.clock()
        for _,spec in ipairs(self:layout().slots)do
            if self.creative and spec.kind=='main' then

                capacity216(spec,nil)
                local item=self.filtered[(self.catalogRow or 0)*9+spec.index]
                image(nodes[spec.name..'Icon'],item and item.id)
                if not nodes.creativeCatalog then
                    for _,suffix in ipairs({'Durability','DurabilityBG'})do
                        local bar=nodes[spec.name..suffix]
                        if valid(bar)then bar:SetVisibility(1)end
                    end
                    local line=nodes['Enchant29_'..spec.name]
                    if valid(line)then line:SetVisibility(1)end
                end
                goto nextPaintSlot
            end
            local entry=self:entry(env,spec);image(nodes[spec.name..'Icon'],entry.id)
            if spec.kind=='main'or spec.kind=='external'then capacity216(spec,entry)end
            text(nodes[spec.name..'Count'],entry.count and entry.count>1 and entry.count or'')
            if ctx.uiKit then ctx.uiKit:durability(nodes,spec,entry,self)end
            if ctx.uiKit and self.enchant then
                local row=valid(entry.slot)and self.enchant:item(entry.slot)
                local key='Enchant29_'..spec.name;local line=nodes[key]
                if row and row.enchant then
                    line=ctx.uiKit:makeNode(nodes,key,'Image');ctx.uiKit:fill(line,'A873CF');ctx.uiKit:position(line,spec.x,spec.y,16,1,self.uiUnit);line.Slot:SetZOrder(19);line:SetRenderOpacity(.65);line:SetVisibility(3)
                elseif valid(line)then line:SetVisibility(1)end
            end
            ::nextPaintSlot::
        end
        s60.slots=os.clock()
        text(nodes.Page,(self.page+1)..'/'..math.max(1,math.ceil((self.creative and #self.filtered or #self:prepareView(env).mainQ3)/self:pageSize())))
        if valid(nodes.StoragePage)then text(nodes.StoragePage,'Storage '..(self.storagePage+1)..'/'..math.max(1,math.ceil(N.containers.external:Num()/self.storageSize)))end
        if valid(nodes.Defense)then text(nodes.Defense,'Defense '..env.player.CharacterParameterComponent:GetDefense())end
        if valid(nodes.CreativeLabel)then text(nodes.CreativeLabel,self.creative and'Inventory'or'Creative');nodes.CreativeSearch:SetVisibility(self.creative and 0 or 1)end
        if valid(nodes.Title)and not self.mode then nodes.Title:SetVisibility(self.creative and 1 or 3)end
        if self.mode=='Furnace'then self:paintFurnace146();oreHints312(self)end
        local hand=self.carry;image(nodes.LiftIcon,hand and hand.id);text(nodes.LiftCount,hand and hand.count or'')
        if valid(nativeRoot)and nativeRoot:IsActivated()and nativeRoot:GetRenderOpacity()~=0 then nativeRoot:SetRenderOpacity(0)end
        s60.misc=os.clock()
        if ctx.uiKit and ctx.uiKit.recipeBook and not self.mode and not self.creative then ctx.uiKit:recipeBook(nodes,env,self)end
        if self.creative and ctx.uiKit.recipeDrawer then ctx.uiKit:recipeDrawer(nodes,env,self,false)end
        s60.recipe=os.clock()
        self:catalogChrome()
        if ctx.uiKit.catalogPaint then ctx.uiKit:catalogPaint(nodes,self,env)end
        s60.catalog=os.clock()
        if UE.creativeUI then if not self.mode then UE.creativeUI:paint(nodes,env,'inventory',self.uiUnit,self:layout(),self)else UE.creativeUI:hide(nodes)end end
        local now60=os.clock();log(string.format('MC_INV_REFRESH_MS %.3f',(now60-started)*1000))
        
        if now60-started>.008 and now60>=(self.splitAt60 or 0)then self.splitAt60=now60+1
            local function ms(a,b)return(b-a)*1000 end
            log(string.format('MC60_REFRESH_SPLIT view=%.1f grid=%.1f slots=%.1f misc=%.1f recipe=%.1f catalog=%.1f creative=%.1f',ms(started,s60.view),ms(s60.view,s60.grid),ms(s60.grid,s60.slots),ms(s60.slots,s60.misc),ms(s60.misc,s60.recipe),ms(s60.recipe,s60.catalog),ms(s60.catalog,now60)))end
    end
    function B:queueCatalogRows()
        self.catalogPending={};self.catalogPaintRow=self.catalogRow or 0
        self.catalogSettleAt=os.clock()+.06;self.catalogQueuedAt=os.clock()

        for i=1,45 do
            local e=self.filtered[self.catalogPaintRow*9+i];local id=e and e.id
            if not id or(ctx.uiKit.catalogAtlasHas and ctx.uiKit:catalogAtlasHas(id))or self:cachedIcon(id)then image(nodes['Main'..i..'Icon'],id)
            else local n=nodes['Main'..i..'Icon'];n:SetVisibility(1);images[n:GetAddress()]=nil;self.catalogPending[#self.catalogPending+1]=i end
        end
        self.catalogPaintNext=#self.catalogPending>0 and 1 or nil
        if ctx.uiKit.catalogScroll then ctx.uiKit:catalogScroll(nodes,self)end
        if not self.catalogPaintNext then log('MC_OWNER_CATALOG_READY row='..self.catalogPaintRow..' cold=0 elapsed_ms='..string.format('%.3f',(os.clock()-self.catalogQueuedAt)*1000))end
    end
    function B:paintCatalogRows(env)
        if not self.catalogPaintNext then return end
        if not self.open or not self.creative then self.catalogPaintNext=nil;return end
        if os.clock()<(self.catalogSettleAt or 0)then return end
        local begun=os.clock();local done=0
        repeat
            local nextIndex=self.catalogPaintNext;local i=self.catalogPending[nextIndex];local e=self.filtered[(self.catalogRow or 0)*9+i]
            image(nodes['Main'..i..'Icon'],e and e.id)
            self.catalogPaintNext=nextIndex<#self.catalogPending and nextIndex+1 or nil;done=done+1
        until not self.catalogPaintNext or done>=6 or(os.clock()-begun)>=.002
        if not self.catalogPaintNext then log('MC_OWNER_CATALOG_READY row='..(self.catalogRow or 0)..' cold='..#self.catalogPending..' elapsed_ms='..string.format('%.3f',(os.clock()-(self.catalogQueuedAt or begun))*1000))end
    end
    function B:mouse(env)
        local library=UE.Object('/Script/UMG.Default__WidgetLayoutLibrary')
        env=env or ctx.active();local point=library:GetMousePositionOnViewport(env.player)
        local size=library:GetViewportSize(env.player);local scale=library:GetViewportScale(env.player)
        
        local x,y=point.X-size.X/(2*scale),point.Y-size.Y/(2*scale)
        local factor=self.open and self.uiUnit or(ctx.phaseD().open and ctx.phaseD().uiFactor)or 1;return x/factor-(self.open and(self.drawerShift67 or 0)or 0),y/factor-(not self.open and(ctx.phaseD().uiOffset46 or 0)*3 or 0)
    end
    function B:hover(env,force)
        if self.party234 and self.party234.open then self.hovered=nil;return end
        if self.enchantPanel and self.enchantPanel.open then ctx.uiKit:hideTooltip(nodes);self.hovered=nil;return end
        local x,y=self:mouse(env)
        if UE.creativeUI then
            UE.creativeUI:hover(nodes,x,y)
            if UE.creativeUI.pending then ctx.uiKit:hideTooltip(nodes);self.hovered=nil;return end
        end
        if not force and self.mouseX==x and self.mouseY==y then return end
        self.mouseX,self.mouseY=x,y;self.hovered=nil
        for _,spec in ipairs(self:layout().slots)do
            local size=self.uiUnit and 16 or 48;if x>=spec.x and x<spec.x+size and y>=spec.y and y<spec.y+size then self.hovered=spec;break end
        end
        if ctx.uiKit.catalogHover and ctx.uiKit:catalogHover(nodes,self,x,y)then self.hovered=nil;return end
        local entry=self.hovered and self:entry(env,self.hovered)
        if entry and entry.blocked216 then self.hovered=nil;entry=nil end
        if entry and self.hovered then entry.exclude={x=self.hovered.x,y=self.hovered.y,w=16,h=16}end
        if self.recipeBook then for _,p in ipairs(self.bookSlots or{})do if x>=p.x and x<p.x+24 and y>=p.y and y<p.y+24 then
            entry={id=p.recipe.result,count=p.recipe.count,recipe=p.recipe}
            local b=self.view and self.view.recipeRank
            if b then entry.recipeNeed=b.needs[p.recipe];entry.recipeStock=b.stock end
            break
        end end end
        if ctx.uiKit then ctx.uiKit:tooltip(nodes,entry,entry and entry.id and self:label(entry.id)or'',x,y,self.uiUnit)end
        nodes.TooltipBox:SetVisibility(1)
        if ctx.uiKit and ctx.uiKit.navHover then ctx.uiKit:navHover(nodes,env,x,y)end
        local u=self.uiUnit or 1
        if not ctx.uiKit and entry and entry.id then text(nodes.Tooltip,self:label(entry.id));nodes.TooltipBox.Slot:SetPosition({X=(x+14)*u,Y=(y-48)*u})end
        nodes.LiftIcon.Slot:SetPosition({X=(x-(self.uiUnit and 8 or 24))*u,Y=(y-(self.uiUnit and 8 or 24))*u});nodes.LiftCount.Slot:SetPosition({X=(x-(self.uiUnit and 8 or 24))*u,Y=(y+2)*u})
        if ctx.uiKit and valid(nodes.GuiHover)then nodes.GuiHover:SetVisibility(self.hovered and 3 or 1);if self.hovered then ctx.uiKit:position(nodes.GuiHover,self.hovered.x,self.hovered.y,16,16,u);nodes.GuiHover:SetColorAndOpacity({R=1,G=1,B=1,A=.5})end end
    end
    function B:quickMove(env,spec,entry)
        if spec.kind=='craft' then self.grid204[spec.index]=nil;self.dirty=true;return end
        if valid(N.containers.external)then
            local target=entry.kind=='external'and N:container(env,0)or N.containers.external
            local remaining=entry.count;local data=self:data(entry.id);local limit=valid(data)and data.MaxStackCount or 64

            local last=target:Num()-1
            for pass=1,2 do for i=0,last do local s=target:Get(i);local id=N:id(s)
                if not sameSlot(N:slotId(entry.slot),N:slotId(s))and((pass==1 and id==entry.id)or(pass==2 and not id))then
                    local n=math.min(remaining,math.max(0,limit-(id and s:GetStackCount()or 0)))
                    if n>0 and N:move(env,entry.slot,s,n)then remaining=remaining-n;if remaining==0 then return end end
                end
            end end;log('MC_G_CHEST_QUICK_REMAIN count='..remaining);return
        end
        if self.mode=='Chest'and entry.kind~='entity'then
            local chest=C():entity(self.entityKey);if not chest or not C():canStore(entry.id)then return end
            local hand={id=entry.id,count=entry.count,slot=entry.slot,kind=entry.kind,index=entry.index}
            for pass=1,2 do for i,slot in ipairs(chest.slots)do
                if(pass==1 and slot and slot.id==hand.id)or(pass==2 and not slot)then
                    local result=C():transfer(env,hand,{kind='entity',key=self.entityKey,index=i},false)
                    if result=='cancel'then self.dirty=true;return end
                end
            end end
            self.dirty=true;return
        end
        if entry.kind=='catalog'then if self:creativeAllowed()then C():grantInto(env,entry.id,C():stack(entry.id));self.dirty=true end;return end
        if entry.kind=='entity'then
            C():withdraw147(env,entry);self.dirty=true;return end
        if spec.kind=='bar'then self.bindings[spec.index]='empty';self:saveBindings();self.dirty=true;return end
        if spec.kind=='main'and entry.id then
            for i=1,9 do if self:hotbar(env,i).id==entry.id then return end end
            self:assign(ctx.phaseA.selected,entry.id);return
        end
        local common=N:container(env,0)
        local first,last=0,common:Num()-1
        for i=first,last do local target=common:Get(i)
            if target:IsEmpty()and not sameSlot(N:slotId(entry.slot),N:slotId(target))then
                N:move(env,entry.slot,target,entry.slot:GetStackCount())
                return
            end
        end
        log('MC_QUICK_MOVE_REJECT no_empty_target')
    end
    function B:validateCarry(env)
        local hand=self.carry;if not hand then return end
        if hand.kind=='creative'then if not self:creativeAllowed()then self.carry=nil end;return end
        if hand.kind=='entity'then local e=C():entity(hand.key);local slot=e and e.slots[hand.index]
            if not slot or slot.id~=hand.id then self.carry=nil else hand.count=math.min(hand.count,slot.count)end;return end
        local c=N:container(env,hand.kind);local s=c:Get(hand.index)
        if N:id(s)~=hand.id then self.carry=nil;return end
        hand.count=math.min(hand.count,s:GetStackCount());hand.slot=s
        if hand.count<=0 then self.carry=nil end
    end

    function B:destination204(env,spec,entry,right)
        self:validateCarry(env)
        local hand=self.carry
        if not hand then return end
        local v=self:prepareView(env)
        local common=N:container(env,0)
        local n=v.sizes[0]
        if common:Num()~=n then self.dirty=true;return end
        if spec.kind~='craft'or self.mode or spec.index>self.size*self.size then return end
        if hand.kind==0 and not right and hand.slot:GetStackCount()==hand.count then
            local source=v.claims204[hand.index]
            if source then self.grid204[source]=nil end
            self.grid204[spec.index]={index=hand.index,id=hand.id}
            if hand.bar then self.bindings[hand.bar]='empty';self:saveBindings()end
            self.carry=nil;self.dirty=true;return
        end
        
        for i=n-1,0,-1 do
            local dest=common:Get(i)
            if valid(dest)and not v.slots[0][i].id and not N:id(dest)then
                local id=hand.id
                self:placeCarry(env,{kind=0,index=i,slot=dest,count=0},right)
                if N:id(dest)==id then
                    self.grid204[spec.index]={index=i,id=id}
                end
                self.dirty=true;return
            end
        end
        log('MC204_NO_FREE_STACK')
    end

    function B:placeCarry(env,entry,right)
        self:validateCarry(env);local hand=self.carry;if not hand then return end
        if hand.kind=='creative'or hand.kind=='entity'or entry.kind=='entity'then
            local result=C():transfer(env,hand,entry,right);if result=='cancel'then self.carry=nil end;self.dirty=true;return end
        if hand.kind==entry.kind and hand.index==entry.index then self.carry=nil;return end
        local targetId=N:id(entry.slot);local targetCount=targetId and entry.slot:GetStackCount()or 0
        local function accepts(kind,index,id)
            if kind==4 then return N:inventory(env):CanEquip(index,UE.FindOrAddFName(id))end
            local data=self:data(id)
            if kind==3 then return valid(data)and data.TypeA==1 and index<N:inventory(env):GetUnlockedWeaponSlotNum()end
            if kind==5 then return valid(data)and(data.TypeA==8 or data.TypeA==6)end
            return kind==0 or kind=='external'
        end
        if not accepts(entry.kind,entry.index,hand.id)then log('MC_CARRY_REJECT incompatible_destination');return end
        if targetId and targetId~=hand.id then
            if right or hand.count~=hand.slot:GetStackCount()then log('MC_CARRY_REJECT partial_stack_swap');return end
            if not accepts(hand.kind,hand.index,targetId)then log('MC_CARRY_REJECT incompatible_reverse_slot');return end
            local common=N:container(env,0);local temp
            for i=0,common:Num()-1 do local s=common:Get(i)
                if s:IsEmpty()and not sameSlot(N:slotId(s),N:slotId(entry.slot))then temp=s;break end
            end
            if not temp and hand.kind==0 and entry.kind==0 then

                local a,b
                for i,index in ipairs(self.order204)do
                    if index==hand.index then a=i elseif index==entry.index then b=i end
                end
                if not a or not b then return end
                local claims=self:prepareView(env).claims204
                local claim,other=claims[hand.index],claims[entry.index]
                if other then self.grid204[other]={index=hand.index,id=hand.id}end
                if hand.bar then
                    self.bindings[hand.bar]=targetId
                    self.pin204[hand.bar]={kind=0,index=entry.index}
                    self:saveBindings()
                elseif claim then self.grid204[claim]={index=entry.index,id=targetId}end
                self.order204[a],self.order204[b]=self.order204[b],self.order204[a]
                if self.saveOrder204 then self:saveOrder204()end
                self.carry=nil;self.dirty=true;return
            end
            if not temp then log('MC_CARRY_REJECT swap_needs_empty_slot');return end
            if not N:move(env,entry.slot,temp,targetCount)then return end
            if not N:move(env,hand.slot,entry.slot,hand.count)then N:move(env,temp,entry.slot,targetCount);return end
            if not N:move(env,temp,hand.slot,targetCount)then
                self.carry=nil;log('MC_NATIVE_SWAP_REJECT reverse_item_preserved_in_main');return
            end
            self.carry={id=targetId,count=targetCount,slot=hand.slot,kind=hand.kind,index=hand.index}
            log('MC_NATIVE_SWAP via_empty_temp=true');return
        end
        local d=self:data(hand.id);local limit=valid(d)and d.MaxStackCount or 64
        local num=math.min(right and 1 or hand.count,math.max(0,limit-targetCount))
        if num>0 and N:move(env,hand.slot,entry.slot,num)then hand.count=hand.count-num;if hand.count==0 then
            if hand.bar then self.bindings[hand.bar]='empty';self:saveBindings()end
            self.carry=nil
        end end
    end
    
    function B:outsideInventory(x,y)
        if self.mode=='Furnace' and (nodes.oreRows312 or 0)>0 and x>=-158 and x<-88
            and y>=-68 and y< -65+nodes.oreRows312*17 then return false end
        local function inside(r)
            if not r then return false end
            local a,b,w,h=r.x or r[1],r.y or r[2],r.w or r[3],r.h or r[4]
            return a and b and w and h and x>=a and x<a+w and y>=b and y<b+h
        end
        local l=self:layout()
        if inside({-l.width/2,-l.height/2,l.width,l.height})then return false end
        for _,key in ipairs({'prev','next','creative','storagePrev','storageNext'})do if inside(l[key])then return false end end
        for _,key in ipairs({'cmModeBox','cmCatalogBox','cmSpeedBox'})do if inside(nodes[key])then return false end end
        for _,key in ipairs({'navRects','buttons67'})do for _,r in ipairs(nodes[key]or{})do if inside(r)then return false end end end
        if self.creative then for _,r in ipairs(self.tabBoxes or{})do if inside(r)then return false end end end
        if self.recipeBook and inside({-177,-82,84,164})then return false end
        local character=ctx.uiKit and ctx.uiKit.character67
        if not self.mode and not self.creative and self.size==2 and character and(character.open or character.accessories)and inside({96,-83,188,188})then return false end
        return true
    end
    function B:dropCarry(env,right)
        self:validateCarry(env);local hand=self.carry;if not hand then return false end
        local num=right and 1 or hand.count

        if hand.kind=='creative'or hand.kind=='entity'then
            local common=N:container(env,0);local target,index
            local data=self:data(hand.id);local limit=valid(data)and data.MaxStackCount or 64
            for i=0,common:Num()-1 do local s=common:Get(i);local id=N:id(s)
                if not id or(id==hand.id and s:GetStackCount()+num<=limit)then target,index=s,i;break end
            end
            if not target then log('MC_INVENTORY_DROP_REJECT native_inventory_full');return false end
            local id,remaining=hand.id,hand.count-num
            local result=C():transfer(env,hand,{slot=target,kind=0,index=index,id=N:id(target)},right)
            if not result then return false end
            local nativeHand={id=id,count=num,slot=target,kind=0,index=index}
            self.carry=nativeHand
            if not N:drop(env,target,num)then self.dirty=true;return false end
            if remaining>0 then hand.count=remaining;self.carry=hand else self.carry=nil end
        else
            if not valid(hand.slot)or not N:drop(env,hand.slot,num)then return false end
            hand.count=hand.count-num;if hand.count==0 then self.carry=nil end
        end
        self.dragCarry24=nil;self.dirty=true;ctx.phaseA.inventoryDirty=true
        log('MC_INVENTORY_WORLD_DROP id='..hand.id..' count='..num..' source='..tostring(hand.kind));return true
    end
    function B:releaseCarry(env)
        local drag=self.dragCarry24;if not drag then return end
        local down=env.controller:IsInputKeyDown({KeyName=UE.FindOrAddFName('LeftMouseButton')})
        if down then drag.down=true;return end
        self.dragCarry24=nil
        if not drag.down or self.carry~=drag.hand or(UE.creativeUI and UE.creativeUI.pending)then return end
        local x,y=self:mouse(env);if(x-drag.x)^2+(y-drag.y)^2<16 then return end
        if self.creative then local r=dofile(ctx.base..'/creative_layout.lua').delete
            if x>=r[1]and x<r[1]+r[3]and y>=r[2]and y<r[2]+r[4]then self:deleteCatalogCarry(env);self:refresh(env);return end
        end
        if self:outsideInventory(x,y)then self:dropCarry(env,false);self:refresh(env);return end
        self:validateCarry(env);if self.carry~=drag.hand then return end
        self:hover(env,true)
        local spec=self.hovered
        if not spec or spec.kind=='result'or (self.creative and spec.kind=='main')then return end
        if drag.kind==spec.kind and drag.index==spec.index then return end
        self:interactEntry(env,spec,self:entry(env,spec),false,false)
    end
    function B:click(right,shiftOverride)
        if self.admitting58 then return end
        if not self.open then return end
        local shift=shiftOverride==true
        local env=ctx.active();local x,y=self:mouse(env)
        if self.party234 and self.party234.open then self.party234:safe(self.party234.handle,env,x,y,right);return end
        if self.enchantPanel and self.enchantPanel:click(env,x,y,right)then return end
        if UE.creativeUI and UE.creativeUI:click(nodes,env,'inventory',x,y,right,self)then self:refresh(env);return end
        self:validateCarry(env);self:hover(env,true)
        if ctx.config.task20_ui then ctx.uiKit:hideTooltip(nodes)end
        if ctx.uiKit and not self.mode and self.size==2 then local nav=ctx.uiKit:navAt(nodes,x,y);if nav then if nav.kind~='Inventory'then local at=os.clock();self:close('transfer');ctx.phaseD():navigate46(nav.kind);log(string.format('MC51_TAB_VISIBLE kind=%s latency_ms=%.3f frame=%d',nav.kind,(os.clock()-at)*1000,Timers.frameCounter))end;return end end
        if ctx.uiKit and not self.mode and not self.creative and self.size==2 and ctx.uiKit.character67 and ctx.uiKit.character67:click(env,x,y,self)then return end
        if not ctx.config.task20_ui or not self.hovered then C():play('ui.button.click',env.player:K2_GetActorLocation(),.2)end
        local layout=self:layout()
        if self.recipeBook and not self.mode then
            if x>=-173 and x<-97 and y>=-61 and y<-47 then ctx.uiKit:focusField(env,nodes.CreativeSearch);return end
            if y>=65 and y<81 and x>=-177 and x<-93 then self.bookPage=math.max(0,math.min(math.ceil(#self:bookRows()/12)-1,(self.bookPage or 0)+(x<-135 and-1 or 1)));self:refresh(env);return end
            for _,p in ipairs(self.bookSlots or{})do if x>=p.x and x<p.x+24 and y>=p.y and y<p.y+24 then self:fillRecipe(env,p.recipe);return end end
        end
        if self.creative and ctx.uiKit.catalogClick and ctx.uiKit:catalogClick(nodes,self,env,x,y,right,shift)then return end
        if self.creative and ctx.uiKit and(self.category or'search')=='search'and x>=82-layout.width/2 and x<162-layout.width/2 and y>=6-layout.height/2 and y<18-layout.height/2 then ctx.uiKit:focusField(env,nodes.CreativeSearch);return end
        if ctx.uiKit:editing()then ctx.uiKit:clearField()end
        if self.creative and self.tabBoxes then for _,b in ipairs(self.tabBoxes)do if x>=b[1]and x<b[1]+b[3]and y>=b[2]and y<b[2]+b[4]then
            if b[5]=='inventory'then self.creative=false else self.category=b[5];self.page=0;self.filtered=self:catalog(self.search)end;self:refresh(env);log('MC_J_CREATIVE_TAB '..b[5]);return end end end
        for key,delta in pairs({storagePrev=-1,storageNext=1})do local box=layout[key];if box and x>=box[1]and x<box[1]+box[3]and y>=box[2]and y<box[2]+box[4]then self.storagePage=math.max(0,math.min(math.ceil(N.containers.external:Num()/self.storageSize)-1,self.storagePage+delta));self:refresh(env);return end end
        local cb=layout.creative
        if cb and not self.mode and x>=cb[1]and x<cb[1]+cb[3]and y>=cb[2]and y<cb[2]+cb[4]then
            if not self.mode and not shift then self.creative=false;self.recipeBook=not self.recipeBook;self.bookSearch='';self.bookPage=0;nodes.CreativeSearch:SetText(UE.GetKismetTextLibrary():Conv_StringToText(''));self:refresh(env);log('MC21_RECIPE_BOOK size='..self.size..' recipes='..#self:bookRows());return end
            self:toggleCatalog(env);return end
        for key,delta in pairs({prev=-1,next=1})do local box=layout[key]
            if x>=box[1]and x<box[1]+box[3]and y>=box[2]and y<box[2]+box[4]then
                self.page=math.max(0,math.min(math.ceil((self.creative and #self.filtered or #self:prepareView(env).mainQ3)/self:pageSize())-1,self.page+delta));self:refresh(env);return
            end
        end
        local spec=self.hovered;if not spec then
            if self.carry and self:outsideInventory(x,y)then self:dropCarry(env,right);self:refresh(env)end
            return
        end
        if self.creative and spec.kind=='main'and self.catalogPaintNext then
            local n=nodes[spec.name..'Icon'];local e=self.filtered[(self.catalogRow or 0)*9+spec.index]
            if e and images[n:GetAddress()]~=('catalog:'..e.id)then return end
        end
        local carried=self.carry
        local entry=self:entry(env,spec)
        if right and not shift and not carried and entry and entry.kind==0 and valid(entry.slot)and self.party234 and self.party234:offer(env,entry,spec,nodes,self.uiUnit)then return end
        if right and not shift and not carried and entry and entry.kind==0 and valid(entry.slot)and self.enchant.books[entry.id]then
            self.enchantPanel:show(env,entry,nodes,self.uiUnit);ctx.uiKit:hideTooltip(nodes);return
        end
        self:interactEntry(env,spec,entry,right,shift)
        if not right and not shift and not carried and self.carry then
            self.dragCarry24={hand=self.carry,kind=spec.kind,index=spec.index,x=x,y=y,down=env.controller:IsInputKeyDown({KeyName=UE.FindOrAddFName('LeftMouseButton')})}
        end
    end
    
    function B:deleteCatalogCarry(env)
        if not self.creative or not self:creativeAllowed()then return false end
        self:validateCarry(env);local hand=self.carry;if not hand then return false end
        if hand.kind~='creative'then
            if type(hand.kind)~='number'or not valid(hand.slot)then return false end
            N:dispose(env,hand.slot,hand.count)
        end
        log('MCVB_CREATIVE_DELETE id='..hand.id..' count='..hand.count..' source='..tostring(hand.kind))
        self.carry=nil;self.dirty=true;ctx.phaseA.inventoryDirty=true;return true
    end

    function B:creativeBar205(env,id,want)
        if not self:creativeAllowed()then return false end
        local kit=ctx.uiKit
        local function notice(full)
            local now=os.clock()
            if kit and kit.notify and now>=(self.notice205 or 0)then
                self.notice205=now+1.5
                local ko=UE.language57 and UE.language57.lang=='ko'
                kit:notify(ko and (full and '인벤토리 가득 참'or'아이템 추가 실패')or
                    (full and 'Inventory full'or'Item unavailable'),
                    ko and (full and '가방 한 칸을 비우세요'or'아이템을 확인하세요')or
                    (full and 'Free one bag slot'or'Check this item'))
            end
        end
        local def=self:data(id)
        if not valid(def)or not want or want<1 then notice(false);return false end
        local common=N:container(env,0)
        local room=0
        for j=0,common:Num()-1 do
            local s=common:Get(j)
            if valid(s)then
                local old=N:id(s)
                if not old then room=room+def.MaxStackCount
                elseif old==id then room=room+math.max(0,def.MaxStackCount-s:GetStackCount())end
                if room>=want then break end
            end
        end
        self.dirty=true
        if room>0 then
            local ok,moved=C():grantInto(env,id,math.min(room,want))
            if ok or (moved or 0)>0 then return true end
        end
        
        local view=self:prepareView(env)
        for _,kind in ipairs({0,3,5})do
            for j=0,view.sizes[kind]-1 do
                if view.slots[kind][j].id==id and (kind~=0 or not view.claims204[j])then return true end
            end
        end
        notice(room==0);return false
    end

    function B:interactEntry(env,spec,entry,right,shift)
        if entry.blocked216 then return end
        if(entry.kind=='catalog'or(self.carry and self.carry.kind=='creative'))and not self:creativeAllowed()then self.carry=nil;log('MCCM_CATALOG_REJECT survival');return end
        if spec.kind=='result'then self:craft(shift);return end
        local hand=self.carry
        if spec.kind=='bar'and hand then
            if hand.kind=='external'then self:quickMove(env,{kind='external'},hand);self.dirty=true;self:validateCarry(env);if N:count(env,hand.id)==0 then return end end
            if hand.kind=='creative'then if not self:creativeBar205(env,hand.id,right and 1 or hand.count)then return end
            elseif hand.kind=='entity'then if not C():withdraw147(env,hand)then self.carry=nil;self.dirty=true;return end end
            if hand.bar and hand.bar~=spec.index then self.bindings[hand.bar]='empty'end
            if hand.kind==0 then
                local cell=self:prepareView(env).claims204[hand.index]
                if cell then self.grid204[cell]=nil end
            end
            if hand.kind==0 or hand.kind==3 or hand.kind==5 then
                self.pin204=self.pin204 or {};self.pin204[spec.index]={kind=hand.kind,index=hand.index}
            end
            self:assign(spec.index,hand.id);self.carry=nil;if self.open then self:refresh(env)end;return end
        if entry.kind=='catalog'then
            if shift then C():grantInto(env,entry.id,entry.count)
            else self.carry={id=entry.id,count=entry.count,kind='creative'}end
            log('MC_CATALOG_CARRY id='..entry.id..' count='..entry.count);if self.open then self:refresh(env)end;return end
        if entry.hole204 and hand and spec.kind=='craft'then
            self:destination204(env,spec,entry,right)
            if self.open then self:refresh(env)end;ctx.phaseA:updateHotbar(env);return
        end
        if not valid(entry.slot)and entry.kind~='entity'then return end
        if shift and entry.id and not hand then self:quickMove(env,spec,entry)
        elseif hand then self:placeCarry(env,entry,right)
        elseif entry.id then self.carry={id=entry.id,count=right and math.ceil(entry.count/2)or entry.count,slot=entry.slot,kind=entry.kind,index=entry.index,key=entry.key,bar=spec.kind=='bar'and spec.index or nil}
        else
            return
        end
        log('MC_INVENTORY_CLICK '..spec.kind..' index='..spec.index..' right='..tostring(right)..' shift='..tostring(shift))
        if self.open then self:refresh(env)end;ctx.phaseA:updateHotbar(env)
    end
    function B:craft(maximum)
        local env=ctx.active();self:refresh(env)
        if not self.output then log('MC_CRAFT_REJECT no_matching_recipe');return end
        if self.output.result:sub(1,3)~='MC_'then log('MC21_MC_CRAFT_REJECT Pal_output='..self.output.result);return end
        self:validateCarry(env)
        if self.carry and self.carry.kind==0 and self.view.claims204[self.carry.index] then log('MC_CRAFT_REJECT carried_crafting_input');return end
        local recipe,used=self.output,self.used
        local copies=maximum and self.maximum or 1;local definition=self:data(recipe.result)
        if not valid(definition)or type(definition.MaxStackCount)~='number'or definition.MaxStackCount<1 then
            log('MC_CRAFT_REJECT missing_result');return
        end
        local stack=definition.MaxStackCount
        copies=math.min(copies,math.max(1,math.floor(stack/recipe.count)))
        if recipe.result=='MC_Saddle'and N:count(env,recipe.result)>0 then log('MC_CRAFT_REJECT saddle_already_owned');return end
        local essential=recipe.result=='MC_Saddle'
        local common=N:container(env,essential and 2 or 0);local capacity=0
        if not valid(common)then return end
        for i=0,common:Num()-1 do
            local slot=common:Get(i)
            if not valid(slot)then return end
            local id=N:id(slot)
            if not id then capacity=capacity+stack elseif id==recipe.result then capacity=capacity+math.max(0,stack-slot:GetStackCount())end
        end
        if maximum then copies=math.min(copies,math.floor(capacity/recipe.count))end
        if copies<1 or capacity<copies*recipe.count then log('MC_CRAFT_REJECT native_inventory_full');return end

        local function stale()
            self.gridSignature=nil;self.dirty=true
            log('MC_CRAFT_REJECT stale_native_grid')
        end
        local inputs=essential and N:container(env,0)or common
        if not valid(inputs)or inputs:Num()~=self.view.sizes[0] then return stale()end
        local grid=self:grid(env)
        local checked={}
        for i=1,self.size*self.size do
            local entry=grid[i]
            if not entry then return stale()end
            if entry.id then
                local j=entry.index
                if not j or j<0 or j>=inputs:Num()or checked[j]or self.view.claims204[j]~=i then return stale()end
                checked[j]=true
                local slot=inputs:Get(j)
                if not valid(slot)or N:id(slot)~=entry.id or slot:GetStackCount()~=entry.count then return stale()end
                entry.slot=slot
            elseif entry.index then return stale()end
        end
        local chosen,liveUsed,available=match(grid,self.size,recipe)
        if chosen~=recipe or available<copies or #liveUsed~=#used then return stale()end
        for i,index in ipairs(used)do if liveUsed[i]~=index then return stale()end end

        for _,index in ipairs(used)do N:dispose(env,grid[index].slot,copies)end
        N:add(env,recipe.result,recipe.count*copies)
        log('MC_CRAFT_PASS recipe='..recipe.id..' copies='..copies..' result='..recipe.result..' count='..recipe.count*copies)
        self:refresh(env);ctx.phaseA:updateHotbar(env)
    end
    function B:attach(root)
        if self.open then return end
        local env=ctx.environment();if not env or not self.intent then return end
        if root then assert(valid(root)and root:GetOwningPlayer():GetAddress()==env.controller:GetAddress(),'Foreign native menu')end
        model=nil;self.carry=nil;self.dragCarry24=nil;self.dirty=true;self.view=nil;self.gridSignature=nil
        self.mode=type(self.intent)=='string'and self.intent or nil;self.size=self.mode and 2 or self.intent;self.intent=nil;self.page=self.page or 0;nativeRoot=root
        self.creative=false;self.recipeBook=false;self.bookSelection=nil;self.bookSearch='';self.bookPage=0;self.search='';self.category='search';self.filtered=C():catalog('');self.uiTicks=0;self.footerAt=nil
        local a60={t0=os.clock()}
        local result=ctx.createUI(env,self.mode and('WBP_MC'..self.mode)or('WBP_MCInventory'..self.size),'inventory');assert(result);a60.ui=os.clock()
        widget=result.widget;nodes=result.nodes or ctx.uiWidgets(widget);self.nodes46=nodes;stamp=ctx.epoch();self.open=true;self.openedAt=os.clock()
        ctx.phaseA:setLife('alive')

        images={}
        if not result.reused then texts={};self.layoutSignature=nil end
        self.nativeOpacity=valid(root)and root:GetRenderOpacity()or 1;if valid(root)then root:SetRenderOpacity(0)end
        if ctx.phaseA.visible then ctx.phaseA:hideNative(env)end
        if valid(nodes.Defense)then nodes.Defense:SetVisibility((self.size==3 or(ctx.uiKit.character67 and not self.mode and self.size==2))and 1 or 3)end
        a60.prep=os.clock();ctx.uiKit:ownInput(env,widget,{nodes.CreativeSearch},not self.mode or self.mode=='Chest' or self.mode=='Furnace');a60.input=os.clock()
        if result.reused then
            self.admitting58=true;local openEpoch=stamp
            Timers.after(34,function()if self.open and stamp==openEpoch and ctx.epoch()==openEpoch then self:refresh(env);self.admitting58=nil end end,'station-first-data')
        else self:refresh(env)end
        ctx.phaseD():hideFooter(env,true)
        a60.refresh=os.clock()
        if self.size==2 and not self.mode then ctx.phaseD():previewStart(env,nodes.PlayerPreview)end
        a60.preview=os.clock()
        
        if a60.preview-a60.t0>.008 and a60.preview>=(self.attachSplitAt or 0)then self.attachSplitAt=a60.preview+1
            log(string.format('MC65_ATTACH_SPLIT reused=%s ui=%.1f prep=%.1f input=%.1f refresh_footer=%.1f preview=%.1f',tostring(result.reused),(a60.ui-a60.t0)*1000,(a60.prep-a60.ui)*1000,(a60.input-a60.prep)*1000,(a60.refresh-a60.input)*1000,(a60.preview-a60.refresh)*1000))end
        uiSerial=uiSerial+1;local ownedSerial,ownedStamp=uiSerial,stamp;local loopHandle
        local function stopLoop()
            if handle==loopHandle then handle=nil end
        end
        loopHandle=Timers.loop(100,function()
            if ctx.config.task20b_disable_b_pollers or ownedSerial~=uiSerial or ownedStamp~=ctx.epoch()or ctx.quiesced()then stopLoop();return true end
            if ctx.busy()then return false end
            local current=ctx.environment();if not current or not self.open then stopLoop();return true end
            if ctx.uiKit.input57.suspended43 then self.dragCarry24=nil;self.catalogDrag=nil;return false end
            local ok,err=xpcall(function()

                if self.mode=='NativeChest'and(not valid(nativeRoot)or not nativeRoot:IsActivated())then self:close();return end
                self.uiTicks=self.uiTicks+1
                if valid(N.containers.external)and self.uiTicks%5==0 then self.dirty=true end
                if not self.mode and not self.creative and self.uiTicks%5==0 then
                    local d=current.player.CharacterParameterComponent:GetIndividualParameter()
                    local signature=d:GetLevel()..':'..d:GetUnusedStatusPoint()
                    if signature~=self.statSignatureOwner22 then self.statSignatureOwner22=signature;self.visualDirty=true end
                end
                if self.creative then
                    local raw=UE.GetKismetTextLibrary():Conv_TextToString(nodes.CreativeSearch:GetText());local query=type(raw)=='string'and raw or raw:ToString()
                    if query~=self.search then
                        self.search=query;self.filtered=self:catalog(query);self.page=0;self.catalogRow=0
                        self.catalogWheel=0;self.catalogDrag=nil;self.catalogThumbFraction=nil
                        self.visualDirty=true
                        log('MC_CATALOG_SEARCH length='..#query..' count='..#self.filtered)
                    end
                end
                if self.recipeBook then
                    local raw=UE.GetKismetTextLibrary():Conv_TextToString(nodes.CreativeSearch:GetText());local query=type(raw)=='string'and raw or raw:ToString()
                    if query~=self.bookSearch then self.bookSearch=query;self.bookPage=0;self:refresh(current);log('MC21_BOOK_SEARCH size='..self.size..' query='..query..' rows='..#self:bookRows())end
                end
                if self.mode=='Furnace'and self.uiTicks%10==0 then self:pollFurnace146(current) end
                if self.dirty or self.visualDirty then self:validateCarry(current);self:refresh(current);self.visualDirty=false;self.mouseX=nil end
                if self.profileBaseline or not self.footerAt or os.clock()>=self.footerAt then ctx.phaseD():hideFooter(current,true);self.footerAt=os.clock()+.5 end
                ctx.phaseD():previewTick(current)
            end,debug.traceback)
            if not ok then
                log('MC_ITEMS_ERROR '..err);stopLoop()
                local expected=stamp
                Timers.after(100,function()
                    if ownedSerial~=uiSerial or expected~=ctx.epoch()or ctx.quiesced()or not self.open then return end
                    local closed,reason=pcall(self.close,self)
                    if not closed then log('MC_ITEMS_ERROR close-recovery '..tostring(reason))end
                end)
                return true
            end
            return not self.open
        end)
        handle=loopHandle
        log('MC_INVENTORY_OPEN size='..self.size..' mode='..(self.mode or'Inventory')..' native_hidden='..tostring(valid(root)and root:GetVisibility()or'owned')..' carry_native_source_retained=true')
    end
    function B:prebuild(env,result,name)
        if self.open then return end
        self.prebuildEnv=env;widget=result.widget;nodes=result.nodes;self.size=name=='WBP_MCInventory3'and 3 or 2;self.mode=name=='WBP_MCChest'and'Chest'or name=='WBP_MCFurnace'and'Furnace'or nil;self.creative=false;self.recipeBook=false;self.storagePage=0;self.storageSize=27;self.filtered=C():catalog('');self.open=true
        if self.mode=='Furnace'then local _,u=ctx.uiKit:metrics(env);oreNodes312(ctx.uiKit,nodes,u)end
        if self.mode then ctx.uiKit:container(nodes,self,env);nodes.layoutSignature61=tostring(self.mode)..':'..self.size..':'..tostring(self.creative)..':'..tostring(self.storageSize)..':'..tostring(ctx.config.gui_scale)else self:refresh(env);if self.size==2 then ctx.phaseD():previewStart(env,nodes.PlayerPreview);ctx.phaseD():previewStop(true)end end
        if ctx.uiKit.character67 then ctx.uiKit.character67:releaseNative()end
        self.layoutSignature=nil;self.mode=nil;result.used=true;self.open=false;widget,nodes=nil,nil;self.prebuildEnv=nil
        log('MC51_INVENTORY_PRIMED diff_open=true')
    end
    function B:requestOpen(size)
        if self.open then self:close();return end
        self.intent=size or 2
        local env=ctx.active()
        if type(self.intent)=='number'or self.intent=='Chest'or self.intent=='Furnace'then self:attach(nil);return end
        for _,listener in ipairs(FindAllOf('WBP_PalHUD_InGame_InputListener_C')or{})do
            if valid(listener)and listener:GetOwningPlayer():GetAddress()==env.controller:GetAddress()then
                listener['On Trigger Open Inventory Menu'](listener);return
            end
        end
        error('Native inventory input listener unavailable')
    end
    function B:normalClose216(transition)
        local transfer=transition=='transfer'
        local direct313=not transfer and (not self.mode or self.mode=='Chest' or self.mode=='Furnace')and not ctx.phaseD().nativeBypass
        if not self.open then return end
        if self.party234 then self.party234:hide()end
        if self.enchantPanel then self.enchantPanel:hide()end
        if UE.creativeUI then UE.creativeUI:cancel('inventory')end
        self.escapeUntil=os.clock()+.5
        local env=assert(ctx.environment(),"inventory environment unavailable");if self.mode=='Chest'or self.mode=='Furnace'then C():poll146(self.entityKey,env,true);C():play('block.chest.close',env.player:K2_GetActorLocation(),.5)end
        if not self.mode then
            local ok,result=pcall(self.finishGrid,self,env)
            if not ok or result==false then
                self.dirty=true;self.view=nil
                log('PC139_GRID_STOP retained_native_slots=true '..tostring(result):sub(1,180))
            end
        end
        self.open=false;self.admitting58=nil;self.intent=nil;self.mode=nil;self.entityKey=nil;self.creative=false
        uiSerial=uiSerial+1;Timers.cancel(handle);handle=nil
        self.catalogPending=nil;self.catalogPaintNext=nil;self.catalogDrag=nil
        self.carry=nil;self.dragCarry24=nil
        ctx.phaseD():previewStop(true);ctx.phaseD():hideFooter(env,ctx.phaseA.visible)
        
        if ctx.uiKit.character67 then ctx.uiKit.character67:releaseNative()end
        if not direct313 then ctx.uiKit:releaseInput(widget,transfer and 'transfer')end
        if valid(widget)and not direct313 then ctx.hideUI(widget)end
        self.closingUntil=os.clock()+.35
        if not transfer and nativeG:activatable(nativeRoot)then nativeRoot:SetRenderOpacity(0);nativeG:closeOwned(nativeRoot,env.controller)end

        if direct313 then
            ctx.uiKit:releaseInput(widget,true)
            if valid(widget)then ctx.hideUI(widget)end
        end
        local closedSerial,closedEpoch=uiSerial,ctx.epoch()
        Timers.after(350,function()
            if closedSerial~=uiSerial or closedEpoch~=ctx.epoch()or ctx.quiesced()or self.open or ctx.phaseD().open or ctx.uiKit.input57.owner then return end
            local current=ctx.environment();if not current then return end
            if ctx.phaseD().nativeBypass or(UE.nativeInputG4 and UE.nativeInputG4:blocksMenu())or nativeG:inputOwner(current.controller)then return end
            ctx.uiKit.input57:release44()
            ctx.phaseD():hideFooter(current,ctx.phaseA.visible)
            log('MC36_INVENTORY_GAME_INPUT_READY')
        end,'inventory-close-input')
        self.closedRoot63=nativeRoot   
        widget,nodes,model,nativeRoot=nil,nil,nil,nil
        N.containers.external=nil;self.view=nil;self.dirty=true;self.storagePage=nil;self.storageSize=nil
        log('MC_INVENTORY_CLOSED native_items_retained=true')
    end
    function B:close(transition)
        if not self.open or self.closing216 then return end
        self.closing216=true
        local w,root,loop=widget,nativeRoot,handle
        local kit=ctx.uiKit
        local input=kit and kit.input57
        local controller=input and input.controller
        local ok,err=pcall(self.normalClose216,self,transition)
        self.closing216=nil
        if ok then return end

        self.open=false;self.intent=nil;self.openRequest=nil;self.admitting58=nil
        self.mode=nil;self.entityKey=nil;self.creative=false;self.carry=nil
        self.dragCarry24=nil;self.grid204={};self.gridSignature=nil
        self.hovered=nil;self.dirty=true;self.view=nil;self.storagePage=nil;self.storageSize=nil
        self.catalogPending=nil;self.catalogPaintNext=nil;self.catalogDrag=nil
        self.escapeUntil=os.clock()+.5;self.closingUntil=self.escapeUntil
        uiSerial=uiSerial+1
        widget,nodes,model,nativeRoot,handle=nil,nil,nil,nil,nil
        N.containers.external=nil
        if loop then pcall(Timers.cancel,loop)end
        if w and kit then pcall(kit.releaseInput,kit,w)end

        if w and input and input.owner==w then
            input.owner=nil;input.controller=nil;input.field=nil;input.fields={}
            if input.lock313 and valid(controller)then
                pcall(function()controller:SetIgnoreMoveInput(false);controller:SetIgnoreLookInput(false)end)
            end
            input.lock313=nil;input.menu313=nil
            input.suspended43=nil;input.serial=input.serial+1
            pcall(function()
                if valid(controller)then
                    input.released44={controller=controller,address=controller:GetAddress(),
                        serial=input.serial,nativeSerial48=UE.nativeUI43 and UE.nativeUI43.activations48 or 0}
                    input:release44()
                end
            end)
        end
        pcall(function()if valid(w)then w:SetVisibility(1);ctx.hideUI(w)end end)
        pcall(function()if kit.character67 then kit.character67:releaseNative()end end)
        pcall(function()ctx.phaseD():previewStop(true)end)
        pcall(function()
            if valid(controller)and nativeG:activatable(root)then nativeG:closeOwned(root,controller)end
        end)
        log('MC216_INVENTORY_RECOVERED '..tostring(err):sub(1,180))
    end

    function B:teardown(env)
        if ctx.uiKit.character67 then ctx.uiKit.character67:releaseNative()end
        ctx.uiKit:releaseInput(widget)
        self.open=false;self.carry=nil;self.dragCarry24=nil
        uiSerial=uiSerial+1;handle=nil
        if valid(widget)then widget:RemoveFromParent()end
        if valid(nativeRoot)then nativeRoot:SetRenderOpacity(self.nativeOpacity)end
        self:cancel()
    end
    function B:attachStorage(root,container)
        assert(valid(container)and container:Num()>0,'Native storage is unavailable')
        N.containers.external=container;self.storagePage=0;self.storageSize=container:Num()>27 and 54 or 27
        self.intent='NativeChest'..self.storageSize;self:attach(root)
        log('MC_G_CHEST_OPEN slots='..container:Num()..' page_size='..self.storageSize..' id='..container:GetFullName())
    end
    function B:cancel()
        if self.party234 then self.party234:hide(true)end
        if self.enchantPanel then self.enchantPanel.open=false;self.enchantPanel.rows=nil;self.enchantPanel.ns=nil;self.enchantPanel.nodeParent=nil;self.enchantPanel.bookSlot=nil end
        uiSerial=uiSerial+1;handle=nil
        self.openRequest=nil;self.nativeInventoryDirty=nil
        self.open=false;self.admitting58=nil;self.intent=nil;self.mode=nil;self.entityKey=nil;self.creative=false;widget,nodes,model,nativeRoot=nil,nil,nil,nil;self.nativeMenu61=nil
        assets,dataCache,iconCache={},{},{};readyIcons={};indexed=false
        self.grid204={};self.carry=nil;self.dragCarry24=nil;self.view=nil;self.dirty=true;N.containers={};texts,images={},{}
    end
    function B:retireViewport()if ctx.uiKit.character67 then ctx.uiKit.character67:releaseNative()end;if valid(widget)then widget:RemoveFromParent()end end
    function B:installInputHooks()
        if self.inputHook then return end
        local input='/Game/Pal/Blueprint/UI/WBP_PalHUD_InGame_InputListener.WBP_PalHUD_InGame_InputListener_C:On Trigger Open Inventory Menu'
        local function inventoryEvent()
            if ctx.quiesced()then return end
            if ctx.phaseD().open or(self.escapeUntil and os.clock()<self.escapeUntil)then return end
            self.nativeInputAt=os.clock()
            local lease197=ctx.environment()
            if lease197 then
                for _,r in ipairs(FindAllOf('WBP_InGameMainMenu_C')or{})do
                    local pc=valid(r)and r:GetOwningPlayer()
                    if valid(pc)and pc:GetAddress()==lease197.controller:GetAddress() and r:IsActivated()then r:SetRenderOpacity(0) end
                end
            end
            if self.closingUntil and os.clock()<self.closingUntil then return end
            if self.open or self.openRequest then return end 
            local expected=ctx.epoch();local request={};self.openRequest=request
            local tries=0
            Timers.loop(33,function()
                local function done()if self.openRequest==request then self.openRequest=nil end;return true end
                if expected~=ctx.epoch()or ctx.quiesced()or self.openRequest~=request or self.open then return done()end
                tries=tries+1;if tries>60 then log('MC36_INVENTORY_OPEN_EXPIRED');return done()end
                local env=ctx.environment();if not env then return false end
                if UE.nativeUI43 and UE.nativeUI43:state43(env.controller).owner then
                    if type(self.intent)=='number'then self.intent=nil end
                    return done()
                end
                self.intent=self.intent or 2
                for _,r in ipairs(FindAllOf('WBP_InGameMainMenu_C')or{})do
                    local pc=valid(r)and r:GetOwningPlayer()
                    if valid(pc)and pc:GetAddress()==env.controller:GetAddress()then

                        if r:IsActivated()or(tries>=6 and type(self.intent)=='number')then self:attach(r);return done()end
                    end
                end
                if tries>=6 and(type(self.intent)=='number'or self.intent=='Chest'or self.intent=='Furnace')then self:attach(nil);return done()end
                return false
            end,'inventory-open-request')
        end
        assert(valid(StaticFindObject(input)),'Inventory concrete input event missing')
        self.nativeInventoryWork=inventoryEvent
        Timers.hook(input,function()if self.inputAlive then self.nativeInventoryDirty=true end end);self.inputHook=true
        local cls='/Game/Pal/Blueprint/UI/InGameMainMenu/WBP_InGameMainMenu.WBP_InGameMainMenu_C'
        local lib=UE.GetKismetSystemLibrary();UE.Native109(lib,'LoadClassAsset_Blocking',lib:Conv_SoftClassPathToSoftClassRef(lib:MakeSoftClassPath(cls)))
        local construct=cls..':Construct';if valid(StaticFindObject(construct))then Timers.hook(construct,function()self.nativeConstructDirty65=true end)end
        log('MC36_INVENTORY_INPUT_READY explicit_tab_esc=true')
    end
    function B:pollNativeInventory()
        if self.nativeConstructDirty65 then
            self.nativeConstructDirty65=nil
            local lease197=ctx.environment()
            if lease197 then
                for _,r in ipairs(FindAllOf('WBP_InGameMainMenu_C')or{})do
                    local pc=valid(r)and r:GetOwningPlayer()
                    if valid(pc)and pc:GetAddress()==lease197.controller:GetAddress() then self.nativeMenu61=r;if r:IsActivated()then r:SetRenderOpacity(0)end end
                end
            end
        end
        if self.nativeInventoryDirty then self.nativeInventoryDirty=nil;if self.nativeInventoryWork then self.nativeInventoryWork()end end
    end
    function B:start(env)
        self:installStartupHooks()
        self:cancel()
        self.itemsReady60=ctx.epoch()   
        self:installInputHooks()
        log('MC_ITEMS_READY definitions='..#R.order..' native_inventory_only=true')
    end
    function B:assignHovered(i)
        if not self.open or i<1 or i>9 then return end
        if UE.creativeUI and UE.creativeUI.pending then return end
        local env=ctx.active();self:hover(env,true);local hand=self.carry;local entry=self.hovered and self:entry(env,self.hovered)
        local id=hand and hand.id or entry and entry.id
        if id then
            if hand and hand.kind=='creative'or not hand and entry and entry.kind=='catalog'then if not self:creativeBar205(env,id,hand and hand.count or entry.count)then return end end
            self:assign(i,id);self.carry=nil;self:refresh(env)end
    end
    function B:drop()
        if UE.creativeUI and UE.creativeUI.pending then return end
        if self.open and self.carry then local env=ctx.active()
            self:dropCarry(env,false);self:refresh(env)
        end
    end
    function B:selfTest()
        local env=ctx.active();local checked=0
        if not self.matcherChecked then
            local test=dofile(ctx.base..'/crafting.lua')({
                {id='shape',kind='crafting_shaped',width=2,height=1,cells={{'A'},{'B'}},result='MC_C',count=1},
                {id='mix',kind='crafting_shapeless',ingredients={{'A','B'},{'A'}},result='MC_D',count=1}})
            local r,u,m=test({{},{},{},{},{id='B',count=2},{id='A',count=3},{},{},{}},3)
            assert(r and r.id=='shape'and m==2 and #u==2,'Craft mirror/offset failed')
            assert(not test({{id='A',count=1},{id='B',count=1},{id='X',count=1},{}},2),'Craft extras accepted')
            r,u,m=test({{id='A',count=4},{},{},{id='B',count=2}},2)
            assert(r and r.id=='mix'and m==2,'Shapeless tag matching failed')
            self.matcherChecked=true;log('SELF_TEST PASS CRAFT_MATCHER mirror_offset_extra_shapeless')
        end
        for _,id in ipairs(R.order)do assert(valid(self:data(id)),'Missing generated native item '..id);checked=checked+1 end
        if self.open then
            assert(valid(widget));if nativeRoot then assert(valid(nativeRoot)and nativeRoot:GetRenderOpacity()==0,'Native menu visible')end
            self:refresh(env)
            for _,spec in ipairs(self:layout().slots)do
                local value=self:entry(env,spec)
                local shown=UE.GetKismetTextLibrary():Conv_TextToString(nodes[spec.name..'Count']:GetText())
                shown=type(shown)=='string'and shown or shown:ToString()
                assert(shown==tostring(value.count and value.count>1 and value.count or''),'Inventory count mismatch '..spec.name)
            end
        end
        log('SELF_TEST PASS PHASE_B definitions='..checked..' inventory_open='..tostring(self.open))
    end
    function B:grantTest()
        assert(ctx.config.debug,'Debug grant disabled');local env=ctx.active()
        for _,entry in ipairs({{'MC_Bread',8},{'MC_IronChestplate',1},{'MC_IronBoots',1},{'MC_Bow',1},{'MC_Arrow',4},{'MC_IronSword',1},{'MC_IronPickaxe',1},{'MC_WoodenShovel',1},{'IronIngot',12},{'Wood',30}})do
            if N:count(env,entry[1])<entry[2]then N:add(env,entry[1],entry[2]-N:count(env,entry[1]))end
        end
        log('MC_ITEMS_TEST_GRANT_DONE')
    end
    function B:snapshot()
        assert(ctx.config.debug,'Snapshot disabled');local env=ctx.active()
        for _,kind in ipairs({0,3,4})do local c=N:container(env,kind)
            for i=0,c:Num()-1 do local s=c:Get(i);local id=N:id(s)
                if id then log('MC_SLOT kind='..kind..' index='..i..' id='..id..' count='..s:GetStackCount())end
            end
        end
        local hand=self.carry
        if self.open then local x,y=self:mouse();log('MC_MOUSE local='..x..','..y..' hovered='..(self.hovered and self.hovered.name or 'none'))end
        log('MC_ITEMS_SNAPSHOT defense='..env.player.CharacterParameterComponent:GetDefense()..' food='..env.player.CharacterParameterComponent:GetFullStomach()
            ..' open='..tostring(self.open)..' lifted='..(hand and hand.id..':'..hand.count or 'none')..' output='..(self.output and self.output.id or 'none'))
    end
    
    Timers.frame('owner23-inventory-pointer',function()
        if not B.open or stamp~=ctx.epoch()or ctx.quiesced()or ctx.busy()or B.admitting58 then return end
        local env=ctx.environment();if env then B:releaseCarry(env);B:hover(env)end
    end)

    local warm60={}
    Timers.frame('owner60-icon-warmup',function()
        if warm60.epoch~=ctx.epoch()then warm60={epoch=ctx.epoch(),at=os.clock()+.5}end
        if warm60.done or B.open or B.itemsReady60~=ctx.epoch()or os.clock()<warm60.at or ctx.quiesced()then return end
        local cover=UE.loadingCover51 and UE.loadingCover51.at
        local env=ctx.environment()or(cover and UE.earlyEnvironment51 and UE.earlyEnvironment51())
        if not env or env.status~='alive'then return end
        if not warm60.ids then
            local ok,ids=pcall(function()
                local seen,out={},{}
                for _,kind in ipairs({0,3,4,5})do local c=N:container(env,kind)
                    for i=0,c:Num()-1 do local id=N:id(c:Get(i));if id and not seen[id]then seen[id]=true;out[#out+1]=id end end
                end
                return out
            end)
            if not ok or #ids==0 then warm60.at=os.clock()+1;return end
            table.sort(ids);warm60.ids=ids;warm60.i=0;warm60.ms=0;warm60.covered=0
        end
        for _=1,cover and 3 or 1 do
            warm60.i=warm60.i+1;local id=warm60.ids[warm60.i]
            if not id then warm60.done=true;log(string.format('MC60_ICON_WARM count=%d ms=%.0f under_cover=%d',#warm60.ids,warm60.ms,warm60.covered));return end
            local at=os.clock();pcall(function()B:icon(id)end);warm60.ms=warm60.ms+(os.clock()-at)*1000
            if cover then warm60.covered=warm60.covered+1 end
        end
    end)
    Timers.onEpoch('phase-b',function()B:cancel()end)
    B.registry=R;B.native=N
    UE.shield31=dofile(ctx.base..'/shield31.lua')(ctx,B)
    UE.raid31=dofile(ctx.base..'/raid38.lua')(ctx,B)
    UE.ending71=dofile(ctx.base..'/ending71.lua')(ctx,B)   
    B.enchant=dofile(ctx.base..'/enchant29.lua')(ctx,B)
    UE.enchantRewards29=dofile(ctx.base..'/rewards29.lua')(ctx,B)

if ctx.uiKit then
 local U=ctx.uiKit
 local View=dofile(ctx.base..'/ui67_view.lua')
 local skills=dofile(ctx.base..'/hostile_scope.lua')
 local P={};B.party234=P
 local kinds={}
 for kind,list in pairs({food='BLT BaconEggs BakedMeat_BerryGoat BakedMeat_Boar BakedMeat_ChickenPal BakedMeat_CowPal BakedMeat_Deer BakedMeat_Eagle BakedMeat_GrassMammoth BakedMeat_IceCrocodile BakedMeat_IceDeer BakedMeat_Kelpie BakedMeat_LazyCatfish BakedMeat_SakuraSaurus BakedMeat_SheepBall BakedMushroom Baked_Berries Baked_Potato Beer Berries Berries2 Cake Cake02 Cake03 Cake04 Cake05 Carbonara Carrot CaveMushroom CheeseBurger Cheeseburger_2 ChickenSaute Chowder Corn CornSoup Curry Curry_old DeerLocoMoco DeerStew Eaglestew Egg FarmCrop_Tmp FishMeat FishMeat2 Flour FriedChicken FriedEggs FriedKelpie FriedVegetables GenghisKhan Grape Gratin GrilledFish GrilledMeat GrilledSheepHerbs GrilledSwordCutlassFish Gyoza Hamburger Hamburger_2 Honey Hop HotDog HotDog_2 HotMilk JamBun JellyfishFairy_jelly JellyfishGhost_jelly Lettuce LuxuryOmelette MC_Apple MC_BakedPotato MC_Beef MC_Bread MC_Carrot MC_Chicken MC_CookedBeef MC_CookedChicken MC_CookedMutton MC_CookedPorkchop MC_Cookie MC_GoldenApple MC_Mutton MC_Porkchop MC_Potato MC_SweetBerries MarinatedMushrooms Meat Meat2 MeatAndPotatoes MeatSauce Meat_BerryGoat Meat_Boar Meat_ChickenPal Meat_CowPal Meat_Deer Meat_Eagle Meat_GrassMammoth Meat_IceCrocodile Meat_IceDeer Meat_JellyfishFairy Meat_JellyfishGhost Meat_Kelpie Meat_LazyCatfish Meat_OctopusGirl Meat_SakuraSaurus Meat_SheepBall Meat_SwordCutlassFish Milk Minestrone Mushroom MushroomSoup MushroomStew OctopusGirl_Takoyaki OctopusGirl_Takoyaki2 Omelet Onion Pan Pancake Pizza PoisonMushroom Potage Potato PotatoChips Potato_old Pumpkin Quiche Salad Sandwich SeafoodSoup Seafood_Salada SpringRolls Stew StewedIceDeer StirFriedVegetables Sweet Sweet_Caramel Tomato VenisonBoiledInTomato Wheat Wine Yakisoba',medicine='Herbs LuxuryMedicines Medicines MindControlDrug PalRevive'})do
  for id in list:gmatch('%S+')do kinds[id:lower()]=kind end
 end
 local function tr(en,ko)return UE.language57 and UE.language57.lang=='ko'and ko or en end
 local function guid(g)return {A=g.A,B=g.B,C=g.C,D=g.D}end
 local function key(g)return table.concat({g.A,g.B,g.C,g.D},':')end
 local function party(env)
  local state=env.controller:GetPalPlayerState()
  local id=state:GetPalPlayerOtomoData().OtomoCharacterContainerId
  local mgr=UE.Object('/Script/Pal.Default__PalUtility'):GetCharacterContainerManager(env.player)
  local c=mgr:GetContainer({ID=guid(id.ID)})
  assert(valid(c),'party unavailable')
  return c
 end
 local function member(c,i)
  if i<0 or i>=c:Num()then return end
  local slot=c:Get(i)
  if not valid(slot)or slot:IsEmpty()then return end
  local d=slot.ReplicateIndividualParameter
  if not valid(d)then return end
  local who=d.IndividualId
  local target={InstanceId=guid(who.InstanceId),PlayerUId=guid(who.PlayerUId),DebugName=who.DebugName}
  local uid=key(target.InstanceId)
  if uid=='0:0:0:0'then return end
  return d,uid,target,slot
 end
 local function source(env,q)
  local c=N:container(env,0)
  if q.index<0 or q.index>=c:Num()then return end
  local s=c:Get(q.index)
  if N:id(s)==q.id and s:GetStackCount()==q.count and key(N:slotId(s).ContainerId.ID)==q.container then return s end
 end
 function P:hide(reset)
  self.open=false;self.q=nil
  if self.ns and not reset then
   for k,n in pairs(self.ns)do if k:sub(1,4)=='S67_'and valid(n)then U:visible(n,1)end end
  end
  if reset then self.ns=nil;self.parent=nil end
 end
 local function describe(env,q)
  local title=B:label(q.id)
  if q.kind~='fruit'then return title end
  q.move=skills.resolve186(q.id:sub(11))
  if not q.move then return title end
  local out={}
  local db=UE.Object('/Script/Pal.Default__PalUtility'):GetWazaDatabase(env.player)
  if not _G.MC_OUT_K('FindWazaForBP',db,q.move,out)then return title end
  local r=out.OutData or out
  local label=ctx.phaseD().nativeText234
  local name=label(env,'GetWazaName',q.move)
  local element=label(env,'GetPalElementTypeName',r.Element)
  local info=element..'   '..tr('Power ','위력 ')..tostring(r.Power)
  pcall(function()local ct=tonumber(r.CTTime);if ct and ct>0 then info=info..'   CT '..ct..'s'end end)
  return name,info
 end
 function P:paint()
  local q=self.q
  local v=View(ctx,U,self.ns,self.unit)
  v:fill('Shade',-160,-115,320,230,'232323')
  v:sprite('Panel',-158,-113,316,226,'T_MC_UI_panel')
  v:text('Head',-146,-104,292,q.title,true,nil,1,1)
  v:text('Info',-146,-90,292,q.info or tr('Choose a party Pal','대상 팰을 선택하세요'),true,nil,1,1)
  local count=0
  for i=1,5 do
   local row=q.rows[i]
   if row then
    count=count+1
    local y=-74+(i-1)*28
    v:button('Row'..i,-147,y,294,'',i,row.known,i==q.selected,26)
    if row.icon then v:icon('Image'..i,-145,y+2,22,row.icon)end
    v:text('Name'..i,-119,y+7,153,'Lv '..row.level..'  '..row.name,false,i==q.selected and {R=1,G=1,B=.33,A=1} or nil)
    v:text('Detail'..i,35,y+7,105,row.known and tr('Learned','습득 완료')or row.stat,false,nil,1,2)
   end
  end
  if count==0 then v:text('Empty',-145,-6,290,tr('Your party is empty','파티에 팰이 없습니다'),true,nil,1,1)end
  local row=q.rows[q.selected]
  v:text('Confirm',-145,69,290,row and (q.verb..'  ×1  →  '..row.name)or '',true,nil,1,1)
  v:button('Cancel',-147,86,87,tr('Cancel','취소'),'cancel')
  v:button('Split',-57,86,88,tr('Take half','절반 들기'),'split',q.count<2)
  v:button('Use',34,86,113,q.verb,'use',not row)
  v:finish()
 end
 function P:show(env,e,spec,ns,unit,kind)
  local sid=N:slotId(e.slot)
  local q={epoch=ctx.epoch(),id=e.id,kind=kind,index=sid.SlotIndex,count=e.slot:GetStackCount(),container=key(sid.ContainerId.ID),
   spec={kind=spec.kind,index=spec.index},rows={}}
  q.verb=kind=='fruit'and tr('Teach','기술 가르치기')or kind=='food'and tr('Feed','먹이기')or tr('Give medicine','약 투여')
  local ok,title,info=pcall(describe,env,q)
  q.title=ok and title or e.id;q.info=info
  local c=party(env)
  for i=0,math.min(4,c:Num()-1)do
   local d,uid,_,slot=member(c,i)
   if d then
    local row={uid=uid,name=d:GetCharacterID():ToString(),level=d:GetLevel(),stat=''}
    q.rows[i+1]=row
    pcall(function()
     local p=ctx.phaseD().extra:pal(slot)
     if p.name~=''and p.name~='None'then row.name=p.name end
     if p.icon then row.icon=asset(p.icon)end
    end)
    if q.move then row.known=d:HasMasteredWaza(q.move)end
    pcall(function()
     if kind=='food'then row.stat=tr('Satiety ','포만도 ')..math.floor(d:GetFullStomach())
     elseif kind=='medicine'then row.stat='HP '..math.floor(d:GetHP().Value/1000)..' / '..math.floor(d:GetMaxHP())
     else row.stat=tr('Select','선택')end
    end)
   end
  end
  if self.parent~=ns then self.ns=setmetatable({},{__index=ns});self.parent=ns end
  self.q=q;self.unit=math.min(unit,2.1);self.open=true
  B.hovered=nil;U:hideTooltip(ns);self:paint()
 end
 local function finish(q,ok)
  if P.pending~=q then return end
  P.pending=nil;N.changed()
  local row=q.rows[q.selected]
  local msg=tr('Use not confirmed. Check the stack.','사용 미확인. 수량을 확인하세요.')
  if ok then msg=q.kind=='fruit'and tr('Skill learned','기술 습득 완료')or tr('Item used','아이템 사용 완료')end
  U:notify(msg,row.name..'  ·  '..q.title)
 end
 local function poll(q,tick)
  Timers.after(tick==1 and 140 or 310,function()
   if P.pending~=q then return end
   if q.epoch~=ctx.epoch()or ctx.quiesced()then P.pending=nil;return end
   local ok,err=pcall(function()
    local env=ctx.active()
    local d,uid=member(party(env),q.selected-1)
    if uid==q.rows[q.selected].uid and N:count(env,q.id)==q.before-1 and
       (q.kind~='fruit'or(q.move and d:HasMasteredWaza(q.move)))then finish(q,true)
    elseif tick>=7 then finish(q,false)
    else poll(q,tick+1)end
   end)
   if not ok then P.pending=nil;log('MC234_RECEIPT '..tostring(err))end
  end,'party-item234')
 end
 function P:act(env,a)
  local q=self.q
  if a=='cancel'then self:hide();return end
  if type(a)=='number'then q.selected=a;self:paint();return end
  self:hide()
  if ctx.quiesced()or ctx.epoch()~=q.epoch or B.carry or self.pending then return end
  local s=source(env,q)
  if not s then N.changed();U:notify(tr('Stack changed','수량이 변경되었습니다'),q.title);return end
  if a=='split'then
   B:interactEntry(env,q.spec,{kind=0,slot=s,id=q.id,count=q.count,index=q.index},true,false)
   return
  end
  if a~='use'or not q.selected then return end
  local d,uid,target=member(party(env),q.selected-1)
  if not d or uid~=q.rows[q.selected].uid or(q.move and d:HasMasteredWaza(q.move))then
   U:notify(tr('Check the selected Pal','선택한 팰을 확인하세요'),q.title);return
  end
  q.before=N:count(env,q.id)
  self.pending=q
  env.controller:RequestUseItemToCharacter({SlotId=N:slotId(s),Num=1},target)
  N.changed();poll(q,1)
 end
 function P:handle(env,x,y,right)
  if right then self:hide();return end
  x=x*B.uiUnit/self.unit;y=y*B.uiUnit/self.unit
  for _,r in ipairs(self.ns.buttons67 or{})do
   if not r.disabled and x>=r.x and x<r.x+r.w and y>=r.y and y<r.y+r.h then
    self:act(env,r.action);return
   end
  end
 end
 function P:safe(method,...)
  local ok,err=pcall(method,self,...)
  if not ok then
   log('MC234_PARTY '..tostring(err));self.pending=nil;pcall(self.hide,self)
   pcall(U.notify,U,tr('Check party and item','파티와 아이템을 확인하세요'),tr('Unable to confirm use','사용을 확인할 수 없습니다'))
  end
  return true
 end
 function P:offer(env,e,spec,ns,unit)
  if not e.id or(spec.kind~='bar'and spec.kind~='main')then return false end
  local kind=kinds[e.id:lower()]or(e.id:lower():match('^skillcard_.+')and 'fruit')
  if not kind then return false end
  if self.pending and self.pending.epoch~=ctx.epoch()then self.pending=nil end
  if self.pending then return true end
  return self:safe(self.show,env,e,spec,ns,unit,kind)
 end
end

        if ctx.uiKit then B.enchantPanel=dofile(ctx.base..'/enchant_ui29.lua')(ctx,B,B.enchant)end
    return B
end
