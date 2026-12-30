-- The finish effects are originally from OmniCC
-- https://github.com/tullamods/OmniCC
--
-- Copyright (c) 2010-2025 Jason Greer and João Cardoso
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.

local MEDIA = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\"
local WHITE = { 1, 1, 1, 1 }

local function AddStep(group, kind, order, duration, smoothing, delay)
    local step = group:CreateAnimation(kind)
    step:SetOrder(order)
    step:SetSmoothing(smoothing or "NONE")
    step.baseDuration, step.baseDelay = duration, delay or 0
    group.steps[#group.steps + 1] = step
    return step
end

local function AddFade(group, order, duration, from, to, delay)
    local step = AddStep(group, "Alpha", order, duration, nil, delay)
    step:SetFromAlpha(from)
    step:SetToAlpha(to)
end

local function AddScale(group, order, duration, smoothing, size, growth, delay)
    local step = AddStep(group, "Scale", order, duration, smoothing, delay)
    step:SetOrigin("CENTER", 0, 0)
    step.size, step.growth = size, growth
    return step
end

local function AddSwell(group, order, growTime, shrinkTime, size, growth, delay)
    AddScale(group, order, growTime, "OUT", size, growth, delay)
    AddScale(group, order + 1, shrinkTime, "IN", size, growth).inverse = true
end

local function BuildFlash(peak)
    return function(group)
        AddSwell(group, 1, 0.3, 0.3, 0, peak)
        AddFade(group, 1, 0.3, 0, 1)
        AddFade(group, 2, 0.3, 1, 0)
    end
end

local function BuildBurst(group)
    AddFade(group, 1, 0.08, 0, 1)
    AddScale(group, 1, 0.55, "OUT", 1, 1.4).from = 0.5
    local spin = AddStep(group, "Rotation", 1, 0.55, "OUT")
    spin:SetOrigin("CENTER", 0, 0)
    spin:SetDegrees(-30)
    AddFade(group, 1, 0.35, 1, 0, 0.2)
end

local effects = {
    pulse = {
        speed = 1.155,
        iconAlpha = 0.7,
        build = function(group)
            AddSwell(group, 1, 0.3, 0.3, 0, 2)
            AddFade(group, 2, 0.3, 1, 0)
        end,
    },
    shine = { speed = 1.08, startAlpha = 0, texture = MEDIA .. "cdFinishShine.png", build = BuildFlash(2.5) },
    flare = { speed = 0.88, startAlpha = 0, texture = MEDIA .. "cdFinishFlare.png", build = BuildFlash(3) },
    alert = { speed = 1.15, startAlpha = 0, iconAlpha = 0.7, solid = true, centered = true, build = BuildFlash(2.5) },
    glow = {
        texture = MEDIA .. "cdFinishGlow.png",
        build = function(group)
            AddFade(group, 1, 0.12, 0, 1)
            AddScale(group, 2, 0.2, "OUT", 1, 0.17, 0.15)
            AddFade(group, 2, 0.2, 1, 0, 0.15)
        end,
        layout = function(holder, _, width, height)
            holder.frame:SetPoint("TOPLEFT", -width * 0.106, height * 0.106)
            holder.frame:SetPoint("BOTTOMRIGHT", width * 0.106, -height * 0.106)
        end,
    },
    pop = {
        speed = 0.9,
        solid = true,
        masked = true,
        build = function(group)
            AddSwell(group, 1, 0.1, 0.1, 1, 0.3)
            AddSwell(group, 3, 0.06, 0.06, 1, 0.07)
            AddFade(group, 5, 0.15, 1, 0)
        end,
    },
    sweep = {
        texture = MEDIA .. "cdFinishSweep.png",
        masked = true,
        animateIcon = true,
        build = function(group)
            AddStep(group, "Translation", 1, 0.7)
        end,
        layout = function(holder, scale, width, height)
            holder.icon:ClearAllPoints()
            holder.icon:SetSize(width * scale, height)
            holder.icon:SetPoint("RIGHT", holder.frame, "LEFT")
            holder.group.steps[1]:SetOffset(width + width * scale, 0)
        end,
    },
    burst = { texture = MEDIA .. "cdFinishBurst.png", build = BuildBurst },
    sunburst = { texture = MEDIA .. "cdFinishSunburst.png", build = BuildBurst },
    bang = {
        speed = 0.9,
        texture = MEDIA .. "cdFinishBang.png",
        build = function(group, frame)
            frame:SetPoint("TOPLEFT", 0, 1)
            frame:SetPoint("BOTTOMRIGHT", 0, 1)
            AddFade(group, 1, 0.03, 0, 1)
            AddScale(group, 1, 0.16, "OUT", 0, 2.33).from = 0.31
            AddFade(group, 1, 0.14, 1, 0, 0.12)
        end,
    },
    heartbeat = {
        solid = true,
        masked = true,
        build = function(group)
            AddSwell(group, 1, 0.09, 0.09, 1, 0.18)
            AddSwell(group, 3, 0.09, 0.14, 1, 0.3, 0.06)
            AddFade(group, 5, 0.12, 1, 0)
        end,
    },
}

local function DisableSnapping(region)
    region:SetSnapToPixelGrid(false)
    region:SetTexelSnappingBias(0)
end

local function FitIconMask(mask, button)
    local width, height = button:GetSize()
    if button.bbfCDM then
        mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
        mask:SetSize(width, height)
    else
        mask:SetAtlas("UI-HUD-ActionBar-IconFrame-Mask", false, nil, nil, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetSize(width * 1.45, height * 1.45)
    end
end

local function CopyBorder(border, button)
    local source = button.bbfBorder or button.GetNormalTexture and button:GetNormalTexture()
    if not source or not source:IsShown() then
        border:Hide()
        return
    end
    local atlas = source:GetAtlas()
    if atlas then
        border:SetAtlas(atlas)
    else
        border:SetTexture(source:GetTexture())
        border:SetTexCoord(source:GetTexCoord())
    end
    border:SetVertexColor(BBF.ReadColor(source, true))
    border:SetDesaturated(source:IsDesaturated())
    border:SetAlpha(source:GetAlpha())
    border:SetSize(source:GetSize())
    border:SetPoint("TOPLEFT", source:GetLeft() - button:GetLeft(), source:GetTop() - button:GetTop())
    border:Show()
end

local effectOrder = { "heartbeat", "pop", "pulse", "shine", "flare", "alert", "glow", "sweep", "burst", "sunburst", "bang" }

local raisedTexts = {}

local function RaiseText(raised, button, text)
    if not text then return end
    local parent = text:GetParent()
    if parent == button then
        if not button.bbfFinishTexts then
            button.bbfFinishTexts = CreateFrame("Frame", nil, button)
            button.bbfFinishTexts:SetAllPoints(button)
            button.bbfFinishTexts:SetFrameStrata("DIALOG")
        end
        text:SetParent(button.bbfFinishTexts)
        raised.texts[#raised.texts + 1] = text
    elseif not raised.frames[parent] then
        raised.frames[parent] = parent:GetFrameStrata()
        parent:SetFrameStrata("DIALOG")
    end
end

local function RaiseTexts(button)
    local raised = raisedTexts[button]
    if raised then
        raised.effects = raised.effects + 1
        return
    end
    raised = { effects = 1, texts = {}, frames = {} }
    raisedTexts[button] = raised
    RaiseText(raised, button, button.HotKey)
    RaiseText(raised, button, button.Count)
    RaiseText(raised, button, button.Name)
    RaiseText(raised, button, button.ChargeCount and button.ChargeCount.Current)
end

local function LowerTexts(button)
    local raised = raisedTexts[button]
    raised.effects = raised.effects - 1
    if raised.effects > 0 then return end
    raisedTexts[button] = nil
    for _, text in ipairs(raised.texts) do
        text:SetParent(button)
    end
    for frame, strata in pairs(raised.frames) do
        frame:SetFrameStrata(strata)
    end
end

local function CreateEffectFrame(effect)
    local holder = CreateFrame("Frame")
    holder:Hide()
    holder:SetToplevel(true)

    local frame = CreateFrame("Frame", nil, holder)
    frame:SetAllPoints(holder)
    frame:SetAlpha(effect.startAlpha or 1)

    local icon = frame:CreateTexture(nil, "OVERLAY")
    icon:SetAllPoints(frame)
    icon:SetTexture(effect.texture)
    DisableSnapping(icon)

    if effect.masked then
        holder.mask = frame:CreateMaskTexture()
        holder.mask:SetPoint("CENTER")
        DisableSnapping(holder.mask)
        icon:AddMaskTexture(holder.mask)
        if not effect.texture then
            holder.border = frame:CreateTexture(nil, "OVERLAY", nil, 1)
            DisableSnapping(holder.border)
        end
    end

    local group = (effect.animateIcon and icon or frame):CreateAnimationGroup()
    group:SetScript("OnFinished", function() holder:Hide() end)
    group.steps = {}
    effect.build(group, frame)
    holder.frame, holder.icon, holder.group = frame, icon, group

    holder:SetScript("OnHide", function()
        group:Stop()
        holder:Hide()
        effect.unused[holder] = true
        if holder.textButton then
            LowerTexts(holder.textButton)
            holder.textButton = nil
        end
    end)

    return holder
end

local function GetSelectedEffects(prefix)
    local selected = {}
    for name in BetterBlizzFramesDB[prefix .. "Type"]:gmatch("[^,]+") do
        selected[name] = true
    end
    return selected
end

function BBF.IsFinishEffectSelected(prefix, name)
    return GetSelectedEffects(prefix)[name] == true
end

function BBF.SelectFinishEffect(prefix, name, combine)
    local selected = combine and GetSelectedEffects(prefix) or {}
    selected[name] = not selected[name] or nil
    if not next(selected) then return end
    local names = {}
    for _, effectName in ipairs(effectOrder) do
        if selected[effectName] then
            names[#names + 1] = effectName
        end
    end
    BetterBlizzFramesDB[prefix .. "Type"] = table.concat(names, ",")
end

function BBF.IsFinishEffectColorable(prefix)
    for name in pairs(GetSelectedEffects(prefix)) do
        if effects[name].texture then return true end
    end
    return false
end

function BBF.CanFinishEffectBeSolid(prefix)
    for name in pairs(GetSelectedEffects(prefix)) do
        if not effects[name].solid then return true end
    end
    return false
end

local previews = {}

local function PlayEffect(prefix, button, alpha, strata, effectType, level)
    local db = BetterBlizzFramesDB
    local effect = effects[effectType]
    effect.unused = effect.unused or {}
    local holder = next(effect.unused) or CreateEffectFrame(effect)
    effect.unused[holder] = nil
    previews[holder] = strata
    local icon = holder.icon
    icon:SetBlendMode((effect.solid or db[prefix .. "Solid"]) and "BLEND" or "ADD")

    if effect.texture then
        local useColor = db[prefix .. "UseColor"]
        icon:SetDesaturated(useColor)
        icon:SetVertexColor(unpack(useColor and db[prefix .. "Color"] or WHITE))
    else
        local source = button.icon or button.Icon
        local r, g, b = BBF.ReadColor(source, true)
        icon:SetTexture(source:GetTexture())
        icon:SetTexCoord(source:GetTexCoord())
        icon:SetVertexColor(r, g, b, effect.iconAlpha or 1)
    end

    if holder.mask then FitIconMask(holder.mask, button) end
    if holder.border then CopyBorder(holder.border, button) end

    holder:ClearAllPoints()
    if effect.centered then
        holder:SetParent(UIParent)
        holder:SetSize(50, 50)
        holder:SetPoint("CENTER")
    else
        holder:SetParent(button)
        holder:SetAllPoints(button)
        holder.textButton = button
        RaiseTexts(button)
    end
    holder:SetFrameStrata(strata or "HIGH")

    local scale = db[prefix .. "Scale"]
    if effect.layout then effect.layout(holder, scale, button:GetSize()) end

    local speed = db[prefix .. "Speed"] * (effect.speed or 1)
    for _, step in ipairs(holder.group.steps) do
        step:SetDuration(step.baseDuration / speed)
        step:SetStartDelay(step.baseDelay / speed)
        if step.growth then
            local size = step.size + step.growth * scale
            if step.inverse then size = 1 / size end
            if step.from then
                step:SetScaleFrom(step.from, step.from)
                step:SetScaleTo(size, size)
            else
                step:SetScale(size, size)
            end
        end
    end
    holder:SetAlpha(alpha)
    holder:Show()
    if level and holder:GetFrameLevel() < level then
        holder:SetFrameLevel(level)
    end
    holder.group:Play()
    return holder:GetFrameLevel() + 2
end

function BBF.PlayFinishEffect(prefix, button, alpha, strata, effectType, skipAlert)
    if strata then
        for holder in pairs(previews) do
            holder:Hide()
        end
    end
    local level
    for name in (effectType or BetterBlizzFramesDB[prefix .. "Type"]):gmatch("[^,]+") do
        if name ~= "alert" then
            level = PlayEffect(prefix, button, alpha, strata, name, level)
        elseif not skipAlert then
            PlayEffect(prefix, button, alpha, strata, name)
        end
    end
end

local petGroups = { "PetActionButton", "BT4PetButton", "DominosPetActionButton" }
local stanceGroups = { "StanceButton", "BT4StanceButton", "DominosStanceButton" }
local cdmViewers = { "EssentialCooldownViewer", "UtilityCooldownViewer" }

local bars = {
    prefix = "cdFinishEffect",
    window = "CDFinishEffectWindow",
    events = {
        "PLAYER_ENTERING_WORLD",
        "ACTIONBAR_UPDATE_COOLDOWN",
        "ACTIONBAR_SLOT_CHANGED",
        "ACTIONBAR_PAGE_CHANGED",
        "UPDATE_BONUS_ACTIONBAR",
        "SPELL_UPDATE_CHARGES",
        "PET_BAR_UPDATE",
        "PET_BAR_UPDATE_COOLDOWN",
        "UPDATE_SHAPESHIFT_FORMS",
        "UPDATE_SHAPESHIFT_COOLDOWN",
    },
}
local cdm = {
    prefix = "cdmFinishEffect",
    window = "CDMFinishEffectWindow",
    events = {
        "PLAYER_ENTERING_WORLD",
        "SPELL_UPDATE_COOLDOWN",
        "SPELL_UPDATE_CHARGES",
        "BAG_UPDATE_COOLDOWN",
    },
}

local GetBaseSpell = C_Spell.GetBaseSpell or function(spellID) return spellID end
local eventFrame = CreateFrame("Frame")
local timers = {}
local alerts = {}
local updateQueued

local function CreateThresholdCurve(seconds)
    local curve = C_CurveUtil.CreateColorCurve()
    curve:SetType(Enum.LuaCurveType.Step)
    curve:AddPoint(0, CreateColor(1, 1, 1, 0))
    curve:AddPoint(seconds, CreateColor(1, 1, 1, 1))
    return curve
end

local function PlayAlerts()
    local queued = alerts
    alerts = {}
    for _, alert in pairs(queued) do
        BBF.PlayFinishEffect(alert.prefix, alert.button, alert.alpha, nil, "alert")
    end
end

local function QueueAlert(timer)
    local spellID, source = timer.spellID, timer.source
    local key = timer
    if spellID and not issecretvalue(spellID) and spellID > 0 then
        key = GetBaseSpell(spellID)
    end
    if not next(alerts) then
        C_Timer.After(0.05, PlayAlerts)
    end
    local queued = alerts[key]
    if not queued or source.alertSeconds < queued.seconds then
        alerts[key] = { prefix = source.prefix, button = timer.button, alpha = timer.alertAlpha, seconds = source.alertSeconds }
    end
end

local function OnCooldownDone(timer)
    local now, source = GetTime(), timer.source
    if not source.enabled or not timer.button:IsVisible() or now - timer.lastFinish < 1 then return end
    timer.lastFinish = now
    BBF.PlayFinishEffect(source.prefix, timer.button, timer.effectAlpha, nil, nil, true)
    if source.alertCurve then QueueAlert(timer) end
end

local function UpdateTimer(source, button, duration, spellID)
    local timer = timers[button]
    if not duration then
        if timer then timer:Clear() end
        return
    end
    if not timer then
        timer = CreateFrame("Cooldown", nil, eventFrame, "CooldownFrameTemplate")
        timer.noCooldownCount = true
        timer.source = source
        timer.button = button
        timer.lastFinish = 0
        timer:SetScript("OnCooldownDone", OnCooldownDone)
        timers[button] = timer
    end
    timer.spellID = spellID
    timer.effectAlpha = duration:EvaluateTotalDuration(source.curve).a
    timer.alertAlpha = source.alertCurve and duration:EvaluateTotalDuration(source.alertCurve).a or 0
    timer:SetCooldownFromDurationObject(duration)
end

local function GetDuration(id, charges, getChargeDuration, getCooldownDuration)
    if charges and not issecretvalue(charges.maxCharges) and charges.maxCharges > 1 then
        return getChargeDuration(id)
    end
    return getCooldownDuration(id, true)
end

local function UpdateActionButton(button, action)
    if not button:IsVisible() then return end
    local duration = HasAction(action) and GetDuration(action, C_ActionBar.GetActionCharges(action), C_ActionBar.GetActionChargeDuration, C_ActionBar.GetActionCooldownDuration)
    UpdateTimer(bars, button, duration, C_ActionBar.GetSpell(action))
end

local function UpdateBlizzardButton(button)
    if type(button.action) == "number" then
        UpdateActionButton(button, button.action)
    end
end

local function UpdateSpellButtons(groups, getInfo, spellIndex)
    for _, name in ipairs(groups) do
        for i = 1, 10 do
            local button = _G[name .. i]
            if button and button:IsVisible() then
                local spellID = select(spellIndex, getInfo(i))
                UpdateTimer(bars, button, spellID and C_Spell.GetSpellCooldownDuration(spellID, true), spellID)
            end
        end
    end
end

local function UpdateBars()
    BBF.ForEachActionButton(UpdateBlizzardButton)
    local LAB = LibStub("LibActionButton-1.0", true)
    if LAB then
        for button in pairs(LAB:GetAllButtons()) do
            if button._state_type == "action" then
                UpdateActionButton(button, tonumber(button._state_action))
            end
        end
    end
    UpdateSpellButtons(petGroups, GetPetActionInfo, 7)
    UpdateSpellButtons(stanceGroups, GetShapeshiftFormInfo, 4)
end

local function UpdateEquipSlotItem(itemFrame, slot)
    local start, duration = GetInventoryItemCooldown("player", slot)
    if issecretvalue(start) or issecretvalue(duration) then return end
    local itemID = GetInventoryItemID("player", slot)
    if not itemID or start == 0 then
        UpdateTimer(cdm, itemFrame)
        return
    end
    local object = C_DurationUtil.CreateDuration()
    object:SetTimeFromStart(start, duration)
    UpdateTimer(cdm, itemFrame, object, (select(2, C_Item.GetItemSpell(itemID))))
end

local function FindCDMBorder(itemFrame)
    itemFrame.bbfCDM = true
    for _, region in ipairs({ itemFrame:GetRegions() }) do
        if region:GetObjectType() == "Texture" and region:GetAtlas() == "UI-HUD-CoolDownManager-IconOverlay" then
            itemFrame.bbfBorder = region
        end
    end
end

local function UpdateCDMItem(itemFrame)
    if not itemFrame:IsVisible() then return end
    if not itemFrame.bbfCDM then
        FindCDMBorder(itemFrame)
    end
    local info = itemFrame.cooldownInfo
    if info and info.equipSlot then
        UpdateEquipSlotItem(itemFrame, info.equipSlot)
        return
    end
    local spellID = info and (info.spellIDForCategory or info.overrideSpellIDForCategory or info.overrideSpellID or info.spellID)
    local duration = spellID and GetDuration(spellID, C_Spell.GetSpellCharges(spellID), C_Spell.GetSpellChargeDuration, C_Spell.GetSpellCooldownDuration)
    UpdateTimer(cdm, itemFrame, duration, spellID)
end

local function UpdateCDM()
    for _, name in ipairs(cdmViewers) do
        local viewer = _G[name]
        if viewer:IsVisible() then
            for itemFrame in viewer.itemFramePool:EnumerateActive() do
                UpdateCDMItem(itemFrame)
            end
        end
    end
end

local function UpdateTimers()
    updateQueued = nil
    if bars.enabled then UpdateBars() end
    if cdm.enabled then UpdateCDM() end
end

local function QueueUpdate()
    if updateQueued then return end
    updateQueued = true
    C_Timer.After(0, UpdateTimers)
end
eventFrame:SetScript("OnEvent", QueueUpdate)

local function IsCDMVisible()
    return EssentialCooldownViewer:IsVisible() or UtilityCooldownViewer:IsVisible()
end

local function RegisterEvents()
    eventFrame:UnregisterAllEvents()
    for _, source in ipairs({ bars, cdm }) do
        if source.enabled and (source == bars or IsCDMVisible()) then
            for _, event in ipairs(source.events) do
                eventFrame:RegisterEvent(event)
            end
        end
    end
end

local function OnViewerToggled()
    if not cdm.enabled then return end
    RegisterEvents()
    QueueUpdate()
end

local function HookViewers()
    if cdm.hooked then return end
    cdm.hooked = true
    for _, name in ipairs(cdmViewers) do
        _G[name]:HookScript("OnShow", OnViewerToggled)
        _G[name]:HookScript("OnHide", OnViewerToggled)
    end
end

local function ApplySource(source)
    local db, prefix = BetterBlizzFramesDB, source.prefix
    local wasEnabled = source.enabled
    source.enabled = db[prefix]
    if not source.enabled and not wasEnabled then return end

    RegisterEvents()

    if not source.enabled then
        for _, timer in pairs(timers) do
            if timer.source == source then timer:Clear() end
        end
        return
    end
    if source == cdm then HookViewers() end

    local minDuration, longSeconds = db[prefix .. "MinDuration"], db[prefix .. "LongAlertMinutes"] * 60
    local hasAlert = BBF.IsFinishEffectSelected(prefix, "alert")
    source.alertSeconds = hasAlert and minDuration or longSeconds
    source.curve = CreateThresholdCurve(minDuration)
    source.alertCurve = (hasAlert or db[prefix .. "LongAlert"]) and CreateThresholdCurve(source.alertSeconds) or nil
    QueueUpdate()
end

local sharedSettings = { "Type", "MinDuration", "Scale", "Speed", "UseColor", "Color", "Solid", "LongAlert", "LongAlertMinutes" }
local copying

local function ApplyShared(source, other)
    local db = BetterBlizzFramesDB
    if db.finishEffectShared and not copying then
        copying = true
        if source.enabled ~= nil and source.enabled ~= db[source.prefix] then
            db[other.prefix] = db[source.prefix]
        end
        for _, setting in ipairs(sharedSettings) do
            local value = db[source.prefix .. setting]
            db[other.prefix .. setting] = setting == "Color" and { unpack(value) } or value
        end
        local window = BBF[other.window]
        if window then
            window.Refresh()
        end
        ApplySource(other)
        copying = nil
    end
    ApplySource(source)
end

function BBF.CDFinishEffect()
    ApplyShared(bars, cdm)
end

function BBF.CDMFinishEffect()
    ApplyShared(cdm, bars)
end
