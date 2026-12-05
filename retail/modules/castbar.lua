local L = BBF.L
local spellBars = {}
local castBarsCreated = false
local petCastbarCreated = false

local UnitCastingInfo = UnitCastingInfo
local UnitChannelInfo = UnitChannelInfo
local classicCastbarTexture = 137012
local customCastbarTexture = false
local nonInterruptibleTexture
local UpdateCustomSpellBarTexture
local castbarBgTexture

local function ApplyCastbarBackground(castBar)
    local bg = castBar and castBar.Background
    if not bg or not castbarBgTexture or bg.bbfBgApplying then return end
    bg.bbfBgApplying = true
    bg:SetTexture(castbarBgTexture)
    bg:SetDesaturated(false)
    local c = BetterBlizzFramesDB.unitFrameCastbarBgColor or { 0, 0, 0, 0.6 }
    bg:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
    bg.bbfBgApplying = nil
    if not bg.bbfBgHooked then
        bg.bbfBgHooked = true
        local function Reapply()
            if castbarBgTexture and not bg.bbfBgApplying then
                ApplyCastbarBackground(castBar)
            end
        end
        hooksecurefunc(bg, "SetTexture", Reapply)
        hooksecurefunc(bg, "SetAtlas", Reapply)
        hooksecurefunc(bg, "SetColorTexture", Reapply)
        hooksecurefunc(bg, "SetVertexColor", Reapply)
        hooksecurefunc(bg, "SetDesaturated", Reapply)
    end
end

function BBF.UpdateCastbarBackgrounds()
    local db = BetterBlizzFramesDB
    castbarBgTexture = db.changeUnitFrameCastbarTexture and db.changeUnitFrameCastbarBg and BBF.LSM:Fetch(BBF.LSM.MediaType.STATUSBAR, db.unitFrameCastbarBgTexture or "Solid") or nil
    if not castbarBgTexture then return end
    ApplyCastbarBackground(PlayerCastingBarFrame)
    ApplyCastbarBackground(TargetFrameSpellBar)
    ApplyCastbarBackground(FocusFrameSpellBar)
    for i = 1, 5 do
        local boss = _G["Boss"..i.."TargetFrame"]
        ApplyCastbarBackground(boss and boss.spellbar)
    end
    for _, spellbar in pairs(spellBars) do
        ApplyCastbarBackground(spellbar)
    end
end

function BBF.UpdateClassicCastbarTexture(texture, nonIntTexture)
    customCastbarTexture = BetterBlizzFramesDB.changeUnitFrameCastbarTexture or false
    classicCastbarTexture = customCastbarTexture and texture or 137012
    nonInterruptibleTexture = customCastbarTexture and nonIntTexture ~= texture and nonIntTexture or nil
    for _, castBar in ipairs({ PlayerCastingBarFrame, TargetFrameSpellBar, FocusFrameSpellBar }) do
        BBF.UpdateNonInterruptibleTexture(castBar)
    end
    for _, spellbar in pairs(spellBars) do
        UpdateCustomSpellBarTexture(spellbar)
    end
    BBF.UpdateCastbarBackgrounds()
end

local targetSpellBarTexture = TargetFrameSpellBar:GetStatusBarTexture()
local focusSpellBarTexture = FocusFrameSpellBar:GetStatusBarTexture()
local highlightStartTime = BetterBlizzFramesDB.castBarInterruptHighlighterStartTime
local highlightEndTime = BetterBlizzFramesDB.castBarInterruptHighlighterEndTime
local edgeColor = BetterBlizzFramesDB.castBarInterruptHighlighterInterruptRGB
local middleColor = BetterBlizzFramesDB.castBarInterruptHighlighterDontInterruptRGB
local colorMiddle = BetterBlizzFramesDB.castBarInterruptHighlighterColorDontInterrupt
local castBarNoInterruptColor = BetterBlizzFramesDB.castBarNoInterruptColor
local castBarDelayedInterruptColor = BetterBlizzFramesDB.castBarDelayedInterruptColor
local castBarRecolorInterrupt = BetterBlizzFramesDB.castBarRecolorInterrupt
local castBarInterruptHighlighter = BetterBlizzFramesDB.castBarInterruptHighlighter
local targetCastbarEdgeHighlight = BetterBlizzFramesDB.targetCastbarEdgeHighlight
local focusCastbarEdgeHighlight = BetterBlizzFramesDB.focusCastbarEdgeHighlight
local recolorCastbars = BetterBlizzFramesDB.recolorCastbars
local castbarColors = {
    standard        = BetterBlizzFramesDB.castbarCastColor,
    interrupted     = { 1, 0, 0 },
    channel       = BetterBlizzFramesDB.castbarChannelColor,
    uninterruptable = BetterBlizzFramesDB.castbarUninterruptableColor,
}
local defaultCastbarColors = {
    standard        = { 1, 0.7, 0 },
    interrupted     = { 1, 0, 0 },
    channel       = { 0, 1, 0 },
    uninterruptable = { 0.7, 0.7, 0.7 },
}


castbarColors.defaultStandard = { 1.0, 0.7, 0.0 }
castbarColors.defaultChannel = { 0.0, 1.0, 0.0 }
castbarColors.defaultUninterruptable = { 0.7, 0.7, 0.7 }
castbarColors.colorDefaultStandard = CreateColor(1.0, 0.7, 0.0, 1)
castbarColors.colorDefaultChannel = CreateColor(0.0, 1.0, 0.0, 1)
castbarColors.colorDefaultUninterruptable = CreateColor(0.7, 0.7, 0.7, 1)

local function BarHasCast(castBar)
    return castBar.casting or castBar.channeling or castBar.reverseChanneling
end

local CastStopEvents = {
    UNIT_SPELLCAST_STOP             = true,
    UNIT_SPELLCAST_CHANNEL_STOP     = true,
    UNIT_SPELLCAST_INTERRUPTED      = true,
    UNIT_SPELLCAST_EMPOWER_STOP     = true,
}

local CastStartEvents = {
    UNIT_SPELLCAST_START            = true,
    UNIT_SPELLCAST_CHANNEL_START    = true,
    UNIT_SPELLCAST_EMPOWER_START    = true,
    PLAYER_TARGET_CHANGED           = true,
    PLAYER_FOCUS_CHANGED            = true,
}

local CastUpdateEvents = {
    UNIT_SPELLCAST_DELAYED          = true,
    UNIT_SPELLCAST_CHANNEL_UPDATE   = true,
    UNIT_SPELLCAST_EMPOWER_UPDATE   = true,
}

local function CastbarColorOnEventBody(self, event, unitTarget, castGUID, spellID, interruptedByOrCastBarID)
    local colors = castbarColors
    local unitToken = self.unit
    local castBarTexture = self:GetStatusBarTexture()
    local notInterruptible
    local isAttackable
    local _

    if CastStopEvents[event] then
        if event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
            self.channelDone = event == "UNIT_SPELLCAST_CHANNEL_STOP" and interruptedByOrCastBarID == nil and (self.channelDone or not self.stoppedCast)
            self.stoppedCast = true
            if interruptedByOrCastBarID ~= nil then
                self.wasKicked = true
            end
        end
    elseif CastStartEvents[event] then
        self.wasKicked = nil
        self.stoppedCast = nil
        self.channelDone = nil
        self.lastNotInterruptible = nil
    end

    local stoppedCast = self.stoppedCast

    if unitToken then
        if self.casting then
            self.lastCastType = "cast"
            _, _, _, _, _, _, _, notInterruptible = UnitCastingInfo(unitToken)
        elseif self.channeling then
            self.lastCastType = "channel"
            _, _, _, _, _, _, notInterruptible = UnitChannelInfo(unitToken)
        end
        isAttackable = UnitCanAttack("player", unitToken)
    end

    if notInterruptible ~= nil then
        self.lastNotInterruptible = notInterruptible
    end

    local kickNotReady = castBarRecolorInterrupt and BBF.interruptReady == false and isAttackable
    if kickNotReady then
        if notInterruptible == nil then
            notInterruptible = self.lastNotInterruptible
        end
        if self.channelDone then
            stoppedCast = nil
        end
    end
    self.kickSoon = kickNotReady and not self.stoppedCast
    self.kickSoonNotInterruptible = notInterruptible

    if not self.textureChangedNeedsColor then
        if stoppedCast then
            castBarTexture:SetDesaturated(false)
            self:SetStatusBarColor(1, 1, 1, 1)
            return
        end
        if colors.enabled then
            if castBarTexture then
                castBarTexture:SetDesaturated(true)
            end
            if kickNotReady then
                if colors.colorInterruptNotReady and notInterruptible ~= nil then
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        colors.colorUninterruptable,
                        colors.colorInterruptNotReady
                    )
                else
                    self:SetStatusBarColor(unpack(colors.interruptNotReady or {0.7, 0.7, 0.7, 1}))
                end
            elseif self.casting then
                if colors.colorStandard then
                    if notInterruptible ~= nil then
                        castBarTexture:SetVertexColorFromBoolean(
                            notInterruptible,
                            colors.colorUninterruptable,
                            colors.colorStandard
                        )
                    else
                        self:SetStatusBarColor(unpack(colors.standard or {1.0, 0.7, 0.0, 1}))
                    end
                else
                    self:SetStatusBarColor(unpack(colors.standard or {1.0, 0.7, 0.0, 1}))
                end
            elseif self.channeling then
                if colors.colorChannel then
                    if notInterruptible ~= nil then
                        castBarTexture:SetVertexColorFromBoolean(
                            notInterruptible,
                            colors.colorUninterruptable,
                            colors.colorChannel
                        )
                    else
                        self:SetStatusBarColor(unpack(colors.channel or {0.0, 1.0, 0.0, 1}))
                    end
                else
                    self:SetStatusBarColor(unpack(colors.channel or {0.0, 1.0, 0.0, 1}))
                end
            else
                self:SetStatusBarColor(unpack(colors.standard or {1.0, 0.7, 0.0, 1}))
            end
            self.changedBarColor = true
        elseif kickNotReady then
            if castBarTexture then
                castBarTexture:SetDesaturated(true)
            end
            if notInterruptible ~= nil then
                castBarTexture:SetVertexColorFromBoolean(
                    notInterruptible,
                    colors.colorDefaultUninterruptable,
                    colors.colorInterruptNotReady
                )
            else
                self:SetStatusBarColor(unpack(colors.interruptNotReady or {0.7, 0.7, 0.7, 1}))
            end
            self.changedBarColor = true
        elseif self.changedBarColor then
            if castBarTexture then
                castBarTexture:SetDesaturated(false)
            end
            self:SetStatusBarColor(1, 1, 1)
            self.changedBarColor = nil
        end
    else
        self:SetStatusBarTexture(classicCastbarTexture)
        if stoppedCast then
            self:SetStatusBarColor(1, 0, 0, 1)
            return
        end
        if colors.enabled then
            if kickNotReady then
                if notInterruptible ~= nil then
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        colors.colorUninterruptable,
                        colors.colorInterruptNotReady
                    )
                else
                    self:SetStatusBarColor(unpack(colors.interruptNotReady or {0.7, 0.7, 0.7, 1}))
                end
            elseif self.casting then
                if notInterruptible ~= nil then
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        colors.colorUninterruptable,
                        colors.colorStandard
                    )
                else
                    self:SetStatusBarColor(unpack(colors.standard or {1.0, 0.7, 0.0, 1}))
                end
            elseif self.channeling then
                if notInterruptible ~= nil then
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        colors.colorUninterruptable,
                        colors.colorChannel
                    )
                else
                    self:SetStatusBarColor(unpack(colors.channel or {0.0, 1.0, 0.0, 1}))
                end
            else
                self:SetStatusBarColor(unpack(colors.standard or {1.0, 0.7, 0.0, 1}))
            end
        else
            if kickNotReady then
                if notInterruptible ~= nil then
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        colors.colorDefaultUninterruptable,
                        colors.colorInterruptNotReady
                    )
                else
                    self:SetStatusBarColor(unpack(colors.interruptNotReady or {0.7, 0.7, 0.7, 1}))
                end
            elseif self.channeling then
                if notInterruptible ~= nil then
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        colors.colorDefaultUninterruptable,
                        colors.colorDefaultChannel
                    )
                else
                    self:SetStatusBarColor(0, 1, 0)
                end
            else
                if notInterruptible ~= nil then
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        colors.colorDefaultUninterruptable,
                        colors.colorDefaultStandard
                    )
                else
                    self:SetStatusBarColor(1, 0.7, 0)
                end
            end
        end
    end
end

local function CastbarColorOnEvent(self, event, unitTarget, castGUID, spellID, interruptedByOrCastBarID)
    CastbarColorOnEventBody(self, event, unitTarget, castGUID, spellID, interruptedByOrCastBarID)
    BBF.UpdateKickSoon(self, self.kickSoon, self.kickSoonNotInterruptible)
    if not self.unitType then
        BBF.UpdateNonInterruptibleTexture(self)
    end
end

local function ShowNonInterruptibleTexture(overlay, mask, fill, notInterruptible)
    local c = castbarColors.uninterruptable or defaultCastbarColors.uninterruptable
    mask:SetAllPoints(fill)
    overlay:SetTexture(nonInterruptibleTexture)
    overlay:SetDesaturated(true)
    overlay:SetVertexColor(c[1], c[2], c[3])
    overlay:SetAlphaFromBoolean(notInterruptible, 1, 0)
end

function BBF.UpdateNonInterruptibleTexture(castBar, testNotInterruptible)
    local overlay = castBar.NonInterruptibleTexture
    if not overlay then
        if not nonInterruptibleTexture then return end
        overlay = castBar:CreateTexture(nil, "ARTWORK", nil, 7)
        overlay:SetAllPoints(castBar)
        overlay:SetAlpha(0)
        castBar.NonInterruptibleMask = castBar:CreateMaskTexture()
        castBar.NonInterruptibleMask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        overlay:AddMaskTexture(castBar.NonInterruptibleMask)
        castBar.NonInterruptibleTexture = overlay
    end
    if castBar.MaskTexture and not overlay.hasCastMask then
        overlay:AddMaskTexture(castBar.MaskTexture)
        overlay.hasCastMask = true
    end
    local unit = castBar.unit
    local notInterruptible = testNotInterruptible
    if notInterruptible == nil and unit then
        if castBar.casting then
            notInterruptible = select(8, UnitCastingInfo(unit))
        elseif castBar.channeling then
            notInterruptible = select(7, UnitChannelInfo(unit))
        end
    end
    if nonInterruptibleTexture and notInterruptible ~= nil then
        ShowNonInterruptibleTexture(overlay, castBar.NonInterruptibleMask, castBar:GetStatusBarTexture(), notInterruptible)
    else
        overlay:SetAlpha(0)
    end
end

local function CastbarFinishAnimColor(self)
    local castBarTexture = self:GetStatusBarTexture()
    local borderShield = self.BorderShield
    if not castBarTexture then return end

    local colors = castbarColors
    local unitToken = self.unit
    local color, uninterruptableColor

    if castBarRecolorInterrupt and BBF.interruptReady == false and UnitCanAttack("player", unitToken) then
        color = colors.colorInterruptNotReady
        uninterruptableColor = colors.enabled and colors.colorUninterruptable or colors.colorDefaultUninterruptable
    elseif self.isTradeskillCast and (colors.enabled or self.textureChangedNeedsColor) then
        color = colors.colorCrafting
        uninterruptableColor = colors.colorCrafting
    elseif colors.enabled then
        local isChannel = self.channeling or (not self.casting and self.lastCastType == "channel")
        color = isChannel and colors.colorChannel or colors.colorStandard
        uninterruptableColor = colors.colorUninterruptable
    elseif self.textureChangedNeedsColor then
        local isChannel = self.channeling or (not self.casting and self.lastCastType == "channel")
        color = isChannel and colors.colorDefaultChannel or colors.colorDefaultStandard
        uninterruptableColor = colors.colorDefaultUninterruptable
    else
        return
    end

    if not color or not uninterruptableColor then return end

    castBarTexture:SetVertexColorFromBoolean(borderShield:IsShown(), uninterruptableColor, color)
end

local function CreateBorder(frame, r, g, b, a)
    local border
    if frame.CreateTexture then
        border = frame:CreateTexture(nil, "OVERLAY", nil, -1)
    else
        border = frame:GetParent():CreateTexture(nil, "OVERLAY", nil, -1)
    end
    border:SetColorTexture(r, g, b, a)
    border:SetIgnoreParentScale(true)
    return border
end

local function SetTextBorderHidden(castBar, hide)
    if hide then
        if not castBar.TextBorderHidden then
            castBar.TextBorderHidden = castBar.TextBorder:GetParent()
        end
        castBar.TextBorder:SetParent(BBF.hiddenFrame)
    elseif castBar.TextBorderHidden then
        castBar.TextBorder:SetParent(castBar.TextBorderHidden)
        castBar.TextBorderHidden = nil
    end
end

function BBF.SetupBorderOnFrame(frame)
    if frame.newBorder then return end

    --frame:EnableMouse(true)

    if frame.TextBorder and BetterBlizzFramesDB.hideCastbarTextBorder then
        SetTextBorderHidden(frame, true)
    end

    if frame.Flash then
        frame.Flash:SetParent(BBF.hiddenFrame)
    end

    if frame.ChargeFlash then
        frame.ChargeFlash:SetParent(BBF.hiddenFrame)
    end

    if frame.StandardGlow then
        frame.StandardGlow:SetParent(BBF.hiddenFrame)
    end

    if frame.CraftGlow then
        frame.CraftGlow:SetParent(BBF.hiddenFrame)
    end

    if frame.Shine then
        frame.Shine:SetParent(BBF.hiddenFrame)
    end

    if frame.MaskTexture then
        frame.MaskTexture:Hide()
        frame.MaskTexture:SetParent(BBF.hiddenFrame)
        frame.MaskTexture:SetTexture(nil)
    end

    if frame.BorderMask then
        frame.BorderMask:Hide()
        frame.BorderMask:SetParent(BBF.hiddenFrame)
        frame.BorderMask:SetTexture(nil)
    end

    if frame.Text then
        if BetterBlizzFramesDB.castbarPixelBorderTextInside then
            frame.Text:ClearAllPoints()
            frame.Text:SetPoint("CENTER", frame, "CENTER", 0, 0)
        end
        if not frame.ogText then
            local font, size, flags = frame.Text:GetFont()
            frame.ogText = {font, size, flags}
            frame.Text:SetFont(font, size, "OUTLINE")
        end
    end

    if frame.Border then
        frame.Border:SetParent(BBF.hiddenFrame)
    end

    if frame.Background then
        frame.Background:SetColorTexture(0, 0, 0, 0.7)
    end

    -- Create borders
    local borderTop = CreateBorder(frame, 0, 0, 0, 1)
    local borderBottom = CreateBorder(frame, 0, 0, 0, 1)
    local borderLeft = CreateBorder(frame, 0, 0, 0, 1)
    local borderRight = CreateBorder(frame, 0, 0, 0, 1)

    frame["borders"] = {borderTop, borderBottom, borderLeft, borderRight}

    local borderThickness = 1
    local minPixels = 1


    local function SizeBorders(borderThickness)
        PixelUtil.SetHeight(borderTop, borderThickness, minPixels)
        PixelUtil.SetHeight(borderBottom, borderThickness, minPixels)
        PixelUtil.SetWidth(borderLeft, borderThickness, minPixels)
        PixelUtil.SetWidth(borderRight, borderThickness, minPixels)

        borderTop:ClearAllPoints()
        PixelUtil.SetPoint(borderTop, "BOTTOMLEFT", frame, "TOPLEFT", 0, 0)
        PixelUtil.SetPoint(borderTop, "BOTTOMRIGHT", frame, "TOPRIGHT", 0, 0)

        borderBottom:ClearAllPoints()
        PixelUtil.SetPoint(borderBottom, "TOPLEFT", frame, "BOTTOMLEFT", 0, 0)
        PixelUtil.SetPoint(borderBottom, "TOPRIGHT", frame, "BOTTOMRIGHT", 0, 0)

        borderLeft:ClearAllPoints()
        PixelUtil.SetPoint(borderLeft, "TOPLEFT", frame, "TOPLEFT", -borderThickness, borderThickness)
        PixelUtil.SetPoint(borderLeft, "BOTTOMLEFT", frame, "BOTTOMLEFT", -borderThickness, -borderThickness)

        borderRight:ClearAllPoints()
        PixelUtil.SetPoint(borderRight, "TOPRIGHT", frame, "TOPRIGHT", borderThickness, borderThickness)
        PixelUtil.SetPoint(borderRight, "BOTTOMRIGHT", frame, "BOTTOMRIGHT", borderThickness, -borderThickness)
    end

    SizeBorders(borderThickness)

    function frame:SetBorderColor(r, g, b, a)
        for _, border in ipairs(self.borders) do
            border:SetColorTexture(r, g, b, a)
        end
    end

    function frame:SetBorderSize(size)
        SizeBorders(size)
    end

    frame.newBorder = true
end

local function SetupCastIconBorder(icon)
    if icon.borders then return end

    local iconBorderTop = CreateBorder(icon, 0, 0, 0, 1)
    local iconBorderBottom = CreateBorder(icon, 0, 0, 0, 1)
    local iconBorderLeft = CreateBorder(icon, 0, 0, 0, 1)
    local iconBorderRight = CreateBorder(icon, 0, 0, 0, 1)

    icon["borders"] = {iconBorderTop, iconBorderBottom, iconBorderLeft, iconBorderRight}

    local borderThickness = 1
    local minPixels = 1

    PixelUtil.SetHeight(iconBorderTop, borderThickness, minPixels)
    PixelUtil.SetHeight(iconBorderBottom, borderThickness, minPixels)
    PixelUtil.SetWidth(iconBorderLeft, borderThickness, minPixels)
    PixelUtil.SetWidth(iconBorderRight, borderThickness, minPixels)

    PixelUtil.SetPoint(iconBorderTop, "BOTTOMLEFT", icon, "TOPLEFT", 0, 0)
    PixelUtil.SetPoint(iconBorderTop, "BOTTOMRIGHT", icon, "TOPRIGHT", 0, 0)
    PixelUtil.SetPoint(iconBorderBottom, "TOPLEFT", icon, "BOTTOMLEFT", 0, 0)
    PixelUtil.SetPoint(iconBorderBottom, "TOPRIGHT", icon, "BOTTOMRIGHT", 0, 0)
    PixelUtil.SetPoint(iconBorderLeft, "TOPLEFT", icon, "TOPLEFT", -borderThickness, borderThickness)
    PixelUtil.SetPoint(iconBorderLeft, "BOTTOMLEFT", icon, "BOTTOMLEFT", -borderThickness, -borderThickness)
    PixelUtil.SetPoint(iconBorderRight, "TOPRIGHT", icon, "TOPRIGHT", borderThickness, borderThickness)
    PixelUtil.SetPoint(iconBorderRight, "BOTTOMRIGHT", icon, "BOTTOMRIGHT", borderThickness, -borderThickness)

    function icon:SetBorderColor(r, g, b, a)
        for _, border in ipairs(self.borders) do
            border:SetColorTexture(r, g, b, a)
        end
    end

    local function UpdateIconBorder(self)
        self:SetBorderColor(0, 0, 0, (self.bbfPixelBorder and self:IsShown()) and 1 or 0)
    end

    hooksecurefunc(icon, "Show", UpdateIconBorder)
    hooksecurefunc(icon, "Hide", UpdateIconBorder)
    hooksecurefunc(icon, "SetShown", UpdateIconBorder)
    hooksecurefunc(icon, "SetAlpha", function(self, alpha)
        for _, border in ipairs(self.borders) do
            border:SetAlpha(alpha)
        end
    end)
    icon.UpdatePixelBorder = UpdateIconBorder
end

function BBF.CastbarIconPixelBorders()
    local enabled = BetterBlizzFramesDB.castbarPixelBorderIcons and true or false
    if not enabled and not BBF.castbarIconPixelBordersActive then return end

    local castBars = {}
    for _, castBar in ipairs({"PlayerCastingBarFrame", "PetCastingBarFrame", "TargetFrameSpellBar", "FocusFrameSpellBar"}) do
        castBars[#castBars + 1] = _G[castBar]
    end
    for _, spellbar in pairs(spellBars) do
        castBars[#castBars + 1] = spellbar
    end

    for _, castBar in ipairs(castBars) do
        local icon = castBar.Icon
        if icon then
            if enabled then
                SetupCastIconBorder(icon)
            end
            if icon.borders then
                icon.bbfPixelBorder = enabled
                icon:UpdatePixelBorder()
                if enabled then
                    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                else
                    icon:SetTexCoord(0, 1, 0, 1)
                end
            end
        end
    end

    BBF.castbarIconPixelBordersActive = enabled
end

local function UpdateCastTimer(self)
    if not self.unit then return end

    local duration = UnitCastingDuration(self.unit)
    if not duration then
        duration = UnitChannelDuration(self.unit)
    end

    if duration then
        self.Timer:SetFormattedText("%.1f", duration:GetRemainingDuration())
    else
        self.Timer:SetText("")
    end
end

local function UpdateSparkPosition(castBar)
    -- if not BBFMIDNIGHT then return end
    -- local val = castBar:GetValue()
    -- local minVal, maxVal = castBar:GetMinMaxValues()
    -- --local progressPercent = castBar.value / castBar.maxValue
    -- if maxVal == 0 then return end
    -- local progressPercent = val / maxVal
    -- local newX = castBar:GetWidth() * progressPercent
    -- castBar.Spark:ClearAllPoints()
    -- castBar.Spark:SetPoint("CENTER", castBar, "LEFT", newX, 0)
end

local function GetCastbarSize(castBar)
    if castBar == PlayerCastingBarFrame or castBar == PetCastingBarFrame then
        local width = BetterBlizzFramesDB.playerCastBarWidth
        if castBar.attachedToPlayerFrame then
            width = width - 58
        end
        return width, BetterBlizzFramesDB.playerCastBarHeight
    elseif castBar == TargetFrameSpellBar then
        return BetterBlizzFramesDB.targetCastBarWidth, BetterBlizzFramesDB.targetCastBarHeight
    elseif castBar == FocusFrameSpellBar then
        return BetterBlizzFramesDB.focusCastBarWidth, BetterBlizzFramesDB.focusCastBarHeight
    elseif castBar.unitType == "pet" then
        return BetterBlizzFramesDB.petCastBarWidth, BetterBlizzFramesDB.petCastBarHeight
    end
    return BetterBlizzFramesDB.partyCastBarWidth, BetterBlizzFramesDB.partyCastBarHeight
end

local function AdjustBorderSize(castBar)
    -- Only calculate scaling factors once based on initial castBar dimensions
    --if not castBar.borderAdjusted then
        local baseWidth, baseHeight = 150, 10       -- Original castBar dimensions
        local baseBorderWidth, baseBorderHeight = 200, 54.5 -- Original border dimensions

        local barWidth, barHeight = GetCastbarSize(castBar)
        local widthScale = (barWidth or 150) / baseWidth
        local heightScale = (barHeight or 10) / baseHeight

        -- Apply scaled size to the border
        BBF.SetClassicTexture(castBar.Border, 130873, nil, true)
        castBar.Border:SetSize(baseBorderWidth * widthScale, baseBorderHeight * heightScale)
        castBar.Border:ClearAllPoints()
        castBar.Border:SetPoint("CENTER", castBar, "CENTER", 0, 0)

        -- Mark as adjusted to prevent re-running this calculation
        --castBar.borderAdjusted = true
    --end
end

local function AdjustBorderShieldSize(castBar)
    -- Only calculate scaling factors once based on initial castBar dimensions
    --if not castBar.borderShieldAdjusted then
        local baseWidth, baseHeight = 150, 10       -- Original castBar dimensions
        local baseBorderWidth, baseBorderHeight = 196, 54.5 -- Original BorderShield dimensions
        local baseXOffset, baseYOffset = -28, 23    -- Original anchor offsets
        local baseIconSize = 18
        local baseIconYOffset = 1


        local barWidth, barHeight = GetCastbarSize(castBar)
        local widthScale = barWidth / baseWidth
        local heightScale = barHeight / baseHeight

        -- Apply scaled size to the border
        BBF.SetClassicTexture(castBar.BorderShield, 311862, nil, true)
        castBar.BorderShield:SetSize(baseBorderWidth * widthScale, baseBorderHeight * heightScale)
        castBar.BorderShield:SetDrawLayer("OVERLAY")
        castBar.BorderShield:SetScale(1)
        castBar.BorderShield:ClearAllPoints()

        castBar.uninterruptibleIconSize = baseIconSize * ((widthScale + heightScale) / 2)
        castBar.adjustedIconYOffset = baseIconYOffset * heightScale

        -- Adjust the anchor position based on scale
        castBar.BorderShield:SetPoint(
            "TOPLEFT", castBar, "TOPLEFT",
            baseXOffset * widthScale,
            baseYOffset * heightScale
        )

        -- Mark as adjusted to prevent re-running this calculation
        --castBar.borderShieldAdjusted = true
    --end
end

local function AdjustFlash(castBar)
    local baseWidth, baseHeight = 208, 11
    local baseOffsetX = 33
    local baseOffsetYTop = 23
    local baseOffsetYBottom = -23

    local barWidth, barHeight = GetCastbarSize(castBar)
    local widthScale = barWidth / baseWidth
    local heightScale = barHeight / baseHeight

    -- Adjust the offsets based on the scaling factors
    local offsetX = baseOffsetX * widthScale
    local offsetYTop = baseOffsetYTop * heightScale
    local offsetYBottom = baseOffsetYBottom * heightScale

    castBar.Flash:SetTexture(BetterBlizzFramesDB.classicCastbarsPlayerBorder and 130876 or 130875)
    castBar.Flash:ClearAllPoints()
    castBar.Flash:SetPoint("TOPLEFT", castBar, "TOPLEFT", -offsetX, offsetYTop)
    castBar.Flash:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", offsetX, offsetYBottom)

    castBar.Flash:SetVertexColor(1, 0.702, 0, 1)
end


function BBF.CastbarShakeAnimationCancel()
    if BBF.castbarShakeAnimationCancel then return end
    if not (BetterBlizzFramesDB.stopCastbarShake or BetterBlizzFramesDB.classicCastbarsPlayer) then return end
    hooksecurefunc(PlayerCastingBarFrame.InterruptShakeAnim, "Play", function(self)
        if BetterBlizzFramesDB.stopCastbarShake or BetterBlizzFramesDB.classicCastbarsPlayer then
            self:Stop()
        end
    end)
    BBF.castbarShakeAnimationCancel = true
end


function BBF.HideCastFinishSparkles()
    if BBF.castFinishSparklesHooked then return end
    if not (BetterBlizzFramesDB.hideCastFinishSparkles or BetterBlizzFramesDB.classicCastbarsPlayer) then return end
    for _, castBar in ipairs({ PlayerCastingBarFrame, OverlayPlayerCastingBarFrame, PetCastingBarFrame }) do
        hooksecurefunc(castBar, "PlayFinishAnim", function(self)
            if BetterBlizzFramesDB.hideCastFinishSparkles or BetterBlizzFramesDB.classicCastbarsPlayer then
                if BetterBlizzFramesDB.hideCastFinishSparkles then
                    self.FlashAnim:Stop()
                end
                self.StandardFinish:Stop()
                self.ChannelFinish:Stop()
                self.CraftingFinish:Stop()
                if self.StageTiers then
                    for _, stageTier in pairs(self.StageTiers) do
                        if stageTier.FinishAnim then
                            stageTier.FinishAnim:Stop()
                        end
                    end
                end
            end
        end)
    end
    BBF.castFinishSparklesHooked = true
end

function BBF.EnableHideCastFinishSparkles()
    BetterBlizzFramesDB.hideCastFinishSparkles = true
    BBF.HideCastFinishSparkles()
    if BBF.hideCastFinishSparklesBox then
        BBF.hideCastFinishSparklesBox:SetChecked(true)
    end
end


function BBF.ClassicCastbar(castBar, unitType)
    local isParty = unitType == "party"
    local isPet = unitType == "pet"
    local isPlayer = unitType == "player"
    local isTargets = unitType == "target" or unitType == "focus"

    local textOffset
    if isPlayer then
        textOffset = BetterBlizzFramesDB.classicCastbarsPlayerBorder and 0 or 0.5
    else
        textOffset = 0.5
    end

    castBar.Text:ClearAllPoints()
    castBar.Text:SetPoint("CENTER", castBar, "CENTER", 0, textOffset)


    castBar.Spark:SetBlendMode("ADD")
    castBar.Spark:SetDrawLayer("OVERLAY", 2)
    castBar.Icon:SetDrawLayer("OVERLAY", 2)

    if castBar.StandardGlow then
        castBar.StandardGlow:SetAtlas(nil)
        castBar.EnergyGlow:SetAtlas(nil)
        castBar.EnergyMask:SetAtlas(nil)
        castBar.ChargeFlash:SetAtlas(nil)
        castBar.ChannelShadow:SetAtlas(nil)
        castBar.BaseGlow:SetAtlas(nil)
        castBar.WispGlow:SetAtlas(nil)
        castBar.WispMask:SetAtlas(nil)
        castBar.Shine:SetAtlas(nil)
        castBar.CraftGlow:SetAtlas(nil)

        for i = 1,3 do
            castBar["Flakes0"..i]:SetAtlas(nil)
        end

        for i = 1,2 do
            castBar["Sparkles0"..i]:SetAtlas(nil)
        end
    end

    -- castBar.BorderShield:SetTexture(311862)
    -- castBar.BorderShield:SetSize(196, 56)

    if isPet then
        castBar.iconXPos = 0
        castBar.iconYPos = 0
    elseif not isParty then
        local unit = unitType
        castBar.iconXPos = BetterBlizzFramesDB[unit.."CastbarIconXPos"]
        castBar.iconYPos = BetterBlizzFramesDB["hide"..unit:gsub("^%l", string.upper).."CastbarIcon"] and -6969 or BetterBlizzFramesDB[unit.."CastbarIconYPos"]
    else
        castBar.iconXPos = BetterBlizzFramesDB["partyCastbarIconXPos"]
        castBar.iconYPos = BetterBlizzFramesDB["partyCastbarIconYPos"]
    end

    castBar.Icon:ClearAllPoints()
    --self.Icon:SetPoint("RIGHT", castBar, "LEFT", -5, -0.5)
    castBar.Icon:SetPoint("RIGHT", castBar, "LEFT", -5 + castBar.iconXPos, -0.5 + castBar.iconYPos)
    castBar.Icon:SetSize(18,18)

    AdjustBorderSize(castBar)
    AdjustBorderShieldSize(castBar)

    if not castBar.isClassicStyle then
        castBar.bbfApplyClassicStyle = function(self, notInterruptible)
            self:SetStatusBarTexture(classicCastbarTexture)
            castBar.TextBorder:SetAlpha(0)
            if castBar == PlayerCastingBarFrame or castBar == PetCastingBarFrame then
                castBar.Text:ClearAllPoints()
                castBar.Text:SetPoint("CENTER", castBar, "CENTER", 0, textOffset)
                AdjustFlash(castBar)
            else
                castBar.Flash:SetAlpha(0)
            end

            self.Background:SetTexture(classicCastbarTexture)
            self.Background:SetVertexColor(0, 0, 0, 0.6)

            self.Border:SetAlpha(1)

            --AdjustBorderSize(self)

            self.Icon:ClearAllPoints()
            --self.Icon:SetPoint("RIGHT", castBar, "LEFT", -5, -0.5)
            self.Icon:SetPoint("RIGHT", self, "LEFT", -5 + castBar.iconXPos, -0.5 + castBar.iconYPos)
            self.Icon:SetSize(18,18)

            -- if self.BorderShield:IsShown() then
            --     AdjustBorderShieldSize(self)
            --     --self.Icon:SetPoint("RIGHT", castBar, "LEFT", -3.5, castBar.adjustedIconYOffset)
            --     self.Icon:SetPoint("RIGHT", self, "LEFT", -3.5 + castBar.iconXPos, castBar.adjustedIconYOffset + castBar.iconYPos)
            --     self.Icon:SetSize(castBar.uninterruptibleIconSize, castBar.uninterruptibleIconSize)
            --     self.Border:SetAlpha(0)

            --     if self.ChargeTier1 and castBar ~= PlayerCastingBarFrame then
            --         HideChargeTiers(self)
            --     end
            -- elseif self.barType == "empowered" then
            --     if castBar ~= PlayerCastingBarFrame then
            --         HideChargeTiers(self)
            --     end
            -- end

            AdjustBorderShieldSize(self)
            

            -- if self.barType == "uninterruptable" then
            --     if isTargets then
            --         castBar.Text:ClearAllPoints()
            --         castBar.Text:SetPoint("CENTER", castBar, "CENTER", 0, 1)
            --     end
            --     -- self.BorderShield:Show()
            --     -- self.Border:SetAlpha(0)
            --     -- AdjustBorderShieldSize(self)
            -- end

            if not isPlayer then
                if notInterruptible ~= nil then
                    self.Border:SetAlphaFromBoolean(notInterruptible, 0, 1)
                else
                    self.Border:SetAlpha(1)
                end
            end
        end
        castBar:HookScript("OnEvent", function(self, event)
            -- Check if cast is interruptible
            local notInterruptible
            local unitToken = self.unit
            if unitToken then
                if self.casting then
                    _, _, _, _, _, _, _, notInterruptible = UnitCastingInfo(unitToken)
                elseif self.channeling then
                    _, _, _, _, _, _, notInterruptible = UnitChannelInfo(unitToken)
                end
            end

            self.bbfApplyClassicStyle(self, notInterruptible)
        end)

        hooksecurefunc(castBar.BorderShield, "SetAlpha", function()
            AdjustBorderShieldSize(castBar)
        end)

        if castBar == PlayerCastingBarFrame or castBar == PetCastingBarFrame then
            hooksecurefunc(castBar, "PlayFinishAnim", function(self)
                self:SetStatusBarTexture(classicCastbarTexture)
                AdjustFlash(castBar)
            end)
        end

        if BetterBlizzFramesDB.classicCastbarsModernSpark then
            castBar:HookScript("OnUpdate", function(self)
                self.Spark:SetAtlas("UI-CastingBar-Pip")
                self.Spark:SetSize(6, 16)
                UpdateSparkPosition(castBar)
            end)
        else
            castBar:HookScript("OnUpdate", function(self)
                self.Spark:SetTexture(130877)
                self.Spark:SetSize(36,36)
                UpdateSparkPosition(castBar)
            end)
        end

        BBF.CastbarColorHooks()


        castBar.textureChangedNeedsColor = true
        castBar.isClassicStyle = true
    end
end

function UpdateCustomSpellBarTexture(spellbar)
    if not spellbar then return end
    ApplyCastbarBackground(spellbar)
    if spellbar.isClassicStyle then return end

    spellbar.textureChangedNeedsColor = customCastbarTexture or nil

    if customCastbarTexture then
        spellbar:SetStatusBarTexture(classicCastbarTexture)
        if not spellbar.MaskTexture and not BetterBlizzFramesDB.castbarPixelBorder then
            spellbar.MaskTexture = spellbar:CreateMaskTexture()
            spellbar.MaskTexture:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\RetailCastMask.png",
                "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            spellbar.MaskTexture:SetPoint("TOPLEFT", spellbar, "TOPLEFT", -1, 0)
            spellbar.MaskTexture:SetPoint("BOTTOMRIGHT", spellbar, "BOTTOMRIGHT", 1, 0)
            spellbar:GetStatusBarTexture():AddMaskTexture(spellbar.MaskTexture)
        end
        if spellbar.MaskTexture then
            spellbar.MaskTexture:Show()
        end
        spellbar.UninterruptibleTexture:SetAlpha(0)
        local color = castbarColors.standard or { 1.0, 0.7, 0.0 }
        spellbar:SetStatusBarColor(color[1], color[2], color[3], 1)
    else
        if spellbar.MaskTexture then
            spellbar.MaskTexture:Hide()
        end
        spellbar:SetStatusBarTexture("UI-CastingBar-Filling-Standard")
        spellbar:SetStatusBarColor(1, 1, 1)
    end
end

local function SpellBarCastDurationUpdate(spellbar, channeling)
    local unit, empowering = spellbar.unit, spellbar.empowering
    local duration
    if empowering and UnitEmpoweredChannelDuration then
        duration = UnitEmpoweredChannelDuration(unit)
    elseif channeling then
        duration = UnitChannelDuration(unit)
    else
        duration = UnitCastingDuration(unit)
    end
    if duration then
        local direction = (channeling and not empowering) and 1 or 0
        spellbar:SetTimerDuration(duration, 0, direction)
    end
end

local function SpellBarStillCasting(spellbar)
    local unit = spellbar.unit
    if not unit then return false end
    if spellbar.channeling then return UnitChannelInfo(unit) ~= nil end
    return UnitCastingInfo(unit) ~= nil
end

local ClearSpellBar

local function WatchSpellBarEnd(spellbar)
    if spellbar.endTicker then return end
    spellbar.endTicker = C_Timer.NewTicker(0.25, function()
        if not spellbar.casting or not SpellBarStillCasting(spellbar) then
            ClearSpellBar(spellbar)
        end
    end)
end

local function SpellBarStart(spellbar, unit, channeling)
    local showIcon, classicStyle
    if spellbar.unitType == "party" then
        showIcon = BetterBlizzFramesDB.showPartyCastBarIcon
        classicStyle = BetterBlizzFramesDB.classicCastbarsParty
    else -- pet
        showIcon = BetterBlizzFramesDB.showPetCastBarIcon
        classicStyle = BetterBlizzFramesDB.classicCastbars
    end

    local name, _, texture, castID, notInterruptible, isEmpowered
    if channeling then
        name, _, texture, _, _, _, notInterruptible, _, isEmpowered = UnitChannelInfo(unit)
        if not name then return false end
    else
        name, _, texture, _, _, _, castID, notInterruptible = UnitCastingInfo(unit)
        if not name then return false end
    end

    spellbar.empowering = channeling and not issecretvalue(isEmpowered) and isEmpowered == true or nil
    SpellBarCastDurationUpdate(spellbar, channeling)
    WatchSpellBarEnd(spellbar)

    spellbar.casting = true
    spellbar.channeling = channeling or false
    spellbar.castID = castID
    spellbar.notInterruptible = notInterruptible
    spellbar.Text:SetText(name)
    if showIcon then
        spellbar.Icon:SetTexture(texture)
    end

    local barTex = spellbar:GetStatusBarTexture()
    if barTex then
        spellbar.Spark:ClearAllPoints()
        spellbar.Spark:SetPoint("CENTER", barTex, "RIGHT", 0, 0)
    end
    spellbar.Spark:Show()
    spellbar.BorderShield:SetAlphaFromBoolean(notInterruptible)
    if not classicStyle then
        if not customCastbarTexture then
            spellbar.UninterruptibleTexture:SetAtlas("UI-CastingBar-Uninterruptable")
            spellbar.UninterruptibleTexture:SetDesaturated(false)
            spellbar.UninterruptibleTexture:SetVertexColor(1, 1, 1)
            spellbar.UninterruptibleTexture:SetAlphaFromBoolean(notInterruptible)
        end
    end
    if (classicStyle or customCastbarTexture) and not (nonInterruptibleTexture and notInterruptible ~= nil) then
        spellbar.UninterruptibleTexture:SetAlpha(0)
    end
    local textureToUse = ((classicStyle or customCastbarTexture) and classicCastbarTexture) or (channeling and "UI-CastingBar-Filling-Channel" or "UI-CastingBar-Filling-Standard")
    spellbar:SetStatusBarTexture(textureToUse)
    spellbar.UninterruptibleMask:SetAllPoints(spellbar:GetStatusBarTexture())
    if nonInterruptibleTexture and notInterruptible ~= nil then
        if spellbar.MaskTexture and not spellbar.UninterruptibleTexture.hasCastMask then
            spellbar.UninterruptibleTexture:AddMaskTexture(spellbar.MaskTexture)
            spellbar.UninterruptibleTexture.hasCastMask = true
        end
        ShowNonInterruptibleTexture(spellbar.UninterruptibleTexture, spellbar.UninterruptibleMask, spellbar:GetStatusBarTexture(), notInterruptible)
    end
    spellbar:Show()
end

function ClearSpellBar(spellbar)
    if spellbar.endTicker then
        spellbar.endTicker:Cancel()
        spellbar.endTicker = nil
    end
    spellbar.casting = nil
    spellbar.channeling = nil
    spellbar.empowering = nil
    spellbar.castID = nil
    spellbar.notInterruptible = nil
    spellbar:Hide()
end

local function SameCast(a, b)
    if a == nil or b == nil or issecretvalue(a) or issecretvalue(b) then return false end
    return a == b
end

local function CustomSpellBarOnEvent(self, event, unit, castGUID, _, interruptedByOrCastBarID)
    local testMode
    if self.unitType == "party" then
        testMode = BBF.castbarTestMode
    else -- pet
        testMode = BBF.castbarTestMode
    end

    if testMode then return end
    if not self.unit or unit ~= self.unit then return end
    self.event = event

    if CastStartEvents[event] then
        SpellBarStart(self, unit, event ~= "UNIT_SPELLCAST_START")
    elseif CastUpdateEvents[event] then
        SpellBarCastDurationUpdate(self, self.channeling)
    elseif event == "UNIT_SPELLCAST_FAILED" then
        if not self.casting or self.channeling or not SameCast(self.castID, castGUID) then return end
        ClearSpellBar(self)
    else
        ClearSpellBar(self)
    end

    CastbarColorOnEvent(self, event, unit, castGUID, nil, interruptedByOrCastBarID)
end

local function ApplyCastbarFont(spellbar)
    local db = BetterBlizzFramesDB
    local _, size, flags = spellbar.Text:GetFont()
    if db.changeUnitFrameFont then
        spellbar.Text:SetFont(BBF.LSM:Fetch(BBF.LSM.MediaType.FONT, db.unitFrameFont), size, db.unitFrameFontOutline or "OUTLINE")
    elseif db.changeAllFontsIngame then
        spellbar.Text:SetFont(BBF.LSM:Fetch(BBF.LSM.MediaType.FONT, db.allIngameFont), size, flags)
    end
end

local unitCastbarLookHooked

function BBF.UpdateUnitCastbarFonts()
    local db = BetterBlizzFramesDB
    if not (db.changeUnitFrameFont or db.changeAllFontsIngame) then return end
    if not unitCastbarLookHooked then
        unitCastbarLookHooked = true
        hooksecurefunc(PlayerCastingBarFrame, "SetLook", ApplyCastbarFont)
        hooksecurefunc(PetCastingBarFrame, "SetLook", ApplyCastbarFont)
        hooksecurefunc(TargetFrameSpellBar, "SetLook", ApplyCastbarFont)
        hooksecurefunc(FocusFrameSpellBar, "SetLook", ApplyCastbarFont)
    end
    ApplyCastbarFont(PlayerCastingBarFrame)
    ApplyCastbarFont(PetCastingBarFrame)
    ApplyCastbarFont(TargetFrameSpellBar)
    ApplyCastbarFont(FocusFrameSpellBar)
end

function BBF.UpdatePartyCastbarFonts()
    for i = 1, 5 do
        local spellbar = spellBars[i]
        if spellbar then
            ApplyCastbarFont(spellbar)
        end
    end
end

function BBF.UpdateCastbars()
    local numGroupMembers = GetNumGroupMembers()
    local firstPartyFrame, defaultPartyFrame = BBF.FindPartyFrame(1)

    if BetterBlizzFramesDB.showPartyCastbar or BBF.castbarTestMode then
        for i = 1, 5 do
            local spellbar = spellBars[i]
            if spellbar then
                spellbar.unit = BBF.castbarTestMode and "player" or nil
            end
        end
        if firstPartyFrame and firstPartyFrame:IsShown() and numGroupMembers <= 5 then
            if defaultPartyFrame then
                numGroupMembers = numGroupMembers - 1
            end
            for i = 1, 5 do
                local spellbar = spellBars[i]
                if spellbar then
                    if not BBF.castbarTestMode then
                        spellbar.unit = nil
                    end
                    --spellbar:SetParent(UIParent)
                    spellbar:SetIgnoreParentAlpha(true)
                    spellbar:SetScale(BetterBlizzFramesDB.partyCastBarScale)
                    spellbar:SetWidth(BetterBlizzFramesDB.partyCastBarWidth)
                    spellbar:SetHeight(BetterBlizzFramesDB.partyCastBarHeight)
                    -- spellbar.Icon:SetDrawLayer("OVERLAY")
                    -- spellbar.Text:ClearAllPoints()
                    -- spellbar.Text:SetPoint("CENTER", spellbar, "CENTER", 0, 0)

                    -- spellbar.Text:SetAlpha(BetterBlizzFramesDB.partyCastbarShowText and 1 or 0)
                    -- spellbar.Border:SetAlpha(BetterBlizzFramesDB.partyCastbarShowBorder and 1 or 0)
                    -- spellbar.BorderShield:SetAlpha(BetterBlizzFramesDB.partyCastbarShowBorder and 1 or 0)
                    -- spellbar.Flash:SetParent(BetterBlizzFramesDB.partyCastbarShowBorder and spellbar or hiddenFrame)

                    if not BetterBlizzFramesDB.showPartyCastBarIcon then
                        spellbar.Icon:SetAlpha(0)
                        spellbar.BorderShield:SetAlpha(0)
                    else
                        spellbar.Icon:ClearAllPoints()
                        spellbar.Icon:SetPoint("RIGHT", spellbar, "LEFT", -4 + BetterBlizzFramesDB.partyCastbarIconXPos, -5 + BetterBlizzFramesDB.partyCastbarIconYPos)
                        spellbar.Icon:SetScale(BetterBlizzFramesDB.partyCastBarIconScale)
                        spellbar.Icon:SetAlpha(1)
                        spellbar.BorderShield:ClearAllPoints()
                        spellbar.BorderShield:SetPoint("CENTER", spellbar.Icon, "CENTER", 0, 0)
                    end

                    if BetterBlizzFramesDB.classicCastbarsParty then
                        BBF.ClassicCastbar(spellbar, "party")
                        if BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeCastbars then
                            local vertexColor = BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeColor or 1
                            local castbarBorder = BetterBlizzFramesDB.darkModeUi and (vertexColor + 0.1) or 1
                            spellbar.Border:SetVertexColor(castbarBorder,castbarBorder,castbarBorder)
                        end
                        spellbar.Text:SetWidth(spellbar:GetWidth())
                        spellbar.Text:SetScale(0.9)
                        spellbar.TextBorder:SetAlpha(0)

                        if BBF.castbarTestMode then
                            spellbar:SetStatusBarTexture(137012)
                            if recolorCastbars then
                                spellbar:SetStatusBarColor(castbarColors.standard[1], castbarColors.standard[2], castbarColors.standard[3], 1)
                            else
                                spellbar:SetStatusBarColor(1, 0.7, 0, 1)
                            end
                            spellbar.Background:SetTexture("Interface\\RaidFrame\\Raid-Bar-Hp-Fill")
                            spellbar.Background:SetVertexColor(0, 0, 0, 0.6)
                        end
                    else
                        UpdateCustomSpellBarTexture(spellbar)
                        spellbar.Text:ClearAllPoints()
                        if BetterBlizzFramesDB.unitframeCastBarNoTextBorder then
                            if not spellbar.TextBorderHidden then
                                spellbar.TextBorderHidden = spellbar.TextBorder:GetParent()
                            end
                            spellbar.TextBorder:SetParent(BBF.hiddenFrame)
                            spellbar.Text:SetPoint("CENTER", spellbar, "CENTER", 0, 0)
                            if not spellbar.ogText then
                                local font, size, flags = spellbar.Text:GetFont()
                                spellbar.ogText = {font, size, flags}
                                spellbar.Text:SetFont(font, size, "OUTLINE")
                            end
                        else
                            SetTextBorderHidden(spellbar, BetterBlizzFramesDB.hideCastbarTextBorder)
                            if spellbar.ogText then
                                spellbar.Text:SetFont(unpack(spellbar.ogText))
                                spellbar.ogText = nil
                            end
                            spellbar.Text:SetPoint("CENTER", spellbar, "BOTTOM", 0, -5.5)
                        end
                    end
                    ApplyCastbarFont(spellbar)

                    local partyFrame = BBF.FindPartyFrame(i)

                    if partyFrame and partyFrame:IsShown() and partyFrame:IsVisible() then
                        local xPos = BetterBlizzFramesDB.partyCastBarXPos + 13
                        local yPos = BetterBlizzFramesDB.partyCastBarYPos + 3
                        if defaultPartyFrame then
                            xPos = xPos + 15
                            yPos = yPos - 20
                        end

                        local unitId = BBF.GetPartyFrameUnit(partyFrame)

                        if (not unitId or unitId:match("pet")) then
                            spellbar.unit = nil
                        elseif UnitIsUnit(unitId, "player") and (not BetterBlizzFramesDB.partyCastbarSelf and not BBF.castbarTestMode) then
                            spellbar.unit = nil
                        else
                            spellbar.unit = unitId
                        end

                        spellbar:ClearAllPoints()
                        spellbar:SetPoint("CENTER", partyFrame, "CENTER", BetterBlizzFramesDB.partyCastBarXPos + 13, BetterBlizzFramesDB.partyCastBarYPos + 3)
                    else
                        spellbar.unit = nil
                    end
                else
                    BBF.CreateCastbars()
                end
            end
        else
            for i = 1, 5 do
                local spellbar = spellBars[i]
                if spellbar then
                    spellbar.unit = nil
                end
            end
        end
    else
        for i = 1, 5 do
            local spellbar = spellBars[i]
            if spellbar then
                spellbar.unit = nil
            end
        end
    end

    if not BBF.castbarTestMode then
        for i = 1, 5 do
            local spellbar = spellBars[i]
            if spellbar and not spellbar.unit then
                ClearSpellBar(spellbar)
            end
        end
    end
end

function BBF.UpdatePetCastbar()
    local petSpellBar = spellBars["pet"]
    if petSpellBar then
        local xPos = BetterBlizzFramesDB.petCastBarXPos
        local yPos = BetterBlizzFramesDB.petCastBarYPos
        local castbarScale = BetterBlizzFramesDB.petCastBarScale
        local iconScale = BetterBlizzFramesDB.petCastBarIconScale
        local width = BetterBlizzFramesDB.petCastBarWidth
        local height = BetterBlizzFramesDB.petCastBarHeight

        petSpellBar:SetParent(UIParent)
        petSpellBar:SetIgnoreParentAlpha(true)
        if not BetterBlizzFramesDB.showPetCastBarIcon then
            petSpellBar.Icon:SetAlpha(0)
            petSpellBar.BorderShield:SetAlpha(0)
        else
            petSpellBar.Icon:ClearAllPoints()
            petSpellBar.Icon:SetPoint("RIGHT", petSpellBar, "LEFT", -4 + 0, -5 + 0)
            petSpellBar.Icon:SetScale(iconScale)
            petSpellBar.Icon:SetAlpha(1)
            petSpellBar.BorderShield:ClearAllPoints()
            petSpellBar.BorderShield:SetPoint("RIGHT", petSpellBar, "LEFT", -1 + 0, -7 + 0)
            petSpellBar.BorderShield:SetScale(iconScale)
            petSpellBar.BorderShield:SetAlpha(1)
        end
        petSpellBar:SetScale(castbarScale)
        petSpellBar:SetWidth(width)
        petSpellBar:SetHeight(height)
        petSpellBar.Text:ClearAllPoints()
        if BetterBlizzFramesDB.unitframeCastBarNoTextBorder or (BetterBlizzFramesDB.castbarPixelBorder and BetterBlizzFramesDB.castbarPixelBorderTextInside) then
            if not petSpellBar.TextBorderHidden then
                petSpellBar.TextBorderHidden = petSpellBar.TextBorder:GetParent()
            end
            petSpellBar.TextBorder:SetParent(BBF.hiddenFrame)
            petSpellBar.Text:SetPoint("CENTER", petSpellBar, "CENTER", 0, 0)
            if not petSpellBar.ogText then
                local font, size, flags = petSpellBar.Text:GetFont()
                petSpellBar.ogText = {font, size, flags}
                petSpellBar.Text:SetFont(font, size, "OUTLINE")
            end
        else
            SetTextBorderHidden(petSpellBar, BetterBlizzFramesDB.hideCastbarTextBorder)
            if petSpellBar.ogText then
                petSpellBar.Text:SetFont(unpack(petSpellBar.ogText))
                petSpellBar.ogText = nil
            end
            petSpellBar.Text:SetPoint("CENTER", petSpellBar, "BOTTOM", 0, -5.5)
        end

        if BetterBlizzFramesDB.classicCastbars then
            BBF.ClassicCastbar(petSpellBar, "pet")
            if BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeCastbars then
                local castbarBorder = BetterBlizzFramesDB.darkModeColor + 0.1
                petSpellBar.Border:SetVertexColor(castbarBorder, castbarBorder, castbarBorder)
            end
            petSpellBar.Text:SetWidth(width)
            petSpellBar.TextBorder:SetAlpha(0)

            if BBF.castbarTestMode then
                petSpellBar:SetStatusBarTexture(classicCastbarTexture)
                if recolorCastbars then
                    petSpellBar:SetStatusBarColor(castbarColors.standard[1], castbarColors.standard[2], castbarColors.standard[3], 1)
                else
                    petSpellBar:SetStatusBarColor(1, 0.7, 0, 1)
                end
                petSpellBar.Background:SetTexture(classicCastbarTexture)
                petSpellBar.Background:SetVertexColor(0, 0, 0, 0.6)
            end
        end

        local petFrame = PetFrame
        if petFrame then
            local petDetachCastbar = BetterBlizzFramesDB.petDetachCastbar
            petSpellBar:ClearAllPoints()
            if petDetachCastbar then
                petSpellBar:SetPoint("CENTER", UIParent, "CENTER", xPos, yPos)
            else
                petSpellBar:SetPoint("CENTER", petFrame, "CENTER", xPos + 4, yPos - 27)
            end
            petSpellBar.unit = BBF.castbarTestMode and "player" or "pet"
        else
            petSpellBar.unit = nil
        end
    else
        BBF.CreateCastbars()
    end
end


function BBF.CreateCastbars()
    if not castBarsCreated and (BetterBlizzFramesDB.showPartyCastbar or BBF.castbarTestMode) then
        for i = 1, 5 do
            local spellbar = CreateFrame("StatusBar", "Party"..i.."SpellBar", UIParent)
            spellbar:SetSize(150, 20)
            spellbar:SetStatusBarTexture("UI-CastingBar-Filling-Standard")
            spellbar:SetFrameStrata("MEDIUM")
            spellbar:SetFrameLevel(9900)
            spellbar:Hide()

            spellbar.TextBorder = spellbar:CreateTexture(nil, "BACKGROUND", nil, 0)
            spellbar.TextBorder:SetAtlas("ui-castingbar-textbox")
            spellbar.TextBorder:SetPoint("TOPLEFT", spellbar, "TOPLEFT", 0, 0)
            spellbar.TextBorder:SetPoint("BOTTOMRIGHT", spellbar, "BOTTOMRIGHT", 0, -12)

            spellbar.Background = spellbar:CreateTexture(nil, "BACKGROUND", nil, 0)
            spellbar.Background:SetAtlas("ui-castingbar-background")
            spellbar.Background:SetAllPoints(spellbar)

            spellbar.BorderShield = spellbar:CreateTexture(nil, "BACKGROUND", nil, 0)
            spellbar.BorderShield:SetAtlas("ui-castingbar-shield")
            spellbar.BorderShield:SetSize(29, 33)
            spellbar.BorderShield:SetPoint("TOPLEFT", spellbar, "TOPLEFT", -27, 4)

            spellbar.UninterruptibleTexture = spellbar:CreateTexture(nil, "ARTWORK", nil, 7)
            spellbar.UninterruptibleTexture:SetAtlas("UI-CastingBar-Uninterruptable")
            spellbar.UninterruptibleTexture:SetAlpha(0)
            spellbar.UninterruptibleTexture:SetAllPoints(spellbar)
            spellbar.UninterruptibleMask = spellbar:CreateMaskTexture()
            spellbar.UninterruptibleMask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            spellbar.UninterruptibleTexture:AddMaskTexture(spellbar.UninterruptibleMask)

            spellbar.Icon = spellbar:CreateTexture(nil, "ARTWORK")
            spellbar.Icon:SetSize(20, 20)
            spellbar.Icon:SetPoint("RIGHT", spellbar, "LEFT", -2, -5)

            spellbar.Border = spellbar:CreateTexture(nil, "OVERLAY")
            spellbar.Border:SetAtlas("ui-castingbar-frame")
            spellbar.Border:SetPoint("TOPLEFT", spellbar, "TOPLEFT", -1, 2)
            spellbar.Border:SetPoint("BOTTOMRIGHT", spellbar, "BOTTOMRIGHT", 1, -2)

            spellbar.Spark = spellbar:CreateTexture(nil, "OVERLAY", nil, 7)
            spellbar.Spark:SetAtlas("ui-castingbar-pip")
            spellbar.Spark:SetSize(6, 16)

            local sbTex = spellbar:GetStatusBarTexture()
            if sbTex then
                spellbar.Spark:SetPoint("CENTER", sbTex, "RIGHT", 0, 0)
            else
                spellbar.Spark:SetPoint("CENTER", spellbar, "LEFT", 0, 0)
            end
            spellbar.Spark:Hide()

            spellbar.Flash = spellbar:CreateTexture(nil, "OVERLAY")
            spellbar.Flash:SetAtlas("ui-castingbar-full-glow-standard")
            spellbar.Flash:SetBlendMode("ADD")
            spellbar.Flash:SetPoint("TOPLEFT", spellbar, "TOPLEFT", -1, 1)
            spellbar.Flash:SetPoint("BOTTOMRIGHT", spellbar, "BOTTOMRIGHT", 1, -1)
            spellbar.Flash:Hide()

            spellbar.Text = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Small")
            spellbar.Text:SetHeight(16)
            spellbar.Text:SetPoint("CENTER", spellbar, "BOTTOM", 0, -5.5)
            spellbar.Text:SetFontObject("SystemFont_Shadow_Med1_Outline")
            spellbar.Text:SetWidth(spellbar:GetWidth()+40)

            spellbar.Icon:SetPoint("RIGHT", spellbar, "LEFT", -4, -5)
            spellbar.Icon:SetSize(22,22)
            spellbar.Icon:SetScale(BetterBlizzFramesDB.partyCastBarIconScale)

            if not BetterBlizzFramesDB.classicCastbarsParty then
                spellbar.BorderShield:ClearAllPoints()
                spellbar.BorderShield:SetPoint("RIGHT", spellbar, "LEFT", -1, -7)
                spellbar.BorderShield:SetSize(29,33)
                spellbar.BorderShield:SetScale(BetterBlizzFramesDB.partyCastBarIconScale)
                if BetterBlizzFramesDB.unitframeCastBarNoTextBorder then
                    spellbar.Text:ClearAllPoints()
                    spellbar.Text:SetPoint("CENTER", spellbar, "CENTER", 0, 0)
                    SetTextBorderHidden(spellbar, true)
                    local font, size, flags = spellbar.Text:GetFont()
                    spellbar.Text:SetFont(font, size, "OUTLINE")
                elseif BetterBlizzFramesDB.hideCastbarTextBorder then
                    SetTextBorderHidden(spellbar, true)
                end
            else
                spellbar.TextBorder:SetAlpha(0)
            end

            spellbar:SetScale(BetterBlizzFramesDB.partyCastBarScale)
            spellbar:SetWidth(BetterBlizzFramesDB.partyCastBarWidth)
            spellbar:SetHeight(BetterBlizzFramesDB.partyCastBarHeight)

            spellbar.Timer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
            spellbar.Timer:SetPoint("LEFT", spellbar, "RIGHT", 3, 0)
            spellbar.Timer:SetTextColor(1, 1, 1, 1)

            spellbar.FakeTimer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
            spellbar.FakeTimer:SetPoint("LEFT", spellbar, "RIGHT", 3, 0)
            spellbar.FakeTimer:SetTextColor(1, 1, 1, 1)
            spellbar.FakeTimer:SetText("1.8")
            spellbar.FakeTimer:Hide()

            Mixin(spellbar, SmoothStatusBarMixin)
            spellbar:SetMinMaxSmoothedValue(0, 100)

            spellbar.unitType = "party"
            spellbar.unit = nil
            spellbar:SetScript("OnEvent", CustomSpellBarOnEvent)
            for event in pairs(CastStopEvents) do
                spellbar:RegisterEvent(event)
            end
            for event in pairs(CastStartEvents) do
                if event ~= "PLAYER_TARGET_CHANGED" and event ~= "PLAYER_FOCUS_CHANGED" then
                    spellbar:RegisterEvent(event)
                end
            end
            spellbar:RegisterEvent("UNIT_SPELLCAST_FAILED")
            for event in pairs(CastUpdateEvents) do
                spellbar:RegisterEvent(event)
            end
            if BetterBlizzFramesDB.partyCastBarTimer  then
                spellbar:SetScript("OnUpdate", function(self, elapsed)
                    if not self.casting then return end
                    self.timeSinceLastUpdate = (self.timeSinceLastUpdate or 0) + elapsed
                    if self.timeSinceLastUpdate < 0.1 then return end
                    self.timeSinceLastUpdate = 0
                    local duration
                    if self.channeling then
                        duration = UnitChannelDuration(self.unit)
                    else
                        duration = UnitCastingDuration(self.unit)
                    end
                    if duration then
                        self.Timer:SetFormattedText("%.1f", duration:GetRemainingDuration())
                    else
                        self.Timer:SetText("")
                    end
                end)
            end

            spellBars[i] = spellbar
            UpdateCustomSpellBarTexture(spellbar)
        end
        BBF.StylePartyCastBarTimers()
        BBF.UpdateCastbars()
        BBF.DarkModeCastbars()
        castBarsCreated = true
        BBF.CastbarIconPixelBorders()
    end
    if not petCastbarCreated and (BetterBlizzFramesDB.petCastbar or BBF.castbarTestMode) then
        local petSpellBar = CreateFrame("StatusBar", "PetSpellBar", UIParent)
        petSpellBar:SetSize(150, 20)
        petSpellBar:SetStatusBarTexture("UI-CastingBar-Filling-Standard")
        petSpellBar:SetFrameStrata("MEDIUM")
        petSpellBar:SetFrameLevel(9900)
        petSpellBar:Hide()

        petSpellBar.TextBorder = petSpellBar:CreateTexture(nil, "BACKGROUND", nil, 0)
        petSpellBar.TextBorder:SetAtlas("ui-castingbar-textbox")
        petSpellBar.TextBorder:SetPoint("TOPLEFT", petSpellBar, "TOPLEFT", 0, 0)
        petSpellBar.TextBorder:SetPoint("BOTTOMRIGHT", petSpellBar, "BOTTOMRIGHT", 0, -12)

        petSpellBar.Background = petSpellBar:CreateTexture(nil, "BACKGROUND", nil, 0)
        petSpellBar.Background:SetAtlas("ui-castingbar-background")
        petSpellBar.Background:SetAllPoints(petSpellBar)

        petSpellBar.BorderShield = petSpellBar:CreateTexture(nil, "BACKGROUND", nil, 0)
        petSpellBar.BorderShield:SetAtlas("ui-castingbar-shield")
        petSpellBar.BorderShield:SetSize(29, 33)
        petSpellBar.BorderShield:SetPoint("TOPLEFT", petSpellBar, "TOPLEFT", -27, 4)

        petSpellBar.UninterruptibleTexture = petSpellBar:CreateTexture(nil, "ARTWORK", nil, 7)
        petSpellBar.UninterruptibleTexture:SetAtlas("UI-CastingBar-Uninterruptable")
        petSpellBar.UninterruptibleTexture:SetAlpha(0)
        petSpellBar.UninterruptibleTexture:SetAllPoints(petSpellBar)
        petSpellBar.UninterruptibleMask = petSpellBar:CreateMaskTexture()
        petSpellBar.UninterruptibleMask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        petSpellBar.UninterruptibleTexture:AddMaskTexture(petSpellBar.UninterruptibleMask)

        petSpellBar.Icon = petSpellBar:CreateTexture(nil, "ARTWORK")
        petSpellBar.Icon:SetSize(20, 20)
        petSpellBar.Icon:SetPoint("RIGHT", petSpellBar, "LEFT", -2, -5)

        petSpellBar.Border = petSpellBar:CreateTexture(nil, "OVERLAY")
        petSpellBar.Border:SetAtlas("ui-castingbar-frame")
        petSpellBar.Border:SetPoint("TOPLEFT", petSpellBar, "TOPLEFT", -1, 2)
        petSpellBar.Border:SetPoint("BOTTOMRIGHT", petSpellBar, "BOTTOMRIGHT", 1, -2)

        petSpellBar.Spark = petSpellBar:CreateTexture(nil, "OVERLAY", nil, 7)
        petSpellBar.Spark:SetAtlas("ui-castingbar-pip")
        petSpellBar.Spark:SetSize(6, 16)

        local sbTex = petSpellBar:GetStatusBarTexture()
        if sbTex then
            petSpellBar.Spark:SetPoint("CENTER", sbTex, "RIGHT", 0, 0)
        else
            petSpellBar.Spark:SetPoint("CENTER", petSpellBar, "LEFT", 0, 0)
        end
        petSpellBar.Spark:Hide()

        petSpellBar.Flash = petSpellBar:CreateTexture(nil, "OVERLAY")
        petSpellBar.Flash:SetAtlas("ui-castingbar-full-glow-standard")
        petSpellBar.Flash:SetBlendMode("ADD")
        petSpellBar.Flash:SetPoint("TOPLEFT", petSpellBar, "TOPLEFT", -1, 1)
        petSpellBar.Flash:SetPoint("BOTTOMRIGHT", petSpellBar, "BOTTOMRIGHT", 1, -1)
        petSpellBar.Flash:Hide()

        petSpellBar.Text = petSpellBar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Small")
        petSpellBar.Text:SetHeight(16)
        petSpellBar.Text:SetPoint("CENTER", petSpellBar, "BOTTOM", 0, -5.5)
        petSpellBar.Text:SetFontObject("SystemFont_Shadow_Med1_Outline")
        petSpellBar.Text:SetWidth(petSpellBar:GetWidth()+40)

        petSpellBar.Icon:SetPoint("RIGHT", petSpellBar, "LEFT", -4, -5)
        petSpellBar.Icon:SetSize(22,22)
        petSpellBar.Icon:SetScale(BetterBlizzFramesDB.petCastBarIconScale)

        petSpellBar.BorderShield:ClearAllPoints()
        petSpellBar.BorderShield:SetPoint("RIGHT", petSpellBar, "LEFT", -1, -7)
        petSpellBar.BorderShield:SetSize(29,33)
        petSpellBar.BorderShield:SetScale(BetterBlizzFramesDB.petCastBarIconScale)

        -- Handle unitframeCastBarNoTextBorder setting for pet castbar
        if BetterBlizzFramesDB.unitframeCastBarNoTextBorder or (BetterBlizzFramesDB.castbarPixelBorder and BetterBlizzFramesDB.castbarPixelBorderTextInside) then
            petSpellBar.Text:ClearAllPoints()
            petSpellBar.Text:SetPoint("CENTER", petSpellBar, "CENTER", 0, 0)
            SetTextBorderHidden(petSpellBar, true)
            local font, size, flags = petSpellBar.Text:GetFont()
            petSpellBar.Text:SetFont(font, size, "OUTLINE")
        elseif BetterBlizzFramesDB.hideCastbarTextBorder then
            SetTextBorderHidden(petSpellBar, true)
        end

        petSpellBar:SetScale(BetterBlizzFramesDB.petCastBarScale)
        petSpellBar:SetWidth(BetterBlizzFramesDB.petCastBarWidth)
        petSpellBar:SetHeight(BetterBlizzFramesDB.petCastBarHeight)

        Mixin(petSpellBar, SmoothStatusBarMixin)
        petSpellBar:SetMinMaxSmoothedValue(0, 100)

        petSpellBar.Timer = petSpellBar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
        petSpellBar.Timer:SetPoint("LEFT", petSpellBar, "RIGHT", 3, 0)
        petSpellBar.Timer:SetTextColor(1, 1, 1, 1)

        petSpellBar.FakeTimer = petSpellBar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
        petSpellBar.FakeTimer:SetPoint("LEFT", petSpellBar, "RIGHT", 3, 0)
        petSpellBar.FakeTimer:SetTextColor(1, 1, 1, 1)
        petSpellBar.FakeTimer:SetText("1.8")
        petSpellBar.FakeTimer:Hide()

        petSpellBar.unitType = "pet"
        petSpellBar.unit = "pet"
        petSpellBar:SetScript("OnEvent", CustomSpellBarOnEvent)
        for event in pairs(CastStopEvents) do
            petSpellBar:RegisterEvent(event)
        end
        for event in pairs(CastStartEvents) do
            if event ~= "PLAYER_TARGET_CHANGED" and event ~= "PLAYER_FOCUS_CHANGED" then
                petSpellBar:RegisterEvent(event)
            end
        end
        petSpellBar:RegisterEvent("UNIT_SPELLCAST_FAILED")
        for event in pairs(CastUpdateEvents) do
            petSpellBar:RegisterEvent(event)
        end

        if BetterBlizzFramesDB.petCastBarTimer then
            petSpellBar:HookScript("OnUpdate", function(self, elapsed)
                UpdateCastTimer(self, elapsed)
            end)
        end

        petSpellBar:Hide()

        spellBars["pet"] = petSpellBar
        UpdateCustomSpellBarTexture(petSpellBar)
        petCastbarCreated = true
        BBF.UpdatePetCastbar()
        BBF.DarkModeCastbars()
        BBF.CastbarIconPixelBorders()
    end
end

function BBF.partyCastBarTestMode()
    BBF.CreateCastbars()
    BBF.UpdateCastbars()

    for i = 1, 5 do
        local spellbar = spellBars[i]
        if spellbar and BBF.castbarTestMode then
            --spellbar:SetParent(UIParent)
            spellbar:SetIgnoreParentAlpha(true)
            spellbar:Show()
            spellbar:SetAlpha(1)

            local minValue, maxValue = 0, 100
            local duration = 2 -- in seconds
            local stepsPerSecond = 50 -- adjust for smoothness
            local totalSteps = duration * stepsPerSecond
            local stepValue = (maxValue - minValue) / totalSteps
            local currentValue = minValue

            spellbar:SetMinMaxValues(minValue, maxValue)
            spellbar:SetValue(currentValue)
            spellbar.Text:SetText(L["Label_Frostbolt"])

            -- Cancel any existing timer before creating a new one
            if spellbar.tickTimer then
                spellbar.tickTimer:Cancel()
            end

            -- Create a timer for smooth cast progress
            spellbar.tickTimer = C_Timer.NewTicker(1 / stepsPerSecond, function()
                currentValue = currentValue + stepValue
                if currentValue >= maxValue then
                    currentValue = minValue
                end
                spellbar:SetValue(currentValue)
            end)

            if not BetterBlizzFramesDB.showPartyCastBarIcon then
                spellbar.Icon:Hide()
            else
                spellbar.Icon:Show()
                spellbar.Icon:SetTexture(C_Spell.GetSpellTexture(116))
            end
            if BetterBlizzFramesDB.partyCastBarTimer then
                if not spellbar.FakeTimer then
                    spellbar.FakeTimer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
                    spellbar.FakeTimer:SetPoint("LEFT", spellbar, "RIGHT", 3, 0)
                    spellbar.FakeTimer:SetTextColor(1, 1, 1, 1)
                end
                BBF.StylePartyCastBarTimers()
                spellbar.FakeTimer:Show()
            else
                if spellbar.FakeTimer then
                    spellbar.FakeTimer:Hide()
                end
            end
            --spellbar:StopFinishAnims()
        elseif spellbar then
            -- Stop the timer when exiting test mode
            if spellbar.tickTimer then
                spellbar.tickTimer:Cancel()
                spellbar.tickTimer = nil
            end
            spellbar:SetAlpha(0)
            if spellbar.FakeTimer then
                spellbar.FakeTimer:Hide()
            end
            --spellbar:StopFinishAnims()
        end
    end
end


function BBF.petCastBarTestMode()
    BBF.CreateCastbars()
    BBF.UpdatePetCastbar()
    if BBF.castbarTestMode then
        spellBars["pet"]:Show()
        spellBars["pet"]:SetAlpha(1)
        spellBars["pet"]:SetSmoothedValue(math.random(100))

        -- Create a timer for random ticks
        if not spellBars["pet"].tickTimer then
            spellBars["pet"].tickTimer = C_Timer.NewTicker(0.7, function()
                spellBars["pet"]:SetSmoothedValue(math.random(100))
            end)
        end
        if not BetterBlizzFramesDB.showPetCastBarIcon then
            spellBars["pet"].Icon:Hide()
        else
            spellBars["pet"].Icon:Show()
            spellBars["pet"].Icon:SetTexture(C_Spell.GetSpellTexture(6358))
        end
        spellBars["pet"].Text:SetText(L["Label_Seduction"])
        if BetterBlizzFramesDB.petCastBarTimer then
            spellBars["pet"].FakeTimer:Show()
        else
            spellBars["pet"].FakeTimer:Hide()
        end
    else
        -- Stop the timer when exiting test mode
        if spellBars and spellBars["pet"] then
            if spellBars["pet"].tickTimer then
                spellBars["pet"].tickTimer:Cancel()
                spellBars["pet"].tickTimer = nil
            end
            spellBars["pet"]:SetAlpha(0)
            spellBars["pet"].FakeTimer:Hide()
        end
    end
end

function BBF.HideUnitCastbar(key)
    if not key then
        BBF.HideUnitCastbar("target")
        BBF.HideUnitCastbar("focus")
        return
    end

    local spellbar = key == "focus" and FocusFrameSpellBar or TargetFrameSpellBar
    if not spellbar then return end
    spellbar:Hide()
end


local CastBarFrame = CreateFrame("Frame")
local rosterUpdateQueued = false

local function RosterUpdateCastbars()
    rosterUpdateQueued = false
    if not BetterBlizzFramesDB.showPartyCastbar then return end

    BBF.UpdateCastbars()
    BBF.CreateCastbars()

    for i = 1, 5 do
        local spellbar = spellBars[i]
        if spellbar and spellbar.unit and spellbar:IsShown() then
            local castingName = UnitCastingInfo(spellbar.unit)
            local channelingName = UnitChannelInfo(spellbar.unit)
            if castingName then
                SpellBarStart(spellbar, spellbar.unit, false)
            elseif channelingName then
                SpellBarStart(spellbar, spellbar.unit, true)
            else
                ClearSpellBar(spellbar)
            end
        end
    end
end

CastBarFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
CastBarFrame:SetScript("OnEvent", function(self, event, ...)
    if not BetterBlizzFramesDB.showPartyCastbar then return end
    if rosterUpdateQueued then return end
    rosterUpdateQueued = true
    C_Timer.After(0.1, RosterUpdateCastbars)
end)

local function CastBarTimerKey(bar)
    if bar == PlayerCastingBarFrame or bar == PetCastingBarFrame then
        return "playerCastBarTimer"
    elseif bar == TargetFrameSpellBar then
        return "targetCastBarTimer"
    elseif bar == FocusFrameSpellBar then
        return "focusCastBarTimer"
    end
end

local function StyleCastBarTimer(bar, key, timer)
    local db = BetterBlizzFramesDB
    timer = timer or bar.Timer
    local size, yPos = 12, 0
    local fontPath = db.changeAllFontsIngame and BBF.LSM:Fetch(BBF.LSM.MediaType.FONT, db.allIngameFont) or "Fonts\\FRIZQT__.TTF"
    timer:SetFont(fontPath, db[key .. "Size"] or size, "OUTLINE")
    timer:SetWidth(0)
    timer:ClearAllPoints()
    timer:SetPoint(db[key .. "Anchor"] or "LEFT", bar, db[key .. "RelativeAnchor"] or "RIGHT",
        db[key .. "XPos"] or 3, db[key .. "YPos"] or yPos)
end

-- Hook into the OnUpdate, OnShow, and OnHide scripts for the spell bar
local function CastBarTimer(bar)
    local key = CastBarTimerKey(bar)
    if not key then return end
    local castBarSetting = BetterBlizzFramesDB[key]
    if castBarSetting and not bar.Timer then
        bar.Timer = bar:CreateFontString(nil, "OVERLAY")
    end
    if not bar.Timer then return end
    StyleCastBarTimer(bar, key)
    if not castBarSetting then
        bar.Timer:Hide()
    else
        bar.Timer:Show()
    end
    if bar.isHooked then return end
    bar:HookScript("OnUpdate", function(self, elapsed)
        UpdateCastTimer(self, elapsed)
    end)
    bar.isHooked = true
end

function BBF.StylePartyCastBarTimers()
    for i = 1, 5 do
        local spellbar = spellBars[i]
        if spellbar then
            if spellbar.Timer then
                StyleCastBarTimer(spellbar, "partyCastBarTimer")
            end
            if spellbar.FakeTimer then
                StyleCastBarTimer(spellbar, "partyCastBarTimer", spellbar.FakeTimer)
                spellbar.FakeTimer:SetText("1.8")
            end
        end
    end
end

function BBF.CastBarTimerCaller()
    BBF.StylePartyCastBarTimers()
    CastBarTimer(PlayerCastingBarFrame)
    CastBarTimer(PetCastingBarFrame)
    CastBarTimer(TargetFrameSpellBar)
    CastBarTimer(FocusFrameSpellBar)
end

local function HideChargeTiers(castBar)
    for _, child in ipairs({castBar:GetChildren()}) do
        if child.BasePip or (child.Normal and child.Disabled) then
            child:SetAlpha(0)
            castBar.empowerHidden = true
        end
    end
end

function BBF.CastbarRecolorWidgets()
    if (BetterBlizzFramesDB.castBarRecolorInterrupt or BetterBlizzFramesDB.recolorCastbars or BetterBlizzFramesDB.classicFrames) then
        BBF.CastbarColorHooks()
    end
end

function BBF.ShowPlayerCastBarIcon()
    if PlayerCastingBarFrame then
        if BetterBlizzFramesDB.playerCastBarShowIcon then
            PlayerCastingBarFrame.Icon:Show()
            PetCastingBarFrame.Icon:Show()
            --PlayerCastingBarFrame.showShield = true
        else
            PlayerCastingBarFrame.Icon:Hide()
            PetCastingBarFrame.Icon:Hide()
            --PlayerCastingBarFrame.showShield = false
        end
    else
        C_Timer.After(1, BBF.ShowPlayerCastBarIcon)
    end
end


local function PlayerCastingBarFrameMiscAdjustments()
    if BetterBlizzFramesDB.disableCastbarTweaks then return end
    local scale = BetterBlizzFramesDB.playerCastBarScale or 1
    if PlayerCastingBarFrame:GetScale() ~= scale then
        if InCombatLockdown() then
            BBF.RunAfterCombat(PlayerCastingBarFrameMiscAdjustments)
        else
            PlayerCastingBarFrame:SetScale(scale)
        end
    end
    local w = BetterBlizzFramesDB.playerCastBarWidth
    local maskRatio = 256 / 208

    PlayerCastingBarFrame:SetHeight(BetterBlizzFramesDB.playerCastBarHeight)
    PlayerCastingBarFrame.Text:ClearAllPoints()
    if BetterBlizzFramesDB.playerCastBarNoTextBorder or PlayerCastingBarFrame.attachedToPlayerFrame or (BetterBlizzFramesDB.castbarPixelBorder and BetterBlizzFramesDB.castbarPixelBorderTextInside) then
        if not PlayerCastingBarFrame.TextBorderHidden then
            PlayerCastingBarFrame.TextBorderHidden = PlayerCastingBarFrame.TextBorder:GetParent()
        end
        PlayerCastingBarFrame.TextBorder:SetParent(BBF.hiddenFrame)
        PlayerCastingBarFrame.Text:SetPoint("CENTER", PlayerCastingBarFrame, "CENTER", 0, 0)
        if not PlayerCastingBarFrame.ogText then
            local font, size, flags = PlayerCastingBarFrame.Text:GetFont()
            PlayerCastingBarFrame.ogText = {font, size, flags}
            PlayerCastingBarFrame.Text:SetFont(font, size, "OUTLINE")
        end

        if PlayerCastingBarFrame.attachedToPlayerFrame then
            maskRatio = 256 / 150
            w = BetterBlizzFramesDB.playerCastBarWidth - 58
        end
    else
        SetTextBorderHidden(PlayerCastingBarFrame, BetterBlizzFramesDB.hideCastbarTextBorder)
        if PlayerCastingBarFrame.ogText then
            PlayerCastingBarFrame.Text:SetFont(unpack(PlayerCastingBarFrame.ogText))
            PlayerCastingBarFrame.ogText = nil
        end
        PlayerCastingBarFrame.Text:SetPoint("BOTTOM", PlayerCastingBarFrame, "BOTTOM", 0, -14)
    end
    PlayerCastingBarFrame:SetWidth(w)
    PlayerCastingBarFrame.BorderMask:SetWidth(w * maskRatio)
    PlayerCastingBarFrame.Text:SetWidth(BetterBlizzFramesDB.playerCastBarWidth)
    PlayerCastingBarFrame.Icon:SetSize(22,22)
    PlayerCastingBarFrame.Icon:ClearAllPoints()
    local playerIconYOffset = BetterBlizzFramesDB.hidePlayerCastbarIcon and -6969 or ((BetterBlizzFramesDB.playerCastBarNoTextBorder and 0 or -5) + BetterBlizzFramesDB.playerCastbarIconYPos)
    PlayerCastingBarFrame.Icon:SetPoint("RIGHT", PlayerCastingBarFrame, "LEFT", -5 + BetterBlizzFramesDB.playerCastbarIconXPos, playerIconYOffset)
    PlayerCastingBarFrame.Icon:SetScale(BetterBlizzFramesDB.playerCastBarIconScale)
    PlayerCastingBarFrame.BorderShield:SetSize(30,36)
    PlayerCastingBarFrame.BorderShield:ClearAllPoints()
    local playerShieldYOffset = BetterBlizzFramesDB.hidePlayerCastbarIcon and -6969 or (-7 + BetterBlizzFramesDB.playerCastbarIconYPos)
    PlayerCastingBarFrame.BorderShield:SetPoint("RIGHT", PlayerCastingBarFrame, "LEFT", -1.5 + BetterBlizzFramesDB.playerCastbarIconXPos, playerShieldYOffset)
    PlayerCastingBarFrame.BorderShield:SetScale(BetterBlizzFramesDB.playerCastBarIconScale)
    PlayerCastingBarFrame.BorderShield:SetDrawLayer("BORDER")
    PlayerCastingBarFrame.Icon:SetDrawLayer("ARTWORK")
    -- InterruptGlow
    local baseWidthRatio = 444 / 208
    local baseHeightRatio = 50 / 11
    local newInterruptGlowWidth = baseWidthRatio * BetterBlizzFramesDB.playerCastBarWidth
    local newInterruptGlowHeight
    if BetterBlizzFramesDB.playerCastBarHeight > 14 and BetterBlizzFramesDB.playerCastBarHeight < 30 then
        newInterruptGlowHeight = baseHeightRatio * BetterBlizzFramesDB.playerCastBarHeight * 0.78
    else
        newInterruptGlowHeight = baseHeightRatio * BetterBlizzFramesDB.playerCastBarHeight
    end
    PlayerCastingBarFrame.InterruptGlow:SetSize(newInterruptGlowWidth, newInterruptGlowHeight)

    PlayerCastingBarFrame.Spark:SetSize(8, BetterBlizzFramesDB.playerCastBarHeight + 9)
    --PlayerCastingBarFrame.StandardGlow:SetSize(37, BetterBlizzFramesDB.playerCastBarHeight + 1)

    PetCastingBarFrame:SetScale(BetterBlizzFramesDB.playerCastBarScale or 1)
    local w = BetterBlizzFramesDB.playerCastBarWidth
    local maskRatio = 256 / 208

    PetCastingBarFrame:SetHeight(BetterBlizzFramesDB.playerCastBarHeight)
    PetCastingBarFrame.Text:ClearAllPoints()
    if BetterBlizzFramesDB.playerCastBarNoTextBorder or PetCastingBarFrame.attachedToPlayerFrame or (BetterBlizzFramesDB.castbarPixelBorder and BetterBlizzFramesDB.castbarPixelBorderTextInside) then
        if not PetCastingBarFrame.TextBorderHidden then
            PetCastingBarFrame.TextBorderHidden = PetCastingBarFrame.TextBorder:GetParent()
        end
        PetCastingBarFrame.TextBorder:SetParent(BBF.hiddenFrame)
        PetCastingBarFrame.Text:SetPoint("CENTER", PetCastingBarFrame, "CENTER", 0, 0)
        if not PetCastingBarFrame.ogText then
            local font, size, flags = PetCastingBarFrame.Text:GetFont()
            PetCastingBarFrame.ogText = {font, size, flags}
            PetCastingBarFrame.Text:SetFont(font, size, "OUTLINE")
        end

        if PetCastingBarFrame.attachedToPlayerFrame then
            maskRatio = 256 / 150
            w = BetterBlizzFramesDB.playerCastBarWidth - 58
        end
    else
        SetTextBorderHidden(PetCastingBarFrame, BetterBlizzFramesDB.hideCastbarTextBorder)
        if PetCastingBarFrame.ogText then
            PetCastingBarFrame.Text:SetFont(unpack(PetCastingBarFrame.ogText))
            PetCastingBarFrame.ogText = nil
        end
        PetCastingBarFrame.Text:SetPoint("BOTTOM", PetCastingBarFrame, "BOTTOM", 0, -14)
    end
    PetCastingBarFrame:SetWidth(w)
    PetCastingBarFrame.BorderMask:SetWidth(w * maskRatio)
    PetCastingBarFrame.Text:SetWidth(BetterBlizzFramesDB.playerCastBarWidth)
    PetCastingBarFrame.Icon:SetSize(22,22)
    PetCastingBarFrame.Icon:ClearAllPoints()
    local playerIconYOffset = BetterBlizzFramesDB.hidePlayerCastbarIcon and -6969 or ((BetterBlizzFramesDB.playerCastBarNoTextBorder and 0 or -5) + BetterBlizzFramesDB.playerCastbarIconYPos)
    PetCastingBarFrame.Icon:SetPoint("RIGHT", PetCastingBarFrame, "LEFT", -5 + BetterBlizzFramesDB.playerCastbarIconXPos, playerIconYOffset)
    PetCastingBarFrame.Icon:SetScale(BetterBlizzFramesDB.playerCastBarIconScale)
    PetCastingBarFrame.BorderShield:SetSize(30,36)
    PetCastingBarFrame.BorderShield:ClearAllPoints()
    local playerShieldYOffset = BetterBlizzFramesDB.hidePlayerCastbarIcon and -6969 or (-7 + BetterBlizzFramesDB.playerCastbarIconYPos)
    PetCastingBarFrame.BorderShield:SetPoint("RIGHT", PetCastingBarFrame, "LEFT", -1.5 + BetterBlizzFramesDB.playerCastbarIconXPos, playerShieldYOffset)
    PetCastingBarFrame.BorderShield:SetScale(BetterBlizzFramesDB.playerCastBarIconScale)
    PetCastingBarFrame.BorderShield:SetDrawLayer("BORDER")
    PetCastingBarFrame.Icon:SetDrawLayer("ARTWORK")
    -- InterruptGlow
    local baseWidthRatio = 444 / 208
    local baseHeightRatio = 50 / 11
    local newInterruptGlowWidth = baseWidthRatio * BetterBlizzFramesDB.playerCastBarWidth
    local newInterruptGlowHeight
    if BetterBlizzFramesDB.playerCastBarHeight > 14 and BetterBlizzFramesDB.playerCastBarHeight < 30 then
        newInterruptGlowHeight = baseHeightRatio * BetterBlizzFramesDB.playerCastBarHeight * 0.78
    else
        newInterruptGlowHeight = baseHeightRatio * BetterBlizzFramesDB.playerCastBarHeight
    end
    PetCastingBarFrame.InterruptGlow:SetSize(newInterruptGlowWidth, newInterruptGlowHeight)

    PetCastingBarFrame.Spark:SetSize(8, BetterBlizzFramesDB.playerCastBarHeight + 9)
    --PetCastingBarFrame.StandardGlow:SetSize(37, BetterBlizzFramesDB.playerCastBarHeight + 1)
end

function BBF.ClassicMirrorTimers()
    local container = MirrorTimerContainer
    if not container or not container.mirrorTimers or container.bbfClassic then return end
    container.bbfClassic = true

    local colors = {
        EXHAUSTION = { 1, 0.9, 0 },
        BREATH = { 0, 0.5, 1 },
        DEATH = { 1, 0.7, 0 },
        FEIGNDEATH = { 1, 0.7, 0 },
    }

    local function StyleBar(timerFrame, timer)
        local bar = timerFrame.StatusBar
        bar:SetStatusBarTexture(classicCastbarTexture)
        local color = colors[timer] or colors.EXHAUSTION
        bar:SetStatusBarColor(color[1], color[2], color[3])
    end

    for _, timerFrame in ipairs(container.mirrorTimers) do
        local bar = timerFrame.StatusBar
        timerFrame:SetHeight(26)

        for _, region in ipairs({ timerFrame:GetRegions() }) do
            if region:IsObjectType("Texture") and region ~= timerFrame.Border and region ~= timerFrame.TextBorder then
                region:SetColorTexture(0, 0, 0, 0.5)
                region:ClearAllPoints()
                region:SetAllPoints(bar)
            end
        end

        timerFrame.TextBorder:SetAlpha(0)

        BBF.SetClassicTexture(timerFrame.Border, "Interface\\CastingBar\\UI-CastingBar-Border", nil, true)
        timerFrame.Border:ClearAllPoints()
        timerFrame.Border:SetSize(256, 64)
        timerFrame.Border:SetPoint("TOP", timerFrame, "TOP", 0, 25)

        timerFrame.Text:SetFontObject(GameFontHighlight)
        timerFrame.Text:ClearAllPoints()
        timerFrame.Text:SetPoint("TOP", timerFrame, "TOP", 0, -1)

        StyleBar(timerFrame, timerFrame.timer)
        hooksecurefunc(timerFrame, "Setup", StyleBar)
    end
end

function BBF.ChangeCastbarSizes()
    if BetterBlizzFramesDB.disableCastbarTweaks then return end
    BBF.UpdateUserAuraSettings()
    local classicFrames = C_AddOns.IsAddOnLoaded("ClassicFrames")
    local xClassicAdjustment = classicFrames and -1 or 0
    local yClassicAdjustment = classicFrames and 6 or 0
    --Player
    if not BetterBlizzFramesDB.playerCastBarScale then
        BetterBlizzFramesDB.playerCastBarScale = PlayerCastingBarFrame:GetScale()
    end
    --
    PlayerCastingBarFrameMiscAdjustments()

    TargetFrameSpellBar.bbfHiddenCastbar = BetterBlizzFramesDB.hideTargetCastbar
    FocusFrameSpellBar.bbfHiddenCastbar = BetterBlizzFramesDB.hideFocusCastbar

    if BetterBlizzFramesDB.hidePlayerCastbar then
        PlayerCastingBarFrame:UnregisterAllEvents()
        PetCastingBarFrame:UnregisterAllEvents()
    end



    --Target & Focus XY in auras.lua
    --Target
    TargetFrameSpellBar:SetScale(BetterBlizzFramesDB.targetCastBarScale)
    TargetFrameSpellBar:SetWidth(BetterBlizzFramesDB.targetCastBarWidth)
    TargetFrameSpellBar:SetHeight(BetterBlizzFramesDB.targetCastBarHeight)
    TargetFrameSpellBar.Icon:SetScale(BetterBlizzFramesDB.targetCastBarIconScale)
    TargetFrameSpellBar.Icon:ClearAllPoints()
    local targetIconYOffset = BetterBlizzFramesDB.hideTargetCastbarIcon and -6969 or (-5 + BetterBlizzFramesDB.targetCastbarIconYPos + yClassicAdjustment)
    TargetFrameSpellBar.Icon:SetPoint("RIGHT", TargetFrameSpellBar, "LEFT", -2 + BetterBlizzFramesDB.targetCastbarIconXPos + xClassicAdjustment, targetIconYOffset)

    if not classicFrames then
        TargetFrameSpellBar.BorderShield:ClearAllPoints()
        TargetFrameSpellBar.BorderShield:SetPoint("CENTER", TargetFrameSpellBar.Icon, "CENTER", 0, -1.5)
        TargetFrameSpellBar.BorderShield:SetScale(BetterBlizzFramesDB.targetCastBarIconScale)
        TargetFrameSpellBar.Text:ClearAllPoints()
        if BetterBlizzFramesDB.unitframeCastBarNoTextBorder or (BetterBlizzFramesDB.castbarPixelBorder and BetterBlizzFramesDB.castbarPixelBorderTextInside) then
            if not TargetFrameSpellBar.TextBorderHidden then
                TargetFrameSpellBar.TextBorderHidden = TargetFrameSpellBar.TextBorder:GetParent()
            end
            TargetFrameSpellBar.TextBorder:SetParent(BBF.hiddenFrame)
            TargetFrameSpellBar.Text:SetPoint("CENTER", TargetFrameSpellBar, "CENTER", 0, 0)
            if not TargetFrameSpellBar.ogText then
                local font, size, flags = TargetFrameSpellBar.Text:GetFont()
                TargetFrameSpellBar.ogText = {font, size, flags}
                TargetFrameSpellBar.Text:SetFont(font, size, "OUTLINE")
            end
        else
            SetTextBorderHidden(TargetFrameSpellBar, BetterBlizzFramesDB.hideCastbarTextBorder)
            if TargetFrameSpellBar.ogText then
                TargetFrameSpellBar.Text:SetFont(unpack(TargetFrameSpellBar.ogText))
                TargetFrameSpellBar.ogText = nil
            end
            TargetFrameSpellBar.Text:SetPoint("BOTTOM", TargetFrameSpellBar, "BOTTOM", 0, -14)
        end
    end
    TargetFrameSpellBar.Text:SetWidth(BetterBlizzFramesDB.targetCastBarWidth)

    --Focus
    FocusFrameSpellBar:SetScale(BetterBlizzFramesDB.focusCastBarScale)
    FocusFrameSpellBar:SetWidth(BetterBlizzFramesDB.focusCastBarWidth)
    FocusFrameSpellBar:SetHeight(BetterBlizzFramesDB.focusCastBarHeight)
    FocusFrameSpellBar.Icon:ClearAllPoints()
    local focusIconYOffset = BetterBlizzFramesDB.hideFocusCastbarIcon and -6969 or (-5 + BetterBlizzFramesDB.focusCastbarIconYPos + yClassicAdjustment)
    FocusFrameSpellBar.Icon:SetPoint("RIGHT", FocusFrameSpellBar, "LEFT", -2 + BetterBlizzFramesDB.focusCastbarIconXPos + xClassicAdjustment, focusIconYOffset)
    FocusFrameSpellBar.Icon:SetScale(BetterBlizzFramesDB.focusCastBarIconScale)

    if not classicFrames then
        FocusFrameSpellBar.BorderShield:ClearAllPoints()
        FocusFrameSpellBar.BorderShield:SetPoint("CENTER", FocusFrameSpellBar.Icon, "CENTER", 0, -1.5)
        FocusFrameSpellBar.BorderShield:SetScale(BetterBlizzFramesDB.focusCastBarIconScale)
        FocusFrameSpellBar.Text:ClearAllPoints()
        if BetterBlizzFramesDB.unitframeCastBarNoTextBorder or (BetterBlizzFramesDB.castbarPixelBorder and BetterBlizzFramesDB.castbarPixelBorderTextInside) then
            if not FocusFrameSpellBar.TextBorderHidden then
                FocusFrameSpellBar.TextBorderHidden = FocusFrameSpellBar.TextBorder:GetParent()
            end
            FocusFrameSpellBar.TextBorder:SetParent(BBF.hiddenFrame)
            FocusFrameSpellBar.Text:SetPoint("CENTER", FocusFrameSpellBar, "CENTER", 0, 0)
            if not FocusFrameSpellBar.ogText then
                local font, size, flags = FocusFrameSpellBar.Text:GetFont()
                FocusFrameSpellBar.ogText = {font, size, flags}
                FocusFrameSpellBar.Text:SetFont(font, size, "OUTLINE")
            end
        else
            SetTextBorderHidden(FocusFrameSpellBar, BetterBlizzFramesDB.hideCastbarTextBorder)
            if FocusFrameSpellBar.ogText then
                FocusFrameSpellBar.Text:SetFont(unpack(FocusFrameSpellBar.ogText))
                FocusFrameSpellBar.ogText = nil
            end
            FocusFrameSpellBar.Text:SetPoint("BOTTOM", FocusFrameSpellBar, "BOTTOM", 0, -14)
        end
    end
    FocusFrameSpellBar.Text:SetWidth(BetterBlizzFramesDB.focusCastBarWidth)

    BBF.UpdateUnitCastbarFonts()

    if BetterBlizzFramesDB.classicCastbars then
        BBF.ClassicCastbar(TargetFrameSpellBar, "target")
        BBF.ClassicCastbar(FocusFrameSpellBar, "focus")
        if spellBars["pet"] then
            BBF.UpdatePetCastbar()
        end
    end
    BBF.CastbarShakeAnimationCancel()
    BBF.HideCastFinishSparkles()
    if BetterBlizzFramesDB.classicCastbarsPlayer then
        BBF.ClassicCastbar(PlayerCastingBarFrame, "player")
        BBF.ClassicCastbar(PetCastingBarFrame, "player")
        BBF.SetClassicTexture(PlayerCastingBarFrame.Border, BetterBlizzFramesDB.classicCastbarsPlayerBorder and 130874 or 130873, nil, true)
        BBF.SetClassicTexture(PetCastingBarFrame.Border, BetterBlizzFramesDB.classicCastbarsPlayerBorder and 130874 or 130873, nil, true)
        BBF.ClassicMirrorTimers()
    end

    BBF.AnchorCastbar("target")
    BBF.AnchorCastbar("focus")
end

PlayerCastingBarFrame:HookScript("OnEvent", function()
    local showIcon = BetterBlizzFramesDB.playerCastBarShowIcon and not BetterBlizzFramesDB.disableCastbarTweaks
    if showIcon then
        local playerCastBarIconScale = BetterBlizzFramesDB.playerCastBarIconScale
        PlayerCastingBarFrame.Icon:Show()
        --PlayerCastingBarFrame.showShield = true --taint concern TODO: add non-taint method
        PlayerCastingBarFrame.BorderShield:SetSize(30,36)
        PlayerCastingBarFrame.BorderShield:ClearAllPoints()
        PlayerCastingBarFrame.BorderShield:SetPoint("CENTER", PlayerCastingBarFrame.Icon, "CENTER", 0, -1.5)
        PlayerCastingBarFrame.BorderShield:SetScale(playerCastBarIconScale)
        PlayerCastingBarFrame.BorderShield:SetDrawLayer("BORDER")
    end
end)

PetCastingBarFrame:HookScript("OnEvent", function()
    local showIcon = BetterBlizzFramesDB.playerCastBarShowIcon and not BetterBlizzFramesDB.disableCastbarTweaks
    if showIcon then
        local playerCastBarIconScale = BetterBlizzFramesDB.playerCastBarIconScale
        PetCastingBarFrame.Icon:Show()
        --PetCastingBarFrame.showShield = true --taint concern TODO: add non-taint method
        PetCastingBarFrame.BorderShield:SetSize(30,36)
        PetCastingBarFrame.BorderShield:ClearAllPoints()
        PetCastingBarFrame.BorderShield:SetPoint("CENTER", PetCastingBarFrame.Icon, "CENTER", 0, -1.5)
        PetCastingBarFrame.BorderShield:SetScale(playerCastBarIconScale)
        PetCastingBarFrame.BorderShield:SetDrawLayer("BORDER")
    end
end)

local function PlayerCastingBarUpdateNextFrame()
    if PlayerCastingBarFrame.isUpdating then return end
    C_Timer.After(0, function()
        if EditModeSystemSettingsDialog and EditModeSystemSettingsDialog.attachedToSystem and EditModeSystemSettingsDialog.attachedToSystem:GetName() == "PlayerCastingBarFrame" then
            BetterBlizzFramesDB.playerCastBarScale = PlayerCastingBarFrame:GetScale()
        end
        PlayerCastingBarFrame.isUpdating = true
        PlayerCastingBarFrameMiscAdjustments()
        PlayerCastingBarFrame.isUpdating = false
    end)
end
hooksecurefunc(PlayerCastingBarFrame, "SetScale", PlayerCastingBarUpdateNextFrame)

local evokerCastbarsHooked
function BBF.HookCastbarsForEvoker()
    if (not evokerCastbarsHooked and BetterBlizzFramesDB.normalCastbarForEmpoweredCasts) then
        local castBars = {}

        if BetterBlizzPlatesDB and not BetterBlizzPlatesDB.normalCastbarForEmpoweredCasts then
            BetterBlizzPlatesDB.normalCastbarForEmpoweredCasts = true
        end

        if not BetterBlizzFramesDB.classicCastbars then
            table.insert(castBars, TargetFrameSpellBar)
            table.insert(castBars, FocusFrameSpellBar)
        end

        local empowerEvents = {
            ["UNIT_SPELLCAST_EMPOWER_START"] = true,
            ["UNIT_SPELLCAST_EMPOWER_UPDATE"] = true,
            ["UNIT_SPELLCAST_EMPOWER_STOP"] = true,
        }

        local function NormalEvokerCastbar(castBar)
            if castBar.empoweredFix then return end

            if not castBar.empowerSpark then
                castBar.empowerSpark = castBar:CreateTexture(nil, "OVERLAY")
                castBar.empowerSpark:SetAtlas("UI-CastingBar-Pip")
                castBar.empowerSpark:SetSize(6, 16)
                castBar.empowerSpark:SetPoint("CENTER", castBar.Spark, "CENTER", 0, -4.5)
                castBar.empowerSpark:Hide()
            end

            castBar:HookScript("OnEvent", function(self, event)
                if empowerEvents[event] then
                    if not self.empowerHidden then
                        HideChargeTiers(castBar)
                    end
                    if not self.textureChangedNeedsColor then
                        self:SetStatusBarTexture("UI-CastingBar-Filling-Standard")
                    end
                    self.Spark:Hide()
                    self.empowerSparkShown = true
                    self.empowerSpark:Show()
                else
                    if self.empowerSparkShown then
                        self.empowerSpark:Hide()
                        self.Spark:Show()
                        self.empowerSparkShown = false
                    end
                end
            end)

            castBar.empoweredFix = true
        end

        if sArena then
            for i = 1, 3 do
                local arenaFrame = sArena["arena" .. i]
                if arenaFrame and arenaFrame.CastBar then
                    -- Mark the cast bars as belonging to sArena
                    arenaFrame.CastBar.isSArena = true
                    table.insert(castBars, arenaFrame.CastBar)
                end
            end
        end

        for _, castBar in ipairs(castBars) do
            NormalEvokerCastbar(castBar)
        end

        evokerCastbarsHooked = true
    end
end

local function GetCastbarTargetName(unit)
    local name = UnitSpellTargetName(unit)
    if not name then return end

    local class = UnitIsPlayer(unit .. "target") and UnitSpellTargetClass(unit)
    return name, class
end


local function GetColoredTargetString(name, class)
    if not name then return end
    if class then
        local color = C_ClassColor and C_ClassColor.GetClassColor(class)
        if color then
            if color.WrapTextInColorCode then
                return color:WrapTextInColorCode(name)
            elseif color.colorStr then
                return "|c" .. color.colorStr .. name .. "|r"
            end
        end
    end
    return name
end

local TARGET_TEXT_ANCHORS = {
    BOTTOM = { "TOP", "BOTTOM" },
    TOP    = { "BOTTOM", "TOP" },
    LEFT   = { "RIGHT", "LEFT" },
    RIGHT  = { "LEFT", "RIGHT" },
    CENTER = { "CENTER", "CENTER" },
}

local function OutsideKey(castBar)
    return castBar == PlayerCastingBarFrame and "castBarTargetTextPlayerOutside" or "castBarTargetTextOutside"
end

local function ApplyTargetTextSettings(castBar)
    local text = castBar and castBar.bbfTargetText
    if not text then return end

    local db = BetterBlizzFramesDB
    local key = OutsideKey(castBar)
    local placement = TARGET_TEXT_ANCHORS[db[key .. "Anchor"] or "BOTTOM"]
        or TARGET_TEXT_ANCHORS.BOTTOM

    text:ClearAllPoints()
    text:SetPoint(placement[1], castBar, placement[2],
        db[key .. "XPos"] or 0, db[key .. "YPos"] or 0)

    local font, _, flags = text:GetFont()
    if font then
        BBF.SetNameFont(text, font, db[key .. "Size"] or 10, flags)
    end
end

local function GetOutsideTargetText(castBar)
    if not castBar.bbfTargetText then
        castBar.bbfTargetText = castBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        ApplyTargetTextSettings(castBar)
    end
    return castBar.bbfTargetText
end

local function TargetTextHiddenForUnit(unit)
    return BetterBlizzFramesDB.castBarTargetTextHideOnNpcs and unit and not UnitIsPlayer(unit)
end

local function IsSelfCast(unit)
    if not PlayerIsSpellTarget then return end
    local isSelf = PlayerIsSpellTarget(unit)
    if issecretvalue(isSelf) then return end
    return isSelf
end

function BBF.CastbarTargetTextCaller()
    local db = BetterBlizzFramesDB

    if db.castBarTargetText and db.castBarTargetTextPlayer then
        BBF.CastbarTargetText(PlayerCastingBarFrame)
    end

    for _, castBar in ipairs({ TargetFrameSpellBar, FocusFrameSpellBar, PlayerCastingBarFrame }) do
        local isPlayerBar = castBar == PlayerCastingBarFrame
        local enabled = db.castBarTargetText and (not isPlayerBar or db.castBarTargetTextPlayer)
        if enabled and db[OutsideKey(castBar)] then
            GetOutsideTargetText(castBar)
            ApplyTargetTextSettings(castBar)
            if not isPlayerBar and TargetTextHiddenForUnit(castBar.unit) then
                castBar.bbfTargetText:SetText("")
            end
        elseif castBar.bbfTargetText then
            castBar.bbfTargetText:SetText("")
        end
    end
end

function BBF.CastbarTargetText(castBar)
    if castBar.bbfTargetTextHooked then return end
    castBar.bbfTargetTextHooked = true

    local isPlayerBar = castBar == PlayerCastingBarFrame
    local key = OutsideKey(castBar)

    if BetterBlizzFramesDB[key] then
        GetOutsideTargetText(castBar)
    end

    castBar:HookScript("OnEvent", function(self, event)
        if not CastStartEvents[event] then return end

        local db = BetterBlizzFramesDB
        if isPlayerBar and not db.castBarTargetTextPlayer then
            if self.bbfTargetText then
                self.bbfTargetText:SetText("")
            end
            return
        end

        local outside = db[key]
        local spell = UnitCastingInfo(self.unit) or UnitChannelInfo(self.unit)
        if not spell then
            if outside and self.bbfTargetText then
                self.bbfTargetText:SetText("")
            end
            return
        end

        local name, class = GetCastbarTargetName(self.unit)
        local coloredName = GetColoredTargetString(name, class)
        if isPlayerBar then
            if IsSelfCast(self.unit) then
                coloredName = nil
            end
        elseif TargetTextHiddenForUnit(self.unit) then
            coloredName = nil
        end

        if outside then
            GetOutsideTargetText(self):SetText(coloredName or "")
        elseif coloredName then
            self.Text:SetText(spell .. ": " .. coloredName)
        end
    end)
end

function BBF.CastbarTargetHighlight(castBar)
    castBar.castOnMeHighlight = castBar:CreateTexture(nil, "OVERLAY", nil, 7)
    castBar.castOnMeHighlight:SetAtlas("ui-hud-nameplates-targetedbyenemy")
    castBar.castOnMeHighlight:SetPoint("TOPLEFT", -2.5, 2)
    castBar.castOnMeHighlight:SetPoint("BOTTOMRIGHT", 2.5, -2)
    castBar.castOnMeHighlight:SetAlpha(0)

    castBar:HookScript("OnEvent", function(self)
        self.castOnMeHighlight:SetAlphaFromBoolean(PlayerIsSpellTarget(self.unit))
    end)
end

function BBF.HookCastbars()
    if BetterBlizzFramesDB.quickHideCastbars then
        TargetFrameSpellBar:HookScript("OnEvent", function(self, event, unitTarget, castGUID, spellID, interruptedByOrCastBarID)
            if CastStopEvents[event] then
                if (event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP") and interruptedByOrCastBarID ~= nil then
                    self.wasKicked = true
                end
                if (not self.wasKicked or BetterBlizzFramesDB.quickHideCastbarsAlways) and not BarHasCast(self) then
                    self:Hide()
                end
            elseif CastStartEvents[event] then
                self.wasKicked = nil
            end
        end)
        FocusFrameSpellBar:HookScript("OnEvent", function(self, event, unitTarget, castGUID, spellID, interruptedByOrCastBarID)
            if CastStopEvents[event] then
                if (event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP") and interruptedByOrCastBarID ~= nil then
                    self.wasKicked = true
                end
                if (not self.wasKicked or BetterBlizzFramesDB.quickHideCastbarsAlways) and not BarHasCast(self) then
                    self:Hide()
                end
            elseif CastStartEvents[event] then
                self.wasKicked = nil
            end
        end)
    end

    if BetterBlizzFramesDB.castBarTargetText then
        BBF.CastbarTargetText(TargetFrameSpellBar)
        BBF.CastbarTargetText(FocusFrameSpellBar)
        if BetterBlizzFramesDB.castBarTargetTextPlayer then
            BBF.CastbarTargetText(PlayerCastingBarFrame)
        end
    end

    if BetterBlizzFramesDB.castBarTargetHighlight then
        BBF.CastbarTargetHighlight(TargetFrameSpellBar)
        BBF.CastbarTargetHighlight(FocusFrameSpellBar)
    end

    if BetterBlizzFramesDB.petCastbar then
        local petUpdate = CreateFrame("Frame")
        petUpdate:RegisterEvent("UNIT_PET")
        petUpdate:SetScript("OnEvent", function(self, event, ...)
            BBF.UpdatePetCastbar()
        end)
    end
end

function BBF.ColorCastbar(castBar)
    if BetterBlizzFramesDB.disableCastbarTweaks then return end
    CastbarColorOnEvent(castBar)
end

function BBF.CastbarColorHooks()
    castBarNoInterruptColor = BetterBlizzFramesDB.castBarNoInterruptColor
    castBarDelayedInterruptColor = BetterBlizzFramesDB.castBarDelayedInterruptColor
    castBarRecolorInterrupt = BetterBlizzFramesDB.castBarRecolorInterrupt
    recolorCastbars = BetterBlizzFramesDB.recolorCastbars
    if recolorCastbars then
        castbarColors = {
            enabled         = true,
            standard        = BetterBlizzFramesDB.castbarCastColor,
            interruptNotReady = castBarNoInterruptColor,
            interrupted     = { 1, 0, 0 },
            channel         = BetterBlizzFramesDB.castbarChannelColor,
            uninterruptable = BetterBlizzFramesDB.castbarUninterruptableColor,
        }
    else
        castbarColors = {
            enabled         = false,
            full            = { 0.0, 1.0, 0.0, 1 },
            standard        = { 1.0, 0.7, 0.0, 1 },
            channel         = { 0.0, 1.0, 0.0, 1 },
            uninterruptable = { 0.7, 0.7, 0.7, 1 },
            interrupted     = { 1.0, 0.0, 0.0, 1 },
            interruptNotReady = castBarNoInterruptColor,
        }
    end

    local standardColor = recolorCastbars and BetterBlizzFramesDB.castbarCastColor or { 1.0, 0.7, 0.0, 1 }
    local channelColor = recolorCastbars and BetterBlizzFramesDB.castbarChannelColor or { 0.0, 1.0, 0.0, 1 }
    local uninterruptableColor = recolorCastbars and BetterBlizzFramesDB.castbarUninterruptableColor or { 0.7, 0.7, 0.7, 1 }
    local interruptNotReadyColor = castBarNoInterruptColor or { 0.7, 0.7, 0.7, 1 }

    castbarColors.colorStandard = CreateColor(unpack(standardColor))
    castbarColors.colorChannel = CreateColor(unpack(channelColor))
    castbarColors.colorUninterruptable = CreateColor(unpack(uninterruptableColor))
    castbarColors.colorInterruptNotReady = CreateColor(unpack(interruptNotReadyColor))
    castbarColors.colorDefaultStandard = CreateColor(1.0, 0.7, 0.0, 1)
    castbarColors.colorDefaultChannel = CreateColor(0.0, 1.0, 0.0, 1)
    castbarColors.colorDefaultUninterruptable = CreateColor(0.7, 0.7, 0.7, 1)
    castbarColors.crafting = { 0.35, 0.65, 1.0, 1 }
    castbarColors.colorCrafting = CreateColor(0.35, 0.65, 1.0, 1)

    local playerCastBarTexture = PlayerCastingBarFrame:GetStatusBarTexture()
    if not BBF.RecolorCastbarHooked and not BetterBlizzFramesDB.disableCastbarTweaks then
        BBF.RecolorCastbarHooked = true
        PlayerCastingBarFrame:HookScript("OnEvent", function(self, event, unitTarget, castGUID, spellID, interruptedByOrCastBarID)
            if CastStopEvents[event] then
                if event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
                    self.stoppedCast = true
                    if interruptedByOrCastBarID ~= nil then
                        self.wasKicked = true
                    end
                end
            elseif CastStartEvents[event] then
                self.wasKicked = nil
                self.stoppedCast = nil
            end

            if recolorCastbars or self.textureChangedNeedsColor then
                if self.stoppedCast then
                    if self.textureChangedNeedsColor then
                        self:SetStatusBarColor(1, 0, 0, 1)
                    else
                        playerCastBarTexture:SetDesaturated(false)
                        self:SetStatusBarColor(1, 1, 1, 1)
                    end
                    return
                end

                local notInterruptible
                local unitToken = self.unit
                if unitToken then
                    local _
                    if self.casting then
                        self.lastCastType = "cast"
                        _, _, _, _, _, self.isTradeskillCast, _, notInterruptible = UnitCastingInfo(unitToken)
                    elseif self.channeling then
                        self.lastCastType = "channel"
                        _, _, _, _, _, self.isTradeskillCast, notInterruptible = UnitChannelInfo(unitToken)
                    end
                end
                playerCastBarTexture:SetDesaturated(true)

                if self.isTradeskillCast then
                    self:SetStatusBarColor(unpack(castbarColors.crafting))
                elseif self.casting then
                    if castbarColors.colorStandard and notInterruptible ~= nil then
                        playerCastBarTexture:SetVertexColorFromBoolean(
                            notInterruptible,
                            castbarColors.colorUninterruptable,
                            castbarColors.colorStandard
                        )
                    else
                        self:SetStatusBarColor(unpack(castbarColors.standard))
                    end
                elseif self.channeling then
                    if castbarColors.colorChannel and notInterruptible ~= nil then
                        playerCastBarTexture:SetVertexColorFromBoolean(
                            notInterruptible,
                            castbarColors.colorUninterruptable,
                            castbarColors.colorChannel
                        )
                    else
                        self:SetStatusBarColor(unpack(castbarColors.channel))
                    end
                else
                    self:SetStatusBarColor(unpack(castbarColors.standard))
                end
            end
        end)
        PetCastingBarFrame:HookScript("OnEvent", function(self, event, unitTarget, castGUID, spellID, interruptedByOrCastBarID)
            if CastStopEvents[event] then
                if event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
                    self.stoppedCast = true
                    if interruptedByOrCastBarID ~= nil then
                        self.wasKicked = true
                    end
                end
            elseif CastStartEvents[event] then
                self.wasKicked = nil
                self.stoppedCast = nil
            end

            if recolorCastbars or self.textureChangedNeedsColor then
                if self.stoppedCast then
                    if self.textureChangedNeedsColor then
                        self:SetStatusBarColor(1, 0, 0, 1)
                    else
                        playerCastBarTexture:SetDesaturated(false)
                        self:SetStatusBarColor(1, 1, 1, 1)
                    end
                    return
                end

                local notInterruptible
                local unitToken = self.unit
                if unitToken then
                    local _
                    if self.casting then
                        self.lastCastType = "cast"
                        _, _, _, _, _, self.isTradeskillCast, _, notInterruptible = UnitCastingInfo(unitToken)
                    elseif self.channeling then
                        self.lastCastType = "channel"
                        _, _, _, _, _, self.isTradeskillCast, notInterruptible = UnitChannelInfo(unitToken)
                    end
                end
                playerCastBarTexture:SetDesaturated(true)

                if self.isTradeskillCast then
                    self:SetStatusBarColor(unpack(castbarColors.crafting))
                elseif self.casting then
                    if castbarColors.colorStandard and notInterruptible ~= nil then
                        playerCastBarTexture:SetVertexColorFromBoolean(
                            notInterruptible,
                            castbarColors.colorUninterruptable,
                            castbarColors.colorStandard
                        )
                    else
                        self:SetStatusBarColor(unpack(castbarColors.standard))
                    end
                elseif self.channeling then
                    if castbarColors.colorChannel and notInterruptible ~= nil then
                        playerCastBarTexture:SetVertexColorFromBoolean(
                            notInterruptible,
                            castbarColors.colorUninterruptable,
                            castbarColors.colorChannel
                        )
                    else
                        self:SetStatusBarColor(unpack(castbarColors.channel))
                    end
                else
                    self:SetStatusBarColor(unpack(castbarColors.standard))
                end
            end
        end)
        TargetFrameSpellBar:HookScript("OnEvent", CastbarColorOnEvent)
        FocusFrameSpellBar:HookScript("OnEvent", CastbarColorOnEvent)
    end

    if not BBF.CastbarFinishAnimHooked and not BetterBlizzFramesDB.disableCastbarTweaks then
        BBF.CastbarFinishAnimHooked = true
        for _, castBar in ipairs({ PlayerCastingBarFrame, TargetFrameSpellBar, FocusFrameSpellBar, PetCastingBarFrame }) do
            hooksecurefunc(castBar, "PlayFinishAnim", CastbarFinishAnimColor)
        end
    end
end

local UnitCastTest = {
    bars = {
        { hideKey = "hidePlayerCastbar", unit = "player" },
        { hideKey = "hideTargetCastbar", unit = "target" },
        { hideKey = "hideFocusCastbar", unit = "focus" },
    },
    casts = {
        cast = { spell = 116, name = "Frostbolt", atlas = "UI-CastingBar-Filling-Standard" },
        nonInt = { spell = 64382, name = "Shattering Throw", icon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\ability_warrior_shatteringthrow.png", atlas = "UI-CastingBar-Uninterruptable" },
        channel = { spell = 115175, name = "Soothing Mist", atlas = "UI-CastingBar-Filling-Channel" },
    },
    defaults = { cast = { 1, 0.7, 0, 1 }, channel = { 0, 1, 0, 1 }, nonInt = { 0.7, 0.7, 0.7, 1 } },
    cycle = { "cast", "channel", "nonInt" },
    duration = 2,
    steps = 50,
}

function UnitCastTest.Frame(entry)
    if entry.unit == "player" then return PlayerCastingBarFrame end
    if entry.unit == "target" then return TargetFrameSpellBar end
    return FocusFrameSpellBar
end

function UnitCastTest.Active(entry, bar)
    local db = BetterBlizzFramesDB
    if not BBF.castbarTestMode or db[entry.hideKey] or bar.isInEditMode or BarHasCast(bar) then return false end
    if entry.unit == "player" then
        return GameRulesUtil.ShouldShowPlayerCastBar()
    end
    return UnitExists(entry.unit)
end

function UnitCastTest.Color(bar, kind, nonInt)
    local colors = castbarColors
    local defaults = UnitCastTest.defaults
    local notReady = colors.interruptNotReady or defaults.nonInt
    local texture = bar:GetStatusBarTexture()
    local kickNotReady = castBarRecolorInterrupt and BBF.interruptReady == false and bar ~= PlayerCastingBarFrame
        and UnitCanAttack("player", bar == TargetFrameSpellBar and "target" or "focus")
    local color
    if colors.enabled then
        texture:SetDesaturated(true)
        if kickNotReady then
            color = nonInt and colors.uninterruptable or notReady
        elseif nonInt then
            color = colors.uninterruptable
        elseif kind == "channel" then
            color = colors.channel
        else
            color = colors.standard
        end
    elseif bar.textureChangedNeedsColor or customCastbarTexture then
        if kickNotReady then
            color = nonInt and defaults.nonInt or notReady
        else
            color = defaults[kind]
        end
    elseif kickNotReady then
        texture:SetDesaturated(true)
        color = nonInt and defaults.nonInt or notReady
    else
        texture:SetDesaturated(false)
    end
    bar:SetStatusBarColor(unpack(color or { 1, 1, 1, 1 }))
end

function UnitCastTest.TargetText(bar, spellName)
    local db = BetterBlizzFramesDB
    local isPlayerBar = bar == PlayerCastingBarFrame
    local enabled = db.castBarTargetText and not isPlayerBar
        and not TargetTextHiddenForUnit(bar == TargetFrameSpellBar and "target" or "focus")
    local name = enabled and GetColoredTargetString(GetUnitName("player"), UnitClassBase("player"))
    if db[OutsideKey(bar)] then
        if name or bar.bbfTargetText then
            GetOutsideTargetText(bar):SetText(name or "")
        end
        return spellName
    end
    return name and (spellName .. ": " .. name) or spellName
end

function UnitCastTest.StartCast(bar, kind)
    local info = UnitCastTest.casts[kind]
    local nonInt = kind == "nonInt"
    if bar.textureChangedNeedsColor or customCastbarTexture then
        bar:SetStatusBarTexture(classicCastbarTexture)
    else
        bar:SetStatusBarTexture(info.atlas)
    end
    if bar.bbfApplyClassicStyle then
        bar.bbfApplyClassicStyle(bar, nonInt)
    end
    UnitCastTest.Color(bar, kind, nonInt)
    BBF.UpdateKickSoon(bar)
    BBF.UpdateNonInterruptibleTexture(bar, nonInt)
    bar.BorderShield:SetShown(nonInt and bar.showShield or false)
    local spellName = C_Spell.GetSpellName(info.spell) or info.name
    bar.Text:SetText(UnitCastTest.TargetText(bar, spellName))
    bar.Icon:SetTexture(info.icon or C_Spell.GetSpellTexture(info.spell))
end

function UnitCastTest.Timer(bar, remaining)
    local key = CastBarTimerKey(bar)
    if not BetterBlizzFramesDB[key] then
        if bar.bbfTestTimer then bar.bbfTestTimer:Hide() end
        return
    end
    if not bar.bbfTestTimer then
        bar.bbfTestTimer = bar:CreateFontString(nil, "OVERLAY")
    end
    StyleCastBarTimer(bar, key, bar.bbfTestTimer)
    bar.bbfTestTimer:SetFormattedText("%.1f", remaining)
    bar.bbfTestTimer:Show()
end

function UnitCastTest.Clear(bar)
    if bar.bbfTestTimer then bar.bbfTestTimer:Hide() end
    if bar.bbfTargetText then bar.bbfTargetText:SetText("") end
    bar.bbfTestKind = nil
    bar.bbfTestCycle = nil
    if not BarHasCast(bar) then
        BBF.UpdateNonInterruptibleTexture(bar)
        bar:Hide()
    end
end

local FINISH_ANIMS = { "StandardFinish", "CraftingFinish", "ChannelFinish", "FlashAnim", "FlashLoopingAnim", "FadeOutAnim", "HoldFadeOutAnim" }

function UnitCastTest.StopFinishAnims(bar)
    for _, key in ipairs(FINISH_ANIMS) do
        local anim = bar[key]
        if anim and anim:IsPlaying() then
            anim:Stop()
        end
    end
end

function UnitCastTest.Tick()
    local step = 100 / (UnitCastTest.duration * UnitCastTest.steps)
    for _, entry in ipairs(UnitCastTest.bars) do
        local bar = UnitCastTest.Frame(entry)
        if UnitCastTest.Active(entry, bar) then
            local value = (bar.bbfTestValue or 100) + (bar.bbfTestKind == "channel" and -step or step)
            if not bar.bbfTestKind or value >= 100 or value <= 0 then
                bar.bbfTestCycle = (bar.bbfTestCycle or 0) % #UnitCastTest.cycle + 1
                local kind = UnitCastTest.cycle[bar.bbfTestCycle]
                bar.bbfTestKind = kind
                value = kind == "channel" and 100 or 0
                UnitCastTest.StartCast(bar, kind)
            end
            bar.bbfTestValue = value
            bar:Show()
            bar:SetAlpha(1)
            UnitCastTest.StopFinishAnims(bar)
            if bar.Flash then
                bar.Flash:Hide()
            end
            bar:SetMinMaxValues(0, 100)
            bar:SetValue(value)
            bar.Spark:SetPoint("CENTER", bar:GetStatusBarTexture(), "RIGHT", 0, bar.Spark.offsetY or 0)
            bar.Spark:Show()
            local left = bar.bbfTestKind == "channel" and value or (100 - value)
            UnitCastTest.Timer(bar, UnitCastTest.duration * left / 100)
        elseif bar.bbfTestKind then
            UnitCastTest.Clear(bar)
        end
    end
end

function BBF.UnitCastbarTestMode()
    local any = BBF.castbarTestMode
    if any and not UnitCastTest.ticker then
        UnitCastTest.ticker = C_Timer.NewTicker(1 / UnitCastTest.steps, UnitCastTest.Tick)
    elseif not any and UnitCastTest.ticker then
        UnitCastTest.ticker:Cancel()
        UnitCastTest.ticker = nil
    end
    for _, entry in ipairs(UnitCastTest.bars) do
        local bar = UnitCastTest.Frame(entry)
        if not BBF.castbarTestMode and bar.bbfTestKind then
            UnitCastTest.Clear(bar)
        end
    end
end

function BBF.ToggleAllCastbarTests()
    BBF.castbarTestMode = not BBF.castbarTestMode
    BBF.partyCastBarTestMode()
    BBF.petCastBarTestMode()
    BBF.UnitCastbarTestMode()
end
