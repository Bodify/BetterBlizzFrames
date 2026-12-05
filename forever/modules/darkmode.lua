local darkModeUi
local darkModeColor = 1
local tooltipDarkOn = false
local cdmBarDarkOn, cdmBarColor = false, 1
local hookedTotemBar
local partyAuraBordersStyled

local function ReapplyDarkModeColor(self)
    if not self or not self.bbfDarkColor then return end
    if self.changing or self:IsForbidden() or issecretvalue(self) then return end
    local color = self.bbfDarkColor
    self.changing = true
    if self.bbfDarkDesat ~= nil and self.SetDesaturated then
        self:SetDesaturated(self.bbfDarkDesat)
    end
    self:SetVertexColor(color, color, color)
    self.changing = false
end

local function applySettings(frame, desaturate, colorValue, hook, hookShow)
    if frame and not issecretvalue(frame) and not frame:IsForbidden() then
        if hook and frame.SetVertexColor then
            if colorValue == 1 and not desaturate then
                frame.bbfDarkColor = nil
            else
                frame.bbfDarkColor = colorValue
                frame.bbfDarkDesat = desaturate
            end
            if not frame.bbfHooked then
                frame.bbfHooked = true
                hooksecurefunc(frame, "SetVertexColor", ReapplyDarkModeColor)
            end
        end

        if desaturate ~= nil and frame.SetDesaturated then
            frame:SetDesaturated(desaturate)
        end

        if frame.SetVertexColor then
            frame:SetVertexColor(colorValue, colorValue, colorValue)
        end
    end
end

local function applyMinimapSettings(frame, desaturate, colorValue)
    if not frame then return end
    if desaturate then
        frame.bbfMinimapDark = true
    elseif not frame.bbfMinimapDark then
        return
    else
        frame.bbfMinimapDark = nil
    end
    applySettings(frame, desaturate, colorValue)
end


local function ApplyDarkElite(frame)
    local texture = frame.TargetFrameContainer.BossPortraitFrameTexture
    if not texture or texture:IsForbidden() then return end
    local db = BetterBlizzFramesDB
    if db.darkModeUi and db.darkModeEliteTexture then
        texture.bbfDarkElite = true
        applySettings(texture, db.darkModeEliteTextureDesaturated or false, BBF.DarkModeEliteValue())
    elseif texture.bbfDarkElite then
        texture.bbfDarkElite = nil
        texture:SetDesaturated(frame.unit and BBF.GetSelfEliteClassification(frame.unit) == "rareelite" or false)
        texture:SetVertexColor(1, 1, 1)
    if BBF.UpdateBossDragonBronze then BBF.UpdateBossDragonBronze(frame) end
    end
end

local function applyUnitFrameArt(frame, on, colorValue)
    if not frame or issecretvalue(frame) then return end
    if on then
        frame.bbfUnitDark = true
        applySettings(frame, true, colorValue)
    elseif frame.bbfUnitDark then
        frame.bbfUnitDark = nil
        applySettings(frame, false, 1)
    end
end

local function applyTextBorder(textBorder, desaturate, colorValue, alpha)
    if not textBorder or issecretvalue(textBorder) or textBorder:IsForbidden() then return end
    applySettings(textBorder, desaturate, colorValue)
    if textBorder:GetAlpha() ~= 0 then
        textBorder:SetAlpha(alpha)
    end
end

function BBF.DarkModeNameplateResources()
    if BetterBlizzPlatesDB and BetterBlizzPlatesDB.darkModeNameplateResource then return end

    local blizzardClassFrame = PersonalResourceDisplayFrame and PersonalResourceDisplayFrame.classFrame
    for _, prdClassFrame in ipairs({ blizzardClassFrame or false, BBF.ComboPointTargetBar or false }) do
        if prdClassFrame and not prdClassFrame:IsForbidden() then
            BBF.DarkModeNameplateResourceFrame(prdClassFrame)
        end
    end
end

function BBF.DarkModeNameplateResourceFrame(prdClassFrame)
    local on = (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeNameplateResource) and true or false
    local desaturate = on
    local base = on and BetterBlizzFramesDB.darkModeColor or 1
    local druid = on and (base + 0.2) or 1
    local druidActive = on and (base + 0.1) or 1
    local mage = on and (base + 0.15) or 1
    local monk = on and (base + 0.1) or 1
    local rogue = on and (base + 0.45) or 1
    local rogueActive = on and (base + 0.3) or 1

    local playerClass = UnitClassBase("player")

    if playerClass == "DEATHKNIGHT" then
        for i = 1, 6 do
            local rune = prdClassFrame["Rune" .. i]
            if rune then
                applySettings(rune.BG_Active, desaturate, base)
                applySettings(rune.BG_Inactive, desaturate, base)
            end
        end
    elseif playerClass == "WARLOCK" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            applySettings(v.Background, desaturate, base)
        end
    elseif playerClass == "DRUID" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            applySettings(v.BG_Inactive, desaturate, druid)
            applySettings(v.BG_Active, desaturate, druidActive)
            applySettings(v.BGInactive, desaturate, rogue)
            applySettings(v.BGActive, desaturate, rogueActive)
        end
    elseif playerClass == "SHAMAN" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            applySettings(v.BGInactive, desaturate, rogue)
            applySettings(v.BGActive, desaturate, rogueActive)
            applySettings(v.ChargedFrameActive, desaturate, rogueActive)
        end
    elseif playerClass == "HUNTER" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            applySettings(v.BGInactive, desaturate, rogue)
            applySettings(v.BGActive, desaturate, rogueActive)
        end
    elseif playerClass == "MAGE" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            applySettings(v.ArcaneBG, desaturate, mage)
        end
    elseif playerClass == "MONK" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            applySettings(v.Chi_BG, desaturate, monk)
            applySettings(v.Chi_BG_Active, desaturate, monk)
        end
    elseif playerClass == "ROGUE" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            applySettings(v.BGInactive, desaturate, rogue)
            applySettings(v.BGActive, desaturate, rogueActive)
        end
    elseif playerClass == "PALADIN" then
        applySettings(prdClassFrame.Background, desaturate, base)
        applySettings(prdClassFrame.ActiveTexture, desaturate, base)
    elseif playerClass == "EVOKER" then
        for _, v in pairs({prdClassFrame:GetChildren()}) do
            if v.EssenceFillDone then
                applySettings(v.EssenceFillDone.CircBG, desaturate, monk)
                applySettings(v.EssenceFillDone.CircBGActive, desaturate, base)
                applySettings(v.EssenceFillDone.RimGlow, desaturate, monk)
            end
            if v.EssenceFilling then
                applySettings(v.EssenceFilling.EssenceBG, desaturate, base)
            end
            if v.EssenceEmpty then
                applySettings(v.EssenceEmpty.EssenceBG, desaturate, base)
            end
            if v.EssenceDepleting then
                applySettings(v.EssenceDepleting.EssenceBG, desaturate, base)
                applySettings(v.EssenceDepleting.CircBGActive, desaturate, base)
                applySettings(v.EssenceDepleting.RimGlow, desaturate, monk)
            end
        end
    end
end

local prdBarBgAtlas = "UI-HUD-CoolDownManager-Bar-BG"

local function GetPrdBarBgBorder(bar)
    if bar.bbfPrdBgBorder then return bar.bbfPrdBgBorder end
    for _, region in ipairs({bar:GetRegions()}) do
        if region:GetObjectType() == "Texture" and (region.blizzBgBorderTexture or region:GetAtlas() == prdBarBgAtlas) then
            bar.bbfPrdBgBorder = region
            return region
        end
    end
end

function BBF.DarkModePRDBarBorders()
    local prd = PersonalResourceDisplayFrame
    local on = BetterBlizzFramesDB.darkModeUi and true or false
    local base = on and BetterBlizzFramesDB.darkModeColor or 1

    local healthBars = prd.HealthBarsContainer
    for _, bar in pairs({
        healthBars and healthBars.healthBar,
        prd.PowerBar,
        prd.AlternatePowerBar,
    }) do
        applySettings(GetPrdBarBgBorder(bar), on, base)
    end
end

function BBF.DarkModeEliteValue()
    local db = BetterBlizzFramesDB
    return math.max(0, math.min(1, db.darkModeColor + (db.darkModeColorElite or 0.1)))
end

local pixelBorderAuras
local removeDebuffColorBorder
function BBF.UpdateUserDarkModeSettings()
    darkModeUi = BetterBlizzFramesDB.darkModeUi
    darkModeColor = BetterBlizzFramesDB.darkModeColor
    pixelBorderAuras = (BetterBlizzFramesDB.noPortraitModes and BetterBlizzFramesDB.noPortraitPixelBorder) or BetterBlizzFramesDB.pixelBorderAuras
    removeDebuffColorBorder = BetterBlizzFramesDB.removeDebuffColorBorder
end

local hooked = {}

local function ApplyBorder(auraFrame, r, g, b)
    if not auraFrame.bbfBorder then
        local border = auraFrame:CreateTexture(nil, "OVERLAY", nil, -1)
        local icon = auraFrame.Icon or auraFrame.icon
        if pixelBorderAuras then
            border:SetAtlas("communities-create-avatar-border-hover")
            border:SetDesaturated(true)
            border:SetPoint("TOPLEFT", icon, "TOPLEFT", -0.5, 0.5)
            border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0.5, -0.5)
        else
            border:SetAtlas("Adventures-Spell-Border")
            border:SetPoint("TOPLEFT", icon, "TOPLEFT", -2, 2)
            border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 2, -2)
        end
        border:SetVertexColor(r, g, b)
        auraFrame.bbfBorder = border
    else
        auraFrame.bbfBorder:SetVertexColor(r, g, b)
    end
end

local function StylePartyBuffs(frame, colorValue)
    if BetterBlizzFramesDB.enableMasque and C_AddOns.IsAddOnLoaded("Masque") then return end
    if (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeUiAura) then
        if not BBF.auraBorders[frame] then
            local icon = frame.icon or frame.Icon
            if not icon then return end
            icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

            local border = frame:CreateTexture(nil, "OVERLAY", nil, 7)
            if pixelBorderAuras then
                border:SetAtlas("communities-create-avatar-border-hover")
                border:SetDesaturated(true)
                border:SetPoint("TOPLEFT", icon, "TOPLEFT", -0.5, 0.5)
                border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0.5, -0.5)
            else
                border:SetAtlas("Adventures-Spell-Border")
                border:SetPoint("TOPLEFT", icon, "TOPLEFT", -1.5, 1.5)
                border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1.5, -1.5)
            end
            border:SetVertexColor(colorValue, colorValue, colorValue)

            BBF.auraBorders[frame] = border
        else
            local border = BBF.auraBorders[frame]
            if border then
                border:SetVertexColor(colorValue, colorValue, colorValue)
            end
        end
    else
        if BBF.auraBorders[frame] then
            BBF.auraBorders[frame]:Hide()
            BBF.auraBorders[frame] = nil

            local icon = frame.icon or frame.Icon
            if icon then
                icon:SetTexCoord(0, 1, 0, 1)
            end
        end
    end
end


function BBF.DarkModeUnitframeBorders()
    local active = (BetterBlizzFramesDB.darkModeUiAura and BetterBlizzFramesDB.darkModeUi) or (BetterBlizzFramesDB.noPortraitModes and BetterBlizzFramesDB.noPortraitPixelBorder) or BetterBlizzFramesDB.pixelBorderAuras
    if not active and not partyAuraBordersStyled then return end
    partyAuraBordersStyled = active and true or nil

    local color = (BetterBlizzFramesDB.noPortraitModes and BetterBlizzFramesDB.noPortraitPixelBorder and 0) or darkModeColor

    for i = 1, 5 do
        for j = 1, 6 do
            local auraFrame = _G["CompactPartyFrameMember" .. i .. "Buff" .. j]
            if auraFrame then
                StylePartyBuffs(auraFrame, color)
            end
        end
    end

    if BBF.RefreshAllAuraFrames then
        BBF.RefreshAllAuraFrames()
    end
end




local function UpdateUnitFrameDarkModeBorderColors(color)
    if not BetterBlizzFramesDB.darkModeColor then return end
    for frame, _ in pairs(hooked) do
        if frame.border then
            frame.border:SetBackdropBorderColor(color, color, color)
        end
    end
end

BBF.auraBorders = {}
local function createOrUpdateBorders(frame, colorValue, textureName, bypass)
    if BetterBlizzFramesDB.enableMasque and C_AddOns.IsAddOnLoaded("Masque") then return end
    if (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeUiAura) or bypass then
        if not BBF.auraBorders[frame] then
            local icon = frame.Icon or frame.icon
            if textureName then
                icon = frame[textureName]
            end
            if not icon then return end
            icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

            local border = frame:CreateTexture(nil, "OVERLAY", nil, 7)
            if pixelBorderAuras then
                border:SetAtlas("communities-create-avatar-border-hover")
                border:SetDesaturated(true)
                border:SetPoint("TOPLEFT", icon, "TOPLEFT", -0.5, 0.5)
                border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0.5, -0.5)
            else
                border:SetAtlas("Adventures-Spell-Border")
                if bypass then
                    border:SetPoint("TOPLEFT", icon, "TOPLEFT", -2, 2)
                    border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 2, -2)
                else
                    border:SetPoint("TOPLEFT", icon, "TOPLEFT", -3.5, 3)
                    border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 3.5, -3.5)
                end
            end
            border:SetVertexColor(colorValue, colorValue, colorValue)

            if not pixelBorderAuras then
                if not frame.bbfIconMask then
                    frame.bbfIconMask = frame:CreateMaskTexture()
                    frame.bbfIconMask:SetTexture("Interface\\Common\\common-iconmask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                    frame.bbfIconMask:SetPoint("TOPLEFT", icon, "TOPLEFT", -0.5, 0.5)
                    frame.bbfIconMask:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0.5, -0.5)
                end
                icon:AddMaskTexture(frame.bbfIconMask)
                frame.bbfIconMasked = icon
            end

            BBF.auraBorders[frame] = border
            if frame.ImportantGlow then
                frame.ImportantGlow:SetParent(frame)
                frame.ImportantGlow:SetPoint("TOPLEFT", frame, "TOPLEFT", -15, 16)
                frame.ImportantGlow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 15, -6)
            end
        else
            local border = BBF.auraBorders[frame]
            if border then
                border:SetVertexColor(colorValue, colorValue, colorValue)
            end
        end
    else
        if BBF.auraBorders[frame] then
            BBF.auraBorders[frame]:Hide()
            BBF.auraBorders[frame] = nil

            if frame.bbfIconMasked then
                frame.bbfIconMasked:RemoveMaskTexture(frame.bbfIconMask)
                frame.bbfIconMasked = nil
            end

            local icon = frame.Icon
            if textureName then
                icon = frame[textureName]
            end
            if icon then
                icon:SetTexCoord(0, 1, 0, 1)
            end
        end
    end
end

function BBF.updateTotemBorders()
    local vertexColor = darkModeUi and BetterBlizzFramesDB.darkModeColor or 1
    for i = 1, TotemFrame:GetNumChildren() do
        local totemButton = select(i, TotemFrame:GetChildren())
        if totemButton and totemButton.Border then
            totemButton.Border:SetDesaturated(darkModeUi and true or false)
            totemButton.Border:SetVertexColor(vertexColor, vertexColor, vertexColor)
        end
    end
end

local function ApplyActionBarArt(desaturationValue, actionBarColor, birdColor)
    local mainActionBar = _G.MainMenuBar or _G.MainActionBar
    local actionbarsplits = mainActionBar
    if actionbarsplits then
        for _, v in pairs({actionbarsplits:GetChildren()}) do
            applySettings(v.TopEdge, desaturationValue, actionBarColor)
            applySettings(v.BottomEdge, desaturationValue, actionBarColor)
            applySettings(v.Center, desaturationValue, actionBarColor)
        end
    end
    for i = 1, 12 do
        applySettings(_G["ActionButton" .. i .. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["MultiBarBottomLeftButton" .. i .. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["MultiBarBottomRightButton" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["MultiBarRightButton" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["MultiBarLeftButton" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["MultiBar5Button" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["MultiBar6Button" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["MultiBar7Button" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["PetActionButton" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
        applySettings(_G["StanceButton" ..i.. "NormalTexture"], desaturationValue, actionBarColor, true)
    end

    local statusBarColor = desaturationValue and math.max(actionBarColor - 0.1, 0) or actionBarColor
    applySettings(StatusTrackingBarManager.MainStatusTrackingBarContainer.BarFrameTexture, desaturationValue, statusBarColor)
    applySettings(StatusTrackingBarManager.SecondaryStatusTrackingBarContainer.BarFrameTexture, desaturationValue, statusBarColor)

    for _, v in pairs({
        ActionButton1.RightDivider,
        ActionButton2.RightDivider,
        ActionButton3.RightDivider,
        ActionButton4.RightDivider,
        ActionButton5.RightDivider,
        ActionButton6.RightDivider,
        ActionButton7.RightDivider,
        ActionButton8.RightDivider,
        ActionButton9.RightDivider,
        ActionButton10.RightDivider,
        ActionButton11.RightDivider,
    }) do
        applySettings(v, desaturationValue, actionBarColor, true)
    end

    if mainActionBar then
        applySettings(mainActionBar.BorderArt, desaturationValue, actionBarColor, true)
    end

    if mainActionBar and mainActionBar.EndCaps then
        local leftEndCap = mainActionBar.EndCaps.LeftEndCap
        local rightEndCap = mainActionBar.EndCaps.RightEndCap
        for _, v in pairs({
            leftEndCap and leftEndCap.Texture,
            rightEndCap and rightEndCap.Texture,
        }) do
            applySettings(v, desaturationValue, birdColor, true)
        end
    end

    local function applyButtonArt(button, buttonName)
        if not button then return end
        if button.GetNormalTexture then
            applySettings(button:GetNormalTexture(), desaturationValue, actionBarColor, true)
        end
        if button.GetPushedTexture then
            applySettings(button:GetPushedTexture(), desaturationValue, actionBarColor, true)
        end
        if buttonName then
            applySettings(_G[buttonName .. "NormalTexture"], desaturationValue, actionBarColor, true)
            applySettings(_G[buttonName .. "PushedTexture"], desaturationValue, actionBarColor, true)
        end
        applySettings(button.NormalTexture, desaturationValue, actionBarColor, true)
        applySettings(button.PushedTexture, desaturationValue, actionBarColor, true)
        applySettings(button.Background, desaturationValue, actionBarColor, true)
        applySettings(button.PushedBackground, desaturationValue, actionBarColor, true)
    end

    local function applyMicroButtonArt(button)
        if not button then return end
        applySettings(button.Background, desaturationValue, actionBarColor, true)
        applySettings(button.PushedBackground, desaturationValue, actionBarColor, true)
    end

    local function applyEdgeArt(frame)
        if not frame then return end
        applySettings(frame.TopEdge, desaturationValue, actionBarColor, true)
        applySettings(frame.BottomEdge, desaturationValue, actionBarColor, true)
        applySettings(frame.Center, desaturationValue, actionBarColor, true)
    end

    if MicroMenu then
        applySettings(MicroMenu.BorderArt, desaturationValue, actionBarColor, true)
    end

    for _, microButtonName in ipairs({
        "CharacterMicroButton",
        "ProfessionMicroButton",
        "SpellbookMicroButton",
        "TalentMicroButton",
        "LegacyMicroButton",
        "QuestLogMicroButton",
        "GuildMicroButton",
        "LFDMicroButton",
        "CollectionsMicroButton",
        "HelpMicroButton",
        "StoreMicroButton",
        "MainMenuMicroButton",
    }) do
        applyMicroButtonArt(_G[microButtonName])
    end

    if BagsBar then
        applySettings(BagsBar.BorderArt, desaturationValue, actionBarColor, true)
        applyEdgeArt(BagsBar)
        for _, bagsBarChild in pairs({BagsBar:GetChildren()}) do
            applyEdgeArt(bagsBarChild)
            for _, bagsBarGrandChild in pairs({bagsBarChild:GetChildren()}) do
                applyEdgeArt(bagsBarGrandChild)
            end
        end
    end

    applyButtonArt(KeyRingButton, "KeyRingButton")
    applyButtonArt(MainMenuBarBackpackButton, "MainMenuBarBackpackButton")
    applyButtonArt(CharacterReagentBag0Slot, "CharacterReagentBag0Slot")
    for i = 0, 3 do
        local bagSlotName = "CharacterBag" .. i .. "Slot"
        applyButtonArt(_G[bagSlotName], bagSlotName)
    end

    local BARTENDER4_NUM_MAX_BUTTONS = 180
    for i = 1, BARTENDER4_NUM_MAX_BUTTONS do
        local button = _G["BT4Button" .. i]
        if button then
            local normalTexture = button:GetNormalTexture()
            if normalTexture then
                applySettings(normalTexture, desaturationValue, actionBarColor)
            end
        end
    end

    if BlizzardArtTex0 then
        for i = 0, 3 do
            local texture = _G["BlizzardArtTex"..i]
            if texture then
                applySettings(texture, desaturationValue, actionBarColor)
            end
        end
    end

    local BARTENDER4_PET_BUTTONS = 10
    for i = 1, BARTENDER4_PET_BUTTONS do
        local button = _G["BT4PetButton" .. i]
        if button then
            local normalTexture = button:GetNormalTexture()
            if normalTexture then
                applySettings(normalTexture, desaturationValue, actionBarColor)
            end
        end
    end

    if BT4BarBlizzardArt and BT4BarBlizzardArt.nineSliceParent then
        for _, child in ipairs({BT4BarBlizzardArt.nineSliceParent:GetChildren()}) do
            applySettings(child, desaturationValue, actionBarColor)
            local DividerArt = child:GetChildren()
            applySettings(DividerArt, desaturationValue, actionBarColor)
        end
    end

    local NUM_ACTIONBAR_BUTTONS = NUM_ACTIONBAR_BUTTONS
    local DOMINOS_NUM_MAX_BUTTONS = 14 * NUM_ACTIONBAR_BUTTONS
    local actionBars = {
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

    for _, bar in ipairs(actionBars) do
        for i = 1, bar.count do
            local button = _G[bar.name .. i]
            if button then
                local normalTexture = button:GetNormalTexture()
                if normalTexture then
                    applySettings(normalTexture, desaturationValue, actionBarColor)
                end
            end
        end
    end

    for _, v in pairs({BlizzardArtLeftCap, BlizzardArtRightCap}) do
        if v then
            applySettings(v, desaturationValue, birdColor)
        end
    end

end
BBF.ApplyActionBarArt = ApplyActionBarArt

local function UpdateDarkModeHookState()
    local db = BetterBlizzFramesDB
    tooltipDarkOn = db.darkModeUi and db.darkModeGameTooltip and true or false
    cdmBarDarkOn = db.darkModeUi and true or false
    cdmBarColor = cdmBarDarkOn and db.darkModeColor or 1
    BBF.darkModeUnitFramesActive = BBF.DarkModeUnitFramesOn()
end

local function ColorCDMBuffBar(itemFrame)
    local barBG = itemFrame and itemFrame.Bar and itemFrame.Bar.BarBG
    if not barBG then return end
    if cdmBarDarkOn then
        barBG:SetDesaturated(true)
        barBG:SetVertexColor(cdmBarColor, cdmBarColor, cdmBarColor)
        itemFrame.darkModeBar = true
    elseif itemFrame.darkModeBar then
        barBG:SetDesaturated(false)
        barBG:SetVertexColor(1, 1, 1)
        itemFrame.darkModeBar = nil
    end
end

local MINIMAP_BUTTON_CENTER_MASK = "gamepad-flyout-square-slot-down-mask"
local MINIMAP_BUTTON_MASK_INSET = -1

local function SyncCenterCopy(source, copy)
    local atlas = source:GetAtlas()
    if atlas and atlas ~= copy:GetAtlas() then
        copy:SetAtlas(atlas)
    end
end

local function DarkModeMinimapButtonBorder(button, desaturate, colorValue)
    local state = button and button.StateTexture
    if not state then return end
    local dark = (desaturate or colorValue ~= 1) and not BetterBlizzFramesDB.classicMinimap
    local copy = state.bbfCenterCopy
    if not copy then
        if not dark then return end
        copy = button:CreateTexture(nil, "ARTWORK", nil, 1)
        copy:SetAllPoints(state)
        local inset = MINIMAP_BUTTON_MASK_INSET
        local mask = button:CreateMaskTexture()
        mask:SetAtlas(MINIMAP_BUTTON_CENTER_MASK)
        mask:SetPoint("TOPLEFT", state, "TOPLEFT", inset, -inset)
        mask:SetPoint("BOTTOMRIGHT", state, "BOTTOMRIGHT", -inset, inset)
        copy:AddMaskTexture(mask)
        state.bbfCenterCopy = copy
        hooksecurefunc(state, "SetAtlas", function(self)
            SyncCenterCopy(self, self.bbfCenterCopy)
        end)
        SyncCenterCopy(state, copy)
        if button.AddTexture then
            button.AddTexture:SetDrawLayer("ARTWORK", 2)
        end
        if button == GameTimeFrame then
            for _, texture in ipairs({ GameTimeCalendarInvitesTexture, GameTimeCalendarInvitesGlow }) do
                if texture then texture:SetDrawLayer("ARTWORK", 3) end
            end
        end
    end
    applySettings(state, dark and desaturate, dark and colorValue or 1)
    copy:SetShown(dark)
end

local npBorderEvents
local function DarkModeNameplateBorder(nameplate)
    local frame = nameplate.UnitFrame
    local on = BBF.npBorderDark or false
    if not on and not frame.bbfNpBorderDark then return end
    frame.bbfNpBorderDark = on
    local color = on and BetterBlizzFramesDB.darkModeColor or 1
    applySettings(frame.HealthBarsContainer.healthBar.bgTexture, on, color)
    applySettings(frame.PlayerLevelDiffFrame.playerLevelDiffIcon, on, color)
    local bbpBorder = frame.BetterBlizzPlates and frame.BetterBlizzPlates.bbpBorder
    if bbpBorder then
        applySettings(bbpBorder.left, on, color)
        applySettings(bbpBorder.center, on, color)
        applySettings(bbpBorder.right, on, color)
    end
end

function BBF.DarkModeNameplateBorders()
    local db = BetterBlizzFramesDB
    local bbpColors = BetterBlizzPlatesDB and BetterBlizzPlatesDB.changeNameplateBorderColor
    local on = (db.darkModeUi and db.darkModeNameplateBorder and not bbpColors) or nil
    BBF.npBorderDark = on
    if on and not npBorderEvents then
        npBorderEvents = CreateFrame("Frame")
        npBorderEvents:SetScript("OnEvent", function(_, _, unit)
            local nameplate = C_NamePlate.GetNamePlateForUnit(unit, issecure())
            if nameplate then
                DarkModeNameplateBorder(nameplate)
            end
        end)
    end
    if on then
        npBorderEvents:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    elseif npBorderEvents then
        npBorderEvents:UnregisterAllEvents()
    end
    for _, nameplate in ipairs(C_NamePlate.GetNamePlates(issecure())) do
        DarkModeNameplateBorder(nameplate)
    end
end

function BBF.DarkmodeFrames(bypass)
    UpdateDarkModeHookState()
    BBF.UpdateUserDarkModeSettings()
    if BBF.UpdateCalmerCombatGlow then
        BBF.UpdateCalmerCombatGlow()
    end
    if not bypass and not BetterBlizzFramesDB.darkModeUi then return end

    BBF.AbsorbCaller()
    BBF.CombatIndicatorCaller()
    local cf = BetterBlizzFramesDB.classicFrames

    local desaturationValue = BetterBlizzFramesDB.darkModeUi and true or false
    local vertexColor = BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeColor or 1
    local darkerVertexColor = BetterBlizzFramesDB.darkModeUi and (vertexColor - 0.2) or 1
    local lighterVertexColor = BetterBlizzFramesDB.darkModeUi and (vertexColor + 0.3) or 1
    local druidComboPoint = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and 0 or 0.2)) or 1
    local druidComboPointActive = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.1 or 0.1)) or 1
    local actionBarOn = BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeActionBars and true or false
    local actionBarSat = actionBarOn
    local actionBarColor = actionBarOn and (vertexColor + 0.15) or 1
    local comboColor = BetterBlizzFramesDB.darkModeUi and (vertexColor + 0.15) or 1
    local birdColor = actionBarOn and (vertexColor + 0.25) or 1
    local rogueCombo = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and 0.15 or 0.45)) or 1
    local rogueComboActive = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.1 or 0.20)) or 1
    local monkChi = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.10 or 0.10)) or 1
    local evokerEssence = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.30 or 0.10)) or 1
    local evokerEssence2 = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.20 or 0)) or 1
    local monkChiActive = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.21 or 0)) or 1
    local castbarBorder = BetterBlizzFramesDB.darkModeUi and (vertexColor + 0.1) or 1
    local color25 = BetterBlizzFramesDB.darkModeUi and (vertexColor + 0.25) or 1
    local unitFramesOn = BBF.DarkModeUnitFramesOn()
    local frameColor = unitFramesOn and vertexColor or 1
    local frameDarkerColor = unitFramesOn and darkerVertexColor or 1

    local minimapDark = BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeMinimap
    local minimapColor = minimapDark and BetterBlizzFramesDB.darkModeColor or 1
    local minimapSat = minimapDark and true or false
    local tooltipColor = (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeGameTooltip) and BetterBlizzFramesDB.darkModeColor or 1
    local tooltipSat = (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeGameTooltip) and true or false

    local objectiveBase = BetterBlizzFramesDB.darkModeColor
    local objectiveColor = (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeObjectiveFrame) and math.min(objectiveBase + 0.24 * math.min(objectiveBase / 0.17, 1), 1) or 1
    local objectiveSat  = (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeObjectiveFrame) and true or false

    if BetterBlizzFramesDB.darkModeColor == 0 then
        if actionBarOn then
            actionBarColor = 0
            birdColor = 0.2
        end
        rogueCombo = 0.25
        rogueComboActive = 0.15
    end

    if BBF.LegacyComboFrame then
        local legacyComboColor = color25
        if BetterBlizzFramesDB.legacyComboColor then
            legacyComboColor = legacyComboColor + BetterBlizzFramesDB.legacyComboColor
        end
        for _, point in ipairs(BBF.LegacyComboFrame.ComboPoints) do
            if point:GetNumRegions() then
                for j = 1, point:GetNumRegions() do
                    local region = select(j, point:GetRegions())
                    if region and region:IsObjectType("Texture") then
                        local layer = region:GetDrawLayer()
                        if layer == "BACKGROUND" then
                            region:SetVertexColor(legacyComboColor, legacyComboColor, legacyComboColor)
                        end
                    end
                end
            end
        end
    end

    UpdateUnitFrameDarkModeBorderColors(vertexColor)

    if BuffBarCooldownViewer and (BetterBlizzFramesDB.darkModeUi or BBF.DarkModeCDMBuffBar) then
        if not BBF.DarkModeCDMBuffBar then
            hooksecurefunc(BuffBarCooldownViewer, "OnAcquireItemFrame", function(self, itemFrame)
                ColorCDMBuffBar(itemFrame)
            end)
            BBF.DarkModeCDMBuffBar = true
        end
        for itemFrame in BuffBarCooldownViewer.itemFramePool:EnumerateActive() do
            ColorCDMBuffBar(itemFrame)
        end
    end

    if (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeGameTooltip) or BBF.darkModeTooltips then
        local tooltipsToSkin = {
            GameTooltip,
            ShoppingTooltip1,
            ShoppingTooltip2,
            ItemRefTooltip,
            ItemRefShoppingTooltip1,
            ItemRefShoppingTooltip2,
            EmbeddedItemTooltip,
        }
        for _, tip in pairs(tooltipsToSkin) do
            if tip and tip.NineSlice then
                for key, region in pairs(tip.NineSlice) do
                    if key ~= "Center" and type(region) == "table" and (region.SetDesaturated or region.SetVertexColor) then
                        applySettings(region, tooltipSat, tooltipColor)
                    end
                end
            end
        end

        for _, tip in ipairs({ ShoppingTooltip1, ShoppingTooltip2, ItemRefShoppingTooltip1, ItemRefShoppingTooltip2 }) do
            if tip and tip.CompareHeader then
                local regions = { tip.CompareHeader:GetRegions() }
                for _, region in ipairs(regions) do
                    if region:GetObjectType() ~= "FontString" and (region.SetDesaturated or region.SetVertexColor) then
                        applySettings(region, tooltipSat, tooltipColor)
                    end
                end
            end
        end

        if not BBF.hookedTip then
            for _, tip in pairs(tooltipsToSkin) do
                if tip and tip.NineSlice then
                    tip:HookScript("OnShow", function()
                        local region = tip.NineSlice.Center
                        if not region or region:IsForbidden() then return end
                        if tooltipDarkOn then
                            applySettings(region, true, 0)
                            region:SetDrawLayer("BACKGROUND", -8)
                            region.bbfDarkTooltip = true
                        elseif region.bbfDarkTooltip then
                            region:SetDesaturated(false)
                            if TOOLTIP_DEFAULT_BACKGROUND_COLOR and tip.NineSlice.SetCenterColor then
                                local r, g, b = TOOLTIP_DEFAULT_BACKGROUND_COLOR:GetRGB()
                                tip.NineSlice:SetCenterColor(r, g, b, 1)
                            end
                            region.bbfDarkTooltip = nil
                        end
                    end)
                end
            end
            hooksecurefunc("SharedTooltip_SetBackdropStyle", function(self)
                if not tooltipDarkOn then return end
                if self and not self:IsForbidden() and self.NineSlice and self.NineSlice.SetCenterColor then
                    self.NineSlice:SetCenterColor(0, 0, 0, 1)
                end
            end)
            BBF.hookedTip = true
        end

        local aceTooltip = AceConfigDialogTooltip
        if aceTooltip then
            for key, region in pairs(aceTooltip.NineSlice) do
                if key ~= "Center" and type(region) == "table" and (region.SetDesaturated or region.SetVertexColor) then
                    applySettings(region, tooltipSat, tooltipColor)
                end
            end
        end

        if AuraContainerInbound and AuraContainerInbound.SetTooltipNineSlice then
            if tooltipSat then
                AuraContainerInbound.SetTooltipNineSlice({
                    layoutName = "TooltipDefaultLayout",
                    borderColor = CreateColor(tooltipColor, tooltipColor, tooltipColor, 1),
                    centerColor = CreateColor(0, 0, 0, 1),
                })
                BBF.darkAuraTooltip = true
            elseif BBF.darkAuraTooltip then
                AuraContainerInbound.ResetTooltipStyle()
                BBF.darkAuraTooltip = nil
            end
        end

        BBF.darkModeTooltips = true
    end

    if BuffFrame then
        for _, frame in pairs({_G.BuffFrame.AuraContainer:GetChildren()}) do
            createOrUpdateBorders(frame, vertexColor)
            if frame.Duration and frame.Icon then
                frame.Duration:ClearAllPoints()
                if BuffFrame.AuraContainer.addIconsToTop then
                    frame.Duration:SetPoint("BOTTOM", frame.Icon, "TOP", 0, 3)
                else
                    frame.Duration:SetPoint("TOP", frame.Icon, "BOTTOM", 0, -3)
                end
                if not frame.Duration.bbfSetPointHook then
                    frame.Duration.bbfSetPointHook = true
                    hooksecurefunc(frame.Duration, "SetPoint", function(self)
                        if self.changingPoint then return end
                        self.changingPoint = true
                        self:ClearAllPoints()
                        if BuffFrame.AuraContainer.addIconsToTop then
                            self:SetPoint("BOTTOM", frame.Icon, "TOP", 0, 3)
                        else
                            self:SetPoint("TOP", frame.Icon, "BOTTOM", 0, -3)
                        end
                        self.changingPoint = false
                    end)
                end
            end
        end
    end



    BBF.UpdateBronzeBuffs()
    BBF.StyleToggleAuraIcon()
    BBF.DarkModeBuffCollapseButton()

    BBF.DarkModeUnitframeBorders()
    if BBF.UpdateThreatBorderTint then
        BBF.UpdateThreatBorderTint()
    end


    ApplyDarkElite(TargetFrame)
    ApplyDarkElite(FocusFrame)
    BBF.UpdateClassicEliteOverlay(TargetFrame)
    BBF.UpdateClassicEliteOverlay(FocusFrame)
    BBF.UpdateClassicHDElite(TargetFrame)
    BBF.UpdateClassicHDElite(FocusFrame)
    BBF.UpdateClassicHDLevelRingColors()


    applyUnitFrameArt(TargetFrame.TargetFrameContainer.FrameTexture, unitFramesOn, frameColor)
    applyUnitFrameArt(TargetFrame.TargetFrameContainer.FrameTextureBBF, unitFramesOn, frameColor)
    applyUnitFrameArt(FocusFrame.TargetFrameContainer.FrameTexture, unitFramesOn, frameColor)
    applyUnitFrameArt(TargetFrame.totFrame.FrameTexture, unitFramesOn, frameColor)
    applyUnitFrameArt(PetFrameTexture, unitFramesOn, frameColor)
    applyUnitFrameArt(FocusFrameToT.FrameTexture, unitFramesOn, frameColor)
    for i = 1, 5 do
        local frame = _G["Boss"..i.."TargetFrame"]
        if frame then
            applyUnitFrameArt(frame.TargetFrameContainer.FrameTexture, unitFramesOn, frameColor)
            applyUnitFrameArt(frame.TargetFrameContent.TargetFrameContentMain.LevelBackgroundCircle, unitFramesOn, frameColor)
        end
    end

    for _, v in pairs({
        PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.LevelBackgroundCircle,
        TargetFrame.TargetFrameContent.TargetFrameContentMain.LevelBackgroundCircle,
        FocusFrame.TargetFrameContent.TargetFrameContentMain.LevelBackgroundCircle,
    }) do
        applyUnitFrameArt(v, unitFramesOn, frameColor < 1 and math.min(frameColor + math.min(0.2, frameColor * 0.5), 1) or frameColor)
    end

    if not cf then
        for _, v in pairs({
            PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.PvpBackgroundCircle,
            TargetFrame.TargetFrameContent.TargetFrameContentContextual.PvpBackgroundCircle,
            FocusFrame.TargetFrameContent.TargetFrameContentContextual.PvpBackgroundCircle,
        }) do
            applyUnitFrameArt(v, unitFramesOn, frameColor)
        end
    else
        BBF.UpdateClassicPvpCircles()
    end
    BBF.RacialIndicatorCaller()

    for i = 1, Minimap:GetNumChildren() do
        local child = select(i, Minimap:GetChildren())
        if not child then return end
        for j = 1, child:GetNumRegions() do
            local region = select(j, child:GetRegions())
            if region:IsObjectType("Texture") then
                local texturePath = region:GetTexture()
                if texturePath and string.find(texturePath, "136430") then
                    applyMinimapSettings(region, minimapSat, minimapColor)
                end
            end
        end
        for k = 1, child:GetNumChildren() do
            local nestedChild = select(k, child:GetChildren())
            if nestedChild then
                for l = 1, nestedChild:GetNumRegions() do
                    local nestedRegion = select(l, nestedChild:GetRegions())
                    if nestedRegion:IsObjectType("Texture") then
                        local texturePath = nestedRegion:GetTexture()
                        if texturePath and string.find(texturePath, "136430") then
                            applyMinimapSettings(nestedRegion, minimapSat, minimapColor)
                        end
                    end
                end
            end
        end
    end

    for i = 1, 3 do
        local frame = _G["DamageMeterSessionWindow"..i]
        if frame then
            applySettings(frame.Header, desaturationValue, vertexColor)
        end
    end

    applySettings(ObjectiveTrackerFrame.Header.Background, objectiveSat, objectiveColor)
    applySettings(CampaignQuestObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(QuestObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(ProfessionsRecipeTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(WorldQuestObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(BonusObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(MonthlyActivitiesObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(AchievementObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(AdventureObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(CampaignQuestObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(UIWidgetObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    applySettings(ScenarioObjectiveTracker.Header.Background, objectiveSat, objectiveColor)
    if WorldQuestTrackerQuestsHeader and WorldQuestTrackerQuestsHeader.Background then
        applySettings(WorldQuestTrackerQuestsHeader.Background, objectiveSat, objectiveColor)
    end









    local zoomOutButton = MinimapCluster.MinimapContainer.Minimap.ZoomOut
    local zoomInButton = MinimapCluster.MinimapContainer.Minimap.ZoomIn

    for i = 1, zoomOutButton:GetNumRegions() do
        local region = select(i, zoomOutButton:GetRegions())
        if region:IsObjectType("Texture") then
            applyMinimapSettings(region, minimapSat, minimapColor)
        end
    end

    for i = 1, 8 do
        local frame = _G["CompactRaidGroup"..i.."BorderFrame"]
        if frame then
            for j = 1, frame:GetNumRegions() do
                local region = select(j, frame:GetRegions())
                if region:IsObjectType("Texture") then
                    applySettings(region, desaturationValue, vertexColor)
                end
            end
        end

        for j = 1,5 do
            local memberFrame = _G["CompactRaidGroup"..i.."Member"..j]
            if memberFrame then
                applySettings(memberFrame.horizDivider, desaturationValue, vertexColor)
                applySettings(memberFrame.horizTopBorder, desaturationValue, vertexColor)
                applySettings(memberFrame.horizBottomBorder, desaturationValue, vertexColor)
                applySettings(memberFrame.vertLeftBorder, desaturationValue, vertexColor)
                applySettings(memberFrame.vertRightBorder, desaturationValue, vertexColor)
            end
        end
    end

    local fixBackground = false
    if fixBackground then
        for i = 1, 8 do
            for j = 1,5 do
                local f = _G["CompactRaidGroup"..i.."Member"..j.."Background"]
                if f then
                    local _,_,top,bottom = f:GetTexCoord()
                    f:SetTexCoord(0.05, 0.95, top, bottom)
                end
            end
        end
    end

    if CompactPartyFrameBorderFrame or CompactRaidFrameContainerBorderFrame then
        for _, name in ipairs({ "CompactPartyFrameBorderFrame", "CompactRaidFrameContainerBorderFrame" }) do
            local border = _G[name]
            if border then
                for i = 1, border:GetNumRegions() do
                    local region = select(i, border:GetRegions())
                    if region:IsObjectType("Texture") then
                        applySettings(region, desaturationValue, vertexColor)
                    end
                end
            end
        end
        for i = 1, 40 do
            local frame = _G["CompactRaidFrame"..i]
            if frame then
                applySettings(frame.horizDivider, desaturationValue, vertexColor)
                applySettings(frame.horizTopBorder, desaturationValue, vertexColor)
                applySettings(frame.horizBottomBorder, desaturationValue, vertexColor)
                applySettings(frame.vertLeftBorder, desaturationValue, vertexColor)
                applySettings(frame.vertRightBorder, desaturationValue, vertexColor)
            end
            
        end
        for i = 1, 5 do
            local frame = _G["CompactPartyFrameMember"..i]
            if frame then
                applySettings(frame.horizDivider, desaturationValue, vertexColor)
                applySettings(frame.horizTopBorder, desaturationValue, vertexColor)
                applySettings(frame.horizBottomBorder, desaturationValue, vertexColor)
                applySettings(frame.vertLeftBorder, desaturationValue, vertexColor)
                applySettings(frame.vertRightBorder, desaturationValue, vertexColor)
            end
        end
    end

    for i = 1, zoomInButton:GetNumRegions() do
        local region = select(i, zoomInButton:GetRegions())
        if region:IsObjectType("Texture") then
            applyMinimapSettings(region, minimapSat, minimapColor)
        end
    end

    if BetterBlizzFramesDB.darkModeUiAura then
        local BuffFrameButton = BuffFrame.CollapseAndExpandButton
        for i = 1, BuffFrameButton:GetNumRegions() do
            local region = select(i, BuffFrameButton:GetRegions())
            if region:IsObjectType("Texture") then
                applySettings(region, desaturationValue, 0.2)
            end
        end
    end

    applyMinimapSettings(MinimapCompassTexture, minimapSat, minimapColor)
    applyMinimapSettings(MinimapCompassTextureUnderlay, minimapSat, minimapColor)

    local minimapTitleColor = math.min(1, minimapColor + 0.1)
    for _, button in ipairs({ MinimapCluster.ZoneTextButton or false, AddonCompartmentFrame or false }) do
        if button then
            applyMinimapSettings(button.StateTexture, minimapSat, minimapTitleColor)
            applyMinimapSettings(button.AddTexture, minimapSat, minimapTitleColor)
        end
    end
    DarkModeMinimapButtonBorder(MinimapCluster.Tracking and MinimapCluster.Tracking.Button, minimapSat, minimapTitleColor)
    DarkModeMinimapButtonBorder(GameTimeFrame, minimapSat, minimapTitleColor)

    if MinimapCluster.DielFrame then
        if not BBF.dielCycleBorder then
            for i = 1, MinimapCluster.DielFrame:GetNumRegions() do
                local region = select(i, MinimapCluster.DielFrame:GetRegions())
                if region:IsObjectType("Texture") and region.GetAtlas then
                    local atlas = region:GetAtlas()
                    if atlas and strlower(atlas) == "ui-hud-minimap-frame-cycle" then
                        BBF.dielCycleBorder = region
                        break
                    end
                end
            end
        end
        applyMinimapSettings(BBF.dielCycleBorder, minimapSat, minimapColor)
    end

    if BBF.classicMinimapTextures then
        for _, texture in ipairs(BBF.classicMinimapTextures) do
            applyMinimapSettings(texture, minimapSat, minimapColor)
        end
    end
    applyMinimapSettings(BBF.classicCalendarPage, minimapSat, math.min(1, minimapColor + 0.3))
    applyMinimapSettings(BBF.minimapMailBorder, minimapSat, minimapColor)

    for i = 1, ExpansionLandingPageMinimapButton:GetNumRegions() do
        local region = select(i, ExpansionLandingPageMinimapButton:GetRegions())
        if region:IsObjectType("Texture") then
            applyMinimapSettings(region, minimapSat, minimapColor)
        end
    end

    BBF.DarkModeCastbars()




    applyUnitFrameArt(PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PlayerPortraitCornerIcon, unitFramesOn, frameColor)

    if not (BetterBlizzFramesDB.classColorFrameTexture or BetterBlizzFramesDB.rpNamesFrameTextureColor or BetterBlizzFramesDB.darkerBronzeUnitFrames) then
        for _, ring in pairs({ _G.PlayerFrameCompactRing, _G.TargetFrameCompactRing, _G.FocusFrameCompactRing }) do
            applyUnitFrameArt(ring, unitFramesOn, frameColor)
        end
    end

    for _, v in pairs({
        PlayerFrame.PlayerFrameContainer.FrameTexture,
        PlayerFrame.PlayerFrameContainer.FrameTextureBBF,
        PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture,
        PlayerFrame.PlayerFrameContainer.VehicleFrameTexture,
        PartyFrame.MemberFrame1.Texture,
        PartyFrame.MemberFrame2.Texture,
        PartyFrame.MemberFrame3.Texture,
        PartyFrame.MemberFrame4.Texture,
        PartyFrame.MemberFrame1.PetFrame.Texture,
        PartyFrame.MemberFrame2.PetFrame.Texture,
        PartyFrame.MemberFrame3.PetFrame.Texture,
        PartyFrame.MemberFrame4.PetFrame.Texture,
        PlayerFrameGroupIndicatorLeft,
        PlayerFrameGroupIndicatorRight,
        PlayerFrameGroupIndicatorMiddle
    }) do
        applyUnitFrameArt(v, unitFramesOn, frameColor)
    end
    for _, v in pairs({
        PaladinPowerBarFrame and PaladinPowerBarFrame.Background,
        PaladinPowerBarFrame and PaladinPowerBarFrame.ActiveTexture,
    }) do
        applySettings(v, desaturationValue, vertexColor)
    end
    for _, v in pairs({
        PlayerFrameAlternateManaBarLeftBorder,
        PlayerFrameAlternateManaBarRightBorder,
        PlayerFrameAlternateManaBarBorder,
    }) do
        applySettings(v, false, frameColor)
    end

    if PlayerFrame.AltManaBarBBF then
        for _, v in pairs({
            PlayerFrame.AltManaBarBBF.Border,
            PlayerFrame.AltManaBarBBF.LeftBorder,
            PlayerFrame.AltManaBarBBF.RightBorder
        }) do
            applyUnitFrameArt(v, unitFramesOn, frameDarkerColor)
        end
    end

    for _, v in pairs({
        AlternatePowerBar.Border,
        AlternatePowerBar.LeftBorder,
        AlternatePowerBar.RightBorder
    }) do
        applySettings(v, desaturationValue, darkerVertexColor)
    end

    local runes = _G.RuneFrame
    if runes then
        for i = 1, 6 do
            applySettings(runes["Rune" .. i].BG_Active, desaturationValue, vertexColor)
            applySettings(runes["Rune" .. i].BG_Inactive, desaturationValue, vertexColor)
        end
    end

    BBF.DarkModeNameplateResources()
    BBF.DarkModePRDBarBorders()
    BBF.DarkModeNameplateBorders()

    local soulShards = _G.WarlockPowerFrame
    if soulShards then
        for _, v in pairs({soulShards:GetChildren()}) do
            applySettings(v.Background, desaturationValue, druidComboPointActive)
        end
    end

    if UnitClassBase("player") == "DRUID" then
        local function updateComboPointTextures()
            local druidComboPoints = _G.DruidComboPointBarFrame or BBF.ComboPointBar
            if druidComboPoints then
                for _, v in pairs({druidComboPoints:GetChildren()}) do
                    applySettings(v.BG_Inactive, desaturationValue, druidComboPoint, true)
                    applySettings(v.BG_Active, desaturationValue, druidComboPointActive, true)
                end
            end
        end
        if GetShapeshiftFormID() == 1 or BBF.ComboPointBar then
            updateComboPointTextures()
        else
            if not BBF.CatFormWatcher then
                local f = CreateFrame("Frame")
                f:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
                f:SetScript("OnEvent", function(self)
                    if GetShapeshiftFormID() == 1 then
                        updateComboPointTextures()
                        self:UnregisterAllEvents()
                        self:SetScript("OnEvent", nil)
                    end
                end)
                BBF.CatFormWatcher = f
            end
        end
    end

    BBF.ColorPlayerElite()
    BBF.RefreshSelfEliteTargets()

    local mageArcaneCharges = _G.MageArcaneChargesFrame
    if mageArcaneCharges then
        for _, v in pairs({mageArcaneCharges:GetChildren()}) do
            applySettings(v.ArcaneBG, desaturationValue, comboColor)
        end
    end

    local monkChiPoints = _G.MonkHarmonyBarFrame
    if monkChiPoints then
        for _, v in pairs({monkChiPoints:GetChildren()}) do
            applySettings(v.Chi_BG, desaturationValue, monkChi)
            applySettings(v.Chi_BG_Active, desaturationValue, monkChiActive)
        end
    end

    local rogueComboPoints = _G.RogueComboPointBarFrame or BBF.ComboPointBar
    if rogueComboPoints then
        for _, v in pairs({rogueComboPoints:GetChildren()}) do
            applySettings(v.BGInactive, desaturationValue, rogueCombo)
            applySettings(v.BGActive, desaturationValue, rogueComboActive)
        end
    end

    local comboRing = ComboFrame and ComboFrame.ComboPoints
    if comboRing then
        for _, v in ipairs(comboRing) do
            applyUnitFrameArt(v.BGInactive, unitFramesOn, unitFramesOn and rogueCombo or 1)
            applyUnitFrameArt(v.BGActive, unitFramesOn, unitFramesOn and rogueComboActive or 1)
        end
    end

    local evokerEssencePoints = _G.EssencePlayerFrame
    if evokerEssencePoints then
        for _, v in pairs({evokerEssencePoints:GetChildren()}) do
            if v.EssenceFillDone and v.EssenceFillDone.CircBG then
                applySettings(v.EssenceFillDone.CircBG, desaturationValue, evokerEssence)
            end
            if v.EssenceFilling and v.EssenceFilling.EssenceBG then
                applySettings(v.EssenceFilling.EssenceBG, desaturationValue, evokerEssence2)
            end
            if v.EssenceEmpty and v.EssenceEmpty.EssenceBG then
                applySettings(v.EssenceEmpty.EssenceBG, desaturationValue, evokerEssence2)
            end
            if v.EssenceFillDone and v.EssenceFillDone.CircBGActive then
                applySettings(v.EssenceFillDone.CircBGActive, desaturationValue, evokerEssence2)
            end
            if v.EssenceDepleting and v.EssenceDepleting.EssenceBG then
                applySettings(v.EssenceDepleting.EssenceBG, desaturationValue, evokerEssence2)
            end
            if v.EssenceDepleting and v.EssenceDepleting.CircBGActive then
                applySettings(v.EssenceDepleting.CircBGActive, desaturationValue, evokerEssence2)
            end
            if v.EssenceFillDone and v.EssenceFillDone.RimGlow then
                applySettings(v.EssenceFillDone.RimGlow, desaturationValue, evokerEssence)
            end
            if v.EssenceDepleting and v.EssenceDepleting.RimGlow then
                applySettings(v.EssenceDepleting.RimGlow, desaturationValue, evokerEssence)
            end
        end
    end

    if BetterBlizzFramesDB.darkModeActionBars or BBF.actionBarColorEnabled then
        ApplyActionBarArt(actionBarSat, actionBarColor, birdColor)
        BBF.actionBarColorEnabled = true
        if BBF.UpdateActionBarBronzeTint then
            BBF.UpdateActionBarBronzeTint()
        end
    end

    if not hookedTotemBar and darkModeUi then
        hooksecurefunc(TotemFrame, "Update", function()
            BBF.updateTotemBorders()
        end)
        hookedTotemBar = true
    end

    BBF.UpdateClassicHDTextureColors()
    BBF.DarkModeActive = true
    BBF.TintForeverMinimap()
end




function BBF.UpdateFilteredBuffsIcon()
    BBF.StyleToggleAuraIcon()
    BBF.DarkModeBuffCollapseButton()
end

function BBF.DarkModeBuffCollapseButton()
    local button = BBF.buffCollapseButton
    if not button or BetterBlizzFramesDB.enableMasque then return end

    local darkMode = (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeUiAura) and true or false
    local vertexColor = darkMode and BetterBlizzFramesDB.darkModeColor or 1
    for _, arrow in ipairs(button.bbfArrows or {}) do
        applySettings(arrow, darkMode, vertexColor)
    end
end


local specChangeListener = CreateFrame("Frame")
specChangeListener:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
specChangeListener:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_SPECIALIZATION_CHANGED" then
        if BetterBlizzFramesDB.darkModeUi then
            local unitID = ...
            if unitID == "player" then
                local playerClass = UnitClassBase("player")
                local vertexColor = BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeColor or 1
                local desaturationValue = BetterBlizzFramesDB.darkModeUi

                if BetterBlizzFramesDB.darkModeNameplateResource then
                    BBF.DarkModeNameplateResources()
                end

                if playerClass == "ROGUE" then
                    local rogueCombo = vertexColor + 0.45
                    local rogueComboActive = vertexColor + 0.30
                    local rogueComboPoints = _G.RogueComboPointBarFrame or BBF.ComboPointBar
                    if BetterBlizzFramesDB.darkModeColor == 0 then
                        rogueCombo = 0.25
                        rogueComboActive = 0.15
                    end
                    if rogueComboPoints then
                        for _, v in pairs({rogueComboPoints:GetChildren()}) do
                            applySettings(v.BGInactive, desaturationValue, rogueCombo)
                            applySettings(v.BGActive, desaturationValue, rogueComboActive)
                        end
                    end
                elseif playerClass == "MONK" then
                    local cf = BetterBlizzFramesDB.classicFrames
                    local monkChi = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.10 or 0.10)) or 1
                    local monkChiActive = BetterBlizzFramesDB.darkModeUi and (vertexColor + (cf and -0.20 or 0)) or 1
                    local monkChiPoints = _G.MonkHarmonyBarFrame
                    if monkChiPoints then
                        for _, v in pairs({monkChiPoints:GetChildren()}) do
                            applySettings(v.Chi_BG, desaturationValue, monkChi)
                            applySettings(v.Chi_BG_Active, desaturationValue, monkChiActive)
                        end
                    end
                end
            end
        end
    end
end)

function BBF.CheckForAuraBorders()
    BBF.StyleToggleAuraIcon()
end

local darkModeTimerBarsOn

local function GetMirrorTimerBackground(timerFrame)
    if timerFrame.bbfBackground == nil then
        timerFrame.bbfBackground = false
        for _, region in ipairs({ timerFrame:GetRegions() }) do
            if region:IsObjectType("Texture") and region ~= timerFrame.Border and region ~= timerFrame.TextBorder then
                timerFrame.bbfBackground = region
                break
            end
        end
    end
    return timerFrame.bbfBackground or nil
end

local function DarkModeTimerBars(on)
    local color = on and (BetterBlizzFramesDB.darkModeColor + 0.1) or 1
    local lighterColor = on and (BetterBlizzFramesDB.darkModeColor + 0.3) or 1
    local container = MirrorTimerContainer
    if container and container.mirrorTimers then
        for _, timerFrame in ipairs(container.mirrorTimers) do
            applySettings(timerFrame.Border, on, color)
            applyTextBorder(timerFrame.TextBorder, on, color, on and 0.5 or 1)
            if not container.bbfClassic then
                applySettings(GetMirrorTimerBackground(timerFrame), on, lighterColor)
            end
        end
    end
    for _, name in ipairs({ "SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame" }) do
        local frame = _G[name]
        if frame then
            applySettings(frame.Border, on, color)
            applySettings(frame.Background, on, lighterColor)
        end
    end
end

function BBF.DarkModeCastbars()
    if BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeCastbars then
        local desaturationValue = BetterBlizzFramesDB.darkModeUi and true or false
        local vertexColor = BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeColor or 1
        local color = BetterBlizzFramesDB.darkModeUi and (vertexColor + 0.1) or 1
        local lighterColor = BetterBlizzFramesDB.darkModeUi and (vertexColor + 0.3) or 1
        BBF.darkModeCastbars = true
        local skip = BetterBlizzFramesDB.classicCastbars
        applySettings(TargetFrame.spellbar.Border, desaturationValue, color)
        applyTextBorder(TargetFrame.spellbar.TextBorder, desaturationValue, color, 0.5)

        applySettings(FocusFrame.spellbar.Border, desaturationValue, color)
        applyTextBorder(FocusFrame.spellbar.TextBorder, desaturationValue, color, 0.5)
        if not skip then
            applySettings(FocusFrame.spellbar.Background, desaturationValue, lighterColor)
            applySettings(TargetFrame.spellbar.Background, desaturationValue, lighterColor)
        end
        if not BetterBlizzFramesDB.classicCastbarsPlayer then
            applySettings(PlayerCastingBarFrame.Background, desaturationValue, lighterColor)
        end
        applySettings(PlayerCastingBarFrame.Border, desaturationValue, color)
        applyTextBorder(PlayerCastingBarFrame.TextBorder, desaturationValue, color, 0.5)

        for i = 1, 5 do
            local frame = _G["Boss"..i.."TargetFrame"]
            if frame then
                applySettings(frame.spellbar.Border, desaturationValue, color)
                applyTextBorder(frame.spellbar.TextBorder, desaturationValue, color, 0.5)
                applySettings(frame.spellbar.Background, desaturationValue, lighterColor)
            end
        end

        if BetterBlizzFramesDB.showPartyCastbar then
            for i = 1, 5 do
                local partyCastbar = _G["Party"..i.."SpellBar"]
                if partyCastbar then
                    applySettings(partyCastbar.Border, desaturationValue, color)
                    applyTextBorder(partyCastbar.TextBorder, desaturationValue, color, 0.5)
                    applySettings(partyCastbar.Background, desaturationValue, lighterColor)
                end
            end
        end
        local petCastbar = _G["PetSpellBar"]
        if petCastbar then
            applySettings(petCastbar.Border, desaturationValue, color)
            applyTextBorder(petCastbar.TextBorder, desaturationValue, color, 0.5)
            if not skip then
                applySettings(petCastbar.Background, desaturationValue, lighterColor)
            end
        end
    elseif BBF.darkModeCastbars then
        applySettings(TargetFrame.spellbar.Border, false, 1)
        applyTextBorder(TargetFrame.spellbar.TextBorder, false, 1, 1)
        applySettings(TargetFrame.spellbar.Background, false, 1)

        applySettings(FocusFrame.spellbar.Border, false, 1)
        applyTextBorder(FocusFrame.spellbar.TextBorder, false, 1, 1)
        applySettings(FocusFrame.spellbar.Background, false, 1)

        applySettings(PlayerCastingBarFrame.Border, false, 1)
        applyTextBorder(PlayerCastingBarFrame.TextBorder, false, 1, 1)
        applySettings(PlayerCastingBarFrame.Background, false, 1)

        if BetterBlizzFramesDB.showPartyCastbar then
            for i = 1, 5 do
                local partyCastbar = _G["Party"..i.."SpellBar"]
                if partyCastbar then
                    applySettings(partyCastbar.Border, false, 1)
                    applyTextBorder(partyCastbar.TextBorder, false, 1, 1)
                    applySettings(partyCastbar.Background, false, 1)
                end
            end
        end
        local petCastbar = _G["PetSpellBar"]
        if petCastbar then
            applySettings(petCastbar.Border, false, 1)
            applyTextBorder(petCastbar.TextBorder, false, 1, 1)
            applySettings(petCastbar.Background, false, 1)
        end
        for i = 1, 5 do
            local frame = _G["Boss"..i.."TargetFrame"]
            if frame then
                applySettings(frame.spellbar.Border, false, 1)
                applyTextBorder(frame.spellbar.TextBorder, false, 1, 1)
                applySettings(frame.spellbar.Background, false, 1)
            end
        end
        BBF.darkModeCastbars = nil
    end
    local timerBarsOn = BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeCastbars and true or false
    if timerBarsOn or darkModeTimerBarsOn then
        DarkModeTimerBars(timerBarsOn)
        darkModeTimerBarsOn = timerBarsOn
    end
    BBF.UpdateClassicHDTextureColors()
    BBF.UpdateCastbarBronzeRemoval()
end