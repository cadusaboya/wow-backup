-- ForeverAd: round, movable button that counts down and posts your Trade ad when you click it.
-- The game only allows Trade posts from a real click/keypress, so it can't post by itself.
-- Commands: /fad help

----------------------------------------------------------------
-- Settings
----------------------------------------------------------------
local INTERVAL = 120          -- default seconds between posts (editable in game)
local CHANNEL  = 2            -- Trade channel number
-- default message; edit it in game with Shift+Right-click on the button or /fad edit
local DEFAULT_MSG = "LFW 260 {links} - Fiery, Revelation, Bags & More. Free w/ your mats, tips welcome. At Org"
local ME       = "Cadu Zinho" -- right-click test whisper goes here
local SIZE     = 56           -- button size in pixels (or use /fad scale)
----------------------------------------------------------------

local ADDON = ...
local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local FALLBACK_ICONS = { "Interface\\Icons\\Trade_Engraving", "Interface\\Icons\\Trade_Tailoring" }

local db
local OpenEditor
local lastPost = -INTERVAL
local wasReady = true

local function Say(t) print("|cffff8000ForeverAd:|r " .. t) end
local function Esc(s) return (s:gsub("|", "||")) end   -- a lone "|" breaks chat messages

----------------------------------------------------------------
-- Message
----------------------------------------------------------------
local function ProfLink(index)
  if not index then return nil end
  local offset = select(6, GetProfessionInfo(index))
  if not offset then return nil end
  return C_SpellBook.GetSpellBookItemTradeSkillLink(offset + 1, 0)
end

-- Recipe links: shift-clicked into the editor (saved here) or from ForeverWatch's saved recipes
local function FindRecipe(name)
  local key = name:lower()
  if db and db.links and db.links[key] then return db.links[key] end
  local cache = ForeverWatchDB and ForeverWatchDB.recipes
  if cache then
    if cache[key] then return cache[key].link end
    for k, r in pairs(cache) do
      if k:find(key, 1, true) then return r.link end
    end
  end
end

-- {links} = both profession links, {Any Recipe Name} = that recipe's link
local function BuildMessage(template)
  template = template or (db and db.msg) or DEFAULT_MSG
  local missing, profLinks
  local text = Esc(template):gsub("{(.-)}", function(token)
    if token:lower() == "links" then
      if profLinks == nil then
        local a, b = GetProfessions()
        local la, lb = ProfLink(a), ProfLink(b)
        profLinks = (la and lb) and (lb .. " || " .. la) or false
      end
      if profLinks then return profLinks end
      missing = token
      return nil
    end
    local link = FindRecipe(token)
    if link then return link end
    missing = token
    return nil
  end)
  return text, missing
end

----------------------------------------------------------------
-- Round button
----------------------------------------------------------------
local btn = CreateFrame("Button", "ForeverAdButton", UIParent)
btn:SetSize(SIZE, SIZE)
btn:SetPoint("CENTER", 0, 200)
btn:SetFrameStrata("MEDIUM")
btn:SetClampedToScreen(true)
btn:SetMovable(true)
btn:EnableMouse(true)
btn:RegisterForDrag("LeftButton")
btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")

local function Round(tex)
  local m = btn:CreateMaskTexture()
  m:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  m:SetAllPoints(tex)
  tex:AddMaskTexture(m)
end

-- colored ring (gold while waiting, green when ready)
local ring = btn:CreateTexture(nil, "BACKGROUND")
ring:SetAllPoints()
ring:SetColorTexture(1, 1, 1, 1)
Round(ring)

-- thin dark gap between ring and icon
local gap = btn:CreateTexture(nil, "BORDER")
gap:SetPoint("TOPLEFT", 3, -3)
gap:SetPoint("BOTTOMRIGHT", -3, 3)
gap:SetColorTexture(0, 0, 0, 1)
Round(gap)

-- profession icon (alternates Enchanting / Tailoring)
local icon = btn:CreateTexture(nil, "ARTWORK")
icon:SetPoint("TOPLEFT", 5, -5)
icon:SetPoint("BOTTOMRIGHT", -5, 5)
icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
Round(icon)

local hl = btn:CreateTexture(nil, "HIGHLIGHT")
hl:SetAllPoints(icon)
hl:SetColorTexture(1, 1, 1, 0.2)
Round(hl)

-- round cooldown swipe
local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
cd:SetAllPoints(icon)
if cd.SetSwipeTexture then cd:SetSwipeTexture(CIRCLE) end
if cd.SetSwipeColor then cd:SetSwipeColor(0, 0, 0, 0.65) end
if cd.SetDrawEdge then cd:SetDrawEdge(false) end
if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
if cd.SetUseCircularEdge then cd:SetUseCircularEdge(true) end

-- countdown text on top of everything
local top = CreateFrame("Frame", nil, btn)
top:SetAllPoints()
top:SetFrameLevel(cd:GetFrameLevel() + 2)
local label = top:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
label:SetPoint("CENTER", 0, 0)
label:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")

-- pulse when ready
local pulse = ring:CreateAnimationGroup()
pulse:SetLooping("BOUNCE")
local fade = pulse:CreateAnimation("Alpha")
fade:SetFromAlpha(1)
fade:SetToAlpha(0.3)
fade:SetDuration(0.6)

----------------------------------------------------------------
-- Icons
----------------------------------------------------------------
local icons, iconIndex, iconTimer = {}, 1, 0
local function LoadIcons()
  wipe(icons)
  local a, b = GetProfessions()
  for _, p in ipairs({ b, a }) do
    local _, tex = GetProfessionInfo(p)
    if tex then table.insert(icons, tex) end
  end
  if #icons == 0 then
    for _, t in ipairs(FALLBACK_ICONS) do table.insert(icons, t) end
  end
  iconIndex = 1
  icon:SetTexture(icons[1])
end

----------------------------------------------------------------
-- Position / scale (saved)
----------------------------------------------------------------
local function SavePosition()
  local p, _, rp, x, y = btn:GetPoint()
  db.pos = { p, rp, x, y }
end

local function ApplySaved()
  btn:SetScale(db.scale or 1)
  if db.pos then
    btn:ClearAllPoints()
    btn:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
  end
  if db.hidden then btn:Hide() else btn:Show() end
end

btn:SetScript("OnDragStart", function(self)
  if db and db.locked then return end
  self:StartMoving()
end)
btn:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  self.dragEnd = GetTime()
  if db then SavePosition() end
end)

----------------------------------------------------------------
-- Click / tooltip
----------------------------------------------------------------
local function Interval() return (db and db.interval) or INTERVAL end
local function Remaining() return Interval() - (GetTime() - lastPost) end

btn:SetScript("OnClick", function(self, mouse)
  if self.dragEnd and GetTime() - self.dragEnd < 0.3 then return end   -- was a drag, not a click
  if mouse == "RightButton" and IsShiftKeyDown() then
    OpenEditor()
    return
  end
  local msg, missing = BuildMessage()
  if missing then
    Say("can't find a link for {" .. missing .. "}. Shift+Right-click the button and shift-click that recipe into the message.")
    return
  end
  if mouse == "RightButton" then
    SendChatMessage(msg, "WHISPER", nil, ME)
    return
  end
  local left = Remaining()
  if left > 0 then
    Say(string.format("wait %d more seconds.", math.ceil(left)))
    return
  end
  SendChatMessage(msg, "CHANNEL", nil, CHANNEL)
  lastPost = GetTime()
  cd:SetCooldown(lastPost, Interval())
end)

btn:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:AddLine("Forever Ad")
  local left = Remaining()
  GameTooltip:AddLine(left <= 0 and "|cff33ff33Ready to post!|r" or string.format("Next post in %ds", math.ceil(left)))
  GameTooltip:AddLine("Left-click: post in Trade", 1, 1, 1)
  GameTooltip:AddLine("Right-click: test whisper to yourself", 1, 1, 1)
  GameTooltip:AddLine("Shift+Right-click: edit message", 1, 1, 1)
  GameTooltip:AddLine((db and db.locked) and "Locked (/fad lock to unlock)" or "Drag: move anywhere", 0.7, 0.7, 0.7)
  GameTooltip:Show()
end)
btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

----------------------------------------------------------------
-- Update loop
----------------------------------------------------------------
local acc = 0
btn:SetScript("OnUpdate", function(self, dt)
  acc = acc + dt
  iconTimer = iconTimer + dt
  if iconTimer >= 4 and #icons > 1 then          -- swap profession icon every 4s
    iconTimer = 0
    iconIndex = iconIndex % #icons + 1
    icon:SetTexture(icons[iconIndex])
  end
  if acc < 0.2 then return end
  acc = 0

  local left = Remaining()
  if left <= 0 then
    ring:SetVertexColor(0.2, 1, 0.3)
    icon:SetDesaturated(false)
    label:SetText("")
    if not pulse:IsPlaying() then pulse:Play() end
    if not wasReady then
      wasReady = true
      if not (db and db.mute) and SOUNDKIT and SOUNDKIT.RAID_WARNING then PlaySound(SOUNDKIT.RAID_WARNING, "Master") end
      if FlashClientIcon then FlashClientIcon() end
    end
  else
    wasReady = false
    if pulse:IsPlaying() then pulse:Stop(); ring:SetAlpha(1) end
    ring:SetVertexColor(1, 0.82, 0)
    icon:SetDesaturated(true)
    local s = math.ceil(left)
    label:SetText(string.format("%d:%02d", math.floor(s / 60), s % 60))
  end
end)


----------------------------------------------------------------
-- In-game message editor
----------------------------------------------------------------
local ed = CreateFrame("Frame", "ForeverAdEditor", UIParent, "BasicFrameTemplateWithInset")
ed:SetSize(500, 190)
ed:SetPoint("CENTER", 0, 100)
ed:SetFrameStrata("DIALOG")
ed:SetClampedToScreen(true)
ed:SetMovable(true)
ed:EnableMouse(true)
ed:RegisterForDrag("LeftButton")
ed:SetScript("OnDragStart", ed.StartMoving)
ed:SetScript("OnDragStop", ed.StopMovingOrSizing)
ed:Hide()
if ed.TitleText then ed.TitleText:SetText("Forever Ad - Message") end
tinsert(UISpecialFrames, "ForeverAdEditor")

local tip = ed:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
tip:SetPoint("TOPLEFT", 16, -32)
tip:SetText("Click in the box, then shift-click recipes to add them.  {links} = profession links.")

local msgBox = CreateFrame("EditBox", nil, ed, "InputBoxTemplate")
msgBox:SetSize(460, 24)
msgBox:SetPoint("TOPLEFT", 22, -50)
msgBox:SetAutoFocus(false)
msgBox:SetMaxLetters(400)

local count = ed:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
count:SetPoint("TOPLEFT", 18, -80)

local function UpdateCount()
  local built, missing = BuildMessage(msgBox:GetText())
  if missing then count:SetText("|cffff3333No link found for {" .. missing .. "}|r") return end
  local n = #built
  count:SetText(string.format("Real length (links count extra): %s%d|r / 255", n > 255 and "|cffff3333" or "|cff33ff33", n))
end
msgBox:SetScript("OnTextChanged", UpdateCount)

local il = ed:CreateFontString(nil, "OVERLAY", "GameFontNormal")
il:SetPoint("TOPLEFT", 18, -108)
il:SetText("Seconds between posts:")
local intBox = CreateFrame("EditBox", nil, ed, "InputBoxTemplate")
intBox:SetSize(50, 22)
intBox:SetPoint("LEFT", il, "RIGHT", 10, 0)
intBox:SetAutoFocus(false)
intBox:SetNumeric(true)
intBox:SetMaxLetters(4)

local muteBox = CreateFrame("CheckButton", nil, ed, "UICheckButtonTemplate")
muteBox:SetSize(24, 24)
muteBox:SetPoint("LEFT", intBox, "RIGHT", 20, 0)
local muteLabel = ed:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
muteLabel:SetPoint("LEFT", muteBox, "RIGHT", 2, 0)
muteLabel:SetText("Sound when ready")
muteBox:SetScript("OnClick", function(self) db.mute = not self:GetChecked() end)

local function Save()
  local txt = strtrim(msgBox:GetText() or "")
  if txt == "" then Say("message can't be empty.") return end
  local built, missing = BuildMessage(txt)
  if missing then Say("no link found for {" .. missing .. "} - shift-click that recipe into the box.") return end
  if #built > 255 then Say("too long - shorten it a bit (max 255).") return end
  db.msg = txt
  local n = tonumber(intBox:GetText())
  if n then db.interval = math.max(30, n) end
  msgBox:ClearFocus(); intBox:ClearFocus()
  Say("saved.")
end
msgBox:SetScript("OnEnterPressed", Save)
intBox:SetScript("OnEnterPressed", Save)
msgBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
intBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local saveBtn = CreateFrame("Button", nil, ed, "UIPanelButtonTemplate")
saveBtn:SetSize(90, 24)
saveBtn:SetPoint("BOTTOMRIGHT", -14, 12)
saveBtn:SetText("Save")
saveBtn:SetScript("OnClick", Save)

local testBtn = CreateFrame("Button", nil, ed, "UIPanelButtonTemplate")
testBtn:SetSize(130, 24)
testBtn:SetPoint("RIGHT", saveBtn, "LEFT", -8, 0)
testBtn:SetText("Whisper me this")
testBtn:SetScript("OnClick", function()
  local built, missing = BuildMessage(strtrim(msgBox:GetText() or ""))
  if missing then Say("no link found for {" .. missing .. "}.") return end
  SendChatMessage(built, "WHISPER", nil, ME)
end)

local defBtn = CreateFrame("Button", nil, ed, "UIPanelButtonTemplate")
defBtn:SetSize(90, 24)
defBtn:SetPoint("BOTTOMLEFT", 14, 12)
defBtn:SetText("Default")
defBtn:SetScript("OnClick", function() msgBox:SetText(DEFAULT_MSG); msgBox:SetCursorPosition(0) end)

ed:SetScript("OnShow", function()
  msgBox:SetText(db.msg or DEFAULT_MSG)
  msgBox:SetCursorPosition(0)
  intBox:SetText(tostring(Interval()))
  muteBox:SetChecked(not db.mute)
  UpdateCount()
end)

OpenEditor = function()
  if ed:IsShown() then ed:Hide() else ed:Show() end
end

-- shift-clicking a recipe while the message box has focus puts {Recipe Name} in it
local lastLink, lastTime = nil, 0
local function OnInsertLink(link)
  if type(link) ~= "string" or not ed:IsShown() or not msgBox:HasFocus() then return end
  if link == lastLink and GetTime() - lastTime < 0.1 then return end   -- avoid double insert
  lastLink, lastTime = link, GetTime()
  local name = link:match("|h%[(.-)%]|h")
  if not name then return end
  name = name:gsub("^[^:]+: ", "")          -- "Enchanting: Enchant X" -> "Enchant X"
  db.links = db.links or {}
  db.links[name:lower()] = link
  msgBox:Insert("{" .. name .. "}")
end
if ChatEdit_InsertLink then hooksecurefunc("ChatEdit_InsertLink", OnInsertLink) end
if ChatFrameUtil and ChatFrameUtil.InsertLink then hooksecurefunc(ChatFrameUtil, "InsertLink", OnInsertLink) end

----------------------------------------------------------------
-- Load
----------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON then
    ForeverAdDB = ForeverAdDB or {}
    db = ForeverAdDB
    ApplySaved()
  elseif event == "PLAYER_LOGIN" then
    LoadIcons()
  end
end)

----------------------------------------------------------------
-- Slash commands
----------------------------------------------------------------
SLASH_FOREVERAD1 = "/fad"
SlashCmdList.FOREVERAD = function(input)
  if not db then return end
  local cmd, rest = (input or ""):match("^(%S*)%s*(.-)%s*$")
  cmd = (cmd or ""):lower()
  if cmd == "" or cmd == "show" then
    db.hidden = not db.hidden
    if db.hidden then btn:Hide() else btn:Show() end
  elseif cmd == "edit" or cmd == "msg" or cmd == "config" then
    OpenEditor()
  elseif cmd == "sound" then
    db.mute = not db.mute
    Say(db.mute and "sound off." or "sound on.")
  elseif cmd == "lock" then
    db.locked = not db.locked
    Say(db.locked and "button locked." or "button unlocked - drag to move.")
  elseif cmd == "scale" and tonumber(rest) then
    db.scale = math.max(0.5, math.min(3, tonumber(rest)))
    btn:SetScale(db.scale)
    Say("scale " .. db.scale)
  elseif cmd == "reset" then
    db.pos, db.scale = nil, 1
    btn:SetScale(1)
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", 0, 200)
    Say("position and size reset.")
  else
    Say("/fad edit  - edit the message and timer (or Shift+Right-click the button)")
    Say("/fad  - show/hide the button")
    Say("/fad sound  - turn the ready sound on/off")
    Say("/fad lock  - lock/unlock dragging")
    Say("/fad scale 1.5  - make it bigger/smaller (0.5 to 3)")
    Say("/fad reset  - put it back in the middle")
  end
end
