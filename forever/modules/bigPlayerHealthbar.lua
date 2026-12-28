-- Big Healthbar (No Portrait & Classic Frames): the PlayerFrame health bar takes over the mana slot.
-- Also owns the portrait frame's Hide PlayerFrame Mana layout (NoMana art, health grown into the mana slot).

-- Blizzard's player-bars heights: health 19, mana 10, 1px gap.
-- Camelot 70425: health container 15 with a 20 tall bar sitting 3px above it.
local function RetailOn(unit)
    return BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit) or false
end

local function SymmetricOn()
    return BBF.SymmetricPlayerOn and BBF.SymmetricPlayerOn() or false
end

local HEALTHBAR_HEIGHT = 19
local CAMELOT_CONTAINER_HEIGHT = 15
local CAMELOT_BAR_HEIGHT = 20
local CAMELOT_CONTAINER_Y = -46
local CAMELOT_CONTAINER_X = 85
local NOMANA_CONTAINER_X = 86.5
local NOMANA_CONTAINER_Y = -45
local REDUCED_CONTAINER_X = 87
local XL_CONTAINER_X = 86.7
local XL_WIDTH = 125
local MANABAR_HEIGHT = 10
local BAR_GAP = 1
local HEALTHBAR_HEIGHT_GROWN = HEALTHBAR_HEIGHT + BAR_GAP + MANABAR_HEIGHT -- 30
local FOREVER_TEX = "Interface\\AddOns\\BetterBlizzFrames\\media\\foreverTextures\\"
local RETAIL_TEX = "Interface\\AddOns\\BetterBlizzFrames\\media\\retailTextures\\"
local BLIZZ_TEX = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\"
-- Reduce Health Height: art top border sits 8px lower, so the bar loses 8px at the top.
local REDUCED_HEIGHT = 8
-- Retail Textures: the big bar grows up into the name area instead.
local RETAIL_RAISE = { reduced = 8, big = 12 }

local function ReducedSuffix()
    return BBF.BigHealthbarReduced(PlayerFrame) and "-Reduced" or ""
end

-- Hide PlayerFrame Mana on the portrait frame: the mana slot merges into the health box.
local MANA_SPAN = MANABAR_HEIGHT + BAR_GAP

function BBF.PlayerManaHiddenArt()
    local db = BetterBlizzFramesDB
    return db.hideUnitFramePlayerMana and not db.classicFrames and not BBF.ClassicStyleAddon()
        and not BBF.HasNoPortrait("player") and true or false
end

function BBF.PlayerNameBorderRemoved()
    local db = BetterBlizzFramesDB
    return db.removeNameBorder and db.removeNameBorderPlayer and not db.classicFrames and not BBF.ClassicStyleAddon() and not BBF.HasNoPortrait("player")
        and not BBF.BigPlayerHealthbar() and not RetailOn("player") and true or false
end

local function RetailMode()
    return RetailOn("player")
end

local function CustomPlayerArt()
    return BBF.BigPlayerHealthbar() or BBF.PlayerManaHiddenArt() or BBF.PlayerNameBorderRemoved()
end

local function NoManaSuffix()
    return BBF.PlayerManaHiddenArt() and "-NoMana" or ""
end

local function RetailArtSuffix()
    local suffix = ""
    if BBF.BigPlayerHealthbar() then
        suffix = "-BigHealthbar" .. (BBF.BigHealthbarReduced(PlayerFrame) and "-Reduced" or "")
    end
    return suffix .. NoManaSuffix()
end

function BBF.PlayerBigRaise()
    if not RetailMode() or not BBF.BigPlayerHealthbar() then return 0 end
    return BBF.BigHealthbarReduced(PlayerFrame) and RETAIL_RAISE.reduced or RETAIL_RAISE.big
end

local function MirrorArtName()
    local suffix = RetailArtSuffix()
    if suffix == "" then return end
    return "Target" .. suffix
end

function BBF.MirrorPlayerTargetArt(flash)
    if flash then
        return RETAIL_TEX .. "Target-InCombat" .. RetailArtSuffix() .. ".png"
    end
    local name = MirrorArtName()
    return name and RETAIL_TEX .. name .. ".png"
end

function BBF.SetMirrorPlayerFrameTexture()
    if not SymmetricOn() then return end
    local frameTexture = PlayerFrame.PlayerFrameContainer.FrameTexture
    if frameTexture.bbfMirrorChanging then return end
    frameTexture.bbfMirrorChanging = true
    local art = BBF.MirrorPlayerTargetArt()
    if art then
        frameTexture:SetTexture(art)
        frameTexture:SetTexCoord(1, 0, 0, 1)
    else
        BBF.SetRetailArt(frameTexture, "Target-PortraitOn", true)
    end
    frameTexture:SetSize(192, 67)
    frameTexture.bbfMirrorChanging = false
end

function BBF.SetMirrorPlayerAltFrameTexture()
    if not SymmetricOn() then return end
    local db = BetterBlizzFramesDB
    local container = PlayerFrame.PlayerFrameContainer
    local altTex = container.AlternatePowerFrameTexture
    local art = BBF.MirrorPlayerTargetArt()
    altTex:ClearAllPoints()
    if art and not BBF.HidePlayerSecondResource() and BBF.BigPlayerHealthbar() then
        altTex:SetTexture(RETAIL_TEX .. MirrorArtName() .. "-Alt.png")
        altTex:SetTexCoord(0, 1, 0, 1)
        altTex:SetAllPoints(container.FrameTexture)
        return
    end
    if BBF.HidePlayerSecondResource() then
        if art then
            altTex:SetTexture(art)
            altTex:SetTexCoord(1, 0, 0, 1)
        else
            BBF.SetRetailArt(altTex, "Target-PortraitOn", true)
        end
        altTex:SetAllPoints(container.FrameTexture)
        return
    end
    altTex:SetTexture(BLIZZ_TEX .. "UI-HUD-UnitFrame-Target-PortraitOn-Alt" .. (art and "-NoMana" or "") .. ".png")
    altTex:SetTexCoord(0, 1, 0, 1)
    altTex:SetSize(192, 67)
    altTex:SetPoint("CENTER")
end

local function SetContainerPoint(hpContainer, xOffset, yOffset)
    local point, relativeTo, relativePoint, x, y = hpContainer:GetPoint()
    hpContainer:SetPoint(point, relativeTo, relativePoint, xOffset or x, yOffset or y)
end

local function GetHealthBits()
    local hpContainer = PlayerFrame_GetHealthBarContainer()
    return hpContainer, hpContainer.HealthBar, hpContainer.HealthBarMask
end

local function IsEnabled()
    return BBF.BigPlayerHealthbar()
end

local function SetHealthTextOffset(hpContainer, y)
    hpContainer.HealthBarText:SetPoint("CENTER", hpContainer, "CENTER", 0, y)
    hpContainer.LeftText:SetPoint("LEFT", hpContainer, "LEFT", 2, y)
    hpContainer.RightText:SetPoint("RIGHT", hpContainer, "RIGHT", -2, y)
end

local function SetDefaultManaShown(shown)
    local manaBarArea = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea
    BBF.SetManaBarHidden(manaBarArea.ManaBar, not shown, manaBarArea)
end

function BBF.GetPlayerFrameArtTexture()
    if BBF.BigPlayerHealthbar() then
        return FOREVER_TEX .. "Player-PortraitOn-BigHealthbar" .. ReducedSuffix() .. NoManaSuffix() .. ".png"
    end
    if BBF.PlayerNameBorderRemoved() then
        return FOREVER_TEX .. "Player-PortraitOn-NoNameBg" .. NoManaSuffix() .. ".png"
    end
    return FOREVER_TEX .. "Player-PortraitOn-NoMana.png"
end

local function SetDefaultFrameTexture(atlas)
    if SymmetricOn() then return end
    if CustomPlayerArt() then
        PlayerFrame.PlayerFrameContainer.FrameTexture:SetTexture(BBF.GetPlayerFrameArtTexture())
        return
    end
    PlayerFrame.PlayerFrameContainer.FrameTexture:SetAtlas(atlas)
end

function BBF.UpdatePlayerAltFrameArt()
    local db = BetterBlizzFramesDB
    if db.classicFrames or SymmetricOn() then return end
    local big = BBF.BigPlayerHealthbar()
    local noMana = BBF.PlayerManaHiddenArt()
    local container = PlayerFrame.PlayerFrameContainer
    local altTex = container.AlternatePowerFrameTexture
    local noName = BBF.PlayerNameBorderRemoved()
    altTex:ClearAllPoints()
    if RetailMode() then
        altTex:SetSize(198, 74)
        altTex:SetPoint("CENTER", 0, -1.5)
    else
        altTex:SetAllPoints(container.FrameTexture)
    end
    altTex.bbfPixelRounded = true
    altTex:SetRoundLayoutToNearestPixel(true)
    if not big and not noMana and not noName and RetailMode() then
        if altTex.bbfBigArt then
            altTex.bbfBigArt = nil
            altTex:SetAtlas(BBF.HidePlayerSecondResource() and "UI-HUD-UnitFrame-Player-PortraitOn" or "UI-HUD-UnitFrame-Player-PortraitOn-ClassResource")
        end
        return
    end
    altTex.bbfBigArt = true
    if not big and not noMana and not noName and BBF.HidePlayerSecondResource() then
        altTex:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn")
    elseif not big and not noMana and not noName then
        altTex:SetTexture(FOREVER_TEX .. "Player-PortraitOn-ClassResource.png")
    elseif BBF.HidePlayerSecondResource() then
        altTex:SetTexture(BBF.GetPlayerFrameArtTexture())
    elseif big then
        altTex:SetTexture(FOREVER_TEX .. "Player-PortraitOn-ClassResource-BigHealthbar" .. ReducedSuffix() .. NoManaSuffix() .. ".png")
    else
        altTex:SetTexture(FOREVER_TEX .. "Player-PortraitOn-ClassResource" .. (noName and "-NoNameBg" or "") .. NoManaSuffix() .. ".png")
    end
end

local function ClassicCombatGlowOn()
    return BetterBlizzFramesDB.classicCombatGlow and PlayerFrame.state == "player"
        and not RetailMode() and not SymmetricOn()
end

-- Classic Style Combat Glow: one outline per frame silhouette.
-- The glow canvas is the 198x71 frame art plus room for the fade on every side.
local CLASSIC_GLOW_PAD = 5
local CLASSIC_GLOW_WIDTH = 198 + CLASSIC_GLOW_PAD * 2
local CLASSIC_GLOW_HEIGHT = 71 + CLASSIC_GLOW_PAD * 2
function BBF.ClassicStealthGlowOn()
    return not BetterBlizzFramesDB.classicFrames and not BBF.HasNoPortrait("player") and not RetailMode() and not SymmetricOn()
end

local function AltFrameArtShown()
    return PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture:IsShown() and not BBF.HidePlayerSecondResource()
end

function BBF.SetClassicPlayerGlow(tex)
    local alt = AltFrameArtShown()
    local suffix = ""
    if BBF.BigPlayerHealthbar() then
        suffix = ReducedSuffix()
    elseif BBF.PlayerNameBorderRemoved() then
        suffix = "-NoNameBg"
    end
    tex:SetTexture(FOREVER_TEX .. "Player-PortraitOn-" .. (alt and "ClassResource-" or "") .. "Status-Classic" .. suffix .. ".png")
    tex:SetSize(CLASSIC_GLOW_WIDTH, CLASSIC_GLOW_HEIGHT + (alt and 3 or 0))
    tex:SetTexCoord(0, 1, 0, 1)
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", PlayerFrame.PlayerFrameContainer, "TOPLEFT", 17 - CLASSIC_GLOW_PAD, -14 + CLASSIC_GLOW_PAD)
    tex:SetBlendMode("ADD")
end

-- Rest/combat glow: the stock line sits on the name divider, which crosses the big health bar.
local function UpdatePlayerStatusTexture()
    local db = BetterBlizzFramesDB
    local status = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture
    if db.classicFrames then return end
    if BBF.HasNoPortrait("player") or UNIT_FRAME_SHOW_HEALTH_ONLY then return end
    if ClassicCombatGlowOn() then
        status.bbfClassicGlow = true
        BBF.SetClassicPlayerGlow(status)
        return
    elseif status.bbfClassicGlow then
        status.bbfClassicGlow = nil
        status:SetBlendMode("BLEND")
        status:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Status", TextureKitConstants.UseAtlasSize)
    end
    if PlayerFrame.state ~= "player" then return end
    if SymmetricOn() then
        BBF.PlaceSymmetricStatus()
        return
    end
    if RetailMode() then
        status:SetPoint("TOPLEFT", PlayerFrame.PlayerFrameContainer, "TOPLEFT", 18, -14)
        if BBF.BigPlayerHealthbar() then
            status.bbfBigStatus = true
            status:SetTexture(RETAIL_TEX .. "Player-Status-BigHealthbar" .. (BBF.BigHealthbarReduced(PlayerFrame) and "-Reduced" or "") .. ".png")
            status:SetTexCoord(0, 1, 0, 1)
            status:SetSize(196, 71)
        elseif status.bbfBigStatus then
            status.bbfBigStatus = nil
            status:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Status", TextureKitConstants.UseAtlasSize)
        end
        return
    end
    if BBF.BigPlayerHealthbar() then
        status.bbfBigStatus = true
        status:SetTexture(FOREVER_TEX .. "Player-PortraitOn-Status-BigHealthbar" .. ReducedSuffix() .. ".png")
        status:SetTexCoord(0, 1, 0, 1)
        status:SetSize(198, 71)
    elseif status.bbfBigStatus then
        status.bbfBigStatus = nil
        status:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Status", TextureKitConstants.UseAtlasSize)
    end
end

function BBF.UpdatePlayerFrameFlash()
    if BBF.ClassicStyleAddon() then return end
    if not BBF.hookedPlayerFrameFlash then
        BBF.hookedPlayerFrameFlash = true
        hooksecurefunc("PlayerFrame_ToPlayerArt", BBF.UpdatePlayerFrameFlash)
        hooksecurefunc("PlayerFrame_UpdateFlashTextureVisuals", BBF.UpdatePlayerFrameFlash)
        hooksecurefunc("PlayerFrame_UpdateStatusTextureVisuals", UpdatePlayerStatusTexture)
        local altTex = PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture
        local function RefreshClassicGlow()
            local main = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
            if PlayerFrame.PlayerFrameContainer.FrameFlash.bbfClassicGlow then
                BBF.SetClassicPlayerGlow(PlayerFrame.PlayerFrameContainer.FrameFlash)
            end
            if main.StatusTexture.bbfClassicGlow then
                BBF.SetClassicPlayerGlow(main.StatusTexture)
            end
        end
        hooksecurefunc(altTex, "Show", RefreshClassicGlow)
        hooksecurefunc(altTex, "Hide", RefreshClassicGlow)
        hooksecurefunc(altTex, "SetShown", RefreshClassicGlow)
        hooksecurefunc(altTex, "Show", BBF.UpdatePlayerFrameFlash)
        hooksecurefunc(altTex, "Hide", BBF.UpdatePlayerFrameFlash)
        hooksecurefunc(altTex, "SetShown", BBF.UpdatePlayerFrameFlash)
    end
    UpdatePlayerStatusTexture()
    local db = BetterBlizzFramesDB
    local container = PlayerFrame.PlayerFrameContainer
    local flash = container.FrameFlash
    if db.classicFrames then return end
    if BBF.HasNoPortrait("player") or UNIT_FRAME_SHOW_HEALTH_ONLY then return end
    if ClassicCombatGlowOn() then
        flash.bbfClassicGlow = true
        BBF.SetClassicPlayerGlow(flash)
        return
    elseif flash.bbfClassicGlow then
        flash.bbfClassicGlow = nil
        flash:SetBlendMode("BLEND")
        flash:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-InCombat", TextureKitConstants.UseAtlasSize)
        flash:ClearAllPoints()
        flash:SetPoint("CENTER", container, "CENTER", 0, 0)
    end
    if PlayerFrame.state ~= "player" then return end
    if SymmetricOn() then
        BBF.PlaceSymmetricThreat()
        return
    end
    if RetailMode() then
        local showAlt = container.AlternatePowerFrameTexture:IsShown() and not BBF.HidePlayerSecondResource()
        if showAlt then
            flash:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-ClassResource-InCombat", TextureKitConstants.UseAtlasSize)
            flash:SetPoint("CENTER", container, "CENTER", -2, 0.5)
        else
            flash:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-InCombat", TextureKitConstants.UseAtlasSize)
            flash:SetPoint("CENTER", container, "CENTER", -1.5, 1)
        end
        local suffix = RetailArtSuffix()
        if suffix ~= "" then
            flash:SetTexture(RETAIL_TEX .. "Player-" .. (showAlt and "ClassResource-InCombat" or "InCombat") .. suffix .. ".png")
            flash:SetTexCoord(0, 1, 0, 1)
        end
        return
    end
    if BBF.BigPlayerHealthbar() then
        -- The glow has nothing below the old name divider, so one file covers the ClassResource frame too.
        flash:SetTexture(FOREVER_TEX .. "Player-PortraitOn-InCombat-BigHealthbar" .. ReducedSuffix() .. ".png")
        flash:SetTexCoord(0, 1, 0, 1)
        flash:SetSize(198, 71)
        flash:SetPoint("CENTER", container, "CENTER", 0, 0)
        return
    end
    local showAltBar = container.AlternatePowerFrameTexture:IsShown() and not BBF.HidePlayerSecondResource()
    if showAltBar then
        flash:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-ClassResource-InCombat", TextureKitConstants.UseAtlasSize)
        flash:SetPoint("CENTER", container, "CENTER", 0, 0)
    elseif BBF.PlayerNameBorderRemoved() then
        flash:SetTexture(FOREVER_TEX .. "Player-PortraitOn-InCombat-NoNameBg.png")
        flash:SetTexCoord(0, 1, 0, 1)
        flash:SetSize(198, 71)
        flash:SetPoint("CENTER", container, "CENTER", 0, 0)
    else
        flash:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-InCombat", TextureKitConstants.UseAtlasSize)
        flash:SetPoint("CENTER", container, "CENTER", 0, 0)
    end
end

function BBF.UpdateClassicCombatGlow()
    BBF.UpdatePlayerFrameFlash()
    BBF.UpdateTargetPlayerArt(TargetFrame)
    if FocusFrame then
        BBF.UpdateTargetPlayerArt(FocusFrame)
    end
    BBF.UpdateNoPortraitClassicGlow()
end

local function ShiftGroupIcons(raise)
    local contextual = PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual
    BBF.ShiftRegionY(contextual and contextual.RoleIcon, raise)
end

local function PlayerArtTexture()
    local container = PlayerFrame.PlayerFrameContainer
    if container.AlternatePowerFrameTexture:IsShown() then
        return container.AlternatePowerFrameTexture
    end
    return container.FrameTexture
end

function BBF.UpdateRetailPlayerMasks()
    if not RetailMode() or PlayerFrame.state == "vehicle" then return end
    local tex = PlayerArtTexture()
    local _, _, healthMask = GetHealthBits()
    BBF.MaskRetailSlot(healthMask, tex, "health")
    local manaBar = PlayerFrame_GetManaBar()
    if tex == PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture and not SymmetricOn() then
        manaBar.ManaBarMask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        manaBar.ManaBarMask:ClearAllPoints()
        manaBar.ManaBarMask:SetAllPoints(manaBar)
    else
        BBF.MaskRetailSlot(manaBar.ManaBarMask, tex, "mana")
    end
    local alt = PlayerFrame.AltManaBarBBF
    if alt and alt.bbfRetailMask then
        BBF.MaskRetailAltManaBar(alt)
    end
end

function BBF.MaskRetailAltManaBar(bar)
    local tex = PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture
    bar.ManaBarMask:ClearAllPoints()
    if SymmetricOn() then
        bar.ManaBarMask:SetTexture(RETAIL_TEX .. "base\\Target-BigHealthbar-Alt-PM.png", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        bar.ManaBarMask:SetAllPoints(tex)
        return
    end
    local _, _, _, root = BBF.RetailSlotInfo(tex)
    bar.ManaBarMask:SetTexture(root .. "Player-ClassResource-AltManaPM.png", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    bar.ManaBarMask:SetAllPoints(tex)
end

local function SetRetailPortraitMask(retail)
    local container = PlayerFrame.PlayerFrameContainer
    local mask = container.PlayerPortraitMask
    if retail and not SymmetricOn() then
        mask.bbfRetailMask = true
        mask:SetTexture(BBF.RetailBaseFile("Player-PortraitMask"), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:ClearAllPoints()
        mask:SetAllPoints(container.FrameTexture)
    elseif mask.bbfRetailMask and not SymmetricOn() then
        mask.bbfRetailMask = nil
        mask:SetAtlas("UI-HUD-UnitFrame-Player-Portrait-Mask")
        mask:ClearAllPoints()
        mask:SetPoint("TOPLEFT", container, "TOPLEFT", 24, -19)
        mask:SetSize(60, 60)
    end
end

local function RetailBarLayout()
    local hpContainer, healthBar, mask = GetHealthBits()
    SetDefaultManaShown(not BBF.PlayerManaHiddenArt())
    SetDefaultFrameTexture("UI-HUD-UnitFrame-Player-PortraitOn")
    BBF.UpdatePlayerAltFrameArt()
    BBF.SetMirrorPlayerFrameTexture()
    BBF.SetMirrorPlayerAltFrameTexture()
    BBF.UpdatePlayerFrameFlash()
    SetRetailPortraitMask(true)
    local tex = PlayerArtTexture()
    local manaBar = PlayerFrame_GetManaBar()
    if not BBF.FitRetailBars(tex, hpContainer, mask, manaBar, manaBar.ManaBarMask) then return end
    healthBar:ClearAllPoints()
    healthBar:SetAllPoints(hpContainer)
    local altBar = PlayerFrame_GetAlternatePowerBar()
    if altBar and BBF.FitRetailSlot(altBar, tex, "power") then
        BBF.MaskRetailSlot(altBar.PowerBarMask, tex, "power")
    end
    BBF.UpdateRetailPlayerMasks()
    local raise = BBF.PlayerBigRaise()
    ShiftGroupIcons(raise)
    if not BBF.ApplyStatusTexts(PlayerFrame) then
        SetHealthTextOffset(hpContainer, BetterBlizzFramesDB.biggerHealthbarsNameInside and -6 or 0)
    end
end

local function GrowBar()
    local hpContainer, healthBar, mask = GetHealthBits()
    if BetterBlizzFramesDB.classicFrames then
        local hideMana = BetterBlizzFramesDB.hideUnitFramePlayerMana
        local height = hideMana and 39 or 29
        SetContainerPoint(hpContainer, nil, -34)
        hpContainer:SetSize(120, height)
        healthBar:SetSize(120, height)
        healthBar:ClearAllPoints()
        healthBar:SetPoint("TOPLEFT", hpContainer, "TOPLEFT", 0, 3)
        BBF.MaskClassicPlayerHealth()
        BBF.UpdatePlayerOvershieldAnchor()
        BBF.SizeClassicPlayerMana()
        return
    end
    if RetailMode() then
        if PlayerFrame.state == "vehicle" then
            SetRetailPortraitMask(false)
        else
            RetailBarLayout()
        end
        return
    end
    hpContainer:SetHeight(HEALTHBAR_HEIGHT_GROWN)
    healthBar:SetHeight(HEALTHBAR_HEIGHT_GROWN)
    if not BBF.HasNoPortrait("player") then
        hpContainer:SetWidth(124)
        healthBar:SetWidth(124)
        SetDefaultManaShown(not BBF.PlayerManaHiddenArt())
        SetDefaultFrameTexture("UI-HUD-UnitFrame-Player-PortraitOn")
        BBF.UpdatePlayerAltFrameArt()
        BBF.UpdatePlayerFrameFlash()
        local reduced = BBF.BigHealthbarReduced(PlayerFrame) and REDUCED_HEIGHT or 0
        local noMana = BBF.PlayerManaHiddenArt() and MANA_SPAN or 0
        if reduced == 0 then
            SetContainerPoint(hpContainer, XL_CONTAINER_X, -46.5)
            hpContainer:SetSize(XL_WIDTH, HEALTHBAR_HEIGHT_GROWN + 0.5)
            healthBar:SetWidth(XL_WIDTH)
        else
            SetContainerPoint(hpContainer, REDUCED_CONTAINER_X, CAMELOT_CONTAINER_Y)
        end
        healthBar:ClearAllPoints()
        local barY, barHeight = 10, 25
        if reduced == 0 then
            barY, barHeight = 18.5, 32.5
        end
        healthBar:SetPoint("TOPLEFT", hpContainer, "TOPLEFT", 0, barY)
        healthBar:SetHeight(barHeight + noMana)
        mask:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health-Mask", true)
        local maskX, maskY, maskHeight, maskWidth = -1.5, 23.5, 78.8, 128.8
        if reduced > 0 then
            maskX, maskY, maskHeight, maskWidth = -1.5, 17.5, 59, 128.5
            if noMana > 0 then maskX, maskY, maskHeight, maskWidth = -1.5, 25, 85, 128.5 end
        elseif noMana > 0 then
            maskX, maskY, maskHeight, maskWidth = -1.2, 31.5, 105.8, 128.5
        end
        mask:SetPoint("TOPLEFT", healthBar, "TOPLEFT", maskX, maskY)
        mask:SetSize(maskWidth, maskHeight)
        if BetterBlizzFramesDB.biggerHealthbarsNameInside then
            SetHealthTextOffset(hpContainer, (reduced > 0 and 6 or 7) - noMana / 2)
        else
            SetHealthTextOffset(hpContainer, 15.5 - reduced / 2 - noMana / 2)
        end
        return
    end
    if PlayerFrame.state == "vehicle" then
        mask:SetSize(184, 46)
    else
        BBF.ApplyNoPortraitBigPlayerMask()
    end
end

local function RestoreBar()
    local hpContainer, healthBar, mask = GetHealthBits()
    if BetterBlizzFramesDB.classicFrames then
        SetContainerPoint(hpContainer, nil, -44)
        hpContainer:SetSize(124, CAMELOT_CONTAINER_HEIGHT)
        healthBar:SetWidth(124)
        BBF.SquishClassicPlayerHealth()
        BBF.UpdatePlayerOvershieldAnchor()
        BBF.SizeClassicPlayerMana()
        return
    end
    if RetailMode() then
        if PlayerFrame.state == "vehicle" then
            SetRetailPortraitMask(false)
        else
            RetailBarLayout()
        end
        return
    end
    local noPortrait = BBF.HasNoPortrait("player")
    hpContainer:SetHeight(noPortrait and HEALTHBAR_HEIGHT or CAMELOT_CONTAINER_HEIGHT)
    healthBar:SetHeight(noPortrait and HEALTHBAR_HEIGHT or CAMELOT_BAR_HEIGHT)
    if BetterBlizzFramesDB.noPortraitPixelBorder and BBF.HasNoPortrait("player") then
        BBF.UpdatePlayerPixelBorderSize()
        return
    end
    if not BBF.HasNoPortrait("player") then
        if BBF.PlayerManaHiddenArt() then
            SetContainerPoint(hpContainer, NOMANA_CONTAINER_X, NOMANA_CONTAINER_Y)
        else
            SetContainerPoint(hpContainer, CAMELOT_CONTAINER_X, CAMELOT_CONTAINER_Y)
        end
        SetDefaultManaShown(not BBF.PlayerManaHiddenArt())
        SetDefaultFrameTexture("UI-HUD-UnitFrame-Player-PortraitOn")
        BBF.UpdatePlayerAltFrameArt()
        BBF.UpdatePlayerFrameFlash()
        healthBar:ClearAllPoints()
        mask:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health-Mask", true)
        if BBF.PlayerManaHiddenArt() then
            hpContainer:SetSize(125, 39)
            healthBar:SetPoint("TOPLEFT", hpContainer, "TOPLEFT", 0, 6)
            healthBar:SetSize(125, 39)
            SetHealthTextOffset(hpContainer, -MANA_SPAN / 2)
            mask:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -2, 12)
            mask:SetSize(129.5, 62.6)
            return
        end
        hpContainer:SetWidth(124)
        healthBar:SetWidth(124)
        healthBar:SetPoint("TOPLEFT", hpContainer, "TOPLEFT", 0, 3)
        SetHealthTextOffset(hpContainer, 0)
        mask:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -2, 6)
        mask:SetSize(128, 33)
        return
    end
    BBF.ApplyNoPortraitPlayerMask()
end
local function PlayerMaskOffset()
    if not BBF.HasNoPortrait("player") or BetterBlizzFramesDB.noPortraitPixelBorder then return end
    if PlayerFrame.state == "vehicle" then
        local _, healthBar, mask = GetHealthBits()
        mask:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -30, 10)
        return
    end
    BBF.ApplyNoPortraitBigPlayerMask()
end
local function VehicleMaskOffset()
    if not BBF.HasNoPortrait("player") or BetterBlizzFramesDB.noPortraitPixelBorder then return end
    local _, healthBar, mask = GetHealthBits()
    mask:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -34, 10)
end
local function UpdateClassicArt()
    if not BetterBlizzFramesDB.classicFrames then return end
    BBF.PlayerReputationColor()
    if UnitHasVehiclePlayerFrameUI("player") then return end
    BBF.UpdateClassicPlayerArt()
    BBF.SetCenteredNamesCaller()
end
local function Apply()
    if not IsEnabled() then
        if (BBF.PlayerManaHiddenArt() or RetailMode()) and PlayerFrame.state ~= "vehicle" then
            if InCombatLockdown() then
                BBF.RunAfterCombat(Apply)
                return
            end
            RestoreBar()
        end
        return
    end
    if InCombatLockdown() then
        BBF.RunAfterCombat(Apply)
        return
    end
    UpdateClassicArt()
    BBF.UpdateNoPortraitManaVisibility()
    GrowBar()
    PlayerMaskOffset()
    if BBF.HasNoPortrait("player") then
        BBF.UpdateNoPortraitText(PlayerFrame, "player")
    end
end

local vehicleExitListener
local vehicleEnterListener
local function KeepClassBarInVehicle(bar)
    if not UnitInVehicle("player") or PlayerVehicleHasComboPoints() or bar.hiddenByPersonalResourceDisplay then return end
    local showBar = bar.resourceBarMixin.Setup(bar)
    if bar.shouldShowBarFunc then
        showBar = bar.shouldShowBarFunc(bar)
    end
    if not showBar then return end
    bar.unit = "player"
    bar:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
    bar:RegisterUnitEvent("UNIT_MAXPOWER", "player")
    bar:RegisterUnitEvent("UNIT_POWER_POINT_CHARGE", "player")
    bar:HandleBarSetup()
end

local function HookClassBar()
    local bar = PlayerFrame.classPowerBar
    if not bar or bar.bbfVehicleHooked then return end
    bar.bbfVehicleHooked = true
    hooksecurefunc(bar, "Setup", KeepClassBarInVehicle)
    KeepClassBarInVehicle(bar)
end

function BBF.KeepPlayerFrameArt()
    PlayerFrame:UnregisterEvent("UNIT_ENTERED_VEHICLE")
    PlayerFrame:UnregisterEvent("UNIT_EXITING_VEHICLE")
    if not vehicleEnterListener then
        vehicleEnterListener = CreateFrame("Frame")
        vehicleEnterListener:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player")
        vehicleEnterListener:SetScript("OnEvent", HookClassBar)
        hooksecurefunc("PlayerFrame_ToVehicleArt", BBF.KeepPlayerFrameArt)
    end
    if PlayerFrame.state == "vehicle" then
        PlayerFrame:RegisterEvent("UNIT_EXITED_VEHICLE")
        if not vehicleExitListener then
            vehicleExitListener = CreateFrame("Frame")
            vehicleExitListener:SetScript("OnEvent", function(self)
                self:UnregisterAllEvents()
                RunNextFrame(BBF.KeepPlayerFrameArt)
            end)
        end
        vehicleExitListener:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player")
        return
    end
    PlayerFrame:UnregisterEvent("UNIT_EXITED_VEHICLE")
end

function BBF.UnregisterPlayerFrameArtEvents()
    BBF.KeepPlayerFrameArt()
    if AlternatePowerBar then
        AlternatePowerBar:UnregisterEvent("UNIT_DISPLAYPOWER")
    end
end

local hooked = false
local function EnsureHooks()
    if hooked then
        return
    end
    hooked = true
    hooksecurefunc(BBF, "noPortraitModes", function()
        if BBF.BigPlayerHealthbar() then
            C_Timer.After(0, Apply)
        end
    end)
    hooksecurefunc("PlayerFrame_ToPlayerArt", Apply)
    hooksecurefunc("PlayerFrame_ToVehicleArt", function()
        Apply()
        VehicleMaskOffset()
    end)
    hooksecurefunc("PlayerFrame_UpdateHealthBarVisuals", function()
        if RetailMode() then Apply() end
    end)
    hooksecurefunc("PlayerFrame_UpdateManaBarVisuals", function()
        if RetailMode() then
            Apply()
            BBF.UpdateRetailPlayerMasks()
        end
    end)
    local container = PlayerFrame.PlayerFrameContainer
    hooksecurefunc(container.FrameTexture, "SetAtlas", function()
        BBF.SetMirrorPlayerFrameTexture()
    end)
    hooksecurefunc(container.AlternatePowerFrameTexture, "SetAtlas", function()
        BBF.SetMirrorPlayerAltFrameTexture()
    end)
    hooksecurefunc(container.FrameTexture, "SetAtlas", function(_, atlas)
        if atlas ~= "UI-HUD-UnitFrame-Player-PortraitOn" or not CustomPlayerArt() then return end
        if BetterBlizzFramesDB.classicFrames or BBF.HasNoPortrait("player") then return end
        SetDefaultFrameTexture(atlas)
    end)
    hooksecurefunc(container.AlternatePowerFrameTexture, "SetAtlas", function(_, atlas)
        if atlas ~= "UI-HUD-UnitFrame-Player-PortraitOn-ClassResource" or (RetailMode() and not CustomPlayerArt()) then return end
        if BBF.HasNoPortrait("player") then return end
        BBF.UpdatePlayerAltFrameArt()
    end)
    if BBF.HasNoPortrait("player") then
        BBF.UnregisterPlayerFrameArtEvents()
    end
end

local function RefreshHealthbarTexture()
    if not BBF.customTexturesReady then return end
    if not BetterBlizzFramesDB.classicFrames then return end
    if not BBF.UnitFrameTextureOn("health") then return end
    BBF.UpdateCustomTextures()
end

function BBF.UpdateBigPlayerHealthbar()
    BBF.PlayerReputationColor()
    if BBF.ClassicStyleAddon() then return end
    BBF.UpdatePlayerManaHeight()
    if IsEnabled() then
        EnsureHooks()
        if not InCombatLockdown() then
            BBF.UnregisterPlayerFrameArtEvents()
        end
        Apply()
        RefreshHealthbarTexture()
        return
    end

    if InCombatLockdown() then
        BBF.RunAfterCombat(BBF.UpdateBigPlayerHealthbar)
        return
    end
    if CustomPlayerArt() or RetailMode() then
        EnsureHooks()
    end
    RestoreBar()

    BBF.UpdateNoPortraitManaVisibility()
    UpdateClassicArt()
    RefreshHealthbarTexture()
    if BBF.HasNoPortrait("player") then
        BBF.UpdateNoPortraitText(PlayerFrame, "player")
    end
end
