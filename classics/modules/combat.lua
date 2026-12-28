local sappableTypes = select(4, GetBuildInfo()) >= 40000 and { [1] = true, [2] = true, [3] = true, [7] = true } or { [7] = true }

local function IsSappable(unit)
    local _, typeID = UnitCreatureType(unit)
    return sappableTypes[typeID]
end

function BBF.CombatIndicator(unitFrame, unit)
    if not BetterBlizzFramesDB.combatIndicator or not unitFrame then return end

    local settingsPrefix = unit
    local combatIndicatorOn = BetterBlizzFramesDB[settingsPrefix .. "CombatIndicator"]
    if not combatIndicatorOn then return end

    local xPos = BetterBlizzFramesDB.combatIndicatorXPos - (BBF.isTBC and 7 or 20)
    local yPos = BetterBlizzFramesDB.combatIndicatorYPos - (BBF.isTBC and 3 or 0)
    local mainAnchor = BetterBlizzFramesDB.combatIndicatorAnchor
    local reverseAnchor = BBF.GetOppositeAnchor(mainAnchor)
    local inCombat = UnitAffectingCombat(unit)
    local inInstance, instanceType = IsInInstance()
    local darkModeOn = BetterBlizzFramesDB.darkModeUi
    local vertexColor = darkModeOn and BetterBlizzFramesDB.darkModeColor or 1

    if BetterBlizzFramesDB.combatIndicatorAssumePalaCombat then
        for i = 1, 40 do
            local name, _, _, _, _, _, _, _, _, spellId = UnitBuff(unit, i)
            if not name then break end
            if spellId == 86698 then -- Guardian of the Ancient Kings (UnitAffectingCombat returns false even tho unit is on combat if guardian is in combat)
                inCombat = true
                break
            end
        end
    end

    if not unitFrame.combatParent then
        unitFrame.combatParent = CreateFrame("Frame", nil, unitFrame, "BackdropTemplate")
        unitFrame.combatParent:SetSize(38, 38)
        unitFrame.combatParent:SetPoint("CENTER", unitFrame, "CENTER", xPos, yPos)
        unitFrame.combatParent:SetFrameStrata("HIGH")

        unitFrame.combatIndicator = unitFrame.combatParent:CreateTexture(nil, "OVERLAY")
        unitFrame.combatIndicator:SetSize(38, 38)
        unitFrame.combatIndicator:SetPoint("CENTER", unitFrame.combatParent, "CENTER")

        local border = CreateFrame("Frame", nil, unitFrame.combatParent, "BackdropTemplate")
        border:SetBackdrop({
            edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
            tileEdge = true,
            edgeSize = 8,
        })
        border:SetPoint("TOPLEFT", unitFrame.combatIndicator, "TOPLEFT", -1.5, 1.5)
        border:SetPoint("BOTTOMRIGHT", unitFrame.combatIndicator, "BOTTOMRIGHT", 1.5, -1.5)
        border:SetFrameLevel(unitFrame.combatParent:GetFrameLevel() + 1)
        unitFrame.combatIndicator.border = border
    end

    local indicator = unitFrame.combatIndicator
    local round = BetterBlizzFramesDB.combatIndicatorRound and true or false
    if round and not indicator.round then
        local roundFrame = CreateFrame("Frame", nil, unitFrame.combatParent)
        roundFrame:SetPoint("CENTER", indicator, "CENTER")
        roundFrame.mask = unitFrame.combatParent:CreateMaskTexture()
        roundFrame.mask:SetTexture("Interface/Masks/CircleMaskScalable")
        roundFrame.mask:SetAllPoints(indicator)
        roundFrame.border = unitFrame.combatParent:CreateTexture(nil, "OVERLAY")
        indicator.round = roundFrame
        indicator.roundMasked = false
    end
    if indicator.round and indicator.roundMasked ~= round then
        indicator.roundMasked = round
        if round then
            indicator:AddMaskTexture(indicator.round.mask)
        else
            indicator:RemoveMaskTexture(indicator.round.mask)
        end
    end

    if darkModeOn or round then
        indicator:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    else
        indicator:SetTexCoord(0, 1, 0, 1)
    end
    indicator.border:SetBackdropBorderColor(vertexColor, vertexColor, vertexColor)
    indicator.border:SetAlpha(0)

    unitFrame.combatIndicator:ClearAllPoints()

    if unitFrame == PlayerFrame then
        xPos = xPos * -1 -- invert the xPos value for PlayerFrame
    end
    if mainAnchor == "LEFT" then
        if unitFrame == TargetFrame or unitFrame == FocusFrame then
            xPos = xPos + 38.5
            yPos = yPos - 6.5
        else
            xPos = xPos - 35
            yPos = yPos - 7
        end
    end

    if unitFrame == PlayerFrame then
        if mainAnchor == "TOP" or mainAnchor == "BOTTOM" then
            unitFrame.combatIndicator:SetPoint(reverseAnchor, unitFrame, mainAnchor, xPos + 6, yPos+5)
        else
            unitFrame.combatIndicator:SetPoint(mainAnchor, unitFrame, reverseAnchor, xPos + 6, yPos+5)
        end
    else
        unitFrame.combatIndicator:SetPoint(reverseAnchor, unitFrame, mainAnchor, xPos-9, yPos+5)
    end
    unitFrame.combatIndicator:SetScale(BetterBlizzFramesDB.combatIndicatorScale)
    if round then
        local size = indicator:GetWidth() * BetterBlizzFramesDB.combatIndicatorScale
        indicator.round:SetSize(size, size)
        BBF.ColorRoundIndicatorBorder(indicator.round, unit)
    end

    local icon
    local arenaBlocked = BetterBlizzFramesDB.combatIndicatorArenaOnly and not (inInstance and instanceType == "arena")
    local npcBlocked = BetterBlizzFramesDB.combatIndicatorPlayersOnly and not UnitIsPlayer(unit)
    if not arenaBlocked and not npcBlocked then
        if inCombat then
            icon = BetterBlizzFramesDB.combatIndicatorShowSwords and "Interface\\Icons\\ABILITY_DUALWIELD"
        elseif not BetterBlizzFramesDB.combatIndicatorHumanoidOnly or IsSappable(unit) then
            icon = BetterBlizzFramesDB.combatIndicatorShowSap and "Interface\\Icons\\Ability_Sap"
        else
            icon = BetterBlizzFramesDB.combatIndicatorCampfire and "Interface\\Icons\\Spell_Fire_Fire"
        end
    end

    if icon then
        indicator:SetTexture(icon)
        indicator:SetAlpha(1)
        if darkModeOn and not round and indicator:IsVisible() then
            indicator.border:SetAlpha(1)
        end
    else
        indicator:SetAlpha(0)
    end
    if indicator.round then
        indicator.round.border:SetAlpha(icon and round and 1 or 0)
    end
end



function BBF.CombatIndicatorCaller()
    BBF.CombatIndicator(TargetFrame, "target")
    BBF.CombatIndicator(FocusFrame, "focus")
    BBF.CombatIndicator(PlayerFrame, "player")
    local combatIndicators = {
        { frame = TargetFrame, setting = "targetCombatIndicator" },
        { frame = PlayerFrame, setting = "playerCombatIndicator" },
        { frame = FocusFrame, setting = "focusCombatIndicator" },
    }

    for _, data in pairs(combatIndicators) do
        local frame, setting = data.frame, data.setting
        if frame and frame.combatIndicator then
            if not BetterBlizzFramesDB[setting] or not BetterBlizzFramesDB.combatIndicator then
                frame.combatIndicator:SetAlpha(0)
                if frame.combatIndicator.border then
                    frame.combatIndicator.border:SetAlpha(0)
                end
                if frame.combatIndicator.round then
                    frame.combatIndicator.round.border:SetAlpha(0)
                end
            end
        end
    end
    BBF.UpdateCombatIndicatorShapeshiftEvent()
    --BBF:UpdateCombatBorder()
end



function BBF.RacialIndicator(unitFrame, unit)
    if not unitFrame or not BetterBlizzFramesDB.racialIndicator then return end

    local settingsPrefix = unit
    local racialIndicatorOn = BetterBlizzFramesDB[settingsPrefix .. "RacialIndicator"]
    if not racialIndicatorOn then return end

    local xPos = BetterBlizzFramesDB.racialIndicatorXPos + 29.5
    local yPos = BetterBlizzFramesDB.racialIndicatorYPos + 25
    local scale = BetterBlizzFramesDB.racialIndicatorScale * 1.2

    local raceIcon, isAtlas, npcIcon, shouldShow
    if UnitIsPlayer(unit) then
        local _, raceToken = UnitRace(unit)
        local race = BBF.GetRacialIndicatorRace(raceToken)
        if race then
            raceIcon, isAtlas = BBF.GetRacialIndicatorIcon(race, UnitSex(unit))
        end
        shouldShow = race and BetterBlizzFramesDB[BBF.GetRacialIndicatorKey(race, unit)]
    else
        npcIcon = BetterBlizzFramesDB.racialIndicatorNpcs and BBF.GetRacialIndicatorCreatureIcon(unit)
        shouldShow = npcIcon
    end

    if not unitFrame.racialIndicator then
        unitFrame.racialIndicator = CreateFrame("Frame", nil, unitFrame, "BackdropTemplate")
        unitFrame.racialIndicator:SetSize(21, 21)
        unitFrame.racialIndicator:SetPoint("CENTER", unitFrame, "CENTER", 23, 21)
        unitFrame.racialIndicator:SetFrameStrata("HIGH")

        unitFrame.racialIndicator.icon = unitFrame.racialIndicator:CreateTexture(nil, "OVERLAY")
        unitFrame.racialIndicator.icon:SetAllPoints(unitFrame.racialIndicator)

        unitFrame.racialIndicator.mask = unitFrame.racialIndicator:CreateMaskTexture()
        unitFrame.racialIndicator.mask:SetTexture("Interface/Masks/CircleMaskScalable")
        unitFrame.racialIndicator.mask:SetSize(21, 21)
        unitFrame.racialIndicator.mask:SetPoint("CENTER", unitFrame.racialIndicator.icon)

        unitFrame.racialIndicator.icon:AddMaskTexture(unitFrame.racialIndicator.mask)

        unitFrame.racialIndicator.border = unitFrame.racialIndicator:CreateTexture(nil, "OVERLAY")
        unitFrame.racialIndicator.border:SetAtlas("Capacitance-General-PortraitRing")
        unitFrame.racialIndicator.border:SetAllPoints(unitFrame.racialIndicator)
        unitFrame.racialIndicator.border:SetDesaturated(true)
--[[
        -- Create the border within the parent frame
        local border = CreateFrame("Frame", nil, unitFrame.racialIndicator, "BackdropTemplate")
        border:SetBackdrop({
            edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
            tileEdge = true,
            edgeSize = 8,
        })
        border:SetPoint("TOPLEFT", unitFrame.racialIndicator.icon, "TOPLEFT", -1.5, 1.5)
        border:SetPoint("BOTTOMRIGHT", unitFrame.racialIndicator.icon, "BOTTOMRIGHT", 1.5, -1.5)
        border:SetFrameLevel(unitFrame.racialIndicator:GetFrameLevel() + 1)
        unitFrame.racialIndicator.border = border

]]
    end

    unitFrame.racialIndicator:SetPoint("CENTER", unitFrame, "CENTER", xPos, yPos)
    unitFrame.racialIndicator:SetScale(scale)

    BBF.ColorRoundIndicatorBorder(unitFrame.racialIndicator, unit)

    if npcIcon then
        BBF.SetRacialIndicatorIcon(unitFrame.racialIndicator, npcIcon, false, true)
    elseif raceIcon then
        BBF.SetRacialIndicatorIcon(unitFrame.racialIndicator, raceIcon, isAtlas)
    end

    if shouldShow then
        unitFrame.racialIndicator:SetAlpha(1)
        --unitFrame.racialIndicator.border:SetAlpha(1)
    else
        unitFrame.racialIndicator:SetAlpha(0)
        --unitFrame.racialIndicator.border:SetAlpha(0)
    end
end

function BBF.RacialIndicatorCaller()
    BBF.RacialIndicator(TargetFrame, "target")
    BBF.RacialIndicator(FocusFrame, "focus")
    if not BetterBlizzFramesDB.racialIndicator then
        if TargetFrame.racialIndicator then TargetFrame.racialIndicator:SetAlpha(0) end
        if FocusFrame.racialIndicator then FocusFrame.racialIndicator:SetAlpha(0) end
    end
    if not BetterBlizzFramesDB.targetRacialIndicator then
        if TargetFrame.racialIndicator then TargetFrame.racialIndicator:SetAlpha(0) end
    end
    if not BetterBlizzFramesDB.focusRacialIndicator then
        if FocusFrame.racialIndicator then FocusFrame.racialIndicator:SetAlpha(0) end
    end
end



local function isValidUnit(unit)
    return unit and (unit == "player" or unit == "target" or unit == "focus")
end

-- Event Listener for Combat Indicator
local combatIndicatorFrame = CreateFrame("Frame")
combatIndicatorFrame:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_ENTERING_WORLD" then
        BBF.UpdateCombatIndicatorShapeshiftEvent()
    end
    if event == "UNIT_FLAGS" or event == "UNIT_MODEL_CHANGED" then
        if isValidUnit(unit) then
            if UnitIsUnit(unit, "target") then
                BBF.CombatIndicator(TargetFrame, "target")
            end
            if UnitIsUnit(unit, "focus") then
                BBF.CombatIndicator(FocusFrame, "focus")
            end
            if UnitIsUnit(unit, "player") then
                BBF.CombatIndicator(PlayerFrame, "player")
            end
        end
    end

    if event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED" then
        BBF.RacialIndicator(TargetFrame, "target")
        BBF.RacialIndicator(FocusFrame, "focus")
        BBF.ClassIndicator(TargetFrame, "target")
        BBF.ClassIndicator(FocusFrame, "focus")
        BBF.CombatIndicator(TargetFrame, "target")
        BBF.CombatIndicator(FocusFrame, "focus")
        BBF.CombatIndicator(PlayerFrame, "player")
    end
end)
combatIndicatorFrame:RegisterEvent("UNIT_FLAGS")
--combatIndicatorFrame:RegisterEvent("UNIT_COMBAT")
combatIndicatorFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
combatIndicatorFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
combatIndicatorFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

function BBF.UpdateCombatIndicatorShapeshiftEvent()
    if BetterBlizzFramesDB.combatIndicator and BetterBlizzFramesDB.combatIndicatorHumanoidOnly then
        combatIndicatorFrame:RegisterUnitEvent("UNIT_MODEL_CHANGED", "player", "target", "focus")
    else
        combatIndicatorFrame:UnregisterEvent("UNIT_MODEL_CHANGED")
    end
end
