-- Forever Ledger - UI: Overview, Enchants and Log tabs, plus a small movable launcher button.

local ADDON, NS = ...

local GOLD  = { 1, 0.82, 0 }
local GREEN = { 0.35, 0.9, 0.45 }
local RED   = { 1, 0.42, 0.42 }
local DIM   = { 0.6, 0.6, 0.6 }

local W, H = 780, 530
local ROWH = 18

----------------------------------------------------------------
-- Helpers
----------------------------------------------------------------
local function Coins(c)
  c = math.floor(math.abs(c or 0) + 0.5)
  if c >= 10000 then c = c - c % 100 end                     -- hide copper once it's gold
  if GetCoinTextureString then return GetCoinTextureString(c, 12) end
  local g, s, cc = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  if g > 0 then return string.format("%dg %ds", g, s) end
  if s > 0 then return string.format("%ds %dc", s, cc) end
  return cc .. "c"
end

-- signed, colored money: +12g green, -3g red
local function Money(c, signed, forceColor)
  c = c or 0
  local txt = Coins(c)
  if signed then
    if c > 0 then return "|cff59e673+" .. txt .. "|r" end
    if c < 0 then return "|cffff6b6b-" .. txt .. "|r" end
    return "|cff999999" .. txt .. "|r"
  end
  if forceColor == "red" then return "|cffff6b6b" .. txt .. "|r" end
  return txt
end
NS.Money = Money

local function DayStart(offsetDays)
  local t = date("*t")
  t.hour, t.min, t.sec = 0, 0, 0
  return time(t) - (offsetDays or 0) * 86400
end

local function Clock(sec)
  sec = math.floor(sec or 0)
  local h, m = math.floor(sec / 3600), math.floor(sec / 60) % 60
  if h > 0 then return string.format("%dh %02dm", h, m) end
  return string.format("%dm %02ds", m, sec % 60)
end

local function Backdrop(f, bg, border)
  if not f.SetBackdrop then return end
  f:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 },
  })
  f:SetBackdropColor(unpack(bg or { 0.06, 0.05, 0.04, 0.96 }))
  f:SetBackdropBorderColor(unpack(border or { 0.55, 0.45, 0.2, 1 }))
end

local function Text(parent, size, color, flags)
  local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  fs:SetFont(STANDARD_TEXT_FONT, size or 12, flags or "")
  fs:SetTextColor(unpack(color or { 1, 1, 1 }))
  fs:SetJustifyH("LEFT")
  return fs
end

local function Panel(parent, title, tag, x, y, w, h)
  local p = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  p:SetSize(w, h)
  p:SetPoint("TOPLEFT", x, y)
  Backdrop(p, { 0.09, 0.075, 0.05, 0.95 }, { 0.45, 0.37, 0.18, 1 })
  p.title = Text(p, 13, GOLD)
  p.title:SetPoint("TOPLEFT", 12, -10)
  p.title:SetText(title or "")
  p.tag = Text(p, 10, DIM)
  p.tag:SetPoint("TOPRIGHT", -12, -12)
  p.tag:SetJustifyH("RIGHT")
  p.tag:SetText(tag or "")
  local line = p:CreateTexture(nil, "ARTWORK")
  line:SetColorTexture(0.45, 0.37, 0.18, 0.6)
  line:SetHeight(1)
  line:SetPoint("TOPLEFT", 8, -30)
  line:SetPoint("TOPRIGHT", -8, -30)
  return p
end

-- a "label ........ value" row
local function Line(parent, y, swatch)
  local l = {}
  l.left = Text(parent, 12)
  l.left:SetPoint("TOPLEFT", swatch and 28 or 14, y)
  l.right = Text(parent, 12)
  l.right:SetPoint("TOPRIGHT", -14, y)
  l.right:SetJustifyH("RIGHT")
  if swatch then
    l.sw = parent:CreateTexture(nil, "ARTWORK")
    l.sw:SetSize(9, 9)
    l.sw:SetPoint("TOPLEFT", 14, y - 2)
    l.sw:SetColorTexture(unpack(swatch))
  end
  function l:Set(a, b) self.left:SetText(a or ""); self.right:SetText(b or "") end
  return l
end

local function Button(parent, text, w, h)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w or 90, h or 22)
  b:SetText(text)
  return b
end

----------------------------------------------------------------
-- Main window
----------------------------------------------------------------
local main = CreateFrame("Frame", "ForeverLedgerFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
main:SetSize(W, H)
main:SetPoint("CENTER")
main:SetFrameStrata("HIGH")
main:SetClampedToScreen(true)
main:SetMovable(true)
main:EnableMouse(true)
main:RegisterForDrag("LeftButton")
main:SetScript("OnDragStart", main.StartMoving)
main:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local p, _, rp, x, y = self:GetPoint()
  NS.db.ui.main = { p, rp, x, y }
end)
Backdrop(main, { 0.05, 0.045, 0.035, 0.97 }, { 0.75, 0.6, 0.25, 1 })
main:Hide()
tinsert(UISpecialFrames, "ForeverLedgerFrame")

local icon = main:CreateTexture(nil, "ARTWORK")
icon:SetSize(30, 30)
icon:SetPoint("TOPLEFT", 12, -8)
icon:SetTexture("Interface\\Icons\\INV_Misc_Coin_02")
icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

local title = Text(main, 17, GOLD)
title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
title:SetText("Forever Ledger")

local subtitle = Text(main, 11, DIM)
subtitle:SetPoint("LEFT", title, "RIGHT", 10, -1)

local close = CreateFrame("Button", nil, main, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -4, -4)

----------------------------------------------------------------
-- Tabs
----------------------------------------------------------------
local pages, tabs = {}, {}
local current = "overview"
local Refresh

local function ShowPage(key)
  current = key
  for k, p in pairs(pages) do p:SetShown(k == key) end
  for k, b in pairs(tabs) do
    if k == key then b:LockHighlight() else b:UnlockHighlight() end
  end
  NS.db.ui.page = key
  Refresh()
end

NS.ShowPage = function(k) ShowPage(k) end

local function MakePage(key, label, x)
  local p = CreateFrame("Frame", nil, main)
  p:SetPoint("TOPLEFT", 12, -82)
  p:SetPoint("BOTTOMRIGHT", -12, 12)
  p:Hide()
  pages[key] = p
  local b = Button(main, label, 110, 24)
  b:SetPoint("TOPLEFT", x, -48)
  b:SetScript("OnClick", function() ShowPage(key) end)
  tabs[key] = b
  return p
end

local ov  = MakePage("overview", "Overview", 14)
local enP = MakePage("enchants", "Enchants", 128)
local lgP = MakePage("log", "Log", 242)
local mtP = MakePage("mats", "Mats in bags", 356)

local priceNote = Text(main, 10, DIM)
priceNote:SetPoint("TOPRIGHT", -36, -54)
priceNote:SetJustifyH("RIGHT")

----------------------------------------------------------------
-- Overview
----------------------------------------------------------------
local goldLbl = Text(ov, 10, DIM)
goldLbl:SetPoint("TOPLEFT", 4, 0)
local goldBig = Text(ov, 20)
goldBig:SetPoint("TOPLEFT", 4, -14)

local function Pill(x)
  local p = CreateFrame("Frame", nil, ov, BackdropTemplateMixin and "BackdropTemplate" or nil)
  p:SetSize(170, 22)
  p:SetPoint("TOPLEFT", x, -14)
  Backdrop(p, { 0.1, 0.25, 0.12, 0.9 }, { 0.25, 0.5, 0.3, 1 })
  p.t = Text(p, 11)
  p.t:SetPoint("CENTER")
  p.t:SetJustifyH("CENTER")
  return p
end
local pillToday = Pill(240)
local pill7 = Pill(418)

-- Session card
local sess = Panel(ov, "Session", "", 0, -48, 372, 178)
local sName = Text(sess, 15, GOLD)
sName:SetPoint("TOPLEFT", 14, -40)
sName:SetWidth(250)
sName:SetWordWrap(false)
local sRename = CreateFrame("Button", nil, sess)
sRename:SetAllPoints(sName)
local sNameBox = CreateFrame("EditBox", nil, sess, "InputBoxTemplate")
sNameBox:SetSize(240, 22)
sNameBox:SetPoint("TOPLEFT", 18, -36)
sNameBox:SetAutoFocus(false)
sNameBox:Hide()
local sInfo = Text(sess, 10, DIM)
sInfo:SetPoint("TOPLEFT", 14, -60)
local sClock = Text(sess, 22)
sClock:SetPoint("TOPLEFT", 14, -84)

local function Stat(x, label)
  local l = Text(sess, 10, DIM)
  l:SetPoint("TOPLEFT", x, -80)
  l:SetText(label)
  local v = Text(sess, 13)
  v:SetPoint("TOPLEFT", x, -94)
  return v
end
local sRate  = Stat(150, "PROFIT / HOUR")
local sNet   = Stat(270, "NET")
local sSub   = Text(sess, 10, DIM)
sSub:SetPoint("TOPLEFT", 14, -122)

local sStart = Button(sess, "Start", 100, 24)
sStart:SetPoint("BOTTOMLEFT", 14, 12)
local sStop = Button(sess, "Stop", 100, 24)
sStop:SetPoint("LEFT", sStart, "RIGHT", 8, 0)
local sHint = Text(sess, 10, DIM)
sHint:SetPoint("BOTTOMRIGHT", -12, 18)
sHint:SetJustifyH("RIGHT")
sHint:SetText("Starts / pauses / stops only when you click")

sStart:SetScript("OnClick", function()
  local st = NS.SessionState()
  if st == "live" then NS.PauseSession() else NS.StartSession("Enchanting in " .. (GetRealZoneText and GetRealZoneText() or "town")) end
  Refresh()
end)
sStop:SetScript("OnClick", function() NS.StopSession(); Refresh() end)
sRename:SetScript("OnClick", function()
  if not NS.db.session then return end
  sName:Hide(); sNameBox:Show(); sNameBox:SetText(NS.db.session.name or ""); sNameBox:SetFocus()
end)
local function EndRename(save)
  if save then NS.RenameSession(strtrim(sNameBox:GetText() or "")) end
  sNameBox:ClearFocus(); sNameBox:Hide(); sName:Show(); Refresh()
end
sNameBox:SetScript("OnEnterPressed", function() EndRename(true) end)
sNameBox:SetScript("OnEscapePressed", function() EndRename(false) end)

-- Top enchants
local topP = Panel(ov, "Top enchants", "7 days · by profit", 382, -48, 374, 178)
local topLines = {}
for i = 1, 6 do topLines[i] = Line(topP, -38 - (i - 1) * 22) end

-- Income / Mats / Chart
local incP = Panel(ov, "Income", "7 days", 0, -236, 246, 200)
local incLines = {
  Line(incP, -40, { 0.3, 0.75, 0.35 }),
  Line(incP, -62, { 0.95, 0.55, 0.2 }),
  Line(incP, -84, { 0.55, 0.6, 0.95 }),
  Line(incP, -106, { 0.85, 0.75, 0.3 }),
}
local incTotal = Line(incP, -168)

local matP = Panel(ov, "Costs", "your mats · 7 days", 255, -236, 246, 200)
local matLines = {}
for i = 1, 5 do matLines[i] = Line(matP, -40 - (i - 1) * 22) end
local matTotal = Line(matP, -168)

local chP = Panel(ov, "Net per day", "7 days", 510, -236, 246, 200)
local bars, barLbls = {}, {}
local chartBase = chP:CreateTexture(nil, "ARTWORK")
chartBase:SetColorTexture(0.5, 0.42, 0.2, 0.7)
chartBase:SetSize(222, 1)
chartBase:SetPoint("BOTTOMLEFT", 12, 28)
for i = 1, 7 do
  local b = chP:CreateTexture(nil, "ARTWORK")
  b:SetWidth(22)
  b:SetPoint("BOTTOMLEFT", 16 + (i - 1) * 31, 29)
  bars[i] = b
  local l = Text(chP, 9, DIM)
  l:SetPoint("TOP", b, "BOTTOM", 0, -4)
  l:SetPoint("BOTTOMLEFT", 16 + (i - 1) * 31, 12)
  l:SetWidth(22)
  l:SetJustifyH("CENTER")
  barLbls[i] = l
end
local chMax = Text(chP, 9, DIM)
chMax:SetPoint("TOPRIGHT", -12, -38)
chMax:SetJustifyH("RIGHT")

----------------------------------------------------------------
-- Scroll list helper (Enchants + Log)
----------------------------------------------------------------
local function ScrollList(parent, top, cols, rowMaker)
  local sf = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 0, top)
  sf:SetPoint("BOTTOMRIGHT", -26, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(parent:GetWidth() > 0 and parent:GetWidth() - 30 or 720, 1)
  sf:SetScrollChild(content)
  local list = { rows = {}, content = content }
  function list:Fill(n, filler)
    for i = 1, n do
      local r = self.rows[i]
      if not r then
        r = rowMaker(content, i)
        r:SetPoint("TOPLEFT", 0, -(i - 1) * ROWH)
        self.rows[i] = r
      end
      filler(r, i)
      r:Show()
    end
    for i = n + 1, #self.rows do self.rows[i]:Hide() end
    content:SetHeight(math.max(1, n * ROWH))
  end
  return list
end

local function Header(parent, cols, y)
  for _, c in ipairs(cols) do
    local t = Text(parent, 11, GOLD)
    t:SetPoint("TOPLEFT", c.x, y)
    t:SetWidth(c.w)
    t:SetJustifyH(c.right and "RIGHT" or "LEFT")
    t:SetText(c.label)
  end
end

local function RowCells(row, cols)
  row.cells = {}
  for i, c in ipairs(cols) do
    local t = Text(row, 11)
    t:SetPoint("LEFT", c.x, 0)
    t:SetWidth(c.w)
    t:SetJustifyH(c.right and "RIGHT" or "LEFT")
    t:SetWordWrap(false)
    row.cells[i] = t
  end
  local bg = row:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(1, 1, 1, 0.03)
  row.bg = bg
end

----------------------------------------------------------------
-- Enchants page
----------------------------------------------------------------
local enRange = 7
local enCols = {
  { label = "Enchant", x = 6,   w = 250 },
  { label = "Done",    x = 260, w = 50,  right = true },
  { label = "Earned",  x = 320, w = 100, right = true },
  { label = "Mats",    x = 430, w = 100, right = true },
  { label = "Profit",  x = 540, w = 100, right = true },
  { label = "Each",    x = 650, w = 70,  right = true },
}
local rangeBtns = {}
for i, d in ipairs({ { 1, "Today" }, { 7, "7 days" }, { 30, "30 days" } }) do
  local b = Button(enP, d[2], 80, 22)
  b:SetPoint("TOPLEFT", (i - 1) * 86, 0)
  b:SetScript("OnClick", function() enRange = d[1]; Refresh() end)
  rangeBtns[d[1]] = b
end
local enTotal = Text(enP, 12)
enTotal:SetPoint("TOPRIGHT", -6, -4)
enTotal:SetJustifyH("RIGHT")
Header(enP, enCols, -32)
local enList = ScrollList(enP, -50, enCols, function(content, i)
  local r = CreateFrame("Frame", nil, content)
  r:SetSize(724, ROWH)
  RowCells(r, enCols)
  return r
end)

----------------------------------------------------------------
-- Log page
----------------------------------------------------------------
local lgCols = {
  { label = "When",     x = 6,   w = 70 },
  { label = "Customer", x = 80,  w = 110 },
  { label = "What",     x = 194, w = 230 },
  { label = "Gold",     x = 428, w = 90,  right = true },
  { label = "Mats",     x = 522, w = 90,  right = true },
  { label = "Net",      x = 616, w = 80,  right = true },
}
local lgNote = Text(lgP, 10, DIM)
lgNote:SetPoint("TOPLEFT", 4, -4)
lgNote:SetText("One row per visit. |cffffd100? = pending mats|r: right-click = theirs, shift+right-click = mine  ·  x: remove")
Header(lgP, lgCols, -24)
local GROUP_GAP = 30 * 60      -- same customer within 30 min = one visit / one row

local function Label(rec)
  if rec.kind == "tip" then return "Tip" end
  if rec.kind == "spent" then return "Paid" end
  if rec.kind == "kept" then return "Leftover mats" end
  if rec.kind == "sale" then return "Sale: " .. (rec.what or "?") end
  local w = rec.what or "?"
  return w:match(" %- (.+)$") or w                    -- "Weapon - Fiery Weapon" -> "Fiery Weapon"
end

local function GroupTotals(g)
  local gold, mats, their, noPrice, pending = 0, 0, true, false, 0
  for _, rec in ipairs(g) do
    gold, mats = gold + (rec.gold or 0), mats + (rec.mats or 0)
    if rec.kind == "enchant" and not rec.theirMats then their = false end
    if rec.noPrice and not rec.theirMats and not rec.pendingMats then noPrice = true end
    if rec.pendingMats then pending = pending + rec.pendingMats end
  end
  local hasPending = false
  for _, rec in ipairs(g) do if rec.pendingMats then hasPending = true end end
  return gold, mats, their, noPrice, hasPending and pending or nil
end

local lgList = ScrollList(lgP, -42, lgCols, function(content, i)
  local r = CreateFrame("Frame", nil, content)
  r:SetSize(724, ROWH)
  r:EnableMouse(true)
  RowCells(r, lgCols)
  r.x = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
  r.x:SetSize(18, 16)
  r.x:SetPoint("RIGHT", -2, 0)
  r.x:SetText("x")
  r.x:SetScript("OnClick", function()
    if not r.group then return end
    for _, rec in ipairs(r.group) do NS.DeleteRecord(rec) end
  end)
  r:SetScript("OnEnter", function(self)
    local g = self.group
    if not g then return end
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:AddLine((g[1].who or "?") .. "  ·  " .. date("%d/%m %H:%M", g[#g].t) ..
      (#g > 1 and (" - " .. date("%H:%M", g[1].t)) or ""), 1, 0.82, 0)
    -- each enchant / sale / tip
    for j = #g, 1, -1 do
      local rec = g[j]
      local net = (rec.gold or 0) - (rec.mats or 0)
      GameTooltip:AddDoubleLine(Label(rec) .. (rec.theirMats and " |cff59e673(their mats)|r" or ""),
        Money(rec.gold or 0) .. "  " .. Money(net, true), 1, 1, 1, 1, 1, 1)
      if rec.tipAdded then GameTooltip:AddDoubleLine("   incl. tip after", Money(rec.tipAdded), 0.7, 0.7, 0.7, 0.7, 0.7, 0.7) end
    end
    -- all mats together
    local mats = {}
    for _, rec in ipairs(g) do
      if not rec.theirMats and rec.kind ~= "kept" then
        for name, m in pairs(rec.matsList or {}) do
          local x = mats[name] or { qty = 0, own = 0, cost = 0, pending = 0, pendingCost = 0 }
          x.qty, x.own, x.cost = x.qty + m.qty, x.own + (m.own or m.qty), x.cost + (m.cost or 0)
          x.pending, x.pendingCost = x.pending + (m.pending or 0), x.pendingCost + (m.pendingCost or 0)
          x.noPrice = x.noPrice or m.noPrice
          mats[name] = x
        end
      end
    end
    if next(mats) then
      GameTooltip:AddLine(" ")
      GameTooltip:AddLine("Mats used", 1, 0.82, 0)
      for name, m in pairs(mats) do
        local theirs = m.qty - m.own - m.pending
        local right
        if m.pending > 0 then right = "|cffffd100pending " .. (m.noPrice and "?" or Money(m.pendingCost)) .. "|r"
        elseif m.own > 0 then right = m.noPrice and "no AH price" or Money(m.cost)
        else right = "theirs" end
        GameTooltip:AddDoubleLine(string.format("%dx %s%s", m.qty, name,
          (m.pending > 0 and theirs > 0) and string.format(" (%d theirs)", theirs)
          or (m.pending == 0 and m.own > 0 and theirs > 0) and string.format(" (%d theirs)", theirs) or ""),
          right, 1, 1, 1, 1, 1, 1)
      end
    end
    for _, rec in ipairs(g) do
      if rec.kind == "kept" then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Leftover mats you kept", 1, 0.82, 0)
        for name, m in pairs(rec.matsList or {}) do
          GameTooltip:AddDoubleLine(m.qty .. "x " .. name, m.noPrice and "no AH price" or Money(m.value or 0, true), 1, 1, 1, 1, 1, 1)
        end
      end
    end
    -- their mats you still hold, not counted yet
    local pool = NS.PoolFor and NS.PoolFor(g[1].who)
    if pool and next(pool.items) then
      GameTooltip:AddLine(" ")
      GameTooltip:AddLine("Their mats not used yet", 1, 0.82, 0)
      for name, q in pairs(pool.items) do GameTooltip:AddDoubleLine(q .. "x " .. name, "pending", 1, 1, 1, 0.6, 0.6, 0.6) end
      GameTooltip:AddLine("Counted as your profit at " .. date("%H:%M", pool.last + (NS.PROVIDED_MINUTES or 30) * 60) ..
        " if you keep them (hand back = not counted)", 0.6, 0.6, 0.6, true)
    end
    local gold, matsC, _, _, pend = GroupTotals(g)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine("Total profit", Money(gold - matsC, true), 1, 0.82, 0, 1, 1, 1)
    if pend then
      GameTooltip:AddLine("Mats pending: whose were they?", 1, 0.82, 0)
      GameTooltip:AddLine("Right-click = THEIR mats (no cost)   Shift + right-click = MY mats (" .. Money(pend) .. " cost)", 1, 1, 1, true)
    else
      GameTooltip:AddLine("Right-click: their mats on/off  ·  x: remove all", 0.6, 0.6, 0.6)
    end
    GameTooltip:Show()
  end)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  r:SetScript("OnMouseUp", function(self, button)
    if button ~= "RightButton" or not self.group then return end
    local _, _, their, _, pend = GroupTotals(self.group)
    if pend then                                   -- answer the pending question for this visit
      local mine = IsShiftKeyDown()
      for _, rec in ipairs(self.group) do if rec.pendingMats then NS.ResolvePending(rec, mine) end end
      return
    end
    for _, rec in ipairs(self.group) do
      if rec.kind == "enchant" and (rec.theirMats and true or false) == their then NS.ToggleTheirMats(rec) end
    end
  end)
  return r
end)

----------------------------------------------------------------
-- Refresh
----------------------------------------------------------------
local function Sorted(map, key)
  local t = {}
  for _, v in pairs(map) do t[#t + 1] = v end
  table.sort(t, function(a, b) return (key(a)) > (key(b)) end)
  return t
end

local function RefreshOverview()
  local db = NS.db
  goldLbl:SetText("Current gold · " .. (UnitName and UnitName("player") or ""))
  goldBig:SetText(Coins(GetMoney and GetMoney() or 0))
  local today, week = NS.Totals(DayStart(0)), NS.Totals(DayStart(6))
  pillToday.t:SetText("Today  " .. Money(today.net, true))
  pill7.t:SetText("7 days  " .. Money(week.net, true))

  -- session
  local st = NS.SessionState()
  local s = db.session
  if s then
    local tt = NS.SessionTotals(s)
    local el = NS.SessionElapsed(s)
    sName:SetText(s.name or "Session")
    sInfo:SetText((s.zone ~= "" and s.zone or "?") .. " · started " .. date("%H:%M", s.started) .. "  (click name to rename)")
    sClock:SetText(Clock(el))
    local rate = el > 60 and tt.net / (el / 3600) or 0
    sRate:SetText(Money(rate, true))
    sNet:SetText(Money(tt.net, true))
    sSub:SetText(string.format("Earned %s   ·   Your mats %s   ·   %d enchants",
      Money(tt.earned), Money(tt.mats, false, tt.mats > 0 and "red"), tt.enchants))
    sess.tag:SetText(st == "live" and "|cff59e673LIVE|r" or "|cffffd100PAUSED|r")
  else
    sName:SetText("No session running")
    sInfo:SetText("Click Start when you begin enchanting")
    sClock:SetText("0m 00s")
    sRate:SetText(Money(0, true)); sNet:SetText(Money(0, true))
    sSub:SetText("")
    sess.tag:SetText("|cff999999OFF|r")
  end
  sStart:SetText(st == "live" and "Pause" or st == "paused" and "Resume" or "Start")
  sStop:SetEnabled(st ~= "off")

  -- top enchants
  local list = Sorted(week.byEnchant, function(e) return e.earned - e.mats end)
  for i, l in ipairs(topLines) do
    local e = list[i]
    if e then
      l:Set(string.format("%s  |cff999999x%d|r", e.name, e.done), Money(e.earned - e.mats, true))
    elseif i == 1 then
      l:Set("|cff999999No enchants yet|r", "")
    else
      l:Set("", "")
    end
  end

  -- income
  incLines[1]:Set("Enchants (paid + tips)", Money(week.enchant))
  incLines[2]:Set("Sales", Money(week.sale))
  incLines[3]:Set("Tips only", Money(week.tip))
  incLines[4]:Set("Leftover mats kept", Money(week.kept))
  incTotal:Set("|cffffd100Total|r", Money(week.income))

  -- mats
  local mats = Sorted(week.byMat, function(m) return m.cost end)
  if week.spent > 0 then table.insert(mats, 1, { name = "Gold paid in trades", qty = 0, cost = week.spent }) end
  local shown = 0
  for i, l in ipairs(matLines) do
    local m
    repeat shown = shown + 1; m = mats[shown] until not m or (m.cost or 0) > 0
    if m then l:Set(m.qty > 0 and string.format("%dx %s", m.qty, m.name) or m.name, Money(m.cost, false, "red"))
    elseif i == 1 then
      l:Set(week.noPrice and "|cffff6b6bMats used, but no AH price|r" or "|cff999999None of your own mats used|r", "")
    elseif i == 2 and week.noPrice then
      l:Set("|cff999999Scan the AH with Auctionator|r", "")
    else l:Set("", "") end
  end
  matTotal:Set("|cffffd100Total|r", Money(week.mats + week.spent, false, (week.mats + week.spent) > 0 and "red"))
  if week.pending > 0 then
    matLines[#matLines]:Set(string.format("|cffffd100%d pending - check Log|r", week.pendingCount), "|cffffd100? " .. Coins(week.pending) .. "|r")
  end

  -- chart
  local nets, maxAbs = {}, 1
  for i = 1, 7 do
    local from = DayStart(7 - i)
    local d = NS.Totals(from)
    local nextDay = NS.Totals(from + 86400)
    nets[i] = d.net - nextDay.net
    maxAbs = math.max(maxAbs, math.abs(nets[i]))
    barLbls[i]:SetText(date("%a", from + 43200):sub(1, 2))
  end
  for i, b in ipairs(bars) do
    local h = math.max(1, 120 * math.abs(nets[i]) / maxAbs)
    b:SetHeight(h)
    if nets[i] >= 0 then b:SetColorTexture(0.3, 0.75, 0.35, 0.9) else b:SetColorTexture(0.9, 0.35, 0.35, 0.9) end
  end
  chMax:SetText("max " .. Coins(maxAbs))
end

local function RefreshEnchants()
  for d, b in pairs(rangeBtns) do if d == enRange then b:LockHighlight() else b:UnlockHighlight() end end
  local t = NS.Totals(DayStart(enRange - 1))
  local list = Sorted(t.byEnchant, function(e) return e.earned - e.mats end)
  enTotal:SetText(string.format("%d enchants  ·  profit %s", t.count, Money(t.enchant - t.mats, true)))
  enList:Fill(#list, function(r, i)
    local e = list[i]
    r.cells[1]:SetText(e.name)
    r.cells[2]:SetText(e.done)
    r.cells[3]:SetText(Money(e.earned))
    r.cells[4]:SetText(e.mats > 0 and Money(e.mats, false, "red") or "|cff999999-|r")
    r.cells[5]:SetText(Money(e.earned - e.mats, true))
    r.cells[6]:SetText(Money((e.earned - e.mats) / e.done))
    r.bg:SetShown(i % 2 == 0)
  end)
end

----------------------------------------------------------------
-- Mats page: enchanting mats in your bags
----------------------------------------------------------------
local mtCols = {
  { label = "Material",   x = 6,   w = 230 },
  { label = "In bags",    x = 240, w = 70,  right = true },
  { label = "Customers'", x = 316, w = 80,  right = true },
  { label = "Yours",      x = 402, w = 60,  right = true },
  { label = "AH price",   x = 468, w = 110, right = true },
  { label = "Value",      x = 584, w = 120, right = true },
}
local mtTotal = Text(mtP, 15, GOLD)
mtTotal:SetPoint("TOPLEFT", 4, -2)
local mtNote = Text(mtP, 10, DIM)
mtNote:SetPoint("TOPLEFT", 4, -22)
mtNote:SetText("Mats from your Enchanting recipes. Customers' = mats someone traded you that aren't settled yet.")
Header(mtP, mtCols, -42)
local mtList = ScrollList(mtP, -60, mtCols, function(content, i)
  local r = CreateFrame("Frame", nil, content)
  r:SetSize(724, ROWH)
  RowCells(r, mtCols)
  return r
end)

local function RefreshMats()
  local list, total, missing = NS.BagMats()
  mtTotal:SetText("Your mats are worth " .. Money(total) .. (missing and "  |cffff6b6b(some have no AH price)|r" or ""))
  if not next(NS.db.reagents) then
    mtNote:SetText("|cffff6b6bOpen your Enchanting window once|r so the list uses your real recipes (guessing until then).")
  else
    local n = 0 for _ in pairs(NS.db.reagents) do n = n + 1 end
    mtNote:SetText("Mats from your " .. n .. " Enchanting reagents. Customers' = mats someone traded you, not settled yet.")
  end
  mtList:Fill(#list, function(r, i)
    local m = list[i]
    r.cells[1]:SetText(m.name)
    r.cells[2]:SetText(m.qty)
    r.cells[3]:SetText(m.theirs > 0 and ("|cff59e673" .. m.theirs .. "|r") or "|cff999999-|r")
    r.cells[4]:SetText(m.mine)
    r.cells[5]:SetText(m.price and Money(m.price) or "|cffff6b6bno price|r")
    r.cells[6]:SetText(m.mine > 0 and Money(m.value) or "|cff999999-|r")
    r.bg:SetShown(i % 2 == 0)
  end)
end
NS.OnBags = function() if current == "mats" and main:IsShown() then RefreshMats() end end

local KIND = { enchant = "", sale = "|cffff9933Sale:|r ", tip = "|cff8899ffTip|r", spent = "|cffff6b6bPaid|r" }
local function RefreshLog()
  -- group: same customer, records close together (newest first)
  local recs, groups = NS.db.records, {}
  for i = #recs, 1, -1 do
    local rec = recs[i]
    local g = groups[#groups]
    if g and g[#g].who == rec.who and (g[#g].t - rec.t) <= GROUP_GAP then
      table.insert(g, rec)
    else
      groups[#groups + 1] = { rec }
    end
    if #groups > 300 then groups[#groups] = nil break end
  end
  lgList:Fill(#groups, function(r, i)
    local g = groups[i]
    r.group = g
    r.cells[1]:SetText(date("%d/%m %H:%M", g[1].t))
    r.cells[2]:SetText(g[1].who or "?")
    -- "2x Fiery Weapon, Crusader"
    local order, count = {}, {}
    for j = #g, 1, -1 do
      local l = Label(g[j])
      if not count[l] then order[#order + 1] = l end
      count[l] = (count[l] or 0) + 1
    end
    local parts = {}
    for _, l in ipairs(order) do parts[#parts + 1] = (count[l] > 1 and (count[l] .. "x ") or "") .. l end
    local gold, mats, their, noPrice, pend = GroupTotals(g)
    local what = table.concat(parts, ", ")
    if noPrice then what = what .. " |cffff6b6b(no AH price)|r" end
    if their and mats == 0 and g[1].kind == "enchant" then what = what .. " |cff59e673(their mats)|r" end
    r.cells[3]:SetText(what)
    r.cells[4]:SetText(Money(gold, true))
    if pend then
      r.cells[5]:SetText((mats > 0 and (Money(mats, false, "red") .. " + ") or "") .. "|cffffd100? " .. Coins(pend) .. "|r")
    else
      r.cells[5]:SetText(mats > 0 and Money(mats, false, "red") or "|cff999999-|r")
    end
    r.cells[6]:SetText(Money(gold - mats, true))
    r.bg:SetShown(i % 2 == 0)
  end)
end

Refresh = function()
  if not NS.db or not main:IsShown() then return end
  priceNote:SetText(NS.HasAuctionator() and "Mats priced with |cff59e673Auctionator|r"
    or "|cffff6b6bAuctionator not found|r - mats count as 0")
  subtitle:SetText("Enchanting profit")
  if current == "overview" then RefreshOverview()
  elseif current == "enchants" then RefreshEnchants()
  elseif current == "mats" then RefreshMats()
  else RefreshLog() end
end
NS.Refresh = Refresh
NS.OnChange = function() Refresh(); if NS.UpdateMini then NS.UpdateMini() end end

local tick = 0
main:SetScript("OnUpdate", function(_, dt)
  tick = tick + dt
  if tick < 1 then return end
  tick = 0
  if current == "overview" then RefreshOverview() end
end)
main:SetScript("OnShow", function() Refresh() end)

local function Toggle()
  if main:IsShown() then main:Hide() else main:Show() end
end
NS.Toggle = Toggle

----------------------------------------------------------------
-- Launcher button (round, movable)
----------------------------------------------------------------
local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local launch = CreateFrame("Button", "ForeverLedgerButton", UIParent)
launch:SetSize(38, 38)
launch:SetPoint("CENTER", -300, 200)
launch:SetFrameStrata("MEDIUM")
launch:SetClampedToScreen(true)
launch:SetMovable(true)
launch:RegisterForDrag("LeftButton")
local ring = launch:CreateTexture(nil, "BACKGROUND")
ring:SetAllPoints()
ring:SetColorTexture(0.85, 0.68, 0.2, 1)
local li = launch:CreateTexture(nil, "ARTWORK")
li:SetPoint("TOPLEFT", 3, -3)
li:SetPoint("BOTTOMRIGHT", -3, 3)
li:SetTexture("Interface\\Icons\\INV_Misc_Coin_02")
li:SetTexCoord(0.07, 0.93, 0.07, 0.93)
for _, tex in ipairs({ ring, li }) do
  if launch.CreateMaskTexture then
    local m = launch:CreateMaskTexture()
    m:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    m:SetAllPoints(tex)
    tex:AddMaskTexture(m)
  end
end
launch:SetScript("OnDragStart", launch.StartMoving)
launch:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  self.dragEnd = GetTime()
  local p, _, rp, x, y = self:GetPoint()
  NS.db.ui.button = { p, rp, x, y }
end)
launch:SetScript("OnClick", function(self)
  if self.dragEnd and GetTime() - self.dragEnd < 0.3 then return end
  Toggle()
end)
launch:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:AddLine("Forever Ledger")
  local today = NS.Totals(DayStart(0))
  GameTooltip:AddDoubleLine("Today", Money(today.net, true), 1, 1, 1, 1, 1, 1)
  if NS.db.session then
    local t = NS.SessionTotals()
    local el = NS.SessionElapsed()
    GameTooltip:AddDoubleLine("Session", Money(t.net, true), 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Per hour", Money(el > 60 and t.net / (el / 3600) or 0, true), 1, 1, 1, 1, 1, 1)
  end
  GameTooltip:AddLine("Click: open  ·  Drag: move", 0.6, 0.6, 0.6)
  GameTooltip:Show()
end)
launch:SetScript("OnLeave", function() GameTooltip:Hide() end)

----------------------------------------------------------------
-- Mini bar: session gold + gold per hour, always on screen
----------------------------------------------------------------
local mini = CreateFrame("Button", "ForeverLedgerMini", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
mini:SetSize(150, 40)
mini:SetPoint("TOP", 0, -120)
mini:SetFrameStrata("MEDIUM")
mini:SetClampedToScreen(true)
mini:SetMovable(true)
mini:RegisterForDrag("LeftButton")
mini:RegisterForClicks("LeftButtonUp", "RightButtonUp")
if mini.SetBackdrop then
  mini:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  mini:SetBackdropColor(0.03, 0.03, 0.03, 0.75)
  mini:SetBackdropBorderColor(0.35, 0.3, 0.2, 0.9)
end

local mIcon = mini:CreateTexture(nil, "ARTWORK")
mIcon:SetSize(22, 22)
mIcon:SetPoint("RIGHT", -9, 0)
mIcon:SetTexture("Interface\\Icons\\INV_Misc_Coin_02")
mIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

local mDot = mini:CreateTexture(nil, "OVERLAY")
mDot:SetSize(7, 7)
mDot:SetPoint("TOPRIGHT", mIcon, "TOPRIGHT", 2, 2)
mDot:SetColorTexture(0.35, 0.9, 0.45, 1)

local mTop = Text(mini, 13, GOLD)
mTop:SetPoint("TOPLEFT", 10, -7)
mTop:SetPoint("RIGHT", mIcon, "LEFT", -6, 0)
mTop:SetWordWrap(false)
local mBot = Text(mini, 11, { 0.85, 0.78, 0.6 })
mBot:SetPoint("BOTTOMLEFT", 10, 7)
mBot:SetPoint("RIGHT", mIcon, "LEFT", -6, 0)
mBot:SetWordWrap(false)

local function UpdateMini()
  if not NS.db then return end
  local st = NS.SessionState()
  if st == "off" then
    mTop:SetText("No session")
    mBot:SetText("|cff999999right-click to start|r")
    mIcon:SetDesaturated(true)
    mDot:Hide()
    return
  end
  local t = NS.SessionTotals()
  local el = NS.SessionElapsed()
  local rate = el > 60 and t.net / (el / 3600) or 0
  mTop:SetText(Money(t.net, true))
  mBot:SetText(Coins(math.max(0, rate)) .. (rate < 0 and " |cffff6b6b(neg)|r" or "") .. " /h" ..
    (st == "paused" and "  |cffffd100paused|r" or ""))
  mIcon:SetDesaturated(st == "paused")
  mDot:Show()
  if st == "live" then mDot:SetColorTexture(0.35, 0.9, 0.45, 1) else mDot:SetColorTexture(1, 0.82, 0, 1) end
end
NS.UpdateMini = UpdateMini

local mTick = 0
mini:SetScript("OnUpdate", function(_, dt)
  mTick = mTick + dt
  if mTick < 1 then return end
  mTick = 0
  UpdateMini()
end)
mini:SetScript("OnDragStart", function(self) if not (NS.db and NS.db.ui.lockMini) then self:StartMoving() end end)
mini:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  self.dragEnd = GetTime()
  local p, _, rp, x, y = self:GetPoint()
  NS.db.ui.mini = { p, rp, x, y }
end)
mini:SetScript("OnClick", function(self, button)
  if self.dragEnd and GetTime() - self.dragEnd < 0.3 then return end
  if button == "RightButton" then
    if NS.SessionState() == "live" then NS.PauseSession()
    else NS.StartSession("Enchanting in " .. (GetRealZoneText and GetRealZoneText() or "town")) end
    UpdateMini(); Refresh()
  else
    Toggle()
  end
end)
mini:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
  GameTooltip:AddLine("Forever Ledger")
  if NS.db.session then
    local t = NS.SessionTotals()
    local el = NS.SessionElapsed()
    GameTooltip:AddDoubleLine("Time", Clock(el), 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Earned", Money(t.earned), 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Your mats", Money(t.mats, false, t.mats > 0 and "red"), 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Net", Money(t.net, true), 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Enchants", t.enchants, 1, 1, 1, 1, 1, 1)
  end
  GameTooltip:AddDoubleLine("Today", Money(NS.Totals(DayStart(0)).net, true), 1, 1, 1, 1, 1, 1)
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine("Left-click: open  ·  Right-click: start / pause", 0.6, 0.6, 0.6)
  GameTooltip:AddLine("Drag: move  ·  /fl lock to lock it", 0.6, 0.6, 0.6)
  GameTooltip:Show()
end)
mini:SetScript("OnLeave", function() GameTooltip:Hide() end)

NS.OnLogin = function()
  local ui = NS.db.ui
  if ui.main then main:ClearAllPoints(); main:SetPoint(ui.main[1], UIParent, ui.main[2], ui.main[3], ui.main[4]) end
  if ui.button then launch:ClearAllPoints(); launch:SetPoint(ui.button[1], UIParent, ui.button[2], ui.button[3], ui.button[4]) end
  if ui.hideButton == nil then ui.hideButton = true end      -- the mini bar replaces the round button
  if ui.hideButton then launch:Hide() end
  if ui.mini then mini:ClearAllPoints(); mini:SetPoint(ui.mini[1], UIParent, ui.mini[2], ui.mini[3], ui.mini[4]) end
  if ui.hideMini then mini:Hide() end
  UpdateMini()
  ShowPage(ui.page or "overview")
end

----------------------------------------------------------------
-- Slash commands
----------------------------------------------------------------
SLASH_FOREVERLEDGER1 = "/fl"
SLASH_FOREVERLEDGER2 = "/ledger"
SlashCmdList.FOREVERLEDGER = function(input)
  local cmd = strtrim((input or ""):lower())
  if cmd == "" then Toggle()
  elseif cmd == "start" then NS.StartSession(); NS.Say("session started."); Refresh()
  elseif cmd == "pause" then NS.PauseSession(); NS.Say("session paused."); Refresh()
  elseif cmd == "stop" then NS.StopSession(); NS.Say("session saved."); Refresh()
  elseif cmd == "diag" then
    local T = function(x) return x and "|cff59e673yes|r" or "|cffff6b6bNO|r" end
    local Try = NS.Try
    local v, b = Try(GetBuildInfo)
    NS.Say("client " .. tostring(v) .. " build " .. tostring(b))
    print(" APIs: TradeSkillUI " .. T(C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs) ..
      "  Schematic " .. T(C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic) ..
      "  TradeSkill " .. T(GetNumTradeSkills) .. "  Craft " .. T(GetNumCrafts) ..
      "  CraftReagent " .. T(GetCraftReagentInfo) .. "  TradeTarget " .. T(GetTradeTargetItemInfo) ..
      "  C_TradeInfo " .. T(C_TradeInfo) .. "  Container " .. T(C_Container and C_Container.GetContainerItemInfo) ..
      "  ItemCount " .. T(GetItemCount or (C_Item and C_Item.GetItemCount)) .. "  Auctionator " .. T(NS.HasAuctionator()))
    local bags = {}
    for bag, n in pairs(NS.diagBags or {}) do bags[#bags + 1] = "bag" .. bag .. "=" .. n end
    table.sort(bags)
    print(" Bags: " .. (#bags > 0 and table.concat(bags, "  ") or "none read"))
    local r = NS.lastRecipeScan
    local saved = 0 for _ in pairs(NS.db.reagents or {}) do saved = saved + 1 end
    if r then
      print(string.format(" Last recipe scan %s: recipes modern %d / tradeskill %d / craft %d, reagents %d, names not loaded %d. Saved mats: %d",
        date("%H:%M", r.t), r.modern, r.tradeskill, r.craft, r.reagents, r.missing, saved))
    else
      print(" No recipe scan yet - open your Enchanting window. Saved mats: " .. saved)
    end
    local d = NS.lastTradeDiag
    if d then
      print(string.format(" Last trade %s with %s: enchant %s, gold %s", date("%H:%M", d.t), tostring(d.who), d.enchant, NS.Money(d.gold, true)))
      print("  trade window (theirs" .. (d.agreed and ", as agreed" or ", NOT seen accepted") .. "): " .. d.window ..
        (d.windowGold and d.windowGold ~= d.gold and ("   (window gold " .. NS.Money(d.windowGold, true) .. ")") or ""))
      print("  arrived in bags: " .. d.gained)
      print("  left your bags: " .. d.left .. "   counted as used: " .. d.used)
      if d.slot7 then print("  their item slot (raw): " .. d.slot7) end
    else
      print(" No trade since login/reload.")
    end
    local pools = {}
    for who, p in pairs(NS.db.provided or {}) do
      local items = {}
      for n, q in pairs(p.items or {}) do items[#items + 1] = q .. "x " .. n end
      if #items > 0 then pools[#pools + 1] = who .. ": " .. table.concat(items, ", ") end
    end
    print(" Customer mats held: " .. (#pools > 0 and table.concat(pools, "  |  ") or "none"))
  elseif cmd == "rescan" then
    NS.db.reagents, NS.db.recipeMats, NS.db.recipeIDs = {}, {}, {}
    NS.Say("mats list cleared - open your Enchanting window to load it again.")
  elseif cmd:find("^thanks") then
    local rest = strtrim((input or ""):sub(7))
    if rest == "" then NS.Say("thank-you message: " .. ((NS.db.thanksMsg ~= "" and NS.db.thanksMsg) or "off")
      .. "   (/fl thanks <text>, {tip} = gold they gave, {name} = their name, /fl thanks off)")
    elseif rest:lower() == "off" then NS.db.thanksMsg = ""; NS.Say("thank-you message off.")
    else NS.db.thanksMsg = rest; NS.Say("thank-you message: " .. rest) end
  elseif cmd == "debug" then
    NS.debug = not NS.debug
    NS.Say("debug " .. (NS.debug and "ON - each trade prints what was seen" or "off"))
  elseif cmd == "mini" then
    NS.db.ui.hideMini = not NS.db.ui.hideMini
    mini:SetShown(not NS.db.ui.hideMini)
  elseif cmd == "lock" then
    NS.db.ui.lockMini = not NS.db.ui.lockMini
    NS.Say(NS.db.ui.lockMini and "mini bar locked." or "mini bar unlocked - drag to move.")
  elseif cmd == "button" then
    NS.db.ui.hideButton = not NS.db.ui.hideButton
    launch:SetShown(not NS.db.ui.hideButton)
  else
    NS.Say("/fl - open  |  /fl start, pause, stop  |  /fl mini - show/hide the mini bar  |  /fl lock - lock it  |  /fl button - round button")
  end
end
