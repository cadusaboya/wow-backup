local _,A=...
local D={}
A.DiscoveryDiagnostics=D
local I,T,C,W=A.ForeverIdentity,A.UnionTransport,A.Customer,A.UnionUI
local state,previous,errors,lastCall

function D.Allowed(c)
    if not c then return false end
    return A.ServiceIdentity.Authority(c,c.me) or c.key=="NA/PvP/Horde" and c.me=="Testing Addon"
end

local function names(set)
    local list={}
    for name in pairs(set) do list[#list+1]=name end
    table.sort(list)
    return #list>0 and table.concat(list,", ") or "none"
end
local function stamp() return date("!%H:%M:%S",time()) end
local function newState(c)
    return {scope=c.key,me=c.me,channel=A.RelayChannel.Names(c),members={},count=0,peers={}}
end
function D.Context(c)
    if not D.Allowed(c) then state,previous,errors,lastCall=nil,nil,nil,nil
    elseif not state or state.scope~=c.key or state.me~=c.me then
        state=newState(c); previous=nil; errors={}; lastCall=nil
    end
end
function D.Begin(c,name)
    D.Context(c)
    if not state then return end
    if state.started then previous=state.snapshot or D.Report(c); state=newState(c) end
    state.started=stamp(); state.channel=name
end
function D.Freeze(c)
    if state and state.started then state.snapshot=D.Report(c) end
end
function D.Display(count)
    if state then state.display=true; state.advertised=count or state.advertised end
end
function D.Member(raw,who)
    if not state then return end
    -- Preserve readable rows even when the client's name format fails identity validation.
    local label=who or raw:sub(1,80):gsub("[|%c]"," ").." (unrecognized format)"
    if state.members[label] then return end
    if state.count>=1000 then state.truncated=true; return end
    state.members[label]=true; state.count=state.count+1
end
function D.CompleteRoster() if state then state.complete=true end end
function D.Candidates(members,selected)
    if state then state.candidates=names(members); state.selected=selected end
end
function D.Operation(product,message)
    if not state or not message:lower():find(state.channel:lower().."%f[^%a]") then return end
    local action=message:match("%(([%w_]+)") or message:match("^(%S+)")
    lastCall={at=GetTime(),label=product.." "..action}
end
local function channelError(label)
    local op=lastCall and GetTime()-lastCall.at<=5 and lastCall.label
    local key=label..(op and " (recent call: "..op..")" or "")
    local last=errors[#errors]
    if last and last.key==key then last.count=last.count+1; last.at=stamp(); return end
    if #errors==5 then table.remove(errors,1) end
    errors[#errors+1]={key=key,at=stamp(),count=1}
end
function D.Notice(name,code)
    if not state or state.channel~=name or type(code)~="string" then return end
    if code=="YOU_JOINED" then state.acknowledged=true end
    if code=="YOU_JOINED" or code=="YOU_LEFT" or code=="NOT_MEMBER" then state.membershipNotice=code end
    if code=="CHANNEL_FULL" or code=="CHANNEL_IS_FULL" or code=="WRONG_PASSWORD" or code=="YOU_ARE_BANNED" then state.serverSeen=true end
    if code:find("NOT_",1,true) or code:find("INVALID",1,true) or code:find("BANNED",1,true)
        or code:find("FULL",1,true) or code=="WRONG_PASSWORD" or code=="THROTTLED" then
        channelError(name.." "..code)
    end
end
function D.GameError(message)
    if not state or not lastCall or GetTime()-lastCall.at>5 or not I.Readable(message) or type(message)~="string" then return end
    local msg=message:lower():gsub("[.!]$","")
    if msg=="invalid channel name" or message==ERR_INVALID_CHANNEL_NAME then channelError("Invalid channel name (channel unspecified)")
    elseif msg=="that operation is not permitted in this channel" then channelError("Operation not permitted (channel unspecified)") end
end
function D.UnnamedNotice(code)
    if state and lastCall and GetTime()-lastCall.at<=5 and (code=="INVALID_NAME" or code=="NOT_ALLOWED") then
        channelError(code.." (channel unspecified)")
    end
end
local function peer(name)
    local p=state.peers[name]
    if not p then p={}; state.peers[name]=p end
    return p
end
function D.Send(name,stage,detail)
    if not state then return end
    local p=peer(name)
    if stage=="queued" then
        p.requests=(p.requests or 0)+1; p.reply=nil; p.wire=nil; p.outcome=nil; p.pages=nil
    end
    p.send=stage
    if stage=="accepted" then p.send="accepted by send API"
    elseif stage=="dropped" or stage=="failed" then p.send=stage.." ("..tostring(detail)..")" end
end
function D.Inbound(c,raw,kind,mode,scope)
    if not state or not I.Readable(raw) then return end
    local name=c.bySender[raw]
    local p=name and state.peers[name]
    if not p then return end
    local reason
    if not A.UnionProtocol.ScopeMatches(c,scope) then reason="wrong scope"
    elseif not A.ServiceIdentity.RelayAllowed(c,name,mode) or A.UnionControl.Blocked(name,c) then reason="relay permission denied"
    else reason="no matching BUY reply accepted" end
    p.wire=kind.." seen, "..reason
end
function D.Reply(name,kind)
    if not state or (kind~="READY" and kind~="PAGE" and kind~="NO_BOOK") then return end
    local p=peer(name); p.reply=kind; p.wire=nil
end
function D.Pages(name,stage)
    if state then peer(name).pages=("%d/%d pages, rev %s"):format(stage.count,stage.total,stage.id) end
end
function D.Outcome(name,reason)
    if state and (state.peers[name] or reason=="BUY could not be queued") then peer(name).outcome=reason end
end
function D.Book(actor,rev,origins,revalidated)
    if not state then return end
    local active,available={},{}
    local n=0
    for _,rows in pairs(origins) do
        for _,row in ipairs(rows) do
            n=n+1
            if row.mode=="active" then active[row.subject]=true elseif row.mode=="available" then available[row.subject]=true end
        end
    end
    state.book=("%s UTC  %s from %s, rev %s, %d rows"):format(stamp(),n==0 and "empty revision applied" or revalidated and "cached book confirmed" or "book applied",actor,rev,n)
    state.origins=names(origins); state.active=names(active); state.available=names(available)
end

function D.Report(c)
    if not D.Allowed(c) or not state or c.me~=state.me or c.key~=state.scope then return end
    local s,d,f=state,A.RelayChannel,A.ListingFeed
    local slot=s.started and d.lastConfirmedSlot
    local acknowledged=s.acknowledged or (s.started and (d.lastListReplies or 0)>0)
    local lines={}
    local function add(line) lines[#lines+1]=line end
    add(("TWUFTS %s  |  %s  |  %s"):format(A.version or "?",c.me,c.key))
    add("Channel visit  "..(s.started and s.started.." UTC" or "waiting to start"))
    add("Channel found  "..s.channel.."  |  "..(slot and "seen in slot "..slot or s.display and "seen in channel display" or (acknowledged or s.serverSeen) and "seen in server reply" or "unconfirmed"))
    add(("Joined  %s  |  join calls %d  |  last membership notice %s"):format((slot or acknowledged) and "confirmed during visit" or "unconfirmed",s.started and d.lastJoinAttempts or 0,s.membershipNotice or s.started and d.lastJoinNotice or "none"))
    if s.started then add("Scan  "..(d.lastScan or "waiting")) end
    add(("Member list  %s  |  %d names seen  |  display count %s  |  list requests/replies %d/%d"):format(
        s.complete and "complete display read" or s.count>0 and "partial" or "no rows observed",s.count,tostring(s.advertised or "?"),
        s.started and d.lastListRequests or 0,s.started and d.lastListReplies or 0))
    add("Members  "..names(s.members)..(s.truncated and " (first 1000 distinct names)" or ""))
    if s.started and (d.lastOwnerRequests or 0)>0 then add(("Owner lookup  %d requests, %d replies"):format(d.lastOwnerRequests,d.lastOwnerReplies)) end
    add("Relay candidates  "..(s.candidates or "awaiting scan").."  |  selected "..(s.selected or "none"))
    add("")
    local contacts={}
    for name,p in pairs(s.peers) do
        local line=name.."  |  BUY "..(p.send or "not queued")..((p.requests or 0)>1 and " ("..p.requests.." requests)" or "")
        line=line.."  |  reply "..(p.reply or p.wire or "none observed")
        if p.reply and p.wire then line=line.."  |  "..p.wire end
        if p.pages then line=line.."  |  "..p.pages end
        if p.outcome then line=line.."  |  "..p.outcome end
        contacts[#contacts+1]=line
    end
    table.sort(contacts)
    add("Contacts and replies"..(#contacts==0 and "  none" or ""))
    for _,line in ipairs(contacts) do add(line) end
    add("Buy book  "..(s.book or "none applied this visit"))
    local db=C.db and C.Ledger(false,c)
    if not s.book and db and db.directoryRevision and db.assignment then
        add("Previously saved book  "..db.assignment..", rev "..db.directoryRevision)
    end
    add("Current relay  "..(f.assigned or "none").."  |  waiting on "..(f.pending and f.pending.name or "none").."  |  backup "..(f.backup or "none"))
    if s.book then
        add("Listing publishers  "..s.origins)
        add("Active in book  "..s.active)
        add("Available in book  "..s.available)
    end
    if C.db then
        local active,available=C.LiveCounts(C.Entries())
        add(("Live listings now  %d Active, %d Available  |  Active map pins %s"):format(active,available,C.Filters().active and "on" or "off"))
    end
    local status=f.SearchTimeoutStatus()
    if status then add("Search  "..status) end
    if s.started and d.lastNativeError then add("Failed native call  "..d.lastNativeError) end
    if s.started and d.lastLookupDenial then add("Channel lookup  "..d.lastLookupDenial.." while joined. Switched to reading the channel display and pending replies.") end
    if #errors>0 then
        add(""); add("Recent channel errors (UTC)")
        for _,e in ipairs(errors) do add(e.at.."  "..e.key..(e.count>1 and " x"..e.count or "")) end
    end
    return table.concat(lines,"\n")
end

local function makePanel(f)
    local panel=CreateFrame("Frame",nil,f); panel:SetAllPoints(); panel:Hide()
    W.discoveryPanel=panel
    panel.heading=W.Label(panel,"Discovery checkpoints",24,-106,400,28)
    panel.retry=W.Button(panel,"Retry discovery",450,-95,165,function()
        panel.history=false; panel.edit:ClearFocus(); A.ListingFeed.RetryDiscovery(); panel.refresh()
    end)
    local scroll=CreateFrame("ScrollFrame",nil,panel,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",24,-143); scroll:SetSize(575,451)
    local edit=CreateFrame("EditBox",nil,scroll); panel.edit=edit
    edit:SetMultiLine(true); edit:SetAutoFocus(false); edit:SetFontObject(ChatFontNormal)
    edit:SetWidth(565); edit:SetHeight(451); scroll:SetScrollChild(edit)
    local measure=panel:CreateFontString(nil,"ARTWORK"); measure:SetFontObject(ChatFontNormal); measure:SetWidth(565); measure:Hide()
    function panel.refresh()
        local c=T.Context()
        if not D.Allowed(c) then D.Tab(f,false); return end
        if edit:HasFocus() then return end
        local report=panel.history and previous or D.Report(c)
        if report and report~=panel.rendered then
            panel.rendered=report; measure:SetText(report)
            edit:SetText(report); edit:SetHeight(math.max(451,measure:GetStringHeight()+20)); edit:SetCursorPosition(0)
        end
        panel.heading:SetText(panel.history and "Previous channel visit" or "Discovery checkpoints")
        panel.toggle:SetText(panel.history and "Current visit" or "Previous visit")
        if previous then panel.toggle:Enable() else panel.toggle:Disable() end
    end
    edit:SetScript("OnEscapePressed",function(self) self:ClearFocus(); panel.rendered=nil; panel.refresh() end)
    panel:HookScript("OnHide",function() edit:ClearFocus(); panel.history=false; panel.rendered=nil end)
    local elapsed=0
    panel:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=1 then elapsed=0; panel.refresh() end
    end)
    W.Button(panel,"Select all (Ctrl+C)",24,-618,180,function()
        edit:ClearFocus(); panel.refresh(); edit:SetFocus(); edit:HighlightText()
    end)
    panel.toggle=W.Button(panel,"Previous visit",218,-618,178,function()
        panel.history=not panel.history; edit:ClearFocus(); panel.refresh(); scroll:SetVerticalScroll(0)
    end)
    return panel
end
function D.Tab(f,open)
    local c=T.Context()
    D.Context(c)
    local allowed=D.Allowed(c)
    if allowed and not f.developerTab then
        f.settingsTab=W.Button(f,"Settings",348,-28,100,function() D.Tab(f,false); W.RefreshSettings() end)
        f.developerTab=W.Button(f,"Developer",456,-28,125,function() D.Tab(f,true) end)
    end
    if f.developerTab then f.developerTab:SetShown(allowed); f.settingsTab:SetShown(allowed) end
    open=open and allowed
    f.normal:SetShown(not open)
    if open then
        local panel=W.discoveryPanel or makePanel(f)
        panel:Show(); C.RefreshDemand(60); panel.refresh()
    elseif W.discoveryPanel then W.discoveryPanel:Hide() end
end
