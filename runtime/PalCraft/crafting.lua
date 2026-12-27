-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(recipes)
    local function accepts(options,id)
        if not options then return id==nil end
        for _,candidate in ipairs(options)do if candidate==id then return true end end
        return false
    end
    local function shaped(recipe,grid,size)
        if recipe.width>size or recipe.height>size then return end
        for mirrored=0,1 do for y=0,size-recipe.height do for x=0,size-recipe.width do
            local used,good={},true
            for gy=0,size-1 do for gx=0,size-1 do
                local rx,ry=gx-x,gy-y;local required=false
                if rx>=0 and rx<recipe.width and ry>=0 and ry<recipe.height then
                    if mirrored==1 then rx=recipe.width-1-rx end
                    required=recipe.cells[ry*recipe.width+rx+1]
                end
                local index=gy*size+gx+1;local entry=grid[index]
                if not accepts(required,entry and entry.id)then good=false;break end
                if required then used[#used+1]=index end
            end;if not good then break end end
            if good then return used end
        end end end
    end
    local function shapeless(recipe,grid,size)
        local present={}
        for i=1,size*size do if grid[i] and grid[i].id then present[#present+1]=i end end
        if #present~=#recipe.ingredients then return end
        local used={}
        local function assign(i)
            if i>#recipe.ingredients then return true end
            for _,index in ipairs(present)do
                if not used[index] and accepts(recipe.ingredients[i],grid[index].id)then
                    used[index]=true;if assign(i+1)then return true end;used[index]=nil
                end
            end
            return false
        end
        if assign(1)then return present end
    end

    local index
    local function build()
        index={}
        for _,r in ipairs(recipes)do
            local inputs=r.kind=='crafting_shaped' and r.cells or r.kind=='crafting_shapeless' and r.ingredients
            if inputs and type(r.result)=='string'and r.result:sub(1,3)=='MC_'then
                local n,seen=0,{}
                for _,options in ipairs(inputs)do
                    if options then
                        n=n+1
                        for _,id in ipairs(options)do seen[id]=true end
                    end
                end
                if n>0 then
                    local byId=index[n]or{};index[n]=byId
                    for id in pairs(seen)do
                        local batch=byId[id]or{};byId[id]=batch;batch[#batch+1]=r
                    end
                end
            end
        end
    end
    local function try(r,grid,size)
        if type(r.result)~='string'or r.result:sub(1,3)~='MC_'then return end
        local used=r.kind=='crafting_shaped' and shaped(r,grid,size)or(r.kind=='crafting_shapeless' and shapeless(r,grid,size))
        if used and #used>0 then
            local maximum=math.huge
            for _,i in ipairs(used)do maximum=math.min(maximum,grid[i].count)end
            return r,used,maximum
        end
    end
    return function(grid,size,preferred)
        local n=0
        for i=1,size*size do if grid[i]and grid[i].id then n=n+1 end end
        if n==0 then return end
        if preferred then
            local r,used,maximum=try(preferred,grid,size)
            if r then return r,used,maximum end
        end
        if not index then build()end
        local byId=index[n]
        if not byId then return end
        local ordered
        for i=1,size*size do
            local id=grid[i]and grid[i].id
            if id then
                local batch=byId[id]
                if not batch then return end
                if not ordered or #batch<#ordered then ordered=batch end
            end
        end
        for _,candidate in ipairs(ordered)do
            if candidate~=preferred then
                local r,used,maximum=try(candidate,grid,size)
                if r then return r,used,maximum end
            end
        end
    end
end
