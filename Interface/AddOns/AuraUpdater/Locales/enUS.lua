local _, LUP = ...

local L = LUP.locales.enUS

-- INSTRUCTIONS
-- For each phase, replace the nil (on the right-hand side) by the translation of the phrase on the left
-- Ideally, the translated phrases are not much longer than the English one, lest they would be too large for the weakaura
-- If a phrase should not be translated, or should be the same as in English, please still replace the nil
-- Please respect the capitalization where possible, e.g. for "on YOU"

-- Some strings contain dynamic text replacements like %s and %d
-- %s is replaced by a string, e.g. "%s is up to date" may turn into "LiquidWeakAuras is up to date"
-- %d is replaced by a number, e.g. "Your LiquidWeakAuras is %d version(s) out of date" may turn into "Your LiquidWeakAuras is 5 version(s) out of date"
-- Place the dynamic text replacement in your translation, where the string/number should end up
-- THE DYNAMIC TEST REPLACEMENTS SHOULD BE LISTED IN THE SAME ORDER IN THE TRANSLATION AS THEY APPEAR IN THE ORIGINAL

-- AuraUpdater
L["AuraUpdater"] = "AuraUpdater"
L["Liquid Anchors"] = "Liquid Anchors"
L["LiquidWeakAuras"] = "LiquidWeakAuras"
L["Manaforge Omega"] = "Manaforge Omega"
L["MRT"] = "MRT" -- Method Raid Tools
L["Blizzard"] = "Blizzard"

L["OK"] = "OK"
L["Confirm"] = "Confirm"
L["Cancel"] = "Cancel"
L["Reload"] = "Reload"

L["Settings"] = "Settings"

L["General"] = "General"
L["Language"] = "Language"
L["Applies to both AuraUpdater and the Manaforge Omega weakaura pack"] = "Applies to both AuraUpdater and the Manaforge Omega weakaura pack"
L["Hide minimap icon when up to date"] = "Hide minimap icon when up to date"
L["Hides the minimap icon when all your auras (and the addon itself) are up to date."] = "Hides the minimap icon when all your auras (and the addon itself) are up to date."
L["The font used in your Liquid Anchors may not support this language. Would you like to apply a font that does?"] = "The font used in your Liquid Anchors may not support this language. Would you like to apply a font that does?"
L["this overrides the font used in all your anchors."] = "this overrides the font used in all your anchors." -- Please start with lowercase letter
L["Override font in Liquid Anchors"] = "Override font in Liquid Anchors"
L["Requires a reload."] = "Requires a reload."
L["Switching languages requires a reload."] = "Switching languages requires a reload."

L["Notifications"] = "Notifications"
L["Notify on ready check"] = "Notify on ready check"
L["If your addon or any of your auras are out of date, show a popup window on ready check."] = "If your addon or any of your auras are out of date, show a popup window on ready check."

L["Nicknames"] = "Nicknames"
L["Nickname"] = "Nickname"
L["Warning"] = "Warning"
L["Your nickname should be unique within your group. If it's the same as someone else's nickname/character name, it may cause assignment issues."] = "Your nickname should be unique within your group. If it's the same as someone else's nickname/character name, it may cause assignment issues."
L["Set a nickname for yourself that your group members can see."] = "Set a nickname for yourself that your group members can see."
L["Nicknames show instead of character names in several places, such as WeakAuras, unit frames, and AuraUpdater."] = "Nicknames show instead of character names in several places, such as WeakAuras, unit frames, and AuraUpdater."
L["They can also be used in MRT assignments, or for MRT reminders."] = "They can also be used in MRT assignments, or for MRT reminders."

L["Update"] = "Update"
L["Aura check"] = "Aura check"
L["Other check"] = "Other check"

L["MRT note"] = "MRT note"
L["Ignore list"] = "Ignore list"
L["RCLC"] = "RCLC" -- RC Loot Council

L["%d version(s)"] = "%d version(s)" -- e.g. "5 version(s) behind"
L["%s is %d version(s) behind"] = "%s is %d version(s) behind"
L["%s is up to date"] = "%s is up to date"
L["%s is not up to date"] = "%s is not up to date"
L["Your addon/auras are outdated!"] = "Your addon/auras are outdated!"
L["Don't show again"] = "Don't show again"
L["No data received"] = "No data received"
L["No group members on ignore"] = "No group members on ignore"
L["Players on ignore"] = "Players on ignore" -- e.g. "Players on ignore: Bart"
L["MRT note is the same as yours"] = "MRT note is the same as yours" -- For MRT notes. Please keep the lower-case letter at the start.
L["MRT note is different from yours"] = "MRT note is different from yours"
L["You must update AuraUpdater before this version is available to you."] = "You must update AuraUpdater before this version is available to you."
L["Update addon!"] = "Update addon!"
L["Player is offline"] = "Player is offline"
L["All auras up to date!"] = "All auras up to date!"

-- WeakAuras
L["Phase 1"] = "Phase 1"
L["Phase 2"] = "Phase 2"
L["Phase 3"] = "Phase 3"
L["Phase 4"] = "Phase 4"
L["Phase 5"] = "Phase 5"

L["Intermission"] = "Intermission"
L["Intermission 1"] = "Intermission 1"
L["Intermission 2"] = "Intermission 2"
L["Intermission 3"] = "Intermission 3"

L["Marker"] = "Marker"
L["Star"] = "Star"
L["Circle"] = "Circle"
L["Diamond"] = "Diamond"
L["Triangle"] = "Triangle"
L["Moon"] = "Moon"
L["Square"] = "Square"
L["Cross"] = "Cross"
L["Skull"] = "Skull"

L["Melee"] = "Melee"
L["Ranged"] = "Ranged"
L["DPS"] = "DPS"
L["Tank"] = "Tank"
L["Healer"] = "Healer"

L["Left"] = "Left"
L["Front left"] = "Front left"
L["Front"] = "Front"
L["Front right"] = "Front right"
L["Right"] = "Right"
L["Back right"] = "Back right"
L["Back"] = "Back"
L["Back left"] = "Back left"
L["Middle"] = "Middle"
L["Top"] = "Top"
L["Bottom"] = "Bottom"

L["Ready"] = "Ready"
L["Dead"] = "Dead"
L["Immune"] = "Immune"
L["Stunned"] = "Stunned"
L["Rooted"] = "Rooted"
L["Slowed"] = "Slowed"
L["Pacified"] = "Pacified"

L["Taunt"] = "Taunt"
L["Taunt boss"] = "Taunt boss"
L["Move boss"] = "Move boss"

L["Soak"] = "Soak"
L["Don't soak"] = "Don't soak"
L["Soak frontal"] = "Soak frontal"
L["Group soak"] = "Group soak"
L["Soak left"] = "Soak left"
L["Soak middle"] = "Soak middle"
L["Soak right"] = "Soak right"
L["Soak vuln"] = "Soak vuln"
L["Vuln"] = "Vuln" -- Short for "vulnerability"

L["Absorb"] = "Absorb"
L["Heal absorb"] = "Heal absorb"
L["Boss absorb"] = "Boss absorb"

L["Macro pressed"] = "Macro pressed"
L["Macro not pressed"] = "Macro not pressed"

L["Bait"] = "Bait"
L["Break"] = "Break" -- e.g. "break chains"
L["Pre-spread"] = "Pre-spread"
L["Spread"] = "Spread"
L["Run away"] = "Run away"
L["Go far"] = "Go far"
L["Wait"] = "Wait"
L["Stack"] = "Stack"
L["Move"] = "Move"
L["Move in"] = "Move in" -- e.g. "move in 3-2-1"
L["Dodge"] = "Dodge"
L["Dodges"] = "Dodges"
L["Dispel"] = "Dispel"
L["Spawn"] = "Spawn"
L["Break"] = "Break"
L["Drop"] = "Drop"
L["Drop on"] = "Drop on" -- e.g. "drop on {star}"

L["Your"] = "Your"
L["on YOU"] = "on YOU" -- Targeted spells, e.g. "frontal on YOU"
L["Not on you"] = "Not on you"
L["In"] = "In" -- Countdown: pushback in 3-2-1, soak in 3-2-1, etc.
L["On"] = "On" -- Positional: drop on {star} etc.

L["CC"] = "CC" -- Short for "crowd control"
L["Next"] = "Next"
L["Next on"] = "Next on" -- e.g. "next on {star}"
L["Danger"] = "Danger"
L["Slow"] = "Slow"
L["Stacks"] = "Stacks" -- Stacks of a (de)buff
L["DoT"] = "DoT"
L["Big DoT"] = "Big DoT"
L["Floor DoT"] = "FLoor DoT" -- DoT from standing in "fire" on the floor
L["Pull"] = "Pull"
L["Pull in"] = "Pull in" -- e.g. "pull in 3-2-1"
L["Push"] = "Push"
L["Push in"] = "Push in" -- e.g. "push in 3-2-1"
L["Pushback"] = "Pushback"
L["Frontal"] = "Frontal"
L["Frontals"] = "Frontals"
L["Frontal in"] = "Frontal in" -- e.g. "frontal in 3-2-1"
L["Knockback"] = "Knockback"
L["Knockback in"] = "Knockback in" -- e.g. "knockback in 3-2-1"
L["Raid damage"] = "Raid damage"
L["Raid damage in"] = "Raid damage in" -- e.g. "raid damage in 3-2-1"
L["Adds spawning"] = "Adds spawning"
L["New adds"] = "New adds"
L["Damage amp"] = "Damage amp"
L["Amp"] = "Amp" -- Short for "damage amp"
L["Amp in"] = "Amp in" -- e.g. "amp in 3-2-1"
L["inc."] = "inc." -- Short for "incoming"
L["Spawn adds"] = "Spawn adds"
L["Tank smash"] = "Tank smash" -- Just a generic phrase used for big AoE spells cast on tanks
L["Break Tether"] = "Break Tether" -- e.g. https://www.wowhead.com/spell=1226311/infusion-tether
L["Tethered"] = "Tethered"
L["Traps"] = "Traps" -- e.g. https://www.wowhead.com/spell=348456/flameclasp-trap
L["Drop trap"] = "Drop trap"
L["Orbs"] = "Orbs" -- e.g. https://www.wowhead.com/ptr-2/spell=1225626/soulfire-convergence
L["Bait orbs"] = "Bait orbs"
L["Lines"] = "Lines" -- e.g. https://www.wowhead.com/spell=1227276/soulfray-annihilation
L["Beams"] = "Beams" -- e.g. https://www.wowhead.com/spell=1234324/photon-blast
L["Beams in"] = "Beams in" -- e.g. "beams in 3-2-1"
L["Beam"] = "Beam"
L["Tank bomb"] = "Tank bomb" -- e.g. https://www.wowhead.com/spell=1214872/pyro-party-pack
L["Walls"] = "Walls" -- e.g. https://www.wowhead.com/spell=1237272/lair-weaving
L["Wave"] = "Wave" -- e.g. https://www.wowhead.com/spell=1227163/writhing-wave
L["Pass to"] = "Pass to" -- e.g. when passing https://www.wowhead.com/spell=1222232/devourers-ire from one player to the next
L["Receive from"] = "Receive from" -- same as above for e.g. Devourer's Ire
L["Play on"] = "Play on" -- For positional assignments, e.g. "play on {star}"
L["Circles"] = "Circles" -- e.g. circles around players that they should spread with
L["Shockwaves"] = "Shockwaves" -- e.g. https://www.wowhead.com/spell=1223517/entropic-conjunction
L["Safe"] = "Safe"
L["Safespot"] = "Safespot"
L["Hide"] = "Hide"
L["Hide soon"] = "Hide soon"
L["Flying"] = "Flying"
L["Pick up"] = "Pick up" -- e.g. "pick up front", "pick up orb", etc.

-- Soulbinder Naazindhri
L["Lash"] = "Lash" -- https://www.wowhead.com/ptr-2/spell=1237607/mystic-lash

-- Forgeweaver Araz
L["Focusing Iris"] = "Focusing Iris" -- https://www.wowhead.com/spell=1232412/focusing-iris
L["New Collector"] = "New Collector" -- https://www.wowhead.com/spell=1231720/invoke-collector
L["Obliteration"] = "Obliteration" -- https://www.wowhead.com/spell=1228218/arcane-obliteration

-- The Soul Hunters
L["The Hunt"] = "The Hunt" -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Hunt"] = "Hunt" -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Voidstep"] = "Voidstep" -- https://www.wowhead.com/ptr-2/spell=1227355/voidstep
L["Eye Beam"] = "Eye Beam" -- https://www.wowhead.com/spell=1218103/eye-beam
L["Fracture"] = "Fracture" -- https://www.wowhead.com/spell=1241833/fracture
L["Spirit Bomb"] = "Spirit Bomb" -- https://www.wowhead.com/spell=1242259/spirit-bomb
L["Sigil of Chains"] = "Sigil of Chains" -- https://www.wowhead.com/spell=1240891/sigil-of-chains
L["Frailty"] = "Frailty" -- https://www.wowhead.com/spell=1241917/frailty
L["Velaryn"] = "Velaryn" -- https://www.wowhead.com/npc=248404/velaryn-bloodwrath (likely the same in most languages)
L["Ilyssa"] = "Ilyssa" -- https://www.wowhead.com/npc=237662/ilyssa-darksorrow (likely the same in most languages)

-- Fractillus
L["Spawn wall"] = "Spawn wall"
L["Spawn on"] = "Spawn on" -- e.g. "spawn on {star}"
L["Break wall"] = "Break wall"
L["Break on"] = "Break on" -- e.g. "break on {star}"
L["Tank wall"] = "Tank wall" -- /say bubble for the tank before they spawn the 3 walls
L["Slam"] = "Slam" -- https://www.wowhead.com/ptr-2/spell=1233416/shockwave-slam
L["Safespot star"] = "Safespot star"
L["Safespot circle"] = "Safespot circle"
L["Safespot diamond"] = "Safespot diamond"
L["Safespot triangle"] = "Safespot triangle"
L["Safespot moon"] = "Safespot moon"
L["Safespot square"] = "Safespot square"
L["Safespot cross"] = "Safespot cross"
L["Safespot skull"] = "Safespot skull"

-- Nexus-King Salhadaar
L["Oath"] = "Oath" -- https://www.wowhead.com/spell=1224731/decree-oath-bound
L["New Oaths"] = "New Oaths"
L["Breath"] = "Breath" -- https://www.wowhead.com/spell=1227331/besiege
L["Self-Destruct"] = "Self-Destruct" -- https://www.wowhead.com/spell=1230302/self-destruct
L["Star breaks"] = "Star breaks" -- https://www.wowhead.com/spell=1226024/starkiller-swing
L["New stars"] = "New stars" -- https://www.wowhead.com/spell=1225316/galactic-smash
L["Blazes"] = "Blazes" -- https://www.wowhead.com/spell=1224864/behead
L["Spikes"] = "Spikes" -- https://www.wowhead.com/spell=1225645/twilight-spikes
L["Spirits"] = "Spirits" -- https://www.wowhead.com/spell=1238975/vengeful-oath
L["Massacre"] = "Massacre" -- https://www.wowhead.com/spell=1237106/twilight-massacre
L["Bait Mortar"] = "Bait Mortar" -- https://www.wowhead.com/spell=1232399/dread-mortar
L["Conquer"] = "Conquer" -- https://www.wowhead.com/spell=1224787/conquer
L["Vanquish"] = "Vanquish" -- https://www.wowhead.com/spell=1224812/vanquish
L["Maw"] = "Maw" -- https://www.wowhead.com/spell=1234529/cosmic-maw
L["Taunt Voidwing"] = "Taunt Voidwing" -- https://www.wowhead.com/spell=1242272/royal-voidwing

-- Dimensius
L["New soaks"] = "New soaks" -- https://www.wowhead.com/spell=1243690/shattered-space
L["Dodge rock"] = "Dodge rock" -- https://www.wowhead.com/spell=1238765/extinction
L["Winds"] = "Winds" -- https://www.wowhead.com/spell=1237319/gamma-burst
L["Shards"] = "Shards" -- https://www.wowhead.com/spell=1251619/starshard-nova
L["Binding"] = "Binding" -- https://www.wowhead.com/spell=1246541/null-binding
L["Nova"] = "Nova" -- https://www.wowhead.com/spell=1237695/stardust-nova
L["Stars spawn"] = "Stars spawn" -- https://www.wowhead.com/spell=1231716/extinguish-the-stars
L["Voidwarden"] = "Voidwarden" -- https://www.wowhead.com/npc=245705/voidwarden
L["Excess Mass"] = "Excess Mass" -- https://www.wowhead.com/spell=1228206/excess-mass
L["Airborne"] = "Airborne" -- https://www.wowhead.com/spell=1243609/airborne
L["Core"] = "Core" -- https://www.wowhead.com/spell=1246930/stellar-core
L["Reverse Gravity"] = "Reverse Gravity" -- https://www.wowhead.com/spell=1243577/reverse-gravity
L["Gravity"] = "Gravity" -- https://www.wowhead.com/spell=1234243/crushing-gravity and https://www.wowhead.com/spell=1234244/inverse-gravity
L["Mount in"] = "Mount in" -- e.g. "mount in 3-2-1" for intermission
L["Smash"] = "Smash" -- https://www.wowhead.com/spell=1230087/massive-smash
L["Collapse"] = "Collapse" -- https://www.wowhead.com/spell=1234263/cosmic-collapse

-- DO NOT EDIT BELOW THIS LINE
-- Add lowercase entries, for use in text-to-speech
local lowerL = {}

for k, v in pairs(L) do
    lowerL[k:lower()] = v:lower()
end

MergeTable(L, lowerL)