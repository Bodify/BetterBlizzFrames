local specIDToName = {
    -- Death Knight
    [250] = "Blood", [251] = "Frost", [252] = "Unholy",
    -- Demon Hunter
    [577] = "Havoc", [581] = "Vengeance",
    -- Druid
    [102] = "Balance", [103] = "Feral", [104] = "Guardian", [105] = "Restoration",
    -- Evoker
    [1467] = "Devastation", [1468] = "Preservation", [1473] = "Augmentation",
    -- Hunter
    [253] = "Beast Mastery", [254] = "Marksmanship", [255] = "Survival",
    -- Mage
    [62] = "Arcane", [63] = "Fire", [64] = "Frost",
    -- Monk
    [268] = "Brewmaster", [270] = "Mistweaver", [269] = "Windwalker",
    -- Paladin
    [65] = "Holy", [66] = "Protection", [70] = "Retribution",
    -- Priest
    [256] = "Discipline", [257] = "Holy", [258] = "Shadow",
    -- Rogue
    [259] = "Assassination", [260] = "Outlaw", [261] = "Subtlety",
    -- Shaman
    [262] = "Elemental", [263] = "Enhancement", [264] = "Restoration",
    -- Warlock
    [265] = "Affliction", [266] = "Demonology", [267] = "Destruction",
    -- Warrior
    [71] = "Arms", [72] = "Fury", [73] = "Protection",
}

local specIDToNameShort = {
    -- Death Knight
    [250] = "Blood", [251] = "Frost", [252] = "Unholy",
    -- Demon Hunter
    [577] = "Havoc", [581] = "Vengeance",
    -- Druid
    [102] = "Balance", [103] = "Feral", [104] = "Guardian", [105] = "Resto",
    -- Evoker
    [1467] = "Dev", [1468] = "Pres", [1473] = "Aug",
    -- Hunter
    [253] = "BM", [254] = "Marksman", [255] = "Survival",
    -- Mage
    [62] = "Arcane", [63] = "Fire", [64] = "Frost",
    -- Monk
    [268] = "Brewmaster", [270] = "Mistweaver", [269] = "Windwalker",
    -- Paladin
    [65] = "Holy", [66] = "Prot", [70] = "Ret",
    -- Priest
    [256] = "Disc", [257] = "Holy", [258] = "Shadow",
    -- Rogue
    [259] = "Assa", [260] = "Outlaw", [261] = "Sub",
    -- Shaman
    [262] = "Ele", [263] = "Enha", [264] = "Resto",
    -- Warlock
    [265] = "Aff", [266] = "Demo", [267] = "Destro",
    -- Warrior
    [71] = "Arms", [72] = "Fury", [73] = "Prot",
}

local hidePartyNames
local hidePartyRoles
local removeRealmNames
local classColorTargetNames
local showSpecName
local shortArenaSpecName
local showArenaID
local targetAndFocusArenaNames

local partyArenaNames
local hideTargetName
local hideFocusName
local hideTargetToTName
local hideFocusToTName
local classColorLevelText
local hidePlayerName
local hidePetName
local isAddonLoaded = C_AddOns.IsAddOnLoaded
local changeUnitFrameFont
local targetAndFocusArenaNamePartyOverride
local showLastNameNpc
local changePartyFrameFont

function BBF.UpdateUserTargetSettings()
    hidePartyNames = BetterBlizzFramesDB.hidePartyNames
    hidePartyRoles = BetterBlizzFramesDB.hidePartyRoles
    removeRealmNames = BetterBlizzFramesDB.removeRealmNames
    classColorTargetNames = BetterBlizzFramesDB.classColorTargetNames
    showSpecName = BetterBlizzFramesDB.showSpecName
    shortArenaSpecName = BetterBlizzFramesDB.shortArenaSpecName
    showArenaID = BetterBlizzFramesDB.showArenaID
    targetAndFocusArenaNames = BetterBlizzFramesDB.arenaNames and BetterBlizzFramesDB.targetAndFocusArenaNames
    partyArenaNames = BetterBlizzFramesDB.arenaNames and BetterBlizzFramesDB.partyArenaNames
    hideTargetName = BetterBlizzFramesDB.hideTargetName
    hideFocusName = BetterBlizzFramesDB.hideFocusName
    hideTargetToTName = BetterBlizzFramesDB.hideTargetToTName
    hideFocusToTName = BetterBlizzFramesDB.hideFocusToTName
    classColorLevelText = BetterBlizzFramesDB.classColorLevelText and BetterBlizzFramesDB.classColorTargetNames
    hidePlayerName = BetterBlizzFramesDB.hidePlayerName
    hidePetName = BetterBlizzFramesDB.hidePetName
    changeUnitFrameFont = BetterBlizzFramesDB.changeUnitFrameFont
    changePartyFrameFont = BetterBlizzFramesDB.changePartyFrameFont
    targetAndFocusArenaNamePartyOverride = BetterBlizzFramesDB.targetAndFocusArenaNamePartyOverride
    showLastNameNpc = BetterBlizzFramesDB.showLastNameNpc
end

local validPartyUnits = {
    ["party1"] = true,
    ["party2"] = true,
    ["party3"] = true,
    ["party4"] = true,
    ["raid1"] =  true,
    ["raid2"] =  true,
    ["raid3"] =  true,
    ["raid4"] =  true,
}

local function GetSpecName(unitGUID)
    if Details then
        local specID = Details:GetSpecByGUID(unitGUID)
        return specID and (shortArenaSpecName and specIDToNameShort[specID] or specIDToName[specID])
    end
    return nil
end

local function ShowLastNameOnlyNpc(frame, name)
    if not name then return end
    local creatureType = frame.unit and UnitCreatureType(frame.unit)
    if creatureType == "Totem" then
        -- Use first word (e.g., "Stoneclaw" from "Stoneclaw Totem")
        local firstWord = name:match("^[^%s%-]+")
        return firstWord
    else
        -- Use last word (e.g., "Guardian" from "Frostwolf Guardian")
        local lastWord = name:match("([^%s]+)$")
        return lastWord
    end
end

local function GetNameWithoutRealm(frame)
    local name = GetUnitName(frame.unit)
    if name then
        if showLastNameNpc and not UnitIsPlayer(frame.unit) then
            local lastName = ShowLastNameOnlyNpc(frame, name)
            return lastName
        else
            name = string.gsub(name, " %(%*%)$", "")
            return name
        end
    end
    return nil
end

local function SetArenaName(frame, unit, textObject)
    if UnitIsUnit(unit, "player") then return end
    local unitGUID = UnitGUID(unit)
    local specName = GetSpecName(unitGUID)
    local nameText
    local partyID = UnitIsUnit(unit, "party1") and " 1" or " 2"

    if specName and showSpecName and showArenaID then
        nameText = specName .. partyID
    elseif specName and showSpecName then
        nameText = specName
    elseif showArenaID then
        nameText = "Party" .. partyID
    else
        nameText = removeRealmNames and GetNameWithoutRealm(frame) or UnitName(unit)
    end

    if nameText then
        textObject:SetText(nameText)
    end
end

local function PartyArenaName(frame)
    local unit = frame.displayedUnit
    if not validPartyUnits[unit] then return end
    if UnitIsUnit(unit, "player") then return end
    if not IsActiveBattlefieldArena() then return end
    SetArenaName(frame, unit, frame.name)
end

function BBF.PartyNameChange()
    if GetCVarBool("useCompactPartyFrames") then --EditModeManagerFrame:UseRaidStylePartyFrames()
        for i = 1, 3 do
            local memberFrame = _G["CompactPartyFrameMember" .. i]
            local raidMemberFrame = _G["CompactRaidFrame"..i]
            if memberFrame and memberFrame.displayedUnit then
                PartyArenaName(memberFrame)
            end
            if raidMemberFrame and raidMemberFrame.displayedUnit then
                PartyArenaName(raidMemberFrame)
            end
        end
    else
        for i = 1, 4 do
            local memberFrame
            if PartyFrame then
                memberFrame = _G["PartyFrame"]["MemberFrame" .. i]
            else
                memberFrame = _G["PartyMemberFrame" .. i]
            end
            if memberFrame and memberFrame.unit then
                PartyArenaName(memberFrame)
            end
        end
    end
end

local UpdatePartyNames = CreateFrame("Frame")
UpdatePartyNames:RegisterEvent("GROUP_ROSTER_UPDATE")
UpdatePartyNames:RegisterEvent("PLAYER_ENTERING_WORLD")
UpdatePartyNames:RegisterEvent("PLAYER_ENTERING_BATTLEGROUND")
UpdatePartyNames:SetScript("OnEvent", function(self, event, ...)
    if partyArenaNames and IsActiveBattlefieldArena() then
        for delay = 0, 8 do
            C_Timer.After(delay, BBF.PartyNameChange)
        end
    end
end)


local function CompactPartyFrameNameChanges(frame)
    if not frame or not frame.unit then return end
    if frame.unit:find("nameplate") then return end
    if hidePartyNames then
        frame.name:SetText("")
        return
    end
    if partyArenaNames and IsActiveBattlefieldArena() then
        PartyArenaName(frame)
        return
    end
    if removeRealmNames then
        frame.name:SetText(GetNameWithoutRealm(frame))
    end
end

local function HideRoleIcon(frame)
    if not hidePartyRoles then return end
    if not frame.roleIcon then return end
    frame.roleIcon:SetAlpha(0)
end
hooksecurefunc("CompactUnitFrame_UpdateRoleIcon", HideRoleIcon)
--hooksecurefunc("CompactUnitFrame_SetUnit", CompactPartyFrameNameChanges)
hooksecurefunc("CompactUnitFrame_UpdateName", CompactPartyFrameNameChanges)

local function PartyFrameNameChange(frame)
    if not frame or not frame.unit then return end
    frame.name:SetAlpha(0)
    if hidePartyNames then
        frame.bbfName:SetText("")
        return
    end

    if not (BetterBlizzFramesDB.biggerHealthbars or BetterBlizzFramesDB.betterDefaultPartyFrames) then
        if not changeUnitFrameFont and not changePartyFrameFont then
            BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.name))
        end
        frame.bbfName:ClearAllPoints()
        frame.bbfName:SetPoint("LEFT", frame.name, "LEFT")

        local _, fontSize = BBF.GetNameFont(frame.bbfName)
        local baseWidth = frame.name:GetWidth()
        local extraWidth = 0
        if fontSize and fontSize > 10 then
            extraWidth = math.floor((fontSize - 10) / 2) * 15
        end
        frame.bbfName:SetWidth(baseWidth + extraWidth)
    else
        frame.bbfName:SetWidth(frame.HealthBar:GetWidth())
    end

    if partyArenaNames and IsActiveBattlefieldArena() then
        SetArenaName(frame, frame.unit, frame.bbfName)
        return
    end
    if removeRealmNames then
        frame.bbfName:SetText(GetNameWithoutRealm(frame))
    else
        frame.bbfName:SetText(frame.name:GetText())
    end
end

if not GetCVarBool("useCompactPartyFrames") then
    for i = 1, 4 do
        local frame
        if PartyFrame then
            frame = _G["PartyFrame"]["MemberFrame"..i]
        else
            frame = _G["PartyMemberFrame"..i]
        end
        hooksecurefunc(frame.name, "SetText", function(self)
            PartyFrameNameChange(frame)
        end)
        C_Timer.After(1, function()
            PartyFrameNameChange(frame)
        end)
    end
end

local layoutKeys = {
    [PlayerFrame] = "player",
    [TargetFrame] = "target",
    [FocusFrame] = "focus",
    [TargetFrameToT] = "targetToT",
    [FocusFrameToT] = "focusToT",
    [PetFrame] = "pet",
}
local layoutFrames = { PlayerFrame, TargetFrame, FocusFrame, TargetFrameToT, FocusFrameToT, PetFrame }

local function GetNameWidth(frame)
    return frame.bbfNameBaseWidth
end

local function GetBaseNameSpec(frame)
    local db = BetterBlizzFramesDB
    if not db or not db.mirroredNames then return end
    if frame ~= TargetFrame and frame ~= FocusFrame then return end
    local name = frame.name or frame.Name
    return "RIGHT", name, "RIGHT", 12, 0, "RIGHT"
end

local edgeOffset = { TOP = 0.5, BOTTOM = -0.5 }

local movePrefix = {
    player = "moveNamePlayer",
    target = "moveNameTarget",
    focus = "moveNameFocus",
    targetToT = "moveNameTargetToT",
    focusToT = "moveNameFocusToT",
    pet = "moveNamePet",
}
BBF.nameMovePrefix = movePrefix

local alignJustify = {
    Left = "LEFT",
    Center = "CENTER",
    Right = "RIGHT",
}

BBF.nameMoveSliders = {}
for _, prefix in pairs(movePrefix) do
    BBF.nameMoveSliders[prefix .. "X"] = true
    BBF.nameMoveSliders[prefix .. "Y"] = true
    BBF.nameMoveSliders[prefix .. "Width"] = true
    BBF.nameMoveSliders[prefix .. "Scale"] = true
end

local function NameAlignForced(key)
    local db = BetterBlizzFramesDB
    return db and db.mirroredNames and (key == "player" or key == "target" or key == "focus") or false
end
BBF.NameAlignForced = NameAlignForced

function BBF.GetNameJustify(key)
    for frame, frameKey in pairs(layoutKeys) do
        if frameKey == key and frame.bbfName then
            return frame.bbfName.bbfLaidJustify
        end
    end
end

local function ToEdge(point, yPos, height, edge)
    local vertical = point:match("^TOP") or point:match("^BOTTOM") or ""
    local horizontal = point:sub(#vertical + 1)
    if horizontal == "CENTER" then
        horizontal = ""
    end
    return edge .. horizontal, yPos + ((edgeOffset[edge] or 0) - (edgeOffset[vertical] or 0)) * height
end

local function MultiLineNudge(fontString, height, edge)
    local _, fontHeight = fontString:GetFont()
    if not height or not fontHeight then return 0 end
    local nudge = (height - fontHeight) / 2
    return edge == "BOTTOM" and nudge or -nudge
end

local function ApplyNameLayout(frame)
    local fontString = frame and frame.bbfName
    local name = frame and (frame.name or frame.Name)
    local key = layoutKeys[frame]
    if not fontString or not name or not key then return end
    local dragBox = fontString.bbfDragBox
    if dragBox then
        fontString:ClearAllPoints()
        local moveScale = fontString.bbfMoveScale or 1
        local extraX, extraY = (dragBox.extraX or 0) / moveScale, (dragBox.extraY or 0) / moveScale
        local inset = dragBox.inset * dragBox:GetEffectiveScale() / fontString:GetEffectiveScale()
        fontString:SetPoint("TOPLEFT", dragBox, "TOPLEFT", inset + extraX, -inset + extraY)
        fontString:SetPoint("BOTTOMRIGHT", dragBox, "BOTTOMRIGHT", -inset + extraX, inset + extraY)
        return
    end
    local db = BetterBlizzFramesDB
    local prefix = db and db.moveNames and movePrefix[key]
    local dx, dy = prefix and tonumber(db[prefix .. "X"]) or 0, prefix and tonumber(db[prefix .. "Y"]) or 0
    local multiLine = prefix and db[prefix .. "MultiLine"] and true or false
    local edge = prefix and db[prefix .. "GrowDown"] and "TOP" or "BOTTOM"
    local dw = prefix and tonumber(db[prefix .. "Width"]) or 0
    local scale = BBF.GetNameMoveScale and BBF.GetNameMoveScale(prefix) or 1
    local height = frame.bbfNameBaseHeight
    local width = GetNameWidth(frame)
    local point, relativeTo, relativePoint, xPos, yPos, justify = GetBaseNameSpec(frame)
    justify = prefix and not NameAlignForced(key) and alignJustify[db[prefix .. "Align"]] or justify or name:GetJustifyH()
    if frame == PlayerFrame and db and db.mirroredNames and not db.centerNames then
        justify = "LEFT"
    end

    fontString:ClearAllPoints()
    fontString:SetWordWrap(multiLine)
    if fontString.SetMaxLines then
        fontString:SetMaxLines(multiLine and 3 or 0)
    end
    fontString.bbfMultiLine = multiLine or nil
    if BBF.SetNameMoveScale then
        BBF.SetNameMoveScale(fontString, scale)
    end

    if point then
        if multiLine and height then
            point, yPos = ToEdge(point, yPos, height, edge)
            yPos = yPos + MultiLineNudge(fontString, height, edge)
        end
        if width then
            width = math.max(width + dw, 10)
        end
        local x, y = xPos + dx, yPos + dy
        if scale ~= 1 then
            x, y = BBF.ScaleNamePoint(point, justify, width, not multiLine and height, scale, x, y)
        end
        fontString:SetPoint(point, relativeTo, relativePoint, x, y)
        if width then
            fontString:SetWidth(width)
        end
        if multiLine then
            fontString:SetHeight(0)
        elseif height then
            fontString:SetHeight(height)
        end
    else
        local base = frame.bbfNameBaseWidth
        local extra = ((base and width and width > base) and (width - base) or 0) + dw
        if base then
            extra = math.max(extra, 10 - base)
            width = base + extra
        end
        local left = justify == "RIGHT" and extra or justify == "CENTER" and extra / 2 or 0
        local right = extra - left
        if multiLine then
            dy = dy + MultiLineNudge(fontString, height, edge)
        end
        local x1, y1, x2, y2 = dx - left, dy, dx + right, dy
        if scale ~= 1 then
            x1, y1, x2, y2 = BBF.ScaleNameBox(justify, width, not multiLine and height, scale, x1, y1, x2, y2)
        end
        if multiLine then
            fontString:SetPoint(edge .. "LEFT", name, edge .. "LEFT", x1, y1)
            fontString:SetPoint(edge .. "RIGHT", name, edge .. "RIGHT", x2, y2)
            fontString:SetHeight(0)
        else
            fontString:SetPoint("TOPLEFT", name, "TOPLEFT", x1, y1)
            fontString:SetPoint("BOTTOMRIGHT", name, "BOTTOMRIGHT", x2, y2)
        end
    end
    if width and fontString.bbfFitWidth then
        fontString.bbfFitWidth = width
    end
    fontString:SetJustifyV(name:GetJustifyV())
    if fontString.bbfLaidJustify ~= justify then
        fontString.bbfLaidJustify = justify
        fontString:SetJustifyH(justify)
        local text = fontString:GetText()
        fontString:SetText("")
        fontString:SetText(text)
    end
end

function BBF.ApplyNameLayout(key)
    for frame, frameKey in pairs(layoutKeys) do
        if frameKey == key then
            ApplyNameLayout(frame)
        end
    end
end

function BBF.ApplyNameLayouts()
    for _, frame in ipairs(layoutFrames) do
        ApplyNameLayout(frame)
    end
end

BBF.NameLayoutTargets = {
    { key = "player", frame = PlayerFrame },
    { key = "target", frame = TargetFrame },
    { key = "focus", frame = FocusFrame },
    { key = "targetToT", frame = TargetFrameToT },
    { key = "focusToT", frame = FocusFrameToT },
    { key = "pet", frame = PetFrame },
}

function BBF.SetCenteredNamesCaller()
    BBF.ApplyNameLayouts()
end

BBF.RefreshNameLayouts = BBF.SetCenteredNamesCaller

BBF.nameLayoutSettings = {
    moveNamePlayerMultiLine = true,
    moveNamePlayerGrowDown = true,
    moveNameTargetMultiLine = true,
    moveNameTargetGrowDown = true,
    moveNameFocusMultiLine = true,
    moveNameFocusGrowDown = true,
    moveNameTargetToTMultiLine = true,
    moveNameTargetToTGrowDown = true,
    moveNameFocusToTMultiLine = true,
    moveNameFocusToTGrowDown = true,
    moveNamePetMultiLine = true,
    moveNamePetGrowDown = true,
    moveNames = true,
    mirroredNames = true,
}

local function InitializeFontString(frame)
    -- Determine the original FontString based on available properties
    local name = frame.name or frame.Name
    if not name or not name:GetParent() then return end

    -- Create the new FontString on the specified frame with a fixed name "bbfName"
    frame.bbfName = name:GetParent():CreateFontString(nil, name:GetDrawLayer() or "OVERLAY", "GameFontNormal")

    -- Copy font settings
    local font, fontHeight, fontFlags = BBF.GetNameFont(name)
    BBF.SetNameFont(frame.bbfName, font, fontHeight, fontFlags)

    -- Copy alignment, color, shadow, and dimensions
    frame.bbfName:SetJustifyH(name:GetJustifyH())
    frame.bbfName:SetJustifyV(name:GetJustifyV())
    frame.bbfName:SetTextColor(name:GetTextColor())
    frame.bbfName:SetShadowColor(name:GetShadowColor())
    frame.bbfName:SetShadowOffset(name:GetShadowOffset())
    frame.bbfName:SetWidth(name:GetWidth())
    frame.bbfName:SetHeight(name:GetHeight())
    frame.bbfName:SetWordWrap(false)
    frame.bbfNameBaseWidth = name:GetWidth()
    frame.bbfNameBaseHeight = name:GetHeight()

    frame.bbfName:SetText(name:GetText())

    if layoutKeys[frame] then
        ApplyNameLayout(frame)
        hooksecurefunc(name, "SetText", function()
            ApplyNameLayout(frame)
        end)
        hooksecurefunc(name, "SetJustifyH", function()
            ApplyNameLayout(frame)
        end)
    else
        local point, relativeTo, relativePoint, xOffset, yOffset = name:GetPoint()
        if point then
            frame.bbfName:SetPoint(point, relativeTo, relativePoint, xOffset, yOffset)
        end
        hooksecurefunc(name, "SetText", function()
            frame.bbfName:SetSize(name:GetSize())
        end)
    end

    -- Hide original
    name:SetAlpha(0)
end

local frames = {
    PlayerFrame,
    TargetFrame,
    FocusFrame,
    TargetFrameToT,
    FocusFrameToT,
    PetFrame,
}

if PartyFrame then
    for i = 1, 4 do
        table.insert(frames, _G["PartyFrame"]["MemberFrame"..i])
    end
else
    for i = 1, 4 do
        table.insert(frames, _G["PartyMemberFrame"..i])
    end
end

local function InitializeFontStringsForFrames()
    -- Initialize FontStrings for each frame in the list
    for _, frame in ipairs(frames) do
        InitializeFontString(frame)
    end
end

-- Run the function to initialize font strings on all specified frames
InitializeFontStringsForFrames()

local function UpdateFontStringPosition(frame)
    if layoutKeys[frame] then return end
    local name = frame.name or frame.Name
    if not name or not name:GetParent() then return end
    local point, relativeTo, relativePoint, xOffset, yOffset = name:GetPoint()
    if point then
        if not name.bbfSetPointHook then
            hooksecurefunc(name, "SetPoint", function()
                frame.bbfName:ClearAllPoints()
                frame.bbfName:SetPoint("CENTER", name, "CENTER", 0, 0)
                frame.bbfName:SetJustifyH(name:GetJustifyH())
            end)
            hooksecurefunc(frame.bbfName, "SetPoint", function(self)
                if self.changing then return end
                self.changing = true
                self:ClearAllPoints()
                self:SetPoint("CENTER", name, "CENTER", 0, 0)
                self:SetJustifyH(name:GetJustifyH())
                self.changing = false
            end)
            frame.bbfName:ClearAllPoints()
            frame.bbfName:SetPoint("CENTER", name, "CENTER", 0, 0)
            frame.bbfName:SetJustifyH(name:GetJustifyH())

            name.bbfSetPointHook = true
        end
    end
end

local function UpdateAllFontStringPositions()
    for _, frame in ipairs(frames) do
        UpdateFontStringPosition(frame)
    end
end

C_Timer.After(1, function()
    if C_AddOns.IsAddOnLoaded("DragonflightUI") or C_AddOns.IsAddOnLoaded("EasyFrames") then
        UpdateAllFontStringPositions()
    end
end)

local function SetPartyFont(font, size, outline, size2, shadow)
    size = tonumber(size)
    size2 = tonumber(size2)
    for i = 1, 5 do
        local frame = _G["CompactPartyFrameMember"..i]
        if frame then
            BBF.SetFontShadow(frame.name, shadow)
            BBF.SetNameFont(frame.name, font, size, outline)
            frame.bbfSetFont = true
            if frame.statusText then
                BBF.SetFontShadow(frame.statusText, shadow)
                frame.statusText:SetFont(font, size2, outline)
            end
        end
    end
    for i = 1, 5 do
        local frame = _G["CompactRaidFrame"..i]
        if frame then
            BBF.SetFontShadow(frame.name, shadow)
            BBF.SetNameFont(frame.name, font, size, outline)
            frame.bbfSetFont = true
            if frame.statusText then
                BBF.SetFontShadow(frame.statusText, shadow)
                frame.statusText:SetFont(font, size2, outline)
            end
        end
    end
    for group = 1, 8 do
        for member = 1, 5 do
            local raidFrame = _G["CompactRaidGroup" .. group .. "Member" .. member]
            if raidFrame then
                BBF.SetFontShadow(raidFrame.name, shadow)
                BBF.SetNameFont(raidFrame.name, font, size, outline)
                if raidFrame.statusText then
                    BBF.SetFontShadow(raidFrame.statusText, shadow)
                    raidFrame.statusText:SetFont(font, size2, outline)
                end
            end
        end
    end
    for i = 1, 4 do
        local partyFrameMember
        if PartyFrame then
            partyFrameMember = _G["PartyFrame"]["MemberFrame"..i]
        else
            partyFrameMember = _G["PartyMemberFrame"..i]
        end
        if partyFrameMember then
            BBF.SetFontShadow(partyFrameMember.bbfName, shadow)
            BBF.SetNameFont(partyFrameMember.bbfName, font, size, outline)
        end
    end
end

local function SetUnitFramesFont(font, size, outline, shadow)
    size = tonumber(size)
    local anyFailed = false
    for _, frame in ipairs(frames) do
        local newSize = size
        if frame == PetFrame or frame == TargetFrameToT or frame == FocusFrameToT then
            if newSize >= 13 then
                newSize = newSize - 3
            elseif newSize <= 10 then
                newSize = newSize - 1
            else
                newSize = newSize - 2
            end
        end
        BBF.SetFontShadow(frame.bbfName, shadow)
        if not BBF.SetNameFont(frame.bbfName, font, newSize, outline) then
            anyFailed = true
        end
        if BetterBlizzFramesDB.changeUnitFrameFontLevel then
            local _, lvlSize = PlayerLevelText:GetFont()
            BBF.SetFontShadow(PlayerLevelText, shadow)
            PlayerLevelText:SetFont(font, lvlSize, outline)
            BBF.SetFontShadow(FocusFrameTextureFrameLevelText, shadow)
            FocusFrameTextureFrameLevelText:SetFont(font, lvlSize, outline)
            BBF.SetFontShadow(TargetFrameTextureFrameLevelText, shadow)
            TargetFrameTextureFrameLevelText:SetFont(font, lvlSize, outline)
        end
        frame.bbfForcedFont = true
    end
    return not anyFailed
end


local playerManaBar = PlayerFrameManaBar
local playerHealthBar = PlayerFrameHealthBar

local petHealthBar = PetFrame.healthbar
local petManaBar = PetFrame.manabar

local targetManaBar = TargetFrameManaBar
local targetHealthBar = TargetFrameHealthBar

local focusManaBar = FocusFrameManaBar
local focusHealthBar = FocusFrameHealthBar

-- local altBar = AlternatePowerBar
-- local staggerBar = MonkStaggerBar

local statusTexts = {
    playerManaBar.LeftText,
    playerManaBar.RightText,
    playerManaBar.TextString,
    --
    playerHealthBar.LeftText,
    playerHealthBar.RightText,
    playerHealthBar.TextString,
    --
    petHealthBar.LeftText,
    petHealthBar.RightText,
    petHealthBar.TextString,
    --
    petManaBar.LeftText,
    petManaBar.RightText,
    petManaBar.TextString,
    --
    targetManaBar.LeftText,
    targetManaBar.RightText,
    targetManaBar.TextString,
    --
    targetHealthBar.LeftText,
    targetHealthBar.RightText,
    targetHealthBar.TextString,
    --
    focusManaBar.LeftText,
    focusManaBar.RightText,
    focusManaBar.TextString,
    --
    focusHealthBar.LeftText,
    focusHealthBar.RightText,
    focusHealthBar.TextString,
    --
    -- altBar.LeftText,
    -- altBar.RightText,
    -- altBar.TextString,
    -- staggerBar.LeftText,
    -- staggerBar.RightText,
    -- staggerBar.TextString,
}

local petFrames = {
    [petHealthBar.LeftText] = true,
    [petHealthBar.RightText] = true,
    [petHealthBar.TextString] = true,
    [petManaBar.LeftText] = true,
    [petManaBar.RightText] = true,
    [petManaBar.TextString] = true
}

local function SetUnitFramesValuesFont(font, size, outline, shadow)
    for _, textObject in ipairs(statusTexts) do
        if not textObject then
            BBF.Print("Nil statusText at index:", _)
        end
        local ogFont, ogSize, ogOutline = textObject:GetFont()

        local newFont = font or ogFont
        local newSize = tonumber(size or ogSize)
        local newOutline = outline or ogOutline

        if petFrames[textObject] then
            if newSize >= 12 then
                if newSize > 13 then
                    newSize = newSize - 3
                else
                    newSize = newSize - 2
                end
            else
                newSize = newSize - 1
            end
        end


        BBF.SetFontShadow(textObject, shadow)
        textObject:SetFont(newFont, newSize, newOutline)
    end
    -- Verify at least one representative text applied correctly
    BBF.SetSmallValueTextsFont(font, size, outline, shadow)

    local verifyFont = playerHealthBar.TextString:GetFont()
    return verifyFont == font
end



local function SetActionBarFonts(font, size, kbSize, outline, kbOutline, chargeSize, shadow)
    size = tonumber(size)
    kbSize = tonumber(kbSize)
    chargeSize = tonumber(chargeSize)
    -- Blizzard action bars
    local blizzButtons = {
        "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
        "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button",
        "MultiBar6Button", "MultiBar7Button", "PetActionButton"
    }

    for _, buttonPrefix in ipairs(blizzButtons) do
        for i = 1, 12 do
            local hotKeyText = _G[buttonPrefix .. i .. "HotKey"]
            if hotKeyText then
                local ogFont, ogSize, ogOutline = hotKeyText:GetFont()
                local finalOutline = kbOutline or (ogOutline ~= "NONE" and ogOutline) or ""
                BBF.SetFontShadow(hotKeyText, shadow)
                hotKeyText:SetFont((hotKeyText:GetText() == "●" and ogFont) or font or ogFont, kbSize or ogSize, finalOutline)
            end

            local macroText = _G[buttonPrefix .. i .. "Name"]
            if macroText then
                local ogFont, ogSize, ogOutline = macroText:GetFont()
                local finalOutline = outline or (ogOutline ~= "NONE" and ogOutline) or nil
                BBF.SetFontShadow(macroText, shadow)
                macroText:SetFont(font or ogFont, size or ogSize, finalOutline)
            end

            local chargeText = _G[buttonPrefix .. i .. "Count"]
            if chargeText and BetterBlizzFramesDB.actionBarChangeCharge then
                local ogFont, ogSize, ogOutline = chargeText:GetFont()
                local finalOutline = kbOutline or (ogOutline ~= "NONE" and ogOutline) or ""
                BBF.SetFontShadow(chargeText, shadow)
                chargeText:SetFont(font or ogFont, chargeSize or ogSize, finalOutline)
            end
        end
    end

    -- Dominos action bars
    local NUM_ACTIONBAR_BUTTONS = NUM_ACTIONBAR_BUTTONS or 12
    local DOMINOS_NUM_MAX_BUTTONS = 14 * NUM_ACTIONBAR_BUTTONS
    local dominosBars = {
        {name = "DominosActionButton", count = DOMINOS_NUM_MAX_BUTTONS},
        {name = "MultiBar5ActionButton", count = 12},
        {name = "MultiBar6ActionButton", count = 12},
        {name = "MultiBar7ActionButton", count = 12},
        {name = "MultiBarRightActionButton", count = 12},
        {name = "MultiBarLeftActionButton", count = 12},
        {name = "MultiBarBottomRightActionButton", count = 12},
        {name = "MultiBarBottomLeftActionButton", count = 12},
        {name = "DominosPetActionButton", count = 12},
        {name = "DominosStanceButton", count = 12},
    }

    for _, bar in ipairs(dominosBars) do
        for i = 1, bar.count do
            local hotKeyText = _G[bar.name .. i .. "HotKey"]
            if hotKeyText then
                local ogFont, ogSize, ogOutline = hotKeyText:GetFont()
                local finalOutline = kbOutline or (ogOutline ~= "NONE" and ogOutline) or ""
                BBF.SetFontShadow(hotKeyText, shadow)
                hotKeyText:SetFont((hotKeyText:GetText() == "●" and ogFont) or font or ogFont, kbSize or ogSize, finalOutline)
            end

            local macroText = _G[bar.name .. i .. "Name"]
            if macroText then
                local ogFont, ogSize, ogOutline = macroText:GetFont()
                local finalOutline = outline or (ogOutline ~= "NONE" and ogOutline) or nil
                BBF.SetFontShadow(macroText, shadow)
                macroText:SetFont(font or ogFont, size or ogSize, finalOutline)
            end

            local chargeText = _G[bar.name .. i .. "Count"]
            if chargeText and BetterBlizzFramesDB.actionBarChangeCharge then
                local ogFont, ogSize, ogOutline = chargeText:GetFont()
                local finalOutline = kbOutline or (ogOutline ~= "NONE" and ogOutline) or ""
                BBF.SetFontShadow(chargeText, shadow)
                chargeText:SetFont(font or ogFont, chargeSize or ogSize, finalOutline)
            end
        end
    end

    local verifyButton = _G["ActionButton1Name"]
    if verifyButton then
        local verifyFont = verifyButton:GetFont()
        return verifyFont == font
    end
    return true
end




local LSM = LibStub("LibSharedMedia-3.0")
local oldChatFont = nil

local combatTextFonts = {
    ["SystemFont_World"] = true,
    ["SystemFont_World_ThickOutline"] = true,
    ["CombatTextFont"] = true,
    ["CombatTextFontOutline"] = true,
}

local function HookCombatTextScaling()
    if BBF.combatTextScalingHooked or not Enum.FontStringScaleAnimationMode then return end
    if not CombatText then
        if not BBF.combatTextScalingFrame then
            BBF.combatTextScalingFrame = CreateFrame("Frame")
            BBF.combatTextScalingFrame:RegisterEvent("ADDON_LOADED")
            BBF.combatTextScalingFrame:SetScript("OnEvent", function(self, _, addon)
                if addon ~= "Blizzard_CombatText" then return end
                self:UnregisterEvent("ADDON_LOADED")
                HookCombatTextScaling()
            end)
        end
        return
    end
    if not CombatText.InitializeFontString then return end
    hooksecurefunc(CombatText, "InitializeFontString", function(_, fontString)
        local db = BetterBlizzFramesDB
        if db.changeAllFontsIngame and not db.allFontsIgnoreSCT then
            fontString:SetScaleAnimationMode(Enum.FontStringScaleAnimationMode.Vertex)
        end
    end)
    BBF.combatTextScalingHooked = true
end

function BBF.SetCustomFonts()
    local db = BetterBlizzFramesDB

    if db.changeAllFontsIngame then
        local fontName = db.allIngameFont
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)

        -- Backup function for the chat font
        local function BackupChatFont()
            if not oldChatFont then
                local chatFrame = _G["ChatFrame1"]
                local fontPath, fontSize, fontStyle = chatFrame:GetFont()
                oldChatFont = {fontPath, fontSize, fontStyle}
            end
        end

        -- Set function for the chat font
        local function SetChatFont()
            BackupChatFont() -- Ensure we backup before setting a new font
            for i = 1, NUM_CHAT_WINDOWS do
                local chatFrame = _G["ChatFrame" .. i]
                chatFrame:SetFont(fontPath, oldChatFont[2], oldChatFont[3])
            end
        end

        local function SetAllFonts()
            SetChatFont()

            local forcedFontSizes = {
                ["SystemFont_NamePlateCastBar"] = 9,
                ["SystemFont_NamePlateFixed"] = 9,
                ["SystemFont_LargeNamePlateFixed"] = 14,
                ["SystemFont_LargeNamePlate"] = 14,
                ["SystemFont_NamePlate"] = 12,
                ["SystemFont_World"] = 64,
                ["SystemFont_World_ThickOutline"] = 64,
                ["CombatTextFont"] = 64,
                ["CombatTextFontOutline"] = 64,
            }
            local ignoreCombatText = db.allFontsIgnoreSCT

            local bbpNameplateFont = BetterBlizzPlatesDB and BetterBlizzPlatesDB.useCustomFont

            local fontObjectNames = GetFonts()
            for index, fontObjectName in ipairs(fontObjectNames) do
                local FontObject = _G[fontObjectName]
                if FontObject and not (ignoreCombatText and combatTextFonts[fontObjectName])
                    and not fontObjectName:find("^BBPTextFont")
                    and not fontObjectName:find("^BBFNameFont")
                    and not (bbpNameplateFont and fontObjectName:find("NamePlate", 1, true)) then
                    local _, size, style = FontObject:GetFont()

                    if forcedFontSizes[fontObjectName] then
                        size = forcedFontSizes[fontObjectName]
                    end

                    if size > 0 then
                        FontObject:SetFont(fontPath, size, style)
                    end
                end
            end

            for _, frame in ipairs(frames) do
                local _, size, style = BBF.GetNameFont(frame.bbfName)
                BBF.SetNameFont(frame.bbfName, fontPath, size, style)
            end

            -- Override action bar hotkey font for "●" symbol
            local blizzButtons = {
                "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
                "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button",
                "MultiBar6Button", "MultiBar7Button", "PetActionButton"
            }

            for _, buttonPrefix in ipairs(blizzButtons) do
                for i = 1, 12 do
                    local hotKeyText = _G[buttonPrefix .. i .. "HotKey"]
                    if hotKeyText and hotKeyText:GetText() == "●" then
                        hotKeyText:SetFont("Fonts\\ARIALN.TTF", 12, "OUTLINE")
                    end
                end
            end
            local NUM_ACTIONBAR_BUTTONS = NUM_ACTIONBAR_BUTTONS or 12
            local DOMINOS_NUM_MAX_BUTTONS = 14 * NUM_ACTIONBAR_BUTTONS
            local dominosBars = {
                {name = "DominosActionButton", count = DOMINOS_NUM_MAX_BUTTONS},
                {name = "MultiBar5ActionButton", count = 12},
                {name = "MultiBar6ActionButton", count = 12},
                {name = "MultiBar7ActionButton", count = 12},
                {name = "MultiBarRightActionButton", count = 12},
                {name = "MultiBarLeftActionButton", count = 12},
                {name = "MultiBarBottomRightActionButton", count = 12},
                {name = "MultiBarBottomLeftActionButton", count = 12},
                {name = "DominosPetActionButton", count = 12},
                {name = "DominosStanceButton", count = 12},
            }

            for _, bar in ipairs(dominosBars) do
                for i = 1, bar.count do
                    local hotKeyText = _G[bar.name .. i .. "HotKey"]
                    if hotKeyText and hotKeyText:GetText() == "●" then
                        hotKeyText:SetFont("Fonts\\ARIALN.TTF", 12, "OUTLINE")
                    end
                end
            end
        end

        SetAllFonts()
        BBF.CastBarTimerCaller()
        if not db.allFontsIgnoreSCT then
            HookCombatTextScaling()
        end
    end

    if db.changePartyFrameFont then
        local fontName = db.partyFrameFont
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        local fontSize = db.partyFrameFontSize or 10
        local fontSize2 = db.partyFrameStatusFontSize or 10
        local outline = BBF.FontFlags(db.partyFrameFontOutline or "OUTLINE")

        SetPartyFont(fontPath, fontSize, outline, fontSize2, "partyFrameFontShadow")

        if not BBF.hookedRaidFramesFont then
            local function SetRaidFrameFont(raidFrame)
                --if raidFrame.bbfSetFont then return end
                BBF.SetFontShadow(raidFrame.name, "partyFrameFontShadow")
                BBF.SetNameFont(raidFrame.name, fontPath, fontSize, outline)
                if raidFrame.statusText then
                    BBF.SetFontShadow(raidFrame.statusText, "partyFrameFontShadow")
                    raidFrame.statusText:SetFont(fontPath, fontSize2, outline)
                end
                ---raidFrame.bbfSetFont = true
            end
            local function SetRaidFramePetFont(raidFrame)
                --if raidFrame.bbfSetFont then return end
                BBF.SetFontShadow(raidFrame.name, "partyFrameFontShadow")
                BBF.SetNameFont(raidFrame.name, fontPath, fontSize, outline)
                if raidFrame.statusText then
                    BBF.SetFontShadow(raidFrame.statusText, "partyFrameFontShadow")
                    raidFrame.statusText:SetFont(fontPath, fontSize2, outline)
                end
                ---raidFrame.bbfSetFont = true
            end
            hooksecurefunc("DefaultCompactUnitFrameSetup", SetRaidFrameFont)
            if C_CVar.GetCVar("raidOptionDisplayPets") == "1" or C_CVar.GetCVar("raidOptionDisplayMainTankAndAssist") == "1" then
                hooksecurefunc("DefaultCompactMiniFrameSetup", SetRaidFramePetFont)
                hooksecurefunc("CompactUnitFrame_SetUnit", function(frame)
                    if frame.unit and (frame.unit:match("raidpet") or frame.unit:match("target")) then
                        SetRaidFramePetFont(frame)
                    end
                end)
            end
            BBF.hookedRaidFramesFont = true
        end
    end

    local needsRetry = false

    if db.changeUnitFrameFont then
        local fontName = db.unitFrameFont
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        local fontSize = db.unitFrameFontSize or 10
        local outline = BBF.FontFlags(db.unitFrameFontOutline or "OUTLINE")

        if not SetUnitFramesFont(fontPath, fontSize, outline, "unitFrameFontShadow") then
            needsRetry = true
        end
    end

    if db.changeActionBarFont then
        local fontName = db.actionBarFont
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        local fontSize = db.actionBarFontSize or 10
        local kbSize = db.actionBarKeyFontSize or 10
        local outline = BBF.FontFlags(db.actionBarFontOutline or "OUTLINE")
        local kbOutline = BBF.FontFlags(db.actionBarKeyFontOutline or "OUTLINE")
        local chargeSize = db.actionBarChargeFontSize or 10

        if not SetActionBarFonts(fontPath, fontSize, kbSize, outline, kbOutline, chargeSize, "actionBarFontShadow") then
            needsRetry = true
        end
    end

    if db.changeUnitFrameValueFont then
        local fontName = db.unitFrameValueFont
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        local fontSize = db.unitFrameValueFontSize or 10
        local outline = BBF.FontFlags(db.unitFrameValueFontOutline or "OUTLINE")

        if not SetUnitFramesValuesFont(fontPath, fontSize, outline, "unitFrameValueFontShadow") then
            needsRetry = true
        end
    end

    -- Font files from SharedMedia may not be loaded into the VFS yet on first login.
    -- SetFont() silently fails in that case. Retry with increasing delays until it works.
    if needsRetry then
        local retryCount = BBF.fontRetryCount or 0
        if retryCount < 10 then
            BBF.fontRetryCount = retryCount + 1
            local delay = min(retryCount + 1, 5)
            C_Timer.After(delay, function()
                BBF.SetCustomFonts()
            end)
        end
    else
        BBF.fontRetryCount = 0
    end
end

local function ClassColorName(textObject, unit)
    local color = BBF.getUnitColor(unit, (BetterBlizzFramesDB.customHealthbarColors and BetterBlizzFramesDB.customColorsUnitFrames) or nil, true)
    if color then
        textObject:SetTextColor(color.r, color.g, color.b)
    else
        textObject:SetTextColor( 1, 0.8196, 0)
    end
end

local unitToArenaName = {
    ["party1"] = "Party 1",
    ["party2"] = "Party 2",
    ["arena1"] = "Arena 1",
    ["arena2"] = "Arena 2",
    ["arena3"] = "Arena 3",
}

local function GetArenaUnitName(unit)
    for arenaUnit, arenaName in pairs(unitToArenaName) do
        if UnitIsUnit(unit, arenaUnit) then
            return arenaName
        end
    end
    return nil
end

local function SetArenaNameUnitFrame(frame, unit, textObject)
    local unitGUID = UnitGUID(unit)
    local unitID = GetArenaUnitName(unit)
    local specName = GetSpecName(unitGUID)
    local nameText

    -- Check if the unit is the player or a party member
    if UnitIsUnit(unit, "player") or not UnitIsPlayer(unit) then
        nameText = UnitName(unit) -- Show default target name
    elseif targetAndFocusArenaNamePartyOverride and unitID and string.match(unitID, "Party") then
        nameText = unitID -- Show "Party 1" or "Party 2"
    else
        -- Construct the nameText based on specName and unitID settings
        if specName and showSpecName and showArenaID and unitID then
            local arenaNumber = string.match(unitID, "%d+")
            nameText = specName .. " " .. (arenaNumber or "")
        elseif specName and showSpecName then
            nameText = specName
        elseif showArenaID and unitID then
            nameText = unitID
        else
            nameText = (removeRealmNames and GetNameWithoutRealm(frame)) or UnitName(unit)
        end
    end

    -- Update the text object with the nameText if available
    if nameText then
        textObject:SetText(nameText)
        if classColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

local function PlayerFrameNameChanges(frame)
    frame.name:SetAlpha(0)
    if not frame.unit then return end
    local unit = frame.unit
    if hidePlayerName then
        frame.bbfName:SetText("")
        return
    end
    if not changeUnitFrameFont then
        BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.name))
    end
    if classColorTargetNames then
        ClassColorName(frame.bbfName, unit)
    end
    if classColorLevelText then
        local class = UnitClassBase(unit)
        local classColor = BBF.GetClassColor(class)
        PlayerLevelText:SetTextColor(classColor.r, classColor.g, classColor.b)
    end
end
C_Timer.After(1, function()
    PlayerFrameNameChanges(PlayerFrame)
end)
hooksecurefunc("PlayerFrame_OnEvent", function()
    PlayerFrameNameChanges(PlayerFrame)
end)


local function TargetFrameNameChanges(frame)
    frame.name:SetAlpha(0)
    if not frame.unit then return end
    local unit = frame.unit

    if not changeUnitFrameFont then
        BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.name))
    end

    if targetAndFocusArenaNames and IsActiveBattlefieldArena() then
        SetArenaNameUnitFrame(frame, unit, frame.bbfName)
    else
        if hideTargetName then
            frame.bbfName:SetText("")
            return
        end
        if removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(TargetFrame.name, "SetText", function(self)
    TargetFrameNameChanges(TargetFrame)
end)

if TargetFrame_CheckLevel then
    hooksecurefunc("TargetFrame_CheckLevel", function()
        if not classColorLevelText then return end
        if UnitIsPlayer("target") then
            ClassColorName(TargetFrameTextureFrameLevelText, "target")
        end
        if UnitExists("focus") and UnitIsPlayer("focus") then
            ClassColorName(FocusFrameTextureFrameLevelText, "focus")
        end
    end)
else
    local function ClassColorLevelText(frame)
        if not classColorLevelText or not UnitIsPlayer(frame.unit) then return end
        if frame == TargetFrame then
            ClassColorName(TargetFrameTextureFrameLevelText, frame.unit)
        elseif frame == FocusFrame then
            ClassColorName(FocusFrameTextureFrameLevelText, frame.unit)
        end
    end
    hooksecurefunc(TargetFrame, "CheckLevel", ClassColorLevelText)
    hooksecurefunc(FocusFrame, "CheckLevel", ClassColorLevelText)
    -- hooksecurefunc("PlayerFrame_UpdateLevel", function()
    --     if not classColorLevelText then return end
    --     ClassColorName(PlayerLevelText, "player")
    -- end)
end
hooksecurefunc("PlayerFrame_OnEvent", function()
    if not classColorLevelText then return end
    ClassColorName(PlayerLevelText, "player")
end)




local function PetFrameNameChanges(frame)
    frame.name:SetAlpha(0)
    if not frame.unit then return end
    local unit = frame.unit

    if hidePetName then
        frame.bbfName:SetText("")
        return
    end
    if not changeUnitFrameFont then
        BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.name))
    end
    frame.bbfName:SetText(frame.name:GetText())
    if classColorTargetNames then
        ClassColorName(frame.bbfName, unit)
    end
end

hooksecurefunc(PetFrame.name, "SetText", function(self)
    PetFrameNameChanges(PetFrame)
end)







local function FocusFrameNameChanges(frame)
    frame.name:SetAlpha(0)
    if not frame.unit then return end
    local unit = frame.unit

    if classColorLevelText and UnitIsPlayer(unit) then
        local class = UnitClassBase(unit)
        local classColor = BBF.GetClassColor(class)
        FocusFrameTextureFrameLevelText:SetTextColor(classColor.r, classColor.g, classColor.b)
    end

    if not changeUnitFrameFont then
        BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.name))
    end

    if targetAndFocusArenaNames and IsActiveBattlefieldArena() then
        SetArenaNameUnitFrame(frame, unit, frame.bbfName)
    else
        if hideFocusName then
            frame.bbfName:SetText("")
            return
        end
        if removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(FocusFrame.name, "SetText", function()
    FocusFrameNameChanges(FocusFrame)
end)

local factionNameHooked
function BBF.HookFactionNameColor()
    if factionNameHooked or not (classColorTargetNames) then return end
    if TargetFrame_CheckFaction then
        hooksecurefunc("TargetFrame_CheckFaction", function(self)
            if not (classColorTargetNames) then return end
            if self == TargetFrame then
                TargetFrameNameChanges(self)
            elseif self == FocusFrame then
                FocusFrameNameChanges(self)
            end
        end)
    else
        hooksecurefunc(TargetFrame, "CheckFaction", function(self)
            if classColorTargetNames then TargetFrameNameChanges(self) end
        end)
        hooksecurefunc(FocusFrame, "CheckFaction", function(self)
            if classColorTargetNames then FocusFrameNameChanges(self) end
        end)
    end
    factionNameHooked = true
end

local function TargetFrameToTNameChanges(frame)
    frame.name:SetAlpha(0)
    if not frame.unit then return end
    local unit = frame.unit

    if not changeUnitFrameFont then
        BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.name))
    end

    if targetAndFocusArenaNames and IsActiveBattlefieldArena() then
        SetArenaNameUnitFrame(frame, unit, frame.bbfName)
    else
        if hideTargetToTName then
            frame.bbfName:SetText("")
            return
        end
        if removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(TargetFrameToTTextureFrameName, "SetText", function()
    TargetFrameToTNameChanges(TargetFrameToT)
end)

local function FocusFrameToTNameChanges(frame)
    frame.name:SetAlpha(0)
    if not frame.unit then return end
    local unit = frame.unit

    if not changeUnitFrameFont then
        BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.name))
    end

    if targetAndFocusArenaNames and IsActiveBattlefieldArena() then
        SetArenaNameUnitFrame(frame, unit, frame.bbfName)
    else
        if hideFocusToTName then
            frame.bbfName:SetText("")
            return
        end
        if removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(FocusFrameToTTextureFrameName, "SetText", function()
    FocusFrameToTNameChanges(FocusFrameToT)
end)


local function ResetTextColors()
    -- Table of frames to process
    local frames = {
        PlayerFrame,
        PetFrame,
        TargetFrame,
        FocusFrame,
        TargetFrameToT,
        FocusFrameToT,
    }

    -- Iterate through each frame and reset the text color
    for _, frame in pairs(frames) do
        if frame and frame.name then
            frame.bbfName:SetTextColor(1, 0.8196, 0)
        end
    end
end


function BBF.AllNameChanges()
    ResetTextColors()
    BBF.UpdateUserTargetSettings()
    BBF.HookFactionNameColor()
    BBF.PartyNameChange()

    PlayerFrameNameChanges(PlayerFrame)
    PetFrameNameChanges(PetFrame)
    TargetFrameNameChanges(TargetFrame)
    FocusFrameNameChanges(FocusFrame)
    TargetFrameToTNameChanges(TargetFrameToT)
    FocusFrameToTNameChanges(FocusFrameToT)

    if not GetCVarBool("useCompactPartyFrames") then
        for i = 1, 4 do
            local partyFrameMember
            if PartyFrame then
                partyFrameMember = _G["PartyFrame"]["MemberFrame"..i]
            else
                partyFrameMember = _G["PartyMemberFrame"..i]
            end
            if partyFrameMember then
                PartyFrameNameChange(partyFrameMember)
            end
        end
    end

    if classColorLevelText then
        if UnitIsPlayer("target") then ClassColorName(TargetFrameTextureFrameLevelText, "target") end
        if UnitIsPlayer("focus") then ClassColorName(FocusFrameTextureFrameLevelText, "focus") end
        ClassColorName(PlayerLevelText, "player")
        BBF.colorLvl = true
    elseif BBF.colorLvl then
        PlayerLevelText:SetTextColor(1, 0.81960791349411, 0)
        for _, frame in ipairs({ TargetFrame, FocusFrame }) do
            if frame and frame.unit and UnitExists(frame.unit) then
                if TargetFrame_CheckLevel then
                    TargetFrame_CheckLevel(frame)
                else
                    frame:CheckLevel()
                end
            end
        end
        BBF.colorLvl = nil
    end
end


-- FIX FOR CLASSIC

local function ColorTargetLevelText(frame)
    local db = BetterBlizzFramesDB
    if db.unitFrameFontColorLvlDifficulty and UnitLevel(frame.unit) ~= UnitLevel("player") then return end
    frame.levelText:SetVertexColor(unpack(db.unitFrameFontColorRGB))
end

function BBF.FontColors()
    local db = BetterBlizzFramesDB
    if db.changeUnitFrameFont and db.unitFrameFontColor then
        local color = db.unitFrameFontColorRGB
        local unitFrameFonts = {
            PlayerFrame,
            TargetFrame,
            TargetFrameToT,
            FocusFrame,
            FocusFrameToT,
        }
        for _, frame in ipairs(unitFrameFonts) do
            if frame.bbfName then
                frame.bbfName:SetVertexColor(unpack(color))
            end
        end
    end
    if db.changeUnitFrameFont and db.unitFrameFontColorLvl then
        local color = db.unitFrameFontColorRGB
        PlayerLevelText:SetVertexColor(unpack(color))
        ColorTargetLevelText(TargetFrame)
        ColorTargetLevelText(FocusFrame)
        if not BBF.UnitFrameFontColorHook then
            hooksecurefunc(PlayerLevelText, "SetVertexColor", function(self, r, g, b, a)
                if self.changing then return end
                self.changing = true
                PlayerLevelText:SetVertexColor(unpack(BetterBlizzFramesDB.unitFrameFontColorRGB))
                self.changing = false
            end)
            if TargetFrame_CheckLevel then
                hooksecurefunc("TargetFrame_CheckLevel", ColorTargetLevelText)
            else
                hooksecurefunc(TargetFrame, "CheckLevel", ColorTargetLevelText)
                hooksecurefunc(FocusFrame, "CheckLevel", ColorTargetLevelText)
            end
            BBF.UnitFrameFontColorHook = true
        end
    end

    if db.changePartyFrameFont and db.partyFrameFontColor then
        local color = db.partyFrameFontColorRGB
        local partyFrameFonts = {
            CompactRaidFrame1,
            CompactRaidFrame2,
            CompactRaidFrame3,
            CompactRaidFrame4,
            CompactRaidFrame5
        }
        if PartyFrame then
            for i = 1, 4 do
                table.insert(partyFrameFonts, _G["PartyFrame"]["MemberFrame"..i])
            end
        else
            for i = 1, 4 do
                table.insert(partyFrameFonts, _G["PartyMemberFrame"..i])
            end
        end
        for _, frame in ipairs(partyFrameFonts) do
            if frame.bbfName then
                frame.bbfName:SetVertexColor(unpack(color))
            elseif frame.name then
                frame.name:SetVertexColor(unpack(color))
            end
        end
    end

    if db.changeUnitFrameValueFont and db.unitFrameValueFontColor then
        local color = db.unitFrameValueFontColorRGB
        local unitFrameValueFonts = {
            PlayerFrame.HealthBar,
            PlayerFrame.manabar,
            TargetFrame.healthbar,
            TargetFrame.PowerBar,
            FocusFrame.healthbar,
            FocusFrame.manabar,        }
        if PartyFrame then
            for i = 1, 4 do
                table.insert(unitFrameValueFonts, _G["PartyFrame"]["MemberFrame"..i].healthbar)
                table.insert(unitFrameValueFonts, _G["PartyFrame"]["MemberFrame"..i].ManaBar)
            end
        else
            for i = 1, 4 do
                table.insert(unitFrameValueFonts, _G["PartyMemberFrame"..i].healthbar)
                table.insert(unitFrameValueFonts, _G["PartyMemberFrame"..i].ManaBar)
            end
        end
        for _, frame in ipairs(unitFrameValueFonts) do
            if frame.LeftText then frame.LeftText:SetVertexColor(unpack(color)) end
            if frame.RightText then frame.RightText:SetVertexColor(unpack(color)) end
            if frame.TextString then frame.TextString:SetVertexColor(unpack(color)) end
            if frame.CenterText then frame.CenterText:SetVertexColor(unpack(color)) end
            if frame.ManaBarText then frame.ManaBarText:SetVertexColor(unpack(color)) end
        end
    end

    if db.changeActionBarFont and db.actionBarFontColor and not db.hideActionBarHotKey then
        local color = db.actionBarFontColorRGB
        local function isBlizzardWhite(r)
            return math.abs(r - 0.6) < 0.01
        end
        local function setColor(name)
            local frame = _G[name]
            if frame and frame.SetVertexColor then
                frame:SetVertexColor(unpack(color))
                if not frame.colorHook then
                    hooksecurefunc(frame, "SetVertexColor", function(self, r, g, b, a)
                        if frame.changing then return end
                        frame.changing = true
                        if isBlizzardWhite(r) then
                            frame:SetVertexColor(unpack(BetterBlizzFramesDB.actionBarFontColorRGB))
                        end
                        frame.changing = false
                    end)
                    frame.colorHook = true
                end
            end
        end

        local prefixes = {
            "ActionButton",
            "MultiBarBottomLeftButton",
            "MultiBarBottomRightButton",
            "MultiBarRightButton",
            "MultiBarLeftButton",
            "MultiBar5Button",
            "MultiBar6Button",
            "MultiBar7Button",
            "PetActionButton"
        }

        local suffixes = { "HotKey", "Name", "Count" }

        for i = 1, 12 do
            for _, prefix in ipairs(prefixes) do
                for _, suffix in ipairs(suffixes) do
                    setColor(prefix .. i .. suffix)
                end
            end
        end
    end
end