local moveComboInForm = {
    [1] = true,
    [5] = true,
    [8] = true,
    -- [31] = true,
    -- [32] = true,
    -- [33] = true,
    -- [34] = true,
    -- [35] = true,
}

local comboNudgeHooked
local comboBlizzPoint

local function ComboPointsMovedElsewhere()
    local db = BetterBlizzFramesDB
    return (db.moveResourceDRUID and db.moveResourceStackPos and db.moveResourceStackPos["DRUID"]) or (db.moveResourceToTarget and db.moveResourceToTargetDruid)
end

local function ApplyComboNudge()
    local frame = DruidComboPointBarFrame
    if not frame and BBF.ComboPointBar and BBF.ReanchorComboPointBar then
        if not ComboPointsMovedElsewhere() then
            BBF.ReanchorComboPointBar()
        end
        return
    end
    if not frame or frame:IsProtected() or ComboPointsMovedElsewhere() then return end
    if BBF.HasNoPortrait("player") and BBF.PinClassFrameNoPortrait then
        BBF.PinClassFrameNoPortrait()
        return
    end
    if not comboBlizzPoint or frame:GetParent() ~= PlayerBottomManagedFrameContainer then return end

    frame.bbfNudging = true
    frame:ClearAllPoints()
    frame:SetPoint("TOP", PlayerBottomManagedFrameContainer, "TOP", comboBlizzPoint[1], comboBlizzPoint[2] + (BBF.classResourceNudgeY or 0) / frame:GetScale())
    frame.bbfNudging = false
end
BBF.ApplyClassResourceNudge = ApplyComboNudge

local function HookComboNudge()
    local frame = DruidComboPointBarFrame
    if comboNudgeHooked or not frame then return end
    comboNudgeHooked = true

    local point, relativeTo, _, x, y = frame:GetPoint(1)
    if point == "TOP" and relativeTo == PlayerBottomManagedFrameContainer then
        comboBlizzPoint = { x or 0, y or 0 }
    end

    hooksecurefunc(frame, "SetPoint", function(self, point, relativeTo, relativePoint, x, y)
        if self.bbfNudging or self.bbfPinning or self.bbfMoveResourceChanging or point ~= "TOP" then return end
        if type(relativeTo) == "number" then
            comboBlizzPoint = { relativeTo, relativePoint or 0 }
        elseif relativeTo == nil or relativeTo == PlayerBottomManagedFrameContainer then
            comboBlizzPoint = { x or 0, y or 0 }
        else
            return
        end
        if (BBF.classResourceNudgeY or 0) ~= 0 then
            ApplyComboNudge()
        end
    end)
end

local function SetComboNudge(y)
    if BBF.classResourceNudgeY == y then return end
    BBF.classResourceNudgeY = y
    HookComboNudge()
    ApplyComboNudge()
end

local altBarPower = {
    MANA = { type = Enum.PowerType.Mana, atlas = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Mana" },
    ENERGY = { type = Enum.PowerType.Energy, atlas = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Energy" },
}
local energyShowUntil = 0

local function AltBarToken()
    local db = BetterBlizzFramesDB
    local form = GetShapeshiftFormID()
    if moveComboInForm[form] then
        if db.createAltManaBarDruid and not db.createAltManaBarDruidManaOnly then
            return "MANA"
        end
    elseif not form and db.createAltEnergyBarDruid then
        if db.createAltEnergyBarDruidAlways or GetTime() < energyShowUntil then
            return "ENERGY"
        end
    end
end

local function SetAltBarLook(bar, token)
    if bar.powerToken == token then return end
    bar.powerToken = token
    local r, g, b, a = BBF.GetCustomPowerColor(token)
    if BBF.AltManaTextureOn() then
        bar:SetStatusBarTexture(BBF.altManaTexture)
        if not r then
            r, g, b = BBF.GetDefaultPowerColor(token)
        end
        bar:SetStatusBarColor(r, g, b, a or 1)
    else
        bar:SetStatusBarTexture(altBarPower[token].atlas)
        bar:SetStatusBarDesaturated(r and true or false)
        bar:SetStatusBarColor(r or 1, g or 1, b or 1, a or 1)
    end
    local fill = bar:GetStatusBarTexture()
    if bar.ManaBarMask and fill.bbfMask ~= bar.ManaBarMask then
        fill:AddMaskTexture(bar.ManaBarMask)
        fill.bbfMask = bar.ManaBarMask
    end
end

local function UpdateAltManaBar(cf)
    local bar = PlayerFrame.AltManaBarBBF
    if not bar then return end

    local token = AltBarToken()
    if token then
        local powerType = altBarPower[token].type
        SetAltBarLook(bar, token)
        local power = UnitPower("player", powerType)
        local percent = UnitPowerPercent("player", powerType, false, CurveConstants.ScaleTo100) or 0
        local percentText = string.format("%.0f%%", percent)

        bar:SetMinMaxValues(0, UnitPowerMax("player", powerType))
        bar:SetValue(power)

        local display = GetCVar("statusTextDisplay")
        if display == "BOTH" and BetterBlizzFramesDB.centerCurrentValueOnBars then
            display = "NUMERIC"
        end

        if display == "NONE" then
            bar.TextString:SetText("")
        elseif display == "NUMERIC" then
            bar.TextString:SetText(AbbreviateNumbers(power))
            if bar.LeftText then
                bar.LeftText:SetText("")
                bar.RightText:SetText("")
            end
        elseif display == "PERCENT" then
            bar.TextString:SetText(percentText)
        elseif display == "BOTH" and bar.LeftText and bar.RightText then
            bar.TextString:SetText("")
            bar.LeftText:SetText(percentText)
            bar.RightText:SetText(AbbreviateNumbers(power))
        end

        bar:Show()
        if not cf then
            local altTex = PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture
            local switched = not altTex:IsShown()
            PlayerFrame.PlayerFrameContainer.FrameTexture:Hide()
            altTex:Show()
            if switched then
                BBF.UpdateRetailPlayerMasks()
            end
        end
        if BBF.HasNoPortrait("player") and PlayerFrame.noPortraitMode then
            if BBF.BigPlayerHealthbar() then
                PlayerFrame.noPortraitMode.Texture:SetTexture(BBF.NoPortraitArt("Large-Alt-Unified"))
            else
                PlayerFrame.noPortraitMode.Texture:SetTexture(BBF.NoPortraitArt("Large-Alt"))
            end
        end
        SetComboNudge(-9)
    elseif bar:IsShown() then
        C_Timer.After(0.2, function()
            if AltBarToken() then return end
            SetComboNudge(0)
            if not cf and not AlternatePowerBar:IsShown() then
                PlayerFrame.PlayerFrameContainer.FrameTexture:Show()
                PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture:Hide()
                BBF.UpdateRetailPlayerMasks()
            end
            if BBF.HasNoPortrait("player") and PlayerFrame.noPortraitMode then
                if PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture:IsShown() then
                    if BBF.BigPlayerHealthbar() then
                        PlayerFrame.noPortraitMode.Texture:SetTexture(BBF.NoPortraitArt("Large-Alt-Unified"))
                    else
                        PlayerFrame.noPortraitMode.Texture:SetTexture(BBF.NoPortraitArt("Large-Alt"))
                    end
                else
                    if BBF.BigPlayerHealthbar() then
                        PlayerFrame.noPortraitMode.Texture:SetTexture(BBF.NoPortraitArt("Large-Unified"))
                    else
                        PlayerFrame.noPortraitMode.Texture:SetTexture(BBF.NoPortraitArt("Large"))
                    end
                end
            end
            bar:Hide()
        end)
    end
end

function BBF.UpdateAltManaBar()
    UpdateAltManaBar(BetterBlizzFramesDB.classicFrames)
end

function BBF.UpdateAltManaBarLook()
    PlayerFrame.AltManaBarBBF.powerToken = nil
    UpdateAltManaBar(BetterBlizzFramesDB.classicFrames)
end



local manaOnlyTextKeys = { "ManaBarText", "LeftText", "RightText" }
local manaOnlyCopyKeys = { "cvar", "textLockable", "forceShow", "forceHideText", "capNumericDisplay", "numericDisplayTransformFunc", "disableMaxValue", "disablePercentages", "showNumeric", "showPercentage", "zeroText", "alwaysPrefix" }

local function CreateManaOnlyBar(isActive, extraEvent)
    local stock = PlayerFrame.manabar
    if not stock or PlayerFrame.ManaOnlyBarBBF then return end
    local db = BetterBlizzFramesDB
    local manaType = Enum.PowerType.Mana
    local active = false
    local guard = false
    local needsPlacing = true
    local wasCentered

    local bar = CreateFrame("StatusBar", nil, stock)
    bar:SetAllPoints(stock)
    bar:SetFrameLevel(stock:GetFrameLevel())
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    bar:SetMinMaxValues(0, 1)
    bar:Hide()
    bar.fill = bar:GetStatusBarTexture()
    bar.masks = {}
    bar.UpdateTextStringWithValues = TextStatusBarMixin.UpdateTextStringWithValues
    bar.GetNumericDisplay = TextStatusBarMixin.GetNumericDisplay
    bar.texts = {}
    for _, key in ipairs(manaOnlyTextKeys) do
        bar.texts[key] = bar:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
    end
    bar.TextString = bar.texts.ManaBarText
    bar.LeftText = bar.texts.LeftText
    bar.RightText = bar.texts.RightText

    hooksecurefunc(stock, "SetFrameLevel", function(_, level)
        bar:SetFrameLevel(level)
    end)

    local function AddMasks(src)
        for i = 1, src:GetNumMaskTextures() do
            local mask = src:GetMaskTexture(i)
            if mask and not bar.masks[mask] then
                bar.fill:AddMaskTexture(mask)
                bar.masks[mask] = true
            end
        end
    end

    local function CopyLook()
        local src = stock:GetStatusBarTexture()
        if not src then return end
        local atlas = src:GetAtlas()
        if atlas then
            bar.fill:SetAtlas(atlas, false)
        else
            bar.fill:SetTexture(src:GetTexture())
        end
        bar.fill:SetTexCoord(src:GetTexCoord())
        bar.fill:SetDrawLayer(src:GetDrawLayer())
        bar.fill:SetDesaturated(src:IsDesaturated())
        local r, g, b = BBF.ReadColor(stock, true)
        bar:SetStatusBarColor(r, g, b, 1)
        AddMasks(src)
    end

    local function DefaultLook()
        if BBF.UnitFrameTextureOn("mana") and BBF.manaTexture then
            bar.fill:SetTexture(BBF.manaTexture)
            local r, g, b = BBF.GetCustomPowerColor and BBF.GetCustomPowerColor("MANA")
            if not r and BBF.GetDefaultPowerColor then
                r, g, b = BBF.GetDefaultPowerColor("MANA", stock)
            end
            bar:SetStatusBarColor(r or 0, g or 0, b or 1, 1)
        else
            bar.fill:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Bar-Mana", false)
            bar:SetStatusBarColor(1, 1, 1, 1)
        end
        local src = stock:GetStatusBarTexture()
        if src then
            bar.fill:SetDrawLayer(src:GetDrawLayer())
            AddMasks(src)
        end
    end

    local function ShowingMana()
        return UnitPowerType("player") == manaType
    end

    local function HideFill()
        local src = stock:GetStatusBarTexture()
        if not src then return end
        if not src.bbfManaOnlyHooked then
            src.bbfManaOnlyHooked = true
            hooksecurefunc(src, "SetAlpha", function(self)
                if guard or not active then return end
                guard = true
                self:SetAlpha(0)
                guard = false
            end)
        end
        guard = true
        src:SetAlpha(active and 0 or 1)
        guard = false
    end

    local function OnStockLook()
        if ShowingMana() then
            CopyLook()
        end
        if active then
            HideFill()
        end
    end
    hooksecurefunc(stock, "SetStatusBarTexture", OnStockLook)
    hooksecurefunc(stock, "SetStatusBarColor", OnStockLook)

    local function MarkMoved()
        needsPlacing = true
    end

    for _, key in ipairs(manaOnlyTextKeys) do
        hooksecurefunc(stock[key], "SetParent", MarkMoved)
        hooksecurefunc(stock[key], "SetScale", MarkMoved)
    end

    local function HideStockTexts(hidden)
        BBF.SetStatusTextHidden(stock.Spark, "manaOnly", hidden)
        for _, key in ipairs(manaOnlyTextKeys) do
            BBF.SetStatusTextHidden(stock[key], "manaOnly", hidden)
        end
    end

    local function TextLayout(key)
        local x, y, anchor = 0, 0, bar
        local npTex = BBF.HasNoPortrait("player") and PlayerFrame.noPortraitMode and PlayerFrame.noPortraitMode.Texture
        local cfTex = db.classicFrames and PlayerFrame.ClassicFrame and PlayerFrame.ClassicFrame.Texture
        if npTex then
            local leftX, manaY = BBF.NoPortraitManaTextOffsets()
            anchor, y = npTex, manaY
            x = key == "LeftText" and leftX or key == "RightText" and -67 or 2
        elseif cfTex then
            anchor, y = cfTex, -8.5
            x = key == "LeftText" and 107.5 or key == "RightText" and -7 or 52
        else
            x = key == "LeftText" and 1.5 or key == "RightText" and -2 or 0
        end
        local point = key == "LeftText" and "LEFT" or key == "RightText" and "RIGHT" or "CENTER"
        return point, anchor, x, y
    end

    local function StyleText(key)
        local own, src = bar.texts[key], stock[key]
        local alpha = own:GetAlpha()
        own:SetDrawLayer(src:GetDrawLayer())
        own:SetFontObject(src:GetFontObject())
        local font, size, flags = src:GetFont()
        if font then
            own:SetFont(font, size, flags)
        end
        local r, g, b = BBF.ReadColor(src, true)
        own:SetTextColor(r, g, b, alpha)
        own:SetShadowColor(src:GetShadowColor())
        own:SetShadowOffset(src:GetShadowOffset())
    end

    local function PlaceTexts()
        local centered = db.centerCurrentValueOnBars
        local layoutActive = BBF.StatusTextsActive(PlayerFrame)
        if layoutActive and not needsPlacing and centered == wasCentered then return end
        needsPlacing = not layoutActive
        wasCentered = centered
        for _, key in ipairs(manaOnlyTextKeys) do
            local own, src = bar.texts[key], stock[key]
            local parent = src:GetParent()
            own:SetParent(parent == stock and bar or parent)
            own:SetScale(src:GetScale())
            own:ClearAllPoints()
            if key == "RightText" and centered then
                own:SetPoint("CENTER", bar.texts.ManaBarText, "CENTER", 0, 0)
                own:SetJustifyH("CENTER")
            else
                local point, anchor, x, y = TextLayout(key)
                own:SetPoint(point, anchor, point, x, y)
                own:SetJustifyH(point)
            end
        end
        BBF.ApplyStatusTexts(PlayerFrame)
    end

    local function HideTexts()
        bar.LeftText:Hide()
        bar.RightText:Hide()
        bar.TextString:Hide()
    end

    local function GetMana()
        return UnitPower("player", manaType), UnitPowerMax("player", manaType)
    end

    local function UpdateTexts()
        if not active then return end
        local mana, maxMana = GetMana()
        local noMana = not issecretvalue(maxMana) and maxMana <= 0
        if noMana or BetterBlizzFramesDB.alwaysHideStatusBarTexts then
            HideTexts()
            return
        end
        if issecretvalue(mana) or issecretvalue(maxMana) then
            HideTexts()
            local shown = (stock.cvar and GetCVar(stock.cvar) == "1" and stock.textLockable) or stock.forceShow or ((stock.lockShow or 0) > 0 and not stock.forceHideText)
            if shown then
                local mode = GetCVar("statusTextDisplay")
                if stock.showNumeric and stock.showPercentage then
                    mode = "BOTH"
                elseif stock.showNumeric then
                    mode = "NUMERIC"
                elseif stock.showPercentage then
                    mode = "PERCENT"
                end
                if stock.disablePercentages and mode == "PERCENT" then
                    mode = "NUMERIC"
                end
                local formatNumber = stock.capNumericDisplay and AbbreviateLargeNumbers or BreakUpLargeNumbers
                local value = formatNumber(mana)
                if mode == "BOTH" then
                    if not stock.disablePercentages then
                        bar.LeftText:SetText(string.format("%.0f%%", UnitPowerPercent("player", manaType, false, CurveConstants.ScaleTo100)))
                        bar.LeftText:Show()
                    end
                    bar.RightText:SetText(value)
                    bar.RightText:Show()
                elseif mode == "PERCENT" then
                    bar.TextString:SetText(string.format("%.0f%%", UnitPowerPercent("player", manaType, false, CurveConstants.ScaleTo100)))
                    bar.TextString:Show()
                else
                    bar.TextString:SetText(stock.disableMaxValue and value or string.format("%s / %s", value, formatNumber(maxMana)))
                    bar.TextString:Show()
                end
            end
        else
            for _, key in ipairs(manaOnlyCopyKeys) do
                bar[key] = stock[key]
            end
            bar.lockShow = stock.lockShow or 0
            bar.prefix = stock.prefix and MANA
            bar:UpdateTextStringWithValues(bar.TextString, mana, 0, maxMana)
        end

        if BBF.statusBarTextHookBBF then
            local setting = BBF.statusBarTextFormatMode
            local value = AbbreviateNumbers(mana)
            if setting == "BOTH" then
                bar.RightText:SetText(value)
            elseif setting == "NUMERIC" and BBF.statusBarTextFormatSingle then
                bar.TextString:SetText(value)
            elseif setting == "NUMERIC" or setting == "NONE" then
                bar.TextString:SetText(string.format("%s / %s", value, AbbreviateNumbers(maxMana)))
            end
        end
        if db.centerCurrentValueOnBars then
            bar.LeftText:Hide()
        end
    end
    hooksecurefunc(stock, "ShowStatusBarText", UpdateTexts)
    hooksecurefunc(stock, "HideStatusBarText", UpdateTexts)
    hooksecurefunc(stock, "SetForceShow", UpdateTexts)
    BBF.UpdateManaOnlyTexts = UpdateTexts

    local function UpdateValue(snap)
        local mana, maxMana = GetMana()
        bar:SetMinMaxValues(0, maxMana)
        local interp = not snap and db.smoothBars and db.smoothManabars and BBF.hasBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut
        if interp then
            bar:SetValue(mana, interp)
        else
            bar:SetValue(mana)
        end
        UpdateTexts()
    end

    local function SetStockAlpha(alpha)
        local ov = stock.bbfSmoothOverlay
        if ov then ov:SetAlpha(alpha) end
        if stock.FeedbackFrame then stock.FeedbackFrame:SetAlpha(alpha) end
        if stock.FullPowerFrame then stock.FullPowerFrame:SetAlpha(alpha) end
        if stock.ManaCostPredictionBar then stock.ManaCostPredictionBar:SetAlpha(alpha) end
    end

    local function Refresh()
        local state = isActive() and not UnitHasVehicleUI("player") or false
        if state == active then
            if state then
                SetStockAlpha(0)
                UpdateValue()
            end
            return
        end
        active = state
        HideFill()
        SetStockAlpha(state and 0 or 1)
        HideStockTexts(state)
        bar:SetShown(state)
        if state then
            for _, key in ipairs(manaOnlyTextKeys) do
                StyleText(key)
            end
            PlaceTexts()
            UpdateValue(true)
        else
            HideTexts()
        end
    end

    local f = CreateFrame("Frame")
    f:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
    f:RegisterUnitEvent("UNIT_MAXPOWER", "player")
    f:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
    f:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player")
    f:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player")
    f:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:RegisterEvent("CVAR_UPDATE")
    if extraEvent then
        f:RegisterEvent(extraEvent)
    end
    f:SetScript("OnEvent", function(_, evt, arg1, ptype)
        if evt == "CVAR_UPDATE" then
            if arg1 == "statusText" or arg1 == "statusTextDisplay" then UpdateTexts() end
            return
        end
        if (evt == "UNIT_POWER_FREQUENT" or evt == "UNIT_MAXPOWER") and ptype ~= "MANA" then return end
        Refresh()
    end)

    DefaultLook()
    if ShowingMana() then
        CopyLook()
    end
    PlayerFrame.ManaOnlyBarBBF = bar
    Refresh()
end

function BBF.CreateAltManaBar()
    local db = BetterBlizzFramesDB
    if UnitClassBase("player") ~= "DRUID" then return end
    if db.createAltManaBarDruidManaOnly then
        CreateManaOnlyBar(function()
            return UnitPowerType("player") ~= Enum.PowerType.Mana
        end)
    end
    if PlayerFrame.AltManaBarBBF then
        UpdateAltManaBar(db.classicFrames)
        return
    end
    if not ((db.createAltManaBarDruid and not db.createAltManaBarDruidManaOnly) or db.createAltEnergyBarDruid) then return end
    if BBF.HasNoPortrait("player") and (db.hideUnitFramePlayerMana or BBF.HidePlayerSecondResource()) then return end
    if BBF.IsMiniFrame(PlayerFrame) then return end
    local cf = db.classicFrames
    local noPortrait = BBF.HasNoPortrait("player")
    local portraitArt = not cf and not noPortrait and not BBF.SymmetricPlayerOn()
    local foreverArt = portraitArt and not BBF.RetailTexturesOn("player")
    local retailArt = portraitArt and BBF.RetailTexturesOn("player")
    local symmetric = not cf and not noPortrait and BBF.SymmetricPlayerOn()
    local pixel = noPortrait and db.noPortraitPixelBorder

    local bar = CreateFrame("StatusBar", "AltManaBarBBF", PlayerFrame)
    if cf then
        bar:SetSize(108, 12)
        bar:SetPoint("BOTTOMLEFT", PlayerFrame, "BOTTOMLEFT", 93, 17)
    elseif pixel then
        bar.ManaBarMask = bar:CreateMaskTexture()
        BBF.PlacePixelBorderAltBar(bar)
    elseif noPortrait then
        bar:SetSize(127, 11)
        bar:SetPoint("BOTTOMLEFT", PlayerFrame, "BOTTOMLEFT", 83, 18)
    elseif symmetric then
        bar:SetSize(137, 9.5)
        bar:SetPoint("BOTTOMLEFT", PlayerFrame, "BOTTOMLEFT", 75, 19)
    elseif retailArt then
        bar:SetSize(130, 12)
        bar:SetPoint("BOTTOMLEFT", PlayerFrame, "BOTTOMLEFT", 82, 17)
    else
        bar:SetSize(124, 10)
        bar:SetPoint("BOTTOMLEFT", PlayerFrame, "BOTTOMLEFT", 87, 18)
    end
    if foreverArt then
        bar.ManaBarMask = bar:CreateMaskTexture()
        bar.ManaBarMask:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Bar-Mana-Mask")
        BBF.SizeForeverAltManaBar(bar)
    elseif retailArt or symmetric then
        bar.ManaBarMask = bar:CreateMaskTexture()
        bar.bbfRetailMask = true
        BBF.MaskRetailAltManaBar(bar)
    elseif noPortrait and not pixel then
        bar.ManaBarMask = bar:CreateMaskTexture()
        bar.ManaBarMask:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Bar-Mana-Mask")
        bar.ManaBarMask:SetSize(130, 17)
        bar.ManaBarMask:SetPoint("TOPLEFT", bar, "TOPLEFT", -1, 3.2)
    end
    SetAltBarLook(bar, "MANA")
    bar:SetMinMaxValues(0, 100)
    bar:Hide()

    bar.overlay = CreateFrame("Frame", nil, bar)
    bar.overlay:SetFrameStrata("DIALOG")

    if cf then
        bar.Background = bar:CreateTexture(nil, "BACKGROUND")
        bar.Background:SetAllPoints()
        bar.Background:SetColorTexture(0, 0, 0, 0.5)

        bar.Border = bar:CreateTexture(nil, "OVERLAY")
        bar.Border:SetSize(0, 16)
        bar.Border:SetTexture("Interface\\CharacterFrame\\UI-CharacterFrame-GroupIndicator")
        bar.Border:SetTexCoord(0.125, 0.250, 1, 0)
        bar.Border:SetPoint("TOPLEFT", 6, 0)
        bar.Border:SetPoint("TOPRIGHT", -6, 0)

        bar.LeftBorder = bar:CreateTexture(nil, "OVERLAY")
        bar.LeftBorder:SetSize(16, 16)
        bar.LeftBorder:SetTexture("Interface\\CharacterFrame\\UI-CharacterFrame-GroupIndicator")
        bar.LeftBorder:SetTexCoord(0, 0.125, 1, 0)
        bar.LeftBorder:SetPoint("RIGHT", bar.Border, "LEFT")

        bar.RightBorder = bar:CreateTexture(nil, "OVERLAY")
        bar.RightBorder:SetSize(16, 16)
        bar.RightBorder:SetTexture("Interface\\CharacterFrame\\UI-CharacterFrame-GroupIndicator")
        bar.RightBorder:SetTexCoord(0.125, 0, 1, 0)
        bar.RightBorder:SetPoint("LEFT", bar.Border, "RIGHT")

        for _, border in ipairs({ bar.Border, bar.LeftBorder, bar.RightBorder }) do
            border.bbfDefaultShade = 0x8B / 255
            border.bbfBronzeShade = 0.75
            border:SetVertexColor(border.bbfDefaultShade, border.bbfDefaultShade, border.bbfDefaultShade)
        end
    elseif noPortrait and not pixel then
        bar.Background = bar:CreateTexture(nil, "BACKGROUND")
        bar.Background:SetAllPoints()
        bar.Background:SetColorTexture(0, 0, 0, 0.5)
    end

    local display = GetCVar("statusTextDisplay")

    -- Center text like ManaBarText
    local xtraOffset = noPortrait and 0 or cf and -1 or retailArt and -1 or -0.5
    local wideHealth = retailArt and BBF.BigPlayerHealthbar() and not BBF.BigHealthbarReduced(PlayerFrame) and BBF.PlayerManaHiddenArt()
    local extraXOffset = noPortrait and 0.5 or wideHealth and -3 or retailArt and -1.5 or 0
    bar.TextString = bar.overlay:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
    local f,s,o = AlternatePowerBar.TextString:GetFont()
    bar.TextString:SetFont(f,s,o)
    bar.TextString:ClearAllPoints()
    bar.TextString:SetPoint("CENTER",bar,"CENTER",2+extraXOffset,xtraOffset)

    C_Timer.After(0.5, function()
        local f,s,o = AlternatePowerBar.TextString:GetFont()
        bar.TextString:SetFont(f,s,o)
    end)

    -- Left and Right (only created if BOTH is set)
    if display == "BOTH" then
        bar.LeftText = bar.overlay:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
        local f,s,o = AlternatePowerBar.LeftText:GetFont()
        bar.LeftText:SetFont(f,s,o)
        bar.LeftText:SetPoint("LEFT",bar,"LEFT",retailArt and 1.5 or 2,xtraOffset)

        bar.RightText = bar.overlay:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
        local f,s,o = AlternatePowerBar.RightText:GetFont()
        bar.RightText:SetFont(f,s,o)
        bar.RightText:SetPoint("RIGHT",bar,"RIGHT",(foreverArt or cf) and -2 or 0,xtraOffset)

        C_Timer.After(0.5, function()
            local f, s, o = AlternatePowerBar.LeftText:GetFont()
            bar.LeftText:SetFont(f, s, o)
            local f, s, o = AlternatePowerBar.RightText:GetFont()
            bar.RightText:SetFont(f, s, o)
        end)
    end

    local lastForm = GetShapeshiftFormID()
    local energyTimer
    local f = CreateFrame("Frame")
    f:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
    f:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
    f:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent", function(_, evt, unit, ptype)
        if evt == "UNIT_POWER_UPDATE" and ptype ~= bar.powerToken then return end
        if evt == "UPDATE_SHAPESHIFT_FORM" then
            local form = GetShapeshiftFormID()
            if lastForm and not form and db.createAltEnergyBarDruid and not db.createAltEnergyBarDruidAlways then
                energyShowUntil = GetTime() + 5
                if energyTimer then energyTimer:Cancel() end
                energyTimer = C_Timer.NewTimer(6, function()
                    energyTimer = nil
                    UpdateAltManaBar(cf)
                end)
            end
            lastForm = form
        end
        UpdateAltManaBar(cf)
    end)

    if display == "NONE" then
        bar:EnableMouse(true)
        bar:SetScript("OnEnter", function(self)
            local powerType = altBarPower[self.powerToken].type
            local power = UnitPower("player", powerType)
            local maxPower = UnitPowerMax("player", powerType)
            self.TextString:SetText(BreakUpLargeNumbers(power) .. " / " .. BreakUpLargeNumbers(maxPower))
        end)

        bar:SetScript("OnLeave", function(self)
            self.TextString:SetText("")
        end)
    end
    PlayerFrame.AltManaBarBBF = bar
    if cf and BBF.ClassicBronzeTintActive() then
        BBF.UpdateBronzeTint()
    end
    BBF.ApplyStatusTexts(PlayerFrame)
    UpdateAltManaBar(cf)
    if cf and BBF.UpdateBronzeTint then
        BBF.UpdateBronzeTint()
    end
end