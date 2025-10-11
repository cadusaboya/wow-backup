local _, LUP = ...

local L = LUP.locales.zhTW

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
L["AuraUpdater"] = "WA更新器"
L["Liquid Anchors"] = "LiquidWA錨點"
L["LiquidWeakAuras"] = "LiquidWA數據庫"
L["Manaforge Omega"] = "法力熔爐"
L["MRT"] = "MRT" -- Method Raid Tools
L["Blizzard"] = "暴雪原生界面"

L["OK"] = "好的"
L["Confirm"] = "確認"
L["Cancel"] = "取消"
L["Reload"] = "Reload"

L["Settings"] = "設定"

L["General"] = "通用"
L["Language"] = "語言"
L["Applies to both AuraUpdater and the Manaforge Omega weakaura pack"] = "會應用於更新器本身和法力熔爐WA"
L["Hide minimap icon when up to date"] = "更新後隱藏小地圖圖標"
L["Hides the minimap icon when all your auras (and the addon itself) are up to date."] = "當所有WA（和更新器自身）都是最新版後隱藏小地圖圖標"
L["The font used in your Liquid Anchors may not support this language. Would you like to apply a font that does?"] = "你的Liquid錨點字體可能不支持該語言。要更換為適配的字體嗎？"
L["this overrides the font used in all your anchors."] = "這會覆蓋你錨點裡的所有字體。" -- Please start with lowercase letter
L["Override font in Liquid Anchors"] = "覆蓋Liquid錨點的字體"
L["Requires a reload."] = "需要/reload重載界面。"
L["Switching languages requires a reload."] = "切換語言需要/reload重載界面。"

L["Notifications"] = "通報"
L["Notify on ready check"] = "就位確認時通報"
L["If your addon or any of your auras are out of date, show a popup window on ready check."] = "就位確認時，如果你的插件或WA過期，會彈出視窗提醒。"

L["Nicknames"] = "暱稱"
L["Nickname"] = "暱稱"
L["Warning"] = "警告"
L["Your nickname should be unique within your group. If it's the same as someone else's nickname/character name, it may cause assignment issues."] = "你的暱稱應該是團隊裡唯一的。如果有人的暱稱或者角色名跟你的暱稱一樣，那分配會出現嚴重問題。"
L["Set a nickname for yourself that your group members can see."] = "設定一個團隊成員可見的暱稱。"
L["Nicknames show instead of character names in several places, such as WeakAuras, unit frames, and AuraUpdater."] = "暱稱會代替你的角色名在WA，單位框架，WA更新器裡顯示"
L["They can also be used in MRT assignments, or for MRT reminders."] = "暱稱也可以直接用在MRT戰術板和時間軸提醒裡"

L["Update"] = "更新"
L["Aura check"] = "檢查WA"
L["Other check"] = "檢查其他"

L["MRT note"] = "MRT戰術板"
L["Ignore list"] = "屏蔽清單"
L["RCLC"] = "RCLoot插件" -- RC Loot Council

L["%d version(s)"] = "過期了%d個版本" -- e.g. "5 version(s) behind"
L["%s is %d version(s) behind"] = "%s已經過期了%d個版本"
L["%s is up to date"] = "%s已經是最新版了"
L["%s is not up to date"] = "%s不是最新版"
L["Your addon/auras are outdated!"] = "你的插件/光環過期了！"
L["Don't show again"] = "不再提醒"
L["No data received"] = "沒有收到任何數據"
L["No group members on ignore"] = "沒有團隊成員被屏蔽"
L["Players on ignore"] = "被屏蔽的玩家" -- e.g. "Players on ignore: Bart"
L["MRT note is the same as yours"] = "MRT戰術板跟你的相同" -- For MRT notes. Please keep the lower-case letter at the start.
L["MRT note is different from yours"] = "MRT戰術板跟你的不同"
L["You must update AuraUpdater before this version is available to you."] = "你必須更新WA更新器才能更新此版本。"
L["Update addon!"] = "更新插件！"
L["Player is offline"] = "玩家離線"
L["All auras up to date!"] = "所有光環都是最新版！"

-- WeakAuras
L["Phase 1"] = "P1"
L["Phase 2"] = "P2"
L["Phase 3"] = "P3"
L["Phase 4"] = "P4"
L["Phase 5"] = "P5"

L["Intermission"] = "轉階段"
L["Intermission 1"] = "轉階段 1"
L["Intermission 2"] = "轉階段 2"
L["Intermission 3"] = "轉階段 3"

L["Marker"] = "標記"
L["Star"] = "星星"
L["Circle"] = "大餅"
L["Diamond"] = "紫菱"
L["Triangle"] = "三角"
L["Moon"] = "月亮"
L["Square"] = "方塊"
L["Cross"] = "紅叉"
L["Skull"] = "骷髏"

L["Melee"] = "近戰"
L["Ranged"] = "遠程"
L["DPS"] = "DPS"
L["Tank"] = "坦克"
L["Healer"] = "治療"

L["Left"] = "左"
L["Front left"] = "左前"
L["Front"] = "前"
L["Front right"] = "右前"
L["Right"] = "右"
L["Back right"] = "右後"
L["Back"] = "後"
L["Back left"] = "左後"
L["Middle"] = "中間"
L["Top"] = "上"
L["Bottom"] = "下"

L["Ready"] = "就緒"
L["Dead"] = "死亡"
L["Immune"] = "免疫"
L["Stunned"] = "昏迷"
L["Rooted"] = "定身"
L["Slowed"] = "減速"
L["Pacified"] = "平靜"

L["Taunt"] = "嘲諷"
L["Taunt boss"] = "嘲諷Boss"
L["Move boss"] = "移動Boss"

L["Soak"] = "分攤"
L["Don't soak"] = "不要分攤"
L["Soak frontal"] = "分攤頭前"
L["Group soak"] = "大團分攤"
L["Soak left"] = "撞左邊"
L["Soak middle"] = "撞中間"
L["Soak right"] = "撞右邊"
L["Soak vuln"] = "被易傷"
L["Vuln"] = "易傷" -- Short for "vulnerability"

L["Absorb"] = "吸收盾"
L["Heal absorb"] = "治療吸收盾"
L["Boss absorb"] = "首領護盾"

L["Macro pressed"] = "按宏了"
L["Macro not pressed"] = "沒按宏"

L["Bait"] = "引"
L["Break"] = "打破" -- e.g. "break chains"
L["Pre-spread"] = "提前分散"
L["Spread"] = "分散"
L["Run away"] = "快跑"
L["Go far"] = "遠離"
L["Wait"] = "等"
L["Stack"] = "集合"
L["Move"] = "移動"
L["Move in"] = "移動倒數" -- e.g. "move in 3-2-1"
L["Dodge"] = "躲"
L["Dodges"] = "躲"
L["Dispel"] = "驅散"
L["Spawn"] = "出現"
L["Break"] = "打破"
L["Drop"] = "放"
L["Drop on"] = "放在" -- e.g. "drop on {star}"

L["Your"] = "你的"
L["on YOU"] = "點你" -- Targeted spells, e.g. "frontal on YOU"
L["Not on you"] = "沒點你"
L["In"] = "倒數" -- Countdown: pushback in 3-2-1, soak in 3-2-1, etc.
L["On"] = "在" -- Positional: drop on {star} etc.

L["CC"] = "群控" -- Short for "crowd control"
L["Next"] = "下一個"
L["Next on"] = "下一個在" -- e.g. "next on {star}"
L["Danger"] = "危險"
L["Slow"] = "減速"
L["Stacks"] = "層" -- Stacks of a (de)buff
L["DoT"] = "DoT"
L["Big DoT"] = "巨疼DoT"
L["Floor DoT"] = "地板DoT" -- DoT from standing in "fire" on the floor
L["Pull"] = "拉人"
L["Pull in"] = "拉人倒數" -- e.g. "pull in 3-2-1"
L["Push"] = "推人"
L["Push in"] = "推人倒數" -- e.g. "push in 3-2-1"
L["Pushback"] = "擊退"
L["Frontal"] = "頭前"
L["Frontals"] = "頭前"
L["Frontal in"] = "頭前倒數" -- e.g. "frontal in 3-2-1"
L["Knockback"] = "擊飛"
L["Knockback in"] = "擊飛倒數" -- e.g. "knockback in 3-2-1"
L["Raid damage"] = "全團AoE"
L["Raid damage in"] = "全團AoE倒數" -- e.g. "raid damage in 3-2-1"
L["Adds spawning"] = "小怪出現中"
L["New adds"] = "新小怪"
L["Damage amp"] = "傷害增幅"
L["Amp"] = "增幅" -- Short for "damage amp"
L["Amp in"] = "傷害增幅倒數" -- e.g. "amp in 3-2-1"
L["inc."] = "要來了" -- Short for "incoming"
L["Spawn adds"] = "刷新小怪"
L["Tank smash"] = "坦克猛擊" -- Just a generic phrase used for big AoE spells cast on tanks
L["Break Tether"] = "拉斷束縛" -- e.g. https://www.wowhead.com/spell=1226311/infusion-tether
L["Tethered"] = "被束縛"
L["Traps"] = "陷阱" -- e.g. https://www.wowhead.com/spell=348456/flameclasp-trap
L["Drop trap"] = "放陷阱"
L["Orbs"] = "寶珠" -- e.g. https://www.wowhead.com/ptr-2/spell=1225626/soulfire-convergence
L["Bait orbs"] = "引寶珠"
L["Lines"] = "射線" -- e.g. https://www.wowhead.com/spell=1227276/soulfray-annihilation
L["Beams"] = "射線" -- e.g. https://www.wowhead.com/spell=1234324/photon-blast
L["Beams in"] = "射線倒數" -- e.g. "beams in 3-2-1"
L["Beam"] = "射線"
L["Tank bomb"] = "坦克炸彈" -- e.g. https://www.wowhead.com/spell=1214872/pyro-party-pack
L["Walls"] = "牆" -- e.g. https://www.wowhead.com/spell=1237272/lair-weaving
L["Wave"] = "波" -- e.g. https://www.wowhead.com/spell=1227163/writhing-wave
L["Pass to"] = "傳給" -- e.g. when passing https://www.wowhead.com/spell=1222232/devourers-ire from one player to the next
L["Receive from"] = "接棒" -- same as above for e.g. Devourer's Ire
L["Play on"] = "去" -- For positional assignments, e.g. "play on {star}"
L["Circles"] = "圓圈" -- e.g. circles around players that they should spread with
L["Shockwaves"] = "震盪波" -- e.g. https://www.wowhead.com/spell=1223517/entropic-conjunction
L["Safe"] = "安全"
L["Safespot"] = "安全點"
L["Hide"] = "快躲"
L["Hide soon"] = "準備躲"
L["Flying"] = "飛行中"
L["Pick up"] = "撿" -- e.g. "pick up front", "pick up orb", etc.

-- Soulbinder Naazindhri
L["Lash"] = "鞭笞" -- https://www.wowhead.com/ptr-2/spell=1237607/mystic-lash

-- Forgeweaver Araz
L["Focusing Iris"] = "聚焦之虹" -- https://www.wowhead.com/spell=1232412/focusing-iris
L["New Collector"] = "新收集者" -- https://www.wowhead.com/spell=1231720/invoke-collector
L["Obliteration"] = "奧術抹消" -- https://www.wowhead.com/spell=1228218/arcane-obliteration

-- The Soul Hunters
L["The Hunt"] = "惡魔追擊" -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Hunt"] = "惡魔追擊" -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Voidstep"] = "虛空瞬步" -- https://www.wowhead.com/ptr-2/spell=1227355/voidstep
L["Eye Beam"] = "眼稜" -- https://www.wowhead.com/spell=1218103/eye-beam
L["Fracture"] = "破裂" -- https://www.wowhead.com/spell=1241833/fracture
L["Spirit Bomb"] = "幽魂炸彈" -- https://www.wowhead.com/spell=1242259/spirit-bomb
L["Sigil of Chains"] = "鎖鏈咒符" -- https://www.wowhead.com/spell=1240891/sigil-of-chains
L["Frailty"] = "脆弱" -- https://www.wowhead.com/spell=1241917/frailty
L["Velaryn"] = "維拉瑞安" -- https://www.wowhead.com/npc=248404/velaryn-bloodwrath (likely the same in most languages)
L["Ilyssa"] = "伊莉薩" -- https://www.wowhead.com/npc=237662/ilyssa-darksorrow (likely the same in most languages)

-- Fractillus
L["Spawn wall"] = "放牆"
L["Spawn on"] = "放牆 - " -- e.g. "spawn on {star}"
L["Break wall"] = "破牆"
L["Break on"] = "破牆 - " -- e.g. "break on {star}"
L["Tank wall"] = "坦克放牆"
L["Slam"] = "震盪波" -- https://www.wowhead.com/ptr-2/spell=1233416/shockwave-slam
L["Safespot star"] = "安全點星星"
L["Safespot circle"] = "安全點大餅"
L["Safespot diamond"] = "安全點紫菱"
L["Safespot triangle"] = "安全點三角"
L["Safespot moon"] = "安全點月亮"
L["Safespot square"] = "安全點方塊"
L["Safespot cross"] = "安全點紅叉"
L["Safespot skull"] = "安全點骷髏"

-- Nexus-King Salhadaar
L["Oath"] = "誓言" -- https://www.wowhead.com/spell=1224731/decree-oath-bound
L["New Oaths"] = "新誓言"
L["Breath"] = "吐息" -- https://www.wowhead.com/spell=1227331/besiege
L["Self-Destruct"] = "自毀" -- https://www.wowhead.com/spell=1230302/self-destruct
L["Star breaks"] = "殲星斬" -- https://www.wowhead.com/spell=1226024/starkiller-swing
L["New stars"] = "新星體" -- https://www.wowhead.com/spell=1225316/galactic-smash
L["Blazes"] = "躲線" -- https://www.wowhead.com/spell=1224864/behead
L["Spikes"] = "尖刺" -- https://www.wowhead.com/spell=1225645/twilight-spikes
L["Spirits"] = "看靈魂" -- https://www.wowhead.com/spell=1238975/vengeful-oath
L["Massacre"] = "屠戮" -- https://www.wowhead.com/spell=1237106/twilight-massacre
L["Bait Mortar"] = "引砲擊" -- https://www.wowhead.com/spell=1232399/dread-mortar
L["Conquer"] = "征服" -- https://www.wowhead.com/spell=1224787/conquer
L["Vanquish"] = "主宰" -- https://www.wowhead.com/spell=1224812/vanquish
L["Maw"] = "宇宙之喉" -- https://www.wowhead.com/spell=1234529/cosmic-maw
L["Taunt Voidwing"] = "嘲諷 虛空之翼" -- https://www.wowhead.com/spell=1242272/royal-voidwing

-- Dimensius
L["New soaks"] = "新吸球" -- https://www.wowhead.com/spell=1243690/shattered-space
L["Dodge rock"] = "躲吐息" -- https://www.wowhead.com/spell=1238765/extinction
L["Winds"] = "推人" -- https://www.wowhead.com/spell=1237319/gamma-burst
L["Shards"] = "碎片" -- https://www.wowhead.com/spell=1251619/starshard-nova
L["Binding"] = "束縛" -- https://www.wowhead.com/spell=1246541/null-binding
L["Nova"] = "新星" -- https://www.wowhead.com/spell=1237695/stardust-nova
L["Stars spawn"] = "星體出現" -- https://www.wowhead.com/spell=1231716/extinguish-the-stars
L["Voidwarden"] = "虛空守衛" -- https://www.wowhead.com/npc=245705/voidwarden
L["Excess Mass"] = "過量物質" -- https://www.wowhead.com/spell=1228206/excess-mass
L["Airborne"] = "浮空" -- https://www.wowhead.com/spell=1243609/airborne
L["Core"] = "星辰之核" -- https://www.wowhead.com/spell=1246930/stellar-core
L["Reverse Gravity"] = "引力倒轉" -- https://www.wowhead.com/spell=1243577/reverse-gravity
L["Gravity"] = "引力" -- https://www.wowhead.com/spell=1234243/crushing-gravity and https://www.wowhead.com/spell=1234244/inverse-gravity
L["Mount in"] = "上坐騎倒數" -- e.g. "mount in 3-2-1" for intermission
L["Smash"] = "千鈞猛擊" -- https://www.wowhead.com/spell=1230087/massive-smash
L["Collapse"] = "寰宇崩塌" -- https://www.wowhead.com/spell=1234263/cosmic-collapse


-- DO NOT EDIT BELOW THIS LINE
-- Add lowercase entries, for use in text-to-speech
local lowerL = {}

for k, v in pairs(L) do
    lowerL[k:lower()] = v:lower()
end

MergeTable(L, lowerL)