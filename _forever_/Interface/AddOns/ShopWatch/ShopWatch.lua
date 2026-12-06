-- ShopWatch: shopping list + "someone is selling it" chat alerts for WoW: Forever
local ADDON_NAME = ...
local SW = CreateFrame("Frame", "ShopWatchCore")
ShopWatch = SW

local DB
local recent = {}
local main, settings
local logRows, listRows, checks = {}, {}, {}
local scroll = 0

local LOG_MAX = 50
local ROW_H = 38
local VISIBLE = 6
local ALERT_COLOR = { r = 1, g = 0.45, b = 0.1 } -- orange, like the screenshot

-- Words that mark a chat post as a sale offer (EN / PT / ES / DE / FR).
-- If one of these is present the post always counts, even if it also says WTB.
local SELL_WORDS = { "wts", "sell", "s>", "vendo", "vende", "venda", "verkaufe", "vends" }

-- Lua patterns that mark a post as someone BUYING. %f[...] = whole word only,
-- so "lf" doesn't match "self" and "lfw" (crafter looking for work) still alerts.
local BUY_PATTERNS = {
    "%f[%w]wtb%f[%W]", "%f[%w]lf%f[%W]", "%f[%w]lfm%f[%W]", "b>",
    "buying", "looking for", "compro", "comprando", "procuro", "procurando",
    "busco", "kaufe", "achete", "achète",
}

-- Buyers asking around - these win even though they contain "sell"/"vende"
local ASKING_TO_BUY = {
    "anyone selling", "anybody selling", "any1 selling", "someone selling", "who sells",
    "who is selling", "who's selling", "alguem vendendo", "alguém vendendo",
    "alguem vende", "alguém vende", "quem vende", "quem tem",
}

local function escapePattern(s)
    return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

-- Whole word, case-insensitive, plural "s" allowed: "rod" hits "Rod"/"rods", not "product"
local function hasIgnoreWord(low)
    if not DB or not DB.ignore then return false end
    for _, w in ipairs(DB.ignore) do
        if low:find("%f[%w]" .. escapePattern(w) .. "s?%f[%W]") then return true end
    end
    return false
end

local function isBuyPost(low)
    for _, w in ipairs(ASKING_TO_BUY) do
        if low:find(w, 1, true) then return true end
    end
    for _, w in ipairs(SELL_WORDS) do
        if low:find(w, 1, true) then return false end
    end
    for _, pat in ipairs(BUY_PATTERNS) do
        if low:find(pat) then return true end
    end
    return false
end

local CHAT_EVENTS = {
    CHAT_MSG_CHANNEL = "channel",
    CHAT_MSG_SAY     = "say",
    CHAT_MSG_YELL    = "yell",
    CHAT_MSG_WHISPER = "whisper",
    CHAT_MSG_GUILD   = "guild",
}

local DEFAULTS = {
    enabled     = true,
    ignoreBuy   = true,
    center      = true,
    sound       = true,
    flash       = true,
    chat        = true,
    popup       = true,
    includeSelf = false,
    throttle    = 60, -- seconds before the same seller/item alerts again
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function p(msg)
    print("|cff33ff99ShopWatch|r: " .. tostring(msg))
end

local function isSecret(v)
    return issecretvalue ~= nil and issecretvalue(v)
end

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function shortName(name)
    if type(name) ~= "string" then return "?" end
    if Ambiguate then return Ambiguate(name, "short") end
    return (name:gsub("%-.*$", ""))
end

local function parseMoney(s)
    if not s then return nil end
    s = s:lower():gsub("%s", "")
    if s == "" then return nil end
    local n = tonumber(s)
    if n then return math.floor(n * 10000 + 0.5) end -- plain number = gold
    local total, found = 0, false
    for num, unit in s:gmatch("(%d+)([gsc])") do
        found = true
        local v = tonumber(num)
        if unit == "g" then
            total = total + v * 10000
        elseif unit == "s" then
            total = total + v * 100
        else
            total = total + v
        end
    end
    return found and total or nil
end

local function moneyPlain(c)
    local g, s, cc = math.floor(c / 10000), math.floor((c % 10000) / 100), c % 100
    local out = ""
    if g > 0 then out = out .. g .. "g" end
    if s > 0 then out = out .. s .. "s" end
    if cc > 0 or out == "" then out = out .. cc .. "c" end
    return out
end

local function fmtMoney(c)
    if not c or c <= 0 then return "-" end
    if GetCoinTextureString then
        local ok, s = pcall(GetCoinTextureString, c)
        if ok and s then return s end
    end
    return moneyPlain(c)
end

local function itemIDFromName(name)
    if C_Item and C_Item.GetItemInfoInstant then
        local ok, id = pcall(C_Item.GetItemInfoInstant, name)
        if ok and type(id) == "number" then return id end
    end
end

local function itemNameFromID(id)
    if C_Item and C_Item.GetItemNameByID then
        local ok, name = pcall(C_Item.GetItemNameByID, id)
        if ok and type(name) == "string" then return name end
    end
end

-- Accepts plain text ("Arcanite Bar") or a shift-clicked item link
local function parseItem(text)
    local id = tonumber(text:match("|Hitem:(%d+)"))
    local name = text:match("|h%[(.-)%]|h") or text:match("%[(.-)%]")
    if not name and not id then name = trim(text) end
    if id and not name then name = itemNameFromID(id) end
    if name and not id then id = itemIDFromName(name) end
    return name, id
end

local function haveCount(it)
    local f = (C_Item and C_Item.GetItemCount) or GetItemCount
    if not f then return 0 end
    local ok, n = pcall(f, it.id or it.name, true) -- true = include bank
    if ok and type(n) == "number" then return n end
    return 0
end

local function sortedKeys()
    local keys = {}
    for k in pairs(DB.items) do keys[#keys + 1] = k end
    table.sort(keys)
    return keys
end

local function whisper(name)
    if not name then return end
    if ChatFrame_SendTell and pcall(ChatFrame_SendTell, name) then return end
    if ChatFrameUtil and ChatFrameUtil.SendTell and pcall(ChatFrameUtil.SendTell, name) then return end
    if ChatFrame_OpenChat then ChatFrame_OpenChat("/w " .. name .. " ") end
end

local function invite(name)
    if not name then return end
    local f = (C_PartyInfo and C_PartyInfo.InviteUnit) or InviteUnit
    if f then pcall(f, name) end
end

local function setBackdrop(f, bg, edge, edgeSize, inset)
    if not f.SetBackdrop then return end
    f:SetBackdrop({
        bgFile = bg, edgeFile = edge, tile = true, tileSize = 16, edgeSize = edgeSize,
        insets = { left = inset, right = inset, top = inset, bottom = inset },
    })
end

---------------------------------------------------------------------------
-- Main window: log of matches (Forever Watch style)
---------------------------------------------------------------------------
local function getLogRow(i)
    if logRows[i] then return logRows[i] end
    local r = CreateFrame("Frame", nil, main.inset)
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", 6, -6 - (i - 1) * ROW_H)
    r:SetPoint("TOPRIGHT", -6, -6 - (i - 1) * ROW_H)
    r:EnableMouse(true)

    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(1, 1, 1, 0.06)
    r.hl:Hide()

    r.del = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
    r.del:SetSize(22, 20)
    r.del:SetPoint("TOPRIGHT", -2, -2)
    r.del:SetText("x")

    r.inv = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
    r.inv:SetSize(58, 20)
    r.inv:SetPoint("RIGHT", r.del, "LEFT", -6, 0)
    r.inv:SetText("Invite")

    r.wsp = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
    r.wsp:SetSize(70, 20)
    r.wsp:SetPoint("RIGHT", r.inv, "LEFT", -6, 0)
    r.wsp:SetText("Whisper")

    r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.text:SetPoint("TOPLEFT", 2, -4)
    r.text:SetPoint("RIGHT", r.wsp, "LEFT", -8, 0)
    r.text:SetJustifyH("LEFT")
    r.text:SetJustifyV("TOP")
    r.text:SetWordWrap(true)
    if r.text.SetMaxLines then r.text:SetMaxLines(2) end

    r.del:SetScript("OnClick", function()
        if r.idx and DB.log[r.idx] then
            table.remove(DB.log, r.idx)
            SW.RefreshLog()
        end
    end)
    r.inv:SetScript("OnClick", function() if r.entry then invite(r.entry.sender) end end)
    r.wsp:SetScript("OnClick", function() if r.entry then whisper(r.entry.sender) end end)

    r:SetScript("OnEnter", function(self)
        self.hl:Show()
        local e = self.entry
        if not e then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(shortName(e.sender), 1, 0.82, 0)
        GameTooltip:AddLine(e.msg, 1, 1, 1, true)
        if e.items then GameTooltip:AddLine("Matched: " .. table.concat(e.items, ", "), 0.2, 1, 0.6) end
        if e.where then GameTooltip:AddLine("Channel: " .. e.where, 0.6, 0.6, 0.6) end
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function(self)
        self.hl:Hide()
        GameTooltip:Hide()
    end)

    logRows[i] = r
    return r
end

local function buildMain()
    main = CreateFrame("Frame", "ShopWatchFrame", UIParent, "BackdropTemplate")
    main:SetSize(470, 330)
    main:SetPoint("CENTER", 220, 60)
    main:SetFrameStrata("DIALOG")
    main:SetClampedToScreen(true)
    main:SetMovable(true)
    main:EnableMouse(true)
    main:RegisterForDrag("LeftButton")
    main:SetScript("OnDragStart", main.StartMoving)
    main:SetScript("OnDragStop", main.StopMovingOrSizing)
    setBackdrop(main, "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        "Interface\\DialogFrame\\UI-DialogBox-Border", 24, 6)
    tinsert(UISpecialFrames, "ShopWatchFrame")

    local bar = main:CreateTexture(nil, "ARTWORK")
    bar:SetPoint("TOPLEFT", 8, -8)
    bar:SetPoint("TOPRIGHT", -8, -8)
    bar:SetHeight(20)
    bar:SetColorTexture(0, 0, 0, 0.5)

    local title = main:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", 0, -11)
    title:SetText("ShopWatch")

    local close = CreateFrame("Button", nil, main, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 0, 0)

    local inset = CreateFrame("Frame", nil, main, "BackdropTemplate")
    inset:SetPoint("TOPLEFT", 12, -32)
    inset:SetPoint("BOTTOMRIGHT", -12, 44)
    setBackdrop(inset, "Interface\\Tooltips\\UI-Tooltip-Background",
        "Interface\\Tooltips\\UI-Tooltip-Border", 12, 3)
    if inset.SetBackdropColor then
        inset:SetBackdropColor(0, 0, 0, 0.8)
        inset:SetBackdropBorderColor(0.4, 0.4, 0.4)
    end
    inset:EnableMouseWheel(true)
    inset:SetScript("OnMouseWheel", function(_, delta)
        scroll = scroll - delta
        SW.RefreshLog()
    end)
    main.inset = inset

    main.empty = inset:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    main.empty:SetPoint("CENTER")
    main.empty:SetText("No matches yet. Waiting for someone to sell your items...")

    main.more = main:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    main.more:SetPoint("BOTTOM", 0, 20)

    local settingsBtn = CreateFrame("Button", nil, main, "UIPanelButtonTemplate")
    settingsBtn:SetSize(90, 22)
    settingsBtn:SetPoint("BOTTOMLEFT", 14, 14)
    settingsBtn:SetText("Settings")
    settingsBtn:SetScript("OnClick", function() SW.ToggleSettings() end)

    local clearBtn = CreateFrame("Button", nil, main, "UIPanelButtonTemplate")
    clearBtn:SetSize(90, 22)
    clearBtn:SetPoint("BOTTOMRIGHT", -14, 14)
    clearBtn:SetText("Clear all")
    clearBtn:SetScript("OnClick", function()
        wipe(DB.log)
        SW.RefreshLog()
    end)

    main:SetScript("OnShow", function() SW.RefreshLog() end)
    main:SetScript("OnHide", function() if settings then settings:Hide() end end)
    main:Hide()
end

function SW.RefreshLog()
    if not main or not main:IsShown() then return end
    local n = #DB.log
    scroll = math.max(0, math.min(scroll, n - VISIBLE))
    for i = 1, VISIBLE do
        local idx = n - scroll - i + 1 -- newest first
        local e = DB.log[idx]
        local r = getLogRow(i)
        if e then
            r.idx, r.entry = idx, e
            r.text:SetText(("|cff4fb3ff%s|r |cffffd100%s|r: %s"):format(e.time or "", shortName(e.sender), e.msg or ""))
            r:Show()
        else
            r.idx, r.entry = nil, nil
            r:Hide()
        end
    end
    main.empty:SetShown(n == 0)
    if n > VISIBLE then
        main.more:SetText(("%d-%d of %d  (mouse wheel to scroll)"):format(scroll + 1, math.min(n, scroll + VISIBLE), n))
    else
        main.more:SetText("")
    end
end

function SW.Toggle()
    if not main then buildMain() end
    main:SetShown(not main:IsShown())
end

---------------------------------------------------------------------------
-- Settings window: options + shopping list
---------------------------------------------------------------------------
local LIST_TOP = -290

local function getListRow(i)
    if listRows[i] then return listRows[i] end
    local r = CreateFrame("Frame", nil, settings)
    r:SetSize(300, 18)
    r:SetPoint("TOPLEFT", settings, "TOPLEFT", 18, LIST_TOP - (i - 1) * 20)

    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.name:SetPoint("LEFT", 0, 0)
    r.name:SetWidth(130)
    r.name:SetJustifyH("LEFT")

    r.count = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.count:SetPoint("LEFT", 135, 0)
    r.count:SetWidth(55)
    r.count:SetJustifyH("LEFT")

    r.price = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.price:SetPoint("LEFT", 190, 0)
    r.price:SetWidth(85)
    r.price:SetJustifyH("LEFT")

    r.del = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
    r.del:SetSize(22, 18)
    r.del:SetPoint("RIGHT", 0, 0)
    r.del:SetText("x")
    r.del:SetScript("OnClick", function()
        if r.key and DB.items[r.key] then SW.Remove(DB.items[r.key].name) end
    end)

    listRows[i] = r
    return r
end

local function makeCheck(label, key, y)
    local cb = CreateFrame("CheckButton", nil, settings, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    cb:SetPoint("TOPLEFT", 14, y)
    if cb.Text then cb.Text:SetText("") end
    if cb.text then cb.text:SetText("") end
    local fs = settings:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    fs:SetText(label)
    cb:SetScript("OnClick", function(self)
        DB[key] = self:GetChecked() and true or false
    end)
    cb.key = key
    checks[#checks + 1] = cb
end

local function buildSettings()
    if not main then buildMain() end
    settings = CreateFrame("Frame", "ShopWatchSettings", main, "BackdropTemplate")
    settings:SetWidth(340)
    settings:SetPoint("TOPLEFT", main, "TOPRIGHT", -4, 0)
    settings:EnableMouse(true)
    setBackdrop(settings, "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        "Interface\\DialogFrame\\UI-DialogBox-Border", 24, 6)

    local bar = settings:CreateTexture(nil, "ARTWORK")
    bar:SetPoint("TOPLEFT", 8, -8)
    bar:SetPoint("TOPRIGHT", -8, -8)
    bar:SetHeight(20)
    bar:SetColorTexture(0, 0, 0, 0.5)

    local title = settings:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", 0, -11)
    title:SetText("Settings")

    local close = CreateFrame("Button", nil, settings, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 0, 0)

    local y = -34
    makeCheck("Watch chat", "enabled", y);                                   y = y - 24
    makeCheck("Ignore buy posts (WTB, LF, buying, compro...)", "ignoreBuy", y); y = y - 24
    makeCheck("Center-screen message", "center", y);                         y = y - 24
    makeCheck("Sound (Master channel)", "sound", y);                         y = y - 24
    makeCheck("Flash taskbar icon", "flash", y);                             y = y - 24
    makeCheck("Print in chat", "chat", y);                                   y = y - 24
    makeCheck("Open this window on a match", "popup", y);                    y = y - 24
    makeCheck("Include my own messages (for testing)", "includeSelf", y);  y = y - 24

    local test = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    test:SetSize(90, 20)
    test:SetPoint("TOPRIGHT", -16, -36)
    test:SetText("Test alert")
    test:SetScript("OnClick", function() SW.Test() end)

    -- Ignore words
    local ih = settings:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ih:SetPoint("TOPLEFT", 16, y - 8)
    ih:SetText("Ignore words")

    local ieb = CreateFrame("EditBox", "ShopWatchIgnoreInput", settings, "InputBoxTemplate")
    ieb:SetSize(220, 20)
    ieb:SetPoint("TOPLEFT", 22, y - 28)
    ieb:SetAutoFocus(false)
    ieb:SetScript("OnEnterPressed", function(self)
        SW.AddIgnore(self:GetText())
        self:SetText("")
        self:ClearFocus()
    end)
    ieb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local iadd = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    iadd:SetSize(60, 22)
    iadd:SetPoint("LEFT", ieb, "RIGHT", 8, 0)
    iadd:SetText("Add")
    iadd:SetScript("OnClick", function()
        SW.AddIgnore(ieb:GetText())
        ieb:SetText("")
        ieb:ClearFocus()
    end)

    local ihint = settings:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    ihint:SetPoint("TOPLEFT", 18, y - 52)
    ihint:SetText("Posts with these words never alert. Click a word to remove it.")

    settings.chipTop = y - 68
    settings.chips = {}
    y = y - 68 - 50 -- room for two rows of chips

    local header = settings:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetPoint("TOPLEFT", 16, y - 8)
    header:SetText("Shopping list")

    local eb = CreateFrame("EditBox", "ShopWatchInput", settings, "InputBoxTemplate")
    eb:SetSize(220, 20)
    eb:SetPoint("TOPLEFT", 22, y - 28)
    eb:SetAutoFocus(false)
    eb:SetScript("OnEnterPressed", function(self)
        SW.Add(self:GetText())
        self:SetText("")
        self:ClearFocus()
    end)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local add = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    add:SetSize(60, 22)
    add:SetPoint("LEFT", eb, "RIGHT", 8, 0)
    add:SetText("Add")
    add:SetScript("OnClick", function()
        SW.Add(eb:GetText())
        eb:SetText("")
        eb:ClearFocus()
    end)

    local hint = settings:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", 18, y - 52)
    hint:SetText("Item, need, max price  -  e.g. Arcanite Bar, 10, 5g")

    local h1 = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    h1:SetPoint("TOPLEFT", 18, y - 68)
    h1:SetText("Item")
    local h2 = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    h2:SetPoint("TOPLEFT", 153, y - 68)
    h2:SetText("Have")
    local h3 = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    h3:SetPoint("TOPLEFT", 208, y - 68)
    h3:SetText("Max price")

    LIST_TOP = y - 84

    settings.empty = settings:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    settings.empty:SetPoint("TOPLEFT", 18, LIST_TOP - 2)
    settings.empty:SetText("Nothing on your list yet.")

    -- Shift-click an item while the box has focus to drop its link in
    if ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink", function(link)
            if eb:HasFocus() and link then eb:Insert(link) end
        end)
    end

    settings:SetScript("OnShow", function() SW.RefreshSettings() end)
    settings:Hide()
end

function SW.RefreshSettings()
    if not settings or not settings:IsShown() then return end
    for _, cb in ipairs(checks) do cb:SetChecked(DB[cb.key] and true or false) end

    -- ignore-word chips, flowing left to right, wrapping at the panel edge
    local x, row = 0, 0
    for i, w in ipairs(DB.ignore) do
        local c = settings.chips[i]
        if not c then
            c = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
            c:SetHeight(20)
            c:SetScript("OnClick", function(self) SW.RemoveIgnore(self.word) end)
            settings.chips[i] = c
        end
        c.word = w
        c:SetText(w .. "  |cffff6060x|r")
        local wdt = (c:GetFontString() and c:GetFontString():GetStringWidth() or 40) + 20
        c:SetWidth(wdt)
        if x > 0 and x + wdt > 300 then x, row = 0, row + 1 end
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", settings, "TOPLEFT", 18 + x, settings.chipTop - row * 24)
        c:SetShown(row < 2)
        x = x + wdt + 4
    end
    for i = #DB.ignore + 1, #settings.chips do settings.chips[i]:Hide() end

    local keys = sortedKeys()
    for i, k in ipairs(keys) do
        local it = DB.items[k]
        local r = getListRow(i)
        r.key = k
        r.name:SetText(it.name)
        local have = haveCount(it)
        if it.need and it.need > 0 then
            local col = have >= it.need and "|cff00ff00" or "|cffffffff"
            r.count:SetText(("%s%d/%d|r"):format(col, have, it.need))
        else
            r.count:SetText(have > 0 and tostring(have) or "-")
        end
        r.price:SetText(it.max and fmtMoney(it.max) or "any")
        r:Show()
    end
    for i = #keys + 1, #listRows do listRows[i]:Hide() end
    settings.empty:SetShown(#keys == 0)
    settings:SetHeight(-LIST_TOP + math.max(1, #keys) * 20 + 18)
end

function SW.ToggleSettings()
    if not settings then buildSettings() end
    if not main:IsShown() then main:Show() end
    settings:SetShown(not settings:IsShown())
end

function SW.Refresh()
    SW.RefreshLog()
    SW.RefreshSettings()
end

---------------------------------------------------------------------------
-- List management
---------------------------------------------------------------------------
function SW.Add(input)
    if not input or trim(input) == "" then
        p("Usage: /sw add Item Name, need, max price   e.g. /sw add Arcanite Bar, 10, 5g")
        return
    end
    local parts = {}
    for part in (input .. ","):gmatch("([^,]*),") do parts[#parts + 1] = trim(part) end

    local name, id = parseItem(parts[1])
    if not name or name == "" then
        p("Couldn't read that item name.")
        return
    end

    local key = name:lower()
    local it = DB.items[key] or { name = name }
    it.id = id or it.id

    -- 2nd field: need (number) - or a price if the user skipped need
    local need = tonumber(parts[2] or "")
    if need then
        it.need = need
    elseif parts[2] and parts[2] ~= "" then
        it.max = parseMoney(parts[2]) or it.max
    end
    if parts[3] and parts[3] ~= "" then
        it.max = parseMoney(parts[3]) or it.max
    end

    DB.items[key] = it
    local extra = ""
    if it.need then extra = extra .. ", need " .. it.need end
    if it.max then extra = extra .. ", max " .. fmtMoney(it.max) end
    p("Watching |cffffd100" .. it.name .. "|r" .. extra)
    SW.Refresh()
end

function SW.Remove(input)
    local name = parseItem(input or "")
    local key = name and name:lower()
    if key and DB.items[key] then
        p("Removed " .. DB.items[key].name)
        DB.items[key] = nil
        SW.Refresh()
    else
        p("Not on your list: " .. tostring(input))
    end
end

function SW.List()
    local keys = sortedKeys()
    if #keys == 0 then
        p("Your shopping list is empty. /sw add Item, need, max price")
        return
    end
    p("Shopping list:")
    for _, k in ipairs(keys) do
        local it = DB.items[k]
        local line = "  " .. it.name .. " - have " .. haveCount(it)
        if it.need then line = line .. "/" .. it.need end
        if it.max then line = line .. ", max " .. fmtMoney(it.max) end
        print(line)
    end
end

function SW.Export()
    local keys = sortedKeys()
    if #keys == 0 and #DB.ignore == 0 then p("Nothing to export.") return end
    p("Copy these lines somewhere safe and paste them back to restore your list:")
    for _, k in ipairs(keys) do
        local it = DB.items[k]
        print(("/sw add %s, %s, %s"):format(it.name, it.need or "", it.max and moneyPlain(it.max) or ""))
    end
    for _, w in ipairs(DB.ignore) do print("/sw ignore " .. w) end
end

function SW.AddIgnore(word)
    word = trim((word or ""):lower())
    if word == "" then return end
    for _, w in ipairs(DB.ignore) do
        if w == word then p("Already ignoring: " .. word) return end
    end
    table.insert(DB.ignore, word)
    table.sort(DB.ignore)
    p("Ignoring posts with: |cffff6060" .. word .. "|r")
    SW.RefreshSettings()
end

function SW.RemoveIgnore(word)
    word = trim((word or ""):lower())
    for i, w in ipairs(DB.ignore) do
        if w == word then
            table.remove(DB.ignore, i)
            p("No longer ignoring: " .. word)
            SW.RefreshSettings()
            return
        end
    end
    p("Not on the ignore list: " .. word)
end

---------------------------------------------------------------------------
-- Alerts
---------------------------------------------------------------------------
function SW.Alert(itemNames, sender, msg, where)
    local short = shortName(sender)

    table.insert(DB.log, { time = date("%H:%M"), sender = sender, msg = msg, where = where, items = itemNames })
    while #DB.log > LOG_MAX do table.remove(DB.log, 1) end
    scroll = 0

    if DB.popup then
        if not main then buildMain() end
        main:Show()
    end
    SW.RefreshLog()

    if DB.center and RaidNotice_AddMessage and RaidWarningFrame then
        pcall(RaidNotice_AddMessage, RaidWarningFrame, short .. ": " .. msg, ALERT_COLOR)
    end
    if DB.sound then
        pcall(PlaySound, (SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959, "Master")
    end
    if DB.flash and FlashClientIcon then pcall(FlashClientIcon) end
    if DB.chat then
        local plink = sender and ("|Hplayer:%s|h|cffffd100[%s]|h|r"):format(sender, short) or "?"
        p(("|cffff7f00%s|r - %s: %s"):format(table.concat(itemNames, ", "), plink, msg))
    end
end

function SW.Test()
    local k = sortedKeys()[1]
    local name = k and DB.items[k].name or "Arcanite Bar"
    local me = UnitName("player")
    SW.Alert({ name }, me, "WTS " .. name .. " 5g each, PST (test message)", "test")
end

local function onChat(event, msg, sender, _, channelName)
    if not DB or not DB.enabled then return end
    if type(msg) ~= "string" or isSecret(msg) or isSecret(sender) then return end

    local isMe = false
    if type(sender) == "string" then
        local who = Ambiguate and Ambiguate(sender, "none") or sender
        isMe = (who == UnitName("player"))
    end
    if isMe and not DB.includeSelf then return end

    local low = msg:lower()

    if DB.ignoreBuy and isBuyPost(low) then return end
    if hasIgnoreWord(low) then return end

    local now = GetTime()
    local hits = {}
    for key, it in pairs(DB.items) do
        if low:find(key, 1, true) then
            local tkey = tostring(sender) .. "|" .. key
            if isMe or not recent[tkey] or now - recent[tkey] > DB.throttle then
                recent[tkey] = now
                hits[#hits + 1] = it.name
            end
        end
    end
    if #hits == 0 then return end

    local where = CHAT_EVENTS[event]
    if type(channelName) == "string" and channelName ~= "" and not isSecret(channelName) then
        where = channelName
    end
    SW.Alert(hits, sender, msg, where)
end

---------------------------------------------------------------------------
-- Tooltip line: "On your shopping list"
---------------------------------------------------------------------------
local function tooltipHook(tt, data)
    if not DB or not tt or not tt.AddLine or not data then return end
    local id = data.id
    if type(id) ~= "number" or isSecret(id) then return end
    local match
    for _, it in pairs(DB.items) do
        if it.id == id then match = it break end
    end
    if not match then
        local name = itemNameFromID(id)
        match = name and DB.items[name:lower()]
        if match then match.id = id end
    end
    if match then
        local line = "ShopWatch: on your list - have " .. haveCount(match)
        if match.need then line = line .. "/" .. match.need end
        if match.max then line = line .. ", max " .. fmtMoney(match.max) end
        tt:AddLine(line, 0.2, 1, 0.6)
    end
end

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
local function help()
    p("commands:")
    print("  /sw  - open/close the window     /sw settings - options + shopping list")
    print("  /sw add Item, need, max price  - e.g. /sw add Arcanite Bar, 10, 5g")
    print("  /sw remove Item   /sw list   /sw clear   /sw test")
    print("  /sw ignore word  - never alert on posts with that word   /sw unignore word")
    print("  /sw export  - print your list as /sw add lines (backup)")
end

SLASH_SHOPWATCH1 = "/sw"
SLASH_SHOPWATCH2 = "/shopwatch"
SlashCmdList.SHOPWATCH = function(msg)
    if not DB then return end
    msg = trim(msg or "")
    local cmd, rest = msg:match("^(%S*)%s*(.-)$")
    cmd = (cmd or ""):lower()

    if cmd == "" or cmd == "show" then
        SW.Toggle()
    elseif cmd == "settings" or cmd == "config" or cmd == "options" then
        SW.ToggleSettings()
    elseif cmd == "add" then
        SW.Add(rest)
    elseif cmd == "remove" or cmd == "rm" or cmd == "del" then
        SW.Remove(rest)
    elseif cmd == "list" then
        SW.List()
    elseif cmd == "clear" then
        wipe(DB.items)
        SW.Refresh()
        p("List cleared.")
    elseif cmd == "ignore" then
        if rest == "" then
            p("Ignore words: " .. (#DB.ignore > 0 and table.concat(DB.ignore, ", ") or "(none)"))
        else
            SW.AddIgnore(rest)
        end
    elseif cmd == "unignore" then
        SW.RemoveIgnore(rest)
    elseif cmd == "test" then
        SW.Test()
    elseif cmd == "export" then
        SW.Export()
    else
        help()
    end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
SW:RegisterEvent("ADDON_LOADED")
SW:RegisterEvent("PLAYER_LOGIN")
SW:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        if ... ~= ADDON_NAME then return end
        ShopWatchDB = ShopWatchDB or {}
        DB = ShopWatchDB
        for k, v in pairs(DEFAULTS) do
            if DB[k] == nil then DB[k] = v end
        end
        DB.items = DB.items or {}
        DB.log = DB.log or {}
        if not DB.ignore then DB.ignore = { "rod" } end
        if not DB.seeded then
            DB.items["arcanite bar"] = DB.items["arcanite bar"] or { name = "Arcanite Bar", id = 12360 }
            DB.seeded = true
        end

        for ev in pairs(CHAT_EVENTS) do self:RegisterEvent(ev) end
        self:RegisterEvent("BAG_UPDATE_DELAYED")
        self:RegisterEvent("AUCTION_HOUSE_SHOW")

        if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
            and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
            TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt, data)
                pcall(tooltipHook, tt, data)
            end)
        end
        self:UnregisterEvent("ADDON_LOADED")

    elseif event == "PLAYER_LOGIN" then
        p("loaded - /sw to open, Settings button for options and your shopping list.")

    elseif event == "BAG_UPDATE_DELAYED" then
        SW.RefreshSettings()

    elseif event == "AUCTION_HOUSE_SHOW" then
        if DB and next(DB.items) then SW.List() end

    elseif CHAT_EVENTS[event] then
        local ok, err = pcall(onChat, event, ...)
        if not ok and DB and DB.debug then p("error: " .. tostring(err)) end
    end
end)
