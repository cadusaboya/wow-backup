-- Final shared authorization boundary; load after all request/transfer extensions.
local _,A=...
local Q,I,P,T=A.ServiceIdentity,A.ForeverIdentity,A.UnionProtocol,A.UnionTransport
local publicPeer={PRODUCT=true,SYNC=true,BYE=true,POS=true,STATE=true,TELE=true,TIPS=true}
local transfer={PASS_ASK=true,PASS_READY=true,PASS_O=true,PASS_A=true,PASS_C=true,PASS_D=true,PASS_N=true}
local admin={BAN=true,NOTICE=true,UPDATE=true}
local private={AUTO_REQ=true,AUTO_GRANT=true,AUTO_DROP=true,ACTIVITY=true,INVOICE=true,PROMPT=true,
    SETTING=true,M_JOB=true,ANNOUNCE=true,CLICKERS=true,PEND=true,JOB=true,CLEAR=true,
    ARCHIVE=true,RESET_PEER=true,WELCOME=true,CAST=true,JOIN=true}
function Q.CurrentMultiDesk(c,name)
    local feed=A.ListingFeed
    local v=feed and feed.scope==c.key and feed.verified and feed.verified[name]
    if v and v.expires>GetTime() then return v.mode=="M" and feed.CurrentPeer(c,name) end
    return A.GiveToGet and A.GiveToGet.CanExchange(c,name,"M") and Q.ServiceAllowed(c,name,"M")
end
function Q.BookableSubject(c,name,status)
    if name==c.me then return true end
    local feed=A.ListingFeed
    local v=feed.scope==c.key and feed.verified and feed.verified[name]
    if v and v.expires>GetTime() then return feed.CurrentPeer(c,name) end
    local g=A.GiveToGet
    local declared=g and g.Declaration(c,name)
    if declared then return g.CanExchange(c,name) and Q.ServiceAllowed(c,name,declared.mode) end
    if status=="available" and not A.ProviderDirectory.CharacterOnline(name) then return true end
    feed.DiscoverPeer(c,name)
    return false
end
-- Active siblings can relay these records about a character that has since been silenced.
local subjectField={POS=1,STATE=1,TELE=1,TIPS=1,CLICKERS=1,ACTIVITY=1,ANNOUNCE=1,SETTING=2,
    REQ=2,RESTORE=2,AUTO_REQ=2,AUTO_GRANT=2,AUTO_DROP=2,JOB=3,M_JOB=3,PEND=3,ARCHIVE=3,CAST=3,JOIN=3,LIST=3}
local function skipSubject(kind,f)
    local index=subjectField[kind]
    return index and f and A.UnionProvider.SkipSilenced(f[index])
end
function Q.PeerAllowed(c,source,target,kind,f)
    if P.SilenceMessage(kind) then
        local s=A.UnionProvider
        return s and s.MutePeer(c,source) and s.MutePeer(c,target) and
            (kind=="MUTE_POLL" or f and s.MutePeer(c,f[1]) and s.MutePeer(c,f[4])) or false
    end
    local from,to=Q.Role(c,source),Q.Role(c,target)
    if not from or not to then return false end
    if kind=="TRADE_COUNT" then return to=="M" and Q.Authority(c,target) and f and f[1]==source end
    if admin[kind] or kind=="DESK_UPDATE" then return from=="M" and Q.Authority(c,source) end
    if kind=="PRODUCT" then return f and Q.ModeAllowed(c,source,f[1]) end
    if kind=="RR" then
        local peer=source==c.me and target or source
        return from=="S" and to=="S" and A.GiveToGet and A.GiveToGet.CanExchange(c,peer,"S")
    end
    if kind=="CUSTOMER_DONE" then
        return to=="M" and (from=="M" or (f and f[3]==source))
    end
    if kind=="CUSTOMER_QUERY" then return from=="M" and to=="M" end
    if private[kind] then
        if from~="M" or to~="M" or not c.list[source] or c.list[source]~=c.list[target] then return false end
        return not P.RequestSync(kind) or Q.CurrentVersion(c,"M",A.version) and Q.CurrentMultiDesk(c,source==c.me and target or source)
    end
    if transfer[kind] then
        local peer=source==c.me and target or source
        return A.ProviderTransfer.TransferVersionAllowed(c,peer,kind,f)
    end
    return publicPeer[kind]==true
end
local retired={POLL=true,BYE=true,CAT=true,BEGIN=true,LIST=true,END=true,UNLIST=true,TIPS=true,PRODUCT=true,BAN=true,NOTICE=true,UPDATE=true}
function Q.ServiceAllowed(c,name,mode)
    return Q.ModeAllowed(c,name,mode) and not A.UnionControl.Blocked(name,c)
end
function Q.BookingMinimum(c,mode)
    local minimum=mode=="S" and "3.0.0" or "5.0.0"
    local rule=A.UnionControl.MinimumRule(c,mode=="S" and "TWUS" or "TWUMS")
    if rule and rule.mode=="critical" and A.UnionControl.VersionLess(minimum,rule.version) then minimum=rule.version end
    return minimum
end
function Q.CurrentVersion(c,mode,version)
    return (mode=="S" or mode=="M") and P.ServiceVersion(version)
        and not A.UnionControl.VersionLess(version,Q.BookingMinimum(c,mode))
end
function Q.Compatible(c,name,mode,version)
    return Q.ServiceAllowed(c,name,mode) and Q.CurrentVersion(c,mode,version)
end
local book={BUY=true,PAGE=true,FETCH=true,ORIGIN=true}
local function bookingMessage(kind,f)
    return kind=="REQ" or kind=="FIRST" or kind=="YES" or kind=="OFFER" or kind=="ACK"
        or (kind=="RESTORE" or kind=="TICKET") and f and f[8]=="offered"
end
local function serviceMessageAllowed(c,name,mode,version,kind,f)
    if book[kind] or bookingMessage(kind,f) then return Q.Compatible(c,name,mode,version) end
    return Q.ServiceAllowed(c,name,mode)
end
function Q.Outgoing(c,name,role,kind,f)
    if not c then return false end
    if P.RelayKind(kind) then
        if kind=="CHANNEL_REPORT" or kind=="CHANNEL_ACK" then
            return role=="provider" and A.ChannelAudit and A.ChannelAudit.CanSend(c,name,kind) or false
        end
        if A.UnionProvider then
            local mode=Q.Solo() and "S" or "M"
            if not Q.LocalRelay(c) or not A.ListingFeed.Primary(c) or A.UnionControl.Blocked(c.me,c)
                or not Q.CurrentVersion(c,mode,A.version) then return false end
            if (kind=="PAGE" or kind=="NO_BOOK" and f[2]~="0") and not A.ListingFeed.BookRecipient(c,name) then return false end
            if role=="customer" then return P.ProviderMessage(kind) end
            if (kind=="FETCH" or kind=="ORIGIN") and not A.ListingFeed.CurrentPeer(c,name) then return false end
            return role=="provider" and P.PeerMessage(kind) and Q.RelayName(c,name) and not A.UnionControl.Blocked(name,c)
        end
        if role~="provider" or not P.CustomerMessage(kind) or A.UnionControl.Blocked(name,c) then return false end
        if kind=="BUY" then return A.ListingFeed.CanBuy(c,name) end
        return Q.RelayName(c,name)~=nil
    end
    if A.UnionProvider and (role=="customer" or P.DirectoryKind(kind)) then
        if retired[kind] or not Q.LocalAllowed(c) or not serviceMessageAllowed(c,c.me,Q.Solo() and "S" or "M",A.version,kind,f) then return false end
        if A.ListingFeed and not A.ListingFeed.Primary(c) then return false end
        if P.DirectoryKind(kind) then
            local feed=A.ListingFeed
            if (kind=="FETCH" or kind=="ORIGIN") and not feed.CurrentPeer(c,name) then return false end
            if kind=="PAGE" and not feed.BookRecipient(c,name) then return false end
            return role=="customer" and P.ProviderMessage(kind) or role=="provider" and P.PeerMessage(kind) and Q.Role(c,name)~=nil
        end
    elseif A.Customer and (retired[kind] or (kind=="BUY" or bookingMessage(kind,f)) and not A.ListingFeed.Verified(c,name)) then return false end
    if A.UnionProvider then
        if (kind=="OFFER" or kind=="AUTO_REQ" or kind=="AUTO_GRANT" or kind=="PROMPT" or kind=="TICKET" and f and f[8]=="offered")
            and A.UnionControl.DeskBlocked(c) then return false end
        if not P.SilenceMessage(kind) and (A.UnionProvider.SkipSilenced(name) or skipSubject(kind,f)) then return false end
        if not Q.LocalAllowed(c) then return false end
        if role=="provider" then
            if kind=="CUSTOMER_QUERY" then return false end
            if kind=="CUSTOMER_DONE" and not (A.CustomerHistory and A.CustomerHistory.CanSend(c,f)) then return false end
            if kind=="PASS_O" then
                local db=A.UnionProvider.db
                local offer=db and db.transfersOut and db.transfersOut[f[1]]
                if not offer or not offer.acceptedByTarget or offer.target~=name or offer.customer~=f[3] or offer.state~="offered" or offer.untilAt<=time() then return false end
                local job=db.jobs[offer.oldKey]
                if not job or job.phase~="confirmed" or db.cleared[offer.oldKey] then return false end
            end
            return Q.PeerAllowed(c,c.me,name,kind,f)
        end
        if role~="customer" or not P.ProviderMessage(kind) then return false end
        if kind=="PRODUCT" then return f and Q.ModeAllowed(c,c.me,f[1]) end
        if admin[kind] then return not Q.Solo() and Q.Authority(c,c.me) end
        return true
    end
    return A.Customer~=nil and role=="provider" and Q.Role(c,name)~=nil and P.CustomerMessage(kind)
end
function Q.Incoming(c,raw,kind,f)
    if not c or not kind then return false end
    if A.UnionProvider then
        if not Q.LocalAllowed(c) then return false end
        if (kind=="REQ" or kind=="YES" or kind=="RESTORE" and f and f[8]=="offered") and A.UnionControl.DeskBlocked(c) then
            local customer=kind=="YES" and I.Customer(c,raw)
            local jobs=A.UnionProvider.db and A.UnionProvider.db.jobs
            if not (customer and jobs and jobs[customer.."#"..f[1]]) then return false end
        end
        if P.SilenceMessage(kind) then
            return Q.PeerAllowed(c,I.Customer(c,raw),c.me,kind,f)
        end
        if A.UnionProvider.SkipSilenced(raw) or skipSubject(kind,f) then return false end
        if kind=="NOTICE" or kind=="UPDATE" then return false end
        if P.PeerMessage(kind) or publicPeer[kind] or private[kind] then
            local peer=I.Sender(c,raw)
            return peer~=nil and Q.PeerAllowed(c,peer,c.me,kind,f)
        end
        return P.CustomerMessage(kind) and I.Customer(c,raw)~=nil
    end
    if not A.Customer or not P.ProviderMessage(kind) then return false end
    local peer=I.Sender(c,raw)
    if not peer then return false end
    if admin[kind] then return Q.Role(c,peer)=="M" and Q.Authority(c,peer) end
    if kind=="PRODUCT" then return f and Q.ModeAllowed(c,peer,f[1]) end
    return true
end
local send=T.Send
-- Silence pauses the provider desk. A separate TWUFTS client may still read
-- public listings from an awake relay on a rostered non-warlock.
function Q.MutedCustomerMap(mode,raw)
    local provider=A.UnionProvider
    if mode~="C" or provider.Silenced() then return false end
    local ctx=T.Context()
    local name=ctx and I.Customer(ctx,raw)
    return name and Q.RosteredNonWarlock(ctx.key,name) and not A.UnionControl.Blocked(name,ctx)
end
local function skipDestination(name,role,kind)
    local provider=A.UnionProvider
    if not provider or P.SilenceMessage(kind) then return false end
    if role=="customer" and (kind=="READY" or kind=="PAGE" or kind=="NO_BOOK") and Q.RosteredNonWarlock(provider.scope,name) then
        return provider.SkipSilenced()
    end
    return provider.SkipSilenced(name)
end
function T.Send(name,role,guard,kind,...)
    if skipDestination(name,role,kind) then return false end
    if not Q.Outgoing(T.Context(),name,role,kind,{...}) then return false end
    return send(name,role,guard,kind,...)
end
local invalid=T.InvalidQueued
function T.InvalidQueued(q,c,clock)
    if skipDestination(q.name,q.role,q.kind) then return "silenced character" end
    local kind,f=P.Decode(P.prefix,q.body,"WHISPER")
    if not Q.Outgoing(c,q.name,q.role,kind,f) then return "addon permission denied" end
    return invalid(q,c,clock)
end
local engine=A.UnionProvider or A.Customer
if A.UnionProvider then
    local sync,tick=engine.SyncTo,engine.Tick
    function engine.SyncTo(peer)
        if not engine.SkipSilenced(peer) then return sync(peer) end
    end
    function engine.Tick()
        if not engine.SkipSilenced() then return tick() end
    end
end
local receive=engine.Receive
function engine.Receive(prefix,data,channel,raw)
    if A.UnionProvider and (engine.Silenced() or engine.Silenced(raw)) then
        local header,mode=P.Header(prefix,data,channel)
        -- An older active peer may not have seen its mute yet. Reply only with mute state.
        if header=="SYNC" and P.Decode(prefix,data,channel) then
            T.Count("silenceSkips")
            local c=T.Context(); local peer=c and I.Customer(c,raw)
            if peer and engine.MutePeer(c,peer) and Q.LocalAllowed(c) then engine.ReceiveSilence(c,peer,"MUTE_POLL") end
            return
        elseif not P.SilenceMessage(header) and not Q.MutedCustomerMap(mode,raw) then
            T.Count("silenceSkips"); return
        end
    end
    local kind,f,mode,version,scope=P.Decode(prefix,data,channel); if not kind then return end
    local c=T.Context(); if not c then return end
    if A.DiscoveryDiagnostics and (kind=="READY" or kind=="NO_BOOK" or kind=="PAGE") then
        A.DiscoveryDiagnostics.Inbound(c,raw,kind,mode,scope)
    end
    if mode and not P.ScopeMatches(c,scope) then return end
    if P.RequestSync(kind) then
        local peer=I.Sender(c,raw)
        if not A.UnionProvider or Q.Solo() or mode~="M" or not peer or c.list[peer]~=c.group
            or not Q.LocalAllowed(c) or not Q.ServiceAllowed(c,peer,mode) then return end
        A.ListingFeed.ObserveWorker(c,peer,mode,version)
        if not Q.CurrentVersion(c,mode,version) or not Q.CurrentVersion(c,"M",A.version) then return end
    elseif A.Customer or P.DirectoryKind(kind) or mode=="C" or P.CustomerMessage(kind) and not P.PeerMessage(kind) then
        if not mode or retired[kind] then return end
        local peer=I.Sender(c,raw)
        if P.RelayKind(kind) then
            if A.UnionProvider and (not Q.LocalRelay(c) or not A.ListingFeed.Primary(c) or A.UnionControl.Blocked(c.me,c)
                or not Q.CurrentVersion(c,Q.Solo() and "S" or "M",A.version)) then return end
            if mode=="C" then
                peer=I.Customer(c,raw)
                if not A.UnionProvider or not peer or not P.CustomerMessage(kind) then return end
            else
                peer=I.Readable(raw) and c.bySender[raw]
                if not peer or not Q.RelayAllowed(c,peer,mode) or A.UnionControl.Blocked(peer,c)
                    then return end
                if A.UnionProvider then
                    if not P.PeerMessage(kind) then return end
                    if kind=="HELLO_GET" or kind=="FETCH" or kind=="ORIGIN" then A.ListingFeed.ObserveWorker(c,peer,mode,version) end
                    if kind~="HELLO" and not Q.CurrentVersion(c,mode,version) then return end
                elseif not P.ProviderMessage(kind) then return end
            end
            if kind=="CHANNEL_REPORT" or kind=="CHANNEL_ACK" then
                if A.ChannelAudit then A.ChannelAudit.Receive(c,peer,kind,f,mode) end
                return
            end
            return A.ListingFeed.Receive(c,peer,kind,f,mode,version)
        end
        if A.UnionProvider then
            if not Q.LocalAllowed(c) or not A.ListingFeed.Primary(c) or not serviceMessageAllowed(c,c.me,Q.Solo() and "S" or "M",A.version,kind,f) then return end
            if mode=="C" then
                peer=I.Customer(c,raw)
                if not peer or not P.CustomerMessage(kind) then return end
                if (kind=="REQ" or kind=="YES" or kind=="RESTORE" and f[8]=="offered") and A.SignedAlerts.CustomerBlocked(c,version) then
                    A.SignedAlerts.BookingRule(c,peer); return
                end
            else
                if not P.PeerMessage(kind) or not peer or not Q.ServiceAllowed(c,peer,mode) then return end
                if kind=="HELLO_GET" or kind=="FETCH" or kind=="ORIGIN" then
                    A.ListingFeed.ObserveWorker(c,peer,mode,version)
                end
                if not serviceMessageAllowed(c,peer,mode,version,kind,f) then return end
            end
        else
            if not P.ProviderMessage(kind) or not peer or not Q.ServiceAllowed(c,peer,mode) then return end
            if not P.DirectoryKind(kind) then A.ListingFeed.Remember(c,peer,mode,version) end
            if bookingMessage(kind,f) and not Q.Compatible(c,peer,mode,version) then return end
        end
        if P.DirectoryKind(kind) then return A.ListingFeed.Receive(c,peer,kind,f,mode,version) end
    elseif mode then return end
    if not Q.Incoming(c,raw,kind,f) then return end
    if A.UnionProvider and P.SilenceMessage(kind) then
        return engine.ReceiveSilence(c,I.Customer(c,raw),kind,f)
    end
    return receive(prefix,data,channel,raw)
end
