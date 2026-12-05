-- I did not know what a variable was when I started. I know a little bit more now and I am so sorry.

local L = BBF.L
local addonVersion = "1.00" --too afraid to to touch for now
local addonUpdates = C_AddOns.GetAddOnMetadata("BetterBlizzFrames", "Version")
local sendUpdate = false
BBF.VersionNumber = addonUpdates
BBF.variablesLoaded = false
local isAddonLoaded = C_AddOns.IsAddOnLoaded

local hiddenFrame = CreateFrame("Frame")
hiddenFrame:Hide()

local defaultSettings = {
    showCooldownOnLoC = true,
    lossOfControlSecondaryPosition = "LEFT",
    lossOfControlTextScale = 1,
    lossOfControlCountdownScale = 1,
    lossOfControlTimerScale = 1,
    lossOfControlShowSecondIcon = true,
    lossOfControlSecondIconInterruptsOnly = true,
    lossOfControlShowSchool = true,
    lossOfControlRemoveRedTint = true,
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
    levelTweakPlayerTextScale = 1,
    levelTweakPlayerRingScale = 1,
    levelTweakPlayerHideRing = false,
    levelTweakPlayerX = 0,
    levelTweakPlayerY = 0,
    levelTweakPlayerTextX = 0,
    levelTweakPlayerTextY = 0,
    levelTweakTargetTextScale = 1,
    levelTweakTargetRingScale = 1,
    levelTweakTargetHideRing = false,
    levelTweakTargetX = 0,
    levelTweakTargetY = 0,
    levelTweakTargetTextX = 0,
    levelTweakTargetTextY = 0,
    levelTweakPartyTextScale = 1,
    levelTweakPartyRingScale = 1,
    levelTweakPartyHideRing = false,
    levelTweakPartyX = 0,
    levelTweakPartyY = 0,
    levelTweakPartyTextX = 0,
    levelTweakPartyTextY = 0,
    unitFrameIconTweaks = false,
    iconTweakPlayerLeaderX = 0,
    iconTweakPlayerLeaderY = 0,
    iconTweakPlayerLeaderScale = 1,
    iconTweakPlayerRoleX = 0,
    iconTweakPlayerRoleY = 0,
    iconTweakPlayerRoleScale = 1,
    iconTweakPlayerPvpX = 0,
    iconTweakPlayerPvpY = 0,
    iconTweakPlayerPvpScale = 1,
    iconTweakPlayerCombatX = 0,
    iconTweakPlayerCombatY = 0,
    iconTweakPlayerCombatScale = 1,
    iconTweakTargetLeaderX = 0,
    iconTweakTargetLeaderY = 0,
    iconTweakTargetLeaderScale = 1,
    iconTweakTargetRaidTargetX = 0,
    iconTweakTargetRaidTargetY = 0,
    iconTweakTargetRaidTargetScale = 1,
    iconTweakTargetBossX = 0,
    iconTweakTargetBossY = 0,
    iconTweakTargetBossScale = 1,
    iconTweakTargetQuestX = 0,
    iconTweakTargetQuestY = 0,
    iconTweakTargetQuestScale = 1,
    iconTweakTargetHighLevelX = 0,
    iconTweakTargetHighLevelY = 0,
    iconTweakTargetHighLevelScale = 1,
    iconTweakTargetPvpX = 0,
    iconTweakTargetPvpY = 0,
    iconTweakTargetPvpScale = 1,
    iconTweakTargetThreatX = 0,
    iconTweakTargetThreatY = 0,
    iconTweakTargetThreatScale = 1,
    iconTweakPartyLeaderX = 0,
    iconTweakPartyLeaderY = 0,
    iconTweakPartyLeaderScale = 1,
    iconTweakPartyRoleX = 0,
    iconTweakPartyRoleY = 0,
    iconTweakPartyRoleScale = 1,
    iconTweakPartyPvpX = 0,
    iconTweakPartyPvpY = 0,
    iconTweakPartyPvpScale = 1,
    iconTweakPartyReadyCheckX = 0,
    iconTweakPartyReadyCheckY = 0,
    iconTweakPartyReadyCheckScale = 1,
    iconTweakPartyNotPresentX = 0,
    iconTweakPartyNotPresentY = 0,
    iconTweakPartyNotPresentScale = 1,
    -- General
    enableBigDebuffs = true,
    removeRealmNames = false,
    smallerLevelCircle = true,
    classicPvpIcon = false,
    centerNames = false,
    noPortraitPlayer = true,
    noPortraitTarget = true,
    noPortraitFocus = true,
    noPortraitPet = true,
    noPortraitParty = true,
    noPortraitForeverBorders = true,
    mirroredNames = false,
    pixelBorderSize = 1,
    noPortraitAuraTargetXPos = 0,
    noPortraitAuraTargetYPos = 0,
    noPortraitAuraFocusXPos = 0,
    noPortraitAuraFocusYPos = 0,
    pixelBorderMainSeparateWidth = false,
    pixelBorderMainHealthWidth = 130,
    pixelBorderMainHealthHeight = 22,
    pixelBorderMainManaWidth = 130,
    pixelBorderMainManaHeight = 8,
    pixelBorderMainManaX = 0,
    pixelBorderMainManaY = 0,
    pixelBorderToTSeparateWidth = false,
    pixelBorderToTHealthWidth = 65,
    pixelBorderToTHealthHeight = 15,
    pixelBorderToTManaWidth = 65,
    pixelBorderToTManaHeight = 7,
    pixelBorderToTManaX = 0,
    pixelBorderToTManaY = 2,
    pixelBorderPetSeparateWidth = false,
    pixelBorderPetHealthWidth = 65,
    pixelBorderPetHealthHeight = 15,
    pixelBorderPetManaWidth = 65,
    pixelBorderPetManaHeight = 7,
    pixelBorderPetManaX = 0,
    pixelBorderPetManaY = 2,
    pixelBorderPartySeparateWidth = false,
    pixelBorderPartyHealthWidth = 100,
    pixelBorderPartyHealthHeight = 22,
    pixelBorderPartyManaWidth = 100,
    pixelBorderPartyManaHeight = 8,
    pixelBorderPartyManaX = 0,
    pixelBorderPartyManaY = 3.5,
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
    darkModeMinimap = true,
    darkModeObjectiveFrame = true,
    unitFrameNameBgAlphaOverride = false,
    unitFrameNameBgAlpha = 1,
    darkModeColor = 0.20,
    darkModeColorElite = 0.1,
    darkModeNameplateResource = true,
    classicFramesBronzeTintUnitFrames = true,
    darkerBronzeUnitFrames = false,
    classicFramesBronzeTintCastbars = true,
    classicFramesBronzeTintMinimap = true,
    classicFramesBronzeTintBuffs = false,
    removeBronzeTintActionBars = true,
    removeBronzeTintCastbars = true,
    hideGroupIndicator = false,
    hideFocusCombatGlow = false,
    classicCombatGlow = false,
    removeNameBorder = false,
    removeNameBorderPlayer = true,
    removeNameBorderTarget = true,
    removeNameBorderFocus = true,
    removeNameBorderToT = true,
    removeNameBorderParty = true,
    removeNameBorderPet = true,
    retailTextures = false,
    retailTexturesPrepatch = true,
    symmetricPlayerFrame = false,
    bigHealthbars = false,
    bigHealthbarPlayer = true,
    bigHealthbarTarget = true,
    bigHealthbarParty = true,
    bigHealthbarToT = true,
    bigHealthbarFocus = true,
    bigHealthbarPet = true,
    biggerHealthbarsNameInside = false,
    bigHealthbarExtraLargePlayer = false,
    bigHealthbarExtraLargeTarget = false,
    bigHealthbarExtraLargeFocus = false,
    bigHealthbarExtraLargeToT = false,
    bigHealthbarExtraLargeParty = false,
    bigHealthbarExtraLargePet = false,
    raiseTargetCastbarStrata = true,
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
    enlargedAuraSize = 1.2,
    compactedAuraSize = 0.7,
    onlyPandemicAuraMine = true,
    customCode = "-- Enter custom code below here. Feel free to contact me @bodify",
    queueTimerID = 567458,
    queueTimerWarning = false,
    queueTimerAudio = true,
    queueTimerWarningTime = 6,
    kickPopupSoundName = "Lossa Countered",
    kickPopupFontShadow = true,
    minimizeObjectiveTracker = true,
    fadeMicroMenuExceptQueue = true,
    surrenderArena = true,
    uiWidgetPowerBarScale = 1,
    actionBarArtScale = 1,
    druidAlwaysShowCombos = true,
    createAltManaBarDruid = false,
    createAltManaBarDruidManaOnly = false,
    createAltEnergyBarDruid = false,
    createAltEnergyBarDruidAlways = false,
    foreverComboPoints = false,
    hidePrdComboPoints = false,
    prdResourceNoTargetOnPrd = false,
    prdResourceScale = 1,
    smoothHealthbars = true,
    statusTextExtra = false,
    swapStatusBarTexts = false,
    alwaysHideStatusBarTexts = false,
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
    calmerCombatGlow = false,
    calmerCombatGlowAlpha = 0.65,
    flipPortraits = false,
    easyDarnassian = false,
    targetToTNameUnder = false,
    focusToTNameUnder = false,
    smoothManabars = true,
    foreverMinimapScale = 1,
    tweakPetHappiness = false,
    hidePetHappiness = false,
    minimalPetHappiness = false,
    petHappinessScale = 1,
    petHappinessXPos = 0,
    petHappinessYPos = 0,
    foreverMinimapTitleScale = 1,
    foreverMinimapHideTitle = false,
    foreverMinimapHideCalendar = false,
    minimapClassicMail = false,
    minimapClassicMailScale = 1,
    hideThreatKeepTank = true,
    foreverMinimapXPos = 0,
    foreverMinimapYPos = 12,
    prdResourceXPos = 0,
    prdResourceYPos = 0,
    gladWinTracker = true,
    classicCastbarsPlayerBorder = true,
    legacyBlueComboPoints = true,
    hidePvpTimerText = true,
    playerEliteFrameMode = 1,
    hideObjectiveTracker = true,
    cdManagerBlacklist = {},
    cdManagerPriorityList = {},
    kickPopupFontOutline = "OUTLINE",
    prdSplitLines = true,

    rpNames = true,
    rpNamesFirst = true,
    rpNamesLast = true,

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
    -- Healer Indicator
    healerIndicatorScale = 1,
    healerIndicatorXPos = 0,
    healerIndicatorYPos = 0,
    healerIndicatorAnchor = "CENTER",
    healerIndicatorIcon = true,
    healerIndicatorPortrait = true,
    --Race Indicator
    questIndicator = false,
    questIndicatorScale = 1,
    questIndicatorXPos = 0,
    questIndicatorYPos = 0,
    racialIndicator = false,
    playerDispelGlow = false,
    playerDispelGlowMine = true,
    targetRacialIndicator = true,
    focusRacialIndicator = true,
    racialIndicatorXPos = 0,
    racialIndicatorYPos = 0,
    racialIndicatorScale = 1,
    racialIndicatorNpcs = true,
    racialIndicatorRaceIcons = true,
    racialIndicatorOrc = true,
    racialIndicatorNelf = true,
    racialIndicatorHuman = true,
    racialIndicatorUndead = true,
    racialIndicatorDwarf = true,
    racialIndicatorDarkIronDwarf = true,

    --Party castbars
    partyCastBarScale = 1,
    partyCastBarIconScale = 1,
    partyCastBarXPos = 0,
    partyCastBarYPos = 0,
    partyCastBarWidth = 100,
    partyCastBarHeight = 12,
    partyCastBarTimer = false,
    showPartyCastBarIcon = true,
    partyCastbarIconXPos = 0,
    partyCastbarIconYPos = 0,

    --Pet Castbar
    petCastbar = false,
    petCastBarScale = 1,
    petCastBarIconScale = 1,
    petCastBarXPos = 0,
    petCastBarYPos = 0,
    petCastBarWidth = 103,
    petCastBarHeight = 10,
    showPetCastBarIcon = true,
    petCastBarTimer = false,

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
    targetCastBarHeight = 10,
    targetCastBarTimer = false,
    targetToTAdjustmentOffsetY = 0,

    --Focus castbar
    focusCastBarScale = 1,
    focusCastBarIconScale = 1,
    focusCastBarXPos = 0,
    focusCastBarYPos = 0,
    focusCastBarWidth = 150,
    focusCastBarHeight = 10,
    focusCastBarTimer = false,
    focusToTAdjustmentOffsetY = 0,

    legacyComboXPos = 0,
    legacyComboYPos = 0,
    legacyComboScale = 1,

    --Player castbar
    --playerCastBarScale = 1,
    playerCastBarIconScale = 1,
    playerCastBarWidth = 208,
    playerCastBarHeight = 11,
    playerCastBarTimer = false,
    playerCastBarTimerAnchor = "LEFT",
    playerCastBarTimerRelativeAnchor = "RIGHT",
    playerCastBarTimerXPos = 3,
    playerCastBarTimerYPos = 0,
    playerCastBarTimerSize = 12,
    targetCastBarTimerAnchor = "LEFT",
    targetCastBarTimerRelativeAnchor = "RIGHT",
    targetCastBarTimerXPos = 3,
    targetCastBarTimerYPos = 0,
    targetCastBarTimerSize = 12,
    focusCastBarTimerAnchor = "LEFT",
    focusCastBarTimerRelativeAnchor = "RIGHT",
    focusCastBarTimerXPos = 3,
    focusCastBarTimerYPos = 0,
    focusCastBarTimerSize = 12,
    partyCastBarTimerAnchor = "LEFT",
    partyCastBarTimerRelativeAnchor = "RIGHT",
    partyCastBarTimerXPos = 3,
    partyCastBarTimerYPos = 0,
    partyCastBarTimerSize = 12,

    --Auras
    --playerAuraMaxBuffsPerRow = 10,
    --playerAuraMaxDebuffsPerRow = 10,
    importantAurasFirst = true,
    purgeableAurasFirst = false,
    auraHighlightScale = 1.3,
    auraTooltipSpellID = false,
    auraImportantGlowColor = {1, 0.5, 0, 1},
    auraEnlargedGlowColor = {1, 0.5, 0, 1},
    auraDefensiveGlowColor = {1, 0.662, 0.945, 1},
    auraCCGlowColor = {1, 0.874, 0, 1},
    auraPandemicGlowColor = {1, 0, 0, 1},
    auraSortMethod = "blizzard",
    playerAuraSortMethod = "blizzard",
    auraTimerColor = true,
    auraTimerBaseColor = {1, 0.82, 0, 1},
    auraTimerLowColor = {1, 0.1, 0.1, 1},
    auraTimerLowThreshold = 6,
    auraTimerHighColor = {1, 1, 1, 1},
    auraTimerHighThreshold = 30,
    bigDebuffsMilliseconds = true,
    bigDebuffsLowThreshold = 6,
    bigDebuffsLowColor = {1, 0.1, 0.1, 1},
    bigDebuffsBaseColor = {1, 0.82, 0, 1},
    bigDebuffsHighColor = {1, 1, 1, 1},
    bigDebuffsHighThreshold = 30,
    bigDebuffsTextScale = 1,
    bigDebuffsCustomDebuffs = {},
    bigDebuffsCustomBuffs = {},
    bigDebuffsBlacklist = {},
    bigDebuffsSpellGroups = {},
    bigDebuffsInterrupts = true,
    bigDebuffsPlayer = true,
    bigDebuffsTarget = true,
    bigDebuffsFocus = true,
    bigDebuffsParty = true,
    bigDebuffsPet = true,
    bigDebuffsToT = false,
    bigDebuffsExtraBuffs = true,
    addCooldownFramePlayerAuras = false,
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
    playerAuraSpacingX = 5,
    playerAuraSpacingY = 0,
    auraLegacyBorder = false,
    playerAuraDurationOnIcon = false,
    playerAuraDurationColor = false,
    playerAuraDurationColorRGB = {1, 1, 1, 1},
    hidePlayerWeaponEnchants = false,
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
    auraWidthSpace = 150,
    auraWidthSpaceFocus = 150,
    targetAndFocusSmallAuraScale = 1,
    purgeTextureColorRGB = {0, 0.92, 1, 0.85},
    hiddenIconDirection = "BOTTOM",
    increaseAuraStrata = true,
    castbarCastColor  = {1, 0.7, 0},
    castbarChannelColor = {0, 1, 0},
    castbarUninterruptableColor = {0.7, 0.7, 0.7},

    frameAurasXPos = 0,
    frameAurasYPos = 0,
    frameAuraScale = 0,
    maxAurasOnFrame = 0,
    frameAuraRowAmount = 0,
    frameAuraWidthGap = 0,
    frameAuraHeightGap = 0,

    playerAuraFiltering = false,
    displayDispelGlowAlways = false,
    hidePurgeTexture = false,
    showPurgeTextureOnFriendly = false,
    overShieldsUnitFrames = true,
    overShieldsCompactUnitFrames = true,

    auraImportantDispelIcon = true,
    targetAndFocusArenaNamePartyOverride = true,

    --Target buffs
    maxTargetBuffs = 32,
    maxTargetDebuffs = 16,
    targetBuffEnable = true,
    targetBuffFilterAll = true,
    targetBuffFilterWatchList = false,
    targetBuffFilterLessMinite = false,
    targetBuffFilterPurgeable = false,
    targetBuffFilterOnlyMe = false,
    targetBuffFilterImportant = false,
    targetBuffFilterDefensives = false,
    targetAuraGlows = false,
    targetImportantAuraGlow = true,
    targetAuraDefensiveGlow = true,
    targetAuraCCGlow = true,
    targetBuffPurgeGlow = true,
    targetdeBuffPandemicGlow = false,

    --Target debuffs
    targetdeBuffEnable = true,
    targetdeBuffFilterAll = false,
    targetdeBuffFilterWatchList = false,
    targetdeBuffFilterLessMinite = false,
    targetdeBuffFilterOnlyMe = false,
    targetdeBuffFilterCrowdControl = false,
    targetdeBuffFilterDispellable = false,
    targetdeBuffFilterDispellableAny = false,

    --Focus buffs
    focusBuffEnable = true,
    focusBuffFilterAll = true,
    focusBuffFilterWatchList = false,
    focusBuffFilterLessMinite = false,
    focusBuffFilterOnlyMe = false,
    focusBuffFilterPurgeable = false,
    focusBuffFilterImportant = false,
    focusBuffFilterDefensives = false,
    focusAuraGlows = false,
    focusImportantAuraGlow = true,
    focusAuraDefensiveGlow = true,
    focusAuraCCGlow = true,
    focusBuffPurgeGlow = true,
    focusdeBuffPandemicGlow = false,

    --Focus debuffs
    focusdeBuffEnable = true,
    focusdeBuffFilterAll = false,
    focusdeBuffFilterWatchList = false,
    focusdeBuffFilterLessMinite = false,
    focusdeBuffFilterOnlyMe = false,
    focusdeBuffFilterCrowdControl = false,
    focusdeBuffFilterDispellable = false,
    focusdeBuffFilterDispellableAny = false,

    PlayerAuraFrameBuffFilterWatchList = false,
    PlayerAuraFramedeBuffFilterWatchList = false,
    PlayerAuraFrameBuffFilterLessMinite = false,
    PlayerAuraFramedeBuffFilterLessMinite = false,
    PlayerAuraFrameBuffFilterImportant = false,
    PlayerAuraFrameBuffFilterDefensives = false,
    PlayerAuraFramedeBuffFilterCrowdControl = false,
    prdAurasEnabled = false,
    prdBuffFilterBlacklist = true,
    prdBuffFilterWatchList = true,
    prdBuffFilterDefensives = true,
    prdBuffFilterImportant = true,
    prdBuffFilterLessMinite = false,
    prdBuffFilterOnlyMe = false,
    prdAuraScale = 1,
    prdAuraXPos = 0,
    prdAuraYPos = 0,
    prdAuraRowAmount = 6,
    prdAuraLimit = 6,
    prdAuraAlign = "Center",
    playerAuraGlows = false,
    playerAuraImportantGlow = true,
    playerAuraDefensiveGlow = true,
    playerAuraCCGlow = true,
    showPurgeTextureOnSelf = false,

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

    moveResourceToTargetPaladinBG = true,
    unitFrameBgTextureColor = {0,0,0,0.5},
    unitFrameCastbarBgColor = {0,0,0,0.6},
    unitFrameBgTextureManaColor = {0,0,0,0.5},
    partyRaidFrameBackgroundHealthColor = {0,0,0,0.5},
    partyRaidFrameBackgroundManaColor = {0,0,0,0.5},
    unitFrameFontColorRGB = {1,1,1,1},
    changeUnitFrameFontLevel = true,
    partyFrameFontColorRGB = {1,1,1,1},
    unitFrameValueFontColorRGB = {1,1,1,1},
    actionBarFontColorRGB = {1,1,1,1},
    actionBarRangeColor = false,
    actionBarSlotArt = false,
    snowfallKeypress = false,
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
    changeActionBarCDFont = false,
    changeBuffDurationFont = false,
    actionBarCDTextColor = false,
    actionBarCDTextBaseColor = {1, 1, 0.1, 1},
    actionBarCDTextLowColor = {1, 0.1, 0.1, 1},
    actionBarCDTextHighColor = {1, 1, 1, 1},
    actionBarCDTextLowThreshold = 6,
    actionBarCDTextHighThreshold = 30,
    actionBarCDTextMilliseconds = true,

    -- Custom Healthbar Colors
    customHealthbarColors = false,
    enemyHealthColor = {1, 0, 0, 1},
    friendlyHealthColor = {0, 1, 0, 1},
    neutralHealthColor = {1, 1, 0, 1},
    overrideClassColors = false,
    skipCustomColorNames = false,
    customColorsUnitFrames = true,
    customColorsRaidFrames = true,
    useOneClassColor = false,
    singleClassColor = {1, 1, 1, 1},
    tintHiddenClassColors = false,
    hiddenClassColorTint = {1, 1, 1, 1},
    alwaysTintClassColors = false,
    classColorDEATHKNIGHT = {0.77, 0.12, 0.23, 1},
    classColorDEMONHUNTER = {0.64, 0.19, 0.79, 1},
    classColorDRUID = {1, 0.49, 0.04, 1},
    classColorEVOKER = {0.2, 0.58, 0.5, 1},
    classColorHUNTER = {0.67, 0.83, 0.45, 1},
    classColorMAGE = {0.25, 0.78, 0.92, 1},
    classColorMONK = {0, 1, 0.59, 1},
    classColorPALADIN = {0.96, 0.55, 0.73, 1},
    classColorPRIEST = {1, 1, 1, 1},
    classColorROGUE = {1, 0.96, 0.41, 1},
    classColorSHAMAN = {0, 0.44, 0.87, 1},
    classColorWARLOCK = {0.53, 0.53, 0.93, 1},
    classColorWARRIOR = {0.78, 0.61, 0.43, 1},
    customPowerColors = false,
    useOnePowerColor = false,
    singlePowerColor = {1, 1, 1, 1},
    raidFrameBgTexture = "Solid",
    unitFrameBgTexture = "Solid",
    unitFrameCastbarBgTexture = "Solid",
    damageMeterHideBorder = true,
    unitFrameHealthbarTexture = "Blizzard DF",
    unitFrameManabarTexture = "Blizzard DF",
    altManaBarTexture = "Blizzard DF",

    auraWhitelist = {},
    auraBlacklist = {},

    showAuraCdText = true,
    auraHideLongDurationText = true,
    auraCdTextSize = 0.55,
    auraTimerFontEnabled = false,
    auraStackFontEnabled = false,
    partyFrameRangeAlpha = 0.55,
    partyFrameRangeAlphaSolidBackground = true,
    changePartyFrameRangeAlpha = true,
    auraCdTextOnlyMine = true,

    -- Better Target Highlight
    betterTargetHighlight = false,
    betterTargetHighlightAtlas = "RaidFrame-TargetFrame",
    betterTargetHighlightColor = {0, 1, 0, 1},
    betterTargetHighlightDesaturate = true,
}
BBF.defaultSettings = defaultSettings

local function InitializeSavedVariables()
    BBF.exportDefaults = CopyTable(defaultSettings)
    if not BetterBlizzFramesDB then
        BetterBlizzFramesDB = {}
    end

    -- Check the stored version against the current addon version
    if not BetterBlizzFramesDB.version or BetterBlizzFramesDB.version ~= addonVersion then
        BetterBlizzFramesDB.version = addonVersion  -- Update the version number in the database
    end

    if not BetterBlizzFramesDB.playerAuraSpacingXFixed then
        BetterBlizzFramesDB.playerAuraSpacingXFixed = true
        BetterBlizzFramesDB.playerAuraSpacingIsDelta = nil
        BetterBlizzFramesDB.playerAuraSpacingX = 5
    end

    if not BetterBlizzFramesDB.foreverComboUpdate2 then
        BetterBlizzFramesDB.foreverComboUpdate2 = true
        BetterBlizzFramesDB.foreverComboOfferAnswered = nil
        BetterBlizzFramesDB.foreverComboPoints = false
        if not BetterBlizzFramesDB.classicFrames then
            BetterBlizzFramesDB.enableLegacyComboPoints = false
        end
    end

    if not BetterBlizzFramesDB.legacyComboEraLayout then
        BetterBlizzFramesDB.legacyComboEraLayout = true
        BetterBlizzFramesDB.legacyComboXPos = nil
        BetterBlizzFramesDB.legacyComboYPos = nil
    end

    if not BetterBlizzFramesDB.foreverUpdate1 then
        BetterBlizzFramesDB.foreverUpdate1 = true
        BetterBlizzFramesDB.removeRealmNames = nil
        BetterBlizzFramesDB.legacyComboXPos = nil
        BetterBlizzFramesDB.legacyComboYPos = nil
        BetterBlizzFramesDB.legacyComboScale = nil
    end

    for key, value in pairs(BetterBlizzFramesDB) do
        if value == "Blizzard CF" then
            BetterBlizzFramesDB[key] = "Blizzard"
        end
    end

    if BetterBlizzFramesDB.arenaNames == nil then
        BetterBlizzFramesDB.arenaNames = (BetterBlizzFramesDB.targetAndFocusArenaNames or BetterBlizzFramesDB.partyArenaNames) and true or false
    end

    if BetterBlizzFramesDB.tweakLevelText ~= nil then
        if BetterBlizzFramesDB.tweakLevelText then
            BetterBlizzFramesDB.unitFrameIconTweaks = true
        end
        BetterBlizzFramesDB.tweakLevelText = nil
    end

    if BetterBlizzFramesDB.statusTextExtra == nil and (BetterBlizzFramesDB.statusTextExtraToT or BetterBlizzFramesDB.statusTextExtraParty) then
        BetterBlizzFramesDB.statusTextExtra = true
    end

    if BetterBlizzFramesDB.changeUnitFrameHealthbarTextureRepColor then
        local db = BetterBlizzFramesDB
        if db.classicFrames and not db.changeUnitFrameNameBgTexture then
            local name = BBF.HealthTextureBaseName()
            if name == "Blizzard Forever Bar" then
                name = "bbfForever"
            end
            db.changeUnitFrameNameBgTexture = true
            db.unitFrameNameBgTexture = name
        end
    end
    BetterBlizzFramesDB.changeUnitFrameHealthbarTextureRepColor = nil

    do
        local db = BetterBlizzFramesDB
        local style
        for _, unit in ipairs({ "target", "player", "focus" }) do
            if not style then
                style = db[unit .. "NameBgClassic"] and "bbfClassic" or db[unit .. "NameBgRetail"] and "bbfForever" or nil
            end
            db[unit .. "NameBgClassic"] = nil
            db[unit .. "NameBgRetail"] = nil
        end
        if style and not (db.classicFrames and db.changeUnitFrameNameBgTexture) then
            db.changeUnitFrameNameBgTexture = true
            db.unitFrameNameBgTexture = style
        end
    end

    if BetterBlizzFramesDB.hideExpAndHonorBar then
        BetterBlizzFramesDB.hideExpBar = true
        BetterBlizzFramesDB.hideHonorBar = true
    end
    BetterBlizzFramesDB.hideExpAndHonorBar = nil

    if BetterBlizzFramesDB.hidePlayerAttackIcon then
        BetterBlizzFramesDB.hideCombatIcon = true
    end
    BetterBlizzFramesDB.hidePlayerAttackIcon = nil

    if BetterBlizzFramesDB.hideCompactUnitFrameBackground then
        BetterBlizzFramesDB.hideOgRaidFrameBg = true
    end
    BetterBlizzFramesDB.hideCompactUnitFrameBackground = nil

    if BetterBlizzFramesDB.bigPlayerHealthbar ~= nil then
        if BetterBlizzFramesDB.bigPlayerHealthbar then
            BetterBlizzFramesDB.bigHealthbars = true
            for _, frame in ipairs({ "Player", "Target", "Focus", "ToT", "Party", "Pet" }) do
                BetterBlizzFramesDB["bigHealthbar" .. frame] = true
            end
        end
        BetterBlizzFramesDB.bigPlayerHealthbar = nil
    end

    if BetterBlizzFramesDB.playerCastBarTimerCentered then
        BetterBlizzFramesDB.playerCastBarTimerAnchor = "CENTER"
        BetterBlizzFramesDB.playerCastBarTimerRelativeAnchor = "CENTER"
        BetterBlizzFramesDB.playerCastBarTimerXPos = 0
        BetterBlizzFramesDB.playerCastBarTimerYPos = 0
    end
    BetterBlizzFramesDB.playerCastBarTimerCentered = nil

    if BetterBlizzFramesDB.removeActionBarBronzeTint ~= nil then
        if BetterBlizzFramesDB.removeActionBarBronzeTint then
            BetterBlizzFramesDB.removeBronzeTint = true
            BetterBlizzFramesDB.removeBronzeTintCastbars = false
        end
        BetterBlizzFramesDB.removeActionBarBronzeTint = nil
    end

    for key, defaultValue in pairs(defaultSettings) do
        if BetterBlizzFramesDB[key] == nil then
            BetterBlizzFramesDB[key] = defaultValue
        end
    end

    BetterBlizzFramesDB.sortEnlargedAurasFirst = nil

    if not BetterBlizzFramesDB.auraGlowColorsMatchPlates then
        BetterBlizzFramesDB.auraGlowColorsMatchPlates = true
        BetterBlizzFramesDB.auraGlowColorsAlignedWithPlates = nil
        local function MoveColor(key, from, to)
            local c = BetterBlizzFramesDB[key]
            if type(c) == "table" and c[1] == from[1] and c[2] == from[2] and c[3] == from[3] then
                BetterBlizzFramesDB[key] = to
            end
        end
        MoveColor("auraImportantGlowColor", {0, 1, 0}, {1, 0.5, 0, 1})
        MoveColor("auraCCGlowColor", {1, 0.2, 0.2}, {1, 0.874, 0, 1})
        MoveColor("auraDefensiveGlowColor", {1, 0.55, 0}, {1, 0.662, 0.945, 1})
    end

    -- Initialize power colors from game's PowerBarColor table (only valid types)
    if PowerBarColor then
        local validPowerTypes = {
            "MANA", "RAGE", "FOCUS", "ENERGY", "RUNIC_POWER", "LUNAR_POWER",
            "MAELSTROM", "INSANITY", "CHI", "FURY", "EBON_MIGHT", "STAGGER", "SOUL_FRAGMENTS"
        }
        
        for _, powerType in ipairs(validPowerTypes) do
            local colorData = PowerBarColor[powerType]
            if colorData then
                local key = "powerColor" .. powerType
                if BetterBlizzFramesDB[key] == nil then
                    if powerType == "STAGGER" and colorData.green then
                        -- STAGGER uses the green variant as default
                        BetterBlizzFramesDB[key] = {colorData.green.r, colorData.green.g, colorData.green.b, 1}
                    elseif powerType == "SOUL_FRAGMENTS" and colorData.voidMetamorphosisProgess then
                        -- SOUL_FRAGMENTS uses voidMetamorphosisProgess as default
                        local sf = colorData.voidMetamorphosisProgess
                        BetterBlizzFramesDB[key] = {sf.r, sf.g, sf.b, 1}
                    elseif colorData.r then
                        -- Standard power types with r, g, b directly
                        BetterBlizzFramesDB[key] = {colorData.r, colorData.g, colorData.b, 1}
                    end
                end
            end
        end
    end
end

local function FetchAndSaveValuesOnFirstLogin()
    -- Check if already saved the first login values
    if BetterBlizzFramesDB.hasSaved then
        return
    end



    local function GetUIInfo() --uhhh yeah idk, not needed delete eventually TODO:
        if BBF.variablesLoaded then
            BetterBlizzFramesDB.hasCheckedUi = true
        else
            C_Timer.After(1, function()
                GetUIInfo()
            end)
        end
    end
    GetUIInfo()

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

function BBF.EnforceForeverComboPoints()
    local db = BetterBlizzFramesDB
    if db.foreverComboPoints and db.enableLegacyComboPoints then
        db.enableLegacyComboPoints = false
    end
    db.legacyCombosTurnedOff = (not db.enableLegacyComboPoints) or nil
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
local function SendUpdateMessage(oldVer)
    if sendUpdate then
        if not BetterBlizzFramesDB.scStart then
            if BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg then
                BetterBlizzFramesDB.skipUpdateMsg = nil
                BBF.skippedUpdateMsg = true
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
        SendUpdateMessage(BetterBlizzFramesDB.updates)
        BetterBlizzFramesDB.updates = addonUpdates
    end
end

local cvarFilterHooked = false
local function UpdatePvEDebuffFilter()
    local _, instanceType = GetInstanceInfo()
    local isPvE = instanceType == "party" or instanceType == "raid" or instanceType == "scenario"
    local onlyMine = isPvE and not C_CVar.GetCVarBool("noBuffDebuffFilterOnTarget")
    if BBF.forceOnlyMyDebuffsInPvE ~= onlyMine then
        BBF.forceOnlyMyDebuffsInPvE = onlyMine
        BBF.RefreshAllAuraFrames()
    end
    if not cvarFilterHooked and CVarCallbackRegistry then
        cvarFilterHooked = true
        CVarCallbackRegistry:RegisterCallback("noBuffDebuffFilterOnTarget", UpdatePvEDebuffFilter, BBF)
    end
end

local function LoadingScreenDetector(_, event)
    if event == "PLAYER_ENTERING_WORLD" or event == "LOADING_SCREEN_ENABLED" then
        BetterBlizzFramesDB.wasOnLoadingScreen = true

        if event == "PLAYER_ENTERING_WORLD" then
            if BetterBlizzFramesDB.arenaOptimizerSavedCVars then
                BBF.ArenaOptimizer()
            end

            UpdatePvEDebuffFilter()
        end

        BBF.MinimapHider()
        BBF.FadeMicroMenu()
        BBF.FadeBagsBar()
    elseif event == "LOADING_SCREEN_DISABLED" or event == "PLAYER_LEAVING_WORLD" then
        if BetterBlizzFramesDB.playerFrameOCD then
            BBF.FixStupidBlizzPTRShit()
        end

        BBF.MinimapHider()
        C_Timer.After(2, function()
            BetterBlizzFramesDB.wasOnLoadingScreen = false
        end)
    end
end
BBF.forceOnlyMyDebuffsInPvE = false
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

function BBF.GetOppositeAnchor(anchor)
    local opposites = {
        LEFT = "RIGHT",
        RIGHT = "LEFT",
        TOP = "BOTTOM",
        BOTTOM = "TOP",
        TOPLEFT = "BOTTOMRIGHT",
        TOPRIGHT = "BOTTOMLEFT",
        BOTTOMLEFT = "TOPRIGHT",
        BOTTOMRIGHT = "TOPLEFT",
    }
    return opposites[anchor] or "CENTER"
end

--------------------------------------
-- CLICKTHROUGH
--------------------------------------
-- SecureUnitButton_OnClick checks C_ClickBindings, where the default Target/Open Menu
-- interactions are only bound to unmodified Left/Right clicks. A shift-click resolves to
-- no binding and gets dropped, so route shift-clicks through a SecureActionButton proxy
-- (which skips that check) that targets/opens the menu for the same unit.
-- The proxy uses "togglemenu" rather than copying the frame's "menu-function": a function
-- attribute set from addon code runs tainted, which blocks protected menu entries (Set Focus etc).
local shiftClickProxies = {}

local function UpdateShiftClickProxy(frame)
    local proxy = shiftClickProxies[frame]
    if not proxy then
        proxy = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate")
        proxy:SetAllPoints(frame)
        proxy:EnableMouse(false)
        proxy:SetAttribute("useOnKeyDown", false)
        proxy:SetAttribute("*type1", "target")
        if frame:GetAttribute("menu-function") then
            proxy:SetAttribute("*type2", "togglemenu")
        end
        frame:SetAttribute("shift-type1", "click")
        frame:SetAttribute("shift-type2", "click")
        frame:SetAttribute("shift-clickbutton1", proxy)
        frame:SetAttribute("shift-clickbutton2", proxy)
        shiftClickProxies[frame] = proxy
    end
    proxy:SetAttribute("unit", frame:GetAttribute("unit"))
end

local function SetShiftClickable(frame, shift)
    UpdateShiftClickProxy(frame)
    frame:SetMouseMotionEnabled(true)
    frame:SetMouseClickEnabled(shift)
end

-- In combat the frames can only be changed from a secure handler, so a state driver
-- watches [combat,mod:shift] and toggles mouse input on the frames while Shift is held.
-- Restricted code only has EnableMouse (clicks + hover together), so frames that were
-- made clickable lose hover until combat ends; PLAYER_REGEN_ENABLED restores them.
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


--TODO Bodify, already in aura function, this is better perf tho so figure out how (debuffs only)
-- Make player debuffs clickthrough
local debuffFrame = DebuffFrame and DebuffFrame.AuraContainer
if debuffFrame then
    for i = 1, debuffFrame:GetNumChildren() do
        local child = select(i, debuffFrame:GetChildren())
        if child then
            child:SetMouseClickEnabled(false)
        end
    end
end

local resourceFrames = {
    WARLOCK = WarlockPowerFrame,
    ROGUE = RogueComboPointBarFrame,
    DRUID = DruidComboPointBarFrame,
    PALADIN = PaladinPowerBarFrame,
    DEATHKNIGHT = RuneFrame,
    EVOKER = EssencePlayerFrame,
    MAGE = MageArcaneChargesFrame,
    MONK = MonkHarmonyBarFrame,
}
BBF.resourceFrames = resourceFrames

local function DisableClickForResourceFrame(frame)
    if BBF.MovingResource then return end
    frame:SetMouseClickEnabled(false)
end

local function DisableClickForClassSpecificFrame()
    local class = UnitClassBase("player")
    local frame = resourceFrames[class]

    if frame then
        local updateFunction = (class == "DEATHKNIGHT") and "UpdateRunes" or "UpdatePower"
        if type(frame[updateFunction]) == "function" then
            hooksecurefunc(frame, updateFunction, function() DisableClickForResourceFrame(frame) end)
        end
    end
end

local function HasResourceConflict(class)
    local db = BetterBlizzFramesDB
    if not db.moveResourceToTarget then return false end
    local conflicts = {
        ROGUE = db.moveResourceToTargetRogue,
        DRUID = db.moveResourceToTargetDruid,
        WARLOCK = db.moveResourceToTargetWarlock,
        MAGE = db.moveResourceToTargetMage,
        PALADIN = db.moveResourceToTargetPaladin,
    }
    return conflicts[class] and true or false
end

local function CheckForResourceConflicts()
    if HasResourceConflict(UnitClassBase("player")) then
        BBF.Print(L["Print_Disable_Move_Resource_To_Target"])
        return true
    end
    return false
end

local function GetSavedResourcePos(class)
    local db = BetterBlizzFramesDB
    if not db["moveResource" .. class] or HasResourceConflict(class) then return end
    return db.moveResourceStackPos and db.moveResourceStackPos[class]
end

local function ApplyResourcePosition(frame, class)
    if frame.bbfResourceDragging or frame:IsProtected() then return end
    local pos = GetSavedResourcePos(class)
    if not pos then return end

    frame.bbfMoveResourceChanging = true
    frame:ClearAllPoints()
    if pos.x then
        local toFrame = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
        frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", pos.x * toFrame, pos.y * toFrame)
    else
        local legacyScale = frame:GetParent() == PlayerBottomManagedFrameContainer and PlayerBottomManagedFrameContainer:GetScale() or 1
        frame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.xOfs / legacyScale, pos.yOfs / legacyScale)
    end
    frame.bbfMoveResourceChanging = false
end

local function StoreResourcePoint(frame, ...)
    local point = frame.bbfBlizzResourcePoint
    if not point then
        point = {}
        frame.bbfBlizzResourcePoint = point
    end
    point[1], point[2], point[3], point[4], point[5] = ...
    point.n = select("#", ...)
end

local function RestoreBlizzardResourcePoint(frame)
    if frame:IsProtected() then return end
    local blizzPoint = frame.bbfBlizzResourcePoint

    frame.bbfMoveResourceChanging = true
    frame:ClearAllPoints()
    if blizzPoint and blizzPoint.n > 0 then
        frame:SetPoint(unpack(blizzPoint, 1, blizzPoint.n))
    else
        frame:SetPoint("TOP", frame:GetParent(), "TOP", 0, 0)
    end
    frame.bbfMoveResourceChanging = false
end

local function FinishResourceDrag(frame, class, discard)
    if not frame.bbfResourceDragging then return end
    frame:StopMovingOrSizing()
    frame:SetUserPlaced(false)
    frame.bbfResourceDragging = nil
    if discard then return end

    local x, y = frame:GetCenter()
    if x and y then
        local db = BetterBlizzFramesDB
        local toUIParent = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        db.moveResourceStackPos = db.moveResourceStackPos or {}
        db.moveResourceStackPos[class] = { x = x * toUIParent, y = y * toUIParent }
    end
    ApplyResourcePosition(frame, class)
end

local function HookResourceFrame(frame, class)
    if frame.bbfMoveResourceHooked then return end
    frame.bbfMoveResourceHooked = true

    if frame:GetNumPoints() > 0 then
        StoreResourcePoint(frame, frame:GetPoint(1))
    end

    local function Reapply()
        ApplyResourcePosition(frame, class)
    end

    hooksecurefunc(frame, "SetPoint", function(self, ...)
        if self.bbfMoveResourceChanging or self.bbfPinning then return end
        StoreResourcePoint(self, ...)
        Reapply()
    end)
    hooksecurefunc(frame, "SetScale", Reapply)
    hooksecurefunc(PlayerBottomManagedFrameContainer, "SetScale", Reapply)
    hooksecurefunc(PlayerFrame, "SetScale", Reapply)

    frame:HookScript("OnHide", function(self)
        FinishResourceDrag(self, class)
    end)

    local scaleWatcher = CreateFrame("Frame")
    scaleWatcher:RegisterEvent("UI_SCALE_CHANGED")
    scaleWatcher:RegisterEvent("DISPLAY_SIZE_CHANGED")
    scaleWatcher:SetScript("OnEvent", Reapply)
end

function BBF.SetResourcePosition()
    local class = UnitClassBase("player")
    if not GetSavedResourcePos(class) then return end
    if CheckForResourceConflicts() then return end
    local frame = resourceFrames[class]
    if not frame then return end

    HookResourceFrame(frame, class)
    ApplyResourcePosition(frame, class)
end

function BBF.ResetResourcePosition()
    local frame = resourceFrames[UnitClassBase("player")]
    if not frame or not frame.bbfMoveResourceHooked then return end

    FinishResourceDrag(frame, UnitClassBase("player"), true)
    RestoreBlizzardResourcePoint(frame)
    if BBF.UpdateResourcePositionNoPortrait then
        BBF.UpdateResourcePositionNoPortrait()
    end
    if BBF.UpdateResourcePositionClassic then
        BBF.UpdateResourcePositionClassic()
    end
    if BBF.ApplyClassResourceNudge then
        BBF.ApplyClassResourceNudge()
    end
end

function BBF.EnableResourceMovement()
    if CheckForResourceConflicts() then return false end

    local class = UnitClassBase("player")
    local frame = resourceFrames[class]
    if not frame then return true end

    HookResourceFrame(frame, class)
    ApplyResourcePosition(frame, class)

    if BBF.MovingResource then return true end

    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    frame:SetMouseClickEnabled(true)

    frame:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" and IsControlKeyDown() and not self:IsProtected() then
            self.bbfResourceDragging = true
            self:StartMoving()
        end
    end)

    frame:SetScript("OnMouseUp", function(self)
        FinishResourceDrag(self, class)
    end)

    BBF.MovingResource = true
    return true
end

function BBF.DisableResourceMovement()
    local frame = resourceFrames[UnitClassBase("player")]
    if not frame then return end

    if BBF.MovingResource then
        FinishResourceDrag(frame, UnitClassBase("player"))
        frame:SetScript("OnMouseDown", nil)
        frame:SetScript("OnMouseUp", nil)
        frame:SetMouseClickEnabled(false)
        frame:SetMovable(false)
        BBF.MovingResource = false
    end
    BBF.ResetResourcePosition()
end


function BBF.RemoveAddonCategories()
    if not BetterBlizzFramesDB.removeAddonListCategories then return end
    if BBF.RemovedAddonCategories then return end
    if AddonList.BetterBlizzHook then return end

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


-- function BBF.DisableAddOnProfiling()
--     if BetterBlizzFramesDB.disableAddonProfiling then
--         C_CVar.RegisterCVar('addonProfilerEnabled', "1")
--         C_CVar.SetCVar('addonProfilerEnabled', "0")
--         BetterBlizzFramesDB.disableAddonProfilingActive = true
--     elseif BetterBlizzFramesDB.disableAddonProfilingActive then
--         C_CVar.RegisterCVar('addonProfilerEnabled', "1")
--         C_CVar.SetCVar('addonProfilerEnabled', "1")
--     end
-- end

function BBF.SurrenderNotLeaveArena()
    if not BetterBlizzFramesDB.surrenderArena or not CompactArenaFrame_Generate then return end

    local surrenderFailed

    SlashCmdList["CHAT_AFK"] = function(msg)
        if IsActiveBattlefieldArena() then
            if C_PvP.CanSurrenderArena() then
                SurrenderArena()
            else
                if not surrenderFailed then
                    surrenderFailed = true
                    BBF.Print(L["Print_Surrender_Failed"])
                else
                    LeaveBattlefield()
                    surrenderFailed = nil
                end
            end
        elseif C_PvP.IsInRatedMatchWithDeserterPenalty() then
            ConfirmOrLeaveBattlefield()
        else
            C_ChatInfo.SendChatMessage(msg, "AFK")
        end
    end
end

local modernRoleOptions = {
    textureMap = {
        TANK = "UI-LFG-RoleIcon-Tank-Micro-Raid",
        HEALER = "UI-LFG-RoleIcon-Healer-Micro-Raid",
        DAMAGER = "UI-LFG-RoleIcon-DPS-Micro-Raid",
    },
}
local modernRoleFrame = { optionTable = modernRoleOptions }

local function SetSecretModernRoleIcon(frame)
    if not (UnitFrameUtil and UnitFrameUtil.UpdateUnitFrameRoleIcon) then return end
    modernRoleOptions.displayRoleIcon = frame.optionTable.displayRoleIcon
    modernRoleOptions.displayRaidRoleIcon = frame.optionTable.displayRaidRoleIcon
    modernRoleFrame.roleIcon = frame.roleIcon
    modernRoleFrame.unit = frame.unit
    frame.roleIcon:SetSize(11,11)
    UnitFrameUtil.UpdateUnitFrameRoleIcon(modernRoleFrame)
    modernRoleFrame.roleIcon = nil
    modernRoleFrame.unit = nil
    frame.roleIcon:ClearAllPoints()
    frame.roleIcon:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 3, -2)
end

function BBF.ModernRoleIcons()
    if not BetterBlizzFramesDB.newRaidFrameRoleIcons then return end
    hooksecurefunc("CompactUnitFrame_UpdateRoleIcon", function(frame)
        if issecretvalue(frame) then return end
        if not frame.roleIcon then return end
        local role = UnitGroupRolesAssigned(frame.unit);
        if issecretvalue(role) then
            SetSecretModernRoleIcon(frame)
            return
        end
        if ( frame.optionTable.displayRoleIcon and (role == "TANK" or role == "HEALER" or role == "DAMAGER") ) then
            local atlas
            if ( role == "TANK" ) then
                atlas = "UI-LFG-RoleIcon-Tank-Micro-Raid"
            elseif ( role == "HEALER" ) then
                atlas = "UI-LFG-RoleIcon-Healer-Micro-Raid"
            else
                atlas = "UI-LFG-RoleIcon-DPS-Micro-Raid"
            end
            frame.roleIcon:SetAtlas(atlas)
            frame.roleIcon:SetTexCoord(0,1,0,1)
            frame.roleIcon:SetSize(11,11)
            frame.roleIcon:ClearAllPoints()
            frame.roleIcon:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 3, -2)
        end
    end)
end

function BBF.ClassColorFriendlist()
    if not BetterBlizzFramesDB.classColorFriendlist then return end
    if BBF.classColorFriendlistApplied then return end
    BBF.classColorFriendlistApplied = true

    local CLASS_COLOR_BY_ID = {}
    local CLASS_COLOR_BY_LOCALIZED_NAME = {}

    if C_CreatureInfo and C_CreatureInfo.GetClassInfo then
        for i = 1, 20 do
            local info = C_CreatureInfo.GetClassInfo(i)
            if info then
                local color = C_ClassColor.GetClassColor(info.classFile)
                if color then
                    CLASS_COLOR_BY_ID[info.classID] = color
                    if info.className then
                        CLASS_COLOR_BY_LOCALIZED_NAME[info.className] = color
                    end
                end
            end
        end
    end

    local function MapLocalizedClassNames(names)
        if not names then return end
        for classFile, localizedName in pairs(names) do
            local color = C_ClassColor.GetClassColor(classFile)
            if color then
                CLASS_COLOR_BY_LOCALIZED_NAME[localizedName] = color
            end
        end
    end
    MapLocalizedClassNames(LOCALIZED_CLASS_NAMES_MALE)
    MapLocalizedClassNames(LOCALIZED_CLASS_NAMES_FEMALE)

    local function StripColorCodes(text)
        text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
        text = text:gsub("|r", "")
        return text
    end

    local function GetGameAccountClassColor(gameAccountInfo)
        if not gameAccountInfo or not gameAccountInfo.isOnline then return end
        local classFile = gameAccountInfo.classFilename
        if classFile and classFile ~= "" then
            local color = C_ClassColor.GetClassColor(classFile)
            if color then
                return color
            end
        end
        return gameAccountInfo.classID and CLASS_COLOR_BY_ID[gameAccountInfo.classID]
    end

    local function ColorSocialCard(card)
        local nameText = card and card.Name
        if not nameText or not nameText.GetText then return end

        local elementData = card.elementData
        local accountInfo = elementData and elementData.accountInfo
        if not accountInfo then return end

        local color = GetGameAccountClassColor(accountInfo.gameAccountInfo)
        if not color then return end

        local text = nameText:GetText()
        if not text or text == "" or issecretvalue(text) then return end

        nameText:SetText(color:WrapTextInColorCode(StripColorCodes(text)))
    end

    local function HookSocialFriendsList()
        local friendsList = SocialUIFrame and SocialUIFrame.FriendsList
        local scrollBox = friendsList and friendsList.ScrollBox
        if not scrollBox or not scrollBox.RegisterCallback then return false end

        scrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnInitializedFrame, function(_, card)
            ColorSocialCard(card)
        end, BBF)

        if scrollBox:GetView() then
            scrollBox:ForEachFrame(ColorSocialCard)
        end
        return true
    end

    local function GetWoWFriendClassColor(index)
        local info = C_FriendList.GetFriendInfoByIndex and C_FriendList.GetFriendInfoByIndex(index)
        if not info or not info.connected then return end
        if info.guid then
            local _, classFile = GetPlayerInfoByGUID(info.guid)
            if classFile then
                local color = C_ClassColor.GetClassColor(classFile)
                if color then
                    return color
                end
            end
        end

        return info.className and CLASS_COLOR_BY_LOCALIZED_NAME[info.className]
    end

    local function GetBNFriendGameInfo(index)
        local numGames = C_BattleNet.GetFriendNumGameAccounts and C_BattleNet.GetFriendNumGameAccounts(index) or 0
        for i = 1, numGames do
            local gameInfo = C_BattleNet.GetFriendGameAccountInfo(index, i)
            if gameInfo and gameInfo.isOnline and gameInfo.clientProgram == BNET_CLIENT_WOW then
                if gameInfo.classFilename or gameInfo.classID then
                    return gameInfo
                end
            end
        end
    end

    local function HookLegacyFriendsList()
        if not FriendsFrame_UpdateFriendButton then return false end

        hooksecurefunc("FriendsFrame_UpdateFriendButton", function(button)
            local fontString = button and button.name
            if not fontString or not button.id then return end

            if button.buttonType == FRIENDS_BUTTON_TYPE_WOW then
                local color = GetWoWFriendClassColor(button.id)
                if not color then return end
                fontString:SetTextColor(color.r, color.g, color.b)

            elseif button.buttonType == FRIENDS_BUTTON_TYPE_BNET then
                local gameInfo = GetBNFriendGameInfo(button.id)
                if not gameInfo then return end

                local color = GetGameAccountClassColor(gameInfo)
                if not color then return end

                local text = fontString:GetText()
                if not text or issecretvalue(text) or text == "" then return end

                local hex = color:GenerateHexColor()
                text = text:gsub("|c%x%x%x%x%x%x%x%x(%b())|r", "%1")
                text = text:gsub("(%b())", "|c" .. hex .. "%1|r", 1)

                fontString:SetText(text)
            end
        end)
        return true
    end

    local socialHooked = HookSocialFriendsList()
    local legacyHooked = HookLegacyFriendsList()

    if not socialHooked or not legacyHooked then
        local waiter = CreateFrame("Frame")
        waiter:RegisterEvent("ADDON_LOADED")
        waiter:SetScript("OnEvent", function(self)
            socialHooked = socialHooked or HookSocialFriendsList()
            legacyHooked = legacyHooked or HookLegacyFriendsList()
            if socialHooked and legacyHooked then
                self:UnregisterAllEvents()
                self:SetScript("OnEvent", nil)
            end
        end)
    end
end

function BBF.HideAbsorbGlow()
    if not BetterBlizzFramesDB.hideAllAbsorbGlow then return end
    hooksecurefunc("CompactUnitFrame_UpdateHealPrediction", function(frame)
        if issecretvalue(frame) then return end
        if not frame or frame:IsForbidden() then return end
        if frame.overAbsorbGlow then
            frame.overAbsorbGlow:SetAlpha(0)
        end
    end)
    hooksecurefunc("UnitFrameHealPredictionBars_Update", function(frame)
        if issecretvalue(frame) then return end
        if not frame or frame:IsForbidden() then return end
        if frame.overAbsorbGlow then
            frame.overAbsorbGlow:SetAlpha(0)
        end
    end)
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

    -- Dominos actionbars
    if C_AddOns.IsAddOnLoaded("Dominos") then
        local NUM_ACTIONBAR_BUTTONS = NUM_ACTIONBAR_BUTTONS
        local DOMINOS_NUM_MAX_BUTTONS = 14 * NUM_ACTIONBAR_BUTTONS
        zoomButtons("DominosActionButton", DOMINOS_NUM_MAX_BUTTONS)
        zoomButtons("DominosPetActionButton", 12)
        zoomButtons("DominosStanceButton", 12)
        zoomButtons("MultiBarLeftActionButton", 12)
        zoomButtons("MultiBarBottomLeftActionButton", 12)
        zoomButtons("MultiBarBottomRightActionButton", 12)
        zoomButtons("MultiBarRightActionButton", 12)
        zoomButtons("MultiBar5ActionButton", 12)
        zoomButtons("MultiBar6ActionButton", 12)
        zoomButtons("MultiBar7ActionButton", 12)
    end

    if ExtraActionButton1 and ExtraActionButton1.icon then
        zoom(ExtraActionButton1.icon)
    end
    if ZoneAbilityFrame and ZoneAbilityFrame.SpellButton and ZoneAbilityFrame.SpellButton.Icon then
        zoom(ZoneAbilityFrame.SpellButton.Icon)
    end
end


--######################################################################
-- Move Resource Frames to TargetFrame
local hookedResourceFrames
local comboPointCache = {}
local comboPointConfig = {}
local RefreshComboPoints

local function BumpChildDrawLayer(frameChild)
    if frameChild.bbfDrawLayerBumped then return end
    frameChild.bbfDrawLayerBumped = true
    local nextDrawLayer = { BACKGROUND = "BORDER", BORDER = "ARTWORK", ARTWORK = "OVERLAY" }
    for i = 1, frameChild:GetNumRegions() do
        local region = select(i, frameChild:GetRegions())
        if region:IsObjectType("Texture") then
            local currentLayer, sublevel = region:GetDrawLayer()
            region:SetDrawLayer(nextDrawLayer[currentLayer] or currentLayer, sublevel + 1)
        end
    end
end

local function DetectComboPointsOrder(comboPointFrame, expectedClass)
    -- Get the actual number of usable points
    local expectedPoints = comboPointFrame.maxUsablePoints or expectedClass == "DEATHKNIGHT" and 6 or 0
    local points = {}

    -- If maxUsablePoints isn't ready yet, retry after a short delay
    if expectedPoints == 0 then
        local cfg = comboPointConfig[comboPointFrame]
        local retries = (cfg and cfg.retries or 0) + 1
        if cfg then cfg.retries = retries end
        if retries <= 20 then
            C_Timer.After(0.5, function()
                RefreshComboPoints(comboPointFrame)
            end)
        end
        return {}
    end

    if comboPointConfig[comboPointFrame] then
        comboPointConfig[comboPointFrame].retries = 0
    end

    for i = 1, comboPointFrame:GetNumChildren() do
        local child = select(i, comboPointFrame:GetChildren())
        if child ~= comboPointFrame.layoutParent and child:IsShown() then
            if child.layoutIndex then
                points[child.layoutIndex] = child
            elseif child.runeNumber then -- pala
                points[child.runeNumber] = child
            elseif child.runeIndex then -- dk
                points[child.runeIndex] = child
            end
        end
    end

    -- Cache for non-Rogues
    if expectedClass ~= "ROGUE" then
        comboPointCache[comboPointFrame] = { points = points, numPoints = #points }
    end

    return points
end

-- Function to reposition combo points after dragging
local function RepositionIndividualComboPoints(comboPointFrame, positions, scale, expectedClass)
    if not comboPointCache[comboPointFrame] then
        comboPointCache[comboPointFrame] = {
            points = {},
            numPoints = 0
        }
    end

    local currentComboPoints = DetectComboPointsOrder(comboPointFrame, expectedClass)
    if #currentComboPoints == 0 then return end -- Avoid repositioning if points are not ready

    local numComboPoints = #currentComboPoints

    -- Only update cache dynamically for Rogues
    if expectedClass == "ROGUE" or comboPointCache[comboPointFrame].numPoints == 0 then
        comboPointCache[comboPointFrame].numPoints = numComboPoints
        comboPointCache[comboPointFrame].points = currentComboPoints
    end

    local changeDrawLayer = comboPointConfig[comboPointFrame] and comboPointConfig[comboPointFrame].changeDrawLayer

    for i, child in ipairs(comboPointCache[comboPointFrame].points) do
        local savedPos = BetterBlizzFramesDB.moveResourceToTargetCustom
            and BetterBlizzFramesDB.customComboPositions
            and BetterBlizzFramesDB.customComboPositions[expectedClass]
            and BetterBlizzFramesDB.customComboPositions[expectedClass][i]

        if changeDrawLayer then
            BumpChildDrawLayer(child)
        end

        if savedPos then
            savedPos[2] = _G.UIParent
            child:ClearAllPoints()
            child:SetPoint(unpack(savedPos))
        elseif positions[i] then
            child:ClearAllPoints()
            child:SetPoint(unpack(positions[i]))
        end
        child:SetScale(scale)
    end
end

function RefreshComboPoints(comboPointFrame)
    local cfg = comboPointConfig[comboPointFrame]
    if not cfg then return end
    RepositionIndividualComboPoints(comboPointFrame, cfg.positions, cfg.scale, cfg.expectedClass)
end

function BBF.RaiseMovedResourceAboveTargetArt()
    for comboPointFrame in pairs(comboPointConfig) do
        if comboPointFrame:GetParent() == TargetFrame and not comboPointFrame:IsProtected() then
            BBF.RaiseAboveTargetArt(comboPointFrame, "HIGH")
        end
    end
end

-- Function to setup combo points for any class
local function SetupClassComboPoints(comboPointFrame, positions, expectedClass, scale, xPos, yPos, changeDrawLayer)
    if UnitClassBase("player") ~= expectedClass then return end
    if not comboPointFrame then return end

    local cfg = comboPointConfig[comboPointFrame] or {}
    cfg.positions = positions
    cfg.scale = scale
    cfg.expectedClass = expectedClass
    cfg.changeDrawLayer = changeDrawLayer
    comboPointConfig[comboPointFrame] = cfg

    if not hookedResourceFrames then
        if changeDrawLayer then
            for _, frameChild in pairs({comboPointFrame:GetChildren()}) do
                BumpChildDrawLayer(frameChild)
            end
        end

        if expectedClass == "PALADIN" then
            comboPointFrame.Background:SetParent(hiddenFrame)
            comboPointFrame.Glow:SetParent(hiddenFrame)
            comboPointFrame.ThinGlow:SetParent(hiddenFrame)
            comboPointFrame.ActiveTexture:SetParent(hiddenFrame)
            if BetterBlizzFramesDB.moveResourceToTargetPaladinBG then
                local paladinRunes = {comboPointFrame.rune1, comboPointFrame.rune2, comboPointFrame.rune3, comboPointFrame.rune4, comboPointFrame.rune5}
                for i, rune in ipairs(paladinRunes) do
                    local glowTexture = rune.ActiveTexture
                    if glowTexture and glowTexture:GetAtlas() then
                        local bgTexture = rune:CreateTexture(nil, "BACKGROUND")
                        bgTexture:SetAtlas(glowTexture:GetAtlas(), true)
                        bgTexture:SetPoint("CENTER", rune, "CENTER", 0, 0)
                        bgTexture:SetDesaturated(true)
                        bgTexture:SetVertexColor(0, 0, 0)
                        bgTexture:SetDrawLayer("BACKGROUND", -1)
                    end
                end
            end
        end

        if expectedClass == "ROGUE" then
            local frame = CreateFrame("Frame")
            frame:RegisterEvent("TRAIT_CONFIG_UPDATED")
            frame:SetScript("OnEvent", function()
                RefreshComboPoints(comboPointFrame)
            end)
        end

        if comboPointFrame.Layout then
            hooksecurefunc(comboPointFrame, "Layout", function(self)
                if self.bbfRepositioning then return end
                self.bbfRepositioning = true
                RefreshComboPoints(self)
                self.bbfRepositioning = false
            end)
        end

        hooksecurefunc(comboPointFrame, "SetPoint", function(self)
            if self.changing or self:IsProtected() then return end
            self.changing = true
            comboPointFrame:SetParent(TargetFrame)
            comboPointFrame:ClearAllPoints()
            comboPointFrame:SetPoint("LEFT", TargetFrame, "RIGHT", xPos, yPos or -2)
            comboPointFrame:SetMouseClickEnabled(false)
            BBF.RaiseAboveTargetArt(comboPointFrame, "HIGH")
            RefreshComboPoints(comboPointFrame)
            self.changing = false
        end)


        -- Function to enable/disable edit mode
        function BBF.ToggleEditMode(state)
            if not BetterBlizzFramesDB.customComboPositions then
                BetterBlizzFramesDB.customComboPositions = {}
            end
            BBF.selectedComboPoint = nil
            if not BBF.EditModeController then
                -- Create an invisible frame to capture key presses
                local EditModeController = CreateFrame("Frame", "BBF_EditModeController", UIParent)
                EditModeController:SetSize(1, 1) -- Invisible but focusable
                EditModeController:SetPoint("CENTER")
                EditModeController:EnableKeyboard(true)
                EditModeController:SetPropagateKeyboardInput(false)
                EditModeController:Hide()
                BBF.EditModeController = EditModeController
                EditModeController:SetScript("OnKeyDown", function(self, key)
                    if BBF.selectedComboPoint then
                        local point, relativeTo, relativePoint, x, y = BBF.selectedComboPoint:GetPoint()
                        if key == "UP" then
                            BBF.selectedComboPoint:SetPoint(point, relativeTo, relativePoint, x, y + 0.5)
                        elseif key == "DOWN" then
                            BBF.selectedComboPoint:SetPoint(point, relativeTo, relativePoint, x, y - 0.5)
                        elseif key == "LEFT" then
                            BBF.selectedComboPoint:SetPoint(point, relativeTo, relativePoint, x - 0.5, y)
                        elseif key == "RIGHT" then
                            BBF.selectedComboPoint:SetPoint(point, relativeTo, relativePoint, x + 0.5, y)
                        end
                    end
                end)
            end
            for frame, data in pairs(comboPointCache) do
                for index, child in ipairs(data.points) do
                    if not child.numberOverlay then
                        local numOverlay = child:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
                        numOverlay:SetTextColor(1, 1, 1, 1)
                        numOverlay:SetPoint("CENTER", child, "CENTER")
                        numOverlay:SetText(index)
                        child.numberOverlay = numOverlay
                    end
                    child.numberOverlay:SetShown(state)
                    child:EnableMouse(state)
                    child:SetMovable(state)
                    child:SetFrameStrata("HIGH")
                    child:RegisterForDrag("LeftButton")

                    -- Drag Start
                    child:SetScript("OnDragStart", state and function(self)
                        self:StartMoving()
                        self.numberOverlay:Show()
                        BBF.selectedComboPoint = self -- Track the currently moved child
                        BBF.EditModeController:Show() -- Enable key listening
                    end or nil)

                    -- Drag Stop
                    child:SetScript("OnDragStop", state and function(self)
                        self:StopMovingOrSizing()
                        self.numberOverlay:Hide()
                        BBF.selectedComboPoint = nil -- Clear selection when dragging stops
                        BBF.EditModeController:Hide()
                        local point, relativeTo, relativePoint, x, y = self:GetPoint()
                        BetterBlizzFramesDB.customComboPositions[expectedClass] = BetterBlizzFramesDB.customComboPositions[expectedClass] or {}
                        BetterBlizzFramesDB.customComboPositions[expectedClass][index] = { point, nil, relativePoint, x, y }
                    end or nil)

                    -- Immediate activation on mouse down
                    child:SetScript("OnMouseDown", state and function(self, button)
                        if button == "LeftButton" then
                            BBF.selectedComboPoint = self
                            BBF.EditModeController:Show()
                        end
                    end or nil)

                    -- Drag Stop
                    child:SetScript("OnMouseUp", state and function(self, button)
                        if button == "LeftButton" then
                            local point, relativeTo, relativePoint, x, y = self:GetPoint()
                            BetterBlizzFramesDB.customComboPositions[expectedClass] = BetterBlizzFramesDB.customComboPositions[expectedClass] or {}
                            BetterBlizzFramesDB.customComboPositions[expectedClass][index] = { point, nil, relativePoint, x, y }
                            BBF.selectedComboPoint = nil
                            BBF.EditModeController:Hide()
                        end
                    end or nil)
                end
            end
        end
    end

    RefreshComboPoints(comboPointFrame)
end

local roguePositions = {
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 2, 44 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 18.5, 30 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 29, 11.5 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 33, -11 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 29, -34 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 18.5, -53 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 2.5, -67.5 },
}

local roguePositionsHiddenLvlClassic = {
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 7, 35 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 23.5, 21 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 34, 2.5 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 38, -20 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 34, -43 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 23.5, -62 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 7.5, -76.5 },
}

local roguePositionsClassic = {
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 2.5, 42.5 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 18, 29 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 29.5, 10.5 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 36.5, -11 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 35.5, -34 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 56.5, -30 },
    { "TOPLEFT", RogueComboPointBarFrame, "TOPLEFT", 56.5, -6 },
}

local druidPositions = {
    { "TOPLEFT", DruidComboPointBarFrame, "TOPLEFT", 34, 32.5 },
    { "TOPLEFT", DruidComboPointBarFrame, "TOPLEFT", 45, 14 },
    { "TOPLEFT", DruidComboPointBarFrame, "TOPLEFT", 48, -7 },
    { "TOPLEFT", DruidComboPointBarFrame, "TOPLEFT", 44, -28 },
    { "TOPLEFT", DruidComboPointBarFrame, "TOPLEFT", 33.5, -46.5 },
}

local warlockPositions = {
    { "TOPLEFT", WarlockPowerFrame, "TOPLEFT", 34, 32.5 },
    { "TOPLEFT", WarlockPowerFrame, "TOPLEFT", 45, 14 },
    { "TOPLEFT", WarlockPowerFrame, "TOPLEFT", 48, -7 },
    { "TOPLEFT", WarlockPowerFrame, "TOPLEFT", 44, -28 },
    { "TOPLEFT", WarlockPowerFrame, "TOPLEFT", 33.5, -46.5 },
}

local magePositions = {
    { "TOPLEFT", MageArcaneChargesFrame, "TOPLEFT", 39, 33 },
    { "TOPLEFT", MageArcaneChargesFrame, "TOPLEFT", 48, 11.5 },
    { "TOPLEFT", MageArcaneChargesFrame, "TOPLEFT", 48, -11.5 },
    { "TOPLEFT", MageArcaneChargesFrame, "TOPLEFT", 39, -33 },
}

local paladinPositions = {
    { "TOPLEFT", PaladinPowerBarFrame, "TOPLEFT", 30, 32 },
    { "TOPLEFT", PaladinPowerBarFrame, "TOPLEFT", 41, 13 },
    { "TOPLEFT", PaladinPowerBarFrame, "TOPLEFT", 48, -7 },
    { "TOPLEFT", PaladinPowerBarFrame, "TOPLEFT", 44, -27 },
    { "TOPLEFT", PaladinPowerBarFrame, "TOPLEFT", 33, -45 },
}

local function HookClassComboPoints()
    local db = BetterBlizzFramesDB
    local hideLvl = db.hideLevelText
    local alwaysHideLvl = hideLvl and db.hideLevelTextAlways
    if db.moveResourceToTarget then
        if db.moveResourceToTargetRogue then
            if RogueComboPointBarFrame then
                SetupClassComboPoints(RogueComboPointBarFrame, (alwaysHideLvl and db.classicFrames and roguePositionsHiddenLvlClassic) or (db.classicFrames and roguePositionsClassic) or roguePositions, "ROGUE", 0.5, -44, -2, true)
            else
                BBF.ApplyComboPointTargetLayout()
            end
        end
        if db.moveResourceToTargetDruid then
            if DruidComboPointBarFrame then
                SetupClassComboPoints(DruidComboPointBarFrame, druidPositions, "DRUID", 0.55, -53, -2, true)
            else
                BBF.ApplyComboPointTargetLayout()
            end
        end
        if db.moveResourceToTargetWarlock then SetupClassComboPoints(WarlockPowerFrame, warlockPositions, "WARLOCK", 0.6, -56, 1) end
        if db.moveResourceToTargetMage then SetupClassComboPoints(MageArcaneChargesFrame, magePositions, "MAGE", 0.7, -61, -4) end
        if db.moveResourceToTargetPaladin then SetupClassComboPoints(PaladinPowerBarFrame, paladinPositions, "PALADIN", 0.75, -61, -8, true) end

        hookedResourceFrames = true
    end
end

local function ScaleClassResource()
    local playerClass = UnitClassBase("player")
    local key = "classResource" .. playerClass .. "Scale"
    local scale = BetterBlizzFramesDB[key] or 1.0

    local frames = {
        RogueComboPointBarFrame,
        DruidComboPointBarFrame,
        WarlockPowerFrame,
        MageArcaneChargesFrame,
        MonkHarmonyBarFrame,
        EssencePlayerFrame,
        PaladinPowerBarFrame,
        RuneFrame
    }

    for _, frame in ipairs(frames) do
        if frame then
            frame:SetScale(scale)
        end
    end

    if BBF.ApplyComboPointScale then BBF.ApplyComboPointScale(scale) end
end


function BBF.UpdateClassComboPoints()
    HookClassComboPoints()
    ScaleClassResource()
end




local classPowerFrames = {
    ROGUE = RogueComboPointBarFrame,
    DRUID = DruidComboPointBarFrame,
    WARLOCK = WarlockPowerFrame,
    MAGE = MageArcaneChargesFrame,
    MONK = MonkHarmonyBarFrame,
    EVOKER = EssencePlayerFrame,
    PALADIN = PaladinPowerBarFrame,
    DEATHKNIGHT = RuneFrame,
}
BBF.classPowerFrames = classPowerFrames

function BBF.HideClassResourceTooltip()
    if not BetterBlizzFramesDB.hideResourceTooltip then return end
    if BBF.HidingClassResourceTooltip then return end
    local class = UnitClassBase("player")
    local resourceFrame = classPowerFrames[class]
    if not resourceFrame then return end
    resourceFrame:EnableMouse(false)
    BBF.HidingClassResourceTooltip = true
end





function BBF.GetPlayerEliteMode(mode)
    local db = BetterBlizzFramesDB
    mode = mode or db.playerEliteFrameMode or 1
    if db.classicFrames and (db.classicFramesHDElite or db.classicFramesHDTextures) and mode <= 3 then
        return mode + 3
    end
    return mode
end

local selfElite = {
    classic = { "rare", "rareelite", "elite", "rare", "rareelite", "worldboss", "elite" },
    default = { "rare", "rareelite", "worldboss", "elite" },
    atlases = {
        rare = { "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver", 0, 1 },
        rareelite = { "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged", 11, -4, true },
        worldboss = { "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged", 11, -4 },
        elite = { "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold", 0, 1 },
    },
}

function BBF.GetSelfEliteClassification(unit)
    local db = BetterBlizzFramesDB
    if not db.playerEliteFrame or not unit or not UnitIsUnit(unit, "player") then return end
    if db.classicFrames then
        return selfElite.classic[BBF.GetPlayerEliteMode()]
    end
    return selfElite.default[db.playerEliteFrameMode or 1]
end

function BBF.GetUnitClassification(unit)
    return BBF.GetSelfEliteClassification(unit) or UnitClassification(unit)
end

function BBF.UpdateSelfEliteBossTexture(frame)
    if BetterBlizzFramesDB.classicFrames or not frame.unit then return end
    if BBF.HasNoPortrait and BBF.HasNoPortrait(frame.unit) then return end
    local container = frame.TargetFrameContainer
    local texture = container and container.BossPortraitFrameTexture
    if not texture then return end
    local data = selfElite.atlases[BBF.GetSelfEliteClassification(frame.unit)]
    if data then
        if not texture.bbfSelfElite then
            texture.bbfSelfEliteDesat = texture:IsDesaturated()
            texture.bbfSelfElite = true
        end
        texture:SetAtlas(data[1], TextureKitConstants.UseAtlasSize)
        texture:SetPoint("TOPRIGHT", container, "TOPRIGHT", data[2], data[3])
        local playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite
        if playerElite then
            local r, g, b = playerElite:GetVertexColor()
            texture:SetDesaturated(data[4] or texture.bbfSelfEliteDesat or playerElite:IsDesaturated())
            texture:SetVertexColor(r, g, b, texture:GetAlpha())
        else
            texture:SetDesaturated(data[4] or texture.bbfSelfEliteDesat)
        end
        texture:Show()
    elseif texture.bbfSelfElite then
        texture.bbfSelfElite = nil
        texture:SetDesaturated(texture.bbfSelfEliteDesat)
        if not texture.bbfDarkElite then
            texture:SetVertexColor(1, 1, 1, texture:GetAlpha())
        end
        if UnitIsUnit(frame.unit, "player") then
            texture:Hide()
        end
    end
    if BBF.UpdateBossDragonBronze then
        BBF.UpdateBossDragonBronze(frame)
    end
end

function BBF.SyncSelfEliteClassicArt(frame)
    local texture = frame.ClassicFrame and frame.ClassicFrame.Texture
    if not texture then return end
    local playerTexture = PlayerFrame.ClassicFrame and PlayerFrame.ClassicFrame.Texture
    if playerTexture and BBF.GetSelfEliteClassification(frame.unit) then
        if not texture.bbfSelfElite then
            texture.bbfSelfEliteDesat = texture:IsDesaturated()
            texture.bbfSelfElite = true
        end
        if texture.bbfClassicHD then
            BBF.ApplyClassicHDColor(texture)
        else
            texture:SetDesaturated(playerTexture:IsDesaturated() or (BBF.ClassicBronzeTintActive and BBF.ClassicBronzeTintActive()) or false)
        end
    elseif texture.bbfSelfElite then
        texture.bbfSelfElite = nil
        if texture.bbfClassicHD then
            BBF.ApplyClassicHDColor(texture)
        else
            texture:SetDesaturated(texture.bbfSelfEliteDesat)
        end
    end
end

function BBF.RefreshSelfEliteTargets()
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        if not frame.bbfSelfEliteHooked then
            frame.bbfSelfEliteHooked = true
            hooksecurefunc(frame, "CheckClassification", BBF.UpdateSelfEliteBossTexture)
        end
        if frame.unit and UnitIsUnit(frame.unit, "player") then
            local classicHook = frame.ClassicFrame and frame.ClassicFrame.OnCheckClassification
            if BetterBlizzFramesDB.classicFrames and classicHook then
                classicHook(frame)
            else
                BBF.UpdateSelfEliteBossTexture(frame)
            end
        end
    end
end

function BBF.ColorPlayerElite()
    local playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite
    if not playerElite then return end
    local db = BetterBlizzFramesDB
    local baseDesat = playerElite.bbfBaseDesat or false
    if BBF.DarkModeUnitFramesOn() and (db.playerEliteFrameDarkmode or db.darkModeEliteTexture) then
        local v = BBF.DarkModeEliteValue()
        playerElite:SetDesaturated(baseDesat or (db.darkModeEliteTexture and db.darkModeEliteTextureDesaturated) or false)
        playerElite:SetVertexColor(v, v, v)
    elseif not baseDesat and BBF.BronzeEliteDragonsActive and BBF.BronzeEliteDragonsActive() and (playerElite:GetAtlas() or ""):lower():find("gold", 1, true) then
        playerElite:SetDesaturated(true)
        local r, g, b = BBF.BronzeEliteDragonColor()
        playerElite:SetVertexColor(r, g, b, playerElite:GetAlpha())
    else
        playerElite:SetDesaturated(baseDesat)
        playerElite:SetVertexColor(1, 1, 1)
    end
end

function BBF.PlayerElite(mode)
    local db = BetterBlizzFramesDB

    if not db.classicFrames then
        if db.playerEliteFrame then
            if not PlayerFrame.PlayerFrameContainer.PlayerElite then
                PlayerFrame.PlayerFrameContainer.PlayerElite = PlayerFrame.PlayerFrameContainer:CreateTexture(nil, "OVERLAY", nil, 6)
                PlayerFrame.PlayerFrameContainer.PlayerElite:SetTexCoord(1, 0, 0, 1)
                PetPortrait:GetParent():SetFrameLevel(4)
                if RuneFrame then RuneFrame:SetFrameLevel(4) end
            end
            local playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite
            local alpha = db.playerEliteFrame and 1 or 0
            playerElite:SetDesaturated(false)
            playerElite:SetParent(PlayerFrame.PlayerFrameContainer)
            -- Set Elite style according to value
            if mode == 1 then -- Rare (Silver)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver")
                playerElite:SetSize(100, 100)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", 0, 0)
                playerElite:SetVertexColor(1, 1, 1, alpha)
            elseif mode == 2 then -- Boss (Silver Winged)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged")
                playerElite:SetSize(110, 91)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", -13, -5)
                playerElite:SetVertexColor(1, 1, 1, alpha)
                playerElite:SetDesaturated(true)
            elseif mode == 3 then -- Boss (Gold Winged)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged")
                playerElite:SetSize(110, 91)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", -13, -5)
                playerElite:SetVertexColor(1, 1, 1, alpha)
            elseif mode == 4 then -- Elite (Gold)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold")
                playerElite:SetSize(100, 100)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", 0, 0)
                playerElite:SetVertexColor(1, 1, 1, alpha)
            elseif mode > 4 then -- Only 4 available for Retail
                db.playerEliteFrameMode = 1
                BBF.PlayerElite(1)
            end
            playerElite.bbfBaseDesat = playerElite:IsDesaturated()
            BBF.ColorPlayerElite()
            BBF.eliteToggled = true
        elseif BBF.eliteToggled then
            local playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite
            if playerElite then
                playerElite:SetAlpha(0)
            end
        end
    else
        mode = BBF.GetPlayerEliteMode(mode)
        if db.playerEliteFrame then
            local alpha = mode > 3 and 1 or 0
            local playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite

            if mode > 3 then
                if not PlayerFrame.PlayerFrameContainer.PlayerElite then
                    PlayerFrame.PlayerFrameContainer.PlayerElite = PlayerFrame.PlayerFrameContainer:CreateTexture(nil, "OVERLAY", nil, 6)
                    PlayerFrame.PlayerFrameContainer.PlayerElite:SetTexCoord(1, 0, 0, 1)
                    PetPortrait:GetParent():SetFrameLevel(4)
                    if RuneFrame then RuneFrame:SetFrameLevel(4) end
                end
                playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite
                playerElite:SetParent(PlayerFrame.ClassicFrame)
                playerElite:SetDrawLayer("OVERLAY", 4)
            elseif playerElite then
                playerElite:SetAlpha(0)
            end
            if BBF.UpdateClassicPlayerArt then
                BBF.UpdateClassicPlayerArt()
            end

            -- Set Elite style according to value
            if playerElite then
                playerElite:SetDesaturated(false)
            end
            if mode == 4 then -- Rare (Silver)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver")
                playerElite:SetSize(99, 103)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", 3, -2)
                playerElite:SetVertexColor(1, 1, 1, alpha)
            elseif mode == 5 then -- Boss (Silver Winged)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged")
                playerElite:SetSize(107, 92)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", -6, -7)
                playerElite:SetVertexColor(1, 1, 1, alpha)
                playerElite:SetDesaturated(true)
            elseif mode == 6 then -- Boss (Gold Winged)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged")
                playerElite:SetSize(107, 92)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", -6, -7)
                playerElite:SetVertexColor(1, 1, 1, alpha)
            elseif mode == 7 then -- Elite (Gold)
                playerElite:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold")
                playerElite:SetSize(99, 103)
                playerElite:ClearAllPoints()
                playerElite:SetPoint("TOPLEFT", 3, -2)
                playerElite:SetVertexColor(1, 1, 1, alpha)
            end
            if playerElite then
                playerElite.bbfBaseDesat = playerElite:IsDesaturated()
                BBF.ColorPlayerElite()
            end
            BBF.eliteToggled = true
        elseif BBF.eliteToggled then
            local playerElite = PlayerFrame.PlayerFrameContainer.PlayerElite
            PlayerFrame.ClassicFrame.Texture:SetDesaturated(false)
            if playerElite then
                playerElite:SetAlpha(0)
            end
            if BBF.UpdateClassicPlayerArt then
                BBF.UpdateClassicPlayerArt()
            end
            BBF.eliteToggled = nil
        end
        BBF.UpdateClassicPlayerLevelRing()
    end
    BBF.RefreshSelfEliteTargets()
end




function BBF.ArenaOptimizer(disable, noPrint)
    do return end
    local db = BetterBlizzFramesDB
    if not db.arenaOptimizer and not disable then return end

    local cvars = {
        ["graphicsViewDistance"] = 1,
        ["farclip"] = 1000,
        ["horizonClip"] = 1000,
        ["horizonStart"] = 400,
        ["graphicsShadowQuality"] = 0,
        ["shadowTextureSize"] = 512,
        ["shadowSoft"] = 0,
        ["shadowNumCascades"] = 1,
        ["shadowMode"] = 0,
        ["shadowBlendCascades"] = 1,
        ["entityShadowFadeScale"] = 10,
        ["Sound_DialogVolume"] = 0,
        ["graphicsLiquidDetail"] = 0,
        ["waterDetail"] = 0,
        ["rippleDetail"] = 0,
        ["graphicsGroundClutter"] = 1,
        ["graphicsSSAO"] = 0,
        ["SSAO"] = 0,
        ["weatherDensity"] = 1,
    }

    if not db.arenaOptimizerSavedCVars then
        db.arenaOptimizerSavedCVars = {}
        local saved = db.arenaOptimizerSavedCVars
        for cvarName in pairs(cvars) do
            saved[cvarName] = GetCVar(cvarName)
        end
    end

    if disable then
        BBF.RunAfterCombat(function()
            for cvarName, savedValue in pairs(db.arenaOptimizerSavedCVars) do
                SetCVar(cvarName, savedValue)
            end
            db.arenaOptimizerSavedCVars = nil
        end)
        return
    end

    local inInstance, instanceType = IsInInstance()
    local isInArena = instanceType == "arena"

    if isInArena then
        BBF.RunAfterCombat(function()
            local changedCVars
            for cvarName, value in pairs(cvars) do
                if GetCVar(cvarName) ~= value then
                    SetCVar(cvarName, value)
                    changedCVars = true
                end
            end
            if changedCVars and not db.arenaOptimizerDisablePrint and not noPrint then
                C_Timer.After(1, function()
                    print("|cff00c0ff---------------|r")
                    BBF.Print(L["Print_Arena_Optimizer_Adjusted_Down"])
                    print("|cff00c0ff---------------|r")
                end)
            end
        end)
    else
        BBF.RunAfterCombat(function()
            local changedCVars
            for cvarName, savedValue in pairs(db.arenaOptimizerSavedCVars) do
                if GetCVar(cvarName) ~= savedValue then
                    SetCVar(cvarName, savedValue)
                    changedCVars = true
                end
            end
            if changedCVars and not db.arenaOptimizerDisablePrint and not noPrint then
                C_Timer.After(1, function()
                    print("|cff00c0ff---------------|r")
                    BBF.Print(L["Print_Arena_Optimizer_Adjusted_Up"])
                    print("|cff00c0ff---------------|r")
                end)
            end
        end)
    end
end

local function KeepTextureSolid(texture)
    if not texture then return end
    texture:SetIgnoreParentAlpha(true)
end

local function KeepRangeBackgroundSolid(frame)
    if not BetterBlizzFramesDB.partyFrameRangeAlphaSolidBackground then return end
    if frame.background then
        KeepTextureSolid(frame.background)
        frame.background:SetAlpha(1)
    end
    KeepTextureSolid(frame.bbfHealthBackground)
    KeepTextureSolid(frame.bbfManaBackground)
end

function BBF.HookAndUpdatePartyFrameRangeAlpha(toggle)
    if not BetterBlizzFramesDB.changePartyFrameRangeAlpha then return end
    local function UpdateRangeAlpha(frame)
        if issecretvalue(frame) then return end
        if not frame or not frame.displayedUnit then return end
        if frame:IsForbidden() or string.match(frame.displayedUnit, "nameplate") then return end
        if (not IsInGroup() and not IsInRaid()) and frame.displayedUnit == "player" then
            frame:SetAlpha(1)
            KeepRangeBackgroundSolid(frame)
            return
        end
        local inRange = UnitInRange(frame.displayedUnit)
        frame:SetAlphaFromBoolean(inRange, 1, BetterBlizzFramesDB.partyFrameRangeAlpha or 0.55)
        KeepRangeBackgroundSolid(frame)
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

--########################################################
function BBF.MiniFrame(frame)
    local db = BetterBlizzFramesDB
    if not BBF.IsMiniFrame(frame) then return end

    BBF.StopMiniFrameBars(frame)
    BBF.HideMiniFrameBarArt(frame)
    if frame ~= PlayerFrame and BBF.UpdateHealthbarMirror then
        BBF.UpdateHealthbarMirror(frame)
    end

    -- Set up common variables for target/focus frames
    local healthBar, manaBar, compactRing, frameTexture, flash, reputationColor, levelText, name

    if frame.ClassicFrame then
        frame.ClassicFrame:Hide()
        frame.ClassicFrame.Background:Hide()
    end

    if frame ~= PlayerFrame then
        -- Variables for Target and Focus Frames
        healthBar = frame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer
        manaBar = frame.TargetFrameContent.TargetFrameContentMain.ManaBar
        compactRing = frame.TargetFrameContainer.compactRing
        frameTexture = frame.TargetFrameContainer.FrameTexture
        flash = frame.TargetFrameContainer.Flash
        reputationColor = frame.TargetFrameContent.TargetFrameContentMain.ReputationColor
        levelText = frame.TargetFrameContent.TargetFrameContentMain.LevelText
        name = frame.bbfName or frame.TargetFrameContent.TargetFrameContentMain.Name

        -- Common customization for Target and Focus Frames
        healthBar:SetAlpha(0)
        manaBar:SetAlpha(0)

        if not compactRing then
            if frame.ClassicFrame then
                compactRing = frame.TargetFrameContainer:CreateTexture(frame:GetName().."CompactRing", "ARTWORK")
                compactRing:SetTexture("Interface\\TargetingFrame\\playerframe")
                compactRing:SetSize(99,99)
                compactRing:SetPoint("CENTER", frame.TargetFrameContainer.Portrait, "CENTER", 13, -14)
                frame.TargetFrameContainer.compactRing = compactRing

                local mask = frame.TargetFrameContainer:CreateMaskTexture(nil, "ARTWORK")
                mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                mask:SetSize(70, 70)
                mask:SetPoint("CENTER", frame.TargetFrameContainer.Portrait, "CENTER", 0, 0)
                compactRing:AddMaskTexture(mask)
                name:SetParent(frame)
            else
                compactRing = frame.TargetFrameContainer:CreateTexture(frame:GetName().."CompactRing", "ARTWORK")
                compactRing:SetAtlas("Map_Faction_Ring")
                compactRing:SetSize(71, 70)
                compactRing:SetPoint("CENTER", frame.TargetFrameContainer.Portrait, "CENTER", 1, -2)
                frame.TargetFrameContainer.compactRing = compactRing
            end
            if BBF.DarkModeUnitFramesOn() then
                compactRing:SetDesaturated(true)
                local color = db.darkModeColor
                compactRing:SetVertexColor(color, color, color)
            end
        end
        compactRing:Show()

        frameTexture:Hide()
        flash:SetAlpha(0)
        reputationColor:SetAlpha(0)

        name:SetScale(1.4)
        BBF.RefreshNameLayouts()

        levelText:Hide()
        levelText:ClearAllPoints()
        levelText:SetPoint("CENTER", hiddenFrame, "CENTER")

    else
        -- Variables specific to the Player Frame
        healthBar = frame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer
        manaBar = frame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar
        frameTexture = frame.PlayerFrameContainer.FrameTexture
        flash = frame.PlayerFrameContainer.FrameFlash
        name = PlayerFrame.bbfName or PlayerName
        local altTexture = PlayerFrame.PlayerFrameContainer.AlternatePowerFrameTexture
        local levelText = PlayerLevelText
        levelText:SetParent(hiddenFrame)
        name:SetWidth(180)

        if frame.ocdLine1 then
            frame.ocdLine1:SetParent(hiddenFrame)
            frame.ocdLine2:SetParent(hiddenFrame)
            frame.ocdLine3:SetParent(hiddenFrame)
        end

        -- Customize Player Frame differently if needed
        healthBar:SetAlpha(0)
        manaBar:SetAlpha(0)
        frameTexture:SetParent(hiddenFrame)
        altTexture:SetParent(hiddenFrame)
        -- if AlternatePowerBar then
        --     AlternatePowerBar:SetParent(hiddenFrame) -- avoid doing on delay in this func due to SetParent call potentially being done while in combat
        -- end
        PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PlayerPortraitCornerIcon:SetParent(hiddenFrame)
        PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture:SetParent(hiddenFrame)
        flash:SetAlpha(0)
        PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:SetAtlas("CircleMask")
        PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:SetSize(57,57)
        local a,b,c,d,e = PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:GetPoint()
        PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:SetPoint(a,b,c,d,e-2)

        if not compactRing then
            if frame.ClassicFrame then
                compactRing = frame.PlayerFrameContainer:CreateTexture(frame:GetName().."CompactRing", "ARTWORK")
                compactRing:SetTexture("Interface\\TargetingFrame\\playerframe")
                compactRing:SetSize(99,99)
                compactRing:SetPoint("CENTER", frame.PlayerFrameContainer.PlayerPortrait, "CENTER", 13, -14)
                frame.PlayerFrameContainer.compactRing = compactRing

                local mask = frame.PlayerFrameContainer:CreateMaskTexture(nil, "ARTWORK")
                mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                mask:SetSize(70, 70)
                mask:SetPoint("CENTER", frame.PlayerFrameContainer.PlayerPortrait, "CENTER", 0, 0)
                compactRing:AddMaskTexture(mask)

                name:SetParent(frame)

                frame.PlayerFrameContent:SetParent(hiddenFrame)
                if frame.AltManaBarBBF then
                    frame.AltManaBarBBF:SetParent(hiddenFrame)
                end

            else
                compactRing = frame.PlayerFrameContainer:CreateTexture(frame:GetName().."CompactRing", "ARTWORK")
                compactRing:SetAtlas("Map_Faction_Ring")
                compactRing:SetSize(71, 70)
                compactRing:SetPoint("CENTER", frame.PlayerFrameContainer.PlayerPortrait, "CENTER", 0, -2)
                frame.PlayerFrameContainer.compactRing = compactRing
            end
            if BBF.DarkModeUnitFramesOn() then
                compactRing:SetDesaturated(true)
                local color = db.darkModeColor
                compactRing:SetVertexColor(color, color, color)
            end
        end
        compactRing:Show()

        local classColor = db.classColorFrameTexture and C_ClassColor.GetClassColor((UnitClassBase("player")))
        if classColor then
            compactRing:SetDesaturated(true)
            compactRing:SetVertexColor(classColor.r, classColor.g, classColor.b)
        elseif BBF.DarkerBronzeActive() then
            compactRing:SetDesaturated(false)
            compactRing:SetVertexColor(BBF.DARKER_BRONZE_R, BBF.DARKER_BRONZE_G, BBF.DARKER_BRONZE_B)
        end

        name:SetScale(1.4)
        BBF.RefreshNameLayouts()
    end
end

function BBF.MoveToTFrames()
    if not InCombatLockdown() then
        TargetFrameToT:ClearAllPoints()
        if BetterBlizzFramesDB.targetToTAnchor == "BOTTOMRIGHT" then
            TargetFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.targetToTAnchor),TargetFrame,BetterBlizzFramesDB.targetToTAnchor,BetterBlizzFramesDB.targetToTXPos - 108,BetterBlizzFramesDB.targetToTYPos + 10)
        else
            TargetFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.targetToTAnchor),TargetFrame,BetterBlizzFramesDB.targetToTAnchor,BetterBlizzFramesDB.targetToTXPos,BetterBlizzFramesDB.targetToTYPos)
        end
        TargetFrameToT:SetScale(BetterBlizzFramesDB.targetToTScale)
        --TargetFrameToT.SetPoint=function()end

        FocusFrameToT:ClearAllPoints()
        if BetterBlizzFramesDB.focusToTAnchor == "BOTTOMRIGHT" then
            FocusFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.focusToTAnchor),FocusFrame,BetterBlizzFramesDB.focusToTAnchor,BetterBlizzFramesDB.focusToTXPos - 108,BetterBlizzFramesDB.focusToTYPos + 10)
        else
            FocusFrameToT:SetPoint(BBF.GetOppositeAnchor(BetterBlizzFramesDB.focusToTAnchor),FocusFrame,BetterBlizzFramesDB.focusToTAnchor,BetterBlizzFramesDB.focusToTXPos,BetterBlizzFramesDB.focusToTYPos)
        end
        FocusFrameToT:SetScale(BetterBlizzFramesDB.focusToTScale)
        --FocusFrameToT.SetPoint=function()end
        BBF.UpdateToTStrata()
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
    return 1
end

function BBF.ClassColorLegacyCombos()
    if not (BetterBlizzFramesDB.enableLegacyComboPointsMulticlass and BetterBlizzFramesDB.legacyMulticlassComboClassColor) then return end
    if not BBF.LegacyComboFrame or not BBF.LegacyComboFrame.ComboPoints then return end

    local startIndex = GetLegacyComboStartIndex()
    if not startIndex then return end

    local class = UnitClassBase("player")
    local powerType = legacyComboPowerTypes[class]
    if not powerType then return end

    local frame = BBF.LegacyComboFrame
    local comboIndex = startIndex
    local maxPoints = UnitPowerMax("player", powerType)

    -- Shared baseline config (Monk-style)
    local baseConfig = {
        texture = "AncientMana",
        texCoord = {0, 1, 0, 1},
        size = {14, 14},
        pointOffset = {-1, 1.5},
        color = {1, 1, 1}, -- Monk green
    }

    -- Optional class-specific color overrides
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

    local specID = BBF.GetSpecialization() and BBF.GetSpecializationInfo(BBF.GetSpecialization())
    local config = {}

    -- Use class spec override if available
    local classConfig = classOverrides[class]
    if classConfig then
        if classConfig.specs and specID and classConfig.specs[specID] then
            config = classConfig.specs[specID]
        else
            config = classConfig
        end
    end

    -- Merge with baseline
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
    if not BBF.LegacyCombosOn() then return end
    if not BBF.LegacyComboFrame or not BBF.LegacyComboFrame.ComboPoints then return end
    local class = UnitClassBase("player")
    local supported = {
        MONK = true, DEATHKNIGHT = true, EVOKER = true,
        WARLOCK = true, PALADIN = true, MAGE = true,
    }
    if not supported[class] then return end

    local enabled = GetLegacyComboStartIndex()
    if not enabled then return end

    local lastComboPoints = 0

    local showAlways = BetterBlizzFramesDB.alwaysShowLegacyComboPoints

    local function UpdateGenericLegacyCombo()
        local powerType = legacyComboPowerTypes[class]
        if not powerType then return end

        local comboPoints, maxComboPoints

        -- Special handling for Death Knight runes
        if class == "DEATHKNIGHT" then
            comboPoints = 0
            maxComboPoints = 6
            -- Count available runes
            for i = 1, maxComboPoints do
                local start, duration, runeReady = GetRuneCooldown(i)
                if runeReady or (start == 0 and duration == 0) then
                    comboPoints = comboPoints + 1
                end
            end
        else
            comboPoints = UnitPower("player", powerType)
            maxComboPoints = UnitPowerMax("player", powerType)
        end

        local frame = BBF.LegacyComboFrame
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
                point:SetShown(BBF.LegacyComboPointShown(i, comboPoints, maxComboPoints, showAlways))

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
                            timeToFade = BBF.LEGACY_COMBO_HIGHLIGHT_FADE_IN,
                            finishedFunc = BBF.LegacyComboShineFadeIn,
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

    BBF.HookLegacyComboUpdate(UpdateGenericLegacyCombo)

    -- Special handling for Death Knight rune updates
    if class == "DEATHKNIGHT" then
        local runeUpdateFrame = CreateFrame("Frame")
        runeUpdateFrame:RegisterEvent("RUNE_POWER_UPDATE")
        runeUpdateFrame:RegisterEvent("RUNE_TYPE_UPDATE")
        runeUpdateFrame:SetScript("OnEvent", function(self, event, runeIndex)
            UpdateGenericLegacyCombo()
        end)
    end
end


function BBF.UpdateLegacyComboPosition()
    if not BBF.LegacyComboFrame then return end
    local db = BetterBlizzFramesDB
    local scale = db.legacyComboScale

    BBF.LegacyComboFrame:ClearAllPoints()
    BBF.LegacyComboFrame:SetPoint("TOPRIGHT", TargetFrame:GetPortrait(), "CENTER", (30 + db.legacyComboXPos) / scale, (35 + db.legacyComboYPos) / scale)
    BBF.LegacyComboFrame:SetScale(scale)
    if BBF.LegacyComboFrame:GetParent() == TargetFrame then
        BBF.RaiseAboveTargetArt(BBF.LegacyComboFrame, "HIGH")
    end
end

function BBF.FixLegacyComboPointsLocation()
    BBF.EnforceForeverComboPoints()
    if BBF.LegacyCombosOn() then
        BBF.EnableLegacyComboFrame()
        local frame = BBF.LegacyComboFrame
        frame:SetParent(TargetFrame)
        frame:SetFrameStrata("HIGH")
        BBF.UpdateLegacyComboPosition()
    else
        BBF.DisableLegacyComboFrame()
    end
end

function BBF.AlwaysShowLegacyComboPoints()
    if not BetterBlizzFramesDB.alwaysShowLegacyComboPoints then return end
    if BetterBlizzFramesDB.instantComboPoints then return end
    if BBF.alwaysShowLegacyComboHooked then return end
    local class = UnitClassBase("player")
    if class ~= "ROGUE" and class ~= "DRUID" then return end
    local function UpdateLegacyComboFrame()
        if not BetterBlizzFramesDB.alwaysShowLegacyComboPoints then return end
        local frame = BBF.LegacyComboFrame
        local comboPoints = GetComboPoints("player", "target")
        local maxComboPoints = UnitPowerMax("player", Enum.PowerType.ComboPoints)
        frame:Show()
        frame:SetAlpha(1)
        for i = 1, maxComboPoints do
            local point = frame.ComboPoints[i]
            if point then
                point:Show()
                point:SetAlpha(1)
                point.Highlight:SetAlpha(i <= comboPoints and 1 or 0)
                point.Shine:SetAlpha(0)
            end
        end
    end
    if BBF.LegacyCombosOn() and BBF.LegacyComboFrame then
        BBF.HookLegacyComboUpdate(UpdateLegacyComboFrame)
        UpdateLegacyComboFrame()
        BBF.alwaysShowLegacyComboHooked = true
    end
end

local function UpdateLegacyComboActiveOnly(frame)
    if not frame or not frame.ComboPoints or not frame.maxComboPoints then return end
    local db = BetterBlizzFramesDB
    local comboPoints = GetComboPoints("player", "target")
    for i = 1, frame.maxComboPoints do
        local point = frame.ComboPoints[i]
        if point then
            point:SetShown(BBF.LegacyComboPointShown(i, comboPoints, frame.maxComboPoints, db.alwaysShowLegacyComboPoints))
        end
    end
end

function BBF.LegacyComboActiveOnly()
    if not BBF.LegacyComboFrame or not BBF.LegacyCombosOn() then return end
    local class = UnitClassBase("player")
    if class ~= "ROGUE" and class ~= "DRUID" then return end
    if not BBF.legacyComboActiveOnlyHooked then
        if not BetterBlizzFramesDB.legacyComboActiveOnly then return end
        BBF.legacyComboActiveOnlyHooked = true
        BBF.HookLegacyComboUpdate(function(frame)
            if BetterBlizzFramesDB.legacyComboActiveOnly then
                UpdateLegacyComboActiveOnly(frame)
            end
        end)
    end
    UpdateLegacyComboActiveOnly(BBF.LegacyComboFrame)
end

local HD_COMBO_POINT = "Interface\\AddOns\\BetterBlizzFrames\\media\\classicTextures\\MoTextures\\ComboPoint.png"

local function LegacyComboPointTexture()
    return BBF.ClassicHDTexturesActive and BBF.ClassicHDTexturesActive() and HD_COMBO_POINT or 130973
end

function BBF.HDLegacyComboPoints()
    if not BBF.LegacyComboFrame or not BBF.LegacyComboFrame.ComboPoints then return end
    if not (BBF.ClassicHDTexturesActive and BBF.ClassicHDTexturesActive()) then return end
    for _, point in ipairs(BBF.LegacyComboFrame.ComboPoints) do
        for i = 1, point:GetNumRegions() do
            local region = select(i, point:GetRegions())
            if region and region:IsObjectType("Texture") and region:GetDrawLayer() == "BACKGROUND" then
                region.bbfDarkerBronze = true
                BBF.SetClassicTexture(region, 130973)
                region:SetTexCoord(0, 0.375, 0, 1)
            end
        end
        if point.Highlight and not point.Highlight:GetAtlas() then
            point.Highlight:SetTexture(HD_COMBO_POINT)
            point.Highlight:SetTexCoord(0.375, 0.5625, 0, 1)
        end
        if point.Shine then
            point.Shine:SetTexture(HD_COMBO_POINT)
            point.Shine:SetTexCoord(0.5625, 1, 0, 1)
        end
    end
end

function BBF.ApplyLegacyBlueCombos(isEnabled)
    if not BBF.LegacyComboFrame or not BBF.LegacyComboFrame.ComboPoints then return end

    local frame = BBF.LegacyComboFrame
    local comboIndex = 1--frame.startComboPointIndex or 2
    local maxPoints = UnitPowerMax("player", Enum.PowerType.Chi)

    for i = 1, maxPoints do
        local point = frame.ComboPoints[comboIndex]
        if point then
            if isEnabled then
                point.Highlight:SetAtlas("AncientMana")
                point.Highlight:SetTexCoord(0, 1, 0, 1)
                point.Highlight:SetSize(14, 14)
                point.Highlight:SetPoint("TOPLEFT", point, "TOPLEFT", -1, 1.5)
                point.charged = true
            else
                point.Highlight:SetTexture(LegacyComboPointTexture())
                point.Highlight:SetTexCoord(0.375, 0.5625, 0, 1)
                point.Highlight:SetSize(8, 16)
                point.Highlight:SetPoint("TOPLEFT", point, "TOPLEFT", 2, 0)
                point.charged = false
            end
        end
        comboIndex = comboIndex + 1
    end
end

function BBF.LegacyBlueCombos()
    if not BetterBlizzFramesDB.legacyBlueComboPoints then return end
    if not BBF.LegacyCombosOn() then return end
    local class = UnitClassBase("player")
    if class == "ROGUE" then
        local function BlueLegacyComboRogue()
            local frame = BBF.LegacyComboFrame
            if not frame or not frame.ComboPoints then return end

            local chargedPowerPoints = GetUnitChargedPowerPoints("player") or {}

            for i = 1, 2 do
                local point = frame.ComboPoints[i]
                if point then
                    local isCharged = tContains(chargedPowerPoints, i)

                    if isCharged then
                        point.Highlight:SetAtlas("AncientMana")
                        point.Highlight:SetTexCoord(0, 1, 0, 1)
                        point.Highlight:SetSize(14, 14)
                        point.Highlight:SetPoint("TOPLEFT", point, "TOPLEFT", -1, 1.5)
                        point.charged = true
                    elseif point.charged then
                        point.Highlight:SetTexture(LegacyComboPointTexture())
                        point.Highlight:SetTexCoord(0.375, 0.5625, 0, 1)
                        point.Highlight:SetSize(8, 16)
                        point.Highlight:SetPoint("TOPLEFT", point, "TOPLEFT", 2, 0)
                        point.charged = false
                    end
                end
            end
        end
        if BBF.LegacyComboFrame then BBF.HookLegacyComboUpdate(BlueLegacyComboRogue) end
    end
end


function BBF.InstantComboPoints()
    if not BetterBlizzFramesDB.instantComboPoints then return end
    if BBF.InstantComboPointsActive then return end

    local class = UnitClassBase("player")

    local function HookPrdClassFrame(func)
        local prd = PersonalResourceDisplayFrame
        if not prd then return end
        if prd.classFrame then
            hooksecurefunc(prd.classFrame, "UpdatePower", func)
            return
        end
        if not prd.SetupClassBar then return end
        local hooked
        hooksecurefunc(prd, "SetupClassBar", function(self)
            if hooked or not self.classFrame then return end
            hooked = true
            hooksecurefunc(self.classFrame, "UpdatePower", func)
        end)
    end

    local function UpdateRogueComboPoints(self)
        if not self or self:IsForbidden() then return end
        local comboPoints = GetComboPoints(UnitHasVehicleUI("player") and "vehicle" or "player", "target")
        local chargedPowerPoints = GetUnitChargedPowerPoints("player") or {}

        for i, point in ipairs(self.classResourceButtonTable) do
            local isFull = i <= comboPoints
            local isCharged = tContains(chargedPowerPoints, i)

            for _, transitionAnim in ipairs(point.transitionAnims) do
                transitionAnim:Stop()
            end

            point.IconUncharged:SetAlpha(isFull and not isCharged and 1 or 0)
            point.IconCharged:SetAlpha(isFull and isCharged and 1 or 0)
            point.BGActive:SetAlpha(isFull and 1 or 0)
            point.BGInactive:SetAlpha(isFull and 0 or 1)
            point.FXUncharged:SetAlpha(isFull and not isCharged and 1 or 0)
            point.FXCharged:SetAlpha(isFull and isCharged and 1 or 0)

            if isCharged then
                if isFull then
                    point.ChargedFrameActive:SetAlpha(1)
                    point.ChargedFrameInactive:SetAlpha(0)
                else
                    point.ChargedFrameActive:SetAlpha(0)
                    point.ChargedFrameInactive:SetAlpha(1)
                end
            else
                point.ChargedFrameActive:SetAlpha(0)
                point.ChargedFrameInactive:SetAlpha(0)
            end
        end
    end

    local function UpdateLegacyComboFrame()
        local frame = BBF.LegacyComboFrame
        if not frame or not frame.ComboPoints then return end

        local comboPoints = GetComboPoints("player", "target")
        local maxComboPoints = UnitPowerMax("player", Enum.PowerType.ComboPoints)
        local showAlways = BetterBlizzFramesDB.alwaysShowLegacyComboPoints or false

        BBF.CancelAllFades(frame)
        frame:SetAlpha(1)
        frame:Show()

        for i = 1, maxComboPoints do
            local point = frame.ComboPoints[i]
            if point then
                BBF.CancelAllFades(point.Highlight)
                BBF.CancelAllFades(point.Shine)
                BBF.CancelAllFades(point)

                point:SetAlpha(1)
                point.Highlight:SetAlpha(i <= comboPoints and 1 or 0)
                point.Shine:SetAlpha(0)

                point:SetShown(BBF.LegacyComboPointShown(i, comboPoints, maxComboPoints, showAlways))
            end
        end

        if comboPoints == 0 and not showAlways then
            frame:Hide()
        end

        BBF.CancelAllFades(frame)
    end

    local function UpdateComboRing(self)
        for _, point in ipairs(self.ComboPoints) do
            local animating
            for _, transitionAnim in ipairs(point.transitionAnims) do
                if transitionAnim:IsPlaying() then
                    transitionAnim:Stop()
                    animating = true
                end
            end
            if animating then
                for _, fxTexture in ipairs(point.fxTextures) do
                    fxTexture:SetAlpha(0)
                end
                local isFull = point.isFull
                point.BGActive:SetAlpha(isFull and 1 or 0)
                point.IconUncharged:SetAlpha(isFull and 1 or 0)
                point.BGInactive:SetAlpha(isFull and 0 or 1)
            end
        end
        if UIFrameIsFading(self) then
            UIFrameFadeRemoveFrame(self)
            self:SetAlpha(1)
        end
    end

    local function HookComboRing()
        local ring = ComboFrame
        if not ring or not ring.ComboPoints or ring == BBF.LegacyComboFrame or type(ring.Update) ~= "function" then return end
        hooksecurefunc(ring, "Update", UpdateComboRing)
        UpdateComboRing(ring)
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
        if not BBP then HookPrdClassFrame(UpdateMonkChi) end
    elseif class == "ROGUE" then
        if RogueComboPointBarFrame then hooksecurefunc(RogueComboPointBarFrame, "UpdatePower", UpdateRogueComboPoints) end
        if not BBP then HookPrdClassFrame(UpdateRogueComboPoints) end
        if BBF.LegacyComboFrame then BBF.HookLegacyComboUpdate(UpdateLegacyComboFrame) end
        HookComboRing()
    elseif class == "DRUID" then
        local function UpdateDruidBar(self)
            local point = self.classResourceButtonTable and self.classResourceButtonTable[1]
            if point and point.IconUncharged then
                UpdateRogueComboPoints(self)
            elseif point and point.Point_Icon then
                UpdateDruidComboPoints(self)
            end
        end
        if DruidComboPointBarFrame then hooksecurefunc(DruidComboPointBarFrame, "UpdatePower", UpdateDruidBar) end
        if not BBP then HookPrdClassFrame(UpdateDruidBar) end
        if BBF.LegacyComboFrame then BBF.HookLegacyComboUpdate(UpdateLegacyComboFrame) end
        HookComboRing()
    elseif class == "MAGE" then
        if MageArcaneChargesFrame then hooksecurefunc(MageArcaneChargesFrame, "UpdatePower", UpdateArcaneCharges) end
        if not BBP then HookPrdClassFrame(UpdateArcaneCharges) end
    elseif class == "PALADIN" then
        if PaladinPowerBarFrame then hooksecurefunc(PaladinPowerBarFrame, "UpdatePower", UpdatePaladinHolyPower) end
        if not BBP then HookPrdClassFrame(UpdatePaladinHolyPower) end
    end
    BBF.InstantComboPointsActive = true
end

function BBF.RecolorHpTempLoss()
    -- Player Frame
    local player = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer
    local playerTexture = player.PlayerFrameTempMaxHealthLoss:GetStatusBarTexture()
    if playerTexture then
        playerTexture:SetVertexColor(1,0,0)
        playerTexture:SetBlendMode("ADD")
    end

    -- Hide the TempMaxHealthLossDivider if it exists
    if player.TempMaxHealthLossDivider then
        player.TempMaxHealthLossDivider:SetAlpha(0)
    end

    -- Target Frame
    local target = TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.TempMaxHealthLoss.TempMaxHealthLossTexture
    if target then
        target:SetVertexColor(1,0,0)
        target:SetBlendMode("ADD")
    end

    -- Focus Frame
    local focus = FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.TempMaxHealthLoss.TempMaxHealthLossTexture
    if focus then
        focus:SetVertexColor(1,0,0)
        focus:SetBlendMode("ADD")
    end

    -- Party Frames
    for i = 1, 5 do
        local frame = _G["CompactPartyFrameMember"..i.."TempMaxHealthLoss"]
        if frame then
            local texture = frame:GetStatusBarTexture()
            if texture then
                texture:SetVertexColor(1,0,0,0.9)
                texture:SetBlendMode("ADD")
            end
        end
    end
end

function BBF.ResizeUIWidgetPowerBarFrame()
    if not UIWidgetPowerBarContainerFrame then return end
    local scale = BetterBlizzFramesDB.uiWidgetPowerBarScale
    if scale == 1 and UIWidgetPowerBarContainerFrame:GetScale() == 1 then return end
    UIWidgetPowerBarContainerFrame:SetScale(scale)
end

function BBF.RaiseTargetFrameLevel()
    if not BetterBlizzFramesDB.raiseTargetFrameLevel then return end
    if BBF.raisingTargetFrameLevel then return end
    if C_AddOns.IsAddOnLoaded("ClassicFrames") then
        BBF.Print(L["Print_Raise_TargetFrame_Not_Supported_ClassicFrames"])
        return
    end
    TargetFrame:SetFrameStrata("MEDIUM")
    TargetFrame:SetFrameLevel(0)
    BBF.RaiseCombosAboveTargetArt()

    BBF.raisingTargetFrameLevel = true
    BBF.UpdateToTStrata()
end

function BBF.ShowBlizzThreatMeter(toggled)
    local db = BetterBlizzFramesDB
    if db.showBlizzThreatMeter == nil then
        db.showBlizzThreatMeter = C_CVar.GetCVarBool("threatShowNumeric") and true or false
    end
    if db.showBlizzThreatMeter then
        C_CVar.SetCVar("threatShowNumeric", "1")
    elseif toggled then
        C_CVar.SetCVar("threatShowNumeric", "0")
    end
    if BBF.UpdateThreatMeterShift then
        BBF.UpdateThreatMeterShift()
    end
end

local calmGlowWrappers = {}
local calmGlowAlpha

local function CalmGlowWrapper(parent)
    local wrapper = calmGlowWrappers[parent]
    if not wrapper then
        wrapper = CreateFrame("Frame", nil, parent)
        wrapper:SetAllPoints(parent)
        calmGlowWrappers[parent] = wrapper
    end
    wrapper:SetFrameLevel(parent:GetFrameLevel())
    wrapper:SetAlpha(calmGlowAlpha or 1)
    return wrapper
end

local function PlaceCalmStatusGlow(status)
    local parent = status.bbfCalmParent
    if not parent then return end
    status.bbfCalmReparenting = true
    status:SetParent(calmGlowAlpha and CalmGlowWrapper(parent) or parent)
    status.bbfCalmReparenting = nil
end

local function SetCalmStatusGlow(status, alpha)
    calmGlowAlpha = alpha
    if not status.bbfCalmParent then
        status.bbfCalmParent = status:GetParent()
        hooksecurefunc(status, "SetParent", function(self, parent)
            if self.bbfCalmReparenting then return end
            self.bbfCalmParent = parent
            if calmGlowAlpha then
                PlaceCalmStatusGlow(self)
            end
        end)
    end
    PlaceCalmStatusGlow(status)
end

function BBF.UpdateCalmerCombatGlow()
    local db = BetterBlizzFramesDB
    if not db.calmerCombatGlow and not BBF.calmerCombatGlowOn then return end
    BBF.calmerCombatGlowOn = db.calmerCombatGlow or nil
    local alpha = 1
    if db.calmerCombatGlow then
        alpha = db.calmerCombatGlowAlpha
        if alpha == 0.65 and BBF.DarkModeUnitFramesOn() then
            alpha = 0.55
        end
    end
    local frames = { PlayerFrame, TargetFrame, FocusFrame, PetFrame }
    if PartyFrame then
        for i = 1, 4 do
            frames[#frames + 1] = PartyFrame["MemberFrame" .. i]
        end
    end
    for i = 1, 5 do
        frames[#frames + 1] = _G["Boss" .. i .. "TargetFrame"]
    end
    for _, frame in ipairs(frames) do
        local glow = frame.threatIndicator
        if glow then
            glow:SetAlpha(alpha)
        end
    end
    local status = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture
    if status then
        SetCalmStatusGlow(status, alpha ~= 1 and alpha or nil)
    end
end

function BBF.RaiseTargetCastbarStratas()
    if not BetterBlizzFramesDB.raiseTargetCastbarStrata then return end
    TargetFrameSpellBar:SetFrameStrata("HIGH")
    TargetFrameSpellBar:SetFrameLevel(2000)
    FocusFrameSpellBar:SetFrameStrata("HIGH")
    FocusFrameSpellBar:SetFrameLevel(2000)
end

-- works with default frames but NOT ClassicFrames
-- function BBF.RaiseTargetFrameLevel()
--     if not BetterBlizzFramesDB.raiseTargetFrameLevel then return end
--     if BBF.raisingTargetFrameLevel then return end
--     local TargetFrameProxy = CreateFrame("Frame", nil, UIParent)
--     TargetFrameProxy:SetFrameStrata("MEDIUM")
--     TargetFrameProxy:SetFrameLevel(1)
--     TargetFrame:SetParent(TargetFrameProxy)

--     TargetFrameProxy:RegisterEvent("PLAYER_TARGET_CHANGED")
--     TargetFrameProxy:RegisterEvent("PLAYER_FOCUS_CHANGED")
--     TargetFrameProxy:SetScript("OnEvent", function()
--         TargetFrame:SetParent(TargetFrameProxy)
--     end)

--     BBF.raisingTargetFrameLevel = true
-- end





function BBF.ShowCooldownDuringCC()
    if not BetterBlizzFramesDB.fixActionBarCDs then return end
    if BBF.ShowCooldownDuringCCActive then return end
    BBF.ShowCooldownDuringCCActive = true
    if C_AddOns.IsAddOnLoaded("Bartender4") then
        local BARTENDER4_NUM_MAX_BUTTONS = 180
        for i = 1, BARTENDER4_NUM_MAX_BUTTONS do
            local button = _G["BT4Button" .. i]
            if button and button.lossOfControlCooldown then
                button.lossOfControlCooldown:SetParent(BBF.hiddenFrame)
                hooksecurefunc(button.lossOfControlCooldown, "SetCooldownFromDurationObject", function()
                    local inCC = C_LossOfControl.GetActiveLossOfControlDataCount() > 0
                    if not inCC then return end
                    button.cooldown:Show()
                    local actionType, id = GetActionInfo(button.action)
                    if actionType == "spell" or actionType == "macro" then
                        local cd = C_Spell.GetSpellCooldownDuration(id)
                        if cd then
                            button.cooldown:SetCooldownFromDurationObject(cd)
                        end
                    end
                end)
            end
        end
        return
    end
    local blizzPrefixes = {
        "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
        "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button",
        "MultiBar6Button", "MultiBar7Button", "PetActionButton"
    }

    for _, prefix in ipairs(blizzPrefixes) do
        for i = 1, 12 do
            local btn = _G[prefix .. i]
            if btn and btn.lossOfControlCooldown then
                btn.lossOfControlCooldown:SetParent(BBF.hiddenFrame)
            end
        end
    end

    hooksecurefunc("ActionButton_UpdateCooldown", function(btn)
        local inCC = C_LossOfControl.GetActiveLossOfControlDataCount() > 0
        if not inCC then return end

        local actionType, id, subType = GetActionInfo(btn.action)
        if actionType == "spell" or actionType == "macro" and subType ~= "item" then
            local cd = C_Spell.GetSpellCooldownDuration(id)
            if cd then
                btn.cooldown:SetCooldownFromDurationObject(cd)
            end
        end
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
        MainActionBar and MainActionBar.EndCaps and MainActionBar.EndCaps.LeftEndCap,
        MainActionBar and MainActionBar.EndCaps and MainActionBar.EndCaps.RightEndCap,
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
        MultiCastActionBarFrame,
        PartyFrame,
        PetActionBar,
        PetFrame,
        PlayerCastingBarFrame,
        PlayerFrame,
        PossessActionBar,
        QueueStatusButton,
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
        EncounterTimeline,
        ExternalDefensivesFrame,
        CriticalEncounterWarnings,
        MediumEncounterWarnings,
        MinorEncounterWarnings,
        PlayerCastingBarFrame,
        PersonalResourceDisplayFrame,
        LossOfControlFrame,
        RaidWarningFrame,
        DamageMeter,
        SwingTimerMainHandFrame,
        SwingTimerOffHandFrame,
        SwingTimerRangedFrame,
    }

    for _, frame in pairs(frames) do
        if frame and frame.Selection then
            frame.Selection:SetAlpha(alpha)
        end
    end
end

local function RoundToStep(value, step)
    return math.floor((value / step) + 0.5) * step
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


local LSM = LibStub("LibSharedMedia-3.0")

local texture = "Interface\\Addons\\BetterBlizzPlates\\media\\barTextures\\DragonflightTextureHD"
local manaTexture = "Interface\\AddOns\\BetterBlizzFrames\\media\\barTextures\\BlizzardRetailBarCrop2"
BBF.manaTexture = manaTexture
local altManaTexture = manaTexture
BBF.altManaTexture = altManaTexture
local raidHpTexture = "Interface\\Addons\\BetterBlizzPlates\\media\\barTextures\\DragonflightTextureHD"
local raidManaTexture = "Interface\\Addons\\BetterBlizzPlates\\media\\barTextures\\DragonflightTextureHD"
local castbarTexture = 137012
local nameBgTexture = 137017

local manaTextureUnits = {}

local function BigHealthbarTextureDefault()
    local db = BetterBlizzFramesDB
    return BBF.BigHealthbarsOn() and not db.classicFrames
end

local function RetailTextureDefault(frameKey)
    if not BBF.RetailTexturesOn then return false end
    if frameKey == "tot" then
        return BBF.RetailTexturesOn("target") or BBF.RetailTexturesOn("focus")
    end
    return BBF.RetailTexturesOn(frameKey)
end

local function PixelBorderManaDefault()
    local db = BetterBlizzFramesDB
    return db.noPortraitPixelBorder and not db.classicFrames
end

local function NoPortraitTextureDefault(frameKey)
    local db = BetterBlizzFramesDB
    if db.classicFrames then return false end
    if not frameKey or frameKey == "party" then
        return BBF.HasNoPortrait("party") and true or false
    end
    if not db.noPortraitModes or not BBF.HasNoPortrait then return false end
    if frameKey == "tot" then
        return BBF.HasNoPortrait("target") or BBF.HasNoPortrait("focus")
    end
    return BBF.HasNoPortrait(frameKey)
end


local bigHealthbarKeys = {
    player = "bigHealthbarPlayer",
    target = "bigHealthbarTarget",
    focus = "bigHealthbarFocus",
    tot = "bigHealthbarToT",
    party = "bigHealthbarParty",
}

function BBF.UnitFrameColoringOn()
    local db = BetterBlizzFramesDB
    return db.classColorFrames or (db.customHealthbarColors and db.customColorsUnitFrames) or false
end

local function HealthColorsOn()
    local db = BetterBlizzFramesDB
    return (BBF.UnitFrameColoringOn() or db.colorPetAfterOwner or (db.rpNamesHealthbarColor and TRP3_API)) and true or false
end

local function HealthTextureNames()
    local db = BetterBlizzFramesDB
    if db.changeUnitFrameHealthbarTexture then
        local name = db.unitFrameHealthbarTexture or "Blizzard DF"
        local green = name .. " Green"
        return name, BBF.internalStatusbars[green] and green
    end
    if RetailTextureDefault() then
        return "Blizzard Retail Bar Crop", "Blizzard Retail Bar Crop Green"
    end
    return "Blizzard Forever Bar", "Blizzard Forever Bar Green"
end

function BBF.UnitFrameTextureOnFor(frameKey)
    local db = BetterBlizzFramesDB
    if db.changeUnitFrameHealthbarTexture or db.classicFrames or HealthColorsOn() then return true end
    local key = bigHealthbarKeys[frameKey]
    if BigHealthbarTextureDefault() and key and db[key] then return true end
    if frameKey == "pet" and BBF.PetBigMode and BBF.PetBigMode() then return true end
    return NoPortraitTextureDefault(frameKey) or RetailTextureDefault(frameKey)
end

function BBF.UnitFrameTextureOn(kind)
    local db = BetterBlizzFramesDB
    if kind == "health" then
        return db.changeUnitFrameHealthbarTexture or db.classicFrames or HealthColorsOn() or BigHealthbarTextureDefault() or NoPortraitTextureDefault() or RetailTextureDefault()
    end
    return db.changeUnitFrameManabarTexture or PixelBorderManaDefault()
end

function BBF.AltManaTextureOn()
    return BetterBlizzFramesDB.changeAltManaBarTexture or BBF.UnitFrameTextureOn("mana")
end

local function ManaTextureFor(bar)
    return bar == AlternatePowerBar and altManaTexture or manaTexture
end

function BBF.UnitFrameTextureName(kind)
    local db = BetterBlizzFramesDB
    if kind == "health" then
        local normal, green = HealthTextureNames()
        return (BBF.UnitFrameColoringOn() or not green) and normal or green
    end
    if db.changeUnitFrameManabarTexture then
        return db.unitFrameManabarTexture or "Blizzard DF"
    end
    if PixelBorderManaDefault() then
        return "Blizzard Forever Bar"
    end
    return "Blizzard"
end

function BBF.UnitFrameTextureIsGreen()
    local name = BBF.UnitFrameTextureName("health")
    return BBF.UnitFrameTextureOn("health") and BBF.internalStatusbars[name] ~= nil
end

function BBF.HealthTextureBaseName()
    return (HealthTextureNames())
end

BBF.NAME_BG_FOREVER = "bbfForever"
BBF.NAME_BG_CLASSIC = "bbfClassic"

function BBF.NameBgStyle(unit)
    local db = BetterBlizzFramesDB
    if not db.changeUnitFrameNameBgTexture then return end
    if BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit) then return end
    local value = db.unitFrameNameBgTexture
    if value == BBF.NAME_BG_FOREVER then return "retail" end
    if value == BBF.NAME_BG_CLASSIC then return "classic" end
    return "custom"
end

function BBF.NameBgCustomTexture()
    return nameBgTexture
end

local nameBgClassColorKeys = {
    player = "playerReputationClassColor",
    target = "classColorTargetReputationTexture",
    focus = "classColorFocusReputationTexture",
}

function BBF.NameBgDesaturated(unit)
    return BBF.NameBgStyle(unit) == "retail" or (BetterBlizzFramesDB[nameBgClassColorKeys[unit]] and true or false)
end

function BBF.NameBgAlpha(unit)
    local db = BetterBlizzFramesDB
    if db.unitFrameNameBgAlphaOverride and BBF.NameBgStyle(unit) then
        return db.unitFrameNameBgAlpha or 1
    end
    return 1
end

function BBF.ApplyNameBgAlpha(rep, unit)
    if not rep then return end
    if not rep.bbfNameBgAlphaHooked then
        rep.bbfNameBgAlphaHooked = true
        hooksecurefunc(rep, "SetVertexColor", function(self)
            if BetterBlizzFramesDB.unitFrameNameBgAlphaOverride then
                BBF.ApplyNameBgAlpha(self, unit)
            end
        end)
    end
    if rep.bbfBigHidden then return end
    rep:SetAlpha(BBF.NameBgAlpha(unit))
end

function BBF.UpdateNameBgAlpha()
    BBF.ApplyNameBgAlpha(PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ReputationColor, "player")
    BBF.ApplyNameBgAlpha(TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor, "target")
    if FocusFrame then
        BBF.ApplyNameBgAlpha(FocusFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor, "focus")
    end
end

local function ShowHealthTexture(bar, tex)
    if bar.bbfTexShown == tex then return end
    bar.bbfTexShown = tex
    bar.bbfGreenTexture = tex == bar.bbfTexGreen or nil
    bar:SetStatusBarTexture(tex)
end

function BBF.ShowHealthGreen(bar)
    bar.bbfShowsGreen = true
    local green = bar.bbfTexGreen
    if green then
        ShowHealthTexture(bar, green)
    elseif bar.bbfTexNormal then
        bar:SetStatusBarDesaturated(true)
        bar:SetStatusBarColor(0, 1, 0, 1)
        return true, 0, 1, 0, 1
    end
    bar:SetStatusBarDesaturated(false)
    bar:SetStatusBarColor(1, 1, 1, 1)
    return false, 1, 1, 1, 1
end

function BBF.ShowHealthColor(bar, r, g, b, a)
    bar.bbfShowsGreen = false
    if bar.bbfTexNormal then
        ShowHealthTexture(bar, bar.bbfTexNormal)
    end
    a = a or 1
    bar:SetStatusBarDesaturated(true)
    bar:SetStatusBarColor(r, g, b, a)
    return true, r, g, b, a
end

local healthTexNormal, healthTexGreen

function BBF.UpdateCustomTextures()
    local db = BetterBlizzFramesDB
    local normalName, greenName = HealthTextureNames()
    healthTexNormal = BBF.FetchStatusbar(normalName)
    healthTexGreen = greenName and BBF.FetchStatusbar(greenName)
    BBF.healthTextureName = BBF.UnitFrameTextureName("health")
    texture = BBF.FetchStatusbar(BBF.healthTextureName)
    manaTexture = BBF.FetchStatusbar(BBF.UnitFrameTextureName("mana"))
    BBF.manaTexture = manaTexture
    altManaTexture = db.changeAltManaBarTexture and BBF.FetchStatusbar(db.altManaBarTexture) or manaTexture
    BBF.altManaTexture = altManaTexture
    raidHpTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.raidFrameHealthbarTexture)
    raidManaTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.raidFrameManabarTexture)
    castbarTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.unitFrameCastbarTexture)
    if db.unitFrameCastbarNonInterruptibleTexture == nil then
        db.unitFrameCastbarNonInterruptibleTexture = db.unitFrameCastbarTexture
    end
    nameBgTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.unitFrameNameBgTexture)
    BBF.customTexturesReady = true
    BBF.RefreshToT()

    BBF.HookTextures()
    if PlayerFrame.AltManaBarBBF then
        BBF.UpdateAltManaBarLook()
    end
    if BBF.FixForeverTextureMasks then
        BBF.FixForeverTextureMasks()
    end
end

local LocalPowerBarColor = {}
for k, v in pairs(PowerBarColor) do
    if type(v) == "table" then
        LocalPowerBarColor[k] = { r = v.r, g = v.g, b = v.b }
    else
        LocalPowerBarColor[k] = v
    end
end
BBF.LocalPowerBarColor = LocalPowerBarColor

local fancyManas = {
    ["INSANITY"] = true,
    ["MAELSTROM"] = true,
    ["FURY"] = true,
    ["LUNAR_POWER"] = true,
    ["SOUL_FRAGMENTS"] = true, -- alt mana, powerName (as opposed to powerType)
    ["STAGGER"] = true, -- alt mana, powerName (as opposed to powerType)
}
BBF.fancyManas = fancyManas

local function ApplyToTManaTexture(manabar, frame, useCustomColors, keepFancy)
    if BBF.ToTChanged(frame, "manaTexture") then
        local _, powerToken = UnitPowerType(manabar.unit)
        if keepFancy and powerToken and fancyManas[powerToken] then
            manabar.bbfToTManaSkip = true
        else
            manabar.bbfToTManaSkip = nil
            local r, g, b
            if useCustomColors then
                r, g, b = BBF.GetCustomPowerColor(powerToken)
            end
            if not r then
                r, g, b = BBF.GetDefaultPowerColor(powerToken, manabar)
            end
            manabar.bbfToTManaR, manabar.bbfToTManaG, manabar.bbfToTManaB = r, g, b
        end
    end
    if manabar.bbfToTManaSkip then return end
    manabar:SetStatusBarTexture(manaTexture)
    local r = manabar.bbfToTManaR
    if r then
        manabar:SetStatusBarColor(r, manabar.bbfToTManaG, manabar.bbfToTManaB)
    end
end

local function ApplyTextureChange(type, statusBar, parent, classic, party, altBar)
    if not statusBar.GetStatusBarTexture then
        statusBar:SetTexture(texture)
        return
    end

    local originalTexture = statusBar:GetStatusBarTexture()
    local originalLayer, subLayer = originalTexture:GetDrawLayer()
    local keepFancyManas = BetterBlizzFramesDB.changeUnitFrameManaBarTextureKeepFancy and (type == "mana" and ((statusBar.powerToken and fancyManas[statusBar.powerToken]) or (statusBar.powerName and fancyManas[statusBar.powerName])))
    local playerHp = statusBar == PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar
    if type == "health" then
        statusBar.bbfTexNormal, statusBar.bbfTexGreen = healthTexNormal, healthTexGreen
        if statusBar.bbfShowsGreen == nil then
            statusBar.bbfTexShown = texture
        else
            statusBar.bbfTexShown = statusBar.bbfShowsGreen and healthTexGreen or healthTexNormal
        end
    end

    if not keepFancyManas then
        if (parent and parent:GetName() == "PetFrame") then -- causes weird issues if not delayed
            C_Timer.After(0.1, function()
                statusBar:SetStatusBarTexture((type == "health" and (statusBar.bbfTexShown or texture)) or ManaTextureFor(statusBar))
            end)
        else
            statusBar:SetStatusBarTexture((type == "health" and statusBar.bbfTexShown) or ManaTextureFor(statusBar))
        end
    else
        statusBar.keepFancyManas = BetterBlizzFramesDB.changeUnitFrameManaBarTextureKeepFancy
    end
    if type == "health" then
        statusBar.bbfGreenTexture = statusBar.bbfTexShown == healthTexGreen or nil
        if statusBar.bbfShowsGreen then
            BBF.ShowHealthGreen(statusBar)
        end
    end

    if playerHp then
        PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.PlayerFrameHealthBarAnimatedLoss:SetStatusBarTexture(texture)
        local lossTex = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.PlayerFrameHealthBarAnimatedLoss:GetStatusBarTexture()
        lossTex:SetDrawLayer(originalLayer, 0)
    end
    if type == "health" then
        BBF.SetHealSegmentFills(statusBar, texture)
    end

    if playerHp then
        PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar.TotalAbsorbBar.TiledFillOverlay:SetDrawLayer("OVERLAY", (subLayer + 3))
        PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar.OverAbsorbGlow:SetDrawLayer("OVERLAY", (subLayer + 3))
    end

    if parent and type == "health" then
        if not parent.hookedHealthBarsTexture then
            local updateFunc = party and "ToPlayerArt" or "Update"
            local function reapply()
                if parent.unit == "pet" then return end
                statusBar:SetStatusBarTexture(statusBar.bbfTexShown or texture)
                originalTexture:SetDrawLayer(originalLayer)
            end
            hooksecurefunc(parent, updateFunc, reapply)
            if (parent == TargetFrame or parent == FocusFrame) and parent.UpdateHealthBarVisuals then
                hooksecurefunc(parent, "UpdateHealthBarVisuals", reapply)
            end
            parent.hookedHealthBarsTexture = true
        end
    elseif type == "mana" then
        local function SetUnitPowerColor(manabar, unit)
            local _, powerToken = UnitPowerType(unit)

            local r, g, b
            if BetterBlizzFramesDB.customHealthbarColors and BetterBlizzFramesDB.customPowerColors and BetterBlizzFramesDB.customColorsUnitFrames then
                r, g, b = BBF.GetCustomPowerColor(powerToken)
            end

            if not r then
                r, g, b = BBF.GetDefaultPowerColor(powerToken, manabar)
            end

            if r then
                manabar:SetStatusBarColor(r, g, b)
            end
        end
        if not keepFancyManas then
            if statusBar.unit then
                SetUnitPowerColor(statusBar, statusBar.unit)
            else
                statusBar:SetStatusBarColor(0, 0, 1)
            end
        end

        if classic and not statusBar.bbfTextureHook then
            statusBar:SetStatusBarTexture(ManaTextureFor(statusBar))
            hooksecurefunc(statusBar, "SetStatusBarTexture", function(self)
                if self.changing then return end
                self.changing = true
                self:SetStatusBarTexture(ManaTextureFor(self))
                self.changing = false
            end)
            statusBar.bbfTextureHook = true
        end

        if altBar and not statusBar.bbfTextureColorHook then
            local useCustomColors = BetterBlizzFramesDB.customHealthbarColors and
                                   BetterBlizzFramesDB.customPowerColors and
                                   BetterBlizzFramesDB.customColorsUnitFrames
            local keepFancy = BetterBlizzFramesDB.changeUnitFrameManaBarTextureKeepFancy

            local hookFunc

            if useCustomColors then
                local GetCustomPowerColor = BBF.GetCustomPowerColor
                local GetDefaultPowerColor = BBF.GetDefaultPowerColor

                if keepFancy then

                    hookFunc = function(self)
                        local powerToken = self.powerToken or self.powerName
                        if powerToken then
                            if fancyManas[powerToken] then
                                local r, g, b = GetCustomPowerColor(powerToken)
                                if not r then
                                    r, g, b = GetDefaultPowerColor(powerToken, self)
                                end
                                self:SetStatusBarDesaturated(true)
                                self:SetStatusBarColor(r, g, b)
                            else
                                local r, g, b = GetCustomPowerColor(powerToken)
                                if not r then
                                    r, g, b = GetDefaultPowerColor(powerToken, self)
                                end
                                self:SetStatusBarTexture(ManaTextureFor(self))
                                self:SetStatusBarDesaturated(true)
                                self:SetStatusBarColor(r, g, b)
                            end
                        end
                    end
                else
                    hookFunc = function(self)
                        local powerToken = self.powerToken or self.powerName
                        if powerToken then
                            local r, g, b = GetCustomPowerColor(powerToken)
                            if not r then
                                r, g, b = GetDefaultPowerColor(powerToken, self)
                            end
                            self:SetStatusBarTexture(ManaTextureFor(self))
                            self:SetStatusBarDesaturated(true)
                            self:SetStatusBarColor(r, g, b)
                        end
                    end
                end
            else
                local GetDefaultPowerColor = BBF.GetDefaultPowerColor

                if keepFancy then
                    hookFunc = function(self)
                        local powerToken = self.powerToken or self.powerName
                        if not powerToken or not fancyManas[powerToken] then
                            self:SetStatusBarTexture(ManaTextureFor(self))
                        end
                        local r, g, b = GetDefaultPowerColor(powerToken, self)
                        self:SetStatusBarDesaturated(true)
                        self:SetStatusBarColor(r, g, b)
                    end
                else
                    hookFunc = function(self)
                        local powerToken = self.powerToken or self.powerName
                        self:SetStatusBarTexture(ManaTextureFor(self))
                        local r, g, b = GetDefaultPowerColor(powerToken, self)
                        self:SetStatusBarDesaturated(true)
                        self:SetStatusBarColor(r, g, b)
                    end
                end
            end

            if statusBar == DemonHunterSoulFragmentsBar then
                local dhFunc

                if useCustomColors then
                    dhFunc = function(self)
                        if self.bbfUpdating then return end
                        self.bbfUpdating = true

                        local powerToken = "SOUL_FRAGMENTS"
                        local r, g, b = BBF.GetCustomPowerColor(powerToken)
                        if not r then
                            r, g, b = BBF.GetDefaultPowerColor(powerToken, self)
                        end

                        self:SetStatusBarTexture(manaTexture)
                        self:SetStatusBarDesaturated(true)
                        self:SetStatusBarColor(r, g, b)

                        if self.Glow then
                            self.Glow:SetTexture(manaTexture)
                            self.Glow:SetVertexColor(r, g, b)
                        end

                        if self.Ready then
                            self.Ready:SetTexture(manaTexture)
                            self.Ready:SetVertexColor(r, g, b)
                        end

                        if self.Deplete then
                            self.Deplete:SetTexture(manaTexture)
                            self.Deplete:SetVertexColor(r, g, b)
                        end

                        if self.CollapsingStarDepleteFin then
                            self.CollapsingStarDepleteFin:SetTexture(manaTexture)
                            self.CollapsingStarDepleteFin:SetVertexColor(r, g, b)
                        end

                        self.bbfUpdating = false
                    end
                else
                    dhFunc = function(self)
                        if self.bbfUpdating then return end
                        self.bbfUpdating = true

                        local r, g, b = BBF.GetDefaultPowerColor("SOUL_FRAGMENTS", self)

                        self:SetStatusBarTexture(manaTexture)
                        self:SetStatusBarDesaturated(true)
                        self:SetStatusBarColor(r, g, b)

                        if self.Glow then
                            self.Glow:SetTexture(manaTexture)
                            self.Glow:SetVertexColor(r, g, b)
                        end

                        if self.Ready then
                            self.Ready:SetTexture(manaTexture)
                            self.Ready:SetVertexColor(r, g, b)
                        end

                        if self.Deplete then
                            self.Deplete:SetTexture(manaTexture)
                            self.Deplete:SetVertexColor(r, g, b)
                        end

                        if self.CollapsingStarDepleteFin then
                            self.CollapsingStarDepleteFin:SetTexture(manaTexture)
                            self.CollapsingStarDepleteFin:SetVertexColor(r, g, b)
                        end

                        self.bbfUpdating = false
                    end
                end

                hooksecurefunc(statusBar, "UpdateArt", dhFunc)

                dhFunc(statusBar)
            end

            hooksecurefunc(statusBar, "EvaluateUnit", hookFunc)
            hookFunc(statusBar)
            statusBar.bbfTextureColorHook = true
        end

        if not BBF.hookedManaBarsTexture and BBF.UnitFrameTextureOn("mana") then

            local useCustomColors = BetterBlizzFramesDB.customHealthbarColors and
                                   BetterBlizzFramesDB.customPowerColors and
                                   BetterBlizzFramesDB.customColorsUnitFrames
            local keepFancy = BetterBlizzFramesDB.changeUnitFrameManaBarTextureKeepFancy

            local manaBarHookFunc

            if useCustomColors then
                local GetCustomPowerColor = BBF.GetCustomPowerColor
                local GetDefaultPowerColor = BBF.GetDefaultPowerColor

                if keepFancy then
                    manaBarHookFunc = function(manabar)
                        local _, powerToken = UnitPowerType(manabar.unit)
                        if powerToken and fancyManas[powerToken] then return end

                        manabar:SetStatusBarTexture(manaTexture)

                        local r, g, b = GetCustomPowerColor(powerToken)
                        if not r then
                            r, g, b = GetDefaultPowerColor(powerToken, manabar)
                        end

                        if r then
                            manabar:SetStatusBarColor(r, g, b)
                        end
                    end
                else

                    manaBarHookFunc = function(manabar)
                        manabar:SetStatusBarTexture(manaTexture)
                        local _, powerToken = UnitPowerType(manabar.unit)
                        local r, g, b = GetCustomPowerColor(powerToken)
                        if not r then
                            r, g, b = GetDefaultPowerColor(powerToken, manabar)
                        end

                        if r then
                            manabar:SetStatusBarColor(r, g, b)
                        end
                    end
                end
            else
                local GetDefaultPowerColor = BBF.GetDefaultPowerColor

                if keepFancy then
                    manaBarHookFunc = function(manabar)
                        local _, powerToken = UnitPowerType(manabar.unit)
                        if powerToken and fancyManas[powerToken] then return end

                        manabar:SetStatusBarTexture(manaTexture)

                        local r, g, b = GetDefaultPowerColor(powerToken, manabar)
                        if r then
                            manabar:SetStatusBarColor(r, g, b)
                        end
                    end
                else
                    manaBarHookFunc = function(manabar)
                        manabar:SetStatusBarTexture(manaTexture)
                        local _, powerToken = UnitPowerType(manabar.unit)
                        local r, g, b = GetDefaultPowerColor(powerToken, manabar)
                        if r then
                            manabar:SetStatusBarColor(r, g, b)
                        end
                    end
                end
            end

            local ApplyManaTexture = manaBarHookFunc
            manaBarHookFunc = function(manabar)
                local frame = manabar.unitFrame
                if BBF.ToTUnit(frame) then
                    ApplyToTManaTexture(manabar, frame, useCustomColors, keepFancy)
                else
                    ApplyManaTexture(manabar)
                end
            end
            hooksecurefunc("UnitFrameManaBar_UpdateType", manaBarHookFunc)
            BBF.hookedManaBarsTexture = true
        end
    end
end

BBF.ApplyTextureChange = ApplyTextureChange

function BBF.HookUnitFrameTextures()
    local db = BetterBlizzFramesDB
    local classicFramesLoaded = C_AddOns.IsAddOnLoaded("ClassicFrames")
    local healthTextureOn = BBF.UnitFrameTextureOn("health")
    local manaTextureOn = BBF.UnitFrameTextureOn("mana")

    if healthTextureOn then
        BBF.CheckSweepyBoopClassColorConflict()
    end

    if classicFramesLoaded then
        if db.changeUnitFrameHealthbarTexture then
            ApplyTextureChange("health", CfPlayerFrame.HealthBar)
            ApplyTextureChange("health", CfTargetFrame.HealthBar, TargetFrame)
            ApplyTextureChange("health", TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor, TargetFrame)
            ApplyTextureChange("health", FocusFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor, FocusFrame)
            ApplyTextureChange("health", CfFocusFrame.HealthBar, FocusFrame)
            if PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ReputationColor then
                ApplyTextureChange("health", PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ReputationColor)
            end

            ApplyTextureChange("health", TargetFrame.totFrame.HealthBar, TargetFrameToT)
            ApplyTextureChange("health", FocusFrame.totFrame.HealthBar, FocusFrameToT)
        end

        if db.changeUnitFrameManabarTexture then
            ApplyTextureChange("mana", CfPlayerFrame.ManaBar)
            ApplyTextureChange("mana", CfTargetFrame.ManaBar, nil, true)
            ApplyTextureChange("mana", CfFocusFrame.ManaBar, nil, true)
        end

        if not db.classColorFrames then
            local healthbars = {
                CfPlayerFrame.HealthBar,
                CfTargetFrame.HealthBar,
                CfFocusFrame.HealthBar
            }

            for _, healthbar in ipairs(healthbars) do
                healthbar:SetStatusBarColor(0,1,0)
            end
        end
    else
        if healthTextureOn then
            local on = BBF.UnitFrameTextureOnFor
            if on("player") then
                ApplyTextureChange("health", PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar)
            end
            if on("pet") then
                ApplyTextureChange("health", PetFrame.healthbar, PetFrame)
            end
            if on("target") then
                ApplyTextureChange("health", TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar, TargetFrame)
            end
            if on("focus") then
                ApplyTextureChange("health", FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar, FocusFrame)
            end
            if on("tot") then
                ApplyTextureChange("health", TargetFrame.totFrame.HealthBar)
                ApplyTextureChange("health", FocusFrame.totFrame.HealthBar)
            end

            if on("party") and not EditModeManagerFrame:UseRaidStylePartyFrames() then
                for i = 1, 4 do
                    local frame = PartyFrame["MemberFrame"..i]
                    ApplyTextureChange("health", frame.HealthBarContainer.HealthBar, frame, nil, true)
                end
            end

        end

        if manaTextureOn then
            manaTextureUnits["player"] = true
            manaTextureUnits["target"] = true
            manaTextureUnits["focus"] = true
            manaTextureUnits["pet"] = true

            ApplyTextureChange("mana", PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar)
            local class = UnitClassBase("player")
            if class == "MONK" and MonkStaggerBar then
                ApplyTextureChange("mana", MonkStaggerBar, nil, nil, nil, true)
            elseif class == "EVOKER" and EvokerEbonMightBar then
                ApplyTextureChange("mana", EvokerEbonMightBar, nil, nil, nil, true)
            elseif class == "DEMONHUNTER" and DemonHunterSoulFragmentsBar then
                ApplyTextureChange("mana", DemonHunterSoulFragmentsBar, nil, nil, nil, true)
            end
            ApplyTextureChange("mana", PetFrame.manabar)
            ApplyTextureChange("mana", TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar)
            ApplyTextureChange("mana", FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar)

            manaTextureUnits["targettarget"] = true
            manaTextureUnits["focustarget"] = true
            ApplyTextureChange("mana", TargetFrame.totFrame.ManaBar)
            ApplyTextureChange("mana", FocusFrame.totFrame.ManaBar)

            if not EditModeManagerFrame:UseRaidStylePartyFrames() then
                for i = 1, 4 do
                    local unit = "party"..i
                    manaTextureUnits[unit] = true

                    local frame = PartyFrame["MemberFrame"..i]
                    ApplyTextureChange("mana", frame.ManaBar)
                end
            end
        end

        if BBF.AltManaTextureOn() then
            ApplyTextureChange("mana", AlternatePowerBar, nil, nil, nil, true)
        end

        if db.changeUnitFrameCastbarTexture and not BBF.castbarTexturesHooked then
            local function ApplyCastbarTexture(statusBar)
                local originalTexture = statusBar:GetStatusBarTexture()
                --local originalLayer = originalTexture:GetDrawLayer()
                statusBar:SetStatusBarTexture(castbarTexture)
                originalTexture:SetDrawLayer("ARTWORK", 0)

                local castTexture = statusBar:GetStatusBarTexture()
                if not db.castbarPixelBorder then
                    statusBar.MaskTexture = statusBar:CreateMaskTexture()
                    statusBar.MaskTexture:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\RetailCastMask.png",
                        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                    statusBar.MaskTexture:SetPoint("TOPLEFT", statusBar, "TOPLEFT", -1, 0)
                    statusBar.MaskTexture:SetPoint("BOTTOMRIGHT", statusBar, "BOTTOMRIGHT", 1, 0)
                    statusBar.MaskTexture:Show()
                    castTexture:AddMaskTexture(statusBar.MaskTexture)
                end

                local bg = statusBar.Background
                bg:ClearAllPoints()
                bg:SetPoint("TOPLEFT", bg:GetParent(), "TOPLEFT", -1, 1)
                bg:SetPoint("BOTTOMRIGHT", bg:GetParent(), "BOTTOMRIGHT", 1, -1)

                if not BBF.RecolorCastbarHooked then
                    local green = CreateColor(0, 1, 0, 1)
                    local yellow = CreateColor(1, 0.7, 0, 1)
                    local unInt = CreateColor(0.7, 0.7, 0.7, 1)
                    statusBar:HookScript("OnEvent", function(self)
                        self:SetStatusBarTexture(castbarTexture)
                        local notInterruptible
                        local sbTex = self:GetStatusBarTexture()
                        local unit = statusBar.unit
                        if unit and ((self.casting and select(6, UnitCastingInfo(unit))) or (self.channeling and select(6, UnitChannelInfo(unit)))) then
                            self:SetStatusBarColor(0.35, 0.65, 1)
                        elseif self.channeling then
                            notInterruptible = statusBar.unit and select(7, UnitChannelInfo(statusBar.unit))
                            if notInterruptible ~= nil then
                                sbTex:SetVertexColorFromBoolean(
                                    notInterruptible,
                                    unInt,
                                    green
                                )
                            else
                                self:SetStatusBarColor(0, 1, 0)
                            end
                        else
                            notInterruptible = statusBar.unit and select(8, UnitCastingInfo(statusBar.unit))
                            if notInterruptible ~= nil then
                                sbTex:SetVertexColorFromBoolean(
                                    notInterruptible,
                                    unInt,
                                    yellow
                                )
                            else
                                self:SetStatusBarColor(1, 0.7, 0)
                            end
                        end
                        -- if self.barType == "uninterruptable" then
                        --     self:SetStatusBarColor(0.7, 0.7, 0.7)
                        -- elseif self.barType == "channel" then
                        --     self:SetStatusBarColor(0, 1, 0)
                        -- elseif self.barType == "interrupted" then
                        --     self:SetStatusBarColor(1, 0, 0)
                        -- else
                        --     self:SetStatusBarColor(1, 0.7, 0)
                        -- end
                        BBF.UpdateNonInterruptibleTexture(self)
                    end)
                else
                    statusBar:HookScript("OnEvent", function(self)
                        self:SetStatusBarTexture(castbarTexture)
                        BBF.UpdateNonInterruptibleTexture(self)
                    end)
                end

                if statusBar.PlayFinishAnim then
                    hooksecurefunc(statusBar, "PlayFinishAnim", function(self)
                        self:SetStatusBarTexture(castbarTexture)
                    end)
                end

                statusBar.textureChangedNeedsColor = true
            end

            BBF.CastbarColorHooks()
            if not db.classicCastbarsPlayer then
                ApplyCastbarTexture(PlayerCastingBarFrame)
            end
            if not db.classicCastbars then
                ApplyCastbarTexture(TargetFrameSpellBar)
                ApplyCastbarTexture(FocusFrameSpellBar)
            end

            BBF.castbarTexturesHooked = true
            BBF.CustomCastbarColor = true
        end

        if not db.classColorFrames and not (db.customHealthbarColors and db.customColorsUnitFrames) then
            local healthbars = {
                PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBar,
                PetFrame.healthbar,
                TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar,
                FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar,
                TargetFrame.totFrame.HealthBar,
                FocusFrame.totFrame.HealthBar
            }

            local DefaultGreen = BBF.ShowHealthGreen

            for _, healthbar in ipairs(healthbars) do
                DefaultGreen(healthbar)
            end

            if not EditModeManagerFrame:UseRaidStylePartyFrames() then
                for i = 1, 4 do
                    local frame = PartyFrame["MemberFrame"..i]
                    DefaultGreen(frame.HealthBarContainer.HealthBar)
                end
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

function BBF.ApplyClassicFramesNameBg(rep, unit)
    if not rep then return end
    local style = BBF.NameBgStyle(unit)
    if style == "retail" then
        rep:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\barTextures\\BlizzardForeverBar")
        rep:SetTexCoord(0, 1, 0, 1)
    elseif style == "classic" then
        rep:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-LevelBackground")
        rep:SetTexCoord(unit == "player" and 1 or 0, unit == "player" and 0 or 1, 0, 1)
    elseif style == "custom" then
        rep:SetTexture(nameBgTexture)
        rep:SetTexCoord(0, 1, 0, 1)
    end
    rep:SetDesaturated(BBF.NameBgDesaturated(unit))
end

function BBF.HookTextures()
    local db = BetterBlizzFramesDB
    BBF.UpdateClassicCastbarTexture(castbarTexture, db.unitFrameCastbarNonInterruptibleTexture and LSM:Fetch(LSM.MediaType.STATUSBAR, db.unitFrameCastbarNonInterruptibleTexture))
    -- Hook UnitFrames
    -- BetterBlizzFramesDB.textureSwapUnitFrames
    if BBF.UnitFrameTextureOn("health") or BBF.AltManaTextureOn() or db.changeUnitFrameCastbarTexture then
        BBF.HookUnitFrameTextures()
    end
    if db.classicFrames and db.changeUnitFrameNameBgTexture then
        BBF.ApplyClassicFramesNameBg(PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ReputationColor, "player")
        BBF.ApplyClassicFramesNameBg(TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor, "target")
        BBF.ApplyClassicFramesNameBg(FocusFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor, "focus")
    elseif db.changeUnitFrameNameBgTexture and BBF.UpdateNameBgTextures then
        BBF.UpdateNameBgTextures()
        if db.playerReputationColor then
            BBF.PlayerReputationColor()
        end
    end
    BBF.UpdateNameBgAlpha()

    if db.changeRaidFrameHealthbarTexture or db.changeRaidFrameManabarTexture then
        if not BBF.HookRaidFrameTextures then
            BBF.OnCompactFrameSetup(SetRaidFrameTextures)
            BBF.HookRaidFrameTextures = true
        end
        BBF.ForEachCompactFrame(SetRaidFrameTextures)
    end

end


local function PlaceLevelText(levelText)
    local nudge = levelText.bbfLevelNudge
    if not nudge then return end
    if BetterBlizzFramesDB.classicFrames or BBF.HasNoPortrait(nudge.unit) then return end
    local text = levelText:GetText()
    local x = text and not issecretvalue(text) and tostring(text):sub(1, 1) == "1" and -0.5 or 0
    levelText:ClearAllPoints()
    levelText:SetPoint("CENTER", nudge.ring, "CENTER", x, -0.5)
end

local function NudgeLevelText(levelText, ring, unit)
    levelText.bbfLevelNudge = { ring = ring, unit = unit }
    if not levelText.bbfLevelNudgeHooked then
        levelText.bbfLevelNudgeHooked = true
        hooksecurefunc(levelText, "SetText", PlaceLevelText)
    end
    PlaceLevelText(levelText)
end

function BBF.PlacePartyPortraitMasks()
    if BBF.HasNoPortrait("party") then return end
    local x, y = 0, 0
    if BBF.RetailTexturesOn("party") then
        x, y = 2, -1
    end
    for i = 1, 4 do
        local member = PartyFrame["MemberFrame" .. i]
        member.PortraitMask:ClearAllPoints()
        member.PortraitMask:SetPoint("TOPLEFT", member.Portrait, "TOPLEFT", x, y)
        member.PortraitMask:SetPoint("BOTTOMRIGHT", member.Portrait, "BOTTOMRIGHT", x, y)
    end
end

function BBF.ForeverFixes()
    local db = BetterBlizzFramesDB
    TargetFrame.TargetFrameContent.TargetFrameContentContextual.PvpBackgroundIcon:SetDrawLayer("OVERLAY", 1)
    FocusFrame.TargetFrameContent.TargetFrameContentContextual.PvpBackgroundIcon:SetDrawLayer("OVERLAY", 1)
    PlayerLevelText:SetJustifyH("CENTER")
    TargetFrame.TargetFrameContent.TargetFrameContentMain.LevelText:SetJustifyH("CENTER")
    FocusFrame.TargetFrameContent.TargetFrameContentMain.LevelText:SetJustifyH("CENTER")
    if db.classicFrames or BBF.ClassicStyleAddon() then return end
    BBF.PlacePartyPortraitMasks()
    if not db.useMiniPlayerFrame and not BBF.HasNoPortrait("player") then
        local playerMain = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
        NudgeLevelText(PlayerLevelText, playerMain.LevelBackgroundCircle, "player")
        if not (BBF.ApplyTextArea and BBF.ApplyTextArea(PlayerFrame)) then
            local manaBar = playerMain.ManaBarArea.ManaBar
            manaBar.ManaBarText:ClearAllPoints()
            manaBar.ManaBarText:SetPoint("CENTER", manaBar, "CENTER", 0, -1)
            manaBar.LeftText:ClearAllPoints()
            manaBar.LeftText:SetPoint("LEFT", manaBar, "LEFT", 2, -1)
            manaBar.RightText:ClearAllPoints()
            manaBar.RightText:SetPoint("RIGHT", manaBar, "RIGHT", -2, -1)
        end
    end
    for frame, unit in pairs({ [TargetFrame] = "target", [FocusFrame] = "focus" }) do
        local miniFrame = (unit == "target" and db.useMiniTargetFrame) or (unit == "focus" and db.useMiniFocusFrame)
        if not miniFrame and not BBF.HasNoPortrait(unit) then
            local main = frame.TargetFrameContent.TargetFrameContentMain
            NudgeLevelText(main.LevelText, main.LevelBackgroundCircle, unit)
        end
        if not miniFrame and not BBF.HasNoPortrait(unit) and not (BBF.ApplyTextArea and BBF.ApplyTextArea(frame)) then
            local main = frame.TargetFrameContent.TargetFrameContentMain
            local hpContainer = main.HealthBarsContainer
            if hpContainer.LeftText:GetParent() == hpContainer then
                hpContainer.LeftText:ClearAllPoints()
                hpContainer.LeftText:SetPoint("LEFT", hpContainer, "LEFT", 3, 0)
                hpContainer.HealthBarText:ClearAllPoints()
                hpContainer.HealthBarText:SetPoint("CENTER", hpContainer, "CENTER", 1, 0)
            end
            local manaBar = main.ManaBar
            manaBar.ManaBarText:ClearAllPoints()
            manaBar.ManaBarText:SetPoint("CENTER", manaBar, "CENTER", 1.5, -0.5)
            manaBar.LeftText:ClearAllPoints()
            manaBar.LeftText:SetPoint("LEFT", manaBar, "LEFT", 7, -0.5)
            manaBar.RightText:ClearAllPoints()
            manaBar.RightText:SetPoint("RIGHT", manaBar, "RIGHT", -9, -0.5)
        end
    end
end

function BBF.UpdateTotTextureMasks()
    local db = BetterBlizzFramesDB
    if db.classicFrames or BBF.ClassicStyleAddon() then return end
    for frame, unit in pairs({ [TargetFrame] = "target", [FocusFrame] = "focus" }) do
        local totFrame = frame.totFrame
        local retail = BBF.RetailTexturesOn and BBF.RetailTexturesOn(unit)
        if not retail and BBF.ClassicToTNoMana and BBF.ClassicToTNoMana(unit) then
            local mask = totFrame.HealthBar.HealthBarMask
            mask:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Bar-Health-Mask")
            mask:SetSize(73, 42)
            mask:ClearAllPoints()
            mask:SetPoint("TOPLEFT", totFrame.HealthBar, "TOPLEFT", -1, 12)
        elseif not retail and not BBF.HasNoPortrait(unit) then
            if BBF.UnitFrameTextureOnFor("tot") and db.hideUnitFrameTotMana then
                BBF.SetTotNoManaMask(totFrame.HealthBar, BBF.TotBigMode(unit))
            elseif BBF.UnitFrameTextureOnFor("tot") then
                local mask = totFrame.HealthBar.HealthBarMask
                local bigMode = BBF.TotBigMode and BBF.TotBigMode(unit)
                mask:ClearAllPoints()
                if bigMode then
                    mask:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Bar-Health-Mask")
                    local reduced = bigMode == "reduced"
                    mask:SetSize(reduced and 73 or 73.5, reduced and 30 or 77)
                    mask:SetPoint("TOPLEFT", totFrame.HealthBar, "TOPLEFT", reduced and -1 or -1.5, reduced and 9 or 22.5)
                else
                    mask:SetAtlas("UI-HUD-UnitFrame-Party-PortraitOn-Bar-Health-Mask")
                    mask:SetSize(128, 16)
                    mask:SetPoint("TOPLEFT", totFrame.HealthBar, "TOPLEFT", -28, 3)
                end
            end
        end
    end
end

function BBF.FixForeverTextureMasks()
    if BetterBlizzFramesDB.classicFrames or BBF.ClassicStyleAddon() then return end
    BBF.UpdateTotTextureMasks()
end

function BBF.AddBackgroundTextureToUnitFrames(frame)
    if not frame then
        return
    end

    if frame.bbfBgTexture then
        frame.bbfBgTexture:Hide()
    end

    local enabled = BetterBlizzFramesDB.addUnitFrameBgTexture
    local healthColor = BetterBlizzFramesDB.unitFrameBgTextureColor or { 0, 0, 0, 0.7 }
    local manaColor = BetterBlizzFramesDB.unitFrameBgTextureManaColor or { 0, 0, 0, 0.7 }
    local bgTexture = BBF.LSM:Fetch(BBF.LSM.MediaType.STATUSBAR, BetterBlizzFramesDB.unitFrameBgTexture)

    local hpBar = frame.healthbar or frame.HealthBar or frame.healthBar
    local manaBar = frame.manabar or frame.ManaBar or frame.manaBar

    if hpBar and BBF.GetHealthbarMirror and BBF.GetHealthbarMirror(frame) then
        if hpBar.BBFBackground then
            hpBar.BBFBackground:Hide()
        end
        hpBar = BBF.HealthBar(frame)
    end

    local isAltBar = frame == AlternatePowerBar or frame == MonkStaggerBar or frame == EvokerEbonMightBar or frame == DemonHunterSoulFragmentsBar

    if not hpBar and not manaBar and not isAltBar then
        return
    end

    if not enabled then
        if hpBar and hpBar.BBFBackground then
            hpBar.BBFBackground:Hide()
        end
        if manaBar and manaBar.BBFBackground then
            manaBar.BBFBackground:Hide()
        end
        if isAltBar and frame.BBFBackground then
            frame.BBFBackground:Hide()
        end
        if hpBar and hpBar.pixelBorderBackground then
            hpBar.pixelBorderBackground:Show()
        end
        if manaBar and manaBar.pixelBorderBackground then
            manaBar.pixelBorderBackground:Show()
        end
        if isAltBar and frame.pixelBorderBackground then
            frame.pixelBorderBackground:Show()
        end
        if frame.noPortraitMode and frame.noPortraitMode.Background then
            frame.noPortraitMode.Background:Show()
        end
        return
    end

    if hpBar and hpBar.pixelBorderBackground then
        hpBar.pixelBorderBackground:Hide()
    end
    if manaBar and manaBar.pixelBorderBackground then
        manaBar.pixelBorderBackground:Hide()
    end
    if isAltBar and frame.pixelBorderBackground then
        frame.pixelBorderBackground:Hide()
    end
    if frame.noPortraitMode and frame.noPortraitMode.Background then
        frame.noPortraitMode.Background:Hide()
    end

    if hpBar then
        local bg = hpBar.BBFBackground
        if not bg then
            bg = (BBF.PlayerHealthBgParent(hpBar) or hpBar):CreateTexture(nil, "BACKGROUND", nil, -1)
            bg:SetAllPoints(hpBar)
            hpBar.BBFBackground = bg

            if hpBar.GetStatusBarTexture then
                local sbTex = hpBar:GetStatusBarTexture()
                if sbTex and sbTex.GetNumMaskTextures then
                    local numMasks = sbTex:GetNumMaskTextures()
                    for i = 1, numMasks do
                        local mask = sbTex:GetMaskTexture(i)
                        if mask then
                            bg:AddMaskTexture(mask)
                        end
                    end
                end
            end
        end

        bg:SetTexture(bgTexture)
        bg:SetVertexColor(unpack(healthColor))
        bg:Show()
    end

    if manaBar then
        local bg = manaBar.BBFBackground
        if not bg then
            bg = BBF.ManaBackgroundParent(frame, manaBar):CreateTexture(nil, "BACKGROUND", nil, -1)
            bg:SetAllPoints(manaBar)
            manaBar.BBFBackground = bg

            if manaBar.GetStatusBarTexture then
                local sbTex = manaBar:GetStatusBarTexture()
                if sbTex and sbTex.GetNumMaskTextures then
                    local numMasks = sbTex:GetNumMaskTextures()
                    for i = 1, numMasks do
                        local mask = sbTex:GetMaskTexture(i)
                        if mask then
                            bg:AddMaskTexture(BBF.ManaBackgroundMask(frame, manaBar, mask))
                        end
                    end
                end
            end
        end

        bg:SetTexture(bgTexture)
        bg:SetVertexColor(unpack(manaColor))
        bg:Show()
        BBF.UpdateManaBackground(manaBar)
    end

    -- Handle alternate power bars (use mana color)
    if isAltBar then
        local bg = frame.BBFBackground
        if not bg then
            bg = frame:CreateTexture(nil, "BACKGROUND", nil, -1)
            bg:SetAllPoints(frame)
            frame.BBFBackground = bg

            if frame.GetStatusBarTexture then
                local sbTex = frame:GetStatusBarTexture()
                if sbTex and sbTex.GetNumMaskTextures then
                    local numMasks = sbTex:GetNumMaskTextures()
                    for i = 1, numMasks do
                        local mask = sbTex:GetMaskTexture(i)
                        if mask then
                            bg:AddMaskTexture(mask)
                        end
                    end
                end
            end
        end

        bg:SetTexture(bgTexture)
        bg:SetVertexColor(unpack(manaColor))
        bg:Show()
    end
end

function BBF.UnitFrameBackgroundTexture()
    BBF.AddBackgroundTextureToUnitFrames(PlayerFrame)
    BBF.AddBackgroundTextureToUnitFrames(TargetFrame)
    BBF.AddBackgroundTextureToUnitFrames(FocusFrame)

    BBF.AddBackgroundTextureToUnitFrames(TargetFrameToT, true)
    BBF.AddBackgroundTextureToUnitFrames(FocusFrameToT, true)
    BBF.AddBackgroundTextureToUnitFrames(PetFrame, true)

    -- Add background to alternate power bars (use mana color)
    local class = UnitClassBase("player")
    if class == "MONK" and MonkStaggerBar then
        BBF.AddBackgroundTextureToUnitFrames(MonkStaggerBar)
    elseif class == "EVOKER" and EvokerEbonMightBar then
        BBF.AddBackgroundTextureToUnitFrames(EvokerEbonMightBar)
    elseif class == "DEMONHUNTER" and DemonHunterSoulFragmentsBar then
        BBF.AddBackgroundTextureToUnitFrames(DemonHunterSoulFragmentsBar)
    elseif AlternatePowerBar then
        BBF.AddBackgroundTextureToUnitFrames(AlternatePowerBar)
    end
end


local function TintMinimapRings(frame, default)
    for i = 1, frame:GetNumRegions() do
        local region = select(i, frame:GetRegions())
        if region and region:IsObjectType("Texture") and not region:IsForbidden() then
            local texture = region:GetTexture()
            if texture and string.find(tostring(texture), "136430", 1, true) then
                region:SetDesaturated(not default)
                if default then
                    region:SetVertexColor(1, 1, 1)
                else
                    region:SetVertexColor(1, 0.671, 0.349)
                end
            end
        end
    end
end

function BBF.TintForeverMinimap()
    local db = BetterBlizzFramesDB
    if db.SkipMinimapForeverTint then return end
    if db.darkModeUi and db.darkModeMinimap then return end
    if BBF.MinimapBronzeTintActive and BBF.MinimapBronzeTintActive() then return end
    if not Minimap or not MinimapCompassTexture then return end
    local default = db.classicMinimap
    local g, b = default and 1 or 0.90, default and 1 or 0.75
    MinimapCompassTexture:SetVertexColor(1, g, b)
    if MinimapCompassTextureUnderlay then
        MinimapCompassTextureUnderlay:SetVertexColor(1, g, b)
    end
    for i = 1, Minimap:GetNumChildren() do
        local child = select(i, Minimap:GetChildren())
        if child and not child:IsForbidden() then
            TintMinimapRings(child, default)
            for j = 1, child:GetNumChildren() do
                local nestedChild = select(j, child:GetChildren())
                if nestedChild and not nestedChild:IsForbidden() then
                    TintMinimapRings(nestedChild, default)
                end
            end
        end
    end
end

function BBF.HideTalkingHeads()
    if not BetterBlizzFramesDB.hideTalkingHeads then return end
    if BBF.hidingTalkingHeads then return end
    hooksecurefunc(TalkingHeadFrame, "PlayCurrent", function(self)
        self:Hide()
    end)
    BBF.hidingTalkingHeads = true
end

function BBF.GladTracker()
    do return end
    if not BetterBlizzFramesDB.gladWinTracker then return end
    if BBF.GladTrackerOn then return end
    BBF.GladTrackerOn = true

    local function SetupGladTracker()
        local function GetAchievementProgress(achievementID)
            local num = GetAchievementNumCriteria(achievementID)
            for i = 1, num do
                local _, _, _, qty, req = GetAchievementCriteriaInfo(achievementID, i)
                if req and req > 0 then
                    return qty or 0, req
                end
            end
            return 0, 0
        end

        -- map rows -> {id, name}
        local tracked = {
            [ConquestFrame.Arena3v3]         = { id = 62930, name = "Gladiator" },
            [ConquestFrame.RatedSoloShuffle] = { id = 62932, name = "Legend" },
            [ConquestFrame.RatedBGBlitz]     = { id = 62950, name = "Strategist" },
        }

        local function BuildTooltip(holder)
            GameTooltip:SetOwner(holder, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()

            local qty = holder._qty or 0
            local req = holder._req or 0

            if req > 0 and qty >= req then
                local playerName = UnitName("player")
                GameTooltip:AddLine(("%s %s!"):format(holder._name or "?", playerName), 1, 0.82, 0, true)
                GameTooltip:AddLine("Has a nice ring to it, doesn't it?", 1, 1, 1, true)
            else
                GameTooltip:AddLine(("%d/%d %s Wins"):format(qty, req, holder._name or "?"), 1, 0.82, 0, true)
            end

            GameTooltip:AddLine("|cff777777By BetterBlizzFrames|r", 1, 1, 1, true)
            GameTooltip:Show()
        end

        local function EnsureHolder(frame)
            if frame.bbfGladWinTracker then return frame.bbfGladWinTracker end
            local holder = CreateFrame("Button", nil, frame)
            holder:SetPoint("LEFT", frame.CurrentRating, "RIGHT", 8, 0)
            holder:SetAlpha(0.7)
            holder:EnableMouse(true)
            holder.text = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            holder.text:SetPoint("LEFT")
            holder:SetScript("OnEnter", function(self) BuildTooltip(self) end)
            holder:SetScript("OnLeave", function() GameTooltip:Hide() end)
            frame.bbfGladWinTracker = holder
            return holder
        end

        local function UpdateTrackedProgress()
            for frame, data in pairs(tracked) do
                if frame then
                    local holder = EnsureHolder(frame)
                    local qty, req = GetAchievementProgress(data.id)

                    if req > 0 and qty > 0 then
                        holder._qty, holder._req, holder._name = qty, req, data.name
                        holder.text:SetText(qty .. "/" .. req)
                        holder:SetSize(holder.text:GetStringWidth(), holder.text:GetStringHeight())
                        holder:Show()
                        if holder:IsMouseOver() then
                            BuildTooltip(holder)
                        end
                    else
                        holder.text:SetText("")
                        holder._qty, holder._req, holder._name = 0, req or 0, data.name
                        holder:SetSize(1, 1)
                        if holder:IsMouseOver() then GameTooltip:Hide() end
                        holder:Hide()
                    end
                end
            end
        end

        ConquestFrame:HookScript("OnShow", UpdateTrackedProgress)
        UpdateTrackedProgress()
    end

    if isAddonLoaded("Blizzard_PVPUI") and ConquestFrame then
        SetupGladTracker()
    else
        local loader = CreateFrame("Frame")
        loader:RegisterEvent("ADDON_LOADED")
        loader:SetScript("OnEvent", function(self, _, addon)
            if addon == "Blizzard_PVPUI" and ConquestFrame then
                self:UnregisterEvent("ADDON_LOADED")
                SetupGladTracker()
            end
        end)
    end
end


function BBF.FixStupidBlizzPTRShit()
    do return end
    if BBF.ocdFixActive then return end
    if InCombatLockdown() then return end
    BBF.ocdFixActive = true

    local function FixCastbarBackground(bg)
        bg:ClearAllPoints()
        bg:SetPoint("TOPLEFT", bg:GetParent(), "TOPLEFT", -1, 1)
        bg:SetPoint("BOTTOMRIGHT", bg:GetParent(), "BOTTOMRIGHT", 1, -1)
    end

    FixCastbarBackground(TargetFrameSpellBar.Background)
    FixCastbarBackground(FocusFrameSpellBar.Background)
    FixCastbarBackground(PlayerCastingBarFrame.Background)

    if not BetterBlizzFramesDB.darkModeUi and not BetterBlizzFramesDB.darkModeUiAura then
        if BuffFrame then
            for _, frame in pairs({_G.BuffFrame.AuraContainer:GetChildren()}) do
                if frame.Duration and frame.Icon then
                    frame.Duration:ClearAllPoints()
                    if BuffFrame.AuraContainer.addIconsToTop then
                        frame.Duration:SetPoint("BOTTOM", frame.Icon, "TOP", 0, 1.5)
                    else
                        frame.Duration:SetPoint("TOP", frame.Icon, "BOTTOM", 0, -1.5)
                    end
                    if not frame.Duration.bbfSetPointHook then
                        frame.Duration.bbfSetPointHook = true
                        hooksecurefunc(frame.Duration, "SetPoint", function(self)
                            if self.changingPoint then return end
                            self.changingPoint = true
                            self:ClearAllPoints()
                            if BuffFrame.AuraContainer.addIconsToTop then
                                self:SetPoint("BOTTOM", frame.Icon, "TOP", 0, 1.5)
                            else
                                self:SetPoint("TOP", frame.Icon, "BOTTOM", 0, -1.5)
                            end
                            self.changingPoint = false
                        end)
                    end
                end
            end
        end
    end

    if DebuffFrame then
        for _, frame in pairs({_G.DebuffFrame.AuraContainer:GetChildren()}) do
            if frame.Duration and frame.Icon then
                frame.Duration:ClearAllPoints()
                if DebuffFrame.AuraContainer.addIconsToTop then
                    frame.Duration:SetPoint("BOTTOM", frame.Icon, "TOP", 0, 2)
                else
                    frame.Duration:SetPoint("TOP", frame.Icon, "BOTTOM", 0, -2)
                end
                if not frame.Duration.bbfSetPointHook then
                    frame.Duration.bbfSetPointHook = true
                    hooksecurefunc(frame.Duration, "SetPoint", function(self)
                        if self.changingPoint then return end
                        self.changingPoint = true
                        self:ClearAllPoints()
                        if DebuffFrame.AuraContainer.addIconsToTop then
                            self:SetPoint("BOTTOM", frame.Icon, "TOP", 0, 2)
                        else
                            self:SetPoint("TOP", frame.Icon, "BOTTOM", 0, -2)
                        end
                        self.changingPoint = false
                    end)
                end
            end
        end
    end

    if BBF.ClassicStyleAddon() or BetterBlizzFramesDB.classicFrames or BBF.HasNoPortrait("player") then return end
    -- For god knows what reason PTR has a gap between Portrait and PlayerFrame. This fixes it + other gaps.
    --PlayerFrame.PlayerFrameContainer.PlayerPortrait:SetScale(1.02)
    PlayerFrame.PlayerFrameContainer.PlayerPortrait:SetSize(61,61)
    -- PlayerFrame.PlayerFrameContainer.PlayerPortrait:SetPoint("TOPLEFT", PlayerFrame.PlayerFrameContainer, "TOPLEFT", 22, -17)
    -- PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:SetScale(1.01)
    -- PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:SetSize(63,63)
    -- PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:SetPoint("TOPLEFT", PlayerFrame.PlayerFrameContainer, "TOPLEFT", 22, -16)

    -- local a, b, c, d, e = TargetFrame.totFrame.Portrait:GetPoint()
    -- TargetFrame.totFrame.Portrait:SetPoint(a, b, c, 6, -4)
    -- TargetFrame.TargetFrameContainer.Portrait:SetSize(57,57)

    -- local a, b, c, d, e = FocusFrame.totFrame.Portrait:GetPoint()
    -- FocusFrame.totFrame.Portrait:SetPoint(a, b, c, 6, -4)

    TargetFrame.totFrame.Portrait:SetSize(36,36)
    FocusFrame.totFrame.Portrait:SetSize(36,36)
    PlayerFrame.PlayerFrameContainer.PlayerPortraitMask:SetSize(61,60)
    TargetFrame.TargetFrameContainer.PortraitMask:ClearAllPoints()
    TargetFrame.TargetFrameContainer.PortraitMask:SetPoint("CENTER", TargetFrame.TargetFrameContainer.Portrait, "CENTER", 0, 0)
    TargetFrame.TargetFrameContainer.PortraitMask:SetSize(56,56)
    FocusFrame.TargetFrameContainer.PortraitMask:ClearAllPoints()
    FocusFrame.TargetFrameContainer.PortraitMask:SetPoint("CENTER", FocusFrame.TargetFrameContainer.Portrait, "CENTER", 0, 0)
    FocusFrame.TargetFrameContainer.PortraitMask:SetSize(56,56)

    for i = 1, 4 do
        local memberFrame = PartyFrame["MemberFrame" .. i]
        if memberFrame and memberFrame.Portrait then
            memberFrame.Portrait:SetHeight(38)
        end
    end
    BBF.PlacePartyPortraitMasks()

    --Omniauras mask
    if C_AddOns.IsAddOnLoaded("OmniAuras") then
        for _, child in ipairs({PlayerFrame.PlayerFrameContainer:GetChildren()}) do
            if child:IsObjectType("Button") then
                local mask = child.mask
                if mask and mask.SetTexture then
                    mask:SetAtlas("UI-HUD-UnitFrame-Player-Portrait-Mask")
                    child:ClearAllPoints()
                    child:SetPoint("TOPLEFT", PlayerFrame.PlayerFrameContainer.PlayerPortrait, "TOPLEFT", 0, 0)
                    child:SetPoint("BOTTOMRIGHT", PlayerFrame.PlayerFrameContainer.PlayerPortrait, "BOTTOMRIGHT", 1, -1)
                    break
                end
            end
        end
    end

    --BBF.ShiftNamesCuzOCD()

    local a, b, c, d, e = TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:GetPoint()
    TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:SetPoint(a, b, c, d, -24)
    if BBF.ApplyNameLayouts then
        BBF.ApplyNameLayouts()
    end
    --TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:SetHeight()
    TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:SetHeight(20)

    local a, b, c, d, e = FocusFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:GetPoint()
    FocusFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:SetPoint(a, b, c, d, -24)
    FocusFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:SetHeight(20)


    -- HealthBarColorActive
    --if not BetterBlizzFramesDB.playerFrameOCDTextureBypass then
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBarMask:SetHeight(33)
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.ManaBarMask:SetPoint("TOPLEFT", PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar, "TOPLEFT", -2, 3)
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.ManaBarMask:SetHeight(17)
        -- PlayerFrame.healthbar:SetHeight(21)
        -- PlayerFrame.manabar:SetSize(125,12)
        -- local p, r, rr, x, y = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.RightText:GetPoint()
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.RightText:SetPoint(p, r, rr, -3, 0)
        -- --local a, b, c, d, e = TargetFrame.TargetFrameContent.TargetFrameContentMain.Name:GetPoint()
        -- --TargetFrame.TargetFrameContent.TargetFrameContentMain.Name:ClearAllPoints()
        -- --TargetFrame.TargetFrameContent.TargetFrameContentMain.Name:SetPoint(a, b, c, d, 99)
        -- TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBarMask:SetWidth(129)
        if not BBF.HasNoPortrait("target") then
            TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar:SetSize(136, 10)
            TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.ManaBarMask:SetSize(258, 16)
            local point, relativeTo, relativePoint, xOffset, yOffset = TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar:GetPoint()
            TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar:SetPoint(point, relativeTo, relativePoint, 9, yOffset)
        end
        --local p, r, rr, x, y = TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.RightText:GetPoint()
        TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.RightText:SetPoint("RIGHT", TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar, "RIGHT", -14, 0)
        --local a, b, c, d, e = TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.LeftText:GetPoint()
        TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.LeftText:SetPoint("LEFT", TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar, "LEFT", 3, 0)
        FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBarMask:SetWidth(129)
        if not BBF.HasNoPortrait("focus") then
            FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar:SetSize(136, 10)
            FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.ManaBarMask:SetSize(258, 16)
            local point, relativeTo, relativePoint, xOffset, yOffset = FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar:GetPoint()
            FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar:SetPoint(point, relativeTo, relativePoint, 9, yOffset)
        end
        --local p, r, rr, x, y = FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.RightText:GetPoint()
        FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.RightText:SetPoint("RIGHT", FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar, "RIGHT", -14, 0)
        --local a, b, c, d, e = FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.LeftText:GetPoint()
        FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.LeftText:SetPoint("LEFT", FocusFrame.TargetFrameContent.TargetFrameContentMain.ManaBar, "LEFT", 3, 0)


        BBF.ocdTotAdjusted = true
        if not BetterBlizzFramesDB.hideUnitFrameTotMana then
            local a, b, c, d, e = TargetFrame.totFrame.HealthBar:GetPoint()
            TargetFrame.totFrame.HealthBar:SetPoint(a,b,c,-5,-5)
            TargetFrame.totFrame.HealthBar:SetSize(71, 13)
        end
        TargetFrame.totFrame.ManaBar:SetSize(76, 8)
        local a, b, c, d, e = TargetFrame.totFrame.ManaBar:GetPoint()
        TargetFrame.totFrame.ManaBar:SetPoint(a,b,c,-5,3)
        TargetFrame.totFrame.ManaBar.ManaBarMask:SetWidth(130)
        TargetFrame.totFrame.ManaBar.ManaBarMask:SetHeight(17)
        if not BetterBlizzFramesDB.hideUnitFrameTotMana then
            local a, b, c, d, e = FocusFrame.totFrame.HealthBar:GetPoint()
            FocusFrame.totFrame.HealthBar:SetPoint(a,b,c,-5,-5)
            FocusFrame.totFrame.HealthBar:SetSize(71, 13)
        end
        FocusFrame.totFrame.ManaBar:SetSize(77, 10)
        local a, b, c, d, e = FocusFrame.totFrame.ManaBar:GetPoint()
        FocusFrame.totFrame.ManaBar:SetPoint(a,b,c,-5,3)
        FocusFrame.totFrame.ManaBar.ManaBarMask:SetWidth(130)
        FocusFrame.totFrame.ManaBar.ManaBarMask:SetHeight(17)


        -- Textures to fill some gaps
        local v = (BBF.DarkModeUnitFramesOn() and BetterBlizzFramesDB.darkModeColor == 0 and 0.2) or 0.35
        PlayerFrame.ocdLine1 = PlayerFrame:CreateTexture(nil, "BACKGROUND")
        PlayerFrame.ocdLine1:SetColorTexture(v, v, v, 1)
        PlayerFrame.ocdLine1:SetPoint("TOPLEFT", PlayerFrame.healthbar, "BOTTOMLEFT", 0, 0)
        PlayerFrame.ocdLine1:SetPoint("BOTTOMRIGHT", PlayerFrame.manabar, "TOPRIGHT", -2, -1)

        PlayerFrame.ocdLine2 = PlayerFrame:CreateTexture(nil, "BACKGROUND")
        PlayerFrame.ocdLine2:SetColorTexture(v, v, v, 1)
        PlayerFrame.ocdLine2:SetPoint("TOPLEFT", PlayerFrame.manabar, "BOTTOMLEFT", 0, 0)
        PlayerFrame.ocdLine2:SetPoint("BOTTOMRIGHT", PlayerFrame.manabar, "BOTTOMRIGHT", -3.5, -1)

        PlayerFrame.ocdLine3 = PlayerFrame:CreateTexture(nil, "BACKGROUND")
        PlayerFrame.ocdLine3:SetColorTexture(v, v, v, 1)
        PlayerFrame.ocdLine3:SetPoint("BOTTOMLEFT", PlayerFrame.healthbar, "TOPLEFT", 0, 0)
        PlayerFrame.ocdLine3:SetPoint("BOTTOMRIGHT", PlayerFrame.manabar, "TOPRIGHT", -4, 0.5)



        -- local a,b,c,d,e = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.RightText:GetPoint()
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.RightText:ClearAllPoints()
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.RightText:SetPoint(a,b,c,d,e-0.2)

        -- local a,b,c,d,e = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.LeftText:GetPoint()
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.LeftText:ClearAllPoints()
        -- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar.LeftText:SetPoint(a,b,c,d,e-0.2)
    --end
end

function BBF.NormalizeGameMenu(enabled)
    if C_AddOns.IsAddOnLoaded("ClassicFrames") then return end
    GameMenuFrame:ClearAllPoints()
    GameMenuFrame:SetPoint("CENTER", UIParent, "CENTER", 0, enabled and 65 or 0)
    GameMenuFrame:SetScale(enabled and 0.75 or 1)
end

function BBF.MoveableFPSCounter(reset, font)
    if not BetterBlizzFramesDB.moveableFPSCounter then return end
    if reset then
        BetterBlizzFramesDB.fpsFramePos = nil
        FramerateFrame:UpdatePosition()
    end
    if font then
        local f,s,o = FramerateFrame.Label:GetFont()
        local newOutline
        if o ~= "OUTLINE" then
            newOutline = "OUTLINE"
        end
        FramerateFrame.FramerateText:SetFont(f,s,newOutline)
        FramerateFrame.Label:SetFont(f,s,newOutline)
    end
    if FramerateFrame.moveable then return end
    FramerateFrame:SetMovable(true)
    FramerateFrame:EnableMouse(true)
    FramerateFrame:RegisterForDrag("LeftButton")

    -- Restore position if saved
    local pos = BetterBlizzFramesDB.fpsFramePos
    if pos and pos.point then
        FramerateFrame:ClearAllPoints()
        FramerateFrame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.xOfs, pos.yOfs)

        hooksecurefunc(FramerateFrame, "SetPoint", function(self)
            if self.changing then return end
            self.changing = true
            local pos = BetterBlizzFramesDB.fpsFramePos
            if not pos then
                self.changing = false
                return
            end
            self:ClearAllPoints()
            self:SetPoint(pos.point, UIParent, pos.relativePoint, pos.xOfs, pos.yOfs)
            self.changing = false
        end)
    end

    local BBF_FramerateFrame = CreateFrame("Frame")
    FramerateFrame:SetParent(BBF_FramerateFrame)
    FramerateFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    FramerateFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()

        local point, _, relativePoint, xOfs, yOfs = self:GetPoint()
        BetterBlizzFramesDB.fpsFramePos = {
            point = point,
            relativePoint = relativePoint,
            xOfs = xOfs,
            yOfs = yOfs
        }
    end)
    FramerateFrame.moveable = true
end

function BBF.MinimizeObjectiveTracker()
    if not ObjectiveTrackerFrame.Header.MinimizeButton.bbfHook then
        ObjectiveTrackerFrame.Header.MinimizeButton:HookScript("OnClick", function(self)
            local isCollapsed = ObjectiveTrackerFrame.isCollapsed
            ObjectiveTrackerFrame.Header.Background:SetAlpha(isCollapsed and 0 or 1)
            ObjectiveTrackerFrame.Header.Text:SetAlpha(isCollapsed and 0 or 1)
        end)
        ObjectiveTrackerFrame.Header.MinimizeButton.bbfHook = true
    end
end

local castAnimEvents = {
    "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_SUCCEEDED",
    "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_START",
    "UNIT_SPELLCAST_STOP",
    "UNIT_SPELLCAST_CHANNEL_START",
    "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_RETICLE_TARGET",
    "UNIT_SPELLCAST_RETICLE_CLEAR",
    "UNIT_SPELLCAST_EMPOWER_START",
    "UNIT_SPELLCAST_EMPOWER_STOP",
}

local function CastAnimParts(anim)
    local fill = anim.Fill
    local burst = anim.EndBurst
    return fill, burst,
        fill and fill.CastFill,
        fill and fill.InnerGlowTexture,
        burst and burst.GlowRing,
        fill and fill.CastingAnim,
        burst and burst.FinishCastAnim
end

local function ApplyCastAnimAlpha(anim, alpha)
    local fill, burst, castFill, innerGlow, glowRing = CastAnimParts(anim)
    anim:SetAlpha(alpha)
    if fill then fill:SetAlpha(alpha) end
    if burst then burst:SetAlpha(alpha) end
    if castFill then castFill:SetAlpha(alpha) end
    if innerGlow then innerGlow:SetAlpha(alpha) end
    if glowRing then glowRing:SetAlpha(alpha) end
end

local function SilenceCastAnim(anim)
    if not BetterBlizzFramesDB.hideActionBarCastAnimation then return end
    local _, _, _, _, _, castingAnim, finishAnim = CastAnimParts(anim)
    if castingAnim and castingAnim:IsPlaying() then castingAnim:Stop() end
    if finishAnim and finishAnim:IsPlaying() then finishAnim:Stop() end
    ApplyCastAnimAlpha(anim, 0)
    if anim:IsShown() then
        anim:Hide()
    end
end

local function MuteActionButtonCastAnim(button)
    if not button then return end
    local anim = button.SpellCastAnimFrame
    if not anim then return end

    if not anim.bbfCastAnimHooked then
        anim.bbfCastAnimHooked = true

        local _, _, _, _, _, castingAnim, finishAnim = CastAnimParts(anim)
        local function BlockGroup(group)
            if not group or type(group.Play) ~= "function" then return end
            hooksecurefunc(group, "Play", function(self)
                if not BetterBlizzFramesDB.hideActionBarCastAnimation then return end
                self:Stop()
                ApplyCastAnimAlpha(anim, 0)
            end)
        end
        BlockGroup(castingAnim)
        BlockGroup(finishAnim)

        if anim.Setup then
            hooksecurefunc(anim, "Setup", function(self)
                SilenceCastAnim(self)
            end)
        end

        anim:HookScript("OnShow", SilenceCastAnim)
    end

    if BetterBlizzFramesDB.hideActionBarCastAnimation then
        SilenceCastAnim(anim)
    else
        ApplyCastAnimAlpha(anim, 1)
    end
end

local function MuteAllActionButtonCastAnims()
    if ActionBarButtonEventsFrame and ActionBarButtonEventsFrame.ForEachFrame then
        ActionBarButtonEventsFrame:ForEachFrame(MuteActionButtonCastAnim)
    end

    for _, prefix in ipairs({
        "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
        "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button",
        "MultiBar6Button", "MultiBar7Button", "OverrideActionBarButton",
    }) do
        for i = 1, 12 do
            MuteActionButtonCastAnim(_G[prefix .. i])
        end
    end
end

function BBF.ActionBarMods()
    local db = BetterBlizzFramesDB

    -- Hide cast animation on action bar icons
    local hideCastAnim = db.hideActionBarCastAnimation and true or false
    if BBF.hideActionBarCastAnimation == nil then
        BBF.hideActionBarCastAnimation = false
    end

    if hideCastAnim ~= BBF.hideActionBarCastAnimation then
        BBF.hideActionBarCastAnimation = hideCastAnim

        for _, event in ipairs(castAnimEvents) do
            if hideCastAnim then
                ActionBarActionEventsFrame:UnregisterEvent(event)
            else
                ActionBarActionEventsFrame:RegisterUnitEvent(event, "player")
            end
        end
    end

    if hideCastAnim or BBF.castAnimMuted then
        BBF.castAnimMuted = true

        if not BBF.castAnimRegisterHook and ActionBarActionEventsFrame.RegisterFrame then
            BBF.castAnimRegisterHook = true
            hooksecurefunc(ActionBarActionEventsFrame, "RegisterFrame", function(_, frame)
                MuteActionButtonCastAnim(frame)
            end)
        end

        MuteAllActionButtonCastAnims()
    end

    -- Hide big proc glow on action bars
    if db.hideActionBarBigProcGlow and not BBF.hideActionBarBigProcGlow then
        hooksecurefunc(ActionButtonSpellAlertManager, "ShowAlert", function(_, actionButton)
            -- Get the alert frame for either normal or AssistedCombatRotation buttons
            local frame
            if actionButton.AssistedCombatRotationFrame and actionButton.AssistedCombatRotationFrame.SpellActivationAlert then
                frame = actionButton.AssistedCombatRotationFrame.SpellActivationAlert
            else
                frame = actionButton.SpellActivationAlert
            end
            if not frame then return end

            -- Suppress the initial burst; restore after the start anim window
            if frame.ProcStartAnim and frame.ProcStartAnim:IsPlaying() then
                frame:SetAlpha(0)
                C_Timer.After(0.26, function()
                    if frame:IsShown() then
                        frame:SetAlpha(1)
                    end
                end)
            end
        end)

        BBF.hideActionBarBigProcGlow = true
    end
end

function BBF.SpecPortraits()
    if BBF.SpecPortraitsHooked then return end
    if not BetterBlizzFramesDB.classPortraitsUseSpecIcons then return end
    hooksecurefunc("UnitFramePortrait_Update", function(self)
        if BBF.UpdateSecretPortrait(self) then return end
        if BBF.SpecIconsActive() and (self.unit == "target" or self.unit == "focus" or self.unit == "player") and UnitIsPlayer(self.unit) then
            if not (self.unit == "player" and BetterBlizzFramesDB.classPortraitsUseSpecIconsSkipSelf) then
                local specID = BBF.GetSpecID(self.unit)
                if specID then
                    local _, _, _, icon = GetSpecializationInfoByID(specID)
                    if icon then
                        local crop = 0.04
                        self.portrait:SetTexture(icon)
                        self.portrait:SetTexCoord(crop, 1 - crop, crop, 1 - crop)
                        self.bbfSpecPortraitCropped = true
                        return
                    end
                end
            end
        end
        if self.bbfSpecPortraitCropped then
            self.portrait:SetTexCoord(0, 1, 0, 1)
            self.bbfSpecPortraitCropped = nil
        end
    end)
    BBF.SpecPortraitsHooked = true
end

local function TurnTestModesOff()
    BetterBlizzFramesDB.absorbIndicatorTestMode = nil
    BetterBlizzFramesDB.kickPopupTestMode = nil
    BetterBlizzFramesDB.questIndicatorTestMode = nil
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
        BBF.WatchCustomCodeTexts(code)
        local func, errorMsg = loadstring(code, "BBF Custom Code")
        if func then
            xpcall(func, geterrorhandler())
        else
            BBF.Print(string.format(L["Print_Error_In_Custom_Code"], errorMsg))
        end
        BBF.FinishCustomCodeTexts()
    end
end

local function CleanupFunc()
    local db = BetterBlizzFramesDB
    local defaults = defaultSettings

    if type(db.unitFrameBgTextureColor) == "table" and next(db.unitFrameBgTextureColor) == nil then
        db.unitFrameBgTextureColor = { unpack(defaults.unitFrameBgTextureColor) }
    end
end

local function FixPetFrameClickArea()
    PetFrame:SetHitRectInsets(0, 0, 1, 5)
end


-- Event registration for PLAYER_LOGIN
local Frame = CreateFrame("Frame")
Frame:RegisterEvent("PLAYER_LOGIN")
--Frame:RegisterEvent("PLAYER_ENTERING_WORLD")
Frame:SetScript("OnEvent", function(...)
    CleanupFunc()
    CheckForUpdate()
    --BBF.HideFrames()
    DisableClickForClassSpecificFrame()
    BBF.SetResourcePosition()
    BBF.UnclampMinimap()
    BBF.MoveToTFrames()
    BBF.UpdateFrames()
    BBF.HookHealthbarColors()
    C_Timer.After(5, BBF.CheckHealthConflictsOnLogin)
    BBF.ResizeUIWidgetPowerBarFrame()
    BBF.ActionBarArtScale()
    BBF.LegacyBlueCombos()
    BBF.RefreshLossOfControl()
    BBF.HideClassResourceTooltip()
    C_Timer.After(6, BBF.CheckLeatrixClassColorConflict)

    local function LoginVariablesLoaded()
        if BBF.variablesLoaded then

            BBF.ArenaOptimizer(nil, true)
            -- add setings updates
            BBF.AllNameChanges()
            BBF.ClassicMinimap()
            BBF.UpdateUserDarkModeSettings()
            HookClassComboPoints()
            BBF.FadeMicroMenu()
            BBF.FadeBagsBar()
            BBF.HideTalkingHeads()
            BBF.HookOverShields()
            BBF.StealthIndicator()
            BBF.PlayerDispelGlowCaller()
            BBF.SmoothBars()
            BBF.PlayerHealthLossBelowFill()
            if BBF.ClassicStyleAddon() and BetterBlizzFramesDB.bigHealthbars and not BetterBlizzFramesDB.classicStyleAddonNotice then
                BetterBlizzFramesDB.classicStyleAddonNotice = true
                BBF.Print(L["Big_Healthbars"] .. ": " .. BBF.ClassicStyleAddonNote())
            end
            BBF.CastbarRecolorWidgets()
            BBF.CastBarTimerCaller()
            BBF.ShowPlayerCastBarIcon()
            BBF.CombatIndicator(PlayerFrame, "player")
            BBF.QuestIndicatorCaller()
            BBF.TradeSkillCastsCaller()
            if BetterBlizzFramesDB.hideArenaFrames then
                BBF.HideArenaFrames()
            end
            if BetterBlizzFramesDB.minimizeObjectiveTracker then
                BBF.MinimizeObjectiveTracker()
            end
            BBF.MoveToTFrames()
            BBF.UpdateUserAuraSettings()
            BBF.DarkmodeFrames()
            BBF.TintForeverMinimap()
            BBF.ForeverTweaks()
            BBF.UpdatePetHappiness()
            BBF.UnsnapSmallFrameBars()
            BBF.HookPlayerAndTargetAuras()
            BBF.HookFrameTextureColor()

            if BetterBlizzFramesDB.playerFrameOCD then
                BBF.FixStupidBlizzPTRShit()
            end

            if BetterBlizzFramesDB.recolorTempHpLoss then
                BBF.RecolorHpTempLoss()
            end
            C_Timer.After(1, function()
                BBF.CreateAltManaBar()
                if BetterBlizzFramesDB.playerFrameOCD then
                    BBF.FixStupidBlizzPTRShit()
                end
                if BetterBlizzFramesDB.classColorFrames then
                    BBF.UpdateFrames()
                end
                if BetterBlizzFramesDB.normalizeGameMenu then
                    BBF.NormalizeGameMenu(true)
                end
                BBF.SetCenteredNamesCaller()
                BBF.ToggleCastbarInterruptIcon()
                BBF.ToggleKickPopup()
                BBF.DarkmodeFrames()
                --BBF.PlayerReputationColor()
                --BBF.ClassColorPlayerName()--bodify
                BBF.CheckForAuraBorders()
                BBF.MiniFrame(FocusFrame)
                BBF.MiniFrame(TargetFrame)
                BBF.MiniFrame(PlayerFrame)
                BBF.UpdateCastbars()
                BBF.ChangeCastbarSizes()
            end)
            BBF.HideFrames()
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
        if not BBF.category then
            BBF.Print(L["Print_Settings_Disabled"])
            --BBF.InitializeOptions()
            --Settings.OpenToCategory(BBF.category:GetID())
        else
            C_Timer.After(1, function()
                if not InCombatLockdown() then
                    Settings.OpenToCategory(BBF.category:GetID())
                end
            end)
        end
        BetterBlizzFramesDB.reopenOptions = false
    end

    FixPetFrameClickArea()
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
            BBF.auraWhitelist(arg, "auraWhitelist")
        else
            BBF.Print(L["Print_Usage_Whitelist"])
        end
    elseif command == "blacklist" or command == "bl" then
        if arg and arg ~= "" then
            BBF.auraBlacklist(arg, "auraBlacklist")
        else
            BBF.Print(L["Print_Usage_Blacklist"])
        end
    elseif command == "ver" or command == "version" then
        BBF.Print(addonUpdates, true)
    elseif command == "dump" then
        local exportVersion = BetterBlizzFramesDB.exportVersion or L["Chat_No_Export_Version"]
        BBF.Print("\n\n"..exportVersion)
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
        end
    else
        local talentFrame = PlayerSpellsFrame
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
    if addonName == "BetterBlizzFrames" then
        BetterBlizzFramesDB.wasOnLoadingScreen = true
        BBF.ApplyLocale()

        InitializeSavedVariables()
        BBF.HidePlayerFrame()
        BBF.HoldClassicFramesSetting()
        BBF.UpdateUserTargetSettings()
        BBF.EnforceForeverComboPoints()

        if BetterBlizzFramesDB.hideTargetAuras then
            BetterBlizzFramesDB.hideTargetBuffs = true
            BetterBlizzFramesDB.hideTargetDebuffs = true
            BetterBlizzFramesDB.hideTargetAuras = nil
        end

        if BetterBlizzFramesDB.hideFocusAuras then
            BetterBlizzFramesDB.hideFocusBuffs = true
            BetterBlizzFramesDB.hideFocusDebuffs = true
            BetterBlizzFramesDB.hideFocusAuras = nil
        end

        BetterBlizzFramesDB.auraTestMode = nil

        if BetterBlizzFramesDB.targetAndFocusAurasPerRow then
            BetterBlizzFramesDB.auraWidthSpace = 150
            BetterBlizzFramesDB.targetAndFocusAurasPerRow = nil
        end

        for old, new in pairs({
            auraImportantGlow    = { "targetImportantAuraGlow", "focusImportantAuraGlow", "playerAuraImportantGlow" },
            auraDefensiveGlow    = { "targetAuraDefensiveGlow", "focusAuraDefensiveGlow", "playerAuraDefensiveGlow" },
            auraCCGlow           = { "targetAuraCCGlow", "focusAuraCCGlow", "playerAuraCCGlow" },
        }) do
            local value = BetterBlizzFramesDB[old]
            if value ~= nil then
                for _, key in ipairs(new) do
                    BetterBlizzFramesDB[key] = value
                end
                BetterBlizzFramesDB[old] = nil
            end
        end

        do
            local keys = { "targetAuraDefensiveTier", "focusAuraDefensiveTier", "playerAuraDefensiveTier" }
            local seen, allOff = false, true
            for _, key in ipairs(keys) do
                local value = BetterBlizzFramesDB[key]
                if value ~= nil then
                    seen = true
                    if value ~= false then allOff = false end
                    BetterBlizzFramesDB[key] = nil
                end
            end
            if seen and allOff then
                BetterBlizzFramesDB.importantAurasFirst = false
            end
        end

        if BetterBlizzFramesDB.auraSortMethod == "default" then
            BetterBlizzFramesDB.auraSortMethod = "blizzard"
        end
        if BetterBlizzFramesDB.playerAuraSortMethod == "stable" then
            BetterBlizzFramesDB.playerAuraSortMethod = "blizzard"
        end

        for _, key in ipairs({
            "targetdeBuffFilterCC", "focusdeBuffFilterCC", "PlayerAuraFramedeBuffFilterCC",
            "enableMaxTargetFocusBuffs", "maxTargetFocusBuffs",
            "enableMaxTargetFocusDebuffs", "maxTargetFocusDebuffs",
            "hidePlayerAuraTooltips", "playerAuraPandemicGlow",
            "targetdeBuffFilterDispellableEnemy", "targetdeBuffFilterDispellableFriendly",
            "focusdeBuffFilterDispellableEnemy", "focusdeBuffFilterDispellableFriendly",
        }) do
            BetterBlizzFramesDB[key] = nil
        end

        if BetterBlizzFramesDB.moveResource ~= nil then
            if BetterBlizzFramesDB.moveResource and BetterBlizzFramesDB.moveResourceStackPos then
                for movedClass in pairs(BetterBlizzFramesDB.moveResourceStackPos) do
                    BetterBlizzFramesDB["moveResource" .. movedClass] = true
                end
            end
            BetterBlizzFramesDB.moveResource = nil
        end

        if not BetterBlizzFramesDB.midnightAuraMaxReset then
            BetterBlizzFramesDB.maxTargetBuffs = defaultSettings.maxTargetBuffs
            BetterBlizzFramesDB.maxTargetDebuffs = defaultSettings.maxTargetDebuffs
            BetterBlizzFramesDB.midnightAuraMaxReset = true
        end

        for hide, enable in pairs({
            hideTargetBuffs   = "targetBuffEnable",
            hideTargetDebuffs = "targetdeBuffEnable",
            hideFocusBuffs    = "focusBuffEnable",
            hideFocusDebuffs  = "focusdeBuffEnable",
        }) do
            if BetterBlizzFramesDB[hide] then
                BetterBlizzFramesDB[enable] = false
            end
            BetterBlizzFramesDB[hide] = nil
        end

        if BetterBlizzFramesDB.noPortraitPixelBorder then
            BetterBlizzFramesDB.noPortraitModes = true
        end
        if BetterBlizzFramesDB.noPortraitPartyOnly then
            if not BetterBlizzFramesDB.noPortraitModes then
                BetterBlizzFramesDB.noPortraitModes = true
                for _, unit in ipairs({ "Player", "Target", "Focus", "Pet" }) do
                    BetterBlizzFramesDB["noPortrait" .. unit] = false
                end
            end
            BetterBlizzFramesDB.noPortraitPartyOnly = nil
        end
        for _, unit in ipairs({ "Player", "Target", "Focus", "Pet" }) do
            if BetterBlizzFramesDB["noPortraitSkip" .. unit] then
                BetterBlizzFramesDB["noPortrait" .. unit] = false
            end
            BetterBlizzFramesDB["noPortraitSkip" .. unit] = nil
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
        if not BetterBlizzFramesDB.fadeBagsBarSplit then
            if BetterBlizzFramesDB.fadeMicroMenu then
                BetterBlizzFramesDB.fadeBagsBar = true
                BetterBlizzFramesDB.fadeMicroMenuBagsTogether = true
            end
            BetterBlizzFramesDB.fadeBagsBarSplit = true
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
        BBF.InitRacialIndicatorRaces()
        if BetterBlizzFramesDB.hideBagsBarImportCheck then
            if BetterBlizzFramesDB.hideBagsBar or BetterBlizzFramesDB.fadeBagsBar then
                C_Timer.After(7, function()
                    BBF.popupBuilders["BBF_HIDE_BAGS_BAR_IMPORT"] = function()
                        return {
                            text = L["Popup_Hide_Bags_Bar_Import"],
                            buttons = {
                                {
                                    text = YES,
                                    onClick = function()
                                        BetterBlizzFramesDB.hideBagsBarImportCheck = nil
                                    end,
                                },
                                { text = NO },
                            },
                            OnCancel = function()
                                BetterBlizzFramesDB.hideBagsBarImportCheck = nil
                                BetterBlizzFramesDB.hideBagsBar = false
                                BetterBlizzFramesDB.fadeBagsBar = false
                                BBF.UpdateBagsBar()
                                BBF.FadeBagsBar()
                            end,
                        }
                    end
                    BBF.ShowPopup("BBF_HIDE_BAGS_BAR_IMPORT")
                end)
            else
                BetterBlizzFramesDB.hideBagsBarImportCheck = nil
            end
        end
        if BetterBlizzFramesDB.centerNames or BetterBlizzFramesDB.mirroredNames then
            BetterBlizzFramesDB.moveNames = true
        end
        local skipUpdateMsg = BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg
        if not BetterBlizzFramesDB.foreverComboReworkMsg then
            BetterBlizzFramesDB.foreverComboReworkMsg = true
            if BetterBlizzFramesDB.hasSaved and not skipUpdateMsg then
                C_Timer.After(7, function()
                    BBF.popupBuilders["BBF_FOREVER_COMBO_REWORK"] = function()
                        return {
                            text = "Lots of combo point changes from Blizzard in the last Forever patch. The BBF settings have been reworked a little but you may need to tweak your settings.\n\nEspecially check out whether you want \"Legacy Combo Points\" or not in Misc (Classic Frames enthusiasts maybe).",
                            buttons = {
                                { text = "OK" },
                            },
                        }
                    end
                    BBF.ShowPopup("BBF_FOREVER_COMBO_REWORK")
                end)
            end
        end
        FetchAndSaveValuesOnFirstLogin()
        TurnTestModesOff()
        BBF.ChatFilterCaller()
        BBF.ShowBlizzThreatMeter()
        BBF.UpdateCalmerCombatGlow()
        BBF.FixLegacyComboPointsLocation()
        BBF.AlwaysShowLegacyComboPoints()
        BBF.LegacyComboActiveOnly()
        BBF.UpdateComboVisibility()
        BBF.GenericLegacyComboSupport()
        BBF.HDLegacyComboPoints()
        BBF.RaiseTargetFrameLevel()
        BBF.RaiseTargetCastbarStratas()
        BBF.RaidFramePixelBorder()
        BBF.ModernRoleIcons()
        BBF.BetterTargetHighlight()
        BBF.HideAbsorbGlow()
        BBF.ClassColorFriendlist()
        BBF.HookAndUpdatePartyFrameRangeAlpha()
        --BBF.DisableAddOnProfiling()
        C_Timer.After(0.5, function()
            BBF.ClassColorLegacyCombos()
            BBF.UpdateCustomTextures()
            BBF.SetCompactUnitFramesBackground()
            BBF.XpBarTexture()
            BBF.QuestXpBar()
            BBF.DamageMeterTexture()
        end)
        BBF.RetailTextures()
        BBF.HealthbarMirrors()
        BBF.ClassicFrames()
        BBF.noPortraitModes()
        BBF.UpdateSkullIcons()
        BBF.UpdatePetHappiness()
        BBF.UpdateDefaultPetFrameMana()
        BBF.UpdateDefaultTotFrameMana()
        BBF.UpdateBigPlayerHealthbar()
        BBF.SymmetricPlayerFrame()
        BBF.ForeverFixes()
        BBF.FixForeverTextureMasks()
        BBF.CenterCurrentValueOnBars()
        if BetterBlizzFramesDB.unitFrameIconTweaks then
            BBF.UpdateLevelTweaks()
            BBF.UpdateIconTweaks()
        end
        BBF.StatusBarTextExtra()
        BBF.AlwaysHideStatusBarTexts()
        BBF.HideTooltip()
        BBF.ColorTooltips()
        BBF.UpdateToTStrata()
        BBF.FlipPortraits()
        BBF.EasyDarnassian()
        BBF.UpdateAuraCollapseButton()
        BBF.PlayerElite(BetterBlizzFramesDB.playerEliteFrameMode)
        BBF.ReduceEditModeAlpha()
        BBF.HookCastbars()
        BBF.HookCooldownManagerTweaks()
        BBF.EnableQueueTimer()
        BBF.CreateComboPointBars()
        ScaleClassResource()
        BBF.PrdResourceCaller()
        BBF.SurrenderNotLeaveArena()
        BBF.RemoveAddonCategories()
        BBF.ExternalDefensivesClickthrough()
        if BetterBlizzFramesDB.healerIndicator and BetterBlizzFramesDB.healerIndicatorPortrait and BetterBlizzFramesDB.classPortraitsUseSpecIcons then
            BBF.HealerIndicatorCaller()
        else
            BBF.HealerIndicatorCaller()
            BBF.SpecPortraits()
        end
        --BBF.AbsorbCaller()
        BBF.ActionBarMods()
        BBF.GladTracker()
        C_Timer.After(0.5, function()
            BBF.ZoomDefaultActionbarIcons()
            BBF.ActionBarRangeColor()
            BBF.ActionBarSlotArt()
            BBF.SnowfallKeypress()
            BBF.ActionBarCooldownFont()
            BBF.BuffDurationFont()
            BBF.ActionBarCooldownTextColor()
            BBF.HookStatusBarText()
            BBF.UnitFrameBackgroundTexture()
            BBF.DarkModeUnitframeBorders()
        end)

        BBF.ClassColorReputationCaller()

        BBF.MoveableFPSCounter(false, BetterBlizzFramesDB.fpsCounterFontOutline)

        if BBF.IsMiniFrame(PlayerFrame) then
            if AlternatePowerBar then
                AlternatePowerBar:SetParent(hiddenFrame)
            end
        end

        C_Timer.After(0.95, function()
            BBF.HidePersonalManabarFX()
            BBF.TexturePRD()
            BBF.FixFeedbackTextures()
            BBF.FixHealPredictionTextures()
            BBF.HealPredictionColor()
            BBF.HideHealPrediction()
            BBF.LegacyPRDLook()
            BBF.FixPrdRogueComboCentering()
        end)

        C_Timer.After(1, function()
            BBF.ActionBarCDNumberSize()
            BBF.CreateBigDebuffs()
            if BetterBlizzFramesDB.tempOmniCCFix then
                BetterBlizzFramesDB.tempOmniCCFix = nil
            end
            MoveableSettingsPanel()
            BBF.ShowCooldownDuringCC()
            BBF.InstantComboPoints()
            BBF.AbsorbCaller()
            BBF.SetCustomFonts()
            BBF.PlayerReputationColor()
            BBF.FontColors()

            if BetterBlizzFramesDB.castbarPixelBorder then
                BBF.SetupBorderOnFrame(PlayerCastingBarFrame)
                BBF.SetupBorderOnFrame(TargetFrameSpellBar)
                BBF.SetupBorderOnFrame(FocusFrameSpellBar)
            end
            BBF.CastbarIconPixelBorders()
        end)
        --TurnOnEnabledFeaturesOnLogin()

        if BetterBlizzFramesDB.hideLossOfControlFrameLines == nil then
            if BetterBlizzFramesDB.hideLossOfControlFrameBg then
                BetterBlizzFramesDB.hideLossOfControlFrameLines = true
            end
        end

        if BetterBlizzFramesDB.enableLoCFrame == nil and (BetterBlizzFramesDB.hideLossOfControlFrameBg or BetterBlizzFramesDB.hideLossOfControlFrameLines) then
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

        if not BetterBlizzFramesDB.classicPvpIconUpdate then
            BetterBlizzFramesDB.classicPvpIconUpdate = true
            if BetterBlizzFramesDB.classicFrames then
                BetterBlizzFramesDB.classicPvpIcon = true
            end
        end

        if not BetterBlizzFramesDB.absorbIndicatorUpdated then
            BetterBlizzFramesDB.absorbIndicatorUpdated = true
            if BetterBlizzFramesDB.absorbIndicator then
                BetterBlizzFramesDB.absorbIndicator = false
                if not (BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg) then
                    C_Timer.After(7, function()
                        BBF.ShowPopup("BBF_ABSORB_INDICATOR_FIXED")
                    end)
                end
            end
        end

        if not BetterBlizzFramesDB.classicOriginalTexturesNotice then
            BetterBlizzFramesDB.classicOriginalTexturesNotice = true
            if BetterBlizzFramesDB.hasSaved and not (BetterBlizzFramesDB.skipUpdateMsg or BBF.skippedUpdateMsg) and BetterBlizzFramesDB.classicFrames and not BetterBlizzFramesDB.classicFramesHDTextures then
                C_Timer.After(7, function()
                    BBF.ShowPopup("BBF_CLASSIC_ORIGINAL_TEXTURES")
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

        if BetterBlizzFramesDB.skipUpdateMsg then
            BetterBlizzFramesDB.skipUpdateMsg = nil
            BBF.skippedUpdateMsg = true
        end

        if BetterBlizzFramesDB.hideCastbarTextBorder == nil then
            BetterBlizzFramesDB.hideCastbarTextBorder = BetterBlizzFramesDB.castbarPixelBorder and true or false
        end

        if BetterBlizzFramesDB.castbarPixelBorderIcons == nil then
            BetterBlizzFramesDB.castbarPixelBorderIcons = BetterBlizzFramesDB.castbarPixelBorder and true or false
        end

        if BetterBlizzFramesDB.hideCastFinishSparkles == nil then
            BetterBlizzFramesDB.hideCastFinishSparkles = (BetterBlizzFramesDB.castbarPixelBorder or (BetterBlizzFramesDB.changeUnitFrameCastbarTexture and not BetterBlizzFramesDB.classicCastbarsPlayer)) and true or false
        end

        if not BetterBlizzFramesDB.optimizedAuraLists then
            if BetterBlizzFramesDB.hasSaved then
                -- BetterBlizzFramesDB.auraBackups = {}
                -- BetterBlizzFramesDB.auraBackups.whitelist = BetterBlizzFramesDB.auraWhitelist
                -- BetterBlizzFramesDB.auraBackups.blacklist = BetterBlizzFramesDB.auraBlacklist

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
        else
            --BetterBlizzFramesDB.auraBackups = nil
        end

        if not BetterBlizzFramesDB.cleanedAuraBlacklist then
            local auraBlacklistFaulty = {
                173183,  -- Elemental Blast: Haste
                173184,  -- Elemental Blast: Mastery
                117828,  -- Backdraft
                59052,   -- Rime
                202425,  -- Warrior of Elune
                443454,  -- Ancestral Swiftness
                260734,  -- Master of the Elements
                266030,  -- Reverse Entropy
                118522,  -- Elemental Blast: Critical Strike
                156322,  -- Eternal Flame
                236502,  -- Tidebringer
                53390,   -- Tidal Waves
                377253,  -- Frostwhelp's Aid
                205146,  -- Demonic Calling
                390105,  -- Save Them All
                209746,  -- Moonkin Aura
                116768,  -- Blackout Kick!
                376850,  -- Power Swell
                383997,  -- Arcane Tempo
            }

            -- Remove accidentally purgeable auras added to blacklist preset
            local removedAura = false
            for _, faultyId in ipairs(auraBlacklistFaulty) do
                if BetterBlizzFramesDB.auraBlacklist[faultyId] then
                    BBF.Print(string.format(L["Print_Removed_Dispellable_Aura"], (BetterBlizzFramesDB.auraBlacklist[faultyId].name or L["Unknown"]), faultyId))
                    BetterBlizzFramesDB.auraBlacklist[faultyId] = nil
                    removedAura = true
                end
            end
            BetterBlizzFramesDB.cleanedAuraBlacklist = true
            if removedAura then
                C_Timer.After(3, function()
                    BBF.Print(L["Print_Removed_PvP_Blacklist_Auras"])
                end)
            end
        end

        if not BetterBlizzFramesDB.midnightAuraListsCleaned then
            for _, listName in ipairs({ "auraBlacklist", "auraWhitelist" }) do
                local list = BetterBlizzFramesDB[listName]
                if type(list) == "table" then
                    for key, entry in pairs(list) do
                        if not tonumber(key) or type(entry) ~= "table" or not tonumber(entry.id) then
                            list[key] = nil
                        end
                    end
                end
            end

            BetterBlizzFramesDB.midnightAuraListsCleaned = true
        end

        BBF.InitializeOptions()
    elseif addonName == "Blizzard_PlayerSpells" and _G.HeroTalentsSelectionDialog and _G.PlayerSpellsFrame then
        MoveableSettingsPanel(true)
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
    BBF.ForeverTweaks()
    BBF.ClickthroughFrames()
    BBF.CheckForAuraBorders()
end)
PlayerEnteringWorld:RegisterEvent("PLAYER_ENTERING_WORLD")



function BBF.ExternalDefensivesClickthrough()
    if not ExternalDefensivesFrame and ExternalDefensivesFrame.auraFrames then return end
    if BetterBlizzFramesDB.externalDefensivesHideTooltip then
        for _, auraFrame in ipairs(ExternalDefensivesFrame.auraFrames) do
            auraFrame:EnableMouse(false)
        end
        BBF.externalDefensivesHideTooltip = true
    elseif BBF.externalDefensivesHideTooltip then
        for _, auraFrame in ipairs(ExternalDefensivesFrame.auraFrames) do
            auraFrame:EnableMouse(true)
        end
    end
    for _, auraFrame in ipairs(ExternalDefensivesFrame.auraFrames) do
        auraFrame:SetMouseClickEnabled(false)
    end
end

-- Blizzard bug: MirrorTimerContainer's shown state is only ever toggled by Edit Mode.
-- Entering Edit Mode with no timer running hides the container and nothing ever shows it again
-- so the breath/fatigue bars stay invisible for the rest of the session.
local function FixMirrorTimerContainer()
    local container = MirrorTimerContainer
    if not container or container.BodyBugfix then return end

    container.BodyBugfix = true
    hooksecurefunc(container, "SetupTimer", function(self)
        if not self:IsShown() and self:ShouldShow() then
            self:Show()
        end
    end)
end
FixMirrorTimerContainer()

local function FixSkullLevelText()
    local function ClearSkullLevel(frame)
        local content = frame.TargetFrameContent
        local highLevelTexture = content.TargetFrameContentContextual.HighLevelTexture
        if highLevelTexture and highLevelTexture:IsShown() then
            content.TargetFrameContentMain.LevelText:SetText("")
        end
    end
    for _, frame in ipairs({ TargetFrame, FocusFrame, Boss1TargetFrame, Boss2TargetFrame, Boss3TargetFrame, Boss4TargetFrame, Boss5TargetFrame }) do
        if frame and frame.CheckLevel and frame.TargetFrameContent and not frame.BodyBugfixSkullLevel then
            frame.BodyBugfixSkullLevel = true
            hooksecurefunc(frame, "CheckLevel", ClearSkullLevel)
        end
    end
end
FixSkullLevelText()

-- Fix lvl on critters
local function FixBattlePetLevel()
    local function ShowPetLevel(frame)
        local unit = frame.unit
        if not unit or not (UnitIsWildBattlePet(unit) or UnitIsBattlePetCompanion(unit)) then return end
        local level = UnitBattlePetLevel(unit)
        if not level or level <= 0 then
            level = UnitEffectiveLevel(unit)
        end
        if level <= 0 then return end
        local main = frame.TargetFrameContent.TargetFrameContentMain
        local levelText = main.LevelText
        levelText:SetText(level)
        if UnitCanAttack("player", unit) then
            local color = GetDifficultyColor(C_PlayerInfo.GetContentDifficultyCreatureForPlayer(unit))
            levelText:SetVertexColor(color.r, color.g, color.b)
        else
            levelText:SetVertexColor(1.0, 0.82, 0.0)
        end
        frame.TargetFrameContent.TargetFrameContentContextual.HighLevelTexture:Hide()
        main.LevelBackgroundCircle:Show()
        levelText:Show()
    end
    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        hooksecurefunc(frame, "CheckLevel", ShowPetLevel)
        hooksecurefunc(frame, "CheckBattlePet", ShowPetLevel)
    end
end
FixBattlePetLevel()
