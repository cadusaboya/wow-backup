local _, A = ...
local I,P,T=A.ForeverIdentity,A.UnionProtocol,A.UnionTransport
local C={ listings={}, polls={}, stages={}, providers={}, serial=0 }
A.Customer=C
local function grouped()
    local g=I.Call(IsInGroup); local raid=I.Call(IsInRaid)
    if type(g)~="boolean" or type(raid)~="boolean" then return nil end
    return g or raid
end
function C.Grouped() return grouped() end
function C.ID() C.serial=C.serial+1; return P.NewID(C.serial) end
function C.Changed(defer)
    local r=C.db and C.db.active
    local state=r and (r.id.." / "..r.state)
    if state~=C.traceState then
        C.traceState=state
        C.Verbose("Booking "..(state or "cleared")..".")
    end
    if defer then C.uiDirty=true; return end
    C.uiDirty=nil
    if A.UnionUI and A.UnionUI.Refresh then T.Count("uiRefreshes"); A.UnionUI.Refresh() end
end
local function rosterMember()
    local c=T.Context()
    return c and A.UnionRoster.scopes[c.key] and A.UnionRoster.scopes[c.key][c.me]~=nil
end
function C.IsVerbose()
    return C.db and C.db.verbose==true and rosterMember()
end
function C.Verbose(text)
    if C.db and C.db.verbose==true and A.UnionUI then A.UnionUI.System("TWUFTS: "..text) end
end
function C.ToggleVerbose()
    if not C.db or not rosterMember() then return end
    if C.db.verbose==true then
        C.Verbose("Running /twufts verbose. Verbose off.")
        C.db.verbose=nil
    else
        C.db.verbose=true
        C.Verbose("Running /twufts verbose. Verbose on.")
    end
end
function C.Notice(text)
    C.lastNotice=text
    C.uiDirty=true
    if A.UnionUI then A.UnionUI.System(text) end
end
function C.Init(db)
    if db==nil then db={schema=1} end
    if type(db)~="table" or db.schema~=1 then C.error="Unsupported customer database; retained without modification."; return nil end
    if A.UnionControl and not A.UnionControl.Validate(db) then C.error="Invalid saved union controls; retained."; return nil end
    if C.ValidateLedger and not C.ValidateLedger(db) then C.error="Invalid saved customer history; retained without modification."; return nil end
    local r=db.active
    if r then
        if type(r)=="table" and r.ticket~=nil and (type(r.ticket)~="table" or not P.Validate("TICKET",r.ticket)) then C.error="Invalid saved handoff ticket; retained."; return nil end
        if type(r)~="table" or not P.ID(r.id) or not P.Integer(r.started,0,4102444800) or type(r.candidates)~="table" or type(r.scope)~="string"
            or (r.state~="requested" and r.state~="quote" and r.state~="confirming" and r.state~="confirmed" and r.state~="summoned") then
            C.error="Invalid saved request; retained without modification."; return nil
        end
        for actor,e in pairs(r.candidates) do
            if not I.Name(actor) or type(e)~="table" or not I.Name(e.subject) or not P.Integer(e.map,1,99999) or not P.Integer(e.x,0,10000)
                or not P.Integer(e.y,0,10000) or not P.Integer(e.price,0,999999900) or not P.Integer(e.rev,0,9000000000000) then C.error="Invalid saved candidate; retained."; return nil end
        end
        if r.groupJoined~=nil and type(r.groupJoined)~="boolean" then C.error="Invalid saved group state; retained."; return nil end
        if r.confirmedAt~=nil and not P.Integer(r.confirmedAt,r.started,4102444800) then C.error="Invalid saved confirmation time; retained."; return nil end
        if r.state~="requested" and (not r.candidates[r.winner] or not P.ID(r.token) or not P.Integer(r.price,0,999999900)) then C.error="Invalid saved quote; retained."; return nil end
        -- Quotes and requests expire naturally at the provider after a reload.
        -- Confirmed waits retain their original wall-clock deadline across reloads.
        if r.state=="confirming" and r.groupJoined then r.state="confirmed" end
        if r.state=="confirmed" or r.state=="summoned" then
            local history=db.scopes and db.scopes[r.scope] and db.scopes[r.scope].history
            local saved=history and history[r.id]
            r.confirmedAt=r.confirmedAt or (saved and saved.confirmed) or r.started
            r.deadline=nil
        end
        if r.state=="confirming" then
            r.confirmedAt=r.confirmedAt or r.started
            r.deadline=GetTime()+math.max(0,r.confirmedAt+P.confirmedTimeout-time()); r.nextRetry=GetTime()+1
        elseif r.state~="confirmed" and r.state~="summoned" then db.active=nil end
    end
    -- Upgrade existing five-minute limits without extending an already shorter wait.
    if db.retryWindow~=60 then
        for _,data in pairs(db.scopes or {}) do for _,records in ipairs({data.declines or {},data.timeouts or {}}) do
            for _,record in pairs(records) do if record.untilAt>0 then record.untilAt=math.max(1,record.untilAt-240) end end
        end end
        db.retryWindow=60
    end
    C.timeout=nil; C.db=db; C.refreshUntil=GetTime()+120; C.nextPoll=nil; C.ExpireConfirmed(); return db
end
function C.Active() return C.db and C.db.active end
function C.ConfirmedExpired(r)
    return r and r.state=="confirmed" and not r.groupJoined and time()>=(r.confirmedAt or r.started)+P.confirmedTimeout
end
function C.ExpireConfirmed()
    if C.ObserveGroup then C.ObserveGroup() end
    local r=C.Active(); if not C.ConfirmedExpired(r) then return false end
    local ctx=T.Context()
    if ctx and ctx.key==r.scope then
        for actor in pairs(ctx.list) do if C.Expected(ctx,r,actor) then T.Send(actor,"provider",nil,"EXPIRE",r.id) end end
    end
    if C.ClearRequestLimits then C.ClearRequestLimits(r) end
    local history=C.db.scopes and C.db.scopes[r.scope] and C.db.scopes[r.scope].history
    local saved=history and history[r.id]; if saved and not saved.paidAt then saved.state="expired" end
    C.db.active=nil; C.timeout=nil
    C.Notice("Your confirmed summon request expired after 15 minutes. You can request another summon."); C.Changed(); return true
end
function C.Timeout()
    local ctx=T.Context()
    return ctx and C.timeout and C.timeout.scope==ctx.key and C.timeout or nil
end
function C.TimeoutStatus()
    local r=C.Timeout(); if not r then return nil,false end
    local reason=C.CooldownMessage(r.location)
    local text
    if reason then text="Oh no, no warlock responded.\n\n"..reason
    elseif C.TimeoutRecord(r.location,false) then text="Oh no, no warlock responded. You can send one more request for this location over the next 60 seconds."
    else text="Oh no, no warlock responded. You can send a new request for this location." end
    if r.error then text=text.."\n\n"..r.error end
    return text,reason==nil
end
function C.RetryTimedOut()
    local r=C.Timeout(); if not r or C.Active() then return false end
    local entries={}
    for _,e in ipairs(C.Entries()) do
        if e.mode~="offline" and C.SameLocation(e,r.location) then entries[#entries+1]=e end
    end
    local ok,reason=C.Request(entries)
    if not ok then r.error=reason; C.Changed() end
    return ok,reason
end
-- Every customer in a supported scope subscribes automatically; customers are
-- never required to appear in the provider roster. Only destinations are allowlisted.
function C.SelectScope(ctx)
    if A.ChannelDiagnostics then A.ChannelDiagnostics.Context(ctx) end
    if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Context(ctx) end
    local db=C.db and C.db.scopes and C.db.scopes[ctx.key]
    local revision=A.UnionRoster.revision
    if db and (db.authorizationRevision~=revision or db.directoryProtocol~=5) then
        -- Public caches are disposable; preserve receipts, history and active bookings.
        db.catalog={}; db.tipSettings={}; db.removed={}; db.serviceProducts={}
        db.authorizationRevision=revision; db.directoryProtocol=5; db.directoryRevision=nil; db.directoryAt=nil; db.assignment=nil; db.directoryRows=nil; db.backup=nil
        C.listings={}; C.stages={}; C.polls={}; C.providers={}; C.nextPoll=nil
    end
    if C.scope~=ctx.key then
        C.listings={}; C.stages={}; C.polls={}; C.providers={}; C.lastSnapshot=nil; C.lastSnapshotRows=nil; C.lastPollAt=nil; C.scope=ctx.key
        if A.ListingFeed then A.ListingFeed.ResetSearch() end
    end
end
function C.RefreshDemand(seconds)
    local now=GetTime()
    A.ListingFeed.BrowseAgain()
    C.bookDemand=true
    C.refreshUntil=math.max(C.refreshUntil or 0,now+(seconds or 60))
    -- A map open redraws local pins immediately. Share the next network check
    -- across map opens, map ID changes and the summons window.
    local due=math.max(now,(C.lastPollAt or -10)+10,(C.lastSnapshot or -10)+10)
    C.nextPoll=math.min(C.nextPoll or due,due)
end
function C.AreaRefresh(seconds)
    local now=GetTime()
    C.refreshUntil=math.max(C.refreshUntil or 0,now+seconds)
    -- Login, world entry and several zone events can describe one transition.
    local due=math.max(now+2,(C.lastPollAt or -10)+10)
    C.nextPoll=math.min(C.nextPoll or due,due)
end
function C.Browsing()
    local W=A.UnionUI
    if W and W.discoveryPanel and I.Call(W.discoveryPanel.IsVisible,W.discoveryPanel) then return true end
    for _,f in pairs({world=WorldMapFrame,battlefield=BattlefieldMapFrame,list=W and W.summons,home=W and W.home}) do
        if f and type(f.IsShown)=="function" and I.Call(f.IsShown,f)==true then return true end
    end
    return false
end
function C.Poll(force,full)
    if force then C.bookDemand=true end
    local feed=A.ListingFeed
    if not force and feed.assigned and not feed.pending and C.lastSnapshot and GetTime()-C.lastSnapshot<10 then return false end
    if not feed.pending or feed.pending.check then feed.wantMap=true end
    return feed.Request(force,force,full)
end
function C.LiveCounts(entries)
    local seen,active,available={},0,0
    for _,e in ipairs(entries) do
        if not e.stale and not seen[e.subject] and (e.mode=="active" or e.mode=="available") then
            seen[e.subject]=true
            if e.mode=="active" then active=active+1 else available=available+1 end
        end
    end
    return active,available
end
C.OFFLINE_MAX_AGE=7*24*60*60
function C.OfflineEntry(e)
    local r=P.Copy(e)
    r.offlineSince=e.mode=="offline" and (e.offlineSince or e.seenAt or 0) or ((e.seenAt or 0)+100)
    r.mode="offline"; return r
end
function C.Unreachable(actor,keepDirectory)
    local at=time(); C.providers[actor]=nil
    if A.ListingFeed and not keepDirectory then A.ListingFeed.Unreachable(actor) end
    for subject,e in pairs(C.listings[actor] or {}) do
        if e.mode~="offline" then
            -- A late failed probe must not restart an already-expired online lease.
            e.offlineSince=math.min(at,C.OfflineEntry(e).offlineSince); e.mode="offline"
        end
        e.expires=0
        local db=C.Ledger(false); local saved=db and db.catalog[subject]
        if saved and saved.actor==actor and saved.rev==e.rev then db.catalog[subject]=P.Copy(e) end
    end
    C.stages[actor]=nil; C.Changed()
end
function C.VisibleOffline(e)
    return e.offlineSince and e.offlineSince>0 and time()-e.offlineSince<=C.OFFLINE_MAX_AGE
end
function C.Entries()
    local out={}; local ctx=T.Context(); if not ctx or not C.db then return out end
    -- Restore last-known positions even before polling, with no online controller.
    -- Cached rows remain offline-only until a fresh authenticated listing arrives.
    C.SelectScope(ctx)
    local best={}; local db=C.Ledger()
    for subject,e in pairs(db and db.catalog or {}) do if ctx.list[e.actor] and ctx.list[subject]==ctx.list[e.actor] then local r=C.OfflineEntry(e)
        if db.directoryRows and not C.lastSnapshot and e.mode~="offline" and e.mode~="delist" then r=P.Copy(e); r.stale=true end
        r.expires=0; best[subject]=r end end
    for actor,entries in pairs(C.listings) do if ctx.list[actor] then for subject,e in pairs(entries) do
        if ctx.list[subject]==ctx.list[actor] then
            local old=best[subject]
            local r=e.expires<=GetTime() and C.OfflineEntry(e) or P.Copy(e)
            local rank={offline=0,available=1,active=2}
            if not old or r.rev>old.rev or (r.rev==old.rev and ((rank[r.mode] or 0)>(rank[old.mode] or 0)
                or (r.mode==old.mode and r.expires>old.expires))) then best[subject]=r end
        end
    end end end
    for subject,e in pairs(best) do
        local solo=A.ServiceIdentity and A.ServiceIdentity.Role(ctx,subject)=="S"
        if (not solo or e.mode=="active") and (e.mode~="offline" or C.VisibleOffline(e)) then
        local live=false
        for actor,entries in pairs(C.listings) do local candidate=entries[subject]
            if candidate and ctx.list[actor]==ctx.list[subject] and candidate.expires>GetTime() and candidate.rev==e.rev and candidate.mode==e.mode and candidate.price==e.price then out[#out+1]=candidate; live=true end
        end
        if not live then out[#out+1]=e end
        end
    end
    if A.UnionControl then
        local allowed={}; for _,e in ipairs(out) do if A.ServiceIdentity.ServiceAllowed(ctx,e.actor,e.serviceMode) and not A.UnionControl.Blocked(e.subject,ctx) then allowed[#allowed+1]=e end end; out=allowed
    end
    table.sort(out,function(a,b) return a.subject<b.subject end); return out
end

function C.RequestStatus()
    local r=C.Active(); if not r then return nil end
    if r.state=="confirmed" then
        if r.groupJoined then return "Waiting for your summon from "..r.subject..". You have joined the warlock's group." end
        return "Waiting for your summon from "..r.subject..".\n\nRequest expires in "..math.max(0,(r.confirmedAt or r.started)+P.confirmedTimeout-time()).." seconds."
    end
    if r.state~="requested" then return nil end
    local location=r.location or next(r.candidates) and select(2,next(r.candidates))
    local place=location and A.UnionMap.Place(location) or "the selected location"
    local lines={"You have requested a summons to "..place..". Waiting for a warlock to confirm."}
    local notified=0; for _ in pairs(r.notified or {}) do notified=notified+1 end
    if notified>0 then lines[#lines+1]=notified.." warlock"..(notified==1 and " was" or "s were").." notified."
    else lines[#lines+1]="Contacting available warlocks..." end
    if r.relog then lines[#lines+1]="The warlock is playing another character right now. We are checking if they're available to log over to do a summons." end
    lines[#lines+1]="Requests time out after 30 seconds. "..math.max(0,math.ceil(r.deadline-GetTime())).." seconds remaining."
    return table.concat(lines,"\n\n")
end

function C.NotifyCandidates(r)
    local ctx=T.Context(); if not ctx or ctx.key~=r.scope or r.state~="requested" or r.deadline<=GetTime() then return 0 end
    local function pending(c,name) return C.Active()==r and r.state=="requested" and r.deadline>GetTime() and r.scope==c.key and r.candidates[name]~=nil end
    local sent,versionProblem=0,nil
    for actor,e in pairs(r.candidates) do if not (r.seenActors and r.seenActors[actor]) then
        local allowed,reason=A.ListingFeed.BookingStatus(ctx,actor)
        if allowed==false then versionProblem=reason
        elseif not allowed then
            if A.ListingFeed.ProbeBooking(ctx,actor) then sent=sent+1 end
        elseif T.Send(actor,"provider",pending,"REQ",r.id,e.subject,e.rev,e.price,e.mode) then
            sent=sent+1
            local ledger=C.Ledger(false); local first=true
            for _,h in pairs(ledger and ledger.history or {}) do if h.id~=r.id then first=false; break end end
            T.Send(actor,"provider",pending,"FIRST",r.id,first and "1" or "0")
        end
    end end
    if sent==0 and versionProblem then
        C.db.active=nil; C.Changed(); C.Notice(versionProblem)
    end
    r.nextNotify=GetTime()+5; return sent,versionProblem
end
function C.Request(entries)
    if A.UnionControl then local allowed,text=A.UnionControl.CanRequest(); if not allowed then return false,text end end
    C.ExpireConfirmed()
    local ctx=T.Context(); if not ctx or not C.db then return false,"Service communication is unavailable. Open diagnostics for details." end
    if C.Active() then return false,"You already have an active summon request." end
    local ledger=C.Ledger(); local count=0; for _ in pairs(ledger.history) do count=count+1 end
    if count>=10000 then return false,"Your saved summon history has reached its capacity." end
    if grouped()~=false then return false,"You must leave your party or raid to request a summons." end
    -- The map supplies the selected listing and its responsible provider.
    local candidates={}; local n=0; local versionProblem
    for _,e in ipairs(entries) do
        local live=C.listings[e.actor] and C.listings[e.actor][e.subject]
        if live and live.mode~="offline" and live.rev==e.rev and live.expires>GetTime() and ctx.list[e.actor] and ctx.list[e.subject]==ctx.list[e.actor] then
            local allowed,reason=A.ListingFeed.BookingStatus(ctx,e.actor,live)
            if allowed==false then versionProblem=reason
            else
                local old=candidates[e.actor]
                if not old then n=n+1 end
                if not old or (live.mode=="active" and old.mode~="active") or (live.mode==old.mode and live.subject==live.actor) then candidates[e.actor]=P.Copy(live) end
            end
        end
    end
    if n>1 then
        local chosen
        for _,e in pairs(candidates) do
            if not chosen or e.mode=="active" and chosen.mode~="active" or e.mode==chosen.mode and
                (e.subject<chosen.subject or e.subject==chosen.subject and e.actor<chosen.actor) then chosen=e end
        end
        candidates={[chosen.actor]=chosen}
    end
    if n==0 then return false,versionProblem or "These providers are no longer available. Refresh the map." end
    for _,e in pairs(candidates) do
        local reason=C.CooldownMessage(e); if reason then return false,reason end
    end
    local r={id=C.ID(),state="requested",started=time(),deadline=GetTime()+30,candidates=candidates,scope=ctx.key,notified={},relog=true}
    local sent=0
    C.db.active=r
    for _,e in pairs(candidates) do
        r.location=r.location or {map=e.map,x=e.x,y=e.y}; if e.mode=="active" then r.relog=false end
    end
    sent,versionProblem=C.NotifyCandidates(r)
    if sent==0 then C.db.active=nil; return false,versionProblem or "The request could not be queued. Please try again." end
    local used={}
    for _,e in pairs(candidates) do
        local record=C.TimeoutRecord(e,false)
        if record and not used[record] then record.retries=1; used[record]=true end
    end
    C.timeout=nil; C.db.active=r
    if A.UnionUI and A.UnionUI.RequestBell then A.UnionUI.RequestBell() end
    C.Changed(); return true
end
-- The assigned warlock verifies that the whisper recipient actually helps its raid.
function C.InviteWhisper(text,recipient)
    if not I.Readable(text) or type(text)~="string" or not text:lower():match("^%s*inv%s*$") then return end
    local r=C.Active(); local c=T.Context(); local desk=c and I.Sender(c,recipient)
    if not desk or not r or (r.state~="confirmed" and r.state~="summoned") or r.scope~=c.key
        or desk==r.subject or C.Expected(c,r,desk) or A.UnionControl.Blocked(desk,c) then return end
    T.Send(r.subject,"provider",function(ctx,name)
        return C.Active()==r and (r.state=="confirmed" or r.state=="summoned") and C.Expected(ctx,r,name) and name==r.subject
    end,"INVITE_FOR",r.id,desk)
end
function C.Expected(ctx,r,actor)
    return ctx and r and ctx.key==r.scope and r.winner and ctx.list[r.winner]~=nil
        and ctx.list[actor]==ctx.list[r.winner] and ctx.list[r.subject]==ctx.list[r.winner]
        and (not A.UnionControl or (not A.UnionControl.Blocked(actor,ctx) and not A.UnionControl.Blocked(r.subject,ctx)))
end
-- Once this request's assigned warlock is in the group, user cancellation
-- stays locked for the request, including after leaving the group or reloading.
-- Provider cancellations, expiry and scheduled resets still use C.Cancel.
function C.ObserveGroup()
    local r=C.Active()
    if not r then return false end
    if r.groupJoined then
        r.deadline=nil
        if r.state=="confirming" then r.state="confirmed"; if C.ClearRequestLimits then C.ClearRequestLimits(r) end; if C.Remember then C.Remember(r) end end
        return true
    end
    if r.state~="confirming" and r.state~="confirmed" and r.state~="summoned" then return false end
    local ctx=T.Context()
    if not C.Expected(ctx,r,r.subject) then return false end
    local function complete(a,b)
        if not I.Readable(a) or not I.Readable(b) or type(a)~="string" then return nil end
        if I.Name(a) and (b==nil or b=="") then return a end
        if type(b)=="string" and I.Name(a.." "..b) then return a.." "..b end
    end
    for _,family in ipairs({"party","raid"}) do for j=1,(family=="raid" and 40 or 4) do
        local unit=family..j
        local a,b=I.Call(UnitName,unit); local d,e=I.Call(UnitFullName,unit)
        local short,full=complete(a,b),complete(d,e)
        if not (short and full and short~=full) and (full or short)==r.subject then r.groupJoined=true; return C.ObserveGroup() end
    end end
    return false
end
function C.CanCancel()
    local joined=C.ObserveGroup()
    local r=C.Active()
    if r and (r.state=="confirming" or r.state=="confirmed" or r.state=="summoned") then return false end
    return not joined
end
function C.UserCancel(reason)
    if not C.CanCancel() then return false end
    return C.Cancel(reason)
end
function C.Cancel(reason,preserveLimits,explicitReset)
    local r=C.Active(); local timeout=C.timeout
    -- Release local state before any network operation; no acknowledgement required.
    if C.db then C.db.active=nil end
    C.timeout=nil
    if not preserveLimits and r and C.ClearRequestLimits then pcall(C.ClearRequestLimits,r) end
    if not preserveLimits and timeout and C.ClearRequestLimits then pcall(C.ClearRequestLimits,timeout) end
    if type(r)=="table" then
        local history=C.db and C.db.scopes and C.db.scopes[r.scope] and C.db.scopes[r.scope].history
        local saved=history and history[r.id]; if saved and not saved.paidAt then saved.state="cancelled" end
        local ok,ctx=pcall(T.Context); local targets={}
        if ok and ctx and ctx.key==r.scope and P.ID(r.id) then
            for actor in pairs(type(r.candidates)=="table" and r.candidates or {}) do if ctx.list[actor] then targets[actor]=true end end
            if r.winner then for actor in pairs(ctx.list) do if C.Expected(ctx,r,actor) then targets[actor]=true end end end
            for actor in pairs(targets) do
                if explicitReset then pcall(T.Send,actor,"provider",nil,"ABORT",r.id) end
                pcall(T.Send,actor,"provider",nil,"NO",r.id) -- compatibility with older providers
            end
        end
    end
    C.Changed(); if reason then C.Notice(reason) end
    return true
end
function C.CancelAll()
    if not C.CanCancel() then C.Notice("Your summon is confirmed. Ask your warlock to cancel or clear it."); return false end
    -- Both slash aliases clear unconfirmed requests; confirmed bookings belong to the provider.
    return C.Cancel("All active summon requests cancelled.",nil,true)
end
-- Only the selected provider group can recover a confirmation, using the original offer token.
function C.SendConfirmation(r,recover)
    local ctx=T.Context(); if not C.Expected(ctx,r,r.winner) then return false end
    local function guard(c,actor) return C.Active()==r and (r.state=="quote" or r.state=="confirming") and C.Expected(c,r,actor) end
    local function sendYes(actor)
        local allowed=A.ListingFeed.BookingStatus(ctx,actor)
        if allowed then return T.Send(actor,"provider",guard,"YES",r.id,r.token) end
        if allowed==nil then A.ListingFeed.ProbeBooking(ctx,actor) end
        return false
    end
    local sent=sendYes(r.winner)
    if recover then
        for actor in pairs(ctx.list) do
            if actor~=r.winner and C.Expected(ctx,r,actor) and (actor==r.subject or (C.providers[actor] or 0)>GetTime()) then
                sent=sendYes(actor) or sent
            end
        end
    end
    return sent
end
function C.Confirm()
    if A.UnionControl then local allowed,text=A.UnionControl.CanRequest(); if not allowed then C.Notice(text); return false end end
    local r=C.Active(); local ctx=T.Context()
    if not r or r.state~="quote" or not C.Expected(ctx,r,r.winner) then return false end
    if not r.deadline or r.deadline<=GetTime() then C.Cancel("The price confirmation expired. Please request again."); return false end
    if grouped()~=false then A.UnionUI.Message("You must leave your party or raid before confirming your summons."); return false end
    local allowed,reason=A.ListingFeed.BookingStatus(ctx,r.winner)
    if allowed==false then C.Notice(reason); return false end
    if allowed==nil then
        if A.ListingFeed.ProbeBooking(ctx,r.winner) then A.ListingFeed.confirmID=r.id end
        return false
    end
    if not C.SendConfirmation(r,false) then return false end
    r.confirmedAt=time(); r.state="confirming"; r.deadline=GetTime()+P.confirmedTimeout; r.nextRetry=GetTime()+5; if C.Remember then C.Remember(r) end; C.Changed(); return true
end
function C.ThankYou(r)
    if r.thanked then return end
    r.thanked=true
    C.Notice("Thank you for choosing The Warlock Union Fast Travel Services\n"..(r.price==0 and ("Your summon is "..P.Fare(r.price,C.Tips(r.subject))..".") or ("Please pay your warlock "..P.Fare(r.price,C.Tips(r.subject))..".")).." Tell your friends about the addon!")
end
function C.ReceiveCatalog(actor,f,ctx)
    if C.scope~=ctx.key or C.polls[actor]~=f[1] then return end
    local mode=f[1]:match("^c2%-x%-[fk]%-") and f[2]:match("^fp([MS])%-")
    if mode and not A.ServiceIdentity.Remember(ctx,actor,mode) then return end
    return C.ApplyCatalog(actor,P.CatalogRows(f[3]),ctx)
end
-- False identifies a valid owner publishing an old TWUMS copy of a warlock
-- now running TWUS. Ignore that row without discarding the other warlocks.
local function catalogSubject(ctx,actor,subject)
    local owners=A.UnionRoster.scopes[ctx.key]
    if not owners or not owners[actor] or owners[subject]~=owners[actor] or not ctx.list[actor] then return end
    if ctx.list[subject]==ctx.list[actor] then return true end
    if A.ServiceIdentity.Role(ctx,actor)=="M" and A.ServiceIdentity.Role(ctx,subject)=="S" then return false end
end
function C.ApplyCatalog(actor,rows,ctx)
    local db=C.Ledger(true,ctx)
    if not rows or not db then return end
    local summoners=A.UnionRoster.summoners and A.UnionRoster.summoners[ctx.key]
    -- Validate the whole packet before applying any row.
    local applicable={}
    for _,r in ipairs(rows) do
        local current=catalogSubject(ctx,actor,r.subject)
        if current==nil or (summoners and summoners[r.subject]==false) or r.offlineSince>time()+300
            or r.rev>(time()+300)*1000.0 or r.tipRev>(time()+300)*1000.0 then return end
        if current then applicable[#applicable+1]=r end
    end
    C.listings[actor]=C.listings[actor] or {}; db.tipSettings=db.tipSettings or {}
    for _,r in ipairs(applicable) do
        local saved=db.catalog[r.subject]
        if r.mode=="delist" then
            if not saved or saved.rev<=r.rev then
                db.removed[r.subject]=math.max(db.removed[r.subject] or 0,r.rev); db.catalog[r.subject]=nil
                for _,entries in pairs(C.listings) do local e=entries[r.subject]; if e and e.rev<=r.rev then entries[r.subject]=nil end end
                for _,stage in pairs(C.stages) do local e=stage.rows[r.subject]; if e and e.rev<=r.rev then stage.rows[r.subject]=nil end end
            end
        elseif not db.removed[r.subject] or db.removed[r.subject]<r.rev then
            local old=C.listings[actor][r.subject]
            if not old or old.rev<=r.rev then
                r.actor=actor; r.seenAt=time(); r.expires=GetTime()+100; C.listings[actor][r.subject]=r
                if not saved or saved.rev<=r.rev then local copy=P.Copy(r); copy.expires=0; db.catalog[r.subject]=copy end
                local tip={subject=r.subject,enabled=r.tips,rev=r.tipRev,writer=actor}
                if P.Newer(tip,db.tipSettings[r.subject]) then db.tipSettings[r.subject]=tip end
            end
        end
    end
    T.MarkOnline(actor); C.providers[actor]=GetTime()+100; C.lastSnapshot=GetTime()
    local n=0; for _ in pairs(C.listings[actor]) do n=n+1 end; C.lastSnapshotRows=n
    T.Count("acceptedSnapshots"); C.Changed(true); return true
end
function C.Receive(prefix,data,channel,raw)
    local kind,f=P.Decode(prefix,data,channel)
    -- Provider-directed discovery also reaches customer installs on provider alts.
    -- It must not trigger customer identity, request or UI work.
    if not P.ProviderMessage(kind) and kind~="BYE" then return end
    C.ExpireConfirmed()
    local ctx=T.Context(); if not ctx or not C.db then return end
    local actor=I.Sender(ctx,raw); if not actor then return end
    if A.UnionControl and A.UnionControl.Receive(kind,f,actor,ctx) then return end
    if A.UnionControl and A.UnionControl.Blocked(actor,ctx) then return end
    if kind=="BYE" then C.Unreachable(actor); return end
    if kind=="CAT" then C.ReceiveCatalog(actor,f,ctx); return end
    if not P.ProviderMessage(kind) then return end
    if kind=="BEGIN" or kind=="LIST" or kind=="END" then
        if C.scope~=ctx.key then return end
        if C.polls[actor]~=f[1] then return end
        if kind=="BEGIN" then
            if not T.Rate(actor,100) then return end
            T.MarkOnline(actor); C.stages[actor]={stamp=f[2],rows={},seen={},n=0,expires=GetTime()+20}; return
        end
        local stage=C.stages[actor]; if not stage or stage.stamp~=f[2] or stage.expires<=GetTime() then return end
        if kind=="LIST" then
            local offlineSince=tonumber(f[10])
            if (f[9]=="offline" and (offlineSince==0 or offlineSince>time()+300)) or (f[9]~="offline" and offlineSince~=0) then return end
            local current=catalogSubject(ctx,actor,f[3])
            if current==nil or stage.seen[f[3]] or stage.n>=64 then return end
            -- Count every valid unique wire row for END, even if a newer delist
            -- hides it. One stale row must not discard the other warlocks' refresh.
            stage.seen[f[3]]=true; stage.n=stage.n+1
            if not current then return end
            local db=C.Ledger(); if db and db.removed[f[3]] and db.removed[f[3]]>=tonumber(f[8]) then return end
            stage.rows[f[3]]={actor=actor,subject=f[3],map=tonumber(f[4]),x=tonumber(f[5]),y=tonumber(f[6]),price=tonumber(f[7]),rev=tonumber(f[8]),mode=f[9],offlineSince=offlineSince,seenAt=time(),expires=GetTime()+100}
        elseif stage.n==tonumber(f[3]) then
            C.listings[actor]=stage.rows; C.stages[actor]=nil; C.providers[actor]=GetTime()+100
            T.Count("acceptedSnapshots"); C.lastSnapshot=GetTime(); C.lastSnapshotRows=stage.n
            local db=C.Ledger(); if db then
                -- A controller can reconnect with an empty/partial local database.
                -- Omission is not a delist: retain last-known positions until their
                -- seven-day cutoff or an authenticated UNLIST tombstone.
                for subject,e in pairs(stage.rows) do local old=db.catalog[subject]; if not old or e.rev>=old.rev then local cached=P.Copy(e); cached.expires=0; db.catalog[subject]=cached end end
            end
            C.Changed(true) end
        return
    end
    local r=C.Active(); if not r or r.scope~=ctx.key or f[1]~=r.id then return end
    if kind=="SEEN" then
        if r.state~="requested" or r.deadline<=GetTime() or not r.candidates[actor] then return end
        r.seenActors=r.seenActors or {}; r.seenActors[actor]=true
        r.notified=r.notified or {}; r.notified[ctx.list[actor]]=true; C.Changed()
    elseif kind=="OFFER" then
        if A.UnionControl and A.UnionControl.Blocked(f[2],ctx) then return end
        local e=r.candidates[actor]
        if not e and r.state=="requested" then
            for candidate,choice in pairs(r.candidates) do
                if ctx.list[candidate]==ctx.list[actor] and choice.subject==f[2] and choice.price==tonumber(f[3]) then
                    e=P.Copy(choice); e.actor=actor; r.candidates[actor]=e; break
                end
            end
        end
        if not e or e.subject~=f[2] or ctx.list[e.subject]~=ctx.list[actor] or e.price~=tonumber(f[3]) then return end
        if r.winner then
            if ctx.list[actor]~=ctx.list[r.winner] then T.Send(actor,"provider",nil,"LOSE",r.id) end
            return
        end
        if r.state~="requested" or r.deadline<=GetTime() then return end
        r.winner,r.subject,r.price,r.token=actor,e.subject,tonumber(f[3]),f[4]
        r.location={map=e.map,x=e.x,y=e.y}
        r.state="quote"; r.deadline=GetTime()+75
        if A.UnionUI and A.UnionUI.ConfirmAlert then A.UnionUI.ConfirmAlert() end
        for other in pairs(r.candidates) do if ctx.list[other]~=ctx.list[actor] then T.Send(other,"provider",nil,"LOSE",r.id) end end
        C.Changed()
    elseif kind=="ACK" then
        if not C.Expected(ctx,r,actor) or f[2]~=r.token or r.state~="confirming" then return end
        r.state="confirmed"; r.confirmedAt=r.confirmedAt or time(); r.deadline=nil; C.ClearRequestLimits(r); if C.Remember then C.Remember(r) end
        C.Notice(r.subject.." has accepted your request. Please stand by for party invite. Make sure you're not in a party.")
        C.Changed()
    elseif kind=="EXPIRE" then
        if C.Expected(ctx,r,actor) then C.ExpireConfirmed() end
    elseif kind=="CANCEL" then
        if (r.winner and C.Expected(ctx,r,actor)) or (not r.winner and r.candidates[actor]) then
            if not r.winner then
                if r.state~="requested" or r.deadline<=GetTime() then return end
                r.declined=r.declined or {}; r.declined[actor]=true; r.candidates[actor]=nil
                if next(r.candidates) then return end
            end
            C.db.active=nil
            if r.winner then C.Notice("Your warlock canceled the summon request.")
            else
                local detail=C.RecordDecline(r.location)
                C.Notice("All warlocks declined this summon request."..(detail and ("\n"..detail) or ""))
            end
            C.Changed()
        end
    elseif kind=="DONE" and C.Expected(ctx,r,actor) and (r.state=="confirmed" or r.state=="summoned") then
        r.state="summoned"; r.arrivalAck=true; C.ThankYou(r); C.Changed()
    elseif kind=="PAID" and C.Expected(ctx,r,actor) and (r.state=="confirmed" or r.state=="summoned") then
        C.db.active=nil; C.Notice("Your warlock marked your summon as paid. Thank you!"); C.Changed()
    end
end
function C.ObserveArrival()
    if C.ExpireConfirmed() then return end
    local r=C.Active(); local ctx=T.Context()
    if not r or r.state~="confirmed" or not C.Expected(ctx,r,r.winner) then return end
    local pos=r.candidates[r.winner]; if not pos or not C_Map then return end
    local map=I.Call(C_Map.GetBestMapForUnit,"player")
    if map~=pos.map then return end
    local p=I.Call(C_Map.GetPlayerMapPosition,map,"player")
    if not p or type(p.GetXY)~="function" then return end
    local x,y=I.Call(p.GetXY,p)
    if type(x)~="number" or type(y)~="number" or (x-pos.x/10000)^2+(y-pos.y/10000)^2>0.000225 then return end
    -- Observe the selected summoner in the party, not just an arbitrary loading
    -- screen or cast. Provider can also explicitly confirm an observed arrival.
    local found=false
    for j=1,40 do
        local unit=I.Call(IsInRaid) and ("raid"..j) or (j<=4 and ("party"..j) or nil)
        if unit and I.UnitName(ctx,unit)==r.subject then found=true; break end
    end
    if not found then return end
    for actor in pairs(ctx.list) do if C.Expected(ctx,r,actor) then T.Send(actor,"provider",nil,"ARRIVE",r.id) end end
    r.state="summoned"; C.ThankYou(r); C.Changed()
end
function C.Tick()
    if C.uiDirty then C.Changed() end
    C.ObserveGroup()
    C.ExpireConfirmed()
    local clock=GetTime(); local ctx=T.Context()
    if not ctx then if next(C.listings) then C.listings={}; C.Changed() end; return end
    local browsing=C.Browsing()
    if browsing and not C.wasBrowsing then C.RefreshDemand(60) end
    C.wasBrowsing=browsing
    if (browsing or clock<(C.refreshUntil or 0)) and (not C.nextPoll or clock>=C.nextPoll) then
        C.Poll(); C.nextPoll=clock+25
    end
    local r=C.Active(); if not r then if C.Timeout() then C.Changed() end; return end
    if ctx.key~=r.scope then C.db.active=nil; C.Changed(); return end
    if r.state~="confirmed" and r.state~="summoned" and time()-r.started>1800 then C.Cancel("Your summon request expired."); return end
    if r.state=="confirmed" or r.state=="summoned" or r.groupJoined then r.deadline=nil end
    if r.deadline and clock>=r.deadline then
        if r.state=="requested" then
            C.TimeoutRecord(r.location,true)
            -- Retain only the local destination, never an expired offer or route.
            -- Retire the request once; stale replies cannot reopen it or auto-retry.
            C.Cancel(nil,true)
            C.timeout={location=P.Copy(r.location),scope=r.scope}; C.Changed()
        else C.Cancel(r.state=="quote" and "The price offer expired and was automatically declined." or "The summon confirmation timed out. Please request again.") end
        return
    end
    if r.state=="requested" and clock>=(r.nextNotify or 0) then C.NotifyCandidates(r) end
    if r.state=="requested" or r.state=="quote" or r.state=="confirmed" then C.Changed() end
    if r.state=="confirming" and clock>=(r.nextRetry or 0) then
        C.SendConfirmation(r,true); r.nextRetry=clock+5
        if not r.recoveryPoll then r.recoveryPoll=true; C.Poll() end
    end
    if r.state=="summoned" and not r.arrivalAck and clock>=(r.nextArrival or 0) then
        for actor in pairs(ctx.list) do if C.Expected(ctx,r,actor) then T.Send(actor,"provider",nil,"ARRIVE",r.id) end end
        r.nextArrival=clock+10
    end
end
