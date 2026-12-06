local _, A = ...
local I,P=A.ForeverIdentity,A.UnionProtocol
local T={ queue={}, nextSend=0, limits={} }
A.UnionTransport=T

local function value(v)
    if not I.Readable(v) then return "<restricted>" end
    local kind=type(v)
    if kind~="string" and kind~="number" and kind~="boolean" and kind~="nil" then return "<unreadable>" end
    return kind..":"..tostring(v):sub(1,180):gsub("[|%c]"," ")
end
T.stats={}
function T.Count(key) T.stats[key]=math.min(999999,(T.stats[key] or 0)+1) end
-- Bounded local metadata only: no message bodies, scripts or remote configuration.
T.routes={}
function T.Trace(name,stage,kind,detail)
    if not I.Name(name) then return end
    if A.ChannelDiagnostics then A.ChannelDiagnostics.Send(name,stage,kind,detail) end
    if kind=="BUY" and A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Send(name,stage,detail) end
    local r=T.routes[name]
    if not r then
        local n,oldest,oldAt=0,nil,nil
        for who,row in pairs(T.routes) do
            n=n+1; if not oldAt or row.at<oldAt then oldest,oldAt=who,row.at end
        end
        if n>=64 then T.routes[oldest]=nil end
        r={}; T.routes[name]=r
    end
    r.at=GetTime(); r[stage]=math.min(999999,(r[stage] or 0)+1)
    r.last=tostring(kind).." "..stage.." ("..tostring(detail):sub(1,120):gsub("[|%c]"," ")..")"
    if A.Customer then A.Customer.Verbose(name..": "..r.last) end
end
function T.RouteReport(name)
    local r=T.routes[name] or {}
    return "queued="..(r.queued or 0).."; dropped="..(r.dropped or 0).."; attempted="..(r.attempted or 0).."; API accepted="..(r.accepted or 0).."; failed="..(r.failed or 0).."; unreachable="..(r.unreachable or 0).."; last="..(r.last or "none")
end
function T.EnsureRegistered(force)
    local clock=GetTime()
    if not force and T.nextRegistration and clock<T.nextRegistration then return T.prefixReady==true end
    T.nextRegistration=clock+5
    local api=C_ChatInfo
    local registered=api and I.Call(api.IsAddonMessagePrefixRegistered,P.prefix)
    T.prefixReadback=value(registered)
    if registered==true then T.prefixReady=true; return true end
    T.prefixReady=false
    if not api or type(api.RegisterAddonMessagePrefix)~="function" then T.registrationResult="API unavailable"; return false end
    T.Count("registrationAttempts")
    local ok,result=pcall(api.RegisterAddonMessagePrefix,P.prefix)
    T.registrationResult=ok and value(result) or ("API error: "..value(result))
    registered=I.Call(api.IsAddonMessagePrefixRegistered,P.prefix); T.prefixReadback=value(registered)
    T.prefixReady=registered==true
    if T.prefixReady then
        if A.Customer then A.Customer.nextPoll=nil end
        if A.UnionProvider then A.UnionProvider.nextPoll=nil; A.UnionProvider.nextAvailability=nil end
    end
    return T.prefixReady
end
function T.ObserveReceive(prefix,data,channel,sender)
    if not I.Readable(prefix) or prefix~=P.prefix then return end
    T.Count("receivedEvents")
    local kind,fields,mode,version,scope=P.Decode(prefix,data,channel)
    T.lastReceive="kind="..(kind or "rejected format/version/distribution").."; sender="..value(sender).."; channel="..value(channel)
    if A.Customer then A.Customer.Verbose("Received service event: "..T.lastReceive) end
    return kind,mode,scope
end
function T.Report()
    local ctx,reason=T.Context()
    local rows={"Addon: ".."TWUFTS | customer protocol 5".." | prefix "..P.prefix,
        ctx and ("Scope="..ctx.key.."; local character="..ctx.me.."; provider member="..tostring(ctx.group~=nil)) or ("Communication disabled: "..tostring(reason)),
        "Prefix registered="..tostring(T.prefixReady==true).."; readback="..(T.prefixReadback or "not checked").."; registration result="..(T.registrationResult or "not needed/not attempted"),
        "Queued="..#T.queue.."; send attempts="..(T.stats.sendAttempts or 0).."; API accepted="..(T.stats.sendAccepted or 0).." (not proof of delivery); send failures="..(T.stats.sendFailures or 0),
        "Last send="..(T.lastSend or "none"), "Service events received="..(T.stats.receivedEvents or 0).."; last receive="..(T.lastReceive or "none"),
        "Last handler error="..(T.receiveError or "none"),
        "Quiet discovery="..tostring(T.quietReady==true).."; filter="..(T.filterAPI or "not installed").."; manual whisper tracking="..tostring(T.manualHook==true).."; matched probes="..(T.stats.quietSuppressed or 0).."; pause reason="..(T.quietReason or "none").."; match window=30s",
        "Last button error="..(A.UnionUI and A.UnionUI.lastActionError or "none"),
        "Transport revision=private directory 5; coalesced="..(T.stats.coalesced or 0).."; pruned="..(T.stats.pruned or 0),
        "Outgoing restricted="..value(C_ChatInfo and I.Call(C_ChatInfo.AreOutgoingAddonChatMessagesRestricted)).."; messaging lockdown="..value(C_ChatInfo and I.Call(C_ChatInfo.InChatMessagingLockdown))}
    if ctx then rows[#rows+1]="Identity format=interface 16001; build/version lock=none; exact provider sender checks enabled." end
    rows[#rows+1]="Installed roster: "..tostring(A.UnionRoster.revision)
    if A.ListingFeed then rows[#rows+1]="Private maps completed="..(T.stats.completeBuyPackages or 0).."; discovery retries="..(T.stats.directoryRetries or 0).."; verified developer alerts="..(T.stats.verifiedDeveloperAlerts or 0) end
    if A.Customer then
        local C=A.Customer; local entries=C.Entries(); local n={active=0,available=0,offline=0}
        for _,e in ipairs(entries) do n[e.mode]=(n[e.mode] or 0)+1 end
        local filters=C.Filters()
        rows[#rows+1]="Customer database="..tostring(C.db~=nil).."; error="..tostring(C.error or "none").."; accepted snapshots="..(T.stats.completeBuyPackages or 0).."; last snapshot rows="..tostring(C.lastSnapshotRows or "none")
        rows[#rows+1]="Listing refresh="..(C.Browsing() and "browsing" or (C.Active() and "active request" or (GetTime()<(C.refreshUntil or 0) and "login/area refresh" or "idle"))).."; refresh window="..math.max(0,math.ceil((C.refreshUntil or 0)-GetTime())).."s; UI updates="..(T.stats.uiRefreshes or 0).."; map refreshes="..(T.stats.mapRefreshes or 0).." (counts, not CPU timings)"
        rows[#rows+1]="Catalog: active="..n.active.."; available="..n.available.."; offline="..n.offline.." | Filters: active="..tostring(filters.active).."; available="..tostring(filters.available).."; offline="..tostring(filters.offline)
        local active,available=C.LiveCounts(entries)
        rows[#rows+1]="Distinct live warlocks: active="..active.."; available="..available
        if A.ListingFeed then
            local f=A.ListingFeed
            rows[#rows+1]="Assigned warlock="..(f.assigned or "searching").."; backup="..(f.backup or "none").."; pending="..(f.pending and f.pending.name or "none")
            if f.stage then rows[#rows+1]="Map pages received="..f.stage.count.."/"..f.stage.total end
        end
    elseif A.UnionProvider then
        local S=A.UnionProvider; local subs=0; for _,r in pairs(S.subscribers) do if r.expires>GetTime() then subs=subs+1 end end
        rows[#rows+1]="Provider database="..tostring(S.db~=nil).."; error="..tostring(S.error or "none").."; accepted customer polls="..(T.stats.acceptedPolls or 0).."; live subscriptions="..subs.."; last published rows="..tostring(S.lastPublishedRows or "none")
        if ctx and S.db then for subject,group in pairs(ctx.list) do if group==ctx.group then
            local pos=S.db.positions[subject]; local char=S.db.characters[subject]; local state=S.db.statuses[subject]
            rows[#rows+1]=subject..": class="..tostring(char and char.class or "unknown").."; status="..tostring(state and state.mode or "offline").."; effective="..S.Mode(subject,ctx).."; writer="..tostring(state and state.writer or "none").."; revision="..string.format("%.0f",state and state.rev or 0).."; position="..(pos and (pos.map..":"..pos.x..","..pos.y) or "not saved")
        end end end
        local choice=S.lastStatusChoice
        rows[#rows+1]="Last status selection="..(choice and (choice.subject..": "..choice.mode.." at "..choice.at) or "none this session")
        for _,r in ipairs(S.statusTrace or {}) do
            rows[#rows+1]="Status "..r.source..": "..r.subject.." "..r.previous.." -> "..r.mode.."; sender="..r.actor.."; writer="..r.writer.."; revision="..string.format("%.0f",r.rev).."; at="..r.at
        end
        local customers={}; for name,sub in pairs(S.subscribers) do if sub.expires>GetTime() then customers[#customers+1]=name end end
        table.sort(customers,function(a,b) return (S.subscribers[a].pollAt or 0)>(S.subscribers[b].pollAt or 0) end)
        for j=1,math.min(12,#customers) do
            local name=customers[j]; local sub=S.subscribers[name]; local backoff=T.offline[name]
            rows[#rows+1]="Customer "..name..": poll age="..math.max(0,math.floor(GetTime()-(sub.pollAt or GetTime()))).."s; retry wait="..math.max(0,math.ceil((backoff and backoff.untilTime or 0)-GetTime())).."s"
            rows[#rows+1]="  "..T.RouteReport(name)
        end
        if #customers>12 then rows[#rows+1]="Showing the 12 most recent of "..#customers.." customer subscriptions." end
    end
    return rows
end

local background={BWHY=true,BLOCKINFO=true,CLICKERS=true,POLL=true,SYNC=true,POS=true,JOB=true,STATE=true,TELE=true,RECEIPT=true,BLOCK=true,UNLIST=true,BLACK=true,NOTE=true,UNBAN=true,BEGIN=true,LIST=true,END=true}
-- Booking traffic must not expire behind the 30-second ordinary-whisper pause.
-- Manual whisper errors remain visible because FilterSystem still honors that pause.
local immediate={INVITE_FOR=true,PASS_GET=true,PASS_O=true,PASS_A=true,PASS_C=true,PASS_D=true,PASS_N=true,PASS_ROUTE=true,PASS_SEEN=true,REQ=true,YES=true,NO=true,ABORT=true,ARRIVE=true,EXPIRE=true,RESTORE=true,FIRST=true,
    OFFER=true,ACK=true,CANCEL=true,DONE=true,PAID=true,SEEN=true,TICKET=true,RESET_CUSTOMER=true}
T.offline={}; T.probes={}; T.manual={}; T.returnRetry={}
T.QUIET_WINDOW=30
function T.MarkOnline(name,inboundOnly)
    local retry=T.returnRetry[name]
    if retry and retry.expires<=GetTime() then T.returnRetry[name]=nil; retry=nil end
    if inboundOnly then
        if retry then return false end
        local old=T.offline[name]
        if old then T.returnRetry[name]={delay=old.delay,expires=GetTime()+900} end
    else T.returnRetry[name]=nil end
    T.offline[name]=nil
    -- An error from a pre-reply send must not override newer validated activity.
    for _,p in pairs(T.probes) do if p.name==name then p.replied=true end end
    return true
end
function T.ManualWhisper(_,channel,_,target)
    if channel=="WHISPER" and I.Readable(target) and type(target)=="string" then
        T.manual[target:lower()]=GetTime()+T.QUIET_WINDOW
    end
end
function T.ManualActive(address)
    local untilAt=T.manual[address] or T.manual[address:lower()]
    return untilAt~=nil and untilAt>GetTime()
end
function T.FilterSystem(_,event,message)
    if event~="CHAT_MSG_SYSTEM" or not I.Readable(message) or type(message)~="string" then return false end
    local fmt=ERR_CHAT_PLAYER_NOT_FOUND_S
    if not I.Readable(fmt) or type(fmt)~="string" then return false end
    local clock=GetTime()
    for address,p in pairs(T.probes) do
        if p.expires>clock and not T.ManualActive(address) then
            local ok,expected=pcall(string.format,fmt,address)
            if ok and message==expected then
                if not p.hidden then p.hidden=true; T.Count("quietSuppressed") end
                if not p.failed and not p.replied then
                    p.failed=true
                    local old=T.offline[p.name] or T.returnRetry[p.name]
                    local delay=math.min(300,old and old.delay*2 or 60)
                    T.offline[p.name]={untilTime=clock+delay,delay=delay}
                    if T.returnRetry[p.name] then T.returnRetry[p.name]={delay=delay,expires=clock+900} end
                    T.Trace(p.name,"unreachable","WHISPER","native player-not-found")
                    if A.ProviderDirectory then A.ProviderDirectory.Unreachable(p.name)
                    elseif A.Customer and A.Customer.Unreachable then A.Customer.Unreachable(p.name) end
                end
                return true
            end
        end
    end
    return false
end
function T.InstallQuiet()
    T.filterAPIs=T.filterAPIs or {}
    local modern=ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter
    local legacy=ChatFrame_AddMessageEventFilter
    local function install(add,label)
        if type(add)~="function" then return false end
        if T.filterAPIs[add] then return true end
        local ok,result=pcall(add,"CHAT_MSG_SYSTEM",T.FilterSystem)
        if ok and result~=false then T.filterAPIs[add]=true; T.filterAPI=label; return true end
        return false
    end
    local modernReady=install(modern,"ChatFrameUtil")
    local legacyReady=install(legacy,"ChatFrame_AddMessageEventFilter")
    T.filterInstalled=modernReady or legacyReady
    -- Both entry points may coexist. Track ordinary whispers through either path.
    if type(hooksecurefunc)=="function" then
        if not T.modernManualHook and C_ChatInfo and type(C_ChatInfo.SendChatMessage)=="function" then
            local ok,result=pcall(hooksecurefunc,C_ChatInfo,"SendChatMessage",T.ManualWhisper)
            T.modernManualHook=ok and result~=false
        end
        if not T.legacyManualHook and type(SendChatMessage)=="function" then
            local ok,result=pcall(hooksecurefunc,"SendChatMessage",T.ManualWhisper)
            T.legacyManualHook=ok and result~=false
        end
    end
    T.manualHook=T.modernManualHook or T.legacyManualHook or false
    local fmt=ERR_CHAT_PLAYER_NOT_FOUND_S
    local readableFormat=I.Readable(fmt) and type(fmt)=="string" and fmt:find("%s",1,true)~=nil
    T.quietReason=not T.filterInstalled and "chat filter unavailable" or (not T.manualHook and "manual whisper tracking unavailable" or (not readableFormat and "localized player-not-found format unavailable" or nil))
    T.quietReady=T.quietReason==nil
    return T.quietReady
end

function T.Context() return I.Resolve() end
function T.Allowed(ctx, name, role, guard,kind)
    if not ctx or not I.Name(name) then return false end
    if role=="provider" then return (ctx.list[name]~=nil or P.RelayKind(kind) and A.ServiceIdentity.RelayMage(ctx,name)) and (guard==nil or (type(guard)=="function" and guard(ctx,name)==true)) end
    -- Customer destinations only come from a validated incoming sender and an
    -- outstanding provider-side request/subscription; never a replyTo field.
    return role=="customer" and ctx.group~=nil and type(guard)=="function" and guard(ctx,name)==true
end
function T.InvalidQueued(q,ctx,clock)
    local kind=q.kind or P.Decode(P.prefix,q.body,"WHISPER")
    if not ctx or ctx.key~=q.scope or ctx.me~=q.me then return "identity or scope changed" end
    if not P.Outgoing(ctx,q.role,kind) then return "message role denied" end
    if A.Customer and kind~="NO" and kind~="ABORT" and kind~="EXPIRE" and A.UnionControl and A.UnionControl.Blocked(q.name,ctx) then return "provider banned" end
    if A.Customer and (kind=="REQ" or kind=="YES") and A.UnionControl and not A.UnionControl.CanRequest() then return "update required" end
    if A.Customer and A.UnionControl and (kind=="REQ" or kind=="RESTORE") then
        local _,fields=P.Decode(P.prefix,q.body,"WHISPER")
        if fields and A.UnionControl.Blocked(fields[2],ctx) then return "summoner banned" end
    end
    if clock>q.expires then return "queue expired" end
    if kind=="CLICKERS" and (not ctx.group or ctx.list[q.name]~=ctx.group) then return "clicker recipient is outside this provider" end
    if P.PeerMessage(kind) and not P.DirectoryKind(kind) and kind~="SYNC" and kind~="BAN" and kind~="NOTICE" and kind~="UPDATE" and kind~="BYE" and A.ProviderDirectory and not A.ProviderDirectory.Peer(q.name) then return "peer handshake expired" end
    if not T.Allowed(ctx,q.name,q.role,q.guard,kind) then return "destination or request guard expired" end
    local offline=T.offline[q.name]
    if background[kind] and offline and clock<offline.untilTime then return "recipient retry wait" end
end
function T.PruneQueue(ctx)
    ctx=ctx or T.Context(); local clock=GetTime()
    for i=#T.queue,1,-1 do
        local q=T.queue[i]; local reason=T.InvalidQueued(q,ctx,clock)
        if reason then table.remove(T.queue,i); T.Count("pruned"); T.Trace(q.name,"dropped",q.kind or P.Decode(P.prefix,q.body,"WHISPER"),reason) end
    end
end
function T.Send(name, role, guard, kind, ...)
    local ctx=T.Context(); local body=P.Wire(ctx,role,kind,...)
    if A.Customer and kind~="NO" and kind~="ABORT" and kind~="EXPIRE" and A.UnionControl and A.UnionControl.Blocked(name,ctx) then return false end
    if A.Customer and (kind=="REQ" or kind=="YES") and A.UnionControl and not A.UnionControl.CanRequest() then return false end
    local function drop(reason) T.Trace(name,"dropped",kind,reason); return false end
    if kind=="CLICKERS" and (not ctx or not ctx.group or ctx.list[name]~=ctx.group) then return drop("clickers are private to this provider") end
    if P.PeerMessage(kind) and not P.DirectoryKind(kind) and kind~="SYNC" and kind~="BAN" and kind~="NOTICE" and kind~="UPDATE" and kind~="BYE" and A.ProviderDirectory and not A.ProviderDirectory.Peer(name) then return drop("peer handshake missing") end
    if not body then return drop("invalid outgoing message") end
    if not P.Outgoing(ctx,role,kind) then return drop("message role or identity denied") end
    if not T.Allowed(ctx,name,role,guard,kind) then return drop("destination or request guard denied") end
    local offline=T.offline[name]; if background[kind] and offline and GetTime()<offline.untilTime then return drop("recipient retry wait") end
    -- Coalesce replicated records; retain only the newest queued snapshot per subject.
    local coalesced=(kind=="BAN" or kind=="UPDATE" or kind=="SILENCE" or kind=="STATE" or kind=="POS" or kind=="CLICKERS" or kind=="TELE") and (kind..":"..select(1,...)) or nil
    if kind=="JOB" then coalesced=kind..":"..select(2,...)..":"..select(1,...) end
    local priority=not background[kind] and 1 or 4
    if kind=="STATE" or kind=="POS" or kind=="CLICKERS" or kind=="JOB" or kind=="SYNC" or (kind=="TELE" and select(1,...)==ctx.me) then priority=2
    elseif kind=="BEGIN" or kind=="LIST" or kind=="END" or kind=="UNLIST" or kind=="POLL" then priority=3 end
    if P.DirectoryKind(kind) then priority=3 end
    if immediate[kind] then priority=-1 end
    local q={name=name,role=role,guard=guard,body=body,kind=kind,scope=ctx.key,me=ctx.me,expires=GetTime()+20,coalesced=coalesced,priority=priority}
    T.nextScan=nil
    for i,old in ipairs(T.queue) do
        if old.name==name and old.role==role and old.scope==ctx.key and old.me==ctx.me
            and ((coalesced and old.coalesced==coalesced) or old.body==body) then
            T.queue[i]=q; T.Count("coalesced"); return true
        end
    end
    if #T.queue>=512 then T.PruneQueue(ctx) end
    if #T.queue>=512 and immediate[kind] then
        local worst
        for i,old in ipairs(T.queue) do
            if (old.priority or 3)>priority and (not worst or (old.priority or 3)>(T.queue[worst].priority or 3)) then worst=i end
        end
        if worst then
            local old=table.remove(T.queue,worst)
            T.Trace(old.name,"dropped",old.kind,"replaced by booking notification")
        end
    end
    if #T.queue>=512 then return drop("queue full") end
    T.queue[#T.queue+1]=q
    T.Trace(name,"queued",kind,"validated")
    return true
end
function T.Tick()
    if not T.InstallQuiet() then return end
    if not T.EnsureRegistered() then return end
    -- An idle client has no routing work. Do not rebuild the full roster every frame.
    if #T.queue==0 then return end
    if GetTime()<T.nextSend or GetTime()<(T.nextScan or 0) then return end
    -- Removing obsolete work consumes no native-send slot.
    local ctx=T.Context(); T.PruneQueue(ctx)
    local index
    for i,q in ipairs(T.queue) do
        local address=q.role=="provider" and ctx.toWhisper[q.name] or I.Address(ctx,q.name)
        if address and not immediate[q.kind] and T.ManualActive(address) then
            if not q.manualDeferred then T.Trace(q.name,"deferred",q.kind,"ordinary whisper pause"); q.manualDeferred=true end
        elseif not index or (q.priority or 3)<(T.queue[index].priority or 3) then index=i end
    end
    if not index then T.nextScan=GetTime()+0.12; return end
    local q=table.remove(T.queue,index)
    T.nextSend=GetTime()+0.12
    local kind,fields=P.Decode(P.prefix,q.body,"WHISPER")
    local function drop(reason) T.Trace(q.name,"dropped",kind,reason) end
    if P.PeerMessage(kind) and not P.DirectoryKind(kind) and kind~="SYNC" and kind~="BAN" and kind~="NOTICE" and kind~="UPDATE" and kind~="BYE" and A.ProviderDirectory and not A.ProviderDirectory.Peer(q.name) then drop("peer handshake expired"); return end
    if not ctx or ctx.key~=q.scope or ctx.me~=q.me then drop("identity or scope changed"); return end
    if kind=="CLICKERS" and (not ctx.group or ctx.list[q.name]~=ctx.group) then drop("clicker recipient is outside this provider"); return end
    if not P.Outgoing(ctx,q.role,kind) then drop("message role denied"); return end
    if GetTime()>q.expires then drop("queue expired"); return end
    if not T.Allowed(ctx,q.name,q.role,q.guard,kind) then drop("destination or request guard expired"); return end
    local offline=T.offline[q.name]; if background[kind] and offline and GetTime()<offline.untilTime then drop("recipient retry wait"); return end
    local address=q.role=="provider" and ctx.toWhisper[q.name] or I.Address(ctx,q.name)
    if not address or not C_ChatInfo or type(C_ChatInfo.SendAddonMessage)~="function" then drop("whisper address or API unavailable"); return end
    -- Destination and scope are revalidated immediately before every dequeue.
    -- The error filter only matches a recent addon send to this exact address.
    local old=T.probes[address]; T.probes[address]={name=q.name,expires=GetTime()+T.QUIET_WINDOW,failed=false}
    T.Count("sendAttempts"); T.Trace(q.name,"attempted",kind,"native whisper")
    local ok,result=pcall(C_ChatInfo.SendAddonMessage,P.prefix,q.body,"WHISPER",address)
    local accepted=ok and I.Readable(result) and (result==0 or result==true)
    T.lastSend="kind="..tostring(kind).."; target="..q.name.."; result="..(ok and value(result) or ("API error: "..value(result)))
    if accepted then
        T.Count("sendAccepted"); T.Trace(q.name,"accepted",kind,value(result))
        if kind=="TELE" and A.ProviderDirectory and A.ProviderDirectory.Sent then A.ProviderDirectory.Sent(q.name,fields) end
    else
        local values=Enum and Enum.SendAddonMessageResult
        if ok and I.Readable(result) and type(result)=="number" and values
            and (result==values.AddonMessageThrottle or result==values.ChannelThrottle) then T.Count("whisperThrottles") end
        T.Count("sendFailures"); T.Trace(q.name,"failed",kind,ok and value(result) or "native error"); T.probes[address]=old
        q.attempts=(q.attempts or 0)+1
        if q.attempts<3 and GetTime()<q.expires then T.queue[#T.queue+1]=q; T.nextSend=GetTime()+1 end
    end
end
function T.Rate(sender, maximum)
    local now=GetTime(); local b=T.limits[sender]
    if not b or now-b.start>=10 then b={start=now,n=0}; T.limits[sender]=b end
    if b.n>=maximum then return false end
    b.n=b.n+1; return true
end
function T.Cleanup()
    local now=GetTime()
    for name,b in pairs(T.offline) do if now>b.untilTime+600 then T.offline[name]=nil end end
    for name,r in pairs(T.returnRetry) do if r.expires<=now then T.returnRetry[name]=nil end end
    for address,p in pairs(T.probes) do if p.expires<=now then T.probes[address]=nil end end
    for address,expires in pairs(T.manual) do if expires<=now then T.manual[address]=nil end end
    for sender,b in pairs(T.limits) do if now-b.start>120 then T.limits[sender]=nil end end
end
