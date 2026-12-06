local addonName, W = ...
local addon = CreateFrame("Frame")
local metadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
W.version = metadata and metadata(addonName, "Version") or "1.0.7-dev"
W.author = metadata and metadata(addonName, "Author") or "Shakam"
W.target = metadata and metadata(addonName, "X-Game-Version") or "WoW Forever 1.60.1"
W.icon = "Interface\\AddOns\\" .. addonName .. "\\Assets\\Icon"
W.logo = "Interface\\AddOns\\" .. addonName .. "\\Assets\\Logo"
W.upgradeArrow = "Interface\\AddOns\\" .. addonName .. "\\Assets\\UpgradeArrow"
W.downgradeArrow = "Interface\\AddOns\\" .. addonName .. "\\Assets\\DowngradeArrow"
W.supportQR = "Interface\\AddOns\\" .. addonName .. "\\Assets\\KoFiQR"
W.supportIcon = "Interface\\AddOns\\" .. addonName .. "\\Assets\\KoFiIcon"
W.title = W.Text("WaylaidCost — Crates & Writs")
W.books = {}
local ahOpen = false
local selectTab
local auctionatorTabLibrary
local auctionatorTabID = "AuctionatorTabs_Auctionator"
local function chat(text) print("|cff79c4ffWaylaidCost:|r " .. W.Text(text)) end
function W.ShowHelp(welcome)
  chat(welcome and "Welcome! Compare Crates and Writs in the auction house's Waylaid tab."
    or "Open the auction house and use /wcrate to open the Waylaid tab.")
  chat("Settings work anywhere: /wcrate config, or right-click the minimap icon. Open Tooltips to choose which details appear.")
  chat("/wcrate setup replays the guided tooltip tutorial. /wcrate help shows these commands.")
  chat("/wcrate guide replays the auction-house guide: scans, receipts and reputation planning.")
  chat("/wcrate status shows client information for bug reports.")
end
function W.MaybeOfferAuctionGuide()
  if not W.db or not ahOpen or not W.panel or not W.panel:IsShown() then return end
  if W.IsBagView() then return end
  if W.settings and W.settings:IsShown() then return end
  if W.db.tooltipIntroPending then return end
  if W.panel.auctionGuide and W.panel.auctionGuide.active then W.auctionGuideRequested = nil; return end
  if W.db.auctionTourSeen and not W.auctionGuideRequested then return end
  if InCombatLockdown and InCombatLockdown() then addon:RegisterEvent("PLAYER_REGEN_ENABLED"); return end
  local guide = W.panel.auctionGuide
  if guide and guide:Offer(W.auctionGuideRequested) then W.auctionGuideRequested = nil end
end
function W.StartAuctionGuide()
  if not W.db then return end
  W.setupRequested = nil
  W.auctionGuideRequested = true
  if not ahOpen then
    chat("Open the auction house and the Waylaid tab; the guide will start there."); return
  end
  if InCombatLockdown and InCombatLockdown() then
    addon:RegisterEvent("PLAYER_REGEN_ENABLED"); chat("The auction-house guide will open after combat."); return
  end
  if W.settings then W.settings:Hide() end
  W.Open()
  if W.IsBagView() then W.SetOrderKind("waylaid") end
  local guide = W.panel and W.panel.auctionGuide
  if guide and guide.active and guide.step ~= 1 then guide:Stop() end
  W.MaybeOfferAuctionGuide()
end
function W.StartTooltipSetup()
  if not W.db then return end
  W.auctionGuideRequested = nil
  if InCombatLockdown and InCombatLockdown() then
    W.setupRequested = true; addon:RegisterEvent("PLAYER_REGEN_ENABLED")
    chat("The tooltip tutorial will open after combat."); return
  end
  W.ShowSettings("tooltips")
  local guide = W.settings.tooltipGuide
  if guide.active and guide.step == 1 then return end
  guide:Stop(); guide:Offer(true)
end
local function showTooltipSetup()
  if not W.db then return end
  if W.db.welcomeShown and not W.db.tooltipIntroPending and not W.setupRequested then return end
  if InCombatLockdown and InCombatLockdown() then addon:RegisterEvent("PLAYER_REGEN_ENABLED"); return end
  addon:UnregisterEvent("PLAYER_REGEN_ENABLED")
  if not W.db.welcomeShown then
    if not W.db.settingsVisited or not W.db.tooltipsVisited then W.ShowHelp(true) end
    W.db.welcomeShown = true
  end
  if W.setupRequested then W.setupRequested = nil; W.StartTooltipSetup()
  elseif W.db.tooltipIntroPending and not W.db.tooltipTourSeen then
    W.db.tooltipIntroPending = nil; W.ShowSettings("tooltips")
  end
end

function W.Refresh()
   
  if W.settings and W.settings.preview then W.settings.preview.crateComparison = nil end
   
   
  if not W.db or not W.panel or not W.panel:IsShown() then return end
  if W.IsBagView() then W.Draw(); return end
  local catalog = W.GetCatalog()
  local rows = W.Evaluate(catalog, W.books, W.db, W.scannedAt, W.incomplete, W.targeted)
  local visible = W.GetVisibleCatalog()
  W.results = rows
  if visible ~= catalog then
     
     
    local included = {}
    for _, order in ipairs(visible) do included[order] = true end
    W.results = {}
    for _, item in ipairs(rows) do
      if included[item.crate] then W.results[#W.results + 1] = item end
    end
  end
  W.reputationComparison = W.BuildReputationComparison(rows)
  if not W.IsWritView() then
    for _, item in ipairs(W.results) do
      item.receiptConversion = W.ReceiptConversion(item.ratio, W.reputationComparison.empty, item.estimated or W.incomplete)
    end
  end
  W.Draw()
end
local function compactAuctionTab(tab, auctionHouse)
  local point, relative, relativePoint, x, y = tab:GetPoint(1)
  local function isCollapsed()
    return auctionHouse.GetScale and auctionHouse:GetScale() < 0.5
  end
  local function layout()
    if isCollapsed() then return end
     
     
    tab:ClearAllPoints(); tab:SetPoint(point, relative, relativePoint, x, y)
    PanelTemplates_TabResize(tab, 20, nil, 70, 140)
  end
  local pending
  local function queueLayout()
    if pending or not ahOpen or isCollapsed() then return end
    pending = true
    C_Timer.After(0, function()
      pending = false
      if ahOpen and auctionHouse:IsShown() then layout() end
    end)
  end
   
   
  if auctionHouse.SetScale then hooksecurefunc(auctionHouse, "SetScale", queueLayout) end
  hooksecurefunc(auctionHouse, "SetDisplayMode", function(_, mode)
    if mode and #mode > 0 then queueLayout() end
  end)
  tab:HookScript("OnShow", layout)
  tab:HookScript("OnEvent", function(_, event)
    if event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" then layout() end
  end)
  tab:RegisterEvent("DISPLAY_SIZE_CHANGED"); tab:RegisterEvent("UI_SCALE_CHANGED")
  W.panel:HookScript("OnShow", layout)
  layout()
end
local function attach()
  if W.panel or not AuctionHouseFrame then return end
  local parent = AuctionHouseFrame
  W.BuildUI(parent)
   
  local lib = LibStub and LibStub:GetLibrary("LibAHTab-1-0", true)
  if lib then
    lib:CreateTab("WaylaidCost", W.panel, "Waylaid", W.title)
    W.ahTab = lib:GetButton("WaylaidCost")
    compactAuctionTab(W.ahTab, parent)
    selectTab = function() lib:SetSelected("WaylaidCost") end
  elseif parent.SetDisplayMode and parent.Tabs and #parent.Tabs > 0 then
     
     
    local previousTab = parent.Tabs[#parent.Tabs]
    local tabHost = CreateFrame("Frame", nil, parent)
    tabHost:SetSize(1, 1)
    tabHost:SetPoint("CENTER", previousTab, "RIGHT", 6, 0)
    local tab = CreateFrame("Button", "WaylaidCostAHTab", tabHost, "AuctionHouseFrameDisplayModeTabTemplate")
    W.ahTab = tab
    tab:SetText(W.Text("Waylaid")); PanelTemplates_TabResize(tab, 20, nil, 70)
    tab:SetPoint("LEFT", tabHost, "CENTER", 0, 0)
    compactAuctionTab(tab, parent)
    PanelTemplates_DeselectTab(tab)
    hooksecurefunc(parent, "SetDisplayMode", function()
      W.panel:Hide(); PanelTemplates_DeselectTab(tab)
    end)
    selectTab = function()
      parent:SetDisplayMode({}); parent.displayMode = nil
      for _, native in ipairs(parent.Tabs) do PanelTemplates_DeselectTab(native) end
      PanelTemplates_SelectTab(tab)
      if parent.SetTitle then parent:SetTitle(W.Text(W.title)) end
      W.panel:Show()
    end
    tab:SetScript("OnClick", selectTab)
  else
     
    local tab = CreateFrame("Button", "WaylaidCostAHTab", parent, "UIPanelButtonTemplate")
    W.ahTab = tab
    tab:SetSize(95, 22); tab:SetPoint("TOPRIGHT", -40, -4); tab:SetText(W.Text("Waylaid"))
    selectTab = function() W.panel:SetShown(not W.panel:IsShown()) end
    tab:SetScript("OnClick", selectTab)
  end
end

function W.Open()
  if not ahOpen then W.ShowHelp(); return end
  attach(); if selectTab then selectTab() end
  if not W.db.settingsVisited and not W.db.settingsHintShown then
    chat("Settings work anywhere: /wcrate config, or right-click the minimap icon. Open Tooltips to choose which details appear.")
    W.db.settingsHintShown = true
  end
end

local function searchNativeBuy(name, quantity)
  if not ahOpen then chat("Open the auction house first."); return end
  local ah = AuctionHouseFrame
  local bar = ah and ah.SearchBar
  local categories = ah and ah.CategoriesList
  local localized = W.LocalItemName(name)
  if not localized then
    local id = W.itemIDs[name]
    if id and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    chat("Localized item data is not loaded. Try again after it loads.")
    return
  end
  name = localized
  if not (bar and bar.SetSearchText and bar.StartSearch and categories and categories.SetSelectedCategory
    and ah.SetDisplayMode and AuctionHouseFrameDisplayMode and AuctionHouseFrameDisplayMode.Buy) then
    chat("Buy search is unavailable on this client. Search manually for: " .. name)
    return
  end
  W.CancelScan("Scan stopped: opened Buy search")
  GameTooltip:Hide()
  local gamepadUI = InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
  if gamepadUI then
    local api = C_AuctionHouse
    if not (api and api.SendBrowseQuery and api.IsThrottledMessageSystemReady) then
      chat(W.Text("Buy search is unavailable on this client. Search manually for: %s", name))
      return
    end
    if not api.IsThrottledMessageSystemReady() then
      chat("The auction house is busy. Try again shortly.")
      return
    end
    local filters = bar.FilterButton
    local query = {searchString = name, sorts = {}, itemClassFilters = {},
      filters = filters and filters.CalculateFiltersArray and filters:CalculateFiltersArray() or {}}
    if bar.GetLevelFilterRange then query.minLevel, query.maxLevel = bar:GetLevelFilterRange() end
     
    api.SendBrowseQuery(query)
    ah:SetDisplayMode(AuctionHouseFrameDisplayMode.Buy)
    if W.panel and W.panel:IsShown() then W.panel:Hide() end
    if quantity then chat(W.Text("Need %d × %s.", quantity, name)) end
    return
  end
  if W.panel then W.panel:Hide() end
  categories:SetSelectedCategory(nil)
  ah:SetDisplayMode(AuctionHouseFrameDisplayMode.Buy)
  if PanelTemplates_SetTab then PanelTemplates_SetTab(ah, 1) end
  if ah.UpdateTitle then ah:UpdateTitle() end
  if bar.FilterButton and bar.FilterButton.Reset then bar.FilterButton:Reset() end
  bar:SetSearchText(name)
  if bar.SearchBox and bar.SearchBox.ClearFocus then bar.SearchBox:ClearFocus() end
  if C_AuctionHouse and C_AuctionHouse.IsThrottledMessageSystemReady and C_AuctionHouse.IsThrottledMessageSystemReady() then
    bar:StartSearch()
  else
    chat("Search prepared in Buy. Click Search when the auction house is ready.")
  end
  if quantity then chat(W.Text("Need %d × %s.", quantity, name)) end
end

function W.SearchInBuy(name, quantity)
  if not ahOpen then chat("Open the auction house first."); return end
  if type(name) ~= "string" or name == "" then return end
  if W.SearchAuctionator({{name=name, quantity=quantity or 1}}) then return end
  searchNativeBuy(name, quantity)
end

local function cheapestCrateGoods(options, books, scanned, incomplete, preferredName)
  local best, cost
  for _, option in ipairs(options) do
    local quote = W.Quote(books[option.name], option.quantity, scanned, incomplete)
    if quote.cost and (not cost or quote.cost < cost or (quote.cost == cost and option.name == preferredName)) then
      best, cost = option, quote.cost
    end
  end
  return best, cost
end

local function checkedCrateGoods(options, books, previous)
  local best, cost = cheapestCrateGoods(options, books, true, false, previous and previous.name)
  if not best then
    chat("No filling option has enough available stock.")
  elseif previous and previous.name ~= best.name then
    chat(W.Text("After checking prices and stock, the cheapest fill is now %d × %s for %s.",
      best.quantity, W.ItemLabel(best.name), W.Price(cost)))
  end
  return best
end

local function searchOrder(crate, quality, goods, live)
  if goods and W.SearchAuctionator({{name=crate.name, quantity=1, quality=quality},
    {name=goods.name, quantity=goods.quantity}}) then return end
  if live then searchNativeBuy(goods.name, goods.quantity)
  else W.SearchInBuy(crate.name) end
end

function W.SearchOrder(item)
  local crate = item.crate
  if crate.kind == "writ" or not W.db.liveCrateSearch then
    searchOrder(crate, item.quality, item.best)
    return
  end
  if not ahOpen or W.scanning then return end
  GameTooltip:Hide()
  W.CheckCrateMaterialPrices({crate}, function(books)
    if not W.db.liveCrateSearch then return end
    local best = checkedCrateGoods(item.bundles, books, item.best)
    if best then searchOrder(crate, item.quality, best, true) end
  end)
end

local function missingCrateGoods(itemID, perCrate, quantity)
  return perCrate * quantity - (W.BagItemCount(itemID) or 0)
end

local function bagCrateOptions(crate, quantity)
  quantity = math.min(quantity, W.BagItemCount(crate.itemID) or 0)
  if quantity < 1 then return end

  local options = {}
  for _, bundle in ipairs(crate.bundles) do
    local itemID = bundle[3] or W.itemIDs[bundle[2]]
    local missing = missingCrateGoods(itemID, bundle[1], quantity)
    if missing <= 0 then chat("You already have enough materials in your bags."); return end
    options[#options + 1] = {name = bundle[2], quantity = missing, itemID = itemID, perCrate = bundle[1]}
  end
  return options
end

function W.SearchBagCrate(crate, quantity, owner)
  if not ahOpen then chat("Open the auction house first."); return end
  if not W.IsBagView() then return end
  if InCombatLockdown and InCombatLockdown() then return end
  if W.db.liveCrateSearch and W.scanning then return end
  local options = bagCrateOptions(crate, quantity)
  if not options then return end

  local saved = W.GetSnapshot("waylaid")
  local source = W.ResolveAuctionatorPrices(saved, {crate}, true) or saved
  local best = source and cheapestCrateGoods(options, source.books, source.scannedAt, source.incomplete)
  if W.db.liveCrateSearch then
    GameTooltip:Hide()
    W.CheckCrateMaterialPrices({crate}, function(books)
      if not W.IsBagView() or not W.db.liveCrateSearch then return end
      local currentOptions = bagCrateOptions(crate, quantity)
      if not currentOptions then return end
      local checked = checkedCrateGoods(currentOptions, books, best)
      if checked then W.SearchInBuy(checked.name, checked.quantity) end
    end)
    return
  end
  if best then W.SearchInBuy(best.name, best.quantity); return end
  if #options == 1 then W.SearchInBuy(options[1].name, options[1].quantity); return end

  if W.SearchAuctionator(options) then
    chat("Choose one filling option from the Auctionator results.")
  elseif MenuUtil and MenuUtil.CreateContextMenu then
    GameTooltip:Hide()
    MenuUtil.CreateContextMenu(owner, function(_, menu)
      menu:CreateTitle(W.Text("Choose one filling option"))
      for _, option in ipairs(options) do
        menu:CreateButton(W.Text("%d × %s", option.quantity, W.ItemLabel(option.name)), function()
          if not W.IsBagView() then return end
          local cratesInBags = W.BagItemCount(crate.itemID) or 0
          local missing = missingCrateGoods(option.itemID, option.perCrate, math.min(quantity, cratesInBags))
          if missing > 0 then searchNativeBuy(option.name, missing) end
        end)
      end
    end)
  else
    chat("Choose one filling option")
    for _, option in ipairs(options) do chat(W.Text("%d × %s", option.quantity, W.ItemLabel(option.name))) end
  end
end

local function bagShoppingItems(selection, source)
  local purchases, names, inventory = {}, {}, {}
  local function count(id)
    if not id then return 0 end
    if inventory[id] == nil then inventory[id] = W.BagItemCount(id) or 0 end
    return inventory[id]
  end
  for _, entry in ipairs(selection) do
    local crate = entry.crate
    local quantity = math.min(entry.quantity, count(crate.itemID))
    if quantity > 0 then
      local best, bestAdditionalCost
      for _, bundle in ipairs(crate.bundles) do
        local name = bundle[2]
        local previous = purchases[name]
         
        local required = (previous and previous.required or 0) + bundle[1] * quantity
        local missing = math.max(0, required - count(bundle[3] or W.itemIDs[name]))
        local cost = missing == 0 and 0 or (source and W.Quote(source.books[name], missing, source.scannedAt, source.incomplete).cost)
        local additionalCost = cost and cost - (previous and previous.cost or 0)
        if additionalCost and (not best or additionalCost < bestAdditionalCost) then
          best = {name=name, required=required, quantity=missing, cost=cost}
          bestAdditionalCost = additionalCost
        end
      end
      if not best then return nil, crate end
      if not purchases[best.name] then names[#names + 1] = best.name end
      purchases[best.name] = best
    end
  end
  local items = {}
  for _, name in ipairs(names) do
    if purchases[name].quantity > 0 then items[#items + 1] = purchases[name] end
  end
  return items
end

function W.SearchBagShoppingList(selection, report)
  if not ahOpen or not W.IsBagView() or W.scanning or #selection == 0 then return end
  if InCombatLockdown and InCombatLockdown() then return end
  if not W.AuctionatorShoppingAvailable() then return end
  local crates = {}
  for _, entry in ipairs(selection) do crates[#crates + 1] = entry.crate end
  local saved = W.GetSnapshot("waylaid")
  local source = W.ResolveAuctionatorPrices(saved, crates, true) or saved
  local items, blocked = bagShoppingItems(selection, source)
  local function send(list, missingCrate, live)
    local message
    if missingCrate then
      message = W.Text(live and "Not enough stock for a filling option for %s. Adjust the quantity."
        or "No priced option for %s. Check prices or search that crate separately.", W.OrderName(missingCrate))
    elseif #list == 0 then
      message = W.Text("No materials to buy for the selected crates.")
    elseif not W.SearchAuctionator(list) then
      message = W.Text("Could not open the Auctionator list. Try again when item data is loaded.")
    end
    if message then
      report(message)
      chat(message)
    end
  end
  if not W.db.liveCrateSearch or (items and #items == 0) then send(items, blocked); return end
  W.CheckCrateMaterialPrices(crates, function(books)
    if not W.IsBagView() or not W.db.liveCrateSearch or not W.AuctionatorShoppingAvailable() then return end
    local checked, missingCrate = bagShoppingItems(selection, {books=books, scannedAt=true})
    if items and checked and #checked > 0 then
      local changed = #items ~= #checked
      for i, item in ipairs(checked) do
        if not items[i] or items[i].name ~= item.name or items[i].quantity ~= item.quantity then changed = true; break end
      end
      if changed then chat("Shopping list updated after checking prices, stock and your bags.") end
    end
    send(checked, missingCrate, true)
  end)
end

 
function WaylaidCost_CompartmentOnClick(_, button)
  GameTooltip:Hide()
  if button == "RightButton" then W.ToggleSettings() else W.Open() end
end
function WaylaidCost_CompartmentOnEnter(_, button)
  GameTooltip:SetOwner(button or UIParent, "ANCHOR_LEFT")
  GameTooltip:AddLine(W.Text("WaylaidCost " .. W.version), 1, 0.82, 0.45)
  GameTooltip:AddLine(W.Text("By " .. W.author .. " · " .. W.target), 0.8, 0.85, 0.9)
  GameTooltip:AddLine(W.Text("Compare crate costs per Merchant Favor."), 1, 1, 1, true)
  GameTooltip:AddLine(W.Text(ahOpen and "Click to open the Waylaid tab." or "Open the auction house first."), 0.7, 0.8, 0.9, true)
  GameTooltip:AddLine(W.Text("Right-click: settings and filters."), 1, 1, 1)
  GameTooltip:Show()
end
function WaylaidCost_CompartmentOnLeave()
  GameTooltip:Hide()
end

function W.Scan(mode)
  if W.scanning then W.CancelScan(); return end
  if not ahOpen then chat("Open the auction house first."); return end
  if not W.panel or not W.panel:IsShown() then W.Open() end
  W.StartTargetedScan(mode)
end

addon:RegisterEvent("PLAYER_LOGIN")
addon:RegisterEvent("PLAYER_ENTERING_WORLD")
addon:RegisterEvent("AUCTION_HOUSE_SHOW")
addon:RegisterEvent("AUCTION_HOUSE_CLOSED")
addon:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
addon:RegisterEvent("UPDATE_FACTION")
addon:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_LOGIN" then
    WaylaidCostDB = type(WaylaidCostDB) == "table" and WaylaidCostDB or {}
    W.db = WaylaidCostDB
    local firstUse = not next(W.db)
    W.RestoreTooltipPractice()
    W.RestoreAuctionPractice()
    if W.db.tooltipTourSeen == nil and (W.db.tooltipGuideCompleted or W.db.tooltipSetupVersion or W.db.tooltipsVisited) then
      W.db.tooltipTourSeen = true
      W.db.settingsVisited, W.db.tooltipsVisited = true, true
    end
    if firstUse then W.db.tooltipIntroPending = true end
    if W.db.tooltipTourSeen then W.db.tooltipIntroPending = nil end
    if W.db.settingsVisited and W.db.tooltipsVisited then W.db.welcomeShown = true end
    if W.db.tooltipFavorValue == nil then W.db.tooltipFavorValue = W.db.tooltipPriceChange end
    W.db.tooltipPriceChange = nil
     
    W.db.crateMode, W.db.receiptRepBonus = nil, nil
    local defaults = { details = false, showUnavailable = true, cashback = true, estimateCoinPouch = false,
      showMinimap = true, itemTooltips = true, materialTooltips = true, professionIndicators = true,
      enableWrits = true, orderKind = "waylaid", showBagCrates = false, liveCrateSearch = false,
      auctionatorPrices = true, auctionatorSearch = true, auctionatorOnly = false }
    for key, value in pairs(defaults) do if W.db[key] == nil then W.db[key] = value end end
    if not W.db.auctionatorPrices then W.db.auctionatorOnly = false end
    if W.db.professionIndicatorPosition == "after" then W.db.professionIndicatorPosition = "right" end
    if W.db.professionIndicatorPosition ~= "before" and W.db.professionIndicatorPosition ~= "right" then
      W.db.professionIndicatorPosition = "before"
    end
    if W.db.tooltipStyle ~= "simple" and W.db.tooltipStyle ~= "detailed" and W.db.tooltipStyle ~= "custom" then
       
      local legacy = W.db.tooltipExplanations ~= nil
      for _, option in ipairs(W.tooltipOptions) do if W.db[option[1]] ~= nil then legacy = true end end
      W.db.tooltipStyle = legacy and "detailed" or "simple"
    end
    for _, option in ipairs(W.tooltipOptions) do
      if W.db[option[1]] == nil then W.db[option[1]] = W.db.tooltipStyle == "detailed" or option[1] == "tooltipDelivery" end
    end
    W.InitTooltipVisibility()
    if W.db.tooltipExplanations ~= "shift" and W.db.tooltipExplanations ~= "always" and W.db.tooltipExplanations ~= "never" then
      W.db.tooltipExplanations = W.db.tooltipStyle == "simple" and "never" or "shift"
    end
    W.InitRewardDefaults()
    if C_Traits then
      self:RegisterEvent("TRAIT_CONFIG_UPDATED")
      self:RegisterEvent("TRAIT_CONFIG_LIST_UPDATED")
    end
    W.UpdateLegacyBonuses()
    local realm = GetRealmName()
    W.characterKey = realm .. ":" .. UnitName("player")
    W.InitScanCache(realm)
    W.RegisterAuctionatorScanListener()
    W.LoadSnapshot()
    W.BuildMinimap()
    W.RegisterOptions()
    W.InitItemTooltips()
    W.UpdateProfessionIndicators()
    auctionatorTabLibrary = AuctionatorTabContainerMixin and LibStub and LibStub:GetLibrary("LibAHTab-1-0", true)
    if auctionatorTabLibrary then
       
      hooksecurefunc(auctionatorTabLibrary, "CreateTab", function(_, id)
        if id == auctionatorTabID then attach() end
      end)
    end
    SLASH_WAYLAIDCOST1 = "/wcrate"
    SlashCmdList.WAYLAIDCOST = function(args)
      local command = (args or ""):lower():match("^%s*(.-)%s*$")
      if command == "status" then
        local version, build, _, interface = GetBuildInfo()
        chat("WaylaidCost " .. W.version)
        chat(W.L("Client: %s · Build: %s · Interface: %s · Locale: %s",
          tostring(version), tostring(build), tostring(interface), W.Locale()))
        if InputUtil and InputUtil.IsGamepadUIEnabled then
          chat("Gamepad UI: " .. (InputUtil.IsGamepadUIEnabled() and "on" or "off"))
        end
      elseif command == "config" then W.ToggleSettings()
      elseif command == "setup" then W.StartTooltipSetup()
      elseif command == "guide" then W.StartAuctionGuide()
      elseif command == "" then W.Open()
      else W.ShowHelp() end
    end
  elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED" then
    if event == "PLAYER_ENTERING_WORLD" and W.UpdateLegacyBonuses() then W.Refresh() end
    showTooltipSetup()
    if W.auctionGuideRequested and ahOpen and event == "PLAYER_REGEN_ENABLED" then W.StartAuctionGuide()
    else W.MaybeOfferAuctionGuide() end
    if event == "PLAYER_REGEN_ENABLED" then addon:UnregisterEvent("PLAYER_REGEN_ENABLED") end
  elseif event == "AUCTION_HOUSE_SHOW" then
    ahOpen = true
    W.RegisterAuctionatorScanListener()
    C_Timer.After(0, function()
      if ahOpen then
        if not auctionatorTabLibrary or auctionatorTabLibrary:DoesIDExist(auctionatorTabID) then attach() end
        W.Refresh()
      end
    end)
  elseif event == "AUCTION_HOUSE_CLOSED" then
    ahOpen = false; W.CancelScan("Scan cancelled: auction house closed")
    if W.panel then W.panel:Hide() end
  elseif event == "TRAIT_CONFIG_UPDATED" or event == "TRAIT_CONFIG_LIST_UPDATED" then
    if W.db then
      if W.UpdateLegacyBonuses() then W.Refresh() end
      if W.settings and W.settings:IsShown() then W.settings.SyncLegacyEdits() end
    end
  elseif event == "CURRENCY_DISPLAY_UPDATE" or event == "UPDATE_FACTION" then
    W.UpdateProgress()
  end
end)
