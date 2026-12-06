local _, A = ...
local I = { profiles = {
    -- Owner-provided matching SEND/RECV captures in both directions, Nov 9, 2026.
    -- Exact full-space sender/address bytes; player and party names have two parts.
    -- The capture covers NA. EU uses the live European region ID.
    [16001] = { verified=true, evidenceBuild="70862", regionByValue={[1]="NA",[3]="EU"},
        senderStyle="space", whisperStyle="space", unitStyle="parts" },
} }
A.ForeverIdentity = I
-- Profiles describe the client interface and identity format, not a build lock.
-- Version/build are diagnostic metadata. Routine patches reuse the same format.
-- Only a reviewed CODE release may change the profile. See API_VERIFICATION.md.
-- Tests inject profiles in a separate Lua VM, never in deployable files.
-- A profile pins: regionByValue, senderStyle, whisperStyle, unitStyle, interface.
-- Styles are "space", "hyphen", or (unit only) "parts"; never auto-detected.

function I.Readable(v)
    if type(issecretvalue) ~= "function" then return true end
    local ok, secret = pcall(issecretvalue, v)
    return ok and secret == false
end
function I.Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok or not I.Readable(a) or not I.Readable(b) or not I.Readable(c) or not I.Readable(d) then return nil end
    return a, b, c, d
end
function I.Name(v)
    return I.Readable(v) and type(v) == "string" and #v <= 40
        and v:match("^[%a\128-\255']+ [%a\128-\255']+$") ~= nil
end
local function encode(name, style)
    if not I.Name(name) then return nil end
    if style == "space" then return name end
    if style == "hyphen" then return (name:gsub(" ", "-")) end
end
function I.Observe()
    local version, build, _, interface = I.Call(GetBuildInfo)
    local a, b = I.Call(UnitName, "player")
    local c, d = I.Call(UnitFullName, "player")
    local rules, enums = C_GameRules, Enum and Enum.GameRule
    local function flag(key)
        if not rules or not enums or not I.Readable(enums[key]) or type(enums[key]) ~= "number" then return nil end
        return I.Call(rules.IsGameRuleActive, enums[key])
    end
    return { version=version, build=build, interface=interface,
        region=I.Call(GetCurrentRegion), faction=I.Call(UnitFactionGroup, "player"),
        pvp=flag("PvPRuleset"), rp=flag("RPRuleset"), hc=flag("HardcoreRuleset"),
        unitA=a, unitB=b, fullA=c, fullB=d }
end
function I.Resolve()
    if A.UnionRoster.schemaVersion~=3 then return nil, "Update required: roster schema 3 with addon permissions is required." end
    local o = I.Observe()
    if o.interface ~= 16001 then return nil, "Unsupported or unreadable Forever client." end
    local p = I.profiles[o.interface]
    if not p or p.verified ~= true then return nil, "This Forever interface has no supported identity format. Run /ms doctor or /twufts doctor." end
    local region = p.regionByValue and p.regionByValue[o.region]
    -- Public peer desks can isolate an otherwise unmapped native region by ID.
    if not region and A.ProviderGate and type(o.region)=="number" and o.region>=1 and o.region<=5 and o.region==math.floor(o.region) then region="R"..o.region end
    if not region or type(o.pvp) ~= "boolean" or type(o.rp) ~= "boolean" or type(o.hc) ~= "boolean"
        or (o.faction ~= "Horde" and o.faction ~= "Alliance") then return nil, "Region, ruleset, or faction is unresolved." end
    local ruleset = o.hc and "Hardcore" or (o.rp and (o.pvp and "RP-PvP" or "RP") or (o.pvp and "PvP" or "Normal"))
    local key = region .. "/" .. ruleset .. "/" .. o.faction
    local list = A.UnionRoster.scopes[key]
    if not list and not A.ProviderGate then return nil, "No approved providers for " .. key .. "." end
    list=list or {}
    if o.unitA~=o.fullA or o.unitB~=o.fullB then return nil, "Player name APIs disagree or are unreadable." end
    local name
    if p.unitStyle == "parts" and type(o.unitA)=="string" and type(o.unitB)=="string" then name=o.unitA.." "..o.unitB
    elseif p.unitStyle == "space" then name=o.unitA
    elseif p.unitStyle == "hyphen" and type(o.unitA)=="string" then name=o.unitA:gsub("%-", " ") end
    if not I.Name(name) then return nil, "Complete local character name is unresolved." end
    local ctx = { key=key, list=list, rosterList=list, profile=p, bySender={}, toWhisper={}, me=name, group=list[name] }
    local provider=A.UnionProvider
    local silences=provider and provider.SilenceRecords and provider.SilenceRecords(key)
    ctx.localMuted=silences and silences[name] and provider.MutedAt(key,name,name,silences) or false
    if not ctx.localMuted then
        for peer in pairs(list) do
            if silences and silences[peer] and provider.MutedAt(key,name,peer,silences) then
                A.UnionTransport.Count("silenceSkips")
            else
                local sender,whisper=encode(peer,p.senderStyle),encode(peer,p.whisperStyle)
                if not sender or not whisper or ctx.bySender[sender] then return nil,"Invalid release roster or name profile." end
                ctx.bySender[sender],ctx.toWhisper[peer]=peer,whisper
            end
        end
    end
    if A.ServiceIdentity then A.ServiceIdentity.Apply(ctx) end
    return ctx
end
function I.Sender(ctx, raw)
    if not ctx or not I.Readable(raw) or type(raw) ~= "string" then return nil end
    local name=ctx.bySender[raw] -- exact bytes, no case folding, stripping or fallback
    return name and ctx.list[name] and name or nil
end
function I.Customer(ctx, raw)
    if not ctx or not I.Readable(raw) or type(raw) ~= "string" then return nil end
    local name = raw
    if ctx.profile.senderStyle == "hyphen" then
        if not raw:match("^[%a\128-\255']+%-[%a\128-\255']+$") then return nil end
        name = raw:gsub("%-", " ")
    end
    if not I.Name(name) or encode(name, ctx.profile.senderStyle) ~= raw then return nil end
    return name
end
function I.Address(ctx, name) return ctx and encode(name, ctx.profile.whisperStyle) end
function I.UnitName(ctx, unit)
    if not ctx then return nil end
    local a,b = I.Call(UnitName, unit)
    local mode = ctx.profile.unitStyle
    local n = mode=="parts" and type(a)=="string" and type(b)=="string" and (a.." "..b)
        or (mode=="space" and a) or (mode=="hyphen" and type(a)=="string" and a:gsub("%-"," "))
    if I.Name(n) then return n end
end
-- Local-only convenience for /ms pos before transport verification. This does
-- not establish network identity and cannot enable a send or receive path.
function I.LocalApprovedName()
    local o = I.Observe()
    local candidates = {o.unitA or "", o.fullA or ""}
    if type(o.unitA)=="string" and type(o.unitB)=="string" then candidates[#candidates+1]=o.unitA.." "..o.unitB end
    if type(o.fullA)=="string" and type(o.fullB)=="string" then candidates[#candidates+1]=o.fullA.." "..o.fullB end
    local found
    for _, list in pairs(A.UnionRoster.scopes) do for _, name in ipairs(candidates) do
        if list[name] then if found and found~=name then return nil end; found=name end
    end end
    return found
end
