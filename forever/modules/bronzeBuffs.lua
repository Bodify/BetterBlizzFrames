local BORDER_ATLAS = "UI-HUD-ActionBar-IconFrame"
local MASK_ATLAS = "UI-HUD-ActionBar-IconFrame-Mask"
local ICON_SIZE = 30
local BORDER_WIDTH, BORDER_HEIGHT = 31.6, 30.9
local MASK_SIZE = 45

BBF.BRONZE_BUFF_ATLAS = BORDER_ATLAS

function BBF.BronzeBuffsActive()
    local db = BetterBlizzFramesDB
    if not (db.classicFramesBronzeTint and db.classicFramesBronzeTintBuffs) then return false end
    if db.darkModeUi and db.darkModeUiAura then return false end
    if db.pixelBorderAuras or (db.noPortraitModes and db.noPortraitPixelBorder) then return false end
    return not (db.enableMasque and C_AddOns.IsAddOnLoaded("Masque"))
end

function BBF.PlaceBronzeBuffBorder(border, icon)
    border:ClearAllPoints()
    border:SetPoint("TOPLEFT", icon, "TOPLEFT", 0, 0)
    border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", BORDER_WIDTH - ICON_SIZE, ICON_SIZE - BORDER_HEIGHT)
end

function BBF.CreateBronzeBuffMask(button, icon)
    local mask = button:CreateMaskTexture()
    mask:SetAtlas(MASK_ATLAS, false, nil, nil, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetSize(MASK_SIZE, MASK_SIZE)
    mask:SetPoint("CENTER", icon, "CENTER")
    button.bbfBronzeMask = mask
    return mask
end

local function StyleBlizzardBuff(button, active)
    local icon, border = button.Icon, button.bbfBronzeBorder
    if active then
        if not border then
            border = button:CreateTexture(nil, "OVERLAY", nil, 7)
            border:SetAtlas(BORDER_ATLAS)
            BBF.PlaceBronzeBuffBorder(border, icon)
            button.bbfBronzeBorder = border
        end
        border:Show()
        if not button.bbfBronzeMasked then
            button.bbfBronzeMasked = true
            icon:AddMaskTexture(button.bbfBronzeMask or BBF.CreateBronzeBuffMask(button, icon))
        end
    elseif border then
        border:Hide()
        if button.bbfBronzeMasked then
            button.bbfBronzeMasked = nil
            icon:RemoveMaskTexture(button.bbfBronzeMask)
        end
    end
end

local applied = false

function BBF.UpdateBronzeBuffs()
    local active = BBF.BronzeBuffsActive()
    if active == applied then return end
    applied = active
    for _, button in ipairs(BuffFrame.auraFrames) do
        if not button.isAuraAnchor then
            StyleBlizzardBuff(button, active)
        end
    end
    local consolidated = BuffFrame.ConsolidatedBuffs
    if consolidated then
        StyleBlizzardBuff(consolidated, active)
        for _, button in ipairs(consolidated.Tooltip.Auras.auraFrames) do
            StyleBlizzardBuff(button, active)
        end
    end
    BBF.UpdateUserAuraSettings()
    BBF.RefreshAllAuraFrames()
    BBF.StyleToggleAuraIcon()
end
