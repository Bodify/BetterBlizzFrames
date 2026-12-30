local SOUL_FRAGMENT_ART = { "CollapsingStarBackground", "Glow", "Ready", "Deplete", "CollapsingStarDepleteFin" }

function BBF.FitSoulFragmentArt(bar)
    if bar ~= DemonHunterSoulFragmentsBar then return end
    for _, key in ipairs(SOUL_FRAGMENT_ART) do
        bar[key]:SetAllPoints(bar)
    end
end

-- Mana feedback fix
local function ResolveOverlayTexture(overlay)
    if not overlay then return nil end
    if overlay.SetAtlas then return overlay end
    if overlay.Fill and overlay.Fill.SetAtlas then return overlay.Fill end
    return nil
end

local function SyncBarTexture(overlay, src)
    local texture = ResolveOverlayTexture(overlay)
    if not texture then return end
    if texture.bbfTexture then
        texture:SetTexture(texture.bbfTexture)
        return
    end
    local atlas = src:GetAtlas()
    if atlas then
        texture:SetAtlas(atlas, false)
    else
        local file = src:GetTexture()
        if file then
            texture:SetTexture(file)
        end
    end
end

local function SyncFeedbackTexture(bar)
    local src = bar:GetStatusBarTexture()
    if not src then return end
    SyncBarTexture(bar.FeedbackFrame and bar.FeedbackFrame.BarTexture, src)
    SyncBarTexture(bar.ManaCostPredictionBar, src)
end

local function HookFeedback(bar)
    if not bar or bar.bbfFeedbackHooked then return end
    if not bar.FeedbackFrame and not ResolveOverlayTexture(bar.ManaCostPredictionBar) then return end
    bar.bbfFeedbackHooked = true
    hooksecurefunc(bar, "SetStatusBarTexture", SyncFeedbackTexture)
    if bar.FeedbackFrame then
        hooksecurefunc(bar.FeedbackFrame, "Initialize", function()
            SyncFeedbackTexture(bar)
        end)
    end
    SyncFeedbackTexture(bar)
end

function BBF.FixFeedbackTextures()
    local db = BetterBlizzFramesDB
    if not db.tweakExtraBarTextures then return end
    if not db.hideManaFeedback then
        HookFeedback(PlayerFrame and PlayerFrame.manabar)
    end

    if not db.hidePersonalManaFX and not db.hideManaFeedback then
        HookFeedback(PersonalResourceDisplayFrame and PersonalResourceDisplayFrame.PowerBar)
    end
end

-- Heal prediction fix
local healSegments = { "MyHealPredictionBar", "OtherHealPredictionBar", "HealAbsorbBar", "TotalAbsorbBar" }

local function SetSegmentFill(seg, tex, useDefault)
    if not seg or not seg.Fill then return end
    if useDefault and seg.fillAtlas then
        seg.Fill:SetAtlas(seg.fillAtlas, TextureKitConstants.IgnoreAtlasSize)
    else
        seg.Fill:SetTexture(tex)
    end
end

local BAR_TEX = "Interface\\AddOns\\BetterBlizzFrames\\media\\barTextures\\"
local plainSegmentFills = {
    [BAR_TEX .. "BlizzardRetailBarGreen"] = BAR_TEX .. "BlizzardRetailBar",
    [BAR_TEX .. "BlizzardRetailBarCropGreen"] = BAR_TEX .. "BlizzardRetailBarCrop",
    [BAR_TEX .. "BlizzardForeverBarGreen"] = BAR_TEX .. "BlizzardForeverBar",
}

function BBF.SetHealSegmentFills(statusBar, tex)
    if tex then
        tex = plainSegmentFills[tex] or tex
    end
    statusBar.bbfSegmentFill = tex
    for i = 1, #healSegments do
        SetSegmentFill(statusBar[healSegments[i]], tex, not tex)
    end
end

local function SyncHealPredictionBar(bar, overlay, src)
    if bar.bbfSegmentFill then
        SetSegmentFill(overlay, bar.bbfSegmentFill)
    elseif overlay and overlay.fillAtlas and src:GetAtlas() then
        SetSegmentFill(overlay, nil, true)
    else
        SyncBarTexture(overlay, src)
    end
end

local function SyncHealPrediction(bar, myBar, otherBar)
    local src = bar:GetStatusBarTexture()
    if not src then return end
    SyncHealPredictionBar(bar, myBar, src)
    SyncHealPredictionBar(bar, otherBar, src)
end

local function HookHealPrediction(bar, myBar, otherBar)
    if not bar or bar.bbfHealPredictionHooked then return end
    if not ResolveOverlayTexture(myBar) and not ResolveOverlayTexture(otherBar) then return end
    bar.bbfHealPredictionHooked = true
    hooksecurefunc(bar, "SetStatusBarTexture", function()
        SyncHealPrediction(bar, myBar, otherBar)
    end)
    SyncHealPrediction(bar, myBar, otherBar)
end

local playerHealthBgLayer

local function PlayerHealthBgLevel()
    local health = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar
    return math.max(health:GetFrameLevel() - 2, 0)
end

function BBF.PlayerHealthBgParent(bar)
    local health = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar
    if bar ~= health then return end
    if not playerHealthBgLayer then
        playerHealthBgLayer = CreateFrame("Frame", nil, health)
        playerHealthBgLayer:SetAllPoints(health)
        playerHealthBgLayer:SetFrameLevel(PlayerHealthBgLevel())
    end
    return playerHealthBgLayer
end

function BBF.PlayerHealthLossBelowFill()
    local container = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer
    local loss = container.PlayerFrameHealthBarAnimatedLoss
    if not loss then return end
    if InCombatLockdown() and loss:IsProtected() then
        BBF.RunAfterCombat(BBF.PlayerHealthLossBelowFill)
        return
    end
    if BBF.ClassicStyleAddon() and not BBF.playerHealthLossHooked then
        BBF.playerHealthLossHooked = true
        hooksecurefunc(loss, "SetParent", function() BBF.PlayerHealthLossBelowFill() end)
    end
    loss:SetUsingParentLevel(false)
    local parent = loss:GetParent()
    loss:SetFrameLevel(math.max((parent ~= container and parent or container.HealthBar):GetFrameLevel() - 1, 0))
    if playerHealthBgLayer then
        playerHealthBgLayer:SetFrameLevel(PlayerHealthBgLevel())
    end
end

function BBF.FixHealPredictionTextures()
    if not BetterBlizzFramesDB.tweakExtraBarTextures then return end
    local prd = PersonalResourceDisplayFrame
    local prdHealth = prd and prd.HealthBarsContainer and prd.HealthBarsContainer.healthBar
    if prdHealth then
        HookHealPrediction(prdHealth, prdHealth.myHealPrediction, prdHealth.otherHealPrediction)
    end

    local frames = { PlayerFrame, TargetFrame, FocusFrame }
    for i = 1, #frames do
        local frame = frames[i]
        local healthbar = frame and frame.healthbar
        if healthbar then
            HookHealPrediction(healthbar, frame.myHealPredictionBar, frame.otherHealPredictionBar)
        end
    end
end

local strataOrder = {
    BACKGROUND = 1,
    LOW = 2,
    MEDIUM = 3,
    HIGH = 4,
    DIALOG = 5,
    FULLSCREEN = 6,
    FULLSCREEN_DIALOG = 7,
    TOOLTIP = 8,
}

local function TargetArtTop()
    local topStrata, topLevel = TargetFrame:GetFrameStrata(), TargetFrame:GetFrameLevel()
    local function Check(art)
        if not art then return end
        local strata, level = art:GetFrameStrata(), art:GetFrameLevel()
        if strataOrder[strata] > strataOrder[topStrata] or (strata == topStrata and level > topLevel) then
            topStrata, topLevel = strata, level
        end
    end
    Check(TargetFrame.ClassicFrame)
    Check(TargetFrame.noPortraitMode)
    Check(TargetFrame.combatParent)
    return topStrata, topLevel
end

function BBF.RaiseAboveTargetArt(frame, minStrata, levelBump)
    if not frame or not TargetFrame then return end
    local topStrata, topLevel = TargetArtTop()
    local strata = topStrata
    if minStrata and strataOrder[minStrata] > strataOrder[topStrata] then
        strata = minStrata
    end
    if frame.SetFixedFrameStrata then
        frame:SetFixedFrameStrata(false)
        frame:SetFixedFrameLevel(false)
    end
    frame:SetFrameStrata(strata)
    if strata == topStrata then
        frame:SetFrameLevel(math.min(topLevel + (levelBump or 20), 9998))
    end
    if frame.SetFixedFrameStrata then
        frame:SetFixedFrameStrata(true)
        frame:SetFixedFrameLevel(true)
    end
end

function BBF.ReleaseTargetArtLayer(frame)
    if frame and frame.SetFixedFrameStrata then
        frame:SetFixedFrameStrata(false)
        frame:SetFixedFrameLevel(false)
    end
end

local STRATA_BY_ORDER = { "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP" }
local playerAuraStrataHooked = {}

local function PlayerAuraStrataOn()
    local db = BetterBlizzFramesDB
    return db.raisePlayerAuraStrata and db.enablePlayerBuffFiltering
end

local function UnitFrameTopStrata(hook)
    local top = strataOrder.LOW
    for _, frame in ipairs({ PlayerFrame, TargetFrame, FocusFrame }) do
        for _, region in ipairs({ frame, frame.ClassicFrame or frame, frame.noPortraitMode or frame, frame.combatParent or frame }) do
            hook(region)
            top = math.max(top, strataOrder[region:GetFrameStrata()])
        end
    end
    return top
end

local function HookStrata(frame)
    if playerAuraStrataHooked[frame] then return end
    playerAuraStrataHooked[frame] = true
    hooksecurefunc(frame, "SetFrameStrata", function(self)
        if self.bbfSettingAuraStrata or not PlayerAuraStrataOn() then return end
        BBF.ApplyPlayerAuraStrata()
    end)
end

local function SetAuraFrameStrata(frame, strata)
    if frame:GetFrameStrata() == strata then return end
    frame.bbfSettingAuraStrata = true
    frame:SetFrameStrata(strata)
    frame.bbfSettingAuraStrata = nil
end

function BBF.ApplyPlayerAuraStrata()
    local on = PlayerAuraStrataOn()
    local strata = on and STRATA_BY_ORDER[math.min(UnitFrameTopStrata(HookStrata) + 1, strataOrder.DIALOG)]
    for _, frame in ipairs({ BuffFrame, DebuffFrame }) do
        if on then
            frame.bbfBaseAuraStrata = frame.bbfBaseAuraStrata or frame:GetFrameStrata()
            HookStrata(frame)
            SetAuraFrameStrata(frame, strata)
        elseif frame.bbfBaseAuraStrata then
            SetAuraFrameStrata(frame, frame.bbfBaseAuraStrata)
            frame.bbfBaseAuraStrata = nil
        end
    end
    BBF.playerAuraStrata = strata
    local prd = BBF.auraHosts.prd
    if prd then
        prd.buffs:SetFrameStrata(strata or prd.buffs:GetParent():GetFrameStrata())
    end
end

function BBF.UpdatePlayerAuraStrata()
    BBF.ApplyPlayerAuraStrata()
    BBF.RefreshAllAuraFrames()
end

local bartenderDark = {}

local function TintTextures(frame, apply, desat, color)
    if not frame then return end
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("Texture") then
            apply(region, desat, color, true)
        end
    end
end

local function TintTree(frame, apply, desat, color)
    if not frame then return end
    TintTextures(frame, apply, desat, color)
    for _, child in ipairs({ frame:GetChildren() }) do
        TintTree(child, apply, desat, color)
    end
end

local function ApplyBartenderDark()
    local apply, desat, color = bartenderDark.apply, bartenderDark.desat, bartenderDark.color
    for i = 1, 180 do
        local button = _G["BT4Button" .. i]
        if button then
            apply(button:GetNormalTexture(), desat, color)
        end
    end
    for i = 1, 10 do
        local button = _G["BT4PetButton" .. i]
        if button then
            apply(button:GetNormalTexture(), desat, color)
        end
    end

    local art = BT4BarBlizzardArt
    if art then
        for _, name in ipairs({ "BlizzardArtTex0", "BlizzardArtTex1", "BlizzardArtTex1b", "BlizzardArtTex2", "BlizzardArtTex3", "BlizzardArtTex3b" }) do
            apply(_G[name], desat, color, true)
        end
        apply(art.modernArtBorder, desat, color, true)
        TintTree(art.nineSliceParent, apply, desat, color)
        TintTree(art.modernArtParent, apply, desat, color)
        TintTree(art.nineSliceMenuBagParent, apply, desat, color)
        apply(BlizzardArtLeftCap, desat, bartenderDark.birdColor, true)
        apply(BlizzardArtRightCap, desat, bartenderDark.birdColor, true)
    end

    local statusColor = desat and math.max(color - 0.1, 0) or color
    for i = 1, 2 do
        local container = _G["BT4StatusTrackingBarContainer" .. i]
        if container then
            TintTextures(container, apply, desat, statusColor)
            for _, divider in ipairs(container.dividers or {}) do
                TintTextures(divider, apply, desat, statusColor)
            end
        end
    end
end

function BBF.DarkModeBartender(apply, desat, color, birdColor)
    if not Bartender4 then return end
    bartenderDark.apply, bartenderDark.desat, bartenderDark.color, bartenderDark.birdColor = apply, desat, color, birdColor
    if not bartenderDark.hooked then
        bartenderDark.hooked = true
        for _, name in ipairs({ "BlizzardArt", "StatusTrackingBar" }) do
            local module = Bartender4:GetModule(name, true)
            if module then
                hooksecurefunc(module, "ApplyConfig", ApplyBartenderDark)
            end
        end
    end
    ApplyBartenderDark()
end

function BBF.RaiseCombosAboveTargetArt()
    local legacyCombo = BBF.LegacyComboFrame
    if legacyCombo and legacyCombo:GetParent() == TargetFrame then
        BBF.RaiseAboveTargetArt(legacyCombo, "HIGH")
    end
    if BBF.RaiseBlizzardComboRing then
        BBF.RaiseBlizzardComboRing()
    end
    if BBF.ApplyComboPointTargetLayout then
        BBF.ApplyComboPointTargetLayout()
    end
    if BBF.RaiseMovedResourceAboveTargetArt then
        BBF.RaiseMovedResourceAboveTargetArt()
    end
end

local unsnappedBars = {}

local function UnsnapBarTexture(bar)
    local texture = bar:GetStatusBarTexture()
    if not texture then return end
    texture:SetTexelSnappingBias(0)
    texture:SetSnapToPixelGrid(false)
end

local function UnsnapOnTextureChange(bar)
    local owner = bar.unitFrame
    if BBF.ToTUnit(owner) and not BBF.ToTChanged(owner, bar) then return end
    UnsnapBarTexture(bar)
end

function BBF.UnsnapSmallFrameBars()
    local bars = { PetFrameHealthBar, PetFrameManaBar }
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        local tot = frame and frame.totFrame
        if tot then
            bars[#bars + 1] = tot.HealthBar
            bars[#bars + 1] = tot.ManaBar
        end
    end
    for i = 1, 4 do
        local member = PartyFrame and PartyFrame["MemberFrame" .. i]
        if member then
            bars[#bars + 1] = member.HealthBarContainer and member.HealthBarContainer.HealthBar
            bars[#bars + 1] = member.ManaBar
        end
    end
    for _, bar in pairs(bars) do
        if bar.GetStatusBarTexture then
            UnsnapBarTexture(bar)
            if not unsnappedBars[bar] then
                unsnappedBars[bar] = true
                hooksecurefunc(bar, "SetStatusBarTexture", UnsnapOnTextureChange)
            end
        end
    end
end

local totFrames, totGen, totSeen = {}, {}, {}
local totWatcher

local function AddToTFrame(frame, unit)
    if not frame then return end
    totFrames[frame] = unit
    totGen[frame] = 1
    totSeen[frame] = {}
end
AddToTFrame(TargetFrameToT, "targettarget")
AddToTFrame(FocusFrameToT, "focustarget")

local function BumpToT(frame)
    local gen = totGen[frame]
    if gen then
        totGen[frame] = gen + 1
    end
end

local function BumpAllToT()
    for frame in pairs(totGen) do
        BumpToT(frame)
    end
end
BBF.RefreshToT = BumpAllToT

local function OnToTEvent(_, event)
    if event == "PLAYER_TARGET_CHANGED" then
        BumpToT(TargetFrameToT)
    elseif event == "PLAYER_FOCUS_CHANGED" then
        BumpToT(FocusFrameToT)
    else
        BumpAllToT()
    end
end

local function WatchToT()
    totWatcher = CreateFrame("Frame")
    totWatcher:RegisterEvent("PLAYER_TARGET_CHANGED")
    totWatcher:RegisterEvent("PLAYER_FOCUS_CHANGED")
    totWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    totWatcher:RegisterEvent("GROUP_ROSTER_UPDATE")
    totWatcher:RegisterEvent("PLAYER_REGEN_DISABLED")
    totWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
    totWatcher:RegisterEvent("ARENA_OPPONENT_UPDATE")
    totWatcher:RegisterEvent("ARENA_PREP_OPPONENT_SPECIALIZATIONS")
    totWatcher:RegisterUnitEvent("UNIT_TARGET", "target", "focus")
    totWatcher:RegisterUnitEvent("UNIT_FACTION", "targettarget", "focustarget")
    totWatcher:RegisterUnitEvent("UNIT_CONNECTION", "targettarget", "focustarget")
    totWatcher:RegisterUnitEvent("UNIT_DISPLAYPOWER", "targettarget", "focustarget")
    totWatcher:RegisterUnitEvent("UNIT_NAME_UPDATE", "targettarget", "focustarget")
    totWatcher:SetScript("OnEvent", OnToTEvent)
    for frame in pairs(totFrames) do
        frame:HookScript("OnShow", BumpToT)
    end
end

function BBF.ToTUnit(frame)
    return frame and totFrames[frame]
end

function BBF.ToTChanged(frame, key)
    local gen = totGen[frame]
    if not gen then return true end
    if not totWatcher then
        WatchToT()
    end
    local seen = totSeen[frame]
    if seen[key] == gen then return false end
    seen[key] = gen
    return true
end

local spellNameScans = {}

function BBF.FindSpellIDsByName(name, callback)
    local scan = spellNameScans[name]
    if scan then
        if scan.done then
            callback(scan.ids[1] and scan.ids)
        else
            scan.callbacks[#scan.callbacks + 1] = callback
        end
        return
    end
    scan = { ids = {}, callbacks = { callback } }
    spellNameScans[name] = scan
    local nextID = 1
    local function Step()
        local last = nextID + 30000
        for id = nextID, last do
            if C_Spell.GetSpellName(id) == name then
                scan.ids[#scan.ids + 1] = id
            end
        end
        nextID = last + 1
        if nextID < 2000000 then
            C_Timer.After(0, Step)
            return
        end
        scan.done = true
        local ids = scan.ids[1] and scan.ids
        for _, cb in ipairs(scan.callbacks) do
            cb(ids)
        end
        scan.callbacks = nil
    end
    Step()
end

function BBF.FormatSpellIDs(id, ids)
    if not ids then
        return tostring(id)
    end
    local others = #ids - 1
    if others == 1 then
        return string.format(BBF.L["Spell_ID_And_One_Other"], id)
    end
    return string.format(BBF.L["Spell_ID_And_Others"], id, others)
end

local function PartyBuffTooltipClickThrough(self)
    local mouse = EditModeManagerFrame:UseRaidStylePartyFrames()
    self:EnableMouse(mouse and not BetterBlizzFramesDB.hidePartyBuffTooltip)
    for aura in self.PartyMemberBuffPool:EnumerateActive() do
        aura:EnableMouse(mouse)
    end
    for aura in self.PartyMemberDebuffPool:EnumerateActive() do
        aura:EnableMouse(mouse)
    end
end
hooksecurefunc(PartyMemberBuffTooltip, "UpdateTooltip", PartyBuffTooltipClickThrough)

do
    local HIDDEN_SCALE = 0.0001
    local hooked, shownScale, waiting

    local function ShouldHide()
        local db = BetterBlizzFramesDB
        if not db.hideBossFrames then return false end
        local _, instanceType = IsInInstance()
        if instanceType == "party" then return db.hideBossFramesParty end
        if instanceType == "raid" then return db.hideBossFramesRaid end
        return true
    end

    local function UpdateScale()
        waiting = nil
        local container = BossTargetFrameContainer
        local scale = container:GetScale()
        if scale > 0.001 then
            shownScale = scale
        end
        container:SetScaleBase(ShouldHide() and HIDDEN_SCALE or shownScale or 1)
    end

    local function UpdateBossFrames()
        BossTargetFrameContainer:SetAlpha(ShouldHide() and 0 or 1)
        if waiting then return end
        waiting = true
        BBF.RunAfterCombat(UpdateScale)
    end

    function BBF.HideBossFramesCaller()
        local db = BetterBlizzFramesDB
        if db.hideBossFrames then
            if db.hideBossFramesParty == nil then db.hideBossFramesParty = true end
            if db.hideBossFramesRaid == nil then db.hideBossFramesRaid = true end
        elseif not hooked then
            return
        end
        if not hooked then
            hooked = true
            hooksecurefunc(BossTargetFrameContainer, "UpdateShownState", UpdateBossFrames)
        end
        UpdateBossFrames()
    end
end
