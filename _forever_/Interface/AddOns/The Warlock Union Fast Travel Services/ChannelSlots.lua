local _, A = ...
local I = A.ForeverIdentity
local slots = {}
A.ChannelSlots = slots

-- Co-installed addons share only session timing and exact channel names. A swap
-- changes the whole client's numbering, so only one copy may issue it at a time.
local session = TWUChannelSlotSession or { owned = {}, nextCheck = 0 }
TWUChannelSlotSession = session
-- An eligible customer's local verbose switch covers co-installed providers.
-- Nothing on this path is sent to a channel or another player.
function slots.SetTraceListener(listener)
    session.channelTrace=listener
end
function slots.Trace(message)
    local product=A.Product and "TWUS" or A.UnionProvider and "TWUMS" or "TWUFTS"
    if message:find("%([%w_]+") then
        session.lastOperation={at=GetTime(),text=product..": "..message}
    end
    if session.discoveryObserver then session.discoveryObserver(product,message) end
    if A.Verbose and A.Verbose(message) then return end
    if session.channelTrace then
        session.channelTrace(product,message)
    end
end
function slots.CooldownRemaining()
    return math.max(0,(session.channelCooldownUntil or 0)-GetTime())
end
function slots.ThrottleStatus()
    return session.throttleCount or 0,session.lastThrottle,slots.CooldownRemaining(),session.lastOperation,session.lastRosterResult
end
function slots.Leave(name)
    if type(LeaveChannelByName)=="function" then
        slots.Trace("Leaving channel "..name.." (LeaveChannelByName).")
        I.Call(LeaveChannelByName,name)
    end
end
function slots.SelectRoster(index,name)
    if type(SetSelectedDisplayChannel)~="function" then return false,"Native roster selection is unavailable." end
    if slots.CooldownRemaining()>0 then return false,"Game throttle cooldown: retry in "..math.ceil(slots.CooldownRemaining()).." seconds." end
    if session.pendingRoster then return false,"A roster refresh is already pending." end
    if not slots.ClaimChange("roster selection:"..name,2) then return false,"Channel operation cooldown; retry shortly." end
    -- Selecting the current row can be a no-op. Switch through an already
    -- joined row so the native UI requests this channel's members again.
    if I.Call(GetSelectedDisplayChannel)==index then
        local other
        for row=1,I.Call(GetNumDisplayChannels) or 0 do
            local ok,label,header,_,slot,_,active=pcall(GetChannelDisplayInfo,row)
            if ok and row~=index and I.Readable(label) and type(label)=="string" and I.Readable(header) and not header
                and I.Readable(active) and (active==true or active==1)
                and I.Readable(slot) and type(slot)=="number" and slot>0 then other=row; break end
        end
        if not other then return false,"Channel already selected; no other joined channel is available to switch through." end
        if not C_Timer or type(C_Timer.After)~="function" then return false,"Timed roster selection is unavailable." end
        slots.Trace(("Selecting an intermediate row for %s (SetSelectedDisplayChannel, row %d)."):format(name,other))
        local ok=pcall(SetSelectedDisplayChannel,other)
        if not ok or I.Call(GetSelectedDisplayChannel)~=other then return false,"The game did not change the selected channel." end
        -- Space the two native selections. Reserve the gap across co-installed
        -- addons and revalidate the row/membership before returning to it.
        local pending={}; session.pendingRoster=pending
        session.nextChange=GetTime()+4
        C_Timer.After(2,function()
            if session.pendingRoster~=pending then return end
            session.pendingRoster=nil
            local ok,label,header,_,slot,_,active=pcall(GetChannelDisplayInfo,index)
            local valid=ok and I.Readable(label) and type(label)=="string" and label:lower()==name:lower()
                and I.Readable(header) and not header and I.Readable(active) and (active==true or active==1)
                and I.Readable(slot) and type(slot)=="number" and slot>0 and I.Call(GetChannelName,name)==slot
            local reason
            if slots.CooldownRemaining()>0 then reason="game throttle cooldown"
            elseif I.Call(InCombatLockdown) or I.Call(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) then reason="combat/chat restriction"
            elseif ChannelFrame and I.Call(ChannelFrame.IsShown,ChannelFrame) then reason="Channels window opened"
            elseif I.Call(GetSelectedDisplayChannel)~=other or not valid then reason="channel selection or membership changed" end
            if not reason then
                slots.Trace(("Selecting channel %s (SetSelectedDisplayChannel, row %d)."):format(name,index))
                if not pcall(SetSelectedDisplayChannel,index) or I.Call(GetSelectedDisplayChannel)~=index then reason="native selection failed" end
            end
            session.lastRosterResult=(reason and "ERROR: roster refresh canceled: "..reason or "Roster selection completed").."; "..name
            if A.ChannelDiagnostics then A.ChannelDiagnostics.Refresh(name,not reason,reason) end
        end)
        return true
    end
    slots.Trace(("Selecting channel %s (SetSelectedDisplayChannel, row %d)."):format(name,index))
    local ok=pcall(SetSelectedDisplayChannel,index)
    if not ok then return false,"The game rejected the roster selection." end
    if type(GetSelectedDisplayChannel)=="function" and I.Call(GetSelectedDisplayChannel)~=index then
        return false,"The game did not select the requested channel."
    end
    return true
end
function slots.MembershipNotice(code,name)
    if not I.Readable(code) or not I.Readable(name) or type(name)~="string" or not session.owned[name:lower()] then return end
    if code=="YOU_JOINED" or code=="YOU_LEFT" or code=="CHANNEL_FULL" or code=="CHANNEL_IS_FULL" then
        slots.Trace("Channel notice for "..name..": "..code..".")
    end
end

-- Keep the names from shipped releases even if a scope leaves the roster.
local retiredListings = {
    "TWUListNAPvPHorde", "TWUListNAPvPAlliance",
    "TWUListNANormalHorde", "TWUListNANormalAlliance",
}
-- The last shipped provider and customer also consult this session table
-- before joining. One updated copy can prevent an older companion from rejoining.
session.retries = session.retries or {}
for _, name in ipairs(retiredListings) do
    session.retries["join:" .. name] = math.huge
end
function slots.Retire(name)
    for _,existing in ipairs(retiredListings) do if existing==name then return end end
    retiredListings[#retiredListings+1]=name
    session.retries["join:"..name]=math.huge
end

-- The provider and customer can run on the same character. Space native
-- channel operations across both addons while the client restores membership.
function slots.ClaimChange(key,retry)
    local now=GetTime()
    if not slots.inWorld or now<(session.nextChange or 0) or slots.CooldownRemaining()>0 then return false end
    if I.Call(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown)==true then return false end
    session.retries=session.retries or {}
    if now<(session.retries[key] or 0) then return false end
    session.nextChange=now+2
    session.retries[key]=now+retry
    session.lastChange=key:match("^[^:]+")
    session.lastChangeAt=now
    return true
end

-- The game can restore membership after world entry. Recheck on native channel
-- updates and verify a leave after the server has had time to apply it.
function slots.CheckRetiredListings()
    if not slots.inWorld or session.listingCheckPending or type(GetChannelName) ~= "function"
        or type(LeaveChannelByName) ~= "function" then return end
    local now = GetTime()
    local delay = (session.nextListingCheck or 0) - now
    if delay <= 0 then
        session.nextListingCheck = now + 2
        local retry = false
        for _, name in ipairs(retiredListings) do
            local id = I.Call(GetChannelName, name)
            if type(id) ~= "number" then
                retry = true
            elseif id > 0 then
                retry = true
                if slots.ClaimChange("leave:" .. name, 10) then slots.Leave(name) end
            end
        end
        if not retry then return end
        delay = 5
    end
    if C_Timer and C_Timer.After then
        session.listingCheckPending = true
        C_Timer.After(delay, function()
            session.listingCheckPending = nil
            slots.CheckRetiredListings()
        end)
    end
end

function slots.EnterWorld()
    slots.inWorld = true
    slots.CheckRetiredListings()
end
-- A copy loaded on demand may have missed the initial world event.
if I.Call(IsLoggedIn) then slots.EnterWorld() end

-- Only a native zero confirms that a channel is absent. Allow a later retry
-- if a join is refused, with less traffic during an extended outage.
function slots.JoinTemporary(name,attachToChatFrame)
    slots.Trace("Joining channel "..name.." (JoinTemporaryChannel).")
    if not attachToChatFrame then return pcall(JoinTemporaryChannel,name) end
    local frame=DEFAULT_CHAT_FRAME or ChatFrame1
    local frameID=frame and I.Call(frame.GetID,frame)
    return pcall(JoinTemporaryChannel,name,nil,frameID,false)
end

function slots.EnsureJoined(name,id,initialRetry,attachToChatFrame)
    session.joinDelays=session.joinDelays or {}
    if type(id)=="number" and id>0 then session.joinDelays[name]=nil; return true end
    if id~=0 or type(JoinTemporaryChannel)~="function" then return end
    local retry=session.joinDelays[name] or initialRetry
    if slots.ClaimChange("join:"..name,retry) then
        session.joinDelays[name]=math.min(300,retry*2)
        slots.JoinTemporary(name,attachToChatFrame)
        return true
    end
end

function slots.ObserveThrottle(event,code,message)
    if not I.Readable(code) or not I.Readable(message) then return end
    message=message or code
    local gameError=Enum and Enum.GameError
    local byCode=type(code)=="number" and (code==LE_GAME_ERR_GENERIC_THROTTLE or (gameError and code==gameError.GenericThrottle))
    if not byCode and (type(message)~="string" or (message~=ERR_GENERIC_THROTTLE and not message:match("^You're doing that too fast[.!]?$"))) then return end
    local now=GetTime()
    local native=session.lastOperation
    local action=native and ("%s %.1fs before"):format(native.text,now-native.at)
        or session.lastChange and ("%s %.1fs before"):format(session.lastChange,now-session.lastChangeAt) or "none observed"
    slots.throttleCount=(slots.throttleCount or 0)+1
    local context=slots.lastGameEvent and ("%s %.1fs before"):format(slots.lastGameEvent,now-slots.lastGameEventAt) or "none observed"
    slots.lastThrottle=("Game throttle #%d (%s). Last Union channel operation: %s. Last bag or summon event: %s."):format(slots.throttleCount,event,action,context)
    -- Each addon sees the same native event. Count/back off once per event,
    -- while preserving each addon's own diagnostic event counter.
    local last=session.throttleEvent
    if not last or now-last.at>.1 or last.event~=event or last.message~=message or last.seen[slots] then
        local delay=session.channelCooldownDelay or 15
        if not last or now-last.at>120 then delay=15 end
        delay=math.min(120,delay*2)
        session.channelCooldownDelay=delay; session.channelCooldownUntil=now+delay
        session.nextChange=math.max(session.nextChange or 0,now+delay)
        session.throttleCount=(session.throttleCount or 0)+1
        last={at=now,event=event,message=message,seen={}}; session.throttleEvent=last
        session.lastThrottle=("%s UTC: %s Automatic channel operations paused for %ds. Nearby activity is not proof of the cause."):format(date("!%H:%M:%S",time()),slots.lastThrottle,delay)
    end
    last.seen[slots]=true
end

local function nextSwap(...)
    local count = select("#", ...)
    if count % 3 ~= 0 then return end
    local rows, bySlot = {}, {}
    for i = 1, count, 3 do
        local id, name = select(i, ...)
        if not I.Readable(id) or type(id) ~= "number" or id < 1 or id ~= math.floor(id)
            or not I.Readable(name) or type(name) ~= "string" or name == "" or bySlot[id] then return end
        bySlot[id] = name:lower()
        rows[#rows + 1] = id
    end
    -- Use actual occupied slash numbers, including disabled city channels.
    -- Swapping adjacent entries in this list keeps both groups in their order.
    table.sort(rows)
    for i = 2, #rows do
        local left, right = rows[i - 1], rows[i]
        if session.owned[bySlot[left]] and not session.owned[bySlot[right]] then
            return left, right, bySlot[left], bySlot[right]
        end
    end
end

local function readSlots()
    return nextSwap(GetChannelList())
end

local function checkOrder()
    local now = GetTime()
    if not slots.inWorld or now < session.nextCheck then return end
    session.nextCheck = now + 5
    local swap = C_ChatInfo and C_ChatInfo.SwapChatChannelsByChannelIndex
    if type(swap) ~= "function" or type(GetChannelList) ~= "function"
        or I.Call(InCombatLockdown) or I.Call(C_ChatInfo.InChatMessagingLockdown) then return end

    local ok, left, right, leftName, rightName = pcall(readSlots)
    if not ok or not left then return end
    -- The native list can lag a successful swap. Retrying stale numbers could
    -- undo it, especially when the provider and customer share a listings feed.
    local pending = session.pending
    local delay = 0.25
    local samePair = pending and pending.left == left and pending.right == right
        and pending.leftName == leftName and pending.rightName == rightName
    if samePair and now < pending.retryAt then
        if pending.rechecked then return end
        pending.rechecked = true
        delay = 1
    else
        if not slots.ClaimChange("slot order",2) then
            session.nextCheck = session.nextChange or now + 2
            return
        end
        local backoff = samePair and math.min(60, pending.backoff * 2) or 10
        session.pending = { left = left, right = right, leftName = leftName, rightName = rightName,
            retryAt = now + backoff, backoff = backoff }
        slots.Trace(("Moving %s and %s between slots %d and %d (SwapChatChannelsByChannelIndex)."):format(leftName,rightName,left,right))
        if not pcall(swap, left, right) then return end
    end
    session.nextCheck = now + delay
    if C_Timer and C_Timer.After then C_Timer.After(delay, checkOrder) end
end

function slots.Ready(name)
    session.owned[name:lower()] = true
    if not slots.inWorld then return false end
    checkOrder()
    return true
end
