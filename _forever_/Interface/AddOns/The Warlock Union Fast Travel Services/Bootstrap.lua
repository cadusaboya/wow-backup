local addon,A=...
A.version="2.6.0"
local C,T,W=A.Customer,A.UnionTransport,A.UnionUI
local diagnostic=A.DiscoveryDiagnostics
if diagnostic then TWUChannelSlotSession.discoveryObserver=diagnostic.Operation end
A.ChannelSlots.SetTraceListener(function(product,message)
    C.Verbose(product.." — "..message:gsub("[|%c]"," "))
end)
local f=CreateFrame("Frame"); local ready=false; local elapsed=0
f:RegisterEvent("CHAT_MSG_CHANNEL_LIST")
f:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE_USER")
if diagnostic then f:RegisterEvent("CHAT_MSG_SYSTEM") end
local addFilter=ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter or ChatFrame_AddMessageEventFilter
if type(addFilter)=="function" then
    addFilter("CHAT_MSG_CHANNEL_LIST",function(_,_,text,sender,language,full,by,flags,zone,slot,base)
        return A.RelayChannel.IsRequestedList(full,slot,base)
    end)
    addFilter("CHAT_MSG_CHANNEL_NOTICE_USER",function(_,_,code,sender,language,full,by,flags,zone,slot,base)
        return A.RelayChannel.IsRequestedOwner(code,full,slot,base)
    end)
end
for _,event in ipairs({"ADDON_LOADED","PLAYER_LOGIN","CHAT_MSG_CHANNEL_NOTICE","CHAT_MSG_ADDON","CHAT_MSG_WHISPER_INFORM","PLAYER_ENTERING_WORLD","ZONE_CHANGED","ZONE_CHANGED_INDOORS","ZONE_CHANGED_NEW_AREA","GROUP_ROSTER_UPDATE","PLAYER_LOGOUT","UI_ERROR_MESSAGE","UI_INFO_MESSAGE","CHANNEL_UI_UPDATE","CHANNEL_COUNT_UPDATE"}) do pcall(f.RegisterEvent,f,event) end
f:SetScript("OnEvent",function(_,event,...)
    if event=="UI_ERROR_MESSAGE" or event=="UI_INFO_MESSAGE" then
        A.ChannelSlots.ObserveThrottle(event,...)
        if diagnostic and event=="UI_ERROR_MESSAGE" then diagnostic.GameError(select(2,...)) end
        return
    end
    if event=="CHAT_MSG_SYSTEM" then A.ChannelSlots.ObserveThrottle(event,...); diagnostic.GameError((...)); return end
    if event=="CHAT_MSG_CHANNEL_LIST" then A.RelayChannel.ChannelList(...); return end
    if event=="CHAT_MSG_CHANNEL_NOTICE_USER" then A.RelayChannel.Event(event,...); return end
    if event=="PLAYER_LOGIN" then
        A.RelayChannel.Login()
        C.Verbose("Login: directory startup begins after 2 seconds while browsing, 10 seconds otherwise.")
    end
    if event=="CHAT_MSG_CHANNEL_NOTICE" then
        A.ChannelSlots.MembershipNotice((...),select(9,...))
        A.RelayChannel.Event(event,...)
        return
    end
    if event=="CHANNEL_UI_UPDATE" or event=="CHANNEL_COUNT_UPDATE" then A.ChannelSlots.CheckRetiredListings(); return end
    if event=="PLAYER_ENTERING_WORLD" or event=="ZONE_CHANGED_NEW_AREA" then A.ChannelSlots.EnterWorld() end
    if event=="CHAT_MSG_ADDON" then
        local prefix=select(1,...)
        if not A.ForeverIdentity.Readable(prefix) or prefix~=A.UnionProtocol.prefix then return end
    end
    if event=="ADDON_LOADED" then
        if ...==addon then
            local db=C.Init(TWUFTSDB); if db then TWUFTSDB=db end
            if type(TWUFTSAccountDB)~="table" then TWUFTSAccountDB={} end
            if A.UnionControl.Validate(TWUFTSAccountDB) then C.controlRoot=TWUFTSAccountDB
            else C.db=nil; C.error="Invalid saved union controls; retained." end
            T.EnsureRegistered(true)
            ready=true
            W.Minimap()
        end
    elseif ready and event=="CHAT_MSG_ADDON" then
        local kind=T.ObserveReceive(...)
        if not A.UnionProtocol.ProviderMessage(kind) then return end
        local ok,err=pcall(C.Receive,...)
        if not ok then T.receiveError=A.ForeverIdentity.Readable(err) and type(err)=="string" and err:sub(1,180):gsub("[|%c]"," ") or "unreadable error" end
    elseif ready and event=="PLAYER_LOGOUT" then A.RelayChannel.EndVisit(); A.ListingFeed.Release()
    elseif ready and event=="CHAT_MSG_WHISPER_INFORM" then C.InviteWhisper(...)
    elseif ready and event=="PLAYER_ENTERING_WORLD" then
        C.AreaRefresh(60); C.arrivalCheck=GetTime()+3
    elseif ready and (event=="PLAYER_LOGIN" or event:match("^ZONE_CHANGED")) then
        C.AreaRefresh(event=="PLAYER_LOGIN" and 120 or 60)
    elseif ready then W.Refresh() end
end)
f:SetScript("OnUpdate",function(_,dt)
    if not ready then return end
    T.Tick(); elapsed=elapsed+dt; if elapsed<0.5 then return end; elapsed=0
    A.RelayChannel.CustomerCleanup()
    W.Minimap(); A.ListingFeed.Tick(); C.Tick(); A.UnionMap.Tick(); W.RefreshHomeSearch()
    if C.arrivalCheck and GetTime()>=C.arrivalCheck then C.arrivalCheck=nil; C.ObserveArrival() end
end)
SLASH_TWUFTS1="/twufts"
SlashCmdList.TWUFTS=function(input)
    local command=(input or ""):match("^%s*(%S*)"):lower()
    if command=="verbose" then C.ToggleVerbose(); return end
    C.Verbose("Running /twufts"..(command:match("^%a+$") and (" "..command) or "")..".")
    if command=="developer" then
        if diagnostic and diagnostic.Allowed(T.Context()) then W.Settings(true) end
    elseif command=="doctor" or command=="copy" then W.Doctor()
    elseif command=="cancel" or command=="clear" then C.CancelAll()
    elseif command=="relay" then
        local name=input:match("^%s*%S+%s*(.-)%s*$")
        DEFAULT_CHAT_FRAME:AddMessage("TWUFTS: "..A.ListingFeed.TryRelay(name))
    elseif command=="refresh" then C.Poll(true,true)
    else W.Open() end
end

-- A separate shortcut keeps /twufts and its existing subcommands unchanged.
SLASH_TWUFTS_SUMMONS1="/ft"
SlashCmdList.TWUFTS_SUMMONS=function(input)
    local command=(input or ""):match("^%s*(%S*)"):lower()
    C.Verbose("Running /ft"..(command:match("^%a+$") and (" "..command) or "")..".")
    if command=="cancel" or command=="clear" then C.CancelAll() else W.SummonsAvailable() end
end

SLASH_TWUFTS_INFO1="/twu"
SlashCmdList.TWUFTS_INFO=function()
    C.Verbose("Running /twu.")
    local about="The Warlock Union (TWU) is a group of warlocks and mages helping each other. We use an addon for a superior customer experience and to make our lives easier, but we do not tolerate bots. We are all real humans clicking here."
    local contact="We are actively trying to grow the network so more destinations are available more of the time. If you're interested in joining or have any issues, you can contact us on Discord at cohortgaming.com."
    if C.IsVerbose() then W.System(about); W.System(contact) else W.Message(about.."\n\n"..contact) end
end
