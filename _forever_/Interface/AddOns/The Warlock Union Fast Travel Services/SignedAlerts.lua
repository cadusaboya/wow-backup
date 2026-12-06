local _,A=...
local U,F,T,P,Q=A.UnionControl,A.ListingFeed,A.UnionTransport,A.UnionProtocol,A.ServiceIdentity
local H={}; A.SignedAlerts=H
local keys={"U","N","TWUS","TWUMS","TWUSAdvisory","TWUMSAdvisory"}
local function decode(c,wire)
    if type(wire)~="string" or #wire>560 or wire:find("[|~%c]") then return end
    local sig,body=wire:match("^([^!]+)!(.+)$")
    if not body then return end
    local scope,writer,kind,id,untilAt,payload=body:match("^TWUA1!([^!]+)!([^!]+)!([NU])!(%d+)!(%d+)!(.+)$")
    local rev=P.UInt(id,9000000000000); local expires=P.UInt(untilAt,4102444800)
    if scope~=c.key or not Q.Authority(c,writer) or not rev or rev>(time()+30)*1000.0 or not expires then return end
    local r={kind=kind,id=id,rev=rev,expires=expires,writer=writer,body=body,signature=sig,wire=wire}
    if kind=="N" then
        if expires~=math.floor(rev/1000)+300 or expires<=time() or not P.Encode("NOTICE",payload,rev,expires,writer) then return end
        r.text=payload
    elseif kind=="U" then
        local product,mode,version=payload:match("^(TWU[M]?S),([^,]+),([^,]+)$")
        if product=="TWUS" or product=="TWUMS" then r.kind=product; r.product=product
        else mode,version=payload:match("^([^,]+),([^,]+)$") end
        if expires~=0 or not P.Encode("UPDATE",mode,version,rev) then return end
        r.mode=mode; r.version=version
        if r.product and mode=="advisory" then r.kind=product.."Advisory" end
    else return end
    return r
end
local function records(c)
    local db=U.Store(c); if not db then return {} end
    if H.store~=db then
        H.store=db; H.current={}; H.parts={}; H.jobs={}; H.head=1; H.tail=0
        for _,kind in ipairs(keys) do
            local r=decode(c,type(db.signedAlerts)=="table" and db.signedAlerts[kind])
            if r and (r.kind==kind or r.product==kind) and A.VerifyDeveloperAlert(r.body,r.signature) then
                local old=H.current[r.kind]
                if not old or P.Newer(r,old) then H.current[r.kind]=r end
            end
        end
    end
    return H.current
end
function H.Revisions(c)
    local saved=records(c); local n=saved.N
    return saved.U and saved.U.rev or 0,n and n.expires>time() and n.rev or 0
end
function H.CustomerBlocked(c,version)
    local r=records(c).U
    return r and r.mode=="critical" and U.VersionLess(version,r.version)
end
if A.Customer then
    function U.UpdateNotice()
        local c=T.Context(); if not c then return end
        local r=records(c).U
        if r and r.mode~="clear" and U.VersionLess(A.version,r.version) then
            return r.mode=="critical" and U.critical or U.advisory,r.mode=="critical"
        end
    end
end
local function live(r) return r.expires==0 or time()<r.expires end
local function enqueue(c,name,role,r)
    if not r or not live(r) then return end
    if role=="customer" and not F.Leased(c,name) then return end
    local target=role=="customer" and F.members[name] or F.peers[name]
    if not target then return end
    target.alerts=target.alerts or {}
    if target.alerts[r.kind]==r.id then return end
    target.alerts[r.kind]=r.id
    H.tail=H.tail+1; H.jobs[H.tail]={name=name,role=role,row=r,page=1,target=target}
end
function H.BookingRule(c,name)
    local r=records(c).U
    if not r then return end
    local untilAt=GetTime()+10
    local size=193; local total=math.ceil(#r.wire/size)
    for page=1,total do T.Send(name,"customer",function() return GetTime()<untilAt and records(c).U==r end,
        "ALERT",r.rev,page,total,r.wire:sub((page-1)*size+1,page*size)) end
end
function H.Reconcile(c,name,role,u,n)
    local saved=records(c)
    for _,key in ipairs(keys) do
        local r=saved[key]; local known=tonumber(key=="U" and u or key=="N" and n or nil)
        local floor=r and r.product and saved[r.product]
        if r and live(r) and (r.mode~="advisory" or not floor or P.Newer(r,floor)) and (not known or known<r.rev) then
            local target=role=="customer" and F.members[name] or F.peers[name]
            if known and target and target.alerts and GetTime()>=(target.alertRetry or 0) then target.alerts[key]=nil end
            enqueue(c,name,role,r)
        end
    end
end
local function accept(c,r)
    local saved=records(c); local old=saved[r.kind]
    if old and (old.rev>r.rev or old.rev==r.rev and old.writer>=r.writer) then return false end
    if not A.VerifyDeveloperAlert(r.body,r.signature) then return false end
    saved[r.kind]=r; local db=U.Store(c)
    -- Migrate a previously stored reminder before replacing the old product slot.
    if r.product and saved[r.product.."Advisory"] and db.signedAlerts then
        db.signedAlerts[r.product.."Advisory"]=saved[r.product.."Advisory"].wire
    end
    db.signedAlerts=type(db.signedAlerts)=="table" and db.signedAlerts or {}; db.signedAlerts[r.kind]=r.wire
    if r.product then
        U.ApplyDeskRule(c,r.product,{mode=r.mode,version=r.version,rev=r.rev,writer=r.writer})
        if A.UnionProvider and Q.Authority(c,c.me) and r.writer==c.me then
            for name in pairs(c.list) do if name~=c.me and A.ProviderDirectory.Peer(name) then
                T.Send(name,"provider",nil,"DESK_UPDATE",r.product,r.mode,r.version,r.rev,r.writer)
            end end
        end
    elseif r.kind=="U" then
        db.update={mode=r.mode,version=r.version,rev=r.rev,writer=r.writer}
    end
    if A.Customer then
        if r.kind=="N" then A.Customer.Notice("The Warlock Union: "..r.text)
        elseif r.kind=="U" then local msg=U.UpdateNotice(); if msg then A.Customer.Notice(msg) end end
        T.Count("verifiedDeveloperAlerts"); A.Customer.Changed()
    else
        A.UnionProvider.ObserveRevision(r.writer,r.rev)
        if not r.product then F.alertScan=1 end; F.nextHello=0
        if r.writer==c.me then for actor in pairs(F.peers) do enqueue(c,actor,"provider",r) end end
    end
    return true
end
function H.Receive(c,actor,f)
    records(c)
    if A.UnionProvider and not (Q.Authority(c,actor) or F.peers[actor] and F.peers[actor].expires>GetTime()) then return end
    local id=tonumber(f[1])
    local src=H.parts[actor] or {}; H.parts[actor]=src
    for key,s in pairs(src) do if s.deadline<GetTime() then src[key]=nil end end
    local count=0; for _ in pairs(src) do count=count+1 end
    if not src[f[1]] and count>=#keys then return end
    local stage,done=F.Stage(src[f[1]],f[1],f[2],f[3],f[4]); src[f[1]]=stage
    if not stage then return end
    stage.deadline=GetTime()+25
    if done then
        src[f[1]]=nil
        local r=decode(c,table.concat(stage.pages))
        if r and r.rev==id and T.Rate("signed-alert:"..actor,8) then return accept(c,r) end
    end
end
function H.Pump(c)
    if not H.store or not H.jobs then return false end
    if F.alertScan and H.tail-H.head<8 then
        for _=1,8 do
            local sub=F.audience[F.alertScan]
            if not sub then F.alertScan=nil; break end
            F.alertScan=F.alertScan+1
            if F.members[sub.name]==sub and sub.expires>GetTime() then H.Reconcile(c,sub.name,"customer") end
        end
    end
    while H.head<=H.tail do
        local job=H.jobs[H.head]; H.jobs[H.head]=nil; H.head=H.head+1
        local r=job.row
        local function guard()
            return records(c)[r.kind]==r and live(r) and
                (job.role=="customer" and F.members[job.name]==job.target and F.Leased(c,job.name)
                or job.role=="provider" and F.peers[job.name]==job.target and job.target.expires>GetTime())
        end
        if guard() then
            local size=193; local total=math.ceil(#r.wire/size)
            local ok=T.Send(job.name,job.role,guard,"ALERT",r.rev,job.page,total,r.wire:sub((job.page-1)*size+1,job.page*size))
            if ok then job.page=job.page+1 else job.failures=(job.failures or 0)+1 end
            if job.page<=total and (job.failures or 0)<3 then H.tail=H.tail+1; H.jobs[H.tail]=job else job.target.alertRetry=GetTime()+15 end
            return true
        else T.Count("expiredAlertWork") end
    end
    H.head=1; H.tail=0
    return false
end
