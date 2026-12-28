local boundRings = {}
local ringRefreshers = {}
local ringsForcedHidden = false

local function BindLevelRing(levelText, ring, highLevelTexture)
    if not levelText or not ring then return end
    if boundRings[ring] then return end
    boundRings[ring] = true

    local originalParent = levelText:GetParent()
    local anchoredToRing = true

    local function Refresh()
        if ring.bbfRefreshing then return end
        ring.bbfRefreshing = true
        local ownedByBlizzard = anchoredToRing and levelText:GetParent() == originalParent
        local hasLevelDisplay = levelText:IsShown() or (highLevelTexture and highLevelTexture:IsShown())
        if ringsForcedHidden or ring.bbfTweakHidden or not ownedByBlizzard or not hasLevelDisplay then
            ring:Hide()
        else
            ring:Show()
            ring:SetAlpha(levelText.bbfUnderAttackIcon and 1 or levelText:GetAlpha())
        end
        ring.bbfRefreshing = false
    end

    tinsert(ringRefreshers, Refresh)

    hooksecurefunc(levelText, "SetPoint", function(_, _, relativeTo)
        anchoredToRing = (relativeTo == ring)
        Refresh()
    end)

    hooksecurefunc(levelText, "SetParent", Refresh)
    hooksecurefunc(levelText, "SetAlpha", Refresh)
    hooksecurefunc(levelText, "Show", Refresh)
    hooksecurefunc(levelText, "Hide", Refresh)
    hooksecurefunc(levelText, "SetShown", Refresh)
    if highLevelTexture then
        hooksecurefunc(highLevelTexture, "Show", Refresh)
        hooksecurefunc(highLevelTexture, "Hide", Refresh)
        hooksecurefunc(highLevelTexture, "SetShown", Refresh)
    end
    hooksecurefunc(ring, "Show", function()
        if ringsForcedHidden and not ring.bbfRefreshing then
            Refresh()
        end
    end)

    Refresh()
end

function BBF.SetLevelRingsHidden(hidden)
    ringsForcedHidden = hidden and true or false
    BBF.BindLevelRings()
    for _, Refresh in ipairs(ringRefreshers) do
        Refresh()
    end
end

function BBF.BindLevelRings()
    if BBF.ClassicStyleAddon() then return end
    if BBF.levelRingsBound then return end
    BBF.levelRingsBound = true

    local playerMain = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
    BindLevelRing(PlayerLevelText, playerMain.LevelBackgroundCircle)

    local function BindTargetStyle(frame)
        if not frame or not frame.TargetFrameContent then return end
        local main = frame.TargetFrameContent.TargetFrameContentMain
        local contextual = frame.TargetFrameContent.TargetFrameContentContextual
        BindLevelRing(main.LevelText, main.LevelBackgroundCircle, contextual and contextual.HighLevelTexture)
    end

    BindTargetStyle(TargetFrame)
    BindTargetStyle(FocusFrame)
    for i = 1, MAX_BOSS_FRAMES or 5 do
        BindTargetStyle(_G["Boss" .. i .. "TargetFrame"])
    end
end

local function RaisePvpIconAboveCircle(container)
    local circle = container and container.PvpBackgroundCircle
    local icon = container and container.PvpBackgroundIcon
    if not circle or not icon then return end
    local circleLayer, circleSubLevel = circle:GetDrawLayer()
    local iconLayer, iconSubLevel = icon:GetDrawLayer()
    if iconLayer == circleLayer and iconSubLevel <= circleSubLevel then
        icon:SetDrawLayer(circleLayer, circleSubLevel + 1)
    end
end

function BBF.FixPvpIconDrawOrder()
    RaisePvpIconAboveCircle(PlayerFrame.PlayerFrameContent.PlayerFrameContentMain)
    RaisePvpIconAboveCircle(TargetFrame.TargetFrameContent.TargetFrameContentContextual)
    RaisePvpIconAboveCircle(FocusFrame.TargetFrameContent.TargetFrameContentContextual)
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    BBF.BindLevelRings()
    BBF.ApplyPlayerLevelColor()
    BBF.FixPvpIconDrawOrder()
end)

local pvpBadgeRegions = {}

local function CollectPvpBadge(container)
    if not container then return end
    if container.PvpBackgroundCircle then
        tinsert(pvpBadgeRegions, container.PvpBackgroundCircle)
    end
    if container.PvpBackgroundIcon then
        tinsert(pvpBadgeRegions, container.PvpBackgroundIcon)
    end
end

function BBF.SetPvpBadgeShown(shown)
    if #pvpBadgeRegions == 0 then
        CollectPvpBadge(PlayerFrame.PlayerFrameContent.PlayerFrameContentMain)
        CollectPvpBadge(TargetFrame.TargetFrameContent.TargetFrameContentContextual)
        if FocusFrame then
            CollectPvpBadge(FocusFrame.TargetFrameContent.TargetFrameContentContextual)
        end
        for _, region in ipairs(pvpBadgeRegions) do
            region.bbfPvpHome = region:GetParent()
        end
    end

    for _, region in ipairs(pvpBadgeRegions) do
        if shown then
            region:SetParent(region.bbfPvpHome)
        else
            region:SetParent(BBF.hiddenFrame)
        end
    end
end

local specInfo = C_SpecializationInfo

function BBF.GetSpecialization()
    if GetSpecialization then return GetSpecialization() end
    if specInfo and specInfo.GetSpecialization then return specInfo.GetSpecialization() end
    return nil
end

function BBF.GetSpecializationInfo(specIndex)
    if not specIndex then return nil end
    if GetSpecializationInfo then return GetSpecializationInfo(specIndex) end
    if specInfo and specInfo.GetSpecializationInfo then return specInfo.GetSpecializationInfo(specIndex) end
    return nil
end

local PLAYER_LEVEL_R, PLAYER_LEVEL_G, PLAYER_LEVEL_B = 1.0, 0.82, 0.0

local function BBFOwnsLevelColor()
    local db = BetterBlizzFramesDB
    if not db then return false end
    if db.changeUnitFrameFont and db.unitFrameFontColorLvl then return true end
    if db.classColorTargetNames and db.classColorLevelText then return true end
    return false
end

function BBF.ApplyPlayerLevelColor()
    if not UnitExists("player") then return end
    if BBFOwnsLevelColor() then return end
    local unit = PlayerFrame.unit
    if UnitLevel(unit) ~= UnitEffectiveLevel(unit) then return end
    PlayerLevelText:SetVertexColor(PLAYER_LEVEL_R, PLAYER_LEVEL_G, PLAYER_LEVEL_B, 1.0)
end

hooksecurefunc("PlayerFrame_UpdateLevel", BBF.ApplyPlayerLevelColor)

local BRONZE_R, BRONZE_G, BRONZE_B = 0.95, 0.68, 0.35
local BRONZE_DRAGON_R, BRONZE_DRAGON_G, BRONZE_DRAGON_B = 0.776, 0.467, 0.278
local MINIMAP_BRONZE_R, MINIMAP_BRONZE_G, MINIMAP_BRONZE_B = 1, 0.71, 0.34
local THREAT_BRONZE_R, THREAT_BRONZE_G, THREAT_BRONZE_B = 1, 0.7255, 0.502
local THREAT_BORDER_FILE = 237668
local NO_PORTRAIT_BRONZE_R, NO_PORTRAIT_BRONZE_G, NO_PORTRAIT_BRONZE_B = 1, 0.773, 0.361
local DARKER_EXTRA_BRONZE = 0.8
local bronzedTextures = {}

local function BronzeShade()
    return BetterBlizzFramesDB.darkerBronzeUnitFrames and DARKER_EXTRA_BRONZE or 1
end

local function UnitBronzeColor()
    local k = BronzeShade()
    return BRONZE_R * k, BRONZE_G * k, BRONZE_B * k
end
local bronzedNoPortraitTextures = {}
local bronzedCastbarTextures = {}
local bronzedMinimapTextures = {}

local function RetailBronzeTintActive()
    local db = BetterBlizzFramesDB
    return not db.classicFrames and BBF.RetailTexturesOn and BBF.RetailTexturesOn() and true or false
end

local function DarkModeUnitFramesSet()
    local db = BetterBlizzFramesDB
    return db.darkModeUi and db.darkModeUnitFrames
end

local function BronzeTintActive()
    local db = BetterBlizzFramesDB
    if DarkModeUnitFramesSet() then return false end
    return (db.classicFrames or RetailBronzeTintActive()) and db.classicFramesBronzeTint and db.classicFramesBronzeTintUnitFrames and not db.classColorFrameTexture
end

BBF.ClassicBronzeTintActive = BronzeTintActive

local function NoPortraitBronzeTintActive()
    local db = BetterBlizzFramesDB
    if DarkModeUnitFramesSet() then return false end
    return not db.classicFrames and db.noPortraitModes and db.classicFramesBronzeTint and db.classicFramesBronzeTintUnitFrames and not db.classColorFrameTexture
end

BBF.NoPortraitBronzeTintActive = NoPortraitBronzeTintActive

local function DarkModeEliteActive()
    local db = BetterBlizzFramesDB
    return db.darkModeUi and db.darkModeEliteTexture
end

local function BronzeDragonsActive()
    return BetterBlizzFramesDB.bronzeEliteDragons and not DarkModeEliteActive()
end

BBF.BronzeEliteDragonsActive = BronzeDragonsActive

local function BronzeDragonColor()
    if BBF.ClassicHDTexturesActive and BBF.ClassicHDTexturesActive() then
        return 0.788, 0.494, 0.318
    end
    return BRONZE_DRAGON_R, BRONZE_DRAGON_G, BRONZE_DRAGON_B
end

BBF.BronzeEliteDragonColor = BronzeDragonColor

local function DefaultBronzeFramesActive()
    local db = BetterBlizzFramesDB
    if db.classicFrames or db.classColorFrameTexture or BBF.ClassicStyleAddon() then return false end
    if db.darkModeUi and db.darkModeUnitFrames then return false end
    if BBF.RetailTexturesOn and BBF.RetailTexturesOn() then return false end
    if BBF.NoPortraitOnUnitFrames and BBF.NoPortraitOnUnitFrames() then return false end
    return true
end

local function UnitFramesBronze()
    if BronzeTintActive() or NoPortraitBronzeTintActive() then return true end
    if BBF.DarkerBronzeActive and BBF.DarkerBronzeActive() then return true end
    return DefaultBronzeFramesActive()
end

local function CastbarBronzeRemovalActive()
    local db = BetterBlizzFramesDB
    return db.removeBronzeTint and db.removeBronzeTintCastbars and not (db.darkModeUi and db.darkModeCastbars)
end

local function CastbarBronzeTintActive()
    local db = BetterBlizzFramesDB
    if db.darkModeUi and db.darkModeCastbars then return false end
    if CastbarBronzeRemovalActive() then return false end
    if db.classicFramesBronzeTint and db.classicFramesBronzeTintCastbars and not db.classColorFrameTexture then
        return true
    end
    return UnitFramesBronze()
end

BBF.CastbarBronzeTintActive = CastbarBronzeTintActive

local function MinimapBronzeTintActive()
    local db = BetterBlizzFramesDB
    return db.classicMinimap and db.classicFramesBronzeTint and db.classicFramesBronzeTintMinimap and not (db.darkModeUi and db.darkModeMinimap)
end

BBF.MinimapBronzeTintActive = MinimapBronzeTintActive

local function SetBronze(texture)
    if texture.bbfClassicHD then
        BBF.ApplyClassicHDColor(texture, texture.bbfClassicHD == "castbar")
        return
    end
    texture.bbfBronzeChanging = true
    if texture.bbfBronzeNoPortrait then
        local k = BronzeShade()
        texture:SetVertexColor(NO_PORTRAIT_BRONZE_R * k, NO_PORTRAIT_BRONZE_G * k, NO_PORTRAIT_BRONZE_B * k, texture:GetAlpha())
    elseif texture.bbfBronzeMinimap then
        texture:SetDesaturated(true)
        texture:SetVertexColor(MINIMAP_BRONZE_R, MINIMAP_BRONZE_G, MINIMAP_BRONZE_B, 1)
    else
        texture:SetDesaturated(true)
        if texture.bbfBronzeCastbar then
            texture:SetVertexColor(BRONZE_R, BRONZE_G, BRONZE_B, 1)
        else
            local r, g, b = UnitBronzeColor()
            local shade = texture.bbfBronzeShade or 1
            texture:SetVertexColor(r * shade, g * shade, b * shade, 1)
        end
    end
    texture.bbfBronzeChanging = false
end

local function BronzeTexture(texture, isMinimap, isCastbar, restoreSaturation, isNoPortrait)
    if not texture or texture:IsForbidden() then return end
    if not texture.bbfBronzeHooked then
        texture.bbfBronzeHooked = true
        texture.bbfBronzeMinimap = isMinimap
        texture.bbfBronzeCastbar = isCastbar
        texture.bbfBronzeRestoreSat = restoreSaturation
        texture.bbfBronzeNoPortrait = isNoPortrait
        tinsert(isNoPortrait and bronzedNoPortraitTextures or isMinimap and bronzedMinimapTextures or isCastbar and bronzedCastbarTextures or bronzedTextures, texture)
        hooksecurefunc(texture, "SetVertexColor", function(self)
            if self.bbfBronzeChanging then return end
            if self.bbfBronzeNoPortrait then
                if not NoPortraitBronzeTintActive() then return end
            elseif self.bbfBronzeMinimap then
                if not MinimapBronzeTintActive() then return end
            elseif self.bbfBronzeCastbar then
                if not CastbarBronzeTintActive() then return end
            elseif not BronzeTintActive() then
                return
            elseif self.bbfBronzeUnit and RetailBronzeTintActive() and not BBF.RetailTexturesOn(self.bbfBronzeUnit) then
                return
            end
            SetBronze(self)
        end)
    end
    SetBronze(texture)
end

function BBF.ExtraBronzeColor(texture)
    if not texture.bbfBronzeHooked or texture.bbfBronzeMinimap or texture.bbfBronzeCastbar then return end
    local k = BronzeShade()
    if texture.bbfBronzeNoPortrait then
        if not NoPortraitBronzeTintActive() then return end
        return NO_PORTRAIT_BRONZE_R * k, NO_PORTRAIT_BRONZE_G * k, NO_PORTRAIT_BRONZE_B * k, false
    end
    if not BronzeTintActive() then return end
    if texture.bbfBronzeUnit and RetailBronzeTintActive() and not BBF.RetailTexturesOn(texture.bbfBronzeUnit) then return end
    if texture.bbfClassicHD then return k, k, k, false end
    local r, g, b = UnitBronzeColor()
    local shade = texture.bbfBronzeShade or 1
    return r * shade, g * shade, b * shade, true
end

local function GetUnitFrameBorderTextures()
    local retail = RetailBronzeTintActive()
    local textures = {}
    local function Add(unit, ...)
        if retail and not BBF.RetailTexturesOn(unit) then return end
        for i = 1, select("#", ...) do
            local texture = select(i, ...)
            if texture then
                texture.bbfBronzeUnit = unit
                tinsert(textures, texture)
            end
        end
    end
    local player, target = PlayerFrame.PlayerFrameContainer, TargetFrame.TargetFrameContainer
    Add("player", player.FrameTexture, player.FrameTextureBBF, player.AlternatePowerFrameTexture, player.VehicleFrameTexture)
    Add("target", target.FrameTexture, target.FrameTextureBBF, TargetFrame.totFrame and TargetFrame.totFrame.FrameTexture)
    Add("focus", FocusFrame and FocusFrame.TargetFrameContainer.FrameTexture, FocusFrameToT and FocusFrameToT.FrameTexture)
    Add("pet", PetFrameTexture)
    if not retail then
        for i = 1, 5 do
            local boss = _G["Boss" .. i .. "TargetFrame"]
            if boss then
                tinsert(textures, boss.TargetFrameContainer.FrameTexture)
            end
        end
    end
    if PartyFrame then
        for i = 1, 4 do
            local member = PartyFrame["MemberFrame" .. i]
            if member then
                Add("party", member.Texture)
            end
        end
    end
    return textures
end

local function GetNoPortraitBorderTextures()
    local db = BetterBlizzFramesDB
    local textures = {}
    for unit, frame in pairs({ player = PlayerFrame, target = TargetFrame, focus = FocusFrame }) do
        if frame and frame.noPortraitMode and BBF.HasNoPortrait(unit) then
            local container = frame.PlayerFrameContainer or frame.TargetFrameContainer
            local texture = frame.noPortraitMode.Texture
            texture.bbfBronzeSource = container and container.FrameTexture
            tinsert(textures, texture)
            if frame.totFrame and frame.totFrame.FrameTexture then
                tinsert(textures, frame.totFrame.FrameTexture)
            end
        end
    end
    if PetFrameTexture and BBF.HasNoPortrait("pet") then
        tinsert(textures, PetFrameTexture)
    end
    if PartyFrame and BBF.HasNoPortrait("party") then
        for i = 1, 4 do
            local member = PartyFrame["MemberFrame" .. i]
            if member and member.Texture then
                tinsert(textures, member.Texture)
            end
        end
    end
    return textures
end

local function GetThreatBorder(frame)
    local threat = frame and frame.TargetFrameContent and frame.TargetFrameContent.TargetFrameContentContextual.NumericalThreat
    if not threat or threat:IsForbidden() then return end
    if threat.bbfBorder == nil then
        threat.bbfBorder = false
        for i = 1, threat:GetNumRegions() do
            local region = select(i, threat:GetRegions())
            if region and region:IsObjectType("Texture") and region ~= threat.bg and (region:GetTextureFileID() == THREAT_BORDER_FILE or region:GetDrawLayer() == "ARTWORK") then
                threat.bbfBorder = region
                break
            end
        end
    end
    return threat.bbfBorder or nil
end

local function GetSaturatedBorderTextures()
    local textures = {}
    for _, bar in pairs({ AlternatePowerBar, EvokerEbonMightBar, MonkStaggerBar, PlayerFrame.AltManaBarBBF }) do
        if bar then
            tinsert(textures, bar.Border)
            tinsert(textures, bar.LeftBorder)
            tinsert(textures, bar.RightBorder)
        end
    end
    return textures
end

local function ThreatBorderTintActive()
    local db = BetterBlizzFramesDB
    return not db.classicFrames or (db.classicFramesBronzeTint and db.classicFramesBronzeTintUnitFrames)
end

local function TintThreatBorder(border)
    border.bbfThreatChanging = true
    if BBF.DarkModeUnitFramesOn() then
        local v = BetterBlizzFramesDB.darkModeColor
        border:SetDesaturated(true)
        border:SetVertexColor(v, v, v)
    elseif ThreatBorderTintActive() then
        border:SetDesaturated(false)
        border:SetVertexColor(THREAT_BRONZE_R, THREAT_BRONZE_G, THREAT_BRONZE_B)
    else
        border:SetDesaturated(false)
        border:SetVertexColor(1, 1, 1)
    end
    border.bbfThreatChanging = false
end

function BBF.UpdateThreatBorderTint()
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        local border = GetThreatBorder(frame)
        if border then
            if not border.bbfThreatHooked then
                border.bbfThreatHooked = true
                hooksecurefunc(border, "SetVertexColor", function(self)
                    if self.bbfThreatChanging then return end
                    TintThreatBorder(self)
                end)
            end
            TintThreatBorder(border)
        end
    end
end

local function GetClassicCastbarBorderTextures()
    local db = BetterBlizzFramesDB
    local textures = {}
    if db.classicCastbars then
        tinsert(textures, TargetFrameSpellBar and TargetFrameSpellBar.Border)
        tinsert(textures, FocusFrameSpellBar and FocusFrameSpellBar.Border)
    end
    if db.classicCastbarsPlayer then
        tinsert(textures, PlayerCastingBarFrame and PlayerCastingBarFrame.Border)
        tinsert(textures, PetCastingBarFrame and PetCastingBarFrame.Border)
        if MirrorTimerContainer and MirrorTimerContainer.bbfClassic then
            for _, timerFrame in ipairs(MirrorTimerContainer.mirrorTimers) do
                tinsert(textures, timerFrame.Border)
            end
        end
    end
    if db.classicCastbarsParty and db.showPartyCastbar then
        for i = 1, 5 do
            local partyCastbar = _G["Party" .. i .. "SpellBar"]
            if partyCastbar then
                tinsert(textures, partyCastbar.Border)
            end
        end
    end
    return textures
end

local function GetClassicMinimapTextures()
    local textures = {}
    if not BBF.classicMinimapTextures then return textures end
    for _, texture in ipairs(BBF.classicMinimapTextures) do
        tinsert(textures, texture)
    end
    tinsert(textures, MinimapCompassTexture)
    return textures
end

local minimapButtonSweepQueued

local function BronzeMinimapButtonRegions(frame)
    for i = 1, frame:GetNumRegions() do
        local region = select(i, frame:GetRegions())
        if region and region:IsObjectType("Texture") and not region:IsForbidden() then
            local texture = region:GetTexture()
            if texture and string.find(tostring(texture), "136430", 1, true) then
                BronzeTexture(region, true)
            end
        end
    end
end

local function BronzeMinimapButtons()
    if not Minimap then return end
    for i = 1, Minimap:GetNumChildren() do
        local child = select(i, Minimap:GetChildren())
        if child and not child:IsForbidden() then
            BronzeMinimapButtonRegions(child)
            for j = 1, child:GetNumChildren() do
                local nested = select(j, child:GetChildren())
                if nested and not nested:IsForbidden() then
                    BronzeMinimapButtonRegions(nested)
                end
            end
        end
    end
end

local PVP_CIRCLE_R, PVP_CIRCLE_G, PVP_CIRCLE_B = 1, 0.9, 0.19

local function GetPvpCircles()
    return {
        PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.PvpBackgroundCircle,
        TargetFrame.TargetFrameContent.TargetFrameContentContextual.PvpBackgroundCircle,
        FocusFrame and FocusFrame.TargetFrameContent.TargetFrameContentContextual.PvpBackgroundCircle,
    }
end

function BBF.GetPvpCircleColor()
    if BBF.DarkModeUnitFramesOn() then
        local v = BetterBlizzFramesDB.darkModeColor
        return v, v, v, true
    end
    if BetterBlizzFramesDB.classicFrames then
        if BronzeTintActive() then
            local r, g, b = UnitBronzeColor()
            return r, g, b, true
        end
        return PVP_CIRCLE_R, PVP_CIRCLE_G, PVP_CIRCLE_B, true
    end
    if BBF.DarkerBronzeActive and BBF.DarkerBronzeActive() then
        return BBF.DARKER_BRONZE_R, BBF.DARKER_BRONZE_G, BBF.DARKER_BRONZE_B, false
    end
    return 1, 1, 1, false
end

function BBF.UpdateClassicPvpCircles()
    if not BetterBlizzFramesDB.classicFrames then return end
    local r, g, b = PVP_CIRCLE_R, PVP_CIRCLE_G, PVP_CIRCLE_B
    if BBF.DarkModeUnitFramesOn() then
        local v = BetterBlizzFramesDB.darkModeColor
        r, g, b = v, v, v
    elseif BronzeTintActive() then
        r, g, b = UnitBronzeColor()
    end
    local hd = BBF.ClassicHDTexturesActive()
    local hdBronze = hd and BronzeTintActive() and not BBF.DarkModeUnitFramesOn()
    for _, circle in pairs(GetPvpCircles()) do
        if not circle:IsForbidden() then
            if hd and not circle.bbfHDRing then
                circle.bbfHDRing = true
                circle:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\MoTextures\\lvlring.png")
                circle:SetTexCoord(0, 1, 0, 1)
                circle:SetSize(40, 40)
            end
            if hdBronze then
                local k = BronzeShade()
                circle:SetDesaturated(false)
                circle:SetVertexColor(k, k, k, 1)
            else
                circle:SetDesaturated(true)
                circle:SetVertexColor(r, g, b, 1)
            end
        end
    end
end

local eliteOverlayClassifications = { elite = true, worldboss = true, rareelite = true }

local hdEliteOverlays = {
    rare = { atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver", width = 97.5, height = 102, x = 22, y = 20 },
    rareelite = { atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged", width = 107, height = 92, x = 32, y = 15, desaturated = true },
    elite = { atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold", width = 97.5, height = 102, x = 22, y = 20, gold = true },
    worldboss = { atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged", width = 107, height = 92, x = 32, y = 15, gold = true },
}

local function HDEliteActive()
    local db = BetterBlizzFramesDB
    return db.classicFrames and (db.classicFramesHDElite or db.classicFramesHDTextures) and not db.hideRareDragonTexture
end
BBF.ClassicHDEliteActive = HDEliteActive

function BBF.UpdateClassicEliteOverlay(frame)
    local classicFrame = frame and frame.ClassicFrame
    if not classicFrame or not classicFrame.Texture then return end
    local classification = frame.unit and UnitExists(frame.unit) and BBF.GetUnitClassification(frame.unit)
    local db = BetterBlizzFramesDB
    local darkModeKeepsDragon = db.classicFrames and BBF.DarkModeUnitFramesOn() and not db.darkModeEliteTexture
    local overlay = classicFrame.EliteOverlay
    if not ((BronzeTintActive() or darkModeKeepsDragon or BronzeDragonsActive()) and not db.hideRareDragonTexture and not HDEliteActive() and eliteOverlayClassifications[classification] and not BBF.GetSelfEliteClassification(frame.unit)) then
        if overlay then overlay:Hide() end
        return
    end
    if not overlay then
        overlay = classicFrame:CreateTexture(nil, "OVERLAY")
        overlay:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\eliteOverlayClassic.png")
        overlay:SetAllPoints(classicFrame.Texture)
        classicFrame.EliteOverlay = overlay
    end
    local layer, subLevel = classicFrame.Texture:GetDrawLayer()
    overlay:SetDrawLayer(layer, math.min((subLevel or 0) + 1, 7))
    overlay:SetTexCoord(classicFrame.Texture:GetTexCoord())
    if classification == "rareelite" then
        overlay:SetDesaturated(true)
        overlay:SetVertexColor(1, 1, 1, 1)
    elseif BronzeDragonsActive() then
        overlay:SetDesaturated(true)
        local r, g, b = BronzeDragonColor()
        overlay:SetVertexColor(r, g, b, 1)
    else
        overlay:SetDesaturated(false)
        overlay:SetVertexColor(1, 0.816, 0.251, 1)
    end
    overlay:Show()
end

function BBF.UpdateClassicHDElite(frame)
    local classicFrame = frame and frame.ClassicFrame
    if not classicFrame then return end
    local portrait = frame.TargetFrameContainer and frame.TargetFrameContainer.Portrait
    if not portrait then return end
    local overlay = classicFrame.HDElite
    local classification = frame.unit and UnitExists(frame.unit) and BBF.GetUnitClassification(frame.unit)
    local bossTexture = frame.TargetFrameContainer.BossPortraitFrameTexture
    if classification and bossTexture and bossTexture:IsShown() then
        local atlas = bossTexture:GetAtlas()
        if atlas and not issecretvalue(atlas) and atlas:lower():find("gold-winged", 1, true) then
            classification = "worldboss"
        end
    end
    local data = HDEliteActive() and classification and hdEliteOverlays[classification]
    if not data then
        if overlay then overlay:Hide() end
        BBF.SetClassicHDLevelRing(frame, BBF.ClassicHDTexturesActive())
        return
    end
    if not overlay then
        overlay = classicFrame:CreateTexture(nil, "OVERLAY", nil, 4)
        classicFrame.HDElite = overlay
    end
    local db = BetterBlizzFramesDB
    overlay:SetAtlas(data.atlas)
    overlay:SetSize(data.width, data.height)
    overlay:ClearAllPoints()
    overlay:SetPoint("TOPRIGHT", portrait, "TOPRIGHT", data.x, data.y)
    if db.darkModeUi and db.darkModeEliteTexture then
        local v = BBF.DarkModeEliteValue()
        overlay:SetDesaturated(db.darkModeEliteTextureDesaturated or data.desaturated or false)
        overlay:SetVertexColor(v, v, v, 1)
    elseif data.gold and BronzeDragonsActive() then
        overlay:SetDesaturated(true)
        local r, g, b = BronzeDragonColor()
        overlay:SetVertexColor(r, g, b, 1)
    else
        overlay:SetDesaturated(data.desaturated or false)
        overlay:SetVertexColor(1, 1, 1, 1)
    end
    local playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite
    if playerElite and BBF.GetSelfEliteClassification(frame.unit) then
        local r, g, b = playerElite:GetVertexColor()
        overlay:SetDesaturated(playerElite:IsDesaturated())
        overlay:SetVertexColor(r, g, b, 1)
    end
    overlay:Show()
end

local function BossDragonIsGold(frame, texture)
    local atlas = texture:GetAtlas()
    if not atlas or issecretvalue(atlas) then return false end
    if not atlas:lower():find("gold", 1, true) then return false end
    return BBF.GetSelfEliteClassification(frame.unit) ~= "rareelite"
end

function BBF.UpdateBossDragonBronze(frame)
    local texture = frame and frame.TargetFrameContainer and frame.TargetFrameContainer.BossPortraitFrameTexture
    if not texture or texture:IsForbidden() then return end
    local alpha = texture:GetAlpha()
    if BronzeDragonsActive() and not BetterBlizzFramesDB.classicFrames and BossDragonIsGold(frame, texture) then
        texture.bbfBronzeDragon = true
        texture:SetDesaturated(true)
        local r, g, b = BronzeDragonColor()
        texture:SetVertexColor(r, g, b, alpha)
    elseif texture.bbfBronzeDragon then
        texture.bbfBronzeDragon = nil
        local db = BetterBlizzFramesDB
        if DarkModeEliteActive() then
            local v = BBF.DarkModeEliteValue()
            texture:SetDesaturated(db.darkModeEliteTextureDesaturated or false)
            texture:SetVertexColor(v, v, v, alpha)
        elseif BBF.GetSelfEliteClassification(frame.unit) then
            BBF.UpdateSelfEliteBossTexture(frame)
        else
            texture:SetDesaturated(false)
            texture:SetVertexColor(1, 1, 1, alpha)
        end
    end
end

function BBF.UpdateEliteDragonBronze()
    if BBF.ColorPlayerElite then
        BBF.ColorPlayerElite()
    end
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        if frame then
            if not frame.bbfBronzeDragonHooked then
                frame.bbfBronzeDragonHooked = true
                hooksecurefunc(frame, "CheckClassification", BBF.UpdateBossDragonBronze)
            end
            BBF.UpdateBossDragonBronze(frame)
            BBF.UpdateClassicEliteOverlay(frame)
            BBF.UpdateClassicHDElite(frame)
            if BBF.SyncSelfEliteClassicArt then
                BBF.SyncSelfEliteClassicArt(frame)
            end
        end
    end
end

local function ColorHDLevelRing(circle)
    if not circle then return end
    if BBF.DarkModeUnitFramesOn() then
        local v = BetterBlizzFramesDB.darkModeColor
        circle:SetDesaturated(true)
        circle:SetVertexColor(v, v, v)
    elseif BronzeTintActive() then
        circle:SetDesaturated(true)
        circle:SetVertexColor(UnitBronzeColor())
    else
        circle:SetDesaturated(false)
        circle:SetVertexColor(1, 1, 1)
    end
end

function BBF.UpdateClassicHDLevelRingColors()
    for _, frame in ipairs({ PlayerFrame, TargetFrame, FocusFrame }) do
        ColorHDLevelRing(frame and frame.ClassicFrame and frame.ClassicFrame.HDLevelCircle)
        BBF.ColorClassicHDLevelRing(frame)
    end
end

function BBF.SetClassicHDLevelRing(frame, enabled)
    local classicFrame = frame and frame.ClassicFrame
    if not classicFrame then return end
    local levelText, highLevelTexture
    if frame == PlayerFrame then
        levelText = PlayerLevelText
    elseif frame.TargetFrameContent then
        levelText = frame.TargetFrameContent.TargetFrameContentMain.LevelText
        highLevelTexture = frame.TargetFrameContent.TargetFrameContentContextual.HighLevelTexture
    end
    if not levelText then return end
    local group = frame == PlayerFrame and "player" or "target"
    enabled = enabled or BBF.LevelTweakRingActive(group)
    local circle = classicFrame.HDLevelCircle
    if not circle then
        if not enabled then return end
        circle = classicFrame:CreateTexture(nil, "OVERLAY", nil, 5)
        circle.bbfLevelTweakRing = true
        classicFrame.HDLevelCircle = circle
        ColorHDLevelRing(circle)
        local function Refresh()
            local hasLevelDisplay = levelText:IsShown() or (highLevelTexture and highLevelTexture:IsShown())
            circle:SetShown(circle.bbfEnabled and hasLevelDisplay and levelText:GetParent() ~= BBF.hiddenFrame)
            circle:SetAlpha(levelText.bbfUnderAttackIcon and 1 or levelText:GetAlpha())
        end
        circle.Refresh = Refresh
        for _, method in ipairs({ "SetParent", "SetAlpha", "Show", "Hide", "SetShown" }) do
            hooksecurefunc(levelText, method, Refresh)
        end
        if highLevelTexture then
            for _, method in ipairs({ "Show", "Hide", "SetShown" }) do
                hooksecurefunc(highLevelTexture, method, Refresh)
            end
        end
    end
    local hd = BBF.ClassicHDTexturesActive()
    if circle.bbfHD ~= hd then
        circle.bbfHD = hd
        if hd then
            circle:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\MoTextures\\lvlring.png")
            circle:SetTexCoord(0, 1, 0, 1)
            circle:SetSnapToPixelGrid(false)
            circle:SetTexelSnappingBias(0)
            circle.bbfW, circle.bbfH = frame == PlayerFrame and 33.5 or 33, 31
            BBF.SetClassicLevelRing(levelText, circle, frame == PlayerFrame and 0 or -0.5, 0.5)
        else
            circle:SetAtlas("hud-PlayerFrame-levelring")
            circle.bbfW, circle.bbfH = 32, 32
            BBF.SetClassicLevelRing(levelText, circle, -1, -1.5)
        end
    end
    local k = BBF.LevelTweakRingScale(group)
    circle:SetSize(circle.bbfW * k, circle.bbfH * k)
    BBF.PlaceClassicLevel(levelText)
    circle.bbfEnabled = enabled and not BBF.LevelTweakRingHidden(group)
    circle.Refresh()
    BBF.ColorClassicHDLevelRing(frame)
end

function BBF.RefreshClassicHDElite()
    if not BetterBlizzFramesDB.classicFrames then return end
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        local classicFrame = frame and frame.ClassicFrame
        if classicFrame then
            if classicFrame.RefreshEliteArt then
                classicFrame.RefreshEliteArt()
            else
                BBF.UpdateClassicHDElite(frame)
            end
            BBF.UpdateClassicEliteOverlay(frame)
        end
    end
    if BetterBlizzFramesDB.playerEliteFrame then
        if BBF.UpdateClassicPlayerArt then
            BBF.UpdateClassicPlayerArt()
        end
        BBF.PlayerElite(BetterBlizzFramesDB.playerEliteFrameMode)
    end
end

function BBF.UpdateBronzeTint()
    BBF.UpdateClassicPvpCircles()
    BBF.UpdateEliteDragonBronze()
    BBF.UpdateClassicHDLevelRingColors()
    if BBF.UpdateClassicMinimapDifficulty then
        BBF.UpdateClassicMinimapDifficulty()
    end
    if BBF.UpdateComboPointTint then
        BBF.UpdateComboPointTint()
    end
    BBF.UpdateThreatBorderTint()
    BBF.RacialIndicatorCaller()
    BBF.ClassIndicatorCaller()
    BBF.CombatIndicatorCaller()
    BBF.UpdateCastbarBronzeRemoval()
    if BronzeTintActive() then
        for _, texture in pairs(GetUnitFrameBorderTextures()) do
            BronzeTexture(texture)
        end
        for _, texture in pairs(GetSaturatedBorderTextures()) do
            BronzeTexture(texture, nil, nil, true)
        end
    elseif not BBF.DarkModeUnitFramesOn() then
        for _, texture in ipairs(bronzedTextures) do
            if not texture:IsForbidden() then
                if texture.bbfBronzeRestoreSat then
                    texture:SetDesaturated(false)
                end
                local shade = texture.bbfDefaultShade or 1
                texture:SetVertexColor(shade, shade, shade, 1)
            end
        end
    end

    if NoPortraitBronzeTintActive() then
        for _, texture in pairs(GetNoPortraitBorderTextures()) do
            BronzeTexture(texture, nil, nil, nil, true)
        end
    else
        for _, texture in ipairs(bronzedNoPortraitTextures) do
            if not texture:IsForbidden() then
                local source = texture.bbfBronzeSource
                if source then
                    local r, g, b = source:GetVertexColor()
                    texture:SetVertexColor(r, g, b, texture:GetAlpha())
                elseif not BBF.DarkModeUnitFramesOn() then
                    texture:SetVertexColor(1, 1, 1, texture:GetAlpha())
                end
            end
        end
    end

    if CastbarBronzeTintActive() then
        for _, texture in pairs(GetClassicCastbarBorderTextures()) do
            BronzeTexture(texture, nil, true)
        end
    elseif not (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeCastbars) then
        for _, texture in ipairs(bronzedCastbarTextures) do
            if not texture:IsForbidden() then
                texture:SetDesaturated(false)
                texture:SetVertexColor(1, 1, 1, 1)
            end
        end
    end

    if MinimapBronzeTintActive() then
        for _, texture in pairs(GetClassicMinimapTextures()) do
            BronzeTexture(texture, true)
        end
        BronzeMinimapButtons()
        if not minimapButtonSweepQueued then
            minimapButtonSweepQueued = true
            C_Timer.After(2, function()
                if MinimapBronzeTintActive() then
                    BronzeMinimapButtons()
                end
            end)
        end
    elseif not (BetterBlizzFramesDB.darkModeUi and BetterBlizzFramesDB.darkModeMinimap) then
        for _, texture in ipairs(bronzedMinimapTextures) do
            if not texture:IsForbidden() then
                texture:SetDesaturated(false)
                texture:SetVertexColor(1, 1, 1, 1)
            end
        end
        if BBF.TintForeverMinimap then
            BBF.TintForeverMinimap()
        end
    end
    BBF.UpdateClassicHDTextureColors()
    BBF.UpdateBronzeBuffs()
end

local bagSlotNames = {"MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot"}
local bagSlotIconNames = {"MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot", "CharacterReagentBag0Slot"}
local desaturatedIconNames = {"MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot", "CharacterReagentBag0Slot", "KeyRingButton"}
local actionButtonPrefixes = {"ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button", "PetActionButton", "StanceButton"}

local function ActionBarBronzeRemovalActive()
    local db = BetterBlizzFramesDB
    return db.removeBronzeTint and db.removeBronzeTintActionBars and not (db.darkModeUi and db.darkModeActionBars)
end

local function SlotArtDesaturationActive()
    local db = BetterBlizzFramesDB
    return ActionBarBronzeRemovalActive() or (db.darkModeUi and db.darkModeActionBars) or false
end

local emptyBagSlotAtlases = {
    ["ui-hud-actionbar-iconframe-slot"] = true,
    ["ui-hud-actionbar-iconframe-slot-small"] = true,
}

local function IsEmptyBagSlotArt(texture)
    local atlas = texture:GetAtlas()
    return atlas and emptyBagSlotAtlases[atlas:lower()] or false
end

local function ReapplyDesaturated(self)
    if self.bbfDesatChanging then return end
    local desaturate = (self.bbfDesatActive or SlotArtDesaturationActive)() and (not self.bbfDesatCheck or self.bbfDesatCheck(self)) or false
    if not desaturate and not self.bbfDesatForced then return end
    self.bbfDesatChanging = true
    self.bbfDesatForced = desaturate
    self:SetDesaturated(desaturate)
    self.bbfDesatChanging = false
end

local function ForceDesaturated(texture, check, active)
    if not texture or texture:IsForbidden() then return end
    texture.bbfDesatCheck = check
    texture.bbfDesatActive = active
    if not texture.bbfDesatHooked then
        texture.bbfDesatHooked = true
        hooksecurefunc(texture, "SetDesaturated", ReapplyDesaturated)
        hooksecurefunc(texture, "SetTexture", ReapplyDesaturated)
        hooksecurefunc(texture, "SetAtlas", ReapplyDesaturated)
    end
    ReapplyDesaturated(texture)
end

local slotArtDesaturated

function BBF.UpdateActionBarBronzeTint()
    local active = SlotArtDesaturationActive()
    if not active and not slotArtDesaturated then return end
    slotArtDesaturated = active
    if ActionBarBronzeRemovalActive() and BBF.ApplyActionBarArt then
        BBF.ApplyActionBarArt(true, 1, 1)
    end
    for _, slotName in ipairs(desaturatedIconNames) do
        local slot = _G[slotName]
        ForceDesaturated(slot and slot.icon, IsEmptyBagSlotArt)
    end
    for _, prefix in ipairs(actionButtonPrefixes) do
        for i = 1, 12 do
            local button = _G[prefix .. i]
            ForceDesaturated(button and button.SlotArt)
        end
    end
end

local function DesaturateCastbar(castbar)
    if not castbar then return end
    ForceDesaturated(castbar.Border, nil, CastbarBronzeRemovalActive)
    ForceDesaturated(castbar.TextBorder, nil, CastbarBronzeRemovalActive)
end

local castbarArtDesaturated

function BBF.UpdateCastbarBronzeRemoval()
    local active = CastbarBronzeRemovalActive()
    if not active and not castbarArtDesaturated then return end
    castbarArtDesaturated = active
    DesaturateCastbar(PlayerCastingBarFrame)
    DesaturateCastbar(PetCastingBarFrame)
    DesaturateCastbar(TargetFrameSpellBar)
    DesaturateCastbar(FocusFrameSpellBar)
    DesaturateCastbar(PetSpellBar)
    for i = 1, 5 do
        DesaturateCastbar(_G["Party" .. i .. "SpellBar"])
        local boss = _G["Boss" .. i .. "TargetFrame"]
        DesaturateCastbar(boss and boss.spellbar)
    end
end

local BAG_SLOT_BORDER_ATLAS = "UI-HUD-ActionBar-IconFrame"

local function ReapplyDarkModeColor(texture)
    if texture and texture.bbfHooked and not texture:IsForbidden() then
        texture:SetVertexColor(texture:GetVertexColor())
    end
end

function BBF.UpdateBagSlotTextures()
    for _, slotName in ipairs(bagSlotIconNames) do
        local slot = _G[slotName]
        if slot then
            if not slot.bbfBagSlotHooked and slot.UpdateTextures then
                slot.bbfBagSlotHooked = true
                hooksecurefunc(slot, "UpdateTextures", BBF.UpdateBagSlotTextures)
            end
            if slot.icon and slot ~= MainMenuBarBackpackButton and not GetInventoryItemTexture("player", slot:GetID()) then
                slot.icon:SetAtlas("UI-HUD-ActionBar-IconFrame-Slot")
            end
        end
    end
    for _, slotName in ipairs(bagSlotNames) do
        local slot = _G[slotName]
        if slot then
            local normalTexture = slot.NormalTexture or (slot.GetNormalTexture and slot:GetNormalTexture())
            local pushedTexture = slot.PushedTexture or (slot.GetPushedTexture and slot:GetPushedTexture())
            if normalTexture then normalTexture:SetAtlas(BAG_SLOT_BORDER_ATLAS) end
            if pushedTexture then pushedTexture:SetAtlas(BAG_SLOT_BORDER_ATLAS) end
        end
    end
    for _, slotName in ipairs(bagSlotIconNames) do
        local slot = _G[slotName]
        if slot then
            ReapplyDarkModeColor(slot.NormalTexture)
            ReapplyDarkModeColor(slot.PushedTexture)
        end
    end
end

local function ApplySmallerLevelCircle(ring, levelText, point, x, y, enabled)
    if not ring or not levelText then return end
    if not ring.bbfOrigPoint then
        ring.bbfOrigPoint = { ring:GetPoint(1) }
        ring.bbfOrigScale = ring:GetScale()
    end
    if not enabled and not ring.bbfSmallApplied then return end
    ring.bbfSmallApplied = enabled or nil
    ring:SetScale(enabled and 0.8 or ring.bbfOrigScale)
    ring:ClearAllPoints()
    if enabled then
        ring:SetPoint(point, x, y)
    else
        ring:SetPoint(unpack(ring.bbfOrigPoint))
    end
    if levelText:GetParent() ~= ring:GetParent() then return end
    if not levelText.bbfOrigFontHeight then
        levelText.bbfOrigFontHeight = select(2, levelText:GetFont())
    end
    levelText:SetFontHeight(enabled and 12 or levelText.bbfOrigFontHeight)
end

function BBF.SmallerLevelCircleBlocker(unit)
    local db = BetterBlizzFramesDB
    if db.classicFrames then return "Classic_Frames" end
    if BBF.HasNoPortrait and BBF.HasNoPortrait(unit) then return "No_Portrait" end
end

local function SmallerLevelCircleOn(unit)
    return BetterBlizzFramesDB.smallerLevelCircle and not BBF.SmallerLevelCircleBlocker(unit) or false
end

local function RoundToPixel(region)
    if not region or region.bbfPixelRounded or not region.SetRoundLayoutToNearestPixel or InCombatLockdown() then return end
    region.bbfPixelRounded = true
    region:SetRoundLayoutToNearestPixel(true)
end

local function RoundFrameArt()
    local playerContainer = PlayerFrame.PlayerFrameContainer
    RoundToPixel(playerContainer.FrameTexture)
    RoundToPixel(playerContainer.AlternatePowerFrameTexture)
    RoundToPixel(playerContainer.FrameFlash)
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        local container = frame and frame.TargetFrameContainer
        if container then
            RoundToPixel(container.FrameTexture)
            RoundToPixel(container.Flash)
        end
    end
end

local function TweakRing(ring, point, x, y, scale, group)
    ring.bbfLevelTweakRing = true
    ring.bbfTweakHidden = BBF.LevelTweakRingHidden(group) or nil
    BBF.PlaceLevelRing(ring, point, ring:GetParent(), point, x, y, scale, group)
end

function BBF.UpdateSmallerLevelCircle()
    if BBF.ClassicStyleAddon() then return end
    local playerMain = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
    RoundToPixel(playerMain.LevelBackgroundCircle)
    local playerX, playerY = 19 + 2 / 0.8, 17.5 - 1 / 0.8
    if (BBF.SymmetricPlayerOn and BBF.SymmetricPlayerOn()) then
        playerX, playerY = 21, 19
    end
    local playerRing = playerMain.LevelBackgroundCircle
    local playerSmall = SmallerLevelCircleOn("player")
    ApplySmallerLevelCircle(playerRing, PlayerLevelText, "BOTTOMLEFT", playerX, playerY, playerSmall)
    if not BBF.SmallerLevelCircleBlocker("player") then
        TweakRing(playerRing, "BOTTOMLEFT", playerSmall and playerX or 12, playerSmall and playerY or 9, playerSmall and 0.8 or playerRing.bbfOrigScale, "player")
    end
    for frame, unit in pairs({ [TargetFrame] = "target", [FocusFrame] = "focus" }) do
        local main = frame.TargetFrameContent.TargetFrameContentMain
        local ring = main.LevelBackgroundCircle
        RoundToPixel(ring)
        local small = SmallerLevelCircleOn(unit)
        ApplySmallerLevelCircle(ring, main.LevelText, "BOTTOMRIGHT", -20, 20 - 1 / 0.8, small)
        if not BBF.SmallerLevelCircleBlocker(unit) then
            TweakRing(ring, "BOTTOMRIGHT", small and -20 or -11, small and 20 - 1 / 0.8 or 11, small and 0.8 or ring.bbfOrigScale, "target")
        end
    end
    for _, Refresh in ipairs(ringRefreshers) do
        Refresh()
    end
end

function BBF.RefreshBronzeTint()
    if BetterBlizzFramesDB.darkModeUi then
        BBF.DarkmodeFrames(true)
    end
    BBF.UpdateBronzeTint()
end

function BBF.UpdateRemoveBronzeTint()
    BBF.UpdateActionBarBronzeTint()
    BBF.RefreshBronzeTint()
end

local function PlacePvpIcon(container, point, x, y)
    local icon = container and container.PvpBackgroundIcon
    if not icon then return end
    icon:SetScale(1.1)
    icon:ClearAllPoints()
    icon:SetPoint("TOP", container, point, x, y)
end

function BBF.UpdatePvpIconPosition()
    if BBF.ClassicStyleAddon() then return end
    if BBF.NoPortraitOnUnitFrames and BBF.NoPortraitOnUnitFrames() then return end
    PlacePvpIcon(PlayerFrame.PlayerFrameContent.PlayerFrameContentMain, "TOPLEFT", 12.5, -37)
    PlacePvpIcon(TargetFrame.TargetFrameContent.TargetFrameContentContextual, "TOPRIGHT", (BBF.RetailTexturesOn and BBF.RetailTexturesOn("target")) and -14.5 or -12, -35)
    if FocusFrame then
        PlacePvpIcon(FocusFrame.TargetFrameContent.TargetFrameContentContextual, "TOPRIGHT", (BBF.RetailTexturesOn and BBF.RetailTexturesOn("focus")) and -14.5 or -12, -35)
    end
end

local CLASSIC_PVP_MAP = {
    pvpIconHorde = "UI-HUD-UnitFrame-Player-PVP-HordeIcon",
    pvpIconAlliance = "UI-HUD-UnitFrame-Player-PVP-AllianceIcon",
    pvpIconFreeForAll = "UI-HUD-UnitFrame-Player-PVP-FFAIcon",
}

local function PlaceClassicPvpIcon(icon, parent, point, x, y, scale)
    icon:SetScale(scale)
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", parent, point, x, y)
end

local function LayoutClassicPvpIcon(frame, unit)
    if unit == "player" then
        local main = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
        if BBF.HasNoPortrait("player") then
            PlaceClassicPvpIcon(main.PvpBackgroundIcon, main, "TOPLEFT", 101, -80, 0.7)
        elseif BetterBlizzFramesDB.classicFrames then
            PlaceClassicPvpIcon(main.PvpBackgroundIcon, main, "TOPLEFT", 21 + 1.5 / 0.85, -63, 0.85)
        else
            PlaceClassicPvpIcon(main.PvpBackgroundIcon, main, "TOPLEFT", 17 - 2 / 0.85, -63 + 2 / 0.85, 0.85)
        end
        return
    end
    local context = frame.TargetFrameContent.TargetFrameContentContextual
    if BBF.HasNoPortrait(unit) then
        PlaceClassicPvpIcon(context.PvpBackgroundIcon, context, "TOPRIGHT", -101, -80, 0.7)
    elseif BetterBlizzFramesDB.classicFrames then
        PlaceClassicPvpIcon(context.PvpBackgroundIcon, context, "TOPRIGHT", -17, -63, 0.85)
    else
        PlaceClassicPvpIcon(context.PvpBackgroundIcon, context, "TOPRIGHT", BBF.RetailTexturesOn(unit) and -16.5 or -14, -61, 0.85)
    end
end

local function ApplyClassicPvpIcon(frame, unit)
    if not BetterBlizzFramesDB.classicPvpIcon or BBF.ClassicStyleAddon() then return end
    if unit == "player" then
        UnitFrameUtil.UpdateUnitPvPIndicator({ pvpIcon = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.PvpBackgroundIcon }, "player", true, CLASSIC_PVP_MAP)
    elseif frame.showPVP then
        UnitFrameUtil.UpdateUnitPvPIndicator({ pvpIcon = frame.TargetFrameContent.TargetFrameContentContextual.PvpBackgroundIcon }, unit, nil, CLASSIC_PVP_MAP)
    end
    LayoutClassicPvpIcon(frame, unit)
end

local classicPvpIconHooked
function BBF.UpdateClassicPvpIcon()
    if not BetterBlizzFramesDB.classicPvpIcon then return end
    if not classicPvpIconHooked then
        classicPvpIconHooked = true
        hooksecurefunc("PlayerFrame_UpdatePvPStatus", function()
            ApplyClassicPvpIcon(PlayerFrame, "player")
        end)
        hooksecurefunc(TargetFrame, "CheckFaction", function(self)
            ApplyClassicPvpIcon(self, "target")
        end)
        hooksecurefunc(FocusFrame, "CheckFaction", function(self)
            ApplyClassicPvpIcon(self, "focus")
        end)
    end
    ApplyClassicPvpIcon(PlayerFrame, "player")
    ApplyClassicPvpIcon(TargetFrame, "target")
    ApplyClassicPvpIcon(FocusFrame, "focus")
end


local playerManaHeightHooked, playerManaHeightFrame

local PLAYER_MANA = { 11, -61, 128.5, 17.5, -1.5, 3.5, 125, 86.5 }

local PLAYER_ALT_MANA = { 125, 129, 17, -2.5, 3.2, 10.5, 17.5 }

function BBF.SizeForeverAltManaBar(bar)
    local alt = PLAYER_ALT_MANA
    bar:SetSize(alt[1], alt[6])
    bar:ClearAllPoints()
    bar:SetPoint("BOTTOMLEFT", PlayerFrame, "BOTTOMLEFT", 87, alt[7])
    bar.ManaBarMask:SetSize(alt[2], alt[3])
    bar.ManaBarMask:ClearAllPoints()
    bar.ManaBarMask:SetPoint("TOPLEFT", bar, "TOPLEFT", alt[4], alt[5])
end

local TARGET_MANA = { 11, 0, 128.2, 17.5, 3.5, 3.5 }


local function ApplyPlayerManaHeight()
    if BetterBlizzFramesDB.classicFrames then return end
    if BBF.HasNoPortrait("player") then return end
    if (BBF.RetailTexturesOn and BBF.RetailTexturesOn("player")) then return end
    if InCombatLockdown() then
        if not playerManaHeightFrame then
            playerManaHeightFrame = CreateFrame("Frame")
            playerManaHeightFrame:SetScript("OnEvent", function(self)
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                ApplyPlayerManaHeight()
            end)
        end
        playerManaHeightFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    local manaBar = PlayerFrame_GetManaBar()
    local alt = PlayerFrame.AltManaBarBBF
    if alt and alt.ManaBarMask and not alt.bbfRetailMask then
        BBF.SizeForeverAltManaBar(alt)
    end
    local mana = PLAYER_MANA
    manaBar:SetHeight(mana[1])
    if PlayerFrame.unit == "vehicle" then return end
    local point, relativeTo, relativePoint = manaBar:GetPoint()
    manaBar:SetWidth(mana[7])
    manaBar:SetPoint(point, relativeTo, relativePoint, mana[8], mana[2])
    manaBar.ManaBarMask:SetSize(mana[3], mana[4])
    manaBar.ManaBarMask:ClearAllPoints()
    manaBar.ManaBarMask:SetPoint("TOPLEFT", manaBar, "TOPLEFT", mana[5], mana[6])
end

function BBF.UpdatePlayerManaHeight()
    if BBF.ClassicStyleAddon() then return end
    if not playerManaHeightHooked then
        playerManaHeightHooked = true
        hooksecurefunc("PlayerFrame_UpdateManaBarVisuals", ApplyPlayerManaHeight)
    end
    ApplyPlayerManaHeight()
end

local partyStatusHooked = {}
local partyStatusInit

local function NudgePartyStatus(status)
    if status.bbfNudging or InCombatLockdown() then return end
    local point, rel, relPoint, x, y = status:GetPoint(1)
    if point ~= "TOPLEFT" or not x or x >= 0 or x < -2 then return end
    status.bbfNudging = true
    status:SetPoint(point, rel, relPoint, 1, y)
    status.bbfNudging = nil
end

local function NudgePartyFlash(flash)
    if flash.bbfNudging or InCombatLockdown() then return end
    local point, rel, relPoint, x, y = flash:GetPoint(1)
    if point ~= "TOPLEFT" or rel ~= flash:GetParent() or not y or y >= 2 or y == -2 then return end
    flash.bbfNudging = true
    flash:SetPoint(point, rel, relPoint, x, -2)
    flash.bbfNudging = nil
end

local function HookPartyStatus()
    for i = 1, MAX_PARTY_MEMBERS do
        local frame = PartyFrame["MemberFrame" .. i]
        if frame and not partyStatusHooked[frame] then
            partyStatusHooked[frame] = true
            local status = frame.PartyMemberOverlay.Status
            hooksecurefunc(status, "SetPoint", NudgePartyStatus)
            NudgePartyStatus(status)
            local flash = frame.Flash
            local layer, sublevel = flash:GetDrawLayer()
            if layer == "ARTWORK" and sublevel < 1 then
                flash:SetDrawLayer("ARTWORK", 1)
            end
            hooksecurefunc(flash, "SetPoint", NudgePartyFlash)
            NudgePartyFlash(flash)
        end
    end
end

function BBF.UpdatePartyStatusPosition()
    if BBF.ClassicStyleAddon() or partyStatusInit then return end
    partyStatusInit = true
    hooksecurefunc(PartyFrame, "InitializePartyMemberFrames", HookPartyStatus)
    HookPartyStatus()
end

local NAME_BG_DEFAULT_ATLAS = "UI-HUD-UnitFrame-Target-PortraitOn-Type"
local NAME_BG_HEALTH_ATLAS = "UI-HUD-UnitFrame-Target-PortraitOn-Bar-Health"
local NAME_BG_CLASSIC_TEXTURE = "Interface\\TargetingFrame\\UI-TargetingFrame-LevelBackground"
local NAME_BG_NAME_SHIFT_X, NAME_BG_NAME_SHIFT_Y = 4, -2.5
local nameBgFrame

local function NameBgMode(unit)
    local db = BetterBlizzFramesDB
    if db.classicFrames or BBF.HasNoPortrait(unit) or (BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit)) then return end
    if db[unit == "target" and "hideTargetReputationColor" or "hideFocusReputationColor"] then return end
    return BBF.NameBgStyle(unit)
end

local function NameBgClassColored(unit)
    return BetterBlizzFramesDB[unit == "target" and "classColorTargetReputationTexture" or "classColorFocusReputationTexture"] and true or false
end

local function SetNameBgMask(rep, main, masked)
    local mask = rep.bbfShapeMask
    if masked and not mask then
        mask = main:CreateMaskTexture()
        mask:SetAtlas(NAME_BG_HEALTH_ATLAS)
        mask:SetAllPoints(rep)
        rep.bbfShapeMask = mask
    end
    if not mask or (rep.bbfShapeMasked or false) == masked then return end
    rep.bbfShapeMasked = masked or nil
    if masked then
        rep:AddMaskTexture(mask)
    else
        rep:RemoveMaskTexture(mask)
    end
end

local function ApplyNameBg(frame, unit)
    if BetterBlizzFramesDB.classicFrames or BBF.HasNoPortrait(unit) then return end
    local main = frame.TargetFrameContent.TargetFrameContentMain
    local rep, name = main.ReputationColor, main.Name
    local mode = NameBgMode(unit)
    local retail = (BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit)) and true or false
    local texture = mode == "custom" and BBF.NameBgCustomTexture() or nil
    BBF.ApplyNameBgAlpha(rep, unit)
    if rep.bbfNameBgApplied and mode == rep.bbfNameBgMode and retail == rep.bbfNameBgRetail and texture == rep.bbfNameBgTexture then return end
    rep.bbfNameBgApplied = true
    rep.bbfNameBgMode = mode
    rep.bbfNameBgRetail = retail
    rep.bbfNameBgTexture = texture
    if mode then
        rep:SetSize(126, 23)
        rep:ClearAllPoints()
        rep:SetPoint("TOPLEFT", frame, "TOPLEFT", 20.5, -22.5)
        if mode == "retail" then
            rep:SetAtlas(NAME_BG_HEALTH_ATLAS)
        else
            rep:SetTexture(texture or NAME_BG_CLASSIC_TEXTURE)
            rep:SetTexCoord(0, 1, 0, 1)
        end
        rep:SetDesaturated(mode == "retail" or NameBgClassColored(unit))
        SetNameBgMask(rep, main, mode ~= "retail")
        name:ClearAllPoints()
        name:SetPoint("TOPLEFT", rep, "TOPRIGHT", -125.5 + NAME_BG_NAME_SHIFT_X, -4 + NAME_BG_NAME_SHIFT_Y)
        frame.bbfNameBgShiftX, frame.bbfNameBgShiftY = NAME_BG_NAME_SHIFT_X, NAME_BG_NAME_SHIFT_Y
    else
        SetNameBgMask(rep, main, false)
        rep:SetAtlas(NAME_BG_DEFAULT_ATLAS, TextureKitConstants.UseAtlasSize)
        rep:SetDesaturated(NameBgClassColored(unit))
        rep:ClearAllPoints()
        name:ClearAllPoints()
        if (BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit)) then
            rep:SetPoint("TOPRIGHT", main, "TOPRIGHT", -75, -25)
            name:SetPoint("TOPLEFT", rep, "TOPRIGHT", -133, -1)
            frame.bbfNameBgShiftX, frame.bbfNameBgShiftY = nil, nil
        else
            rep:SetSize(136.5, 19)
            rep:SetPoint("TOPRIGHT", main, "TOPRIGHT", -81.5, -25.5)
            name:SetPoint("TOPLEFT", rep, "TOPRIGHT", -126.5, -4.5)
            frame.bbfNameBgShiftX, frame.bbfNameBgShiftY = 0, -1.5
        end
    end
    if BBF.ApplyNameLayouts then
        BBF.ApplyNameLayouts()
    end
end

function BBF.UpdateNameBgTextures()
    if BBF.ClassicStyleAddon() then return end
    if InCombatLockdown() then
        if not nameBgFrame then
            nameBgFrame = CreateFrame("Frame")
            nameBgFrame:SetScript("OnEvent", function(self)
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                BBF.UpdateNameBgTextures()
            end)
        end
        nameBgFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    ApplyNameBg(TargetFrame, "target")
    BBF.UpdateTargetPlayerArt(TargetFrame)
    if FocusFrame then
        ApplyNameBg(FocusFrame, "focus")
        BBF.UpdateTargetPlayerArt(FocusFrame)
    end
end

local playerMaskHooked
local PLAYER_HEALTH_MASK = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health-Mask"

local function PlaceDefaultHealthMask(mask, healthBar, width, height, x)
    mask:SetAtlas(PLAYER_HEALTH_MASK)
    mask:ClearAllPoints()
    mask:SetPoint("TOPLEFT", healthBar, "TOPLEFT", x, 7)
    mask:SetSize(width, height)
end

function BBF.UpdatePlayerHealthMask()
    if BBF.ClassicStyleAddon() then return end
    local db = BetterBlizzFramesDB
    if not playerMaskHooked then
        playerMaskHooked = true
        hooksecurefunc("PlayerFrame_UpdateHealthBarVisuals", BBF.UpdatePlayerHealthMask)
    end
    if db.classicFrames or db.useMiniPlayerFrame or BBF.HasNoPortrait("player") then return end
    if (BBF.RetailTexturesOn and BBF.RetailTexturesOn("player")) then return end
    if BBF.BigPlayerHealthbar and BBF.BigPlayerHealthbar() then return end
    if BBF.PlayerManaHiddenArt and BBF.PlayerManaHiddenArt() then return end
    local hpContainer = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer
    PlaceDefaultHealthMask(hpContainer.HealthBarMask, hpContainer.HealthBar, 128.5, 34, -1.5)
end

local targetMaskHooked = {}

local function DefaultTargetStyle(frame, unit)
    local db = BetterBlizzFramesDB
    if db.classicFrames or BBF.IsMiniFrame(frame) or BBF.HasNoPortrait(unit) then return false end
    if BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit) then return false end
    if BBF.BigHealthbarOn(frame) then return false end
    if db[unit == "focus" and "hideUnitFrameFocusMana" or "hideUnitFrameTargetMana"] then return false end
    return true
end

local function UpdateTargetDefaultHealthBar(frame, unit)
    if InCombatLockdown() then return end
    local container = frame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer
    local on = DefaultTargetStyle(frame, unit)
    if on then
        container:SetPoint("TOPLEFT", frame.TargetFrameContainer, "LEFT", 20.5, 6)
        container.HealthBar:SetSize(127, 20)
    elseif frame.bbfDefaultHealthBar then
        container:ClearPoint("TOPLEFT")
        container:SetWidth(126)
        container.HealthBar:SetSize(126, 20)
    end
    frame.bbfDefaultHealthBar = on
end

function BBF.UpdateTargetHealthMask(frame)
    if BBF.ClassicStyleAddon() then return end
    if not frame or not frame.TargetFrameContent then return end
    if not targetMaskHooked[frame] and frame.UpdateHealthBarVisuals then
        targetMaskHooked[frame] = true
        hooksecurefunc(frame, "UpdateHealthBarVisuals", BBF.UpdateTargetHealthMask)
    end
    local db = BetterBlizzFramesDB
    local unit = frame == FocusFrame and "focus" or "target"
    UpdateTargetDefaultHealthBar(frame, unit)
    local mini = (unit == "target" and db.useMiniTargetFrame) or (unit == "focus" and db.useMiniFocusFrame)
    if db.classicFrames or mini or BBF.HasNoPortrait(unit) then return end
    local main = frame.TargetFrameContent.TargetFrameContentMain
    local manaBar = main.ManaBar
    if (BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit)) then
        local tex = frame.TargetFrameContainer.FrameTexture
        if not InCombatLockdown() then
            BBF.FitRetailSlot(manaBar, tex, "mana")
        end
        BBF.MaskRetailSlot(manaBar.ManaBarMask, tex, "mana")
        return
    end
    local mana = TARGET_MANA
    if not InCombatLockdown() then
        manaBar:SetSize(135, mana[1])
        manaBar:ClearAllPoints()
        manaBar:SetPoint("TOPRIGHT", main.HealthBarsContainer, "BOTTOMRIGHT", 4, mana[2])
    end
    local manaMask = manaBar.ManaBarMask
    manaMask:SetAtlas("UI-HUD-UnitFrame-Player-PortraitOn-Bar-Mana-Mask")
    manaMask:SetSize(mana[3], mana[4])
    manaMask:ClearAllPoints()
    manaMask:SetPoint("TOPLEFT", manaBar, "TOPLEFT", mana[5], mana[6])
    if UnitExists(unit) and UnitClassification(unit) == "minus" then return end
    local hpContainer = frame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer
    PlaceDefaultHealthMask(hpContainer.HealthBarMask, hpContainer.HealthBar, 128.3, 34, frame.bbfDefaultHealthBar and -0.5 or -1)
end

local groupIconHooked

local function PlaceGroupIcons(context, point, x, y, drop)
    if not context then return end
    for _, icon in ipairs({ context.LeaderIcon, context.GuideIcon }) do
        icon:ClearAllPoints()
        icon:SetPoint(point, x, y - drop)
    end
end

local function NameBorderRemoved(frame)
    if frame == PlayerFrame then
        return BBF.PlayerNameBorderRemoved and BBF.PlayerNameBorderRemoved()
    end
    return BBF.TargetNameBorderRemoved and BBF.TargetNameBorderRemoved(frame)
end

function BBF.UpdateReducedGroupIcons()
    if BBF.ClassicStyleAddon() then return end
    if InCombatLockdown() or not BBF.BigHealthbarReduced then return end
    local db = BetterBlizzFramesDB
    if db.classicFrames then return end
    local frames = {
        { PlayerFrame, "player", PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual, "TOPLEFT", 86, -10 },
        { TargetFrame, "target", TargetFrame.TargetFrameContent.TargetFrameContentContextual, "TOPRIGHT", -85, -8 },
    }
    if FocusFrame then
        frames[3] = { FocusFrame, "focus", FocusFrame.TargetFrameContent.TargetFrameContentContextual, "TOPRIGHT", -85, -8 }
    end
    for _, info in ipairs(frames) do
        local frame, unit, context = info[1], info[2], info[3]
        if not BBF.HasNoPortrait(unit) and not (BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit)) then
            local drop = BBF.BigHealthbarReduced(frame) and 10 or NameBorderRemoved(frame) and 19 or 0
            if drop > 0 or frame.bbfGroupIconsLowered then
                PlaceGroupIcons(context, info[4], info[5], info[6], drop)
                frame.bbfGroupIconsLowered = drop > 0 or nil
            end
        end
    end
    if not groupIconHooked then
        groupIconHooked = true
        hooksecurefunc(BBF, "UpdateBigPlayerHealthbar", BBF.UpdateReducedGroupIcons)
        hooksecurefunc(BBF, "HealthbarMirrors", BBF.UpdateReducedGroupIcons)
        hooksecurefunc(BBF, "UpdateNameBorder", BBF.UpdateReducedGroupIcons)
        hooksecurefunc(BBF, "UpdateTargetManaHidden", BBF.UpdateReducedGroupIcons)
    end
end

local petHealth = {
    default = { 11.5, 24.3, 6.5, -0.5, -24.2, 72, 2, -6, 77, 9, -3, 0.5, 73, 125.8, 15, 2.5 },
    reduced = { 13, 31, 9, -1, -24.2, 70.5, 2.5, -5, 77, 9, -3.5, -0.5, 73.5, 125.8, 15, 2.5 },
    big = { 23, 55, 16, -1.2, -24.2, 70.5, 2.5, -5, 77, 9, -3.5, -0.5, 73.8, 125.8, 15, 2.5 },
}

function BBF.PetBigMode()
    local db = BetterBlizzFramesDB
    if not (BBF.BigHealthbarsOn() and db.bigHealthbarPet) or db.classicFrames or BBF.HasNoPortrait("pet") then return nil end
    return db.bigHealthbarExtraLargePet and "big" or "reduced"
end

local function PlaceBarText(text, point, bar, x, y)
    if not text then return end
    text:ClearAllPoints()
    text:SetPoint(point, bar, point, x, y or 0)
end

function BBF.PlacePetHealthTexts()
    if BBF.ClassicStyleAddon() then return end
    if BBF.ApplyStatusTexts(PetFrame) then return end
    local db = BetterBlizzFramesDB
    local big = BBF.PetBigMode() == "big"
    local y = (db.hideUnitFramePetMana and big and -1 or 0) + (db.biggerHealthbarsNameInside and big and -5 or 0)
    PlaceBarText(PetFrameHealthBarTextLeft, "LEFT", PetFrameHealthBar, 1, y)
    PlaceBarText(PetFrameHealthBarTextRight, "RIGHT", PetFrameHealthBar, -1, y)
    PlaceBarText(PetFrameHealthBarText, "CENTER", PetFrameHealthBar, 1, y)
end

function BBF.UpdateDefaultPetBars()
    if BBF.ClassicStyleAddon() then return end
    local db = BetterBlizzFramesDB
    if db.classicFrames or BBF.HasNoPortrait("pet") then return end
    if not PetFrameHealthBar or not PetFrameManaBar or not PetFrameHealthBarMask or not PetFrameManaBarMask then return end
    if InCombatLockdown() then return end
    BBF.PlacePetHealthTexts()
    PlaceBarText(PetFrameManaBarTextLeft, "LEFT", PetFrameManaBar, 5)
    PlaceBarText(PetFrameManaBarTextRight, "RIGHT", PetFrameManaBar, -3.5)
    PlaceBarText(PetFrameManaBarText, "CENTER", PetFrameManaBar, 1)
    if db.hideUnitFramePetMana then
        BBF.UpdateDefaultPetFrameMana()
        return
    end
    if (BBF.RetailTexturesOn and BBF.RetailTexturesOn("pet")) then
        BBF.UpdatePetFrameTexture()
        BBF.FitRetailBars(PetFrameTexture, PetFrameHealthBar, PetFrameHealthBarMask, PetFrameManaBar, PetFrameManaBarMask)
        BBF.ApplyStatusTexts(PetFrame)
        return
    end
    local health = petHealth[BBF.PetBigMode() or "default"]
    PetFrameHealthBar:SetSize(health[6], health[1])
    PetFrameHealthBar:ClearAllPoints()
    PetFrameHealthBar:SetPoint("BOTTOMLEFT", PetPortrait, "RIGHT", health[7], health[8])
    PetFrameHealthBarMask:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Bar-Health-Mask")
    PetFrameHealthBarMask:SetSize(health[13], health[2])
    PetFrameHealthBarMask:ClearAllPoints()
    PetFrameHealthBarMask:SetPoint("TOPLEFT", PetFrameHealthBar, "TOPLEFT", health[4], health[3])
    PetFrameManaBar:SetSize(health[9], health[10])
    PetFrameManaBar:ClearAllPoints()
    PetFrameManaBar:SetPoint("TOPLEFT", PetFrameHealthBar, "BOTTOMLEFT", health[11], health[12])
    PetFrameManaBarMask:SetSize(health[14], health[15])
    PetFrameManaBarMask:ClearAllPoints()
    PetFrameManaBarMask:SetPoint("TOPLEFT", PetFrameManaBar, "TOPLEFT", health[5], health[16])
end

function BBF.NameBorderRemovedFor(key)
    local db = BetterBlizzFramesDB
    if db.classicFrames or db.noPortraitModes or db.noPortraitPixelBorder then return false end
    return db.removeNameBorder and db["removeNameBorder" .. key] and not (BBF.RetailTexturesOn and BBF.RetailTexturesOn()) and true or false
end

function BBF.UpdateNameBorder()
    BBF.UpdateBigPlayerHealthbar()
    BBF.UpdateTargetPlayerArt(TargetFrame)
    if FocusFrame then
        BBF.UpdateTargetPlayerArt(FocusFrame)
    end
    BBF.UpdateTotFrameTexture()
    BBF.UpdatePetFrameTexture()
    BBF.UpdatePartyReduced()
end

function BBF.ForeverTweaks()
    BBF.UpdatePlayerHealthMask()
    BBF.UpdateDefaultPetBars()
    BBF.UpdateTargetHealthMask(TargetFrame)
    BBF.UpdateTargetHealthMask(FocusFrame)
    BBF.UpdateReducedGroupIcons()
    BBF.UpdateNameBgTextures()
    BBF.UpdatePartyRoleIcons()
    if BBF.UpdateTotFrameTexture then
        BBF.UpdateTotFrameTexture()
    end
    BBF.UpdatePlayerManaHeight()
    BBF.UpdatePartyStatusPosition()
    RoundFrameArt()
    BBF.UpdatePvpIconPosition()
    BBF.UpdateClassicPvpIcon()
    BBF.UpdateSmallerLevelCircle()
    BBF.UpdateBagSlotTextures()
    BBF.UpdateBronzeTint()
    BBF.UpdateActionBarBronzeTint()
    BBF.UpdateMinimapTweaks()
    BBF.UpdateTargetPlayerArt(TargetFrame)
    if FocusFrame then
        BBF.UpdateTargetPlayerArt(FocusFrame)
    end
    BBF.RefreshStatusTexts()
end
