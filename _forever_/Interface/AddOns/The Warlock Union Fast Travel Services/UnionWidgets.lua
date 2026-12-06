local addon,A = ...
local W={}
A.UnionUI=W
function W.RequestBell()
    -- BellTollHorde, native sound kit 6595. Never alter the player's sound settings.
    local play=type(PlaySound)=="function" and PlaySound or (C_Sound and C_Sound.PlaySound)
    if type(play)=="function" then pcall(play,6595,"Master") end
end
function W.PaidThanks()
    -- Orc Male Vocal 16 (Thank You), native sound kit 6364. Local audio only.
    local play=type(PlaySound)=="function" and PlaySound or (C_Sound and C_Sound.PlaySound)
    if type(play)=="function" then pcall(play,6364,"Master") end
end
function W.System(text)
    if not A.Customer or not A.Customer.IsVerbose() then return end
    local c=ChatTypeInfo and ChatTypeInfo.SYSTEM or {r=1,g=1,b=0}
    for line in (text.."\n"):gmatch("(.-)\n") do if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(line,c.r,c.g,c.b) end end
end
function W.RaidColor()
    return ChatTypeInfo and ChatTypeInfo.RAID_WARNING or {r=1,g=.28,b=0}
end
function W.StyleConfirmation(label,size)
    local slot=RaidWarningFrame and RaidWarningFrame.slot1 or RaidWarningFrameSlot1
    local file,_,flags=A.ForeverIdentity.Call(slot and slot.GetFont,slot)
    label:SetFont(type(file)=="string" and file or (STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"),size,type(flags)=="string" and flags~="" and flags or "OUTLINE")
    label:SetTextColor(.98,.81,.47) -- Match The Warlock Union header gold.
    label:SetShadowColor(0,0,0,1); label:SetShadowOffset(1,-1)
end
function W.ConfirmAlert()
    -- BoatDockingWarning / BoatDockedWarning, native sound kit 5495.
    local play=type(PlaySound)=="function" and PlaySound or (C_Sound and C_Sound.PlaySound)
    if type(play)=="function" then pcall(play,5495,"Master") end
    if type(RaidNotice_AddMessage)=="function" and RaidWarningFrame then
        pcall(RaidNotice_AddMessage,RaidWarningFrame,"PLEASE CONFIRM",W.RaidColor(),8)
    end
end
function W.Label(parent,text,x,y,w,h)
    local f=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    f:SetPoint("TOPLEFT",x,y); f:SetWidth(w or 400); if h then f:SetHeight(h) end
    f:SetJustifyH("LEFT"); f:SetJustifyV("TOP"); f:SetTextColor(.9,.86,.8); f:SetText(text); return f
end
local function font(f,size)
    f:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",size,"")
    f:SetShadowColor(0,0,0,.9); f:SetShadowOffset(1,-1)
end
local function fill(parent,layer,x,y,w,h,r,g,b,a)
    local t=parent:CreateTexture(nil,layer); t:SetPoint("TOPLEFT",x,y); t:SetSize(w,h); t:SetColorTexture(r,g,b,a or 1); return t
end
local function border(f,size)
    -- BackdropTemplate is used elsewhere in the Forever client. Retain a simple
    -- texture outline if a client does not expose the backdrop mixin.
    if type(f.SetBackdrop)=="function" then
        local ok=pcall(f.SetBackdrop,f,{edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=size})
        if ok and type(f.SetBackdropBorderColor)=="function" then f:SetBackdropBorderColor(.64,.47,.76,1); return end
    end
    local w,h=f:GetSize()
    fill(f,"BORDER",0,0,w,2,.52,.32,.68); fill(f,"BORDER",0,-h+2,w,2,.28,.19,.36)
    fill(f,"BORDER",0,0,2,h,.52,.32,.68); fill(f,"BORDER",w-2,0,2,h,.28,.19,.36)
end
function W.Skin(f,compact)
    local w,bodyHeight=f:GetSize(); local top=compact and 65 or 78
    local version=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
    version:SetPoint("BOTTOMRIGHT",-18,12); font(version,12)
    version:SetTextColor(.84,.79,.88); version:SetText(A.version and ("v"..A.version) or "")
    f.buildVersion=version

    local contact=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
    local bottom=compact and 32 or 12
    local reserved=compact and 0 or math.ceil(version:GetStringWidth() or 48)+16
    contact:SetPoint("BOTTOMLEFT",18,bottom); contact:SetWidth(w-36-reserved)
    contact:SetJustifyH("LEFT"); contact:SetWordWrap(true); font(contact,compact and 14 or 15)
    contact:SetTextColor(1,.83,.43)
    contact:SetText("Looking for more warlocks on the companion summoner addon -- join the union discord at cohortgaming.com")
    f.contact=contact
    local footerHeight=bottom+math.max(18,math.ceil(contact:GetStringHeight()))+10
    f:SetHeight(bodyHeight+footerHeight)
    local bg=f:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(.035,.023,.055,.99)
    for j=0,23 do
        local shade=1-j/24
        fill(f,"BACKGROUND",9,-9-j*(top-10)/24,w-18,(top-10)/24+1,.05+.065*shade,.025+.022*shade,.08+.10*shade)
    end
    fill(f,"BACKGROUND",10,-bodyHeight,w-20,footerHeight-8,.11,.065,.15)
    border(f,compact and 20 or 28)
    fill(f,"BORDER",18,-top,w-36,1,.39,.24,.49)
    fill(f,"BORDER",18,-bodyHeight,w-36,1,.49,.34,.53)
    -- A low-contrast light travels along the header rule, never over body text.
    -- The child owns its own callback so it cannot replace request timers.
    local fx=CreateFrame("Frame",nil,f); fx:SetAllPoints(); fx:EnableMouse(false); f.shimmer=fx
    local beam=fill(fx,"ARTWORK",18,-top-1,64,3,.47,.87,.44,.12); fx.beam=beam
    local core=fill(fx,"ARTWORK",38,-top,24,1,.84,.96,.67,.2); fx.core=core
    local elapsed,accum=0,0
    local function update(_,dt)
        elapsed=(elapsed+dt)%8; accum=accum+dt; if accum<1/30 then return end; accum=0
        local phase=elapsed/8; local alpha=math.sin(phase*math.pi)^2
        local x=18+(w-100)*phase
        beam:ClearAllPoints(); beam:SetPoint("TOPLEFT",x,-top-1); beam:SetAlpha(alpha*.6)
        core:ClearAllPoints(); core:SetPoint("TOPLEFT",x+20,-top); core:SetAlpha(alpha*.8)
    end
    f:HookScript("OnShow",function() elapsed=0; accum=0; beam:SetAlpha(0); core:SetAlpha(0); fx:SetScript("OnUpdate",update) end)
    f:HookScript("OnHide",function() fx:SetScript("OnUpdate",nil); beam:SetAlpha(0); core:SetAlpha(0) end)
end
function W.Button(parent,text,x,y,w,fn)
    local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
    b:SetPoint("TOPLEFT",x,y); b:SetSize(w or 100,30)
    local bg=b:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(.16,.075,.22,.97)
    border(b,12)
    local label=b:CreateFontString(nil,"OVERLAY","GameFontNormal"); label:SetPoint("CENTER"); label:SetWidth((w or 100)-12)
    label:SetTextColor(.98,.82,.51); b:SetFontString(label); b:SetText(text)
    local glow=b:CreateTexture(nil,"HIGHLIGHT"); glow:SetAllPoints(); glow:SetColorTexture(.45,.25,.65,.24)
    b:SetHighlightTexture(glow)
    b:SetScript("OnClick",function() local ok,err=pcall(fn); if not ok then W.System("Fast Travel action unavailable; check diagnostics.") end end)
    return b
end
function W.Edit(parent,value,x,y,w)
    local e=CreateFrame("EditBox",nil,parent,"InputBoxTemplate")
    e:SetSize(w or 80,26); e:SetPoint("TOPLEFT",x,y); e:SetAutoFocus(false); e:SetMaxLetters(12); e:SetText(value or "")
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end); return e
end
function W.Window(title,w,h,name)
    -- The provider desk and its nested rows use DIALOG. A separate popup layer
    -- keeps both the dialog and its mouse input above those controls.
    local f=CreateFrame("Frame",name,UIParent,"BackdropTemplate"); f:SetSize(w,h); f:SetPoint("CENTER"); f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true); f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    local moving=false
    local function stop(self) if moving then self:StopMovingOrSizing(); moving=false end end
    f:SetScript("OnShow",function(self) self:Raise() end)
    f:SetScript("OnDragStart",function(self) self:Raise(); self:StartMoving(); moving=true end)
    f:SetScript("OnDragStop",stop); f:HookScript("OnHide",stop)
    W.Skin(f)
    local crest=f:CreateTexture(nil,"ARTWORK"); crest:SetPoint("TOPLEFT",20,-18); crest:SetSize(44,44)
    crest:SetTexture("Interface\\Icons\\Spell_Shadow_Twilight"); crest:SetTexCoord(.07,.93,.07,.93)
    local mask=f:CreateMaskTexture(); mask:SetAllPoints(crest); mask:SetTexture("Interface\\AddOns\\"..addon.."\\Media\\CircleMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE"); crest:AddMaskTexture(mask)
    local ring=f:CreateTexture(nil,"OVERLAY"); ring:SetPoint("TOPLEFT",17,-15); ring:SetSize(50,50)
    ring:SetTexture("Interface\\AddOns\\"..addon.."\\Media\\SummonRing"); ring:SetVertexColor(.8,.42,1,.85)
    f.title=W.Label(f,"The Warlock Union",80,-17,w-133,29); font(f.title,24); f.title:SetTextColor(.98,.81,.47)
    local subtitle=(title=="The Warlock Union" or title=="The Warlock Union Fast Travel Services") and "FAST TRAVEL SERVICES" or title
    f.subtitle=W.Label(f,subtitle,81,-49,w-133,20); font(f.subtitle,12); f.subtitle:SetTextColor(.69,.57,.81)
    if name then
        UISpecialFrames=UISpecialFrames or {}
        local registered=false
        for _,existing in ipairs(UISpecialFrames) do if existing==name then registered=true; break end end
        if not registered then table.insert(UISpecialFrames,name) end
    end
    f:Hide()
    return f
end
function W.Message(text)
    if not W.message then
        local f=W.Window("The Warlock Union",500,315); W.message=f
        f.text=W.Label(f,"",24,-98,452,158)
        W.Button(f,"Close",175,-268,150,function() f:Hide() end)
        W.Button(f,"X",456,-15,28,function() f:Hide() end)
    end
    W.message.text:SetText(text); W.message:Show()
end
function W.Doctor()
    local I=A.ForeverIdentity; local o=I.Observe(); local lines={"TWUFTS local diagnostics "..(A.version or "unavailable"),
        "Contains character names and local service status. Review before sharing.",
        "No automatic export. API acceptance is not proof of delivery.",
        "","Identity observations (local only):"}
    for _,k in ipairs({"version","build","interface","region","faction","pvp","rp","hc","unitA","unitB","fullA","fullB"}) do
        local v=o[k]; lines[#lines+1]=k.." ["..type(v).."] = "..(type(v)=="string" and string.format("%q",v) or tostring(v))
    end
    local ctx,reason=I.Resolve(); lines[#lines+1]=ctx and ("Selected "..ctx.key.."; "..ctx.me) or ("Communication disabled: "..reason)
    if A.ListingFeed then for _,line in ipairs(A.ListingFeed.RelayReport()) do lines[#lines+1]=line end end
    lines[#lines+1]=""; lines[#lines+1]="Service discovery (local only):"
    for _,line in ipairs(A.UnionTransport.Report()) do lines[#lines+1]=line end
    local request=A.Customer.Active()
    lines[#lines+1]=""; lines[#lines+1]="Request state="..(request and request.state or "none")
    lines[#lines+1]="Confirmed request timeout="..A.UnionProtocol.confirmedTimeout.."s; remaining="..(request and request.state=="confirmed" and (math.max(0,(request.confirmedAt or request.started)+A.UnionProtocol.confirmedTimeout-time()).."s") or "not waiting")
    if not W.doctor then
        local f=W.Window("Service diagnostics - Ctrl+C to copy",720,560); W.doctor=f
        W.Label(f,"Press Ctrl+C, then paste the report. It includes character names and local service status.",24,-96,670,32)
        local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate"); f.scroll=scroll
        scroll:SetPoint("TOPLEFT",24,-135); scroll:SetSize(655,360)
        local e=CreateFrame("EditBox",nil,scroll); f.edit=e; e:SetMultiLine(true); e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal)
        e:SetWidth(635); e:SetHeight(900); e:SetMaxLetters(20000); scroll:SetScrollChild(e)
        e:SetScript("OnEscapePressed",function() f:Hide() end)
        f:HookScript("OnHide",function() e:ClearFocus() end)
        W.Button(f,"Select all (Ctrl+C)",24,-513,220,function() e:SetFocus(); e:HighlightText() end)
        W.Button(f,"Close",570,-513,120,function() f:Hide() end)
    end
    W.doctor.edit:SetText(table.concat(lines,"\n")); W.doctor.edit:SetHeight(math.max(360,(#lines+5)*18))
    W.doctor:Show(); W.doctor.scroll:SetVerticalScroll(0); W.doctor.edit:SetFocus(); W.doctor.edit:HighlightText()
end
