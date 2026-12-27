-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
local J={}
local byte,sub,find,match=string.byte,string.sub,string.find,string.match
local concat,sort=table.concat,table.sort
local huge=math.huge
local outEsc={['"']='\\"',['\\']='\\\\',['\n']='\\n',['\r']='\\r',['\t']='\\t'}
local inEsc={['"']='"',['\\']='\\',['/']='/',n='\n',r='\r',t='\t',b='\b',f='\f'}
local special='[%z\1-\31\\"]'
local function escaped(c)return outEsc[c]or string.format('\\u%04x',byte(c))end
local function quote(s)
    if not find(s,special)then return '"'..s..'"'end
    return '"'..s:gsub(special,escaped)..'"'
end
local function encode(v)
    local t=type(v)
    if t=='number'then assert(v>-huge and v<huge,'Non-finite JSON number');return tostring(v)end
    if t=='string'then return quote(v)end
    if t=='boolean'then return v and 'true'or'false'end
    if t=='nil'then return 'null'end
    assert(t=='table','JSON value must be plain data')
    local out={};local len=#v;local n=0
    for k in pairs(v)do
        if type(k)~='number'or k<1 or k>len or k%1~=0 then n=-1;break end
        n=n+1
    end
    if len==n then
        for i=1,n do out[i]=encode(v[i])end
        return '['..concat(out,',')..']'
    end
    local keys={}
    for k in pairs(v)do keys[#keys+1]=k end
    sort(keys)
    for i,k in ipairs(keys)do out[i]=quote(tostring(k))..':'..encode(v[k])end
    return '{'..concat(out,',')..'}'
end
J.encode=encode
function J.decode(s)
    assert(type(s)=='string'and #s<6000000,'Invalid JSON input')
    local p=1
    local function step()
        local c=byte(s,p)
        if c and c<=32 then
            local _,last=find(s,'^[ \r\n\t]*',p)
            p=last+1;c=byte(s,p)
        end
        return c
    end
    local function readString()
        p=p+1
        local at=find(s,special,p)
        assert(at,'Unterminated JSON string')
        if byte(s,at)==34 then
            local text=sub(s,p,at-1);p=at+1;return text
        end
        local parts={}
        while at do
            if at>p then parts[#parts+1]=sub(s,p,at-1)end
            local c=byte(s,at);p=at+1
            if c==34 then return concat(parts)end
            assert(c==92,'Bad JSON string')
            local e=sub(s,p,p);p=p+1
            if e=='u'then
                local h=sub(s,p,p+3)
                assert(match(h,'^%x%x%x%x$'),'Invalid Unicode escape')
                local cp=tonumber(h,16);p=p+4
                if cp>=0xd800 and cp<=0xdbff then
                    assert(sub(s,p,p+1)=='\\u','Missing JSON low surrogate')
                    local l=sub(s,p+2,p+5)
                    local low=match(l,'^%x%x%x%x$')and tonumber(l,16)
                    assert(low and low>=0xdc00 and low<=0xdfff,'Invalid JSON low surrogate')
                    cp=0x10000+(cp-0xd800)*1024+low-0xdc00;p=p+6
                else assert(cp<0xdc00 or cp>0xdfff,'Unpaired JSON low surrogate')end
                parts[#parts+1]=utf8.char(cp)
            else parts[#parts+1]=assert(inEsc[e],'Bad JSON escape')end
            at=find(s,special,p)
        end
        error('Unterminated JSON string')
    end
    local function value(depth)
        assert(depth<16,'JSON depth limit')
        local c=step()
        if c==34 then return readString()end
        if c==123 or c==91 then
            local object=c==123;local close=object and 125 or 93
            p=p+1;local result={};local nulls
            if step()==close then p=p+1;return result end
            while true do
                if object then
                    assert(step()==34,'Missing JSON key')
                    local key=readString()
                    assert(result[key]==nil and not(nulls and nulls[key]),'Duplicate JSON key')
                    assert(step()==58,'Missing JSON colon');p=p+1
                    local v=value(depth+1)
                    if v==nil then nulls=nulls or {};nulls[key]=true end
                    result[key]=v
                else result[#result+1]=value(depth+1)end
                c=step();p=p+1
                if c==close then return result end
                assert(c==44,'Missing JSON comma')
            end
        end
        if c==116 and sub(s,p,p+3)=='true'then p=p+4;return true end
        if c==102 and sub(s,p,p+4)=='false'then p=p+5;return false end
        if c==110 and sub(s,p,p+3)=='null'then p=p+4;return nil end
        local start=p
        local last=match(s,'^%-?%d+()',p)
        assert(last,'Bad JSON token')
        local first=c==45 and p+1 or p
        assert(last==first+1 or byte(s,first)~=48,'Invalid leading zero')
        p=last
        if byte(s,p)==46 then p=assert(match(s,'^%.%d+()',p),'Missing decimal digits')end
        local exp=byte(s,p)
        if exp==69 or exp==101 then p=assert(match(s,'^[eE][+-]?%d+()',p),'Invalid exponent')end
        local num=tonumber(sub(s,start,p-1))
        assert(num and num>-huge and num<huge,'Non-finite JSON number')
        return num
    end
    local result=value(0);step();assert(p>#s,'Trailing JSON');return result
end
return J
