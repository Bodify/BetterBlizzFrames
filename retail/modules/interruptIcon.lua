local interruptSpells = {
    [1766]   = true, -- Kick (Rogue)
    [2139]   = true, -- Counterspell (Mage)
    [6552]   = true, -- Pummel (Warrior)
    [19647]  = true, -- Spell Lock (Warlock)
    [47528]  = true, -- Mind Freeze (Death Knight)
    [57994]  = true, -- Wind Shear (Shaman)
    --[91802]  = true, -- Shambling Rush (Death Knight)
    [96231]  = true, -- Rebuke (Paladin)
    [106839] = true, -- Skull Bash (Feral)
    [115781] = true, -- Optical Blast (Warlock)
    [116705] = true, -- Spear Hand Strike (Monk)
    [132409] = true, -- Spell Lock (Warlock)
    [119910] = true, -- Spell Lock (Warlock Pet)
    [89766]  = true, -- Axe Toss (Warlock Pet)
    [171138] = true, -- Shadow Lock (Warlock)
    [147362] = true, -- Countershot (Hunter)
    [183752] = true, -- Disrupt (Demon Hunter)
    [187707] = true, -- Muzzle (Hunter)
    [212619] = true, -- Call Felhunter (Warlock)
    --[231665] = true, -- Avengers Shield (Paladin)
    [351338] = true, -- Quell (Evoker)
    [97547]  = true, -- Solar Beam
    [78675]  = true, -- Solar Beam
    [15487]  = true, -- Silence
    --[47482]  = true, -- Leap (DK Transform)
}

local function GetInterruptSpell()
    for spellID, _ in pairs(interruptSpells) do
        if C_SpellBook.IsSpellInSpellBook(spellID, Enum.SpellBookSpellBank.Player, true) or (UnitExists("pet") and C_SpellBook.IsSpellInSpellBook(spellID, Enum.SpellBookSpellBank.Pet, true)) then
            return spellID
        end
    end
    return nil
end

local playerKick = GetInterruptSpell()
local kickOnCooldown = false

-- Recheck interrupt spells when lock resummons/sacrifices pet
local petSummonSpells = {
    [30146]  = true, -- Summon Felguard (Demonology)
    [691]    = true, -- Summon Felhunter (for Spell Lock)
    [108503] = true, -- Grimoire of Sacrifice
}

local function UpdateInterruptIcon(frame)
    if not frame then return end

    if not playerKick then
        playerKick = GetInterruptSpell()
    end

    local castBar = frame:GetParent()
    local shouldShow = false

    if BetterBlizzFramesDB.castBarInterruptIconEnabled then
        if frame == TargetFrameSpellBar.interruptIconFrame then
            shouldShow = BetterBlizzFramesDB.castBarInterruptIconTarget
        elseif frame == FocusFrameSpellBar.interruptIconFrame then
            shouldShow = BetterBlizzFramesDB.castBarInterruptIconFocus
        end
    end

    if (castBar.unit and not UnitCanAttack("player", castBar.unit)) then
        frame:Hide()
        return
    end

    local notInterruptible

    if castBar.unit then
        if castBar.casting then
            notInterruptible = select(8, UnitCastingInfo(castBar.unit))
        elseif castBar.channeling then
            notInterruptible = select(7, UnitChannelInfo(castBar.unit))
        end
    end

    local alpha = 1
    if notInterruptible ~= nil then
        alpha = C_CurveUtil.EvaluateColorValueFromBoolean(notInterruptible, 0, 1)
    end

    if playerKick then
        local cd = C_Spell.GetSpellCooldownDuration(playerKick, true)
        local ready = cd:IsZero()
        frame.cooldown:SetCooldownFromDurationObject(cd)

        if BetterBlizzFramesDB.castBarInterruptIconShowActiveOnly then
            alpha = C_CurveUtil.EvaluateColorValueFromBoolean(ready, alpha, 0)
        end
        frame:SetAlpha(alpha)

        if shouldShow then
            frame:Show()
            frame.icon:SetTexture(C_Spell.GetSpellTexture(playerKick))
            BBF.UpdateInterruptIconRange(frame, playerKick, castBar.unit)

            if frame.border then
                frame.border:SetVertexColor(
                    C_CurveUtil.EvaluateColorValueFromBoolean(ready, 0, 1),
                    C_CurveUtil.EvaluateColorValueFromBoolean(ready, 1, 0),
                    0
                )
            end
        else
            frame:Hide()
        end
    else
        frame:Hide()
    end
end

local function UpdateIconsAndColor()
    if UnitExists("target") then
        BBF.ColorCastbar(TargetFrameSpellBar)
        if TargetFrameSpellBar.interruptIconFrame then
            UpdateInterruptIcon(TargetFrameSpellBar.interruptIconFrame)
        end
    end
    if UnitExists("focus") then
        BBF.ColorCastbar(FocusFrameSpellBar)
        if FocusFrameSpellBar.interruptIconFrame then
            UpdateInterruptIcon(FocusFrameSpellBar.interruptIconFrame)
        end
    end
end

BBF.interruptTrackingIcon = CreateFrame("Frame")
BBF.interruptTrackingIcon.cooldown = CreateFrame("Cooldown", nil, BBF.interruptTrackingIcon, "CooldownFrameTemplate")
BBF.interruptTrackingIcon.cooldown:SetMinimumCountdownDuration(0)
BBF.interruptTrackingIcon.cooldown:HookScript("OnCooldownDone", function()
    kickOnCooldown = false
    BBF.interruptReady = true
    UpdateIconsAndColor()
end)

local function UpdateInterruptTracking()
    if not playerKick then
        playerKick = GetInterruptSpell()
    end
    if playerKick and not UnitIsDeadOrGhost("player") then
        local isActive = C_Spell.GetSpellCooldown(playerKick).isActive
        if kickOnCooldown and not issecretvalue(isActive) and not isActive then
            kickOnCooldown = false
        end
        BBF.interruptTrackingIcon.cooldown:SetCooldownFromDurationObject(C_Spell.GetSpellCooldownDuration(playerKick, true))
        BBF.interruptReady = not kickOnCooldown
    else
        BBF.interruptReady = nil
    end
end

local function OnPetEvent(self, event, unit, _, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if not petSummonSpells[spellID] then return end
    end
    C_Timer.After(0.1, function()
        playerKick = GetInterruptSpell()
        UpdateInterruptTracking()
        UpdateIconsAndColor()
    end)
end

local cooldownFrame = CreateFrame("Frame")
cooldownFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
cooldownFrame:RegisterEvent("SPELL_UPDATE_USABLE")
cooldownFrame:SetScript("OnEvent", function(self, event, spellID, baseSpellID)
    if event == "SPELL_UPDATE_COOLDOWN" then
        if not playerKick or (spellID ~= playerKick and baseSpellID ~= playerKick) then return end
        local info = C_Spell.GetSpellCooldown(playerKick)
        if not issecretvalue(info.isActive) and not issecretvalue(info.isOnGCD) and info.isActive and not info.isOnGCD then
            kickOnCooldown = true
        end
        UpdateInterruptTracking()
        UpdateIconsAndColor()
    else
        local oldInterruptStatus = BBF.interruptReady
        UpdateInterruptTracking()
        if oldInterruptStatus ~= BBF.interruptReady then
            UpdateIconsAndColor()
        end
    end
end)

local interruptSpellUpdate = CreateFrame("Frame")
if UnitClassBase("player") == "WARLOCK" then
    interruptSpellUpdate:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
end
interruptSpellUpdate:RegisterEvent("TRAIT_CONFIG_UPDATED")
interruptSpellUpdate:RegisterEvent("PLAYER_TALENT_UPDATE")
interruptSpellUpdate:SetScript("OnEvent", OnPetEvent)

local function IsAnyFeatureEnabled()
    return BetterBlizzFramesDB.castBarInterruptIconEnabled and
           (BetterBlizzFramesDB.castBarInterruptIconTarget or
            BetterBlizzFramesDB.castBarInterruptIconFocus)
end

local function CreateInterruptIconFrame(parentFrame)
    local button = CreateFrame("Frame", nil, parentFrame, BBF.AURA_ANCHOR_TEMPLATE)
    button:SetSize(30, 30)
    button:SetPoint("CENTER", parentFrame, BetterBlizzFramesDB.castBarInterruptIconAnchor,
                    BetterBlizzFramesDB.castBarInterruptIconXPos + 45,
                    BetterBlizzFramesDB.castBarInterruptIconYPos - 7)
    button:SetScale(BetterBlizzFramesDB.castBarInterruptIconScale)

    button.icon = button:CreateTexture(nil, "BACKGROUND")
    button.icon:SetAllPoints()
    button.icon:SetTexCoord(0.04, 0.96, 0.04, 0.96)

    if BetterBlizzFramesDB.interruptIconBorder then
        button.border = button:CreateTexture(nil, "OVERLAY")
        button.border:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\UI-HUD-ActionBar-IconFrame-AddRow-Light.png")
        button.border:SetSize(48, 48)
        button.border:SetPoint("CENTER", button, "CENTER", 2, -2)
        button.border:SetDrawLayer("OVERLAY", 7)
        button.border:SetVertexColor(0, 1, 0)
    end

    button.cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    button.cooldown:SetMinimumCountdownDuration(0)
    button.cooldown:SetAllPoints()
    button.cooldown:HookScript("OnCooldownDone", function()
        if button.border then
            button.border:SetVertexColor(0, 1, 0)
        end
    end)

    return button
end

local updateEvents = {
    ["UNIT_SPELLCAST_START"] = true,
    ["UNIT_SPELLCAST_CHANNEL_START"] = true,
    ["UNIT_SPELLCAST_DELAYED"] = true,
    ["UNIT_SPELLCAST_CHANNEL_UPDATE"] = true,
    ["UNIT_SPELLCAST_EMPOWER_START"] = true,
    ["UNIT_SPELLCAST_EMPOWER_UPDATE"] = true,
    ["UNIT_SPELLCAST_INTERRUPTED"] = true,
    ["UNIT_SPELLCAST_INTERRUPTIBLE"] = true,
    ["UNIT_SPELLCAST_NOT_INTERRUPTIBLE"] = true,
}

local function OnCastBarEvent(castBar, event)
    if not updateEvents[event] then return end
    if castBar.interruptIconFrame then
        UpdateInterruptIcon(castBar.interruptIconFrame)
    end
end

function BBF.ToggleCastbarInterruptIcon()
    if TargetFrameSpellBar.interruptIconFrame then
        TargetFrameSpellBar.interruptIconFrame:Hide()
        TargetFrameSpellBar.interruptIconFrame = nil
    end
    if FocusFrameSpellBar.interruptIconFrame then
        FocusFrameSpellBar.interruptIconFrame:Hide()
        FocusFrameSpellBar.interruptIconFrame = nil
    end

    if not IsAnyFeatureEnabled() then
        return
    end

    TargetFrameSpellBar.interruptIconFrame = CreateInterruptIconFrame(TargetFrameSpellBar)
    UpdateInterruptIcon(TargetFrameSpellBar.interruptIconFrame)

    if not TargetFrameSpellBar.interruptIconHooked then
        TargetFrameSpellBar:HookScript("OnEvent", OnCastBarEvent)
        TargetFrameSpellBar.interruptIconHooked = true
    end

    FocusFrameSpellBar.interruptIconFrame = CreateInterruptIconFrame(FocusFrameSpellBar)
    UpdateInterruptIcon(FocusFrameSpellBar.interruptIconFrame)

    if not FocusFrameSpellBar.interruptIconHooked then
        FocusFrameSpellBar:HookScript("OnEvent", OnCastBarEvent)
        FocusFrameSpellBar.interruptIconHooked = true
    end
end

local function UpdateSettings()
    if not IsAnyFeatureEnabled() then
        if TargetFrameSpellBar.interruptIconFrame then
            TargetFrameSpellBar.interruptIconFrame:Hide()
        end
        if FocusFrameSpellBar.interruptIconFrame then
            FocusFrameSpellBar.interruptIconFrame:Hide()
        end
        return
    end

    if TargetFrameSpellBar.interruptIconFrame then
        local frame = TargetFrameSpellBar.interruptIconFrame
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", TargetFrameSpellBar, BetterBlizzFramesDB.castBarInterruptIconAnchor,
                       BetterBlizzFramesDB.castBarInterruptIconXPos + 45,
                       BetterBlizzFramesDB.castBarInterruptIconYPos - 7)
        frame:SetScale(BetterBlizzFramesDB.castBarInterruptIconScale)
        if BetterBlizzFramesDB.castBarInterruptIconEnabled and BetterBlizzFramesDB.castBarInterruptIconTarget then
            frame:Show()
        else
            frame:Hide()
        end
    end

    if FocusFrameSpellBar.interruptIconFrame then
        local frame = FocusFrameSpellBar.interruptIconFrame
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", FocusFrameSpellBar, BetterBlizzFramesDB.castBarInterruptIconAnchor,
                       BetterBlizzFramesDB.castBarInterruptIconXPos + 45,
                       BetterBlizzFramesDB.castBarInterruptIconYPos - 7)
        frame:SetScale(BetterBlizzFramesDB.castBarInterruptIconScale)

        if BetterBlizzFramesDB.castBarInterruptIconEnabled and BetterBlizzFramesDB.castBarInterruptIconFocus then
            frame:Show()
        else
            frame:Hide()
        end
    end
end

function BBF.UpdateInterruptIconSettings()
    UpdateSettings()
    if BetterBlizzFramesDB.castBarInterruptIconEnabled then
        if BetterBlizzFramesDB.castBarInterruptIconTarget and TargetFrameSpellBar.interruptIconFrame then
            UpdateInterruptIcon(TargetFrameSpellBar.interruptIconFrame)
        end
        if BetterBlizzFramesDB.castBarInterruptIconFocus and FocusFrameSpellBar.interruptIconFrame then
            UpdateInterruptIcon(FocusFrameSpellBar.interruptIconFrame)
        end
    end
end

local LSM = LibStub("LibSharedMedia-3.0")

local function CreateKickPopupFrame()
    local xPos = BetterBlizzFramesDB.kickPopupXPos or 0
    local yPos = (BetterBlizzFramesDB.kickPopupYPos or 0) - 225
    local scale = BetterBlizzFramesDB.kickPopupScale or 1.2

    local anchor = CreateFrame("Frame", nil, UIParent)
    anchor:SetSize(1, 1)
    anchor:SetPoint("TOP", UIParent, "TOP", xPos, yPos)
    anchor:SetFrameStrata("HIGH")

    local popup = CreateFrame("Frame", nil, anchor)
    popup:SetSize(300, 32)
    popup:SetPoint("CENTER", anchor, "CENTER", 0, 0)
    popup:SetScale(scale)
    popup:Hide()

    popup.anchor = anchor

    popup.label = popup:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    popup.label:SetPoint("CENTER", popup, "CENTER", 16, 0)

    popup.icon = popup:CreateTexture(nil, "ARTWORK")
    local iconScale = BetterBlizzFramesDB.kickPopupIconScale or 1
    popup.icon:SetSize(26 * iconScale, 26 * iconScale)
    popup.icon:SetPoint("RIGHT", popup.label, "LEFT", -4, 0)

    local fontName = BetterBlizzFramesDB.kickPopupFont
    local outlineVal = BetterBlizzFramesDB.kickPopupFontOutline
    local outlineFlag = (outlineVal == "THICKOUTLINE" and "THICKOUTLINE") or (outlineVal and "OUTLINE") or ""
    if fontName then
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        if fontPath then
            popup.label:SetFont(fontPath, 18, outlineFlag)
        end
    else
        local existingFont, existingSize = popup.label:GetFont()
        if existingFont then
            popup.label:SetFont(existingFont, existingSize, outlineFlag)
        end
    end

    if BetterBlizzFramesDB.kickPopupFontShadow then
        popup.label:SetShadowOffset(1, -1)
        popup.label:SetShadowColor(0, 0, 0, 1)
    else
        popup.label:SetShadowOffset(0, 0)
        popup.label:SetShadowColor(0, 0, 0, 0)
    end

    local color = BetterBlizzFramesDB.kickPopupTextColor or {0.992, 0.992, 0.569}
    popup.label:SetTextColor(color[1], color[2], color[3])

    popup.fadeOut = popup:CreateAnimationGroup()
    local aOut = popup.fadeOut:CreateAnimation("Alpha")
    aOut:SetFromAlpha(1)
    aOut:SetToAlpha(0)
    aOut:SetDuration(0.5)
    popup.fadeOut:SetToFinalAlpha(true)
    popup.fadeOut:SetScript("OnFinished", function() popup:Hide() end)

    return popup
end

local function PlayKickSound()
    if not BetterBlizzFramesDB.kickPopupPlaySound then return end
    local channel = BetterBlizzFramesDB.kickPopupSoundChannel or "Master"
    local fileID = BetterBlizzFramesDB.kickPopupSoundFileID
    if fileID and fileID ~= 0 then
        PlaySound(fileID, channel)
    else
        local soundName = BetterBlizzFramesDB.kickPopupSoundName
        if soundName then
            local path = LSM:Fetch(LSM.MediaType.SOUND, soundName)
            if path then PlaySoundFile(path, channel) end
        end
    end
end

local function ShowKickPopup(interruptedSpellID)
    local popup = BBF.kickPopupFrame
    if not popup then return end

    local spellName = C_Spell.GetSpellName(interruptedSpellID)
    local spellIcon = C_Spell.GetSpellTexture(interruptedSpellID)

    if spellIcon then
        popup.icon:SetTexture(spellIcon)
        popup.icon:Show()
    else
        popup.icon:Hide()
    end

    if BetterBlizzFramesDB.kickPopupSauce then
        popup.label:SetText(spellName and ("good kick fam [" .. spellName .. "]") or "good kick fam")
    else
        popup.label:SetText(spellName and ("Interrupted " .. spellName) or "Interrupted")
    end

    popup.fadeOut:Stop()
    popup:SetAlpha(1)
    popup:Show()
    PlayKickSound()
    C_Timer.After(2, function()
        if popup:IsShown() then popup.fadeOut:Play() end
    end)
end

local kickPlayerKicked = false
local kickLastShownTime = 0

function BBF.ToggleKickPopup()
    if BBF.kickPopupFrame then
        BBF.kickPopupFrame.anchor:Hide()
        BBF.kickPopupFrame:Hide()
        BBF.kickPopupFrame = nil
    end
    if BBF.kickPopupEventFrame then
        BBF.kickPopupEventFrame:UnregisterAllEvents()
        BBF.kickPopupEventFrame = nil
    end

    if not BetterBlizzFramesDB.kickPopupEnabled then return end

    BBF.kickPopupFrame = CreateKickPopupFrame()

    BBF.kickPopupEventFrame = CreateFrame("Frame")
    BBF.kickPopupEventFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    BBF.kickPopupEventFrame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")

    BBF.kickPopupEventFrame:SetScript("OnEvent", function(self, event, unit, castGUID, spellID, interruptedByOrCastBarID)
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            if interruptSpells[spellID] then
                kickPlayerKicked = true
                self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
                C_Timer.After(0.1, function()
                    kickPlayerKicked = false
                    self:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
                end)
            end
            return
        end

        local now = GetTime()

        local isRealInterrupt = issecretvalue(interruptedByOrCastBarID) or (interruptedByOrCastBarID ~= nil)
        if not isRealInterrupt then
            if event == "UNIT_SPELLCAST_CHANNEL_STOP" then
                if kickPlayerKicked and not UnitIsFriend(unit, "player") then
                    kickLastShownTime = now
                    ShowKickPopup(spellID)
                end
                kickPlayerKicked = false
                self:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
            end
            return
        end

        if now - kickLastShownTime < 0.01 then return end

        if kickPlayerKicked then
            kickLastShownTime = now
            ShowKickPopup(spellID)
        end
    end)
end

function BBF.UpdateKickPopupSettings()
    local popup = BBF.kickPopupFrame
    if not popup then return end
    local xPos = BetterBlizzFramesDB.kickPopupXPos or 0
    local yPos = (BetterBlizzFramesDB.kickPopupYPos or 0) - 225
    local scale = BetterBlizzFramesDB.kickPopupScale or 1.2
    popup.anchor:ClearAllPoints()
    popup.anchor:SetPoint("TOP", UIParent, "TOP", xPos, yPos)
    popup:SetScale(scale)
    local iconScale = BetterBlizzFramesDB.kickPopupIconScale or 1
    popup.icon:SetSize(26 * iconScale, 26 * iconScale)
end

function BBF.UpdateKickPopupFont()
    local popup = BBF.kickPopupFrame
    if not popup then return end
    local fontName = BetterBlizzFramesDB.kickPopupFont
    local outlineVal = BetterBlizzFramesDB.kickPopupFontOutline
    local outlineFlag = (outlineVal == "THICKOUTLINE" and "THICKOUTLINE") or (outlineVal and "OUTLINE") or ""
    if fontName then
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        if fontPath then
            popup.label:SetFont(fontPath, 18, outlineFlag)
        end
    else
        local existingFont, existingSize = popup.label:GetFont()
        if existingFont then
            popup.label:SetFont(existingFont, existingSize, outlineFlag)
        end
    end

    if BetterBlizzFramesDB.kickPopupFontShadow then
        popup.label:SetShadowOffset(1, -1)
        popup.label:SetShadowColor(0, 0, 0, 1)
    else
        popup.label:SetShadowOffset(0, 0)
        popup.label:SetShadowColor(0, 0, 0, 0)
    end

    local color = BetterBlizzFramesDB.kickPopupTextColor or {0.992, 0.992, 0.569}
    popup.label:SetTextColor(color[1], color[2], color[3])
end

function BBF.TestKickPopup(enable)
    if not enable then
        if BBF.kickPopupFrame then
            BBF.kickPopupFrame.fadeOut:Stop()
            BBF.kickPopupFrame:Hide()
        end
        if not BetterBlizzFramesDB.kickPopupEnabled and BBF.kickPopupFrame then
            BBF.kickPopupFrame.anchor:Hide()
            BBF.kickPopupFrame = nil
        end
        return
    end
    if not BBF.kickPopupFrame then
        BBF.kickPopupFrame = CreateKickPopupFrame()
    end
    local popup = BBF.kickPopupFrame
    local spellName = C_Spell.GetSpellName(118)
    local spellIcon = C_Spell.GetSpellTexture(118)
    if spellIcon then
        popup.icon:SetTexture(spellIcon)
        popup.icon:Show()
    else
        popup.icon:Hide()
    end
    if BetterBlizzFramesDB.kickPopupSauce then
        popup.label:SetText(spellName and ("good kick fam [" .. spellName .. "]") or "good kick fam")
    else
        popup.label:SetText(spellName and ("Interrupted " .. spellName) or "Interrupted")
    end
    popup.fadeOut:Stop()
    popup:SetAlpha(1)
    popup:Show()
end

-- Kick not ready: a red copy of the fill, shown by the engine from the (maybe secret) cooldown.
function BBF.UpdateKickRed(castBar, on, notInterruptible)
    local red = castBar.kickRed
    local cd = on and playerKick and C_Spell.GetSpellCooldownDuration(playerKick, true)
    if not cd then
        if red then
            red:Hide()
        end
        return
    end
    if not red then
        red = castBar:CreateTexture(nil, "ARTWORK", nil, 6)
        red:SetAllPoints(castBar)
        local mask = castBar:CreateMaskTexture()
        mask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(castBar:GetStatusBarTexture())
        red:AddMaskTexture(mask)
        castBar.kickRed = red
    end
    if castBar.MaskTexture and not red.hasCastMask then
        red:AddMaskTexture(castBar.MaskTexture)
        red.hasCastMask = true
    end
    local fill = castBar:GetStatusBarTexture()
    local atlas = fill:GetAtlas()
    if atlas then
        red:SetAtlas(atlas)
    else
        red:SetTexture(fill:GetTexture())
    end
    red:SetDesaturated(true)
    red:SetVertexColor(unpack(BetterBlizzFramesDB.castBarNoInterruptColor or { 0.7, 0.7, 0.7, 1 }))
    local alpha = 1
    if notInterruptible ~= nil then
        alpha = C_CurveUtil.EvaluateColorValueFromBoolean(notInterruptible, 0, 1)
    end
    red:SetAlpha(C_CurveUtil.EvaluateColorValueFromBoolean(cd:IsZero(), 0, alpha))
    red:Show()
end

-- Kick soon: purple fill plus a tick where the interrupt comes back, shown
-- while the interrupt is on cooldown but will be ready before the cast ends.
-- Cast and cooldown times can be secret, so Lua never compares them. The
-- comparison happens in StatusBar fills and the anchors that follow them.
do
    local REACH = 10000 -- far wider than any castbar
    local WHITE = "Interface\\Buttons\\WHITE8X8"
    local CLAMP = "CLAMPTOBLACKADDITIVE"

    local function InvisibleBar(parent)
        local bar = CreateFrame("StatusBar", nil, parent)
        bar:SetStatusBarTexture(WHITE)
        bar:GetStatusBarTexture():SetAlpha(0)
        return bar
    end

    local function NewMask(castBar)
        local mask = castBar:CreateMaskTexture()
        mask:SetTexture(WHITE, CLAMP, CLAMP)
        return mask
    end

    local function Build(castBar)
        local fill = castBar:GetStatusBarTexture()
        local kick = {}

        -- Purple sits on the castbar itself so the spell name, spark and borders
        -- stay on top. It is cut to Blizzard's fill and to the purple window.
        kick.purple = castBar:CreateTexture(nil, "ARTWORK", nil, 7)
        kick.purple:SetAllPoints(castBar)
        kick.purple:Hide()

        local fillMask = NewMask(castBar)
        fillMask:SetAllPoints(fill)
        kick.purple:AddMaskTexture(fillMask)

        -- magnifier runs from far left of the castbar to its right end. max = cast
        -- remaining, value = cooldown remaining. A StatusBar caps its fill at max,
        -- so the fill edge sits at the castbar's right end when the cooldown
        -- outlasts the cast, and far left of the castbar when it doesn't. The
        -- window runs from that edge to far right: it covers the whole castbar or
        -- sits right of it. No sizes are read, nameplate sizes are secret.
        kick.magnifier = InvisibleBar(castBar)
        kick.magnifier:SetPoint("TOPLEFT", castBar, "TOPLEFT", -REACH, 0)
        kick.magnifier:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT")

        local windowMask = NewMask(castBar)
        windowMask:SetPoint("TOPLEFT", kick.magnifier:GetStatusBarTexture(), "TOPRIGHT")
        windowMask:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", REACH, 0)
        kick.purple:AddMaskTexture(windowMask)

        -- Tick: elapsedBar fills up to now. chainBar spans now to the cast's end,
        -- max = cast remaining, value = cooldown remaining, so its fill ends at
        -- the moment the kick comes back.
        kick.elapsedBar = InvisibleBar(castBar)
        kick.elapsedBar:SetAllPoints(castBar)

        kick.chainBar = InvisibleBar(castBar)

        kick.tick = castBar:CreateTexture(nil, "ARTWORK", nil, 7)
        kick.tick:SetColorTexture(0, 1, 0)
        kick.tick:SetWidth(2)
        kick.tick:Hide()

        local barMask = NewMask(castBar)
        barMask:SetAllPoints(castBar)
        kick.tick:AddMaskTexture(barMask)

        if castBar.MaskTexture then
            kick.purple:AddMaskTexture(castBar.MaskTexture)
            kick.tick:AddMaskTexture(castBar.MaskTexture)
        end

        castBar.bbfKickSoon = kick
        return kick
    end

    local function Hide(castBar)
        local kick = castBar.bbfKickSoon
        if kick then
            kick.purple:Hide()
            kick.tick:Hide()
        end
    end

    function BBF.UpdateKickSoon(castBar, kickNotReady, notInterruptible)
        local unit = castBar.unit
        -- Empowered casts fill differently, leave them red.
        if not kickNotReady or notInterruptible == nil or not playerKick or not unit or castBar.reverseChanneling then
            Hide(castBar)
            return
        end

        local castDuration = UnitCastingDuration(unit)
        local isChannel = false
        if castDuration == nil then
            castDuration = UnitChannelDuration(unit)
            isChannel = true
        end
        local cd = C_Spell.GetSpellCooldownDuration(playerKick, true)
        if castDuration == nil or cd == nil then
            Hide(castBar)
            return
        end
        -- Clients with secret tags only let bars take tagged secrets, and cast
        -- and cooldown times aren't tagged. Secret times there leave it red.
        if Enum.SecretTag and (castDuration:HasSecretValues() or cd:HasSecretValues()) then
            Hide(castBar)
            return
        end

        local kick = castBar.bbfKickSoon or Build(castBar)
        local total = castDuration:GetTotalDuration()
        local remaining = castDuration:GetRemainingDuration()
        local cdRemaining = cd:GetRemainingDuration()

        local fill = castBar:GetStatusBarTexture()
        local atlas = fill:GetAtlas()
        if atlas then
            kick.purple:SetAtlas(atlas)
        else
            kick.purple:SetTexture(fill:GetTexture())
        end
        kick.purple:SetDesaturated(true)
        local color = BetterBlizzFramesDB.castBarDelayedInterruptColor
        kick.purple:SetVertexColor(color[1], color[2], color[3])

        kick.magnifier:SetMinMaxValues(0, remaining)
        kick.magnifier:SetValue(cdRemaining)

        -- Casts fill left to right (value = elapsed), channels shrink right to left
        -- (value = remaining).
        local elapsedFill = kick.elapsedBar:GetStatusBarTexture()
        local chainBar = kick.chainBar
        kick.elapsedBar:SetMinMaxValues(0, total)
        chainBar:SetMinMaxValues(0, remaining)
        chainBar:SetValue(cdRemaining)
        chainBar:ClearAllPoints()
        kick.tick:ClearAllPoints()

        local chainFill = chainBar:GetStatusBarTexture()
        if isChannel then
            kick.elapsedBar:SetValue(remaining)
            chainBar:SetReverseFill(true)
            chainBar:SetPoint("TOPLEFT", castBar, "TOPLEFT")
            chainBar:SetPoint("BOTTOMRIGHT", elapsedFill, "BOTTOMRIGHT")
            kick.tick:SetPoint("TOPRIGHT", chainFill, "TOPLEFT")
            kick.tick:SetPoint("BOTTOMRIGHT", chainFill, "BOTTOMLEFT")
        else
            kick.elapsedBar:SetValue(castDuration:GetElapsedDuration())
            chainBar:SetReverseFill(false)
            chainBar:SetPoint("TOPLEFT", elapsedFill, "TOPRIGHT")
            chainBar:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT")
            kick.tick:SetPoint("TOPLEFT", chainFill, "TOPRIGHT")
            kick.tick:SetPoint("BOTTOMLEFT", chainFill, "BOTTOMRIGHT")
        end

        kick.purple:SetAlphaFromBoolean(notInterruptible, 0, 1)
        kick.tick:SetAlphaFromBoolean(notInterruptible, 0, 1)
        kick.purple:Show()
        kick.tick:Show()
    end
end
