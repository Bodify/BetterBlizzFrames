local FRAME_FADE_IN = 0.2
local HIGHLIGHT_FADE_IN = 0.3
local SHINE_FADE_IN = 0.2
local SHINE_FADE_OUT = 0.3
local COMBO_TEXTURE = 130973

local POINT_OFFSETS = {
    { -9, 6 },
    { 0, 0 },
    { 7, -8 },
    { 12, -19 },
    { 14, -30 },
    { 12, -41 },
    { 24, -33, 0.6 },
    { 24, -22, 0.6 },
    { 20, -12, 0.6 },
}

BBF.LEGACY_COMBO_HIGHLIGHT_FADE_IN = HIGHLIGHT_FADE_IN

local frame
local updateHooks = {}
local lastComboPoints = 0

local function ShineFadeOut(shine)
    BBF.UIFrameFadeOut(shine, SHINE_FADE_OUT)
end

function BBF.LegacyComboShineFadeIn(shine)
    BBF.UIFrameFade(shine, {
        mode = "IN",
        timeToFade = SHINE_FADE_IN,
        finishedFunc = ShineFadeOut,
        finishedArg1 = shine,
    })
end

function BBF.LegacyCombosOn()
    return BetterBlizzFramesDB.enableLegacyComboPoints and true or false
end

function BBF.GetLegacyComboPoints()
    if not UnitCanAttack("player", "target") then return 0 end
    return UnitPower(PlayerFrame.unit, Enum.PowerType.ComboPoints)
end

local function CreateLegacyComboFrame()
    frame = CreateFrame("Frame", "BBFLegacyComboFrame", TargetFrame)
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetSize(256, 32)
    frame:SetPoint("TOPRIGHT", TargetFrame, "TOPRIGHT", -44, -9)
    frame:SetAlpha(0)
    frame:Hide()
    frame.ComboPoints = {}
    BBF.LegacyComboFrame = frame

    for i, offset in ipairs(POINT_OFFSETS) do
        local point = CreateFrame("Frame", nil, frame)
        point:SetSize(12, 12)
        point:SetPoint("TOPRIGHT", frame, "TOPRIGHT", offset[1], offset[2])
        point:SetAlpha(offset[3] or 1)

        local bg = point:CreateTexture(nil, "BACKGROUND")
        bg:SetTexture(COMBO_TEXTURE)
        bg:SetSize(12, 16)
        bg:SetPoint("TOPLEFT")
        bg:SetTexCoord(0, 0.375, 0, 1)

        local highlight = point:CreateTexture(nil, "ARTWORK")
        highlight:SetTexture(COMBO_TEXTURE)
        highlight:SetSize(8, 16)
        highlight:SetPoint("TOPLEFT", 2, 0)
        highlight:SetTexCoord(0.375, 0.5625, 0, 1)
        point.Highlight = highlight

        local shine = point:CreateTexture(nil, "OVERLAY")
        shine:SetTexture(COMBO_TEXTURE)
        shine:SetBlendMode("ADD")
        shine:SetSize(14, 16)
        shine:SetPoint("TOPLEFT", 0, 4)
        shine:SetTexCoord(0.5625, 1, 0, 1)
        shine:SetAlpha(0)
        point.Shine = shine

        frame.ComboPoints[i] = point
    end
    frame.ComboPoints[1].Highlight:SetAlpha(0)
end

local function Update(self)
    if not self.maxComboPoints then return end

    local comboPoints = BBF.GetLegacyComboPoints()

    if comboPoints > 0 then
        if not self:IsShown() then
            self:Show()
            BBF.UIFrameFadeIn(self, FRAME_FADE_IN)
        end

        local colorblind = C_CVar.GetCVarBool("colorblindMode")
        local comboIndex = self.startComboPointIndex
        for i = 1, self.maxComboPoints do
            local point = self.ComboPoints[comboIndex]
            if not point then break end
            if i <= comboPoints then
                if i > lastComboPoints then
                    BBF.UIFrameFade(point.Highlight, {
                        mode = "IN",
                        timeToFade = HIGHLIGHT_FADE_IN,
                        finishedFunc = BBF.LegacyComboShineFadeIn,
                        finishedArg1 = point.Shine,
                    })
                end
            else
                if colorblind then
                    point:Hide()
                end
                point.Highlight:SetAlpha(0)
                point.Shine:SetAlpha(0)
            end
            if i >= self.extraComboPoints then
                point:SetShown(comboPoints >= i)
            else
                point:Show()
            end
            comboIndex = comboIndex + 1
        end
    else
        self.ComboPoints[1].Highlight:SetAlpha(0)
        self.ComboPoints[1].Shine:SetAlpha(0)
        self:Hide()
    end
    lastComboPoints = comboPoints

    for _, hook in ipairs(updateHooks) do
        hook(self)
    end
end

local function UpdateMax(self)
    self.maxComboPoints = UnitPowerMax(PlayerFrame.unit, Enum.PowerType.ComboPoints)

    if self.maxComboPoints == 6 or self.maxComboPoints == 9 then
        self.startComboPointIndex = 1
        self.extraComboPoints = 7
    else
        self.startComboPointIndex = 2
        self.extraComboPoints = 6
    end

    for _, point in ipairs(self.ComboPoints) do
        point:Hide()
    end

    Update(self)
end

local function OnEvent(self, event, unit)
    if event == "UNIT_POWER_FREQUENT" then
        if unit == PlayerFrame.unit then
            Update(self)
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        Update(self)
    else
        UpdateMax(self)
    end
end

function BBF.HookLegacyComboUpdate(func)
    table.insert(updateHooks, func)
end

function BBF.UpdateLegacyComboFrame()
    Update(frame)
end

function BBF.EnableLegacyComboFrame()
    if not frame then
        CreateLegacyComboFrame()
        frame:SetScript("OnEvent", OnEvent)
    end
    if frame.bbfEnabled then return end
    frame.bbfEnabled = true
    frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    frame:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player", "vehicle")
    frame:RegisterUnitEvent("UNIT_MAXPOWER", "player", "vehicle")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    UpdateMax(frame)
end

function BBF.DisableLegacyComboFrame()
    if not frame or not frame.bbfEnabled then return end
    frame.bbfEnabled = nil
    frame:UnregisterAllEvents()
    frame.maxComboPoints = nil
    frame:Hide()
end
