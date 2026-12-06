local _,A=...
local C,P,I,T=A.Customer,A.UnionProtocol,A.ForeverIdentity,A.UnionTransport
function C.Ledger(create,c)
    c=c or T.Context(); if not c or not C.db then return end
    if create==false and (not C.db.scopes or not C.db.scopes[c.key]) then return end
    C.db.scopes=C.db.scopes or {}; local db=C.db.scopes[c.key]
    if not db then db={history={},blacklist={},catalog={},directoryProtocol=5,authorizationRevision=A.UnionRoster.revision}; C.db.scopes[c.key]=db end
    db.history=db.history or {}; db.blacklist=db.blacklist or {}; db.catalog=db.catalog or {}; db.removed=db.removed or {}; db.declines=db.declines or {}
    db.timeouts=db.timeouts or {}
    return db,c
end
function C.SameLocation(a,b)
    if not a or not b then return false end
    local M=A.UnionMap; local left,right=M.Hub(a),M.Hub(b)
    return (left and right and left==right) or M.Near(a,b)
end
-- A first unanswered request opens a 60-second window with one further send.
-- The allowance is persisted and applies to the retry button and map clicks alike.
function C.TimeoutRecord(location,create)
    local db=C.Ledger(); if not db or not location then return end
    local hub=A.UnionMap.Hub(location); local count=0
    for key,r in pairs(db.timeouts) do
        if r.untilAt<=time() then db.timeouts[key]=nil
        else
            count=count+1
            if (hub and r.hub==hub) or A.UnionMap.Near(r,location) then return r end
        end
    end
    if not create or count>=10000 then return end
    local key=hub or ("point:"..location.map..":"..location.x..":"..location.y)
    local r={map=location.map,x=location.x,y=location.y,hub=hub,retries=0,untilAt=time()+60}
    db.timeouts[key]=r; return r
end
-- Per-character, per-scope retry history uses the same city/flight-point/proximity
-- grouping as the map. Prices, tiers, provider identities and zoom do not select it.
function C.RetryRecord(location,create)
    local db=C.Ledger(); if not db or not location then return end
    local M=A.UnionMap; local hub=M.Hub(location); local count=0
    for key,r in pairs(db.declines) do
        if r.untilAt>0 and r.untilAt<=time() then db.declines[key]=nil
        else
            count=count+1
            if (hub and r.hub==hub) or M.Near(r,location) then return r,key end
        end
    end
    if not create or count>=10000 then return end
    local key=hub or ("point:"..location.map..":"..location.x..":"..location.y)
    local r={map=location.map,x=location.x,y=location.y,hub=hub,count=0,untilAt=0}
    db.declines[key]=r; return r,key
end
function C.Cooldown(location)
    local r=C.RetryRecord(location,false)
    local timeout=C.TimeoutRecord(location,false)
    return math.max(r and r.untilAt-time() or 0,timeout and timeout.retries>=1 and timeout.untilAt-time() or 0,0)
end
function C.CooldownMessage(location)
    local seconds=C.Cooldown(location); if seconds<=0 then return end
    return string.format("You can request another summon at this location in %dm %02ds. Other locations are still available.",math.floor(seconds/60),seconds%60)
end
function C.RecordDecline(location)
    local r=C.RetryRecord(location,true); if not r then return end
    r.count=math.min(3,r.count+1)
    if r.count==3 then r.untilAt=time()+60; return C.CooldownMessage(location) end
    local remaining=3-r.count
    return "You can try this location "..remaining.." more "..(remaining==1 and "time" or "times").." before a 60-second cooldown."
end
function C.ClearDeclines(location)
    local _,key=C.RetryRecord(location,false); local db=C.Ledger()
    if key and db then db.declines[key]=nil end
end
function C.ClearRequestLimits(r)
    local db=r and C.db and C.db.scopes and C.db.scopes[r.scope]
    if not db or not r.location then return end
    local hub=A.UnionMap.Hub(r.location)
    for _,records in ipairs({db.declines or {},db.timeouts or {}}) do
        for key,record in pairs(records) do
            if (hub and record.hub==hub) or A.UnionMap.Near(record,r.location) then records[key]=nil end
        end
    end
end
function C.Filters()
    if not C.db then return {active=true,available=true,offline=false} end
    C.db.filters=C.db.filters or {active=true,available=true,offline=false}; return C.db.filters
end
function C.Remember(r)
    local db=C.Ledger(); if not db or not r.winner or not r.location then return end
    local old=db.history[r.id]; if old and old.paidAt then return end
    db.history[r.id]={id=r.id,scope=r.scope,winner=r.winner,subject=r.subject,price=r.price,location=P.Copy(r.location),started=r.started,confirmed=r.confirmedAt or (old and old.confirmed) or time(),state=r.state}
end
function C.RecordPaid(actor,id,amount,at,receipt)
    local db,c=C.Ledger(false); if not db then return false end
    local r=C.Active(); local h=db.history[id]
    if not h and r and r.id==id and (r.state=="confirmed" or r.state=="summoned") then h=r end
    if not h or not C.Expected(c,h,actor) or not P.Integer(amount,0,999999900) or not P.Integer(at,h.started,time()+300) then return false end
    if receipt and (receipt[2]~=h.subject or tonumber(receipt[3])~=h.location.map or tonumber(receipt[4])~=h.location.x or tonumber(receipt[5])~=h.location.y or tonumber(receipt[6])~=h.price or tonumber(receipt[7])<h.started or tonumber(receipt[7])>at) then return false end
    if h.paidAt then return h.receivedCopper==amount and h.paidAt==at end
    if h==r then C.Remember(r); h=db.history[id]; if not h then return false end end
    h.receivedCopper=amount; h.paidAt=at; h.state="paid"
    if receipt then h.confirmed=tonumber(receipt[7]) end
    if r and r.id==id then C.db.active=nil end
    if A.UnionUI and A.UnionUI.PaidThanks then A.UnionUI.PaidThanks() end
    C.Notice("Your warlock marked your summon as paid. Thank you!"); C.Changed(); return true
end
function C.Purchases()
    local db=C.Ledger(); local rows={}; if not db then return rows end
    for _,r in pairs(db.history) do if r.paidAt then rows[#rows+1]=r end end
    table.sort(rows,function(a,b) return a.paidAt==b.paidAt and a.id<b.id or a.paidAt>b.paidAt end); return rows
end
-- Old blacklist tables are retained as inert saved history. TWUB is independent.
local receive=C.Receive
function C.Receive(prefix,data,channel,raw)
    local kind,f=P.Decode(prefix,data,channel)
    if not P.ProviderMessage(kind) then return end
    local c=T.Context(); if not c or not C.db then return end
    local actor=I.Sender(c,raw); if not actor then return end
    if A.UnionControl and A.UnionControl.Receive(kind,f,actor,c) then return end
    if A.UnionControl and A.UnionControl.Blocked(actor,c) then return end
    if kind=="TIPS" then
        if c.list[f[1]]~=c.list[actor] or c.list[f[4]]~=c.list[actor] or not (A.UnionRoster.summoners[c.key] or {})[f[1]] then return end
        local db=C.Ledger(); if not db then return end
        db.tipSettings=db.tipSettings or {}
        local r={subject=f[1],enabled=f[2]=="1",rev=tonumber(f[3]),writer=f[4]}
        if r.rev>(time()+300)*1000.0 or not P.Newer(r,db.tipSettings[r.subject]) or not T.Rate("tips:"..actor,100) then return end
        db.tipSettings[r.subject]=r; C.Changed(); return
    elseif kind=="UNLIST" then
        if C.polls[actor]~=f[1] or c.list[f[2]]~=c.list[actor] then return end
        local db=C.Ledger(); local rev=tonumber(f[3]); local old=db.catalog[f[2]]
        if (old and old.rev>rev) or (db.removed[f[2]] and db.removed[f[2]]>=rev) or not T.Rate("unlist:"..actor,100) then return end
        db.removed[f[2]]=rev; db.catalog[f[2]]=nil
        for _,entries in pairs(C.listings) do local e=entries[f[2]]; if e and e.rev<=rev then entries[f[2]]=nil end end
        -- Keep snapshot wire counts intact while removing only the delisted row.
        for _,stage in pairs(C.stages) do local e=stage.rows[f[2]]; if e and e.rev<=rev then stage.rows[f[2]]=nil end end
        C.Changed(); return
    elseif kind=="PAID" then C.RecordPaid(actor,f[1],tonumber(f[2]),tonumber(f[3])); return
    elseif kind=="RECEIPT" then C.RecordPaid(actor,f[1],tonumber(f[8]),tonumber(f[9]),f); return end
    receive(prefix,data,channel,raw)
end

function C.ValidateLedger(db)
    if db.filters~=nil then
        if type(db.filters)~="table" then return false end
        for _,key in ipairs({"active","available","offline"}) do if type(db.filters[key])~="boolean" then return false end end
    end
    if db.scopes~=nil and type(db.scopes)~="table" then return false end
    for scope,data in pairs(db.scopes or {}) do
        if type(scope)~="string" or #scope>80 or type(data)~="table" then return false end
        for _,key in ipairs({"history","catalog","blacklist","removed","declines","timeouts"}) do if data[key]~=nil and type(data[key])~="table" then return false end end
        if data.tipSettings~=nil and type(data.tipSettings)~="table" then return false end
        for subject,r in pairs(data.tipSettings or {}) do
            if type(r)~="table" or subject~=r.subject or not I.Name(subject) or not I.Name(r.writer) or type(r.enabled)~="boolean" or not P.Integer(r.rev,0,9000000000000) then return false end
        end
        local n=0
        for id,h in pairs(data.history or {}) do
            n=n+1; if n>10000 or type(h)~="table" or id~=h.id or not P.ID(id) or h.scope~=scope or not I.Name(h.winner) or not I.Name(h.subject) or not P.Integer(h.price,0,999999900) or not P.Integer(h.started,0,4102444800) or not P.Integer(h.confirmed,0,4102444800) or type(h.location)~="table" then return false end
            local p=h.location; if not P.Integer(p.map,1,99999) or not P.Integer(p.x,0,10000) or not P.Integer(p.y,0,10000) then return false end
            if h.paidAt and (not P.Integer(h.paidAt,h.started,4102444800) or not P.Integer(h.receivedCopper,0,999999900)) then return false end
        end
        n=0; for key,r in pairs(data.blacklist or {}) do
            if type(r)=="table" and r.reason~=nil and not P.BlacklistReason(r.reason) then return false end
            n=n+1; if n>10000 or type(r)~="table" or not I.Name(r.issuer) or not P.ID(r.id) or key~=r.issuer.."#"..r.id or type(r.active)~="boolean" or not P.Encode("BLOCK",r.issuer,r.id,r.active and "1" or "0",r.at) then return false end
        end
        for subject,r in pairs(data.catalog or {}) do
            if type(r)~="table" or subject~=r.subject or not I.Name(r.actor) or not P.Encode("LIST","check","check",subject,r.map,r.x,r.y,r.price,r.rev,r.mode,r.offlineSince or 0) then return false end
        end
        n=0; for key,r in pairs(data.declines or {}) do
            n=n+1
            if n>10000 or type(key)~="string" or #key>80 or type(r)~="table" or not P.Integer(r.map,1,99999)
                or not P.Integer(r.x,0,10000) or not P.Integer(r.y,0,10000) or not P.Integer(r.count,1,3)
                or not P.Integer(r.untilAt,0,4102444800) or ((r.count==3)~=(r.untilAt>0))
                or (r.hub~=nil and (type(r.hub)~="string" or not (r.hub:match("^city:%d+$") or r.hub:match("^flight:%d+$")))) then return false end
        end
        n=0; for key,r in pairs(data.timeouts or {}) do
            n=n+1
            if n>10000 or type(key)~="string" or #key>80 or type(r)~="table" or not P.Integer(r.map,1,99999)
                or not P.Integer(r.x,0,10000) or not P.Integer(r.y,0,10000) or not P.Integer(r.retries,0,1)
                or not P.Integer(r.untilAt,1,4102444800)
                or (r.hub~=nil and (type(r.hub)~="string" or not (r.hub:match("^city:%d+$") or r.hub:match("^flight:%d+$")))) then return false end
        end
        for subject,rev in pairs(data.removed or {}) do if not I.Name(subject) or not P.Integer(rev,0,9000000000000) then return false end end
    end
    return true
end

function C.MinimapHidden()
    return type(TWUFTSAccountDB)=="table" and TWUFTSAccountDB.hideMinimapIcon==true
end
function C.SetMinimapHidden(hidden)
    if type(hidden)~="boolean" then return false end
    if type(TWUFTSAccountDB)~="table" then TWUFTSAccountDB={} end
    TWUFTSAccountDB.hideMinimapIcon=hidden
    return true
end

function C.AppearanceStore()
    -- Optional local preference handoff only; no provider records enter the customer protocol.
    if type(FTServiceDB)=="table" and FTServiceDB.schema==1 and type(FTServiceDB.scopes)=="table" then return FTServiceDB end
    if type(TWUFTSAccountDB)~="table" then TWUFTSAccountDB={} end
    return TWUFTSAccountDB
end
function C.Appearance()
    local settings=C.AppearanceStore(); local size=settings.mapIconSize; local opacity=settings.mapIconOpacity
    return {mapIconSize=P.Integer(size,6,40) and size or 18,mapIconOpacity=type(opacity)=="number" and opacity>=.2 and opacity<=1 and opacity or 1}
end
function C.SaveAppearance(size,opacity)
    if not P.Integer(size,6,40) or not P.Integer(opacity,20,100) then return false end
    local settings=C.AppearanceStore(); settings.mapIconSize=size; settings.mapIconOpacity=opacity/100
    C.Changed(); return true
end

function C.Tips(subject)
    local db=C.Ledger(false); local r=db and db.tipSettings and db.tipSettings[subject]
    return r~=nil and r.enabled==true
end
