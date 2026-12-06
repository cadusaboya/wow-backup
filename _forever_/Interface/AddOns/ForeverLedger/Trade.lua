-- Forever Ledger - Trade panel: next to the trade window, shows the enchants you can put on their item,
-- based on the mats THIS customer gave you (now or earlier in the visit). One click casts it on their item.
--
--   green  = their mats cover it
--   yellow = needs some of your mats too (shows what and how much it costs you)
--   grey   = not enough mats

local ADDON, NS = ...

local MAX = 12
local W = 260

-- item slot -> words used in enchant names ("Enchant Bracer - ...")
local SLOT_WORDS = {
  INVTYPE_WRIST = { "Bracer" }, INVTYPE_CHEST = { "Chest" }, INVTYPE_ROBE = { "Chest" },
  INVTYPE_FEET = { "Boots" }, INVTYPE_HAND = { "Gloves" }, INVTYPE_CLOAK = { "Cloak" },
  INVTYPE_SHIELD = { "Shield" }, INVTYPE_2HWEAPON = { "2H Weapon", "Weapon" },
  INVTYPE_WEAPON = { "Weapon" }, INVTYPE_WEAPONMAINHAND = { "Weapon" }, INVTYPE_WEAPONOFFHAND = { "Weapon" },
  INVTYPE_NECK = { "Necklace", "Neck" }, INVTYPE_FINGER = { "Ring" }, INVTYPE_HEAD = { "Helm", "Head" },
  INVTYPE_LEGS = { "Legs", "Leggings" }, INVTYPE_SHOULDER = { "Shoulder" },
}
local SLOT_LABEL = {
  INVTYPE_WRIST = "Bracer", INVTYPE_CHEST = "Chest", INVTYPE_ROBE = "Chest", INVTYPE_FEET = "Boots",
  INVTYPE_HAND = "Gloves", INVTYPE_CLOAK = "Cloak", INVTYPE_SHIELD = "Shield", INVTYPE_2HWEAPON = "2H Weapon",
  INVTYPE_WEAPON = "Weapon", INVTYPE_WEAPONMAINHAND = "Weapon", INVTYPE_WEAPONOFFHAND = "Off-hand",
  INVTYPE_NECK = "Necklace", INVTYPE_FINGER = "Ring", INVTYPE_HEAD = "Head", INVTYPE_LEGS = "Legs",
  INVTYPE_SHOULDER = "Shoulder",
}

----------------------------------------------------------------
-- Panel
----------------------------------------------------------------
local panel = CreateFrame("Frame", "ForeverLedgerTradePanel", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
panel:SetSize(W, 70)
panel:SetFrameStrata("HIGH")
panel:Hide()
if panel.SetBackdrop then
  panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  panel:SetBackdropColor(0.05, 0.045, 0.035, 0.96)
  panel:SetBackdropBorderColor(0.75, 0.6, 0.25, 1)
end

local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("TOPLEFT", 10, -9)
title:SetPoint("RIGHT", -10, 0)
title:SetJustifyH("LEFT")
local sub = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
sub:SetPoint("TOPLEFT", 10, -25)
sub:SetPoint("RIGHT", -10, 0)
sub:SetJustifyH("LEFT")
sub:SetWordWrap(true)

-- plain buttons, same as Pro Enchanters: OnClick calls C_TradeSkillUI.CraftEnchant (not a /cast macro,
-- enchant recipes can't be /cast by name on this client), then clicks their item (bottom trade slot)
local buttons = {}
local function MakeButton(i)
  local b = CreateFrame("Button", "ForeverLedgerEnchantBtn" .. i, panel)
  b:SetSize(W - 16, 20)
  -- same as Pro Enchanters: register both edges
  b:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
  b:SetScript("OnClick", function(self)
    local e = self.entry
    if e and e.status ~= "missing" then NS.CastOnTrade(e.recipe) end
  end)
  local bg = b:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(1, 1, 1, 0.05)
  b.bg = bg
  local hl = b:CreateTexture(nil, "HIGHLIGHT")
  hl:SetAllPoints()
  hl:SetColorTexture(1, 0.82, 0, 0.15)
  b.dot = b:CreateTexture(nil, "ARTWORK")
  b.dot:SetSize(8, 8)
  b.dot:SetPoint("LEFT", 6, 0)
  b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.text:SetPoint("LEFT", 18, 0)
  b.text:SetPoint("RIGHT", -6, 0)
  b.text:SetJustifyH("LEFT")
  b.text:SetWordWrap(false)
  b:SetScript("OnEnter", function(self)
    local e = self.entry
    if not e then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(e.recipe, 1, 0.82, 0)
    if (e.done or 0) > 0 then GameTooltip:AddLine("Done " .. e.done .. (e.done == 1 and " time" or " times"), 0.6, 0.6, 0.6) end
    for _, m in ipairs(e.mats) do
      local right
      if m.short > 0 then right = "|cffff6b6bmissing " .. m.short .. "|r"
      elseif m.mine > 0 then right = "|cffffd100" .. m.mine .. " yours|r" .. (m.theirs > 0 and (" + " .. m.theirs .. " theirs") or "")
      else right = "|cff59e673theirs|r" end
      GameTooltip:AddDoubleLine(m.need .. "x " .. m.name, right, 1, 1, 1, 1, 1, 1)
    end
    if e.status == "mine" and e.cost > 0 then
      GameTooltip:AddLine(" ")
      GameTooltip:AddDoubleLine("Your mats cost", NS.Money(e.cost), 1, 1, 1, 1, 1, 1)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(e.status == "missing" and "Not enough mats." or "Click: enchant their item", 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  b:Hide()
  return b
end
for i = 1, MAX do
  local b = MakeButton(i)
  b:SetPoint("TOPLEFT", 8, -44 - (i - 1) * 22)
  buttons[i] = b
end

local more = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
more:SetJustifyH("LEFT")

----------------------------------------------------------------
-- What can we make?
----------------------------------------------------------------
local function TheirItemSlot()
  local link = (NS.Try and NS.Try(GetTradeTargetItemLink, 7))
  if not link then return nil end
  local equipLoc
  if C_Item and C_Item.GetItemInfoInstant then
    local _, _, _, loc = NS.Try(C_Item.GetItemInfoInstant, link)
    equipLoc = loc
  end
  if not equipLoc and GetItemInfoInstant then
    local _, _, _, loc = NS.Try(GetItemInfoInstant, link)
    equipLoc = loc
  end
  if not equipLoc then equipLoc = select(9, NS.Try(GetItemInfo, link)) end
  return equipLoc, link
end

local function MatchesSlot(recipe, equipLoc)
  local words = SLOT_WORDS[equipLoc]
  if not words then return false end
  for _, w in ipairs(words) do
    if recipe:find("^Enchant " .. w .. " %-") then
      -- "Weapon" must not match 2H-only enchants on a one-hander
      if w == "Weapon" and recipe:find("^Enchant 2H") and equipLoc ~= "INVTYPE_2HWEAPON" then return false end
      return true
    end
  end
  return false
end

-- mats this customer has given you this visit + what's in the trade window right now
local function TheirMats(who)
  local t = {}
  local pool = NS.PoolFor and NS.PoolFor(who)
  if pool then for name, q in pairs(pool.items) do t[name] = (t[name] or 0) + q end end
  local tr = NS.GetTrade()
  if tr and tr.snap then
    for _, it in ipairs(tr.snap.theirs or {}) do t[it.name] = (t[it.name] or 0) + it.qty end
  end
  return t
end

-- your own mats = in bags minus anything customers gave you that isn't settled
local function MyMats()
  local mine = {}
  for _, m in ipairs(NS.BagMats and select(1, NS.BagMats()) or {}) do mine[m.name] = m.mine end
  return mine
end

local function Evaluate(who, equipLoc)
  local recipes = NS.db.recipeMats or {}
  local theirs, mine = TheirMats(who), MyMats()
  local list = {}
  -- mats weigh by AH value (0.5g if a mat has no price), so 3 Essences count more than 3 Dust
  local function Wt(name) return NS.PriceByName(name) or 5000 end
  local givenVal = 0
  for name, q in pairs(theirs) do givenVal = givenVal + Wt(name) * q end
  for recipe, need in pairs(recipes) do
    if recipe:find("^Enchant") then
      local slotOK = equipLoc and MatchesSlot(recipe, equipLoc)
      local e = { recipe = recipe, short = recipe:gsub("^Enchant ", ""), mats = {}, cost = 0, usesTheirs = false }
      local missing, usesMine = false, false
      local valAll, valTheirs = 0, 0
      for name, q in pairs(need) do
        local th = math.min(q, theirs[name] or 0)
        local my = math.min(q - th, mine[name] or 0)
        local sh = q - th - my
        if th > 0 then e.usesTheirs = true end
        if my > 0 then
          usesMine = true
          local p = NS.PriceByName(name)
          if p then e.cost = e.cost + p * my end
        end
        if sh > 0 then missing = true end
        valAll, valTheirs = valAll + Wt(name) * q, valTheirs + Wt(name) * th
        e.mats[#e.mats + 1] = { name = name, need = q, theirs = th, mine = my, short = sh }
      end
      e.status = missing and "missing" or usesMine and "mine" or "theirs"
      -- in 5% steps, so near-equal matches go by the next rule:
      -- use   = how much of the mats THEY GAVE this enchant uses (what they came for)
      -- share = how much of THIS ENCHANT their mats cover (the rest is yours)
      e.use = givenVal > 0 and math.floor(valTheirs / givenVal * 20 + 0.5) or 0
      e.share = valAll > 0 and math.floor(valTheirs / valAll * 20 + 0.5) or 0
      -- show: enchants for their item, or (no item yet) enchants their mats are clearly for
      if slotOK or (not equipLoc and e.usesTheirs) then list[#list + 1] = e end
    end
  end
  -- how many times you've done each enchant (your saved trades), so your usual ones come first
  local done = {}
  for _, r in ipairs(NS.db.records or {}) do
    if r.kind == "enchant" and r.what then done[r.what] = (done[r.what] or 0) + 1 end
  end
  for _, e in ipairs(list) do e.done = done[e.short] or 0 end
  -- 1) ones you can make (their mats and/or yours) before "not enough mats"
  -- 2) uses their mats
  -- 3) they gave mats: uses most of what they gave (what they came for) > most complete > cheapest for you
  -- 4) your most done  5) name
  table.sort(list, function(a, b)
    local ma, mb = a.status == "missing", b.status == "missing"
    if ma ~= mb then return mb end
    if a.usesTheirs ~= b.usesTheirs then return a.usesTheirs end
    if a.usesTheirs then
      if a.use ~= b.use then return a.use > b.use end
      if a.share ~= b.share then return a.share > b.share end
      if a.cost ~= b.cost then return a.cost < b.cost end
    end
    if a.done ~= b.done then return a.done > b.done end
    return a.short < b.short
  end)
  return list
end

----------------------------------------------------------------
-- Cast: craft the enchant from your Enchanting window, then put it on their item
----------------------------------------------------------------
local Try = function(...) return NS.Try(...) end

local function ApplyToTheirItem()
  -- the enchant is waiting for a target: click their item (bottom slot of the trade window)
  if SpellIsTargeting and not SpellIsTargeting() then return false end
  if ClickTargetTradeButton then
    ClickTargetTradeButton(7)
    return true
  end
  local btn = _G["TradeRecipientItem7ItemButton"]
  if btn and btn.Click then btn:Click() return true end
  return false
end

-- recipe name -> recipe spell ID (saved when the Enchanting window was scanned; else the built-in
-- list in SpellIDs.lua; else ask the spellbook)
local function RecipeSpellID(recipe)
  local id = NS.db and NS.db.recipeIDs and NS.db.recipeIDs[recipe]
  if id then return id end
  id = NS.SPELL_IDS and NS.SPELL_IDS[recipe]
  if id then return id end
  if C_Spell and C_Spell.GetSpellInfo then
    local si = Try(C_Spell.GetSpellInfo, recipe)
    if type(si) == "table" and si.spellID then return si.spellID end
  end
  return nil
end

function NS.CastOnTrade(recipe)
  -- 0) what Pro Enchanters does: CraftEnchant puts the enchant on the cursor (no window needed),
  --    then clicking the bottom trade slot applies it to their item
  local id = RecipeSpellID(recipe)
  if id and C_TradeSkillUI and C_TradeSkillUI.CraftEnchant then
    C_TradeSkillUI.CraftEnchant(id, 1, nil, nil)
    local btn = _G["TradeRecipientItem7ItemButton"]
    if btn then btn:Click() end
    if NS.debug then NS.Say("CraftEnchant " .. id .. " (" .. recipe .. ") on their item.") end
    return
  end

  local how
  -- 1) classic Enchanting window (Craft)
  if not how and GetNumCrafts and DoCraft then
    for i = 1, (tonumber(Try(GetNumCrafts)) or 0) do
      if Try(GetCraftInfo, i) == recipe then DoCraft(i); how = "craft window" break end
    end
  end
  -- 2) newer profession window
  if not how and C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.CraftRecipe then
    for _, rid in ipairs(Try(C_TradeSkillUI.GetAllRecipeIDs) or {}) do
      local ri = Try(C_TradeSkillUI.GetRecipeInfo, rid)
      if type(ri) == "table" and ri.name == recipe then
        C_TradeSkillUI.CraftRecipe(rid, 1); how = "profession window" break
      end
    end
  end
  -- 3) older trade skill window
  if not how and GetNumTradeSkills and DoTradeSkill then
    for i = 1, (tonumber(Try(GetNumTradeSkills)) or 0) do
      if Try(GetTradeSkillInfo, i) == recipe then DoTradeSkill(i, 1); how = "trade skill window" break end
    end
  end
  if not how then
    NS.Say("couldn't cast " .. recipe .. ". If this keeps happening, open your Enchanting window and click again.")
    return
  end
  if ApplyToTheirItem() then
    if NS.debug then NS.Say("cast " .. recipe .. " via " .. how .. " on their item.") end
  else
    NS.Say("started " .. recipe .. " (" .. how .. ") but couldn't target their item - click their item in the bottom trade slot.")
  end
end

----------------------------------------------------------------
-- Draw
----------------------------------------------------------------
local COLORS = { theirs = { 0.35, 0.9, 0.45 }, mine = { 1, 0.82, 0 }, missing = { 0.45, 0.45, 0.45 } }

local pendingRefresh = false
local function Refresh()
  if not NS.db or not panel:IsShown() then return end
  if InCombatLockdown and InCombatLockdown() then pendingRefresh = true return end
  local tr = NS.GetTrade()
  local who = tr and tr.partner or "?"
  local equipLoc = TheirItemSlot()

  if not next(NS.db.recipeMats or {}) then
    title:SetText("Forever Ledger")
    sub:SetText("|cffff6b6bOpen your Enchanting window once|r so I know your enchants and their mats.")
    for _, b in ipairs(buttons) do b:Hide() end
    more:SetText("")
    panel:SetHeight(64)
    return
  end

  local list = Evaluate(who, equipLoc)
  if equipLoc then
    title:SetText("Enchants for " .. who .. "'s |cffffffff" .. (SLOT_LABEL[equipLoc] or "item") .. "|r")
  else
    title:SetText("Enchants for " .. who)
  end
  local th = TheirMats(who)
  local parts = {}
  for name, q in pairs(th) do parts[#parts + 1] = q .. "x " .. name end
  table.sort(parts)
  sub:SetText((#parts > 0 and ("Their mats: |cff59e673" .. table.concat(parts, ", ") .. "|r") or "|cff999999No mats from them yet|r")
    .. (equipLoc and "\n|cff999999Click an enchant to put it on their item|r"
        or "\n|cff999999Put their item in the bottom slot to see only enchants for it|r"))
  local subH = 28
  if #parts > 2 then subH = subH + 12 end
  for i, b in ipairs(buttons) do
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", 8, -(30 + subH) - (i - 1) * 22)
    local e = list[i]
    b.entry = e
    if e then
      local c = COLORS[e.status]
      b.dot:SetColorTexture(c[1], c[2], c[3], 1)
      local tag = e.status == "theirs" and "|cff59e673their mats|r"
        or e.status == "mine" and ("|cffffd100+ yours " .. (e.cost > 0 and NS.Money(e.cost) or "") .. "|r")
        or "|cff777777missing mats|r"
      b.text:SetText((e.status == "missing" and "|cff999999" or "") .. e.short .. (e.status == "missing" and "|r" or "") .. "  " .. tag)
      b:Show()
    else
      b:Hide()
    end
  end
  local shown = math.min(#list, MAX)
  more:ClearAllPoints()
  more:SetPoint("TOPLEFT", 10, -(30 + subH) - shown * 22 - 2)
  if #list == 0 then
    more:SetText(equipLoc and "You don't know enchants for this slot." or "Nothing matches their mats yet.")
  elseif #list > MAX then
    more:SetText("+" .. (#list - MAX) .. " more (not enough room)")
  else
    more:SetText("")
  end
  panel:SetHeight(30 + subH + math.max(1, shown) * 22 + 22)
end
NS.RefreshTradePanel = Refresh

local function Place()
  panel:ClearAllPoints()
  if TradeFrame and TradeFrame:IsShown() then
    panel:SetPoint("TOPLEFT", TradeFrame, "TOPRIGHT", 4, -10)
  else
    panel:SetPoint("CENTER", 300, 0)
  end
end

----------------------------------------------------------------
-- Events
----------------------------------------------------------------
local ev = CreateFrame("Frame")
for _, e in ipairs({ "TRADE_SHOW", "TRADE_CLOSED", "TRADE_TARGET_ITEM_CHANGED", "TRADE_PLAYER_ITEM_CHANGED",
  "TRADE_ACCEPT_UPDATE", "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event)
  if event == "TRADE_SHOW" then
    if NS.db and NS.db.ui and NS.db.ui.hideTradePanel then return end
    if InCombatLockdown and InCombatLockdown() then pendingRefresh = true return end
    Place()
    panel:Show()
    C_Timer.After(0.2, Refresh)          -- let the snapshot / name settle first
  elseif event == "TRADE_CLOSED" then
    if not (InCombatLockdown and InCombatLockdown()) then panel:Hide() end
  elseif event == "PLAYER_REGEN_ENABLED" then
    if pendingRefresh then pendingRefresh = false; Refresh() end
  else
    if panel:IsShown() then C_Timer.After(0.1, Refresh) end
  end
end)

-- /fl trade : turn the panel on/off
local old = SlashCmdList.FOREVERLEDGER
SlashCmdList.FOREVERLEDGER = function(input)
  if strtrim((input or ""):lower()) == "trade" then
    NS.db.ui.hideTradePanel = not NS.db.ui.hideTradePanel
    NS.Say("trade panel " .. (NS.db.ui.hideTradePanel and "off" or "on"))
    if NS.db.ui.hideTradePanel then panel:Hide() end
    return
  end
  old(input)
end
NS._Evaluate = Evaluate
