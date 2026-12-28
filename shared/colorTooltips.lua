local hooked
local active, classOn, npcOn, levelOn, factionOn, guildOn, hideFaction, factionIcon, hideHealthbar, hideClass, classHealthbar, classInLevel, showToT, hidePlayerTag
local barColor

local reactionColors = {
    hostile = { 1, 0.25, 0.25 },
    neutral = { 1, 1, 0 },
    friendly = { 0.25, 1, 0.25 },
}
local factionColors = {
    Alliance = { 0.29, 0.55, 1 },
    Horde = { 0.9, 0.15, 0.15 },
}

local factionIconArt = {
    Alliance = { "UI-HUD-UnitFrame-SmallCircle-Alliance", "UI-HUD-UnitFrame-Player-PVP-AllianceIcon", "Interface\\TargetingFrame\\UI-PVP-Alliance" },
    Horde = { "UI-HUD-UnitFrame-SmallCircle-Horde", "UI-HUD-UnitFrame-Player-PVP-HordeIcon", "Interface\\TargetingFrame\\UI-PVP-Horde" },
}
local factionMarkup = {}

local function FactionMarkup(faction)
    if factionMarkup[faction] ~= nil then return factionMarkup[faction] end
    local art = factionIconArt[faction]
    local markup = false
    if art then
        if C_Texture.GetAtlasInfo(art[1]) then
            markup = CreateAtlasMarkup(art[1], 16, 18)
        elseif C_Texture.GetAtlasInfo(art[2]) then
            markup = CreateAtlasMarkup(art[2], 16, 18)
        else
            markup = "|T" .. art[3] .. ":20:18:0:0:64:64:3:38:2:38|t"
        end
    end
    factionMarkup[faction] = markup
    return markup
end

local function Clean(value)
    if issecretvalue(value) then return nil end
    return value
end

local function GetLine(tooltip, index)
    local name = tooltip:GetName()
    return name and _G[name .. "TextLeft" .. index]
end

local function CopyLine(from, to)
    if not from or not to then return end
    local text = from:GetText()
    to:ClearText()
    to:SetText(text)
    to:SetTextColor(BBF.ReadColor(from, true))
    to:SetShown(from:IsShown())
end

local function RemoveLine(tooltip, index, numLines)
    local name = tooltip:GetName()
    if not name then return end
    for i = index, numLines - 1 do
        CopyLine(_G[name .. "TextLeft" .. (i + 1)], _G[name .. "TextLeft" .. i])
        CopyLine(_G[name .. "TextRight" .. (i + 1)], _G[name .. "TextRight" .. i])
    end
    for _, side in ipairs({ "TextLeft", "TextRight" }) do
        local line = _G[name .. side .. numLines]
        if line then
            line:ClearText()
            line:Hide()
        end
    end
    tooltip:Show()
    return true
end

local function AddFactionIcon(tooltip, faction)
    local markup = FactionMarkup(faction)
    local nameLine = markup and GetLine(tooltip, 1)
    if not nameLine then return end
    local text = nameLine:GetText()
    if issecretvalue(text) then
        nameLine:SetText(text .. " " .. markup)
        tooltip:Show()
        return
    end
    if not text or text:find(markup, 1, true) then return end
    nameLine:SetText(text .. " " .. markup)
    tooltip:Show()
end

local oppositeFaction = { Horde = "Alliance", Alliance = "Horde" }

local function FactionOf(unit)
    local faction, factionName = UnitFactionGroup(unit)
    faction, factionName = Clean(faction), Clean(factionName)
    if faction and factionName and factionName ~= "" then return faction, factionName end
    local isPlayer = UnitIsPlayer(unit)
    if not (issecretvalue(isPlayer) or isPlayer) then return end
    local opposite = Clean(UnitCanAttack("player", unit)) and oppositeFaction[UnitFactionGroup("player")]
    if opposite then return opposite, opposite == "Horde" and FACTION_HORDE or FACTION_ALLIANCE end
end

local function HandleFaction(tooltip, unit, firstLine, numLines)
    if not factionOn and not hideFaction and not factionIcon then return end
    local faction, factionName = FactionOf(unit)
    if not faction then return end
    if factionIcon then
        AddFactionIcon(tooltip, faction)
    end
    for i = firstLine, numLines do
        local line = GetLine(tooltip, i)
        local text = line and Clean(line:GetText())
        if text == factionName then
            if hideFaction or factionIcon then
                RemoveLine(tooltip, i, numLines)
            else
                local color = factionColors[faction]
                if color then
                    line:SetTextColor(color[1], color[2], color[3])
                end
            end
            return
        end
    end
end

local customReactionKeys = {
    hostile = "enemyHealthColor",
    neutral = "neutralHealthColor",
    friendly = "friendlyHealthColor",
}

local function CustomReactionColor(kind)
    local db = BetterBlizzFramesDB
    if not db.customHealthbarColors then return end
    local key = customReactionKeys[kind]
    local custom, default = db[key], BBF.defaultSettings[key]
    if not custom or custom[1] == default[1] and custom[2] == default[2] and custom[3] == default[3] then return end
    return custom
end

local function ReactionColor(unit)
    local reaction = Clean(UnitReaction(unit, "player"))
    if not reaction then return end
    local kind = reaction <= 3 and "hostile" or reaction == 4 and "neutral" or "friendly"
    return CustomReactionColor(kind) or reactionColors[kind]
end

local CreatureDifficulty = C_PlayerInfo.GetContentDifficultyCreatureForPlayer

local function LevelColor(unit, level)
    if level <= 0 then return QuestDifficultyColors and QuestDifficultyColors.impossible end
    if CreatureDifficulty then
        local difficulty = Clean(CreatureDifficulty(unit))
        if difficulty then return GetDifficultyColor(difficulty) end
    end
    return GetCreatureDifficultyColor(level)
end

local function ColorLevel(tooltip, unit, firstLine, numLines)
    if not Clean(UnitCanAttack("player", unit)) then return end
    local level = Clean(UnitEffectiveLevel and UnitEffectiveLevel(unit) or UnitLevel(unit))
    if not level then return end
    local color = LevelColor(unit, level)
    if not color then return end
    local token = level > 0 and "%f[%d]" .. level .. "%f[%D]" or "%?%?"
    for i = firstLine, numLines do
        local line = GetLine(tooltip, i)
        local text = line and Clean(line:GetText())
        local ls, le
        if text then ls, le = text:find(LEVEL, 1, true) end
        if ls then
            local _, e = text:find(token, le + 1)
            if e then
                local hex = string.format("|cff%02x%02x%02x", math.floor(color.r * 255 + 0.5), math.floor(color.g * 255 + 0.5), math.floor(color.b * 255 + 0.5))
                line:SetText(text:sub(1, ls - 1) .. hex .. text:sub(ls, e) .. "|r" .. text:sub(e + 1))
                return
            end
        end
    end
end

local function HideClassName(tooltip, unit, firstLine, numLines)
    local className = Clean(UnitClass(unit))
    if not className then return numLines end
    for i = numLines, firstLine, -1 do
        local line = GetLine(tooltip, i)
        local text = line and Clean(line:GetText())
        local s, e
        if text then s, e = text:find(className, 1, true) end
        if s then
            local before, after = text:sub(1, s - 1), text:sub(e + 1)
            if before:sub(-1) == " " then
                before = before:sub(1, -2)
            elseif after:sub(1, 1) == " " then
                after = after:sub(2)
            end
            local rest = before .. after
            if rest:match("^%s*$") then
                RemoveLine(tooltip, i, numLines)
                numLines = numLines - 1
            else
                line:SetText(rest)
            end
        end
    end
    return numLines
end

local function ClassInLevelLine(tooltip, unit, firstLine, numLines)
    local className = Clean(UnitClass(unit))
    if not className then return numLines end
    local playerTag = "(" .. PLAYER .. ")"
    for i = firstLine, numLines do
        local line = GetLine(tooltip, i)
        local text = line and Clean(line:GetText())
        if text and text:find(LEVEL, 1, true) then
            local s, e = text:find(playerTag, 1, true)
            if not s or text:find(className, 1, true) then return numLines end
            line:SetText(text:sub(1, s - 1) .. className .. text:sub(e + 1))
            for j = i + 1, numLines do
                local other = GetLine(tooltip, j)
                local otherText = other and Clean(other:GetText())
                if otherText and otherText:find(className, 1, true) then
                    return RemoveLine(tooltip, j, numLines) and numLines - 1 or numLines, true
                end
            end
            return numLines, true
        end
    end
    return numLines
end

local function HidePlayerTag(tooltip, firstLine, numLines)
    local playerTag = "(" .. PLAYER .. ")"
    for i = firstLine, numLines do
        local line = GetLine(tooltip, i)
        local text = line and Clean(line:GetText())
        local s, e
        if text then s, e = text:find(playerTag, 1, true) end
        if s then
            local before, after = text:sub(1, s - 1), text:sub(e + 1)
            if before:sub(-1) == " " then
                before = before:sub(1, -2)
            elseif after:sub(1, 1) == " " then
                after = after:sub(2)
            end
            line:SetText(before .. after)
            return
        end
    end
end

local function Hex(r, g, b)
    return string.format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

local warningMarkup
local function AddTargetLine(tooltip, unit)
    local target = unit .. "target"
    if not Clean(UnitExists(target)) then return end
    local text
    if Clean(UnitIsUnit(target, "player")) then
        if warningMarkup == nil then
            warningMarkup = C_Texture.GetAtlasInfo("Ping_Marker_Icon_Warning") and (" " .. CreateAtlasMarkup("Ping_Marker_Icon_Warning", 16, 16)) or ""
        end
        text = YOU .. "!" .. warningMarkup
    else
        local name = Clean(UnitName(target))
        if not name then return end
        local class = Clean(UnitIsPlayer(target)) and Clean(UnitClassBase(target))
        local classColor = class and RAID_CLASS_COLORS[class]
        local color = not classColor and ReactionColor(target)
        if classColor then
            text = Hex(classColor.r, classColor.g, classColor.b) .. name .. "|r"
        elseif color then
            text = Hex(color[1], color[2], color[3]) .. name .. "|r"
        else
            text = name
        end
    end
    text = TARGET .. ": " .. text
    local numLines = Clean(tooltip:NumLines()) or 0
    local last = GetLine(tooltip, numLines)
    if last and Clean(last:GetText()) == text then return end
    tooltip:AddLine(text, 1, 1, 1)
    tooltip:Show()
end

local LINE_LEVEL, LINE_TYPE = 47, 48

local function Rebuild(line, text)
    line:ClearText()
    line:SetText(text)
end

local function SecretClassColor(unit)
    local class = (UnitClassBase(unit))
    if issecretvalue(class) then return C_ClassColor.GetClassColor(class) end
end

local WHITE = "|cffffffff"

local function LevelLineText(unit)
    local level = Clean(UnitEffectiveLevel and UnitEffectiveLevel(unit) or UnitLevel(unit))
    local race, className = (UnitRace(unit)), (UnitClass(unit))
    local levelText = LEVEL .. " " .. ((level and level > 0) and level or "??")
    if not issecretvalue(race) and not issecretvalue(className) then
        if race then levelText = levelText .. " " .. race end
        return levelText .. " (" .. PLAYER .. ")"
    end
    local color = levelOn and level and Clean(UnitCanAttack("player", unit)) and LevelColor(unit, level)
    local text = (color and Hex(color.r, color.g, color.b) or WHITE) .. levelText .. "|r"
    if issecretvalue(race) or race then text = text .. " " .. WHITE .. race .. "|r" end
    local tint
    if classInLevel then
        if issecretvalue(className) or className then
            local class = Clean(UnitClassBase(unit))
            local classColor = classOn and class and RAID_CLASS_COLORS[class]
            if classColor then
                text = text .. " " .. Hex(classColor.r, classColor.g, classColor.b) .. className .. "|r"
            else
                text = text .. " " .. className
                tint = classOn
            end
        end
    elseif not hidePlayerTag then
        text = text .. " " .. WHITE .. "(" .. PLAYER .. ")|r"
    end
    return text, tint
end

local function HasSecretLine(tooltip, numLines)
    for i = 2, numLines do
        local line = GetLine(tooltip, i)
        if line and issecretvalue(line:GetText()) then return true end
    end
end

-- Retail tags level/class lines 47/48, Forever tags every line 0
local function RebuildPlayerLines(tooltip, data, unit, guildName, numLines)
    local lines = data and data.lines
    if not lines or not HasSecretLine(tooltip, numLines) then return numLines end
    local levelIndex, classIndex, typed
    for i = 2, #lines do
        local lineType = Clean(lines[i].type)
        if lineType == LINE_LEVEL then levelIndex, typed = i, true end
        if lineType == LINE_TYPE then classIndex = i end
    end
    if not typed then
        levelIndex = guildName and 3 or 2
        if not Clean(UnitIsDeadOrGhost(unit)) then classIndex = levelIndex + 1 end
    end
    local extras = {}
    local faction, factionName = FactionOf(unit)
    if factionName then extras[#extras + 1] = factionName end
    local pvp = UnitIsPVP(unit)
    if issecretvalue(pvp) or pvp then extras[#extras + 1] = PVP_ENABLED end
    local nextExtra = 1
    local lastFixed = math.max(levelIndex, classIndex or 0)
    for i = 2, math.min(#lines, numLines) do
        local line = GetLine(tooltip, i)
        local lineType = Clean(lines[i].type)
        if line and issecretvalue(line:GetText()) then
            if i == 2 and guildName then
                Rebuild(line, guildName)
            elseif i == levelIndex then
                local text, tint = LevelLineText(unit)
                Rebuild(line, text)
                local color = tint and SecretClassColor(unit)
                if color then line:SetTextColor(color.r, color.g, color.b) end
            elseif i ~= classIndex and lineType == 0 and i > lastFixed and extras[nextExtra] then
                Rebuild(line, extras[nextExtra])
                local color = extras[nextExtra] == factionName and factionOn and factionColors[faction]
                if color then line:SetTextColor(color[1], color[2], color[3]) end
                nextExtra = nextExtra + 1
            end
        end
    end
    local classLine = classIndex and GetLine(tooltip, classIndex)
    if classLine and issecretvalue(classLine:GetText()) then
        local className = (UnitClass(unit))
        if not issecretvalue(className) then
            if className then Rebuild(classLine, className) end
        elseif classInLevel then
            if RemoveLine(tooltip, classIndex, numLines) then
                numLines = numLines - 1
            end
        else
            Rebuild(classLine, className)
            local color = classOn and SecretClassColor(unit)
            if color then classLine:SetTextColor(color.r, color.g, color.b) end
        end
    end
    return numLines
end

local function ColorPlayer(tooltip, unit, numLines, data)
    local guildName = Clean(GetGuildInfo(unit))
    numLines = RebuildPlayerLines(tooltip, data, unit, guildName, numLines)
    local firstLine = guildName and 3 or 2
    if levelOn then
        ColorLevel(tooltip, unit, firstLine, numLines)
    end

    local nameLine = GetLine(tooltip, 1)
    local class = classOn and Clean(UnitClassBase(unit))
    local classColor = class and RAID_CLASS_COLORS[class]
    local secretColor = classOn and not classColor and SecretClassColor(unit)
    if nameLine and classColor then
        nameLine:SetTextColor(classColor.r, classColor.g, classColor.b)
    elseif nameLine and secretColor then
        nameLine:SetTextColor(secretColor.r, secretColor.g, secretColor.b)
    end

    if guildOn and guildName and numLines >= 2 then
        local guildLine = GetLine(tooltip, 2)
        if guildLine then
            local color = BetterBlizzFramesDB.colorTooltipsGuildColor
            guildLine:SetTextColor(color[1], color[2], color[3])
        end
    end

    local moved
    if classInLevel then
        numLines, moved = ClassInLevelLine(tooltip, unit, firstLine, numLines)
    end
    local classHidden = hideClass and not moved
    if classHidden then
        numLines = HideClassName(tooltip, unit, firstLine, numLines)
    end
    if hidePlayerTag then
        HidePlayerTag(tooltip, firstLine, numLines)
    end

    local className = classColor and not classHidden and Clean(UnitClass(unit))
    if className then
        local hex = Hex(classColor.r, classColor.g, classColor.b)
        for i = firstLine, numLines do
            local line = GetLine(tooltip, i)
            local text = line and Clean(line:GetText())
            local s, e
            if text then s, e = text:find(className, 1, true) end
            if s then
                if text:find(LEVEL, 1, true) then
                    line:SetText(text:sub(1, s - 1) .. hex .. className .. "|r" .. text:sub(e + 1))
                else
                    line:SetText(hex .. text .. "|r")
                end
            end
        end
    end

    HandleFaction(tooltip, unit, firstLine, numLines)
end

local function GetHealthbar()
    return GameTooltipStatusBar or GameTooltip.StatusBar
end

local function ColorHealthbar(unit)
    local bar = GetHealthbar()
    local isPlayer = unit and UnitIsPlayer(unit)
    local playerBar = classHealthbar and (issecretvalue(isPlayer) or isPlayer)
    local class = playerBar and Clean(UnitClassBase(unit))
    barColor = class and RAID_CLASS_COLORS[class] or playerBar and SecretClassColor(unit) or nil
    if barColor then
        bar:SetStatusBarColor(barColor.r, barColor.g, barColor.b)
    elseif bar.bbfClassColored then
        bar:SetStatusBarColor(0, 1, 0)
    end
    bar.bbfClassColored = barColor and true or nil
end

local function ColorNpc(tooltip, unit, numLines)
    if levelOn then
        ColorLevel(tooltip, unit, 2, numLines)
    end

    local color = npcOn and ReactionColor(unit)
    local nameLine = color and GetLine(tooltip, 1)
    if nameLine then
        nameLine:SetTextColor(color[1], color[2], color[3])
    end

    if hideFaction or factionIcon then
        HandleFaction(tooltip, unit, 2, numLines)
    end
end

local function ResolveUnit(tooltip)
    local _, unit = tooltip:GetUnit()
    if not issecretvalue(unit) and unit then return unit end
    if tooltip == GameTooltip and UnitExists("mouseover") then return "mouseover" end
end

local function ColorUnitTooltip(tooltip, data)
    if not active or not tooltip or not tooltip.GetUnit then return end
    local unit = ResolveUnit(tooltip)
    if tooltip == GameTooltip and (classHealthbar or barColor) then
        ColorHealthbar(unit)
    end
    if not unit then return end
    local numLines = Clean(tooltip:NumLines()) or 0
    if numLines < 1 then return end

    local isPlayer = UnitIsPlayer(unit)
    if issecretvalue(isPlayer) or isPlayer then
        ColorPlayer(tooltip, unit, numLines, data)
    else
        ColorNpc(tooltip, unit, numLines)
    end

    if showToT then
        AddTargetLine(tooltip, unit)
    end
end

local function UpdateHealthbar()
    local bar = GetHealthbar()
    bar:SetAlpha(active and hideHealthbar and 0 or 1)
    if not (active and classHealthbar) and bar.bbfClassColored then
        barColor = nil
        bar.bbfClassColored = nil
        bar:SetStatusBarColor(0, 1, 0)
    end
    if active and classHealthbar and not bar.bbfClassColorHooked then
        bar.bbfClassColorHooked = true
        bar:HookScript("OnValueChanged", function(self)
            if barColor then
                self:SetStatusBarColor(barColor.r, barColor.g, barColor.b)
            end
        end)
    end
end

local totFrame

local function RefreshToT(_, _, eventUnit)
    if not GameTooltip:IsShown() then return end
    local _, unit = GameTooltip:GetUnit()
    unit = Clean(unit)
    if not unit or not Clean(UnitIsUnit(eventUnit, unit)) then return end
    if GameTooltip.RefreshData then
        GameTooltip:RefreshData()
    else
        GameTooltip:SetUnit(unit)
    end
end

local function UpdateToTEvents()
    local on = active and showToT
    if not on and not totFrame then return end
    if not totFrame then
        totFrame = CreateFrame("Frame")
        totFrame:SetScript("OnEvent", RefreshToT)
    end
    if on then
        totFrame:RegisterEvent("UNIT_TARGET")
    else
        totFrame:UnregisterEvent("UNIT_TARGET")
    end
end

function BBF.ColorTooltips()
    local db = BetterBlizzFramesDB
    active = db.colorTooltips and true or false
    classOn = db.colorTooltipsClass and true or false
    npcOn = db.colorTooltipsNpc and true or false
    levelOn = db.colorTooltipsLevel and true or false
    factionOn = db.colorTooltipsFaction and true or false
    guildOn = db.colorTooltipsGuild and true or false
    hideFaction = db.colorTooltipsHideFaction and true or false
    factionIcon = db.colorTooltipsFactionIcon and true or false
    hideHealthbar = db.colorTooltipsHideHealthbar and true or false
    hideClass = db.colorTooltipsHideClass and true or false
    classHealthbar = db.colorTooltipsClassHealthbar and true or false
    classInLevel = db.colorTooltipsClassInLevel and true or false
    showToT = db.colorTooltipsShowToT and true or false
    hidePlayerTag = db.colorTooltipsHidePlayerTag and true or false
    if active or hooked then
        UpdateHealthbar()
    end
    UpdateToTEvents()
    if not active or hooked then return end
    hooked = true
    if TooltipDataProcessor and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ColorUnitTooltip)
    else
        GameTooltip:HookScript("OnTooltipSetUnit", ColorUnitTooltip)
    end
end
