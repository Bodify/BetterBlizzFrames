local FRAME_FADE_IN = 0.3
local HIGHLIGHT_FADE_IN = 0.4
local SHINE_FADE_IN = 0.3
local SHINE_FADE_OUT = 0.4
local COMBO_TEXTURE = 130973

local POINT_OFFSETS = {
    { 0, 0 },
    { 7, -8 },
    { 12, -18 },
    { 14, -29 },
    { 13, -40 },
}

BBF.LEGACY_COMBO_HIGHLIGHT_FADE_IN = HIGHLIGHT_FADE_IN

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
    local db = BetterBlizzFramesDB
    local class = UnitClassBase("player")
    if class == "ROGUE" or class == "DRUID" then
        return db.enableLegacyComboPoints and not db.foreverComboPoints and true or false
    end
    return db.enableLegacyComboPointsMulticlass and true or false
end

local frame

local function CreateLegacyComboFrame()
    frame = CreateFrame("Frame", "BBFLegacyComboFrame", TargetFrame)
    frame:SetFrameStrata("MEDIUM")
    frame:SetToplevel(true)
    frame:SetSize(256, 32)
    frame:SetPoint("TOPRIGHT", TargetFrame, "TOPRIGHT", -26, -13)
    frame:SetAlpha(0)
    frame:Hide()
    frame.ComboPoints = {}
    frame.unit = "player"
    BBF.LegacyComboFrame = frame

    for i, offset in ipairs(POINT_OFFSETS) do
        local point = CreateFrame("Frame", nil, frame)
        point:SetSize(12, 12)
        point:SetPoint("TOPRIGHT", frame, "TOPRIGHT", offset[1], offset[2])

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

    local comboPoints = BBF.resourceTest and self.maxComboPoints or GetComboPoints(self.unit, "target")

    if comboPoints > 0 then
        if not self:IsShown() then
            self:Show()
            BBF.UIFrameFadeIn(self, FRAME_FADE_IN)
        end

        for i = 1, self.maxComboPoints do
            local point = self.ComboPoints[i]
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
                point.Highlight:SetAlpha(0)
                point.Shine:SetAlpha(0)
            end
            point:Show()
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
    self.maxComboPoints = UnitPowerMax(self.unit, Enum.PowerType.ComboPoints)

    for i = 1, #self.ComboPoints do
        self.ComboPoints[i]:Hide()
    end

    Update(self)
end

local function OnEvent(self, event, unit)
    if event == "UNIT_POWER_FREQUENT" then
        if unit == self.unit then
            Update(self)
        end
    elseif event == "UNIT_MAXPOWER" or event == "PLAYER_ENTERING_WORLD" then
        UpdateMax(self)
    else
        Update(self)
    end
end

function BBF.HookLegacyComboUpdate(func)
    table.insert(updateHooks, func)
end

function BBF.UpdateLegacyComboFrame()
    Update(frame)
end

local ringParking = CreateFrame("Frame")
ringParking:Hide()

local comboIgnoreVars = {
    ROGUE = "hidePlayerPowerNoRogue",
    DRUID = "hidePlayerPowerNoDruid",
}

function BBF.ComboPowerHidden()
    local db = BetterBlizzFramesDB
    if not db or not db.hidePlayerPower then return false end
    local var = comboIgnoreVars[UnitClassBase("player")]
    return not (var and db[var])
end

function BBF.UpdateBlizzardComboRing()
    local ring = ComboFrame
    if not ring or ring == frame or not ring.ComboPoints then return end
    local park = (frame and frame.bbfEnabled) or BBF.ComboPowerHidden() or (BBF.ComboPointBarWanted and BBF.ComboPointBarWanted())
    if park then
        if ring:GetParent() ~= ringParking then
            ring:SetParent(ringParking)
        end
    elseif ring:GetParent() == ringParking then
        BBF.ReleaseTargetArtLayer(ring)
        ring:SetParent(TargetFrame)
        ring:SetFrameStrata("MEDIUM")
        ring:SetFrameLevel(500)
        BBF.RaiseBlizzardComboRing()
    end
end

function BBF.RaiseBlizzardComboRing()
    local ring = ComboFrame
    if not ring or ring == frame or not ring.ComboPoints or ring:GetParent() ~= TargetFrame then return end
    if not TargetFrame.ClassicFrame and not TargetFrame.noPortraitMode and not TargetFrame.combatParent then return end
    BBF.RaiseAboveTargetArt(ring, "MEDIUM")
end

BBF.COMBO_NAME_ROW_STEP = 26
BBF.COMBO_NAME_ROW_GAP = 2

function BBF.ComboNameRowAnchor()
    if not TargetFrame.noPortraitMode then return end
    return TargetFrame.bbfName or TargetFrame.name
end

local RING_POINT_SIZE = 20
local RING_BOX = 100
local RING_HIT_INSETS = { 51, 0, 2, 33 }

local function LayoutRingRow(ring)
    if not ring.bbfNameRow then return end
    local maxPoints = ring.maxComboPoints or 0
    local scale = ring.layout and ring.layout.pointScale or 0.6
    ring:SetSize(math.max(maxPoints, 1) * BBF.COMBO_NAME_ROW_STEP * scale, RING_POINT_SIZE * scale)
    for i, point in ipairs(ring.ComboPoints) do
        if i <= maxPoints then
            point:ClearAllPoints()
            point:SetPoint("CENTER", ring, "CENTER", ((maxPoints + 1) / 2 - i) * BBF.COMBO_NAME_ROW_STEP, 0)
        end
    end
end

function BBF.UpdateBlizzardComboRingLayout()
    local ring = ComboFrame
    if not ring or ring == frame or not ring.ComboPoints or not ring.LayoutPointsCircle then return end

    local class = UnitClassBase("player")
    local ownsRing = (class == "ROGUE" or class == "DRUID") and not BBF.ComboPointBar
    local anchor = BBF.ComboNameRowAnchor()

    if not ring.bbfLayoutHooked then
        ring.bbfLayoutHooked = true
        hooksecurefunc(ring, "LayoutPointsCircle", LayoutRingRow)
    end

    if ownsRing then
        ring:SetScale(BetterBlizzFramesDB["classResource" .. class .. "Scale"] or 1)
    end

    ring.bbfNameRow = anchor and true or nil
    if anchor then
        ring:SetHitRectInsets(0, 0, 0, 0)
        ring:ClearAllPoints()
        ring:SetPoint("BOTTOM", anchor, "TOP", 0, BBF.COMBO_NAME_ROW_GAP / ring:GetScale())
    elseif ownsRing then
        ring:SetSize(RING_BOX, RING_BOX)
        ring:SetHitRectInsets(unpack(RING_HIT_INSETS))
    end
    ring:LayoutPointsCircle()

    if ownsRing then
        BBF.resourceFrames[class] = ring
    end
end

function BBF.EnableLegacyComboFrame()
    if not frame then
        CreateLegacyComboFrame()
        frame:SetScript("OnEvent", OnEvent)
        BBF.SetLegacyComboHidden(BBF.ComboPowerHidden())
    end
    if not frame.bbfEnabled then
        frame.bbfEnabled = true
        frame:RegisterEvent("PLAYER_TARGET_CHANGED")
        frame:RegisterEvent("UNIT_POWER_FREQUENT")
        frame:RegisterEvent("UNIT_MAXPOWER")
        frame:RegisterEvent("PLAYER_ENTERING_WORLD")
        if C_EventUtils.IsEventValid("COMBO_TARGET_CHANGED") then
            frame:RegisterEvent("COMBO_TARGET_CHANGED")
        end
        UpdateMax(frame)
    end
    BBF.UpdateBlizzardComboRing()
end

function BBF.DisableLegacyComboFrame()
    if frame and frame.bbfEnabled then
        frame.bbfEnabled = nil
        frame:UnregisterAllEvents()
        frame.maxComboPoints = nil
        frame:Hide()
    end
    BBF.UpdateBlizzardComboRing()
end
