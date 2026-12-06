-- ForeverWatch: alerts you when chat matches your phrases, with a one-click whisper reply.
-- Commands: /fw help

local ADDON, NS = ...
NS = NS or {}
local MAX_ROWS = 8
local DEDUPE_SECONDS = 90
local ME = "Cadu Zinho"   -- your full character name (used for tests and to skip your own messages)

local DEFAULTS = {
  phrases = { "enchant", "crusader", "sader", "fiery", "revelation", "recovery", "speed" },  -- watch words
  ignore  = { "lfw", "wts", "lf work" },
  reply   = "Hi! I can do {links} - your mats, tips welcome. At Org, want an invite?",
  sound   = true,
  recipes = {},                              -- filled when you open a profession window
  aliases = { ["fiery"] = "fiery weapon" },  -- short word people type -> recipe name
  showcase = { enchanting = "" },  -- recipes to link when someone just asks for an enchanter
  autoInvite  = true,   -- invite automatically when they ask for something you have
  autoWords   = { "crusader", "fiery", "revelation", "recovery", "speed" },  -- names safe enough to auto-invite without a link
  autoWhisper = true,   -- whisper the reply automatically at the same time
  autoGeneric = true,   -- auto-whisper plain "LF enchanter" requests (no invite)
  joinMsg     = "Hey {name}! I'm ready when you are :D",   -- said in party when a customer joins ("" = off)
  tips        = {},     -- word in recipe name -> tip, e.g. crusader = "5g"
  tipDefault  = "",     -- tip for any other match (empty = none)
  services    = { "loom" },
  serviceReplies = { loom = "Hey! I can drop a Loom for you :D" },  -- own whisper per service (optional)  -- things you offer that aren't Enchanting recipes: auto + tip, no recipe needed
}

local db
local entries = {}   -- newest first: { sender, text, time, replied }
local CONTACT_MEMORY = 600   -- remember who you whispered/invited for 10 min (auto or by click)
local contacted = {}         -- "name" -> { w = time whispered, i = time invited }
local function Key(name) return Ambiguate(name, "short"):lower() end
local function Recent(name, what)
  local c = contacted[Key(name)]
  return c and c[what] and time() - c[what] < CONTACT_MEMORY or false
end
local function Mark(name, what)
  local k = Key(name)
  contacted[k] = contacted[k] or {}
  contacted[k][what] = time()
end

-- what people said (for the trade bar): the request FW matched + their last few whispers / party lines
local TALK_MEMORY = 3600
local talk = {}              -- "name" -> { req = { text, t }, list = { { text, t, kind }, ... newest last } }
local function Remember(sender, text, kind)
  if type(sender) ~= "string" or sender == "" or type(text) ~= "string" or text == "" then return end
  local k = Key(sender)
  local p = talk[k] or { list = {} }
  talk[k] = p
  local now = time()
  if kind == "request" then p.req = { text = text, t = now } end
  local last = p.list[#p.list]
  if last and last.text == text and now - last.t < 5 then                -- same line seen twice (whisper + match)
    if kind == "request" then last.req = true end
  else
    p.list[#p.list + 1] = { text = text, t = now, kind = kind, req = (kind == "request") or nil }
    while #p.list > 8 do table.remove(p.list, 1) end
  end
  for key, x in pairs(talk) do                                            -- forget anyone quiet for an hour
    local newest = x.list[#x.list]
    if not newest or now - newest.t > TALK_MEMORY then talk[key] = nil end
  end
end

local function Say(msg)
  print("|cff33ccffForeverWatch:|r " .. msg)
end

local function CopyDefaults()
  ForeverWatchDB = ForeverWatchDB or {}
  for k, v in pairs(DEFAULTS) do
    if ForeverWatchDB[k] == nil then
      if type(v) == "table" then
        local t = {}
        for i, x in pairs(v) do t[i] = x end
        ForeverWatchDB[k] = t
      else
        ForeverWatchDB[k] = v
      end
    end
  end
  db = ForeverWatchDB
  if not db.ignoreTbV1 then                        -- skip Thunder Bluff: "TB" / "Tbluff" (whole words, so WTB still works)
    db.ignoreTbV1 = true
    db.ignore = db.ignore or {}
    for _, w in ipairs({ "tb", "tbluff" }) do
      local have = false
      for _, x in ipairs(db.ignore) do if x:lower() == w then have = true end end
      if not have then table.insert(db.ignore, w) end
    end
  end
  db.showcase = db.showcase or {}
  db.showcase.enchanting = db.showcase.enchanting or ""
  if not db.servicesV1 then                        -- Loom (Tailoring 300 camping item) as a service
    db.servicesV1 = true
    db.services = db.services or {}
    local have = false
    for _, w in ipairs(db.services) do if w == "loom" then have = true end end
    if not have then table.insert(db.services, "loom") end
  end
  if not db.serviceRepliesV1 then
    db.serviceRepliesV1 = true
    db.serviceReplies = db.serviceReplies or {}
    if not db.serviceReplies.loom then db.serviceReplies.loom = "Hey! I can drop a Loom for you :D" end
  end
  if not db.servicesV2 then                        -- example Tailoring service
    db.servicesV2 = true
    local have = false
    for _, w in ipairs(db.services) do if w == "mooncloth bag" then have = true end end
    if not have then table.insert(db.services, "mooncloth bag") end
  end
  if not db.knownOnlyV1 then                       -- auto only for recipes you actually know
    db.knownOnlyV1 = true
    db.autoNeedRecipe = true
  end
  if not db.enchantOnlyV1 then                     -- rebrand: Enchanting only, words drive everything
    db.enchantOnlyV1 = true
    db.showcase.tailoring = nil
    for _, w in ipairs({ "lf tailor", "lf bag", "bag", "tailor" }) do
      for i = #db.phrases, 1, -1 do if db.phrases[i] == w then table.remove(db.phrases, i) end end
    end
    local function addWord(w)
      for _, x in ipairs(db.phrases) do if x == w then return end end
      table.insert(db.phrases, w)
    end
    for _, w in ipairs(db.autoWords or {}) do addWord(w) end   -- your old "big ones" become watch words
    addWord("sader")
    for name, r in pairs(db.recipes or {}) do
      if r.prof == "tailoring" then db.recipes[name] = nil end
    end
  end
  if db.followup == nil then db.followup = "At Org" end
  if not db.autoWordsV2 then                       -- add the new safe words to older saves
    db.autoWordsV2 = true
    for _, w in ipairs({ "revelation", "recovery", "speed" }) do
      local have = false
      for _, x in ipairs(db.autoWords) do if x == w then have = true end end
      if not have then table.insert(db.autoWords, w) end
    end
  end
end

----------------------------------------------------------------
-- Profession links (for {links} in the reply)
----------------------------------------------------------------
local function ProfLink(index)
  if not index then return nil end
  local offset = select(6, GetProfessionInfo(index))
  if not offset then return nil end
  return C_SpellBook.GetSpellBookItemTradeSkillLink(offset + 1, 0)
end

local profCache
local function MyProfLinks()
  -- returns { {name="enchanting", link=...}, ... } in profession-book order (cached: it's read on every message)
  if profCache and #profCache > 0 then return profCache end
  local out = {}
  local a, b = GetProfessions()
  for _, p in ipairs({ a, b }) do
    local name = GetProfessionInfo(p)
    local link = ProfLink(p)
    if name and link and name:lower() == "enchanting" then table.insert(out, { name = "enchanting", link = link }) end
  end
  profCache = out
  return out
end

----------------------------------------------------------------
-- Smart matching
----------------------------------------------------------------
-- words people type -> the word used in recipe names
local SYN = {
  agi = "agility", agil = "agility", str = "strength", stre = "strength", int = "intellect", intel = "intellect",
  stam = "stamina", sta = "stamina", spi = "spirit", spr = "spirit", def = "defense", hp = "health", mp = "mana",
  res = "resistance", resist = "resistance", stat = "stats", wep = "weapon", weap = "weapon", weps = "weapon",
  weapons = "weapon", ["2hander"] = "2h", twohand = "2h", twohanded = "2h", ["2hand"] = "2h",
  bracers = "bracer", wrist = "bracer", wrists = "bracer", bracelet = "bracer", glove = "gloves", hands = "gloves",
  boot = "boots", feet = "boots", cloaks = "cloak", cape = "cloak", capes = "cloak", back = "cloak",
  shields = "shield", bags = "bag", robes = "robe",
  neck = "necklace", necklaces = "necklace", amulet = "necklace", amulets = "necklace", ammy = "necklace",
  offhands = "offhand", damage = "dmg",
  sader = "crusader", ench = "enchant", enchants = "enchant", enchanter = "enchant", enchanting = "enchant", enchs = "enchant",
  enchantment = "enchant",
}
local TIER = { minor = 1, lesser = 2, greater = 4, superior = 5, major = 6, mighty = 6 }
local SLOTS = { boots = true, bracer = true, chest = true, cloak = true, gloves = true, shield = true, weapon = true, ["2h"] = true,
  necklace = true, offhand = true }
-- effect words that are too common to match on their own (need the slot too, e.g. "agi boots")
local GENERIC = {
  strength = true, agility = true, intellect = true, stamina = true, spirit = true, defense = true, health = true,
  mana = true, armor = true, stats = true, resistance = true, absorption = true, protection = true, healing = true,
  mining = true, herbalism = true, skinning = true, fishing = true, riding = true, skill = true, advanced = true,
  fire = true, frost = true, shadow = true, nature = true, arcane = true, all = true,
}
local FILLER = { of = true, the = true, a = true, ["and"] = true }
local INTENT = { lf = true, lfm = true, wtb = true, need = true, needs = true, needing = true, looking = true,
  anyone = true, any = true, someone = true, somebody = true, who = true, pls = true, plz = true, please = true,
  can = true, could = true, want = true, buying = true, iso = true }
local SELLER = { lfw = true, wts = true, selling = true, sell = true, free = true, tips = true, tip = true, ur = true, pst = true }
-- clear "I want to buy" words, required before any auto-invite
local BUY = { lf = true, wtb = true }
-- never auto-invite on these (questions about training, recipes for sale, etc.)
local NO_AUTO = { trainer = true, train = true, learn = true, learning = true, level = true, leveling = true,
  levelling = true, where = true, how = true, formula = true, pattern = true, recipe = true, recipes = true,
  plans = true, blueprint = true, schematic = true, guide = true, skill = true, guild = true,
  pot = true, pots = true, potion = true, potions = true, elixir = true, flask = true, run = true, runs = true,
  boost = true, carry = true }
-- non-slot words that point to one of your professions
local PROF_TOKEN = { enchant = "enchanting" }

-- "LF |cff..|Henchant:1|h[Enchant Boots - Minor Speed]|h|r!!" -> " lf enchant boots minor speed "
local function Norm(text)
  text = (text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", " %1 ")
  text = text:lower():gsub("off[%s%-]*hand", "offhand")      -- "off-hand" / "off hand" -> one slot word
  text = text:gsub("%f[%w](%a)%.(%a)%.?%f[%W]", "%1%2")       -- dotted short forms: "T.B." -> "tb", "U.C" -> "uc"
  -- "5agi" / "+9stam" -> "5 agi" / "+9 stam" (but "2h", "2hander" stay one word)
  text = text:gsub("(%d)(%a%a+)", function(d, w)
    if d == "2" and w:sub(1, 1) == "h" then return nil end
    return d .. " " .. w
  end)
  text = text:gsub("[^%w]", " ")
  local out, set = {}, {}
  for raw in text:gmatch("%S+") do
    local w = SYN[raw] or raw
    out[#out + 1] = w
    set[w] = true
  end
  return " " .. table.concat(out, " ") .. " ", set
end

local recipeIndex = {}   -- precomputed so each chat message is checked fast

-- "(+11 Healing, +4 Spell Dmg)" -> { { n = 11, words = { healing } }, { n = 4, words = { spell, dmg } } }
local function ParseStats(s)
  local vals = {}
  for n, txt in (s or ""):gmatch("%+?(%d+)%%?%s+([^,%)%+]+)") do
    local _, set = Norm(txt)
    local words = {}
    for w in pairs(set) do if not FILLER[w] then words[w] = true end end
    if next(words) then vals[#vals + 1] = { n = tonumber(n), words = words } end
  end
  return #vals > 0 and vals or nil
end

local function RebuildIndex()
  wipe(recipeIndex)
  local myProfs = {}
  local a, b = GetProfessions()
  for _, p in ipairs({ a, b }) do
    local n = p and GetProfessionInfo(p)
    if n then myProfs[n:lower()] = true end
  end
  for name, r in pairs(db.recipes) do
    if not myProfs[name] and r.prof ~= "tailoring" then                          -- skip shift-clicked profession links
      local e = { name = name, link = r.link, prof = r.prof, core = {}, slots = {}, tier = 0 }
      local slot, effect = name:match("^enchant (.-) %- (.+)$")
      if slot then
        local _, sset = Norm(slot)
        for w in pairs(sset) do if SLOTS[w] then e.slots[w] = true end end
        if e.slots["2h"] then e.slots.weapon = true end
        local phrase, eset = Norm(effect)
        e.phrase = phrase
        local distinctive = false
        for w in pairs(eset) do
          if TIER[w] then e.tier = TIER[w]; e.tiered = true
          elseif not SLOTS[w] and not FILLER[w] then
            e.core[#e.core + 1] = w
            if not GENERIC[w] and not w:match("^%d+$") then distinctive = true end
          end
        end
        e.distinctive = distinctive
        if not e.tiered then e.tier = 3 end           -- plain "Agility" sits between lesser and greater
        e.enchant = true
        -- what it really gives on this server (EnchantStats.lua), e.g. +9 Stam
        e.vals = ParseStats(NS.ENCHANT_STATS and NS.ENCHANT_STATS[name])
      else
        local _, nset = Norm(name)
        for w in pairs(nset) do
          if not FILLER[w] then e.core[#e.core + 1] = w end
        end
        -- a one-word item name only counts if it's long and not a common word
        e.ok = #e.core >= 2 or (#e.core == 1 and #e.core[1] >= 6 and not GENERIC[e.core[1]] and not SLOTS[e.core[1]])
      end
      if #e.core > 0 then table.insert(recipeIndex, e) end
    end
  end
end

-- What does this message ask for, out of the things you can do?
local function Analyze(text)
  local norm, set = Norm(text)
  local res = { norm = norm, set = set, recipes = {}, profs = {} }
  res.intent = text:find("?", 1, true) ~= nil
  for w in pairs(set) do
    if INTENT[w] then res.intent = true end
    if BUY[w] then res.buying = true end
    if SELLER[w] then res.seller = true end
    if NO_AUTO[w] then res.noAuto = true end
  end
  if norm:find(" your mats ", 1, true) or norm:find(" ur mats ", 1, true) then res.seller = true end
  -- "anyone need X?" / "who needs X" = someone offering, not buying
  for _, p in ipairs({ " anyone need", " any one need", " anybody need", " who need", " u need", " you need", " need any " }) do
    if norm:find(p, 1, true) then res.seller = true end
  end

  -- which tier did they ask for? (the word: minor, lesser, greater...)
  local wordTier
  for w, t in pairs(TIER) do if set[w] then wordTier = t end end
  -- numbers they asked for, by stat word: "9 stam" / "+9 stam" / "stam 9" / "9stam" -> nums.stamina = 9
  local nums = {}
  for n, w in norm:gmatch(" (%d+) (%a+)") do nums[w] = nums[w] or tonumber(n) end
  for w, n in norm:gmatch(" (%a+) (%d+) ") do nums[w] = nums[w] or tonumber(n) end
  for n, w in norm:gmatch(" (%d+)(%a+) ") do w = SYN[w] or w; nums[w] = nums[w] or tonumber(n) end
  -- "+4 chest" / "chest +4" with no stat word = all stats (Greater Stats), the usual shorthand
  if nums.chest then
    local named = false
    for _, w in ipairs({ "strength", "agility", "intellect", "stamina", "spirit", "health", "mana",
                         "absorption", "defense", "armor", "resistance", "stats" }) do
      if set[w] then named = true break end
    end
    if not named then
      set.stats = true
      nums.stats = nums.chest
    end
  end
  -- for enchants we don't have real values for: the old Classic guess ("+7 stam" = Greater)
  local numTier
  do
    local ONE = { [1] = 1, [3] = 2, [5] = 3, [7] = 4, [9] = 5 }        -- minor, lesser, plain, greater, superior
    local STATS = { [1] = 1, [2] = 2, [3] = 3, [4] = 4 }
    local SINGLE = { strength = true, agility = true, intellect = true, stamina = true, spirit = true }
    for w, n in pairs(nums) do
      if SINGLE[w] then numTier = numTier or ONE[n]
      elseif w == "stats" then numTier = numTier or STATS[n] end
    end
  end
  local askedTier = wordTier or numTier        -- (used below for "did they name a version")

  local msgSlot = false                       -- did they name a slot (boots, cloak...)?
  for w in pairs(SLOTS) do if set[w] then msgSlot = true end end

  local hits = {}
  for _, e in ipairs(recipeIndex) do
    local all = true
    for _, w in ipairs(e.core) do
      if not set[w] then all = false break end
    end
    if all then
      local score, sh, nk
      if e.enchant then
        local slotHit = false
        for w in pairs(e.slots) do if set[w] then slotHit = true end end
        local phraseHit = e.tiered and norm:find(e.phrase, 1, true)
        sh = slotHit
        -- did they give a number for one of this enchant's real stats? ("9 stam" vs Shield - Greater Stamina +9)
        local numAsked, numOk = false, false
        for _, v in ipairs(e.vals or {}) do
          for w in pairs(v.words) do
            local n = nums[w]
            if n then
              numAsked = true
              if n == v.n then numOk = true end
            end
          end
        end
        nk = numOk
        -- tier to hold this one to: their word; the Classic number guess only without real values
        local tierAsk = wordTier or (not e.vals and numTier) or nil
        -- strict versions: never offer a different version than the one they asked for
        local versionOk
        if numAsked then
          versionOk = numOk and (not wordTier or wordTier == e.tier)   -- the real value must match
        elseif tierAsk then
          versionOk = (tierAsk == e.tier)          -- said "lesser"/"greater"/...: exact match only
        else
          -- said nothing: plain version or better. Minor/Lesser stat enchants need the word,
          -- but unique ones like Minor Speed still match "speed boots"
          versionOk = e.tier >= 3 or e.distinctive
        end
        -- if they named a slot, it must be that slot (unless it's a weapon-only one like Crusader)
        local slotOk = slotHit or not msgSlot or e.distinctive
        if versionOk and slotOk and (slotHit or e.distinctive or phraseHit or numOk) then
          score = 10 + #e.core * 2 + (slotHit and 5 or 0)
          if numOk then
            score = score + 4
          elseif tierAsk then
            score = score + (tierAsk == e.tier and 4 or -6)
          else
            score = score + e.tier * 0.1           -- they didn't say: offer your best one
          end
          if e.slots["2h"] and set["2h"] then score = score + 1 end
        end
      elseif e.ok then
        score = 10 + #e.core * 2
      end
      if score then hits[#hits + 1] = { e = e, score = score, slotHit = sh, numOk = nk } end
    end
  end
  -- recipes they linked (exact, can't be a mistake)
  local linked = {}
  for raw in (text or ""):gmatch("|H.-|h%[(.-)%]|h") do
    local name = raw:lower():gsub("^[^:]+: ", "")
    linked[name] = true
  end
  for _, e in ipairs(recipeIndex) do
    if linked[e.name] then hits[#hits + 1] = { e = e, score = 100, slotHit = true, linked = true } end
  end

  -- your own short names (/fw alias fiery = fiery weapon)
  for word, target in pairs(db.aliases or {}) do
    local nw = Norm(word)
    if norm:find(nw, 1, true) then
      for _, e in ipairs(recipeIndex) do
        if e.name:find(target, 1, true) then hits[#hits + 1] = { e = e, score = 12 } break end
      end
    end
  end
  table.sort(hits, function(x, y) return x.score > y.score end)
  local anySlot = false
  for _, h in ipairs(hits) do if h.slotHit then anySlot = true end end

  -- sure enough to auto-invite? a recipe of yours they linked, or one of your auto words
  -- (a linked recipe alone is NOT enough - only your big ones / auto words count)
  for _, w in ipairs(db.autoWords or {}) do
    local key = SYN[w] or w
    if set[key] then
      for _, h in ipairs(hits) do
        if h.e.name:find(key, 1, true) then res.sure = true end
      end
    end
  end

  -- keep the best one, plus a second one only if it's for a different slot/item
  local used = {}
  for _, h in ipairs(hits) do
    if #res.recipes >= 2 then break end
    local key = h.e.enchant and (next(h.e.slots) or "") .. table.concat(h.e.core, " ") or h.e.name
    -- they didn't say which version of a unique enchant (e.g. "speed"): link every version you know
    if h.e.enchant and h.e.distinctive and not askedTier then key = h.e.name end
    local weak = h.e.enchant and not h.slotHit and not h.e.distinctive and anySlot   -- e.g. agi boots when they said cloak
    if not weak and not used[h.e.name] and not used[key] and h.score >= (hits[1].score - 8) then
      used[h.e.name], used[key] = true, true
      res.recipes[#res.recipes + 1] = h.e
      -- clearly an enchant of yours: they named its slot ("agi cloak", "5agi to cloak") or linked it.
      -- (a value alone like "LF 5agi" fits several slots: not clear enough without a watch word)
      if h.e.enchant and (h.slotHit or h.linked) then res.clear = true end
    end
  end

  -- professions they mentioned (only yours)
  local mine = {}
  for _, pr in ipairs(MyProfLinks()) do mine[pr.name] = pr end
  local seen = {}
  for w in pairs(set) do
    local pname = PROF_TOKEN[w]
    if pname and mine[pname] and not seen[pname] then
      seen[pname] = true
      res.profs[#res.profs + 1] = mine[pname]
    end
    if SLOTS[w] then res.specific = true end          -- they named a slot (e.g. "boots")
    if GENERIC[w] and w ~= "all" then res.specific = true end   -- a stat: "stam", "agi", "stats"...
  end
  if askedTier then res.specific = true end           -- "greater", "+7"...
  if (text or ""):find("|H", 1, true) then res.specific = true end
  -- services you offer (e.g. "loom"): whole words
  res.services = {}
  for _, w in ipairs(db.services or {}) do
    if w ~= "" and norm:find(Norm(w), 1, true) then res.services[#res.services + 1] = w end
  end   -- linked something
  res.enchantWord = set.enchant
  return res
end

-- true when the open window is someone else's profession (linked, guild or NPC crafting)
local function ViewingOthers()
  if C_TradeSkillUI then
    if C_TradeSkillUI.IsTradeSkillLinked and C_TradeSkillUI.IsTradeSkillLinked() then return true end
    if C_TradeSkillUI.IsTradeSkillGuild and C_TradeSkillUI.IsTradeSkillGuild() then return true end
    if C_TradeSkillUI.IsNPCCrafting and C_TradeSkillUI.IsNPCCrafting() then return true end
  end
  if IsTradeSkillLinked and IsTradeSkillLinked() then return true end
  return false
end

local lastSaved
local function CacheRecipes()
  if not db then return end
  if ViewingOthers() then return end            -- never save other people's recipes
  local found, prof = {}, nil
  local function add(name, link)
    if name and link and name ~= "" then found[name:lower()] = link end
  end

  if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs then
    local info = C_TradeSkillUI.GetBaseProfessionInfo and C_TradeSkillUI.GetBaseProfessionInfo()
    prof = info and info.professionName
    if not prof and C_TradeSkillUI.GetTradeSkillLine then prof = select(2, C_TradeSkillUI.GetTradeSkillLine()) end
    for _, id in ipairs(C_TradeSkillUI.GetAllRecipeIDs() or {}) do
      local r = C_TradeSkillUI.GetRecipeInfo(id)
      if r and r.learned ~= false and r.name then add(r.name, C_TradeSkillUI.GetRecipeLink(id)) end
    end
  end
  if not next(found) and GetNumTradeSkills and GetTradeSkillRecipeLink then          -- older API
    prof = GetTradeSkillLine and GetTradeSkillLine()
    for i = 1, GetNumTradeSkills() do
      local name, kind = GetTradeSkillInfo(i)
      if kind ~= "header" then add(name, GetTradeSkillRecipeLink(i)) end
    end
  end
  if not next(found) and GetNumCrafts then                                          -- old Enchanting window
    prof = GetCraftDisplaySkillLine and GetCraftDisplaySkillLine()
    local getLink = GetCraftRecipeLink or GetCraftItemLink
    for i = 1, GetNumCrafts() do
      local name, _, kind = GetCraftInfo(i)
      if kind ~= "header" and getLink then add(name, getLink(i)) end
    end
  end
  if not next(found) or not prof then return end

  -- only save if this is one of YOUR professions
  local mine = false
  local a, b = GetProfessions()
  for _, p in ipairs({ a, b }) do
    local name = p and GetProfessionInfo(p)
    local pl = prof:lower()
    if name and name:lower() == pl and (pl == "enchanting" or pl == "tailoring") then mine = true end
  end
  if not mine then return end

  -- replace this profession's list: drops old/foreign entries, keeps the other profession
  local key = prof:lower()
  for name, r in pairs(db.recipes) do
    if r.prof == key then db.recipes[name] = nil end
  end
  local n = 0
  for name, link in pairs(found) do
    db.recipes[name] = { link = link, prof = key }
    n = n + 1
  end
  RebuildIndex()
  local tag = key .. n
  if tag ~= lastSaved then
    lastSaved = tag
    Say(string.format("saved %d %s recipes for auto-linking.", n, prof))
  end
end

-- Pick what to link for a message ------------------------------
local function Esc(t) return (t:gsub("|", "||")) end

-- find a saved recipe link by (part of) its name
local function FindRecipe(name)
  local key = (name or ""):lower()
  if key == "" then return nil end
  if db.recipes[key] then return db.recipes[key].link end
  for k, r in pairs(db.recipes) do
    if k:find(key, 1, true) then return r.link end
  end
end

-- turn {Recipe Name} tokens into links; returns text, firstMissingName
local function ResolveTokens(text, linksValue)
  local missing
  local out = text:gsub("{(.-)}", function(token)
    if token:lower() == "links" then
      if linksValue then return linksValue end
      return nil
    end
    local link = FindRecipe(token)
    if link then return link end
    missing = missing or token
    return nil
  end)
  return out, missing
end

-- what to link for one profession: its showcase recipes if set, else the profession link
local function ProfessionPart(pr)
  local sc = db.showcase and db.showcase[pr.name]
  if sc and sc ~= "" then
    local out, missing = ResolveTokens(Esc(sc))
    if not missing then return out end
  end
  return pr.link
end

local function PickLinks(text, plain, a)
  a = a or Analyze(text)
  local picked = {}
  for _, e in ipairs(a.recipes) do picked[#picked + 1] = e.link end
  local svc = {}
  for _, w in ipairs(a.services or {}) do
    local best
    for name, r in pairs(db.recipes) do
      if r.prof == "tailoring" and name:find(w, 1, true) and (not best or #name < #best.name) then
        best = { name = name, link = r.link }
      end
    end
    svc[#svc + 1] = best and best.link or (w:gsub("^%l", string.upper))
  end
  if #svc > 0 then
    if #picked > 0 then return table.concat(picked, " ") .. " and " .. table.concat(svc, ", ") end
    return table.concat(svc, ", ")
  end
  if #picked > 0 then return table.concat(picked, " ") end
  for _, pr in ipairs(a.profs) do picked[#picked + 1] = plain and pr.link or ProfessionPart(pr) end
  if #picked > 0 then return table.concat(picked, " || ") end
  local profs = MyProfLinks()
  for i = #profs, 1, -1 do picked[#picked + 1] = plain and profs[i].link or ProfessionPart(profs[i]) end
  if #picked > 0 then return table.concat(picked, " || ") end
  return "Enchanting"
end

-- Tip for what they asked: per-recipe tip (longest matching word wins), else your default tip
local function TipText(a)
  local parts, seen = {}, {}
  for _, e in ipairs(a.recipes) do
    local best, price
    for word, p in pairs(db.tips or {}) do
      if e.name:find(word, 1, true) and (not best or #word > #best) then best, price = word, p end
    end
    if best and not seen[best] then
      seen[best] = true
      parts[#parts + 1] = { word = best, price = price }
    end
  end
  for _, w in ipairs(a.services or {}) do
    local price = db.tips and db.tips[w]
    if price and not seen[w] then seen[w] = true; parts[#parts + 1] = { word = w, price = price } end
  end
  if #parts == 1 then return parts[1].price end
  if #parts > 1 then
    local t = {}
    for _, x in ipairs(parts) do
      t[#t + 1] = x.price .. " " .. x.word:gsub("^%l", string.upper)
    end
    return table.concat(t, ", ")
  end
  local d = strtrim(db.tipDefault or "")
  return d ~= "" and d or nil
end

local function BuildReply(text, a)
  a = a or Analyze(text)
  local tip = TipText(a)
  -- asked only for a service that has its own reply (e.g. Loom): use that one
  local own
  if #a.recipes == 0 then
    for _, w in ipairs(a.services or {}) do
      local r = db.serviceReplies and db.serviceReplies[w]
      if r and strtrim(r) ~= "" then own = r break end
    end
  end
  -- a service-only request never gets "Tip:" added on its own: only where you wrote {tip}
  local serviceOnly = #a.recipes == 0 and #(a.services or {}) > 0
  local function make(plain)
    local tpl = (own or db.reply):gsub("{tips}", "{tip}")
    if tpl:find("{tip}", 1, true) then
      tpl = tpl:gsub("{tip}", function() return tip or "" end)
    elseif tip and not serviceOnly then
      -- no {tip} in your reply: add it at the end. "10g" -> " - Tip: 10g", a sentence -> " - Tips appreciated"
      if tip:find("%d") then tpl = tpl .. " - Tip: " .. tip else tpl = tpl .. " - " .. tip end
    end
    return (ResolveTokens(Esc(tpl), PickLinks(text, plain, a)))
  end
  local msg = make(false)
  if #msg > 255 then msg = make(true) end            -- too long: fall back to plain profession links
  return msg
end

-- Actions -------------------------------------------------------
local function DoWhisper(e, a)
  if Recent(e.sender, "w") then e.replied = true return end   -- already whispered them
  local msg = BuildReply(e.text, a)
  if #msg > 255 then Say("reply is too long to send - shorten it in /fw menu.") return end
  SendChatMessage(msg, "WHISPER", nil, e.sender)
  local follow = strtrim(db.followup or "")
  if follow ~= "" then                     -- second whisper 2 seconds later
    local who = e.sender
    C_Timer.After(2, function() SendChatMessage(Esc(follow), "WHISPER", nil, who) end)
  end
  e.replied = true
  Mark(e.sender, "w")
end

-- returns true, or false + the reason
local function CanInvite(name)
  local short = Ambiguate(name, "short")
  if UnitInParty and (UnitInParty(short) or (UnitInRaid and UnitInRaid(short))) then return false, "already in your group" end
  if IsInGroup and IsInGroup() then
    if UnitIsGroupLeader and not UnitIsGroupLeader("player") and not (UnitIsGroupAssistant and UnitIsGroupAssistant("player")) then
      return false, "you're in a group and not the leader"
    end
    if not (IsInRaid and IsInRaid()) and GetNumGroupMembers and GetNumGroupMembers() >= 5 then return false, "your group is full" end
  end
  return true
end

local function DoInvite(e)
  if Recent(e.sender, "i") then e.invited = true return end   -- already invited them
  if C_PartyInfo and C_PartyInfo.InviteUnit then
    C_PartyInfo.InviteUnit(e.sender)
  elseif InviteUnit then
    InviteUnit(e.sender)
  end
  e.invited = true
  Mark(e.sender, "i")
end

----------------------------------------------------------------
-- Window
----------------------------------------------------------------
local f = CreateFrame("Frame", "ForeverWatchFrame", UIParent, "BasicFrameTemplateWithInset")
f:SetSize(470, 30 + MAX_ROWS * 36 + 40)
f:SetPoint("CENTER", 300, 0)
f:SetClampedToScreen(true)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); self:SetUserPlaced(true) end)
f:Hide()
if f.TitleText then f.TitleText:SetText("Forever Watch - Enchanting") end

local rows = {}
local Refresh

for i = 1, MAX_ROWS do
  local r = CreateFrame("Frame", nil, f)
  r:SetSize(446, 34)
  r:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -30 - (i - 1) * 36)

  r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.text:SetPoint("LEFT")
  r.text:SetWidth(272)
  r.text:SetJustifyH("LEFT")
  r.text:SetWordWrap(true)
  if r.text.SetMaxLines then r.text:SetMaxLines(2) end

  r.x = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
  r.x:SetSize(24, 22)
  r.x:SetPoint("RIGHT")
  r.x:SetText("x")

  r.inv = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
  r.inv:SetSize(60, 22)
  r.inv:SetPoint("RIGHT", r.x, "LEFT", -4, 0)

  r.w = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
  r.w:SetSize(72, 22)
  r.w:SetPoint("RIGHT", r.inv, "LEFT", -4, 0)

  r.inv:SetScript("OnEnter", function(self)
    if not r.entry or not r.entry.why then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine("Not auto-invited:", 1, 0.82, 0)
    GameTooltip:AddLine(r.entry.why, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  r.inv:SetScript("OnLeave", function() GameTooltip:Hide() end)
  r.inv:SetScript("OnClick", function()
    if not r.entry then return end
    DoInvite(r.entry)
    Refresh()
  end)

  if r.w.SetMotionScriptsWhileDisabled then r.w:SetMotionScriptsWhileDisabled(true) end
  r.w:SetScript("OnClick", function()
    if not r.entry then return end
    DoWhisper(r.entry)
    Refresh()
  end)
  r.w:SetScript("OnEnter", function(self)
    if not r.entry then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine("Will whisper:")
    GameTooltip:AddLine(BuildReply(r.entry.text):gsub("||", "|"), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  r.w:SetScript("OnLeave", function() GameTooltip:Hide() end)
  r.x:SetScript("OnClick", function()
    for idx, e in ipairs(entries) do
      if e == r.entry then table.remove(entries, idx) break end
    end
    Refresh()
  end)
  rows[i] = r
end

local clear = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
clear:SetSize(90, 22)
clear:SetPoint("BOTTOMRIGHT", -12, 10)
clear:SetText("Clear all")
clear:SetScript("OnClick", function() wipe(entries); Refresh() end)

Refresh = function()
  for i, r in ipairs(rows) do
    local e = entries[i]
    r.entry = e
    if e then
      r.text:SetText(string.format("%s|cff88ccff%s|r |cff999999(%s)|r |cffffd100%s|r: %s",
        e.auto and "|cff33ff33AUTO|r " or "", date("%H:%M", e.time), e.word or "?", Ambiguate(e.sender, "short"), e.text))
      e.replied = Recent(e.sender, "w")
      e.invited = Recent(e.sender, "i")
      r.w:SetText(e.replied and "Sent" or "Whisper")
      r.inv:SetText(e.invited and "Invited" or "Invite")
      r.w:SetEnabled(not e.replied)        -- grey once done (auto or by click)
      r.inv:SetEnabled(not e.invited)
      r:Show()
    else
      r:Hide()
    end
  end
end

----------------------------------------------------------------
-- Matching
----------------------------------------------------------------
local function FindAny(lower, list)
  for _, p in ipairs(list) do
    if p ~= "" and lower:find(p, 1, true) then return p end
  end
end

local function Alert(sender, text)
  if FlashClientIcon then FlashClientIcon() end   -- blink WoW on the taskbar
  if db.sound and SOUNDKIT and SOUNDKIT.RAID_WARNING then
    PlaySound(SOUNDKIT.RAID_WARNING, "Master")
  end
  if RaidNotice_AddMessage and RaidWarningFrame and ChatTypeInfo then
    RaidNotice_AddMessage(RaidWarningFrame, Ambiguate(sender, "short") .. ": " .. text, ChatTypeInfo["RAID_WARNING"])
  end
  Say(string.format("match from |Hplayer:%s|h[%s]|h", sender, Ambiguate(sender, "short")))
end

local AUTO_COOLDOWN = 600          -- don't auto-whisper/invite the same person again for 10 min
local ALERT_COOLDOWN = 600         -- only alert (sound/flash/popup) once per person every 10 min
local autoDone = {}
local alerted = {}

-- Decide what to do with a message. Returns nil if it's not for you.
-- Rule: message STARTS with LF / LFC / WTB  +  has one of your watch words  (+ no ignore word)
local START = { lf = true, lfc = true, wtb = true }
----------------------------------------------------------------
-- Loom cooldown: Loom requests only get a DM / invite when you can actually drop one.
--   a Loom in your bags -> that item's cooldown (can you drop it now?)
--   no Loom in your bags -> the Tailoring recipe's cooldown (can you make one?)
----------------------------------------------------------------
local LOOM_ITEM, LOOM_SPELL = 279959, 1263080
local LOOM_SERVICES = { loom = true, ["300 tailor"] = true, ["tailor 300"] = true }

local function CooldownLeft(start, duration)
  start, duration = tonumber(start), tonumber(duration)
  if not start or not duration or start <= 0 or duration <= 1.5 then return 0 end   -- 1.5s = global cooldown
  return math.max(0, start + duration - GetTime())
end

-- seconds until you can drop a Loom (0 = ready), and which cooldown it was
local function LoomCooldown()
  local have = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(LOOM_ITEM) or (GetItemCount and GetItemCount(LOOM_ITEM)) or 0
  if (tonumber(have) or 0) > 0 then
    local fn = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown or (C_Item and C_Item.GetItemCooldown)
    if not fn then return 0, "item" end
    local ok, s, d = pcall(fn, LOOM_ITEM)
    return ok and CooldownLeft(s, d) or 0, "item"
  end
  if C_Spell and C_Spell.GetSpellCooldown then
    local ok, info = pcall(C_Spell.GetSpellCooldown, LOOM_SPELL)
    if ok and type(info) == "table" then return CooldownLeft(info.startTime, info.duration), "recipe" end
  elseif GetSpellCooldown then
    local ok, s, d = pcall(GetSpellCooldown, LOOM_SPELL)
    if ok then return CooldownLeft(s, d), "recipe" end
  end
  return 0, "recipe"
end

local function Decide(text, isWhisper)
  local lower = text:lower()
  local a = Analyze(text)
  -- ignore words match WHOLE words only ("tb" blocks "in TB" but not "WTB")
  for _, ig in ipairs(db.ignore) do
    local w = Norm(ig)
    if w ~= "  " and a.norm:find(w, 1, true) then return nil, a end
  end
  local first = a.norm:match("^ (%S+)")
  if not START[first] then return nil, a end
  -- Loom on cooldown: drop the Loom services from this message. Asked for nothing else -> skip it.
  local loomBlocked = false
  if #a.services > 0 and LoomCooldown() > 0 then
    local kept = {}
    for _, w in ipairs(a.services) do
      if LOOM_SERVICES[w] then loomBlocked = true else kept[#kept + 1] = w end
    end
    a.services = kept
  end
  if loomBlocked and #a.recipes == 0 and #a.services == 0 then return nil, a end
  local known = #a.recipes > 0 or #a.services > 0       -- a recipe you know, or a service you offer
  local word = FindAny(lower, db.phrases) or FindAny(a.norm, db.phrases) or a.services[1]
  -- a DM "LF <something you know>" counts even without a watch word
  if not word and isWhisper and known then word = "dm" end
  -- public "LF 5agi to cloak": no watch word, but clearly an enchant you know (slot, exact value or link)
  if not word and a.clear then word = "recipe" end
  if not word then return nil, a end
  -- specific enchant you DON'T have: alert only (no whisper, no invite)
  local generic = not known and not a.specific        -- just "LF enchanter"
  -- known recipe: whisper + invite (DMs: invite only, they already wrote to you)
  -- plain "LF enchanter": whisper only (if enabled), never from DMs
  return { phrase = word, recipe = known, auto = not a.noAuto and known,
           whisperOnly = not isWhisper and not a.noAuto and generic and db.autoGeneric }, a
end

local function Check(text, sender, isTest, isWhisper)
  if not db or not text or not sender or sender == "" then return end
  local short = Ambiguate(sender, "short")
  if not isTest and (short == ME or short == UnitName("player")) then return end

  local d, a = Decide(text, isWhisper)
  if not d then return end
  Remember(sender, text, "request")                -- what they asked for (shown on the trade bar)

  local now = time()
  local key = short:lower()
  local e
  for idx, x in ipairs(entries) do
    if x.sender == sender and now - x.time < DEDUPE_SECONDS then
      e = table.remove(entries, idx)
      e.text, e.time = text, now
      break
    end
  end
  e = e or { sender = sender, text = text, time = now }
  e.word = d.phrase
  e.replied, e.invited = Recent(sender, "w"), Recent(sender, "i")

  -- FAST PATH: invite goes out first, before the whisper, sound, popup or window
  if (d.auto or d.whisperOnly) and (db.autoInvite or db.autoWhisper) and not isTest
     and (not autoDone[key] or now - autoDone[key] > AUTO_COOLDOWN) then
    autoDone[key] = now
    e.auto = true
    if d.auto and db.autoInvite and not e.invited then
      local ok, why = CanInvite(sender)
      if ok then DoInvite(e) else e.why = why end
    elseif d.whisperOnly then
      e.why = "they didn't ask for a recipe you have saved"
    elseif d.auto and not db.autoInvite then
      e.why = "Auto-invite is off"
    end
    if e.why then Say("no auto-invite for " .. short .. ": " .. e.why) end
    if db.autoWhisper and not isWhisper and not e.replied then
      DoWhisper(e, a)
      e.silent = true                     -- already whispered them: no sound/popup needed
    end
  end

  table.insert(entries, 1, e)
  while #entries > MAX_ROWS do table.remove(entries) end

  Refresh()
  if e.silent then
    alerted[key] = now                    -- handled automatically, just listed in the window
  elseif not alerted[key] or now - alerted[key] > ALERT_COOLDOWN then
    alerted[key] = now
    f:Show()
    Alert(sender, text)
  end
  -- forget people from more than 10 min ago so the list never grows
  if math.random(50) == 1 then
    for k, t in pairs(alerted) do if now - t > ALERT_COOLDOWN then alerted[k] = nil end end
    for k, t in pairs(autoDone) do if now - t > AUTO_COOLDOWN then autoDone[k] = nil end end
    for k, c in pairs(contacted) do
      if now - math.max(c.w or 0, c.i or 0) > CONTACT_MEMORY then contacted[k] = nil end
    end
  end
end

----------------------------------------------------------------
-- Events
----------------------------------------------------------------
----------------------------------------------------------------
-- Customers: someone who whispered you, or FW matched / whispered / invited, in the last hour.
-- Shared with Forever Ledger (its "Tyvm" only goes to customers) through ForeverWatch_IsCustomer.
----------------------------------------------------------------
local CUSTOMER_WINDOW = 3600
local whisperedMe = {}       -- "name" -> time they last whispered you

-- "chungo" and "chungo lastname" are the same person (the party/trade frames may give only the first part)
local function SameName(a, b)
  if type(a) ~= "string" or type(b) ~= "string" then return false end
  a, b = Ambiguate(a, "short"):lower(), Ambiguate(b, "short"):lower()
  if a == b then return true end
  if #a > #b then a, b = b, a end
  return not a:find(" ", 1, true) and b:sub(1, #a + 1) == a .. " "
end

local function IsCustomer(name)
  if type(name) ~= "string" or name == "" then return false end
  local now = time()
  local function fresh(t) return t and now - t < CUSTOMER_WINDOW end
  for k, t in pairs(whisperedMe) do if fresh(t) and SameName(k, name) then return true end end
  for k, c in pairs(contacted) do if (fresh(c.i) or fresh(c.w)) and SameName(k, name) then return true end end
  for _, e in ipairs(entries) do if fresh(e.time) and SameName(e.sender, name) then return true end end
  return false
end
ForeverWatch_IsCustomer = IsCustomer

----------------------------------------------------------------
-- Greet customers in your group: when one joins your party, or when you join theirs.
-- Not in raids or dungeons, not after a /reload while already grouped, once per person per 30 min.
----------------------------------------------------------------
local inGroup, greeted = {}, {}
local quietUntil = 0          -- set at login: the group you're already in isn't "new"
local function Greet()
  if not db then return end
  local now, current = time(), {}
  for i = 1, 4 do
    local n = UnitName and UnitName("party" .. i)
    if n and n ~= "" and n ~= UNKNOWNOBJECT then current[n:lower()] = n end
  end
  local fresh = {}
  for key, name in pairs(current) do
    if not inGroup[key] then fresh[#fresh + 1] = { key = key, name = name } end
  end
  inGroup = current
  local msg = strtrim(db.joinMsg or "")
  if #fresh == 0 or msg == "" or now < quietUntil then return end
  if (IsInRaid and IsInRaid()) or (IsInInstance and IsInInstance()) then return end
  -- one message for everyone new this time (you joining a group of 2 = one greeting, both names)
  local names = {}
  for _, f in ipairs(fresh) do
    if IsCustomer(f.name) and (not greeted[f.key] or now - greeted[f.key] > 1800) then
      greeted[f.key] = now
      names[#names + 1] = f.name
    end
  end
  if #names == 0 then return end
  local text = msg:gsub("|", "||"):gsub("{name}", (table.concat(names, " & "):gsub("%%", "%%%%")))
  -- a moment's wait: right after joining, party chat isn't ready yet
  C_Timer.After(1, function()
    if IsInGroup and IsInGroup() then SendChatMessage(text, "PARTY") end
  end)
end

----------------------------------------------------------------
-- Trade bar: one button per party member. Green = close enough to trade (click to open the trade),
-- grey = too far. Shows while you're in a party (not raids). /fw tradebar turns it on/off.
----------------------------------------------------------------
local TRADE_DIST = 2                -- CheckInteractDistance index 2 = trade range (~11 yards)

-- true = in trade range, false = too far, nil = the game won't say (then the button just tries)
local function InTradeRange(unit)
  if not CheckInteractDistance then return nil end
  local ok, r = pcall(CheckInteractDistance, unit, TRADE_DIST)
  if not ok or r == nil then return nil end
  return r and true or false
end

local MSG_W = 280                  -- width of the "what they said" column
local bar = CreateFrame("Frame", "ForeverWatchTradeBar", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
bar:SetSize(150 + MSG_W, 24)
bar:SetPoint("CENTER", -300, -150)
bar:SetClampedToScreen(true)
bar:SetMovable(true)
bar:EnableMouse(true)
bar:RegisterForDrag("LeftButton")
bar:Hide()
if bar.SetBackdrop then
  bar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  bar:SetBackdropColor(0.05, 0.045, 0.035, 0.9)
  bar:SetBackdropBorderColor(0.75, 0.6, 0.25, 1)
end
bar:SetScript("OnDragStart", bar.StartMoving)
bar:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local p, _, rp, x, y = self:GetPoint()
  if db then db.tradeBarPos = { p, rp, x, y } end
end)
local barTitle = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
barTitle:SetPoint("TOPLEFT", 10, -6)
barTitle:SetText("Trade")
local barHint = bar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
barHint:SetPoint("TOPLEFT", 156, -6)
barHint:SetText("What they asked for")

-- what to show for a person: up to 3 of their lines since their first request, the most useful ones:
-- requests > whispers / the rest of a split public message > party chatter (newer wins a tie),
-- shown in the order they said them: "LF Enchanter · Enchant Necklace - Agility · LF crusader too".
-- No request seen: their last 2 lines.  Returns { text, t = time of the first line shown }, data
local SEP = "  |cff999999·|r  "
local RANK = { public = 3, whisper = 3, party = 1 }
local function TalkFor(name)
  local now = time()
  for k, p in pairs(talk) do
    local newest = p.list[#p.list]
    if newest and now - newest.t < TALK_MEMORY and SameName(k, name) then   -- quiet for an hour: forgotten
      local from
      for idx, x in ipairs(p.list) do if x.req then from = idx break end end
      local pool = {}
      for idx = from or math.max(1, #p.list - 1), #p.list do
        local x = p.list[idx]
        pool[#pool + 1] = { x = x, idx = idx, rank = x.req and 4 or RANK[x.kind] or 0 }
      end
      table.sort(pool, function(a, b)
        if a.rank ~= b.rank then return a.rank > b.rank end
        return a.idx > b.idx
      end)
      while #pool > 3 do table.remove(pool) end
      table.sort(pool, function(a, b) return a.idx < b.idx end)     -- back to the order they said them
      local texts = {}
      for _, y in ipairs(pool) do texts[#texts + 1] = y.x.text end
      return { text = table.concat(texts, SEP), t = pool[1].x.t }, p
    end
  end
end

-- "enchant shield - greater stamina" -> "Shield - Greater Stamina" (from its link when we have one)
local function PrettyRecipe(e)
  local n = e.link and (e.link:match("%[[^%]]-: Enchant (.-)%]") or e.link:match("%[Enchant (.-)%]")
                        or e.link:match("%[[^%]]-: (.-)%]") or e.link:match("%[(.-)%]"))
  if n then return n end
  n = e.name:gsub("^enchant ", "")
  return (n:gsub("(%a)([%w']*)", function(a, b) return a:upper() .. b end))
end

-- the enchants (and services) a person asked for, from everything they said since their first request:
-- each line on its own, then (nothing found) all of it together, for a request split over messages.
-- Returns a list of names, in the order they asked.
local function WantsFor(name)
  local _, p = TalkFor(name)
  if not p then return nil end
  local from
  for idx, x in ipairs(p.list) do if x.req then from = idx break end end
  local out, seen = {}, {}
  local function add(a)
    for _, e in ipairs(a.recipes or {}) do
      local n = PrettyRecipe(e)
      if not seen[n] then seen[n] = true; out[#out + 1] = n end
    end
    for _, s in ipairs(a.services or {}) do
      local n = s:gsub("^%l", string.upper)
      if not seen[n] then seen[n] = true; out[#out + 1] = n end
    end
  end
  local texts = {}
  for idx = from or 1, #p.list do
    local x = p.list[idx]
    if x.wants == nil then x.wants = Analyze(x.text) end      -- once per line
    add(x.wants)
    texts[#texts + 1] = x.text
  end
  if #out == 0 and #texts > 1 then add(Analyze(table.concat(texts, " "))) end
  return out, p
end

local function Ago(t)
  local s = time() - t
  if s < 60 then return "now" end
  if s < 3600 then return math.floor(s / 60) .. "m" end
  return math.floor(s / 3600) .. "h"
end

local tradeButtons, tradeMsgs = {}, {}
for i = 1, 4 do
  local b = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
  b:SetSize(138, 22)
  b:SetPoint("TOPLEFT", 8, -20 - (i - 1) * 24)
  -- their message, next to the button (hover for the full text and their last few lines)
  local m = CreateFrame("Button", nil, bar)
  m:SetSize(MSG_W - 12, 22)
  m:SetPoint("LEFT", b, "RIGHT", 6, 0)
  m.text = m:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  m.text:SetAllPoints()
  m.text:SetJustifyH("LEFT")
  m.text:SetJustifyV("MIDDLE")
  m.text:SetWordWrap(true)                     -- up to 2 lines, so a second message still fits
  if m.text.SetMaxLines then m.text:SetMaxLines(2) end
  m:SetScript("OnEnter", function(self)
    if not self.name then return end
    local _, p = TalkFor(self.name)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(self.name, 1, 0.82, 0)
    if not p then
      GameTooltip:AddLine("Nothing seen from them in the last hour.", 0.6, 0.6, 0.6, true)
    else
      local wants = WantsFor(self.name)
      if wants and #wants > 0 then
        GameTooltip:AddLine("Wants: " .. table.concat(wants, ", "), 0.35, 0.9, 0.45, true)
      else
        GameTooltip:AddLine("Couldn't tell which enchant - read their messages:", 0.6, 0.6, 0.6, true)
      end
      GameTooltip:AddLine(" ")
      -- everything they said, oldest first; their requests in gold
      local LABEL = { request = "asked", whisper = "whisper", party = "party", public = "chat" }
      for _, x in ipairs(p.list) do
        local label = x.req and "asked" or LABEL[x.kind] or x.kind
        GameTooltip:AddLine("|cff999999" .. Ago(x.t) .. " " .. label .. ":|r " .. x.text,
          x.req and 1 or 1, x.req and 0.82 or 1, x.req and 0 or 1, true)
      end
    end
    GameTooltip:Show()
  end)
  m:SetScript("OnLeave", function() GameTooltip:Hide() end)
  m:Hide()
  tradeMsgs[i] = m
  if b.SetMotionScriptsWhileDisabled then b:SetMotionScriptsWhileDisabled(true) end
  b:SetScript("OnClick", function(self)
    if not self.unit or not UnitExists(self.unit) then return end
    if InTradeRange(self.unit) == false then Say(self.name .. " is too far away to trade.") return end
    InitiateTrade(self.unit)
  end)
  b:SetScript("OnEnter", function(self)
    if not self.name then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local r = InTradeRange(self.unit)
    GameTooltip:AddLine(r == false and (self.name .. " is too far - walk closer (about 11 yards)")
      or ("Click: open a trade with " .. self.name), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  b:Hide()
  tradeButtons[i] = b
end

local function UpdateTradeBar()
  if not db or db.tradeBar == false or (IsInRaid and IsInRaid()) or not (IsInGroup and IsInGroup()) then
    bar:Hide()
    return
  end
  local n = 0
  for i = 1, 4 do
    local unit = "party" .. i
    local name = UnitExists(unit) and UnitName(unit)
    if name and name ~= "" and name ~= UNKNOWNOBJECT then
      n = n + 1
      local b = tradeButtons[n]
      b.unit, b.name = unit, Ambiguate(name, "short")
      local r = InTradeRange(unit)
      if r == false then
        b:SetText("|cff999999" .. b.name .. ": too far|r")
        b:SetEnabled(false)
      else
        b:SetText((r and "|cff33ff33" or "") .. "Trade " .. b.name .. (r and "|r" or ""))
        b:SetEnabled(true)
      end
      b:Show()
      local m = tradeMsgs[n]
      m.name = b.name
      -- the enchant(s) they want; nothing recognized -> their message, dimmed
      local wants = WantsFor(b.name)
      local pick = TalkFor(b.name)
      if wants and #wants > 0 then
        m.text:SetText("|cffffd100" .. table.concat(wants, "|r |cff999999+|r |cffffd100") .. "|r")
      elseif pick then
        m.text:SetText("|cff999999? \"" .. pick.text:gsub("|r", "|r|cff999999") .. "\"|r")
      else
        m.text:SetText("|cff777777nothing seen from them|r")
      end
      m:Show()
    end
  end
  for i = n + 1, 4 do tradeButtons[i].unit = nil; tradeButtons[i]:Hide(); tradeMsgs[i].name = nil; tradeMsgs[i]:Hide() end
  if n == 0 then bar:Hide() return end
  bar:SetHeight(24 + n * 24)
  if not bar:IsShown() then
    local p = db.tradeBarPos
    if p then bar:ClearAllPoints(); bar:SetPoint(p[1], UIParent, p[2], p[3], p[4]) end
    bar:Show()
  end
end

-- live range: re-check a few times a second while you're grouped
local barTicker = CreateFrame("Frame")
local barAcc = 0
barTicker:SetScript("OnUpdate", function(_, dt)
  barAcc = barAcc + dt
  if barAcc < 0.3 then return end
  barAcc = 0
  if IsInGroup and IsInGroup() then UpdateTradeBar() elseif bar:IsShown() then bar:Hide() end
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
pcall(ev.RegisterEvent, ev, "GROUP_ROSTER_UPDATE")
pcall(ev.RegisterEvent, ev, "SKILL_LINES_CHANGED")
for _, e in ipairs({ "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER" }) do
  ev:RegisterEvent(e)
end
for _, e in ipairs({ "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER" }) do pcall(ev.RegisterEvent, ev, e) end   -- trade bar only
local TRADE_EVENTS = { "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_UPDATE", "CRAFT_SHOW", "CRAFT_UPDATE" }
local tradeLookup = {}
for _, e in ipairs(TRADE_EVENTS) do
  if pcall(ev.RegisterEvent, ev, e) then tradeLookup[e] = true end
end
local cachePending = false
ev:SetScript("OnEvent", function(self, event, arg1, arg2)
  if event == "ADDON_LOADED" then
    if arg1 == ADDON then CopyDefaults(); RebuildIndex() end
    return
  end
  if event == "GROUP_ROSTER_UPDATE" then
    Greet()
    UpdateTradeBar()
    return
  end
  if event == "PLAYER_LOGIN" or event == "SKILL_LINES_CHANGED" then
    if event == "PLAYER_LOGIN" then quietUntil = time() + 10 end
    profCache = nil
    if db then RebuildIndex() end
    return
  end
  if tradeLookup[event] then
    if not cachePending then          -- wait a moment so the list is fully loaded
      cachePending = true
      C_Timer.After(1, function() cachePending = false; CacheRecipes() end)
    end
    return
  end
  if event == "CHAT_MSG_PARTY" or event == "CHAT_MSG_PARTY_LEADER" then
    -- party chat: only remembered for the trade bar (never matched, whispered or invited)
    local short = type(arg2) == "string" and Ambiguate(arg2, "short") or nil
    if short and short ~= ME and short ~= UnitName("player") then Remember(arg2, arg1, "party") end
    return
  end
  if event == "CHAT_MSG_WHISPER" and type(arg2) == "string" and arg2 ~= "" then
    whisperedMe[Ambiguate(arg2, "short"):lower()] = time()     -- anyone who whispers you is a customer
    Remember(arg2, arg1, "whisper")
  elseif type(arg2) == "string" and arg2 ~= "" then
    -- public line right after their request (a message split in two, "also boots speed"): keep it too
    local p = talk[Key(arg2)]
    if p and p.req and time() - p.req.t < 180 then Remember(arg2, arg1, "public") end
  end
  Check(arg1, arg2, false, event == "CHAT_MSG_WHISPER")
end)


----------------------------------------------------------------
-- Settings menu
----------------------------------------------------------------
local cfg = CreateFrame("Frame", "ForeverWatchConfig", UIParent, "BasicFrameTemplateWithInset")
cfg:SetSize(776, 530)
cfg:SetPoint("CENTER")
cfg:SetFrameStrata("DIALOG")
cfg:SetClampedToScreen(true)
cfg:SetMovable(true)
cfg:EnableMouse(true)
cfg:RegisterForDrag("LeftButton")
cfg:SetScript("OnDragStart", cfg.StartMoving)
cfg:SetScript("OnDragStop", cfg.StopMovingOrSizing)
cfg:Hide()
if cfg.TitleText then cfg.TitleText:SetText("Forever Watch - Settings") end
tinsert(UISpecialFrames, "ForeverWatchConfig")   -- Esc closes it

local function MakeList(xOffset, title, hint, getList, onSelect)
  local box = CreateFrame("Frame", nil, cfg)
  box:SetSize(235, 250)
  box:SetPoint("TOPLEFT", xOffset, -34)

  local t = box:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  t:SetPoint("TOPLEFT", 2, 0)
  t:SetText(title)

  local h = box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  h:SetPoint("LEFT", t, "RIGHT", 6, 0)
  h:SetText(hint)

  local eb = CreateFrame("EditBox", nil, box, "InputBoxTemplate")
  eb:SetSize(165, 22)
  eb:SetPoint("TOPLEFT", 8, -18)
  eb:SetAutoFocus(false)
  eb:SetMaxLetters(60)

  local add = CreateFrame("Button", nil, box, "UIPanelButtonTemplate")
  add:SetSize(54, 22)
  add:SetPoint("LEFT", eb, "RIGHT", 6, 0)
  add:SetText("Add")

  local sf = CreateFrame("ScrollFrame", nil, box, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 0, -48)
  sf:SetPoint("BOTTOMRIGHT", -26, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(205, 1)
  sf:SetScrollChild(content)

  box.rows = {}
  function box:Update()
    local list = getList()
    for i, phrase in ipairs(list) do
      local r = self.rows[i]
      if not r then
        r = CreateFrame("Frame", nil, content)
        r:SetSize(205, 22)
        r:SetPoint("TOPLEFT", 0, -(i - 1) * 22)
        r.t = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.t:SetPoint("LEFT", 4, 0)
        r.t:SetWidth(170)
        r.t:SetJustifyH("LEFT")
        r.x = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
        r.x:SetSize(22, 20)
        r.x:SetPoint("RIGHT")
        r.x:SetText("x")
        r.x:SetScript("OnClick", function()
          table.remove(getList(), r.index)
          box:Update()
        end)
        if onSelect then
          r:EnableMouse(true)
          r:SetScript("OnMouseUp", function() onSelect(r.word) end)
        end
        self.rows[i] = r
      end
      r.index = i
      r.word = phrase
      r.t:SetText(phrase .. ((onSelect and db.serviceReplies and db.serviceReplies[phrase]) and "  |cff59e673(own reply)|r" or ""))
      r:Show()
    end
    for i = #list + 1, #self.rows do self.rows[i]:Hide() end
    content:SetHeight(math.max(1, #list * 22))
  end

  local function DoAdd()
    local p = strtrim(eb:GetText() or ""):lower()
    if p ~= "" then
      local list, exists = getList(), false
      for _, v in ipairs(list) do if v == p then exists = true end end
      if not exists then table.insert(list, p) end
      eb:SetText("")
      box:Update()
    end
    eb:ClearFocus()
  end
  add:SetScript("OnClick", DoAdd)
  eb:SetScript("OnEnterPressed", DoAdd)
  eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

  return box
end

local watchList  = MakeList(12,  "Watch words", "(LF/LFC/WTB + word)", function() return db.phrases end)
local ignoreList = MakeList(268, "Ignoring", "(skips msg)", function() return db.ignore end)
-- reply editor for one service (click a service in the list)
local svcLabel = cfg:CreateFontString(nil, "OVERLAY", "GameFontNormal")
svcLabel:SetPoint("TOPLEFT", 526, -298)
svcLabel:SetText("Click a service to set its own reply")
local svcBox = CreateFrame("EditBox", nil, cfg, "InputBoxTemplate")
svcBox:SetSize(170, 22)
svcBox:SetPoint("TOPLEFT", 532, -316)
svcBox:SetAutoFocus(false)
svcBox:SetMaxLetters(200)
local svcSave = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
svcSave:SetSize(52, 22)
svcSave:SetPoint("LEFT", svcBox, "RIGHT", 4, 0)
svcSave:SetText("Save")
local svcHint = cfg:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
svcHint:SetPoint("TOPLEFT", 526, -342)
svcHint:SetWidth(236)
svcHint:SetJustifyH("LEFT")
svcHint:SetText("Empty = use the normal reply. {tip} works here too.")
local svcSelected
local serviceList
local function SelectService(w)
  svcSelected = w
  svcLabel:SetText("Reply for: |cffffffff" .. w .. "|r")
  svcBox:SetText((db.serviceReplies and db.serviceReplies[w]) or "")
  svcBox:SetCursorPosition(0)
end
local function SaveServiceReply()
  if not svcSelected then Say("click a service in the list first.") return end
  db.serviceReplies = db.serviceReplies or {}
  local txt = strtrim(svcBox:GetText() or "")
  db.serviceReplies[svcSelected] = txt ~= "" and txt or nil
  Say(svcSelected .. ": " .. (txt ~= "" and "own reply saved." or "uses the normal reply."))
  svcBox:ClearFocus()
  serviceList:Update()
end
svcSave:SetScript("OnClick", SaveServiceReply)
svcBox:SetScript("OnEnterPressed", SaveServiceReply)
svcBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
serviceList = MakeList(524, "Services", "(auto, no recipe)", function() return db.services end, SelectService)

local rl = cfg:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rl:SetPoint("TOPLEFT", 14, -298)
rl:SetText("Whisper reply")
local rh = cfg:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
rh:SetPoint("LEFT", rl, "RIGHT", 6, 0)
rh:SetText("{links} = what they asked for. {Recipe} = that recipe.")

local replyBox = CreateFrame("EditBox", nil, cfg, "InputBoxTemplate")
replyBox:SetSize(410, 22)
replyBox:SetPoint("TOPLEFT", 20, -316)
replyBox:SetAutoFocus(false)
replyBox:SetMaxLetters(200)

local saveReply = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
saveReply:SetSize(60, 22)
saveReply:SetPoint("LEFT", replyBox, "RIGHT", 6, 0)
saveReply:SetText("Save")
local function DoSaveReply()
  local txt = strtrim(replyBox:GetText() or "")
  if txt ~= "" then db.reply = txt; Say("reply saved.") end
  replyBox:ClearFocus()
end
saveReply:SetScript("OnClick", DoSaveReply)
replyBox:SetScript("OnEnterPressed", DoSaveReply)
replyBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

-- Showcase boxes: what to link when someone just asks for the profession
local showcaseBoxes = {}
local function MakeShowcase(key, label, y)
  local l = cfg:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  l:SetPoint("TOPLEFT", 14, y)
  l:SetText(label)
  local box = CreateFrame("EditBox", nil, cfg, "InputBoxTemplate")
  box:SetSize(410, 22)
  box:SetPoint("TOPLEFT", 20, y - 18)
  box:SetAutoFocus(false)
  box:SetMaxLetters(300)
  local btn = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
  btn:SetSize(60, 22)
  btn:SetPoint("LEFT", box, "RIGHT", 6, 0)
  btn:SetText("Save")
  local function DoSave()
    local txt = strtrim(box:GetText() or "")
    local _, missing = ResolveTokens(Esc(txt))
    if missing then Say("no saved recipe matches {" .. missing .. "} - open that profession window first.") return end
    db.showcase[key] = txt
    Say(label .. " saved.")
    box:ClearFocus()
  end
  btn:SetScript("OnClick", DoSave)
  box:SetScript("OnEnterPressed", DoSave)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  showcaseBoxes[key] = box
end
local sh = cfg:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
sh:SetPoint("TOPLEFT", 14, -346)
sh:SetText("When they just ask for an enchanter, link these instead (empty = Enchanting link):")
MakeShowcase("enchanting", "Enchanting showcase", -360)

local sound = CreateFrame("CheckButton", nil, cfg, "UICheckButtonTemplate")
sound:SetSize(26, 26)
sound:SetPoint("TOPLEFT", 14, -492)

local fl = cfg:CreateFontString(nil, "OVERLAY", "GameFontNormal")
fl:SetPoint("TOPLEFT", 14, -404)
fl:SetText("Follow-up whisper")
local fh = cfg:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
fh:SetPoint("LEFT", fl, "RIGHT", 6, 0)
fh:SetText("(sent 2s after the reply, empty = off)")
local followBox = CreateFrame("EditBox", nil, cfg, "InputBoxTemplate")
followBox:SetSize(410, 22)
followBox:SetPoint("TOPLEFT", 20, -422)
followBox:SetAutoFocus(false)
followBox:SetMaxLetters(200)
local followSave = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
followSave:SetSize(60, 22)
followSave:SetPoint("LEFT", followBox, "RIGHT", 6, 0)
followSave:SetText("Save")
local function DoSaveFollow()
  db.followup = strtrim(followBox:GetText() or "")
  Say(db.followup == "" and "follow-up off." or "follow-up saved.")
  followBox:ClearFocus()
end
followSave:SetScript("OnClick", DoSaveFollow)
followBox:SetScript("OnEnterPressed", DoSaveFollow)
followBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
local function MakeCheck(x, label, tip, key)
  local c = CreateFrame("CheckButton", nil, cfg, "UICheckButtonTemplate")
  c:SetSize(26, 26)
  c:SetPoint("TOPLEFT", x, -452)
  local t = cfg:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  t:SetPoint("LEFT", c, "RIGHT", 0, 0)
  t:SetText(label)
  c:SetScript("OnClick", function(self)
    db[key] = self:GetChecked() and true or false
    if key == "autoInvite" or key == "autoWhisper" or key == "autoGeneric" then wipe(autoDone) end   -- apply to everyone right away
    Say(label .. (db[key] and " |cff33ff33ON|r" or " |cffff6666OFF|r"))
  end)
  c:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(tip, 1, 1, 1, true); GameTooltip:Show() end)
  c:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return c
end
sound:Hide()
local soundC  = MakeCheck(14,  "Sound",        "Play a sound on every match.", "sound")
local autoInv = MakeCheck(100, "Auto-invite",  "Invite automatically when a message starts with LF / LFC / WTB and asks for a recipe you know (Trade: needs a watch word too; DMs: invite only). Works instantly, no reload.", "autoInvite")
local autoWh  = MakeCheck(225, "Auto-whisper", "Whisper your reply automatically on the same messages. Works instantly, no reload.", "autoWhisper")
local needC   = MakeCheck(365, "Whisper LF ench", "Auto-whisper plain 'LF enchanter' requests (no specific enchant). They don't get auto-invited.", "autoGeneric")

local testBtn = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
testBtn:SetSize(110, 22)
testBtn:SetPoint("BOTTOMLEFT", 14, 12)
testBtn:SetText("Test alert")
testBtn:SetScript("OnClick", function() Check("LF enchanter for Fiery, test message", ME, true) end)

local previewBtn = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
previewBtn:SetSize(130, 22)
previewBtn:SetPoint("LEFT", testBtn, "RIGHT", 8, 0)
previewBtn:SetText("Whisper me reply")
previewBtn:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine("Sends the reply you'd give to \"LF fiery weapon\""); GameTooltip:Show() end)
previewBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
previewBtn:SetScript("OnClick", function()
  SendChatMessage(BuildReply("LF fiery weapon"), "WHISPER", nil, ME)
end)

local openWatch = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
openWatch:SetSize(110, 22)
openWatch:SetPoint("BOTTOMRIGHT", -14, 12)
openWatch:SetText("Matches window")
openWatch:SetScript("OnClick", function() Refresh(); f:Show() end)

cfg:SetScript("OnShow", function()
  if not db then return end
  watchList:Update()
  ignoreList:Update()
  serviceList:Update()
  replyBox:SetText(db.reply or "")
  replyBox:SetCursorPosition(0)
  followBox:SetText(db.followup or "")
  followBox:SetCursorPosition(0)
  for key, box in pairs(showcaseBoxes) do
    box:SetText(db.showcase[key] or "")
    box:SetCursorPosition(0)
  end
  soundC:SetChecked(db.sound)
  autoInv:SetChecked(db.autoInvite)
  autoWh:SetChecked(db.autoWhisper)
  needC:SetChecked(db.autoGeneric)
end)

local lastLink, lastTime = nil, 0
local function OnInsertLink(link)
  if type(link) ~= "string" or not cfg:IsShown() then return end
  local target
  if replyBox:HasFocus() then target = replyBox end
  for _, b in pairs(showcaseBoxes) do if b:HasFocus() then target = b end end
  if not target then return end
  if link == lastLink and GetTime() - lastTime < 0.1 then return end
  lastLink, lastTime = link, GetTime()
  local name = link:match("|h%[(.-)%]|h")
  if not name then return end
  name = name:gsub("^[^:]+: ", "")
  db.recipes[name:lower()] = db.recipes[name:lower()] or { link = link, prof = "?" }
  RebuildIndex()
  target:Insert("{" .. name .. "}")
end
if ChatEdit_InsertLink then hooksecurefunc("ChatEdit_InsertLink", OnInsertLink) end
if ChatFrameUtil and ChatFrameUtil.InsertLink then hooksecurefunc(ChatFrameUtil, "InsertLink", OnInsertLink) end

-- Tips window -----------------------------------------------------
local tw = CreateFrame("Frame", "ForeverWatchTips", UIParent, "BasicFrameTemplateWithInset")
tw:SetSize(340, 380)
tw:SetPoint("CENTER", 300, 0)
tw:SetFrameStrata("DIALOG")
tw:SetClampedToScreen(true)
tw:SetMovable(true)
tw:EnableMouse(true)
tw:RegisterForDrag("LeftButton")
tw:SetScript("OnDragStart", tw.StartMoving)
tw:SetScript("OnDragStop", tw.StopMovingOrSizing)
tw:Hide()
if tw.TitleText then tw.TitleText:SetText("Forever Watch - Tips") end
tinsert(UISpecialFrames, "ForeverWatchTips")

local th = tw:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
th:SetPoint("TOPLEFT", 14, -30)
th:SetWidth(312)
th:SetJustifyH("LEFT")
th:SetText("Word = part of the recipe name (crusader, fiery, speed...). Added to every reply, auto or click.")

local wl = tw:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
wl:SetPoint("TOPLEFT", 16, -58)
wl:SetText("Word")
local wordBox = CreateFrame("EditBox", nil, tw, "InputBoxTemplate")
wordBox:SetSize(130, 22)
wordBox:SetPoint("TOPLEFT", 20, -72)
wordBox:SetAutoFocus(false)
local pl = tw:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
pl:SetPoint("TOPLEFT", 162, -58)
pl:SetText("Tip")
local priceBox = CreateFrame("EditBox", nil, tw, "InputBoxTemplate")
priceBox:SetSize(80, 22)
priceBox:SetPoint("TOPLEFT", 166, -72)
priceBox:SetAutoFocus(false)
local addTip = CreateFrame("Button", nil, tw, "UIPanelButtonTemplate")
addTip:SetSize(60, 22)
addTip:SetPoint("LEFT", priceBox, "RIGHT", 6, 0)
addTip:SetText("Add")

local tsf = CreateFrame("ScrollFrame", nil, tw, "UIPanelScrollFrameTemplate")
tsf:SetPoint("TOPLEFT", 14, -104)
tsf:SetPoint("BOTTOMRIGHT", -34, 84)
local tcontent = CreateFrame("Frame", nil, tsf)
tcontent:SetSize(290, 1)
tsf:SetScrollChild(tcontent)
local tipRows = {}

local function UpdateTips()
  local words = {}
  for w in pairs(db.tips) do words[#words + 1] = w end
  table.sort(words)
  for i, w in ipairs(words) do
    local r = tipRows[i]
    if not r then
      r = CreateFrame("Frame", nil, tcontent)
      r:SetSize(290, 22)
      r:SetPoint("TOPLEFT", 0, -(i - 1) * 22)
      r.t = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      r.t:SetPoint("LEFT", 4, 0)
      r.t:SetWidth(250)
      r.t:SetJustifyH("LEFT")
      r.x = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
      r.x:SetSize(22, 20)
      r.x:SetPoint("RIGHT")
      r.x:SetText("x")
      r.x:SetScript("OnClick", function() db.tips[r.word] = nil; UpdateTips() end)
      tipRows[i] = r
    end
    r.word = w
    r.t:SetText(w .. "  |cffffd100" .. db.tips[w] .. "|r")
    r:Show()
  end
  for i = #words + 1, #tipRows do tipRows[i]:Hide() end
  tcontent:SetHeight(math.max(1, #words * 22))
end

local function DoAddTip()
  local w = strtrim(wordBox:GetText() or ""):lower()
  local p = strtrim(priceBox:GetText() or "")
  if w == "" or p == "" then Say("type a word and a tip, e.g. crusader / 5g") return end
  db.tips[w] = p
  wordBox:SetText(""); priceBox:SetText("")
  wordBox:ClearFocus(); priceBox:ClearFocus()
  UpdateTips()
end
addTip:SetScript("OnClick", DoAddTip)
priceBox:SetScript("OnEnterPressed", DoAddTip)
wordBox:SetScript("OnEnterPressed", function() priceBox:SetFocus() end)
wordBox:SetScript("OnTabPressed", function() priceBox:SetFocus() end)
wordBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
priceBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local dl = tw:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
dl:SetPoint("BOTTOMLEFT", 16, 62)
dl:SetText("Default tip for any other match (empty = no tip)")
local defBox = CreateFrame("EditBox", nil, tw, "InputBoxTemplate")
defBox:SetSize(150, 22)
defBox:SetPoint("BOTTOMLEFT", 20, 36)
defBox:SetAutoFocus(false)
local defSave = CreateFrame("Button", nil, tw, "UIPanelButtonTemplate")
defSave:SetSize(60, 22)
defSave:SetPoint("LEFT", defBox, "RIGHT", 6, 0)
defSave:SetText("Save")
local function DoSaveDefault()
  db.tipDefault = strtrim(defBox:GetText() or "")
  Say(db.tipDefault == "" and "default tip off." or ("default tip: " .. db.tipDefault))
  defBox:ClearFocus()
end
defSave:SetScript("OnClick", DoSaveDefault)
defBox:SetScript("OnEnterPressed", DoSaveDefault)
defBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local tipTest = CreateFrame("Button", nil, tw, "UIPanelButtonTemplate")
tipTest:SetSize(140, 22)
tipTest:SetPoint("BOTTOMLEFT", 14, 10)
tipTest:SetText("Preview 'LF crusader'")
tipTest:SetScript("OnClick", function() Say("reply: " .. BuildReply("LF crusader"):gsub("||", "|")) end)

tw:SetScript("OnShow", function()
  if not db then return end
  UpdateTips()
  defBox:SetText(db.tipDefault or "")
end)

local function ToggleTips()
  if tw:IsShown() then tw:Hide() else tw:Show() end
end

local tipsBtn = CreateFrame("Button", nil, cfg, "UIPanelButtonTemplate")
tipsBtn:SetSize(60, 22)
tipsBtn:SetPoint("RIGHT", openWatch, "LEFT", -6, 0)
tipsBtn:SetText("Tips")
tipsBtn:SetScript("OnClick", ToggleTips)

local function ToggleConfig()
  if cfg:IsShown() then cfg:Hide() else cfg:Show() end
end

local settingsBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
settingsBtn:SetSize(90, 22)
settingsBtn:SetPoint("BOTTOMLEFT", 12, 10)
settingsBtn:SetText("Settings")
settingsBtn:SetScript("OnClick", ToggleConfig)

----------------------------------------------------------------
-- Slash commands
----------------------------------------------------------------
local function ListOut(title, list)
  Say(title .. ": " .. (#list > 0 and table.concat(list, ", ") or "(none)"))
end

local function RemoveFrom(list, phrase)
  for i, p in ipairs(list) do
    if p == phrase then table.remove(list, i) return true end
  end
end

SLASH_FOREVERWATCH1 = "/fw"
SlashCmdList.FOREVERWATCH = function(input)
  if not db then return end
  local cmd, rest = (input or ""):match("^(%S*)%s*(.-)%s*$")
  cmd = (cmd or ""):lower()
  local phrase = (rest or ""):lower()

  if cmd == "add" and phrase ~= "" then
    table.insert(db.phrases, phrase); Say("watching: " .. phrase)
  elseif cmd == "del" and phrase ~= "" then
    Say(RemoveFrom(db.phrases, phrase) and ("removed: " .. phrase) or ("not found: " .. phrase))
  elseif cmd == "ignore" and phrase ~= "" then
    table.insert(db.ignore, phrase); Say("ignoring messages with: " .. phrase)
  elseif cmd == "unignore" and phrase ~= "" then
    Say(RemoveFrom(db.ignore, phrase) and ("no longer ignoring: " .. phrase) or ("not found: " .. phrase))
  elseif cmd == "list" then
    ListOut("Watching", db.phrases); ListOut("Ignoring", db.ignore); Say("Reply: " .. db.reply)
  elseif cmd == "reply" and rest ~= "" then
    db.reply = rest; Say("reply set to: " .. rest)
  elseif cmd == "alias" and rest:find("=") then
    local word, target = rest:lower():match("^%s*(.-)%s*=%s*(.-)%s*$")
    if word ~= "" and target ~= "" then db.aliases[word] = target; Say(word .. " -> " .. target) end
  elseif cmd == "unalias" and phrase ~= "" then
    db.aliases[phrase] = nil; Say("removed alias: " .. phrase)
  elseif cmd == "aliases" then
    for w, t in pairs(db.aliases) do Say(w .. " -> " .. t) end
  elseif cmd == "resetrecipes" then
    wipe(db.recipes); RebuildIndex()
    Say("saved recipes cleared. Open your Enchanting window to save them again.")
  elseif cmd == "recipes" then
    local n = 0
    for _ in pairs(db.recipes) do n = n + 1 end
    Say(n .. " recipes saved. Open each profession window to update.")
  elseif cmd == "try" and rest ~= "" then
    local d, a = Decide(rest)
    local names = {}
    for _, e in ipairs(a.recipes) do names[#names + 1] = e.name end
    Say("recipes: " .. (#names > 0 and table.concat(names, ", ") or "none")
      .. ((a.services and #a.services > 0) and ("  |  services: " .. table.concat(a.services, ", ")) or ""))
    local pn = {}
    for _, p in ipairs(a.profs) do pn[#pn + 1] = p.name end
    Say("professions: " .. (#pn > 0 and table.concat(pn, ", ") or "none")
      .. (a.seller and "  |cffff6666(looks like a seller)|r" or "")
      .. (a.noAuto and "  |cffff6666(no auto: trainer/recipe question)|r" or ""))
    if not d then
      Say("|cffff6666no alert|r")
    else
      Say("watch word that matched: |cffffd100" .. tostring(d.phrase) .. "|r")
      Say("|cff33ff33alert|r" .. (d.auto and " + |cff33ff33auto whisper/invite|r"
        or d.whisperOnly and " + |cff33ff33auto whisper (no invite)|r" or " (no auto)"))
      Say("reply: " .. BuildReply(rest):gsub("||", "|"))
    end
  elseif cmd == "tips" or cmd == "tip" then
    ToggleTips()
  elseif cmd == "autoword" then
    local sub, w = phrase:match("^(%S+)%s*(.-)$")
    Say("auto words are now your watch words: /fw add <word> | /fw del <word> (or /fw menu)")
  elseif cmd == "joinmsg" then
    if rest == "" then Say("join message: " .. ((db.joinMsg ~= "" and db.joinMsg) or "off") .. "   (/fw joinmsg <text> or /fw joinmsg off)")
    elseif rest:lower() == "off" then db.joinMsg = ""; Say("join message off.")
    else db.joinMsg = rest; Say("join message: " .. rest) end
  elseif cmd == "auto" then
    db.autoInvite = not db.autoInvite; wipe(autoDone); Say("auto-invite " .. (db.autoInvite and "on" or "off"))
  elseif cmd == "autowhisper" then
    db.autoWhisper = not db.autoWhisper; wipe(autoDone); Say("auto-whisper " .. (db.autoWhisper and "on" or "off"))
  elseif cmd == "sound" then
    db.sound = not db.sound; Say("sound " .. (db.sound and "on" or "off"))
  elseif cmd == "loom" then
    local left, which = LoomCooldown()
    if left <= 0 then
      Say("Loom ready - Loom / 300 tailor requests get a DM.")
    else
      Say(string.format("Loom on cooldown (%s): %dh %dm left - Loom requests are skipped until then.",
        which == "item" and "the Loom in your bags" or "the Loom recipe", math.floor(left / 3600), math.floor(left % 3600 / 60)))
    end
  elseif cmd == "tradebar" then
    db.tradeBar = (db.tradeBar == false)
    Say("trade bar " .. (db.tradeBar and "on (shows while you're in a party)" or "off"))
    UpdateTradeBar()
  elseif cmd == "test" then
    Check("LF enchanter for Fiery, test message", ME, true)
  elseif cmd == "clear" then
    wipe(entries); Refresh()
  elseif cmd == "menu" or cmd == "config" or cmd == "settings" then
    ToggleConfig()
  elseif cmd == "" or cmd == "show" then
    if f:IsShown() then f:Hide() else Refresh(); f:Show() end
  else
    Say("/fw menu  - settings menu (add/remove phrases, reply, sound)")
    Say("/fw  - show/hide the matches window")
    Say("/fw add <phrase>  |  /fw del <phrase>")
    Say("/fw ignore <phrase>  |  /fw unignore <phrase>")
    Say("/fw reply <text>  ({links} = your profession links)")
    Say("/fw alias fiery = fiery weapon  |  /fw unalias fiery  |  /fw aliases")
    Say("/fw recipes  - how many recipes are saved for auto-linking")
    Say("/fw resetrecipes  - forget all saved recipes")
    Say("/fw try <message>  - see what a message would match and if it'd auto-invite")
    Say("/fw auto  |  /fw autowhisper  - turn auto-invite / auto-whisper on/off")
    Say("/fw tradebar  - show/hide the Trade buttons for your party (green = close enough)")
    Say("/fw loom  - is your Loom ready? (Loom requests are only answered when it is)")
    Say("/fw tips  - set tip prices (per enchant + default)")
    Say("/fw autoword  - words safe to auto-invite on (default: crusader, fiery)")
    Say("/fw list  |  /fw sound  |  /fw test  |  /fw clear")
  end
end
