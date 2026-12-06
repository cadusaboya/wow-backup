local _,A=...
local W,C,P=A.UnionUI,A.Customer,A.UnionProtocol
local function searchStatus()
    if A.RelayChannel.Initializing() then return "Wait for initialization" end
    local feed=A.ListingFeed
    if feed.SearchPaused() then return feed.SearchTimeoutStatus() end
    if feed.Searching() then return "Searching for active warlocks..." end
end
function W.RefreshHomeSearch()
    local f=W.home
    if not f or not f:IsShown() or not f.listingDetails then return end
    local status=searchStatus() or "Summon listings"
    if status~=f.listingStatus then
        f.status:SetText(status..f.listingDetails)
        f.listingStatus=status
    end
end
function W.Open()
    if not W.home then
        local f=W.Window("The Warlock Union Fast Travel Services",560,445); W.home=f
        f.status=W.Label(f,"",24,-98,512,175)
        W.Button(f,"Settings / purchases",24,-285,220,W.Settings)
        W.Button(f,"Open world map",24,-388,170,function() if type(ToggleWorldMap)=="function" then ToggleWorldMap() end end)
        W.Button(f,"Refresh",204,-388,110,function() C.Poll(true,true); W.Refresh() end)
        W.Button(f,"Diagnostics",324,-388,120,W.Doctor)
        W.Button(f,"X",516,-15,28,function() f:Hide() end)
        f.cancel=W.Button(f,"Cancel request",365,-332,170,function() C.UserCancel(); W.Refresh() end)
    end
    if W.home:IsShown() then W.home:Hide() else W.home:Show(); C.RefreshDemand(60); W.Refresh() end
end
function W.Refresh()
    local r=C.Active(); local timeout=C.Timeout(); local ctx,reason=A.UnionTransport.Context()
    local canCancel=C.CanCancel()
    if W.home and W.home:IsShown() then
        W.home.listingDetails=nil; W.home.listingStatus=nil
        local text=ctx and "Open your world map and click a purple summon icon. Nearby providers share one icon. You will confirm the price before joining a party." or (reason or C.error or "Service unavailable.")
        if r then text=C.RequestStatus() or (text.."\n\nRequest: "..r.state)
        elseif timeout then text=C.TimeoutStatus()
        elseif ctx and C.db then
            if C.lastNotice then text=text.."\n\n"..C.lastNotice end
            local active,available=C.LiveCounts(C.Entries())
            W.home.listingDetails=("  |  %d Active, %d Available\n\n"):format(active,available)..text
        end
        if W.home.listingDetails then W.RefreshHomeSearch() else W.home.status:SetText(text) end
        W.home.cancel:SetShown(r~=nil and canCancel)
    end
    if timeout or (r and (r.state=="requested" or r.state=="quote" or r.state=="confirming")) then
        if not W.request then
            local f=W.Window("The Warlock Union",590,480); W.request=f
            f.text=W.Label(f,"",26,-100,538,272)
            f.update=W.Label(f,"",26,-326,538,62); f.update:SetTextColor(.98,.81,.47)
            f.attention=W.Label(f,"PLEASE CONFIRM",26,-98,538,36); f.attention:Hide()
            f.timer=W.Label(f,"",26,-390,538,38); f.timer:SetTextColor(.72,.9,.55)
            f.confirm=W.Button(f,"Confirm",26,-433,255,function() C.Confirm() end)
            f.retry=W.Button(f,"Send another request",26,-433,255,function() C.RetryTimedOut() end)
            f.cancel=W.Button(f,"Cancel",309,-433,255,function() C.UserCancel() end)
            f.close=W.Button(f,"X",546,-15,28,function() C.UserCancel() end)
            -- This frame is never registered in UISpecialFrames. Escape is eaten,
            -- while X and Cancel both invoke exactly the same cancellation path.
            f:EnableKeyboard(true); f:SetPropagateKeyboardInput(true)
            f:SetScript("OnKeyDown",function(self,key)
                if key=="ESCAPE" and W.summons and W.summons:IsShown() then W.summons:Hide() end
                self:SetPropagateKeyboardInput(key~="ESCAPE")
            end)
        end
        local f=W.request
        local allowRetry=false
        local quote=r and r.state=="quote"
        f.attention:SetShown(quote==true)
        f.text:ClearAllPoints(); f.text:SetPoint("TOPLEFT",26,quote and -148 or -100); f.text:SetHeight(quote and 224 or 272)
        f.timer:SetText(""); f.timer:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",13,""); f.timer:SetTextColor(.72,.9,.55)
        f.text:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",13,"")
        f.text:SetTextColor(.9,.86,.8)
        if quote then W.StyleConfirmation(f.attention,28); W.StyleConfirmation(f.text,20); W.StyleConfirmation(f.timer,16) end
        if timeout then
            local text; text,allowRetry=C.TimeoutStatus(); f.text:SetText(text)
            local record=C.TimeoutRecord(timeout.location,false)
            if record and allowRetry then
                local seconds=math.max(0,record.untilAt-time())
                f.timer:SetText(string.format("Retry window: %dm %02ds remaining",math.floor(seconds/60),seconds%60))
            end
        elseif r.state=="requested" then f.text:SetText(C.RequestStatus())
        elseif r.state=="confirming" then f.text:SetText("Confirming your summons. Please wait.")
        else
            local amount=P.Fare(r.price,C.Tips(r.subject))
            f.text:SetText(r.subject.." will be your Warlock today!\n\nThe price for the summon is "..amount..".\n\nIf you accept this price, and you're ready for a summon right now, then click confirm.")
            f.timer:SetText("You must confirm within "..math.max(0,math.ceil((r.deadline or GetTime())-GetTime())).." seconds or this transaction will expire.")
        end
        local update,critical
        if A.UnionControl then update,critical=A.UnionControl.UpdateNotice() end
        f.update:SetText(update or ""); f.update:SetShown(update~=nil)
        if update then f.text:SetHeight(quote and 170 or 215); if quote then W.StyleConfirmation(f.text,18) end end
        if critical then f.text:SetText("") end
        if critical then f.confirm:Disable() else f.confirm:Enable() end
        f.confirm:SetShown(r~=nil and r.state=="quote"); f.retry:SetShown(timeout~=nil and allowRetry)
        f.cancel:SetText(timeout and "Close" or "Cancel"); f.cancel:SetShown(canCancel); f.close:SetShown(canCancel); f:Show()
    elseif W.request then W.request:Hide() end
    if W.RefreshSettings then W.RefreshSettings() end
    if A.UnionMap then A.UnionMap.Refresh() end
end

function W.Settings(developer)
    if not W.settings then
        local f=W.Window("Settings and purchases",650,665); W.settings=f
        local normal=CreateFrame("Frame",nil,f); f.normal=normal; normal:SetAllPoints()
        f.summary=W.Label(normal,"",24,-98,600,65)
        f.scroll=CreateFrame("ScrollFrame",nil,normal,"UIPanelScrollFrameTemplate"); f.scroll:SetPoint("TOPLEFT",24,-173); f.scroll:SetSize(590,310)
        f.content=CreateFrame("Frame",nil,f.scroll); f.content:SetSize(565,310); f.scroll:SetScrollChild(f.content)
        f.history=W.Label(f.content,"",0,0,560,310)
        local function slider(label,x,minimum,maximum,suffix,field)
            W.Label(normal,label,x,-502,270)
            local s=CreateFrame("Slider",nil,normal,"OptionsSliderTemplate")
            s:SetPoint("TOPLEFT",x,-530); s:SetSize(225,18); s:SetMinMaxValues(minimum,maximum); s:SetValueStep(1)
            if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
            if s.Low then s.Low:SetText(tostring(minimum)) end
            if s.High then s.High:SetText(tostring(maximum)) end
            s.valueLabel=W.Label(normal,"",x+235,-528,55)
            s:SetScript("OnValueChanged",function(self,value)
                if type(value)~="number" or value~=value then return end
                local rounded=math.max(minimum,math.min(maximum,math.floor(value+.5)))
                self.valueLabel:SetText(rounded..suffix)
                if f.settingAppearance then return end
                f.settingAppearance=true; self:SetValue(rounded); f.settingAppearance=false
                local appearance=C.Appearance()
                local size=field=="size" and rounded or appearance.mapIconSize
                local opacity=field=="opacity" and rounded or math.floor(appearance.mapIconOpacity*100+.5)
                C.SaveAppearance(size,opacity)
            end)
            return s
        end
        f.size=slider("Map icon size",24,6,40," px","size")
        f.opacity=slider("Opacity",335,20,100,"%","opacity")
        f.hideMinimap=CreateFrame("CheckButton",nil,normal,"UICheckButtonTemplate")
        f.hideMinimap:SetSize(25,25); f.hideMinimap:SetPoint("TOPLEFT",24,-571)
        W.Label(normal,"Hide minimap icon",54,-576,300)
        f.hideMinimap:SetScript("OnClick",function(self)
            C.SetMinimapHidden(self:GetChecked()==true); W.Minimap()
        end)
        W.Label(normal,"Changes save automatically.",24,-623,350)
        W.Button(f,"Close",425,-618,190,function() f:Hide() end)
        W.Button(f,"X",606,-15,28,function() f:Hide() end)
    end
    local appearance=C.Appearance(); local f=W.settings; f.settingAppearance=true
    f.size:SetValue(appearance.mapIconSize); f.opacity:SetValue(math.floor(appearance.mapIconOpacity*100+.5))
    f.size.valueLabel:SetText(appearance.mapIconSize.." px"); f.opacity.valueLabel:SetText(math.floor(appearance.mapIconOpacity*100+.5).."%")
    f.settingAppearance=false
    if A.DiscoveryDiagnostics then A.DiscoveryDiagnostics.Tab(f,developer==true) end
    W.settings:Show(); W.RefreshSettings()
end
function W.RefreshSettings()
    local f=W.settings; if not f or not f:IsShown() or not f.normal:IsShown() then return end
    f.hideMinimap:SetChecked(C.MinimapHidden())
    local rows=C.Purchases()
    f.summary:SetText("Summons bought: "..#rows)
    local lines={}
    for _,r in ipairs(rows) do lines[#lines+1]=date("%Y-%m-%d %H:%M",r.paidAt).."  | Paid "..P.Money(r.receivedCopper).."\n"..r.subject.."  | "..A.UnionMap.Place(r.location).."\n" end
    f.history:SetText(#lines>0 and table.concat(lines,"\n") or "Paid summons will appear here when your provider marks payment received.")
    local height=math.max(310,f.history:GetStringHeight()+20); f.history:SetHeight(height); f.content:SetHeight(height)
end
function W.SummonerStatusTooltip(row)
    local record=row.record
    local text=record and A.UnionMap.StatusDescription(record.mode)
    if not text or not row:IsShown() or not W.summons:IsShown() then GameTooltip:Hide(); return end
    GameTooltip:SetOwner(row.statusHover,"ANCHOR_RIGHT")
    GameTooltip:SetText(record.mode=="active" and "Active" or "Available")
    GameTooltip:AddLine(text,1,1,1,true); GameTooltip:Show()
end
function W.SummonsAvailable()
    if not W.summons then
        local f=W.Window("Summons Available",820,565,"TWUFTSSummonsAvailableFrame"); W.summons=f; f.page=1; f.rows={}
        f.summary=W.Label(f,"",24,-100,770,20)
        local function rule(x,y,w,h)
            local t=f:CreateTexture(nil,"BORDER"); t:SetPoint("TOPLEFT",x,y); t:SetSize(w,h); t:SetColorTexture(.3,.2,.38,.8)
        end
        local columns={{"Region",28,225},{"X,Y",267,88},{"Price Range",371,124},{"Status",507,115},{"Request Summon",642,150}}
        for _,column in ipairs(columns) do
            local label=W.Label(f,column[1],column[2],-134,column[3],20); label:SetTextColor(.98,.81,.47)
        end
        rule(22,-158,776,1); rule(22,-484,776,1)
        for _,x in ipairs({22,257,361,497,632,798}) do rule(x,-130,1,354) end
        for i=1,8 do
            local row=CreateFrame("Frame",nil,f); f.rows[i]=row; row:SetPoint("TOPLEFT",22,-164-(i-1)*40); row:SetSize(776,40)
            local bg=row:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(.11,.065,.15,i%2==1 and .75 or .35)
            local line=row:CreateTexture(nil,"BORDER"); line:SetPoint("BOTTOMLEFT"); line:SetSize(776,1); line:SetColorTexture(.22,.15,.29,.7)
            row.region=W.Label(row,"",6,-8,225,28)
            row.coords=W.Label(row,"",245,-11,88,20)
            row.price=W.Label(row,"",349,-8,124,28)
            row.status=W.Label(row,"",485,-11,115,20)
            row.statusHover=CreateFrame("Frame",nil,row)
            row.statusHover:SetPoint("TOPLEFT",485,-5); row.statusHover:SetSize(115,30); row.statusHover:EnableMouse(true)
            row.statusHover:SetScript("OnEnter",function() W.statusHovered=row; W.SummonerStatusTooltip(row) end)
            local function leaveStatus()
                if W.statusHovered==row then W.statusHovered=nil; GameTooltip:Hide() end
            end
            row.statusHover:SetScript("OnLeave",leaveStatus); row.statusHover:SetScript("OnHide",leaveStatus)
            row.request=W.Button(row,"Request summon",620,-5,150,function()
                local record=row.record
                if not f:IsShown() or not row:IsShown() or not record or record.mode=="offline" then return end
                local ok,reason=C.Request(record.entries)
                if ok then f:Hide()
                else W.Message(reason) end
            end)
        end
        f.empty=W.Label(f,"No summoners match your map filters.",40,-184,740,44)
        f.previous=W.Button(f,"Previous",24,-508,110,function() f.page=math.max(1,f.page-1); W.RefreshSummons() end)
        f.next=W.Button(f,"Next",144,-508,110,function() f.page=f.page+1; W.RefreshSummons() end)
        f.pageLabel=W.Label(f,"",280,-516,330,20)
        W.Button(f,"Close",638,-508,160,function() f:Hide() end)
        W.Button(f,"X",776,-15,28,function() f:Hide() end)
    end
    W.summons.page=1; W.summons:Show(); C.RefreshDemand(60); W.RefreshSummons()
end
function W.RefreshSummons(entries)
    local f=W.summons; if not f or not f:IsShown() then return end
    local M=A.UnionMap; local records=M.Summoners(entries or C.Entries()); f.records=records
    local count=#records; local pages=math.max(1,math.ceil(count/8)); f.page=math.max(1,math.min(f.page,pages))
    local filters=C.Filters(); local selected={}
    local labels={active="Active",available="Available",offline="Offline"}
    for _,mode in ipairs({"active","available","offline"}) do if filters[mode] then selected[#selected+1]=labels[mode] end end
    local freshness=(not C.lastSnapshot or GetTime()-C.lastSnapshot>100) and "Last known map  |  " or ""
    local status=searchStatus()
    f.summary:SetText((status and status.."  |  " or freshness).."Map filters: "..(#selected>0 and table.concat(selected,", ") or "None").."  |  "..count.." summoner"..(count==1 and "" or "s"))
    f.empty:SetText(A.ListingFeed.SearchPaused() and "Type /twufts refresh to retry now." or "No summoners match your map filters.")
    f.empty:SetShown(count==0 and (not A.ListingFeed.Searching() or #selected==0))
    local offset=(f.page-1)*8
    for i,row in ipairs(f.rows) do
        local record=records[offset+i]; row.record=record; row:SetShown(record~=nil)
        if record then
            row.region:SetText(record.region); row.coords:SetText(string.format("%.1f, %.1f",record.anchor.x/100,record.anchor.y/100))
            row.price:SetText(M.PriceRange(record)); row.status:SetText(labels[record.mode])
            if record.mode=="active" then row.status:SetTextColor(.72,.9,.55)
            elseif record.mode=="available" then row.status:SetTextColor(.98,.81,.47)
            else row.status:SetTextColor(.6,.6,.65) end
            row.request:SetText(record.mode=="offline" and "Unavailable" or "Request summon")
            if record.mode=="offline" then row.request:Disable() else row.request:Enable() end
        end
    end
    if W.statusHovered then W.SummonerStatusTooltip(W.statusHovered) end
    f.pageLabel:SetText(count>0 and string.format("%d-%d of %d  |  Page %d / %d",offset+1,math.min(offset+8,count),count,f.page,pages) or "0 summoners")
    if f.page>1 then f.previous:Enable() else f.previous:Disable() end
    if f.page<pages then f.next:Enable() else f.next:Disable() end
end

-- Blizzard creates anonymous overlay buttons; identify its pin control by the native mixin.
function W.AnchorMapControls(map,b)
    local mixin=WorldMapTrackingPinButtonMixin
    local function isPin(frame)
        return frame and frame~=b and type(mixin)=="table" and type(mixin.OnClick)=="function"
            and frame.OnClick==mixin.OnClick
    end
    local pin
    for _,frame in pairs(type(map.overlayFrames)=="table" and map.overlayFrames or {}) do
        if isPin(frame) then pin=frame; break end
    end
    if not pin and type(map.GetChildren)=="function" then
        for _,frame in ipairs({map:GetChildren()}) do if isPin(frame) then pin=frame; break end end
    end
    b:ClearAllPoints()
    if pin then b:SetPoint("LEFT",pin,"RIGHT",6,0)
    else b:SetPoint("TOPLEFT",map.ScrollContainer or map,"TOPLEFT",48,map.ScrollContainer and -14 or -84) end
end
function W.RefreshOnlineCount(entries)
    local control=W.mapControls; local text=control and control.online
    if not text then return end
    -- Count distinct live service listings across regions, independent of pin filters.
    local active,available=C.LiveCounts(entries or C.Entries())
    local count=active+available
    local status=searchStatus()
    local caption=count..(count==1 and " warlock online" or " warlocks online")
    if status then
        caption=status
        if count>0 then caption=caption.." ("..count.." online)" end
    end
    if text.caption~=caption then
        text.caption=caption; text.label:SetText(caption)
        local width=text.label:GetStringWidth()
        text:SetWidth(type(width)=="number" and math.ceil(width)+4 or (status and 280 or 150))
    end
end
function W.MapControls(map)
    if W.mapControls then
        local b=W.mapControls; W.AnchorMapControls(map,b)
        b:SetFrameStrata(map:GetFrameStrata()); b:SetFrameLevel(math.max(5000,map:GetFrameLevel()+150)); b.menu:SetFrameStrata(map:GetFrameStrata()); b.menu:SetFrameLevel(b:GetFrameLevel()+10); b.online:SetFrameStrata(map:GetFrameStrata()); b.online:SetFrameLevel(b:GetFrameLevel()+1); return
    end
    local b=CreateFrame("Button",nil,map); W.mapControls=b
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    A.UnionMap.PortalArt(b); A.UnionMap.StylePortal(b,"active",26)
    W.AnchorMapControls(map,b); b:SetFrameLevel(math.max(5000,map:GetFrameLevel()+150))
    -- A plain font string on a mouse-enabled frame: no button skin, icon or border.
    local text=CreateFrame("Frame",nil,map); b.online=text
    text:SetPoint("LEFT",b,"RIGHT",6,0); text:SetSize(150,22)
    text:SetFrameLevel(b:GetFrameLevel()+1); text:EnableMouse(true)
    local label=text:CreateFontString(nil,"OVERLAY","GameFontNormal"); text.label=label
    label:SetPoint("LEFT",text,"LEFT",0,0); label:SetJustifyH("LEFT")
    label:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",13,"OUTLINE")
    local color=RAID_CLASS_COLORS and RAID_CLASS_COLORS.WARLOCK or {r=.53,g=.53,b=.93}
    label:SetTextColor(color.r,color.g,color.b); label:SetShadowColor(0,0,0,1); label:SetShadowOffset(1,-1)
    local pressed=false
    text:SetScript("OnMouseDown",function(_,button) pressed=button=="LeftButton" end)
    text:SetScript("OnMouseUp",function(_,button)
        local open=pressed and button=="LeftButton"; pressed=false
        if open then b.menu:Hide(); W.SummonsAvailable() end
    end)
    text:SetScript("OnLeave",function() pressed=false end)
    text:SetScript("OnHide",function() pressed=false end)
    W.RefreshOnlineCount()
    local menu=CreateFrame("Frame",nil,map,"BackdropTemplate"); b.menu=menu; menu:SetSize(280,260); menu:SetPoint("TOPLEFT",b,"BOTTOMLEFT",0,-3); menu:SetClampedToScreen(true); menu:SetFrameLevel(b:GetFrameLevel()+10); menu:EnableMouse(true)
    W.Skin(menu,true)
    menu.title=W.Label(menu,"The Warlock Union",18,-16,244,24); menu.title:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",19,""); menu.title:SetTextColor(.98,.81,.47)
    W.Label(menu,"Show summon portals",18,-43,244,18)
    menu.checks={}
    for i,mode in ipairs({"active","available","offline"}) do
        local check=CreateFrame("CheckButton",nil,menu,"UICheckButtonTemplate"); check:SetSize(25,25); check:SetPoint("TOPLEFT",16,-78-(i-1)*30)
        W.Label(menu,mode=="active" and "Active (within 30s)" or (mode=="available" and "Available (within 90s)" or "Offline positions"),46,-83-(i-1)*30,215)
        check:SetScript("OnClick",function(self) C.Filters()[mode]=self:GetChecked()==true; A.UnionMap.Refresh() end); menu.checks[mode]=check
    end
    menu.hideAll=W.Button(menu,"Hide all",18,-174,100,function()
        local filters=C.Filters()
        for mode,check in pairs(menu.checks) do filters[mode]=false; check:SetChecked(false) end
        A.UnionMap.Refresh()
    end)
    menu.summons=W.Button(menu,"Summons Available",128,-174,134,function() menu:Hide(); W.SummonsAvailable() end)
    local gear=CreateFrame("Button",nil,menu); gear:SetSize(25,25); gear:SetPoint("TOPRIGHT",-18,-218)
    local tex=gear:CreateTexture(nil,"ARTWORK"); tex:SetAllPoints(); tex:SetTexture("Interface\\Icons\\Trade_Engineering")
    gear:SetScript("OnClick",function() menu:Hide(); W.Settings() end); W.Label(menu,"Settings / purchases",18,-225,210)
    gear:SetScript("OnEnter",function() GameTooltip:SetOwner(gear,"ANCHOR_RIGHT"); GameTooltip:SetText("Settings and purchases"); GameTooltip:Show() end)
    gear:SetScript("OnLeave",function() GameTooltip:Hide() end)
    b:SetScript("OnClick",function(_,button)
        if button=="LeftButton" then menu:Hide(); W.SummonsAvailable()
        elseif button=="RightButton" then
            for mode,check in pairs(menu.checks) do check:SetChecked(C.Filters()[mode]==true) end
            menu:SetShown(not menu:IsShown())
        end
    end)
    b:SetScript("OnEnter",function() GameTooltip:SetOwner(b,"ANCHOR_RIGHT"); GameTooltip:SetText("The Warlock Union")
        GameTooltip:AddLine("Left-click: Summons Available",1,1,1)
        GameTooltip:AddLine("Right-click: Portal filters",1,1,1); GameTooltip:Show() end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    map:HookScript("OnHide",function() menu:Hide() end); menu:Hide()
end

-- Customer launcher only; summon destination pins stay on the world map.
function W.Minimap()
    if C.MinimapHidden() then
        if W.minimap then W.minimap:Hide() end
        return
    end
    if W.minimap then W.minimap:Show(); return end
    if not Minimap then return end
    local I=A.ForeverIdentity
    local function finite(n) return I.Readable(n) and type(n)=="number" and n==n and n>-math.huge and n<math.huge end
    local function settings()
        if TWUFTSAccountDB==nil then TWUFTSAccountDB={} end
        return type(TWUFTSAccountDB)=="table" and TWUFTSAccountDB or nil
    end
    local saved=settings()
    local angle=saved and finite(saved.minimapAngle) and saved.minimapAngle%360 or 225
    local b=CreateFrame("Button","TWUFTSMinimapButton",Minimap); W.minimap=b
    A.UnionMap.PortalArt(b); A.UnionMap.StylePortal(b,"active",32)
    b:SetFrameLevel(Minimap:GetFrameLevel()+8); b:EnableMouse(true)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp"); b:RegisterForDrag("LeftButton")
    local function position()
        local rad=angle*math.pi/180; b:ClearAllPoints()
        b:SetPoint("CENTER",Minimap,"CENTER",math.cos(rad)*(Minimap:GetWidth()/2+8),math.sin(rad)*(Minimap:GetHeight()/2+8))
    end
    local function followCursor()
        local x,y=I.Call(GetCursorPosition)
        local scale=I.Call(Minimap.GetEffectiveScale,Minimap)
        local centerX,centerY=I.Call(Minimap.GetCenter,Minimap)
        if not finite(x) or not finite(y) or not finite(scale) or scale<=0 or not finite(centerX) or not finite(centerY) then return end
        local dx,dy=x/scale-centerX,y/scale-centerY
        if not finite(dx) or not finite(dy) or (dx==0 and dy==0) then return end
        local rad
        if dx==0 then rad=dy>0 and math.pi/2 or -math.pi/2
        else rad=math.atan(dy/dx); if dx<0 then rad=rad+math.pi end end
        angle=(rad*180/math.pi)%360; position()
    end
    local function stopDrag()
        if not b.dragging then return end
        b.dragging=false; b:SetScript("OnUpdate",nil)
        local store=settings(); if store then store.minimapAngle=angle end
    end
    position(); Minimap:HookScript("OnSizeChanged",position)
    b:SetScript("OnMouseDown",function() b.dragged=false end)
    b:SetScript("OnDragStart",function()
        b.dragging=true; b.dragged=true; GameTooltip:Hide()
        followCursor(); b:SetScript("OnUpdate",followCursor)
    end)
    b:SetScript("OnDragStop",function() followCursor(); stopDrag() end)
    b:SetScript("OnHide",stopDrag)
    b:SetScript("OnClick",function(_,button)
        if b.dragging or b.dragged then b.dragged=false; return end
        if button=="RightButton" then W.Settings()
        elseif button=="LeftButton" then W.SummonsAvailable() end
    end)
    b:SetScript("OnEnter",function()
        if b.dragging then return end
        GameTooltip:SetOwner(b,"ANCHOR_LEFT"); GameTooltip:SetText("The Warlock Union")
        GameTooltip:AddLine("Left-click: Summons Available",1,1,1)
        GameTooltip:AddLine("Right-click: Settings and purchases",1,1,1)
        GameTooltip:AddLine("Drag to move",.7,.7,.7); GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
