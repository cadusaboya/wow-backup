local _, LUP = ...

local L = LUP.locales.frFR

-- INSTRUCTIONS
-- For each phase, replace the nil (on the right-hand side) by the translation of the phrase on the left
-- Ideally, the translated phrases are not much longer than the English one, lest they would be too large for the weakaura
-- If a phrase should not be translated, or should be the same as in English, please still replace the nil
-- Please respect the capitalization where possible, e.g. for "on YOU"

L["Phase 1"] = nil
L["Phase 2"] = nil
L["Phase 3"] = nil
L["Phase 4"] = nil
L["Phase 5"] = nil

L["Intermission"] = nil
L["Intermission 1"] = nil
L["Intermission 2"] = nil
L["Intermission 3"] = nil

L["Marker"] = nil
L["Star"] = nil
L["Circle"] = nil
L["Diamond"] = nil
L["Triangle"] = nil
L["Moon"] = nil
L["Square"] = nil
L["Cross"] = nil
L["Skull"] = nil

L["Melee"] = nil
L["Ranged"] = nil
L["DPS"] = nil
L["Tank"] = nil
L["Healer"] = nil

L["Left"] = nil
L["Front left"] = nil
L["Front"] = nil
L["Front right"] = nil
L["Right"] = nil
L["Back right"] = nil
L["Back"] = nil
L["Back left"] = nil
L["Middle"] = nil
L["Top"] = nil
L["Bottom"] = nil

L["Ready"] = nil
L["Dead"] = nil
L["Immune"] = nil
L["Stunned"] = nil
L["Rooted"] = nil
L["Slowed"] = nil
L["Pacified"] = nil

L["Taunt"] = nil
L["Taunt boss"] = nil
L["Move boss"] = nil

L["Soak"] = nil
L["Don't soak"] = nil
L["Soak frontal"] = nil
L["Group soak"] = nil
L["Soak left"] = nil
L["Soak middle"] = nil
L["Soak right"] = nil
L["Soak vuln"] = nil
L["Vuln"] = nil -- Short for "vulnerability"

L["Absorb"] = nil
L["Heal absorb"] = nil
L["Boss absorb"] = nil

L["Macro pressed"] = nil
L["Macro not pressed"] = nil

L["Bait"] = nil
L["Break"] = nil -- e.g. "break chains"
L["Pre-spread"] = nil
L["Spread"] = nil
L["Run away"] = nil
L["Go far"] = nil
L["Wait"] = nil
L["Stack"] = nil
L["Move"] = nil
L["Move in"] = nil -- e.g. "move in 3-2-1"
L["Dodge"] = nil
L["Dodges"] = nil
L["Dispel"] = nil
L["Spawn"] = nil
L["Break"] = nil
L["Drop"] = nil
L["Drop on"] = nil -- e.g. "drop on {star}"

L["Your"] = nil
L["on YOU"] = nil -- Targeted spells, e.g. "frontal on YOU"
L["Not on you"] = nil
L["In"] = nil -- Countdown: pushback in 3-2-1, soak in 3-2-1, etc.
L["On"] = nil -- Positional: drop on {star} etc.

L["CC"] = nil -- Short for "crowd control"
L["Next"] = nil
L["Next on"] = nil -- e.g. "next on {star}"
L["Danger"] = nil
L["Slow"] = nil
L["Stacks"] = nil -- Stacks of a (de)buff
L["DoT"] = nil
L["Big DoT"] = nil
L["Floor DoT"] = nil -- DoT from standing in "fire" on the floor
L["Pull"] = nil
L["Pull in"] = nil -- e.g. "pull in 3-2-1"
L["Push"] = nil
L["Push in"] = nil -- e.g. "push in 3-2-1"
L["Pushback"] = nil
L["Frontal"] = nil
L["Frontals"] = nil
L["Frontal in"] = nil -- e.g. "frontal in 3-2-1"
L["Knockback"] = nil
L["Knockback in"] = nil -- e.g. "knockback in 3-2-1"
L["Raid damage"] = nil
L["Raid damage in"] = nil -- e.g. "raid damage in 3-2-1"
L["Adds spawning"] = nil
L["New adds"] = nil
L["Damage amp"] = nil
L["Amp"] = nil -- Short for "damage amp"
L["Amp in"] = nil -- e.g. "amp in 3-2-1"
L["inc."] = nil -- Short for "incoming"
L["Spawn adds"] = nil
L["Tank smash"] = nil -- Just a generic phrase used for big AoE spells cast on tanks
L["Break Tether"] = nil -- e.g. https://www.wowhead.com/spell=1226311/infusion-tether
L["Tethered"] = nil
L["Traps"] = nil -- e.g. https://www.wowhead.com/spell=348456/flameclasp-trap
L["Drop trap"] = nil
L["Orbs"] = nil -- e.g. https://www.wowhead.com/ptr-2/spell=1225626/soulfire-convergence
L["Bait orbs"] = nil
L["Lines"] = nil -- e.g. https://www.wowhead.com/spell=1227276/soulfray-annihilation
L["Beams"] = nil -- e.g. https://www.wowhead.com/spell=1234324/photon-blast
L["Beams in"] = nil -- e.g. "beams in 3-2-1"
L["Beam"] = nil
L["Tank bomb"] = nil -- e.g. https://www.wowhead.com/spell=1214872/pyro-party-pack
L["Walls"] = nil -- e.g. https://www.wowhead.com/spell=1237272/lair-weaving
L["Wave"] = nil -- e.g. https://www.wowhead.com/spell=1227163/writhing-wave
L["Pass to"] = nil -- e.g. when passing https://www.wowhead.com/spell=1222232/devourers-ire from one player to the next
L["Receive from"] = nil -- same as above for e.g. Devourer's Ire
L["Play on"] = nil -- For positional assignments, e.g. "play on {star}"
L["Circles"] = nil -- e.g. circles around players that they should spread with
L["Shockwaves"] = nil -- e.g. https://www.wowhead.com/spell=1223517/entropic-conjunction
L["Safe"] = nil
L["Safespot"] = nil
L["Hide"] = nil
L["Hide soon"] = nil
L["Flying"] = nil
L["Pick up"] = nil -- e.g. "pick up front", "pick up orb", etc.

-- Soulbinder Naazindhri
L["Lash"] = nil -- https://www.wowhead.com/ptr-2/spell=1237607/mystic-lash

-- Forgeweaver Araz
L["Focusing Iris"] = nil -- https://www.wowhead.com/spell=1232412/focusing-iris
L["New Collector"] = nil -- https://www.wowhead.com/spell=1231720/invoke-collector
L["Obliteration"] = nil -- https://www.wowhead.com/spell=1228218/arcane-obliteration

-- The Soul Hunters
L["The Hunt"] = nil -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Hunt"] = nil -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Voidstep"] = nil -- https://www.wowhead.com/ptr-2/spell=1227355/voidstep
L["Eye Beam"] = nil -- https://www.wowhead.com/spell=1218103/eye-beam
L["Fracture"] = nil -- https://www.wowhead.com/spell=1241833/fracture
L["Spirit Bomb"] = nil -- https://www.wowhead.com/spell=1242259/spirit-bomb
L["Sigil of Chains"] = nil -- https://www.wowhead.com/spell=1240891/sigil-of-chains
L["Frailty"] = nil -- https://www.wowhead.com/spell=1241917/frailty
L["Velaryn"] = nil -- https://www.wowhead.com/npc=248404/velaryn-bloodwrath (likely the same in most languages)
L["Ilyssa"] = nil -- https://www.wowhead.com/npc=237662/ilyssa-darksorrow (likely the same in most languages)

-- Fractillus
L["Spawn wall"] = nil
L["Spawn on"] = nil -- e.g. "spawn on {star}"
L["Break wall"] = nil
L["Break on"] = nil -- e.g. "break on {star}"
L["Tank wall"] = nil -- /say bubble for the tank before they spawn the 3 walls
L["Slam"] = nil -- https://www.wowhead.com/ptr-2/spell=1233416/shockwave-slam
L["Safespot star"] = nil
L["Safespot circle"] = nil
L["Safespot diamond"] = nil
L["Safespot triangle"] = nil
L["Safespot moon"] = nil
L["Safespot square"] = nil
L["Safespot cross"] = nil
L["Safespot skull"] = nil

-- Nexus-King Salhadaar
L["Oath"] = nil -- https://www.wowhead.com/spell=1224731/decree-oath-bound
L["New Oaths"] = nil
L["Breath"] = nil -- https://www.wowhead.com/spell=1227331/besiege
L["Self-Destruct"] = nil -- https://www.wowhead.com/spell=1230302/self-destruct
L["Star breaks"] = nil -- https://www.wowhead.com/spell=1226024/starkiller-swing
L["New stars"] = nil -- https://www.wowhead.com/spell=1225316/galactic-smash
L["Blazes"] = nil -- https://www.wowhead.com/spell=1224864/behead
L["Spikes"] = nil -- https://www.wowhead.com/spell=1225645/twilight-spikes
L["Spirits"] = nil -- https://www.wowhead.com/spell=1238975/vengeful-oath
L["Massacre"] = nil -- https://www.wowhead.com/spell=1237106/twilight-massacre
L["Bait Mortar"] = nil -- https://www.wowhead.com/spell=1232399/dread-mortar
L["Conquer"] = nil -- https://www.wowhead.com/spell=1224787/conquer
L["Vanquish"] = nil -- https://www.wowhead.com/spell=1224812/vanquish
L["Maw"] = nil -- https://www.wowhead.com/spell=1234529/cosmic-maw
L["Taunt Voidwing"] = nil -- https://www.wowhead.com/spell=1242272/royal-voidwing

-- Dimensius
L["New soaks"] = nil -- https://www.wowhead.com/spell=1243690/shattered-space
L["Dodge rock"] = nil -- https://www.wowhead.com/spell=1238765/extinction
L["Winds"] = nil -- https://www.wowhead.com/spell=1237319/gamma-burst
L["Shards"] = nil -- https://www.wowhead.com/spell=1251619/starshard-nova
L["Binding"] = nil -- https://www.wowhead.com/spell=1246541/null-binding
L["Nova"] = nil -- https://www.wowhead.com/spell=1237695/stardust-nova
L["Stars spawn"] = nil -- https://www.wowhead.com/spell=1231716/extinguish-the-stars
L["Voidwarden"] = nil -- https://www.wowhead.com/npc=245705/voidwarden
L["Excess Mass"] = nil -- https://www.wowhead.com/spell=1228206/excess-mass
L["Airborne"] = nil -- https://www.wowhead.com/spell=1243609/airborne
L["Core"] = nil -- https://www.wowhead.com/spell=1246930/stellar-core
L["Reverse Gravity"] = nil -- https://www.wowhead.com/spell=1243577/reverse-gravity
L["Gravity"] = nil -- https://www.wowhead.com/spell=1234243/crushing-gravity and https://www.wowhead.com/spell=1234244/inverse-gravity
L["Mount in"] = nil -- e.g. "mount in 3-2-1" for intermission
L["Smash"] = nil -- https://www.wowhead.com/spell=1230087/massive-smash
L["Collapse"] = nil -- https://www.wowhead.com/spell=1234263/cosmic-collapse

-- DO NOT EDIT BELOW THIS LINE
-- Add lowercase entries, for use in text-to-speech
local lowerL = {}

for k, v in pairs(L) do
    lowerL[k:lower()] = v:lower()
end

MergeTable(L, lowerL)