local ADDON, I = ...
ForeverIRS = I
local frame=CreateFrame("Frame")
I.events=frame
I.nextRequest=0
I.externalUntil=0
I.serial=0
local function now() return GetTime() end
function I.build()
    local version,build=GetBuildInfo()
    return tostring(version or "unknown").."."..tostring(build or "unknown")
end
function I.supported()
    local version=GetBuildInfo()
    return type(version)=="string" and version:match("^1%.60%.")~=nil
end
function I.installAchievementGuard()
    local comparison=AchievementFrameComparison
    if not I.supported() or not comparison or I.achievementGuardFrame==comparison then return end
    -- Blizzard subscribes on load even while hidden. An unrelated inspection
    -- then sends the normal "summary" category into a numeric-category API.
    -- Keep its scripts intact; only its readiness subscription follows visibility.
    local function sync(self)
        if self:IsVisible() then self:RegisterEvent("INSPECT_ACHIEVEMENT_READY")
        else self:UnregisterEvent("INSPECT_ACHIEVEMENT_READY") end
    end
    comparison:HookScript("OnShow",sync)
    comparison:HookScript("OnHide",sync)
    I.achievementGuardFrame=comparison
    sync(comparison)
end
function I.say(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd36aForever IRS:|r "..message)
end
function I.update(message)
    if message then I.status=message end
    if I.Render then I.Render() end
end
function I.release()
    if I.ownsComparison then
        I.ownsComparison=false
        if type(ClearAchievementComparisonUnit)=="function" then
            I.internal=true;pcall(ClearAchievementComparisonUnit);I.internal=false
        end
    end
end
function I.cancel(message,release)
    I.pending=nil;I.serial=I.serial+1
    if release~=false then I.release() end
    if message then I.update(message) end
end
function I.subject(unit)
    if not UnitExists(unit) or not UnitIsPlayer(unit) then return nil end
    local guid=UnitGUID(unit);if not guid then return nil end
    -- Forever names a character by first name and surname ("Ada Brightwood"), and
    -- UnitFullName returns those two, not a name and a realm. Read the name whole.
    local first,second=UnitFullName(unit)
    local name=type(GetUnitName)=="function" and GetUnitName(unit,true) or nil
    if type(name)~="string" or name=="" or (not name:find(" ",1,true) and second and second~="" and I.supported()) then
        name=(second and second~="" and I.supported()) and (first.." "..second) or first
    end
    local realm=I.supported() and "" or (second or GetRealmName() or "")
    local class,classFile=UnitClass(unit)
    local race=type(UnitRace)=="function" and UnitRace(unit) or nil
    local faction=type(UnitFactionGroup)=="function" and UnitFactionGroup(unit) or nil
    return {guid=guid,name=name or "Unknown",realm=realm,class=class or "",classFile=classFile,
        race=race,faction=(faction=="Horde" or faction=="Alliance") and faction or nil,level=UnitLevel(unit),guild=GetGuildInfo(unit)}
end
function I.finish(snapshot)
    I.pending=nil;I.release()
    if (snapshot.answered or snapshot.available)>0 then
        I.snapshot=snapshot;I.save(snapshot);I.update("")
    else
        I.snapshot=nil
        I.update("The game sent no statistics. Try Refresh; /irs status shows what the client supports.")
    end
end
-- Your own sheet is saved quietly at login and logout, so "since last time" works
-- without opening the window. Never in combat or instances, where values are hidden.
function I.captureSelf()
    if not I.db or I.sessionOnly or InCombatLockdown() or not I.supported() then return false end
    if type(IsInInstance)=="function" and IsInInstance() then return false end
    local subject=I.subject("player");if not subject then return false end
    local snapshot=I.read(subject,true)
    if snapshot.available==0 or snapshot.answered<#I.fields*0.8 then return false end
    return I.save(snapshot)
end
local function failCheck(message)
    I.update(message)
end
local function pendingStatus()
    local p=I.pending
    if not p then return end
    if p.queuedUntil then
        I.update("Inspection cooldown · target loads automatically in "..math.max(0,math.ceil(p.queuedUntil-now())).."s.")
    else I.update("Reading "..I.text(p.subject.name).."'s statistics…") end
end
local function startInspection()
    local p=I.pending
    if not p then return end
    -- A queued click has not acquired the shared comparison slot. Recheck the
    -- unit and client state when dispatching, rather than trusting old checks.
    if UnitGUID(p.unit)~=p.guid then I.cancel("Target changed. Click Target for a new snapshot.");return end
    if InCombatLockdown() then I.cancel("Leave combat, then click Refresh to read statistics.");return end
    if type(SetAchievementComparisonUnit)~="function" or type(GetComparisonStatistic)~="function" or not I.comparisonHooks then
        I.cancel("This client does not expose the comparison API required to read another player's statistics.");return
    end
    if type(CanInspect)~="function" or not CanInspect(p.unit,false) then I.cancel("This player is not inspectable right now. Move closer and click Refresh.");return end
    if AchievementFrame and AchievementFrame:IsShown() and AchievementFrame.isComparison then
        I.cancel("Close the achievement comparison window first, then click Refresh.");return
    end
    local readyAt=math.max(I.nextRequest,I.externalUntil)
    if readyAt>now() then
        p.queuedUntil=readyAt;pendingStatus();return
    end
    p.queuedUntil=nil;p.started=now();p.deadline=now()+15
    I.nextRequest=now()+5
    I.ownsComparison=true;I.internal=true
    local ok,result=pcall(SetAchievementComparisonUnit,p.unit)
    I.internal=false
    if not ok or result==false then I.cancel("Statistics request was unavailable. Try again when this player is nearby.");return end
    -- A successful Lua call is not proof that the server accepted the request.
    pendingStatus()
end
function I.audit(unit,origin)
    if not I.db then I.initialize() end
    I.installAchievementGuard()
    origin=origin or "command"
    I.directoryMode=false;I.savedView=false;if I.tab==I.CHARACTERS_TAB then I.tab=1 end
    if I.pending and I.pending.unit==unit and I.pending.guid==UnitGUID(unit) then
        -- An explicit button/command takes over an auto-opened Inspect panel,
        -- even when it can reuse the same in-flight request.
        I.origin=origin
        if I.Show then I.Show(origin) end
        if I.pending.queuedUntil and now()>=I.pending.queuedUntil then startInspection()
        else pendingStatus() end
        return
    end
    I.cancel(nil)
    I.origin=origin;I.unit=unit;I.snapshot=nil;I.subjectInfo=I.subject(unit)
    if I.Show then I.Show(origin) end
    if not I.supported() then failCheck("This version supports WoW Forever (1.60.x). Other clients are not verified.");return end
    if not I.subjectInfo then failCheck("Target a nearby player first. Use Me to see your own sheet.");return end
    if InCombatLockdown() then failCheck("Leave combat, then click Refresh to read statistics.");return end
    if UnitIsUnit(unit,"player") then I.finish(I.read(I.subjectInfo,true));return end
    I.pending={guid=I.subjectInfo.guid,unit=unit,subject=I.subjectInfo}
    startInspection()
end
-- /irs demo: your own numbers under a made-up name and guild, for screenshots.
-- Never saved; the portrait falls back to the class crest; gains still compare
-- against your real history.
I.DEMO_NAMES={"Ada Brightwood","Borin Stoutmantle","Elara Dawnwhisper","Grimbold Ashenforge","Tamsin Thornbury",
    "Kael Duskwalker","Mira Copperkettle","Thane Hollowfield"}
I.DEMO_GUILDS={"The Coin Council","Hogger's Bane","Lords of the Loot","Stormwind Night Shift","The Mudsprocket Irregulars"}
function I.demo()
    if not I.db then I.initialize() end
    if InCombatLockdown() then I.say("Leave combat first.");return end
    local me=I.subject("player");if not me then return end
    local s=I.read(me,true)
    I.demoIndex=(I.demoIndex or math.random(0,#I.DEMO_NAMES-1))+1
    s.name=I.DEMO_NAMES[(I.demoIndex-1)%#I.DEMO_NAMES+1]
    s.guild=I.DEMO_GUILDS[(I.demoIndex-1)%#I.DEMO_GUILDS+1]
    s.realm="";s.demoOf=s.guid;s.guid="Player-0-DEMO";s.demo=true
    I.cancel(nil);I.origin="demo";I.unit=nil;I.subjectInfo=nil;I.snapshot=s
    I.directoryMode=false;I.savedView=true;I.status=""
    if I.tab==I.CHARACTERS_TAB then I.tab=1 end
    I.Show("demo")
    I.say("Demo sheet: your numbers as "..s.name.." <"..s.guild..">. Nothing is saved. /irs me to go back.")
end
function I.OpenDirectory()
    if not I.db then I.initialize() end
    I.cancel(nil);I.origin="directory";I.directoryMode=true
    I.status="";I.tab=I.CHARACTERS_TAB
    I.Show("directory")
end
function I.OpenSaved(guid)
    local history=I.history(guid);local snapshot=history[#history]
    if not snapshot then I.update("No saved snapshot exists for this character.");return false end
    I.cancel(nil);I.origin="saved";I.unit=nil;I.snapshot=snapshot;I.subjectInfo=nil
    I.directoryMode=false;I.savedView=true
    I.status="";I.tab=1
    I.Show("saved");return true
end
function I.Refresh()
    if I.directoryMode then I.Render();return end
    if I.snapshot and I.snapshot.demo then I.demo();return end
    if I.savedView and I.snapshot then
        for _,unit in ipairs({"player","target"}) do
            if UnitGUID(unit)==I.snapshot.guid then I.audit(unit);return end
        end
        I.update("Target this character and stand nearby to refresh their sheet.")
        return
    end
    I.audit(I.unit or "player",I.origin)
end
function I.installComparisonHooks()
    if I.comparisonHooks or type(hooksecurefunc)~="function" or type(SetAchievementComparisonUnit)~="function" or type(ClearAchievementComparisonUnit)~="function" then return end
    local function displaced()
        if I.internal then return end
        I.ownsComparison=false;I.externalUntil=now()+5
        if I.pending then I.cancel("Another addon changed the comparison request. Click Refresh to try again.",false) end
    end
    if not I.setHook then I.setHook=pcall(hooksecurefunc,"SetAchievementComparisonUnit",displaced) end
    if not I.clearHook then I.clearHook=pcall(hooksecurefunc,"ClearAchievementComparisonUnit",displaced) end
    I.comparisonHooks=I.setHook and I.clearHook
end
function I.inspectHook()
    if not InspectFrame or I.hookedInspect or InCombatLockdown() then return end
    I.hookedInspect=true
    InspectFrame:HookScript("OnShow",function(self)
        if I.db and I.db.autoInspect and self.unit then I.audit(self.unit,"inspect") end
    end)
    InspectFrame:HookScript("OnHide",function()
        if I.origin=="inspect" then I.cancel(nil);if I.window then I.window:Hide() end end
    end)
    local b=CreateFrame("Button",nil,InspectFrame,"UIPanelButtonTemplate")
    b:SetSize(68,22);b:SetPoint("TOPRIGHT",InspectFrame,"BOTTOMRIGHT",-18,0);b:SetText("Stats")
    b:SetScript("OnClick",function()if InspectFrame.unit then I.audit(InspectFrame.unit,"inspect") end end)
    I.inspectButton=b
end
function I.diagnostics()
    local status=I.sourceStatus()
    I.say("Addon "..I.VERSION.." · client "..status.client..(status.checked and " (statistics checked)" or " (new build: statistics not checked yet)"))
    for _,name in ipairs({"GetStatistic","GetComparisonStatistic","SetAchievementComparisonUnit","ClearAchievementComparisonUnit"}) do I.say(name..": "..type(_G[name])) end
    I.say(I.pending and ((I.pending.queuedUntil and "Queued: " or "Reading: ")..I.text(I.pending.subject.name)) or "No request in flight.")
end
function I.command(text)
    text=(text or ""):lower():match("^%s*(.-)%s*$")
    if text=="me" or text=="self" then I.audit("player")
    elseif text=="" then I.audit(UnitExists("target") and UnitIsPlayer("target") and "target" or "player")
    elseif text=="target" then I.audit("target")
    elseif text=="refresh" then I.Refresh()
    elseif text=="demo" or text=="test" then I.demo()
    elseif text=="history" or text=="list" or text=="characters" then I.OpenDirectory()
    elseif text=="status" then I.diagnostics()
    elseif text=="night" or text=="dusk" or text=="theme" then
        I.db.theme=text=="theme" and (I.db.theme=="night" and "dusk" or "night") or text
        if I.Render then I.Render() end
        I.say("Sky: "..I.db.theme)
    elseif text=="compare" then I.db.compare=not I.db.compare;I.db.compareChosen=true;if I.Render then I.Render() end
        I.say("Compare with me: "..(I.db.compare and "on" or "off"))
    elseif text=="close" then if I.window then I.window:Hide() end
    elseif text=="auto on" or text=="auto off" then I.db.autoInspect=text=="auto on";I.say("Open beside Inspect: "..(I.db.autoInspect and "on" or "off"))
    elseif text=="reset" then I.db.position=nil;if I.window then I.window:ClearAllPoints();I.window:SetPoint("CENTER") end
    elseif text:match("^scale") then
        local value=text:match("^scale%s*(.-)$")
        if value=="reset" then I.db.scale=nil
        elseif I.validScale(tonumber(value)) then I.db.scale=tonumber(value)
        elseif value~="" then I.say("Choose a window scale from 0.6 to 1.6, or /irs scale reset.");return end
        if I.FitWindows then I.FitWindows() end
        I.say("Window scale: "..string.format("%.2f",I.db.scale or I.DEFAULT_SCALE)..(I.db.scale and "" or " (default)"))
    else I.say("/irs [me|target|characters|demo|refresh|close] · /irs compare · /irs dusk|night · /irs auto on|off · /irs scale 0.6-1.6|reset · /irs reset · /irs status") end
end
frame:SetScript("OnEvent",function(_,event,arg)
    if event=="ADDON_LOADED" then
        if arg==ADDON then
            I.initialize();I.installComparisonHooks()
            SLASH_FOREVERIRS1="/irs";SLASH_FOREVERIRS2="/foreverirs";SlashCmdList.FOREVERIRS=I.command
        end
        I.installAchievementGuard();I.inspectHook()
    elseif event=="PLAYER_LOGIN" or event=="PLAYER_REGEN_ENABLED" then I.installComparisonHooks();I.installAchievementGuard();I.inspectHook()
        if event=="PLAYER_LOGIN" then I.selfCaptureAt=now()+5 end
    elseif event=="INSPECT_ACHIEVEMENT_READY" then
        local p=I.pending
        -- Late responses from a cancelled request must not fulfill an unsent
        -- queued request, even when both concern the same player's GUID.
        if not p or p.queuedUntil or p.guid~=arg then return end
        if now()>p.deadline then I.cancel("Statistics response arrived too late. Click Refresh to request a new snapshot.");return end
        if UnitGUID(p.unit)~=p.guid then I.cancel("The selected player changed. Click Target to inspect your current selection.");return end
        if InCombatLockdown() then I.cancel("Combat interrupted the request. Leave combat and click Refresh.");return end
        I.finish(I.read(p.subject,false))
    elseif event=="PLAYER_TARGET_CHANGED" then
        if I.pending and I.pending.unit=="target" and UnitGUID("target")~=I.pending.guid then I.cancel("Target changed. Click Target for a new snapshot.") end
    elseif event=="PLAYER_LOGOUT" then I.cancel(nil);pcall(I.captureSelf) end
    if (event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED") and I.FitWindows then I.FitWindows() end
end)
for _,event in ipairs({"ADDON_LOADED","PLAYER_LOGIN","PLAYER_REGEN_ENABLED","INSPECT_ACHIEVEMENT_READY","PLAYER_TARGET_CHANGED","PLAYER_LOGOUT","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do frame:RegisterEvent(event) end
local tick=0
frame:SetScript("OnUpdate",function(_,elapsed)
    tick=tick+elapsed;if tick<1 then return end;tick=0
    if I.selfCaptureAt and now()>=I.selfCaptureAt then I.selfCaptureAt=nil;pcall(I.captureSelf) end
    if I.pending then
        if I.pending.queuedUntil then
            if now()>=I.pending.queuedUntil then startInspection() else pendingStatus() end
        elseif now()>=I.pending.deadline then I.cancel("No reply after 15s. Move closer and click Refresh; no automatic retry was sent.")
        else pendingStatus() end
    elseif I.window and I.window:IsShown() and I.RefreshAge then I.RefreshAge() end
end)
