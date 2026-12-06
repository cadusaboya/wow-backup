-- Private directory. Each origin owns its rows. Each customer has one local lease.
local _,A=...
local T,P,Q,I=A.UnionTransport,A.UnionProtocol,A.ServiceIdentity,A.ForeverIdentity
local F={peers={},members={},audience={},work={},first=1,last=0,count=0}
A.ListingFeed=F
local S=A.UnionProvider
if S and not Q.Solo() then _G.TWUPrivateDirectoryMulti=A end
function F.Primary(c)
    F.localName=c.me
    local multi=_G.TWUPrivateDirectoryMulti
    return not Q.Solo() or not (multi and multi.UnionProvider and multi.UnionProvider.db and multi.ListingFeed.localName==c.me and multi.ServiceIdentity.LocalAllowed(c))
end
function F.Reset(c)
    F.localName=c.me
    if F.scope==c.key then return end
    F.scope=c.key; F.peers={}; F.members={}; F.audience={}; F.work={}; F.first=1; F.last=0; F.count=0
    F.localOrigin=nil; F.package=nil; F.previous=nil; F.scan=nil; F.active=nil; F.dirty=true; F.changed=true
    F.nextHello=0; F.nextSweep=0; F.cleanAt=0; F.pendingHandoff=nil; F.confirmID=nil; F.nextReceipts=nil; F.receipts=nil; F.token=nil; F.forceFull=nil; F.delay=nil; F.referAt=nil
    F.pending=nil; F.stage=nil; F.assigned=nil; F.backup=nil; F.tried={}; F.contacted={}; F.checkAt=0; F.wantMap=true
    F.alternate=nil; F.nextAlternate=0
    F.probeAt={}; F.waitingBuy={}; F.nextBuyExpiry=nil; F.probes={}; F.verified={}; F.nextTry=0; F.alertJobs=nil; F.alertScan=nil
    F.trace={}; F.lastBuy=nil; F.lastPageQueued=nil; F.lastPageAccepted=nil
end
local function utc(at)
    return type(at)=="number" and at>=0 and at<=4102444800 and (date("!%H:%M:%S",at).." UTC") or "none"
end
function F.Trace(message)
    if A.Customer then A.Customer.Verbose(message) end
    if A.Verbose then A.Verbose(message) end
    local trace=F.trace
    if not trace then return end
    if #trace==16 then table.remove(trace,1) end
    trace[#trace+1]=utc(time()).." "..message
end
function F.RelayReport()
    local lines={"Private map relays at "..utc(time())}
    if S and S.Silenced() then
        lines[#lines+1]="This TWUMS character is silenced. G2G scanning and forwarding, the provider directory and version replies are paused."
    end
    if not F.scope then lines[#lines+1]="Directory has not started this session."; return lines end
    local function add(message) lines[#lines+1]=message end
    local function progress(stage)
        return stage and (stage.count.."/"..stage.total.." pages, rev "..stage.id) or "no partial map"
    end
    if S then
        local o,p=F.localOrigin,F.package
        add("Local publication "..(o and (o.rev.." at "..utc(o.builtAt)..", announcement last queued "..utc(o.helloAt)) or "none"))
        add("Relay map "..(p and (p.rev.." at "..utc(p.builtAt)..", "..(p.full and #p.full or 0).." full pages") or "none"))
        add(("Subscribers %d, map jobs waiting %d, transport queue %d, last map page queued %s"):format(
            F.count,math.max(0,F.last-F.first+1)+(F.active and 1 or 0),#T.queue,utc(F.lastPageQueued)))
        add("Last customer map request "..utc(F.lastBuy)..", last map page accepted by the send API "..utc(F.lastPageAccepted))
        for _,line in ipairs(o and o.lines or {}) do
            local row=P.CatalogRows(line)
            if row and row[1] then add("Local listing "..row[1].subject.." "..row[1].mode.." rev "..tostring(row[1].rev)) end
        end
        local names={}; for name in pairs(F.peers) do names[#names+1]=name end
        table.sort(names)
        for _,name in ipairs(names) do
            local peer=F.peers[name]
            add(name.." advertised "..(peer.advertised or "?").." at "..utc(peer.heardAt)..", applied "..(peer.rev or "none").." at "..utc(peer.appliedAt)..(peer.want and (", waiting "..progress(peer.stage)) or ""))
            for _,line in ipairs(peer.lines or {}) do
                local row=P.CatalogRows(line)
                if row and row[1] and row[1].mode=="active" then
                    add("  Active "..row[1].subject.." rev "..tostring(row[1].rev))
                end
            end
        end
    elseif F.CustomerReport then
        F.CustomerReport(add,utc,progress)
    end
    for _,entry in ipairs(F.trace or {}) do add(entry) end
    return lines
end
local initials={["Á"]="a",["á"]="a",["À"]="a",["à"]="a",["Ä"]="a",["ä"]="a",["Â"]="a",["â"]="a",
    ["É"]="e",["é"]="e",["È"]="e",["è"]="e",["Ë"]="e",["ë"]="e",["Í"]="i",["í"]="i",["Ñ"]="n",["ñ"]="n",
    ["Ö"]="o",["ö"]="o",["Ó"]="o",["ó"]="o",["Ø"]="o",["ø"]="o",["Ú"]="u",["ú"]="u",["Ü"]="u",["ü"]="u"}
local function normalized(name)
    return (name:lower():gsub("[\194-\244][\128-\191]+",initials))
end
local function group(name)
    local first=normalized(name):sub(1,1)
    if first<="e" then return 0 elseif first<="k" then return 1 elseif first<="r" then return 2 end
    return 3
end
local function score(customer,peer)
    -- Mix both names before ranking. Shared first names must not select the same relay.
    local xor=(bit or bit32).bxor
    local h=0.0
    local input=normalized(customer).."#"..normalized(peer)
    for i=1,#input do
        h=(h+input:byte(i))*1025.0%4294967296
        h=xor(h,math.floor(h/64))%4294967296.0
    end
    h=h*9.0%4294967296; h=xor(h,math.floor(h/2048))%4294967296
    return h*32769.0%4294967296
end
-- Only a scoped service whisper from this character establishes a worker version.
function F.ForgetWorker(name,mode)
    local v=F.verified and F.verified[name]
    if v and (not mode or mode==v.mode) then
        F.verified[name]=nil; F.peers[name]=nil; F.changed=true
    end
end
function F.ObserveWorker(c,name,mode,version)
    F.Reset(c)
    local old=F.verified[name]
    if old and (old.mode~=mode or old.version~=version) then
        F.peers[name]=nil; F.changed=true
    end
    F.verified[name]={mode=mode,version=version,expires=GetTime()+100}
    if A.GiveToGet and not Q.CurrentVersion(c,mode,version) then A.GiveToGet.ForgetVersion(c,name,mode) end
end
function F.CurrentPeer(c,name)
    local v=F.scope==c.key and F.verified and F.verified[name]
    return v and v.expires>GetTime() and Q.RelayAllowed(c,name,v.mode) and Q.CurrentVersion(c,v.mode,v.version) and not A.UnionControl.Blocked(name,c)
end
function F.BookRecipient(c,name)
    -- A customer and its relay can run on the same character. The local desk
    -- knows its own build and never processes a peer HELLO from itself.
    if S and name==c.me then
        return Q.LocalRelay(c) and Q.CurrentVersion(c,Q.Solo() and "S" or "M",A.version)
    end
    -- A rostered non-warlock can run TWUFTS alone. A known worker still has to
    -- meet its version floor. FETCH and ORIGIN always require a current peer.
    if Q.RosteredNonWarlock(c.key,name) then
        if A.UnionControl.Blocked(name,c) then return false end
        local worker=F.scope==c.key and F.verified and F.verified[name]
        if worker and worker.expires>GetTime() and not F.CurrentPeer(c,name) then return false end
    elseif c.list[name] then
        return F.CurrentPeer(c,name)
    end
    local g=A.GiveToGet
    return not g or not g.Declaration(c,name) or g.CanExchange(c,name)
end
function F.Candidates(c,customer,online)
    local candidates={}; local start=group(customer)
    local addresses=c.list
    if online then
        addresses={[c.me]=true}
        for name in pairs(F.peers) do if Q.RelayName(c,name) then addresses[name]=true end end
    end
    for name in pairs(addresses) do
        local row=F.peers[name]
        if (not online or name==c.me or row and row.expires>GetTime() and F.CurrentPeer(c,name))
            and not A.UnionControl.Blocked(name,c) then
            candidates[#candidates+1]={name=name,group=(group(name)-start)%4,score=score(customer,name)}
        end
    end
    table.sort(candidates,function(a,b)
        if a.group~=b.group then return a.group<b.group end
        if a.score~=b.score then return a.score>b.score end
        return a.name<b.name
    end)
    return candidates
end
function F.Pages(lines,limit,splitLong)
    local pages={}; local page=""
    for _,line in ipairs(lines) do
        if page~="" and #page+1+#line>limit then pages[#pages+1]=page; page="" end
        if #line>limit then
            if not splitLong or #line>2*(limit-1) then return end
            -- A multi-provider row can include two long UTF-8 names.
            pages[#pages+1]="+"..line:sub(1,limit-1)
            pages[#pages+1]="="..line:sub(limit)
        else
            page=page=="" and line or page..";"..line
        end
    end
    if page~="" or #pages==0 then pages[#pages+1]=page end
    return pages
end
function F.Stage(old,token,index,total,payload)
    index,total=tonumber(index),tonumber(total)
    if index<1 or index>total then return end
    if not old or old.id~=token then old={id=token,pages={},count=0,total=total} end
    if total~=old.total or old.pages[index] and old.pages[index]~=payload then return end
    if not old.pages[index] then old.pages[index]=payload; old.count=old.count+1 end
    return old,old.count==total
end
local function revision()
    local n=S.Revision()
    return n and string.format("%.0f",n)
end
local function own(c)
    if not F.localOrigin or F.dirty then
        F.dirty=nil
        local snap=Q.LocalAllowed(c) and S.PublicationSnapshot(c) or {signature="relay",rows={},unlisted={}}
        if not F.localOrigin or F.localOrigin.signature~=snap.signature then
            local lines={}
            for _,rows in ipairs({snap.rows,snap.unlisted}) do for _,row in ipairs(rows) do
                local raw=P.CatalogChunks({row},"0","0")
                if raw then lines[#lines+1]=raw[1] end
            end end
            local id=revision(); if not id then return end
            F.localOrigin={rev=id,signature=snap.signature,lines=lines,pages=F.Pages(lines,165),mode=Q.Solo() and "S" or "M",version=A.version,builtAt=time()}
            F.Trace("Published local listings rev "..id)
            F.changed=true; F.nextHello=0
        end
    end
    return F.localOrigin
end
function F.Row(c,actor,mode,version,line)
    if not I.Name(actor) or (mode~="S" and mode~="M") or not P.ServiceVersion(version) then return end
    local list=P.CatalogRows(line); local r=list and #list==1 and list[1]
    if not r or (mode=="S" and (actor~=r.subject or r.mode=="available"))
        or r.rev>(time()+300)*1000.0 or r.tipRev>(time()+300)*1000.0 or r.offlineSince>time()+300 then return end
    -- During a roster rollout, omit unknown characters without discarding
    -- independently authorized listings in the same book.
    local owners=A.UnionRoster.scopes[c.key]
    if not owners[actor] or not owners[r.subject] then return nil,"unknown character" end
    if not Q.ServiceAllowed(c,actor,mode) or not A.UnionRoster.summoners[c.key][r.subject]
        or owners[actor]~=owners[r.subject] or A.UnionControl.Blocked(r.subject,c) then return end
    return r
end
local function package(c)
    own(c)
    if F.package and not F.changed then return F.package end
    local rows={}
    local function append(actor,origin)
        for _,line in ipairs(origin.lines or {}) do
            local r=F.Row(c,actor,origin.mode,origin.version,line)
            if r then
                local author=actor==r.subject and "" or actor
                rows[actor.."^"..r.subject]=author.."^"..origin.mode..origin.version.."^"..line
            end
        end
    end
    if F.localOrigin then append(c.me,F.localOrigin) end
    for name,p in pairs(F.peers) do if p.expires>GetTime() and p.lines and F.CurrentPeer(c,name) then append(name,p) end end
    local keys,delta={},{}
    for k in pairs(rows) do keys[#keys+1]=k end
    table.sort(keys)
    local lines={}
    for _,k in ipairs(keys) do
        lines[#lines+1]=rows[k]
        if F.package and F.package.rows[k]~=rows[k] then delta[#delta+1]=rows[k] end
    end
    if F.package then
        for k in pairs(F.package.rows) do if not rows[k] then delta[#delta+1]="-"..k end end
        if #delta==0 then F.changed=nil; return F.package end
    end
    local id=revision(); if not id then return end
    F.previous=F.package and F.package.rev
    F.package={rev=id,rows=rows,full=F.Pages(lines,158,true),delta=F.Pages(delta,158,true),builtAt=time()}
    F.changed=nil; F.scan=1
    return F.package
end
local function schedule(sub)
    if sub.waiting then return end
    F.last=F.last+1; F.work[F.last]=sub; sub.waiting=true
end
-- The b- token advertises support for NO_BOOK without changing the BUY schema.
-- Older customers continue receiving ordinary pages for an empty directory.
local function noBook(name,token,rev,sub)
    if sub then sub.job=nil; sub.delivery=nil; sub.mapUntil=0 end
    if token:sub(1,2)~="b-" then return end
    local expires=GetTime()+12
    local function needed()
        return GetTime()<expires and (not sub or F.members[name]==sub and sub.token==token and sub.mapUntil==0)
    end
    return T.Send(name,"customer",needed,"NO_BOOK",token,rev or "0")
end
local function mapJob(sub,pack,base,initial)
    local delta=base==F.previous and pack.delta and #pack.delta<=512
    local pages=delta and pack.delta or pack.full
    if not pages or #pages>512 then return noBook(sub.name,sub.token,nil,sub) end
    sub.failures=0
    local token=sub.token
    local job={pack=pack,base=delta and base or "0",pages=pages,index=1,initial=initial,accepted=0}
    job.guard=function()
        return F.members[sub.name]==sub and sub.token==token and sub.delivery==job and sub.expires>GetTime()
            and (job.initial or sub.mapUntil>GetTime())
    end
    sub.job=job; sub.delivery=job
    schedule(sub)
end
-- A queued page can still expire, fail, or be replaced by a newer generation.
-- Use a revision as the subscriber's next delta base only after every native send succeeds.
if S then
    function S.PublicationSent(name,kind,fields,packet)
        if kind=="READY" then
            local sub=F.members[name]
            if sub and sub.token==fields[1] then sub.lastReadyAt=GetTime() end
            return
        end
        if kind~="PAGE" then return end
        local sub=F.members[name]
        local job=sub and sub.delivery
        if not job or packet.guard~=job.guard then return end
        sub.lastPageAt=GetTime()
        job.accepted=job.accepted+1
        if job.accepted==#job.pages then sub.sent=job.pack.rev; sub.delivery=nil end
    end
end
local function lease(c,name)
    return F.members[name]~=nil and F.members[name].expires>GetTime()
end
F.Leased=lease
local function assignment(c,sub)
    local backup,refer="0","0"; local best
    for _,v in ipairs(F.Candidates(c,sub.name,true)) do if v.name~=c.me then
        if backup=="0" then backup=v.name end
        local p=F.peers[v.name]
        if p and (not best or p.load<best.load) then best={name=v.name,load=p.load} end
    end end
    if best and F.count>best.load*1.5+25 then refer=best.name end
    return backup,refer
end
local function ready(c,sub,token,rev,assign)
    local backup,refer="0","0"
    if assign then backup,refer=assignment(c,sub) end
    return T.Send(sub.name,"customer",function() return F.members[sub.name]==sub and sub.token==token end,"READY",token,rev,backup,refer)
end
local function register(c,name,token)
    local sub=F.members[name]
    if not sub then
        if F.count>=15000 then return end
        sub={name=name,since=GetTime()}; F.members[name]=sub; F.count=F.count+1; F.audience[#F.audience+1]=sub
    end
    if sub.token~=token then
        sub.mapUntil=0; sub.sent=nil; sub.job=nil; sub.delivery=nil; sub.assign=nil
        sub.since=GetTime(); sub.lastBuyAt=nil; sub.lastReadyAt=nil; sub.lastPageAt=nil
    end
    sub.token=token; sub.expires=GetTime()+900
    return sub
end
function F.ReadEntry(entry)
    local actor,mode,version,line=entry:match("^([^%^]*)%^([MS])([%d%.]+)%^(.+)$")
    if actor=="" then actor=line:match("^([^,]+),") end
    return actor,mode,version,line
end
function F.HasWork()
    local alerts=A.SignedAlerts
    return F.active~=nil or F.first<=F.last or F.alertScan~=nil or alerts and alerts.jobs and alerts.head<=alerts.tail
end
function F.Pump()
    local c=T.Context(); if not c or not S or not S.db or not Q.LocalRelay(c) or not F.Primary(c) then return end
    F.Reset(c)
    if A.SignedAlerts and A.SignedAlerts.Pump and not F.alertTurn then
        F.alertTurn=A.SignedAlerts.Pump(c)
        if F.alertTurn then return end
    end
    F.alertTurn=nil
    local skips=0
    while F.active or F.first<=F.last do
        local sub=F.active
        if sub then F.active=nil else sub=F.work[F.first]; F.work[F.first]=nil; F.first=F.first+1 end
        sub.waiting=nil
        local job=sub.job
        skips=skips+1; if skips>=128 then if job then schedule(sub) end; return end
        if F.members[sub.name]==sub and job and (job.initial or sub.mapUntil>GetTime()) and sub.expires>GetTime() then
            local pack=job.pack; local token=sub.token
            local backup,refer="0","0"
            if job.index==1 and sub.assign then
                backup,refer=assignment(c,sub)
                if not P.Wire(c,"customer","PAGE",token,job.base,pack.rev,job.index,#job.pages,job.pages[job.index],backup,refer) then
                    ready(c,sub,token,pack.rev,true); backup,refer="0","0"
                end
            end
            local ok=T.Send(sub.name,"customer",job.guard,"PAGE",token,job.base,pack.rev,job.index,#job.pages,job.pages[job.index],backup,refer)
            if ok and job.index==1 then
                sub.assign=nil
                if A.Verbose then A.Verbose(job.initial and "Sending requested listing book." or "Sending updated listing book.",sub.name) end
            end
            if ok then job.index=job.index+1; F.lastPageQueued=time() end
            if job.index>#job.pages then sub.job=nil
            elseif ok then F.active=sub; sub.waiting=true
            else
                sub.failures=(sub.failures or 0)+1
                if sub.failures<3 then schedule(sub) else noBook(sub.name,token,nil,sub) end
            end
            return
        end
    end
    F.work={}; F.first=1; F.last=0
    if A.SignedAlerts then A.SignedAlerts.Pump(c) end
end
local function hello(c,name,priority)
    local origin=own(c); if not origin then return end
    local u,n=A.SignedAlerts.Revisions(c)
    if not T.Send(name,"provider",nil,"HELLO",origin.rev,F.count,u,n) then return end
    origin.helloAt=time()
    if priority then
        for _,q in ipairs(T.queue) do
            if q.kind=="HELLO" and q.name==name then q.priority=math.min(q.priority,priority) end
        end
    end
end
function F.DiscoverPeer(c,name)
    if not Q.Role(c,name) or not F.Primary(c) then return end
    F.Reset(c)
    if GetTime()>=(F.probeAt[name] or 0) then
        F.probeAt[name]=GetTime()+3; T.Send(name,"provider",nil,"HELLO_GET")
    end
end
function F.Receive(c,actor,kind,f,mode,version)
    F.Reset(c)
    if not S then return F.CustomerReceive(c,actor,kind,f,mode,version) end
    if not S.db or S.scope~=c.key then return end
    if mode=="C" then
        if kind=="RECEIPT_GET" then
            if S.CustomerUpdates then S.CustomerUpdates(actor) end
            local r=S.db.jobs[actor.."#"..f[1]]
            if r and r.phase=="paid" and r.customer==actor and not r.manual and T.Rate("receipt:"..actor,12) then
                S.ToCustomer(actor,r.id,"RECEIPT",r.id,r.subject,r.map,r.x,r.y,r.price,r.confirmed,r.receivedCopper or r.price,r.paidAt or r.confirmed)
            end
            return
        end
        if kind=="RELEASE" then
            local wait=F.waitingBuy[actor]
            if wait and wait.fields[1]==f[1] then F.waitingBuy[actor]=nil end
            local sub=F.members[actor]; if sub and sub.token==f[1] then F.members[actor]=nil; F.count=F.count-1 end
            return
        end
        if not T.Rate("directory:"..actor,12) then return end
        T.MarkOnline(actor,true)
        if kind=="PROBE" then
            if A.SignedAlerts.CustomerBlocked(c,version) then A.SignedAlerts.BookingRule(c,actor) end
            return T.Send(actor,"customer",function() return true end,"READY",f[1],"0","0","0")
        end
        if kind=="BUY" then F.lastBuy=time() end
        if kind=="BUY" and not F.BookRecipient(c,actor) then
            if f[1]:sub(1,2)=="b-" then
                local pack=package(c)
                if not pack or not next(pack.rows) then return noBook(actor,f[1]) end
            end
            local v=F.verified[actor]
            if c.list[actor] and (not v or v.expires<=GetTime()) then
                local expires=GetTime()+10
                F.waitingBuy[actor]={fields=f,expires=expires,customerVersion=version}
                F.nextBuyExpiry=math.min(F.nextBuyExpiry or expires,expires)
                F.DiscoverPeer(c,actor)
            else noBook(actor,f[1]) end
            return
        end
        if kind=="BUY" then F.waitingBuy[actor]=nil end
        local previous=F.members[actor]
        local fresh=not previous or previous.token~=f[1]
        local sub=register(c,actor,f[1])
        if not sub then
            if kind=="BUY" then noBook(actor,f[1]) end
            return
        end
        if fresh and S.CustomerUpdates then S.CustomerUpdates(actor) end
        if kind=="CHECK" then
            sub.lastCheckAt=GetTime()
            ready(c,sub,f[1],"0",fresh); A.SignedAlerts.Reconcile(c,actor,"customer",f[2],f[3])
        elseif kind=="BUY" then
            sub.lastBuyAt=GetTime(); sub.requestedRevision=f[2]
            local live=f[1]:sub(1,#P.liveBookPrefix)==P.liveBookPrefix
            sub.mapUntil=GetTime()+(live and P.bookLease or 30)
            local pack=package(c)
            A.SignedAlerts.Reconcile(c,actor,"customer")
            if not pack then return noBook(actor,f[1],nil,sub) end
            if f[1]:sub(1,2)=="b-" and not next(pack.rows) then return noBook(actor,f[1],pack.rev,sub) end
            if fresh then sub.assign=true end
            if f[2]==pack.rev then ready(c,sub,f[1],pack.rev,fresh) end
            if f[2]~=pack.rev then mapJob(sub,pack,f[2],true)
            else T.Count("directoryCacheHits"); sub.sent=pack.rev; sub.job=nil; sub.delivery=nil end
        end
        return
    end
    if actor==c.me then return end
    if kind=="HELLO_GET" then
        if T.Rate("worker-proof:"..actor,4) then hello(c,actor,-1) end
        return
    end
    if kind=="HELLO" then
        if not P.UInt(f[1],9000000000000) then return end
        F.ObserveWorker(c,actor,mode,version)
        local wait=F.waitingBuy[actor]; F.waitingBuy[actor]=nil
        if not A.ProviderDirectory.Peer(actor) then A.ProviderDirectory.Hello(actor) end
        local peer=F.peers[actor]
        if not peer then peer={}; F.peers[actor]=peer; hello(c,actor,-1) end
        if peer.mode~=mode or peer.version~=version then peer.lines=nil; peer.rev=nil; F.changed=true end
        peer.mode=mode; peer.version=version; peer.expires=GetTime()+100; peer.load=tonumber(f[2])
        peer.advertised=f[1]; peer.heardAt=time()
        A.SignedAlerts.Reconcile(c,actor,"provider",f[3],f[4])
        if not F.CurrentPeer(c,actor) then
            if wait then noBook(actor,wait.fields[1]) end
            return
        end
        if not peer.bookingSynced and mode=="M" and not Q.Solo() and c.list[actor]==c.group then
            peer.bookingSynced=true
            S.SyncTo(actor)
        end
        if wait then
            if wait.expires>GetTime() then F.Receive(c,actor,"BUY",wait.fields,"C",wait.customerVersion)
            else noBook(actor,wait.fields[1]) end
        end
        if peer.rev~=f[1] and (not peer.rev or tonumber(f[1])>=tonumber(peer.rev)) then
            if peer.want~=f[1] then peer.stage=nil end
            peer.want=f[1]; T.Send(actor,"provider",nil,"FETCH",f[1])
        end
    elseif kind=="FETCH" then
        local o=own(c); if o and o.rev==f[1] then for i,data in ipairs(o.pages) do
            T.Send(actor,"provider",nil,"ORIGIN",o.rev,i,#o.pages,data)
        end end
    elseif kind=="ORIGIN" then
        local peer=F.peers[actor]
        if not peer or peer.expires<=GetTime() or peer.want~=f[1] or peer.mode~=mode or peer.version~=version then return end
        local stage,done=F.Stage(peer.stage,f[1],f[2],f[3],f[4]); peer.stage=stage
        if done then
            local lines={}; local seen={}
            for _,payload in ipairs(stage.pages) do for line in payload:gmatch("[^;]+") do
                local row,reason=F.Row(c,actor,mode,version,line)
                if row then
                    if seen[row.subject] then return end
                    seen[row.subject]=true; lines[#lines+1]=line
                elseif reason~="unknown character" then return end
            end end
            peer.rev=f[1]; peer.lines=lines; peer.stage=nil; peer.want=nil; F.changed=true
            peer.appliedAt=time(); F.Trace("Received listings from "..actor.." rev "..peer.rev)
        end
    elseif kind=="ALERT" then return A.SignedAlerts.Receive(c,actor,f) end
end
function F.Tick()
    local c=T.Context(); if not c then return end
    F.Reset(c)
    if not S then return F.CustomerTick(c) end
    A.RelayChannel.ProviderTick(c)
    if not S.db or not Q.LocalRelay(c) or not F.Primary(c) or S.SkipSilenced() then return end
    local clock=GetTime(); F.nextCycle=clock+.5
    if F.nextBuyExpiry and clock>=F.nextBuyExpiry then
        F.nextBuyExpiry=nil
        for actor,wait in pairs(F.waitingBuy) do
            if wait.expires<=clock then
                F.waitingBuy[actor]=nil; noBook(actor,wait.fields[1])
            else
                F.nextBuyExpiry=math.min(F.nextBuyExpiry or wait.expires,wait.expires)
            end
        end
    end
    if clock>=F.nextSweep then
        F.nextSweep=clock+5
        for actor,p in pairs(F.peers) do
            if p.expires<=clock or not Q.RelayAllowed(c,actor,p.mode) or A.UnionControl.Blocked(actor,c) then F.peers[actor]=nil; F.changed=true
            elseif p.rev and not F.CurrentPeer(c,actor) then p.rev=nil; p.lines=nil; p.stage=nil; p.want=nil; F.changed=true end
        end
    end
    own(c)
    if clock>=F.nextHello then
        F.nextHello=clock+25+math.random(0,5)
        local visible=A.RelayChannel.Members(c)
        local changed=F.localOrigin~=F.announcedOrigin
        F.announcedOrigin=F.localOrigin
        if changed then
            for actor,peer in pairs(F.peers) do
                if (peer.load or 0)>0 and peer.expires>clock and F.CurrentPeer(c,actor) then visible[actor]=true end
            end
        end
        for actor in pairs(visible) do if actor~=c.me then
            local peer=F.peers[actor]
            hello(c,actor,changed and peer and (peer.load or 0)>0 and 2)
        end end
        for actor in pairs(c.list) do if actor~=c.me and not visible[actor] then
            -- A current rostered G2G reader can be visible before its private
            -- directory handshake. HELLO still proves the service version.
            local g=A.GiveToGet
            local peer=g and g.scope==c.key and g.peers[actor] and g.Peer(actor)
            if A.ProviderDirectory.Peer(actor) or peer and Q.ModeAllowed(c,actor,peer.mode) then hello(c,actor) end
        end end
    end
    local pack=package(c)
    if F.scan and pack then
        for _=1,128 do
            local sub=F.audience[F.scan]
            if not sub then F.scan=nil; break end
            F.scan=F.scan+1
            if F.members[sub.name]==sub and (sub.mapUntil or 0)>clock and sub.sent~=pack.rev and not (sub.delivery and sub.delivery.pack==pack) then
                mapJob(sub,pack,sub.sent,sub.job and sub.job.initial)
            end
        end
    end
    if clock>=F.cleanAt and not F.scan and not F.alertScan then
        F.cleanAt=clock+15
        local live={}
        for _,sub in ipairs(F.audience) do if F.members[sub.name]==sub then
            if sub.expires>clock then live[#live+1]=sub else F.members[sub.name]=nil; F.count=F.count-1 end
        end end
        F.audience=live
    end
end
