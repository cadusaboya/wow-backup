local _,A=...
if A.RequestReset then return end
local Q={}; A.RequestReset=Q
local P,T,I=A.UnionProtocol,A.UnionTransport,A.ForeverIdentity
local S,C=A.UnionProvider,A.Customer
local floor=math.floor
-- Gregorian UTC arithmetic: independent of realm and operating-system time zones.
local function days(y,m,d)
    y=y-(m<=2 and 1 or 0)
    local era=floor(y/400); local yo=y-era*400
    local mp=m+(m>2 and -3 or 9)
    return era*146097+yo*365+floor(yo/4)-floor(yo/100)+floor((153*mp+2)/5)+d-1-719468
end
local function offset(stamp)
    local y=1970+floor(stamp/31556952)
    while stamp<days(y,1,1)*86400.0 do y=y-1 end
    while stamp>=days(y+1,1,1)*86400.0 do y=y+1 end
    -- America/Chicago, US rules since 2007: second Sunday March / first Sunday November.
    local march=days(y,3,1); local november=days(y,11,1)
    local start=(march+(7-(march+4)%7)%7+7)*86400.0+8*3600
    local finish=(november+(7-(november+4)%7)%7)*86400.0+7*3600
    return stamp>=start and stamp<finish and 5 or 6
end
function Q.Latest(stamp)
    if Q.latestAt==stamp then return Q.latestValue end
    local day=floor((stamp-offset(stamp)*3600)/86400)
    day=day-(day+2)%7 -- Tuesday; epoch day zero was Thursday
    local candidate=day*86400.0+8*3600
    candidate=candidate+offset(candidate+14*3600)*3600
    if candidate>stamp then
        day=day-7; candidate=day*86400.0+8*3600
        candidate=candidate+offset(candidate+14*3600)*3600
    end
    Q.latestAt=stamp; Q.latestValue=candidate
    return candidate
end
function Q.Created(id,fallback)
    local stamp=type(id)=="string" and tonumber(id:match("^(%d+)%-"))
    if P.Integer(stamp,946684800,4102444800) then return stamp end
    if P.Integer(fallback,1,4102444800) then return fallback end
end
local function own(c,name) return c and c.group and c.list[name]==c.group end
local live={requested=true,offered=true,confirmed=true,summoned=true}
function Q.FreshConfirmed(r)
    local phase=r and (r.phase or r.state)
    local at=r and (r.confirmed or r.confirmedAt or r.started)
    return (phase=="confirming" or phase=="confirmed" or phase=="summoned") and type(at)=="number" and time()<at+P.confirmedTimeout
end
if S then
    local function customerSend(customer,kind,...)
        local c=S.Context(); if not c then return false end
        return T.Send(customer,"customer",function(ctx,name)
            return name==customer and ctx.key==c.key and ctx.me==c.me and ctx.group==c.group
        end,kind,...)
    end
    local function sendReset(peer,r)
        T.Send(peer,"provider",nil,"RESET_PEER",r.customer,r.cutoff,r.rev,r.writer)
    end
    function Q.Blocked(customer,id,fallback)
        if not S.db then return false end
        if S.db.cleared and S.db.cleared[customer.."#"..id] then return true end
        local stamp=Q.Created(id,fallback)
        if not stamp then return false end
        if stamp<Q.Latest(time()) and not Q.FreshConfirmed(S.db.jobs[customer.."#"..id]) then return true end
        local r=S.db.customerResets and S.db.customerResets[customer]
        local c=S.Context()
        return r and own(c,r.writer) and stamp<=r.cutoff or false
    end
    function Q.Purge(customer,cutoff,inclusive,notify)
        local c=S.Context(); if not c or not S.db then return end
        local db=S.db; db.cleared=db.cleared or {}; db.requestHistory=db.requestHistory or {}
        local rows={}
        for _,source in ipairs({db.requestHistory,db.pending,S.incoming,db.jobs}) do
            for k,r in pairs(source) do
                if own(c,r.subject) and (not customer or r.customer==customer) and r.phase~="paid" then
                    local stamp=Q.Created(r.id,r.confirmed)
                    if not stamp or stamp<cutoff or (inclusive and stamp==cutoff) then
                        if not customer and Q.FreshConfirmed(r) then
                            rows[k]=nil
                            local retryAt=(r.confirmed or r.confirmedAt or r.started)+P.confirmedTimeout
                            db.resetDeferredAt=math.min(db.resetDeferredAt or retryAt,retryAt)
                        else rows[k]=r end
                    end
                end
            end
        end
        local revision
        for k,r in pairs(rows) do
            -- A stale pending copy must never overwrite an already-paid job.
            if db.jobs[k] and db.jobs[k].phase=="paid" then
                db.pending[k]=nil; S.incoming[k]=nil
            elseif not db.cleared[k] or live[r.phase] or db.pending[k] or S.incoming[k] then
                revision=revision or S.Revision()
                if not revision then break end
                local active=live[r.phase]
                r=P.Copy(r); r.writer=c.me; r.rev=revision
                if active then r.phase="cancelled" end
                if db.jobs[k] then
                    db.jobs[k]=r
                    if active and notify then S.BroadcastJob(r) end
                else
                    r.untilAt=r.untilAt or time(); r.token=r.token or "0"
                    S.Archive(r,r.phase)
                end
                db.cleared[k]={id=r.id,customer=r.customer,rev=revision,writer=c.me}
                db.pending[k]=nil; S.incoming[k]=nil
                if active and notify then
                    if not r.manual then customerSend(r.customer,"CANCEL",r.id) end
                    for peer,g in pairs(c.list) do
                        if peer~=c.me and g==c.group then
                            if not db.jobs[k] then
                                local cancelled=P.Copy(r); cancelled.phase="cancelled"; cancelled.untilAt=time()+120
                                S.SendPending(peer,cancelled)
                            end
                            T.Send(peer,"provider",nil,"CLEAR",r.id,r.customer,revision,c.me)
                        end
                    end
                end
            end
        end
        local u=A.RequestUI
        if u then
            for j=#(u.queue or {}),1,-1 do if not customer or u.queue[j].customer==customer then table.remove(u.queue,j) end end
            if u.frame and u.frame:IsShown() and (not customer or u.frame.customer:GetText()==customer) then u.frame:Hide() end
        end
        S.Changed()
    end
    function Q.Check()
        if Q.busy or not S.db then return end
        if Q.checkedDb==S.db and Q.checkedAt==time() then return end
        Q.checkedDb=S.db; Q.checkedAt=time()
        Q.busy=true
        local c=S.LocalScope(); local db=S.db
        if c and db then
            db.customerResets=db.customerResets or {}
            local cutoff=Q.Latest(time())
            if not db.resetWeek or db.resetWeek<cutoff or (db.resetDeferredAt and db.resetDeferredAt<=time()) then
                db.resetWeek=cutoff; db.resetDeferredAt=nil; Q.Purge(nil,cutoff,false,true)
            end
        end
        Q.busy=false
    end
    local use=S.UseScope
    function S.UseScope(scope) use(scope); Q.Check() end
    local init=S.Init
    function S.Init(root)
        Q.checkedDb=nil; Q.checkedAt=nil
        if type(root)=="table" and type(root.scopes)=="table" then
            for _,db in pairs(root.scopes) do if type(db)=="table" then
                local valid=(db.resetWeek==nil or P.Integer(db.resetWeek,0,4102444800)) and (db.resetDeferredAt==nil or P.Integer(db.resetDeferredAt,0,4102444800))
                if db.customerResets~=nil and type(db.customerResets)~="table" then valid=false end
                if valid then for name,r in pairs(db.customerResets or {}) do
                    if type(r)~="table" or name~=r.customer or not P.Encode("RESET_PEER",name,r.cutoff,r.rev,r.writer) then valid=false; break end
                end end
                if not valid then S.db=nil; S.root=nil; S.error="Invalid saved request resets; retained."; return nil end
            end end
        end
        local result=init(root); Q.Check(); return result
    end
    function S.ClearCustomer(customer)
        if type(customer)~="string" or not I.Readable(customer) then return false,"Enter the customer's complete character name." end
        customer=customer:match("^%s*(.-)%s*$")
        local c=S.Context()
        if not c or not S.db or not I.Name(customer) or customer==c.me then return false,"Enter the customer's complete character name." end
        local rev=S.Revision(); if not rev then return false,"Service revision capacity reached." end
        local r={customer=customer,cutoff=time(),rev=rev,writer=c.me}
        S.db.customerResets=S.db.customerResets or {}; S.db.customerResets[customer]=r
        Q.Purge(customer,r.cutoff,true,true)
        for peer,g in pairs(c.list) do if peer~=c.me and g==c.group then sendReset(peer,r) end end
        customerSend(customer,"RESET_CUSTOMER",customer,r.cutoff,r.rev,r.writer)
        T.PruneQueue(); return true
    end
    local sync=S.SyncTo
    function S.SyncTo(peer)
        local c=S.Context()
        if c and S.db and own(c,peer) and A.ProviderDirectory.Peer(peer) then
            local rows={}
            for _,r in pairs(S.db.customerResets or {}) do
                if own(c,r.writer) and r.cutoff>=Q.Latest(time()) then rows[#rows+1]=r end
            end
            table.sort(rows,function(a,b) return a.cutoff>b.cutoff end)
            Q.cursors=Q.cursors or {}; local index=Q.cursors[peer] or 1
            for _=1,math.min(8,#rows) do if index>#rows then index=1 end; sendReset(peer,rows[index]); index=index+1 end
            Q.cursors[peer]=index
        end
        sync(peer)
    end
    local updates=S.CustomerUpdates
    function S.CustomerUpdates(customer)
        local r=S.db and S.db.customerResets and S.db.customerResets[customer]
        local c=S.Context()
        if r and own(c,r.writer) and r.cutoff>=Q.Latest(time()) then customerSend(customer,"RESET_CUSTOMER",customer,r.cutoff,r.rev,r.writer) end
        if updates then updates(customer) end
    end
    local receive=S.Receive
    function S.Receive(prefix,data,channel,raw)
        Q.Check()
        local kind,f=P.Decode(prefix,data,channel)
        if not kind then return end
        local c=S.Context(); if not c or not S.db then return end
        if kind=="RESET_PEER" then
            local peer=I.Sender(c,raw)
            if not own(c,peer) or not own(c,f[4]) or not A.ProviderDirectory.Peer(peer) or A.UnionControl.Blocked(peer,c)
                or tonumber(f[2])>time()+5 or tonumber(f[3])>(time()+300)*1000.0 or not T.Rate("reset:"..peer,20) then return end
            local r={customer=f[1],cutoff=tonumber(f[2]),rev=tonumber(f[3]),writer=f[4]}
            local old=S.db.customerResets[r.customer]
            if (not old or r.cutoff>=old.cutoff) and P.Newer(r,old) then
                S.db.customerResets[r.customer]=r; S.ObserveRevision(peer,r.rev); Q.Purge(r.customer,r.cutoff,true,false)
                customerSend(r.customer,"RESET_CUSTOMER",r.customer,r.cutoff,r.rev,r.writer)
            end
            return
        end
        local customer,id,stamp
        if kind=="JOB" or kind=="M_JOB" or kind=="PEND" then
            if (kind=="JOB" or kind=="M_JOB") and f[9]=="paid" then return receive(prefix,data,channel,raw) end
            customer,id,stamp=f[2],f[1],(kind~="PEND" and tonumber(f[8]) or nil)
        elseif kind=="REQ" or kind=="YES" or kind=="ARRIVE" or kind=="RESTORE" then
            customer,id=I.Customer(c,raw),f[1]; if kind=="RESTORE" then stamp=tonumber(f[7]) end
        elseif kind=="PROMPT" then customer,id=f[3],f[1] end
        if customer and Q.Blocked(customer,id,stamp) then
            -- Older customers understand CANCEL even when they do not understand
            -- RESET_CUSTOMER. Reply to their own stale recovery/request only.
            if (kind=="REQ" or kind=="YES" or kind=="ARRIVE" or kind=="RESTORE")
                and T.Rate("reset-reply:"..customer,2) then customerSend(customer,"CANCEL",id) end
            return
        end
        receive(prefix,data,channel,raw)
        -- Replayed archives are accounting history, never new actionable requests.
        if kind=="ARCHIVE" and Q.Blocked(f[2],f[1]) then
            local k=f[2].."#"..f[1]; local r=S.db.requestHistory[k]
            if r and own(c,r.writer) then S.db.cleared[k]=S.db.cleared[k] or {id=r.id,customer=r.customer,rev=r.rev,writer=r.writer}; S.Changed() end
        end
    end
    local tick=S.Tick
    function S.Tick() Q.Check(); tick() end
else
    function Q.Check()
        if Q.busy or not C or not C.db then return end
        Q.busy=true
        local cutoff=Q.Latest(time()); local r=C.Active()
        if not C.db.resetWeek or C.db.resetWeek<cutoff then
            C.db.resetWeek=cutoff
            if not r or (r.started<cutoff and not Q.FreshConfirmed(r)) then C.Cancel() end
            for _,scope in pairs(C.db.scopes or {}) do
                scope.declines={}; scope.timeouts={}
            end
        elseif r and r.started<cutoff and not Q.FreshConfirmed(r) then C.Cancel() end
        Q.busy=false
    end
    local init=C.Init
    function C.Init(db)
        if type(db)=="table" and db.resetWeek~=nil and not P.Integer(db.resetWeek,0,4102444800) then
            C.db=nil; C.error="Invalid saved request reset; retained."; return nil
        end
        local result=init(db); if result then Q.Check() end; return result
    end
    local request=C.Request
    function C.Request(...) Q.Check(); return request(...) end
    local tick=C.Tick
    function C.Tick() Q.Check(); tick() end
    local receive=C.Receive
    function C.Receive(prefix,data,channel,raw)
        Q.Check()
        local kind,f=P.Decode(prefix,data,channel)
        if kind~="RESET_CUSTOMER" then return receive(prefix,data,channel,raw) end
        local ctx=T.Context(); local peer=ctx and I.Sender(ctx,raw)
        if not peer or f[1]~=ctx.me or ctx.list[f[4]]~=ctx.list[peer] or A.UnionControl.Blocked(peer,ctx)
            or tonumber(f[2])>time()+5 or tonumber(f[3])>(time()+300)*1000.0 then return end
        local r=C.Active()
        if not r then
            if C.timeout and C.timeout.scope==ctx.key then C.Cancel() end
            return
        end
        if r.scope~=ctx.key or r.started>tonumber(f[2]) then return end
        local expected=C.Expected(ctx,r,peer)
        if not r.winner then
            for candidate in pairs(r.candidates) do if ctx.list[candidate]==ctx.list[peer] then expected=true; break end end
        end
        if expected then C.Cancel("The provider cleared your summon requests. You can request another summon.") end
    end
end
-- Discard old operations before dequeue, including restores with no active guard.
-- Keep cancellation notices, discovery, receipts and paid accounting records.
local providerOps={JOB=true,M_JOB=true,PEND=true,OFFER=true,ACK=true,TICKET=true,SEEN=true,DONE=true,PROMPT=true}
local customerOps={REQ=true,YES=true,RESTORE=true,ARRIVE=true}
local invalid=T.InvalidQueued
function T.InvalidQueued(q,ctx,clock)
    local reason=invalid(q,ctx,clock); if reason then return reason end
    local kind=q.kind or P.Decode(P.prefix,q.body,"WHISPER")
    if not (C and customerOps[kind] or S and providerOps[kind]) then return end
    local _,f=P.Decode(P.prefix,q.body,"WHISPER")
    if not f then return "invalid request message" end
    if C and (kind=="REQ" or kind=="YES" or kind=="RESTORE" or kind=="ARRIVE") then
        local r=C.Active()
        if not r or r.id~=f[1] or r.started<Q.Latest(time()) then return "request cleared" end
    elseif S then
        local customer,id,stamp
        if kind=="JOB" or kind=="M_JOB" or kind=="PEND" then
            if f[9]~="confirmed" and f[9]~="summoned" and f[9]~="requested" and f[9]~="offered" then return end
            customer,id,stamp=f[2],f[1],kind~="PEND" and tonumber(f[8]) or nil
        elseif kind=="OFFER" or kind=="ACK" or kind=="TICKET" or kind=="SEEN" or kind=="DONE" then customer,id=q.name,f[1]
        elseif kind=="PROMPT" then customer,id=f[3],f[1] end
        if customer and Q.Blocked(customer,id,stamp) then return "request cleared" end
    end
end
