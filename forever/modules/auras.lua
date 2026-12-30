local L = BBF.L

local AURA_START_X = 5
local AURA_START_Y = 9
local AURA_MIRRORED_START_Y = -6

local PLAYER_AURA_ICON = 30
local PLAYER_AURA_H_WIDTH, PLAYER_AURA_H_HEIGHT = 30, 40
local PLAYER_AURA_V_WIDTH, PLAYER_AURA_V_HEIGHT = 60, 30

local COLLAPSE_BUTTON_EXTENT = 15

local BASE_LARGE_SIZE = 21
local BASE_SMALL_SIZE = 17

local MAX_BUFFS_PER_GROUP = 32
local MAX_DEBUFFS_PER_GROUP = 16

local BORDER_ATLAS = "Adventures-Spell-Border"
local PIXEL_BORDER_ATLAS = "communities-create-avatar-border-hover"

local BORDER_INSET = 2
local PIXEL_BORDER_INSET = 0.5
local PLAYER_BUFF_BORDER_INSET = 2.5

local GLOW_OUTSET = 1.5

local DISPEL_BORDER_INSET_RATIO = (40 / 30 - 1) / 2
local DEFAULT_DISPEL_BORDER_ATLAS = "ui-debuff-border-default-noicon"

local LEGACY_BORDER = {
    texture = [[Interface\Buttons\UI-Debuff-Overlays]],
    left = 0.296875, right = 0.5703125, top = 0, bottom = 0.515625,
}

local GLOW_ATLAS = "newplayertutorial-drag-slotgreen"
local PURGE_ASSET = {
    glow = "newplayertutorial-drag-slotblue",
    small = [[Interface\AddOns\BetterBlizzFrames\media\blizzTex\combattimeline-fx-deadlyglow-base.png]],
    hd = [[Interface\AddOns\BetterBlizzFrames\media\blizzTex\combattimeline-fx-deadlyglow-purge.png]],
    default = [[Interface\TargetingFrame\UI-TargetingFrame-Stealable]],
}

local STEALABLE_INSET_RATIO = (24 / 21 - 1) / 2

local SORT_METHODS = {
    default     = { AuraContainerSortMethod.Default,            AuraContainerSortDirection.Normal },
    expiration  = { AuraContainerSortMethod.Expiration,         AuraContainerSortDirection.Normal },
    firstending = { AuraContainerSortMethod.ExpirationOnly,     AuraContainerSortDirection.Normal },
    lastending  = { AuraContainerSortMethod.ExpirationOnly,     AuraContainerSortDirection.Reverse },
    name        = { AuraContainerSortMethod.NameOnly,           AuraContainerSortDirection.Normal },
    stable      = { AuraContainerSortMethod.AuraInstanceIDOnly, AuraContainerSortDirection.Normal },
}

local AURA_GROUPS = {
    { key = "ImportantMine",          tier = "important", mine = true },
    { key = "Important",              tier = "important" },
    { key = "BigDefMine",             tier = "bigdef",    mine = true },
    { key = "BigDef",                 tier = "bigdef" },
    { key = "ExtDefMine",             tier = "extdef",    mine = true },
    { key = "ExtDef",                 tier = "extdef" },
    { key = "CCMine",                 tier = "cc",        mine = true },
    { key = "CC",                     tier = "cc" },
    { key = "WhitelistPandemic",      tier = "whitelistpandemic" },
    { key = "WhitelistImportantMine", tier = "whitelistimportantmine" },
    { key = "WhitelistImportant",     tier = "whitelistimportant" },
    { key = "WhitelistMine",          tier = "whitelistmine" },
    { key = "Whitelist",              tier = "whitelist" },
    { key = "EnlargedImportantMine",  tier = "whitelistenlargedimportantmine" },
    { key = "EnlargedImportant",      tier = "whitelistenlargedimportant" },
    { key = "EnlargedMine",           tier = "whitelistenlargedmine" },
    { key = "Enlarged",               tier = "whitelistenlarged" },
    { key = "Mounts",                 tier = "mount" },
    { key = "Purge",                  tier = "purge" },
    { key = "PurgeEnrage",            tier = "purgeenrage" },
    { key = "Mine",                   tier = "mine" },
    { key = "Others",                 tier = "others" },
}

local ENLARGED_TIERS = {
    whitelistenlarged = true, whitelistenlargedmine = true,
    whitelistenlargedimportant = true, whitelistenlargedimportantmine = true,
}

local WHITELIST_TIERS = {
    whitelist = true, whitelistmine = true, whitelistpandemic = true,
    whitelistimportant = true, whitelistimportantmine = true,
    whitelistenlarged = true, whitelistenlargedmine = true,
    whitelistenlargedimportant = true, whitelistenlargedimportantmine = true,
}

local WHITELIST_MINE_TIERS = {
    whitelistmine = true, whitelistpandemic = true, whitelistimportantmine = true,
    whitelistenlargedmine = true, whitelistenlargedimportantmine = true,
}

AURA_GROUPS.index = {}
do
    local index = 1
    for _, wantEnlarged in ipairs({ true, false }) do
        for _, def in ipairs(AURA_GROUPS) do
            if (ENLARGED_TIERS[def.tier] and true or false) == wantEnlarged then
                AURA_GROUPS.index[def.key] = index
                index = index + 1
            end
        end
    end
    for _, def in ipairs(AURA_GROUPS) do
        def.friendlyKey = def.key .. "Friendly"
        AURA_GROUPS.index[def.friendlyKey] = AURA_GROUPS.index[def.key]
    end
end

local HIGHLIGHT_TIERS = { important = true, bigdef = true, extdef = true, cc = true }

local GLOW_TIERS = {
    important = true, bigdef = true, extdef = true, cc = true,
    whitelistimportant = true, whitelistimportantmine = true,
    whitelistenlargedimportant = true, whitelistenlargedimportantmine = true,
}

local HIGHLIGHT_TIERS_BY_TYPE = {
    [false] = { important = true, bigdef = true, extdef = true },
    [true]  = { cc = true },
}

local function HighlightTierActive(tier, harmful, importantFirst)
    if not HIGHLIGHT_TIERS[tier] then return false end
    if not importantFirst then return false end
    return HIGHLIGHT_TIERS_BY_TYPE[harmful and true or false][tier] or false
end

local function TierLive(tier, cfg)
    if tier == "important" then return cfg.liveImportant end
    if tier == "bigdef" or tier == "extdef" then return cfg.liveDefensives end
    if tier == "cc" then return cfg.liveCC end
    return false
end

local PANDEMIC_TIERS = {
    mine = true, whitelistmine = true, whitelistpandemic = true,
    whitelistenlargedmine = true, whitelistenlargedimportantmine = true,
}

local PURGE_DISPEL_TYPES = {
    Magic = true, Curse = true, Disease = true, Poison = true, Bleed = true,
    Enrage = true,
}

local PURGEABLE_BUFF_DISPEL_TYPES = {
    Magic = true, Enrage = true,
}

local S = {}
BBF.auraSettings = S

local H = {}

H.offensivePurges = {
    { spell = 370,    types = { "Magic" } },
    { spell = 378773, types = { "Magic" } },
    { spell = 527,    types = { "Magic" } },
    { spell = 30449,  types = { "Magic" } },
    { spell = 278326, types = { "Magic" } },
    { spell = 19505,  types = { "Magic" }, pet = true },
    { spell = 19801,  types = { "Magic", "Enrage" } },
    { spell = 2908,   types = { "Enrage" } },
    { spell = 5938,   types = { "Enrage" } },
}

function H.RefreshOwnPurgeTypes(S)
    local magic, enrage = false, false
    for _, entry in ipairs(H.offensivePurges) do
        if BBF.KnownSpellRank(entry.spell, entry.pet) then
            for _, dispelType in ipairs(entry.types) do
                if dispelType == "Magic" then magic = true else enrage = true end
            end
        end
    end
    local signature = (magic and "M" or "") .. (enrage and "E" or "")
    if signature == H.ownPurgeSignature and S.ownPurgeTypes then return false end
    H.ownPurgeSignature = signature
    S.ownPurgeTypes = { Magic = magic or nil, Enrage = enrage or nil }
    S.canSoothe = enrage
    return true
end

function H.RefreshMountSpells()
    if H.mountSpells and next(H.mountSpells) then return end
    H.mountSpells = {}
    for _, mountID in ipairs(C_MountJournal.GetMountIDs()) do
        local _, spellID = C_MountJournal.GetMountInfoByID(mountID)
        if spellID then
            H.mountSpells[spellID] = true
        end
    end
end

local function SortFor(host)
    return host.isPlayer and S.playerSort or S.sort
end

local auraFilteringOn
local testMode = false
local editModeActive = false
local widthPreview = false

local function TestModeActive()
    return testMode or widthPreview
end

local function EditModeSettingChecked(settingName, checkButtonName)
    local manager = EditModeManagerFrame
    if not manager then return false end

    local setting = Enum.EditModeAccountSetting and Enum.EditModeAccountSetting[settingName]
    if setting and manager.HasAccountSettings and manager:HasAccountSettings() then
        return manager:GetAccountSettingValueBool(setting)
    end

    local settings = manager.AccountSettings
    local checkButton = settings and settings.settingsCheckButtons
        and settings.settingsCheckButtons[checkButtonName]
    if checkButton and checkButton.IsControlChecked then
        return checkButton:IsControlChecked() and true or false
    end

    return false
end

local function EditModePreviewsHost(host)
    if not editModeActive then return false end
    if host.isPlayer then
        return EditModeSettingChecked("ShowBuffsAndDebuffs", "BuffsAndDebuffs")
    end
    return EditModeSettingChecked("ShowTargetAndFocus", "TargetAndFocus")
end

local function PreviewIsActive(host)
    if host and host.isPrd then return TestModeActive() end
    if TestModeActive() then return true end
    if not host then return editModeActive end
    return EditModePreviewsHost(host)
end

local targetCastBarXPos, targetCastBarYPos = 0, 0
local focusCastBarXPos, focusCastBarYPos = 0, 0
local targetStaticCastbar, targetDetachCastbar
local focusStaticCastbar, focusDetachCastbar
local targetToTCastbarAdjustment, focusToTCastbarAdjustment
local targetToTAdjustmentOffsetY, focusToTAdjustmentOffsetY
local buffsOnTopReverseCastbarMovement

local function GetColor(key, r, g, b, a)
    local c = BetterBlizzFramesDB[key]
    if type(c) == "table" and c[1] then
        return c[1], c[2] or 0, c[3] or 0, c[4] or 1
    end
    return r, g, b, a
end

function BBF.ApplyAuraTooltipSpellID(allowOff)
    local want = BetterBlizzFramesDB.auraTooltipSpellID and "1" or "0"
    if want == "0" and not allowOff then return end
    if C_CVar.GetCVar("tooltipShowAuraSpellIDs") ~= want then
        C_CVar.SetCVar("tooltipShowAuraSpellIDs", want)
    end
end

function BBF.UpdateUserAuraSettings()
    local db = BetterBlizzFramesDB

    auraFilteringOn = db.playerAuraFiltering
    BBF.ApplyAuraTooltipSpellID()

    S.scale = db.targetAndFocusAuraScale or 1
    S.sameSize = db.sameSizeAuras
    S.largeSize = BASE_LARGE_SIZE
    S.smallSize = S.sameSize and BASE_LARGE_SIZE or (BASE_SMALL_SIZE * (db.targetAndFocusSmallAuraScale or 1))
    S.highlightScale = db.auraHighlightScale or 1.3
    S.highlightSize = BASE_LARGE_SIZE * S.highlightScale

    S.cell = math.max(S.largeSize, S.smallSize)
    S.rowWidth = db.auraWidthSpace or 141
    S.separateRowWidth = db.auraWidthSpaceSeparate and true or false
    S.rowWidthFocus = db.auraWidthSpaceFocus or S.rowWidth
    S.hGap = db.targetAndFocusHorizontalGap or 4
    S.vGap = db.targetAndFocusVerticalGap or 4
    S.typeGap = db.auraTypeGap or 4
    S.offsetX = db.targetAndFocusAuraOffsetX or 0
    S.offsetY = db.targetAndFocusAuraOffsetY or 0
    S.importantFirst = db.importantAurasFirst ~= false
    S.purgeFirst = db.purgeableAurasFirst and true or false
    S.maxBuffs = Clamp(db.maxTargetBuffs or MAX_BUFFS_PER_GROUP, 1, MAX_BUFFS_PER_GROUP)
    S.maxDebuffs = Clamp(db.maxTargetDebuffs or MAX_DEBUFFS_PER_GROUP, 1, MAX_DEBUFFS_PER_GROUP)

    S.enlargedScale = db.enlargedAuraSize or 1.2

    S.importantColor = { GetColor("auraImportantGlowColor", 1, 0.5, 0, 1) }
    S.whitelistImportantColor = { GetColor("auraWhitelistImportantGlowColor", 0, 1, 0, 1) }
    S.enlargedColor = { GetColor("auraEnlargedGlowColor", 1, 0.5, 0, 1) }
    S.defensiveColor = { GetColor("auraDefensiveGlowColor", 1, 0.662, 0.945, 1) }
    S.ccColor = { GetColor("auraCCGlowColor", 1, 0.874, 0, 1) }

    S.stackScale = db.auraStackSize or 1
    S.stackFont = H.AuraFont(db.auraStackFontEnabled, db.auraStackFont, db.auraStackFontOutline)
    S.timerFont = H.AuraFont(db.auraTimerFontEnabled, db.auraTimerFont, db.auraTimerFontOutline)
    S.durationFontKey = db.changeBuffDurationFont and (tostring(db.buffDurationFont) .. "|" .. tostring(db.buffDurationFontSize) .. "|" .. tostring(db.buffDurationFontOutline) .. "|" .. tostring(db.buffDurationFontShadow) .. "|" .. tostring(db.useSlugFonts)) or nil
    S.showCdText = db.showAuraCdText
    S.playerDurations = CVarCallbackRegistry:GetCVarValueBool("buffDurations")
    S.playerDurationOnIcon = db.playerAuraDurationOnIcon and true or false
    S.onIconDurationAnchor = db.playerAuraOnIconDurationAnchor or "BOTTOM"
    S.onIconDurationSize = db.playerAuraOnIconDurationSize or 1
    S.onIconDurationX = db.playerAuraOnIconDurationXPos or 0
    S.onIconDurationY = db.playerAuraOnIconDurationYPos or 0
    S.onIconStackAnchor = db.playerAuraOnIconStackAnchor or "TOPRIGHT"
    S.onIconStackSize = db.playerAuraOnIconStackSize or 1
    S.onIconStackX = db.playerAuraOnIconStackXPos or 0
    S.onIconStackY = db.playerAuraOnIconStackYPos or 0
    S.cdTextScale = db.auraCdTextSize or 0.55
    S.cdTextOnlyMine = db.auraCdTextOnlyMine
    S.hideLongTimers = db.auraHideLongDurationText and true or false
    S.hideTooltips = db.hideUnitframeAuraTooltips
    S.increaseStrata = db.increaseAuraStrata
    S.removeDebuffBorder = db.removeDebuffColorBorder
    S.pixelBorder = ((db.noPortraitModes and db.noPortraitPixelBorder) or db.pixelBorderAuras) and true or false
    S.darkBorder = (db.darkModeUi and db.darkModeUiAura) and true or false
    if S.masqueLib == nil then
        S.masqueLib = db.enableMasque and LibStub("Masque", true) or false
        S.masqueGroups = {}
        if not S.masqueLib and db.enableMasque and not C_AddOns.IsAddOnLoaded("Masque") then
            S.masqueLib = nil
        end
    end
    S.masque = S.masqueLib or nil
    S.legacyBorder = db.auraLegacyBorder and true or false
    S.bronzeBorder = BBF.BronzeBuffsActive()
    if S.pixelBorder then
        S.darkColor = 0
    elseif S.darkBorder then
        S.darkColor = db.darkModeColor or 1
    else
        S.darkColor = 1
    end
    S.purgeGlowAlways = db.displayDispelGlowAlways
    S.shortDuration = db.auraShortDuration
    H.RefreshOwnPurgeTypes(S)
    S.hidePurge = db.hidePurgeTexture and true or false
    S.purgeOnFriendly = db.showPurgeTextureOnFriendly and true or false
    S.purgeColor = { GetColor("purgeTextureColorRGB", 0, 0.92, 1, 0.85) }
    S.recolorPurge = db.changePurgeTextureColor
    S.hdPurgeGlow = db.hdPurgeGlow and true or false
    S.purgeOverDark = db.purgeGlowOverDarkBorder and true or false
    S.smallGlow = db.auraSmallGlow and true or false
    S.pandemicColor = { GetColor("auraPandemicGlowColor", 1, 0, 0, 1) }
    S.timerColor = db.auraTimerColor
    S.timerBaseColor = { GetColor("auraTimerBaseColor", 1, 0.82, 0, 1) }
    S.timerLowColor = { GetColor("auraTimerLowColor", 1, 0.1, 0.1, 1) }
    S.expiryThreshold = db.auraTimerLowThreshold or 6
    S.timerHighColor = { GetColor("auraTimerHighColor", 1, 1, 1, 1) }
    S.timerHighThreshold = db.auraTimerHighThreshold or 30
    S.playerCooldown = db.addCooldownFramePlayerAuras

    if db.playerAuraDurationColor then
        local c = S.durationColor
        local r, g, b, a = GetColor("playerAuraDurationColorRGB", 1, 1, 1, 1)
        if not c or c.r ~= r or c.g ~= g or c.b ~= b or c.a ~= a then
            S.durationColor = CreateColor(r, g, b, a)
            S.durationCurve = nil
        end
    elseif S.durationColor then
        S.durationColor = nil
        S.durationCurve = nil
    end

    local sortKey = db.auraSortMethod or "blizzard"
    if sortKey == "blizzard" then sortKey = "default" end
    S.sort = SORT_METHODS[sortKey] or SORT_METHODS.default

    local playerSortKey = db.playerAuraSortMethod or "blizzard"
    if playerSortKey == "blizzard" then playerSortKey = "stable" end
    S.playerSort = SORT_METHODS[playerSortKey] or SORT_METHODS.stable

    S.target = {
        buffs = db.targetBuffEnable,
        debuffs = db.targetdeBuffEnable,
        buffOnlyMine = db.targetBuffFilterOnlyMe,
        debuffOnlyMine = db.targetdeBuffFilterOnlyMe,
        buffPurgeable = db.targetBuffFilterPurgeable,
        buffImportant = db.targetBuffFilterImportant,
        buffDefensives = db.targetBuffFilterDefensives,
        buffMounts = db.targetBuffFilterMounts,
        debuffCC = db.targetdeBuffFilterCrowdControl,
        debuffDispellable = db.targetdeBuffFilterDispellable,
        debuffDispellableAny = db.targetdeBuffFilterDispellableAny,
        buffShort = db.targetBuffFilterLessMinite,
        debuffShort = db.targetdeBuffFilterLessMinite,
        buffWhitelist = db.targetBuffFilterWatchList,
        debuffWhitelist = db.targetdeBuffFilterWatchList,
        buffBlacklist = db.targetBuffFilterBlacklist,
        debuffBlacklist = db.targetdeBuffFilterBlacklist,

        extras = db.targetAuraGlows,
        importantGlow = db.targetImportantAuraGlow,
        defensiveGlow = db.targetAuraDefensiveGlow,
        ccGlow = db.targetAuraCCGlow,
        purgeGlow = db.targetBuffPurgeGlow,
        pandemicGlow = db.targetdeBuffPandemicGlow,
    }
    S.focus = {
        buffs = db.focusBuffEnable,
        debuffs = db.focusdeBuffEnable,
        buffOnlyMine = db.focusBuffFilterOnlyMe,
        debuffOnlyMine = db.focusdeBuffFilterOnlyMe,
        buffPurgeable = db.focusBuffFilterPurgeable,
        buffImportant = db.focusBuffFilterImportant,
        buffDefensives = db.focusBuffFilterDefensives,
        buffMounts = db.focusBuffFilterMounts,
        debuffCC = db.focusdeBuffFilterCrowdControl,
        debuffDispellable = db.focusdeBuffFilterDispellable,
        debuffDispellableAny = db.focusdeBuffFilterDispellableAny,
        buffShort = db.focusBuffFilterLessMinite,
        debuffShort = db.focusdeBuffFilterLessMinite,
        buffWhitelist = db.focusBuffFilterWatchList,
        debuffWhitelist = db.focusdeBuffFilterWatchList,
        buffBlacklist = db.focusBuffFilterBlacklist,
        debuffBlacklist = db.focusdeBuffFilterBlacklist,

        extras = db.focusAuraGlows,
        importantGlow = db.focusImportantAuraGlow,
        defensiveGlow = db.focusAuraDefensiveGlow,
        ccGlow = db.focusAuraCCGlow,
        purgeGlow = db.focusBuffPurgeGlow,
        pandemicGlow = db.focusdeBuffPandemicGlow,
    }

    if S.target.buffMounts or S.focus.buffMounts then
        H.RefreshMountSpells()
    end

    local friendlyFoeFilters = {
        buffs             = "BuffEnable",
        debuffs           = "deBuffEnable",
        buffBlacklist     = "BuffFilterBlacklist",
        buffImportant     = "BuffFilterImportant",
        buffDefensives    = "BuffFilterDefensives",
        buffShort         = "BuffFilterLessMinite",
        buffPurgeable     = "BuffFilterPurgeable",
        debuffBlacklist   = "deBuffFilterBlacklist",
        debuffCC          = "deBuffFilterCrowdControl",
        debuffShort       = "deBuffFilterLessMinite",
    }
    for _, unit in ipairs({ "target", "focus" }) do
        local settings = S[unit]
        for field, key in pairs(friendlyFoeFilters) do
            settings[field .. "Enemy"] = db[unit .. key .. "Enemy"]
            settings[field .. "Friendly"] = db[unit .. key .. "Friendly"]
        end
        settings.debuffDispellableEnemy = nil
        settings.debuffDispellableFriendly = true
    end

    S.player = {
        buffs = db.PlayerAuraFrameBuffEnable,
        debuffs = db.PlayerAuraFramedeBuffEnable,
        buffWhitelist = db.PlayerAuraFrameBuffFilterWatchList,
        debuffWhitelist = db.PlayerAuraFramedeBuffFilterWatchList,
        buffBlacklist = db.playerBuffFilterBlacklist,
        debuffBlacklist = db.playerdeBuffFilterBlacklist,
        buffImportant = db.PlayerAuraFrameBuffFilterImportant,
        buffDefensives = db.PlayerAuraFrameBuffFilterDefensives,
        debuffCC = db.PlayerAuraFramedeBuffFilterCrowdControl,
        buffShort = db.PlayerAuraFrameBuffFilterLessMinite,
        debuffShort = db.PlayerAuraFramedeBuffFilterLessMinite,

        extras = db.playerAuraGlows,
        importantGlow = db.playerAuraImportantGlow,
        defensiveGlow = db.playerAuraDefensiveGlow,
        ccGlow = db.playerAuraCCGlow,
        purgeGlow = db.showPurgeTextureOnSelf,
    }

    S.prd = {
        buffs = true,
        buffWhitelist = db.prdBuffFilterWatchList,
        buffBlacklist = db.prdBuffFilterBlacklist,
        buffImportant = db.prdBuffFilterImportant,
        buffDefensives = db.prdBuffFilterDefensives,
        buffShort = db.prdBuffFilterLessMinite,
        buffOnlyMine = db.prdBuffFilterOnlyMe,

        extras = db.playerAuraGlows,
        importantGlow = db.playerAuraImportantGlow,
        defensiveGlow = db.playerAuraDefensiveGlow,
    }
    S.prdOn = H.PrdOn()
    S.prdScale = db.prdAuraScale or 1
    S.prdX = db.prdAuraXPos or 0
    S.prdY = db.prdAuraYPos or 0
    S.prdPerRow = db.prdAuraRowAmount or 6
    S.prdLimit = db.prdAuraLimit or 6
    S.prdAlign = string.upper(db.prdAuraAlign or "Center")

    S.buffsCollapsed = db.playerBuffsCollapsed and not db.hideAuraCollapseButton

    S.playerSpacingX = (db.playerAuraSpacingX or 0) -5
    S.playerSpacingY = db.playerAuraSpacingY or 0
    local playerFiltering = db.playerAuraFiltering and db.enablePlayerBuffFiltering and true or false
    if not playerFiltering and S.masque then
        S.player = { buffs = true, debuffs = true }
    end
    S.playerAurasOn = (playerFiltering or S.masque) and true or false
    S.showFilteredIcon = db.showHiddenAurasIcon and playerFiltering
        and db.PlayerAuraFrameBuffEnable and true or false
    S.filteredDirection = db.hiddenIconDirection or "BOTTOM"
    S.clickthroughPlayerAuras = db.clickthroughPlayerAuras

    targetStaticCastbar = db.targetStaticCastbar
    targetDetachCastbar = db.targetDetachCastbar
    focusStaticCastbar = db.focusStaticCastbar
    focusDetachCastbar = db.focusDetachCastbar
    targetCastBarXPos = db.targetCastBarXPos or 0
    targetCastBarYPos = db.targetCastBarYPos or 0
    focusCastBarXPos = db.focusCastBarXPos or 0
    focusCastBarYPos = db.focusCastBarYPos or 0
    targetToTCastbarAdjustment = db.targetToTCastbarAdjustment
    focusToTCastbarAdjustment = db.focusToTCastbarAdjustment
    targetToTAdjustmentOffsetY = db.targetToTAdjustmentOffsetY or 0
    focusToTAdjustmentOffsetY = db.focusToTAdjustmentOffsetY or 0
    buffsOnTopReverseCastbarMovement = db.buffsOnTopReverseCastbarMovement
    S.generation = (S.generation or 0) + 1
end

local neverSecretCache = {}

local function IsNeverSecret(spellID)
    local cached = neverSecretCache[spellID]
    if cached == nil then
        cached = C_Secrets.GetSpellAuraSecrecy(spellID) == Enum.SecrecyLevel.NeverSecret
        neverSecretCache[spellID] = cached
    end
    return cached
end

function BBF.CanFilterBySpellID(unit, isHelpful)
    local assist
    if S.primeReaction then
        assist = S.primeReaction > 4
    elseif unit and UnitExists(unit) then
        if isHelpful and UnitIsPlayerControlledOrGroupMember(unit) then
            return true
        end
        assist = UnitCanAssist("player", unit, true, true) and true or false
    else
        return false
    end
    if isHelpful then
        return assist
    end
    return not assist
end

function BBF.AuraTokensReliable(unit)
    if S.primeReaction then return true end
    if not unit or not UnitExists(unit) then return true end
    local visible = UnitIsVisible(unit)
    if issecretvalue(visible) then return true end
    return visible and true or false
end

function BBF.PartitionSpellList(list)
    local all, neverSecret = {}, {}
    local anyAll, anyNeverSecret = false, false

    if type(list) == "table" then
        for key, entry in pairs(list) do
            local spellID = tonumber(key)
            if spellID and entry then
                local ids = type(entry) == "table" and entry.ids
                for i = 0, ids and #ids or 0 do
                    local id = i == 0 and spellID or ids[i]
                    all[id] = true
                    anyAll = true
                    if IsNeverSecret(id) then
                        neverSecret[id] = true
                        anyNeverSecret = true
                    end
                end
            end
        end
    end

    return all, neverSecret, anyAll, anyNeverSecret
end

local listCache = {
    blacklist = { all = {}, ns = {}, mine = {}, mineNS = {} },
    whitelist = { all = {}, rest = {}, plain = {}, pandemic = {}, mineRest = {},
                  important = {}, importantPlain = {} },
}

local mergeCache = setmetatable({}, { __mode = "k" })

local function MergeSpellSets(a, b)
    if not a then return b end
    if not b then return a end

    local byB = mergeCache[a]
    if not byB then
        byB = setmetatable({}, { __mode = "k" })
        mergeCache[a] = byB
    end

    local merged = byB[b]
    if not merged then
        merged = {}
        for id in pairs(a) do merged[id] = true end
        for id in pairs(b) do merged[id] = true end
        byB[b] = merged
    end
    return merged
end

local function FlaggedSubset(list, flag)
    local flagged, any = {}, false
    for key, entry in pairs(list or {}) do
        local spellID = tonumber(key)
        if spellID and type(entry) == "table" and entry[flag] then
            flagged[spellID] = true
            any = true
            for _, id in ipairs(entry.ids or {}) do
                flagged[id] = true
            end
        end
    end
    return flagged, any
end

local function SplitByFlag(set, flagged)
    local yes, no = {}, {}
    for id in pairs(set) do
        if flagged[id] then yes[id] = true else no[id] = true end
    end
    return yes, no
end

local function ListSignature(list, parts)
    if type(list) ~= "table" then return end
    for key, entry in pairs(list) do
        local flags = ""
        if type(entry) == "table" then
            flags = (entry.showMine and "m" or "") .. (entry.onlyMine and "o" or "")
                .. (entry.pandemic and "p" or "") .. (entry.important and "i" or "")
                .. (entry.enlarged and "e" or "")
                .. (entry.onlyEnlargeMine and "E" or "") .. (entry.onlyImportantMine and "I" or "")
        elseif not entry then
            flags = "-"
        end
        parts[#parts + 1] = tostring(key) .. flags
    end
end

local function SpellListsSignature()
    local parts = {}
    for _, list in ipairs({
        BetterBlizzFramesDB.auraBlacklist, BetterBlizzFramesDB.auraWhitelist,
    }) do
        ListSignature(list, parts)
        parts[#parts + 1] = "\n"
    end
    return table.concat(parts, ",")
end

local function RefreshSpellLists()
    local signature = SpellListsSignature()
    if listCache.signature == signature then return end
    listCache.signature = signature
    listCache.generation = (listCache.generation or 0) + 1

    wipe(mergeCache)

    local bl, blNS, blAny = BBF.PartitionSpellList(BetterBlizzFramesDB.auraBlacklist)
    local wl, _, wlAny = BBF.PartitionSpellList(BetterBlizzFramesDB.auraWhitelist)

    local showMine, hasShowMine = FlaggedSubset(BetterBlizzFramesDB.auraBlacklist, "showMine")
    local blShowMine, blMine = SplitByFlag(bl, showMine)
    local blShowMineNS, blMineNS = SplitByFlag(blNS, showMine)

    local onlyMine, hasOnlyMine = FlaggedSubset(BetterBlizzFramesDB.auraWhitelist, "onlyMine")
    local important = FlaggedSubset(BetterBlizzFramesDB.auraWhitelist, "important")

    local enlarged = FlaggedSubset(BetterBlizzFramesDB.auraWhitelist, "enlarged")
    local wlEnlarged, wlNormal = SplitByFlag(wl, enlarged)

    local wlBigImportant, wlBigRest = SplitByFlag(wlEnlarged, important)
    local wlImportant, wlRest = SplitByFlag(wlNormal, important)

    local _, enlargedOthers = SplitByFlag(enlarged, FlaggedSubset(BetterBlizzFramesDB.auraWhitelist, "onlyEnlargeMine"))
    local _, importantOthers = SplitByFlag(important, FlaggedSubset(BetterBlizzFramesDB.auraWhitelist, "onlyImportantMine"))
    local _, wlOthers = SplitByFlag(wl, onlyMine)
    local wlBigOthers, wlNormalOthers = SplitByFlag(wlOthers, enlargedOthers)
    local wlBigImportantPlain, wlBigPlain = SplitByFlag(wlBigOthers, importantOthers)
    local wlImportantPlain, wlPlain = SplitByFlag(wlNormalOthers, importantOthers)

    local pandemic = FlaggedSubset(BetterBlizzFramesDB.auraWhitelist, "pandemic")
    local wlPandemic, wlMineRest = SplitByFlag(wlRest, pandemic)

    listCache.blacklist = {
        all = bl, ns = blNS, any = blAny,
        mine = blMine, mineNS = blMineNS,
        showMine = blShowMine, showMineNS = blShowMineNS,
    }
    listCache.whitelist = {
        all = wl, any = wlAny,
        rest = wlRest,
        plain = wlPlain,
        pandemic = wlPandemic,
        mineRest = wlMineRest,
        important = wlImportant,
        importantPlain = wlImportantPlain,
        enlargedImportant = wlBigImportant,
        enlargedImportantPlain = wlBigImportantPlain,
        enlargedRest = wlBigRest,
        enlargedPlain = wlBigPlain,
        anyOnlyMine = hasOnlyMine,
        anyPandemic = next(wlPandemic) ~= nil,
    }
    listCache.hasShowMine = hasShowMine
end


local DURATION_MINUTES_FROM = 1 + (1.5 * 60)

local function GetPlayerDurationColor(remaining)
    return S.durationColor
        or (remaining >= DURATION_MINUTES_FROM and NORMAL_FONT_COLOR or HIGHLIGHT_FONT_COLOR)
end

local function GetPlayerDurationCurve()
    local curve = S.durationCurve
    if not curve then
        curve = C_CurveUtil.CreateColorCurve()
        curve:SetType(Enum.LuaCurveType.Step)
        if S.durationColor then
            curve:AddPoint(0, S.durationColor)
            curve:AddPoint(DURATION_MINUTES_FROM, S.durationColor)
        else
            curve:AddPoint(0, HIGHLIGHT_FONT_COLOR)
            curve:AddPoint(DURATION_MINUTES_FROM, NORMAL_FONT_COLOR)
        end
        S.durationCurve = curve
    end
    return curve
end

local function ApplyGlowGeometry(texture, anchor, size)
    local inset = math.max(6, size * 0.45) + GLOW_OUTSET
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", anchor, "TOPLEFT", -inset, inset)
    texture:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", inset, -inset)
end

local function GetPurgeMode(style)
    if style.purgeHidden then return nil end
    if style.purgeGlow then return "glow" end
    if style.isPlayer then return nil end
    if style.hdPurgeGlow then return "hd" end
    return "default"
end

function H.GetPurgeAsset(mode, style)
    if mode == "glow" and style.smallGlow then return PURGE_ASSET.small end
    return PURGE_ASSET[mode]
end

H.GLOW_NUDGE = {
    masque = { 0.5, -0.5, -0.5, 1 },
    masquePlayer = { 0.5, -0.5, 0, 0.5 },
    default = { 1, -1, -1, 1 },
    defaultPlayer = { 0.5, -0.5, -1, 1 },
}

function H.ApplyGlowGeometryFor(texture, anchor, size, button, style, newArt, grow)
    local group = button.bbfMasqueGroup
    local masque = group and not (group.db and group.db.Disabled)
    local nudge = newArt and (masque or not style.pixelBorder)
        and H.GLOW_NUDGE[masque and (style.isPlayer and "masquePlayer" or "masque") or (style.isPlayer and "defaultPlayer" or "default")]
    if not nudge then
        ApplyGlowGeometry(texture, anchor, size)
        return
    end
    local inset = math.max(6, size * 0.45) + GLOW_OUTSET + (grow or 0)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", anchor, "TOPLEFT", -inset + nudge[1], inset + nudge[3])
    texture:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", inset + nudge[2], -inset + nudge[4])
end

function H.DarkGlowGrow(style)
    if style.darkBorder and style.drawBorder and not style.pixelBorder and not style.bronzeBorder then return 1 end
end

function H.SetGlowArt(texture, small)
    local art = small and PURGE_ASSET.small or GLOW_ATLAS
    if texture.bbfArt == art then return end
    texture.bbfArt = art
    if small then
        texture:SetTexture(art)
        texture:SetTexCoord(0, 1, 0, 1)
    else
        texture:SetAtlas(art)
    end
end

local function ApplyPurgeGeometry(texture, anchor, size, mode, button, style)
    if mode ~= "default" then
        local newArt = mode == "hd" or style.smallGlow
        local grow = newArt and H.DarkGlowGrow(style)
        H.ApplyGlowGeometryFor(texture, anchor, size, button, style, newArt, grow and (style.purgeOverDark and grow or -grow))
        return
    end
    local inset = size * STEALABLE_INSET_RATIO
    local lift = 0
    if button.bbfMasqueGroup or style.pixelBorder then
        inset = inset + 1.5
        lift = 0.5
    end
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", anchor, "TOPLEFT", -inset, inset + lift)
    texture:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", inset, -inset + lift)
end

local function ApplyPurgeArt(texture, mode, recolor)
    texture:SetBlendMode(mode == "default" and "ADD" or "BLEND")
    texture:SetDesaturated(mode ~= "default" and recolor and true or false)
end

local function ApplyBorderArt(texture, pixelBorder, bronzeBorder)
    if pixelBorder then
        texture:SetAtlas(PIXEL_BORDER_ATLAS)
        texture:SetDesaturated(true)
    elseif bronzeBorder then
        texture:SetAtlas(BBF.BRONZE_BUFF_ATLAS)
        texture:SetDesaturated(false)
    else
        texture:SetAtlas(BORDER_ATLAS)
        texture:SetDesaturated(false)
    end
end

local function ApplyBorderGeometry(texture, anchor, pixelBorder, borderInset, bronzeBorder)
    if bronzeBorder then
        BBF.PlaceBronzeBuffBorder(texture, anchor)
        return
    end
    local inset = pixelBorder and PIXEL_BORDER_INSET or (borderInset or BORDER_INSET)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", anchor, "TOPLEFT", -inset, inset)
    texture:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", inset, -inset)
end

local function DispelBorderUsesOwnArt(style)
    return (style.pixelBorder or style.legacyBorder) and true or false
end

local function GetDispelBorderStyle(style)
    local styles = Enum.CustomAuraButtonDispelTypeTextureStyle
    if DispelBorderUsesOwnArt(style) then
        return styles.PreserveAsset
    end
    return style.showDispelType and styles.BorderWithIcon or styles.Border
end

local function ApplyDispelBorderArt(texture, style)
    if style.pixelBorder then
        ApplyBorderArt(texture, true)
    elseif style.legacyBorder then
        texture:SetDesaturated(false)
        texture:SetTexture(LEGACY_BORDER.texture)
        texture:SetTexCoord(LEGACY_BORDER.left, LEGACY_BORDER.right, LEGACY_BORDER.top, LEGACY_BORDER.bottom)
    else
        texture:SetDesaturated(false)
        texture:SetAtlas(DEFAULT_DISPEL_BORDER_ATLAS, TextureKitConstants.IgnoreAtlasSize)
    end
end

local function ApplyDispelBorderGeometry(texture, anchor, style)
    if style.pixelBorder then
        ApplyBorderGeometry(texture, anchor, true)
        return
    end

    local inset = (style.legacyBorder and 1
        or (style.iconSize or style.size or PLAYER_AURA_ICON) * DISPEL_BORDER_INSET_RATIO)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", anchor, "TOPLEFT", -inset, inset)
    texture:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", inset, -inset)
end

local DISPEL_TYPE_KEYS = {
    "None", "Magic", "Curse", "Disease", "Poison", "Bleed", "Enrage",
}

local function UniformDispelMap(value)
    local map = {}
    for _, key in ipairs(DISPEL_TYPE_KEYS) do map[key] = value end
    return map
end

H.dispelWhite = CreateColor(1, 1, 1, 1)
H.dispelClear = CreateColor(1, 1, 1, 0)

function H.AddCustomAssetTexture(button, texture, options, asset, assetMap, color)
    if not Enum.SecretCapability then
        options.style = Enum.CustomAuraButtonDispelTypeTextureStyle.CustomAsset
        options.customDispelAssetMap = assetMap
        options.customDispelColorMap = color and UniformDispelMap(color)
        button:AddDispelTypeTexture(texture, options)
        return
    end
    if C_Texture.GetAtlasInfo(asset) then
        texture:SetAtlas(asset)
    else
        texture:SetTexture(asset)
        texture:SetTexCoord(0, 1, 0, 1)
    end
    local colorMap = {}
    for _, key in ipairs(DISPEL_TYPE_KEYS) do
        colorMap[key] = assetMap[key] and (color or H.dispelWhite) or H.dispelClear
    end
    options.style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
    options.customDispelColorMap = colorMap
    button:AddDispelTypeTexture(texture, options)
end

local function ApplyDispelRegistrations(button, style)
    local borderStyle = (button.bbfDispel and not style.removeDebuffBorder and not style.glow)
        and (button.bbfMasqueBorder and Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset or GetDispelBorderStyle(style)) or nil
    local ownBorderOn = (button.bbfBorder and style.drawBorder) and true or false
    local ownBorderHarmful = (ownBorderOn and style.removeDebuffBorder) and true or false
    local purgeMode = button.bbfPurgeGlow and GetPurgeMode(style) or nil
    local purgeAsset = purgeMode and H.GetPurgeAsset(purgeMode, style)

    local pc = style.recolorPurge and style.purgeColor or nil
    local signature = string.format("%s|%s|%s|%s|%s|%s|%s|%s|%s",
        tostring(borderStyle), tostring(ownBorderOn), tostring(purgeAsset),
        tostring(style.purgeGlowAlways), tostring(style.purgeFriendly),
        tostring(style.purgeEnrage) .. tostring(style.ownPurgeKey),
        pc and string.format("%.3f,%.3f,%.3f,%.3f", pc[1], pc[2], pc[3], pc[4] or 1) or "false",
        tostring(style.darkColor), tostring(ownBorderHarmful) .. tostring(style.bronzeBorder) .. tostring(style.purgeOverDark))
    if button.bbfDispelSignature == signature then return end
    button.bbfDispelSignature = signature

    button:ClearDispelTypeTextures()

    local purgeMap
    if purgeMode then
        local asset = { asset = purgeAsset }
        purgeMap = UniformDispelMap(asset)
        if style.isPlayer then
            purgeMap = { Magic = asset }
        elseif not style.canSoothe then
            purgeMap.Enrage = nil
        end
        if not style.isPlayer and not style.purgeGlowAlways and not style.purgeFriendly then
            for key in pairs(purgeMap) do
                if not style.ownPurgeTypes[key] then purgeMap[key] = nil end
            end
        end
    end

    local yieldToPurge = purgeMap and style.purgeOverDark and H.DarkGlowGrow(style)
        and (purgeMode == "hd" or purgeAsset == PURGE_ASSET.small)

    if button.bbfBorder then
        if ownBorderOn then
            local c = style.darkColor or 1
            local borderAsset = style.pixelBorder and PIXEL_BORDER_ATLAS or style.bronzeBorder and BBF.BRONZE_BUFF_ATLAS or BORDER_ATLAS
            local borderMap = UniformDispelMap({ asset = borderAsset })
            if yieldToPurge then
                for key in pairs(purgeMap) do
                    if key ~= "None" or style.purgeEnrage then borderMap[key] = nil end
                end
            end
            H.AddCustomAssetTexture(button, button.bbfBorder, {
                showWhenHarmful = ownBorderHarmful,
                showWhenHelpful = true,
                showWithoutDispelType = not (yieldToPurge and style.purgeEnrage),
            }, borderAsset, borderMap, CreateColor(c, c, c, 1))
        else
            button.bbfBorder:Hide()
        end
    end

    if button.bbfDispel then
        if borderStyle then
            button:AddDispelTypeTexture(button.bbfDispel, {
                style = borderStyle,
                showWhenHarmful = true,
                showWhenHelpful = false,
                showWithoutDispelType = true,
            })
        else
            button.bbfDispel:Hide()
        end
    end

    if button.bbfPurgeGlow then
        if purgeMode then
            ApplyPurgeArt(button.bbfPurgeGlow, purgeMode, style.recolorPurge)

            local showWithoutDispelType = style.purgeEnrage

            local purgeColor
            local purgeAlpha = 1
            if style.recolorPurge then
                local c = style.purgeColor
                purgeAlpha = c[4] or 1
                purgeColor = CreateColor(c[1], c[2], c[3], purgeAlpha)
            end
            button.bbfPurgeGlow:SetAlpha(purgeAlpha)

            H.AddCustomAssetTexture(button, button.bbfPurgeGlow, {
                showWhenHarmful = false,
                showWhenHelpful = true,
                showWithoutDispelType = showWithoutDispelType and true or false,
            }, purgeAsset, purgeMap, purgeColor)
        else
            button.bbfPurgeGlow:Hide()
        end
    end
end

local function ApplyPandemicRegistration(button, style)
    local pandemic = button.bbfPandemicGlow
    if not pandemic then return end

    if style.pandemicGlow then
        local c = style.pandemicColor
        if c then
            pandemic:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
        end
        pandemic:SetAlpha(1)
        if not button.bbfPandemicRegistered then
            button.bbfPandemicRegistered = true
            button:AddPandemicRegion(pandemic)
        end
    elseif button.bbfPandemicRegistered then
        pandemic:SetAlpha(0)
    end
end

function H.AuraFont(enabled, name, outline)
    local db = BetterBlizzFramesDB
    if enabled then
        local path = name and LibStub("LibSharedMedia-3.0"):Fetch("font", name, true)
        if path or outline then
            return { path, outline }
        end
        return nil
    end
    if db.changeAllFontsIngame and db.allIngameFont then
        local path = LibStub("LibSharedMedia-3.0"):Fetch("font", db.allIngameFont, true)
        if path then
            return { path }
        end
    end
end

function H.ApplyAuraFont(text, font)
    if not text then return end
    local base = text.bbfAuraFont
    if not font then
        if base then
            text.bbfAuraFont = nil
            text:SetFont(base[1], base[2], base[3])
        end
        return
    end
    if not base then
        base = { text:GetFont() }
        text.bbfAuraFont = base
    end
    BBF.SetFont(text, font[1] or base[1], base[2], font[2] or base[3])
end

local function ApplyDurationFont(timer, style)
    local base = timer.bbfBaseFont
    if not base then return end
    local font = style.timerFont
    if style.durationFontKey or timer.bbfOgShadow then
        BBF.SetFontShadow(timer, style.durationFontKey and "buffDurationFontShadow")
    end
    BBF.SetFont(timer, BBF.BuffDurationFontOverride(font and font[1] or base[1], base[2], font and font[2] or (style.durationOutline and "OUTLINE") or base[3]))
end

function H.PlacePlayerDuration(timer, anchor, style)
    local scale = style.durationScale
    timer:SetScale(scale)
    timer:ClearAllPoints()
    timer:SetPoint(style.durationPoint, anchor, style.durationRelativePoint,
        style.durationXOffset / scale, style.durationYOffset / scale)
end

function H.PlacePlayerStack(count, anchor, style)
    count:ClearAllPoints()
    count:SetPoint(style.stackPoint, anchor, style.stackPoint, style.stackXOffset, style.stackYOffset)
end

local function ApplyCountdownFormatter(cooldown, style)
    if not cooldown or not cooldown.SetCountdownFormatter then return end

    local hide = style.hideLongTimers and true or false
    local lowColor = style.timerColor and style.timerLowColor or nil
    if not hide and not lowColor then
        if cooldown.bbfFormatterKey then
            cooldown.bbfFormatterKey = nil
            cooldown:SetCountdownFormatter(nil)
        end
        return
    end

    local formatter, key = BBF.GetTimerFormatter(lowColor, lowColor and style.expiryThreshold or 0, false, hide, nil, lowColor and style.timerHighThreshold, style.timerHighColor)
    if cooldown.bbfFormatterKey == key then return end
    cooldown.bbfFormatterKey = key
    cooldown:SetCountdownFormatter(formatter)
end

function H.EnsureButtonRegions(button, style)
    local overlay = button.bbfOverlay
    if not overlay then return end
    if style.drawBorder and not button.bbfBorder then
        local ownBorder = overlay:CreateTexture(nil, "OVERLAY", nil, 5)
        ApplyBorderArt(ownBorder, style.pixelBorder, style.bronzeBorder)
        ownBorder:Hide()
        button.bbfBorder = ownBorder
    end
    if button.bbfHarmful and not style.removeDebuffBorder and not button.bbfDispel then
        local dispel = overlay:CreateTexture(nil, "OVERLAY", nil, 6)
        ApplyDispelBorderArt(dispel, style)
        dispel:Hide()
        button.bbfDispel = dispel
    end
    if style.glow and not button.bbfGlow then
        local glow = overlay:CreateTexture(nil, "OVERLAY", nil, 7)
        glow:SetAtlas(GLOW_ATLAS)
        glow:SetDesaturated(true)
        button.bbfGlow = glow
    end
    if style.pandemicGlow and not button.bbfPandemicGlow then
        local pandemic = overlay:CreateTexture(nil, "OVERLAY", nil, 7)
        pandemic:SetAtlas(GLOW_ATLAS)
        pandemic:SetDesaturated(true)
        pandemic:Hide()
        button.bbfPandemicGlow = pandemic
    end
    if not button.bbfHarmful and not button.bbfPurgeGlow and GetPurgeMode(style) then
        local purge = overlay:CreateTexture(nil, "OVERLAY", nil, 6)
        purge:Hide()
        button.bbfPurgeGlow = purge
    end
end

function H.ApplyIconMask(button, icon, on)
    local mask
    if on == "bronze" then
        mask = button.bbfBronzeMask or BBF.CreateBronzeBuffMask(button, icon)
    elseif on then
        mask = button.bbfIconMask
        if not mask then
            mask = button:CreateMaskTexture()
            mask:SetTexture("Interface\\Common\\common-iconmask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetPoint("TOPLEFT", icon, "TOPLEFT", -0.5, 0.5)
            mask:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0.5, -0.5)
            button.bbfIconMask = mask
        end
    end
    local current = button.bbfIconMasked
    if current == mask then return end
    button.bbfIconMasked = mask
    for _, texture in ipairs({ icon, button.bbfEnchantIcon }) do
        if current then texture:RemoveMaskTexture(current) end
        if mask then texture:AddMaskTexture(mask) end
    end
end

local function ApplyMutableStyle(button, style)
    local size = style.size
    local iconAnchor = button.bbfIcon or button
    H.EnsureButtonRegions(button, style)

    if style.isPlayer then
        button:SetSize(style.buttonWidth, style.buttonHeight)
        if button.bbfSkin then
            button.bbfSkin:ClearAllPoints()
            button.bbfSkin:SetSize(PLAYER_AURA_ICON, PLAYER_AURA_ICON)
            button.bbfSkin:SetPoint(style.iconPoint, button, style.iconPoint)
            button.bbfSkin.bbfSize = PLAYER_AURA_ICON
        elseif button.bbfIcon then
            button.bbfIcon:ClearAllPoints()
            button.bbfIcon:SetSize(PLAYER_AURA_ICON, PLAYER_AURA_ICON)
            button.bbfIcon:SetPoint(style.iconPoint, button, style.iconPoint)
        end
        if button.bbfTimer then
            H.PlacePlayerDuration(button.bbfTimer, iconAnchor, style)
            button.bbfTimer:SetShown(style.showTimerText)
            ApplyDurationFont(button.bbfTimer, style)
            if button.bbfDurationCurve ~= style.durationCurve then
                button.bbfDurationCurve = style.durationCurve
                button:SetDurationText(button.bbfTimer, {
                    textColor = {
                        curve = style.durationCurve,
                        property = Enum.DurationTextBindingProperty.RemainingDuration,
                    },
                })
            end
        end
        if button.bbfCount then
            H.PlacePlayerStack(button.bbfCount, iconAnchor, style)
        end
    else
        button:SetSize(size, size)
        if button.bbfSkin then
            button.bbfSkin:SetSize(size, size)
            button.bbfSkin.bbfSize = size
        end
    end

    if not style.isPlayer then
        ApplyCountdownFormatter(button.bbfCooldown, style)

        if button.bbfTimer then
            button.bbfTimer:SetScale(style.cdTextScale or 0.55)
            H.ApplyAuraFont(button.bbfTimer, style.timerFont)
            if style.timerColor then
                local c = style.timerBaseColor
                button.bbfTimer:SetTextColor(c[1], c[2], c[3], c[4] or 1)
            end
        end
    end

    if button.bbfCount then
        button.bbfCount:SetScale(style.stackScale or 1)
        H.ApplyAuraFont(button.bbfCount, style.stackFont)
    end

    if button.bbfGlow then
        H.SetGlowArt(button.bbfGlow, style.smallGlow)
        H.ApplyGlowGeometryFor(button.bbfGlow, iconAnchor, size, button, style, style.smallGlow, style.smallGlow and H.DarkGlowGrow(style))
        local color = style.glowColor
        if color then
            button.bbfGlow:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
        end
        button.bbfGlow:SetShown(style.glow and true or false)
    end

    if button.bbfPurgeGlow then
        ApplyPurgeGeometry(button.bbfPurgeGlow, iconAnchor, size, GetPurgeMode(style), button, style)
    end

    if button.bbfPandemicGlow then
        H.SetGlowArt(button.bbfPandemicGlow, style.smallGlow)
        H.ApplyGlowGeometryFor(button.bbfPandemicGlow, iconAnchor, size, button, style, style.smallGlow, style.smallGlow and H.DarkGlowGrow(style))
        ApplyPandemicRegistration(button, style)
    end

    if button.bbfBorder then
        ApplyBorderGeometry(button.bbfBorder, iconAnchor, style.pixelBorder, style.borderInset, style.bronzeBorder)
    end
    if button.bbfDispel then
        local hadMasqueBorder = button.bbfMasqueBorder
        if not (button.bbfMasqueGroup and BBF.ApplyMasqueAuraBorder(button)) then
            if hadMasqueBorder then
                ApplyDispelBorderArt(button.bbfDispel, style)
            end
            ApplyDispelBorderGeometry(button.bbfDispel, iconAnchor, style)
        end
    end
    ApplyDispelRegistrations(button, style)

    if button.bbfIcon and not button.bbfSkin then
        if style.cropIcon then
            button.bbfIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        else
            button.bbfIcon:SetTexCoord(0, 1, 0, 1)
        end
        H.ApplyIconMask(button, button.bbfIcon, style.iconMask)
    end

    if style.clickthrough then
        button:SetCancelAuraButtons(nil)
    else
        button:SetCancelAuraButtons("RightButtonUp")
    end

    button:SetHideTooltipInCombat(style.hideTooltips and true or false)

    if not InCombatLockdown() then
        button:SetMouseMotionEnabled(not style.hideTooltips)
    end

    if button.bbfMasqueGroup and not pcall(button.bbfMasqueGroup.ReSkin, button.bbfMasqueGroup, button.bbfSkin) then
        button.bbfMasqueGroup = nil
    end
end

function BBF.GetAuraMasqueGroup(groupName)
    if not S.masque then return nil end
    local group = S.masqueGroups[groupName]
    if not group then
        group = S.masque:Group("Better|cff00c0ffBlizz|rFrames", groupName)
        S.masqueGroups[groupName] = group
        if group.RegisterCallback then
            group:RegisterCallback(function()
                BBF.RestyleAuraButtons(true)
                BBF.StyleToggleAuraIcon()
            end)
        end
    end
    return group
end

function BBF.ApplyMasqueAuraBorder(button)
    local dispel, frame, group = button.bbfDispel, button.bbfSkin, button.bbfMasqueGroup
    button.bbfMasqueBorder = nil
    if not dispel or not frame or not group or not S.masque or not S.masque.GetSkin then return false end
    local db = group.db
    if not db or db.Disabled then return false end
    local skin = S.masque:GetSkin(db.SkinID)
    if type(skin) ~= "table" then return false end

    local spec
    local layers = { skin.DebuffBorder, type(skin.Border) == "table" and skin.Border.Debuff or skin.Border, skin.Normal }
    for i = 1, 3 do
        local layer = layers[i]
        local typed = type(layer) == "table" and (layer.Debuff or layer.Aura or layer) or nil
        if type(typed) == "table" and not typed.Hide and (typed.Texture or typed.Atlas) then
            spec = typed
            break
        end
    end
    if not spec then return false end

    local scale = (frame.bbfSize or 36) / 36
    if spec.Atlas then
        dispel:SetAtlas(spec.Atlas)
    else
        dispel:SetTexture(spec.Texture)
    end
    local coords = spec.TexCoords
    if type(coords) == "table" then
        dispel:SetTexCoord(coords[1] or 0, coords[2] or 1, coords[3] or 0, coords[4] or 1)
    else
        dispel:SetTexCoord(0, 1, 0, 1)
    end
    dispel:SetBlendMode(spec.BlendMode or "BLEND")
    dispel:SetDesaturated(true)
    dispel:ClearAllPoints()
    if spec.SetAllPoints then
        dispel:SetAllPoints(frame)
    else
        dispel:SetSize((spec.Width or 36) * scale, (spec.Height or 36) * scale)
        local point = spec.Point or "CENTER"
        dispel:SetPoint(point, frame, spec.RelPoint or point, (spec.OffsetX or 0) * scale, (spec.OffsetY or 0) * scale)
    end
    button.bbfMasqueBorder = true
    return true
end

local function InitAuraButton(button, style, host, harmful, masqueType)
    local masqueGroup = host and BBF.GetAuraMasqueGroup(host.isPlayer and (harmful and "Player Debuffs" or "Player Buffs")
        or (host.unit == "focus" and "Focus" or "Target") .. (harmful and " Debuffs" or " Buffs"))

    local skin = masqueGroup and CreateFrame("Frame", nil, button)
    local icon = (skin or button):CreateTexture(nil, "BACKGROUND")
    if skin then
        skin.bbfSize = style.isPlayer and PLAYER_AURA_ICON or style.size
        skin:SetSize(skin.bbfSize, skin.bbfSize)
        if not style.isPlayer then
            skin:SetPoint("CENTER", button, "CENTER")
        end
        function skin:GetSize()
            return self.bbfSize, self.bbfSize
        end
        icon:SetAllPoints(skin)
        button.bbfSkin = skin
        button.bbfMasqueGroup = masqueGroup
    elseif style.isPlayer then
        icon:SetSize(PLAYER_AURA_ICON, PLAYER_AURA_ICON)
    else
        icon:SetAllPoints(button)
    end
    button.bbfIcon = icon
    button:SetIcon(icon)
    if masqueType == "Enchant" and H.IMBUE_WEAPONS then
        H.CreateEnchantIcon(button)
    end

    if not style.isPlayer or style.playerCooldown then
        local cooldown = CreateFrame("Cooldown", nil, skin or button, "CooldownFrameTemplate")
        cooldown:SetMinimumCountdownDuration(0)
        cooldown:SetAllPoints(icon)
        cooldown:SetReverse(true)
        cooldown:SetDrawEdge(true)
        cooldown:SetDrawBling(false)
        if not skin then
            cooldown:SetFrameLevel(button:GetFrameLevel())
        end
        cooldown:SetHideCountdownNumbers(style.isPlayer or not style.showTimerText)
        button.bbfCooldown = cooldown
        button:SetDurationCooldown(cooldown)
    end

    local overlay = button
    if masqueGroup then
        overlay = CreateFrame("Frame", nil, button)
        overlay:SetAllPoints(button)
        overlay:SetFrameLevel(math.max(button.bbfCooldown and button.bbfCooldown:GetFrameLevel() or button:GetFrameLevel(),
            button.bbfSkin:GetFrameLevel()) + 1)
    else
        button:SetFlattensRenderLayers(true)
    end
    button.bbfOverlay = overlay

    local count = overlay:CreateFontString(nil, "OVERLAY",
        style.isPlayer and "NumberFontNormal" or "NumberFontNormalSmall")
    count:SetJustifyH("RIGHT")
    if not style.isPlayer then
        count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 1, 0)
    end
    button.bbfCount = count
    button:SetApplicationCount(count)

    button.bbfHarmful = harmful and true or false

    if style.isPlayer then
        local symbol = overlay:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
        symbol:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
        button.bbfSymbol = symbol
        button:SetDispelTypeText(symbol, {
            showWhenHarmful = true,
            showWhenHelpful = false,
            showWithoutDispelType = false,
        })
    end

    if style.isPlayer then
        local textLayer = overlay
        if masqueGroup then
            textLayer = CreateFrame("Frame", nil, button)
            textLayer:SetAllPoints(button)
            textLayer:SetFrameLevel(overlay:GetFrameLevel() + 1)
        end
        local timer = textLayer:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        timer:SetDrawLayer("OVERLAY", 7)
        button.bbfTimer = timer
        timer.bbfBaseFont = { timer:GetFont() }
    elseif style.showTimerText then
        button.bbfTimer = button.bbfCooldown and button.bbfCooldown:GetCountdownFontString()
    end

    button:SetTooltipAnchorPoint("ANCHOR_BOTTOMLEFT", 0, 0)

    ApplyMutableStyle(button, style)

    if masqueGroup then
        icon.SetParent = function() end
        local ok, err = pcall(masqueGroup.AddButton, masqueGroup, button.bbfSkin, {
            Icon = icon,
            Count = button.bbfCount,
            Cooldown = button.bbfCooldown,
        }, masqueType, true)
        if not ok then
            button.bbfMasqueGroup = nil
            if not S.masqueWarned then
                S.masqueWarned = true
                BBF.Print(string.format(L["Print_Masque_Skin_Failed"], tostring(err)))
            end
        end
    end
end

local F = AuraUtil.AuraFilters

local function BuildFilterString(harmful, tier, cfg, mine)
    local parts = {}

    if harmful then
        parts[#parts + 1] = F.Harmful
        parts[#parts + 1] = F.IncludeNameplateOnly
    else
        parts[#parts + 1] = F.Helpful
    end

    local function AddNormalNegations()
        if harmful then
            if cfg.liveCC then
                parts[#parts + 1] = "!" .. F.CrowdControl
            end
        else
            if cfg.liveImportant then
                parts[#parts + 1] = "!" .. F.Important
            end
            if cfg.liveDefensives then
                parts[#parts + 1] = "!" .. F.BigDefensive
                parts[#parts + 1] = "!" .. F.ExternalDefensive
            end
        end
    end

    if tier == "important" then
        parts[#parts + 1] = F.Important
        if cfg.liveDefensives then
            parts[#parts + 1] = "!" .. F.BigDefensive
            parts[#parts + 1] = "!" .. F.ExternalDefensive
        end
    elseif tier == "bigdef" then
        parts[#parts + 1] = F.BigDefensive
    elseif tier == "extdef" then
        parts[#parts + 1] = "!" .. F.BigDefensive
        parts[#parts + 1] = F.ExternalDefensive
    elseif tier == "cc" then
        parts[#parts + 1] = F.CrowdControl
    else
        AddNormalNegations()
    end

    if HIGHLIGHT_TIERS[tier] then
        if cfg.blacklistMineSplit then
            parts[#parts + 1] = mine and F.Player or ("!" .. F.Player)
        end
    elseif WHITELIST_MINE_TIERS[tier] then
        parts[#parts + 1] = F.Player
    elseif WHITELIST_TIERS[tier] then
        parts[#parts + 1] = "!" .. F.Player
    elseif tier == "mine" then
        parts[#parts + 1] = F.Player
    elseif tier == "others" then
        if cfg.mergeNormal then
            if cfg.onlyMine then
                parts[#parts + 1] = F.Player
            end
        else
            parts[#parts + 1] = "!" .. F.Player
        end
    elseif cfg.onlyMine and (tier == "purge" or tier == "purgeenrage") then
        parts[#parts + 1] = F.Player
    end

    if harmful and cfg.dispellable and not HIGHLIGHT_TIERS[tier] then
        parts[#parts + 1] = cfg.dispellableAny and F.Dispellable or F.RaidPlayerDispellable
    end

    return AuraUtil.CreateFilterString(unpack(parts))
end

local function BuildCandidateFilters(harmful, tier, cfg, canFilterIDs, mine)
    local filters = {}
    local blockAll = false

    local blacklist = listCache.blacklist
    local whitelist = listCache.whitelist

    if cfg.blacklist and blacklist.any then
        local set
        if mine or tier == "mine" or WHITELIST_MINE_TIERS[tier]
            or (cfg.onlyMine and (tier == "purge" or tier == "purgeenrage")) then
            set = canFilterIDs and blacklist.mine or blacklist.mineNS
        else
            set = canFilterIDs and blacklist.all or blacklist.ns
        end
        if next(set) then
            filters.excludeSpellIDs = set
        end
    end

    local whitelistUsable = canFilterIDs and whitelist.any

    if WHITELIST_TIERS[tier] then
        local set
        if whitelistUsable then
            if tier == "whitelistimportantmine" then
                set = whitelist.important
            elseif tier == "whitelistimportant" then
                set = whitelist.importantPlain
            elseif tier == "whitelistenlargedimportantmine" then
                set = whitelist.enlargedImportant
            elseif tier == "whitelistenlargedimportant" then
                set = whitelist.enlargedImportantPlain
            elseif tier == "whitelistenlargedmine" then
                set = whitelist.enlargedRest
            elseif tier == "whitelistenlarged" then
                set = whitelist.enlargedPlain
            elseif tier == "whitelistpandemic" then
                set = whitelist.pandemic
            elseif tier == "whitelistmine" then
                set = cfg.splitPandemic and whitelist.mineRest or whitelist.rest
            else
                set = whitelist.plain
            end
        end
        if set and next(set) then
            filters.includeSpellIDs = set
        else
            blockAll = true
        end
    elseif whitelistUsable and not HIGHLIGHT_TIERS[tier] then
        filters.excludeSpellIDs = MergeSpellSets(filters.excludeSpellIDs, whitelist.all)
    end

    if tier == "mount" then
        filters.includeSpellIDs = H.mountSpells
        return filters, not cfg.mountFilter
    elseif cfg.mountFilter and not WHITELIST_TIERS[tier] and not HIGHLIGHT_TIERS[tier] then
        filters.excludeSpellIDs = MergeSpellSets(filters.excludeSpellIDs, H.mountSpells)
    end

    if tier == "purge" then
        filters.includeDispelTypes = S.purgeGlowAlways and PURGE_DISPEL_TYPES or S.ownPurgeTypes
    elseif tier == "purgeenrage" then
        filters.excludeDispelTypes = PURGE_DISPEL_TYPES
        filters.isStealable = true
    elseif cfg.purgeFirst and (tier == "mine" or tier == "others") then
        if S.purgeGlowAlways then
            filters.isStealable = false
            filters.excludeDispelTypes = PURGE_DISPEL_TYPES
        else
            filters.excludeDispelTypes = S.ownPurgeTypes
        end
    end

    if cfg.purgeable and not harmful and not HIGHLIGHT_TIERS[tier]
            and tier ~= "purge" and tier ~= "purgeenrage" then
        filters.includeDispelTypes = S.purgeGlowAlways and PURGEABLE_BUFF_DISPEL_TYPES or S.ownPurgeTypes
        filters.isStealable = nil
    end

    if cfg.short and not HIGHLIGHT_TIERS[tier] then
        filters.maxDuration = S.shortDuration
    end

    return filters, blockAll
end


local function GetHostSizes(host)
    if host.isPlayer then
        local base = PLAYER_AURA_ICON
        local horizontal = host.isHorizontal ~= false
        local width, height = PLAYER_AURA_H_WIDTH, PLAYER_AURA_H_HEIGHT
        if not horizontal then
            width, height = PLAYER_AURA_V_WIDTH, PLAYER_AURA_V_HEIGHT
        end
        if S.playerDurationOnIcon then
            width, height = base, base
        end
        return {
            large = base, small = base, highlight = base,
            cell = width, cellHeight = height,
            isPlayer = true, isHorizontal = horizontal,
        }
    end
    return {
        large = S.largeSize, small = S.smallSize, highlight = S.highlightSize,
        enlarged = BASE_LARGE_SIZE * S.enlargedScale, cell = S.cell,
    }
end

local function GetTierSize(tier, sizes, scaleHighlight)
    if HIGHLIGHT_TIERS[tier] then
        return scaleHighlight and sizes.highlight or sizes.large
    end
    if ENLARGED_TIERS[tier] then return sizes.enlarged or sizes.large end
    if tier == "mine" or WHITELIST_MINE_TIERS[tier] then return sizes.large end
    return sizes.small
end

local function GetTierCell(tier, sizes, scaleHighlight)
    if sizes.isPlayer then
        return sizes.cell, sizes.cellHeight
    end
    local size = GetTierSize(tier, sizes, scaleHighlight)
    return size, size
end

local function RowWidth(host)
    local width = S.rowWidth
    if S.separateRowWidth and (host.settingsKey or host.key) == "focus" then
        width = S.rowWidthFocus or width
    end
    return width
end

local function GetMaxLineSize(host, sizes, primarySpacing)
    if host.isPrd then
        local perRow = math.max(host.perRow or 1, 1)
        return perRow * S.cell + (perRow - 1) * primarySpacing
    end
    if host.isPlayer then
        local perRow = math.max(host.perRow or 1, 1)
        return perRow * PLAYER_AURA_ICON + (perRow - 1) * primarySpacing
    end
    return RowWidth(host)
end

local function GetTierGlow(tier, cfg)
    if tier == "important" then return cfg.importantGlow, S.importantColor end
    if tier == "bigdef" or tier == "extdef" then return cfg.defensiveGlow, S.defensiveColor end
    if tier == "cc" then return cfg.ccGlow, S.ccColor end
    if ENLARGED_TIERS[tier] and GLOW_TIERS[tier] then return true, S.enlargedColor end
    if WHITELIST_TIERS[tier] and GLOW_TIERS[tier] then return true, S.whitelistImportantColor end
    return false, nil
end

local function GetPlayerButtonAnchors(sizes, cfg)
    local iconPoint
    if sizes.isHorizontal then
        iconPoint = cfg.addIconsToTop and "BOTTOM" or "TOP"
    else
        iconPoint = cfg.addIconsToRight and "LEFT" or "RIGHT"
    end

    if S.playerDurationOnIcon then
        return iconPoint, S.onIconDurationAnchor, S.onIconDurationAnchor, false
    end

    if sizes.isHorizontal then
        local under = not cfg.addIconsToTop
        return iconPoint, iconPoint, under and "BOTTOM" or "TOP", under
    end
    return iconPoint, iconPoint, cfg.addIconsToRight and "RIGHT" or "LEFT", false
end

local function GetDurationYOffset(isPlayer, cfg, durationUnderIcon)
    if not isPlayer then return 0 end

    local offset = 0
    if S.pixelBorder then
        offset = durationUnderIcon and -1 or 0
    elseif (not cfg.harmful or S.removeDebuffBorder) and S.darkBorder then
        offset = -1
    end

    return offset - 1
end

function H.SetTextPlacement(t, isPlayer)
    local onIcon = isPlayer and S.playerDurationOnIcon
    local stackPoint = onIcon and S.onIconStackAnchor or "BOTTOMRIGHT"
    local stackScale = S.stackScale * (onIcon and S.onIconStackSize or 1)
    local stackX = stackPoint:find("RIGHT") and -2 or stackPoint:find("LEFT") and 2 or 0
    local stackY = stackPoint:find("TOP") and -2 or stackPoint:find("BOTTOM") and 2 or 0

    t.durationOutline = onIcon and true or false
    t.durationScale = onIcon and S.onIconDurationSize or 1
    t.durationXOffset = 0
    if onIcon then
        local point = S.onIconDurationAnchor
        if point:find("TOP") then
            t.durationYOffset = -t.durationYOffset
        elseif not point:find("BOTTOM") then
            t.durationYOffset = 0
        end
        t.durationXOffset = S.onIconDurationX
        t.durationYOffset = t.durationYOffset + S.onIconDurationY
        stackX = stackX + S.onIconStackX / stackScale
        stackY = stackY + S.onIconStackY / stackScale
    end

    t.stackPoint = stackPoint
    t.stackXOffset = stackX
    t.stackYOffset = stackY
    t.stackScale = stackScale
end

local function BuildStyle(tier, sizes, isPlayer, cfg, into)
    local glow, glowColor = GetTierGlow(tier, cfg)
    local size = GetTierSize(tier, sizes, cfg.importantFirst)

    local pandemicGlow
    if isPlayer or GLOW_TIERS[tier] then
        pandemicGlow = false
    elseif tier == "whitelistpandemic" then
        pandemicGlow = true
    else
        pandemicGlow = (PANDEMIC_TIERS[tier] and cfg.pandemicGlow) and true or false
    end

    local iconPoint, durationPoint, durationRelativePoint, durationUnderIcon
    local buttonWidth, buttonHeight
    local showTimerText, legacyBorder, clickthrough
    if isPlayer then
        iconPoint, durationPoint, durationRelativePoint, durationUnderIcon = GetPlayerButtonAnchors(sizes, cfg)
        buttonWidth, buttonHeight = sizes.cell, sizes.cellHeight
        showTimerText = S.playerDurations and true or false
        legacyBorder = S.legacyBorder
        clickthrough = S.clickthroughPlayerAuras and true or false
    else
        showTimerText = (S.showCdText
            and (not S.cdTextOnlyMine or tier == "mine" or WHITELIST_MINE_TIERS[tier]
                or HIGHLIGHT_TIERS[tier])) and true or false
        legacyBorder = true
        clickthrough = true
    end

    local t = into or {}
    t.tier = tier
    t.size = size
    t.iconSize = isPlayer and PLAYER_AURA_ICON or size
    t.buttonWidth = buttonWidth
    t.buttonHeight = buttonHeight
    t.iconPoint = iconPoint
    t.durationPoint = durationPoint
    t.durationRelativePoint = durationRelativePoint
    t.durationCurve = isPlayer and GetPlayerDurationCurve() or nil
    t.durationYOffset = GetDurationYOffset(isPlayer, cfg, durationUnderIcon)
    H.SetTextPlacement(t, isPlayer)
    t.stackFont = S.stackFont
    t.timerFont = S.timerFont
    t.durationFontKey = isPlayer and S.durationFontKey or nil
    t.showTimerText = showTimerText
    t.hideLongTimers = (not isPlayer and S.hideLongTimers) and true or false
    t.isPlayer = isPlayer
    t.playerCooldown = S.playerCooldown
    t.cdTextScale = S.cdTextScale
    t.hideTooltips = S.hideTooltips
    t.clickthrough = clickthrough
    t.removeDebuffBorder = S.removeDebuffBorder
    t.pixelBorder = S.pixelBorder
    t.borderInset = (isPlayer and (not cfg.harmful or t.removeDebuffBorder))
        and PLAYER_BUFF_BORDER_INSET or BORDER_INSET
    t.legacyBorder = legacyBorder
    t.showDispelType = cfg.showDispelType
    t.bronzeBorder = (isPlayer and not cfg.harmful and S.bronzeBorder) and true or false
    t.drawBorder = (S.pixelBorder or S.darkBorder or t.bronzeBorder) and not S.masque and true or false
    t.cropIcon = (S.pixelBorder or (S.darkBorder and (not cfg.harmful or S.removeDebuffBorder)))
        and not S.masque and true or false
    t.iconMask = t.bronzeBorder and "bronze" or (isPlayer and not cfg.harmful and S.darkBorder and not S.pixelBorder and not S.masque) and true or false
    t.darkColor = S.darkColor
    t.darkBorder = S.darkBorder
    t.purgeGlow = cfg.purgeGlow
    t.purgeHidden = cfg.purgeHidden
    t.purgeEnrage = tier == "purgeenrage"
    t.purgeGlowAlways = S.purgeGlowAlways
    t.canSoothe = S.canSoothe
    t.ownPurgeTypes = S.ownPurgeTypes
    t.ownPurgeKey = H.ownPurgeSignature
    t.purgeFriendly = cfg.purgeFriendly
    t.purgeColor = S.purgeColor
    t.recolorPurge = S.recolorPurge
    t.hdPurgeGlow = S.hdPurgeGlow
    t.purgeOverDark = S.purgeOverDark
    t.smallGlow = S.smallGlow
    t.pandemicGlow = pandemicGlow
    t.pandemicColor = S.pandemicColor
    t.timerColor = S.timerColor
    t.timerBaseColor = S.timerBaseColor
    t.timerLowColor = S.timerLowColor
    t.expiryThreshold = S.expiryThreshold
    t.timerHighColor = S.timerHighColor
    t.timerHighThreshold = S.timerHighThreshold
    t.glow = glow
    t.glowColor = glowColor
    return t
end

local styleScratch = {}

local function FriendlyFoeFilter(f, field, hostile, friendly)
    if not f[field] then return false end
    local onEnemy, onFriendly = f[field .. "Enemy"], f[field .. "Friendly"]
    if not onEnemy and not onFriendly then return true end
    if hostile then return onEnemy and true or false end
    if friendly then return onFriendly and true or false end
    return true
end

local function GetFrameConfig(host, harmful)
    local f = S[host.settingsKey or host.key]
    local cfg

    local reaction = S.primeReaction
        or (UnitExists(host.unit) and UnitReaction("player", host.unit))
    local hostile = (reaction and reaction <= 4) and true or false
    local friendly = (reaction and reaction > 4) and true or false

    if harmful then
        local debuffOnlyMine = f.debuffOnlyMine
        local forcedOnlyMine = false
        if hostile and BBF.forceOnlyMyDebuffsInPvE then
            forcedOnlyMine = not debuffOnlyMine
            debuffOnlyMine = true
        elseif debuffOnlyMine and friendly then
            debuffOnlyMine = false
        end
        cfg = {
            enabled = FriendlyFoeFilter(f, "debuffs", hostile, friendly),
            onlyMine = debuffOnlyMine,
            forcedOnlyMine = forcedOnlyMine,
            short = FriendlyFoeFilter(f, "debuffShort", hostile, friendly),
            whitelist = f.debuffWhitelist,
            blacklist = FriendlyFoeFilter(f, "debuffBlacklist", hostile, friendly),
            ccFilter = FriendlyFoeFilter(f, "debuffCC", hostile, friendly),
            dispellable = FriendlyFoeFilter(f, "debuffDispellable", hostile, friendly),
            dispellableAny = f.debuffDispellableAny and true or false,
            maxCount = MAX_DEBUFFS_PER_GROUP,
            generalMax = host.isPlayer and MAX_DEBUFFS_PER_GROUP or S.maxDebuffs,
        }
    else
        local buffOnlyMine = f.buffOnlyMine
        if buffOnlyMine and hostile then
            buffOnlyMine = false
        end
        cfg = {
            enabled = FriendlyFoeFilter(f, "buffs", hostile, friendly),
            onlyMine = buffOnlyMine,
            purgeable = FriendlyFoeFilter(f, "buffPurgeable", hostile, friendly),
            short = FriendlyFoeFilter(f, "buffShort", hostile, friendly),
            whitelist = f.buffWhitelist,
            blacklist = FriendlyFoeFilter(f, "buffBlacklist", hostile, friendly),
            importantFilter = FriendlyFoeFilter(f, "buffImportant", hostile, friendly),
            defensivesFilter = FriendlyFoeFilter(f, "buffDefensives", hostile, friendly),
            mountFilter = f.buffMounts and BBF.CanFilterBySpellID(host.unit, true),
            maxCount = host.isPrd and S.prdLimit or MAX_BUFFS_PER_GROUP,
            generalMax = (host.isPrd and S.prdLimit)
                or (host.isPlayer and MAX_BUFFS_PER_GROUP) or S.maxBuffs,
        }
    end

    cfg.harmful = harmful and true or false

    cfg.addIconsToRight = host.addIconsToRight
    cfg.addIconsToTop = host.addIconsToTop
    cfg.showDispelType = host.showDispelType and true or false

    local extras = f.extras and true or false
    cfg.friendlyKeys = (friendly and not host.isPlayer) and true or false
    cfg.importantFirst = (not host.isPrd) and S.importantFirst
    cfg.purgeGlow = extras and f.purgeGlow
    cfg.purgeHidden = (S.hidePurge
        or (friendly and not host.isPlayer and not S.purgeOnFriendly)) and true or false
    cfg.purgeFriendly = (friendly and not host.isPlayer and S.purgeOnFriendly) and true or false
    cfg.collapsed = (not harmful) and host.key == "playerBuffs" and S.buffsCollapsed
        and true or false
    if cfg.collapsed then
        cfg.importantFirst = true
        cfg.importantFilter, cfg.defensivesFilter = false, false
    end

    if harmful then
        cfg.liveImportant, cfg.liveDefensives = false, false
        cfg.liveCC = (cfg.ccFilter or cfg.importantFirst) and true or false
    elseif cfg.importantFilter or cfg.defensivesFilter then
        cfg.liveImportant = cfg.importantFilter
        cfg.liveDefensives = cfg.defensivesFilter
        cfg.liveCC = false
    else
        cfg.liveImportant = cfg.importantFirst and true or false
        cfg.liveDefensives = cfg.liveImportant
        cfg.liveCC = false
    end

    cfg.narrowOn = ((cfg.onlyMine and not cfg.forcedOnlyMine) or cfg.short or cfg.purgeable or cfg.dispellable) and true or false
    cfg.blacklistMineSplit = (cfg.blacklist and listCache.hasShowMine) and true or false

    cfg.importantGlow = (extras and f.importantGlow and cfg.liveImportant) and true or false
    cfg.defensiveGlow = (extras and f.defensiveGlow and cfg.liveDefensives) and true or false
    cfg.ccGlow = (extras and f.ccGlow and cfg.liveCC) and true or false

    cfg.purgeFirst = (S.purgeFirst and not harmful and not host.isPlayer
        and not cfg.purgeable and hostile) and true or false
    cfg.pandemicGlow = (extras and not host.isPlayer and f.pandemicGlow) and true or false
    cfg.splitPandemic = (not cfg.pandemicGlow) and (not host.isPlayer)
        and listCache.whitelist.anyPandemic and true or false

    return cfg
end

BBF.auraHosts = {}

local function GetAppliedRecord(container, key)
    local applied = container.bbfApplied
    if not applied then
        applied = {}
        container.bbfApplied = applied
    end

    local record = applied[key]
    if not record then
        record = {}
        applied[key] = record
    end
    return record
end

local function SeedContainerStyles(host, container)
    local sizes = GetHostSizes(host)
    local cfg = GetFrameConfig(host, container.bbfHarmful)

    for _, def in ipairs(AURA_GROUPS) do
        if not container.bbfStyles[def.key] then
            container.bbfStyles[def.key] = BuildStyle(def.tier, sizes, host.isPlayer, cfg)
        end
    end
end

local function AddContainerGroup(host, container, def, cfg, sort, key)
    if not container.bbfStyles[key] then
        container.bbfStyles[key] = BuildStyle(def.tier, GetHostSizes(host), host.isPlayer, cfg)
    end

    container:AddAuraGroup(key,
        BuildFilterString(container.bbfHarmful, def.tier, cfg, def.mine), {
        maxFrameCount = 0,
        sortMethod = sort[1],
        sortDirection = sort[2],
        layout = { elementSpacing = S.hGap, lineSpacing = S.vGap },
        initializeFrame = function(button)
            InitAuraButton(button, container.bbfStyles[key], host, container.bbfHarmful,
                container.bbfHarmful and "Debuff" or "Buff")
        end,
    })
    GetAppliedRecord(container, key).live = true
end

local function CreateTypeContainer(host, harmful, parent)
    local container = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    container:SetSize(1, 1)
    container:SetUnit(host.unit)

    container:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Horizontal)
    container:SetFlowLayoutAnchorPoint("TOPLEFT")
    container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Down)
    container:SetFlowLayoutPadding(0, 0, 0, 0)

    container.bbfHarmful = harmful
    container.bbfStyles = {}

    return container
end

local function NeedsMineSplit(cfg)
    if not S.sameSize then return true end
    if S.showCdText and S.cdTextOnlyMine then return true end
    if cfg.blacklist and listCache.hasShowMine then return true end
    if listCache.whitelist.anyOnlyMine then return true end
    if cfg.pandemicGlow then return true end
    return false
end

H.EMPTY_SPELL_SET = {}

local function ApplyGroupCandidateFilters(container, key, filters)
    local record = GetAppliedRecord(container, key)
    if record.filtersSet
        and record.include == filters.includeSpellIDs and record.exclude == filters.excludeSpellIDs
        and record.maxDuration == filters.maxDuration
        and record.includeDispel == filters.includeDispelTypes
        and record.excludeDispel == filters.excludeDispelTypes
        and record.isStealable == filters.isStealable then
        return
    end
    record.filtersSet = true
    record.include, record.exclude = filters.includeSpellIDs, filters.excludeSpellIDs
    record.maxDuration = filters.maxDuration
    record.includeDispel, record.excludeDispel = filters.includeDispelTypes, filters.excludeDispelTypes
    record.isStealable = filters.isStealable
    container:SetAuraGroupCandidateFilters(key, filters)
end

function H.SetGroupLive(container, key, live)
    local record = GetAppliedRecord(container, key)
    if record.live == live then return end
    record.live = live
    if container.SetAuraGroupEnabled then
        container:SetAuraGroupEnabled(key, live)
    elseif not live then
        record.filtersSet = true
        record.include, record.exclude = H.EMPTY_SPELL_SET, nil
        record.maxDuration, record.includeDispel, record.excludeDispel, record.isStealable = nil, nil, nil, nil
        container:SetAuraGroupCandidateFilters(key, { includeSpellIDs = H.EMPTY_SPELL_SET })
    elseif record.include == H.EMPTY_SPELL_SET then
        record.include = nil
        container:SetAuraGroupCandidateFilters(key, {})
    end
end

local function ApplyGroupFrameCount(container, key, count)
    local record = GetAppliedRecord(container, key)
    if record.count == count then return end
    record.count = count
    container:SetAuraGroupMaxFrameCount(key, count)
end

local function ApplyGroupSortMethod(container, key, method, direction)
    local record = GetAppliedRecord(container, key)
    local signature = method * 16 + direction
    if record.sort == signature then return end
    record.sort = signature
    container:SetAuraGroupSortMethod(key, method, direction)
end

local layoutScratch = {}

local function ApplyGroupLayout(container, key,
        elementSpacing, lineSpacing, elementWidth, elementHeight, layoutIndex, groupLineSpacing)
    local record = GetAppliedRecord(container, key)
    if record.layoutSet and record.elementSpacing == elementSpacing and record.lineSpacing == lineSpacing
        and record.elementWidth == elementWidth and record.elementHeight == elementHeight
        and record.layoutIndex == layoutIndex and record.groupLineSpacing == groupLineSpacing then
        return
    end
    record.layoutSet = true
    record.elementSpacing, record.lineSpacing = elementSpacing, lineSpacing
    record.elementWidth, record.elementHeight = elementWidth, elementHeight
    record.layoutIndex, record.groupLineSpacing = layoutIndex, groupLineSpacing

    layoutScratch.elementSpacing = elementSpacing
    layoutScratch.lineSpacing = lineSpacing
    layoutScratch.elementWidth = elementWidth
    layoutScratch.elementHeight = elementHeight
    layoutScratch.layoutIndex = layoutIndex
    layoutScratch.groupLineSpacing = groupLineSpacing
    container:SetAuraGroupLayout(key, layoutScratch)
end

local SPACER_KEY = "Spacer"

local function SpacerExtent()
    return S.typeGap + 2
end

local function SpacerFilterString(harmful)
    if harmful then
        return AuraUtil.CreateFilterString(F.Harmful, F.IncludeNameplateOnly)
    end
    return AuraUtil.CreateFilterString(F.Helpful)
end

local function CreateSpacerContainer(host, parent)
    local container = CreateTypeContainer(host, true, parent)
    container:SetAlpha(0)
    return container
end

local function AddSpacerGroup(container, key, filterString)
    container:AddAuraGroup(key, filterString, {
        maxFrameCount = 0,
        layout = { elementWidth = 1, elementHeight = SpacerExtent() },
        initializeFrame = function(button)
            button:SetSize(1, 1)
            button:SetCancelAuraButtons(nil)
            button:SetHideTooltipInCombat(true)
            if not InCombatLockdown() then
                button:EnableMouse(false)
            end
        end,
    })
    GetAppliedRecord(container, key).live = true
end

function H.FriendlyKeys(host)
    if host.isPlayer then return false end
    local reaction = S.primeReaction
        or (UnitExists(host.unit) and UnitReaction("player", host.unit))
    return (reaction and reaction > 4) and true or false
end

local function ConfigureSpacer(host, harmful)
    local spacer = host.spacer
    if not spacer then return false end

    spacer.bbfHarmful = harmful

    local extent = SpacerExtent()
    local plan = host.spacerPlan
    local mirror = (plan and plan.mirror) and true or false
    local friendlyKeys = H.FriendlyKeys(host)

    if mirror and InCombatLockdown() then
        for _, def in ipairs(AURA_GROUPS) do
            local key = friendlyKeys and def.friendlyKey or def.key
            local entry = plan[key]
            if entry and entry.live and not spacer:HasAuraGroup(key) then
                mirror = false
                host.spacerPending = true
                break
            end
        end
    end

    local priming = S.primeReaction ~= nil
    if priming then
        for _, def in ipairs(AURA_GROUPS) do
            local key = friendlyKeys and def.friendlyKey or def.key
            local entry = mirror and plan[key] or nil
            if entry and entry.live and not spacer:HasAuraGroup(key) then
                AddSpacerGroup(spacer, key, entry.filterString)
            end
        end
        return false
    end

    local topRecord = host.blockTop and host.blockTop.bbfConfigRecord
    local rev = topRecord and topRecord.rev or 0
    if spacer.bbfConfigRev == rev and spacer.bbfConfigMirror == mirror then return false end
    spacer.bbfConfigRev, spacer.bbfConfigMirror = rev, mirror
    local cfg = GetFrameConfig(host, harmful)

    local record = GetAppliedRecord(spacer, SPACER_KEY)

    local filter = SpacerFilterString(harmful)
    if record.filterString ~= filter then
        record.filterString = filter
        spacer:SetAuraGroupFilterString(SPACER_KEY, filter)
    end

    local count = (not mirror and cfg.enabled
        and not PreviewIsActive(host)) and 1 or 0
    if record.count ~= count then
        record.count = count
        spacer:SetAuraGroupMaxFrameCount(SPACER_KEY, count)
    end
    H.SetGroupLive(spacer, SPACER_KEY, count > 0)

    ApplyGroupLayout(spacer, SPACER_KEY, nil, nil, 1, extent, nil, nil)

    for _, def in ipairs(AURA_GROUPS) do
        local key = cfg.friendlyKeys and def.friendlyKey or def.key
        local entry = mirror and plan[key] or nil
        if entry and not entry.live then entry = nil end

        local exists = spacer:HasAuraGroup(key)
        if entry and not exists then
            AddSpacerGroup(spacer, key, entry.filterString)
            exists = true
        end

        if exists then
            if entry then
                local groupRecord = GetAppliedRecord(spacer, key)
                if groupRecord.filterString ~= entry.filterString then
                    groupRecord.filterString = entry.filterString
                    spacer:SetAuraGroupFilterString(key, entry.filterString)
                end
                ApplyGroupCandidateFilters(spacer, key, entry.filters)
            end

            if entry or not spacer.SetAuraGroupEnabled then
                ApplyGroupFrameCount(spacer, key, entry and 1 or 0)
            end
            H.SetGroupLive(spacer, key, entry ~= nil)
            ApplyGroupLayout(spacer, key, nil, nil, 1, extent, nil, nil)
        end

        local idle = cfg.friendlyKeys and def.key or def.friendlyKey
        if spacer:HasAuraGroup(idle) then
            H.SetGroupLive(spacer, idle, false)
            if not spacer.SetAuraGroupEnabled then
                ApplyGroupFrameCount(spacer, idle, 0)
            end
            ApplyGroupLayout(spacer, idle, nil, nil, 1, extent, nil, nil)
        end
    end

    spacer:SetScale(host.scale or S.scale)
    return true
end

function H.ConfigChanged(container, field, host, harmful, reaction, canFilterIDs, tokensOk)
    local record = container[field]
    if not record then
        record = { rev = 0 }
        container[field] = record
    end
    local flags = (reaction and (reaction <= 4 and 1 or 2) or 0)
        + (harmful and 4 or 0) + (canFilterIDs and 8 or 0) + (tokensOk and 16 or 0)
        + (BBF.forceOnlyMyDebuffsInPvE and 32 or 0) + (PreviewIsActive(host) and 64 or 0)
    if record.flags == flags and record.generation == S.generation and record.lists == listCache.generation
        and record.scale == host.scale and record.hGap == host.hGap and record.vGap == host.vGap
        and record.perRow == host.perRow and record.isHorizontal == host.isHorizontal
        and record.addIconsToRight == host.addIconsToRight and record.addIconsToTop == host.addIconsToTop
        and record.showDispelType == host.showDispelType then
        return false
    end
    record.flags, record.generation, record.lists = flags, S.generation, listCache.generation
    record.scale, record.hGap, record.vGap, record.perRow = host.scale, host.hGap, host.vGap, host.perRow
    record.isHorizontal, record.addIconsToRight = host.isHorizontal, host.addIconsToRight
    record.addIconsToTop, record.showDispelType = host.addIconsToTop, host.showDispelType
    record.rev = record.rev + 1
    return true
end

local function ConfigureContainer(host, container, harmful)
    container.bbfHarmful = harmful

    if not S.primeReaction and not UnitExists(host.unit) then return false end

    local priming = S.primeReaction ~= nil
    local reaction = S.primeReaction or UnitReaction("player", host.unit)
    local canFilterIDs = BBF.CanFilterBySpellID(host.unit, not harmful)
    local tokensOk = BBF.AuraTokensReliable(host.unit)
    if not priming and not H.ConfigChanged(container, "bbfConfigRecord", host, harmful, reaction, canFilterIDs, tokensOk) then
        return false
    end

    local plan = (container == host.blockTop) and host.spacerPlan or nil
    if plan then plan.mirror = false end

    local defs = AURA_GROUPS
    local cfg = GetFrameConfig(host, harmful)
    cfg.mergeNormal = not NeedsMineSplit(cfg)

    local sort = SortFor(host)

    local degradedFilters, degradedBlocked
    if not tokensOk then
        degradedFilters = {}
        if cfg.importantFilter or cfg.defensivesFilter or cfg.ccFilter then
            degradedBlocked = true
        elseif cfg.whitelist or cfg.mountFilter then
            local whitelisted = cfg.whitelist and canFilterIDs and listCache.whitelist.any
            local include = MergeSpellSets(whitelisted and listCache.whitelist.all, cfg.mountFilter and H.mountSpells)
            if include then
                degradedFilters.includeSpellIDs = include
            else
                degradedBlocked = true
            end
        elseif cfg.blacklist and listCache.blacklist.any then
            degradedFilters.excludeSpellIDs = canFilterIDs
                and listCache.blacklist.all or listCache.blacklist.ns
        end
    end

    local whitelistFilter = cfg.whitelist and canFilterIDs
    local categoryOn = (whitelistFilter or cfg.importantFilter or cfg.defensivesFilter or cfg.mountFilter
        or cfg.ccFilter) and true or false

    if plan then
        plan.mirror = (cfg.narrowOn or cfg.onlyMine or categoryOn
            or (cfg.blacklist and listCache.blacklist.any)) and true or false
    end

    for _, def in ipairs(defs) do
        local key = cfg.friendlyKeys and def.friendlyKey or def.key
        local exists = container:HasAuraGroup(key)
        local filters, blockAll = BuildCandidateFilters(harmful, def.tier, cfg, canFilterIDs, def.mine)

        local entry = plan and plan[key]
        if plan and not entry then
            entry = {}
            plan[key] = entry
        end
        if entry then entry.live = false end

        local count = 0
        if cfg.enabled and not blockAll and not PreviewIsActive(host) then
            if def.tier == "whitelistpandemic" then
                count = cfg.splitPandemic and (cfg.maxCount or 32) or 0
            elseif WHITELIST_TIERS[def.tier] then
                count = cfg.maxCount or 32
            elseif HIGHLIGHT_TIERS[def.tier] then
                local live = TierLive(def.tier, cfg)
                    and (not def.mine or cfg.blacklistMineSplit)
                count = live and (cfg.maxCount or 32) or 0
            elseif cfg.collapsed then
                count = 0
            elseif def.tier == "mount" then
                count = cfg.maxCount or 32
            elseif def.tier == "purge" or def.tier == "purgeenrage" then
                local live
                if cfg.purgeable then
                    live = def.tier == "purgeenrage"
                else
                    live = cfg.purgeFirst and not (categoryOn and not cfg.narrowOn)

                    if def.tier == "purgeenrage" and not S.purgeGlowAlways then
                        live = false
                    end
                end
                count = live and (cfg.maxCount or 32) or 0
            elseif def.tier == "mine" and cfg.mergeNormal then
                count = 0
            elseif def.tier == "others" and cfg.onlyMine and not cfg.mergeNormal then
                count = 0
            elseif categoryOn and not cfg.narrowOn then
                count = 0
            else
                count = cfg.generalMax or cfg.maxCount or 32
            end
        end

        if not tokensOk then
            if def.tier == "others" and not degradedBlocked then
                count = (cfg.enabled and not PreviewIsActive(host))
                    and (cfg.maxCount or 32) or 0
                filters = degradedFilters
            else
                count = 0
            end
        end

        if not exists and count > 0 then
            AddContainerGroup(host, container, def, cfg, sort, key)
            exists = true
        end

        if exists and count > 0 then
            local filterString
            if not tokensOk and def.tier == "others" then
                filterString = harmful
                    and AuraUtil.CreateFilterString(F.Harmful, F.IncludeNameplateOnly)
                    or AuraUtil.CreateFilterString(F.Helpful)
            else
                filterString = BuildFilterString(harmful, def.tier, cfg, def.mine)
            end
            if not priming then
                local record = GetAppliedRecord(container, key)
                if record.filterString ~= filterString then
                    record.filterString = filterString
                    container:SetAuraGroupFilterString(key, filterString)
                end
                ApplyGroupCandidateFilters(container, key, filters)
                ApplyGroupSortMethod(container, key, sort[1], sort[2])
                ApplyGroupFrameCount(container, key, count)
                H.SetGroupLive(container, key, true)
            end

            if entry then
                entry.live = true
                entry.filterString = filterString
                entry.filters = filters
            end
        elseif exists and not priming then
            H.SetGroupLive(container, key, false)
            if not container.SetAuraGroupEnabled then
                ApplyGroupFrameCount(container, key, 0)
            end
        end

        local idle = cfg.friendlyKeys and def.key or def.friendlyKey
        if container:HasAuraGroup(idle) then
            if not priming then
                H.SetGroupLive(container, idle, false)
                if not container.SetAuraGroupEnabled then
                    ApplyGroupFrameCount(container, idle, 0)
                end
            end
            if plan and plan[idle] then plan[idle].live = false end
        end
    end

    if priming then return false end

    local sizes = GetHostSizes(host)
    local hGap, vGap = host.hGap or S.hGap, host.vGap or S.vGap

    local primaryGap, crossGap = hGap, vGap
    if host.isPlayer and sizes.isHorizontal == false then
        primaryGap, crossGap = vGap, hGap
    end

    local layoutIndex = AURA_GROUPS.index

    for _, def in ipairs(defs) do
        local cell, cellHeight = GetTierCell(def.tier, sizes, cfg.importantFirst)

        if container:HasAuraGroup(def.key) then
            ApplyGroupLayout(container, def.key,
                primaryGap, crossGap, cell, cellHeight, layoutIndex[def.key], crossGap)
        end
        if container:HasAuraGroup(def.friendlyKey) then
            ApplyGroupLayout(container, def.friendlyKey,
                primaryGap, crossGap, cell, cellHeight, layoutIndex[def.friendlyKey], crossGap)
        end
    end

    if host.itemEnchantments then
        local record = GetAppliedRecord(container, "$itemEnchantments")
        local signature = string.format("%s/%s/%s/%s",
            primaryGap, crossGap, sizes.cell, sizes.cellHeight)
        if record.layout ~= signature then
            record.layout = signature
            container:SetItemEnchantmentLayout({
                placement = CustomAuraContainerItemEnchantmentPlacement.BeforeAuraGroups,
                elementSpacing = primaryGap,
                lineSpacing = crossGap,
                elementWidth = sizes.cell,
                elementHeight = sizes.cellHeight,
            })
        end
    end

    container:SetScale(host.scale or S.scale)
    container:SetFlowLayoutMaximumLineSize(H.ImbueLineSize(host, container, GetMaxLineSize(host, sizes, primaryGap)))
    local raise = S.increaseStrata and not host.isPlayer and not host.isPrd
    container:SetFrameStrata(raise and "FULLSCREEN" or (host.isPrd and BBF.playerAuraStrata) or container:GetParent():GetFrameStrata())
    if raise then
        container:SetFrameLevel(9999)
    end
    return true
end

local function IsTopBlockHarmful(host)
    if host.isPrd then return false end
    if host.isPlayer then
        return host.blockTop == host.debuffs
    end
    local reaction = S.primeReaction
        or (UnitExists(host.unit) and UnitReaction("player", host.unit))
    return not reaction or reaction <= 4
end

local function SameStyleValue(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    if #a ~= #b then return false end
    for i = 1, #a do
        if a[i] ~= b[i] then return false end
    end
    return true
end

local function ReplaceStyleInPlace(style, fresh)
    local changed = false

    for key in pairs(style) do
        if fresh[key] == nil then changed = true break end
    end
    if not changed then
        for key, value in pairs(fresh) do
            if not SameStyleValue(style[key], value) then changed = true break end
        end
    end
    if not changed then return false end

    for key in pairs(style) do style[key] = nil end
    for key, value in pairs(fresh) do style[key] = value end
    return true
end

function H.MarkStyleChanged(container, key)
    container.bbfStylesChanged = true
    local keys = container.bbfChangedKeys
    if not keys then
        keys = {}
        container.bbfChangedKeys = keys
    end
    keys[key] = true
end

local function RefreshEnchantStyle(host, container)
    local style = host.enchantStyle or {}
    local fresh = {}
    for key, value in pairs(container.bbfStyles.Others) do fresh[key] = value end
    fresh.removeDebuffBorder = true

    if ReplaceStyleInPlace(style, fresh) then
        H.MarkStyleChanged(container, "$enchant")
    end
    return style
end

local function ConfigureBlock(host, container, harmful)
    local reaction = S.primeReaction
        or (UnitExists(host.unit) and UnitReaction("player", host.unit))
    if not S.primeReaction and H.ConfigChanged(container, "bbfStyleRecord", host, harmful, reaction, false, false) then
        local sizes = GetHostSizes(host)
        local cfg = GetFrameConfig(host, harmful)
        for _, def in ipairs(AURA_GROUPS) do
            local key = cfg.friendlyKeys and def.friendlyKey or def.key
            local style = container.bbfStyles[key]
            if style then
                local fresh = BuildStyle(def.tier, sizes, host.isPlayer, cfg, styleScratch)
                if ReplaceStyleInPlace(style, fresh) then
                    H.MarkStyleChanged(container, key)
                end
            end
        end
        if host.enchantStyle then
            RefreshEnchantStyle(host, container)
        end
    end
    return ConfigureContainer(host, container, harmful)
end

function BBF.ApplyAuraGroupConfig(host)
    if not host.blockTop then return false end

    local topHarmful = IsTopBlockHarmful(host)
    local changed = false

    if ConfigureBlock(host, host.blockTop, topHarmful) then changed = true end
    if host.blockBottom ~= host.blockTop then
        if ConfigureBlock(host, host.blockBottom, not topHarmful) then changed = true end
    end
    if ConfigureSpacer(host, topHarmful) then changed = true end
    H.LayoutImbues(host)
    return changed
end

BBF.AURA_ANCHOR_TEMPLATE = "DisableUntrustedLayoutScriptsTemplate"

local function AnchorToContainer(frame, container, point, relPoint, x, y)
    frame:ClearAllPoints()
    frame:SetPoint(point, container, relPoint, x, y)
end

local function ApplyFlowAnchor(container, point, growth)
    if not container then return end
    container:SetFlowLayoutAnchorPoint(point)
    container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right, growth)
end

local function ContainerScale(host)
    local scale = host.scale or S.scale or 1
    return scale > 0 and scale or 1
end

function BBF.AnchorAuraContainer(host)
    if host.isPlayer or not host.blockTop then return end

    local frame = host.frame
    local buffsOnTop = frame.buffsOnTop == true
    local frameContainer = frame.TargetFrameContainer
    local anchorTo = (frameContainer and frameContainer.FrameTexture) or frame
    local scale = ContainerScale(host)
    local lift = SpacerExtent()
    if host.anchoredTop == buffsOnTop and host.anchoredTo == anchorTo and host.anchoredScale == scale
        and host.anchoredX == S.offsetX and host.anchoredY == S.offsetY
        and host.anchoredLift == lift and host.anchoredGap == S.typeGap then
        return
    end
    host.anchoredTop, host.anchoredTo, host.anchoredScale = buffsOnTop, anchorTo, scale
    host.anchoredX, host.anchoredY, host.anchoredLift, host.anchoredGap = S.offsetX, S.offsetY, lift, S.typeGap

    local point, relPoint, startY, growth
    if buffsOnTop then
        point, relPoint = "BOTTOMLEFT", "TOPLEFT"
        startY = AURA_MIRRORED_START_Y + S.offsetY
        growth = AnchorUtil.FlowDirection.Up
    else
        point, relPoint = "TOPLEFT", "BOTTOMLEFT"
        startY = AURA_START_Y + S.offsetY
        growth = AnchorUtil.FlowDirection.Down
    end

    ApplyFlowAnchor(host.spacer, point, growth)
    ApplyFlowAnchor(host.blockTop, point, growth)
    ApplyFlowAnchor(host.blockBottom, point, growth)

    local startX = (AURA_START_X + S.offsetX) / scale
    startY = startY / scale

    host.spacer:ClearAllPoints()
    host.spacer:SetPoint(point, anchorTo, relPoint,
        startX, startY + (buffsOnTop and -lift or lift))
    AnchorToContainer(host.blockTop, host.spacer, point, relPoint, 0, 0)

    local gapY = buffsOnTop and S.typeGap or -S.typeGap
    AnchorToContainer(host.blockBottom, host.blockTop, point, relPoint, 0, gapY)
end

local function UpdateAllAurasIn(container)
    container:UpdateAllAuras()
end

local function ForEachContainer(host, fn)
    if host.spacer then fn(host.spacer) end
    if host.blockTop then fn(host.blockTop) end
    if host.blockBottom and host.blockBottom ~= host.blockTop then fn(host.blockBottom) end
    if host.filtered then fn(host.filtered) end
end

local restyleQueued = false

local function AurasAreSecret()
    return C_Secrets.ShouldAurasBeSecret()
end

function BBF.RestyleAuraButtons(force)
    if AurasAreSecret() then
        restyleQueued = true
        return
    end
    restyleQueued = false

    for _, host in pairs(BBF.auraHosts) do
        ForEachContainer(host, function(container)
            if not force and not container.bbfStylesChanged then return end
            container.bbfStylesChanged = false
            local keys = container.bbfChangedKeys

            for key, style in pairs(container.bbfStyles) do
                if force or (keys and keys[key]) then
                    for i = 1, container:HasAuraGroup(key) and container:GetAuraGroupFrameCount(key) or 0 do
                        local button = container:GetAuraGroupFrame(key, i)
                        if button and button.bbfIcon then
                            ApplyMutableStyle(button, style)
                        end
                    end
                end
            end

            if container == host.blockTop and (force or (keys and keys["$enchant"])) then
                for _, button in ipairs(host.enchantButtons or {}) do
                    if button.bbfIcon then
                        ApplyMutableStyle(button, host.enchantStyle)
                    end
                end
                H.LayoutImbues(host)
            end
            if keys then wipe(keys) end
        end)
    end
end

local function SuppressBlizzardAuras(frame)
    local container = frame.GetAuraContainer and frame:GetAuraContainer()
    if not container then return end

    container:SetMaxBuffs(0)
    container:SetMaxDebuffs(0)
    container:SetEnabled(false)
end

local blizzardAurasSuppressed = false

local function SuppressAllBlizzardAuras()
    if blizzardAurasSuppressed then return end
    blizzardAurasSuppressed = true

    for _, frame in ipairs({ TargetFrame, FocusFrame }) do
        SuppressBlizzardAuras(frame)
        hooksecurefunc(frame, "ConfigureAuraContainer", SuppressBlizzardAuras)
        frame:GetAuraContainer():SetUnit("none")
    end
end

local CB = {
    anchoring = {},
    hooked = false,
    keys = { "target", "focus" },
    owned = {},
    placed = {},
    layoutAspect = Enum.ForbiddenAspect and Enum.ForbiddenAspect.UntrustedLayoutScriptExecution,

    totGap = 7,
    totState = {},
    totWant = {},
    totMovers = { "SetPoint", "SetScale", "SetHeight", "SetSize" },

    -- Aura settings on
    blockX = 18,
    blockY = -5,
    blockMirrorY = 15,
    staticX = 43,
    staticY = -5.5,

    -- Aura settings off
    defaultX = 17,
    defaultY = -8,
    defaultStaticX = 42,
    defaultStaticY = -3.5,
    defaultToTX = 42,
    defaultToTY = -46,
    defaultAuraX = 17,
    defaultAuraY = -8,
    defaultToTUncheckedX = 25,
    defaultToTUncheckedY = 8.5,
    defaultNoAuraX = 25,
    defaultNoAuraY = 0,
}

function CB.GetFrames(key)
    if key == "target" then
        return TargetFrame, TargetFrameSpellBar
    elseif key == "focus" then
        return FocusFrame, FocusFrameSpellBar
    end
end

function CB.Settings(key)
    if key == "target" then
        return targetStaticCastbar, targetDetachCastbar,
            targetCastBarXPos, targetCastBarYPos,
            targetToTCastbarAdjustment, targetToTAdjustmentOffsetY
    end
    return focusStaticCastbar, focusDetachCastbar,
        focusCastBarXPos, focusCastBarYPos,
        focusToTCastbarAdjustment, focusToTAdjustmentOffsetY
end

function CB.ApplyPoint(spellbar, point, relTo, relPoint, x, y)
    if spellbar.ClearPointsOffset then
        spellbar:ClearPointsOffset()
    end
    spellbar:ClearAllPoints()
    spellbar:SetPoint(point, relTo, relPoint, x, y)
end

function CB.TryPoint(key, spellbar, point, relTo, relPoint, x, y)
    CB.anchoring[key] = true
    CB.ApplyPoint(spellbar, point, relTo, relPoint, x, y)
    CB.anchoring[key] = nil
end

function CB.BlizzBase(frame)
    local baseX = frame.smallSize and 38 or 43
    local baseY = frame.smallSize and 3 or 5
    if frame.haveToT then
        baseY = frame.smallSize and -48 or -46
    end
    return baseX, baseY
end

function CB.SetOwnPoint(key, spellbar, point, relTo, relPoint, x, y)
    CB.owned[key] = true
    local last = CB.placed[key]
    if last and last[1] == point and last[2] == relTo and last[3] == relPoint
        and last[4] == x and last[5] == y then
        return true
    end
    if not last then
        last = {}
        CB.placed[key] = last
    end
    last[1], last[2], last[3], last[4], last[5] = point, relTo, relPoint, x, y
    CB.TryPoint(key, spellbar, point, relTo, relPoint, x, y)
    return true
end

function CB.Release(key, frame, spellbar)
    CB.placed[key] = nil
    if not CB.owned[key] then return end
    CB.owned[key] = nil

    local baseX, baseY = CB.BlizzBase(frame)
    CB.TryPoint(key, spellbar, "TOPLEFT", frame, "BOTTOMLEFT", baseX, baseY)
end

function CB.CanAnchorToContainer(spellbar, block)
    local aspect = CB.layoutAspect
    if not block then return false end
    if not (aspect and block.HasAnyForbiddenAspects) then return true end
    if not block:HasAnyForbiddenAspects(aspect) then return true end
    return spellbar:HasAnyForbiddenAspects(aspect) and true or false
end

function CB.SeedContainerAnchor(host)
    local spellbar, block = host.spellbar, host.blockBottom
    if not spellbar or not block then return end

    CB.ClampBase(host.key, spellbar)

    host.spellbarOnBlock = CB.SetOwnPoint(host.key, spellbar,
        "TOPLEFT", block, "BOTTOMLEFT", CB.blockX, CB.blockY)
end

function CB.ToTFrame(key)
    if key == "target" then return TargetFrameToT end
    return FocusFrameToT
end

function CB.ClampBase(key, spellbar)
    local base = CB.totState[key]
    if not base then
        local l, r, t, b = spellbar:GetClampRectInsets()
        base = { l, r, t, b, clamped = spellbar:IsClampedToScreen() }
        CB.totState[key] = base
    end
    return base
end

function CB.ToTTopInset(key, spellbar)
    local tot = CB.ToTFrame(key)
    if not tot:IsVisible() then return nil end

    local _, _, _, _, _, totOffsetY = CB.Settings(key)
    local barScale = spellbar:GetEffectiveScale()
    local ceiling = tot:GetBottom() * tot:GetEffectiveScale()
        - (CB.totGap - totOffsetY) * barScale

    return (UIParent:GetHeight() * UIParent:GetEffectiveScale() - ceiling) / barScale
end

function CB.ApplyToTClamp(spellbar, base, topInset)
    if not base.top or math.abs(base.top - topInset) > 0.01 then
        spellbar:SetClampRectInsets(base[1], base[2], topInset, topInset)
        base.top = topInset
    end

    if not base.on then
        spellbar:SetClampedToScreen(true)
        base.on = true
    end
end

function CB.ReleaseToTClamp(spellbar, base)
    if not (base.top or base.on) then return end

    spellbar:SetClampRectInsets(base[1], base[2], base[3], base[4])
    spellbar:SetClampedToScreen(not spellbar.bbfHiddenCastbar and base.clamped or false)

    base.top = nil
    base.on = nil
end

function CB.SyncToTClamp(key)
    local _, spellbar = CB.GetFrames(key)
    local base = CB.ClampBase(key, spellbar)
    local topInset = CB.totWant[key] and CB.ToTTopInset(key, spellbar)

    if topInset then
        CB.ApplyToTClamp(spellbar, base, topInset)
    else
        CB.ReleaseToTClamp(spellbar, base)
    end
end

function CB.Anchor(key)
    if CB.anchoring[key] then return end

    if BetterBlizzFramesDB.disableCastbarMovement then
        CB.totWant[key] = nil
        CB.SyncToTClamp(key)
        return
    end

    CB.totWant[key] = nil
    CB.Place(key)
    CB.SyncToTClamp(key)
end

function CB.Place(key)
    local frame, spellbar = CB.GetFrames(key)
    if not frame or not spellbar then return end

    local staticBar, detachBar, xPos, yPos, totAdjust, totOffsetY = CB.Settings(key)

    local host = BBF.auraHosts and BBF.auraHosts[key]
    local block = host and host.blockBottom

    if spellbar.bbfHiddenCastbar then
        spellbar:SetClampedToScreen(false)
        CB.SetOwnPoint(key, spellbar, "TOPLEFT", frame, "BOTTOMLEFT", 0, 9000)
        return
    end

    if detachBar then
        CB.SetOwnPoint(key, spellbar, "CENTER", UIParent, "CENTER", xPos, yPos)
        return
    end

    if staticBar then
        local baseX = block and CB.staticX or CB.defaultStaticX
        local baseY = block and CB.staticY or CB.defaultStaticY
        CB.SetOwnPoint(key, spellbar, "TOPLEFT", frame, "BOTTOMLEFT", baseX + xPos, baseY + yPos)
        return
    end

    local mirrored = frame.buffsOnTop == true

    if block and CB.CanAnchorToContainer(spellbar, block) then
        if mirrored and not buffsOnTopReverseCastbarMovement then
            local baseX = frame.smallSize and 38 or 43
            local baseY = frame.smallSize and 3 or 5
            if frame.haveToT and totAdjust then
                baseY = (frame.smallSize and -48 or -46) + totOffsetY
            end
            CB.SetOwnPoint(key, spellbar, "TOPLEFT", frame, "BOTTOMLEFT", baseX + xPos, baseY + yPos)
            return
        end

        if mirrored then
            CB.SetOwnPoint(key, spellbar, "BOTTOMLEFT", block, "TOPLEFT", CB.blockX + xPos, CB.blockMirrorY + yPos)
        else
            CB.SetOwnPoint(key, spellbar, "TOPLEFT", block, "BOTTOMLEFT", CB.blockX + xPos, CB.blockY + yPos)
            CB.totWant[key] = totAdjust and true or nil
        end
        return
    end

    CB.Release(key, frame, spellbar)

    if not spellbar.SetPointsOffset then return end

    local _, relTo = spellbar:GetPoint()
    local onBlizzContainer = frame.GetAuraContainer and relTo == frame:GetAuraContainer()

    local baseX, baseY
    if onBlizzContainer then
        baseX, baseY = CB.defaultAuraX, CB.defaultAuraY
    elseif frame.haveToT and totAdjust then
        baseX, baseY = CB.defaultToTX, CB.defaultToTY + totOffsetY
    elseif frame.haveToT then
        baseX, baseY = CB.defaultX + CB.defaultToTUncheckedX, CB.defaultY + CB.defaultToTUncheckedY
    else
        baseX, baseY = CB.defaultX + CB.defaultNoAuraX, CB.defaultY + CB.defaultNoAuraY
    end

    spellbar:SetPointsOffset(xPos + baseX, yPos + baseY)
end

BBF.AnchorCastbar = CB.Anchor

local function AnchorSpellbar(host)
    if not host or not host.spellbar then return end
    CB.Anchor(host.key)
end

function BBF.HookCastbarAnchoring()
    if CB.hooked then return end

    for _, key in ipairs(CB.keys) do
        local frame, spellbar = CB.GetFrames(key)
        if not frame or not spellbar then return end
    end

    CB.hooked = true

    for _, key in ipairs(CB.keys) do
        local frame, spellbar = CB.GetFrames(key)
        hooksecurefunc(spellbar, "SetPoint", function()
            if CB.anchoring[key] then return end
            CB.placed[key] = nil
            CB.Anchor(key)
        end)
        if spellbar.SetPointsOffset then
            hooksecurefunc(spellbar, "SetPointsOffset", function()
                if CB.anchoring[key] then return end
                CB.placed[key] = nil
            end)
        end
        spellbar:HookScript("OnShow", function()
            CB.Anchor(key)
        end)

        local tot = CB.ToTFrame(key)
        if tot then
            tot:HookScript("OnShow", function()
                CB.Anchor(key)
            end)
            tot:HookScript("OnHide", function()
                CB.Anchor(key)
            end)
        end

        for _, mover in ipairs({ frame, tot }) do
            for _, method in ipairs(CB.totMovers) do
                hooksecurefunc(mover, method, function()
                    CB.SyncToTClamp(key)
                end)
            end
        end
    end

    local driver = CreateFrame("Frame")
    driver:RegisterEvent("PLAYER_TARGET_CHANGED")
    driver:RegisterEvent("PLAYER_FOCUS_CHANGED")
    driver:RegisterEvent("DISPLAY_SIZE_CHANGED")
    driver:RegisterEvent("UI_SCALE_CHANGED")
    driver:RegisterUnitEvent("UNIT_TARGET", "target", "focus")
    driver:SetScript("OnEvent", function(_, event, unit)
        if event == "PLAYER_TARGET_CHANGED" then
            CB.Anchor("target")
        elseif event == "PLAYER_FOCUS_CHANGED" then
            CB.Anchor("focus")
        elseif event == "UNIT_TARGET" then
            if unit == "target" or unit == "focus" then
                CB.SyncToTClamp(unit)
            end
        else
            for _, key in ipairs(CB.keys) do
                CB.Anchor(key)
            end
        end
    end)

    BBF.CastbarAdjustCaller()
end

function BBF.CastbarAdjustCaller(key)
    BBF.UpdateUserAuraSettings()
    if key then
        CB.Anchor(key)
        return
    end
    for _, k in ipairs(CB.keys) do
        CB.Anchor(k)
    end
end

local function PrimeHostGroups(host)
    if host.isPlayer or host.isPrd then return end

    if InCombatLockdown() then
        host.primePending = true
        return
    end
    host.primePending = nil

    S.primeReaction = 2
    BBF.ApplyAuraGroupConfig(host)
    S.primeReaction = 5
    BBF.ApplyAuraGroupConfig(host)
    S.primeReaction = nil
end

local function RefreshHost(host)
    if host.isPrd then
        if not host.prdShown then return false end
        H.AnchorPrd(host)
        local changed = BBF.ApplyAuraGroupConfig(host)
        if host.prdWake then
            host.prdWake = nil
            host.buffs:UpdateAllAuras()
        end
        return changed
    end

    if host.isPlayer then
        BBF.AnchorPlayerAuraContainer(host)
        local changed = BBF.ApplyAuraGroupConfig(host)
        BBF.RefreshFilteredAuras(host)
        return changed
    end

    local changed = BBF.ApplyAuraGroupConfig(host)
    BBF.AnchorAuraContainer(host)
    AnchorSpellbar(host)
    return changed
end

function BBF.PrdAurasWanted()
    local db = BetterBlizzFramesDB
    return (db.playerAuraFiltering and db.prdAurasEnabled and PersonalResourceDisplayFrame) and true or false
end

function H.PrdOn()
    if not BBF.PrdAurasWanted() then return false end
    return not (BBP and BBP.PrdAurasActive and BBP.PrdAurasActive())
end

function H.AnchorPrd(host)
    local container = host.buffs
    local anchor = host.frame.HealthBarsContainer or host.frame
    local side = (S.prdAlign == "LEFT" or S.prdAlign == "RIGHT") and S.prdAlign or ""
    container:ClearAllPoints()
    container:SetFlowLayoutAnchorPoint(side == "RIGHT" and "BOTTOMRIGHT" or "BOTTOMLEFT")
    container:SetFlowLayoutGrowthDirection(side == "RIGHT" and AnchorUtil.FlowDirection.Left
        or AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Up)
    container:SetPoint("BOTTOM" .. side, anchor, "TOP" .. side, S.prdX, 6 + S.prdY)
end

function H.EnsurePrdHost()
    local host = BBF.auraHosts.prd
    if not S.prdOn then
        if host and host.prdShown then
            host.prdShown = false
            host.buffs:SetEnabled(false)
            host.buffs:Hide()
        end
        return host
    end

    if not host then
        RefreshSpellLists()
        host = {
            key = "prd",
            settingsKey = "prd",
            isPrd = true,
            frame = PersonalResourceDisplayFrame,
            unit = "player",
            styles = {},
        }
        host.buffs = CreateTypeContainer(host, false, host.frame)
        host.blockTop, host.blockBottom = host.buffs, host.buffs
        BBF.auraHosts.prd = host
        SeedContainerStyles(host, host.buffs)
    end

    host.scale = S.prdScale
    host.perRow = S.prdPerRow
    if not host.prdShown then
        host.prdShown = true
        host.prdWake = true
        host.buffs:SetEnabled(true)
        host.buffs:Show()
    end
    return host
end

function BBF.RefreshPrdAuras()
    if H.PrdOn() ~= (S.prdOn and true or false) then
        BBF.RefreshAllAuraFrames()
    end
end

function BBF.CheckPrdAuraClash()
    if not BBF.PrdAurasWanted() then return end
    if not (BBP and BBP.PrdAurasActive and BBP.PrdAurasActive()) then return end
    if BBF.BBG.IsPopupShown("BB_PRD_AURAS_CLASH") or (BBP and BBP.BBG and BBP.BBG.IsPopupShown("BB_PRD_AURAS_CLASH")) then return end
    BBF.ShowPopup("BB_PRD_AURAS_CLASH")
end

function BBF.SetPrdAuraOwner(owner)
    BetterBlizzFramesDB.prdAurasEnabled = owner == "BBF"
    if BetterBlizzPlatesDB then BetterBlizzPlatesDB.prdAurasEnabled = owner == "BBP" end
    if BBF.SyncPrdAurasCheckbox then BBF.SyncPrdAurasCheckbox() end
    if BBP and BBP.RefreshNameplateAuraPanel then BBP.RefreshNameplateAuraPanel() end
    if BBP and BBP.RefreshAllNameplateAuras then BBP.RefreshAllNameplateAuras() end
    BBF.RefreshAllAuraFrames()
end

local function DoRefreshAllAuraFrames()
    BBF.UpdateUserAuraSettings()
    RefreshSpellLists()
    H.EnsurePrdHost()

    for _, host in pairs(BBF.auraHosts) do
        PrimeHostGroups(host)
        RefreshHost(host)
    end

    BBF.RestyleAuraButtons()
    BBF.RefreshAuraTestMode()
end

local refreshScheduled = false

function BBF.RefreshAllAuraFrames()
    if refreshScheduled then return end
    refreshScheduled = true

    C_Timer.After(0, function()
        refreshScheduled = false
        DoRefreshAllAuraFrames()
    end)
end

function BBF.SetupMasqueSupport()
end

local BuffFrame = BuffFrame
local DebuffFrame = DebuffFrame

local function GetEditModeAuraLayout(hostFrame)
    local c = hostFrame.AuraContainer
    return {
        isHorizontal = not c or c.isHorizontal ~= false,
        addIconsToRight = c and c.addIconsToRight == true,
        addIconsToTop = c and c.addIconsToTop == true,
        iconStride = (c and c.iconStride) or 8,
        iconScale = (c and c.iconScale) or 1,
        iconPadding = (c and c.iconPadding) or 5,
        showDispelType = c and c.showDispelType == true,
    }
end

local function GetPlayerAnchorPoint(layout)
    if layout.addIconsToTop then
        return layout.addIconsToRight and "BOTTOMLEFT" or "BOTTOMRIGHT"
    end
    return layout.addIconsToRight and "TOPLEFT" or "TOPRIGHT"
end

local function GetPlayerContainerOffset(host, layout)
    local button = host.frame.CollapseAndExpandButton
    if not button then return 0, 0 end

    if layout.isHorizontal then
        local width = button:GetWidth() or COLLAPSE_BUTTON_EXTENT
        return layout.addIconsToRight and width or -width, 0
    end

    local height = button:GetHeight() or COLLAPSE_BUTTON_EXTENT
    return 0, layout.addIconsToTop and height or -height
end

local function ReadPlayerEditModeLayout(host)
    local layout = GetEditModeAuraLayout(host.frame)

    host.scale = layout.iconScale
    host.hGap = layout.iconPadding + S.playerSpacingX
    host.vGap = layout.iconPadding + S.playerSpacingY
    host.perRow = layout.iconStride
    host.isHorizontal = layout.isHorizontal
    host.addIconsToRight = layout.addIconsToRight
    host.addIconsToTop = layout.addIconsToTop
    host.showDispelType = layout.showDispelType

    return layout
end

function BBF.AnchorPlayerAuraContainer(host)
    local layout = ReadPlayerEditModeLayout(host)

    local container = host.buffs or host.debuffs
    if not container then return end

    local point = GetPlayerAnchorPoint(layout)

    container:SetFlowLayoutAxis(layout.isHorizontal
        and AnchorUtil.FlowLayoutAxis.Horizontal
        or AnchorUtil.FlowLayoutAxis.Vertical)
    container:SetFlowLayoutAnchorPoint(point)
    container:SetFlowLayoutGrowthDirection(
        layout.addIconsToRight and AnchorUtil.FlowDirection.Right or AnchorUtil.FlowDirection.Left,
        layout.addIconsToTop and AnchorUtil.FlowDirection.Up or AnchorUtil.FlowDirection.Down)

    local offsetX, offsetY = GetPlayerContainerOffset(host, layout)
    if container == host.buffs then
        local extent = H.ImbueExtent(host)
        if layout.isHorizontal then
            offsetX = offsetX + (layout.addIconsToRight and extent or -extent)
        else
            offsetY = offsetY + (layout.addIconsToTop and extent or -extent)
        end
    end
    container:ClearAllPoints()
    container:SetPoint(point, host.frame, point, offsetX, offsetY)

    if host.buffs then
        BBF.RefreshBuffCollapseButton(layout)
    end
    H.LayoutImbues(host)
end

do

local COLLAPSE_ARROW_ATLAS = "bag-arrow"
local COLLAPSE_ARROW_WIDTH, COLLAPSE_ARROW_HEIGHT = 10, 16

local ROTATION_RIGHT, ROTATION_LEFT = 0, math.pi
local ROTATION_UP, ROTATION_DOWN = math.pi / 2, 3 * math.pi / 2

local function BuffsAreCollapsed()
    return BetterBlizzFramesDB.playerBuffsCollapsed and not BetterBlizzFramesDB.hideAuraCollapseButton and true or false
end

local function GetCollapseRotation(layout, expanded)
    local forward, back
    if layout.isHorizontal then
        forward = layout.addIconsToRight and ROTATION_RIGHT or ROTATION_LEFT
        back = layout.addIconsToRight and ROTATION_LEFT or ROTATION_RIGHT
    else
        forward = layout.addIconsToTop and ROTATION_UP or ROTATION_DOWN
        back = layout.addIconsToTop and ROTATION_DOWN or ROTATION_UP
    end
    return expanded and forward or back
end

function BBF.CreateBuffCollapseButton()
    if BBF.buffCollapseButton then return BBF.buffCollapseButton end

    local button = CreateFrame("Button", "BBFBuffCollapseButton", BuffFrame)
    BBF.buffCollapseButton = button
    button:RegisterForClicks("LeftButtonUp")

    local function Arrow(setter, alpha, blend)
        local texture = button:CreateTexture(nil, "ARTWORK")
        setter(button, texture)
        texture:SetAtlas(COLLAPSE_ARROW_ATLAS)
        texture:SetSize(COLLAPSE_ARROW_WIDTH, COLLAPSE_ARROW_HEIGHT)
        texture:ClearAllPoints()
        texture:SetPoint("CENTER")
        if alpha then texture:SetAlpha(alpha) end
        if blend then texture:SetBlendMode(blend) end
        return texture
    end

    button.bbfArrows = {
        Arrow(button.SetNormalTexture),
        Arrow(button.SetPushedTexture),
        Arrow(button.SetHighlightTexture, 0.4, "ADD"),
    }

    button:SetScript("OnClick", function()
        BetterBlizzFramesDB.playerBuffsCollapsed = not BuffsAreCollapsed()
        BBF.RefreshAllAuraFrames()
    end)

    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rFrames")
        GameTooltip:AddLine(L["Tooltip_Buff_Collapse_Button"], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)

    if BBF.DarkModeBuffCollapseButton then
        BBF.DarkModeBuffCollapseButton()
    end

    return button
end

function BBF.RefreshBuffCollapseButton(layout)
    local button = BBF.buffCollapseButton
    if not button then return end

    button:SetShown(S.player.buffs and not BetterBlizzFramesDB.hideAuraCollapseButton and true or false)

    local point = GetPlayerAnchorPoint(layout)
    button:ClearAllPoints()
    button:SetPoint(point, BuffFrame, point)
    button:SetScale(layout.iconScale or 1)

    if layout.isHorizontal then
        button:SetSize(COLLAPSE_BUTTON_EXTENT, 2 * COLLAPSE_BUTTON_EXTENT)
    else
        button:SetSize(2 * COLLAPSE_BUTTON_EXTENT, COLLAPSE_BUTTON_EXTENT)
    end

    local rotation = GetCollapseRotation(layout, not BuffsAreCollapsed())
    for _, arrow in ipairs(button.bbfArrows) do
        arrow:SetRotation(rotation)
    end
end

end

local FILTERED_GROUPS = {
    { key = "Filtered", onlyOthers = false },
    { key = "FilteredOthers", onlyOthers = true },
}

local FILTERED_FLOW = {
    BOTTOM = { vertical = true,  horizontal = "Right", growth = "Down",
               anchor = "TOPLEFT",    relative = "BOTTOMLEFT", x = 0,  y = -1 },
    TOP    = { vertical = true,  horizontal = "Right", growth = "Up",
               anchor = "BOTTOMLEFT", relative = "TOPLEFT",    x = 0,  y = 1 },
    RIGHT  = { vertical = false, horizontal = "Right", growth = "Down",
               anchor = "TOPLEFT",    relative = "TOPRIGHT",   x = 1,  y = 0 },
    LEFT   = { vertical = false, horizontal = "Left",  growth = "Down",
               anchor = "TOPRIGHT",   relative = "TOPLEFT",    x = -1, y = 0 },
}

local FILTERED_ICON_GAP = 5

local filteredPinned = false

local function SetFilteredAurasShown(shown)
    local host = BBF.auraHosts.playerBuffs
    if not host or not host.filtered then return end
    local show = shown and S.showFilteredIcon and true or false
    if show then H.EnsureFilteredGroups(host) end
    host.filtered:SetShown(show)
end

local function AnchorToggleIcon()
    local icon = BBF.toggleAuraIcon
    if not icon then return end

    icon:ClearAllPoints()

    local saved = BetterBlizzFramesDB.toggleIconPosition
    if saved then
        icon:SetPoint(saved[1], UIParent, saved[3], saved[4], saved[5])
        return
    end

    local collapse = BuffFrame.CollapseAndExpandButton
    if collapse then
        if BuffFrame.AuraContainer and BuffFrame.AuraContainer.addIconsToRight then
            icon:SetPoint("RIGHT", collapse, "LEFT", 0, 0)
        else
            icon:SetPoint("LEFT", collapse, "RIGHT", 0, 0)
        end
    else
        icon:SetPoint("TOPLEFT", BuffFrame, "TOPRIGHT", 0, -6)
    end
end

BBF.UpdateHiddenAuraButtonPos = AnchorToggleIcon

local DIRECTION_CYCLE = { BOTTOM = "LEFT", LEFT = "TOP", TOP = "RIGHT", RIGHT = "BOTTOM" }

local function CreateToggleIcon()
    if BBF.toggleAuraIcon then return BBF.toggleAuraIcon end

    local icon = CreateFrame("Button", "ToggleHiddenAurasButton", BuffFrame)
    BBF.toggleAuraIcon = icon
    icon:SetSize(PLAYER_AURA_ICON, PLAYER_AURA_ICON)
    icon:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local texture = icon:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetTexture(BetterBlizzFramesDB.auraToggleIconTexture or 134430)
    icon.Icon, icon.icon = texture, texture

    icon:SetScript("OnClick", function(_, button)
        if IsAltKeyDown() and button == "LeftButton" then
            local db = BetterBlizzFramesDB
            db.hiddenIconDirection = DIRECTION_CYCLE[db.hiddenIconDirection or "BOTTOM"] or "BOTTOM"
            BBF.RefreshAllAuraFrames()
            print("|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rFrames: "
                .. L["Filtered_Buffs_Direction_Set"] .. " " .. db.hiddenIconDirection)
        elseif IsShiftKeyDown() then
            BetterBlizzFramesDB.toggleIconPosition = nil
            AnchorToggleIcon()
        else
            filteredPinned = not filteredPinned
            SetFilteredAurasShown(filteredPinned)
        end
    end)

    icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:ClearAllPoints()
        GameTooltip:SetPoint("BOTTOMLEFT", self, "TOPRIGHT", 0, 0)
        GameTooltip:AddLine("|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rFrames")
        GameTooltip:AddLine(L["Tooltip_Filtered_Buffs_Icon"], 1, 1, 1, true)
        GameTooltip:Show()
    end)

    icon:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    icon:SetMovable(true)
    icon:EnableMouse(true)
    icon:RegisterForDrag("LeftButton")
    icon:SetScript("OnDragStart", function(self)
        if IsControlKeyDown() then
            self:StartMoving()
        end
    end)
    icon:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        BetterBlizzFramesDB.toggleIconPosition = { point, nil, relativePoint, x, y }
    end)

    BBF.StyleToggleAuraIcon()

    return icon
end

function BBF.StyleToggleAuraIcon()
    local button = BBF.toggleAuraIcon
    if not button then return end

    local texture = button.Icon
    local masqueGroup = BBF.GetAuraMasqueGroup("Player Buffs")
    local drawBorder = (S.pixelBorder or S.darkBorder or S.bronzeBorder) and not masqueGroup and true or false

    local border = button.bbfBorder
    if not border then
        border = button:CreateTexture(nil, "OVERLAY", nil, 5)
        button.bbfBorder = border
    end

    ApplyBorderArt(border, S.pixelBorder, S.bronzeBorder)
    ApplyBorderGeometry(border, texture, S.pixelBorder, PLAYER_BUFF_BORDER_INSET, S.bronzeBorder)
    local c = S.darkColor or 1
    border:SetVertexColor(c, c, c)
    border:SetShown(drawBorder)

    if masqueGroup then
        if not button.bbfMasqued then
            button.bbfMasqued = true
            pcall(masqueGroup.AddButton, masqueGroup, button, { Icon = texture }, "Buff", true)
        else
            pcall(masqueGroup.ReSkin, masqueGroup, button)
        end
    elseif drawBorder and not S.bronzeBorder then
        texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    else
        texture:SetTexCoord(0, 1, 0, 1)
    end
    H.ApplyIconMask(button, texture, drawBorder and (S.bronzeBorder and "bronze" or not S.pixelBorder))
end

local function GetFilteredFlow()
    return FILTERED_FLOW[S.filteredDirection] or FILTERED_FLOW.BOTTOM
end

local function AnchorFilteredContainer(host)
    local icon, container = BBF.toggleAuraIcon, host.filtered
    if not icon or not container then return end

    local flow, gap = GetFilteredFlow(), FILTERED_ICON_GAP

    container:SetFlowLayoutAxis(flow.vertical
        and AnchorUtil.FlowLayoutAxis.Vertical
        or AnchorUtil.FlowLayoutAxis.Horizontal)
    container:SetFlowLayoutAnchorPoint(flow.anchor)
    container:SetFlowLayoutGrowthDirection(
        AnchorUtil.FlowDirection[flow.horizontal], AnchorUtil.FlowDirection[flow.growth])

    container:ClearAllPoints()
    container:SetPoint(flow.anchor, icon, flow.relative, gap * flow.x, gap * flow.y)
    BBF.AC = container
end

local function BuildFilteredStyle(sizes, cfg)
    local style = BuildStyle("others", sizes, true, cfg)
    style.showTimerText = false
    style.buttonWidth, style.buttonHeight = PLAYER_AURA_ICON, PLAYER_AURA_ICON
    style.iconPoint = "CENTER"
    return style
end

local function ConfigureFilteredContainer(host)
    local container = host.filtered
    if not container then return end

    local sizes = GetHostSizes(host)
    local cfg = GetFrameConfig(host, false)

    if ReplaceStyleInPlace(host.filteredStyle, BuildFilteredStyle(sizes, cfg)) then
        container.bbfStylesChanged = true
    end

    if not container:HasAuraGroup(FILTERED_GROUPS[1].key) then return end

    local canFilterIDs = BBF.CanFilterBySpellID(host.unit, true)
    local blacklist = listCache.blacklist
    local cell, cellHeight = PLAYER_AURA_ICON, PLAYER_AURA_ICON
    local gap = FILTERED_ICON_GAP

    for index, def in ipairs(FILTERED_GROUPS) do
        local parts = { F.Helpful }
        if def.onlyOthers then parts[#parts + 1] = "!" .. F.Player end
        container:SetAuraGroupFilterString(def.key, AuraUtil.CreateFilterString(unpack(parts)))

        local set
        if def.onlyOthers then
            set = canFilterIDs and blacklist.showMine or blacklist.showMineNS
        else
            set = canFilterIDs and blacklist.mine or blacklist.mineNS
        end

        local usable = next(set) ~= nil
        local sort = SortFor(host)
        ApplyGroupCandidateFilters(container, def.key,
            usable and { includeSpellIDs = set } or {})
        ApplyGroupSortMethod(container, def.key, sort[1], sort[2])
        container:SetAuraGroupMaxFrameCount(def.key,
            (usable and cfg.blacklist and S.showFilteredIcon and not PreviewIsActive(host))
                and (cfg.maxCount or 32) or 0)

        ApplyGroupLayout(container, def.key,
            gap, gap, cell, cellHeight, index, nil)
    end

    container:SetScale(host.scale or S.scale)
    container:SetFlowLayoutMaximumLineSize(GetMaxLineSize(host, sizes, gap))
    container:SetFrameStrata(container:GetParent():GetFrameStrata())
end

function BBF.RefreshFilteredAuras(host)
    host = host or BBF.auraHosts.playerBuffs
    if not host or not host.filtered then return end

    if BBF.toggleAuraIcon then
        BBF.toggleAuraIcon:SetShown(S.showFilteredIcon and true or false)
        BBF.toggleAuraIcon:SetScale(host.scale or 1)
        AnchorToggleIcon()
        BBF.StyleToggleAuraIcon()
    end

    ConfigureFilteredContainer(host)
    AnchorFilteredContainer(host)
    SetFilteredAurasShown(filteredPinned)
end

function H.EnsureFilteredGroups(host)
    local container = host.filtered
    if container:HasAuraGroup(FILTERED_GROUPS[1].key) then return end

    local sort = SortFor(host)

    for _, def in ipairs(FILTERED_GROUPS) do
        container:AddAuraGroup(def.key, F.Helpful, {
            maxFrameCount = 0,
            sortMethod = sort[1],
            sortDirection = sort[2],
            initializeFrame = function(button)
                InitAuraButton(button, host.filteredStyle, host, false, "Buff")
            end,
        })
    end

    ConfigureFilteredContainer(host)
end

local function CreateFilteredAuras(host)
    CreateToggleIcon()

    local container = CreateTypeContainer(host, false, host.frame)
    host.filtered = container
    host.filteredStyle = BuildFilteredStyle(GetHostSizes(host), GetFrameConfig(host, false))

    AnchorFilteredContainer(host)

    container:Hide()
    BBF.RefreshFilteredAuras(host)
end

BBF.filterOverride = false
function BBF.ToggleFilterOverride()
    filteredPinned = not filteredPinned
    BBF.filterOverride = filteredPinned
    SetFilteredAurasShown(filteredPinned)
end

local function DisableDefaultPlayerAuras(hostFrame)
    hostFrame:UnregisterAllEvents()
    hostFrame:SetScript("OnUpdate", nil)

    if hostFrame.AuraContainer then
        hostFrame.AuraContainer:Hide()
    end

    for _, auraFrame in ipairs(hostFrame.auraFrames or {}) do
        auraFrame:SetParent(BBF.hiddenFrame)
    end

    if hostFrame == BuffFrame then
        if CVarCallbackRegistry then
            CVarCallbackRegistry:UnregisterCallback("consolidateBuffs", BuffFrame)
            CVarCallbackRegistry:UnregisterCallback("collapseExpandBuffs", BuffFrame)
        end

        local function HideConsolidation()
            if BuffFrame.ConsolidatedBuffs then BuffFrame.ConsolidatedBuffs:Hide() end
            if BuffFrame.CollapseAndExpandButton then BuffFrame.CollapseAndExpandButton:Hide() end
        end
        HideConsolidation()
        hooksecurefunc(BuffFrame, "RefreshConsolidationFrameVisibility", HideConsolidation)
    end
end

function BBF.RefreshPlayerAuraFrames()
    for _, key in ipairs({ "playerBuffs", "playerDebuffs" }) do
        local host = BBF.auraHosts[key]
        if host then
            BBF.AnchorPlayerAuraContainer(host)
            BBF.ApplyAuraGroupConfig(host)
        end
    end
end

local testHosts = {}
BBF.auraTestPreviews = testHosts

local FALLBACK_ICON = 134400

local TEST_AURAS = {
    helpful = {
        { tier = "important", spellID = 190319,   duration = 8 },   -- Combustion
        { tier = "bigdef",    spellID = 871,   duration = 12 },  -- Shield Wall
        { tier = "extdef",    spellID = 33206, duration = 8 },   -- Pain Suppression
        { tier = "mine",      spellID = 17,    duration = 15, count = 2 }, -- PW: Shield
        { tier = "mine",      spellID = 139,   duration = 15 },  -- Renew
        { tier = "mine",      spellID = 774,   duration = 15, pandemic = true },  -- Rejuvenation
        { tier = "mine",      spellID = 8936,  duration = 12 },  -- Regrowth
        { tier = "mine",      spellID = 33763, duration = 15, count = 3, pandemic = true }, -- Lifebloom
        { tier = "mine",      spellID = 61295, duration = 18 },  -- Riptide
        { tier = "others",    spellID = 384100,  duration = 10, dispel = "Enrage", stealable = true }, -- Berserker Shout
        { tier = "others",    spellID = 1459,  duration = 0, dispel = "Magic", stealable = true }, -- Arcane Intellect
        { tier = "others",    spellID = 21562, duration = 0 },   -- PW: Fortitude
        { tier = "others",    spellID = 1126,  duration = 0 },   -- Mark of the Wild
        { tier = "others",    spellID = 6673,  duration = 0 },   -- Battle Shout
        { tier = "others",    spellID = 1044,  duration = 8, dispel = "Magic", stealable = true }, -- Blessing of Freedom
        { tier = "others",    spellID = 465,   duration = 0 },   -- Devotion Aura
        { tier = "others",    spellID = 32182, duration = 40 },  -- Heroism
        { tier = "others",    spellID = 2645,  duration = 0 },   -- Ghost Wolf
    },
    harmful = {
        { tier = "cc",        spellID = 118,    duration = 8, dispel = "Magic" },  -- Polymorph
        { tier = "mine",      spellID = 5782,   duration = 6, dispel = "Magic" },  -- Fear
        { tier = "mine",      spellID = 589,    duration = 16, dispel = "Magic", pandemic = true }, -- Shadow Word: Pain
        { tier = "mine",      spellID = 980,    duration = 18, dispel = "Curse", count = 3, pandemic = true }, -- Agony
        { tier = "mine",      spellID = 172,    duration = 14, dispel = "Magic" }, -- Corruption
        { tier = "mine",      spellID = 348,    duration = 18, dispel = "Magic" }, -- Immolate
        { tier = "mine",      spellID = 1079,   duration = 24, count = 5 }, -- Rip
        { tier = "mine",      spellID = 155722, duration = 15 }, -- Rake
        { tier = "others",    spellID = 8921,   duration = 16, dispel = "Magic" }, -- Moonfire
        { tier = "others",    spellID = 703,    duration = 18 }, -- Garrote
        { tier = "others",    spellID = 1943,   duration = 24 }, -- Rupture
        { tier = "others",    spellID = 15407,  duration = 6, dispel = "Magic" }, -- Mind Flay
        { tier = "others",    spellID = 30108,  duration = 16, dispel = "Magic" }, -- Unstable Affliction
        { tier = "others",    spellID = 12294,  duration = 10 }, -- Mortal Strike
        { tier = "others",    spellID = 8680,   duration = 12, dispel = "Poison" }, -- Instant Poison
        { tier = "others",    spellID = 6770,  duration = 8 }, -- Sap
    },
}

local function TierOrder(tier)
    for _, def in ipairs(AURA_GROUPS) do
        if def.tier == tier then return AURA_GROUPS.index[def.key] end
    end
end

local previewIconGeneration = 1
local spellDataRequested = false

local function RequestTestAuraSpellData()
    if spellDataRequested then return end
    spellDataRequested = true

    local wanted = {}
    for _, list in pairs(TEST_AURAS) do
        for _, entry in ipairs(list) do
            if not C_Spell.IsSpellDataCached(entry.spellID) then
                wanted[entry.spellID] = true
                C_Spell.RequestLoadSpellData(entry.spellID)
            end
        end
    end

    if not next(wanted) then return end

    local listener = CreateFrame("Frame")
    listener:RegisterEvent("SPELL_DATA_LOAD_RESULT")
    listener:SetScript("OnEvent", function(_, _, spellID, success)
        if not (success and wanted[spellID]) then return end
        wanted[spellID] = nil
        previewIconGeneration = previewIconGeneration + 1
        if PreviewIsActive() then
            BBF.RefreshAuraTestMode()
        end
        if not next(wanted) then
            listener:UnregisterAllEvents()
        end
    end)
end

local function ActiveTier(entry, harmful, isPlayer)
    local tier = entry.tier
    if HIGHLIGHT_TIERS[tier] and not HighlightTierActive(tier, harmful, S.importantFirst) then
        tier = "others"
    end
    local purgeOn = S.purgeFirst and not harmful and not isPlayer
    if purgeOn and (tier == "mine" or tier == "others") then
        local claimed
        if S.purgeGlowAlways then
            claimed = PURGE_DISPEL_TYPES[entry.dispel]
        else
            claimed = S.ownPurgeTypes[entry.dispel]
        end
        if claimed then tier = "purge" end
    end
    return tier
end

local function SortedTestAuras(harmful, isPlayer)
    local list = {}
    for _, entry in ipairs(TEST_AURAS[harmful and "harmful" or "helpful"]) do
        list[#list + 1] = entry
    end
    table.sort(list, function(a, b)
        local ta = TierOrder(ActiveTier(a, harmful, isPlayer)) or 99
        local tb = TierOrder(ActiveTier(b, harmful, isPlayer)) or 99
        if ta ~= tb then return ta < tb end
        return a.spellID < b.spellID
    end)
    return list
end

local EDIT_MODE_TIERS = {
    helpful = { "important", "bigdef", "extdef" },
    harmful = { "cc" },
}

local EDIT_MODE_DISPELS = { "Magic", "Curse", "Disease", "Poison", "Bleed" }

local function GetExampleIcon(texture)
    local icon = texture:GetTexture()
    if icon == nil then return FALLBACK_ICON end
    if issecretvalue(icon) then return nil end
    return icon
end

local function BuildEditModeEntries(host, harmful)
    local frames = host.frame and host.frame.auraFrames
    if not frames then return nil end

    local icons, count = {}, 0
    for _, auraFrame in ipairs(frames) do
        if not auraFrame.isAuraAnchor and auraFrame.isExample and auraFrame.Icon then
            local icon = GetExampleIcon(auraFrame.Icon)
            if not icon then return nil end
            count = count + 1
            icons[count] = icon
        end
    end
    if count == 0 then return nil end

    local signature = table.concat(icons, ",")
    if host.editModeIconSignature == signature then
        return host.editModeEntries
    end
    host.editModeIconSignature = signature

    local tiers = EDIT_MODE_TIERS[harmful and "harmful" or "helpful"]
    local entries = {}
    for index = 1, count do
        entries[index] = {
            tier = tiers[index] or "others",
            icon = icons[index],
            duration = (index % 5 == 0) and 0 or (index * 20),
            count = (index % 4 == 0) and index or nil,
            dispel = harmful and EDIT_MODE_DISPELS[((index - 1) % #EDIT_MODE_DISPELS) + 1]
                or ((index % 4 == 2) and "Magic" or nil),
        }
    end

    host.editModeEntries = entries
    return entries
end

local function GetPreviewEntries(host, harmful)
    if editModeActive and host.isPlayer then
        local entries = BuildEditModeEntries(host, harmful)
        if entries then return entries end
    end
    return SortedTestAuras(harmful, host.isPlayer)
end

local function CreateTestButton(parent)
    local button = CreateFrame("Frame", nil, parent)

    button.bbfIcon = button:CreateTexture(nil, "BACKGROUND")

    local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    cooldown:SetMinimumCountdownDuration(0)
    cooldown:SetReverse(true)
    cooldown:SetDrawEdge(true)
    cooldown:SetDrawBling(false)
    button.bbfCooldown = cooldown

    local overlay = CreateFrame("Frame", nil, button)
    overlay:SetAllPoints(button)
    overlay:SetFrameLevel(button:GetFrameLevel() + 2)

    button.bbfCount = overlay:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    button.bbfCount:SetJustifyH("RIGHT")
    local textLayer = CreateFrame("Frame", nil, button)
    textLayer:SetAllPoints(button)
    textLayer:SetFrameLevel(overlay:GetFrameLevel() + 1)
    button.bbfTimer = textLayer:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.bbfTimer.bbfBaseFont = { button.bbfTimer:GetFont() }
    button.bbfBorder = overlay:CreateTexture(nil, "OVERLAY", nil, 5)
    button.bbfDispel = overlay:CreateTexture(nil, "OVERLAY", nil, 6)
    button.bbfPurgeGlow = overlay:CreateTexture(nil, "OVERLAY", nil, 6)
    button.bbfPandemicGlow = overlay:CreateTexture(nil, "OVERLAY", nil, 7)
    button.bbfGlow = overlay:CreateTexture(nil, "OVERLAY", nil, 7)

    return button
end

local function StyleTestButton(button, entry, tier, style, sizes, harmful)
    local size = GetTierSize(tier, sizes, S.importantFirst)
    local icon = button.bbfIcon
    local width, height = size, size

    icon:ClearAllPoints()
    if style.isPlayer then
        width, height = style.buttonWidth, style.buttonHeight
        button:SetSize(width, height)
        icon:SetSize(PLAYER_AURA_ICON, PLAYER_AURA_ICON)
        icon:SetPoint(style.iconPoint, button, style.iconPoint)
    else
        button:SetSize(width, height)
        icon:SetAllPoints(button)
    end

    icon:SetTexture(entry.icon or C_Spell.GetSpellTexture(entry.spellID) or FALLBACK_ICON)
    if style.cropIcon then
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    else
        icon:SetTexCoord(0, 1, 0, 1)
    end
    H.ApplyIconMask(button, icon, style.iconMask)

    local cooldown = button.bbfCooldown
    local wantsCooldown = not style.isPlayer or style.playerCooldown
    if wantsCooldown and entry.duration > 0 then
        cooldown:SetAllPoints(icon)
        cooldown:SetHideCountdownNumbers(style.isPlayer or not style.showTimerText)
        local elapsed = GetTime() % entry.duration
        cooldown:SetCooldown(GetTime() - elapsed, entry.duration)
        cooldown:Show()
    else
        cooldown:Clear()
        cooldown:Hide()
    end

    if style.isPlayer then
        local timer = button.bbfTimer
        H.PlacePlayerDuration(timer, icon, style)
        ApplyDurationFont(timer, style)
        if style.showTimerText and entry.duration > 0 then
            timer:SetFormattedText(
                SecondsToTimeAbbrev(entry.duration, DURATION_MINUTES_FROM / 60))
            local color = GetPlayerDurationColor(entry.duration)
            timer:SetTextColor(color:GetRGBA())
            timer:Show()
        else
            timer:Hide()
        end
    else
        local timer = cooldown:GetCountdownFontString()
        if timer then
            timer:SetScale(style.cdTextScale or 0.55)
            H.ApplyAuraFont(timer, style.timerFont)
            if style.timerColor then
                local c = style.timerBaseColor
                timer:SetTextColor(c[1], c[2], c[3], c[4] or 1)
            end
        end
        ApplyCountdownFormatter(cooldown, style)
    end

    local count = button.bbfCount
    if style.isPlayer then
        H.PlacePlayerStack(count, icon, style)
    else
        count:ClearAllPoints()
        count:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, 0)
    end
    count:SetScale(style.stackScale or 1)
    H.ApplyAuraFont(count, style.stackFont)
    count:SetText((entry.count and entry.count > 1) and entry.count or "")

    local border = button.bbfBorder
    ApplyBorderArt(border, style.pixelBorder, style.bronzeBorder)
    ApplyBorderGeometry(border, icon, style.pixelBorder, style.borderInset, style.bronzeBorder)
    local c = style.darkColor or 1
    border:SetVertexColor(c, c, c)
    border:SetShown(style.drawBorder and (not harmful or style.removeDebuffBorder))

    local dispel = button.bbfDispel
    if harmful and not style.removeDebuffBorder and not style.glow then
        ApplyDispelBorderGeometry(dispel, icon, style)
        if DispelBorderUsesOwnArt(style) then
            ApplyDispelBorderArt(dispel, style)
            AuraUtil.SetAuraBorderColor(dispel, entry.dispel)
        else
            dispel:SetDesaturated(false)
            AuraUtil.SetAuraBorderAtlas(dispel, entry.dispel, style.showDispelType)
            dispel:SetVertexColor(1, 1, 1, 1)
        end
        dispel:Show()
    else
        dispel:Hide()
    end

    local purge = button.bbfPurgeGlow
    local purgeMode = GetPurgeMode(style)
    local purgeable
    if style.isPlayer then
        purgeable = entry.dispel == "Magic"
    elseif style.purgeGlowAlways or style.purgeFriendly then
        purgeable = PURGE_DISPEL_TYPES[entry.dispel] and true or false
    else
        purgeable = style.ownPurgeTypes[entry.dispel] and true or false
    end
    if entry.dispel == "Enrage" and not style.canSoothe then purgeable = false end
    if purgeMode and not harmful and purgeable then
        ApplyPurgeArt(purge, purgeMode, style.recolorPurge)
        local asset = H.GetPurgeAsset(purgeMode, style)
        if asset == PURGE_ASSET.glow then
            purge:SetAtlas(asset)
        else
            purge:SetTexture(asset)
            purge:SetTexCoord(0, 1, 0, 1)
        end
        ApplyPurgeGeometry(purge, icon, size, purgeMode, button, style)
        if style.recolorPurge then
            local p = style.purgeColor
            purge:SetVertexColor(p[1], p[2], p[3], p[4] or 1)
        else
            purge:SetVertexColor(1, 1, 1, 1)
        end
        purge:Show()
    else
        purge:Hide()
    end

    local pandemic = button.bbfPandemicGlow
    if style.pandemicGlow and entry.pandemic then
        H.SetGlowArt(pandemic, style.smallGlow)
        pandemic:SetDesaturated(true)
        H.ApplyGlowGeometryFor(pandemic, icon, size, button, style, style.smallGlow, style.smallGlow and H.DarkGlowGrow(style))
        local p = style.pandemicColor
        if p then pandemic:SetVertexColor(p[1], p[2], p[3], p[4] or 1) end
        pandemic:Show()
    else
        pandemic:Hide()
    end

    local glow = button.bbfGlow
    if style.glow then
        H.SetGlowArt(glow, style.smallGlow)
        glow:SetDesaturated(true)
        H.ApplyGlowGeometryFor(glow, icon, size, button, style, style.smallGlow, style.smallGlow and H.DarkGlowGrow(style))
        local g = style.glowColor
        if g then glow:SetVertexColor(g[1], g[2], g[3], g[4] or 1) end
        glow:Show()
    else
        glow:Hide()
    end

    return width, height
end

H.IMBUE_WEAPONS = Enum.WeaponSlot and { Enum.WeaponSlot.MainHand, Enum.WeaponSlot.OffHand, Enum.WeaponSlot.Ranged }
H.IMBUE_INVSLOTS = { INVSLOT_MAINHAND or 16, INVSLOT_OFFHAND or 17, INVSLOT_RANGED or 18 }

function H.Readable(value)
    return value ~= nil and not issecretvalue(value)
end

function H.ScanImbues(host)
    local shown, track = host.imbues, host.imbueTrack
    local now, n = GetTime(), 0
    local permanent = Enum.ItemEnchantType and Enum.ItemEnchantType.Permanent

    for index, weaponSlot in ipairs(H.IMBUE_WEAPONS) do
        local inv = H.IMBUE_INVSLOTS[index]
        local temp = C_PaperDollInfo.GetTemporaryEnchantmentInfo(inv)
        local tempID = temp and H.Readable(temp.enchantID) and temp.hasExpirationTime and temp.enchantID
        local list = C_Item.GetWeaponEnchantInfo(weaponSlot)
        host.enchantIcons[index] = false

        for _, e in ipairs(type(list) == "table" and list or {}) do
            if tempID and H.Readable(e.enchantID) and e.enchantID == tempID
                and H.Readable(e.enchantIconID) and e.enchantIconID ~= 0 then
                host.enchantIcons[index] = e.enchantIconID
            end
            if H.Readable(e.hasEnchant) and e.hasEnchant and H.Readable(e.enchantType)
                and e.enchantType ~= permanent and H.Readable(e.timeLeft) and e.timeLeft > 0
                and H.Readable(e.enchantID) and e.enchantID ~= tempID then
                local left = e.timeLeft / 1000
                local endTime = now + left
                local key = inv * 10 + e.enchantType
                local t = track[key]
                if not t then
                    t = {}
                    track[key] = t
                end
                if t.id ~= e.enchantID or endTime > (t.endTime or 0) + 1 then
                    t.total = left
                end
                t.id, t.endTime, t.seen = e.enchantID, endTime, now

                n = n + 1
                local s = shown[n]
                if not s then
                    s = {}
                    shown[n] = s
                end
                s.inv, s.endTime, s.total = inv, endTime, t.total
                s.key = key
                s.charges = H.Readable(e.charges) and e.charges or 0
                local icon = GetInventoryItemTexture("player", inv)
                if H.Readable(e.enchantIconID) and e.enchantIconID ~= 0 then
                    icon = e.enchantIconID
                end
                s.icon = icon or FALLBACK_ICON
            end
        end
    end

    for key, t in pairs(track) do
        if t.seen ~= now then track[key] = nil end
    end
    for i = n + 1, #shown do
        shown[i] = nil
    end
    H.PaintEnchantIcons(host)
    return n
end

function H.ImbueBefore(a, b)
    local sort = S.playerSort
    if sort == SORT_METHODS.firstending or sort == SORT_METHODS.expiration then
        if a.endTime ~= b.endTime then return a.endTime < b.endTime end
    elseif sort == SORT_METHODS.lastending then
        if a.endTime ~= b.endTime then return a.endTime > b.endTime end
    end
    if H.imbueSlotsReversed then return a.key > b.key end
    return a.key < b.key
end

function H.CreateEnchantIcon(button)
    local icon = button.bbfIcon
    local tex = icon:GetParent():CreateTexture(nil, "BACKGROUND", nil, 1)
    tex:SetAllPoints(icon)
    tex:Hide()
    button.bbfEnchantIcon = tex
    hooksecurefunc(icon, "SetTexCoord", function(_, ...)
        tex:SetTexCoord(...)
    end)
    hooksecurefunc(icon, "SetDrawLayer", function(_, layer, sublevel)
        tex:SetDrawLayer(layer, math.min((sublevel or 0) + 1, 7))
    end)
end

function H.PaintEnchantIcons(host)
    if InCombatLockdown() or AurasAreSecret() then
        host.enchantIconsPending = true
        return
    end
    host.enchantIconsPending = nil
    for index, button in ipairs(host.enchantButtons or {}) do
        local tex = button.bbfEnchantIcon
        local iconID = host.enchantIcons[index]
        if tex and (tex.bbfIconID or false) ~= (iconID or false) then
            if button:IsForbidden() or tex:IsForbidden() then
                host.enchantIconsPending = true
            elseif iconID then
                tex:SetTexture(iconID)
                tex:Show()
                tex.bbfIconID = iconID
            else
                tex:Hide()
                tex.bbfIconID = nil
            end
        end
    end
end

function H.ImbueExtent(host)
    local gap
    if host.isHorizontal ~= false then
        gap = host.hGap or S.hGap
    else
        gap = host.vGap or S.vGap
    end
    return (host.imbueCount or 0) * (PLAYER_AURA_ICON + gap), gap
end

function H.ImbueLineSize(host, container, lineSize)
    if container ~= host.buffs or not host.imbueCount or host.imbueCount == 0 then
        return lineSize
    end
    return math.max(PLAYER_AURA_ICON, lineSize - H.ImbueExtent(host))
end

function H.ImbueEnter(button)
    if not button.bbfInv then return end
    GameTooltip:SetOwner(button, "ANCHOR_BOTTOMLEFT")
    GameTooltip:SetInventoryItem("player", button.bbfInv)
    GameTooltip:Show()
end

function H.CreateImbueCell(holder, host)
    local button = CreateFrame("Frame", nil, holder)
    local masqueGroup = BBF.GetAuraMasqueGroup("Player Buffs")

    local skin = masqueGroup and CreateFrame("Frame", nil, button)
    local icon = (skin or button):CreateTexture(nil, "BACKGROUND")
    if skin then
        skin.bbfSize = PLAYER_AURA_ICON
        skin:SetSize(PLAYER_AURA_ICON, PLAYER_AURA_ICON)
        function skin:GetSize()
            return self.bbfSize, self.bbfSize
        end
        icon:SetAllPoints(skin)
        button.bbfSkin = skin
        button.bbfMasqueGroup = masqueGroup
    end
    button.bbfIcon = icon

    local cooldown = CreateFrame("Cooldown", nil, skin or button, "CooldownFrameTemplate")
    cooldown:SetMinimumCountdownDuration(0)
    cooldown:SetAllPoints(icon)
    cooldown:SetReverse(true)
    cooldown:SetDrawEdge(true)
    cooldown:SetDrawBling(false)
    cooldown:SetHideCountdownNumbers(true)
    button.bbfCooldown = cooldown

    local overlay = CreateFrame("Frame", nil, button)
    overlay:SetAllPoints(button)
    overlay:SetFrameLevel(math.max(cooldown:GetFrameLevel(),
        button.bbfSkin and button.bbfSkin:GetFrameLevel() or 0) + 1)

    button.bbfCount = overlay:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    button.bbfCount:SetJustifyH("RIGHT")
    button.bbfBorder = overlay:CreateTexture(nil, "OVERLAY", nil, 5)

    local textLayer = CreateFrame("Frame", nil, button)
    textLayer:SetAllPoints(button)
    textLayer:SetFrameLevel(overlay:GetFrameLevel() + 1)
    local timer = textLayer:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    timer.bbfBaseFont = { timer:GetFont() }
    button.bbfTimer = timer

    button.bbfDuration = C_DurationUtil.CreateDuration()
    local binding = C_DurationUtil.CreateDurationTextBinding()
    binding:SetFormatter(AuraContainerInbound.GetDefaultAuraDurationFormatter())
    binding:SetFontString(timer)
    binding:SetDuration(button.bbfDuration)
    button.bbfBinding = binding

    button:SetScript("OnEnter", H.ImbueEnter)
    button:SetScript("OnLeave", GameTooltip_Hide)

    if masqueGroup then
        icon.SetParent = function() end
        local ok, err = pcall(masqueGroup.AddButton, masqueGroup, button.bbfSkin, {
            Icon = icon,
            Count = button.bbfCount,
            Cooldown = cooldown,
        }, "Buff", true)
        if not ok then
            button.bbfMasqueGroup = nil
            if not S.masqueWarned then
                S.masqueWarned = true
                BBF.Print(string.format(L["Print_Masque_Skin_Failed"], tostring(err)))
            end
        end
    end
    return button
end

function H.StyleImbueCell(button, style)
    local icon = button.bbfIcon
    local iconAnchor = button.bbfSkin or icon
    button:SetSize(style.buttonWidth, style.buttonHeight)
    iconAnchor:ClearAllPoints()
    iconAnchor:SetSize(PLAYER_AURA_ICON, PLAYER_AURA_ICON)
    iconAnchor:SetPoint(style.iconPoint, button, style.iconPoint)
    if not button.bbfSkin then
        if style.cropIcon then
            icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        else
            icon:SetTexCoord(0, 1, 0, 1)
        end
        H.ApplyIconMask(button, icon, style.iconMask)
    end

    local timer = button.bbfTimer
    H.PlacePlayerDuration(timer, iconAnchor, style)
    ApplyDurationFont(timer, style)
    timer:SetShown(style.showTimerText)
    if button.bbfDurationCurve ~= style.durationCurve then
        button.bbfDurationCurve = style.durationCurve
        button.bbfBinding:SetTextColorCurve(style.durationCurve, Enum.DurationTextBindingProperty.RemainingDuration)
    end

    local count = button.bbfCount
    H.PlacePlayerStack(count, iconAnchor, style)
    count:SetScale(style.stackScale or 1)
    H.ApplyAuraFont(count, style.stackFont)

    local border = button.bbfBorder
    ApplyBorderArt(border, style.pixelBorder, style.bronzeBorder)
    ApplyBorderGeometry(border, iconAnchor, style.pixelBorder, style.borderInset, style.bronzeBorder)
    local c = style.darkColor or 1
    border:SetVertexColor(c, c, c)
    border:SetShown(style.drawBorder)

    button:EnableMouse(not style.hideTooltips)
    button:SetMouseClickEnabled(false)

    if button.bbfMasqueGroup and not pcall(button.bbfMasqueGroup.ReSkin, button.bbfMasqueGroup, button.bbfSkin) then
        button.bbfMasqueGroup = nil
    end
end

function H.PaintImbueCell(button, s, style)
    button.bbfInv = s.inv
    button.bbfIcon:SetTexture(s.icon)
    button.bbfCount:SetText(s.charges > 1 and s.charges or "")
    button.bbfDuration:SetTimeFromEnd(s.endTime, s.total)
    button.bbfBinding:SetEnabled(style.showTimerText and true or false)

    local cooldown = button.bbfCooldown
    if style.playerCooldown and s.total > 0 then
        cooldown:SetCooldown(s.endTime - s.total, s.total)
        cooldown:Show()
    else
        cooldown:Clear()
        cooldown:Hide()
    end
end

function H.LayoutImbues(host)
    local holder = host.imbueHolder
    if not holder or not host.enchantStyle then return end

    local n = host.imbueCount or 0
    if n == 0 then
        for _, button in ipairs(holder.bbfButtons) do
            button.bbfBinding:SetEnabled(false)
        end
        holder:Hide()
        return
    end

    local container = host.buffs
    local layout = GetEditModeAuraLayout(host.frame)
    local point = GetPlayerAnchorPoint(layout)
    holder:SetScale(host.scale or S.scale)
    holder:ClearAllPoints()
    holder:SetPoint(point, host.frame, point, GetPlayerContainerOffset(host, layout))
    holder:SetFrameStrata(container:GetParent():GetFrameStrata())

    local _, gap = H.ImbueExtent(host)
    local step = PLAYER_AURA_ICON + gap
    local dx, dy = 0, 0
    if layout.isHorizontal then
        dx = layout.addIconsToRight and step or -step
    else
        dy = layout.addIconsToTop and step or -step
    end

    H.imbueSlotsReversed = layout.isHorizontal and not layout.addIconsToRight
    table.sort(host.imbues, H.ImbueBefore)

    local style = host.enchantStyle
    for i = 1, n do
        local button = holder.bbfButtons[i]
        if not button then
            button = H.CreateImbueCell(holder, host)
            holder.bbfButtons[i] = button
        end
        H.StyleImbueCell(button, style)
        H.PaintImbueCell(button, host.imbues[i], style)
        button:ClearAllPoints()
        button:SetPoint(point, holder, point, (i - 1) * dx, (i - 1) * dy)
        button:Show()
    end
    for i = n + 1, #holder.bbfButtons do
        local button = holder.bbfButtons[i]
        button.bbfBinding:SetEnabled(false)
        button:Hide()
    end

    holder:Show()
end

function H.RefreshImbues(host)
    local n = H.ScanImbues(host)
    if n == host.imbueCount then
        H.LayoutImbues(host)
        return
    end

    host.imbueCount = n
    BBF.AnchorPlayerAuraContainer(host)
    local _, gap = H.ImbueExtent(host)
    host.buffs:SetFlowLayoutMaximumLineSize(H.ImbueLineSize(host, host.buffs,
        GetMaxLineSize(host, GetHostSizes(host), gap)))
end

function H.CreateImbues(host)
    if not (H.IMBUE_WEAPONS and AuraContainerInbound) then
        return
    end

    host.imbues, host.imbueTrack, host.enchantIcons = {}, {}, {}

    local holder = CreateFrame("Frame", nil, host.frame)
    holder:SetSize(1, 1)
    holder.bbfButtons = {}
    holder:Hide()
    host.imbueHolder = holder
    host.imbueCount = H.ScanImbues(host)

    local events = CreateFrame("Frame")
    events:RegisterEvent("WEAPON_ENCHANT_CHANGED")
    events:RegisterEvent("WEAPON_SLOT_CHANGED")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_ENABLED" then
            if host.enchantIconsPending then
                H.PaintEnchantIcons(host)
            end
            return
        end
        H.RefreshImbues(host)
    end)
end

local function LayoutTestButtons(preview, entries, host, harmful, cursorCross)
    local sizes = GetHostSizes(host)
    local cfg = GetFrameConfig(host, harmful)
    local hGap = host.hGap or S.hGap
    local vGap = host.vGap or S.vGap

    local vertical = preview.bbfVertical
    local primaryGap = vertical and vGap or hGap
    local crossGap = vertical and hGap or vGap
    local maxLine = GetMaxLineSize(host, sizes, primaryGap)

    local point, dx, dy = preview.bbfPoint, preview.bbfDX, preview.bbfDY
    local linePrimary, lineCross = 0, 0
    local widest = 0

    local styles, styleMoved = {}, {}
    for _, entry in ipairs(entries) do
        local tier = ActiveTier(entry, harmful, host.isPlayer)
        local styleKey = (harmful and "H" or "B") .. tier
        if not styles[styleKey] then
            local fresh = BuildStyle(tier, sizes, host.isPlayer, cfg)
            local style = preview.bbfStyles[styleKey]
            if style then
                styleMoved[styleKey] = ReplaceStyleInPlace(style, fresh)
            else
                style = fresh
                preview.bbfStyles[styleKey] = style
                styleMoved[styleKey] = true
            end
            styles[styleKey] = style
        end
    end

    for _, entry in ipairs(entries) do
        local tier = ActiveTier(entry, harmful, host.isPlayer)
        local styleKey = (harmful and "H" or "B") .. tier
        local style = styles[styleKey]
        local styleChanged = styleMoved[styleKey]

        preview.bbfCount = preview.bbfCount + 1
        local button = preview.bbfButtons[preview.bbfCount]
        if not button then
            button = CreateTestButton(preview)
            preview.bbfButtons[preview.bbfCount] = button
        end
        button:Show()

        local w, h = button.bbfWidth, button.bbfHeight
        if styleChanged or button.bbfEntry ~= entry or button.bbfTier ~= tier or not w
            or button.bbfIconGeneration ~= previewIconGeneration then
            button.bbfEntry = entry
            button.bbfTier = tier
            button.bbfIconGeneration = previewIconGeneration
            w, h = StyleTestButton(button, entry, tier, style, sizes, harmful)
            button.bbfWidth, button.bbfHeight = w, h
        end

        local primarySize = vertical and h or w
        local crossSize = vertical and w or h

        if linePrimary > 0 and linePrimary + primarySize > maxLine then
            widest = math.max(widest, linePrimary - primaryGap)
            cursorCross = cursorCross + lineCross + crossGap
            linePrimary, lineCross = 0, 0
        end

        button:ClearAllPoints()
        if vertical then
            button:SetPoint(point, preview, point, dx * cursorCross, dy * linePrimary)
        else
            button:SetPoint(point, preview, point, dx * linePrimary, dy * cursorCross)
        end

        linePrimary = linePrimary + primarySize + primaryGap
        lineCross = math.max(lineCross, crossSize)
    end

    if linePrimary > 0 then
        widest = math.max(widest, linePrimary - primaryGap)
        cursorCross = cursorCross + lineCross
    end
    preview.bbfWidest = widest
    return cursorCross
end

local function PreviewParent(host)
    local container = host.blockTop or host.buffs or host.debuffs
    return (container and container:GetParent()) or host.frame or UIParent
end

local function EnsurePreview(host)
    local preview = testHosts[host.key]
    if preview then
        preview:SetParent(PreviewParent(host))
        return preview
    end

    preview = CreateFrame("Frame", nil, PreviewParent(host))
    preview:SetSize(1, 1)
    preview.bbfButtons = {}
    preview.bbfStyles = {}
    preview.bbfBaseStrata = preview:GetFrameStrata()

    local space = preview:CreateTexture(nil, "BACKGROUND")
    space:SetColorTexture(0, 1, 0, 0.4)
    preview.bbfSpace = space

    testHosts[host.key] = preview
    return preview
end

local function AnchorPreview(host, preview)
    if host.isPrd then
        local side = (S.prdAlign == "LEFT" or S.prdAlign == "RIGHT") and S.prdAlign or ""
        local anchor = host.frame.HealthBarsContainer or host.frame
        preview.bbfPoint = side == "RIGHT" and "BOTTOMRIGHT" or "BOTTOMLEFT"
        preview.bbfSpacePoint = "BOTTOM" .. side
        preview.bbfDX = side == "RIGHT" and -1 or 1
        preview.bbfDY = 1
        preview.bbfVertical = false
        preview:ClearAllPoints()
        preview:SetPoint("BOTTOM" .. side, anchor, "TOP" .. side, S.prdX, 6 + S.prdY)
        preview:SetScale(ContainerScale(host))
        return
    end

    if host.isPlayer then
        local layout = GetEditModeAuraLayout(host.frame)
        local point = GetPlayerAnchorPoint(layout)
        preview.bbfPoint = point
        preview.bbfDX = layout.addIconsToRight and 1 or -1
        preview.bbfDY = layout.addIconsToTop and 1 or -1
        preview.bbfVertical = not layout.isHorizontal
        preview:ClearAllPoints()
        preview:SetPoint(point, host.frame, point, GetPlayerContainerOffset(host, layout))
        preview:SetScale(layout.iconScale or 1)
        return
    end

    local frame = host.frame
    local buffsOnTop = frame.buffsOnTop == true
    local frameContainer = frame.TargetFrameContainer
    local anchorTo = (frameContainer and frameContainer.FrameTexture) or frame

    local point, relPoint, startY
    if buffsOnTop then
        point, relPoint = "BOTTOMLEFT", "TOPLEFT"
        startY = AURA_MIRRORED_START_Y + S.offsetY
        preview.bbfDY = 1
    else
        point, relPoint = "TOPLEFT", "BOTTOMLEFT"
        startY = AURA_START_Y + S.offsetY
        preview.bbfDY = -1
    end
    preview.bbfPoint = point
    preview.bbfDX = 1
    preview.bbfVertical = false

    local scale = ContainerScale(host)
    preview:ClearAllPoints()
    preview:SetPoint(point, anchorTo, relPoint,
        (AURA_START_X + S.offsetX) / scale, startY / scale)
    preview:SetScale(scale)
end

local function ShouldPreviewHost(host)
    if host.isPrd then return (host.prdShown and TestModeActive()) and true or false end
    if TestModeActive() then
        return host.isPlayer or (UnitExists(host.unit) and true or false)
    end
    return EditModePreviewsHost(host)
end

local function RefreshTestHost(host)
    if not ShouldPreviewHost(host) then
        local existing = testHosts[host.key]
        if existing then existing:Hide() end
        return
    end

    local preview = EnsurePreview(host)
    AnchorPreview(host, preview)
    preview:SetFrameStrata(preview.bbfBaseStrata or "MEDIUM")

    preview.bbfCount = 0

    local harmfulFirst
    if host.isPlayer then
        harmfulFirst = host.debuffs ~= nil
    else
        harmfulFirst = IsTopBlockHarmful(host)
    end

    local cursorCross = 0
    if host.isPrd then
        local entries = {}
        for i, entry in ipairs(GetPreviewEntries(host, false)) do
            if i > S.prdLimit then break end
            entries[i] = entry
        end
        cursorCross = LayoutTestButtons(preview, entries, host, false, cursorCross)
        preview:SetSize(math.max(preview.bbfWidest, 1), math.max(cursorCross, 1))
    elseif host.isPlayer then
        cursorCross = LayoutTestButtons(preview, GetPreviewEntries(host, harmfulFirst), host, harmfulFirst, cursorCross)
    else
        cursorCross = LayoutTestButtons(preview, GetPreviewEntries(host, harmfulFirst), host, harmfulFirst, cursorCross)
        cursorCross = LayoutTestButtons(preview, GetPreviewEntries(host, not harmfulFirst), host, not harmfulFirst,
            cursorCross + S.typeGap)
    end

    for i = preview.bbfCount + 1, #preview.bbfButtons do
        preview.bbfButtons[i]:Hide()
    end

    local space = preview.bbfSpace
    if TestModeActive() and not host.isPlayer then
        local sizes = GetHostSizes(host)
        local vertical = preview.bbfVertical
        local primaryGap = vertical and (host.vGap or S.vGap) or (host.hGap or S.hGap)
        local line = GetMaxLineSize(host, sizes, primaryGap)
        local spacePoint = host.isPrd and preview.bbfSpacePoint or preview.bbfPoint
        space:ClearAllPoints()
        space:SetPoint(spacePoint, preview, spacePoint, 0, 0)
        if vertical then
            space:SetSize(math.max(cursorCross, 1), line)
        else
            space:SetSize(line, math.max(cursorCross, 1))
        end
        space:Show()
    else
        space:Hide()
    end

    preview:Show()
end

local function HideTestPreviews()
    for _, preview in pairs(testHosts) do
        preview:Hide()
    end
end

function BBF.RefreshAuraTestMode()
    if not PreviewIsActive() then
        HideTestPreviews()
        return
    end
    RequestTestAuraSpellData()
    for _, host in pairs(BBF.auraHosts) do
        RefreshTestHost(host)
    end
end

local widthPreviewTimer

local function StopWidthPreview()
    if widthPreviewTimer then
        widthPreviewTimer:Cancel()
        widthPreviewTimer = nil
    end
    widthPreview = false
end

function BBF.SetAuraTestMode(enabled)
    testMode = enabled and true or false
    StopWidthPreview()
    BBF.RefreshAllAuraFrames()
end

function BBF.IsAuraTestMode()
    return testMode
end

local WIDTH_PREVIEW_SECONDS = 2

function BBF.PreviewAuraRowWidth()
    if testMode then return end

    widthPreview = true
    if widthPreviewTimer then widthPreviewTimer:Cancel() end
    widthPreviewTimer = C_Timer.NewTimer(WIDTH_PREVIEW_SECONDS, function()
        widthPreviewTimer = nil
        widthPreview = false
        BBF.RefreshAllAuraFrames()
    end)

    BBF.RefreshAllAuraFrames()
end

local editModeSettingsHooked = false

local function HookEditModeSettings()
    if editModeSettingsHooked then return end

    local settings = EditModeManagerFrame and EditModeManagerFrame.AccountSettings
    if not settings then return end
    editModeSettingsHooked = true

    local function OnEditModeSettingRefreshed()
        if not editModeActive then return end
        BBF.RefreshAllAuraFrames()
    end

    if settings.RefreshBuffsAndDebuffs then
        hooksecurefunc(settings, "RefreshBuffsAndDebuffs", OnEditModeSettingRefreshed)
    end
    if settings.RefreshTargetAndFocus then
        hooksecurefunc(settings, "RefreshTargetAndFocus", OnEditModeSettingRefreshed)
    end
end

EventRegistry:RegisterCallback("EditMode.Enter", function()
    editModeActive = true
    HookEditModeSettings()
    BBF.RefreshAllAuraFrames()
end)

EventRegistry:RegisterCallback("EditMode.Exit", function()
    editModeActive = false
    for _, host in pairs(BBF.auraHosts) do
        host.editModeIconSignature, host.editModeEntries = nil, nil
    end
    BBF.RefreshAllAuraFrames()
end)

local playerBuffsHooked
local hooked = false

local function CreateHost(key, frame, unit, spellbar)
    local host = {
        key = key,
        frame = frame,
        unit = unit,
        spellbar = spellbar,
        styles = {},
    }
    BBF.auraHosts[key] = host

    local parent = frame.TargetFrameContent.TargetFrameContentContextual
    host.spacer = CreateSpacerContainer(host, parent)
    host.spacerPlan = {}
    host.blockTop = CreateTypeContainer(host, true, parent)
    host.blockBottom = CreateTypeContainer(host, false, parent)
    host.lastContainer = host.blockBottom

    BBF.AnchorAuraContainer(host)
    CB.SeedContainerAnchor(host)

    AddSpacerGroup(host.spacer, SPACER_KEY, SpacerFilterString(true))
    SeedContainerStyles(host, host.blockTop)
    SeedContainerStyles(host, host.blockBottom)

    PrimeHostGroups(host)
    RefreshHost(host)
    host.spacer:UpdateAllAuras()
    host.blockTop:UpdateAllAuras()
    host.blockBottom:UpdateAllAuras()

    return host
end

local function CreatePlayerHost(key, hostFrame, harmful)
    local host = {
        key = key,
        settingsKey = "player",
        isPlayer = true,
        frame = hostFrame,
        unit = "player",
        styles = {},
    }
    BBF.auraHosts[key] = host

    ReadPlayerEditModeLayout(host)

    if harmful then
        host.debuffs = CreateTypeContainer(host, true, hostFrame)
        host.blockTop, host.blockBottom = host.debuffs, host.debuffs
        SeedContainerStyles(host, host.debuffs)
    else
        host.buffs = CreateTypeContainer(host, false, hostFrame)
        host.blockTop, host.blockBottom = host.buffs, host.buffs
        SeedContainerStyles(host, host.buffs)

        if not BetterBlizzFramesDB.hidePlayerWeaponEnchants then
            host.itemEnchantments = true
            host.enchantButtons = {}
            host.enchantStyle = RefreshEnchantStyle(host, host.buffs)

            for _, slot in ipairs({
                AuraContainerItemEnchantmentSlot.MainHand,
                AuraContainerItemEnchantmentSlot.OffHand,
                AuraContainerItemEnchantmentSlot.Ranged,
            }) do
                local button = host.buffs:AddItemEnchantment(slot, {
                    hidePermanent = true,
                    initializeFrame = function(button)
                        InitAuraButton(button, host.enchantStyle, host, false, "Enchant")
                    end,
                })
                host.enchantButtons[#host.enchantButtons + 1] = button
            end

            H.CreateImbues(host)
        end

        CreateFilteredAuras(host)

        BBF.CreateBuffCollapseButton()
    end

    DisableDefaultPlayerAuras(hostFrame)

    BBF.AnchorPlayerAuraContainer(host)
    BBF.ApplyAuraGroupConfig(host)

    local container = host.buffs or host.debuffs
    container:UpdateAllAuras()

    hooksecurefunc(hostFrame, "UpdateGridLayout", function()
        local layout = GetEditModeAuraLayout(hostFrame)
        local signature = string.format("%s|%s|%s|%s|%s|%s|%s",
            tostring(layout.isHorizontal), tostring(layout.addIconsToRight),
            tostring(layout.addIconsToTop), tostring(layout.iconStride),
            tostring(layout.iconScale), tostring(layout.iconPadding),
            tostring(layout.showDispelType))
        if host.editModeSignature == signature then return end
        host.editModeSignature = signature

        BBF.AnchorPlayerAuraContainer(host)
        BBF.ApplyAuraGroupConfig(host)
        BBF.RestyleAuraButtons()
        BBF.RefreshFilteredAuras(host)

        if PreviewIsActive(host) and not host.editModePreviewQueued then
            host.editModePreviewQueued = true
            C_Timer.After(0, function()
                host.editModePreviewQueued = nil
                if PreviewIsActive(host) then
                    BBF.RefreshAuraTestMode()
                end
            end)
        end
    end)

    return host
end

function BBF.HookPlayerAndTargetAuras()
    BBF.UpdateUserAuraSettings()
    BBF.HookCastbarAnchoring()

    if auraFilteringOn and not hooked then
        hooked = true

        RefreshSpellLists()
        SuppressAllBlizzardAuras()

        CreateHost("target", TargetFrame, "target", TargetFrameSpellBar)
        CreateHost("focus", FocusFrame, "focus", FocusFrameSpellBar)

        local driver = CreateFrame("Frame")
        driver:RegisterEvent("PLAYER_TARGET_CHANGED")
        driver:RegisterEvent("PLAYER_FOCUS_CHANGED")
        driver:RegisterUnitEvent("UNIT_FACTION", "target", "focus")
        driver:RegisterUnitEvent("UNIT_PHASE", "target", "focus")
        driver:RegisterUnitEvent("UNIT_FLAGS", "target", "focus")
        driver:RegisterUnitEvent("UNIT_CONNECTION", "target", "focus")
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
        driver:RegisterEvent("ZONE_CHANGED_NEW_AREA")
        driver:RegisterEvent("ZONE_CHANGED_INDOORS")
        driver:RegisterEvent("PLAYER_REGEN_ENABLED")
        driver:RegisterEvent("SPELLS_CHANGED")
        driver:RegisterUnitEvent("UNIT_PET", "player")
        driver:SetScript("OnEvent", function(_, event, unit)
            if event == "SPELLS_CHANGED" or event == "UNIT_PET" then
                if H.RefreshOwnPurgeTypes(S) then BBF.RefreshAllAuraFrames() end
                return
            end
            if event == "PLAYER_REGEN_ENABLED" then
                if restyleQueued then
                    BBF.RestyleAuraButtons()
                end
                for _, h in pairs(BBF.auraHosts) do
                    if h.primePending or h.spacerPending then
                        h.spacerPending = nil
                        PrimeHostGroups(h)
                        BBF.ApplyAuraGroupConfig(h)
                    end
                end
                return
            end

            if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA"
                or event == "ZONE_CHANGED_INDOORS" then
                for _, h in pairs(BBF.auraHosts) do
                    if not h.isPlayer and not h.isPrd and UnitExists(h.unit) then
                        RefreshHost(h)
                        ForEachContainer(h, UpdateAllAurasIn)
                    end
                end
                return
            end

            local host, reparse
            if event == "PLAYER_TARGET_CHANGED" then
                host, reparse = BBF.auraHosts.target, true
            elseif event == "PLAYER_FOCUS_CHANGED" then
                host, reparse = BBF.auraHosts.focus, true
            else
                host, reparse = BBF.auraHosts[unit], event == "UNIT_FACTION"
            end

            if host then
                local changed = RefreshHost(host)
                BBF.RestyleAuraButtons()
                if reparse or changed then
                    ForEachContainer(host, UpdateAllAurasIn)
                end
                if PreviewIsActive() then BBF.RefreshAuraTestMode() end
            end
        end)

        hooksecurefunc(TargetFrame, "UpdateAuras", function()
            local host = BBF.auraHosts.target
            BBF.AnchorAuraContainer(host)
            AnchorSpellbar(host)
        end)
        hooksecurefunc(FocusFrame, "UpdateAuras", function()
            local host = BBF.auraHosts.focus
            BBF.AnchorAuraContainer(host)
            AnchorSpellbar(host)
        end)
    end

    if S.playerAurasOn and not playerBuffsHooked then
        playerBuffsHooked = true

        if not hooked then
            RefreshSpellLists()
        end

        CreatePlayerHost("playerBuffs", BuffFrame, false)
        CreatePlayerHost("playerDebuffs", DebuffFrame, true)

        CVarCallbackRegistry:RegisterCallback("buffDurations", function()
            BBF.UpdateUserAuraSettings()
            BBF.RefreshPlayerAuraFrames()
            BBF.RestyleAuraButtons()
        end, BBF)

        if BBF.BuffFrameHidden then
            BuffFrame:Show()
            BBF.BuffFrameHidden = nil
        end
        if BBF.DebuffFrameHidden then
            DebuffFrame:Show()
            BBF.DebuffFrameHidden = nil
        end
    end

    local prdHost = H.EnsurePrdHost()
    if prdHost then RefreshHost(prdHost) end
    BBF.CheckPrdAuraClash()
end
