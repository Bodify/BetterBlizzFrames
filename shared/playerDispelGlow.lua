local DISPEL_TYPES = {
    { name = "Magic", key = "playerDispelGlowMagic" },
    { name = "Curse", key = "playerDispelGlowCurse" },
    { name = "Disease", key = "playerDispelGlowDisease" },
    { name = "Poison", key = "playerDispelGlowPoison" },
    { name = "Bleed", key = "playerDispelGlowBleed" },
}
local MINE_FILTER = "HARMFUL|RAID"
local ANY_FILTER = "HARMFUL|DISPELLABLE"

local containers = {}
local anchor
local active
local enabled
local pending
local hooked

local function ReadArt()
    local flash = PlayerFrame.PlayerFrameContainer.FrameFlash
    local layer, sub = flash:GetDrawLayer()
    local art = {
        atlas = flash:GetAtlas(),
        file = flash:GetTexture(),
        coords = { flash:GetTexCoord() },
        blend = flash:GetBlendMode(),
        layer = layer,
        sub = math.min(sub + 1, 7),
    }
    local key = table.concat({ tostring(art.atlas or art.file), art.blend, layer, art.sub, unpack(art.coords) }, "|")
    return key, art
end

local function SyncAnchor()
    local container = PlayerFrame.PlayerFrameContainer
    local flash = container.FrameFlash
    local parent = flash:GetParent()
    anchor:ClearAllPoints()
    for i = 1, flash:GetNumPoints() do
        local point, rel, relPoint, x, y = flash:GetPoint(i)
        if not rel or rel == parent then rel = container end
        anchor:SetPoint(point, rel, relPoint, x, y)
    end
    anchor:SetSize(flash:GetSize())
end

local function InitGlow(auraFrame, info, art)
    local container = PlayerFrame.PlayerFrameContainer
    auraFrame:SetSize(1, 1)
    auraFrame:SetPoint("CENTER", container, "CENTER")
    auraFrame:SetCancelAuraButtons(nil)
    auraFrame:SetHideTooltipInCombat(true)
    if not InCombatLockdown() then
        auraFrame:SetMouseMotionEnabled(false)
    end

    local host = CreateFrame("Frame", nil, auraFrame)
    host:SetFrameLevel(container:GetFrameLevel())
    host:SetAllPoints(container)

    local tex = host:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(anchor)
    tex:SetTexelSnappingBias(0)
    tex:SetSnapToPixelGrid(false)
    tex:SetVertexColor(AuraUtil.GetAuraBorderColor(info.name):GetRGBA())
    if art.atlas then
        tex:SetAtlas(art.atlas)
    else
        tex:SetTexture(art.file)
    end
    tex:SetTexCoord(unpack(art.coords))
    tex:SetBlendMode(art.blend)
    tex:SetDrawLayer(art.layer, art.sub)
end

local function CreateGlowContainer(art)
    local container = PlayerFrame.PlayerFrameContainer
    local auraContainer = CreateFrame("AuraContainer", nil, container, "CustomAuraContainerTemplate")
    auraContainer:SetSize(1, 1)
    auraContainer:SetPoint("CENTER", container, "CENTER")
    auraContainer:SetEnabled(false)
    if auraContainer.SetEditModePreviewEnabled then
        auraContainer:SetEditModePreviewEnabled(false)
    end
    for _, info in ipairs(DISPEL_TYPES) do
        auraContainer:AddAuraSlot(info.name, MINE_FILTER, {
            candidateFilters = { includeDispelTypes = { [info.name] = true } },
            initializeFrame = function(auraFrame)
                InitGlow(auraFrame, info, art)
            end,
        })
    end
    return auraContainer
end

local function Deactivate()
    if not active then return end
    active:SetEnabled(false)
    active:Hide()
    active = nil
end

local function Activate()
    local db = BetterBlizzFramesDB
    local key, art = ReadArt()
    if active ~= containers[key] then
        Deactivate()
    end
    containers[key] = containers[key] or CreateGlowContainer(art)
    active = containers[key]
    for _, info in ipairs(DISPEL_TYPES) do
        local picked = db[info.key] == true
        active:SetAuraSlotEnabled(info.name, picked or (db.playerDispelGlowMine and db[info.key] ~= "exclude") or false)
        active:SetAuraSlotFilterString(info.name, picked and ANY_FILTER or MINE_FILTER)
    end
    active:SetUnit("player")
    active:SetEnabled(true)
    active:Show()
end

local function FlashChanged()
    if not enabled or pending then return end
    pending = true
    C_Timer.After(0, function()
        pending = nil
        if not enabled then return end
        SyncAnchor()
        Activate()
    end)
end

function BBF.PlayerDispelGlowCaller()
    if not BetterBlizzFramesDB.playerDispelGlow then
        enabled = nil
        Deactivate()
        return
    end
    if not hooked then
        hooked = true
        local container = PlayerFrame.PlayerFrameContainer
        anchor = CreateFrame("Frame", nil, container)
        for _, method in ipairs({ "SetAtlas", "SetTexture", "SetTexCoord", "SetBlendMode", "SetDrawLayer", "SetPoint", "SetAllPoints", "ClearAllPoints", "SetSize", "SetWidth", "SetHeight", "SetParent" }) do
            hooksecurefunc(container.FrameFlash, method, FlashChanged)
        end
    end
    enabled = true
    SyncAnchor()
    Activate()
end
