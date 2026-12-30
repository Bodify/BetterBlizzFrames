local buttonGroups = {
    { "ActionButton", 12 },
    { "MultiBarBottomLeftButton", 12 },
    { "MultiBarBottomRightButton", 12 },
    { "MultiBarRightButton", 12 },
    { "MultiBarLeftButton", 12 },
    { "MultiBar5Button", 12 },
    { "MultiBar6Button", 12 },
    { "MultiBar7Button", 12 },
    { "PetActionButton", 10 },
    { "StanceButton", 10 },
    { "PossessButton", 2 },
    { "OverrideActionBarButton", 6 },
    { "ExtraActionButton", 1 },
}

local dominosGroups = {
    { "DominosActionButton", 168 },
    { "DominosPetActionButton", 12 },
    { "DominosStanceButton", 12 },
    { "MultiBarLeftActionButton", 12 },
    { "MultiBarBottomLeftActionButton", 12 },
    { "MultiBarBottomRightActionButton", 12 },
    { "MultiBarRightActionButton", 12 },
    { "MultiBar5ActionButton", 12 },
    { "MultiBar6ActionButton", 12 },
    { "MultiBar7ActionButton", 12 },
}

function BBF.ForEachActionButton(func)
    for _, group in ipairs(buttonGroups) do
        for i = 1, group[2] do
            local button = _G[group[1] .. i]
            if button then func(button) end
        end
    end
    if C_AddOns.IsAddOnLoaded("Dominos") then
        for _, group in ipairs(dominosGroups) do
            for i = 1, group[2] do
                local button = _G[group[1] .. i]
                if button then func(button) end
            end
        end
    end
end

local rangeOn, rangeHooked, rangeIconMode, rangeDesat
local rangeOverlays = {}
local rangeButtons = {}

local function GetActionInRange(action)
    if C_ActionBar.IsActionInRange then
        return C_ActionBar.IsActionInRange(action)
    end
    return IsActionInRange(action)
end

local function SetOverlayColor(overlay)
    local c = BetterBlizzFramesDB.actionBarRangeOverlayColor or { 1, 0, 0, 0.35 }
    overlay:SetVertexColor(c[1], c[2], c[3], c[4] or 0.35)
end

local function GetRangeOverlay(button)
    local overlay = button.bbfRangeOverlay
    if overlay then return overlay end
    local icon = button.icon or button.Icon
    if not icon then return end

    overlay = button:CreateTexture(nil, "ARTWORK", nil, -1)
    overlay:SetAllPoints(icon)
    overlay:SetColorTexture(1, 1, 1, 1)
    SetOverlayColor(overlay)
    if icon.GetNumMaskTextures then
        for i = 1, icon:GetNumMaskTextures() do
            local mask = icon:GetMaskTexture(i)
            if mask then overlay:AddMaskTexture(mask) end
        end
    end
    overlay:Hide()
    button.bbfRangeOverlay = overlay
    rangeOverlays[#rangeOverlays + 1] = overlay
    return overlay
end

local function UpdateIconTint(button)
    local tint = rangeOn and (rangeIconMode or rangeDesat) and button.bbfOutOfRange or false
    if not tint and not button.bbfRangeTinted then return end
    local icon = button.icon or button.Icon
    if not icon then return end
    button.bbfRangeTinting = true
    if tint then
        if rangeIconMode then
            local c = BetterBlizzFramesDB.actionBarRangeIconColor or { 0.59, 0.24, 0.22, 1 }
            icon:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
        else
            icon:SetVertexColor(button.bbfIconR or 1, button.bbfIconG or 1, button.bbfIconB or 1, button.bbfIconA or 1)
        end
        icon:SetDesaturated(rangeDesat or button.bbfIconDesat or false)
    else
        icon:SetVertexColor(button.bbfIconR or 1, button.bbfIconG or 1, button.bbfIconB or 1, button.bbfIconA or 1)
        icon:SetDesaturated(button.bbfIconDesat or false)
    end
    button.bbfRangeTinted = tint
    button.bbfRangeTinting = nil
end

local function HookIcon(button)
    if button.bbfRangeIconHooked then return end
    local icon = button.icon or button.Icon
    if not icon then return end
    button.bbfRangeIconHooked = true
    button.bbfIconR, button.bbfIconG, button.bbfIconB, button.bbfIconA = BBF.ReadColor(icon, true)
    button.bbfIconDesat = icon.IsDesaturated and icon:IsDesaturated() or false
    hooksecurefunc(icon, "SetVertexColor", function(_, r, g, b, a)
        if button.bbfRangeTinting then return end
        button.bbfIconR, button.bbfIconG, button.bbfIconB, button.bbfIconA = r, g, b, a
        if button.bbfRangeTinted then UpdateIconTint(button) end
    end)
    hooksecurefunc(icon, "SetDesaturated", function(_, desaturated)
        if button.bbfRangeTinting then return end
        button.bbfIconDesat = desaturated and true or false
        if button.bbfRangeTinted then UpdateIconTint(button) end
    end)
end

local function ApplyRange(button, outOfRange)
    if not button.bbfRangeTracked then
        button.bbfRangeTracked = true
        rangeButtons[#rangeButtons + 1] = button
    end
    button.bbfOutOfRange = outOfRange
    local overlay = button.bbfRangeOverlay
    if not rangeIconMode then
        overlay = GetRangeOverlay(button)
    end
    if overlay then
        SetOverlayColor(overlay)
        overlay:SetShown(rangeOn and outOfRange and not rangeIconMode or false)
    end
    if rangeIconMode or rangeDesat then
        HookIcon(button)
    end
    UpdateIconTint(button)
end

local function SyncActionRange(button)
    if not rangeOn or type(button.action) ~= "number" then return end
    ApplyRange(button, GetActionInRange(button.action) == false)
end

local function OnRangeIndicator(button, checksRange, inRange)
    if not rangeOn then return end
    ApplyRange(button, checksRange and not inRange and true or false)
end

function BBF.ActionBarRangeColor()
    local db = BetterBlizzFramesDB
    rangeOn = db.actionBarRangeColor and true or false
    rangeIconMode = not db.actionBarRangeUseOverlay
    rangeDesat = db.actionBarRangeDesaturate and true or false

    if rangeOn and not rangeHooked and ActionButton_UpdateRangeIndicator then
        rangeHooked = true
        hooksecurefunc("ActionButton_UpdateRangeIndicator", OnRangeIndicator)
        if EventRegistry and EventRegistry.RegisterCallback then
            EventRegistry:RegisterCallback("ActionButton.OnActionChanged", function(_, button)
                SyncActionRange(button)
            end, BBF)
        end
    end

    for _, overlay in ipairs(rangeOverlays) do
        SetOverlayColor(overlay)
        if not rangeOn then overlay:Hide() end
    end

    for _, button in ipairs(rangeButtons) do
        if rangeOn then
            ApplyRange(button, button.bbfOutOfRange)
        else
            UpdateIconTint(button)
        end
    end

    if rangeOn then
        BBF.ForEachActionButton(SyncActionRange)
    end

    BBF.RefreshInterruptIconRange()
end

local cdTextOn, cdTextHooked, cdTextPending, cdFormatter, combatFrame, labFrame, labHooked
local cdTextButtons = {}
local labButtons = {}

local hookGroups = {
    { "PetActionButton", 10 },
    { "StanceButton", 10 },
    { "BT4PetButton", 10 },
    { "BT4StanceButton", 10 },
    { "DominosPetActionButton", 12 },
    { "DominosStanceButton", 12 },
}

local function CanFormatCooldowns()
    return C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and BBF.GetTimerFormatter and true or false
end
BBF.CanFormatCooldownText = CanFormatCooldowns

local function ShowCountdownNumbers()
    return C_CVar.GetCVarBool("countdownForCooldowns") and true or false
end

local function ShowButtonNumbers(button)
    if button.bbfCDHook then
        return not button.bbfOrigHide and ShowCountdownNumbers()
    end
    local count = button.__LAB_Version and button.config.cooldownCount
    if count == nil then return ShowCountdownNumbers() end
    return count
end

local function GetCountdownText(cooldown)
    if cooldown.GetCountdownFontString then
        return cooldown:GetCountdownFontString()
    end
    local region = cooldown:GetRegions()
    if region and region.GetObjectType and region:GetObjectType() == "FontString" then
        return region
    end
end

local function SyncCountdownFont(button)
    local source = GetCountdownText(button.cooldown)
    local target = GetCountdownText(button.bbfCDText)
    if not source or not target then return end
    local font, size, flags = source:GetFont()
    if font then
        BBF.SetFont(target, font, size, flags)
    end
    target:SetScale(source:GetScale())
end

local function MirrorHookCooldown(text, start, duration, modRate)
    if duration > 1.5 then
        text:SetCooldown(start, duration, modRate or 1)
    else
        text:Clear()
    end
end

local function OnHookSetCooldown(cooldown, start, duration, modRate)
    local text = cooldown:GetParent().bbfCDText
    if cdTextOn and text then MirrorHookCooldown(text, start, duration, modRate) end
end

local function OnHookClear(cooldown)
    local text = cooldown:GetParent().bbfCDText
    if cdTextOn and text then text:Clear() end
end

local function MirrorCooldown(button)
    local text = button.bbfCDText
    if not text then return end
    if button.bbfCDHook then
        local start, duration = button.cooldown:GetCooldownTimes()
        if cdTextOn and start and duration then
            MirrorHookCooldown(text, start / 1000, duration / 1000)
        else
            text:Clear()
        end
        return
    end
    local action = button.action
    if not cdTextOn or type(action) ~= "number" then
        text:Clear()
        return
    end
    if C_ActionBar.GetActionCooldownDuration and C_ActionBar.GetActionCooldown and text.SetCooldownFromDurationObject then
        local info = C_ActionBar.GetActionCooldown(action)
        if info and info.isActive and not info.isOnGCD then
            text:SetCooldownFromDurationObject(C_ActionBar.GetActionCooldownDuration(action))
        else
            text:Clear()
        end
    else
        local start, duration, enable, modRate = GetActionCooldown(action)
        if start and duration and duration > 1.5 and enable ~= 0 and enable ~= false then
            text:SetCooldown(start, duration, modRate or 1)
        else
            text:Clear()
        end
    end
end

local function EnsureCooldownText(button, hookMode)
    if button.bbfCDText then return button.bbfCDText end
    local source = button.cooldown
    if not source or (not hookMode and type(button.action) ~= "number") then return end
    if hookMode then
        button.bbfCDHook = true
        button.bbfOrigHide = source:GetHideCountdownNumbers()
        hooksecurefunc(source, "SetCooldown", OnHookSetCooldown)
        hooksecurefunc(source, "Clear", OnHookClear)
    end
    local text = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    text:SetAllPoints(source)
    text:SetDrawSwipe(false)
    text:SetDrawEdge(false)
    text:SetDrawBling(false)
    text:SetFrameLevel(button:GetFrameLevel() + 1)
    text.noCooldownCount = true
    button.bbfCDText = text
    cdTextButtons[#cdTextButtons + 1] = button
    return text
end

local function StyleButton(button, hookMode)
    if not button.bbfCDText and InCombatLockdown() then
        cdTextPending = true
        return
    end
    local text = EnsureCooldownText(button, hookMode)
    if not text then return end
    text:SetCountdownFormatter(cdFormatter)
    text:SetHideCountdownNumbers(not ShowButtonNumbers(button))
    button.cooldown:SetHideCountdownNumbers(true)
    SyncCountdownFont(button)
    text:Show()
    MirrorCooldown(button)
end

local function UnstyleButton(button)
    local text = button.bbfCDText
    text:Clear()
    text:Hide()
    if button.bbfCDHook then
        button.cooldown:SetHideCountdownNumbers(button.bbfOrigHide)
    else
        button.cooldown:SetHideCountdownNumbers(not ShowButtonNumbers(button))
    end
end

local function StyleHookButtons()
    for _, group in ipairs(hookGroups) do
        for i = 1, group[2] do
            local button = _G[group[1] .. i]
            if button then StyleButton(button, true) end
        end
    end
end

local function HookCooldownText()
    if cdTextHooked then return end
    cdTextHooked = true
    if ActionButton_UpdateCooldown then
        hooksecurefunc("ActionButton_UpdateCooldown", function(button)
            if cdTextOn then MirrorCooldown(button) end
        end)
    end
    if ActionButton_UpdateCooldownNumberHidden then
        hooksecurefunc("ActionButton_UpdateCooldownNumberHidden", function(button)
            if not cdTextOn or not button.bbfCDText then return end
            button.cooldown:SetHideCountdownNumbers(true)
            button.bbfCDText:SetHideCountdownNumbers(not ShowCountdownNumbers())
        end)
    end
    if CVarCallbackRegistry then
        CVarCallbackRegistry:RegisterCallback("countdownForCooldowns", function()
            if not cdTextOn then return end
            for _, button in ipairs(cdTextButtons) do
                if button.bbfCDHook then
                    button.bbfCDText:SetHideCountdownNumbers(not ShowButtonNumbers(button))
                end
            end
        end, BBF)
    end
end

local function OnLabHideNumbers(cooldown, hide)
    local button = cooldown:GetParent()
    if not cdTextOn or not button.bbfCDText then return end
    button.bbfCDText:SetHideCountdownNumbers(not ShowButtonNumbers(button))
    if not hide then cooldown:SetHideCountdownNumbers(true) end
end

local function StyleLabButton(button)
    if button._state_type ~= "action" then return end
    if not labButtons[button] then
        labButtons[button] = true
        hooksecurefunc(button.cooldown, "SetHideCountdownNumbers", OnLabHideNumbers)
    end
    StyleButton(button)
end

local function StyleLabButtons()
    local LAB = LibStub("LibActionButton-1.0", true)
    if not LAB then return end
    for button in pairs(LAB:GetAllButtons()) do
        StyleLabButton(button)
    end
    if labHooked then return end
    labHooked = true
    LAB.RegisterCallback(BBF, "OnButtonUpdate", function(_, button)
        if not cdTextOn then return end
        if button.bbfCDText then
            MirrorCooldown(button)
        else
            StyleLabButton(button)
        end
    end)
    labFrame = CreateFrame("Frame")
    labFrame:SetScript("OnEvent", function()
        for button in pairs(labButtons) do
            if button.bbfCDText then MirrorCooldown(button) end
        end
    end)
end

function BBF.ActionBarCooldownTextColor()
    local db = BetterBlizzFramesDB
    local enabled = db.actionBarCDTextColor and CanFormatCooldowns()
    if not enabled and not cdTextOn then return end
    cdTextOn = enabled

    if not enabled then
        for _, button in ipairs(cdTextButtons) do
            UnstyleButton(button)
        end
        if combatFrame then combatFrame:UnregisterAllEvents() end
        if labFrame then labFrame:UnregisterAllEvents() end
        return
    end

    HookCooldownText()
    cdFormatter = BBF.GetTimerFormatter(
        db.actionBarCDTextLowColor or { 1, 0.1, 0.1, 1 },
        db.actionBarCDTextLowThreshold or 6,
        db.actionBarCDTextMilliseconds,
        false,
        db.actionBarCDTextBaseColor or { 1, 1, 0.1, 1 },
        db.actionBarCDTextHighThreshold or 30,
        db.actionBarCDTextHighColor or { 1, 1, 1, 1 }
    )
    cdTextPending = nil
    BBF.ForEachActionButton(StyleButton)
    StyleHookButtons()
    StyleLabButtons()
    if labFrame then labFrame:RegisterEvent("ACTIONBAR_UPDATE_COOLDOWN") end

    if cdTextPending then
        if not combatFrame then
            combatFrame = CreateFrame("Frame")
            combatFrame:SetScript("OnEvent", function(self)
                self:UnregisterAllEvents()
                BBF.ActionBarCooldownTextColor()
            end)
        end
        combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    elseif combatFrame then
        combatFrame:UnregisterAllEvents()
    end
end

local stackColorOn, stackLabHooked
local stackTexts = {}
local stackLabOwner = {}

local function ApplyStackColor(text)
    local color = stackColorOn and BetterBlizzFramesDB.actionBarStackTextColorRGB or text.bbfStackBase
    text.bbfStackColored = stackColorOn
    text.bbfStackBusy = true
    text:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
    text.bbfStackBusy = nil
end

local function OnStackColorSet(text, r, g, b, a)
    if text.bbfStackBusy then return end
    text.bbfStackBase = { r, g, b, a }
    if stackColorOn then ApplyStackColor(text) end
end

local function TrackStackText(button)
    local text = button.Count
    if not text or text.bbfStackBase then return end
    text.bbfStackBase = { BBF.ReadColor(text, true) }
    stackTexts[#stackTexts + 1] = text
    hooksecurefunc(text, "SetVertexColor", OnStackColorSet)
    hooksecurefunc(text, "SetTextColor", OnStackColorSet)
    ApplyStackColor(text)
end

local function TrackLabStackTexts()
    local LAB = LibStub("LibActionButton-1.0", true)
    if not LAB then return end
    for button in pairs(LAB:GetAllButtons()) do
        TrackStackText(button)
    end
    if stackLabHooked then return end
    stackLabHooked = true
    LAB.RegisterCallback(stackLabOwner, "OnButtonUpdate", function(_, button)
        if stackColorOn then TrackStackText(button) end
    end)
end

function BBF.ActionBarStackTextColor()
    local enabled = BetterBlizzFramesDB.actionBarStackTextColor and true or false
    if not enabled and not stackColorOn then return end
    stackColorOn = enabled
    for _, text in ipairs(stackTexts) do
        ApplyStackColor(text)
    end
    if enabled then
        BBF.ForEachActionButton(TrackStackText)
        TrackLabStackTexts()
    end
end

local cdFontOn

local function ApplyCooldownFont(button)
    local cooldown = button.cooldown or button.Cooldown
    local text = cooldown and GetCountdownText(cooldown)
    if not text then return end
    local orig = text.bbfOrigFont
    if not orig then
        if not cdFontOn then return end
        local font, size, flags = text:GetFont()
        if not font then return end
        orig = { font, size, flags }
        text.bbfOrigFont = orig
    end
    if cdFontOn then
        local db = BetterBlizzFramesDB
        local LSM = LibStub("LibSharedMedia-3.0")
        local font = db.actionBarCDFont and LSM:Fetch(LSM.MediaType.FONT, db.actionBarCDFont) or orig[1]
        local size = tonumber(db.actionBarCDFontSize) or orig[2]
        local flags = db.actionBarCDFontOutline
        if flags == nil then flags = orig[3] end
        BBF.SetFontShadow(text, "actionBarCDFontShadow")
        BBF.SetFont(text, font, size, BBF.FontFlags(flags))
    else
        if text.bbfOgShadow then
            BBF.SetFontShadow(text)
        end
        text:SetFont(orig[1], orig[2], orig[3])
    end
end

function BBF.ActionBarCooldownFont()
    local enabled = BetterBlizzFramesDB.changeActionBarCDFont and true or false
    if not enabled and not cdFontOn then return end
    cdFontOn = enabled
    BBF.ForEachActionButton(ApplyCooldownFont)
    if cdTextOn then
        BBF.ActionBarCooldownTextColor()
    end
end

local cdmTextOn, cdmFormatter, cdmHideSwipe, cdmDarkSwipe
local cdmCooldowns = {}
local cdmViewers = { "EssentialCooldownViewer", "UtilityCooldownViewer", "BuffIconCooldownViewer" }

local function ApplyCDMSwipe(cooldown)
    cooldown.bbfSwipeSetting = true
    if cdmHideSwipe then
        cooldown:SetDrawSwipe(false)
    else
        cooldown:SetDrawSwipe(cooldown.bbfDrawSwipe)
    end
    if cdmDarkSwipe then
        cooldown:SetSwipeColor(0, 0, 0, 0.8)
    else
        cooldown:SetSwipeColor(cooldown.bbfSwipeR, cooldown.bbfSwipeG, cooldown.bbfSwipeB, cooldown.bbfSwipeA)
    end
    cooldown.bbfSwipeSetting = nil
end

local function OnCDMSetDrawSwipe(cooldown, draw)
    if cooldown.bbfSwipeSetting then return end
    cooldown.bbfDrawSwipe = draw
    if cdmHideSwipe then
        cooldown.bbfSwipeSetting = true
        cooldown:SetDrawSwipe(false)
        cooldown.bbfSwipeSetting = nil
    end
end

local function OnCDMSetSwipeColor(cooldown, r, g, b, a)
    if cooldown.bbfSwipeSetting then return end
    cooldown.bbfSwipeR, cooldown.bbfSwipeG, cooldown.bbfSwipeB, cooldown.bbfSwipeA = r, g, b, a
    if cdmDarkSwipe then
        cooldown.bbfSwipeSetting = true
        cooldown:SetSwipeColor(0, 0, 0, 0.8)
        cooldown.bbfSwipeSetting = nil
    end
end

local function StyleCDMCooldown(cooldown)
    if not cdmCooldowns[cooldown] then
        cdmCooldowns[cooldown] = true
        cooldown.bbfDrawSwipe = true
        cooldown.bbfSwipeR, cooldown.bbfSwipeG, cooldown.bbfSwipeB, cooldown.bbfSwipeA = 0, 0, 0, 0.7
        hooksecurefunc(cooldown, "SetDrawSwipe", OnCDMSetDrawSwipe)
        hooksecurefunc(cooldown, "SetSwipeColor", OnCDMSetSwipeColor)
    end
    cooldown:SetCountdownFormatter(cdmTextOn and cdmFormatter or nil)
    if cdmHideSwipe or cdmDarkSwipe then
        ApplyCDMSwipe(cooldown)
    end
end

local cdmFontOn

local function ApplyCDMFont(text, prefix)
    if not text then return end
    local orig = text.bbfCDMFont
    if not orig then
        if not cdmFontOn then return end
        local font, size, flags = text:GetFont()
        if not font then return end
        orig = { font, size, flags }
        text.bbfCDMFont = orig
    end
    if cdmFontOn then
        local db = BetterBlizzFramesDB
        local name = db[prefix .. "Font"]
        local LSM = LibStub("LibSharedMedia-3.0")
        local font = name and LSM:Fetch(LSM.MediaType.FONT, name) or orig[1]
        local size = tonumber(db[prefix .. "FontSize"]) or orig[2]
        local flags = db[prefix .. "FontOutline"]
        if flags == nil then flags = orig[3] end
        BBF.SetFontShadow(text, "cdmFontShadow")
        BBF.SetFont(text, font, size, BBF.FontFlags(flags))
    else
        if text.bbfOgShadow then
            BBF.SetFontShadow(text)
        end
        text:SetFont(orig[1], orig[2], orig[3])
    end
end

local function ApplyCDMOffset(cooldown)
    local text = GetCountdownText(cooldown)
    if not text then return end
    ApplyCDMFont(text, "cdmCD")
    local db = BetterBlizzFramesDB
    local x = cdmFontOn and db.cdmCDFontX or 0
    local y = cdmFontOn and db.cdmCDFontY or 0
    if x == 0 and y == 0 then
        local points = text.bbfCDMPoints
        if not points then return end
        text.bbfCDMPoints = nil
        text:ClearAllPoints()
        for _, point in ipairs(points) do
            text:SetPoint(point[1], point[2], point[3], point[4], point[5])
        end
        return
    end
    if not text.bbfCDMPoints then
        local points = {}
        for i = 1, text:GetNumPoints() do
            points[i] = { text:GetPoint(i) }
        end
        text.bbfCDMPoints = points
    end
    text:ClearAllPoints()
    text:SetPoint("CENTER", cooldown, "CENTER", x, y)
end

local function StyleCDMFonts(itemFrame)
    local cooldown = itemFrame.Cooldown
    if cooldown then
        ApplyCDMOffset(cooldown)
    end
    if itemFrame.ChargeCount then
        ApplyCDMFont(itemFrame.ChargeCount.Current, "cdmStack")
    end
    if itemFrame.Applications then
        ApplyCDMFont(itemFrame.Applications.Applications, "cdmStack")
    end
    local bar = itemFrame.Bar
    if bar then
        ApplyCDMFont(itemFrame.Icon.Applications, "cdmStack")
        ApplyCDMFont(bar.Name, "cdmBar")
        ApplyCDMFont(bar.Duration, "cdmBar")
    end
end

local function OnCDMFontAcquire(_, itemFrame)
    StyleCDMFonts(itemFrame)
end

local function OnDefensiveSetFontObject(text)
    if cdmFontOn then
        ApplyCDMFont(text, "cdmCD")
    end
end

local function StyleDefensiveFonts(button)
    local duration = button.Duration
    if cdmFontOn and not duration.bbfCDMFontHooked then
        duration.bbfCDMFontHooked = true
        hooksecurefunc(duration, "SetFontObject", OnDefensiveSetFontObject)
    end
    ApplyCDMFont(duration, "cdmCD")
    ApplyCDMFont(button.Count, "cdmStack")
    if button.bbfDefText then
        ApplyCDMOffset(button.bbfDefText)
    end
end

function BBF.CDMFonts()
    local enabled = BetterBlizzFramesDB.changeCDMFont and true or false
    if not enabled and not cdmFontOn then return end
    cdmFontOn = enabled
    for _, name in ipairs({ "EssentialCooldownViewer", "UtilityCooldownViewer", "BuffIconCooldownViewer", "BuffBarCooldownViewer" }) do
        local viewer = _G[name]
        if viewer then
            if not viewer.bbfCDMFontHooked then
                viewer.bbfCDMFontHooked = true
                hooksecurefunc(viewer, "OnAcquireItemFrame", OnCDMFontAcquire)
            end
            for itemFrame in viewer.itemFramePool:EnumerateActive() do
                StyleCDMFonts(itemFrame)
            end
        end
    end
    if ExternalDefensivesFrame then
        for _, button in ipairs(ExternalDefensivesFrame.auraFrames) do
            if not button.isAuraAnchor then
                StyleDefensiveFonts(button)
            end
        end
    end
end

local function OnCDMAcquireItem(_, itemFrame)
    StyleCDMCooldown(itemFrame.Cooldown)
end

local function RefreshCDMCooldowns()
    for _, name in ipairs(cdmViewers) do
        local viewer = _G[name]
        if viewer then
            if not viewer.bbfCDMHooked then
                viewer.bbfCDMHooked = true
                hooksecurefunc(viewer, "OnAcquireItemFrame", OnCDMAcquireItem)
            end
            for itemFrame in viewer.itemFramePool:EnumerateActive() do
                StyleCDMCooldown(itemFrame.Cooldown)
            end
        end
    end
    for cooldown in pairs(cdmCooldowns) do
        StyleCDMCooldown(cooldown)
    end
end

function BBF.CDMSwipe()
    local db = BetterBlizzFramesDB
    local hide = db.cdmHideSwipe and true or false
    local dark = db.cdmDarkSwipe and true or false
    if not hide and not dark and not cdmHideSwipe and not cdmDarkSwipe then return end
    cdmHideSwipe, cdmDarkSwipe = hide, dark
    RefreshCDMCooldowns()
    if not hide or not dark then
        for cooldown in pairs(cdmCooldowns) do
            ApplyCDMSwipe(cooldown)
        end
    end
end

local function SyncDefensiveText(button)
    local text = button.bbfDefText
    local info = button.buttonInfo
    local duration = cdmTextOn and not button.isExample and button:IsShown() and info and info.auraInstanceID
        and C_UnitAuras.GetAuraDuration(button.unit or "player", info.auraInstanceID)
    if duration then
        text:SetCooldownFromDurationObject(duration)
    else
        text:Clear()
    end
end

local function StyleDefensiveButton(button)
    local text = button.bbfDefText
    if not text then
        text = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        text:SetAllPoints(button.Icon)
        text:SetDrawSwipe(false)
        text:SetDrawEdge(false)
        text:SetDrawBling(false)
        text:SetHideCountdownNumbers(false)
        text.noCooldownCount = true
        button.bbfDefText = text
        hooksecurefunc(button, "Update", SyncDefensiveText)
        ApplyCDMOffset(text)
    end
    if cdmTextOn then
        text:SetCountdownFormatter(cdmFormatter)
        text:Show()
        button.Duration:SetAlpha(0)
    else
        text:Hide()
        button.Duration:SetAlpha(1)
    end
    SyncDefensiveText(button)
end

function BBF.CDMCooldownTextColor()
    local db = BetterBlizzFramesDB
    local enabled = db.cdmCDTextColor and CanFormatCooldowns()
    if not enabled and not cdmTextOn then return end
    cdmTextOn = enabled

    if enabled then
        cdmFormatter = BBF.GetTimerFormatter(
            db.cdmCDTextLowColor or { 1, 0.1, 0.1, 1 },
            db.cdmCDTextLowThreshold or 6,
            db.cdmCDTextMilliseconds,
            false,
            db.cdmCDTextBaseColor or { 1, 1, 0.1, 1 },
            db.cdmCDTextHighThreshold or 30,
            db.cdmCDTextHighColor or { 1, 1, 1, 1 }
        )
    end

    RefreshCDMCooldowns()

    if ExternalDefensivesFrame then
        for _, button in ipairs(ExternalDefensivesFrame.auraFrames) do
            if not button.isAuraAnchor then
                StyleDefensiveButton(button)
            end
        end
    end
end

local slotArtGroups = {
    { "MultiBarBottomLeftButton", 12 },
    { "MultiBarBottomRightButton", 12 },
    { "MultiBarRightButton", 12 },
    { "MultiBarLeftButton", 12 },
    { "MultiBar5Button", 12 },
    { "MultiBar6Button", 12 },
    { "MultiBar7Button", 12 },
    { "PetActionButton", 10 },
    { "StanceButton", 10 },
    { "PossessButton", 2 },
}

local slotArtOn

local function ApplySlotArt(button)
    if not button.SlotArt or not button.SlotBackground then return end
    local small = button:GetWidth() < 40
    if slotArtOn then
        button.SlotArt:Show()
        button.SlotBackground:Hide()
        local w, h = 46, 45
        if small then w, h = 46 * 30 / 45, 30 end
        button:SetNormalAtlas("UI-HUD-ActionBar-IconFrame")
        button.NormalTexture:SetDrawLayer("OVERLAY")
        button.NormalTexture:SetSize(w, h)
        button:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-Down")
        button.PushedTexture:SetDrawLayer("OVERLAY")
        button.PushedTexture:SetSize(w, h)
    else
        button.SlotArt:Hide()
        button.SlotBackground:Show()
        local size = small and 35 or 51
        button:SetNormalAtlas("UI-HUD-ActionBar-IconFrame-AddRow")
        button.NormalTexture:SetDrawLayer("OVERLAY")
        button.NormalTexture:SetSize(size, size)
        button:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-AddRow-Down")
        button.PushedTexture:SetDrawLayer("OVERLAY")
        button.PushedTexture:SetSize(size, size)
    end
end

function BBF.ActionBarSlotArt()
    local enabled = BetterBlizzFramesDB.actionBarSlotArt and true or false
    if not enabled and not slotArtOn then return end
    slotArtOn = enabled
    for _, group in ipairs(slotArtGroups) do
        for i = 1, group[2] do
            local button = _G[group[1] .. i]
            if button and button.SlotArt then
                if not button.bbfSlotArtHooked and button.UpdateButtonArt then
                    button.bbfSlotArtHooked = true
                    hooksecurefunc(button, "UpdateButtonArt", function(self)
                        if slotArtOn then ApplySlotArt(self) end
                    end)
                end
                ApplySlotArt(button)
            end
        end
    end
end

local shortKeysOn
local shortKeyHotKeys = {}
local modifierLetters = { SHIFT = "S", CTRL = "C", ALT = "A", META = "M", CMD = "M" }
local shortKeyNames
local numpadSymbols = { DECIMAL = ".", DIVIDE = "/", MINUS = "-", MULTIPLY = "*", PLUS = "+" }

local function BuildKeyNames()
    modifierLetters[SHIFT_KEY_TEXT] = "S"
    modifierLetters[CTRL_KEY_TEXT] = "C"
    modifierLetters[ALT_KEY_TEXT] = "A"
    if META_KEY_TEXT then modifierLetters[META_KEY_TEXT] = "M" end

    shortKeyNames = {}
    for i = 1, 31 do
        for _, name in ipairs({ "KEY_BUTTON" .. i, "KEY_BUTTON" .. i .. "_ABBR" }) do
            if _G[name] then shortKeyNames[_G[name]] = "M" .. i end
        end
    end
    for _, dir in ipairs({ "UP", "DOWN" }) do
        local short = dir == "UP" and "MU" or "MD"
        for _, name in ipairs({ "KEY_MOUSEWHEEL" .. dir, "KEY_MOUSEWHEEL" .. dir .. "_ABBR" }) do
            if _G[name] then shortKeyNames[_G[name]] = short end
        end
    end

    local function AddNumpadKey(key, short)
        shortKeyNames["NUMPAD" .. key] = "N" .. short
        for _, name in ipairs({ "KEY_NUMPAD" .. key, "KEY_NUMPAD" .. key .. "_ABBR" }) do
            if _G[name] then shortKeyNames[_G[name]] = "N" .. short end
        end
    end
    for i = 0, 9 do AddNumpadKey(i, i) end
    for key, symbol in pairs(numpadSymbols) do AddNumpadKey(key, symbol) end
end

local function ShortenKeyText(text)
    local prefix = ""
    local mod, rest = text:match("^([^%-]+)%-(.+)$")
    while mod do
        local letter = modifierLetters[mod] or modifierLetters[mod:upper()] or (#mod == 1 and mod:upper())
        if not letter then break end
        prefix = prefix .. letter
        text = rest
        mod, rest = text:match("^([^%-]+)%-(.+)$")
    end
    return prefix .. (shortKeyNames[text] or text)
end

local function OnHotKeySetText(hotKey, text)
    if not shortKeysOn or not text then return end
    local short = ShortenKeyText(text)
    if short ~= text then
        hotKey.bbfFullText = text
        hotKey:SetText(short)
    end
end

local function HookHotKey(button)
    local hotKey = button.HotKey
    if not hotKey then return end
    if not shortKeyHotKeys[hotKey] then
        shortKeyHotKeys[hotKey] = true
        hooksecurefunc(hotKey, "SetText", OnHotKeySetText)
    end
    local text = hotKey:GetText()
    if text then OnHotKeySetText(hotKey, text) end
end

function BBF.ShortenKeybinds()
    local enabled = BetterBlizzFramesDB.shortenKeybinds and true or false
    if not enabled and not shortKeysOn then return end
    shortKeysOn = enabled
    if enabled then
        if not shortKeyNames then BuildKeyNames() end
        BBF.ForEachActionButton(HookHotKey)
        for i = 1, 180 do
            local button = _G["BT4Button" .. i]
            if button then HookHotKey(button) end
        end
    else
        for hotKey in pairs(shortKeyHotKeys) do
            if hotKey.bbfFullText then
                hotKey:SetText(hotKey.bbfFullText)
                hotKey.bbfFullText = nil
            end
        end
    end
end
