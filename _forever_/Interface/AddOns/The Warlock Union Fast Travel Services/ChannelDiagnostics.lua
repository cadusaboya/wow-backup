-- Local, session-only observations. Reading a report never joins, pings or buys.
local _,A=...
local D={loadedAt=GetTime(),loadedUTC=time()}; A.ChannelDiagnostics=D
local session=TWUChannelSlotSession
session.diagnosticSources=session.diagnosticSources or {}
session.diagnosticSources[D]=true
local state
local function product() return A.Customer and "TWUFTS" or A.Product and "TWUS" or "TWUMS" end
local function clean(v) return tostring(v):gsub("[%c]"," ") end
function D.Context(c)
    if not c then return end
    if not state or state.scope~=c.key or state.me~=c.me then
        state={scope=c.key,me=c.me,channels={},peers={},contacts={},contactCount=0,errors={}}
    end
    return state
end
function D.Matches(c) return state and c and state.scope==c.key and state.me==c.me end
function D.IsCustomer() return A.Customer~=nil end
function D.Login() D.loginAt=D.loginAt or GetTime() end
function D.Problem(kind,detail)
    if not state then return end
    local last=state.errors[#state.errors]
    if last and last.kind==kind and last.detail==detail then last.at=GetTime(); last.count=last.count+1; return end
    if #state.errors>=24 then table.remove(state.errors,1) end
    state.errors[#state.errors+1]={at=GetTime(),kind=kind,detail=clean(detail),count=1}
end
local function channel(name)
    if not state then return end
    state.channels[name]=state.channels[name] or {attempts=0}
    return state.channels[name]
end
function D.Scan(c,name,index,count)
    D.Context(c)
    local r=channel(name)
    r.at=GetTime(); r.index=index; r.count=count; r.attempts=r.attempts+1; r.read=0
    r.status="WAIT: reading native roster"
end
function D.RosterData(c,name,source,index)
    D.Context(c)
    local now=GetTime(); local r=channel(name)
    r.firstData=r.firstData or now; r.lastData=now; r.source=source; r.read=index or r.read
    state.rosterAt=state.rosterAt or now
end
function D.RosterComplete(c,name,count)
    D.Context(c)
    local r=channel(name); r.completeAt=GetTime(); r.count=count; r.status="OK: complete native roster"
    r.firstComplete=r.firstComplete or r.completeAt
    state.completeAt=state.completeAt or r.completeAt
end
function D.RosterError(name,reason)
    local r=channel(name); if not r then return end
    r.status="ERROR: "..reason; r.failedAt=GetTime()
end
function D.Refresh(name,ok,why)
    local r=channel(name); if r then r.requestAt=GetTime(); r.request=ok and "requested; awaiting native data" or "not requested: "..clean(why or "unknown failure") end
end
function D.Notice(name,code)
    if type(code)~="string" then return end
    local r=channel(name); if not r then return end
    r.notice=clean(code); r.noticeAt=GetTime()
    if code:find("NOT_",1,true) or code:find("INVALID",1,true) or code:find("BANNED",1,true)
        or code:find("FULL",1,true) or code=="WRONG_PASSWORD" or code=="THROTTLED" then D.Problem(name,code) end
end
function D.Send(name,stage,kind,detail)
    if not state or (kind~="BUY" and kind~="PROBE") then return end
    local p=state.peers[name]
    if not p then p={}; state.peers[name]=p end
    local now=GetTime()
    p.stage=stage; p.detail=clean(detail); p.kind=kind
    if stage=="queued" then p.queued=now; p.queues=(p.queues or 0)+1
    elseif stage=="attempted" then p.attempted=now
    elseif stage=="accepted" then
        p.sent=now; p.sentKind=kind; p.sends=(p.sends or 0)+1
        if kind=="BUY" and not state.contacts[name] then state.contacts[name]=true; state.contactCount=state.contactCount+1 end
    elseif stage=="failed" or stage=="dropped" then D.Problem(kind.." to "..name,stage..": "..clean(detail)) end
end
function D.Reply(name,kind)
    if not state then return end
    local p=state.peers[name]
    if p then p.replyAt=GetTime(); p.reply=kind end
end
function D.Assigned(c,name)
    D.Context(c)
    if not state.foundAt then
        state.foundAt=GetTime(); state.firstAgent=name; state.contactsAtFound=state.contactCount
        state.rosterAtFound=state.rosterAt
    end
    state.assignedAt=GetTime()
end
local function when(at)
    if type(at)~="number" then return "NOT YET OBSERVED" end
    local age=GetTime()-at
    return date("!%Y-%m-%d %H:%M:%S",D.loadedUTC+math.floor(at-D.loadedAt))..(age<0 and (" UTC (in %.1fs)"):format(-age) or (" UTC (%.1fs ago)"):format(age))
end
local function keys(t)
    local list={}; for k in pairs(t or {}) do list[#list+1]=k end
    table.sort(list,function(a,b) return tostring(a)<tostring(b) end); return list
end
-- Deterministic, copyable dump of the actual book, without unrelated receipts or settings.
function D.Dump(value)
    local lines,size,seen={},0,{}
    local function add(line)
        if size>262144 then return end
        lines[#lines+1]=line; size=size+#line+1
    end
    local function visit(v,indent,label,depth)
        if size>262144 then return end
        if not A.ForeverIdentity.Readable(v) then add(indent..label.."ERROR: restricted value"); return end
        if type(v)~="table" then
            add(indent..label..(type(v)=="string" and string.format("%q",v) or tostring(v))); return
        end
        if seen[v] or depth>8 then add(indent..label.."ERROR: cyclic or excessively nested data"); return end
        seen[v]=true; add(indent..label.."{")
        for _,k in ipairs(keys(v)) do visit(v[k],indent.."  ","["..string.format("%q",tostring(k)).."] = ",depth+1) end
        add(indent.."}"); seen[v]=nil
    end
    visit(value,"","",0)
    if size>262144 then lines[#lines+1]="ERROR: book dump exceeds 256 KiB; remaining entries omitted." end
    return table.concat(lines,"\n")
end
local function safe(label,fn)
    local ok,value=pcall(fn)
    return label..": "..(ok and value~=nil and tostring(value) or "ERROR: "..clean(ok and "missing value" or value))
end
function D.ProviderClients(c)
    if not A.UnionProvider then return end
    return safe("This character as booking agent ("..product()..")",function()
        local F,now=A.ListingFeed,GetTime()
        if F.scope~=c.key or not D.Matches(c) then return "WAIT: provider directory has not initialized this scope" end
        local active,idle,waiting=0,0,0; local rows={}
        for _,name in ipairs(keys(F.members)) do
            local sub=F.members[name]
            if type(sub.expires)=="number" and sub.expires>now then
                local job=sub.delivery or sub.job
                local serving=(sub.mapUntil or 0)>now or job and job.initial
                if serving then active=active+1 else idle=idle+1 end
                local progress=job and ((job.accepted or 0).."/"..#job.pages.." pages accepted by send API; revision "..job.pack.rev)
                    or "last fully sent revision "..tostring(sub.sent or "none")
                rows[#rows+1]=name.." | "..(serving and "ACTIVE book subscriber" or "IDLE retained subscription")
                    .." | last BUY "..when(sub.lastBuyAt).." | "..progress
                    .." | last page "..when(sub.lastPageAt).." | last READY "..when(sub.lastReadyAt)
                    .." | book lease "..math.max(0,math.ceil((sub.mapUntil or 0)-now)).."s; subscription expires in "..math.ceil(sub.expires-now).."s"
            end
        end
        for _,name in ipairs(keys(F.waitingBuy)) do
            local wait=F.waitingBuy[name]
            if wait.expires>now then waiting=waiting+1; rows[#rows+1]=name.." | WAIT: provider authorization/version check; timeout in "..math.ceil(wait.expires-now).."s" end
        end
        local heading=("%d active, %d idle retained, %d waiting for authorization"):format(active,idle,waiting)
        return heading..(#rows>0 and "\n"..table.concat(rows,"\n") or "\nNONE: no current booking-agent customers")
            .."\nActive means a live book lease or initial delivery. Retained subscriptions are listed separately; send acceptance does not prove the customer applied the book."
    end)
end
function D.Details(c)
    if not D.Matches(c) then return "WAIT: no observations for this character and scope." end
    local s=state; local lines={product().." | "..c.me.." | "..c.key}
    local function add(label,fn) lines[#lines+1]=safe(label,fn) end
    local primary,backup=A.RelayChannel.Names(c)
    add("Build / roster policy",function() return (A.releaseVersion or A.version or "ERROR: version unavailable").."; service "..tostring(A.version).."; roster "..A.UnionRoster.revision end)
    local throttleCount,throttle,pause,operation,selection=A.ChannelSlots.ThrottleStatus()
    add("Game throttle notices",function() return throttleCount.."; "..(throttle or "none observed") end)
    add("Automatic channel cooldown",function() return pause>0 and ("WAIT: %.1fs remaining"):format(pause) or "none" end)
    add("Last native channel operation",function() return operation and operation.text.."; "..when(operation.at) or "none observed" end)
    add("Last delayed roster selection",function() return selection or "none" end)
    local function rosterPending(message)
        local r=s.channels[primary]
        return r and r.status and r.status:match("^ERROR:") and r.status or "WAIT: "..message
    end
    add("Character load",function() return when(D.loadedAt).."; timings restart on /reload" end)
    add("Player login",function() return when(D.loginAt) end)
    add("Character load to roster retrieval",function()
        return s.rosterAt and ("%.2fs (first native or named member data)"):format(s.rosterAt-D.loadedAt) or rosterPending("no member data received")
    end)
    add("Character load to complete native roster",function() return s.completeAt and ("%.2fs"):format(s.completeAt-D.loadedAt) or rosterPending("no complete native scan") end)
    if A.Customer then
        local F,C,T=A.ListingFeed,A.Customer,A.UnionTransport
        lines[#lines+1]=""; lines[#lines+1]="Booking discovery (TWUFTS customer)"
        add("Characters contacted to find booking agent",function() return (s.contactsAtFound or s.contactCount)..(s.foundAt and " before first assignment" or " so far; WAIT: no assignment").."; "..s.contactCount.." distinct BUY targets accepted by send API this session" end)
        add("Roster retrieval to booking agent found",function()
            if not s.foundAt then return "WAIT: no usable book/booking agent confirmed" end
            return s.rosterAtFound and ("%.2fs (first confirmed assignment)"):format(s.foundAt-s.rosterAtFound) or "N/A: agent found without a new roster (cached or direct route)"
        end)
        add("First booking agent found",function() return s.firstAgent and s.firstAgent.."; "..when(s.foundAt) or "WAIT: not found" end)
        add("Last booking agent confirmation",function() return when(s.assignedAt) end)
        add("Booking agent",function() return F.assigned or (F.pending and "WAIT: requesting "..F.pending.name) or "NONE: no current assignment" end)
        add("Backup booking agent",function() return F.backup or "NONE: no backup nominated" end)
        local function ping(name)
            if not name then return "N/A: no agent assigned" end
            local p=s.peers[name]
            if not p or not p.sent then return "NOT SENT: "..name.."; "..(p and p.stage or "backup has not been contacted") end
            local failed=p.stage=="failed" or p.stage=="dropped"
            local latency=p.replyAt and p.replyAt>=p.sent and ("; reply latency %.2fs"):format(p.replyAt-p.sent) or ""
            return name.."; "..when(p.sent).."; "..p.sentKind.." accepted by send API; last reply "..(p.reply or "WAIT: none").." "..when(p.replyAt)
                ..latency..(failed and "; ERROR: latest attempt "..p.stage.." "..p.detail or "")
        end
        add("Last ping to booking agent",function() return ping(F.assigned or F.pending and F.pending.name) end)
        add("Last ping to backup booking agent",function() return ping(F.backup) end)
        add("Search state",function() return F.SearchTimeoutStatus() or (F.Searching() and "WAIT: searching" or "idle / assigned") end)
        add("Pending request",function() local p=F.pending; return p and p.name.."; deadline "..when(p.untilAt)..(GetTime()>p.untilAt and "; ERROR: overdue" or "") or "none" end)
        add("Book pages",function() local p=F.stage; return p and p.count.."/"..p.total.."; revision "..p.id or "no partial transfer" end)
        add("Send queue",function() return #T.queue.."; prefix registered="..tostring(T.prefixReady).."; failures="..(T.stats.sendFailures or 0) end)
        add("Receive error",function() return T.receiveError and "ERROR: "..T.receiveError or "none observed" end)
        for _,name in ipairs(keys(s.peers)) do
            add("Contact "..name,function() local p=s.peers[name]; return (p.sends or 0).." sends; last "..(p.stage or "none").."; "..(p.reply or "WAIT: no reply").."; "..(p.detail or "") end)
        end
    elseif A.UnionProvider then
        add("Provider send queue",function() local t=A.UnionTransport; return #t.queue.." queued; API failures "..(t.stats.sendFailures or 0) end)
        add("Last provider addon send",function() return A.UnionTransport.lastSend or "none observed" end)
        add("Provider receive error",function() return A.UnionTransport.receiveError and "ERROR: "..A.UnionTransport.receiveError or "none observed" end)
    end
    for _,name in ipairs({primary,backup}) do
        local r=s.channels[name]
        lines[#lines+1]=""; lines[#lines+1]="Channel "..name
        add("Membership",function() local n=A.RelayChannel.JoinedSlot(name); return n and n>0 and "joined /"..n or "not currently joined" end)
        add("Last roster scan",function() return r and when(r.at).."; "..(r.status or "WAIT: scan not started") or "NOT YET SCANNED" end)
        if r then
            add("Native scan detail",function() return ("display row %s; members %s; last row read %s; scans %d"):format(tostring(r.index or "unavailable"),tostring(r.count or "unavailable"),tostring(r.read or 0),r.attempts) end)
            add("Last roster data",function() return when(r.lastData).."; source "..(r.source or "none") end)
            add("Last complete roster",function() return when(r.completeAt) end)
            add("Last refresh request",function() return when(r.requestAt).."; "..(r.request or "none") end)
            add("Last channel notice",function() return (r.notice or "none").."; "..when(r.noticeAt) end)
        end
    end
    lines[#lines+1]=""; lines[#lines+1]="Recent errors / failed discovery attempts"
    if #s.errors==0 then lines[#lines+1]="none observed" end
    for _,e in ipairs(s.errors) do lines[#lines+1]=when(e.at).." ERROR: "..e.kind.." - "..e.detail..(e.count>1 and " (x"..e.count..")" or "") end
    return table.concat(lines,"\n")
end
function D.Book(c)
    if not D.Matches(c) then return "ERROR: book scope/character mismatch." end
    if A.Customer then
        return safe("Buy book details",function()
            local db=A.Customer.Ledger(false,c)
            if not db or not db.directoryRows then return "WAIT: no buy book received" end
            return D.Dump({agent=db.assignment,revision=db.directoryRevision,receivedUTC=db.directoryAt,
                currentAssignment=A.ListingFeed.assigned or "none (saved book only)",backup=db.backup or "none",rows=db.directoryRows})
        end)
    end
    return safe("Local provider buy book (offered to customers)",function()
        local p=A.ListingFeed.package
        return p and D.Dump(p) or "WAIT: no local book built"
    end)
end
function D.Report(c)
    if not c or not A.ServiceIdentity.Authority(c,c.me) then return "ERROR: developer access or character scope unavailable." end
    D.Context(c)
    local lines={"Channel discovery diagnostics | "..date("!%Y-%m-%d %H:%M:%S",time()).." UTC",
        "WAIT = pending; ERROR = failed/unavailable data; NONE/N/A = no applicable assignment or activity.",
        "Ping times describe existing BUY/PROBE traffic; send acceptance is not proof of delivery."}
    if A.ChannelAudit and A.ChannelAudit.Status then lines[#lines+1]=safe("Channel status",A.ChannelAudit.Status) end
    if A.UnionProvider then lines[#lines+1]=D.ProviderClients(c) end
    local customer
    if not A.Customer then
        for source in pairs(session.diagnosticSources) do
            if source~=D and source.IsCustomer() and source.Matches(c) then
                customer=source; lines[#lines+1]=""; lines[#lines+1]=safe("Customer observations",function() return source.Details(c) end)
            elseif source~=D and not source.IsCustomer() and source.Matches(c) then
                lines[#lines+1]=source.ProviderClients(c)
            end
        end
        if not customer then
            lines[#lines+1]="Customer observations: UNAVAILABLE: no matching TWUFTS diagnostics for this character. Install/enable the updated TWUFTS addon and open its listings. Booking agents and received buy books are selected by TWUFTS."
            for _,label in ipairs({"Characters contacted to find booking agent","Roster retrieval to booking agent found","Booking agent","Backup booking agent","Last ping to booking agent","Last ping to backup booking agent","Buy book details"}) do
                lines[#lines+1]=label..": UNAVAILABLE: TWUFTS customer diagnostics not connected"
            end
        end
    end
    lines[#lines+1]=""; lines[#lines+1]=safe("Local observations",function() return D.Details(c) end)
    if customer then lines[#lines+1]=""; lines[#lines+1]=customer.Book(c) end
    lines[#lines+1]=""; lines[#lines+1]=D.Book(c)
    return table.concat(lines,"\n")
end
