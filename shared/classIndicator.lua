local SIZE = BBF.isMainline and 20 or 21
local BASE_SCALE = BBF.isForever and 1 or BBF.isMainline and 1.15 or 1.2

local function GetBaseOffset()
    if BBF.isForever then
        if BetterBlizzFramesDB.classicFrames then return 44, -24 end
        return 45, -20
    elseif BBF.isMainline then
        if BetterBlizzFramesDB.classicFrames then return 39, -22 end
        return 41, -16
    end
    return 34.5, -16
end

local function CreateClassIndicator(unitFrame)
    local indicator = CreateFrame("Frame", nil, unitFrame)
    indicator:SetSize(SIZE, SIZE)
    indicator:SetFrameStrata("HIGH")

    indicator.icon = indicator:CreateTexture(nil, "OVERLAY")
    indicator.icon:SetAllPoints(indicator)

    indicator.mask = indicator:CreateMaskTexture()
    indicator.mask:SetTexture("Interface/Masks/CircleMaskScalable")
    indicator.mask:SetAllPoints(indicator.icon)
    indicator.icon:AddMaskTexture(indicator.mask)

    indicator.border = indicator:CreateTexture(nil, "OVERLAY")

    unitFrame.classIndicator = indicator
    return indicator
end

function BBF.SetClassIndicatorIcon(icon, unit)
    local class = UnitClassBase(unit)
    if BBF.SetSecretClassIcon(icon, unit, class) then return end
    if BBF.isMainline then
        icon:SetAtlas(GetClassAtlas(class))
    else
        icon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
        icon:SetTexCoord(unpack(CLASS_ICON_TCOORDS[class]))
    end
end

function BBF.ClassIndicator(unitFrame, unit)
    if not unitFrame then return end
    local db = BetterBlizzFramesDB
    local indicator = unitFrame.classIndicator
    if not db.classIndicator or not db[unit .. "ClassIndicator"] or not UnitIsPlayer(unit) then
        if indicator then
            indicator:Hide()
        end
        return
    end

    indicator = indicator or CreateClassIndicator(unitFrame)
    local x, y = GetBaseOffset()
    indicator:SetPoint("CENTER", unitFrame, "CENTER", db.classIndicatorXPos + x, db.classIndicatorYPos + y)
    indicator:SetScale(db.classIndicatorScale * BASE_SCALE)
    if unitFrame.noPortraitMode then
        indicator:SetFrameLevel(unitFrame.noPortraitMode:GetFrameLevel() + 2)
    end

    BBF.ColorRoundIndicatorBorder(indicator, unit, db.classIndicatorClassColorBorder)
    BBF.SetClassIndicatorIcon(indicator.icon, unit)
    indicator:Show()
end

function BBF.ClassIndicatorCaller()
    BBF.ClassIndicator(TargetFrame, "target")
    BBF.ClassIndicator(FocusFrame, "focus")
end
