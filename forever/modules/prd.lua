local LSM = LibStub("LibSharedMedia-3.0")

local fancyPRDTokenAtlasMap = {
    ["LUNAR_POWER"] = "Unit_Druid_AstralPower_Fill",
    ["FURY"]        = "Unit_DemonHunter_Fury_Fill",
    ["PAIN"]        = "Unit_DemonHunter_Fury_Fill",
    ["MAELSTROM"]   = "Unit_Shaman_Maelstrom_Fill",
    ["INSANITY"]    = "Unit_Priest_Insanity_Fill",
}

local fancyPRDAltBarClassAtlasMap = {
    ["EVOKER"] = "Unit_Evoker_EbonMight_Fill",
}

local monkStaggerAtlasMap = {
    ["green"]  = "Unit_Monk_Stagger_Fill_Green",
    ["yellow"] = "Unit_Monk_Stagger_Fill_Yellow",
    ["red"]    = "Unit_Monk_Stagger_Fill_Red",
}

function BBF.HidePersonalManabarFX()
    if BetterBlizzFramesDB.hidePersonalManaFX then
        if PersonalResourceDisplayFrame then
            PersonalResourceDisplayFrame.PowerBar.FullPowerFrame:SetParent(BBF.hiddenFrame)
            PersonalResourceDisplayFrame.PowerBar.FeedbackFrame:SetParent(BBF.hiddenFrame)
        end
    end
end

local function ApplyPRDBarMask(bar, container)
    if not bar or bar:IsForbidden() then return end
    if not bar.bbfPRDMask then
        bar.bbfPRDMask = bar:CreateMaskTexture()
    end
    local mask = bar.bbfPRDMask
    mask:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\masks\\midnightNpMask.png")
    mask:ClearAllPoints()
    mask:SetPoint("TOPLEFT", container, "TOPLEFT", -0.5, 1)
    mask:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 0.5, -1)
    mask:Show()
    bar:GetStatusBarTexture():AddMaskTexture(mask)
end
BBF.ApplyPRDBarMask = ApplyPRDBarMask

local function PRDLegacyLook()
    return BetterBlizzFramesDB.prdLegacyLook or (BetterBlizzPlatesDB and BetterBlizzPlatesDB.prdLegacyLook)
end

local function ApplyPRDMasks()
    local db = BetterBlizzFramesDB
    local prd = PersonalResourceDisplayFrame
    local healthBar = prd.HealthBarsContainer.healthBar

    if PRDLegacyLook() then
        for _, bar in ipairs({ healthBar, prd.PowerBar, prd.AlternatePowerBar }) do
            if bar.bbfPRDMask then
                bar.bbfPRDMask:Hide()
            end
        end
        return
    end

    local hpTextureActive   = db.changePrdTextures and db.useCustomTextureForSelf
    local manaTextureActive = db.changePrdTextures and db.useCustomTextureForSelfMana

    if hpTextureActive then
        ApplyPRDBarMask(healthBar, prd.HealthBarsContainer)
        if healthBar.totalAbsorb and not healthBar.totalAbsorb:IsForbidden() then
            if not healthBar.totalAbsorb.bbfPRDMasked then
                ApplyPRDBarMask(healthBar, prd.HealthBarsContainer)
                healthBar.totalAbsorb:AddMaskTexture(healthBar.bbfPRDMask)
                healthBar.totalAbsorb.bbfPRDMasked = true
            end
        end
    else
        if healthBar.bbfPRDMask then
            healthBar.bbfPRDMask:Hide()
        end
    end

    if manaTextureActive then
        ApplyPRDBarMask(prd.PowerBar, prd.PowerBar)
        if prd.AlternatePowerBar and prd.AlternatePowerBar:IsShown() then
            ApplyPRDBarMask(prd.AlternatePowerBar, prd.AlternatePowerBar)
        end
    else
        if prd.PowerBar.bbfPRDMask then
            prd.PowerBar.bbfPRDMask:Hide()
        end
        if prd.AlternatePowerBar and prd.AlternatePowerBar.bbfPRDMask then
            prd.AlternatePowerBar.bbfPRDMask:Hide()
        end
    end
end

local function applyExtraBarTexture(tex, setting)
    if not tex then return end
    if not tex.bbfTextureHooked then
        tex.bbfTextureHooked = true
        hooksecurefunc(tex, "SetTexture", function(self)
            if self.changingTexture then return end
            if self.bbfTexture then
                self.changingTexture = true
                self:SetTexture(self.bbfTexture)
                self.changingTexture = false
            end
        end)
    end
    tex.bbfTexture = setting
    tex.changingTexture = true
    tex:SetTexture(setting)
    tex.changingTexture = false
end

local function textureExtraBars(frame, setting)
    local extraBars = BetterBlizzFramesDB.useCustomTextureForExtraBars
    if extraBars then
        applyExtraBarTexture(frame.otherHealPrediction, setting)
        applyExtraBarTexture(frame.myHealPrediction, setting)
        applyExtraBarTexture(frame.totalAbsorb, setting)
        applyExtraBarTexture(frame.ManaCostPredictionBar, setting)
        if frame.FeedbackFrame then
            applyExtraBarTexture(frame.FeedbackFrame.BarTexture, setting)
            applyExtraBarTexture(frame.FeedbackFrame.GainGlowTexture, setting)
            applyExtraBarTexture(frame.FeedbackFrame.LossGlowTexture, setting)
        end
        applyExtraBarTexture(frame.myHealAbsorb, setting)
        -- applyExtraBarTexture(frame.totalAbsorbOverlay, setting)
    end
end

function BBF.TexturePRD()
    local customTextureSelf = LSM:Fetch(LSM.MediaType.STATUSBAR, BetterBlizzFramesDB.customTextureSelf)
    local customTextureSelfMana = LSM:Fetch(LSM.MediaType.STATUSBAR, BetterBlizzFramesDB.customTextureSelfMana)

    local frame = PersonalResourceDisplayFrame
    if not frame then return end
    if BetterBlizzFramesDB.changePrdTextures and BetterBlizzFramesDB.useCustomTextureForSelf then
        frame.changedPrdHealthTexture = true
        frame.HealthBarsContainer.healthBar:SetStatusBarTexture(customTextureSelf)
        textureExtraBars(frame.HealthBarsContainer.healthBar, customTextureSelf)
    elseif frame.changedPrdHealthTexture then
        frame.HealthBarsContainer.healthBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
        textureExtraBars(frame.HealthBarsContainer.healthBar, "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
        frame.changedPrdHealthTexture = nil
    end
    if BetterBlizzFramesDB.changePrdTextures and BetterBlizzFramesDB.useCustomTextureForSelfMana then
        frame.changedPrdManaTexture = true
        frame.PowerBar:SetStatusBarTexture(customTextureSelfMana)
        frame.AlternatePowerBar:SetStatusBarTexture(customTextureSelfMana)
        textureExtraBars(frame.PowerBar, customTextureSelfMana)
        textureExtraBars(frame.AlternatePowerBar, customTextureSelfMana)
    elseif frame.changedPrdManaTexture then
        frame.PowerBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
        textureExtraBars(frame.PowerBar, "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
        frame.AlternatePowerBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
        textureExtraBars(frame.AlternatePowerBar, "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
        frame.changedPrdManaTexture = nil
    end

    ApplyPRDMasks()

    -- fix borders
    local borderContainers = {
        PersonalResourceDisplayFrame.HealthBarsContainer.border,
        PersonalResourceDisplayFrame.PowerBar.Border,
        PersonalResourceDisplayFrame.AlternatePowerBar.Border,
    }

    for _, borderContainer in ipairs(borderContainers) do
        if borderContainer then
            for _, child in ipairs({borderContainer:GetChildren()}) do
                child:SetIgnoreParentAlpha(true)
            end
            for _, region in ipairs({borderContainer:GetRegions()}) do
                region:SetIgnoreParentAlpha(true)
            end
        end
    end
    BBF.FancyPRDAltTexture()
end

function BBF.FancyPRDAltTexture()
    if BBF.fancyPRDAltTextureRunning then return end
    local prd = PersonalResourceDisplayFrame

    BBF.fancyPRDAltTextureRunning = true

    local db = BetterBlizzFramesDB
    local powerBar = prd.PowerBar
    local altPowerBar = prd.AlternatePowerBar
    local playerClass = UnitClassBase("player")

    if not BBF.fancyPRDColorHooked then
        hooksecurefunc(powerBar, "SetStatusBarColor", function(self, r, g, b, a)
            if self.coloredBarTexture and not self.bbfSettingBarColor then
                self.bbfSettingBarColor = true
                self:SetStatusBarColor(1, 1, 1)
                self.bbfSettingBarColor = nil
            end
        end)
        hooksecurefunc(altPowerBar, "SetStatusBarColor", function(self, r, g, b, a)
            if self.coloredBarTexture and not self.bbfSettingBarColor then
                self.bbfSettingBarColor = true
                self:SetStatusBarColor(1, 1, 1)
                self.bbfSettingBarColor = nil
            end
        end)
        BBF.fancyPRDColorHooked = true
    end

    if not BBF.fancyPRDPowerBarHooked then
        hooksecurefunc(PersonalResourceDisplayFrame, "UpdatePowerBar", function()
            BBF.FancyPRDAltTexture()
        end)
        hooksecurefunc(PersonalResourceDisplayFrame, "UpdateAlternatePowerBar", function()
            BBF.FancyPRDAltTexture()
        end)
        if playerClass == "MONK" and MonkStaggerBar then
            hooksecurefunc(MonkStaggerBar, "SetStatusBarTexture", function()
                BBF.FancyPRDAltTexture()
            end)
        end
        BBF.fancyPRDPowerBarHooked = true
    end

    local _, powerToken = UnitPowerType("player")
    local atlas    = db.fancyPrdAltTexture and powerToken and fancyPRDTokenAtlasMap[powerToken]
    local altAtlas
    if db.fancyPrdAltTexture then
        if playerClass == "MONK" then
            local staggerKey = altPowerBar.staggerStateKey
            if staggerKey then
                altAtlas = monkStaggerAtlasMap[staggerKey]
            end
        else
            altAtlas = fancyPRDAltBarClassAtlasMap[playerClass]
        end
    end
    local customTextureActive = db.changePrdTextures and db.useCustomTextureForSelfMana

    -- PowerBar
    if not atlas then
        if powerBar.coloredBarTexture then
            powerBar.coloredBarTexture = nil
            if customTextureActive then
                BBF.TexturePRD()
            elseif PRDLegacyLook() then
                powerBar:SetStatusBarTexture(137014)
            else
                powerBar:SetStatusBarTexture("UI-HUD-CoolDownManager-Bar")
            end
            local pt, ptok, altR, altG, altB = UnitPowerType("player")
            local info = PowerBarColor[ptok] or PowerBarColor[pt]
            if info then
                powerBar:SetStatusBarColor(info.r, info.g, info.b)
            elseif altR then
                powerBar:SetStatusBarColor(altR, altG, altB)
            end
        end
    else
        powerBar:SetStatusBarTexture(atlas)
        powerBar.coloredBarTexture = true
        powerBar:SetStatusBarColor(1, 1, 1)
        if powerBar.FeedbackFrame and powerBar.FeedbackFrame.BarTexture then
            powerBar.FeedbackFrame.BarTexture:SetAtlas(atlas)
        end
        if not PRDLegacyLook() then
            BBF.ApplyPRDBarMask(powerBar, powerBar)
        end
    end

    -- AltPowerBar, Ebon Might and Stagger shows here, but Mealstrom and Insanity for example shows on PowerBar
    if not altAtlas then
        if altPowerBar.coloredBarTexture then
            altPowerBar.coloredBarTexture = nil
            if altPowerBar.bbfOrigBarTextureAtlas then
                altPowerBar.barTextureAtlas = altPowerBar.bbfOrigBarTextureAtlas
                altPowerBar:SetStatusBarTexture(altPowerBar.bbfOrigBarTextureAtlas)
                altPowerBar.bbfOrigBarTextureAtlas = nil
            end
        end
    else
        if not altPowerBar.bbfOrigBarTextureAtlas and altPowerBar.barTextureAtlas then
            altPowerBar.bbfOrigBarTextureAtlas = altPowerBar.barTextureAtlas
        end
        altPowerBar:SetStatusBarTexture(altAtlas)
        altPowerBar.barTextureAtlas = altAtlas
        altPowerBar.coloredBarTexture = true
        altPowerBar:SetStatusBarColor(1, 1, 1)
        if not PRDLegacyLook() and altPowerBar:IsShown() then
            BBF.ApplyPRDBarMask(altPowerBar, altPowerBar)
        end
    end

    BBF.fancyPRDAltTextureRunning = nil
end

function BBF.LegacyPRDLook()
    local prd = PersonalResourceDisplayFrame
    local hpBar = prd.HealthBarsContainer.healthBar
    local powerBar = prd.PowerBar
    local altPowerBar = prd.AlternatePowerBar

    if not BetterBlizzFramesDB.prdLegacyLook then
        if BBF.LegacyPRDLookEnabled then
            BBF.LegacyPRDLookEnabled = false
            if prd.bbfBorderContainer then
                prd.bbfBorderContainer:Hide()
            end
            for _, frame in ipairs({ hpBar, powerBar, altPowerBar }) do
                for _, region in ipairs({ frame:GetRegions() }) do
                    if region.blizzBgBorderTexture then
                        region:SetAtlas("UI-HUD-CoolDownManager-Bar-BG")
                    end
                end
                local customTextureActive
                local db = BetterBlizzFramesDB
                if frame == hpBar then
                    customTextureActive = db.changePrdTextures and db.useCustomTextureForSelf
                else
                    customTextureActive = db.changePrdTextures and db.useCustomTextureForSelfMana
                end
                if not customTextureActive then
                    frame:SetStatusBarTexture("UI-HUD-CoolDownManager-Bar")
                end
                if frame.bbfPRDBarBg then
                    frame.bbfPRDBarBg:Hide()
                end
            end
            prd:UpdatePowerBarAnchor()
            prd:UpdateAdditionalBarAnchors()
            ApplyPRDMasks()
        end
        BBF.FancyPRDAltTexture()
        return
    end

    local db = BetterBlizzFramesDB
    local prdBars = { hpBar, powerBar, altPowerBar }

    for _, frame in ipairs(prdBars) do
        for _, region in ipairs({ frame:GetRegions() }) do
            if region:GetObjectType() == "Texture" and region:GetAtlas() == "UI-HUD-CoolDownManager-Bar-BG" then
                region.blizzBgBorderTexture = true
                region:SetTexture(nil)
            end
        end
        if frame.bbfPRDMask then
            frame.bbfPRDMask:Hide()
        end
        local customTextureActive
        if frame == hpBar then
            customTextureActive = db.changePrdTextures and db.useCustomTextureForSelf
        else
            customTextureActive = db.changePrdTextures and db.useCustomTextureForSelfMana
        end
        if not customTextureActive then
            frame:SetStatusBarTexture(137014)
        end
        if not frame.bbfPRDBarBg then
            local bg = frame:CreateTexture(nil, "BACKGROUND", nil, -1)
            bg:SetAllPoints(frame)
            frame.bbfPRDBarBg = bg
        end
        if db.changeNpHpBgColor and db.npBgColorRGB then
            local r, g, b = unpack(db.npBgColorRGB)
            frame.bbfPRDBarBg:SetColorTexture(r, g, b, 0.4)
        else
            frame.bbfPRDBarBg:SetColorTexture(0, 0, 0, 0.4)
        end
        frame.bbfPRDBarBg:Show()
    end

    if not prd.bbfBorderContainer then
        local c = CreateFrame("Frame", nil, prd)
        c:SetAllPoints(prd)
        c:SetFrameStrata("MEDIUM")
        c:SetFrameLevel(500)
        prd.bbfBorderContainer = c
    end
    prd.bbfBorderContainer:Show()

    local bc = prd.bbfBorderContainer

    local function MakePRDTex()
        local t = bc:CreateTexture(nil, "OVERLAY", nil, 7)
        t:SetColorTexture(0, 0, 0, 1)
        t:SetIgnoreParentScale(true)
        t:SetIgnoreParentAlpha(true)
        return t
    end

    if not prd.bbfBorderTop then
        prd.bbfBorderTop    = MakePRDTex()
        prd.bbfBorderBottom = MakePRDTex()
        prd.bbfBorderLeft   = MakePRDTex()
        prd.bbfBorderRight  = MakePRDTex()
        prd.bbfSplitLine1   = MakePRDTex()
        prd.bbfSplitLine2   = MakePRDTex()
    end

    local function UpdatePRDBorderLayout()
        local db = BetterBlizzFramesDB
        local th = (db.changeNameplateBorderSize and db.nameplatePersonalBorderSize) or 1
        local px = PixelUtil.GetPixelToUIUnitFactor()
        th = math.max(1, math.floor(th / px + 0.5)) * px
        local hpShown    = prd.HealthBarsContainer:IsShown()
        local powerShown = powerBar:IsShown()
        local altShown   = altPowerBar:IsShown()

        if not hpShown and not powerShown and not altShown then
            prd.bbfBorderContainer:Hide()
            prd.bbfBorderTop:Hide()
            prd.bbfBorderBottom:Hide()
            prd.bbfBorderLeft:Hide()
            prd.bbfBorderRight:Hide()
            prd.bbfSplitLine1:Hide()
            prd.bbfSplitLine2:Hide()
            return
        end

        prd.bbfBorderContainer:Show()

        local topBar  = hpShown    and hpBar    or (powerShown and powerBar or altPowerBar)
        local lastBar = altShown   and altPowerBar or (powerShown and powerBar or hpBar)

        local bTop = prd.bbfBorderTop
        bTop:ClearAllPoints()
        bTop:SetPoint("TOPLEFT",  topBar, "TOPLEFT",  -th, th)
        bTop:SetPoint("TOPRIGHT", topBar, "TOPRIGHT",  th - px, th)
        bTop:SetHeight(th)
        bTop:Show()

        local bBot = prd.bbfBorderBottom
        bBot:ClearAllPoints()
        bBot:SetPoint("BOTTOMLEFT",  lastBar, "BOTTOMLEFT",  -th, -th)
        bBot:SetPoint("BOTTOMRIGHT", lastBar, "BOTTOMRIGHT",  th - px, -th)
        bBot:SetHeight(th)
        bBot:Show()

        local bLeft = prd.bbfBorderLeft
        bLeft:ClearAllPoints()
        bLeft:SetPoint("TOPLEFT",    topBar,  "TOPLEFT",    -th,  th)
        bLeft:SetPoint("BOTTOMLEFT", lastBar, "BOTTOMLEFT", -th, -th)
        bLeft:SetWidth(th)
        bLeft:Show()

        local bRight = prd.bbfBorderRight
        bRight:ClearAllPoints()
        bRight:SetPoint("TOPRIGHT",    topBar,  "TOPRIGHT",    th - px,  th)
        bRight:SetPoint("BOTTOMRIGHT", lastBar, "BOTTOMRIGHT", th - px, -th)
        bRight:SetWidth(th)
        bRight:Show()

        if db.prdSplitLines then
            local sl1 = prd.bbfSplitLine1
            if hpShown and powerShown then
                sl1:ClearAllPoints()
                sl1:SetPoint("BOTTOMLEFT",  hpBar, "BOTTOMLEFT",  -th, 0)
                sl1:SetPoint("BOTTOMRIGHT", hpBar, "BOTTOMRIGHT",  th - px, 0)
                sl1:SetHeight(th)
                sl1:Show()
            else
                sl1:Hide()
            end

            local sl2 = prd.bbfSplitLine2
            if altShown and powerShown then
                sl2:ClearAllPoints()
                sl2:SetPoint("BOTTOMLEFT",  powerBar, "BOTTOMLEFT",  -th, 0)
                sl2:SetPoint("BOTTOMRIGHT", powerBar, "BOTTOMRIGHT",  th - px, 0)
                sl2:SetHeight(th)
                sl2:Show()
            else
                sl2:Hide()
            end
        else
            prd.bbfSplitLine1:Hide()
            prd.bbfSplitLine2:Hide()
        end
    end

    prd.bbfUpdateBorderLayout = UpdatePRDBorderLayout

    if BBF.LegacyPRDLookEnabled then
        UpdatePRDBorderLayout()
        BBF.FancyPRDAltTexture()
        return
    end

    BBF.LegacyPRDLookEnabled = true

    local scaleWatcher = CreateFrame("Frame")
    scaleWatcher:RegisterEvent("UI_SCALE_CHANGED")
    scaleWatcher:RegisterEvent("DISPLAY_SIZE_CHANGED")
    scaleWatcher:SetScript("OnEvent", function()
        if BBF.LegacyPRDLookEnabled then
            prd.bbfUpdateBorderLayout()
        end
    end)

    local function TweakPowerBarAnchor(self)
        if not BBF.LegacyPRDLookEnabled then return end
        self.PowerBar:ClearAllPoints()
        if self.hideHealth then
            self.PowerBar:SetPoint("TOP", self, "TOP", 0, 0)
        else
            self.PowerBar:SetPoint("TOP", self.HealthBarsContainer, "BOTTOM", 0, 0)
        end
    end

    local function TweakAdditionalBarAnchors(self)
        if not BBF.LegacyPRDLookEnabled then return end
        local alternatePowerBarShown = self.AlternatePowerBar:IsShown()
        local classFrameContainerShown = self.ClassFrameContainer:IsShown()

        if alternatePowerBarShown then
            self.AlternatePowerBar:ClearAllPoints()
            if not self.hidePower then
                self.AlternatePowerBar:SetPoint("TOP", self.PowerBar, "BOTTOM", 0, 0)
            elseif not self.hideHealth then
                self.AlternatePowerBar:SetPoint("TOP", self.HealthBarsContainer, "BOTTOM", 0, 0)
            else
                self.AlternatePowerBar:SetPoint("TOP", self, "TOP", 0, 0)
            end
        end

        if classFrameContainerShown then
            self.ClassFrameContainer:ClearAllPoints()
            if alternatePowerBarShown then
                self.ClassFrameContainer:SetPoint("TOP", self.AlternatePowerBar, "BOTTOM", 0, self.ClassFrameContainer.yOffset)
            elseif not self.hidePower then
                self.ClassFrameContainer:SetPoint("TOP", self.PowerBar, "BOTTOM", 0, self.ClassFrameContainer.yOffset)
            elseif not self.hideHealth then
                self.ClassFrameContainer:SetPoint("TOP", self.HealthBarsContainer, "BOTTOM", 0, self.ClassFrameContainer.yOffset)
            else
                self.ClassFrameContainer:SetPoint("TOP", self, "TOP", 0, self.ClassFrameContainer.yOffset)
            end
        end
        if self == PersonalResourceDisplayFrame and prd.bbfUpdateBorderLayout then
            prd.bbfUpdateBorderLayout()
        end
    end

    altPowerBar:HookScript("OnShow", function()
        C_Timer.After(0, function() -- Next frame, toggling ui is too fast
            UpdatePRDBorderLayout()
            TweakPowerBarAnchor(PersonalResourceDisplayFrame)
            TweakAdditionalBarAnchors(PersonalResourceDisplayFrame)
        end)
    end)
    altPowerBar:HookScript("OnHide", function()
        UpdatePRDBorderLayout()
        TweakPowerBarAnchor(PersonalResourceDisplayFrame)
        TweakAdditionalBarAnchors(PersonalResourceDisplayFrame)
    end)

    TweakPowerBarAnchor(PersonalResourceDisplayFrame)
    TweakAdditionalBarAnchors(PersonalResourceDisplayFrame)

    hooksecurefunc(PersonalResourceDisplayMixin, "UpdatePowerBarAnchor", TweakPowerBarAnchor)
    hooksecurefunc(PersonalResourceDisplayMixin, "UpdateAdditionalBarAnchors", TweakAdditionalBarAnchors)
    hooksecurefunc(EditModeManagerFrame, "ExitEditMode", function()
        C_Timer.After(0, function()
            UpdatePRDBorderLayout()
            TweakPowerBarAnchor(PersonalResourceDisplayFrame)
            TweakAdditionalBarAnchors(PersonalResourceDisplayFrame)
        end)
    end)
    BBF.FancyPRDAltTexture()
end

local FOREVER_COMBO_NAMEPLATE_Y = 11
local PRD_RESOURCE_LEVEL = 1000

local rogueCenterWatcher

function BBF.FixPrdRogueComboCentering()
    if UnitClassBase("player") ~= "ROGUE" then return end

    if BetterBlizzFramesDB.prdResourceAdjust then return end
    if BBP and BetterBlizzPlatesDB and not BetterBlizzPlatesDB.disablePrdMovement then return end

    local prd = PersonalResourceDisplayFrame
    if not prd then return end

    if not rogueCenterWatcher then
        rogueCenterWatcher = CreateFrame("Frame")
        rogueCenterWatcher:RegisterEvent("TRAIT_CONFIG_UPDATED")
        rogueCenterWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
        rogueCenterWatcher:RegisterUnitEvent("UNIT_MAXPOWER", "player")
        rogueCenterWatcher:SetScript("OnEvent", function()
            BBF.FixPrdRogueComboCentering()
        end)
        hooksecurefunc(prd, "SetupClassBar", BBF.FixPrdRogueComboCentering)
    end

    local classFrame = prd.classFrame
    local container = prd.ClassFrameContainer
    if not classFrame or not container or classFrame:IsForbidden() then return end

    local maxPoints = classFrame.maxUsablePoints
        or (RogueComboPointBarFrame and RogueComboPointBarFrame.maxUsablePoints)
        or 5
    local xOfs = maxPoints > 5 and (maxPoints - 5) * 10 or 0

    if classFrame.bbfComboCenterOffset == xOfs then return end
    classFrame.bbfComboCenterOffset = xOfs

    classFrame:ClearAllPoints()
    classFrame:SetPoint("CENTER", container, "CENTER", xOfs, 0)
end

local prdResourceUpdater, prdResourceHooked, prdResourceApplied, prdResourceUpdating

local function IsBlizzardClassFrame(frame)
    local prd = PersonalResourceDisplayFrame
    return prd and frame == prd.classFrame or false
end

local function PrdResourceStrata(frame)
    return IsBlizzardClassFrame(frame) and "MEDIUM" or "BACKGROUND"
end

local function RestorePrdResourceLevel(frame)
    if frame.bbfPrdBaseLevel then
        frame:SetFrameLevel(frame.bbfPrdBaseLevel)
    end
end

local function RestorePrdResourceFrame(frame, xOfs, yOfs)
    if frame.bbfPrdRestore then
        frame.bbfPrdRestore(xOfs, yOfs)
        return
    end

    local prd = PersonalResourceDisplayFrame
    local container = prd and prd.ClassFrameContainer
    if not container then return end

    local centerOfs = 0
    if UnitClassBase("player") == "ROGUE" then
        local maxPoints = frame.maxUsablePoints
            or (RogueComboPointBarFrame and RogueComboPointBarFrame.maxUsablePoints)
            or 5
        centerOfs = maxPoints > 5 and (maxPoints - 5) * 10 or 0
    end

    frame:SetParent(container)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", container, "CENTER", centerOfs + xOfs, yOfs)
end

local function GetNameplateResourceAnchor(unitFrame)
    if BBP and BBP.GetLevelSpanAnchor and BetterBlizzPlatesDB then
        return BBP.GetLevelSpanAnchor(unitFrame, "BOTTOM")
    end

    local container = unitFrame.HealthBarsContainer
    local levelFrame = unitFrame.PlayerLevelDiffFrame
    if not container or not levelFrame or levelFrame:IsForbidden() or not unitFrame.unit
        or not levelFrame.ShouldDisplay or not levelFrame:ShouldDisplay(unitFrame.unit) then
        return unitFrame.healthBar
    end

    local span = unitFrame.bbfLevelSpan
    if not span then
        span = CreateFrame("Frame", nil, unitFrame)
        unitFrame.bbfLevelSpan = span
    end
    span:ClearAllPoints()
    span:SetPoint("TOPLEFT", container, "TOPLEFT")
    span:SetPoint("BOTTOMRIGHT", levelFrame, "BOTTOMRIGHT")
    return span
end

BBF.GetPrdResourceNameplateAnchor = GetNameplateResourceAnchor

local function HasComboTargetBar()
    local class = UnitClassBase("player")
    return class == "ROGUE" or class == "DRUID"
end

function BBF.GetPrdResourceNameplate()
    local db = BetterBlizzFramesDB
    if not db.prdResourceAdjust or not db.prdResourceOnTarget then return nil end

    local nameplate = C_NamePlate.GetNamePlateForUnit("target", issecure())
    local unitFrame = nameplate and nameplate.UnitFrame
    if not unitFrame or unitFrame:IsForbidden() or not unitFrame.healthBar
        or not UnitCanAttack("player", "target") then
        return nil
    end
    return unitFrame
end

function BBF.UpdatePrdResource()
    if prdResourceUpdating then return end

    local db = BetterBlizzFramesDB
    local prd = PersonalResourceDisplayFrame
    local comboClass = HasComboTargetBar()
    if comboClass and BBF.CreateComboPointBars then
        if BBF.ComboPointTargetBar then
            BBF.UpdateComboPointTargetBar()
        elseif BBF.ComboPointTargetBarWanted() then
            BBF.CreateComboPointBars()
        end
    end

    local frame = (prd and prd.classFrame)
        or (BBP and (BBP.MaelstromBar or BBP.TipOfSpearBar))
    if not frame or frame:IsForbidden() then return end

    if not db.prdResourceAdjust then
        if prdResourceApplied then
            prdResourceApplied = false
            prdResourceUpdating = true
            frame:SetScale(1)
            frame:SetFrameStrata(PrdResourceStrata(frame))
            RestorePrdResourceLevel(frame)
            frame:SetAlpha(1)
            RestorePrdResourceFrame(frame, 0, 0)
            prdResourceUpdating = false
            if BBP and BBP.TargetResourceUpdater then
                BBP.TargetResourceUpdater()
            end
        end
        return
    end

    prdResourceApplied = true
    prdResourceUpdating = true

    local xOfs = db.prdResourceXPos or 0
    local yOfs = db.prdResourceYPos or 0
    frame:SetScale(db.prdResourceScale or 1)

    local unitFrame = not comboClass and BBF.GetPrdResourceNameplate()

    if unitFrame then
        frame:SetAlpha(1)
        frame:SetParent(UIParent)
        if frame.bbfPrdBaseLevel == nil then
            frame.bbfPrdBaseLevel = frame:GetFrameLevel()
        end
        frame:SetFrameStrata(IsBlizzardClassFrame(frame) and unitFrame:GetFrameStrata() or "BACKGROUND")
        frame:SetFrameLevel(PRD_RESOURCE_LEVEL)
        frame:ClearAllPoints()
        local comboRaise = frame.bbfForeverComboBar and FOREVER_COMBO_NAMEPLATE_Y or 0
        PixelUtil.SetPoint(frame, "BOTTOM", GetNameplateResourceAnchor(unitFrame), "TOP", xOfs, yOfs + 30 + comboRaise)
    else
        if comboClass then
            frame:SetAlpha(db.hidePrdComboPoints and 0 or 1)
        else
            frame:SetAlpha((db.prdResourceOnTarget and not db.prdResourceNoTargetOnPrd) and 0 or 1)
        end
        frame:SetFrameStrata(PrdResourceStrata(frame))
        if frame.bbfPrdBaseLevel == nil then
            frame.bbfPrdBaseLevel = frame:GetFrameLevel()
        end
        frame:SetFrameLevel(PRD_RESOURCE_LEVEL + 1)
        RestorePrdResourceFrame(frame, xOfs, yOfs)
    end

    prdResourceUpdating = false
end

function BBF.PrdResourceCaller()
    if not prdResourceHooked then
        local prd = PersonalResourceDisplayFrame
        if not prd then return end
        prdResourceHooked = true

        if prd.UpdateAdditionalBarAnchors then
            hooksecurefunc(prd, "UpdateAdditionalBarAnchors", function()
                BBF.UpdatePrdResource()
            end)
        end

        if prd.SetupClassBar then
            hooksecurefunc(prd, "SetupClassBar", function()
                BBF.UpdatePrdResource()
            end)
        end

        prdResourceUpdater = CreateFrame("Frame")
        prdResourceUpdater:RegisterEvent("PLAYER_ENTERING_WORLD")
        prdResourceUpdater:RegisterEvent("PLAYER_TARGET_CHANGED")
        prdResourceUpdater:SetScript("OnEvent", function(_, event, unit)
            if event ~= "PLAYER_ENTERING_WORLD" and event ~= "PLAYER_TARGET_CHANGED"
                and not UnitIsUnit(unit, "target") then
                return
            end
            BBF.UpdatePrdResource()
        end)
    end

    local db = BetterBlizzFramesDB
    if db.prdResourceAdjust and db.prdResourceOnTarget then
        prdResourceUpdater:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        prdResourceUpdater:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    else
        prdResourceUpdater:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
        prdResourceUpdater:UnregisterEvent("NAME_PLATE_UNIT_REMOVED")
    end

    BBF.UpdatePrdResource()
end
