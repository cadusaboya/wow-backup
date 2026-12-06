-- Shared native membership, separate from the private listing and booking protocol.
local _,A=...
local D={notices={},rosterRetryAt={},rosterWait={}}; A.RelayChannel=D
local I,Q,slots=A.ForeverIdentity,A.ServiceIdentity,A.ChannelSlots
local diagnostic=A.DiscoveryDiagnostics
local metrics=A.ChannelDiagnostics
local directories,channelNames={},{}
function D.Names(c)
    local names=directories[c.key]
    if not names then
        local region,ruleset,faction=c.key:match("^([^/]+)/([^/]+)/([^/]+)$")
        local primary="TWUFTS"..faction..ruleset:gsub("%-","")..region
        names={primary,primary.."Two"}
        directories[c.key]=names
        for _,name in ipairs(names) do channelNames[name:lower()]=name end
        local oldSuffix=c.key:gsub("[^%w]","")
        slots.Retire("TWUFTS"..oldSuffix)
        slots.Retire("TWUG2G"..oldSuffix)
    end
    return names[1],names[2]
end
for key in pairs(A.UnionRoster.scopes) do D.Names({key=key}) end
local capacity=1000 -- Planning capacity. GetChannelDisplayInfo returns occupancy only.
local session=TWUChannelSlotSession
session.directory=session.directory or {residents={},leaves={},full={},departing={}}
local shared=session.directory
shared.providers=shared.providers or {}
if A.UnionProvider then shared.providers[A]=true end
local readers,books,mages={},{},{}
local function id(name) return I.Call(GetChannelName,name) end
local bookingDelay=A.UnionProvider and 5 or 10
local loginScheduled=false
function D.Login()
    if metrics then metrics.Login() end
    shared.loginAt=shared.loginAt or GetTime()
    if A.UnionProvider and not loginScheduled and C_Timer and C_Timer.After then
        loginScheduled=true
        C_Timer.After(math.max(0,shared.loginAt+bookingDelay-GetTime()),function()
            if slots.inWorld and A.UnionProvider.db and not A.UnionProvider.SkipSilenced() then
                local c=A.UnionTransport.Context()
                if c then D.ProviderTick(c) end
            end
        end)
    end
end
if I.Call(IsLoggedIn) then D.Login() end
function D.Initializing(delay)
    if not shared.loginAt then return true end
    local elapsed=GetTime()-shared.loginAt
    if delay then return elapsed<delay end
    if elapsed>=bookingDelay then return false end
    if elapsed>=2 and slots.inWorld and A.Customer and A.Customer.Browsing() then return false end
    return true
end
function D.IsChannel(name)
    if not I.Readable(name) or type(name)~="string" then return false end
    return channelNames[name:lower()]
end
local function switch(name,want)
    if D.Initializing() or not slots.inWorld then return end
    local slot=D.JoinedSlot(name)
    if want then
        if (shared.departing[name] or 0)>GetTime() then return end
        shared.leaves[name]=nil
        if GetTime()>=(D.rosterRetryAt[name] or 0) then slots.EnsureJoined(name,slot,4,true) end
        slot=D.JoinedSlot(name)
        if slot and slot>0 then slots.Ready(name) end
    elseif not shared.residents[name] and shared.visit~=name then
        if slot==0 then shared.leaves[name]=nil
        elseif slot and slot>0 and slots.ClaimChange("directory leave:"..name,3) then
            slots.Leave(name)
            shared.departing[name]=GetTime()+2
            shared.leaves[name]=true
        end
    end
    return slot
end
function D.Cleanup()
    for name in pairs(shared.leaves) do switch(name,false) end
end
local function display(name,joinedSlot,requireActive)
    for i=1,I.Call(GetNumDisplayChannels) or 0 do
        local ok,label,header,_,slot,count,active=pcall(GetChannelDisplayInfo,i)
        if ok and I.Readable(header) and not header and D.IsChannel(label)==name
            and (not joinedSlot or I.Readable(slot) and slot==joinedSlot and I.Readable(active) and active~=false) then
            local activeSlot
            if I.Readable(active) and (active==true or active==1) and I.Readable(slot) and type(slot)=="number" and slot>0 then activeSlot=slot end
            if not requireActive or activeSlot then
                return i,I.Readable(count) and type(count)=="number" and count or nil,activeSlot
            end
        end
    end
end
-- A display row can outlive membership, and slash numbers can be reassigned.
-- Never request a roster or moderate from a stale row for another channel.
function D.JoinedSlot(name)
    local slot,label=id(name)
    if type(slot)=="number" and slot>0 then
        if label and D.IsChannel(label)~=name then return end
        return slot
    end
    local _,_,shown=display(name,nil,true)
    if shown then
        local reverse,actual=id(shown)
        if reverse~=shown or not actual or actual=="" or D.IsChannel(actual)==name then return shown end
        return
    end
    if slot==0 then return 0 end
end
function D.CurrentRoster(c,name,b)
    local slot=D.JoinedSlot(name)
    if not b or not slot or slot<=0 or b.slot~=slot or display(name,slot,true)~=b.index then return end
    local who,owner,mod=D.ReadMember(b.index,b.self)
    if I.Customer(c,who)==c.me then return owner or mod,owner end
end
shared.nextRosterSelect=shared.nextRosterSelect or {}
shared.rosterSelectDelay=shared.rosterSelectDelay or {}
local function selectRoster(index,name)
    if I.Call(InCombatLockdown) then return false,"Wait until combat ends." end
    if I.Call(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) then return false,"Chat is temporarily restricted by the game." end
    if ChannelFrame and I.Call(ChannelFrame.IsShown,ChannelFrame) then return false,"Close the game's Channels window, then retry." end
    if slots.CooldownRemaining()>0 then return false,"Game throttle cooldown: retry in "..math.ceil(slots.CooldownRemaining()).." seconds." end
    local retry=math.max(shared.nextRosterSelect[name] or 0,D.rosterRetryAt[name] or 0)-GetTime()
    if retry>0 then return false,"Roster refresh is on cooldown; retry in "..math.ceil(retry).." seconds." end
    local delay=shared.rosterSelectDelay[name] or 15
    shared.nextRosterSelect[name]=GetTime()+delay
    shared.rosterSelectDelay[name]=math.min(60,delay*2)
    local ok,why=slots.SelectRoster(index,name)
    if metrics then metrics.Refresh(name,ok,why) end
    return ok,why
end
local function nativeClass(guid)
    if not guid or type(GetPlayerInfoByGUID)~="function" then return end
    local ok,_,class,_,_,_,_,_,level=pcall(GetPlayerInfoByGUID,guid)
    if ok and I.Readable(class) and I.Readable(level) then return class,level end
end
function D.Mage(c,name) return mages[c.key] and mages[c.key][name]==true end
local function rankMember(c,who,guid)
    if not who or not c.rosterList[who] then return end
    local class,level=nativeClass(guid)
    if who==c.me then class=select(2,I.Call(UnitClass,"player")); level=I.Call(UnitLevel,"player") end
    if class=="MAGE" and type(level)=="number" then
        mages[c.key]=mages[c.key] or {}; mages[c.key][who]=level>=40
    end
    if Q.RelayName(c,who) and not A.UnionControl.Blocked(who,c) then
        return (A.UnionRoster.summoners[c.key][who] or class=="MAGE") and 2 or 1
    end
end
local function flag(value)
    if not I.Readable(value) then return end
    if value==true or value==1 then return true end
    if value==false or value==0 then return false end
end
function D.ReadMember(index,k)
    local reader=C_ChatInfo and C_ChatInfo.GetChannelRosterInfo or GetChannelRosterInfo
    if type(reader)~="function" then return nil,nil,nil,nil,"native roster API is missing" end
    local ok,raw,owner,mod,guid=pcall(reader,index,k)
    if not I.Readable(raw) then return nil,nil,nil,nil,"native member name is restricted" end
    if not ok then return nil,nil,nil,nil,"native API error: "..tostring(raw):sub(1,160):gsub("[|%c]"," ") end
    if type(raw)~="string" or raw=="" then return nil,nil,nil,nil,"native API returned no member name" end
    return raw,flag(owner),flag(mod),I.Readable(guid) and guid
end
local function readRoster(c,name,joinedSlot,provider)
    local index,count=display(name,joinedSlot,provider)
    if metrics then metrics.Scan(c,name,index,count) end
    local function waiting(reason)
        D.rosterWait[name]=reason
        if metrics then metrics.RosterError(name,reason) end
    end
    if not index then waiting("No active display row matches this channel's membership."); return end
    if diagnostic then diagnostic.Display(count) end
    local read=readers[name]
    if not read or read.index~=index or read.slot~=joinedSlot or (provider or not joinedSlot) and read.count~=count then
        read={index=index,count=count,slot=joinedSlot,next=1,rows={},members={},outsiders={}}; readers[name]=read
    elseif read.count~=count then
        -- A changing count cannot invalidate a name from this channel or
        -- rewind the customer's cursor. Only a negative result needs a full pass.
        read.count=count; read.incomplete=true
    end
    if not count or count<1 or not (C_ChatInfo and C_ChatInfo.GetChannelRosterInfo or GetChannelRosterInfo) then
        waiting("Native member count or roster reader is unavailable.")
        selectRoster(index,name); return
    end
    -- Providers need a complete roster for moderation. Customers can use a
    -- matching name from the first available page of their booking channel.
    local limit=joinedSlot and not provider and 128 or capacity
    for k=read.next,math.min(count,read.next+limit-1) do
        local raw,owner,mod,guid,readError=D.ReadMember(index,k)
        if not raw then
            if not joinedSlot or provider then
                waiting("Native member "..k.." of "..count.." is unavailable."..(readError and " "..readError or ""))
                selectRoster(index,name); return
            end
            read.incomplete=true
        end
        local who=raw and I.Customer(c,raw)
        if raw and metrics then metrics.RosterData(c,name,"native display",k) end
        if diagnostic and raw then diagnostic.Member(raw,who) end
        if who then
            if who==c.me then read.self=k end
            if owner then read.owner=who end
            if owner or mod then read.members[who]=true end
            read.rows[who]=rankMember(c,who,guid)
            if A.ChannelAudit and not c.rosterList[who] then read.outsiders[who]=k end
        end
        read.next=k+1
    end
    if read.next<=count then return nil,joinedSlot and read.rows end
    if read.incomplete or not read.self then
        waiting(read.incomplete and "Native member data is incomplete." or "Your character is missing from the native member list.")
        readers[name]=nil
        selectRoster(index,name)
        return nil,joinedSlot and read.rows
    end
    readers[name]=nil; books[name]=read; read.scope=c.key; D.rosterWait[name]=nil
    shared.rosterSelectDelay[name]=nil; shared.nextRosterSelect[name]=nil
    if metrics then metrics.RosterComplete(c,name,count) end
    if diagnostic then diagnostic.CompleteRoster() end
    return read
end
function D.RequestRoster(c,backup)
    if not c then return false,"Channel scope is unavailable." end
    if not slots.inWorld or D.Initializing() then return false,"Waiting for login chat channels." end
    local primary,overflow=D.Names(c)
    local name=backup and overflow or primary
    if backup and not D.OverflowNeeded(c) then return false,"The backup is inactive; it opens at 90% primary capacity." end
    local slot=D.JoinedSlot(name)
    if not slot or slot<=0 then return false,"Not joined to "..name.."." end
    local index=display(name,slot,true)
    if not index then return false,"No active display row matches "..name.." (/"..slot..")." end
    local ok,why=selectRoster(index,name)
    if not ok then return false,why end
    readers[name]=nil
    if books[name] then books[name].refresh=0 end
    return true,"Requested roster refresh for "..name.." (/"..slot.."); waiting for native member data."
end
function D.Members(c)
    local members={}
    for name,b in pairs(books) do
        if b.scope==c.key and shared.residents[name] then
            for who in pairs(b.rows) do members[who]=true end
        end
    end
    return members
end
local function overLimit(primary,count)
    return count and count*10>=capacity*9 or (shared.full[primary] or 0)>GetTime()
end
function D.OverflowNeeded(c)
    local primary=D.Names(c)
    local _,count=display(primary)
    return overLimit(primary,count),count
end
function D.Resident(c)
    return A.UnionProvider and A.UnionProvider.db and not A.UnionProvider.SkipSilenced()
        and A.ProviderGate.Allowed() and A.ListingFeed.Primary(c)
        and not A.UnionControl.Blocked(c.me,c) and Q.CurrentVersion(c,Q.Solo() and "S" or "M",A.version)
end
function D.ServiceMember(c,who)
    return c.rosterList[who] or A.GiveToGet and A.GiveToGet.CanExchange(c,who)
end
local function confirmed(c,name)
    return A.ListingFeed and A.ListingFeed.CurrentPeer(c,name)
end
local function moderator(c,b)
    if b.owner==c.me then return c.me end
    if b.owner and confirmed(c,b.owner) then return b.owner end
    local best
    for who in pairs(b.members) do
        if (who==c.me or confirmed(c,who)) and (not best or who<best) then best=who end
    end
    return best
end
local announces,pending={},{}
local function manage(c,name,b)
    local elected=moderator(c,b)
    if A.ChannelAudit and name==D.Names(c) then
        local role=b.owner==c.me and "owner" or b.members[c.me] and "moderator" or "no confirmed privileges"
        A.ChannelAudit.status=("%s (%d)   Owner: %s   You: %s   Selected moderator: %s"):format(name,b.count,b.owner or "unknown",role,elected or "none confirmed")
    end
    if not Q.LocalRelay(c) or not b.members[c.me] or elected~=c.me or not D.CurrentRoster(c,name,b) then
        if A.ChannelAudit then A.ChannelAudit.Forget(name) end
        return
    end
    if GetTime()<(D.rosterRetryAt[name] or 0) or slots.CooldownRemaining()>0 then return end
    if A.ChannelAudit then A.ChannelAudit.Scan(c,name,b) end
    if announces[name]==nil then
        slots.Trace("Toggling channel announcements for "..name.." (ChannelToggleAnnouncements).")
        announces[name]="pending"; I.Call(ChannelToggleAnnouncements,name)
    end
    if b.owner==c.me then
        for who in pairs(b.rows) do
            if who~=c.me and not b.members[who] and confirmed(c,who) then
                slots.Trace("Granting moderator to "..who.." in "..name.." (ChannelModerator).")
                I.Call(ChannelModerator,name,who); break
            end
        end
    end
end
function D.Handoff(c,name)
    if slots.CooldownRemaining()>0 then return end
    local b=books[name]
    local _,owner=D.CurrentRoster(c,name,b)
    if b and b.owner==c.me and owner then
        for who in pairs(b.rows) do
            if who~=c.me and b.members[who] and confirmed(c,who) then
                slots.Trace("Transferring ownership of "..name.." to "..who.." (SetChannelOwner).")
                I.Call(SetChannelOwner,name,who); return
            end
        end
    end
end
function D.Logout()
    local c=A.UnionTransport.Context()
    if not c then return end
    for name,resident in pairs(shared.residents) do
        if resident==A then D.Handoff(c,name) end
    end
end
local providerNext=0
function D.ProviderTick(c)
    if metrics then metrics.Context(c) end
    if not slots.inWorld or D.Initializing() or GetTime()<providerNext then return end
    providerNext=GetTime()+1
    local resident=D.Resident(c)
    local primary,overflow=D.Names(c)
    slots.CheckRetiredListings()
    if A.ChannelAudit and (not resident or not books[primary]) then
        A.ChannelAudit.status=primary..(resident and ": waiting for the channel roster." or ": this character is not a resident service peer.")
    end
    for name,desk in pairs(shared.residents) do
        if desk==A and name~=primary and name~=overflow then
            shared.residents[name]=nil; shared.leaves[name]=true; books[name]=nil; readers[name]=nil
            if A.ChannelAudit then A.ChannelAudit.Forget(name) end
        end
    end
    local _,count=display(primary)
    for i,name in ipairs({primary,overflow}) do
        if resident and (i==1 or overLimit(primary,count)) then
            shared.residents[name]=A
            local slot=switch(name,true)
            local prev=books[name]
            if not slot or slot<=0 or prev and prev.slot~=slot then
                books[name]=nil; readers[name]=nil; prev=nil
                if A.ChannelAudit then
                    A.ChannelAudit.Forget(name)
                    if i==1 then A.ChannelAudit.status=primary..": waiting for the channel roster." end
                end
            end
            if slot and slot>0 and (not prev or GetTime()>=(prev.refresh or 0)) then
                local b=readRoster(c,name,slot,true)
                if b then
                    b.refresh=GetTime()+12
                    -- The first publication tick can precede the native channel join.
                    if not prev then A.ListingFeed.nextHello=0 end
                    manage(c,name,b)
                elseif A.ChannelAudit and i==1 and (not prev or GetTime()>prev.refresh+15) then
                    A.ChannelAudit.status=primary..(prev and ": waiting for a fresh channel roster." or ": waiting for the channel roster.")
                        ..(D.rosterWait[name] and " "..D.rosterWait[name] or "")
                end
            end
        elseif shared.residents[name]==A or not shared.residents[name] then
            D.Handoff(c,name)
            if A.ChannelAudit then A.ChannelAudit.Forget(name) end
            shared.residents[name]=nil; shared.leaves[name]=true; books[name]=nil; readers[name]=nil
        end
    end
    D.Cleanup()
    if resident and Q.LocalRelay(c) and A.ChannelAudit then A.ChannelAudit.Flush(c) end
end
local function strikes(c,name)
    local root=A.UnionProvider.root
    root.channelKicks=root.channelKicks or {}
    local key=c.key.."/"..c.me.."/"..name
    root.channelKicks[key]=root.channelKicks[key] or {}
    return root.channelKicks[key]
end
local visit,expiredVisit,idleRetryAt
local rosterRetry=15
local rosterTimeout=75
local rosterUnavailable="Could not find warlocks. Retrying."
local queueTimeout,joinRetry,joinTimeout,maxJoins=60,10,20,2
local listRequest
local function listedName(slot,label,disabled)
    if I.Readable(slot) and type(slot)=="number" and slot>0 and I.Readable(label) and type(label)=="string" and label~="" and I.Readable(disabled) then
        return (not disabled or disabled==0) and D.IsChannel(label) or false,true
    end
end
local function listedSlot(name,...)
    local count=select("#",...)
    local complete=count%3==0
    for n=1,count,3 do
        local member,readable=listedName(select(n,...))
        if member==name then return (select(n,...)),name end
        if not readable then complete=false end
    end
    if complete then return 0 end
end
local function lookupListedSlot(name) return listedSlot(name,GetChannelList()) end
local function customerSlot(name,hint)
    local slot,label=id(name)
    if type(slot)=="number" and slot>0 and (not label or D.IsChannel(label)==name) then return slot,label end
    if type(hint)=="number" and hint>0 then
        local reverse,actual=id(hint)
        if reverse==hint and D.IsChannel(actual)==name then return reverse,actual end
    end
    if type(GetChannelList)=="function" then
        local listed,label=I.Call(lookupListedSlot,name)
        if listed and listed>0 then return listed,label end
        if listed==0 then slot=0 end
    end
    -- An acknowledged or attempted join may surface in the channel UI alone.
    -- Inspect only the active booking-channel row with an assigned local slot.
    if visit and visit.name==name and (visit.attempts>0 or visit.lastMembership or slot==nil) then
        local _,_,shown=display(name,nil,true)
        if shown then
            if diagnostic then diagnostic.Display() end
            local reverse,actual=id(shown)
            if reverse~=shown or not actual or actual=="" or D.IsChannel(actual)==name then return shown,name end
        end
    end
    if slot==0 then return 0 end
end
-- WoW can acknowledge a named join while both slot lookups still return zero.
-- Give the named roster command one join window to receive its server reply.
local function awaitingNamedRoster(clock)
    return visit.lastMembership and clock<visit.lastMembership+joinRetry
end
local function discardRosterRequests()
    visit.list=nil; listRequest=nil; visit.lookupDenied=nil
    visit.owner=nil; visit.ownerRequest=nil; visit.nextOwner=nil
    visit.replyRelays=nil; visit.replyRelaysUntil=nil
end
local function recoverMembership()
    local now=GetTime()
    visit.joinDeadline=visit.joinDeadline or now+(visit.list and queueTimeout or joinTimeout)
    visit.settleUntil=now+2
    visit.joined=nil; visit.slot=nil; visit.slotHint=nil; visit.lastMembership=nil
    visit.partialRows=nil; visit.nextRead=nil; visit.emptySince=nil; readers[visit.name]=nil
    -- A missing slot invalidates old rows. The named request can still
    -- receive a fresh reply until this visit ends or WoW confirms a leave.
    if visit.list then
        visit.list.rows={}; visit.list.self=nil; visit.list.lastReply=nil
    end
    D.lastScan=visit.name..": waiting to recover booking-channel membership."
end
function D.RosterWait()
    if not visit then return end
    if visit.joined then return math.floor(GetTime()-visit.joined) end
    if visit.list then return nil,"waiting for a named roster reply during membership recovery" end
    return nil,"waiting for booking-channel membership"
end
-- Only consume the server's named channel-list response to our own lookup.
-- A slash number may be reassigned. Require the channel name as well.
local function matchesRequest(listRequest,full,slot,base)
    if not listRequest or (listRequest.untilAt and GetTime()>listRequest.untilAt) or not I.Readable(full)
        or not I.Readable(slot) or not I.Readable(base) then return false end
    local label=type(full)=="string" and full:gsub("^%d+%.%s*","") or ""
    if label~="" and D.IsChannel(label)~=listRequest.name then return false end
    if base and base~="" and D.IsChannel(base)~=listRequest.name then return false end
    if label=="" and (not base or base=="") then
        if not slot or slot==0 or slot~=listRequest.slot then return false end
        local reverse,actual=id(slot)
        return reverse==slot and D.IsChannel(actual)==listRequest.name
    end
    if slot and slot~=0 then
        local numbered=type(full)=="string" and full:match("^(%d+)%.")
        if numbered and tonumber(numbered)~=slot then return false end
        local reverse,actual=id(slot)
        if reverse==slot and actual and actual~="" and D.IsChannel(actual)~=listRequest.name then return false end
        local current=customerSlot(listRequest.name,slot)
        if current and current>0 then return slot==current end
        if listRequest.slot and slot~=listRequest.slot then
            -- A delayed named reply can carry the channel's new number before
            -- local lookups catch up. Require the server's two numbers to agree.
            return numbered and D.IsChannel(label)==listRequest.name or false
        end
    end
    return true
end
function D.IsRequestedList(full,slot,base)
    return matchesRequest(listRequest,full,slot,base)
end
function D.IsRequestedOwner(code,full,slot,base)
    return I.Readable(code) and code=="CHANNEL_OWNER" and visit and not visit.failure
        and matchesRequest(visit.ownerRequest,full,slot,base)
end
function D.ChannelList(text,_,language,full,by,flags,zone,slot,base)
    if not visit or visit.failure or visit.list~=listRequest or not D.IsRequestedList(full,slot,base)
        or not I.Readable(text) or type(text)~="string" then return end
    if type(slot)=="number" and slot>0 then visit.slotHint=slot; listRequest.slot=slot end
    local entries,exact,relayCount,firstRelay=0,0,0,nil
    local clock=GetTime()
    for entry in text:gmatch("[^,]+") do
        entries=entries+1
        local raw=entry:match("^%s*[@*+]*%s*(.-)%s*$")
        local who=I.Customer(visit.context,raw)
        if who and metrics then metrics.RosterData(visit.context,visit.name,"named channel list") end
        if diagnostic then diagnostic.Member(raw,who) end
        if who then
            if who==visit.context.me then listRequest.self=true end
            exact=exact+1
            local rank=rankMember(visit.context,who)
            listRequest.rows[who]=rank
            if rank and who~=visit.context.me then
                relayCount=relayCount+1
                firstRelay=firstRelay or who
                if not visit.replyRelaysUntil or clock>visit.replyRelaysUntil then visit.replyRelays={} end
                visit.replyRelays[who]={rank=rank,untilAt=clock+5}
                visit.replyRelaysUntil=clock+5
            end
        end
    end
    D.lastReplySummary=("entries=%d, exact names=%d, relay entries=%d, first relay=%s"):format(
        entries,exact,relayCount,firstRelay or "none")
    listRequest.lastReply=clock
    D.lastListReplies=D.lastListReplies+1
    visit.lastMembership=listRequest.lastReply
end
-- Keep canceled joins until a late server acknowledgment can be cleaned up.
local canceled={}
local joinDenied={CHANNEL_FULL=true,CHANNEL_IS_FULL=true,WRONG_PASSWORD=true,BANNED=true,
    YOU_ARE_BANNED=true,NOT_ALLOWED=true,INVALID_NAME=true,THROTTLED=true}
function D.Event(event,code,raw,language,full,by,flags,zone,slot,base)
    if A.Customer and event=="CHAT_MSG_CHANNEL_NOTICE_USER" and D.IsRequestedOwner(code,full,slot,base) then
        local c=visit.context
        local who=I.Customer(c,raw)
        local rank=rankMember(c,who)
        if who~=c.me and rank then visit.owner=who; visit.ownerRank=rank end
        D.lastOwnerReplies=D.lastOwnerReplies+1
        return
    end
    local name=D.IsChannel(base) or D.IsChannel(full)
    if not name and I.Readable(full) and type(full)=="string" then
        name=D.IsChannel((full:gsub("^%d+%.%s*","")))
    end
    if not I.Readable(code) then return end
    if not name then
        if diagnostic and (event=="CHAT_MSG_CHANNEL_NOTICE" or event=="CHAT_MSG_CHANNEL_NOTICE_USER")
            and I.Readable(base) and (not base or base=="") and I.Readable(full) and (not full or full=="") then diagnostic.UnnamedNotice(code) end
        return
    end
    if metrics and (event=="CHAT_MSG_CHANNEL_NOTICE" or event=="CHAT_MSG_CHANNEL_NOTICE_USER") then metrics.Notice(name,code) end
    if code=="THROTTLED" and (event=="CHAT_MSG_CHANNEL_NOTICE" or event=="CHAT_MSG_CHANNEL_NOTICE_USER") then
        slots.ObserveThrottle(event,0,ERR_GENERIC_THROTTLE or "You're doing that too fast.")
    end
    if diagnostic and (event=="CHAT_MSG_CHANNEL_NOTICE" or event=="CHAT_MSG_CHANNEL_NOTICE_USER") then diagnostic.Notice(name,code) end
    local lookupError=code=="NOT_ALLOWED" or code=="INVALID_NAME"
    if A.Customer and (event=="CHAT_MSG_CHANNEL_NOTICE" or event=="CHAT_MSG_CHANNEL_NOTICE_USER"
        and (code=="NOT_MEMBER" or lookupError) and visit and
        (matchesRequest(visit.list,full,slot,base) or matchesRequest(visit.ownerRequest,full,slot,base))) then
        if visit and visit.name==name then
            if lookupError and visit.joined and (visit.list or visit.ownerRequest)
                and (customerSlot(name,visit.slotHint) or 0)>0 then
                -- A named roster/owner command can be refused on a joined channel.
                -- Keep reading the native display and accept outstanding replies.
                visit.lookupDenied=true
                D.lastLookupDenial=code
            elseif joinDenied[code] then
                if code=="THROTTLED" then D.joinThrottles=(D.joinThrottles or 0)+1 end
                visit.failure=code; D.lastJoinNotice=code
            elseif not visit.failure and (code=="YOU_LEFT" or code=="NOT_MEMBER") then
                D.lastJoinNotice=code
                discardRosterRequests()
                visit.leaveUntil=nil
                recoverMembership()
            elseif not visit.failure and code=="YOU_JOINED" and not visit.leaveUntil then
                D.lastJoinNotice=code
                visit.lastMembership=GetTime()
                if I.Readable(slot) and type(slot)=="number" and slot>0 then visit.slotHint=slot end
                visit.settleUntil=nil
            end
        end
        if code=="YOU_LEFT" or joinDenied[code] then canceled[name]=nil end
        if code=="YOU_JOINED" and (not visit or visit.name~=name) then
            canceled[name]=canceled[name] or {}
            if I.Readable(slot) and type(slot)=="number" and slot>0 then canceled[name].slot=slot end
        end
    end
    if event=="CHAT_MSG_CHANNEL_NOTICE" and (code=="CHANNEL_FULL" or code=="CHANNEL_IS_FULL") then
        shared.full[name]=GetTime()+30; return
    end
    if not A.UnionProvider or shared.residents[name]~=A then return end
    local c=A.UnionTransport.Context(); if not c then return end
    local sender=I.Customer(c,raw)
    local notice=event=="CHAT_MSG_CHANNEL_NOTICE_USER" or event=="CHAT_MSG_CHANNEL_NOTICE"
    if notice and (joinDenied[code] or code=="NOT_MEMBER" or code=="NOT_MODERATOR") then
        D.notices[name]=code
        D.rosterRetryAt[name]=GetTime()+30
        books[name]=nil; readers[name]=nil
        if A.ChannelAudit then A.ChannelAudit.Forget(name) end
    elseif notice and code=="YOU_JOINED" then
        D.notices[name]=nil; D.rosterRetryAt[name]=nil
    end
    if event=="CHAT_MSG_CHANNEL_LEAVE" or notice and (code=="LEFT" or code=="KICKED" or code=="PLAYER_KICKED" or code=="PLAYER_BANNED") then
        if sender and A.ChannelAudit then A.ChannelAudit.Forget(name,sender) end
    end
    if notice then
        if code=="ANNOUNCEMENTS_OFF" then announces[name]=false
        elseif code=="ANNOUNCEMENTS_ON" then announces[name]=nil
        elseif (code=="KICKED" or code=="PLAYER_KICKED") and sender and I.Customer(c,by)==c.me then
            local key=name.."/"..sender
            if (pending[key] or 0)>GetTime() then
                pending[key]=nil
                if not c.rosterList[sender] then strikes(c,name)[sender]=true end
            end
        end
        if code=="YOU_LEFT" or code=="OWNER_CHANGED" or code=="SET_MODERATOR" or code=="UNSET_MODERATOR" then
            books[name]=nil; readers[name]=nil
        end
        if code=="YOU_LEFT" or code=="OWNER_CHANGED" or (code=="UNSET_MODERATOR" and sender==c.me) then
            if A.ChannelAudit then A.ChannelAudit.Forget(name) end
        end
    elseif event=="CHAT_MSG_CHANNEL" and sender then
        local b=books[name]
        if not Q.LocalRelay(c) or not b or b.scope~=c.key or not b.members[c.me] or moderator(c,b)~=c.me
            or GetTime()<(D.rosterRetryAt[name] or 0) or slots.CooldownRemaining()>0 or not D.CurrentRoster(c,name,b) then return end
        local key=name.."/"..sender
        if (pending[key] or 0)>GetTime() then return end
        pending[key]=GetTime()+5
        if not c.rosterList[sender] and strikes(c,name)[sender] then
            slots.Trace("Banning "..sender.." from "..name.." (ChannelBan)."); I.Call(ChannelBan,name,sender)
        else
            slots.Trace("Kicking "..sender.." from "..name.." (ChannelKick)."); I.Call(ChannelKick,name,sender)
        end
    end
end
-- Customers briefly join the one booking channel for their scope. A provider
-- installed on the same character owns its continuing membership.
local function localDesk(c,name)
    for desk in pairs(shared.providers) do
        local ctx=desk.UnionProvider.db and desk.UnionTransport.Context()
        if ctx and (not c or ctx.key==c.key and ctx.me==c.me) and desk.RelayChannel.Resident(ctx) then
            local primary,overflow=desk.RelayChannel.Names(ctx)
            if not name or name==primary or name==overflow and desk.RelayChannel.OverflowNeeded(ctx) then return desk end
        end
    end
end
local function fallbackRows(nativeRows,eligible,allowLocal,actual)
    local c,name=visit.context,visit.name
    local list=visit.list
    local rows={}
    local function add(source)
        for who,rank in pairs(source or {}) do
            if who~=c.me and (not eligible or eligible(c,who)) then rows[who]=rank end
        end
    end
    add(nativeRows)
    if list then add(list.rows) end
    local selfListed=nativeRows and nativeRows[c.me] or list and list.self
    local fromRoster=next(rows) or selfListed
    local desk=localDesk(c,name)
    if (allowLocal or next(rows)) and desk and (not eligible or eligible(c,c.me)) and
        (selfListed or shared.residents[name]==desk and D.IsChannel(actual)==name) then
        rows[c.me]=rankMember(c,c.me)
    end
    if next(rows) then
        return rows,fromRoster and "found a booking agent in the channel member list." or "confirmed the local booking agent in the channel."
    end
end
local function closeVisit()
    if not visit then return end
    local name=visit.name
    if visit.list then visit.list.untilAt=GetTime()+1 end
    readers[name]=nil; books[name]=nil; shared.visit=nil
    if visit.joined or (visit.list or visit.attempts>0) and not visit.failure then
        canceled[name]={context=visit.context,seen=visit.joined,leaveByName=visit.lastMembership~=nil or visit.list~=nil,slot=visit.slot or visit.slotHint}
    end
    visit=nil
end
local function observeMemberships(...)
    for n=1,select("#",...),3 do
        local name=listedName(select(n,...))
        if name and name~=shared.visit and not shared.residents[name] then
            canceled[name]=canceled[name] or {seen=true}
            canceled[name].slot=select(n,...)
        end
    end
end
local nextMembershipCheck=0
local function joinExpired(clock)
    return visit.joinDeadline and clock>=visit.joinDeadline
end
local function joinTimeoutReason()
    if visit.list or D.lastRecoveryLeave then return "booking-channel membership could not be confirmed again before the roster lookup timed out." end
    return visit.attempts==0 and "timed out waiting to issue a channel join."
        or ("channel join timed out after %d %s."):format(visit.attempts,visit.attempts==1 and "attempt" or "attempts")
end
function D.CustomerCleanup()
    local clock=GetTime()
    slots.CheckRetiredListings()
    -- Also observe restored memberships and late acknowledgments after a search.
    if slots.inWorld and not D.Initializing(15) and clock>=nextMembershipCheck then
        nextMembershipCheck=clock+15
        if type(GetChannelList)=="function" then pcall(function() observeMemberships(GetChannelList()) end) end
    end
    if visit and not visit.failure and joinExpired(clock) and not awaitingNamedRoster(clock) and (customerSlot(visit.name,visit.slotHint) or 0)==0 then
        D.lastScan=visit.name..": "..joinTimeoutReason()
        expiredVisit={name=visit.name,message=(visit.list or D.lastRecoveryLeave) and rosterUnavailable}
        closeVisit()
    elseif visit and (visit.joined and clock>=visit.joined+12 or not visit.joined and visit.list)
        and not A.Customer.bookDemand and not A.Customer.Browsing() then
        -- Release an idle login visit. Opening the map resumes immediately.
        idleRetryAt=clock+60
        D.lastScan=visit.name..": idle roster lookup deferred."
        closeVisit()
    end
    for name,departure in pairs(canceled) do
        if shared.residents[name] or localDesk(departure.context,name) then
            canceled[name]=nil
        else
            local slot=customerSlot(name,departure.slot)
            if (slot or 0)>0 or departure.leaveByName and not departure.attempted and type(LeaveChannelByName)=="function" then
                departure.seen=true
                if slots.ClaimChange("directory leave:"..name,3) then
                    local reverse,actual
                    if slot and slot>0 then reverse,actual=id(slot) end
                    if (departure.attempted or type(LeaveChannelByName)~="function") and reverse==slot and D.IsChannel(actual)==name and type(LeaveChannelByLocalID)=="function" then
                        slots.Trace(("Leaving channel %s (LeaveChannelByLocalID, slot %d)."):format(name,slot))
                        I.Call(LeaveChannelByLocalID,slot)
                    else
                        slots.Leave(name)
                    end
                    departure.attempted=true
                end
            elseif slot==0 and departure.seen then
                canceled[name]=nil
            end
        end
    end
end
function D.EndVisit()
    expiredVisit=nil; idleRetryAt=nil
    if not visit then return end
    closeVisit()
    D.CustomerCleanup()
end
local function finish(rows,reason)
    D.lastScan=visit.name..": "..reason
    D.EndVisit()
    return rows
end
function D.Scan(c,eligible)
    if metrics then metrics.Context(c) end
    if D.Initializing() or not slots.inWorld then return end
    local clock=GetTime()
    local primary,overflow=D.Names(c)
    local name=visit and visit.context.key==c.key and visit.name or primary
    if name==primary and D.OverflowNeeded(c) then name=overflow end
    if expiredVisit then
        local expired=expiredVisit
        expiredVisit=nil
        if expired.name==name then return {},false,expired.message end
    end
    if idleRetryAt and clock<idleRetryAt and not A.Customer.bookDemand and not A.Customer.Browsing() then return end
    idleRetryAt=nil
    if visit and visit.name~=name then D.EndVisit() end
    if not visit then
        if diagnostic then diagnostic.Begin(c,name) end
        visit={name=name,context=c,attempts=0,joinDeadline=clock+queueTimeout}
        shared.visit=name; canceled[name]=nil
        D.lastJoinAttempts=0; D.lastJoinNotice=nil; D.lastListRequests=0; D.lastListReplies=0
        D.lastOwnerRequests=0; D.lastOwnerReplies=0; D.lastSlot=nil; D.lastNativeError=nil
        D.lastConfirmedSlot=nil; D.lastRecoveryLeave=false; D.lastLookupDenial=nil
        D.recoveryFromSlot=nil; D.recoveryToSlot=nil; D.lastReplySummary=nil
        D.lastScan=name..": waiting for booking-channel membership."
    end
    if visit.failure then return finish({},"join or membership ended ("..visit.failure..").") end
    if visit.leaveUntil then
        if clock<visit.leaveUntil then return end
        visit.leaveUntil=nil
    end
    local slot,actual=customerSlot(name,visit.slotHint or visit.slot)
    D.lastSlot=slot
    -- A validated named reply can arrive just before the local slot or request disappears.
    -- Keep its rostered relays for one short handoff within this visit only.
    if visit.replyRelays and (clock>visit.replyRelaysUntil or not visit.list or (slot or 0)==0) then
        local rows={}
        for who,candidate in pairs(visit.replyRelays) do
            if clock<=candidate.untilAt and (not eligible or eligible(c,who)) then rows[who]=candidate.rank end
        end
        visit.replyRelays=nil; visit.replyRelaysUntil=nil
        if next(rows) then return finish(rows,"found a booking agent in a recent named roster reply."),true end
    end
    if visit.owner then
        local who,rank=visit.owner,visit.ownerRank
        visit.owner=nil
        if not eligible or eligible(c,who) then
            return finish({[who]=rank},"found a rostered booking agent through the channel owner lookup."),true
        end
    end
    if (slot or 0)==0 and not awaitingNamedRoster(clock) then
        if visit.joined then
            -- A confirmed slot can disappear even while the server still holds the join.
            -- After the grace period, release by name before the one allowed retry.
            if slot==0 and visit.attempts==1 and D.lastJoinNotice=="YOU_JOINED"
                and not D.lastRecoveryLeave
                and D.lastListReplies==0 and D.lastOwnerReplies==0
                and not shared.residents[name] and not localDesk(c,name) and type(LeaveChannelByName)=="function" then
                if not slots.ClaimChange("directory leave:"..name,3) then return end
                D.lastRecoveryLeave=true
                D.recoveryFromSlot=D.lastConfirmedSlot
                discardRosterRequests()
                recoverMembership()
                visit.leaveUntil=clock+joinRetry
                slots.Leave(name)
                return
            end
            recoverMembership()
        end
        if joinExpired(clock) then
            local message=(visit.list or D.lastRecoveryLeave) and rosterUnavailable
            return finish({},joinTimeoutReason()),false,message
        end
    end
    if visit.settleUntil and clock<visit.settleUntil then return end
    if slot==0 and not awaitingNamedRoster(clock) and visit.attempts<maxJoins then
        if type(JoinTemporaryChannel)~="function" then return finish({},"channel join unavailable.") end
        if slots.ClaimChange("join:"..name,joinRetry) then
            visit.attempts=visit.attempts+1
            if not visit.list then visit.joinDeadline=clock+joinTimeout end
            D.lastJoinAttempts=visit.attempts
            if not slots.JoinTemporary(name,true) then D.lastNativeError="JoinTemporaryChannel" end
            if visit.failure or visit.settleUntil and clock<visit.settleUntil then return end
            slot,actual=customerSlot(name,visit.slotHint)
            D.lastSlot=slot
        end
    end
    if slot and slot>0 then
        D.lastConfirmedSlot=slot
        if D.lastRecoveryLeave and visit.attempts==maxJoins then D.recoveryToSlot=slot end
        visit.lastMembership=clock; visit.slotHint=slot
    else
        slot=nil
    end
    if slot or awaitingNamedRoster(clock) then
        if not visit.joined then
            visit.joined=clock; visit.joinDeadline=nil
            visit.rosterDeadline=visit.rosterDeadline or clock+rosterTimeout
            if not visit.list then visit.nextList=clock end
            D.lastScan=name..": waiting for the channel member list."
            A.Customer.Verbose("Reading the member list for "..name..".")
        end
        -- A temporary loss of the local number does not cancel a request made
        -- by channel name. Discard numbered reads when the slot changes.
        local readSlot=slot or visit.slotHint
        if visit.slot~=readSlot then
            visit.slot=readSlot; visit.nextRead=nil; visit.partialRows=nil; readers[name]=nil
            if readSlot and visit.list then visit.list.slot=readSlot end
        end
        local read
        if readSlot and clock>=(visit.nextRead or 0) then
            read,visit.partialRows=readRoster(c,name,readSlot)
            visit.nextRead=clock+(clock>=visit.joined+12 and 3 or .5)
        end
        if read then
            -- The named reply and the display list may arrive in either order.
            -- A stale display list cannot erase a desk named by the server.
            local supplemental
            if visit.list then
                for who,rank in pairs(visit.list.rows) do
                    if who~=c.me and not read.rows[who] then
                        read.rows[who]=rank; supplemental=true
                    end
                end
            end
            local desk=localDesk(c)
            if not desk or eligible and not eligible(c,c.me) then read.rows[c.me]=nil end
            local first=next(read.rows)
            local demand=A.Customer.bookDemand or A.Customer.Browsing()
            if first then
                -- If the co-installed desk has no book, a self-only first
                -- display still needs another read before exhausting the search.
                local localOnly=first==c.me and not next(read.rows,first)
                return finish(read.rows,("read %d channel members."):format(read.count)),supplemental or (demand and localOnly)
            end
            -- WoW can initially publish a complete-looking row for just the
            -- visitor. Allow both the display and two named queries to fill in.
            visit.emptySince=visit.emptySince or clock
            if not demand or clock>=visit.emptySince+2*rosterRetry then
                return finish({},("read %d channel members, no eligible booking agent."):format(read.count))
            end
            selectRoster(read.index,name)
        end
        if visit.partialRows or visit.list and visit.list.lastReply or clock>=visit.joined+12 then
            local rows,reason=fallbackRows(visit.partialRows,eligible,clock>=visit.joined+12,actual)
            if rows then return finish(rows,reason),true end
        end
    end
    if visit.rosterDeadline and clock>=visit.rosterDeadline then
        return finish({},"timed out waiting for usable channel membership information."),false,rosterUnavailable
    end
    -- An unanswered list can still arrive late. Keep its request open, but
    -- don't send more list commands on a channel with no visible membership.
    if (slot or awaitingNamedRoster(clock)) and clock>=visit.nextList and not (visit.lookupDenied and visit.list)
        and type(ListChannelByName)=="function" and not I.Call(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown)
        and slots.ClaimChange("roster list:"..name,4) then
        listRequest={name=name,slot=visit.slot or (visit.list and visit.list.slot),rows={}}
        visit.list=listRequest
        -- Give an open listings window one early retry. Later requests keep their normal spacing.
        local earlyRetry=D.lastListRequests==0 and A.Customer.Browsing()
        visit.nextList=clock+(earlyRetry and 5 or rosterRetry)
        D.lastListRequests=D.lastListRequests+1
        slots.Trace("Requesting the member list for "..name.." (ListChannelByName).")
        if not pcall(ListChannelByName,name) then D.lastNativeError="ListChannelByName" end
    end
    if visit.joined and clock>=visit.joined+2 and clock>=(visit.nextOwner or 0)
        and not (visit.lookupDenied and visit.ownerRequest) and (slot or awaitingNamedRoster(clock)) and type(DisplayChannelOwner)=="function"
        and not I.Call(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) and slots.ClaimChange("roster owner:"..name,4) then
        visit.nextOwner=clock+rosterRetry
        visit.ownerRequest={name=name,slot=slot or visit.slotHint,untilAt=clock+10}
        D.lastOwnerRequests=D.lastOwnerRequests+1
        slots.Trace("Looking up the owner of "..name.." (DisplayChannelOwner).")
        if not pcall(DisplayChannelOwner,name) then D.lastNativeError="DisplayChannelOwner" end
    end
end
