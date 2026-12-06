local SK = SOUNDKIT or {}
local whisperSound = SK.TELL_MESSAGE or 3081

-- Each list is tried in order; if a sound doesn't exist in this client the next one plays.
local alertSounds = { SK.IG_PLAYER_INVITE or 880, SK.READY_CHECK or 8960, whisperSound }
local joinSounds  = { SK.READY_CHECK or 8960, SK.MAP_PING or 3175, whisperSound }

local debug = false
local function Say(text) print("|cff33ff99WhisperDing:|r " .. text) end
local function Debug(text) if debug then Say(text) end end

local function PlayFrom(list, reason)
  Debug(reason)
  for _, id in ipairs(list) do
    local ok, willPlay = pcall(PlaySound, id, "Master")
    if ok and willPlay ~= false then return end
  end
end
local function PlayAlert(reason)   PlayFrom(alertSounds, reason) end
local function PlayJoin(reason)    PlayFrom(joinSounds, reason) end
local function PlayWhisper(reason) Debug(reason); PlaySound(whisperSound, "Master") end

---------------------------------------------------------------- trades
local lastTradeDing = 0
local selfInitiated = false
if InitiateTrade then
  hooksecurefunc("InitiateTrade", function() selfInitiated = true end)
end
local function TradeDing(reason)
  local now = GetTime()
  if now - lastTradeDing > 2 then
    lastTradeDing = now
    PlayAlert(reason)
  end
end

---------------------------------------------------------------- system messages
local function StripLinks(s) return (s:gsub("|H.-|h", ""):gsub("|h", "")) end
local function ToPattern(fmt)
  if type(fmt) ~= "string" then return nil end
  fmt = StripLinks(fmt)
  fmt = fmt:gsub("%%%d?%$?[sd]", "\001")
  fmt = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$%%])", "%%%1")
  fmt = fmt:gsub("\001", "(.-)")
  return "^" .. fmt .. "$"
end

local alreadyInGroupPattern = ToPattern(ERR_INVITED_ALREADY_IN_GROUP_SS)
local auctionSoldPattern    = ToPattern(ERR_AUCTION_SOLD_S)
local joinedPartyPattern    = ToPattern(ERR_JOINED_GROUP_S)        -- "X joins the party."
local joinedRaidPattern     = ToPattern(ERR_RAID_MEMBER_ADDED_S)   -- "X has joined the raid group."

local function IsBlockedInvite(clean)
  if alreadyInGroupPattern and clean:find(alreadyInGroupPattern) then return true end
  return clean:find("invited you to join a group") and clean:find("already in a group")
end
local function IsAuctionSold(clean)
  if auctionSoldPattern and clean:find(auctionSoldPattern) then return true end
  return clean:find("A buyer has been found for your auction")
end
local function JoinedName(clean)
  return (joinedPartyPattern and clean:match(joinedPartyPattern))
      or (joinedRaidPattern and clean:match(joinedRaidPattern))
      or clean:match("^(.-) joins the party%.$")
      or clean:match("^(.-) has joined the raid group%.$")
end

---------------------------------------------------------------- party chat
local lastPartyDing = 0
local function PartyDing(sender)
  if not (WhisperDingDB and WhisperDingDB.party) then return end
  local me = UnitName("player")
  if sender and me and (sender == me or sender:match("^(.-)%-") == me) then return end
  local now = GetTime()
  if now - lastPartyDing < 3 then return end   -- one ding per burst of messages
  lastPartyDing = now
  PlayWhisper("party message from " .. (sender or "?"))
end

---------------------------------------------------------------- events
local f = CreateFrame("Frame")
for _, e in ipairs({
  "ADDON_LOADED",
  "CHAT_MSG_WHISPER", "CHAT_MSG_BN_WHISPER",
  "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
  "PARTY_INVITE_REQUEST", "CHAT_MSG_SYSTEM",
  "TRADE_REQUEST", "TRADE_SHOW", "TRADE_CLOSED",
}) do pcall(f.RegisterEvent, f, e) end

f:SetScript("OnEvent", function(_, event, arg1, ...)
  if event == "ADDON_LOADED" then
    if arg1 == "WhisperDing" then
      WhisperDingDB = WhisperDingDB or {}
      if WhisperDingDB.party == nil then WhisperDingDB.party = true end
      WhisperDingDB.watch, WhisperDingDB.square = nil, nil   -- removed features
    end
  elseif event == "CHAT_MSG_PARTY" or event == "CHAT_MSG_PARTY_LEADER" then
    PartyDing((...))  -- sender
  elseif event == "PARTY_INVITE_REQUEST" then
    PlayAlert("group invite")
  elseif event == "CHAT_MSG_SYSTEM" then
    if not arg1 then return end
    local clean = StripLinks(arg1)
    if IsBlockedInvite(clean) then
      PlayAlert("invite while already in a group")
    elseif IsAuctionSold(clean) then
      PlayAlert("auction sold")
    else
      local who = JoinedName(clean)
      if who then PlayJoin("joined your group: " .. who) end
    end
  elseif event == "TRADE_REQUEST" then
    TradeDing("trade request")
  elseif event == "TRADE_SHOW" then
    if not selfInitiated then TradeDing("trade window opened") end
    selfInitiated = false
  elseif event == "TRADE_CLOSED" then
    selfInitiated = false
  elseif event == "CHAT_MSG_WHISPER" or event == "CHAT_MSG_BN_WHISPER" then
    PlayWhisper("whisper")
  end
end)

---------------------------------------------------------------- slash commands
SLASH_WHISPERDING1 = "/wding"
SlashCmdList.WHISPERDING = function(input)
  local cmd = ((input or ""):match("^%s*(%S*)") or ""):lower()
  if cmd == "debug" then
    debug = not debug
    Say("debug " .. (debug and "on" or "off"))
  elseif cmd == "party" then
    WhisperDingDB.party = not WhisperDingDB.party
    Say("party chat sound " .. (WhisperDingDB.party and "on" or "off"))
  else
    Say("whisper, alert, then group-join sound")
    PlaySound(whisperSound, "Master")
    C_Timer.After(1.5, function() PlayAlert("test alert") end)
    C_Timer.After(3.0, function() PlayJoin("test group join") end)
  end
end
