local _, LUP = ...

local L = LUP.locales.zhCN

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
L["Liquid Anchors"] = "LiquidWA锚点"
L["LiquidWeakAuras"] = "LiquidWA数据库"
L["Manaforge Omega"] = "法力熔炉"
L["MRT"] = "MRT" -- Method Raid Tools
L["Blizzard"] = "暴雪原生界面"

L["OK"] = "好的"
L["Confirm"] = "确认"
L["Cancel"] = "取消"
L["Reload"] = "Reload"

L["Settings"] = "设置"

L["General"] = "通用"
L["Language"] = "语言"
L["Applies to both AuraUpdater and the Manaforge Omega weakaura pack"] = "会应用于更新器本身和法力熔炉WA"
L["Hide minimap icon when up to date"] = "更新后隐藏小地图图标"
L["Hides the minimap icon when all your auras (and the addon itself) are up to date."] = "当所有WA（和更新器自身）都是最新版后隐藏小地图图标"
L["The font used in your Liquid Anchors may not support this language. Would you like to apply a font that does?"] = "你Liquid锚点的字体可能不支持该语言。要更换为适配的字体吗？"
L["this overrides the font used in all your anchors."] = "这会覆盖你锚点里的所有字体。" -- Please start with lowercase letter
L["Override font in Liquid Anchors"] = "覆盖Liquid锚点的字体"
L["Requires a reload."] = "需要/reload重载界面。"
L["Switching languages requires a reload."] = "切换语言需要/reload重载界面。"

L["Notifications"] = "通报"
L["Notify on ready check"] = "就位确认时通报"
L["If your addon or any of your auras are out of date, show a popup window on ready check."] = "就位确认时，如果你的插件或WA过期，会弹出窗口提醒。"

L["Nicknames"] = "昵称"
L["Nickname"] = "昵称"
L["Warning"] = "警告"
L["Your nickname should be unique within your group. If it's the same as someone else's nickname/character name, it may cause assignment issues."] = "你的昵称应该是团队里唯一的。如果有人的昵称或者角色名跟你的昵称一样，那分配会出现严重问题。"
L["Set a nickname for yourself that your group members can see."] = "设置一个团队成员可见的昵称。"
L["Nicknames show instead of character names in several places, such as WeakAuras, unit frames, and AuraUpdater."] = "昵称会代替你的角色名在WA，单位框架，WA更新器里显示"
L["They can also be used in MRT assignments, or for MRT reminders."] = "昵称也可以直接用在MRT战术板和时间轴提醒里"

L["Update"] = "更新"
L["Aura check"] = "检查WA"
L["Other check"] = "检查其他"

L["MRT note"] = "MRT战术板"
L["Ignore list"] = "屏蔽列表"
L["RCLC"] = "RCLoot插件" -- RC Loot Council

L["%d version(s)"] = "过期了%d个版本" -- e.g. "5 version(s) behind"
L["%s is %d version(s) behind"] = "%s已经过期了%d个版本"
L["%s is up to date"] = "%s已经是最新版了"
L["%s is not up to date"] = "%s不是最新版"
L["Your addon/auras are outdated!"] = "你的插件/光环过期了！"
L["Don't show again"] = "不再提醒"
L["No data received"] = "没有收到任何数据"
L["No group members on ignore"] = "没有团队成员被屏蔽"
L["Players on ignore"] = "被屏蔽的玩家" -- e.g. "Players on ignore: Bart"
L["MRT note is the same as yours"] = "MRT战术板跟你的相同" -- For MRT notes. Please keep the lower-case letter at the start.
L["MRT note is different from yours"] = "MRT战术板跟你不同"
L["You must update AuraUpdater before this version is available to you."] = "你必须更新WA更新器才能更新此版本。"
L["Update addon!"] = "更新插件！"
L["Player is offline"] = "玩家离线"
L["All auras up to date!"] = "所有光环都是最新版！"

-- WeakAuras
L["Phase 1"] = "P1"
L["Phase 2"] = "P2"
L["Phase 3"] = "P3"
L["Phase 4"] = "P4"
L["Phase 5"] = "P5"

L["Intermission"] = "转阶段"
L["Intermission 1"] = "转阶段 1"
L["Intermission 2"] = "转阶段 2"
L["Intermission 3"] = "转阶段 3"

L["Marker"] = "标记"
L["Star"] = "星星"
L["Circle"] = "大饼"
L["Diamond"] = "紫菱"
L["Triangle"] = "三角"
L["Moon"] = "月亮"
L["Square"] = "方块"
L["Cross"] = "红叉"
L["Skull"] = "骷髅"

L["Melee"] = "近战"
L["Ranged"] = "远程"
L["DPS"] = "DPS"
L["Tank"] = "坦克"
L["Healer"] = "治疗"

L["Left"] = "左"
L["Front left"] = "左前"
L["Front"] = "前"
L["Front right"] = "右前"
L["Right"] = "右"
L["Back right"] = "右后"
L["Back"] = "后"
L["Back left"] = "左后"
L["Middle"] = "中间"
L["Top"] = "上"
L["Bottom"] = "下"

L["Ready"] = "就绪"
L["Dead"] = "死亡"
L["Immune"] = "免疫"
L["Stunned"] = "昏迷"
L["Rooted"] = "定身"
L["Slowed"] = "减速"
L["Pacified"] = "平静"

L["Taunt"] = "嘲讽"
L["Taunt boss"] = "嘲讽Boss"
L["Move boss"] = "移动Boss"

L["Soak"] = "分摊"
L["Don't soak"] = "不要分摊"
L["Soak frontal"] = "分摊头前"
L["Group soak"] = "大团分摊"
L["Soak left"] = "撞左边"
L["Soak middle"] = "撞中间"
L["Soak right"] = "撞右边"
L["Soak vuln"] = "被易伤"
L["Vuln"] = "易伤" -- Short for "vulnerability"

L["Absorb"] = "吸收盾"
L["Heal absorb"] = "治疗吸收盾"
L["Boss absorb"] = "首领护盾"

L["Macro pressed"] = "按宏了"
L["Macro not pressed"] = "没按宏"

L["Bait"] = "引"
L["Break"] = "打破" -- e.g. "break chains"
L["Pre-spread"] = "提前分散"
L["Spread"] = "分散"
L["Run away"] = "快跑"
L["Go far"] = "远离"
L["Wait"] = "等"
L["Stack"] = "集合"
L["Move"] = "移动"
L["Move in"] = "移动倒计时" -- e.g. "move in 3-2-1"
L["Dodge"] = "躲"
L["Dodges"] = "躲"
L["Dispel"] = "驱散"
L["Spawn"] = "出现"
L["Break"] = "打破"
L["Drop"] = "放"
L["Drop on"] = "放在" -- e.g. "drop on {star}"

L["Your"] = "你的"
L["on YOU"] = "点你" -- Targeted spells, e.g. "frontal on YOU"
L["Not on you"] = "没点你"
L["In"] = "倒计时" -- Countdown: pushback in 3-2-1, soak in 3-2-1, etc.
L["On"] = "在" -- Positional: drop on {star} etc.

L["CC"] = "群控" -- Short for "crowd control"
L["Next"] = "下一个"
L["Next on"] = "下一个在" -- e.g. "next on {star}"
L["Danger"] = "危险"
L["Slow"] = "减速"
L["Stacks"] = "层" -- Stacks of a (de)buff
L["DoT"] = "DoT"
L["Big DoT"] = "巨疼DoT"
L["Floor DoT"] = "地板DoT" -- DoT from standing in "fire" on the floor
L["Pull"] = "拉人"
L["Pull in"] = "拉人倒计时" -- e.g. "pull in 3-2-1"
L["Push"] = "推人"
L["Push in"] = "推人倒计时" -- e.g. "push in 3-2-1"
L["Pushback"] = "击退"
L["Frontal"] = "头前"
L["Frontals"] = "头前"
L["Frontal in"] = "头前倒计时" -- e.g. "frontal in 3-2-1"
L["Knockback"] = "击飞"
L["Knockback in"] = "击飞倒计时" -- e.g. "knockback in 3-2-1"
L["Raid damage"] = "全团AoE"
L["Raid damage in"] = "全团AoE倒计时" -- e.g. "raid damage in 3-2-1"
L["Adds spawning"] = "小怪出现中"
L["New adds"] = "新小怪"
L["Damage amp"] = "伤害增幅"
L["Amp"] = "增幅" -- Short for "damage amp"
L["Amp in"] = "伤害增幅倒计时" -- e.g. "amp in 3-2-1"
L["inc."] = "要来了" -- Short for "incoming"
L["Spawn adds"] = "刷新小怪"
L["Tank smash"] = "坦克猛击" -- Just a generic phrase used for big AoE spells cast on tanks
L["Break Tether"] = "拉断束缚" -- e.g. https://www.wowhead.com/spell=1226311/infusion-tether
L["Tethered"] = "被束缚"
L["Traps"] = "陷阱" -- e.g. https://www.wowhead.com/spell=348456/flameclasp-trap
L["Drop trap"] = "放陷阱"
L["Orbs"] = "宝珠" -- e.g. https://www.wowhead.com/ptr-2/spell=1225626/soulfire-convergence
L["Bait orbs"] = "引宝珠"
L["Lines"] = "射线" -- e.g. https://www.wowhead.com/spell=1227276/soulfray-annihilation
L["Beams"] = "射线" -- e.g. https://www.wowhead.com/spell=1234324/photon-blast
L["Beams in"] = "射线倒计时" -- e.g. "beams in 3-2-1"
L["Beam"] = "射线"
L["Tank bomb"] = "坦克炸弹" -- e.g. https://www.wowhead.com/spell=1214872/pyro-party-pack
L["Walls"] = "墙" -- e.g. https://www.wowhead.com/spell=1237272/lair-weaving
L["Wave"] = "波" -- e.g. https://www.wowhead.com/spell=1227163/writhing-wave
L["Pass to"] = "传给" -- e.g. when passing https://www.wowhead.com/spell=1222232/devourers-ire from one player to the next
L["Receive from"] = "接棒" -- same as above for e.g. Devourer's Ire
L["Play on"] = "去" -- For positional assignments, e.g. "play on {star}"
L["Circles"] = "圆圈" -- e.g. circles around players that they should spread with
L["Shockwaves"] = "震荡波" -- e.g. https://www.wowhead.com/spell=1223517/entropic-conjunction
L["Safe"] = "安全"
L["Safespot"] = "安全点"
L["Hide"] = "快躲"
L["Hide soon"] = "准备躲"
L["Flying"] = "飞行中"
L["Pick up"] = "捡" -- e.g. "pick up front", "pick up orb", etc.

-- Soulbinder Naazindhri
L["Lash"] = "鞭笞" -- https://www.wowhead.com/ptr-2/spell=1237607/mystic-lash

-- Forgeweaver Araz
L["Focusing Iris"] = "聚焦之虹" -- https://www.wowhead.com/spell=1232412/focusing-iris
L["New Collector"] = "新收集者" -- https://www.wowhead.com/spell=1231720/invoke-collector
L["Obliteration"] = "奥术抹消" -- https://www.wowhead.com/spell=1228218/arcane-obliteration

-- The Soul Hunters
L["The Hunt"] = "恶魔追击" -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Hunt"] = "恶魔追击" -- https://www.wowhead.com/ptr-2/spell=1227847/the-hunt
L["Voidstep"] = "虚空瞬步" -- https://www.wowhead.com/ptr-2/spell=1227355/voidstep
L["Eye Beam"] = "眼棱" -- https://www.wowhead.com/spell=1218103/eye-beam
L["Fracture"] = "破裂" -- https://www.wowhead.com/spell=1241833/fracture
L["Spirit Bomb"] = "幽魂炸弹" -- https://www.wowhead.com/spell=1242259/spirit-bomb
L["Sigil of Chains"] = "锁链咒符" -- https://www.wowhead.com/spell=1240891/sigil-of-chains
L["Frailty"] = "脆弱" -- https://www.wowhead.com/spell=1241917/frailty
L["Velaryn"] = "维拉瑞安" -- https://www.wowhead.com/npc=248404/velaryn-bloodwrath (likely the same in most languages)
L["Ilyssa"] = "伊莉萨" -- https://www.wowhead.com/npc=237662/ilyssa-darksorrow (likely the same in most languages)

-- Fractillus
L["Spawn wall"] = "放墙"
L["Spawn on"] = "放墙 - " -- e.g. "spawn on {star}"
L["Break wall"] = "破墙"
L["Break on"] = "破墙 - " -- e.g. "break on {star}"
L["Tank wall"] = "坦克放墙"
L["Slam"] = "震荡波" -- https://www.wowhead.com/ptr-2/spell=1233416/shockwave-slam
L["Safespot star"] = "安全点星星"
L["Safespot circle"] = "安全点大饼"
L["Safespot diamond"] = "安全点紫菱"
L["Safespot triangle"] = "安全点三角"
L["Safespot moon"] = "安全点月亮"
L["Safespot square"] = "安全点方块"
L["Safespot cross"] = "安全点红叉"
L["Safespot skull"] = "安全点骷髅"

-- Nexus-King Salhadaar
L["Oath"] = "誓言" -- https://www.wowhead.com/spell=1224731/decree-oath-bound
L["New Oaths"] = "新誓言"
L["Breath"] = "吐息" -- https://www.wowhead.com/spell=1227331/besiege
L["Self-Destruct"] = "自毁" -- https://www.wowhead.com/spell=1230302/self-destruct
L["Star breaks"] = "歼星斩" -- https://www.wowhead.com/spell=1226024/starkiller-swing
L["New stars"] = "新星体" -- https://www.wowhead.com/spell=1225316/galactic-smash
L["Blazes"] = "躲线" -- https://www.wowhead.com/spell=1224864/behead
L["Spikes"] = "尖刺" -- https://www.wowhead.com/spell=1225645/twilight-spikes
L["Spirits"] = "看灵魂" -- https://www.wowhead.com/spell=1238975/vengeful-oath
L["Massacre"] = "屠戮" -- https://www.wowhead.com/spell=1237106/twilight-massacre
L["Bait Mortar"] = "引炮击" -- https://www.wowhead.com/spell=1232399/dread-mortar
L["Conquer"] = "征服" -- https://www.wowhead.com/spell=1224787/conquer
L["Vanquish"] = "主宰" -- https://www.wowhead.com/spell=1224812/vanquish
L["Maw"] = "宇宙之喉" -- https://www.wowhead.com/spell=1234529/cosmic-maw
L["Taunt Voidwing"] = "嘲讽 虚空之翼" -- https://www.wowhead.com/spell=1242272/royal-voidwing

-- Dimensius
L["New soaks"] = "新吸球" -- https://www.wowhead.com/spell=1243690/shattered-space
L["Dodge rock"] = "躲吐息" -- https://www.wowhead.com/spell=1238765/extinction
L["Winds"] = "推人" -- https://www.wowhead.com/spell=1237319/gamma-burst
L["Shards"] = "碎片" -- https://www.wowhead.com/spell=1251619/starshard-nova
L["Binding"] = "束缚" -- https://www.wowhead.com/spell=1246541/null-binding
L["Nova"] = "新星" -- https://www.wowhead.com/spell=1237695/stardust-nova
L["Stars spawn"] = "星体出现" -- https://www.wowhead.com/spell=1231716/extinguish-the-stars
L["Voidwarden"] = "虚空守卫" -- https://www.wowhead.com/npc=245705/voidwarden
L["Excess Mass"] = "过量物质" -- https://www.wowhead.com/spell=1228206/excess-mass
L["Airborne"] = "浮空" -- https://www.wowhead.com/spell=1243609/airborne
L["Core"] = "星辰之核" -- https://www.wowhead.com/spell=1246930/stellar-core
L["Reverse Gravity"] = "引力倒逆" -- https://www.wowhead.com/spell=1243577/reverse-gravity
L["Gravity"] = "引力" -- https://www.wowhead.com/spell=1234243/crushing-gravity and https://www.wowhead.com/spell=1234244/inverse-gravity
L["Mount in"] = "上坐骑倒计时" -- e.g. "mount in 3-2-1" for intermission
L["Smash"] = "千钧猛击" -- https://www.wowhead.com/spell=1230087/massive-smash
L["Collapse"] = "寰宇崩塌" -- https://www.wowhead.com/spell=1234263/cosmic-collapse


-- DO NOT EDIT BELOW THIS LINE
-- Add lowercase entries, for use in text-to-speech
local lowerL = {}

for k, v in pairs(L) do
    lowerL[k:lower()] = v:lower()
end

MergeTable(L, lowerL)