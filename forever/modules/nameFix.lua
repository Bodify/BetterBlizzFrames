local specIDToName = {
    -- Death Knight
    [250] = "Blood", [251] = "Frost", [252] = "Unholy",
    -- Demon Hunter
    [577] = "Havoc", [581] = "Vengeance", [1480] = "Devourer",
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
    [577] = "Havoc", [581] = "Vengeance", [1480] = "Devourer",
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
local removeRealmNamesParty
local classColorFrames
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
local centerNames
local playerFrameOCD
local function OCDTweaksOn()
    do return false end
    return BetterBlizzFramesDB.playerFrameOCD
end
local playerFrameOCDTextureBypass
local hidePlayerName
local showPlayerSecondName
local hidePetName
local isAddonLoaded = C_AddOns.IsAddOnLoaded
local changeUnitFrameFont
local changePartyFrameFont
local targetAndFocusArenaNamePartyOverride
local forceCenterNameSetting
local rpNames
local rpNamesFirst
local rpNamesLast
local rpNamesColor
local showLastNameNpc
local classColorPartyNames
local customColorTargetNames
local customColorPartyNames
local forceFitNames

local function GetRPNameColor(unit)
    if not UnitExists(unit) then return end
    if issecretvalue(UnitGUID(unit)) or issecretvalue(UnitName(unit)) then return end
    local characterID = TRP3_NameUtil and TRP3_NameUtil.GetQualifiedName(unit)
    if not characterID then return end
    local player = AddOn_TotalRP3 and AddOn_TotalRP3.Player and AddOn_TotalRP3.Player.CreateFromCharacterID(characterID)
    if player then
        local color = player:GetCustomColorForDisplay()
        if color then
            local r, g, b = color:GetRGB()
            return r, g, b
        end
    end
end

local function RPNamesReady()
    return rpNames and TRP3_API and TRP3_API.profile.getPlayerCurrentProfile() ~= nil
end

local function SetRPName(name, unit)
    local baseName = UnitName(unit)
    local baseGUID = UnitGUID(unit)
    if issecretvalue(baseName) or issecretvalue(baseGUID) then
        name:SetText(baseName)
        return
    end
    local fullName = TRP3_API.r.name(unit) or ""
    if rpNamesFirst == rpNamesLast then
        name:SetText(fullName)
        return
    end
    local characterID = TRP3_NameUtil.GetQualifiedName(unit)
    local player = characterID and AddOn_TotalRP3.Player.CreateFromCharacterID(characterID)
    local part = player and (rpNamesFirst and player:GetFirstName() or rpNamesLast and player:GetLastName())
    if part and strtrim(part) ~= "" then
        name:SetText(part)
    else
        name:SetText(fullName)
    end
end

function BBF.UpdateUserTargetSettings()
    hidePartyNames = BetterBlizzFramesDB.hidePartyNames
    hidePartyRoles = BetterBlizzFramesDB.hidePartyRoles
    removeRealmNames = BetterBlizzFramesDB.removeRealmNames
    removeRealmNamesParty = removeRealmNames or BetterBlizzFramesDB.removeRealmNamesParty
    classColorPartyNames = BetterBlizzFramesDB.classColorPartyNames
    classColorFrames = BetterBlizzFramesDB.classColorFrames
    classColorTargetNames = BetterBlizzFramesDB.classColorTargetNames
    customColorTargetNames = BetterBlizzFramesDB.customHealthbarColors and BetterBlizzFramesDB.customColorsUnitFramesNames and BetterBlizzFramesDB.customColorsUnitFrames
    customColorPartyNames = BetterBlizzFramesDB.customHealthbarColors and BetterBlizzFramesDB.customColorsRaidFramesNames and BetterBlizzFramesDB.customColorsUnitFrames
    forceFitNames = BetterBlizzFramesDB.forceFitNames
    showSpecName = BetterBlizzFramesDB.showSpecName
    shortArenaSpecName = BetterBlizzFramesDB.shortArenaSpecName
    showArenaID = BetterBlizzFramesDB.showArenaID
    targetAndFocusArenaNames = BetterBlizzFramesDB.arenaNames and BetterBlizzFramesDB.targetAndFocusArenaNames
    partyArenaNames = BetterBlizzFramesDB.arenaNames and BetterBlizzFramesDB.partyArenaNames
    hideTargetName = BetterBlizzFramesDB.hideTargetName
    hideFocusName = BetterBlizzFramesDB.hideFocusName
    hideTargetToTName = BetterBlizzFramesDB.hideTargetToTName
    hideFocusToTName = BetterBlizzFramesDB.hideFocusToTName
    classColorLevelText = BetterBlizzFramesDB.classColorTargetNames and BetterBlizzFramesDB.classColorLevelText
    local noPortrait = BBF.NoPortraitOnUnitFrames and BBF.NoPortraitOnUnitFrames()
    centerNames = BetterBlizzFramesDB.centerNames or BetterBlizzFramesDB.classicFrames or noPortrait
    forceCenterNameSetting = BetterBlizzFramesDB.classicFrames or noPortrait
    playerFrameOCD = OCDTweaksOn() and not BetterBlizzFramesDB.playerFrameOCDTextureBypass
    playerFrameOCDTextureBypass = BetterBlizzFramesDB.playerFrameOCDTextureBypass
    hidePlayerName = BetterBlizzFramesDB.hidePlayerName
    showPlayerSecondName = BetterBlizzFramesDB.showPlayerSecondName
    hidePetName = BetterBlizzFramesDB.hidePetName
    changeUnitFrameFont = BetterBlizzFramesDB.changeUnitFrameFont
    changePartyFrameFont = BetterBlizzFramesDB.changePartyFrameFont
    targetAndFocusArenaNamePartyOverride = BetterBlizzFramesDB.targetAndFocusArenaNamePartyOverride
    rpNames = BetterBlizzFramesDB.rpNames
    rpNamesFirst = BetterBlizzFramesDB.rpNamesFirst
    rpNamesLast = BetterBlizzFramesDB.rpNamesLast
    rpNamesColor = BetterBlizzFramesDB.rpNamesColor
    showLastNameNpc = BetterBlizzFramesDB.showLastNameNpc
end

local function NameUnitForFrame(frame)
    if frame == PlayerFrame then
        return "player"
    elseif frame == TargetFrame or frame == TargetFrameToT then
        return "target"
    elseif frame == FocusFrame or frame == FocusFrameToT then
        return "focus"
    elseif frame == PetFrame then
        return "pet"
    end
end

local function NameCenterForced(unit)
    return BetterBlizzFramesDB.classicFrames or (BBF.HasNoPortrait and BBF.HasNoPortrait(unit))
end

local function NameCentered(unit)
    return BetterBlizzFramesDB.centerNames or NameCenterForced(unit)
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

local NAME_SIZE = {
    [PlayerFrame] = { 96, 12 },
    [TargetFrame] = { 90, 12 },
    [FocusFrame] = { 90, 12 },
    [TargetFrameToT] = { 68, 10 },
    [FocusFrameToT] = { 68, 10 },
    [PetFrame] = { 68, 10 },
}
local PARTY_NAME_SIZE = { 57, 10 }

local function NameSize(frame)
    local size = NAME_SIZE[frame] or PARTY_NAME_SIZE
    return size[1], size[2]
end

local NO_PORTRAIT_NAME_SHRINK = -33

local function NoPortraitMainFrame(frame)
    if frame ~= PlayerFrame and frame ~= TargetFrame and frame ~= FocusFrame then return false end
    return BBF.HasNoPortrait and BBF.HasNoPortrait(NameUnitForFrame(frame)) and true or false
end

local function NoPortraitNameWidth(frame)
    if not NoPortraitMainFrame(frame) then return end
    local playerWidth = PlayerFrame.bbfNameBaseWidth or frame.bbfNameBaseWidth
    return playerWidth and playerWidth + 1 + NO_PORTRAIT_NAME_SHRINK
end

local function DefaultNameWidth(frame)
    local noPortraitWidth = NoPortraitNameWidth(frame)
    if noPortraitWidth then
        return noPortraitWidth
    end
    if frame == PlayerFrame then
        return 122
    end
    if frame.PartyMemberOverlay and frame.bbfNameBaseWidth then
        if frame.bbfPartyNameWidth then
            return frame.bbfPartyNameWidth
        end
        return frame.bbfNameBaseWidth + 12
    end
    return frame.bbfNameBaseWidth
end

local classicNameShrink = {
    [PlayerFrame] = 8,
    [TargetFrame] = 4,
    [FocusFrame] = 4,
}

local function GetNameWidth(frame)
    local width = DefaultNameWidth(frame)
    local shrink = classicNameShrink[frame]
    if width and shrink and BetterBlizzFramesDB and BetterBlizzFramesDB.classicFrames
        and not BBF.ClassicStyleAddon() and not (BBF.HasNoPortrait and BBF.HasNoPortrait(NameUnitForFrame(frame))) then
        return width - shrink
    end
    return width
end

local function ApplyNameWidth(frame)
    local fontString = frame and frame.bbfName
    if not fontString or not frame.bbfNameBaseWidth then return end
    local width = GetNameWidth(frame)
    fontString:SetWidth(width)
    if fontString.bbfFitWidth then
        fontString.bbfFitWidth = width
    end
end

local function CenterPlayerSpec()
    local healthBar = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer
    local noPortrait = BBF.HasNoPortrait("player")
    local forceCenter = NameCenterForced("player")
    if OCDTweaksOn() and not BetterBlizzFramesDB.playerFrameOCDTextureBypass and not forceCenter then
        return "TOP", healthBar, "TOP", 0, 14.5, "CENTER"
    end
    if noPortrait then
        return "TOP", healthBar, "TOP", (forceCenter and 1.5 or 0) - 1, 14, "CENTER"
    end
    local xPos = 0
    local yPos = forceCenter and 10.5 or 14.5
    if BetterBlizzFramesDB.classicFrames and BBF.BigPlayerHealthbar() then
        yPos = yPos - 10
    end
    return "TOP", healthBar, "TOP", xPos, yPos, "CENTER"
end

local function CenterXSpec(healthBar, ToT, pet, unit)
    local noPortrait = BBF.HasNoPortrait(unit)
    local forceCenter = NameCenterForced(unit)
    local justify = (BetterBlizzFramesDB.classicFrames and ToT) and "LEFT" or "CENTER"
    local xPos = (pet and noPortrait and 16) or (ToT and noPortrait and 0) or (ToT and (forceCenter and 8 or -2)) or (forceCenter and 0) or noPortrait and -1 or -0.5
    local yPos = (noPortrait and ((pet and 2) or 13)) or ((pet and forceCenter) and 2 or pet and 2) or ToT and (forceCenter and -18 or 12) or (forceCenter and 10 or 14)
    if ToT and noPortrait then
        xPos = xPos -1
    elseif noPortrait and not pet then
        xPos = xPos - 1
    elseif BetterBlizzFramesDB.classicFrames and not ToT and not pet then
        xPos = 2.5
    end
    if pet and noPortrait then
        local petX, petY = 1.5, 22
        if BetterBlizzFramesDB.noPortraitPixelBorder then
            petX, petY = 0, 23
        end
        return "CENTER", PetFrameTexture, "CENTER", petX, petY, justify
    end
    return pet and "BOTTOM" or "TOP", healthBar, "TOP", xPos, yPos, justify
end

local function MiniNameSpec(frame, db)
    if not BBF.IsMiniFrame(frame) then return end
    if frame == PlayerFrame then
        return "LEFT", PlayerFrame.PlayerFrameContainer, "TOP", -16, -26, "LEFT", 180
    end
    if frame == TargetFrame or frame == FocusFrame then
        return "RIGHT", frame.TargetFrameContainer.Portrait, "LEFT", -9, 10, "RIGHT", 180
    end
end

local function GetBaseNameSpec(frame)
    local db = BetterBlizzFramesDB
    if not db or not BBF.HasNoPortrait or BBF.ClassicStyleAddon() then return end
    local unit = NameUnitForFrame(frame)
    local ToT = frame == TargetFrameToT or frame == FocusFrameToT
    if not ToT and frame ~= PetFrame and MiniNameSpec(frame, db) then
        return MiniNameSpec(frame, db)
    end
    if frame == PetFrame then
        if NameCentered(unit) then
            return CenterXSpec(PetFrameHealthBar, true, true, unit)
        end
        return
    end
    if not NameCenterForced(unit) then return end
    local mirrored = db.mirroredNames and not db.centerNames and not ToT and frame ~= PlayerFrame
    if NameCentered(unit) then
        if frame == PlayerFrame then
            local point, relativeTo, relativePoint, xPos, yPos, justify = CenterPlayerSpec()
            if db.mirroredNames and not db.centerNames then
                justify = "LEFT"
            end
            return point, relativeTo, relativePoint, xPos, yPos, justify
        end
        local owner = unit == "target" and TargetFrame or FocusFrame
        if ToT then
            return CenterXSpec(owner.totFrame.HealthBar, true, nil, unit)
        end
        if BBF.HasNoPortrait(unit) and not db.noPortraitPixelBorder and BBF.GetHealthbarMirror and BBF.GetHealthbarMirror(owner) then
            return "TOP", BBF.HealthBar(owner), "TOP", -4, 14, mirrored and "RIGHT" or "CENTER"
        end
        local point, relativeTo, relativePoint, xPos, yPos, justify = CenterXSpec(owner.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer, nil, nil, unit)
        return point, relativeTo, relativePoint, xPos, yPos, mirrored and "RIGHT" or justify
    end
    if mirrored then
        return "TOPRIGHT", frame.TargetFrameContent.TargetFrameContentMain.ReputationColor, "TOPRIGHT", -12 + (frame.bbfNameBgShiftX or 0), (OCDTweaksOn() and -2.5 or -1) + (frame.bbfNameBgShiftY or 0), "RIGHT"
    end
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
    if not db then return false end
    if db.centerNames then return true end
    return db.mirroredNames and (key == "player" or key == "target" or key == "focus") or false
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

local function BigNameOnTopOffset(frame)
    local db = BetterBlizzFramesDB
    if not db then return 0 end
    if frame == TargetFrameToT or frame == FocusFrameToT then
        local unit = frame == TargetFrameToT and "target" or "focus"
        local mode = BBF.TotBigMode and BBF.TotBigMode(unit)
        if not mode or (BBF.ClassicToTActive and BBF.ClassicToTActive(unit)) then return 0 end
        if db.biggerHealthbarsNameInside then
            return mode == "reduced" and 2 or 0
        end
        return mode == "reduced" and 3 or 14
    end
    if frame == PetFrame then
        if BBF.ClassicBigPet and BBF.ClassicBigPet() then
            return 12
        end
        local mode = BBF.PetBigMode and BBF.PetBigMode()
        if not mode then return 0 end
        if mode == "big" then return db.biggerHealthbarsNameInside and 0 or 13 end
        return 3
    end
    if frame ~= PlayerFrame and frame ~= TargetFrame and frame ~= FocusFrame then return 0 end
    if BBF.BigHealthbarReduced and BBF.BigHealthbarReduced(frame) then
        return db.biggerHealthbarsNameInside and -6 or 9
    end
    if db.biggerHealthbarsNameInside then return 0 end
    if not (BBF.BigHealthbarOn and BBF.BigHealthbarOn(frame)) then return 0 end
    if db.classicFrames then return 16 end
    if BBF.HasNoPortrait(NameUnitForFrame(frame)) then return 0 end
    return 20
end

local function MirroredNameShift(frame, db)
    if not db or not db.mirroredNames or db.centerNames then return 0 end
    local main = frame == TargetFrame or frame == FocusFrame
    if not main and frame ~= PlayerFrame then return 0 end
    local unit = NameUnitForFrame(frame)
    if MiniNameSpec(frame, db) or (BBF.HasNoPortrait and BBF.HasNoPortrait(unit)) then return 0 end
    if BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit) then
        return main and -7 or 0
    end
    return main and -2 or 2
end

local function FollowAddonName(fontString, name)
    fontString:ClearAllPoints()
    fontString:SetWordWrap(false)
    if fontString.SetMaxLines then
        fontString:SetMaxLines(0)
    end
    fontString.bbfMultiLine = nil
    fontString:SetPoint("TOPLEFT", name, "TOPLEFT", 0, 0)
    fontString:SetPoint("BOTTOMRIGHT", name, "BOTTOMRIGHT", 0, 0)
    fontString:SetJustifyV(name:GetJustifyV())
    local justify = name:GetJustifyH()
    if fontString.bbfLaidJustify ~= justify then
        fontString.bbfLaidJustify = justify
        fontString:SetJustifyH(justify)
        local text = fontString:GetText()
        fontString:SetText("")
        fontString:SetText(text)
    end
end

local function LayoutName(frame)
    local fontString = frame and frame.bbfName
    local name = frame and (frame.name or frame.Name)
    local key = layoutKeys[frame]
    if not fontString or not name or not key then return end
    if not fontString.bbfPixelRounded and fontString.SetRoundLayoutToNearestPixel and not InCombatLockdown() then
        fontString.bbfPixelRounded = true
        fontString:SetRoundLayoutToNearestPixel(true)
    end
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
    if BBF.ClassicStyleAddon() and not (db and db.moveNames) then
        FollowAddonName(fontString, name)
        return
    end
    local prefix = db and db.moveNames and movePrefix[key]
    local dx, dy = prefix and tonumber(db[prefix .. "X"]) or 0, prefix and tonumber(db[prefix .. "Y"]) or 0
    dx = dx + MirroredNameShift(frame, db)
    local nameBox = BBF.NameAreaBox and BBF.NameAreaBox(frame)
    if nameBox then
        local dw = (prefix and tonumber(db[prefix .. "Width"]) or 0) + (NoPortraitMainFrame(frame) and NO_PORTRAIT_NAME_SHRINK or 0)
        local justify = prefix and not NameAlignForced(key) and alignJustify[db[prefix .. "Align"]]
        if not justify then
            if db.centerNames then
                justify = "CENTER"
            elseif db.mirroredNames and frame == PlayerFrame then
                justify = "LEFT"
            elseif db.mirroredNames and (frame == TargetFrame or frame == FocusFrame) then
                justify = "RIGHT"
            elseif NameCenterForced(NameUnitForFrame(frame)) then
                justify = "CENTER"
            else
                justify = name:GetJustifyH()
            end
        end
        local left = justify == "RIGHT" and dw or justify == "CENTER" and dw / 2 or 0
        local multiLine = prefix and db[prefix .. "MultiLine"] and true or false
        local edge = prefix and db[prefix .. "GrowDown"] and "TOP" or "BOTTOM"
        local boxHeight = nameBox.bbfHeight
        fontString:ClearAllPoints()
        fontString:SetWordWrap(multiLine)
        if fontString.SetMaxLines then
            fontString:SetMaxLines(multiLine and 3 or 0)
        end
        fontString.bbfMultiLine = multiLine or nil
        if multiLine then
            dy = dy + MultiLineNudge(fontString, boxHeight, edge)
        end
        local boxWidth = nameBox:GetWidth()
        if issecretvalue(boxWidth) then boxWidth = nil end
        local scale = BBF.GetNameMoveScale and BBF.GetNameMoveScale(prefix) or 1
        local x1, y1, x2, y2 = dx - left, dy, dx + dw - left, dy
        local nudgeLeft, nudgeRight = BBF.NameCenterNudge(nameBox, fontString, justify)
        x1, x2 = x1 + nudgeLeft, x2 + nudgeRight
        if BBF.SetNameMoveScale then
            BBF.SetNameMoveScale(fontString, scale)
        end
        if scale ~= 1 then
            x1, y1, x2, y2 = BBF.ScaleNameBox(justify, boxWidth and boxWidth + dw, not multiLine and boxHeight, scale, x1, y1, x2, y2)
        end
        if multiLine then
            fontString:SetPoint(edge .. "LEFT", nameBox, edge .. "LEFT", x1, y1)
            fontString:SetPoint(edge .. "RIGHT", nameBox, edge .. "RIGHT", x2, y2)
            fontString:SetHeight(0)
        else
            fontString:SetPoint("TOPLEFT", nameBox, "TOPLEFT", x1, y1)
            fontString:SetPoint("BOTTOMRIGHT", nameBox, "BOTTOMRIGHT", x2, y2)
        end
        if fontString.bbfFitWidth and boxWidth and boxWidth > 0 then
            fontString.bbfFitWidth = boxWidth + dw
        end
        fontString:SetJustifyV(name:GetJustifyV())
        if fontString.bbfLaidJustify ~= justify then
            fontString.bbfLaidJustify = justify
            fontString:SetJustifyH(justify)
            local text = fontString:GetText()
            fontString:SetText("")
            fontString:SetText(text)
        end
        return
    end
    dy = dy + BigNameOnTopOffset(frame)
    local multiLine = prefix and db[prefix .. "MultiLine"] and true or false
    local edge = prefix and db[prefix .. "GrowDown"] and "TOP" or "BOTTOM"
    local dw = prefix and tonumber(db[prefix .. "Width"]) or 0
    local scale = BBF.GetNameMoveScale and BBF.GetNameMoveScale(prefix) or 1
    local height = frame.bbfNameBaseHeight
    local width = GetNameWidth(frame)
    local point, relativeTo, relativePoint, xPos, yPos, justify, specWidth = GetBaseNameSpec(frame)
    width = specWidth or width
    justify = prefix and not NameAlignForced(key) and alignJustify[db[prefix .. "Align"]] or justify or name:GetJustifyH()
    if frame == PlayerFrame and db and db.mirroredNames and not db.centerNames then
        justify = "LEFT"
    end
    if not point and db and not NameCenterForced(NameUnitForFrame(frame)) then
        if frame == TargetFrameToT or frame == FocusFrameToT then
            local classicToT = BBF.ClassicToTActive and BBF.ClassicToTActive(frame == TargetFrameToT and "target" or "focus")
            dx = dx + 2
            if classicToT then
                dy = dy - 27
            end
            local ownAlign = prefix and not NameAlignForced(key) and alignJustify[db[prefix .. "Align"]]
            if not ownAlign then
                justify = "CENTER"
            end
        elseif db.mirroredNames and not db.centerNames and (frame == TargetFrame or frame == FocusFrame) then
            justify = "RIGHT"
        end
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
        if frame == PlayerFrame then
            dx = dx - 0.5
        end
        local nudged = not BBF.ClassicStyleAddon()
        if nudged and frame == PetFrame then
            dx = dx + 2
            dy = dy - 0.5
        end
        if nudged and (frame == TargetFrame or frame == FocusFrame) then
            dx = dx + 2
            dy = dy + 1
            if db and OCDTweaksOn() then
                dy = dy - 1.5
            end
        end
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

local function ApplyNameLayout(frame)
    local fontString = frame and frame.bbfName
    if not fontString then return end
    local placing = fontString.bbfNameBoxPlacing
    fontString.bbfNameBoxPlacing = true
    LayoutName(frame)
    fontString.bbfNameBoxPlacing = placing
end

local function RelayoutMirroredName(frame)
    if frame == TargetFrame or frame == FocusFrame then
        ApplyNameLayout(frame)
    end
end
if BBF.EnableHealthbarMirror then
    hooksecurefunc(BBF, "EnableHealthbarMirror", RelayoutMirroredName)
    hooksecurefunc(BBF, "DisableHealthbarMirror", RelayoutMirroredName)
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

local function UpdatePartyNameAlign()
    local db = BetterBlizzFramesDB
    if not db or db.classicFrames or not PartyFrame then return end
    for i = 1, 4 do
        local frame = PartyFrame["MemberFrame" .. i]
        local fontString = frame and frame.bbfName
        if fontString and frame.PartyMemberOverlay and not frame.bbfBigParty and not BBF.HasNoPortrait("party") then
            fontString:SetWidth(GetNameWidth(frame))
            local justify = "CENTER"
            if fontString:GetJustifyH() ~= justify then
                fontString:SetJustifyH(justify)
                local text = fontString:GetText()
                fontString:SetText("")
                fontString:SetText(text)
            end
        end
    end
end

function BBF.SetCenteredNamesCaller()
    BBF.UpdateUserTargetSettings()
    for _, frame in ipairs(layoutFrames) do
        ApplyNameWidth(frame)
    end
    UpdatePartyNameAlign()
    if BBF.UpdatePartyReduced then
        BBF.UpdatePartyReduced()
    end
    BBF.ApplyNameLayouts()
    BBF.UpdateNameFit()
    C_Timer.After(0, function()
        ApplyNameLayout(PetFrame)
    end)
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
    centerNames = true,
    moveNames = true,
    mirroredNames = true,
    playerFrameOCD = true,
    playerFrameOCDTextureBypass = true,
    bigHealthbars = true,
    classicFrames = true,
    retailTextures = true,
    noPortraitModes = true,
    noPortraitPixelBorder = true,
    forceFitNames = true,
    useMiniPlayerFrame = true,
    useMiniTargetFrame = true,
    useMiniFocusFrame = true,
}

local function GetLocalizedSpecs()
    local specs = {}
    local classFirst = GetLocale() == "esMX"
    local specInfo = C_SpecializationInfo
    local GetNumSpecs = specInfo and specInfo.GetNumSpecializationsForClassID or GetNumSpecializationsForClassID

    local classIDs = specInfo and specInfo.GetAllClassIDs and specInfo.GetAllClassIDs()
    if not classIDs then
        classIDs = {}
        for classID = 1, GetNumClasses() do
            classIDs[classID] = classID
        end
    end

    for _, classID in ipairs(classIDs) do
        local _, class = GetClassInfo(classID)
        local classMale = class and LOCALIZED_CLASS_NAMES_MALE[class]
        local classFemale = class and LOCALIZED_CLASS_NAMES_FEMALE[class]

        for specIndex = 1, GetNumSpecs(classID) do
            local specID, specMale = GetSpecializationInfoForClassID(classID, specIndex)
            local _, specFemale = GetSpecializationInfoForClassID(classID, specIndex, 3)

            for _, specName in pairs({ specMale, specFemale }) do
                for _, className in pairs({ classMale, classFemale }) do
                    if classFirst then
                        specs[className .. " " .. specName] = specID
                    else
                        specs[specName .. " " .. className] = specID
                    end
                end
            end
        end
    end

    return specs
end

-- Store all specs in a lookup table
local ALL_SPECS = GetLocalizedSpecs()

-- Caching Tables
BBA.SpecCache = {}
local SpecCache = BBA.SpecCache  -- Stores GUID -> specID
local GetUnitTooltip = C_TooltipInfo.GetUnit or function() return nil end

local safeUnits = {
    ["player"] = true,
    ["target"] = true,
    ["focus"] = true,
}

-- Function to retrieve the specialization ID of a unit
local function GetSpecID(unit)
    -- Check if the unit is a player
    if not UnitIsPlayer(unit) then
        return nil
    end

    local guid = UnitGUID(unit)
    if issecretvalue(guid) then
        if safeUnits[unit] and C_PvP.IsArena() then
            for i = 1, 3 do
                local arenaUnit = "arena" .. i
                if UnitIsUnit(unit, arenaUnit) then
                    local specID = GetArenaOpponentSpec and GetArenaOpponentSpec(i)
                    if issecretvalue(specID) then
                        return nil, i
                    end
                    if specID then
                        return specID
                    end
                end
            end
        end
        return
    end

    -- Return cached specID if already found
    if SpecCache[guid] then
        return SpecCache[guid]
    end

    -- Fetch tooltip data
    local tooltipData = GetUnitTooltip(unit)
    if not tooltipData or not tooltipData.guid or not tooltipData.lines then
        return nil
    end

    local tooltipGUID = tooltipData.guid

    -- Iterate through tooltip lines to find the spec name
    for _, line in ipairs(tooltipData.lines) do
        if line and line.leftText and not issecretvalue(line.leftText) and line.leftText ~= "" then
            local specID = ALL_SPECS[line.leftText]
            if specID then
                SpecCache[tooltipGUID] = specID -- Cache result
                return specID
            end
        end
    end

    return nil -- Return nil if no spec ID was found
end
BBF.GetSpecID = GetSpecID

local HEALER_SPEC_IDS = {
    [105] = true,  -- Restoration Druid
    [264] = true,  -- Restoration Shaman
    [270] = true,  -- Mistweaver Monk
    [257] = true,  -- Holy Priest
    [65] = true,   -- Holy Paladin
    [256] = true,  -- Discipline Priest
    [1468] = true, -- Preservation Evoker
}

local function IsSpecHealer(unit)
    -- Check if the unit is a player first (avoid processing NPCs)
    if not UnitIsPlayer(unit) then
        return false
    end

    -- Use cached spec ID if available
    local specID, secretIndex = GetSpecID(unit)

    -- If no valid spec ID found, return false
    if not specID then
        return false, secretIndex
    end

    -- Check if spec is a healer (direct lookup)
    return HEALER_SPEC_IDS[specID] or false
end
BBF.IsSpecHealer = IsSpecHealer

local arenaSpecSecret
function BBF.IsArenaSpecSecret()
    if arenaSpecSecret == nil then
        arenaSpecSecret = (UnitFrameUtil and UnitFrameUtil.GetArenaOpponentSpecDisplayInfo) and true or false
    end
    return arenaSpecSecret
end

BBF.SupportsHiddenClassTint = BBF.IsArenaSpecSecret

function BBF.ArenaEnemyNote(text)
    if not BBF.IsArenaSpecSecret() then return text end
    return text .. "\n\n|cffff8000" .. BBF.L["Not_Available_On_Arena_Enemies"] .. "|r"
end

function BBF.ArenaOpponentHasSpec(arenaIndex)
    return arenaIndex <= GetNumArenaOpponentSpecs()
end

local secretRoleElements = {}
function BBF.SetSecretArenaRoleTexture(texture, arenaIndex, textureMap)
    secretRoleElements.roleIcon = texture
    UnitFrameUtil.UpdateArenaOpponentSpecDisplay(secretRoleElements, arenaIndex, textureMap)
    secretRoleElements.roleIcon = nil
end

local secretSpecElements = {}
function BBF.SetSecretArenaSpecIcon(texture, arenaIndex)
    secretSpecElements.specPortrait = texture
    UnitFrameUtil.UpdateArenaOpponentSpecDisplay(secretSpecElements, arenaIndex)
    secretSpecElements.specPortrait = nil
end

local function GetSpecName(unit)
    local specID, secretIndex = GetSpecID(unit)
    if secretIndex then
        if not BBF.ArenaOpponentHasSpec(secretIndex) then return nil, false end
        return UnitFrameUtil.GetArenaOpponentSpecDisplayInfo(secretIndex).specName, true
    end
    local specName = specID and (shortArenaSpecName and specIDToNameShort[specID] or specIDToName[specID]) or nil
    return specName, specName ~= nil
end

local function GetArenaSpecName(arenaIndex)
    local specID = GetArenaOpponentSpec and GetArenaOpponentSpec(arenaIndex)
    if issecretvalue(specID) then
        if not BBF.ArenaOpponentHasSpec(arenaIndex) then return nil, false end
        return UnitFrameUtil.GetArenaOpponentSpecDisplayInfo(arenaIndex).specName, true
    end
    local specName = specID and (shortArenaSpecName and specIDToNameShort[specID] or specIDToName[specID]) or nil
    return specName, specName ~= nil
end

local function ShowLastNameOnlyNpc(frame, name)
    if issecretvalue(name) or not name then return name end
    local creatureType, creatureTypeID
    if frame.unit then
        creatureType, creatureTypeID = UnitCreatureType(frame.unit)
    end
    if issecretvalue(creatureType) then return name end
    if creatureTypeID == 11 or creatureType == "Totem" then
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
    return UnitFullName(frame.unit)
end

local function UnitIsProbablyUnit(unit1, unit2)
    if not UnitExists(unit1) or not UnitExists(unit2) then return end

    local name1, name2 = UnitName(unit1), UnitName(unit2)
    if issecretvalue(name1) or issecretvalue(name2) then return end

    return name1 == name2
end
BBF.UnitIsProbablyUnit = UnitIsProbablyUnit

local function SetArenaName(frame, unit, textObject)
    if UnitIsUnit(unit, "player") then return end
    if not UnitIsFriend(unit, "player") then return end
    local specName = GetSpecName(unit)
    local nameText
    local isParty1 = UnitIsProbablyUnit(unit, "party1")
    local partyID = isParty1 and " 1" or " 2"

    if specName and showSpecName and showArenaID then
        nameText = specName .. partyID
    elseif specName and showSpecName then
        nameText = specName
    elseif showArenaID then
        nameText = "Party" .. partyID
    else
        nameText = removeRealmNamesParty and GetNameWithoutRealm(frame) or UnitName(unit)
    end

    if nameText then
        textObject:SetText(nameText)
    end
end

function BBF.PartyNameChange()
    if EditModeManagerFrame:UseRaidStylePartyFrames() then
        for i = 1, 3 do
            local memberFrame = _G["CompactPartyFrameMember" .. i]
            if memberFrame and memberFrame.displayedUnit then
                SetArenaName(memberFrame, memberFrame.displayedUnit, memberFrame.name)
            end
        end
    else
        for i = 1, 4 do
            local memberFrame = PartyFrame["MemberFrame" .. i]
            if memberFrame and memberFrame.unit then
                SetArenaName(memberFrame, memberFrame.unit, memberFrame.bbfName)
            end
        end
    end
end

local function IsInArena()
    local inInstance, instanceType = IsInInstance()
    return inInstance and instanceType == "arena"
end

local UpdatePartyNames = CreateFrame("Frame")
UpdatePartyNames:RegisterEvent("PLAYER_ENTERING_WORLD")
UpdatePartyNames:RegisterEvent("PLAYER_ENTERING_BATTLEGROUND")
UpdatePartyNames:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_ENTERING_BATTLEGROUND" then
        SpecCache = {}
        if IsInArena() then
            if not self:IsEventRegistered("GROUP_ROSTER_UPDATE") then
                self:RegisterEvent("GROUP_ROSTER_UPDATE")
            end
        else
            self:UnregisterEvent("GROUP_ROSTER_UPDATE")
        end
    elseif event == "GROUP_ROSTER_UPDATE" then
        if partyArenaNames and IsInArena() then
            for delay = 0, 8 do
                C_Timer.After(delay, BBF.PartyNameChange)
            end
        end
    end
end)





local function CompactPartyFrameNameChanges(frame)
    if issecretvalue(frame) then return end --???
    if not frame or not frame.unit then return end
    if frame.unit:find("nameplate") then return end
    if partyArenaNames and IsActiveBattlefieldArena() and UnitIsFriend(frame.unit, "player") then
        SetArenaName(frame, frame.unit, frame.name)
        return
    end
    if hidePartyNames then
        frame.name:SetText("")
        return
    end
    if RPNamesReady() and UnitIsPlayer(frame.unit) then

        SetRPName(frame.name, frame.unit)

        if rpNamesColor and not issecretvalue(UnitGUID(frame.unit)) then
            local r,g,b = GetRPNameColor(frame.unit)
            if r then
                frame.name:SetTextColor(r, g, b)
                frame.name.recolored = true
                return
            elseif frame.name.recolored then
                frame.name:SetTextColor(1, 0.82, 0)
                frame.name.recolored = nil
            end
        end
        return
    end
    if removeRealmNamesParty then
        frame.name:SetText(GetNameWithoutRealm(frame))
    end
    if classColorPartyNames or customColorPartyNames then
        if frame.unit and (UnitIsPlayer(frame.unit) or C_LFGInfo.IsInLFGFollowerDungeon()) then
            local color = BBF.getUnitColor(frame.unit, customColorPartyNames or nil, true)
            if color then
                frame.name:SetVertexColor(color.r, color.g, color.b)
            end
        end
    end
end

local function HideRoleIcon(frame)
    if not hidePartyRoles then return end
    if issecretvalue(frame) then return end
    if not frame.roleIcon then return end
    frame.roleIcon:SetAlpha(0)
end
local function HideRoleIconDefault(frame)
    if not hidePartyRoles then return end
    if issecretvalue(frame) then return end
    frame.PartyMemberOverlay.RoleIcon:SetAlpha(0)
end
hooksecurefunc("CompactUnitFrame_UpdateRoleIcon", HideRoleIcon)

--hooksecurefunc("CompactUnitFrame_SetUnit", CompactPartyFrameNameChanges)
hooksecurefunc("CompactUnitFrame_UpdateName", CompactPartyFrameNameChanges)

local function PartyFrameNameChange(frame)
    if not frame or not frame.unit then return end
    frame.Name:SetAlpha(0)
    if hidePartyNames then
        frame.bbfName:SetText("")
        return
    end
    if not changeUnitFrameFont and not changePartyFrameFont then
        BBF.SetNameFont(frame.bbfName, BBF.GetNameFont(frame.Name))
    end

    local _, fontSize = BBF.GetNameFont(frame.bbfName)
    local extraWidth = 0
    if fontSize and fontSize > 10 then
        extraWidth = math.floor((fontSize - 10) / 2) * 15
    end

    if BetterBlizzFramesDB.classicFrames and frame.bbfPartyNameWidth then
        frame.bbfName:SetWidth(frame.bbfPartyNameWidth + extraWidth)
    else
        frame.bbfName:SetWidth(frame.bbfNameBaseWidth + extraWidth)
    end

    if classColorPartyNames or customColorPartyNames then
        if frame.unit and (UnitIsPlayer(frame.unit) or C_LFGInfo.IsInLFGFollowerDungeon()) then
            local color = BBF.getUnitColor(frame.unit, customColorPartyNames or nil, true)
            if color then
                frame.bbfName:SetVertexColor(color.r, color.g, color.b)
            end
        end
    end
    if partyArenaNames and IsActiveBattlefieldArena() then
        SetArenaName(frame, frame.unit, frame.bbfName)
        return
    end
    if RPNamesReady() and UnitIsPlayer(frame.unit) then

        SetRPName(frame.bbfName, frame.unit)

        if rpNamesColor then
            local r,g,b = GetRPNameColor(frame.unit)
            if r then
                frame.bbfName:SetTextColor(r, g, b)
                frame.bbfName.recolored = true
                return
            elseif frame.bbfName.recolored then
                frame.bbfName:SetTextColor(1, 0.82, 0)
                frame.bbfName.recolored = nil
            end
        end
    elseif removeRealmNamesParty then
        frame.bbfName:SetText(GetNameWithoutRealm(frame))
    else
        frame.bbfName:SetText(frame.Name:GetText())
    end
end

if not EditModeManagerFrame:UseRaidStylePartyFrames() then
    local frames = {
        PartyFrame.MemberFrame1,
        PartyFrame.MemberFrame2,
        PartyFrame.MemberFrame3,
        PartyFrame.MemberFrame4,
    }

    for _, frame in ipairs(frames) do
        local name = frame.Name or frame.name
        hooksecurefunc(name, "SetText", function(self)
            PartyFrameNameChange(frame)
        end)
        C_Timer.After(1, function()
            PartyFrameNameChange(frame)
        end)
    end
end






















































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
    local justify = frame == PlayerFrame and "CENTER" or name:GetJustifyH() -- MIDNIGHT: for some reason PlayerFrame randombly broke and refuses to get a new SetJustifyH call later
    frame.bbfName:SetJustifyH(justify)
    frame.bbfName:SetJustifyV(name:GetJustifyV())
    frame.bbfName:SetTextColor(BBF.ReadColor(name, true))
    frame.bbfName:SetShadowColor(name:GetShadowColor())
    frame.bbfName:SetShadowOffset(name:GetShadowOffset())
    local nameWidth, nameHeight = NameSize(frame)
    frame.bbfNameBaseWidth = nameWidth
    frame.bbfNameBaseHeight = nameHeight
    frame.bbfName:SetWidth(GetNameWidth(frame))
    frame.bbfName:SetHeight(nameHeight)
    frame.bbfName:SetWordWrap(false)

    frame.bbfName:SetText(name:GetText())

    if layoutKeys[frame] then
        ApplyNameLayout(frame)
        hooksecurefunc(name, "SetText", function()
            if BBF.ToTUnit(frame) and not BBF.ToTChanged(frame, "nameLayout") then return end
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
    end

    hooksecurefunc(name, "SetText", function()
        if layoutKeys[frame] then return end
        if NameCentered(NameUnitForFrame(frame)) and not BetterBlizzFramesDB.classicFrames then
            frame.bbfName:SetJustifyH("CENTER")
        elseif frame.PartyMemberOverlay and not frame.bbfBigParty then
            frame.bbfName:SetJustifyH("CENTER")
        end
        frame.bbfName:SetWidth(GetNameWidth(frame))
        frame.bbfName:SetHeight(nameHeight)
    end)

    -- Hide original
    name:SetAlpha(0)
    C_Timer.After(1, function()
        if C_AddOns.IsAddOnLoaded("HealthBarColor") then
            hooksecurefunc(name, "SetTextColor", function(self)
                self:SetAlpha(0)
            end)
            hooksecurefunc(name, "SetVertexColor", function(self)
                self:SetAlpha(0)
            end)
            hooksecurefunc(name, "SetAlpha", function(self)
                if self.bbfForcingAlpha then return end
                self.bbfForcingAlpha = true
                self:SetAlpha(0)
                self.bbfForcingAlpha = false
            end)
        end
        name:SetAlpha(0)
    end)
end

local frames = {
    PlayerFrame,
    TargetFrame,
    FocusFrame,
    TargetFrameToT,
    FocusFrameToT,
    PartyFrame.MemberFrame1,
    PartyFrame.MemberFrame2,
    PartyFrame.MemberFrame3,
    PartyFrame.MemberFrame4,
    PetFrame,
}

local function InitializeFontStringsForFrames()
    -- Initialize FontStrings for each frame in the list
    for _, frame in ipairs(frames) do
        InitializeFontString(frame)
    end
end

-- Run the function to initialize font strings on all specified frames
InitializeFontStringsForFrames()

local MIN_NAME_FONT_SIZE = 8
local fitNameFrames = { PlayerFrame, TargetFrame, FocusFrame }

local function GetNameFitBaseline(fontString)
    local font, size, flags = BBF.GetNameFont(fontString)
    if not font or not size then return nil end
    local og = fontString.bbfOgNameFont
    if not og or not fontString.bbfFitSize or fontString:GetFontObject() ~= fontString.bbfFitObject or math.abs(size - fontString.bbfFitSize) > 0.05 then
        og = { font, size, flags }
        fontString.bbfOgNameFont = og
        fontString.bbfFitSize = nil
    end
    return og
end

local function RestoreNameFont(fontString)
    local og = fontString.bbfOgNameFont
    if not og then return end
    if fontString.bbfFitSize and fontString:GetFontObject() == fontString.bbfFitObject then
        BBF.SetNameFont(fontString, og[1], og[2], og[3])
    end
    fontString.bbfFitSize = nil
    if fontString.bbfFitWidth then
        fontString:SetWidth(fontString.bbfFitWidth)
    end
end

local function FitNameToWidth(fontString)
    if not fontString then return end

    local og = GetNameFitBaseline(fontString)
    if not og then return end

    local maxWidth = fontString.bbfFitWidth
    if not maxWidth then
        maxWidth = fontString:GetWidth()
        if not maxWidth or issecretvalue(maxWidth) or maxWidth <= 0 then return end
        fontString.bbfFitWidth = maxWidth
    end

    if fontString.bbfFitSize then
        BBF.SetNameFont(fontString, og[1], og[2], og[3])
        fontString.bbfFitSize = nil
    end

    fontString:SetWidth(0)
    local textWidth = fontString:GetStringWidth()

    if not textWidth or issecretvalue(textWidth) then
        fontString:SetWidth(maxWidth)
        return
    end

    if textWidth <= maxWidth then
        fontString:SetWidth(maxWidth)
        return
    end

    local newSize = og[2]
    while textWidth > maxWidth and newSize > MIN_NAME_FONT_SIZE do
        newSize = newSize - 1
        BBF.SetNameFont(fontString, og[1], newSize, og[3])
        textWidth = fontString:GetStringWidth()
        if not textWidth or issecretvalue(textWidth) then break end
    end

    fontString:SetWidth(maxWidth)
    if newSize ~= og[2] then
        fontString.bbfFitSize = newSize
        fontString.bbfFitObject = fontString:GetFontObject()
    end
end

function BBF.UpdateNameFit()
    forceFitNames = BetterBlizzFramesDB.forceFitNames
    for _, frame in ipairs(fitNameFrames) do
        local fontString = frame and frame.bbfName
        if fontString then
            if forceFitNames and not fontString.bbfMultiLine then
                FitNameToWidth(fontString)
            else
                RestoreNameFont(fontString)
            end
        end
    end
end

for _, frame in ipairs(fitNameFrames) do
    local fontString = frame and frame.bbfName
    if fontString then
        hooksecurefunc(fontString, "SetText", function(self)
            if not forceFitNames or self.bbfFitting or self.bbfMultiLine then return end
            self.bbfFitting = true
            FitNameToWidth(self)
            self.bbfFitting = nil
        end)
    end
end

local function UpdateFontStringPosition(frame)
    if layoutKeys[frame] or BetterBlizzFramesDB.moveNames then return end
    local name = frame.name or frame.Name
    if not name or not name:GetParent() then return end
    local point, relativeTo, relativePoint, xOffset, yOffset = name:GetPoint()
    if point then
        if not name.bbfSetPointHook then
            hooksecurefunc(name, "SetPoint", function()
                if BetterBlizzFramesDB.moveNames then return end
                frame.bbfName:ClearAllPoints()
                frame.bbfName:SetPoint("CENTER", name, "CENTER", 0, 0)
            end)
            hooksecurefunc(frame.bbfName, "SetPoint", function(self)
                if self.changing or BetterBlizzFramesDB.moveNames then return end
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
    if BBF.ClassicStyleAddon() then
        UpdateAllFontStringPositions()
        -- local playerName = UnitName("player")
        -- local realmName = GetRealmName()
        -- local playerNameAndRealm = playerName .. " - " .. realmName
        -- local selectedProfile = EasyFramesDB["profileKeys"][playerNameAndRealm]
        -- if EasyFramesDB["profiles"][selectedProfile] then
        --     local useEFTextures = EasyFramesDB["profiles"][selectedProfile]["general"] and EasyFramesDB["profiles"][selectedProfile]["general"].useEFTextures
        --     if centerNames and useEFTextures == false then
        --         CenterPlayerName()
        --         CenterXName(TargetFrame.bbfName, TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer)
        --         CenterXName(FocusFrame.bbfName, FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer)
        --         CenterXName(TargetFrameToT.bbfName, TargetFrame.totFrame.HealthBar, true)
        --         CenterXName(FocusFrameToT.bbfName, FocusFrame.totFrame.HealthBar, true)
        --     end
        -- end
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
        local partyFrameMember = _G["PartyFrame"]["MemberFrame"..i]
        if partyFrameMember then
            BBF.SetFontShadow(partyFrameMember.bbfName, shadow)
            BBF.SetNameFont(partyFrameMember.bbfName, font, size, outline)
        end
        local hbc = partyFrameMember.HealthBarContainer
        local mb = partyFrameMember.ManaBar
        if hbc.LeftText then
            BBF.SetFontShadow(hbc.LeftText, shadow)
            hbc.LeftText:SetFont(font, size2, outline)
        end
        if hbc.RightText then
            BBF.SetFontShadow(hbc.RightText, shadow)
            hbc.RightText:SetFont(font, size2, outline)
        end
        if hbc.TextString then
            BBF.SetFontShadow(hbc.TextString, shadow)
            hbc.TextString:SetFont(font, size2, outline)
        end
        if hbc.CenterText then
            BBF.SetFontShadow(hbc.CenterText, shadow)
            hbc.CenterText:SetFont(font, size2, outline)
        end
        if mb.LeftText then
            BBF.SetFontShadow(mb.LeftText, shadow)
            mb.LeftText:SetFont(font, size2, outline)
        end
        if mb.RightText then
            BBF.SetFontShadow(mb.RightText, shadow)
            mb.RightText:SetFont(font, size2, outline)
        end
        if mb.TextString then
            BBF.SetFontShadow(mb.TextString, shadow)
            mb.TextString:SetFont(font, size2, outline)
        end
    end
end


local function SetUnitFramesFont(font, size, outline, shadow)
    size = tonumber(size)
    local anyFailed = false
    for _, frame in ipairs(frames) do
        if not (BetterBlizzFramesDB.changePartyFrameFont and frame:GetParent() == PartyFrame) then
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
            if BetterBlizzFramesDB.changeUnitFrameFontLevel and frame.TargetFrameContent and frame.TargetFrameContent.TargetFrameContentMain.LevelText then
                local _, lvlSize = frame.TargetFrameContent.TargetFrameContentMain.LevelText:GetFont()
                BBF.SetFontShadow(frame.TargetFrameContent.TargetFrameContentMain.LevelText, shadow)
                frame.TargetFrameContent.TargetFrameContentMain.LevelText:SetFont(font, lvlSize, outline)
                BBF.SetFontShadow(PlayerLevelText, shadow)
                PlayerLevelText:SetFont(font, lvlSize, outline)
            end
            frame.bbfForcedFont = true
        end
    end
    BBF.SetFontShadow(PlayerCastingBarFrame.Text, shadow)
    PlayerCastingBarFrame.Text:SetFont(font, size, outline)
    BBF.SetFontShadow(TargetFrameSpellBar.Text, shadow)
    TargetFrameSpellBar.Text:SetFont(font, size, outline)
    BBF.SetFontShadow(FocusFrameSpellBar.Text, shadow)
    FocusFrameSpellBar.Text:SetFont(font, size, outline)
    return not anyFailed
end


local playerManaBar = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar
local playerHealthBar = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar

local petHealthBar = PetFrame.healthbar
local petManaBar = PetFrame.manabar

local targetManaBar = TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar
local targetHealthBar = TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar

local focusManaBar = FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar
local focusHealthBar = FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar

local altBar = AlternatePowerBar
local staggerBar = MonkStaggerBar

local statusTexts = {
    playerManaBar.LeftText,
    playerManaBar.RightText,
    playerManaBar.ManaBarText,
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
    targetManaBar.ManaBarText,
    --
    targetHealthBar.LeftText,
    targetHealthBar.RightText,
    targetHealthBar.TextString,
    --
    focusManaBar.LeftText,
    focusManaBar.RightText,
    focusManaBar.ManaBarText,
    --
    focusHealthBar.LeftText,
    focusHealthBar.RightText,
    focusHealthBar.TextString,
    --
    altBar.LeftText,
    altBar.RightText,
    altBar.TextString,
}

if staggerBar then
    tinsert(statusTexts, staggerBar.LeftText)
    tinsert(statusTexts, staggerBar.RightText)
    tinsert(statusTexts, staggerBar.TextString)
end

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
                if frame.bbfName.bbfFitSize then
                    size = frame.bbfName.bbfOgNameFont[2]
                end
                BBF.SetNameFont(frame.bbfName, fontPath, size, style)
            end
            BBF.UpdateNameFit()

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
                if raidFrame.bbfSetFont then return end
                BBF.SetFontShadow(raidFrame.name, "partyFrameFontShadow")
                BBF.SetNameFont(raidFrame.name, fontPath, fontSize, outline)
                if raidFrame.statusText then
                    BBF.SetFontShadow(raidFrame.statusText, "partyFrameFontShadow")
                    raidFrame.statusText:SetFont(fontPath, fontSize2, outline)
                end
                raidFrame.bbfSetFont = true
            end
            hooksecurefunc("DefaultCompactUnitFrameSetup", SetRaidFrameFont)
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
            if C_CVar.GetCVar("raidOptionDisplayPets") == "1" or C_CVar.GetCVar("raidOptionDisplayMainTankAndAssist") == "1" then
                hooksecurefunc("DefaultCompactMiniFrameSetup", SetRaidFramePetFont)
                hooksecurefunc("CompactUnitFrame_SetUnit", function(frame)
                    if issecretvalue(frame) then return end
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

    if db.changeUnitFrameFont or db.changeAllFontsIngame then
        BBF.UpdatePartyCastbarFonts()
        BBF.UpdateUnitCastbarFonts()
    end

    if db.changeActionBarFont then
        local fontName = db.actionBarFont
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        local fontSize = db.actionBarFontSize or 10
        local kbSize = db.actionBarKeyFontSize or 10
        local outline = BBF.FontFlags(db.actionBarFontOutline or "OUTLINE")
        local kbOutline = BBF.FontFlags(db.actionBarKeyFontOutline or "OUTLINE")
        local chargeSize = db.actionBarChargeFontSize or 14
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
        BBF.UpdateBigDebuffsTimers()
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

    if BetterBlizzFramesDB.noPortraitModes then
        BBF.UpdateNoPortraitText(TargetFrame, "target")
        BBF.UpdateNoPortraitText(FocusFrame, "focus")
        BBF.UpdateNoPortraitText(PlayerFrame, "player")
        BBF.UpdateNoPortraitText(TargetFrame, "tot")
        BBF.UpdateNoPortraitText(FocusFrame, "tot")
        BBF.UpdateNoPortraitText(PetFrame, "pet")
        if BBF.HasNoPortrait("party") then
            BBF.UpdateNoPortraitText(nil, "party")
        end
    end
end

local function UpdateNamePositionForClassic()
    if not BBF.ClassicStyleAddon() then return end

    for _, frame in ipairs(frames) do
        local name = frame.name or frame.Name
        if frame.bbfName and name and layoutKeys[frame] then
            if not frame.bbfForcedFont then
                local font, fontHeight, fontFlags = BBF.GetNameFont(name)
                BBF.SetNameFont(frame.bbfName, font, fontHeight, fontFlags)
            end
            frame.bbfName:SetShadowColor(name:GetShadowColor())
            frame.bbfName:SetShadowOffset(name:GetShadowOffset())
            ApplyNameLayout(frame)
        elseif frame.bbfName and name then
            if not frame.bbfForcedFont then
                local font, fontHeight, fontFlags = BBF.GetNameFont(name)
                BBF.SetNameFont(frame.bbfName, font, fontHeight, fontFlags)
            end
            -- Copy alignment, color, shadow, and dimensions
            frame.bbfName:SetJustifyH(name:GetJustifyH())
            frame.bbfName:SetJustifyV(name:GetJustifyV())
            frame.bbfName:SetShadowColor(name:GetShadowColor())
            frame.bbfName:SetShadowOffset(name:GetShadowOffset())
            local width, height = name:GetWidth(), name:GetHeight()
            if not issecretvalue(width) and not issecretvalue(height) then
                frame.bbfName:SetWidth(width)
                frame.bbfName:SetHeight(height)
            end
            frame.bbfName:SetWordWrap(false)

            -- Copy position
            local point, relativeTo, relativePoint, xOffset, yOffset = name:GetPoint()
            if point then
                frame.bbfName:ClearAllPoints()
                frame.bbfName:SetPoint(point, relativeTo, relativePoint, xOffset, yOffset)
            end
        end
    end
end
C_Timer.After(1, UpdateNamePositionForClassic)

local function ClassColorName(textObject, unit)
    local color = BBF.getUnitColor(unit, customColorTargetNames or nil, true)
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

local friendlyArenaUnits = { "party1", "party2" }
local enemyArenaUnits = { "arena1", "arena2", "arena3" }

local function GetArenaUnitName(unit, tot)
    local isFriend = UnitIsFriend(unit, "player")
    local candidates = isFriend and friendlyArenaUnits or enemyArenaUnits
    for i, arenaUnit in ipairs(candidates) do
        if UnitExists(arenaUnit) and ((not tot and UnitIsUnit(unit, arenaUnit)) or UnitIsProbablyUnit(unit, arenaUnit)) then
            return unitToArenaName[arenaUnit], not isFriend and i or nil
        end
    end
    return nil
end

local function SetArenaNameUnitFrame(frame, unit, textObject, tot)
    local unitID, arenaIndex = GetArenaUnitName(unit, tot)
    local specName, hasSpec = GetSpecName(unit)
    if not hasSpec and arenaIndex then
        specName, hasSpec = GetArenaSpecName(arenaIndex)
    end
    local nameText

    local UnitChecker = tot and UnitIsProbablyUnit or UnitIsUnit

    -- Check if the unit is the player or a party member
    if UnitChecker(unit, "player") or not UnitIsPlayer(unit) then
        nameText = UnitName(unit) -- Show default target name
    elseif targetAndFocusArenaNamePartyOverride and unitID and string.match(unitID, "Party") then
        nameText = unitID -- Show "Party 1" or "Party 2"
    else
        -- Construct the nameText based on specName and unitID settings
        if hasSpec and showSpecName and showArenaID and unitID then
            local arenaNumber = string.match(unitID, "%d+")
            nameText = specName .. " " .. (arenaNumber or "")
        elseif hasSpec and showSpecName then
            nameText = specName
        elseif showArenaID and unitID then
            nameText = unitID
        else
            nameText = (removeRealmNames and GetNameWithoutRealm(frame)) or UnitName(unit)
        end
    end

    -- Update the text object with the nameText if available
    if issecretvalue(nameText) or nameText then
        textObject:SetText(nameText)
        if classColorTargetNames or customColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

local function SelfNameText(unit)
    if RegionalUniqueNamesEnabled() and not C_PlayerInfo.ShouldDisplaySurname() then
        return NameUtil.GetUnitFirstName(unit)
    end
    return GetUnitName(unit)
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

    if RPNamesReady() then

        SetRPName(frame.bbfName, unit)

        if rpNamesColor then
            local r,g,b = GetRPNameColor(unit)
            if r then
                frame.bbfName:SetTextColor(r, g, b)
                frame.bbfName.recolored = true
                return
            elseif frame.bbfName.recolored then
                frame.bbfName:SetTextColor(1, 0.82, 0)
                frame.bbfName.recolored = nil
            end
        end
    elseif showPlayerSecondName then
        frame.bbfName:SetText(GetUnitName(unit))
    elseif removeRealmNames then
        frame.bbfName:SetText(RegionalUniqueNamesEnabled() and NameUtil.GetUnitFirstName(unit) or GetUnitName(unit))
    else
        frame.bbfName:SetText(frame.name:GetText())
    end

    if classColorTargetNames or customColorTargetNames then
        ClassColorName(frame.bbfName, unit)
    end
    if classColorLevelText then
        local class = UnitClassBase(unit)
        local classColor = C_ClassColor.GetClassColor(class)
        PlayerLevelText:SetTextColor(classColor.r, classColor.g, classColor.b)
    end
end
C_Timer.After(1, function()
    PlayerFrameNameChanges(PlayerFrame)
end)
C_Timer.After(2, function() --lol idk deal with it later (rp name/text/iforget)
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
        if RPNamesReady() and UnitIsPlayer(frame.unit) then

            SetRPName(frame.bbfName, unit)

            if rpNamesColor then
                local r,g,b = GetRPNameColor(unit)
                if r then
                    frame.bbfName:SetTextColor(r, g, b)
                    frame.bbfName.recolored = true
                    return
                elseif frame.bbfName.recolored then
                    frame.bbfName:SetTextColor(1, 0.82, 0)
                    frame.bbfName.recolored = nil
                end
            end
        elseif showPlayerSecondName and UnitIsUnit(unit, "player") then
            frame.bbfName:SetText(GetUnitName(unit))
        elseif removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames or customColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(TargetFrame.name, "SetText", function(self)
    TargetFrameNameChanges(TargetFrame)
end)

local function ClassColorLevelText(frame)
    if not classColorLevelText or not UnitIsPlayer(frame.unit) then return end
    ClassColorName(frame.TargetFrameContent.TargetFrameContentMain.LevelText, frame.unit)
end
hooksecurefunc(TargetFrame, "CheckLevel", ClassColorLevelText)
hooksecurefunc(FocusFrame, "CheckLevel", ClassColorLevelText)
hooksecurefunc("PlayerFrame_UpdateLevel", function()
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
    if classColorTargetNames or customColorTargetNames then
        ClassColorName(frame.bbfName, unit)
    end
end

hooksecurefunc(PetFrame.name, "SetText", function(self)
    PetFrameNameChanges(PetFrame)
    local db = BetterBlizzFramesDB
    if db and BBF.HasNoPortrait("pet") and not (db.moveNames and alignJustify[db.moveNamePetAlign]) then
        PetFrame.bbfName:SetJustifyH("CENTER")
    end
end)







local function FocusFrameNameChanges(frame)
    frame.name:SetAlpha(0)
    if not frame.unit then return end
    local unit = frame.unit

    if classColorLevelText and UnitIsPlayer(unit) then
        local class = UnitClassBase(unit)
        local classColor = C_ClassColor.GetClassColor(class)
        frame.TargetFrameContent.TargetFrameContentMain.LevelText:SetTextColor(classColor.r, classColor.g, classColor.b)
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
        if RPNamesReady() and UnitIsPlayer(frame.unit) then

            SetRPName(frame.bbfName, unit)

            if rpNamesColor then
                local r,g,b = GetRPNameColor(unit)
                if r then
                    frame.bbfName:SetTextColor(r, g, b)
                    frame.bbfName.recolored = true
                    return
                elseif frame.bbfName.recolored then
                    frame.bbfName:SetTextColor(1, 0.82, 0)
                    frame.bbfName.recolored = nil
                end
            end
        elseif showPlayerSecondName and UnitIsUnit(unit, "player") then
            frame.bbfName:SetText(GetUnitName(unit))
        elseif removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames or customColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(FocusFrame.name, "SetText", function()
    FocusFrameNameChanges(FocusFrame)
end)

local factionNameHooked
function BBF.HookFactionNameColor()
    if factionNameHooked or not (classColorTargetNames or customColorTargetNames) then return end
    hooksecurefunc(TargetFrame, "CheckFaction", function(self)
        if classColorTargetNames or customColorTargetNames then TargetFrameNameChanges(self) end
    end)
    hooksecurefunc(FocusFrame, "CheckFaction", function(self)
        if classColorTargetNames or customColorTargetNames then FocusFrameNameChanges(self) end
    end)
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
        SetArenaNameUnitFrame(frame, unit, frame.bbfName, true)
    else
        if hideTargetToTName then
            frame.bbfName:SetText("")
            return
        end
        if RPNamesReady() and UnitIsPlayer(frame.unit) then

            SetRPName(frame.bbfName, unit)

            if rpNamesColor then
                local r,g,b = GetRPNameColor(unit)
                if r then
                    frame.bbfName:SetTextColor(r, g, b)
                    frame.bbfName.recolored = true
                    return
                elseif frame.bbfName.recolored then
                    frame.bbfName:SetTextColor(1, 0.82, 0)
                    frame.bbfName.recolored = nil
                end
            end
        elseif removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames or customColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(TargetFrame.totFrame.Name, "SetText", function()
    if not BBF.ToTChanged(TargetFrameToT, "name") then return end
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
        SetArenaNameUnitFrame(frame, unit, frame.bbfName, true)
    else
        if hideFocusToTName then
            frame.bbfName:SetText("")
            return
        end
        if RPNamesReady() and UnitIsPlayer(frame.unit) then

            SetRPName(frame.bbfName, unit)

            if rpNamesColor then
                local r,g,b = GetRPNameColor(unit)
                if r then
                    frame.bbfName:SetTextColor(r, g, b)
                    frame.bbfName.recolored = true
                    return
                elseif frame.bbfName.recolored then
                    frame.bbfName:SetTextColor(1, 0.82, 0)
                    frame.bbfName.recolored = nil
                end
            end
        elseif removeRealmNames then
            frame.bbfName:SetText(GetNameWithoutRealm(frame))
        elseif showLastNameNpc and not UnitIsPlayer(frame.unit) then
            frame.bbfName:SetText(ShowLastNameOnlyNpc(frame, frame.name:GetText()))
        else
            frame.bbfName:SetText(frame.name:GetText())
        end
        if classColorTargetNames or customColorTargetNames then
            ClassColorName(frame.bbfName, unit)
        end
    end
end

hooksecurefunc(FocusFrame.totFrame.Name, "SetText", function()
    if not BBF.ToTChanged(FocusFrameToT, "name") then return end
    FocusFrameToTNameChanges(FocusFrameToT)
end)

local selfNameFrames = { PlayerFrame, TargetFrame, FocusFrame, TargetFrameToT, FocusFrameToT }
local nameSetByBlizzard = {}

for _, frame in ipairs(selfNameFrames) do
    if frame.name then
        nameSetByBlizzard[frame] = false
        hooksecurefunc(frame.name, "SetText", function()
            nameSetByBlizzard[frame] = true
        end)
    end
end

hooksecurefunc("UnitFrame_Update", function(frame)
    local wasSet = nameSetByBlizzard[frame]
    if wasSet == nil then return end
    nameSetByBlizzard[frame] = false
    if not wasSet and frame.unit then
        frame.name:SetText(UnitIsUnit(frame.unit, "player") and SelfNameText(frame.unit) or UnitName(frame.unit))
        nameSetByBlizzard[frame] = false
    end
end)

local function RefreshSelfNames()
    for _, frame in ipairs(selfNameFrames) do
        if frame.name and frame.unit and UnitIsUnit(frame.unit, "player") then
            frame.name:SetText(SelfNameText(frame.unit))
            nameSetByBlizzard[frame] = false
        end
    end
    BBF.AllNameChanges()
end

local surnameFrame = CreateFrame("Frame")
surnameFrame:RegisterEvent("CVAR_UPDATE")
surnameFrame:SetScript("OnEvent", function(_, _, cvar)
    if cvar == "UnitSurnameOwn" then
        RefreshSelfNames()
    end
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
    BBF.UpdateUserTargetSettings()
    BBF.HookFactionNameColor()
    ResetTextColors()
    BBF.PartyNameChange()

    PlayerFrameNameChanges(PlayerFrame)
    PetFrameNameChanges(PetFrame)
    TargetFrameNameChanges(TargetFrame)
    FocusFrameNameChanges(FocusFrame)
    TargetFrameToTNameChanges(TargetFrameToT)
    FocusFrameToTNameChanges(FocusFrameToT)


    -- local function ApplyClassColor(frame)
    --     if frame.unit and (UnitIsPlayer(frame.unit) or C_LFGInfo.IsInLFGFollowerDungeon()) then
    --         local _, class = UnitClass(frame.unit)
    --         if class then
    --             local color = RAID_CLASS_COLORS[class]
    --             if color then
    --                 frame.name:SetTextColor(color.r, color.g, color.b)
    --             end
    --         end
    --     end
    -- end

    -- if classColorPartyNames and not BBF.hookedPartyNamesColors then
    --     for i = 1, 5 do
    --         local frame = _G["CompactPartyFrameMember" .. i]
    --         ApplyClassColor(frame)
    --         hooksecurefunc(frame.name, "SetVertexColor", function(self)
    --             ApplyClassColor(frame)
    --         end)
    --     end

    --     for i = 1, 4 do
    --         local frame = PartyFrame["MemberFrame"..i]
    --         ApplyClassColor(frame)
    --         hooksecurefunc(frame.name, "SetVertexColor", function(self)
    --             ApplyClassColor(frame)
    --         end)
    --     end
    --     BBF.hookedPartyNamesColors = true
    -- end

    if not EditModeManagerFrame:UseRaidStylePartyFrames() then
        local frames = {
            PartyFrame.MemberFrame1,
            PartyFrame.MemberFrame2,
            PartyFrame.MemberFrame3,
            PartyFrame.MemberFrame4,
        }

        for _, frame in ipairs(frames) do
            PartyFrameNameChange(frame)
            HideRoleIconDefault(frame)
        end
    else
        for i = 1, 5 do
            local frame = _G["CompactPartyFrameMember" .. i]
            CompactPartyFrameNameChanges(frame)
            HideRoleIcon(frame)
        end
    end

    if HealthBarColorDB then
        local playerName = UnitName("player")
        local realmName = GetRealmName()
        local playerRealm = playerName .. " - " .. realmName
        local profileName = HealthBarColorDB["profileKeys"][playerRealm]
        if HealthBarColorDB["profiles"] and HealthBarColorDB["profiles"][profileName] and HealthBarColorDB["profiles"][profileName]["Font_player"] and HealthBarColorDB["profiles"][profileName]["Font_player"].enabled then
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
                    local a,b,c = BBF.GetNameFont(frame.name)
                    BBF.SetNameFont(frame.bbfName, a,b,c)
                    local r, g, b, a = BBF.ReadColor(frame.name, true)
                    frame.bbfName:SetTextColor(r,g,b,1)
                    if not frame.bbfhbcHook then
                        hooksecurefunc(frame.name, "SetFont", function(self)
                            local f,s,o = BBF.GetNameFont(self)
                            self:SetAlpha(0)
                            BBF.SetNameFont(frame.bbfName, f,s,o)
                        end)
                        hooksecurefunc(frame.name, "SetTextColor", function(self)
                            local r, g, b, a = BBF.ReadColor(self, true)
                            frame.bbfName:SetTextColor(r,g,b,1)
                        end)
                        frame.bbfhbcHook = true
                    end
                end
            end
        end
    end
end

local function ColorTargetLevelText(frame)
    local db = BetterBlizzFramesDB
    if db.unitFrameFontColorLvlDifficulty and UnitEffectiveLevel(frame.unit) ~= UnitEffectiveLevel("player") then return end
    frame.TargetFrameContent.TargetFrameContentMain.LevelText:SetVertexColor(unpack(db.unitFrameFontColorRGB))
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
            hooksecurefunc("PlayerFrame_UpdateLevel", function()
                PlayerLevelText:SetVertexColor(unpack(BetterBlizzFramesDB.unitFrameFontColorRGB))
            end)
            hooksecurefunc(TargetFrame, "CheckLevel", ColorTargetLevelText)
            hooksecurefunc(FocusFrame, "CheckLevel", ColorTargetLevelText)
            BBF.UnitFrameFontColorHook = true
        end
    end

    BBF.RefreshPartyLevelRings()
    if db.changePartyFrameFont and db.partyFrameFontColor then
        local color = db.partyFrameFontColorRGB
        local partyFrameFonts = {
            PartyFrame.MemberFrame1,
            PartyFrame.MemberFrame2,
            PartyFrame.MemberFrame3,
            PartyFrame.MemberFrame4,
            CompactPartyFrameMember1,
            CompactPartyFrameMember2,
            CompactPartyFrameMember3,
            CompactPartyFrameMember4,
            CompactPartyFrameMember5
        }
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
            PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar,
            PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar,
            TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar,
            TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar,
            FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar,
            FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar,
            PartyFrame.MemberFrame1.HealthBarContainer.HealthBar,
            PartyFrame.MemberFrame2.HealthBarContainer.HealthBar,
            PartyFrame.MemberFrame3.HealthBarContainer.HealthBar,
            PartyFrame.MemberFrame4.HealthBarContainer.HealthBar,
            PartyFrame.MemberFrame1.ManaBar,
            PartyFrame.MemberFrame2.ManaBar,
            PartyFrame.MemberFrame3.ManaBar,
            PartyFrame.MemberFrame4.ManaBar,
        }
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
            return math.abs(r - 0.8) < 0.01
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
                            frame:SetVertexColor(unpack(color))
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