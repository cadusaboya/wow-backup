local addon, A = ...
local I=A.ForeverIdentity
local M={ views={} }
A.UnionMap=M
local function xy(pos)
    if not pos or type(pos.GetXY)~="function" then return nil end
    local x,y=I.Call(pos.GetXY,pos)
    if type(x)=="number" and type(y)=="number" and x==x and y==y then return x,y end
end
function M.World(p)
    if not C_Map or type(CreateVector2D)~="function" then return nil end
    return I.Call(C_Map.GetWorldPosFromMapPos,p.map,CreateVector2D(p.x/10000,p.y/10000))
end
function M.Project(p,target)
    local x,y
    if p.map==target then return p.x/10000,p.y/10000 end
    if not C_Map then return nil end
    -- Rectangles support continent/world parents, including the top-level map.
    local left,right,top,bottom=I.Call(C_Map.GetMapRectOnMap,p.map,target)
    if type(left)=="number" and type(right)=="number" and type(top)=="number" and type(bottom)=="number" and right>left and bottom>top then
        x=left+(right-left)*p.x/10000; y=top+(bottom-top)*p.y/10000
    else
        local continent,world=M.World(p)
        if continent and world then
            local projected,pos=I.Call(C_Map.GetMapPosFromWorldPos,continent,world,target)
            if projected==target then x,y=xy(pos) end
        end
    end
    if type(x)=="number" and type(y)=="number" and x>=0 and x<=1 and y>=0 and y<=1 then return x,y end
end
function M.Near(a,b)
    local ca,wa=M.World(a); local cb,wb=M.World(b)
    if ca and ca==cb and wa and wb then
        local ax,ay=xy(wa); local bx,by=xy(wb)
        if ax and bx then return (ax-bx)^2+(ay-by)^2<=10000 end -- 100 world yards
    end
    return a.map==b.map and (a.x-b.x)^2+(a.y-b.y)^2<=150^2
end
local rank={offline=1,available=2,active=3}
function M.Distance(a,b)
    local ca,wa=M.World(a); local cb,wb=M.World(b)
    if ca and ca==cb and wa and wb then local ax,ay=xy(wa); local bx,by=xy(wb); if ax and bx then return math.sqrt((ax-bx)^2+(ay-by)^2) end end
    local x,y=M.Project(b,a.map); local w,h; if C_Map then w,h=I.Call(C_Map.GetMapWorldSize,a.map) end
    if x and type(w)=="number" and type(h)=="number" and w>0 and h>0 then return math.sqrt(((a.x/10000-x)*w)^2+((a.y/10000-y)*h)^2) end
end
function M.Hub(p)
    if not C_Map then return nil end
    if I.Call(C_Map.IsCityMap,p.map)==true then return "city:"..p.map,{map=p.map,x=5000,y=5000} end
    local ctx=A.UnionTransport.Context(); local scope=ctx and ctx.key or "unknown"
    M.hubs=M.hubs or {}; local key=scope..":"..p.map; local hubs=M.hubs[key]
    if not hubs or hubs.expires<=GetTime() then
        hubs={cities={},nodes={},expires=GetTime()+300}; M.hubs[key]=hubs
        local parent=p.map; local continent=p.map
        for _=1,8 do
            local info=I.Call(C_Map.GetMapInfo,parent); if not info then break end
            continent=parent
            if Enum and Enum.UIMapType and info.mapType==Enum.UIMapType.Continent then break end
            if not info.parentMapID or info.parentMapID==0 or info.parentMapID==parent then break end
            parent=info.parentMapID
        end
        local children=I.Call(C_Map.GetMapChildrenInfo,continent,nil,true)
        if type(children)=="table" then for _,info in ipairs(children) do
            if type(info)=="table" and type(info.mapID)=="number" and I.Call(C_Map.IsCityMap,info.mapID)==true then hubs.cities[#hubs.cities+1]=info.mapID end
        end end
        table.sort(hubs.cities)
        local nodes=C_TaxiMap and I.Call(C_TaxiMap.GetTaxiNodesForMap,continent)
        local factions=Enum and Enum.FlightPathFaction
        local faction=I.Call(UnitFactionGroup,"player")
        if type(nodes)=="table" and factions and factions[faction] then for _,node in ipairs(nodes) do
            local x,y=xy(node.position)
            if x and x>=0 and x<=1 and y>=0 and y<=1 and type(node.nodeID)=="number" and (node.faction==factions.Neutral or node.faction==factions[faction]) then hubs.nodes[#hubs.nodes+1]={map=continent,x=math.floor(x*10000+.5),y=math.floor(y*10000+.5),nodeID=node.nodeID} end
        end end
    end
    for _,id in ipairs(hubs.cities) do
        local x,y=M.Project(p,id)
        if x and y then return "city:"..id,{map=id,x=5000,y=5000} end
    end
    local nearest,distance
    for _,node in ipairs(hubs.nodes) do local d=M.Distance(p,node); if d and d<=250 and (not distance or d<distance) then nearest=node; distance=d end end
    if nearest then return "flight:"..nearest.nodeID,nearest end
end
function M.Cluster(entries)
    local out={}; local filters=A.Customer.Filters()
    for _,e in ipairs(entries) do if rank[e.mode] and filters[e.mode] then
        local hub,anchor=M.Hub(e); local found
        for _,group in ipairs(out) do if (hub and hub==group.hub) or (not hub and not group.hub and M.Near(group.anchor,e)) then found=group; break end end
        if not found then found={hub=hub,anchor=anchor or e,entries={},mode=e.mode}; out[#out+1]=found end
        if rank[e.mode]>rank[found.mode] then found.mode=e.mode; found.entries={} end
        if e.mode==found.mode then found.entries[#found.entries+1]=e end
    end end
    for _,group in ipairs(out) do
        group.count=0; local names={}
        for _,e in ipairs(group.entries) do if not names[e.subject] then
            names[e.subject]=true; group.count=group.count+1
            group.minPrice=math.min(group.minPrice or e.price,e.price); group.maxPrice=math.max(group.maxPrice or e.price,e.price)
        end end
    end
    return out
end
function M.StatusDescription(mode)
    if mode=="available" then return "The warlock is playing another toon right now. When you send a request, it will check if the lock is available to log over to do a summon." end
    if mode=="active" then return "The warlock is online on this character and available to summon now." end
end
function M.Summary(group)
    if group.mode=="offline" then return group.count.." lock(s) are positioned here." end
    local price=M.PriceRange(group)
    return group.count.." lock(s) "..(group.mode=="active" and "available now" or "available within 90 seconds").." for "..price.." summons."
end
function M.Region(p)
    local info=C_Map and I.Call(C_Map.GetMapInfo,p.map)
    return type(info)=="table" and I.Readable(info.name) and type(info.name)=="string" and info.name or ("Map "..p.map)
end
function M.Place(p)
    return string.format("%s (%.1f, %.1f)",M.Region(p),p.x/100,p.y/100)
end
function M.PriceRange(group)
    if group.mode=="offline" then return "Unavailable" end
    local minTips,maxTips=true,false
    for _,e in ipairs(group.entries or {}) do
        if e.price==group.minPrice and not A.Customer.Tips(e.subject) then minTips=false end
        if e.price==group.maxPrice and A.Customer.Tips(e.subject) then maxTips=true end
    end
    if not group.entries or #group.entries==0 then minTips=false end
    local price=A.UnionProtocol.Fare(group.minPrice,minTips)
    if group.maxPrice~=group.minPrice or minTips~=maxTips then price=price.." - "..A.UnionProtocol.Fare(group.maxPrice,maxTips) end
    return price
end
function M.Summoners(entries)
    -- One row per summoner, including lower tiers at a shared map destination.
    -- Controllers for the same summoner remain candidates within that row.
    local filters=A.Customer.Filters(); local rows,bySubject={},{}
    for _,e in ipairs(entries) do if rank[e.mode] and filters[e.mode] then
        local row=bySubject[e.subject]
        if not row then
            row={subject=e.subject,entries={},mode=e.mode}; bySubject[e.subject]=row; rows[#rows+1]=row
        end
        if rank[e.mode]>rank[row.mode] then row.mode=e.mode; row.entries={}; row.minPrice=nil; row.maxPrice=nil; row.anchor=nil end
        if e.mode==row.mode then
            row.entries[#row.entries+1]=e
            row.minPrice=math.min(row.minPrice or e.price,e.price); row.maxPrice=math.max(row.maxPrice or e.price,e.price)
            local old=row.anchor
            if not old or e.map<old.map or (e.map==old.map and (e.x<old.x or (e.x==old.x and e.y<old.y))) then row.anchor=e end
        end
    end end
    for _,row in ipairs(rows) do row.region=M.Region(row.anchor) end
    table.sort(rows,function(a,b)
        local ar,br=a.region:lower(),b.region:lower()
        if ar~=br then return ar<br end
        if a.anchor.map~=b.anchor.map then return a.anchor.map<b.anchor.map end
        if a.anchor.x~=b.anchor.x then return a.anchor.x<b.anchor.x end
        if a.anchor.y~=b.anchor.y then return a.anchor.y<b.anchor.y end
        return a.subject<b.subject
    end)
    return rows
end
local function entries() return A.Customer.Entries() end

function M.Tooltip(button)
    GameTooltip:SetOwner(button,"ANCHOR_RIGHT"); GameTooltip:SetText("The Warlock Union")
    local anchor=button.group.anchor
    if anchor.stale or not A.Customer.lastSnapshot or GetTime()-A.Customer.lastSnapshot>100 then GameTooltip:AddLine("Last known map. Refreshing availability.",1,.8,.3,true) end
    GameTooltip:AddLine(string.format("%.1f, %.1f",anchor.x/100,anchor.y/100),1,1,1,true)
    GameTooltip:AddLine(M.Summary(button.group),.85,.65,1,true)
    local status=A.Customer.RequestStatus()
    local cooldown
    for _,e in ipairs(button.group.entries) do cooldown=cooldown or A.Customer.CooldownMessage(e) end
    if cooldown then GameTooltip:AddLine(cooldown,1,.5,.3,true) end
    if status then GameTooltip:AddLine(status,1,1,1,true)
    elseif not cooldown and button.group.mode~="offline" then
        if button.group.mode=="available" then GameTooltip:AddLine(M.StatusDescription("available"),1,1,1,true) end
        GameTooltip:AddLine("Click to request a summons.",1,1,1,true)
    end
    GameTooltip:Show()
end

function M.PortalArt(b)
    b.icon=b:CreateTexture(nil,"ARTWORK",nil,1); b.icon:SetTexture("Interface\\Icons\\Spell_Shadow_Twilight"); b.icon:SetTexCoord(.07,.93,.07,.93); b.icon:SetPoint("CENTER")
    b.mask=b:CreateMaskTexture(); b.mask:SetAllPoints(b.icon); b.mask:SetTexture("Interface\\AddOns\\"..addon.."\\Media\\CircleMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE"); b.icon:AddMaskTexture(b.mask)
    b.glow=b:CreateTexture(nil,"BACKGROUND"); b.glow:SetPoint("CENTER"); b.glow:SetTexture("Interface\\AddOns\\"..addon.."\\Media\\SummonRing")
    b.frame=b:CreateTexture(nil,"OVERLAY",nil,1); b.frame:SetAllPoints(); b.frame:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); b.frame:SetTexCoord(0,.625,0,.625)
    b.ring=b:CreateTexture(nil,"OVERLAY",nil,2); b.ring:SetPoint("CENTER"); b.ring:SetTexture("Interface\\AddOns\\"..addon.."\\Media\\SummonRing")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
end
function M.StylePortal(b,mode,size)
    b:SetSize(size,size); b.icon:SetSize(size*.72,size*.72); b.glow:SetSize(size+2,size+2); b.ring:SetSize(size*.9,size*.9)
    b.icon:SetShown(mode=="active")
    local offline=mode=="offline"; b.frame:SetDesaturated(offline)
    b.frame:SetVertexColor(offline and .8 or 1,offline and .8 or 1,offline and .8 or 1,1)
    if offline then b.ring:SetVertexColor(.8,.8,.83,1); b.glow:SetVertexColor(.2,.2,.25,.9)
    else b.ring:SetVertexColor(.87,.42,1,1); b.glow:SetVertexColor(.52,.15,.9,1) end
end
function M.Draw(view,records)
    local map=view.map
    if not map:IsShown() then for _,b in ipairs(view.pins) do b:Hide() end; return end
    local target=I.Call(map.GetMapID,map); local canvas=I.Call(map.GetCanvas,map)
    if type(target)~="number" or not canvas then return end
    local w,h=canvas:GetSize(); if w<=0 or h<=0 then return end
    local zoom=I.Call(map.GetCanvasScale,map)
    if type(zoom)~="number" or zoom~=zoom or zoom<=0 or zoom==math.huge then zoom=1 end
    local manager=I.Call(map.GetPinFrameLevelsManager,map)
    local level=manager and I.Call(manager.GetValidFrameLevel,manager,"PIN_FRAME_LEVEL_TOPMOST")
    if type(level)~="number" then level=3000 end
    local n=0
    for _,group in ipairs(M.Cluster(records or entries())) do
        local x,y=M.Project(group.anchor,target)
        if x then
            n=n+1; local b=view.pins[n]
            if not b then
                b=CreateFrame("Button",nil,canvas); view.pins[n]=b
                M.PortalArt(b)
                b:RegisterForClicks("LeftButtonUp")
                b:SetScript("OnClick",function(self)
                    if self.group.mode=="offline" then return end
                    local ok,reason=A.Customer.Request(self.group.entries)
                    if not ok then A.UnionUI.Message(reason) end
                end)
                b:SetScript("OnEnter",function(self) M.hovered=self; M.Tooltip(self) end)
                local function leave(self) if M.hovered==self then M.hovered=nil; GameTooltip:Hide() end end
                b:SetScript("OnLeave",leave); b:SetScript("OnHide",leave)
            end
            b.active=group.mode=="active"
            local settings=A.Customer.Appearance()
            M.StylePortal(b,group.mode,settings.mapIconSize)
            b:SetAlpha(settings and settings.mapIconOpacity or 1)
            b.icon:SetShown(b.active); b.group=group; b:SetParent(canvas)
            b:SetScale(1/zoom); b:SetFrameStrata(I.Call(map.GetFrameStrata,map) or "HIGH")
            b:SetFrameLevel(math.max(level,canvas:GetFrameLevel()+45,(I.Call(map.GetFrameLevel,map) or 0)+100))
            -- SetPoint offsets use this pin's scale; compensate so the anchor
            -- stays at the map coordinate while the circle stays 18 pixels.
            b:ClearAllPoints(); b:SetPoint("CENTER",canvas,"TOPLEFT",w*x*zoom,-h*y*zoom); b:Show()
            if M.hovered==b then M.Tooltip(b) end
        end
    end
    for j=n+1,#view.pins do view.pins[j]:Hide() end
end
function M.Refresh()
    local W=A.UnionUI; local records
    local function data() if not records then records=entries() end; return records end
    M.nextRefresh=GetTime()+1
    for _,v in pairs(M.views) do if v.map:IsShown() then M.Draw(v,data()) end end
    if W and W.summons and W.summons:IsShown() and W.RefreshSummons then W.RefreshSummons(data()) end
    if W and W.mapControls and W.mapControls:IsVisible() and W.RefreshOnlineCount then W.RefreshOnlineCount(data()) end
    if records then A.UnionTransport.Count("mapRefreshes") end
end
function M.Install(map)
    if not map or M.views[map] or type(map.GetCanvas)~="function" or type(map.GetMapID)~="function" then return end
    local v={map=map,pins={}}; M.views[map]=v
    if map==WorldMapFrame and A.UnionUI.MapControls then A.UnionUI.MapControls(map) end
    map:HookScript("OnHide",function()
        for _,b in ipairs(v.pins) do b:Hide() end
        
    end)
    map:HookScript("OnShow",function() A.Customer.RefreshDemand(60); M.Draw(v) end)
end
function M.Tick()
    M.Install(WorldMapFrame); M.Install(BattlefieldMapFrame)
    local visible=false
    for map,v in pairs(M.views) do
        if I.Call(map.IsShown,map)==true then
            visible=true
            local id=I.Call(map.GetMapID,map)
            if id~=v.refreshMap then v.refreshMap=id; M.nextRefresh=nil; A.Customer.RefreshDemand(60) end
        end
    end
    local W=A.UnionUI
    if not visible and not (W and W.summons and W.summons:IsShown()) then return end
    if GetTime()<(M.nextRefresh or 0) then return end
    if WorldMapFrame and WorldMapFrame:IsShown() and W.MapControls then W.MapControls(WorldMapFrame) end
    -- Minimap is intentionally never a destination-pin surface.
    M.Refresh()
end
function M.Current()
    if not C_Map then return nil end
    local map=I.Call(C_Map.GetBestMapForUnit,"player")
    if type(map)~="number" then return nil end
    local x,y=xy(I.Call(C_Map.GetPlayerMapPosition,map,"player"))
    if not x or x<0 or x>1 or y<0 or y>1 then return nil end
    return {map=map,x=math.floor(x*10000+0.5),y=math.floor(y*10000+0.5)}
end
