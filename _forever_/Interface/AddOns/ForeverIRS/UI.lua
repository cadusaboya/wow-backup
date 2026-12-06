local _, I = ...
-- Character statistics page. One painted window (Assets/Window*.tga: the vista,
-- slate and gold border are a single texture, nothing is cut at runtime); text,
-- icons and bars are drawn live on top. Motion is short and eased: the window
-- rises in, numbers count up, bars fill, the tab underline glides.
local W,H=768,540
local ART="Interface\\AddOns\\ForeverIRS\\Assets\\"
local FONT="Fonts\\FRIZQT__.TTF"
I.DEFAULT_SCALE=1.2
local GOLD={1,.82,.30}
local INK={.87,.81,.70}          -- labels: warm parchment
local WHITE={1,1,1}
local MUTED={.62,.60,.56}
local FAINT={.42,.41,.39}
local UP={.40,.86,.42}           -- "since last time" gains
local YOU={.52,.74,1}            -- your own numbers beside someone else's
local PAD=26
local COL_W=(W-PAD*2-2*24)/3     -- three columns, 24 apart
local ROW=18
local w,ui

---------------------------------------------------------------------------
-- Motion: a tiny tween runner. Nothing ticks while nothing moves.
---------------------------------------------------------------------------
local tweens,driver={},nil
local function ease(t) t=1-t;return 1-t*t*t end
local function step(_,elapsed)
    local any=false
    for key,tw in pairs(tweens) do
        tw.t=tw.t+elapsed
        if tw.t>=tw.delay then
            local p=math.min(1,(tw.t-tw.delay)/tw.duration)
            tw.fn(ease(p))
            if p>=1 then tweens[key]=nil;if tw.done then tw.done() end else any=true end
        else any=true end
    end
    if not any and not next(tweens) then driver:SetScript("OnUpdate",nil) end
end
function I.Tween(key,duration,fn,delay,done)
    if not driver then driver=CreateFrame("Frame") end
    if I.db and I.db.motion==false then fn(1);if done then done() end;tweens[key]=nil;return end
    tweens[key]={t=0,delay=delay or 0,duration=duration,fn=fn,done=done}
    fn(0)
    driver:SetScript("OnUpdate",step)
end
function I.SettleTweens() -- tests and hidden windows: jump to the end
    for key,tw in pairs(tweens) do tweens[key]=nil;tw.fn(1);if tw.done then tw.done() end end
end

---------------------------------------------------------------------------
-- Building blocks
---------------------------------------------------------------------------
local function text(parent,size,x,y,width,height,justify,color)
    local f=parent:CreateFontString(nil,"OVERLAY")
    f:SetFont(FONT,size,"")
    f:SetShadowOffset(1,-1);f:SetShadowColor(0,0,0,.9)
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    if width then f:SetSize(width,height or size+4) end
    f:SetJustifyH(justify or "LEFT");f:SetJustifyV("MIDDLE");f:SetWordWrap(false)
    f:SetTextColor(unpack(color or WHITE))
    return f
end
local function fill(parent,layer,x,y,width,height,r,g,b,a)
    local t=parent:CreateTexture(nil,layer or "ARTWORK")
    t:SetColorTexture(r,g,b,a);t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y);t:SetSize(width,height)
    return t
end
local function setIcon(t,id)
    t:SetTexture(id);t:SetTexCoord(.08,.92,.08,.92)
end
local function icon(parent,id,x,y,size)
    local frame=fill(parent,"ARTWORK",x-1,y+1,size+2,size+2,0,0,0,.9)
    local rim=fill(parent,"ARTWORK",x-1,y+1,size+2,size+2,GOLD[1],GOLD[2],GOLD[3],.35)
    rim:SetDrawLayer("ARTWORK",1)
    local t=parent:CreateTexture(nil,"ARTWORK",nil,2)
    t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y);t:SetSize(size,size)
    setIcon(t,id)
    return t,frame,rim
end
local function tooltip(owner,lines)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner,"ANCHOR_RIGHT")
    for index,line in ipairs(lines) do
        if index==1 then GameTooltip:SetText(line,GOLD[1],GOLD[2],GOLD[3])
        elseif type(line)=="table" then GameTooltip:AddDoubleLine(line[1],line[2],INK[1],INK[2],INK[3],1,1,1)
        else GameTooltip:AddLine(line,MUTED[1],MUTED[2],MUTED[3],true) end
    end
    GameTooltip:Show()
end
local function hideTooltip() if GameTooltip then GameTooltip:Hide() end end
local function sound(kit)
    if type(PlaySound)=="function" and SOUNDKIT and SOUNDKIT[kit] then pcall(PlaySound,SOUNDKIT[kit]) end
end
-- A quiet text button: gold words, a hairline that brightens on hover, a faint
-- wash when on. No stock red panel buttons.
local function button(parent,label,width,fn)
    local b=CreateFrame("Button",nil,parent);b:SetSize(width,22)
    b.wash=fill(b,"BACKGROUND",0,0,width,22,GOLD[1],GOLD[2],GOLD[3],0)
    b.lines={fill(b,"BORDER",0,0,width,1,GOLD[1],GOLD[2],GOLD[3],.35),fill(b,"BORDER",0,-21,width,1,GOLD[1],GOLD[2],GOLD[3],.35),
        fill(b,"BORDER",0,0,1,22,GOLD[1],GOLD[2],GOLD[3],.35),fill(b,"BORDER",width-1,0,1,22,GOLD[1],GOLD[2],GOLD[3],.35)}
    b.label=text(b,12,0,-1,width,20,"CENTER",GOLD);b.label:SetText(label);b.text=label
    local function paint(hover)
        local a=b.on and .9 or hover and .8 or .35
        for _,l in ipairs(b.lines) do l:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],a) end
        b.wash:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],b.on and .16 or hover and .08 or 0)
        b.label:SetTextColor(unpack((b.on or hover) and WHITE or GOLD))
    end
    b.paint=paint
    b:SetScript("OnEnter",function(self)paint(true);if self.tip then tooltip(self,self.tip) end end)
    b:SetScript("OnLeave",function()paint(false);hideTooltip() end)
    b:SetScript("OnClick",function(self)sound("U_CHAT_SCROLL_BUTTON");fn(self) end)
    function b:SetOn(on) b.on=on;paint(false) end
    paint(false)
    return b
end

-- Numbers that count up from what was shown before (or from zero on open).
local function countTo(f,key,target,format,delay)
    if target==nil then f:SetText("");f.counted=nil;return end
    local from=f.counted or 0
    if from==target then f:SetText(format(target));return end
    f.counted=target
    I.Tween(key,.7,function(p)f:SetText(format(from+(target-from)*p)) end,delay)
end
local function count(n) return I.quantity(math.floor(n+.5)) end
local function gold(n) return I.coins(n) end
local function plus(format,n)
    if format==gold and n>=10000 then return "+"..I.coins(math.floor(n/10000)*10000) end
    -- Big gains in short form, so one huge number doesn't squeeze its section.
    if format~=gold and n>=10000 then
        local short=n>=1000000 and ("%.1fm"):format(n/1000000) or ("%.1fk"):format(n/1000)
        return "+"..short:gsub("%.0([km])$","%1")
    end
    return "+"..format(n)
end

---------------------------------------------------------------------------
-- Helpers for the page
---------------------------------------------------------------------------
local function classColor(s)
    local c=s and s.classFile and ((C_ClassColor and C_ClassColor.GetClassColor and C_ClassColor.GetClassColor(s.classFile))
        or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[s.classFile]))
    if c then return {c.r,c.g,c.b} end
    return {1,.86,.62}
end
local function ago(at)
    local d=math.max(0,GetServerTime()-at)
    if d<90 then return "just now" end
    if d<3600 then return math.floor(d/60).." min ago" end
    if d<86400 then local h=math.floor(d/3600);return h..(h==1 and " hour ago" or " hours ago") end
    local days=math.floor(d/86400);return days==1 and "yesterday" or days.." days ago"
end
local function viewed() return I.snapshot end
local function faction()
    local s=viewed()
    local f=s and s.faction or (I.subjectInfo and I.subjectInfo.faction)
    if not f and type(UnitFactionGroup)=="function" then f=UnitFactionGroup("player") end
    return f=="Horde" and "Horde" or "Alliance"
end
function I.WindowArt()
    return ART.."Window"..(faction()=="Horde" and "Horde" or "")..(I.db and I.db.theme=="night" and "Night" or "")
end
local function fit()
    if not w then return end
    local scale=I.db and I.db.scale or I.DEFAULT_SCALE
    w:SetScale(math.min(scale,(UIParent:GetWidth()-24)/W,(UIParent:GetHeight()-24)/H))
end
I.FitWindows=fit

---------------------------------------------------------------------------
-- Overview: headline tiles, six sections, a line of fun facts
---------------------------------------------------------------------------
local HERO={
    {key="kills",label="Creatures killed",icon=132147,sub=function(s)local n=I.numeric(s,"critters");return n and n>0 and I.quantity(n).." critters" or nil end},
    {key="quests",label="Quests completed",icon=133741,sub=function(s)local n=I.numeric(s,"questsAbandoned");return n and n>0 and I.quantity(n).." abandoned" or nil end},
    {key="deaths",label="Deaths",icon=133730,sub=function(s)
        -- Forever leaves some counters untracked ("--"); say only what it counted.
        local falling,dungeon=I.numeric(s,"falling"),I.numeric(s,"dungeonDeaths")
        if falling and falling>0 then return I.quantity(falling).." from falling" end
        if dungeon and dungeon>0 then return I.quantity(dungeon).." in dungeons" end end},
    {key="peakGold",label="Most gold owned",icon=133785,money=true,sub=function(s)local n=I.numeric(s,"acquired");return n and I.coins(n).." earned" end},
}
local DUNGEON_HERO={
    {key="dungeons",label="Dungeons entered",icon=134244,sub=function()return "5-player" end},
    {key="raids",label="Raids entered",icon=134154,value=function(s)return I.sum(s,"raids10","raids20","raids40") end,
        sub=function()return "10, 20 and 40-player" end},
    {key="dungeonDeaths",label="Dungeon deaths",icon=136187,sub=function(s)local n=I.numeric(s,"deaths");return n and "of "..I.quantity(n).." in all" end},
    {key="cleared",label="Dungeons cleared",icon=132333,value=function(s)return (I.DungeonsCleared(s)) end,
        sub=function(s)local _,t=I.DungeonsCleared(s);return "of "..t.." tracked" end},
}
local SECTIONS={
    {title="Combat",icon=132352,rows={"damage","healing","bigHit","bigHitTaken","bigHeal","killingBlows"}},
    {title="Adventure",icon=134269,rows={"dungeons","raids","flights","hearth","summons","factions"}},
    {title="Player vs. Player",icon=132400,rows={"honorKills","battlegrounds","duelsWon","duelsLost","enemyDeathsShort","wsgFlagsShort"}},
    {title="Professions",icon=136241,professions=true},
    {title="Wealth",icon=133784,rows={"acquired","looted","questGold","vendors","auctions","travel"}},
    {title="Consumed & Collected",icon=133971,rows={"food","drinks","healthPotions","bandages","epics","mounts"}},
}
local PVP_HERO={
    {key="honorKills",label="Honorable kills",icon=132400,sub=function(s)local n=I.numeric(s,"bgHonorKills");return n and n>0 and I.quantity(n).." in BGs" or nil end},
    -- Forever's total and world killing blows count creatures too; battlegrounds hold only players.
    {key="bgKillingBlows",label="BG killing blows",icon=132349,sub=function(s)local n=I.numeric(s,"wsgBlows");return n and n>0 and I.quantity(n).." in Warsong" or nil end},
    {key="bgWon",label="Battlegrounds won",icon=135884,sub=function(s)local n=I.numeric(s,"bgPlayed");return n and n>0 and "of "..I.quantity(n).." played" or nil end},
    {key="duelsWon",label="Duels won",icon=132269,sub=function(s)local n=I.numeric(s,"duelsLost");return n and "lost "..I.quantity(n) end},
}
local PVP_SECTIONS={
    {title="Warsong Gulch",icon=134420,rows={"wsgWon","wsgFlagsHere","wsgReturns","wsgHonor","wsgBlows","wsgDeaths"}},
    {title="Arathi Basin",icon=133282,rows={"abWon","abAssaulted","abDefended","abHonor","abBlows","abDeaths"}},
    {title="Alterac Valley",icon=133308,rows={"avWon","avTowersTaken","avTowersHeld","avHonor","avBlows","avDeaths"}},
    {title="Darkspear Islands",icon=134177,rows={"dsWon","dsAssaulted","dsDefended","dsFlags","dsHonor","dsBlows"}},
    {title="World PvP",icon=132282,rows={"worldHonorKills","bgHonorKills","continentHonor","enemyDeaths","bgDeaths","bgPlayed"}},
    {title="Records",icon=136012,rows={"bgPlayedMost","bgWonMost","bgHonorMost","bgBlowsMost","duelsWon","duelsLost"}},
}
local SKILL_HERO={
    {key="professionsLearned",label="Professions learned",icon=136241,sub=function(s)local n=I.numeric(s,"professionsMaxed");return n and n>0 and I.quantity(n).." at max" or nil end},
    {key="fishCaught",label="Fish caught",icon=136245,sub=function(s)local n=I.numeric(s,"allCaught");return n and n>0 and I.quantity(n).." catches in all" or nil end},
    {key="recipes",label="Recipes known",icon=134939,value=function(s)return I.sum(s,"alchemyRecipes","blacksmithingPlans","enchantingFormulae",
        "engineeringSchematics","leatherworkingPatterns","tailoringPatterns","smeltingRecipes","cookingRecipes","firstAidManuals") end,
        sub=function()return "all professions" end},
    {key="weaponsMaxed",label="Weapons maxed",icon=135274,sub=function(s)local n=I.numeric(s,"secondaryMaxed");return n and n>0 and I.quantity(n).." secondary maxed" or nil end},
}
-- Each band's sections share a row count, so no column ends early.
local SKILL_SECTIONS={
    {title="Gathering",icon=136248,rows={"herbalism","mining","smeltingRecipes","skinning","disenchanted","disenchantMats"}},
    {title="Crafting",icon=136241,rows={"alchemy","blacksmithing","enchanting","engineering","leatherworking","tailoring"}},
    {title="Recipes known",icon=134939,rows={"alchemyRecipes","blacksmithingPlans","enchantingFormulae","engineeringSchematics","leatherworkingPatterns","tailoringPatterns"}},
    {title="Fishing",icon=136245,rows={"fishing","fishCaught","allCaught","fishingDailies"}},
    {title="Cooking",icon=133971,rows={"cooking","cookingRecipes","cookingDailies","food"}},
    {title="First Aid",icon=133685,rows={"firstAid","firstAidManuals","bandages","secondaryMaxed"}},
}
-- Rows that combine counters.
local function wins(label,won,played)
    return {label=label,value=function(s)return I.numeric(s,won) end,
        text=function(s)local w,p=I.numeric(s,won),I.numeric(s,played)
            if w and p and p>0 then return I.quantity(w).." of "..I.quantity(p) end end}
end
local COMPOSITE={
    wsgWon=wins("Battles won","wsgWins","wsgBattles"),
    -- One row, named for the other side: "killed by players" and "by the other faction" match.
    enemyDeaths={label=function(s)return "Killed by "..(s.faction=="Horde" and "Alliance" or "Horde").." players" end,
        value=function(s)return I.numeric(s,"factionDeaths") or I.numeric(s,"pvpDeaths") end},
    -- Short forms for the Overview's PvP section, whose numbers leave less room.
    enemyDeathsShort={label=function(s)return "Killed by "..(s.faction=="Horde" and "Alliance" or "Horde") end,
        value=function(s)return I.numeric(s,"factionDeaths") or I.numeric(s,"pvpDeaths") end},
    wsgFlagsShort={label="WSG flags",value=function(s)return I.numeric(s,"wsgFlags") end},
    bgDeaths={label="BG deaths",value=function(s)return I.sum(s,"wsgDeaths","abDeaths","avDeaths","dsDeaths") end},
    wsgFlagsHere={label="Flags captured",value=function(s)return I.numeric(s,"wsgFlags") end},abWon=wins("Battles won","abWins","abBattles"),
    avWon=wins("Battles won","avWins","avBattles"),dsWon=wins("Battles won","dsWins","dsBattles"),
    raids={label="Raids entered",value=function(s)return I.sum(s,"raids10","raids20","raids40") end},
    battlegrounds={label="BGs won",value=function(s)return I.numeric(s,"bgWon") end,
        text=function(s)local won,played=I.numeric(s,"bgWon"),I.numeric(s,"bgPlayed")
            if won and played and played>0 then return I.quantity(won).." of "..I.quantity(played) end end},
}
local PROFESSION_ICON={alchemy=136240,blacksmithing=136241,enchanting=136244,engineering=136243,herbalism=136246,
    leatherworking=136247,mining=136248,skinning=134366,tailoring=136249,firstAid=133685,cooking=133971,fishing=136245}
-- Place statistics come as "21 (Warsong Gulch)": show "WSG (21)".
local PLACE={["Warsong Gulch"]="WSG",["Arathi Basin"]="AB",["Alterac Valley"]="AV",["Darkspear Islands"]="DSI"}
function I.PlaceText(text)
    if type(text)~="string" then return text end
    local n,place=text:match("^%s*([%d,%.]+)%s*%((.-)%)%s*$")
    if not n then return PLACE[text] or text end
    return (PLACE[place] or place).." ("..n..")"
end
local function rowValue(s,key)
    local c=COMPOSITE[key]
    if c then return c.value(s),c.text and c.text(s),type(c.label)=="function" and c.label(s) or c.label end
    local field=I.byKey[key]
    local entry=s and s.values[key]
    if entry and entry.number==nil then return nil,field.kind=="text" and I.PlaceText(entry.display) or entry.display,field[3] end
    return I.numeric(s,key),nil,field[3]
end
local function formatter(key)
    return I.byKey[key] and I.byKey[key][4] and gold or count
end

local function makeHero(parent,y)
    local tiles={}
    local tw=(W-PAD*2)/4
    for index=1,4 do
        local x=PAD+(index-1)*tw
        local t=CreateFrame("Frame",nil,parent);t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y);t:SetSize(tw-8,54)
        t.icon=icon(t,134400,0,-6,40)
        t.label=text(t,12,50,-2,tw-60,16,"LEFT",GOLD)
        t.value=text(t,21,50,-18,nil,nil,"LEFT",WHITE)
        t.delta=text(t,12,0,0,nil,nil,"LEFT",UP);t.delta:ClearAllPoints();t.delta:SetPoint("LEFT",t.value,"RIGHT",6,1)
        t.you=text(t,12,50,-40,tw-60,16,"LEFT",YOU)
        t.sub=text(t,12,50,-40,tw-60,16,"LEFT",MUTED)
        t:EnableMouse(true)
        t:SetScript("OnEnter",function(self)if self.tip then tooltip(self,self.tip) end end)
        t:SetScript("OnLeave",hideTooltip)
        tiles[index]=t
    end
    return tiles
end
local function paintHero(tiles,defs,s,base,mine,prefix)
    for index,def in ipairs(defs) do
        local t=tiles[index]
        setIcon(t.icon,def.icon);t.label:SetText(def.label)
        local value=def.value and def.value(s) or I.numeric(s,def.key)
        local format=def.money and gold or count
        countTo(t.value,prefix..index,value,format,(index-1)*.05)
        if value==nil then t.value:SetText("—");t.value:SetTextColor(unpack(FAINT)) else t.value:SetTextColor(unpack(WHITE)) end
        local old=base and (def.value and def.value(base) or I.numeric(base,def.key))
        local gain=value and old and value-old
        t.delta:SetText(gain and gain>0 and plus(format,gain) or "")
        t.delta:SetAlpha(0)
        if gain and gain>0 then I.Tween(prefix.."d"..index,.4,function(p)t.delta:SetAlpha(p) end,.6) end
        local theirs=mine and (def.value and def.value(mine) or I.numeric(mine,def.key))
        if mine then
            t.sub:Hide();t.you:Show();t.you:SetText("You: "..(theirs and format(theirs) or "—"))
        else
            t.you:Hide();t.sub:Show();t.sub:SetText(def.sub and def.sub(s) or "")
        end
        t.tip={def.label,{s.name or "",value and format(value) or "—"}}
        if mine then t.tip[#t.tip+1]={"You",theirs and format(theirs) or "—"} end
        if gain and gain>0 then t.tip[#t.tip+1]={"Since "..ago(base.at),"+"..format(gain)} end
    end
end

local function makeRows(parent,x,y,count_)
    local rows={}
    for index=1,count_ do
        local r=CreateFrame("Frame",nil,parent);r:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y-(index-1)*ROW);r:SetSize(COL_W,ROW)
        r.stripe=fill(r,"BACKGROUND",0,0,COL_W,ROW,1,1,1,index%2==1 and .035 or 0)
        r.hover=fill(r,"BACKGROUND",0,0,COL_W,ROW,GOLD[1],GOLD[2],GOLD[3],0)
        r.label=text(r,12,6,-1,COL_W-12,ROW-2,"LEFT",INK)
        -- Numbers hug the right edge; a gain or your own number sits just left of it.
        r.value=text(r,12,0,0,nil,nil,"RIGHT",WHITE);r.value:ClearAllPoints();r.value:SetPoint("RIGHT",r,"RIGHT",-6,0)
        r.delta=text(r,12,0,0,nil,nil,"RIGHT",UP);r.delta:ClearAllPoints();r.delta:SetPoint("RIGHT",r.value,"LEFT",-8,0)
        r.you=text(r,12,0,0,nil,nil,"RIGHT",YOU);r.you:ClearAllPoints();r.you:SetPoint("RIGHT",r.value,"LEFT",-10,0)
        r:EnableMouse(true)
        r:SetScript("OnEnter",function(self)
            I.Tween(self,.12,function(p)self.hover:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],.09*p) end)
            if self.tip then tooltip(self,self.tip) end end)
        r:SetScript("OnLeave",function(self)
            I.Tween(self,.18,function(p)self.hover:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],.09*(1-p)) end);hideTooltip() end)
        rows[index]=r
    end
    return rows
end
-- Comparing, two big numbers share a row: show 100,000 and up in short form.
local function short(n)
    if n>=1000000 then return (("%.2f"):format(n/1000000):gsub("0+$",""):gsub("%.$","")).."m" end
    if n>=100000 then return math.floor(n/1000+.5).."k" end
    return count(n)
end
local function paintRow(r,key,s,base,mine,tweenKey,delay)
    local value,display,label=rowValue(s,key)
    r.label:SetText(label)
    local format=formatter(key)
    local exact=format
    if mine and format==count then format=short end
    if display then r.value:SetText(display);r.value.counted=nil;r.value:SetTextColor(unpack(WHITE))
    elseif value==nil then r.value:SetText("—");r.value.counted=nil;r.value:SetTextColor(unpack(FAINT))
    else
        r.value:SetTextColor(unpack(value==0 and MUTED or WHITE))
        r.final=format(value)
    end
    local old=base and (rowValue(base,key))
    local gain=value and old and value-old
    r.delta:SetText(gain and gain>0 and plus(format,gain) or "")
    r.delta:SetShown(not mine)
    local field=I.byKey[key]
    local ownOnly=field and field.ownOnly and not s.own
    local theirs=mine and not ownOnly and (rowValue(mine,key))
    local theirsText=mine and not ownOnly and (select(2,rowValue(mine,key)) or (theirs and format(theirs)) or "—")
    local theirsExact=mine and not ownOnly and (select(2,rowValue(mine,key)) or (theirs and exact(theirs)) or "—")
    r.you:SetShown(mine~=nil and not ownOnly);r.you:SetText(theirsText or "")
    r.tip={label,{s.name or "",display or (value and exact(value)) or "—"}}
    if mine and not ownOnly then r.tip[#r.tip+1]={"You",theirsExact} end
    if ownOnly then r.tip[#r.tip+1]=I.reasons.ownOnly end
    if gain and gain>0 then r.tip[#r.tip+1]={"Since "..ago(base.at),"+"..exact(gain)} end
    local FULL={enemyDeathsShort=false,worldHonorKills="World honorable kills",bgHonorKills="Honorable kills in battlegrounds",bgPlayed="Battlegrounds played",
        bgDeaths="Deaths in battlegrounds",continentHonor="Continent with the most honorable kills",bgHonorMost="Battleground with the most honorable kills",
        bgBlowsMost="Battleground with the most killing blows"}
    if FULL[key] then r.tip[1]=FULL[key] end
    -- Measure against the final number, then let it count up.
    if r.final then r.value:SetText(r.final) end
    r.valueWidth=r.value:GetStringWidth()
    I.FitLabel(r)
    if r.final then r.final=nil;countTo(r.value,tweenKey,value,format,delay) end
end
-- Line a section's numbers up: the widest number sets the right column, the
-- widest gain or "you" number the one beside it, the same for every row.
function I.AlignRows(rows)
    local right,side=0,0
    for _,r in ipairs(rows) do
        if r:IsShown() then
            right=math.max(right,r.valueWidth or r.value:GetStringWidth())
            for _,f in ipairs({r.delta,r.you}) do
                if f:IsShown() and (f:GetText() or "")~="" then side=math.max(side,f:GetStringWidth()) end
            end
        end
    end
    for _,r in ipairs(rows) do
        for _,f in ipairs({r.delta,r.you}) do
            f:ClearAllPoints();f:SetPoint("RIGHT",r,"RIGHT",-(6+right+12),0)
        end
        r.label:SetWidth(math.max(40,COL_W-12-right-(side>0 and side+12 or 0)-8))
    end
end
-- Keep the label clear of the numbers on its right, whatever their width.
function I.FitLabel(r)
    local right=r.value:GetStringWidth()+(r.delta:IsShown() and r.delta:GetText()~="" and r.delta:GetStringWidth()+8 or 0)
        +(r.you:IsShown() and r.you:GetText()~="" and r.you:GetStringWidth()+10 or 0)
    r.label:SetWidth(math.max(40,COL_W-12-right-8))
end

local function heading(parent,x,y,title,iconID)
    local h={}
    h.icon=icon(parent,iconID,x,y,16)
    h.text=text(parent,14,x+24,y+1,COL_W-24,18,"LEFT",GOLD);h.text:SetText(title)
    h.rule=fill(parent,"ARTWORK",x,y-21,COL_W,1,GOLD[1],GOLD[2],GOLD[3],.3)
    return h
end

local function makeProfessions(parent,x,y)
    local bars={}
    for index=1,5 do
        local b=CreateFrame("Frame",nil,parent);b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y-(index-1)*21);b:SetSize(COL_W,21)
        b.icon=icon(b,136241,4,-1,14)
        b.label=text(b,12,24,0,COL_W-110,16,"LEFT",INK)
        b.value=text(b,12,COL_W-90,0,84,16,"RIGHT",WHITE)
        b.track=fill(b,"ARTWORK",24,-16,COL_W-30,3,0,0,0,.65)
        b.bar=fill(b,"ARTWORK",24,-16,1,3,GOLD[1],GOLD[2],GOLD[3],.9);b.bar:SetDrawLayer("ARTWORK",1)
        b.you=fill(b,"ARTWORK",24,-19,1,2,YOU[1],YOU[2],YOU[3],.85);b.you:SetDrawLayer("ARTWORK",1)
        b:EnableMouse(true)
        b:SetScript("OnEnter",function(self)if self.tip then tooltip(self,self.tip) end end)
        b:SetScript("OnLeave",hideTooltip)
        bars[index]=b
    end
    bars.empty=text(parent,12,x+6,y-2,COL_W-12,16,"LEFT",MUTED)
    return bars
end
local function paintProfessions(bars,s,mine)
    local rows=I.professions(s)
    local width=COL_W-30
    for index,b in ipairs(bars) do
        local row=rows[index]
        b:SetShown(row~=nil)
        if row then
            local cap=row.n>300 and 375 or 300
            setIcon(b.icon,PROFESSION_ICON[row.key]);b.label:SetText(row.label)
            b.value:SetText(I.quantity(row.n).." / "..cap)
            I.Tween("bar"..index,.8,function(p)b.bar:SetWidth(math.max(1,width*math.min(1,row.n/cap)*p)) end,.1+index*.06)
            local theirs=mine and I.numeric(mine,row.key)
            b.you:SetShown(theirs~=nil and theirs>0)
            if theirs and theirs>0 then b.you:SetWidth(math.max(1,width*math.min(1,theirs/cap))) end
            b.tip={row.label,{s.name or "",I.quantity(row.n)},theirs and {"You",I.quantity(theirs)} or nil,
                row.primary and "Primary profession" or "Secondary skill"}
        end
    end
    bars.empty:SetShown(#rows==0);bars.empty:SetText("No professions learned yet")
end

local FUN={{"hugs","hug","hugs"},{"waves","wave","waves"},{"cheers","cheer","cheers"},{"lols","LOL","LOLs"},{"facepalms","facepalm","facepalms"},{"camped","time camped","times camped"}}
local function funLine(s)
    local parts={}
    for _,f in ipairs(FUN) do
        local n=I.numeric(s,f[1])
        if n and n>0 then parts[#parts+1]=I.quantity(n).." "..(n==1 and f[2] or f[3]) end
    end
    local hogger=I.numeric(s,"hogger")
    if hogger and hogger>0 then parts[#parts+1]="Hogger got you "..(hogger==1 and "once" or I.quantity(hogger).." times") end
    return parts
end
I.FunFacts=funLine

local function makeOverview(parent,sections)
    local o=CreateFrame("Frame",nil,parent);o:SetPoint("TOPLEFT",parent,"TOPLEFT",0,0);o:SetSize(W,H)
    o.hero=makeHero(o,-136)
    o.sections={}
    for index,def in ipairs(sections or SECTIONS) do
        local column=(index-1)%3;local band=math.floor((index-1)/3)
        local x=PAD+column*(COL_W+24);local y=-208-band*142
        local sec={def=def,heading=heading(o,x,y,def.title,def.icon)}
        if def.professions then sec.bars=makeProfessions(o,x,y-28)
        else sec.rows=makeRows(o,x,y-28,#def.rows) end
        o.sections[index]=sec
    end
    return o
end
local function paintOverview(o,s,base,mine,hero,prefix)
    prefix=prefix or ""
    paintHero(o.hero,hero or HERO,s,base,mine,prefix.."h")
    for index,sec in ipairs(o.sections) do
        if sec.bars then paintProfessions(sec.bars,s,mine)
        else
            for r,key in ipairs(sec.def.rows) do paintRow(sec.rows[r],key,s,base,mine,prefix.."r"..index.."."..r,.08+index*.03) end
            I.AlignRows(sec.rows)
        end
    end
end

---------------------------------------------------------------------------
-- Dungeons & Raids: four tiles, then every dungeon, one row each
---------------------------------------------------------------------------
-- From the game's statistics only. A dungeon's count is its final boss's kills
-- (the best of them where the game counts several). "not tracked": the game has
-- no working counter (Ragefire Chasm's counts a creature type, the Stockade's
-- never moves, the Wetlands excavation has none).
local DUNGEONS={
    {"Ragefire Chasm"},{"Wailing Caverns",{"boss15028"}},{"Deadmines",{"boss63570"}},{"Shadowfang Keep",{"boss1092"}},
    {"The Stockade"},{"Blackfathom Deeps",{"boss6137"}},{"Gnomeregan",{"boss6140"}},{"Razorfen Kraul",{"boss6139"}},
    {"Scarlet Monastery",{"boss1093","boss6786"}},{"Razorfen Downs",{"boss6141"}},
    {"Uldaman",{"boss6142"}},{"Zul'Farrak",{"boss1094"}},{"Maraudon",{"boss6143"}},{"Sunken Temple",{"boss6144"}},
    {"Blackrock Depths",{"boss1095"}},{"Dire Maul",{"boss6146"}},{"Lower Blackrock",{"boss6145"}},{"Upper Blackrock",{"boss1096"}},
    {"Scholomance",{"boss15030"}},{"Stratholme",{"boss1097"}},
    {"Ruins of Lordaeron",{"boss63571"},forever=true},{"Dalaran",{"boss63572","boss63589"},forever=true},
    {"Wetlands Excavation",forever=true},{"Hall of Thanes",{"boss63573"},forever=true},
    {"Shaper's Terrace",{"boss63574","boss63590","boss63592","boss63593"},forever=true},{"Alcaz Prison",{"boss63575"},forever=true},
    {"The Drowned City",forever=true},{"Krol'dok Stronghold",forever=true},
    {"Onyxia's Lair",{"boss1098"},raid=true},{"Hyjal Summit",{"boss63580"},raid=true},{"Barrow Deeps",{"boss63581"},raid=true},
}
I.DUNGEONS=DUNGEONS
local FULL_NAME={["Lower Blackrock"]="Lower Blackrock Spire",["Upper Blackrock"]="Upper Blackrock Spire",["The Stockade"]="Stormwind Stockade",
    ["Dalaran"]="City of Dalaran",["Wetlands Excavation"]="Excavation Site: Wetlands",["Hall of Thanes"]="The Hall of Thanes",["Shaper's Terrace"]="The Shaper's Terrace"}
function I.DungeonCount(s,dungeon)
    if not dungeon[2] then return nil end
    local best
    for _,key in ipairs(dungeon[2]) do
        local n=I.numeric(s,key)
        if n and (not best or n>best) then best=n end
    end
    return best
end
function I.DungeonsCleared(s)
    local cleared,tracked=0,0
    for _,dungeon in ipairs(DUNGEONS) do
        if dungeon[2] and not dungeon.raid then tracked=tracked+1;if (I.DungeonCount(s,dungeon) or 0)>0 then cleared=cleared+1 end end
    end
    return cleared,tracked
end
-- Classic dungeons fill two columns of ten; the third holds Forever's dungeons,
-- then the raids, its rows sized so all three columns end on the same line.
-- Manor Mistmantle and Blackmaw Hold exist in the client but aren't open yet.
local CLASSIC_ROW=24
local THIRD=1
for _,dungeon in ipairs(DUNGEONS) do if dungeon.forever or dungeon.raid then THIRD=THIRD+1 end end
local THIRD_ROW=240/THIRD
local function makeDungeons(parent)
    local d=CreateFrame("Frame",nil,parent);d:SetPoint("TOPLEFT",parent,"TOPLEFT",0,0);d:SetSize(W,H)
    d.hero=makeHero(d,-136)
    d.headings={heading(d,PAD,-208,"Classic dungeons",134244),heading(d,PAD+2*(COL_W+24),-208,"New in Forever",134414)}
    d.headings[1].rule:SetWidth(COL_W*2+24)
    d.rows={}
    local classic,third=0,0
    local function slot(column,line,height)
        local r=CreateFrame("Frame",nil,d)
        r:SetPoint("TOPLEFT",d,"TOPLEFT",PAD+column*(COL_W+24),-236-line*height);r:SetSize(COL_W,height)
        r.stripe=fill(r,"BACKGROUND",0,0,COL_W,height-1,1,1,1,line%2==0 and .035 or 0)
        return r
    end
    for index,dungeon in ipairs(DUNGEONS) do
        local column,line,height
        if dungeon.forever or dungeon.raid then
            if dungeon.raid and not d.raidHeading then
                local h=slot(2,third,THIRD_ROW);third=third+1
                h.stripe:SetColorTexture(1,1,1,0)
                d.raidHeading=text(h,12,6,-(THIRD_ROW-18)/2,COL_W-12,18,"LEFT",GOLD);d.raidHeading:SetText("Raids")
                fill(h,"ARTWORK",6,-(THIRD_ROW-1),COL_W-12,1,GOLD[1],GOLD[2],GOLD[3],.2)
            end
            column,line,height=2,third,THIRD_ROW;third=third+1
        else
            column,line,height=math.floor(classic/10),classic%10,CLASSIC_ROW;classic=classic+1
        end
        local r=slot(column,line,height)
        local top=-(height-18)/2
        r.hover=fill(r,"BACKGROUND",0,0,COL_W,height-1,GOLD[1],GOLD[2],GOLD[3],0)
        r.mark=fill(r,"ARTWORK",6,top-6,5,5,GOLD[1],GOLD[2],GOLD[3],1)
        r.label=text(r,12,18,top,COL_W-70,18,"LEFT",INK)
        -- Counts sit in fixed columns so they line up row to row.
        r.value=text(r,12,COL_W-6-70,top,70,18,"RIGHT",WHITE)
        r.you=text(r,12,COL_W-6-28-8-26,top,26,18,"RIGHT",YOU)
        r:EnableMouse(true)
        r:SetScript("OnEnter",function(self)self.hover:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],.09);if self.tip then tooltip(self,self.tip) end end)
        r:SetScript("OnLeave",function(self)self.hover:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],0);hideTooltip() end)
        d.rows[index]=r
    end
    return d
end
local function paintDungeons(d,s,base,mine)
    paintHero(d.hero,DUNGEON_HERO,s,base,mine,"dh")
    for index,dungeon in ipairs(DUNGEONS) do
        local r=d.rows[index]
        local name=dungeon[1]
        r.label:SetText(name)
        if not dungeon[2] then
            r.label:SetTextColor(unpack(FAINT));r.mark:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],.12)
            r.value:SetText("not tracked");r.value:SetTextColor(unpack(FAINT));r.you:Hide()
            r.label:SetWidth(COL_W-18-6-70-6)
            r.tip={FULL_NAME[name] or name,"Blizzard's character statistics don't track this dungeon."}
        else
            local n=I.DungeonCount(s,dungeon)
            local cleared=n and n>0
            r.label:SetTextColor(unpack(cleared and INK or FAINT))
            r.mark:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],cleared and 1 or .18)
            local mark=mine and "" or "×"
            r.value:SetText(cleared and mark..I.quantity(n) or "–");r.value:SetTextColor(unpack(cleared and WHITE or FAINT))
            local theirs=mine and I.DungeonCount(mine,dungeon)
            r.you:SetShown(mine~=nil);r.you:SetText(theirs and theirs>0 and I.quantity(theirs) or "–")
            r.label:SetWidth(COL_W-18-6-28-(mine and 34 or 0)-6)
            local bosses={}
            for _,key in ipairs(dungeon[2]) do bosses[#bosses+1]=I.byKey[key][3] end
            r.tip={FULL_NAME[name] or name,{s.name or "",cleared and I.quantity(n).." clears" or "Not yet"}}
            if mine then r.tip[#r.tip+1]={"You",theirs and theirs>0 and I.quantity(theirs).." clears" or "Not yet"} end
            r.tip[#r.tip+1]="Counted by the game as kills of "..table.concat(bosses," / ").."."
        end
        r:SetAlpha(0);I.Tween("dungeon"..index,.25,function(p)r:SetAlpha(p) end,index*.012)
    end
end

---------------------------------------------------------------------------
-- Characters: every sheet saved on this account, yours and those you inspected
---------------------------------------------------------------------------
local COLUMNS={{"name","Character",0,236,"LEFT"},{"level","Level",236,70,"RIGHT"},{"kills","Kills",306,100,"RIGHT"},
    {"quests","Quests",406,90,"RIGHT"},{"deaths","Deaths",496,80,"RIGHT"},{"lastSeen","Updated",576,140,"RIGHT"}}
local LIST_ROWS=12
local function makeCharacters(parent)
    local c=CreateFrame("Frame",nil,parent);c:SetPoint("TOPLEFT",parent,"TOPLEFT",0,0);c:SetSize(W,H)
    c.title=text(c,14,PAD,-140,300,18,"LEFT",GOLD)
    c.hint=text(c,12,W-PAD-360,-140,360,18,"RIGHT",MUTED)
    c.headers={}
    for index,col in ipairs(COLUMNS) do
        local b=CreateFrame("Button",nil,c);b:SetPoint("TOPLEFT",c,"TOPLEFT",PAD+col[3],-168);b:SetSize(col[4],20)
        b.label=text(b,12,col[5]=="LEFT" and 6 or 0,-1,col[4]-6,18,col[5],GOLD);b.label:SetText(col[2]);b.text=col[2]
        b:SetScript("OnClick",function()I.sortDirectory(col[1]);c.offset=0;sound("U_CHAT_SCROLL_BUTTON");I.Render() end)
        -- The sorted column is white with a short gold rule under it; click again to reverse.
        b.mark=fill(b,"ARTWORK",col[5]=="LEFT" and 6 or col[4]-30,-19,24,2,GOLD[1],GOLD[2],GOLD[3],.9)
        b:SetScript("OnEnter",function(self)self.label:SetTextColor(1,1,1)
            tooltip(self,{col[2],"Click to sort; click again to reverse."}) end)
        b:SetScript("OnLeave",function(self)hideTooltip();I.Render() end)
        c.headers[index]=b
    end
    fill(c,"ARTWORK",PAD,-189,W-PAD*2,1,GOLD[1],GOLD[2],GOLD[3],.3)
    c.rows={}
    for index=1,LIST_ROWS do
        local r=CreateFrame("Button",nil,c);r:SetPoint("TOPLEFT",c,"TOPLEFT",PAD,-194-(index-1)*24);r:SetSize(W-PAD*2,24)
        r.stripe=fill(r,"BACKGROUND",0,0,W-PAD*2,23,1,1,1,index%2==1 and .035 or 0)
        r.hover=fill(r,"BACKGROUND",0,0,W-PAD*2,23,GOLD[1],GOLD[2],GOLD[3],0)
        r.cells={}
        for k,col in ipairs(COLUMNS) do
            r.cells[k]=text(r,12,col[3]+(col[5]=="LEFT" and 6 or -6),-3,col[4]-6,18,col[5],k==1 and WHITE or INK)
        end
        r.mine=text(r,12,0,-3,60,18,"LEFT",MUTED)
        r:SetScript("OnEnter",function(self)self.hover:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],.09) end)
        r:SetScript("OnLeave",function(self)self.hover:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],0) end)
        r:SetScript("OnClick",function(self)if self.guid then sound("IG_CHARACTER_INFO_TAB");I.OpenSaved(self.guid) end end)
        c.rows[index]=r
    end
    c.empty=text(c,14,PAD,-260,W-PAD*2,20,"CENTER",MUTED)
    c.offset=0
    c:EnableMouseWheel(true)
    c:SetScript("OnMouseWheel",function(_,delta)c.offset=math.max(0,c.offset-delta*3);I.Render() end)
    return c
end
local function paintCharacters(c)
    local rows,total=I.directoryRows("")
    c.offset=math.max(0,math.min(c.offset,#rows-LIST_ROWS))
    c.title:SetText(total==1 and "1 character" or total.." characters")
    c.hint:SetText("Click a name to open their sheet")
    local sort=I.db.directorySort
    for index,col in ipairs(COLUMNS) do
        local on=sort.key==col[1]
        c.headers[index].label:SetText(col[2]);c.headers[index].label:SetTextColor(unpack(on and WHITE or GOLD))
        c.headers[index].mark:SetShown(on)
    end
    for index,r in ipairs(c.rows) do
        local row=rows[index+c.offset]
        r:SetShown(row~=nil);r.guid=row and row.guid
        if row then
            local s=row.snapshot
            r.cells[1]:SetText(s.name..(s.own and "  |cff8f8a80· you|r" or ""));r.cells[1]:SetTextColor(unpack(classColor(s)))
            r.cells[2]:SetText(s.level and tostring(s.level) or "—")
            r.cells[3]:SetText(row.kills and I.quantity(row.kills) or "—")
            r.cells[4]:SetText(row.quests and I.quantity(row.quests) or "—")
            r.cells[5]:SetText(row.deaths and I.quantity(row.deaths) or "—")
            r.cells[6]:SetText(ago(row.lastSeen))
        end
    end
    c.empty:SetShown(#rows==0);c.empty:SetText("No sheets yet. Open your own with Me, or inspect a player.")
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------
local TABS={"Overview","Dungeons & Raids","PvP","Skills","Characters"}
local CHARACTERS=5
I.CHARACTERS_TAB=CHARACTERS
local function placeUnderline(animate)
    local tab=ui.tabs[I.tab or 1]
    local x,width=tab.x,tab.width
    local fromX,fromW=ui.line.x or x,ui.line.w or width
    ui.line.x,ui.line.w=x,width
    local function set(p)
        ui.line:SetPoint("TOPLEFT",w.body,"TOPLEFT",fromX+(x-fromX)*p,-127);ui.line:SetWidth(fromW+(width-fromW)*p)
    end
    if animate then I.Tween("underline",.22,set) else set(1) end
end
local function selectTab(index)
    if I.tab==index then return end
    I.tab=index;sound("IG_CHARACTER_INFO_TAB")
    I.directoryMode=index==CHARACTERS
    placeUnderline(true)
    I.Render(true)
end
I.SelectTab=selectTab

function I.Render(changedTab)
    if not w or not w:IsShown() then return end
    local s=viewed()
    w.bg:SetTexture(I.WindowArt())
    local tab=I.tab or 1
    for index,t in ipairs(ui.tabs) do t.label:SetTextColor(unpack(index==tab and WHITE or GOLD)) end
    -- Header
    local subject=s or I.subjectInfo
    if subject then
        ui.name:SetText(subject.name or "");ui.name:SetTextColor(unpack(classColor(subject)))
        local who=table.concat({subject.level and ("Level "..subject.level) or "",subject.race or "",subject.class or ""}," ")
        local line=who:gsub("%s+"," "):match("^%s*(.-)%s*$")
        if subject.guild and subject.guild~="" then line=line.."   ·   <"..subject.guild..">" end
        if subject.realm and subject.realm~="" then line=line.."   ·   "..subject.realm end
        ui.identity:SetText(line)
        local unit=I.unit and UnitExists(I.unit) and UnitGUID(I.unit)==subject.guid and I.unit
        if unit and type(SetPortraitTexture)=="function" then
            SetPortraitTexture(ui.portrait,unit);ui.portrait:SetTexCoord(0,1,0,1)
        elseif subject.classFile and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[subject.classFile] then
            ui.portrait:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
            ui.portrait:SetTexCoord(unpack(CLASS_ICON_TCOORDS[subject.classFile]))
        else ui.portrait:SetTexture(ART.."Portrait");ui.portrait:SetTexCoord(0,1,0,1) end
    else
        ui.name:SetText("Character Statistics");ui.name:SetTextColor(unpack(GOLD))
        ui.identity:SetText("");ui.portrait:SetTexture(ART.."Portrait");ui.portrait:SetTexCoord(0,1,0,1)
    end
    -- Comparing someone else with you, or yourself with your last visit.
    local other=s and not s.own
    local mine
    if other and I.db.compare and tab~=CHARACTERS then
        local me=I.subject("player")
        if me then mine=I.read(me,true);if mine.available==0 then mine=nil end end
    end
    local base=s and not mine and I.baseline(s)
    ui.compare:SetShown(other and tab~=CHARACTERS);ui.compare:SetOn(I.db.compare)
    if mine then ui.legend:SetText("|cffffffff"..(s.name or "").."|r   vs   |cff85bdffyou|r")
    elseif base then ui.legend:SetText("|cff66db6b+|r since "..ago(base.at))
    else ui.legend:SetText("") end
    ui.age:SetText(s and (s.demo and "Demo sheet · not saved" or (s.own and "Updated " or "Inspected ")..ago(s.at)) or "")
    ui.inspect.text=I.db.autoInspect and "With Inspect: On" or "With Inspect: Off";ui.inspect.label:SetText(ui.inspect.text)
    ui.theme:SetOn(false);ui.theme.text=I.db.theme=="night" and "Sky: Night" or "Sky: Dusk";ui.theme.label:SetText(ui.theme.text)
    ui.refresh:SetEnabled(I.pending==nil)
    -- Pages
    local status=I.status or ""
    ui.overview:SetShown(tab==1 and s~=nil);ui.dungeons:SetShown(tab==2 and s~=nil);ui.pvp:SetShown(tab==3 and s~=nil);ui.skills:SetShown(tab==4 and s~=nil);ui.characters:SetShown(tab==CHARACTERS)
    ui.empty:SetShown(tab~=CHARACTERS and s==nil)
    if tab~=CHARACTERS and s==nil then
        ui.empty.text:SetText(status~="" and status or I.pending and "Reading statistics…" or "Choose Me or Target to open a sheet.")
        if I.pending then I.Tween("pulse",1.2,function(p)ui.empty.text:SetAlpha(.45+.55*math.abs(math.sin(p*math.pi))) end) end
    end
    if s and tab==1 then paintOverview(ui.overview,s,base,mine) end
    if s and tab==2 then paintDungeons(ui.dungeons,s,base,mine) end
    if s and tab==3 then paintOverview(ui.pvp,s,base,mine,PVP_HERO,"p") end
    if s and tab==4 then paintOverview(ui.skills,s,base,mine,SKILL_HERO,"k") end
    if tab==CHARACTERS then paintCharacters(ui.characters) end
    if changedTab then
        local page=tab==1 and ui.overview or tab==2 and ui.dungeons or tab==3 and ui.pvp or tab==4 and ui.skills or ui.characters
        I.Tween("page",.22,function(p)page:SetAlpha(p);page:SetPoint("TOPLEFT",w.body,"TOPLEFT",10*(1-p),0) end)
    end
    -- The footer carries messages first, else the fun facts that fit.
    if status~="" then ui.footer:SetText(status);ui.footer:SetTextColor(unpack(INK))
    else
        ui.footer:SetTextColor(unpack(MUTED))
        local facts=s and tab~=CHARACTERS and I.FunFacts(s) or {}
        local room=ui.footer:GetWidth()
        local line=""
        for _,fact in ipairs(facts) do
            local try=line=="" and fact or line.."  ·  "..fact
            ui.footer:SetText(try)
            if ui.footer:GetStringWidth()>room then break end
            line=try
        end
        ui.footer:SetText(line)
    end
end
function I.RefreshAge()
    if w and w:IsShown() and I.snapshot and not I.snapshot.demo then ui.age:SetText((I.snapshot.own and "Updated " or "Inspected ")..ago(I.snapshot.at)) end
end

local function build()
    w=CreateFrame("Frame","ForeverIRSWindow",UIParent);I.window=w
    w:SetSize(W,H);w:SetFrameStrata("DIALOG");w:SetToplevel(true);w:SetClampedToScreen(true)
    w:SetMovable(true);w:EnableMouse(true);w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart",function()w:StartMoving()end)
    w:SetScript("OnDragStop",function()
        w:StopMovingOrSizing();local point,_,relative,x,y=w:GetPoint()
        I.db.position={point=point,relative=relative,x=x,y=y}
    end)
    w:HookScript("OnHide",function()I.cancel(nil);sound("IG_CHARACTER_INFO_CLOSE") end)
    tinsert(UISpecialFrames,"ForeverIRSWindow")
    -- Everything lives on a body frame, so the whole window can rise in at once.
    local body=CreateFrame("Frame",nil,w);body:SetPoint("TOPLEFT",w,"TOPLEFT",0,0);body:SetSize(W,H);w.body=body
    ui={tabs={}}
    w.bg=body:CreateTexture(nil,"BACKGROUND",nil,-8);w.bg:SetPoint("TOPLEFT",body,"TOPLEFT",0,0);w.bg:SetSize(W,H)
    w.bg:SetTexture(ART.."Window");w.bg:SetTexCoord(0,1,0,1)
    -- Header: portrait in the painted ring, name, who they are.
    ui.portrait=body:CreateTexture(nil,"ARTWORK");ui.portrait:SetPoint("TOPLEFT",body,"TOPLEFT",29,-25);ui.portrait:SetSize(62,62)
    local ring=body:CreateTexture(nil,"OVERLAY");ring:SetPoint("TOPLEFT",body,"TOPLEFT",20,-16);ring:SetSize(80,80)
    ring:SetTexture(ART.."Ring")
    ui.name=text(body,24,112,-30,420,30,"LEFT",GOLD)
    ui.identity=text(body,12,113,-62,440,16,"LEFT",INK)
    ui.age=text(body,12,W-342,-24,262,16,"RIGHT",MUTED)
    ui.legend=text(body,12,W-342,-42,262,16,"RIGHT",MUTED)
    local close=CreateFrame("Button",nil,body);close:SetPoint("TOPLEFT",body,"TOPLEFT",W-66,-18);close:SetSize(26,26)
    -- An X from two thin lines: no glyph to go missing.
    close.bars={}
    for k,angle in ipairs({45,-45}) do
        local bar=fill(close,"ARTWORK",3,-12,20,2,MUTED[1],MUTED[2],MUTED[3],1)
        if bar.SetRotation then bar:SetRotation(math.rad(angle)) end
        close.bars[k]=bar
    end
    close.text="Close"
    local function tint(c) for _,bar in ipairs(close.bars) do bar:SetColorTexture(c[1],c[2],c[3],1) end end
    close:SetScript("OnEnter",function()tint(WHITE) end)
    close:SetScript("OnLeave",function()tint(MUTED) end)
    close:SetScript("OnClick",function()w:Hide() end)
    -- Tabs: words with a gliding gold underline.
    local x=PAD
    for index,name in ipairs(TABS) do
        local t=CreateFrame("Button",nil,body)
        t.label=text(t,14,0,0,nil,nil,"LEFT",GOLD);t.label:SetText(name);t.text=name
        local width=math.ceil(t.label:GetStringWidth())
        t:SetPoint("TOPLEFT",body,"TOPLEFT",x,-104);t:SetSize(width,22);t.x,t.width=x,width
        t:SetScript("OnClick",function()selectTab(index) end)
        t:SetScript("OnEnter",function(self)if I.tab~=index then self.label:SetTextColor(1,1,1) end end)
        t:SetScript("OnLeave",function(self)if I.tab~=index then self.label:SetTextColor(unpack(GOLD)) end end)
        ui.tabs[index]=t;x=x+width+28
    end
    ui.line=fill(body,"OVERLAY",PAD,-127,10,2,GOLD[1],GOLD[2],GOLD[3],1)
    -- Pages
    ui.overview=makeOverview(body);ui.dungeons=makeDungeons(body);ui.pvp=makeOverview(body,PVP_SECTIONS);ui.skills=makeOverview(body,SKILL_SECTIONS);ui.characters=makeCharacters(body)
    ui.empty=CreateFrame("Frame",nil,body);ui.empty:SetPoint("TOPLEFT",body,"TOPLEFT",0,-200);ui.empty:SetSize(W,60)
    ui.empty.text=text(ui.empty,16,PAD,0,W-PAD*2,24,"CENTER",INK)
    -- Who to look at, right of the tabs.
    ui.refresh=button(body,"Refresh",76,function()I.Refresh() end)
    ui.refresh:SetPoint("TOPLEFT",body,"TOPLEFT",W-PAD-76,-102)
    ui.target=button(body,"Target",70,function()I.audit("target") end)
    ui.target:SetPoint("TOPLEFT",body,"TOPLEFT",W-PAD-76-6-70,-102)
    ui.target.tip={"Target","Read the statistics of the player you have targeted. They need to be nearby."}
    ui.me=button(body,"Me",48,function()I.audit("player") end)
    ui.me:SetPoint("TOPLEFT",body,"TOPLEFT",W-PAD-76-6-70-6-48,-102)
    -- Footer: the sky on the left, fun facts or messages in the middle, compare on the right.
    local FY=-(H-50)
    ui.theme=button(body,"Sky: Dusk",86,function()I.db.theme=I.db.theme=="night" and "dusk" or "night";I.Render() end)
    ui.theme:SetPoint("TOPLEFT",body,"TOPLEFT",46,FY)
    ui.theme.tip={"Sky","Switch the painting between dusk and night."}
    -- Whether inspecting someone opens their sheet by itself (/irs auto on|off).
    ui.inspect=button(body,"With Inspect: On",132,function()I.db.autoInspect=not I.db.autoInspect;I.Render() end)
    ui.inspect:SetPoint("TOPLEFT",body,"TOPLEFT",46+86+8,FY)
    ui.inspect.tip={"Open with Inspect","On: inspecting someone opens their sheet beside the Inspect window. Off: it only opens when you click Stats on the Inspect window, or type /irs."}
    ui.compare=button(body,"Compare with me",132,function()I.db.compare=not I.db.compare;I.db.compareChosen=true;I.Render() end)
    ui.compare:SetPoint("TOPLEFT",body,"TOPLEFT",W-46-132,FY)
    ui.compare.tip={"Compare with me","Your own numbers beside theirs, in blue."}
    ui.footer=text(body,12,46+86+8+132+14,FY-3,W-46*2-86-8-132-132-28,18,"CENTER",MUTED)
    placeUnderline(false)
end

function I.Show(origin)
    local opening=not (w and w:IsShown())
    if not w then build() end
    I.tab=I.tab or 1
    fit()
    if opening then
        w:ClearAllPoints()
        local pos=I.db.position
        if type(pos)=="table" and type(pos.point)=="string" and type(pos.relative)=="string" and type(pos.x)=="number" and type(pos.y)=="number" then
            local ok=pcall(w.SetPoint,w,pos.point,UIParent,pos.relative,pos.x,pos.y);if not ok then w:SetPoint("CENTER") end
        elseif origin=="inspect" and InspectFrame and InspectFrame:IsShown() then w:SetPoint("TOPLEFT",InspectFrame,"TOPRIGHT",12,0)
        else w:SetPoint("CENTER") end
        w:Show();sound("IG_CHARACTER_INFO_OPEN")
        -- Rise in: fade up while the body slides the last few pixels.
        I.Tween("open",.28,function(p)w:SetAlpha(p);w.body:SetPoint("TOPLEFT",w,"TOPLEFT",0,-10*(1-p)) end)
        for _,f in ipairs(ui.overview.hero) do f.value.counted=nil end
        for _,f in ipairs(ui.dungeons.hero) do f.value.counted=nil end
        for _,f in ipairs(ui.pvp.hero) do f.value.counted=nil end
        for _,f in ipairs(ui.skills.hero) do f.value.counted=nil end
        for _,sec in ipairs(ui.skills.sections) do for _,r in ipairs(sec.rows or {}) do r.value.counted=nil end end
        for _,sec in ipairs(ui.pvp.sections) do for _,r in ipairs(sec.rows or {}) do r.value.counted=nil end end
        for _,sec in ipairs(ui.overview.sections) do for _,r in ipairs(sec.rows or {}) do r.value.counted=nil end end
    end
    placeUnderline(false)
    I.Render()
end
