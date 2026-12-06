local _, I = ...
I.VERSION = "0.6.15"
-- Statistic ids are checked against these client builds (Achievement.db2 in
-- research/data). Another build still works; /irs status says it is unchecked.
I.DATA_BUILDS = {["1.60.1.70888"]=true}
I.DATA_SOURCE = "Blizzard statistics API"
-- One list for reading and saving: {key, statistic id, label, money?}.
I.fields = {}
for _, s in ipairs(I.stats) do I.fields[#I.fields+1] = {s.key, s.id, s.label, s.kind=="money", kind=s.kind, ownOnly=s.ownOnly} end
for _, b in ipairs(I.bosses) do I.fields[#I.fields+1] = {b.key, b.id, b.label, false, boss=b} end
I.byKey = {}
for _, field in ipairs(I.fields) do I.byKey[field[1]] = field end
function I.number(value)
    if type(issecretvalue)=="function" and issecretvalue(value) then return nil end
    local n = tonumber(value)
    if n and n==n and n>=0 and n<=9007199254740991 then return n end
end
function I.text(value)
    local text=tostring(value or ""):gsub("|","||"):gsub("[%c]"," ")
    return text
end
function I.quantity(n)
    if n==nil then return "Unavailable" end
    local grouped=string.format("%.0f",math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
    return grouped
end
function I.money(n,plain)
    if n==nil then return "Unavailable" end
    n=math.floor(n)
    local g,s,c=math.floor(n/10000),math.floor(n/100)%100,n%100
    if plain then return I.quantity(g).."g "..s.."s "..c.."c" end
    return "|cffffd17a"..I.quantity(g).."g|r |cffcbd5e1"..s.."s|r |cffcb9977"..c.."c|r"
end
local function integerText(text)
    -- Coin amounts are integers. Accept grouping only in complete groups of
    -- three, never interpret an ambiguous decimal or translated unit name.
    text=text:gsub("\194\160"," "):gsub("\226\128\175"," "):match("^%s*(.-)%s*$")
    if text:match("^%d+$") then return I.number(text) end
    local first,separator,rest=text:match("^(%d%d?%d?)([,. ])(.*)$")
    if not first then return nil end
    local digits=first
    while true do
        local group=rest:sub(1,3)
        if not group:match("^%d%d%d$") then return nil end
        digits=digits..group
        if #rest==3 then return I.number(digits) end
        if rest:sub(4,4)~=separator then return nil end
        rest=rest:sub(5)
    end
end
function I.parseMoney(raw)
    local numeric=I.number(raw)
    if numeric then return numeric%1==0 and numeric or nil end
    if type(raw)~="string" or #raw>400 then return nil end
    local text=raw:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
    local units={gold={"g",10000},silver={"s",100},copper={"c",1}}
    local function token(icon,atlas)
        local name=icon:lower():gsub("\\","/")
        local metal
        if atlas then metal=name:match("^:?coin%-(%a+):")
        else metal=name:match("^interface/moneyframe/ui%-(%a+)icon:") end
        return units[metal] and ("\001"..units[metal][1].."\002") or "?"
    end
    text=text:gsub("|T(.-)|t",function(icon)return token(icon,false)end)
        :gsub("|A(.-)|a",function(icon)return token(icon,true)end)
    local values={g=10000,s=100,c=1};local total,last,position,count=0,10001,1,0
    while true do
        local first,finish,unit=text:find("\001([gsc])\002",position)
        if not first then break end
        local amount=integerText(text:sub(position,first-1));local multiplier=values[unit]
        if amount==nil or multiplier>=last or (unit~="g" and amount>99) then return nil end
        total=total+amount*multiplier;last=multiplier;position=finish+1;count=count+1
    end
    if count>0 and text:sub(position):match("^%s*$") then return I.number(total) end
end
function I.entry(raw,money)
    if type(issecretvalue)=="function" and issecretvalue(raw) then return nil end
    local n
    if money then n=I.parseMoney(raw)
    else
        n=I.number(raw)
        if n and n%1~=0 then n=nil end
        if not n and type(raw)=="string" then n=integerText(raw) end
    end
    if n~=nil then return {number=n} end
    if type(raw)~="string" or #raw>400 or not raw:find("%d") then return nil end
    -- Keep unknown localized formats readable, but inert and out of arithmetic.
    return {display=I.text(raw)}
end

I.reasons={ownOnly="The game only shares this one for your own character.",zero="Not tracked by the game, or never counted yet.",notReported="The game has no value yet.",unsupported="This client does not have this statistic.",
    skipped="The game marked this statistic as hidden.",unreadable="The game returned a value that could not be read.",
    readError="The game's statistics API could not read this counter.",apiUnavailable="This client's statistics API is unavailable."}
function I.numeric(snapshot,key)
    return snapshot and snapshot.values and snapshot.values[key] and snapshot.values[key].number
end
-- Text for one value: money in coins, counts grouped, display-only text as is.
function I.value(snapshot,key,plain)
    local entry=snapshot and snapshot.values and snapshot.values[key]
    if not entry then return nil end
    if entry.number~=nil then
        return I.byKey[key] and I.byKey[key][4] and I.coins(entry.number,plain) or I.quantity(entry.number)
    end
    return entry.display
end
-- Short gold for headline tiles: 147g 20s, no copper.
function I.coins(n,plain)
    if n==nil then return nil end
    n=math.floor(n)
    local g,s,c=math.floor(n/10000),math.floor(n/100)%100,n%100
    local parts={}
    if g>0 then parts[#parts+1]=(plain and "%sg" or "%s|cffffd36ag|r"):format(I.quantity(g)) end
    if s>0 or (g>0 and c>0) then parts[#parts+1]=(plain and "%ds" or "%d|cffc9ced6s|r"):format(s) end
    if g==0 and (c>0 or s==0) then parts[#parts+1]=(plain and "%dc" or "%d|cffd08a4ec|r"):format(c) end
    if g>=1000 then parts={parts[1]} end
    return table.concat(parts," ")
end
-- Sum of several counters; nil only when every part is missing.
function I.sum(snapshot,...)
    local total,any=0,false
    for _,key in ipairs({...}) do
        local n=I.numeric(snapshot,key)
        if n then total=total+n;any=true end
    end
    return any and total or nil
end
function I.bossesKilled(snapshot)
    local killed=0
    for _,b in ipairs(I.bosses) do if (I.numeric(snapshot,b.key) or 0)>0 then killed=killed+1 end end
    return killed,#I.bosses
end
-- Learned professions: primary first, then secondary, highest skill first.
I.professionKeys={primary={"alchemy","blacksmithing","enchanting","engineering","herbalism","leatherworking","mining","skinning","tailoring"},
    secondary={"firstAid","cooking","fishing"}}
function I.professions(snapshot)
    local rows={}
    for _,group in ipairs({"primary","secondary"}) do
        local list={}
        for _,key in ipairs(I.professionKeys[group]) do
            local n=I.numeric(snapshot,key)
            if n and n>0 then list[#list+1]={key=key,label=I.byKey[key][3],n=n,primary=group=="primary"} end
        end
        table.sort(list,function(a,b)if a.n~=b.n then return a.n>b.n end return a.label<b.label end)
        for _,row in ipairs(list) do rows[#rows+1]=row end
    end
    return rows
end
function I.sourceStatus(snapshot)
    local client=snapshot and snapshot.build or I.build()
    return {client=client,checked=I.DATA_BUILDS[client]==true,selfAPI=type(GetStatistic)=="function",
        comparisonAPI=type(GetComparisonStatistic)=="function"}
end
function I.read(subject, own)
    local getter
    if own then getter=GetStatistic else getter=GetComparisonStatistic end
    local snapshot={guid=subject.guid,name=subject.name,realm=subject.realm,class=subject.class,classFile=subject.classFile,
        race=subject.race,faction=subject.faction,level=subject.level,guild=subject.guild,build=I.build(),at=GetServerTime(),
        own=own,values={},unavailable={},available=0}
    for _,field in ipairs(I.fields) do
        local valid=true
        if C_AchievementInfo and type(C_AchievementInfo.IsValidAchievement)=="function" then
            local ok,yes=pcall(C_AchievementInfo.IsValidAchievement,field[2]); valid=ok and yes
        end
        if field.ownOnly and not own then
            -- The client fills these from your own records; never show yours as theirs.
            snapshot.unavailable[field[1]]="ownOnly"
        elseif valid and type(getter)=="function" then
            local ok,raw,skip=pcall(getter,field[2])
            if ok and not (type(issecretvalue)=="function" and issecretvalue(raw)) and not skip then
                -- Some statistics are words ("Warsong Gulch"), kept as display text.
                if field.kind=="text" and type(raw)=="string" and raw~="" and raw~="--" and raw~="-" and #raw<=200 then
                    snapshot.values[field[1]]={display=I.text(raw)}
                else snapshot.values[field[1]]=I.entry(raw,field[4]) end
                snapshot.unavailable[field[1]]=(raw=="--" or raw=="-") and "zero" or (raw==nil or raw=="") and "notReported" or "unreadable"
            else snapshot.unavailable[field[1]]=not ok and "readError" or skip and "skipped" or "unreadable" end
        else snapshot.unavailable[field[1]]=not valid and "unsupported" or "apiUnavailable" end
        if snapshot.values[field[1]] then
            snapshot.available=snapshot.available+1;snapshot.unavailable[field[1]]=nil
        end
    end
    -- Answered = a number, or "--" (a counter Forever doesn't track or never moved).
    snapshot.answered=snapshot.available
    for _,reason in pairs(snapshot.unavailable) do if reason=="zero" then snapshot.answered=snapshot.answered+1 end end
    return snapshot
end
