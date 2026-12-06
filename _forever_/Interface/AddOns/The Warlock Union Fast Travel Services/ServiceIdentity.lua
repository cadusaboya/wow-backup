-- Release permissions and declared service mode are separate.
local _,A=...
local Q={roles={}}; A.ServiceIdentity=Q
function Q.Solo() return A.Product and A.Product.solo==true end
function Q.RosteredNonWarlock(scope,name)
    local flags=A.UnionRoster.summoners and A.UnionRoster.summoners[scope]
    return flags and flags[name]==false
end
function Q.Allowed(c,name,product)
    local r=A.UnionRoster
    if not c or type(name)~="string" or not r or r.schemaVersion~=3 or (product~="TWUS" and product~="TWUMS") then return false end
    local list=type(r.scopes)=="table" and r.scopes[c.key]
    local owner=type(list)=="table" and list[name]
    local scope=type(r.addonAccess)=="table" and r.addonAccess[c.key]
    local grant=type(scope)=="table" and scope[owner]
    local roles=type(r.summoners)=="table" and r.summoners[c.key]
    if type(owner)~="string" or type(grant)~="table"
        or type(grant.TWUS)~="boolean" or type(grant.TWUMS)~="boolean" then return false end
    return grant[product]==true and (product~="TWUS" or (type(roles)=="table" and roles[name]==true))
end
function Q.ModeAllowed(c,name,mode)
    return (mode=="S" and Q.Allowed(c,name,"TWUS")) or (mode=="M" and Q.Allowed(c,name,"TWUMS")) or false
end
function Q.LocalAllowed(c)
    if not A.UnionProvider and not A.ProviderGate then return false end
    if not c or not Q.Allowed(c,c.me,Q.Solo() and "TWUS" or "TWUMS") then return false end
    if Q.Solo() then
        local _,class=A.ForeverIdentity.Call(UnitClass,"player")
        return class=="WARLOCK"
    end
    return true
end
-- Directory membership gives a mage a route to carry listing books only.
function Q.RelayMage(c,name)
    local roster=A.UnionRoster
    local owner=c and roster.scopes[c.key] and roster.scopes[c.key][name]
    local grants=owner and roster.addonAccess[c.key] and roster.addonAccess[c.key][owner]
    if type(grants)~="table" or type(grants.TWUMS)~="boolean" or grants.TWUS~=true or not Q.RosteredNonWarlock(c.key,name) then return false end
    if name==c.me then
        local _,class=A.ForeverIdentity.Call(UnitClass,"player")
        local level=A.ForeverIdentity.Call(UnitLevel,"player")
        return class=="MAGE" and type(level)=="number" and level>=40
    end
    return A.RelayChannel and A.RelayChannel.Mage(c,name) or false
end
function Q.RelayAllowed(c,name,mode)
    return Q.ModeAllowed(c,name,mode) or mode=="S" and Q.RelayMage(c,name)
end
function Q.LocalRelay(c)
    return Q.LocalAllowed(c) or c and A.UnionProvider and Q.Solo() and Q.RelayMage(c,c.me)
end
function Q.RelayName(c,name)
    return Q.Role(c,name) or Q.RelayMage(c,name) and "S"
end
function Q.Authority(c,name)
    local r=A.UnionRoster; local list=c and r.scopes and r.scopes[c.key]
    local owner=list and list[name]
    local grants=c and type(r.developerGroups)=="table" and r.developerGroups[c.key]
    return owner~=nil and type(grants)=="table" and grants[owner]==true and Q.Allowed(c,name,"TWUMS") or false
end
function Q.Role(c,name)
    if not c or type(name)~="string" then return end
    if name==c.me and A.UnionProvider then
        if Q.LocalAllowed(c) then return Q.Solo() and "S" or "M" end
        return
    end
    local key=c.key..":"..name
    local r=Q.roles[key]
    if r and Q.ModeAllowed(c,name,r.mode) then return r.mode end
    Q.roles[key]=nil
    local root=A.UnionProvider and A.UnionProvider.root or A.Customer and A.Customer.db
    local db=root and root.scopes and root.scopes[c.key]
    local modes=db and type(db.serviceProducts)=="table" and db.serviceProducts
    local mode=modes and modes[name]
    if Q.ModeAllowed(c,name,mode) then return mode end
    if modes then modes[name]=nil end
    -- Legacy TWUMS peers need no declaration; TWUS-only owners can never become M.
    if Q.Allowed(c,name,"TWUMS") then return "M" end
    if Q.Allowed(c,name,"TWUS") then return "S" end
end
function Q.Apply(c)
    if not c or not c.list then return c end
    c.rosterList=c.rosterList or c.list
    local list={}
    if c.localMuted then
        local product=Q.Solo() and "TWUS" or "TWUMS"
        list[c.me]=Q.Allowed(c,c.me,product) and (Q.Solo() and ("summoner:"..c.me) or c.rosterList[c.me]) or ("local:"..c.me)
    elseif A.ProviderGate and not Q.LocalRelay(c) then
        -- Local ownership cannot grant a roster permission or a customer route.
        list[c.me]="local:"..c.me
    else
        for name,group in pairs(c.rosterList) do
            local mode=(not c.toWhisper or c.toWhisper[name]) and Q.Role(c,name)
            if mode then list[name]=mode=="S" and ("summoner:"..name) or group end
        end
        if A.UnionProvider and Q.Solo() and Q.RelayMage(c,c.me) then list[c.me]="local:"..c.me end
    end
    c.list=list; c.group=list[c.me]
    return c
end
function Q.Announce(name,role,guard)
    if not A.UnionProvider then return end
    return A.UnionTransport.Send(name,role,guard,"PRODUCT",Q.Solo() and "S" or "M")
end
function Q.Receive(prefix,data,channel,raw)
    local P,T,I=A.UnionProtocol,A.UnionTransport,A.ForeverIdentity
    local kind,f=P.Decode(prefix,data,channel)
    if kind~="PRODUCT" then return false end
    local c=T.Context(); local peer=c and I.Sender(c,raw)
    if A.UnionProvider and not Q.LocalAllowed(c) then return true end
    if not peer or peer==c.me or not Q.ModeAllowed(c,peer,f[1]) or not T.Rate("product:"..peer,10) then return true end
    Q.Remember(c,peer,f[1]); return true
end
function Q.Remember(c,peer,mode)
    if not Q.ModeAllowed(c,peer,mode) then return false end
    local k=c.key..":"..peer; local old=Q.Role(c,peer)
    Q.roles[k]={mode=mode,seen=GetTime()}
    local root=A.UnionProvider and A.UnionProvider.root or A.Customer and A.Customer.db
    local db=root and root.scopes and root.scopes[c.key]
    if db then db.serviceProducts=type(db.serviceProducts)=="table" and db.serviceProducts or {}; db.serviceProducts[peer]=mode end
    if old~=mode then
        Q.Apply(c)
        -- A mode change invalidates old listings and private queued traffic.
        if A.Customer and A.Customer.Unreachable then
            A.Customer.Unreachable(peer,true)
            -- Revisions and delists from the previous product do not order
            -- a different desk's independent per-character SavedVariables.
            A.Customer.listings[peer]=nil
            for _,rows in pairs(A.Customer.listings) do rows[peer]=nil end
            if db then
                if db.catalog then db.catalog[peer]=nil end
                if db.removed then db.removed[peer]=nil end
                if db.tipSettings then db.tipSettings[peer]=nil end
            end
        end
        if A.UnionProvider then A.UnionProvider.nextPoll=nil; A.UnionProvider.Publish(); A.UnionProvider.Changed() end
        if A.Customer then A.Customer.Changed() end
    end
    return true
end
