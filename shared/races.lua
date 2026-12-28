local L = BBF.L

local races = {
    Human = { id = 1, icon = "Interface\\Icons\\spell_shadow_charm", key = "racialIndicatorHuman" },
    Dwarf = { id = 3, icon = 136225 },
    NightElf = { id = 4, icon = "Interface\\Icons\\ability_ambush", key = "racialIndicatorNelf" },
    Gnome = { id = 7, spell = 20589 },
    Draenei = { id = 11, spell = 28880 },
    Worgen = { id = 22, spell = 68992 },
    VoidElf = { id = 29, spell = 256948 },
    LightforgedDraenei = { id = 30, spell = 255647, atlas = "lightforged" },
    DarkIronDwarf = { id = 34, icon = 1786406 },
    KulTiran = { id = 32, spell = 287712 },
    Mechagnome = { id = 37, spell = 312924 },
    Orc = { id = 2, icon = "Interface\\Icons\\inv_helmet_23" },
    Scourge = { id = 5, icon = "Interface\\Icons\\spell_shadow_raisedead", key = "racialIndicatorUndead", atlas = "undead" },
    Tauren = { id = 6, spell = 20549 },
    Troll = { id = 8, spell = 26297 },
    BloodElf = { id = 10, spell = 28730 },
    Goblin = { id = 9, spell = 69070 },
    Nightborne = { id = 27, spell = 260364 },
    HighmountainTauren = { id = 28, spell = 255654, atlas = "highmountain" },
    MagharOrc = { id = 36, spell = 274738 },
    ZandalariTroll = { id = 31, spell = 291944, atlas = "zandalari" },
    Vulpera = { id = 35, spell = 312411 },
    Pandaren = { id = 24, spell = 107079 },
    Dracthyr = { id = 52, spell = 357214 },
    EarthenDwarf = { id = 85, spell = 436344 },
    Harronir = { id = 86, spell = 1237885 },
    Skyborne = { id = 95, hordeID = 96, icon = 132845, hordeKey = "racialIndicatorSkyborneHorde" },
}

local alliance = { "Human", "Dwarf", "NightElf", "Gnome" }
local horde = { "Orc", "Scourge", "Tauren", "Troll" }

local function Add(list, ...)
    for i = 1, select("#", ...) do
        table.insert(list, (select(i, ...)))
    end
end

local expansion = BBF.isForever and 0 or tonumber(GetBuildInfo():match("^(%d+)"))
if expansion >= 2 then
    Add(alliance, "Draenei")
    Add(horde, "BloodElf")
end
if expansion >= 4 then
    Add(alliance, "Worgen")
    Add(horde, "Goblin")
end
if expansion >= 5 then
    Add(alliance, "Pandaren")
    Add(horde, "Pandaren")
end
if expansion >= 12 then
    Add(alliance, "VoidElf", "LightforgedDraenei", "DarkIronDwarf", "KulTiran", "Mechagnome", "Dracthyr", "EarthenDwarf", "Harronir")
    Add(horde, "Nightborne", "HighmountainTauren", "MagharOrc", "ZandalariTroll", "Vulpera", "Dracthyr", "EarthenDwarf", "Harronir")
end
if BBF.isForever then
    Add(alliance, "Skyborne")
    Add(horde, "Skyborne")
end

local raceByToken = {}
for token, race in pairs(races) do
    race.token = token
    race.key = race.key or ("racialIndicator" .. token)
    raceByToken[token:upper()] = race
end

BBF.racialIndicatorRaces = {}
for _, group in ipairs({ { FACTION_ALLIANCE, alliance }, { FACTION_HORDE, horde, true } }) do
    table.insert(BBF.racialIndicatorRaces, { header = group[1] })
    for _, token in ipairs(group[2]) do
        local race = races[token]
        local isHorde = group[3]
        local info = C_CreatureInfo.GetRaceInfo(isHorde and race.hordeID or race.id)
        table.insert(BBF.racialIndicatorRaces, {
            key = isHorde and race.hordeKey or race.key,
            label = info and info.raceName or token,
        })
    end
end

function BBF.GetRacialIndicatorRace(raceToken)
    return raceToken and raceByToken[raceToken:upper()]
end

function BBF.GetRacialIndicatorKey(race, unit)
    if race.hordeKey then
        local faction = UnitFactionGroup(unit)
        if not issecretvalue(faction) and faction == "Horde" then
            return race.hordeKey
        end
    end
    return race.key
end

local function GetRaceAtlas(race, unitSex)
    local name = race.atlas or race.token:lower()
    local sex = unitSex == 3 and "female" or "male"
    if BBF.isForever then
        local atlas = string.format("raceicon-sd-%s-%s", name, sex)
        if BBF.AtlasInfo(atlas) then
            return atlas
        end
    end
    local atlas = string.format("raceicon-%s-%s", name, sex)
    if BBF.AtlasInfo(atlas) then
        return atlas
    end
end

function BBF.GetRacialIndicatorIcon(race, unitSex, preferRaceIcon)
    if preferRaceIcon then
        local atlas = GetRaceAtlas(race, unitSex)
        if atlas then return atlas, true end
    end
    local icon = race.icon or (race.spell and C_Spell.GetSpellTexture(race.spell))
    if icon then return icon, false end
    local atlas = GetRaceAtlas(race, unitSex)
    if atlas then return atlas, true end
    return 134400, false
end

local creatureTypes = {
    { id = 7, icon = "Humanoid", label = L["Humanoid"] },
    { id = 1, icon = "Beast", label = L["Beast"] },
    { id = 2, icon = "Dragon", label = L["Dragonkin"] },
    { id = 4, icon = "Elemental", label = L["Elemental"] },
    { id = 6, icon = "Undead", label = L["Undead"] },
    { id = 9, icon = "Mechanical", label = L["Mechanical"] },
    { id = 8, icon = "Critter", label = L["Critter"] },
}

local creatureTypeByID = {}
BBF.racialIndicatorNpcTypes = {}
for _, creatureType in ipairs(creatureTypes) do
    creatureType.key = "racialIndicatorNpc" .. creatureType.icon
    creatureTypeByID[creatureType.id] = creatureType
    table.insert(BBF.racialIndicatorNpcTypes, { key = creatureType.key, label = creatureType.label })
end

function BBF.GetRacialIndicatorCreatureIcon(unit)
    local _, typeID = UnitCreatureType(unit)
    if issecretvalue(typeID) then return end
    local creatureType = typeID and creatureTypeByID[typeID]
    if creatureType and BetterBlizzFramesDB[creatureType.key] then
        return "Interface\\PetBattles\\PetIcon-" .. creatureType.icon
    end
end

function BBF.SetRacialIndicatorIcon(indicator, texture, isAtlas, isCreature)
    local icon = indicator.icon
    icon:ClearAllPoints()
    if isCreature then
        icon:SetTexture(texture)
        icon:SetTexCoord(0.7725, 0.5165625, 0.51609375, 0.6440625)
        icon:SetPoint("TOPLEFT", indicator, "TOPLEFT", -0.5, 0)
        icon:SetPoint("BOTTOMRIGHT", indicator, "BOTTOMRIGHT", -0.5, 0)
        return
    end
    icon:SetAllPoints(indicator)
    icon:SetTexCoord(0, 1, 0, 1)
    if isAtlas then
        icon:SetAtlas(texture)
    else
        icon:SetTexture(texture)
    end
end

local function GetBorderStyle()
    if BBF.ClassicHDTexturesActive and BBF.ClassicHDTexturesActive() then
        return "hd"
    end
    if BBF.isForever then
        return "pvp"
    end
    return "default"
end

function BBF.UpdateRacialIndicatorBorder(indicator)
    local border = indicator.border
    local style = GetBorderStyle()
    if border.bbfStyle ~= style then
        border.bbfStyle = style
        border:ClearAllPoints()
        if style == "default" then
            border:SetAtlas(BBF.isMainline and "ui-frame-genericplayerchoice-portrait-border" or "Capacitance-General-PortraitRing")
            if BBF.isMainline then
                border:SetAllPoints(indicator)
            else
                border:SetPoint("CENTER", indicator, "CENTER", 0, -1)
            end
            border:SetDrawLayer("OVERLAY", 1)
        else
            if style == "hd" then
                border:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\MoTextures\\lvlring.png")
                border:SetTexCoord(0, 1, 0, 1)
            else
                border:SetAtlas("UI-HUD-UnitFrame-SmallCircle")
            end
            border:SetPoint("CENTER", indicator, "CENTER")
            border:SetDrawLayer("ARTWORK", 1)
        end
    end
    if style ~= "default" then
        local ringSize = indicator:GetWidth() * 1.55
        border:SetSize(ringSize, ringSize)
    elseif not BBF.isMainline then
        local ringSize = indicator:GetWidth() * 26 / 21
        border:SetSize(ringSize, ringSize)
    end
    if style == "pvp" then
        local r, g, b, desaturate = BBF.GetPvpCircleColor()
        border:SetDesaturated(desaturate)
        border:SetVertexColor(r, g, b)
        return
    end
    if style == "default" then
        if not BBF.isMainline then
            return 1, 1, 1, false, true
        end
        return 1, 1, 0, false
    end
    return 1, 0.9, 0.19, BBF.ClassicHDBronze and BBF.ClassicHDBronze()
end

local function GetBorderClassColor(unit)
    local class = UnitClassBase(unit)
    if issecretvalue(class) then
        return C_ClassColor.GetClassColor(class)
    end
    return class and RAID_CLASS_COLORS[class]
end

function BBF.ColorRoundIndicatorBorder(indicator, unit, forceClassColor)
    local border = indicator.border
    local borderR, borderG, borderB, borderBronze, saturated = BBF.UpdateRacialIndicatorBorder(indicator)
    if forceClassColor then
        local classColor = GetBorderClassColor(unit)
        border:SetDesaturated(true)
        border:SetVertexColor(classColor.r, classColor.g, classColor.b)
        return
    end
    if not borderR then return end
    local darkModeOn = BetterBlizzFramesDB.darkModeUi
    local vertexColor = darkModeOn and BetterBlizzFramesDB.darkModeColor or 1
    if borderBronze and not darkModeOn then
        border:SetDesaturated(false)
        border:SetVertexColor(1, 1, 1)
        return
    end
    border:SetDesaturated(true)
    if BetterBlizzFramesDB.classColorFrameTexture and UnitIsPlayer(unit) then
        local classColor = GetBorderClassColor(unit)
        if classColor then
            border:SetVertexColor(classColor.r, classColor.g, classColor.b)
            return
        end
    end
    if darkModeOn then
        border:SetVertexColor(vertexColor, vertexColor, vertexColor)
    else
        border:SetDesaturated(not saturated)
        border:SetVertexColor(borderR, borderG, borderB)
    end
end

BBF.popupBuilders["BBF_RACIAL_INDICATOR_RACES"] = function()
    return {
        text = "Racial Indicator now supports every race, and all races have been turned on.\n\nChange them with \"Races Shown\" in Advanced Settings.",
        buttons = {
            { text = "OK" },
        },
    }
end

function BBF.InitRacialIndicatorRaces()
    local db = BetterBlizzFramesDB
    local reset = not db.racialIndicatorRacesReset
    local keep = reset and BBF.isMidnight and db.racialIndicator
    for _, option in ipairs(BBF.racialIndicatorNpcTypes) do
        if db[option.key] == nil then
            db[option.key] = true
        end
    end
    for _, option in ipairs(BBF.racialIndicatorRaces) do
        if option.key and keep then
            if db[option.key] == nil then
                db[option.key] = false
            end
        elseif option.key and (reset or db[option.key] == nil) then
            db[option.key] = true
        end
    end
    if not reset then return end
    db.racialIndicatorRacesReset = true
    if db.racialIndicator and not keep then
        C_Timer.After(7, function()
            BBF.ShowPopup("BBF_RACIAL_INDICATOR_RACES")
        end)
    end
end

local function MigrateIndicator(db, prefix, xShift, yShift)
    local x, y, scale = db[prefix .. "XPos"], db[prefix .. "YPos"], db[prefix .. "Scale"]
    if not (x or y or scale) then return end
    x, y, scale = x or 0, y or 0, scale or 1
    if db[prefix] and (x ~= 0 or y ~= 0 or scale ~= 1) then
        x, y, scale = x + xShift, y + yShift, scale / 1.2
    else
        x, y, scale = 0, 0, 1
    end
    db[prefix .. "XPos"], db[prefix .. "YPos"], db[prefix .. "Scale"] = x, y, scale
end

function BBF.MigrateClassicIndicators(db)
    if BBF.isMainline or db.classicIndicatorsMigrated then return end
    MigrateIndicator(db, "racialIndicator", BBF.isTBC and 52 or 34, BBF.isTBC and -45 or -41)
    MigrateIndicator(db, "classIndicator", 4, -4)
    db.classicIndicatorsMigrated = true
    if db == BetterBlizzFramesDB and db.racialIndicator then
        BBF.racialIndicatorMoved = true
    end
end
