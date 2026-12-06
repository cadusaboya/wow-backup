local _,A=...
local C,F,T,P,Q=A.Customer,A.ListingFeed,A.UnionTransport,A.UnionProtocol,A.ServiceIdentity
if not C then return end
local function token()
    return string.format("%x-%x",time()%16777216,math.random(1,16777215))
end
local SEARCH_SECONDS,RETRY_SECONDS=60,60
local RECENT_MAP_AGE,RECENT_RELAY_WAIT=30*60,6
local search
function F.ResetSearch()
    A.RelayChannel.EndVisit()
    search={members={},declined={}}
end
F.ResetSearch()
function F.SearchPaused() return search.retryAt~=nil end
function F.BrowseAgain()
    if search.retryAt and search.status and GetTime()>=(search.browseAfter or 0) then
        search.browseAfter=GetTime()+10
        search.retryAt=GetTime(); F.nextTry=0
    end
end
function F.SearchTimeoutStatus()
    if not search.retryAt then return end
    if search.status then return search.status end
    local seconds=math.max(0,math.ceil(search.retryAt-GetTime()))
    return ("Listing search timed out (retrying in %d %s..)"):format(seconds,seconds==1 and "second" or "seconds")
end
function F.Searching()
    return C.db and C.scope and not F.SearchPaused() and (F.scope~=C.scope or not F.assigned or F.wantMap or F.stage or (F.pending and not F.pending.check))
end
local function releaseSearch()
    for name in pairs(F.contacted) do T.Send(name,"provider",nil,"RELEASE",F.token) end
    F.pending=nil; F.stage=nil; F.alternate=nil; F.assigned=nil; F.token=nil; F.contacted={}
end
function F.RetryDiscovery()
    local c=T.Context()
    if not C.db or not A.DiscoveryDiagnostics.Allowed(c) then return end
    F.Reset(c); C.SelectScope(c)
    A.DiscoveryDiagnostics.Freeze(c)
    releaseSearch(); F.ResetSearch()
    F.tried={}; F.nextTry=0
    C.RefreshDemand(60); C.Poll(true,true)
end
local function expireSearch(clock)
    if not search.deadline or clock<search.deadline then return end
    if F.pending then
        F.tried[F.pending.name]=clock
        if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Outcome(F.pending.name,"Search timed out") end
    end
    A.RelayChannel.EndVisit()
    releaseSearch()
    search.deskStage=nil
    F.wantMap=true; F.idleCheck=nil; search.members={}; search.scanned=nil; search.selected=nil
    search.deadline=nil; search.retryAt=clock+RETRY_SECONDS; F.nextTry=search.retryAt
    F.Trace("Map search timed out after "..SEARCH_SECONDS.."s")
    if not search.notified then
        C.Verbose(F.SearchTimeoutStatus().." Type /twufts refresh to retry now.")
        search.notified=true
    end
    C.Changed(true)
end
function F.CustomerReport(add,utc,progress)
    local c=T.Context()
    local db=c and c.key==F.scope and C.Ledger(false,c)
    local pending=F.pending
    add("Assigned "..(F.assigned or "none")..", backup "..(F.backup or "none")..", browsing listings "..tostring(C.Browsing()))
    local failures=0
    for _ in pairs(F.tried) do failures=failures+1 end
    add("Relays with a failed attempt this session "..failures)
    local rosterWait,channelStatus=A.RelayChannel.RosterWait()
    if rosterWait then add(("Channel discovery: waiting for the member list (%ds)"):format(rosterWait))
    elseif channelStatus then add("Channel discovery: "..channelStatus)
    else add(("Channel discovery: %s; %d eligible members; selected %s"):format(search.status or "ready",search.total or 0,search.selected or "none")) end
    if A.RelayChannel.lastScan then add(A.RelayChannel.lastScan) end
    if A.RelayChannel.lastJoinAttempts~=nil then
        local fields=A.ForeverIdentity.Call(function() return select("#",GetChannelList()) end)
        local occupied=fields and fields%3==0 and math.floor(fields/3) or "unknown"
        add(("Channel join calls this visit: %d; last membership notice: %s; occupied channel slots now: %s"):format(
            A.RelayChannel.lastJoinAttempts,A.RelayChannel.lastJoinNotice or "none",tostring(occupied)))
        add(("Named roster requests this visit=%d, matching reply events=%d"):format(
            A.RelayChannel.lastListRequests,A.RelayChannel.lastListReplies))
        add(("Last booking slot during search=%s; owner lookups=%d, matching replies=%d; last native call error=%s"):format(
            tostring(A.RelayChannel.lastSlot or "unknown"),A.RelayChannel.lastOwnerRequests,A.RelayChannel.lastOwnerReplies,A.RelayChannel.lastNativeError or "none"))
        add(("Last confirmed booking slot this visit=%s; requested a leave before rejoining=%s"):format(
            tostring(A.RelayChannel.lastConfirmedSlot or "none"),tostring(A.RelayChannel.lastRecoveryLeave)))
        if A.RelayChannel.lastRecoveryLeave then
            add(("Booking recovery: slot before loss=%s; slot after retry=%s"):format(
                tostring(A.RelayChannel.recoveryFromSlot or "none"),tostring(A.RelayChannel.recoveryToSlot or "none")))
        end
    end
    if A.RelayChannel.lastReplySummary then add("Last matched booking roster: "..A.RelayChannel.lastReplySummary) end
    local values=Enum and Enum.SendAddonMessageResult
    local sendThrottles=values and (values.AddonMessageThrottle or values.ChannelThrottle) and (T.stats.whisperThrottles or 0)
    add(("Throttle signals this session: booking-channel notices=%d; addon whisper throttles=%s; generic game notices=%d"):format(
        A.RelayChannel.joinThrottles or 0,tostring(sendThrottles or "unavailable"),A.ChannelSlots.throttleCount or 0))
    if A.ChannelSlots.lastThrottle then add(A.ChannelSlots.lastThrottle) end
    if search.lastDiscovery then add("Last foreground discovery: "..search.lastDiscovery) end
    if search.manualRelay then add("Manual listing relay: "..search.manualRelay.." | "..T.RouteReport(search.manualRelay)) end
    local filters=C.db and C.db.filters
    local map=WorldMapFrame and A.ForeverIdentity.Call(WorldMapFrame.GetMapID,WorldMapFrame)
    add("Active map pins "..((not filters or filters.active) and "enabled" or "hidden")..", world map ID "..tostring(map or "unknown"))
    local wait="idle, retry delay "..math.max(0,math.ceil((F.nextTry or 0)-GetTime())).."s"
    if pending then
        local kind="listing book"
        wait=kind.." from "..pending.name..", timeout in "..math.max(0,math.ceil(pending.untilAt-GetTime())).."s"
    elseif rosterWait or channelStatus then
        wait="for booking-channel discovery"
    end
    add("Waiting "..wait..", "..progress(F.stage))
    if search.deadline then add("Overall map search timeout in "..math.max(0,math.ceil(search.deadline-GetTime())).."s")
    elseif search.retryAt then add("Next automatic listing search in "..math.max(0,math.ceil(search.retryAt-GetTime())).."s") end
    if search.missingPages then
        add("Last verified relay to time out before the first map page: "..search.missingPages)
        if c and Q.RosteredNonWarlock(c.key,c.me) then
            add("Rostered non-warlock: updated relays support browsing with TWUFTS alone. Older relays can wait for a provider-version reply.")
        elseif c and c.list[c.me] then
            add("Rostered warlock: the relay checks this character's provider addon version before sharing a map.")
        end
    end
    add("Last map "..(db and db.directoryRevision or "none").." from "..(db and db.assignment or "none")..", received or revalidated "..utc(db and db.directoryRevision and db.directoryAt))
    local active={}
    for origin,entries in pairs(C.listings) do for _,row in pairs(entries) do
        if row.mode=="active" then
            active[#active+1]=row.subject.." via "..origin.." rev "..tostring(row.rev)..", map "..tostring(row.map)..((row.expires or 0)<=GetTime() and " (expired)" or "")
        end
    end end
    table.sort(active); for _,entry in ipairs(active) do add("Active listing "..entry) end
end
function F.Remember(c,name,mode,version)
    F.Reset(c)
    local old=F.verified[name]
    if not old or old.mode~=mode then Q.Remember(c,name,mode) end
    F.verified[name]={mode=mode,version=version,expires=GetTime()+100}
end
function F.Contact(c,name)
    local v=F.scope==c.key and F.verified and F.verified[name]
    if v and v.expires>GetTime() and Q.RelayAllowed(c,name,v.mode) and not A.UnionControl.Blocked(name,c) then return v end
end
function F.BookingStatus(c,name,listing)
    local v=F.Contact(c,name)
    local mode=v and v.mode or listing and listing.serviceMode
    local version=v and v.version or listing and listing.serviceVersion
    if not mode or not version then return nil end
    if Q.RelayAllowed(c,name,mode) and Q.CurrentVersion(c,mode,version) and not A.UnionControl.Blocked(name,c) then return true end
    local product=mode=="S" and "TWUS" or "TWUMS"
    return false,name.." needs "..product.." "..Q.BookingMinimum(c,mode).." or later to take a summon request."
end
function F.Verified(c,name)
    return F.BookingStatus(c,name)==true
end
-- Only a purchase, confirmation, or handoff can request a direct version check.
function F.ProbeBooking(c,actor)
    F.Reset(c)
    if not Q.Role(c,actor) then return false end
    local prev=F.probes[actor]
    if prev and prev.expires>GetTime() then return true end
    local proof={id=token(),expires=GetTime()+12}
    F.probes[actor]=proof
    if T.Send(actor,"provider",function() return F.probes[actor]==proof and GetTime()<proof.expires end,"PROBE",proof.id) then return true end
    F.probes[actor]=nil; return false
end
function F.Unreachable(actor,reason,declined)
    if not F.tried then return end
    if A.ChannelDiagnostics then A.ChannelDiagnostics.Problem(actor,reason or "Relay unavailable") end
    if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Outcome(actor,reason or "Relay unavailable") end
    if search.deskStage and search.deskStage.actor==actor then search.deskStage=nil end
    search.members[actor]=nil
    if search.selected==actor then search.selected=nil end
    if declined then search.declined[actor]=GetTime()+RETRY_SECONDS
    else F.verified[actor]=nil; F.tried[actor]=GetTime()+60+math.random(0,20) end
    if F.contacted[actor] then
        T.Send(actor,"provider",nil,"RELEASE",F.token); F.contacted[actor]=nil
    end
    if actor==F.alternate or actor==F.assigned or F.pending and actor==F.pending.name then
        search.bookFailed=true
        if F.pending and F.pending.name==actor then C.bookDemand=true end
        F.Trace((reason or "Relay unavailable").." at "..actor..(F.stage and (", "..F.stage.count.."/"..F.stage.total.." pages") or ""))
        if F.alternate and actor==F.assigned then F.assigned=nil; return end
        if actor~=F.alternate then F.assigned=nil end
        F.alternate=nil; F.pending=nil; F.stage=nil; F.wantMap=true; F.nextTry=GetTime()
    end
end
function F.Release()
    search.deskStage=nil
    if F.assigned and F.token then T.Send(F.assigned,"provider",nil,"RELEASE",F.token); T.Tick() end
end
local function available(c,name)
    return name and name~="0" and (search.declined[name] or 0)<=GetTime() and Q.RelayName(c,name) and not A.UnionControl.Blocked(name,c)
        and F.BookingStatus(c,name)~=false and (F.tried[name] or 0)<=GetTime() and not (T.offline[name] and T.offline[name].untilTime>GetTime())
end
local function candidate(c,except)
    local best,rank,count=nil,0,0
    for name,priority in pairs(search.members) do
        if name~=except and available(c,name) and priority>=rank then
            if priority>rank then count=0; rank=priority end
            count=count+1
            if math.random(count)==1 then best=name end
        end
    end
    return best
end
local function pauseSearch(clock,status)
    for name in pairs(F.contacted) do T.Send(name,"provider",nil,"RELEASE",F.token) end
    F.contacted={}; F.token=nil; C.bookDemand=nil; F.reportSearch=nil
    search.status=status; search.retryAt=clock+RETRY_SECONDS; search.deadline=nil; F.nextTry=search.retryAt
    if search.bookFailed then search.browseAfter=search.retryAt end
    C.Notice(status); C.Changed(true)
end
function F.CanBuy(c,name)
    return (name==F.assigned or search.members[name]~=nil) and available(c,name)
end
local function discover(c,clock)
    if search.validUntil and clock>=search.validUntil then search.selected=nil; search.members={}; search.scanned=nil; search.validUntil=nil end
    if search.selected and F.CanBuy(c,search.selected) then return search.selected end
    if search.scanned then
        search.selected=candidate(c)
        if search.bookFailed then
            local last=C.Ledger(false,c)
            local backup=F.backup or last and last.backup
            if backup and search.members[backup] and available(c,backup)
                and (not search.selected or search.members[backup]>=search.members[search.selected]) then search.selected=backup end
        end
        if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Candidates(search.members,search.selected) end
        if search.selected then return search.selected end
        if search.partial then
            -- Exhausting the names read so far says nothing about later rows.
            search.scanned=nil; search.partial=nil
        elseif search.bookFailed then return pauseSearch(clock,"No warlocks found.")
        elseif search.deadline and clock<search.deadline then
            F.nextTry=search.deadline
            return
        end
    end
    local members,partial,channelError=A.RelayChannel.Scan(c,available)
    if not members then
        -- The map delivery deadline starts when we have a desk to ask.
        search.deadline=nil
        return
    end
    if A.RelayChannel.lastScan then C.Verbose(A.RelayChannel.lastScan) end
    search.members=members; search.scanned=true; search.partial=partial; search.validUntil=clock+60; search.total=0
    for _ in pairs(members) do search.total=search.total+1 end
    search.selected=candidate(c)
    local last=C.Ledger(false,c)
    local preferred=F.backup or last and last.assignment
    if preferred and members[preferred] and available(c,preferred) and
        (not search.selected or members[preferred]>=members[search.selected]) then search.selected=preferred end
    if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Candidates(members,search.selected) end
    if search.selected then
        search.status=nil
        C.Verbose(("Found %d eligible channel members; selected %s."):format(search.total,search.selected))
        return search.selected
    end
    pauseSearch(clock,channelError or ((search.bookFailed or search.total==0) and "No warlocks found." or "No warlocks are available."))
end
function F.TryRelay(name)
    local c=T.Context()
    if not c or not C.db or A.RelayChannel.Initializing() then
        return "Directory is starting. Try again in 10 seconds."
    end
    F.Reset(c); C.SelectScope(c)
    if type(name)~="string" or name=="" then return "Usage: /twufts relay Firstname Lastname" end
    if not c.rosterList[name] or not available(c,name) then
        return "That name is not an available rostered relay in "..c.key.."."
    end
    if F.pending then return "A listing request is already pending for "..F.pending.name.."." end
    if F.assigned then return "Listings are already assigned to "..F.assigned.."." end
    if F.Request(true,true,true,name) then return "Queued a listing request for "..name.."." end
    return "Could not queue the listing request. Check /twufts doctor."
end
function F.Request(force,announce,full,manualRelay)
    local c=T.Context(); if not c or not C.db or A.RelayChannel.Initializing() then return false end
    F.Reset(c); C.SelectScope(c)
    if full then F.forceFull=true end
    local clock=GetTime()
    if force then C.bookDemand=true end
    expireSearch(clock)
    if search.retryAt then
        if not announce and clock<search.retryAt then return false end
        search.retryAt=nil; search.status=nil; search.scanned=nil; search.members={}; search.selected=nil; F.nextTry=0
        search.bookFailed=nil; search.declined={}
    end
    if F.pending then return true end
    if not force and clock<(F.nextTry or 0) then return false end
    local browsing=C.Browsing()
    if browsing and not F.assigned then search.startedAt=search.startedAt or clock end
    local recentRelay
    if not manualRelay and not F.forceFull and browsing and not F.assigned and not F.alternate and not search.selected and not search.checkedRecent then
        search.checkedRecent=true
        local saved=C.Ledger(false,c)
        if saved and type(saved.assignment)=="string" and type(saved.directoryAt)=="number"
            and saved.directoryRevision and type(saved.directoryRows)=="table" and next(saved.directoryRows) then
            local age=time()-saved.directoryAt
            if age>=0 and age<=RECENT_MAP_AGE and c.rosterList[saved.assignment] and available(c,saved.assignment) then
                recentRelay=saved.assignment
            end
        end
    end
    if manualRelay then
        if not c.rosterList[manualRelay] or not available(c,manualRelay) then return false end
        search.manualRelay=manualRelay
    end
    local name=manualRelay or recentRelay or F.assigned
    if manualRelay or recentRelay then
        -- A last successful map identifies a candidate, not current availability.
        A.RelayChannel.EndVisit()
        if recentRelay then search.scanned=nil end
        search.members[name]=search.members[name] or 1
    end
    if not manualRelay and F.alternate and F.CanBuy(c,F.alternate) then name=F.alternate end
    if not name or not available(c,name) then name=discover(c,clock) end
    if not name then return false end
    -- The login lookup ends here. Idle clients send no availability whispers.
    if not force and not browsing and not C.bookDemand then return true end
    if not F.reportSearch and (announce or F.announcedScope~=c.key) then
        F.announcedScope=c.key; F.reportSearch=true; C.Notice("Searching for warlocks.")
    end
    search.deadline=search.deadline or clock+SEARCH_SECONDS
    F.token=F.token or (P.liveBookPrefix..token())
    local db=C.Ledger(true,c)
    local cacheValid=type(db.directoryRows)=="table" and next(db.directoryRows)
    local rev=not F.forceFull and cacheValid and db.assignment==name and db.directoryRevision or "0"
    local id=F.token
    if not T.Send(name,"provider",function() return F.token==id end,"BUY",id,rev) then
        F.Unreachable(name,"BUY could not be queued"); search.bookFailed=true; F.wantMap=true; return false end
    F.contacted[name]=clock+P.bookLease; C.lastPollAt=clock
    F.pending={name=name,base=rev,untilAt=clock+(recentRelay and RECENT_RELAY_WAIT or 12),recent=recentRelay~=nil}
    if search.startedAt then
        search.lookupTarget=name
        search.lookupRoute=manualRelay and "manual relay" or recentRelay and "recent relay" or "channel discovery"
    end
    F.Trace("Requested listing book from "..name)
    F.wantMap=nil; F.nextTry=clock+1
    C.Changed(true); return true
end
local function assign(c,name,backup)
    if search.deskStage and search.deskStage.actor~=name then search.deskStage=nil end
    for other in pairs(F.contacted) do if other~=name then
        T.Send(other,"provider",nil,"RELEASE",F.token); F.contacted[other]=nil
    end end
    local db=C.Ledger(true,c)
    F.backup=backup or F.backup
    if F.backup==name then F.backup=nil end
    if not F.backup then
        if F.assigned and F.assigned~=name then F.backup=F.assigned
        elseif db.backup~=name then F.backup=db.backup end
    end
    db.backup=F.backup
    F.assigned=name; F.delay=nil; F.checkAt=F.contacted[name] or GetTime()+P.bookLease; F.tried[name]=nil
    if A.ChannelDiagnostics then A.ChannelDiagnostics.Assigned(c,name) end
end
local function mapReceived(c,name,backup)
    if not next(C.Ledger(true,c).directoryRows or {}) then
        F.Unreachable(name,"No listing book",true)
        return
    end
    if search.startedAt then
        local route=search.lookupTarget==name and search.lookupRoute or "relay handoff"
        search.lastDiscovery=("%.1fs via %s (%s)"):format(GetTime()-search.startedAt,name,route)
        search.startedAt=nil
    end
    search.checkedRecent=nil
    C.bookDemand=nil; assign(c,name,backup); F.alternate=nil; F.pending=nil; F.stage=nil
    if C.controlRoot then
        local root=C.controlRoot
        if type(root.mapRelays)~="table" then root.mapRelays={} end
        root.mapRelays[c.key]={name=name,at=time()}
    end
    search.deadline=nil; search.retryAt=nil; search.notified=nil; search.bookFailed=nil
    -- A responsive relay may still be missing a worker's latest publication.
    -- Check one backup at most once per five minutes. An empty live map can
    -- also use a relay seen in the same channel scan.
    if backup and available(c,backup) then search.members[backup]=search.members[backup] or 1 end
    local canCheck=GetTime()>=F.nextAlternate
    if canCheck or F.reportSearch then
        local active,availableCount=C.LiveCounts(C.Entries())
        local alternate
        if canCheck and active==0 then
            if F.backup and F.backup~=name and F.CanBuy(c,F.backup) then alternate=F.backup
            elseif availableCount==0 then alternate=candidate(c,name) end
        end
        if alternate then
            C.bookDemand=true; F.nextAlternate=GetTime()+300; F.alternate=alternate; F.wantMap=true; F.nextTry=0
            F.Trace("No Active listings from "..name..", checking backup "..alternate)
        elseif F.reportSearch then
            F.reportSearch=nil
            C.Notice(("TWUFTS summon listings: %d Active, %d Available. Type /ft for destinations. Type /twu for more info."):format(active,availableCount))
        end
    end
    C.Changed(true)
end
local function commit(c,actor,stage,revalidate)
    local db=C.Ledger(true,c)
    if stage.base~="0" and (db.assignment~=actor or stage.base~=db.directoryRevision or type(db.directoryRows)~="table") then
        F.forceFull=true; F.wantMap=true; return
    end
    local rows=stage.base=="0" and {} or P.Copy(db.directoryRows)
    local fragment
    for _,payload in ipairs(stage.pages) do
        local prefix=payload:sub(1,1)
        if prefix=="+" then
            if fragment then return end
            fragment=payload:sub(2); payload=""
        elseif prefix=="=" then
            if not fragment then return end
            payload=fragment..payload:sub(2); fragment=nil
        elseif fragment then return end
        for entry in payload:gmatch("[^;]+") do
        if entry:sub(1,1)=="-" then
            if stage.base=="0" then return end
            local origin,subject=entry:match("^%-([^%^]+)%^([^%^]+)$")
            if not origin or not A.ForeverIdentity.Name(origin) or not A.ForeverIdentity.Name(subject) then return end
            rows[origin.."^"..subject]=nil
        else
            local origin,mode,version,line=F.ReadEntry(entry)
            local r,reason=F.Row(c,origin,mode,version,line)
            if r then rows[origin.."^"..r.subject]=entry
            elseif reason~="unknown character" then return end
        end
    end end
    if fragment then return end
    if not next(rows) and db.assignment~=actor then return false,"no listings" end
    local byActor,modes={},{}
    local hasActive,hasAvailable=false,false
    for _,entry in pairs(rows) do
        if type(entry)~="string" then return end
        local origin,mode,version,line=F.ReadEntry(entry)
        local r=origin and F.Row(c,origin,mode,version,line)
        if not r or modes[origin] and modes[origin]~=mode then return end
        r.serviceMode=mode; r.serviceVersion=version
        if r.mode=="active" then hasActive=true elseif r.mode=="available" then hasAvailable=true end
        modes[origin]=mode; byActor[origin]=byActor[origin] or {}; table.insert(byActor[origin],r)
    end
    if actor==F.alternate and F.assigned and not hasActive then
        local active,available=C.LiveCounts(C.Entries())
        if not hasAvailable or active+available>0 then return false,"empty backup" end
    end
    for name,mode in pairs(modes) do if Q.Role(c,name)~=mode then Q.Remember(c,name,mode) end end
    C.listings={}; C.providers={}; db.catalog={}; db.removed={}; db.tipSettings={}
    for origin,list in pairs(byActor) do C.ApplyCatalog(origin,list,c) end
    C.lastSnapshot=GetTime(); C.lastSnapshotRows=0
    for _,entries in pairs(C.listings) do for _ in pairs(entries) do C.lastSnapshotRows=C.lastSnapshotRows+1 end end
    F.forceFull=nil; db.directoryRevision=stage.id; db.directoryRows=rows; db.assignment=actor; db.directoryAt=time()
    if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Book(actor,stage.id,byActor,revalidate) end
    if not revalidate then
        F.Trace("Applied map rev "..stage.id.." from "..actor..", "..C.lastSnapshotRows.." listings")
        T.Count("completeBuyPackages")
    end
    C.Changed(true); return true
end
function F.CustomerReceive(c,actor,kind,f,mode,version)
    if not C.db then return end
    C.SelectScope(c)
    expireSearch(GetTime())
    if kind=="ALERT" then
        local booking=C.Active()
        if actor==F.assigned or F.pending and actor==F.pending.name or booking and booking.candidates and booking.candidates[actor] then return A.SignedAlerts.Receive(c,actor,f) end
        return
    end
    local probe=F.probes[actor]
    if kind=="READY" and probe and probe.id==f[1] and probe.expires>GetTime() then
        F.probes[actor]=nil; F.Remember(c,actor,mode,version)
        if A.ChannelDiagnostics then A.ChannelDiagnostics.Reply(actor,kind) end
        local h=F.pendingHandoff
        if h and h.target==actor and h.expires>GetTime() then
            F.pendingHandoff=nil; C.Receive(h.prefix,h.data,h.channel,h.raw)
        end
        local r=C.Active()
        if r and r.state=="requested" then C.NotifyCandidates(r)
        elseif r and r.state=="quote" and F.confirmID==r.id and r.winner==actor then
            F.confirmID=nil; C.Confirm()
        end
        return
    end
    -- The assigned desk keeps publishing while an optional backup is answering.
    local deskUpdate=F.alternate and actor==F.assigned and kind=="PAGE"
    if F.alternate and actor~=F.alternate and not deskUpdate then return end
    local expected=actor==F.assigned or F.pending and actor==F.pending.name
    if f[1]~=F.token or not expected and (F.assigned or (F.contacted[actor] or 0)<=GetTime()) then return end
    if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Reply(actor,kind) end
    if kind=="NO_BOOK" then
        if not F.pending or F.pending.name~=actor or not Q.CurrentVersion(c,mode,version) then return end
        local db=C.Ledger(true,c)
        if f[2]~="0" and F.stage and tonumber(f[2])<tonumber(F.stage.id) then return end
        if f[2]~="0" and db.assignment==actor then
            if tonumber(f[2])<(tonumber(db.directoryRevision) or 0) then return end
            commit(c,actor,{id=f[2],base="0",pages={}})
        end
        F.Remember(c,actor,mode,version)
        F.Unreachable(actor,"No listing book",true)
        return
    end
    F.Remember(c,actor,mode,version)
    if (kind=="PAGE" or kind=="READY") and not F.Verified(c,actor) then
        if expected then F.Unreachable(actor,"Incompatible "..mode..version) end
        return
    end
    if A.ChannelDiagnostics and (kind=="PAGE" or kind=="READY") then A.ChannelDiagnostics.Reply(actor,kind) end
    if F.pending and F.pending.name==actor and (kind=="PAGE" or kind=="READY") then F.pending.recent=false end
    if not expected and (kind=="PAGE" or kind=="READY") then
        F.stage=nil; F.pending={name=actor,untilAt=GetTime()+30}
    end
    local db=C.Ledger(true,c)
    if kind=="READY" then
        local checked=F.pending and F.pending.check
        local backup=f[3]~=actor and available(c,f[3]) and f[3] or nil
        if F.pending and backup then F.pending.backup=backup end
        -- A late acknowledgement of the cached book cannot complete an
        -- update whose pages have already started arriving.
        if F.stage then return end
        if not F.alternate and available(c,f[4]) and f[4]~=actor and GetTime()>=(F.referAt or 0) then
            F.referAt=GetTime()+60; F.Release(); F.Unreachable(actor,"Reassigned to "..f[4]); F.backup=f[4]; search.members[f[4]]=1; search.selected=f[4]; return
        end
        if checked or db.assignment==actor and f[2]==db.directoryRevision then
            if checked then F.pending=nil; assign(c,actor,backup) else
                -- READY confirms the saved book. The transient display may have
                -- been cleared while identity or a transport route was unavailable.
                if F.forceFull or type(db.directoryRows)~="table" or not next(db.directoryRows)
                    or not commit(c,actor,{id=f[2],base=f[2],pages={}},true) then
                    F.forceFull=true; F.wantMap=true; C.bookDemand=true
                    if F.pending and F.pending.base~="0" then F.pending=nil end
                    F.nextTry=GetTime()
                    return
                end
                F.Trace(("Confirmed cached map rev %s from %s, %d listings"):format(f[2],actor,C.lastSnapshotRows))
                mapReceived(c,actor,backup)
            end
        elseif F.pending then F.pending.untilAt=GetTime()+30 end
    elseif kind=="PAGE" then
        if not F.alternate and available(c,f[8]) and f[8]~=actor and GetTime()>=(F.referAt or 0) then
            F.referAt=GetTime()+60; F.assigned=actor; F.Release(); F.Unreachable(actor,"Reassigned to "..f[8]); F.backup=f[8]; search.members[f[8]]=1; search.selected=f[8]; return
        end
        if not P.UInt(f[3],9000000000000) or f[2]~="0" and not P.UInt(f[2],9000000000000) then return end
        if db.assignment==actor and tonumber(f[3])<(tonumber(db.directoryRevision) or 0) then return end
        local old=F.stage
        if deskUpdate then old=nil end
        local partial=search.deskStage
        if partial and partial.actor==actor and partial.token==F.token then
            old=partial
        end
        if old and tonumber(old.id)>tonumber(f[3]) then return end
        if old and old.id==f[3] and old.base~=f[2] then return end
        local stage,done=F.Stage(old,f[3],f[4],f[5],f[6])
        if not stage then return end
        if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Pages(actor,stage) end
        if not stage.base then F.Trace("First page of "..stage.total.." from "..actor.." for map rev "..stage.id) end
        stage.base=f[2]
        if deskUpdate then
            stage.actor=actor; stage.token=F.token; search.deskStage=stage
            if done then
                search.deskStage=nil
                if stage.base=="0" or stage.base==db.directoryRevision then commit(c,actor,stage) end
            end
            return
        end
        if old==partial then search.deskStage=nil end
        F.stage=stage; search.deadline=search.deadline or GetTime()+SEARCH_SECONDS
        F.pending=F.pending or {name=actor}
        F.pending.proof=nil; F.pending.check=nil; F.pending.untilAt=GetTime()+30
        if f[7]~=actor and available(c,f[7]) then F.pending.backup=f[7] end
        if done then
            local applied,reason=commit(c,actor,stage)
            if applied then
                mapReceived(c,actor,F.pending.backup)
            elseif reason=="no listings" then
                F.Unreachable(actor,"No listing book",true)
            elseif reason=="empty backup" then
                if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Outcome(actor,"Backup had no usable live listings") end
                F.Trace("Backup "..actor.." also has no Active listings, retaining "..F.assigned)
                T.Send(actor,"provider",nil,"RELEASE",F.token); F.contacted[actor]=nil
                F.alternate=nil; F.wantMap=true; F.nextTry=0
            elseif stage.base=="0" then
                F.forceFull=true; F.Unreachable(actor,"Rejected full map")
            else
                F.Trace("Map rev "..stage.id.." could not be applied, requesting a full map")
                if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Outcome(actor,"Delta could not be applied, requesting full book") end
                F.forceFull=true; F.wantMap=true; C.bookDemand=true
            end
            F.stage=nil; F.pending=nil
        end
    end
end
function F.CustomerTick(c)
    if not C.db then return end
    C.SelectScope(c)
    local clock=GetTime()
    if A.RelayChannel.Initializing() then return end
    expireSearch(clock)
    local pending=F.pending
    if pending and pending.untilAt<=clock then
        T.Count("directoryRetries")
        -- Give another visible relay the next turn. Retry a known relay once
        -- if it was the only option and its first page may have been lost.
        local id=F.token
        if pending.recent then
            -- A quiet cached desk has not been seen online this visit. Let fresh roster evidence
            -- qualify it again, and give the new request its own token to reject late pages.
            F.Unreachable(pending.name,"Recent relay did not answer")
            F.tried[pending.name]=nil; F.token=nil; search.deadline=nil
        elseif not F.assigned and not F.stage and not pending.proof and not pending.check and not pending.retried
            and F.Verified(c,pending.name) and not candidate(c,pending.name)
            and T.Send(pending.name,"provider",function() return F.token==id end,"BUY",id,pending.base or "0") then
            pending.retried=true; pending.untilAt=clock+10
            F.Trace("No first map page from "..pending.name..", retried map request")
        else
            if not pending.proof and not pending.check and not F.stage then search.missingPages=pending.name end
            F.Unreachable(pending.name,"Timed out")
        end
    end
    if F.assigned and not F.pending and clock>=F.checkAt and not C.Browsing() then
        F.Release()
        F.assigned=nil; F.token=nil; F.contacted={}; search.scanned=nil; search.members={}; search.selected=nil
    end
    if not F.pending and clock>=(F.nextTry or 0) and (F.wantMap or not F.assigned) then F.Request() end
    if clock>=(F.cleanAt or 0) then
        F.cleanAt=clock+30; T.Cleanup()
        local db=C.Ledger(false,c)
        if db and clock>=(F.nextReceipts or 0) then
            F.nextReceipts=clock+300; local pending={}
            for id,r in pairs(db.history or {}) do
                if not r.paidAt and r.winner and c.list[r.winner] and (r.state=="confirmed" or r.state=="summoned")
                    and (r.confirmed or r.started or 0)>time()-7*86400 then pending[#pending+1]={id=id,name=r.winner} end
            end
            F.receipts=pending
        end
    end
    if F.receipts and #F.receipts>0 and clock>=(F.nextReceipt or 0) then
        local row=table.remove(F.receipts); F.nextReceipt=clock+2
        T.Send(row.name,"provider",nil,"RECEIPT_GET",row.id)
    end
end
