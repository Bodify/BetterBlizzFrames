local ALPHABETS = { "korean", "roman", "russian", "simplifiedchinese", "traditionalchinese" }

local LOCALE_ALPHABET = {
    koKR = "korean",
    ruRU = "russian",
    zhCN = "simplifiedchinese",
    zhTW = "traditionalchinese",
}
local ownAlphabet = LOCALE_ALPHABET[GetLocale()] or "roman"

local stock = GameFontNormalSmall
local supported = type(CreateFontFamily) == "function" and stock and stock.GetFontObjectForAlphabet ~= nil

local stockFiles = {}
if supported then
    for _, alphabet in ipairs(ALPHABETS) do
        local member = stock:GetFontObjectForAlphabet(alphabet)
        stockFiles[alphabet] = member and member:GetFont()
    end
end

local families = {}
local familyCount = 0
local fontLoaders = {}

function BBF.LoadFont(file, flags)
    local key = file .. flags
    local text = fontLoaders[key]
    if not text then
        local font = CreateFont("BBFNameFontLoader" .. key)
        font:SetFont(file, 10, flags)
        text = UIParent:CreateFontString()
        text:SetFontObject(font)
        fontLoaders[key] = text
    end
    return text:SetFont(file, 10, flags)
end

function BBF.SetFont(fontString, file, size, flags)
    flags = flags or ""
    BBF.LoadFont(file, flags)
    return fontString:SetFont(file, size, flags)
end

local function FindFamily(file, flags, size, shadow)
    local byFlags = families[file]
    local bySize = byFlags and byFlags[flags]
    local byShadow = bySize and bySize[size]
    return byShadow and byShadow[shadow]
end

local function CreateFamily(file, flags, size, shadow, sx, sy, sr, sg, sb, sa)
    local members = {}
    for i, alphabet in ipairs(ALPHABETS) do
        members[i] = {
            alphabet = alphabet,
            file = alphabet ~= ownAlphabet and stockFiles[alphabet] or file,
            height = size,
            flags = flags,
        }
    end
    familyCount = familyCount + 1
    local family = CreateFontFamily("BBFNameFont" .. familyCount, members)
    for _, alphabet in ipairs(ALPHABETS) do
        local member = family:GetFontObjectForAlphabet(alphabet)
        member:SetShadowOffset(sx, sy)
        member:SetShadowColor(sr, sg, sb, sa)
    end
    local byFlags = families[file]
    if not byFlags then
        byFlags = {}
        families[file] = byFlags
    end
    local bySize = byFlags[flags]
    if not bySize then
        bySize = {}
        byFlags[flags] = bySize
    end
    local byShadow = bySize[size]
    if not byShadow then
        byShadow = {}
        bySize[size] = byShadow
    end
    byShadow[shadow] = family
    return family
end

function BBF.GetNameFont(fontString)
    local file, size, flags = fontString:GetFont()
    local object = supported and fontString:GetFontObject()
    if not object or not object.GetFontObjectForAlphabet then return file, size, flags end
    for _, alphabet in ipairs(ALPHABETS) do
        if alphabet ~= ownAlphabet then
            local member = object:GetFontObjectForAlphabet(alphabet)
            if member and member:GetFont() == file then
                return object:GetFontObjectForAlphabet(ownAlphabet):GetFont()
            end
        end
    end
    return file, size, flags
end

function BBF.SetNameFont(fontString, file, size, flags)
    if not fontString then return false end
    flags = flags or ""
    if not supported or not file or not size then
        return fontString:SetFont(file, size, flags)
    end
    size = math.floor(size * 100 + 0.5) / 100
    local sx, sy = fontString:GetShadowOffset()
    local last = fontString.bbfNameFont
    if last and last[1] == file and last[2] == size and last[3] == flags and fontString:GetFontObject() == last[4] and last[5] == sx and last[6] == sy then
        return true
    end
    local sr, sg, sb, sa = fontString:GetShadowColor()
    local shadow = sx .. "," .. sy .. "," .. sr .. "," .. sg .. "," .. sb .. "," .. sa
    local family = FindFamily(file, flags, size, shadow)
    if not family then
        if not BBF.LoadFont(file, flags) then return false end
        family = CreateFamily(file, flags, size, shadow, sx, sy, sr, sg, sb, sa)
    end
    if fontString:GetFontObject() ~= family then
        local r, g, b, a = BBF.ReadColor(fontString)
        if not r then
            return fontString:SetFont(file, size, flags)
        end
        local justifyH, justifyV = fontString:GetJustifyH(), fontString:GetJustifyV()
        fontString:SetFontObject(family)
        fontString:SetTextColor(r, g, b, a)
        fontString:SetShadowColor(sr, sg, sb, sa)
        fontString:SetShadowOffset(sx, sy)
        fontString:SetJustifyH(justifyH)
        fontString:SetJustifyV(justifyV)
    end
    if not last then
        last = {}
        fontString.bbfNameFont = last
    end
    last[1], last[2], last[3], last[4], last[5], last[6] = file, size, flags, family, sx, sy
    return true
end

function BBF.FontFlags(flags)
    if not BetterBlizzFramesDB.useSlugFonts then return flags end
    if not flags or flags == "" or flags == "NONE" then return "SLUG" end
    if flags:find("SLUG", 1, true) then return flags end
    return flags .. ", SLUG"
end

local shadowDefaults = {
    unitFrameFontShadow = true,
    unitFrameValueFontShadow = false,
    partyFrameFontShadow = true,
    actionBarFontShadow = false,
    actionBarCDFontShadow = true,
    cdmFontShadow = true,
    buffDurationFontShadow = true,
}

function BBF.SetFontShadow(fontString, key)
    if not fontString then return end
    local og = fontString.bbfOgShadow
    if not og then
        local sx, sy = fontString:GetShadowOffset()
        local r, g, b, a = fontString:GetShadowColor()
        og = { sx, sy, r, g, b, a }
        fontString.bbfOgShadow = og
    end
    local shadow = key and BetterBlizzFramesDB[key]
    if key and shadow == nil then shadow = shadowDefaults[key] end
    if not key or shadow == shadowDefaults[key] or (shadow and (og[1] ~= 0 or og[2] ~= 0)) then
        fontString:SetShadowOffset(og[1], og[2])
        fontString:SetShadowColor(og[3], og[4], og[5], og[6])
    elseif shadow then
        fontString:SetShadowOffset(1, -1)
        fontString:SetShadowColor(0, 0, 0, 1)
    else
        fontString:SetShadowOffset(0, 0)
    end
end

function BBF.FontPath(name)
    local LSM = LibStub("LibSharedMedia-3.0")
    return name and LSM:Fetch(LSM.MediaType.FONT, name)
end

local function OriginalFont(fontString)
    local og = fontString.bbfOgFont
    if not og then
        local file, size, flags = BBF.GetNameFont(fontString)
        if fontString.bbfFitSize then
            size = fontString.bbfOgNameFont[2]
        end
        local levelBase = fontString.bbfLevelBaseFont
        if levelBase and levelBase[1] then
            file, flags = levelBase[1], levelBase[2]
        end
        og = { file, size, flags or "" }
        fontString.bbfOgFont = og
    end
    return og
end

function BBF.ResolveFont(fontString, file, size, flags)
    local og = OriginalFont(fontString)
    local db = BetterBlizzFramesDB
    if not file and db.changeAllFontsIngame then
        file = BBF.FontPath(db.allIngameFont)
    end
    return file or og[1], size or og[2], BBF.FontFlags(flags or og[3])
end

function BBF.ApplyFont(fontString, file, size, flags, shadow)
    BBF.SetFontShadow(fontString, shadow)
    BBF.SetFont(fontString, BBF.ResolveFont(fontString, file, size, flags))
end

function BBF.ApplyNameFont(fontString, file, size, flags, shadow)
    BBF.SetFontShadow(fontString, shadow)
    return BBF.SetNameFont(fontString, BBF.ResolveFont(fontString, file, size, flags))
end

function BBF.UpdateOriginalFontSize(fontString)
    local og = fontString.bbfOgFont
    if og then
        local _, size = fontString:GetFont()
        og[2] = size
    end
end

function BBF.MigrateFontDefaults(chargeSize)
    local db = BetterBlizzFramesDB
    if db.fontDefaultsFix then return end
    db.fontDefaultsFix = true

    local font = LibStub("LibSharedMedia-3.0"):GetDefault("font")
    local function Keep(enabledKey, values)
        if not db[enabledKey] then return end
        for key, value in pairs(values) do
            if db[key] == nil then
                db[key] = value
            end
        end
    end

    if db.changeUnitFrameValueFont and not db.unitFrameValueFont then
        db.bigDebuffsSkipFont = font
    end
    Keep("changeUnitFrameFont", {
        unitFrameFont = font,
        unitFrameFontSize = 10,
        unitFrameFontOutline = "OUTLINE",
    })
    Keep("changeUnitFrameValueFont", {
        unitFrameValueFont = font,
        unitFrameValueFontSize = 10,
    })
    Keep("changePartyFrameFont", {
        partyFrameFont = font,
        partyFrameFontSize = 10,
        partyFrameStatusFontSize = 10,
        partyFrameFontOutline = "OUTLINE",
    })
    Keep("changeActionBarFont", {
        actionBarFont = font,
        actionBarFontSize = 10,
        actionBarKeyFontSize = 10,
        actionBarChargeFontSize = chargeSize,
        actionBarFontOutline = "OUTLINE",
        actionBarKeyFontOutline = "OUTLINE",
    })
end
