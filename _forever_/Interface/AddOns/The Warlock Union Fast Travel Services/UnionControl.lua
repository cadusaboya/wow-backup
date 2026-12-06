local _,A=...
local I,P,T=A.ForeverIdentity,A.UnionProtocol,A.UnionTransport
local U={}; A.UnionControl=U
U.advisory="Please update The Warlock Union Fast Travel Services on Curseforge"
U.critical="You must update The Warlock Union Fast Travel Services on Curseforge to continue requesting summons"
function U.Authority(c,name)
    return name~=nil and A.ServiceIdentity.Authority(c,name) or false
end
function U.Developer(c,name)
    if A.Product then return name~=nil and name~=c.me and U.Authority(c,name) or false end
    return U.Authority(c,name or c and c.me)
end
function U.Validate(root)
    if root.controls==nil then return true end
    if type(root.controls)~="table" then return false end
    for scope,data in pairs(root.controls) do
        if type(scope)~="string" or type(data)~="table" or type(data.bans)~="table" then return false end
        for name,r in pairs(data.bans) do
            if type(r)~="table" or not P.Encode("BAN",name,r.blocked and "1" or "0",r.rev) or not I.Name(r.writer) or type(r.blocked)~="boolean" then return false end
        end
        local n=data.notice
        if n and (type(n)~="table" or not P.Integer(n.rev,0,9000000000000) or not P.Integer(n.expires,0,4102444800) or not P.Encode("NOTICE",n.text,n.rev,n.expires,n.writer)) then return false end
        local r=data.update
        if r and (type(r)~="table" or not P.Encode("UPDATE",r.mode,r.version,r.rev) or not I.Name(r.writer)) then return false end
        for _,key in ipairs({"deskUpdates","deskMinimums"}) do
            local policies=data[key]
            if policies~=nil and type(policies)~="table" then return false end
            for product,rule in pairs(policies or {}) do
                if type(rule)~="table" or not P.Integer(rule.rev,0,9000000000000)
                    or not P.Encode("DESK_UPDATE",product,rule.mode,rule.version,rule.rev,rule.writer) then return false end
            end
        end
    end
    return true
end
function U.Store(c)
    c=c or T.Context(); if not c then return end
    local root=A.UnionProvider and A.UnionProvider.root or A.Customer and (A.Customer.controlRoot or A.Customer.db)
    if not root then return end
    root.controls=root.controls or {}; root.controls[c.key]=root.controls[c.key] or {bans={}}
    return root.controls[c.key]
end
function U.Blocked(name,c)
    c=c or T.Context(); local db=U.Store(c); local r=db and db.bans[name]
    return r and U.Developer(c,r.writer) and r.blocked or false
end
function U.VersionLess(a,b)
    local function parts(s) local x,y,z=tostring(s):match("^(%d+)%.(%d+)%.(%d+)"); return tonumber(x) or 0,tonumber(y) or 0,tonumber(z) or 0 end
    local x,y,z=parts(a); local p,q,r=parts(b)
    return x<p or (x==p and (y<q or (y==q and z<r)))
end
function U.UpdateNotice()
    local c=T.Context(); local db=U.Store(c); local r=db and db.update
    if not r or not U.Developer(c,r.writer) or r.mode=="clear" or not U.VersionLess(A.version,r.version) then return nil,false end
    return r.mode=="critical" and U.critical or U.advisory,r.mode=="critical"
end
function U.CanRequest()
    local text,critical=U.UpdateNotice(); return not critical,text
end
local deskProduct=A.Product and "TWUS" or "TWUMS"
function U.MinimumRule(c,product,db)
    db=db or U.Store(c)
    local latest=db and db.deskUpdates and db.deskUpdates[product]
    if latest and latest.mode~="advisory" and U.Authority(c,latest.writer) then return latest end
    local floor=db and db.deskMinimums and db.deskMinimums[product]
    if floor and U.Authority(c,floor.writer) then return floor end
end
local function deskRule(c)
    local s=A.UnionProvider
    local scope=c and c.key or s and s.scope
    local controls=s and s.root and s.root.controls
    if not scope then return end
    c=c or {key=scope}
    local db=controls and controls[scope]
    local floor=db and U.MinimumRule(c,deskProduct,db)
    if floor and floor.mode=="critical" and U.VersionLess(A.version,floor.version) then return floor end
    local policies=db and db.deskUpdates
    local r=policies and policies[deskProduct]
    if r and r.mode~="clear" and U.Authority(c or {key=scope},r.writer) and U.VersionLess(A.version,r.version) then return r end
end
function U.DeskBlocked(c)
    local r=deskRule(c)
    return r~=nil and r.mode=="critical"
end
function U.DeskNotice(c)
    local r=deskRule(c); if not r then return end
    local action=r.mode=="critical" and " required for new summons." or " update available."
    return deskProduct.." "..r.version..action.." Installed: "..(A.releaseVersion or A.version).."."
end
function U.ApplyDeskRule(c,product,r)
    local db=U.Store(c); if not db then return end
    db.deskUpdates=db.deskUpdates or {}
    local old=db.deskUpdates[product]
    local previous=U.MinimumRule(c,product,db)
    local newer=not old or not U.Authority(c,old.writer) or P.Newer(r,old)
    local floorChanged=r.mode~="advisory" and (not previous or P.Newer(r,previous))
    if not newer and not floorChanged then return end
    local wasBlocked=product==deskProduct and U.DeskBlocked(c)
    if floorChanged or previous then
        db.deskMinimums=db.deskMinimums or {}
        db.deskMinimums[product]=floorChanged and r or previous
    end
    if newer then db.deskUpdates[product]=r end
    local s=A.UnionProvider
    if not s then A.Customer.Changed(true); return end
    if A.ListingFeed then A.ListingFeed.changed=true end
    s.db.counter=math.max(s.db.counter,r.rev)
    if A.GiveToGet then A.GiveToGet.dirty=true end
    if product==deskProduct then
        local blocked=U.DeskBlocked(c)
        if blocked and not wasBlocked then
            A.ProviderAutomation.DisableAutoRequest()
            if A.RoundRobin then A.RoundRobin.Logout() end
        end
        local message=U.DeskNotice(c)
        if message then A.UnionUI.System(message)
        elseif wasBlocked then A.UnionUI.System(deskProduct.." can take new summons again.") end
        if blocked~=wasBlocked then
            if A.ListingFeed then A.ListingFeed.batch=nil; A.ListingFeed.nextCycle=nil end
            s.Publish()
            T.PruneQueue(c)
        end
    end
    s.Changed()
end
function U.ReceiveDeskRule(f,peer,c)
    if not c or not peer or peer==c.me or not A.UnionProvider.db or A.UnionProvider.scope~=c.key
        or not U.Developer(c,peer) or not U.Authority(c,f[5]) then return end
    local rev=tonumber(f[4])
    if rev>(time()+300)*1000.0 or not T.Rate("desk-update:"..peer,30) then return end
    U.ApplyDeskRule(c,f[1],{mode=f[2],version=f[3],rev=rev,writer=f[5]})
end
function U.Receive(kind,f,peer,c)
    if kind=="DESK_UPDATE" then U.ReceiveDeskRule(f,peer,c); return true end
    if kind~="BAN" then return false end
    if not peer or not U.Developer(c,peer) or not T.Rate("control:"..peer,100) then return true end
    local db=U.Store(c); if not db then return true end
    local r={rev=tonumber(f[3]),writer=peer}
    -- A future timestamp cannot indefinitely suppress subsequent developer changes.
    if r.rev>(time()+300)*1000.0 then return true end
    if kind=="BAN" then
        if not c.list[f[1]] then return true end
        r.blocked=f[2]=="1"
        if not P.Newer(r,db.bans[f[1]]) then return true end
        db.bans[f[1]]=r
        if A.ListingFeed then A.ListingFeed.changed=true end
    else
        r.mode=f[1]; r.version=f[2]
        if not P.Newer(r,db.update) then return true end
        db.update=r
    end
    if A.UnionProvider then A.UnionProvider.ObserveRevision(peer,r.rev) end
    if A.Customer then
        T.PruneQueue(c)
        A.Customer.Changed()
    elseif A.UnionProvider then
        local S=A.UnionProvider
        S.Publish(); S.Changed()
    end
    return true
end
function U.SendTo() end -- TWUS receives controls but has no authoring/relay functions.
