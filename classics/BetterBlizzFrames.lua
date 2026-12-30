-- I did not know what a variable was when I started. I know a little bit more now and I am so sorry.

local L = BBF.L
local addonVersion = "1.00" --too afraid to to touch for now
local addonUpdates = C_AddOns.GetAddOnMetadata("BetterBlizzFrames", "Version")
local sendUpdate = false
BBF.VersionNumber = addonUpdates
BBF.variablesLoaded = false
local isAddonLoaded = C_AddOns.IsAddOnLoaded

local defaultSettings = {
    showCooldownOnLoC = true,
    lossOfControlSecondaryPosition = "LEFT",
    lossOfControlTextScale = 1,
    lossOfControlCountdownScale = 1,
    lossOfControlTimerScale = 1,
    lossOfControlShowSecondIcon = true,
    lossOfControlSecondIconInterruptsOnly = true,
    lossOfControlShowSchool = true,
    lossOfControlSecondIconScale = 0.75,
    lossOfControlTimerMilliseconds = true,
    lossOfControlTimerLowThreshold = 3,
    lossOfControlTimerHighThreshold = 10,
    lossOfControlTimerLowColor = { 1, 0.1, 0.1, 1 },
    lossOfControlTimerBaseColor = { 1, 1, 1, 1 },
    lossOfControlTimerHighColor = { 1, 1, 1, 1 },
    version = addonVersion,
    updates = "empty",
    wasOnLoadingScreen = true,
    guiFontEnabled = false,
    guiFontSize = 12,
    -- General
    removeRealmNames = true,
    centerNames = false,
    mirroredNames = false,
    moveNames = false,
    moveNamePlayerX = 0,
    moveNamePlayerY = 0,
    moveNamePlayerAlign = "Default",
    moveNamePlayerMultiLine = false,
    moveNamePlayerGrowDown = false,
    moveNamePlayerWidth = 0,
    moveNamePlayerScale = 1,
    moveNameTargetX = 0,
    moveNameTargetY = 0,
    moveNameTargetAlign = "Default",
    moveNameTargetMultiLine = false,
    moveNameTargetGrowDown = false,
    moveNameTargetWidth = 0,
    moveNameTargetScale = 1,
    moveNameFocusX = 0,
    moveNameFocusY = 0,
    moveNameFocusAlign = "Default",
    moveNameFocusMultiLine = false,
    moveNameFocusGrowDown = false,
    moveNameFocusWidth = 0,
    moveNameFocusScale = 1,
    moveNameTargetToTX = 0,
    moveNameTargetToTY = 0,
    moveNameTargetToTAlign = "Default",
    moveNameTargetToTMultiLine = false,
    moveNameTargetToTGrowDown = false,
    moveNameTargetToTWidth = 0,
    moveNameTargetToTScale = 1,
    moveNameFocusToTX = 0,
    moveNameFocusToTY = 0,
    moveNameFocusToTAlign = "Default",
    moveNameFocusToTMultiLine = false,
    moveNameFocusToTGrowDown = false,
    moveNameFocusToTWidth = 0,
    moveNameFocusToTScale = 1,
    moveNamePetX = 0,
    moveNamePetY = 0,
    moveNamePetAlign = "Default",
    moveNamePetMultiLine = false,
    moveNamePetGrowDown = false,
    moveNamePetWidth = 0,
    moveNamePetScale = 1,
    moveNamePartyX = 0,
    moveNamePartyY = 0,
    moveNamePartyAlign = "Default",
    moveNamePartyMultiLine = false,
    moveNamePartyGrowDown = false,
    moveNamePartyWidth = 0,
    moveNamePartyScale = 1,
    darkModeUi = false,
    darkModeActionBars = true,
    darkModeUiAura = true,
    darkModeUnitFrames = true,
    darkModeCastbars = true,
    darkModeColor = 0.30,
    hideGroupIndicator = false,
    hideFocusCombatGlow = false,
    fixHealthbarText = true,
    targetToTScale = 1,
    focusToTScale = 1,
    targetToTXPos = 0,
    targetToTYPos = 0,
    focusToTXPos = 0,
    focusToTYPos = 0,
    targetToTAnchor = "BOTTOMRIGHT",
    focusToTAnchor = "BOTTOMRIGHT",
    targetToTCastbarAdjustment = true,
    focusToTCastbarAdjustment = true,
    playerReputationClassColor = true,
    enlargedAuraSize = 1.4,
    compactedAuraSize = 0.7,
    purgeableAuraSize = 1,
    onlyPandemicAuraMine = true,
    lossOfControlScale = 1,
    lossOfControlXPos = 0,
    lossOfControlYPos = 0,
    hidePetText = true,
    playerFrameScale = 1,
    targetFrameScale = 1,
    focusFrameScale = 1,
    playerFrameOCDZoom = true,
    repositionBuffFrame = true,
    customCode = "-- Enter custom code below here. Feel free to contact me @bodify",
    queueTimerID = 567458,
    queueTimerWarning = false,
    queueTimerAudio = true,
    queueTimerWarningTime = 6,
    --enableLoCFrame = true,
    raiseTargetCastbarStrata = true,
    castBarTargetHighlightGlowIcon = false,
    castBarTargetHighlightUseColor = false,
    castBarTargetHighlightColor = {0, 1, 0, 1},
    playerEliteFrameMode = 1,

    --Target castbar
    playerCastbarIconXPos = 0,
    playerCastbarIconYPos = 0,
    targetCastbarIconXPos = 0,
    targetCastbarIconYPos = 0,
    focusCastbarIconXPos = 0,
    focusCastbarIconYPos = 0,
    targetEnlargeAuraEnemy = true,
    targetEnlargeAuraFriendly = true,
    focusEnlargeAuraEnemy = true,
    focusEnlargeAuraFriendly = true,
    colorShamansBlue = true,
    smoothHealthbars = true,
    statusTextExtra = false,
    statusTextExtraHealth = true,
    statusTextExtraMana = true,
    hideTooltip = false,
    hideTooltipArena = true,
    hideTooltipCombat = true,
    colorTooltips = false,
    colorTooltipsClass = true,
    colorTooltipsNpc = true,
    colorTooltipsLevel = true,
    colorTooltipsFaction = true,
    colorTooltipsGuild = true,
    colorTooltipsGuildColor = { 0.25, 1, 0.25 },
    colorTooltipsHideFaction = false,
    colorTooltipsFactionIcon = true,
    colorTooltipsHideHealthbar = true,
    colorTooltipsClassHealthbar = false,
    colorTooltipsHideClass = true,
    colorTooltipsClassInLevel = true,
    colorTooltipsShowToT = true,
    colorTooltipsHidePlayerTag = true,
    lowerToTStrata = false,
    showTradeSkillCasts = true,
    flipPortraits = false,
    smoothManabars = true,

    -- Absorb Indicator
    absorbIndicatorScale = 1,
    playerAbsorbAnchor = "TOP",
    targetAbsorbAnchor = "TOP",
    playerAbsorbAmount = true,
    playerAbsorbIcon = true,
    targetAbsorbAmount = true,
    targetAbsorbIcon = true,
    focusAbsorbAmount = true,
    focusAbsorbIcon = true,
    playerAbsorbXPos = 0,
    playerAbsorbYPos = 0,
    targetAbsorbXPos = 0,
    targetAbsorbYPos = 0,
    --Combat Indicator
    combatIndicator = false,
    combatIndicatorShowSap = true,
    combatIndicatorShowSwords = true,
    playerCombatIndicator = true,
    targetCombatIndicator = true,
    focusCombatIndicator = true,
    combatIndicatorAnchor = "RIGHT",
    combatIndicatorScale = 1,
    combatIndicatorXPos = 0,
    combatIndicatorYPos = 0,
    --Race Indicator
    questIndicator = false,
    questIndicatorScale = 1,
    questIndicatorXPos = 0,
    questIndicatorYPos = 0,
    classIndicator = false,
    targetClassIndicator = true,
    focusClassIndicator = true,
    classIndicatorXPos = 0,
    classIndicatorYPos = 0,
    classIndicatorScale = 1,
    classIndicatorClassColorBorder = false,
    racialIndicator = false,
    targetRacialIndicator = true,
    focusRacialIndicator = true,
    racialIndicatorXPos = 0,
    racialIndicatorYPos = 0,
    racialIndicatorScale = 1,
    racialIndicatorNpcs = true,
    racialIndicatorOrc = true,
    racialIndicatorNelf = true,
    racialIndicatorHuman = true,
    racialIndicatorUndead = true,

    --Party castbars
    partyCastBarScale = 0.9,
    partyCastBarIconScale = 0.9,
    partyCastBarXPos = 0,
    partyCastBarYPos = 0,
    partyCastBarWidth = 137,
    partyCastBarHeight = 10,
    partyCastBarTimer = false,
    showPartyCastBarIcon = true,
    partyCastbarIconXPos = 0,
    partyCastbarIconYPos = 0,
    partyCastbarShowBorder = true,
    partyCastbarShowText = true,

    --Pet Castbar
    petCastbar = false,
    petCastBarScale = 0.92,
    petCastBarIconScale = 1,
    petCastBarXPos = 0,
    petCastBarYPos = 0,
    petCastBarWidth = 137,
    petCastBarHeight = 10,
    showPetCastBarIcon = true,
    petCastBarTimer = false,
    petCastBarShowText = true,
    petCastBarShowBorder = true,

    --Castbar edge highlight
    castBarInterruptHighlighterStartTime = 0.8,
    castBarInterruptHighlighterEndTime = 0.6,
    castBarInterruptHighlighterDontInterruptRGB = {1,0,0},
    castBarInterruptHighlighterInterruptRGB = {0,1,0},
    castBarNoInterruptColor = {1, 0, 0.01568627543747425},
    castBarDelayedInterruptColor = {1, 0.4784314036369324, 0.9568628072738647},

    --Target castbar
    targetCastBarScale = 1,
    targetCastBarIconScale = 1,
    targetCastBarXPos = 0,
    targetCastBarYPos = 0,
    targetCastBarWidth = 150,
    targetCastBarHeight = 11,
    targetCastBarTimer = false,
    targetToTAdjustmentOffsetY = 0,
    targetCastBarShowText = true,
    targetCastBarShowBorder = true,

    --Focus castbar
    focusCastBarScale = 1,
    focusCastBarIconScale = 1,
    focusCastBarXPos = 0,
    focusCastBarYPos = 0,
    focusCastBarWidth = 150,
    focusCastBarHeight = 11,
    focusCastBarTimer = false,
    focusToTAdjustmentOffsetY = 0,
    focusCastBarShowText = true,
    focusCastBarShowBorder = true,

    legacyComboXPos = -44,
    legacyComboYPos = -9,
    legacyComboScale = 1,

    --Player castbar
    playerCastBarXPos = 0,
    playerCastBarYPos = 0,
    playerCastBarScale = 1,
    playerCastBarIconScale = 1,
    playerCastBarWidth = 195,
    playerCastBarHeight = 13,
    playerCastBarTimer = false,
    playerCastBarTimerAnchor = "LEFT",
    playerCastBarTimerRelativeAnchor = "RIGHT",
    playerCastBarTimerXPos = 3,
    playerCastBarTimerYPos = 2,
    playerCastBarTimerSize = 13,
    targetCastBarTimerAnchor = "LEFT",
    targetCastBarTimerRelativeAnchor = "RIGHT",
    targetCastBarTimerXPos = 3,
    targetCastBarTimerYPos = -1,
    targetCastBarTimerSize = 13,
    focusCastBarTimerAnchor = "LEFT",
    focusCastBarTimerRelativeAnchor = "RIGHT",
    focusCastBarTimerXPos = 3,
    focusCastBarTimerYPos = -1,
    focusCastBarTimerSize = 13,
    partyCastBarTimerAnchor = "LEFT",
    partyCastBarTimerRelativeAnchor = "RIGHT",
    partyCastBarTimerXPos = 5,
    partyCastBarTimerYPos = 0,
    partyCastBarTimerSize = 12,
    playerCastBarShowText = true,
    playerCastBarShowBorder = true,

    --Auras
    --playerAuraMaxBuffsPerRow = 10,
    --playerAuraMaxDebuffsPerRow = 10,
    customImportantAuraSorting = true,
    customLargeSmallAuraSorting = true,
    allowLargeAuraFirst = true,
    auraStackSize = 1,
    auraToggleIconTexture = 134430,
    enablePlayerBuffFiltering = true,
    enablePlayerDebuffFiltering = false,
    playerdeBuffFilterBlacklist = true,
    playerBuffFilterBlacklist = true,
    focusdeBuffFilterBlacklist = true,
    focusBuffFilterBlacklist = true,
    targetdeBuffFilterBlacklist = true,
    targetBuffFilterBlacklist = true,
    auraTypeGap = 4,
    playerAuraBuffScale = 1,
    playerAuraSpacingX = 3,
    playerAuraSpacingY = 0,
    playerAuraXOffset = 0,
    playerAuraYOffset = 0,
    maxBuffFrameBuffs = 32,
    maxDebuffFrameDebuffs = 16,
    printAuraSpellIds = false,
    showHiddenAurasIcon = true,
    PlayerAuraFrameBuffEnable = true,
    PlayerAuraFramedeBuffEnable = true,
    targetAndFocusAuraScale = 1,
    targetAndFocusAuraOffsetX = 0,
    targetAndFocusAuraOffsetY = 0,
    targetAndFocusHorizontalGap = 3,
    targetAndFocusVerticalGap = 4,
    targetAndFocusAurasPerRow = 6,
    targetAndFocusSmallAuraScale = 1,
    purgeTextureColorRGB = {0.3686274588108063,0.9803922176361084,1,1,},
    hiddenIconDirection = "BOTTOM",

    frameAurasXPos = 0,
    frameAurasYPos = 0,
    frameAuraScale = 0,
    maxAurasOnFrame = 0,
    frameAuraRowAmount = 0,
    frameAuraWidthGap = 0,
    frameAuraHeightGap = 0,

    playerAuraFiltering = false,
    displayDispelGlowAlways = false,
    overShieldsUnitFrames = true,
    overShieldsCompactUnitFrames = true,
    playerAuraGlows = true,
    playerAuraImportantGlow = true,

    --Target buffs
    targetAuraGlows = true,
    targetEnlargeAura = true,
    targetCompactAura = true,
    targetAndFocusArenaNamePartyOverride = true,

    maxTargetBuffs = 32,
    maxTargetDebuffs = 16,
    targetBuffEnable = true,
    targetBuffFilterAll = true,
    targetBuffFilterWatchList = false,
    targetBuffFilterLessMinite = false,
    targetBuffFilterPurgeable = false,
    targetImportantAuraGlow = true,
    targetBuffFilterOnlyMe = false,
    --Target debuffs
    targetdeBuffEnable = true,
    targetdeBuffFilterAll = false,
    targetdeBuffFilterBlizzard = false,
    targetdeBuffFilterWatchList = false,
    targetdeBuffFilterLessMinite = false,
    targetdeBuffFilterOnlyMe = false,
    targetdeBuffPandemicGlow = true,

    --Focus buffs
    focusAuraGlows = true,
    focusEnlargeAura = true,
    focusCompactAura = true,

    focusBuffEnable = true,
    focusBuffFilterAll = true,
    focusBuffFilterWatchList = false,
    focusBuffFilterLessMinite = false,
    focusBuffFilterOnlyMe = false,
    focusBuffFilterPurgeable = false,
    focusImportantAuraGlow = true,
    --Focus debuffs
    focusdeBuffEnable = true,
    focusdeBuffFilterAll = false,
    focusdeBuffFilterBlizzard = false,
    focusdeBuffFilterWatchList = false,
    focusdeBuffFilterLessMinite = false,
    focusdeBuffFilterOnlyMe = false,
    focusdeBuffPandemicGlow = true,

    PlayerAuraFrameBuffFilterWatchList = false,
    PlayerAuraFramedeBuffFilterWatchList = false,

    -- Interrupt icon
    castBarInterruptIconScale = 1,
    castBarInterruptIconXPos = 0,
    castBarInterruptIconYPos = 0,
    castBarInterruptIconAnchor = "RIGHT",
    castBarInterruptIconTarget = true,
    castBarInterruptIconFocus = true,
    castBarInterruptIconShowActiveOnly = false,
    castBarInterruptIconDisplayCD = true,

    castBarTargetTextOutsideXPos = 0,
    castBarTargetTextOutsideYPos = 0,
    castBarTargetTextOutsideSize = 10,
    castBarTargetTextOutsideAnchor = "BOTTOM",
    castBarTargetTextPlayerOutsideXPos = 0,
    castBarTargetTextPlayerOutsideYPos = 0,
    castBarTargetTextPlayerOutsideSize = 10,
    castBarTargetTextPlayerOutsideAnchor = "BOTTOM",
    interruptIconBorder = true,
    unitFrameBgTextureColor = {0,0,0,0.5},
    unitFrameFontColorRGB = {1,1,1,1},
    changeUnitFrameFontLevel = true,
    partyFrameFontColorRGB = {1,1,1,1},
    unitFrameValueFontColorRGB = {1,1,1,1},
    actionBarFontColorRGB = {1,1,1,1},
    actionBarRangeColor = false,
    snowfallKeypress = false,
    shortenKeybinds = false,
    fastLoot = false,
    questXpBarColor = {0.847, 0.51, 0.125, 1},
    healPredictionColor = {0, 1, 0, 1},
    healPredictionColorUnitFrames = true,
    healPredictionColorRaidFrames = true,
    hideHealPrediction = false,
    actionBarRangeOverlayColor = {1, 0, 0, 0.35},
    actionBarRangeIconColor = {0.59, 0.24, 0.22, 1},
    actionBarRangeUseOverlay = false,
    actionBarRangeDesaturate = false,
    interruptIconRangeColor = false,
    interruptIconRangeOwnSettings = false,
    interruptIconRangeOverlayColor = {1, 0, 0, 0.35},
    interruptIconRangeIconColor = {0.59, 0.24, 0.22, 1},
    interruptIconRangeUseOverlay = false,
    interruptIconRangeDesaturate = false,
    interruptIconRangeBorder = false,
    interruptIconCDText = false,
    interruptIconCDTextMilliseconds = true,
    interruptIconCDTextLowColor = {1, 0.1, 0.1, 1},
    interruptIconCDTextBaseColor = {1, 1, 0.1, 1},
    interruptIconCDTextHighColor = {1, 1, 1, 1},
    interruptIconCDTextLowThreshold = 6,
    interruptIconCDTextHighThreshold = 30,
    interruptIconCDTextSize = 1,
    interruptIconCDTextFontEnabled = false,
    interruptIconCDTextFontOutline = "OUTLINE",
    interruptIconCDTextFontShadow = false,
    changeActionBarCDFont = false,
    unitFrameFontShadow = true,
    unitFrameValueFontShadow = false,
    partyFrameFontShadow = true,
    actionBarFontShadow = false,
    actionBarCDFontShadow = true,
    useSlugFonts = false,
    cdFinishEffect = false,
    cdFinishEffectType = "pulse",
    cdFinishEffectMinDuration = 4,
    cdFinishEffectScale = 1,
    cdFinishEffectSpeed = 1,
    cdFinishEffectUseColor = false,
    cdFinishEffectColor = {1, 1, 1, 1},
    cdFinishEffectSolid = false,
    cdFinishEffectLongAlert = false,
    cdFinishEffectLongAlertMinutes = 5,
    actionBarStackTextColor = false,
    actionBarStackTextColorRGB = {1, 0.82, 0, 1},
    actionBarCDTextColor = false,
    actionBarCDTextBaseColor = {1, 1, 0.1, 1},
    actionBarCDTextLowColor = {1, 0.1, 0.1, 1},
    actionBarCDTextHighColor = {1, 1, 1, 1},
    actionBarCDTextLowThreshold = 6,
    actionBarCDTextHighThreshold = 30,
    actionBarCDTextMilliseconds = true,

    auraWhitelist = {
        ["example aura :3 (delete me)"] = {name = "Example Aura :3 (delete me)"}
    },
    auraBlacklist = {},

    partyFrameRangeAlpha = 0.55,
    partyFrameRangeAlphaSolidBackground = true,
    changePartyFrameRangeAlpha = true,
}
BBF.defaultSettings = defaultSettings

local version = GetBuildInfo()
if version and version:match("^5") then
    BBF.isMoP = true
    -- C_Timer.After(5, function()
    --     DEFAULT_CHAT_FRAME:AddMessage("|A:gmchat-icon-blizz:16:16|aBetter|cff00c0ffBlizz|rFrames has not been fully updated for MoP Classic yet. |cff32f795Please report bugs with BugSack & BugGrabber so I can fix.|r")
    -- end)
end

local function InitializeSavedVariables()
    BBF.exportDefaults = CopyTable(defaultSettings)
    if not BetterBlizzFramesDB then
        BetterBlizzFramesDB = {}
    end

    -- Check the stored version against the current addon version
    if not BetterBlizzFramesDB.version or BetterBlizzFramesDB.version ~= addonVersion then
        BetterBlizzFramesDB.version = addonVersion  -- Update the version number in the database
    end

    if BetterBlizzFramesDB.playerCastBarTimerCentered then
        BetterBlizzFramesDB.playerCastBarTimerAnchor = "BOTTOM"
        BetterBlizzFramesDB.playerCastBarTimerRelativeAnchor = "TOP"
        BetterBlizzFramesDB.playerCastBarTimerXPos = 0
        BetterBlizzFramesDB.playerCastBarTimerYPos = 6
    end
    BetterBlizzFramesDB.playerCastBarTimerCentered = nil

    if BetterBlizzFramesDB.arenaNames == nil then
        BetterBlizzFramesDB.arenaNames = (BetterBlizzFramesDB.targetAndFocusArenaNames or BetterBlizzFramesDB.partyArenaNames) and true or false
    end

    for key, defaultValue in pairs(defaultSettings) do
        if BetterBlizzFramesDB[key] == nil then
            BetterBlizzFramesDB[key] = defaultValue
        end
    end
end

local function FetchAndSaveValuesOnFirstLogin()
    -- Check if already saved the first login values
    if BetterBlizzFramesDB.hasSaved then
        return
    end

    BetterBlizzFramesDB.hasCheckedUi = true
    BetterBlizzFramesDB.hasNotOpenedSettings = true

    C_Timer.After(5, function()
        if not C_AddOns.IsAddOnLoaded("SkillCapped") then
            BBF.Print(L["Print_First_Run"], true)
        end
        BetterBlizzFramesDB.hasSaved = true
    end)
end

BBF.popupBuilders["BBF_COMBAT_WARNING"] = function()
    return {
        text = L["Popup_Combat_Warning"],
        buttons = {
            { text = L["Yes"] },
        },
    }
end

local function ResetBBF()
    BetterBlizzFramesDB = {}
    BBF.UseDefaultsUntilReload(BetterBlizzFramesDB)
    ReloadUI()
end

BBF.popupBuilders["CONFIRM_RESET_BETTERBLIZZFRAMESDB"] = function()
    return {
        text = L["Popup_Confirm_Reset"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    ResetBBF()
                end,
            },
            { text = L["No"] },
        },
    }
end

-- Update message
local function SendUpdateMessage()
    if sendUpdate then
        if not BetterBlizzFramesDB.scStart then
            if BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg then
                BetterBlizzFramesDB.skipUpdateMsg = nil
                return
            end
            -- new ver popup
        else
            BetterBlizzFramesDB.scStart = nil
        end
    end
end

local function NewsUpdateMessage()
    BBF.Print("news:", true)
    DEFAULT_CHAT_FRAME:AddMessage("|A:QuestNormal:16:16|a New Settings:")
    DEFAULT_CHAT_FRAME:AddMessage("   - Castbar Edge Highlighter now uses seconds instead of percentages.")
    DEFAULT_CHAT_FRAME:AddMessage("   - Added \"Hide Player Guide Flag\" setting.")

    DEFAULT_CHAT_FRAME:AddMessage("|A:Professions-Crafting-Orders-Icon:16:16|a Bugfixes:")
    DEFAULT_CHAT_FRAME:AddMessage("   Fixed Overshields for PlayerFrame/TargetFrame etc after Blizzard change.")
    DEFAULT_CHAT_FRAME:AddMessage("   A lot of behind the scenes Name logic changed. Should now work better and be happier with other addons.")

    DEFAULT_CHAT_FRAME:AddMessage("|A:GarrisonTroops-Health:16:16|a Patreon link: " .. BBF.PATREON_LINK)
end

-- added minimap hider and auto hider

local function CheckForUpdate()
    if not BetterBlizzFramesDB.hasSaved then
        BetterBlizzFramesDB.updates = addonUpdates
        return
    end
    if not BetterBlizzFramesDB.updates or BetterBlizzFramesDB.updates ~= addonUpdates then
        SendUpdateMessage()
        BetterBlizzFramesDB.updates = addonUpdates
    end
end

local function LoadingScreenDetector(_, event)
    if event == "PLAYER_ENTERING_WORLD" or event == "LOADING_SCREEN_ENABLED" then
        BetterBlizzFramesDB.wasOnLoadingScreen = true

        BBF.MinimapHider()

    elseif event == "LOADING_SCREEN_DISABLED" or event == "PLAYER_LEAVING_WORLD" then
        if BetterBlizzFramesDB.playerFrameOCD then
            BBF.FixStupidBlizzPTRShit()
        end

        BBF.MinimapHider()

        C_Timer.After(2, function()
            BBF.ChangeCastbarSizes()
            BetterBlizzFramesDB.wasOnLoadingScreen = false
        end)
    end
end
local LoadingScreenFrame = CreateFrame("Frame")
LoadingScreenFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
LoadingScreenFrame:RegisterEvent("PLAYER_LEAVING_WORLD")
LoadingScreenFrame:RegisterEvent("LOADING_SCREEN_ENABLED")
LoadingScreenFrame:RegisterEvent("LOADING_SCREEN_DISABLED")
LoadingScreenFrame:SetScript("OnEvent", LoadingScreenDetector)

-- Function to check combat and show popup if in combat
function BBF.checkCombatAndWarn()
    if InCombatLockdown() then
        if not BetterBlizzFramesDB.wasOnLoadingScreen then
            if IsActiveBattlefieldArena() then
                return true -- Player is in combat but don't show the popup during arena
            else
                BBF.ShowPopup("BBF_COMBAT_WARNING")
                return true -- Player is in combat and outside of arena, so show the pop-up
            end
        end
    end
    return false -- Player is not in combat
end

do
    local OPPOSITE_ANCHORS = {
        LEFT = "RIGHT",
        RIGHT = "LEFT",
        TOP = "BOTTOM",
        BOTTOM = "TOP",
        TOPLEFT = "BOTTOMRIGHT",
        TOPRIGHT = "BOTTOMLEFT",
        BOTTOMLEFT = "TOPRIGHT",
        BOTTOMRIGHT = "TOPLEFT",
    }

    function BBF.GetOppositeAnchor(anchor)
        return OPPOSITE_ANCHORS[anchor] or "CENTER"
    end
end

--------------------------------------
-- CLICKTHROUGH
--------------------------------------
local function SetShiftClickable(frame, shift)
    frame:SetMouseMotionEnabled(true)
    frame:SetMouseClickEnabled(shift)
end

local clickthroughDriver

local function UpdateClickthroughDriver(frames)
    if not clickthroughDriver then
        clickthroughDriver = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
        clickthroughDriver:SetAttribute("_onstate-clickthrough", [[
            if newstate == "nocombat" then return end
            local shift = newstate == "shift"
            for i = 1, self:GetAttribute("numframes") or 0 do
                local frame = self:GetFrameRef("frame" .. i)
                if frame and (shift or frame:IsMouseClickEnabled()) then
                    frame:EnableMouse(shift)
                end
            end
        ]])
        RegisterStateDriver(clickthroughDriver, "clickthrough", "[combat,mod:shift] shift; [combat] noshift; nocombat")
    end
    for i, frame in ipairs(frames) do
        clickthroughDriver:SetFrameRef("frame" .. i, frame)
    end
    clickthroughDriver:SetAttribute("numframes", #frames)
end

function BBF.ClickthroughFrames()
    if not InCombatLockdown() then
        local shift = IsShiftKeyDown()
        local db = BetterBlizzFramesDB
        local frames = {}

        if db.playerFrameClickthrough then
            tinsert(frames, PlayerFrame)
        end

        if db.targetFrameClickthrough then
            tinsert(frames, TargetFrame)
            tinsert(frames, TargetFrameToT)
        end

        if db.focusFrameClickthrough then
            tinsert(frames, FocusFrame)
            tinsert(frames, FocusFrameToT)
        end

        for _, frame in ipairs(frames) do
            SetShiftClickable(frame, shift)
        end

        if #frames > 0 or clickthroughDriver then
            UpdateClickthroughDriver(frames)
        end
    end
end

local ClickthroughFrames = CreateFrame("Frame")
ClickthroughFrames:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        local db = BetterBlizzFramesDB

        if db.playerFrameClickthrough then
            PlayerFrame:SetMouseClickEnabled(false)
        end

        if db.targetFrameClickthrough then
            TargetFrame:SetMouseClickEnabled(false)
            TargetFrameToT:SetMouseClickEnabled(false)
        end

        if db.focusFrameClickthrough then
            FocusFrame:SetMouseClickEnabled(false)
            FocusFrameToT:SetMouseClickEnabled(false)
        end

        return
    end
    BBF.ClickthroughFrames()
end)
ClickthroughFrames:RegisterEvent("MODIFIER_STATE_CHANGED")
ClickthroughFrames:RegisterEvent("PLAYER_REGEN_DISABLED")
ClickthroughFrames:RegisterEvent("PLAYER_REGEN_ENABLED")

local function HookClassComboPoints()
    -- local db = BetterBlizzFramesDB
    -- local hideLvl = db.hideLevelText
    -- local alwaysHideLvl = hideLvl and db.hideLevelTextAlways
    -- if db.moveResourceToTarget then
    --     if db.moveResourceToTargetRogue then SetupClassComboPoints(RogueComboPointBarFrame, (alwaysHideLvl and db.classicFrames and roguePositionsHiddenLvlClassic) or (db.classicFrames and roguePositionsClassic) or roguePositions, "ROGUE", 0.5, -44, -2, true) end
    --     if db.moveResourceToTargetDruid then SetupClassComboPoints(DruidComboPointBarFrame, druidPositions, "DRUID", 0.55, -53, -2, true) end
    --     if db.moveResourceToTargetWarlock then SetupClassComboPoints(WarlockPowerFrame, warlockPositions, "WARLOCK", 0.6, -56, 1) end
    --     if db.moveResourceToTargetMage then SetupClassComboPoints(MageArcaneChargesFrame, magePositions, "MAGE", 0.7, -61, -4) end
    --     if db.moveResourceToTargetMonk then SetupClassComboPoints(MonkHarmonyBarFrame, monkPositions, "MONK", 0.5, -44, -2, true) end
    --     if db.moveResourceToTargetEvoker then SetupClassComboPoints(EssencePlayerFrame, evokerPositions, "EVOKER", 0.65, -50, 0.5, true) end
    --     if db.moveResourceToTargetPaladin then SetupClassComboPoints(PaladinPowerBarFrame, paladinPositions, "PALADIN", 0.75, -61, -8, true) end
    --     if db.moveResourceToTargetDK then SetupClassComboPoints(RuneFrame, dkPositions, "DEATHKNIGHT", 0.7, -50.5, 0.5, true) end

    --     hookedResourceFrames = true
    -- end
end

local function ScaleClassResource()
    local playerClass = UnitClassBase("player")
    local key = "classResource" .. playerClass .. "Scale"
    local scale = BetterBlizzFramesDB[key] or 1.0

    local resourceFrames = {
        WARLOCK = ShardBarFrame,
        ROGUE = RogueComboPointBarFrame,
        DRUID = EclipseBarFrame,
        PALADIN = PaladinPowerBar,
        DEATHKNIGHT = RuneFrame,
        PRIEST = PriestBarFrame,
        MONK = MonkHarmonyBar,
        --EVOKER = EssencePlayerFrame,
        --MAGE = MageArcaneChargesFrame,
    }

    for _, frame in pairs(resourceFrames) do
        if frame then
            frame:SetScale(scale)
        end
    end

end


function BBF.UpdateClassComboPoints()
    HookClassComboPoints()
    ScaleClassResource()
end



function BBF.PlayerElite(mode)
    local playerElite = PlayerFrameTexture
    local bigHealthbars = BetterBlizzFramesDB["biggerHealthbars"] and not BetterBlizzFramesDB.biggerHealthbarsNoPlayer
    local hideMana = BetterBlizzFramesDB.hidePlayerManabar

    -- Set Elite style according to value
    playerElite:SetDesaturated(false)
    if not BetterBlizzFramesDB.playerEliteFrame then
        if BBF.eliteToggled then
            if bigHealthbars then
                if hideMana then
                    playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-Big-NoMana.png")
                else
                    playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\UI-TargetingFrame.png")
                end
                playerElite:SetTexCoord(1, .09375, 0, .78125)
            else
                if hideMana then
                    playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-NoMana.png")
                else
                    playerElite:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame")
                end
                playerElite:SetTexCoord(1, .09375, 0, .78125)
            end
            BBF.eliteToggled = nil
        end
        BBF.RefreshSelfEliteTargets()
        return
    end
    playerElite:SetSize(232, 100)
    playerElite:SetPoint("CENTER", PlayerFrame, "CENTER", -17, -3.5)
    if mode == 1 then -- Rare (Silver)
        if bigHealthbars then
            if hideMana then
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-Rare-Big-NoMana.png")
            else
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\UI-TargetingFrame-Rare.png")
            end
            playerElite:SetTexCoord(1, .09375, 0, .78125)
            playerElite:SetDesaturated(true)
        else
            if hideMana then
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-Rare-NoMana.png")
            else
                playerElite:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Rare")
            end
            playerElite:SetTexCoord(1, .09375, 0, .78125)
            playerElite:SetDesaturated(true)
        end
    elseif mode == 2 then -- Boss (Gold Winged)
        if bigHealthbars then
            if hideMana then
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-Elite-Big-NoMana.png")
            else
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\UI-TargetingFrame-Elite.png")
            end
            playerElite:SetTexCoord(1, .09375, 0, .78125)
        else
            if hideMana then
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-Elite-NoMana.png")
            else
                playerElite:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Elite")
            end
            playerElite:SetTexCoord(1, .09375, 0, .78125)
        end
    elseif mode == 3 then -- Boss (Silver Winged)
        if bigHealthbars then
            if hideMana then
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-Rare-Elite-Big-NoMana.png")
            else
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\UI-TargetingFrame-Rare-Elite.png")
            end
            playerElite:SetTexCoord(1, .09375, 0, .78125)
            playerElite:SetDesaturated(true)
        else
            if hideMana then
                playerElite:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\NoManas\\UI-TargetingFrame-Rare-Elite-NoMana.png")
            else
                playerElite:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Elite")
            end
            playerElite:SetTexCoord(1, .09375, 0, .78125)
            playerElite:SetDesaturated(true)
        end
    end
    BBF.eliteToggled = true
    BBF.RefreshSelfEliteTargets()
end

local selfEliteClassifications = { "rare", "elite", "rareelite" }
local selfEliteTextures = {
    rare = "Interface\\TargetingFrame\\UI-TargetingFrame-Rare",
    elite = "Interface\\TargetingFrame\\UI-TargetingFrame-Elite",
    rareelite = "Interface\\TargetingFrame\\UI-TargetingFrame-Rare-Elite",
}

local dragonClassifications = { rare = true, elite = true, rareelite = true, worldboss = true }

function BBF.GetSelfEliteClassification(unit)
    if not BetterBlizzFramesDB.playerEliteFrame or BetterBlizzFramesDB.hideRareDragonTexture or not unit or not UnitIsUnit(unit, "player") then return end
    return selfEliteClassifications[BetterBlizzFramesDB.playerEliteFrameMode or 1]
end

function BBF.GetUnitClassification(unit)
    local classification = BBF.GetSelfEliteClassification(unit) or UnitClassification(unit)
    if BetterBlizzFramesDB.hideRareDragonTexture and dragonClassifications[classification] then
        return "normal"
    end
    return classification
end

local function HideDragonCheckClassification(self, forceNormalTexture)
    if forceNormalTexture or not BetterBlizzFramesDB.hideRareDragonTexture then return end
    if not self.unit or not dragonClassifications[UnitClassification(self.unit)] then return end
    self.borderTexture:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame")
    local threat = self.threatIndicator
    if threat then
        threat:SetTexCoord(0, 0.9453125, 0, 0.181640625)
        threat:SetSize(242, 93)
        threat:SetPoint("TOPLEFT", self, "TOPLEFT", self.threatAnchorX or -24, self.threatAnchorY or 0)
    end
end

local function SelfEliteCheckClassification(self)
    local texture = self and self.borderTexture
    if not texture then return end
    local classification = BBF.GetSelfEliteClassification(self.unit)
    if classification then
        texture:SetTexture(selfEliteTextures[classification])
        texture:SetDesaturated(PlayerFrameTexture:IsDesaturated())
        texture.bbfSelfElite = true
    elseif texture.bbfSelfElite then
        texture.bbfSelfElite = nil
        texture:SetDesaturated(BBF.DarkModeUnitFramesOn())
    end
end

local eliteOverlayClassifications = { elite = true, worldboss = true, rareelite = true }

function BBF.UpdateClassicEliteOverlay(frame, forceNormalTexture)
    if not frame or (frame ~= TargetFrame and frame ~= FocusFrame) then return end
    local texture = frame.borderTexture
    if not texture then return end
    local classification = not forceNormalTexture and frame.unit and UnitExists(frame.unit) and UnitClassification(frame.unit)
    local overlay = frame.bbfEliteOverlay
    if not (BBF.DarkModeUnitFramesOn() and not BetterBlizzFramesDB.hideRareDragonTexture and eliteOverlayClassifications[classification] and not BBF.GetSelfEliteClassification(frame.unit)) then
        if overlay then overlay:Hide() end
        return
    end
    if not overlay then
        overlay = texture:GetParent():CreateTexture(nil, "OVERLAY")
        overlay:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\eliteOverlayClassic.png")
        overlay:SetAllPoints(texture)
        frame.bbfEliteOverlay = overlay
    end
    local layer, subLevel = texture:GetDrawLayer()
    overlay:SetDrawLayer(layer, math.min((subLevel or 0) + 1, 7))
    overlay:SetTexCoord(texture:GetTexCoord())
    if classification == "rareelite" then
        overlay:SetDesaturated(true)
        overlay:SetVertexColor(1, 1, 1, 1)
    else
        overlay:SetDesaturated(false)
        overlay:SetVertexColor(1, 0.816, 0.251, 1)
    end
    overlay:Show()
end

local function EliteOverlayCheckClassification(self, forceNormalTexture)
    HideDragonCheckClassification(self, forceNormalTexture)
    SelfEliteCheckClassification(self)
    BBF.UpdateClassicEliteOverlay(self, forceNormalTexture)
end

if TargetFrame_CheckClassification then
    hooksecurefunc("TargetFrame_CheckClassification", EliteOverlayCheckClassification)
else
    hooksecurefunc(TargetFrame, "CheckClassification", EliteOverlayCheckClassification)
    if FocusFrame then
        hooksecurefunc(FocusFrame, "CheckClassification", EliteOverlayCheckClassification)
    end
end

function BBF.RefreshTargetClassification()
    if InCombatLockdown() then return end
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        if frame and frame.unit and UnitExists(frame.unit) then
            if TargetFrame_CheckClassification then
                TargetFrame_CheckClassification(frame)
            else
                frame:CheckClassification()
            end
        end
    end
end

function BBF.RefreshSelfEliteTargets()
    if InCombatLockdown() then return end
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        if frame and frame.unit and UnitIsUnit(frame.unit, "player") then
            if TargetFrame_CheckClassification then
                TargetFrame_CheckClassification(frame)
            else
                frame:CheckClassification()
            end
        end
    end
end


function BBF.ScaleUnitFrames()
    local db = BetterBlizzFramesDB
    if not BBF.isMoP and not BBF.isTBC and not BBF.isEra then
        PlayerFrame:SetScale(db.playerFrameScale)
        TargetFrame:SetScale(db.targetFrameScale)
        FocusFrame:SetScale(db.focusFrameScale)
    end
end

function BBF.ChangeTotemFrameScale()
    if BetterBlizzFramesDB.totemFrameScale and TotemFrame then
        TotemFrame:SetScale(BetterBlizzFramesDB.totemFrameScale)
    end
end

-- Warlock Alternate Power Clickthrough
local function DisableClickForWarlockPowerFrame()
    if WarlockPowerFrame then
        WarlockPowerFrame:SetMouseClickEnabled(false)
    end
end

-- Rogue Alternate Power Clickthrough
local function DisableClickForRogueComboPointBarFrame()
    if RogueComboPointBarFrame then
        RogueComboPointBarFrame:SetMouseClickEnabled(false)
    end
end

-- Druid Alternate Power Clickthrough
local function DisableClickForDruidComboPointBarFrame()
    if DruidComboPointBarFrame then
        DruidComboPointBarFrame:SetMouseClickEnabled(false)
    end
end

-- Paladin Alternate Power Clickthrough
local function DisableClickForPaladinPowerBarFrame()
    if PaladinPowerBarFrame then
        PaladinPowerBarFrame:SetMouseClickEnabled(false)
    end
end

-- Death Knight Alternate Power Clickthrough
local function DisableClickForRuneFrame()
    if RuneFrame then
        RuneFrame:SetMouseClickEnabled(false)
    end
end

-- Evoker Alternate Power Clickthrough
local function DisableClickForEssencePlayerFrame()
    if EssencePlayerFrame then
        EssencePlayerFrame:SetMouseClickEnabled(false)
    end
end

local function DisableClickForClassSpecificFrame()
    if not cataReady then return end
    local playerClass = UnitClassBase("player")
    if playerClass == "WARLOCK" and WarlockPowerFrame then
        hooksecurefunc(WarlockPowerBar, "UpdatePower", DisableClickForWarlockPowerFrame)
    elseif playerClass == "ROGUE" and RogueComboPointBarFrame then
        hooksecurefunc(RogueComboPointBarFrame, "UpdatePower", DisableClickForRogueComboPointBarFrame)
    elseif playerClass == "DRUID" and DruidComboPointBarFrame then
        hooksecurefunc(DruidComboPointBarFrame, "UpdatePower", DisableClickForDruidComboPointBarFrame)
    elseif playerClass == "PALADIN" and PaladinPowerBarFrame then
        hooksecurefunc(PaladinPowerBar, "UpdatePower", DisableClickForPaladinPowerBarFrame)
    elseif playerClass == "DEATHKNIGHT" and RuneFrame then
        hooksecurefunc(RuneFrame, "UpdateRunes", DisableClickForRuneFrame)
    elseif playerClass == "EVOKER" and EssencePlayerFrame then
        hooksecurefunc(EssencePlayerFrame, "UpdatePower", DisableClickForEssencePlayerFrame)
    end
end

local resourceFrames = {
    WARLOCK = ShardBarFrame,
    ROGUE = RogueComboPointBarFrame,
    DRUID = EclipseBarFrame,
    PALADIN = PaladinPowerBar,
    DEATHKNIGHT = RuneFrame,
    PRIEST = PriestBarFrame,
    MONK = MonkHarmonyBar,
    --EVOKER = EssencePlayerFrame,
    --MAGE = MageArcaneChargesFrame,
}

local function DisableClickForResourceFrame(frame)
    if BBF.MovingResource then return end
    frame:SetMouseClickEnabled(false)
end


local function CheckForResourceConflicts()
    -- local db = BetterBlizzFramesDB
    -- local conflicts = {
    --     ROGUE = db.moveResourceToTargetRogue,
    --     DRUID = db.moveResourceToTargetDruid,
    --     WARLOCK = db.moveResourceToTargetWarlock,
    --     MAGE = db.moveResourceToTargetMage,
    --     MONK = db.moveResourceToTargetMonk,
    --     EVOKER = db.moveResourceToTargetEvoker,
    --     PALADIN = db.moveResourceToTargetPaladin,
    --     DEATHKNIGHT = db.moveResourceToTargetDK,
    -- }

    -- local _, class = UnitClass("player")
    -- if db.moveResourceToTarget and conflicts[class] then
    --     BBF.Print("Disable \"Move Resource to TargetFrame\" for this class in order to move Resource normally.")
    --     return true
    -- end
    return false
end
function BBF.SetResourcePosition()
    if CheckForResourceConflicts() then return end

    local class = UnitClassBase("player")
    if not BetterBlizzFramesDB["moveResource" .. class] then return end
    local frame = resourceFrames[class]
    if not frame then return end

    if not BetterBlizzFramesDB.moveResourceStackPos then
        BetterBlizzFramesDB.moveResourceStackPos = {}
    end

    local pos = BetterBlizzFramesDB.moveResourceStackPos[class]
    if pos then
        if not frame.ogPoint then
            local point, relativeTo, relativePoint, xOfs, yOfs = frame:GetPoint()
            frame.ogPoint = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, xOfs = xOfs, yOfs = yOfs }
        end

        frame:ClearAllPoints()
        frame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.xOfs, pos.yOfs)

        hooksecurefunc(frame, "SetPoint", function(self)
            if self.changing then return end
            self.changing = true
            local pos = BetterBlizzFramesDB.moveResourceStackPos[class]
            if pos then
                self:ClearAllPoints()
                self:SetPoint(pos.point, UIParent, pos.relativePoint, pos.xOfs, pos.yOfs)
            else
                self:ClearAllPoints()
                self:SetPoint(frame.ogPoint.point, frame.ogPoint.relativeTo, frame.ogPoint.relativePoint, frame.ogPoint.xOfs, frame.ogPoint.yOfs)
            end
            self.changing = false
        end)
    end
end
function BBF.ResetResourcePosition()
    local class = UnitClassBase("player")
    local frame = resourceFrames[class]
    if not frame or not frame.ogPoint then return end

    -- Reset frame to its original position
    frame:ClearAllPoints()
    frame:SetPoint(frame.ogPoint.point, frame.ogPoint.relativeTo, frame.ogPoint.relativePoint, frame.ogPoint.xOfs, frame.ogPoint.yOfs)
end
function BBF.EnableResourceMovement()
    if CheckForResourceConflicts() then return end

    local class = UnitClassBase("player")
    local frame = resourceFrames[class]
    if not frame then return end

    if BBF.MovingResource then return end

    -- Make the frame draggable
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    frame:SetMouseClickEnabled(true)

    if class == "MONK" then
        for i = 1, 5 do
            local orb = frame["lightEnergy"..i]
            if orb then
                orb:SetScript("OnMouseDown", function(self, button)
                    if button == "LeftButton" and IsControlKeyDown() then
                        frame:StartMoving()
                    end
                end)

                orb:SetScript("OnMouseUp", function(self)
                    frame:StopMovingOrSizing()

                    -- Ensure the database exists
                    if not BetterBlizzFramesDB.moveResourceStackPos then
                        BetterBlizzFramesDB.moveResourceStackPos = {}
                    end

                    -- Save class-specific position
                    local point, _, relativePoint, xOfs, yOfs = frame:GetPoint()
                    BetterBlizzFramesDB.moveResourceStackPos[class] = {
                        point = point,
                        relativePoint = relativePoint,
                        xOfs = xOfs,
                        yOfs = yOfs
                    }
                end)
            end
        end
    end

    frame:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" and IsControlKeyDown() then
            self:StartMoving()
        end
    end)

    frame:SetScript("OnMouseUp", function(self)
        self:StopMovingOrSizing()

        -- Ensure the database exists
        if not BetterBlizzFramesDB.moveResourceStackPos then
            BetterBlizzFramesDB.moveResourceStackPos = {}
        end

        -- Save class-specific position
        local point, _, relativePoint, xOfs, yOfs = self:GetPoint()
        BetterBlizzFramesDB.moveResourceStackPos[class] = {
            point = point,
            relativePoint = relativePoint,
            xOfs = xOfs,
            yOfs = yOfs
        }
    end)
    BBF.MovingResource = true
end

function BBF.RemoveAddonCategories()
    if not BetterBlizzFramesDB.removeAddonListCategories then return end
    if BBF.RemovedAddonCategories then return end
    if AddonList.BetterBlizzHook then return end
    if not AddonList.SearchBox then return end

    local function RemoveColorCodes(str)
        return (str:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""));
    end

    local function SortByTitle(a, b)
        local aTitle = RemoveColorCodes(select(2, C_AddOns.GetAddOnInfo(a.addonIndex)) or ""):lower();
        local bTitle = RemoveColorCodes(select(2, C_AddOns.GetAddOnInfo(b.addonIndex)) or ""):lower();
        return aTitle < bTitle;
    end

    local function GetAddonCharacter()
        local dropdown = AddonList.Dropdown
        if dropdown and dropdown.CollectSelectionData then
            local _, _, selections = dropdown:CollectSelectionData()
            local selected = selections and selections[1]
            local data = selected and selected.GetData and selected:GetData()
            if data == "All" then return nil end
            if type(data) == "string" then return data end
        end
        return UnitGUID("player")
    end

    local function RemoveAddonCategories()
        local dataProvider = CreateTreeDataProvider();
        local filterText = AddonList.SearchBox:GetText():lower();
        local character = GetAddonCharacter();

        local enabledGroups = {};
        local disabledGroups = {};
        local groupChildren = {};

        for i = 1, C_AddOns.GetNumAddOns() do
            local name, title = C_AddOns.GetAddOnInfo(i);
            local group = C_AddOns.GetAddOnMetadata(i, "Group") or name;
            local groupClean = RemoveColorCodes(group):lower();
            local titleClean = RemoveColorCodes(title or name):lower();

            local match = #filterText == 0 or titleClean:find(filterText, 1, true) or groupClean:find(filterText, 1, true);
            if match then
                local enabledState = C_AddOns.GetAddOnEnableState(i, character);
                local loadable, reason = C_AddOns.IsAddOnLoadable(i, character);
                local isEnabled = enabledState > Enum.AddOnEnableState.None;
                local treatAsDisabled = not isEnabled or reason == "DEP_DISABLED";

                local entry = { addonIndex = i, disabled = treatAsDisabled };
                local targetGroup = treatAsDisabled and disabledGroups or enabledGroups;

                if name == group then
                    targetGroup[group] = entry; -- this is the parent
                else
                    if BetterBlizzFramesDB.removeAddonListCategoriesHideDependancies and treatAsDisabled then
                        -- Ungroup this dependency addon and put it directly in the disabled list.
                        disabledGroups[name] = entry;
                    else
                        groupChildren[group] = groupChildren[group] or {};
                        table.insert(groupChildren[group], entry);
                    end
                end
            end
        end

        for group, children in pairs(groupChildren) do
            if not enabledGroups[group] and not disabledGroups[group] then
                for _, child in ipairs(children) do
                    local childName = C_AddOns.GetAddOnInfo(child.addonIndex);
                    local targetGroup = child.disabled and disabledGroups or enabledGroups;
                    targetGroup[childName] = child;
                end
                groupChildren[group] = nil;
            end
        end

        local function InsertSortedGroups(groupTable)
            local sortedGroups = {};
            for groupName in pairs(groupTable) do
                table.insert(sortedGroups, groupName);
            end
            table.sort(sortedGroups, function(a, b)
                return SortByTitle(groupTable[a], groupTable[b]);
            end);

            for _, groupName in ipairs(sortedGroups) do
                local parent = groupTable[groupName];
                local parentNode = dataProvider:Insert(parent);
                local children = groupChildren[groupName];
                if children then
                    table.sort(children, SortByTitle);
                    for _, child in ipairs(children) do
                        parentNode:Insert(child);
                    end
                end
            end
        end

        InsertSortedGroups(enabledGroups);
        InsertSortedGroups(disabledGroups);

        AddonList.ScrollBox:SetDataProvider(dataProvider, ScrollBoxConstants.RetainScrollPosition);
        AddonList.ScrollBox:Show();
    end

    -- Hooks
    AddonList.SearchBox:HookScript("OnTextChanged", RemoveAddonCategories)
    hooksecurefunc("AddonList_Update", RemoveAddonCategories)
    AddonList:HookScript("OnShow", function()
        AddonList.ScrollBox:Hide()
        C_Timer.After(0, RemoveAddonCategories)
    end)

    AddonList.ForceLoad:SetSize(19,19)
    AddonList.ForceLoad:SetPoint("TOP", AddonList, "TOP", -95, -24)

    for i, region in ipairs({AddonList.ForceLoad:GetRegions()}) do
        if region:GetObjectType() == "FontString" and region:GetText() == ADDON_FORCE_LOAD then
            region:ClearAllPoints()
            region:SetPoint("LEFT", AddonList.ForceLoad, "RIGHT", 5, 0)
            break
        end
    end

    local custom = CreateFrame("CheckButton", nil, AddonList, "MinimalCheckboxTemplate")
    custom:SetPoint("TOPLEFT", AddonList.ForceLoad, "BOTTOMLEFT", 0, 2)
    custom.Text = custom:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    custom.Text:SetPoint("LEFT", custom, "RIGHT", 5, 0)
    custom.Text:SetText(L["Label_Hide_Unloaded_Dependency_Addons"])
    custom:SetSize(19,19)

    custom:SetScript("OnEnter", function(self)
        GameTooltip:ClearLines()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Label_Hide_Unloaded_Dependency_Addons"], 1, 1, 1, 1, true)
        GameTooltip:AddLine(L["Tooltip_Hide_Unloaded_Dependency_Addons_Desc"], nil, nil, nil, true)
        GameTooltip:Show()
    end)
    custom:SetScript("OnLeave", function(self)
        GameTooltip:ClearLines()
        GameTooltip:Hide()
    end)

    custom:SetChecked(BetterBlizzFramesDB.removeAddonListCategoriesHideDependancies or false)

    custom:SetScript("OnClick", function(self)
        local checked = self:GetChecked()
        BetterBlizzFramesDB.removeAddonListCategoriesHideDependancies = checked or nil
        RemoveAddonCategories()
    end)

    AddonList.BetterBlizzHook = true
    BBF.RemovedAddonCategories = true
end

function BBF.ZoomDefaultActionbarIcons(enableZoom)
    if not BetterBlizzFramesDB.zoomActionBarIcons and enableZoom ~= false then return end
    if BetterBlizzFramesDB.zoomActionBarIcons then
        enableZoom = true
    end
    local function zoom(icon)
        if icon and icon.SetTexCoord then
            if enableZoom then
                icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            else
                icon:SetTexCoord(0, 1, 0, 1)
            end
        end
    end
    
    local function zoomButtons(prefix, count)
        for i = 1, count do
            local btn = _G[prefix .. i]
            if btn then
                zoom(btn.Icon or btn.icon or _G[prefix .. i .. "Icon"])
            end
        end
    end
    
    zoomButtons("ActionButton", 12)
    zoomButtons("MultiBarBottomLeftButton", 12)
    zoomButtons("MultiBarBottomRightButton", 12)
    zoomButtons("MultiBarRightButton", 12)
    zoomButtons("MultiBarLeftButton", 12)
    zoomButtons("MultiBar5Button", 12)
    zoomButtons("MultiBar6Button", 12)
    zoomButtons("MultiBar7Button", 12)
    zoomButtons("PetActionButton", 10)
    zoomButtons("StanceButton", 12)
    zoomButtons("PossessButton", 2)
    
    if ExtraActionButton1 and ExtraActionButton1.icon then
        zoom(ExtraActionButton1.icon)
    end
    if ZoneAbilityFrame and ZoneAbilityFrame.SpellButton and ZoneAbilityFrame.SpellButton.Icon then
        zoom(ZoneAbilityFrame.SpellButton.Icon)
    end
end

function BBF.ActionBarIconZoom()
    --local texCoords = BetterBlizzFramesDB.playerFrameOCDZoom and {0.06, 0.94, 0.06, 0.94} or {0, 1, 0, 1}
    local texCoords = (BetterBlizzFramesDB.playerFrameOCD and BetterBlizzFramesDB.playerFrameOCDZoom) and {0.04, 0.98, 0.04, 0.95} or {0, 1, 0, 1}
    local function applyTexCoord(frame)
        if frame and frame.SetTexCoord then
            frame:SetTexCoord(unpack(texCoords))
        end
    end
    for i = 1, 12 do
        local icons = {
            _G["ActionButton" .. i .. "Icon"],
            _G["MultiBarBottomLeftButton" .. i .. "Icon"],
            _G["MultiBarBottomRightButton" .. i .. "Icon"],
            _G["MultiBarRightButton" .. i .. "Icon"],
            _G["MultiBarLeftButton" .. i .. "Icon"],
            _G["MultiBar5Button" .. i .. "Icon"],
            _G["MultiBar6Button" .. i .. "Icon"],
            _G["MultiBar7Button" .. i .. "Icon"],
            _G["PetActionButton" .. i .. "Icon"],
            _G["StanceButton" .. i .. "Icon"]
        }
        for _, icon in ipairs(icons) do
            applyTexCoord(icon)
        end
    end
end


function BBF.MoveToTFrames()
    if not InCombatLockdown() then
        local xVal = (BBF.isTBC or BBF.isEra) and 17 or 35
        local yVal = (BBF.isTBC or BBF.isEra) and 15 or 10
        TargetFrameToT:ClearAllPoints()
        if BetterBlizzFramesDB.targetToTAnchor == "BOTTOMRIGHT" then
            --TargetFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.targetToTAnchor),TargetFrame,BetterBlizzFramesDB.targetToTAnchor,BetterBlizzFramesDB.targetToTXPos - 108,BetterBlizzFramesDB.targetToTYPos + 10)
            TargetFrameToT:SetPoint(BetterBlizzFramesDB.targetToTAnchor,TargetFrame,BetterBlizzFramesDB.targetToTAnchor,BetterBlizzFramesDB.targetToTXPos - xVal,BetterBlizzFramesDB.targetToTYPos - yVal)
        else
            TargetFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.targetToTAnchor),TargetFrame,BetterBlizzFramesDB.targetToTAnchor,BetterBlizzFramesDB.targetToTXPos,BetterBlizzFramesDB.targetToTYPos)
        end
        TargetFrameToT:SetScale(BetterBlizzFramesDB.targetToTScale)
        --TargetFrameToT.SetPoint=function()end

        FocusFrameToT:ClearAllPoints()
        if BetterBlizzFramesDB.focusToTAnchor == "BOTTOMRIGHT" then
            --FocusFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.focusToTAnchor),FocusFrame,BetterBlizzFramesDB.focusToTAnchor,BetterBlizzFramesDB.focusToTXPos - 108,BetterBlizzFramesDB.focusToTYPos + 10)
            FocusFrameToT:SetPoint(BetterBlizzFramesDB.focusToTAnchor,FocusFrame,BetterBlizzFramesDB.focusToTAnchor,BetterBlizzFramesDB.focusToTXPos - xVal,BetterBlizzFramesDB.focusToTYPos - yVal)
        else
            FocusFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.focusToTAnchor),FocusFrame,BetterBlizzFramesDB.focusToTAnchor,BetterBlizzFramesDB.focusToTXPos,BetterBlizzFramesDB.focusToTYPos)
        end
        FocusFrameToT:SetScale(BetterBlizzFramesDB.focusToTScale)
        BBF.UpdateToTStrata()
        --FocusFrameToT.SetPoint=function()end
    else
        C_Timer.After(1.5, function()
            BBF.MoveToTFrames()
        end)
    end
end


local legacyComboPowerTypes = {
    MONK = Enum.PowerType.Chi,
    PALADIN = Enum.PowerType.HolyPower,
    MAGE = Enum.PowerType.ArcaneCharges,
    WARLOCK = Enum.PowerType.SoulShards,
    DEATHKNIGHT = Enum.PowerType.Runes,
    EVOKER = Enum.PowerType.Essence,
}

local function GetLegacyComboStartIndex()
    local class = UnitClassBase("player")
    local classKey = class:sub(1, 1):upper() .. class:sub(2):lower()

    if BetterBlizzFramesDB["ignore" .. classKey .. "LegacyCombos"] then return nil end

    if class == "MONK" or class == "DEATHKNIGHT" or class == "EVOKER" then
        return 1
    end
    if class == "MAGE" then return 2 end
    return 2
end

function BBF.ClassColorLegacyCombos()
    if not BBP.isMoP then return end
    if not (BetterBlizzFramesDB.enableLegacyComboPointsMulticlass and BetterBlizzFramesDB.legacyMulticlassComboClassColor) then return end
    if not ComboFrame or not ComboFrame.ComboPoints then return end

    local startIndex = GetLegacyComboStartIndex()
    if not startIndex then return end

    local class = UnitClassBase("player")
    local powerType = legacyComboPowerTypes[class]
    if not powerType then return end

    local frame = ComboFrame
    local comboIndex = startIndex
    local maxPoints = UnitPowerMax("player", powerType)

    local baseConfig = {
        texture = "AncientMana",
        texCoord = {0, 1, 0, 1},
        size = {14, 14},
        pointOffset = {-1, 1.5},
        color = {1, 1, 1}, -- Monk green
    }

    local classOverrides = {
        WARLOCK  = { color = {1, 0.388, 0.898} },
        PALADIN  = { color = {1, 0.961, 0} },
        MONK = { color = {0.341, 1, 0.612}},
        DEATHKNIGHT = {
            specs = {
                [251] = { color = {0.2, 0.8, 1} },   -- Frost
                [250] = { -- Blood
                color = {1, 0, 0.11},
                desaturated = true
                },
                [252] = { -- Unholy
                    color = {0.22, 1, 0.27},
                },
            }
        }
    }

    local specID = C_SpecializationInfo.GetSpecialization() and C_SpecializationInfo.GetSpecializationInfo(C_SpecializationInfo.GetSpecialization())
    local config = {}

    local classConfig = classOverrides[class]
    if classConfig then
        if classConfig.specs and specID and classConfig.specs[specID] then
            config = classConfig.specs[specID]
        else
            config = classConfig
        end
    end

    setmetatable(config, { __index = baseConfig })

    if class == "DEATHKNIGHT" then
        local f = CreateFrame("Frame")
        f:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
        f:SetScript("OnEvent", function(_, _, unit)
            if unit == "player" then
                BBF.ClassColorLegacyCombos()
            end
        end)
    end

    for i = 1, maxPoints do
        local point = frame.ComboPoints[comboIndex]
        if point then
            point.Highlight:SetAtlas(config.texture)
            point.Highlight:SetTexCoord(unpack(config.texCoord))
            point.Highlight:SetSize(unpack(config.size))
            point.Highlight:SetPoint("TOPLEFT", point, "TOPLEFT", unpack(config.pointOffset))
            point.Highlight:SetVertexColor(unpack(config.color))
        end
        comboIndex = comboIndex + 1
    end
end



function BBF.GenericLegacyComboSupport()
    if not BetterBlizzFramesDB.enableLegacyComboPointsMulticlass then return end
    if C_CVar.GetCVar("comboPointLocation") ~= "1" then return end
    if not ComboFrame or not ComboFrame.ComboPoints then return end
    local class = UnitClassBase("player")
    local supported = {
        MONK = true, DEATHKNIGHT = true, EVOKER = true,
        WARLOCK = true, PALADIN = true, MAGE = true,
    }
    if not supported[class] then return end

    local enabled = GetLegacyComboStartIndex()
    if not enabled then return end

    local lastComboPoints = 0

    local function ComboPointShineFadeIn(frame)
        local fadeInfo = {
            mode = "IN",
            timeToFade = COMBOFRAME_SHINE_FADE_IN,
            finishedFunc = ComboPointShineFadeOut,
            finishedArg1 = frame,
        }
        BBF.UIFrameFade(frame, fadeInfo)
    end

    local function ComboPointShineFadeOut(frame)
        BBF.UIFrameFadeOut(frame, COMBOFRAME_SHINE_FADE_OUT)
    end

    local showAlways = BetterBlizzFramesDB.alwaysShowLegacyComboPoints

    local arcaneChargeInstanceID
    local cachedArcaneCharges = 0
    local ARCANE_BLAST_SPELL_ID = 36032

    local returnEarly
    if class == "MAGE" then
        local function ScanInitialAuras()
            for i = 1, 40 do
                local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HARMFUL")
                if not aura then break end
                if aura.spellId == ARCANE_BLAST_SPELL_ID then
                    arcaneChargeInstanceID = aura.auraInstanceID
                    cachedArcaneCharges = aura.applications or 0
                    break
                end
            end
        end

        ScanInitialAuras()


        local frame = CreateFrame("Frame")
        local ARCANE_SPEC_ID = 62
        local function IsArcaneSpec()
            if BBF.isMoP then
                local specID = C_SpecializationInfo.GetSpecialization()
                return specID and C_SpecializationInfo.GetSpecializationInfo(specID) == ARCANE_SPEC_ID
            else
                if class == "MAGE" then
                    local spec1, _, _, _, pointsSpent1 = GetTalentTabInfo(1)
                    local spec2, _, _, _, pointsSpent2 = GetTalentTabInfo(2)
                    local spec3, _, _, _, pointsSpent3 = GetTalentTabInfo(3)
                    return pointsSpent1 > pointsSpent2 and pointsSpent1 > pointsSpent3
                end
                return false
            end
        end

        local function UpdateMageComboTracking()
            local isArcane = IsArcaneSpec()
            if isArcane then
                frame:RegisterUnitEvent("UNIT_AURA", "player")
                ScanInitialAuras()
                returnEarly = false
            else
                frame:UnregisterEvent("UNIT_AURA")
                ComboFrame:Hide()
                arcaneChargeInstanceID = nil
                cachedArcaneCharges = 0
                returnEarly = true
            end
        end

        frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
        frame:SetScript("OnEvent", function(self, event, arg1, arg2)
            if event == "UNIT_AURA" then
                local updateInfo = arg2
                if not updateInfo then return end

                if updateInfo.addedAuras then
                    for _, aura in ipairs(updateInfo.addedAuras) do 
                        if aura.spellId == ARCANE_BLAST_SPELL_ID then
                            arcaneChargeInstanceID = aura.auraInstanceID
                            cachedArcaneCharges = aura.applications or 0
                        end
                    end
                end

                if updateInfo.updatedAuraInstanceIDs then
                    for _, auraInstanceID in ipairs(updateInfo.updatedAuraInstanceIDs) do
                        local aura = C_UnitAuras.GetAuraDataByAuraInstanceID("player", auraInstanceID)
                        if aura and aura.spellId == ARCANE_BLAST_SPELL_ID then
                            arcaneChargeInstanceID = auraInstanceID
                            cachedArcaneCharges = aura.applications or 0
                        end
                    end
                end

                if updateInfo.removedAuraInstanceIDs then
                    for _, auraInstanceID in ipairs(updateInfo.removedAuraInstanceIDs) do
                        if arcaneChargeInstanceID == auraInstanceID then
                            cachedArcaneCharges = 0
                            arcaneChargeInstanceID = nil
                        end
                    end
                end
            elseif event == "PLAYER_SPECIALIZATION_CHANGED" and arg1 == "player" then
                UpdateMageComboTracking()
            end
        end)

        C_Timer.After(1, function()
            UpdateMageComboTracking()
        end)
    end


    local function UpdateGenericLegacyCombo()
        local powerType = legacyComboPowerTypes[class]
        if not powerType then return end
        if returnEarly then
            ComboFrame:Hide()
            return
        end
        local comboPoints
        if class == "MAGE" then
            comboPoints = cachedArcaneCharges
        else
            comboPoints = UnitPower("player", powerType)
        end

        local maxComboPoints = (class == "MAGE") and 4 or UnitPowerMax("player", powerType)

        local frame = ComboFrame
        ComboFrame:Show()
        ComboFrame:SetAlpha(1)
        local comboIndex = GetLegacyComboStartIndex()
        if not comboIndex then return end

        local instantCombos = BetterBlizzFramesDB.instantComboPoints

        for i = 1, maxComboPoints do
            local point = frame.ComboPoints[comboIndex]
            if point then
                -- Always show the background
                point:Show()
                point:SetAlpha(1)

                -- Only show highlight when active or animating
                local isActive = i <= comboPoints
                point:SetShown(BBF.LegacyComboPointShown(i, comboPoints, maxComboPoints, showAlways, frame.extraComboPoints))

                if point.Highlight then
                    point.Highlight:SetAlpha(isActive and 1 or 0)
                end

                if instantCombos then
                    BBF.CancelAllFades(point.Highlight)
                    BBF.CancelAllFades(point.Shine)
                    if point.Highlight then point.Highlight:SetAlpha(isActive and 1 or 0) end
                    if point.Shine then point.Shine:SetAlpha(0) end
                elseif isActive and i > lastComboPoints then
                    local highlight = point.Highlight
                    local shine = point.Shine

                    if highlight and shine then
                        local fadeInfo = {
                            mode = "IN",
                            timeToFade = COMBOFRAME_HIGHLIGHT_FADE_IN,
                            finishedFunc = ComboPointShineFadeIn,
                            finishedArg1 = shine,
                        }
                        BBF.UIFrameFade(highlight, fadeInfo)
                    end
                end

                comboIndex = comboIndex + 1
            end
        end

        if comboPoints == 0 and not showAlways then
            frame:Hide()
        else
            frame:SetAlpha(1)
            frame:Show()
        end

        BBF.CancelAllFades(frame)

        lastComboPoints = comboPoints
    end

    hooksecurefunc("ComboFrame_Update", UpdateGenericLegacyCombo)
end


function BBF.UpdateLegacyComboPosition()
    if not ComboFrame then return end
    local db = BetterBlizzFramesDB
    local x = db.legacyComboXPos
    local y = db.legacyComboYPos
    local scale = db.legacyComboScale

    local extraOffsetY = 0--not db.classicFrames and 2.5 or 0
    local extraOffsetX = 0--not db.classicFrames and -5 or 0

    ComboFrame:ClearAllPoints()
    ComboFrame:SetPoint("TOPRIGHT", TargetFrame, "TOPRIGHT", x+extraOffsetX, y+extraOffsetY)
    ComboFrame:SetScale(scale)
end

function BBF.FixLegacyComboPointsLocation()
    if BetterBlizzFramesDB.legacyCombosTurnedOff and not BetterBlizzFramesDB.enableLegacyComboPoints then
        C_CVar.SetCVar("comboPointLocation", "2")
        return
    end
    if BetterBlizzFramesDB.enableLegacyComboPoints then
        C_CVar.SetCVar("comboPointLocation", "1")
    elseif BetterBlizzFramesDB.comboPointLocation then
        C_CVar.SetCVar("comboPointLocation", BetterBlizzFramesDB.comboPointLocation)
    end
    if C_CVar.GetCVar("comboPointLocation") == "1" and ComboFrame and BetterBlizzFramesDB.enableLegacyComboPoints then
        ComboFrame:SetParent(TargetFrame)
        ComboFrame:SetFrameStrata("HIGH")
        BBF.UpdateLegacyComboPosition()
    end
end

function BBF.AlwaysShowLegacyComboPoints()
    if not BetterBlizzFramesDB.alwaysShowLegacyComboPoints then return end
    if BetterBlizzFramesDB.instantComboPoints then return end
    if BBF.AlwaysShowLegacyComboPoints then return end
    local class = UnitClassBase("player")
    if class ~= "ROGUE" and class ~= "DRUID" then return end
    local function UpdateLegacyComboFrame()
        local frame = ComboFrame
        local comboPoints = GetComboPoints("player", "target")
        local maxComboPoints = UnitPowerMax("player", Enum.PowerType.ComboPoints)
        frame:Show()
        frame:SetAlpha(1)
        local comboIndex = frame.startComboPointIndex or 2
        for i = 1, maxComboPoints do
            local point = frame.ComboPoints[comboIndex]
            if point then
                point:Show()
                point:SetAlpha(1)
                point.Highlight:SetAlpha(i <= comboPoints and 1 or 0)
                point.Shine:SetAlpha(0)
                comboIndex = comboIndex + 1
            end
        end
    end
    if C_CVar.GetCVar("comboPointLocation") == "1" and ComboFrame then
        hooksecurefunc("ComboFrame_Update", UpdateLegacyComboFrame)
        UpdateLegacyComboFrame()
    end
    BBF.AlwaysShowLegacyComboPoints = true
end

local function GetRogueAnticipationStacks()
    local aura = C_UnitAuras.GetPlayerAuraBySpellID(114015)
    return aura and aura.applications or 0
end

function BBF.LegacyBlueCombos()
    if not BetterBlizzFramesDB.legacyBlueComboPoints then return end
    if C_CVar.GetCVar("comboPointLocation") ~= "1" then return end
    local class = UnitClassBase("player")
    if class == "ROGUE" then
        local function BlueLegacyComboRogue()
            local frame = ComboFrame
            if not frame or not frame.ComboPoints then return end

            local anticipationStacks = GetRogueAnticipationStacks()

            local comboIndex = frame.startComboPointIndex or 2

            for i = 1, 5 do
                local point = frame.ComboPoints[comboIndex]
                if point then
                    local isCharged = i <= anticipationStacks

                    if isCharged then
                        point.Highlight:SetAtlas("AncientMana")
                        point.Highlight:SetTexCoord(0, 1, 0, 1)
                        point.Highlight:SetSize(14, 14)
                        point.Highlight:SetPoint("TOPLEFT", point, "TOPLEFT", -1, 1.5)
                        point.charged = true
                    elseif point.charged then
                        point.Highlight:SetTexture(130973)
                        point.Highlight:SetTexCoord(0.375, 0.5625, 0, 1)
                        point.Highlight:SetSize(8, 16)
                        point.Highlight:SetPoint("TOPLEFT", point, "TOPLEFT", 2, 0)
                        point.charged = false
                    end

                    comboIndex = comboIndex + 1
                end
            end
        end
        if ComboFrame then hooksecurefunc("ComboFrame_Update", BlueLegacyComboRogue) end
    -- elseif class == "DRUID" then
    --     BBF.DruidBlueComboPoints()
    end
end


function BBF.InstantComboPoints()
    if not BetterBlizzFramesDB.instantComboPoints then return end
    if BBF.InstantComboPointsActive then return end
    local class = UnitClassBase("player")

    local function UpdateRogueComboPoints(self)
        if not self or self:IsForbidden() then return end
        local comboPoints = UnitPower("player", self.powerType)

        for i, point in ipairs(self.classResourceButtonTable) do
            local isFull = i <= comboPoints

            for _, transitionAnim in ipairs(point.transitionAnims) do
                transitionAnim:Stop()
            end

            point.IconUncharged:SetAlpha(isFull and 1 or 0)
            point.IconCharged:SetAlpha(0)
            point.BGActive:SetAlpha(isFull and 1 or 0)
            point.BGInactive:SetAlpha(isFull and 0 or 1)
            point.FXUncharged:SetAlpha(isFull and 1 or 0)
            point.FXCharged:SetAlpha(0)
            point.ChargedFrameActive:SetAlpha(0)
            point.ChargedFrameInactive:SetAlpha(0)
        end
    end

    local function UpdateLegacyComboFrame()
        local frame = ComboFrame
        if not frame or not frame.ComboPoints then return end

        local comboPoints = GetComboPoints("player", "target")
        local maxComboPoints = UnitPowerMax("player", Enum.PowerType.ComboPoints)
        local showAlways = BetterBlizzFramesDB.alwaysShowLegacyComboPoints or false

        BBF.CancelAllFades(frame)
        frame:SetAlpha(1)
        frame:Show()

        local comboIndex = frame.startComboPointIndex or 2

        for i = 1, maxComboPoints do
            local point = frame.ComboPoints[comboIndex]
            if point then
                BBF.CancelAllFades(point.Highlight)
                BBF.CancelAllFades(point.Shine)
                BBF.CancelAllFades(point)

                point:SetAlpha(1)
                point.Highlight:SetAlpha(i <= comboPoints and 1 or 0)
                point.Shine:SetAlpha(0)

                point:SetShown(BBF.LegacyComboPointShown(i, comboPoints, maxComboPoints, showAlways, frame.extraComboPoints))

                comboIndex = comboIndex + 1
            end
        end

        if comboPoints == 0 and not showAlways then
            frame:Hide()
        end

        BBF.CancelAllFades(frame)
    end

    local function UpdateDruidComboPoints(self)
        if not self or self:IsForbidden() then return end
        local comboPoints = UnitPower("player", self.powerType)

        for i, point in ipairs(self.classResourceButtonTable) do
            local isFull = i <= comboPoints

            if point.activateAnim then point.activateAnim:Stop() end
            if point.deactivateAnim then point.deactivateAnim:Stop() end

            point.Point_Icon:SetAlpha(isFull and 1 or 0)
            point.BG_Active:SetAlpha(isFull and 1 or 0)
            point.BG_Inactive:SetAlpha(isFull and 0 or 1)

            point.Point_Deplete:SetAlpha(0)
        end
    end

    local function UpdateMonkChi(self)
        if not self or self:IsForbidden() then return end
        local numChi = UnitPower("player", self.powerType)

        for i, point in ipairs(self.classResourceButtonTable) do
            local isFull = i <= numChi

            if point.activate then point.activate:Stop() end
            if point.deactivate then point.deactivate:Stop() end

            point.Chi_Icon:SetAlpha(isFull and 1 or 0)
            point.Chi_BG_Active:SetAlpha(isFull and 1 or 0)
            point.Chi_BG:SetAlpha(isFull and 0 or 1)

            point.Chi_Deplete:SetAlpha(0)
            point.FX_OuterGlow:SetAlpha(0)
            point.FB_Wind_FX:SetAlpha(0)
        end
    end

    local function UpdateArcaneCharges(self)
        if not self or self:IsForbidden() then return end
        local numCharges = UnitPower("player", self.powerType, true)

        for i, point in ipairs(self.classResourceButtonTable) do
            local isFull = i <= numCharges

            if point.activateAnim then point.activateAnim:Stop() end
            if point.deactivateAnim then point.deactivateAnim:Stop() end

            point.ArcaneIcon:SetAlpha(isFull and 1 or 0)
            point.ArcaneBG:SetAlpha(isFull and 1 or 0)
            point.Orb:SetAlpha(isFull and 0 or 1)

            point.ArcaneFlare:SetAlpha(0)
            point.ArcaneOuterFX:SetAlpha(0)
            point.ArcaneCircle:SetAlpha(0)
            point.ArcaneTriangle:SetAlpha(0)
            point.ArcaneSquare:SetAlpha(0)
            point.ArcaneDiamond:SetAlpha(0)
            point.FrameGlow:SetAlpha(0)
            point.FBArcaneFX:SetAlpha(0)
        end
    end

    local function UpdatePaladinHolyPower(self)
        if not self or self:IsForbidden() then return end
        local numHolyPower = UnitPower("player", Enum.PowerType.HolyPower)
        local maxHolyPower = UnitPowerMax("player", Enum.PowerType.HolyPower)

        for i = 1, maxHolyPower do
            local rune = self["rune"..i]
            if rune then
                if rune.activateAnim then rune.activateAnim:Stop() end
                if rune.readyAnim then rune.readyAnim:Stop() end
                if rune.readyLoopAnim then rune.readyLoopAnim:Stop() end
                if rune.depleteAnim then rune.depleteAnim:Stop() end

                if rune.FX then rune.FX:SetAlpha(0) end
                if rune.Blur then rune.Blur:SetAlpha(0) end
                if rune.Glow then rune.Glow:SetAlpha(0) end
                if rune.DepleteFlipbook then rune.DepleteFlipbook:SetAlpha(0) end

                if i <= numHolyPower then
                    if rune.ActiveTexture then rune.ActiveTexture:SetAlpha(1) end
                else
                    if rune.ActiveTexture then rune.ActiveTexture:SetAlpha(0) end
                end
            end
        end

        self.activateAnim:Stop()
        self.readyAnim:Stop()
        self.readyLoopAnim:Stop()
        self.depleteAnim:Stop()

        self.ActiveTexture:SetAlpha(numHolyPower > 0 and 1 or 0)
        self.ThinGlow:SetAlpha(numHolyPower > 2 and 1 or 0)
        self.Glow:SetAlpha(numHolyPower == 5 and 1 or 0)
    end

    if BetterBlizzPlatesDB then
        BetterBlizzPlatesDB.instantComboPoints = true
    end
    local BBP = BetterBlizzPlatesDB

    if class == "MONK" then
        if MonkHarmonyBarFrame then hooksecurefunc(MonkHarmonyBarFrame, "UpdatePower", UpdateMonkChi) end
        if not BBP and ClassNameplateBarWindwalkerMonkFrame then hooksecurefunc(ClassNameplateBarWindwalkerMonkFrame, "UpdatePower", UpdateMonkChi) end
    elseif class == "ROGUE" then
        if RogueComboPointBarFrame then hooksecurefunc(RogueComboPointBarFrame, "UpdatePower", UpdateRogueComboPoints) end
        if not BBP and ClassNameplateBarRogueFrame then hooksecurefunc(ClassNameplateBarRogueFrame, "UpdatePower", UpdateRogueComboPoints) end
        if C_CVar.GetCVar("comboPointLocation") == "1" and ComboFrame then hooksecurefunc("ComboFrame_Update", UpdateLegacyComboFrame) end
    elseif class == "DRUID" then
        if DruidComboPointBarFrame then hooksecurefunc(DruidComboPointBarFrame, "UpdatePower", UpdateDruidComboPoints) end
        if not BBP and ClassNameplateBarFeralDruidFrame then hooksecurefunc(ClassNameplateBarFeralDruidFrame, "UpdatePower", UpdateDruidComboPoints) end
        if C_CVar.GetCVar("comboPointLocation") == "1" and ComboFrame then hooksecurefunc("ComboFrame_Update", UpdateLegacyComboFrame) end
    -- elseif class == "MAGE" then
    --     hooksecurefunc(MageArcaneChargesFrame, "UpdatePower", UpdateArcaneCharges)
    --     if not BBP then hooksecurefunc(ClassNameplateBarMageFrame, "UpdatePower", UpdateArcaneCharges) end
    elseif class == "PALADIN" then
        if PaladinPowerBarFrame then hooksecurefunc(PaladinPowerBarFrame, "UpdatePower", UpdatePaladinHolyPower) end
        if not BBP and ClassNameplateBarPaladinFrame then hooksecurefunc(ClassNameplateBarPaladinFrame, "UpdatePower", UpdatePaladinHolyPower) end
    end
    BBF.InstantComboPointsActive = true
end



function BBF.ShowCooldownDuringCC()
    -- if not BetterBlizzFramesDB.fixActionBarCDs then return end
    -- if BBF.ShowCooldownDuringCCActive then return end
    -- local usingOmniCC = C_AddOns.IsAddOnLoaded("OmniCC")
    -- local alwaysHideCCDuration = BetterBlizzFramesDB.fixActionBarCDsAlwaysHideCD

    -- local OmniCCTextUpdater = CreateFrame("Frame")
    -- local trackedButtons = {}

    -- local function StopTracking(button)
    --     if trackedButtons[button] then
    --         trackedButtons[button] = nil
    --     end
    --     if not next(trackedButtons) then
    --         OmniCCTextUpdater:SetScript("OnUpdate", nil)
    --     end
    -- end

    -- local function TrackButton(button)
    --     if not trackedButtons[button] then
    --         trackedButtons[button] = true
    --         OmniCCTextUpdater:SetScript("OnUpdate", function()
    --             for button in pairs(trackedButtons) do
    --                 if button.chargeCooldown and button.chargeCooldown._occ_display then
    --                     local occText = button.chargeCooldown._occ_display.text
    --                     if occText and not occText:IsShown() then
    --                         occText:Show()
    --                     end
    --                 end
    --             end
    --         end)
    --     end
    -- end

    -- local function UpdateCooldown(self)
    --     if self.cooldown.currentCooldownType ~= 1 then return end
    --     if not self:IsVisible() or not self.action then return end

    --     local start, duration, enable, modRate = 0, 0
    --     local actionType, actionID = GetActionInfo(self.action)
    --     local locStart, locDuration = 0, 0
    --     local chargeInfo

    --     if (actionType == "spell" or actionType == "macro") and actionID then
    --         local currentCharges, maxCharges, cooldownStart, cooldownDuration, chargeModRate = GetSpellCharges(spell)
    --         if currentCharges then
    --             chargeInfo = {}
    --             chargeInfo.currentCharges = currentCharges
    --             chargeInfo.maxCharges = maxCharges
    --             chargeInfo.cooldownStart = cooldownStart
    --             chargeInfo.cooldownDuration = cooldownDuration
    --             chargeInfo.chargeModRate = chargeModRate or 1
    --         end
    --         if chargeInfo and chargeInfo.currentCharges ~= chargeInfo.maxCharges then
    --             start, duration, modRate = chargeInfo.cooldownStartTime, chargeInfo.cooldownDuration, chargeInfo.chargeModRate
    --         else
    --             locStart, locDuration = GetActionLossOfControlCooldown(actionID);
    --             start, duration, enable, modRate = GetSpellCooldown(actionID)
    --             if not start then
    --                 start, duration, enable, modRate = GetActionCooldown(self.action)
    --             end
    --         end
    --         if not modRate then
    --             modRate = 1
    --         end
    --     else
    --         local charges, maxCharges, chargeStart, chargeDuration, chargeModRate = GetActionCharges(self.action)
    --         if charges then
    --             start, duration, modRate = chargeStart, chargeDuration, chargeModRate
    --         else
    --             start, duration, enable, modRate = GetActionCooldown(self.action)
    --         end

    --         locStart, locDuration = GetActionLossOfControlCooldown(self.action);
    --     end

    --     if duration == 0 then
    --         if alwaysHideCCDuration then
    --             self.cooldown:SetHideCountdownNumbers(true)
    --             self.cooldown:SetCooldown(0, 0)
    --         end
    --         return
    --     end

    --     if not chargeInfo then
    --         local now = GetTime()
    --         local cdRemaining = (start and duration and duration > 0) and ((start + duration) - now) or 0
    --         local locRemaining = (locStart and locDuration and locDuration > 0) and ((locStart + locDuration) - now) or 0
    --         if locRemaining <= cdRemaining then
    --             return
    --         end
    --     end

    --     self.cooldown:SetHideCountdownNumbers(false)
    --     self.cooldown:SetCooldown(start, duration, modRate)

    --     -- Ensure OmniCC properly shows the cooldown text
    --     if usingOmniCC then
    --         if self.cooldown._occ_display then
    --             local occText = self.cooldown._occ_display.text
    --             C_Timer.After(0, function()
    --                 occText:Show()
    --             end)
    --         end

    --         if self.chargeCooldown then
    --             self.chargeCooldown:SetHideCountdownNumbers(false)
    --             self.chargeCooldown:SetCooldown(start, duration, modRate)
    --             TrackButton(self)
    --             C_Timer.After(0.15, function()
    --                 StopTracking(self)
    --             end)
    --         end
    --     end
    -- end

    -- hooksecurefunc("ActionButton_UpdateCooldown", UpdateCooldown)
end



function BBF.RaiseTargetCastbarStratas()
    if not BetterBlizzFramesDB.raiseTargetCastbarStrata then return end
    TargetFrameSpellBar:SetFrameStrata("HIGH")
    TargetFrameSpellBar:SetFrameLevel(2000)
    FocusFrameSpellBar:SetFrameStrata("HIGH")
    FocusFrameSpellBar:SetFrameLevel(2000)
end


local LSM = LibStub("LibSharedMedia-3.0")

local texture = "Interface\\Addons\\BetterBlizzPlates\\media\\barTextures\\DragonflightTextureHD"
local manaTexture = "Interface\\AddOns\\BetterBlizzFrames\\media\\barTextures\\BlizzardRetailBarCrop2"
local raidHpTexture = "Interface\\Addons\\BetterBlizzPlates\\media\\barTextures\\DragonflightTextureHD"
local raidManaTexture = "Interface\\Addons\\BetterBlizzPlates\\media\\barTextures\\DragonflightTextureHD"
local castbarTexture = 137012

local manaTextureUnits = {}

function BBF.UpdateCustomTextures()
    local db = BetterBlizzFramesDB
    texture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.unitFrameHealthbarTexture)
    manaTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.unitFrameManabarTexture)
    raidHpTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.raidFrameHealthbarTexture)
    raidManaTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.raidFrameManabarTexture)
    castbarTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.unitFrameCastbarTexture)

    BBF.HookTextures()
end



local function ApplyTextureChange(type, statusBar, parent)
    if not statusBar.GetStatusBarTexture then
        statusBar:SetTexture(texture)
        return
    end

    local originalTexture = statusBar:GetStatusBarTexture()
    local originalLayer = originalTexture:GetDrawLayer()

    statusBar:SetStatusBarTexture(type == "health" and texture or manaTexture)
    statusBar.bbfChangedTexture = true

    -- Restore the original draw layer
    originalTexture:SetDrawLayer(originalLayer)

    if parent and type == "health" then
        if not parent.hookedHealthBarsTexture then
            -- hooksecurefunc(parent, "Update", function()
            --     statusBar:SetStatusBarTexture(texture)
            --     originalTexture:SetDrawLayer(originalLayer)
            -- end)
            parent.hookedHealthBarsTexture = true
        end
    elseif type == "mana" then
        local function SetUnitPowerColor(manabar, unit)
            local _, powerToken = UnitPowerType(unit)
            -- Use the WoW PowerBarColor table to get the color
            local color = PowerBarColor[powerToken]
            if color then
                manabar:SetStatusBarColor(color.r, color.g, color.b)
            end
        end
        SetUnitPowerColor(statusBar, statusBar.unit)

        if not BBF.hookedManaBarsTexture then
            hooksecurefunc("UnitFrameManaBar_UpdateType", function(manabar)
                if not manaTextureUnits[manabar.unit] then return end
                manabar:SetStatusBarTexture(manaTexture)
                SetUnitPowerColor(manabar, manabar.unit)
            end)
            BBF.hookedManaBarsTexture = true
        end
    end
end

local function GetDefaultPartyMemberFrame(i)
    return (PartyFrame and PartyFrame["MemberFrame"..i]) or _G["PartyMemberFrame"..i]
end

function BBF.HookUnitFrameTextures()
    local db = BetterBlizzFramesDB
    -- Hook Player, Target & Focus Healthbars
    if db.changeUnitFrameHealthbarTexture then
        if true then
            ApplyTextureChange("health", PlayerFrameHealthBar)
            ApplyTextureChange("health", PetFrame.healthbar, PetFrame)
            ApplyTextureChange("health", TargetFrameHealthBar, TargetFrame)
            ApplyTextureChange("health", FocusFrameHealthBar, FocusFrame)

            if PlayerReputationFrame then
                ApplyTextureChange("health", PlayerReputationFrame.texture, PlayerFrame)
            end
            ApplyTextureChange("health", TargetFrameNameBackground, TargetFrame)
            if FocusFrameNameBackground then
                ApplyTextureChange("health", FocusFrameNameBackground, FocusFrame)
            end
        end

        -- Hook Target of targets Healthbars
        if true then
            ApplyTextureChange("health", TargetFrameToTHealthBar, TargetFrameToT)
            ApplyTextureChange("health", FocusFrameToTHealthBar, FocusFrameToT)
        end

        for i = 1, 4 do
            local memberFrame = GetDefaultPartyMemberFrame(i)
            local healthbar = memberFrame and (memberFrame.HealthBar or memberFrame.healthbar)
            if healthbar then
                ApplyTextureChange("health", healthbar, memberFrame)
            end
        end

        if not BetterBlizzFramesDB.classColorFrames then
            local healthbars = {
                PlayerFrameHealthBar,
                PetFrame.healthbar,
                TargetFrameHealthBar,
                FocusFrameHealthBar,
                TargetFrameToTHealthBar,
                FocusFrameToTHealthBar
            }

            for _, healthbar in ipairs(healthbars) do
                healthbar:SetStatusBarColor(0,1,0)
            end
        end
    end

    -- Hook Player, Target & Focus Manabars
    -- BetterBlizzFramesDB.textureSwapUnitFramesMana
    if db.changeUnitFrameManabarTexture then
        if true then
            manaTextureUnits["player"] = true
            manaTextureUnits["target"] = true
            manaTextureUnits["focus"] = true
            manaTextureUnits["pet"] = true
            ApplyTextureChange("mana", PlayerFrameManaBar)
            ApplyTextureChange("mana", PetFrame.manabar)
            ApplyTextureChange("mana", TargetFrameManaBar)
            ApplyTextureChange("mana", FocusFrameManaBar)
        end

        -- Hook Target of targets Manabars
        -- BetterBlizzFramesDB.textureSwapUnitFramesMana
        if true then
            manaTextureUnits["targettarget"] = true
            manaTextureUnits["focustarget"] = true
            ApplyTextureChange("mana", TargetFrameToTManaBar)
            ApplyTextureChange("mana", FocusFrameToTManaBar)
        end

        for i = 1, 4 do
            manaTextureUnits["party"..i] = true
            local memberFrame = GetDefaultPartyMemberFrame(i)
            local manabar = memberFrame and (memberFrame.ManaBar or memberFrame.manabar)
            if manabar and manabar.unit then
                ApplyTextureChange("mana", manabar)
            end
        end
    end
end


local function SetRaidFrameTextures(frame)
    local db = BetterBlizzFramesDB
    if db.changeRaidFrameHealthbarTexture then
        local originalTexture = frame.healthBar:GetStatusBarTexture()
        local originalLayer = originalTexture:GetDrawLayer()
        frame.healthBar:SetStatusBarTexture(raidHpTexture)
        originalTexture:SetDrawLayer(originalLayer)
        if frame.horizTopBorder and BBF.IsCompactMiniFrame(frame) then
            frame.horizTopBorder:Hide()
            frame.horizBottomBorder:Hide()
            frame.vertLeftBorder:Hide()
            frame.vertRightBorder:Hide()
        end
    end
    if db.changeRaidFrameManabarTexture then
        local originalTexture = frame.powerBar:GetStatusBarTexture()
        local originalLayer = originalTexture:GetDrawLayer()
        frame.powerBar:SetStatusBarTexture(raidManaTexture)
        originalTexture:SetDrawLayer(originalLayer)
    end
end

if BBF.isMoP or BBF.isTBC or BBF.isEra then
    function BBF.HookAndUpdatePartyFrameRangeAlpha(toggle)
        if not BetterBlizzFramesDB.changePartyFrameRangeAlpha then return end
        local function UpdateRangeAlpha(frame)
            if not frame or not frame.displayedUnit then return end
            if frame:IsForbidden() or string.match(frame.displayedUnit, "nameplate") then return end
            if (not IsInGroup() and not IsInRaid()) and frame.displayedUnit == "player" then
                frame:SetAlpha(1)
                if frame.background and BetterBlizzFramesDB.partyFrameRangeAlphaSolidBackground then
                    frame.background:SetIgnoreParentAlpha(true)
                    frame.background:SetAlpha(1)
                end
                return
            end
            local inRange = UnitInRange(frame.displayedUnit)
            frame:SetAlpha(inRange and 1 or (BetterBlizzFramesDB.partyFrameRangeAlpha or 0.55))
            if frame.background and BetterBlizzFramesDB.partyFrameRangeAlphaSolidBackground then
                frame.background:SetIgnoreParentAlpha(true)
                frame.background:SetAlpha(1)
            end
        end
        if toggle then
            for i = 1, 5 do
                local frame = _G["CompactPartyFrameMember" .. i]
                UpdateRangeAlpha(frame)
            end
        end
        if BBF.partyFrameRangeAlphaHooked then return end
        BBF.partyFrameRangeAlphaHooked = true
        hooksecurefunc("CompactUnitFrame_UpdateCenterStatusIcon", UpdateRangeAlpha)
    end
end

function BBF.HookTextures()
    local db = BetterBlizzFramesDB
    BBF.UpdateClassicCastbarTexture(castbarTexture)
    -- Hook UnitFrames
    -- BetterBlizzFramesDB.textureSwapUnitFrames
    if db.changeUnitFrameHealthbarTexture or db.changeUnitFrameManabarTexture or db.changeUnitFrameCastbarTexture then
        BBF.HookUnitFrameTextures()
    end
    if db.changeRaidFrameHealthbarTexture or db.changeRaidFrameManabarTexture then
        if not BBF.HookRaidFrameTextures then
            BBF.OnCompactFrameSetup(SetRaidFrameTextures)
            BBF.HookRaidFrameTextures = true
        end
        BBF.ForEachCompactFrame(SetRaidFrameTextures)
    end

end












-- Local table to store the original settings
local originalSettings = {
    backedUp = false,
    positions = {},
    sizes = {},
    texCoords = {}
}

-- Function to back up current settings
local function backupSettings()
    if not originalSettings.backedUp then
        -- Back up positions
        originalSettings.positions = {
            MainMenuBarTexture3 = {MainMenuBarTexture3:GetPoint()},
            CharacterMicroButton = {CharacterMicroButton:GetPoint()},
            SpellbookMicroButton = {SpellbookMicroButton:GetPoint()},
            TalentMicroButton = {TalentMicroButton:GetPoint()},
            AchievementMicroButton = {AchievementMicroButton:GetPoint()},
            QuestLogMicroButton = {QuestLogMicroButton:GetPoint()},
            GuildMicroButton = {GuildMicroButton:GetPoint()},
            CollectionsMicroButton = {CollectionsMicroButton:GetPoint()},
            PVPMicroButton = {PVPMicroButton:GetPoint()},
            LFGMicroButton = {LFGMicroButton:GetPoint()},
            EJMicroButton = {EJMicroButton:GetPoint()},
            MainMenuMicroButton = {MainMenuMicroButton:GetPoint()},
            HelpMicroButton = {HelpMicroButton:GetPoint()},
            MainMenuBarBackpackButton = {MainMenuBarBackpackButton:GetPoint()},
            CharacterBag1Slot = {CharacterBag1Slot:GetPoint()},
            CharacterBag2Slot = {CharacterBag2Slot:GetPoint()},
            CharacterBag3Slot = {CharacterBag3Slot:GetPoint()},
            MainMenuExpBar = {MainMenuExpBar:GetPoint()},
            MainMenuXPBarTexture0 = {MainMenuXPBarTexture0:GetPoint()},
            MainMenuXPBarTexture1 = {MainMenuXPBarTexture1:GetPoint()},
            MainMenuXPBarTexture2 = {MainMenuXPBarTexture2:GetPoint()},
            MainMenuXPBarTexture3 = {MainMenuXPBarTexture3:GetPoint()},
            MainMenuBarRightEndCap = {MainMenuBarRightEndCap:GetPoint()},
            MainMenuMaxLevelBar0 = {MainMenuMaxLevelBar0:GetPoint()},
            MainMenuMaxLevelBar1 = {MainMenuMaxLevelBar1:GetPoint()},
            MainMenuMaxLevelBar2 = {MainMenuMaxLevelBar2:GetPoint()},
            MainMenuMaxLevelBar3 = {MainMenuMaxLevelBar3:GetPoint()},
            ReputationWatchBar = {ReputationWatchBar:GetPoint()},
            ReputationWatchBar_StatusBar_XPBarTexture0 = {ReputationWatchBar.StatusBar.XPBarTexture0:GetPoint()},
            ReputationWatchBar_StatusBar_XPBarTexture1 = {ReputationWatchBar.StatusBar.XPBarTexture1:GetPoint()},
            ReputationWatchBar_StatusBar_XPBarTexture2 = {ReputationWatchBar.StatusBar.XPBarTexture2:GetPoint()},
            ReputationWatchBar_StatusBar_XPBarTexture3 = {ReputationWatchBar.StatusBar.XPBarTexture3:GetPoint()}
        }

        -- Back up other sizes
        originalSettings.sizes = {
            MainMenuBarTexture3 = {MainMenuBarTexture3:GetSize()},
            MainMenuBarBackpackButton = {MainMenuBarBackpackButton:GetSize()},
            MainMenuBarBackpackButtonNormalTexture = {MainMenuBarBackpackButtonNormalTexture:GetSize()},
            MainMenuExpBar = {MainMenuExpBar:GetSize()},
            MainMenuXPBarTexture0 = {MainMenuXPBarTexture0:GetSize()},
            MainMenuXPBarTexture1 = {MainMenuXPBarTexture1:GetSize()},
            MainMenuXPBarTexture2 = {MainMenuXPBarTexture2:GetSize()},
            MainMenuXPBarTexture3 = {MainMenuXPBarTexture3:GetSize()},
            MainMenuMaxLevelBar0 = {MainMenuMaxLevelBar0:GetSize()},
            MainMenuMaxLevelBar1 = {MainMenuMaxLevelBar1:GetSize()},
            MainMenuMaxLevelBar2 = {MainMenuMaxLevelBar2:GetSize()},
            MainMenuMaxLevelBar3 = {MainMenuMaxLevelBar3:GetSize()},
            ReputationWatchBar = {ReputationWatchBar:GetSize()},
            ReputationWatchBar_StatusBar = {ReputationWatchBar.StatusBar:GetSize()}
        }

        -- Mark as backed up
        originalSettings.backedUp = true
    end
end

-- Function to restore original settings
local function restoreSettings()
    if originalSettings.backedUp then
        -- Restore positions
        MainMenuBarTexture3:SetPoint(unpack(originalSettings.positions.MainMenuBarTexture3))
        CharacterMicroButton:SetPoint(unpack(originalSettings.positions.CharacterMicroButton))
        SpellbookMicroButton:SetPoint(unpack(originalSettings.positions.SpellbookMicroButton))
        TalentMicroButton:SetPoint(unpack(originalSettings.positions.TalentMicroButton))
        AchievementMicroButton:SetPoint(unpack(originalSettings.positions.AchievementMicroButton))
        QuestLogMicroButton:SetPoint(unpack(originalSettings.positions.QuestLogMicroButton))
        GuildMicroButton:SetPoint(unpack(originalSettings.positions.GuildMicroButton))
        CollectionsMicroButton:SetPoint(unpack(originalSettings.positions.CollectionsMicroButton))
        PVPMicroButton:SetPoint(unpack(originalSettings.positions.PVPMicroButton))
        LFGMicroButton:SetPoint(unpack(originalSettings.positions.LFGMicroButton))
        EJMicroButton:SetPoint(unpack(originalSettings.positions.EJMicroButton))
        MainMenuMicroButton:SetPoint(unpack(originalSettings.positions.MainMenuMicroButton))
        HelpMicroButton:SetPoint(unpack(originalSettings.positions.HelpMicroButton))
        MainMenuBarBackpackButton:SetPoint(unpack(originalSettings.positions.MainMenuBarBackpackButton))
        CharacterBag1Slot:SetPoint(unpack(originalSettings.positions.CharacterBag1Slot))
        CharacterBag2Slot:SetPoint(unpack(originalSettings.positions.CharacterBag2Slot))
        CharacterBag3Slot:SetPoint(unpack(originalSettings.positions.CharacterBag3Slot))
        MainMenuExpBar:SetPoint(unpack(originalSettings.positions.MainMenuExpBar))
        MainMenuXPBarTexture0:SetPoint(unpack(originalSettings.positions.MainMenuXPBarTexture0))
        MainMenuXPBarTexture1:SetPoint(unpack(originalSettings.positions.MainMenuXPBarTexture1))
        MainMenuXPBarTexture2:SetPoint(unpack(originalSettings.positions.MainMenuXPBarTexture2))
        MainMenuXPBarTexture3:SetPoint(unpack(originalSettings.positions.MainMenuXPBarTexture3))
        MainMenuBarRightEndCap:SetPoint(unpack(originalSettings.positions.MainMenuBarRightEndCap))
        MainMenuMaxLevelBar0:SetPoint(unpack(originalSettings.positions.MainMenuMaxLevelBar0))
        MainMenuMaxLevelBar1:SetPoint(unpack(originalSettings.positions.MainMenuMaxLevelBar1))
        MainMenuMaxLevelBar2:SetPoint(unpack(originalSettings.positions.MainMenuMaxLevelBar2))
        MainMenuMaxLevelBar3:SetPoint(unpack(originalSettings.positions.MainMenuMaxLevelBar3))
        ReputationWatchBar:SetPoint(unpack(originalSettings.positions.ReputationWatchBar))
        ReputationWatchBar.StatusBar.XPBarTexture0:SetPoint(unpack(originalSettings.positions.ReputationWatchBar_StatusBar_XPBarTexture0))
        ReputationWatchBar.StatusBar.XPBarTexture1:SetPoint(unpack(originalSettings.positions.ReputationWatchBar_StatusBar_XPBarTexture1))
        ReputationWatchBar.StatusBar.XPBarTexture2:SetPoint(unpack(originalSettings.positions.ReputationWatchBar_StatusBar_XPBarTexture2))
        ReputationWatchBar.StatusBar.XPBarTexture3:SetPoint(unpack(originalSettings.positions.ReputationWatchBar_StatusBar_XPBarTexture3))

        -- Restore sizes and texCoords for character bags
        for i = 0, 3 do
            local border = _G["CharacterBag"..i.."SlotNormalTexture"]
            local icon = _G["CharacterBag"..i.."SlotIconTexture"]
            border:SetSize(64,64)
            icon:SetSize(30,30)
            icon:SetTexCoord(0,1,0,1)
        end

        -- Restore other sizes
        MainMenuBarTexture3:SetSize(unpack(originalSettings.sizes.MainMenuBarTexture3))
        MainMenuBarBackpackButton:SetSize(unpack(originalSettings.sizes.MainMenuBarBackpackButton))
        MainMenuBarBackpackButtonNormalTexture:SetSize(unpack(originalSettings.sizes.MainMenuBarBackpackButtonNormalTexture))
        MainMenuExpBar:SetSize(unpack(originalSettings.sizes.MainMenuExpBar))
        MainMenuXPBarTexture0:SetSize(unpack(originalSettings.sizes.MainMenuXPBarTexture0))
        MainMenuXPBarTexture1:SetSize(unpack(originalSettings.sizes.MainMenuXPBarTexture1))
        MainMenuXPBarTexture2:SetSize(unpack(originalSettings.sizes.MainMenuXPBarTexture2))
        MainMenuXPBarTexture3:SetSize(unpack(originalSettings.sizes.MainMenuXPBarTexture3))
        MainMenuMaxLevelBar0:SetSize(unpack(originalSettings.sizes.MainMenuMaxLevelBar0))
        MainMenuMaxLevelBar1:SetSize(unpack(originalSettings.sizes.MainMenuMaxLevelBar1))
        MainMenuMaxLevelBar2:SetSize(unpack(originalSettings.sizes.MainMenuMaxLevelBar2))
        MainMenuMaxLevelBar3:SetSize(unpack(originalSettings.sizes.MainMenuMaxLevelBar3))
        ReputationWatchBar:SetSize(unpack(originalSettings.sizes.ReputationWatchBar))
        ReputationWatchBar.StatusBar:SetSize(unpack(originalSettings.sizes.ReputationWatchBar_StatusBar))
    end
end

local function ChangeHotkeyWidth(width)
    local function changeWidth(frame, width)
        if not frame then return end
        frame:SetWidth(width)
    end
    for i = 1, 12 do
        changeWidth(_G["ActionButton" .. i .. "HotKey"], width)
        changeWidth(_G["MultiBarBottomLeftButton" .. i .. "HotKey"], width)
        changeWidth(_G["MultiBarBottomRightButton" ..i.. "HotKey"], width)
        changeWidth(_G["MultiBarRightButton" ..i.. "HotKey"], width)
        changeWidth(_G["MultiBarLeftButton" ..i.. "HotKey"], width)
        changeWidth(_G["MultiBar5Button" ..i.. "HotKey"], width)
        changeWidth(_G["MultiBar6Button" ..i.. "HotKey"], width)
        changeWidth(_G["MultiBar7Button" ..i.. "HotKey"], width)
        changeWidth(_G["PetActionButton" ..i.. "HotKey"], width)
    end
end

local function OCDFramesPresent(requiredFrames)
    local missing
    for _, name in ipairs(requiredFrames) do
        if not _G[name] then
            missing = missing or {}
            missing[#missing + 1] = name
        end
    end
    if missing then
        BBF.Print("|cffff0000BetterBlizzFrames|r OCD tweaks skipped, missing frame(s): " .. table.concat(missing, ", "))
        return false
    end
    return true
end

if BBF.isMoP then
    function BBF.FixStupidBlizzPTRShit()
        if BetterBlizzFramesDB.playerFrameOCD then
            if C_AddOns.IsAddOnLoaded("DragonflightUI") then
                if not BBF.dfuiOcdWarning then
                    BBF.dfuiOcdWarning = true
                    BBF.Print(L["Print_DragonflightUI_Skipping_OCD_Tweaks"])
                end
                return
            end

            BBF.ActionBarIconZoom()
            BBF.hotkeyCancel = nil

            local a,b,c,d,e = TargetFrameToTPortrait:GetPoint()
            TargetFrameToTPortrait:SetPoint(a,b,c,5,-5)
            TargetFrameToTPortrait:SetSize(36,36)

            local a,b,c,d,e = FocusFrameToTPortrait:GetPoint()
            FocusFrameToTPortrait:SetPoint(a,b,c,5,-5)
            FocusFrameToTPortrait:SetSize(36,36)

            if not BBF.tfbFix then
                hooksecurefunc(TargetFrameBackground, "SetSize", function()
                    TargetFrameBackground:SetHeight(40)
                end)
                hooksecurefunc(FocusFrameBackground, "SetSize", function()
                    FocusFrameBackground:SetHeight(40)
                end)
                BBF.tfbFix = true
            end
        else
            -- BBF.hotkeyCancel = true
            -- ChangeHotkeyWidth(28)
            BBF.ActionBarIconZoom()
        end
    end
elseif EJMicroButton then
    if BBF.isTBC or BBF.isEra then
        function BBF.FixStupidBlizzPTRShit()
            if BetterBlizzFramesDB.playerFrameOCD then
                if C_AddOns.IsAddOnLoaded("DragonflightUI") then
                    if not BBF.dfuiOcdWarning then
                        BBF.dfuiOcdWarning = true
                        BBF.Print(L["Print_DragonflightUI_Skipping_OCD_Tweaks"])
                    end
                    return
                end

                BBF.ActionBarIconZoom()
                BBF.hotkeyCancel = nil

                local a,b,c,d,e = TargetFrameToTPortrait:GetPoint()
                TargetFrameToTPortrait:SetPoint(a,b,c,3,-3.5)
                TargetFrameToTPortrait:SetSize(39,39)
                TargetFrameToTBackground:SetWidth(48)
                TargetFrameToTHealthBar:SetWidth(47)
                local a,b,c,d,e = TargetFrameToTHealthBar:GetPoint()
                TargetFrameToTHealthBar:SetPoint(a,b,c,-3,e)
                local a,b,c,d,e = TargetFrameToTManaBar:GetPoint()
                TargetFrameToTManaBar:SetPoint(a,b,c,-3,e)

                local a,b,c,d,e = FocusFrameToTPortrait:GetPoint()
                FocusFrameToTPortrait:SetPoint(a,b,c,3,-3.5)
                FocusFrameToTPortrait:SetSize(39,39)
                FocusFrameToTBackground:SetWidth(48)
                FocusFrameToTHealthBar:SetWidth(47)
                local a,b,c,d,e = FocusFrameToTHealthBar:GetPoint()
                FocusFrameToTHealthBar:SetPoint(a,b,c,-3,e)
                local a,b,c,d,e = FocusFrameToTManaBar:GetPoint()
                FocusFrameToTManaBar:SetPoint(a,b,c,-3,e)

                local a,b,c,d,e = PetFrameHealthBar:GetPoint()
                PetFrameHealthBar:SetPoint(a,b,c,45,e)
                PetFrameHealthBar:SetWidth(70)
                PetPortrait:SetSize(38,38)
                local a,b,c,d,e = PetPortrait:GetPoint()
                PetPortrait:SetPoint(a,b,c,5.5,-6)
            else
                -- BBF.hotkeyCancel = true
                -- ChangeHotkeyWidth(28)
                BBF.ActionBarIconZoom()
            end
        end
    else
        function BBF.FixStupidBlizzPTRShit()
            if BetterBlizzFramesDB.playerFrameOCD then
                if C_AddOns.IsAddOnLoaded("DragonflightUI") then
                    if not BBF.dfuiOcdWarning then
                        BBF.dfuiOcdWarning = true
                        BBF.Print(L["Print_DragonflightUI_Skipping_OCD_Tweaks"])
                    end
                    return
                end
    
                if not OCDFramesPresent({
                    "TargetFrameToTPortrait", "FocusFrameToTPortrait",
                    "PetFrameHealthBar", "PetFrameManaBar",
                    "TargetFrameNameBackground", "TargetFrameHealthBar", "TargetFrameManaBar",
                    "FocusFrameNameBackground", "FocusFrameHealthBar", "FocusFrameManaBar",
                    "MainMenuBarTextureExtender", "MainMenuBarTexture3", "MainMenuBarArtFrame",
                    "CharacterMicroButton", "SpellbookMicroButton", "TalentMicroButton",
                    "AchievementMicroButton", "QuestLogMicroButton", "GuildMicroButton",
                    "CollectionsMicroButton", "PVPMicroButton", "LFGMicroButton",
                    "EJMicroButton", "MainMenuMicroButton", "HelpMicroButton",
                    "MainMenuBarBackpackButton", "MainMenuBarBackpackButtonNormalTexture",
                    "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot",
                    "MainMenuExpBar", "MainMenuBar", "MainMenuBarRightEndCap",
                    "MainMenuXPBarTexture0", "MainMenuXPBarTexture1", "MainMenuXPBarTexture2", "MainMenuXPBarTexture3",
                    "MainMenuMaxLevelBar0", "MainMenuMaxLevelBar1", "MainMenuMaxLevelBar2", "MainMenuMaxLevelBar3",
                    "ReputationWatchBar",
                }) then
                    return
                end
    
                -- Backup original settings if not already backed up
                if not originalSettings.backedUp then
                    backupSettings()
                end
    
                BBF.ActionBarIconZoom()
                ChangeHotkeyWidth(32)
    
                if not BBF.hookedActionBarTextWidth then
                    hooksecurefunc("ActionButton_UpdateHotkeys", function(self)
                        if BBF.hotkeyCancel then return end
                        self.HotKey:SetWidth(32)
                    end)
                    BBF.hookedActionBarTextWidth = true
                end
                BBF.hotkeyCancel = nil
    
                local a,b,c,d,e = TargetFrameToTPortrait:GetPoint()
                TargetFrameToTPortrait:SetPoint(a,b,c,3,-3)
                TargetFrameToTPortrait:SetSize(40,40)
    
                local a,b,c,d,e = FocusFrameToTPortrait:GetPoint()
                FocusFrameToTPortrait:SetPoint(a,b,c,5,-5)
                FocusFrameToTPortrait:SetSize(36,36)
    
                local a,b,c,d,e = PetFrameHealthBar:GetPoint()
                PetFrameHealthBar:SetPoint(a,b,c,46,e)
                local a,b,c,d,e = PetFrameManaBar:GetPoint()
                PetFrameManaBar:SetPoint(a,b,c,46,e)
    
                if not BetterBlizzFramesDB.biggerHealthbars then
                    local a,b,c,d,e = TargetFrameNameBackground:GetPoint()
                    TargetFrameNameBackground:SetPoint(a,b,c,-107,-23)
                    TargetFrameNameBackground:SetHeight(18)
                    local a,b,c,d,e = TargetFrameHealthBar:GetPoint()
                    TargetFrameHealthBar:SetPoint(a,b,c,-107,e)
                    local a,b,c,d,e = TargetFrameManaBar:GetPoint()
                    TargetFrameManaBar:SetPoint(a,b,c,-107,e)
    
                    local a,b,c,d,e = FocusFrameNameBackground:GetPoint()
                    FocusFrameNameBackground:SetPoint(a,b,c,-107,-23)
                    FocusFrameNameBackground:SetHeight(18)
                    local a,b,c,d,e = FocusFrameHealthBar:GetPoint()
                    FocusFrameHealthBar:SetPoint(a,b,c,-107,e)
                    local a,b,c,d,e = FocusFrameManaBar:GetPoint()
                    FocusFrameManaBar:SetPoint(a,b,c,-107,e)
                end
    
                if C_AddOns.IsAddOnLoaded("Bartender4") then return end
                if C_AddOns.IsAddOnLoaded("Dominos") then return end
                if BBF.isMoP then return end
    
                MainMenuBarTextureExtender:Hide()
                MainMenuBarTexture3:SetPoint("BOTTOM", MainMenuBarArtFrame, "BOTTOM", 371, 0)
                MainMenuBarTexture3:SetWidth(260)
                CharacterMicroButton:SetPoint("BOTTOMLEFT", MainMenuBarArtFrame, "BOTTOMLEFT", 550, 2)
                SpellbookMicroButton:SetPoint("BOTTOMLEFT", CharacterMicroButton, "BOTTOMRIGHT", -3.5, 0)
                TalentMicroButton:SetPoint("BOTTOMLEFT", SpellbookMicroButton, "BOTTOMRIGHT", -3.5, 0)
                AchievementMicroButton:SetPoint("BOTTOMLEFT", TalentMicroButton, "BOTTOMRIGHT", -3.5, 0)
                QuestLogMicroButton:SetPoint("BOTTOMLEFT", AchievementMicroButton, "BOTTOMRIGHT", -3.5, 0)
                GuildMicroButton:SetPoint("BOTTOMLEFT", QuestLogMicroButton, "BOTTOMRIGHT", -3.5, 0)
                CollectionsMicroButton:SetPoint("BOTTOMLEFT", GuildMicroButton, "BOTTOMRIGHT", -3.5, 0)
                PVPMicroButton:SetPoint("BOTTOMLEFT", CollectionsMicroButton, "BOTTOMRIGHT", -3.5, 0)
                LFGMicroButton:SetPoint("BOTTOMLEFT", PVPMicroButton, "BOTTOMRIGHT", -3.5, 0)
                if EJMicroButton then
                    EJMicroButton:SetPoint("BOTTOMLEFT", LFGMicroButton, "BOTTOMRIGHT", -3.5, 0)
                    MainMenuMicroButton:SetPoint("BOTTOMLEFT", EJMicroButton, "BOTTOMRIGHT", -3.5, 0)
                else
                    MainMenuMicroButton:SetPoint("BOTTOMLEFT", LFGMicroButton, "BOTTOMRIGHT", -3.5, 0)
                end
                HelpMicroButton:SetPoint("BOTTOMLEFT", MainMenuMicroButton, "BOTTOMRIGHT", -3.5, 0)
    
                MainMenuBarBackpackButton:SetPoint("BOTTOMRIGHT", MainMenuBarArtFrame, "BOTTOMRIGHT", -25, 6)
                CharacterBag1Slot:SetPoint("RIGHT", CharacterBag0Slot, "LEFT", -2, 0)
                CharacterBag2Slot:SetPoint("RIGHT", CharacterBag1Slot, "LEFT", -2, 0)
                CharacterBag3Slot:SetPoint("RIGHT", CharacterBag2Slot, "LEFT", -2, 0)
    
                MainMenuBarBackpackButton:SetSize(32, 32)
                MainMenuBarBackpackButtonNormalTexture:SetSize(51, 52)
                for i = 0, 3 do
                    local border = _G["CharacterBag" .. i .. "SlotNormalTexture"]
                    local icon = _G["CharacterBag" .. i .. "SlotIconTexture"]
                    icon:SetSize(32, 33)
                    icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
                    border:SetSize(52, 53)
                end
    
                MainMenuExpBar:SetWidth(1012)
                MainMenuExpBar:SetPoint("TOP", MainMenuBar, "TOP", -10, 0)
                MainMenuXPBarTexture0:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", -382, 3)
                MainMenuXPBarTexture0:SetWidth(255)
                MainMenuXPBarTexture1:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", -126, 3)
                MainMenuXPBarTexture1:SetWidth(255)
                MainMenuXPBarTexture2:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", 126, 3)
                MainMenuXPBarTexture2:SetWidth(255)
                MainMenuXPBarTexture3:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", 381, 3)
                MainMenuXPBarTexture3:SetWidth(255)
                MainMenuBarRightEndCap:SetPoint("BOTTOM", MainMenuBarArtFrame, "BOTTOM", 533, 0)
    
                MainMenuMaxLevelBar0:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", -382, 2)
                MainMenuMaxLevelBar0:SetWidth(255)
                MainMenuMaxLevelBar1:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", -126, 2)
                MainMenuMaxLevelBar1:SetWidth(255)
                MainMenuMaxLevelBar2:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", 126, 2)
                MainMenuMaxLevelBar2:SetWidth(255)
                MainMenuMaxLevelBar3:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", 381, 2)
                MainMenuMaxLevelBar3:SetWidth(254)
    
                ReputationWatchBar:SetWidth(1012)
                ReputationWatchBar.StatusBar:SetWidth(1015)
                ReputationWatchBar:SetPoint("TOP", MainMenuBar, "TOP", -13, 0)
                ReputationWatchBar.StatusBar.XPBarTexture0:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", -382, 3)
                ReputationWatchBar.StatusBar.XPBarTexture0:SetWidth(255)
                ReputationWatchBar.StatusBar.XPBarTexture1:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", -126, 3)
                ReputationWatchBar.StatusBar.XPBarTexture1:SetWidth(255)
                ReputationWatchBar.StatusBar.XPBarTexture2:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", 126, 3)
                ReputationWatchBar.StatusBar.XPBarTexture2:SetWidth(255)
                ReputationWatchBar.StatusBar.XPBarTexture3:SetPoint("BOTTOM", MainMenuExpBar, "BOTTOM", 381, 3)
                ReputationWatchBar.StatusBar.XPBarTexture3:SetWidth(255)
            else
                BBF.hotkeyCancel = true
                MainMenuBarTextureExtender:Show()
                ChangeHotkeyWidth(28)
                restoreSettings()
                BBF.ActionBarIconZoom()
            end
        end
    end
else
    function BBF.FixStupidBlizzPTRShit()
        if BetterBlizzFramesDB.playerFrameOCD then
            if C_AddOns.IsAddOnLoaded("DragonflightUI") then
                if not BBF.dfuiOcdWarning then
                    BBF.dfuiOcdWarning = true
                    BBF.Print(L["Print_DragonflightUI_Skipping_OCD_Tweaks"])
                end
                return
            end

            if not OCDFramesPresent({
                "TargetFrameToTPortrait", "FocusFrameToTPortrait", "TargetFrameBackground",
            }) then
                return
            end

            BBF.ActionBarIconZoom()
            BBF.hotkeyCancel = nil

            local a,b,c,d,e = TargetFrameToTPortrait:GetPoint()
            TargetFrameToTPortrait:SetPoint(a,b,c,5,-5)
            TargetFrameToTPortrait:SetSize(36,36)

            local a,b,c,d,e = FocusFrameToTPortrait:GetPoint()
            FocusFrameToTPortrait:SetPoint(a,b,c,5,-5)
            FocusFrameToTPortrait:SetSize(36,36)

            if not BBF.tfbFix then
                hooksecurefunc(TargetFrameBackground, "SetSize", function()
                    TargetFrameBackground:SetHeight(40)
                end)
                BBF.tfbFix = true
            end
        else
            -- BBF.hotkeyCancel = true
            -- ChangeHotkeyWidth(28)
            BBF.ActionBarIconZoom()
        end
    end
end

local function TurnTestModesOff()
    BetterBlizzFramesDB.absorbIndicatorTestMode = false
    BetterBlizzFramesDB.questIndicatorTestMode = false
end

local function executeCustomCode()
    if BetterBlizzFramesDB and BetterBlizzFramesDB.customCode == defaultSettings.customCode then return end
    if BetterBlizzFramesDB and BetterBlizzFramesDB.customCode then
        local function fontMissing(path)
            if not BBF.testFont then
                BBF.testFont = UIParent:CreateFontString()
            end
            return not pcall(BBF.testFont.SetFont, BBF.testFont, path, 12, "")
        end
        local function quoted(q)
            return function(path)
                if fontMissing((path:gsub("\\\\", "\\"))) then
                    return q .. STANDARD_TEXT_FONT:gsub("\\", "\\\\") .. q
                end
            end
        end
        local code = BetterBlizzFramesDB.customCode
        code = code:gsub('"([^"\n]-%.[oOtT][tT][fF])"', quoted('"'))
        code = code:gsub("'([^'\n]-%.[oOtT][tT][fF])'", quoted("'"))
        code = code:gsub("%[%[([^\n]-%.[oOtT][tT][fF])%]%]", function(path)
            if fontMissing(path) then
                return "[[" .. STANDARD_TEXT_FONT .. "]]"
            end
        end)
        local function textureFallback(path)
            local lower = path:lower()
            if not lower:find("^interface[\\/]+addons[\\/]") then return end
            local fallback = lower:find("mask") and "Interface\\Common\\common-iconmask"
                or lower:find("edge") and "Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\MoTextures\\LoCEdge.png"
            if not fallback then return end
            if not BBF.testTexture then
                BBF.testTexture = UIParent:CreateTexture()
            end
            BBF.testTexture:SetTexture(path)
            if not BBF.testTexture:GetTextureFileID() then
                return fallback
            end
        end
        local function quotedTexture(q)
            return function(path)
                local fallback = textureFallback((path:gsub("\\\\", "\\")))
                if fallback then
                    return q .. fallback:gsub("\\", "\\\\") .. q
                end
            end
        end
        code = code:gsub('"([iI][nN][tT][eE][rR][fF][aA][cC][eE][^"\n]-)"', quotedTexture('"'))
        code = code:gsub("'([iI][nN][tT][eE][rR][fF][aA][cC][eE][^'\n]-)'", quotedTexture("'"))
        code = code:gsub("%[%[([iI][nN][tT][eE][rR][fF][aA][cC][eE][^\n]-)%]%]", function(path)
            local fallback = textureFallback(path)
            if fallback then
                return "[[" .. fallback .. "]]"
            end
        end)
        local func, errorMsg = loadstring(code, "BBF Custom Code")
        if func then
            xpcall(func, geterrorhandler())
        else
            BBF.Print(string.format(L["Print_Error_In_Custom_Code"], errorMsg))
        end
    end
end

function BBF.AddBackgroundTextureToUnitFrames(frame, tot)
    if not BetterBlizzFramesDB.addUnitFrameBgTexture then
        if frame.bbfBgTexture then
            frame.bbfBgTexture:Hide()
        end
        return
    end

    local color = BetterBlizzFramesDB.unitFrameBgTextureColor
    if frame.bbfBgTexture then
        frame.bbfBgTexture:Show()
        frame.bbfBgTexture:SetColorTexture(unpack(color))
        return
    end
    local bgTex = frame:CreateTexture(nil, "BACKGROUND", nil, -1)
    bgTex:SetColorTexture(unpack(color))

    local topAnchor = frame.healthbar or frame.HealthBar or frame
    local bottomAnchor = frame.manabar or frame

    if tot then
        bgTex:SetPoint("TOPLEFT", topAnchor, "TOPLEFT", -3, 0)
        bgTex:SetPoint("BOTTOMRIGHT", bottomAnchor, "BOTTOMRIGHT", 0, 0)
    else
        bgTex:SetPoint("TOPLEFT", topAnchor, "TOPLEFT", 0, 0)
        bgTex:SetPoint("BOTTOMRIGHT", bottomAnchor, "BOTTOMRIGHT", 0, 0)
    end
    if frame.Background then
        frame.Background:Hide()
    end
    if PlayerFrameBackground then
        PlayerFrameBackground:SetHeight(17.5)
    end

    frame.bbfBgTexture = bgTex

    if not BBF.bgTextureHook then
        local function OnCheckClassification(self)
            local classification = UnitClassification(self.unit)
            if classification == "minus" then
                self.bbfBgTexture:SetPoint("TOPLEFT", self.healthbar, "TOPLEFT", 0, 0)
                self.bbfBgTexture:SetPoint("BOTTOMRIGHT", self.healthbar, "BOTTOMRIGHT", 0, 0)
                self.bgTextureMinusChange = true
            elseif self.bgTextureMinusChange then
                self.bbfBgTexture:SetPoint("TOPLEFT", self.healthbar, "TOPLEFT", 0, 0)
                self.bbfBgTexture:SetPoint("BOTTOMRIGHT", self.manabar, "BOTTOMRIGHT", 0, 0)
                self.bgTextureMinusChange = nil
            end
        end
        if TargetFrame_CheckClassification then
            hooksecurefunc("TargetFrame_CheckClassification", OnCheckClassification)
        else
            hooksecurefunc(TargetFrame, "CheckClassification", OnCheckClassification)
            hooksecurefunc(FocusFrame, "CheckClassification", OnCheckClassification)
        end
        BBF.bgTextureHook = true
    end
end

function BBF.UnitFrameBackgroundTexture()
    BBF.AddBackgroundTextureToUnitFrames(PlayerFrame)
    BBF.AddBackgroundTextureToUnitFrames(TargetFrame)
    BBF.AddBackgroundTextureToUnitFrames(FocusFrame)

    BBF.AddBackgroundTextureToUnitFrames(TargetFrameToT, true)
    BBF.AddBackgroundTextureToUnitFrames(FocusFrameToT, true)
    BBF.AddBackgroundTextureToUnitFrames(PetFrame, true)
end

-- Event registration for PLAYER_LOGIN
local Frame = CreateFrame("Frame")
Frame:RegisterEvent("PLAYER_LOGIN")
--Frame:RegisterEvent("PLAYER_ENTERING_WORLD")
Frame:SetScript("OnEvent", function(...)
    CheckForUpdate()
    --BBF.HideFrames()
    DisableClickForClassSpecificFrame()
    BBF.UnclampMinimap()
    BBF.MoveToTFrames()
    BBF.HookHealthbarColors()
    BBF.UnitFrameBackgroundTexture()
    if BetterBlizzFramesDB.classPortraits then
        BBF.ClassPortraits()
    end
    if BBF.isMoP then
        BBF.NudgeTargetPortraits()
    end
    BBF.ClassColorReputationCaller()
    if BBF.SetupLoCFrame then
        BBF.SetupLoCFrame()
    end
    BBF.RefreshLossOfControl()
    BBF.EnableQueueTimer()
    BBF.LegacyBlueCombos()
    C_Timer.After(6, BBF.CheckLeatrixClassColorConflict)

    C_Timer.After(0.5, function()
        BBF.PlayerReputationColor()
        BBF.SetCustomFonts()
        BBF.UpdateCustomTextures()
        BBF.XpBarTexture()
        BBF.QuestXpBar()
        BBF.HealPredictionColor()
        BBF.HideHealPrediction()
        BBF.SetResourcePosition()
        ScaleClassResource()
    end)

    local function LoginVariablesLoaded()
        if BBF.variablesLoaded then
            -- add setings updates
            BBF.UpdateUserDarkModeSettings()
            BBF.ChatFilterCaller()

            BBF.HookOverShields()
            if BetterBlizzFramesDB.absorbIndicator then
                BBF.AbsorbCaller()
            end
            BBF.HookCastbarsForEvoker()
            BBF.StealthIndicator()
            BBF.SmoothBars()
            BBF.CastbarRecolorWidgets()
            BBF.CastBarTimerCaller()
            BBF.ShowPlayerCastBarIcon()
            BBF.HookCastbars()
            BBF.CombatIndicator(PlayerFrame, "player")
            BBF.QuestIndicatorCaller()
            BBF.TradeSkillCastsCaller()
            if BetterBlizzFramesDB.hideArenaFrames then
                BBF.HideArenaFrames()
            end

            BBF.ScaleUnitFrames()
            BBF.MoveToTFrames()
            BBF.UpdateUserAuraSettings()
            --BBF.HookPlayerAndTargetAuras()a
            if BetterBlizzFramesDB.enableMasque then
                BBF.SetupMasqueSupport()
            end


            -- local hidePartyName = BetterBlizzFramesDB.hidePartyNames
            -- local hidePartyRole = BetterBlizzFramesDB.hidePartyRoles
            -- if hidePartyName or hidePartyRole then
            --     BBF.OnUpdateName()
            -- end

            if BetterBlizzFramesDB.playerFrameOCD then
                BBF.FixStupidBlizzPTRShit()
            end
            BBF.AllNameChanges()
            C_Timer.After(0.2, function()
                BBF.HideFrames()
            end)
            C_Timer.After(0.3, function()
                -- if BetterBlizzFramesDB.classColorTargetNames and BetterBlizzFramesDB.classColorLevelText then
                --     BBF.HookLevelText()
                -- end
                BBF.HookPlayerAndTargetAuras()
                if BetterBlizzFramesDB.playerFrameOCD then
                    BBF.FixStupidBlizzPTRShit()
                end
                if BetterBlizzFramesDB.classColorFrames then
                    BBF.UpdateFrames()
                end
                BBF.DarkmodeFrames()
                --BBF.ClassColorPlayerName()
                --BBF.CheckForAuraBorders() bodify cata
                -- if BetterBlizzFramesDB.useMiniFocusFrame then
                --     BBF.MiniFocusFrame()
                -- end
                if BetterBlizzFramesDB.biggerHealthbars then
                    BBF.HookBiggerHealthbars()
                end
                BBF.BiggerDefaultPartyFrames()
                BBF.HookHideManabars()
                BBF.PlayerElite(BetterBlizzFramesDB.playerEliteFrameMode)
                BBF.ToggleCastbarInterruptIcon()
                BBF.UpdateCastbars()
                BBF.ChangeCastbarSizes()
                BBF.HideFrames()
                BBF.ShowCooldownDuringCC()
                --BBF.HookUnitFrameName()
            end)
            if BetterBlizzFramesDB.partyCastbars or BetterBlizzFramesDB.petCastbar then
                BBF.CreateCastbars()
            end

        else
            C_Timer.After(1, function()
                LoginVariablesLoaded()
            end)
        end
    end
    LoginVariablesLoaded()

    if BetterBlizzFramesDB.reopenOptions then
        --InterfaceOptionsFrame_OpenToCategory(BetterBlizzFrames)
        Settings.OpenToCategory(BBF.category:GetID())
        BetterBlizzFramesDB.reopenOptions = false
    end

    executeCustomCode()
end)

-- Slash command
SLASH_BBF1 = "/BBF"
SlashCmdList["BBF"] = function(msg)
    local command, arg = msg:match("^(%S*)%s*(.-)$") -- Capture the command and argument
    command = string.lower(command or "")

    if command == "news" then
        NewsUpdateMessage()
    elseif command == "reset" then
        BBF.ShowPopup("CONFIRM_RESET_BETTERBLIZZFRAMESDB")
    elseif command == "whitelist" or command == "wl" then
        if arg and arg ~= "" then
            if tonumber(arg) then
                -- The argument is a number, treat it as a spell ID
                local spellId = tonumber(arg)
                local spellName, _, icon = GetSpellInfo(spellId)
                if spellName then
                    local iconString = "|T" .. icon .. ":16:16:0:0|t" -- Format the icon for display
                    BBF.auraWhitelist(spellId)
                    BBF.Print(iconString .. " " .. spellName .. " (" .. spellId .. ")" .. L["Print_Added_To_Whitelist_With_Icon"])
                else
                    BBF.Print(L["Print_Error_Invalid_Spell_ID"])
                end
            else
                -- The argument is not a number, treat it as a spell name
                local spellName = arg
                BBF.auraWhitelist(spellName)
                BBF.Print(spellName .. L["Print_Added_To_Whitelist_Name"])
            end
        else
            BBF.Print(L["Print_Usage_Whitelist"])
        end
    elseif command == "blacklist" or command == "bl" then
        if arg and arg ~= "" then
            if tonumber(arg) then
                -- The argument is a number, treat it as a spell ID
                local spellId = tonumber(arg)
                local spellName, _, icon = GetSpellInfo(spellId)
                if spellName then
                    local iconString = "|T" .. icon .. ":16:16:0:0|t" -- Format the icon for display
                    BBF.auraBlacklist(spellId)
                    BBF.Print(iconString .. " " .. spellName .. " (" .. spellId .. ")" .. L["Print_Added_To_Blacklist_With_Icon"])
                else
                    BBF.Print(L["Print_Error_Invalid_Spell_ID"])
                end
            else
                -- The argument is not a number, treat it as a spell name
                local spellName = arg
                BBF.auraBlacklist(spellName)
                BBF.Print(spellName .. L["Print_Added_To_Blacklist_Name"])
            end
        else
            BBF.Print(L["Print_Usage_Blacklist"])
        end
    elseif command == "ver" or command == "version" then
        BBF.Print(addonUpdates, true)
    elseif command == "dump" then
        local exportVersion = BetterBlizzFramesDB.exportVersion or L["Chat_No_Export_Version"]
        BBF.Print("\n\n"..exportVersion)
    elseif command == "discord" then
        BBF.ShowPopup("BBF_DISCORD")
    elseif command == "profiles" then
        BBF.CreateIntroMessageWindow()
    else
        -- InterfaceOptionsFrame_OpenToCategory(BetterBlizzFrames)
        if not BBF.category then
            BBF.Print(L["Print_Settings_Disabled"])
            --BBF.InitializeOptions()
            --Settings.OpenToCategory(BBF.category:GetID())
        else
            BBF.LoadGUI()
        end
    end
end

local function MoveableSettingsPanel(talents)
    if C_AddOns.IsAddOnLoaded("BlizzMove") or C_AddOns.IsAddOnLoaded("MoveAny") then return end
    if BetterBlizzFramesDB.dontMoveSettingsPanel then return end
    if not talents then
        local frame = SettingsPanel
        if frame and not frame:GetScript("OnDragStart") then
            frame:RegisterForDrag("LeftButton")
            frame:SetScript("OnDragStart", frame.StartMoving)
            frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
            frame:SetUserPlaced(false)
            frame:ClearAllPoints()
            frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
    else
        local talentFrame = PlayerTalentFrame
        if talentFrame and not talentFrame:GetScript("OnDragStart") then
            talentFrame:SetMovable(true)
            talentFrame:RegisterForDrag("LeftButton")
            talentFrame:SetScript("OnDragStart", talentFrame.StartMoving)
            talentFrame:SetScript("OnDragStop", talentFrame.StopMovingOrSizing)
        end
    end
end

-- Event registration for PLAYER_LOGIN
local First = CreateFrame("Frame")
First:RegisterEvent("ADDON_LOADED")
First:SetScript("OnEvent", function(_, event, addonName)
    if event == "ADDON_LOADED" and addonName then
        if addonName == "BetterBlizzFrames" then
            BetterBlizzFramesDB.wasOnLoadingScreen = true
            BBF.ApplyLocale()

            if BetterBlizzFramesDB.hasSaved and not BetterBlizzFramesDB.mopUpdates then
                BetterBlizzFramesDB.legacyComboXPos = -44
                BetterBlizzFramesDB.legacyComboYPos = -9
                BetterBlizzFramesDB.legacyComboScale = 1
                BetterBlizzFramesDB.mopUpdates = true
                if not (BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg) then
                    BBF.popupBuilders["BBF_MOP_UPDATE"] = function() return {
                        text = L["Popup_Cata_Update_Text"],
                        buttons = {
                            { text = L["Yes"] },
                        },
                    } end
                    BBF.ShowPopup("BBF_MOP_UPDATE")
                end
            elseif not BetterBlizzFramesDB.hasSaved then
                BetterBlizzFramesDB.mopUpdates = true
            end

            InitializeSavedVariables()
            FetchAndSaveValuesOnFirstLogin()
            if BetterBlizzFramesDB.mirroredNames then
                BetterBlizzFramesDB.moveNames = true
            end
            if BetterBlizzFramesDB.moveResource ~= nil then
                if BetterBlizzFramesDB.moveResource and BetterBlizzFramesDB.moveResourceStackPos then
                    for movedClass in pairs(BetterBlizzFramesDB.moveResourceStackPos) do
                        BetterBlizzFramesDB["moveResource" .. movedClass] = true
                    end
                end
                BetterBlizzFramesDB.moveResource = nil
            end
            if not BetterBlizzFramesDB.fontOutlineFix then
                local outlineKeys = {
                    "unitFrameFontOutline", "unitFrameValueFontOutline",
                    "partyFrameFontOutline", "actionBarFontOutline", "actionBarKeyFontOutline"
                }
                for _, key in ipairs(outlineKeys) do
                    local val = BetterBlizzFramesDB[key]
                    if val == "THINOUTLINE" then
                        BetterBlizzFramesDB[key] = "OUTLINE"
                    elseif val == "NONE" then
                        BetterBlizzFramesDB[key] = ""
                    end
                end
                BetterBlizzFramesDB.fontOutlineFix = true
            end
            if not BetterBlizzFramesDB.fontSizeNumFix then
                local sizeKeys = {
                    "unitFrameFontSize", "unitFrameValueFontSize",
                    "partyFrameFontSize", "partyFrameStatusFontSize",
                    "actionBarFontSize", "actionBarKeyFontSize", "actionBarChargeFontSize"
                }
                for _, key in ipairs(sizeKeys) do
                    local val = BetterBlizzFramesDB[key]
                    if type(val) == "string" then
                        BetterBlizzFramesDB[key] = tonumber(val) or val
                    end
                end
                BetterBlizzFramesDB.fontSizeNumFix = true
            end
            BBF.MigrateFontDefaults(10)
            BBF.InitRacialIndicatorRaces()
            BBF.MigrateClassicIndicators(BetterBlizzFramesDB)
            TurnTestModesOff()
            BBF.FixLegacyComboPointsLocation()
            BBF.AlwaysShowLegacyComboPoints()
            BBF.GenericLegacyComboSupport()
            BBF.ChangeTotemFrameScale()
            BBF.ZoomDefaultActionbarIcons()
            BBF.ActionBarRangeColor()
            BBF.SnowfallKeypress()
            BBF.ShortenKeybinds()
            BBF.FastLoot()
            BBF.ActionBarCooldownFont()
            BBF.ActionBarCooldownTextColor()
            BBF.ActionBarStackTextColor()
            BBF.CDFinishEffect()
            --TurnOnEnabledFeaturesOnLogin()
            BBF.RaiseTargetCastbarStratas()
            BBF.ReduceEditModeAlpha()
            BBF.RemoveAddonCategories()
            BBF.CenterCurrentValueOnBars()
            BBF.StatusBarTextExtra()
            BBF.HideTooltip()
            BBF.ColorTooltips()
            BBF.UpdateToTStrata()
            BBF.FlipPortraits()
            BBF.UpdateAuraCollapseButton()

            if not BetterBlizzFramesDB.disableHealAbsorbRecolor then
                local function SkinUnitFrameHealAbsorbBar(bar)
                    bar.Fill:SetTexture(texture, true, true)
                    bar.Fill:SetVertexColor(1, 1, 1, 1)
                end

                SkinUnitFrameHealAbsorbBar(TargetFrame.HealthBar.HealAbsorbBar)
                SkinUnitFrameHealAbsorbBar(FocusFrame.HealthBar.HealAbsorbBar)
                SkinUnitFrameHealAbsorbBar(PlayerFrame.HealthBar.HealAbsorbBar)
            end

            C_Timer.After(1, function()
                BBF.HookStatusBarText()
                BBF.FontColors()
                MoveableSettingsPanel()
            end)

            if BetterBlizzFramesDB.partyCastbarHideBorder then
                BetterBlizzFramesDB.partyCastbarShowBorder = false
                BetterBlizzFramesDB.partyCastbarHideBorder = nil
            end

            if BetterBlizzFramesDB.hideLossOfControlFrameLines == nil then
                if BetterBlizzFramesDB.hideLossOfControlFrameBg then
                    BetterBlizzFramesDB.hideLossOfControlFrameLines = true
                end
            end

            if BetterBlizzFramesDB.enableLoCFrame == nil and (BetterBlizzFramesDB.hideLossOfControlFrameBg or BetterBlizzFramesDB.hideLossOfControlFrameLines) and BBF.LoC.Supported() then
                BetterBlizzFramesDB.enableLoCFrame = true
                BBF.locTweaksMigrated = true
            end

            if not BetterBlizzFramesDB.updatePopup220 then
                BetterBlizzFramesDB.updatePopup220 = true
                if BetterBlizzFramesDB.hasSaved and not (BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg) then
                    C_Timer.After(7, function()
                        BBF.ShowPopup("BBF_UPDATE_220")
                    end)
                end
            end

            if not BetterBlizzFramesDB.systemMessagesSpamNotice then
                BetterBlizzFramesDB.systemMessagesSpamNotice = true
                if BetterBlizzFramesDB.filterSystemMessages and not (BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg) then
                    C_Timer.After(7, function()
                        BBF.ShowPopup("BBF_SYSTEM_MESSAGES_SPAM")
                    end)
                end
            end

            if not BetterBlizzFramesDB.updatePopup226 then
                BetterBlizzFramesDB.updatePopup226 = true
                if BetterBlizzFramesDB.hasSaved and not (BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg) and BBF.Update226Text() then
                    C_Timer.After(7, function()
                        BBF.ShowPopup("BBF_UPDATE_226")
                    end)
                end
            end
    
            if BetterBlizzFramesDB.skipUpdateMsg then
                BetterBlizzFramesDB.skipUpdateMsg = nil
                BBF.skippedUpdateMsg = true
            end

            if not BetterBlizzFramesDB.optimizedAuraLists then
                if BetterBlizzFramesDB.hasSaved then
                    BetterBlizzFramesDB.auraBackups = {}
                    BetterBlizzFramesDB.auraBackups.whitelist = BetterBlizzFramesDB.auraWhitelist
                    BetterBlizzFramesDB.auraBackups.blacklist = BetterBlizzFramesDB.auraBlacklist

                    local optimizedWhitelist = {}
                    for _, aura in ipairs(BetterBlizzFramesDB["auraWhitelist"]) do
                        local key = aura["id"] or string.lower(aura["name"])
                        local flags = aura["flags"] or {}
                        local entryColors = aura["entryColors"] or {}
                        local textColors = entryColors["text"] or {}

                        optimizedWhitelist[key] = {
                            name = aura["name"] or nil,
                            id = aura["id"] or nil,
                            important = flags["important"] or nil,
                            pandemic = flags["pandemic"] or nil,
                            enlarged = flags["enlarged"] or nil,
                            compacted = flags["compacted"] or nil,
                            color = {textColors["r"] or 0, textColors["g"] or 1, textColors["b"] or 0, textColors["a"] or 1}
                        }
                    end
                    BetterBlizzFramesDB.auraWhitelist = optimizedWhitelist

                    local optimizedBlacklist = {}
                    for _, aura in ipairs(BetterBlizzFramesDB["auraBlacklist"]) do
                        local key = aura["id"] or string.lower(aura["name"])

                        optimizedBlacklist[key] = {
                            name = aura["name"] or nil,
                            id = aura["id"] or nil,
                            showMine = aura["showMine"] or nil,
                        }
                    end
                    BetterBlizzFramesDB.auraBlacklist = optimizedBlacklist


                    BetterBlizzFramesDB.optimizedAuraLists = true
                else
                    BetterBlizzFramesDB.optimizedAuraLists = true
                end
            end

            BBF.InitializeOptions()
        elseif addonName == "Blizzard_TalentUI" and _G.PlayerTalentFrame then
            MoveableSettingsPanel(true)
        end
    end
end)

local function OnVariablesLoaded(self, event)
    if event == "VARIABLES_LOADED" then
        BBF.variablesLoaded = true
    end
end

-- Register the frame to listen for the "VARIABLES_LOADED" event
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("VARIABLES_LOADED")
eventFrame:SetScript("OnEvent", OnVariablesLoaded)

local PlayerEnteringWorld = CreateFrame("frame")
PlayerEnteringWorld:SetScript("OnEvent", function()
    BBF.DarkmodeFrames()
    BBF.ClickthroughFrames()
    BBF.CheckForAuraBorders()
    if BBF.isMoP or BBF.isTBC or BBF.isEra then
        BBF.HookAndUpdatePartyFrameRangeAlpha(true)
    end
    if BBF.RepositionBuffFrame then
        BBF.RepositionBuffFrame()
    end
    if BetterBlizzFramesDB.playerFrameOCD then
        ChangeHotkeyWidth(32)
    end
end)
PlayerEnteringWorld:RegisterEvent("PLAYER_ENTERING_WORLD")


if EclipseBarFramePowertext then
    hooksecurefunc(EclipseBarFramePowertext, "Hide", function(self)
        self:Show()
    end)
end

if RuneFrame then
    RuneFrame:SetFrameStrata("MEDIUM")
end

local function FixBlizzardHealthBackground(self, unit)
    if UnitExists(unit) and UnitClassification(unit) == "minus" then
        local height = BetterBlizzFramesDB.biggerHealthbars and 25 or 14
        self:SetHeight(height)
    else
        self:SetHeight(40)
    end
end

if TargetFrameBackground then
    hooksecurefunc(TargetFrameBackground, "SetSize", function(self)
        FixBlizzardHealthBackground(self, "target")
    end)
end

if FocusFrameBackground then
    hooksecurefunc(FocusFrameBackground, "SetSize", function(self)
        FixBlizzardHealthBackground(self, "focus")
    end)
end

function BBF.ReduceEditModeAlpha(disable)
    if not BetterBlizzFramesDB.reduceEditModeSelectionAlpha and not disable then return end
    local alpha = (disable and 1) or BetterBlizzFramesDB.editModeSelectionAlpha or 0.15

    local frames = {
        ArcheologyDigsiteProgressBar,
        BagsBar,
        BossTargetFrameContainer,
        BuffFrame,
        ChatFrame1,
        CompactArenaFrame,
        CompactRaidFrameContainer,
        DebuffFrame,
        DurabilityFrame,
        ExtraAbilityContainer,
        FocusFrame,
        GameTooltipDefaultContainer,
        LootFrame,
        MainActionBar,
        MainActionBar and MainActionBar.VehicleLeaveButton,
        MicroMenuContainer,
        MinimapCluster,
        ObjectiveTrackerFrame,
        EncounterBar,
        MirrorTimerContainer,
        MultiBarBottomLeft,
        MultiBarBottomRight,
        MultiBarLeft,
        MultiBarRight,
        MultiBar5,
        MultiBar6,
        MultiBar7,
        PartyFrame,
        PetActionBar,
        PetFrame,
        PlayerCastingBarFrame,
        PlayerFrame,
        PossessActionBar,
        StanceBar,
        StatusTrackingBarManager and StatusTrackingBarManager.MainStatusTrackingBarContainer,
        StatusTrackingBarManager and StatusTrackingBarManager.SecondaryStatusTrackingBarContainer,
        TargetFrame,
        TalkingHeadFrame,
        VehicleSeatIndicator,
        EssentialCooldownViewer,
        UtilityCooldownViewer,
        BuffIconCooldownViewer,
        BuffBarCooldownViewer,
        DamageMeter,
    }

    for _, frame in pairs(frames) do
        if frame and frame.Selection then
            frame.Selection:SetAlpha(alpha)
        end
    end
end

local function CreateSmoothSlider(parent, variableToAdjust, title, defaultValue, onChangedCallback)
    local stepSize = 0.05
    local minValue, maxValue = 0, 1

    local initialValue = BetterBlizzFramesDB[variableToAdjust] or defaultValue or maxValue

    -- Create slider options and hide all labels except top
    local options = Settings.CreateSliderOptions(minValue, maxValue, stepSize)
    --options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Top, function() return title end)
    -- Leave all others blank (default behavior is hidden if no formatter is set)

    -- Create the slider
    local slider = CreateFrame("Frame", nil, parent, "MinimalSliderWithSteppersTemplate")
    slider:SetSize(235, 20)
    slider:SetPoint("LEFT", parent, "RIGHT", 10, -2)

    -- Label
    local label = slider:CreateFontString(nil, "OVERLAY", "GameFontNormalMed1")
    label:SetPoint("BOTTOM", slider, "TOP", 0, 1)
    label:SetText(title)
    label:SetTextColor(1,1,1,1)

    -- Initialize with value and options
    slider:Init(initialValue, options.minValue, options.maxValue, options.steps, options.formatters)

    local function RoundToStep(value, step)
        return math.floor((value / step) + 0.5) * step
    end

    -- Register OnValueChanged callback
    slider:RegisterCallback("OnValueChanged", function(_, value)
        local rounded = RoundToStep(value, stepSize)
        BetterBlizzFramesDB.reduceEditModeSelectionAlpha = true
        BetterBlizzFramesDB[variableToAdjust] = rounded
        if onChangedCallback then
            onChangedCallback()
        end
    end, slider)

    return slider
end
C_Timer.After(1, function()
    BBF.EditModeAlphaSlider = CreateSmoothSlider(EditModeManagerFrame.LayoutDropdown, "editModeSelectionAlpha", "Edit Mode Transparency", 0.85, BBF.ReduceEditModeAlpha)
end)


function BBF.BiggerDefaultPartyFrames()
    if not (BetterBlizzFramesDB.biggerHealthbars or BetterBlizzFramesDB.betterDefaultPartyFrames) then return end
    local bigBars = BetterBlizzFramesDB.biggerHealthbars
    local bigNamesInside = bigBars and BetterBlizzFramesDB.biggerHealthbarsNameInside
    local hpHeight = bigBars and 18 or 6
    local barWidth = 71
    local manabar_height = 6
    local barsXPos = 37
    local hpYPos = bigBars and -5.5 or -17
    local manaYPos = -24

    local mfs = {PartyFrame.MemberFrame1, PartyFrame.MemberFrame2, PartyFrame.MemberFrame3, PartyFrame.MemberFrame4}

    for _, mf in ipairs(mfs) do
        local overlay = mf.PartyMemberOverlay
        local portrait = mf.Portrait
        local name = mf.bbfName
        local healthbar = mf.HealthBar
        local manabar = mf.ManaBar
        local bg = mf.Background
        local ogName = overlay.Name
        local auras = mf.AuraFrameContainer

        local texture = overlay.Texture
        if bigBars then
            texture:SetTexture("Interface\\Addons\\BetterBlizzFrames\\media\\classicTextures\\UI-TargetingFrame-NoLevel.png")
        else
            texture:SetTexture("Interface\\TargetingFrame\\UI-FocusFrame-Large")
        end

        texture:SetTexCoord(1, 0, 0, 1)
        texture:SetScale(1.2)
        local p, rt, rp, x, y = portrait:GetPoint()
        texture:SetPoint(p, rt, rp, -17, 2)

        healthbar:SetHeight(hpHeight)
        healthbar:SetWidth(barWidth)
        healthbar:SetPoint("TOPLEFT", x + barsXPos, y + hpYPos)

        manabar:SetHeight(manabar_height)
        manabar:SetWidth(barWidth)
        manabar:SetPoint("TOPLEFT", x + barsXPos, y + manaYPos)

        ogName:SetWidth(barWidth)
        ogName:SetJustifyH("CENTER")
        ogName:ClearAllPoints()
        if bigBars then
            if bigNamesInside then
                ogName:SetPoint("CENTER", healthbar, "CENTER", 0, 0.5)
            else
                ogName:SetPoint("BOTTOM", healthbar, "TOP", 0, 2)
            end
        else
            ogName:SetPoint("BOTTOM", healthbar, "TOP", 0, 1.5)
        end

        name:SetWidth(barWidth)
        name:SetJustifyH("CENTER")
        name:ClearAllPoints()
        if bigBars then
            if bigNamesInside then
                name:SetPoint("CENTER", healthbar, "CENTER", 0, 0.5)
            else
                name:SetPoint("BOTTOM", healthbar, "TOP", 0, 2)
            end
        else
            name:SetPoint("BOTTOM", healthbar, "TOP", 0, 1.5)
        end

        local a, b, c = bg:GetPoint()
        bg:SetPoint(a, b, c, 44, -12)
        bg:SetSize(71, 24)

        auras:ClearAllPoints()
        auras:SetPoint("TOPLEFT", manabar, "BOTTOMLEFT", 2, -3)
    end
end