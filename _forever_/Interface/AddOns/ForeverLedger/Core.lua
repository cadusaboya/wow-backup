-- Forever Ledger - Core: watches trades and your bags, works out what you earned and what your mats cost.
--
-- How a trade is counted:
--   * an enchant cast on their item in the trade window  -> "enchant" (payment or tip)
--   * you gave them items for gold                       -> "sale"
--   * gold only, no enchant / items                      -> "tip" (merged into their last enchant if recent)
--   * you paid gold                                       -> "spent"
-- Mats cost = your own mats used by enchants done in the trade window, valued with Auctionator.
-- Mats the customer traded you (within 30 min) are free, they don't count as a cost.
--
-- Tracking rules (v2):
--   * items are named from their item ID (never from a chat link), so the same mat always has the same name
--   * a customer is the same person whether the game gives "Chungo" or "Chungo Lastname"
--   * what was traded = the trade window at the moment someone clicked Trade (the agreed contents);
--     items they put in and took out again don't count
--   * gold = how much your money actually changed
--   * an enchant counts only when an "Enchant X - Y" cast finished, their item shows an enchant,
--     or enchanting mats really left your bags (opening the Enchanting window is not an enchant)

local ADDON, NS = ...
NS = NS or {}

local PROVIDED_MINUTES = 30      -- customer mats stay "theirs" this long
NS.PROVIDED_MINUTES = PROVIDED_MINUTES
local TIP_MERGE_MINUTES = 10     -- a gold-only trade after an enchant counts as that enchant's tip
local KEEP_DAYS = 60             -- records older than this are dropped
local DATA_VERSION = 2

local db
NS.version = "2.0"

local function Say(t) print("|cffffd100Forever Ledger:|r " .. t) end
NS.Say = Say
local function Debug(...) if NS.debug then print("|cff88ccffFL debug:|r", ...) end end

-- call an API safely (a game update can rename/remove things); nil if it's gone or errors
local function Pack(...) return { n = select("#", ...), ... } end
local function Try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = Pack(pcall(fn, ...))
  if not r[1] then return nil end
  return unpack(r, 2, r.n)                     -- keeps nils in the middle (e.g. 6th return value)
end
NS.Try = Try

----------------------------------------------------------------
-- Saved data
----------------------------------------------------------------
local Migrate                     -- defined below
local function InitDB()
  ForeverLedgerDB = ForeverLedgerDB or {}
  db = ForeverLedgerDB
  db.records  = db.records or {}     -- every trade we counted
  db.sessions = db.sessions or {}    -- finished sessions
  db.ui       = db.ui or {}
  db.reagents = db.reagents or {}    -- itemName -> true : everything your Enchanting recipes use
  db.recipeMats = db.recipeMats or {} -- recipe name -> { [itemName] = qty }
  db.craftMats = db.craftMats or {}  -- other professions (e.g. Tailoring): item you make -> its mats
  db.recipeIDs = db.recipeIDs or {}   -- enchant recipe name -> recipe spell ID (for one-click casting)
  db.provided = db.provided or {}    -- customer name -> { last, items = { [itemName] = qty } }
  -- "" = off. The old default becomes the short one; a message you set yourself is kept.
  if db.thanksMsg == nil or db.thanksMsg == "Tyvm for the {tip} tip, {name}! :D" then db.thanksMsg = "Tyvm :D" end
  db.itemIDs = db.itemIDs or {}       -- item name -> id (so things no longer in your bags can still be priced)
  -- drop very old records
  local cutoff = time() - KEEP_DAYS * 86400
  for i = #db.records, 1, -1 do
    if (db.records[i].t or 0) < cutoff then table.remove(db.records, i) end
  end
  NS.db = db
  Migrate()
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
-- Item names: one name per item, always taken from the item ID
----------------------------------------------------------------
local itemNames, itemLinks = {}, {}

-- strip colour codes, quality icons and textures; nil for an empty name
local function CleanName(s)
  if type(s) ~= "string" then return nil end
  s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", "")
       :gsub("|A.-|a", ""):gsub("|T.-|t", "")
  s = s:match("^%s*(.-)%s*$")
  if s == "" then return nil end
  return s
end
NS.CleanName = CleanName

local function IdFromLink(link)
  return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
end

-- name of an item ID. Returns "item <id>" (never cached) if the game hasn't loaded it yet.
local function ItemName(id)
  if not id then return nil end
  local n = itemNames[id]
  if n then return n end
  n = CleanName(C_Item and C_Item.GetItemNameByID and (Try(C_Item.GetItemNameByID, id)))
      or CleanName(GetItemInfo and (Try(GetItemInfo, id)))
      or CleanName(itemLinks[id] and itemLinks[id]:match("|h%[(.-)%]|h"))
  if n then
    itemNames[id] = n
    if db and db.itemIDs then db.itemIDs[n] = id end
    return n
  end
  if C_Item and C_Item.RequestLoadItemDataByID then Try(C_Item.RequestLoadItemDataByID, id) end
  return "item " .. id
end
NS.ItemName = ItemName

local function IdByName(name)
  if not name then return nil end
  local id = db and db.itemIDs and db.itemIDs[name]
  if id then return id end
  for iid, n in pairs(itemNames) do if n == name then return iid end end
  return tonumber(name:match("^item (%d+)$"))
end
NS.IdByName = IdByName

local function PriceByName(name)
  local id = IdByName(name)
  if id then return Price(id, itemLinks[id]) end
  return nil
end
NS.PriceByName = PriceByName

----------------------------------------------------------------
-- Bags
----------------------------------------------------------------
local function NumSlots(bag)
  local n = C_Container and Try(C_Container.GetContainerNumSlots, bag)
  if n == nil then n = Try(GetContainerNumSlots, bag) end
  return tonumber(n) or 0
end

local function SlotInfo(bag, slot)
  local info = C_Container and Try(C_Container.GetContainerItemInfo, bag, slot)
  if type(info) == "table" then
    local link = info.hyperlink or info.itemLink
    local id = info.itemID or IdFromLink(link)
    return id, info.stackCount or info.count or info.quantity, link
  end
  local _, count, _, _, _, _, link, _, _, id = Try(GetContainerItemInfo, bag, slot)
  if link and not id then id = IdFromLink(link) end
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
        if link then itemLinks[id] = link end
        ItemName(id)                                -- learn its name (and name -> id)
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

----------------------------------------------------------------
-- Customers: the same person, whether we got "Chungo" or "Chungo Lastname"
----------------------------------------------------------------
local function SameWho(a, b)
  if type(a) ~= "string" or type(b) ~= "string" then return false end
  a, b = a:lower(), b:lower()
  if a == b then return true end
  if #a > #b then a, b = b, a end
  -- the short one must be a single word that starts the long one ("chungo" / "chungo lastname")
  return not a:find(" ", 1, true) and b:sub(1, #a + 1) == a .. " "
end
NS.SameWho = SameWho

----------------------------------------------------------------
-- Customer-provided mats
----------------------------------------------------------------
-- per customer: db.provided[name] = { last = time, items = { [itemName] = qty } }
-- saved, so a /reload doesn't lose them. Whatever is left when the visit ends is yours: profit.
local function FindPool(who)
  if not db or not who then return nil end
  db.provided = db.provided or {}
  if db.provided[who] then return db.provided[who], who end
  for k, p in pairs(db.provided) do
    if SameWho(k, who) then
      if #who > #k then                     -- keep the full name
        db.provided[k] = nil
        db.provided[who] = p
        return p, who
      end
      return p, k
    end
  end
  return nil
end
NS.PoolFor = function(who) return (FindPool(who)) end

local function Pool(who)
  local p = FindPool(who)
  if not p then
    p = { last = time(), items = {} }
    db.provided[who or "?"] = p
  end
  return p
end

local function AddProvided(name, qty, who)
  if not name or (qty or 0) <= 0 then return end
  local p = Pool(who)
  p.items[name] = (p.items[name] or 0) + qty
  p.last = time()
  p.gave = true          -- this customer gave you mats during this visit
end

-- ONLY this customer's mats. Someone else's leftovers never pay for this enchant.
local function TakeProvided(name, qty, who)
  local p = FindPool(who)
  if not p or not name or (qty or 0) <= 0 then return 0 end
  local have = p.items[name] or 0
  local u = math.min(have, qty)
  if u > 0 then
    p.items[name] = have - u
    if p.items[name] <= 0 then p.items[name] = nil end
  end
  return u
end

local function Touch(who)
  local p = FindPool(who)
  if p then p.last = time() end
end

-- the fullest name we know for this person (pool, chat, recent records)
local seenNames = {}
NS.seenNames = seenNames
local function Canon(who)
  if type(who) ~= "string" or who == "" then return who end
  local best = who
  local function consider(x)
    if type(x) == "string" and #x > #best and SameWho(x, best) then best = x end
  end
  if not who:find(" ", 1, true) then consider(seenNames[who:lower()]) end
  local _, key = FindPool(who)
  consider(key)
  for i = #db.records, math.max(1, #db.records - 200), -1 do consider(db.records[i].who) end
  return best
end
NS.Canon = Canon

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

-- fix a record by hand: "the customer gave me these mats" (cost 0) <-> back to your mats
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
-- Enchant recipes and mats
----------------------------------------------------------------
-- "Enchant Bracer - Minor Stamina" (a real enchant), not "Enchanting" or "Enchanted Leather"
local function IsEnchantRecipe(name)
  return type(name) == "string" and name:find("^Enchant .+ %- ") ~= nil
end
NS.IsEnchantRecipe = IsEnchantRecipe

local function ShortEnchant(name)
  if not name then return nil end
  return (name:gsub("^Enchant ", ""))
end

local function SpellName(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellName then
    local n = Try(C_Spell.GetSpellName, id)
    if n then return n end
  end
  if GetSpellInfo then
    local a = Try(GetSpellInfo, id)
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

-- the mats an enchant uses: saved from your Enchanting window, or asked from the game by spell ID
local function RecipeMats(name, spellID)
  local r = name and db.recipeMats[name]
  if r and next(r) then return r end
  local id = spellID or (name and (db.recipeIDs[name] or (NS.SPELL_IDS and NS.SPELL_IDS[name])))
  if id and C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic then
    local sch = Try(C_TradeSkillUI.GetRecipeSchematic, id, false)
    local out, complete = {}, true
    for _, slot in ipairs(type(sch) == "table" and sch.reagentSlotSchematics or {}) do
      local x = slot.reagents and slot.reagents[1]
      if x and x.itemID then
        local n = ItemName(x.itemID)
        if n:find("^item %d+$") then complete = false end
        out[n] = slot.quantityRequired or 1
      end
    end
    if next(out) then
      if name and complete then db.recipeMats[name] = out end
      return out
    end
  end
  return nil
end
NS.RecipeMats = RecipeMats

-- which recipe is "+5 Agility" (the enchant text shown on their item)?
local function RecipeFromText(text)
  if type(text) ~= "string" or text == "" then return nil end
  if IsEnchantRecipe(text) then return text end
  local pat = " %- " .. text:gsub("%p", "%%%0") .. "$"
  for r in pairs(db.recipeMats or {}) do
    if IsEnchantRecipe(r) and r:find(pat) then return r end
  end
  return nil
end

----------------------------------------------------------------
-- Read the reagents of every Enchanting recipe you know (when the window is open)
----------------------------------------------------------------
local function ItemNameByID(id)
  local n = ItemName(id)
  if n and not n:find("^item %d+$") then return n end
  return nil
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
            if nm then r[nm] = slot.quantityRequired or 1 end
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
            local id = IdFromLink(link)
            rn = (id and ItemNameByID(id)) or CleanName(rn) or CleanName(link and link:match("%[(.-)%]"))
            if rn then r[rn] = tonumber(cnt) or 1 end
          end
          save(name, r)
        end
      end
    end
  end
  if n > 0 then Debug("saved mats for " .. n .. " other recipes") end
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
  local missingNames = 0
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
            if r and r.itemID then
              local nm = ItemNameByID(r.itemID)
              if not nm then missingNames = missingNames + 1 end
              add(ri and ri.name, nm, slot.quantityRequired)
            end
          end
        end
      end
    end
  end
  local diag = { modern = 0, tradeskill = 0, craft = 0 }
  for _ in pairs(recipes) do diag.modern = diag.modern + 1 end
  -- profession name, or nil if the game no longer tells us (then trust "Enchant ..." recipe names)
  local function IsEnchanting(p) return p == nil or p == "" or p == "Enchanting" end
  local function reagentName(name, link)
    local id = IdFromLink(link)
    local n = (id and ItemNameByID(id)) or CleanName(name) or CleanName(link and link:match("%[(.-)%]"))
    if not n then missingNames = missingNames + 1 end
    if n and id then db.itemIDs[n] = id end
    return n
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
    for _ in pairs(db.reagents) do n = n + 1 end
    -- a recipe with a reagent that wasn't loaded yet would be incomplete: keep the old one until the rescan
    for r, mats in pairs(recipes) do
      if missingNames == 0 or not db.recipeMats[r] then db.recipeMats[r] = mats end
    end
    if n ~= before then Say(string.format("loaded %d enchanting mats from your recipes.", n)) end
    if NS.OnBags then NS.OnBags() end
  end
end
NS.ScanRecipes = ScanRecipes

----------------------------------------------------------------
-- Trade tracking
----------------------------------------------------------------
local trade          -- the open trade
local finishing      -- a completed trade, collecting bag changes for a moment
local lastBags = {}
local lastEnchantCast        -- { name, id, t } : last finished "Enchant X - Y" cast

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

local function PartnerName()
  local n = FullName("NPC", TradeFrameRecipientNameText and TradeFrameRecipientNameText:GetText())
  if n and not n:find(" ") then
    local full = seenNames[n:lower()]
    if full then n = full end
  end
  return n
end

-- one trade slot -> name, qty, enchantment, link, raw (works whether the game returns values or a table)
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
  local link = Try(linkFn, i)
  -- name from the item ID first, so it matches recipes and bags exactly
  local id = IdFromLink(link)
  if id and link then itemLinks[id] = itemLinks[id] or link end
  local byId = id and ItemName(id)
  if byId and byId:find("^item %d+$") then byId = nil end
  name = byId or CleanName(name) or CleanName(link and link:match("%[(.-)%]"))
  if name and id and db then db.itemIDs[name] = id end
  ench = CleanName(ench)
  -- only an item in the slot can carry an enchant, and the profession's own name is never one
  if not name or ench == name or ench == "Enchanting" or ench == (PROFESSIONS_ENCHANTING or "") then ench = nil end
  local raw
  if NS.debug and target and i == 7 and (a or link) then
    raw = table.concat({ tostring(a), tostring(b), tostring(c), tostring(d), tostring(e), tostring(f),
                         tostring(g), tostring(h) }, ", ")
  end
  return name, tonumber(qty) or 1, ench, link, raw
end

local function ReadTradeWindow()
  local s = { mine = {}, theirs = {} }
  for i = 1, 6 do
    local name, qty, _, link = TradeSlot(false, i)
    if name then table.insert(s.mine, { name = name, qty = qty, link = link }) end
    local tname, tqty = TradeSlot(true, i)
    if tname then table.insert(s.theirs, { name = tname, qty = tqty }) end
  end
  -- slot 7 = "will not be traded": their item that you enchant
  local item, _, enchantment, _, raw = TradeSlot(true, 7)
  s.item, s.enchantText, s.slot7raw = item, enchantment, raw
  s.theirMoney = tonumber(Try(GetTargetTradeMoney) or Try(C_TradeInfo and C_TradeInfo.GetTargetTradeMoney)) or 0
  s.myMoney = tonumber(Try(GetPlayerTradeMoney) or Try(C_TradeInfo and C_TradeInfo.GetPlayerTradeMoney)) or 0
  return s
end

local function EmptySnap(s)
  return #s.mine == 0 and #s.theirs == 0 and not s.item and (s.theirMoney or 0) == 0 and (s.myMoney or 0) == 0
end

local function TradeSnapshot()
  if not trade then return end
  -- the name can be wrong/empty the moment the window opens: refresh it while the trade is open
  local n = PartnerName()
  if n then trade.partner = n
  elseif not trade.partner and TradeFrameRecipientNameText then trade.partner = TradeFrameRecipientNameText:GetText() end
  local s = ReadTradeWindow()
  trade.snap = s                                   -- live view (trade panel)
  if not EmptySnap(s) then trade.best = s end      -- last time the window had anything in it
  -- someone clicked Trade: these are the agreed contents (any change un-accepts, and the trade can only
  -- complete after a new accept). The game empties the window as it completes: never let that wipe them.
  if trade.accepted and not (EmptySnap(s) and trade.final and not EmptySnap(trade.final)) then
    trade.final = s
  end
  if s.slot7raw and s.slot7raw ~= trade.lastRaw then
    trade.lastRaw = s.slot7raw
    Debug("their item slot: " .. s.slot7raw)
  end
end

local function MoneyNow()
  return tonumber(GetMoney and Try(GetMoney)) or nil
end

----------------------------------------------------------------
-- Costs
----------------------------------------------------------------
-- what your own mats cost, after taking out what the customer gave you
-- gave = did this customer give you any mats this visit?
--   no  -> every mat used is yours: counted as a cost right away
--   yes -> what their mats covered is free; anything beyond that is "pending" (amounts didn't add up)
local function CostOfConsumed(consumed, who, gave)
  local total, list, missing, pendingTotal = 0, {}, false, 0
  for name, qty in pairs(consumed) do
    local free = TakeProvided(name, qty, who)
    local paid = qty - free
    local price = PriceByName(name)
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

-- "5g 20s" as plain chat text
local function PlainMoney(c)
  c = math.floor(c or 0)
  local g, s, cc = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  if g > 0 then return s > 0 and (g .. "g " .. s .. "s") or (g .. "g") end
  if s > 0 then return cc > 0 and (s .. "s " .. cc .. "c") or (s .. "s") end
  return cc .. "c"
end
NS.PlainMoney = PlainMoney

-- customers only: someone who whispered you, or ForeverWatch matched / whispered / invited (last hour)
local whisperedMe = {}
local function IsCustomer(who)
  if ForeverWatch_IsCustomer and ForeverWatch_IsCustomer(who) then return true end
  local now = time()
  for k, t in pairs(whisperedMe) do if now - t < 3600 and SameWho(k, who) then return true end end
  return false
end
NS.IsCustomer = IsCustomer

-- thank them for the gold they gave (party chat if they're in your group, else a whisper)
local function Thank(who, gold)
  local msg = db and strtrim(db.thanksMsg or "") or ""
  if msg == "" or not who or who == "?" or (gold or 0) <= 0 then return end
  if not IsCustomer(who) then Debug("no thank-you: " .. who .. " didn't whisper you / isn't from ForeverWatch") return end
  local shortName = Ambiguate and Ambiguate(who, "short") or who
  local text = msg:gsub("|", "||"):gsub("{tip}", PlainMoney(gold)):gsub("{gold}", PlainMoney(gold)):gsub("{name}", shortName)
  -- right away, no delay
  if UnitInParty and UnitInParty(shortName) and IsInGroup and IsInGroup() then
    SendChatMessage(text, (IsInRaid and IsInRaid()) and "RAID" or "PARTY")
  else
    SendChatMessage(text, "WHISPER", nil, who)
  end
end

local function Fmt(map)
  local t = {}
  for k, q in pairs(map) do t[#t + 1] = q .. "x " .. k end
  table.sort(t)
  return #t > 0 and table.concat(t, ", ") or "none"
end

local function FinishTrade(tr)
  if tr.finished then return end
  tr.finished = true
  local s = tr.final or tr.best or tr.snap or { mine = {}, theirs = {}, theirMoney = 0, myMoney = 0 }
  -- what left / arrived in your bags: bags now vs bags when the trade opened. Keep the bigger "left"
  -- (bag events count a mat that arrived and was used in the same trade, the before/after can't)
  local gained, left = {}, {}
  if tr.bagsAtOpen then
    local now = ScanBags()
    for id, old in pairs(tr.bagsAtOpen) do
      local gone = old - (now[id] or 0)
      if gone > (tr.decreases[id] or 0) then tr.decreases[id] = gone end
    end
    for id, new in pairs(now) do
      local got = new - (tr.bagsAtOpen[id] or 0)
      if got > 0 then gained[ItemName(id)] = (gained[ItemName(id)] or 0) + got end
    end
    lastBags = now
  end
  for id, qty in pairs(tr.decreases) do
    if qty > 0 then left[ItemName(id)] = (left[ItemName(id)] or 0) + qty end
  end
  local who = Canon(tr.partner or PartnerName() or "?")

  -- gold: the agreed window; if that reads 0 (or was never agreed), how much your money really changed
  local windowGold = (s.theirMoney or 0) - (s.myMoney or 0)
  local gold = windowGold
  local money = MoneyNow()
  local measured = (tr.moneyAtOpen and money) and (money - tr.moneyAtOpen) or 0
  if measured ~= 0 and (not tr.final or windowGold == 0) then gold = measured end

  -- 1) customer mats go into the "theirs" pool first: what was in their side of the agreed window.
  --    (if the window couldn't be read at all, use what arrived in your bags)
  local fromThem = {}
  for _, it in ipairs(s.theirs) do fromThem[it.name] = (fromThem[it.name] or 0) + it.qty end
  if not next(fromThem) and not tr.final then
    for name, got in pairs(gained) do fromThem[name] = got end
  end
  if (s.myMoney or 0) > 0 or gold < 0 then wipe(fromThem) end   -- you paid for them: they're yours
  for name, qty in pairs(fromThem) do AddProvided(name, qty, who) end
  Touch(who)

  -- leftovers you hand back leave the pool (so they can't hide a cost later)
  local given, returned = {}, {}
  for _, it in ipairs(s.mine) do
    given[it.name] = (given[it.name] or 0) + it.qty
    returned[it.name] = (returned[it.name] or 0) + TakeProvided(it.name, it.qty, who)
  end

  -- 2) was there an enchant?  a finished cast > the enchant on their item > enchanting mats left your bags
  local matsLeft = false
  for name, qty in pairs(left) do
    if IsEnchantMat(name) and qty > (given[name] or 0) then matsLeft = true break end
  end
  local recipeName, spellID = tr.spell, tr.spellID
  if not recipeName and tr.castTry and (s.enchantText or matsLeft) then
    recipeName, spellID = tr.castTry.name, tr.castTry.id     -- started in the window, finish not seen
  end
  if not recipeName and s.enchantText then
    recipeName = RecipeFromText(s.enchantText)
    if not recipeName and lastEnchantCast and time() - lastEnchantCast.t < 120 then
      recipeName, spellID = lastEnchantCast.name, lastEnchantCast.id
    end
  end
  local enchanted = recipeName ~= nil or s.enchantText ~= nil or matsLeft

  -- 3) which mats did it use?  the recipe (exact, even when their mats arrived in the same trade),
  --    else what left your bags beyond what you handed over
  local consumed, fromRecipe = {}, false
  if enchanted then
    local recipe = recipeName and RecipeMats(recipeName, spellID)
    if recipe then
      for name, q in pairs(recipe) do consumed[name] = q end
      fromRecipe = true
    else
      for name, qty in pairs(left) do
        local extra = qty - (given[name] or 0)
        if extra > 0 then consumed[name] = extra end
      end
    end
  end

  local pool = FindPool(who)
  local gave = next(fromThem) ~= nil or (pool and pool.gave) or false
  local cost, list, missing, pendingTotal = 0, {}, false, 0
  if enchanted then cost, list, missing, pendingTotal = CostOfConsumed(consumed, who, gave) end

  local theirs = {}
  for _, it in ipairs(s.theirs) do theirs[it.name] = (theirs[it.name] or 0) + it.qty end
  NS.lastTradeDiag = {
    who = who, t = time(), enchant = tostring(recipeName or s.enchantText or (matsLeft and "mats left bags") or "none"),
    gold = gold, windowGold = windowGold, agreed = tr.final and true or false,
    window = Fmt(theirs), gained = Fmt(gained), left = Fmt(left),
    used = Fmt(consumed) .. (enchanted and (fromRecipe and " (from recipe)" or " (from bags)") or ""),
    slot7 = s.slot7raw,
  }
  Debug(string.format("trade with %s | enchant: %s | slot7 text: %s | gold %s (window %s) | theirs: %s | arrived: %s | left: %s | used: %s",
    tostring(who), tostring(recipeName), tostring(s.enchantText), tostring(gold), tostring(windowGold),
    NS.lastTradeDiag.window, NS.lastTradeDiag.gained, NS.lastTradeDiag.left, NS.lastTradeDiag.used))

  if enchanted then
    if gold > 0 and not tr.thanked then Thank(who, gold) end
    AddRecord({ kind = "enchant", who = who, what = ShortEnchant(recipeName) or s.enchantText or "Unknown enchant",
                gold = gold, mats = cost, pendingMats = (pendingTotal > 0) and pendingTotal or nil,
                matsList = list, noPrice = missing or nil })
  elseif #s.mine > 0 and gold > 0 and (function()
      for name, q in pairs(given) do if (returned[name] or 0) < q then return true end end
      return false
    end)() then
    -- a sale. Something you crafted costs its mats, minus the mats this customer gave you for it.
    local names = {}
    for _, it in ipairs(s.mine) do names[#names + 1] = (it.qty > 1 and (it.qty .. "x ") or "") .. it.name end
    local scost, slist, smissing, sgave = 0, {}, false, false
    local backLeft = {}
    for name, q in pairs(returned) do backLeft[name] = q end
    for _, it in ipairs(s.mine) do
      local recipe = db.craftMats[it.name]
      local back = math.min(it.qty, backLeft[it.name] or 0)  -- handed back to them, not sold
      backLeft[it.name] = (backLeft[it.name] or 0) - back
      local sold = it.qty - back
      if recipe and sold > 0 then
        for rn, q in pairs(recipe) do
          local need = q * sold
          local free = TakeProvided(rn, need, who)
          local own = need - free
          if free > 0 then sgave = true end
          local p = PriceByName(rn)
          if not p and own > 0 then smissing = true end
          local v = (p or 0) * own
          scost = scost + v
          local x = slist[rn] or { qty = 0, own = 0, cost = 0 }
          x.qty, x.own, x.cost = x.qty + need, x.own + own, x.cost + v
          x.noPrice = x.noPrice or (own > 0 and not p) or nil
          slist[rn] = x
        end
      elseif sold > 0 then                             -- not crafted by you: its AH value
        local p = PriceByName(it.name)
        if p then
          scost = scost + p * sold
          slist[it.name] = { qty = sold, own = sold, cost = p * sold }
        end
      end
    end
    if not tr.thanked then Thank(who, gold) end
    AddRecord({ kind = "sale", who = who, what = table.concat(names, ", "), gold = gold, mats = scost,
                matsList = slist, noPrice = smissing or nil, theirMatsUsed = sgave or nil })
  elseif gold > 0 then
    -- tip after the enchant? add it to that enchant
    for i = #db.records, 1, -1 do
      local r = db.records[i]
      if time() - r.t > TIP_MERGE_MINUTES * 60 then break end
      if r.kind == "enchant" and SameWho(r.who, who) then
        r.gold = (r.gold or 0) + gold
        r.tipAdded = (r.tipAdded or 0) + gold
        if not tr.thanked then Thank(who, gold) end
        if NS.OnChange then NS.OnChange() end
        return
      end
    end
    if not tr.thanked then Thank(who, gold) end
    AddRecord({ kind = "tip", who = who, what = "Tip", gold = gold, mats = 0 })
  elseif gold < 0 then
    AddRecord({ kind = "spent", who = who, what = "Paid in trade", gold = gold, mats = 0 })
  end
  -- gave mats only (e.g. customer gave you mats): nothing to record, they're in the pool
  if NS.OnChange then NS.OnChange() end
end

-- a trade finished: give the bags a moment to update, then count it (only once)
local function CompleteTrade(tr, delay)
  if not tr or tr.completing then return end
  tr.completing = true
  finishing = tr
  -- thank them the moment it completes, whenever you received gold (enchant, tip or sale). No gold, no message.
  local s = tr.final or tr.best
  local g = s and ((s.theirMoney or 0) - (s.myMoney or 0)) or 0
  if g > 0 then
    Thank(Canon(tr.partner or PartnerName() or "?"), g)
    tr.thanked = true
  end
  C_Timer.After(delay or 2.5, function()
    if finishing == tr then finishing = nil end
    FinishTrade(tr)
  end)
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

local function OnBagsChanged()
  local now = ScanBags()
  -- a finishing trade first: the enchant's mats leave your bags right as the trade completes
  local target = finishing or trade or NS.lastClosed
  if target and target.decreases then
    for id, old in pairs(lastBags) do
      local new = now[id] or 0
      if new < old then target.decreases[id] = (target.decreases[id] or 0) + (old - new) end
    end
  end
  lastBags = now
  if NS.OnBags then NS.OnBags() end
end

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
    lastBags = ScanBags()
    trade = { partner = PartnerName(), decreases = {}, opened = time(), bagsAtOpen = lastBags,
              moneyAtOpen = MoneyNow() }
    TradeSnapshot()

  elseif event == "TRADE_ACCEPT_UPDATE" then
    if trade then
      local me, them = ...
      trade.accepted = (me == 1 or me == true or them == 1 or them == true)
      TradeSnapshot()
    end

  elseif event == "TRADE_PLAYER_ITEM_CHANGED" or event == "TRADE_TARGET_ITEM_CHANGED"
      or event == "TRADE_MONEY_CHANGED" then
    TradeSnapshot()

  elseif event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_SPELLCAST_SENT" or event == "UNIT_SPELLCAST_START" then
    local unit, a2, a3, a4 = ...
    if unit == "player" then
      -- SENT: (unit, target, castGUID, spellID)   SUCCEEDED/START: (unit, castGUID, spellID)
      local spellID = (event == "UNIT_SPELLCAST_SENT") and a4 or a3
      local name = SpellName(spellID)
      if IsEnchantRecipe(name) then                    -- "Enchant X - Y" only, never the "Enchanting" window
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
          lastEnchantCast = { name = name, id = spellID, t = time() }
          if trade then trade.spell, trade.spellID = name, spellID end
        elseif trade then
          trade.castTry = { name = name, id = spellID }
        end
        Debug(event, name, trade and "(trade open)" or "(no trade)")
      end
    end

  elseif event == "BAG_UPDATE" then
    -- batch: handle like BAG_UPDATE_DELAYED a moment later
    if not NS.bagPending then
      NS.bagPending = true
      C_Timer.After(0.3, function() NS.bagPending = false; OnBagsChanged() end)
    end

  elseif event == "BAG_UPDATE_DELAYED" then
    OnBagsChanged()

  elseif event == "UI_INFO_MESSAGE" then
    local a, b = ...
    if (a == TRADE_DONE or b == TRADE_DONE) and (trade or NS.lastClosed) then
      local tr = trade or NS.lastClosed
      NS.lastClosed = nil
      CompleteTrade(tr)
    end

  elseif event == "TRADE_CLOSED" then
    local closed = trade
    trade = nil
    if closed and not closed.completing then
      NS.lastClosed = closed             -- the "trade complete" message can come right after this
      C_Timer.After(1.5, function()
        if NS.lastClosed == closed then NS.lastClosed = nil end
        if closed.completing or not closed.final then return end   -- nobody ever clicked Trade
        -- no "trade complete" message seen: if someone had clicked Trade and gold or items moved, it went through
        local moved = false
        local m = MoneyNow()
        if closed.moneyAtOpen and m and m ~= closed.moneyAtOpen then moved = true end
        if not moved and closed.bagsAtOpen then
          local now = ScanBags()
          for id, q in pairs(now) do if (closed.bagsAtOpen[id] or 0) ~= q then moved = true break end end
          if not moved then for id in pairs(closed.bagsAtOpen) do if not now[id] then moved = true break end end end
        end
        if moved then
          Debug("trade closed without a 'complete' message, but things moved: counting it")
          CompleteTrade(closed, 1)
        end
      end)
    end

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
      if event == "CHAT_MSG_WHISPER" then whisperedMe[short] = time() end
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
  local done = {}
  for who, p in pairs(db.provided) do
    if force or time() - (p.last or 0) > PROVIDED_MINUTES * 60 then
      local value, list, missing, any = 0, {}, false, false
      for name, qty in pairs(p.items or {}) do
        if qty > 0 then
          any = true
          local price = PriceByName(name)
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
          if SameWho(db.records[i].who, who) and math.abs(db.records[i].t - (p.last or 0)) < 3600 then
            sid = db.records[i].sid break
          end
        end
        AddRecord({ kind = "kept", who = who, what = "Leftover mats", gold = value, mats = 0, matsList = list,
                    noPrice = missing or nil, t = (p.last or time()) + 1, sid = sid })
        Debug("leftover mats from " .. who .. " kept: " .. value)
      end
      done[#done + 1] = who
    end
  end
  for _, who in ipairs(done) do db.provided[who] = nil end
end
NS.SettleLeftovers = SettleLeftovers

----------------------------------------------------------------
-- One-time repair of data saved by older versions
----------------------------------------------------------------
Migrate = function()
  if (db.dataVersion or 0) >= DATA_VERSION then return end
  local removed, renamed, fixedMats = 0, 0, 0
  for i = #db.records, 1, -1 do
    local r = db.records[i]
    local drop = false
    -- opening the Enchanting window used to count as an enchant: drop the empty ones, rename the rest
    if r.kind == "enchant" and r.what == "Enchanting" then
      if (r.gold or 0) == 0 and (r.mats or 0) == 0 and not r.pendingMats and not next(r.matsList or {}) then
        table.remove(db.records, i)
        removed, drop = removed + 1, true
      else
        r.what = "Unknown enchant"
        renamed = renamed + 1
      end
    end
    if not drop and type(r.matsList) == "table" and r.matsList[""] then
      -- mats saved with no name (often several merged into one): name it after the recipe mats it
      -- must have been, e.g. "Greater Eternal Essence / Illusion Dust"
      local recipe = r.what and db.recipeMats["Enchant " .. r.what]
      local missing = {}
      for n in pairs(recipe or {}) do
        if not r.matsList[n] then missing[#missing + 1] = n end
      end
      table.sort(missing)
      local m = r.matsList[""]
      r.matsList[""] = nil
      local key = #missing > 0 and table.concat(missing, " / ") or "Unknown mat"
      if r.matsList[key] then key = key .. " (?)" end
      r.matsList[key] = m
      fixedMats = fixedMats + 1
    end
  end
  -- pools: drop nameless items
  for _, p in pairs(db.provided or {}) do
    if p.items then p.items[""] = nil end
  end
  db.itemIDs[""] = nil
  db.dataVersion = DATA_VERSION
  if removed + renamed + fixedMats > 0 then
    Say(string.format("repaired old records: removed %d empty \"Enchanting\" entries, renamed %d, fixed %d nameless mats.",
      removed, renamed, fixedMats))
  end
end

----------------------------------------------------------------
-- For the trade panel and the UI
----------------------------------------------------------------
NS.GetTrade = function() return trade end
NS.BagCountsNow = function() return ScanBags() end
NS.RefreshTradeSnapshot = function() TradeSnapshot() end

-- Enchanting mats in your bags, split into yours and customers' (not settled yet), with AH value
function NS.BagMats()
  local counts = ScanBags()
  local theirs = {}
  for _, p in pairs(db.provided or {}) do
    for name, q in pairs(p.items or {}) do theirs[name] = (theirs[name] or 0) + q end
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
NS._OnEvent = function(event, ...) ev:GetScript("OnEvent")(ev, event, ...) end
NS._SetTrade = function(t) trade = t end
