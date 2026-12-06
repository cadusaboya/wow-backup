-- Forever Ledger - Core: watches trades and your bags, works out what you earned and what your mats cost.
--
-- How a trade is counted:
--   * an enchant cast on their item in the trade window  -> "enchant" (payment or tip)
--   * you gave them items for gold                       -> "sale"
--   * gold only, no enchant / items                      -> "tip" (merged into their last enchant if recent)
--   * you paid gold                                       -> "spent"
-- Mats cost = your own mats used by enchants done in the trade window, valued with Auctionator.
-- Mats the customer traded you (within 30 min) are free, they don't count as a cost.

local ADDON, NS = ...
NS = NS or {}

local PROVIDED_MINUTES = 30      -- customer mats stay "theirs" this long
NS.PROVIDED_MINUTES = PROVIDED_MINUTES
local TIP_MERGE_MINUTES = 10     -- a gold-only trade after an enchant counts as that enchant's tip
local KEEP_DAYS = 60             -- records older than this are dropped

local db
NS.version = "1.0"

local function Say(t) print("|cffffd100Forever Ledger:|r " .. t) end
NS.Say = Say

----------------------------------------------------------------
-- Saved data
----------------------------------------------------------------
local function InitDB()
  ForeverLedgerDB = ForeverLedgerDB or {}
  db = ForeverLedgerDB
  db.records  = db.records or {}     -- every trade we counted
  db.sessions = db.sessions or {}    -- finished sessions
  db.ui       = db.ui or {}
  db.reagents = db.reagents or {}    -- itemName -> true : everything your Enchanting recipes use
  db.recipeMats = db.recipeMats or {} -- recipe name -> { [itemName] = qty }
  db.craftMats = db.craftMats or {}
  db.recipeIDs = db.recipeIDs or {}   -- enchant recipe name -> recipe spell ID (for one-click casting)
  if db.thanksMsg == nil then db.thanksMsg = "Tyvm for the {tip} tip, {name}! :D" end   -- "" = off
  db.itemIDs = db.itemIDs or {}       -- item name -> id (so things no longer in your bags can still be priced)   -- other professions (e.g. Tailoring): item you make -> its mats
  -- drop very old records
  local cutoff = time() - KEEP_DAYS * 86400
  for i = #db.records, 1, -1 do
    if (db.records[i].t or 0) < cutoff then table.remove(db.records, i) end
  end
  NS.db = db
end

----------------------------------------------------------------
-- Prices (Auctionator)
----------------------------------------------------------------
local function Price(itemID, link)
  local api = Auctionator and Auctionator.API and Auctionator.API.v1
  if api then
    if itemID and api.GetAuctionPriceByItemID then
      local ok, p = pcall(api.GetAuctionPriceByItemID, ADDON, itemID)
      if ok and p then return p end
    end
    if link and api.GetAuctionPriceByItemLink then
      local ok, p = pcall(api.GetAuctionPriceByItemLink, ADDON, link)
      if ok and p then return p end
    end
  end
  return nil
end
NS.Price = Price
NS.HasAuctionator = function() return Auctionator and Auctionator.API and Auctionator.API.v1 and true or false end

----------------------------------------------------------------
-- Bags
----------------------------------------------------------------
local itemNames, itemLinks = {}, {}

-- call an API safely (a game update can rename/remove things); nil if it's gone or errors
local function Pack(...) return { n = select("#", ...), ... } end
local function Try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = Pack(pcall(fn, ...))
  if not r[1] then return nil end
  return unpack(r, 2, r.n)                     -- keeps nils in the middle (e.g. 6th return value)
end
NS.Try = Try

local function NumSlots(bag)
  local n = C_Container and Try(C_Container.GetContainerNumSlots, bag)
  if n == nil then n = Try(GetContainerNumSlots, bag) end
  return tonumber(n) or 0
end

local function SlotInfo(bag, slot)
  local info = C_Container and Try(C_Container.GetContainerItemInfo, bag, slot)
  if type(info) == "table" then
    local link = info.hyperlink or info.itemLink
    local id = info.itemID or (link and tonumber(link:match("item:(%d+)")))
    return id, info.stackCount or info.count or info.quantity, link
  end
  local _, count, _, _, _, _, link, _, _, id = Try(GetContainerItemInfo, bag, slot)
  if link and not id then id = tonumber(link:match("item:(%d+)")) end
  return id, count, link
end

-- exact total of an item in your bags (the game's own count, not the slot-by-slot one)
local function BagCount(id)
  local n = C_Item and Try(C_Item.GetItemCount, id, false, false, false)
  if n == nil then n = Try(GetItemCount, id, false) end
  return tonumber(n)
end

local LAST_BAG = math.max(5, tonumber(NUM_TOTAL_EQUIPPED_BAG_SLOTS) or 0, (tonumber(NUM_BAG_SLOTS) or 4) + 1)
NS.diagBags = {}

local function ScanBags()
  local counts = {}
  wipe(NS.diagBags)
  for bag = 0, LAST_BAG do
    local slots = NumSlots(bag)
    if slots > 0 then NS.diagBags[bag] = slots end
    for slot = 1, slots do
      local id, count, link = SlotInfo(bag, slot)
      if id then
        counts[id] = (counts[id] or 0) + (tonumber(count) or 1)
        if link then
          itemLinks[id] = link
          itemNames[id] = itemNames[id] or link:match("%[(.-)%]")
          if db and db.itemIDs and itemNames[id] then db.itemIDs[itemNames[id]] = id end
        end
      end
    end
  end
  -- trust the game's total when it has one (fixes wrong stack sizes after client changes)
  for id in pairs(counts) do
    local exact = BagCount(id)
    if exact and exact > 0 then counts[id] = exact end
  end
  return counts
end

local function ItemName(id)
  if itemNames[id] then return itemNames[id] end
  local n = GetItemInfo and GetItemInfo(id)
  if n then itemNames[id] = n end
  return n or ("item " .. id)
end
NS.ItemName = ItemName

----------------------------------------------------------------
-- Customer-provided mats
----------------------------------------------------------------
-- per customer: db.provided[name] = { last = time, items = { [itemName] = qty } }
-- saved, so a /reload doesn't lose them. Whatever is left when the visit ends is yours: profit.
local function Pool(who)
  db.provided = db.provided or {}
  local p = db.provided[who or "?"]
  if not p then p = { last = time(), items = {} }; db.provided[who or "?"] = p end
  return p
end

local function AddProvided(name, qty, who)
  local p = Pool(who)
  p.items[name] = (p.items[name] or 0) + qty
  p.last = time()
  p.gave = true          -- this customer gave you mats during this visit
end

-- take from this customer's mats first, then anyone else's recent mats
local function TakeProvided(name, qty, who)
  local used = 0
  local function from(p)
    local have = p.items[name] or 0
    local u = math.min(have, qty - used)
    if u > 0 then
      p.items[name] = have - u
      if p.items[name] <= 0 then p.items[name] = nil end
      used = used + u
    end
  end
  db.provided = db.provided or {}
  -- ONLY this customer's mats. Someone else's leftovers never pay for this enchant.
  if db.provided[who or "?"] then from(db.provided[who or "?"]) end
  return used
end

local function Touch(who)
  if db.provided and db.provided[who or "?"] then db.provided[who or "?"].last = time() end
end

----------------------------------------------------------------
-- Session
----------------------------------------------------------------
local function SessionElapsed(s)
  s = s or db.session
  if not s then return 0 end
  return (s.elapsed or 0) + (s.runningSince and (time() - s.runningSince) or 0)
end
NS.SessionElapsed = SessionElapsed

function NS.SessionState()
  local s = db.session
  if not s then return "off" end
  return s.runningSince and "live" or "paused"
end

function NS.StartSession(name)
  if db.session then
    if not db.session.runningSince then db.session.runningSince = time() end   -- resume
    return
  end
  db.session = { id = time(), name = name or "Enchanting", started = time(), elapsed = 0, runningSince = time(),
                 zone = GetRealZoneText and GetRealZoneText() or "" }
end

function NS.PauseSession()
  local s = db.session
  if s and s.runningSince then
    s.elapsed = (s.elapsed or 0) + (time() - s.runningSince)
    s.runningSince = nil
  end
end

function NS.SessionTotals(s)
  s = s or db.session
  local t = { earned = 0, mats = 0, net = 0, enchants = 0 }
  if not s then return t end
  for _, r in ipairs(db.records) do
    if r.sid == s.id then
      if (r.gold or 0) > 0 then t.earned = t.earned + r.gold end
      t.mats = t.mats + (r.mats or 0) + ((r.gold or 0) < 0 and -r.gold or 0)
      if r.kind == "enchant" then t.enchants = t.enchants + 1 end
    end
  end
  t.net = t.earned - t.mats
  return t
end

function NS.StopSession()
  local s = db.session
  if not s then return end
  NS.PauseSession()
  local t = NS.SessionTotals(s)
  table.insert(db.sessions, 1, { name = s.name, zone = s.zone, started = s.started, duration = s.elapsed or 0,
    earned = t.earned, mats = t.mats, net = t.net, enchants = t.enchants })
  while #db.sessions > 100 do table.remove(db.sessions) end
  db.session = nil
end

function NS.RenameSession(name)
  if db.session and name and name ~= "" then db.session.name = name end
end

----------------------------------------------------------------
-- Recording
----------------------------------------------------------------
local function ActiveSessionID()
  local s = db.session
  return (s and s.runningSince) and s.id or nil
end

local function AddRecord(r)
  r.t = r.t or time()
  r.sid = r.sid or ActiveSessionID()
  local i = #db.records
  while i > 0 and db.records[i].t > r.t do i = i - 1 end
  table.insert(db.records, i + 1, r)
  if NS.OnChange then NS.OnChange() end
  return r
end
NS.AddRecord = AddRecord

-- fix a record by hand: "the customer gave me these mats" (cost 0) <-> back to your mats
-- answer "whose mats were these?" for a pending enchant
function NS.ResolvePending(r, mine)
  if not r.pendingMats then return end
  for _, m in pairs(r.matsList or {}) do
    if (m.pending or 0) > 0 then
      if mine then m.own, m.cost = (m.own or 0) + m.pending, (m.cost or 0) + (m.pendingCost or 0) end
      m.pending, m.pendingCost = nil, nil
    end
  end
  if mine then r.mats = (r.mats or 0) + r.pendingMats else r.theirMats = true end
  r.pendingMats = nil
  if NS.OnChange then NS.OnChange() end
end

function NS.ToggleTheirMats(r)
  if r.theirMats then
    r.mats, r.theirMats = r.matsBefore or 0, nil
  else
    r.matsBefore, r.mats, r.theirMats = r.mats or 0, 0, true
  end
  if NS.OnChange then NS.OnChange() end
end

function NS.DeleteRecord(r)
  for i, x in ipairs(db.records) do
    if x == r then table.remove(db.records, i) break end
  end
  if NS.OnChange then NS.OnChange() end
end

-- totals for records since a time
function NS.Totals(since)
  local t = { enchant = 0, sale = 0, tip = 0, spent = 0, kept = 0, mats = 0, count = 0, pending = 0, pendingCount = 0,
              byEnchant = {}, byMat = {}, records = {} }
  for _, r in ipairs(db.records) do
    if r.t >= since then
      table.insert(t.records, r)
      local g = r.gold or 0
      if r.kind == "enchant" then t.enchant = t.enchant + g; t.count = t.count + 1
      elseif r.kind == "sale" then t.sale = t.sale + g
      elseif r.kind == "tip" then t.tip = t.tip + g
      elseif r.kind == "spent" then t.spent = t.spent - g
      elseif r.kind == "kept" then t.kept = t.kept + g end
      t.mats = t.mats + (r.mats or 0)
      if r.noPrice and not r.pendingMats then t.noPrice = true end
      if r.pendingMats then t.pending = t.pending + r.pendingMats; t.pendingCount = t.pendingCount + 1 end
      if r.kind == "enchant" then
        local key = r.what or "?"
        local e = t.byEnchant[key] or { name = key, done = 0, earned = 0, mats = 0 }
        e.done, e.earned, e.mats = e.done + 1, e.earned + g, e.mats + (r.mats or 0)
        t.byEnchant[key] = e
      end
      for name, m in pairs(r.matsList or {}) do
        local x = t.byMat[name] or { name = name, qty = 0, cost = 0 }
        x.qty, x.cost = x.qty + (m.qty or 0), x.cost + (m.cost or 0)
        t.byMat[name] = x
      end
    end
  end
  t.income = t.enchant + t.sale + t.tip + t.kept
  t.net = t.income - t.mats - t.spent
  return t
end

----------------------------------------------------------------
-- Trade tracking
----------------------------------------------------------------
local trade          -- the open trade
local finishing      -- a completed trade, collecting bag changes for a moment
local lastBags = {}

-- full name of a unit: WoW Forever names have two parts ("Chungo Lastname"); UnitName gives only the first
local function FullName(unit, shownText)
  local n, r = UnitName and UnitName(unit)
  if not n or n == "" or n == UNKNOWNOBJECT or n == "Unknown" then return nil end
  local best = n
  local function consider(x)
    if type(x) == "string" and #x > #best and x:sub(1, #n) == n then best = x end
  end
  consider(GetUnitName and GetUnitName(unit, true))
  if type(r) == "string" and r ~= "" then consider(n .. " " .. r) end
  consider(shownText)
  return best
end
NS.FullName = FullName

-- full names seen in chat ("Chungo" -> "Chungo Lastname"), in case the game only gives the first part
local seenNames = {}
NS.seenNames = seenNames

local function PartnerName()
  local n = FullName("NPC", TradeFrameRecipientNameText and TradeFrameRecipientNameText:GetText())
  if n and not n:find(" ") then
    local full = seenNames[n:lower()]
    if full then n = full end
  end
  return n
end

-- one trade slot -> name, qty, enchantment, link (works whether the game returns values or a table)
local function TradeSlot(target, i)
  local fn = target and (GetTradeTargetItemInfo or (C_TradeInfo and C_TradeInfo.GetTradeTargetItemInfo))
                     or (GetTradePlayerItemInfo or (C_TradeInfo and C_TradeInfo.GetTradePlayerItemInfo))
  local linkFn = target and (GetTradeTargetItemLink or (C_TradeInfo and C_TradeInfo.GetTradeTargetItemLink))
                         or (GetTradePlayerItemLink or (C_TradeInfo and C_TradeInfo.GetTradePlayerItemLink))
  local a, b, c, d, e, f, g, h = Try(fn, i)
  local name, qty, ench
  if type(a) == "table" then
    name, qty = a.name or a.itemName, a.numItems or a.quantity or a.count or a.stackCount
    ench = a.enchantment
  else
    name, qty = a, c
    -- the enchant is the first text value after quality (5th-8th); true/false values are skipped
    for _, v in ipairs({ e or false, f or false, g or false, h or false }) do
      if type(v) == "string" and v ~= "" and v ~= name then ench = v break end
    end
  end
  if type(ench) ~= "string" or ench == "" then ench = nil end
  local link = Try(linkFn, i)
  if not name and link then name = link:match("%[(.-)%]") end
  return name, tonumber(qty) or 1, ench, link
end

local function TradeSnapshot()
  if not trade then return end
  -- the name can be wrong/empty the moment the window opens: refresh it while the trade is open
  local n = PartnerName()
  if n then trade.partner = n
  elseif not trade.partner and TradeFrameRecipientNameText then trade.partner = TradeFrameRecipientNameText:GetText() end
  local s = { mine = {}, theirs = {} }
  for i = 1, 6 do
    local name, qty, _, link = TradeSlot(false, i)
    if name then table.insert(s.mine, { name = name, qty = qty, link = link }) end
    local tname, tqty = TradeSlot(true, i)
    if tname then table.insert(s.theirs, { name = tname, qty = tqty }) end
  end
  -- slot 7 = "will not be traded": their item that you enchant
  local _, _, enchantment = TradeSlot(true, 7)
  s.enchantText = enchantment
  s.theirMoney = tonumber(Try(GetTargetTradeMoney) or Try(C_TradeInfo and C_TradeInfo.GetTargetTradeMoney)) or 0
  s.myMoney = tonumber(Try(GetPlayerTradeMoney) or Try(C_TradeInfo and C_TradeInfo.GetPlayerTradeMoney)) or 0
  -- the game empties the trade window when it completes: never let that wipe what we saw
  local old = trade.snap
  if old then
    local function merge(newList, oldList)
      local byName = {}
      for _, it in ipairs(newList) do byName[it.name] = it end
      for _, it in ipairs(oldList) do
        local cur = byName[it.name]
        if not cur then table.insert(newList, it); byName[it.name] = it
        end                               -- still there: keep the CURRENT amount
      end
    end
    merge(s.mine, old.mine)
    merge(s.theirs, old.theirs)
    s.enchantText = s.enchantText or old.enchantText
    if (s.theirMoney or 0) == 0 then s.theirMoney = old.theirMoney end
    if (s.myMoney or 0) == 0 then s.myMoney = old.myMoney end
  end
  trade.snap = s
end


local function ShortEnchant(name)
  if not name then return nil end
  return (name:gsub("^Enchant ", ""))
end

-- what your own mats cost, after taking out what the customer gave you
-- gave = did this customer give you any mats this visit?
--   no  -> every mat used is yours: counted as a cost right away
--   yes -> what their mats covered is free; anything beyond that is "pending" (amounts didn't add up)
local function CostOfConsumed(consumed, who, gave)
  local total, list, missing, pendingTotal = 0, {}, false, 0
  for key, qty in pairs(consumed) do
    local id = type(key) == "number" and key or nil
    local name = id and ItemName(id) or key
    if not id then for iid, n in pairs(itemNames) do if n == name then id = iid break end end end
    local free = TakeProvided(name, qty, who)
    local paid = qty - free
    local price = id and Price(id, itemLinks[id]) or nil
    local value = 0
    if paid > 0 then
      if price then value = price * paid else missing = true end
    end
    if gave and paid > 0 then
      pendingTotal = pendingTotal + value
      list[name] = { qty = qty, own = 0, pending = paid, pendingCost = value, cost = 0,
                     noPrice = (not price) or nil }
    else
      total = total + value
      list[name] = { qty = qty, own = paid, cost = value, noPrice = (paid > 0 and not price) or nil }
    end
  end
  return total, list, missing, pendingTotal
end

local function SpellName(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellName then
    local n = C_Spell.GetSpellName(id)
    if n then return n end
  end
  if GetSpellInfo then
    local a = GetSpellInfo(id)
    if type(a) == "table" then return a.name end
    return a
  end
end

-- enchanting materials (used to recognize an enchant even if the cast wasn't seen)
local MAT_WORDS = { "Dust", "Essence", "Shard", "Nexus Crystal", "Righteous Orb", "Rod", "Sapphire", "Ruby",
  "Emerald", "Diamond", "Pearl", "Topaz", "Citrine", "Opal", "Crystal", "Elemental", "Primal" }
local function IsEnchantMat(name)
  if not name or name:find("^Conjured") then return false end
  if db and next(db.reagents) then return db.reagents[name] or false end   -- your real recipe list
  for _, w in ipairs(MAT_WORDS) do if name:find(w, 1, true) then return true end end   -- until it's loaded
  return false
end
NS.IsEnchantMat = IsEnchantMat

----------------------------------------------------------------
-- Read the reagents of every Enchanting recipe you know (when the window is open)
----------------------------------------------------------------
local function ItemNameByID(id)
  if C_Item and C_Item.GetItemNameByID then
    local n = C_Item.GetItemNameByID(id)
    if n then return n end
  end
  return GetItemInfo and GetItemInfo(id)
end

-- Other professions (Tailoring...): remember what each thing you make costs in mats,
-- so selling it (e.g. a Loom) subtracts those mats.
local function ScanOtherCrafts()
  if not db then return end
  local n = 0
  local function save(recipe, reagents)
    if recipe and next(reagents) then db.craftMats[recipe] = reagents; n = n + 1 end
  end
  if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeSchematic then
    local info = Try(C_TradeSkillUI.GetBaseProfessionInfo)
    local prof = type(info) == "table" and info.professionName or nil
    if prof and prof ~= "Enchanting" then
      for _, rid in ipairs(Try(C_TradeSkillUI.GetAllRecipeIDs) or {}) do
        local ri = Try(C_TradeSkillUI.GetRecipeInfo, rid)
        if type(ri) == "table" and ri.learned ~= false and ri.name then
          local sch = Try(C_TradeSkillUI.GetRecipeSchematic, rid, false)
          local r = {}
          for _, slot in ipairs(sch and sch.reagentSlotSchematics or {}) do
            local x = slot.reagents and slot.reagents[1]
            local nm = x and x.itemID and ItemNameByID(x.itemID)
            if nm then r[nm] = slot.quantityRequired or 1; db.itemIDs[nm] = x.itemID end
          end
          save(ri.name, r)
        end
      end
    end
  end
  if n == 0 and GetNumTradeSkills then
    local prof = Try(GetTradeSkillLine)
    if prof and prof ~= "Enchanting" then
      for i = 1, (tonumber(Try(GetNumTradeSkills)) or 0) do
        local name, kind = Try(GetTradeSkillInfo, i)
        if name and kind ~= "header" and kind ~= "subheader" then
          local r = {}
          for j = 1, (tonumber(Try(GetTradeSkillNumReagents, i)) or 0) do
            local rn, _, cnt = Try(GetTradeSkillReagentInfo, i, j)
            local link = Try(GetTradeSkillReagentItemLink, i, j)
            rn = rn or (link and link:match("%[(.-)%]"))
            if rn then
              r[rn] = tonumber(cnt) or 1
              local id = link and tonumber(link:match("item:(%d+)"))
              if id then db.itemIDs[rn] = id end
            end
          end
          save(name, r)
        end
      end
    end
  end
  if n > 0 and NS.debug then print("|cff88ccffFL debug:|r saved mats for " .. n .. " other recipes") end
end
NS.ScanOtherCrafts = ScanOtherCrafts

local ScanRecipes
ScanRecipes = function()
  if not db then return end
  local prof
  local found, recipes = {}, {}
  local function add(recipe, reagent, qty)
    if not reagent or reagent == "" then return end
    found[reagent] = true
    if recipe then
      recipes[recipe] = recipes[recipe] or {}
      recipes[recipe][reagent] = qty or 1
    end
  end
  -- newer clients
  if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeSchematic then
    local info = Try(C_TradeSkillUI.GetBaseProfessionInfo)
    prof = type(info) == "table" and info.professionName or nil
    if prof == "Enchanting" then
      for _, rid in ipairs(Try(C_TradeSkillUI.GetAllRecipeIDs) or {}) do
        local ri = Try(C_TradeSkillUI.GetRecipeInfo, rid)
        if type(ri) ~= "table" then ri = nil end
        if not ri or ri.learned ~= false then
          if ri and ri.name then db.recipeIDs[ri.name] = rid end   -- a recipe ID is its spell ID
          local sch = Try(C_TradeSkillUI.GetRecipeSchematic, rid, false)
          for _, slot in ipairs(sch and sch.reagentSlotSchematics or {}) do
            local r = slot.reagents and slot.reagents[1]
            if r and r.itemID then add(ri and ri.name, ItemNameByID(r.itemID), slot.quantityRequired) end
          end
        end
      end
    end
  end
  local diag = { modern = 0, tradeskill = 0, craft = 0 }
  for _ in pairs(recipes) do diag.modern = diag.modern + 1 end
  -- profession name, or nil if the game no longer tells us (then trust "Enchant ..." recipe names)
  local function IsEnchanting(p) return p == nil or p == "" or p == "Enchanting" end
  local missingNames = 0
  local function reagentName(name, link)
    local lid = link and tonumber(link:match("item:(%d+)"))
    if (not name or name == "") and link then
      name = link:match("%[(.-)%]")
      local id = tonumber(link:match("item:(%d+)"))
      if not name and id then name = ItemNameByID(id) end
    end
    if not name or name == "" then missingNames = missingNames + 1 end
    if name and lid then db.itemIDs[name] = lid end
    return name
  end

  -- older trade skill window
  if GetNumTradeSkills and (GetTradeSkillReagentInfo or GetTradeSkillReagentItemLink) then
    local p = Try(GetTradeSkillLine)
    if IsEnchanting(p) then
      for i = 1, (tonumber(Try(GetNumTradeSkills)) or 0) do
        local name, kind = Try(GetTradeSkillInfo, i)
        if name and kind ~= "header" and kind ~= "subheader" and (p == "Enchanting" or name:find("^Enchant")) then
          diag.tradeskill = diag.tradeskill + 1
          for j = 1, (tonumber(Try(GetTradeSkillNumReagents, i)) or 0) do
            local rn, _, cnt = Try(GetTradeSkillReagentInfo, i, j)
            add(name, reagentName(rn, Try(GetTradeSkillReagentItemLink, i, j)), cnt)
          end
        end
      end
    end
  end
  -- classic Enchanting "craft" window
  if GetNumCrafts and (GetCraftReagentInfo or GetCraftReagentItemLink) then
    local p = Try(GetCraftDisplaySkillLine) or Try(GetCraftSkillLine, 1)
    if IsEnchanting(p) then
      for i = 1, (tonumber(Try(GetNumCrafts)) or 0) do
        local name, _, kind = Try(GetCraftInfo, i)
        if name and kind ~= "header" and (p == "Enchanting" or name:find("^Enchant")) then
          diag.craft = diag.craft + 1
          for j = 1, (tonumber(Try(GetCraftNumReagents, i)) or 0) do
            local rn, _, cnt = Try(GetCraftReagentInfo, i, j)
            add(name, reagentName(rn, Try(GetCraftReagentItemLink, i, j)), cnt)
          end
        end
      end
    end
  end
  diag.reagents, diag.missing, diag.t = 0, missingNames, time()
  for _ in pairs(found) do diag.reagents = diag.reagents + 1 end
  NS.lastRecipeScan = diag
  -- some reagent names weren't loaded yet: look again in a moment (max 3 tries)
  if missingNames > 0 then
    NS.rescanTries = (NS.rescanTries or 0) + 1
    if NS.rescanTries <= 3 then C_Timer.After(2, function() ScanRecipes() end) end
  else
    NS.rescanTries = 0
  end
  if next(found) then
    local n, before = 0, 0
    for _ in pairs(db.reagents) do before = before + 1 end
    for name in pairs(found) do db.reagents[name] = true end
    for name in pairs(db.reagents) do n = n + 1 end
    for r, mats in pairs(recipes) do db.recipeMats[r] = mats end
    if n ~= before then Say(string.format("loaded %d enchanting mats from your recipes.", n)) end
    if NS.OnBags then NS.OnBags() end
  end
end
NS.ScanRecipes = ScanRecipes

local lastEnchantCast        -- { name, t } : last "Enchant ..." spell you cast
local function Debug(...) if NS.debug then print("|cff88ccffFL debug:|r", ...) end end

-- "5g 20s" as plain chat text
local function PlainMoney(c)
  c = math.floor(c or 0)
  local g, s, cc = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  if g > 0 then return s > 0 and (g .. "g " .. s .. "s") or (g .. "g") end
  if s > 0 then return cc > 0 and (s .. "s " .. cc .. "c") or (s .. "s") end
  return cc .. "c"
end

-- thank them for the gold they gave (party chat if they're in your group, else a whisper)
local function Thank(who, gold)
  local msg = db and strtrim(db.thanksMsg or "") or ""
  if msg == "" or not who or who == "?" or (gold or 0) <= 0 then return end
  local shortName = Ambiguate and Ambiguate(who, "short") or who
  local text = msg:gsub("|", "||"):gsub("{tip}", PlainMoney(gold)):gsub("{gold}", PlainMoney(gold)):gsub("{name}", shortName)
  C_Timer.After(1, function()
    local short = Ambiguate and Ambiguate(who, "short") or who
    if UnitInParty and UnitInParty(short) and IsInGroup and IsInGroup() then
      SendChatMessage(text, (IsInRaid and IsInRaid()) and "RAID" or "PARTY")
    else
      SendChatMessage(text, "WHISPER", nil, who)
    end
  end)
end
NS.PlainMoney = PlainMoney

local function FinishTrade(tr)
  local s = tr.snap or { mine = {}, theirs = {}, theirMoney = 0, myMoney = 0 }
  -- what left your bags: compare bags now with bags when the trade opened
  -- (works even if the game sends no bag events). Keep the bigger of the two counts.
  local gained = {}
  if tr.bagsAtOpen then
    local now = ScanBags()
    for id, old in pairs(tr.bagsAtOpen) do
      local gone = old - (now[id] or 0)
      if gone > (tr.decreases[id] or 0) then tr.decreases[id] = gone end
    end
    for id, new in pairs(now) do                      -- what arrived in your bags in this trade
      local got = new - (tr.bagsAtOpen[id] or 0)
      if got > 0 then gained[ItemName(id)] = got end
    end
    lastBags = now
  end
  local who = tr.partner or PartnerName() or "?"
  -- 1) customer mats go into the "theirs" pool first
  --    (from the trade window, or from what showed up in your bags - whichever saw more)
  local fromThem = {}
  for _, it in ipairs(s.theirs) do fromThem[it.name] = (fromThem[it.name] or 0) + it.qty end
  for name, got in pairs(gained) do
    if got > (fromThem[name] or 0) then fromThem[name] = got end
  end
  if (s.myMoney or 0) > 0 then wipe(fromThem) end      -- you paid for them: they're yours, not theirs
  for name, qty in pairs(fromThem) do AddProvided(name, qty, who) end
  Touch(who)
  Debug("customer mats this trade: " .. (next(fromThem) and (function()
    local t = {} for n, q in pairs(fromThem) do t[#t + 1] = q .. "x " .. n end return table.concat(t, ", ") end)() or "none"))
  -- leftovers you hand back leave the pool (so they can't hide a cost later)
  local returned = {}
  for _, it in ipairs(s.mine) do returned[it.name] = TakeProvided(it.name, it.qty, who) end
  -- 2) what left your bags because of an enchant (not items you handed over)
  local given = {}
  for _, it in ipairs(s.mine) do given[it.name] = (given[it.name] or 0) + it.qty end
  local consumed = {}
  local enchanted = tr.spell or (type(s.enchantText) == "string" and s.enchantText) or nil
  if not enchanted and lastEnchantCast and lastEnchantCast.t >= (tr.opened or 0) - 2 then
    enchanted = lastEnchantCast.name                       -- cast seen, just not while the trade was open
  end
  if not enchanted then                                    -- backup: enchanting mats left your bags
    for id, qty in pairs(tr.decreases) do
      local name = ItemName(id)
      if IsEnchantMat(name) and qty > (given[name] or 0) then enchanted = "Enchant (unknown)" break end
    end
  end
  if type(enchanted) ~= "string" then enchanted = nil end
  tr.spell = tr.spell or (enchanted and enchanted:find("^Enchant") and enchanted) or nil
  do
    local d = {}
    for id, qty in pairs(tr.decreases) do d[#d + 1] = qty .. "x " .. ItemName(id) .. " @" .. (Price(id, itemLinks[id]) or "no price") end
    Debug(string.format("trade with %s | cast: %s | slot7: %s | gold in: %s out: %s | bags -: %s",
      tostring(tr.partner), tostring(tr.spell), tostring(s.enchantText), tostring(s.theirMoney), tostring(s.myMoney),
      #d > 0 and table.concat(d, ", ") or "none"))
  end
  -- which recipe was it? (cast name, or the enchant shown on their item)
  local recipeName = (tr.spell and tr.spell:find("^Enchant ") and tr.spell ~= "Enchant (unknown)") and tr.spell or nil
  if not recipeName and s.enchantText and db.recipeMats then
    for r in pairs(db.recipeMats) do
      if r:find(" %- " .. s.enchantText:gsub("%p", "%%%0") .. "$") then recipeName = r break end
    end
  end
  local recipe = recipeName and db.recipeMats and db.recipeMats[recipeName]
  if enchanted and recipe then
    -- exact: what the recipe uses. Bag changes can't show this when their mats arrive in the same trade.
    for name, q in pairs(recipe) do consumed[name] = q end
    tr.spell = recipeName
  elseif enchanted then
    for id, qty in pairs(tr.decreases) do
      local name = ItemName(id)
      local left = qty - (given[name] or 0)
      if given[name] then given[name] = math.max(0, given[name] - qty) end
      if left > 0 then consumed[id] = left end
    end
  end
  local gave = next(fromThem) ~= nil or (db.provided and db.provided[who or "?"] and db.provided[who or "?"].gave) or false
  local cost, list, missing, pendingTotal = CostOfConsumed(consumed, who, gave)
  do
    local function fmt(map, byId)
      local t = {}
      for k, q in pairs(map) do t[#t + 1] = q .. "x " .. (byId and ItemName(k) or k) end
      return #t > 0 and table.concat(t, ", ") or "none"
    end
    local theirs = {}
    for _, it in ipairs(s.theirs) do theirs[it.name] = (theirs[it.name] or 0) + it.qty end
    NS.lastTradeDiag = {
      who = who, t = time(), enchant = tostring(tr.spell or s.enchantText),
      gold = (s.theirMoney or 0) - (s.myMoney or 0),
      window = fmt(theirs), gained = fmt(gained), left = fmt(tr.decreases, true),
      used = (function() local t = {} for k, q in pairs(consumed) do
        t[#t + 1] = q .. "x " .. (type(k) == "number" and ItemName(k) or k) end
        return #t > 0 and table.concat(t, ", ") or "none" end)() .. (recipe and " (from recipe)" or " (from bags)"),
    }
  end
  local gold = (s.theirMoney or 0) - (s.myMoney or 0)

  if enchanted then
    if gold > 0 then Thank(who, gold) end
    AddRecord({ kind = "enchant", who = who, what = ShortEnchant(tr.spell) or s.enchantText,
                gold = gold, mats = cost, pendingMats = (pendingTotal > 0) and pendingTotal or nil,
                matsList = list, noPrice = missing or nil })
  elseif #s.mine > 0 and gold > 0 and (function()
      for _, it in ipairs(s.mine) do if (returned[it.name] or 0) < it.qty then return true end end
      return false
    end)() then
    local names = {}
    for _, it in ipairs(s.mine) do names[#names + 1] = (it.qty > 1 and (it.qty .. "x ") or "") .. it.name end
    local cost, list, missing = 0, {}, false
    for _, it in ipairs(s.mine) do
      local recipe = db.craftMats[it.name]
      if recipe then                                   -- you made it: cost = its mats
        for rn, q in pairs(recipe) do
          local need = q * it.qty
          local p = NS.PriceByName(rn)
          if not p then missing = true end
          local v = (p or 0) * need
          cost = cost + v
          local x = list[rn] or { qty = 0, own = 0, cost = 0 }
          x.qty, x.own, x.cost = x.qty + need, x.own + need, x.cost + v
          x.noPrice = x.noPrice or (not p) or nil
          list[rn] = x
        end
      else                                             -- not crafted by you: its AH value
        local p = NS.PriceByName(it.name)
        if p then
          cost = cost + p * it.qty
          list[it.name] = { qty = it.qty, own = it.qty, cost = p * it.qty }
        end
      end
    end
    AddRecord({ kind = "sale", who = who, what = table.concat(names, ", "), gold = gold, mats = cost,
                matsList = list, noPrice = missing or nil })
  elseif gold > 0 then
    -- tip after the enchant? add it to that enchant
    for i = #db.records, 1, -1 do
      local r = db.records[i]
      if time() - r.t > TIP_MERGE_MINUTES * 60 then break end
      if r.kind == "enchant" and r.who == who then
        r.gold = (r.gold or 0) + gold
        r.tipAdded = (r.tipAdded or 0) + gold
        Thank(who, gold)
        if NS.OnChange then NS.OnChange() end
        return
      end
    end
    Thank(who, gold)
    AddRecord({ kind = "tip", who = who, what = "Tip", gold = gold, mats = 0 })
  elseif gold < 0 then
    AddRecord({ kind = "spent", who = who, what = "Paid in trade", gold = gold, mats = 0 })
  end
  -- gave mats only (e.g. customer gave you mats): nothing to record, they're in the pool
end

----------------------------------------------------------------
-- Events
----------------------------------------------------------------
local SettleLeftovers      -- defined further down
local ev = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "BAG_UPDATE_DELAYED", "BAG_UPDATE", "TRADE_SHOW", "TRADE_CLOSED",
  "TRADE_ACCEPT_UPDATE", "TRADE_PLAYER_ITEM_CHANGED", "TRADE_TARGET_ITEM_CHANGED", "TRADE_MONEY_CHANGED",
  "UI_INFO_MESSAGE", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "PLAYER_MONEY",
  "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_UPDATE", "CRAFT_SHOW", "CRAFT_UPDATE",
  "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER" }) do
  pcall(ev.RegisterEvent, ev, e)
end

local TRADE_DONE = ERR_TRADE_COMPLETE or "Trade complete."

ev:SetScript("OnEvent", function(self, event, ...)
  if event == "ADDON_LOADED" then
    if ... == ADDON then InitDB() end
    return
  end
  if not db then return end

  if event == "PLAYER_LOGIN" then
    lastBags = ScanBags()
    SettleLeftovers()
    if NS.OnLogin then NS.OnLogin() end

  elseif event == "TRADE_SHOW" then
    trade = { partner = PartnerName(), decreases = {}, opened = time(), bagsAtOpen = ScanBags() }
    TradeSnapshot()

  elseif event == "TRADE_ACCEPT_UPDATE" or event == "TRADE_PLAYER_ITEM_CHANGED"
      or event == "TRADE_TARGET_ITEM_CHANGED" or event == "TRADE_MONEY_CHANGED" then
    TradeSnapshot()

  elseif event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_SPELLCAST_SENT" or event == "UNIT_SPELLCAST_START" then
    local unit, a2, a3, a4 = ...
    if unit == "player" then
      -- SENT: (unit, target, castGUID, spellID)   SUCCEEDED/START: (unit, castGUID, spellID)
      local spellID = (event == "UNIT_SPELLCAST_SENT") and a4 or a3
      local name = SpellName(spellID)
      if name and name:find("^Enchant ") then           -- "Enchant X - Y" only, never the "Enchanting" window
        lastEnchantCast = { name = name, t = time() }
        if trade then trade.spell = name end
        Debug(event, name, trade and "(trade open)" or "(no trade)")
      end
    end

  elseif event == "BAG_UPDATE" then
    -- batch: handle like BAG_UPDATE_DELAYED a moment later
    if not NS.bagPending then
      NS.bagPending = true
      C_Timer.After(0.3, function() NS.bagPending = false; self:GetScript("OnEvent")(self, "BAG_UPDATE_DELAYED") end)
    end

  elseif event == "BAG_UPDATE_DELAYED" then
    local now = ScanBags()
    local target = trade or finishing or NS.lastClosed
    if target then
      for id, old in pairs(lastBags) do
        local new = now[id] or 0
        if new < old then target.decreases[id] = (target.decreases[id] or 0) + (old - new) end
      end
    end
    lastBags = now
    if NS.OnBags then NS.OnBags() end

  elseif event == "UI_INFO_MESSAGE" then
    local a, b = ...
    if (a == TRADE_DONE or b == TRADE_DONE) and (trade or NS.lastClosed) then
      local tr = trade or NS.lastClosed
      NS.lastClosed = nil
      finishing = tr
      -- give the bags a moment to update, then count it
      C_Timer.After(3, function()
        if finishing == tr then finishing = nil end
        FinishTrade(tr)
      end)
    end

  elseif event == "TRADE_CLOSED" then
    if trade then
      NS.lastClosed = trade             -- the "trade complete" message can come right after this
      local closed = trade
      C_Timer.After(2, function() if NS.lastClosed == closed then NS.lastClosed = nil end end)
    end
    trade = nil

  elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_LIST_UPDATE" or event == "TRADE_SKILL_UPDATE"
      or event == "CRAFT_SHOW" or event == "CRAFT_UPDATE" then
    if not NS.recipeScanPending then              -- wait a moment so the list is loaded
      NS.recipeScanPending = true
      C_Timer.After(1, function() NS.recipeScanPending = false; ScanRecipes(); ScanOtherCrafts() end)
    end

  elseif event:find("^CHAT_MSG_") then
    local _, sender = ...
    if type(sender) == "string" and sender ~= "" then
      local short = Ambiguate and Ambiguate(sender, "short") or sender
      local first = short:match("^(%S+) ")
      if first then seenNames[first:lower()] = short end
    end

  elseif event == "PLAYER_MONEY" then
    if NS.OnChange then NS.OnChange() end
  end
end)

----------------------------------------------------------------
-- Leftover customer mats -> profit, once the visit is over
----------------------------------------------------------------
SettleLeftovers = function(force)
  if not db or not db.provided then return end
  for who, p in pairs(db.provided) do
    if force or time() - p.last > PROVIDED_MINUTES * 60 then
      local value, list, missing, any = 0, {}, false, false
      for name, qty in pairs(p.items) do
        if qty > 0 then
          any = true
          local id
          for iid, n in pairs(itemNames) do if n == name then id = iid break end end
          local price = id and Price(id, itemLinks[id])
          local v = price and price * qty or 0
          if not price then missing = true end
          value = value + v
          list[name] = { qty = qty, own = 0, cost = 0, value = v, noPrice = (not price) or nil }
        end
      end
      if any then
        -- belongs to the session that was running during the visit
        local sid
        for i = #db.records, 1, -1 do
          if db.records[i].who == who and math.abs(db.records[i].t - p.last) < 3600 then sid = db.records[i].sid break end
        end
        AddRecord({ kind = "kept", who = who, what = "Leftover mats", gold = value, mats = 0, matsList = list,
                    noPrice = missing or nil, t = p.last + 1, sid = sid })
        Debug("leftover mats from " .. who .. " kept: " .. value)
      end
      db.provided[who] = nil
    end
  end
end
NS.SettleLeftovers = SettleLeftovers

-- for the trade panel
NS.GetTrade = function() return trade end
NS.BagCountsNow = function() return ScanBags() end
NS.PriceByName = function(name)
  for id, n in pairs(itemNames) do if n == name then return Price(id, itemLinks[id]) end end
  local id = db and db.itemIDs and db.itemIDs[name]
  if id then return Price(id) end
  return nil
end
NS.RefreshTradeSnapshot = function() TradeSnapshot() end

-- Enchanting mats in your bags, split into yours and customers' (not settled yet), with AH value
function NS.BagMats()
  local counts = ScanBags()
  local theirs = {}
  for _, p in pairs(db.provided or {}) do
    for name, q in pairs(p.items) do theirs[name] = (theirs[name] or 0) + q end
  end
  local list, total, missing = {}, 0, false
  for id, qty in pairs(counts) do
    local name = ItemName(id)
    if IsEnchantMat(name) and not name:find("Rod", 1, true) then
      local their = math.min(qty, theirs[name] or 0)
      local mine = qty - their
      local price = Price(id, itemLinks[id])
      local value = price and price * mine or 0
      if not price and mine > 0 then missing = true end
      total = total + value
      list[#list + 1] = { id = id, name = name, qty = qty, theirs = their, mine = mine, price = price, value = value }
    end
  end
  table.sort(list, function(a, b)
    if a.value ~= b.value then return a.value > b.value end
    return a.name < b.name
  end)
  return list, total, missing
end

local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, dt)
  acc = acc + dt
  if acc < 30 then return end
  acc = 0
  SettleLeftovers()
end)

-- for testing outside the game
NS._FinishTrade = FinishTrade
NS._AddProvided = AddProvided
NS._InitDB = InitDB
