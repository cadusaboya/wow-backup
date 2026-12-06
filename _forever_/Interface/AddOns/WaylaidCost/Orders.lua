local _, W = ...

function W.IsWritView()
  return W.db and W.db.enableWrits and W.db.orderKind == "writs"
end
function W.IsBagView()
  return W.db and W.db.showBagCrates and W.panel and W.panel.bagView == true
end
function W.GetCatalog()
  return W.IsWritView() and WaylaidCostWrits or WaylaidCostCrates
end

function W.GetVisibleCatalog()
  local catalog = W.GetCatalog()
   
  local zone = W.IsWritView() and W.writZone
  if not zone then return catalog end
  local filtered = {}
  for _, order in ipairs(catalog) do
    local hasZone, matches = false, false
    for _, place in ipairs(order.turnIns or {}) do
      if place.zone then
        hasZone = true
        if place.zone == zone then matches = true; break end
      end
    end
    if matches or (zone == "" and not hasZone) then
      filtered[#filtered + 1] = order
    end
  end
  return filtered
end
function W.OrderName(order)
  if W.Locale() ~= "enUS" then
    return W.ItemLabel(order.kind == "writ" and order.bundles[1][2] or order.name)
  end
  return order.name:gsub("^Waylaid Crate: ", ""):gsub("^Craftsman's Writ: ", "")
end
W.favorDefaults = {Apprentice = {5, 10}, Journeyman = {10, 20}, Expert = {15, 30}, Artisan = {20, 40}}

local legacyPerks = {
  performanceBonus = {treeID = 1187, spellID = 1225456, perRank = 5},
  reputationBonus = {treeID = 1189, spellID = 1225485, perRank = 2},
}
local legacyBonuses = {}

 
local function legacyBonus(perk)
  local api = C_Traits
  if not (api and api.GetConfigIDByTreeID and api.GetTreeNodes and api.GetNodeInfo
    and api.GetEntryInfo and api.GetDefinitionInfo) then return end
  local configID = api.GetConfigIDByTreeID(perk.treeID)
  if not configID or configID <= 0 then return end
  for _, nodeID in ipairs(api.GetTreeNodes(perk.treeID) or {}) do
    local node = api.GetNodeInfo(configID, nodeID)
    for _, entryID in ipairs(node and node.entryIDs or {}) do
      local entry = api.GetEntryInfo(configID, entryID)
      local definition = entry and entry.definitionID and api.GetDefinitionInfo(entry.definitionID)
      if definition and definition.spellID == perk.spellID then
        return (node.activeRank or 0) * perk.perRank
      end
    end
  end
end

function W.UpdateLegacyBonuses()
  local changed = false
  for key, perk in pairs(legacyPerks) do
    local bonus = legacyBonus(perk)
    changed = changed or (legacyBonuses[key] or 0) ~= (bonus or 0)
    legacyBonuses[key] = bonus
  end
  return changed
end

function W.LegacyBonus(key)
  return legacyBonuses[key]
end

function W.RewardBonus(settings, key)
  local value = settings and settings[key]
  if type(value) == "number" and value >= 0 and value <= 100 then return value end
  return legacyBonuses[key] or 0
end

function W.FavorReward(order, quality, settings)
  local amounts = settings.rewards and settings.rewards[order.family]
  local base = amounts and tonumber(amounts[quality])
  if not base or base <= 0 then return end
   
  return base * (100 + W.RewardBonus(settings, "performanceBonus")) / 100, base
end

function W.ApplyReputationBonus(base, settings)
  return base + math.floor(base * W.RewardBonus(settings or W.db, "reputationBonus") / 100)
end

function W.Reputation(order, settings)
  settings = settings or W.db
  local faction = UnitFactionGroup and UnitFactionGroup("player")
  local id = faction == "Horde" and 2587 or (faction == "Alliance" and 2586)
  if not id then return nil, "Trade faction" end
  for _, reward in ipairs(order.reputation or {}) do
    if reward[1] == id then
      local data = C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(id)
      local name = data and data.name or (GetFactionInfoByID and GetFactionInfoByID(id))
      local tier = reward[2]
      local base = settings and settings.writReputation and settings.writReputation[tier] or tier
      return W.ApplyReputationBonus(base, settings),
        name or (id == 2587 and "Durotar Supply and Logistics" or "Azeroth Commerce Authority"), base
    end
  end
end

 
 
local crateTurnIns = {
  Apprentice = {{questID = 91899, money = 250, confirmed = true}, {questID = 91904, money = 500, confirmed = true}},
  Journeyman = {{questID = 91900, money = 500, confirmed = true}, {questID = 91905, money = 1000, confirmed = true}},
  Expert = {{questID = 91901, money = 750, confirmed = true}, {questID = 91906, money = 1500, confirmed = true}},
  Artisan = {{questID = 91902, money = 1000, confirmed = true}, {questID = 91907, money = 2000, confirmed = true}},
}
local crateQuests = {}
for _, qualities in pairs(crateTurnIns) do
  for _, entry in ipairs(qualities) do crateQuests[entry.questID] = true end
end

local function observedWritReward(order)
  local observed = W.db.writRewards and W.db.writRewards[order.questID]
  if observed and observed.key == W.characterKey and W.SnapshotLocaleMatches(observed) then return observed end
end

 
 
W.writRewardTiers = {75, 125, 200}
W.coinPouches = {
  [75] = {tier="Journeyman", minimum=2196, maximum=4903, reports=27, estimate=1200},
  [125] = {tier="Expert", minimum=5000, maximum=9984, reports=13, estimate=3600},
  [200] = {tier="Artisan", minimum=14480, maximum=18800, reports=3, estimate=7456},
}

local function pouchTier(order)
  local base = order.reputation and order.reputation[1]
  return base and base[2]
end

function W.CoinPouchEstimate(tier, settings)
  local payout = W.coinPouches[tier]
  local custom = settings.pouchRewards and settings.pouchRewards[tier]
  return payout and (custom or payout.estimate)
end

function W.AddCoinPouchTooltip(tooltip, order)
  local payout = W.coinPouches[pouchTier(order)]
  if not payout then return end
  local range = W.Text("%s to %s (%d reports)", W.Price(payout.minimum), W.Price(payout.maximum), payout.reports)
  tooltip:AddLine(W.Text("Coin Pouch observed range: %s", range), 0.7, 0.83, 0.96, true)
end

function W.AddCoinPouchEstimates(tooltip)
  tooltip:AddLine(W.Text("Coin Pouch payouts are approximate. Players have reported higher Expert payouts."), 0.8, 0.85, 0.9, true)
  for _, tier in ipairs(W.writRewardTiers) do
    tooltip:AddDoubleLine(W.Text(W.coinPouches[tier].tier), W.Price(W.CoinPouchEstimate(tier, W.db)), 0.8, 0.85, 0.9, 1, 1, 1)
  end
end

function W.Cashback(order, quality, settings)
  if order.kind == "writ" then
    local observed = observedWritReward(order)
    local money = observed and type(observed.money) == "number" and observed.money > 0 and observed.money or nil
    settings = settings or W.db
    local estimate = settings.estimateCoinPouch and W.CoinPouchEstimate(pouchTier(order), settings)
    if estimate and estimate > 0 then return (money or 0) + estimate, nil, estimate end
    return money
  end
  local qualities = crateTurnIns[order.family]
  local entry = qualities and qualities[quality]
  if not entry then return end
  local observed = W.db.crateCashback and W.db.crateCashback[entry.questID]
  if type(observed) == "number" and observed >= 0 then return observed end
  return entry.money, not entry.confirmed
end

local function snapshotMatches(saved, kind)
  return type(saved) == "table" and (saved.schema == 1 or saved.schema == 2)
    and (saved.kind or "waylaid") == kind and W.SnapshotLocaleMatches(saved)
    and type(saved.books) == "table" and type(saved.scannedAt) == "number"
end

function W.InitScanCache(realm)
  local db = W.db
  local faction = UnitFactionGroup and UnitFactionGroup("player") or ""
  local marketRealm = realm
  local gameRules = Enum and Enum.GameRule
  if RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
    and C_GameRules and C_GameRules.IsGameRuleActive and gameRules then
    local ruleset = {"Ruleset", GetCurrentRegion and GetCurrentRegion() or 0}
    for _, rule in ipairs({"PvPRuleset", "RPRuleset", "HardcoreRuleset"}) do
      if gameRules[rule] and C_GameRules.IsGameRuleActive(gameRules[rule]) then
        ruleset[#ruleset + 1] = rule
      end
    end
    marketRealm = table.concat(ruleset, ":")
  end
  local marketKey = table.concat({marketRealm, faction, W.Locale()}, ":")
  db.scanMarkets = db.scanMarkets or {}
   
  for _, savedMarket in pairs(db.scanMarkets) do
    if type(savedMarket) == "table" then
      savedMarket.previousSnapshots, savedMarket.previousAuctionatorObservations = nil, nil
    end
  end
  local market = db.scanMarkets[marketKey] or {snapshots = {}}
  db.scanMarkets[marketKey], W.scanCache = market, market

   
  local function migrate(saved, kind)
    if not snapshotMatches(saved, kind) or saved.key ~= W.characterKey then return end
    local current = market.snapshots[kind]
    if not current or saved.scannedAt > current.scannedAt then market.snapshots[kind] = saved end
    return true
  end
  for _, kind in ipairs({"waylaid", "writs"}) do
    if db.snapshots and migrate(db.snapshots[kind], kind) then db.snapshots[kind] = nil end
    if migrate(db.lastSnapshot, kind) then db.lastSnapshot = nil end
  end
  local observed = db.auctionatorObservations
  if observed and observed.key == W.characterKey then
    market.auctionatorObservations = market.auctionatorObservations or observed.items
    db.auctionatorObservations = nil
  end
end

function W.GetSnapshot(kind)
  local saved = W.scanCache and W.scanCache.snapshots[kind]
  if snapshotMatches(saved, kind) then return saved end
end
function W.LoadSnapshot()
  W.comparisonPriceSources = nil
  local saved = W.GetSnapshot(W.IsWritView() and "writs" or "waylaid")
  local source = (not W.scanning and W.ResolveAuctionatorPrices(saved, W.GetCatalog())) or saved
  W.books = source and source.books or {}
  W.scannedAt = source and source.scannedAt or nil
  W.incomplete = source and source.incomplete or false
  W.scanTimeUnknown = source and source.timeUnknown or false
  W.targeted = source and source.targeted or false
  W.scanMode = source and source.mode == "fast" and "fast" or "full"
  W.auctionatorSource = source and source.auctionatorSource or nil
  W.message = nil; W.scanError = false
end

function W.AuctionatorAPI()
  return Auctionator and Auctionator.API and Auctionator.API.v1
end

 
 
 
function W.RegisterAuctionatorScanListener()
  local bus = Auctionator and Auctionator.EventBus
  if not bus or type(bus.Register) ~= "function" then return end
  local pending, seen = {}, W.auctionatorScanEvents or {}
  for _, scan in ipairs({"FullScan", "IncrementalScan"}) do
    local object = Auctionator[scan]
    local event = object and object.Events and object.Events.ScanComplete
    if type(event) == "string" and not seen[event] then pending[#pending + 1] = event end
  end
  if #pending == 0 then return end
  local listener = W.auctionatorListener or {}
  function listener:ReceiveEvent(_, rows)
    local api = W.AuctionatorAPI()
    if not W.db or not api or not api.GetAuctionPriceByItemID or type(rows) ~= "table" then return end
    local wanted, observations = {}, {}
    for _, catalog in ipairs({WaylaidCostCrates, WaylaidCostWrits}) do
      for _, order in ipairs(catalog) do
        wanted[order.itemID] = true
        for _, bundle in ipairs(order.bundles) do
          local id = W.itemIDs[bundle[2]]
          if id then wanted[id] = true end
        end
      end
    end
    local stamp = time()
    for _, row in ipairs(rows) do
      local info = type(row) == "table" and (row.replicateInfo or row.auctionInfo)
      local id, count, buyout
      if type(info) == "table" then
        id, count, buyout = info[17], info[3], info[10]
      elseif type(row) == "table" and type(row.itemKey) == "table" then
        id, count, buyout = row.itemKey.itemID, row.totalQuantity, row.minPrice
      end
      if wanted[id] and type(count) == "number" and count > 0
        and type(buyout) == "number" and buyout > 0 then
        local ok, price = pcall(api.GetAuctionPriceByItemID, "WaylaidCost", id)
        if ok and type(price) == "number" and price > 0 and price < math.huge then
          observations[id] = {price = price, scannedAt = stamp}
        end
      end
    end
    W.scanCache.auctionatorObservations = observations
    if not W.scanning then W.LoadSnapshot(); W.Refresh() end
  end
  local ok = pcall(bus.Register, bus, listener, pending)
  if ok then
    W.auctionatorListener, W.auctionatorScanEvents = listener, seen
    for _, event in ipairs(pending) do seen[event] = true end
  end
end

function W.ResolveAuctionatorPrices(saved, orders, materialOnly)
  local api = W.AuctionatorAPI()
  if not W.db or W.db.auctionatorPrices == false
    or not api or not api.GetAuctionPriceByItemID then return end
  local books, seen, found = {}, {}, false
  if saved and not materialOnly then
    for name, book in pairs(saved.books) do books[name] = book end
  end
  local observations = W.scanCache.auctionatorObservations
  local function add(name, id, quality)
    if not id or seen[name] then return end
    seen[name] = true
    if not saved then
      books[name] = {databaseMissing = true, {quality = quality, itemID = id}}
    elseif materialOnly then
      books[name] = saved.books[name]
    end
    local ok, price = pcall(api.GetAuctionPriceByItemID, "WaylaidCost", id)
    if not ok or type(price) ~= "number" or price <= 0 or price >= math.huge then return end
    local age
    if api.GetAuctionAgeByItemID then
      local success, value = pcall(api.GetAuctionAgeByItemID, "WaylaidCost", id)
      if success and type(value) == "number" and value >= 0 then age = value end
    end
     
     
     
    local observation = observations and observations[id]
    local observedNewer = observation and observation.price == price
      and type(observation.scannedAt) == "number" and observation.scannedAt <= time()
      and saved and observation.scannedAt > saved.scannedAt
    if saved and not observedNewer and (saved.timeUnknown or saved.scannedAt <= 0 or not age
      or time() - saved.scannedAt <= (age + 1) * 86400) then return end
    books[name] = {databasePrice = price, ageDays = age,
      {quality = quality, itemID = id}}
    found = true
  end
  for _, order in ipairs(orders) do
    if not materialOnly then add(order.name, order.itemID, order.quality) end
    for _, bundle in ipairs(order.bundles) do add(bundle[2], bundle[3] or order.requiredItemID) end
  end
  if found then
    return {books = books, scannedAt = saved and saved.scannedAt or 0, mode = "fast",
      auctionatorSource = saved and "mixed" or true, timeUnknown = not saved}
  end
end

function W.AuctionatorSourceLabel(source, writs)
  if W.QuietAuctionatorEstimates({auctionatorSource=source}) then return "Auctionator" end
  if writs then
    return source == "mixed" and "Mixed prices · Auctionator included" or "Auctionator prices · stock unknown"
  end
  return source == "mixed" and "Mixed prices; Auctionator estimates included" or "Auctionator estimate; stock unknown"
end

function W.AuctionatorShoppingAvailable()
  local api = W.AuctionatorAPI()
  return W.db and W.db.auctionatorSearch ~= false and api and api.MultiSearchAdvanced
end

 
 
function W.QuietAuctionatorEstimates(source, settings)
  local mode = settings and settings.auctionatorOnly
  local enabled = settings and settings.auctionatorPrices
  if mode == nil then mode = W.db and W.db.auctionatorOnly end
  if enabled == nil then enabled = W.db and W.db.auctionatorPrices end
  return mode and enabled ~= false
    and (source or W).auctionatorSource == true
end

function W.SearchAuctionator(items)
  if not W.AuctionatorShoppingAvailable() or not AuctionHouseFrame or not AuctionHouseFrame:IsShown() then return false end
  local terms = {}
  for _, item in ipairs(items) do
    local name = W.LocalItemName(item.name)
    if not name then
      local id = W.itemIDs[item.name]
      if id and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
      return false
    end
    terms[#terms + 1] = {searchString = name, isExact = true, quantity = item.quantity or 1,
      quality = item.quality and item.quality > 0 and item.quality or nil}
  end
  W.CancelScan("Scan stopped: opened Buy search")
  GameTooltip:Hide()
  local ok = pcall(W.AuctionatorAPI().MultiSearchAdvanced, "WaylaidCost", terms)
  return ok
end
function W.SetOrderKind(kind)
  if not W.db then return end
  if kind == "writs" and not W.db.enableWrits then return end
  kind = kind == "writs" and "writs" or "waylaid"
  if W.db.orderKind == kind and not (W.panel and W.panel.bagView) then return end
  W.CancelScan("Scan stopped: changed order type")
  if W.panel then W.panel.bagView = nil end
  W.db.orderKind = kind
  W.LoadSnapshot()
  if W.panel then W.panel.expanded = {}; W.panel.scroll:SetVerticalScroll(0) end
  W.Refresh()
end

function W.InitRewardDefaults()
  W.db.rewards = W.db.rewards or {}
  local version = W.db.rewardDataVersion or 0
  if version >= 4 then return end
  if version < 2 then
    for _, family in ipairs({"Apprentice", "Journeyman", "Expert", "Artisan"}) do
      local old = W.db.rewards[family]
       
      if not old or (old[1] == 5 and old[2] == 20) then
        local defaults = W.favorDefaults[family]
        W.db.rewards[family] = (family == "Artisan" or family == "Expert") and {} or {defaults[1], defaults[2]}
      end
    end
  end
  if version < 3 then
     
    local expert = W.db.rewards.Expert or {}
    W.db.rewards.Expert = expert
    if expert[1] == nil then expert[1] = W.favorDefaults.Expert[1] end
    if expert[2] == nil then expert[2] = W.favorDefaults.Expert[2] end
  end
  local artisan = W.db.rewards.Artisan or {}
  W.db.rewards.Artisan = artisan
  if artisan[1] == nil then artisan[1] = W.favorDefaults.Artisan[1] end
  if artisan[2] == nil then artisan[2] = W.favorDefaults.Artisan[2] end
  W.db.rewardDefaultsInitialized = true
  W.db.rewardDataVersion = 4
end

function W.WritIsActive(order)
  return order.questID and C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(order.questID)
end

local recentWritTurnIns = {}
function W.WritResetSeconds()
  local getReset = C_DateAndTime and C_DateAndTime.GetSecondsUntilDailyReset or GetQuestResetTime
  local seconds = getReset and getReset()
  if type(seconds) == "number" and seconds >= 0 and seconds <= 25 * 3600 then return seconds end
end
function W.WritIsDoneToday(order)
  local id = order.questID
  local expires = recentWritTurnIns[id]
  if expires and GetTime() < expires then return true end
  local isCompleted = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
  return id and isCompleted and isCompleted(id)
end
function W.WritResetDisplay(seconds, clockFormat)
  local remaining = math.ceil(seconds / 60)
  local countdown = remaining < 60 and W.Text("%d min", remaining)
    or W.Text("%d h %d min", math.floor(remaining / 60), remaining % 60)
  local realmTime = C_DateAndTime and C_DateAndTime.GetServerTimeLocal and C_DateAndTime.GetServerTimeLocal()
  local serverTime = GetServerTime and GetServerTime()
  if not serverTime or serverTime <= 0 then return countdown end
  local reset = serverTime + seconds
  local realmClock
  if realmTime and realmTime > 0 then
     
    local offset = math.floor((realmTime - serverTime + 450) / 900) * 900
    realmClock = date("!" .. clockFormat, reset + offset)
  end
  return countdown, realmClock, date(clockFormat, reset)
end
function W.AddWritResetDetails(tooltip, example)
  if W.TooltipSettings(tooltip).tooltipCompletion == false then return end
  local seconds = W.WritResetSeconds()
  local preview = W.TooltipPreview(tooltip)
  if preview and (example or (not seconds and preview.exampleKey == "tooltipCompletion")) then
    if not example then tooltip:AddLine(W.Text("Example (preview only)"), 1, 0.82, 0.45) end
    seconds = 5400
  end
  if not seconds then return end
  local countdown, realmClock, localClock = W.WritResetDisplay(seconds, "%Y-%m-%d %H:%M")
  tooltip:AddDoubleLine(W.Text("Daily reset in"), countdown, 1, 0.82, 0.45, 1, 1, 1)
  if realmClock then tooltip:AddDoubleLine(W.Text("Realm time"), realmClock, 0.8, 0.85, 0.9, 1, 1, 1) end
  if localClock then tooltip:AddDoubleLine(W.Text("Local time"), localClock, 0.8, 0.85, 0.9, 1, 1, 1) end
end
function W.AddWritCompletion(tooltip, order)
  if W.TooltipSettings(tooltip).tooltipCompletion == false then return end
  local done = W.WritIsDoneToday(order)
  local preview = W.TooltipPreview(tooltip)
  local example = not done and preview and preview.exampleKey == "tooltipCompletion"
  if not done and not example then return end
  W.TooltipGroup(tooltip, "tooltipCompletion")
  if example then tooltip:AddLine(W.Text("Example (preview only)"), 1, 0.82, 0.45) end
  tooltip:AddLine(W.Text("Turned in today"), 1, 0.57, 0.33)
  W.AddWritResetDetails(tooltip, example)
end

function W.OpenWritQuest(order)
  if not W.WritIsActive(order) then return end
  if QuestMapFrame_OpenToQuestDetails then QuestMapFrame_OpenToQuestDetails(order.questID)
  elseif ShowQuestLog then ShowQuestLog() end
end

local function writPlaceLabel(place, zoneFirst)
  local recipient = place.npc or place.object or W.L("Unknown recipient")
  local zone = W.L(place.zone)
  if zoneFirst then return zone .. " · " .. recipient end
  return recipient .. " · " .. zone
end

function W.WritDestination(order, zoneFirst)
  local first = order.turnIns and order.turnIns[1]
  if first then return writPlaceLabel(first, zoneFirst) end
  return W.WritIsActive(order) and "Destination: see the quest log" or "Destination: see quest details"
end
function W.AddWritDetails(tooltip, order, includeWrit, explanations, cashback)
  local settings = W.TooltipSettings(tooltip)
  if settings.tooltipRewards == false and settings.tooltipDelivery == false and explanations == false then return end
  W.TooltipGroup(tooltip, nil)
  tooltip:AddLine(W.Text(" "))
  if settings.tooltipRewards ~= false then
    W.TooltipGroup(tooltip, "tooltipRewards")
    local reputation, faction, base = W.Reputation(order, settings)
    tooltip:AddDoubleLine(W.Text(reputation == base and "Base reputation" or "Reputation"),
      W.Text(reputation and (reputation .. " · " .. faction) or "Unknown"), 1, 0.82, 0.45, 0.8, 0.88, 1)
  end
  if settings.tooltipDelivery ~= false then
    W.TooltipGroup(tooltip, "tooltipDelivery")
    if order.turnIns and #order.turnIns > 0 then
      tooltip:AddLine(W.Text("Recorded delivery locations"), 1, 0.82, 0.45)
      for _, place in ipairs(order.turnIns) do
        local coord = place.coord and string.format(" (%.1f, %.1f)", place.coord[1], place.coord[2]) or ""
        tooltip:AddLine(W.Text(writPlaceLabel(place) .. coord), 0.85, 0.88, 0.94, true)
      end
    else
      tooltip:AddLine(W.Text(W.WritDestination(order)), 0.85, 0.88, 0.94, true)
    end
  end
  if settings.tooltipRewards ~= false then
    W.TooltipGroup(tooltip, "tooltipRewards")
    local observed = observedWritReward(order)
    if observed then
      tooltip:AddLine(W.Text("Rewards last shown by your quest"), 1, 0.82, 0.45)
      if not cashback and observed.money and observed.money > 0 then tooltip:AddDoubleLine(W.Text("Money"),W.Text(W.Money(observed.money)), 0.85, 0.88, 0.94, 1, 1, 1) end
      for _, reward in ipairs(observed.items or {}) do tooltip:AddLine(W.Text(reward), 0.85, 0.88, 0.94, true) end
      if not observed.money or observed.money == 0 then
        if #(observed.items or {}) == 0 then tooltip:AddLine(W.Text("Payment not shown; check the quest reward screen."), 0.7, 0.75, 0.82, true) end
      end
      if settings.tooltipPriceSource ~= false then
        W.TooltipGroup(tooltip, "tooltipPriceSource")
        tooltip:AddLine(W.Text("Observed: " .. date("%Y-%m-%d %H:%M", observed.at)), 0.55, 0.61, 0.7)
      end
    else
      tooltip:AddLine(W.Text("Payment: check the quest reward screen; not yet recorded."), 0.7, 0.75, 0.82, true)
    end
    W.TooltipGroup(tooltip, "tooltipRewards")
    W.AddCoinPouchTooltip(tooltip, order)
  end
  if explanations ~= false then
    W.TooltipGroup(tooltip, "tooltipExplanations")
    if not cashback then
      tooltip:AddLine(W.Text(includeWrit == false and "Requested goods only; writ purchase is excluded. Payment is not deducted."
        or "Totals include the writ and requested goods. Payment is not deducted."), 0.65, 0.74, 0.84, true)
    end
  end
end

local byQuest = {}
for _, order in ipairs(WaylaidCostWrits) do byQuest[order.questID] = order end
local function saveWritReward(id, money, items)
  local observed = observedWritReward(byQuest[id])
  W.db.writRewards = W.db.writRewards or {}
  W.db.writRewards[id] = {money = money, items = items, at = time(), key = W.characterKey, locale = W.Locale()}
  return not observed or observed.money ~= money
end

local quests = CreateFrame("Frame")
quests:RegisterEvent("QUEST_DETAIL")
quests:RegisterEvent("QUEST_COMPLETE")
quests:RegisterEvent("QUEST_LOG_UPDATE")
quests:RegisterEvent("QUEST_TURNED_IN")
quests:SetScript("OnEvent", function(_, event, ...)
  if not W.db then return end
  if event == "QUEST_TURNED_IN" then
    local id, _, money = ...
    local hasMoney = type(money) == "number" and money >= 0
    if W.db.enableWrits and byQuest[id] then
       
      local seconds = W.WritResetSeconds()
      if seconds then recentWritTurnIns[id] = GetTime() + seconds end
      local observed = observedWritReward(byQuest[id])
      if hasMoney then saveWritReward(id, money, observed and observed.items or {}) end
      if W.IsWritView() or W.reputationComparison then W.Refresh() end
    elseif hasMoney and W.Receipt and id == W.Receipt.questID then
      if W.db.receiptCashback ~= money then
        W.db.receiptCashback = money
        if W.db.cashback then W.Refresh() end
      end
    elseif hasMoney and crateQuests[id] then
      W.db.crateCashback = W.db.crateCashback or {}
      if W.db.crateCashback[id] ~= money then
        W.db.crateCashback[id] = money
        if W.db.cashback then W.Refresh() end
      end
    end
    return
  end
  if not W.db.enableWrits then return end
  if event == "QUEST_LOG_UPDATE" then
    if W.panel and W.panel:IsShown() and (W.IsWritView() or W.reputationComparison) then W.Draw() end
    return
  end
  local id = GetQuestID and GetQuestID()
  if not byQuest[id] then return end
  local items = {}
  if GetQuestItemInfo then
    for _, kind in ipairs({{"reward", GetNumQuestRewards}, {"choice", GetNumQuestChoices}}) do
      for i = 1, (kind[2] and kind[2]() or 0) do
        local name, _, quantity = GetQuestItemInfo(kind[1], i)
        if not name then return end
        items[#items + 1] = (kind[1] == "choice" and "Choice: " or "") .. (quantity or 1) .. "× " .. name
      end
    end
  end
  local changed = saveWritReward(id, GetRewardMoney and GetRewardMoney() or nil, items)
  if changed and W.db.cashback and (W.IsWritView() or W.reputationComparison) then W.Refresh() end
end)
