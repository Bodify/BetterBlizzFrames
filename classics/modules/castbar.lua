local L = BBF.L
local spellBars = {}
local castBarsCreated = false
local petCastbarCreated = false

local UnitCastingInfo = UnitCastingInfo
local UnitChannelInfo = UnitChannelInfo
local classicCastbarTexture = 137012
function BBF.UpdateClassicCastbarTexture(texture)
    classicCastbarTexture = BetterBlizzFramesDB.changeUnitFrameCastbarTexture and texture or 137012
    for _, spellbar in pairs(spellBars) do
        spellbar:SetStatusBarTexture(classicCastbarTexture)
    end
end

function BBF.SetTradeSkillFill(bar)
    local info = CastingBarTypeInfo[CastingBarType.ApplyingCrafting]
    if bar.classicStyleCastBar then
        bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        bar:SetStatusBarColor(info.classicFillColor:GetRGB())
    else
        bar:SetStatusBarTexture(info.filling)
        bar:SetStatusBarColor(1, 1, 1)
    end
end

local CastingBarFrame = CastingBarFrame or PlayerCastingBarFrame

local function adjustCastBarBorder(castBar, border, adjust, shield, player, party, playerCb)
    -- Default values for width
    local defaultCastBarWidth = player or 150
    local defaultBorderWidth = 200
    local widthAdjustmentFactor = adjust / 50  -- Adjustment per unit width change

    -- Default values for height
    local defaultCastBarHeight = playerCb or 10
    local defaultBorderHeight = party and 55 or 56
    local heightAdjustmentFactor = 5.00  -- Average adjustment per unit height change

    -- Get current dimensions of the cast bar
    local currentCastBarWidth = castBar:GetWidth()
    local currentCastBarHeight = castBar:GetHeight()

    -- Calculate the new border width based on the current cast bar width
    local widthDifference = currentCastBarWidth - defaultCastBarWidth
    local borderWidth = defaultBorderWidth + widthDifference + (widthDifference * widthAdjustmentFactor)

    -- Calculate the new border height based on the current cast bar height
    local heightDifference = currentCastBarHeight - defaultCastBarHeight
    local borderHeight = defaultBorderHeight + (heightDifference * heightAdjustmentFactor)

    -- Apply the new border size
    border:ClearAllPoints()
    border:SetPoint("CENTER", castBar, "CENTER", shield and -4 or 0, 0)
    border:SetSize(borderWidth, shield and borderHeight-1 or borderHeight)
end

local function GetPartyMemberFrame(unitId, isPlayer)
    local frame = nil
    local isPartyMemberFrame = false

    -- Check CompactPartyFrameMember or CompactRaidFrame
    for i = 1, 5 do
        local compactFrame = _G["CompactPartyFrameMember"..i] or _G["CompactRaidFrame"..i] or _G["PartyMemberFrame"..i]
        if compactFrame and compactFrame:IsShown() and UnitExists(unitId) then
            if UnitIsUnit(compactFrame.displayedUnit, unitId) then
                frame = compactFrame
            elseif isPlayer and UnitIsUnit(compactFrame.displayedUnit, "player") then
                frame = compactFrame
            end
        end
    end

    -- Check traditional PartyFrame
    for i = 1, 5 do
        local partyFrame = PartyFrame and PartyFrame["MemberFrame"..i]
        if partyFrame and partyFrame:IsShown() and UnitExists(unitId) and UnitIsUnit(partyFrame.unit, unitId) then
            frame = partyFrame
            isPartyMemberFrame = true
        end
    end

    return frame, isPartyMemberFrame
end



local function UpdateCastTimer(self)
    local remainingTime
    if self.casting or self.reverseChanneling then
        -- For a cast, we calculate how much time is left until the cast completes
        remainingTime = self.maxValue - self.value
    elseif self.channeling then
        -- For a channel, the remaining time is directly related to the current value
        remainingTime = self.value
    end

    -- If the remaining time is zero or somehow negative, clear the timer
    if remainingTime then
        if remainingTime <= 0 then
            self.Timer:SetText("")
            return
        end
        self.Timer:SetFormattedText("%.1f", remainingTime)
    else
        self.Timer:SetText("")
    end
end

local hiddenFrame = CreateFrame("Frame")
hiddenFrame:Hide()

local function CastBarSetUnit(spellbar, unitId, showTradeSkill, showShield)
    if CastingBarFrame_SetUnit then
        CastingBarFrame_SetUnit(spellbar, unitId, showTradeSkill, showShield)
    else
        spellbar:SetUnit(unitId, showTradeSkill, showShield)
    end
end

function BBF.UpdateCastbars()
    local numGroupMembers = GetNumGroupMembers()
    local firstPartyFrame, defaultPartyFrame = BBF.FindPartyFrame(1)

    if BetterBlizzFramesDB.showPartyCastbar or BBF.castbarTestMode then
        for i = 1, 5 do
            local spellbar = spellBars[i]
            if spellbar then
                CastBarSetUnit(spellbar, nil)
                spellbar:SetStatusBarTexture(classicCastbarTexture)
            end
        end
        if firstPartyFrame and firstPartyFrame:IsShown() and numGroupMembers <= 5 then
            if defaultPartyFrame then
                numGroupMembers = numGroupMembers - 1
            end
            for i = 1, 5 do
                local spellbar = spellBars[i]
                if spellbar then
                    if not BBF.castbarTestMode then
                        CastBarSetUnit(spellbar, nil)
                    end
                    spellbar:SetStatusBarTexture(classicCastbarTexture)
                    --spellbar:SetParent(UIParent)
                    spellbar:SetIgnoreParentAlpha(true)
                    spellbar:SetScale(BetterBlizzFramesDB.partyCastBarScale)
                    spellbar:SetWidth(BetterBlizzFramesDB.partyCastBarWidth)
                    spellbar:SetHeight(BetterBlizzFramesDB.partyCastBarHeight)
                    spellbar.Icon:SetDrawLayer("OVERLAY")
                    spellbar.Text:ClearAllPoints()
                    spellbar.Text:SetPoint("CENTER", spellbar, "CENTER", 0, 0)
                    adjustCastBarBorder(spellbar, spellbar.Border, 15, nil, nil, true)
                    adjustCastBarBorder(spellbar, spellbar.Flash, 15, nil, nil, true)
                    adjustCastBarBorder(spellbar, spellbar.BorderShield, 12, true, nil, true)

                    spellbar.Border:SetDrawLayer("OVERLAY", 6)
                    spellbar.BorderShield:SetDrawLayer("OVERLAY", 7)

                    spellbar.Text:SetAlpha(BetterBlizzFramesDB.partyCastbarShowText and 1 or 0)
                    spellbar.Border:SetAlpha(BetterBlizzFramesDB.partyCastbarShowBorder and 1 or 0)
                    spellbar.BorderShield:SetAlpha(BetterBlizzFramesDB.partyCastbarShowBorder and 1 or 0)
                    spellbar.Flash:SetParent(BetterBlizzFramesDB.partyCastbarShowBorder and spellbar or hiddenFrame)

                    if not BetterBlizzFramesDB.showPartyCastBarIcon then
                        spellbar.Icon:SetAlpha(0)
                    else
                        spellbar.Icon:ClearAllPoints()
                        spellbar.Icon:SetPoint("RIGHT", spellbar, "LEFT", -4 + BetterBlizzFramesDB.partyCastbarIconXPos, BetterBlizzFramesDB.partyCastbarIconYPos - 1)
                        spellbar.Icon:SetScale(BetterBlizzFramesDB.partyCastBarIconScale)
                        spellbar.Icon:SetAlpha(1)
                    end

                    local partyFrame = BBF.FindPartyFrame(i)

                    if partyFrame and partyFrame:IsShown() and partyFrame:IsVisible() then
                        local xPos = BetterBlizzFramesDB.partyCastBarXPos + 10
                        local yPos = BetterBlizzFramesDB.partyCastBarYPos
                        if defaultPartyFrame then
                            xPos = xPos + 15
                            yPos = yPos - 20
                        end

                        local unitId = BBF.GetPartyFrameUnit(partyFrame)

                        if (not unitId or unitId:match("pet")) then
                            CastBarSetUnit(spellbar, nil)
                        elseif UnitIsUnit(unitId, "player") and (not BetterBlizzFramesDB.partyCastbarSelf and not BBF.castbarTestMode) then
                            CastBarSetUnit(spellbar, nil)
                        else
                            CastBarSetUnit(spellbar, unitId, true, true)
                        end

                        spellbar:ClearAllPoints()
                        spellbar:SetPoint("CENTER", partyFrame, "CENTER", xPos, yPos + 3)
                    else
                        CastBarSetUnit(spellbar, nil)
                    end
                else
                    BBF.CreateCastbars()
                end
            end
        else
            for i = 1, 5 do
                local spellbar = spellBars[i]
                if spellbar then
                    CastBarSetUnit(spellbar, nil)
                end
            end
        end
    else
        for i = 1, 5 do
            local spellbar = spellBars[i]
            if spellbar then
                CastBarSetUnit(spellbar, nil)
            end
        end
    end
    BBF.DarkModeCastbars()
end


function BBF.UpdatePetCastbar()
    local petSpellBar = spellBars["pet"]
    if petSpellBar then
        local xPos = BetterBlizzFramesDB.petCastBarXPos
        local yPos = BetterBlizzFramesDB.petCastBarYPos
        local castbarScale = BetterBlizzFramesDB.petCastBarScale
        local iconScale = BetterBlizzFramesDB.petCastBarIconScale
        local width = BetterBlizzFramesDB.petCastBarWidth
        local height = BetterBlizzFramesDB.petCastBarHeight

        --petSpellBar:SetParent(UIParent)
        petSpellBar:SetIgnoreParentAlpha(true)
        petSpellBar:SetStatusBarTexture(classicCastbarTexture)
        if not BetterBlizzFramesDB.showPetCastBarIcon then
            petSpellBar.Icon:SetAlpha(0)
            petSpellBar.BorderShield:SetAlpha(0)
        else
            petSpellBar.Icon:ClearAllPoints()
            petSpellBar.Icon:SetPoint("RIGHT", petSpellBar, "LEFT", -4, 0)
            petSpellBar.Icon:SetScale(iconScale)
            petSpellBar.Icon:SetAlpha(1)
            -- petSpellBar.BorderShield:ClearAllPoints()
            -- petSpellBar.BorderShield:SetPoint("RIGHT", petSpellBar, "LEFT", -1 + 0, -7 + 0)
            -- petSpellBar.BorderShield:SetScale(iconScale)
            -- petSpellBar.BorderShield:SetAlpha(1)
        end
        BBF.DarkModeCastbars()
        petSpellBar:SetScale(castbarScale)
        petSpellBar:SetWidth(width)
        petSpellBar:SetHeight(height)
        petSpellBar.Text:SetAlpha(BetterBlizzFramesDB.petCastBarShowText and 1 or 0)
        petSpellBar.Border:SetAlpha(BetterBlizzFramesDB.petCastBarShowBorder and 1 or 0)
        petSpellBar.BorderShield:SetAlpha(BetterBlizzFramesDB.petCastBarShowBorder and 1 or 0)
        petSpellBar.Flash:SetParent(BetterBlizzFramesDB.petCastBarShowBorder and petSpellBar or hiddenFrame)

        adjustCastBarBorder(petSpellBar, petSpellBar.Border, 15, nil, nil, true)
        adjustCastBarBorder(petSpellBar, petSpellBar.Flash, 15, nil, nil, true)
        adjustCastBarBorder(petSpellBar, petSpellBar.BorderShield, 12, true, nil, true)

        petSpellBar.Border:SetDrawLayer("OVERLAY", 6)
        petSpellBar.BorderShield:SetDrawLayer("OVERLAY", 7)

        local petFrame = PetFrame -- Assuming PetFrame is the frame you want to attach to
        if petFrame then
            local petDetachCastbar = BetterBlizzFramesDB.petDetachCastbar
            petSpellBar:ClearAllPoints()
            if petDetachCastbar then
                petSpellBar:SetPoint("CENTER", UIParent, "CENTER", xPos, yPos)
            else
                petSpellBar:SetPoint("CENTER", petFrame, "CENTER", xPos + 4, yPos - 27)
            end
            CastBarSetUnit(petSpellBar, "pet", true, true)
        else
            CastBarSetUnit(petSpellBar, nil)
        end
    else
        BBF.CreateCastbars()
    end
end


local function OnPlayInterruptAnims(bar)
    bar.bbfInterruptRan = true
end

local function OnHandleInterruptOrSpellFailed(bar, _, event)
    if bar.bbfInterruptRan then
        bar.bbfInterruptRan = nil
        if BetterBlizzFramesDB.hideInterruptedBy and event ~= "UNIT_SPELLCAST_FAILED" then
            bar.Text:SetText(INTERRUPTED)
        end
    end
end

local function HookInterruptText(bar)
    if not bar or bar.bbfInterruptHooked or not bar.PlayInterruptAnims or not BetterBlizzFramesDB.hideInterruptedBy then return end
    hooksecurefunc(bar, "PlayInterruptAnims", OnPlayInterruptAnims)
    hooksecurefunc(bar, "HandleInterruptOrSpellFailed", OnHandleInterruptOrSpellFailed)
    bar.bbfInterruptHooked = true
end

function BBF.HideInterruptedBy()
    if not BetterBlizzFramesDB.hideInterruptedBy then return end
    for _, bar in ipairs({ CastingBarFrame, PetCastingBarFrame, TargetFrameSpellBar }) do
        HookInterruptText(bar)
    end
    HookInterruptText(FocusFrameSpellBar)
    for i = 1, 5 do
        local boss = _G["Boss" .. i .. "TargetFrame"]
        HookInterruptText(boss and boss.spellbar)
    end
    for _, bar in pairs(spellBars) do
        HookInterruptText(bar)
    end
end

function BBF.CreateCastbars()
    if not castBarsCreated and (BetterBlizzFramesDB.showPartyCastbar or BBF.castbarTestMode) then
        for i = 1, 5 do
            local spellbar = CreateFrame("StatusBar", "Party"..i.."SpellBar", UIParent, "SmallCastingBarFrameTemplate")
            spellbar:SetScale(1)
            spellbar:SetFrameStrata("MEDIUM")
            spellbar:SetFrameLevel(9900)

            CastBarSetUnit(spellbar, "party"..i, true, true)
            spellbar:SetStatusBarTexture(classicCastbarTexture)
            spellbar.Text:SetFontObject("SystemFont_Shadow_Med1_Outline")
            spellbar.Icon:ClearAllPoints()
            spellbar.Icon:SetPoint("RIGHT", spellbar, "LEFT", -4, -1)
            spellbar.Icon:SetSize(22, 22)
            spellbar.Icon:SetScale(BetterBlizzFramesDB.partyCastBarIconScale)
            spellbar:SetScale(BetterBlizzFramesDB.partyCastBarScale)
            spellbar:SetWidth(BetterBlizzFramesDB.partyCastBarWidth)
            spellbar:SetHeight(BetterBlizzFramesDB.partyCastBarHeight)

            spellbar.Text:SetAlpha(BetterBlizzFramesDB.partyCastbarShowText and 1 or 0)
            spellbar.Border:SetAlpha(BetterBlizzFramesDB.partyCastbarShowBorder and 1 or 0)
            spellbar.BorderShield:SetAlpha(BetterBlizzFramesDB.partyCastbarShowBorder and 1 or 0)
            spellbar.Flash:SetParent(BetterBlizzFramesDB.partyCastbarShowBorder and spellbar or hiddenFrame)

            spellbar.Timer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
            spellbar.Timer:SetPoint("LEFT", spellbar, "RIGHT", 5, 0)
            spellbar.Timer:SetTextColor(1, 1, 1, 1)

            spellbar.FakeTimer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
            spellbar.FakeTimer:SetPoint("LEFT", spellbar, "RIGHT", 5, 0)
            spellbar.FakeTimer:SetTextColor(1, 1, 1, 1)
            spellbar.FakeTimer:SetText("1.8")
            spellbar.FakeTimer:Hide()

            if BetterBlizzFramesDB.partyCastBarTimer then
                spellbar:HookScript("OnUpdate", function(self, elapsed)
                    UpdateCastTimer(self, elapsed)
                end)
            end

            spellbar:HookScript("OnEvent", function(self)
                self:SetStatusBarTexture(classicCastbarTexture)
            end)

            spellBars[i] = spellbar
            HookInterruptText(spellbar)
        end
        BBF.StylePartyCastBarTimers()
        BBF.UpdateCastbars()
        BBF.DarkModeCastbars()
        castBarsCreated = true
    end
    if not petCastbarCreated and (BetterBlizzFramesDB.petCastbar or BBF.castbarTestMode) then
        local petSpellBar = CreateFrame("StatusBar", "PetSpellBar", UIParent, "SmallCastingBarFrameTemplate")
        petSpellBar:SetScale(1)
        petSpellBar:SetFrameStrata("MEDIUM")
        petSpellBar:SetFrameLevel(9900)

        CastBarSetUnit(petSpellBar, "pet", true, true)
        petSpellBar:SetStatusBarTexture(classicCastbarTexture)
        petSpellBar.Text:SetFontObject("SystemFont_Shadow_Med1_Outline")
        petSpellBar.Icon:ClearAllPoints()
        petSpellBar.Icon:SetPoint("RIGHT", petSpellBar, "LEFT", -4, 0)
        petSpellBar.Icon:SetSize(22, 22)
        petSpellBar.Icon:SetScale(BetterBlizzFramesDB.petCastBarIconScale)
        petSpellBar.Icon:SetDrawLayer("OVERLAY", 7)
        petSpellBar:SetScale(BetterBlizzFramesDB.petCastBarScale)
        petSpellBar:SetWidth(BetterBlizzFramesDB.petCastBarWidth)
        petSpellBar:SetHeight(BetterBlizzFramesDB.petCastBarHeight)
        Mixin(petSpellBar, SmoothStatusBarMixin)
        petSpellBar:SetMinMaxSmoothedValue(0, 100)

        petSpellBar.Timer = petSpellBar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
        petSpellBar.Timer:SetPoint("LEFT", petSpellBar, "RIGHT", 3, 0)
        petSpellBar.Timer:SetTextColor(1, 1, 1, 1)

        petSpellBar.FakeTimer = petSpellBar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
        petSpellBar.FakeTimer:SetPoint("LEFT", petSpellBar, "RIGHT", 3, 0)
        petSpellBar.FakeTimer:SetTextColor(1, 1, 1, 1)
        petSpellBar.FakeTimer:SetText("1.8")
        petSpellBar.FakeTimer:Hide()

        if BetterBlizzFramesDB.petCastBarTimer then
            petSpellBar:HookScript("OnUpdate", function(self, elapsed)
                UpdateCastTimer(self, elapsed)
            end)
        end

        petSpellBar:HookScript("OnEvent", function()
            petSpellBar:SetStatusBarTexture(classicCastbarTexture)
        end)

        petSpellBar:Hide()

        spellBars["pet"] = petSpellBar
        HookInterruptText(petSpellBar)
        petCastbarCreated = true
        BBF.UpdatePetCastbar()
        BBF.DarkModeCastbars()
    end
end

function BBF.partyCastBarTestMode()
    BBF.CreateCastbars()
    BBF.UpdateCastbars()

    for i = 1, 5 do
        local spellbar = spellBars[i]
        if spellbar and BBF.castbarTestMode then
            --spellbar:SetParent(UIParent)
            spellbar:SetIgnoreParentAlpha(true)
            spellbar:Show()
            spellbar:SetAlpha(1)

            local minValue, maxValue = 0, 100
            local duration = 2 -- in seconds
            local stepsPerSecond = 50 -- adjust for smoothness
            local totalSteps = duration * stepsPerSecond
            local stepValue = (maxValue - minValue) / totalSteps
            local currentValue = minValue

            spellbar:SetMinMaxValues(minValue, maxValue)
            spellbar:SetValue(currentValue)
            spellbar.Text:SetText(L["Label_Frostbolt"])

            -- Cancel any existing timer before creating a new one
            if spellbar.tickTimer then
                spellbar.tickTimer:Cancel()
            end

            -- Create a timer for smooth cast progress
            spellbar.tickTimer = C_Timer.NewTicker(1 / stepsPerSecond, function()
                currentValue = currentValue + stepValue
                if currentValue >= maxValue then
                    currentValue = minValue
                end
                spellbar:SetValue(currentValue)
            end)

            if not BetterBlizzFramesDB.showPartyCastBarIcon then
                spellbar.Icon:Hide()
            else
                spellbar.Icon:Show()
                spellbar.Icon:SetTexture(GetSpellTexture(116))
            end
            if BetterBlizzFramesDB.partyCastBarTimer then
                if not spellbar.FakeTimer then
                    spellbar.FakeTimer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
                    spellbar.FakeTimer:SetPoint("LEFT", spellbar, "RIGHT", 3, 0)
                    spellbar.FakeTimer:SetTextColor(1, 1, 1, 1)
                end
                BBF.StylePartyCastBarTimers()
                spellbar.FakeTimer:Show()
            else
                if spellbar.FakeTimer then
                    spellbar.FakeTimer:Hide()
                end
            end
            spellbar.Flash:SetAlpha(0)
        elseif spellbar then
            -- Stop the timer when exiting test mode
            if spellbar.tickTimer then
                spellbar.tickTimer:Cancel()
                spellbar.tickTimer = nil
            end
            spellbar.Flash:SetAlpha(1)
            spellbar:SetAlpha(0)
            if spellbar.FakeTimer then
                spellbar.FakeTimer:Hide()
            end
        end
        --spellbar:StopFinishAnims()
    end
end


function BBF.petCastBarTestMode()
    BBF.CreateCastbars()
    BBF.UpdatePetCastbar()
    if BBF.castbarTestMode then
        spellBars["pet"]:Show()
        spellBars["pet"]:SetAlpha(1)
        spellBars["pet"]:SetSmoothedValue(math.random(100))

        -- Create a timer for random ticks
        if not spellBars["pet"].tickTimer then
            spellBars["pet"].tickTimer = C_Timer.NewTicker(0.7, function()
                spellBars["pet"]:SetSmoothedValue(math.random(100))
            end)
        end
        if not BetterBlizzFramesDB.showPetCastBarIcon then
            spellBars["pet"].Icon:Hide()
        else
            spellBars["pet"].Icon:Show()
            spellBars["pet"].Icon:SetTexture(GetSpellTexture(6358));
        end
        spellBars["pet"].Text:SetText(L["Label_Seduction"])
        if BetterBlizzFramesDB.petCastBarTimer then
            spellBars["pet"].FakeTimer:Show()
        else
            spellBars["pet"].FakeTimer:Hide()
        end
    else
        -- Stop the timer when exiting test mode
        if spellBars and spellBars["pet"] then
            if spellBars["pet"].tickTimer then
                spellBars["pet"].tickTimer:Cancel()
                spellBars["pet"].tickTimer = nil
            end
            spellBars["pet"]:SetAlpha(0)
            spellBars["pet"].FakeTimer:Hide()
        end
    end
end




local CastBarFrame = CreateFrame("Frame")
local rosterUpdateQueued = false

local function RosterUpdateCastbars()
    rosterUpdateQueued = false
    if not BetterBlizzFramesDB.showPartyCastbar then return end

    BBF.UpdateCastbars()
    BBF.CreateCastbars()
end

CastBarFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
CastBarFrame:SetScript("OnEvent", function(self, event, ...)
    if not BetterBlizzFramesDB.showPartyCastbar then return end
    if rosterUpdateQueued then return end
    rosterUpdateQueued = true
    C_Timer.After(0.1, RosterUpdateCastbars)
end)



local petUpdate = CreateFrame("Frame")
petUpdate:RegisterEvent("UNIT_PET")
petUpdate:SetScript("OnEvent", function(self, event, ...)
    if BetterBlizzFramesDB.petCastbar then
        BBF.UpdatePetCastbar()
    end
end)


local function CastBarTimerKey(bar)
    if bar == CastingBarFrame then
        return "playerCastBarTimer"
    elseif bar == TargetFrameSpellBar then
        return "targetCastBarTimer"
    elseif bar == FocusFrameSpellBar then
        return "focusCastBarTimer"
    end
end

local function StyleCastBarTimer(bar, key, timer)
    local db = BetterBlizzFramesDB
    timer = timer or bar.Timer
    local party = key == "partyCastBarTimer"
    local size, xPos = party and 12 or 13, party and 5 or 3
    local yPos = party and 0 or key == "playerCastBarTimer" and 2 or -1
    local fontPath = db.changeAllFontsIngame and BBF.LSM:Fetch(BBF.LSM.MediaType.FONT, db.allIngameFont) or "Fonts\\FRIZQT__.TTF"
    timer:SetFont(fontPath, db[key .. "Size"] or size, "OUTLINE")
    timer:SetWidth(0)
    timer:ClearAllPoints()
    timer:SetPoint(db[key .. "Anchor"] or "LEFT", bar, db[key .. "RelativeAnchor"] or "RIGHT",
        db[key .. "XPos"] or xPos, db[key .. "YPos"] or yPos)
end

-- Hook into the OnUpdate, OnShow, and OnHide scripts for the spell bar
local function CastBarTimer(bar)
    local key = CastBarTimerKey(bar)
    if not key then return end
    local castBarSetting = BetterBlizzFramesDB[key]
    if castBarSetting and not bar.Timer then
        bar.Timer = bar:CreateFontString(nil, "OVERLAY")
    end
    if not bar.Timer then return end
    StyleCastBarTimer(bar, key)
    if not castBarSetting then
        bar.Timer:Hide()
    else
        bar.Timer:Show()
    end
    if bar.isHooked then return end
    bar:HookScript("OnUpdate", function(self, elapsed)
        UpdateCastTimer(self, elapsed)
    end)
    bar.isHooked = true
end

function BBF.StylePartyCastBarTimers()
    for i = 1, 5 do
        local spellbar = spellBars[i]
        if spellbar then
            if spellbar.Timer then
                StyleCastBarTimer(spellbar, "partyCastBarTimer")
            end
            if spellbar.FakeTimer then
                StyleCastBarTimer(spellbar, "partyCastBarTimer", spellbar.FakeTimer)
                spellbar.FakeTimer:SetText("1.8")
            end
        end
    end
end

function BBF.CastBarTimerCaller()
    BBF.StylePartyCastBarTimers()
    CastBarTimer(CastingBarFrame)
    CastBarTimer(TargetFrameSpellBar)
    if FocusFrameSpellBar then
        CastBarTimer(FocusFrameSpellBar)
    end
end


local targetSpellBarTexture = TargetFrameSpellBar:GetStatusBarTexture()
local focusSpellBarTexture = FocusFrameSpellBar and FocusFrameSpellBar:GetStatusBarTexture()
local targetCastbarEdgeHooked
local focusCastbarEdgeHooked

local targetLastUpdate = 0
local focusLastUpdate = 0
local updateInterval = 0.05

local highlightStartTime = BetterBlizzFramesDB.castBarInterruptHighlighterStartTime
local highlightEndTime = BetterBlizzFramesDB.castBarInterruptHighlighterEndTime
local edgeColor = BetterBlizzFramesDB.castBarInterruptHighlighterInterruptRGB
local middleColor = BetterBlizzFramesDB.castBarInterruptHighlighterDontInterruptRGB
local colorMiddle = BetterBlizzFramesDB.castBarInterruptHighlighterColorDontInterrupt
local castBarNoInterruptColor = BetterBlizzFramesDB.castBarNoInterruptColor
local castBarDelayedInterruptColor = BetterBlizzFramesDB.castBarDelayedInterruptColor
local castBarRecolorInterrupt = BetterBlizzFramesDB.castBarRecolorInterrupt
local castBarInterruptHighlighter = BetterBlizzFramesDB.castBarInterruptHighlighter
local targetCastbarEdgeHighlight = BetterBlizzFramesDB.targetCastbarEdgeHighlight
local focusCastbarEdgeHighlight = BetterBlizzFramesDB.focusCastbarEdgeHighlight

local interruptList = {
    [1766] = true,  -- Kick (Rogue)
    [2139] = true,  -- Counterspell (Mage)
    [6552] = true,  -- Pummel (Warrior)
    [19647] = true, -- Spell Lock (Warlock)
    [47528] = true, -- Mind Freeze (Death Knight)
    [57994] = true, -- Wind Shear (Shaman)
    [91802] = true, -- Shambling Rush (Death Knight)
    [96231] = true, -- Rebuke (Paladin)
    [106839] = true,-- Skull Bash (Feral)
    [115781] = true,-- Optical Blast (Warlock)
    [116705] = true,-- Spear Hand Strike (Monk)
    [132409] = true,-- Spell Lock (Warlock)
    [119910] = true,-- Spell Lock (Warlock Pet)
    [147362] = true,-- Countershot (Hunter)
    [34490] = true,-- Silencing Shot (Hunter)
    [171138] = true,-- Shadow Lock (Warlock)
    [183752] = true,-- Consume Magic (Demon Hunter)
    [187707] = true,-- Muzzle (Hunter)
    [212619] = true,-- Call Felhunter (Warlock)
    [231665] = true,-- Avengers Shield (Paladin)
    [351338] = true,-- Quell (Evoker)
    [97547]  = true,-- Solar Beam
}

local interruptSpellIDs = {}
function BBF.InitializeInterruptSpellID()
    interruptSpellIDs = {}
    for spellID in pairs(interruptList) do
        if IsSpellKnownOrOverridesKnown(spellID) then
            table.insert(interruptSpellIDs, spellID)
        end
    end
end

local recheckInterruptListener = CreateFrame("Frame")
local function OnEvent(self, event, unit, _, spellID)
    if spellID == 691 or spellID == 108503 then
        BBF.InitializeInterruptSpellID()
    end
end
recheckInterruptListener:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")

recheckInterruptListener:SetScript("OnEvent", OnEvent)

local function resetCastbarColor(castbar, channeling)
    if not channeling then
        castbar:SetStatusBarColor(1, 0.702, 0)
    else
        castbar:SetStatusBarColor(1, 0.702, 0)
    end
end

-- Green tick where the interrupt comes back. Channels drain right to left.
local function ShowKickTick(castBar, startTime, endTime, cooldownRemaining, channeling)
    local tick = castBar.bbfKickTick
    if not tick then
        tick = castBar:CreateTexture(nil, "OVERLAY")
        tick:SetColorTexture(0, 1, 0)
        castBar.bbfKickTick = tick
    end
    local now = GetTime()
    local startSeconds, endSeconds = startTime / 1000, endTime / 1000
    local readyAt = channeling and (endSeconds - now - cooldownRemaining) or (now + cooldownRemaining - startSeconds)
    tick:ClearAllPoints()
    tick:SetSize(2, castBar:GetHeight())
    tick:SetPoint("CENTER", castBar, "LEFT", castBar:GetWidth() * readyAt / (endSeconds - startSeconds), 0)
    tick:Show()
end

local function HideKickTick(castBar)
    if castBar.bbfKickTick then
        castBar.bbfKickTick:Hide()
    end
end

function BBF.CastbarRecolorWidgets()
    if BetterBlizzFramesDB.castBarInterruptHighlighter or BetterBlizzFramesDB.castBarDelayedInterruptColor then
        highlightStartTime = BetterBlizzFramesDB.castBarInterruptHighlighterStartTime
        highlightEndTime = BetterBlizzFramesDB.castBarInterruptHighlighterEndTime
        edgeColor = BetterBlizzFramesDB.castBarInterruptHighlighterInterruptRGB
        middleColor = BetterBlizzFramesDB.castBarInterruptHighlighterDontInterruptRGB
        colorMiddle = BetterBlizzFramesDB.castBarInterruptHighlighterColorDontInterrupt
        castBarNoInterruptColor = BetterBlizzFramesDB.castBarNoInterruptColor
        castBarDelayedInterruptColor = BetterBlizzFramesDB.castBarDelayedInterruptColor
        castBarRecolorInterrupt = BetterBlizzFramesDB.castBarRecolorInterrupt
        castBarInterruptHighlighter = BetterBlizzFramesDB.castBarInterruptHighlighter
        targetCastbarEdgeHighlight = BetterBlizzFramesDB.targetCastbarEdgeHighlight and castBarInterruptHighlighter
        focusCastbarEdgeHighlight = BetterBlizzFramesDB.focusCastbarEdgeHighlight and castBarInterruptHighlighter

        if (targetCastbarEdgeHighlight or castBarRecolorInterrupt) and not targetCastbarEdgeHooked then
            BBF.InitializeInterruptSpellID()

            TargetFrameSpellBar:HookScript("OnUpdate", function(self, elapsed)
                HideKickTick(self)
                -- targetLastUpdate = targetLastUpdate + elapsed
                -- if targetLastUpdate < updateInterval then
                --     return
                -- end
                -- targetLastUpdate = 0

                if UnitCanAttack(TargetFrame.unit, "player") then
                    local channeling
                    local name, _, _, startTime, endTime, _, _, notInterruptible, spellId = UnitCastingInfo("target")
                    if not name then
                        name, _, _, startTime, endTime, _, notInterruptible, spellId = UnitChannelInfo("target")
                        channeling = true
                    end

                    if name then
                        self.kickColor = nil
                    end

                    if name and not notInterruptible then
                        if castBarRecolorInterrupt then
                            for _, interruptSpellID in ipairs(interruptSpellIDs) do
                                local start, duration = GetSpellCooldown(interruptSpellID)
                                local cooldownRemaining = start + duration - GetTime()
                                local castRemaining = (endTime/1000) - GetTime()

                                if cooldownRemaining > 0 and cooldownRemaining > castRemaining then
                                    targetSpellBarTexture:SetDesaturated(true)
                                    self:SetStatusBarColor(unpack(castBarNoInterruptColor))
                                    self.kickColor = castBarNoInterruptColor
                                    self.Spark:SetVertexColor(unpack(castBarNoInterruptColor))
                                elseif cooldownRemaining > 0 and cooldownRemaining <= castRemaining then
                                    targetSpellBarTexture:SetDesaturated(true)
                                    self:SetStatusBarColor(unpack(castBarDelayedInterruptColor))
                                    self.kickColor = castBarDelayedInterruptColor
                                    self.Spark:SetVertexColor(unpack(castBarDelayedInterruptColor))
                                    ShowKickTick(self, startTime, endTime, cooldownRemaining, channeling)
                                else
                                    if targetCastbarEdgeHighlight then
                                        local currentTime = GetTime()  -- Current time in seconds
                                        local startTimeSeconds = startTime / 1000  -- Convert start time to seconds
                                        local endTimeSeconds = endTime / 1000
                                        local elapsed = currentTime - startTimeSeconds  -- Time elapsed since the start of the cast in seconds
                                        local timeRemaining = endTimeSeconds - currentTime  -- Time remaining until the cast ends in seconds

                                        if (elapsed <= highlightStartTime) or (timeRemaining <= highlightEndTime) then
                                            targetSpellBarTexture:SetDesaturated(true)
                                            self:SetStatusBarColor(unpack(edgeColor))
                                            self.Spark:SetVertexColor(unpack(edgeColor))
                                        else
                                            if colorMiddle then
                                                targetSpellBarTexture:SetDesaturated(true)
                                                self:SetStatusBarColor(unpack(middleColor))
                                            else
                                                targetSpellBarTexture:SetDesaturated(false)
                                                resetCastbarColor(self, channeling)
                                            end
                                            self.Spark:SetVertexColor(1,1,1)
                                        end
                                    else
                                        targetSpellBarTexture:SetDesaturated(false)
                                        resetCastbarColor(self, channeling)
                                        self.Spark:SetVertexColor(1,1,1)
                                    end
                                end
                            end
                        elseif targetCastbarEdgeHighlight then
                            local currentTime = GetTime()  -- Current time in seconds
                            local startTimeSeconds = startTime / 1000  -- Convert start time to seconds
                            local endTimeSeconds = endTime / 1000
                            local elapsed = currentTime - startTimeSeconds  -- Time elapsed since the start of the cast in seconds
                            local timeRemaining = endTimeSeconds - currentTime  -- Time remaining until the cast ends in seconds

                            if (elapsed <= highlightStartTime) or (timeRemaining <= highlightEndTime) then
                                targetSpellBarTexture:SetDesaturated(true)
                                self:SetStatusBarColor(unpack(edgeColor))
                                self.Spark:SetVertexColor(unpack(edgeColor))
                            else
                                if colorMiddle then
                                    targetSpellBarTexture:SetDesaturated(true)
                                    self:SetStatusBarColor(unpack(middleColor))
                                else
                                    targetSpellBarTexture:SetDesaturated(false)
                                    resetCastbarColor(self, channeling)
                                end
                                self.Spark:SetVertexColor(1,1,1)
                            end
                        else
                            targetSpellBarTexture:SetDesaturated(false)
                            resetCastbarColor(self, channeling)
                            self.Spark:SetVertexColor(1,1,1)
                        end
                    elseif not name and castBarRecolorInterrupt and self.kickColor and self.barType ~= "interrupted" then
                        targetSpellBarTexture:SetDesaturated(true)
                        self:SetStatusBarColor(unpack(self.kickColor))
                    else
                        targetSpellBarTexture:SetDesaturated(false)
                        resetCastbarColor(self, channeling)
                        self.Spark:SetVertexColor(1,1,1)
                    end
                else
                    targetSpellBarTexture:SetDesaturated(false)
                    local channeling = UnitChannelInfo("target")
                    resetCastbarColor(self, channeling)
                    self.Spark:SetVertexColor(1,1,1)
                end
            end)
            targetCastbarEdgeHooked = true
        end

        if (focusCastbarEdgeHighlight or castBarRecolorInterrupt) and not focusCastbarEdgeHooked and FocusFrameSpellBar then
            FocusFrameSpellBar:HookScript("OnUpdate", function(self, elapsed)
                HideKickTick(self)
                -- focusLastUpdate = focusLastUpdate + elapsed
                -- if focusLastUpdate < updateInterval then
                --     return
                -- end
                -- focusLastUpdate = 0
                if UnitCanAttack(FocusFrame.unit, "player") then
                    local channeling
                    local name, _, _, startTime, endTime, _, _, notInterruptible, spellId = UnitCastingInfo("focus")
                    if not name then
                        name, _, _, startTime, endTime, _, notInterruptible, spellId = UnitChannelInfo("focus")
                        channeling = true
                    end

                    if name then
                        self.kickColor = nil
                    end

                    if name and not notInterruptible then
                        if castBarRecolorInterrupt then
                            for _, interruptSpellID in ipairs(interruptSpellIDs) do
                                local start, duration = GetSpellCooldown(interruptSpellID)
                                local cooldownRemaining = start + duration - GetTime()
                                local castRemaining = (endTime/1000) - GetTime()

                                if cooldownRemaining > 0 and cooldownRemaining > castRemaining then
                                    focusSpellBarTexture:SetDesaturated(true)
                                    self:SetStatusBarColor(unpack(castBarNoInterruptColor))
                                    self.kickColor = castBarNoInterruptColor
                                    self.Spark:SetVertexColor(unpack(castBarNoInterruptColor))
                                elseif cooldownRemaining > 0 and cooldownRemaining <= castRemaining then
                                    focusSpellBarTexture:SetDesaturated(true)
                                    self:SetStatusBarColor(unpack(castBarDelayedInterruptColor))
                                    self.kickColor = castBarDelayedInterruptColor
                                    self.Spark:SetVertexColor(unpack(castBarDelayedInterruptColor))
                                    ShowKickTick(self, startTime, endTime, cooldownRemaining, channeling)
                                else
                                    if focusCastbarEdgeHighlight then
                                        local currentTime = GetTime()  -- Current time in seconds
                                        local startTimeSeconds = startTime / 1000  -- Convert start time to seconds
                                        local endTimeSeconds = endTime / 1000
                                        local elapsed = currentTime - startTimeSeconds  -- Time elapsed since the start of the cast in seconds
                                        local timeRemaining = endTimeSeconds - currentTime  -- Time remaining until the cast ends in seconds

                                        if (elapsed <= highlightStartTime) or (timeRemaining <= highlightEndTime) then
                                            focusSpellBarTexture:SetDesaturated(true)
                                            self:SetStatusBarColor(unpack(edgeColor))
                                            self.Spark:SetVertexColor(unpack(edgeColor))
                                        else
                                            if colorMiddle then
                                                focusSpellBarTexture:SetDesaturated(true)
                                                self:SetStatusBarColor(unpack(middleColor))
                                            else
                                                focusSpellBarTexture:SetDesaturated(false)
                                                if not channeling then
                                                    resetCastbarColor(self, channeling)
                                                else
                                                    resetCastbarColor(self, channeling)
                                                end
                                            end
                                            self.Spark:SetVertexColor(1,1,1)
                                        end
                                    else
                                        focusSpellBarTexture:SetDesaturated(false)
                                        resetCastbarColor(self, channeling)
                                        self.Spark:SetVertexColor(1,1,1)
                                    end
                                end
                            end
                        elseif focusCastbarEdgeHighlight then
                            local currentTime = GetTime()  -- Current time in seconds
                            local startTimeSeconds = startTime / 1000  -- Convert start time to seconds
                            local endTimeSeconds = endTime / 1000
                            local elapsed = currentTime - startTimeSeconds  -- Time elapsed since the start of the cast in seconds
                            local timeRemaining = endTimeSeconds - currentTime  -- Time remaining until the cast ends in seconds

                            if (elapsed <= highlightStartTime) or (timeRemaining <= highlightEndTime) then
                                focusSpellBarTexture:SetDesaturated(true)
                                self:SetStatusBarColor(unpack(edgeColor))
                                self.Spark:SetVertexColor(unpack(edgeColor))
                            else
                                if colorMiddle then
                                    focusSpellBarTexture:SetDesaturated(true)
                                    self:SetStatusBarColor(unpack(middleColor))
                                else
                                    focusSpellBarTexture:SetDesaturated(false)
                                    resetCastbarColor(self, channeling)
                                end
                                self.Spark:SetVertexColor(1,1,1)
                            end
                        else
                            focusSpellBarTexture:SetDesaturated(false)
                            resetCastbarColor(self, channeling)
                            self.Spark:SetVertexColor(1,1,1)
                        end
                    elseif not name and castBarRecolorInterrupt and self.kickColor and self.barType ~= "interrupted" then
                        focusSpellBarTexture:SetDesaturated(true)
                        self:SetStatusBarColor(unpack(self.kickColor))
                    else
                        focusSpellBarTexture:SetDesaturated(false)
                        resetCastbarColor(self, channeling)
                        self.Spark:SetVertexColor(1,1,1)
                    end
                else
                    local channeling = UnitChannelInfo("target")
                    focusSpellBarTexture:SetDesaturated(false)
                    resetCastbarColor(self, channeling)
                    self.Spark:SetVertexColor(1,1,1)
                end
            end)
            focusCastbarEdgeHooked = true
        end
    end
end

local CastingBarFrameHooked = false
function BBF.ShowPlayerCastBarIcon()
    if CastingBarFrame then
        if BetterBlizzFramesDB.playerCastBarShowIcon then
            CastingBarFrame.Icon:Show()
            --CastingBarFrame.showShield = true
        else
            CastingBarFrame.Icon:Hide()
            --CastingBarFrame.showShield = false
        end
        BBF.DarkModeCastbars()
    else
        C_Timer.After(1, BBF.ShowPlayerCastBarIcon)
    end
end

local function UpdateSparkPosition(castBar)
    local val = castBar:GetValue()
    local minVal, maxVal = castBar:GetMinMaxValues()
    --local progressPercent = castBar.value / castBar.maxValue
    local progressPercent = val / maxVal
    local newX = castBar:GetWidth() * progressPercent
    castBar.Spark:ClearAllPoints()
    castBar.Spark:SetPoint("CENTER", castBar, "LEFT", newX, -1.5)
end

local function CastingBarFrameMiscAdjustments()
    -- InterruptGlow
    -- local baseWidthRatio = 444 / 208
    -- local baseHeightRatio = 50 / 11
    -- local newInterruptGlowWidth = baseWidthRatio * BetterBlizzFramesDB.playerCastBarWidth
    -- local newInterruptGlowHeight
    -- if BetterBlizzFramesDB.playerCastBarHeight > 14 and BetterBlizzFramesDB.playerCastBarHeight < 30 then
    --     newInterruptGlowHeight = baseHeightRatio * BetterBlizzFramesDB.playerCastBarHeight * 0.78
    -- else
    --     newInterruptGlowHeight = baseHeightRatio * BetterBlizzFramesDB.playerCastBarHeight
    -- end
    --CastingBarFrame.InterruptGlow:SetSize(newInterruptGlowWidth, newInterruptGlowHeight)

    local playerSparkHeight = BetterBlizzFramesDB.playerCastBarHeight + 15
    local targetSparkHeight = BetterBlizzFramesDB.targetCastBarHeight + 15
    local focusSparkHeight = BetterBlizzFramesDB.focusCastBarHeight + 15

    if not CastingBarFrame.sparkHooked then
        CastingBarFrame:HookScript("OnUpdate", function(self)
            --self.Spark:SetTexture(130877)
            self.Spark:SetSize(30, playerSparkHeight)
            UpdateSparkPosition(self)
        end)
        TargetFrameSpellBar:HookScript("OnUpdate", function(self)
            --self.Spark:SetTexture(130877)
            self.Spark:SetSize(30, targetSparkHeight)
            UpdateSparkPosition(self)
        end)
        if FocusFrameSpellBar then
            FocusFrameSpellBar:HookScript("OnUpdate", function(self)
                --self.Spark:SetTexture(130877)
                self.Spark:SetSize(30, focusSparkHeight)
                UpdateSparkPosition(self)
            end)
        end
        CastingBarFrame.sparkHooked = true
    end
    CastingBarFrame:SetStatusBarTexture(classicCastbarTexture)
    --CastingBarFrame.StandardGlow:SetSize(37, BetterBlizzFramesDB.playerCastBarHeight + 1)
end

local hookedPlayerCastbar = false
local bugNotify
function BBF.ChangeCastbarSizes()
    BBF.UpdateUserAuraSettings()
    --Player
    if not BetterBlizzFramesDB.playerCastBarScale then
        BetterBlizzFramesDB.playerCastBarScale = CastingBarFrame:GetScale()
    end
    CastingBarFrame:SetScale(BetterBlizzFramesDB.playerCastBarScale)
    CastingBarFrame:SetWidth(BetterBlizzFramesDB.playerCastBarWidth)
    CastingBarFrame:SetHeight(BetterBlizzFramesDB.playerCastBarHeight)
    CastingBarFrame.Text:ClearAllPoints()
    CastingBarFrame.Text:SetPoint("CENTER", CastingBarFrame, "CENTER", 0, 0)
    CastingBarFrame.Text:SetWidth(BetterBlizzFramesDB.playerCastBarWidth)
    CastingBarFrame.Icon:SetSize(22,22)
    CastingBarFrame.Icon:ClearAllPoints()
    CastingBarFrame.Icon:SetPoint("RIGHT", CastingBarFrame, "LEFT", -5 + BetterBlizzFramesDB.playerCastbarIconXPos, BetterBlizzFramesDB.playerCastbarIconYPos)
    CastingBarFrame.Icon:SetScale(BetterBlizzFramesDB.playerCastBarIconScale)
    -- CastingBarFrame.BorderShield:SetSize(30,36)
    -- CastingBarFrame.BorderShield:ClearAllPoints()
    -- CastingBarFrame.BorderShield:SetPoint("RIGHT", CastingBarFrame, "LEFT", -1.5 + BetterBlizzFramesDB.playerCastbarIconXPos, -7 + BetterBlizzFramesDB.playerCastbarIconYPos)
    -- CastingBarFrame.BorderShield:SetScale(BetterBlizzFramesDB.playerCastBarIconScale)
    -- CastingBarFrame.BorderShield:SetDrawLayer("BORDER")
    CastingBarFrame.Icon:SetDrawLayer("ARTWORK")
    CastingBarFrame.Text:SetAlpha(BetterBlizzFramesDB.playerCastBarShowText and 1 or 0)
    CastingBarFrame.Border:SetAlpha(BetterBlizzFramesDB.playerCastBarShowBorder and 1 or 0)

    adjustCastBarBorder(CastingBarFrame, CastingBarFrame.Border, 15, nil, nil, nil, 11)
    adjustCastBarBorder(CastingBarFrame, CastingBarFrame.Flash, 15, nil, nil, nil, 11)
    adjustCastBarBorder(CastingBarFrame, CastingBarFrame.BorderShield, 12, true)

    --
    CastingBarFrameMiscAdjustments()





    --Target & Focus XY in auras.lua
    --Target
    TargetFrameSpellBar:SetScale(BetterBlizzFramesDB.targetCastBarScale)
    TargetFrameSpellBar:SetWidth(BetterBlizzFramesDB.targetCastBarWidth)
    TargetFrameSpellBar:SetHeight(BetterBlizzFramesDB.targetCastBarHeight)
    adjustCastBarBorder(TargetFrameSpellBar, TargetFrameSpellBar.Border, 15)
    adjustCastBarBorder(TargetFrameSpellBar, TargetFrameSpellBar.BorderShield, 12, true)
    TargetFrameSpellBar.Icon:SetDrawLayer("OVERLAY", 7)
    TargetFrameSpellBar.Text:SetAlpha(BetterBlizzFramesDB.targetCastBarShowText and 1 or 0)
    TargetFrameSpellBar.Border:SetAlpha(BetterBlizzFramesDB.targetCastBarShowBorder and 1 or 0)
    TargetFrameSpellBar.Flash:SetParent(BetterBlizzFramesDB.targetCastBarShowBorder and TargetFrameSpellBar or hiddenFrame)

    -- 227, 56

    TargetFrameSpellBar.Icon:SetScale(BetterBlizzFramesDB.targetCastBarIconScale)
    local a,b,c,d,e = TargetFrameSpellBar.Icon:GetPoint()
    TargetFrameSpellBar.Icon:ClearAllPoints()
    TargetFrameSpellBar.Icon:SetPoint(a, b, c, -5 + BetterBlizzFramesDB.targetCastbarIconXPos, 1 + BetterBlizzFramesDB.targetCastbarIconYPos)
    TargetFrameSpellBar.Text:ClearAllPoints()
    TargetFrameSpellBar.Text:SetPoint("CENTER", TargetFrameSpellBar, "CENTER", 0, 0)
    TargetFrameSpellBar.Text:SetWidth(BetterBlizzFramesDB.targetCastBarWidth)
    --TargetFrameSpellBar.Icon:SetPoint("RIGHT", b, "LEFT", 0 + BetterBlizzFramesDB.targetCastbarIconXPos, 0 + BetterBlizzFramesDB.targetCastbarIconYPos)

    -- TargetFrameSpellBar.BorderShield:ClearAllPoints()
    -- TargetFrameSpellBar.BorderShield:SetPoint("CENTER", TargetFrameSpellBar.Icon, "CENTER", 0, 0)
    -- TargetFrameSpellBar.BorderShield:SetScale(BetterBlizzFramesDB.targetCastBarIconScale)
    -- TargetFrameSpellBar.Text:ClearAllPoints()
    -- TargetFrameSpellBar.Text:SetPoint("BOTTOM", TargetFrameSpellBar, "BOTTOM", 0, -14)

    --Focus
    if FocusFrameSpellBar then
        FocusFrameSpellBar:SetScale(BetterBlizzFramesDB.focusCastBarScale)
        FocusFrameSpellBar:SetWidth(BetterBlizzFramesDB.focusCastBarWidth)
        FocusFrameSpellBar:SetHeight(BetterBlizzFramesDB.focusCastBarHeight)
        adjustCastBarBorder(FocusFrameSpellBar, FocusFrameSpellBar.Border, 15)
        adjustCastBarBorder(FocusFrameSpellBar, FocusFrameSpellBar.BorderShield, 12, true)
        FocusFrameSpellBar.Icon:SetDrawLayer("OVERLAY", 7)
        FocusFrameSpellBar.Text:SetAlpha(BetterBlizzFramesDB.focusCastBarShowText and 1 or 0)
        FocusFrameSpellBar.Border:SetAlpha(BetterBlizzFramesDB.focusCastBarShowBorder and 1 or 0)
        FocusFrameSpellBar.Flash:SetParent(BetterBlizzFramesDB.focusCastBarShowBorder and FocusFrameSpellBar or hiddenFrame)

        -- 227, 56

        FocusFrameSpellBar.Icon:SetScale(BetterBlizzFramesDB.focusCastBarIconScale)
        local a,b,c,d,e = FocusFrameSpellBar.Icon:GetPoint()
        FocusFrameSpellBar.Icon:ClearAllPoints()
        FocusFrameSpellBar.Icon:SetPoint(a, b, c, -5 + BetterBlizzFramesDB.focusCastbarIconXPos, 1 + BetterBlizzFramesDB.focusCastbarIconYPos)
        FocusFrameSpellBar.Text:ClearAllPoints()
        FocusFrameSpellBar.Text:SetPoint("CENTER", FocusFrameSpellBar, "CENTER", 0, 0)
        FocusFrameSpellBar.Text:SetWidth(BetterBlizzFramesDB.focusCastBarWidth)
    end

    if not CastingBarFrame.textureHooked then
        CastingBarFrame.textureHooked = true
        CastingBarFrame:HookScript("OnEvent", function()
            CastingBarFrame:SetStatusBarTexture(classicCastbarTexture)
        end)
        CastingBarFrame.Border:SetDrawLayer("OVERLAY", 5)
        CastingBarFrame.BorderShield:SetDrawLayer("OVERLAY", 6)
        CastingBarFrame.Text:SetDrawLayer("OVERLAY", 7)

        TargetFrameSpellBar:HookScript("OnEvent", function()
            TargetFrameSpellBar:SetStatusBarTexture(classicCastbarTexture)
        end)
        TargetFrameSpellBar.Border:SetDrawLayer("OVERLAY", 6)
        TargetFrameSpellBar.BorderShield:SetDrawLayer("OVERLAY", 7)

        if FocusFrameSpellBar then
            FocusFrameSpellBar:HookScript("OnEvent", function()
                FocusFrameSpellBar:SetStatusBarTexture(classicCastbarTexture)
            end)
            FocusFrameSpellBar.Border:SetDrawLayer("OVERLAY", 6)
            FocusFrameSpellBar.BorderShield:SetDrawLayer("OVERLAY", 7)
        end
    end

    if BetterBlizzFramesDB.changeUnitFrameFont then
        local fontName = BetterBlizzFramesDB.unitFrameFont
        local fontPath = BBF.LSM:Fetch(BBF.LSM.MediaType.FONT, fontName)
        local outline = BBF.FontFlags(BetterBlizzFramesDB.unitFrameFontOutline or "OUTLINE")
        local shadow = "unitFrameFontShadow"
        local _, size, _ = TargetFrameSpellBar.Text:GetFont()
        BBF.SetFontShadow(TargetFrameSpellBar.Text, shadow)
        TargetFrameSpellBar.Text:SetFont(fontPath, size, outline)
        if FocusFrameSpellBar then
            BBF.SetFontShadow(FocusFrameSpellBar.Text, shadow)
            FocusFrameSpellBar.Text:SetFont(fontPath, size, outline)
        end
        local _, size, _ = CastingBarFrame.Text:GetFont()
        BBF.SetFontShadow(CastingBarFrame.Text, shadow)
        CastingBarFrame.Text:SetFont(fontPath, size, outline)
    end
end

CastingBarFrame:HookScript("OnShow", function()
    local showIcon = BetterBlizzFramesDB.playerCastBarShowIcon
    if showIcon then
        local playerCastBarIconScale = BetterBlizzFramesDB.playerCastBarIconScale
        CastingBarFrame.Icon:Show()
        --CastingBarFrame.showShield = true --taint concern TODO: add non-taint method
        -- CastingBarFrame.BorderShield:SetSize(30,36)
        -- CastingBarFrame.BorderShield:ClearAllPoints()
        -- CastingBarFrame.BorderShield:SetPoint("CENTER", CastingBarFrame.Icon, "CENTER", 0, 0)
        -- CastingBarFrame.BorderShield:SetScale(playerCastBarIconScale)
        -- CastingBarFrame.BorderShield:SetDrawLayer("BORDER")
    end
end)

hooksecurefunc(CastingBarFrame, "SetScale", function()
    if not BetterBlizzFramesDB.wasOnLoadingScreen then
        BetterBlizzFramesDB.playerCastBarScale = CastingBarFrame:GetScale()
    end
end)

-- local frame = CreateFrame("Frame")
-- frame:RegisterEvent("PLAYER_LOGIN")
-- frame:SetScript("OnEvent", function(self, event, ...)
--     if IsAddOnLoaded("ClassicFrames") then
--         return
--     end
--     -- Put your original conditional logic here since it's now safe to check.
--     if TargetFrameSpellBar and FocusFrameSpellBar then
--         -- Adjust frame strata as originally intended.
--         TargetFrame:SetFrameStrata("MEDIUM")
--         TargetFrameSpellBar:SetFrameStrata("HIGH")
--         FocusFrameSpellBar:SetFrameStrata("HIGH")
--     end
-- end)

local evokerCastbarsHooked
function BBF.HookCastbarsForEvoker()
    -- if (not evokerCastbarsHooked and BetterBlizzFramesDB.normalCastbarForEmpoweredCasts) then
    --     hooksecurefunc(CastingBarMixin, "OnEvent", function(self, event, ...)
    --         if self.unit and self.unit:find("target") or self.unit:find("focus") then
    --             if ( event == "UNIT_SPELLCAST_EMPOWER_START" ) then
    --                 if not self:IsForbidden() then
    --                     if self.barType == "empowered" or self.barType == "standard" then
    --                         self:SetStatusBarTexture("ui-castingbar-filling-standard")
    --                     end
    --                     self.ChargeTier1:Hide()
    --                     self.ChargeTier2:Hide()
    --                     self.ChargeTier3:Hide()
    --                     if self.ChargeTier4 then
    --                         self.ChargeTier4:Hide()
    --                     end
    --                 end
    --             end
    --         end
    --     end)
    --     evokerCastbarsHooked = true
    -- end
end

local CastStartEvents = {
    UNIT_SPELLCAST_START            = true,
    UNIT_SPELLCAST_CHANNEL_START    = true,
    PLAYER_TARGET_CHANGED           = true,
    PLAYER_FOCUS_CHANGED            = true,
}

local function GetCastbarTargetName(unit)
    return UnitSpellTargetName(unit), UnitSpellTargetClass(unit)
end

local function GetColoredTargetString(name, class)
    if not name then return end
    local color = class and BBF.GetClassColor(class) or WHITE_FONT_COLOR
    return color:WrapTextInColorCode(name)
end

local TARGET_TEXT_ANCHORS = {
    BOTTOM = { "TOP", "BOTTOM" },
    TOP    = { "BOTTOM", "TOP" },
    LEFT   = { "RIGHT", "LEFT" },
    RIGHT  = { "LEFT", "RIGHT" },
    CENTER = { "CENTER", "CENTER" },
}

local function OutsideKey(castBar)
    return castBar == CastingBarFrame and "castBarTargetTextPlayerOutside" or "castBarTargetTextOutside"
end

local function ApplyTargetTextSettings(castBar)
    local text = castBar and castBar.bbfTargetText
    if not text then return end

    local db = BetterBlizzFramesDB
    local key = OutsideKey(castBar)
    local placement = TARGET_TEXT_ANCHORS[db[key .. "Anchor"] or "BOTTOM"]
        or TARGET_TEXT_ANCHORS.BOTTOM

    text:ClearAllPoints()
    text:SetPoint(placement[1], castBar, placement[2],
        db[key .. "XPos"] or 0, db[key .. "YPos"] or 0)

    local font, _, flags = text:GetFont()
    if font then
        BBF.SetNameFont(text, font, db[key .. "Size"] or 10, flags)
    end
end

local function GetOutsideTargetText(castBar)
    if not castBar.bbfTargetText then
        castBar.bbfTargetText = castBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        ApplyTargetTextSettings(castBar)
    end
    return castBar.bbfTargetText
end

local function TargetTextHiddenForUnit(unit)
    return BetterBlizzFramesDB.castBarTargetTextHideOnNpcs and unit and not UnitIsPlayer(unit)
end

local function IsSelfCast(unit)
    if not PlayerIsSpellTarget then return end
    local isSelf = PlayerIsSpellTarget(unit)
    if issecretvalue(isSelf) then return end
    return isSelf
end

function BBF.CastbarTargetTextCaller()
    local db = BetterBlizzFramesDB

    if db.castBarTargetText and db.castBarTargetTextPlayer then
        BBF.CastbarTargetText(CastingBarFrame)
    end

    local castBars = { TargetFrameSpellBar, CastingBarFrame }
    if FocusFrameSpellBar then
        table.insert(castBars, FocusFrameSpellBar)
    end

    for _, castBar in ipairs(castBars) do
        local isPlayerBar = castBar == CastingBarFrame
        local enabled = db.castBarTargetText and (not isPlayerBar or db.castBarTargetTextPlayer)
        if enabled and db[OutsideKey(castBar)] then
            GetOutsideTargetText(castBar)
            ApplyTargetTextSettings(castBar)
            if not isPlayerBar and TargetTextHiddenForUnit(castBar.unit) then
                castBar.bbfTargetText:SetText("")
            end
        elseif castBar.bbfTargetText then
            castBar.bbfTargetText:SetText("")
        end
    end
end

function BBF.CastbarTargetText(castBar)
    if castBar.bbfTargetTextHooked then return end
    castBar.bbfTargetTextHooked = true

    local isPlayerBar = castBar == CastingBarFrame
    local key = OutsideKey(castBar)

    if BetterBlizzFramesDB[key] then
        GetOutsideTargetText(castBar)
    end

    castBar:HookScript("OnEvent", function(self, event)
        if not CastStartEvents[event] then return end

        local db = BetterBlizzFramesDB
        if isPlayerBar and not db.castBarTargetTextPlayer then
            if self.bbfTargetText then
                self.bbfTargetText:SetText("")
            end
            return
        end

        local outside = db[key]
        local spell = UnitCastingInfo(self.unit) or UnitChannelInfo(self.unit)
        if not spell then
            if outside and self.bbfTargetText then
                self.bbfTargetText:SetText("")
            end
            return
        end

        local name, class = GetCastbarTargetName(self.unit)
        local coloredName = GetColoredTargetString(name, class)
        if isPlayerBar then
            if IsSelfCast(self.unit) then
                coloredName = nil
            end
        elseif TargetTextHiddenForUnit(self.unit) then
            coloredName = nil
        end

        if outside then
            GetOutsideTargetText(self):SetText(coloredName or "")
        elseif coloredName then
            self.Text:SetText(spell .. ": " .. coloredName)
        end
    end)
end

local CAST_ON_ME_GLOW = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\newplayertutorial-drag-slotgreen.png"

local function PlaceCastOnMeGlow(castBar)
    local icon = castBar.Icon
    local pad = icon:GetWidth() * icon:GetScale() * 1.2
    local glow = castBar.castOnMeIconGlow
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", icon, "TOPLEFT", -pad, pad)
    glow:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", pad, -pad)
end

local function ApplyCastOnMeLook(castBar)
    local db = BetterBlizzFramesDB
    local color = db.castBarTargetHighlightUseColor and db.castBarTargetHighlightColor
    local bar = castBar.castOnMeHighlight
    if color then
        bar:SetDesaturated(true)
        bar:SetVertexColor(color[1], color[2], color[3], color[4])
    else
        bar:SetDesaturated(false)
        bar:SetVertexColor(1, 1, 1, 1)
    end

    local glow = castBar.castOnMeIconGlow
    if not db.castBarTargetHighlightGlowIcon then
        if glow then glow:SetAlpha(0) end
        return
    end
    if not glow then
        glow = castBar:CreateTexture(nil, "OVERLAY", nil, 7)
        glow:SetTexture(CAST_ON_ME_GLOW)
        glow:SetDesaturated(true)
        glow:SetAlpha(0)
        castBar.castOnMeIconGlow = glow
    end
    if color then
        glow:SetVertexColor(color[1], color[2], color[3], color[4])
    else
        glow:SetVertexColor(1, 0.55, 0.55, 1)
    end
    PlaceCastOnMeGlow(castBar)
end

function BBF.CastbarTargetHighlight(castBar)
    castBar.castOnMeHighlight = castBar:CreateTexture(nil, "OVERLAY", nil, 7)
    castBar.castOnMeHighlight:SetAtlas("ui-hud-nameplates-targetedbyenemy")
    castBar.castOnMeHighlight:SetPoint("TOPLEFT", -2.5, 2)
    castBar.castOnMeHighlight:SetPoint("BOTTOMRIGHT", 2.5, -2)
    castBar.castOnMeHighlight:SetAlpha(0)
    ApplyCastOnMeLook(castBar)

    castBar:HookScript("OnEvent", function(self)
        local isMe = PlayerIsSpellTarget(self.unit)
        local alpha = isMe and 1 or 0
        self.castOnMeHighlight:SetAlpha(alpha)
        local glow = self.castOnMeIconGlow
        if glow and BetterBlizzFramesDB.castBarTargetHighlightGlowIcon then
            if self.Icon:IsShown() and self.Icon:GetAlpha() > 0 then
                PlaceCastOnMeGlow(self)
                glow:SetAlpha(alpha)
            else
                glow:SetAlpha(0)
            end
        end
    end)
end

function BBF.UpdateCastOnMeHighlight()
    for _, castBar in ipairs({ TargetFrameSpellBar, FocusFrameSpellBar }) do
        if castBar.castOnMeHighlight then
            ApplyCastOnMeLook(castBar)
        end
    end
end

function BBF.HookCastbars()
    BBF.HideInterruptedBy()
    if BetterBlizzFramesDB.castBarTargetText then
        BBF.CastbarTargetText(TargetFrameSpellBar)
        if FocusFrameSpellBar then
            BBF.CastbarTargetText(FocusFrameSpellBar)
        end
        if BetterBlizzFramesDB.castBarTargetTextPlayer then
            BBF.CastbarTargetText(CastingBarFrame)
        end
    end

    if BetterBlizzFramesDB.castBarTargetHighlight then
        BBF.CastbarTargetHighlight(TargetFrameSpellBar)
        if FocusFrameSpellBar then
            BBF.CastbarTargetHighlight(FocusFrameSpellBar)
        end
    end
end

local UnitCastTest = {
    bars = {
        { unit = "player" },
        { unit = "target" },
        { unit = "focus" },
    },
    casts = {
        cast = { spell = 116, name = "Frostbolt", color = "CASTBAR_CLASSIC_YELLOW" },
        nonInt = { spell = 64382, name = "Shattering Throw", icon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\ability_warrior_shatteringthrow.png", color = "CASTBAR_CLASSIC_GRAY" },
        channel = { spell = 47540, name = "Penance", icon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\spell_holy_penance.png", color = "CASTBAR_CLASSIC_GREEN" },
    },
    cycle = { "cast", "channel", "nonInt" },
    duration = 2,
    steps = 50,
}

function UnitCastTest.Frame(entry)
    if entry.unit == "player" then return CastingBarFrame end
    if entry.unit == "target" then return TargetFrameSpellBar end
    return FocusFrameSpellBar
end

function UnitCastTest.Active(entry, bar)
    if not bar or not BBF.castbarTestMode then return false end
    if bar.casting or bar.channeling or bar.reverseChanneling then return false end
    return entry.unit == "player" or UnitExists(entry.unit)
end

function UnitCastTest.TargetText(bar, spellName)
    local db = BetterBlizzFramesDB
    local enabled = db.castBarTargetText and bar ~= CastingBarFrame
        and not TargetTextHiddenForUnit(bar == TargetFrameSpellBar and "target" or "focus")
    local name = enabled and GetColoredTargetString(GetUnitName("player"), UnitClassBase("player"))
    if db[OutsideKey(bar)] then
        if name or bar.bbfTargetText then
            GetOutsideTargetText(bar):SetText(name or "")
        end
        return spellName
    end
    return name and (spellName .. ": " .. name) or spellName
end

function UnitCastTest.StartCast(bar, kind)
    local info = UnitCastTest.casts[kind]
    bar:SetStatusBarTexture(classicCastbarTexture)
    if bar.classicStyleCastBar then
        bar:SetStatusBarColor(_G[info.color]:GetRGB())
    else
        bar:SetStatusBarColor(1, 1, 1)
    end
    bar.BorderShield:SetShown(kind == "nonInt" and bar.showShield or false)
    local spellName = GetSpellInfo(info.spell) or info.name
    bar.Text:SetText(UnitCastTest.TargetText(bar, spellName))
    bar.Icon:SetTexture(info.icon or GetSpellTexture(info.spell))
end

function UnitCastTest.Timer(bar, remaining)
    local key = CastBarTimerKey(bar)
    if not BetterBlizzFramesDB[key] then
        if bar.bbfTestTimer then bar.bbfTestTimer:Hide() end
        return
    end
    if not bar.bbfTestTimer then
        bar.bbfTestTimer = bar:CreateFontString(nil, "OVERLAY")
    end
    StyleCastBarTimer(bar, key, bar.bbfTestTimer)
    bar.bbfTestTimer:SetFormattedText("%.1f", remaining)
    bar.bbfTestTimer:Show()
end

function UnitCastTest.Clear(bar)
    if bar.bbfTestTimer then bar.bbfTestTimer:Hide() end
    if bar.bbfTargetText then bar.bbfTargetText:SetText("") end
    bar.bbfTestKind = nil
    bar.bbfTestCycle = nil
    if not (bar.casting or bar.channeling or bar.reverseChanneling) then
        bar:Hide()
    end
end

function UnitCastTest.Tick()
    local step = 100 / (UnitCastTest.duration * UnitCastTest.steps)
    for _, entry in ipairs(UnitCastTest.bars) do
        local bar = UnitCastTest.Frame(entry)
        if UnitCastTest.Active(entry, bar) then
            local value = (bar.bbfTestValue or 100) + (bar.bbfTestKind == "channel" and -step or step)
            if not bar.bbfTestKind or value >= 100 or value <= 0 then
                bar.bbfTestCycle = (bar.bbfTestCycle or 0) % #UnitCastTest.cycle + 1
                local kind = UnitCastTest.cycle[bar.bbfTestCycle]
                bar.bbfTestKind = kind
                value = kind == "channel" and 100 or 0
                UnitCastTest.StartCast(bar, kind)
            end
            bar.bbfTestValue = value
            bar:Show()
            bar:SetAlpha(1)
            if bar.Flash then
                bar.Flash:Hide()
            end
            bar:SetMinMaxValues(0, 100)
            bar:SetValue(value)
            bar.Spark:SetPoint("CENTER", bar:GetStatusBarTexture(), "RIGHT", 0, bar.Spark.offsetY or 0)
            bar.Spark:Show()
            local left = bar.bbfTestKind == "channel" and value or (100 - value)
            UnitCastTest.Timer(bar, UnitCastTest.duration * left / 100)
        elseif bar and bar.bbfTestKind then
            UnitCastTest.Clear(bar)
        end
    end
end

function BBF.UnitCastbarTestMode()
    local any = BBF.castbarTestMode
    if any and not UnitCastTest.ticker then
        UnitCastTest.ticker = C_Timer.NewTicker(1 / UnitCastTest.steps, UnitCastTest.Tick)
    elseif not any and UnitCastTest.ticker then
        UnitCastTest.ticker:Cancel()
        UnitCastTest.ticker = nil
    end
    for _, entry in ipairs(UnitCastTest.bars) do
        local bar = UnitCastTest.Frame(entry)
        if bar and not BBF.castbarTestMode and bar.bbfTestKind then
            UnitCastTest.Clear(bar)
        end
    end
end

function BBF.ToggleAllCastbarTests()
    BBF.castbarTestMode = not BBF.castbarTestMode
    BBF.partyCastBarTestMode()
    BBF.petCastBarTestMode()
    BBF.UnitCastbarTestMode()
end
