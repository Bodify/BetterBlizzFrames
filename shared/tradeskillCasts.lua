local enabled
local hooked

local STOP_EVENTS = {
    UNIT_SPELLCAST_STOP = true,
    UNIT_SPELLCAST_CHANNEL_STOP = true,
    UNIT_SPELLCAST_INTERRUPTED = true,
}

local BAR_ANIMS = { "FadeOutAnim", "HoldFadeOutAnim", "FlashAnim", "InterruptShakeAnim", "InterruptGlowAnim", "InterruptSparkAnim" }

local function TradeSkillBars()
    return TargetFrameSpellBar, FocusFrameSpellBar
end

local function BarHasCast(bar)
    return bar.casting or bar.channeling or bar.reverseChanneling
end

local function StopTradeSkillCast(bar)
    if not bar.bbfTradeSkill then return end
    bar.bbfTradeSkill = nil
    if not BarHasCast(bar) then
        bar:Hide()
    end
end

local function StopBarAnims(bar)
    for _, key in ipairs(BAR_ANIMS) do
        if bar[key] then bar[key]:Stop() end
    end
    for _, info in pairs(CastingBarTypeInfo) do
        local anim = info.finishAnim and bar[info.finishAnim]
        if anim then anim:Stop() end
        local fx = info.sparkFx and bar[info.sparkFx]
        if fx then fx:Hide() end
    end
end

local function StartTradeSkillCast(bar, channel)
    local unit = bar.unit
    if not enabled or not bar.showCastbar or BarHasCast(bar) then return end
    local _, text, texture, isTradeSkill, duration, direction
    if channel then
        _, text, texture, _, _, isTradeSkill = UnitChannelInfo(unit)
        duration, direction = UnitChannelDuration(unit), Enum.StatusBarTimerDirection.RemainingTime
    else
        _, text, texture, _, _, isTradeSkill = UnitCastingInfo(unit)
        duration, direction = UnitCastingDuration(unit), Enum.StatusBarTimerDirection.ElapsedTime
    end
    if not isTradeSkill then return end
    bar.bbfTradeSkill = true
    local info = CastingBarTypeInfo[CastingBarType.ApplyingCrafting]
    if bar.classicStyleCastBar then
        bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        bar:SetStatusBarColor(info.classicFillColor:GetRGB())
    else
        bar:SetStatusBarTexture(info.filling)
        bar:SetStatusBarColor(1, 1, 1)
    end
    bar:SetTimerDuration(duration, Enum.StatusBarInterpolation.Immediate, direction)
    bar.Text:SetText(text)
    bar.Icon:SetTexture(texture)
    bar.BorderShield:Hide()
    bar.Spark:Hide()
    bar.Flash:Hide()
    StopBarAnims(bar)
    bar:SetAlpha(1)
    bar:Show()
end

local function OnBarEvent(bar, event)
    if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        StopTradeSkillCast(bar)
        StartTradeSkillCast(bar, event == "UNIT_SPELLCAST_CHANNEL_START")
    elseif event == bar.updateEvent then
        StopTradeSkillCast(bar)
        StartTradeSkillCast(bar, UnitChannelInfo(bar.unit) ~= nil)
    elseif STOP_EVENTS[event] then
        StopTradeSkillCast(bar)
    end
end

function BBF.TradeSkillCastsCaller()
    enabled = BetterBlizzFramesDB.showTradeSkillCasts
    if enabled and not hooked then
        hooked = true
        for _, bar in pairs({ TradeSkillBars() }) do
            bar:HookScript("OnEvent", OnBarEvent)
        end
    end
    if not enabled then
        for _, bar in pairs({ TradeSkillBars() }) do
            StopTradeSkillCast(bar)
        end
    end
end
